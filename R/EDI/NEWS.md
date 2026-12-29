# EDI (development version)

## Deprecations

* The exported internal helper `compute_coxph_rand_bootstrap_cpp()` is deprecated.
  It retains its existing arguments and results. Use `InferenceSurvivalCoxPHRegr`
  for Cox model inference (v1.0.7-TODO-34).

* `robust_negbinreg()` is deprecated and still available. Use
  `fast_negbin_regression_with_var()` for a matrix-based negative-binomial fit
  (v1.0.7-TODO-30).


## Breaking changes

* **The likelihood optimizers stop at the maximum, not short of it**
  (DECISION-v1.1.0-TODO-325). EDI's L-BFGS and Newton-Raphson likelihood
  optimizers used to accept a point once its gradient, measured in standard
  errors, was below a threshold that grew with the sample size and the scale of
  the data, so large or large-scale fits were reported converged up to several
  hundredths of a standard error from the maximum likelihood estimate (0.085 SE
  at n = 5000 for the Gaussian LMM, 0.058 SE for proportional odds, up to 0.25 SE
  on data with a large response scale). A fit is now converged only when that
  gradient (the Newton decrement, `sqrt(g' H^-1 g)`) is at most
  `convergence_tol`, `1e-6` by default, whatever `n`; the optimizer takes the one
  or two Newton steps this needs. Estimates of every class fitted by these
  optimizers (negative binomial, beta, ZOIB, the ordinal regressions, Weibull,
  ZIP / hurdle, the KK mixed and frailty models, and the L-BFGS /
  Newton-Raphson branches of the GLMs) move to the maximum by up to those
  amounts, and Wald, score and likelihood-ratio results with them; a fit costs
  one or two more Hessian evaluations. A point where the information matrix is
  not positive definite is no longer reported converged on a small gradient
  alone (a model's own boundary handling, such as the negative binomial's
  Poisson limit, still applies).
* **New: `convergence_tol`.** Set it package-wide with
  `set_optimization_dispatch_policy(list(convergence_tol = 1e-8))` or per object
  with `$set_convergence_tol()` (also a constructor argument of
  `InferenceCountNegBin`, `InferencePropBetaRegr` and
  `InferenceSurvivalWeibullRegr`); `$get_convergence_tol()` returns the value in
  use. It must be between `1e-12` and `1e-2`; values above `1e-4` warn.
  Changing it clears the object's cached results, and it is part of the state
  that identifies a cached result. Every fit the object runs uses it (null and
  constrained refits, bootstrap and randomization replicates,
  confidence-interval inversion). The fit diagnostics
  (`get_last_fit_diagnostics()`) report the achieved `newton_decrement` and a
  `decrement_plateau` flag (a fit accepted because rounding stopped progress,
  at most `1e-4`); the native kernels return both and take a trailing
  `convergence_tol` argument.


* Missing-covariate imputation draws its random-forest randomness from EDI's
  portable generator instead of the C++ standard library's, whose algorithms
  differ between platforms. The same seed now gives the same random draws on
  every platform. Seeded results for designs with
  missing covariates differ from earlier versions, and the forests are no
  longer bit-identical to the ranger package's. The algorithm is unchanged,
  and imputation accuracy is equivalent.

- Design response entry rejects exact survival event times of zero for both
  single-subject and bulk entry. When an event is known to have occurred by
  the first assessment, enter it as left-censored with lower bound zero and
  the first assessment time as the upper bound.

* **The per-procedure methods are removed; the four verbs replace them**
  (v1.1.0-TODO-299, no deprecation period: DECISION-v1.1.0-TODO-299b). Every
  inference class now offers `compute_estimate()`, `compute_se()`,
  `compute_pval()`, `compute_ci()` and `get_summary()`, each taking a
  procedure spec (`edi_wald()`, `edi_asymp()`, `edi_param_bootstrap()`,
  `edi_bootstrap()`, `edi_subsampling()`, `edi_randomization()`,
  `edi_rand_bootstrap()`, `edi_exact()`, `edi_jackknife()`), an
  `estimate_type`, an `estimand` (`edi_estimand()`) and a `fit` (`edi_ml()`)
  per call. Removed outright (an inference object no longer has these names,
  so calling one is R's ordinary "attempt to apply non-function" error; the
  migration table below names the `compute_estimate()` / `compute_se()` /
  `compute_pval()` / `compute_ci()` call with a procedure spec that replaces
  each; DECISION-v1.1.0-TODO-299as):
  - every `compute_asymp_*`, `compute_wald_*`, `compute_score_*`,
    `compute_gradient_*`, `compute_lik_ratio_*` (with the Bartlett and
    bootstrap variants), `compute_param_bootstrap_*`, `compute_bootstrap_*`
    (with `_basic`, `_bca`, `_studentized`), `compute_bayesian_bootstrap_*`,
    `compute_m_out_of_n_bootstrap_*`, `compute_subsampling_*`,
    `compute_rand_*`, `compute_rand_bootstrap_*`, `compute_exact_*`,
    `compute_jackknife_*` and `compute_asymp_log_rank_*` method, and
    `compute_subsampling_sensitivity()` (now `get_subsampling_sensitivity()`);
  - the public `approximate_*_distribution_beta_hat_T()` methods: a resampling
    result carries its draws, read with `resampled_draws()`;
  - the stored switches and their getters: `set_testing_type()` /
    `get_testing_type()`, `set_information_preference()` /
    `get_information_preference()`, `set_estimate_type()` /
    `get_estimate_type()`, `set_estimand()` / `get_estimand()`,
    `set_likelihood_test_variance()` / `get_likelihood_test_variance()` (the
    variance is `edi_asymp(variance = )` per call), and the
    `get_supported_testing_types()`, `get_supported_information_preferences()`
    and `get_supported_*bootstrap*_types()` getters, replaced by one accessor,
    `inf$get_supported_values(family, arg, verb, ...)` (below);
  - the constructors' `estimate_type` argument (`$new(estimate_type = )` is now
    an unused-argument error; pass `estimate_type =` to each verb call);
  - the old `type`, `bootstrap_type`, `weighting_unit_type`,
    `subsampling_type`, `args_for_type` and `transform_responses` arguments,
    which became spec arguments (`edi_bootstrap(type = , resample = )`,
    `edi_exact(combination = )`, ...). `edi_randomization()` and
    `edi_rand_bootstrap()` take no `shift`: the sharp-null shift is the call's
    estimand's scale, and `shift =` (or `transform_responses =`) is removed:
    like any other unknown spec argument it is an error of class
    `edi_invalid_argument` (DECISION-v1.1.0-TODO-299t (c),
    DECISION-v1.1.0-TODO-299as);
  - the list-valued `m` / `b` selector form of the m-out-of-n bootstrap and
    subsampling: the specs take `"auto"` or a number;
    `select_optimal_m_out_of_n_bootstrap()` / `select_optimal_b_subsampling()`
    stay public as the two-step replacement (DECISION-v1.1.0-TODO-299ad (c));
  - parametric-bootstrap runs without a seed: under the verbs every resampling
    call is seeded (`seed = "auto"`: the object's, else the design's seed;
    DECISION-v1.1.0-TODO-299ae).

  The full map from each 1.0.x call to its replacement (generated from
  `inst/extdata/unified_api_migration_map.csv`):

<!-- unified-api-migration-table:start -->

| 1.0.x call | 1.1.0 call |
|---|---|
| `$compute_asymp_confidence_interval()` | `compute_ci(procedure = edi_wald())` |
| `$compute_asymp_confidence_interval()` on a class with its own asymptotic test (`InferenceIncidMiettinenNurminenRiskDiff`, `InferenceIncidNewcombeRiskDiff`, `InferencePropGCompMeanDiff`, `InferenceSurvivalGehanWilcox`, `InferenceSurvivalKMDiff`) | `compute_ci(procedure = edi_asymp(test = "native"))` |
| `$compute_asymp_two_sided_pval()` | `compute_pval(procedure = edi_wald())` |
| `$compute_asymp_two_sided_pval()` on a class with its own asymptotic test (`InferenceIncidMiettinenNurminenRiskDiff`, `InferenceIncidNewcombeRiskDiff`, `InferencePropGCompMeanDiff`, `InferenceSurvivalGehanWilcox`, `InferenceSurvivalKMDiff`) | `compute_pval(procedure = edi_asymp(test = "native"))` |
| `$compute_wald_confidence_interval()` | `compute_ci(procedure = edi_wald())` |
| `$compute_wald_two_sided_pval()` | `compute_pval(procedure = edi_wald())` |
| `$compute_score_confidence_interval()` | `compute_ci(procedure = edi_asymp(test = "score"))` |
| `$compute_score_two_sided_pval()` | `compute_pval(procedure = edi_asymp(test = "score"))` |
| `$compute_gradient_confidence_interval()` | `compute_ci(procedure = edi_asymp(test = "gradient"))` |
| `$compute_gradient_two_sided_pval()` | `compute_pval(procedure = edi_asymp(test = "gradient"))` |
| `$compute_lik_ratio_confidence_interval()` | `compute_ci(procedure = edi_asymp(test = "lik_ratio"))` |
| `$compute_lik_ratio_two_sided_pval()` | `compute_pval(procedure = edi_asymp(test = "lik_ratio"))` |
| `$compute_lik_ratio_bartlett_confidence_interval()` | `compute_ci(procedure = edi_asymp(test = "lik_ratio_bartlett"))` |
| `$compute_lik_ratio_bartlett_two_sided_pval()` | `compute_pval(procedure = edi_asymp(test = "lik_ratio_bartlett"))` |
| `$compute_lik_ratio_bartlett_approx_confidence_interval()` | `compute_ci(procedure = edi_asymp(test = "lik_ratio_bartlett_approx"))` |
| `$compute_lik_ratio_bartlett_approx_two_sided_pval()` | `compute_pval(procedure = edi_asymp(test = "lik_ratio_bartlett_approx"))` |
| `$compute_lik_ratio_bartlett_exact_confidence_interval()` | `compute_ci(procedure = edi_asymp(test = "lik_ratio_bartlett_exact"))` |
| `$compute_lik_ratio_bartlett_exact_two_sided_pval()` | `compute_pval(procedure = edi_asymp(test = "lik_ratio_bartlett_exact"))` |
| `$compute_asymp_log_rank_two_sided_pval_for_treatment_effect()` | `compute_pval(procedure = edi_asymp(test = "log_rank"))` |
| `$compute_lik_ratio_bootstrap_confidence_interval()` | `compute_ci(procedure = edi_param_bootstrap())` |
| `$compute_lik_ratio_bootstrap_two_sided_pval()` | `compute_pval(procedure = edi_param_bootstrap())` |
| `$compute_param_bootstrap_confidence_interval()` | `compute_ci(procedure = edi_param_bootstrap(statistic = "estimate"))` |
| `$compute_param_bootstrap_pval()` | `compute_pval(procedure = edi_param_bootstrap(statistic = "estimate"))` |
| `$compute_param_bootstrap_estimate()` | `compute_estimate(estimate_type = "param_bootstrap", procedure = edi_param_bootstrap(statistic = "estimate"))` |
| `$compute_exact_confidence_interval()` | `compute_ci(procedure = edi_exact())` |
| `$compute_exact_two_sided_pval_for_treatment_effect()` | `compute_pval(procedure = edi_exact())` |
| `$compute_exact_two_sided_pval_for_treatment_effect()` on `InferenceOrdinalJonckheereTerpstraTest` | `compute_pval(procedure = edi_exact(type = "Jonckheere_Terpstra"))` |
| `$compute_rand_two_sided_pval()` | `compute_pval(procedure = edi_randomization())` |
| `$compute_rand_confidence_interval()` | `compute_ci(procedure = edi_randomization())` |
| `$approximate_randomization_distribution_beta_hat_T()` | `resampled_draws(compute_pval(procedure = edi_randomization()))` |
| `$compute_rand_bootstrap_confidence_interval()` | `compute_ci(procedure = edi_rand_bootstrap())` |
| `$compute_rand_bootstrap_two_sided_pval()` | `compute_pval(procedure = edi_rand_bootstrap())` |
| `$approximate_rand_bootstrap_distribution_beta_hat_T()` | `resampled_draws(compute_pval(procedure = edi_rand_bootstrap()))` |
| `$compute_bootstrap_confidence_interval()` | `compute_ci(procedure = edi_bootstrap())` |
| `$compute_bootstrap_two_sided_pval()` | `compute_pval(procedure = edi_bootstrap())` |
| `$compute_bootstrap_confidence_interval_basic()` | `compute_ci(procedure = edi_bootstrap(type = "basic"))` |
| `$compute_bootstrap_confidence_interval_bca()` | `compute_ci(procedure = edi_bootstrap(type = "bca"))` |
| `$compute_bootstrap_confidence_interval_studentized()` | `compute_ci(procedure = edi_bootstrap(type = "studentized"))` |
| `$approximate_bootstrap_distribution_beta_hat_T()` | `resampled_draws(compute_se(procedure = edi_bootstrap()))` |
| `$compute_bayesian_bootstrap_confidence_interval()` | `compute_ci(procedure = edi_bootstrap(weights = "bayesian"))` |
| `$compute_bayesian_bootstrap_two_sided_pval()` | `compute_pval(procedure = edi_bootstrap(weights = "bayesian"))` |
| `$approximate_bayesian_bootstrap_distribution_beta_hat_T()` | `resampled_draws(compute_se(procedure = edi_bootstrap(weights = "bayesian")))` |
| `$compute_m_out_of_n_bootstrap_confidence_interval()` | `compute_ci(procedure = edi_bootstrap(m = "auto"))` |
| `$compute_m_out_of_n_bootstrap_two_sided_pval()` | `compute_pval(procedure = edi_bootstrap(m = "auto"))` |
| `$approximate_m_out_of_n_bootstrap_distribution_beta_hat_T()` | `resampled_draws(compute_pval(procedure = edi_bootstrap(m = "auto")))` |
| `$compute_subsampling_confidence_interval()` | `compute_ci(procedure = edi_subsampling())` |
| `$compute_subsampling_two_sided_pval()` | `compute_pval(procedure = edi_subsampling())` |
| `$approximate_subsampling_distribution_beta_hat_T()` | `resampled_draws(compute_pval(procedure = edi_subsampling()))` |
| `$compute_subsampling_sensitivity()` | `get_subsampling_sensitivity(procedure = edi_subsampling())` |
| `$compute_jackknife_std_error()` | `compute_se(procedure = edi_jackknife())` |
| `$compute_jackknife_estimate()` | `compute_estimate(estimate_type = "jackknife_bc", procedure = edi_jackknife())` |
| `$compute_jackknife_bias_estimate()` | `estimated_bias(compute_estimate(estimate_type = "jackknife_bc", procedure = edi_jackknife()))` |
| `$compute_jackknife_wald_confidence_interval()` | `compute_ci(procedure = edi_wald(se = edi_jackknife()))` |
| `$compute_jackknife_wald_two_sided_pval()` | `compute_pval(procedure = edi_wald(se = edi_jackknife()))` |
| `$approximate_jackknife_distribution_beta_hat_T()` | `resampled_draws(compute_se(procedure = edi_jackknife()))` |
| `$set_testing_type()` | procedure = edi_asymp(test = <testing_type>) (or edi_wald() for "wald") on each call |
| `$get_testing_type()` | `procedure_used(result)$args$test` |
| `$get_supported_testing_types()` | `get_supported_values("asymp", "test")` |
| `$set_information_preference()` | `edi_wald(information = ) / edi_asymp(information = ) on each call` |
| `$get_information_preference()` | `procedure_used(result)$args$information` |
| `$get_supported_information_preferences()` | `get_supported_values("asymp", "information")` |
| `$set_estimate_type()` | estimate_type = on each call |
| `$get_estimate_type()` | `attr(result, "estimate_type")` |
| `$set_estimand()` | estimand = on each call |
| `$get_estimand()` | `attr(result, "estimand")` |
| `$set_likelihood_test_variance()` | `edi_asymp(variance = "model" \| "robust") on each call` |
| `$get_likelihood_test_variance()` | `procedure_used(result)$args$variance` |
| `$get_supported_bootstrap_ci_types()` | `get_supported_values("bootstrap", "type", "ci")` |
| `$get_supported_bootstrap_pval_types()` | `get_supported_values("bootstrap", "type", "pval")` |
| `$get_supported_bayesian_bootstrap_ci_types()` | `get_supported_values("bootstrap", "type", "ci", weights = "bayesian")` |
| `$get_supported_bayesian_bootstrap_pval_types()` | `get_supported_values("bootstrap", "type", "pval", weights = "bayesian")` |
| `$get_supported_rand_bootstrap_ci_types()` | `get_supported_values("rand_bootstrap", "type", "ci")` |
| `$get_supported_rand_bootstrap_pval_types()` | `get_supported_values("rand_bootstrap", "type", "pval")` |
| `$new(estimate_type = )` | estimate_type = on each verb call |
| `delta (InferenceIncidGCompRiskRatio, InferenceIncidKKGCompRiskRatio)` | delta = 0 (no effect, RR = 1) |
| `edi_bootstrap(na_policy = ) / na.rm` | `edi_control(na.rm = )` |
| `transform_responses / edi_randomization(shift = ) / edi_rand_bootstrap(shift = )` | removed; set by the estimand |

<!-- unified-api-migration-table:end -->

* Phase 4 review fixes to the verbs (v1.1.0-TODO-299):
  - On a class whose 1.0.x `compute_asymp_confidence_interval()` /
    `compute_asymp_two_sided_pval()` was the class's own asymptotic test
    (`InferenceIncidMiettinenNurminenRiskDiff`, `InferenceIncidNewcombeRiskDiff`,
    `InferencePropGCompMeanDiff`, `InferenceSurvivalGehanWilcox`,
    `InferenceSurvivalKMDiff`), the replacement is
    `compute_ci()` / `compute_pval()` with `edi_asymp(test = "native")`, not
    `edi_wald()` (the migration table's note).
  - Assigning a function to a removed method name (`inf$compute_asymp_two_sided_pval = f`)
    no longer reaches any implementation: the name is not part of the object.
    To change what a verb computes, override the private method it dispatches
    to in a subclass.
  - A jackknife unit the design does not have (`"pair"` / `"matched_set"`
    without a matching design, `"permuted_block"` without an SPBR or
    RandomBlockSize design, `"cluster"` without clusters, `"block"` without
    blocks) is refused with `edi_unsupported_procedure` and a reason naming the
    requirement, also inside `edi_wald(se = edi_jackknife(unit = ))`, and
    `get_supported_values("jackknife", "unit")` leaves it out (these calls
    used to stop with a plain error). A jackknife SE that is `NA` carries the
    jackknife's own reason (e.g. `jackknife_block_size_gt_one_not_supported`).
  - Incidence responses no longer advertise the bootstrap-randomization
    interval (`$supports("randomization_bootstrap_ci")`,
    `get_supported_values("rand_bootstrap", "type", "ci")`), which every call
    refused; the refusal (reason
    `randomization_bootstrap_ci_incidence_not_supported`) now comes from
    validation. `edi_rand_bootstrap(type = "smoothed")` on data it cannot smooth
    is refused in validation too.
  - `get_summary(procedure = edi_bootstrap(type = ))` reports the bootstrap SE
    (it was `NA`): the SE column's spec keeps only the arguments that apply to
    `compute_se()`.
  - `get_summary()` shows the intercept and covariate (beta_j) rows
    (v1.1.0-TODO-298 parts 1 and 3). The no-argument table gains two 95% Wald
    confidence-interval columns (the treatment row's is the class's own Wald
    interval). With a `procedure`, the `treatment` row is built from the verbs
    as before and the other rows follow on a class with a full fit: Wald SEs
    from the fit's covariance matrix (the sandwich matrix under
    `edi_wald(se = "HC3")` and the other HC / CR types), the corrected
    coefficient vector when an `estimate_type` produced one, percentile
    intervals from the treatment's own bootstrap resamples under
    `edi_bootstrap()`. Under a procedure with no result for the covariates
    (randomization, exact, likelihood tests, jackknife, ...) the table has the
    treatment row only, with a note (DECISION-v1.1.0-TODO-298c). A `procedure` column and a `notes` attribute say
    which procedure each row used; a class without a full fit keeps the one-row
    table. New root-class accessors `get_coefficients()` (named vector) and
    `get_vcov(procedure = "auto")` (matrix) return the fit's coefficients (the
    table's Estimate column) and the coefficient covariance behind a Wald
    standard error: by default the default `edi_wald()`'s (the HC2 / CR2
    sandwich on the classes that use one), so its square-root diagonal is the
    no-argument table's Std. Error column; `get_vcov(edi_wald(se =
    "class_default"))` is the model-based matrix, `edi_wald(se = "HC3")` another
    sandwich (DECISION-v1.1.0-TODO-298d). Its treatment entry always equals
    `compute_se()` squared for the same procedure; a standard error whose full
    matrix the class does not keep is refused. `NULL` on a model-free class. Under a coefficient-specific df (`df = "bell_mccaffrey"` or
    `"imbens_kolesar"`) each beta_j row uses its own coefficient's df, the treatment row the
    treatment contrast's.
    `get_summary(procedure = edi_bootstrap(weights = "bayesian"))` and the m-out-of-n bootstrap are
    refused (`edi_unsupported_procedure`) on a class with a full fit, because their beta_j rows are not built
    yet (v1.4.0-TODO-24); `compute_se()` and `compute_ci()` accept them.
  - `compute_se(procedure = edi_wald(df = ))` resolves `df` to
    `"not_applicable"` (the SE never used it), so every `df` gives the same
    result and memo entry.
  - `compute_pval(delta = NA)` is an `edi_invalid_argument` error, and the
    parametric-bootstrap likelihood-ratio interval refuses `B < 2 / alpha - 1`
    with `edi_invalid_argument` before computing (both were plain errors).
  - `edi_randomization(statistic = "studentized")` is refused with reason
    `randomization_studentized_statistic_not_yet_available` until
    v1.1.0-TODO-289 ships the statistic.
  - `resampled_draws()` of a result whose draws were not yet computed refuses
    (`edi_no_draws`) when the object's model state changed since (e.g.
    `set_optimization_alg()`), as it does for a data change, instead of drawing
    under the new state.

* Asking a class for a procedure it never supports is now an error, not a
  warning and `NA`. The inference registry declares these opt-outs
  (`EDI_INFERENCE_EXCLUDED_CAPABILITIES`), so the classes no longer advertise
  them (`$supports()`, `get_effective_capabilities()`, `InferenceSuite`), and
  every such call raises an error of class `edi_unsupported_procedure_error`
  (also `edi_unsupported_procedure`) with fields `reason`, `procedure` and
  `inference_class`, whether or not assertions are on. This covers:
  - the jackknife methods of `InferenceCountNegBin`, `InferenceCountHurdleNegBin`,
    `InferenceCountHurdlePoisson`, `InferenceCountZeroInflatedPoisson`,
    `InferenceCountZeroInflatedNegBin`, `InferenceAllSimpleWilcox`,
    `InferenceAllKKWilcoxIVWC` and `InferenceSurvivalDepCensTransformRegr`;
  - `type = "bca"` bootstrap intervals and p-values of the three zero-augmented
    count classes;
  - the randomization and Bayesian-bootstrap methods of
    `InferenceSurvivalDepCensTransformRegr`;
  - score, likelihood-ratio and gradient calls on a class that offers only Wald
    inference (`InferenceIncidModifiedPoisson`, `InferencePropFractionalLogit`);
  - Bartlett-corrected likelihood-ratio calls on a class with no factor of that
    kind (this used to be an `edi_bartlett_unsupported_warning` and `NA`; the
    error also carries class `edi_bartlett_unsupported`).

  - nonzero-`delta` calls the registry says a procedure cannot test
    (`EDI_INFERENCE_NONZERO_DELTA_UNSUPPORTED`): the log-rank tests of
    `InferenceSurvivalLogRank` and `InferenceSurvivalKMDiff`, the asymptotic
    tests of `InferenceSurvivalGehanWilcox` and `InferenceOrdinalPairedSignTest`,
    the stratified Fisher exact test, and randomization and
    randomization-bootstrap tests on incidence responses. Several of these
    used to be checked only with assertions on, so with them off a nonzero
    `delta` was ignored without a word (Gehan-Wilcoxon, stratified Fisher) or
    used by a test that does not define it (log-rank, paired sign);
  - the existing refusals of the randomization CI, exact inference on a
    non-exact class, asymptotic inference on an exact class, the Bayesian
    bootstrap where it is off, the smoothed randomization bootstrap and the
    incidence randomization test, which now raise the same classed error
    (their messages changed; match on the class, not the text);
  - randomization, bootstrap and subsampling calls on a design that cannot
    support them (no randomization mechanism to draw or replay, plain
    `DesignFixed`, or a sequential design's bootstrap restriction),
    `likelihood_test_variance = "robust"` on a class without robust tests, and
    `transform_responses` with incidence randomization inference. Their
    messages are unchanged. The design checks used to run only with
    assertions on; with them off the call failed later with an unrelated
    design error.

  Failures that depend on the data (separation, an empty arm, too few usable
  resamples) still warn and return `NA`, so simulations keep running. Use
  `$supports()` to check before calling.

* Which designs an inference class can be built on now comes from the
  inference registry alone. `$new()` refuses a response type outside the
  class's registered response types, and a design without KK matching
  (`DesignSeqOneByOneKK14` and subclasses, `DesignFixedBinaryMatch`) for a
  class that needs one. The error has class `edi_inference_design_incompatible`
  and fields `reason` and `inference_class`. These checks used to be repeated
  in about 90 constructors, and ran only with assertions on, so with them off a
  class could be built on the wrong response type. The wrong-response-type
  message is now "<class> does not support response type '<type>' (supports:
  ...)" instead of "This type of inference is only available for ...
  responses." `InferenceAllKKWilcoxIVWC` no longer lists incidence among its
  response types, matching what its constructor already refused.

* Internal helper methods are no longer public. The 19 `*_generic` aliases
  (e.g. `compute_asymp_confidence_interval_generic()`,
  `compute_bootstrap_two_sided_pval_generic()`) that some inference classes
  carried, and the design guards `assert_blocking_design()`,
  `assert_equal_block_sizes()` and `assert_matching_design()`, are now private.
  They were plumbing for other methods and had no help page; the public methods
  that use them behave as before (v1.1.0-TODO-272).
* `edi_randomization()` and `edi_rand_bootstrap()` no longer take a `shift`
  argument (the 1.0.x `transform_responses`). The sharp null is shifted by response
  type as in 1.0.x, whatever the call's estimand: count and survival
  responses shift additively after the log transform (counts rounded),
  proportions after the logit transform, continuous responses additively;
  incidence keeps its 1.0.x refusal of a nonzero `delta`, and an ordinal
  response has no shift (see "Changes that alter results"). Another shift has no replacement,
  and `shift =` is removed (an unknown-argument error, class `edi_invalid_argument`)
  (DECISION-v1.1.0-TODO-299ah, DECISION-v1.1.0-TODO-299as,
  DECISION-v1.1.0-TODO-299t (c), v1.1.0-TODO-299).

## Changes that alter results

* `InferenceIncidExtendedRobins` now refuses
  `DesignFixedMatchingGreedyPairSwitching`, and class discovery no longer lists
  it for that design. Its variance estimator needs blocks that are randomized
  independently, while the greedy search picks the treated members of all pairs
  jointly, so its standard errors there were too small. Use `InferenceIncidCMH`.

* `DesignFixedOptimalBlocks` with the default `method = "K-way"` now uses its
  `dist` argument. The default, `dist = "mahal"`, minimizes the Mahalanobis
  distance; before, `dist` was ignored
  and the blocks minimized the Euclidean distance on the covariates as supplied,
  so covariates on large scales dominated. Blocks, and so seeded assignments,
  change for designs with two or more covariates. `dist = "euclidean"` gives the
  earlier blocks. Any other `dist` is now an error with `"K-way"` instead of
  being ignored.

* `InferenceIncidCMH` on `DesignFixedMatchingGreedyPairSwitching` now computes its
  standard error from `se_est_num_vectors` draws from the design, as it does for
  designs without blocks. It used the matched-pairs formula, which assumes that each
  pair is randomized independently; this design chooses the treated members of all
  pairs together, so that standard error was usually too large. Intervals and
  p-values change, and now use random numbers.

* `SimulationFramework` runs that include a design it used to lose (see Bug fixes)
  give different simulated data for the other designs at the same `seed`, because
  the recovered designs now use random numbers too. Runs without such a design are
  unchanged.

* **`InferenceSuite` leaves separated and boundary fits out of the combined
  p-value.** When one arm has no events, or a covariate separates the outcome,
  a regression has no finite estimate. Its Wald p-value is then often exactly
  0, and one such row decided the Combined Evidence p-value: with 25 subjects
  per arm, an event rate of 5% and no effect, the combined test at level 5%
  rejected in 41% of simulated datasets. All rows of a separated fit, or of one
  whose estimate is on a boundary of the parameter space, are now left out of the
  combination: Wald, score, likelihood-ratio and resampling rows, and the
  G-computation rows built on the fit. The rows stay in the results, the printed
  table (weight `excl`, with the reason under the table) and the plots
  (labelled "not combined"). The new column `combined_evidence_exclusion` and
  the new element `combined_evidence$excluded` say why each one was left out. Rows
  without such a fit, such as an exact test, stay in. An estimand with no row
  left is dropped. When fewer than two rows are left the combined p-value is
  `NA`, with a warning of class `edi_combined_evidence_unavailable_warning`.
  Estimates, intervals and p-values of the individual rows are unchanged
  (v1.0.7-TODO-134).

* **All count models share one estimand group in `InferenceSuite`.**
  `InferenceCountPoisson`, `InferenceCountQuasiPoisson`,
  `InferenceCountRobustPoisson`, `InferenceCountNegBin` and
  `InferenceCountPoissonKKGEE` were tagged `log_rate_ratio_marginal`, although
  the coefficient they report is their conditional log rate ratio. They are now
  tagged `log_rate_ratio_conditional`, like the zero-inflated, hurdle and
  matched-pair count models. Combined Evidence gives each estimand group the
  same weight, so count models now have the weight of one group instead of two
  and the combined p-value changes; labels and plots follow. The marginal
  estimands chosen per call (`estimand = "marginal_mean_diff"` or
  `"marginal_ratio"`) keep their own groups. `run_all_inference()` no longer accepts
  `combined_evidence_estimands = "log_rate_ratio_marginal"`: use
  `"log_rate_ratio_conditional"` (v1.0.7-TODO-132).

* KK quantile regression with matched pairs accepts only `tau = 0.5`.
  `InferenceContinKKQuantileRegrOneLik`, `InferencePropKKQuantileRegrOneLik` and
  the legacy `InferenceContinKKQuantileRegrIVWC` and
  `InferencePropKKQuantileRegrIVWC` now refuse any other `tau` when they are
  built on a design with matched pairs, so every estimate, p-value and interval
  is refused (error class `edi_unsupported_procedure_error`, reason
  `"kk_quantile_pairs_require_median"`). Pairs enter these fits as
  treated-minus-control differences, which without an effect are symmetric about
  0: only their median is then 0, and at another `tau` the coefficient measured
  their spread. With no effect, the default Wald test at level 5% rejected in 40
  of 40 simulated datasets at `tau = 0.1` and 28 of 40 at 0.25 for the first two
  classes, and in 87 and about 75 of 100 for the legacy ones. For another
  quantile on a matched design use
  `InferenceContinQuantileRegr` or `InferencePropQuantileRegr`, whose default
  Wald standard error is clustered by pair. Results at `tau = 0.5`, and at any
  `tau` on a design where no pair was formed, are unchanged. In
  `SimulationFramework`, a class that refuses a replication's design this way
  gives `refused` rows and the run continues (v1.0.7-TODO-286).

* Continuous-outcome likelihood intervals respect the response scale. The
  stability limit now grows with the outcome standard deviation where needed,
  so a valid interval in units such as dollars can exceed ten units
  (v1.0.7-TODO-219).

* Bayesian bootstrap confidence intervals with identical endpoints now return
  `NA` bounds with a classed warning (v1.0.7-TODO-186).

* **Randomization intervals ignored the permutations you supplied.**
  `compute_ci(procedure = edi_randomization(statistic = "estimate", permutations = W))`
  drew the design's own assignments instead, without a warning. The interval now
  inverts the test on your draws, as the p-value and the score-statistic interval
  already did. The legacy IVWC quantile classes, whose interval draws its own
  sign flips and permutations, refuse `permutations` with an error
  (v1.0.7-TODO-284).

* **No more tiny p-values from separated mixed-model and frailty fits.** When the
  treatment separates the responses (no events in one arm, or every treated
  subject in a higher category than every control) the likelihood has no maximum,
  but these fits were reported as converged: Wald p-values as small as 1e-60, with
  estimates such as 47 or -33. `InferenceSurvivalGLMMWeibullFrailtyLoggammaOneLik`,
  `InferenceSurvivalGLMMWeibullFrailtyNormalOneLik`,
  `InferenceSurvivalDepCensTransformRegr`, `InferenceCountKKGLMM`,
  `InferenceOrdinalKKGLMM` and the four `InferenceOrdinalKKCLMM*` classes now
  return `NA` with a warning whose reason ends in `extreme_treatment_coefficient`.
  Separation is decided from the data, not from the size of the coefficient, so a
  large but finite effect is still reported. The score randomization test still
  works on such data (v1.0.7-TODO-287).

* **`edi_wald(information = "fisher")` gives no interval at a boundary fit.**
  When the maximum-likelihood estimate of `InferenceIncidBinomialIdentityRiskDiff`
  (with covariates) or `InferenceIncidLogBinomial` lies on the boundary of the
  parameter space, the p-value and interval are now `NA` with a warning, as for
  every other choice of Wald standard error (v1.0.7-TODO-291).

* **Studentized Bayesian bootstrap refused where it could only return `NA`.** For
  33 classes, `edi_bootstrap(weights = "bayesian", type = "studentized")` (or
  `"bootstrap-t"`) ran every refit and then returned `NA`, because their
  reweighted refit computes no standard error. The call now stops at once with an
  error that names the types the class does offer, and `InferenceSuite` no longer
  tries it (v1.0.7-TODO-289).

* The random-intercept logistic GLMM kernel (`fast_logistic_glmm_cpp()`, and
  `fast_logistic_glmm` in the Python `edi_kernels` module) now uses adaptive
  Gauss-Hermite quadrature: each group's rule is centred at its conditional
  mode, as the Poisson, hurdle-Poisson and Weibull frailty kernels already do.
  The plain rule drifted on groups larger than a pair at large random-effect
  SD. On groups of 3 to 6 with SD 3, the treatment estimate moved by up to
  0.19 and now matches `lme4::glmer(nAGQ = 25)` to 5e-5. On pairs and
  singletons, results change by at most 9e-3, again towards glmer. The
  score is the exact gradient of the new likelihood, and the Hessian is its
  central difference. No R inference class uses this kernel
  (v1.0.7-TODO-177).

* The ordinal GLMM, ordinal CLMM (logit, probit and cloglog links) and
  conditional-logit + GLMM kernels use the same adaptive quadrature for
  random-effect groups larger than two (cumulative-link CLMM with the cauchit
  link keeps the plain rule: its group posterior is not log-concave; such a
  fit now warns that it can be inaccurate, because even 300 nodes were not
  enough at a random-effect SD of 5). On
  groups of 3 to 6 at random-effect SD 3, the likelihood error against
  numerical integration fell from 0.24 to 1.4e-5 (ordinal GLMM). Pairs and
  singletons, the only groups KK designs form, keep the plain rule, so every
  KK inference class gives the same results as before; only direct kernel
  calls with larger groups (for example from Python) change
  (v1.0.7-TODO-177).

* `InferenceCountZeroInflatedNegBin`: the fit no longer depends on where R
  happens to keep the data in memory. When the zero-inflation part is
  separated, the optimizer's path along the flat ridge amplified differences
  in the last bits of the arithmetic, and those bits depended on the memory
  address of the covariate matrices. So two objects built on the same design
  could return different estimates, standard errors, tests and intervals, and
  it looked as if the result depended on which method had been called first
  (on one simulated dataset the negative log-likelihood was 202.26 or 174.40
  and the treatment estimate -0.249 or -0.236). The fit now runs on its own
  aligned copy of the data, so for the same data it always gives the same
  result. On separated data that result can differ from what an earlier run
  happened to give, and it is not always the fit with the highest likelihood
  along the ridge (see the help page). Fits whose zero part is not separated
  were already reproducible and change at most in the last digits.

* `InferenceCountZeroInflatedNegBin`: the likelihood is now computed accurately
  when the dispersion parameter theta is very large (past 1e4, the approach
  to the Poisson limit). It used to subtract huge, nearly equal terms
  (`lgamma(y + theta) - lgamma(theta)` and its relatives), which by
  log(theta) of about 25 left only rounding noise and by 35 gave values that
  were wildly wrong (one fit reported a negative log-likelihood of -8664.5
  where the true value was 215.85); the optimizer followed that noise, and a
  fit whose zero-inflation part is separated often never reached a point it
  could accept, so every test and interval was `NA`. On a simulated design
  with a separated zero part (148 subjects, 25 zero-part columns) the share
  of datasets with no fit fell from 21 in 60 to 3 in 60, and fitting is
  about five times faster there. Where the optimizer's path passes through
  theta above 1e4, estimates can move (in that study 20 of the 38 datasets
  fitted before moved, 13 of them by more than 0.01, up to 0.32). Fits that
  never reach theta = 1e4 are unchanged bit for bit. The likelihood-based
  tests also no longer call ZINB helper functions that had been removed
  (DECISION-v1.0.6-TODO-240c (b), v1.0.6-TODO-240).

* `InferenceCountNegBin`, `InferenceCountHurdleNegBin` and their kernels
  (`fast_neg_bin_cpp()`, `fast_hurdle_negbin_cpp()`,
  `fast_truncated_negbin_count_cpp()` and variants): the likelihood, score and
  information are now computed accurately when the dispersion parameter theta
  is past 1e4 (counts with little or no overdispersion, the approach to the
  Poisson limit), as for the zero-inflated negative binomial. Before, rounding
  error grew with theta: some fits reported a wrong log-likelihood or did not
  converge. Every converged fit with an estimated theta past 1e4 is now
  reported at the Poisson limit (`dispersion_at_poisson_boundary = TRUE`), so
  theta is left out of its covariance. The reported theta, which is arbitrary
  there, can be much larger than before. In simulations the treatment
  estimates of such fits moved by about 1e-5 or less with the default optimizer;
  fits that never reach theta = 1e4 are unchanged.

* `InferenceCountZeroInflatedNegBin`: when the zero-inflation part is
  separated (its coefficients have no finite maximum, so some fitted
  zero-inflation probabilities run off to 0 or 1), the score,
  likelihood-ratio and gradient tests and their confidence intervals now use
  the limit of the fit along that ridge. The subjects the ridge drives to a
  zero-inflation probability of 1 (zeros only) or 0 are held there, and the
  count part, the size parameter (which may reach its Poisson limit) and the
  zero-part directions the remaining subjects still identify are refitted to
  the resulting reduced likelihood. The fits with the treatment effect held at
  a hypothesized value use the same reduced likelihood, with the same subjects
  held at 0 or 1. Before, every one of those fits stopped at an arbitrary point
  on the ridge, so the likelihood profile jumped: a test could give p = 1 at a
  value its own interval excluded, or reject a value its interval contained.
  On simulated separated data (diamonds covariates in the zero formula,
  n = 148, no treatment effect, about 70 usable replicates) each test now
  agrees with its interval in every replicate (the likelihood-ratio test
  disagreed in 15% before), the likelihood-ratio test rejects the true value
  in 7% of replicates instead of 15%, and the p-value at each interval bound
  is 0.05. Coverage of the 95% intervals is 0.93 (likelihood ratio), 0.91
  (score) and 0.94 (gradient). The estimate, the Wald test and fits whose
  zero part is not separated are unchanged (identical results); when the
  separating direction cannot be confirmed or the limit fit fails, the tests
  use the fit itself as before.

* The ordinal KK mixed models (`InferenceOrdinalKKCLMM`, `InferenceOrdinalKKCLMMProbit`,
  `InferenceOrdinalKKCLMMCauchit`, `InferenceOrdinalKKCLMMCloglog` and
  `InferenceOrdinalKKGLMM`) now fit the fixed-effects cumulative-link model
  (pair variance sigma_b = 0) when the KK design formed no matched pair. That
  happens with a KK design that has no covariates (`design_formula = ~ 1`) or
  none that matched: every subject is in the reservoir, so every pair random
  intercept belongs to one subject and sigma_b is not identified (under the
  probit link not at all, under the other links only through the link's
  shape). The fit used to drift to an arbitrary sigma_b, which rescales the
  treatment estimate: on one dataset (KK21stepwise, true effect 0.5) three
  replicates gave `NA`, 9.86 and 18.4, and the Bayesian-bootstrap interval sat
  0.6 to 0.9 away from the estimate. Now every procedure (the estimate, Wald,
  the score, likelihood-ratio and gradient tests and intervals of
  `InferenceOrdinalKKGLMM`, whose null fits drop sigma_b too, the parametric
  bootstrap, the randomization tests, the Bayesian bootstrap and the
  jackknife) uses the sigma_b = 0 fit, which equals `ordinal::clm()` with the
  same link. The estimate is then the marginal fixed-effects estimate, with no
  within-pair correlation used, and sigma_b is not estimated. A warning of
  class `edi_kk_no_matched_pairs_warning` says so, once per object. Designs
  with pairs are unchanged.

* The hurdle-Poisson random-intercept fits (`InferenceCountKKHurdlePoissonIVWC`,
  `InferenceCountKKHurdlePoissonOneLik`, `fast_hurdle_poisson_glmm_cpp()`,
  `fast_kk_combined_hurdle_poisson_cpp()` and the `get_hurdle_poisson_glmm_*`
  evaluators) now integrate the pair effect by adaptive Gauss-Hermite
  quadrature with 40 nodes, centred at each pair's most likely effect. The old
  default, 7 fixed nodes, was not accurate: with a large pair-to-pair variance
  or large counts it moved the treatment estimate by up to about 20 standard
  errors in simulations, and even 200 fixed nodes missed by about 2. At the
  new default the quadrature error moves the estimate by less than 0.001
  standard errors (against a 100-node fit). Estimates, SEs and
  pair variances of these classes change, most where the pair variance is
  large; on a reference dataset the weighted estimate moved from -0.295 to
  -0.155, next to glmmTMB's -0.157. Each fit takes about 4-6 times as long. The
  pair-clustered (CR3) SE of `InferenceCountKKHurdlePoissonOneLik` uses the same
  rule (v1.1.0-TODO-324).

* The Poisson random-intercept GLMM (`InferenceCountKKGLMM`,
  `fast_poisson_glmm_cpp()` and the `get_poisson_glmm_*` evaluators) and the
  Weibull normal-frailty fit (`InferenceSurvivalGLMMWeibullFrailtyNormalIVWC`,
  `InferenceSurvivalGLMMWeibullFrailtyNormalOneLik`, `fast_weibull_frailty_cpp()`
  and the `get_weibull_frailty_*` evaluators) now also use adaptive
  Gauss-Hermite quadrature, centred at each pair's most likely effect: 40 nodes
  for the Poisson GLMM (was 60 fixed nodes) and 30 for the Weibull frailty (was
  20 fixed nodes). The fixed-node rules were not accurate once the pair-to-pair
  SD reached about 1 (Poisson) or 2 (Weibull): in simulations with pair SD 3
  the Poisson estimate moved by up to 6.5 standard errors and its log pair-SD
  by 1.3, and the Weibull estimate by up to 0.7 standard errors with its SE off
  by up to 50%. At the new defaults the quadrature error moves the treatment
  estimate by less than 0.001 standard errors and the log pair-SD by less than
  0.001 (against a 100-node fit, pair SD 0.3 to 3). Results change most where
  the pair variance is large. The Poisson fit takes about the same time as
  before; the Weibull fit about 1.5 times as long. The pair-clustered (CR3) SE of
  `InferenceCountKKGLMM` uses the same rule (DECISION-v1.1.0-TODO-324a).

* `edi_randomization(statistic = "score")` on
  `InferenceCountKKHurdlePoissonOneLik` now fits its null model (no treatment
  effect) with the class's own 40-node adaptive rule instead of 7 fixed nodes,
  so the statistic is again the treatment score of the class's likelihood. The
  test was exact before and still is; its p-values move a little (by up to
  0.036 on seeded matched designs with 999 draws). The null model is fitted
  once per test, so the extra time is negligible
  (DECISION-v1.1.0-TODO-324b).

* `edi_randomization(statistic = "score")` on `InferenceCountKKGLMM` and
  `InferenceSurvivalGLMMWeibullFrailtyNormalOneLik` likewise fits its null
  model with the class's own adaptive rule (40 nodes for the Poisson GLMM, 30
  for the Weibull frailty) instead of the old fixed rules (60 and 20 nodes), so
  the statistic is again the treatment score of the class's likelihood. The
  test stays exact. p-values do not move when the pair-to-pair SD is small; with
  a pair SD of 1.5 they moved by up to 0.07 (Poisson) and 0.13 (Weibull) on
  seeded matched designs with 999 draws, with no result crossing 0.05
  (DECISION-v1.1.0-TODO-324a, DECISION-v1.1.0-TODO-324b).

* `InferenceContinKKGLMM` (and the Gaussian linear mixed-model kernel behind
  it): the analytic Hessian put the cross term between the coefficients and
  the residual variance in the column for the pair variance, and left the
  residual-variance column at zero. Away from a zero pair variance the effect
  was negligible; when the fitted pair variance is at or near zero (common in
  small samples) the Hessian could become indefinite and the Wald standard
  error far too small, so Wald tests rejected too often (e.g. size 0.13
  instead of about 0.10 at n = 50 on a matched design). The Hessian now
  matches a numerical one, and Wald standard errors, intervals and p-values
  change, most where the pair variance is near zero. Point estimates can also
  move slightly (by up to about 0.003 in the cases checked), because the
  Newton steps of the fit use this Hessian (v1.0.6-TODO-242).

* The zero-inflated negative binomial kernel (`fast_zinb_cpp()`, used by
  `InferenceCountZeroInflatedNegBin`) now tries several starting points when
  its first fit ends at a boundary or near one: no zero inflation, the
  Poisson limit, or a fitted zero probability below 0.0067 or above 0.9933 for
  some subject. It keeps the fit with the highest likelihood. The ZINB
  likelihood often has more than one local maximum in small samples, and the
  single fit used to stop at a worse one. In a stress test of 1,016 small-sample
  fits, the number ending more than `1e-4` below the best `pscl` / `glmmTMB`
  likelihood fell from 43 to 1, and the worst shortfall from 1.02 to 0.002.
  The 55 changed fits move their estimates, sometimes a lot (one treatment
  coefficient went from 0.69 to 0.92). Some fits now reach a higher
  likelihood than `pscl` and `glmmTMB` do. In those fits the fitted zero
  probability goes to 0 in one treatment arm, or on one side of a covariate,
  so the zero-inflation coefficients are very large and the treatment estimate
  differs from the packages'. Fits that end in the interior, away
  from every boundary, are unchanged. The fits that get the extra starts take
  longer (v1.1.0-TODO-326). A fit that ends at the Poisson limit with every
  fitted zero probability inside [0.0067, 0.9933] gets the extra starts only
  when the zero-inflation formula has a covariate with more than two distinct
  values: with only binary covariates (for example `model_formula_zero = ~ 1`,
  the treatment alone) those starts never improved a fit in the stress test,
  so they are skipped there, which halves the extra work for such designs
  without changing any result in either stress test
  (DECISION-v1.1.0-TODO-326a).

* When the zero-inflated negative binomial fit's zero-inflation part runs onto
  a separation ridge (some fitted zero probability is numerically 0 or 1, or
  near 0 or 1 with a flat zero-part information), `fast_zinb_cpp()` no longer
  returns a pseudo-inverse covariance. It keeps the highest-likelihood fit,
  returns `zero_part_separation_ridge = TRUE` and covariance type
  `"count_block_zero_part_separated"`: the zero-part rows and columns of
  `vcov` are `NaN`, and the count part (with the dispersion) gets the
  covariance of the separation-limit model, in which the zero probabilities
  driven past a logit of 10 in absolute value are held at 0 or 1. When the
  count part is not identified in that limit either, the covariance type is
  `"zero_part_separated_count_unidentified"` and `vcov` is all `NaN`.
  `InferenceCountZeroInflatedNegBin` warns once about the separated zero part
  (as before), reports the zero-part coefficients as `NA`, and reports the
  count-part treatment estimate with that standard error (or `NA` with the
  reason `"zero_part_separated_count_unidentified"`); its score, Wald and
  gradient tests use the same limit information. A fit that stops on such a
  ridge, where the information is singular and the usual convergence check
  gives no verdict, counts as converged when it is stationary in that limit
  model (DECISION-v1.1.0-TODO-326b).

* A zero-inflated or hurdle Poisson fit whose zero part is separated (for
  example a treatment arm with no zeros) no longer ends not converged with an
  `NA` estimate under the new convergence rule. `fast_zero_augmented_poisson_cpp()`
  completes such a fit in the separation limit: the zero probabilities that the
  fit drove past a logit of 10 in absolute value are held at 0 or 1, and the
  count part and the zero-part directions the other subjects still identify are
  refitted and must meet the usual convergence rule. The fit is then
  converged with `zero_part_ridge_certified = TRUE`, covariance type
  `"count_block_zero_part_separated"` (`NaN` zero-part rows and columns of
  `vcov`, the count block from the separation-limit model, no pseudo-inverse)
  and no sandwich parts. `InferenceCountZeroInflatedPoisson` and
  `InferenceCountHurdlePoisson` report the count-part treatment estimate (the
  zero-inflated class with that model-based standard error), warn once about the separated zero part and report the
  zero-part coefficients as `NA`, as for the zero-inflated negative binomial.
  Fits that converge in the interior are unchanged (DECISION-v1.1.0-TODO-325e).

* The native fitters' variance of a coefficient (an entry of the inverse
  information matrix, used by the logistic, probit, Poisson, quasi-Poisson,
  log-binomial, robust, hurdle negative-binomial, conditional Poisson,
  continuation-ratio, stereotype, ordinal probit / cloglog / cauchit and KK21
  weight kernels) no longer pseudo-inverts an indefinite information matrix.
  Positive-definite information gives bit-identical results. Indefinite
  information, typically from nearly collinear covariates or separated data,
  now gets the true inverse, as `solve()` computes it: often a negative or very
  large variance, which the standard-error code reports as `NA`, and a missing
  variance when the matrix has no inverse. Before, such a matrix could give a
  variance of `0` (a standard error of zero) or another arbitrary finite
  value. Information with an exactly duplicated or all-zero column keeps its
  previous value. The information matrix is also symmetrized,
  `(M + t(M)) / 2`, before it is inverted, here and in
  `compute_variance_from_information_matrix()`; exactly symmetric matrices
  are unaffected (DECISION-v1.1.0-TODO-321n, DECISION-v1.1.0-TODO-321m).

* The beta-regression kernels (`fast_beta_regression_cpp()`,
  `fast_beta_regression_weighted_cpp()`, `fast_beta_regression_with_var_cpp()`)
  now finish every fit with Newton steps. They report `converged = TRUE` only
  when the remaining gradient, measured in standard errors, is at most `1e-6`.
  They used to report convergence while still up to about `3e-3` from the
  maximum-likelihood estimate. Beta-regression estimates, and the ZOIB
  interior part, move by up to that much and now agree with `betareg` to about
  `1e-10`. A weighted `InferencePropBetaRegr` refit (bootstrap draws) whose fit
  fails or does not converge is now `NA` with the reason
  `"beta_weighted_fit_failed"`; it is no longer replaced by a weighted
  least-squares fit of `logit(y)` (v1.1.0-TODO-321).

* `InferenceIncidLogBinomial` fits at the probability-one boundary now check
  that the likelihood score along the binding face is at most `1e-6` before
  declaring convergence. Boundary estimates and intervals can move slightly
  (v1.0.7-TODO-4).

* **More resampling draws by default, and exact randomization tests on small
  designs** (DECISION-v1.1.0-TODO-299g, DECISION-v1.1.0-TODO-299aq,
  v1.1.0-TODO-299 Phase 5). With
  `B = "auto"` / `r = "auto"`:
  - `edi_bootstrap()` (ordinary, Bayesian, m-out-of-n) and `edi_subsampling()`:
    999 draws for a p-value; for an interval, enough for 25
    draws in each tail, `B = 25 / (alpha / 2) - 1` (999 at `alpha = 0.05`), and
    50 per tail for the BCa, studentized, bootstrap-t and symmetric
    percentile-t types (1999). So an interval's `B` now follows its `alpha`
    (4999 at `alpha = 0.01`). A standard error keeps the 1.0.x 501.
  - `edi_randomization()`: 999 draws for a p-value, 1999 for an interval.
    `edi_rand_bootstrap()`: the same.
  - `edi_param_bootstrap()` keeps 199 and the Monte Carlo Bartlett correction
    its 99.
  - The 1.0.x default was 501 everywhere else. Results move by Monte Carlo
    error. Calls take about 2 to 4 times as long. Pass `B = 501` / `r = 501` to
    get the 1.0.x draws back.
  - New argument `edi_randomization(enumeration = "auto")`. The test uses
    every assignment the design can make (`"exact"`: with `N_W` the number of
    assignments the design can make, the p-value is `b / N_W`, with no Monte
    Carlo error) when four things hold: the call gives no `r` and no
    `permutations`; the design's assignments are equally likely and can be
    listed; `N_W` is at most the new argument `max_N_W_exact_enumeration`
    (default 10,000) when the statistic is cheap per assignment, or at most the
    smaller of that and the Monte Carlo `r` it replaces otherwise; and, for an
    interval, there are enough to reject at `alpha`.
    Designs that can be listed: `DesignFixediBCRD`, `DesignFixedBernoulli`
    with `prob_T = 0.5`, `DesignFixedBlocking` and `DesignFixedCluster` with
    a fixed number treated per block or overall, and `DesignFixedBinaryMatch`.
    Cheap statistics: the score statistic, and the closed-form statistics of
    the simple, OLS / Lin, risk-difference, Wald, ridit, sign, Jonckheere-
    Terpstra, log-rank and Gehan-Wilcoxon classes. Otherwise it is
    `"monte_carlo"`. In practice this means up to about 15 subjects under
    complete randomization or 13 matched pairs. `procedure_used()` shows which
    ran, and `r` there is then `N_W - 1`, the assignments other than the
    realized one. `enumeration = "exact"` forces enumeration on a listable
    design with `N_W` at most 100,000 (or `max_N_W_exact_enumeration`, if
    larger) and is refused elsewhere (reason
    `randomization_enumeration_not_available`). `enumeration = "monte_carlo"`
    keeps random draws.

* **`InferenceIncidKKNewcombeRiskDiff` now uses real Newcombe intervals**
  (v1.1.0-TODO-303, DECISION-v1.0.7-TODO-64). The class's name promised
  Newcombe's Wilson-score intervals, but its two parts used Wald variances.
  Now the matched pairs get Newcombe's paired Method 10 interval and the
  reservoir his independent Method 10 interval. The two are joined by MOVER
  (Zou and Donner 2008), with inverse-variance weights backed out of each
  part's 95% interval. `compute_ci(procedure = edi_wald())` returns that
  asymmetric interval, not estimate +/- z SE. `compute_pval(procedure =
  edi_wald())` inverts it, so the test rejects at level alpha exactly when the
  null value is outside the 1 - alpha interval, one-sided p-values included.
  The point estimate changes slightly because the weights changed;
  `compute_se()` reports sqrt(sum of w_j^2 V_j). Bootstrap replicates use the
  same estimator. New internal kernels: `newcombe_paired_ci_cpp()`,
  `kk_newcombe_mover_cpp()` and `kk_newcombe_mover_pval_cpp()`.

* **The default Wald standard error is now robust on the least-squares and GLM
  classes** (DECISION-v1.1.0-TODO-294, v1.1.0-TODO-294). `edi_wald()` with its
  defaults (`se = "auto"`, `df = "auto"`), and so `compute_se()`, and
  `compute_ci()` / `compute_pval()` wherever the class's default procedure is
  the Wald one, now use:
  - `InferenceContinOLS`, `InferenceContinLin` and `InferenceIncidRiskDiff`:
    HC2 with the Bell-McCaffrey df as the t reference (`estimatr`'s default);
  - `InferenceIncidLogRegr`, `InferenceIncidProbitRegr`,
    `InferenceIncidLogBinomial`, `InferenceIncidModifiedPoisson`,
    `InferenceIncidBinomialIdentityRiskDiff`, `InferenceCountPoisson`,
    `InferenceCountQuasiPoisson`, `InferenceCountRobustPoisson`,
    `InferenceCountNegBin` (theta held at its estimate),
    `InferencePropFractionalLogit`, and, through the delta method on their
    working fit, `InferenceIncidGCompRiskDiff`, `InferenceIncidGCompRiskRatio`
    (log scale) and `InferencePropGCompMeanDiff`: HC2 on the weighted hat matrix
    with the normal reference;
  - all of these on a cluster-randomized design or KK matched pairs: CR2
    (clubSandwich's form) with the Bell-McCaffrey df;
  - `InferenceAllSimpleAverageDiff`: unchanged on a design without clusters
    (its own Welch interval; its unpooled SE is already HC2), CR2 with the
    Bell-McCaffrey df on cluster and KK-pair designs
    (DECISION-v1.1.0-TODO-294t).
  `InferenceAllSimpleMeanDiffPooledVar` keeps its pooled SE (DECISION-v1.1.0-TODO-295):
  `"auto"` resolves to `se = "classical"` with the t(n - 2) reference (on a
  cluster design to its own Wald, which warns that it ignores the clusters);
  its numbers are unchanged except with a single subject in an arm, where the
  pooled `"classical"` SE is defined and its own Wald returned NA. Every other class keeps its own SE until its robust
  type ships. Estimates, likelihood-ratio / score / gradient tests, exact tests
  and resampling procedures are unchanged, as are `InferencePropGCompMeanDiff`'s
  default interval and test (its native asymptotic procedure). The resolved type is shown by
  `procedure_used()`. To get the previous numbers, pass
  `procedure = edi_wald(se = "class_default")`; `edi_wald(se = "classical")`
  gives the `summary(lm())` / `summary(glm())` SE.
  The no-argument `get_summary()` table of these classes follows the same
  default (DECISION-v1.1.0-TODO-294u): every coefficient row's SE is the square
  root of the diagonal of the same sandwich covariance (HC2, or CR2 on cluster /
  KK-pair designs), with the default df as the reference for every row, and a
  header line names the SE type and reference distribution; the treatment row
  equals `compute_se()`, `compute_pval()` and `compute_ci()`. It replaces the
  printed `summary(lm())` / `summary(glm())` output there. Classes whose default
  is their own SE print their table as before.
  The KK classes whose units are correlated within pairs (tier 4) take the
  cluster-robust types per call on KK designs, with the pairs (reservoir
  subjects as singletons) as clusters (v1.1.0-TODO-294): `edi_wald(se = "CR0")`
  (no small-sample factor), `"CR0b"` (times G / (G - 1)), `"CR1"` (times
  G / (G - 1) (n - 1) / (n - k)), and where the fit has a weighted hat matrix
  `"CR2a"`, `"CR2"` / `"CR2b"` (clubSandwich's form; for the GEE classes with the
  exchangeable working covariance, as `clubSandwich::vcovCR()` on a
  `geepack::geeglm()` fit) and `"CR3"` (Mancl-DeRouen for GEE), with
  `df = "clusters"` (t(G - 1)) or, for CR2, `"bell_mccaffrey"`. CR0 to CR3:
  `InferenceIncidKKGEE`, `InferencePropKKGEE`, `InferenceCountPoissonKKGEE`,
  `InferenceIncidKKModifiedPoisson`, `InferenceIncidKKGCompRiskDiff`,
  `InferenceIncidKKGCompRiskRatio` (delta method, log scale),
  `InferenceIncidKKCondLogitOneLik` and `InferenceOrdinalKKCondAdjCatLogitRegr`
  (each difference row, hence each pair, its own cluster); CR0 and CR1 only (no
  hat matrix): `InferenceOrdinalKKGEE`, `InferenceCountKKCondPoissonOneLik`,
  `InferenceCountKKHurdlePoissonOneLik`, `InferenceContinKKRobustRegrOneLik`,
  `InferenceSurvivalKKWeibullMarginal`, `InferenceSurvivalKKLWACoxPHOneLik` and
  `InferenceSurvivalKKStratCoxPHOneLik`. On these classes `CR0` equals the class's
  own SE where that SE is already the pair-cluster sandwich (the binomial KK
  GEEs, the ordinal KK GEE, the KK modified Poisson and G-computation classes,
  the KK Weibull marginal and LWA Cox classes). HC types and `"classical"` are
  not offered there. Their default `edi_wald()` on KK designs is now CR2 with
  the Bell-McCaffrey df where CR2 is offered, else CR1 with t(G - 1)
  (DECISION-v1.1.0-TODO-294), so their Wald SEs, intervals and p-values change;
  on a design without pairs they keep their own SE. `InferenceCountPoissonKKGEE`
  keeps its own Wald by default while its standard error is being decided.
  The random-effects KK classes (`InferenceContinKKGLMM`, `InferenceCountKKGLMM`,
  `InferencePropKKGLMM`, `InferenceOrdinalKKGLMM`, the four `InferenceOrdinalKKCLMM*`
  classes, both `InferenceSurvivalGLMMWeibullFrailty*OneLik` classes and
  `InferenceIncidKKCondLogitGLMMOneLik`) take the same cluster-robust types per
  call, a cluster sandwich on each pair's (or reservoir subject's) score of the
  marginal likelihood with the treatment coefficient still conditional (CR0, CR0b
  and CR1; CR0 to CR3 for the linear mixed model, whose GLS sandwich equals
  `clubSandwich::vcovCR()` on `lme4::lmer(REML = FALSE)`, and for
  `InferenceIncidKKCondLogitGLMMOneLik`, a logistic fit on independent rows), and
  their default `edi_wald()` on KK designs is now CR2 with the Bell-McCaffrey df
  for those two and CR1 with t(G - 1) for the others, except
  `InferenceCountKKGLMM`, which keeps its own SE by default (below).
  The likelihood and M-estimator classes without a hat matrix (tier 3:
  `InferencePropBetaRegr`, `InferencePropZeroOneInflatedBetaRegr`,
  `InferenceCountHurdlePoisson`, `InferenceCountHurdleNegBin`,
  `InferenceCountZeroInflatedPoisson`, `InferenceCountZeroInflatedNegBin`, the
  eight ordinal regressions `InferenceOrdinalPropOddsRegr`,
  `InferenceOrdinalPartialProportionalOddsRegr`, `InferenceOrdinalAdjCatLogitRegr`,
  `InferenceOrdinalContRatioRegr`, `InferenceOrdinalCloglogRegr`,
  `InferenceOrdinalCauchitRegr`, `InferenceOrdinalOrderedProbitRegr`,
  `InferenceOrdinalStereotypeLogitRegr`, `InferenceOrdinalGCompMeanDiff` (delta
  method), `InferenceContinRobustRegr`, `InferenceSurvivalWeibullRegr`,
  `InferenceSurvivalCoxPHRegr`, `InferenceSurvivalStratCoxPHRegr` and
  `InferenceSurvivalDepCensTransformRegr`) take `edi_wald(se = "HC0")` (the
  score sandwich over every estimated parameter; for Cox the Lin-Wei robust
  variance of `survival::coxph(robust = TRUE)`), `"HC1"` (times n / (n - k), k
  the number of estimated parameters) and `"classical"` (the inverse observed
  information; not on robust regression, whose bread is not a variance), and on
  cluster and KK designs `"CR0"`, `"CR0b"` and `"CR1"`; HC2 to HC5, CR2 and CR3
  need a hat matrix and are refused. Their default `edi_wald()` is now HC1 with
  the normal reference, and CR1 with t(G - 1) on cluster and KK designs, so
  their Wald SEs, intervals and p-values change (`edi_wald(se =
  "class_default")` gives the old numbers); a fit with no sandwich (a
  zero-inflated negative binomial fit whose zero part is on a separation ridge,
  the interval-censored Cox fit) keeps its own SE by default and gives `NA`, with
  the reason, for a named sandwich type. `InferenceCountZeroInflatedNegBin`'s
  own SE is the model-based one, as before: it used to try a sandwich that
  handled only Poisson scores and fell back to the model covariance without
  saying so; its robust SE is now `"HC0"` / `"HC1"` from the negative-binomial
  scores.
  The quantile-regression classes (`InferenceContinQuantileRegr`,
  `InferencePropQuantileRegr`, `InferenceContinKKQuantileRegrOneLik`,
  `InferencePropKKQuantileRegrOneLik`) take `edi_wald(se = "CR0")`, `"CR0b"` and
  `"CR1"` on cluster and KK designs: the cluster sandwich of Parente and Santos
  Silva (2016), subgradient scores summed per cluster with a kernel-density
  bread, by default with the Gaussian kernel and Hall-Sheather bandwidth of
  `quantreg::summary.rq(se = "ker")`; the new `edi_wald()` arguments
  `quantile_kernel = "uniform"` (the kernel of Stata's `qreg2`) and
  `quantile_bandwidth = "bofinger"` choose the alternatives. Their default
  `edi_wald()` on cluster and KK designs is now CR1 with t(G - 1), so their Wald
  SEs, intervals and p-values there change; on a design without clusters they
  keep their own `"nid"` SE (`edi_wald(se = "class_default")` gives the old
  numbers everywhere).
  The score and likelihood-ratio tests of the same rule's likelihood classes are
  now robust by default (DECISION-v1.1.0-TODO-294d): `edi_asymp(variance = "auto")`
  resolves to `"robust"` for the score and likelihood-ratio tests of
  `InferenceCountZeroInflatedPoisson`, `InferenceCountHurdleNegBin`,
  `InferencePropBetaRegr`, `InferencePropZeroOneInflatedBetaRegr`, the seven
  ordinal regressions, `InferenceSurvivalWeibullRegr`, `InferenceSurvivalCoxPHRegr`
  and `InferenceSurvivalStratCoxPHRegr`, each of which passed a null-size check at
  n = 50 and 200 with and without covariates (robust size 0.011-0.077; the
  model-based tests reached 0.15-0.18 for the zero-inflated Poisson and 0.08 for
  the Weibull score test without covariates), so their p-values and intervals
  change; `edi_asymp(variance = "model")` gives the old numbers. The gradient and
  Bartlett-corrected tests stay model-based, and `InferenceCountHurdlePoisson`
  keeps its robust default for all three tests.
  The studentized bootstrap follows the same default
  (DECISION-v1.1.0-TODO-294ar): with `se = "auto"`,
  `edi_bootstrap(type = "studentized" | "bootstrap-t" | "symmetric-percentile-t")`
  and `edi_rand_bootstrap(type = "studentized" | "symmetric-percentile-t")` now
  divide by the SE that a bare `edi_wald()` uses for the class and design (HC2 or
  HC1; CR2 or CR1 on cluster and KK designs), so their p-values and intervals
  change; `se = "class_default"` gives the old numbers. The default bootstrap
  types (percentile and BCa) divide by no SE and are unchanged, and the Bayesian
  bootstrap keeps the class's own SE. In a null calibration at n = 50 (323 data
  sets, bootstrap-t, with covariates) the size at 0.05 was 0.050 for OLS (0.043
  before), 0.053 for logistic regression (0.077), 0.062 for beta regression
  (0.056) and 0.029 for the KK GEE (0.025; the 239
  data sets with a p-value). HC2 grows on nearly separated
  resamples, so a logistic interval on a small sample is `NA` (wider than EDI's
  stability cap) a little more often: 6 of the 323.
  `InferenceAllSimpleMeanDiffPooledVar`'s studentized bootstrap intervals now
  divide each resample by the pooled SE its Wald interval uses; they used the
  unpooled one.

* **Robust score and likelihood-ratio tests on more likelihood classes**
  (v1.1.0-TODO-294). `edi_asymp(test = "score" | "lik_ratio", variance = "robust")`
  is now offered by `InferenceCountHurdleNegBin`, `InferencePropBetaRegr`,
  `InferencePropZeroOneInflatedBetaRegr`, the ordinal regressions
  (`InferenceOrdinalPropOddsRegr`, `InferenceOrdinalOrderedProbitRegr`,
  `InferenceOrdinalCauchitRegr`, `InferenceOrdinalCloglogRegr`,
  `InferenceOrdinalAdjCatLogitRegr`, `InferenceOrdinalContRatioRegr`,
  `InferenceOrdinalStereotypeLogitRegr`), `InferenceSurvivalWeibullRegr`,
  `InferenceSurvivalCoxPHRegr` and `InferenceSurvivalStratCoxPHRegr`, besides
  `InferenceCountHurdlePoisson` and `InferenceCountZeroInflatedPoisson`. The
  robust score test is the generalized score test of Boos (1992) with the
  sandwich variance of the tested coefficient at the null-restricted fit, and the
  robust likelihood-ratio test multiplies the likelihood ratio by the model-based
  over the robust variance of that coefficient (Kent 1982); both use the fit's
  per-unit scores (for the Cox classes the Lin-Wei score residuals). The
  gradient test stays model-based on the new classes (`variance = "robust"` is
  refused there; a robust gradient test is planned for EDI v1.2.0), and the
  Bartlett-corrected likelihood ratio stays model-based everywhere. A robust
  p-value that cannot be computed on a degenerate fit (a nil or singular
  sandwich variance) now falls back to the model-based p-value, and the result's
  diagnostics report `variance_used = "model"` and why. On these classes
  `variance = "auto"` resolves per class and per test (see below for which ones
  default to robust). `InferenceCountZeroInflatedNegBin` and the random-effects
  classes `InferenceCountKKGLMM`, `InferenceOrdinalKKGLMM`,
  `InferenceContinKKGLMM`, `InferencePropKKGLMM`,
  `InferenceSurvivalGLMMWeibullFrailtyNormalOneLik` and
  `InferenceSurvivalGLMMWeibullFrailtyLoggammaOneLik` offer the robust score and
  likelihood-ratio tests too, with `variance = "auto"` still model-based. The
  random-effects classes use per-cluster scores and the same CR1 sandwich as
  `edi_wald(se = "CR1")`; a ZINB fit whose zero part is on a separation ridge
  has no robust p-value and reports the model-based one.

* **`InferenceOrdinalKKGLMM` integrates the pair random intercept on 60 nodes**
  (alters results). It used 20 Gauss-Hermite nodes; every fit, null fit, sandwich,
  score randomization and resampling refit now uses 60, as `InferenceOrdinalKKCLMM`
  does. The 20-node likelihood has false optima when the random-intercept standard
  deviation is large: in one 50-subject data set a single leave-one-pair-out refit
  went to -167 and made the jackknife SE 160.7; it is now 0.87. A fixed 60-node rule is
  still inaccurate at a very large SD, so extreme refits remain possible in small
  samples. A fit takes about twice as long. Estimates move little otherwise
  (at most 0.057 in 78 data sets with a true random-intercept SD of 2)
  (DECISION-v1.0.7-TODO-244b).

* `InferenceOrdinalKKGLMM` keeps a valid estimate when the fit gives no usable model
  standard error. It used to return `NA` for the estimate too. Wald standard errors,
  p-values and intervals are then `NA`, with an `edi_wald_unavailable_warning` and the
  reason `"kk_glmm_standard_error_unavailable"`, as in the KK CLMM classes. A failed,
  diverged or separated fit is still refused (DECISION-v1.0.7-TODO-244).

* `InferenceCountKKGLMM`'s default `edi_wald()` is its own SE, the larger of the model SE
  and the one-step delete-one-pair jackknife SE, with a normal reference. Studentized
  bootstrap and randomization-bootstrap procedures with `se = "auto"` follow it. The
  studentized bootstrap now uses that SE in every replicate; the replicates used to take the
  model SE alone, which made the interval too wide. During
  this development version the default was CR1 with t(G - 1), whose nominal 95% intervals
  missed the true effect 13.8% of the time at a random-intercept SD of 2 and 100
  subjects, against 4.1% for this SE. `"CR0"` and `"CR1"` stay available per call.
  `InferenceCountKKCondPoissonOneLik` and `InferenceCountKKHurdlePoissonOneLik` keep CR1
  (DECISION-v1.1.0-TODO-294ak).

* **`InferenceCountZeroInflatedPoisson`'s gradient test is robust by default**,
  like its score and likelihood-ratio tests and like
  `InferenceCountHurdlePoisson`'s gradient test (v1.1.0-TODO-337).
  `edi_asymp(test = "gradient")` p-values and intervals of this class change:
  they are now scaled by the sandwich variance (Kent 1982). On overdispersed real
  counts (`hnp::cbb`, n = 192, re-randomized) the model-based gradient test
  rejected a true null 86-88% of the time at a nominal 5% level, the robust one
  5%. `variance = "model"` restores the old results.

* A randomization interval (`compute_ci()` with `edi_randomization()`) now
  needs `2 / (r + 1) < alpha`, that is `r > 2 / alpha - 1` (40 at
  `alpha = 0.05`, 200 at `alpha = 0.01`; the default 1999 draws for an
  interval cover any `alpha` above 0.001), and otherwise stops with an `edi_invalid_argument`
  error naming the minimum, before any draws. With fewer draws the smallest
  attainable two-sided p-value, `2 / (r + 1)`, is not below `alpha`, so no
  shift can be rejected: the
  refit statistic used to return the edge of its search range as if it were a
  finite interval (with only a message), and the score statistic returned
  `(-Inf, Inf)`. p-values are unaffected. The score interval also fails
  (honouring `on_search_failure`) when fewer than 10 draws are usable.

* **The score statistic is now the default randomization statistic**
  (v1.1.0-TODO-300, DECISION-v1.1.0-TODO-300w). `compute_pval()` and
  `compute_ci()` with `edi_randomization()` (`statistic = "auto"`) use the
  score for the treatment effect at the null fit wherever the class offers it:
  the model is fit once under the null and each redraw is one inner product
  instead of a refit. Both statistics give exact tests under the sharp null;
  the p-values and intervals change, and they are much faster (e.g. about
  600-3,000x for the KK CLMM classes). The refit statistic is still used where
  the score is not offered for the call: `type = "Zhang"`, a non-raw
  `estimate_type`, a nonzero `delta` or the interval for classes whose score
  has no shifted null (Cox), the hurdle classes' interval, marginal estimands
  at a nonzero `delta`, a one-sided stereotype-logit p-value, replay designs
  other than KK21 at `delta = 0`, and supplied draws with their own pairings.
  `edi_randomization(statistic = "estimate")` gives the previous default. The
  result's procedure names the statistic used.

* **`InferenceSurvivalKKRankRegrOneLik`'s default randomization p-values and
  intervals change**: the class now offers the score statistic, so
  `edi_randomization()` (`statistic = "auto"`) uses it, as the other model
  classes do. The smoothed Gehan rank regression is fitted once without the
  treatment and each redraw is one inner product, instead of a refit per redraw.
  The test is exact under the same sharp null, its p-values are close to the
  refit's, and it is far faster (one fit instead of `r` fits, each quadratic in
  `n`). `edi_randomization(statistic = "estimate")` gives the previous p-values
  and intervals. KK21stepwise replay designs, and KK21 replay designs at a
  nonzero `delta` or for an interval, still use the refit statistic. The estimate
  and the Wald and bootstrap results are unchanged.

* The Gehan rank-regression fits behind `InferenceSurvivalKKRankRegrOneLik` and
  `InferenceSurvivalKKRankRegrIVWC` are about 7 times faster at n = 1000 and 2 to
  3 times faster at n = 50, with the same results up to rounding.

* `InferenceSurvivalKKRankRegrOneLik` and `InferenceSurvivalKKRankRegrIVWC`: a
  Gehan rank-regression fit that starts at or next to its solution is no longer
  reported as not converged, which could give `NA` refit randomization p-values.

* `InferenceCountKKCondPoissonOneLik` rebuilds treated-minus-control
  covariates for each estimate-based randomization draw. Its joint fit
  retries failed warm starts cold and requires convergence before accepting
  the treatment estimate (v1.0.7-TODO-258).

* `InferencePropBetaRegr` and `InferencePropZeroOneInflatedBetaRegr`: the
  asymptotic score test (`edi_asymp(test = "score")`) and the score CI now use
  the expected (Fisher) information at the null fit (Ferrari and Cribari-Neto
  2004) by default. Before, they used the observed information, which inflated
  the statistic and over-rejected: on an n = 48 example the score statistic
  falls from 69.97 to 18.39 (likelihood ratio 23.45), and on 2,000 null draws
  (n = 48, beta responses, two covariates) the rejection rate at 0.05 falls
  from 0.083 to 0.062 (likelihood ratio 0.068; zero/one-inflated beta with 8%
  exact 0s and 1s: 0.083 to 0.060, 1,000 draws). The C++
  fits return the expected information as a new `expected_information` field;
  `fisher_information`, `vcov`, the Wald standard error and the Wald and
  likelihood-ratio tests are unchanged (still observed information).
  `information = "fisher"` is now accepted for both classes and is what
  `"auto"` resolves to; `information = "observed"` gives the old score test
  (DECISION-v1.1.0-TODO-306; v1.1.0-TODO-306).

* `InferenceCountHurdleNegBin`: the asymptotic score test and score CI now use
  the expected information of the zero-truncated negative-binomial count part
  at the null fit (the observed information averaged over y, computed in C++)
  by default. Before, they used the observed information and over-rejected: on
  300 null draws (n = 50, NB(size 2) counts) the rejection rate at 0.05 falls
  from 0.135 to 0.054 (likelihood ratio 0.071, Wald 0.083). The C++ fits return
  it as a new `expected_information` field, and their `fisher_information`
  field, which held the observed matrix, now holds it too; `observed_information`,
  the Wald standard error and the Wald and likelihood-ratio tests are unchanged.
  `information = "fisher"` is now accepted and is what `"auto"` resolves to;
  `information = "observed"` gives the old score test
  (DECISION-v1.1.0-TODO-311a; v1.1.0-TODO-311).

* `InferenceIncidLogBinomial` and `InferenceIncidBinomialIdentityRiskDiff`: the
  asymptotic score test and score CI now use the expected (Fisher) information
  X'WX, W = (dmu/deta)^2 / (mu (1 - mu)) (mu / (1 - mu) for the log link,
  1 / (mu (1 - mu)) for the identity link), at an interior null fit by default.
  At a null fit on the boundary of the parameter space (a fitted probability at
  0 or 1 that binds) the Kuhn-Tucker information is kept, as before. On 300 null
  draws (n = 50) the rejection rate at 0.05 falls from 0.084 to 0.040 for the log
  link (likelihood ratio 0.043) and from 0.060 to 0.044 for the identity link
  (likelihood ratio 0.054). The likelihood-ratio test is unchanged.
  `information = "fisher"` is now accepted and is what `"auto"` resolves to;
  `information = "observed"` gives the old score test
  (DECISION-v1.1.0-TODO-311b; v1.1.0-TODO-311). The class's own Wald standard
  error (`edi_wald(se = "class_default")`, its interval and p-value, under
  `information = "auto"` or `"observed"`) is now the inverse observed
  information at the maximum-likelihood estimate, as for the other likelihood
  classes, instead of the Fisher-scoring fit's expected information
  (`glm()`'s convention): 0.26632 -> 0.25546 (log link) and 0.13369 -> 0.13550
  (identity link) on an n = 48 example. `edi_wald(information = "fisher")`
  gives the expected-information standard error. At a maximum-likelihood
  estimate on the boundary the standard error, and the rules for the Wald
  result there, are unchanged (DECISION-v1.1.0-TODO-311g).

* `InferenceIncidProbitRegr`: the observed information is now the observed
  information of the probit log-likelihood (minus its Hessian, which depends on
  y); before, it was the expected information. The Wald standard error (always
  on the observed information) and `edi_asymp(test = "score", information =
  "observed")` move slightly (on an n = 48 example the observed-information score
  statistic is 0.4133, the expected-information one 0.4165). The default score
  test, on the expected information, does not change
  (DECISION-v1.1.0-TODO-311d; v1.1.0-TODO-311). The class's own (model-based)
  standard error now also inverts the observed information
  (`fast_probit_regression_with_var_cpp()`'s `ssq_b_j` / `ssq_b_2`), so the
  reported SE, the Wald interval and the p-value agree (0.38468 -> 0.38378 on
  the n = 48 example); the fit's `fisher_information` stays the expected
  information. The weighted refit behind the Bayesian / weighted bootstrap
  (`fast_probit_regression_weighted_cpp()`) now returns the weighted observed
  information, and its per-draw standard error (studentized / bootstrap-t
  intervals) inverts it. The Python `edi_kernels.fast_probit_regression`
  returns `observed_information` and computes `vcov` / `ssq_b_2` from it, as R
  does (DECISION-v1.1.0-TODO-311e).

* `edi_wald(se = "classical")` on `InferenceIncidProbitRegr`,
  `InferenceIncidLogBinomial` and `InferenceIncidBinomialIdentityRiskDiff` is
  `summary(glm())`'s standard error (the inverse expected information X'WX)
  again, as `?edi_wald` documents, and no longer the class's own standard error,
  which now inverts the observed information (`se = "class_default"`). For a
  short time in this development version "classical" followed the class SE; it
  matches `summary(glm(family = binomial(link = "probit" / "log" /
  "identity")))` to 1e-7 again (on one test fit 0.344591 -> 0.344499 for
  probit, 0.374923 -> 0.375202 for log-binomial, 0.121386 -> 0.121141 for
  identity-binomial; the HC / CR types are unchanged).

* Documentation: `InferenceSurvivalWeibullRegr`,
  `InferenceSurvivalGLMMWeibullFrailtyNormalOneLik` and
  `InferenceSurvivalGLMMWeibullFrailtyLoggammaOneLik` now say that their score
  test, on the observed information, over-rejects in small samples (300 null
  draws, n = 50, about 20% censoring: 0.127, 0.083 and 0.087 at 0.05, against
  0.080, 0.053 and 0.073 for the likelihood-ratio test) and recommend the
  likelihood-ratio test or `lik_ratio_bartlett_approx`. No result changes; an
  expected-information score test is planned (v1.4.0-TODO-23;
  DECISION-v1.1.0-TODO-311c).

* Explicit BCa inference on two-block fixed blocking designs returns an
  unavailable result with a classed warning. Request the percentile bootstrap
  separately where supported.

* `edi_wald()` with the class's own standard error (`se = "auto"` or
  `"class_default"`) on `InferenceIncidNewcombeRiskDiff` is now refused by
  `compute_ci()`, `compute_pval()` and `compute_se()` with an
  `edi_unsupported_procedure` error (reason
  `wald_no_standard_error_use_native`), instead of returning `NA` with
  "standard error is unavailable" and a warning. The class has no standard
  error: its interval is Newcombe's hybrid score interval, which is
  `edi_asymp(test = "native")` and what `procedure = "auto"` gives (as the
  1.0.x `compute_asymp_*()` did); `compute_se()` with `"auto"` is the
  jackknife SE. `get_supported_values("wald", "se")` lists `"jackknife"` only:
  the jackknife-Wald (`edi_wald(se = edi_jackknife())`) is unchanged. The 1.0.x
  `compute_wald_*()` stopped with an unclassed "must implement
  get_standard_error()" error (DECISION-v1.1.0-TODO-299al; v1.1.0-TODO-299).

* New inference capability `asymptotic_inference`: the class offers
  asymptotic inference through `edi_asymp()` (its own asymptotic test,
  `test = "native"`, or the log-rank test). `edi_asymp(test = "native")` and
  `edi_asymp(test = "log_rank")` now check it, and `inf$supports()`,
  `inf$capabilities()` and `run_all_inference()`'s asymptotic default use it.
  Before, the `wald` capability meant both "the class has a Wald standard
  error" and "asymptotic inference is offered"; now `wald` means only the
  first. Every class that had `wald` also has `asymptotic_inference`, except
  `InferenceIncidNewcombeRiskDiff`. Newcombe's interval has no standard
  error, so for that class `supports("wald")` is now `FALSE` and
  `supports("asymptotic_inference")` is `TRUE`. Its default procedure is
  still its own Newcombe interval (`edi_asymp(test = "native")`).
  `edi_wald(se = edi_jackknife())` still works, and `edi_wald()` with the
  class's own SE is still refused (reason `wald_no_standard_error_use_native`).
  A class without asymptotic inference now refuses `edi_asymp(test = "native")`
  with registry reason `asymptotic_inference_not_supported` (was
  `wald_not_supported`). The internal class-support field `wald_unavailable`
  is removed: a class with `asymptotic_inference` and without `wald` has no
  Wald SE (DECISION-v1.1.0-TODO-299am; v1.1.0-TODO-299).

* Randomization and bootstrap-randomization tests on an ordinal response now
  refuse a nonzero `delta`, and their intervals are refused, with an
  `edi_unsupported_procedure` error (reason
  `rand_shift_undefined_for_response_type`): ordinal levels have no sharp-null
  shift, and 1.0.x shifted them additively as if they were numbers
  (DECISION-v1.1.0-TODO-299ah; v1.1.0-TODO-299). `delta = 0` p-values are
  unchanged. Every other response type keeps the 1.0.x shift.

* `compute_ci(procedure = edi_wald())` and `compute_pval(procedure = edi_wald())`
  now use the same standard error as `compute_se(procedure = edi_wald())` on
  two classes where they did not (v1.1.0-TODO-305). The 1.0.x
  `compute_wald_confidence_interval()` / `compute_wald_two_sided_pval()` change
  with them and now agree with `compute_asymp_confidence_interval()` /
  `compute_asymp_two_sided_pval()`.
  - `InferencePropZeroOneInflatedBetaRegr` under
    `estimand = "marginal_mean_diff"`: the interval and p-value used the
    conditional treatment coefficient's standard error instead of the
    delta-method standard error of the marginal mean difference (on one
    simulated trial, [-0.073, 0.315] and p = 0.22 instead of [0.048, 0.194] and
    p = 0.0012). Where the delta-method standard error is unavailable (for
    example, no responses at 0 or 1) the interval and p-value are now `NA` with
    that reason instead of being formed from the conditional standard error.
  - `InferenceSurvivalCoxPHRegr` with a diverged nuisance coefficient: when the
    treatment variance is not stable, the Wald interval and p-value are now
    `NA` with the reason `coxph_treatment_variance_unstable`, as
    `compute_asymp_confidence_interval()` already was (DECISION-v1.0.7-TODO-240),
    instead of a finite interval from the plain inverse of the near-singular
    information matrix.

* Under the unified verbs (`compute_se()`, `compute_pval()`, `compute_ci()`),
  a Wald-type quantity whose standard error is missing, zero or not finite is
  now an `NA` result whose `attr(, "nonestimable_reason")` says why (for
  example `"standard error is zero (no_outcome_variation_within_arms)"`), in
  every family: `edi_wald()` with the class SE or the jackknife SE,
  `edi_jackknife()` and the class's own asymptotic test
  (`edi_asymp(test = "native")`). Classes whose Wald interval or p-value used
  to stop with "must implement get_standard_error() to support Wald-type
  inference" (or the partial proportional-odds "could not compute a finite
  model-based standard error") now return `NA` with that reason, among them
  `InferenceOrdinalKKCondAdjCatLogitRegr`,
  `InferenceContinKKOLSIVWC`, `InferenceOrdinalRidit` and
  `InferenceSurvivalRestrictedMeanDiff` on data where the SE is unavailable.
  A zero standard error from `compute_se()` is also `NA` with a reason.
  Argument errors and refusals still raise (DECISION-v1.1.0-TODO-272d).

* `compute_se()` (and `compute_se(edi_wald())`) now returns the standard error
  the class's own Wald interval and p-value use for `InferenceIncidWald` (the
  unpooled two-proportion SE; it returned the Welch SE with n - 1 variances, so
  the interval's half-width was about 1.92, not 1.96, times `compute_se()`),
  and for `InferenceIncidCMH` and `InferenceIncidExtendedRobins` (their block
  SE; on a fresh object `compute_se()` returned the Welch SE, and the class SE
  only after a Wald interval or p-value had run). The Wald intervals and
  p-values themselves are unchanged; on `InferenceIncidWald` a Wald interval
  or p-value with an explicit `df` now uses the unpooled SE (v1.1.0-TODO-294).

* `InferencePropGCompMeanDiff`'s model-based variance fallbacks (`"model_based"`,
  `"model_based_fd"`, `"model_based_strong_clip"` and `"model_based_fd_strong_clip"`
  in `variance_fallback_methods`) now scale the working fractional-logit fit's
  inverse information by its Pearson dispersion (quasi-binomial), the same
  covariance `edi_wald(se = "classical")` uses, so the class's two model-based
  standard errors agree. They used the unscaled Bernoulli information, which
  overstates the variance of a fractional response: 2.5 to 3.5 times the
  sandwich SE in our examples. Results change only when the default
  robust-first cascade falls through to a model-based entry, or when you select
  one; clipping and the 0.25 weight cap are unchanged (DECISION-v1.0.6-TODO-371,
  v1.0.7-TODO-155).

* `InferenceIncidBinomialIdentityRiskDiff`'s own Wald confidence interval and
  p-value (`edi_wald()`, `se = "class_default"`, either estimand) are now `NA`
  when the covariate-adjusted maximum-likelihood estimate is on the boundary of
  the parameter space (a fitted probability within 1e-6 of 0 or 1). The reason
  `wald_mle_on_parameter_space_boundary` is recorded and a warning (class
  `edi_wald_mle_boundary_unavailable`) points to the likelihood-ratio test and
  interval, as on `InferenceIncidLogBinomial` and for every other `edi_wald(se = )`
  type. In a five-covariate null study the adjusted Wald test rejected 13.7% of
  boundary fits at n = 50 (7.2% at n = 200). The estimate and its standard error
  are still reported. The treatment-only model is unchanged: its boundary is an
  arm whose responses are all 0 or all 1 (DECISION-v1.0.7-TODO-7b, v1.0.7-TODO-7).

* `InferenceIncidLogBinomial`'s likelihood confidence intervals (score,
  gradient, likelihood-ratio and Bartlett-corrected likelihood-ratio) are now
  `NA` when their test inversion fails on a boundary-MLE fit (a fitted probability
  within 1e-6 of 1). It used to return the Wald interval with a fallback warning,
  although the class's Wald interval is itself `NA` there. The reason
  `<test>_ci_inversion_failed_at_boundary_mle` (e.g. `lik_ratio_ci_inversion_failed_at_boundary_mle`) is recorded and a warning
  (class `edi_lik_ci_wald_fallback_withheld`) points to the parametric-bootstrap
  interval, `compute_ci(procedure = edi_param_bootstrap())`. The root search
  still starts from the Wald bounds, and interior fits keep the Wald fallback.
  In a null study the fallback was returned in 64 of 321 boundary fits at n = 50
  (DECISION-v1.0.7-TODO-7a and DECISION-v1.1.0-TODO-294s, v1.0.7-TODO-7).

* Under the unified verbs, `seed = "auto"` (the default of every resampling
  spec: `edi_bootstrap()`, `edi_subsampling()`, `edi_randomization()`,
  `edi_rand_bootstrap()`, `edi_param_bootstrap()`, `edi_asymp()`) resolves to
  the inference object's seed (`set_seed()` or its constructor's `seed`), else
  the design's `seed`, else one integer drawn from the session RNG the first
  time any inference object on the design needs it, stored on the design and
  reused by every later call of every inference object on it (see the next
  item). A seeded design therefore reproduces its bootstrap, subsampling and
  randomization results whatever the global RNG state, and the call leaves
  `.Random.seed` unchanged, as randomization already did in 1.0.x
  (v1.0.5-TODO-112). Bootstrap and subsampling results on a seeded design with
  no inference seed change from 1.0.x, which drew them from the global stream
  (DECISION-v1.1.0-TODO-299ag).

* With no seed on the inference object or on the design, `seed = "auto"` now
  draws one seed per design, not one per inference object: the first
  resampling call of any inference object on the design draws it from the
  session RNG and stores it on the design, and every inference object on that
  design uses it. Unseeded randomization, bootstrap, subsampling and other
  resampling results change. Why: the design caches its randomization draws
  under the seed, so with a seed per object every class analysing one design
  regenerated all its draws (about 50 seconds per class at
  n = 1000 on `DesignFixedGreedy`), and each class's randomization test used
  different assignments. Now the draws are made once and shared, and classes
  on one design are tested against the same assignments, so their p-values
  differ only through their statistics, as on a seeded design and as in 1.0.x,
  where unseeded draws were cached on the design and shared. A copy made with
  the design's `duplicate()` keeps the stored seed. To get independent draws
  per analysis (the previous development-version behaviour), give each
  inference object its own seed with `set_seed()` or its constructor's `seed`,
  or pass `seed =` in the procedure spec (e.g. `edi_randomization(seed = 5)`);
  either overrides the design's seed. `InferenceSuite$run_all_inference()`
  still seeds each task from its own seed (DECISION-v1.1.0-TODO-328,
  v1.1.0-TODO-328).

* Under the unified verbs, data warnings that 1.0.x raised once per object
  (estimate on the boundary, cluster independence, a dropped covariate column,
  no zero inflation, high dimension for the randomization bootstrap) are raised
  once per resampling call (`edi_bootstrap()`, `edi_jackknife()` bias
  correction, `edi_randomization()`, `edi_param_bootstrap()`), because each
  such call runs on an isolated copy of the object; a repeated call answered
  from the memo raises the original call's warnings again. The estimate,
  `edi_wald()` and `edi_asymp()` calls still warn once per object, and no
  warning repeats per draw (DECISION-v1.1.0-TODO-299af).

* Every verb (`compute_estimate()`, `compute_se()`, `compute_pval()`,
  `compute_ci()`, `get_summary()`) takes a `fit` argument naming how the model
  is fitted, as a spec object. `edi_ml()` (plain maximum likelihood) is the
  default and the only fit in this release; it changes no result. Penalized
  and adjusted-score fits follow later (DECISION-v1.1.0-TODO-5i).

* The KK GEE and KK GLMM classes no longer fall back to `geepack` or
  `glmmTMB` when their internal C++ fit does not converge; the estimate is
  `NA` (reasons `"kk_gee_fit_failed"`, `"kk_glmm_fit_failed"`). This covers
  `InferenceCountPoissonKKGEE`, `InferenceIncidKKGEE`, `InferencePropKKGEE`,
  `InferenceContinKKGLMM`, `InferenceCountKKGLMM` and the unweighted fits of the KK
  conditional-Poisson classes, on the observed data and in every randomization,
  bootstrap and jackknife refit. Results change only where a fallback used to
  rescue a fit. Under logistic separation the KK GEE estimate is now `NA` (it was
  the huge coefficient where geepack stopped), still with one
  `edi_logistic_separation_warning` and reason `"kk_gee_logistic_separation"`
  (jackknife: `"jackknife_full_data_separation"`). The fallbacks could hang the
  R session (geepack loops forever on some near-separated data; no `maxit` bounds
  it) or cost about a second per randomization draw while mostly failing to
  converge (v1.1.0-TODO-302, v1.1.0-TODO-304). `use_rcpp = FALSE` still fits with
  `geepack` / `glmmTMB`.

* When a randomization confidence interval's search cannot bracket the interval
  and falls back to the Wald (or asymptotic) interval, that interval is now
  computed at the requested level. It used to reuse the search's internal
  starting interval, computed with `2 * alpha`, so a 95% request returned a 90%
  interval. Results change only where the fallback fires; the result's
  diagnostics say when it did (DECISION-v1.1.0-TODO-299r).

* The affected survival, count, ordinal and proportion models now reject
  unusable final fits after search over smaller designs, including treatment-only
  fits. A valid point estimate can still be reported when its variance is
  unavailable (v1.0.7-TODO-223).

* `InferenceCountKKGLMM`, `InferenceCountKKHurdlePoissonOneLik` and
  `InferenceCountKKCondPoissonOneLik` still floor their Wald standard error at a
  pair-clustered robust SE, but the robust SE changes method. It is now a
  CR3-type sandwich: the one-step version of the delete-one-pair jackknife,
  computed in C++ from per-pair score vectors and Hessian blocks at the fitted
  model, with no refits. It used to be the refitted jackknife (one refit per KK
  pair and per reservoir subject). When the random-intercept variance sits at its
  boundary and an information matrix is not positive definite, the random-intercept
  variance is held fixed. Wald SEs, intervals and p-values change slightly: on
  calibration data the new SE has median ratio 0.996 to the jackknife SE (1st to
  99th percentile 0.945 to 1.036), with the same null coverage. Each object's
  floor now costs milliseconds instead of seconds to minutes (n = 1000
  `InferenceCountKKGLMM`: 217 s to 17 ms). The jackknife floor remains only for
  `InferenceCountKKGLMM` fits that fall back to `glmmTMB` (v1.2.0-TODO-269).

* On separated data, modified Poisson, KK conditional-logit IVWC and
  cumulative-link ordinal fits warn and return `NA` for the Wald interval
  and p-value. Cumulative-link likelihood-ratio intervals report why they
  are unavailable. Logistic parametric bootstrap bias correction excludes
  separated refits and counts them in `n_extreme` (v1.0.7-TODO-146).

* `InferenceOrdinalKKGEE` confirms data separation jointly across cutpoints
  before suppressing Wald inference. An overlapping fit can retain its
  standard error when one subject has an extreme fitted cumulative
  probability (v1.0.7-TODO-67).

* `DesignFixedRerandomization` with `objective = "mahal_dist"` now drops
  constant and collinear covariate columns before forming the covariance, on
  every draw path. A constant column kept by the design formula (for example
  `~ x1 + I(x2^0)`) made the fast `obj_val_cutoff` path (even `n`,
  `prob_T = 0.5`) fall back to the `abs_sum_diff` criterion, so it accepted a
  much tighter set of allocations than the other paths for the same cutoff.
  Allocations change only for designs with such a column (v1.0.7-TODO-68).

* `InferenceIncidLogBinomial` (and the other constrained-binomial fits that
  share `fast_log_binomial_regression.cpp`) now reach the constrained MLE when
  more than one subject sits at fitted probability 1. Before, the fit could stop
  holding only one of them, up to about 1e-5 short in log-likelihood, and the
  gradient interval then fell back to the likelihood-ratio interval. Interior
  fits are unchanged bit for bit; boundary fits move slightly toward the MLE
  (v1.0.7-TODO-4).
* KK mixed-model classes (`InferenceOrdinalKKGLMM`, `InferenceOrdinalKKCLMM` and
  the other KK GLMM classes) standardize covariates whose scale is far from 1
  (sd above 100 or below 0.01, or a mean more than 100 standard deviations from
  0) before fitting. The treatment estimate does not depend on that rescaling,
  but the optimizer used to stop short, so these classes returned `NA` on, for
  example, age recorded in thousandths. Ordinary covariates are untouched
  (v1.0.7-TODO-53).

* The rank check that removes linearly dependent columns from a design matrix
  (`create_design_matrix()`, used by OLS, Lin, robust and quantile regression,
  g-computation and others) is now scale-invariant. It used to run on the raw
  columns, so a covariate with a large offset (for example `age + 3e4`) could
  push an independent column below the tolerance, and that column was dropped
  without a word. On `survival::colon`, `InferenceContinOLS` gave 167.94 instead
  of `lm()`'s 163.77. A column whose entries are tiny but independent of the
  others is now kept (v1.0.7-TODO-52).

* `DesignSeqOneByOneKK21` and `DesignSeqOneByOneKK21stepwise` (continuous
  responses and the speed-up paths that use the continuous weights) now give
  the matching weight to a covariate that predicts the responses so far exactly.
  Before, it got the smallest weight (KK21) or none (KK21stepwise), so matching
  ignored the most useful covariate. Once its fit has at least 5 residual degrees
  of freedom, a perfect predictor takes 90% of the weight (all of it when no
  other covariate carries weight), and the others share the remaining 10% by
  their usual weights. Allocations change only on data with a perfect predictor
  (v1.0.7-TODO-50).

* The smoothed randomization bootstrap (`type = "smoothed"`) now uses
  multiplicative noise for survival responses: each resampled time is
  multiplied by `exp(e)`, with `e ~ N(0, sd(log y) / sqrt(n))`. Additive noise on
  raw time made times negative, so on right-censored data
  `InferenceSurvivalWeibullRegr` returned `NA` (22 of 31 draws failed). Smoothed
  survival p-values and intervals move for every survival class (v1.0.7-TODO-48).

* Cluster-robust Cox standard errors now accumulate Breslow risk sets in
  reverse time. A subject with a dominant early hazard can no longer erase
  the later risk sums through rounding when that subject leaves the risk set
  (v1.0.7-TODO-24).

* Randomization tests use the lower empirical 99th percentile of absolute
  null draws and the absolute observed statistic to set the numerical tie
  scale. An extreme refit still contributes to its tail, without widening
  the tie window for the other draws. Samples with at most two finite draws
  retain the previous scale (v1.0.7-TODO-25).

* Greedy, A- and D-optimal, annealing, and rerandomization searches use a
  consistent numerical tie tolerance. Near-tied swaps and candidates use
  stable index order, and a rerandomization candidate within tolerance of
  the configured cutoff is accepted. Seeded allocations can change where the
  search encounters near ties (v1.0.7-TODO-26).

* `DesignSeqOneByOneKK21` and `DesignSeqOneByOneKK21stepwise` use the same
  numerical tie tolerance when they match a new subject. Reservoir distances
  within the tolerance of the smallest count as tied, and the earliest
  reservoir subject wins. A smallest distance within the tolerance of the
  matching cutoff counts as equal to it, so the subject is not matched, as
  with exact equality. With discrete covariates, many distances are
  mathematically equal, and rounding used to split them by one unit in the
  last place, differently on each platform and when the covariate columns
  were reordered. Those allocations and their randomization draws are now
  the same everywhere. Seeded allocations on discrete covariates can change.
  With continuous covariates, the measured gaps are far wider than the
  tolerance, so allocations do not change (v1.0.7-TODO-28).

* `DesignSeqOneByOneKK14` uses that tolerance too, and so do the two KK21
  designs while they still match by the KK14 rule (before enough responses are
  in). When covariates took values on a decimal grid, rounding could pick
  between equally close reservoir subjects, so dividing every covariate by 10
  could change the pairs. Seeded allocations on such covariates can change;
  those on continuous covariates do not (v1.0.7-TODO-28).

* Matched and reservoir means and variances use a fixed summation order.
  Bai adjusted-t results are independent of the input vector's memory
  alignment and can change in their last few bits (v1.0.7-TODO-27).

* Quantile IVWC randomization intervals form the reservoir's null-adjusted
  responses once from the observed assignment and reuse them for each
  permutation. This fixes intervals that could remain unbounded on one side
  when the old test shifted each permuted assignment separately
  (v1.0.7-TODO-33).

* Corrected the negative-binomial dispersion update shared by KK21 and
  KK21stepwise. Count weights and seeded assignments can change when
  `count_use_speedup = FALSE` (v1.0.7-TODO-66).

* `DesignSeqOneByOneKK21stepwise` with `condition_on_ws_for_rand_tests =
  FALSE` now gives exact randomization tests of a nonzero `delta`, and so
  exact randomization confidence intervals. Each draw used to replay the design
  on the observed responses, which is right only for the test of no effect. It
  now replays on the responses implied by the null being tested and by the
  draw's own assignments, regenerating the draws for every `delta`. Tests and
  intervals at a nonzero `delta` change in this (opt-in, slow) mode; the default
  is unchanged (v1.0.7-TODO-226).

* `InferenceCountRobustPoisson` no longer returns `NA` when its
  covariate-adjusted Poisson fit does not converge (e.g. quasi-separation).
  It refits with the same column-drop routine its bootstrap refit already
  used: covariates are dropped one at a time (last first) until a fit
  converges with a finite treatment coefficient and no fitted mean near zero
  (below 1e-8 times the mean count, the sign of a fit stuck where a covariate
  pattern has no events; DECISION-v1.0.7-TODO-235b), ending at the
  treatment-only model if none does. The estimate, Wald
  interval and p-value, randomization p-value and bootstrap all use that
  reduced design, and each public call raises one
  `edi_covariate_dropped_warning` naming the dropped covariates (silent in
  resampling draws). Fits that converge are unchanged. On the real trial
  `laryngoscope` (`failures`) the estimate is now 0.078 (13 of 19 covariates
  dropped) instead of `NA` (DECISION-v1.0.7-TODO-235).

* `InferenceSurvivalCoxPHRegr` now reports the treatment effect when only a
  nuisance coefficient diverges (beyond |20|, typically a covariate level or a
  missingness indicator with no events), as `survival::coxph()` does. Before,
  any diverged coefficient made the whole fit non-estimable, so the estimate,
  Wald / likelihood tests, randomization p-value and bootstrap interval were
  all `NA`. A diverged treatment coefficient is still non-estimable. Each
  public call on such a fit raises one `edi_coxph_nuisance_diverged_warning`
  naming the diverged column(s); resampling draws stay silent. The Wald standard
  error comes from the generalized inverse of the information matrix (it
  matches `survival::coxph()` to 9 digits on the real-data cases `cgd`,
  `supraclavicular`, `frailtypack::reduce` and `udca`) and is `NA`, with a
  reason, when the treatment variance is not stable there. Bootstrap and
  randomization draws in which only a nuisance coefficient diverges now
  contribute their treatment estimate instead of being dropped, so bootstrap
  intervals can change (on two `udca` outcomes the interval, previously built
  from a few non-diverged draws, now exceeds the stability cap and is `NA`)
  (DECISION-v1.0.7-TODO-240).
  On left- and interval-censored data (the `icenReg::ic_sp()` path) the same
  rule applies, but the standard error is `NA` (reason
  `coxph_icenreg_nuisance_diverged`), since icenReg's bootstrap standard error
  has no stability check; before, a finite diverged nuisance coefficient
  passed silently with that standard error, and a non-finite one made the fit
  non-estimable (DECISION-v1.0.7-TODO-240b).

* When a covariate set is aliased with the treatment (for example a covariate
  equal to the treatment plus another covariate, or, in `InferenceContinLin`, a
  factor level seen in one arm only), the treatment effect is not identified
  from the covariates and the result depends on which columns are kept. Every
  class now keeps columns in design order (intercept, treatment, then the
  covariates as given, dropping each that adds no rank) and raises one
  `edi_treatment_not_identified_warning` per object naming the dropped columns;
  resampling draws stay silent and the estimate is still returned
  (DECISION-v1.0.7-TODO-254). Before, `reduce_design_matrix_preserving_treatment()`
  callers (Lin, the g-computation classes, hurdle, KK marginal and others), the
  KK quantile classes and `InferenceSurvivalCoxPHRegr` kept the covariates with
  the largest residual norm instead, so their estimates change in this case
  only. `InferenceOrdinalGCompMeanDiff`'s point estimate now uses the same
  reduced design as its bootstrap: it used to fit the unreduced matrix, so an
  aliased covariate set, such as both dummies of a factor, also moved its
  estimate (v1.0.7-TODO-256).

* Every path that drops design-matrix columns for rank deficiency now uses one
  shared routine built on `qr_reduce_preserve_cols_cpp()`, which keeps the
  intercept and treatment (v1.0.7-TODO-251). On full-rank designs nothing
  changes, and on rank-deficient designs the same columns are kept as before,
  so estimates are unchanged, with these exceptions, where an aliased column
  used to stay in the fit: `fast_negbin_regression()` and
  `fast_negbin_regression_with_var()` checked the covariates only among
  themselves, so they kept a covariate aliased with the intercept or treatment
  (a constant column, both dummies of a factor, treatment plus a covariate) and
  could report a wrong estimate and an `NA` variance; the loggamma Weibull
  frailty classes, `InferenceSurvivalStratCoxPHRegr` and the pair-difference
  fit of `InferenceContinKKQuantileRegrIVWC` / `InferencePropKKQuantileRegrIVWC`
  now also drop covariate sets aliased with the model's implicit intercept
  (e.g. both dummies of a factor). A rank-deficient keep set is reused across
  resampling draws after a one-QR check.

* `fast_log_pnorm_vec_cpp()` now evaluates the normal log-CDF in both tails.
  This can change probit and dependent-censoring likelihoods at extreme
  predictors (v1.0.7-TODO-60).

* `InferenceSurvivalDepCensTransformRegr` now refuses up front, before any
  optimizer start, a design on which its likelihood has no maximum: the model
  fits the censored (or the event) log-times exactly and leaves every other
  subject on the right side of that line, e.g. every censored subject censored
  at one time in one arm. As that scale goes to 0 the likelihood grows without
  bound, so any estimate returned there was an optimizer stopping point, not an
  MLE. The estimate is NA with reason `dep_cens_censoring_times_fit_exactly`
  (or `dep_cens_event_times_fit_exactly`); with covariates the model first
  falls back to a smaller design. Before the v1.0.7-TODO-60 log-CDF fix such
  data could return an estimate, e.g. `Sleuth3::ex0431` (v1.0.7-TODO-252).

* `InferenceSurvivalDepCensTransformRegr` reports its estimate when the fitted
  correlation between event and censoring times is at its limit (rho = 0.995 or
  -0.995), and now warns once per object (class
  `edi_dep_cens_rho_boundary_warning`): the model-based standard error treats
  rho as known there, so it may be too small (DECISION-v1.0.7-TODO-280b).

* KK21’s beta-regression weights now handle exact 0 and 1 proportion responses
  through the same interior clamp as the stepwise path. This can change future
  allocations when `proportion_use_speedup = FALSE` (v1.0.7-TODO-170).

* `InferenceIncidNewcombeRiskDiff` now returns a p-value of 1 when the null
  equals the endpoint of every Newcombe interval (v1.0.7-TODO-108).

* `InferenceCountHurdlePoisson`'s Wald standard error is now the count-part
  sandwich SE even when the hurdle (zero vs. positive) part is separated, e.g.
  on data with no zeros. The separated part's huge variance made the full
  sandwich matrix fail its degeneracy check, and the Wald SE silently fell back
  to the model-based Poisson SE. On the overdispersed `polyps` trial (n = 22)
  that SE was about 0.08 against a re-randomization sd of 0.90, and a true-null
  Wald test rejected 94% of the time (`~ 1`; 70% with covariates). The hurdle
  likelihood factorizes, so the count block of the sandwich is computed from
  the count block alone. Fits with an estimable hurdle part are unchanged.

* `InferenceCountHurdlePoisson`'s score, likelihood-ratio and gradient tests and
  their confidence intervals now use a robust (sandwich) variance by default
  (Kent 1982; Boos 1992), evaluated at the null-restricted fit. When prognostic
  covariates are left out of the formula (e.g. `~ 1`), the zero-truncated count
  part is overdispersed and the model-based tests rejected a true null about
  17% of the time at a nominal 5% level, at every n (calibration campaign
  2026-11-15-e36c7710; the robust tests hold about 4-7%, with or without the
  covariates). The new `set_likelihood_test_variance("model" | "robust")` /
  `get_likelihood_test_variance()` on the asymptotic likelihood classes choose
  the variance; `"model"` restores the old results. Only
  `InferenceCountHurdlePoisson` and `InferenceCountZeroInflatedPoisson` offer
  `"robust"` here; `InferenceCountZeroInflatedPoisson` also defaults to it (see
  above). Wald (already sandwich-based) and the Bartlett-corrected
  likelihood-ratio test are unchanged. At n = 50 some robust likelihood-ratio and
  gradient intervals cannot be inverted and fall back to Wald with an
  `edi_lik_test_wald_fallback` warning (v1.1.0-TODO-174).

* `InferenceIncidKKCondLogitGLMMOneLik` and `InferenceIncidKKCondLogitGLMMIVWC`:
  a likelihood-ratio or score p-value computed after that test's confidence
  interval could be exactly 0. During the interval search a warm-started null
  refit near a quasi-separated profile sent `glm.fit` to coefficients of about
  1e15, which it still reported as converged; that fit seeded every later refit
  and was reused for the p-value at the null. A refit now counts only when it is
  a stationary point of the exact likelihood, and otherwise is redone from a
  cold start. On matched designs at n = 50 (null, `~ .`, 100 replicates) the LR
  size falls from 0.12 to 0.015 on `DesignFixedBinaryMatch` and the score size
  from 0.32 to 0.015; LR and score intervals that came back `NA` are now finite
  (v1.0.7-TODO-21).

* Sequential designs impute missing covariates incrementally by default
  (owner ruling, v1.0.7-TODO-237). Every `DesignSeqOneByOne*` constructor has
  two new arguments: `sequential_imputation = c("incremental", "full")` and
  `imputation_refit_proportion = 0.25`.
  - With missing covariate values, Atkinson, KK14, KK21 and KK21stepwise used
    to re-run the random-forest imputation on every enrolled subject at every
    arrival.
  - They now impute each new arrival from the forests of the last full fit.
    The forests are refitted once the sample has grown 25% since that fit,
    using only the subjects enrolled so far.
  - Seeded assignments on data with missing covariates can change: 23 of 602
    (Atkinson) and 38 of 602 (KK14) on the `indo_rct` trial.
  - With complete covariates nothing changes.
  - `sequential_imputation = "full"` restores the old behaviour.
  - The other sequential designs accept and store both arguments; their rules
    do not use the imputed covariates.
* `InferenceContinKKGLMM` uses treatment-free variance estimates for the
  GLS randomization statistic on both the observed assignment and redraws.
  Cached variance estimates are reused only when the outcomes, nuisance
  covariates, and pair memberships match (v1.0.7-TODO-17).
* `InferencePropZeroOneInflatedBetaRegr`: every Bayesian-bootstrap replicate of
  the conditional estimate was OLS on `logit(y)` for the interior rows, not the
  weighted beta regression of the point estimate. The `betareg` call passed a
  partial `start` (`phi` only), which `betareg` (>= 3.2-6) rejects, and the error
  was caught silently. The replicates now use EDI's native weighted beta
  regression. The same partial `start` made the `betareg` fallback of
  `fast_beta_regression()` and `fast_beta_regression_with_var()` always fail
  through to OLS on `logit(y)`; both fallbacks are gone, and a failed native fit
  now gives a warning and `NA` (v1.0.7-TODO-55, v1.1.0-TODO-321).
* Blocked-cluster jackknife warnings now recommend whole-block deletion only
  when there are enough blocks and point to cluster-aware alternatives when
  the requested deletion unit is unavailable (v1.0.7-TODO-37).
* `InferenceCountQuasiPoisson` and `InferenceCountRobustPoisson` support
  randomization confidence intervals on their log-rate-ratio scale
  (v1.0.7-TODO-132).
* `InferenceSuite` retains valid exact intervals with unbounded endpoints and
  uses successful p-value calls in Combined Evidence even when the point
  estimate is unavailable. The confidence interval plots draw such intervals
  and `summary()` counts such p-values as significant rows
  (v1.0.7-TODO-134).
* When one arm has no events, `InferenceCountNegBin` and
  `InferenceSurvivalWeibullRegr` no longer return p-values from a model that
  had lost its intercept. The Weibull results are `NA`, like the estimate, also
  when no subject has an event. The negative binomial Wald interval and p-value
  are `NA`; its likelihood-ratio p-value, now from the right model, is given
  when the fit converges. The randomization intervals of
  `InferenceCountZeroInflatedPoisson` and `InferenceCountZeroInflatedNegBin`
  are `NA` when only one arm has positive counts (v1.0.7-TODO-134).
* `InferenceIncidProbitRegr`: with no events in the control arm the
  likelihood-ratio p-value was 0 and the score p-value `NA`, because the null
  model's fit had diverged. Both now match `glm()` (v1.0.7-TODO-134).
* `InferencePropBetaRegr` warns with the counts of exact zeros and ones when
  the recorded data require the Smithson–Verkuilen adjustment (v1.0.7-TODO-151).
* `InferencePropQuantileRegr`, `InferencePropKKQuantileRegrOneLik` and
  `InferencePropKKQuantileRegrIVWC` warn with the counts of exact zeros and
  ones, whose log-odds are infinite and enter the fit as about -36 and +36.
  Results are unchanged. `InferenceSuite` no longer raises such construction
  warnings outside the class's own rows (v1.0.7-TODO-151).
* Bayesian bootstrap requests for `InferenceOrdinalKKCLMMCauchit` and
  `InferenceOrdinalKKCLMMCloglog` raise a classed unsupported-procedure error
  while the weighted fits are being qualified (v1.0.7-TODO-232).
* `InferenceCountZeroInflatedPoisson` returns a classed non-estimable result
  when all observed counts are zero or one. ZIP and hurdle Poisson
  randomization intervals explain the unavailable rate fit on these data
  (v1.0.7-TODO-233).

* `InferenceOrdinalCloglogRegr`: `compute_param_bootstrap_estimate()` and
  `compute_param_bootstrap_confidence_interval()` returned the negated
  estimate and the mirrored interval, and `compute_param_bootstrap_pval(delta)`
  tested `-delta`, because they read the kernel's treatment slope, which has
  the opposite sign to `compute_estimate()`. They are now on the public scale.
  At `delta = 0` the p-value was right and is unchanged.

* `InferenceSurvivalDepCensTransformRegr`: the parametric bootstrap (estimate,
  confidence interval, p-value and the likelihood-ratio bootstrap null) now
  draws every unit's censoring time from the fitted bivariate log-normal.
  Before, units censored in the data kept their observed censoring time, so
  the replicates were not draws from the model being refit and, with a
  nonzero effect, the bootstrap estimate sat about 0.6 bootstrap SD from the
  point estimate at both n = 200 and n = 1000. With no effect the results
  were close to unbiased and change little.

* Nonparametric bootstrap resamples with missing covariate values now always
  analyse their rows of the design's original imputation. Before, a resample
  whose model matrix had to be rebuilt (a rare covariate level absent from it)
  ran the random-forest imputation again on its own rows, so those resamples
  got freshly imputed covariates while the others kept the original ones, and
  each such resample cost a full imputation (on a real trial with 139
  covariates, 25% missing, about 125 s per resample). The new argument
  `reimpute_missing_vals_each_resample` of `compute_bootstrap_confidence_interval()`,
  `compute_bootstrap_two_sided_pval()` and
  `approximate_bootstrap_distribution_beta_hat_T()` (default `FALSE`) keeps
  this; `TRUE` re-imputes every resample, so the bootstrap includes the
  imputation's variability, at one imputation per resample. Results without
  missing covariates are unchanged (v1.0.7-TODO-242). The classes that override
  these methods (the g-computation, zero-augmented, dependent-censoring and KK
  classes) take the argument too; `InferencePropGCompMeanDiff` and the KK
  matched-pair bootstrap, which run their own resampling, refuse `TRUE` when
  covariates are missing. The same argument is on the bootstrap-randomization
  test (`approximate_rand_bootstrap_distribution_beta_hat_T()`,
  `compute_rand_bootstrap_two_sided_pval()`,
  `compute_rand_bootstrap_confidence_interval()`), the m-out-of-n bootstrap and
  PRW subsampling (their distribution, p-value, confidence-interval and
  size-selection methods, including the g-computation overrides) and
  `InferenceSurvivalDepCensTransformRegr`'s `_basic` / `_bca` / `_studentized`
  intervals. With `TRUE` a randomization-bootstrap draw is imputed once, when the
  draws are made, and reused at every `delta` the confidence-interval search
  evaluates; the closed-form inversion for affine statistics and the C++ batch
  kernels are skipped then.
    within its stratum (`"observation_within_block"`). This brought size to
    0.051 at nominal 0.05 for treatment-only Poisson jackknife-Wald on
    RandomBlockSize at prob_T 0.2 and n = 200. The corresponding SPBR cell
    retains permuted-block deletion and has a documented v1.0.7 calibration
    exception (measured rejection rate about 0.062).
  unchanged (v1.0.6-TODO-1, v1.0.6-TODO-165, v1.0.7-TODO-122).
  (v1.0.6-TODO-72, v1.0.6-TODO-76, v1.0.6-TODO-173).
  v1.0.6-TODO-166).
* The ordinal regression fits (proportional odds, ordered probit, cloglog,
  cauchit, adjacent-category and continuation-ratio, and the likelihood-test
  null refits that share their fitter) now run L-BFGS to a relative tolerance
  of 1e-14 (up to 5000 iterations) instead of 1e-6 (100). At 1e-6 L-BFGS
  stopped 1e-5 to 1e-3 short of the maximum-likelihood estimate, so treatment
  estimates differed from `ordinal::clm` in the 3rd to 5th significant digit
  (cauchit worst), and Wald intervals and p-values moved with them. They now
  match `clm` to 1e-5. `fast_ordinal_cauchit_regression_with_var_cpp()`,
  `fast_ordinal_cloglog_regression_with_var_cpp()` and
  `fast_ordinal_probit_regression_with_var_cpp()` gained `maxit` and `tol`
  arguments (defaults 100 and 1e-6, as before) for this. These classes,
  `InferenceOrdinalPartialProportionalOddsRegr` included, now also honour
  `set_optimization_alg()`: `"newton_raphson"` fits with Newton-Raphson only,
  falling back to L-BFGS if that fit fails. Before, the setting was ignored.
  `InferenceOrdinalPartialProportionalOddsRegr`'s
  `benchmark_asymp_two_sided_pval_breakdown()` now times a cold refit and leaves
  the object's cache and warm start as they were; it used to refit from the warm
  start, report a slightly different estimate and store it (v1.0.7-TODO-148).

* `InferenceOrdinalKKCondAdjCatLogitRegr` now returns `NA` (reason
  `ordinal_cond_clogit_fit_unavailable`) for a quasi-separated conditional-logit
  fit with |beta_T| > 10 under every formula. The class's separation guard
  ran only inside the hardened column-dropping walk's acceptance check, which
  the walk skipped when no column could be dropped, so `~ 1` (and a `~ .` fit
  reduced to the treatment column) reported the diverged estimate, typically
  beta_T = +-20.54 with an SE of about 1e4 and a Wald p-value near 1, on about
  2% of n = 50 KK fits. Those estimates, CIs and p-values become `NA`. The walk
  (`fit_with_hardened_qr_column_dropping()`, internal) now reports its
  acceptance verdict on every path, and this class honours it
  (v1.0.7-TODO-222).

* `InferenceOrdinalStereotypeLogitRegr` checks conditioning on the
  correlation scale of the information matrix. Fits are no longer rejected
  solely because information is measured in different units across
  parameters (v1.0.7-TODO-3).
* Weibull AFT fits no longer report convergence at a wrong optimum when a
  factor level has no events. The starting values came from a least-squares
  fit on the event rows only; with such a level and centered columns (as in
  the class's standardized refits), that fit was singular up to rounding and
  returned coefficients near 1e14, from which the optimizer stopped at once
  and called the fit converged. On the `survival::cgd` trial (two centers
  without events), the full fit's negative log-likelihood was 491 against
  `survival::survreg()`'s 322, and under re-randomized treatment the `~.`
  score, Wald and likelihood-ratio tests rejected in 90%, 53% and 39% of
  redraws at level 0.05. The start now uses the event rows only when they give
  a full-rank design (else all positive times, else the zero start), and a
  start far worse than the zero start is dropped. Fits whose event rows were
  already full rank are unchanged (v1.0.7-TODO-217).

* **Log-gamma frailty Weibull standard errors no longer depend on the compiler near
  zero frailty** (`InferenceSurvivalGLMMWeibullFrailtyLoggammaOneLik` and its IVWC
  relative, `fast_clayton_weibull_aft_optim_cpp()`). The information matrix was a
  differenced score, which is rounding noise when the estimated frailty is almost
  zero; it is now computed in closed form. On one such dataset the model-based Wald
  p-value was 0.512 to 0.519 depending on the platform; it is now 0.5166 on both
  a native and a portable build. In fits with clear frailty, standard errors change
  by about 1e-6 relative
  (v1.0.7-TODO-158).

* **Studentized Bayesian bootstrap: p-values were too small and intervals too narrow**
  in `InferenceContinKKOLSOneLik`, `InferenceContinQuantileRegr`,
  `InferenceContinKKQuantileRegrOneLik`, `InferencePropQuantileRegr`,
  `InferencePropKKQuantileRegrOneLik`, `InferenceSurvivalKKWeibullMarginal` and
  `InferenceSurvivalGLMMWeibullFrailtyNormalOneLik` (types `"studentized"`,
  `"bootstrap-t"` and the symmetric version). Each replicate's standard error squared the
  bootstrap weights, which made it about 1.4 times too large. In simulations with no
  treatment effect the two Weibull classes rejected about 17% of the time at the 5%
  level; they now reject about 9% (v1.0.7-TODO-184).
  `InferenceSurvivalKKRankRegrOneLik` had the same error and is fixed too.

* **Bayesian bootstrap for robust regression was too narrow**
  (`InferenceContinRobustRegr`, `InferenceContinKKRobustRegrOneLik`). A subject with a
  large bootstrap weight was treated as an outlier and weighted down. In simulations with
  no treatment effect the percentile p-value rejected 18% of the time at the 5% level,
  against 6% with weights that count a subject several times, which are now used.
  `fast_robust_regression_cpp()` gains an optional `weights` argument for this; fits
  without it are unchanged (v1.0.7-TODO-184).
* **Studentized Bayesian bootstrap for the matched-pairs GEE classes**
  (`InferencePropKKGEE`, `InferenceIncidKKGEE`, `InferenceCountPoissonKKGEE`):
  the interval and p-value of types `"studentized"` and `"bootstrap-t"` were
  always `NA`, because the reweighted fits returned no standard error. They are
  now computed (v1.0.7-TODO-185).
* `InferenceCountKKHurdlePoissonOneLik` warns when the covariate-adjusted fit
  fails and it reports the treatment-only model instead. It did this silently,
  or named only some of the covariates left out. Results are unchanged
  (v1.0.7-TODO-185).

## New features

* `InferenceIncidExtendedRobins` has a new constructor argument,
  `block_variance_divisor`. The default, `"h"`, is the published estimator, so
  results are unchanged. `"h-1"` divides each block's two binomial variance
  terms by the number of subjects per arm minus 1, which removes their
  small-block bias. It needs blocks of at least 4 subjects and is undefined for
  matched pairs.

* `inf$get_supported_values(family, arg, verb, ...)` lists the values of a
  procedure spec's choice argument that the object accepts for a verb, e.g.
  `inf$get_supported_values("bootstrap", "type", "ci")`: exactly what the verbs'
  argument check accepts, from the class registry and the object's design and
  data. It replaces the removed `get_supported_testing_types()`,
  `get_supported_information_preferences()` and `get_supported_*bootstrap*_types()`
  getters (DECISION-v1.1.0-TODO-299ai, v1.1.0-TODO-299).

* `edi_estimand(name, ...)` specifies the estimand of a unified verb call
  (`compute_estimate()`, `compute_se()`, `compute_pval()`, `compute_ci()`,
  `get_summary()`); a bare string such as `estimand = "marginal_mean_diff"` is
  shorthand for it, and `"auto"` is the class's default estimand. The package's
  estimand registry records each estimand's scale, no-effect value, `delta` rule
  and whether a randomization interval can target it; the resolved estimand is
  part of every result's cache key and is printed by
  `print(procedure_used(result))` (v1.1.0-TODO-299).

* `get_inference_procedure_validity()` and `$get_procedure_validity()` now
  return measured values in their `measured` element: the null size, interval
  coverage, and bias and SD of the estimate from the complete calibration
  campaign `2026-11-15-e36c7710`, for every design, procedure, formula and `n`
  the campaign ran. Each value comes with an exact 95% interval and the campaign
  id and commit. Values measured before a later estimator fix do not reflect
  that fix (v1.0.7-TODO-16).

* The measured values now also appear next to the expected rate. In
  `run_all_inference()` results (long and wide), new columns follow `n_eff`:
  `measured_n`, `measured_size` and `measured_coverage`, each with exact 95%
  bounds (`_lower` / `_upper`), and `measured_campaign` (campaign id and EDI
  commit). They are filled on estimate rows from the campaign cell with the same
  design, response type, class, procedure and covariate formula (`~1` without
  covariates, `~.` with any), at the largest campaign `n` not above the number
  of subjects. They are `NA` where the campaign has no such cell. Each inference
  class's "Small-sample behaviour" help section gains a table of the median and
  range of the measured null size and coverage per procedure, at the smallest
  and largest campaign `n`. All values are null-effect Monte Carlo estimates
  (v1.0.7-TODO-16).

* `compute_rand_two_sided_pval()` now returns the draw-based randomization p-value
  for incidence responses at `delta = 0` on every design that can redraw its
  assignments, including `DesignFixedFactorial`, `DesignFixedBlocking`,
  `DesignFixediBCRD` and the Efron and urn sequential designs; it used to refuse
  them while `$supports("randomization_test")` said `TRUE`.
  `InferenceIncidKKGEE` now returns this p-value too; it always errored before.
  A nonzero `delta` is still refused for incidence (v1.0.7-TODO-76,
  v1.0.7-TODO-157).

* `compute_asymp_two_sided_pval(delta = )` now tests a nonzero `delta` for
  `InferenceCountPoissonKKGEE`, `InferenceIncidKKGEE`, `InferencePropKKGEE`,
  `InferenceOrdinalKKGEE`, the four `InferenceOrdinalKKCLMM*` classes,
  `InferenceSurvivalRestrictedMeanDiff` and the legacy KK IVWC classes
  (`InferenceContinKKOLSIVWC`, `InferenceAllKKWilcoxIVWC`,
  `InferenceCountKKHurdlePoissonIVWC`, `InferenceSurvivalKKStratCoxPHIVWC`,
  `InferenceSurvivalKKLWACoxPHIVWC`, `InferenceSurvivalKKRankRegrIVWC`). They used to stop with an error (five of them with
  the placeholder message `"TO-DO"`) when assertions were on and return `NA`
  when they were off. The Wald statistic is
  `(estimate - delta) / standard error`; `delta = 0` results are unchanged
  (v1.1.0-TODO-291).

* `DesignSeqOneByOneKK21$new()` gains `condition_on_ws_for_rand_tests`, as
  `DesignSeqOneByOneKK21stepwise` already had. The default, `TRUE`, keeps the
  realized pairs in every randomization draw: exact for the test of no effect,
  approximate for a nonzero `delta` and so for randomization confidence
  intervals, since the design matched on responses that include the effect.
  `FALSE` replays the whole sequential design for every draw on the responses
  implied by the null being tested, which makes every test and interval exact,
  at the cost of one design replay per draw for each `delta` evaluated
  (v1.0.7-TODO-226).

* Every inference class can switch its point estimate to a corrected one. The
  constructor takes `estimate_type` (default `"raw"`, the class's own estimator),
  and `set_estimate_type()` / `get_estimate_type()` change and report it.
  `get_supported_estimate_types()` lists the types the class supports, read from
  the inference class registry, which the constructor's check and
  `set_estimate_type()` also read: `"raw"` always, `"param_bootstrap"` (the
  parametric-bootstrap bias-corrected estimate) with the parametric likelihood
  bootstrap, and `"jackknife_bc"` (the jackknife bias-corrected estimate) with the
  jackknife. Any other value is an error of class
  `edi_estimate_type_not_supported` that names the supported ones. Under a type
  other than `"raw"`:
  - `compute_estimate()` returns that type's estimate, which equals the named
    method's (`compute_param_bootstrap_estimate()`, `compute_jackknife_estimate()`;
    both stay as they are);
  - the nonparametric bootstrap (`"percentile"` and `"basic"` intervals,
    `"percentile"` and `"symmetric"` p-values) and the randomization p-value and
    interval resample the corrected estimate. The two current types resample
    themselves, so these refuse them (error class
    `edi_estimate_type_nested_resampling`); the switch is there for corrections
    that do not resample, such as the planned Cox-Snell correction;
  - the likelihood-ratio, score and gradient tests and their intervals (every
    non-Wald `testing_type`, the Bartlett-corrected ones included, and the
    parametric-bootstrap likelihood-ratio test) are computed from the likelihood
    and are independent of `estimate_type`: `compute_estimate()` can report a
    corrected value while these p-values and intervals stay based on the
    uncorrected fit. `estimate_type` corrects the point estimate; `testing_type`
    selects and corrects the test statistic;
  - Wald intervals and p-values, which centre on the estimate, are refused (error
    class `edi_estimate_type_wald_unsupported`), since no type has its own
    standard error yet;
  - every other procedure is refused (error class
    `edi_estimate_type_procedure_unsupported`, the parent of the two above)
    rather than silently using the raw estimate.
  With `"raw"` every result is unchanged. Changing the type drops the cached
  resampling results. Firth's penalized likelihood is not an estimate type,
  since it is a different fit. The negative-binomial, hurdle negative-binomial,
  zero-inflated / hurdle Poisson, zero-inflated negative-binomial and
  dependent-censoring transformation classes, whose jackknife methods always
  return `NA` as unsupported, now say so the way the Wilcoxon classes already
  did, so they do not list `"jackknife_bc"` and `run_all_inference()` no longer
  builds their always-`NA` jackknife rows (v1.1.0-TODO-5,
  DECISION-v1.1.0-TODO-5a, DECISION-v1.1.0-TODO-5b).

## Bug fixes

* **`SimulationFramework` no longer loses results for some fixed designs.** With
  `random_X_draws = FALSE`, every replicate of `DesignFixedGreedy` failed, as did every
  replicate of `DesignFixedBernoulli`, `DesignFixedGreedyDOptimal` and
  `DesignFixedRerandomization` with an acceptance rule given, when
  `InferenceIncidCMH` was among the inference classes; with
  `stop_on_error = FALSE` the failures appeared only in the error log.
  `InferenceIncidCMH` now takes its standard error for these designs from the run's
  cached assignments. `DesignFixedMatchingGreedyPairSwitching` silently gave no rows for
  `InferenceIncidCMH` and `InferenceIncidExtendedRobins`, and now does.
* `SimulationFramework` warns, and adds an `inference_planning` entry to the error log,
  when an inference class that applies to a design cannot be constructed for it. The
  combination used to be dropped silently.

* **The jackknife works on `DesignFixedBlockedCluster`.** `edi_jackknife()` with
  `unit = "auto"` or `"cluster"` returned `NA` on this design. It now deletes one
  cluster at a time with the blocks as strata, and the jackknife-Wald test and interval use a
  t reference with (clusters - blocks) degrees of freedom. It is still `NA`, with a warning
  that says so, when a block holds exactly one treated and one control cluster. BCa
  bootstrap intervals stay unavailable and the default bootstrap type is unchanged
  (v1.0.7-TODO-37).

* **Count classes with no events in one arm no longer reject "no effect" through a resampling
  p-value.** The log rate ratio then has no finite estimate and the fit stops near -21 or 21.
  Bootstrap (ordinary, Bayesian, m-out-of-n), subsampling, jackknife-Wald, class-default Wald and gradient
  p-values treated that number as an estimate and were below 0.05 on every null data set tried,
  without a warning. They are now `NA` with a warning that says why, as are the matching intervals and
  the bootstrap-randomization interval; the matched-pairs classes `InferenceCountPoissonKKGEE` and
  `InferenceCountKKCondPoissonOneLik` follow the same rule. Likelihood-ratio, score, randomization and
  parametric-bootstrap p-values are unchanged. `compute_estimate()` now warns once that the
  value is a boundary value (`edi_count_arm_without_events_warning`; v1.0.7-TODO-290).

* `InferenceOrdinalJonckheereTerpstraTest`: the exact test no longer needs memory that grows with the
  product of the arm sizes (6.7 GiB for 20,000 subjects per arm with few response levels), no longer keeps it for the
  session, and is no longer refused from 32,768 subjects per arm. P-values are unchanged
  (v1.0.7-TODO-292).

* **`get_summary()` shows the default Wald standard error in the treatment row of every class.** The
  zero-inflated and hurdle count classes (and `InferenceCountKKHurdlePoissonOneLik`),
  `InferenceAllSimpleMeanDiffPooledVar` and `InferenceIncidWald` printed another standard
  error and p-value than `compute_se()` and `compute_pval()` return. When the default standard
  error is unavailable for a fit, a note under the table says so. The table of
  `InferenceOrdinalKKGEE` showed the treatment effect and the covariate slopes with the opposite sign
  to `compute_estimate()`; it now has the same sign (v1.0.7-TODO-296).

* **Every `NA` result now says why.** `compute_pval()`, `compute_ci()`, `compute_se()` and
  `compute_estimate()` raise an `edi_procedure_na_warning` with the recorded reason whenever they
  return `NA` and no other warning of the call explained it, on every call. Score, likelihood-ratio
  and gradient p-values used to be `NA` without a warning when the estimate is not estimable (most
  often in the zero-inflated and hurdle count classes), and 26 classes returned an `NA`
  estimate without one on degenerate data. Values are unchanged; resampling stays silent
  (v1.0.7-TODO-230).

* **`InferenceCountPoisson`, `InferenceCountQuasiPoisson`,
  `InferenceCountRobustPoisson` and `InferenceCountNegBin` no longer give a Wald
  interval or p-value when one arm has no events.** The log rate ratio then has
  no finite estimate; the fit stops near -21 or 21, and the robust Wald interval
  was narrow around it (for example [-21.7, -20.2], p = 0), without a warning.
  The result is now `NA` with the usual Wald warning. The Poisson
  likelihood-ratio, score and gradient intervals also fell back on such an
  interval from the jackknife; they are `NA` too. The likelihood-ratio and
  randomization p-values are unchanged.

* `InferenceOrdinalPropOddsRegr`: the Bayesian bootstrap refits now use the
  covariates the full fit kept. With covariates collinear with the intercept (for
  example an indicator for every level of a factor) it returned `NA` intervals and
  p-values.

* `InferenceSurvivalWeibullRegr`, `InferenceSurvivalKKWeibullMarginal` and
  `InferenceSurvivalGLMMWeibullFrailtyNormalOneLik`: the same correction. With
  covariates collinear with the intercept most Bayesian bootstrap refits failed, so
  the result was `NA`, or with `na.rm = TRUE` rested on the few refits that converged.

* Bootstrap intervals on a log-ratio scale whose width is only round-off (below
  1e-6) are now `NA` with a warning, and the m-out-of-n and subsampling intervals
  are checked the same way. This happens when a separated model stops at the same
  arbitrary value in every resample.

* Missing treatment estimates in the KK one-likelihood count, ordinal
  paired-sign, ordinal conditional adjacent-category logit, exact-binomial,
  and stratified Cox procedures now warn with the failure reason. An unavailable
  observed statistic now warns in randomization tests, and an unavailable original
  estimate warns in Bayesian-bootstrap p-value calls. Exact-binomial intervals
  also warn when there are no discordant pairs and assertions are disabled.

* `InferenceCountKKCondPoissonOneLik` rejects pairs-only fits whose information
  is numerically singular. Separated count data can otherwise produce a finite
  coefficient and an unusable confidence interval.

* **`InferenceCountNegBin`: likelihood-ratio p-values are no longer missing, and
  the score, likelihood-ratio and gradient tests are much faster, on counts with
  little or no overdispersion.** There the dispersion estimate runs to the Poisson
  limit. The refits under the null could fail there, so the likelihood-ratio
  p-value was `NA` in about a third of simulated Poisson data sets, or the
  likelihood was evaluated inaccurately. They now fit the limit directly. On such
  data these p-values and intervals change: mostly by little, but sometimes
  substantially where the previous value came from an inaccurate likelihood or the
  interval had fallen back to the Wald one. When no fit reaches the limit, results
  are the same. The parametric likelihood-ratio bootstrap uses the same refits.

* Subsampling and the m-out-of-n bootstrap with their default size no longer
  stop with an error such as "b must satisfy 5 <= b <= 4" on a design with
  too few units for any valid size. They now return `NA` with a warning
  (reason `subsampling_too_few_units` or `m_out_of_n_too_few_units`) that
  names procedures that run instead. An explicit out-of-range `b` or `m` is
  still an error (v1.0.7-TODO-18).

* `InferenceIncidLogBinomial`: the score, likelihood-ratio and gradient
  p-values are no longer `NA` when the null-restricted fit approaches the
  `exp(X b) <= 1` boundary slowly. Such a fit used to stop at the iteration
  cap just short of its optimum, reported unconverged. It now continues from
  where it stopped. In a calibration study (n = 50, 400 data sets), 14 data
  sets went from `NA` to a value; the other 386 are unchanged
  (v1.0.7-TODO-271).

* On a blocking design, the jackknife's refusal of unit = `"observation"`
  now names a deletion unit that runs. With fewer blocks than the jackknife
  needs (5), it points to unit = `"observation_within_block"`, not to
  unit = `"block"`, which fails there too (v1.0.7-TODO-77).

* An infinite covariate value (`Inf` or `-Inf` in a numeric column) is now
  refused when subjects are added, by `add_all_subjects_to_experiment()` and
  `add_one_subject()` (so also `add_one_subject_to_experiment_and_assign()`),
  with an error of class `edi_infinite_covariate_error` naming the subjects and
  columns (v1.0.7-TODO-83, DECISION-v1.0.6-TODO-317). It used to be stored
  silently, and inference then failed in `qr.default()` ("NA/NaN/Inf in foreign
  function call"). The refused call leaves the design unchanged. The check
  applies whatever `missingness_method` is and with assertions off; `NA` and
  `NaN` are still treated as missing values and handled by
  `missingness_method`, and factor, character and logical columns are not
  affected.

* The randomization confidence interval
  (`compute_ci(procedure = edi_randomization())`) seeds its search with the
  class's Wald (else asymptotic) interval at level 1 - min(2 alpha, 0.99). It
  used level 1 - 2 alpha, which is not a valid level for `alpha >= 0.5`: on
  classes that check alpha (for example `InferenceContinOLS`,
  `InferenceCountPoisson`) the seed failed and the Wald seed and the Wald
  fallback interval were silently lost; on the others the seed was a reversed
  interval. Below alpha = 0.495 nothing changes.

* Score, gradient, likelihood-ratio and Bartlett-corrected likelihood-ratio
  confidence intervals no longer report a bound where the test does not reject
  at the nominal level. When the search for a bound met a value of the
  treatment effect whose p-value could not be computed (for example a failed
  null-restricted refit), it stopped and returned the far end of its search
  bracket, where the p-value could be close to 0: on an n = 48 example the
  `InferenceIncidBinomialIdentityRiskDiff` score interval's upper bound was
  0.644 (p-value 5e-7) instead of 0.380, and `InferenceIncidLogBinomial`'s
  score, gradient and approximate-Bartlett upper bounds were 1.10 (p-values
  0.001 to 0.0001) instead of 0.666 and 0.716 for the score and gradient
  intervals. The search now tries other values inside the bracket and returns a bound only where the
  p-value crosses the nominal level (to within 0.001 for the score, gradient,
  likelihood-ratio and exact-Bartlett tests, and within half the nominal level
  for the Monte Carlo approximate-Bartlett p-value, whose simulation noise makes
  it step across the level); otherwise the bound is unavailable and the
  interval falls back, with the usual warning, as for any failed inversion.

* An explicit sandwich `se` under a marginal estimand no longer returns the
  treatment coefficient's SE, p-value and interval next to the marginal
  estimate (v1.1.0-TODO-314). For example,
  `InferenceCountPoisson$compute_ci(estimand = "marginal_mean_diff",
  procedure = edi_wald(se = "HC2"))` reported the mean difference 1.73 with
  the HC2 interval of the log-rate coefficient, [0.36, 1.31]. Now, for
  `se = "classical"`, the HC types and the CR types:
  - `InferenceIncidLogRegr`, `estimand = "marginal_mean_diff"` and
    `"marginal_ratio"`: the sandwich of the g-computation risk difference /
    log risk ratio, by the delta method on the logistic fit (the
    G-computation classes' computation). `"classical"` equals the class's own
    marginal SE.
  - `InferenceCountPoisson` / `InferenceCountQuasiPoisson`,
    `"marginal_ratio"`, and `InferenceIncidBinomialIdentityRiskDiff`,
    `"marginal_mean_diff"`: unchanged. There the estimand equals the
    treatment coefficient exactly, so the coefficient's sandwich is correct.
  - `InferenceCountPoisson` / `InferenceCountQuasiPoisson`,
    `"marginal_mean_diff"`: the sandwich of the g-computation mean
    difference, by the delta method on the log-link fit. The gradient comes
    from a new C++ kernel, `gcomp_log_link_marginal_mean_diff_cpp()`.
    `"classical"` equals the class's own marginal SE (dispersion-scaled for
    quasi-Poisson).
  `se = "auto"` is unchanged: under a marginal estimand it still resolves to
  `"class_default"`.

* Inference p-values and confidence intervals reject explicitly missing
  `alpha`, `delta`, and `pval_epsilon` arguments with an error naming the
  argument, including class-specific and lazily loaded methods
  (v1.0.7-TODO-45).

* G-computation incidence classes (KK and non-KK risk difference and risk
  ratio) now mark a failed working-model fit, an unusable standardized effect
  and a design with every subject in one arm as non-estimable
  (`is_nonestimable()` is `TRUE`, with a reason such as
  `gcomp_outcome_model_fit_unavailable` or `gcomp_no_treatment_variation`). An
  all-treated design used to give a finite estimate. A weighted (bootstrap)
  refit that returns a non-finite estimate is recorded as non-estimable for
  every class (`weighted_refit_estimate_not_finite`), which covers the Poisson,
  beta and fractional-logit refits that returned `NA` without the flag
  (v1.0.7-TODO-109, -114, -116, -118, -119).
* The unweighted log- and identity-binomial kernels now refuse a
  `warm_start_weights` vector of the wrong length; they still ignore its values,
  as documented (v1.0.7-TODO-127).

* The shared Newton and L-BFGS optimizers behind most model fits now fail at
  once on a non-finite starting point (for example an infinite warm start)
  instead of evaluating it. Where the objective is flat there (every weight 0),
  the zero gradient was read as convergence, and the fit reported
  `converged = TRUE` with an infinite coefficient. A Newton run that ends at a
  non-finite point is no longer reported converged either. The Poisson
  kernel's own IRLS path got the same input check as the logistic kernel.
  Found by the native C++ fuzz harnesses (v1.0.7-TODO-227).

* `fast_logistic_regression()` and the fits built on it no longer report
  `converged = TRUE` with non-finite coefficients when a covariate or the warm
  start is `NaN` or infinite. An infinite linear predictor saturated the fitted
  probability at the response, so the score was 0 and IRLS stopped at once. It
  now returns the unavailable result (`NaN`, not converged) before fitting, as
  the Cox kernel does. Found by the native C++ fuzz harness (v1.0.7-TODO-214).

* `DesignSeqOneByOneKK21stepwise` with `condition_on_ws_for_rand_tests =
  FALSE` now gives usable randomization p-values and confidence intervals.
  That setting replays the sequential design for every randomization draw, so
  each draw forms its own pairs, but the statistic was computed with the
  observed pairs. Nearly every draw then had some pair with both subjects in
  one arm, and its statistic was `NA`. Each draw now uses the pairs its own
  replay formed, also on the worker path used away from the null
  (v1.0.6-TODO-236). The default (`TRUE`) and every other design are
  unchanged.

* The Cox kernel (`fast_coxph_regression()` and every Cox fit built on it)
  no longer reports `converged = TRUE` with `NaN` coefficients when a
  covariate or the warm start is `NaN` or infinite. A non-finite value made
  every risk-set sum `NaN`, the likelihood then skipped every term, and the
  fit "converged" on a flat zero. It now returns the unavailable result
  (`NaN`, not converged), as it already did for data with no events. Found by
  the native C++ fuzz harness; reachable from the Python binding, which passes
  `X` unchecked (v1.0.7-TODO-208).

* The shared L-BFGS optimizer, also the fallback of the default
  Newton-Raphson path, no longer reports `converged = TRUE` when the
  likelihood is infinite or `NaN`: it used to judge convergence on the
  gradient alone. A start where the likelihood or its gradient is not finite
  now fails at once, instead of running every iteration and being reported as
  an iteration cap. Finite fits are unchanged (v1.0.7-TODO-207).

### Compiled code

* `qr_reduce_preserve_cols_cpp()`, the shared rank-reduction kernel behind
  every class's column dropping, now tests each column against an incremental
  orthonormal basis instead of refitting a full QR per column: about one QR in
  total, 20-30 times faster on wide rank-deficient designs (`InferenceContinLin`
  on the STAR trial: ~200 s to ~25 s for an estimate plus 49 randomization and
  49 bootstrap draws). It also fixes a defect at large n: rounding error in an
  exactly dependent column could clear the old per-QR rank threshold, the
  column was kept, and every later independent column was then dropped,
  silently losing real covariates (v1.0.7-TODO-251).

* An R time limit (`setTimeLimit()`, as used by `R.utils::withTimeout()`) or a
  user interrupt that arrived while a resampling kernel was inside an OpenMP
  region could abort R with "An irrecoverable exception occurred", at any
  `num_cores` (including 1). Reproduced with the parallel Cox randomization
  bootstrap; the same shared polling helper is used by the stereotype-logit,
  adjacent-category-logit, robust-regression and Hodges-Lehmann kernels. These
  kernels now check for interrupts and time limits only outside OpenMP regions,
  so R notices either when the region ends (v1.1.0-TODO-275).
* Two Cox data caches no longer leak memory if filling them throws
  (v1.1.0-TODO-275).
* Unstudentized randomization-bootstrap p-values for OLS and Poisson models
  warn about possible anti-conservatism when there is at least one fitted
  design column per ten observations (v1.0.7-TODO-15).

* `InferenceOrdinalKKCondAdjCatLogitRegr` now fits the treatment-only model.
  Every `model_formula = ~1` fit used to return `NA` (estimate, SE, p-value,
  CI, randomization test), and a covariate fit returned `NA` whenever its
  column-dropping retries got down to the treatment column alone (about a third
  of `~.` fits at n = 50 in the calibration study). The covariate-free
  conditional-logit step handed the compiled pair collector a logical
  zero-column matrix, which it rejects; the error was caught and the fit
  recorded as unavailable. Results change only where they were `NA`
  (v1.0.7-TODO-220).

* `InferenceIncidModifiedPoisson` and `InferencePropFractionalLogit`, whose
  `get_supported_testing_types()` is `"wald"`, no longer return score,
  likelihood-ratio or gradient results. Their `compute_score_*()`,
  `compute_lik_ratio_*()` and `compute_gradient_*()` methods now return `NA`
  with an `edi_unsupported_procedure` warning, as `set_testing_type()` already
  refused those types, and `InferenceSuite$run_all_inference()` no longer
  lists those rows for them. Before, ModifiedPoisson returned tests of its
  Poisson working model with the model-based variance (on binary data that
  variance is too large, so the tests were conservative and disagreed with the
  class's sandwich Wald results), and FractionalLogit returned an `NA` p-value
  next to a "score" interval that was its Wald interval. Among the other
  classes, only `InferenceSurvivalCoxPHRegr` on left- or interval-censored data
  is Wald-only, and it keeps its own error (v1.0.7-TODO-221).

* `InferenceAllSimpleWilcox`'s asymptotic (and Wald) confidence interval now
  contains its Hodges-Lehmann estimate and has lower <= upper on tied responses
  (ordinal, count, rounded data). The interval came straight from
  `stats::wilcox.test(conf.int = TRUE, exact = FALSE)`, whose `uniroot(tol =
  1e-4)` search over the rank-sum statistic, a step function of the shift,
  lands a hair on either side of a lattice jump: `[2.1e-05, 0.99997]` around an
  estimate of 0, or `[4.0e-05, 1.1e-05]`, in 62.5% of the calibration study's
  ordinal fits. On tied data the class now inverts the step function exactly: the
  bounds are the pairwise differences at the same jumps (here `[0, 1]`, or
  `[0, 0]` when the test rejects every shift but the estimate). Untied
  responses keep `stats::wilcox.test`'s interval unchanged; the SE back-solved
  from the interval width follows the new interval (v1.0.7-TODO-218).
* Every call that returns an `NA` estimate, interval, p-value or standard
  error because a procedure is unavailable or failed now warns on that call,
  every time. Until now most of these warnings fired once per object, so a
  second call on the same object (or a confidence interval computed after the
  estimate) returned the same `NA` with no warning. Affected: the Wald
  (`edi_wald_unavailable_warning`), rank-test, likelihood-test
  (`edi_lik_test_unavailable_warning`), non-estimable-estimate
  (`edi_nonestimable_estimate_warning`, `edi_estimate_unavailable_warning`,
  also when the fit is cached), BCa boundary / unstable, non-finite bootstrap
  draw, log-binomial boundary Wald, hurdle count-MLE, exact Fisher infinite
  odds ratio and zero/one-inflated beta standard-error warnings. One call
  still raises each warning at most once (a CI that computes the estimate does
  not warn twice), and bootstrap, randomization and jackknife draws never
  warn. Warnings that do not explain an `NA` (treatment not identified,
  separation and boundary diagnostics, dropped covariates, cluster
  independence, likelihood-to-Wald substitutions) still fire once per object.
  Values are unchanged. Scripts that call several methods on one degenerate
  object see more warnings; each message names the class to pass to
  `suppressWarnings(expr, classes = ...)` (DECISION-v1.0.7-TODO-234).

* More classes no longer return a silent `NA`; each such call now warns with
  a reason. A Wald interval or p-value with no usable standard error raises
  `edi_wald_unavailable_warning` naming the cause, e.g.
  `no_outcome_variation_within_arms` (the outcome is constant in each arm) or
  `fewer_than_two_subjects_in_an_arm`. This covers
  `InferenceAllSimpleAverageDiff` and `InferenceAllSimpleMeanDiffPooledVar`
  on incidence, count and ordinal outcomes, `InferenceIncidRiskDiff`,
  `InferenceIncidWald`, `InferenceOrdinalRidit`, `InferencePropQuantileRegr`
  and the g-computation risk difference and risk ratio. An `NA` estimate
  raises `edi_estimate_unavailable_warning`: `InferenceCountHurdleNegBin`
  (now `hurdle_negbin_count_treatment_unidentified` when the positive counts
  do not identify the treatment effect), `InferenceCountHurdlePoisson`,
  `InferenceCountZeroInflatedPoisson` / `ZeroInflatedNegBin`,
  `InferenceCountRobustPoisson` (`robust_poisson_fit_not_converged`) and
  `InferenceIncidGCompRiskDiff` / `GCompRiskRatio`
  (`gcomp_outcome_model_fit_unavailable`). A randomization p-value whose
  observed estimate is `NA` warns too, for every class. Values are unchanged
  (v1.0.7-TODO-235).

* `InferenceSurvivalKMDiff` no longer returns a silent `NA`. Its warnings
  used to fire once per object, so a second call returned the same `NA` with
  no warning: the asymptotic interval and p-value and the randomization
  p-value after the estimate when a median is not reached, and the Wald
  p-value after the Wald interval when a Brookmeyer-Crowley bound is
  unavailable. Every call that returns that `NA` now raises its
  `edi_km_median_not_reached_warning` or `edi_wald_unavailable_warning`,
  once per call. Values are unchanged. Found on 29 real survival trials by the
  real-data crash corpus (v1.0.7-TODO-234).

* `InferenceContinLin`, `InferenceContinOLS` and `InferenceContinQuantileRegr`
  no longer return a silent `NA` when the fit is saturated (as many columns as
  subjects, e.g. a block or plot factor on a trial of 4 to 20 subjects).
  `compute_estimate()` warns with class `edi_estimate_unavailable_warning` and
  the Wald interval and p-value with `edi_wald_unavailable_warning`, on every
  call, naming the reason (`linear_model_design_unusable`,
  `no_residual_degrees_of_freedom`, ...). Values are unchanged. Found on 11
  real trials by the real-data crash corpus (v1.0.7-TODO-181).

* `InferenceSurvivalCoxPHRegr` no longer returns a silent `NA` when a
  partial-likelihood coefficient diverges (beyond |20|, e.g. a rare factor level
  or a missingness indicator whose subjects are all censored). The fit warns
  once with class `edi_estimate_unavailable_warning` (reason
  `coxph_extreme_coefficients`) and names the diverged column(s). Values are
  unchanged: the estimate is still `NA` (whether to report the treatment
  estimate when only a covariate diverges is v1.0.7-TODO-240). Found on 9 real
  survival outcomes by the real-data crash corpus (v1.0.7-TODO-235).

* `InferenceCountKKCondPoissonOneLik` no longer returns `NA` for data with very
  large counts (around 1e8 per reservoir subject). The combined fit had reached
  its maximum but was reported as not converged, because rounding in the
  coefficients alone keeps the score above the absolute tolerance there. A fit
  that stops on a negligible step is now also accepted when its score is at
  most 1e-6 standard errors, the rule the other likelihood fits use. Fits that
  already converged are unchanged (v1.0.7-TODO-277).

* `fast_dnbinom_mu_vec_cpp()` is accurate for a large `size` (the near-Poisson
  case). It subtracted terms of order `size * log(size)`, so the log density was
  off by whole units at `size = 1e15`. Values for `size` up to 1e4 are
  unchanged; `size = Inf` now gives the Poisson density instead of `NaN`
  (v1.0.7-TODO-278).

* The matched-pair Wilcoxon statistic (`InferenceAllKKWilcoxIVWC`) no longer
  becomes `NaN` in randomization draws when the reservoir has more than about
  46,000 subjects in each arm. The product of the two arm sizes overflowed an
  integer (v1.0.7-TODO-279).

## Performance

* Fixed-link ordinal regression fits are faster. Logit fits take about 20%
  less time: the likelihood and Hessian compute each cutpoint's `exp` once
  instead of two or three times. Probit, cloglog and cauchit fits take about
  8-10% less time, because each observation's response level is looked up
  once per fit instead of on every evaluation (v1.0.7-TODO-266,
  v1.0.7-TODO-269).
* Probit regression and robust regression (`"M"`) fits reuse their
  per-iteration buffers instead of allocating them anew. Probit fits are up to
  about 10% faster with native compiler flags; small `"M"` fits are about
  7-10% faster; `"MM"` fits are unchanged (v1.0.7-TODO-262,
  v1.0.7-TODO-268).
* Building an Inference object on a design is about 45% faster (median CPU
  time per `$new()` from about 9 ms to 5 ms over the package's inference
  classes). The design now remembers its covariate processing (the copy of
  the covariates, the missing-data step and its model matrix) and redoes it
  only after the data change; the covariate matrix for a `model_formula` and
  the check for covariates that predict the response exactly are computed
  once per design and formula and shared by the objects built on it. Adding a
  subject or a response, overwriting the assignments, transforming the
  response, or a bootstrap draw's resampled rows all make the design redo the
  work. This matters where many objects are built on one design, such as
  simulation studies (v1.1.0-TODO-330).
* Building an Inference object is about 1 ms faster again (median CPU time
  per `$new()` from about 5.8 ms to 4.5 ms on the classes measured). The
  class registries look up whether a class is exported once per session
  instead of on every read, the cold-start policy remembers its answer for
  each class until the policy changes, and the design-class method
  restrictions are looked up once per design class. A policy changed with
  `set_cold_start_dispatch_policy()` or by `tune_EDI_for_this_machine()`
  takes effect at once (v1.1.0-TODO-332).
* None of these changes alter any result: estimates, standard errors and
  p-values are identical to the last bit.

## Documentation

* Documented small-sample ZIP and ZINB inference at zero-inflation and
  dispersion boundaries.

* `edi_wald()` / `edi_asymp()`: `@param information` now states the policy. The
  argument chooses the information matrix of the score test and score interval
  only; the Wald standard error, test and interval always use the observed
  information at the full MLE (Efron and Hinkley 1978); the score test uses the
  information at the null fit, and the score interval at the null fit of each
  delta it tries, with "auto" the expected (Fisher) information where the class's
  Fisher matrix really is the expected information, else the observed information
  (Rao 1948; Morgan, Palmer and Ridout 2007; Freedman 2007; Verbeke and
  Molenberghs 2007). Internally the policy and, for every likelihood class, what
  each information matrix is (expected, observed, equal by theory, ...) are now
  class-registry data that the code reads, and `"fisher"` is offered exactly where
  that record allows it (the record also says what an expected information is
  conditional on: the covariates and design today; the censoring times too for
  the planned Weibull expected information, v1.4.0-TODO-23); a new test checks
  each class's matrices numerically
  against its record at the MLE and at a null fit. No result changes
  (v1.1.0-TODO-313).

* `information = "fisher"` is now also accepted by `InferenceContinOLS`,
  `InferenceContinLin`, `InferenceContinKKOLSOneLik`,
  `InferenceIncidKKCondLogitOneLik`, `InferenceIncidKKCondLogitGLMMIVWC`,
  `InferenceIncidKKCondLogitGLMMOneLik` and `InferenceOrdinalAdjCatLogitRegr`,
  whose Fisher and observed information are equal by theory (as for
  `InferenceCountPoisson` and `InferenceIncidLogRegr`); `"fisher"` and
  `"observed"` give identical results there. On every such class a result
  records it: `attr(result, "diagnostics")$information_note` (e.g. "fisher
  (equal to the observed information by theory for this class)"), the
  `"information_note"` attribute of `procedure_used(result)`, an
  `information:` line when the result is printed, and a note in
  `get_summary()` (DECISION-v1.1.0-TODO-313a).

* `edi_wald(information = "fisher")` now does what it says: on a class whose
  Fisher information is the expected information (`InferenceIncidProbitRegr`,
  `InferenceIncidLogBinomial`, `InferenceIncidBinomialIdentityRiskDiff`,
  `InferenceCountHurdleNegBin`, the four cumulative-link ordinal classes,
  `InferencePropBetaRegr`, `InferencePropZeroOneInflatedBetaRegr`) the Wald
  standard error (`compute_se()`), interval and p-value come from the expected
  information at the MLE, with the normal reference or an explicit `df` (beta
  regression, n = 48 example: 0.1043224 against the observed-information
  0.1042009; cumulative cloglog 0.3960804 against 0.3999835). Before, the
  argument was accepted and silently returned the class's own (observed) result.
  `"auto"` and `"observed"` are unchanged (the observed information, Efron and
  Hinkley 1978). On equal-by-theory classes both values give the same numbers
  (with the `information_note` above). Still refused: on classes without an
  expected information, with a sandwich `se`, and (new) for a marginal estimand,
  whose Wald SE is a delta-method SE (DECISION-v1.1.0-TODO-313b, amending
  DECISION-v1.0.6-TODO-215a).

# EDI 1.0.5

## Breaking changes

* `InferenceSurvivalDepCensTransformRegr` no longer offers the Bayesian
  bootstrap. `compute_bayesian_bootstrap_two_sided_pval()`,
  `compute_bayesian_bootstrap_confidence_interval()` and
  `compute_estimate_with_bootstrap_weights()` now return `NA` with an
  `edi_unsupported_procedure` warning, as its jackknife and randomization
  methods already did. Each weighted draw had been a weighted Cox fit, whose
  treatment coefficient is a log hazard ratio under independent censoring, not
  the class's log time ratio under dependent censoring, so the draws were
  centred on a different quantity (v1.0.6-TODO-326). Use the nonparametric
  bootstrap (`compute_bootstrap_confidence_interval()`) instead.

* `DesignFixedRerandomization$new()` now requires an acceptance rule, exactly
  one of `obj_val_cutoff` and `prop_acceptable`, and stops if neither is given.
  Before, giving neither accepted every candidate draw, so the design was
  complete randomization with a fixed number treated: no rerandomization at
  all. Pass e.g. `prop_acceptable = 0.1` (keep the best 10% of draws by
  Mahalanobis distance); `obj_val_cutoff = Inf` reproduces the old behaviour
  exactly. `SimulationFramework` supplies `prop_acceptable = 0.1` when the
  design is given without a rule.

* `DesignSeqOneByOneiBCRD` now requires `n` and errors on `n = NULL`. Its old
  `n = NULL` fallback assigned by Bernoulli coin while its randomization draws
  forced exact balance, so its randomization tests were invalid. Use
  `DesignSeqOneByOneBernoulli` when the sample size is unknown. Designs
  constructed with `n` are unchanged (v1.0.6-TODO-187).

* Argument checks are stricter. Calls that used to be accepted and gave `NA`,
  a silently wrong value or a confusing later error now stop with a checkmate
  error naming the argument (v1.0.6-TODO-100, v1.0.6-TODO-106):
  * `alpha` must be a single number strictly between 0 and 1. The old upper
    bound `1 - .Machine$double.xmin` equals 1 in double precision, so
    `alpha = 1` passed and gave a zero-width interval.
  * `alpha`, `delta`, `pval_epsilon`, `tau`, `prob_T` and similar scalar
    arguments must have length 1 (a vector used to be silently truncated or
    recycled), must not be `NA`, and `delta` must be finite (`delta = Inf`
    used to give p = 0).
  * `Design$new(n = 0)` is rejected, and count arguments such as `B`,
    `max_expansions` and `mc_batch_size` must be whole numbers (2.7 was
    silently truncated to 2).
  * Responses: `add_one_subject_response(y = NA)` and `NA` responses in
    `add_all_subject_responses()` are rejected for non-survival designs with a
    message naming the first such subject, and an exact response must be
    finite (right censoring is still `y_L` with `y_R = Inf`).
  * `strata_cols`, `cluster_col`, `classes`/`exclude_classes` and logical flags
    such as `na.rm`, `show_progress`, `exact_num_blocks` and
    `equal_block_sizes` must not contain `NA`.
  * An `InferenceRandCustom` R statistic must accept `(y, w, dead)` (or `...`);
    it used to fail only at the first draw.
  * The checks that guard correctness (an `NA` response, `prob_T`, Pocock-Simon
    `p_best`/`weights`, and the 0/1 `w` passed to
    `overwrite_all_subject_assignments()`) now run even with assertions turned
    off for speed.

* More calls that used to return a wrong or meaningless result now stop with a
  clear error:
  * `DesignSeqOneByOneKK14`, `DesignSeqOneByOneKK21` and
    `DesignSeqOneByOneKK21stepwise` reject `lambda` or `t_0_pct` outside
    [0, 1] (or `NA`) at `$new()`. They used to construct and then fail partway
    through the trial, or never match (v1.0.6-TODO-290).
  * `assign_w_to_all_subjects(w_precomputed = )` on fixed designs checks the
    vector: numeric or logical, length n, no `NA`, only 0 and 1, both arms,
    and on cluster designs the same value within every cluster. A 1/2-coded
    vector used to be stored and give `NA` estimates silently
    (v1.0.6-TODO-300, v1.0.6-TODO-301).
  * `DesignFixedRerandomization` rejects an `objective` other than
    `"mahal_dist"` or `"abs_sum_diff"` at construction; an unknown value
    silently ran as `abs_sum_diff` on the fast path (v1.0.6-TODO-70).
  * `DesignSeqOneByOneEfron` requires `0.5 < weighted_coin_prob <= 1` (1 is
    Efron's deterministic limit); values above 1 gave `NA` assignments
    (v1.0.6-TODO-70).
  * `InferenceIncidGCompRiskDiff`, `InferenceIncidGCompRiskRatio` and
    `InferencePropGCompMeanDiff` reject `prob_clip_eps = 0.5` (and
    `prob_clip_strong_eps = 0.5`), as documented: the clamps must be in
    `[0, 0.5)`. At 0.5 every fitted probability was clipped to 0.5.
  * `overwrite_all_subject_assignments()` now has one implementation for fixed
    and sequential designs and stops if called before any subjects are added
    or, for a sequential design with `n`, before all `n` subjects have arrived
    (an overwrite mid-trial fed later sequential assignments a `w` the design
    never drew) (v1.0.6-TODO-154).
  * `compute_lik_ratio_bootstrap_confidence_interval()` errors up front when
    `B < 2/alpha - 1` (e.g. "B must be at least 39 for alpha = 0.05"): its
    bootstrap p-value can never be below 2/(B+1). Such calls used to run the
    whole search and return a warned `NA`; `InferenceCountPoisson` silently
    fell back to its design-based interval. `InferenceSuite$run_all_inference()`
    makes the same check before any fitting when the `"param_boot"` CI is in
    the run, and asks for a larger `B`. The default `B = 199` covers any
    `alpha >= 0.01` (v1.0.6-TODO-210). A user `B` below 5 now errors before
    fitting when a bootstrap method runs in the suite (v1.0.6-TODO-219).
  * The smoothed bootstrap randomization test and interval
    (`type = "smoothed"`) refuse left- or interval-censored survival data. The
    noise was added only to exact times, never to censored subjects' bounds,
    and its bandwidth came from the exact times alone. Use
    `type = "percentile"` (v1.0.6-TODO-146).
  * The Bayesian bootstrap (interval, p-value and draw distribution) refuses
    left- or interval-censored data for `InferenceSurvivalKMDiff`,
    `InferenceSurvivalRestrictedMeanDiff`, `InferenceSurvivalGehanWilcox`,
    `InferenceSurvivalLogRank` and `InferenceSurvivalWeibullRegr`, whose
    interval-censored fits take no case weights. It used to return `NA` with a
    misleading reason (or, for the RMST and KM-difference p-values, a silent
    `NA`). Right-censored data are unaffected (v1.0.6-TODO-141,
    v1.0.6-TODO-90).
  * `compute_rand_bootstrap_two_sided_pval()` refuses a nonzero `delta` on
    incidence responses, as `compute_rand_two_sided_pval()` already did; it
    used to shift the 0/1 responses and return a meaningless p-value
    (v1.0.6-TODO-151).
  * Randomization and randomization-bootstrap confidence intervals are refused
    under any marginal estimand (error class
    `edi_rand_ci_estimand_scale_mismatch_refused`), because they invert a logit
    or log shift whose bounds are not on the estimand's scale; `$capabilities()`
    no longer lists them there (v1.0.6-TODO-184, v1.0.6-TODO-189).

* These classes no longer offer the Bayesian bootstrap and refuse it:
  `InferenceBaiAdjustedTKK14`, `InferenceBaiAdjustedTKK21`,
  `InferenceContinKKRobustRegrIVWC`,
  `InferenceSurvivalGLMMWeibullFrailtyNormalIVWC`,
  `InferenceSurvivalGLMMWeibullFrailtyLoggammaOneLik` and
  `InferenceSurvivalGLMMWeibullFrailtyLoggammaIVWC`. Their replicates did not
  refit the class's estimator (the Loggamma IVWC replicates, for example, came
  from a marginal Weibull fit, not its Clayton-copula inverse-variance-weighted
  estimator) (v1.0.6-TODO-217, v1.0.6-TODO-235).

* The cumulative-link ordinal fitters (`fast_ordinal_regression*_cpp`,
  `fast_ordinal_{probit,cauchit,cloglog}_regression*_cpp`) no longer return a
  `fisher_information` field: it held the observed Hessian, not the expected
  information. Use `observed_information` / `information` (v1.0.6-TODO-215).

* Saved `tune_EDI_for_this_machine()` policies from earlier versions are
  ignored (tuning schema version 2), because their continuous, proportion and
  survival timings were measured on synthetic fixtures whose covariates were
  dropped as perfect predictors; run the tuner again (v1.0.6-TODO-212).

## Changes that alter results

### Designs

* `DesignSeqOneByOneKK14` now forms matches at the published rate. Its match
  test compared the full d'S^-1 d with the Hotelling cutoff, but the statistic
  is half of that (the difference of two exchangeable subjects has covariance
  2 Sigma), as SeqExpMatch computed it. The halving was lost in the C++ port,
  so KK14 was twice as strict as published and sent too many subjects to the
  reservoir. With 4 covariates, the mean number of pairs at n = 40 goes from
  8.5 to 14.0 of 20, and at n = 100 from 31.5 to 42.0 of 50, close to KK21.
  Seeded KK14 allocations change, and so does everything computed from them,
  including KK21 and KK21stepwise before they have enough responses to leave
  their KK14 fallback. To reproduce an old allocation approximately, pass
  `lambda = 0.1 * 2^(-p/2)` for p covariates (v1.0.6-TODO-45).

* Sequential designs (`DesignSeqOneByOne*`) with a non-NULL `seed` now draw
  each subject's assignment from a seed derived from (`seed`, subject index)
  and restore the session's random-number state afterwards. Allocations depend
  only on the seed and the subjects' data; random numbers used between
  assignments no longer change them; a trial saved with `saveRDS()` continues
  exactly after `readRDS()` without saving `.Random.seed`; and constructing or
  assigning no longer resets the session's stream.
  `draw_ws_according_to_design()` on a seeded sequential design is seeded too,
  so repeated calls return the same draws, as on fixed designs. Seeded
  sequential allocations differ from earlier versions; `seed = NULL` is
  unchanged, and there an exact continuation after a restart needs the saved
  `.Random.seed`. The reproducibility vignette and the `Design` documentation
  state what a design's `seed` guarantees (v1.0.6-TODO-177, v1.0.6-TODO-79).

* Treated counts at a .5 tie now agree everywhere. `DesignFixediBCRD` sets the
  treated count with R's `round(n * prob_T)` (a .5 tie goes to even),
  matching `DesignSeqOneByOneiBCRD`: n = 21 at `prob_T = 0.5` now treats 10,
  not 11. `DesignFixedRerandomization` with `prop_acceptable` at
  `prob_T = 0.5` and odd n now treats `round(n / 2)`, as its other paths and
  its documentation do: n = 23 now treats 12, not 11. `DesignSeqOneByOneiBCRD`'s
  randomization redraws had one more treated subject than the realized trial
  in the tie case, because the two rounded differently; redraws now use the
  realized treated count, so randomization p-values and CIs use the correct
  null. Realized allocations and randomization redraws change only in these
  tie cases (v1.0.6-TODO-234, v1.0.6-TODO-213).

* `DesignFixedRerandomization` with `objective = "abs_sum_diff"`:
  * Each covariate is standardized by its SD on every path. The C++ paths
    always did, but the pure-R path (odd n, or `prob_T` other than 0.5) used
    raw differences, so the same `obj_val_cutoff` accepted different
    allocations depending on n. Draws change only for `abs_sum_diff` at odd n
    or unequal arms (v1.0.6-TODO-70).
  * With `prop_acceptable`, draws are now filtered when the model matrix has a
    constant column, e.g. from a `design_formula` term such as `I(x^0)`. The
    objective divided that column by its zero SD, so every draw scored `NaN`
    and the design kept the first draws unfiltered (complete randomization). A
    zero-variance column is now left unscaled and adds nothing, as on the
    `obj_val_cutoff` paths. The default `~ .` formula drops constant columns,
    so it was not affected. Other `abs_sum_diff` values can differ in the last
    digits, since the SD is now computed from centered sums
    (v1.0.6-TODO-276).
  * The default `mahal_dist` is unchanged.

* `DesignSeqOneByOneKK21` and `DesignSeqOneByOneKK21stepwise` with
  `proportion_use_speedup = TRUE` (the default): when any proportion response
  observed so far is exactly 0 or 1, every response is now compressed to
  (y(n - 1) + 0.5)/n before the logit (Smithson and Verkuilen 2006), with n the
  number of responses in the weight regression. KK21 used to lose all
  covariate weights in that case (silently matching unweighted), and the
  stepwise design's clamp to machine epsilon made a 0 or 1 a +/-36 logit
  outlier in the matching-weight t-statistics. Allocations change for designs
  with 0/1 responses and are unchanged when all responses are strictly between
  0 and 1 (v1.0.6-TODO-60).

* `DesignFixedOptimal` with `objective = "mahal_dist"` no longer silently
  falls back to the `abs_sum_diff` objective when full-rank covariates are on
  very different scales; the singularity check now uses the correlation
  matrix, so it is scale-invariant (v1.0.6-TODO-54).

* `DesignFixedGreedyDOptimal` and `DesignFixedOptimal` (objective `"D"` /
  `"A"`, no `prior_precision`) now build the correct criterion when a
  covariate is collinear with the intercept (e.g. `x2 = x1 + 1`, or indicators
  that sum to 1). The projection matrix used to include an arbitrary extra
  direction, and the A-criterion's interest columns could be misaligned after
  QR pivoting, so the search optimized the wrong objective. Designs where
  `[1, X]` has full rank are unchanged (v1.0.6-TODO-57).

* `draw_ws_according_to_design()` on a sequential design that uses the generic
  replay (`DesignSeqOneByOneUrn` and custom sequential designs) no longer
  overwrites the subjects' realized assignments. A redraw, including the one
  inside `InferenceIncidCMH`'s standard error, used to leave a redrawn vector
  in `get_w()`, changing every later inference and the rest of a running
  trial (v1.0.6-TODO-42).

* `missingness_method = "impute"` no longer uses the outcome to impute missing
  covariates. missRanger/missForest were given the response as a predictor.
  Treated subjects' responses are shifted, so the imputed covariate carried
  part of the treatment effect, and adjusting for it biased the estimate
  toward 0 (in one simulation, a true effect of 1 was estimated as 0.90 with
  91% CI coverage; now 1.00 and 93%). Imputation now uses the covariates only,
  and it is seeded (with the design's `seed`, else 1) without advancing the
  caller's RNG, so the same data always give the same estimate. Imputed values
  and covariate-adjusted estimates change for data with missing covariates.
  Randomization tests under the sharp null were not affected
  (v1.0.6-TODO-44).

### Randomization tests

* Every Monte Carlo randomization p-value now counts the observed allocation as
  one of the draws, the exact rule of Phipson and Smyth (2010). With `B` finite
  reference draws, each tail is `(1 + b) / (1 + B)`, where `b` counts the
  draws at least as extreme in that tail. The default two-sided p-value doubles
  the smaller tail, `min(1, 2 * (1 + min(b_ge, b_le)) / (1 + B))`; the
  `alternative = "greater"`/`"less"` p-values use the single tail; and the
  p-values built from an absolute statistic (the `"symmetric-percentile-t"`
  randomization-bootstrap type and the KK quantile-regression sign-flip and
  permutation components behind its Zhang-combined interval) are
  `(1 + #{|T_m| >= |T_obs|}) / (1 + B)`. This covers `compute_rand_two_sided_pval()`,
  `InferenceRandCustom`, `compute_rand_bootstrap_two_sided_pval()` (every
  `type`) and the confidence intervals that invert them. Before, the rule was
  `b / B` with a floor of `2 / B` (`1 / B` one-sided), which at `r = 201` and
  `alpha = 0.05` rejected a true null 5.94% of the time; the new rule's size
  is at most `alpha` (4.95% there). Randomization p-values rise by about
  `1 / (B + 1)` to `2 / (B + 1)`, the smallest two-sided p-value is
  `2 / (B + 1)` (one-sided and absolute-statistic: `1 / (B + 1)`), no
  randomization p-value is ever 0 (the KK quantile components could return 0
  before, which the Zhang combination then treated as missing), and inverted
  randomization confidence intervals widen slightly. The
  `compute_rand_bootstrap_confidence_interval()` message for a too-small `B`
  now fires when `2 / (B + 1) >= alpha` (v1.2.0-TODO-207).

* The realized allocation is never also one of the randomization reference
  draws, so the rule above counts it exactly once (v1.2.0-TODO-263). A fixed
  design with a `seed`, analysed without an inference seed (or with the same
  value), drew its reference allocations from that seed, and the first one was
  the realized allocation again (iBCRD, Bernoulli, cluster, binary-match,
  greedy, greedy D-optimal and greedy pair-switching designs); that draw is now
  skipped and the draws start with the next one. Seeded p-values and intervals for those designs change,
  and the test is exact again: at `r = 201` its null size was 0% at
  `alpha = 0.01` and 4.2% at 0.05, and is now about 1% and 5%. A full
  enumeration passed as `permutations` (`enumeration = TRUE`, or recognised
  automatically as the whole complete-randomization support) has its copy of
  the realized allocation removed, so the p-value is the exact enumeration
  p-value `b / N`. Random redraws that equal the realized allocation by chance
  are kept.

* Randomization p-values (`compute_rand_two_sided_pval()`, their Monte Carlo
  bands, the studentized randomization-bootstrap p-values and the closed-form
  randomization-bootstrap CI) now count a redrawn statistic as a tie in both
  tails when it is within `sqrt(.Machine$double.eps)` times
  max(|observed|, largest |redraw|) of the observed one. A redraw that
  reproduces the observed allocation gives the observed statistic only up to
  rounding, so whether it counted could depend on the build, core count and
  subject order. Before, the tolerance was 1e-8 times |observed|, so an
  observed statistic of exactly 0 never caught ties at about 1e-17: an
  enumerated 12-subject `InferenceOrdinalRidit` test, with half its exact ties
  at -5.6e-17, gave a two-sided p of 0.9935 instead of 1 and a one-sided p of
  0.497 instead of 0.634. P-values with such ties can only rise.

* Randomization distributions no longer chain warm starts between
  permutations: every permutation's fit starts from the full-data fit. Chaining
  made seeded results depend on `set_num_cores()`, and for classes whose
  likelihood is not concave (registry `likelihood_concave = FALSE`) one
  replicate that landed on a wrong local optimum seeded the following ones.
  Seeded `num_cores = 1` randomization p-values and intervals change, at the
  optimizer-tolerance level for concave likelihoods (v1.0.6-TODO-61).

* Under `set_estimand("marginal_mean_diff")` / `"marginal_ratio"`, the
  randomization and bootstrap-randomization tests of `InferencePropBetaRegr`,
  `InferencePropZeroOneInflatedBetaRegr`, `InferenceCountPoisson`,
  `InferenceCountQuasiPoisson`, `InferenceCountHurdlePoisson`,
  `InferenceCountZeroInflatedPoisson` and `InferenceIncidLogRegr` now use the
  marginal statistic. Before, the observed statistic was the conditional
  coefficient while the null draws could be marginal, so p-values were wrong.
  Switching estimands with `set_estimand()` now discards cached resampling
  distributions and workers from the previous estimand, for every class with a
  marginal estimand (v1.0.6-TODO-189, v1.0.6-TODO-184).

* `InferenceRandCustom` at a nonzero `delta` now tests a coherent sharp null on
  survival, count and proportion responses, and with
  `transform_responses = "log"` or `"logit"`. Each draw used to re-add `delta`
  additively although it had been removed on the log (survival, count) or
  logit (proportion) scale, so the reference distribution matched no null
  (proportion draws could leave [0, 1]). The draws now re-apply `delta` on the
  same scale, exactly as the built-in classes do. The survival randomization CI
  now evaluates the statistic on the raw times and inverts the class's own
  p-value, so it is an interval for the log time ratio (it used to pass log
  times to the statistic). Continuous responses under the default are
  unchanged (v1.0.6-TODO-286).

* `compute_rand_two_sided_pval()` now returns `NA` when fewer than
  `max(10, floor(r/10))` randomization draws are finite on the cached
  affine-reuse path too (it required only one), matching the uncached path and
  the documentation (v1.0.6-TODO-124).

* The bootstrap randomization test
  (`approximate_rand_bootstrap_distribution_beta_hat_T()`,
  `compute_rand_bootstrap_two_sided_pval()`,
  `compute_rand_bootstrap_confidence_interval()`):
  * With a nonzero `delta` on left- or interval-censored survival data it now
    shifts the censoring bounds `y_L`/`y_R` along with the exact times. Before,
    the null distribution ignored `delta` for censored subjects (entirely, when
    every subject was censored), so its p-values and intervals on such data
    were wrong (v1.0.6-TODO-143).
  * `InferencePropGCompMeanDiff` built its null distribution from ordinary
    bootstrap refits on the observed assignment, so it was centred at the
    estimate and its p-values were near 1 even for strong effects. It now
    refits each fresh design assignment under the sharp null
    (v1.0.6-TODO-150).
  * `InferencePropZeroOneInflatedBetaRegr` now builds its null from the fresh
    design draw. Its reused-worker fast path had fitted the observed treatment
    column against the sharp-null responses, so the null draws were centred at
    the estimate (p about 0.85 where the randomization test gave 0.01). Plain
    bootstrap results do not change (v1.0.6-TODO-167).
  * The studentized and symmetric-percentile-t p-values of
    `InferenceIncidGCompRiskRatio` and `InferenceIncidKKGCompRiskRatio` now
    center at the no-effect risk ratio 1. They centered at 0, so under a true
    null the test almost never rejected (rejection rate 0.000 at 0.05, now
    0.055) (v1.0.6-TODO-151).
  * Reusable bootstrap workers now redraw assignments on the design's own
    `design_formula` matrix when the inference uses a different
    `model_formula`; covariate-aware designs (greedy, rerandomization,
    Atkinson, KK21stepwise) used to balance on the inference's columns. On
    rank-deficient draws the worker also keeps the inference's
    `model_formula` columns instead of falling back to the design's
    (v1.0.6-TODO-130).
  * With `DesignSeqOneByOneAtkinson`, or with
    `DesignSeqOneByOneKK21stepwise(condition_on_ws_for_rand_tests = FALSE)`, a
    bootstrap resample that leaves a covariate constant no longer makes the
    test fail (Atkinson) or ignore the covariates (KK21stepwise): the redraw
    now rebuilds the design's model matrix first (v1.0.6-TODO-129).

### Bootstrap, jackknife and other resampling

* Bootstrap, Bayesian-bootstrap and randomization-bootstrap p-values computed
  with `na.rm = TRUE` now return `NA` (reason
  `*_too_few_valid_replicates_fraction`, with one `edi_procedure_na_warning`)
  when fewer than 95% of the replicates are valid, instead of a p-value from
  the surviving replicates. The new argument `min_fraction_usable_samples`
  (default 0.95; `0` turns the check off) sets the minimum. This also changes
  default calls where `na.rm = TRUE` is the default:
  `compute_rand_bootstrap_two_sided_pval()`, the KM-difference Bayesian
  bootstrap and the zero-augmented count classes, and the internal bootstrap
  fallbacks of the log-rank, Gehan-Wilcoxon, RMST, KK conditional Poisson and
  ordinal g-computation classes. With sequential Monte Carlo early stopping,
  `compute_rand_bootstrap_two_sided_pval()` no longer stops on a prefix below
  the cap, and returns `NA` with reason
  `rand_bootstrap_too_few_valid_replicates_fraction` when all B draws fall
  below it. `na.rm = FALSE` and the bootstrap confidence intervals are
  unchanged (v1.0.6-TODO-12, v1.0.6-TODO-219).

* Subsampling and m-out-of-n for ratio estimands
  (`InferenceIncidGCompRiskRatio`, `InferenceIncidKKGCompRiskRatio`,
  `InferenceIncidLogRegr`, `InferenceIncidKKGEE`,
  `InferenceIncidModifiedPoisson`, `InferenceIncidLogBinomial`,
  `InferenceCountPoisson`):
  * Degenerate draws are dropped: a treatment arm with no events (logit scale:
    or only events; counts: a zero total), or a non-converged or separated
    logistic fit. They are `NaN` in the subsampling and m-out-of-n
    distributions, including with `debug = TRUE` in
    `approximate_subsampling_distribution_beta_hat_T()` and its m-out-of-n
    equivalent, which also report `num_degenerate`. Kept, these draws gave log
    risk ratios near +/-20 and made the g-computation tests almost never reject
    (null size 0.005 and 0.000 at n = 80) (v1.0.6-TODO-191,
    v1.0.6-TODO-230).
  * When fewer than `min_fraction_usable_samples` of the draws are usable, the
    p-value or interval is `NA` with reason
    `subsampling_too_few_usable_draws_fraction` or
    `m_out_of_n_too_few_usable_draws_fraction` and one
    `edi_procedure_na_warning`. The new argument defaults to 0.8; the generic
    subsampling and m-out-of-n p-value and CI methods take it and other classes
    ignore it. Degenerate draws pile up in datasets with an extreme log
    RR-hat, so at 0.95, 9% (subsampling) and 29% (m-out-of-n) of small null
    datasets returned `NA`, including most of those where the Wald test
    rejects. At 0.8 none did, and null size was 0.040 / 0.030. Intervals that
    used to be `NA` from the extreme-interval cap (up to 54% of small null
    datasets) are now finite. For the risk ratio the ordinary bootstrap remains
    the recommended resampling method (v1.0.6-TODO-230, v1.0.6-TODO-269).
  * P-values are now symmetric: the share of pivot draws with |T*| >= |t|, not
    twice the smaller tail. At small subsample sizes the log-ratio draws are
    skewed toward the observed effect, and the equal-tailed rule doubled that
    tail, so these tests rarely rejected. Null size at n = 80 rose from 0.040
    to 0.055 (g-computation RR subsampling) and from 0.015 to 0.045 (KK).
    Confidence intervals are unchanged (equal-tailed) (v1.0.6-TODO-230).

* The jackknife on blocked designs deletes smaller units and pools within
  strata (the stratified jackknife, Wolter 2007, Sec. 4.5). It used to delete
  whole strata, which left 2-4 replicates, jackknife-Wald coverage of about
  0.84, or an `NA` jackknife:
  * `DesignSeqOneByOneSPBR` and `DesignSeqOneByOneRandomBlockSize` delete one
    permuted block at a time (blocks are recorded at assignment; a trailing
    partial block is merged into the previous one). When any stratum holds
    fewer than 10 permuted blocks, the automatic unit is instead one subject
    within its stratum (`"observation_within_block"`): with 2-9 blocks in the
    smallest stratum the permuted-block jackknife-Wald test was too liberal
    (`InferenceCountPoisson`, prob_T 0.2, n = 200, `~ 1`: size about 0.06 on
    both designs at a nominal 0.05, against 0.050-0.055 deleting single
    subjects). `unit = "permuted_block"` still deletes permuted blocks.
  * `DesignFixedBlocking` deletes one subject at a time within its stratum.
  * `ObservationalDesignBlocks` with fewer than 5 blocks jackknifes one subject
    at a time within blocks (treated as strata) instead of leaving out whole
    blocks, which gave `NA`.
  * BCa bootstrap intervals and p-values on these designs take their
    acceleration from the within-stratum jackknife influence values.

  Jackknife SEs, p-values, CIs and BCa intervals change on these designs, for
  every class; coverage at beta = 0 is now about 0.92-0.97. Other designs are
  unchanged (v1.0.6-TODO-4, v1.0.6-TODO-231, v1.0.6-TODO-270).

* Jackknife-Wald tests and intervals on the stratified deletion units
  (`"permuted_block"`, `"observation_within_block"`: SPBR, RandomBlockSize,
  FixedBlocking and few-block `ObservationalDesignBlocks`), including the
  g-computation risk-ratio log-scale jackknife, use the t distribution with
  sum_h(n_h - 1) degrees of freedom instead of the normal. SPBR incidence
  coverage at beta 0 rises from about 0.93 to 0.95. Unstratified units are
  unchanged (v1.0.6-TODO-231).

* With fewer than 5 deletion units (for example leave-one-block-out with 2 to
  4 blocks or clusters), the jackknife estimate, bias, standard error, Wald
  p-value and Wald interval are now `NA` with an `edi_procedure_na_warning`
  (reason `jackknife_too_few_deletion_units`), and so are BCa bootstrap
  intervals and p-values (`type = "bca"`, plain and Bayesian; reason
  `bootstrap_bca_jackknife_too_few_deletion_units` /
  `bayesian_bootstrap_bca_jackknife_too_few_deletion_units`), whose
  acceleration comes from that jackknife. With G units the jackknife variance
  has G - 1 degrees of freedom, and the normal-reference Wald interval covers
  only 70% to 86% at G = 2 to 4; 2 blocks gave a finite BCa interval with an
  acceleration of exactly 0. Results with 5 or more units are unchanged
  (v1.0.6-TODO-135).

* The default BCa bootstrap p-value (`compute_bootstrap_two_sided_pval()` and
  `compute_bayesian_bootstrap_two_sided_pval()`, `type = "bca"`) now returns
  the 2/B floor instead of `NA` when the null value lies outside the bootstrap
  distribution, matching the percentile, symmetric and studentized types
  (v1.0.6-TODO-75, v1.0.6-TODO-114). When the BCa adjustment is on the
  boundary the p-value is still `NA` but now warns
  `edi_bootstrap_bca_boundary_warning`, like the BCa interval, and at
  B >= 501 that warning no longer recommends increasing B (v1.0.6-TODO-92).

* The bootstrap and Bayesian-bootstrap "extreme interval" check:
  * no longer rejects wide intervals for log-ratio and link-scale estimands
    (log odds, rate, risk, hazard and time ratios; probit, cloglog, cauchit and
    stereotype effects) just because they are wider than 5 outcome SDs. Such
    an interval is now kept when it is at most 10 robust SDs (MAD) of the
    bootstrap replicates wide and both bounds are within +/-10 on the link
    scale. Example: `InferenceOrdinalPropOddsRegr` on a 10-cluster design now
    returns its bootstrap interval instead of `NA` (v1.0.6-TODO-157);
  * always rejects a log-ratio or link-scale interval with a bound beyond
    +/-10 (a ratio of about 22,000), whatever the outcome's SD; large-SD counts
    used to let degenerate log-rate-ratio intervals such as [-25.8, -5.0]
    through (v1.0.6-TODO-160);
  * on left- or interval-censored survival data (RMST, the KM median
    difference, and the asymptotic intervals that fall back to the bootstrap)
    no longer rejects intervals as "extreme" and returns `NA`: it now measures
    the outcome's spread from the exact times, interval midpoints and censoring
    times instead of the all-`NA` exact response (v1.0.6-TODO-91).

  Separation-driven intervals are still rejected, and intervals that were
  accepted before are unchanged.

* For `InferenceIncidGCompRiskRatio` and `InferenceIncidKKGCompRiskRatio`, the
  stability checks now judge the risk ratio on log(RR) everywhere. Skewed but
  legitimate intervals such as [0.76, 6.5] are kept and degenerate ones
  reaching about 1e-10 are rejected; a few replicates with near-zero control
  risk no longer make the percentile/BCa interval `NA`; subsampling and
  m-out-of-n intervals reaching a ratio beyond e^10 (e.g. [3e-5, 2.8]) are now
  `NA` with a warning; and the basic bootstrap and basic/Wald
  Bayesian-bootstrap intervals now run the extreme-interval check, so
  degenerate intervals such as [1.4e-8, 20] are no longer returned silently
  (v1.0.6-TODO-160, v1.0.6-TODO-175). Their jackknife-Wald p-value and
  interval now use the shared jackknife guards: fewer than 5 deletion units,
  failed or zero leave-one-unit-out risk ratios, and extreme replicates give
  `NA` with an `edi_procedure_na_warning` naming the reason, where before the
  result was a finite value (with 3 units, or intervals from 1e-13 to 1e14) or
  a silent `NA`. Results with 5 or more units and no failure are unchanged
  (v1.0.6-TODO-137).

* Bootstrap and jackknife replicates on rank-deficient resamples (for example
  leave-one-block-out with the strata column in `design_formula`) now equal a
  refit on the resampled rows:
  * About 30 regression classes (logistic, probit, modified Poisson, risk
    difference, quasi-Poisson, beta, the ordinal regressions, Weibull,
    stratified Cox, and the KK OLS, robust, GLMM, hurdle and conditional
    classes) no longer fail or silently drop the covariates; several silently
    fitted the unadjusted model on such draws (v1.0.6-TODO-123).
  * BCa bootstrap and jackknife intervals on `DesignFixedBlocking` with a
    `design_formula` that names the strata column are no longer `NA`: the
    model matrix is rebuilt correctly when a resample leaves a formula column
    constant. `InferenceContinLin` also rebuilt its covariates incorrectly on
    rank-deficient resamples (v1.0.6-TODO-108, v1.0.6-TODO-107).
  * Zero-inflated and hurdle Poisson/negative-binomial classes are no longer
    `NA` on a resample that makes a covariate constant, and the
    non-reusable-worker bootstrap refit no longer reuses the full-data
    covariate matrices, which R silently recycled against the resampled rows
    whenever `model_formula` is not `~ .` (v1.0.6-TODO-126).
  * `InferencePropBetaRegr` was passed a warm start sized for the full design;
    the reduced fit failed, and the column-dropping fallback then dropped a
    real covariate as well, which moved the replicate (by about 1e-3 on the
    logit scale in the test case). Full-data estimates are unchanged.

* The bootstrap and randomization-bootstrap refits that copy the inference
  object for each draw (used when the reusable worker is off) now take the
  draw's rows of the design's `y_L`, `y_R` and `y_original`, and clear every
  other private cache still holding the parent's rows. Randomization-bootstrap
  null draws on interval-censored data were all `NA` for the Weibull and
  log-rank classes and wrong for the KM median difference
  (v1.0.6-TODO-131).

* Studentized (bootstrap-t) intervals and p-values for the g-computation
  classes are no longer `NA`:
  * `InferencePropGCompMeanDiff`, `InferenceIncidGCompRiskDiff` and
    `InferenceIncidGCompRiskRatio`: the nonparametric and Bayesian bootstrap
    were `NA` on every design (no standard error was exposed to the bootstrap,
    and weighted refits returned none); they now use the Wald standard error
    and a weighted HC0 delta-method standard error. Their studentized
    randomization-bootstrap p-values used to fall back to the percentile method
    without saying so (v1.0.6-TODO-134).
  * `InferenceOrdinalGCompMeanDiff`, `InferenceIncidKKGCompRiskDiff` and
    `InferenceIncidKKGCompRiskRatio`: weighted refits now supply a weighted
    delta-method standard error (weighted inverse information for the ordinal
    model, a weighted matched-pair cluster sandwich for KK), equal to the usual
    standard error at unit weights. The KK classes' studentized nonparametric
    bootstrap and studentized bootstrap randomization test now also use the
    real standard error (v1.0.6-TODO-149).

* `InferencePropGCompMeanDiff`: the leave-one-block/pair-out jackknife (and
  BCa on blocked designs), subsampling and m-out-of-n bootstrap no longer
  return all-`NA` on blocked or matched designs (and, for subsampling and
  m-out-of-n, on every design); the worker now reads row indices from
  list-shaped resampling draws (v1.0.6-TODO-127).

* KK IVWC Bayesian bootstrap: replicates are now weighted refits of each
  class's own inverse-variance-weighted estimator (stratified Cox, LWA Cox,
  OLS, conditional logit, mean difference, Newcombe, rank regression). They
  used to be a raw mean difference, all zero for
  `InferenceSurvivalKKStratCoxPHIVWC`. `InferenceContinKKQuantileRegrIVWC` and
  `InferencePropKKQuantileRegrIVWC` support the Bayesian bootstrap, each
  replicate refitting both halves by weighted `quantreg::rq()` under the
  Dirichlet weights and pooling them by inverse variance (see Breaking changes
  for the classes that no longer offer it). Also fixed: the Weibull frailty
  IVWC randomization statistic (wrong fixed parameter in the reservoir refit,
  state-dependent pooling, dropped Loggamma covariates), the Wilcox IVWC
  worker returning the W statistic to m-out-of-n, subsampling and jackknife on
  fixed matched designs, and the rank-regression ISMB seed depending on row
  names (v1.0.6-TODO-217, v1.0.6-TODO-235).

* `InferenceSurvivalKKStratCoxPHIVWC`,
  `InferenceSurvivalGLMMWeibullFrailtyNormalIVWC` and
  `InferenceSurvivalGLMMWeibullFrailtyLoggammaIVWC`:
  `compute_estimate(estimate_only = TRUE)` now returns the same
  inverse-variance-weighted combination as `compute_estimate()`; it used
  sample-size weights (StratCox) or 50/50 weights (Weibull frailty). Jackknife,
  reusable-worker and slow-path resampling replicates, and the CIs and
  p-values built from them, now resample the reported estimator and change.
  Results from a fresh full call are unchanged. The Weibull frailty classes
  and `InferenceIncidKKCondLogitIVWC` also no longer lose their standard error
  (`NA` Wald CI and p-value) when `estimate_only = TRUE` was called first.
  Resampling is about 20% slower for the Weibull frailty classes
  (v1.0.6-TODO-132).

### Model fits: all response types

* A Wald confidence interval or p-value whose standard error is unavailable
  now returns `NA`, records the reason (`procedure_failure_reason$wald`) and
  warns once per fit with class `edi_wald_unavailable_warning`. It no longer
  substitutes the nonparametric bootstrap, which these classes used to do
  silently or with an unclassed warning: `InferenceCountKKHurdlePoissonOneLik`
  (`testing_type = "wald"` and `compute_wald_*()`), `InferenceCountHurdlePoisson`,
  `InferenceCountZeroInflatedPoisson`, `InferenceCountZeroInflatedNegBin`,
  `InferenceOrdinalGCompMeanDiff` (asymptotic and `compute_wald_*()`), the
  confidence intervals of `InferenceSurvivalLogRank` and
  `InferenceSurvivalGehanWilcox` (and so the log-rank class's CI-inverted
  p-value), and the right-censored intervals and p-values of
  `InferenceSurvivalKMDiff` and `InferenceSurvivalRestrictedMeanDiff`. The
  testing type you ask for is the test you get; call
  `compute_bootstrap_confidence_interval()` or
  `compute_bootstrap_two_sided_pval()` for the bootstrap. On left- and
  interval-censored data, where the KM-median and RMST differences have no
  analytic standard error, those two classes still return the bootstrap
  (v1.0.6-TODO-380).

* The asymptotic rank-test p-values no longer fall back to the bootstrap:
  `InferenceSurvivalLogRank$compute_asymp_log_rank_two_sided_pval_for_treatment_effect()`
  when the log-rank null variance (right-censored) or `interval::ictest()`'s
  p-value (left- / interval-censored) is unavailable, and
  `InferenceSurvivalGehanWilcox$compute_asymp_two_sided_pval()` when the
  interval-censored p-value is unavailable. They now return `NA`, record
  `procedure_failure_reason$rank_test` (`"rank_test_asymptotic_pvalue_unavailable"`)
  and raise one `edi_rank_test_unavailable_warning` (an
  `edi_procedure_na_warning`) per fit. Call `compute_bootstrap_two_sided_pval()`
  for the bootstrap (v1.0.6-TODO-417).

* Wald standard errors, p-values and CIs of likelihood-backed classes now
  always use the observed information, and `compute_wald_confidence_interval()`,
  `compute_wald_two_sided_pval()`, `get_standard_error()`, `InferenceSuite`'s
  `se` column and the CI-inversion seeds use the same standard error as
  `compute_asymp_confidence_interval()`. For
  `InferenceIncidBinomialIdentityRiskDiff`, `InferenceIncidLogBinomial`,
  `InferenceContinKKGLMM` and `InferenceCountKKGLMM` they used a different
  information matrix (or, for the Count KK GLMM, skipped the jackknife
  inflation), 1% to 26% apart. `set_information_preference()` affects only
  score tests and score CIs ("fisher" stays the default there). For the
  cumulative-link ordinal classes under the default "fisher" preference, the
  `se` column, the Wald fallback used when the fit has no SE, and CI-inversion
  step sizes now use the observed SE, so score CI endpoints move within the
  root finder's tolerance (v1.0.6-TODO-220, v1.0.6-TODO-215).

* Count, probit and other likelihood fits no longer report convergence too
  early, or a correct fit as unconverged, when the design is ill-conditioned or
  a covariate has a large scale or offset. The L-BFGS wrapper, Newton and the
  Poisson and probit IRLS kernels share a scale-aware Newton-decrement rule
  (glm's relative deviance tolerance); an L-BFGS stop that fails it is
  finished with damped Newton steps. Example: `InferenceCountNegBin` on
  `colon` gave -0.248 (reported converged) where `MASS::glm.nb` gives -0.211;
  it now gives -0.211. Fits that already met the gradient test are unchanged
  (v1.0.6-TODO-169, v1.0.6-TODO-170).

* Inference objects now detect covariates that make the response (on a scale
  suited to its type) an exact linear function of treatment and covariates,
  which in a randomized experiment almost always means leakage. They drop
  those columns from every fit and resampling replicate and raise one
  `edi_perfect_predictor_warning` naming them. Results on data without a
  perfect predictor are unchanged (v1.0.6-TODO-158).

* `InferenceAllSimpleWilcox` now returns the Hodges-Lehmann estimate (the arm
  difference) and the ties-corrected rank-sum p-value when each arm is
  constant, instead of an `NA` estimate. The rank-test confidence interval does
  not exist there, so it is returned as `NA` with a classed
  `edi_wilcox_ci_unavailable_warning` (v1.0.6-TODO-59).

### Continuous responses

* `InferenceContinKKGLMM`'s parametric bootstrap (`compute_param_bootstrap_*()`
  and the likelihood-ratio bootstrap) simulated each dataset with the residual
  and pair standard deviations swapped, so when the pair SD was near 0 the
  simulated data had almost no within-pair noise: the bootstrap CI came out
  about 40-70 times narrower than the Wald CI and the p-value sat at its floor
  (a 5% test rejected a true null 75% of the time in a small simulation; 10%
  after the fix, the likelihood-ratio bootstrap 6.7% before and 8.3% after).
  The simulator now reads the variance components in the kernel's order
  (v1.0.6-TODO-291, v1.0.6-TODO-56).

* The C++ robust-regression kernel (`fast_robust_regression_cpp()`, used when
  `use_rcpp = TRUE`, the default) now computes the same estimator as
  `MASS::rlm()`. Results change for `InferenceContinRobustRegr`,
  `InferenceContinKKRobustRegrIVWC`, `InferenceContinKKRobustRegrOneLik` and
  the robust randomization/bootstrap kernel:
  * With `method = "M"`, the estimate changes. The kernel fixed the MAD scale
    once, from the OLS residuals (which outliers pull), where `rlm()`
    re-estimates it every iteration, and it stopped on the change in the
    coefficients rather than in the residuals. The two paths differed by about
    1% (up to 6%); they now agree to rounding error. The default
    `method = "MM"` keeps its fixed scale, so its estimates do not change.
  * With `method = "M"`, the fit now stops at once when its OLS start is an
    exact fit (median absolute residual 0), returning the start as converged,
    as `MASS::rlm` does. It used to floor the start scale at 1e-10 first, so it
    took one more weighted step; when the zero-residual points did not pin down
    every coefficient, that step moved the estimate away from `rlm`'s. Fits
    whose start has a nonzero MAD are unchanged (v1.0.6-TODO-273).
  * With either method, the standard error now includes the small-sample
    factor kappa that `summary.rlm()` applies, so standard errors are slightly
    larger, and the KK IVWC classes' inverse-variance weights change with them.
  * The KK robust classes' default `maxit` is 100 for every number of
    covariates (it was 10 to 20, below what `rlm()` needs once the scale is
    re-estimated). A fit that still does not converge now gives `NA`, as the
    `use_rcpp = FALSE` path already did, instead of the unconverged iterate.

* The CR2 cluster-robust standard error used by `InferenceContinOLS` and
  `InferenceContinLin` on cluster designs no longer falls back silently to the
  independent-subjects SE when the response is measured in small units (e.g.
  y * 1e-8): the not-estimable floor is now relative to the scale of the
  response, and the variance matches `clubSandwich::vcovCR(type = "CR2")` at
  every scale (v1.0.6-TODO-58).

### Incidence responses

* `InferenceIncidRiskDiff` returns the finite risk-difference estimate on a
  perfect fit (e.g. `y = w`, RD = 1, or an all-zero response, RD = 0) instead of
  `NA`; only the HC0 standard error is non-estimable there (reason
  `model_standard_error_unavailable`). The zero sandwich variance used to make
  every column-dropping refit fail, which lost the estimate (v1.0.6-TODO-389).

* `InferenceIncidKKGEE` and `InferencePropKKGEE` return `NA` for the asymptotic
  p-value and confidence interval, with `edi_logistic_separation_warning`,
  only when the data are (quasi-)completely separated. Before, the collapsed
  sandwich standard error gave p ~ 0 under separation. A fitted probability
  within 1e-8 of 0 or 1 alone does not trigger this: a single high-leverage
  subject can cause one in a fit whose solution exists (in one example,
  estimate 0.67 and p 0.45, where that screen alone gave `NA`), so the screen
  is confirmed by an exact separation check. Separated fits warn once; the
  point estimate is unchanged. `InferenceOrdinalKKGEE` does the same, and the KK GEE
  jackknife methods now return `NA` with a warning (reason
  `jackknife_full_data_separation`) when the full-data fit is separated,
  instead of meaningless finite values (a jackknife estimate of the wrong sign
  was seen). The ordinal KK GEE also no longer returns a silent `NA` fit when a
  standard error is requested after an estimate-only fit on separated data
  (v1.0.6-TODO-118, v1.0.6-TODO-122, v1.0.6-TODO-274).

* `InferenceIncidBinomialIdentityRiskDiff` and `InferenceIncidLogBinomial`:
  * They no longer silently drop covariates when the default cold start lies
    outside the mean support. The least-squares start could give a fitted
    probability outside [0, 1], so the kernel stopped after one iteration and
    the class reported a reduced model. The start is now pulled 90% of the way
    to the support boundary, toward the intercept-only fit; feasible starts are
    untouched. Estimates, intervals and p-values change on data where the old
    fit failed, including some bootstrap and jackknife replicates. Bootstrap
    subset copies made outside an active resampling operation (for example the
    outer loop of `ci_calibrated_bootstrap()`) now follow the same warm-start
    policy as copies made inside one, instead of inheriting the parent's warm
    start (v1.0.6-TODO-142).
  * The identity- and log-binomial kernels (and their weighted variants) no
    longer report convergence short of the maximum likelihood estimate when a
    start lies next to a mean bound: convergence now also requires the
    observed-information Newton step to agree, so randomization and bootstrap
    draws reach the MLE (v1.0.6-TODO-221). When Fisher scoring is slow near
    (not on) a mean bound, they switch to observed-information Newton steps
    after 20 iterations: a fit that used to hit the iteration cap, drop
    covariates and report a different estimate (0.083 vs the MLE 0.167) now
    reaches the MLE (v1.0.6-TODO-267). They also redo a fit from the cold start
    when a warm Fisher information from other data makes the first step fail,
    instead of returning the warm start unconverged (v1.0.6-TODO-209).
  * Randomization p-values are reproducible and the same on the
    reusable-worker and slow paths. For the identity link, warm-started refits
    that stalled at their start were counted as null draws equal to the
    observed estimate (about 30% of draws), and the observed statistic drifted
    between calls; a stalled fit now refits cold (v1.0.6-TODO-205). For the log
    link, the randomization statistic is now the cached point estimate, so it
    matches the reusable worker and repeated seeded calls agree
    (v1.0.6-TODO-209).

* The logistic regression kernel (`fast_logistic_regression_cpp`,
  `_weighted_cpp`, `_with_var_cpp`) now reruns a non-converging IRLS fit with
  step halving, so a poor warm start (e.g. in the g-computation bootstrap
  refits) converges instead of running to |b| ~ 1e9. When the absolute
  gradient test fails, it also accepts a scale-aware Newton-decrement
  criterion, so fits with large-offset covariates are no longer reported as not
  converged (v1.0.6-TODO-192, v1.0.6-TODO-170). In that rerun the step taken
  at the last allowed iteration is now checked too: a fit that hit `maxit`
  could return a log-likelihood far below its starting point (e.g. -36768
  against -408 from a far warm start at `maxit = 1`); it now never returns a
  worse fit than it started from. A fit that stops at `maxit` also reports its
  fitted probabilities, score, gradient norm and Fisher information at the
  returned coefficients; before, they belonged to the iterate one step
  earlier, even when the fit was declared converged. Coefficients of fits that
  converged before are unchanged (v1.0.6-TODO-272).

* The g-computation risk-ratio and risk-difference classes
  (`InferenceIncidKKGCompRiskRatio` / `RiskDiff`,
  `InferenceIncidGCompRiskRatio` / `RiskDiff`) no longer reuse a non-converged
  weighted refit as the starting point for the next bootstrap replicate. In the
  KK classes one such fit made every later Bayesian-bootstrap replicate return
  RR = 1 (RD = 0) with an `NA` standard error, causing undercoverage and
  non-finite intervals. A failed refit is now retried from the full-data fit
  and then cold, and is never cached (v1.0.6-TODO-192).

* `InferenceIncidExactZhang`:
  * `compute_estimate()` now returns the Haldane-Anscombe log odds ratio of the
    pooled 2x2 table over all subjects, as documented. It used only the
    unmatched (reservoir) subjects, so on matching designs it ignored the
    matched pairs and was always 0 when every subject was matched. Bernoulli
    designs, the exact p-values and the exact confidence intervals are
    unchanged by this fix (v1.0.6-TODO-147).
  * `compute_exact_confidence_interval()` (and the `type = "Zhang"`
    randomization CI for incidence) now inverts the combined test it reports.
    Its endpoint search started from the log odds ratio of the reservoir
    subjects only. With every subject matched (`DesignFixedBinaryMatch`) that
    is always 0, so the interval held 0 even when the test rejected (coverage
    1.00 at the null); with a small reservoir (KK designs at large n) a start
    the test rejects gave a wrong endpoint (coverage 0.85-0.88 at n = 1000 on
    `DesignSeqOneByOneKK21`, while the test's size was 0.03). The search now
    starts from a point the combined test accepts. Intervals that already
    started from an accepted point do not change.
  * The exact confidence interval is now the convex hull of every effect value
    the combined exact test accepts (Blaker 2000; Fay 2010). The combined
    p-value is not monotone, and the interval used to be only the accepted
    piece around the search start, too narrow in about 1-2% of matching-design
    cases. An endpoint on one of the p-value's jumps is now reported at the
    jump itself (e.g. exactly 0 instead of -1e-7); other endpoints move by at
    most 1e-6. The interval takes 1.7-2.8x as long (v1.0.6-TODO-233).
  * On a matching design the exact interval now returns `NA` bounds with an
    `edi_procedure_na_warning` (reason `exact_ci_empty_acceptance_set`) when
    the matched-pair and reservoir parts of the combined exact test reject
    every log odds ratio; before, it returned a near-zero-width interval at a
    rejected point. When the search's starting points are all rejected, a grid
    search now finds an accepted region the old search missed
    (v1.0.6-TODO-216).

* `InferenceIncidExactFisher` now reports the estimate as nonestimable (reason
  `"exact_fisher_conditional_mle_infinite"`) when the conditional MLE of the
  log odds ratio is infinite, as happens when the table is separated (for
  example, every discordant matched pair favors the same arm). It used to
  return `Inf` or `-Inf`, which `InferenceSuite` listed as an "ok" row. The
  exact p-value and confidence interval are unchanged.

### Count responses

* `InferenceCountHurdleNegBin` no longer drops its covariates when the positive counts are
  Poisson-like (v1.0.6-TODO-425). The zero-truncated negative-binomial count part can then stop
  at an enormous dispersion (theta of 1e7 to 1e15, depending on the platform's floating point),
  where its observed information is numerically meaningless; the treatment variance came out
  negative, the fit was rejected and the class fell back silently to the treatment-only model,
  a different estimate, without its hurdle separation warning. At theta >= 1e4 an unusable
  information is now replaced by the information of the Poisson limit (the zero-truncated
  Poisson count part, dispersion dropped), so the covariate fit is kept and its standard error
  matches `InferenceCountHurdlePoisson`'s. Fits whose information was usable are unchanged.

* Count-model results no longer depend on what was computed before
  (v1.0.6-TODO-345). `InferenceCountNegBin`'s score / gradient /
  likelihood-ratio null fits now always start from the full-data MLE instead of
  the object's mutable warm start (which a score-CI search moved), so the score
  p-value is the same with and without a prior CI (it was 0.8837140 fresh and
  0.8837136 after a CI in the docs-scenario case). `InferenceCountPoisson`,
  `InferenceCountQuasiPoisson` and `InferenceCountRobustPoisson` no longer keep a
  separated fit (a coefficient beyond +-15, e.g. every control count 0) as a
  warm start: randomization refits started there could not move, so every draw
  equalled the observed estimate and the randomization p-value was 1 (or NA).
  They now cold-start, as a fresh fit does.

* `InferenceCountPoisson`, `InferenceCountQuasiPoisson` and `InferenceCountRobustPoisson`
  no longer return an estimate of 0 for large counts (cell means around 2e4) under the default
  zero cold start (v1.0.6-TODO-394, v1.0.6-TODO-395, v1.0.6-TODO-396). The first IRLS step from
  `beta = 0` overshot so far that no step-halving was accepted and the fit stopped at `beta = 0`,
  unconverged, which the classes accepted. The Poisson IRLS kernel (`fast_poisson_regression_cpp()`
  and its weighted / with-variance / quasi-Poisson variants) now refits once from the
  `log(y + 0.1)` start when the zero start does not converge, and the three classes reject an
  unconverged fit instead of reporting it. Fits that converged from the zero start are unchanged.
  The kernel part takes effect after the package is rebuilt.

* `InferenceCountPoisson`: `testing_type = "lik_ratio_bartlett_approx"` (and
  `compute_lik_ratio_bartlett_approx_confidence_interval()` /
  `_two_sided_pval()` and the best-available
  `compute_lik_ratio_bartlett_confidence_interval()` / `_two_sided_pval()`) is
  now the model-only Bartlett-corrected likelihood-ratio test, as it already
  was on `InferenceCountKKCondPoissonOneLik` and
  `InferenceCountKKHurdlePoissonOneLik`. It used to report the larger of that
  p-value and the design jackknife-Wald p-value, and the union of the two
  intervals, so its intervals can now be narrower and its p-values smaller.
  The old result is the new testing type
  `"lik_ratio_bartlett_approx_design_conservative"`, which reproduces it
  exactly (v1.0.6-TODO-380).

* `InferenceCountZeroInflatedPoisson`, `InferenceCountHurdlePoisson`,
  `InferenceCountZeroInflatedNegBin` and `InferenceCountHurdleNegBin`:
  `compute_asymp_confidence_interval()` and `compute_asymp_two_sided_pval()`
  now use the test chosen with `set_testing_type()`. They always returned the
  Wald result, so `"score"`, `"gradient"`, `"lik_ratio"` and
  `"lik_ratio_bartlett_approx"` gave the Wald p-value and interval; each now
  equals the matching `compute_<type>_two_sided_pval()` /
  `_confidence_interval()`. Wald results are unchanged. Also,
  `InferenceCountHurdleNegBin$compute_gradient_confidence_interval()` returned
  the Wald interval unless the testing type was set to `"gradient"`; it now
  always inverts the gradient test (v1.0.6-TODO-413).

* `InferenceCountPoisson`: the design-conservative tests (every asymptotic and
  likelihood test, which report the larger of the model-based and jackknife
  p-values and the union of the two intervals) lost their jackknife half on
  blocking designs whose automatic jackknife unit is the whole block, such as
  `DesignSeqOneByOneRandomBlockSize`. With fewer than 5 blocks that jackknife
  is `NA`, so the raw Poisson test was reported alone, and it is
  anti-conservative under overdispersion: with `~ 1` on a 4-stratum design it
  rejected a true null 17-19% of the time at a nominal 5%. The class now falls
  back to the stratified delete-1 jackknife,
  `unit = "observation_within_block"` (Wolter 2007, Sec. 4.5), the estimator
  `DesignFixedBlocking` now uses automatically, which brings the size to about
  3-5%. On these designs p-values can rise and intervals widen. Other designs
  and other classes are unchanged (v1.1.0-TODO-218).

* `InferenceCountZeroInflatedNegBin` no longer accepts a fit that is not the
  maximum-likelihood fit. Its default Newton-Raphson fitter, started from a
  warm start, could stop at the zero-inflation-off negative binomial fit or on
  a separation ridge even when a fit with a higher likelihood existed. This
  happened most often on the permuted data of the randomization test (13-14% of
  draws at n = 50), which then rejected a true null about 8% of the time
  instead of 5%. A fit that looks suspect (not converged, at the
  zero-inflation boundary, a zero-inflation coefficient beyond 10 in absolute
  value, or a gradient norm above 1e-5) is now refit with L-BFGS from a cold
  start and from the warm start, and the fit with the highest likelihood is
  kept. This applies to every fit the class makes: the estimate, the tests and
  CIs, and the randomization and bootstrap draws. Point estimates can change
  where the old fit was not the maximum (they now agree with
  `pscl::zeroinfl()`), randomization p-values change, and small samples run
  more slowly because about half the fits at n = 50 need the extra refits
  (v1.0.6-TODO-222).

* `InferenceCountZeroInflatedPoisson`: each fit also runs L-BFGS from
  `pscl::zeroinfl()`'s default start and from a start with a sharpened zero
  part, and keeps the fit with the lowest negative log-likelihood. Estimates
  that sat at an interior local maximum change (e.g. 1.138 to -0.466, now
  matching pscl), and small-sample fits that stopped unflagged at an interior
  local maximum below a separated zero-inflation ridge now reach the higher
  likelihood and carry the zero-part separation warning; fits already at the
  maximum are unchanged. ZIP fits are about 1.8x slower (v1.0.6-TODO-152,
  v1.0.6-TODO-232).

* `InferenceCountZeroInflatedPoisson` / `InferenceCountZeroInflatedNegBin`:
  randomization, bootstrap-randomization and parametric-bootstrap refits are no
  longer warm-started from a full-data fit whose zero-inflation part sits on a
  flat ridge (a fitted zero-inflation logit of 10 or more in absolute value);
  they are cold-started like a fresh fit. On such data every ZIP randomization
  replicate used to differ from a fresh fit (by up to 0.84), and so did half the
  ZINB ones (up to 0.64). The ZIP bootstrap-randomization reusable worker now
  equals the slow path. Results on data with a well-identified zero part are
  unchanged (v1.0.6-TODO-30).

* When the zero-inflation (or hurdle) part of
  `InferenceCountZeroInflatedPoisson`, `InferenceCountZeroInflatedNegBin` or
  `InferenceCountHurdlePoisson` has no finite maximum likelihood estimate, its
  coefficients are now reported as `NA` and the count-part treatment estimate
  is kept. If the zero-inflation part is only driven toward no inflation (no
  fitted zero-inflation probability above 5%, or ZINB's zero-inflation-off
  boundary fit), a message of class `edi_no_zero_inflation_message` says there
  is no evidence of zero inflation; otherwise (some subject pushed to a
  structural zero, and always for the hurdle part) a warning of class
  `edi_zero_part_separation_warning` (a subclass of
  `edi_logistic_separation_warning`) is raised. `InferenceCountHurdleNegBin`
  now raises the same warning when its hurdle part is separated
  (v1.0.6-TODO-152, v1.0.6-TODO-218).

* Zero-augmented count models (`InferenceCountHurdlePoisson`,
  `InferenceCountZeroInflatedPoisson`, `InferenceCountZeroInflatedNegBin`,
  `InferenceCountHurdleNegBin` and the KK hurdle-Poisson classes) now drop
  count-part covariates that are aliased on the subjects with a positive count,
  the same as what `glm` does with aliased columns, with one
  `edi_covariate_dropped_warning`. Previously such fits drifted along an
  unidentified direction (arbitrary ZIP/ZINB estimates, `NA` standard errors and
  CIs) or, with few positive counts, were `NA`; they now give the estimate of
  the model without those columns. Results on full-rank data are unchanged
  (v1.0.6-TODO-195).

* Hurdle and zero-inflated count models (`InferenceCountHurdlePoisson`,
  `InferenceCountHurdleNegBin`, `InferenceCountZeroInflatedPoisson`,
  `InferenceCountZeroInflatedNegBin`, and the KK hurdle-Poisson classes) now
  report the treatment effect as non-estimable when the positive counts do not
  identify the count-part treatment coefficient (e.g. a single positive count).
  The fit used to return its starting values, so the estimate was arbitrary and
  the randomization null distribution collapsed to a constant equal to it
  (v1.0.6-TODO-186, v1.0.6-TODO-195). For the hurdle models, when every
  positive count in one arm equals 1, the count-part treatment estimate is now
  `NA` with an `edi_hurdle_count_mle_not_finite_warning` (its MLE is infinite)
  instead of the optimizer's stopping point (v1.0.6-TODO-195).

### Ordinal responses

* The KK CLMM classes (`InferenceOrdinalKKCLMM`, `...Probit`, `...Cauchit`,
  `...Cloglog`) integrate the random intercept with a 60-node Gauss-Hermite rule
  instead of 20 (owner ruling, v1.0.6-TODO-48; the Poisson GLMM made the same
  change on 2026-10-24). At a fitted random-intercept SD of about 2 or more the
  20-node rule's likelihood was off enough that the fit was not the MLE: on a
  cloglog example (n = 60) the treatment estimate was 0.8146 against
  `ordinal::clmm`'s 0.7755 and is now 0.7752. Every KK CLMM estimate, SE,
  p-value and CI changes slightly (typically by 1e-5 or less at a small SD). The
  kernel runs its variance multistart on a 20-node rule and refits only the
  winner on the 60-node rule, from its estimates (the reported fit is the
  60-node optimum), so a fit takes about 1.1-1.5 times as long as with 20 nodes
  instead of 2.3-3 times.

* The KK CLMM classes (`InferenceOrdinalKKCLMM`, `...Probit`, `...Cauchit`,
  `...Cloglog`) fit faster at large n, most visibly in randomization tests.
  The native kernel now polishes the best of its starts and judges
  convergence by the projected gradient (a KKT test at the sigma -> 0
  boundary), taking damped Newton steps when L-BFGS stops short; before, it
  reported LBFGSpp's lenient flag and the R side retried every fit whose
  gradient norm exceeded 1e-4 with a full five-start Newton run, which at
  n = 1000 fired on 35-65% of randomization redraws and cost 6-9 s each. The
  retry, now rare, starts from the fitted point only (the extra log-sigma
  starts are kept for a far-from-stationary boundary fit), and a fit whose
  projected gradient is already below that 1e-4 acceptance is not polished, so
  no fit pays for both the polish and the retry. Measured against 1.0.5 with
  the 60-node rule above included (calibration design, null, SeqOneByOneKK14
  and FixedBinaryMatch, same seeds and redraws, r = 21, one core): a
  randomization p-value at n = 1000 with `~ .` is 2.7x-3.8x faster for logit
  and 1.4x for Cauchit (a single logit fit drops from about 7 s to 1.1-1.2 s);
  with `~ 1` at n = 1000 and at n = 200, where 1.0.5 rarely retried, it is
  1.0x-1.9x slower, the price of the 60-node rule. Against the 20-node kernel
  change alone the gain was 2.1x-4.0x at n = 1000 `~ .` (v1.1.0-TODO-265).
  Estimates, SEs and Wald p-values move by at most 5e-6 (n = 50, 200, 1000;
  all four links, both formulas). At n = 50 a few
  degenerate randomization redraws (sigma near e^4, |treatment| 12-61) that
  used to be `NA` now return a value, so some n = 50 randomization p-values
  move (5 of 80 checked, by up to 0.04). `fast_ordinal_clmm_cpp()` gains
  `variance_multistart` and returns `params`, `lbfgs_gradient_norm`,
  `variance_boundary_hit`, `variance_boundary_tau_score` and the
  `newton_polish_*` diagnostics; its `converged` and `gradient_norm` now
  describe the projected gradient (`converged` means a projected gradient norm
  of at most `max(1e-4, eps_g)`), and with `n_gh` above 20 its L-BFGS
  multistart runs on 20 nodes before the final refit (v1.1.0-TODO-265).

* The cumulative-link ordinal classes (`InferenceOrdinalPropOddsRegr`,
  `InferenceOrdinalOrderedProbitRegr`, `InferenceOrdinalCauchitRegr`,
  `InferenceOrdinalCloglogRegr`) now use the expected Fisher information
  wherever "fisher" information is used; before, it was the observed
  information under a "fisher" label. This changes default score-test p-values
  and score CIs, and improves small-sample score-test size for the cauchit and
  cloglog links (n = 40: 0.092 to 0.053 for cauchit).
  `InferenceOrdinalPropOddsRegr` now offers `set_information_preference("fisher")`
  and uses it by default. Wald and likelihood-ratio results are unchanged
  (v1.0.6-TODO-201).

* `InferenceOrdinalPartialProportionalOddsRegr`: when a nonparallel covariate
  makes it fit through `VGAM::vglm`, the Wald standard error, CI and p-value
  now use the observed information at VGAM's estimate rather than VGAM's
  expected (Fisher-scoring) information, matching the fast solver and the
  `ordinal::clm` fallback. Estimates are unchanged; on simulated data the SE
  moved by a median of 0.1-0.8% at n = 40-300 (at most about 6%). If the
  observed information is not positive definite, the class falls back to
  `ordinal::clm` (v1.0.6-TODO-215).

* `InferenceOrdinalGCompMeanDiff` and `InferenceOrdinalStereotypeLogitRegr`
  now centre and scale covariates internally like the other ordinal classes,
  so their estimates no longer depend on covariate units or offsets. The
  g-computation mean difference could be badly off (0.26 vs 0.19 on the
  `colon` data), and the stereotype fit could stop at a worse optimum or drop
  every covariate and return `NA` (v1.0.6-TODO-172).

* `InferenceOrdinalOrderedProbitRegr` returns `NA` instead of 0 when the
  response has a single level, and its bootstrap no longer counts single-level
  draws as zero estimates. The cauchit, cloglog and probit kernels now agree on
  these edge cases: they validate inputs before the one-level early return and
  report a non-positive treatment variance as NaN (v1.0.6-TODO-203).

### Survival responses

* Weibull AFT fits no longer fail on covariates left on their raw scale. With
  columns such as age in years or lymph-node counts next to the intercept, the
  likelihood was badly conditioned and the fitter
  (`fast_weibull_regression_cpp()` and its left-/interval-censoring sibling)
  stopped at the iteration limit far from the optimum, so
  `InferenceSurvivalWeibullRegr` dropped covariates with an
  `edi_covariate_dropped_warning` and reported the reduced model. On the colon
  cancer trial of the case-study article (`survival::colon`) it dropped six of
  eleven covariates. The fitter now standardizes badly scaled columns
  internally and maps the coefficients, covariance, information, score and
  gradient norm back to the original scale, and the class refits on
  standardized columns when a fit on unscaled covariates fails to converge, so
  those fits keep every covariate and agree with `survival::survreg()`. Fits
  on well-scaled covariates (every column near unit scale), and fits that
  already converged, are unchanged; fits on badly scaled covariates change,
  including the Weibull classes built on the same fitter (KK marginal Weibull,
  GLMM Weibull frailty) and the Weibull randomization-bootstrap kernel
  (v1.0.6-TODO-163, v1.0.6-TODO-161).

* The Bayesian-bootstrap replicates of the Cox classes now use Breslow ties,
  like their point estimates. The weighted refit behind each replicate called
  `survival::coxph()` with its default Efron ties, while every EDI Cox
  estimate uses Breslow, so on tied event times the replicates fit a different
  partial likelihood from the estimate. This affects
  `InferenceSurvivalCoxPHRegr`, `InferenceSurvivalStratCoxPHRegr`,
  `InferenceSurvivalKKStratCoxPHIVWC`, `InferenceSurvivalKKStratCoxPHOneLik`,
  `InferenceSurvivalKKLWACoxPHIVWC` and `InferenceSurvivalKKLWACoxPHOneLik`.
  Bayesian-bootstrap draws, intervals and p-values change on tied data; data
  without ties give the same results. The weighted Cox surrogate of
  `InferenceSurvivalDepCensTransformRegr` keeps Efron ties, since its estimate
  is not a Cox fit (v1.0.6-TODO-271).

* Cox-model parametric-bootstrap and simulation paths no longer understate
  the Breslow baseline hazard when a late risk set holds only subjects with
  very low relative risk: the absolute 1e-10 floor on the rescaled risk-set
  sum is removed, with a log-scale rescale used only on underflow. Results on
  ordinary data are unchanged (v1.0.6-TODO-51).

* `InferenceSurvivalLogRank` and `InferenceSurvivalGehanWilcox` on left- or
  interval-censored data now always report treatment minus control.
  `interval::ictest()` orders the arms by which one appears first in the data,
  so the estimate's sign used to depend on whether subject 1 was treated, and
  bootstrap, jackknife and randomization draws had an essentially random sign.
  That broke percentile and BCa intervals and bootstrap p-values. Two-sided
  asymptotic p-values are unchanged (v1.0.6-TODO-117, v1.0.6-TODO-121).

* `InferenceSurvivalRestrictedMeanDiff`: with no user `tau`, the default
  horizon (the smaller of the arms' maximum follow-up) is now computed once
  from the observed data and held fixed in every randomization,
  randomization-bootstrap, bootstrap and jackknife draw, instead of being
  recomputed from each draw's arms. Point estimates and Wald results are
  unchanged; randomization p-values and resampling results change. The
  per-draw horizon made the null distribution compare RMSTs over different
  horizons, so the randomization test could have power below alpha at large
  effects (0.03 vs 0.99 in a simulation with n = 40). Prespecifying `tau` is
  still recommended (v1.0.6-TODO-115).

* `InferenceSurvivalKKStratCoxPHIVWC`:
  * The matched-pair stratified Cox fit is no longer discarded when a covariate
    is constant within every pair (for example a rare binary covariate whose
    carriers are all in the reservoir, or a bootstrap or jackknife draw that
    omits them). Such columns are now dropped as `survival::coxph(strata = )`
    drops them, so the estimate and standard error combine both halves;
    before, the estimate came from the reservoir alone or was `NA`. An
    estimate that is still `NA` now warns (v1.0.6-TODO-128).
  * The reservoir's treatment-only fallback Cox fit now passes the same
    usability check as the other reservoir fits, so a separated reservoir
    (infinite coefficient) is dropped, with
    `edi_kk_strat_cox_ivwc_reservoir_dropped_warning`, instead of entering the
    estimate. A reservoir with an empty arm no longer triggers a hidden error
    and is dropped with the same warning, since it carries no treatment
    contrast (v1.0.6-TODO-133).

### Reproducibility across core counts

* `SimulationFramework`: a serial run (`num_cores = 1`) now seeds replication
  `i` with `seed + i`, as the parallel paths do, so a seeded simulation gives
  the same results at 1 and 2 cores, and a run resumed with
  `continue_from_last_result_row = TRUE` equals a fresh run instead of replaying
  the first replications' data (v1.0.6-TODO-354). Serial results for a given
  `seed` change. `SimulationFrameworkReport$new(sim, alpha = a)` now tests
  coverage against the alpha the intervals were built at (the framework's) and
  uses `a` only for power and size (v1.0.6-TODO-356). `InferenceIncidGCompRiskDiff`
  and `InferenceIncidBinomialIdentityRiskDiff` are now scored against the risk
  difference rather than the logit-scale `betaT` (coverage was 0 and the MSE
  wrong; v1.0.6-TODO-357).

* `InferencePropGCompMeanDiff`'s nonparametric bootstrap (confidence interval,
  p-value and `approximate_bootstrap_distribution_beta_hat_T()`) no longer
  depends on the number of cores. Each worker chunk drew its resamples from its
  own random-number stream, so the same seed gave a different interval at 1, 2
  and 4 cores. Every replicate's resample, and the seed for any redraw the
  separation screening asks for, is now drawn before the work is split. Seeded
  multi-core results change; single-core results change only for replicates
  that needed a redraw (v1.0.6-TODO-22).

* Seeded randomization-bootstrap p-values that draw each replicate's
  assignment lazily (`type = "smoothed"`, and the percentile path for classes
  without a fast kernel or reusable worker) no longer depend on
  `set_num_cores()`: each draw now replays its own seed. Results at
  `num_cores = 1` change by Monte Carlo noise on these paths
  (v1.0.6-TODO-53).

* glmmTMB fits (hurdle negative binomial, the zero-augmented Poisson family,
  the KK GLMM classes) now run TMB on one thread, so their estimates and every
  bootstrap replicate no longer depend on `set_num_cores()`
  (v1.0.6-TODO-62, v1.0.6-TODO-64).

* `InferenceSuite$run_all_inference()` is now reproducible after `set.seed()`:
  each task runs from its own seed, drawn once from the caller's stream, with no
  randomization draws carried over from earlier tasks, runs or direct calls on
  the same design, and `num_cores = 2` gives the same results as
  `num_cores = 1`. Seeded suite results differ from earlier versions
  (v1.0.6-TODO-219).

## New features

* The KK CLMM classes (`InferenceOrdinalKKCLMM`, `...Probit`, `...Cauchit`,
  `...Cloglog`) offer an opt-in randomization statistic for large n:
  `compute_rand_two_sided_pval(type = "score")`. It is the score for the
  treatment coefficient at the null fit: the CLMM is fit once with the
  treatment coefficient fixed at 0, and each redraw costs one inner product
  instead of a refit. With r = 501, a p-value takes 0.1-0.5 s at n = 50-200 and
  1-2 s at n = 1000, against 40-260 s and 560-1,170 s for the default statistic
  (250x-650x faster). Like any randomization test it is exact under the sharp
  null, with the same draws, tie rule and +1 counting as the default, but it is
  a different statistic, so p-values and power differ (n = 50, a 50%-power
  effect: rejection rate 0.43 against 0.37). It tests only `delta = 0`, and so
  does the default statistic for these classes now: a nonzero `delta` errors,
  because the shared delta-shift moved the ordinal levels (testing "treated
  labels moved by delta", not "log-odds coefficient = delta") and no sharp null
  exists on the latent log-odds scale. These classes still offer no
  randomization CI (DECISION-v1.1.0-TODO-267b). The
  default (`type = NULL`) is unchanged; other classes reject `type = "score"`
  (v1.1.0-TODO-267).

* New testing type `"lik_ratio_bartlett_approx_design_conservative"` on
  `InferenceCountPoisson`, `InferenceCountKKCondPoissonOneLik` and
  `InferenceCountKKHurdlePoissonOneLik`: the larger of the model-only
  Bartlett-corrected likelihood-ratio p-value and the design-based Wald
  p-value (the jackknife Wald for `InferenceCountPoisson`), and the union of
  the two intervals, the rule these classes already apply to `"score"`,
  `"lik_ratio"` and `"gradient"`. `"lik_ratio_bartlett_approx"` stays the
  model-only test. Select it with `set_testing_type()` and call
  `compute_asymp_confidence_interval()` / `compute_asymp_two_sided_pval()`
  (v1.0.6-TODO-380).

* `InferenceSuite$run_all_inference()` gains `r` (draws for the randomization
  and randomization-bootstrap tests and CIs) and `B` (replicates for the
  nonparametric, Bayesian and parametric bootstrap and the parametric-bootstrap
  likelihood-ratio tests and CIs). Both default to `NULL`, which keeps each
  method's own default, and are recorded in the result as `resample_counts`
  (v1.0.6-TODO-210).

* The randomization test (`compute_rand_two_sided_pval()` with a nonzero
  `delta`) and the randomization confidence interval now work on left- and
  interval-censored survival data: the null shift rescales the treated
  subjects' censoring bounds `y_L`/`y_R` by exp(delta) as it rescales exact
  times (bounds of 0 and `Inf` stay put). Before, both refused with an error.
  This makes the Weibull randomization interval for the time ratio available
  on interval-censored data (v1.0.6-TODO-143).

* `InferenceIncidGCompRiskRatio` and `InferenceIncidKKGCompRiskRatio` gain
  `type = "symmetric-percentile-t"` in
  `compute_bayesian_bootstrap_confidence_interval()`: a symmetric studentized
  Bayesian-bootstrap interval built on the log risk ratio. It covers better in
  small samples than `type = "studentized"`, which is built on the raw ratio
  scale and undercovers (about 0.89 at n = 60); the class docs now say so
  (v1.0.6-TODO-168).

* `InferenceCountZeroInflatedPoisson` and `InferenceCountZeroInflatedNegBin`
  now accept `smart_cold_start_default`, like their hurdle siblings
  (v1.0.6-TODO-153).

## Bug fixes

### Designs

* A fixed design (or `ObservationalDesign`) built with the default `n = NULL`
  now takes `n` from `nrow(X_all)` in `add_all_subjects_to_experiment()`
  (owner ruling, v1.0.6-TODO-298). It used to stop with "you must specify n upon
  initialization" although `X_all` gives n. A given `n` that disagrees with
  `nrow(X_all)` still errors ("X_all must have exactly n = <n> rows, but has
  <rows>."), now whatever the assertion setting, and assigning before the
  subjects are added with `n` unknown errors "pass n to $new() or add the
  subjects first" instead of "replacement has length zero" (or silently
  assigning nothing). The allocation equals the one with `n = nrow(X_all)` for
  the same seed.

* Sequential designs with a fixed `n` now refuse subject `n + 1` with an error
  (it used to be enrolled: `t = n + 1`, `w` grew, `get_n()` stayed `n`, and
  inference ran on `n + 1` subjects), and a covariate value whose type differs
  from its column's (a number arriving as text) is converted to the stored
  type, or refused with an error naming the column when it cannot be, with the
  design left unchanged. It used to warn once and retype the stored column for
  every earlier subject, which changed later assignments and made the final
  analysis `NA` (v1.0.6-TODO-351).

* `clone(deep = TRUE)` of a sequential design no longer shares assignment
  state with the original (v1.0.6-TODO-350). `DesignSeqOneByOneSPBR` and
  `DesignSeqOneByOneRandomBlockSize` kept their per-stratum block queues in an
  environment, `DesignSeqOneByOnePocockSimon` updates its running counts in
  place, and PocockSimon's preallocated covariate table was filled in place, so
  subjects added to the copy changed the original's next assignments and
  covariate rows (and the reverse): after a clone the original differed from an
  uninterrupted run in 5, 12 and 11 of 20 assignments. The queues are now a list,
  PocockSimon copies its counts before each update, and `Design` deep-copies
  `data.table` fields on a deep clone. Seeded allocations are unchanged.

* `DesignFixedRerandomization` with `prop_acceptable`: the randomization
  reference now follows the same law as the realized allocation, so
  randomization p-values and CIs for this design change. The realized
  allocation was always the best (lowest M(w)) of `round(1 / prop_acceptable)`
  draws, but the reference draws (randomization tests and CIs) kept the best r
  of `r / prop_acceptable` draws, which were tighter, and the randomization test
  over-rejected: 7.25% at nominal 5% in a null simulation (n = 40, two
  covariates, `prop_acceptable = 0.01`; KS distance 0.32 between realized and
  reference M(w)). Each reference draw is now the best of its own
  `round(1 / prop_acceptable)` draws, at the same cost; realized allocations
  are unchanged (KS distance 0.04, size 6.1%, which is the 5.9% that the
  `b / r` p-value rule gives for any valid reference with `r = 201`)
  (v1.0.6-TODO-294).

* `DesignFixedFactorial` now requires `factors` to be a fully named list of whole
  numbers >= 2. `list(subject = 2.5)` used to run as a two-level factor and an
  unnamed list got the name `Var1` (v1.0.6-TODO-305).

* `DesignFixedOptimal$get_optimization_diagnostics()$objective_value` is now
  the documented M(w) for `"mahal_dist"` and `"abs_sum_diff"`. It was the
  solver's internal value, M(w) times 4 n_T^2 n_C^2 / n^4 or 2 n_T n_C / n^2 (a
  quarter and a half at prob_T = 0.5), which is kept as
  `objective_value_internal`; allocations are unchanged (v1.0.6-TODO-297).

* Sequential designs: when `add_one_subject_to_experiment_and_assign()` fails
  (for example a covariate refused by `missingness_method = "error"`), the
  subject is no longer left enrolled with no assignment. The design is rolled
  back to its state before the call, so a corrected retry continues the trial
  as if the failed call never happened (v1.0.6-TODO-316).

* Sequential designs created with `n = NULL` now work: KK14/KK21/KK21stepwise
  no longer crash once covariates are available (with no planned `n`, matching
  starts once the covariate model matrix exists), such designs can be analyzed
  (including the bootstrap) once every enrolled subject has a response, and
  responses can be added in any order. A response for a subject who has not
  arrived is refused with a clear message (v1.0.6-TODO-76, v1.0.6-TODO-77,
  v1.0.6-TODO-78).

* Redraws on a sequential design that is still enrolling are now consistent:
  `DesignSeqOneByOnePocockSimon` no longer errors before the last subject
  arrives; Efron and iBCRD redraws return one row per enrolled subject like
  every other sequential design (they returned the planned `n`); and custom
  sequential designs see the subject being replayed during a redraw. Redraws
  on a completed trial are unchanged (v1.0.6-TODO-183).

* `DesignSeqOneByOneKK14`, `DesignSeqOneByOneKK21` and
  `DesignSeqOneByOneKK21stepwise` no longer fail with "object not found" when
  `design_formula` names a covariate that is still constant among the subjects
  enrolled so far, and KK14/KK21 no longer fail when no covariate varies yet
  among earlier subjects (v1.0.6-TODO-107).

* `DesignSeqOneByOneKK21stepwise` no longer errors ("missing values and NaN's
  not allowed" in `quantile()`) when the responses so far are constant or fit
  exactly by the covariates (for example with a single covariate, or all-zero
  counts). The covariate weights fall back to equal weights, as
  `DesignSeqOneByOneKK21` already did (v1.0.6-TODO-120, v1.0.6-TODO-63).

* `DesignSeqOneByOneKK14`, `DesignSeqOneByOneKK21` and
  `DesignSeqOneByOneKK21stepwise` now warn when `morrison = TRUE` is passed.
  The Morrison threshold calibration is not implemented, so the argument was
  silently ignored and the standard `lambda`/`t_0_pct` schedule ran; the
  documentation now says the argument is reserved. `get_block_ids()` on a
  sequential matching design no longer errors with "improperly sized" before
  the trial is full; it returns the match ids of the subjects enrolled so far
  (v1.0.6-TODO-46).

* `DesignFixedBlockedCluster` now accepts blocks with different numbers of
  subjects or clusters; it used to error and suggest an `equal_block_sizes`
  argument it does not have. The unequal-blocks error of the other blocking
  designs now names only arguments the class takes. `DesignFixedBlocking`'s
  unequal-block-size error no longer says `B_target` was not given when it
  was, and no longer advises `B_target` for categorical strata, whose
  categories fix the block sizes (v1.0.6-TODO-73).

* `DesignFixedOptimal(objective = "abs_sum_diff")` with the default
  `solver = "auto"` could run for many minutes with no message (n = 40). The
  exact MILP now gets `solver_args$milp_time_limit` seconds (default 30, GLPK);
  after that the design uses the better of the MILP incumbent and an annealing
  run and says so, with certificate `"annealing_converged"` (v1.0.6-TODO-296).

### Inference

* `InferenceCountHurdleNegBin` no longer stalls for minutes to hours in a
  randomization confidence interval. The count part's expected information
  (used when the observed information is not positive definite, as at the
  Poisson limit) built a one-row model for every term of its series; it is now
  four scalar sums per row, the same quantity. A warm start whose dispersion is
  past the Poisson boundary (theta > 1e4) is dropped in favour of the cold start,
  which reaches the same estimate at once. The Ubuntu reproducibility leg of the
  nightly run hung on this (v1.0.6-TODO-411).

* `compute_rand_two_sided_pval(type = "Zhang")` no longer ignores `type` when
  assertions are off (`toggle_asserts(FALSE)`, or `SimulationFramework`'s
  `turn_off_asserts_for_speed`): the dispatch to the Zhang exact test, and the
  refusals of `transform_responses` / a `type` the response cannot use, sat
  inside `if (should_run_asserts())`, so the randomization-draw p-value came
  back instead (0.42 instead of 0.527 in the regression case). The same
  pattern in the KK GEE classes' randomization p-value is fixed too
  (v1.0.6-TODO-405).

* An `offset()` term in `model_formula` (or in a count class's
  `model_formula_zero` / `model_formula_hurdle`) is now refused with an error at
  `$new()`, whatever the assertion setting. It used to be accepted, echoed by
  `get_model_formula()` and silently dropped, so a Poisson, negative-binomial or
  zero-inflated fit "with" an offset equalled the fit without it. Offsets are
  not supported yet (v1.0.6-TODO-347). The `model_formula_zero` docs of
  `InferenceCountZeroInflatedNegBin` and the `model_formula_hurdle` docs of
  `InferenceCountHurdlePoisson` / `InferenceCountHurdleNegBin` now say that the
  treatment is always included, so `~ 1` fits that part on the treatment only.

* `InferenceSurvivalCoxPHRegr` on interval-censored data: with `set_seed()`, the
  Wald CI and p-value (whose SE comes from `icenReg::ic_sp()`'s bootstrap) no
  longer depend on the global RNG state, and the session stream is left as it
  was (v1.0.6-TODO-313).

* `InferenceSuite$run_all_inference()`: the per-estimand summary printed
  `p = NA` for every estimand with a single inference class; it now prints that
  class's own p-value (v1.0.6-TODO-312).

* `InferenceSurvivalKMDiff$compute_asymp_two_sided_pval()` no longer returns
  `NA` when a few bootstrap replicates of its fallback are non-finite while the
  asymptotic CI (which drops them) is finite; both fallbacks now drop them
  (v1.0.6-TODO-309).

* `fast_weibull_regression(use_rcpp = FALSE)` now fits a covariate matrix with
  an empty or duplicated column name (e.g. `cbind(w, d$age)`), or columns named
  `y` / `dead`, instead of stopping with "failed to converge", and reports other
  survreg errors as such (v1.0.6-TODO-307).

* The Bartlett testing types (`set_testing_type("lik_ratio_bartlett_approx")`,
  and `"lik_ratio_bartlett_exact"` where supported) now take effect in
  `compute_asymp_confidence_interval()` and `compute_asymp_two_sided_pval()` on
  `InferenceContinKKOLSOneLik`, `InferenceCountPoisson`,
  `InferenceCountKKCondPoissonOneLik` and `InferenceCountKKHurdlePoissonOneLik`,
  which silently returned `NULL`, and on `InferenceCountKKGLMM`, which stopped
  with "Unsupported testing_type". All five list these types as supported. An
  unknown testing type is now an error in these classes. Also,
  `InferenceIncidExtendedRobins`'s asymptotic CI and p-value no longer return
  `NA` when called before `compute_estimate()` (v1.0.6-TODO-327).

* The stereotype logit kernel's cold-start fit could stop at a non-optimal
  boundary point (a loading at plus or minus infinity) and report it as
  converged; it now fits the adjacent-category model first and frees the
  loadings from there. Fits whose variance component reaches its boundary (for
  example a Gaussian LMM random-effect SD of 0) are no longer reported as not
  converged by the L-BFGS finishing step (v1.0.6-TODO-374).

* `compute_rand_two_sided_pval()` accepts `alternative` on every class. The
  classes that override the method (`InferenceIncidKKGEE`,
  `InferencePropKKGEE`, `InferenceCountPoissonKKGEE`, `InferenceOrdinalKKGEE`,
  `InferenceIncidKKCondLogitOneLik`, `InferenceSurvivalWeibullRegr` and
  `InferenceSurvivalDepCensTransformRegr`) failed with "unused argument".
  Two-sided p-values are unchanged (v1.0.6-TODO-328).

* `InferenceSuite` now skips classes whose Suggests package is not installed and
  lists them under `unavailable_due_to_missing_packages` (and in the screen
  footer); the registry's `required_packages` was empty for every class, so such
  classes were run and failed. Affected: the quantile regressions (quantreg),
  `InferenceOrdinalKKGEE` (multgee, geepack), `InferenceSurvivalKKRankRegrIVWC`
  (aftgee) and `InferenceBaiAdjustedTKK14` / `KK21` (nbpMatching).
  `InferenceOrdinalKKGEE`'s missing-geepack error no longer mentions a
  `use_rcpp` argument the class does not have (v1.0.6-TODO-335, v1.0.6-TODO-336).

* `InferenceSuite$run_all_inference()` with `max_secs_per_class` and more than
  one core printed the report and then failed with "arguments imply differing
  number of rows", losing every result, whenever a class timed out: the
  timeout row had no `tau`. Such rows now get `NA` there and the results table
  is always built (v1.0.6-TODO-292).

* `fast_beta_regression_with_var()` now passes `warm_start_fisher_info` to the
  C++ fitter; it was accepted and documented but ignored. No internal caller
  passes it, so default results are unchanged (v1.0.6-TODO-331).

* `approximate_bootstrap_distribution_beta_hat_T(bootstrap_type = ...)` cached
  its draws by `B` alone, so on blocking designs a call with one
  `bootstrap_type` returned the draws of an earlier call with another, and a
  diagnostic call changed a later `compute_bootstrap_confidence_interval()` or
  p-value. The cache (and the randomization-bootstrap one) is now keyed by the
  bootstrap type too (v1.0.6-TODO-299).

* `InferenceAllSimpleMeanDiffPooledVar`: after a randomization p-value or CI,
  the asymptotic p-value and CI came back `NA` with no warning, because the
  randomization path cached the estimate without the per-arm responses the
  pooled t statistic reads. They are now rebuilt from the data, so the result
  no longer depends on which procedure ran first (v1.0.6-TODO-293).

* `set_estimand()` and `get_supported_estimands()` on inference classes that
  cannot switch estimands (e.g. `InferenceCountNegBin`,
  `InferenceCountZeroInflatedNegBin`, `InferenceCountHurdleNegBin`) now stop
  with a clear error of class `edi_estimand_not_supported` instead of "attempt
  to apply non-function"; `get_estimand()` returns `"conditional"` on every
  class (v1.0.6-TODO-208).

* `InferenceRandCustom`: on incidence responses a C++ statistic now gives the
  randomization p-value at `delta = 0` (it was refused), and an R-function
  statistic now refuses a nonzero `delta` like every other form
  (v1.0.6-TODO-110, v1.0.6-TODO-81). The class errors when the custom statistic
  returns other than exactly one value, instead of silently keeping the first
  (v1.0.6-TODO-83), and warns, naming the statistic argument, when the
  statistic (R or C++) is not finite on the observed data, instead of silently
  returning `NA` (v1.0.6-TODO-111). Its refusal of randomization intervals on
  count and proportion responses no longer points to a randomization-bootstrap
  interval the class does not have (v1.0.6-TODO-84).

* `InferenceSurvivalRestrictedMeanDiff`: a user `tau` is no longer wrongly
  refused on left- or interval-censored data when an arm's largest time is an
  exact event. Warnings that suggest other procedures (the bootstrap "extreme
  interval" `NA` and `edi_cluster_independence_warning`) now name only
  procedures the class supports (v1.0.6-TODO-125).

* `InferenceSurvivalKMDiff` on interval-censored data: the asymptotic interval
  and p-value (which fall back to the bootstrap there) are now finite
  (v1.0.6-TODO-91, v1.0.6-TODO-90).

* `compute_rand_bootstrap_two_sided_pval(na.rm = FALSE)` now returns `NA` on
  any invalid null draw on every path. The studentized and sequential Monte
  Carlo paths used to drop such draws silently, and the percentile and
  smoothed paths returned an `NA` without a warning; each case now raises one
  `edi_bootstrap_nonfinite_na_warning` (v1.0.6-TODO-214).

* Sequential Monte Carlo randomization and randomization-bootstrap p-values
  (used by the randomization CI searches when r >= 200) no longer return `NA`
  when an early batch has fewer than 10 finite null draws, including whenever
  `mc_batch_size` < 10; they now draw the next batch. Results are unchanged
  when every draw is finite (v1.0.6-TODO-166, v1.0.6-TODO-55).

* The parametric-bootstrap likelihood-ratio confidence interval's `NA`
  reasons (`lik_ratio_bootstrap_ci_pval_at_estimate_unavailable`,
  `..._rejects_at_estimate`, `..._bound_not_found`) are now recorded under
  `procedure_failure_reason[["lik_ratio_bootstrap_ci"]]`, keeping the Wald
  estimate and standard error, as other resampling procedures do
  (v1.0.6-TODO-210).
* Tests: the slow-path-versus-reusable-worker checks on interval-censored
  survival data now skip a class whose general-censoring fit needs a Suggests
  package that is not installed (`interval` for the Kaplan-Meier, RMST,
  log-rank and Gehan-Wilcoxon classes, `icenReg` for Cox), so they no longer
  fail on the R-devel valgrind and ASAN/UBSAN checks, which install only
  hard dependencies. The Weibull slow-path and worker draws still agree
  (v1.0.6-TODO-180).

* PRW subsampling confidence intervals and p-values now respect the CI
  timeout deadline and re-raise timeouts or interrupts that occur while
  computing the original estimate, instead of returning `NA`
  (v1.0.6-TODO-194).

* The g-computation risk-ratio classes now accept a list-valued `b` / `m`
  (minimum-volatility size selection) for subsampling and m-out-of-n intervals
  and p-values; timeouts raised while computing their original estimate, or
  while the resample-size selectors evaluate a candidate, now abort the call
  instead of producing `NA` or a non-estimable candidate (v1.0.6-TODO-196).

* The zero-augmented and hurdle count kernels check their inputs; `y =
  numeric(0)` and mismatched input lengths no longer crash R or return a
  converged-looking fit of garbage (v1.0.6-TODO-195).

* `InferenceIncidRiskDiff` records a class-specific non-estimability reason
  when one is set (v1.0.6-TODO-156).

### Warnings instead of silent `NA` results

* `InferenceIncidExactFisher$compute_estimate()` now warns (class
  `edi_procedure_na_warning`) when it returns `NA` because an arm has no events
  and the conditional MLE is infinite, and names the cause; the exact CI and
  p-value are unchanged (v1.0.6-TODO-306).

* `NA` results that EDI recorded on the object without a warning now warn with
  a classed warning carrying `procedure` and `reason` fields
  (`edi_procedure_na_warning`, or `edi_unsupported_procedure` when the
  procedure is unsupported): asymptotic inference for count-likelihood classes
  on blocked-cluster designs, bootstrap intervals rejected as numerically
  extreme, jackknife results that are not estimable, and jackknife or BCa
  results on blocking designs whose deletion unit is unsupported (the warning
  names `unit = "block"`) (v1.0.6-TODO-113, v1.0.6-TODO-108, v1.0.6-TODO-74).

* Randomization, bootstrap and Bayesian-bootstrap p-values that return `NA`
  (too few finite draws or replicates, implausibly extreme replicates, or a BCa
  p-value that cannot be computed) now warn once with the reason
  (`edi_procedure_na_warning`). Randomization interval searches no longer
  repeat the p-value warning for every `delta` they try; the interval warns
  once if it ends `NA`. Values are unchanged (v1.0.6-TODO-136,
  v1.0.6-TODO-145).

* The randomization-bootstrap confidence interval now warns once
  (`edi_procedure_na_warning`, with the reason) when it returns `NA`: estimate
  or studentized SE unavailable, too few finite null draws, or a search-bounds,
  bisection or closed-form failure. An unavailable Bayesian-bootstrap BCa
  p-value now warns too (v1.0.6-TODO-165).

* The parametric-bootstrap LR p-value and CI, the parametric-bootstrap
  estimate, CI and p-value, and the m-out-of-n and subsampling p-values now
  warn (`edi_procedure_na_warning`) when they return `NA` (for example an
  LR-bootstrap CI with `B` too small to reach alpha). The resampling flag now
  covers only their replicate loops, so on a not-yet-fitted object
  parametric-bootstrap results can differ at about 1e-10 and now match the
  results on an already-fitted object (v1.0.6-TODO-207).

* The Bayesian-bootstrap `type = "wald"` p-value now warns
  (`edi_procedure_na_warning`, reason
  `bayesian_bootstrap_standard_error_unavailable`) when the draws have no
  spread. Resampling methods now restore an outer resampling operation on exit
  instead of clearing it, so nested calls no longer turn on warnings that
  should be silent (v1.0.6-TODO-185).

* The studentized (bootstrap-t) bootstrap and Bayesian-bootstrap p-values now
  warn (`edi_procedure_na_warning`) when standard errors are missing or
  unstable, as the studentized interval already did; values are unchanged
  (v1.0.6-TODO-140).

* The BCa bootstrap interval and p-value (plain and Bayesian) now warn once
  per object with `edi_bootstrap_bca_unstable_warning` (suggesting
  `type = "percentile"`) when they are `NA` because the BCa bias correction or
  acceleration is unstable (v1.0.6-TODO-116).

* A plain-bootstrap BCa interval that is `NA` because the adjusted tail falls
  on the boundary now warns when some bootstrap draws were non-finite (for
  example a cluster resample with no treated or no control cluster). It was
  silently `NA NA` before, including on `DesignFixedCluster` with 5 or more
  clusters. Finite intervals are unchanged (v1.0.6-TODO-162) (this also closes
  the nightly silent-NA gate failure, v1.0.6-TODO-182).

* When fewer than 10 randomization draws were requested, the randomization
  p-value's `NA` warning (`randomization_too_few_finite_estimates`) now says to
  increase `r` instead of blaming the estimator (v1.0.6-TODO-202).

* When a model's fit with all covariates fails (for example a coefficient
  diverges under separation) and the hardened refit drops covariates, EDI now
  warns once per object (`edi_covariate_dropped_warning`, fields `dropped`,
  `reason`, `diverged`), naming the dropped columns; `InferenceIncidProbitRegr`
  and the other GLM, g-computation, ordinal and survival classes used to report
  the reduced model silently. Columns dropped only for collinearity are still
  silent, and no estimates change (v1.0.6-TODO-138).

* `InferenceIncidLogRegr`, `InferenceIncidProbitRegr` and the logistic
  g-computation classes (`InferenceIncidGCompRiskDiff`/`RiskRatio`,
  `InferenceIncidKKGCompRiskDiff`/`RiskRatio`) now warn
  (`edi_logistic_separation_warning`, once per object, never inside resampling)
  when fitted probabilities are numerically 0 or 1, i.e. under (quasi-)complete
  separation. Estimates are unchanged (v1.0.6-TODO-109, v1.0.6-TODO-119).

* `InferenceSurvivalKMDiff` now warns, naming the arm, when a Kaplan-Meier
  median is not reached (all results are `NA`; use
  `InferenceSurvivalRestrictedMeanDiff`); on left- or interval-censored data
  it warns (`edi_km_median_not_reached_warning`) when an arm's Turnbull median
  is not reached, naming the arm and its lowest survival. A jackknife-Wald `NA` is explained by the
  median-specific `edi_km_jackknife_na_warning` (the jackknife is unreliable for
  medians; use the bootstrap) (v1.0.6-TODO-112, v1.0.6-TODO-144).

## Documentation

* Corrected docs from the 2026-11-21 docs-scenario audit: `?InferenceSuite` no longer points to unexported
  internals and says `methods = NULL` means every sentinel it lists; `?Design` and the reproducibility vignette
  date the per-subject sequential seeding to the first release after 1.0.4 (a development build still reports
  1.0.4); the notation glossary says `SimulationFramework` hooks receive `w` in {0, 1}; `?SimulationFramework`
  says `$run()` returns the framework, not a report, and that errors are read with
  `SimulationFrameworkReport$new(sim)$get_errors()`; `?DesignFixedBlocking` and the existing-experiment article
  say when the unequal-block error fires (at a drawn assignment, or for a supplied `w` at the first redraw,
  bootstrap or randomization call), and the article says the four-site BCa interval is finite;
  `?InferenceIncidWald` and `?InferenceIncidRiskDiff` no longer list other methods' arguments under `$new()`;
  the proportional-odds, cloglog, ordered-probit and cauchit classes document their constructor, which takes no
  `harden` or `seed`; the proportion cookbook says fractional logit fits exact 0s and 1s;
  `?InferencePropBetaRegr` states the Smithson-Verkuilen squeeze it applies to every response when any is 0 or 1;
  and `?InferenceOrdinalJonckheereTerpstraTest` describes its exact algorithm (enumeration of per-category
  treated counts, capped at one million count vectors, not allocations) and its two-sided convention.

* `?DesignFixedGreedy` and `?DesignFixedGreedyDOptimal`: the two classes give
  the same draws at their defaults only when the covariates have no ties; with
  ties their searches can break equal-improvement swaps differently
  (v1.0.6-TODO-295).

* The `InferenceIncidBinomialIdentityRiskDiff` example no longer triggers the
  boundary warning (v1.0.6-TODO-332). Further documentation fixes from the
  reference-page (Rd) audit.

* Corrected docs from the docs-scenario audit: `?DesignFixedBlockedCluster`
  says blocks may have unequal sizes and which jackknife units return `NA`
  there, and why; `InferenceIncidLogRegr` (`estimand = "marginal_ratio"`, log
  scale) and `InferenceIncidGCompRiskRatio` (ratio scale) state the scale of the
  same marginal risk ratio; `InferenceSurvivalRestrictedMeanDiff` no longer
  names a nonexistent `DesignFixedBCRD`; the missing-covariates article says the
  outcome-free imputation ships after the 1.0.4 release; `InferenceRandCustom`
  documents that C++ source must be a single function without
  `// [[Rcpp::export]]`, that a nonzero `delta` and the randomization CI are
  coherent only for continuous responses (on survival the CI is returned but
  not valid), and the article quotes the real two-argument error, the 2/B
  p-value floor and the one-number check; the randomization methods document
  the allowed `transform_responses` values and the `permutations` list format;
  the Python article now says the kernels check that `w` is 0/1; and the Cox
  kernels' stubs and README say ties use Breslow's approximation.

* Corrected documentation claims: `SimulationFramework` draws covariates with
  `cov_draw_method` (default `stats::rnorm`), not Uniform(0, 1);
  `InferenceSurvivalRestrictedMeanDiff` integrates the Kaplan-Meier curve
  exactly (a sum of rectangles), not by the trapezoid rule; and
  `fast_cpoisson_combined_with_var_cpp()` documents its `tol`, `hessian` and
  estimate-only return accurately.

* Corrected more class documentation that contradicted the code: the
  incidence classes' `compute_rand_two_sided_pval()` takes its default p-value
  from randomization draws and uses the Zhang exact test only with
  `type = "Zhang"`; `InferenceIncidKKNewcombeRiskDiff` uses Wald variances in
  both components; `InferencePropQuantileRegr`'s weighted refit no longer
  claims to overwrite the cached estimate;
  `InferencePropZeroOneInflatedBetaRegr`'s weighted refit is described as the
  separate weighted fits it runs; `InferenceOrdinalPairedSignTest` supports
  bootstrap and jackknife; and `InferenceOrdinalStereotypeLogitRegr` lists
  only its Bartlett p-value as excluded from the comprehensive suite.

* `InferenceCountZeroInflatedPoisson` documents that at small n with
  continuous covariates in the zero-inflation formula the ZIP MLE often does
  not exist (a separated zero-part ridge): some fits can stop at a lower
  interior local maximum without a warning, and the count-part estimate is
  only weakly defined on a ridge. A treatment-only zero formula
  (`model_formula_zero = ~ 1`) is recommended there (v1.0.6-TODO-232).

* The jackknife documentation explains why the stratified jackknife rescales
  EDI's subset refits to Wolter's reweighted replicates, and that its bias
  correction then equals the ordinary jackknife bias, which can over-correct
  nonlinear estimators when strata differ strongly (v1.0.6-TODO-231).

* Filled documentation gaps the docs-scenario audits noted outside their
  findings (v1.0.6-TODO-404). `?SimulationFramework`: `X_mat` makes
  `cov_draw_method` ignored (it need not be `NULL`), `keep_all_intermediate_data`
  is refused with `num_cores > 1` or `Nrep_Y_w > 1`, and incidence and
  proportion responses put `y_linear_model` and `betaT` on the logit scale;
  `SimulationFrameworkReport$get_results()` explains the `simulation_mode`
  column. `compute_rand_two_sided_pval()` lists its only `type`, `"Zhang"`, and
  its `args_for_type`; the exact Fisher, binomial and Zhang classes document
  their `compute_exact_*()` methods, including that the Fisher and binomial
  exact intervals ignore `pval_epsilon`. `?DesignFixedRerandomization` explains
  how to choose `obj_val_cutoff` for a target acceptance rate;
  `?DesignFixedBlockedCluster` documents `set_m()`; `set_optimization_alg()`
  lists its accepted values; the matching designs document
  `get_matching_cluster_ids()`; and the count cookbook and extending-EDI
  vignettes link to the roadmap and contributor contract on GitHub instead of
  files the package does not ship.

## Internal

* PRW subsampling and the m-out-of-n bootstrap share one setup routine
  (v1.0.6-TODO-194).

* `InferenceCountZeroInflatedNegBin` loses a marginal-estimand branch that
  could never run.

* `fast_gaussian_lmm.cpp` no longer triggers a false `-Warray-bounds` warning
  under GCC 16 at `-O3`, which `R CMD check` reported as a significant install
  warning on CRAN's gcc16 check. Results are unchanged (v1.0.6-TODO-426).

# EDI 1.0.4

Correctness release. Wrong results found by the algorithm audit and the
comprehensive-test sweeps are fixed, and seeded draws are now identical on
Linux, macOS and Windows at every thread count (checked in CI). No new
methods.

## Breaking changes

* The randomization bootstrap (`compute_rand_bootstrap_two_sided_pval()`,
  `compute_rand_bootstrap_confidence_interval()`,
  `approximate_rand_bootstrap_distribution_beta_hat_T()` and the
  `get_supported_rand_bootstrap_*_types()` helpers) is no longer available on
  `DesignSeqOneByOne` designs other than `DesignSeqOneByOneBernoulli`, matching
  the nonparametric bootstrap. It resamples subjects the same way, and its
  validity on adaptive sequential designs, including the KK designs, is
  unproven. Those methods now stop with "not supported", and `supports()`
  reports `randomization_bootstrap` and `randomization_bootstrap_ci` as
  `FALSE` there. Before, `supports()` reported them available, contradicting
  the capability contract. KK estimators keep the randomization bootstrap on
  `DesignFixedBinaryMatch`.

* `InferenceIncidKKCondLogitGLMMOneLik` and `InferenceIncidKKCondLogitGLMMIVWC`
  fit a new model: conditional logit on the discordant pairs, plus (OneLik
  only) a logistic regression on the reservoir with shared coefficients. The
  old GLMM split most pairs into one-row groups. All results change; class
  names are unchanged and `max_abs_log_sigma` is ignored. OneLik's pooled
  estimand caveat is documented in the class. `InferencePropKKGLMM` keeps its
  GLMM, now grouped correctly.
* GitHub source installs build the portable CRAN configuration by default;
  `EDI_PORTABLE=0` restores the machine-tuned build.
* Randomization p-values (and their Monte Carlo bands) count a redrawn
  statistic within 1e-8 (relative) of the observed one as a tie in both
  tails. A redraw that reproduces the observed allocation gives the observed
  statistic only up to rounding, so before it could be counted or not
  depending on the build and core count (seeded 1-core and 2-core sessions
  could differ by 2/r). P-values with such ties can rise by up to 2/r.
* Seed-pinned draws change once: a portable shuffle replaces
  `std::shuffle`, and greedy, D-optimal, pair-switching and rerandomization
  designs no longer depend on the thread count.
* `DesignSeqOneByOnePocockSimon` no longer rebuilds the model matrix on
  every arrival. When covariates have missing values, that rebuild ran the
  random-forest imputation, which drew from R's random number stream, so
  seeded assignment sequences with missing covariates change once. Sequences
  without missing covariates are unchanged.
* `DesignFixedBlocking`, `DesignFixedOptimalBlocks`, `DesignFixedCluster` and
  `DesignFixedBlockedCluster` draw null assignments in one vectorized pass
  (about 15x faster, no `randomizr` needed, independent of
  `set_num_cores()`), so seeded draws change once. Singleton blocks are
  Bernoulli(`prob_T`).
* Studentized bootstrap statistics are cached per object by `B` and
  `smooth` and use `set_seed()`, so a studentized CI and p-value share
  resamples. Seeded results change once.
* Randomization p-values and intervals use `set_seed()`, else the design
  seed, and the permutation cache is keyed on that seed. Seeded results
  change once; unseeded behaviour is unchanged. New
  `clear_randomization_cache()`.
* The KK matched-pair bootstrap, `InferencePropGCompMeanDiff`'s bootstrap,
  the `"calibrated"`, `"double-bootstrap"` and `"prepivoted"` bootstrap CIs and
  the KK quantile-regression IVWC randomization CI now use the object's seed
  instead of the caller's RNG stream. Seeded results change once.
* `compute_rand_confidence_interval()` errors instead of returning wrong-scale
  bounds for raw-scale mean-difference and rank classes on proportion, count
  and ordinal responses (e.g. `InferenceAllSimpleAverageDiff`,
  `InferenceOrdinalRidit`).
* `capabilities()` / `supports()` no longer advertise `randomization_ci`
  where it is refused, so `InferenceSuite` and `SimulationFramework` skip it.
* On cluster designs `InferenceContinOLS` and `InferenceContinLin` use a CR2
  cluster-robust SE with Satterthwaite degrees of freedom (as
  `clubSandwich`), and `cluster_col` no longer enters `~ .`. Other
  regression classes warn once (`edi_cluster_independence_warning`); use
  randomization, bootstrap or cluster jackknife inference there.
* Randomization intervals invert at `alpha`, not `alpha / 2` (they were too
  wide); the default `pval_epsilon` drops from 0.005 to 1e-6.
* Binary matching minimizes plain distance by default, as `nbpMatching`
  does (about 22% of pairs change); `match_objective = "squared_distance"`
  restores the old pairs.
* KK21 survival weights come from a correct Weibull AFT fit.
* `InferenceSurvivalRestrictedMeanDiff` truncates both arms at one horizon;
  the interval-censored path now uses exact events, and an all-censored
  arm's RMST is the horizon, not `NA`.
* The bootstrap CI width guard is `5 * max(1, sd(y))`, so wide intervals on
  large-scale outcomes are no longer returned as `NA`.
* `get_summary()` works for every class and returns its table invisibly.
* `Design$any_censoring()` is `FALSE` before responses are recorded, so
  `applicable_inference_class_names()` no longer drops classes early.
* `DesignFixedOptimal` bootstrap replays reuse the observed solver.
* Jackknife inference is centred on the jackknife estimate.
* `compute_rand_two_sided_pval()` always uses randomization draws; for
  incidence it no longer silently returns the more conservative Zhang test
  (still available as `type = "Zhang"`).
* Methods that cannot give a valid answer now error: KK modified Poisson is
  Wald-only, smoothed randomization bootstrap is refused for categorical and
  bounded refits, exact tests refuse bootstrap weights, and
  `InferenceOrdinalKKCondAdjCatLogitRegr` drops the Bayesian bootstrap.
* `InferenceSurvivalDepCensTransformRegr`'s bootstrap intervals default to
  `B = 501` like every other bootstrap; pass `B = 1000` for the old ones.
* `DesignFixedBlocking`: `strata_cols` without `B_target` uses all named
  strata (the default cap dropped them silently).
* Blocking designs treat an integer-valued strata column with at most 10
  distinct values as categorical instead of binning it.
* `prob_T` is removed from the constructors of designs that always assign
  1:1 (Efron, Atkinson, Pocock-Simon, the KK sequential designs,
  `DesignFixedBinaryMatch`, `DesignFixedMatchingGreedyPairSwitching`);
  passing it is now an error.
* `InferenceCountZeroInflatedPoisson` and `InferenceCountZeroInflatedNegBin`
  error when the response has no zeros (not identified, as in
  `pscl::zeroinfl()`); resampling replicates with no zeros fall back to the
  non-inflated fit.
* Unequal-arm support is a design registry capability,
  `supports_unequal_allocation`, checked at construction.

## New features

* `DesignSeqOneByOneKK21stepwise`: `condition_on_ws_for_rand_tests = FALSE`
  replays the full allocation in randomization tests.
* KK quantile-regression randomization intervals are re-enabled.
* Studentized Bayesian-bootstrap intervals for the Weibull and
  modified-Poisson classes.
* `na.rm` for the KMDiff Bayesian-bootstrap p-value.
* `InferenceSurvivalRestrictedMeanDiff$new(..., tau = NULL)`: a user-set
  RMST horizon.
* `alternative = c("two.sided", "greater", "less")` on
  `compute_rand_two_sided_pval()`, for non-negative custom statistics.
* `clear_randomization_cache()` on `Inference`.
* `run_all_inference()` results gain four columns after `weight`: `regime`
  (asymptotic or finite-sample), `n_eff` (the effective-sample-size rule for
  the class, design and procedure with its value on your data, e.g.
  `n_pairs = 25`), `size_order` (expected order of the size / coverage error,
  e.g. `O(n_eff^-1)`, `exact`, `O(1)` or `unknown`) and `rate_basis` (theory,
  literature, assumed default or unknown). Existing columns are unchanged.
* `get_inference_procedure_validity(design, inference_class, procedure = NULL)`
  and the inference method `get_procedure_validity(procedure = NULL)` look up,
  without fitting, what the validity registry says about each procedure a class
  supports: regime, expected order of the size error, effective-n rule (with
  its value on the object's data for the method), regularity, basis and
  reference. Measured calibration values are not shipped yet (`measured` is
  `NULL`).

## Bug fixes

* `tune_EDI_for_this_machine()` no longer refuses to run on an idle machine
  with "calibration timings are noisy". Its idle check timed a single ~1 ms
  operation with a 1 ms clock, so the measured spread was mostly the clock's
  rounding. Each calibration sample now times a batch of 50 runs.
* `tune_EDI_for_this_machine()` no longer loses a finished run when it cannot
  write its config file (for example a read-only home directory). It now warns,
  applies the tuning to the current session, and returns the result.
* `tune_EDI_for_this_machine()`'s summary now gives the right number of timing
  wins discarded by the correctness gate. It counted warm-start operations
  instead (5 printed for 19 discards).
* `tune_EDI_for_this_machine()`'s start-up time estimate now matches measured
  runs: about 1 hour for `effort = "quick"` and 3-4 hours for `"standard"` on a
  6-core laptop (it said 2-5 and 15-30 minutes). `"thorough"` is not timed and
  takes many hours.

* `tune_EDI_for_this_machine()` no longer aborts partway through (it stopped
  at cell 57 of 1065 under `effort = "standard"`). Its synthetic count data had
  no zeros, which the zero-inflated classes now reject. Zero-inflated and
  hurdle classes are now benchmarked on counts that include structural zeros.
  A benchmark cell that still errors is skipped with a warning and keeps the
  shipped default; skipped cells are listed in `attr(x, "failed_cells")`.
* `InferenceIncidLogBinomial`'s gradient CI now warns (class
  `edi_lik_ci_lik_ratio_fallback`) and records why when it returns the
  likelihood-ratio interval because gradient inversion failed; this was silent.
* `InferenceSurvivalDepCensTransformRegr` fits from several deterministic
  starts and keeps the best, since the single start could miss the MLE
  (about 1 fit in 7). Fits take about 2x as long.
* `InferenceSurvivalKMDiff`'s Wald CI and p-value keep each arm's asymmetric
  median interval (MOVER); coverage with small arms improves. Results change
  for every dataset.
* Likelihood-ratio CIs no longer return a bracket midpoint when the root
  search hits its iteration limit.
* BCa bootstrap intervals count ties with the estimate as half, so discrete
  bootstrap distributions no longer make them mostly `NA`.
* `InferenceSurvivalKMDiff` and the quantile-regression classes default to
  the percentile bootstrap; `type = "bca"` is still available.
* `InferenceSurvivalRestrictedMeanDiff`'s randomization-bootstrap CI is
  refused: its bounds were on the wrong scale.
* Randomization-bootstrap replays redraw each resample's assignment from the
  resample's own design structure (pairs, optimal blocks, D-optimal and
  rerandomization criteria). Results on these designs change, and replays
  with `DesignFixedOptimalBlocks(method = "ompr")` are very slow.
* `DesignFixedOptimalBlocks(method = "greedy")` no longer fails on some
  resamples with duplicated rows.
* `InferenceSurvivalRestrictedMeanDiff`'s Bayesian-bootstrap studentized
  intervals are no longer always `NA`.
* Robust regression classes return `NA`, not 0, for fits with non-finite
  data.
* `robust_survreg()` restart jitter uses its own seeded stream (new
  `jitter_seed` argument) and leaves the caller's RNG alone.
* `InferenceSurvivalKKRankRegrIVWC` results are now reproducible across calls.
* `InferenceAllKKMeanDiffIVWC`'s bootstrap no longer errors on
  `DesignFixedBinaryMatch`.
* Ridit `reference = "treatment"` always returned 0; interior levels misscored.
* `InferenceOrdinalRidit` uses the DeLong SE; the old one was
  anti-conservative.
* `compute_rand_confidence_interval()` refuses proportions with exact 0 or 1
  for logit-shift classes, and survival responses for raw-scale classes.
* The jackknife block-size guard no longer swallows interrupts and timeouts.
* `InferenceRandCustom` randomization CIs are searched on the effect scale.
* `InferenceOrdinalPartialProportionalOddsRegr` (VGAM) had the wrong
  treatment sign, and `nonparallel` gave degenerate fits.
* Ordinal fast solvers centre and scale covariates, fixing wrong estimates
  for covariates far from zero.
* `InferenceContinLin` no longer reuses another formula's centred covariates.
* `InferenceSurvivalKKStratCoxPHOneLik`'s Bayesian-bootstrap refit uses the
  same reservoir stratum; `InferenceSurvivalStratCoxPHRegr` warns on matched
  designs.
* KK and frailty survival classes work with zero covariate columns.
* Score / LR / gradient tests of the KK OneLik and GLMM classes work when
  `beta_T` is the only parameter, and several classes that silently returned
  Wald results now run the requested test. `InferenceCountKKGLMM`'s score
  test sign is fixed.
* New classed warnings when a likelihood test is unavailable or replaced by
  Wald (`edi_lik_test_unavailable_warning`, `edi_lik_ci_wald_fallback`,
  `edi_lik_test_wald_fallback`, `edi_unsupported_procedure`).
* A failed resampling or likelihood-test procedure returns `NA` for that
  procedure only, without marking the object non-estimable.
* `InferenceIncidLogBinomial` and `InferenceIncidBinomialIdentityRiskDiff`
  warn once (`edi_binomial_mle_boundary_warning`) when the MLE is on the
  boundary.
* `InferenceIncidLogBinomial`'s Wald p-value and CI are now `NA` when the MLE
  is on the boundary (a fitted probability of 1), with a warning (class
  `edi_wald_mle_boundary_unavailable`) pointing to the likelihood-ratio test.
  The Wald standard error is too small there: null size was 0.14 at n = 50
  with five covariates, and is 0.04-0.05 over the fits that remain. With
  several covariates most fits are on the boundary, so Wald is often `NA`.
  The likelihood-ratio interval at such fits no longer falls back to the Wald
  interval when the null refit had no feasible start (526 to 75 of 1000 fits
  at n = 50).
* `InferenceIncidLogBinomial` and `InferenceIncidBinomialIdentityRiskDiff`
  fits no longer stop short of the MLE at a boundary, which also made the
  jackknife depend on call order.
* `InferenceIncidProbitRegr` no longer reports convergence at a saturated
  fit.
* `InferenceIncidBinomialIdentityRiskDiff` no longer cycles until the
  iteration cap on some interior fits.
* `InferenceIncidBinomialIdentityRiskDiff` and `InferenceIncidLogBinomial`:
  one failed null refit no longer makes every later likelihood test on the
  object `NA`. The retry is shared by all likelihood-test classes.
* `InferenceIncidLogBinomial` and `InferenceIncidBinomialIdentityRiskDiff`:
  score and gradient tests at a null MLE with a fitted probability of 0 or 1
  were `NA` or wrong; they now use the profile (Kuhn-Tucker) score, so their
  intervals end at true roots.
* `InferenceIncidBinomialIdentityRiskDiff`'s null refit no longer fails when
  every start has a fitted probability outside [0, 1]; such CI endpoints
  stopped short of the root.
* `InferenceOrdinalStereotypeLogitRegr`: likelihood-test p-values no longer
  depend on which nulls were tested earlier on the object (now 3-6x slower).
* `InferenceOrdinalStereotypeLogitRegr`: the randomization and bootstrap
  estimator now matches `compute_estimate()`.
* `InferenceCountNegBin` fits now match `MASS::glm.nb`.
* Modified Poisson Wald SE is the robust sandwich.
* Randomization intervals reused a shifted null that is exact only for
  mean-difference and OLS estimators, and refined the wrong endpoint.
* `InferenceAllKKWilcoxIVWC` SEs, bootstrap interval and bootstrap scale;
  other legacy `*IVWC` classes had placeholder variances or dropped pairs.
* Mixed models: logistic GLMM Hessian, multi-start fits, KK GEE correlation,
  bootstrap-weighted refits that fit the wrong model.
* Ordinal: cloglog parametric-bootstrap sign (left open in 1.0.2),
  stereotype and continuation-ratio multi-start; ZOIB softmax means.
* Designs: `RandomBlockSize` redraw stratum and single block size,
  `PocockSimon` `NA` level, `OptimalBlocks` block-size spread.
* Incidence: Newcombe root search, equal-tailed exact-binomial p-value,
  Zhang interval bracket.
* Survival: stratified-Cox bootstrap scaling, DepCens intervals, Clayton
  overflow, KK Weibull no-event `NA`, Breslow ties in Cox fallbacks.
* Stale caches keyed on `w` only (GLM, Cox, log-rank, Gehan);
  `get_X_imp()` aliased the raw covariates.
* `InferenceAllSimpleAverageDiff` bootstrap weights are frequency weights.
* Singular fits return `NA` SEs; Jonckheere-Terpstra exact enumeration is
  capped at 1e6 cells.
* Crashes: GC faults in the KK21 ordinal and match kernels;
  `InferenceRandCustom` compile cache.
* `InferenceOrdinalKKCLMMCloglog`'s `ordinal::clmm()` paths fitted the
  log-log model (a `clmm()` link-name swap); EDI now detects the mapping.
* KK CLMM classes no longer report convergence at non-stationary fits;
  such fits are retried, else `NA`.
* `InferenceBaiAdjustedTKK14` / `KK21`: the asymptotic p-value now tests
  `delta` (it ignored it).
* `InferenceContinKKGLMM`'s score intervals were about 20% too narrow; fixed.
* `InferenceCountZeroInflatedPoisson` / `ZeroInflatedNegBin`: LR and score
  intervals no longer contradict their tests, and the ZINB Wald SE is no
  longer `NA` at a boundary.
* `InferenceAllSimpleWilcox`'s asymptotic p-value at nonzero `delta` tested
  `-delta`; it now matches `wilcox.test(mu = delta)`.
* `InferenceCountKKGLMM` reports the model-based likelihood tests instead of
  the larger of model and Wald p-values.
* `InferenceOrdinalStereotypeLogitRegr` no longer drops covariates in most
  fits. With 3+ categories a treatment-only fit (`~ 1`) is non-estimable:
  the model is saturated there and its tests are not calibrated.
* `InferenceCountHurdleNegBin` and `InferenceSurvivalDepCensTransformRegr`
  likelihood-test p-values no longer depend on call history.

## Known limitations

* `InferenceSurvivalRestrictedMeanDiff`'s SE assumes independent arms, so it
  is conservative on designs other than Bernoulli and complete
  randomization. Design-aware variances are planned for 1.1.0.
* `InferenceSurvivalKKStratCoxPHOneLik` with covariates is biased toward zero
  at small n, so its intervals under-cover; use
  `InferenceSurvivalKKLWACoxPHOneLik`. A fix is planned for 1.1.0.
* Jackknife inference on `DesignSeqOneByOneSPBR` and `DesignFixedBlocking`
  with few strata under-covers (about 0.85); a fix is planned for 1.1.0.
* `InferenceOrdinalCloglogRegr` with covariates at small n: likelihood-based
  tests reject 8-12% at nominal 5%, and the parametric bootstrap is
  conservative. Under review for 1.1.0.
* `InferenceIncidExtendedRobins`'s Wald test is anti-conservative on small
  blocks and matched pairs; use `InferenceIncidCMH` there.
* Some asymptotic tests reject up to 8-14% at nominal 5% at n = 50, or with
  about 10 treated subjects; they are close to nominal by n = 200. Each
  affected class's help page has a "Small samples" note naming the tests
  and a better-calibrated alternative. Under review for 1.1.0.

## Performance

* The tighter KK CLMM tolerance makes full fits about 1.5x and randomization
  refits about 2.8x slower.
* Cached per-permutation slopes, a C++ OLS randomization kernel, batched
  Bayesian-bootstrap weights, lazy model matrices; OpenMP kernels respect the
  package thread maximum.
* Eight unused internal C++ kernels were removed.

## Documentation

* New vignette "Which procedure can I trust at my sample size?"
  (`vignette("procedure-trust")`). It explains the split between
  finite-sample procedures (exact tests and the randomization test) and
  asymptotic ones, the order of the size error and the effective-n rule of each
  procedure, the classes where the rate is unknown and why (boundary,
  variance components, zero inflation, quantile-regression sparsity, design
  mismatch), and how many design x class x procedure cells rest on theory, an
  assumed default, or nothing. Its tables are rendered from the internal
  registry, and a test fails if they drift from it. It links the published
  calibration results.
* Every public inference class's help page has a new "Small-sample behaviour"
  section generated from the same registry: for each procedure the class
  supports it gives the regime (exact or asymptotic), the order of the size
  error, the effective-n rule, the regularity and the references, with
  design-specific differences (unequal allocation, cluster designs, designs
  that make an unadjusted variance conservative). A rate that is only the
  procedure's regular-model default is labelled "assumed default", and an
  unknown rate says so rather than guessing. The new citations are in
  `REFERENCES.md`. The hand-written small-sample paragraphs now quote the first
  calibration campaign: for example the `InferenceContinLin` Wald test at
  `prob_T = 0.2`, n = 50 with covariates rejected 17% of the time, not the
  "about 10.5%" stated before.

## Internal

* Inference components declare only the components they call; shared
  resampling helpers moved into a new internal `ResamplingCore` component.
* New internal registry `inference_procedure_regime.R` classifies each
  `run_all_inference()` procedure as asymptotic or finite-sample (exact and
  randomization); package load fails if a procedure has no entry. The
  published calibration study uses it to hold asymptotic procedures to a
  looser size and coverage tolerance at small n.
* The same file now holds an internal convergence-rate registry: for each
  design, inference class and procedure it records the order of the
  size / coverage error and of the bias, the effective sample size (pairs,
  smaller arm, events, nonzero counts, ...), the regularity of the model, and
  whether the answer comes from theory, the literature, or is only a default
  or unknown. Rates not known are recorded as unknown, never guessed. Nothing
  in the calibration gate reads it yet.

# EDI 1.0.2

This is the first version submitted to CRAN. Versions 1.0.0 and 1.0.1 were
GitHub-only releases; their entries below record what changed in each. Most of
1.0.2 is correctness work found by the extended comprehensive test suite and
by writing unit tests: resampling and randomization results that were silently
wrong in specific classes, a few kernel defects (including one memory-safety
bug), and standard-error and confidence-interval fixes.

## Breaking changes

* `toggle_asserts()`, `set_num_cores()`, and the internal thread-count
  bookkeeping it drives no longer set global `options()` as a side effect
  (CRAN policy: a package must not modify and leave changed the user's
  session options). `toggle_asserts()` now stores its flag in the package's
  own internal state; calling it no longer changes what
  `getOption("edi.run_asserts")` returns (a user's own
  `options(edi.run_asserts = ...)` is still read and honored). Likewise,
  `set_num_cores()`/`set_package_threads()` no longer set
  `options(mc.cores = ...)` (nothing in EDI read it back; downstream code
  relying on this package to set it for `parallel`/`pbmcapply` needs to set
  it itself now) and no longer call `fixest::setFixest_nthreads()` (which
  sets `options(fixest_nthreads)`, the user's own option, not EDI's to
  change). No change to which thread counts are actually used internally —
  only to these previously-observable `options()` side effects.

## New features

* `InferenceCountQuasiPoisson` now composes the marginal-estimand component
  (`MarginalEstimand`), like `InferenceCountPoisson`, so marginal (standardized)
  effect estimands are available for the quasi-Poisson class as well.

## Bug fixes

* Reused-worker resampling reused a stale cached fit across draws for
  classes whose fit is cached under a custom guard key (first found in
  `InferenceOrdinalGCompMeanDiff`, whose `cached_values$md` guard survived
  the loader's narrow reset list). Every draw then returned the same
  number, the resampling distribution collapsed to a point mass, and
  `compute_rand_two_sided_pval()` sat at its floor regardless of the true
  effect (reject rate 1.0 at a true null). The worker loaders for
  randomization, non-parametric bootstrap, m-out-of-n bootstrap and
  randomization-bootstrap draws now reset the cached fit state between
  draws, and a structural regression test asserts that every class exposing
  a reusable-worker method returns a non-degenerate distribution.
* `InferencePropGCompMeanDiff` and
  `InferenceSurvivalGLMMWeibullFrailtyLoggammaIVWC` returned `NA` (or a
  stale value) in randomization inference: the first from a
  sample-usability gate applied to the wrong resampling context, the second
  from its estimate-only `w_star` pooling. Both are fixed and no longer
  listed as known-broken.
* The KK survival compound classes `InferenceSurvivalKKLWACoxPHOneLik`,
  `InferenceSurvivalGLMMWeibullFrailtyLoggammaOneLik` and
  `InferenceSurvivalGLMMWeibullFrailtyLoggammaIVWC` fed real `NA`s into the
  fitter for every censored subject during randomization inference:
  `compute_treatment_estimate_during_randomization_inference()` re-read `y`
  from the design and derived `dead = as.numeric(!is.na(y))`, but since the
  `y`/`y_L`/`y_R` migration the design's `y` uses `NA` to mark a censored
  observation. On simulated data with a strong effect the randomization
  `p`-value was 0.02 with no censoring and 0.97 with about 20% censoring.
  `y`/`dead` are now derived as `Design$get_effective_time()` /
  `$get_effective_dead()` do. A sweep of the other 16 survival classes found
  no further instance.
* `InferenceOrdinalCloglogRegr`'s parametric-bootstrap `p`-value was
  badly over-rejecting (60% at a true null). One cause is fixed: the
  delta-constrained null refit started from a single cold start and could
  stall; it is now multi-start (the same fix `InferenceOrdinalStereotypeLogitRegr`
  received earlier). *A second cause, a sign mismatch in the shared
  bootstrap-data simulator, is root-caused but not fixed here.*
* The Efron biased-coin randomization null draws (`generate_permutations`)
  compared weighted arm counts (`n_T * prob_T` vs `n_C * (1 - prob_T)`)
  instead of the raw arm counts `DesignSeqOneByOneEfron` actually compares,
  so for any `prob_T != 0.5` the randomization null did not follow the
  design's own assignment rule. It now uses the raw counts.
* `fast_probit_regression`'s L-BFGS objective held a dangling
  `Eigen::Ref` to a temporary, giving non-deterministic fits and `NaN`
  negative log-likelihoods. The objective now owns its design matrix.
* `fast_log_binomial_regression`'s weighted log-likelihood let zero-weight
  rows constrain the `[0, 1]` mean support although they are absent from
  the likelihood; zero-weight rows are now skipped, so the identity- and
  log-link binomial fits no longer reject valid data because of them.
* The robust-regression bootstrap kernel accepted any `method` string and
  would throw inside an OpenMP region, terminating R; `method` is now
  validated (`"M"` or `"MM"`) before the parallel region.
* `stable_signature()` (used to key cached randomization state) hashed a
  strided sample of the serialized object, which collided on 0/1 integer
  permutation matrices; it now hashes the full serialization.
* `InferenceCountPoisson`'s covariance falls back to the Fisher information
  when the kernel returns no `X'WX`; `InferenceIncidLogRegr` gained an
  estimand-aware standard error and degrees of freedom.
* Weibull and Cox fits with fixed (held) coefficients now compute the
  covariance from the free-parameter information block only and expand it
  back, so the free coefficients' variances are finite and the fixed
  parameters' rows and columns are `NaN` by convention; the Cox cluster-robust
  sandwich does the same.
* OpenMP's primary thread no longer polls R's interrupt machinery while
  worker threads are active in the Wilcoxon-Hodges-Lehmann kernels.
* `fast_gaussian_lmm_gls_cpp()` (the fixed-variance-component GLS solve used by
  the randomization and non-studentised bootstrap fast paths of
  `InferenceContinKKGLMM`) mixed `X'X` with a cross-term scaled by an extra
  `1/sigma_e^2`, so it returned the wrong coefficient whenever the residual
  standard deviation was not exactly 1 (on a paired-plus-singleton fixture
  with `sigma_e = 0.4` the slope was -0.53 instead of the correct 0.63; at
  `sigma_e = 1` the two agreed). It now matches an explicit GLS to machine
  precision at every `sigma_e`.
* The KK21 stepwise weight selection for ordinal responses read a
  nonexistent field (`ssq_b_2`) from `fast_ordinal_regression_with_var_cpp()`;
  it now reads the returned `ssq_b_j`.
* Native fitting kernels now validate the dimensions of consumed caller-supplied
  warm-start parameter, weight, and Fisher-information inputs, and validate
  fixed-parameter indices before use. Malformed inputs that could previously
  trigger unsafe Eigen indexing or silently discard a supplied start now fail
  at the native boundary with an error.
* `fast_zero_one_inflated_beta_cpp()` did not check the length of a supplied
  `warm_start_params` (or `warm_start_fisher_info`, or the row counts of `X`,
  `X_zero_one` and `y`), so a mis-sized start let the optimizer read and write
  past its parameter buffer (heap corruption, found under valgrind; it aborted
  R with `free(): invalid next size`). It now raises an ordinary error.
  `InferencePropZeroOneInflatedBetaRegr` always passed a correctly sized start
  and was not affected.
* `fast_ordinal_clmm` now errors on mismatched `X`/`y`/`group_id` lengths
  instead of reading out of bounds.
* `InferenceIncidRiskDiff`, `InferenceCountRobustPoisson`, and the
  zero-inflated/hurdle Poisson classes reported a confident (often
  zero-width) confidence interval and `p`-value on a perfectly or
  near-perfectly fit response (e.g. `y` fully separated by `w`, or
  constant), because the Huber-White/model-based standard error collapses
  to a numerically-zero-but-positive value there. Found via a raw
  `comprehensive_tests` results audit's new adversarial-data/fault-injection
  sweep. `robust_sandwich_variance()` and the affected classes' standard-error
  paths now treat a variance below `.Machine$double.eps` as non-estimable
  (`NA`), not as precision.
* `InferenceCountHurdlePoisson`/`InferenceCountZeroInflatedPoisson` reported
  a confident estimate and `p`-value on a hurdle fit that has no MLE by
  construction (every positive count equal to 1, so the zero-truncated
  Poisson likelihood only improves as `lambda -> 0`). Non-estimability is
  now decided from the data alone (not from what the optimizer/glmmTMB
  happens to return), so the result is `NA` on every platform.
* `InferenceRandCustom$compute_rand_confidence_interval()`'s fast path
  ignored the trial `delta` shift during the randomization search, so the
  returned interval was in the custom statistic's own scale (e.g. centred
  on a Welch-t value of ~2-4) rather than the response's scale. The
  `comprehensive_tests` harness's own custom-statistic randomization-CI
  check also fed it a non-translation-equivariant statistic (Welch t),
  which cannot give a meaningful CI under this or any correct
  implementation; it now uses a difference-in-means statistic for that
  check.
* `InferenceAllSimpleWilcox$compute_asymp_confidence_interval(alpha)`
  cached and returned the 95% Wilcoxon interval for every `alpha`, so a
  90% or 99% interval silently came back at the wrong nominal level.
* `InferenceOrdinalAdjCatLogitRegr`'s parametric-bootstrap confidence
  interval could be wildly wrong (e.g. `[-30, -11]` around an estimate of
  `-0.09`) because each simulated replicate's treatment coefficient was
  read from the wrong field of the refit object (`fit$b`, slopes only)
  when the anchor fit's index into its own coefficient vector (`fit$params`,
  thresholds + slopes) pointed somewhere else entirely on `fit$b`. Every
  parametric-bootstrap replicate now reads the same field the anchor fit
  used.
* `InferenceOrdinalContRatioRegr` (and, via the same hardened
  QR-column-dropping helper, 8 other ordinal threshold-model classes)
  could silently fit from a garbage cold start and "converge" after one
  iteration when the design matrix contained columns collinear with the
  model's *implicit* per-stage intercept (e.g. a stratified design's two
  complementary factor dummies) — `qr()` alone, with no intercept column
  to check against, reported the matrix as full rank. The column-dropping
  helper now optionally includes that implicit intercept in its rank
  check.
* A likelihood-ratio confidence interval whose Newton/bisection inversion
  converges to within a small tolerance of the point estimate — without
  landing on it exactly — was reported as a zero-width interval instead of
  falling back to the Wald interval (or `NA`), because the "failed
  inversion" sentinel check required bit-identical bounds.
  `InferenceOrdinalStereotypeLogitRegr`'s `compute_lik_ratio_confidence_interval()`
  hit this on ~6% of one audited sample. Its
  `compute_lik_ratio_bootstrap_confidence_interval()` had a related bug: a
  bootstrap `p`-value below `alpha` *at the point estimate itself* (which
  should be ~1, since the LR statistic there is 0) was silently treated as
  a legitimate zero-width interval rather than a failed constrained-fit
  refit; it now reports `NA`.

* `compute_rand_bootstrap_confidence_interval(type = "smoothed")` and
  `compute_rand_bootstrap_two_sided_pval(type = "smoothed")` added
  raw-scale Gaussian kernel noise to count responses, so a resampled zero
  could become a slightly negative non-integer. Under the CI inversion's
  multiplicative count shift that became a large negative integer, the
  Rcpp Poisson-GLMM fit gave up, and the glmmTMB fallback rejected every
  such draw (`GLMM FIT ERROR: negative values not allowed for the 'Poisson'
  family`), corrupting the null distribution and yielding a degenerate
  conservative bound (e.g. `InferenceCountKKGLMM`). With `use_rcpp = FALSE`
  every draw failed and the p-value was `NA`. Kernel noise on count
  responses is now rounded and floored at zero so the resampled draw stays
  on the non-negative integer support (the same convention the count shift
  already uses); other response types are unchanged.
* `InferenceCountHurdlePoisson`/`InferenceCountHurdleNegBin`/
  `InferenceCountZeroInflatedPoisson`/`InferenceCountZeroInflatedNegBin`'s
  standard error could fall through to the generic information-matrix-inverse
  fallback on a hurdle fit with no MLE by construction (every positive count
  equal to 1), and whether that generic inversion happened to return a
  spurious finite value or correctly fail depended on the LAPACK/BLAS
  backend (confirmed via CI to differ between this environment, where it
  correctly returned non-estimable, and Windows). The data-driven
  non-estimability check that already gated the estimate and `p`-value now
  also runs before this generic fallback, so the standard error is `NA` on
  every platform.
* `SimulationFramework`'s internal design/inference-combination builder
  unconditionally disabled package assertions and never restored them; a
  caller running with `turn_off_asserts_for_speed = FALSE` (assertions
  intentionally kept on) had assertions silently disabled for the rest of
  the R session after this method ran once, which could mask unrelated
  argument-validation bugs in later, unrelated code in the same session. It
  now restores whatever assert state was in effect on entry.

# EDI 1.0.1

## Breaking changes

* `set_custom_randomization_statistic_function()` and
  `set_custom_randomization_statistic_cpp()` are removed from every concrete
  estimator class. They let a bare R closure read `private$des_obj_priv_int`
  through a hand-built environment proxy — an undocumented, fragile
  mechanism that also forced every concrete estimator's own fast/vectorized
  randomization-test paths to carry a guard for a feature that had nothing
  to do with that estimator. Use the new `InferenceRandCustom` class
  instead: `InferenceRandCustom$new(des_obj, custom_randomization_statistic_function
  = function(y, w, dead) ...)` (or `custom_randomization_statistic_cpp =`
  for the same C++ source/compiled-function/`RcppXPtrUtils::cppXPtr()`
  options as before), then call `compute_rand_two_sided_pval()` or
  `compute_rand_confidence_interval()` on it. The statistic function's
  calling convention is now explicit arguments — `function(y, w, dead)` —
  not implicit access to private state; existing custom statistic functions
  need this small rewrite. `InferenceRandCustom` has its own dedicated fast
  kernel, so performance is unchanged or better than before, uniformly
  across every dataset and design (previously, speed depended on which
  concrete class the statistic happened to be attached to).

## New features

* `InferenceIncidGCompRiskRatio` and `InferenceIncidKKGCompRiskRatio` gain
  subsampling and m-out-of-n bootstrap confidence intervals and two-sided
  p-values (previously only available for the risk-difference gcomp
  classes). The risk-ratio pivot is computed on the log scale (null at
  `log(delta)`, centered on `log(estimate)`), matching the convention
  already used by their percentile/BCa bootstrap CIs, since the raw-scale
  pivot correct for a difference is not correct for a ratio whose null is
  1 and which is right-skewed at reduced effective sample size.
* `get_local_EDI_optimization()`'s hardware fingerprint now detects
  CPU/RAM on Windows and macOS as well as Linux.

## Bug fixes

* The randomization confidence interval's bisection search picked the
  wrong "conservative" fallback endpoint when it had no reliable sign
  change to bracket: it always fell back to the lower endpoint `l`
  whenever the lower p-value was non-significant, which is correct when
  searching for a *lower* bound (`l` is the outer/conservative end there)
  but wrong when searching for an *upper* bound, where `l` is the point
  estimate itself and is essentially always non-significant. Every such
  "conservative" upper bound silently collapsed to the point estimate,
  producing badly-too-narrow intervals — confirmed by simulation at
  roughly 51-61% empirical coverage instead of the nominal 95% for
  `InferenceContinLin`, `InferenceContinOLS`, `InferenceContinQuantileRegr`,
  and the KK one-likelihood classes. The fallback now keys on which bound
  is being computed rather than which p-value was non-significant.
* `SurvivalDepCensTransformSource` (the dependent-censoring AFT residual
  transform) protected only the treatment column from the hardened QR
  column-dropping fallback, not the intercept — dropping the intercept
  left a severe bias under the null (mean `beta_hat` around 0.71 instead
  of about 0.005, coverage around 13% instead of 95%). Both columns are
  now protected, the same pattern already used for the Weibull-frailty
  design matrix below.
* `InferenceSurvivalStratCoxPHRegr`'s score-test information closures
  returned the raw Cox partial-likelihood Hessian unnegated. Since that
  Hessian is negative semi-definite (a concave log-likelihood), the
  "information" matrix fed to the score test was itself negative-definite,
  so the shared score-test helper's positivity check always failed —
  `compute_score_two_sided_pval()`/`compute_score_confidence_interval()`
  returned `NA` on every call, regardless of formula. Fixed to negate, as
  the sibling `InferenceSurvivalCoxPHRegr` already did.
* `get_clogit_plus_glmm_hessian_cpp()`'s exported wrapper negated an
  objective that already returns the positive information matrix (not the
  raw log-likelihood Hessian), so `InferencePropKKGLMM` and
  `InferenceIncidKKCondLogitGLMMIVWC`/`OneLik` fed the score test a
  negative-definite matrix — the same failure mode as the StratCoxPH bug
  above, reproducing an approximately 100% `NA` rate for their score test
  regardless of formula. The extra negation is removed.
* Six ordinal-response inference classes — `InferenceOrdinalAdjCatLogitRegr`,
  `InferenceOrdinalCauchitRegr`, `InferenceOrdinalCloglogRegr`,
  `InferenceOrdinalOrderedProbitRegr`, `InferenceOrdinalContRatioRegr`, and
  `InferenceOrdinalPropOddsRegr` — extracted `b[length(b)]` (the last
  covariate's slope) as the treatment coefficient instead of `b[1]`
  (treatment is always the design matrix's first column). The two coincide
  only when the model has no covariates beyond treatment; with covariates
  present, the randomization test and the Bayesian-bootstrap machinery
  silently estimated and tested a different covariate's effect instead of
  treatment's (confirmed via near-total null rejection on
  `design_formula = ~.` paths).
* The log-normal-frailty Weibull AFT model
  (`InferenceSurvivalGLMMWeibullFrailtyNormalIVWC`/`OneLik`) fit its design
  matrix with no intercept column. Without one, the control arm's baseline
  log-time was pinned at 0 and the mean-zero Gaussian frailty could only
  partly absorb it; the leftover bias (plus the Gumbel error's nonzero
  mean) leaked into the treatment estimate, inflating Wald/score/LR/
  bootstrap rejection to roughly 50-70% under the null (nominal 5%).
* The zero-inflated negative binomial kernel (`fast_zinb.cpp`) had two bugs
  in its ZIP-limit reduced fit: a fixed-parameter index was off by one, so
  the reduced fit pinned the parameter *before* the one requested (e.g.
  the intercept instead of the treatment coefficient); and the ZIP-limit
  score vector was one entry shorter than the full parameter vector and
  was not zero-padded, so score-test consumers compared it against a
  differently-sized information matrix.
* `InferenceOrdinalKKGEE` fit its GEE model on the raw, unreduced design
  matrix; rank-deficient fixtures (e.g. `~0+.` model matrices) made the
  `multgee::ordLORgee()` backend refuse the fit outright, silently
  swallowed to `NULL` (74-89% `NA` rates observed on affected data shapes).
  It now retries through the same QR-hardened rank-reduction machinery
  used elsewhere before giving up.
* Five classes' Bayesian-bootstrap machinery discarded an already-computed
  per-replicate SE for the treatment coefficient and always reported `NA`
  instead, starving their studentized/BCa variants of any SE:
  `InferenceOrdinalPropOddsRegr`, `InferenceCountQuasipoisson`,
  `InferenceCountRobustPoisson`, the glmmTMB-based weighted refit path
  shared by the zero-augmented Poisson classes, and
  `InferenceAbstractKKOrdinalCLMM` (the shared base of the KK ordinal
  CLMM classes).
* `InferenceProportionFractionalLogit` was missing quasi-binomial
  dispersion scaling, systematically overstating standard errors — 0
  rejections out of several hundred simulated replicates under the true
  null (near-zero power rather than nominal-level power).
* `InferenceIncidLogBinomial`'s Bayesian bootstrap discarded
  boundary-hitting refit replicates instead of retaining them, shrinking
  the empirical spread of the bootstrap distribution — observed test size
  25-36% instead of nominal 5%, and CI coverage 56-70% instead of 95%.
* `InferenceExtPRWSubsampling` was missing the finite-population
  correction for without-replacement subsampling, observed at roughly
  9.75% Type-I error instead of nominal 5% at a subsample fraction of
  about 0.4.
* `InferenceExtPRWSubsampling` and `InferenceExtMOutOfNBootstrap`'s
  failure gate checked only the absolute count of finite replicates
  (default minimum 5), not the fraction of the requested `B`/`m`. With
  `B` in the hundreds, a high (24%+) convergence-failure rate could still
  pass the gate, producing a falsely-precise, degenerate p-value. The gate
  now also requires a majority of replicates to succeed.
* The zero-augmented Poisson classes' shared information-matrix code now
  neutralizes the zero-inflation coefficient block when the ZI submodel's
  fitted probability collapses to its boundary, preventing inflated
  likelihood-ratio-test Type-I error in that regime.
* The KK-GEE shared mixin's QR-hardened column-dropping fallback read a
  nonexistent `attempt$X_fit` field (the correct field is `attempt$fit`),
  so the fallback candidate was never actually generated for any class
  composing that mixin (continuous/count/incidence/proportion/ordinal-KK
  GEE classes).
* The generic score test (`InferenceExtInformationMatrix`) returned `NA`
  for the large majority of calls from `InferenceContinKKGLMM` and
  `InferenceCountKKGLMM` — their null-constrained refit's
  nuisance-parameter information is positive definite only about 32% of
  the time near a variance-component boundary, which is expected behavior
  of the likelihood surface there, not a sign of a bad fit. This made the
  score test degenerate (0% Type-I error and 0% power together, rather
  than merely miscalibrated). A ridge-regularized fallback now activates
  only when the unregularized path already returned a non-finite p-value.
* `DesignFixedBlocking` silently ignored user-supplied block IDs: the
  randomization draw always re-derived blocks from the raw covariates
  instead of using the `m` a caller passed at construction.
* `InferenceSurvivalGehanWilcox` and `InferenceSurvivalLogRank` fit their
  null Cox model with the default (Efron) tie-handling, inconsistent with
  the Breslow/Nelson-Aalen convention their fast C++ kernels assume — a
  genuinely different martingale residual under tied event times. Both
  now fit with `method = "breslow"` explicitly.
* `InferenceSurvivalRestrictedMeanDiff` (RMST) never populated the
  treatment coefficient's SE on a full (non-`estimate_only`) fit, unlike
  every peer class, so bootstrap callers expecting it for a studentized
  pivot got `NA`.
* `InferenceOrdinalPairedSignTest`: an estimate is no longer `NaN`
  whenever any single pair-difference is `NA` — valid pairs are now used.
  Its bootstrap and jackknife distribution methods, previously disabled
  with an error asserting they violate the matched-pair design
  constraint, are available again.
* Bootstrap-family methods (nonparametric, m-out-of-n, subsampling, BCa)
  now refuse with an explicit error for `DesignSeqOneByOne` and its
  subclasses, except `DesignSeqOneByOneBernoulli` (whose assignments do
  not depend on prior subjects, so row resampling is valid there). These
  methods previously ran without error for sequential designs in general
  and were documented as merely "conservative"; that claim did not hold
  and has been removed along with the methods for the other sequential
  designs.
* An OpenMP worker thread (not the master) calling into R's interrupt or
  time-budget checks could raise an exception across the OpenMP thread
  boundary, crashing the whole R process (`SIGABRT`) instead of cleanly
  interrupting, under `num_cores > 1`. Both checks now no-op on any
  thread but the master.
* `InferenceSurvivalCoxPHRegr`'s internal `coxph.fit` wrapper crashed
  assigning column names to a 0-column design matrix (`length of
  'dimnames' [2] not equal to array extent`) on null-model refits — e.g.
  `compute_lik_ratio_two_sided_pval()`/`compute_score_two_sided_pval()`
  under `model_formula = ~1` — because `paste0("x", seq_len(0))` returns
  `"x"` rather than `character(0)`. The column-naming step is now skipped
  for a 0-column matrix.
* `SimulationFramework`'s `mirai`-based parallelization
  (`set_num_cores(force_mirai = TRUE)`) could hang indefinitely if a
  daemon died before connecting. Daemon launch and every
  daemon-collection call are now bounded by a deadline, with one relaunch
  attempt and a clear error in place of an unbounded wait.
* Randomization confidence intervals are no longer offered for the six
  log-hazard-ratio (Cox-family) survival classes — `InferenceSurvivalCoxPHRegr`,
  `InferenceSurvivalKKLWACoxPHIVWC`/`OneLik`, `InferenceSurvivalKKStratCoxPHIVWC`/`OneLik`,
  and `InferenceSurvivalStratCoxPHRegr` (which already refused). The generic
  randomization CI inverts an accelerated-failure-time sharp null, so its
  `delta` axis is a log *time* ratio; these classes' estimates are log
  *hazard* ratios, and the Cox model has no shape parameter linking the two.
  The search was being seeded on the wrong axis and returned bounds that
  were not a confidence interval for anything (on a Weibull test case:
  estimate −1.70, "CI" `[−1.70, −1.26]`). A direct
  `compute_rand_confidence_interval()` call now stops with an explanation,
  and `InferenceSuite` no longer lists the method for them, as for
  incidence responses. The randomization p-value and the randomization-
  bootstrap CI (a percentile interval on the estimate's own scale) are
  unchanged. AFT-scale survival classes (Weibull, marginal Weibull, Weibull
  frailty, rank regression) are unaffected.

## Documentation

* `compute_rand_confidence_interval()` documents the impute-then-permute
  construction (Rosenbaum 2002; Imbens & Rubin 2015) and, for survival
  responses, the AFT residual construction and its censoring assumptions
  (Tsiatis 1990; Wei, Ying & Lin 1990; Jin, Lin, Wei & Ying 2003).
* `InferenceOrdinalStereotypeLogitRegr`'s likelihood-ratio test
  (`compute_lik_ratio_two_sided_pval()`) now documents that it has
  inflated Type-I error (roughly 18-23% vs. a nominal 5%) for this class
  specifically (a non-regular case in the sense of Davies 1977), and
  recommends the bootstrap (~6-7%) or Bartlett-corrected (~4%) variants
  instead. The flagged method's own behavior is unchanged.
* `InferenceSuite`'s combined-evidence documentation adds a "same-Y does
  not mean same estimand" caveat: rows testing the same outcome under
  different link functions/estimands do not share one coherent null
  hypothesis under the weak (asymptotic) null, only under the
  randomization sharp null — relevant to interpreting
  `combined_evidence$pval`.

# EDI 1.0.0

Initial release of EDI (Experimental Design and Inference): a framework that
pairs randomized experimental designs — fixed-sample and sequential — with
inference procedures matched to each design and response type, so that
estimation and testing always reflect how the data were generated.

## Experimental designs

* Fixed-sample designs (all n subjects assigned at once via
  `assign_w_to_all_subjects()`): `DesignFixedBernoulli`, `DesignFixediBCRD`,
  `DesignFixedFactorial`, `DesignFixedBlocking`, `DesignFixedCluster`,
  `DesignFixedBlockedCluster`, `DesignFixedBinaryMatch`,
  `DesignFixedMatchingGreedyPairSwitching`, `DesignFixedGreedy`,
  `DesignFixedGreedyDOptimal`, `DesignFixedOptimal` and
  `DesignFixedOptimalBlocks` (mixed-integer-programming optimal designs via
  `ompr`/GLPK, with simulated-annealing and greedy alternatives), and
  `DesignFixedRerandomization`.
* Sequential one-by-one designs (each subject assigned on arrival via
  `add_one_subject_to_experiment_and_assign()`, maintaining covariate
  balance): `DesignSeqOneByOneBernoulli`, `DesignSeqOneByOneiBCRD`,
  `DesignSeqOneByOneUrn`, `DesignSeqOneByOneEfron` (biased coin),
  `DesignSeqOneByOneAtkinson`, `DesignSeqOneByOnePocockSimon`
  (minimization), `DesignSeqOneByOneRandomBlockSize`, `DesignSeqOneByOneSPBR`
  (stratified permuted block), and the Kapelner-Krieger matching-on-the-fly
  family that builds matched pairs from the accruing subject stream:
  `DesignSeqOneByOneKK14`, `DesignSeqOneByOneKK21`,
  `DesignSeqOneByOneKK21stepwise`.
* Observational designs (containers for already-observed, non-randomized
  assignments with blocking/matching structure): `ObservationalDesign`,
  `ObservationalDesignBlocks`, `ObservationalDesignMatching`.
* Custom-design extension bases for user-defined assignment rules:
  `DesignFixedCustom`, `DesignCustomSequential`.
* Unequal allocation supported; missing covariate data imputed
  automatically (`missRanger`/`missForest`).

## Response types

Six response types, each with its own matched inference classes: continuous,
incidence (binary), count, proportion (values in [0, 1]), ordinal, and
survival — the survival response supporting exact, left-censored,
right-censored, and interval-censored observations through one `y`/`y_L`/`y_R`
interface.

## Inference

* Continuous: OLS (`InferenceContinOLS`), Lin's covariate-interacted OLS,
  quantile regression, robust (Huber) regression, and for matched (KK)
  designs GLMM (`InferenceContinKKGLMM`), OLS/quantile/robust variants in
  both IVWC (inverse-variance-weighted combination) and combined-likelihood
  pooling, plus the Bai adjusted-t estimators (`InferenceBaiAdjustedTKK14`,
  `InferenceBaiAdjustedTKK21`).
* Incidence: logistic, probit, log-binomial, and identity-link binomial
  regression, Wald and exact binomial tests, Fisher's exact test, CMH,
  Newcombe and Miettinen-Nurminen risk-difference intervals, extended-Robins
  and Zhang (2026) exact test-inversion randomization CIs, g-computation
  marginal effects, modified Poisson, and conditional-logit / GLMM classes
  for matched designs.
* Count: Poisson, quasi-Poisson, robust Poisson, negative binomial,
  zero-inflated and hurdle models, composite likelihood, conditional
  Poisson, and GEE classes for matched designs.
* Proportion: beta regression, fractional logit, zero-one-inflated beta,
  quantile regression, g-computation, and matched-design GEE/quantile
  variants.
* Ordinal: proportional odds, partial proportional odds, adjacent-category
  logit, continuation-ratio, stereotype logit, ordered probit, cauchit and
  complementary-log-log links, g-computation, ridit scoring,
  Jonckheere-Terpstra, paired sign test, and CLMM-based matched-design
  classes; randomization confidence intervals for ordinal GLM effects are
  obtained by inverting the exact permutation test (following the
  Wang-Rosenberger approach).
* Survival: Cox proportional hazards (plain and stratified), Weibull AFT
  (with full censoring support), restricted mean survival time, log-rank and
  Gehan-Wilcoxon tests, Kaplan-Meier survival differences, Weibull frailty
  GLMMs (log-gamma and normal frailties), Clayton-copula and
  dependent-censoring-transform estimators, and LWA/rank-regression classes
  for matched designs.
* Cross-cutting estimators usable across response types:
  `InferenceAllSimpleAverageDiff`, `InferenceAllSimpleMeanDiffPooledVar`,
  `InferenceAllSimpleWilcox`, `InferenceAllKKMeanDiffIVWC`,
  `InferenceAllKKWilcoxIVWC`.
* Every applicable procedure at once: `InferenceSuite` runs all inference
  classes valid for a given design/response combination and reports a single
  Cauchy-combined p-value alongside the individual results.
* Custom-inference extension bases: `InferenceCustomAsymp`,
  `InferenceCustomBoot`, `InferenceCustomRand`.
* Where a specialized engine is best-in-class, estimation delegates to it —
  `glmmTMB` (GLMMs), `fixest` (fast GLMs), `aftgee` (rank-based AFT),
  `Rfit` (R-estimation), `survival` — with EDI's own C++ kernels used
  everywhere else.

## Resampling and randomization machinery

* Non-parametric, parametric, and Bayesian bootstrap; BCa intervals;
  jackknife; m-out-of-n bootstrap and Politis-Romano-Wolf subsampling;
  exchangeable-resampling-unit handling for blocked/matched/cluster
  structures; minimum-volatility CI selection.
* Randomization tests with sequential Monte Carlo p-values, custom
  randomization statistics, quantile randomization CIs, and
  randomization/bootstrap confidence intervals via parallel bisection
  test-inversion.

## Simulation framework

* `SimulationFramework` runs Monte Carlo power, size, and
  operating-characteristic studies across designs, response types, and
  inference procedures, with `coverage_pval`/`size_pval` calibration
  diagnostics; `SimulationFrameworkReport` renders results.
* Helpers `generate_covariate_dataset()` and
  `transform_cont_y_based_on_response_type()`; optional parallelization via
  `mirai` (`set_num_cores()`/`unset_num_cores()`).

## Performance

* All model-fitting and variance kernels implemented in C++ (Rcpp,
  RcppEigen/Eigen, RcppNumerical, LBFGS++, IRLS, OpenMP), exposed as
  documented `fast_*` functions — typically one to three orders of magnitude
  faster than the corresponding pure-R fits (see the shipped benchmark
  comparisons against each canonical R baseline).
* Machine-specific tuning: `tune_EDI_for_this_machine()` benchmarks the
  local machine across four axes and persists tuned performance-policy
  defaults (`get_local_EDI_optimization()`,
  `clear_local_EDI_optimization()`).
* Runtime-tunable dispatch policies for optimizer choice, cold/warm-start
  heuristics, and parallel/serial execution:
  `get_optimization_dispatch_policy()`/`set_optimization_dispatch_policy()`
  and the corresponding `*_cold_start_`, `*_warm_start_`, and
  `*_parallel_dispatch_policy()` pairs, plus
  `get_bootstrap_dispatch_policy()`.
* Install-time build configuration via environment variables
  (`EDI_PORTABLE`, `EDI_NATIVE_SPEED`, `EDI_NATIVE_LTO`, `EDI_UNITY`,
  `EDI_DISABLE_VECTORIZATION`, `EDI_DEBUG_SYMBOLS`): a tuned
  `-march=native` unity build by default locally, and a fully portable,
  warning-free build for CRAN/CI (auto-selected on r-universe builders).
* Runtime argument-checking can be disabled for production speed with
  `toggle_asserts()`.

## Documentation and extensibility

* Five concept vignettes: notation glossary; reproducibility (RNG and seed
  conventions); backend contracts (`fast_*`/C++ kernel conventions);
  validation evidence; and extending EDI with your own design and inference
  classes (backed by the design/inference class registries and the
  `DesignFixedCustom`/`DesignCustomSequential`/`InferenceCustom*` bases).
* Utilities including `create_model_matrix_from_features()`,
  `robust_negbinreg()`, `robust_survreg()`, and
  `robust_survreg_with_surv_object()`.

## Companion Python package

* The same C++ kernels are published separately for Python as
  `edi_kernels` (PyPI; pybind11, no R dependency).
