# GENERATED FILE: do not edit by hand. v1.1.0-TODO-299 Phase 1 (unified_procedure_api.md §4c, TODO-2).
# Regenerate with R/package_tests/unified_api_golden/generate_unified_api_class_support.R.
# Generated 2026-12-05 20:53 EST from the working tree (git HEAD 4afef59c), 103 classes.
# The class-support table: per class, the capabilities and the subsets of the family schema's
# choice values the class supports today (harvested from the old methods' literal lists), the
# formals defaults that "auto" resolves to (1.0.x defaults), and default_procedure.
#' @keywords internal
#' @noRd
EDI_UNIFIED_CLASS_SUPPORT = 
list(InferenceAllKKMeanDiffIVWC = list(asymp_native = FALSE, bayesian_bootstrap_ci_types = c("percentile", 
"basic", "wald", "studentized", "bootstrap-t", "bca"), bayesian_bootstrap_pval_types = c("percentile", 
"symmetric", "wald", "studentized", "bootstrap-t", "bca"), bootstrap_ci_type_methods = character(0), 
    capabilities = c("bayesian_bootstrap", "jackknife", "kk_compound", "kk_passthrough", "randomization_ci", 
    "randomization_test", "wald"), default_procedure = "wald", default_se_procedure = "wald", delta_shift_by_estimand = list(
        conditional = TRUE), estimands = "conditional", estimate_types = c("raw", "jackknife_bc"), has_log_rank_test = FALSE, 
    jackknife_units = c("observation", "block", "cluster", "pair", "matched_set", "permuted_block", "observation_within_block"
    ), method_defaults = list(compute_wald_confidence_interval = list(alpha = 0.05), compute_wald_two_sided_pval = list(
        delta = 0), compute_asymp_confidence_interval = list(alpha = 0.05), compute_asymp_two_sided_pval = list(
        delta = 0), compute_bootstrap_confidence_interval = list(), compute_bootstrap_two_sided_pval = list(), 
        compute_bayesian_bootstrap_confidence_interval = list(alpha = 0.05, B = 501, type = NULL, na.rm = TRUE, 
            show_progress = TRUE, min_number_usable_samples = 5L, weighting_unit_type = NULL), compute_bayesian_bootstrap_two_sided_pval = list(
            delta = 0, B = 501, type = NULL, na.rm = FALSE, show_progress = TRUE, min_number_usable_samples = 5L, 
            weighting_unit_type = NULL, min_fraction_usable_samples = 0.95, alternative = "two.sided"), 
        compute_m_out_of_n_bootstrap_confidence_interval = list(), compute_m_out_of_n_bootstrap_two_sided_pval = list(), 
        compute_subsampling_confidence_interval = list(), compute_subsampling_two_sided_pval = list(), 
        compute_subsampling_sensitivity = list(), compute_rand_confidence_interval = list(alpha = 0.05, 
            r = 501, pval_epsilon = 0.005, show_progress = TRUE, type = NULL, ci_search_control = NULL), 
        compute_rand_two_sided_pval = list(r = 501, delta = 0, na.rm = TRUE, show_progress = TRUE, permutations = NULL, 
            alternative = "two.sided"), compute_rand_bootstrap_confidence_interval = list(), compute_rand_bootstrap_two_sided_pval = list(), 
        compute_exact_confidence_interval = list(), compute_exact_two_sided_pval_for_treatment_effect = list(), 
        compute_jackknife_std_error = list(unit = "auto"), compute_jackknife_estimate = list(unit = "auto"), 
        compute_jackknife_bias_estimate = list(unit = "auto"), compute_jackknife_wald_confidence_interval = list(
            alpha = 0.05, unit = "auto"), compute_jackknife_wald_two_sided_pval = list(delta = 0, unit = "auto"), 
        approximate_bootstrap_distribution_beta_hat_T = list(B = 501, show_progress = TRUE, bootstrap_type = NULL, 
            reimpute_missing_vals_each_resample = FALSE), approximate_bayesian_bootstrap_distribution_beta_hat_T = list(
            B = 501, show_progress = TRUE, weighting_unit_type = NULL), approximate_m_out_of_n_bootstrap_distribution_beta_hat_T = list(), 
        approximate_subsampling_distribution_beta_hat_T = list(), approximate_rand_bootstrap_distribution_beta_hat_T = list(), 
        approximate_randomization_distribution_beta_hat_T = list(r = 501, delta = 0, show_progress = TRUE, 
            permutations = NULL), approximate_jackknife_distribution_beta_hat_T = list(unit = "auto")), 
    no_effect_by_estimand = list(conditional = 0), rand_ci_types = "standard", rand_pval_has_alternative = TRUE, 
    rand_pval_has_type = FALSE, rand_pval_types = "standard", response_types = c("continuous", "incidence", 
    "count", "proportion", "survival", "ordinal"), testing_types = "wald", wald_df_types = "class_default", 
    wald_se_types = c("class_default", "jackknife"), wald_unavailable = FALSE), InferenceAllKKWilcoxIVWC = list(
    asymp_native = FALSE, bootstrap_ci_type_methods = character(0), capabilities = c("kk_compound", "kk_passthrough", 
    "randomization_ci", "randomization_test", "wald"), default_procedure = "wald", default_se_procedure = "wald", 
    delta_shift_by_estimand = list(conditional = TRUE), estimands = "conditional", estimate_types = "raw", 
    has_log_rank_test = FALSE, method_defaults = list(compute_wald_confidence_interval = list(alpha = 0.05), 
        compute_wald_two_sided_pval = list(delta = 0), compute_asymp_confidence_interval = list(alpha = 0.05), 
        compute_asymp_two_sided_pval = list(delta = 0), compute_bootstrap_confidence_interval = list(), 
        compute_bootstrap_two_sided_pval = list(), compute_m_out_of_n_bootstrap_confidence_interval = list(), 
        compute_m_out_of_n_bootstrap_two_sided_pval = list(), compute_subsampling_confidence_interval = list(), 
        compute_subsampling_two_sided_pval = list(), compute_subsampling_sensitivity = list(), compute_rand_confidence_interval = list(
            alpha = 0.05, r = 501, pval_epsilon = 0.005, show_progress = TRUE, type = NULL, ci_search_control = NULL), 
        compute_rand_two_sided_pval = list(r = 501, delta = 0, na.rm = TRUE, show_progress = TRUE, permutations = NULL, 
            alternative = "two.sided"), compute_rand_bootstrap_confidence_interval = list(), compute_rand_bootstrap_two_sided_pval = list(), 
        compute_exact_confidence_interval = list(), compute_exact_two_sided_pval_for_treatment_effect = list(), 
        compute_jackknife_std_error = list(unit = "auto"), compute_jackknife_estimate = list(unit = "auto"), 
        compute_jackknife_bias_estimate = list(unit = "auto"), compute_jackknife_wald_confidence_interval = list(
            alpha = 0.05, unit = "auto"), compute_jackknife_wald_two_sided_pval = list(delta = 0, unit = "auto"), 
        approximate_bootstrap_distribution_beta_hat_T = list(B = 501, show_progress = TRUE, bootstrap_type = NULL, 
            reimpute_missing_vals_each_resample = FALSE), approximate_m_out_of_n_bootstrap_distribution_beta_hat_T = list(), 
        approximate_subsampling_distribution_beta_hat_T = list(), approximate_rand_bootstrap_distribution_beta_hat_T = list(), 
        approximate_randomization_distribution_beta_hat_T = list(r = 501, delta = 0, show_progress = TRUE, 
            permutations = NULL), approximate_jackknife_distribution_beta_hat_T = list(unit = "auto")), 
    no_effect_by_estimand = list(conditional = 0), rand_ci_types = "standard", rand_pval_has_alternative = TRUE, 
    rand_pval_has_type = FALSE, rand_pval_types = "standard", response_types = c("continuous", "count", 
    "proportion", "survival", "ordinal"), testing_types = "wald", wald_df_types = "class_default", wald_se_types = "class_default", 
    wald_unavailable = FALSE), InferenceAllSimpleAverageDiff = list(asymp_native = FALSE, bayesian_bootstrap_ci_types = c("percentile", 
"basic", "wald", "studentized", "bootstrap-t", "bca"), bayesian_bootstrap_pval_types = c("percentile", 
"symmetric", "wald", "studentized", "bootstrap-t", "bca"), bootstrap_ci_type_methods = character(0), 
    bootstrap_ci_types = c("percentile", "basic", "studentized", "bootstrap-t", "symmetric-percentile-t", 
    "bca", "prepivoted", "double-bootstrap", "calibrated", "smoothed"), bootstrap_pval_types = c("percentile", 
    "symmetric", "studentized", "bootstrap-t", "bca"), capabilities = c("bayesian_bootstrap", "jackknife", 
    "nonparametric_bootstrap", "randomization_bootstrap", "randomization_bootstrap_ci", "randomization_ci", 
    "randomization_test", "wald"), default_procedure = "wald", default_se_procedure = "wald", delta_shift_by_estimand = list(
        conditional = TRUE), estimands = "conditional", estimate_types = c("raw", "jackknife_bc"), has_log_rank_test = FALSE, 
    jackknife_units = c("observation", "block", "cluster", "pair", "matched_set", "permuted_block", "observation_within_block"
    ), m_out_of_n_ci_types = "basic", m_out_of_n_pval_types = "centered", method_defaults = list(compute_wald_confidence_interval = list(
        alpha = 0.05), compute_wald_two_sided_pval = list(delta = 0), compute_asymp_confidence_interval = list(
        alpha = 0.05), compute_asymp_two_sided_pval = list(delta = 0), compute_bootstrap_confidence_interval = list(
        alpha = 0.05, B = 501, type = NULL, na.rm = TRUE, show_progress = TRUE, min_number_usable_samples = 5L, 
        reimpute_missing_vals_each_resample = FALSE, bootstrap_type = NULL), compute_bootstrap_two_sided_pval = list(
        delta = 0, B = 501, type = NULL, na.rm = FALSE, show_progress = TRUE, min_number_usable_samples = 5L, 
        min_fraction_usable_samples = 0.95, reimpute_missing_vals_each_resample = FALSE, alternative = "two.sided", 
        bootstrap_type = NULL), compute_bayesian_bootstrap_confidence_interval = list(alpha = 0.05, B = 501, 
        type = NULL, na.rm = TRUE, show_progress = TRUE, min_number_usable_samples = 5L, weighting_unit_type = NULL), 
        compute_bayesian_bootstrap_two_sided_pval = list(delta = 0, B = 501, type = NULL, na.rm = FALSE, 
            show_progress = TRUE, min_number_usable_samples = 5L, weighting_unit_type = NULL, min_fraction_usable_samples = 0.95, 
            alternative = "two.sided"), compute_m_out_of_n_bootstrap_confidence_interval = list(alpha = 0.05, 
            B = 501, m = NULL, type = "basic", show_progress = TRUE, min_number_usable_samples = 5L, 
            bootstrap_type = NULL, scaling = "sqrt_n", min_fraction_usable_samples = 0.8, reimpute_missing_vals_each_resample = FALSE), 
        compute_m_out_of_n_bootstrap_two_sided_pval = list(delta = 0, B = 501, m = NULL, type = "centered", 
            show_progress = TRUE, min_number_usable_samples = 5L, bootstrap_type = NULL, scaling = "sqrt_n", 
            min_fraction_usable_samples = 0.8, reimpute_missing_vals_each_resample = FALSE, alternative = "two.sided"), 
        compute_subsampling_confidence_interval = list(alpha = 0.05, B = 501, b = NULL, type = "basic", 
            show_progress = TRUE, min_number_usable_samples = 5L, subsampling_type = NULL, scaling = "sqrt_n", 
            min_fraction_usable_samples = 0.8, reimpute_missing_vals_each_resample = FALSE), compute_subsampling_two_sided_pval = list(
            delta = 0, B = 501, b = NULL, type = "centered", show_progress = TRUE, min_number_usable_samples = 5L, 
            subsampling_type = NULL, scaling = "sqrt_n", min_fraction_usable_samples = 0.8, reimpute_missing_vals_each_resample = FALSE, 
            alternative = "two.sided"), compute_subsampling_sensitivity = list(B = 251, alpha = 0.05, 
            subsampling_type = NULL, scaling = "sqrt_n", show_progress = TRUE, reimpute_missing_vals_each_resample = FALSE), 
        compute_rand_confidence_interval = list(alpha = 0.05, r = 501, pval_epsilon = 0.005, show_progress = TRUE, 
            type = NULL, ci_search_control = NULL), compute_rand_two_sided_pval = list(r = 501, delta = 0, 
            na.rm = TRUE, show_progress = TRUE, permutations = NULL, type = NULL, alternative = "two.sided"), 
        compute_rand_bootstrap_confidence_interval = list(alpha = 0.05, B = 501, pval_epsilon = 0.005, 
            show_progress = TRUE, bootstrap_type = NULL, type = "percentile", reimpute_missing_vals_each_resample = FALSE), 
        compute_rand_bootstrap_two_sided_pval = list(B = 501, delta = 0, na.rm = TRUE, show_progress = TRUE, 
            bootstrap_type = NULL, type = "percentile", min_fraction_usable_samples = 0.95, reimpute_missing_vals_each_resample = FALSE, 
            alternative = "two.sided"), compute_exact_confidence_interval = list(), compute_exact_two_sided_pval_for_treatment_effect = list(), 
        compute_jackknife_std_error = list(unit = "auto"), compute_jackknife_estimate = list(unit = "auto"), 
        compute_jackknife_bias_estimate = list(unit = "auto"), compute_jackknife_wald_confidence_interval = list(
            alpha = 0.05, unit = "auto"), compute_jackknife_wald_two_sided_pval = list(delta = 0, unit = "auto"), 
        approximate_bootstrap_distribution_beta_hat_T = list(B = 501, show_progress = TRUE, bootstrap_type = NULL, 
            reimpute_missing_vals_each_resample = FALSE), approximate_bayesian_bootstrap_distribution_beta_hat_T = list(
            B = 501, show_progress = TRUE, weighting_unit_type = NULL), approximate_m_out_of_n_bootstrap_distribution_beta_hat_T = list(
            B = 501, m = NULL, show_progress = TRUE, bootstrap_type = NULL, scaling = "sqrt_n", reimpute_missing_vals_each_resample = FALSE), 
        approximate_subsampling_distribution_beta_hat_T = list(B = 501, b = NULL, show_progress = TRUE, 
            subsampling_type = NULL, scaling = "sqrt_n", reimpute_missing_vals_each_resample = FALSE), 
        approximate_rand_bootstrap_distribution_beta_hat_T = list(B = 501, delta = 0, show_progress = TRUE, 
            bootstrap_type = NULL, reimpute_missing_vals_each_resample = FALSE), approximate_randomization_distribution_beta_hat_T = list(
            r = 501, delta = 0, show_progress = TRUE, permutations = NULL), approximate_jackknife_distribution_beta_hat_T = list(
            unit = "auto")), no_effect_by_estimand = list(conditional = 0), rand_bootstrap_ci_types = c("percentile", 
    "studentized", "symmetric-percentile-t", "smoothed"), rand_bootstrap_pval_types = c("percentile", 
    "studentized", "symmetric-percentile-t", "smoothed"), rand_ci_types = "standard", rand_pval_has_alternative = TRUE, 
    rand_pval_has_type = TRUE, rand_pval_types = c("standard", "Zhang"), response_types = c("continuous", 
    "incidence", "count", "proportion", "survival", "ordinal"), subsampling_ci_types = "basic", subsampling_pval_types = "centered", 
    testing_types = "wald", wald_df_types = "class_default", wald_se_types = c("class_default", "jackknife"
    ), wald_unavailable = FALSE), InferenceAllSimpleMeanDiffPooledVar = list(asymp_native = FALSE, bayesian_bootstrap_ci_types = c("percentile", 
"basic", "wald", "studentized", "bootstrap-t", "bca"), bayesian_bootstrap_pval_types = c("percentile", 
"symmetric", "wald", "studentized", "bootstrap-t", "bca"), bootstrap_ci_type_methods = character(0), 
    bootstrap_ci_types = c("percentile", "basic", "studentized", "bootstrap-t", "symmetric-percentile-t", 
    "bca", "prepivoted", "double-bootstrap", "calibrated", "smoothed"), bootstrap_pval_types = c("percentile", 
    "symmetric", "studentized", "bootstrap-t", "bca"), capabilities = c("bayesian_bootstrap", "jackknife", 
    "nonparametric_bootstrap", "randomization_bootstrap", "randomization_bootstrap_ci", "randomization_ci", 
    "randomization_test", "wald"), default_procedure = "wald", default_se_procedure = "wald", delta_shift_by_estimand = list(
        conditional = TRUE), estimands = "conditional", estimate_types = c("raw", "jackknife_bc"), has_log_rank_test = FALSE, 
    jackknife_units = c("observation", "block", "cluster", "pair", "matched_set", "permuted_block", "observation_within_block"
    ), m_out_of_n_ci_types = "basic", m_out_of_n_pval_types = "centered", method_defaults = list(compute_wald_confidence_interval = list(
        alpha = 0.05), compute_wald_two_sided_pval = list(delta = 0), compute_asymp_confidence_interval = list(
        alpha = 0.05), compute_asymp_two_sided_pval = list(delta = 0), compute_bootstrap_confidence_interval = list(
        alpha = 0.05, B = 501, type = NULL, na.rm = TRUE, show_progress = TRUE, min_number_usable_samples = 5L, 
        reimpute_missing_vals_each_resample = FALSE, bootstrap_type = NULL), compute_bootstrap_two_sided_pval = list(
        delta = 0, B = 501, type = NULL, na.rm = FALSE, show_progress = TRUE, min_number_usable_samples = 5L, 
        min_fraction_usable_samples = 0.95, reimpute_missing_vals_each_resample = FALSE, alternative = "two.sided", 
        bootstrap_type = NULL), compute_bayesian_bootstrap_confidence_interval = list(alpha = 0.05, B = 501, 
        type = NULL, na.rm = TRUE, show_progress = TRUE, min_number_usable_samples = 5L, weighting_unit_type = NULL), 
        compute_bayesian_bootstrap_two_sided_pval = list(delta = 0, B = 501, type = NULL, na.rm = FALSE, 
            show_progress = TRUE, min_number_usable_samples = 5L, weighting_unit_type = NULL, min_fraction_usable_samples = 0.95, 
            alternative = "two.sided"), compute_m_out_of_n_bootstrap_confidence_interval = list(alpha = 0.05, 
            B = 501, m = NULL, type = "basic", show_progress = TRUE, min_number_usable_samples = 5L, 
            bootstrap_type = NULL, scaling = "sqrt_n", min_fraction_usable_samples = 0.8, reimpute_missing_vals_each_resample = FALSE), 
        compute_m_out_of_n_bootstrap_two_sided_pval = list(delta = 0, B = 501, m = NULL, type = "centered", 
            show_progress = TRUE, min_number_usable_samples = 5L, bootstrap_type = NULL, scaling = "sqrt_n", 
            min_fraction_usable_samples = 0.8, reimpute_missing_vals_each_resample = FALSE, alternative = "two.sided"), 
        compute_subsampling_confidence_interval = list(alpha = 0.05, B = 501, b = NULL, type = "basic", 
            show_progress = TRUE, min_number_usable_samples = 5L, subsampling_type = NULL, scaling = "sqrt_n", 
            min_fraction_usable_samples = 0.8, reimpute_missing_vals_each_resample = FALSE), compute_subsampling_two_sided_pval = list(
            delta = 0, B = 501, b = NULL, type = "centered", show_progress = TRUE, min_number_usable_samples = 5L, 
            subsampling_type = NULL, scaling = "sqrt_n", min_fraction_usable_samples = 0.8, reimpute_missing_vals_each_resample = FALSE, 
            alternative = "two.sided"), compute_subsampling_sensitivity = list(B = 251, alpha = 0.05, 
            subsampling_type = NULL, scaling = "sqrt_n", show_progress = TRUE, reimpute_missing_vals_each_resample = FALSE), 
        compute_rand_confidence_interval = list(alpha = 0.05, r = 501, pval_epsilon = 0.005, show_progress = TRUE, 
            type = NULL, ci_search_control = NULL), compute_rand_two_sided_pval = list(r = 501, delta = 0, 
            na.rm = TRUE, show_progress = TRUE, permutations = NULL, alternative = "two.sided"), compute_rand_bootstrap_confidence_interval = list(
            alpha = 0.05, B = 501, pval_epsilon = 0.005, show_progress = TRUE, bootstrap_type = NULL, 
            type = "percentile", reimpute_missing_vals_each_resample = FALSE), compute_rand_bootstrap_two_sided_pval = list(
            B = 501, delta = 0, na.rm = TRUE, show_progress = TRUE, bootstrap_type = NULL, type = "percentile", 
            min_fraction_usable_samples = 0.95, reimpute_missing_vals_each_resample = FALSE, alternative = "two.sided"), 
        compute_exact_confidence_interval = list(), compute_exact_two_sided_pval_for_treatment_effect = list(), 
        compute_jackknife_std_error = list(unit = "auto"), compute_jackknife_estimate = list(unit = "auto"), 
        compute_jackknife_bias_estimate = list(unit = "auto"), compute_jackknife_wald_confidence_interval = list(
            alpha = 0.05, unit = "auto"), compute_jackknife_wald_two_sided_pval = list(delta = 0, unit = "auto"), 
        approximate_bootstrap_distribution_beta_hat_T = list(B = 501, show_progress = TRUE, bootstrap_type = NULL, 
            reimpute_missing_vals_each_resample = FALSE), approximate_bayesian_bootstrap_distribution_beta_hat_T = list(
            B = 501, show_progress = TRUE, weighting_unit_type = NULL), approximate_m_out_of_n_bootstrap_distribution_beta_hat_T = list(
            B = 501, m = NULL, show_progress = TRUE, bootstrap_type = NULL, scaling = "sqrt_n", reimpute_missing_vals_each_resample = FALSE), 
        approximate_subsampling_distribution_beta_hat_T = list(B = 501, b = NULL, show_progress = TRUE, 
            subsampling_type = NULL, scaling = "sqrt_n", reimpute_missing_vals_each_resample = FALSE), 
        approximate_rand_bootstrap_distribution_beta_hat_T = list(B = 501, delta = 0, show_progress = TRUE, 
            bootstrap_type = NULL, reimpute_missing_vals_each_resample = FALSE), approximate_randomization_distribution_beta_hat_T = list(
            r = 501, delta = 0, show_progress = TRUE, permutations = NULL), approximate_jackknife_distribution_beta_hat_T = list(
            unit = "auto")), no_effect_by_estimand = list(conditional = 0), rand_bootstrap_ci_types = c("percentile", 
    "studentized", "symmetric-percentile-t", "smoothed"), rand_bootstrap_pval_types = c("percentile", 
    "studentized", "symmetric-percentile-t", "smoothed"), rand_ci_types = "standard", rand_pval_has_alternative = TRUE, 
    rand_pval_has_type = FALSE, rand_pval_types = "standard", response_types = c("continuous", "incidence", 
    "count", "proportion", "survival", "ordinal"), subsampling_ci_types = "basic", subsampling_pval_types = "centered", 
    testing_types = "wald", wald_df_types = "class_default", wald_se_types = c("class_default", "jackknife"
    ), wald_unavailable = FALSE), InferenceAllSimpleWilcox = list(asymp_native = FALSE, bootstrap_ci_type_methods = character(0), 
    bootstrap_ci_types = c("percentile", "basic", "studentized", "bootstrap-t", "symmetric-percentile-t", 
    "bca", "prepivoted", "double-bootstrap", "calibrated", "smoothed"), bootstrap_pval_types = c("percentile", 
    "symmetric", "studentized", "bootstrap-t", "bca"), capabilities = c("nonparametric_bootstrap", "randomization_bootstrap", 
    "randomization_bootstrap_ci", "randomization_ci", "randomization_test", "wald"), default_procedure = "wald", 
    default_se_procedure = "wald", delta_shift_by_estimand = list(conditional = TRUE), estimands = "conditional", 
    estimate_types = "raw", has_log_rank_test = FALSE, m_out_of_n_ci_types = "basic", m_out_of_n_pval_types = "centered", 
    method_defaults = list(compute_wald_confidence_interval = list(alpha = 0.05), compute_wald_two_sided_pval = list(
        delta = 0), compute_asymp_confidence_interval = list(alpha = 0.05), compute_asymp_two_sided_pval = list(
        delta = 0), compute_bootstrap_confidence_interval = list(alpha = 0.05, B = 501, type = NULL, 
        na.rm = TRUE, show_progress = TRUE, min_number_usable_samples = 5L, reimpute_missing_vals_each_resample = FALSE, 
        bootstrap_type = NULL), compute_bootstrap_two_sided_pval = list(delta = 0, B = 501, type = NULL, 
        na.rm = FALSE, show_progress = TRUE, min_number_usable_samples = 5L, min_fraction_usable_samples = 0.95, 
        reimpute_missing_vals_each_resample = FALSE, alternative = "two.sided", bootstrap_type = NULL), 
        compute_m_out_of_n_bootstrap_confidence_interval = list(alpha = 0.05, B = 501, m = NULL, type = "basic", 
            show_progress = TRUE, min_number_usable_samples = 5L, bootstrap_type = NULL, scaling = "sqrt_n", 
            min_fraction_usable_samples = 0.8, reimpute_missing_vals_each_resample = FALSE), compute_m_out_of_n_bootstrap_two_sided_pval = list(
            delta = 0, B = 501, m = NULL, type = "centered", show_progress = TRUE, min_number_usable_samples = 5L, 
            bootstrap_type = NULL, scaling = "sqrt_n", min_fraction_usable_samples = 0.8, reimpute_missing_vals_each_resample = FALSE, 
            alternative = "two.sided"), compute_subsampling_confidence_interval = list(alpha = 0.05, 
            B = 501, b = NULL, type = "basic", show_progress = TRUE, min_number_usable_samples = 5L, 
            subsampling_type = NULL, scaling = "sqrt_n", min_fraction_usable_samples = 0.8, reimpute_missing_vals_each_resample = FALSE), 
        compute_subsampling_two_sided_pval = list(delta = 0, B = 501, b = NULL, type = "centered", show_progress = TRUE, 
            min_number_usable_samples = 5L, subsampling_type = NULL, scaling = "sqrt_n", min_fraction_usable_samples = 0.8, 
            reimpute_missing_vals_each_resample = FALSE, alternative = "two.sided"), compute_subsampling_sensitivity = list(
            B = 251, alpha = 0.05, subsampling_type = NULL, scaling = "sqrt_n", show_progress = TRUE, 
            reimpute_missing_vals_each_resample = FALSE), compute_rand_confidence_interval = list(alpha = 0.05, 
            r = 501, pval_epsilon = 0.005, show_progress = TRUE, type = NULL, ci_search_control = NULL), 
        compute_rand_two_sided_pval = list(r = 501, delta = 0, na.rm = TRUE, show_progress = TRUE, permutations = NULL, 
            alternative = "two.sided"), compute_rand_bootstrap_confidence_interval = list(alpha = 0.05, 
            B = 501, pval_epsilon = 0.005, show_progress = TRUE, bootstrap_type = NULL, type = "percentile", 
            reimpute_missing_vals_each_resample = FALSE), compute_rand_bootstrap_two_sided_pval = list(
            B = 501, delta = 0, na.rm = TRUE, show_progress = TRUE, bootstrap_type = NULL, type = "percentile", 
            min_fraction_usable_samples = 0.95, reimpute_missing_vals_each_resample = FALSE, alternative = "two.sided"), 
        compute_exact_confidence_interval = list(), compute_exact_two_sided_pval_for_treatment_effect = list(), 
        compute_jackknife_std_error = list(unit = "auto"), compute_jackknife_estimate = list(unit = "auto"), 
        compute_jackknife_bias_estimate = list(unit = "auto"), compute_jackknife_wald_confidence_interval = list(
            alpha = 0.05, unit = "auto"), compute_jackknife_wald_two_sided_pval = list(delta = 0, unit = "auto"), 
        approximate_bootstrap_distribution_beta_hat_T = list(B = 501, show_progress = TRUE, bootstrap_type = NULL, 
            reimpute_missing_vals_each_resample = FALSE), approximate_m_out_of_n_bootstrap_distribution_beta_hat_T = list(
            B = 501, m = NULL, show_progress = TRUE, bootstrap_type = NULL, scaling = "sqrt_n", reimpute_missing_vals_each_resample = FALSE), 
        approximate_subsampling_distribution_beta_hat_T = list(B = 501, b = NULL, show_progress = TRUE, 
            subsampling_type = NULL, scaling = "sqrt_n", reimpute_missing_vals_each_resample = FALSE), 
        approximate_rand_bootstrap_distribution_beta_hat_T = list(B = 501, delta = 0, show_progress = TRUE, 
            bootstrap_type = NULL, reimpute_missing_vals_each_resample = FALSE), approximate_randomization_distribution_beta_hat_T = list(
            r = 501, delta = 0, show_progress = TRUE, permutations = NULL), approximate_jackknife_distribution_beta_hat_T = list(
            unit = "auto")), no_effect_by_estimand = list(conditional = 0), rand_bootstrap_ci_types = c("percentile", 
    "studentized", "symmetric-percentile-t", "smoothed"), rand_bootstrap_pval_types = c("percentile", 
    "studentized", "symmetric-percentile-t", "smoothed"), rand_ci_types = "standard", rand_pval_has_alternative = TRUE, 
    rand_pval_has_type = FALSE, rand_pval_types = "standard", response_types = c("continuous", "count", 
    "proportion", "survival", "ordinal"), subsampling_ci_types = "basic", subsampling_pval_types = "centered", 
    testing_types = "wald", wald_df_types = "class_default", wald_se_types = "class_default", wald_unavailable = FALSE), 
    InferenceBaiAdjustedTKK14 = list(asymp_native = FALSE, bayesian_bootstrap_ci_types = c("percentile", 
    "basic", "wald", "studentized", "bootstrap-t", "bca"), bayesian_bootstrap_pval_types = c("percentile", 
    "symmetric", "wald", "studentized", "bootstrap-t", "bca"), bootstrap_ci_type_methods = character(0), 
        capabilities = c("jackknife", "kk_compound", "kk_passthrough", "randomization_ci", "randomization_test", 
        "wald"), default_procedure = "wald", default_se_procedure = "wald", delta_shift_by_estimand = list(
            conditional = TRUE), estimands = "conditional", estimate_types = c("raw", "jackknife_bc"), 
        has_log_rank_test = FALSE, jackknife_units = c("observation", "block", "cluster", "pair", "matched_set", 
        "permuted_block", "observation_within_block"), method_defaults = list(compute_wald_confidence_interval = list(
            alpha = 0.05), compute_wald_two_sided_pval = list(delta = 0), compute_asymp_confidence_interval = list(
            alpha = 0.05), compute_asymp_two_sided_pval = list(delta = 0), compute_bootstrap_confidence_interval = list(), 
            compute_bootstrap_two_sided_pval = list(), compute_bayesian_bootstrap_confidence_interval = list(
                alpha = 0.05, B = 501, type = NULL, na.rm = TRUE, show_progress = TRUE, min_number_usable_samples = 5L, 
                weighting_unit_type = NULL), compute_bayesian_bootstrap_two_sided_pval = list(delta = 0, 
                B = 501, type = NULL, na.rm = FALSE, show_progress = TRUE, min_number_usable_samples = 5L, 
                weighting_unit_type = NULL, min_fraction_usable_samples = 0.95, alternative = "two.sided"), 
            compute_m_out_of_n_bootstrap_confidence_interval = list(), compute_m_out_of_n_bootstrap_two_sided_pval = list(), 
            compute_subsampling_confidence_interval = list(), compute_subsampling_two_sided_pval = list(), 
            compute_subsampling_sensitivity = list(), compute_rand_confidence_interval = list(alpha = 0.05, 
                r = 501, pval_epsilon = 0.005, show_progress = TRUE, type = NULL, ci_search_control = NULL), 
            compute_rand_two_sided_pval = list(r = 501, delta = 0, na.rm = TRUE, show_progress = TRUE, 
                permutations = NULL, alternative = "two.sided"), compute_rand_bootstrap_confidence_interval = list(), 
            compute_rand_bootstrap_two_sided_pval = list(), compute_exact_confidence_interval = list(), 
            compute_exact_two_sided_pval_for_treatment_effect = list(), compute_jackknife_std_error = list(
                unit = "auto"), compute_jackknife_estimate = list(unit = "auto"), compute_jackknife_bias_estimate = list(
                unit = "auto"), compute_jackknife_wald_confidence_interval = list(alpha = 0.05, unit = "auto"), 
            compute_jackknife_wald_two_sided_pval = list(delta = 0, unit = "auto"), approximate_bootstrap_distribution_beta_hat_T = list(
                B = 501, show_progress = TRUE, bootstrap_type = NULL, reimpute_missing_vals_each_resample = FALSE), 
            approximate_bayesian_bootstrap_distribution_beta_hat_T = list(B = 501, show_progress = TRUE, 
                weighting_unit_type = NULL), approximate_m_out_of_n_bootstrap_distribution_beta_hat_T = list(), 
            approximate_subsampling_distribution_beta_hat_T = list(), approximate_rand_bootstrap_distribution_beta_hat_T = list(), 
            approximate_randomization_distribution_beta_hat_T = list(r = 501, delta = 0, show_progress = TRUE, 
                permutations = NULL), approximate_jackknife_distribution_beta_hat_T = list(unit = "auto")), 
        no_effect_by_estimand = list(conditional = 0), rand_ci_types = "standard", rand_pval_has_alternative = TRUE, 
        rand_pval_has_type = FALSE, rand_pval_types = "standard", response_types = "continuous", testing_types = "wald", 
        wald_df_types = "class_default", wald_se_types = c("class_default", "jackknife"), wald_unavailable = FALSE), 
    InferenceBaiAdjustedTKK21 = list(asymp_native = FALSE, bayesian_bootstrap_ci_types = c("percentile", 
    "basic", "wald", "studentized", "bootstrap-t", "bca"), bayesian_bootstrap_pval_types = c("percentile", 
    "symmetric", "wald", "studentized", "bootstrap-t", "bca"), bootstrap_ci_type_methods = character(0), 
        capabilities = c("jackknife", "kk_compound", "kk_passthrough", "randomization_ci", "randomization_test", 
        "wald"), default_procedure = "wald", default_se_procedure = "wald", delta_shift_by_estimand = list(
            conditional = TRUE), estimands = "conditional", estimate_types = c("raw", "jackknife_bc"), 
        has_log_rank_test = FALSE, jackknife_units = c("observation", "block", "cluster", "pair", "matched_set", 
        "permuted_block", "observation_within_block"), method_defaults = list(compute_wald_confidence_interval = list(
            alpha = 0.05), compute_wald_two_sided_pval = list(delta = 0), compute_asymp_confidence_interval = list(
            alpha = 0.05), compute_asymp_two_sided_pval = list(delta = 0), compute_bootstrap_confidence_interval = list(), 
            compute_bootstrap_two_sided_pval = list(), compute_bayesian_bootstrap_confidence_interval = list(
                alpha = 0.05, B = 501, type = NULL, na.rm = TRUE, show_progress = TRUE, min_number_usable_samples = 5L, 
                weighting_unit_type = NULL), compute_bayesian_bootstrap_two_sided_pval = list(delta = 0, 
                B = 501, type = NULL, na.rm = FALSE, show_progress = TRUE, min_number_usable_samples = 5L, 
                weighting_unit_type = NULL, min_fraction_usable_samples = 0.95, alternative = "two.sided"), 
            compute_m_out_of_n_bootstrap_confidence_interval = list(), compute_m_out_of_n_bootstrap_two_sided_pval = list(), 
            compute_subsampling_confidence_interval = list(), compute_subsampling_two_sided_pval = list(), 
            compute_subsampling_sensitivity = list(), compute_rand_confidence_interval = list(alpha = 0.05, 
                r = 501, pval_epsilon = 0.005, show_progress = TRUE, type = NULL, ci_search_control = NULL), 
            compute_rand_two_sided_pval = list(r = 501, delta = 0, na.rm = TRUE, show_progress = TRUE, 
                permutations = NULL, alternative = "two.sided"), compute_rand_bootstrap_confidence_interval = list(), 
            compute_rand_bootstrap_two_sided_pval = list(), compute_exact_confidence_interval = list(), 
            compute_exact_two_sided_pval_for_treatment_effect = list(), compute_jackknife_std_error = list(
                unit = "auto"), compute_jackknife_estimate = list(unit = "auto"), compute_jackknife_bias_estimate = list(
                unit = "auto"), compute_jackknife_wald_confidence_interval = list(alpha = 0.05, unit = "auto"), 
            compute_jackknife_wald_two_sided_pval = list(delta = 0, unit = "auto"), approximate_bootstrap_distribution_beta_hat_T = list(
                B = 501, show_progress = TRUE, bootstrap_type = NULL, reimpute_missing_vals_each_resample = FALSE), 
            approximate_bayesian_bootstrap_distribution_beta_hat_T = list(B = 501, show_progress = TRUE, 
                weighting_unit_type = NULL), approximate_m_out_of_n_bootstrap_distribution_beta_hat_T = list(), 
            approximate_subsampling_distribution_beta_hat_T = list(), approximate_rand_bootstrap_distribution_beta_hat_T = list(), 
            approximate_randomization_distribution_beta_hat_T = list(r = 501, delta = 0, show_progress = TRUE, 
                permutations = NULL), approximate_jackknife_distribution_beta_hat_T = list(unit = "auto")), 
        no_effect_by_estimand = list(conditional = 0), rand_ci_types = "standard", rand_pval_has_alternative = TRUE, 
        rand_pval_has_type = FALSE, rand_pval_types = "standard", response_types = "continuous", testing_types = "wald", 
        wald_df_types = "class_default", wald_se_types = c("class_default", "jackknife"), wald_unavailable = FALSE), 
    InferenceContinKKGLMM = list(asymp_native = FALSE, bayesian_bootstrap_ci_types = c("percentile", 
    "basic", "wald", "studentized", "bootstrap-t", "bca"), bayesian_bootstrap_pval_types = c("percentile", 
    "symmetric", "wald", "studentized", "bootstrap-t", "bca"), bootstrap_ci_type_methods = character(0), 
        capabilities = c("bartlett_approximation", "bayesian_bootstrap", "jackknife", "kk_glmm", "likelihood_tests", 
        "parametric_likelihood_bootstrap", "randomization_ci", "randomization_test", "wald"), default_procedure = "wald", 
        default_se_procedure = "wald", delta_shift_by_estimand = list(conditional = TRUE), estimands = "conditional", 
        estimate_types = c("raw", "param_bootstrap", "jackknife_bc"), has_log_rank_test = FALSE, information = c("auto", 
        "observed"), jackknife_units = c("observation", "block", "cluster", "pair", "matched_set", "permuted_block", 
        "observation_within_block"), likelihood_test_variance_default = "model", likelihood_test_variances = "model", 
        method_defaults = list(compute_wald_confidence_interval = list(alpha = 0.05), compute_wald_two_sided_pval = list(
            delta = 0), compute_asymp_confidence_interval = list(alpha = 0.05), compute_asymp_two_sided_pval = list(
            delta = 0), compute_bootstrap_confidence_interval = list(), compute_bootstrap_two_sided_pval = list(), 
            compute_bayesian_bootstrap_confidence_interval = list(alpha = 0.05, B = 501, type = NULL, 
                na.rm = TRUE, show_progress = TRUE, min_number_usable_samples = 5L, weighting_unit_type = NULL), 
            compute_bayesian_bootstrap_two_sided_pval = list(delta = 0, B = 501, type = NULL, na.rm = FALSE, 
                show_progress = TRUE, min_number_usable_samples = 5L, weighting_unit_type = NULL, min_fraction_usable_samples = 0.95, 
                alternative = "two.sided"), compute_m_out_of_n_bootstrap_confidence_interval = list(), 
            compute_m_out_of_n_bootstrap_two_sided_pval = list(), compute_subsampling_confidence_interval = list(), 
            compute_subsampling_two_sided_pval = list(), compute_subsampling_sensitivity = list(), compute_rand_confidence_interval = list(
                alpha = 0.05, r = 501, pval_epsilon = 0.005, show_progress = TRUE, type = NULL, ci_search_control = NULL), 
            compute_rand_two_sided_pval = list(r = 501, delta = 0, na.rm = TRUE, show_progress = TRUE, 
                permutations = NULL, alternative = "two.sided"), compute_rand_bootstrap_confidence_interval = list(), 
            compute_rand_bootstrap_two_sided_pval = list(), compute_exact_confidence_interval = list(), 
            compute_exact_two_sided_pval_for_treatment_effect = list(), compute_lik_ratio_bootstrap_confidence_interval = list(
                alpha = 0.05, B = 199, show_progress = FALSE, min_number_usable_samples = 5L, max_attempts_per_replicate = 2L), 
            compute_lik_ratio_bootstrap_two_sided_pval = list(delta = 0, B = 199, show_progress = FALSE, 
                min_number_usable_samples = 5L, max_attempts_per_replicate = 2L), compute_param_bootstrap_confidence_interval = list(
                alpha = 0.05, B = 199, show_progress = FALSE, min_number_usable_samples = 5L, max_attempts_per_replicate = 2L), 
            compute_param_bootstrap_pval = list(delta = "<required>", B = 199, show_progress = FALSE, 
                min_number_usable_samples = 5L, max_attempts_per_replicate = 2L), compute_param_bootstrap_estimate = list(
                B = 199, show_progress = FALSE, min_number_usable_samples = 5L, max_attempts_per_replicate = 2L), 
            compute_lik_ratio_bartlett_confidence_interval = list(alpha = 0.05, B = 99), compute_lik_ratio_bartlett_two_sided_pval = list(
                delta = 0, B = 99), compute_lik_ratio_bartlett_approx_confidence_interval = list(alpha = 0.05, 
                B = 99), compute_lik_ratio_bartlett_approx_two_sided_pval = list(delta = 0, B = 99), 
            compute_jackknife_std_error = list(unit = "auto"), compute_jackknife_estimate = list(unit = "auto"), 
            compute_jackknife_bias_estimate = list(unit = "auto"), compute_jackknife_wald_confidence_interval = list(
                alpha = 0.05, unit = "auto"), compute_jackknife_wald_two_sided_pval = list(delta = 0, 
                unit = "auto"), approximate_bootstrap_distribution_beta_hat_T = list(), approximate_bayesian_bootstrap_distribution_beta_hat_T = list(
                B = 501, show_progress = TRUE, weighting_unit_type = NULL), approximate_m_out_of_n_bootstrap_distribution_beta_hat_T = list(), 
            approximate_subsampling_distribution_beta_hat_T = list(), approximate_rand_bootstrap_distribution_beta_hat_T = list(), 
            approximate_randomization_distribution_beta_hat_T = list(r = 501, delta = 0, show_progress = TRUE, 
                permutations = NULL), approximate_jackknife_distribution_beta_hat_T = list(unit = "auto")), 
        no_effect_by_estimand = list(conditional = 0), rand_ci_types = "standard", rand_pval_has_alternative = TRUE, 
        rand_pval_has_type = FALSE, rand_pval_types = "standard", response_types = "continuous", testing_types = c("wald", 
        "score", "gradient", "lik_ratio", "lik_ratio_bartlett_approx"), wald_df_types = "class_default", 
        wald_se_types = c("class_default", "jackknife"), wald_unavailable = FALSE), InferenceContinKKOLSIVWC = list(
        asymp_native = FALSE, bayesian_bootstrap_ci_types = c("percentile", "basic", "wald", "studentized", 
        "bootstrap-t", "bca"), bayesian_bootstrap_pval_types = c("percentile", "symmetric", "wald", "studentized", 
        "bootstrap-t", "bca"), bootstrap_ci_type_methods = character(0), capabilities = c("bayesian_bootstrap", 
        "jackknife", "kk_compound", "kk_passthrough", "randomization_ci", "randomization_test", "wald"
        ), default_procedure = "wald", default_se_procedure = "wald", delta_shift_by_estimand = list(
            conditional = TRUE), estimands = "conditional", estimate_types = c("raw", "jackknife_bc"), 
        has_log_rank_test = FALSE, jackknife_units = c("observation", "block", "cluster", "pair", "matched_set", 
        "permuted_block", "observation_within_block"), method_defaults = list(compute_wald_confidence_interval = list(
            alpha = 0.05), compute_wald_two_sided_pval = list(delta = 0), compute_asymp_confidence_interval = list(
            alpha = 0.05), compute_asymp_two_sided_pval = list(delta = 0), compute_bootstrap_confidence_interval = list(), 
            compute_bootstrap_two_sided_pval = list(), compute_bayesian_bootstrap_confidence_interval = list(
                alpha = 0.05, B = 501, type = NULL, na.rm = TRUE, show_progress = TRUE, min_number_usable_samples = 5L, 
                weighting_unit_type = NULL), compute_bayesian_bootstrap_two_sided_pval = list(delta = 0, 
                B = 501, type = NULL, na.rm = FALSE, show_progress = TRUE, min_number_usable_samples = 5L, 
                weighting_unit_type = NULL, min_fraction_usable_samples = 0.95, alternative = "two.sided"), 
            compute_m_out_of_n_bootstrap_confidence_interval = list(), compute_m_out_of_n_bootstrap_two_sided_pval = list(), 
            compute_subsampling_confidence_interval = list(), compute_subsampling_two_sided_pval = list(), 
            compute_subsampling_sensitivity = list(), compute_rand_confidence_interval = list(alpha = 0.05, 
                r = 501, pval_epsilon = 0.005, show_progress = TRUE, type = NULL, ci_search_control = NULL), 
            compute_rand_two_sided_pval = list(r = 501, delta = 0, na.rm = TRUE, show_progress = TRUE, 
                permutations = NULL, alternative = "two.sided"), compute_rand_bootstrap_confidence_interval = list(), 
            compute_rand_bootstrap_two_sided_pval = list(), compute_exact_confidence_interval = list(), 
            compute_exact_two_sided_pval_for_treatment_effect = list(), compute_jackknife_std_error = list(
                unit = "auto"), compute_jackknife_estimate = list(unit = "auto"), compute_jackknife_bias_estimate = list(
                unit = "auto"), compute_jackknife_wald_confidence_interval = list(alpha = 0.05, unit = "auto"), 
            compute_jackknife_wald_two_sided_pval = list(delta = 0, unit = "auto"), approximate_bootstrap_distribution_beta_hat_T = list(
                B = 501, show_progress = TRUE, bootstrap_type = NULL, reimpute_missing_vals_each_resample = FALSE), 
            approximate_bayesian_bootstrap_distribution_beta_hat_T = list(B = 501, show_progress = TRUE, 
                weighting_unit_type = NULL), approximate_m_out_of_n_bootstrap_distribution_beta_hat_T = list(), 
            approximate_subsampling_distribution_beta_hat_T = list(), approximate_rand_bootstrap_distribution_beta_hat_T = list(), 
            approximate_randomization_distribution_beta_hat_T = list(r = 501, delta = 0, show_progress = TRUE, 
                permutations = NULL), approximate_jackknife_distribution_beta_hat_T = list(unit = "auto")), 
        no_effect_by_estimand = list(conditional = 0), rand_ci_types = "standard", rand_pval_has_alternative = TRUE, 
        rand_pval_has_type = FALSE, rand_pval_types = "standard", response_types = "continuous", testing_types = "wald", 
        wald_df_types = "class_default", wald_se_types = c("class_default", "jackknife"), wald_unavailable = FALSE), 
    InferenceContinKKOLSOneLik = list(asymp_native = FALSE, bayesian_bootstrap_ci_types = c("percentile", 
    "basic", "wald", "studentized", "bootstrap-t", "bca"), bayesian_bootstrap_pval_types = c("percentile", 
    "symmetric", "wald", "studentized", "bootstrap-t", "bca"), bootstrap_ci_type_methods = character(0), 
        capabilities = c("bartlett_approximation", "bayesian_bootstrap", "jackknife", "kk_compound", 
        "kk_passthrough", "likelihood_tests", "parametric_likelihood_bootstrap", "randomization_ci", 
        "randomization_test", "wald"), default_procedure = "wald", default_se_procedure = "wald", delta_shift_by_estimand = list(
            conditional = TRUE), estimands = "conditional", estimate_types = c("raw", "param_bootstrap", 
        "jackknife_bc"), has_log_rank_test = FALSE, information = c("auto", "observed"), jackknife_units = c("observation", 
        "block", "cluster", "pair", "matched_set", "permuted_block", "observation_within_block"), likelihood_test_variance_default = "model", 
        likelihood_test_variances = "model", method_defaults = list(compute_wald_confidence_interval = list(
            alpha = 0.05), compute_wald_two_sided_pval = list(delta = 0), compute_asymp_confidence_interval = list(
            alpha = 0.05), compute_asymp_two_sided_pval = list(delta = 0), compute_bootstrap_confidence_interval = list(), 
            compute_bootstrap_two_sided_pval = list(), compute_bayesian_bootstrap_confidence_interval = list(
                alpha = 0.05, B = 501, type = NULL, na.rm = TRUE, show_progress = TRUE, min_number_usable_samples = 5L, 
                weighting_unit_type = NULL), compute_bayesian_bootstrap_two_sided_pval = list(delta = 0, 
                B = 501, type = NULL, na.rm = FALSE, show_progress = TRUE, min_number_usable_samples = 5L, 
                weighting_unit_type = NULL, min_fraction_usable_samples = 0.95, alternative = "two.sided"), 
            compute_m_out_of_n_bootstrap_confidence_interval = list(), compute_m_out_of_n_bootstrap_two_sided_pval = list(), 
            compute_subsampling_confidence_interval = list(), compute_subsampling_two_sided_pval = list(), 
            compute_subsampling_sensitivity = list(), compute_rand_confidence_interval = list(alpha = 0.05, 
                r = 501, pval_epsilon = 0.005, show_progress = TRUE, type = NULL, ci_search_control = NULL), 
            compute_rand_two_sided_pval = list(r = 501, delta = 0, na.rm = TRUE, show_progress = TRUE, 
                permutations = NULL, alternative = "two.sided"), compute_rand_bootstrap_confidence_interval = list(), 
            compute_rand_bootstrap_two_sided_pval = list(), compute_exact_confidence_interval = list(), 
            compute_exact_two_sided_pval_for_treatment_effect = list(), compute_lik_ratio_bootstrap_confidence_interval = list(
                alpha = 0.05, B = 199, show_progress = FALSE, min_number_usable_samples = 5L, max_attempts_per_replicate = 2L), 
            compute_lik_ratio_bootstrap_two_sided_pval = list(delta = 0, B = 199, show_progress = FALSE, 
                min_number_usable_samples = 5L, max_attempts_per_replicate = 2L), compute_param_bootstrap_confidence_interval = list(
                alpha = 0.05, B = 199, show_progress = FALSE, min_number_usable_samples = 5L, max_attempts_per_replicate = 2L), 
            compute_param_bootstrap_pval = list(delta = "<required>", B = 199, show_progress = FALSE, 
                min_number_usable_samples = 5L, max_attempts_per_replicate = 2L), compute_param_bootstrap_estimate = list(
                B = 199, show_progress = FALSE, min_number_usable_samples = 5L, max_attempts_per_replicate = 2L), 
            compute_lik_ratio_bartlett_confidence_interval = list(alpha = 0.05, B = 99), compute_lik_ratio_bartlett_two_sided_pval = list(
                delta = 0, B = 99), compute_lik_ratio_bartlett_approx_confidence_interval = list(alpha = 0.05, 
                B = 99), compute_lik_ratio_bartlett_approx_two_sided_pval = list(delta = 0, B = 99), 
            compute_jackknife_std_error = list(unit = "auto"), compute_jackknife_estimate = list(unit = "auto"), 
            compute_jackknife_bias_estimate = list(unit = "auto"), compute_jackknife_wald_confidence_interval = list(
                alpha = 0.05, unit = "auto"), compute_jackknife_wald_two_sided_pval = list(delta = 0, 
                unit = "auto"), approximate_bootstrap_distribution_beta_hat_T = list(B = 501, show_progress = TRUE, 
                bootstrap_type = NULL, reimpute_missing_vals_each_resample = FALSE), approximate_bayesian_bootstrap_distribution_beta_hat_T = list(
                B = 501, show_progress = TRUE, weighting_unit_type = NULL), approximate_m_out_of_n_bootstrap_distribution_beta_hat_T = list(), 
            approximate_subsampling_distribution_beta_hat_T = list(), approximate_rand_bootstrap_distribution_beta_hat_T = list(), 
            approximate_randomization_distribution_beta_hat_T = list(r = 501, delta = 0, show_progress = TRUE, 
                permutations = NULL), approximate_jackknife_distribution_beta_hat_T = list(unit = "auto")), 
        no_effect_by_estimand = list(conditional = 0), rand_ci_types = "standard", rand_pval_has_alternative = TRUE, 
        rand_pval_has_type = FALSE, rand_pval_types = "standard", response_types = "continuous", testing_types = c("wald", 
        "score", "gradient", "lik_ratio", "lik_ratio_bartlett_approx", "lik_ratio_bartlett_exact"), wald_df_types = "class_default", 
        wald_se_types = c("class_default", "jackknife"), wald_unavailable = FALSE), InferenceContinKKQuantileRegrIVWC = list(
        asymp_native = FALSE, bayesian_bootstrap_ci_types = c("percentile", "basic", "wald", "studentized", 
        "bootstrap-t", "bca"), bayesian_bootstrap_pval_types = c("percentile", "symmetric", "wald", "studentized", 
        "bootstrap-t", "bca"), bootstrap_ci_type_methods = character(0), capabilities = c("bayesian_bootstrap", 
        "kk_compound", "kk_passthrough", "kk_quantile_regr_ivwc", "quantile_randomization_ci", "randomization_ci", 
        "randomization_test", "wald"), default_procedure = "wald", default_se_procedure = "wald", delta_shift_by_estimand = list(
            conditional = TRUE), estimands = "conditional", estimate_types = "raw", has_log_rank_test = FALSE, 
        method_defaults = list(compute_wald_confidence_interval = list(alpha = 0.05), compute_wald_two_sided_pval = list(
            delta = 0), compute_asymp_confidence_interval = list(alpha = 0.05), compute_asymp_two_sided_pval = list(
            delta = 0), compute_bootstrap_confidence_interval = list(), compute_bootstrap_two_sided_pval = list(), 
            compute_bayesian_bootstrap_confidence_interval = list(alpha = 0.05, B = 501, type = NULL, 
                na.rm = TRUE, show_progress = TRUE, min_number_usable_samples = 5L, weighting_unit_type = NULL), 
            compute_bayesian_bootstrap_two_sided_pval = list(delta = 0, B = 501, type = NULL, na.rm = FALSE, 
                show_progress = TRUE, min_number_usable_samples = 5L, weighting_unit_type = NULL, min_fraction_usable_samples = 0.95, 
                alternative = "two.sided"), compute_m_out_of_n_bootstrap_confidence_interval = list(), 
            compute_m_out_of_n_bootstrap_two_sided_pval = list(), compute_subsampling_confidence_interval = list(), 
            compute_subsampling_two_sided_pval = list(), compute_subsampling_sensitivity = list(), compute_rand_confidence_interval = list(
                alpha = 0.05, r = 501, pval_epsilon = 1e-06, show_progress = TRUE, ci_search_control = NULL), 
            compute_rand_two_sided_pval = list(r = 501, delta = 0, na.rm = TRUE, show_progress = TRUE, 
                permutations = NULL, alternative = "two.sided"), compute_rand_bootstrap_confidence_interval = list(), 
            compute_rand_bootstrap_two_sided_pval = list(), compute_exact_confidence_interval = list(), 
            compute_exact_two_sided_pval_for_treatment_effect = list(), approximate_bootstrap_distribution_beta_hat_T = list(
                B = 501, show_progress = TRUE, bootstrap_type = NULL, reimpute_missing_vals_each_resample = FALSE), 
            approximate_bayesian_bootstrap_distribution_beta_hat_T = list(B = 501, show_progress = TRUE, 
                weighting_unit_type = NULL), approximate_m_out_of_n_bootstrap_distribution_beta_hat_T = list(), 
            approximate_subsampling_distribution_beta_hat_T = list(), approximate_rand_bootstrap_distribution_beta_hat_T = list(), 
            approximate_randomization_distribution_beta_hat_T = list(r = 501, delta = 0, show_progress = TRUE, 
                permutations = NULL)), no_effect_by_estimand = list(conditional = 0), rand_ci_types = "standard", 
        rand_pval_has_alternative = TRUE, rand_pval_has_type = FALSE, rand_pval_types = "standard", response_types = "continuous", 
        testing_types = "wald", wald_df_types = "class_default", wald_se_types = "class_default", wald_unavailable = FALSE), 
    InferenceContinKKQuantileRegrOneLik = list(asymp_native = FALSE, bayesian_bootstrap_ci_types = c("percentile", 
    "basic", "wald", "studentized", "bootstrap-t", "bca"), bayesian_bootstrap_pval_types = c("percentile", 
    "symmetric", "wald", "studentized", "bootstrap-t", "bca"), bootstrap_ci_type_methods = character(0), 
        capabilities = c("bayesian_bootstrap", "kk_compound", "kk_passthrough", "randomization_ci", "randomization_test", 
        "wald"), default_procedure = "wald", default_se_procedure = "wald", delta_shift_by_estimand = list(
            conditional = TRUE), estimands = "conditional", estimate_types = "raw", has_log_rank_test = FALSE, 
        method_defaults = list(compute_wald_confidence_interval = list(alpha = 0.05), compute_wald_two_sided_pval = list(
            delta = 0), compute_asymp_confidence_interval = list(alpha = 0.05), compute_asymp_two_sided_pval = list(
            delta = 0), compute_bootstrap_confidence_interval = list(), compute_bootstrap_two_sided_pval = list(), 
            compute_bayesian_bootstrap_confidence_interval = list(alpha = 0.05, B = 501, type = NULL, 
                na.rm = TRUE, show_progress = TRUE, min_number_usable_samples = 5L, weighting_unit_type = NULL), 
            compute_bayesian_bootstrap_two_sided_pval = list(delta = 0, B = 501, type = NULL, na.rm = FALSE, 
                show_progress = TRUE, min_number_usable_samples = 5L, weighting_unit_type = NULL, min_fraction_usable_samples = 0.95, 
                alternative = "two.sided"), compute_m_out_of_n_bootstrap_confidence_interval = list(), 
            compute_m_out_of_n_bootstrap_two_sided_pval = list(), compute_subsampling_confidence_interval = list(), 
            compute_subsampling_two_sided_pval = list(), compute_subsampling_sensitivity = list(), compute_rand_confidence_interval = list(
                alpha = 0.05, r = 501, pval_epsilon = 0.005, show_progress = TRUE, type = NULL, ci_search_control = NULL), 
            compute_rand_two_sided_pval = list(r = 501, delta = 0, na.rm = TRUE, show_progress = TRUE, 
                permutations = NULL, alternative = "two.sided"), compute_rand_bootstrap_confidence_interval = list(), 
            compute_rand_bootstrap_two_sided_pval = list(), compute_exact_confidence_interval = list(), 
            compute_exact_two_sided_pval_for_treatment_effect = list(), approximate_bootstrap_distribution_beta_hat_T = list(
                B = 501, show_progress = TRUE, bootstrap_type = NULL, reimpute_missing_vals_each_resample = FALSE), 
            approximate_bayesian_bootstrap_distribution_beta_hat_T = list(B = 501, show_progress = TRUE, 
                weighting_unit_type = NULL), approximate_m_out_of_n_bootstrap_distribution_beta_hat_T = list(), 
            approximate_subsampling_distribution_beta_hat_T = list(), approximate_rand_bootstrap_distribution_beta_hat_T = list(), 
            approximate_randomization_distribution_beta_hat_T = list(r = 501, delta = 0, show_progress = TRUE, 
                permutations = NULL)), no_effect_by_estimand = list(conditional = 0), rand_ci_types = "standard", 
        rand_pval_has_alternative = TRUE, rand_pval_has_type = FALSE, rand_pval_types = "standard", response_types = "continuous", 
        testing_types = "wald", wald_df_types = "class_default", wald_se_types = "class_default", wald_unavailable = FALSE), 
    InferenceContinKKRobustRegrIVWC = list(asymp_native = FALSE, bayesian_bootstrap_ci_types = c("percentile", 
    "basic", "wald", "studentized", "bootstrap-t", "bca"), bayesian_bootstrap_pval_types = c("percentile", 
    "symmetric", "wald", "studentized", "bootstrap-t", "bca"), bootstrap_ci_type_methods = character(0), 
        capabilities = c("jackknife", "kk_compound", "kk_passthrough", "randomization_ci", "randomization_test", 
        "wald"), default_procedure = "wald", default_se_procedure = "wald", delta_shift_by_estimand = list(
            conditional = TRUE), estimands = "conditional", estimate_types = c("raw", "jackknife_bc"), 
        has_log_rank_test = FALSE, jackknife_units = c("observation", "block", "cluster", "pair", "matched_set", 
        "permuted_block", "observation_within_block"), method_defaults = list(compute_wald_confidence_interval = list(
            alpha = 0.05), compute_wald_two_sided_pval = list(delta = 0), compute_asymp_confidence_interval = list(
            alpha = 0.05), compute_asymp_two_sided_pval = list(delta = 0), compute_bootstrap_confidence_interval = list(), 
            compute_bootstrap_two_sided_pval = list(), compute_bayesian_bootstrap_confidence_interval = list(
                alpha = 0.05, B = 501, type = NULL, na.rm = TRUE, show_progress = TRUE, min_number_usable_samples = 5L, 
                weighting_unit_type = NULL), compute_bayesian_bootstrap_two_sided_pval = list(delta = 0, 
                B = 501, type = NULL, na.rm = FALSE, show_progress = TRUE, min_number_usable_samples = 5L, 
                weighting_unit_type = NULL, min_fraction_usable_samples = 0.95, alternative = "two.sided"), 
            compute_m_out_of_n_bootstrap_confidence_interval = list(), compute_m_out_of_n_bootstrap_two_sided_pval = list(), 
            compute_subsampling_confidence_interval = list(), compute_subsampling_two_sided_pval = list(), 
            compute_subsampling_sensitivity = list(), compute_rand_confidence_interval = list(alpha = 0.05, 
                r = 501, pval_epsilon = 0.005, show_progress = TRUE, type = NULL, ci_search_control = NULL), 
            compute_rand_two_sided_pval = list(r = 501, delta = 0, na.rm = TRUE, show_progress = TRUE, 
                permutations = NULL, alternative = "two.sided"), compute_rand_bootstrap_confidence_interval = list(), 
            compute_rand_bootstrap_two_sided_pval = list(), compute_exact_confidence_interval = list(), 
            compute_exact_two_sided_pval_for_treatment_effect = list(), compute_jackknife_std_error = list(
                unit = "auto"), compute_jackknife_estimate = list(unit = "auto"), compute_jackknife_bias_estimate = list(
                unit = "auto"), compute_jackknife_wald_confidence_interval = list(alpha = 0.05, unit = "auto"), 
            compute_jackknife_wald_two_sided_pval = list(delta = 0, unit = "auto"), approximate_bootstrap_distribution_beta_hat_T = list(
                B = 501, show_progress = TRUE, bootstrap_type = NULL, reimpute_missing_vals_each_resample = FALSE), 
            approximate_bayesian_bootstrap_distribution_beta_hat_T = list(B = 501, show_progress = TRUE, 
                weighting_unit_type = NULL), approximate_m_out_of_n_bootstrap_distribution_beta_hat_T = list(), 
            approximate_subsampling_distribution_beta_hat_T = list(), approximate_rand_bootstrap_distribution_beta_hat_T = list(), 
            approximate_randomization_distribution_beta_hat_T = list(r = 501, delta = 0, show_progress = TRUE, 
                permutations = NULL), approximate_jackknife_distribution_beta_hat_T = list(unit = "auto")), 
        no_effect_by_estimand = list(conditional = 0), rand_ci_types = "standard", rand_pval_has_alternative = TRUE, 
        rand_pval_has_type = FALSE, rand_pval_types = "standard", response_types = "continuous", testing_types = "wald", 
        wald_df_types = "class_default", wald_se_types = c("class_default", "jackknife"), wald_unavailable = FALSE), 
    InferenceContinKKRobustRegrOneLik = list(asymp_native = FALSE, bayesian_bootstrap_ci_types = c("percentile", 
    "basic", "wald", "studentized", "bootstrap-t", "bca"), bayesian_bootstrap_pval_types = c("percentile", 
    "symmetric", "wald", "studentized", "bootstrap-t", "bca"), bootstrap_ci_type_methods = character(0), 
        capabilities = c("bayesian_bootstrap", "jackknife", "kk_compound", "kk_passthrough", "randomization_ci", 
        "randomization_test", "wald"), default_procedure = "wald", default_se_procedure = "wald", delta_shift_by_estimand = list(
            conditional = TRUE), estimands = "conditional", estimate_types = c("raw", "jackknife_bc"), 
        has_log_rank_test = FALSE, jackknife_units = c("observation", "block", "cluster", "pair", "matched_set", 
        "permuted_block", "observation_within_block"), method_defaults = list(compute_wald_confidence_interval = list(
            alpha = 0.05), compute_wald_two_sided_pval = list(delta = 0), compute_asymp_confidence_interval = list(
            alpha = 0.05), compute_asymp_two_sided_pval = list(delta = 0), compute_bootstrap_confidence_interval = list(), 
            compute_bootstrap_two_sided_pval = list(), compute_bayesian_bootstrap_confidence_interval = list(
                alpha = 0.05, B = 501, type = NULL, na.rm = TRUE, show_progress = TRUE, min_number_usable_samples = 5L, 
                weighting_unit_type = NULL), compute_bayesian_bootstrap_two_sided_pval = list(delta = 0, 
                B = 501, type = NULL, na.rm = FALSE, show_progress = TRUE, min_number_usable_samples = 5L, 
                weighting_unit_type = NULL, min_fraction_usable_samples = 0.95, alternative = "two.sided"), 
            compute_m_out_of_n_bootstrap_confidence_interval = list(), compute_m_out_of_n_bootstrap_two_sided_pval = list(), 
            compute_subsampling_confidence_interval = list(), compute_subsampling_two_sided_pval = list(), 
            compute_subsampling_sensitivity = list(), compute_rand_confidence_interval = list(alpha = 0.05, 
                r = 501, pval_epsilon = 0.005, show_progress = TRUE, type = NULL, ci_search_control = NULL), 
            compute_rand_two_sided_pval = list(r = 501, delta = 0, na.rm = TRUE, show_progress = TRUE, 
                permutations = NULL, alternative = "two.sided"), compute_rand_bootstrap_confidence_interval = list(), 
            compute_rand_bootstrap_two_sided_pval = list(), compute_exact_confidence_interval = list(), 
            compute_exact_two_sided_pval_for_treatment_effect = list(), compute_jackknife_std_error = list(
                unit = "auto"), compute_jackknife_estimate = list(unit = "auto"), compute_jackknife_bias_estimate = list(
                unit = "auto"), compute_jackknife_wald_confidence_interval = list(alpha = 0.05, unit = "auto"), 
            compute_jackknife_wald_two_sided_pval = list(delta = 0, unit = "auto"), approximate_bootstrap_distribution_beta_hat_T = list(
                B = 501, show_progress = TRUE, bootstrap_type = NULL, reimpute_missing_vals_each_resample = FALSE), 
            approximate_bayesian_bootstrap_distribution_beta_hat_T = list(B = 501, show_progress = TRUE, 
                weighting_unit_type = NULL), approximate_m_out_of_n_bootstrap_distribution_beta_hat_T = list(), 
            approximate_subsampling_distribution_beta_hat_T = list(), approximate_rand_bootstrap_distribution_beta_hat_T = list(), 
            approximate_randomization_distribution_beta_hat_T = list(r = 501, delta = 0, show_progress = TRUE, 
                permutations = NULL), approximate_jackknife_distribution_beta_hat_T = list(unit = "auto")), 
        no_effect_by_estimand = list(conditional = 0), rand_ci_types = "standard", rand_pval_has_alternative = TRUE, 
        rand_pval_has_type = FALSE, rand_pval_types = "standard", response_types = "continuous", testing_types = "wald", 
        wald_df_types = "class_default", wald_se_types = c("class_default", "jackknife"), wald_unavailable = FALSE), 
    InferenceContinLin = list(asymp_native = FALSE, bayesian_bootstrap_ci_types = c("percentile", "basic", 
    "wald", "studentized", "bootstrap-t", "bca"), bayesian_bootstrap_pval_types = c("percentile", "symmetric", 
    "wald", "studentized", "bootstrap-t", "bca"), bootstrap_ci_type_methods = character(0), bootstrap_ci_types = c("percentile", 
    "basic", "studentized", "bootstrap-t", "symmetric-percentile-t", "bca", "prepivoted", "double-bootstrap", 
    "calibrated", "smoothed"), bootstrap_pval_types = c("percentile", "symmetric", "studentized", "bootstrap-t", 
    "bca"), capabilities = c("bartlett_approximation", "bayesian_bootstrap", "jackknife", "likelihood_tests", 
    "nonparametric_bootstrap", "parametric_likelihood_bootstrap", "randomization_bootstrap", "randomization_bootstrap_ci", 
    "randomization_ci", "randomization_test", "wald"), default_procedure = "wald", default_se_procedure = "wald", 
        delta_shift_by_estimand = list(conditional = TRUE), estimands = "conditional", estimate_types = c("raw", 
        "param_bootstrap", "jackknife_bc"), has_log_rank_test = FALSE, information = c("auto", "observed"
        ), jackknife_units = c("observation", "block", "cluster", "pair", "matched_set", "permuted_block", 
        "observation_within_block"), likelihood_test_variance_default = "model", likelihood_test_variances = "model", 
        m_out_of_n_ci_types = "basic", m_out_of_n_pval_types = "centered", method_defaults = list(compute_wald_confidence_interval = list(
            alpha = 0.05), compute_wald_two_sided_pval = list(delta = 0), compute_asymp_confidence_interval = list(
            alpha = 0.05), compute_asymp_two_sided_pval = list(delta = 0), compute_bootstrap_confidence_interval = list(
            alpha = 0.05, B = 501, type = NULL, na.rm = TRUE, show_progress = TRUE, min_number_usable_samples = 5L, 
            reimpute_missing_vals_each_resample = FALSE, bootstrap_type = NULL), compute_bootstrap_two_sided_pval = list(
            delta = 0, B = 501, type = NULL, na.rm = FALSE, show_progress = TRUE, min_number_usable_samples = 5L, 
            min_fraction_usable_samples = 0.95, reimpute_missing_vals_each_resample = FALSE, alternative = "two.sided", 
            bootstrap_type = NULL), compute_bayesian_bootstrap_confidence_interval = list(alpha = 0.05, 
            B = 501, type = NULL, na.rm = TRUE, show_progress = TRUE, min_number_usable_samples = 5L, 
            weighting_unit_type = NULL), compute_bayesian_bootstrap_two_sided_pval = list(delta = 0, 
            B = 501, type = NULL, na.rm = FALSE, show_progress = TRUE, min_number_usable_samples = 5L, 
            weighting_unit_type = NULL, min_fraction_usable_samples = 0.95, alternative = "two.sided"), 
            compute_m_out_of_n_bootstrap_confidence_interval = list(alpha = 0.05, B = 501, m = NULL, 
                type = "basic", show_progress = TRUE, min_number_usable_samples = 5L, bootstrap_type = NULL, 
                scaling = "sqrt_n", min_fraction_usable_samples = 0.8, reimpute_missing_vals_each_resample = FALSE), 
            compute_m_out_of_n_bootstrap_two_sided_pval = list(delta = 0, B = 501, m = NULL, type = "centered", 
                show_progress = TRUE, min_number_usable_samples = 5L, bootstrap_type = NULL, scaling = "sqrt_n", 
                min_fraction_usable_samples = 0.8, reimpute_missing_vals_each_resample = FALSE, alternative = "two.sided"), 
            compute_subsampling_confidence_interval = list(alpha = 0.05, B = 501, b = NULL, type = "basic", 
                show_progress = TRUE, min_number_usable_samples = 5L, subsampling_type = NULL, scaling = "sqrt_n", 
                min_fraction_usable_samples = 0.8, reimpute_missing_vals_each_resample = FALSE), compute_subsampling_two_sided_pval = list(
                delta = 0, B = 501, b = NULL, type = "centered", show_progress = TRUE, min_number_usable_samples = 5L, 
                subsampling_type = NULL, scaling = "sqrt_n", min_fraction_usable_samples = 0.8, reimpute_missing_vals_each_resample = FALSE, 
                alternative = "two.sided"), compute_subsampling_sensitivity = list(B = 251, alpha = 0.05, 
                subsampling_type = NULL, scaling = "sqrt_n", show_progress = TRUE, reimpute_missing_vals_each_resample = FALSE), 
            compute_rand_confidence_interval = list(alpha = 0.05, r = 501, pval_epsilon = 0.005, show_progress = TRUE, 
                type = NULL, ci_search_control = NULL), compute_rand_two_sided_pval = list(r = 501, delta = 0, 
                na.rm = TRUE, show_progress = TRUE, permutations = NULL, type = NULL, alternative = "two.sided"), 
            compute_rand_bootstrap_confidence_interval = list(alpha = 0.05, B = 501, pval_epsilon = 0.005, 
                show_progress = TRUE, bootstrap_type = NULL, type = "percentile", reimpute_missing_vals_each_resample = FALSE), 
            compute_rand_bootstrap_two_sided_pval = list(B = 501, delta = 0, na.rm = TRUE, show_progress = TRUE, 
                bootstrap_type = NULL, type = "percentile", min_fraction_usable_samples = 0.95, reimpute_missing_vals_each_resample = FALSE, 
                alternative = "two.sided"), compute_exact_confidence_interval = list(), compute_exact_two_sided_pval_for_treatment_effect = list(), 
            compute_lik_ratio_bootstrap_confidence_interval = list(alpha = 0.05, B = 199, show_progress = FALSE, 
                min_number_usable_samples = 5L, max_attempts_per_replicate = 2L), compute_lik_ratio_bootstrap_two_sided_pval = list(
                delta = 0, B = 199, show_progress = FALSE, min_number_usable_samples = 5L, max_attempts_per_replicate = 2L), 
            compute_param_bootstrap_confidence_interval = list(alpha = 0.05, B = 199, show_progress = FALSE, 
                min_number_usable_samples = 5L, max_attempts_per_replicate = 2L), compute_param_bootstrap_pval = list(
                delta = "<required>", B = 199, show_progress = FALSE, min_number_usable_samples = 5L, 
                max_attempts_per_replicate = 2L), compute_param_bootstrap_estimate = list(B = 199, show_progress = FALSE, 
                min_number_usable_samples = 5L, max_attempts_per_replicate = 2L), compute_lik_ratio_bartlett_confidence_interval = list(
                alpha = 0.05, B = 99), compute_lik_ratio_bartlett_two_sided_pval = list(delta = 0, B = 99), 
            compute_lik_ratio_bartlett_approx_confidence_interval = list(alpha = 0.05, B = 99), compute_lik_ratio_bartlett_approx_two_sided_pval = list(
                delta = 0, B = 99), compute_jackknife_std_error = list(unit = "auto"), compute_jackknife_estimate = list(
                unit = "auto"), compute_jackknife_bias_estimate = list(unit = "auto"), compute_jackknife_wald_confidence_interval = list(
                alpha = 0.05, unit = "auto"), compute_jackknife_wald_two_sided_pval = list(delta = 0, 
                unit = "auto"), approximate_bootstrap_distribution_beta_hat_T = list(B = 501, show_progress = TRUE, 
                bootstrap_type = NULL, reimpute_missing_vals_each_resample = FALSE), approximate_bayesian_bootstrap_distribution_beta_hat_T = list(
                B = 501, show_progress = TRUE, weighting_unit_type = NULL), approximate_m_out_of_n_bootstrap_distribution_beta_hat_T = list(
                B = 501, m = NULL, show_progress = TRUE, bootstrap_type = NULL, scaling = "sqrt_n", reimpute_missing_vals_each_resample = FALSE), 
            approximate_subsampling_distribution_beta_hat_T = list(B = 501, b = NULL, show_progress = TRUE, 
                subsampling_type = NULL, scaling = "sqrt_n", reimpute_missing_vals_each_resample = FALSE), 
            approximate_rand_bootstrap_distribution_beta_hat_T = list(B = 501, delta = 0, show_progress = TRUE, 
                bootstrap_type = NULL, reimpute_missing_vals_each_resample = FALSE), approximate_randomization_distribution_beta_hat_T = list(
                r = 501, delta = 0, show_progress = TRUE, permutations = NULL), approximate_jackknife_distribution_beta_hat_T = list(
                unit = "auto")), no_effect_by_estimand = list(conditional = 0), rand_bootstrap_ci_types = c("percentile", 
        "studentized", "symmetric-percentile-t", "smoothed"), rand_bootstrap_pval_types = c("percentile", 
        "studentized", "symmetric-percentile-t", "smoothed"), rand_ci_types = "standard", rand_pval_has_alternative = TRUE, 
        rand_pval_has_type = TRUE, rand_pval_types = c("standard", "Zhang"), response_types = "continuous", 
        subsampling_ci_types = "basic", subsampling_pval_types = "centered", testing_types = c("wald", 
        "score", "gradient", "lik_ratio", "lik_ratio_bartlett_approx"), wald_df_types = "class_default", 
        wald_se_types = c("class_default", "jackknife"), wald_unavailable = FALSE), InferenceContinOLS = list(
        asymp_native = FALSE, bayesian_bootstrap_ci_types = c("percentile", "basic", "wald", "studentized", 
        "bootstrap-t", "bca"), bayesian_bootstrap_pval_types = c("percentile", "symmetric", "wald", "studentized", 
        "bootstrap-t", "bca"), bootstrap_ci_type_methods = character(0), bootstrap_ci_types = c("percentile", 
        "basic", "studentized", "bootstrap-t", "symmetric-percentile-t", "bca", "prepivoted", "double-bootstrap", 
        "calibrated", "smoothed"), bootstrap_pval_types = c("percentile", "symmetric", "studentized", 
        "bootstrap-t", "bca"), capabilities = c("bartlett_approximation", "bayesian_bootstrap", "jackknife", 
        "likelihood_tests", "nonparametric_bootstrap", "parametric_likelihood_bootstrap", "randomization_bootstrap", 
        "randomization_bootstrap_ci", "randomization_ci", "randomization_test", "wald"), default_procedure = "wald", 
        default_se_procedure = "wald", delta_shift_by_estimand = list(conditional = TRUE), estimands = "conditional", 
        estimate_types = c("raw", "param_bootstrap", "jackknife_bc"), has_log_rank_test = FALSE, information = c("auto", 
        "observed"), jackknife_units = c("observation", "block", "cluster", "pair", "matched_set", "permuted_block", 
        "observation_within_block"), likelihood_test_variance_default = "model", likelihood_test_variances = "model", 
        m_out_of_n_ci_types = "basic", m_out_of_n_pval_types = "centered", method_defaults = list(compute_wald_confidence_interval = list(
            alpha = 0.05), compute_wald_two_sided_pval = list(delta = 0), compute_asymp_confidence_interval = list(
            alpha = 0.05), compute_asymp_two_sided_pval = list(delta = 0), compute_bootstrap_confidence_interval = list(
            alpha = 0.05, B = 501, type = NULL, na.rm = TRUE, show_progress = TRUE, min_number_usable_samples = 5L, 
            reimpute_missing_vals_each_resample = FALSE, bootstrap_type = NULL), compute_bootstrap_two_sided_pval = list(
            delta = 0, B = 501, type = NULL, na.rm = FALSE, show_progress = TRUE, min_number_usable_samples = 5L, 
            min_fraction_usable_samples = 0.95, reimpute_missing_vals_each_resample = FALSE, alternative = "two.sided", 
            bootstrap_type = NULL), compute_bayesian_bootstrap_confidence_interval = list(alpha = 0.05, 
            B = 501, type = NULL, na.rm = TRUE, show_progress = TRUE, min_number_usable_samples = 5L, 
            weighting_unit_type = NULL), compute_bayesian_bootstrap_two_sided_pval = list(delta = 0, 
            B = 501, type = NULL, na.rm = FALSE, show_progress = TRUE, min_number_usable_samples = 5L, 
            weighting_unit_type = NULL, min_fraction_usable_samples = 0.95, alternative = "two.sided"), 
            compute_m_out_of_n_bootstrap_confidence_interval = list(alpha = 0.05, B = 501, m = NULL, 
                type = "basic", show_progress = TRUE, min_number_usable_samples = 5L, bootstrap_type = NULL, 
                scaling = "sqrt_n", min_fraction_usable_samples = 0.8, reimpute_missing_vals_each_resample = FALSE), 
            compute_m_out_of_n_bootstrap_two_sided_pval = list(delta = 0, B = 501, m = NULL, type = "centered", 
                show_progress = TRUE, min_number_usable_samples = 5L, bootstrap_type = NULL, scaling = "sqrt_n", 
                min_fraction_usable_samples = 0.8, reimpute_missing_vals_each_resample = FALSE, alternative = "two.sided"), 
            compute_subsampling_confidence_interval = list(alpha = 0.05, B = 501, b = NULL, type = "basic", 
                show_progress = TRUE, min_number_usable_samples = 5L, subsampling_type = NULL, scaling = "sqrt_n", 
                min_fraction_usable_samples = 0.8, reimpute_missing_vals_each_resample = FALSE), compute_subsampling_two_sided_pval = list(
                delta = 0, B = 501, b = NULL, type = "centered", show_progress = TRUE, min_number_usable_samples = 5L, 
                subsampling_type = NULL, scaling = "sqrt_n", min_fraction_usable_samples = 0.8, reimpute_missing_vals_each_resample = FALSE, 
                alternative = "two.sided"), compute_subsampling_sensitivity = list(B = 251, alpha = 0.05, 
                subsampling_type = NULL, scaling = "sqrt_n", show_progress = TRUE, reimpute_missing_vals_each_resample = FALSE), 
            compute_rand_confidence_interval = list(alpha = 0.05, r = 501, pval_epsilon = 0.005, show_progress = TRUE, 
                type = NULL, ci_search_control = NULL), compute_rand_two_sided_pval = list(r = 501, delta = 0, 
                na.rm = TRUE, show_progress = TRUE, permutations = NULL, type = NULL, alternative = "two.sided"), 
            compute_rand_bootstrap_confidence_interval = list(alpha = 0.05, B = 501, pval_epsilon = 0.005, 
                show_progress = TRUE, bootstrap_type = NULL, type = "percentile", reimpute_missing_vals_each_resample = FALSE), 
            compute_rand_bootstrap_two_sided_pval = list(B = 501, delta = 0, na.rm = TRUE, show_progress = TRUE, 
                bootstrap_type = NULL, type = "percentile", min_fraction_usable_samples = 0.95, reimpute_missing_vals_each_resample = FALSE, 
                alternative = "two.sided"), compute_exact_confidence_interval = list(), compute_exact_two_sided_pval_for_treatment_effect = list(), 
            compute_lik_ratio_bootstrap_confidence_interval = list(alpha = 0.05, B = 199, show_progress = FALSE, 
                min_number_usable_samples = 5L, max_attempts_per_replicate = 2L), compute_lik_ratio_bootstrap_two_sided_pval = list(
                delta = 0, B = 199, show_progress = FALSE, min_number_usable_samples = 5L, max_attempts_per_replicate = 2L), 
            compute_param_bootstrap_confidence_interval = list(alpha = 0.05, B = 199, show_progress = FALSE, 
                min_number_usable_samples = 5L, max_attempts_per_replicate = 2L), compute_param_bootstrap_pval = list(
                delta = "<required>", B = 199, show_progress = FALSE, min_number_usable_samples = 5L, 
                max_attempts_per_replicate = 2L), compute_param_bootstrap_estimate = list(B = 199, show_progress = FALSE, 
                min_number_usable_samples = 5L, max_attempts_per_replicate = 2L), compute_lik_ratio_bartlett_confidence_interval = list(
                alpha = 0.05, B = 99), compute_lik_ratio_bartlett_two_sided_pval = list(delta = 0, B = 99), 
            compute_lik_ratio_bartlett_approx_confidence_interval = list(alpha = 0.05, B = 99), compute_lik_ratio_bartlett_approx_two_sided_pval = list(
                delta = 0, B = 99), compute_jackknife_std_error = list(unit = "auto"), compute_jackknife_estimate = list(
                unit = "auto"), compute_jackknife_bias_estimate = list(unit = "auto"), compute_jackknife_wald_confidence_interval = list(
                alpha = 0.05, unit = "auto"), compute_jackknife_wald_two_sided_pval = list(delta = 0, 
                unit = "auto"), approximate_bootstrap_distribution_beta_hat_T = list(B = 501, show_progress = TRUE, 
                bootstrap_type = NULL, reimpute_missing_vals_each_resample = FALSE), approximate_bayesian_bootstrap_distribution_beta_hat_T = list(
                B = 501, show_progress = TRUE, weighting_unit_type = NULL), approximate_m_out_of_n_bootstrap_distribution_beta_hat_T = list(
                B = 501, m = NULL, show_progress = TRUE, bootstrap_type = NULL, scaling = "sqrt_n", reimpute_missing_vals_each_resample = FALSE), 
            approximate_subsampling_distribution_beta_hat_T = list(B = 501, b = NULL, show_progress = TRUE, 
                subsampling_type = NULL, scaling = "sqrt_n", reimpute_missing_vals_each_resample = FALSE), 
            approximate_rand_bootstrap_distribution_beta_hat_T = list(B = 501, delta = 0, show_progress = TRUE, 
                bootstrap_type = NULL, reimpute_missing_vals_each_resample = FALSE), approximate_randomization_distribution_beta_hat_T = list(
                r = 501, delta = 0, show_progress = TRUE, permutations = NULL), approximate_jackknife_distribution_beta_hat_T = list(
                unit = "auto")), no_effect_by_estimand = list(conditional = 0), rand_bootstrap_ci_types = c("percentile", 
        "studentized", "symmetric-percentile-t", "smoothed"), rand_bootstrap_pval_types = c("percentile", 
        "studentized", "symmetric-percentile-t", "smoothed"), rand_ci_types = "standard", rand_pval_has_alternative = TRUE, 
        rand_pval_has_type = TRUE, rand_pval_types = c("standard", "Zhang"), response_types = "continuous", 
        subsampling_ci_types = "basic", subsampling_pval_types = "centered", testing_types = c("wald", 
        "score", "gradient", "lik_ratio", "lik_ratio_bartlett_approx"), wald_df_types = "class_default", 
        wald_se_types = c("class_default", "jackknife"), wald_unavailable = FALSE), InferenceContinQuantileRegr = list(
        asymp_native = FALSE, bayesian_bootstrap_ci_types = c("percentile", "basic", "wald", "studentized", 
        "bootstrap-t", "bca"), bayesian_bootstrap_pval_types = c("percentile", "symmetric", "wald", "studentized", 
        "bootstrap-t", "bca"), bootstrap_ci_type_methods = character(0), bootstrap_ci_types = c("percentile", 
        "basic", "studentized", "bootstrap-t", "symmetric-percentile-t", "bca", "prepivoted", "double-bootstrap", 
        "calibrated", "smoothed"), bootstrap_pval_types = c("percentile", "symmetric", "studentized", 
        "bootstrap-t", "bca"), capabilities = c("bayesian_bootstrap", "nonparametric_bootstrap", "randomization_bootstrap", 
        "randomization_bootstrap_ci", "randomization_ci", "randomization_test", "wald"), default_procedure = "wald", 
        default_se_procedure = "wald", delta_shift_by_estimand = list(conditional = TRUE), estimands = "conditional", 
        estimate_types = "raw", has_log_rank_test = FALSE, m_out_of_n_ci_types = "basic", m_out_of_n_pval_types = "centered", 
        method_defaults = list(compute_wald_confidence_interval = list(alpha = 0.05), compute_wald_two_sided_pval = list(
            delta = 0), compute_asymp_confidence_interval = list(alpha = 0.05), compute_asymp_two_sided_pval = list(
            delta = 0), compute_bootstrap_confidence_interval = list(alpha = 0.05, B = 501, type = NULL, 
            na.rm = TRUE, show_progress = TRUE, min_number_usable_samples = 5L, reimpute_missing_vals_each_resample = FALSE, 
            bootstrap_type = NULL), compute_bootstrap_two_sided_pval = list(delta = 0, B = 501, type = NULL, 
            na.rm = FALSE, show_progress = TRUE, min_number_usable_samples = 5L, min_fraction_usable_samples = 0.95, 
            reimpute_missing_vals_each_resample = FALSE, alternative = "two.sided", bootstrap_type = NULL), 
            compute_bayesian_bootstrap_confidence_interval = list(alpha = 0.05, B = 501, type = NULL, 
                na.rm = TRUE, show_progress = TRUE, min_number_usable_samples = 5L, weighting_unit_type = NULL), 
            compute_bayesian_bootstrap_two_sided_pval = list(delta = 0, B = 501, type = NULL, na.rm = FALSE, 
                show_progress = TRUE, min_number_usable_samples = 5L, weighting_unit_type = NULL, min_fraction_usable_samples = 0.95, 
                alternative = "two.sided"), compute_m_out_of_n_bootstrap_confidence_interval = list(alpha = 0.05, 
                B = 501, m = NULL, type = "basic", show_progress = TRUE, min_number_usable_samples = 5L, 
                bootstrap_type = NULL, scaling = "sqrt_n", min_fraction_usable_samples = 0.8, reimpute_missing_vals_each_resample = FALSE), 
            compute_m_out_of_n_bootstrap_two_sided_pval = list(delta = 0, B = 501, m = NULL, type = "centered", 
                show_progress = TRUE, min_number_usable_samples = 5L, bootstrap_type = NULL, scaling = "sqrt_n", 
                min_fraction_usable_samples = 0.8, reimpute_missing_vals_each_resample = FALSE, alternative = "two.sided"), 
            compute_subsampling_confidence_interval = list(alpha = 0.05, B = 501, b = NULL, type = "basic", 
                show_progress = TRUE, min_number_usable_samples = 5L, subsampling_type = NULL, scaling = "sqrt_n", 
                min_fraction_usable_samples = 0.8, reimpute_missing_vals_each_resample = FALSE), compute_subsampling_two_sided_pval = list(
                delta = 0, B = 501, b = NULL, type = "centered", show_progress = TRUE, min_number_usable_samples = 5L, 
                subsampling_type = NULL, scaling = "sqrt_n", min_fraction_usable_samples = 0.8, reimpute_missing_vals_each_resample = FALSE, 
                alternative = "two.sided"), compute_subsampling_sensitivity = list(B = 251, alpha = 0.05, 
                subsampling_type = NULL, scaling = "sqrt_n", show_progress = TRUE, reimpute_missing_vals_each_resample = FALSE), 
            compute_rand_confidence_interval = list(alpha = 0.05, r = 501, pval_epsilon = 0.005, show_progress = TRUE, 
                type = NULL, ci_search_control = NULL), compute_rand_two_sided_pval = list(r = 501, delta = 0, 
                na.rm = TRUE, show_progress = TRUE, permutations = NULL, alternative = "two.sided"), 
            compute_rand_bootstrap_confidence_interval = list(alpha = 0.05, B = 501, pval_epsilon = 0.005, 
                show_progress = TRUE, bootstrap_type = NULL, type = "percentile", reimpute_missing_vals_each_resample = FALSE), 
            compute_rand_bootstrap_two_sided_pval = list(B = 501, delta = 0, na.rm = TRUE, show_progress = TRUE, 
                bootstrap_type = NULL, type = "percentile", min_fraction_usable_samples = 0.95, reimpute_missing_vals_each_resample = FALSE, 
                alternative = "two.sided"), compute_exact_confidence_interval = list(), compute_exact_two_sided_pval_for_treatment_effect = list(), 
            approximate_bootstrap_distribution_beta_hat_T = list(B = 501, show_progress = TRUE, bootstrap_type = NULL, 
                reimpute_missing_vals_each_resample = FALSE), approximate_bayesian_bootstrap_distribution_beta_hat_T = list(
                B = 501, show_progress = TRUE, weighting_unit_type = NULL), approximate_m_out_of_n_bootstrap_distribution_beta_hat_T = list(
                B = 501, m = NULL, show_progress = TRUE, bootstrap_type = NULL, scaling = "sqrt_n", reimpute_missing_vals_each_resample = FALSE), 
            approximate_subsampling_distribution_beta_hat_T = list(B = 501, b = NULL, show_progress = TRUE, 
                subsampling_type = NULL, scaling = "sqrt_n", reimpute_missing_vals_each_resample = FALSE), 
            approximate_rand_bootstrap_distribution_beta_hat_T = list(B = 501, delta = 0, show_progress = TRUE, 
                bootstrap_type = NULL, reimpute_missing_vals_each_resample = FALSE), approximate_randomization_distribution_beta_hat_T = list(
                r = 501, delta = 0, show_progress = TRUE, permutations = NULL)), no_effect_by_estimand = list(
            conditional = 0), rand_bootstrap_ci_types = c("percentile", "studentized", "symmetric-percentile-t", 
        "smoothed"), rand_bootstrap_pval_types = c("percentile", "studentized", "symmetric-percentile-t", 
        "smoothed"), rand_ci_types = "standard", rand_pval_has_alternative = TRUE, rand_pval_has_type = FALSE, 
        rand_pval_types = "standard", response_types = "continuous", subsampling_ci_types = "basic", 
        subsampling_pval_types = "centered", testing_types = "wald", wald_df_types = "class_default", 
        wald_se_types = "class_default", wald_unavailable = FALSE), InferenceContinRobustRegr = list(
        asymp_native = FALSE, bayesian_bootstrap_ci_types = c("percentile", "basic", "wald", "studentized", 
        "bootstrap-t", "bca"), bayesian_bootstrap_pval_types = c("percentile", "symmetric", "wald", "studentized", 
        "bootstrap-t", "bca"), bootstrap_ci_type_methods = character(0), bootstrap_ci_types = c("percentile", 
        "basic", "studentized", "bootstrap-t", "symmetric-percentile-t", "bca", "prepivoted", "double-bootstrap", 
        "calibrated", "smoothed"), bootstrap_pval_types = c("percentile", "symmetric", "studentized", 
        "bootstrap-t", "bca"), capabilities = c("bayesian_bootstrap", "jackknife", "nonparametric_bootstrap", 
        "randomization_bootstrap", "randomization_bootstrap_ci", "randomization_ci", "randomization_test", 
        "wald"), default_procedure = "wald", default_se_procedure = "wald", delta_shift_by_estimand = list(
            conditional = TRUE), estimands = "conditional", estimate_types = c("raw", "jackknife_bc"), 
        has_log_rank_test = FALSE, jackknife_units = c("observation", "block", "cluster", "pair", "matched_set", 
        "permuted_block", "observation_within_block"), m_out_of_n_ci_types = "basic", m_out_of_n_pval_types = "centered", 
        method_defaults = list(compute_wald_confidence_interval = list(alpha = 0.05), compute_wald_two_sided_pval = list(
            delta = 0), compute_asymp_confidence_interval = list(alpha = 0.05), compute_asymp_two_sided_pval = list(
            delta = 0), compute_bootstrap_confidence_interval = list(alpha = 0.05, B = 501, type = NULL, 
            na.rm = TRUE, show_progress = TRUE, min_number_usable_samples = 5L, reimpute_missing_vals_each_resample = FALSE, 
            bootstrap_type = NULL), compute_bootstrap_two_sided_pval = list(delta = 0, B = 501, type = NULL, 
            na.rm = FALSE, show_progress = TRUE, min_number_usable_samples = 5L, min_fraction_usable_samples = 0.95, 
            reimpute_missing_vals_each_resample = FALSE, alternative = "two.sided", bootstrap_type = NULL), 
            compute_bayesian_bootstrap_confidence_interval = list(alpha = 0.05, B = 501, type = NULL, 
                na.rm = TRUE, show_progress = TRUE, min_number_usable_samples = 5L, weighting_unit_type = NULL), 
            compute_bayesian_bootstrap_two_sided_pval = list(delta = 0, B = 501, type = NULL, na.rm = FALSE, 
                show_progress = TRUE, min_number_usable_samples = 5L, weighting_unit_type = NULL, min_fraction_usable_samples = 0.95, 
                alternative = "two.sided"), compute_m_out_of_n_bootstrap_confidence_interval = list(alpha = 0.05, 
                B = 501, m = NULL, type = "basic", show_progress = TRUE, min_number_usable_samples = 5L, 
                bootstrap_type = NULL, scaling = "sqrt_n", min_fraction_usable_samples = 0.8, reimpute_missing_vals_each_resample = FALSE), 
            compute_m_out_of_n_bootstrap_two_sided_pval = list(delta = 0, B = 501, m = NULL, type = "centered", 
                show_progress = TRUE, min_number_usable_samples = 5L, bootstrap_type = NULL, scaling = "sqrt_n", 
                min_fraction_usable_samples = 0.8, reimpute_missing_vals_each_resample = FALSE, alternative = "two.sided"), 
            compute_subsampling_confidence_interval = list(alpha = 0.05, B = 501, b = NULL, type = "basic", 
                show_progress = TRUE, min_number_usable_samples = 5L, subsampling_type = NULL, scaling = "sqrt_n", 
                min_fraction_usable_samples = 0.8, reimpute_missing_vals_each_resample = FALSE), compute_subsampling_two_sided_pval = list(
                delta = 0, B = 501, b = NULL, type = "centered", show_progress = TRUE, min_number_usable_samples = 5L, 
                subsampling_type = NULL, scaling = "sqrt_n", min_fraction_usable_samples = 0.8, reimpute_missing_vals_each_resample = FALSE, 
                alternative = "two.sided"), compute_subsampling_sensitivity = list(B = 251, alpha = 0.05, 
                subsampling_type = NULL, scaling = "sqrt_n", show_progress = TRUE, reimpute_missing_vals_each_resample = FALSE), 
            compute_rand_confidence_interval = list(alpha = 0.05, r = 501, pval_epsilon = 0.005, show_progress = TRUE, 
                type = NULL, ci_search_control = NULL), compute_rand_two_sided_pval = list(r = 501, delta = 0, 
                na.rm = TRUE, show_progress = TRUE, permutations = NULL, alternative = "two.sided"), 
            compute_rand_bootstrap_confidence_interval = list(alpha = 0.05, B = 501, pval_epsilon = 0.005, 
                show_progress = TRUE, bootstrap_type = NULL, type = "percentile", reimpute_missing_vals_each_resample = FALSE), 
            compute_rand_bootstrap_two_sided_pval = list(B = 501, delta = 0, na.rm = TRUE, show_progress = TRUE, 
                bootstrap_type = NULL, type = "percentile", min_fraction_usable_samples = 0.95, reimpute_missing_vals_each_resample = FALSE, 
                alternative = "two.sided"), compute_exact_confidence_interval = list(), compute_exact_two_sided_pval_for_treatment_effect = list(), 
            compute_jackknife_std_error = list(unit = "auto"), compute_jackknife_estimate = list(unit = "auto"), 
            compute_jackknife_bias_estimate = list(unit = "auto"), compute_jackknife_wald_confidence_interval = list(
                alpha = 0.05, unit = "auto"), compute_jackknife_wald_two_sided_pval = list(delta = 0, 
                unit = "auto"), approximate_bootstrap_distribution_beta_hat_T = list(B = 501, show_progress = TRUE, 
                bootstrap_type = NULL, reimpute_missing_vals_each_resample = FALSE), approximate_bayesian_bootstrap_distribution_beta_hat_T = list(
                B = 501, show_progress = TRUE, weighting_unit_type = NULL), approximate_m_out_of_n_bootstrap_distribution_beta_hat_T = list(
                B = 501, m = NULL, show_progress = TRUE, bootstrap_type = NULL, scaling = "sqrt_n", reimpute_missing_vals_each_resample = FALSE), 
            approximate_subsampling_distribution_beta_hat_T = list(B = 501, b = NULL, show_progress = TRUE, 
                subsampling_type = NULL, scaling = "sqrt_n", reimpute_missing_vals_each_resample = FALSE), 
            approximate_rand_bootstrap_distribution_beta_hat_T = list(B = 501, delta = 0, show_progress = TRUE, 
                bootstrap_type = NULL, reimpute_missing_vals_each_resample = FALSE), approximate_randomization_distribution_beta_hat_T = list(
                r = 501, delta = 0, show_progress = TRUE, permutations = NULL), approximate_jackknife_distribution_beta_hat_T = list(
                unit = "auto")), no_effect_by_estimand = list(conditional = 0), rand_bootstrap_ci_types = c("percentile", 
        "studentized", "symmetric-percentile-t", "smoothed"), rand_bootstrap_pval_types = c("percentile", 
        "studentized", "symmetric-percentile-t", "smoothed"), rand_ci_types = "standard", rand_pval_has_alternative = TRUE, 
        rand_pval_has_type = FALSE, rand_pval_types = "standard", response_types = "continuous", subsampling_ci_types = "basic", 
        subsampling_pval_types = "centered", testing_types = "wald", wald_df_types = "class_default", 
        wald_se_types = c("class_default", "jackknife"), wald_unavailable = FALSE), InferenceCountHurdleNegBin = list(
        asymp_native = FALSE, bayesian_bootstrap_ci_types = c("percentile", "basic", "wald", "studentized", 
        "bootstrap-t", "bca"), bayesian_bootstrap_pval_types = c("percentile", "symmetric", "wald", "studentized", 
        "bootstrap-t", "bca"), bootstrap_ci_type_methods = character(0), bootstrap_ci_types = c("percentile", 
        "basic", "studentized", "bootstrap-t", "symmetric-percentile-t", "bca", "prepivoted", "double-bootstrap", 
        "calibrated", "smoothed"), bootstrap_pval_types = c("percentile", "symmetric", "studentized", 
        "bootstrap-t", "bca"), capabilities = c("bartlett_approximation", "bayesian_bootstrap", "count_likelihood_plumbing", 
        "likelihood_tests", "nonparametric_bootstrap", "parametric_likelihood_bootstrap", "randomization_bootstrap", 
        "randomization_bootstrap_ci", "randomization_ci", "randomization_test", "wald"), default_procedure = "wald", 
        default_se_procedure = "wald", delta_shift_by_estimand = list(conditional = TRUE), estimands = "conditional", 
        estimate_types = c("raw", "param_bootstrap"), has_log_rank_test = FALSE, information = c("auto", 
        "observed"), likelihood_test_variance_default = "model", likelihood_test_variances = "model", 
        m_out_of_n_ci_types = "basic", m_out_of_n_pval_types = "centered", method_defaults = list(compute_wald_confidence_interval = list(
            alpha = 0.05), compute_wald_two_sided_pval = list(delta = 0), compute_asymp_confidence_interval = list(
            alpha = 0.05), compute_asymp_two_sided_pval = list(delta = 0), compute_bootstrap_confidence_interval = list(
            alpha = 0.05, B = 501, type = NULL, na.rm = TRUE, show_progress = TRUE, min_number_usable_samples = 5L, 
            reimpute_missing_vals_each_resample = FALSE, bootstrap_type = NULL), compute_bootstrap_two_sided_pval = list(
            delta = 0, B = 501, type = NULL, na.rm = FALSE, show_progress = TRUE, min_number_usable_samples = 5L, 
            min_fraction_usable_samples = 0.95, reimpute_missing_vals_each_resample = FALSE, alternative = "two.sided", 
            bootstrap_type = NULL), compute_bayesian_bootstrap_confidence_interval = list(alpha = 0.05, 
            B = 501, type = NULL, na.rm = TRUE, show_progress = TRUE, min_number_usable_samples = 5L, 
            weighting_unit_type = NULL), compute_bayesian_bootstrap_two_sided_pval = list(delta = 0, 
            B = 501, type = NULL, na.rm = FALSE, show_progress = TRUE, min_number_usable_samples = 5L, 
            weighting_unit_type = NULL, min_fraction_usable_samples = 0.95, alternative = "two.sided"), 
            compute_m_out_of_n_bootstrap_confidence_interval = list(alpha = 0.05, B = 501, m = NULL, 
                type = "basic", show_progress = TRUE, min_number_usable_samples = 5L, bootstrap_type = NULL, 
                scaling = "sqrt_n", min_fraction_usable_samples = 0.8, reimpute_missing_vals_each_resample = FALSE), 
            compute_m_out_of_n_bootstrap_two_sided_pval = list(delta = 0, B = 501, m = NULL, type = "centered", 
                show_progress = TRUE, min_number_usable_samples = 5L, bootstrap_type = NULL, scaling = "sqrt_n", 
                min_fraction_usable_samples = 0.8, reimpute_missing_vals_each_resample = FALSE, alternative = "two.sided"), 
            compute_subsampling_confidence_interval = list(alpha = 0.05, B = 501, b = NULL, type = "basic", 
                show_progress = TRUE, min_number_usable_samples = 5L, subsampling_type = NULL, scaling = "sqrt_n", 
                min_fraction_usable_samples = 0.8, reimpute_missing_vals_each_resample = FALSE), compute_subsampling_two_sided_pval = list(
                delta = 0, B = 501, b = NULL, type = "centered", show_progress = TRUE, min_number_usable_samples = 5L, 
                subsampling_type = NULL, scaling = "sqrt_n", min_fraction_usable_samples = 0.8, reimpute_missing_vals_each_resample = FALSE, 
                alternative = "two.sided"), compute_subsampling_sensitivity = list(B = 251, alpha = 0.05, 
                subsampling_type = NULL, scaling = "sqrt_n", show_progress = TRUE, reimpute_missing_vals_each_resample = FALSE), 
            compute_rand_confidence_interval = list(alpha = 0.05, r = 501, pval_epsilon = 0.005, show_progress = TRUE, 
                type = NULL, ci_search_control = NULL), compute_rand_two_sided_pval = list(r = 501, delta = 0, 
                na.rm = TRUE, show_progress = TRUE, permutations = NULL, type = NULL, alternative = "two.sided"), 
            compute_rand_bootstrap_confidence_interval = list(alpha = 0.05, B = 501, pval_epsilon = 0.005, 
                show_progress = TRUE, bootstrap_type = NULL, type = "percentile", reimpute_missing_vals_each_resample = FALSE), 
            compute_rand_bootstrap_two_sided_pval = list(B = 501, delta = 0, na.rm = TRUE, show_progress = TRUE, 
                bootstrap_type = NULL, type = "percentile", min_fraction_usable_samples = 0.95, reimpute_missing_vals_each_resample = FALSE, 
                alternative = "two.sided"), compute_exact_confidence_interval = list(), compute_exact_two_sided_pval_for_treatment_effect = list(), 
            compute_lik_ratio_bootstrap_confidence_interval = list(alpha = 0.05, B = 199, show_progress = FALSE, 
                min_number_usable_samples = 5L, max_attempts_per_replicate = 2L), compute_lik_ratio_bootstrap_two_sided_pval = list(
                delta = 0, B = 199, show_progress = FALSE, min_number_usable_samples = 5L, max_attempts_per_replicate = 2L), 
            compute_param_bootstrap_confidence_interval = list(alpha = 0.05, B = 199, show_progress = FALSE, 
                min_number_usable_samples = 5L, max_attempts_per_replicate = 2L), compute_param_bootstrap_pval = list(
                delta = "<required>", B = 199, show_progress = FALSE, min_number_usable_samples = 5L, 
                max_attempts_per_replicate = 2L), compute_param_bootstrap_estimate = list(B = 199, show_progress = FALSE, 
                min_number_usable_samples = 5L, max_attempts_per_replicate = 2L), compute_lik_ratio_bartlett_confidence_interval = list(
                alpha = 0.05, B = 99), compute_lik_ratio_bartlett_two_sided_pval = list(delta = 0, B = 99), 
            compute_lik_ratio_bartlett_approx_confidence_interval = list(alpha = 0.05, B = 99), compute_lik_ratio_bartlett_approx_two_sided_pval = list(
                delta = 0, B = 99), compute_jackknife_std_error = list(unit = "auto"), compute_jackknife_estimate = list(
                unit = "auto"), compute_jackknife_bias_estimate = list(unit = "auto"), compute_jackknife_wald_confidence_interval = list(
                alpha = 0.05, unit = "auto"), compute_jackknife_wald_two_sided_pval = list(delta = 0, 
                unit = "auto"), approximate_bootstrap_distribution_beta_hat_T = list(B = 501, show_progress = TRUE, 
                bootstrap_type = NULL, reimpute_missing_vals_each_resample = FALSE), approximate_bayesian_bootstrap_distribution_beta_hat_T = list(
                B = 501, show_progress = TRUE, weighting_unit_type = NULL), approximate_m_out_of_n_bootstrap_distribution_beta_hat_T = list(
                B = 501, m = NULL, show_progress = TRUE, bootstrap_type = NULL, scaling = "sqrt_n", reimpute_missing_vals_each_resample = FALSE), 
            approximate_subsampling_distribution_beta_hat_T = list(B = 501, b = NULL, show_progress = TRUE, 
                subsampling_type = NULL, scaling = "sqrt_n", reimpute_missing_vals_each_resample = FALSE), 
            approximate_rand_bootstrap_distribution_beta_hat_T = list(B = 501, delta = 0, show_progress = TRUE, 
                bootstrap_type = NULL, reimpute_missing_vals_each_resample = FALSE), approximate_randomization_distribution_beta_hat_T = list(
                r = 501, delta = 0, show_progress = TRUE, permutations = NULL), approximate_jackknife_distribution_beta_hat_T = list(
                unit = "auto")), no_effect_by_estimand = list(conditional = 0), rand_bootstrap_ci_types = c("percentile", 
        "studentized", "symmetric-percentile-t", "smoothed"), rand_bootstrap_pval_types = c("percentile", 
        "studentized", "symmetric-percentile-t", "smoothed"), rand_ci_types = "standard", rand_pval_has_alternative = TRUE, 
        rand_pval_has_type = TRUE, rand_pval_types = c("standard", "Zhang"), response_types = "count", 
        subsampling_ci_types = "basic", subsampling_pval_types = "centered", testing_types = c("wald", 
        "score", "gradient", "lik_ratio", "lik_ratio_bartlett_approx"), wald_df_types = "class_default", 
        wald_se_types = "class_default", wald_unavailable = FALSE), InferenceCountHurdlePoisson = list(
        asymp_native = FALSE, bayesian_bootstrap_ci_types = c("percentile", "basic", "wald", "studentized", 
        "bootstrap-t", "bca"), bayesian_bootstrap_pval_types = c("percentile", "symmetric", "wald", "studentized", 
        "bootstrap-t", "bca"), bootstrap_ci_type_methods = character(0), bootstrap_ci_types = c("percentile", 
        "basic", "studentized", "bootstrap-t", "symmetric-percentile-t", "bca", "prepivoted", "double-bootstrap", 
        "calibrated", "smoothed"), bootstrap_pval_types = c("percentile", "symmetric", "studentized", 
        "bootstrap-t", "bca"), capabilities = c("bartlett_approximation", "bayesian_bootstrap", "count_likelihood_plumbing", 
        "likelihood_tests", "marginal_estimand", "nonparametric_bootstrap", "parametric_likelihood_bootstrap", 
        "randomization_bootstrap", "randomization_bootstrap_ci", "randomization_ci", "randomization_test", 
        "wald"), default_procedure = "wald", default_se_procedure = "wald", delta_shift_by_estimand = list(
            conditional = TRUE, marginal_mean_diff = TRUE, marginal_ratio = TRUE), estimands = c("conditional", 
        "marginal_mean_diff", "marginal_ratio"), estimate_types = c("raw", "param_bootstrap"), has_log_rank_test = FALSE, 
        information = c("auto", "observed"), information_by_estimand = list(marginal_mean_diff = c("auto", 
        "observed"), marginal_ratio = c("auto", "observed")), likelihood_test_variance_default = "robust", 
        likelihood_test_variances = c("model", "robust"), m_out_of_n_ci_types = "basic", m_out_of_n_pval_types = "centered", 
        method_defaults = list(compute_wald_confidence_interval = list(alpha = 0.05), compute_wald_two_sided_pval = list(
            delta = 0), compute_asymp_confidence_interval = list(alpha = 0.05), compute_asymp_two_sided_pval = list(
            delta = 0), compute_bootstrap_confidence_interval = list(alpha = 0.05, B = 501, type = NULL, 
            na.rm = TRUE, show_progress = TRUE, min_number_usable_samples = 5L, reimpute_missing_vals_each_resample = FALSE, 
            bootstrap_type = NULL), compute_bootstrap_two_sided_pval = list(delta = 0, B = 501, type = NULL, 
            na.rm = TRUE, show_progress = TRUE, min_number_usable_samples = 5L, min_fraction_usable_samples = 0.95, 
            reimpute_missing_vals_each_resample = FALSE, alternative = "two.sided", bootstrap_type = NULL), 
            compute_bayesian_bootstrap_confidence_interval = list(alpha = 0.05, B = 501, type = NULL, 
                na.rm = TRUE, show_progress = TRUE, min_number_usable_samples = 5L, weighting_unit_type = NULL), 
            compute_bayesian_bootstrap_two_sided_pval = list(delta = 0, B = 501, type = NULL, na.rm = TRUE, 
                show_progress = TRUE, min_number_usable_samples = 5L, weighting_unit_type = NULL, min_fraction_usable_samples = 0.95, 
                alternative = "two.sided"), compute_m_out_of_n_bootstrap_confidence_interval = list(alpha = 0.05, 
                B = 501, m = NULL, type = "basic", show_progress = TRUE, min_number_usable_samples = 5L, 
                bootstrap_type = NULL, scaling = "sqrt_n", min_fraction_usable_samples = 0.8, reimpute_missing_vals_each_resample = FALSE), 
            compute_m_out_of_n_bootstrap_two_sided_pval = list(delta = 0, B = 501, m = NULL, type = "centered", 
                show_progress = TRUE, min_number_usable_samples = 5L, bootstrap_type = NULL, scaling = "sqrt_n", 
                min_fraction_usable_samples = 0.8, reimpute_missing_vals_each_resample = FALSE, alternative = "two.sided"), 
            compute_subsampling_confidence_interval = list(alpha = 0.05, B = 501, b = NULL, type = "basic", 
                show_progress = TRUE, min_number_usable_samples = 5L, subsampling_type = NULL, scaling = "sqrt_n", 
                min_fraction_usable_samples = 0.8, reimpute_missing_vals_each_resample = FALSE), compute_subsampling_two_sided_pval = list(
                delta = 0, B = 501, b = NULL, type = "centered", show_progress = TRUE, min_number_usable_samples = 5L, 
                subsampling_type = NULL, scaling = "sqrt_n", min_fraction_usable_samples = 0.8, reimpute_missing_vals_each_resample = FALSE, 
                alternative = "two.sided"), compute_subsampling_sensitivity = list(B = 251, alpha = 0.05, 
                subsampling_type = NULL, scaling = "sqrt_n", show_progress = TRUE, reimpute_missing_vals_each_resample = FALSE), 
            compute_rand_confidence_interval = list(alpha = 0.05, r = 501, pval_epsilon = 0.005, show_progress = TRUE, 
                type = NULL, ci_search_control = NULL), compute_rand_two_sided_pval = list(r = 501, delta = 0, 
                na.rm = TRUE, show_progress = TRUE, permutations = NULL, type = NULL, alternative = "two.sided"), 
            compute_rand_bootstrap_confidence_interval = list(alpha = 0.05, B = 501, pval_epsilon = 0.005, 
                show_progress = TRUE, bootstrap_type = NULL, type = "percentile", reimpute_missing_vals_each_resample = FALSE), 
            compute_rand_bootstrap_two_sided_pval = list(B = 501, delta = 0, na.rm = TRUE, show_progress = TRUE, 
                bootstrap_type = NULL, type = "percentile", min_fraction_usable_samples = 0.95, reimpute_missing_vals_each_resample = FALSE, 
                alternative = "two.sided"), compute_exact_confidence_interval = list(), compute_exact_two_sided_pval_for_treatment_effect = list(), 
            compute_lik_ratio_bootstrap_confidence_interval = list(alpha = 0.05, B = 199, show_progress = FALSE, 
                min_number_usable_samples = 5L, max_attempts_per_replicate = 2L), compute_lik_ratio_bootstrap_two_sided_pval = list(
                delta = 0, B = 199, show_progress = FALSE, min_number_usable_samples = 5L, max_attempts_per_replicate = 2L), 
            compute_param_bootstrap_confidence_interval = list(alpha = 0.05, B = 199, show_progress = FALSE, 
                min_number_usable_samples = 5L, max_attempts_per_replicate = 2L), compute_param_bootstrap_pval = list(
                delta = "<required>", B = 199, show_progress = FALSE, min_number_usable_samples = 5L, 
                max_attempts_per_replicate = 2L), compute_param_bootstrap_estimate = list(B = 199, show_progress = FALSE, 
                min_number_usable_samples = 5L, max_attempts_per_replicate = 2L), compute_lik_ratio_bartlett_confidence_interval = list(
                alpha = 0.05, B = 99), compute_lik_ratio_bartlett_two_sided_pval = list(delta = 0, B = 99), 
            compute_lik_ratio_bartlett_approx_confidence_interval = list(alpha = 0.05, B = 99), compute_lik_ratio_bartlett_approx_two_sided_pval = list(
                delta = 0, B = 99), compute_jackknife_std_error = list(unit = "auto"), compute_jackknife_estimate = list(
                unit = "auto"), compute_jackknife_bias_estimate = list(unit = "auto"), compute_jackknife_wald_confidence_interval = list(
                alpha = 0.05, unit = "auto"), compute_jackknife_wald_two_sided_pval = list(delta = 0, 
                unit = "auto"), approximate_bootstrap_distribution_beta_hat_T = list(B = 501, show_progress = TRUE, 
                bootstrap_type = NULL, reimpute_missing_vals_each_resample = FALSE), approximate_bayesian_bootstrap_distribution_beta_hat_T = list(
                B = 501, show_progress = TRUE, weighting_unit_type = NULL), approximate_m_out_of_n_bootstrap_distribution_beta_hat_T = list(
                B = 501, m = NULL, show_progress = TRUE, bootstrap_type = NULL, scaling = "sqrt_n", reimpute_missing_vals_each_resample = FALSE), 
            approximate_subsampling_distribution_beta_hat_T = list(B = 501, b = NULL, show_progress = TRUE, 
                subsampling_type = NULL, scaling = "sqrt_n", reimpute_missing_vals_each_resample = FALSE), 
            approximate_rand_bootstrap_distribution_beta_hat_T = list(B = 501, delta = 0, show_progress = TRUE, 
                bootstrap_type = NULL, reimpute_missing_vals_each_resample = FALSE), approximate_randomization_distribution_beta_hat_T = list(
                r = 501, delta = 0, show_progress = TRUE, permutations = NULL), approximate_jackknife_distribution_beta_hat_T = list(
                unit = "auto")), no_effect_by_estimand = list(conditional = 0, marginal_mean_diff = 0, 
            marginal_ratio = 0), rand_bootstrap_ci_types = c("percentile", "studentized", "symmetric-percentile-t", 
        "smoothed"), rand_bootstrap_pval_types = c("percentile", "studentized", "symmetric-percentile-t", 
        "smoothed"), rand_ci_types = "standard", rand_pval_has_alternative = TRUE, rand_pval_has_type = TRUE, 
        rand_pval_types = c("standard", "Zhang"), response_types = "count", subsampling_ci_types = "basic", 
        subsampling_pval_types = "centered", testing_types = c("wald", "score", "gradient", "lik_ratio", 
        "lik_ratio_bartlett_approx"), testing_types_by_estimand = list(marginal_mean_diff = "wald", marginal_ratio = "wald"), 
        wald_df_types = "class_default", wald_se_types = "class_default", wald_unavailable = FALSE), 
    InferenceCountKKCondPoissonOneLik = list(asymp_native = FALSE, bayesian_bootstrap_ci_types = c("percentile", 
    "basic", "wald", "studentized", "bootstrap-t", "bca"), bayesian_bootstrap_pval_types = c("percentile", 
    "symmetric", "wald", "studentized", "bootstrap-t", "bca"), bootstrap_ci_type_methods = character(0), 
        capabilities = c("bartlett_approximation", "bayesian_bootstrap", "jackknife", "kk_passthrough", 
        "likelihood_tests", "parametric_likelihood_bootstrap", "randomization_ci", "randomization_test", 
        "wald"), default_procedure = "wald", default_se_procedure = "wald", delta_shift_by_estimand = list(
            conditional = TRUE), estimands = "conditional", estimate_types = c("raw", "param_bootstrap", 
        "jackknife_bc"), has_log_rank_test = FALSE, information = c("auto", "observed"), jackknife_units = c("observation", 
        "block", "cluster", "pair", "matched_set", "permuted_block", "observation_within_block"), likelihood_test_variance_default = "model", 
        likelihood_test_variances = "model", method_defaults = list(compute_wald_confidence_interval = list(
            alpha = 0.05), compute_wald_two_sided_pval = list(delta = 0), compute_asymp_confidence_interval = list(
            alpha = 0.05), compute_asymp_two_sided_pval = list(delta = 0), compute_bootstrap_confidence_interval = list(), 
            compute_bootstrap_two_sided_pval = list(), compute_bayesian_bootstrap_confidence_interval = list(
                alpha = 0.05, B = 501, type = NULL, na.rm = TRUE, show_progress = TRUE, min_number_usable_samples = 5L, 
                weighting_unit_type = NULL), compute_bayesian_bootstrap_two_sided_pval = list(delta = 0, 
                B = 501, type = NULL, na.rm = FALSE, show_progress = TRUE, min_number_usable_samples = 5L, 
                weighting_unit_type = NULL, min_fraction_usable_samples = 0.95, alternative = "two.sided"), 
            compute_m_out_of_n_bootstrap_confidence_interval = list(), compute_m_out_of_n_bootstrap_two_sided_pval = list(), 
            compute_subsampling_confidence_interval = list(), compute_subsampling_two_sided_pval = list(), 
            compute_subsampling_sensitivity = list(), compute_rand_confidence_interval = list(alpha = 0.05, 
                r = 501, pval_epsilon = 0.005, show_progress = TRUE, type = NULL, ci_search_control = NULL), 
            compute_rand_two_sided_pval = list(r = 501, delta = 0, na.rm = TRUE, show_progress = TRUE, 
                permutations = NULL, alternative = "two.sided"), compute_rand_bootstrap_confidence_interval = list(), 
            compute_rand_bootstrap_two_sided_pval = list(), compute_exact_confidence_interval = list(), 
            compute_exact_two_sided_pval_for_treatment_effect = list(), compute_lik_ratio_bootstrap_confidence_interval = list(
                alpha = 0.05, B = 199, show_progress = FALSE, min_number_usable_samples = 5L, max_attempts_per_replicate = 2L), 
            compute_lik_ratio_bootstrap_two_sided_pval = list(delta = 0, B = 199, show_progress = FALSE, 
                min_number_usable_samples = 5L, max_attempts_per_replicate = 2L), compute_param_bootstrap_confidence_interval = list(
                alpha = 0.05, B = 199, show_progress = FALSE, min_number_usable_samples = 5L, max_attempts_per_replicate = 2L), 
            compute_param_bootstrap_pval = list(delta = "<required>", B = 199, show_progress = FALSE, 
                min_number_usable_samples = 5L, max_attempts_per_replicate = 2L), compute_param_bootstrap_estimate = list(
                B = 199, show_progress = FALSE, min_number_usable_samples = 5L, max_attempts_per_replicate = 2L), 
            compute_lik_ratio_bartlett_confidence_interval = list(alpha = 0.05, B = 99), compute_lik_ratio_bartlett_two_sided_pval = list(
                delta = 0, B = 99), compute_lik_ratio_bartlett_approx_confidence_interval = list(alpha = 0.05, 
                B = 99), compute_lik_ratio_bartlett_approx_two_sided_pval = list(delta = 0, B = 99), 
            compute_jackknife_std_error = list(unit = "auto"), compute_jackknife_estimate = list(unit = "auto"), 
            compute_jackknife_bias_estimate = list(unit = "auto"), compute_jackknife_wald_confidence_interval = list(
                alpha = 0.05, unit = "auto"), compute_jackknife_wald_two_sided_pval = list(delta = 0, 
                unit = "auto"), approximate_bootstrap_distribution_beta_hat_T = list(B = 501, show_progress = TRUE, 
                bootstrap_type = NULL, reimpute_missing_vals_each_resample = FALSE), approximate_bayesian_bootstrap_distribution_beta_hat_T = list(
                B = 501, show_progress = TRUE, weighting_unit_type = NULL), approximate_m_out_of_n_bootstrap_distribution_beta_hat_T = list(), 
            approximate_subsampling_distribution_beta_hat_T = list(), approximate_rand_bootstrap_distribution_beta_hat_T = list(), 
            approximate_randomization_distribution_beta_hat_T = list(r = 501, delta = 0, show_progress = TRUE, 
                permutations = NULL), approximate_jackknife_distribution_beta_hat_T = list(unit = "auto")), 
        no_effect_by_estimand = list(conditional = 0), rand_ci_types = "standard", rand_pval_has_alternative = TRUE, 
        rand_pval_has_type = FALSE, rand_pval_types = "standard", response_types = "count", testing_types = c("wald", 
        "score", "gradient", "lik_ratio", "lik_ratio_bartlett_approx_design_conservative", "lik_ratio_bartlett_approx"
        ), wald_df_types = "class_default", wald_se_types = c("class_default", "jackknife"), wald_unavailable = FALSE), 
    InferenceCountKKGLMM = list(asymp_native = FALSE, bayesian_bootstrap_ci_types = c("percentile", "basic", 
    "wald", "studentized", "bootstrap-t", "bca"), bayesian_bootstrap_pval_types = c("percentile", "symmetric", 
    "wald", "studentized", "bootstrap-t", "bca"), bootstrap_ci_type_methods = character(0), capabilities = c("bartlett_approximation", 
    "bayesian_bootstrap", "jackknife", "kk_glmm", "likelihood_tests", "parametric_likelihood_bootstrap", 
    "randomization_ci", "randomization_test", "wald"), default_procedure = "wald", default_se_procedure = "wald", 
        delta_shift_by_estimand = list(conditional = TRUE), estimands = "conditional", estimate_types = c("raw", 
        "param_bootstrap", "jackknife_bc"), has_log_rank_test = FALSE, information = c("auto", "observed"
        ), jackknife_units = c("observation", "block", "cluster", "pair", "matched_set", "permuted_block", 
        "observation_within_block"), likelihood_test_variance_default = "model", likelihood_test_variances = "model", 
        method_defaults = list(compute_wald_confidence_interval = list(alpha = 0.05), compute_wald_two_sided_pval = list(
            delta = 0), compute_asymp_confidence_interval = list(alpha = 0.05), compute_asymp_two_sided_pval = list(
            delta = 0), compute_bootstrap_confidence_interval = list(), compute_bootstrap_two_sided_pval = list(), 
            compute_bayesian_bootstrap_confidence_interval = list(alpha = 0.05, B = 501, type = NULL, 
                na.rm = TRUE, show_progress = TRUE, min_number_usable_samples = 5L, weighting_unit_type = NULL), 
            compute_bayesian_bootstrap_two_sided_pval = list(delta = 0, B = 501, type = NULL, na.rm = FALSE, 
                show_progress = TRUE, min_number_usable_samples = 5L, weighting_unit_type = NULL, min_fraction_usable_samples = 0.95, 
                alternative = "two.sided"), compute_m_out_of_n_bootstrap_confidence_interval = list(), 
            compute_m_out_of_n_bootstrap_two_sided_pval = list(), compute_subsampling_confidence_interval = list(), 
            compute_subsampling_two_sided_pval = list(), compute_subsampling_sensitivity = list(), compute_rand_confidence_interval = list(
                alpha = 0.05, r = 501, pval_epsilon = 0.005, show_progress = TRUE, type = NULL, ci_search_control = NULL), 
            compute_rand_two_sided_pval = list(r = 501, delta = 0, na.rm = TRUE, show_progress = TRUE, 
                permutations = NULL, alternative = "two.sided"), compute_rand_bootstrap_confidence_interval = list(), 
            compute_rand_bootstrap_two_sided_pval = list(), compute_exact_confidence_interval = list(), 
            compute_exact_two_sided_pval_for_treatment_effect = list(), compute_lik_ratio_bootstrap_confidence_interval = list(
                alpha = 0.05, B = 199, show_progress = FALSE, min_number_usable_samples = 5L, max_attempts_per_replicate = 2L), 
            compute_lik_ratio_bootstrap_two_sided_pval = list(delta = 0, B = 199, show_progress = FALSE, 
                min_number_usable_samples = 5L, max_attempts_per_replicate = 2L), compute_param_bootstrap_confidence_interval = list(
                alpha = 0.05, B = 199, show_progress = FALSE, min_number_usable_samples = 5L, max_attempts_per_replicate = 2L), 
            compute_param_bootstrap_pval = list(delta = "<required>", B = 199, show_progress = FALSE, 
                min_number_usable_samples = 5L, max_attempts_per_replicate = 2L), compute_param_bootstrap_estimate = list(
                B = 199, show_progress = FALSE, min_number_usable_samples = 5L, max_attempts_per_replicate = 2L), 
            compute_lik_ratio_bartlett_confidence_interval = list(alpha = 0.05, B = 99), compute_lik_ratio_bartlett_two_sided_pval = list(
                delta = 0, B = 99), compute_lik_ratio_bartlett_approx_confidence_interval = list(alpha = 0.05, 
                B = 99), compute_lik_ratio_bartlett_approx_two_sided_pval = list(delta = 0, B = 99), 
            compute_jackknife_std_error = list(unit = "auto"), compute_jackknife_estimate = list(unit = "auto"), 
            compute_jackknife_bias_estimate = list(unit = "auto"), compute_jackknife_wald_confidence_interval = list(
                alpha = 0.05, unit = "auto"), compute_jackknife_wald_two_sided_pval = list(delta = 0, 
                unit = "auto"), approximate_bootstrap_distribution_beta_hat_T = list(), approximate_bayesian_bootstrap_distribution_beta_hat_T = list(
                B = 501, show_progress = TRUE, weighting_unit_type = NULL), approximate_m_out_of_n_bootstrap_distribution_beta_hat_T = list(), 
            approximate_subsampling_distribution_beta_hat_T = list(), approximate_rand_bootstrap_distribution_beta_hat_T = list(), 
            approximate_randomization_distribution_beta_hat_T = list(r = 501, delta = 0, show_progress = TRUE, 
                permutations = NULL), approximate_jackknife_distribution_beta_hat_T = list(unit = "auto")), 
        no_effect_by_estimand = list(conditional = 0), rand_ci_types = "standard", rand_pval_has_alternative = TRUE, 
        rand_pval_has_type = FALSE, rand_pval_types = "standard", response_types = "count", testing_types = c("wald", 
        "score", "lik_ratio", "gradient", "lik_ratio_bartlett_approx"), wald_df_types = "class_default", 
        wald_se_types = c("class_default", "jackknife"), wald_unavailable = FALSE), InferenceCountKKHurdlePoissonIVWC = list(
        asymp_native = FALSE, bayesian_bootstrap_ci_types = c("percentile", "basic", "wald", "studentized", 
        "bootstrap-t", "bca"), bayesian_bootstrap_pval_types = c("percentile", "symmetric", "wald", "studentized", 
        "bootstrap-t", "bca"), bootstrap_ci_type_methods = character(0), capabilities = c("bayesian_bootstrap", 
        "jackknife", "kk_passthrough", "randomization_ci", "randomization_test", "wald"), default_procedure = "wald", 
        default_se_procedure = "wald", delta_shift_by_estimand = list(conditional = TRUE), estimands = "conditional", 
        estimate_types = c("raw", "jackknife_bc"), has_log_rank_test = FALSE, jackknife_units = c("observation", 
        "block", "cluster", "pair", "matched_set", "permuted_block", "observation_within_block"), method_defaults = list(
            compute_wald_confidence_interval = list(alpha = 0.05), compute_wald_two_sided_pval = list(
                delta = 0), compute_asymp_confidence_interval = list(alpha = 0.05), compute_asymp_two_sided_pval = list(
                delta = 0), compute_bootstrap_confidence_interval = list(), compute_bootstrap_two_sided_pval = list(), 
            compute_bayesian_bootstrap_confidence_interval = list(alpha = 0.05, B = 501, type = NULL, 
                na.rm = TRUE, show_progress = TRUE, min_number_usable_samples = 5L, weighting_unit_type = NULL), 
            compute_bayesian_bootstrap_two_sided_pval = list(delta = 0, B = 501, type = NULL, na.rm = FALSE, 
                show_progress = TRUE, min_number_usable_samples = 5L, weighting_unit_type = NULL, min_fraction_usable_samples = 0.95, 
                alternative = "two.sided"), compute_m_out_of_n_bootstrap_confidence_interval = list(), 
            compute_m_out_of_n_bootstrap_two_sided_pval = list(), compute_subsampling_confidence_interval = list(), 
            compute_subsampling_two_sided_pval = list(), compute_subsampling_sensitivity = list(), compute_rand_confidence_interval = list(
                alpha = 0.05, r = 501, pval_epsilon = 0.005, show_progress = TRUE, type = NULL, ci_search_control = NULL), 
            compute_rand_two_sided_pval = list(r = 501, delta = 0, na.rm = TRUE, show_progress = TRUE, 
                permutations = NULL, alternative = "two.sided"), compute_rand_bootstrap_confidence_interval = list(), 
            compute_rand_bootstrap_two_sided_pval = list(), compute_exact_confidence_interval = list(), 
            compute_exact_two_sided_pval_for_treatment_effect = list(), compute_jackknife_std_error = list(
                unit = "auto"), compute_jackknife_estimate = list(unit = "auto"), compute_jackknife_bias_estimate = list(
                unit = "auto"), compute_jackknife_wald_confidence_interval = list(alpha = 0.05, unit = "auto"), 
            compute_jackknife_wald_two_sided_pval = list(delta = 0, unit = "auto"), approximate_bootstrap_distribution_beta_hat_T = list(
                B = 501, show_progress = TRUE, bootstrap_type = NULL, reimpute_missing_vals_each_resample = FALSE), 
            approximate_bayesian_bootstrap_distribution_beta_hat_T = list(B = 501, show_progress = TRUE, 
                weighting_unit_type = NULL), approximate_m_out_of_n_bootstrap_distribution_beta_hat_T = list(), 
            approximate_subsampling_distribution_beta_hat_T = list(), approximate_rand_bootstrap_distribution_beta_hat_T = list(), 
            approximate_randomization_distribution_beta_hat_T = list(r = 501, delta = 0, show_progress = TRUE, 
                permutations = NULL), approximate_jackknife_distribution_beta_hat_T = list(unit = "auto")), 
        no_effect_by_estimand = list(conditional = 0), rand_ci_types = "standard", rand_pval_has_alternative = TRUE, 
        rand_pval_has_type = FALSE, rand_pval_types = "standard", response_types = "count", testing_types = "wald", 
        wald_df_types = "class_default", wald_se_types = c("class_default", "jackknife"), wald_unavailable = FALSE), 
    InferenceCountKKHurdlePoissonOneLik = list(asymp_native = FALSE, bayesian_bootstrap_ci_types = c("percentile", 
    "basic", "wald", "studentized", "bootstrap-t", "bca"), bayesian_bootstrap_pval_types = c("percentile", 
    "symmetric", "wald", "studentized", "bootstrap-t", "bca"), bootstrap_ci_type_methods = character(0), 
        capabilities = c("bartlett_approximation", "bayesian_bootstrap", "jackknife", "kk_passthrough", 
        "likelihood_tests", "parametric_likelihood_bootstrap", "randomization_ci", "randomization_test", 
        "wald"), default_procedure = "wald", default_se_procedure = "wald", delta_shift_by_estimand = list(
            conditional = TRUE), estimands = "conditional", estimate_types = c("raw", "param_bootstrap", 
        "jackknife_bc"), has_log_rank_test = FALSE, information = c("auto", "observed"), jackknife_units = c("observation", 
        "block", "cluster", "pair", "matched_set", "permuted_block", "observation_within_block"), likelihood_test_variance_default = "model", 
        likelihood_test_variances = "model", method_defaults = list(compute_wald_confidence_interval = list(
            alpha = 0.05), compute_wald_two_sided_pval = list(delta = 0), compute_asymp_confidence_interval = list(
            alpha = 0.05), compute_asymp_two_sided_pval = list(delta = 0), compute_bootstrap_confidence_interval = list(), 
            compute_bootstrap_two_sided_pval = list(), compute_bayesian_bootstrap_confidence_interval = list(
                alpha = 0.05, B = 501, type = NULL, na.rm = TRUE, show_progress = TRUE, min_number_usable_samples = 5L, 
                weighting_unit_type = NULL), compute_bayesian_bootstrap_two_sided_pval = list(delta = 0, 
                B = 501, type = NULL, na.rm = FALSE, show_progress = TRUE, min_number_usable_samples = 5L, 
                weighting_unit_type = NULL, min_fraction_usable_samples = 0.95, alternative = "two.sided"), 
            compute_m_out_of_n_bootstrap_confidence_interval = list(), compute_m_out_of_n_bootstrap_two_sided_pval = list(), 
            compute_subsampling_confidence_interval = list(), compute_subsampling_two_sided_pval = list(), 
            compute_subsampling_sensitivity = list(), compute_rand_confidence_interval = list(alpha = 0.05, 
                r = 501, pval_epsilon = 0.005, show_progress = TRUE, type = NULL, ci_search_control = NULL), 
            compute_rand_two_sided_pval = list(r = 501, delta = 0, na.rm = TRUE, show_progress = TRUE, 
                permutations = NULL, alternative = "two.sided"), compute_rand_bootstrap_confidence_interval = list(), 
            compute_rand_bootstrap_two_sided_pval = list(), compute_exact_confidence_interval = list(), 
            compute_exact_two_sided_pval_for_treatment_effect = list(), compute_lik_ratio_bootstrap_confidence_interval = list(
                alpha = 0.05, B = 199, show_progress = FALSE, min_number_usable_samples = 5L, max_attempts_per_replicate = 2L), 
            compute_lik_ratio_bootstrap_two_sided_pval = list(delta = 0, B = 199, show_progress = FALSE, 
                min_number_usable_samples = 5L, max_attempts_per_replicate = 2L), compute_param_bootstrap_confidence_interval = list(
                alpha = 0.05, B = 199, show_progress = FALSE, min_number_usable_samples = 5L, max_attempts_per_replicate = 2L), 
            compute_param_bootstrap_pval = list(delta = "<required>", B = 199, show_progress = FALSE, 
                min_number_usable_samples = 5L, max_attempts_per_replicate = 2L), compute_param_bootstrap_estimate = list(
                B = 199, show_progress = FALSE, min_number_usable_samples = 5L, max_attempts_per_replicate = 2L), 
            compute_lik_ratio_bartlett_confidence_interval = list(alpha = 0.05, B = 99), compute_lik_ratio_bartlett_two_sided_pval = list(
                delta = 0, B = 99), compute_lik_ratio_bartlett_approx_confidence_interval = list(alpha = 0.05, 
                B = 99), compute_lik_ratio_bartlett_approx_two_sided_pval = list(delta = 0, B = 99), 
            compute_jackknife_std_error = list(unit = "auto"), compute_jackknife_estimate = list(unit = "auto"), 
            compute_jackknife_bias_estimate = list(unit = "auto"), compute_jackknife_wald_confidence_interval = list(
                alpha = 0.05, unit = "auto"), compute_jackknife_wald_two_sided_pval = list(delta = 0, 
                unit = "auto"), approximate_bootstrap_distribution_beta_hat_T = list(B = 501, show_progress = TRUE, 
                bootstrap_type = NULL, reimpute_missing_vals_each_resample = FALSE), approximate_bayesian_bootstrap_distribution_beta_hat_T = list(
                B = 501, show_progress = TRUE, weighting_unit_type = NULL), approximate_m_out_of_n_bootstrap_distribution_beta_hat_T = list(), 
            approximate_subsampling_distribution_beta_hat_T = list(), approximate_rand_bootstrap_distribution_beta_hat_T = list(), 
            approximate_randomization_distribution_beta_hat_T = list(r = 501, delta = 0, show_progress = TRUE, 
                permutations = NULL), approximate_jackknife_distribution_beta_hat_T = list(unit = "auto")), 
        no_effect_by_estimand = list(conditional = 0), rand_ci_types = "standard", rand_pval_has_alternative = TRUE, 
        rand_pval_has_type = FALSE, rand_pval_types = "standard", response_types = "count", testing_types = c("wald", 
        "score", "gradient", "lik_ratio", "lik_ratio_bartlett_approx_design_conservative", "lik_ratio_bartlett_approx"
        ), wald_df_types = "class_default", wald_se_types = c("class_default", "jackknife"), wald_unavailable = FALSE), 
    InferenceCountNegBin = list(asymp_native = FALSE, bayesian_bootstrap_ci_types = c("percentile", "basic", 
    "wald", "studentized", "bootstrap-t", "bca"), bayesian_bootstrap_pval_types = c("percentile", "symmetric", 
    "wald", "studentized", "bootstrap-t", "bca"), bootstrap_ci_type_methods = character(0), bootstrap_ci_types = c("percentile", 
    "basic", "studentized", "bootstrap-t", "symmetric-percentile-t", "bca", "prepivoted", "double-bootstrap", 
    "calibrated", "smoothed"), bootstrap_pval_types = c("percentile", "symmetric", "studentized", "bootstrap-t", 
    "bca"), capabilities = c("bartlett_approximation", "bayesian_bootstrap", "count_likelihood_plumbing", 
    "likelihood_tests", "nonparametric_bootstrap", "parametric_likelihood_bootstrap", "randomization_bootstrap", 
    "randomization_bootstrap_ci", "randomization_ci", "randomization_test", "wald"), default_procedure = "wald", 
        default_se_procedure = "wald", delta_shift_by_estimand = list(conditional = TRUE), estimands = "conditional", 
        estimate_types = c("raw", "param_bootstrap"), has_log_rank_test = FALSE, information = c("auto", 
        "observed"), likelihood_test_variance_default = "model", likelihood_test_variances = "model", 
        m_out_of_n_ci_types = "basic", m_out_of_n_pval_types = "centered", method_defaults = list(compute_wald_confidence_interval = list(
            alpha = 0.05), compute_wald_two_sided_pval = list(delta = 0), compute_asymp_confidence_interval = list(
            alpha = 0.05), compute_asymp_two_sided_pval = list(delta = 0), compute_bootstrap_confidence_interval = list(
            alpha = 0.05, B = 501, type = NULL, na.rm = TRUE, show_progress = TRUE, min_number_usable_samples = 5L, 
            reimpute_missing_vals_each_resample = FALSE, bootstrap_type = NULL), compute_bootstrap_two_sided_pval = list(
            delta = 0, B = 501, type = NULL, na.rm = FALSE, show_progress = TRUE, min_number_usable_samples = 5L, 
            min_fraction_usable_samples = 0.95, reimpute_missing_vals_each_resample = FALSE, alternative = "two.sided", 
            bootstrap_type = NULL), compute_bayesian_bootstrap_confidence_interval = list(alpha = 0.05, 
            B = 501, type = NULL, na.rm = TRUE, show_progress = TRUE, min_number_usable_samples = 5L, 
            weighting_unit_type = NULL), compute_bayesian_bootstrap_two_sided_pval = list(delta = 0, 
            B = 501, type = NULL, na.rm = FALSE, show_progress = TRUE, min_number_usable_samples = 5L, 
            weighting_unit_type = NULL, min_fraction_usable_samples = 0.95, alternative = "two.sided"), 
            compute_m_out_of_n_bootstrap_confidence_interval = list(alpha = 0.05, B = 501, m = NULL, 
                type = "basic", show_progress = TRUE, min_number_usable_samples = 5L, bootstrap_type = NULL, 
                scaling = "sqrt_n", min_fraction_usable_samples = 0.8, reimpute_missing_vals_each_resample = FALSE), 
            compute_m_out_of_n_bootstrap_two_sided_pval = list(delta = 0, B = 501, m = NULL, type = "centered", 
                show_progress = TRUE, min_number_usable_samples = 5L, bootstrap_type = NULL, scaling = "sqrt_n", 
                min_fraction_usable_samples = 0.8, reimpute_missing_vals_each_resample = FALSE, alternative = "two.sided"), 
            compute_subsampling_confidence_interval = list(alpha = 0.05, B = 501, b = NULL, type = "basic", 
                show_progress = TRUE, min_number_usable_samples = 5L, subsampling_type = NULL, scaling = "sqrt_n", 
                min_fraction_usable_samples = 0.8, reimpute_missing_vals_each_resample = FALSE), compute_subsampling_two_sided_pval = list(
                delta = 0, B = 501, b = NULL, type = "centered", show_progress = TRUE, min_number_usable_samples = 5L, 
                subsampling_type = NULL, scaling = "sqrt_n", min_fraction_usable_samples = 0.8, reimpute_missing_vals_each_resample = FALSE, 
                alternative = "two.sided"), compute_subsampling_sensitivity = list(B = 251, alpha = 0.05, 
                subsampling_type = NULL, scaling = "sqrt_n", show_progress = TRUE, reimpute_missing_vals_each_resample = FALSE), 
            compute_rand_confidence_interval = list(alpha = 0.05, r = 501, pval_epsilon = 0.005, show_progress = TRUE, 
                type = NULL, ci_search_control = NULL), compute_rand_two_sided_pval = list(r = 501, delta = 0, 
                na.rm = TRUE, show_progress = TRUE, permutations = NULL, type = NULL, alternative = "two.sided"), 
            compute_rand_bootstrap_confidence_interval = list(alpha = 0.05, B = 501, pval_epsilon = 0.005, 
                show_progress = TRUE, bootstrap_type = NULL, type = "percentile", reimpute_missing_vals_each_resample = FALSE), 
            compute_rand_bootstrap_two_sided_pval = list(B = 501, delta = 0, na.rm = TRUE, show_progress = TRUE, 
                bootstrap_type = NULL, type = "percentile", min_fraction_usable_samples = 0.95, reimpute_missing_vals_each_resample = FALSE, 
                alternative = "two.sided"), compute_exact_confidence_interval = list(), compute_exact_two_sided_pval_for_treatment_effect = list(), 
            compute_lik_ratio_bootstrap_confidence_interval = list(alpha = 0.05, B = 199, show_progress = FALSE, 
                min_number_usable_samples = 5L, max_attempts_per_replicate = 2L), compute_lik_ratio_bootstrap_two_sided_pval = list(
                delta = 0, B = 199, show_progress = FALSE, min_number_usable_samples = 5L, max_attempts_per_replicate = 2L), 
            compute_param_bootstrap_confidence_interval = list(alpha = 0.05, B = 199, show_progress = FALSE, 
                min_number_usable_samples = 5L, max_attempts_per_replicate = 2L), compute_param_bootstrap_pval = list(
                delta = "<required>", B = 199, show_progress = FALSE, min_number_usable_samples = 5L, 
                max_attempts_per_replicate = 2L), compute_param_bootstrap_estimate = list(B = 199, show_progress = FALSE, 
                min_number_usable_samples = 5L, max_attempts_per_replicate = 2L), compute_lik_ratio_bartlett_confidence_interval = list(
                alpha = 0.05, B = 99), compute_lik_ratio_bartlett_two_sided_pval = list(delta = 0, B = 99), 
            compute_lik_ratio_bartlett_approx_confidence_interval = list(alpha = 0.05, B = 99), compute_lik_ratio_bartlett_approx_two_sided_pval = list(
                delta = 0, B = 99), compute_jackknife_std_error = list(unit = "auto"), compute_jackknife_estimate = list(
                unit = "auto"), compute_jackknife_bias_estimate = list(unit = "auto"), compute_jackknife_wald_confidence_interval = list(
                alpha = 0.05, unit = "auto"), compute_jackknife_wald_two_sided_pval = list(delta = 0, 
                unit = "auto"), approximate_bootstrap_distribution_beta_hat_T = list(B = 501, show_progress = TRUE, 
                bootstrap_type = NULL, reimpute_missing_vals_each_resample = FALSE), approximate_bayesian_bootstrap_distribution_beta_hat_T = list(
                B = 501, show_progress = TRUE, weighting_unit_type = NULL), approximate_m_out_of_n_bootstrap_distribution_beta_hat_T = list(
                B = 501, m = NULL, show_progress = TRUE, bootstrap_type = NULL, scaling = "sqrt_n", reimpute_missing_vals_each_resample = FALSE), 
            approximate_subsampling_distribution_beta_hat_T = list(B = 501, b = NULL, show_progress = TRUE, 
                subsampling_type = NULL, scaling = "sqrt_n", reimpute_missing_vals_each_resample = FALSE), 
            approximate_rand_bootstrap_distribution_beta_hat_T = list(B = 501, delta = 0, show_progress = TRUE, 
                bootstrap_type = NULL, reimpute_missing_vals_each_resample = FALSE), approximate_randomization_distribution_beta_hat_T = list(
                r = 501, delta = 0, show_progress = TRUE, permutations = NULL), approximate_jackknife_distribution_beta_hat_T = list(
                unit = "auto")), no_effect_by_estimand = list(conditional = 0), rand_bootstrap_ci_types = c("percentile", 
        "studentized", "symmetric-percentile-t", "smoothed"), rand_bootstrap_pval_types = c("percentile", 
        "studentized", "symmetric-percentile-t", "smoothed"), rand_ci_types = "standard", rand_pval_has_alternative = TRUE, 
        rand_pval_has_type = TRUE, rand_pval_types = c("standard", "Zhang"), response_types = "count", 
        subsampling_ci_types = "basic", subsampling_pval_types = "centered", testing_types = c("wald", 
        "score", "lik_ratio", "gradient", "lik_ratio_bartlett_approx"), wald_df_types = "class_default", 
        wald_se_types = "class_default", wald_unavailable = FALSE), InferenceCountPoisson = list(asymp_native = FALSE, 
        bayesian_bootstrap_ci_types = c("percentile", "basic", "wald", "studentized", "bootstrap-t", 
        "bca"), bayesian_bootstrap_pval_types = c("percentile", "symmetric", "wald", "studentized", "bootstrap-t", 
        "bca"), bootstrap_ci_type_methods = character(0), bootstrap_ci_types = c("percentile", "basic", 
        "studentized", "bootstrap-t", "symmetric-percentile-t", "bca", "prepivoted", "double-bootstrap", 
        "calibrated", "smoothed"), bootstrap_pval_types = c("percentile", "symmetric", "studentized", 
        "bootstrap-t", "bca"), capabilities = c("bartlett_approximation", "bayesian_bootstrap", "count_likelihood_plumbing", 
        "jackknife", "likelihood_tests", "marginal_estimand", "nonparametric_bootstrap", "parametric_likelihood_bootstrap", 
        "randomization_bootstrap", "randomization_bootstrap_ci", "randomization_ci", "randomization_test", 
        "wald"), default_procedure = "wald", default_se_procedure = "wald", delta_shift_by_estimand = list(
            conditional = TRUE, marginal_mean_diff = TRUE, marginal_ratio = TRUE), estimands = c("conditional", 
        "marginal_mean_diff", "marginal_ratio"), estimate_types = c("raw", "param_bootstrap", "jackknife_bc"
        ), has_log_rank_test = FALSE, information = c("auto", "fisher", "observed"), information_by_estimand = list(
            marginal_mean_diff = c("auto", "fisher", "observed"), marginal_ratio = c("auto", "fisher", 
            "observed")), jackknife_units = c("observation", "block", "cluster", "pair", "matched_set", 
        "permuted_block", "observation_within_block"), likelihood_test_variance_default = "model", likelihood_test_variances = "model", 
        m_out_of_n_ci_types = "basic", m_out_of_n_pval_types = "centered", method_defaults = list(compute_wald_confidence_interval = list(
            alpha = 0.05), compute_wald_two_sided_pval = list(delta = 0), compute_asymp_confidence_interval = list(
            alpha = 0.05), compute_asymp_two_sided_pval = list(delta = 0), compute_bootstrap_confidence_interval = list(
            alpha = 0.05, B = 501, type = NULL, na.rm = TRUE, show_progress = TRUE, min_number_usable_samples = 5L, 
            reimpute_missing_vals_each_resample = FALSE, bootstrap_type = NULL), compute_bootstrap_two_sided_pval = list(
            delta = 0, B = 501, type = NULL, na.rm = FALSE, show_progress = TRUE, min_number_usable_samples = 5L, 
            min_fraction_usable_samples = 0.95, reimpute_missing_vals_each_resample = FALSE, alternative = "two.sided", 
            bootstrap_type = NULL), compute_bayesian_bootstrap_confidence_interval = list(alpha = 0.05, 
            B = 501, type = NULL, na.rm = TRUE, show_progress = TRUE, min_number_usable_samples = 5L, 
            weighting_unit_type = NULL), compute_bayesian_bootstrap_two_sided_pval = list(delta = 0, 
            B = 501, type = NULL, na.rm = FALSE, show_progress = TRUE, min_number_usable_samples = 5L, 
            weighting_unit_type = NULL, min_fraction_usable_samples = 0.95, alternative = "two.sided"), 
            compute_m_out_of_n_bootstrap_confidence_interval = list(alpha = 0.05, B = 501, m = NULL, 
                type = "basic", show_progress = TRUE, min_number_usable_samples = 5L, bootstrap_type = NULL, 
                scaling = "sqrt_n", min_fraction_usable_samples = 0.8, reimpute_missing_vals_each_resample = FALSE), 
            compute_m_out_of_n_bootstrap_two_sided_pval = list(delta = 0, B = 501, m = NULL, type = "centered", 
                show_progress = TRUE, min_number_usable_samples = 5L, bootstrap_type = NULL, scaling = "sqrt_n", 
                min_fraction_usable_samples = 0.8, reimpute_missing_vals_each_resample = FALSE, alternative = "two.sided"), 
            compute_subsampling_confidence_interval = list(alpha = 0.05, B = 501, b = NULL, type = "basic", 
                show_progress = TRUE, min_number_usable_samples = 5L, subsampling_type = NULL, scaling = "sqrt_n", 
                min_fraction_usable_samples = 0.8, reimpute_missing_vals_each_resample = FALSE), compute_subsampling_two_sided_pval = list(
                delta = 0, B = 501, b = NULL, type = "centered", show_progress = TRUE, min_number_usable_samples = 5L, 
                subsampling_type = NULL, scaling = "sqrt_n", min_fraction_usable_samples = 0.8, reimpute_missing_vals_each_resample = FALSE, 
                alternative = "two.sided"), compute_subsampling_sensitivity = list(B = 251, alpha = 0.05, 
                subsampling_type = NULL, scaling = "sqrt_n", show_progress = TRUE, reimpute_missing_vals_each_resample = FALSE), 
            compute_rand_confidence_interval = list(alpha = 0.05, r = 501, pval_epsilon = 0.005, show_progress = TRUE, 
                type = NULL, ci_search_control = NULL), compute_rand_two_sided_pval = list(r = 501, delta = 0, 
                na.rm = TRUE, show_progress = TRUE, permutations = NULL, type = NULL, alternative = "two.sided"), 
            compute_rand_bootstrap_confidence_interval = list(alpha = 0.05, B = 501, pval_epsilon = 0.005, 
                show_progress = TRUE, bootstrap_type = NULL, type = "percentile", reimpute_missing_vals_each_resample = FALSE), 
            compute_rand_bootstrap_two_sided_pval = list(B = 501, delta = 0, na.rm = TRUE, show_progress = TRUE, 
                bootstrap_type = NULL, type = "percentile", min_fraction_usable_samples = 0.95, reimpute_missing_vals_each_resample = FALSE, 
                alternative = "two.sided"), compute_exact_confidence_interval = list(), compute_exact_two_sided_pval_for_treatment_effect = list(), 
            compute_lik_ratio_bootstrap_confidence_interval = list(alpha = 0.05, B = 199, show_progress = FALSE, 
                min_number_usable_samples = 5L, max_attempts_per_replicate = 2L), compute_lik_ratio_bootstrap_two_sided_pval = list(
                delta = 0, B = 199, show_progress = FALSE, min_number_usable_samples = 5L, max_attempts_per_replicate = 2L), 
            compute_param_bootstrap_confidence_interval = list(alpha = 0.05, B = 199, show_progress = FALSE, 
                min_number_usable_samples = 5L, max_attempts_per_replicate = 2L), compute_param_bootstrap_pval = list(
                delta = "<required>", B = 199, show_progress = FALSE, min_number_usable_samples = 5L, 
                max_attempts_per_replicate = 2L), compute_param_bootstrap_estimate = list(B = 199, show_progress = FALSE, 
                min_number_usable_samples = 5L, max_attempts_per_replicate = 2L), compute_lik_ratio_bartlett_confidence_interval = list(
                alpha = 0.05, B = 99), compute_lik_ratio_bartlett_two_sided_pval = list(delta = 0, B = 99), 
            compute_lik_ratio_bartlett_approx_confidence_interval = list(alpha = 0.05, B = 99), compute_lik_ratio_bartlett_approx_two_sided_pval = list(
                delta = 0, B = 99), compute_jackknife_std_error = list(unit = "auto"), compute_jackknife_estimate = list(
                unit = "auto"), compute_jackknife_bias_estimate = list(unit = "auto"), compute_jackknife_wald_confidence_interval = list(
                alpha = 0.05, unit = "auto"), compute_jackknife_wald_two_sided_pval = list(delta = 0, 
                unit = "auto"), approximate_bootstrap_distribution_beta_hat_T = list(B = 501, show_progress = TRUE, 
                bootstrap_type = NULL, reimpute_missing_vals_each_resample = FALSE), approximate_bayesian_bootstrap_distribution_beta_hat_T = list(
                B = 501, show_progress = TRUE, weighting_unit_type = NULL), approximate_m_out_of_n_bootstrap_distribution_beta_hat_T = list(
                B = 501, m = NULL, show_progress = TRUE, bootstrap_type = NULL, scaling = "sqrt_n", reimpute_missing_vals_each_resample = FALSE), 
            approximate_subsampling_distribution_beta_hat_T = list(B = 501, b = NULL, show_progress = TRUE, 
                subsampling_type = NULL, scaling = "sqrt_n", reimpute_missing_vals_each_resample = FALSE), 
            approximate_rand_bootstrap_distribution_beta_hat_T = list(B = 501, delta = 0, show_progress = TRUE, 
                bootstrap_type = NULL, reimpute_missing_vals_each_resample = FALSE), approximate_randomization_distribution_beta_hat_T = list(
                r = 501, delta = 0, show_progress = TRUE, permutations = NULL), approximate_jackknife_distribution_beta_hat_T = list(
                unit = "auto")), no_effect_by_estimand = list(conditional = 0, marginal_mean_diff = 0, 
            marginal_ratio = 0), rand_bootstrap_ci_types = c("percentile", "studentized", "symmetric-percentile-t", 
        "smoothed"), rand_bootstrap_pval_types = c("percentile", "studentized", "symmetric-percentile-t", 
        "smoothed"), rand_ci_types = "standard", rand_pval_has_alternative = TRUE, rand_pval_has_type = TRUE, 
        rand_pval_types = c("standard", "Zhang"), response_types = "count", subsampling_ci_types = "basic", 
        subsampling_pval_types = "centered", testing_types = c("wald", "score", "gradient", "lik_ratio", 
        "lik_ratio_bartlett_approx_design_conservative", "lik_ratio_bartlett_approx"), testing_types_by_estimand = list(
            marginal_mean_diff = "wald", marginal_ratio = "wald"), wald_df_types = "class_default", wald_se_types = c("class_default", 
        "jackknife"), wald_unavailable = FALSE), InferenceCountPoissonKKGEE = list(asymp_native = FALSE, 
        bayesian_bootstrap_ci_types = c("percentile", "basic", "wald", "studentized", "bootstrap-t", 
        "bca"), bayesian_bootstrap_pval_types = c("percentile", "symmetric", "wald", "studentized", "bootstrap-t", 
        "bca"), bootstrap_ci_type_methods = character(0), capabilities = c("bayesian_bootstrap", "jackknife", 
        "kk_gee", "randomization_ci", "randomization_test", "wald"), default_procedure = "wald", default_se_procedure = "wald", 
        delta_shift_by_estimand = list(conditional = TRUE), estimands = "conditional", estimate_types = c("raw", 
        "jackknife_bc"), has_log_rank_test = FALSE, jackknife_units = c("observation", "block", "cluster", 
        "pair", "matched_set", "permuted_block", "observation_within_block"), method_defaults = list(
            compute_wald_confidence_interval = list(alpha = 0.05), compute_wald_two_sided_pval = list(
                delta = 0), compute_asymp_confidence_interval = list(alpha = 0.05), compute_asymp_two_sided_pval = list(
                delta = 0), compute_bootstrap_confidence_interval = list(), compute_bootstrap_two_sided_pval = list(), 
            compute_bayesian_bootstrap_confidence_interval = list(alpha = 0.05, B = 501, type = NULL, 
                na.rm = TRUE, show_progress = TRUE, min_number_usable_samples = 5L, weighting_unit_type = NULL), 
            compute_bayesian_bootstrap_two_sided_pval = list(delta = 0, B = 501, type = NULL, na.rm = FALSE, 
                show_progress = TRUE, min_number_usable_samples = 5L, weighting_unit_type = NULL, min_fraction_usable_samples = 0.95, 
                alternative = "two.sided"), compute_m_out_of_n_bootstrap_confidence_interval = list(), 
            compute_m_out_of_n_bootstrap_two_sided_pval = list(), compute_subsampling_confidence_interval = list(), 
            compute_subsampling_two_sided_pval = list(), compute_subsampling_sensitivity = list(), compute_rand_confidence_interval = list(
                alpha = 0.05, r = 501, pval_epsilon = 0.005, show_progress = TRUE, type = NULL, ci_search_control = NULL), 
            compute_rand_two_sided_pval = list(r = 501, delta = 0, na.rm = TRUE, show_progress = TRUE, 
                permutations = NULL, type = NULL, alternative = "two.sided"), compute_rand_bootstrap_confidence_interval = list(), 
            compute_rand_bootstrap_two_sided_pval = list(), compute_exact_confidence_interval = list(), 
            compute_exact_two_sided_pval_for_treatment_effect = list(), compute_jackknife_std_error = list(
                unit = "auto"), compute_jackknife_estimate = list(unit = "auto"), compute_jackknife_bias_estimate = list(
                unit = "auto"), compute_jackknife_wald_confidence_interval = list(alpha = 0.05, unit = "auto"), 
            compute_jackknife_wald_two_sided_pval = list(delta = 0, unit = "auto"), approximate_bootstrap_distribution_beta_hat_T = list(), 
            approximate_bayesian_bootstrap_distribution_beta_hat_T = list(B = 501, show_progress = TRUE, 
                weighting_unit_type = NULL), approximate_m_out_of_n_bootstrap_distribution_beta_hat_T = list(), 
            approximate_subsampling_distribution_beta_hat_T = list(), approximate_rand_bootstrap_distribution_beta_hat_T = list(), 
            approximate_randomization_distribution_beta_hat_T = list(r = 501, delta = 0, show_progress = TRUE, 
                permutations = NULL), approximate_jackknife_distribution_beta_hat_T = list(unit = "auto")), 
        no_effect_by_estimand = list(conditional = 0), rand_ci_types = "standard", rand_pval_has_alternative = TRUE, 
        rand_pval_has_type = TRUE, rand_pval_types = c("standard", "Zhang"), response_types = "count", 
        testing_types = "wald", wald_df_types = "class_default", wald_se_types = c("class_default", "jackknife"
        ), wald_unavailable = FALSE), InferenceCountQuasiPoisson = list(asymp_native = FALSE, bayesian_bootstrap_ci_types = c("percentile", 
    "basic", "wald", "studentized", "bootstrap-t", "bca"), bayesian_bootstrap_pval_types = c("percentile", 
    "symmetric", "wald", "studentized", "bootstrap-t", "bca"), bootstrap_ci_type_methods = character(0), 
        bootstrap_ci_types = c("percentile", "basic", "studentized", "bootstrap-t", "symmetric-percentile-t", 
        "bca", "prepivoted", "double-bootstrap", "calibrated", "smoothed"), bootstrap_pval_types = c("percentile", 
        "symmetric", "studentized", "bootstrap-t", "bca"), capabilities = c("bayesian_bootstrap", "count_composite_likelihood", 
        "jackknife", "marginal_estimand", "nonparametric_bootstrap", "randomization_bootstrap", "randomization_bootstrap_ci", 
        "randomization_test", "wald"), default_procedure = "wald", default_se_procedure = "wald", delta_shift_by_estimand = list(
            conditional = TRUE, marginal_mean_diff = TRUE, marginal_ratio = TRUE), estimands = c("conditional", 
        "marginal_mean_diff", "marginal_ratio"), estimate_types = c("raw", "jackknife_bc"), has_log_rank_test = FALSE, 
        jackknife_units = c("observation", "block", "cluster", "pair", "matched_set", "permuted_block", 
        "observation_within_block"), m_out_of_n_ci_types = "basic", m_out_of_n_pval_types = "centered", 
        method_defaults = list(compute_wald_confidence_interval = list(alpha = 0.05), compute_wald_two_sided_pval = list(
            delta = 0), compute_asymp_confidence_interval = list(alpha = 0.05), compute_asymp_two_sided_pval = list(
            delta = 0), compute_bootstrap_confidence_interval = list(alpha = 0.05, B = 501, type = NULL, 
            na.rm = TRUE, show_progress = TRUE, min_number_usable_samples = 5L, reimpute_missing_vals_each_resample = FALSE, 
            bootstrap_type = NULL), compute_bootstrap_two_sided_pval = list(delta = 0, B = 501, type = NULL, 
            na.rm = FALSE, show_progress = TRUE, min_number_usable_samples = 5L, min_fraction_usable_samples = 0.95, 
            reimpute_missing_vals_each_resample = FALSE, alternative = "two.sided", bootstrap_type = NULL), 
            compute_bayesian_bootstrap_confidence_interval = list(alpha = 0.05, B = 501, type = NULL, 
                na.rm = TRUE, show_progress = TRUE, min_number_usable_samples = 5L, weighting_unit_type = NULL), 
            compute_bayesian_bootstrap_two_sided_pval = list(delta = 0, B = 501, type = NULL, na.rm = FALSE, 
                show_progress = TRUE, min_number_usable_samples = 5L, weighting_unit_type = NULL, min_fraction_usable_samples = 0.95, 
                alternative = "two.sided"), compute_m_out_of_n_bootstrap_confidence_interval = list(alpha = 0.05, 
                B = 501, m = NULL, type = "basic", show_progress = TRUE, min_number_usable_samples = 5L, 
                bootstrap_type = NULL, scaling = "sqrt_n", min_fraction_usable_samples = 0.8, reimpute_missing_vals_each_resample = FALSE), 
            compute_m_out_of_n_bootstrap_two_sided_pval = list(delta = 0, B = 501, m = NULL, type = "centered", 
                show_progress = TRUE, min_number_usable_samples = 5L, bootstrap_type = NULL, scaling = "sqrt_n", 
                min_fraction_usable_samples = 0.8, reimpute_missing_vals_each_resample = FALSE, alternative = "two.sided"), 
            compute_subsampling_confidence_interval = list(alpha = 0.05, B = 501, b = NULL, type = "basic", 
                show_progress = TRUE, min_number_usable_samples = 5L, subsampling_type = NULL, scaling = "sqrt_n", 
                min_fraction_usable_samples = 0.8, reimpute_missing_vals_each_resample = FALSE), compute_subsampling_two_sided_pval = list(
                delta = 0, B = 501, b = NULL, type = "centered", show_progress = TRUE, min_number_usable_samples = 5L, 
                subsampling_type = NULL, scaling = "sqrt_n", min_fraction_usable_samples = 0.8, reimpute_missing_vals_each_resample = FALSE, 
                alternative = "two.sided"), compute_subsampling_sensitivity = list(B = 251, alpha = 0.05, 
                subsampling_type = NULL, scaling = "sqrt_n", show_progress = TRUE, reimpute_missing_vals_each_resample = FALSE), 
            compute_rand_confidence_interval = list(alpha = 0.05, r = 501, pval_epsilon = 0.005, show_progress = TRUE, 
                type = NULL, ci_search_control = NULL), compute_rand_two_sided_pval = list(r = 501, delta = 0, 
                na.rm = TRUE, show_progress = TRUE, permutations = NULL, alternative = "two.sided"), 
            compute_rand_bootstrap_confidence_interval = list(alpha = 0.05, B = 501, pval_epsilon = 0.005, 
                show_progress = TRUE, bootstrap_type = NULL, type = "percentile", reimpute_missing_vals_each_resample = FALSE), 
            compute_rand_bootstrap_two_sided_pval = list(B = 501, delta = 0, na.rm = TRUE, show_progress = TRUE, 
                bootstrap_type = NULL, type = "percentile", min_fraction_usable_samples = 0.95, reimpute_missing_vals_each_resample = FALSE, 
                alternative = "two.sided"), compute_exact_confidence_interval = list(), compute_exact_two_sided_pval_for_treatment_effect = list(), 
            compute_jackknife_std_error = list(unit = "auto"), compute_jackknife_estimate = list(unit = "auto"), 
            compute_jackknife_bias_estimate = list(unit = "auto"), compute_jackknife_wald_confidence_interval = list(
                alpha = 0.05, unit = "auto"), compute_jackknife_wald_two_sided_pval = list(delta = 0, 
                unit = "auto"), approximate_bootstrap_distribution_beta_hat_T = list(B = 501, show_progress = TRUE, 
                bootstrap_type = NULL, reimpute_missing_vals_each_resample = FALSE), approximate_bayesian_bootstrap_distribution_beta_hat_T = list(
                B = 501, show_progress = TRUE, weighting_unit_type = NULL), approximate_m_out_of_n_bootstrap_distribution_beta_hat_T = list(
                B = 501, m = NULL, show_progress = TRUE, bootstrap_type = NULL, scaling = "sqrt_n", reimpute_missing_vals_each_resample = FALSE), 
            approximate_subsampling_distribution_beta_hat_T = list(B = 501, b = NULL, show_progress = TRUE, 
                subsampling_type = NULL, scaling = "sqrt_n", reimpute_missing_vals_each_resample = FALSE), 
            approximate_rand_bootstrap_distribution_beta_hat_T = list(B = 501, delta = 0, show_progress = TRUE, 
                bootstrap_type = NULL, reimpute_missing_vals_each_resample = FALSE), approximate_randomization_distribution_beta_hat_T = list(
                r = 501, delta = 0, show_progress = TRUE, permutations = NULL), approximate_jackknife_distribution_beta_hat_T = list(
                unit = "auto")), no_effect_by_estimand = list(conditional = 0, marginal_mean_diff = 0, 
            marginal_ratio = 0), rand_bootstrap_ci_types = c("percentile", "studentized", "symmetric-percentile-t", 
        "smoothed"), rand_bootstrap_pval_types = c("percentile", "studentized", "symmetric-percentile-t", 
        "smoothed"), rand_ci_types = "standard", rand_pval_has_alternative = TRUE, rand_pval_has_type = FALSE, 
        rand_pval_types = "standard", response_types = "count", subsampling_ci_types = "basic", subsampling_pval_types = "centered", 
        testing_types = "wald", testing_types_by_estimand = list(marginal_mean_diff = "wald", marginal_ratio = "wald"), 
        wald_df_types = "class_default", wald_se_types = c("class_default", "jackknife"), wald_unavailable = FALSE), 
    InferenceCountRobustPoisson = list(asymp_native = FALSE, bayesian_bootstrap_ci_types = c("percentile", 
    "basic", "wald", "studentized", "bootstrap-t", "bca"), bayesian_bootstrap_pval_types = c("percentile", 
    "symmetric", "wald", "studentized", "bootstrap-t", "bca"), bootstrap_ci_type_methods = character(0), 
        bootstrap_ci_types = c("percentile", "basic", "studentized", "bootstrap-t", "symmetric-percentile-t", 
        "bca", "prepivoted", "double-bootstrap", "calibrated", "smoothed"), bootstrap_pval_types = c("percentile", 
        "symmetric", "studentized", "bootstrap-t", "bca"), capabilities = c("bayesian_bootstrap", "count_composite_likelihood", 
        "jackknife", "nonparametric_bootstrap", "randomization_bootstrap", "randomization_bootstrap_ci", 
        "randomization_test", "robust_sandwich", "wald"), default_procedure = "wald", default_se_procedure = "wald", 
        delta_shift_by_estimand = list(conditional = TRUE), estimands = "conditional", estimate_types = c("raw", 
        "jackknife_bc"), has_log_rank_test = FALSE, jackknife_units = c("observation", "block", "cluster", 
        "pair", "matched_set", "permuted_block", "observation_within_block"), m_out_of_n_ci_types = "basic", 
        m_out_of_n_pval_types = "centered", method_defaults = list(compute_wald_confidence_interval = list(
            alpha = 0.05), compute_wald_two_sided_pval = list(delta = 0), compute_asymp_confidence_interval = list(
            alpha = 0.05), compute_asymp_two_sided_pval = list(delta = 0), compute_bootstrap_confidence_interval = list(
            alpha = 0.05, B = 501, type = NULL, na.rm = TRUE, show_progress = TRUE, min_number_usable_samples = 5L, 
            reimpute_missing_vals_each_resample = FALSE, bootstrap_type = NULL), compute_bootstrap_two_sided_pval = list(
            delta = 0, B = 501, type = NULL, na.rm = FALSE, show_progress = TRUE, min_number_usable_samples = 5L, 
            min_fraction_usable_samples = 0.95, reimpute_missing_vals_each_resample = FALSE, alternative = "two.sided", 
            bootstrap_type = NULL), compute_bayesian_bootstrap_confidence_interval = list(alpha = 0.05, 
            B = 501, type = NULL, na.rm = TRUE, show_progress = TRUE, min_number_usable_samples = 5L, 
            weighting_unit_type = NULL), compute_bayesian_bootstrap_two_sided_pval = list(delta = 0, 
            B = 501, type = NULL, na.rm = FALSE, show_progress = TRUE, min_number_usable_samples = 5L, 
            weighting_unit_type = NULL, min_fraction_usable_samples = 0.95, alternative = "two.sided"), 
            compute_m_out_of_n_bootstrap_confidence_interval = list(alpha = 0.05, B = 501, m = NULL, 
                type = "basic", show_progress = TRUE, min_number_usable_samples = 5L, bootstrap_type = NULL, 
                scaling = "sqrt_n", min_fraction_usable_samples = 0.8, reimpute_missing_vals_each_resample = FALSE), 
            compute_m_out_of_n_bootstrap_two_sided_pval = list(delta = 0, B = 501, m = NULL, type = "centered", 
                show_progress = TRUE, min_number_usable_samples = 5L, bootstrap_type = NULL, scaling = "sqrt_n", 
                min_fraction_usable_samples = 0.8, reimpute_missing_vals_each_resample = FALSE, alternative = "two.sided"), 
            compute_subsampling_confidence_interval = list(alpha = 0.05, B = 501, b = NULL, type = "basic", 
                show_progress = TRUE, min_number_usable_samples = 5L, subsampling_type = NULL, scaling = "sqrt_n", 
                min_fraction_usable_samples = 0.8, reimpute_missing_vals_each_resample = FALSE), compute_subsampling_two_sided_pval = list(
                delta = 0, B = 501, b = NULL, type = "centered", show_progress = TRUE, min_number_usable_samples = 5L, 
                subsampling_type = NULL, scaling = "sqrt_n", min_fraction_usable_samples = 0.8, reimpute_missing_vals_each_resample = FALSE, 
                alternative = "two.sided"), compute_subsampling_sensitivity = list(B = 251, alpha = 0.05, 
                subsampling_type = NULL, scaling = "sqrt_n", show_progress = TRUE, reimpute_missing_vals_each_resample = FALSE), 
            compute_rand_confidence_interval = list(alpha = 0.05, r = 501, pval_epsilon = 0.005, show_progress = TRUE, 
                type = NULL, ci_search_control = NULL), compute_rand_two_sided_pval = list(r = 501, delta = 0, 
                na.rm = TRUE, show_progress = TRUE, permutations = NULL, alternative = "two.sided"), 
            compute_rand_bootstrap_confidence_interval = list(alpha = 0.05, B = 501, pval_epsilon = 0.005, 
                show_progress = TRUE, bootstrap_type = NULL, type = "percentile", reimpute_missing_vals_each_resample = FALSE), 
            compute_rand_bootstrap_two_sided_pval = list(B = 501, delta = 0, na.rm = TRUE, show_progress = TRUE, 
                bootstrap_type = NULL, type = "percentile", min_fraction_usable_samples = 0.95, reimpute_missing_vals_each_resample = FALSE, 
                alternative = "two.sided"), compute_exact_confidence_interval = list(), compute_exact_two_sided_pval_for_treatment_effect = list(), 
            compute_jackknife_std_error = list(unit = "auto"), compute_jackknife_estimate = list(unit = "auto"), 
            compute_jackknife_bias_estimate = list(unit = "auto"), compute_jackknife_wald_confidence_interval = list(
                alpha = 0.05, unit = "auto"), compute_jackknife_wald_two_sided_pval = list(delta = 0, 
                unit = "auto"), approximate_bootstrap_distribution_beta_hat_T = list(B = 501, show_progress = TRUE, 
                bootstrap_type = NULL, reimpute_missing_vals_each_resample = FALSE), approximate_bayesian_bootstrap_distribution_beta_hat_T = list(
                B = 501, show_progress = TRUE, weighting_unit_type = NULL), approximate_m_out_of_n_bootstrap_distribution_beta_hat_T = list(
                B = 501, m = NULL, show_progress = TRUE, bootstrap_type = NULL, scaling = "sqrt_n", reimpute_missing_vals_each_resample = FALSE), 
            approximate_subsampling_distribution_beta_hat_T = list(B = 501, b = NULL, show_progress = TRUE, 
                subsampling_type = NULL, scaling = "sqrt_n", reimpute_missing_vals_each_resample = FALSE), 
            approximate_rand_bootstrap_distribution_beta_hat_T = list(B = 501, delta = 0, show_progress = TRUE, 
                bootstrap_type = NULL, reimpute_missing_vals_each_resample = FALSE), approximate_randomization_distribution_beta_hat_T = list(
                r = 501, delta = 0, show_progress = TRUE, permutations = NULL), approximate_jackknife_distribution_beta_hat_T = list(
                unit = "auto")), no_effect_by_estimand = list(conditional = 0), rand_bootstrap_ci_types = c("percentile", 
        "studentized", "symmetric-percentile-t", "smoothed"), rand_bootstrap_pval_types = c("percentile", 
        "studentized", "symmetric-percentile-t", "smoothed"), rand_ci_types = "standard", rand_pval_has_alternative = TRUE, 
        rand_pval_has_type = FALSE, rand_pval_types = "standard", response_types = "count", subsampling_ci_types = "basic", 
        subsampling_pval_types = "centered", testing_types = "wald", wald_df_types = "class_default", 
        wald_se_types = c("class_default", "jackknife"), wald_unavailable = FALSE), InferenceCountZeroInflatedNegBin = list(
        asymp_native = FALSE, bayesian_bootstrap_ci_types = c("percentile", "basic", "wald", "studentized", 
        "bootstrap-t", "bca"), bayesian_bootstrap_pval_types = c("percentile", "symmetric", "wald", "studentized", 
        "bootstrap-t", "bca"), bootstrap_ci_type_methods = character(0), bootstrap_ci_types = c("percentile", 
        "basic", "studentized", "bootstrap-t", "symmetric-percentile-t", "bca", "prepivoted", "double-bootstrap", 
        "calibrated", "smoothed"), bootstrap_pval_types = c("percentile", "symmetric", "studentized", 
        "bootstrap-t", "bca"), capabilities = c("bartlett_approximation", "bayesian_bootstrap", "count_likelihood_plumbing", 
        "likelihood_tests", "nonparametric_bootstrap", "parametric_likelihood_bootstrap", "randomization_bootstrap", 
        "randomization_bootstrap_ci", "randomization_ci", "randomization_test", "wald"), default_procedure = "wald", 
        default_se_procedure = "wald", delta_shift_by_estimand = list(conditional = TRUE), estimands = "conditional", 
        estimate_types = c("raw", "param_bootstrap"), has_log_rank_test = FALSE, information = c("auto", 
        "observed"), likelihood_test_variance_default = "model", likelihood_test_variances = "model", 
        m_out_of_n_ci_types = "basic", m_out_of_n_pval_types = "centered", method_defaults = list(compute_wald_confidence_interval = list(
            alpha = 0.05), compute_wald_two_sided_pval = list(delta = 0), compute_asymp_confidence_interval = list(
            alpha = 0.05), compute_asymp_two_sided_pval = list(delta = 0), compute_bootstrap_confidence_interval = list(
            alpha = 0.05, B = 501, type = NULL, na.rm = TRUE, show_progress = TRUE, min_number_usable_samples = 5L, 
            reimpute_missing_vals_each_resample = FALSE, bootstrap_type = NULL), compute_bootstrap_two_sided_pval = list(
            delta = 0, B = 501, type = NULL, na.rm = TRUE, show_progress = TRUE, min_number_usable_samples = 5L, 
            min_fraction_usable_samples = 0.95, reimpute_missing_vals_each_resample = FALSE, alternative = "two.sided", 
            bootstrap_type = NULL), compute_bayesian_bootstrap_confidence_interval = list(alpha = 0.05, 
            B = 501, type = NULL, na.rm = TRUE, show_progress = TRUE, min_number_usable_samples = 5L, 
            weighting_unit_type = NULL), compute_bayesian_bootstrap_two_sided_pval = list(delta = 0, 
            B = 501, type = NULL, na.rm = TRUE, show_progress = TRUE, min_number_usable_samples = 5L, 
            weighting_unit_type = NULL, min_fraction_usable_samples = 0.95, alternative = "two.sided"), 
            compute_m_out_of_n_bootstrap_confidence_interval = list(alpha = 0.05, B = 501, m = NULL, 
                type = "basic", show_progress = TRUE, min_number_usable_samples = 5L, bootstrap_type = NULL, 
                scaling = "sqrt_n", min_fraction_usable_samples = 0.8, reimpute_missing_vals_each_resample = FALSE), 
            compute_m_out_of_n_bootstrap_two_sided_pval = list(delta = 0, B = 501, m = NULL, type = "centered", 
                show_progress = TRUE, min_number_usable_samples = 5L, bootstrap_type = NULL, scaling = "sqrt_n", 
                min_fraction_usable_samples = 0.8, reimpute_missing_vals_each_resample = FALSE, alternative = "two.sided"), 
            compute_subsampling_confidence_interval = list(alpha = 0.05, B = 501, b = NULL, type = "basic", 
                show_progress = TRUE, min_number_usable_samples = 5L, subsampling_type = NULL, scaling = "sqrt_n", 
                min_fraction_usable_samples = 0.8, reimpute_missing_vals_each_resample = FALSE), compute_subsampling_two_sided_pval = list(
                delta = 0, B = 501, b = NULL, type = "centered", show_progress = TRUE, min_number_usable_samples = 5L, 
                subsampling_type = NULL, scaling = "sqrt_n", min_fraction_usable_samples = 0.8, reimpute_missing_vals_each_resample = FALSE, 
                alternative = "two.sided"), compute_subsampling_sensitivity = list(B = 251, alpha = 0.05, 
                subsampling_type = NULL, scaling = "sqrt_n", show_progress = TRUE, reimpute_missing_vals_each_resample = FALSE), 
            compute_rand_confidence_interval = list(alpha = 0.05, r = 501, pval_epsilon = 0.005, show_progress = TRUE, 
                type = NULL, ci_search_control = NULL), compute_rand_two_sided_pval = list(r = 501, delta = 0, 
                na.rm = TRUE, show_progress = TRUE, permutations = NULL, type = NULL, alternative = "two.sided"), 
            compute_rand_bootstrap_confidence_interval = list(alpha = 0.05, B = 501, pval_epsilon = 0.005, 
                show_progress = TRUE, bootstrap_type = NULL, type = "percentile", reimpute_missing_vals_each_resample = FALSE), 
            compute_rand_bootstrap_two_sided_pval = list(B = 501, delta = 0, na.rm = TRUE, show_progress = TRUE, 
                bootstrap_type = NULL, type = "percentile", min_fraction_usable_samples = 0.95, reimpute_missing_vals_each_resample = FALSE, 
                alternative = "two.sided"), compute_exact_confidence_interval = list(), compute_exact_two_sided_pval_for_treatment_effect = list(), 
            compute_lik_ratio_bootstrap_confidence_interval = list(alpha = 0.05, B = 199, show_progress = FALSE, 
                min_number_usable_samples = 5L, max_attempts_per_replicate = 2L), compute_lik_ratio_bootstrap_two_sided_pval = list(
                delta = 0, B = 199, show_progress = FALSE, min_number_usable_samples = 5L, max_attempts_per_replicate = 2L), 
            compute_param_bootstrap_confidence_interval = list(alpha = 0.05, B = 199, show_progress = FALSE, 
                min_number_usable_samples = 5L, max_attempts_per_replicate = 2L), compute_param_bootstrap_pval = list(
                delta = "<required>", B = 199, show_progress = FALSE, min_number_usable_samples = 5L, 
                max_attempts_per_replicate = 2L), compute_param_bootstrap_estimate = list(B = 199, show_progress = FALSE, 
                min_number_usable_samples = 5L, max_attempts_per_replicate = 2L), compute_lik_ratio_bartlett_confidence_interval = list(
                alpha = 0.05, B = 99), compute_lik_ratio_bartlett_two_sided_pval = list(delta = 0, B = 99), 
            compute_lik_ratio_bartlett_approx_confidence_interval = list(alpha = 0.05, B = 99), compute_lik_ratio_bartlett_approx_two_sided_pval = list(
                delta = 0, B = 99), compute_jackknife_std_error = list(unit = "auto"), compute_jackknife_estimate = list(
                unit = "auto"), compute_jackknife_bias_estimate = list(unit = "auto"), compute_jackknife_wald_confidence_interval = list(
                alpha = 0.05, unit = "auto"), compute_jackknife_wald_two_sided_pval = list(delta = 0, 
                unit = "auto"), approximate_bootstrap_distribution_beta_hat_T = list(B = 501, show_progress = TRUE, 
                bootstrap_type = NULL, reimpute_missing_vals_each_resample = FALSE), approximate_bayesian_bootstrap_distribution_beta_hat_T = list(
                B = 501, show_progress = TRUE, weighting_unit_type = NULL), approximate_m_out_of_n_bootstrap_distribution_beta_hat_T = list(
                B = 501, m = NULL, show_progress = TRUE, bootstrap_type = NULL, scaling = "sqrt_n", reimpute_missing_vals_each_resample = FALSE), 
            approximate_subsampling_distribution_beta_hat_T = list(B = 501, b = NULL, show_progress = TRUE, 
                subsampling_type = NULL, scaling = "sqrt_n", reimpute_missing_vals_each_resample = FALSE), 
            approximate_rand_bootstrap_distribution_beta_hat_T = list(B = 501, delta = 0, show_progress = TRUE, 
                bootstrap_type = NULL, reimpute_missing_vals_each_resample = FALSE), approximate_randomization_distribution_beta_hat_T = list(
                r = 501, delta = 0, show_progress = TRUE, permutations = NULL), approximate_jackknife_distribution_beta_hat_T = list(
                unit = "auto")), no_effect_by_estimand = list(conditional = 0), rand_bootstrap_ci_types = c("percentile", 
        "studentized", "symmetric-percentile-t", "smoothed"), rand_bootstrap_pval_types = c("percentile", 
        "studentized", "symmetric-percentile-t", "smoothed"), rand_ci_types = "standard", rand_pval_has_alternative = TRUE, 
        rand_pval_has_type = TRUE, rand_pval_types = c("standard", "Zhang"), response_types = "count", 
        subsampling_ci_types = "basic", subsampling_pval_types = "centered", testing_types = c("wald", 
        "score", "lik_ratio", "gradient", "lik_ratio_bartlett_approx"), wald_df_types = "class_default", 
        wald_se_types = "class_default", wald_unavailable = FALSE), InferenceCountZeroInflatedPoisson = list(
        asymp_native = FALSE, bayesian_bootstrap_ci_types = c("percentile", "basic", "wald", "studentized", 
        "bootstrap-t", "bca"), bayesian_bootstrap_pval_types = c("percentile", "symmetric", "wald", "studentized", 
        "bootstrap-t", "bca"), bootstrap_ci_type_methods = character(0), bootstrap_ci_types = c("percentile", 
        "basic", "studentized", "bootstrap-t", "symmetric-percentile-t", "bca", "prepivoted", "double-bootstrap", 
        "calibrated", "smoothed"), bootstrap_pval_types = c("percentile", "symmetric", "studentized", 
        "bootstrap-t", "bca"), capabilities = c("bartlett_approximation", "bayesian_bootstrap", "count_likelihood_plumbing", 
        "likelihood_tests", "marginal_estimand", "nonparametric_bootstrap", "parametric_likelihood_bootstrap", 
        "randomization_bootstrap", "randomization_bootstrap_ci", "randomization_ci", "randomization_test", 
        "wald"), default_procedure = "wald", default_se_procedure = "wald", delta_shift_by_estimand = list(
            conditional = TRUE, marginal_mean_diff = TRUE, marginal_ratio = TRUE), estimands = c("conditional", 
        "marginal_mean_diff", "marginal_ratio"), estimate_types = c("raw", "param_bootstrap"), has_log_rank_test = FALSE, 
        information = c("auto", "observed"), information_by_estimand = list(marginal_mean_diff = c("auto", 
        "observed"), marginal_ratio = c("auto", "observed")), likelihood_test_variance_default = "model", 
        likelihood_test_variances = c("model", "robust"), m_out_of_n_ci_types = "basic", m_out_of_n_pval_types = "centered", 
        method_defaults = list(compute_wald_confidence_interval = list(alpha = 0.05), compute_wald_two_sided_pval = list(
            delta = 0), compute_asymp_confidence_interval = list(alpha = 0.05), compute_asymp_two_sided_pval = list(
            delta = 0), compute_bootstrap_confidence_interval = list(alpha = 0.05, B = 501, type = NULL, 
            na.rm = TRUE, show_progress = TRUE, min_number_usable_samples = 5L, reimpute_missing_vals_each_resample = FALSE, 
            bootstrap_type = NULL), compute_bootstrap_two_sided_pval = list(delta = 0, B = 501, type = NULL, 
            na.rm = TRUE, show_progress = TRUE, min_number_usable_samples = 5L, min_fraction_usable_samples = 0.95, 
            reimpute_missing_vals_each_resample = FALSE, alternative = "two.sided", bootstrap_type = NULL), 
            compute_bayesian_bootstrap_confidence_interval = list(alpha = 0.05, B = 501, type = NULL, 
                na.rm = TRUE, show_progress = TRUE, min_number_usable_samples = 5L, weighting_unit_type = NULL), 
            compute_bayesian_bootstrap_two_sided_pval = list(delta = 0, B = 501, type = NULL, na.rm = TRUE, 
                show_progress = TRUE, min_number_usable_samples = 5L, weighting_unit_type = NULL, min_fraction_usable_samples = 0.95, 
                alternative = "two.sided"), compute_m_out_of_n_bootstrap_confidence_interval = list(alpha = 0.05, 
                B = 501, m = NULL, type = "basic", show_progress = TRUE, min_number_usable_samples = 5L, 
                bootstrap_type = NULL, scaling = "sqrt_n", min_fraction_usable_samples = 0.8, reimpute_missing_vals_each_resample = FALSE), 
            compute_m_out_of_n_bootstrap_two_sided_pval = list(delta = 0, B = 501, m = NULL, type = "centered", 
                show_progress = TRUE, min_number_usable_samples = 5L, bootstrap_type = NULL, scaling = "sqrt_n", 
                min_fraction_usable_samples = 0.8, reimpute_missing_vals_each_resample = FALSE, alternative = "two.sided"), 
            compute_subsampling_confidence_interval = list(alpha = 0.05, B = 501, b = NULL, type = "basic", 
                show_progress = TRUE, min_number_usable_samples = 5L, subsampling_type = NULL, scaling = "sqrt_n", 
                min_fraction_usable_samples = 0.8, reimpute_missing_vals_each_resample = FALSE), compute_subsampling_two_sided_pval = list(
                delta = 0, B = 501, b = NULL, type = "centered", show_progress = TRUE, min_number_usable_samples = 5L, 
                subsampling_type = NULL, scaling = "sqrt_n", min_fraction_usable_samples = 0.8, reimpute_missing_vals_each_resample = FALSE, 
                alternative = "two.sided"), compute_subsampling_sensitivity = list(B = 251, alpha = 0.05, 
                subsampling_type = NULL, scaling = "sqrt_n", show_progress = TRUE, reimpute_missing_vals_each_resample = FALSE), 
            compute_rand_confidence_interval = list(alpha = 0.05, r = 501, pval_epsilon = 0.005, show_progress = TRUE, 
                type = NULL, ci_search_control = NULL), compute_rand_two_sided_pval = list(r = 501, delta = 0, 
                na.rm = TRUE, show_progress = TRUE, permutations = NULL, type = NULL, alternative = "two.sided"), 
            compute_rand_bootstrap_confidence_interval = list(alpha = 0.05, B = 501, pval_epsilon = 0.005, 
                show_progress = TRUE, bootstrap_type = NULL, type = "percentile", reimpute_missing_vals_each_resample = FALSE), 
            compute_rand_bootstrap_two_sided_pval = list(B = 501, delta = 0, na.rm = TRUE, show_progress = TRUE, 
                bootstrap_type = NULL, type = "percentile", min_fraction_usable_samples = 0.95, reimpute_missing_vals_each_resample = FALSE, 
                alternative = "two.sided"), compute_exact_confidence_interval = list(), compute_exact_two_sided_pval_for_treatment_effect = list(), 
            compute_lik_ratio_bootstrap_confidence_interval = list(alpha = 0.05, B = 199, show_progress = FALSE, 
                min_number_usable_samples = 5L, max_attempts_per_replicate = 2L), compute_lik_ratio_bootstrap_two_sided_pval = list(
                delta = 0, B = 199, show_progress = FALSE, min_number_usable_samples = 5L, max_attempts_per_replicate = 2L), 
            compute_param_bootstrap_confidence_interval = list(alpha = 0.05, B = 199, show_progress = FALSE, 
                min_number_usable_samples = 5L, max_attempts_per_replicate = 2L), compute_param_bootstrap_pval = list(
                delta = "<required>", B = 199, show_progress = FALSE, min_number_usable_samples = 5L, 
                max_attempts_per_replicate = 2L), compute_param_bootstrap_estimate = list(B = 199, show_progress = FALSE, 
                min_number_usable_samples = 5L, max_attempts_per_replicate = 2L), compute_lik_ratio_bartlett_confidence_interval = list(
                alpha = 0.05, B = 99), compute_lik_ratio_bartlett_two_sided_pval = list(delta = 0, B = 99), 
            compute_lik_ratio_bartlett_approx_confidence_interval = list(alpha = 0.05, B = 99), compute_lik_ratio_bartlett_approx_two_sided_pval = list(
                delta = 0, B = 99), compute_jackknife_std_error = list(unit = "auto"), compute_jackknife_estimate = list(
                unit = "auto"), compute_jackknife_bias_estimate = list(unit = "auto"), compute_jackknife_wald_confidence_interval = list(
                alpha = 0.05, unit = "auto"), compute_jackknife_wald_two_sided_pval = list(delta = 0, 
                unit = "auto"), approximate_bootstrap_distribution_beta_hat_T = list(B = 501, show_progress = TRUE, 
                bootstrap_type = NULL, reimpute_missing_vals_each_resample = FALSE), approximate_bayesian_bootstrap_distribution_beta_hat_T = list(
                B = 501, show_progress = TRUE, weighting_unit_type = NULL), approximate_m_out_of_n_bootstrap_distribution_beta_hat_T = list(
                B = 501, m = NULL, show_progress = TRUE, bootstrap_type = NULL, scaling = "sqrt_n", reimpute_missing_vals_each_resample = FALSE), 
            approximate_subsampling_distribution_beta_hat_T = list(B = 501, b = NULL, show_progress = TRUE, 
                subsampling_type = NULL, scaling = "sqrt_n", reimpute_missing_vals_each_resample = FALSE), 
            approximate_rand_bootstrap_distribution_beta_hat_T = list(B = 501, delta = 0, show_progress = TRUE, 
                bootstrap_type = NULL, reimpute_missing_vals_each_resample = FALSE), approximate_randomization_distribution_beta_hat_T = list(
                r = 501, delta = 0, show_progress = TRUE, permutations = NULL), approximate_jackknife_distribution_beta_hat_T = list(
                unit = "auto")), no_effect_by_estimand = list(conditional = 0, marginal_mean_diff = 0, 
            marginal_ratio = 0), rand_bootstrap_ci_types = c("percentile", "studentized", "symmetric-percentile-t", 
        "smoothed"), rand_bootstrap_pval_types = c("percentile", "studentized", "symmetric-percentile-t", 
        "smoothed"), rand_ci_types = "standard", rand_pval_has_alternative = TRUE, rand_pval_has_type = TRUE, 
        rand_pval_types = c("standard", "Zhang"), response_types = "count", subsampling_ci_types = "basic", 
        subsampling_pval_types = "centered", testing_types = c("wald", "score", "gradient", "lik_ratio", 
        "lik_ratio_bartlett_approx"), testing_types_by_estimand = list(marginal_mean_diff = "wald", marginal_ratio = "wald"), 
        wald_df_types = "class_default", wald_se_types = "class_default", wald_unavailable = FALSE), 
    InferenceIncidBinomialIdentityRiskDiff = list(asymp_native = FALSE, bayesian_bootstrap_ci_types = c("percentile", 
    "basic", "wald", "studentized", "bootstrap-t", "bca"), bayesian_bootstrap_pval_types = c("percentile", 
    "symmetric", "wald", "studentized", "bootstrap-t", "bca"), bootstrap_ci_type_methods = character(0), 
        bootstrap_ci_types = c("percentile", "basic", "studentized", "bootstrap-t", "symmetric-percentile-t", 
        "bca", "prepivoted", "double-bootstrap", "calibrated", "smoothed"), bootstrap_pval_types = c("percentile", 
        "symmetric", "studentized", "bootstrap-t", "bca"), capabilities = c("bartlett_approximation", 
        "bayesian_bootstrap", "jackknife", "likelihood_tests", "marginal_estimand", "nonparametric_bootstrap", 
        "parametric_likelihood_bootstrap", "randomization_bootstrap", "randomization_bootstrap_ci", "randomization_test", 
        "standard_model_cache", "wald"), default_procedure = "wald", default_se_procedure = "wald", delta_shift_by_estimand = list(
            conditional = TRUE, marginal_mean_diff = TRUE), estimands = c("conditional", "marginal_mean_diff"
        ), estimate_types = c("raw", "param_bootstrap", "jackknife_bc"), has_log_rank_test = FALSE, information = c("auto", 
        "observed"), information_by_estimand = list(marginal_mean_diff = c("auto", "observed")), jackknife_units = c("observation", 
        "block", "cluster", "pair", "matched_set", "permuted_block", "observation_within_block"), likelihood_test_variance_default = "model", 
        likelihood_test_variances = "model", m_out_of_n_ci_types = "basic", m_out_of_n_pval_types = "centered", 
        method_defaults = list(compute_wald_confidence_interval = list(alpha = 0.05), compute_wald_two_sided_pval = list(
            delta = 0), compute_asymp_confidence_interval = list(alpha = 0.05), compute_asymp_two_sided_pval = list(
            delta = 0), compute_bootstrap_confidence_interval = list(alpha = 0.05, B = 501, type = NULL, 
            na.rm = TRUE, show_progress = TRUE, min_number_usable_samples = 5L, reimpute_missing_vals_each_resample = FALSE, 
            bootstrap_type = NULL), compute_bootstrap_two_sided_pval = list(delta = 0, B = 501, type = NULL, 
            na.rm = FALSE, show_progress = TRUE, min_number_usable_samples = 5L, min_fraction_usable_samples = 0.95, 
            reimpute_missing_vals_each_resample = FALSE, alternative = "two.sided", bootstrap_type = NULL), 
            compute_bayesian_bootstrap_confidence_interval = list(alpha = 0.05, B = 501, type = NULL, 
                na.rm = TRUE, show_progress = TRUE, min_number_usable_samples = 5L, weighting_unit_type = NULL), 
            compute_bayesian_bootstrap_two_sided_pval = list(delta = 0, B = 501, type = NULL, na.rm = FALSE, 
                show_progress = TRUE, min_number_usable_samples = 5L, weighting_unit_type = NULL, min_fraction_usable_samples = 0.95, 
                alternative = "two.sided"), compute_m_out_of_n_bootstrap_confidence_interval = list(alpha = 0.05, 
                B = 501, m = NULL, type = "basic", show_progress = TRUE, min_number_usable_samples = 5L, 
                bootstrap_type = NULL, scaling = "sqrt_n", min_fraction_usable_samples = 0.8, reimpute_missing_vals_each_resample = FALSE), 
            compute_m_out_of_n_bootstrap_two_sided_pval = list(delta = 0, B = 501, m = NULL, type = "centered", 
                show_progress = TRUE, min_number_usable_samples = 5L, bootstrap_type = NULL, scaling = "sqrt_n", 
                min_fraction_usable_samples = 0.8, reimpute_missing_vals_each_resample = FALSE, alternative = "two.sided"), 
            compute_subsampling_confidence_interval = list(alpha = 0.05, B = 501, b = NULL, type = "basic", 
                show_progress = TRUE, min_number_usable_samples = 5L, subsampling_type = NULL, scaling = "sqrt_n", 
                min_fraction_usable_samples = 0.8, reimpute_missing_vals_each_resample = FALSE), compute_subsampling_two_sided_pval = list(
                delta = 0, B = 501, b = NULL, type = "centered", show_progress = TRUE, min_number_usable_samples = 5L, 
                subsampling_type = NULL, scaling = "sqrt_n", min_fraction_usable_samples = 0.8, reimpute_missing_vals_each_resample = FALSE, 
                alternative = "two.sided"), compute_subsampling_sensitivity = list(B = 251, alpha = 0.05, 
                subsampling_type = NULL, scaling = "sqrt_n", show_progress = TRUE, reimpute_missing_vals_each_resample = FALSE), 
            compute_rand_confidence_interval = list(alpha = 0.05, r = 501, pval_epsilon = 0.005, show_progress = TRUE, 
                type = NULL, ci_search_control = NULL), compute_rand_two_sided_pval = list(r = 501, delta = 0, 
                na.rm = TRUE, show_progress = TRUE, permutations = NULL, type = NULL, alternative = "two.sided"), 
            compute_rand_bootstrap_confidence_interval = list(alpha = 0.05, B = 501, pval_epsilon = 0.005, 
                show_progress = TRUE, bootstrap_type = NULL, type = "percentile", reimpute_missing_vals_each_resample = FALSE), 
            compute_rand_bootstrap_two_sided_pval = list(B = 501, delta = 0, na.rm = TRUE, show_progress = TRUE, 
                bootstrap_type = NULL, type = "percentile", min_fraction_usable_samples = 0.95, reimpute_missing_vals_each_resample = FALSE, 
                alternative = "two.sided"), compute_exact_confidence_interval = list(), compute_exact_two_sided_pval_for_treatment_effect = list(), 
            compute_lik_ratio_bootstrap_confidence_interval = list(alpha = 0.05, B = 199, show_progress = FALSE, 
                min_number_usable_samples = 5L, max_attempts_per_replicate = 2L), compute_lik_ratio_bootstrap_two_sided_pval = list(
                delta = 0, B = 199, show_progress = FALSE, min_number_usable_samples = 5L, max_attempts_per_replicate = 2L), 
            compute_param_bootstrap_confidence_interval = list(alpha = 0.05, B = 199, show_progress = FALSE, 
                min_number_usable_samples = 5L, max_attempts_per_replicate = 2L), compute_param_bootstrap_pval = list(
                delta = "<required>", B = 199, show_progress = FALSE, min_number_usable_samples = 5L, 
                max_attempts_per_replicate = 2L), compute_param_bootstrap_estimate = list(B = 199, show_progress = FALSE, 
                min_number_usable_samples = 5L, max_attempts_per_replicate = 2L), compute_lik_ratio_bartlett_confidence_interval = list(
                alpha = 0.05, B = 99), compute_lik_ratio_bartlett_two_sided_pval = list(delta = 0, B = 99), 
            compute_lik_ratio_bartlett_approx_confidence_interval = list(alpha = 0.05, B = 99), compute_lik_ratio_bartlett_approx_two_sided_pval = list(
                delta = 0, B = 99), compute_jackknife_std_error = list(unit = "auto"), compute_jackknife_estimate = list(
                unit = "auto"), compute_jackknife_bias_estimate = list(unit = "auto"), compute_jackknife_wald_confidence_interval = list(
                alpha = 0.05, unit = "auto"), compute_jackknife_wald_two_sided_pval = list(delta = 0, 
                unit = "auto"), approximate_bootstrap_distribution_beta_hat_T = list(B = 501, show_progress = TRUE, 
                bootstrap_type = NULL, reimpute_missing_vals_each_resample = FALSE), approximate_bayesian_bootstrap_distribution_beta_hat_T = list(
                B = 501, show_progress = TRUE, weighting_unit_type = NULL), approximate_m_out_of_n_bootstrap_distribution_beta_hat_T = list(
                B = 501, m = NULL, show_progress = TRUE, bootstrap_type = NULL, scaling = "sqrt_n", reimpute_missing_vals_each_resample = FALSE), 
            approximate_subsampling_distribution_beta_hat_T = list(B = 501, b = NULL, show_progress = TRUE, 
                subsampling_type = NULL, scaling = "sqrt_n", reimpute_missing_vals_each_resample = FALSE), 
            approximate_rand_bootstrap_distribution_beta_hat_T = list(B = 501, delta = 0, show_progress = TRUE, 
                bootstrap_type = NULL, reimpute_missing_vals_each_resample = FALSE), approximate_randomization_distribution_beta_hat_T = list(
                r = 501, delta = 0, show_progress = TRUE, permutations = NULL), approximate_jackknife_distribution_beta_hat_T = list(
                unit = "auto")), no_effect_by_estimand = list(conditional = 0, marginal_mean_diff = 0), 
        rand_bootstrap_ci_types = c("percentile", "studentized", "symmetric-percentile-t"), rand_bootstrap_pval_types = c("percentile", 
        "studentized", "symmetric-percentile-t"), rand_ci_types = "standard", rand_pval_has_alternative = TRUE, 
        rand_pval_has_type = TRUE, rand_pval_types = c("standard", "Zhang"), response_types = "incidence", 
        subsampling_ci_types = "basic", subsampling_pval_types = "centered", testing_types = c("wald", 
        "score", "lik_ratio", "gradient", "lik_ratio_bartlett_approx"), testing_types_by_estimand = list(
            marginal_mean_diff = "wald"), wald_df_types = "class_default", wald_se_types = c("class_default", 
        "jackknife"), wald_unavailable = FALSE), InferenceIncidCMH = list(asymp_native = FALSE, bayesian_bootstrap_ci_types = c("percentile", 
    "basic", "wald", "studentized", "bootstrap-t", "bca"), bayesian_bootstrap_pval_types = c("percentile", 
    "symmetric", "wald", "studentized", "bootstrap-t", "bca"), bootstrap_ci_type_methods = character(0), 
        bootstrap_ci_types = c("percentile", "basic", "studentized", "bootstrap-t", "symmetric-percentile-t", 
        "bca", "prepivoted", "double-bootstrap", "calibrated", "smoothed"), bootstrap_pval_types = c("percentile", 
        "symmetric", "studentized", "bootstrap-t", "bca"), capabilities = c("bayesian_bootstrap", "jackknife", 
        "nonparametric_bootstrap", "randomization_bootstrap", "randomization_bootstrap_ci", "randomization_test", 
        "wald"), default_procedure = "wald", default_se_procedure = "wald", delta_shift_by_estimand = list(
            conditional = TRUE), estimands = "conditional", estimate_types = c("raw", "jackknife_bc"), 
        has_log_rank_test = FALSE, jackknife_units = c("observation", "block", "cluster", "pair", "matched_set", 
        "permuted_block", "observation_within_block"), m_out_of_n_ci_types = "basic", m_out_of_n_pval_types = "centered", 
        method_defaults = list(compute_wald_confidence_interval = list(alpha = 0.05), compute_wald_two_sided_pval = list(
            delta = 0), compute_asymp_confidence_interval = list(alpha = 0.05), compute_asymp_two_sided_pval = list(
            delta = 0), compute_bootstrap_confidence_interval = list(alpha = 0.05, B = 501, type = NULL, 
            na.rm = TRUE, show_progress = TRUE, min_number_usable_samples = 5L, reimpute_missing_vals_each_resample = FALSE, 
            bootstrap_type = NULL), compute_bootstrap_two_sided_pval = list(delta = 0, B = 501, type = NULL, 
            na.rm = FALSE, show_progress = TRUE, min_number_usable_samples = 5L, min_fraction_usable_samples = 0.95, 
            reimpute_missing_vals_each_resample = FALSE, alternative = "two.sided", bootstrap_type = NULL), 
            compute_bayesian_bootstrap_confidence_interval = list(alpha = 0.05, B = 501, type = NULL, 
                na.rm = TRUE, show_progress = TRUE, min_number_usable_samples = 5L, weighting_unit_type = NULL), 
            compute_bayesian_bootstrap_two_sided_pval = list(delta = 0, B = 501, type = NULL, na.rm = FALSE, 
                show_progress = TRUE, min_number_usable_samples = 5L, weighting_unit_type = NULL, min_fraction_usable_samples = 0.95, 
                alternative = "two.sided"), compute_m_out_of_n_bootstrap_confidence_interval = list(alpha = 0.05, 
                B = 501, m = NULL, type = "basic", show_progress = TRUE, min_number_usable_samples = 5L, 
                bootstrap_type = NULL, scaling = "sqrt_n", min_fraction_usable_samples = 0.8, reimpute_missing_vals_each_resample = FALSE), 
            compute_m_out_of_n_bootstrap_two_sided_pval = list(delta = 0, B = 501, m = NULL, type = "centered", 
                show_progress = TRUE, min_number_usable_samples = 5L, bootstrap_type = NULL, scaling = "sqrt_n", 
                min_fraction_usable_samples = 0.8, reimpute_missing_vals_each_resample = FALSE, alternative = "two.sided"), 
            compute_subsampling_confidence_interval = list(alpha = 0.05, B = 501, b = NULL, type = "basic", 
                show_progress = TRUE, min_number_usable_samples = 5L, subsampling_type = NULL, scaling = "sqrt_n", 
                min_fraction_usable_samples = 0.8, reimpute_missing_vals_each_resample = FALSE), compute_subsampling_two_sided_pval = list(
                delta = 0, B = 501, b = NULL, type = "centered", show_progress = TRUE, min_number_usable_samples = 5L, 
                subsampling_type = NULL, scaling = "sqrt_n", min_fraction_usable_samples = 0.8, reimpute_missing_vals_each_resample = FALSE, 
                alternative = "two.sided"), compute_subsampling_sensitivity = list(B = 251, alpha = 0.05, 
                subsampling_type = NULL, scaling = "sqrt_n", show_progress = TRUE, reimpute_missing_vals_each_resample = FALSE), 
            compute_rand_confidence_interval = list(alpha = 0.05, r = 501, pval_epsilon = 0.005, show_progress = TRUE, 
                type = NULL, ci_search_control = NULL), compute_rand_two_sided_pval = list(r = 501, delta = 0, 
                na.rm = TRUE, show_progress = TRUE, permutations = NULL, type = NULL, alternative = "two.sided"), 
            compute_rand_bootstrap_confidence_interval = list(alpha = 0.05, B = 501, pval_epsilon = 0.005, 
                show_progress = TRUE, bootstrap_type = NULL, type = "percentile", reimpute_missing_vals_each_resample = FALSE), 
            compute_rand_bootstrap_two_sided_pval = list(B = 501, delta = 0, na.rm = TRUE, show_progress = TRUE, 
                bootstrap_type = NULL, type = "percentile", min_fraction_usable_samples = 0.95, reimpute_missing_vals_each_resample = FALSE, 
                alternative = "two.sided"), compute_exact_confidence_interval = list(), compute_exact_two_sided_pval_for_treatment_effect = list(), 
            compute_jackknife_std_error = list(unit = "auto"), compute_jackknife_estimate = list(unit = "auto"), 
            compute_jackknife_bias_estimate = list(unit = "auto"), compute_jackknife_wald_confidence_interval = list(
                alpha = 0.05, unit = "auto"), compute_jackknife_wald_two_sided_pval = list(delta = 0, 
                unit = "auto"), approximate_bootstrap_distribution_beta_hat_T = list(B = 501, show_progress = TRUE, 
                bootstrap_type = NULL, reimpute_missing_vals_each_resample = FALSE), approximate_bayesian_bootstrap_distribution_beta_hat_T = list(
                B = 501, show_progress = TRUE, weighting_unit_type = NULL), approximate_m_out_of_n_bootstrap_distribution_beta_hat_T = list(
                B = 501, m = NULL, show_progress = TRUE, bootstrap_type = NULL, scaling = "sqrt_n", reimpute_missing_vals_each_resample = FALSE), 
            approximate_subsampling_distribution_beta_hat_T = list(B = 501, b = NULL, show_progress = TRUE, 
                subsampling_type = NULL, scaling = "sqrt_n", reimpute_missing_vals_each_resample = FALSE), 
            approximate_rand_bootstrap_distribution_beta_hat_T = list(B = 501, delta = 0, show_progress = TRUE, 
                bootstrap_type = NULL, reimpute_missing_vals_each_resample = FALSE), approximate_randomization_distribution_beta_hat_T = list(
                r = 501, delta = 0, show_progress = TRUE, permutations = NULL), approximate_jackknife_distribution_beta_hat_T = list(
                unit = "auto")), no_effect_by_estimand = list(conditional = 0), rand_bootstrap_ci_types = c("percentile", 
        "studentized", "symmetric-percentile-t"), rand_bootstrap_pval_types = c("percentile", "studentized", 
        "symmetric-percentile-t", "smoothed"), rand_ci_types = "standard", rand_pval_has_alternative = TRUE, 
        rand_pval_has_type = TRUE, rand_pval_types = c("standard", "Zhang"), response_types = "incidence", 
        subsampling_ci_types = "basic", subsampling_pval_types = "centered", testing_types = "wald", 
        wald_df_types = "class_default", wald_se_types = c("class_default", "jackknife"), wald_unavailable = FALSE), 
    InferenceIncidExactBinomial = list(asymp_native = FALSE, bootstrap_ci_type_methods = character(0), 
        capabilities = c("exact_binomial_incidence", "exact_test"), default_procedure = "exact", default_se_procedure = NA_character_, 
        delta_shift_by_estimand = list(conditional = TRUE), estimands = "conditional", estimate_types = "raw", 
        exact_types = "Binomial", has_log_rank_test = FALSE, method_defaults = list(compute_asymp_confidence_interval = list(
            alpha = 0.05), compute_asymp_two_sided_pval = list(delta = 0), compute_exact_confidence_interval = list(
            alpha = 0.05, pval_epsilon = 0.005, type = NULL), compute_exact_two_sided_pval_for_treatment_effect = list(
            delta = 0, type = NULL)), no_effect_by_estimand = list(conditional = 0), rand_ci_types = "standard", 
        rand_pval_has_alternative = FALSE, rand_pval_has_type = FALSE, rand_pval_types = "standard", 
        response_types = "incidence", wald_df_types = "class_default", wald_se_types = "class_default", 
        wald_unavailable = FALSE), InferenceIncidExactFisher = list(asymp_native = FALSE, bootstrap_ci_type_methods = character(0), 
        capabilities = c("exact_fisher_incidence", "exact_test"), default_procedure = "exact", default_se_procedure = NA_character_, 
        delta_shift_by_estimand = list(conditional = TRUE), estimands = "conditional", estimate_types = "raw", 
        exact_types = "Fisher", has_log_rank_test = FALSE, method_defaults = list(compute_asymp_confidence_interval = list(
            alpha = 0.05), compute_asymp_two_sided_pval = list(delta = 0), compute_exact_confidence_interval = list(
            alpha = 0.05, pval_epsilon = 0.005, type = NULL), compute_exact_two_sided_pval_for_treatment_effect = list(
            delta = 0, type = NULL)), no_effect_by_estimand = list(conditional = 0), rand_ci_types = "standard", 
        rand_pval_has_alternative = FALSE, rand_pval_has_type = FALSE, rand_pval_types = "standard", 
        response_types = "incidence", wald_df_types = "class_default", wald_se_types = "class_default", 
        wald_unavailable = FALSE), InferenceIncidExactZhang = list(asymp_native = FALSE, bootstrap_ci_type_methods = character(0), 
        capabilities = c("exact_test", "exact_zhang_incidence"), default_procedure = "exact", default_se_procedure = NA_character_, 
        delta_shift_by_estimand = list(conditional = TRUE), estimands = "conditional", estimate_types = "raw", 
        exact_types = "Zhang", has_log_rank_test = FALSE, method_defaults = list(compute_asymp_confidence_interval = list(
            alpha = 0.05), compute_asymp_two_sided_pval = list(delta = 0), compute_exact_confidence_interval = list(
            alpha = 0.05, pval_epsilon = 1e-06, type = NULL), compute_exact_two_sided_pval_for_treatment_effect = list(
            delta = 0, type = NULL)), no_effect_by_estimand = list(conditional = 0), rand_ci_types = "standard", 
        rand_pval_has_alternative = FALSE, rand_pval_has_type = FALSE, rand_pval_types = "standard", 
        response_types = "incidence", wald_df_types = "class_default", wald_se_types = "class_default", 
        wald_unavailable = FALSE), InferenceIncidExtendedRobins = list(asymp_native = FALSE, bayesian_bootstrap_ci_types = c("percentile", 
    "basic", "wald", "studentized", "bootstrap-t", "bca"), bayesian_bootstrap_pval_types = c("percentile", 
    "symmetric", "wald", "studentized", "bootstrap-t", "bca"), bootstrap_ci_type_methods = character(0), 
        bootstrap_ci_types = c("percentile", "basic", "studentized", "bootstrap-t", "symmetric-percentile-t", 
        "bca", "prepivoted", "double-bootstrap", "calibrated", "smoothed"), bootstrap_pval_types = c("percentile", 
        "symmetric", "studentized", "bootstrap-t", "bca"), capabilities = c("bayesian_bootstrap", "jackknife", 
        "nonparametric_bootstrap", "randomization_bootstrap", "randomization_bootstrap_ci", "randomization_test", 
        "wald"), default_procedure = "wald", default_se_procedure = "wald", delta_shift_by_estimand = list(
            conditional = TRUE), estimands = "conditional", estimate_types = c("raw", "jackknife_bc"), 
        has_log_rank_test = FALSE, jackknife_units = c("observation", "block", "cluster", "pair", "matched_set", 
        "permuted_block", "observation_within_block"), m_out_of_n_ci_types = "basic", m_out_of_n_pval_types = "centered", 
        method_defaults = list(compute_wald_confidence_interval = list(alpha = 0.05), compute_wald_two_sided_pval = list(
            delta = 0), compute_asymp_confidence_interval = list(alpha = 0.05), compute_asymp_two_sided_pval = list(
            delta = 0), compute_bootstrap_confidence_interval = list(alpha = 0.05, B = 501, type = NULL, 
            na.rm = TRUE, show_progress = TRUE, min_number_usable_samples = 5L, reimpute_missing_vals_each_resample = FALSE, 
            bootstrap_type = NULL), compute_bootstrap_two_sided_pval = list(delta = 0, B = 501, type = NULL, 
            na.rm = FALSE, show_progress = TRUE, min_number_usable_samples = 5L, min_fraction_usable_samples = 0.95, 
            reimpute_missing_vals_each_resample = FALSE, alternative = "two.sided", bootstrap_type = NULL), 
            compute_bayesian_bootstrap_confidence_interval = list(alpha = 0.05, B = 501, type = NULL, 
                na.rm = TRUE, show_progress = TRUE, min_number_usable_samples = 5L, weighting_unit_type = NULL), 
            compute_bayesian_bootstrap_two_sided_pval = list(delta = 0, B = 501, type = NULL, na.rm = FALSE, 
                show_progress = TRUE, min_number_usable_samples = 5L, weighting_unit_type = NULL, min_fraction_usable_samples = 0.95, 
                alternative = "two.sided"), compute_m_out_of_n_bootstrap_confidence_interval = list(alpha = 0.05, 
                B = 501, m = NULL, type = "basic", show_progress = TRUE, min_number_usable_samples = 5L, 
                bootstrap_type = NULL, scaling = "sqrt_n", min_fraction_usable_samples = 0.8, reimpute_missing_vals_each_resample = FALSE), 
            compute_m_out_of_n_bootstrap_two_sided_pval = list(delta = 0, B = 501, m = NULL, type = "centered", 
                show_progress = TRUE, min_number_usable_samples = 5L, bootstrap_type = NULL, scaling = "sqrt_n", 
                min_fraction_usable_samples = 0.8, reimpute_missing_vals_each_resample = FALSE, alternative = "two.sided"), 
            compute_subsampling_confidence_interval = list(alpha = 0.05, B = 501, b = NULL, type = "basic", 
                show_progress = TRUE, min_number_usable_samples = 5L, subsampling_type = NULL, scaling = "sqrt_n", 
                min_fraction_usable_samples = 0.8, reimpute_missing_vals_each_resample = FALSE), compute_subsampling_two_sided_pval = list(
                delta = 0, B = 501, b = NULL, type = "centered", show_progress = TRUE, min_number_usable_samples = 5L, 
                subsampling_type = NULL, scaling = "sqrt_n", min_fraction_usable_samples = 0.8, reimpute_missing_vals_each_resample = FALSE, 
                alternative = "two.sided"), compute_subsampling_sensitivity = list(B = 251, alpha = 0.05, 
                subsampling_type = NULL, scaling = "sqrt_n", show_progress = TRUE, reimpute_missing_vals_each_resample = FALSE), 
            compute_rand_confidence_interval = list(alpha = 0.05, r = 501, pval_epsilon = 0.005, show_progress = TRUE, 
                type = NULL, ci_search_control = NULL), compute_rand_two_sided_pval = list(r = 501, delta = 0, 
                na.rm = TRUE, show_progress = TRUE, permutations = NULL, type = NULL, alternative = "two.sided"), 
            compute_rand_bootstrap_confidence_interval = list(alpha = 0.05, B = 501, pval_epsilon = 0.005, 
                show_progress = TRUE, bootstrap_type = NULL, type = "percentile", reimpute_missing_vals_each_resample = FALSE), 
            compute_rand_bootstrap_two_sided_pval = list(B = 501, delta = 0, na.rm = TRUE, show_progress = TRUE, 
                bootstrap_type = NULL, type = "percentile", min_fraction_usable_samples = 0.95, reimpute_missing_vals_each_resample = FALSE, 
                alternative = "two.sided"), compute_exact_confidence_interval = list(), compute_exact_two_sided_pval_for_treatment_effect = list(), 
            compute_jackknife_std_error = list(unit = "auto"), compute_jackknife_estimate = list(unit = "auto"), 
            compute_jackknife_bias_estimate = list(unit = "auto"), compute_jackknife_wald_confidence_interval = list(
                alpha = 0.05, unit = "auto"), compute_jackknife_wald_two_sided_pval = list(delta = 0, 
                unit = "auto"), approximate_bootstrap_distribution_beta_hat_T = list(B = 501, show_progress = TRUE, 
                bootstrap_type = NULL, reimpute_missing_vals_each_resample = FALSE), approximate_bayesian_bootstrap_distribution_beta_hat_T = list(
                B = 501, show_progress = TRUE, weighting_unit_type = NULL), approximate_m_out_of_n_bootstrap_distribution_beta_hat_T = list(
                B = 501, m = NULL, show_progress = TRUE, bootstrap_type = NULL, scaling = "sqrt_n", reimpute_missing_vals_each_resample = FALSE), 
            approximate_subsampling_distribution_beta_hat_T = list(B = 501, b = NULL, show_progress = TRUE, 
                subsampling_type = NULL, scaling = "sqrt_n", reimpute_missing_vals_each_resample = FALSE), 
            approximate_rand_bootstrap_distribution_beta_hat_T = list(B = 501, delta = 0, show_progress = TRUE, 
                bootstrap_type = NULL, reimpute_missing_vals_each_resample = FALSE), approximate_randomization_distribution_beta_hat_T = list(
                r = 501, delta = 0, show_progress = TRUE, permutations = NULL), approximate_jackknife_distribution_beta_hat_T = list(
                unit = "auto")), no_effect_by_estimand = list(conditional = 0), rand_bootstrap_ci_types = c("percentile", 
        "studentized", "symmetric-percentile-t"), rand_bootstrap_pval_types = c("percentile", "studentized", 
        "symmetric-percentile-t", "smoothed"), rand_ci_types = "standard", rand_pval_has_alternative = TRUE, 
        rand_pval_has_type = TRUE, rand_pval_types = c("standard", "Zhang"), response_types = "incidence", 
        subsampling_ci_types = "basic", subsampling_pval_types = "centered", testing_types = "wald", 
        wald_df_types = "class_default", wald_se_types = c("class_default", "jackknife"), wald_unavailable = FALSE), 
    InferenceIncidGCompRiskDiff = list(asymp_native = FALSE, bayesian_bootstrap_ci_types = c("percentile", 
    "basic", "wald", "studentized", "bootstrap-t", "bca"), bayesian_bootstrap_pval_types = c("percentile", 
    "symmetric", "wald", "studentized", "bootstrap-t", "bca"), bootstrap_ci_type_methods = character(0), 
        bootstrap_ci_types = c("percentile", "basic", "studentized", "bootstrap-t", "symmetric-percentile-t", 
        "bca", "prepivoted", "double-bootstrap", "calibrated", "smoothed"), bootstrap_pval_types = c("percentile", 
        "symmetric", "studentized", "bootstrap-t", "bca"), capabilities = c("bayesian_bootstrap", "jackknife", 
        "nonparametric_bootstrap", "randomization_bootstrap", "randomization_bootstrap_ci", "randomization_test", 
        "wald"), default_procedure = "wald", default_se_procedure = "wald", delta_shift_by_estimand = list(
            conditional = TRUE), estimands = "conditional", estimate_types = c("raw", "jackknife_bc"), 
        has_log_rank_test = FALSE, jackknife_units = c("observation", "block", "cluster", "pair", "matched_set", 
        "permuted_block", "observation_within_block"), m_out_of_n_ci_types = "basic", m_out_of_n_pval_types = "centered", 
        method_defaults = list(compute_wald_confidence_interval = list(alpha = 0.05), compute_wald_two_sided_pval = list(
            delta = NULL), compute_asymp_confidence_interval = list(alpha = 0.05), compute_asymp_two_sided_pval = list(
            delta = NULL), compute_bootstrap_confidence_interval = list(alpha = 0.05, B = 501, type = NULL, 
            na.rm = TRUE, show_progress = TRUE, min_number_usable_samples = 5L, reimpute_missing_vals_each_resample = FALSE, 
            bootstrap_type = NULL), compute_bootstrap_two_sided_pval = list(delta = NULL, B = 501, type = "symmetric", 
            na.rm = FALSE, show_progress = TRUE, min_number_usable_samples = 5L, min_fraction_usable_samples = 0.95, 
            reimpute_missing_vals_each_resample = FALSE, alternative = "two.sided", bootstrap_type = NULL), 
            compute_bayesian_bootstrap_confidence_interval = list(alpha = 0.05, B = 501, type = NULL, 
                na.rm = TRUE, show_progress = TRUE, min_number_usable_samples = 5L, weighting_unit_type = NULL), 
            compute_bayesian_bootstrap_two_sided_pval = list(delta = NULL, B = 501, type = NULL, na.rm = FALSE, 
                show_progress = TRUE, min_number_usable_samples = 5L, weighting_unit_type = NULL, min_fraction_usable_samples = 0.95, 
                alternative = "two.sided"), compute_m_out_of_n_bootstrap_confidence_interval = list(alpha = 0.05, 
                B = 501, m = NULL, type = "basic", show_progress = TRUE, min_number_usable_samples = 5L, 
                bootstrap_type = NULL, min_fraction_usable_samples = 0.8, reimpute_missing_vals_each_resample = FALSE), 
            compute_m_out_of_n_bootstrap_two_sided_pval = list(delta = NULL, B = 501, m = NULL, type = "centered", 
                show_progress = TRUE, min_number_usable_samples = 5L, bootstrap_type = NULL, min_fraction_usable_samples = 0.8, 
                reimpute_missing_vals_each_resample = FALSE, alternative = "two.sided"), compute_subsampling_confidence_interval = list(
                alpha = 0.05, B = 501, b = NULL, type = "basic", show_progress = TRUE, min_number_usable_samples = 5L, 
                subsampling_type = NULL, min_fraction_usable_samples = 0.8, reimpute_missing_vals_each_resample = FALSE), 
            compute_subsampling_two_sided_pval = list(delta = NULL, B = 501, b = NULL, type = "centered", 
                show_progress = TRUE, min_number_usable_samples = 5L, subsampling_type = NULL, min_fraction_usable_samples = 0.8, 
                reimpute_missing_vals_each_resample = FALSE, alternative = "two.sided"), compute_subsampling_sensitivity = list(
                B = 251, alpha = 0.05, subsampling_type = NULL, scaling = "sqrt_n", show_progress = TRUE, 
                reimpute_missing_vals_each_resample = FALSE), compute_rand_confidence_interval = list(
                alpha = 0.05, r = 501, pval_epsilon = 0.005, show_progress = TRUE, type = NULL, ci_search_control = NULL), 
            compute_rand_two_sided_pval = list(r = 501, delta = 0, na.rm = TRUE, show_progress = TRUE, 
                permutations = NULL, alternative = "two.sided"), compute_rand_bootstrap_confidence_interval = list(
                alpha = 0.05, B = 501, pval_epsilon = 0.005, show_progress = TRUE, bootstrap_type = NULL, 
                type = "percentile", reimpute_missing_vals_each_resample = FALSE), compute_rand_bootstrap_two_sided_pval = list(
                B = 501, delta = 0, na.rm = TRUE, show_progress = TRUE, bootstrap_type = NULL, type = "percentile", 
                min_fraction_usable_samples = 0.95, reimpute_missing_vals_each_resample = FALSE, alternative = "two.sided"), 
            compute_exact_confidence_interval = list(), compute_exact_two_sided_pval_for_treatment_effect = list(), 
            compute_jackknife_std_error = list(unit = "auto"), compute_jackknife_estimate = list(unit = "auto"), 
            compute_jackknife_bias_estimate = list(unit = "auto"), compute_jackknife_wald_confidence_interval = list(
                alpha = 0.05, unit = "auto"), compute_jackknife_wald_two_sided_pval = list(delta = NULL, 
                unit = "auto"), approximate_bootstrap_distribution_beta_hat_T = list(B = 501, show_progress = TRUE, 
                bootstrap_type = NULL, reimpute_missing_vals_each_resample = FALSE), approximate_bayesian_bootstrap_distribution_beta_hat_T = list(
                B = 501, show_progress = TRUE, weighting_unit_type = NULL), approximate_m_out_of_n_bootstrap_distribution_beta_hat_T = list(
                B = 501, m = NULL, show_progress = TRUE, bootstrap_type = NULL, scaling = "sqrt_n", reimpute_missing_vals_each_resample = FALSE), 
            approximate_subsampling_distribution_beta_hat_T = list(B = 501, b = NULL, show_progress = TRUE, 
                subsampling_type = NULL, scaling = "sqrt_n", reimpute_missing_vals_each_resample = FALSE), 
            approximate_rand_bootstrap_distribution_beta_hat_T = list(B = 501, delta = 0, show_progress = TRUE, 
                bootstrap_type = NULL, reimpute_missing_vals_each_resample = FALSE), approximate_randomization_distribution_beta_hat_T = list(
                r = 501, delta = 0, show_progress = TRUE, permutations = NULL), approximate_jackknife_distribution_beta_hat_T = list(
                unit = "auto")), no_effect_by_estimand = list(conditional = 0), rand_bootstrap_ci_types = c("percentile", 
        "studentized", "symmetric-percentile-t"), rand_bootstrap_pval_types = c("percentile", "studentized", 
        "symmetric-percentile-t"), rand_ci_types = "standard", rand_pval_has_alternative = TRUE, rand_pval_has_type = FALSE, 
        rand_pval_types = "standard", response_types = "incidence", subsampling_ci_types = "basic", subsampling_pval_types = "centered", 
        testing_types = "wald", wald_df_types = "class_default", wald_se_types = c("class_default", "jackknife"
        ), wald_unavailable = FALSE), InferenceIncidGCompRiskRatio = list(asymp_native = FALSE, bayesian_bootstrap_ci_types = c("percentile", 
    "basic", "wald", "studentized", "bootstrap-t", "bca", "symmetric-percentile-t"), bayesian_bootstrap_pval_types = c("percentile", 
    "symmetric", "wald", "studentized", "bootstrap-t", "bca"), bootstrap_ci_type_methods = character(0), 
        bootstrap_ci_types = c("percentile", "basic", "studentized", "bootstrap-t", "symmetric-percentile-t", 
        "bca", "prepivoted", "double-bootstrap", "calibrated", "smoothed"), bootstrap_pval_types = c("percentile", 
        "symmetric", "studentized", "bootstrap-t", "bca"), capabilities = c("bayesian_bootstrap", "jackknife", 
        "nonparametric_bootstrap", "randomization_bootstrap", "randomization_bootstrap_ci", "randomization_test", 
        "wald"), default_procedure = "wald", default_se_procedure = "wald", delta_shift_by_estimand = list(
            conditional = FALSE), estimands = "conditional", estimate_types = c("raw", "jackknife_bc"
        ), has_log_rank_test = FALSE, jackknife_units = c("observation", "block", "cluster", "pair", 
        "matched_set", "permuted_block", "observation_within_block"), m_out_of_n_ci_types = "basic", 
        m_out_of_n_pval_types = "centered", method_defaults = list(compute_wald_confidence_interval = list(
            alpha = 0.05), compute_wald_two_sided_pval = list(delta = NULL), compute_asymp_confidence_interval = list(
            alpha = 0.05), compute_asymp_two_sided_pval = list(delta = NULL), compute_bootstrap_confidence_interval = list(
            alpha = 0.05, B = 501, type = NULL, na.rm = TRUE, show_progress = TRUE, min_number_usable_samples = 5L, 
            reimpute_missing_vals_each_resample = FALSE, bootstrap_type = NULL), compute_bootstrap_two_sided_pval = list(
            delta = NULL, B = 501, type = "symmetric", na.rm = FALSE, show_progress = TRUE, min_number_usable_samples = 5L, 
            min_fraction_usable_samples = 0.95, reimpute_missing_vals_each_resample = FALSE, alternative = "two.sided", 
            bootstrap_type = NULL), compute_bayesian_bootstrap_confidence_interval = list(alpha = 0.05, 
            B = 501, type = NULL, na.rm = TRUE, show_progress = TRUE, min_number_usable_samples = 5L, 
            weighting_unit_type = NULL), compute_bayesian_bootstrap_two_sided_pval = list(delta = NULL, 
            B = 501, type = NULL, na.rm = FALSE, show_progress = TRUE, min_number_usable_samples = 5L, 
            weighting_unit_type = NULL, min_fraction_usable_samples = 0.95, alternative = "two.sided"), 
            compute_m_out_of_n_bootstrap_confidence_interval = list(alpha = 0.05, B = 501, m = NULL, 
                type = "basic", show_progress = TRUE, min_number_usable_samples = 5L, bootstrap_type = NULL, 
                min_fraction_usable_samples = 0.8, reimpute_missing_vals_each_resample = FALSE), compute_m_out_of_n_bootstrap_two_sided_pval = list(
                delta = NULL, B = 501, m = NULL, type = "centered", show_progress = TRUE, min_number_usable_samples = 5L, 
                bootstrap_type = NULL, min_fraction_usable_samples = 0.8, reimpute_missing_vals_each_resample = FALSE, 
                alternative = "two.sided"), compute_subsampling_confidence_interval = list(alpha = 0.05, 
                B = 501, b = NULL, type = "basic", show_progress = TRUE, min_number_usable_samples = 5L, 
                subsampling_type = NULL, min_fraction_usable_samples = 0.8, reimpute_missing_vals_each_resample = FALSE), 
            compute_subsampling_two_sided_pval = list(delta = NULL, B = 501, b = NULL, type = "centered", 
                show_progress = TRUE, min_number_usable_samples = 5L, subsampling_type = NULL, min_fraction_usable_samples = 0.8, 
                reimpute_missing_vals_each_resample = FALSE, alternative = "two.sided"), compute_subsampling_sensitivity = list(
                B = 251, alpha = 0.05, subsampling_type = NULL, scaling = "sqrt_n", show_progress = TRUE, 
                reimpute_missing_vals_each_resample = FALSE), compute_rand_confidence_interval = list(
                alpha = 0.05, r = 501, pval_epsilon = 0.005, show_progress = TRUE, type = NULL, ci_search_control = NULL), 
            compute_rand_two_sided_pval = list(r = 501, delta = 0, na.rm = TRUE, show_progress = TRUE, 
                permutations = NULL, alternative = "two.sided"), compute_rand_bootstrap_confidence_interval = list(
                alpha = 0.05, B = 501, pval_epsilon = 0.005, show_progress = TRUE, bootstrap_type = NULL, 
                type = "percentile", reimpute_missing_vals_each_resample = FALSE), compute_rand_bootstrap_two_sided_pval = list(
                B = 501, delta = 0, na.rm = TRUE, show_progress = TRUE, bootstrap_type = NULL, type = "percentile", 
                min_fraction_usable_samples = 0.95, reimpute_missing_vals_each_resample = FALSE, alternative = "two.sided"), 
            compute_exact_confidence_interval = list(), compute_exact_two_sided_pval_for_treatment_effect = list(), 
            compute_jackknife_std_error = list(unit = "auto"), compute_jackknife_estimate = list(unit = "auto"), 
            compute_jackknife_bias_estimate = list(unit = "auto"), compute_jackknife_wald_confidence_interval = list(
                alpha = 0.05, unit = "auto"), compute_jackknife_wald_two_sided_pval = list(delta = NULL, 
                unit = "auto"), approximate_bootstrap_distribution_beta_hat_T = list(B = 501, show_progress = TRUE, 
                bootstrap_type = NULL, reimpute_missing_vals_each_resample = FALSE), approximate_bayesian_bootstrap_distribution_beta_hat_T = list(
                B = 501, show_progress = TRUE, weighting_unit_type = NULL), approximate_m_out_of_n_bootstrap_distribution_beta_hat_T = list(
                B = 501, m = NULL, show_progress = TRUE, bootstrap_type = NULL, scaling = "sqrt_n", reimpute_missing_vals_each_resample = FALSE), 
            approximate_subsampling_distribution_beta_hat_T = list(B = 501, b = NULL, show_progress = TRUE, 
                subsampling_type = NULL, scaling = "sqrt_n", reimpute_missing_vals_each_resample = FALSE), 
            approximate_rand_bootstrap_distribution_beta_hat_T = list(B = 501, delta = 0, show_progress = TRUE, 
                bootstrap_type = NULL, reimpute_missing_vals_each_resample = FALSE), approximate_randomization_distribution_beta_hat_T = list(
                r = 501, delta = 0, show_progress = TRUE, permutations = NULL), approximate_jackknife_distribution_beta_hat_T = list(
                unit = "auto")), no_effect_by_estimand = list(conditional = 1), rand_bootstrap_ci_types = c("percentile", 
        "studentized", "symmetric-percentile-t"), rand_bootstrap_pval_types = c("percentile", "studentized", 
        "symmetric-percentile-t"), rand_ci_types = "standard", rand_pval_has_alternative = TRUE, rand_pval_has_type = FALSE, 
        rand_pval_types = "standard", response_types = "incidence", subsampling_ci_types = "basic", subsampling_pval_types = "centered", 
        testing_types = "wald", wald_df_types = "class_default", wald_se_types = c("class_default", "jackknife"
        ), wald_unavailable = FALSE), InferenceIncidKKCondLogitGLMMIVWC = list(asymp_native = FALSE, 
        bayesian_bootstrap_ci_types = c("percentile", "basic", "wald", "studentized", "bootstrap-t", 
        "bca"), bayesian_bootstrap_pval_types = c("percentile", "symmetric", "wald", "studentized", "bootstrap-t", 
        "bca"), bootstrap_ci_type_methods = character(0), capabilities = c("bayesian_bootstrap", "jackknife", 
        "kk_passthrough", "likelihood_tests", "randomization_test", "wald"), default_procedure = "wald", 
        default_se_procedure = "wald", delta_shift_by_estimand = list(conditional = TRUE), estimands = "conditional", 
        estimate_types = c("raw", "jackknife_bc"), has_log_rank_test = FALSE, information = c("auto", 
        "observed"), jackknife_units = c("observation", "block", "cluster", "pair", "matched_set", "permuted_block", 
        "observation_within_block"), likelihood_test_variance_default = "model", likelihood_test_variances = "model", 
        method_defaults = list(compute_wald_confidence_interval = list(alpha = 0.05), compute_wald_two_sided_pval = list(
            delta = 0), compute_asymp_confidence_interval = list(alpha = 0.05), compute_asymp_two_sided_pval = list(
            delta = 0), compute_bootstrap_confidence_interval = list(), compute_bootstrap_two_sided_pval = list(), 
            compute_bayesian_bootstrap_confidence_interval = list(alpha = 0.05, B = 501, type = NULL, 
                na.rm = TRUE, show_progress = TRUE, min_number_usable_samples = 5L, weighting_unit_type = NULL), 
            compute_bayesian_bootstrap_two_sided_pval = list(delta = 0, B = 501, type = NULL, na.rm = FALSE, 
                show_progress = TRUE, min_number_usable_samples = 5L, weighting_unit_type = NULL, min_fraction_usable_samples = 0.95, 
                alternative = "two.sided"), compute_m_out_of_n_bootstrap_confidence_interval = list(), 
            compute_m_out_of_n_bootstrap_two_sided_pval = list(), compute_subsampling_confidence_interval = list(), 
            compute_subsampling_two_sided_pval = list(), compute_subsampling_sensitivity = list(), compute_rand_confidence_interval = list(
                alpha = 0.05, r = 501, pval_epsilon = 0.005, show_progress = TRUE, type = NULL, ci_search_control = NULL), 
            compute_rand_two_sided_pval = list(r = 501, delta = 0, na.rm = TRUE, show_progress = TRUE, 
                permutations = NULL, type = NULL, alternative = "two.sided"), compute_rand_bootstrap_confidence_interval = list(), 
            compute_rand_bootstrap_two_sided_pval = list(), compute_exact_confidence_interval = list(), 
            compute_exact_two_sided_pval_for_treatment_effect = list(), compute_lik_ratio_bootstrap_confidence_interval = list(
                alpha = 0.05, B = 199, show_progress = FALSE, min_number_usable_samples = 5L, max_attempts_per_replicate = 2L), 
            compute_lik_ratio_bootstrap_two_sided_pval = list(delta = 0, B = 199, show_progress = FALSE, 
                min_number_usable_samples = 5L, max_attempts_per_replicate = 2L), compute_param_bootstrap_confidence_interval = list(
                alpha = 0.05, B = 199, show_progress = FALSE, min_number_usable_samples = 5L, max_attempts_per_replicate = 2L), 
            compute_param_bootstrap_pval = list(delta = "<required>", B = 199, show_progress = FALSE, 
                min_number_usable_samples = 5L, max_attempts_per_replicate = 2L), compute_param_bootstrap_estimate = list(
                B = 199, show_progress = FALSE, min_number_usable_samples = 5L, max_attempts_per_replicate = 2L), 
            compute_lik_ratio_bartlett_confidence_interval = list(alpha = 0.05, B = 99), compute_lik_ratio_bartlett_two_sided_pval = list(
                delta = 0, B = 99), compute_lik_ratio_bartlett_approx_confidence_interval = list(alpha = 0.05, 
                B = 99), compute_lik_ratio_bartlett_approx_two_sided_pval = list(delta = 0, B = 99), 
            compute_jackknife_std_error = list(unit = "auto"), compute_jackknife_estimate = list(unit = "auto"), 
            compute_jackknife_bias_estimate = list(unit = "auto"), compute_jackknife_wald_confidence_interval = list(
                alpha = 0.05, unit = "auto"), compute_jackknife_wald_two_sided_pval = list(delta = 0, 
                unit = "auto"), approximate_bootstrap_distribution_beta_hat_T = list(B = 501, show_progress = TRUE, 
                bootstrap_type = NULL, reimpute_missing_vals_each_resample = FALSE), approximate_bayesian_bootstrap_distribution_beta_hat_T = list(
                B = 501, show_progress = TRUE, weighting_unit_type = NULL), approximate_m_out_of_n_bootstrap_distribution_beta_hat_T = list(), 
            approximate_subsampling_distribution_beta_hat_T = list(), approximate_rand_bootstrap_distribution_beta_hat_T = list(), 
            approximate_randomization_distribution_beta_hat_T = list(r = 501, delta = 0, show_progress = TRUE, 
                permutations = NULL), approximate_jackknife_distribution_beta_hat_T = list(unit = "auto")), 
        no_effect_by_estimand = list(conditional = 0), rand_ci_types = "standard", rand_pval_has_alternative = TRUE, 
        rand_pval_has_type = TRUE, rand_pval_types = c("standard", "Zhang"), response_types = "incidence", 
        testing_types = c("wald", "score", "gradient", "lik_ratio"), wald_df_types = "class_default", 
        wald_se_types = c("class_default", "jackknife"), wald_unavailable = FALSE), InferenceIncidKKCondLogitGLMMOneLik = list(
        asymp_native = FALSE, bayesian_bootstrap_ci_types = c("percentile", "basic", "wald", "studentized", 
        "bootstrap-t", "bca"), bayesian_bootstrap_pval_types = c("percentile", "symmetric", "wald", "studentized", 
        "bootstrap-t", "bca"), bootstrap_ci_type_methods = character(0), capabilities = c("bayesian_bootstrap", 
        "jackknife", "kk_passthrough", "likelihood_tests", "randomization_test", "wald"), default_procedure = "wald", 
        default_se_procedure = "wald", delta_shift_by_estimand = list(conditional = TRUE), estimands = "conditional", 
        estimate_types = c("raw", "jackknife_bc"), has_log_rank_test = FALSE, information = c("auto", 
        "observed"), jackknife_units = c("observation", "block", "cluster", "pair", "matched_set", "permuted_block", 
        "observation_within_block"), likelihood_test_variance_default = "model", likelihood_test_variances = "model", 
        method_defaults = list(compute_wald_confidence_interval = list(alpha = 0.05), compute_wald_two_sided_pval = list(
            delta = 0), compute_asymp_confidence_interval = list(alpha = 0.05), compute_asymp_two_sided_pval = list(
            delta = 0), compute_bootstrap_confidence_interval = list(), compute_bootstrap_two_sided_pval = list(), 
            compute_bayesian_bootstrap_confidence_interval = list(alpha = 0.05, B = 501, type = NULL, 
                na.rm = TRUE, show_progress = TRUE, min_number_usable_samples = 5L, weighting_unit_type = NULL), 
            compute_bayesian_bootstrap_two_sided_pval = list(delta = 0, B = 501, type = NULL, na.rm = FALSE, 
                show_progress = TRUE, min_number_usable_samples = 5L, weighting_unit_type = NULL, min_fraction_usable_samples = 0.95, 
                alternative = "two.sided"), compute_m_out_of_n_bootstrap_confidence_interval = list(), 
            compute_m_out_of_n_bootstrap_two_sided_pval = list(), compute_subsampling_confidence_interval = list(), 
            compute_subsampling_two_sided_pval = list(), compute_subsampling_sensitivity = list(), compute_rand_confidence_interval = list(
                alpha = 0.05, r = 501, pval_epsilon = 0.005, show_progress = TRUE, type = NULL, ci_search_control = NULL), 
            compute_rand_two_sided_pval = list(r = 501, delta = 0, na.rm = TRUE, show_progress = TRUE, 
                permutations = NULL, type = NULL, alternative = "two.sided"), compute_rand_bootstrap_confidence_interval = list(), 
            compute_rand_bootstrap_two_sided_pval = list(), compute_exact_confidence_interval = list(), 
            compute_exact_two_sided_pval_for_treatment_effect = list(), compute_lik_ratio_bootstrap_confidence_interval = list(
                alpha = 0.05, B = 199, show_progress = FALSE, min_number_usable_samples = 5L, max_attempts_per_replicate = 2L), 
            compute_lik_ratio_bootstrap_two_sided_pval = list(delta = 0, B = 199, show_progress = FALSE, 
                min_number_usable_samples = 5L, max_attempts_per_replicate = 2L), compute_param_bootstrap_confidence_interval = list(
                alpha = 0.05, B = 199, show_progress = FALSE, min_number_usable_samples = 5L, max_attempts_per_replicate = 2L), 
            compute_param_bootstrap_pval = list(delta = "<required>", B = 199, show_progress = FALSE, 
                min_number_usable_samples = 5L, max_attempts_per_replicate = 2L), compute_param_bootstrap_estimate = list(
                B = 199, show_progress = FALSE, min_number_usable_samples = 5L, max_attempts_per_replicate = 2L), 
            compute_lik_ratio_bartlett_confidence_interval = list(alpha = 0.05, B = 99), compute_lik_ratio_bartlett_two_sided_pval = list(
                delta = 0, B = 99), compute_lik_ratio_bartlett_approx_confidence_interval = list(alpha = 0.05, 
                B = 99), compute_lik_ratio_bartlett_approx_two_sided_pval = list(delta = 0, B = 99), 
            compute_jackknife_std_error = list(unit = "auto"), compute_jackknife_estimate = list(unit = "auto"), 
            compute_jackknife_bias_estimate = list(unit = "auto"), compute_jackknife_wald_confidence_interval = list(
                alpha = 0.05, unit = "auto"), compute_jackknife_wald_two_sided_pval = list(delta = 0, 
                unit = "auto"), approximate_bootstrap_distribution_beta_hat_T = list(B = 501, show_progress = TRUE, 
                bootstrap_type = NULL, reimpute_missing_vals_each_resample = FALSE), approximate_bayesian_bootstrap_distribution_beta_hat_T = list(
                B = 501, show_progress = TRUE, weighting_unit_type = NULL), approximate_m_out_of_n_bootstrap_distribution_beta_hat_T = list(), 
            approximate_subsampling_distribution_beta_hat_T = list(), approximate_rand_bootstrap_distribution_beta_hat_T = list(), 
            approximate_randomization_distribution_beta_hat_T = list(r = 501, delta = 0, show_progress = TRUE, 
                permutations = NULL), approximate_jackknife_distribution_beta_hat_T = list(unit = "auto")), 
        no_effect_by_estimand = list(conditional = 0), rand_ci_types = "standard", rand_pval_has_alternative = TRUE, 
        rand_pval_has_type = TRUE, rand_pval_types = c("standard", "Zhang"), response_types = "incidence", 
        testing_types = c("wald", "score", "gradient", "lik_ratio"), wald_df_types = "class_default", 
        wald_se_types = c("class_default", "jackknife"), wald_unavailable = FALSE), InferenceIncidKKCondLogitIVWC = list(
        asymp_native = FALSE, bayesian_bootstrap_ci_types = c("percentile", "basic", "wald", "studentized", 
        "bootstrap-t", "bca"), bayesian_bootstrap_pval_types = c("percentile", "symmetric", "wald", "studentized", 
        "bootstrap-t", "bca"), bootstrap_ci_type_methods = character(0), capabilities = c("bayesian_bootstrap", 
        "jackknife", "kk_compound", "kk_passthrough", "randomization_test", "wald"), default_procedure = "wald", 
        default_se_procedure = "wald", delta_shift_by_estimand = list(conditional = TRUE), estimands = "conditional", 
        estimate_types = c("raw", "jackknife_bc"), has_log_rank_test = FALSE, jackknife_units = c("observation", 
        "block", "cluster", "pair", "matched_set", "permuted_block", "observation_within_block"), method_defaults = list(
            compute_wald_confidence_interval = list(alpha = 0.05), compute_wald_two_sided_pval = list(
                delta = 0), compute_asymp_confidence_interval = list(alpha = 0.05), compute_asymp_two_sided_pval = list(
                delta = 0), compute_bootstrap_confidence_interval = list(), compute_bootstrap_two_sided_pval = list(), 
            compute_bayesian_bootstrap_confidence_interval = list(alpha = 0.05, B = 501, type = NULL, 
                na.rm = TRUE, show_progress = TRUE, min_number_usable_samples = 5L, weighting_unit_type = NULL), 
            compute_bayesian_bootstrap_two_sided_pval = list(delta = 0, B = 501, type = NULL, na.rm = FALSE, 
                show_progress = TRUE, min_number_usable_samples = 5L, weighting_unit_type = NULL, min_fraction_usable_samples = 0.95, 
                alternative = "two.sided"), compute_m_out_of_n_bootstrap_confidence_interval = list(), 
            compute_m_out_of_n_bootstrap_two_sided_pval = list(), compute_subsampling_confidence_interval = list(), 
            compute_subsampling_two_sided_pval = list(), compute_subsampling_sensitivity = list(), compute_rand_confidence_interval = list(
                alpha = 0.05, r = 501, pval_epsilon = 0.005, show_progress = TRUE, type = NULL, ci_search_control = NULL), 
            compute_rand_two_sided_pval = list(r = 501, delta = 0, na.rm = TRUE, show_progress = TRUE, 
                permutations = NULL, type = NULL, alternative = "two.sided"), compute_rand_bootstrap_confidence_interval = list(), 
            compute_rand_bootstrap_two_sided_pval = list(), compute_exact_confidence_interval = list(), 
            compute_exact_two_sided_pval_for_treatment_effect = list(), compute_jackknife_std_error = list(
                unit = "auto"), compute_jackknife_estimate = list(unit = "auto"), compute_jackknife_bias_estimate = list(
                unit = "auto"), compute_jackknife_wald_confidence_interval = list(alpha = 0.05, unit = "auto"), 
            compute_jackknife_wald_two_sided_pval = list(delta = 0, unit = "auto"), approximate_bootstrap_distribution_beta_hat_T = list(
                B = 501, show_progress = TRUE, bootstrap_type = NULL, reimpute_missing_vals_each_resample = FALSE), 
            approximate_bayesian_bootstrap_distribution_beta_hat_T = list(B = 501, show_progress = TRUE, 
                weighting_unit_type = NULL), approximate_m_out_of_n_bootstrap_distribution_beta_hat_T = list(), 
            approximate_subsampling_distribution_beta_hat_T = list(), approximate_rand_bootstrap_distribution_beta_hat_T = list(), 
            approximate_randomization_distribution_beta_hat_T = list(r = 501, delta = 0, show_progress = TRUE, 
                permutations = NULL), approximate_jackknife_distribution_beta_hat_T = list(unit = "auto")), 
        no_effect_by_estimand = list(conditional = 0), rand_ci_types = "standard", rand_pval_has_alternative = TRUE, 
        rand_pval_has_type = TRUE, rand_pval_types = c("standard", "Zhang"), response_types = "incidence", 
        testing_types = "wald", wald_df_types = "class_default", wald_se_types = c("class_default", "jackknife"
        ), wald_unavailable = FALSE), InferenceIncidKKCondLogitOneLik = list(asymp_native = FALSE, bayesian_bootstrap_ci_types = c("percentile", 
    "basic", "wald", "studentized", "bootstrap-t", "bca"), bayesian_bootstrap_pval_types = c("percentile", 
    "symmetric", "wald", "studentized", "bootstrap-t", "bca"), bootstrap_ci_type_methods = character(0), 
        capabilities = c("bartlett_approximation", "bayesian_bootstrap", "jackknife", "kk_passthrough", 
        "likelihood_tests", "parametric_likelihood_bootstrap", "randomization_test", "wald"), default_procedure = "wald", 
        default_se_procedure = "wald", delta_shift_by_estimand = list(conditional = TRUE), estimands = "conditional", 
        estimate_types = c("raw", "param_bootstrap", "jackknife_bc"), has_log_rank_test = FALSE, information = c("auto", 
        "observed"), jackknife_units = c("observation", "block", "cluster", "pair", "matched_set", "permuted_block", 
        "observation_within_block"), likelihood_test_variance_default = "model", likelihood_test_variances = "model", 
        method_defaults = list(compute_wald_confidence_interval = list(alpha = 0.05), compute_wald_two_sided_pval = list(
            delta = 0), compute_asymp_confidence_interval = list(alpha = 0.05), compute_asymp_two_sided_pval = list(
            delta = 0), compute_bootstrap_confidence_interval = list(), compute_bootstrap_two_sided_pval = list(), 
            compute_bayesian_bootstrap_confidence_interval = list(alpha = 0.05, B = 501, type = NULL, 
                na.rm = TRUE, show_progress = TRUE, min_number_usable_samples = 5L, weighting_unit_type = NULL), 
            compute_bayesian_bootstrap_two_sided_pval = list(delta = 0, B = 501, type = NULL, na.rm = FALSE, 
                show_progress = TRUE, min_number_usable_samples = 5L, weighting_unit_type = NULL, min_fraction_usable_samples = 0.95, 
                alternative = "two.sided"), compute_m_out_of_n_bootstrap_confidence_interval = list(), 
            compute_m_out_of_n_bootstrap_two_sided_pval = list(), compute_subsampling_confidence_interval = list(), 
            compute_subsampling_two_sided_pval = list(), compute_subsampling_sensitivity = list(), compute_rand_confidence_interval = list(
                alpha = 0.05, r = 501, pval_epsilon = 0.005, show_progress = TRUE, type = NULL, ci_search_control = NULL), 
            compute_rand_two_sided_pval = list(r = 501, delta = 0, na.rm = TRUE, show_progress = TRUE, 
                permutations = NULL, type = NULL, alternative = "two.sided"), compute_rand_bootstrap_confidence_interval = list(), 
            compute_rand_bootstrap_two_sided_pval = list(), compute_exact_confidence_interval = list(), 
            compute_exact_two_sided_pval_for_treatment_effect = list(), compute_lik_ratio_bootstrap_confidence_interval = list(
                alpha = 0.05, B = 199, show_progress = FALSE, min_number_usable_samples = 5L, max_attempts_per_replicate = 2L), 
            compute_lik_ratio_bootstrap_two_sided_pval = list(delta = 0, B = 199, show_progress = FALSE, 
                min_number_usable_samples = 5L, max_attempts_per_replicate = 2L), compute_param_bootstrap_confidence_interval = list(
                alpha = 0.05, B = 199, show_progress = FALSE, min_number_usable_samples = 5L, max_attempts_per_replicate = 2L), 
            compute_param_bootstrap_pval = list(delta = "<required>", B = 199, show_progress = FALSE, 
                min_number_usable_samples = 5L, max_attempts_per_replicate = 2L), compute_param_bootstrap_estimate = list(
                B = 199, show_progress = FALSE, min_number_usable_samples = 5L, max_attempts_per_replicate = 2L), 
            compute_lik_ratio_bartlett_confidence_interval = list(alpha = 0.05, B = 99), compute_lik_ratio_bartlett_two_sided_pval = list(
                delta = 0, B = 99), compute_lik_ratio_bartlett_approx_confidence_interval = list(alpha = 0.05, 
                B = 99), compute_lik_ratio_bartlett_approx_two_sided_pval = list(delta = 0, B = 99), 
            compute_jackknife_std_error = list(unit = "auto"), compute_jackknife_estimate = list(unit = "auto"), 
            compute_jackknife_bias_estimate = list(unit = "auto"), compute_jackknife_wald_confidence_interval = list(
                alpha = 0.05, unit = "auto"), compute_jackknife_wald_two_sided_pval = list(delta = 0, 
                unit = "auto"), approximate_bootstrap_distribution_beta_hat_T = list(B = 501, show_progress = TRUE, 
                bootstrap_type = NULL, reimpute_missing_vals_each_resample = FALSE), approximate_bayesian_bootstrap_distribution_beta_hat_T = list(
                B = 501, show_progress = TRUE, weighting_unit_type = NULL), approximate_m_out_of_n_bootstrap_distribution_beta_hat_T = list(), 
            approximate_subsampling_distribution_beta_hat_T = list(), approximate_rand_bootstrap_distribution_beta_hat_T = list(), 
            approximate_randomization_distribution_beta_hat_T = list(r = 501, delta = 0, show_progress = TRUE, 
                permutations = NULL), approximate_jackknife_distribution_beta_hat_T = list(unit = "auto")), 
        no_effect_by_estimand = list(conditional = 0), rand_ci_types = "standard", rand_pval_has_alternative = TRUE, 
        rand_pval_has_type = TRUE, rand_pval_types = c("standard", "Zhang"), response_types = "incidence", 
        testing_types = c("wald", "score", "gradient", "lik_ratio", "lik_ratio_bartlett_approx"), wald_df_types = "class_default", 
        wald_se_types = c("class_default", "jackknife"), wald_unavailable = FALSE), InferenceIncidKKGCompRiskDiff = list(
        asymp_native = FALSE, bayesian_bootstrap_ci_types = c("percentile", "basic", "wald", "studentized", 
        "bootstrap-t", "bca"), bayesian_bootstrap_pval_types = c("percentile", "symmetric", "wald", "studentized", 
        "bootstrap-t", "bca"), bootstrap_ci_type_methods = character(0), capabilities = c("bayesian_bootstrap", 
        "jackknife", "kk_passthrough", "randomization_test", "wald"), default_procedure = "wald", default_se_procedure = "wald", 
        delta_shift_by_estimand = list(conditional = TRUE), estimands = "conditional", estimate_types = c("raw", 
        "jackknife_bc"), has_log_rank_test = FALSE, jackknife_units = c("observation", "block", "cluster", 
        "pair", "matched_set", "permuted_block", "observation_within_block"), method_defaults = list(
            compute_wald_confidence_interval = list(alpha = 0.05), compute_wald_two_sided_pval = list(
                delta = NULL), compute_asymp_confidence_interval = list(alpha = 0.05), compute_asymp_two_sided_pval = list(
                delta = NULL), compute_bootstrap_confidence_interval = list(alpha = 0.05, B = 501, type = NULL, 
                na.rm = TRUE, show_progress = TRUE, min_number_usable_samples = 5L, reimpute_missing_vals_each_resample = FALSE, 
                bootstrap_type = NULL), compute_bootstrap_two_sided_pval = list(delta = NULL, B = 501, 
                type = "symmetric", na.rm = FALSE, show_progress = TRUE, min_number_usable_samples = 5L, 
                min_fraction_usable_samples = 0.95, reimpute_missing_vals_each_resample = FALSE, alternative = "two.sided", 
                bootstrap_type = NULL), compute_bayesian_bootstrap_confidence_interval = list(alpha = 0.05, 
                B = 501, type = NULL, na.rm = TRUE, show_progress = TRUE, min_number_usable_samples = 5L, 
                weighting_unit_type = NULL), compute_bayesian_bootstrap_two_sided_pval = list(delta = NULL, 
                B = 501, type = NULL, na.rm = FALSE, show_progress = TRUE, min_number_usable_samples = 5L, 
                weighting_unit_type = NULL, min_fraction_usable_samples = 0.95, alternative = "two.sided"), 
            compute_m_out_of_n_bootstrap_confidence_interval = list(alpha = 0.05, B = 501, m = NULL, 
                type = "basic", show_progress = TRUE, min_number_usable_samples = 5L, bootstrap_type = NULL, 
                min_fraction_usable_samples = 0.8, reimpute_missing_vals_each_resample = FALSE), compute_m_out_of_n_bootstrap_two_sided_pval = list(
                delta = NULL, B = 501, m = NULL, type = "centered", show_progress = TRUE, min_number_usable_samples = 5L, 
                bootstrap_type = NULL, min_fraction_usable_samples = 0.8, reimpute_missing_vals_each_resample = FALSE, 
                alternative = "two.sided"), compute_subsampling_confidence_interval = list(alpha = 0.05, 
                B = 501, b = NULL, type = "basic", show_progress = TRUE, min_number_usable_samples = 5L, 
                subsampling_type = NULL, min_fraction_usable_samples = 0.8, reimpute_missing_vals_each_resample = FALSE), 
            compute_subsampling_two_sided_pval = list(delta = NULL, B = 501, b = NULL, type = "centered", 
                show_progress = TRUE, min_number_usable_samples = 5L, subsampling_type = NULL, min_fraction_usable_samples = 0.8, 
                reimpute_missing_vals_each_resample = FALSE, alternative = "two.sided"), compute_subsampling_sensitivity = list(), 
            compute_rand_confidence_interval = list(alpha = 0.05, r = 501, pval_epsilon = 0.005, show_progress = TRUE, 
                type = NULL, ci_search_control = NULL), compute_rand_two_sided_pval = list(r = 501, delta = 0, 
                na.rm = TRUE, show_progress = TRUE, permutations = NULL, type = NULL, alternative = "two.sided"), 
            compute_rand_bootstrap_confidence_interval = list(), compute_rand_bootstrap_two_sided_pval = list(), 
            compute_exact_confidence_interval = list(), compute_exact_two_sided_pval_for_treatment_effect = list(), 
            compute_jackknife_std_error = list(unit = "auto"), compute_jackknife_estimate = list(unit = "auto"), 
            compute_jackknife_bias_estimate = list(unit = "auto"), compute_jackknife_wald_confidence_interval = list(
                alpha = 0.05, unit = "auto"), compute_jackknife_wald_two_sided_pval = list(delta = NULL, 
                unit = "auto"), approximate_bootstrap_distribution_beta_hat_T = list(B = 501, show_progress = TRUE, 
                bootstrap_type = NULL, reimpute_missing_vals_each_resample = FALSE), approximate_bayesian_bootstrap_distribution_beta_hat_T = list(
                B = 501, show_progress = TRUE, weighting_unit_type = NULL), approximate_m_out_of_n_bootstrap_distribution_beta_hat_T = list(), 
            approximate_subsampling_distribution_beta_hat_T = list(), approximate_rand_bootstrap_distribution_beta_hat_T = list(), 
            approximate_randomization_distribution_beta_hat_T = list(r = 501, delta = 0, show_progress = TRUE, 
                permutations = NULL), approximate_jackknife_distribution_beta_hat_T = list(unit = "auto")), 
        no_effect_by_estimand = list(conditional = 0), rand_ci_types = "standard", rand_pval_has_alternative = TRUE, 
        rand_pval_has_type = TRUE, rand_pval_types = c("standard", "Zhang"), response_types = "incidence", 
        testing_types = "wald", wald_df_types = "class_default", wald_se_types = c("class_default", "jackknife"
        ), wald_unavailable = FALSE), InferenceIncidKKGCompRiskRatio = list(asymp_native = FALSE, bayesian_bootstrap_ci_types = c("percentile", 
    "basic", "wald", "studentized", "bootstrap-t", "bca", "symmetric-percentile-t"), bayesian_bootstrap_pval_types = c("percentile", 
    "symmetric", "wald", "studentized", "bootstrap-t", "bca"), bootstrap_ci_type_methods = character(0), 
        capabilities = c("bayesian_bootstrap", "jackknife", "kk_passthrough", "randomization_test", "wald"
        ), default_procedure = "wald", default_se_procedure = "wald", delta_shift_by_estimand = list(
            conditional = FALSE), estimands = "conditional", estimate_types = c("raw", "jackknife_bc"
        ), has_log_rank_test = FALSE, jackknife_units = c("observation", "block", "cluster", "pair", 
        "matched_set", "permuted_block", "observation_within_block"), method_defaults = list(compute_wald_confidence_interval = list(
            alpha = 0.05), compute_wald_two_sided_pval = list(delta = NULL), compute_asymp_confidence_interval = list(
            alpha = 0.05), compute_asymp_two_sided_pval = list(delta = NULL), compute_bootstrap_confidence_interval = list(
            alpha = 0.05, B = 501, type = NULL, na.rm = TRUE, show_progress = TRUE, min_number_usable_samples = 5L, 
            reimpute_missing_vals_each_resample = FALSE, bootstrap_type = NULL), compute_bootstrap_two_sided_pval = list(
            delta = NULL, B = 501, type = "symmetric", na.rm = FALSE, show_progress = TRUE, min_number_usable_samples = 5L, 
            min_fraction_usable_samples = 0.95, reimpute_missing_vals_each_resample = FALSE, alternative = "two.sided", 
            bootstrap_type = NULL), compute_bayesian_bootstrap_confidence_interval = list(alpha = 0.05, 
            B = 501, type = NULL, na.rm = TRUE, show_progress = TRUE, min_number_usable_samples = 5L, 
            weighting_unit_type = NULL), compute_bayesian_bootstrap_two_sided_pval = list(delta = NULL, 
            B = 501, type = NULL, na.rm = FALSE, show_progress = TRUE, min_number_usable_samples = 5L, 
            weighting_unit_type = NULL, min_fraction_usable_samples = 0.95, alternative = "two.sided"), 
            compute_m_out_of_n_bootstrap_confidence_interval = list(alpha = 0.05, B = 501, m = NULL, 
                type = "basic", show_progress = TRUE, min_number_usable_samples = 5L, bootstrap_type = NULL, 
                min_fraction_usable_samples = 0.8, reimpute_missing_vals_each_resample = FALSE), compute_m_out_of_n_bootstrap_two_sided_pval = list(
                delta = NULL, B = 501, m = NULL, type = "centered", show_progress = TRUE, min_number_usable_samples = 5L, 
                bootstrap_type = NULL, min_fraction_usable_samples = 0.8, reimpute_missing_vals_each_resample = FALSE, 
                alternative = "two.sided"), compute_subsampling_confidence_interval = list(alpha = 0.05, 
                B = 501, b = NULL, type = "basic", show_progress = TRUE, min_number_usable_samples = 5L, 
                subsampling_type = NULL, min_fraction_usable_samples = 0.8, reimpute_missing_vals_each_resample = FALSE), 
            compute_subsampling_two_sided_pval = list(delta = NULL, B = 501, b = NULL, type = "centered", 
                show_progress = TRUE, min_number_usable_samples = 5L, subsampling_type = NULL, min_fraction_usable_samples = 0.8, 
                reimpute_missing_vals_each_resample = FALSE, alternative = "two.sided"), compute_subsampling_sensitivity = list(), 
            compute_rand_confidence_interval = list(alpha = 0.05, r = 501, pval_epsilon = 0.005, show_progress = TRUE, 
                type = NULL, ci_search_control = NULL), compute_rand_two_sided_pval = list(r = 501, delta = 0, 
                na.rm = TRUE, show_progress = TRUE, permutations = NULL, type = NULL, alternative = "two.sided"), 
            compute_rand_bootstrap_confidence_interval = list(), compute_rand_bootstrap_two_sided_pval = list(), 
            compute_exact_confidence_interval = list(), compute_exact_two_sided_pval_for_treatment_effect = list(), 
            compute_jackknife_std_error = list(unit = "auto"), compute_jackknife_estimate = list(unit = "auto"), 
            compute_jackknife_bias_estimate = list(unit = "auto"), compute_jackknife_wald_confidence_interval = list(
                alpha = 0.05, unit = "auto"), compute_jackknife_wald_two_sided_pval = list(delta = NULL, 
                unit = "auto"), approximate_bootstrap_distribution_beta_hat_T = list(B = 501, show_progress = TRUE, 
                bootstrap_type = NULL, reimpute_missing_vals_each_resample = FALSE), approximate_bayesian_bootstrap_distribution_beta_hat_T = list(
                B = 501, show_progress = TRUE, weighting_unit_type = NULL), approximate_m_out_of_n_bootstrap_distribution_beta_hat_T = list(), 
            approximate_subsampling_distribution_beta_hat_T = list(), approximate_rand_bootstrap_distribution_beta_hat_T = list(), 
            approximate_randomization_distribution_beta_hat_T = list(r = 501, delta = 0, show_progress = TRUE, 
                permutations = NULL), approximate_jackknife_distribution_beta_hat_T = list(unit = "auto")), 
        no_effect_by_estimand = list(conditional = 1), rand_ci_types = "standard", rand_pval_has_alternative = TRUE, 
        rand_pval_has_type = TRUE, rand_pval_types = c("standard", "Zhang"), response_types = "incidence", 
        testing_types = "wald", wald_df_types = "class_default", wald_se_types = c("class_default", "jackknife"
        ), wald_unavailable = FALSE), InferenceIncidKKGEE = list(asymp_native = FALSE, bayesian_bootstrap_ci_types = c("percentile", 
    "basic", "wald", "studentized", "bootstrap-t", "bca"), bayesian_bootstrap_pval_types = c("percentile", 
    "symmetric", "wald", "studentized", "bootstrap-t", "bca"), bootstrap_ci_type_methods = character(0), 
        capabilities = c("bayesian_bootstrap", "jackknife", "kk_gee", "randomization_test", "wald"), 
        default_procedure = "wald", default_se_procedure = "wald", delta_shift_by_estimand = list(conditional = TRUE), 
        estimands = "conditional", estimate_types = c("raw", "jackknife_bc"), has_log_rank_test = FALSE, 
        jackknife_units = c("observation", "block", "cluster", "pair", "matched_set", "permuted_block", 
        "observation_within_block"), method_defaults = list(compute_wald_confidence_interval = list(alpha = 0.05), 
            compute_wald_two_sided_pval = list(delta = 0), compute_asymp_confidence_interval = list(alpha = 0.05), 
            compute_asymp_two_sided_pval = list(delta = 0), compute_bootstrap_confidence_interval = list(), 
            compute_bootstrap_two_sided_pval = list(), compute_bayesian_bootstrap_confidence_interval = list(
                alpha = 0.05, B = 501, type = NULL, na.rm = TRUE, show_progress = TRUE, min_number_usable_samples = 5L, 
                weighting_unit_type = NULL), compute_bayesian_bootstrap_two_sided_pval = list(delta = 0, 
                B = 501, type = NULL, na.rm = FALSE, show_progress = TRUE, min_number_usable_samples = 5L, 
                weighting_unit_type = NULL, min_fraction_usable_samples = 0.95, alternative = "two.sided"), 
            compute_m_out_of_n_bootstrap_confidence_interval = list(), compute_m_out_of_n_bootstrap_two_sided_pval = list(), 
            compute_subsampling_confidence_interval = list(), compute_subsampling_two_sided_pval = list(), 
            compute_subsampling_sensitivity = list(), compute_rand_confidence_interval = list(alpha = 0.05, 
                r = 501, pval_epsilon = 0.005, show_progress = TRUE, type = NULL, ci_search_control = NULL), 
            compute_rand_two_sided_pval = list(r = 501, delta = 0, na.rm = TRUE, show_progress = TRUE, 
                permutations = NULL, type = NULL, alternative = "two.sided"), compute_rand_bootstrap_confidence_interval = list(), 
            compute_rand_bootstrap_two_sided_pval = list(), compute_exact_confidence_interval = list(), 
            compute_exact_two_sided_pval_for_treatment_effect = list(), compute_jackknife_std_error = list(
                unit = "auto"), compute_jackknife_estimate = list(unit = "auto"), compute_jackknife_bias_estimate = list(
                unit = "auto"), compute_jackknife_wald_confidence_interval = list(alpha = 0.05, unit = "auto"), 
            compute_jackknife_wald_two_sided_pval = list(delta = 0, unit = "auto"), approximate_bootstrap_distribution_beta_hat_T = list(), 
            approximate_bayesian_bootstrap_distribution_beta_hat_T = list(B = 501, show_progress = TRUE, 
                weighting_unit_type = NULL), approximate_m_out_of_n_bootstrap_distribution_beta_hat_T = list(), 
            approximate_subsampling_distribution_beta_hat_T = list(), approximate_rand_bootstrap_distribution_beta_hat_T = list(), 
            approximate_randomization_distribution_beta_hat_T = list(r = 501, delta = 0, show_progress = TRUE, 
                permutations = NULL), approximate_jackknife_distribution_beta_hat_T = list(unit = "auto")), 
        no_effect_by_estimand = list(conditional = 0), rand_ci_types = "standard", rand_pval_has_alternative = TRUE, 
        rand_pval_has_type = TRUE, rand_pval_types = c("standard", "Zhang"), response_types = "incidence", 
        testing_types = "wald", wald_df_types = "class_default", wald_se_types = c("class_default", "jackknife"
        ), wald_unavailable = FALSE), InferenceIncidKKModifiedPoisson = list(asymp_native = FALSE, bayesian_bootstrap_ci_types = c("percentile", 
    "basic", "wald", "studentized", "bootstrap-t", "bca"), bayesian_bootstrap_pval_types = c("percentile", 
    "symmetric", "wald", "studentized", "bootstrap-t", "bca"), bootstrap_ci_type_methods = character(0), 
        capabilities = c("bayesian_bootstrap", "jackknife", "kk_passthrough", "randomization_test", "wald"
        ), default_procedure = "wald", default_se_procedure = "wald", delta_shift_by_estimand = list(
            conditional = TRUE), estimands = "conditional", estimate_types = c("raw", "jackknife_bc"), 
        has_log_rank_test = FALSE, jackknife_units = c("observation", "block", "cluster", "pair", "matched_set", 
        "permuted_block", "observation_within_block"), method_defaults = list(compute_wald_confidence_interval = list(
            alpha = 0.05), compute_wald_two_sided_pval = list(delta = 0), compute_asymp_confidence_interval = list(
            alpha = 0.05), compute_asymp_two_sided_pval = list(delta = 0), compute_bootstrap_confidence_interval = list(), 
            compute_bootstrap_two_sided_pval = list(), compute_bayesian_bootstrap_confidence_interval = list(
                alpha = 0.05, B = 501, type = NULL, na.rm = TRUE, show_progress = TRUE, min_number_usable_samples = 5L, 
                weighting_unit_type = NULL), compute_bayesian_bootstrap_two_sided_pval = list(delta = 0, 
                B = 501, type = NULL, na.rm = FALSE, show_progress = TRUE, min_number_usable_samples = 5L, 
                weighting_unit_type = NULL, min_fraction_usable_samples = 0.95, alternative = "two.sided"), 
            compute_m_out_of_n_bootstrap_confidence_interval = list(), compute_m_out_of_n_bootstrap_two_sided_pval = list(), 
            compute_subsampling_confidence_interval = list(), compute_subsampling_two_sided_pval = list(), 
            compute_subsampling_sensitivity = list(), compute_rand_confidence_interval = list(alpha = 0.05, 
                r = 501, pval_epsilon = 0.005, show_progress = TRUE, type = NULL, ci_search_control = NULL), 
            compute_rand_two_sided_pval = list(r = 501, delta = 0, na.rm = TRUE, show_progress = TRUE, 
                permutations = NULL, type = NULL, alternative = "two.sided"), compute_rand_bootstrap_confidence_interval = list(), 
            compute_rand_bootstrap_two_sided_pval = list(), compute_exact_confidence_interval = list(), 
            compute_exact_two_sided_pval_for_treatment_effect = list(), compute_jackknife_std_error = list(
                unit = "auto"), compute_jackknife_estimate = list(unit = "auto"), compute_jackknife_bias_estimate = list(
                unit = "auto"), compute_jackknife_wald_confidence_interval = list(alpha = 0.05, unit = "auto"), 
            compute_jackknife_wald_two_sided_pval = list(delta = 0, unit = "auto"), approximate_bootstrap_distribution_beta_hat_T = list(
                B = 501, show_progress = TRUE, bootstrap_type = NULL, reimpute_missing_vals_each_resample = FALSE), 
            approximate_bayesian_bootstrap_distribution_beta_hat_T = list(B = 501, show_progress = TRUE, 
                weighting_unit_type = NULL), approximate_m_out_of_n_bootstrap_distribution_beta_hat_T = list(), 
            approximate_subsampling_distribution_beta_hat_T = list(), approximate_rand_bootstrap_distribution_beta_hat_T = list(), 
            approximate_randomization_distribution_beta_hat_T = list(r = 501, delta = 0, show_progress = TRUE, 
                permutations = NULL), approximate_jackknife_distribution_beta_hat_T = list(unit = "auto")), 
        no_effect_by_estimand = list(conditional = 0), rand_ci_types = "standard", rand_pval_has_alternative = TRUE, 
        rand_pval_has_type = TRUE, rand_pval_types = c("standard", "Zhang"), response_types = "incidence", 
        testing_types = "wald", wald_df_types = "class_default", wald_se_types = c("class_default", "jackknife"
        ), wald_unavailable = FALSE), InferenceIncidKKNewcombeRiskDiff = list(asymp_native = FALSE, bayesian_bootstrap_ci_types = c("percentile", 
    "basic", "wald", "studentized", "bootstrap-t", "bca"), bayesian_bootstrap_pval_types = c("percentile", 
    "symmetric", "wald", "studentized", "bootstrap-t", "bca"), bootstrap_ci_type_methods = character(0), 
        capabilities = c("bayesian_bootstrap", "jackknife", "kk_compound", "kk_passthrough", "randomization_test", 
        "wald"), default_procedure = "wald", default_se_procedure = "wald", delta_shift_by_estimand = list(
            conditional = TRUE), estimands = "conditional", estimate_types = c("raw", "jackknife_bc"), 
        has_log_rank_test = FALSE, jackknife_units = c("observation", "block", "cluster", "pair", "matched_set", 
        "permuted_block", "observation_within_block"), method_defaults = list(compute_wald_confidence_interval = list(
            alpha = 0.05), compute_wald_two_sided_pval = list(delta = 0), compute_asymp_confidence_interval = list(
            alpha = 0.05), compute_asymp_two_sided_pval = list(delta = 0), compute_bootstrap_confidence_interval = list(), 
            compute_bootstrap_two_sided_pval = list(), compute_bayesian_bootstrap_confidence_interval = list(
                alpha = 0.05, B = 501, type = NULL, na.rm = TRUE, show_progress = TRUE, min_number_usable_samples = 5L, 
                weighting_unit_type = NULL), compute_bayesian_bootstrap_two_sided_pval = list(delta = 0, 
                B = 501, type = NULL, na.rm = FALSE, show_progress = TRUE, min_number_usable_samples = 5L, 
                weighting_unit_type = NULL, min_fraction_usable_samples = 0.95, alternative = "two.sided"), 
            compute_m_out_of_n_bootstrap_confidence_interval = list(), compute_m_out_of_n_bootstrap_two_sided_pval = list(), 
            compute_subsampling_confidence_interval = list(), compute_subsampling_two_sided_pval = list(), 
            compute_subsampling_sensitivity = list(), compute_rand_confidence_interval = list(alpha = 0.05, 
                r = 501, pval_epsilon = 0.005, show_progress = TRUE, type = NULL, ci_search_control = NULL), 
            compute_rand_two_sided_pval = list(r = 501, delta = 0, na.rm = TRUE, show_progress = TRUE, 
                permutations = NULL, type = NULL, alternative = "two.sided"), compute_rand_bootstrap_confidence_interval = list(), 
            compute_rand_bootstrap_two_sided_pval = list(), compute_exact_confidence_interval = list(), 
            compute_exact_two_sided_pval_for_treatment_effect = list(), compute_jackknife_std_error = list(
                unit = "auto"), compute_jackknife_estimate = list(unit = "auto"), compute_jackknife_bias_estimate = list(
                unit = "auto"), compute_jackknife_wald_confidence_interval = list(alpha = 0.05, unit = "auto"), 
            compute_jackknife_wald_two_sided_pval = list(delta = 0, unit = "auto"), approximate_bootstrap_distribution_beta_hat_T = list(
                B = 501, show_progress = TRUE, bootstrap_type = NULL, reimpute_missing_vals_each_resample = FALSE), 
            approximate_bayesian_bootstrap_distribution_beta_hat_T = list(B = 501, show_progress = TRUE, 
                weighting_unit_type = NULL), approximate_m_out_of_n_bootstrap_distribution_beta_hat_T = list(), 
            approximate_subsampling_distribution_beta_hat_T = list(), approximate_rand_bootstrap_distribution_beta_hat_T = list(), 
            approximate_randomization_distribution_beta_hat_T = list(r = 501, delta = 0, show_progress = TRUE, 
                permutations = NULL), approximate_jackknife_distribution_beta_hat_T = list(unit = "auto")), 
        no_effect_by_estimand = list(conditional = 0), rand_ci_types = "standard", rand_pval_has_alternative = TRUE, 
        rand_pval_has_type = TRUE, rand_pval_types = c("standard", "Zhang"), response_types = "incidence", 
        testing_types = "wald", wald_df_types = "class_default", wald_se_types = c("class_default", "jackknife"
        ), wald_unavailable = FALSE), InferenceIncidLogBinomial = list(asymp_native = FALSE, bayesian_bootstrap_ci_types = c("percentile", 
    "basic", "wald", "studentized", "bootstrap-t", "bca"), bayesian_bootstrap_pval_types = c("percentile", 
    "symmetric", "wald", "studentized", "bootstrap-t", "bca"), bootstrap_ci_type_methods = character(0), 
        bootstrap_ci_types = c("percentile", "basic", "studentized", "bootstrap-t", "symmetric-percentile-t", 
        "bca", "prepivoted", "double-bootstrap", "calibrated", "smoothed"), bootstrap_pval_types = c("percentile", 
        "symmetric", "studentized", "bootstrap-t", "bca"), capabilities = c("bartlett_approximation", 
        "bayesian_bootstrap", "jackknife", "likelihood_tests", "nonparametric_bootstrap", "parametric_likelihood_bootstrap", 
        "randomization_bootstrap", "randomization_bootstrap_ci", "randomization_test", "standard_model_cache", 
        "wald"), default_procedure = "wald", default_se_procedure = "wald", delta_shift_by_estimand = list(
            conditional = TRUE), estimands = "conditional", estimate_types = c("raw", "param_bootstrap", 
        "jackknife_bc"), has_log_rank_test = FALSE, information = c("auto", "observed"), jackknife_units = c("observation", 
        "block", "cluster", "pair", "matched_set", "permuted_block", "observation_within_block"), likelihood_test_variance_default = "model", 
        likelihood_test_variances = "model", m_out_of_n_ci_types = "basic", m_out_of_n_pval_types = "centered", 
        method_defaults = list(compute_wald_confidence_interval = list(alpha = 0.05), compute_wald_two_sided_pval = list(
            delta = 0), compute_asymp_confidence_interval = list(alpha = 0.05), compute_asymp_two_sided_pval = list(
            delta = 0), compute_bootstrap_confidence_interval = list(alpha = 0.05, B = 501, type = NULL, 
            na.rm = TRUE, show_progress = TRUE, min_number_usable_samples = 5L, reimpute_missing_vals_each_resample = FALSE, 
            bootstrap_type = NULL), compute_bootstrap_two_sided_pval = list(delta = 0, B = 501, type = NULL, 
            na.rm = FALSE, show_progress = TRUE, min_number_usable_samples = 5L, min_fraction_usable_samples = 0.95, 
            reimpute_missing_vals_each_resample = FALSE, alternative = "two.sided", bootstrap_type = NULL), 
            compute_bayesian_bootstrap_confidence_interval = list(alpha = 0.05, B = 501, type = NULL, 
                na.rm = TRUE, show_progress = TRUE, min_number_usable_samples = 5L, weighting_unit_type = NULL), 
            compute_bayesian_bootstrap_two_sided_pval = list(delta = 0, B = 501, type = NULL, na.rm = FALSE, 
                show_progress = TRUE, min_number_usable_samples = 5L, weighting_unit_type = NULL, min_fraction_usable_samples = 0.95, 
                alternative = "two.sided"), compute_m_out_of_n_bootstrap_confidence_interval = list(alpha = 0.05, 
                B = 501, m = NULL, type = "basic", show_progress = TRUE, min_number_usable_samples = 5L, 
                bootstrap_type = NULL, scaling = "sqrt_n", min_fraction_usable_samples = 0.8, reimpute_missing_vals_each_resample = FALSE), 
            compute_m_out_of_n_bootstrap_two_sided_pval = list(delta = 0, B = 501, m = NULL, type = "centered", 
                show_progress = TRUE, min_number_usable_samples = 5L, bootstrap_type = NULL, scaling = "sqrt_n", 
                min_fraction_usable_samples = 0.8, reimpute_missing_vals_each_resample = FALSE, alternative = "two.sided"), 
            compute_subsampling_confidence_interval = list(alpha = 0.05, B = 501, b = NULL, type = "basic", 
                show_progress = TRUE, min_number_usable_samples = 5L, subsampling_type = NULL, scaling = "sqrt_n", 
                min_fraction_usable_samples = 0.8, reimpute_missing_vals_each_resample = FALSE), compute_subsampling_two_sided_pval = list(
                delta = 0, B = 501, b = NULL, type = "centered", show_progress = TRUE, min_number_usable_samples = 5L, 
                subsampling_type = NULL, scaling = "sqrt_n", min_fraction_usable_samples = 0.8, reimpute_missing_vals_each_resample = FALSE, 
                alternative = "two.sided"), compute_subsampling_sensitivity = list(B = 251, alpha = 0.05, 
                subsampling_type = NULL, scaling = "sqrt_n", show_progress = TRUE, reimpute_missing_vals_each_resample = FALSE), 
            compute_rand_confidence_interval = list(alpha = 0.05, r = 501, pval_epsilon = 0.005, show_progress = TRUE, 
                type = NULL, ci_search_control = NULL), compute_rand_two_sided_pval = list(r = 501, delta = 0, 
                na.rm = TRUE, show_progress = TRUE, permutations = NULL, type = NULL, alternative = "two.sided"), 
            compute_rand_bootstrap_confidence_interval = list(alpha = 0.05, B = 501, pval_epsilon = 0.005, 
                show_progress = TRUE, bootstrap_type = NULL, type = "percentile", reimpute_missing_vals_each_resample = FALSE), 
            compute_rand_bootstrap_two_sided_pval = list(B = 501, delta = 0, na.rm = TRUE, show_progress = TRUE, 
                bootstrap_type = NULL, type = "percentile", min_fraction_usable_samples = 0.95, reimpute_missing_vals_each_resample = FALSE, 
                alternative = "two.sided"), compute_exact_confidence_interval = list(), compute_exact_two_sided_pval_for_treatment_effect = list(), 
            compute_lik_ratio_bootstrap_confidence_interval = list(alpha = 0.05, B = 199, show_progress = FALSE, 
                min_number_usable_samples = 5L, max_attempts_per_replicate = 2L), compute_lik_ratio_bootstrap_two_sided_pval = list(
                delta = 0, B = 199, show_progress = FALSE, min_number_usable_samples = 5L, max_attempts_per_replicate = 2L), 
            compute_param_bootstrap_confidence_interval = list(alpha = 0.05, B = 199, show_progress = FALSE, 
                min_number_usable_samples = 5L, max_attempts_per_replicate = 2L), compute_param_bootstrap_pval = list(
                delta = "<required>", B = 199, show_progress = FALSE, min_number_usable_samples = 5L, 
                max_attempts_per_replicate = 2L), compute_param_bootstrap_estimate = list(B = 199, show_progress = FALSE, 
                min_number_usable_samples = 5L, max_attempts_per_replicate = 2L), compute_lik_ratio_bartlett_confidence_interval = list(
                alpha = 0.05, B = 99), compute_lik_ratio_bartlett_two_sided_pval = list(delta = 0, B = 99), 
            compute_lik_ratio_bartlett_approx_confidence_interval = list(alpha = 0.05, B = 99), compute_lik_ratio_bartlett_approx_two_sided_pval = list(
                delta = 0, B = 99), compute_jackknife_std_error = list(unit = "auto"), compute_jackknife_estimate = list(
                unit = "auto"), compute_jackknife_bias_estimate = list(unit = "auto"), compute_jackknife_wald_confidence_interval = list(
                alpha = 0.05, unit = "auto"), compute_jackknife_wald_two_sided_pval = list(delta = 0, 
                unit = "auto"), approximate_bootstrap_distribution_beta_hat_T = list(B = 501, show_progress = TRUE, 
                bootstrap_type = NULL, reimpute_missing_vals_each_resample = FALSE), approximate_bayesian_bootstrap_distribution_beta_hat_T = list(
                B = 501, show_progress = TRUE, weighting_unit_type = NULL), approximate_m_out_of_n_bootstrap_distribution_beta_hat_T = list(
                B = 501, m = NULL, show_progress = TRUE, bootstrap_type = NULL, scaling = "sqrt_n", reimpute_missing_vals_each_resample = FALSE), 
            approximate_subsampling_distribution_beta_hat_T = list(B = 501, b = NULL, show_progress = TRUE, 
                subsampling_type = NULL, scaling = "sqrt_n", reimpute_missing_vals_each_resample = FALSE), 
            approximate_rand_bootstrap_distribution_beta_hat_T = list(B = 501, delta = 0, show_progress = TRUE, 
                bootstrap_type = NULL, reimpute_missing_vals_each_resample = FALSE), approximate_randomization_distribution_beta_hat_T = list(
                r = 501, delta = 0, show_progress = TRUE, permutations = NULL), approximate_jackknife_distribution_beta_hat_T = list(
                unit = "auto")), no_effect_by_estimand = list(conditional = 0), rand_bootstrap_ci_types = c("percentile", 
        "studentized", "symmetric-percentile-t"), rand_bootstrap_pval_types = c("percentile", "studentized", 
        "symmetric-percentile-t"), rand_ci_types = "standard", rand_pval_has_alternative = TRUE, rand_pval_has_type = TRUE, 
        rand_pval_types = c("standard", "Zhang"), response_types = "incidence", subsampling_ci_types = "basic", 
        subsampling_pval_types = "centered", testing_types = c("wald", "score", "gradient", "lik_ratio", 
        "lik_ratio_bartlett_approx"), wald_df_types = "class_default", wald_se_types = c("class_default", 
        "jackknife"), wald_unavailable = FALSE), InferenceIncidLogRegr = list(asymp_native = FALSE, bayesian_bootstrap_ci_types = c("percentile", 
    "basic", "wald", "studentized", "bootstrap-t", "bca"), bayesian_bootstrap_pval_types = c("percentile", 
    "symmetric", "wald", "studentized", "bootstrap-t", "bca"), bootstrap_ci_type_methods = character(0), 
        bootstrap_ci_types = c("percentile", "basic", "studentized", "bootstrap-t", "symmetric-percentile-t", 
        "bca", "prepivoted", "double-bootstrap", "calibrated", "smoothed"), bootstrap_pval_types = c("percentile", 
        "symmetric", "studentized", "bootstrap-t", "bca"), capabilities = c("bartlett_approximation", 
        "bayesian_bootstrap", "jackknife", "likelihood_tests", "marginal_estimand", "nonparametric_bootstrap", 
        "parametric_likelihood_bootstrap", "randomization_bootstrap", "randomization_bootstrap_ci", "randomization_test", 
        "standard_model_cache", "wald"), default_procedure = "wald", default_se_procedure = "wald", delta_shift_by_estimand = list(
            conditional = TRUE, marginal_mean_diff = TRUE, marginal_ratio = TRUE), estimands = c("conditional", 
        "marginal_mean_diff", "marginal_ratio"), estimate_types = c("raw", "param_bootstrap", "jackknife_bc"
        ), has_log_rank_test = FALSE, information = c("auto", "fisher", "observed"), information_by_estimand = list(
            marginal_mean_diff = c("auto", "fisher", "observed"), marginal_ratio = c("auto", "fisher", 
            "observed")), jackknife_units = c("observation", "block", "cluster", "pair", "matched_set", 
        "permuted_block", "observation_within_block"), likelihood_test_variance_default = "model", likelihood_test_variances = "model", 
        m_out_of_n_ci_types = "basic", m_out_of_n_pval_types = "centered", method_defaults = list(compute_wald_confidence_interval = list(
            alpha = 0.05), compute_wald_two_sided_pval = list(delta = 0), compute_asymp_confidence_interval = list(
            alpha = 0.05), compute_asymp_two_sided_pval = list(delta = 0), compute_bootstrap_confidence_interval = list(
            alpha = 0.05, B = 501, type = NULL, na.rm = TRUE, show_progress = TRUE, min_number_usable_samples = 5L, 
            reimpute_missing_vals_each_resample = FALSE, bootstrap_type = NULL), compute_bootstrap_two_sided_pval = list(
            delta = 0, B = 501, type = NULL, na.rm = FALSE, show_progress = TRUE, min_number_usable_samples = 5L, 
            min_fraction_usable_samples = 0.95, reimpute_missing_vals_each_resample = FALSE, alternative = "two.sided", 
            bootstrap_type = NULL), compute_bayesian_bootstrap_confidence_interval = list(alpha = 0.05, 
            B = 501, type = NULL, na.rm = TRUE, show_progress = TRUE, min_number_usable_samples = 5L, 
            weighting_unit_type = NULL), compute_bayesian_bootstrap_two_sided_pval = list(delta = 0, 
            B = 501, type = NULL, na.rm = FALSE, show_progress = TRUE, min_number_usable_samples = 5L, 
            weighting_unit_type = NULL, min_fraction_usable_samples = 0.95, alternative = "two.sided"), 
            compute_m_out_of_n_bootstrap_confidence_interval = list(alpha = 0.05, B = 501, m = NULL, 
                type = "basic", show_progress = TRUE, min_number_usable_samples = 5L, bootstrap_type = NULL, 
                scaling = "sqrt_n", min_fraction_usable_samples = 0.8, reimpute_missing_vals_each_resample = FALSE), 
            compute_m_out_of_n_bootstrap_two_sided_pval = list(delta = 0, B = 501, m = NULL, type = "centered", 
                show_progress = TRUE, min_number_usable_samples = 5L, bootstrap_type = NULL, scaling = "sqrt_n", 
                min_fraction_usable_samples = 0.8, reimpute_missing_vals_each_resample = FALSE, alternative = "two.sided"), 
            compute_subsampling_confidence_interval = list(alpha = 0.05, B = 501, b = NULL, type = "basic", 
                show_progress = TRUE, min_number_usable_samples = 5L, subsampling_type = NULL, scaling = "sqrt_n", 
                min_fraction_usable_samples = 0.8, reimpute_missing_vals_each_resample = FALSE), compute_subsampling_two_sided_pval = list(
                delta = 0, B = 501, b = NULL, type = "centered", show_progress = TRUE, min_number_usable_samples = 5L, 
                subsampling_type = NULL, scaling = "sqrt_n", min_fraction_usable_samples = 0.8, reimpute_missing_vals_each_resample = FALSE, 
                alternative = "two.sided"), compute_subsampling_sensitivity = list(B = 251, alpha = 0.05, 
                subsampling_type = NULL, scaling = "sqrt_n", show_progress = TRUE, reimpute_missing_vals_each_resample = FALSE), 
            compute_rand_confidence_interval = list(alpha = 0.05, r = 501, pval_epsilon = 0.005, show_progress = TRUE, 
                type = NULL, ci_search_control = NULL), compute_rand_two_sided_pval = list(r = 501, delta = 0, 
                na.rm = TRUE, show_progress = TRUE, permutations = NULL, type = NULL, alternative = "two.sided"), 
            compute_rand_bootstrap_confidence_interval = list(alpha = 0.05, B = 501, pval_epsilon = 0.005, 
                show_progress = TRUE, bootstrap_type = NULL, type = "percentile", reimpute_missing_vals_each_resample = FALSE), 
            compute_rand_bootstrap_two_sided_pval = list(B = 501, delta = 0, na.rm = TRUE, show_progress = TRUE, 
                bootstrap_type = NULL, type = "percentile", min_fraction_usable_samples = 0.95, reimpute_missing_vals_each_resample = FALSE, 
                alternative = "two.sided"), compute_exact_confidence_interval = list(), compute_exact_two_sided_pval_for_treatment_effect = list(), 
            compute_lik_ratio_bootstrap_confidence_interval = list(alpha = 0.05, B = 199, show_progress = FALSE, 
                min_number_usable_samples = 5L, max_attempts_per_replicate = 2L), compute_lik_ratio_bootstrap_two_sided_pval = list(
                delta = 0, B = 199, show_progress = FALSE, min_number_usable_samples = 5L, max_attempts_per_replicate = 2L), 
            compute_param_bootstrap_confidence_interval = list(alpha = 0.05, B = 199, show_progress = FALSE, 
                min_number_usable_samples = 5L, max_attempts_per_replicate = 2L), compute_param_bootstrap_pval = list(
                delta = "<required>", B = 199, show_progress = FALSE, min_number_usable_samples = 5L, 
                max_attempts_per_replicate = 2L), compute_param_bootstrap_estimate = list(B = 199, show_progress = FALSE, 
                min_number_usable_samples = 5L, max_attempts_per_replicate = 2L), compute_lik_ratio_bartlett_confidence_interval = list(
                alpha = 0.05, B = 99), compute_lik_ratio_bartlett_two_sided_pval = list(delta = 0, B = 99), 
            compute_lik_ratio_bartlett_approx_confidence_interval = list(alpha = 0.05, B = 99), compute_lik_ratio_bartlett_approx_two_sided_pval = list(
                delta = 0, B = 99), compute_jackknife_std_error = list(unit = "auto"), compute_jackknife_estimate = list(
                unit = "auto"), compute_jackknife_bias_estimate = list(unit = "auto"), compute_jackknife_wald_confidence_interval = list(
                alpha = 0.05, unit = "auto"), compute_jackknife_wald_two_sided_pval = list(delta = 0, 
                unit = "auto"), approximate_bootstrap_distribution_beta_hat_T = list(B = 501, show_progress = TRUE, 
                bootstrap_type = NULL, reimpute_missing_vals_each_resample = FALSE), approximate_bayesian_bootstrap_distribution_beta_hat_T = list(
                B = 501, show_progress = TRUE, weighting_unit_type = NULL), approximate_m_out_of_n_bootstrap_distribution_beta_hat_T = list(
                B = 501, m = NULL, show_progress = TRUE, bootstrap_type = NULL, scaling = "sqrt_n", reimpute_missing_vals_each_resample = FALSE), 
            approximate_subsampling_distribution_beta_hat_T = list(B = 501, b = NULL, show_progress = TRUE, 
                subsampling_type = NULL, scaling = "sqrt_n", reimpute_missing_vals_each_resample = FALSE), 
            approximate_rand_bootstrap_distribution_beta_hat_T = list(B = 501, delta = 0, show_progress = TRUE, 
                bootstrap_type = NULL, reimpute_missing_vals_each_resample = FALSE), approximate_randomization_distribution_beta_hat_T = list(
                r = 501, delta = 0, show_progress = TRUE, permutations = NULL), approximate_jackknife_distribution_beta_hat_T = list(
                unit = "auto")), no_effect_by_estimand = list(conditional = 0, marginal_mean_diff = 0, 
            marginal_ratio = 0), rand_bootstrap_ci_types = c("percentile", "studentized", "symmetric-percentile-t"
        ), rand_bootstrap_pval_types = c("percentile", "studentized", "symmetric-percentile-t"), rand_ci_types = "standard", 
        rand_pval_has_alternative = TRUE, rand_pval_has_type = TRUE, rand_pval_types = c("standard", 
        "Zhang"), response_types = "incidence", subsampling_ci_types = "basic", subsampling_pval_types = "centered", 
        testing_types = c("wald", "score", "gradient", "lik_ratio", "lik_ratio_bartlett_approx"), testing_types_by_estimand = list(
            marginal_mean_diff = "wald", marginal_ratio = "wald"), wald_df_types = "class_default", wald_se_types = c("class_default", 
        "jackknife"), wald_unavailable = FALSE), InferenceIncidMiettinenNurminenRiskDiff = list(asymp_native = TRUE, 
        bayesian_bootstrap_ci_types = c("percentile", "basic", "wald", "studentized", "bootstrap-t", 
        "bca"), bayesian_bootstrap_pval_types = c("percentile", "symmetric", "wald", "studentized", "bootstrap-t", 
        "bca"), bootstrap_ci_type_methods = character(0), bootstrap_ci_types = c("percentile", "basic", 
        "studentized", "bootstrap-t", "symmetric-percentile-t", "bca", "prepivoted", "double-bootstrap", 
        "calibrated", "smoothed"), bootstrap_pval_types = c("percentile", "symmetric", "studentized", 
        "bootstrap-t", "bca"), capabilities = c("bayesian_bootstrap", "jackknife", "nonparametric_bootstrap", 
        "randomization_bootstrap", "randomization_bootstrap_ci", "randomization_test", "wald"), default_procedure = "asymp:native", 
        default_se_procedure = "wald", delta_shift_by_estimand = list(conditional = TRUE), estimands = "conditional", 
        estimate_types = c("raw", "jackknife_bc"), has_log_rank_test = FALSE, jackknife_units = c("observation", 
        "block", "cluster", "pair", "matched_set", "permuted_block", "observation_within_block"), m_out_of_n_ci_types = "basic", 
        m_out_of_n_pval_types = "centered", method_defaults = list(compute_wald_confidence_interval = list(
            alpha = 0.05), compute_wald_two_sided_pval = list(delta = 0), compute_asymp_confidence_interval = list(
            alpha = 0.05, pval_epsilon = 1e-07), compute_asymp_two_sided_pval = list(delta = 0), compute_bootstrap_confidence_interval = list(
            alpha = 0.05, B = 501, type = NULL, na.rm = TRUE, show_progress = TRUE, min_number_usable_samples = 5L, 
            reimpute_missing_vals_each_resample = FALSE, bootstrap_type = NULL), compute_bootstrap_two_sided_pval = list(
            delta = 0, B = 501, type = NULL, na.rm = FALSE, show_progress = TRUE, min_number_usable_samples = 5L, 
            min_fraction_usable_samples = 0.95, reimpute_missing_vals_each_resample = FALSE, alternative = "two.sided", 
            bootstrap_type = NULL), compute_bayesian_bootstrap_confidence_interval = list(alpha = 0.05, 
            B = 501, type = NULL, na.rm = TRUE, show_progress = TRUE, min_number_usable_samples = 5L, 
            weighting_unit_type = NULL), compute_bayesian_bootstrap_two_sided_pval = list(delta = 0, 
            B = 501, type = NULL, na.rm = FALSE, show_progress = TRUE, min_number_usable_samples = 5L, 
            weighting_unit_type = NULL, min_fraction_usable_samples = 0.95, alternative = "two.sided"), 
            compute_m_out_of_n_bootstrap_confidence_interval = list(alpha = 0.05, B = 501, m = NULL, 
                type = "basic", show_progress = TRUE, min_number_usable_samples = 5L, bootstrap_type = NULL, 
                scaling = "sqrt_n", min_fraction_usable_samples = 0.8, reimpute_missing_vals_each_resample = FALSE), 
            compute_m_out_of_n_bootstrap_two_sided_pval = list(delta = 0, B = 501, m = NULL, type = "centered", 
                show_progress = TRUE, min_number_usable_samples = 5L, bootstrap_type = NULL, scaling = "sqrt_n", 
                min_fraction_usable_samples = 0.8, reimpute_missing_vals_each_resample = FALSE, alternative = "two.sided"), 
            compute_subsampling_confidence_interval = list(alpha = 0.05, B = 501, b = NULL, type = "basic", 
                show_progress = TRUE, min_number_usable_samples = 5L, subsampling_type = NULL, scaling = "sqrt_n", 
                min_fraction_usable_samples = 0.8, reimpute_missing_vals_each_resample = FALSE), compute_subsampling_two_sided_pval = list(
                delta = 0, B = 501, b = NULL, type = "centered", show_progress = TRUE, min_number_usable_samples = 5L, 
                subsampling_type = NULL, scaling = "sqrt_n", min_fraction_usable_samples = 0.8, reimpute_missing_vals_each_resample = FALSE, 
                alternative = "two.sided"), compute_subsampling_sensitivity = list(B = 251, alpha = 0.05, 
                subsampling_type = NULL, scaling = "sqrt_n", show_progress = TRUE, reimpute_missing_vals_each_resample = FALSE), 
            compute_rand_confidence_interval = list(alpha = 0.05, r = 501, pval_epsilon = 0.005, show_progress = TRUE, 
                type = NULL, ci_search_control = NULL), compute_rand_two_sided_pval = list(r = 501, delta = 0, 
                na.rm = TRUE, show_progress = TRUE, permutations = NULL, alternative = "two.sided"), 
            compute_rand_bootstrap_confidence_interval = list(alpha = 0.05, B = 501, pval_epsilon = 0.005, 
                show_progress = TRUE, bootstrap_type = NULL, type = "percentile", reimpute_missing_vals_each_resample = FALSE), 
            compute_rand_bootstrap_two_sided_pval = list(B = 501, delta = 0, na.rm = TRUE, show_progress = TRUE, 
                bootstrap_type = NULL, type = "percentile", min_fraction_usable_samples = 0.95, reimpute_missing_vals_each_resample = FALSE, 
                alternative = "two.sided"), compute_exact_confidence_interval = list(), compute_exact_two_sided_pval_for_treatment_effect = list(), 
            compute_jackknife_std_error = list(unit = "auto"), compute_jackknife_estimate = list(unit = "auto"), 
            compute_jackknife_bias_estimate = list(unit = "auto"), compute_jackknife_wald_confidence_interval = list(
                alpha = 0.05, unit = "auto"), compute_jackknife_wald_two_sided_pval = list(delta = 0, 
                unit = "auto"), approximate_bootstrap_distribution_beta_hat_T = list(B = 501, show_progress = TRUE, 
                bootstrap_type = NULL, reimpute_missing_vals_each_resample = FALSE), approximate_bayesian_bootstrap_distribution_beta_hat_T = list(
                B = 501, show_progress = TRUE, weighting_unit_type = NULL), approximate_m_out_of_n_bootstrap_distribution_beta_hat_T = list(
                B = 501, m = NULL, show_progress = TRUE, bootstrap_type = NULL, scaling = "sqrt_n", reimpute_missing_vals_each_resample = FALSE), 
            approximate_subsampling_distribution_beta_hat_T = list(B = 501, b = NULL, show_progress = TRUE, 
                subsampling_type = NULL, scaling = "sqrt_n", reimpute_missing_vals_each_resample = FALSE), 
            approximate_rand_bootstrap_distribution_beta_hat_T = list(B = 501, delta = 0, show_progress = TRUE, 
                bootstrap_type = NULL, reimpute_missing_vals_each_resample = FALSE), approximate_randomization_distribution_beta_hat_T = list(
                r = 501, delta = 0, show_progress = TRUE, permutations = NULL), approximate_jackknife_distribution_beta_hat_T = list(
                unit = "auto")), no_effect_by_estimand = list(conditional = 0), rand_bootstrap_ci_types = c("percentile", 
        "studentized", "symmetric-percentile-t"), rand_bootstrap_pval_types = c("percentile", "studentized", 
        "symmetric-percentile-t"), rand_ci_types = "standard", rand_pval_has_alternative = TRUE, rand_pval_has_type = FALSE, 
        rand_pval_types = "standard", response_types = "incidence", subsampling_ci_types = "basic", subsampling_pval_types = "centered", 
        testing_types = "wald", wald_df_types = "class_default", wald_se_types = c("class_default", "jackknife"
        ), wald_unavailable = FALSE), InferenceIncidModifiedPoisson = list(asymp_native = FALSE, bayesian_bootstrap_ci_types = c("percentile", 
    "basic", "wald", "studentized", "bootstrap-t", "bca"), bayesian_bootstrap_pval_types = c("percentile", 
    "symmetric", "wald", "studentized", "bootstrap-t", "bca"), bootstrap_ci_type_methods = character(0), 
        bootstrap_ci_types = c("percentile", "basic", "studentized", "bootstrap-t", "symmetric-percentile-t", 
        "bca", "prepivoted", "double-bootstrap", "calibrated", "smoothed"), bootstrap_pval_types = c("percentile", 
        "symmetric", "studentized", "bootstrap-t", "bca"), capabilities = c("bayesian_bootstrap", "jackknife", 
        "likelihood_tests", "nonparametric_bootstrap", "randomization_bootstrap", "randomization_bootstrap_ci", 
        "randomization_test", "standard_model_cache", "wald"), default_procedure = "wald", default_se_procedure = "wald", 
        delta_shift_by_estimand = list(conditional = TRUE), estimands = "conditional", estimate_types = c("raw", 
        "jackknife_bc"), has_log_rank_test = FALSE, information = "auto", jackknife_units = c("observation", 
        "block", "cluster", "pair", "matched_set", "permuted_block", "observation_within_block"), likelihood_test_variance_default = "model", 
        likelihood_test_variances = "model", m_out_of_n_ci_types = "basic", m_out_of_n_pval_types = "centered", 
        method_defaults = list(compute_wald_confidence_interval = list(alpha = 0.05), compute_wald_two_sided_pval = list(
            delta = 0), compute_asymp_confidence_interval = list(alpha = 0.05), compute_asymp_two_sided_pval = list(
            delta = 0), compute_bootstrap_confidence_interval = list(alpha = 0.05, B = 501, type = NULL, 
            na.rm = TRUE, show_progress = TRUE, min_number_usable_samples = 5L, reimpute_missing_vals_each_resample = FALSE, 
            bootstrap_type = NULL), compute_bootstrap_two_sided_pval = list(delta = 0, B = 501, type = NULL, 
            na.rm = FALSE, show_progress = TRUE, min_number_usable_samples = 5L, min_fraction_usable_samples = 0.95, 
            reimpute_missing_vals_each_resample = FALSE, alternative = "two.sided", bootstrap_type = NULL), 
            compute_bayesian_bootstrap_confidence_interval = list(alpha = 0.05, B = 501, type = NULL, 
                na.rm = TRUE, show_progress = TRUE, min_number_usable_samples = 5L, weighting_unit_type = NULL), 
            compute_bayesian_bootstrap_two_sided_pval = list(delta = 0, B = 501, type = NULL, na.rm = FALSE, 
                show_progress = TRUE, min_number_usable_samples = 5L, weighting_unit_type = NULL, min_fraction_usable_samples = 0.95, 
                alternative = "two.sided"), compute_m_out_of_n_bootstrap_confidence_interval = list(alpha = 0.05, 
                B = 501, m = NULL, type = "basic", show_progress = TRUE, min_number_usable_samples = 5L, 
                bootstrap_type = NULL, scaling = "sqrt_n", min_fraction_usable_samples = 0.8, reimpute_missing_vals_each_resample = FALSE), 
            compute_m_out_of_n_bootstrap_two_sided_pval = list(delta = 0, B = 501, m = NULL, type = "centered", 
                show_progress = TRUE, min_number_usable_samples = 5L, bootstrap_type = NULL, scaling = "sqrt_n", 
                min_fraction_usable_samples = 0.8, reimpute_missing_vals_each_resample = FALSE, alternative = "two.sided"), 
            compute_subsampling_confidence_interval = list(alpha = 0.05, B = 501, b = NULL, type = "basic", 
                show_progress = TRUE, min_number_usable_samples = 5L, subsampling_type = NULL, scaling = "sqrt_n", 
                min_fraction_usable_samples = 0.8, reimpute_missing_vals_each_resample = FALSE), compute_subsampling_two_sided_pval = list(
                delta = 0, B = 501, b = NULL, type = "centered", show_progress = TRUE, min_number_usable_samples = 5L, 
                subsampling_type = NULL, scaling = "sqrt_n", min_fraction_usable_samples = 0.8, reimpute_missing_vals_each_resample = FALSE, 
                alternative = "two.sided"), compute_subsampling_sensitivity = list(B = 251, alpha = 0.05, 
                subsampling_type = NULL, scaling = "sqrt_n", show_progress = TRUE, reimpute_missing_vals_each_resample = FALSE), 
            compute_rand_confidence_interval = list(alpha = 0.05, r = 501, pval_epsilon = 0.005, show_progress = TRUE, 
                type = NULL, ci_search_control = NULL), compute_rand_two_sided_pval = list(r = 501, delta = 0, 
                na.rm = TRUE, show_progress = TRUE, permutations = NULL, type = NULL, alternative = "two.sided"), 
            compute_rand_bootstrap_confidence_interval = list(alpha = 0.05, B = 501, pval_epsilon = 0.005, 
                show_progress = TRUE, bootstrap_type = NULL, type = "percentile", reimpute_missing_vals_each_resample = FALSE), 
            compute_rand_bootstrap_two_sided_pval = list(B = 501, delta = 0, na.rm = TRUE, show_progress = TRUE, 
                bootstrap_type = NULL, type = "percentile", min_fraction_usable_samples = 0.95, reimpute_missing_vals_each_resample = FALSE, 
                alternative = "two.sided"), compute_exact_confidence_interval = list(), compute_exact_two_sided_pval_for_treatment_effect = list(), 
            compute_lik_ratio_bootstrap_confidence_interval = list(alpha = 0.05, B = 199, show_progress = FALSE, 
                min_number_usable_samples = 5L, max_attempts_per_replicate = 2L), compute_lik_ratio_bootstrap_two_sided_pval = list(
                delta = 0, B = 199, show_progress = FALSE, min_number_usable_samples = 5L, max_attempts_per_replicate = 2L), 
            compute_param_bootstrap_confidence_interval = list(alpha = 0.05, B = 199, show_progress = FALSE, 
                min_number_usable_samples = 5L, max_attempts_per_replicate = 2L), compute_param_bootstrap_pval = list(
                delta = "<required>", B = 199, show_progress = FALSE, min_number_usable_samples = 5L, 
                max_attempts_per_replicate = 2L), compute_param_bootstrap_estimate = list(B = 199, show_progress = FALSE, 
                min_number_usable_samples = 5L, max_attempts_per_replicate = 2L), compute_lik_ratio_bartlett_confidence_interval = list(
                alpha = 0.05, B = 99), compute_lik_ratio_bartlett_two_sided_pval = list(delta = 0, B = 99), 
            compute_lik_ratio_bartlett_approx_confidence_interval = list(alpha = 0.05, B = 99), compute_lik_ratio_bartlett_approx_two_sided_pval = list(
                delta = 0, B = 99), compute_jackknife_std_error = list(unit = "auto"), compute_jackknife_estimate = list(
                unit = "auto"), compute_jackknife_bias_estimate = list(unit = "auto"), compute_jackknife_wald_confidence_interval = list(
                alpha = 0.05, unit = "auto"), compute_jackknife_wald_two_sided_pval = list(delta = 0, 
                unit = "auto"), approximate_bootstrap_distribution_beta_hat_T = list(B = 501, show_progress = TRUE, 
                bootstrap_type = NULL, reimpute_missing_vals_each_resample = FALSE), approximate_bayesian_bootstrap_distribution_beta_hat_T = list(
                B = 501, show_progress = TRUE, weighting_unit_type = NULL), approximate_m_out_of_n_bootstrap_distribution_beta_hat_T = list(
                B = 501, m = NULL, show_progress = TRUE, bootstrap_type = NULL, scaling = "sqrt_n", reimpute_missing_vals_each_resample = FALSE), 
            approximate_subsampling_distribution_beta_hat_T = list(B = 501, b = NULL, show_progress = TRUE, 
                subsampling_type = NULL, scaling = "sqrt_n", reimpute_missing_vals_each_resample = FALSE), 
            approximate_rand_bootstrap_distribution_beta_hat_T = list(B = 501, delta = 0, show_progress = TRUE, 
                bootstrap_type = NULL, reimpute_missing_vals_each_resample = FALSE), approximate_randomization_distribution_beta_hat_T = list(
                r = 501, delta = 0, show_progress = TRUE, permutations = NULL), approximate_jackknife_distribution_beta_hat_T = list(
                unit = "auto")), no_effect_by_estimand = list(conditional = 0), rand_bootstrap_ci_types = c("percentile", 
        "studentized", "symmetric-percentile-t"), rand_bootstrap_pval_types = c("percentile", "studentized", 
        "symmetric-percentile-t"), rand_ci_types = "standard", rand_pval_has_alternative = TRUE, rand_pval_has_type = TRUE, 
        rand_pval_types = c("standard", "Zhang"), response_types = "incidence", subsampling_ci_types = "basic", 
        subsampling_pval_types = "centered", testing_types = "wald", wald_df_types = "class_default", 
        wald_se_types = c("class_default", "jackknife"), wald_unavailable = FALSE), InferenceIncidNewcombeRiskDiff = list(
        asymp_native = TRUE, bayesian_bootstrap_ci_types = c("percentile", "basic", "wald", "studentized", 
        "bootstrap-t", "bca"), bayesian_bootstrap_pval_types = c("percentile", "symmetric", "wald", "studentized", 
        "bootstrap-t", "bca"), bootstrap_ci_type_methods = character(0), bootstrap_ci_types = c("percentile", 
        "basic", "studentized", "bootstrap-t", "symmetric-percentile-t", "bca", "prepivoted", "double-bootstrap", 
        "calibrated", "smoothed"), bootstrap_pval_types = c("percentile", "symmetric", "studentized", 
        "bootstrap-t", "bca"), capabilities = c("bayesian_bootstrap", "jackknife", "nonparametric_bootstrap", 
        "randomization_bootstrap", "randomization_bootstrap_ci", "randomization_test", "wald"), default_procedure = "asymp:native", 
        default_se_procedure = "jackknife", delta_shift_by_estimand = list(conditional = TRUE), estimands = "conditional", 
        estimate_types = c("raw", "jackknife_bc"), has_log_rank_test = FALSE, jackknife_units = c("observation", 
        "block", "cluster", "pair", "matched_set", "permuted_block", "observation_within_block"), m_out_of_n_ci_types = "basic", 
        m_out_of_n_pval_types = "centered", method_defaults = list(compute_wald_confidence_interval = list(
            alpha = 0.05), compute_wald_two_sided_pval = list(delta = 0), compute_asymp_confidence_interval = list(
            alpha = 0.05), compute_asymp_two_sided_pval = list(delta = 0), compute_bootstrap_confidence_interval = list(
            alpha = 0.05, B = 501, type = NULL, na.rm = TRUE, show_progress = TRUE, min_number_usable_samples = 5L, 
            reimpute_missing_vals_each_resample = FALSE, bootstrap_type = NULL), compute_bootstrap_two_sided_pval = list(
            delta = 0, B = 501, type = NULL, na.rm = FALSE, show_progress = TRUE, min_number_usable_samples = 5L, 
            min_fraction_usable_samples = 0.95, reimpute_missing_vals_each_resample = FALSE, alternative = "two.sided", 
            bootstrap_type = NULL), compute_bayesian_bootstrap_confidence_interval = list(alpha = 0.05, 
            B = 501, type = NULL, na.rm = TRUE, show_progress = TRUE, min_number_usable_samples = 5L, 
            weighting_unit_type = NULL), compute_bayesian_bootstrap_two_sided_pval = list(delta = 0, 
            B = 501, type = NULL, na.rm = FALSE, show_progress = TRUE, min_number_usable_samples = 5L, 
            weighting_unit_type = NULL, min_fraction_usable_samples = 0.95, alternative = "two.sided"), 
            compute_m_out_of_n_bootstrap_confidence_interval = list(alpha = 0.05, B = 501, m = NULL, 
                type = "basic", show_progress = TRUE, min_number_usable_samples = 5L, bootstrap_type = NULL, 
                scaling = "sqrt_n", min_fraction_usable_samples = 0.8, reimpute_missing_vals_each_resample = FALSE), 
            compute_m_out_of_n_bootstrap_two_sided_pval = list(delta = 0, B = 501, m = NULL, type = "centered", 
                show_progress = TRUE, min_number_usable_samples = 5L, bootstrap_type = NULL, scaling = "sqrt_n", 
                min_fraction_usable_samples = 0.8, reimpute_missing_vals_each_resample = FALSE, alternative = "two.sided"), 
            compute_subsampling_confidence_interval = list(alpha = 0.05, B = 501, b = NULL, type = "basic", 
                show_progress = TRUE, min_number_usable_samples = 5L, subsampling_type = NULL, scaling = "sqrt_n", 
                min_fraction_usable_samples = 0.8, reimpute_missing_vals_each_resample = FALSE), compute_subsampling_two_sided_pval = list(
                delta = 0, B = 501, b = NULL, type = "centered", show_progress = TRUE, min_number_usable_samples = 5L, 
                subsampling_type = NULL, scaling = "sqrt_n", min_fraction_usable_samples = 0.8, reimpute_missing_vals_each_resample = FALSE, 
                alternative = "two.sided"), compute_subsampling_sensitivity = list(B = 251, alpha = 0.05, 
                subsampling_type = NULL, scaling = "sqrt_n", show_progress = TRUE, reimpute_missing_vals_each_resample = FALSE), 
            compute_rand_confidence_interval = list(alpha = 0.05, r = 501, pval_epsilon = 0.005, show_progress = TRUE, 
                type = NULL, ci_search_control = NULL), compute_rand_two_sided_pval = list(r = 501, delta = 0, 
                na.rm = TRUE, show_progress = TRUE, permutations = NULL, alternative = "two.sided"), 
            compute_rand_bootstrap_confidence_interval = list(alpha = 0.05, B = 501, pval_epsilon = 0.005, 
                show_progress = TRUE, bootstrap_type = NULL, type = "percentile", reimpute_missing_vals_each_resample = FALSE), 
            compute_rand_bootstrap_two_sided_pval = list(B = 501, delta = 0, na.rm = TRUE, show_progress = TRUE, 
                bootstrap_type = NULL, type = "percentile", min_fraction_usable_samples = 0.95, reimpute_missing_vals_each_resample = FALSE, 
                alternative = "two.sided"), compute_exact_confidence_interval = list(), compute_exact_two_sided_pval_for_treatment_effect = list(), 
            compute_jackknife_std_error = list(unit = "auto"), compute_jackknife_estimate = list(unit = "auto"), 
            compute_jackknife_bias_estimate = list(unit = "auto"), compute_jackknife_wald_confidence_interval = list(
                alpha = 0.05, unit = "auto"), compute_jackknife_wald_two_sided_pval = list(delta = 0, 
                unit = "auto"), approximate_bootstrap_distribution_beta_hat_T = list(B = 501, show_progress = TRUE, 
                bootstrap_type = NULL, reimpute_missing_vals_each_resample = FALSE), approximate_bayesian_bootstrap_distribution_beta_hat_T = list(
                B = 501, show_progress = TRUE, weighting_unit_type = NULL), approximate_m_out_of_n_bootstrap_distribution_beta_hat_T = list(
                B = 501, m = NULL, show_progress = TRUE, bootstrap_type = NULL, scaling = "sqrt_n", reimpute_missing_vals_each_resample = FALSE), 
            approximate_subsampling_distribution_beta_hat_T = list(B = 501, b = NULL, show_progress = TRUE, 
                subsampling_type = NULL, scaling = "sqrt_n", reimpute_missing_vals_each_resample = FALSE), 
            approximate_rand_bootstrap_distribution_beta_hat_T = list(B = 501, delta = 0, show_progress = TRUE, 
                bootstrap_type = NULL, reimpute_missing_vals_each_resample = FALSE), approximate_randomization_distribution_beta_hat_T = list(
                r = 501, delta = 0, show_progress = TRUE, permutations = NULL), approximate_jackknife_distribution_beta_hat_T = list(
                unit = "auto")), no_effect_by_estimand = list(conditional = 0), rand_bootstrap_ci_types = c("percentile", 
        "studentized", "symmetric-percentile-t"), rand_bootstrap_pval_types = c("percentile", "studentized", 
        "symmetric-percentile-t"), rand_ci_types = "standard", rand_pval_has_alternative = TRUE, rand_pval_has_type = FALSE, 
        rand_pval_types = "standard", response_types = "incidence", subsampling_ci_types = "basic", subsampling_pval_types = "centered", 
        testing_types = character(0), wald_df_types = "class_default", wald_se_types = c("class_default", 
        "jackknife"), wald_unavailable = TRUE), InferenceIncidProbitRegr = list(asymp_native = FALSE, 
        bayesian_bootstrap_ci_types = c("percentile", "basic", "wald", "studentized", "bootstrap-t", 
        "bca"), bayesian_bootstrap_pval_types = c("percentile", "symmetric", "wald", "studentized", "bootstrap-t", 
        "bca"), bootstrap_ci_type_methods = character(0), bootstrap_ci_types = c("percentile", "basic", 
        "studentized", "bootstrap-t", "symmetric-percentile-t", "bca", "prepivoted", "double-bootstrap", 
        "calibrated", "smoothed"), bootstrap_pval_types = c("percentile", "symmetric", "studentized", 
        "bootstrap-t", "bca"), capabilities = c("bartlett_approximation", "bayesian_bootstrap", "jackknife", 
        "likelihood_tests", "nonparametric_bootstrap", "parametric_likelihood_bootstrap", "randomization_bootstrap", 
        "randomization_bootstrap_ci", "randomization_test", "standard_model_cache", "wald"), default_procedure = "wald", 
        default_se_procedure = "wald", delta_shift_by_estimand = list(conditional = TRUE), estimands = "conditional", 
        estimate_types = c("raw", "param_bootstrap", "jackknife_bc"), has_log_rank_test = FALSE, information = c("auto", 
        "fisher", "observed"), jackknife_units = c("observation", "block", "cluster", "pair", "matched_set", 
        "permuted_block", "observation_within_block"), likelihood_test_variance_default = "model", likelihood_test_variances = "model", 
        m_out_of_n_ci_types = "basic", m_out_of_n_pval_types = "centered", method_defaults = list(compute_wald_confidence_interval = list(
            alpha = 0.05), compute_wald_two_sided_pval = list(delta = 0), compute_asymp_confidence_interval = list(
            alpha = 0.05), compute_asymp_two_sided_pval = list(delta = 0), compute_bootstrap_confidence_interval = list(
            alpha = 0.05, B = 501, type = NULL, na.rm = TRUE, show_progress = TRUE, min_number_usable_samples = 5L, 
            reimpute_missing_vals_each_resample = FALSE, bootstrap_type = NULL), compute_bootstrap_two_sided_pval = list(
            delta = 0, B = 501, type = NULL, na.rm = FALSE, show_progress = TRUE, min_number_usable_samples = 5L, 
            min_fraction_usable_samples = 0.95, reimpute_missing_vals_each_resample = FALSE, alternative = "two.sided", 
            bootstrap_type = NULL), compute_bayesian_bootstrap_confidence_interval = list(alpha = 0.05, 
            B = 501, type = NULL, na.rm = TRUE, show_progress = TRUE, min_number_usable_samples = 5L, 
            weighting_unit_type = NULL), compute_bayesian_bootstrap_two_sided_pval = list(delta = 0, 
            B = 501, type = NULL, na.rm = FALSE, show_progress = TRUE, min_number_usable_samples = 5L, 
            weighting_unit_type = NULL, min_fraction_usable_samples = 0.95, alternative = "two.sided"), 
            compute_m_out_of_n_bootstrap_confidence_interval = list(alpha = 0.05, B = 501, m = NULL, 
                type = "basic", show_progress = TRUE, min_number_usable_samples = 5L, bootstrap_type = NULL, 
                scaling = "sqrt_n", min_fraction_usable_samples = 0.8, reimpute_missing_vals_each_resample = FALSE), 
            compute_m_out_of_n_bootstrap_two_sided_pval = list(delta = 0, B = 501, m = NULL, type = "centered", 
                show_progress = TRUE, min_number_usable_samples = 5L, bootstrap_type = NULL, scaling = "sqrt_n", 
                min_fraction_usable_samples = 0.8, reimpute_missing_vals_each_resample = FALSE, alternative = "two.sided"), 
            compute_subsampling_confidence_interval = list(alpha = 0.05, B = 501, b = NULL, type = "basic", 
                show_progress = TRUE, min_number_usable_samples = 5L, subsampling_type = NULL, scaling = "sqrt_n", 
                min_fraction_usable_samples = 0.8, reimpute_missing_vals_each_resample = FALSE), compute_subsampling_two_sided_pval = list(
                delta = 0, B = 501, b = NULL, type = "centered", show_progress = TRUE, min_number_usable_samples = 5L, 
                subsampling_type = NULL, scaling = "sqrt_n", min_fraction_usable_samples = 0.8, reimpute_missing_vals_each_resample = FALSE, 
                alternative = "two.sided"), compute_subsampling_sensitivity = list(B = 251, alpha = 0.05, 
                subsampling_type = NULL, scaling = "sqrt_n", show_progress = TRUE, reimpute_missing_vals_each_resample = FALSE), 
            compute_rand_confidence_interval = list(alpha = 0.05, r = 501, pval_epsilon = 0.005, show_progress = TRUE, 
                type = NULL, ci_search_control = NULL), compute_rand_two_sided_pval = list(r = 501, delta = 0, 
                na.rm = TRUE, show_progress = TRUE, permutations = NULL, type = NULL, alternative = "two.sided"), 
            compute_rand_bootstrap_confidence_interval = list(alpha = 0.05, B = 501, pval_epsilon = 0.005, 
                show_progress = TRUE, bootstrap_type = NULL, type = "percentile", reimpute_missing_vals_each_resample = FALSE), 
            compute_rand_bootstrap_two_sided_pval = list(B = 501, delta = 0, na.rm = TRUE, show_progress = TRUE, 
                bootstrap_type = NULL, type = "percentile", min_fraction_usable_samples = 0.95, reimpute_missing_vals_each_resample = FALSE, 
                alternative = "two.sided"), compute_exact_confidence_interval = list(), compute_exact_two_sided_pval_for_treatment_effect = list(), 
            compute_lik_ratio_bootstrap_confidence_interval = list(alpha = 0.05, B = 199, show_progress = FALSE, 
                min_number_usable_samples = 5L, max_attempts_per_replicate = 2L), compute_lik_ratio_bootstrap_two_sided_pval = list(
                delta = 0, B = 199, show_progress = FALSE, min_number_usable_samples = 5L, max_attempts_per_replicate = 2L), 
            compute_param_bootstrap_confidence_interval = list(alpha = 0.05, B = 199, show_progress = FALSE, 
                min_number_usable_samples = 5L, max_attempts_per_replicate = 2L), compute_param_bootstrap_pval = list(
                delta = "<required>", B = 199, show_progress = FALSE, min_number_usable_samples = 5L, 
                max_attempts_per_replicate = 2L), compute_param_bootstrap_estimate = list(B = 199, show_progress = FALSE, 
                min_number_usable_samples = 5L, max_attempts_per_replicate = 2L), compute_lik_ratio_bartlett_confidence_interval = list(
                alpha = 0.05, B = 99), compute_lik_ratio_bartlett_two_sided_pval = list(delta = 0, B = 99), 
            compute_lik_ratio_bartlett_approx_confidence_interval = list(alpha = 0.05, B = 99), compute_lik_ratio_bartlett_approx_two_sided_pval = list(
                delta = 0, B = 99), compute_jackknife_std_error = list(unit = "auto"), compute_jackknife_estimate = list(
                unit = "auto"), compute_jackknife_bias_estimate = list(unit = "auto"), compute_jackknife_wald_confidence_interval = list(
                alpha = 0.05, unit = "auto"), compute_jackknife_wald_two_sided_pval = list(delta = 0, 
                unit = "auto"), approximate_bootstrap_distribution_beta_hat_T = list(B = 501, show_progress = TRUE, 
                bootstrap_type = NULL, reimpute_missing_vals_each_resample = FALSE), approximate_bayesian_bootstrap_distribution_beta_hat_T = list(
                B = 501, show_progress = TRUE, weighting_unit_type = NULL), approximate_m_out_of_n_bootstrap_distribution_beta_hat_T = list(
                B = 501, m = NULL, show_progress = TRUE, bootstrap_type = NULL, scaling = "sqrt_n", reimpute_missing_vals_each_resample = FALSE), 
            approximate_subsampling_distribution_beta_hat_T = list(B = 501, b = NULL, show_progress = TRUE, 
                subsampling_type = NULL, scaling = "sqrt_n", reimpute_missing_vals_each_resample = FALSE), 
            approximate_rand_bootstrap_distribution_beta_hat_T = list(B = 501, delta = 0, show_progress = TRUE, 
                bootstrap_type = NULL, reimpute_missing_vals_each_resample = FALSE), approximate_randomization_distribution_beta_hat_T = list(
                r = 501, delta = 0, show_progress = TRUE, permutations = NULL), approximate_jackknife_distribution_beta_hat_T = list(
                unit = "auto")), no_effect_by_estimand = list(conditional = 0), rand_bootstrap_ci_types = c("percentile", 
        "studentized", "symmetric-percentile-t"), rand_bootstrap_pval_types = c("percentile", "studentized", 
        "symmetric-percentile-t"), rand_ci_types = "standard", rand_pval_has_alternative = TRUE, rand_pval_has_type = TRUE, 
        rand_pval_types = c("standard", "Zhang"), response_types = "incidence", subsampling_ci_types = "basic", 
        subsampling_pval_types = "centered", testing_types = c("wald", "score", "gradient", "lik_ratio", 
        "lik_ratio_bartlett_approx"), wald_df_types = "class_default", wald_se_types = c("class_default", 
        "jackknife"), wald_unavailable = FALSE), InferenceIncidRiskDiff = list(asymp_native = FALSE, 
        bayesian_bootstrap_ci_types = c("percentile", "basic", "wald", "studentized", "bootstrap-t", 
        "bca"), bayesian_bootstrap_pval_types = c("percentile", "symmetric", "wald", "studentized", "bootstrap-t", 
        "bca"), bootstrap_ci_type_methods = character(0), bootstrap_ci_types = c("percentile", "basic", 
        "studentized", "bootstrap-t", "symmetric-percentile-t", "bca", "prepivoted", "double-bootstrap", 
        "calibrated", "smoothed"), bootstrap_pval_types = c("percentile", "symmetric", "studentized", 
        "bootstrap-t", "bca"), capabilities = c("bayesian_bootstrap", "jackknife", "nonparametric_bootstrap", 
        "randomization_bootstrap", "randomization_bootstrap_ci", "randomization_test", "wald"), default_procedure = "wald", 
        default_se_procedure = "wald", delta_shift_by_estimand = list(conditional = TRUE), estimands = "conditional", 
        estimate_types = c("raw", "jackknife_bc"), has_log_rank_test = FALSE, jackknife_units = c("observation", 
        "block", "cluster", "pair", "matched_set", "permuted_block", "observation_within_block"), m_out_of_n_ci_types = "basic", 
        m_out_of_n_pval_types = "centered", method_defaults = list(compute_wald_confidence_interval = list(
            alpha = 0.05), compute_wald_two_sided_pval = list(delta = 0), compute_asymp_confidence_interval = list(
            alpha = 0.05), compute_asymp_two_sided_pval = list(delta = 0), compute_bootstrap_confidence_interval = list(
            alpha = 0.05, B = 501, type = NULL, na.rm = TRUE, show_progress = TRUE, min_number_usable_samples = 5L, 
            reimpute_missing_vals_each_resample = FALSE, bootstrap_type = NULL), compute_bootstrap_two_sided_pval = list(
            delta = 0, B = 501, type = NULL, na.rm = FALSE, show_progress = TRUE, min_number_usable_samples = 5L, 
            min_fraction_usable_samples = 0.95, reimpute_missing_vals_each_resample = FALSE, alternative = "two.sided", 
            bootstrap_type = NULL), compute_bayesian_bootstrap_confidence_interval = list(alpha = 0.05, 
            B = 501, type = NULL, na.rm = TRUE, show_progress = TRUE, min_number_usable_samples = 5L, 
            weighting_unit_type = NULL), compute_bayesian_bootstrap_two_sided_pval = list(delta = 0, 
            B = 501, type = NULL, na.rm = FALSE, show_progress = TRUE, min_number_usable_samples = 5L, 
            weighting_unit_type = NULL, min_fraction_usable_samples = 0.95, alternative = "two.sided"), 
            compute_m_out_of_n_bootstrap_confidence_interval = list(alpha = 0.05, B = 501, m = NULL, 
                type = "basic", show_progress = TRUE, min_number_usable_samples = 5L, bootstrap_type = NULL, 
                scaling = "sqrt_n", min_fraction_usable_samples = 0.8, reimpute_missing_vals_each_resample = FALSE), 
            compute_m_out_of_n_bootstrap_two_sided_pval = list(delta = 0, B = 501, m = NULL, type = "centered", 
                show_progress = TRUE, min_number_usable_samples = 5L, bootstrap_type = NULL, scaling = "sqrt_n", 
                min_fraction_usable_samples = 0.8, reimpute_missing_vals_each_resample = FALSE, alternative = "two.sided"), 
            compute_subsampling_confidence_interval = list(alpha = 0.05, B = 501, b = NULL, type = "basic", 
                show_progress = TRUE, min_number_usable_samples = 5L, subsampling_type = NULL, scaling = "sqrt_n", 
                min_fraction_usable_samples = 0.8, reimpute_missing_vals_each_resample = FALSE), compute_subsampling_two_sided_pval = list(
                delta = 0, B = 501, b = NULL, type = "centered", show_progress = TRUE, min_number_usable_samples = 5L, 
                subsampling_type = NULL, scaling = "sqrt_n", min_fraction_usable_samples = 0.8, reimpute_missing_vals_each_resample = FALSE, 
                alternative = "two.sided"), compute_subsampling_sensitivity = list(B = 251, alpha = 0.05, 
                subsampling_type = NULL, scaling = "sqrt_n", show_progress = TRUE, reimpute_missing_vals_each_resample = FALSE), 
            compute_rand_confidence_interval = list(alpha = 0.05, r = 501, pval_epsilon = 0.005, show_progress = TRUE, 
                type = NULL, ci_search_control = NULL), compute_rand_two_sided_pval = list(r = 501, delta = 0, 
                na.rm = TRUE, show_progress = TRUE, permutations = NULL, type = NULL, alternative = "two.sided"), 
            compute_rand_bootstrap_confidence_interval = list(alpha = 0.05, B = 501, pval_epsilon = 0.005, 
                show_progress = TRUE, bootstrap_type = NULL, type = "percentile", reimpute_missing_vals_each_resample = FALSE), 
            compute_rand_bootstrap_two_sided_pval = list(B = 501, delta = 0, na.rm = TRUE, show_progress = TRUE, 
                bootstrap_type = NULL, type = "percentile", min_fraction_usable_samples = 0.95, reimpute_missing_vals_each_resample = FALSE, 
                alternative = "two.sided"), compute_exact_confidence_interval = list(), compute_exact_two_sided_pval_for_treatment_effect = list(), 
            compute_jackknife_std_error = list(unit = "auto"), compute_jackknife_estimate = list(unit = "auto"), 
            compute_jackknife_bias_estimate = list(unit = "auto"), compute_jackknife_wald_confidence_interval = list(
                alpha = 0.05, unit = "auto"), compute_jackknife_wald_two_sided_pval = list(delta = 0, 
                unit = "auto"), approximate_bootstrap_distribution_beta_hat_T = list(B = 501, show_progress = TRUE, 
                bootstrap_type = NULL, reimpute_missing_vals_each_resample = FALSE), approximate_bayesian_bootstrap_distribution_beta_hat_T = list(
                B = 501, show_progress = TRUE, weighting_unit_type = NULL), approximate_m_out_of_n_bootstrap_distribution_beta_hat_T = list(
                B = 501, m = NULL, show_progress = TRUE, bootstrap_type = NULL, scaling = "sqrt_n", reimpute_missing_vals_each_resample = FALSE), 
            approximate_subsampling_distribution_beta_hat_T = list(B = 501, b = NULL, show_progress = TRUE, 
                subsampling_type = NULL, scaling = "sqrt_n", reimpute_missing_vals_each_resample = FALSE), 
            approximate_rand_bootstrap_distribution_beta_hat_T = list(B = 501, delta = 0, show_progress = TRUE, 
                bootstrap_type = NULL, reimpute_missing_vals_each_resample = FALSE), approximate_randomization_distribution_beta_hat_T = list(
                r = 501, delta = 0, show_progress = TRUE, permutations = NULL), approximate_jackknife_distribution_beta_hat_T = list(
                unit = "auto")), no_effect_by_estimand = list(conditional = 0), rand_bootstrap_ci_types = c("percentile", 
        "studentized", "symmetric-percentile-t"), rand_bootstrap_pval_types = c("percentile", "studentized", 
        "symmetric-percentile-t"), rand_ci_types = "standard", rand_pval_has_alternative = TRUE, rand_pval_has_type = TRUE, 
        rand_pval_types = c("standard", "Zhang"), response_types = "incidence", subsampling_ci_types = "basic", 
        subsampling_pval_types = "centered", testing_types = "wald", wald_df_types = "class_default", 
        wald_se_types = c("class_default", "jackknife"), wald_unavailable = FALSE), InferenceIncidWald = list(
        asymp_native = FALSE, bayesian_bootstrap_ci_types = c("percentile", "basic", "wald", "studentized", 
        "bootstrap-t", "bca"), bayesian_bootstrap_pval_types = c("percentile", "symmetric", "wald", "studentized", 
        "bootstrap-t", "bca"), bootstrap_ci_type_methods = character(0), bootstrap_ci_types = c("percentile", 
        "basic", "studentized", "bootstrap-t", "symmetric-percentile-t", "bca", "prepivoted", "double-bootstrap", 
        "calibrated", "smoothed"), bootstrap_pval_types = c("percentile", "symmetric", "studentized", 
        "bootstrap-t", "bca"), capabilities = c("bayesian_bootstrap", "jackknife", "nonparametric_bootstrap", 
        "randomization_bootstrap", "randomization_bootstrap_ci", "randomization_test", "wald"), default_procedure = "wald", 
        default_se_procedure = "wald", delta_shift_by_estimand = list(conditional = TRUE), estimands = "conditional", 
        estimate_types = c("raw", "jackknife_bc"), has_log_rank_test = FALSE, jackknife_units = c("observation", 
        "block", "cluster", "pair", "matched_set", "permuted_block", "observation_within_block"), m_out_of_n_ci_types = "basic", 
        m_out_of_n_pval_types = "centered", method_defaults = list(compute_wald_confidence_interval = list(
            alpha = 0.05), compute_wald_two_sided_pval = list(delta = 0), compute_asymp_confidence_interval = list(
            alpha = 0.05), compute_asymp_two_sided_pval = list(delta = 0), compute_bootstrap_confidence_interval = list(
            alpha = 0.05, B = 501, type = NULL, na.rm = TRUE, show_progress = TRUE, min_number_usable_samples = 5L, 
            reimpute_missing_vals_each_resample = FALSE, bootstrap_type = NULL), compute_bootstrap_two_sided_pval = list(
            delta = 0, B = 501, type = NULL, na.rm = FALSE, show_progress = TRUE, min_number_usable_samples = 5L, 
            min_fraction_usable_samples = 0.95, reimpute_missing_vals_each_resample = FALSE, alternative = "two.sided", 
            bootstrap_type = NULL), compute_bayesian_bootstrap_confidence_interval = list(alpha = 0.05, 
            B = 501, type = NULL, na.rm = TRUE, show_progress = TRUE, min_number_usable_samples = 5L, 
            weighting_unit_type = NULL), compute_bayesian_bootstrap_two_sided_pval = list(delta = 0, 
            B = 501, type = NULL, na.rm = FALSE, show_progress = TRUE, min_number_usable_samples = 5L, 
            weighting_unit_type = NULL, min_fraction_usable_samples = 0.95, alternative = "two.sided"), 
            compute_m_out_of_n_bootstrap_confidence_interval = list(alpha = 0.05, B = 501, m = NULL, 
                type = "basic", show_progress = TRUE, min_number_usable_samples = 5L, bootstrap_type = NULL, 
                scaling = "sqrt_n", min_fraction_usable_samples = 0.8, reimpute_missing_vals_each_resample = FALSE), 
            compute_m_out_of_n_bootstrap_two_sided_pval = list(delta = 0, B = 501, m = NULL, type = "centered", 
                show_progress = TRUE, min_number_usable_samples = 5L, bootstrap_type = NULL, scaling = "sqrt_n", 
                min_fraction_usable_samples = 0.8, reimpute_missing_vals_each_resample = FALSE, alternative = "two.sided"), 
            compute_subsampling_confidence_interval = list(alpha = 0.05, B = 501, b = NULL, type = "basic", 
                show_progress = TRUE, min_number_usable_samples = 5L, subsampling_type = NULL, scaling = "sqrt_n", 
                min_fraction_usable_samples = 0.8, reimpute_missing_vals_each_resample = FALSE), compute_subsampling_two_sided_pval = list(
                delta = 0, B = 501, b = NULL, type = "centered", show_progress = TRUE, min_number_usable_samples = 5L, 
                subsampling_type = NULL, scaling = "sqrt_n", min_fraction_usable_samples = 0.8, reimpute_missing_vals_each_resample = FALSE, 
                alternative = "two.sided"), compute_subsampling_sensitivity = list(B = 251, alpha = 0.05, 
                subsampling_type = NULL, scaling = "sqrt_n", show_progress = TRUE, reimpute_missing_vals_each_resample = FALSE), 
            compute_rand_confidence_interval = list(alpha = 0.05, r = 501, pval_epsilon = 0.005, show_progress = TRUE, 
                type = NULL, ci_search_control = NULL), compute_rand_two_sided_pval = list(r = 501, delta = 0, 
                na.rm = TRUE, show_progress = TRUE, permutations = NULL, type = NULL, alternative = "two.sided"), 
            compute_rand_bootstrap_confidence_interval = list(alpha = 0.05, B = 501, pval_epsilon = 0.005, 
                show_progress = TRUE, bootstrap_type = NULL, type = "percentile", reimpute_missing_vals_each_resample = FALSE), 
            compute_rand_bootstrap_two_sided_pval = list(B = 501, delta = 0, na.rm = TRUE, show_progress = TRUE, 
                bootstrap_type = NULL, type = "percentile", min_fraction_usable_samples = 0.95, reimpute_missing_vals_each_resample = FALSE, 
                alternative = "two.sided"), compute_exact_confidence_interval = list(), compute_exact_two_sided_pval_for_treatment_effect = list(), 
            compute_jackknife_std_error = list(unit = "auto"), compute_jackknife_estimate = list(unit = "auto"), 
            compute_jackknife_bias_estimate = list(unit = "auto"), compute_jackknife_wald_confidence_interval = list(
                alpha = 0.05, unit = "auto"), compute_jackknife_wald_two_sided_pval = list(delta = 0, 
                unit = "auto"), approximate_bootstrap_distribution_beta_hat_T = list(B = 501, show_progress = TRUE, 
                bootstrap_type = NULL, reimpute_missing_vals_each_resample = FALSE), approximate_bayesian_bootstrap_distribution_beta_hat_T = list(
                B = 501, show_progress = TRUE, weighting_unit_type = NULL), approximate_m_out_of_n_bootstrap_distribution_beta_hat_T = list(
                B = 501, m = NULL, show_progress = TRUE, bootstrap_type = NULL, scaling = "sqrt_n", reimpute_missing_vals_each_resample = FALSE), 
            approximate_subsampling_distribution_beta_hat_T = list(B = 501, b = NULL, show_progress = TRUE, 
                subsampling_type = NULL, scaling = "sqrt_n", reimpute_missing_vals_each_resample = FALSE), 
            approximate_rand_bootstrap_distribution_beta_hat_T = list(B = 501, delta = 0, show_progress = TRUE, 
                bootstrap_type = NULL, reimpute_missing_vals_each_resample = FALSE), approximate_randomization_distribution_beta_hat_T = list(
                r = 501, delta = 0, show_progress = TRUE, permutations = NULL), approximate_jackknife_distribution_beta_hat_T = list(
                unit = "auto")), no_effect_by_estimand = list(conditional = 0), rand_bootstrap_ci_types = c("percentile", 
        "studentized", "symmetric-percentile-t"), rand_bootstrap_pval_types = c("percentile", "studentized", 
        "symmetric-percentile-t", "smoothed"), rand_ci_types = "standard", rand_pval_has_alternative = TRUE, 
        rand_pval_has_type = TRUE, rand_pval_types = c("standard", "Zhang"), response_types = "incidence", 
        subsampling_ci_types = "basic", subsampling_pval_types = "centered", testing_types = "wald", 
        wald_df_types = "class_default", wald_se_types = c("class_default", "jackknife"), wald_unavailable = FALSE), 
    InferenceOrdinalAdjCatLogitRegr = list(asymp_native = FALSE, bayesian_bootstrap_ci_types = c("percentile", 
    "basic", "wald", "studentized", "bootstrap-t", "bca"), bayesian_bootstrap_pval_types = c("percentile", 
    "symmetric", "wald", "studentized", "bootstrap-t", "bca"), bootstrap_ci_type_methods = character(0), 
        bootstrap_ci_types = c("percentile", "basic", "studentized", "bootstrap-t", "symmetric-percentile-t", 
        "bca", "prepivoted", "double-bootstrap", "calibrated", "smoothed"), bootstrap_pval_types = c("percentile", 
        "symmetric", "studentized", "bootstrap-t", "bca"), capabilities = c("bartlett_approximation", 
        "jackknife", "likelihood_tests", "nonparametric_bootstrap", "parametric_likelihood_bootstrap", 
        "randomization_bootstrap", "randomization_test", "standard_model_cache", "wald"), default_procedure = "wald", 
        default_se_procedure = "wald", delta_shift_by_estimand = list(conditional = TRUE), estimands = "conditional", 
        estimate_types = c("raw", "param_bootstrap", "jackknife_bc"), has_log_rank_test = FALSE, information = c("auto", 
        "observed"), jackknife_units = c("observation", "block", "cluster", "pair", "matched_set", "permuted_block", 
        "observation_within_block"), likelihood_test_variance_default = "model", likelihood_test_variances = "model", 
        m_out_of_n_ci_types = "basic", m_out_of_n_pval_types = "centered", method_defaults = list(compute_wald_confidence_interval = list(
            alpha = 0.05), compute_wald_two_sided_pval = list(delta = 0), compute_asymp_confidence_interval = list(
            alpha = 0.05), compute_asymp_two_sided_pval = list(delta = 0), compute_bootstrap_confidence_interval = list(
            alpha = 0.05, B = 501, type = NULL, na.rm = TRUE, show_progress = TRUE, min_number_usable_samples = 5L, 
            reimpute_missing_vals_each_resample = FALSE, bootstrap_type = NULL), compute_bootstrap_two_sided_pval = list(
            delta = 0, B = 501, type = NULL, na.rm = FALSE, show_progress = TRUE, min_number_usable_samples = 5L, 
            min_fraction_usable_samples = 0.95, reimpute_missing_vals_each_resample = FALSE, alternative = "two.sided", 
            bootstrap_type = NULL), compute_bayesian_bootstrap_confidence_interval = list(alpha = 0.05, 
            B = 501, type = NULL, na.rm = TRUE, show_progress = TRUE, min_number_usable_samples = 5L, 
            weighting_unit_type = NULL), compute_bayesian_bootstrap_two_sided_pval = list(delta = 0, 
            B = 501, type = NULL, na.rm = FALSE, show_progress = TRUE, min_number_usable_samples = 5L, 
            weighting_unit_type = NULL, min_fraction_usable_samples = 0.95, alternative = "two.sided"), 
            compute_m_out_of_n_bootstrap_confidence_interval = list(alpha = 0.05, B = 501, m = NULL, 
                type = "basic", show_progress = TRUE, min_number_usable_samples = 5L, bootstrap_type = NULL, 
                scaling = "sqrt_n", min_fraction_usable_samples = 0.8, reimpute_missing_vals_each_resample = FALSE), 
            compute_m_out_of_n_bootstrap_two_sided_pval = list(delta = 0, B = 501, m = NULL, type = "centered", 
                show_progress = TRUE, min_number_usable_samples = 5L, bootstrap_type = NULL, scaling = "sqrt_n", 
                min_fraction_usable_samples = 0.8, reimpute_missing_vals_each_resample = FALSE, alternative = "two.sided"), 
            compute_subsampling_confidence_interval = list(alpha = 0.05, B = 501, b = NULL, type = "basic", 
                show_progress = TRUE, min_number_usable_samples = 5L, subsampling_type = NULL, scaling = "sqrt_n", 
                min_fraction_usable_samples = 0.8, reimpute_missing_vals_each_resample = FALSE), compute_subsampling_two_sided_pval = list(
                delta = 0, B = 501, b = NULL, type = "centered", show_progress = TRUE, min_number_usable_samples = 5L, 
                subsampling_type = NULL, scaling = "sqrt_n", min_fraction_usable_samples = 0.8, reimpute_missing_vals_each_resample = FALSE, 
                alternative = "two.sided"), compute_subsampling_sensitivity = list(B = 251, alpha = 0.05, 
                subsampling_type = NULL, scaling = "sqrt_n", show_progress = TRUE, reimpute_missing_vals_each_resample = FALSE), 
            compute_rand_confidence_interval = list(alpha = 0.05, r = 501, pval_epsilon = 0.005, show_progress = TRUE, 
                type = NULL, ci_search_control = NULL), compute_rand_two_sided_pval = list(r = 501, delta = 0, 
                na.rm = TRUE, show_progress = TRUE, permutations = NULL, alternative = "two.sided"), 
            compute_rand_bootstrap_confidence_interval = list(alpha = 0.05, B = 501, pval_epsilon = 0.005, 
                show_progress = TRUE, bootstrap_type = NULL, type = "percentile", reimpute_missing_vals_each_resample = FALSE), 
            compute_rand_bootstrap_two_sided_pval = list(B = 501, delta = 0, na.rm = TRUE, show_progress = TRUE, 
                bootstrap_type = NULL, type = "percentile", min_fraction_usable_samples = 0.95, reimpute_missing_vals_each_resample = FALSE, 
                alternative = "two.sided"), compute_exact_confidence_interval = list(), compute_exact_two_sided_pval_for_treatment_effect = list(), 
            compute_lik_ratio_bootstrap_confidence_interval = list(alpha = 0.05, B = 199, show_progress = FALSE, 
                min_number_usable_samples = 5L, max_attempts_per_replicate = 2L), compute_lik_ratio_bootstrap_two_sided_pval = list(
                delta = 0, B = 199, show_progress = FALSE, min_number_usable_samples = 5L, max_attempts_per_replicate = 2L), 
            compute_param_bootstrap_confidence_interval = list(alpha = 0.05, B = 199, show_progress = FALSE, 
                min_number_usable_samples = 5L, max_attempts_per_replicate = 2L), compute_param_bootstrap_pval = list(
                delta = "<required>", B = 199, show_progress = FALSE, min_number_usable_samples = 5L, 
                max_attempts_per_replicate = 2L), compute_param_bootstrap_estimate = list(B = 199, show_progress = FALSE, 
                min_number_usable_samples = 5L, max_attempts_per_replicate = 2L), compute_lik_ratio_bartlett_confidence_interval = list(
                alpha = 0.05, B = 99), compute_lik_ratio_bartlett_two_sided_pval = list(delta = 0, B = 99), 
            compute_lik_ratio_bartlett_approx_confidence_interval = list(alpha = 0.05, B = 99), compute_lik_ratio_bartlett_approx_two_sided_pval = list(
                delta = 0, B = 99), compute_jackknife_std_error = list(unit = "auto"), compute_jackknife_estimate = list(
                unit = "auto"), compute_jackknife_bias_estimate = list(unit = "auto"), compute_jackknife_wald_confidence_interval = list(
                alpha = 0.05, unit = "auto"), compute_jackknife_wald_two_sided_pval = list(delta = 0, 
                unit = "auto"), approximate_bootstrap_distribution_beta_hat_T = list(B = 501, show_progress = TRUE, 
                bootstrap_type = NULL, reimpute_missing_vals_each_resample = FALSE), approximate_bayesian_bootstrap_distribution_beta_hat_T = list(
                B = 501, show_progress = TRUE, weighting_unit_type = NULL), approximate_m_out_of_n_bootstrap_distribution_beta_hat_T = list(
                B = 501, m = NULL, show_progress = TRUE, bootstrap_type = NULL, scaling = "sqrt_n", reimpute_missing_vals_each_resample = FALSE), 
            approximate_subsampling_distribution_beta_hat_T = list(B = 501, b = NULL, show_progress = TRUE, 
                subsampling_type = NULL, scaling = "sqrt_n", reimpute_missing_vals_each_resample = FALSE), 
            approximate_rand_bootstrap_distribution_beta_hat_T = list(B = 501, delta = 0, show_progress = TRUE, 
                bootstrap_type = NULL, reimpute_missing_vals_each_resample = FALSE), approximate_randomization_distribution_beta_hat_T = list(
                r = 501, delta = 0, show_progress = TRUE, permutations = NULL), approximate_jackknife_distribution_beta_hat_T = list(
                unit = "auto")), no_effect_by_estimand = list(conditional = 0), rand_bootstrap_ci_types = c("percentile", 
        "studentized", "symmetric-percentile-t"), rand_bootstrap_pval_types = c("percentile", "studentized", 
        "symmetric-percentile-t"), rand_ci_types = "standard", rand_pval_has_alternative = TRUE, rand_pval_has_type = FALSE, 
        rand_pval_types = "standard", response_types = "ordinal", subsampling_ci_types = "basic", subsampling_pval_types = "centered", 
        testing_types = c("wald", "score", "gradient", "lik_ratio", "lik_ratio_bartlett_approx"), wald_df_types = "class_default", 
        wald_se_types = c("class_default", "jackknife"), wald_unavailable = FALSE), InferenceOrdinalCauchitRegr = list(
        asymp_native = FALSE, bayesian_bootstrap_ci_types = c("percentile", "basic", "wald", "studentized", 
        "bootstrap-t", "bca"), bayesian_bootstrap_pval_types = c("percentile", "symmetric", "wald", "studentized", 
        "bootstrap-t", "bca"), bootstrap_ci_type_methods = character(0), bootstrap_ci_types = c("percentile", 
        "basic", "studentized", "bootstrap-t", "symmetric-percentile-t", "bca", "prepivoted", "double-bootstrap", 
        "calibrated", "smoothed"), bootstrap_pval_types = c("percentile", "symmetric", "studentized", 
        "bootstrap-t", "bca"), capabilities = c("bartlett_approximation", "bayesian_bootstrap", "jackknife", 
        "likelihood_tests", "nonparametric_bootstrap", "parametric_likelihood_bootstrap", "randomization_bootstrap", 
        "randomization_test", "standard_model_cache", "wald"), default_procedure = "wald", default_se_procedure = "wald", 
        delta_shift_by_estimand = list(conditional = TRUE), estimands = "conditional", estimate_types = c("raw", 
        "param_bootstrap", "jackknife_bc"), has_log_rank_test = FALSE, information = c("auto", "fisher", 
        "observed"), jackknife_units = c("observation", "block", "cluster", "pair", "matched_set", "permuted_block", 
        "observation_within_block"), likelihood_test_variance_default = "model", likelihood_test_variances = "model", 
        m_out_of_n_ci_types = "basic", m_out_of_n_pval_types = "centered", method_defaults = list(compute_wald_confidence_interval = list(
            alpha = 0.05), compute_wald_two_sided_pval = list(delta = 0), compute_asymp_confidence_interval = list(
            alpha = 0.05), compute_asymp_two_sided_pval = list(delta = 0), compute_bootstrap_confidence_interval = list(
            alpha = 0.05, B = 501, type = NULL, na.rm = TRUE, show_progress = TRUE, min_number_usable_samples = 5L, 
            reimpute_missing_vals_each_resample = FALSE, bootstrap_type = NULL), compute_bootstrap_two_sided_pval = list(
            delta = 0, B = 501, type = NULL, na.rm = FALSE, show_progress = TRUE, min_number_usable_samples = 5L, 
            min_fraction_usable_samples = 0.95, reimpute_missing_vals_each_resample = FALSE, alternative = "two.sided", 
            bootstrap_type = NULL), compute_bayesian_bootstrap_confidence_interval = list(alpha = 0.05, 
            B = 501, type = NULL, na.rm = TRUE, show_progress = TRUE, min_number_usable_samples = 5L, 
            weighting_unit_type = NULL), compute_bayesian_bootstrap_two_sided_pval = list(delta = 0, 
            B = 501, type = NULL, na.rm = FALSE, show_progress = TRUE, min_number_usable_samples = 5L, 
            weighting_unit_type = NULL, min_fraction_usable_samples = 0.95, alternative = "two.sided"), 
            compute_m_out_of_n_bootstrap_confidence_interval = list(alpha = 0.05, B = 501, m = NULL, 
                type = "basic", show_progress = TRUE, min_number_usable_samples = 5L, bootstrap_type = NULL, 
                scaling = "sqrt_n", min_fraction_usable_samples = 0.8, reimpute_missing_vals_each_resample = FALSE), 
            compute_m_out_of_n_bootstrap_two_sided_pval = list(delta = 0, B = 501, m = NULL, type = "centered", 
                show_progress = TRUE, min_number_usable_samples = 5L, bootstrap_type = NULL, scaling = "sqrt_n", 
                min_fraction_usable_samples = 0.8, reimpute_missing_vals_each_resample = FALSE, alternative = "two.sided"), 
            compute_subsampling_confidence_interval = list(alpha = 0.05, B = 501, b = NULL, type = "basic", 
                show_progress = TRUE, min_number_usable_samples = 5L, subsampling_type = NULL, scaling = "sqrt_n", 
                min_fraction_usable_samples = 0.8, reimpute_missing_vals_each_resample = FALSE), compute_subsampling_two_sided_pval = list(
                delta = 0, B = 501, b = NULL, type = "centered", show_progress = TRUE, min_number_usable_samples = 5L, 
                subsampling_type = NULL, scaling = "sqrt_n", min_fraction_usable_samples = 0.8, reimpute_missing_vals_each_resample = FALSE, 
                alternative = "two.sided"), compute_subsampling_sensitivity = list(B = 251, alpha = 0.05, 
                subsampling_type = NULL, scaling = "sqrt_n", show_progress = TRUE, reimpute_missing_vals_each_resample = FALSE), 
            compute_rand_confidence_interval = list(alpha = 0.05, r = 501, pval_epsilon = 0.005, show_progress = TRUE, 
                type = NULL, ci_search_control = NULL), compute_rand_two_sided_pval = list(r = 501, delta = 0, 
                na.rm = TRUE, show_progress = TRUE, permutations = NULL, alternative = "two.sided"), 
            compute_rand_bootstrap_confidence_interval = list(alpha = 0.05, B = 501, pval_epsilon = 0.005, 
                show_progress = TRUE, bootstrap_type = NULL, type = "percentile", reimpute_missing_vals_each_resample = FALSE), 
            compute_rand_bootstrap_two_sided_pval = list(B = 501, delta = 0, na.rm = TRUE, show_progress = TRUE, 
                bootstrap_type = NULL, type = "percentile", min_fraction_usable_samples = 0.95, reimpute_missing_vals_each_resample = FALSE, 
                alternative = "two.sided"), compute_exact_confidence_interval = list(), compute_exact_two_sided_pval_for_treatment_effect = list(), 
            compute_lik_ratio_bootstrap_confidence_interval = list(alpha = 0.05, B = 199, show_progress = FALSE, 
                min_number_usable_samples = 5L, max_attempts_per_replicate = 2L), compute_lik_ratio_bootstrap_two_sided_pval = list(
                delta = 0, B = 199, show_progress = FALSE, min_number_usable_samples = 5L, max_attempts_per_replicate = 2L), 
            compute_param_bootstrap_confidence_interval = list(alpha = 0.05, B = 199, show_progress = FALSE, 
                min_number_usable_samples = 5L, max_attempts_per_replicate = 2L), compute_param_bootstrap_pval = list(
                delta = "<required>", B = 199, show_progress = FALSE, min_number_usable_samples = 5L, 
                max_attempts_per_replicate = 2L), compute_param_bootstrap_estimate = list(B = 199, show_progress = FALSE, 
                min_number_usable_samples = 5L, max_attempts_per_replicate = 2L), compute_lik_ratio_bartlett_confidence_interval = list(
                alpha = 0.05, B = 99), compute_lik_ratio_bartlett_two_sided_pval = list(delta = 0, B = 99), 
            compute_lik_ratio_bartlett_approx_confidence_interval = list(alpha = 0.05, B = 99), compute_lik_ratio_bartlett_approx_two_sided_pval = list(
                delta = 0, B = 99), compute_jackknife_std_error = list(unit = "auto"), compute_jackknife_estimate = list(
                unit = "auto"), compute_jackknife_bias_estimate = list(unit = "auto"), compute_jackknife_wald_confidence_interval = list(
                alpha = 0.05, unit = "auto"), compute_jackknife_wald_two_sided_pval = list(delta = 0, 
                unit = "auto"), approximate_bootstrap_distribution_beta_hat_T = list(B = 501, show_progress = TRUE, 
                bootstrap_type = NULL, reimpute_missing_vals_each_resample = FALSE), approximate_bayesian_bootstrap_distribution_beta_hat_T = list(
                B = 501, show_progress = TRUE, weighting_unit_type = NULL), approximate_m_out_of_n_bootstrap_distribution_beta_hat_T = list(
                B = 501, m = NULL, show_progress = TRUE, bootstrap_type = NULL, scaling = "sqrt_n", reimpute_missing_vals_each_resample = FALSE), 
            approximate_subsampling_distribution_beta_hat_T = list(B = 501, b = NULL, show_progress = TRUE, 
                subsampling_type = NULL, scaling = "sqrt_n", reimpute_missing_vals_each_resample = FALSE), 
            approximate_rand_bootstrap_distribution_beta_hat_T = list(B = 501, delta = 0, show_progress = TRUE, 
                bootstrap_type = NULL, reimpute_missing_vals_each_resample = FALSE), approximate_randomization_distribution_beta_hat_T = list(
                r = 501, delta = 0, show_progress = TRUE, permutations = NULL), approximate_jackknife_distribution_beta_hat_T = list(
                unit = "auto")), no_effect_by_estimand = list(conditional = 0), rand_bootstrap_ci_types = c("percentile", 
        "studentized", "symmetric-percentile-t"), rand_bootstrap_pval_types = c("percentile", "studentized", 
        "symmetric-percentile-t"), rand_ci_types = "standard", rand_pval_has_alternative = TRUE, rand_pval_has_type = FALSE, 
        rand_pval_types = "standard", response_types = "ordinal", subsampling_ci_types = "basic", subsampling_pval_types = "centered", 
        testing_types = c("wald", "score", "gradient", "lik_ratio", "lik_ratio_bartlett_approx"), wald_df_types = "class_default", 
        wald_se_types = c("class_default", "jackknife"), wald_unavailable = FALSE), InferenceOrdinalCloglogRegr = list(
        asymp_native = FALSE, bayesian_bootstrap_ci_types = c("percentile", "basic", "wald", "studentized", 
        "bootstrap-t", "bca"), bayesian_bootstrap_pval_types = c("percentile", "symmetric", "wald", "studentized", 
        "bootstrap-t", "bca"), bootstrap_ci_type_methods = character(0), bootstrap_ci_types = c("percentile", 
        "basic", "studentized", "bootstrap-t", "symmetric-percentile-t", "bca", "prepivoted", "double-bootstrap", 
        "calibrated", "smoothed"), bootstrap_pval_types = c("percentile", "symmetric", "studentized", 
        "bootstrap-t", "bca"), capabilities = c("bartlett_approximation", "bayesian_bootstrap", "jackknife", 
        "likelihood_tests", "nonparametric_bootstrap", "parametric_likelihood_bootstrap", "randomization_bootstrap", 
        "randomization_test", "standard_model_cache", "wald"), default_procedure = "wald", default_se_procedure = "wald", 
        delta_shift_by_estimand = list(conditional = TRUE), estimands = "conditional", estimate_types = c("raw", 
        "param_bootstrap", "jackknife_bc"), has_log_rank_test = FALSE, information = c("auto", "fisher", 
        "observed"), jackknife_units = c("observation", "block", "cluster", "pair", "matched_set", "permuted_block", 
        "observation_within_block"), likelihood_test_variance_default = "model", likelihood_test_variances = "model", 
        m_out_of_n_ci_types = "basic", m_out_of_n_pval_types = "centered", method_defaults = list(compute_wald_confidence_interval = list(
            alpha = 0.05), compute_wald_two_sided_pval = list(delta = 0), compute_asymp_confidence_interval = list(
            alpha = 0.05), compute_asymp_two_sided_pval = list(delta = 0), compute_bootstrap_confidence_interval = list(
            alpha = 0.05, B = 501, type = NULL, na.rm = TRUE, show_progress = TRUE, min_number_usable_samples = 5L, 
            reimpute_missing_vals_each_resample = FALSE, bootstrap_type = NULL), compute_bootstrap_two_sided_pval = list(
            delta = 0, B = 501, type = NULL, na.rm = FALSE, show_progress = TRUE, min_number_usable_samples = 5L, 
            min_fraction_usable_samples = 0.95, reimpute_missing_vals_each_resample = FALSE, alternative = "two.sided", 
            bootstrap_type = NULL), compute_bayesian_bootstrap_confidence_interval = list(alpha = 0.05, 
            B = 501, type = NULL, na.rm = TRUE, show_progress = TRUE, min_number_usable_samples = 5L, 
            weighting_unit_type = NULL), compute_bayesian_bootstrap_two_sided_pval = list(delta = 0, 
            B = 501, type = NULL, na.rm = FALSE, show_progress = TRUE, min_number_usable_samples = 5L, 
            weighting_unit_type = NULL, min_fraction_usable_samples = 0.95, alternative = "two.sided"), 
            compute_m_out_of_n_bootstrap_confidence_interval = list(alpha = 0.05, B = 501, m = NULL, 
                type = "basic", show_progress = TRUE, min_number_usable_samples = 5L, bootstrap_type = NULL, 
                scaling = "sqrt_n", min_fraction_usable_samples = 0.8, reimpute_missing_vals_each_resample = FALSE), 
            compute_m_out_of_n_bootstrap_two_sided_pval = list(delta = 0, B = 501, m = NULL, type = "centered", 
                show_progress = TRUE, min_number_usable_samples = 5L, bootstrap_type = NULL, scaling = "sqrt_n", 
                min_fraction_usable_samples = 0.8, reimpute_missing_vals_each_resample = FALSE, alternative = "two.sided"), 
            compute_subsampling_confidence_interval = list(alpha = 0.05, B = 501, b = NULL, type = "basic", 
                show_progress = TRUE, min_number_usable_samples = 5L, subsampling_type = NULL, scaling = "sqrt_n", 
                min_fraction_usable_samples = 0.8, reimpute_missing_vals_each_resample = FALSE), compute_subsampling_two_sided_pval = list(
                delta = 0, B = 501, b = NULL, type = "centered", show_progress = TRUE, min_number_usable_samples = 5L, 
                subsampling_type = NULL, scaling = "sqrt_n", min_fraction_usable_samples = 0.8, reimpute_missing_vals_each_resample = FALSE, 
                alternative = "two.sided"), compute_subsampling_sensitivity = list(B = 251, alpha = 0.05, 
                subsampling_type = NULL, scaling = "sqrt_n", show_progress = TRUE, reimpute_missing_vals_each_resample = FALSE), 
            compute_rand_confidence_interval = list(alpha = 0.05, r = 501, pval_epsilon = 0.005, show_progress = TRUE, 
                type = NULL, ci_search_control = NULL), compute_rand_two_sided_pval = list(r = 501, delta = 0, 
                na.rm = TRUE, show_progress = TRUE, permutations = NULL, alternative = "two.sided"), 
            compute_rand_bootstrap_confidence_interval = list(alpha = 0.05, B = 501, pval_epsilon = 0.005, 
                show_progress = TRUE, bootstrap_type = NULL, type = "percentile", reimpute_missing_vals_each_resample = FALSE), 
            compute_rand_bootstrap_two_sided_pval = list(B = 501, delta = 0, na.rm = TRUE, show_progress = TRUE, 
                bootstrap_type = NULL, type = "percentile", min_fraction_usable_samples = 0.95, reimpute_missing_vals_each_resample = FALSE, 
                alternative = "two.sided"), compute_exact_confidence_interval = list(), compute_exact_two_sided_pval_for_treatment_effect = list(), 
            compute_lik_ratio_bootstrap_confidence_interval = list(alpha = 0.05, B = 199, show_progress = FALSE, 
                min_number_usable_samples = 5L, max_attempts_per_replicate = 2L), compute_lik_ratio_bootstrap_two_sided_pval = list(
                delta = 0, B = 199, show_progress = FALSE, min_number_usable_samples = 5L, max_attempts_per_replicate = 2L), 
            compute_param_bootstrap_confidence_interval = list(alpha = 0.05, B = 199, show_progress = FALSE, 
                min_number_usable_samples = 5L, max_attempts_per_replicate = 2L), compute_param_bootstrap_pval = list(
                delta = "<required>", B = 199, show_progress = FALSE, min_number_usable_samples = 5L, 
                max_attempts_per_replicate = 2L), compute_param_bootstrap_estimate = list(B = 199, show_progress = FALSE, 
                min_number_usable_samples = 5L, max_attempts_per_replicate = 2L), compute_lik_ratio_bartlett_confidence_interval = list(
                alpha = 0.05, B = 99), compute_lik_ratio_bartlett_two_sided_pval = list(delta = 0, B = 99), 
            compute_lik_ratio_bartlett_approx_confidence_interval = list(alpha = 0.05, B = 99), compute_lik_ratio_bartlett_approx_two_sided_pval = list(
                delta = 0, B = 99), compute_jackknife_std_error = list(unit = "auto"), compute_jackknife_estimate = list(
                unit = "auto"), compute_jackknife_bias_estimate = list(unit = "auto"), compute_jackknife_wald_confidence_interval = list(
                alpha = 0.05, unit = "auto"), compute_jackknife_wald_two_sided_pval = list(delta = 0, 
                unit = "auto"), approximate_bootstrap_distribution_beta_hat_T = list(B = 501, show_progress = TRUE, 
                bootstrap_type = NULL, reimpute_missing_vals_each_resample = FALSE), approximate_bayesian_bootstrap_distribution_beta_hat_T = list(
                B = 501, show_progress = TRUE, weighting_unit_type = NULL), approximate_m_out_of_n_bootstrap_distribution_beta_hat_T = list(
                B = 501, m = NULL, show_progress = TRUE, bootstrap_type = NULL, scaling = "sqrt_n", reimpute_missing_vals_each_resample = FALSE), 
            approximate_subsampling_distribution_beta_hat_T = list(B = 501, b = NULL, show_progress = TRUE, 
                subsampling_type = NULL, scaling = "sqrt_n", reimpute_missing_vals_each_resample = FALSE), 
            approximate_rand_bootstrap_distribution_beta_hat_T = list(B = 501, delta = 0, show_progress = TRUE, 
                bootstrap_type = NULL, reimpute_missing_vals_each_resample = FALSE), approximate_randomization_distribution_beta_hat_T = list(
                r = 501, delta = 0, show_progress = TRUE, permutations = NULL), approximate_jackknife_distribution_beta_hat_T = list(
                unit = "auto")), no_effect_by_estimand = list(conditional = 0), rand_bootstrap_ci_types = c("percentile", 
        "studentized", "symmetric-percentile-t"), rand_bootstrap_pval_types = c("percentile", "studentized", 
        "symmetric-percentile-t"), rand_ci_types = "standard", rand_pval_has_alternative = TRUE, rand_pval_has_type = FALSE, 
        rand_pval_types = "standard", response_types = "ordinal", subsampling_ci_types = "basic", subsampling_pval_types = "centered", 
        testing_types = c("wald", "score", "gradient", "lik_ratio", "lik_ratio_bartlett_approx"), wald_df_types = "class_default", 
        wald_se_types = c("class_default", "jackknife"), wald_unavailable = FALSE), InferenceOrdinalContRatioRegr = list(
        asymp_native = FALSE, bayesian_bootstrap_ci_types = c("percentile", "basic", "wald", "studentized", 
        "bootstrap-t", "bca"), bayesian_bootstrap_pval_types = c("percentile", "symmetric", "wald", "studentized", 
        "bootstrap-t", "bca"), bootstrap_ci_type_methods = character(0), bootstrap_ci_types = c("percentile", 
        "basic", "studentized", "bootstrap-t", "symmetric-percentile-t", "bca", "prepivoted", "double-bootstrap", 
        "calibrated", "smoothed"), bootstrap_pval_types = c("percentile", "symmetric", "studentized", 
        "bootstrap-t", "bca"), capabilities = c("bartlett_approximation", "bayesian_bootstrap", "jackknife", 
        "likelihood_tests", "nonparametric_bootstrap", "parametric_likelihood_bootstrap", "randomization_bootstrap", 
        "randomization_test", "standard_model_cache", "wald"), default_procedure = "wald", default_se_procedure = "wald", 
        delta_shift_by_estimand = list(conditional = TRUE), estimands = "conditional", estimate_types = c("raw", 
        "param_bootstrap", "jackknife_bc"), has_log_rank_test = FALSE, information = c("auto", "observed"
        ), jackknife_units = c("observation", "block", "cluster", "pair", "matched_set", "permuted_block", 
        "observation_within_block"), likelihood_test_variance_default = "model", likelihood_test_variances = "model", 
        m_out_of_n_ci_types = "basic", m_out_of_n_pval_types = "centered", method_defaults = list(compute_wald_confidence_interval = list(
            alpha = 0.05), compute_wald_two_sided_pval = list(delta = 0), compute_asymp_confidence_interval = list(
            alpha = 0.05), compute_asymp_two_sided_pval = list(delta = 0), compute_bootstrap_confidence_interval = list(
            alpha = 0.05, B = 501, type = NULL, na.rm = TRUE, show_progress = TRUE, min_number_usable_samples = 5L, 
            reimpute_missing_vals_each_resample = FALSE, bootstrap_type = NULL), compute_bootstrap_two_sided_pval = list(
            delta = 0, B = 501, type = NULL, na.rm = FALSE, show_progress = TRUE, min_number_usable_samples = 5L, 
            min_fraction_usable_samples = 0.95, reimpute_missing_vals_each_resample = FALSE, alternative = "two.sided", 
            bootstrap_type = NULL), compute_bayesian_bootstrap_confidence_interval = list(alpha = 0.05, 
            B = 501, type = NULL, na.rm = TRUE, show_progress = TRUE, min_number_usable_samples = 5L, 
            weighting_unit_type = NULL), compute_bayesian_bootstrap_two_sided_pval = list(delta = 0, 
            B = 501, type = NULL, na.rm = FALSE, show_progress = TRUE, min_number_usable_samples = 5L, 
            weighting_unit_type = NULL, min_fraction_usable_samples = 0.95, alternative = "two.sided"), 
            compute_m_out_of_n_bootstrap_confidence_interval = list(alpha = 0.05, B = 501, m = NULL, 
                type = "basic", show_progress = TRUE, min_number_usable_samples = 5L, bootstrap_type = NULL, 
                scaling = "sqrt_n", min_fraction_usable_samples = 0.8, reimpute_missing_vals_each_resample = FALSE), 
            compute_m_out_of_n_bootstrap_two_sided_pval = list(delta = 0, B = 501, m = NULL, type = "centered", 
                show_progress = TRUE, min_number_usable_samples = 5L, bootstrap_type = NULL, scaling = "sqrt_n", 
                min_fraction_usable_samples = 0.8, reimpute_missing_vals_each_resample = FALSE, alternative = "two.sided"), 
            compute_subsampling_confidence_interval = list(alpha = 0.05, B = 501, b = NULL, type = "basic", 
                show_progress = TRUE, min_number_usable_samples = 5L, subsampling_type = NULL, scaling = "sqrt_n", 
                min_fraction_usable_samples = 0.8, reimpute_missing_vals_each_resample = FALSE), compute_subsampling_two_sided_pval = list(
                delta = 0, B = 501, b = NULL, type = "centered", show_progress = TRUE, min_number_usable_samples = 5L, 
                subsampling_type = NULL, scaling = "sqrt_n", min_fraction_usable_samples = 0.8, reimpute_missing_vals_each_resample = FALSE, 
                alternative = "two.sided"), compute_subsampling_sensitivity = list(B = 251, alpha = 0.05, 
                subsampling_type = NULL, scaling = "sqrt_n", show_progress = TRUE, reimpute_missing_vals_each_resample = FALSE), 
            compute_rand_confidence_interval = list(alpha = 0.05, r = 501, pval_epsilon = 0.005, show_progress = TRUE, 
                type = NULL, ci_search_control = NULL), compute_rand_two_sided_pval = list(r = 501, delta = 0, 
                na.rm = TRUE, show_progress = TRUE, permutations = NULL, alternative = "two.sided"), 
            compute_rand_bootstrap_confidence_interval = list(alpha = 0.05, B = 501, pval_epsilon = 0.005, 
                show_progress = TRUE, bootstrap_type = NULL, type = "percentile", reimpute_missing_vals_each_resample = FALSE), 
            compute_rand_bootstrap_two_sided_pval = list(B = 501, delta = 0, na.rm = TRUE, show_progress = TRUE, 
                bootstrap_type = NULL, type = "percentile", min_fraction_usable_samples = 0.95, reimpute_missing_vals_each_resample = FALSE, 
                alternative = "two.sided"), compute_exact_confidence_interval = list(), compute_exact_two_sided_pval_for_treatment_effect = list(), 
            compute_lik_ratio_bootstrap_confidence_interval = list(alpha = 0.05, B = 199, show_progress = FALSE, 
                min_number_usable_samples = 5L, max_attempts_per_replicate = 2L), compute_lik_ratio_bootstrap_two_sided_pval = list(
                delta = 0, B = 199, show_progress = FALSE, min_number_usable_samples = 5L, max_attempts_per_replicate = 2L), 
            compute_param_bootstrap_confidence_interval = list(alpha = 0.05, B = 199, show_progress = FALSE, 
                min_number_usable_samples = 5L, max_attempts_per_replicate = 2L), compute_param_bootstrap_pval = list(
                delta = "<required>", B = 199, show_progress = FALSE, min_number_usable_samples = 5L, 
                max_attempts_per_replicate = 2L), compute_param_bootstrap_estimate = list(B = 199, show_progress = FALSE, 
                min_number_usable_samples = 5L, max_attempts_per_replicate = 2L), compute_lik_ratio_bartlett_confidence_interval = list(
                alpha = 0.05, B = 99), compute_lik_ratio_bartlett_two_sided_pval = list(delta = 0, B = 99), 
            compute_lik_ratio_bartlett_approx_confidence_interval = list(alpha = 0.05, B = 99), compute_lik_ratio_bartlett_approx_two_sided_pval = list(
                delta = 0, B = 99), compute_jackknife_std_error = list(unit = "auto"), compute_jackknife_estimate = list(
                unit = "auto"), compute_jackknife_bias_estimate = list(unit = "auto"), compute_jackknife_wald_confidence_interval = list(
                alpha = 0.05, unit = "auto"), compute_jackknife_wald_two_sided_pval = list(delta = 0, 
                unit = "auto"), approximate_bootstrap_distribution_beta_hat_T = list(B = 501, show_progress = TRUE, 
                bootstrap_type = NULL, reimpute_missing_vals_each_resample = FALSE), approximate_bayesian_bootstrap_distribution_beta_hat_T = list(
                B = 501, show_progress = TRUE, weighting_unit_type = NULL), approximate_m_out_of_n_bootstrap_distribution_beta_hat_T = list(
                B = 501, m = NULL, show_progress = TRUE, bootstrap_type = NULL, scaling = "sqrt_n", reimpute_missing_vals_each_resample = FALSE), 
            approximate_subsampling_distribution_beta_hat_T = list(B = 501, b = NULL, show_progress = TRUE, 
                subsampling_type = NULL, scaling = "sqrt_n", reimpute_missing_vals_each_resample = FALSE), 
            approximate_rand_bootstrap_distribution_beta_hat_T = list(B = 501, delta = 0, show_progress = TRUE, 
                bootstrap_type = NULL, reimpute_missing_vals_each_resample = FALSE), approximate_randomization_distribution_beta_hat_T = list(
                r = 501, delta = 0, show_progress = TRUE, permutations = NULL), approximate_jackknife_distribution_beta_hat_T = list(
                unit = "auto")), no_effect_by_estimand = list(conditional = 0), rand_bootstrap_ci_types = c("percentile", 
        "studentized", "symmetric-percentile-t"), rand_bootstrap_pval_types = c("percentile", "studentized", 
        "symmetric-percentile-t"), rand_ci_types = "standard", rand_pval_has_alternative = TRUE, rand_pval_has_type = FALSE, 
        rand_pval_types = "standard", response_types = "ordinal", subsampling_ci_types = "basic", subsampling_pval_types = "centered", 
        testing_types = c("wald", "score", "gradient", "lik_ratio", "lik_ratio_bartlett_approx"), wald_df_types = "class_default", 
        wald_se_types = c("class_default", "jackknife"), wald_unavailable = FALSE), InferenceOrdinalGCompMeanDiff = list(
        asymp_native = FALSE, bayesian_bootstrap_ci_types = c("percentile", "basic", "wald", "studentized", 
        "bootstrap-t", "bca"), bayesian_bootstrap_pval_types = c("percentile", "symmetric", "wald", "studentized", 
        "bootstrap-t", "bca"), bootstrap_ci_type_methods = character(0), bootstrap_ci_types = c("percentile", 
        "basic", "studentized", "bootstrap-t", "symmetric-percentile-t", "bca", "prepivoted", "double-bootstrap", 
        "calibrated", "smoothed"), bootstrap_pval_types = c("percentile", "symmetric", "studentized", 
        "bootstrap-t", "bca"), capabilities = c("bayesian_bootstrap", "jackknife", "nonparametric_bootstrap", 
        "randomization_bootstrap", "randomization_bootstrap_ci", "randomization_test", "wald"), default_procedure = "wald", 
        default_se_procedure = "wald", delta_shift_by_estimand = list(conditional = TRUE), estimands = "conditional", 
        estimate_types = c("raw", "jackknife_bc"), has_log_rank_test = FALSE, jackknife_units = c("observation", 
        "block", "cluster", "pair", "matched_set", "permuted_block", "observation_within_block"), m_out_of_n_ci_types = "basic", 
        m_out_of_n_pval_types = "centered", method_defaults = list(compute_wald_confidence_interval = list(
            alpha = 0.05), compute_wald_two_sided_pval = list(delta = 0), compute_asymp_confidence_interval = list(
            alpha = 0.05), compute_asymp_two_sided_pval = list(delta = 0), compute_bootstrap_confidence_interval = list(
            alpha = 0.05, B = 501, type = NULL, na.rm = TRUE, show_progress = TRUE, min_number_usable_samples = 5L, 
            reimpute_missing_vals_each_resample = FALSE, bootstrap_type = NULL), compute_bootstrap_two_sided_pval = list(
            delta = 0, B = 501, type = NULL, na.rm = FALSE, show_progress = TRUE, min_number_usable_samples = 5L, 
            min_fraction_usable_samples = 0.95, reimpute_missing_vals_each_resample = FALSE, alternative = "two.sided", 
            bootstrap_type = NULL), compute_bayesian_bootstrap_confidence_interval = list(alpha = 0.05, 
            B = 501, type = NULL, na.rm = TRUE, show_progress = TRUE, min_number_usable_samples = 5L, 
            weighting_unit_type = NULL), compute_bayesian_bootstrap_two_sided_pval = list(delta = 0, 
            B = 501, type = NULL, na.rm = FALSE, show_progress = TRUE, min_number_usable_samples = 5L, 
            weighting_unit_type = NULL, min_fraction_usable_samples = 0.95, alternative = "two.sided"), 
            compute_m_out_of_n_bootstrap_confidence_interval = list(alpha = 0.05, B = 501, m = NULL, 
                type = "basic", show_progress = TRUE, min_number_usable_samples = 5L, bootstrap_type = NULL, 
                scaling = "sqrt_n", min_fraction_usable_samples = 0.8, reimpute_missing_vals_each_resample = FALSE), 
            compute_m_out_of_n_bootstrap_two_sided_pval = list(delta = 0, B = 501, m = NULL, type = "centered", 
                show_progress = TRUE, min_number_usable_samples = 5L, bootstrap_type = NULL, scaling = "sqrt_n", 
                min_fraction_usable_samples = 0.8, reimpute_missing_vals_each_resample = FALSE, alternative = "two.sided"), 
            compute_subsampling_confidence_interval = list(alpha = 0.05, B = 501, b = NULL, type = "basic", 
                show_progress = TRUE, min_number_usable_samples = 5L, subsampling_type = NULL, scaling = "sqrt_n", 
                min_fraction_usable_samples = 0.8, reimpute_missing_vals_each_resample = FALSE), compute_subsampling_two_sided_pval = list(
                delta = 0, B = 501, b = NULL, type = "centered", show_progress = TRUE, min_number_usable_samples = 5L, 
                subsampling_type = NULL, scaling = "sqrt_n", min_fraction_usable_samples = 0.8, reimpute_missing_vals_each_resample = FALSE, 
                alternative = "two.sided"), compute_subsampling_sensitivity = list(B = 251, alpha = 0.05, 
                subsampling_type = NULL, scaling = "sqrt_n", show_progress = TRUE, reimpute_missing_vals_each_resample = FALSE), 
            compute_rand_confidence_interval = list(alpha = 0.05, r = 501, pval_epsilon = 0.005, show_progress = TRUE, 
                type = NULL, ci_search_control = NULL), compute_rand_two_sided_pval = list(r = 501, delta = 0, 
                na.rm = TRUE, show_progress = TRUE, permutations = NULL, alternative = "two.sided"), 
            compute_rand_bootstrap_confidence_interval = list(alpha = 0.05, B = 501, pval_epsilon = 0.005, 
                show_progress = TRUE, bootstrap_type = NULL, type = "percentile", reimpute_missing_vals_each_resample = FALSE), 
            compute_rand_bootstrap_two_sided_pval = list(B = 501, delta = 0, na.rm = TRUE, show_progress = TRUE, 
                bootstrap_type = NULL, type = "percentile", min_fraction_usable_samples = 0.95, reimpute_missing_vals_each_resample = FALSE, 
                alternative = "two.sided"), compute_exact_confidence_interval = list(), compute_exact_two_sided_pval_for_treatment_effect = list(), 
            compute_jackknife_std_error = list(unit = "auto"), compute_jackknife_estimate = list(unit = "auto"), 
            compute_jackknife_bias_estimate = list(unit = "auto"), compute_jackknife_wald_confidence_interval = list(
                alpha = 0.05, unit = "auto"), compute_jackknife_wald_two_sided_pval = list(delta = 0, 
                unit = "auto"), approximate_bootstrap_distribution_beta_hat_T = list(B = 501, show_progress = TRUE, 
                bootstrap_type = NULL, reimpute_missing_vals_each_resample = FALSE), approximate_bayesian_bootstrap_distribution_beta_hat_T = list(
                B = 501, show_progress = TRUE, weighting_unit_type = NULL), approximate_m_out_of_n_bootstrap_distribution_beta_hat_T = list(
                B = 501, m = NULL, show_progress = TRUE, bootstrap_type = NULL, scaling = "sqrt_n", reimpute_missing_vals_each_resample = FALSE), 
            approximate_subsampling_distribution_beta_hat_T = list(B = 501, b = NULL, show_progress = TRUE, 
                subsampling_type = NULL, scaling = "sqrt_n", reimpute_missing_vals_each_resample = FALSE), 
            approximate_rand_bootstrap_distribution_beta_hat_T = list(B = 501, delta = 0, show_progress = TRUE, 
                bootstrap_type = NULL, reimpute_missing_vals_each_resample = FALSE), approximate_randomization_distribution_beta_hat_T = list(
                r = 501, delta = 0, show_progress = TRUE, permutations = NULL), approximate_jackknife_distribution_beta_hat_T = list(
                unit = "auto")), no_effect_by_estimand = list(conditional = 0), rand_bootstrap_ci_types = c("percentile", 
        "studentized", "symmetric-percentile-t"), rand_bootstrap_pval_types = c("percentile", "studentized", 
        "symmetric-percentile-t"), rand_ci_types = "standard", rand_pval_has_alternative = TRUE, rand_pval_has_type = FALSE, 
        rand_pval_types = "standard", response_types = "ordinal", subsampling_ci_types = "basic", subsampling_pval_types = "centered", 
        testing_types = "wald", wald_df_types = "class_default", wald_se_types = c("class_default", "jackknife"
        ), wald_unavailable = FALSE), InferenceOrdinalJonckheereTerpstraTest = list(asymp_native = FALSE, 
        bayesian_bootstrap_ci_types = c("percentile", "basic", "wald", "studentized", "bootstrap-t", 
        "bca"), bayesian_bootstrap_pval_types = c("percentile", "symmetric", "wald", "studentized", "bootstrap-t", 
        "bca"), bootstrap_ci_type_methods = character(0), bootstrap_ci_types = c("percentile", "basic", 
        "studentized", "bootstrap-t", "symmetric-percentile-t", "bca", "prepivoted", "double-bootstrap", 
        "calibrated", "smoothed"), bootstrap_pval_types = c("percentile", "symmetric", "studentized", 
        "bootstrap-t", "bca"), capabilities = c("bayesian_bootstrap", "exact_test", "jackknife", "nonparametric_bootstrap", 
        "randomization_bootstrap", "randomization_bootstrap_ci", "randomization_test", "wald"), default_procedure = "wald", 
        default_se_procedure = "wald", delta_shift_by_estimand = list(conditional = TRUE), estimands = "conditional", 
        estimate_types = c("raw", "jackknife_bc"), exact_types = "Jonckheere_Terpstra", has_log_rank_test = FALSE, 
        jackknife_units = c("observation", "block", "cluster", "pair", "matched_set", "permuted_block", 
        "observation_within_block"), m_out_of_n_ci_types = "basic", m_out_of_n_pval_types = "centered", 
        method_defaults = list(compute_wald_confidence_interval = list(alpha = 0.05), compute_wald_two_sided_pval = list(
            delta = 0), compute_asymp_confidence_interval = list(alpha = 0.05), compute_asymp_two_sided_pval = list(
            delta = 0), compute_bootstrap_confidence_interval = list(alpha = 0.05, B = 501, type = NULL, 
            na.rm = TRUE, show_progress = TRUE, min_number_usable_samples = 5L, reimpute_missing_vals_each_resample = FALSE, 
            bootstrap_type = NULL), compute_bootstrap_two_sided_pval = list(delta = 0, B = 501, type = NULL, 
            na.rm = FALSE, show_progress = TRUE, min_number_usable_samples = 5L, min_fraction_usable_samples = 0.95, 
            reimpute_missing_vals_each_resample = FALSE, alternative = "two.sided", bootstrap_type = NULL), 
            compute_bayesian_bootstrap_confidence_interval = list(alpha = 0.05, B = 501, type = NULL, 
                na.rm = TRUE, show_progress = TRUE, min_number_usable_samples = 5L, weighting_unit_type = NULL), 
            compute_bayesian_bootstrap_two_sided_pval = list(delta = 0, B = 501, type = NULL, na.rm = FALSE, 
                show_progress = TRUE, min_number_usable_samples = 5L, weighting_unit_type = NULL, min_fraction_usable_samples = 0.95, 
                alternative = "two.sided"), compute_m_out_of_n_bootstrap_confidence_interval = list(alpha = 0.05, 
                B = 501, m = NULL, type = "basic", show_progress = TRUE, min_number_usable_samples = 5L, 
                bootstrap_type = NULL, scaling = "sqrt_n", min_fraction_usable_samples = 0.8, reimpute_missing_vals_each_resample = FALSE), 
            compute_m_out_of_n_bootstrap_two_sided_pval = list(delta = 0, B = 501, m = NULL, type = "centered", 
                show_progress = TRUE, min_number_usable_samples = 5L, bootstrap_type = NULL, scaling = "sqrt_n", 
                min_fraction_usable_samples = 0.8, reimpute_missing_vals_each_resample = FALSE, alternative = "two.sided"), 
            compute_subsampling_confidence_interval = list(alpha = 0.05, B = 501, b = NULL, type = "basic", 
                show_progress = TRUE, min_number_usable_samples = 5L, subsampling_type = NULL, scaling = "sqrt_n", 
                min_fraction_usable_samples = 0.8, reimpute_missing_vals_each_resample = FALSE), compute_subsampling_two_sided_pval = list(
                delta = 0, B = 501, b = NULL, type = "centered", show_progress = TRUE, min_number_usable_samples = 5L, 
                subsampling_type = NULL, scaling = "sqrt_n", min_fraction_usable_samples = 0.8, reimpute_missing_vals_each_resample = FALSE, 
                alternative = "two.sided"), compute_subsampling_sensitivity = list(B = 251, alpha = 0.05, 
                subsampling_type = NULL, scaling = "sqrt_n", show_progress = TRUE, reimpute_missing_vals_each_resample = FALSE), 
            compute_rand_confidence_interval = list(alpha = 0.05, r = 501, pval_epsilon = 0.005, show_progress = TRUE, 
                type = NULL, ci_search_control = NULL), compute_rand_two_sided_pval = list(r = 501, delta = 0, 
                na.rm = TRUE, show_progress = TRUE, permutations = NULL, alternative = "two.sided"), 
            compute_rand_bootstrap_confidence_interval = list(alpha = 0.05, B = 501, pval_epsilon = 0.005, 
                show_progress = TRUE, bootstrap_type = NULL, type = "percentile", reimpute_missing_vals_each_resample = FALSE), 
            compute_rand_bootstrap_two_sided_pval = list(B = 501, delta = 0, na.rm = TRUE, show_progress = TRUE, 
                bootstrap_type = NULL, type = "percentile", min_fraction_usable_samples = 0.95, reimpute_missing_vals_each_resample = FALSE, 
                alternative = "two.sided"), compute_exact_confidence_interval = list(), compute_exact_two_sided_pval_for_treatment_effect = list(), 
            compute_jackknife_std_error = list(unit = "auto"), compute_jackknife_estimate = list(unit = "auto"), 
            compute_jackknife_bias_estimate = list(unit = "auto"), compute_jackknife_wald_confidence_interval = list(
                alpha = 0.05, unit = "auto"), compute_jackknife_wald_two_sided_pval = list(delta = 0, 
                unit = "auto"), approximate_bootstrap_distribution_beta_hat_T = list(B = 501, show_progress = TRUE, 
                bootstrap_type = NULL, reimpute_missing_vals_each_resample = FALSE), approximate_bayesian_bootstrap_distribution_beta_hat_T = list(
                B = 501, show_progress = TRUE, weighting_unit_type = NULL), approximate_m_out_of_n_bootstrap_distribution_beta_hat_T = list(
                B = 501, m = NULL, show_progress = TRUE, bootstrap_type = NULL, scaling = "sqrt_n", reimpute_missing_vals_each_resample = FALSE), 
            approximate_subsampling_distribution_beta_hat_T = list(B = 501, b = NULL, show_progress = TRUE, 
                subsampling_type = NULL, scaling = "sqrt_n", reimpute_missing_vals_each_resample = FALSE), 
            approximate_rand_bootstrap_distribution_beta_hat_T = list(B = 501, delta = 0, show_progress = TRUE, 
                bootstrap_type = NULL, reimpute_missing_vals_each_resample = FALSE), approximate_randomization_distribution_beta_hat_T = list(
                r = 501, delta = 0, show_progress = TRUE, permutations = NULL), approximate_jackknife_distribution_beta_hat_T = list(
                unit = "auto")), no_effect_by_estimand = list(conditional = 0), rand_bootstrap_ci_types = c("percentile", 
        "studentized", "symmetric-percentile-t"), rand_bootstrap_pval_types = c("percentile", "studentized", 
        "symmetric-percentile-t"), rand_ci_types = "standard", rand_pval_has_alternative = TRUE, rand_pval_has_type = FALSE, 
        rand_pval_types = "standard", response_types = "ordinal", subsampling_ci_types = "basic", subsampling_pval_types = "centered", 
        testing_types = "wald", wald_df_types = "class_default", wald_se_types = c("class_default", "jackknife"
        ), wald_unavailable = FALSE), InferenceOrdinalKKCLMM = list(asymp_native = FALSE, bayesian_bootstrap_ci_types = c("percentile", 
    "basic", "wald", "studentized", "bootstrap-t", "bca"), bayesian_bootstrap_pval_types = c("percentile", 
    "symmetric", "wald", "studentized", "bootstrap-t", "bca"), bootstrap_ci_type_methods = character(0), 
        capabilities = c("bayesian_bootstrap", "jackknife", "kk_passthrough", "randomization_test", "wald"
        ), default_procedure = "wald", default_se_procedure = "wald", delta_shift_by_estimand = list(
            conditional = TRUE), estimands = "conditional", estimate_types = c("raw", "jackknife_bc"), 
        has_log_rank_test = FALSE, jackknife_units = c("observation", "block", "cluster", "pair", "matched_set", 
        "permuted_block", "observation_within_block"), method_defaults = list(compute_wald_confidence_interval = list(
            alpha = 0.05), compute_wald_two_sided_pval = list(delta = 0), compute_asymp_confidence_interval = list(
            alpha = 0.05), compute_asymp_two_sided_pval = list(delta = 0), compute_bootstrap_confidence_interval = list(), 
            compute_bootstrap_two_sided_pval = list(), compute_bayesian_bootstrap_confidence_interval = list(
                alpha = 0.05, B = 501, type = NULL, na.rm = TRUE, show_progress = TRUE, min_number_usable_samples = 5L, 
                weighting_unit_type = NULL), compute_bayesian_bootstrap_two_sided_pval = list(delta = 0, 
                B = 501, type = NULL, na.rm = FALSE, show_progress = TRUE, min_number_usable_samples = 5L, 
                weighting_unit_type = NULL, min_fraction_usable_samples = 0.95, alternative = "two.sided"), 
            compute_m_out_of_n_bootstrap_confidence_interval = list(), compute_m_out_of_n_bootstrap_two_sided_pval = list(), 
            compute_subsampling_confidence_interval = list(), compute_subsampling_two_sided_pval = list(), 
            compute_subsampling_sensitivity = list(), compute_rand_confidence_interval = list(alpha = 0.05, 
                r = 501, pval_epsilon = 0.005, show_progress = TRUE, type = NULL, ci_search_control = NULL), 
            compute_rand_two_sided_pval = list(r = 501, delta = 0, na.rm = TRUE, show_progress = TRUE, 
                permutations = NULL, type = NULL, alternative = "two.sided"), compute_rand_bootstrap_confidence_interval = list(), 
            compute_rand_bootstrap_two_sided_pval = list(), compute_exact_confidence_interval = list(), 
            compute_exact_two_sided_pval_for_treatment_effect = list(), compute_jackknife_std_error = list(
                unit = "auto"), compute_jackknife_estimate = list(unit = "auto"), compute_jackknife_bias_estimate = list(
                unit = "auto"), compute_jackknife_wald_confidence_interval = list(alpha = 0.05, unit = "auto"), 
            compute_jackknife_wald_two_sided_pval = list(delta = 0, unit = "auto"), approximate_bootstrap_distribution_beta_hat_T = list(
                B = 501, show_progress = TRUE, bootstrap_type = NULL, reimpute_missing_vals_each_resample = FALSE), 
            approximate_bayesian_bootstrap_distribution_beta_hat_T = list(B = 501, show_progress = TRUE, 
                weighting_unit_type = NULL), approximate_m_out_of_n_bootstrap_distribution_beta_hat_T = list(), 
            approximate_subsampling_distribution_beta_hat_T = list(), approximate_rand_bootstrap_distribution_beta_hat_T = list(), 
            approximate_randomization_distribution_beta_hat_T = list(r = 501, delta = 0, show_progress = TRUE, 
                permutations = NULL), approximate_jackknife_distribution_beta_hat_T = list(unit = "auto")), 
        no_effect_by_estimand = list(conditional = 0), rand_ci_types = "standard", rand_pval_has_alternative = TRUE, 
        rand_pval_has_type = TRUE, rand_pval_types = c("standard", "Zhang"), response_types = "ordinal", 
        testing_types = "wald", wald_df_types = "class_default", wald_se_types = c("class_default", "jackknife"
        ), wald_unavailable = FALSE), InferenceOrdinalKKCLMMCauchit = list(asymp_native = FALSE, bayesian_bootstrap_ci_types = c("percentile", 
    "basic", "wald", "studentized", "bootstrap-t", "bca"), bayesian_bootstrap_pval_types = c("percentile", 
    "symmetric", "wald", "studentized", "bootstrap-t", "bca"), bootstrap_ci_type_methods = character(0), 
        capabilities = c("bayesian_bootstrap", "jackknife", "kk_passthrough", "randomization_test", "wald"
        ), default_procedure = "wald", default_se_procedure = "wald", delta_shift_by_estimand = list(
            conditional = TRUE), estimands = "conditional", estimate_types = c("raw", "jackknife_bc"), 
        has_log_rank_test = FALSE, jackknife_units = c("observation", "block", "cluster", "pair", "matched_set", 
        "permuted_block", "observation_within_block"), method_defaults = list(compute_wald_confidence_interval = list(
            alpha = 0.05), compute_wald_two_sided_pval = list(delta = 0), compute_asymp_confidence_interval = list(
            alpha = 0.05), compute_asymp_two_sided_pval = list(delta = 0), compute_bootstrap_confidence_interval = list(), 
            compute_bootstrap_two_sided_pval = list(), compute_bayesian_bootstrap_confidence_interval = list(
                alpha = 0.05, B = 501, type = NULL, na.rm = TRUE, show_progress = TRUE, min_number_usable_samples = 5L, 
                weighting_unit_type = NULL), compute_bayesian_bootstrap_two_sided_pval = list(delta = 0, 
                B = 501, type = NULL, na.rm = FALSE, show_progress = TRUE, min_number_usable_samples = 5L, 
                weighting_unit_type = NULL, min_fraction_usable_samples = 0.95, alternative = "two.sided"), 
            compute_m_out_of_n_bootstrap_confidence_interval = list(), compute_m_out_of_n_bootstrap_two_sided_pval = list(), 
            compute_subsampling_confidence_interval = list(), compute_subsampling_two_sided_pval = list(), 
            compute_subsampling_sensitivity = list(), compute_rand_confidence_interval = list(alpha = 0.05, 
                r = 501, pval_epsilon = 0.005, show_progress = TRUE, type = NULL, ci_search_control = NULL), 
            compute_rand_two_sided_pval = list(r = 501, delta = 0, na.rm = TRUE, show_progress = TRUE, 
                permutations = NULL, type = NULL, alternative = "two.sided"), compute_rand_bootstrap_confidence_interval = list(), 
            compute_rand_bootstrap_two_sided_pval = list(), compute_exact_confidence_interval = list(), 
            compute_exact_two_sided_pval_for_treatment_effect = list(), compute_jackknife_std_error = list(
                unit = "auto"), compute_jackknife_estimate = list(unit = "auto"), compute_jackknife_bias_estimate = list(
                unit = "auto"), compute_jackknife_wald_confidence_interval = list(alpha = 0.05, unit = "auto"), 
            compute_jackknife_wald_two_sided_pval = list(delta = 0, unit = "auto"), approximate_bootstrap_distribution_beta_hat_T = list(
                B = 501, show_progress = TRUE, bootstrap_type = NULL, reimpute_missing_vals_each_resample = FALSE), 
            approximate_bayesian_bootstrap_distribution_beta_hat_T = list(B = 501, show_progress = TRUE, 
                weighting_unit_type = NULL), approximate_m_out_of_n_bootstrap_distribution_beta_hat_T = list(), 
            approximate_subsampling_distribution_beta_hat_T = list(), approximate_rand_bootstrap_distribution_beta_hat_T = list(), 
            approximate_randomization_distribution_beta_hat_T = list(r = 501, delta = 0, show_progress = TRUE, 
                permutations = NULL), approximate_jackknife_distribution_beta_hat_T = list(unit = "auto")), 
        no_effect_by_estimand = list(conditional = 0), rand_ci_types = "standard", rand_pval_has_alternative = TRUE, 
        rand_pval_has_type = TRUE, rand_pval_types = c("standard", "Zhang"), response_types = "ordinal", 
        testing_types = "wald", wald_df_types = "class_default", wald_se_types = c("class_default", "jackknife"
        ), wald_unavailable = FALSE), InferenceOrdinalKKCLMMCloglog = list(asymp_native = FALSE, bayesian_bootstrap_ci_types = c("percentile", 
    "basic", "wald", "studentized", "bootstrap-t", "bca"), bayesian_bootstrap_pval_types = c("percentile", 
    "symmetric", "wald", "studentized", "bootstrap-t", "bca"), bootstrap_ci_type_methods = character(0), 
        capabilities = c("bayesian_bootstrap", "jackknife", "kk_passthrough", "randomization_test", "wald"
        ), default_procedure = "wald", default_se_procedure = "wald", delta_shift_by_estimand = list(
            conditional = TRUE), estimands = "conditional", estimate_types = c("raw", "jackknife_bc"), 
        has_log_rank_test = FALSE, jackknife_units = c("observation", "block", "cluster", "pair", "matched_set", 
        "permuted_block", "observation_within_block"), method_defaults = list(compute_wald_confidence_interval = list(
            alpha = 0.05), compute_wald_two_sided_pval = list(delta = 0), compute_asymp_confidence_interval = list(
            alpha = 0.05), compute_asymp_two_sided_pval = list(delta = 0), compute_bootstrap_confidence_interval = list(), 
            compute_bootstrap_two_sided_pval = list(), compute_bayesian_bootstrap_confidence_interval = list(
                alpha = 0.05, B = 501, type = NULL, na.rm = TRUE, show_progress = TRUE, min_number_usable_samples = 5L, 
                weighting_unit_type = NULL), compute_bayesian_bootstrap_two_sided_pval = list(delta = 0, 
                B = 501, type = NULL, na.rm = FALSE, show_progress = TRUE, min_number_usable_samples = 5L, 
                weighting_unit_type = NULL, min_fraction_usable_samples = 0.95, alternative = "two.sided"), 
            compute_m_out_of_n_bootstrap_confidence_interval = list(), compute_m_out_of_n_bootstrap_two_sided_pval = list(), 
            compute_subsampling_confidence_interval = list(), compute_subsampling_two_sided_pval = list(), 
            compute_subsampling_sensitivity = list(), compute_rand_confidence_interval = list(alpha = 0.05, 
                r = 501, pval_epsilon = 0.005, show_progress = TRUE, type = NULL, ci_search_control = NULL), 
            compute_rand_two_sided_pval = list(r = 501, delta = 0, na.rm = TRUE, show_progress = TRUE, 
                permutations = NULL, type = NULL, alternative = "two.sided"), compute_rand_bootstrap_confidence_interval = list(), 
            compute_rand_bootstrap_two_sided_pval = list(), compute_exact_confidence_interval = list(), 
            compute_exact_two_sided_pval_for_treatment_effect = list(), compute_jackknife_std_error = list(
                unit = "auto"), compute_jackknife_estimate = list(unit = "auto"), compute_jackknife_bias_estimate = list(
                unit = "auto"), compute_jackknife_wald_confidence_interval = list(alpha = 0.05, unit = "auto"), 
            compute_jackknife_wald_two_sided_pval = list(delta = 0, unit = "auto"), approximate_bootstrap_distribution_beta_hat_T = list(
                B = 501, show_progress = TRUE, bootstrap_type = NULL, reimpute_missing_vals_each_resample = FALSE), 
            approximate_bayesian_bootstrap_distribution_beta_hat_T = list(B = 501, show_progress = TRUE, 
                weighting_unit_type = NULL), approximate_m_out_of_n_bootstrap_distribution_beta_hat_T = list(), 
            approximate_subsampling_distribution_beta_hat_T = list(), approximate_rand_bootstrap_distribution_beta_hat_T = list(), 
            approximate_randomization_distribution_beta_hat_T = list(r = 501, delta = 0, show_progress = TRUE, 
                permutations = NULL), approximate_jackknife_distribution_beta_hat_T = list(unit = "auto")), 
        no_effect_by_estimand = list(conditional = 0), rand_ci_types = "standard", rand_pval_has_alternative = TRUE, 
        rand_pval_has_type = TRUE, rand_pval_types = c("standard", "Zhang"), response_types = "ordinal", 
        testing_types = "wald", wald_df_types = "class_default", wald_se_types = c("class_default", "jackknife"
        ), wald_unavailable = FALSE), InferenceOrdinalKKCLMMProbit = list(asymp_native = FALSE, bayesian_bootstrap_ci_types = c("percentile", 
    "basic", "wald", "studentized", "bootstrap-t", "bca"), bayesian_bootstrap_pval_types = c("percentile", 
    "symmetric", "wald", "studentized", "bootstrap-t", "bca"), bootstrap_ci_type_methods = character(0), 
        capabilities = c("bayesian_bootstrap", "jackknife", "kk_passthrough", "randomization_test", "wald"
        ), default_procedure = "wald", default_se_procedure = "wald", delta_shift_by_estimand = list(
            conditional = TRUE), estimands = "conditional", estimate_types = c("raw", "jackknife_bc"), 
        has_log_rank_test = FALSE, jackknife_units = c("observation", "block", "cluster", "pair", "matched_set", 
        "permuted_block", "observation_within_block"), method_defaults = list(compute_wald_confidence_interval = list(
            alpha = 0.05), compute_wald_two_sided_pval = list(delta = 0), compute_asymp_confidence_interval = list(
            alpha = 0.05), compute_asymp_two_sided_pval = list(delta = 0), compute_bootstrap_confidence_interval = list(), 
            compute_bootstrap_two_sided_pval = list(), compute_bayesian_bootstrap_confidence_interval = list(
                alpha = 0.05, B = 501, type = NULL, na.rm = TRUE, show_progress = TRUE, min_number_usable_samples = 5L, 
                weighting_unit_type = NULL), compute_bayesian_bootstrap_two_sided_pval = list(delta = 0, 
                B = 501, type = NULL, na.rm = FALSE, show_progress = TRUE, min_number_usable_samples = 5L, 
                weighting_unit_type = NULL, min_fraction_usable_samples = 0.95, alternative = "two.sided"), 
            compute_m_out_of_n_bootstrap_confidence_interval = list(), compute_m_out_of_n_bootstrap_two_sided_pval = list(), 
            compute_subsampling_confidence_interval = list(), compute_subsampling_two_sided_pval = list(), 
            compute_subsampling_sensitivity = list(), compute_rand_confidence_interval = list(alpha = 0.05, 
                r = 501, pval_epsilon = 0.005, show_progress = TRUE, type = NULL, ci_search_control = NULL), 
            compute_rand_two_sided_pval = list(r = 501, delta = 0, na.rm = TRUE, show_progress = TRUE, 
                permutations = NULL, type = NULL, alternative = "two.sided"), compute_rand_bootstrap_confidence_interval = list(), 
            compute_rand_bootstrap_two_sided_pval = list(), compute_exact_confidence_interval = list(), 
            compute_exact_two_sided_pval_for_treatment_effect = list(), compute_jackknife_std_error = list(
                unit = "auto"), compute_jackknife_estimate = list(unit = "auto"), compute_jackknife_bias_estimate = list(
                unit = "auto"), compute_jackknife_wald_confidence_interval = list(alpha = 0.05, unit = "auto"), 
            compute_jackknife_wald_two_sided_pval = list(delta = 0, unit = "auto"), approximate_bootstrap_distribution_beta_hat_T = list(
                B = 501, show_progress = TRUE, bootstrap_type = NULL, reimpute_missing_vals_each_resample = FALSE), 
            approximate_bayesian_bootstrap_distribution_beta_hat_T = list(B = 501, show_progress = TRUE, 
                weighting_unit_type = NULL), approximate_m_out_of_n_bootstrap_distribution_beta_hat_T = list(), 
            approximate_subsampling_distribution_beta_hat_T = list(), approximate_rand_bootstrap_distribution_beta_hat_T = list(), 
            approximate_randomization_distribution_beta_hat_T = list(r = 501, delta = 0, show_progress = TRUE, 
                permutations = NULL), approximate_jackknife_distribution_beta_hat_T = list(unit = "auto")), 
        no_effect_by_estimand = list(conditional = 0), rand_ci_types = "standard", rand_pval_has_alternative = TRUE, 
        rand_pval_has_type = TRUE, rand_pval_types = c("standard", "Zhang"), response_types = "ordinal", 
        testing_types = "wald", wald_df_types = "class_default", wald_se_types = c("class_default", "jackknife"
        ), wald_unavailable = FALSE), InferenceOrdinalKKCondAdjCatLogitRegr = list(asymp_native = FALSE, 
        bayesian_bootstrap_ci_types = c("percentile", "basic", "wald", "studentized", "bootstrap-t", 
        "bca"), bayesian_bootstrap_pval_types = c("percentile", "symmetric", "wald", "studentized", "bootstrap-t", 
        "bca"), bootstrap_ci_type_methods = character(0), capabilities = c("jackknife", "kk_passthrough", 
        "randomization_test", "wald"), default_procedure = "wald", default_se_procedure = "wald", delta_shift_by_estimand = list(
            conditional = TRUE), estimands = "conditional", estimate_types = c("raw", "jackknife_bc"), 
        has_log_rank_test = FALSE, jackknife_units = c("observation", "block", "cluster", "pair", "matched_set", 
        "permuted_block", "observation_within_block"), method_defaults = list(compute_wald_confidence_interval = list(
            alpha = 0.05), compute_wald_two_sided_pval = list(delta = 0), compute_asymp_confidence_interval = list(
            alpha = 0.05), compute_asymp_two_sided_pval = list(delta = 0), compute_bootstrap_confidence_interval = list(), 
            compute_bootstrap_two_sided_pval = list(), compute_bayesian_bootstrap_confidence_interval = list(
                alpha = 0.05, B = 501, type = NULL, na.rm = TRUE, show_progress = TRUE, min_number_usable_samples = 5L, 
                weighting_unit_type = NULL), compute_bayesian_bootstrap_two_sided_pval = list(delta = 0, 
                B = 501, type = NULL, na.rm = FALSE, show_progress = TRUE, min_number_usable_samples = 5L, 
                weighting_unit_type = NULL, min_fraction_usable_samples = 0.95, alternative = "two.sided"), 
            compute_m_out_of_n_bootstrap_confidence_interval = list(), compute_m_out_of_n_bootstrap_two_sided_pval = list(), 
            compute_subsampling_confidence_interval = list(), compute_subsampling_two_sided_pval = list(), 
            compute_subsampling_sensitivity = list(), compute_rand_confidence_interval = list(alpha = 0.05, 
                r = 501, pval_epsilon = 0.005, show_progress = TRUE, type = NULL, ci_search_control = NULL), 
            compute_rand_two_sided_pval = list(r = 501, delta = 0, na.rm = TRUE, show_progress = TRUE, 
                permutations = NULL, type = NULL, alternative = "two.sided"), compute_rand_bootstrap_confidence_interval = list(), 
            compute_rand_bootstrap_two_sided_pval = list(), compute_exact_confidence_interval = list(), 
            compute_exact_two_sided_pval_for_treatment_effect = list(), compute_jackknife_std_error = list(
                unit = "auto"), compute_jackknife_estimate = list(unit = "auto"), compute_jackknife_bias_estimate = list(
                unit = "auto"), compute_jackknife_wald_confidence_interval = list(alpha = 0.05, unit = "auto"), 
            compute_jackknife_wald_two_sided_pval = list(delta = 0, unit = "auto"), approximate_bootstrap_distribution_beta_hat_T = list(
                B = 501, show_progress = TRUE, bootstrap_type = NULL, reimpute_missing_vals_each_resample = FALSE), 
            approximate_bayesian_bootstrap_distribution_beta_hat_T = list(B = 501, show_progress = TRUE, 
                weighting_unit_type = NULL), approximate_m_out_of_n_bootstrap_distribution_beta_hat_T = list(), 
            approximate_subsampling_distribution_beta_hat_T = list(), approximate_rand_bootstrap_distribution_beta_hat_T = list(), 
            approximate_randomization_distribution_beta_hat_T = list(r = 501, delta = 0, show_progress = TRUE, 
                permutations = NULL), approximate_jackknife_distribution_beta_hat_T = list(unit = "auto")), 
        no_effect_by_estimand = list(conditional = 0), rand_ci_types = "standard", rand_pval_has_alternative = TRUE, 
        rand_pval_has_type = TRUE, rand_pval_types = c("standard", "Zhang"), response_types = "ordinal", 
        testing_types = "wald", wald_df_types = "class_default", wald_se_types = c("class_default", "jackknife"
        ), wald_unavailable = FALSE), InferenceOrdinalKKGEE = list(asymp_native = FALSE, bayesian_bootstrap_ci_types = c("percentile", 
    "basic", "wald", "studentized", "bootstrap-t", "bca"), bayesian_bootstrap_pval_types = c("percentile", 
    "symmetric", "wald", "studentized", "bootstrap-t", "bca"), bootstrap_ci_type_methods = character(0), 
        capabilities = c("jackknife", "kk_gee", "randomization_test", "wald"), default_procedure = "wald", 
        default_se_procedure = "wald", delta_shift_by_estimand = list(conditional = TRUE), estimands = "conditional", 
        estimate_types = c("raw", "jackknife_bc"), has_log_rank_test = FALSE, jackknife_units = c("observation", 
        "block", "cluster", "pair", "matched_set", "permuted_block", "observation_within_block"), method_defaults = list(
            compute_wald_confidence_interval = list(alpha = 0.05), compute_wald_two_sided_pval = list(
                delta = 0), compute_asymp_confidence_interval = list(alpha = 0.05), compute_asymp_two_sided_pval = list(
                delta = 0), compute_bootstrap_confidence_interval = list(), compute_bootstrap_two_sided_pval = list(), 
            compute_bayesian_bootstrap_confidence_interval = list(alpha = 0.05, B = 501, type = NULL, 
                na.rm = TRUE, show_progress = TRUE, min_number_usable_samples = 5L, weighting_unit_type = NULL), 
            compute_bayesian_bootstrap_two_sided_pval = list(delta = 0, B = 501, type = NULL, na.rm = FALSE, 
                show_progress = TRUE, min_number_usable_samples = 5L, weighting_unit_type = NULL, min_fraction_usable_samples = 0.95, 
                alternative = "two.sided"), compute_m_out_of_n_bootstrap_confidence_interval = list(), 
            compute_m_out_of_n_bootstrap_two_sided_pval = list(), compute_subsampling_confidence_interval = list(), 
            compute_subsampling_two_sided_pval = list(), compute_subsampling_sensitivity = list(), compute_rand_confidence_interval = list(
                alpha = 0.05, r = 501, pval_epsilon = 0.005, show_progress = TRUE, type = NULL, ci_search_control = NULL), 
            compute_rand_two_sided_pval = list(r = 501, delta = 0, na.rm = TRUE, show_progress = TRUE, 
                permutations = NULL, type = NULL, alternative = "two.sided"), compute_rand_bootstrap_confidence_interval = list(), 
            compute_rand_bootstrap_two_sided_pval = list(), compute_exact_confidence_interval = list(), 
            compute_exact_two_sided_pval_for_treatment_effect = list(), compute_jackknife_std_error = list(
                unit = "auto"), compute_jackknife_estimate = list(unit = "auto"), compute_jackknife_bias_estimate = list(
                unit = "auto"), compute_jackknife_wald_confidence_interval = list(alpha = 0.05, unit = "auto"), 
            compute_jackknife_wald_two_sided_pval = list(delta = 0, unit = "auto"), approximate_bootstrap_distribution_beta_hat_T = list(), 
            approximate_bayesian_bootstrap_distribution_beta_hat_T = list(B = 501, show_progress = TRUE, 
                weighting_unit_type = NULL), approximate_m_out_of_n_bootstrap_distribution_beta_hat_T = list(), 
            approximate_subsampling_distribution_beta_hat_T = list(), approximate_rand_bootstrap_distribution_beta_hat_T = list(), 
            approximate_randomization_distribution_beta_hat_T = list(r = 501, delta = 0, show_progress = TRUE, 
                permutations = NULL), approximate_jackknife_distribution_beta_hat_T = list(unit = "auto")), 
        no_effect_by_estimand = list(conditional = 0), rand_ci_types = "standard", rand_pval_has_alternative = TRUE, 
        rand_pval_has_type = TRUE, rand_pval_types = c("standard", "Zhang"), response_types = "ordinal", 
        testing_types = "wald", wald_df_types = "class_default", wald_se_types = c("class_default", "jackknife"
        ), wald_unavailable = FALSE), InferenceOrdinalKKGLMM = list(asymp_native = FALSE, bayesian_bootstrap_ci_types = c("percentile", 
    "basic", "wald", "studentized", "bootstrap-t", "bca"), bayesian_bootstrap_pval_types = c("percentile", 
    "symmetric", "wald", "studentized", "bootstrap-t", "bca"), bootstrap_ci_type_methods = character(0), 
        capabilities = c("bartlett_approximation", "bayesian_bootstrap", "jackknife", "kk_glmm", "likelihood_tests", 
        "parametric_likelihood_bootstrap", "randomization_test", "wald"), default_procedure = "wald", 
        default_se_procedure = "wald", delta_shift_by_estimand = list(conditional = TRUE), estimands = "conditional", 
        estimate_types = c("raw", "param_bootstrap", "jackknife_bc"), has_log_rank_test = FALSE, information = c("auto", 
        "observed"), jackknife_units = c("observation", "block", "cluster", "pair", "matched_set", "permuted_block", 
        "observation_within_block"), likelihood_test_variance_default = "model", likelihood_test_variances = "model", 
        method_defaults = list(compute_wald_confidence_interval = list(alpha = 0.05), compute_wald_two_sided_pval = list(
            delta = 0), compute_asymp_confidence_interval = list(alpha = 0.05), compute_asymp_two_sided_pval = list(
            delta = 0), compute_bootstrap_confidence_interval = list(), compute_bootstrap_two_sided_pval = list(), 
            compute_bayesian_bootstrap_confidence_interval = list(alpha = 0.05, B = 501, type = NULL, 
                na.rm = TRUE, show_progress = TRUE, min_number_usable_samples = 5L, weighting_unit_type = NULL), 
            compute_bayesian_bootstrap_two_sided_pval = list(delta = 0, B = 501, type = NULL, na.rm = FALSE, 
                show_progress = TRUE, min_number_usable_samples = 5L, weighting_unit_type = NULL, min_fraction_usable_samples = 0.95, 
                alternative = "two.sided"), compute_m_out_of_n_bootstrap_confidence_interval = list(), 
            compute_m_out_of_n_bootstrap_two_sided_pval = list(), compute_subsampling_confidence_interval = list(), 
            compute_subsampling_two_sided_pval = list(), compute_subsampling_sensitivity = list(), compute_rand_confidence_interval = list(
                alpha = 0.05, r = 501, pval_epsilon = 0.005, show_progress = TRUE, type = NULL, ci_search_control = NULL), 
            compute_rand_two_sided_pval = list(r = 501, delta = 0, na.rm = TRUE, show_progress = TRUE, 
                permutations = NULL, alternative = "two.sided"), compute_rand_bootstrap_confidence_interval = list(), 
            compute_rand_bootstrap_two_sided_pval = list(), compute_exact_confidence_interval = list(), 
            compute_exact_two_sided_pval_for_treatment_effect = list(), compute_lik_ratio_bootstrap_confidence_interval = list(
                alpha = 0.05, B = 199, show_progress = FALSE, min_number_usable_samples = 5L, max_attempts_per_replicate = 2L), 
            compute_lik_ratio_bootstrap_two_sided_pval = list(delta = 0, B = 199, show_progress = FALSE, 
                min_number_usable_samples = 5L, max_attempts_per_replicate = 2L), compute_param_bootstrap_confidence_interval = list(
                alpha = 0.05, B = 199, show_progress = FALSE, min_number_usable_samples = 5L, max_attempts_per_replicate = 2L), 
            compute_param_bootstrap_pval = list(delta = "<required>", B = 199, show_progress = FALSE, 
                min_number_usable_samples = 5L, max_attempts_per_replicate = 2L), compute_param_bootstrap_estimate = list(
                B = 199, show_progress = FALSE, min_number_usable_samples = 5L, max_attempts_per_replicate = 2L), 
            compute_lik_ratio_bartlett_confidence_interval = list(alpha = 0.05, B = 99), compute_lik_ratio_bartlett_two_sided_pval = list(
                delta = 0, B = 99), compute_lik_ratio_bartlett_approx_confidence_interval = list(alpha = 0.05, 
                B = 99), compute_lik_ratio_bartlett_approx_two_sided_pval = list(delta = 0, B = 99), 
            compute_jackknife_std_error = list(unit = "auto"), compute_jackknife_estimate = list(unit = "auto"), 
            compute_jackknife_bias_estimate = list(unit = "auto"), compute_jackknife_wald_confidence_interval = list(
                alpha = 0.05, unit = "auto"), compute_jackknife_wald_two_sided_pval = list(delta = 0, 
                unit = "auto"), approximate_bootstrap_distribution_beta_hat_T = list(), approximate_bayesian_bootstrap_distribution_beta_hat_T = list(
                B = 501, show_progress = TRUE, weighting_unit_type = NULL), approximate_m_out_of_n_bootstrap_distribution_beta_hat_T = list(), 
            approximate_subsampling_distribution_beta_hat_T = list(), approximate_rand_bootstrap_distribution_beta_hat_T = list(), 
            approximate_randomization_distribution_beta_hat_T = list(r = 501, delta = 0, show_progress = TRUE, 
                permutations = NULL), approximate_jackknife_distribution_beta_hat_T = list(unit = "auto")), 
        no_effect_by_estimand = list(conditional = 0), rand_ci_types = "standard", rand_pval_has_alternative = TRUE, 
        rand_pval_has_type = FALSE, rand_pval_types = "standard", response_types = "ordinal", testing_types = c("wald", 
        "score", "gradient", "lik_ratio", "lik_ratio_bartlett_approx"), wald_df_types = "class_default", 
        wald_se_types = c("class_default", "jackknife"), wald_unavailable = FALSE), InferenceOrdinalOrderedProbitRegr = list(
        asymp_native = FALSE, bayesian_bootstrap_ci_types = c("percentile", "basic", "wald", "studentized", 
        "bootstrap-t", "bca"), bayesian_bootstrap_pval_types = c("percentile", "symmetric", "wald", "studentized", 
        "bootstrap-t", "bca"), bootstrap_ci_type_methods = character(0), bootstrap_ci_types = c("percentile", 
        "basic", "studentized", "bootstrap-t", "symmetric-percentile-t", "bca", "prepivoted", "double-bootstrap", 
        "calibrated", "smoothed"), bootstrap_pval_types = c("percentile", "symmetric", "studentized", 
        "bootstrap-t", "bca"), capabilities = c("bartlett_approximation", "bayesian_bootstrap", "jackknife", 
        "likelihood_tests", "nonparametric_bootstrap", "parametric_likelihood_bootstrap", "randomization_bootstrap", 
        "randomization_test", "standard_model_cache", "wald"), default_procedure = "wald", default_se_procedure = "wald", 
        delta_shift_by_estimand = list(conditional = TRUE), estimands = "conditional", estimate_types = c("raw", 
        "param_bootstrap", "jackknife_bc"), has_log_rank_test = FALSE, information = c("auto", "fisher", 
        "observed"), jackknife_units = c("observation", "block", "cluster", "pair", "matched_set", "permuted_block", 
        "observation_within_block"), likelihood_test_variance_default = "model", likelihood_test_variances = "model", 
        m_out_of_n_ci_types = "basic", m_out_of_n_pval_types = "centered", method_defaults = list(compute_wald_confidence_interval = list(
            alpha = 0.05), compute_wald_two_sided_pval = list(delta = 0), compute_asymp_confidence_interval = list(
            alpha = 0.05), compute_asymp_two_sided_pval = list(delta = 0), compute_bootstrap_confidence_interval = list(
            alpha = 0.05, B = 501, type = NULL, na.rm = TRUE, show_progress = TRUE, min_number_usable_samples = 5L, 
            reimpute_missing_vals_each_resample = FALSE, bootstrap_type = NULL), compute_bootstrap_two_sided_pval = list(
            delta = 0, B = 501, type = NULL, na.rm = FALSE, show_progress = TRUE, min_number_usable_samples = 5L, 
            min_fraction_usable_samples = 0.95, reimpute_missing_vals_each_resample = FALSE, alternative = "two.sided", 
            bootstrap_type = NULL), compute_bayesian_bootstrap_confidence_interval = list(alpha = 0.05, 
            B = 501, type = NULL, na.rm = TRUE, show_progress = TRUE, min_number_usable_samples = 5L, 
            weighting_unit_type = NULL), compute_bayesian_bootstrap_two_sided_pval = list(delta = 0, 
            B = 501, type = NULL, na.rm = FALSE, show_progress = TRUE, min_number_usable_samples = 5L, 
            weighting_unit_type = NULL, min_fraction_usable_samples = 0.95, alternative = "two.sided"), 
            compute_m_out_of_n_bootstrap_confidence_interval = list(alpha = 0.05, B = 501, m = NULL, 
                type = "basic", show_progress = TRUE, min_number_usable_samples = 5L, bootstrap_type = NULL, 
                scaling = "sqrt_n", min_fraction_usable_samples = 0.8, reimpute_missing_vals_each_resample = FALSE), 
            compute_m_out_of_n_bootstrap_two_sided_pval = list(delta = 0, B = 501, m = NULL, type = "centered", 
                show_progress = TRUE, min_number_usable_samples = 5L, bootstrap_type = NULL, scaling = "sqrt_n", 
                min_fraction_usable_samples = 0.8, reimpute_missing_vals_each_resample = FALSE, alternative = "two.sided"), 
            compute_subsampling_confidence_interval = list(alpha = 0.05, B = 501, b = NULL, type = "basic", 
                show_progress = TRUE, min_number_usable_samples = 5L, subsampling_type = NULL, scaling = "sqrt_n", 
                min_fraction_usable_samples = 0.8, reimpute_missing_vals_each_resample = FALSE), compute_subsampling_two_sided_pval = list(
                delta = 0, B = 501, b = NULL, type = "centered", show_progress = TRUE, min_number_usable_samples = 5L, 
                subsampling_type = NULL, scaling = "sqrt_n", min_fraction_usable_samples = 0.8, reimpute_missing_vals_each_resample = FALSE, 
                alternative = "two.sided"), compute_subsampling_sensitivity = list(B = 251, alpha = 0.05, 
                subsampling_type = NULL, scaling = "sqrt_n", show_progress = TRUE, reimpute_missing_vals_each_resample = FALSE), 
            compute_rand_confidence_interval = list(alpha = 0.05, r = 501, pval_epsilon = 0.005, show_progress = TRUE, 
                type = NULL, ci_search_control = NULL), compute_rand_two_sided_pval = list(r = 501, delta = 0, 
                na.rm = TRUE, show_progress = TRUE, permutations = NULL, alternative = "two.sided"), 
            compute_rand_bootstrap_confidence_interval = list(alpha = 0.05, B = 501, pval_epsilon = 0.005, 
                show_progress = TRUE, bootstrap_type = NULL, type = "percentile", reimpute_missing_vals_each_resample = FALSE), 
            compute_rand_bootstrap_two_sided_pval = list(B = 501, delta = 0, na.rm = TRUE, show_progress = TRUE, 
                bootstrap_type = NULL, type = "percentile", min_fraction_usable_samples = 0.95, reimpute_missing_vals_each_resample = FALSE, 
                alternative = "two.sided"), compute_exact_confidence_interval = list(), compute_exact_two_sided_pval_for_treatment_effect = list(), 
            compute_lik_ratio_bootstrap_confidence_interval = list(alpha = 0.05, B = 199, show_progress = FALSE, 
                min_number_usable_samples = 5L, max_attempts_per_replicate = 2L), compute_lik_ratio_bootstrap_two_sided_pval = list(
                delta = 0, B = 199, show_progress = FALSE, min_number_usable_samples = 5L, max_attempts_per_replicate = 2L), 
            compute_param_bootstrap_confidence_interval = list(alpha = 0.05, B = 199, show_progress = FALSE, 
                min_number_usable_samples = 5L, max_attempts_per_replicate = 2L), compute_param_bootstrap_pval = list(
                delta = "<required>", B = 199, show_progress = FALSE, min_number_usable_samples = 5L, 
                max_attempts_per_replicate = 2L), compute_param_bootstrap_estimate = list(B = 199, show_progress = FALSE, 
                min_number_usable_samples = 5L, max_attempts_per_replicate = 2L), compute_lik_ratio_bartlett_confidence_interval = list(
                alpha = 0.05, B = 99), compute_lik_ratio_bartlett_two_sided_pval = list(delta = 0, B = 99), 
            compute_lik_ratio_bartlett_approx_confidence_interval = list(alpha = 0.05, B = 99), compute_lik_ratio_bartlett_approx_two_sided_pval = list(
                delta = 0, B = 99), compute_jackknife_std_error = list(unit = "auto"), compute_jackknife_estimate = list(
                unit = "auto"), compute_jackknife_bias_estimate = list(unit = "auto"), compute_jackknife_wald_confidence_interval = list(
                alpha = 0.05, unit = "auto"), compute_jackknife_wald_two_sided_pval = list(delta = 0, 
                unit = "auto"), approximate_bootstrap_distribution_beta_hat_T = list(B = 501, show_progress = TRUE, 
                bootstrap_type = NULL, reimpute_missing_vals_each_resample = FALSE), approximate_bayesian_bootstrap_distribution_beta_hat_T = list(
                B = 501, show_progress = TRUE, weighting_unit_type = NULL), approximate_m_out_of_n_bootstrap_distribution_beta_hat_T = list(
                B = 501, m = NULL, show_progress = TRUE, bootstrap_type = NULL, scaling = "sqrt_n", reimpute_missing_vals_each_resample = FALSE), 
            approximate_subsampling_distribution_beta_hat_T = list(B = 501, b = NULL, show_progress = TRUE, 
                subsampling_type = NULL, scaling = "sqrt_n", reimpute_missing_vals_each_resample = FALSE), 
            approximate_rand_bootstrap_distribution_beta_hat_T = list(B = 501, delta = 0, show_progress = TRUE, 
                bootstrap_type = NULL, reimpute_missing_vals_each_resample = FALSE), approximate_randomization_distribution_beta_hat_T = list(
                r = 501, delta = 0, show_progress = TRUE, permutations = NULL), approximate_jackknife_distribution_beta_hat_T = list(
                unit = "auto")), no_effect_by_estimand = list(conditional = 0), rand_bootstrap_ci_types = c("percentile", 
        "studentized", "symmetric-percentile-t"), rand_bootstrap_pval_types = c("percentile", "studentized", 
        "symmetric-percentile-t"), rand_ci_types = "standard", rand_pval_has_alternative = TRUE, rand_pval_has_type = FALSE, 
        rand_pval_types = "standard", response_types = "ordinal", subsampling_ci_types = "basic", subsampling_pval_types = "centered", 
        testing_types = c("wald", "score", "gradient", "lik_ratio", "lik_ratio_bartlett_approx"), wald_df_types = "class_default", 
        wald_se_types = c("class_default", "jackknife"), wald_unavailable = FALSE), InferenceOrdinalPairedSignTest = list(
        asymp_native = FALSE, bayesian_bootstrap_ci_types = c("percentile", "basic", "wald", "studentized", 
        "bootstrap-t", "bca"), bayesian_bootstrap_pval_types = c("percentile", "symmetric", "wald", "studentized", 
        "bootstrap-t", "bca"), bootstrap_ci_type_methods = character(0), capabilities = c("bayesian_bootstrap", 
        "jackknife", "kk_passthrough", "randomization_test", "wald"), default_procedure = "wald", default_se_procedure = "wald", 
        delta_shift_by_estimand = list(conditional = TRUE), estimands = "conditional", estimate_types = c("raw", 
        "jackknife_bc"), has_log_rank_test = FALSE, jackknife_units = c("observation", "block", "cluster", 
        "pair", "matched_set", "permuted_block", "observation_within_block"), method_defaults = list(
            compute_wald_confidence_interval = list(alpha = 0.05), compute_wald_two_sided_pval = list(
                delta = 0), compute_asymp_confidence_interval = list(alpha = 0.05), compute_asymp_two_sided_pval = list(
                delta = 0), compute_bootstrap_confidence_interval = list(), compute_bootstrap_two_sided_pval = list(), 
            compute_bayesian_bootstrap_confidence_interval = list(alpha = 0.05, B = 501, type = NULL, 
                na.rm = TRUE, show_progress = TRUE, min_number_usable_samples = 5L, weighting_unit_type = NULL), 
            compute_bayesian_bootstrap_two_sided_pval = list(delta = 0, B = 501, type = NULL, na.rm = FALSE, 
                show_progress = TRUE, min_number_usable_samples = 5L, weighting_unit_type = NULL, min_fraction_usable_samples = 0.95, 
                alternative = "two.sided"), compute_m_out_of_n_bootstrap_confidence_interval = list(), 
            compute_m_out_of_n_bootstrap_two_sided_pval = list(), compute_subsampling_confidence_interval = list(), 
            compute_subsampling_two_sided_pval = list(), compute_subsampling_sensitivity = list(), compute_rand_confidence_interval = list(
                alpha = 0.05, r = 501, pval_epsilon = 0.005, show_progress = TRUE, type = NULL, ci_search_control = NULL), 
            compute_rand_two_sided_pval = list(r = 501, delta = 0, na.rm = TRUE, show_progress = TRUE, 
                permutations = NULL, alternative = "two.sided"), compute_rand_bootstrap_confidence_interval = list(), 
            compute_rand_bootstrap_two_sided_pval = list(), compute_exact_confidence_interval = list(), 
            compute_exact_two_sided_pval_for_treatment_effect = list(), compute_jackknife_std_error = list(
                unit = "auto"), compute_jackknife_estimate = list(unit = "auto"), compute_jackknife_bias_estimate = list(
                unit = "auto"), compute_jackknife_wald_confidence_interval = list(alpha = 0.05, unit = "auto"), 
            compute_jackknife_wald_two_sided_pval = list(delta = 0, unit = "auto"), approximate_bootstrap_distribution_beta_hat_T = list(
                B = 501, show_progress = TRUE, bootstrap_type = NULL, reimpute_missing_vals_each_resample = FALSE), 
            approximate_bayesian_bootstrap_distribution_beta_hat_T = list(B = 501, show_progress = TRUE, 
                weighting_unit_type = NULL), approximate_m_out_of_n_bootstrap_distribution_beta_hat_T = list(), 
            approximate_subsampling_distribution_beta_hat_T = list(), approximate_rand_bootstrap_distribution_beta_hat_T = list(), 
            approximate_randomization_distribution_beta_hat_T = list(r = 501, delta = 0, show_progress = TRUE, 
                permutations = NULL), approximate_jackknife_distribution_beta_hat_T = list(unit = "auto")), 
        no_effect_by_estimand = list(conditional = 0), rand_ci_types = "standard", rand_pval_has_alternative = TRUE, 
        rand_pval_has_type = FALSE, rand_pval_types = "standard", response_types = "ordinal", testing_types = "wald", 
        wald_df_types = "class_default", wald_se_types = c("class_default", "jackknife"), wald_unavailable = FALSE), 
    InferenceOrdinalPartialProportionalOddsRegr = list(asymp_native = FALSE, bayesian_bootstrap_ci_types = c("percentile", 
    "basic", "wald", "studentized", "bootstrap-t", "bca"), bayesian_bootstrap_pval_types = c("percentile", 
    "symmetric", "wald", "studentized", "bootstrap-t", "bca"), bootstrap_ci_type_methods = character(0), 
        bootstrap_ci_types = c("percentile", "basic", "studentized", "bootstrap-t", "symmetric-percentile-t", 
        "bca", "prepivoted", "double-bootstrap", "calibrated", "smoothed"), bootstrap_pval_types = c("percentile", 
        "symmetric", "studentized", "bootstrap-t", "bca"), capabilities = c("bayesian_bootstrap", "jackknife", 
        "nonparametric_bootstrap", "randomization_bootstrap", "randomization_test", "wald"), default_procedure = "wald", 
        default_se_procedure = "wald", delta_shift_by_estimand = list(conditional = TRUE), estimands = "conditional", 
        estimate_types = c("raw", "jackknife_bc"), has_log_rank_test = FALSE, jackknife_units = c("observation", 
        "block", "cluster", "pair", "matched_set", "permuted_block", "observation_within_block"), m_out_of_n_ci_types = "basic", 
        m_out_of_n_pval_types = "centered", method_defaults = list(compute_wald_confidence_interval = list(
            alpha = 0.05), compute_wald_two_sided_pval = list(delta = 0), compute_asymp_confidence_interval = list(
            alpha = 0.05), compute_asymp_two_sided_pval = list(delta = 0), compute_bootstrap_confidence_interval = list(
            alpha = 0.05, B = 501, type = NULL, na.rm = TRUE, show_progress = TRUE, min_number_usable_samples = 5L, 
            reimpute_missing_vals_each_resample = FALSE, bootstrap_type = NULL), compute_bootstrap_two_sided_pval = list(
            delta = 0, B = 501, type = NULL, na.rm = FALSE, show_progress = TRUE, min_number_usable_samples = 5L, 
            min_fraction_usable_samples = 0.95, reimpute_missing_vals_each_resample = FALSE, alternative = "two.sided", 
            bootstrap_type = NULL), compute_bayesian_bootstrap_confidence_interval = list(alpha = 0.05, 
            B = 501, type = NULL, na.rm = TRUE, show_progress = TRUE, min_number_usable_samples = 5L, 
            weighting_unit_type = NULL), compute_bayesian_bootstrap_two_sided_pval = list(delta = 0, 
            B = 501, type = NULL, na.rm = FALSE, show_progress = TRUE, min_number_usable_samples = 5L, 
            weighting_unit_type = NULL, min_fraction_usable_samples = 0.95, alternative = "two.sided"), 
            compute_m_out_of_n_bootstrap_confidence_interval = list(alpha = 0.05, B = 501, m = NULL, 
                type = "basic", show_progress = TRUE, min_number_usable_samples = 5L, bootstrap_type = NULL, 
                scaling = "sqrt_n", min_fraction_usable_samples = 0.8, reimpute_missing_vals_each_resample = FALSE), 
            compute_m_out_of_n_bootstrap_two_sided_pval = list(delta = 0, B = 501, m = NULL, type = "centered", 
                show_progress = TRUE, min_number_usable_samples = 5L, bootstrap_type = NULL, scaling = "sqrt_n", 
                min_fraction_usable_samples = 0.8, reimpute_missing_vals_each_resample = FALSE, alternative = "two.sided"), 
            compute_subsampling_confidence_interval = list(alpha = 0.05, B = 501, b = NULL, type = "basic", 
                show_progress = TRUE, min_number_usable_samples = 5L, subsampling_type = NULL, scaling = "sqrt_n", 
                min_fraction_usable_samples = 0.8, reimpute_missing_vals_each_resample = FALSE), compute_subsampling_two_sided_pval = list(
                delta = 0, B = 501, b = NULL, type = "centered", show_progress = TRUE, min_number_usable_samples = 5L, 
                subsampling_type = NULL, scaling = "sqrt_n", min_fraction_usable_samples = 0.8, reimpute_missing_vals_each_resample = FALSE, 
                alternative = "two.sided"), compute_subsampling_sensitivity = list(B = 251, alpha = 0.05, 
                subsampling_type = NULL, scaling = "sqrt_n", show_progress = TRUE, reimpute_missing_vals_each_resample = FALSE), 
            compute_rand_confidence_interval = list(alpha = 0.05, r = 501, pval_epsilon = 0.005, show_progress = TRUE, 
                type = NULL, ci_search_control = NULL), compute_rand_two_sided_pval = list(r = 501, delta = 0, 
                na.rm = TRUE, show_progress = TRUE, permutations = NULL, alternative = "two.sided"), 
            compute_rand_bootstrap_confidence_interval = list(alpha = 0.05, B = 501, pval_epsilon = 0.005, 
                show_progress = TRUE, bootstrap_type = NULL, type = "percentile", reimpute_missing_vals_each_resample = FALSE), 
            compute_rand_bootstrap_two_sided_pval = list(B = 501, delta = 0, na.rm = TRUE, show_progress = TRUE, 
                bootstrap_type = NULL, type = "percentile", min_fraction_usable_samples = 0.95, reimpute_missing_vals_each_resample = FALSE, 
                alternative = "two.sided"), compute_exact_confidence_interval = list(), compute_exact_two_sided_pval_for_treatment_effect = list(), 
            compute_jackknife_std_error = list(unit = "auto"), compute_jackknife_estimate = list(unit = "auto"), 
            compute_jackknife_bias_estimate = list(unit = "auto"), compute_jackknife_wald_confidence_interval = list(
                alpha = 0.05, unit = "auto"), compute_jackknife_wald_two_sided_pval = list(delta = 0, 
                unit = "auto"), approximate_bootstrap_distribution_beta_hat_T = list(B = 501, show_progress = TRUE, 
                bootstrap_type = NULL, reimpute_missing_vals_each_resample = FALSE), approximate_bayesian_bootstrap_distribution_beta_hat_T = list(
                B = 501, show_progress = TRUE, weighting_unit_type = NULL), approximate_m_out_of_n_bootstrap_distribution_beta_hat_T = list(
                B = 501, m = NULL, show_progress = TRUE, bootstrap_type = NULL, scaling = "sqrt_n", reimpute_missing_vals_each_resample = FALSE), 
            approximate_subsampling_distribution_beta_hat_T = list(B = 501, b = NULL, show_progress = TRUE, 
                subsampling_type = NULL, scaling = "sqrt_n", reimpute_missing_vals_each_resample = FALSE), 
            approximate_rand_bootstrap_distribution_beta_hat_T = list(B = 501, delta = 0, show_progress = TRUE, 
                bootstrap_type = NULL, reimpute_missing_vals_each_resample = FALSE), approximate_randomization_distribution_beta_hat_T = list(
                r = 501, delta = 0, show_progress = TRUE, permutations = NULL), approximate_jackknife_distribution_beta_hat_T = list(
                unit = "auto")), no_effect_by_estimand = list(conditional = 0), rand_bootstrap_ci_types = c("percentile", 
        "studentized", "symmetric-percentile-t"), rand_bootstrap_pval_types = c("percentile", "studentized", 
        "symmetric-percentile-t"), rand_ci_types = "standard", rand_pval_has_alternative = TRUE, rand_pval_has_type = FALSE, 
        rand_pval_types = "standard", response_types = "ordinal", subsampling_ci_types = "basic", subsampling_pval_types = "centered", 
        testing_types = "wald", wald_df_types = "class_default", wald_se_types = c("class_default", "jackknife"
        ), wald_unavailable = FALSE), InferenceOrdinalPropOddsRegr = list(asymp_native = FALSE, bayesian_bootstrap_ci_types = c("percentile", 
    "basic", "wald", "studentized", "bootstrap-t", "bca"), bayesian_bootstrap_pval_types = c("percentile", 
    "symmetric", "wald", "studentized", "bootstrap-t", "bca"), bootstrap_ci_type_methods = character(0), 
        bootstrap_ci_types = c("percentile", "basic", "studentized", "bootstrap-t", "symmetric-percentile-t", 
        "bca", "prepivoted", "double-bootstrap", "calibrated", "smoothed"), bootstrap_pval_types = c("percentile", 
        "symmetric", "studentized", "bootstrap-t", "bca"), capabilities = c("bartlett_approximation", 
        "bayesian_bootstrap", "jackknife", "likelihood_tests", "nonparametric_bootstrap", "parametric_likelihood_bootstrap", 
        "randomization_bootstrap", "randomization_test", "standard_model_cache", "wald"), default_procedure = "wald", 
        default_se_procedure = "wald", delta_shift_by_estimand = list(conditional = TRUE), estimands = "conditional", 
        estimate_types = c("raw", "param_bootstrap", "jackknife_bc"), has_log_rank_test = FALSE, information = c("auto", 
        "fisher", "observed"), jackknife_units = c("observation", "block", "cluster", "pair", "matched_set", 
        "permuted_block", "observation_within_block"), likelihood_test_variance_default = "model", likelihood_test_variances = "model", 
        m_out_of_n_ci_types = "basic", m_out_of_n_pval_types = "centered", method_defaults = list(compute_wald_confidence_interval = list(
            alpha = 0.05), compute_wald_two_sided_pval = list(delta = 0), compute_asymp_confidence_interval = list(
            alpha = 0.05), compute_asymp_two_sided_pval = list(delta = 0), compute_bootstrap_confidence_interval = list(
            alpha = 0.05, B = 501, type = NULL, na.rm = TRUE, show_progress = TRUE, min_number_usable_samples = 5L, 
            reimpute_missing_vals_each_resample = FALSE, bootstrap_type = NULL), compute_bootstrap_two_sided_pval = list(
            delta = 0, B = 501, type = NULL, na.rm = FALSE, show_progress = TRUE, min_number_usable_samples = 5L, 
            min_fraction_usable_samples = 0.95, reimpute_missing_vals_each_resample = FALSE, alternative = "two.sided", 
            bootstrap_type = NULL), compute_bayesian_bootstrap_confidence_interval = list(alpha = 0.05, 
            B = 501, type = NULL, na.rm = TRUE, show_progress = TRUE, min_number_usable_samples = 5L, 
            weighting_unit_type = NULL), compute_bayesian_bootstrap_two_sided_pval = list(delta = 0, 
            B = 501, type = NULL, na.rm = FALSE, show_progress = TRUE, min_number_usable_samples = 5L, 
            weighting_unit_type = NULL, min_fraction_usable_samples = 0.95, alternative = "two.sided"), 
            compute_m_out_of_n_bootstrap_confidence_interval = list(alpha = 0.05, B = 501, m = NULL, 
                type = "basic", show_progress = TRUE, min_number_usable_samples = 5L, bootstrap_type = NULL, 
                scaling = "sqrt_n", min_fraction_usable_samples = 0.8, reimpute_missing_vals_each_resample = FALSE), 
            compute_m_out_of_n_bootstrap_two_sided_pval = list(delta = 0, B = 501, m = NULL, type = "centered", 
                show_progress = TRUE, min_number_usable_samples = 5L, bootstrap_type = NULL, scaling = "sqrt_n", 
                min_fraction_usable_samples = 0.8, reimpute_missing_vals_each_resample = FALSE, alternative = "two.sided"), 
            compute_subsampling_confidence_interval = list(alpha = 0.05, B = 501, b = NULL, type = "basic", 
                show_progress = TRUE, min_number_usable_samples = 5L, subsampling_type = NULL, scaling = "sqrt_n", 
                min_fraction_usable_samples = 0.8, reimpute_missing_vals_each_resample = FALSE), compute_subsampling_two_sided_pval = list(
                delta = 0, B = 501, b = NULL, type = "centered", show_progress = TRUE, min_number_usable_samples = 5L, 
                subsampling_type = NULL, scaling = "sqrt_n", min_fraction_usable_samples = 0.8, reimpute_missing_vals_each_resample = FALSE, 
                alternative = "two.sided"), compute_subsampling_sensitivity = list(B = 251, alpha = 0.05, 
                subsampling_type = NULL, scaling = "sqrt_n", show_progress = TRUE, reimpute_missing_vals_each_resample = FALSE), 
            compute_rand_confidence_interval = list(alpha = 0.05, r = 501, pval_epsilon = 0.005, show_progress = TRUE, 
                type = NULL, ci_search_control = NULL), compute_rand_two_sided_pval = list(r = 501, delta = 0, 
                na.rm = TRUE, show_progress = TRUE, permutations = NULL, alternative = "two.sided"), 
            compute_rand_bootstrap_confidence_interval = list(alpha = 0.05, B = 501, pval_epsilon = 0.005, 
                show_progress = TRUE, bootstrap_type = NULL, type = "percentile", reimpute_missing_vals_each_resample = FALSE), 
            compute_rand_bootstrap_two_sided_pval = list(B = 501, delta = 0, na.rm = TRUE, show_progress = TRUE, 
                bootstrap_type = NULL, type = "percentile", min_fraction_usable_samples = 0.95, reimpute_missing_vals_each_resample = FALSE, 
                alternative = "two.sided"), compute_exact_confidence_interval = list(), compute_exact_two_sided_pval_for_treatment_effect = list(), 
            compute_lik_ratio_bootstrap_confidence_interval = list(alpha = 0.05, B = 199, show_progress = FALSE, 
                min_number_usable_samples = 5L, max_attempts_per_replicate = 2L), compute_lik_ratio_bootstrap_two_sided_pval = list(
                delta = 0, B = 199, show_progress = FALSE, min_number_usable_samples = 5L, max_attempts_per_replicate = 2L), 
            compute_param_bootstrap_confidence_interval = list(alpha = 0.05, B = 199, show_progress = FALSE, 
                min_number_usable_samples = 5L, max_attempts_per_replicate = 2L), compute_param_bootstrap_pval = list(
                delta = "<required>", B = 199, show_progress = FALSE, min_number_usable_samples = 5L, 
                max_attempts_per_replicate = 2L), compute_param_bootstrap_estimate = list(B = 199, show_progress = FALSE, 
                min_number_usable_samples = 5L, max_attempts_per_replicate = 2L), compute_lik_ratio_bartlett_confidence_interval = list(
                alpha = 0.05, B = 99), compute_lik_ratio_bartlett_two_sided_pval = list(delta = 0, B = 99), 
            compute_lik_ratio_bartlett_approx_confidence_interval = list(alpha = 0.05, B = 99), compute_lik_ratio_bartlett_approx_two_sided_pval = list(
                delta = 0, B = 99), compute_jackknife_std_error = list(unit = "auto"), compute_jackknife_estimate = list(
                unit = "auto"), compute_jackknife_bias_estimate = list(unit = "auto"), compute_jackknife_wald_confidence_interval = list(
                alpha = 0.05, unit = "auto"), compute_jackknife_wald_two_sided_pval = list(delta = 0, 
                unit = "auto"), approximate_bootstrap_distribution_beta_hat_T = list(B = 501, show_progress = TRUE, 
                bootstrap_type = NULL, reimpute_missing_vals_each_resample = FALSE), approximate_bayesian_bootstrap_distribution_beta_hat_T = list(
                B = 501, show_progress = TRUE, weighting_unit_type = NULL), approximate_m_out_of_n_bootstrap_distribution_beta_hat_T = list(
                B = 501, m = NULL, show_progress = TRUE, bootstrap_type = NULL, scaling = "sqrt_n", reimpute_missing_vals_each_resample = FALSE), 
            approximate_subsampling_distribution_beta_hat_T = list(B = 501, b = NULL, show_progress = TRUE, 
                subsampling_type = NULL, scaling = "sqrt_n", reimpute_missing_vals_each_resample = FALSE), 
            approximate_rand_bootstrap_distribution_beta_hat_T = list(B = 501, delta = 0, show_progress = TRUE, 
                bootstrap_type = NULL, reimpute_missing_vals_each_resample = FALSE), approximate_randomization_distribution_beta_hat_T = list(
                r = 501, delta = 0, show_progress = TRUE, permutations = NULL), approximate_jackknife_distribution_beta_hat_T = list(
                unit = "auto")), no_effect_by_estimand = list(conditional = 0), rand_bootstrap_ci_types = c("percentile", 
        "studentized", "symmetric-percentile-t"), rand_bootstrap_pval_types = c("percentile", "studentized", 
        "symmetric-percentile-t"), rand_ci_types = "standard", rand_pval_has_alternative = TRUE, rand_pval_has_type = FALSE, 
        rand_pval_types = "standard", response_types = "ordinal", subsampling_ci_types = "basic", subsampling_pval_types = "centered", 
        testing_types = c("wald", "score", "gradient", "lik_ratio", "lik_ratio_bartlett_approx"), wald_df_types = "class_default", 
        wald_se_types = c("class_default", "jackknife"), wald_unavailable = FALSE), InferenceOrdinalRidit = list(
        asymp_native = FALSE, bayesian_bootstrap_ci_types = c("percentile", "basic", "wald", "studentized", 
        "bootstrap-t", "bca"), bayesian_bootstrap_pval_types = c("percentile", "symmetric", "wald", "studentized", 
        "bootstrap-t", "bca"), bootstrap_ci_type_methods = character(0), bootstrap_ci_types = c("percentile", 
        "basic", "studentized", "bootstrap-t", "symmetric-percentile-t", "bca", "prepivoted", "double-bootstrap", 
        "calibrated", "smoothed"), bootstrap_pval_types = c("percentile", "symmetric", "studentized", 
        "bootstrap-t", "bca"), capabilities = c("bayesian_bootstrap", "jackknife", "nonparametric_bootstrap", 
        "randomization_bootstrap", "randomization_bootstrap_ci", "randomization_test", "wald"), default_procedure = "wald", 
        default_se_procedure = "wald", delta_shift_by_estimand = list(conditional = TRUE), estimands = "conditional", 
        estimate_types = c("raw", "jackknife_bc"), has_log_rank_test = FALSE, jackknife_units = c("observation", 
        "block", "cluster", "pair", "matched_set", "permuted_block", "observation_within_block"), m_out_of_n_ci_types = "basic", 
        m_out_of_n_pval_types = "centered", method_defaults = list(compute_wald_confidence_interval = list(
            alpha = 0.05), compute_wald_two_sided_pval = list(delta = 0), compute_asymp_confidence_interval = list(
            alpha = 0.05), compute_asymp_two_sided_pval = list(delta = 0), compute_bootstrap_confidence_interval = list(
            alpha = 0.05, B = 501, type = NULL, na.rm = TRUE, show_progress = TRUE, min_number_usable_samples = 5L, 
            reimpute_missing_vals_each_resample = FALSE, bootstrap_type = NULL), compute_bootstrap_two_sided_pval = list(
            delta = 0, B = 501, type = NULL, na.rm = FALSE, show_progress = TRUE, min_number_usable_samples = 5L, 
            min_fraction_usable_samples = 0.95, reimpute_missing_vals_each_resample = FALSE, alternative = "two.sided", 
            bootstrap_type = NULL), compute_bayesian_bootstrap_confidence_interval = list(alpha = 0.05, 
            B = 501, type = NULL, na.rm = TRUE, show_progress = TRUE, min_number_usable_samples = 5L, 
            weighting_unit_type = NULL), compute_bayesian_bootstrap_two_sided_pval = list(delta = 0, 
            B = 501, type = NULL, na.rm = FALSE, show_progress = TRUE, min_number_usable_samples = 5L, 
            weighting_unit_type = NULL, min_fraction_usable_samples = 0.95, alternative = "two.sided"), 
            compute_m_out_of_n_bootstrap_confidence_interval = list(alpha = 0.05, B = 501, m = NULL, 
                type = "basic", show_progress = TRUE, min_number_usable_samples = 5L, bootstrap_type = NULL, 
                scaling = "sqrt_n", min_fraction_usable_samples = 0.8, reimpute_missing_vals_each_resample = FALSE), 
            compute_m_out_of_n_bootstrap_two_sided_pval = list(delta = 0, B = 501, m = NULL, type = "centered", 
                show_progress = TRUE, min_number_usable_samples = 5L, bootstrap_type = NULL, scaling = "sqrt_n", 
                min_fraction_usable_samples = 0.8, reimpute_missing_vals_each_resample = FALSE, alternative = "two.sided"), 
            compute_subsampling_confidence_interval = list(alpha = 0.05, B = 501, b = NULL, type = "basic", 
                show_progress = TRUE, min_number_usable_samples = 5L, subsampling_type = NULL, scaling = "sqrt_n", 
                min_fraction_usable_samples = 0.8, reimpute_missing_vals_each_resample = FALSE), compute_subsampling_two_sided_pval = list(
                delta = 0, B = 501, b = NULL, type = "centered", show_progress = TRUE, min_number_usable_samples = 5L, 
                subsampling_type = NULL, scaling = "sqrt_n", min_fraction_usable_samples = 0.8, reimpute_missing_vals_each_resample = FALSE, 
                alternative = "two.sided"), compute_subsampling_sensitivity = list(B = 251, alpha = 0.05, 
                subsampling_type = NULL, scaling = "sqrt_n", show_progress = TRUE, reimpute_missing_vals_each_resample = FALSE), 
            compute_rand_confidence_interval = list(alpha = 0.05, r = 501, pval_epsilon = 0.005, show_progress = TRUE, 
                type = NULL, ci_search_control = NULL), compute_rand_two_sided_pval = list(r = 501, delta = 0, 
                na.rm = TRUE, show_progress = TRUE, permutations = NULL, alternative = "two.sided"), 
            compute_rand_bootstrap_confidence_interval = list(alpha = 0.05, B = 501, pval_epsilon = 0.005, 
                show_progress = TRUE, bootstrap_type = NULL, type = "percentile", reimpute_missing_vals_each_resample = FALSE), 
            compute_rand_bootstrap_two_sided_pval = list(B = 501, delta = 0, na.rm = TRUE, show_progress = TRUE, 
                bootstrap_type = NULL, type = "percentile", min_fraction_usable_samples = 0.95, reimpute_missing_vals_each_resample = FALSE, 
                alternative = "two.sided"), compute_exact_confidence_interval = list(), compute_exact_two_sided_pval_for_treatment_effect = list(), 
            compute_jackknife_std_error = list(unit = "auto"), compute_jackknife_estimate = list(unit = "auto"), 
            compute_jackknife_bias_estimate = list(unit = "auto"), compute_jackknife_wald_confidence_interval = list(
                alpha = 0.05, unit = "auto"), compute_jackknife_wald_two_sided_pval = list(delta = 0, 
                unit = "auto"), approximate_bootstrap_distribution_beta_hat_T = list(B = 501, show_progress = TRUE, 
                bootstrap_type = NULL, reimpute_missing_vals_each_resample = FALSE), approximate_bayesian_bootstrap_distribution_beta_hat_T = list(
                B = 501, show_progress = TRUE, weighting_unit_type = NULL), approximate_m_out_of_n_bootstrap_distribution_beta_hat_T = list(
                B = 501, m = NULL, show_progress = TRUE, bootstrap_type = NULL, scaling = "sqrt_n", reimpute_missing_vals_each_resample = FALSE), 
            approximate_subsampling_distribution_beta_hat_T = list(B = 501, b = NULL, show_progress = TRUE, 
                subsampling_type = NULL, scaling = "sqrt_n", reimpute_missing_vals_each_resample = FALSE), 
            approximate_rand_bootstrap_distribution_beta_hat_T = list(B = 501, delta = 0, show_progress = TRUE, 
                bootstrap_type = NULL, reimpute_missing_vals_each_resample = FALSE), approximate_randomization_distribution_beta_hat_T = list(
                r = 501, delta = 0, show_progress = TRUE, permutations = NULL), approximate_jackknife_distribution_beta_hat_T = list(
                unit = "auto")), no_effect_by_estimand = list(conditional = 0), rand_bootstrap_ci_types = c("percentile", 
        "studentized", "symmetric-percentile-t"), rand_bootstrap_pval_types = c("percentile", "studentized", 
        "symmetric-percentile-t"), rand_ci_types = "standard", rand_pval_has_alternative = TRUE, rand_pval_has_type = FALSE, 
        rand_pval_types = "standard", response_types = "ordinal", subsampling_ci_types = "basic", subsampling_pval_types = "centered", 
        testing_types = "wald", wald_df_types = "class_default", wald_se_types = c("class_default", "jackknife"
        ), wald_unavailable = FALSE), InferenceOrdinalStereotypeLogitRegr = list(asymp_native = FALSE, 
        bayesian_bootstrap_ci_types = c("percentile", "basic", "wald", "studentized", "bootstrap-t", 
        "bca"), bayesian_bootstrap_pval_types = c("percentile", "symmetric", "wald", "studentized", "bootstrap-t", 
        "bca"), bootstrap_ci_type_methods = character(0), bootstrap_ci_types = c("percentile", "basic", 
        "studentized", "bootstrap-t", "symmetric-percentile-t", "bca", "prepivoted", "double-bootstrap", 
        "calibrated", "smoothed"), bootstrap_pval_types = c("percentile", "symmetric", "studentized", 
        "bootstrap-t", "bca"), capabilities = c("bartlett_approximation", "jackknife", "likelihood_tests", 
        "nonparametric_bootstrap", "parametric_likelihood_bootstrap", "randomization_bootstrap", "randomization_test", 
        "standard_model_cache", "wald"), default_procedure = "wald", default_se_procedure = "wald", delta_shift_by_estimand = list(
            conditional = TRUE), estimands = "conditional", estimate_types = c("raw", "param_bootstrap", 
        "jackknife_bc"), has_log_rank_test = FALSE, information = c("auto", "observed"), jackknife_units = c("observation", 
        "block", "cluster", "pair", "matched_set", "permuted_block", "observation_within_block"), likelihood_test_variance_default = "model", 
        likelihood_test_variances = "model", m_out_of_n_ci_types = "basic", m_out_of_n_pval_types = "centered", 
        method_defaults = list(compute_wald_confidence_interval = list(alpha = 0.05), compute_wald_two_sided_pval = list(
            delta = 0), compute_asymp_confidence_interval = list(alpha = 0.05), compute_asymp_two_sided_pval = list(
            delta = 0), compute_bootstrap_confidence_interval = list(alpha = 0.05, B = 501, type = NULL, 
            na.rm = TRUE, show_progress = TRUE, min_number_usable_samples = 5L, reimpute_missing_vals_each_resample = FALSE, 
            bootstrap_type = NULL), compute_bootstrap_two_sided_pval = list(delta = 0, B = 501, type = NULL, 
            na.rm = FALSE, show_progress = TRUE, min_number_usable_samples = 5L, min_fraction_usable_samples = 0.95, 
            reimpute_missing_vals_each_resample = FALSE, alternative = "two.sided", bootstrap_type = NULL), 
            compute_bayesian_bootstrap_confidence_interval = list(alpha = 0.05, B = 501, type = NULL, 
                na.rm = TRUE, show_progress = TRUE, min_number_usable_samples = 5L, weighting_unit_type = NULL), 
            compute_bayesian_bootstrap_two_sided_pval = list(delta = 0, B = 501, type = NULL, na.rm = FALSE, 
                show_progress = TRUE, min_number_usable_samples = 5L, weighting_unit_type = NULL, min_fraction_usable_samples = 0.95, 
                alternative = "two.sided"), compute_m_out_of_n_bootstrap_confidence_interval = list(alpha = 0.05, 
                B = 501, m = NULL, type = "basic", show_progress = TRUE, min_number_usable_samples = 5L, 
                bootstrap_type = NULL, scaling = "sqrt_n", min_fraction_usable_samples = 0.8, reimpute_missing_vals_each_resample = FALSE), 
            compute_m_out_of_n_bootstrap_two_sided_pval = list(delta = 0, B = 501, m = NULL, type = "centered", 
                show_progress = TRUE, min_number_usable_samples = 5L, bootstrap_type = NULL, scaling = "sqrt_n", 
                min_fraction_usable_samples = 0.8, reimpute_missing_vals_each_resample = FALSE, alternative = "two.sided"), 
            compute_subsampling_confidence_interval = list(alpha = 0.05, B = 501, b = NULL, type = "basic", 
                show_progress = TRUE, min_number_usable_samples = 5L, subsampling_type = NULL, scaling = "sqrt_n", 
                min_fraction_usable_samples = 0.8, reimpute_missing_vals_each_resample = FALSE), compute_subsampling_two_sided_pval = list(
                delta = 0, B = 501, b = NULL, type = "centered", show_progress = TRUE, min_number_usable_samples = 5L, 
                subsampling_type = NULL, scaling = "sqrt_n", min_fraction_usable_samples = 0.8, reimpute_missing_vals_each_resample = FALSE, 
                alternative = "two.sided"), compute_subsampling_sensitivity = list(B = 251, alpha = 0.05, 
                subsampling_type = NULL, scaling = "sqrt_n", show_progress = TRUE, reimpute_missing_vals_each_resample = FALSE), 
            compute_rand_confidence_interval = list(alpha = 0.05, r = 501, pval_epsilon = 0.005, show_progress = TRUE, 
                type = NULL, ci_search_control = NULL), compute_rand_two_sided_pval = list(r = 501, delta = 0, 
                na.rm = TRUE, show_progress = TRUE, permutations = NULL, alternative = "two.sided"), 
            compute_rand_bootstrap_confidence_interval = list(alpha = 0.05, B = 501, pval_epsilon = 0.005, 
                show_progress = TRUE, bootstrap_type = NULL, type = "percentile", reimpute_missing_vals_each_resample = FALSE), 
            compute_rand_bootstrap_two_sided_pval = list(B = 501, delta = 0, na.rm = TRUE, show_progress = TRUE, 
                bootstrap_type = NULL, type = "percentile", min_fraction_usable_samples = 0.95, reimpute_missing_vals_each_resample = FALSE, 
                alternative = "two.sided"), compute_exact_confidence_interval = list(), compute_exact_two_sided_pval_for_treatment_effect = list(), 
            compute_lik_ratio_bootstrap_confidence_interval = list(alpha = 0.05, B = 199, show_progress = FALSE, 
                min_number_usable_samples = 5L, max_attempts_per_replicate = 2L), compute_lik_ratio_bootstrap_two_sided_pval = list(
                delta = 0, B = 199, show_progress = FALSE, min_number_usable_samples = 5L, max_attempts_per_replicate = 2L), 
            compute_param_bootstrap_confidence_interval = list(alpha = 0.05, B = 199, show_progress = FALSE, 
                min_number_usable_samples = 5L, max_attempts_per_replicate = 2L), compute_param_bootstrap_pval = list(
                delta = "<required>", B = 199, show_progress = FALSE, min_number_usable_samples = 5L, 
                max_attempts_per_replicate = 2L), compute_param_bootstrap_estimate = list(B = 199, show_progress = FALSE, 
                min_number_usable_samples = 5L, max_attempts_per_replicate = 2L), compute_lik_ratio_bartlett_confidence_interval = list(
                alpha = 0.05, B = 99), compute_lik_ratio_bartlett_two_sided_pval = list(delta = 0, B = 99), 
            compute_lik_ratio_bartlett_approx_confidence_interval = list(alpha = 0.05, B = 99), compute_lik_ratio_bartlett_approx_two_sided_pval = list(
                delta = 0, B = 99), compute_jackknife_std_error = list(unit = "auto"), compute_jackknife_estimate = list(
                unit = "auto"), compute_jackknife_bias_estimate = list(unit = "auto"), compute_jackknife_wald_confidence_interval = list(
                alpha = 0.05, unit = "auto"), compute_jackknife_wald_two_sided_pval = list(delta = 0, 
                unit = "auto"), approximate_bootstrap_distribution_beta_hat_T = list(B = 501, show_progress = TRUE, 
                bootstrap_type = NULL, reimpute_missing_vals_each_resample = FALSE), approximate_bayesian_bootstrap_distribution_beta_hat_T = list(
                B = 501, show_progress = TRUE, weighting_unit_type = NULL), approximate_m_out_of_n_bootstrap_distribution_beta_hat_T = list(
                B = 501, m = NULL, show_progress = TRUE, bootstrap_type = NULL, scaling = "sqrt_n", reimpute_missing_vals_each_resample = FALSE), 
            approximate_subsampling_distribution_beta_hat_T = list(B = 501, b = NULL, show_progress = TRUE, 
                subsampling_type = NULL, scaling = "sqrt_n", reimpute_missing_vals_each_resample = FALSE), 
            approximate_rand_bootstrap_distribution_beta_hat_T = list(B = 501, delta = 0, show_progress = TRUE, 
                bootstrap_type = NULL, reimpute_missing_vals_each_resample = FALSE), approximate_randomization_distribution_beta_hat_T = list(
                r = 501, delta = 0, show_progress = TRUE, permutations = NULL), approximate_jackknife_distribution_beta_hat_T = list(
                unit = "auto")), no_effect_by_estimand = list(conditional = 0), rand_bootstrap_ci_types = c("percentile", 
        "studentized", "symmetric-percentile-t"), rand_bootstrap_pval_types = c("percentile", "studentized", 
        "symmetric-percentile-t"), rand_ci_types = "standard", rand_pval_has_alternative = TRUE, rand_pval_has_type = FALSE, 
        rand_pval_types = "standard", response_types = "ordinal", subsampling_ci_types = "basic", subsampling_pval_types = "centered", 
        testing_types = c("wald", "score", "gradient", "lik_ratio", "lik_ratio_bartlett_approx"), wald_df_types = "class_default", 
        wald_se_types = c("class_default", "jackknife"), wald_unavailable = FALSE), InferencePropBetaRegr = list(
        asymp_native = FALSE, bayesian_bootstrap_ci_types = c("percentile", "basic", "wald", "studentized", 
        "bootstrap-t", "bca"), bayesian_bootstrap_pval_types = c("percentile", "symmetric", "wald", "studentized", 
        "bootstrap-t", "bca"), bootstrap_ci_type_methods = character(0), bootstrap_ci_types = c("percentile", 
        "basic", "studentized", "bootstrap-t", "symmetric-percentile-t", "bca", "prepivoted", "double-bootstrap", 
        "calibrated", "smoothed"), bootstrap_pval_types = c("percentile", "symmetric", "studentized", 
        "bootstrap-t", "bca"), capabilities = c("bartlett_approximation", "bayesian_bootstrap", "jackknife", 
        "likelihood_tests", "marginal_estimand", "nonparametric_bootstrap", "parametric_likelihood_bootstrap", 
        "randomization_bootstrap", "randomization_bootstrap_ci", "randomization_ci", "randomization_test", 
        "standard_model_cache", "wald"), default_procedure = "wald", default_se_procedure = "wald", delta_shift_by_estimand = list(
            conditional = TRUE, marginal_mean_diff = TRUE), estimands = c("conditional", "marginal_mean_diff"
        ), estimate_types = c("raw", "param_bootstrap", "jackknife_bc"), has_log_rank_test = FALSE, information = c("auto", 
        "observed"), information_by_estimand = list(marginal_mean_diff = c("auto", "observed")), jackknife_units = c("observation", 
        "block", "cluster", "pair", "matched_set", "permuted_block", "observation_within_block"), likelihood_test_variance_default = "model", 
        likelihood_test_variances = "model", m_out_of_n_ci_types = "basic", m_out_of_n_pval_types = "centered", 
        method_defaults = list(compute_wald_confidence_interval = list(alpha = 0.05), compute_wald_two_sided_pval = list(
            delta = 0), compute_asymp_confidence_interval = list(alpha = 0.05), compute_asymp_two_sided_pval = list(
            delta = 0), compute_bootstrap_confidence_interval = list(alpha = 0.05, B = 501, type = NULL, 
            na.rm = TRUE, show_progress = TRUE, min_number_usable_samples = 5L, reimpute_missing_vals_each_resample = FALSE, 
            bootstrap_type = NULL), compute_bootstrap_two_sided_pval = list(delta = 0, B = 501, type = NULL, 
            na.rm = FALSE, show_progress = TRUE, min_number_usable_samples = 5L, min_fraction_usable_samples = 0.95, 
            reimpute_missing_vals_each_resample = FALSE, alternative = "two.sided", bootstrap_type = NULL), 
            compute_bayesian_bootstrap_confidence_interval = list(alpha = 0.05, B = 501, type = NULL, 
                na.rm = TRUE, show_progress = TRUE, min_number_usable_samples = 5L, weighting_unit_type = NULL), 
            compute_bayesian_bootstrap_two_sided_pval = list(delta = 0, B = 501, type = NULL, na.rm = FALSE, 
                show_progress = TRUE, min_number_usable_samples = 5L, weighting_unit_type = NULL, min_fraction_usable_samples = 0.95, 
                alternative = "two.sided"), compute_m_out_of_n_bootstrap_confidence_interval = list(alpha = 0.05, 
                B = 501, m = NULL, type = "basic", show_progress = TRUE, min_number_usable_samples = 5L, 
                bootstrap_type = NULL, scaling = "sqrt_n", min_fraction_usable_samples = 0.8, reimpute_missing_vals_each_resample = FALSE), 
            compute_m_out_of_n_bootstrap_two_sided_pval = list(delta = 0, B = 501, m = NULL, type = "centered", 
                show_progress = TRUE, min_number_usable_samples = 5L, bootstrap_type = NULL, scaling = "sqrt_n", 
                min_fraction_usable_samples = 0.8, reimpute_missing_vals_each_resample = FALSE, alternative = "two.sided"), 
            compute_subsampling_confidence_interval = list(alpha = 0.05, B = 501, b = NULL, type = "basic", 
                show_progress = TRUE, min_number_usable_samples = 5L, subsampling_type = NULL, scaling = "sqrt_n", 
                min_fraction_usable_samples = 0.8, reimpute_missing_vals_each_resample = FALSE), compute_subsampling_two_sided_pval = list(
                delta = 0, B = 501, b = NULL, type = "centered", show_progress = TRUE, min_number_usable_samples = 5L, 
                subsampling_type = NULL, scaling = "sqrt_n", min_fraction_usable_samples = 0.8, reimpute_missing_vals_each_resample = FALSE, 
                alternative = "two.sided"), compute_subsampling_sensitivity = list(B = 251, alpha = 0.05, 
                subsampling_type = NULL, scaling = "sqrt_n", show_progress = TRUE, reimpute_missing_vals_each_resample = FALSE), 
            compute_rand_confidence_interval = list(alpha = 0.05, r = 501, pval_epsilon = 0.005, show_progress = TRUE, 
                type = NULL, ci_search_control = NULL), compute_rand_two_sided_pval = list(r = 501, delta = 0, 
                na.rm = TRUE, show_progress = TRUE, permutations = NULL, alternative = "two.sided"), 
            compute_rand_bootstrap_confidence_interval = list(alpha = 0.05, B = 501, pval_epsilon = 0.005, 
                show_progress = TRUE, bootstrap_type = NULL, type = "percentile", reimpute_missing_vals_each_resample = FALSE), 
            compute_rand_bootstrap_two_sided_pval = list(B = 501, delta = 0, na.rm = TRUE, show_progress = TRUE, 
                bootstrap_type = NULL, type = "percentile", min_fraction_usable_samples = 0.95, reimpute_missing_vals_each_resample = FALSE, 
                alternative = "two.sided"), compute_exact_confidence_interval = list(), compute_exact_two_sided_pval_for_treatment_effect = list(), 
            compute_lik_ratio_bootstrap_confidence_interval = list(alpha = 0.05, B = 199, show_progress = FALSE, 
                min_number_usable_samples = 5L, max_attempts_per_replicate = 2L), compute_lik_ratio_bootstrap_two_sided_pval = list(
                delta = 0, B = 199, show_progress = FALSE, min_number_usable_samples = 5L, max_attempts_per_replicate = 2L), 
            compute_param_bootstrap_confidence_interval = list(alpha = 0.05, B = 199, show_progress = FALSE, 
                min_number_usable_samples = 5L, max_attempts_per_replicate = 2L), compute_param_bootstrap_pval = list(
                delta = "<required>", B = 199, show_progress = FALSE, min_number_usable_samples = 5L, 
                max_attempts_per_replicate = 2L), compute_param_bootstrap_estimate = list(B = 199, show_progress = FALSE, 
                min_number_usable_samples = 5L, max_attempts_per_replicate = 2L), compute_lik_ratio_bartlett_confidence_interval = list(
                alpha = 0.05, B = 99), compute_lik_ratio_bartlett_two_sided_pval = list(delta = 0, B = 99), 
            compute_lik_ratio_bartlett_approx_confidence_interval = list(alpha = 0.05, B = 99), compute_lik_ratio_bartlett_approx_two_sided_pval = list(
                delta = 0, B = 99), compute_jackknife_std_error = list(unit = "auto"), compute_jackknife_estimate = list(
                unit = "auto"), compute_jackknife_bias_estimate = list(unit = "auto"), compute_jackknife_wald_confidence_interval = list(
                alpha = 0.05, unit = "auto"), compute_jackknife_wald_two_sided_pval = list(delta = 0, 
                unit = "auto"), approximate_bootstrap_distribution_beta_hat_T = list(B = 501, show_progress = TRUE, 
                bootstrap_type = NULL, reimpute_missing_vals_each_resample = FALSE), approximate_bayesian_bootstrap_distribution_beta_hat_T = list(
                B = 501, show_progress = TRUE, weighting_unit_type = NULL), approximate_m_out_of_n_bootstrap_distribution_beta_hat_T = list(
                B = 501, m = NULL, show_progress = TRUE, bootstrap_type = NULL, scaling = "sqrt_n", reimpute_missing_vals_each_resample = FALSE), 
            approximate_subsampling_distribution_beta_hat_T = list(B = 501, b = NULL, show_progress = TRUE, 
                subsampling_type = NULL, scaling = "sqrt_n", reimpute_missing_vals_each_resample = FALSE), 
            approximate_rand_bootstrap_distribution_beta_hat_T = list(B = 501, delta = 0, show_progress = TRUE, 
                bootstrap_type = NULL, reimpute_missing_vals_each_resample = FALSE), approximate_randomization_distribution_beta_hat_T = list(
                r = 501, delta = 0, show_progress = TRUE, permutations = NULL), approximate_jackknife_distribution_beta_hat_T = list(
                unit = "auto")), no_effect_by_estimand = list(conditional = 0, marginal_mean_diff = 0), 
        rand_bootstrap_ci_types = c("percentile", "studentized", "symmetric-percentile-t"), rand_bootstrap_pval_types = c("percentile", 
        "studentized", "symmetric-percentile-t"), rand_ci_types = "standard", rand_pval_has_alternative = TRUE, 
        rand_pval_has_type = FALSE, rand_pval_types = "standard", response_types = "proportion", subsampling_ci_types = "basic", 
        subsampling_pval_types = "centered", testing_types = c("wald", "score", "gradient", "lik_ratio", 
        "lik_ratio_bartlett_approx"), testing_types_by_estimand = list(marginal_mean_diff = "wald"), 
        wald_df_types = "class_default", wald_se_types = c("class_default", "jackknife"), wald_unavailable = FALSE), 
    InferencePropFractionalLogit = list(asymp_native = FALSE, bayesian_bootstrap_ci_types = c("percentile", 
    "basic", "wald", "studentized", "bootstrap-t", "bca"), bayesian_bootstrap_pval_types = c("percentile", 
    "symmetric", "wald", "studentized", "bootstrap-t", "bca"), bootstrap_ci_type_methods = character(0), 
        bootstrap_ci_types = c("percentile", "basic", "studentized", "bootstrap-t", "symmetric-percentile-t", 
        "bca", "prepivoted", "double-bootstrap", "calibrated", "smoothed"), bootstrap_pval_types = c("percentile", 
        "symmetric", "studentized", "bootstrap-t", "bca"), capabilities = c("bayesian_bootstrap", "jackknife", 
        "likelihood_tests", "nonparametric_bootstrap", "randomization_bootstrap", "randomization_bootstrap_ci", 
        "randomization_ci", "randomization_test", "standard_model_cache", "wald"), default_procedure = "wald", 
        default_se_procedure = "wald", delta_shift_by_estimand = list(conditional = TRUE), estimands = "conditional", 
        estimate_types = c("raw", "jackknife_bc"), has_log_rank_test = FALSE, information = "auto", jackknife_units = c("observation", 
        "block", "cluster", "pair", "matched_set", "permuted_block", "observation_within_block"), likelihood_test_variance_default = "model", 
        likelihood_test_variances = "model", m_out_of_n_ci_types = "basic", m_out_of_n_pval_types = "centered", 
        method_defaults = list(compute_wald_confidence_interval = list(alpha = 0.05), compute_wald_two_sided_pval = list(
            delta = 0), compute_asymp_confidence_interval = list(alpha = 0.05), compute_asymp_two_sided_pval = list(
            delta = 0), compute_bootstrap_confidence_interval = list(alpha = 0.05, B = 501, type = NULL, 
            na.rm = TRUE, show_progress = TRUE, min_number_usable_samples = 5L, reimpute_missing_vals_each_resample = FALSE, 
            bootstrap_type = NULL), compute_bootstrap_two_sided_pval = list(delta = 0, B = 501, type = NULL, 
            na.rm = FALSE, show_progress = TRUE, min_number_usable_samples = 5L, min_fraction_usable_samples = 0.95, 
            reimpute_missing_vals_each_resample = FALSE, alternative = "two.sided", bootstrap_type = NULL), 
            compute_bayesian_bootstrap_confidence_interval = list(alpha = 0.05, B = 501, type = NULL, 
                na.rm = TRUE, show_progress = TRUE, min_number_usable_samples = 5L, weighting_unit_type = NULL), 
            compute_bayesian_bootstrap_two_sided_pval = list(delta = 0, B = 501, type = NULL, na.rm = FALSE, 
                show_progress = TRUE, min_number_usable_samples = 5L, weighting_unit_type = NULL, min_fraction_usable_samples = 0.95, 
                alternative = "two.sided"), compute_m_out_of_n_bootstrap_confidence_interval = list(alpha = 0.05, 
                B = 501, m = NULL, type = "basic", show_progress = TRUE, min_number_usable_samples = 5L, 
                bootstrap_type = NULL, scaling = "sqrt_n", min_fraction_usable_samples = 0.8, reimpute_missing_vals_each_resample = FALSE), 
            compute_m_out_of_n_bootstrap_two_sided_pval = list(delta = 0, B = 501, m = NULL, type = "centered", 
                show_progress = TRUE, min_number_usable_samples = 5L, bootstrap_type = NULL, scaling = "sqrt_n", 
                min_fraction_usable_samples = 0.8, reimpute_missing_vals_each_resample = FALSE, alternative = "two.sided"), 
            compute_subsampling_confidence_interval = list(alpha = 0.05, B = 501, b = NULL, type = "basic", 
                show_progress = TRUE, min_number_usable_samples = 5L, subsampling_type = NULL, scaling = "sqrt_n", 
                min_fraction_usable_samples = 0.8, reimpute_missing_vals_each_resample = FALSE), compute_subsampling_two_sided_pval = list(
                delta = 0, B = 501, b = NULL, type = "centered", show_progress = TRUE, min_number_usable_samples = 5L, 
                subsampling_type = NULL, scaling = "sqrt_n", min_fraction_usable_samples = 0.8, reimpute_missing_vals_each_resample = FALSE, 
                alternative = "two.sided"), compute_subsampling_sensitivity = list(B = 251, alpha = 0.05, 
                subsampling_type = NULL, scaling = "sqrt_n", show_progress = TRUE, reimpute_missing_vals_each_resample = FALSE), 
            compute_rand_confidence_interval = list(alpha = 0.05, r = 501, pval_epsilon = 0.005, show_progress = TRUE, 
                type = NULL, ci_search_control = NULL), compute_rand_two_sided_pval = list(r = 501, delta = 0, 
                na.rm = TRUE, show_progress = TRUE, permutations = NULL, type = NULL, alternative = "two.sided"), 
            compute_rand_bootstrap_confidence_interval = list(alpha = 0.05, B = 501, pval_epsilon = 0.005, 
                show_progress = TRUE, bootstrap_type = NULL, type = "percentile", reimpute_missing_vals_each_resample = FALSE), 
            compute_rand_bootstrap_two_sided_pval = list(B = 501, delta = 0, na.rm = TRUE, show_progress = TRUE, 
                bootstrap_type = NULL, type = "percentile", min_fraction_usable_samples = 0.95, reimpute_missing_vals_each_resample = FALSE, 
                alternative = "two.sided"), compute_exact_confidence_interval = list(), compute_exact_two_sided_pval_for_treatment_effect = list(), 
            compute_lik_ratio_bartlett_confidence_interval = list(alpha = 0.05, B = 99), compute_lik_ratio_bartlett_two_sided_pval = list(
                delta = 0, B = 99), compute_lik_ratio_bartlett_approx_confidence_interval = list(alpha = 0.05, 
                B = 99), compute_lik_ratio_bartlett_approx_two_sided_pval = list(delta = 0, B = 99), 
            compute_jackknife_std_error = list(unit = "auto"), compute_jackknife_estimate = list(unit = "auto"), 
            compute_jackknife_bias_estimate = list(unit = "auto"), compute_jackknife_wald_confidence_interval = list(
                alpha = 0.05, unit = "auto"), compute_jackknife_wald_two_sided_pval = list(delta = 0, 
                unit = "auto"), approximate_bootstrap_distribution_beta_hat_T = list(B = 501, show_progress = TRUE, 
                bootstrap_type = NULL, reimpute_missing_vals_each_resample = FALSE), approximate_bayesian_bootstrap_distribution_beta_hat_T = list(
                B = 501, show_progress = TRUE, weighting_unit_type = NULL), approximate_m_out_of_n_bootstrap_distribution_beta_hat_T = list(
                B = 501, m = NULL, show_progress = TRUE, bootstrap_type = NULL, scaling = "sqrt_n", reimpute_missing_vals_each_resample = FALSE), 
            approximate_subsampling_distribution_beta_hat_T = list(B = 501, b = NULL, show_progress = TRUE, 
                subsampling_type = NULL, scaling = "sqrt_n", reimpute_missing_vals_each_resample = FALSE), 
            approximate_rand_bootstrap_distribution_beta_hat_T = list(B = 501, delta = 0, show_progress = TRUE, 
                bootstrap_type = NULL, reimpute_missing_vals_each_resample = FALSE), approximate_randomization_distribution_beta_hat_T = list(
                r = 501, delta = 0, show_progress = TRUE, permutations = NULL), approximate_jackknife_distribution_beta_hat_T = list(
                unit = "auto")), no_effect_by_estimand = list(conditional = 0), rand_bootstrap_ci_types = c("percentile", 
        "studentized", "symmetric-percentile-t"), rand_bootstrap_pval_types = c("percentile", "studentized", 
        "symmetric-percentile-t"), rand_ci_types = "standard", rand_pval_has_alternative = TRUE, rand_pval_has_type = TRUE, 
        rand_pval_types = c("standard", "Zhang"), response_types = "proportion", subsampling_ci_types = "basic", 
        subsampling_pval_types = "centered", testing_types = "wald", wald_df_types = "class_default", 
        wald_se_types = c("class_default", "jackknife"), wald_unavailable = FALSE), InferencePropGCompMeanDiff = list(
        asymp_native = FALSE, bayesian_bootstrap_ci_types = c("percentile", "basic", "wald", "studentized", 
        "bootstrap-t", "bca"), bayesian_bootstrap_pval_types = c("percentile", "symmetric", "wald", "studentized", 
        "bootstrap-t", "bca"), bootstrap_ci_type_methods = character(0), bootstrap_ci_types = c("percentile", 
        "basic", "studentized", "bootstrap-t", "symmetric-percentile-t", "bca", "prepivoted", "double-bootstrap", 
        "calibrated", "smoothed"), bootstrap_pval_types = c("percentile", "symmetric", "studentized", 
        "bootstrap-t", "bca"), capabilities = c("bayesian_bootstrap", "jackknife", "nonparametric_bootstrap", 
        "randomization_bootstrap", "randomization_bootstrap_ci", "randomization_test"), default_procedure = "randomization", 
        default_se_procedure = "jackknife", delta_shift_by_estimand = list(conditional = TRUE), estimands = "conditional", 
        estimate_types = c("raw", "jackknife_bc"), has_log_rank_test = FALSE, jackknife_units = c("observation", 
        "block", "cluster", "pair", "matched_set", "permuted_block", "observation_within_block"), m_out_of_n_ci_types = "basic", 
        m_out_of_n_pval_types = "centered", method_defaults = list(compute_wald_confidence_interval = list(
            alpha = 0.05), compute_wald_two_sided_pval = list(delta = 0), compute_asymp_confidence_interval = list(
            alpha = 0.05), compute_asymp_two_sided_pval = list(delta = 0), compute_bootstrap_confidence_interval = list(
            alpha = 0.05, B = 501, type = NULL, na.rm = TRUE, show_progress = TRUE, min_number_usable_samples = 5L, 
            reimpute_missing_vals_each_resample = FALSE), compute_bootstrap_two_sided_pval = list(delta = 0, 
            B = 501, type = "symmetric", na.rm = FALSE, show_progress = TRUE, min_number_usable_samples = 5L, 
            min_fraction_usable_samples = 0.95, reimpute_missing_vals_each_resample = FALSE, alternative = "two.sided"), 
            compute_bayesian_bootstrap_confidence_interval = list(alpha = 0.05, B = 501, type = NULL, 
                na.rm = TRUE, show_progress = TRUE, min_number_usable_samples = 5L, weighting_unit_type = NULL), 
            compute_bayesian_bootstrap_two_sided_pval = list(delta = 0, B = 501, type = NULL, na.rm = FALSE, 
                show_progress = TRUE, min_number_usable_samples = 5L, weighting_unit_type = NULL, min_fraction_usable_samples = 0.95, 
                alternative = "two.sided"), compute_m_out_of_n_bootstrap_confidence_interval = list(alpha = 0.05, 
                B = 501, m = NULL, type = "basic", show_progress = TRUE, min_number_usable_samples = 5L, 
                bootstrap_type = NULL, scaling = "sqrt_n", min_fraction_usable_samples = 0.8, reimpute_missing_vals_each_resample = FALSE), 
            compute_m_out_of_n_bootstrap_two_sided_pval = list(delta = 0, B = 501, m = NULL, type = "centered", 
                show_progress = TRUE, min_number_usable_samples = 5L, bootstrap_type = NULL, scaling = "sqrt_n", 
                min_fraction_usable_samples = 0.8, reimpute_missing_vals_each_resample = FALSE, alternative = "two.sided"), 
            compute_subsampling_confidence_interval = list(alpha = 0.05, B = 501, b = NULL, type = "basic", 
                show_progress = TRUE, min_number_usable_samples = 5L, subsampling_type = NULL, scaling = "sqrt_n", 
                min_fraction_usable_samples = 0.8, reimpute_missing_vals_each_resample = FALSE), compute_subsampling_two_sided_pval = list(
                delta = 0, B = 501, b = NULL, type = "centered", show_progress = TRUE, min_number_usable_samples = 5L, 
                subsampling_type = NULL, scaling = "sqrt_n", min_fraction_usable_samples = 0.8, reimpute_missing_vals_each_resample = FALSE, 
                alternative = "two.sided"), compute_subsampling_sensitivity = list(B = 251, alpha = 0.05, 
                subsampling_type = NULL, scaling = "sqrt_n", show_progress = TRUE, reimpute_missing_vals_each_resample = FALSE), 
            compute_rand_confidence_interval = list(alpha = 0.05, r = 501, pval_epsilon = 0.005, show_progress = TRUE, 
                type = NULL, ci_search_control = NULL), compute_rand_two_sided_pval = list(r = 501, delta = 0, 
                na.rm = TRUE, show_progress = TRUE, permutations = NULL, alternative = "two.sided"), 
            compute_rand_bootstrap_confidence_interval = list(alpha = 0.05, B = 501, pval_epsilon = 0.005, 
                show_progress = TRUE, bootstrap_type = NULL, type = "percentile", reimpute_missing_vals_each_resample = FALSE), 
            compute_rand_bootstrap_two_sided_pval = list(B = 501, delta = 0, na.rm = TRUE, show_progress = TRUE, 
                bootstrap_type = NULL, type = "percentile", min_fraction_usable_samples = 0.95, reimpute_missing_vals_each_resample = FALSE, 
                alternative = "two.sided"), compute_exact_confidence_interval = list(), compute_exact_two_sided_pval_for_treatment_effect = list(), 
            compute_jackknife_std_error = list(unit = "auto"), compute_jackknife_estimate = list(unit = "auto"), 
            compute_jackknife_bias_estimate = list(unit = "auto"), compute_jackknife_wald_confidence_interval = list(
                alpha = 0.05, unit = "auto"), compute_jackknife_wald_two_sided_pval = list(delta = 0, 
                unit = "auto"), approximate_bootstrap_distribution_beta_hat_T = list(B = 501, show_progress = TRUE, 
                reimpute_missing_vals_each_resample = FALSE), approximate_bayesian_bootstrap_distribution_beta_hat_T = list(
                B = 501, show_progress = TRUE, weighting_unit_type = NULL), approximate_m_out_of_n_bootstrap_distribution_beta_hat_T = list(
                B = 501, m = NULL, show_progress = TRUE, bootstrap_type = NULL, scaling = "sqrt_n", reimpute_missing_vals_each_resample = FALSE), 
            approximate_subsampling_distribution_beta_hat_T = list(B = 501, b = NULL, show_progress = TRUE, 
                subsampling_type = NULL, scaling = "sqrt_n", reimpute_missing_vals_each_resample = FALSE), 
            approximate_rand_bootstrap_distribution_beta_hat_T = list(B = 501, delta = 0, show_progress = TRUE, 
                bootstrap_type = NULL, reimpute_missing_vals_each_resample = FALSE), approximate_randomization_distribution_beta_hat_T = list(
                r = 501, delta = 0, show_progress = TRUE, permutations = NULL), approximate_jackknife_distribution_beta_hat_T = list(
                unit = "auto")), no_effect_by_estimand = list(conditional = 0), rand_bootstrap_ci_types = c("percentile", 
        "studentized", "symmetric-percentile-t"), rand_bootstrap_pval_types = c("percentile", "studentized", 
        "symmetric-percentile-t"), rand_ci_types = "standard", rand_pval_has_alternative = TRUE, rand_pval_has_type = FALSE, 
        rand_pval_types = "standard", response_types = "proportion", subsampling_ci_types = "basic", 
        subsampling_pval_types = "centered", testing_types = "wald", wald_df_types = "class_default", 
        wald_se_types = c("class_default", "jackknife"), wald_unavailable = FALSE), InferencePropKKGEE = list(
        asymp_native = FALSE, bayesian_bootstrap_ci_types = c("percentile", "basic", "wald", "studentized", 
        "bootstrap-t", "bca"), bayesian_bootstrap_pval_types = c("percentile", "symmetric", "wald", "studentized", 
        "bootstrap-t", "bca"), bootstrap_ci_type_methods = character(0), capabilities = c("bayesian_bootstrap", 
        "jackknife", "kk_gee", "randomization_ci", "randomization_test", "wald"), default_procedure = "wald", 
        default_se_procedure = "wald", delta_shift_by_estimand = list(conditional = TRUE), estimands = "conditional", 
        estimate_types = c("raw", "jackknife_bc"), has_log_rank_test = FALSE, jackknife_units = c("observation", 
        "block", "cluster", "pair", "matched_set", "permuted_block", "observation_within_block"), method_defaults = list(
            compute_wald_confidence_interval = list(alpha = 0.05), compute_wald_two_sided_pval = list(
                delta = 0), compute_asymp_confidence_interval = list(alpha = 0.05), compute_asymp_two_sided_pval = list(
                delta = 0), compute_bootstrap_confidence_interval = list(), compute_bootstrap_two_sided_pval = list(), 
            compute_bayesian_bootstrap_confidence_interval = list(alpha = 0.05, B = 501, type = NULL, 
                na.rm = TRUE, show_progress = TRUE, min_number_usable_samples = 5L, weighting_unit_type = NULL), 
            compute_bayesian_bootstrap_two_sided_pval = list(delta = 0, B = 501, type = NULL, na.rm = FALSE, 
                show_progress = TRUE, min_number_usable_samples = 5L, weighting_unit_type = NULL, min_fraction_usable_samples = 0.95, 
                alternative = "two.sided"), compute_m_out_of_n_bootstrap_confidence_interval = list(), 
            compute_m_out_of_n_bootstrap_two_sided_pval = list(), compute_subsampling_confidence_interval = list(), 
            compute_subsampling_two_sided_pval = list(), compute_subsampling_sensitivity = list(), compute_rand_confidence_interval = list(
                alpha = 0.05, r = 501, pval_epsilon = 0.005, show_progress = TRUE, type = NULL, ci_search_control = NULL), 
            compute_rand_two_sided_pval = list(r = 501, delta = 0, na.rm = TRUE, show_progress = TRUE, 
                permutations = NULL, type = NULL, alternative = "two.sided"), compute_rand_bootstrap_confidence_interval = list(), 
            compute_rand_bootstrap_two_sided_pval = list(), compute_exact_confidence_interval = list(), 
            compute_exact_two_sided_pval_for_treatment_effect = list(), compute_jackknife_std_error = list(
                unit = "auto"), compute_jackknife_estimate = list(unit = "auto"), compute_jackknife_bias_estimate = list(
                unit = "auto"), compute_jackknife_wald_confidence_interval = list(alpha = 0.05, unit = "auto"), 
            compute_jackknife_wald_two_sided_pval = list(delta = 0, unit = "auto"), approximate_bootstrap_distribution_beta_hat_T = list(), 
            approximate_bayesian_bootstrap_distribution_beta_hat_T = list(B = 501, show_progress = TRUE, 
                weighting_unit_type = NULL), approximate_m_out_of_n_bootstrap_distribution_beta_hat_T = list(), 
            approximate_subsampling_distribution_beta_hat_T = list(), approximate_rand_bootstrap_distribution_beta_hat_T = list(), 
            approximate_randomization_distribution_beta_hat_T = list(r = 501, delta = 0, show_progress = TRUE, 
                permutations = NULL), approximate_jackknife_distribution_beta_hat_T = list(unit = "auto")), 
        no_effect_by_estimand = list(conditional = 0), rand_ci_types = "standard", rand_pval_has_alternative = TRUE, 
        rand_pval_has_type = TRUE, rand_pval_types = c("standard", "Zhang"), response_types = "proportion", 
        testing_types = "wald", wald_df_types = "class_default", wald_se_types = c("class_default", "jackknife"
        ), wald_unavailable = FALSE), InferencePropKKGLMM = list(asymp_native = FALSE, bayesian_bootstrap_ci_types = c("percentile", 
    "basic", "wald", "studentized", "bootstrap-t", "bca"), bayesian_bootstrap_pval_types = c("percentile", 
    "symmetric", "wald", "studentized", "bootstrap-t", "bca"), bootstrap_ci_type_methods = character(0), 
        capabilities = c("bartlett_approximation", "bayesian_bootstrap", "jackknife", "kk_passthrough", 
        "likelihood_tests", "parametric_likelihood_bootstrap", "randomization_ci", "randomization_test", 
        "wald"), default_procedure = "wald", default_se_procedure = "wald", delta_shift_by_estimand = list(
            conditional = TRUE), estimands = "conditional", estimate_types = c("raw", "param_bootstrap", 
        "jackknife_bc"), has_log_rank_test = FALSE, information = c("auto", "observed"), jackknife_units = c("observation", 
        "block", "cluster", "pair", "matched_set", "permuted_block", "observation_within_block"), likelihood_test_variance_default = "model", 
        likelihood_test_variances = "model", method_defaults = list(compute_wald_confidence_interval = list(
            alpha = 0.05), compute_wald_two_sided_pval = list(delta = 0), compute_asymp_confidence_interval = list(
            alpha = 0.05), compute_asymp_two_sided_pval = list(delta = 0), compute_bootstrap_confidence_interval = list(), 
            compute_bootstrap_two_sided_pval = list(), compute_bayesian_bootstrap_confidence_interval = list(
                alpha = 0.05, B = 501, type = NULL, na.rm = TRUE, show_progress = TRUE, min_number_usable_samples = 5L, 
                weighting_unit_type = NULL), compute_bayesian_bootstrap_two_sided_pval = list(delta = 0, 
                B = 501, type = NULL, na.rm = FALSE, show_progress = TRUE, min_number_usable_samples = 5L, 
                weighting_unit_type = NULL, min_fraction_usable_samples = 0.95, alternative = "two.sided"), 
            compute_m_out_of_n_bootstrap_confidence_interval = list(), compute_m_out_of_n_bootstrap_two_sided_pval = list(), 
            compute_subsampling_confidence_interval = list(), compute_subsampling_two_sided_pval = list(), 
            compute_subsampling_sensitivity = list(), compute_rand_confidence_interval = list(alpha = 0.05, 
                r = 501, pval_epsilon = 0.005, show_progress = TRUE, type = NULL, ci_search_control = NULL), 
            compute_rand_two_sided_pval = list(r = 501, delta = 0, na.rm = TRUE, show_progress = TRUE, 
                permutations = NULL, type = NULL, alternative = "two.sided"), compute_rand_bootstrap_confidence_interval = list(), 
            compute_rand_bootstrap_two_sided_pval = list(), compute_exact_confidence_interval = list(), 
            compute_exact_two_sided_pval_for_treatment_effect = list(), compute_lik_ratio_bootstrap_confidence_interval = list(
                alpha = 0.05, B = 199, show_progress = FALSE, min_number_usable_samples = 5L, max_attempts_per_replicate = 2L), 
            compute_lik_ratio_bootstrap_two_sided_pval = list(delta = 0, B = 199, show_progress = FALSE, 
                min_number_usable_samples = 5L, max_attempts_per_replicate = 2L), compute_param_bootstrap_confidence_interval = list(
                alpha = 0.05, B = 199, show_progress = FALSE, min_number_usable_samples = 5L, max_attempts_per_replicate = 2L), 
            compute_param_bootstrap_pval = list(delta = "<required>", B = 199, show_progress = FALSE, 
                min_number_usable_samples = 5L, max_attempts_per_replicate = 2L), compute_param_bootstrap_estimate = list(
                B = 199, show_progress = FALSE, min_number_usable_samples = 5L, max_attempts_per_replicate = 2L), 
            compute_lik_ratio_bartlett_confidence_interval = list(alpha = 0.05, B = 99), compute_lik_ratio_bartlett_two_sided_pval = list(
                delta = 0, B = 99), compute_lik_ratio_bartlett_approx_confidence_interval = list(alpha = 0.05, 
                B = 99), compute_lik_ratio_bartlett_approx_two_sided_pval = list(delta = 0, B = 99), 
            compute_jackknife_std_error = list(unit = "auto"), compute_jackknife_estimate = list(unit = "auto"), 
            compute_jackknife_bias_estimate = list(unit = "auto"), compute_jackknife_wald_confidence_interval = list(
                alpha = 0.05, unit = "auto"), compute_jackknife_wald_two_sided_pval = list(delta = 0, 
                unit = "auto"), approximate_bootstrap_distribution_beta_hat_T = list(B = 501, show_progress = TRUE, 
                bootstrap_type = NULL, reimpute_missing_vals_each_resample = FALSE), approximate_bayesian_bootstrap_distribution_beta_hat_T = list(
                B = 501, show_progress = TRUE, weighting_unit_type = NULL), approximate_m_out_of_n_bootstrap_distribution_beta_hat_T = list(), 
            approximate_subsampling_distribution_beta_hat_T = list(), approximate_rand_bootstrap_distribution_beta_hat_T = list(), 
            approximate_randomization_distribution_beta_hat_T = list(r = 501, delta = 0, show_progress = TRUE, 
                permutations = NULL), approximate_jackknife_distribution_beta_hat_T = list(unit = "auto")), 
        no_effect_by_estimand = list(conditional = 0), rand_ci_types = "standard", rand_pval_has_alternative = TRUE, 
        rand_pval_has_type = TRUE, rand_pval_types = c("standard", "Zhang"), response_types = "proportion", 
        testing_types = c("wald", "score", "gradient", "lik_ratio", "lik_ratio_bartlett_approx"), wald_df_types = "class_default", 
        wald_se_types = c("class_default", "jackknife"), wald_unavailable = FALSE), InferencePropKKQuantileRegrIVWC = list(
        asymp_native = FALSE, bayesian_bootstrap_ci_types = c("percentile", "basic", "wald", "studentized", 
        "bootstrap-t", "bca"), bayesian_bootstrap_pval_types = c("percentile", "symmetric", "wald", "studentized", 
        "bootstrap-t", "bca"), bootstrap_ci_type_methods = character(0), capabilities = c("bayesian_bootstrap", 
        "kk_compound", "kk_passthrough", "kk_quantile_regr_ivwc", "quantile_randomization_ci", "randomization_ci", 
        "randomization_test", "wald"), default_procedure = "wald", default_se_procedure = "wald", delta_shift_by_estimand = list(
            conditional = TRUE), estimands = "conditional", estimate_types = "raw", has_log_rank_test = FALSE, 
        method_defaults = list(compute_wald_confidence_interval = list(alpha = 0.05), compute_wald_two_sided_pval = list(
            delta = 0), compute_asymp_confidence_interval = list(alpha = 0.05), compute_asymp_two_sided_pval = list(
            delta = 0), compute_bootstrap_confidence_interval = list(), compute_bootstrap_two_sided_pval = list(), 
            compute_bayesian_bootstrap_confidence_interval = list(alpha = 0.05, B = 501, type = NULL, 
                na.rm = TRUE, show_progress = TRUE, min_number_usable_samples = 5L, weighting_unit_type = NULL), 
            compute_bayesian_bootstrap_two_sided_pval = list(delta = 0, B = 501, type = NULL, na.rm = FALSE, 
                show_progress = TRUE, min_number_usable_samples = 5L, weighting_unit_type = NULL, min_fraction_usable_samples = 0.95, 
                alternative = "two.sided"), compute_m_out_of_n_bootstrap_confidence_interval = list(), 
            compute_m_out_of_n_bootstrap_two_sided_pval = list(), compute_subsampling_confidence_interval = list(), 
            compute_subsampling_two_sided_pval = list(), compute_subsampling_sensitivity = list(), compute_rand_confidence_interval = list(
                alpha = 0.05, r = 501, pval_epsilon = 1e-06, show_progress = TRUE, ci_search_control = NULL), 
            compute_rand_two_sided_pval = list(r = 501, delta = 0, na.rm = TRUE, show_progress = TRUE, 
                permutations = NULL, alternative = "two.sided"), compute_rand_bootstrap_confidence_interval = list(), 
            compute_rand_bootstrap_two_sided_pval = list(), compute_exact_confidence_interval = list(), 
            compute_exact_two_sided_pval_for_treatment_effect = list(), approximate_bootstrap_distribution_beta_hat_T = list(
                B = 501, show_progress = TRUE, bootstrap_type = NULL, reimpute_missing_vals_each_resample = FALSE), 
            approximate_bayesian_bootstrap_distribution_beta_hat_T = list(B = 501, show_progress = TRUE, 
                weighting_unit_type = NULL), approximate_m_out_of_n_bootstrap_distribution_beta_hat_T = list(), 
            approximate_subsampling_distribution_beta_hat_T = list(), approximate_rand_bootstrap_distribution_beta_hat_T = list(), 
            approximate_randomization_distribution_beta_hat_T = list(r = 501, delta = 0, show_progress = TRUE, 
                permutations = NULL)), no_effect_by_estimand = list(conditional = 0), rand_ci_types = "standard", 
        rand_pval_has_alternative = TRUE, rand_pval_has_type = FALSE, rand_pval_types = "standard", response_types = "proportion", 
        testing_types = "wald", wald_df_types = "class_default", wald_se_types = "class_default", wald_unavailable = FALSE), 
    InferencePropKKQuantileRegrOneLik = list(asymp_native = FALSE, bayesian_bootstrap_ci_types = c("percentile", 
    "basic", "wald", "studentized", "bootstrap-t", "bca"), bayesian_bootstrap_pval_types = c("percentile", 
    "symmetric", "wald", "studentized", "bootstrap-t", "bca"), bootstrap_ci_type_methods = character(0), 
        capabilities = c("bayesian_bootstrap", "kk_compound", "kk_passthrough", "randomization_ci", "randomization_test", 
        "wald"), default_procedure = "wald", default_se_procedure = "wald", delta_shift_by_estimand = list(
            conditional = TRUE), estimands = "conditional", estimate_types = "raw", has_log_rank_test = FALSE, 
        method_defaults = list(compute_wald_confidence_interval = list(alpha = 0.05), compute_wald_two_sided_pval = list(
            delta = 0), compute_asymp_confidence_interval = list(alpha = 0.05), compute_asymp_two_sided_pval = list(
            delta = 0), compute_bootstrap_confidence_interval = list(), compute_bootstrap_two_sided_pval = list(), 
            compute_bayesian_bootstrap_confidence_interval = list(alpha = 0.05, B = 501, type = NULL, 
                na.rm = TRUE, show_progress = TRUE, min_number_usable_samples = 5L, weighting_unit_type = NULL), 
            compute_bayesian_bootstrap_two_sided_pval = list(delta = 0, B = 501, type = NULL, na.rm = FALSE, 
                show_progress = TRUE, min_number_usable_samples = 5L, weighting_unit_type = NULL, min_fraction_usable_samples = 0.95, 
                alternative = "two.sided"), compute_m_out_of_n_bootstrap_confidence_interval = list(), 
            compute_m_out_of_n_bootstrap_two_sided_pval = list(), compute_subsampling_confidence_interval = list(), 
            compute_subsampling_two_sided_pval = list(), compute_subsampling_sensitivity = list(), compute_rand_confidence_interval = list(
                alpha = 0.05, r = 501, pval_epsilon = 0.005, show_progress = TRUE, type = NULL, ci_search_control = NULL), 
            compute_rand_two_sided_pval = list(r = 501, delta = 0, na.rm = TRUE, show_progress = TRUE, 
                permutations = NULL, alternative = "two.sided"), compute_rand_bootstrap_confidence_interval = list(), 
            compute_rand_bootstrap_two_sided_pval = list(), compute_exact_confidence_interval = list(), 
            compute_exact_two_sided_pval_for_treatment_effect = list(), approximate_bootstrap_distribution_beta_hat_T = list(
                B = 501, show_progress = TRUE, bootstrap_type = NULL, reimpute_missing_vals_each_resample = FALSE), 
            approximate_bayesian_bootstrap_distribution_beta_hat_T = list(B = 501, show_progress = TRUE, 
                weighting_unit_type = NULL), approximate_m_out_of_n_bootstrap_distribution_beta_hat_T = list(), 
            approximate_subsampling_distribution_beta_hat_T = list(), approximate_rand_bootstrap_distribution_beta_hat_T = list(), 
            approximate_randomization_distribution_beta_hat_T = list(r = 501, delta = 0, show_progress = TRUE, 
                permutations = NULL)), no_effect_by_estimand = list(conditional = 0), rand_ci_types = "standard", 
        rand_pval_has_alternative = TRUE, rand_pval_has_type = FALSE, rand_pval_types = "standard", response_types = "proportion", 
        testing_types = "wald", wald_df_types = "class_default", wald_se_types = "class_default", wald_unavailable = FALSE), 
    InferencePropQuantileRegr = list(asymp_native = FALSE, bayesian_bootstrap_ci_types = c("percentile", 
    "basic", "wald", "studentized", "bootstrap-t", "bca"), bayesian_bootstrap_pval_types = c("percentile", 
    "symmetric", "wald", "studentized", "bootstrap-t", "bca"), bootstrap_ci_type_methods = character(0), 
        bootstrap_ci_types = c("percentile", "basic", "studentized", "bootstrap-t", "symmetric-percentile-t", 
        "bca", "prepivoted", "double-bootstrap", "calibrated", "smoothed"), bootstrap_pval_types = c("percentile", 
        "symmetric", "studentized", "bootstrap-t", "bca"), capabilities = c("bayesian_bootstrap", "nonparametric_bootstrap", 
        "randomization_bootstrap", "randomization_bootstrap_ci", "randomization_ci", "randomization_test", 
        "wald"), default_procedure = "wald", default_se_procedure = "wald", delta_shift_by_estimand = list(
            conditional = TRUE), estimands = "conditional", estimate_types = "raw", has_log_rank_test = FALSE, 
        m_out_of_n_ci_types = "basic", m_out_of_n_pval_types = "centered", method_defaults = list(compute_wald_confidence_interval = list(
            alpha = 0.05), compute_wald_two_sided_pval = list(delta = 0), compute_asymp_confidence_interval = list(
            alpha = 0.05), compute_asymp_two_sided_pval = list(delta = 0), compute_bootstrap_confidence_interval = list(
            alpha = 0.05, B = 501, type = NULL, na.rm = TRUE, show_progress = TRUE, min_number_usable_samples = 5L, 
            reimpute_missing_vals_each_resample = FALSE, bootstrap_type = NULL), compute_bootstrap_two_sided_pval = list(
            delta = 0, B = 501, type = NULL, na.rm = FALSE, show_progress = TRUE, min_number_usable_samples = 5L, 
            min_fraction_usable_samples = 0.95, reimpute_missing_vals_each_resample = FALSE, alternative = "two.sided", 
            bootstrap_type = NULL), compute_bayesian_bootstrap_confidence_interval = list(alpha = 0.05, 
            B = 501, type = NULL, na.rm = TRUE, show_progress = TRUE, min_number_usable_samples = 5L, 
            weighting_unit_type = NULL), compute_bayesian_bootstrap_two_sided_pval = list(delta = 0, 
            B = 501, type = NULL, na.rm = FALSE, show_progress = TRUE, min_number_usable_samples = 5L, 
            weighting_unit_type = NULL, min_fraction_usable_samples = 0.95, alternative = "two.sided"), 
            compute_m_out_of_n_bootstrap_confidence_interval = list(alpha = 0.05, B = 501, m = NULL, 
                type = "basic", show_progress = TRUE, min_number_usable_samples = 5L, bootstrap_type = NULL, 
                scaling = "sqrt_n", min_fraction_usable_samples = 0.8, reimpute_missing_vals_each_resample = FALSE), 
            compute_m_out_of_n_bootstrap_two_sided_pval = list(delta = 0, B = 501, m = NULL, type = "centered", 
                show_progress = TRUE, min_number_usable_samples = 5L, bootstrap_type = NULL, scaling = "sqrt_n", 
                min_fraction_usable_samples = 0.8, reimpute_missing_vals_each_resample = FALSE, alternative = "two.sided"), 
            compute_subsampling_confidence_interval = list(alpha = 0.05, B = 501, b = NULL, type = "basic", 
                show_progress = TRUE, min_number_usable_samples = 5L, subsampling_type = NULL, scaling = "sqrt_n", 
                min_fraction_usable_samples = 0.8, reimpute_missing_vals_each_resample = FALSE), compute_subsampling_two_sided_pval = list(
                delta = 0, B = 501, b = NULL, type = "centered", show_progress = TRUE, min_number_usable_samples = 5L, 
                subsampling_type = NULL, scaling = "sqrt_n", min_fraction_usable_samples = 0.8, reimpute_missing_vals_each_resample = FALSE, 
                alternative = "two.sided"), compute_subsampling_sensitivity = list(B = 251, alpha = 0.05, 
                subsampling_type = NULL, scaling = "sqrt_n", show_progress = TRUE, reimpute_missing_vals_each_resample = FALSE), 
            compute_rand_confidence_interval = list(alpha = 0.05, r = 501, pval_epsilon = 0.005, show_progress = TRUE, 
                type = NULL, ci_search_control = NULL), compute_rand_two_sided_pval = list(r = 501, delta = 0, 
                na.rm = TRUE, show_progress = TRUE, permutations = NULL, alternative = "two.sided"), 
            compute_rand_bootstrap_confidence_interval = list(alpha = 0.05, B = 501, pval_epsilon = 0.005, 
                show_progress = TRUE, bootstrap_type = NULL, type = "percentile", reimpute_missing_vals_each_resample = FALSE), 
            compute_rand_bootstrap_two_sided_pval = list(B = 501, delta = 0, na.rm = TRUE, show_progress = TRUE, 
                bootstrap_type = NULL, type = "percentile", min_fraction_usable_samples = 0.95, reimpute_missing_vals_each_resample = FALSE, 
                alternative = "two.sided"), compute_exact_confidence_interval = list(), compute_exact_two_sided_pval_for_treatment_effect = list(), 
            approximate_bootstrap_distribution_beta_hat_T = list(B = 501, show_progress = TRUE, bootstrap_type = NULL, 
                reimpute_missing_vals_each_resample = FALSE), approximate_bayesian_bootstrap_distribution_beta_hat_T = list(
                B = 501, show_progress = TRUE, weighting_unit_type = NULL), approximate_m_out_of_n_bootstrap_distribution_beta_hat_T = list(
                B = 501, m = NULL, show_progress = TRUE, bootstrap_type = NULL, scaling = "sqrt_n", reimpute_missing_vals_each_resample = FALSE), 
            approximate_subsampling_distribution_beta_hat_T = list(B = 501, b = NULL, show_progress = TRUE, 
                subsampling_type = NULL, scaling = "sqrt_n", reimpute_missing_vals_each_resample = FALSE), 
            approximate_rand_bootstrap_distribution_beta_hat_T = list(B = 501, delta = 0, show_progress = TRUE, 
                bootstrap_type = NULL, reimpute_missing_vals_each_resample = FALSE), approximate_randomization_distribution_beta_hat_T = list(
                r = 501, delta = 0, show_progress = TRUE, permutations = NULL)), no_effect_by_estimand = list(
            conditional = 0), rand_bootstrap_ci_types = c("percentile", "studentized", "symmetric-percentile-t"
        ), rand_bootstrap_pval_types = c("percentile", "studentized", "symmetric-percentile-t"), rand_ci_types = "standard", 
        rand_pval_has_alternative = TRUE, rand_pval_has_type = FALSE, rand_pval_types = "standard", response_types = "proportion", 
        subsampling_ci_types = "basic", subsampling_pval_types = "centered", testing_types = "wald", 
        wald_df_types = "class_default", wald_se_types = "class_default", wald_unavailable = FALSE), 
    InferencePropZeroOneInflatedBetaRegr = list(asymp_native = FALSE, bayesian_bootstrap_ci_types = c("percentile", 
    "basic", "wald", "studentized", "bootstrap-t", "bca"), bayesian_bootstrap_pval_types = c("percentile", 
    "symmetric", "wald", "studentized", "bootstrap-t", "bca"), bootstrap_ci_type_methods = character(0), 
        bootstrap_ci_types = c("percentile", "basic", "studentized", "bootstrap-t", "symmetric-percentile-t", 
        "bca", "prepivoted", "double-bootstrap", "calibrated", "smoothed"), bootstrap_pval_types = c("percentile", 
        "symmetric", "studentized", "bootstrap-t", "bca"), capabilities = c("bartlett_approximation", 
        "bayesian_bootstrap", "jackknife", "likelihood_tests", "marginal_estimand", "nonparametric_bootstrap", 
        "parametric_likelihood_bootstrap", "randomization_bootstrap", "randomization_bootstrap_ci", "randomization_ci", 
        "randomization_test", "standard_model_cache", "wald"), default_procedure = "wald", default_se_procedure = "wald", 
        delta_shift_by_estimand = list(conditional = TRUE, marginal_mean_diff = TRUE), estimands = c("conditional", 
        "marginal_mean_diff"), estimate_types = c("raw", "param_bootstrap", "jackknife_bc"), has_log_rank_test = FALSE, 
        information = c("auto", "observed"), information_by_estimand = list(marginal_mean_diff = c("auto", 
        "observed")), jackknife_units = c("observation", "block", "cluster", "pair", "matched_set", "permuted_block", 
        "observation_within_block"), likelihood_test_variance_default = "model", likelihood_test_variances = "model", 
        m_out_of_n_ci_types = "basic", m_out_of_n_pval_types = "centered", method_defaults = list(compute_wald_confidence_interval = list(
            alpha = 0.05), compute_wald_two_sided_pval = list(delta = 0), compute_asymp_confidence_interval = list(
            alpha = 0.05), compute_asymp_two_sided_pval = list(delta = 0), compute_bootstrap_confidence_interval = list(
            alpha = 0.05, B = 501, type = NULL, na.rm = TRUE, show_progress = TRUE, min_number_usable_samples = 5L, 
            reimpute_missing_vals_each_resample = FALSE, bootstrap_type = NULL), compute_bootstrap_two_sided_pval = list(
            delta = 0, B = 501, type = NULL, na.rm = FALSE, show_progress = TRUE, min_number_usable_samples = 5L, 
            min_fraction_usable_samples = 0.95, reimpute_missing_vals_each_resample = FALSE, alternative = "two.sided", 
            bootstrap_type = NULL), compute_bayesian_bootstrap_confidence_interval = list(alpha = 0.05, 
            B = 501, type = NULL, na.rm = TRUE, show_progress = TRUE, min_number_usable_samples = 5L, 
            weighting_unit_type = NULL), compute_bayesian_bootstrap_two_sided_pval = list(delta = 0, 
            B = 501, type = NULL, na.rm = FALSE, show_progress = TRUE, min_number_usable_samples = 5L, 
            weighting_unit_type = NULL, min_fraction_usable_samples = 0.95, alternative = "two.sided"), 
            compute_m_out_of_n_bootstrap_confidence_interval = list(alpha = 0.05, B = 501, m = NULL, 
                type = "basic", show_progress = TRUE, min_number_usable_samples = 5L, bootstrap_type = NULL, 
                scaling = "sqrt_n", min_fraction_usable_samples = 0.8, reimpute_missing_vals_each_resample = FALSE), 
            compute_m_out_of_n_bootstrap_two_sided_pval = list(delta = 0, B = 501, m = NULL, type = "centered", 
                show_progress = TRUE, min_number_usable_samples = 5L, bootstrap_type = NULL, scaling = "sqrt_n", 
                min_fraction_usable_samples = 0.8, reimpute_missing_vals_each_resample = FALSE, alternative = "two.sided"), 
            compute_subsampling_confidence_interval = list(alpha = 0.05, B = 501, b = NULL, type = "basic", 
                show_progress = TRUE, min_number_usable_samples = 5L, subsampling_type = NULL, scaling = "sqrt_n", 
                min_fraction_usable_samples = 0.8, reimpute_missing_vals_each_resample = FALSE), compute_subsampling_two_sided_pval = list(
                delta = 0, B = 501, b = NULL, type = "centered", show_progress = TRUE, min_number_usable_samples = 5L, 
                subsampling_type = NULL, scaling = "sqrt_n", min_fraction_usable_samples = 0.8, reimpute_missing_vals_each_resample = FALSE, 
                alternative = "two.sided"), compute_subsampling_sensitivity = list(B = 251, alpha = 0.05, 
                subsampling_type = NULL, scaling = "sqrt_n", show_progress = TRUE, reimpute_missing_vals_each_resample = FALSE), 
            compute_rand_confidence_interval = list(alpha = 0.05, r = 501, pval_epsilon = 0.005, show_progress = TRUE, 
                type = NULL, ci_search_control = NULL), compute_rand_two_sided_pval = list(r = 501, delta = 0, 
                na.rm = TRUE, show_progress = TRUE, permutations = NULL, alternative = "two.sided"), 
            compute_rand_bootstrap_confidence_interval = list(alpha = 0.05, B = 501, pval_epsilon = 0.005, 
                show_progress = TRUE, bootstrap_type = NULL, type = "percentile", reimpute_missing_vals_each_resample = FALSE), 
            compute_rand_bootstrap_two_sided_pval = list(B = 501, delta = 0, na.rm = TRUE, show_progress = TRUE, 
                bootstrap_type = NULL, type = "percentile", min_fraction_usable_samples = 0.95, reimpute_missing_vals_each_resample = FALSE, 
                alternative = "two.sided"), compute_exact_confidence_interval = list(), compute_exact_two_sided_pval_for_treatment_effect = list(), 
            compute_lik_ratio_bootstrap_confidence_interval = list(alpha = 0.05, B = 199, show_progress = FALSE, 
                min_number_usable_samples = 5L, max_attempts_per_replicate = 2L), compute_lik_ratio_bootstrap_two_sided_pval = list(
                delta = 0, B = 199, show_progress = FALSE, min_number_usable_samples = 5L, max_attempts_per_replicate = 2L), 
            compute_param_bootstrap_confidence_interval = list(alpha = 0.05, B = 199, show_progress = FALSE, 
                min_number_usable_samples = 5L, max_attempts_per_replicate = 2L), compute_param_bootstrap_pval = list(
                delta = "<required>", B = 199, show_progress = FALSE, min_number_usable_samples = 5L, 
                max_attempts_per_replicate = 2L), compute_param_bootstrap_estimate = list(B = 199, show_progress = FALSE, 
                min_number_usable_samples = 5L, max_attempts_per_replicate = 2L), compute_lik_ratio_bartlett_confidence_interval = list(
                alpha = 0.05, B = 99), compute_lik_ratio_bartlett_two_sided_pval = list(delta = 0, B = 99), 
            compute_lik_ratio_bartlett_approx_confidence_interval = list(alpha = 0.05, B = 99), compute_lik_ratio_bartlett_approx_two_sided_pval = list(
                delta = 0, B = 99), compute_jackknife_std_error = list(unit = "auto"), compute_jackknife_estimate = list(
                unit = "auto"), compute_jackknife_bias_estimate = list(unit = "auto"), compute_jackknife_wald_confidence_interval = list(
                alpha = 0.05, unit = "auto"), compute_jackknife_wald_two_sided_pval = list(delta = 0, 
                unit = "auto"), approximate_bootstrap_distribution_beta_hat_T = list(B = 501, show_progress = TRUE, 
                bootstrap_type = NULL, reimpute_missing_vals_each_resample = FALSE), approximate_bayesian_bootstrap_distribution_beta_hat_T = list(
                B = 501, show_progress = TRUE, weighting_unit_type = NULL), approximate_m_out_of_n_bootstrap_distribution_beta_hat_T = list(
                B = 501, m = NULL, show_progress = TRUE, bootstrap_type = NULL, scaling = "sqrt_n", reimpute_missing_vals_each_resample = FALSE), 
            approximate_subsampling_distribution_beta_hat_T = list(B = 501, b = NULL, show_progress = TRUE, 
                subsampling_type = NULL, scaling = "sqrt_n", reimpute_missing_vals_each_resample = FALSE), 
            approximate_rand_bootstrap_distribution_beta_hat_T = list(B = 501, delta = 0, show_progress = TRUE, 
                bootstrap_type = NULL, reimpute_missing_vals_each_resample = FALSE), approximate_randomization_distribution_beta_hat_T = list(
                r = 501, delta = 0, show_progress = TRUE, permutations = NULL), approximate_jackknife_distribution_beta_hat_T = list(
                unit = "auto")), no_effect_by_estimand = list(conditional = 0, marginal_mean_diff = 0), 
        rand_bootstrap_ci_types = c("percentile", "studentized", "symmetric-percentile-t"), rand_bootstrap_pval_types = c("percentile", 
        "studentized", "symmetric-percentile-t"), rand_ci_types = "standard", rand_pval_has_alternative = TRUE, 
        rand_pval_has_type = FALSE, rand_pval_types = "standard", response_types = "proportion", subsampling_ci_types = "basic", 
        subsampling_pval_types = "centered", testing_types = c("wald", "score", "gradient", "lik_ratio", 
        "lik_ratio_bartlett_approx"), testing_types_by_estimand = list(marginal_mean_diff = "wald"), 
        wald_df_types = "class_default", wald_se_types = c("class_default", "jackknife"), wald_unavailable = FALSE), 
    InferenceRandCustom = list(asymp_native = FALSE, bootstrap_ci_type_methods = character(0), capabilities = c("randomization_ci", 
    "randomization_test"), default_procedure = "randomization", default_se_procedure = NA_character_, 
        delta_shift_by_estimand = list(conditional = TRUE), estimands = "conditional", estimate_types = "raw", 
        has_log_rank_test = FALSE, method_defaults = list(compute_asymp_confidence_interval = list(alpha = 0.05), 
            compute_asymp_two_sided_pval = list(delta = 0), compute_rand_confidence_interval = list(alpha = 0.05, 
                r = 501, pval_epsilon = 0.005, show_progress = TRUE, type = NULL, ci_search_control = NULL), 
            compute_rand_two_sided_pval = list(r = 501, delta = 0, na.rm = TRUE, show_progress = TRUE, 
                permutations = NULL, type = NULL, alternative = "two.sided"), compute_exact_confidence_interval = list(), 
            compute_exact_two_sided_pval_for_treatment_effect = list(), approximate_randomization_distribution_beta_hat_T = list(
                r = 501, delta = 0, show_progress = TRUE, permutations = NULL)), no_effect_by_estimand = list(
            conditional = 0), rand_ci_types = "standard", rand_pval_has_alternative = TRUE, rand_pval_has_type = TRUE, 
        rand_pval_types = c("standard", "Zhang"), response_types = "continuous", wald_df_types = "class_default", 
        wald_se_types = "class_default", wald_unavailable = FALSE), InferenceSurvivalCoxPHRegr = list(
        asymp_native = FALSE, bayesian_bootstrap_ci_types = c("percentile", "basic", "wald", "studentized", 
        "bootstrap-t", "bca"), bayesian_bootstrap_pval_types = c("percentile", "symmetric", "wald", "studentized", 
        "bootstrap-t", "bca"), bootstrap_ci_type_methods = character(0), bootstrap_ci_types = c("percentile", 
        "basic", "studentized", "bootstrap-t", "symmetric-percentile-t", "bca", "prepivoted", "double-bootstrap", 
        "calibrated", "smoothed"), bootstrap_pval_types = c("percentile", "symmetric", "studentized", 
        "bootstrap-t", "bca"), capabilities = c("bayesian_bootstrap", "jackknife", "likelihood_tests", 
        "nonparametric_bootstrap", "parametric_likelihood_bootstrap", "randomization_bootstrap", "randomization_bootstrap_ci", 
        "randomization_test", "standard_model_cache", "wald"), default_procedure = "wald", default_se_procedure = "wald", 
        delta_shift_by_estimand = list(conditional = TRUE), estimands = "conditional", estimate_types = c("raw", 
        "param_bootstrap", "jackknife_bc"), has_log_rank_test = FALSE, information = c("auto", "observed"
        ), jackknife_units = c("observation", "block", "cluster", "pair", "matched_set", "permuted_block", 
        "observation_within_block"), likelihood_test_variance_default = "model", likelihood_test_variances = "model", 
        m_out_of_n_ci_types = "basic", m_out_of_n_pval_types = "centered", method_defaults = list(compute_wald_confidence_interval = list(
            alpha = 0.05), compute_wald_two_sided_pval = list(delta = 0), compute_asymp_confidence_interval = list(
            alpha = 0.05), compute_asymp_two_sided_pval = list(delta = 0), compute_bootstrap_confidence_interval = list(
            alpha = 0.05, B = 501, type = NULL, na.rm = TRUE, show_progress = TRUE, min_number_usable_samples = 5L, 
            reimpute_missing_vals_each_resample = FALSE, bootstrap_type = NULL), compute_bootstrap_two_sided_pval = list(
            delta = 0, B = 501, type = NULL, na.rm = FALSE, show_progress = TRUE, min_number_usable_samples = 5L, 
            min_fraction_usable_samples = 0.95, reimpute_missing_vals_each_resample = FALSE, alternative = "two.sided", 
            bootstrap_type = NULL), compute_bayesian_bootstrap_confidence_interval = list(alpha = 0.05, 
            B = 501, type = NULL, na.rm = TRUE, show_progress = TRUE, min_number_usable_samples = 5L, 
            weighting_unit_type = NULL), compute_bayesian_bootstrap_two_sided_pval = list(delta = 0, 
            B = 501, type = NULL, na.rm = FALSE, show_progress = TRUE, min_number_usable_samples = 5L, 
            weighting_unit_type = NULL, min_fraction_usable_samples = 0.95, alternative = "two.sided"), 
            compute_m_out_of_n_bootstrap_confidence_interval = list(alpha = 0.05, B = 501, m = NULL, 
                type = "basic", show_progress = TRUE, min_number_usable_samples = 5L, bootstrap_type = NULL, 
                scaling = "sqrt_n", min_fraction_usable_samples = 0.8, reimpute_missing_vals_each_resample = FALSE), 
            compute_m_out_of_n_bootstrap_two_sided_pval = list(delta = 0, B = 501, m = NULL, type = "centered", 
                show_progress = TRUE, min_number_usable_samples = 5L, bootstrap_type = NULL, scaling = "sqrt_n", 
                min_fraction_usable_samples = 0.8, reimpute_missing_vals_each_resample = FALSE, alternative = "two.sided"), 
            compute_subsampling_confidence_interval = list(alpha = 0.05, B = 501, b = NULL, type = "basic", 
                show_progress = TRUE, min_number_usable_samples = 5L, subsampling_type = NULL, scaling = "sqrt_n", 
                min_fraction_usable_samples = 0.8, reimpute_missing_vals_each_resample = FALSE), compute_subsampling_two_sided_pval = list(
                delta = 0, B = 501, b = NULL, type = "centered", show_progress = TRUE, min_number_usable_samples = 5L, 
                subsampling_type = NULL, scaling = "sqrt_n", min_fraction_usable_samples = 0.8, reimpute_missing_vals_each_resample = FALSE, 
                alternative = "two.sided"), compute_subsampling_sensitivity = list(B = 251, alpha = 0.05, 
                subsampling_type = NULL, scaling = "sqrt_n", show_progress = TRUE, reimpute_missing_vals_each_resample = FALSE), 
            compute_rand_confidence_interval = list(alpha = 0.05, r = 501, pval_epsilon = 0.005, show_progress = TRUE, 
                type = NULL, ci_search_control = NULL), compute_rand_two_sided_pval = list(r = 501, delta = 0, 
                na.rm = TRUE, show_progress = TRUE, permutations = NULL, alternative = "two.sided"), 
            compute_rand_bootstrap_confidence_interval = list(alpha = 0.05, B = 501, pval_epsilon = 0.005, 
                show_progress = TRUE, bootstrap_type = NULL, type = "percentile", reimpute_missing_vals_each_resample = FALSE), 
            compute_rand_bootstrap_two_sided_pval = list(B = 501, delta = 0, na.rm = TRUE, show_progress = TRUE, 
                bootstrap_type = NULL, type = "percentile", min_fraction_usable_samples = 0.95, reimpute_missing_vals_each_resample = FALSE, 
                alternative = "two.sided"), compute_exact_confidence_interval = list(), compute_exact_two_sided_pval_for_treatment_effect = list(), 
            compute_lik_ratio_bootstrap_confidence_interval = list(alpha = 0.05, B = 199, show_progress = FALSE, 
                min_number_usable_samples = 5L, max_attempts_per_replicate = 2L), compute_lik_ratio_bootstrap_two_sided_pval = list(
                delta = 0, B = 199, show_progress = FALSE, min_number_usable_samples = 5L, max_attempts_per_replicate = 2L), 
            compute_param_bootstrap_confidence_interval = list(alpha = 0.05, B = 199, show_progress = FALSE, 
                min_number_usable_samples = 5L, max_attempts_per_replicate = 2L), compute_param_bootstrap_pval = list(
                delta = "<required>", B = 199, show_progress = FALSE, min_number_usable_samples = 5L, 
                max_attempts_per_replicate = 2L), compute_param_bootstrap_estimate = list(B = 199, show_progress = FALSE, 
                min_number_usable_samples = 5L, max_attempts_per_replicate = 2L), compute_lik_ratio_bartlett_confidence_interval = list(
                alpha = 0.05, B = 99), compute_lik_ratio_bartlett_two_sided_pval = list(delta = 0, B = 99), 
            compute_lik_ratio_bartlett_approx_confidence_interval = list(alpha = 0.05, B = 99), compute_lik_ratio_bartlett_approx_two_sided_pval = list(
                delta = 0, B = 99), compute_jackknife_std_error = list(unit = "auto"), compute_jackknife_estimate = list(
                unit = "auto"), compute_jackknife_bias_estimate = list(unit = "auto"), compute_jackknife_wald_confidence_interval = list(
                alpha = 0.05, unit = "auto"), compute_jackknife_wald_two_sided_pval = list(delta = 0, 
                unit = "auto"), approximate_bootstrap_distribution_beta_hat_T = list(B = 501, show_progress = TRUE, 
                bootstrap_type = NULL, reimpute_missing_vals_each_resample = FALSE), approximate_bayesian_bootstrap_distribution_beta_hat_T = list(
                B = 501, show_progress = TRUE, weighting_unit_type = NULL), approximate_m_out_of_n_bootstrap_distribution_beta_hat_T = list(
                B = 501, m = NULL, show_progress = TRUE, bootstrap_type = NULL, scaling = "sqrt_n", reimpute_missing_vals_each_resample = FALSE), 
            approximate_subsampling_distribution_beta_hat_T = list(B = 501, b = NULL, show_progress = TRUE, 
                subsampling_type = NULL, scaling = "sqrt_n", reimpute_missing_vals_each_resample = FALSE), 
            approximate_rand_bootstrap_distribution_beta_hat_T = list(B = 501, delta = 0, show_progress = TRUE, 
                bootstrap_type = NULL, reimpute_missing_vals_each_resample = FALSE), approximate_randomization_distribution_beta_hat_T = list(
                r = 501, delta = 0, show_progress = TRUE, permutations = NULL), approximate_jackknife_distribution_beta_hat_T = list(
                unit = "auto")), no_effect_by_estimand = list(conditional = 0), rand_bootstrap_ci_types = c("percentile", 
        "studentized", "symmetric-percentile-t", "smoothed"), rand_bootstrap_pval_types = c("percentile", 
        "studentized", "symmetric-percentile-t", "smoothed"), rand_ci_types = "standard", rand_pval_has_alternative = TRUE, 
        rand_pval_has_type = FALSE, rand_pval_types = "standard", response_types = "survival", subsampling_ci_types = "basic", 
        subsampling_pval_types = "centered", testing_types = c("wald", "score", "gradient", "lik_ratio"
        ), wald_df_types = "class_default", wald_se_types = c("class_default", "jackknife"), wald_unavailable = FALSE), 
    InferenceSurvivalDepCensTransformRegr = list(asymp_native = FALSE, bayesian_bootstrap_ci_types = c("percentile", 
    "basic", "wald", "studentized", "bootstrap-t", "bca"), bayesian_bootstrap_pval_types = c("percentile", 
    "symmetric", "wald", "studentized", "bootstrap-t", "bca"), bootstrap_ci_type_methods = c("studentized", 
    "bca", "basic"), bootstrap_ci_types = c("percentile", "basic", "studentized", "bootstrap-t", "symmetric-percentile-t", 
    "bca", "prepivoted", "double-bootstrap", "calibrated", "smoothed"), bootstrap_pval_types = c("percentile", 
    "symmetric", "studentized", "bootstrap-t", "bca"), capabilities = c("bartlett_approximation", "likelihood_tests", 
    "nonparametric_bootstrap", "parametric_likelihood_bootstrap", "randomization_bootstrap", "randomization_bootstrap_ci", 
    "standard_model_cache", "wald"), default_procedure = "wald", default_se_procedure = "wald", delta_shift_by_estimand = list(
        conditional = TRUE), estimands = "conditional", estimate_types = c("raw", "param_bootstrap"), 
        has_log_rank_test = FALSE, information = c("auto", "observed"), likelihood_test_variance_default = "model", 
        likelihood_test_variances = "model", m_out_of_n_ci_types = "basic", m_out_of_n_pval_types = "centered", 
        method_defaults = list(compute_wald_confidence_interval = list(alpha = 0.05), compute_wald_two_sided_pval = list(
            delta = 0), compute_asymp_confidence_interval = list(alpha = 0.05), compute_asymp_two_sided_pval = list(
            delta = 0), compute_bootstrap_confidence_interval = list(alpha = 0.05, B = 501, min_number_usable_samples = 10, 
            show_progress = TRUE, na.rm = TRUE, type = NULL, reimpute_missing_vals_each_resample = FALSE, 
            bootstrap_type = NULL), compute_bootstrap_two_sided_pval = list(delta = 0, B = 501, type = NULL, 
            na.rm = FALSE, show_progress = TRUE, min_number_usable_samples = 5L, min_fraction_usable_samples = 0.95, 
            reimpute_missing_vals_each_resample = FALSE, alternative = "two.sided", bootstrap_type = NULL), 
            compute_bayesian_bootstrap_confidence_interval = list(alpha = 0.05, B = 501, type = NULL, 
                na.rm = TRUE, show_progress = TRUE, min_number_usable_samples = 5L, weighting_unit_type = NULL), 
            compute_bayesian_bootstrap_two_sided_pval = list(delta = 0, B = 501, type = NULL, na.rm = FALSE, 
                show_progress = TRUE, min_number_usable_samples = 5L, weighting_unit_type = NULL, min_fraction_usable_samples = 0.95), 
            compute_m_out_of_n_bootstrap_confidence_interval = list(alpha = 0.05, B = 501, m = NULL, 
                type = "basic", show_progress = TRUE, min_number_usable_samples = 5L, bootstrap_type = NULL, 
                scaling = "sqrt_n", min_fraction_usable_samples = 0.8, reimpute_missing_vals_each_resample = FALSE), 
            compute_m_out_of_n_bootstrap_two_sided_pval = list(delta = 0, B = 501, m = NULL, type = "centered", 
                show_progress = TRUE, min_number_usable_samples = 5L, bootstrap_type = NULL, scaling = "sqrt_n", 
                min_fraction_usable_samples = 0.8, reimpute_missing_vals_each_resample = FALSE, alternative = "two.sided"), 
            compute_subsampling_confidence_interval = list(alpha = 0.05, B = 501, b = NULL, type = "basic", 
                show_progress = TRUE, min_number_usable_samples = 5L, subsampling_type = NULL, scaling = "sqrt_n", 
                min_fraction_usable_samples = 0.8, reimpute_missing_vals_each_resample = FALSE), compute_subsampling_two_sided_pval = list(
                delta = 0, B = 501, b = NULL, type = "centered", show_progress = TRUE, min_number_usable_samples = 5L, 
                subsampling_type = NULL, scaling = "sqrt_n", min_fraction_usable_samples = 0.8, reimpute_missing_vals_each_resample = FALSE, 
                alternative = "two.sided"), compute_subsampling_sensitivity = list(B = 251, alpha = 0.05, 
                subsampling_type = NULL, scaling = "sqrt_n", show_progress = TRUE, reimpute_missing_vals_each_resample = FALSE), 
            compute_rand_confidence_interval = list(alpha = 0.05, r = 501, pval_epsilon = 0.005, show_progress = TRUE, 
                ci_search_control = NULL), compute_rand_two_sided_pval = list(r = 501, delta = 0, na.rm = TRUE, 
                show_progress = TRUE, permutations = NULL, alternative = "two.sided"), compute_rand_bootstrap_confidence_interval = list(
                alpha = 0.05, B = 501, pval_epsilon = 0.005, show_progress = TRUE, bootstrap_type = NULL, 
                type = "percentile", reimpute_missing_vals_each_resample = FALSE), compute_rand_bootstrap_two_sided_pval = list(
                B = 501, delta = 0, na.rm = TRUE, show_progress = TRUE, bootstrap_type = NULL, type = "percentile", 
                min_fraction_usable_samples = 0.95, reimpute_missing_vals_each_resample = FALSE, alternative = "two.sided"), 
            compute_exact_confidence_interval = list(), compute_exact_two_sided_pval_for_treatment_effect = list(), 
            compute_lik_ratio_bootstrap_confidence_interval = list(alpha = 0.05, B = 199, show_progress = FALSE, 
                min_number_usable_samples = 5L, max_attempts_per_replicate = 2L), compute_lik_ratio_bootstrap_two_sided_pval = list(
                delta = 0, B = 199, show_progress = FALSE, min_number_usable_samples = 5L, max_attempts_per_replicate = 2L), 
            compute_param_bootstrap_confidence_interval = list(alpha = 0.05, B = 199, show_progress = FALSE, 
                min_number_usable_samples = 5L, max_attempts_per_replicate = 2L), compute_param_bootstrap_pval = list(
                delta = "<required>", B = 199, show_progress = FALSE, min_number_usable_samples = 5L, 
                max_attempts_per_replicate = 2L), compute_param_bootstrap_estimate = list(B = 199, show_progress = FALSE, 
                min_number_usable_samples = 5L, max_attempts_per_replicate = 2L), compute_lik_ratio_bartlett_confidence_interval = list(
                alpha = 0.05, B = 99), compute_lik_ratio_bartlett_two_sided_pval = list(delta = 0, B = 99), 
            compute_lik_ratio_bartlett_approx_confidence_interval = list(alpha = 0.05, B = 99), compute_lik_ratio_bartlett_approx_two_sided_pval = list(
                delta = 0, B = 99), compute_jackknife_std_error = list(unit = "auto"), compute_jackknife_estimate = list(
                unit = "auto"), compute_jackknife_bias_estimate = list(unit = "auto"), compute_jackknife_wald_confidence_interval = list(
                alpha = 0.05, unit = "auto"), compute_jackknife_wald_two_sided_pval = list(delta = 0, 
                unit = "auto"), approximate_bootstrap_distribution_beta_hat_T = list(B = 501, show_progress = TRUE, 
                bootstrap_type = NULL, reimpute_missing_vals_each_resample = FALSE), approximate_bayesian_bootstrap_distribution_beta_hat_T = list(
                B = 501, show_progress = TRUE, weighting_unit_type = NULL), approximate_m_out_of_n_bootstrap_distribution_beta_hat_T = list(
                B = 501, m = NULL, show_progress = TRUE, bootstrap_type = NULL, scaling = "sqrt_n", reimpute_missing_vals_each_resample = FALSE), 
            approximate_subsampling_distribution_beta_hat_T = list(B = 501, b = NULL, show_progress = TRUE, 
                subsampling_type = NULL, scaling = "sqrt_n", reimpute_missing_vals_each_resample = FALSE), 
            approximate_rand_bootstrap_distribution_beta_hat_T = list(B = 501, delta = 0, show_progress = TRUE, 
                bootstrap_type = NULL, reimpute_missing_vals_each_resample = FALSE), approximate_randomization_distribution_beta_hat_T = list(
                r = 501, delta = 0, show_progress = TRUE, permutations = NULL), approximate_jackknife_distribution_beta_hat_T = list(
                unit = "auto")), no_effect_by_estimand = list(conditional = 0), rand_bootstrap_ci_types = c("percentile", 
        "studentized", "symmetric-percentile-t", "smoothed"), rand_bootstrap_pval_types = c("percentile", 
        "studentized", "symmetric-percentile-t", "smoothed"), rand_ci_types = "standard", rand_pval_has_alternative = TRUE, 
        rand_pval_has_type = FALSE, rand_pval_types = "standard", response_types = "survival", subsampling_ci_types = "basic", 
        subsampling_pval_types = "centered", testing_types = c("wald", "score", "gradient", "lik_ratio", 
        "lik_ratio_bartlett_approx"), wald_df_types = "class_default", wald_se_types = "class_default", 
        wald_unavailable = FALSE), InferenceSurvivalGehanWilcox = list(asymp_native = TRUE, bayesian_bootstrap_ci_types = c("percentile", 
    "basic", "wald", "studentized", "bootstrap-t", "bca"), bayesian_bootstrap_pval_types = c("percentile", 
    "symmetric", "wald", "studentized", "bootstrap-t", "bca"), bootstrap_ci_type_methods = character(0), 
        bootstrap_ci_types = c("percentile", "basic", "studentized", "bootstrap-t", "symmetric-percentile-t", 
        "bca", "prepivoted", "double-bootstrap", "calibrated", "smoothed"), bootstrap_pval_types = c("percentile", 
        "symmetric", "studentized", "bootstrap-t", "bca"), capabilities = c("bayesian_bootstrap", "jackknife", 
        "nonparametric_bootstrap", "randomization_bootstrap", "randomization_bootstrap_ci", "randomization_test", 
        "wald"), default_procedure = "asymp:native", default_se_procedure = "wald", delta_shift_by_estimand = list(
            conditional = TRUE), estimands = "conditional", estimate_types = c("raw", "jackknife_bc"), 
        has_log_rank_test = FALSE, jackknife_units = c("observation", "block", "cluster", "pair", "matched_set", 
        "permuted_block", "observation_within_block"), m_out_of_n_ci_types = "basic", m_out_of_n_pval_types = "centered", 
        method_defaults = list(compute_wald_confidence_interval = list(alpha = 0.05), compute_wald_two_sided_pval = list(
            delta = 0), compute_asymp_confidence_interval = list(alpha = 0.05), compute_asymp_two_sided_pval = list(
            delta = 0), compute_bootstrap_confidence_interval = list(alpha = 0.05, B = 501, type = NULL, 
            na.rm = TRUE, show_progress = TRUE, min_number_usable_samples = 5L, reimpute_missing_vals_each_resample = FALSE, 
            bootstrap_type = NULL), compute_bootstrap_two_sided_pval = list(delta = 0, B = 501, type = NULL, 
            na.rm = FALSE, show_progress = TRUE, min_number_usable_samples = 5L, min_fraction_usable_samples = 0.95, 
            reimpute_missing_vals_each_resample = FALSE, alternative = "two.sided", bootstrap_type = NULL), 
            compute_bayesian_bootstrap_confidence_interval = list(alpha = 0.05, B = 501, type = NULL, 
                na.rm = TRUE, show_progress = TRUE, min_number_usable_samples = 5L, weighting_unit_type = NULL), 
            compute_bayesian_bootstrap_two_sided_pval = list(delta = 0, B = 501, type = NULL, na.rm = FALSE, 
                show_progress = TRUE, min_number_usable_samples = 5L, weighting_unit_type = NULL, min_fraction_usable_samples = 0.95, 
                alternative = "two.sided"), compute_m_out_of_n_bootstrap_confidence_interval = list(alpha = 0.05, 
                B = 501, m = NULL, type = "basic", show_progress = TRUE, min_number_usable_samples = 5L, 
                bootstrap_type = NULL, scaling = "sqrt_n", min_fraction_usable_samples = 0.8, reimpute_missing_vals_each_resample = FALSE), 
            compute_m_out_of_n_bootstrap_two_sided_pval = list(delta = 0, B = 501, m = NULL, type = "centered", 
                show_progress = TRUE, min_number_usable_samples = 5L, bootstrap_type = NULL, scaling = "sqrt_n", 
                min_fraction_usable_samples = 0.8, reimpute_missing_vals_each_resample = FALSE, alternative = "two.sided"), 
            compute_subsampling_confidence_interval = list(alpha = 0.05, B = 501, b = NULL, type = "basic", 
                show_progress = TRUE, min_number_usable_samples = 5L, subsampling_type = NULL, scaling = "sqrt_n", 
                min_fraction_usable_samples = 0.8, reimpute_missing_vals_each_resample = FALSE), compute_subsampling_two_sided_pval = list(
                delta = 0, B = 501, b = NULL, type = "centered", show_progress = TRUE, min_number_usable_samples = 5L, 
                subsampling_type = NULL, scaling = "sqrt_n", min_fraction_usable_samples = 0.8, reimpute_missing_vals_each_resample = FALSE, 
                alternative = "two.sided"), compute_subsampling_sensitivity = list(B = 251, alpha = 0.05, 
                subsampling_type = NULL, scaling = "sqrt_n", show_progress = TRUE, reimpute_missing_vals_each_resample = FALSE), 
            compute_rand_confidence_interval = list(alpha = 0.05, r = 501, pval_epsilon = 0.005, show_progress = TRUE, 
                ci_search_control = NULL), compute_rand_two_sided_pval = list(r = 501, delta = 0, na.rm = TRUE, 
                show_progress = TRUE, permutations = NULL, alternative = "two.sided"), compute_rand_bootstrap_confidence_interval = list(
                alpha = 0.05, B = 501, pval_epsilon = 0.005, show_progress = TRUE, bootstrap_type = NULL, 
                type = "percentile", reimpute_missing_vals_each_resample = FALSE), compute_rand_bootstrap_two_sided_pval = list(
                B = 501, delta = 0, na.rm = TRUE, show_progress = TRUE, bootstrap_type = NULL, type = "percentile", 
                min_fraction_usable_samples = 0.95, reimpute_missing_vals_each_resample = FALSE, alternative = "two.sided"), 
            compute_exact_confidence_interval = list(), compute_exact_two_sided_pval_for_treatment_effect = list(), 
            compute_jackknife_std_error = list(unit = "auto"), compute_jackknife_estimate = list(unit = "auto"), 
            compute_jackknife_bias_estimate = list(unit = "auto"), compute_jackknife_wald_confidence_interval = list(
                alpha = 0.05, unit = "auto"), compute_jackknife_wald_two_sided_pval = list(delta = 0, 
                unit = "auto"), approximate_bootstrap_distribution_beta_hat_T = list(B = 501, show_progress = TRUE, 
                bootstrap_type = NULL, reimpute_missing_vals_each_resample = FALSE), approximate_bayesian_bootstrap_distribution_beta_hat_T = list(
                B = 501, show_progress = TRUE, weighting_unit_type = NULL), approximate_m_out_of_n_bootstrap_distribution_beta_hat_T = list(
                B = 501, m = NULL, show_progress = TRUE, bootstrap_type = NULL, scaling = "sqrt_n", reimpute_missing_vals_each_resample = FALSE), 
            approximate_subsampling_distribution_beta_hat_T = list(B = 501, b = NULL, show_progress = TRUE, 
                subsampling_type = NULL, scaling = "sqrt_n", reimpute_missing_vals_each_resample = FALSE), 
            approximate_rand_bootstrap_distribution_beta_hat_T = list(B = 501, delta = 0, show_progress = TRUE, 
                bootstrap_type = NULL, reimpute_missing_vals_each_resample = FALSE), approximate_randomization_distribution_beta_hat_T = list(
                r = 501, delta = 0, show_progress = TRUE, permutations = NULL), approximate_jackknife_distribution_beta_hat_T = list(
                unit = "auto")), no_effect_by_estimand = list(conditional = 0), rand_bootstrap_ci_types = c("percentile", 
        "studentized", "symmetric-percentile-t", "smoothed"), rand_bootstrap_pval_types = c("percentile", 
        "studentized", "symmetric-percentile-t", "smoothed"), rand_ci_types = "standard", rand_pval_has_alternative = TRUE, 
        rand_pval_has_type = FALSE, rand_pval_types = "standard", response_types = "survival", subsampling_ci_types = "basic", 
        subsampling_pval_types = "centered", testing_types = "wald", wald_df_types = "class_default", 
        wald_se_types = c("class_default", "jackknife"), wald_unavailable = FALSE), InferenceSurvivalGLMMWeibullFrailtyLoggammaIVWC = list(
        asymp_native = FALSE, bayesian_bootstrap_ci_types = c("percentile", "basic", "wald", "studentized", 
        "bootstrap-t", "bca"), bayesian_bootstrap_pval_types = c("percentile", "symmetric", "wald", "studentized", 
        "bootstrap-t", "bca"), bootstrap_ci_type_methods = character(0), capabilities = c("jackknife", 
        "kk_compound", "kk_passthrough", "randomization_ci", "randomization_test", "wald"), default_procedure = "wald", 
        default_se_procedure = "wald", delta_shift_by_estimand = list(conditional = TRUE), estimands = "conditional", 
        estimate_types = c("raw", "jackknife_bc"), has_log_rank_test = FALSE, jackknife_units = c("observation", 
        "block", "cluster", "pair", "matched_set", "permuted_block", "observation_within_block"), method_defaults = list(
            compute_wald_confidence_interval = list(alpha = 0.05), compute_wald_two_sided_pval = list(
                delta = 0), compute_asymp_confidence_interval = list(alpha = 0.05), compute_asymp_two_sided_pval = list(
                delta = 0), compute_bootstrap_confidence_interval = list(), compute_bootstrap_two_sided_pval = list(), 
            compute_bayesian_bootstrap_confidence_interval = list(alpha = 0.05, B = 501, type = NULL, 
                na.rm = TRUE, show_progress = TRUE, min_number_usable_samples = 5L, weighting_unit_type = NULL), 
            compute_bayesian_bootstrap_two_sided_pval = list(delta = 0, B = 501, type = NULL, na.rm = FALSE, 
                show_progress = TRUE, min_number_usable_samples = 5L, weighting_unit_type = NULL, min_fraction_usable_samples = 0.95, 
                alternative = "two.sided"), compute_m_out_of_n_bootstrap_confidence_interval = list(), 
            compute_m_out_of_n_bootstrap_two_sided_pval = list(), compute_subsampling_confidence_interval = list(), 
            compute_subsampling_two_sided_pval = list(), compute_subsampling_sensitivity = list(), compute_rand_confidence_interval = list(
                alpha = 0.05, r = 501, pval_epsilon = 0.005, show_progress = TRUE, type = NULL, ci_search_control = NULL), 
            compute_rand_two_sided_pval = list(r = 501, delta = 0, na.rm = TRUE, show_progress = TRUE, 
                permutations = NULL, alternative = "two.sided"), compute_rand_bootstrap_confidence_interval = list(), 
            compute_rand_bootstrap_two_sided_pval = list(), compute_exact_confidence_interval = list(), 
            compute_exact_two_sided_pval_for_treatment_effect = list(), compute_jackknife_std_error = list(
                unit = "auto"), compute_jackknife_estimate = list(unit = "auto"), compute_jackknife_bias_estimate = list(
                unit = "auto"), compute_jackknife_wald_confidence_interval = list(alpha = 0.05, unit = "auto"), 
            compute_jackknife_wald_two_sided_pval = list(delta = 0, unit = "auto"), approximate_bootstrap_distribution_beta_hat_T = list(
                B = 501, show_progress = TRUE, bootstrap_type = NULL, reimpute_missing_vals_each_resample = FALSE), 
            approximate_bayesian_bootstrap_distribution_beta_hat_T = list(B = 501, show_progress = TRUE, 
                weighting_unit_type = NULL), approximate_m_out_of_n_bootstrap_distribution_beta_hat_T = list(), 
            approximate_subsampling_distribution_beta_hat_T = list(), approximate_rand_bootstrap_distribution_beta_hat_T = list(), 
            approximate_randomization_distribution_beta_hat_T = list(r = 501, delta = 0, show_progress = TRUE, 
                permutations = NULL), approximate_jackknife_distribution_beta_hat_T = list(unit = "auto")), 
        no_effect_by_estimand = list(conditional = 0), rand_ci_types = "standard", rand_pval_has_alternative = TRUE, 
        rand_pval_has_type = FALSE, rand_pval_types = "standard", response_types = "survival", testing_types = "wald", 
        wald_df_types = "class_default", wald_se_types = c("class_default", "jackknife"), wald_unavailable = FALSE), 
    InferenceSurvivalGLMMWeibullFrailtyLoggammaOneLik = list(asymp_native = FALSE, bayesian_bootstrap_ci_types = c("percentile", 
    "basic", "wald", "studentized", "bootstrap-t", "bca"), bayesian_bootstrap_pval_types = c("percentile", 
    "symmetric", "wald", "studentized", "bootstrap-t", "bca"), bootstrap_ci_type_methods = character(0), 
        capabilities = c("bartlett_approximation", "jackknife", "kk_passthrough", "likelihood_tests", 
        "parametric_likelihood_bootstrap", "randomization_ci", "randomization_test", "wald"), default_procedure = "wald", 
        default_se_procedure = "wald", delta_shift_by_estimand = list(conditional = TRUE), estimands = "conditional", 
        estimate_types = c("raw", "param_bootstrap", "jackknife_bc"), has_log_rank_test = FALSE, information = c("auto", 
        "observed"), jackknife_units = c("observation", "block", "cluster", "pair", "matched_set", "permuted_block", 
        "observation_within_block"), likelihood_test_variance_default = "model", likelihood_test_variances = "model", 
        method_defaults = list(compute_wald_confidence_interval = list(alpha = 0.05), compute_wald_two_sided_pval = list(
            delta = 0), compute_asymp_confidence_interval = list(alpha = 0.05), compute_asymp_two_sided_pval = list(
            delta = 0), compute_bootstrap_confidence_interval = list(), compute_bootstrap_two_sided_pval = list(), 
            compute_bayesian_bootstrap_confidence_interval = list(alpha = 0.05, B = 501, type = NULL, 
                na.rm = TRUE, show_progress = TRUE, min_number_usable_samples = 5L, weighting_unit_type = NULL), 
            compute_bayesian_bootstrap_two_sided_pval = list(delta = 0, B = 501, type = NULL, na.rm = FALSE, 
                show_progress = TRUE, min_number_usable_samples = 5L, weighting_unit_type = NULL, min_fraction_usable_samples = 0.95, 
                alternative = "two.sided"), compute_m_out_of_n_bootstrap_confidence_interval = list(), 
            compute_m_out_of_n_bootstrap_two_sided_pval = list(), compute_subsampling_confidence_interval = list(), 
            compute_subsampling_two_sided_pval = list(), compute_subsampling_sensitivity = list(), compute_rand_confidence_interval = list(
                alpha = 0.05, r = 501, pval_epsilon = 0.005, show_progress = TRUE, type = NULL, ci_search_control = NULL), 
            compute_rand_two_sided_pval = list(r = 501, delta = 0, na.rm = TRUE, show_progress = TRUE, 
                permutations = NULL, alternative = "two.sided"), compute_rand_bootstrap_confidence_interval = list(), 
            compute_rand_bootstrap_two_sided_pval = list(), compute_exact_confidence_interval = list(), 
            compute_exact_two_sided_pval_for_treatment_effect = list(), compute_lik_ratio_bootstrap_confidence_interval = list(
                alpha = 0.05, B = 199, show_progress = FALSE, min_number_usable_samples = 5L, max_attempts_per_replicate = 2L), 
            compute_lik_ratio_bootstrap_two_sided_pval = list(delta = 0, B = 199, show_progress = FALSE, 
                min_number_usable_samples = 5L, max_attempts_per_replicate = 2L), compute_param_bootstrap_confidence_interval = list(
                alpha = 0.05, B = 199, show_progress = FALSE, min_number_usable_samples = 5L, max_attempts_per_replicate = 2L), 
            compute_param_bootstrap_pval = list(delta = "<required>", B = 199, show_progress = FALSE, 
                min_number_usable_samples = 5L, max_attempts_per_replicate = 2L), compute_param_bootstrap_estimate = list(
                B = 199, show_progress = FALSE, min_number_usable_samples = 5L, max_attempts_per_replicate = 2L), 
            compute_lik_ratio_bartlett_confidence_interval = list(alpha = 0.05, B = 99), compute_lik_ratio_bartlett_two_sided_pval = list(
                delta = 0, B = 99), compute_lik_ratio_bartlett_approx_confidence_interval = list(alpha = 0.05, 
                B = 99), compute_lik_ratio_bartlett_approx_two_sided_pval = list(delta = 0, B = 99), 
            compute_jackknife_std_error = list(unit = "auto"), compute_jackknife_estimate = list(unit = "auto"), 
            compute_jackknife_bias_estimate = list(unit = "auto"), compute_jackknife_wald_confidence_interval = list(
                alpha = 0.05, unit = "auto"), compute_jackknife_wald_two_sided_pval = list(delta = 0, 
                unit = "auto"), approximate_bootstrap_distribution_beta_hat_T = list(B = 501, show_progress = TRUE, 
                bootstrap_type = NULL, reimpute_missing_vals_each_resample = FALSE), approximate_bayesian_bootstrap_distribution_beta_hat_T = list(
                B = 501, show_progress = TRUE, weighting_unit_type = NULL), approximate_m_out_of_n_bootstrap_distribution_beta_hat_T = list(), 
            approximate_subsampling_distribution_beta_hat_T = list(), approximate_rand_bootstrap_distribution_beta_hat_T = list(), 
            approximate_randomization_distribution_beta_hat_T = list(r = 501, delta = 0, show_progress = TRUE, 
                permutations = NULL), approximate_jackknife_distribution_beta_hat_T = list(unit = "auto")), 
        no_effect_by_estimand = list(conditional = 0), rand_ci_types = "standard", rand_pval_has_alternative = TRUE, 
        rand_pval_has_type = FALSE, rand_pval_types = "standard", response_types = "survival", testing_types = c("wald", 
        "score", "gradient", "lik_ratio", "lik_ratio_bartlett_approx"), wald_df_types = "class_default", 
        wald_se_types = c("class_default", "jackknife"), wald_unavailable = FALSE), InferenceSurvivalGLMMWeibullFrailtyNormalIVWC = list(
        asymp_native = FALSE, bayesian_bootstrap_ci_types = c("percentile", "basic", "wald", "studentized", 
        "bootstrap-t", "bca"), bayesian_bootstrap_pval_types = c("percentile", "symmetric", "wald", "studentized", 
        "bootstrap-t", "bca"), bootstrap_ci_type_methods = character(0), capabilities = c("jackknife", 
        "kk_compound", "kk_passthrough", "randomization_ci", "randomization_test", "wald"), default_procedure = "wald", 
        default_se_procedure = "wald", delta_shift_by_estimand = list(conditional = TRUE), estimands = "conditional", 
        estimate_types = c("raw", "jackknife_bc"), has_log_rank_test = FALSE, jackknife_units = c("observation", 
        "block", "cluster", "pair", "matched_set", "permuted_block", "observation_within_block"), method_defaults = list(
            compute_wald_confidence_interval = list(alpha = 0.05), compute_wald_two_sided_pval = list(
                delta = 0), compute_asymp_confidence_interval = list(alpha = 0.05), compute_asymp_two_sided_pval = list(
                delta = 0), compute_bootstrap_confidence_interval = list(), compute_bootstrap_two_sided_pval = list(), 
            compute_bayesian_bootstrap_confidence_interval = list(alpha = 0.05, B = 501, type = NULL, 
                na.rm = TRUE, show_progress = TRUE, min_number_usable_samples = 5L, weighting_unit_type = NULL), 
            compute_bayesian_bootstrap_two_sided_pval = list(delta = 0, B = 501, type = NULL, na.rm = FALSE, 
                show_progress = TRUE, min_number_usable_samples = 5L, weighting_unit_type = NULL, min_fraction_usable_samples = 0.95, 
                alternative = "two.sided"), compute_m_out_of_n_bootstrap_confidence_interval = list(), 
            compute_m_out_of_n_bootstrap_two_sided_pval = list(), compute_subsampling_confidence_interval = list(), 
            compute_subsampling_two_sided_pval = list(), compute_subsampling_sensitivity = list(), compute_rand_confidence_interval = list(
                alpha = 0.05, r = 501, pval_epsilon = 0.005, show_progress = TRUE, type = NULL, ci_search_control = NULL), 
            compute_rand_two_sided_pval = list(r = 501, delta = 0, na.rm = TRUE, show_progress = TRUE, 
                permutations = NULL, alternative = "two.sided"), compute_rand_bootstrap_confidence_interval = list(), 
            compute_rand_bootstrap_two_sided_pval = list(), compute_exact_confidence_interval = list(), 
            compute_exact_two_sided_pval_for_treatment_effect = list(), compute_jackknife_std_error = list(
                unit = "auto"), compute_jackknife_estimate = list(unit = "auto"), compute_jackknife_bias_estimate = list(
                unit = "auto"), compute_jackknife_wald_confidence_interval = list(alpha = 0.05, unit = "auto"), 
            compute_jackknife_wald_two_sided_pval = list(delta = 0, unit = "auto"), approximate_bootstrap_distribution_beta_hat_T = list(
                B = 501, show_progress = TRUE, bootstrap_type = NULL, reimpute_missing_vals_each_resample = FALSE), 
            approximate_bayesian_bootstrap_distribution_beta_hat_T = list(B = 501, show_progress = TRUE, 
                weighting_unit_type = NULL), approximate_m_out_of_n_bootstrap_distribution_beta_hat_T = list(), 
            approximate_subsampling_distribution_beta_hat_T = list(), approximate_rand_bootstrap_distribution_beta_hat_T = list(), 
            approximate_randomization_distribution_beta_hat_T = list(r = 501, delta = 0, show_progress = TRUE, 
                permutations = NULL), approximate_jackknife_distribution_beta_hat_T = list(unit = "auto")), 
        no_effect_by_estimand = list(conditional = 0), rand_ci_types = "standard", rand_pval_has_alternative = TRUE, 
        rand_pval_has_type = FALSE, rand_pval_types = "standard", response_types = "survival", testing_types = "wald", 
        wald_df_types = "class_default", wald_se_types = c("class_default", "jackknife"), wald_unavailable = FALSE), 
    InferenceSurvivalGLMMWeibullFrailtyNormalOneLik = list(asymp_native = FALSE, bayesian_bootstrap_ci_types = c("percentile", 
    "basic", "wald", "studentized", "bootstrap-t", "bca"), bayesian_bootstrap_pval_types = c("percentile", 
    "symmetric", "wald", "studentized", "bootstrap-t", "bca"), bootstrap_ci_type_methods = character(0), 
        capabilities = c("bartlett_approximation", "bayesian_bootstrap", "jackknife", "kk_passthrough", 
        "likelihood_tests", "parametric_likelihood_bootstrap", "randomization_ci", "randomization_test", 
        "wald"), default_procedure = "wald", default_se_procedure = "wald", delta_shift_by_estimand = list(
            conditional = TRUE), estimands = "conditional", estimate_types = c("raw", "param_bootstrap", 
        "jackknife_bc"), has_log_rank_test = FALSE, information = c("auto", "observed"), jackknife_units = c("observation", 
        "block", "cluster", "pair", "matched_set", "permuted_block", "observation_within_block"), likelihood_test_variance_default = "model", 
        likelihood_test_variances = "model", method_defaults = list(compute_wald_confidence_interval = list(
            alpha = 0.05), compute_wald_two_sided_pval = list(delta = 0), compute_asymp_confidence_interval = list(
            alpha = 0.05), compute_asymp_two_sided_pval = list(delta = 0), compute_bootstrap_confidence_interval = list(), 
            compute_bootstrap_two_sided_pval = list(), compute_bayesian_bootstrap_confidence_interval = list(
                alpha = 0.05, B = 501, type = NULL, na.rm = TRUE, show_progress = TRUE, min_number_usable_samples = 5L, 
                weighting_unit_type = NULL), compute_bayesian_bootstrap_two_sided_pval = list(delta = 0, 
                B = 501, type = NULL, na.rm = FALSE, show_progress = TRUE, min_number_usable_samples = 5L, 
                weighting_unit_type = NULL, min_fraction_usable_samples = 0.95, alternative = "two.sided"), 
            compute_m_out_of_n_bootstrap_confidence_interval = list(), compute_m_out_of_n_bootstrap_two_sided_pval = list(), 
            compute_subsampling_confidence_interval = list(), compute_subsampling_two_sided_pval = list(), 
            compute_subsampling_sensitivity = list(), compute_rand_confidence_interval = list(alpha = 0.05, 
                r = 501, pval_epsilon = 0.005, show_progress = TRUE, type = NULL, ci_search_control = NULL), 
            compute_rand_two_sided_pval = list(r = 501, delta = 0, na.rm = TRUE, show_progress = TRUE, 
                permutations = NULL, alternative = "two.sided"), compute_rand_bootstrap_confidence_interval = list(), 
            compute_rand_bootstrap_two_sided_pval = list(), compute_exact_confidence_interval = list(), 
            compute_exact_two_sided_pval_for_treatment_effect = list(), compute_lik_ratio_bootstrap_confidence_interval = list(
                alpha = 0.05, B = 199, show_progress = FALSE, min_number_usable_samples = 5L, max_attempts_per_replicate = 2L), 
            compute_lik_ratio_bootstrap_two_sided_pval = list(delta = 0, B = 199, show_progress = FALSE, 
                min_number_usable_samples = 5L, max_attempts_per_replicate = 2L), compute_param_bootstrap_confidence_interval = list(
                alpha = 0.05, B = 199, show_progress = FALSE, min_number_usable_samples = 5L, max_attempts_per_replicate = 2L), 
            compute_param_bootstrap_pval = list(delta = "<required>", B = 199, show_progress = FALSE, 
                min_number_usable_samples = 5L, max_attempts_per_replicate = 2L), compute_param_bootstrap_estimate = list(
                B = 199, show_progress = FALSE, min_number_usable_samples = 5L, max_attempts_per_replicate = 2L), 
            compute_lik_ratio_bartlett_confidence_interval = list(alpha = 0.05, B = 99), compute_lik_ratio_bartlett_two_sided_pval = list(
                delta = 0, B = 99), compute_lik_ratio_bartlett_approx_confidence_interval = list(alpha = 0.05, 
                B = 99), compute_lik_ratio_bartlett_approx_two_sided_pval = list(delta = 0, B = 99), 
            compute_jackknife_std_error = list(unit = "auto"), compute_jackknife_estimate = list(unit = "auto"), 
            compute_jackknife_bias_estimate = list(unit = "auto"), compute_jackknife_wald_confidence_interval = list(
                alpha = 0.05, unit = "auto"), compute_jackknife_wald_two_sided_pval = list(delta = 0, 
                unit = "auto"), approximate_bootstrap_distribution_beta_hat_T = list(B = 501, show_progress = TRUE, 
                bootstrap_type = NULL, reimpute_missing_vals_each_resample = FALSE), approximate_bayesian_bootstrap_distribution_beta_hat_T = list(
                B = 501, show_progress = TRUE, weighting_unit_type = NULL), approximate_m_out_of_n_bootstrap_distribution_beta_hat_T = list(), 
            approximate_subsampling_distribution_beta_hat_T = list(), approximate_rand_bootstrap_distribution_beta_hat_T = list(), 
            approximate_randomization_distribution_beta_hat_T = list(r = 501, delta = 0, show_progress = TRUE, 
                permutations = NULL), approximate_jackknife_distribution_beta_hat_T = list(unit = "auto")), 
        no_effect_by_estimand = list(conditional = 0), rand_ci_types = "standard", rand_pval_has_alternative = TRUE, 
        rand_pval_has_type = FALSE, rand_pval_types = "standard", response_types = "survival", testing_types = c("wald", 
        "score", "gradient", "lik_ratio", "lik_ratio_bartlett_approx"), wald_df_types = "class_default", 
        wald_se_types = c("class_default", "jackknife"), wald_unavailable = FALSE), InferenceSurvivalKKLWACoxPHIVWC = list(
        asymp_native = FALSE, bayesian_bootstrap_ci_types = c("percentile", "basic", "wald", "studentized", 
        "bootstrap-t", "bca"), bayesian_bootstrap_pval_types = c("percentile", "symmetric", "wald", "studentized", 
        "bootstrap-t", "bca"), bootstrap_ci_type_methods = character(0), capabilities = c("bayesian_bootstrap", 
        "jackknife", "kk_compound", "kk_passthrough", "randomization_test", "wald"), default_procedure = "wald", 
        default_se_procedure = "wald", delta_shift_by_estimand = list(conditional = TRUE), estimands = "conditional", 
        estimate_types = c("raw", "jackknife_bc"), has_log_rank_test = FALSE, jackknife_units = c("observation", 
        "block", "cluster", "pair", "matched_set", "permuted_block", "observation_within_block"), method_defaults = list(
            compute_wald_confidence_interval = list(alpha = 0.05), compute_wald_two_sided_pval = list(
                delta = 0), compute_asymp_confidence_interval = list(alpha = 0.05), compute_asymp_two_sided_pval = list(
                delta = 0), compute_bootstrap_confidence_interval = list(), compute_bootstrap_two_sided_pval = list(), 
            compute_bayesian_bootstrap_confidence_interval = list(alpha = 0.05, B = 501, type = NULL, 
                na.rm = TRUE, show_progress = TRUE, min_number_usable_samples = 5L, weighting_unit_type = NULL), 
            compute_bayesian_bootstrap_two_sided_pval = list(delta = 0, B = 501, type = NULL, na.rm = FALSE, 
                show_progress = TRUE, min_number_usable_samples = 5L, weighting_unit_type = NULL, min_fraction_usable_samples = 0.95, 
                alternative = "two.sided"), compute_m_out_of_n_bootstrap_confidence_interval = list(), 
            compute_m_out_of_n_bootstrap_two_sided_pval = list(), compute_subsampling_confidence_interval = list(), 
            compute_subsampling_two_sided_pval = list(), compute_subsampling_sensitivity = list(), compute_rand_confidence_interval = list(
                alpha = 0.05, r = 501, pval_epsilon = 0.005, show_progress = TRUE, type = NULL, ci_search_control = NULL), 
            compute_rand_two_sided_pval = list(r = 501, delta = 0, na.rm = TRUE, show_progress = TRUE, 
                permutations = NULL, alternative = "two.sided"), compute_rand_bootstrap_confidence_interval = list(), 
            compute_rand_bootstrap_two_sided_pval = list(), compute_exact_confidence_interval = list(), 
            compute_exact_two_sided_pval_for_treatment_effect = list(), compute_jackknife_std_error = list(
                unit = "auto"), compute_jackknife_estimate = list(unit = "auto"), compute_jackknife_bias_estimate = list(
                unit = "auto"), compute_jackknife_wald_confidence_interval = list(alpha = 0.05, unit = "auto"), 
            compute_jackknife_wald_two_sided_pval = list(delta = 0, unit = "auto"), approximate_bootstrap_distribution_beta_hat_T = list(
                B = 501, show_progress = TRUE, bootstrap_type = NULL, reimpute_missing_vals_each_resample = FALSE), 
            approximate_bayesian_bootstrap_distribution_beta_hat_T = list(B = 501, show_progress = TRUE, 
                weighting_unit_type = NULL), approximate_m_out_of_n_bootstrap_distribution_beta_hat_T = list(), 
            approximate_subsampling_distribution_beta_hat_T = list(), approximate_rand_bootstrap_distribution_beta_hat_T = list(), 
            approximate_randomization_distribution_beta_hat_T = list(r = 501, delta = 0, show_progress = TRUE, 
                permutations = NULL), approximate_jackknife_distribution_beta_hat_T = list(unit = "auto")), 
        no_effect_by_estimand = list(conditional = 0), rand_ci_types = "standard", rand_pval_has_alternative = TRUE, 
        rand_pval_has_type = FALSE, rand_pval_types = "standard", response_types = "survival", testing_types = "wald", 
        wald_df_types = "class_default", wald_se_types = c("class_default", "jackknife"), wald_unavailable = FALSE), 
    InferenceSurvivalKKLWACoxPHOneLik = list(asymp_native = FALSE, bayesian_bootstrap_ci_types = c("percentile", 
    "basic", "wald", "studentized", "bootstrap-t", "bca"), bayesian_bootstrap_pval_types = c("percentile", 
    "symmetric", "wald", "studentized", "bootstrap-t", "bca"), bootstrap_ci_type_methods = character(0), 
        capabilities = c("bartlett_approximation", "bayesian_bootstrap", "jackknife", "kk_passthrough", 
        "likelihood_tests", "parametric_likelihood_bootstrap", "randomization_test", "wald"), default_procedure = "wald", 
        default_se_procedure = "wald", delta_shift_by_estimand = list(conditional = TRUE), estimands = "conditional", 
        estimate_types = c("raw", "param_bootstrap", "jackknife_bc"), has_log_rank_test = FALSE, information = c("auto", 
        "observed"), jackknife_units = c("observation", "block", "cluster", "pair", "matched_set", "permuted_block", 
        "observation_within_block"), likelihood_test_variance_default = "model", likelihood_test_variances = "model", 
        method_defaults = list(compute_wald_confidence_interval = list(alpha = 0.05), compute_wald_two_sided_pval = list(
            delta = 0), compute_asymp_confidence_interval = list(alpha = 0.05), compute_asymp_two_sided_pval = list(
            delta = 0), compute_bootstrap_confidence_interval = list(), compute_bootstrap_two_sided_pval = list(), 
            compute_bayesian_bootstrap_confidence_interval = list(alpha = 0.05, B = 501, type = NULL, 
                na.rm = TRUE, show_progress = TRUE, min_number_usable_samples = 5L, weighting_unit_type = NULL), 
            compute_bayesian_bootstrap_two_sided_pval = list(delta = 0, B = 501, type = NULL, na.rm = FALSE, 
                show_progress = TRUE, min_number_usable_samples = 5L, weighting_unit_type = NULL, min_fraction_usable_samples = 0.95, 
                alternative = "two.sided"), compute_m_out_of_n_bootstrap_confidence_interval = list(), 
            compute_m_out_of_n_bootstrap_two_sided_pval = list(), compute_subsampling_confidence_interval = list(), 
            compute_subsampling_two_sided_pval = list(), compute_subsampling_sensitivity = list(), compute_rand_confidence_interval = list(
                alpha = 0.05, r = 501, pval_epsilon = 0.005, show_progress = TRUE, type = NULL, ci_search_control = NULL), 
            compute_rand_two_sided_pval = list(r = 501, delta = 0, na.rm = TRUE, show_progress = TRUE, 
                permutations = NULL, alternative = "two.sided"), compute_rand_bootstrap_confidence_interval = list(), 
            compute_rand_bootstrap_two_sided_pval = list(), compute_exact_confidence_interval = list(), 
            compute_exact_two_sided_pval_for_treatment_effect = list(), compute_lik_ratio_bootstrap_confidence_interval = list(
                alpha = 0.05, B = 199, show_progress = FALSE, min_number_usable_samples = 5L, max_attempts_per_replicate = 2L), 
            compute_lik_ratio_bootstrap_two_sided_pval = list(delta = 0, B = 199, show_progress = FALSE, 
                min_number_usable_samples = 5L, max_attempts_per_replicate = 2L), compute_param_bootstrap_confidence_interval = list(
                alpha = 0.05, B = 199, show_progress = FALSE, min_number_usable_samples = 5L, max_attempts_per_replicate = 2L), 
            compute_param_bootstrap_pval = list(delta = "<required>", B = 199, show_progress = FALSE, 
                min_number_usable_samples = 5L, max_attempts_per_replicate = 2L), compute_param_bootstrap_estimate = list(
                B = 199, show_progress = FALSE, min_number_usable_samples = 5L, max_attempts_per_replicate = 2L), 
            compute_lik_ratio_bartlett_confidence_interval = list(alpha = 0.05, B = 99), compute_lik_ratio_bartlett_two_sided_pval = list(
                delta = 0, B = 99), compute_lik_ratio_bartlett_approx_confidence_interval = list(alpha = 0.05, 
                B = 99), compute_lik_ratio_bartlett_approx_two_sided_pval = list(delta = 0, B = 99), 
            compute_jackknife_std_error = list(unit = "auto"), compute_jackknife_estimate = list(unit = "auto"), 
            compute_jackknife_bias_estimate = list(unit = "auto"), compute_jackknife_wald_confidence_interval = list(
                alpha = 0.05, unit = "auto"), compute_jackknife_wald_two_sided_pval = list(delta = 0, 
                unit = "auto"), approximate_bootstrap_distribution_beta_hat_T = list(B = 501, show_progress = TRUE, 
                bootstrap_type = NULL, reimpute_missing_vals_each_resample = FALSE), approximate_bayesian_bootstrap_distribution_beta_hat_T = list(
                B = 501, show_progress = TRUE, weighting_unit_type = NULL), approximate_m_out_of_n_bootstrap_distribution_beta_hat_T = list(), 
            approximate_subsampling_distribution_beta_hat_T = list(), approximate_rand_bootstrap_distribution_beta_hat_T = list(), 
            approximate_randomization_distribution_beta_hat_T = list(r = 501, delta = 0, show_progress = TRUE, 
                permutations = NULL), approximate_jackknife_distribution_beta_hat_T = list(unit = "auto")), 
        no_effect_by_estimand = list(conditional = 0), rand_ci_types = "standard", rand_pval_has_alternative = TRUE, 
        rand_pval_has_type = FALSE, rand_pval_types = "standard", response_types = "survival", testing_types = c("wald", 
        "score", "gradient", "lik_ratio", "lik_ratio_bartlett_approx"), wald_df_types = "class_default", 
        wald_se_types = c("class_default", "jackknife"), wald_unavailable = FALSE), InferenceSurvivalKKRankRegrIVWC = list(
        asymp_native = FALSE, bayesian_bootstrap_ci_types = c("percentile", "basic", "wald", "studentized", 
        "bootstrap-t", "bca"), bayesian_bootstrap_pval_types = c("percentile", "symmetric", "wald", "studentized", 
        "bootstrap-t", "bca"), bootstrap_ci_type_methods = character(0), capabilities = c("bayesian_bootstrap", 
        "jackknife", "kk_compound", "kk_passthrough", "randomization_ci", "randomization_test", "wald"
        ), default_procedure = "wald", default_se_procedure = "wald", delta_shift_by_estimand = list(
            conditional = TRUE), estimands = "conditional", estimate_types = c("raw", "jackknife_bc"), 
        has_log_rank_test = FALSE, jackknife_units = c("observation", "block", "cluster", "pair", "matched_set", 
        "permuted_block", "observation_within_block"), method_defaults = list(compute_wald_confidence_interval = list(
            alpha = 0.05), compute_wald_two_sided_pval = list(delta = 0), compute_asymp_confidence_interval = list(
            alpha = 0.05), compute_asymp_two_sided_pval = list(delta = 0), compute_bootstrap_confidence_interval = list(), 
            compute_bootstrap_two_sided_pval = list(), compute_bayesian_bootstrap_confidence_interval = list(
                alpha = 0.05, B = 501, type = NULL, na.rm = TRUE, show_progress = TRUE, min_number_usable_samples = 5L, 
                weighting_unit_type = NULL), compute_bayesian_bootstrap_two_sided_pval = list(delta = 0, 
                B = 501, type = NULL, na.rm = FALSE, show_progress = TRUE, min_number_usable_samples = 5L, 
                weighting_unit_type = NULL, min_fraction_usable_samples = 0.95, alternative = "two.sided"), 
            compute_m_out_of_n_bootstrap_confidence_interval = list(), compute_m_out_of_n_bootstrap_two_sided_pval = list(), 
            compute_subsampling_confidence_interval = list(), compute_subsampling_two_sided_pval = list(), 
            compute_subsampling_sensitivity = list(), compute_rand_confidence_interval = list(alpha = 0.05, 
                r = 501, pval_epsilon = 0.005, show_progress = TRUE, type = NULL, ci_search_control = NULL), 
            compute_rand_two_sided_pval = list(r = 501, delta = 0, na.rm = TRUE, show_progress = TRUE, 
                permutations = NULL, alternative = "two.sided"), compute_rand_bootstrap_confidence_interval = list(), 
            compute_rand_bootstrap_two_sided_pval = list(), compute_exact_confidence_interval = list(), 
            compute_exact_two_sided_pval_for_treatment_effect = list(), compute_jackknife_std_error = list(
                unit = "auto"), compute_jackknife_estimate = list(unit = "auto"), compute_jackknife_bias_estimate = list(
                unit = "auto"), compute_jackknife_wald_confidence_interval = list(alpha = 0.05, unit = "auto"), 
            compute_jackknife_wald_two_sided_pval = list(delta = 0, unit = "auto"), approximate_bootstrap_distribution_beta_hat_T = list(
                B = 501, show_progress = TRUE, bootstrap_type = NULL, reimpute_missing_vals_each_resample = FALSE), 
            approximate_bayesian_bootstrap_distribution_beta_hat_T = list(B = 501, show_progress = TRUE, 
                weighting_unit_type = NULL), approximate_m_out_of_n_bootstrap_distribution_beta_hat_T = list(), 
            approximate_subsampling_distribution_beta_hat_T = list(), approximate_rand_bootstrap_distribution_beta_hat_T = list(), 
            approximate_randomization_distribution_beta_hat_T = list(r = 501, delta = 0, show_progress = TRUE, 
                permutations = NULL), approximate_jackknife_distribution_beta_hat_T = list(unit = "auto")), 
        no_effect_by_estimand = list(conditional = 0), rand_ci_types = "standard", rand_pval_has_alternative = TRUE, 
        rand_pval_has_type = FALSE, rand_pval_types = "standard", response_types = "survival", testing_types = "wald", 
        wald_df_types = "class_default", wald_se_types = c("class_default", "jackknife"), wald_unavailable = FALSE), 
    InferenceSurvivalKKStratCoxPHIVWC = list(asymp_native = FALSE, bayesian_bootstrap_ci_types = c("percentile", 
    "basic", "wald", "studentized", "bootstrap-t", "bca"), bayesian_bootstrap_pval_types = c("percentile", 
    "symmetric", "wald", "studentized", "bootstrap-t", "bca"), bootstrap_ci_type_methods = character(0), 
        capabilities = c("bayesian_bootstrap", "jackknife", "kk_compound", "kk_passthrough", "randomization_test", 
        "wald"), default_procedure = "wald", default_se_procedure = "wald", delta_shift_by_estimand = list(
            conditional = TRUE), estimands = "conditional", estimate_types = c("raw", "jackknife_bc"), 
        has_log_rank_test = FALSE, jackknife_units = c("observation", "block", "cluster", "pair", "matched_set", 
        "permuted_block", "observation_within_block"), method_defaults = list(compute_wald_confidence_interval = list(
            alpha = 0.05), compute_wald_two_sided_pval = list(delta = 0), compute_asymp_confidence_interval = list(
            alpha = 0.05), compute_asymp_two_sided_pval = list(delta = 0), compute_bootstrap_confidence_interval = list(), 
            compute_bootstrap_two_sided_pval = list(), compute_bayesian_bootstrap_confidence_interval = list(
                alpha = 0.05, B = 501, type = NULL, na.rm = TRUE, show_progress = TRUE, min_number_usable_samples = 5L, 
                weighting_unit_type = NULL), compute_bayesian_bootstrap_two_sided_pval = list(delta = 0, 
                B = 501, type = NULL, na.rm = FALSE, show_progress = TRUE, min_number_usable_samples = 5L, 
                weighting_unit_type = NULL, min_fraction_usable_samples = 0.95, alternative = "two.sided"), 
            compute_m_out_of_n_bootstrap_confidence_interval = list(), compute_m_out_of_n_bootstrap_two_sided_pval = list(), 
            compute_subsampling_confidence_interval = list(), compute_subsampling_two_sided_pval = list(), 
            compute_subsampling_sensitivity = list(), compute_rand_confidence_interval = list(alpha = 0.05, 
                r = 501, pval_epsilon = 0.005, show_progress = TRUE, type = NULL, ci_search_control = NULL), 
            compute_rand_two_sided_pval = list(r = 501, delta = 0, na.rm = TRUE, show_progress = TRUE, 
                permutations = NULL, alternative = "two.sided"), compute_rand_bootstrap_confidence_interval = list(), 
            compute_rand_bootstrap_two_sided_pval = list(), compute_exact_confidence_interval = list(), 
            compute_exact_two_sided_pval_for_treatment_effect = list(), compute_jackknife_std_error = list(
                unit = "auto"), compute_jackknife_estimate = list(unit = "auto"), compute_jackknife_bias_estimate = list(
                unit = "auto"), compute_jackknife_wald_confidence_interval = list(alpha = 0.05, unit = "auto"), 
            compute_jackknife_wald_two_sided_pval = list(delta = 0, unit = "auto"), approximate_bootstrap_distribution_beta_hat_T = list(
                B = 501, show_progress = TRUE, bootstrap_type = NULL, reimpute_missing_vals_each_resample = FALSE), 
            approximate_bayesian_bootstrap_distribution_beta_hat_T = list(B = 501, show_progress = TRUE, 
                weighting_unit_type = NULL), approximate_m_out_of_n_bootstrap_distribution_beta_hat_T = list(), 
            approximate_subsampling_distribution_beta_hat_T = list(), approximate_rand_bootstrap_distribution_beta_hat_T = list(), 
            approximate_randomization_distribution_beta_hat_T = list(r = 501, delta = 0, show_progress = TRUE, 
                permutations = NULL), approximate_jackknife_distribution_beta_hat_T = list(unit = "auto")), 
        no_effect_by_estimand = list(conditional = 0), rand_ci_types = "standard", rand_pval_has_alternative = TRUE, 
        rand_pval_has_type = FALSE, rand_pval_types = "standard", response_types = "survival", testing_types = "wald", 
        wald_df_types = "class_default", wald_se_types = c("class_default", "jackknife"), wald_unavailable = FALSE), 
    InferenceSurvivalKKStratCoxPHOneLik = list(asymp_native = FALSE, bayesian_bootstrap_ci_types = c("percentile", 
    "basic", "wald", "studentized", "bootstrap-t", "bca"), bayesian_bootstrap_pval_types = c("percentile", 
    "symmetric", "wald", "studentized", "bootstrap-t", "bca"), bootstrap_ci_type_methods = character(0), 
        capabilities = c("bartlett_approximation", "bayesian_bootstrap", "jackknife", "kk_passthrough", 
        "likelihood_tests", "parametric_likelihood_bootstrap", "randomization_test", "wald"), default_procedure = "wald", 
        default_se_procedure = "wald", delta_shift_by_estimand = list(conditional = TRUE), estimands = "conditional", 
        estimate_types = c("raw", "param_bootstrap", "jackknife_bc"), has_log_rank_test = FALSE, information = c("auto", 
        "observed"), jackknife_units = c("observation", "block", "cluster", "pair", "matched_set", "permuted_block", 
        "observation_within_block"), likelihood_test_variance_default = "model", likelihood_test_variances = "model", 
        method_defaults = list(compute_wald_confidence_interval = list(alpha = 0.05), compute_wald_two_sided_pval = list(
            delta = 0), compute_asymp_confidence_interval = list(alpha = 0.05), compute_asymp_two_sided_pval = list(
            delta = 0), compute_bootstrap_confidence_interval = list(), compute_bootstrap_two_sided_pval = list(), 
            compute_bayesian_bootstrap_confidence_interval = list(alpha = 0.05, B = 501, type = NULL, 
                na.rm = TRUE, show_progress = TRUE, min_number_usable_samples = 5L, weighting_unit_type = NULL), 
            compute_bayesian_bootstrap_two_sided_pval = list(delta = 0, B = 501, type = NULL, na.rm = FALSE, 
                show_progress = TRUE, min_number_usable_samples = 5L, weighting_unit_type = NULL, min_fraction_usable_samples = 0.95, 
                alternative = "two.sided"), compute_m_out_of_n_bootstrap_confidence_interval = list(), 
            compute_m_out_of_n_bootstrap_two_sided_pval = list(), compute_subsampling_confidence_interval = list(), 
            compute_subsampling_two_sided_pval = list(), compute_subsampling_sensitivity = list(), compute_rand_confidence_interval = list(
                alpha = 0.05, r = 501, pval_epsilon = 0.005, show_progress = TRUE, type = NULL, ci_search_control = NULL), 
            compute_rand_two_sided_pval = list(r = 501, delta = 0, na.rm = TRUE, show_progress = TRUE, 
                permutations = NULL, alternative = "two.sided"), compute_rand_bootstrap_confidence_interval = list(), 
            compute_rand_bootstrap_two_sided_pval = list(), compute_exact_confidence_interval = list(), 
            compute_exact_two_sided_pval_for_treatment_effect = list(), compute_lik_ratio_bootstrap_confidence_interval = list(
                alpha = 0.05, B = 199, show_progress = FALSE, min_number_usable_samples = 5L, max_attempts_per_replicate = 2L), 
            compute_lik_ratio_bootstrap_two_sided_pval = list(delta = 0, B = 199, show_progress = FALSE, 
                min_number_usable_samples = 5L, max_attempts_per_replicate = 2L), compute_param_bootstrap_confidence_interval = list(
                alpha = 0.05, B = 199, show_progress = FALSE, min_number_usable_samples = 5L, max_attempts_per_replicate = 2L), 
            compute_param_bootstrap_pval = list(delta = "<required>", B = 199, show_progress = FALSE, 
                min_number_usable_samples = 5L, max_attempts_per_replicate = 2L), compute_param_bootstrap_estimate = list(
                B = 199, show_progress = FALSE, min_number_usable_samples = 5L, max_attempts_per_replicate = 2L), 
            compute_lik_ratio_bartlett_confidence_interval = list(alpha = 0.05, B = 99), compute_lik_ratio_bartlett_two_sided_pval = list(
                delta = 0, B = 99), compute_lik_ratio_bartlett_approx_confidence_interval = list(alpha = 0.05, 
                B = 99), compute_lik_ratio_bartlett_approx_two_sided_pval = list(delta = 0, B = 99), 
            compute_jackknife_std_error = list(unit = "auto"), compute_jackknife_estimate = list(unit = "auto"), 
            compute_jackknife_bias_estimate = list(unit = "auto"), compute_jackknife_wald_confidence_interval = list(
                alpha = 0.05, unit = "auto"), compute_jackknife_wald_two_sided_pval = list(delta = 0, 
                unit = "auto"), approximate_bootstrap_distribution_beta_hat_T = list(B = 501, show_progress = TRUE, 
                bootstrap_type = NULL, reimpute_missing_vals_each_resample = FALSE), approximate_bayesian_bootstrap_distribution_beta_hat_T = list(
                B = 501, show_progress = TRUE, weighting_unit_type = NULL), approximate_m_out_of_n_bootstrap_distribution_beta_hat_T = list(), 
            approximate_subsampling_distribution_beta_hat_T = list(), approximate_rand_bootstrap_distribution_beta_hat_T = list(), 
            approximate_randomization_distribution_beta_hat_T = list(r = 501, delta = 0, show_progress = TRUE, 
                permutations = NULL), approximate_jackknife_distribution_beta_hat_T = list(unit = "auto")), 
        no_effect_by_estimand = list(conditional = 0), rand_ci_types = "standard", rand_pval_has_alternative = TRUE, 
        rand_pval_has_type = FALSE, rand_pval_types = "standard", response_types = "survival", testing_types = c("wald", 
        "score", "gradient", "lik_ratio", "lik_ratio_bartlett_approx"), wald_df_types = "class_default", 
        wald_se_types = c("class_default", "jackknife"), wald_unavailable = FALSE), InferenceSurvivalKKWeibullMarginal = list(
        asymp_native = FALSE, bayesian_bootstrap_ci_types = c("percentile", "basic", "wald", "studentized", 
        "bootstrap-t", "bca"), bayesian_bootstrap_pval_types = c("percentile", "symmetric", "wald", "studentized", 
        "bootstrap-t", "bca"), bootstrap_ci_type_methods = character(0), capabilities = c("bayesian_bootstrap", 
        "jackknife", "kk_passthrough", "randomization_ci", "randomization_test", "wald"), default_procedure = "wald", 
        default_se_procedure = "wald", delta_shift_by_estimand = list(conditional = TRUE), estimands = "conditional", 
        estimate_types = c("raw", "jackknife_bc"), has_log_rank_test = FALSE, jackknife_units = c("observation", 
        "block", "cluster", "pair", "matched_set", "permuted_block", "observation_within_block"), method_defaults = list(
            compute_wald_confidence_interval = list(alpha = 0.05), compute_wald_two_sided_pval = list(
                delta = 0), compute_asymp_confidence_interval = list(alpha = 0.05), compute_asymp_two_sided_pval = list(
                delta = 0), compute_bootstrap_confidence_interval = list(), compute_bootstrap_two_sided_pval = list(), 
            compute_bayesian_bootstrap_confidence_interval = list(alpha = 0.05, B = 501, type = NULL, 
                na.rm = TRUE, show_progress = TRUE, min_number_usable_samples = 5L, weighting_unit_type = NULL), 
            compute_bayesian_bootstrap_two_sided_pval = list(delta = 0, B = 501, type = NULL, na.rm = FALSE, 
                show_progress = TRUE, min_number_usable_samples = 5L, weighting_unit_type = NULL, min_fraction_usable_samples = 0.95, 
                alternative = "two.sided"), compute_m_out_of_n_bootstrap_confidence_interval = list(), 
            compute_m_out_of_n_bootstrap_two_sided_pval = list(), compute_subsampling_confidence_interval = list(), 
            compute_subsampling_two_sided_pval = list(), compute_subsampling_sensitivity = list(), compute_rand_confidence_interval = list(
                alpha = 0.05, r = 501, pval_epsilon = 0.005, show_progress = TRUE, type = NULL, ci_search_control = NULL), 
            compute_rand_two_sided_pval = list(r = 501, delta = 0, na.rm = TRUE, show_progress = TRUE, 
                permutations = NULL, alternative = "two.sided"), compute_rand_bootstrap_confidence_interval = list(), 
            compute_rand_bootstrap_two_sided_pval = list(), compute_exact_confidence_interval = list(), 
            compute_exact_two_sided_pval_for_treatment_effect = list(), compute_jackknife_std_error = list(
                unit = "auto"), compute_jackknife_estimate = list(unit = "auto"), compute_jackknife_bias_estimate = list(
                unit = "auto"), compute_jackknife_wald_confidence_interval = list(alpha = 0.05, unit = "auto"), 
            compute_jackknife_wald_two_sided_pval = list(delta = 0, unit = "auto"), approximate_bootstrap_distribution_beta_hat_T = list(
                B = 501, show_progress = TRUE, bootstrap_type = NULL, reimpute_missing_vals_each_resample = FALSE), 
            approximate_bayesian_bootstrap_distribution_beta_hat_T = list(B = 501, show_progress = TRUE, 
                weighting_unit_type = NULL), approximate_m_out_of_n_bootstrap_distribution_beta_hat_T = list(), 
            approximate_subsampling_distribution_beta_hat_T = list(), approximate_rand_bootstrap_distribution_beta_hat_T = list(), 
            approximate_randomization_distribution_beta_hat_T = list(r = 501, delta = 0, show_progress = TRUE, 
                permutations = NULL), approximate_jackknife_distribution_beta_hat_T = list(unit = "auto")), 
        no_effect_by_estimand = list(conditional = 0), rand_ci_types = "standard", rand_pval_has_alternative = TRUE, 
        rand_pval_has_type = FALSE, rand_pval_types = "standard", response_types = "survival", testing_types = "wald", 
        wald_df_types = "class_default", wald_se_types = c("class_default", "jackknife"), wald_unavailable = FALSE), 
    InferenceSurvivalKMDiff = list(asymp_native = TRUE, bayesian_bootstrap_ci_types = c("percentile", 
    "basic", "wald", "studentized", "bootstrap-t", "bca"), bayesian_bootstrap_pval_types = c("percentile", 
    "symmetric", "wald", "studentized", "bootstrap-t", "bca"), bootstrap_ci_type_methods = character(0), 
        bootstrap_ci_types = c("percentile", "basic", "studentized", "bootstrap-t", "symmetric-percentile-t", 
        "bca", "prepivoted", "double-bootstrap", "calibrated", "smoothed"), bootstrap_pval_types = c("percentile", 
        "symmetric", "studentized", "bootstrap-t", "bca"), capabilities = c("bayesian_bootstrap", "jackknife", 
        "nonparametric_bootstrap", "randomization_bootstrap", "randomization_bootstrap_ci", "randomization_test", 
        "wald"), default_procedure = "asymp:native", default_se_procedure = "wald", delta_shift_by_estimand = list(
            conditional = TRUE), estimands = "conditional", estimate_types = c("raw", "jackknife_bc"), 
        has_log_rank_test = TRUE, jackknife_units = c("observation", "block", "cluster", "pair", "matched_set", 
        "permuted_block", "observation_within_block"), m_out_of_n_ci_types = "basic", m_out_of_n_pval_types = "centered", 
        method_defaults = list(compute_wald_confidence_interval = list(alpha = 0.05), compute_wald_two_sided_pval = list(
            delta = 0), compute_asymp_confidence_interval = list(alpha = 0.05), compute_asymp_two_sided_pval = list(
            delta = 0), compute_bootstrap_confidence_interval = list(alpha = 0.05, B = 501, type = NULL, 
            na.rm = TRUE, show_progress = TRUE, min_number_usable_samples = 5L, reimpute_missing_vals_each_resample = FALSE, 
            bootstrap_type = NULL), compute_bootstrap_two_sided_pval = list(delta = 0, B = 501, type = NULL, 
            na.rm = FALSE, show_progress = TRUE, min_number_usable_samples = 5L, min_fraction_usable_samples = 0.95, 
            reimpute_missing_vals_each_resample = FALSE, alternative = "two.sided", bootstrap_type = NULL), 
            compute_bayesian_bootstrap_confidence_interval = list(alpha = 0.05, B = 501, type = NULL, 
                na.rm = TRUE, show_progress = TRUE, min_number_usable_samples = 5L, weighting_unit_type = NULL), 
            compute_bayesian_bootstrap_two_sided_pval = list(delta = 0, B = 501, type = NULL, na.rm = TRUE, 
                show_progress = TRUE, min_number_usable_samples = 5L, weighting_unit_type = NULL, min_fraction_usable_samples = 0.95, 
                alternative = "two.sided"), compute_m_out_of_n_bootstrap_confidence_interval = list(alpha = 0.05, 
                B = 501, m = NULL, type = "basic", show_progress = TRUE, min_number_usable_samples = 5L, 
                bootstrap_type = NULL, scaling = "sqrt_n", min_fraction_usable_samples = 0.8, reimpute_missing_vals_each_resample = FALSE), 
            compute_m_out_of_n_bootstrap_two_sided_pval = list(delta = 0, B = 501, m = NULL, type = "centered", 
                show_progress = TRUE, min_number_usable_samples = 5L, bootstrap_type = NULL, scaling = "sqrt_n", 
                min_fraction_usable_samples = 0.8, reimpute_missing_vals_each_resample = FALSE, alternative = "two.sided"), 
            compute_subsampling_confidence_interval = list(alpha = 0.05, B = 501, b = NULL, type = "basic", 
                show_progress = TRUE, min_number_usable_samples = 5L, subsampling_type = NULL, scaling = "sqrt_n", 
                min_fraction_usable_samples = 0.8, reimpute_missing_vals_each_resample = FALSE), compute_subsampling_two_sided_pval = list(
                delta = 0, B = 501, b = NULL, type = "centered", show_progress = TRUE, min_number_usable_samples = 5L, 
                subsampling_type = NULL, scaling = "sqrt_n", min_fraction_usable_samples = 0.8, reimpute_missing_vals_each_resample = FALSE, 
                alternative = "two.sided"), compute_subsampling_sensitivity = list(B = 251, alpha = 0.05, 
                subsampling_type = NULL, scaling = "sqrt_n", show_progress = TRUE, reimpute_missing_vals_each_resample = FALSE), 
            compute_rand_confidence_interval = list(alpha = 0.05, r = 501, pval_epsilon = 0.005, show_progress = TRUE, 
                ci_search_control = NULL), compute_rand_two_sided_pval = list(r = 501, delta = 0, na.rm = TRUE, 
                show_progress = TRUE, permutations = NULL, alternative = "two.sided"), compute_rand_bootstrap_confidence_interval = list(
                alpha = 0.05, B = 501, pval_epsilon = 0.005, show_progress = TRUE, bootstrap_type = NULL, 
                type = "percentile", reimpute_missing_vals_each_resample = FALSE), compute_rand_bootstrap_two_sided_pval = list(
                B = 501, delta = 0, na.rm = TRUE, show_progress = TRUE, bootstrap_type = NULL, type = "percentile", 
                min_fraction_usable_samples = 0.95, reimpute_missing_vals_each_resample = FALSE, alternative = "two.sided"), 
            compute_exact_confidence_interval = list(), compute_exact_two_sided_pval_for_treatment_effect = list(), 
            compute_jackknife_std_error = list(unit = "auto"), compute_jackknife_estimate = list(unit = "auto"), 
            compute_jackknife_bias_estimate = list(unit = "auto"), compute_jackknife_wald_confidence_interval = list(
                alpha = 0.05, unit = "auto"), compute_jackknife_wald_two_sided_pval = list(delta = 0, 
                unit = "auto"), compute_asymp_log_rank_two_sided_pval_for_treatment_effect = list(delta = 0), 
            approximate_bootstrap_distribution_beta_hat_T = list(B = 501, show_progress = TRUE, bootstrap_type = NULL, 
                reimpute_missing_vals_each_resample = FALSE), approximate_bayesian_bootstrap_distribution_beta_hat_T = list(
                B = 501, show_progress = TRUE, weighting_unit_type = NULL), approximate_m_out_of_n_bootstrap_distribution_beta_hat_T = list(
                B = 501, m = NULL, show_progress = TRUE, bootstrap_type = NULL, scaling = "sqrt_n", reimpute_missing_vals_each_resample = FALSE), 
            approximate_subsampling_distribution_beta_hat_T = list(B = 501, b = NULL, show_progress = TRUE, 
                subsampling_type = NULL, scaling = "sqrt_n", reimpute_missing_vals_each_resample = FALSE), 
            approximate_rand_bootstrap_distribution_beta_hat_T = list(B = 501, delta = 0, show_progress = TRUE, 
                bootstrap_type = NULL, reimpute_missing_vals_each_resample = FALSE), approximate_randomization_distribution_beta_hat_T = list(
                r = 501, delta = 0, show_progress = TRUE, permutations = NULL), approximate_jackknife_distribution_beta_hat_T = list(
                unit = "auto")), no_effect_by_estimand = list(conditional = 0), rand_bootstrap_ci_types = c("percentile", 
        "studentized", "symmetric-percentile-t", "smoothed"), rand_bootstrap_pval_types = c("percentile", 
        "studentized", "symmetric-percentile-t", "smoothed"), rand_ci_types = "standard", rand_pval_has_alternative = TRUE, 
        rand_pval_has_type = FALSE, rand_pval_types = "standard", response_types = "survival", subsampling_ci_types = "basic", 
        subsampling_pval_types = "centered", testing_types = "wald", wald_df_types = "class_default", 
        wald_se_types = c("class_default", "jackknife"), wald_unavailable = FALSE), InferenceSurvivalLogRank = list(
        asymp_native = FALSE, bayesian_bootstrap_ci_types = c("percentile", "basic", "wald", "studentized", 
        "bootstrap-t", "bca"), bayesian_bootstrap_pval_types = c("percentile", "symmetric", "wald", "studentized", 
        "bootstrap-t", "bca"), bootstrap_ci_type_methods = character(0), bootstrap_ci_types = c("percentile", 
        "basic", "studentized", "bootstrap-t", "symmetric-percentile-t", "bca", "prepivoted", "double-bootstrap", 
        "calibrated", "smoothed"), bootstrap_pval_types = c("percentile", "symmetric", "studentized", 
        "bootstrap-t", "bca"), capabilities = c("bayesian_bootstrap", "jackknife", "nonparametric_bootstrap", 
        "randomization_bootstrap", "randomization_bootstrap_ci", "randomization_test", "wald"), default_procedure = "wald", 
        default_se_procedure = "wald", delta_shift_by_estimand = list(conditional = TRUE), estimands = "conditional", 
        estimate_types = c("raw", "jackknife_bc"), has_log_rank_test = TRUE, jackknife_units = c("observation", 
        "block", "cluster", "pair", "matched_set", "permuted_block", "observation_within_block"), m_out_of_n_ci_types = "basic", 
        m_out_of_n_pval_types = "centered", method_defaults = list(compute_wald_confidence_interval = list(
            alpha = 0.05), compute_wald_two_sided_pval = list(delta = 0), compute_asymp_confidence_interval = list(
            alpha = 0.05), compute_asymp_two_sided_pval = list(delta = 0), compute_bootstrap_confidence_interval = list(
            alpha = 0.05, B = 501, type = NULL, na.rm = TRUE, show_progress = TRUE, min_number_usable_samples = 5L, 
            reimpute_missing_vals_each_resample = FALSE, bootstrap_type = NULL), compute_bootstrap_two_sided_pval = list(
            delta = 0, B = 501, type = NULL, na.rm = FALSE, show_progress = TRUE, min_number_usable_samples = 5L, 
            min_fraction_usable_samples = 0.95, reimpute_missing_vals_each_resample = FALSE, alternative = "two.sided", 
            bootstrap_type = NULL), compute_bayesian_bootstrap_confidence_interval = list(alpha = 0.05, 
            B = 501, type = NULL, na.rm = TRUE, show_progress = TRUE, min_number_usable_samples = 5L, 
            weighting_unit_type = NULL), compute_bayesian_bootstrap_two_sided_pval = list(delta = 0, 
            B = 501, type = NULL, na.rm = FALSE, show_progress = TRUE, min_number_usable_samples = 5L, 
            weighting_unit_type = NULL, min_fraction_usable_samples = 0.95, alternative = "two.sided"), 
            compute_m_out_of_n_bootstrap_confidence_interval = list(alpha = 0.05, B = 501, m = NULL, 
                type = "basic", show_progress = TRUE, min_number_usable_samples = 5L, bootstrap_type = NULL, 
                scaling = "sqrt_n", min_fraction_usable_samples = 0.8, reimpute_missing_vals_each_resample = FALSE), 
            compute_m_out_of_n_bootstrap_two_sided_pval = list(delta = 0, B = 501, m = NULL, type = "centered", 
                show_progress = TRUE, min_number_usable_samples = 5L, bootstrap_type = NULL, scaling = "sqrt_n", 
                min_fraction_usable_samples = 0.8, reimpute_missing_vals_each_resample = FALSE, alternative = "two.sided"), 
            compute_subsampling_confidence_interval = list(alpha = 0.05, B = 501, b = NULL, type = "basic", 
                show_progress = TRUE, min_number_usable_samples = 5L, subsampling_type = NULL, scaling = "sqrt_n", 
                min_fraction_usable_samples = 0.8, reimpute_missing_vals_each_resample = FALSE), compute_subsampling_two_sided_pval = list(
                delta = 0, B = 501, b = NULL, type = "centered", show_progress = TRUE, min_number_usable_samples = 5L, 
                subsampling_type = NULL, scaling = "sqrt_n", min_fraction_usable_samples = 0.8, reimpute_missing_vals_each_resample = FALSE, 
                alternative = "two.sided"), compute_subsampling_sensitivity = list(B = 251, alpha = 0.05, 
                subsampling_type = NULL, scaling = "sqrt_n", show_progress = TRUE, reimpute_missing_vals_each_resample = FALSE), 
            compute_rand_confidence_interval = list(alpha = 0.05, r = 501, pval_epsilon = 0.005, show_progress = TRUE, 
                ci_search_control = NULL), compute_rand_two_sided_pval = list(r = 501, delta = 0, na.rm = TRUE, 
                show_progress = TRUE, permutations = NULL, alternative = "two.sided"), compute_rand_bootstrap_confidence_interval = list(
                alpha = 0.05, B = 501, pval_epsilon = 0.005, show_progress = TRUE, bootstrap_type = NULL, 
                type = "percentile", reimpute_missing_vals_each_resample = FALSE), compute_rand_bootstrap_two_sided_pval = list(
                B = 501, delta = 0, na.rm = TRUE, show_progress = TRUE, bootstrap_type = NULL, type = "percentile", 
                min_fraction_usable_samples = 0.95, reimpute_missing_vals_each_resample = FALSE, alternative = "two.sided"), 
            compute_exact_confidence_interval = list(), compute_exact_two_sided_pval_for_treatment_effect = list(), 
            compute_jackknife_std_error = list(unit = "auto"), compute_jackknife_estimate = list(unit = "auto"), 
            compute_jackknife_bias_estimate = list(unit = "auto"), compute_jackknife_wald_confidence_interval = list(
                alpha = 0.05, unit = "auto"), compute_jackknife_wald_two_sided_pval = list(delta = 0, 
                unit = "auto"), compute_asymp_log_rank_two_sided_pval_for_treatment_effect = list(delta = 0), 
            approximate_bootstrap_distribution_beta_hat_T = list(B = 501, show_progress = TRUE, bootstrap_type = NULL, 
                reimpute_missing_vals_each_resample = FALSE), approximate_bayesian_bootstrap_distribution_beta_hat_T = list(
                B = 501, show_progress = TRUE, weighting_unit_type = NULL), approximate_m_out_of_n_bootstrap_distribution_beta_hat_T = list(
                B = 501, m = NULL, show_progress = TRUE, bootstrap_type = NULL, scaling = "sqrt_n", reimpute_missing_vals_each_resample = FALSE), 
            approximate_subsampling_distribution_beta_hat_T = list(B = 501, b = NULL, show_progress = TRUE, 
                subsampling_type = NULL, scaling = "sqrt_n", reimpute_missing_vals_each_resample = FALSE), 
            approximate_rand_bootstrap_distribution_beta_hat_T = list(B = 501, delta = 0, show_progress = TRUE, 
                bootstrap_type = NULL, reimpute_missing_vals_each_resample = FALSE), approximate_randomization_distribution_beta_hat_T = list(
                r = 501, delta = 0, show_progress = TRUE, permutations = NULL), approximate_jackknife_distribution_beta_hat_T = list(
                unit = "auto")), no_effect_by_estimand = list(conditional = 0), rand_bootstrap_ci_types = c("percentile", 
        "studentized", "symmetric-percentile-t", "smoothed"), rand_bootstrap_pval_types = c("percentile", 
        "studentized", "symmetric-percentile-t", "smoothed"), rand_ci_types = "standard", rand_pval_has_alternative = TRUE, 
        rand_pval_has_type = FALSE, rand_pval_types = "standard", response_types = "survival", subsampling_ci_types = "basic", 
        subsampling_pval_types = "centered", testing_types = "wald", wald_df_types = "class_default", 
        wald_se_types = c("class_default", "jackknife"), wald_unavailable = FALSE), InferenceSurvivalRestrictedMeanDiff = list(
        asymp_native = FALSE, bayesian_bootstrap_ci_types = c("percentile", "basic", "wald", "studentized", 
        "bootstrap-t", "bca"), bayesian_bootstrap_pval_types = c("percentile", "symmetric", "wald", "studentized", 
        "bootstrap-t", "bca"), bootstrap_ci_type_methods = character(0), bootstrap_ci_types = c("percentile", 
        "basic", "studentized", "bootstrap-t", "symmetric-percentile-t", "bca", "prepivoted", "double-bootstrap", 
        "calibrated", "smoothed"), bootstrap_pval_types = c("percentile", "symmetric", "studentized", 
        "bootstrap-t", "bca"), capabilities = c("bayesian_bootstrap", "jackknife", "nonparametric_bootstrap", 
        "randomization_bootstrap", "randomization_test", "wald"), default_procedure = "wald", default_se_procedure = "wald", 
        delta_shift_by_estimand = list(conditional = TRUE), estimands = "conditional", estimate_types = c("raw", 
        "jackknife_bc"), has_log_rank_test = FALSE, jackknife_units = c("observation", "block", "cluster", 
        "pair", "matched_set", "permuted_block", "observation_within_block"), m_out_of_n_ci_types = "basic", 
        m_out_of_n_pval_types = "centered", method_defaults = list(compute_wald_confidence_interval = list(
            alpha = 0.05), compute_wald_two_sided_pval = list(delta = 0), compute_asymp_confidence_interval = list(
            alpha = 0.05), compute_asymp_two_sided_pval = list(delta = 0), compute_bootstrap_confidence_interval = list(
            alpha = 0.05, B = 501, type = NULL, na.rm = TRUE, show_progress = TRUE, min_number_usable_samples = 5L, 
            reimpute_missing_vals_each_resample = FALSE, bootstrap_type = NULL), compute_bootstrap_two_sided_pval = list(
            delta = 0, B = 501, type = NULL, na.rm = FALSE, show_progress = TRUE, min_number_usable_samples = 5L, 
            min_fraction_usable_samples = 0.95, reimpute_missing_vals_each_resample = FALSE, alternative = "two.sided", 
            bootstrap_type = NULL), compute_bayesian_bootstrap_confidence_interval = list(alpha = 0.05, 
            B = 501, type = NULL, na.rm = TRUE, show_progress = TRUE, min_number_usable_samples = 5L, 
            weighting_unit_type = NULL), compute_bayesian_bootstrap_two_sided_pval = list(delta = 0, 
            B = 501, type = NULL, na.rm = FALSE, show_progress = TRUE, min_number_usable_samples = 5L, 
            weighting_unit_type = NULL, min_fraction_usable_samples = 0.95, alternative = "two.sided"), 
            compute_m_out_of_n_bootstrap_confidence_interval = list(alpha = 0.05, B = 501, m = NULL, 
                type = "basic", show_progress = TRUE, min_number_usable_samples = 5L, bootstrap_type = NULL, 
                scaling = "sqrt_n", min_fraction_usable_samples = 0.8, reimpute_missing_vals_each_resample = FALSE), 
            compute_m_out_of_n_bootstrap_two_sided_pval = list(delta = 0, B = 501, m = NULL, type = "centered", 
                show_progress = TRUE, min_number_usable_samples = 5L, bootstrap_type = NULL, scaling = "sqrt_n", 
                min_fraction_usable_samples = 0.8, reimpute_missing_vals_each_resample = FALSE, alternative = "two.sided"), 
            compute_subsampling_confidence_interval = list(alpha = 0.05, B = 501, b = NULL, type = "basic", 
                show_progress = TRUE, min_number_usable_samples = 5L, subsampling_type = NULL, scaling = "sqrt_n", 
                min_fraction_usable_samples = 0.8, reimpute_missing_vals_each_resample = FALSE), compute_subsampling_two_sided_pval = list(
                delta = 0, B = 501, b = NULL, type = "centered", show_progress = TRUE, min_number_usable_samples = 5L, 
                subsampling_type = NULL, scaling = "sqrt_n", min_fraction_usable_samples = 0.8, reimpute_missing_vals_each_resample = FALSE, 
                alternative = "two.sided"), compute_subsampling_sensitivity = list(B = 251, alpha = 0.05, 
                subsampling_type = NULL, scaling = "sqrt_n", show_progress = TRUE, reimpute_missing_vals_each_resample = FALSE), 
            compute_rand_confidence_interval = list(alpha = 0.05, r = 501, pval_epsilon = 0.005, show_progress = TRUE, 
                ci_search_control = NULL), compute_rand_two_sided_pval = list(r = 501, delta = 0, na.rm = TRUE, 
                show_progress = TRUE, permutations = NULL, alternative = "two.sided"), compute_rand_bootstrap_confidence_interval = list(
                alpha = 0.05, B = 501, pval_epsilon = 0.005, show_progress = TRUE, bootstrap_type = NULL, 
                type = "percentile", reimpute_missing_vals_each_resample = FALSE), compute_rand_bootstrap_two_sided_pval = list(
                B = 501, delta = 0, na.rm = TRUE, show_progress = TRUE, bootstrap_type = NULL, type = "percentile", 
                min_fraction_usable_samples = 0.95, reimpute_missing_vals_each_resample = FALSE, alternative = "two.sided"), 
            compute_exact_confidence_interval = list(), compute_exact_two_sided_pval_for_treatment_effect = list(), 
            compute_jackknife_std_error = list(unit = "auto"), compute_jackknife_estimate = list(unit = "auto"), 
            compute_jackknife_bias_estimate = list(unit = "auto"), compute_jackknife_wald_confidence_interval = list(
                alpha = 0.05, unit = "auto"), compute_jackknife_wald_two_sided_pval = list(delta = 0, 
                unit = "auto"), approximate_bootstrap_distribution_beta_hat_T = list(B = 501, show_progress = TRUE, 
                bootstrap_type = NULL, reimpute_missing_vals_each_resample = FALSE), approximate_bayesian_bootstrap_distribution_beta_hat_T = list(
                B = 501, show_progress = TRUE, weighting_unit_type = NULL), approximate_m_out_of_n_bootstrap_distribution_beta_hat_T = list(
                B = 501, m = NULL, show_progress = TRUE, bootstrap_type = NULL, scaling = "sqrt_n", reimpute_missing_vals_each_resample = FALSE), 
            approximate_subsampling_distribution_beta_hat_T = list(B = 501, b = NULL, show_progress = TRUE, 
                subsampling_type = NULL, scaling = "sqrt_n", reimpute_missing_vals_each_resample = FALSE), 
            approximate_rand_bootstrap_distribution_beta_hat_T = list(B = 501, delta = 0, show_progress = TRUE, 
                bootstrap_type = NULL, reimpute_missing_vals_each_resample = FALSE), approximate_randomization_distribution_beta_hat_T = list(
                r = 501, delta = 0, show_progress = TRUE, permutations = NULL), approximate_jackknife_distribution_beta_hat_T = list(
                unit = "auto")), no_effect_by_estimand = list(conditional = 0), rand_bootstrap_ci_types = c("percentile", 
        "studentized", "symmetric-percentile-t", "smoothed"), rand_bootstrap_pval_types = c("percentile", 
        "studentized", "symmetric-percentile-t", "smoothed"), rand_ci_types = "standard", rand_pval_has_alternative = TRUE, 
        rand_pval_has_type = FALSE, rand_pval_types = "standard", response_types = "survival", subsampling_ci_types = "basic", 
        subsampling_pval_types = "centered", testing_types = "wald", wald_df_types = "class_default", 
        wald_se_types = c("class_default", "jackknife"), wald_unavailable = FALSE), InferenceSurvivalStratCoxPHRegr = list(
        asymp_native = FALSE, bayesian_bootstrap_ci_types = c("percentile", "basic", "wald", "studentized", 
        "bootstrap-t", "bca"), bayesian_bootstrap_pval_types = c("percentile", "symmetric", "wald", "studentized", 
        "bootstrap-t", "bca"), bootstrap_ci_type_methods = character(0), bootstrap_ci_types = c("percentile", 
        "basic", "studentized", "bootstrap-t", "symmetric-percentile-t", "bca", "prepivoted", "double-bootstrap", 
        "calibrated", "smoothed"), bootstrap_pval_types = c("percentile", "symmetric", "studentized", 
        "bootstrap-t", "bca"), capabilities = c("bayesian_bootstrap", "jackknife", "likelihood_tests", 
        "nonparametric_bootstrap", "parametric_likelihood_bootstrap", "randomization_bootstrap", "randomization_bootstrap_ci", 
        "randomization_test", "standard_model_cache", "wald"), default_procedure = "wald", default_se_procedure = "wald", 
        delta_shift_by_estimand = list(conditional = TRUE), estimands = "conditional", estimate_types = c("raw", 
        "param_bootstrap", "jackknife_bc"), has_log_rank_test = FALSE, information = c("auto", "observed"
        ), jackknife_units = c("observation", "block", "cluster", "pair", "matched_set", "permuted_block", 
        "observation_within_block"), likelihood_test_variance_default = "model", likelihood_test_variances = "model", 
        m_out_of_n_ci_types = "basic", m_out_of_n_pval_types = "centered", method_defaults = list(compute_wald_confidence_interval = list(
            alpha = 0.05), compute_wald_two_sided_pval = list(delta = 0), compute_asymp_confidence_interval = list(
            alpha = 0.05), compute_asymp_two_sided_pval = list(delta = 0), compute_bootstrap_confidence_interval = list(
            alpha = 0.05, B = 501, type = NULL, na.rm = TRUE, show_progress = TRUE, min_number_usable_samples = 5L, 
            reimpute_missing_vals_each_resample = FALSE, bootstrap_type = NULL), compute_bootstrap_two_sided_pval = list(
            delta = 0, B = 501, type = NULL, na.rm = FALSE, show_progress = TRUE, min_number_usable_samples = 5L, 
            min_fraction_usable_samples = 0.95, reimpute_missing_vals_each_resample = FALSE, alternative = "two.sided", 
            bootstrap_type = NULL), compute_bayesian_bootstrap_confidence_interval = list(alpha = 0.05, 
            B = 501, type = NULL, na.rm = TRUE, show_progress = TRUE, min_number_usable_samples = 5L, 
            weighting_unit_type = NULL), compute_bayesian_bootstrap_two_sided_pval = list(delta = 0, 
            B = 501, type = NULL, na.rm = FALSE, show_progress = TRUE, min_number_usable_samples = 5L, 
            weighting_unit_type = NULL, min_fraction_usable_samples = 0.95, alternative = "two.sided"), 
            compute_m_out_of_n_bootstrap_confidence_interval = list(alpha = 0.05, B = 501, m = NULL, 
                type = "basic", show_progress = TRUE, min_number_usable_samples = 5L, bootstrap_type = NULL, 
                scaling = "sqrt_n", min_fraction_usable_samples = 0.8, reimpute_missing_vals_each_resample = FALSE), 
            compute_m_out_of_n_bootstrap_two_sided_pval = list(delta = 0, B = 501, m = NULL, type = "centered", 
                show_progress = TRUE, min_number_usable_samples = 5L, bootstrap_type = NULL, scaling = "sqrt_n", 
                min_fraction_usable_samples = 0.8, reimpute_missing_vals_each_resample = FALSE, alternative = "two.sided"), 
            compute_subsampling_confidence_interval = list(alpha = 0.05, B = 501, b = NULL, type = "basic", 
                show_progress = TRUE, min_number_usable_samples = 5L, subsampling_type = NULL, scaling = "sqrt_n", 
                min_fraction_usable_samples = 0.8, reimpute_missing_vals_each_resample = FALSE), compute_subsampling_two_sided_pval = list(
                delta = 0, B = 501, b = NULL, type = "centered", show_progress = TRUE, min_number_usable_samples = 5L, 
                subsampling_type = NULL, scaling = "sqrt_n", min_fraction_usable_samples = 0.8, reimpute_missing_vals_each_resample = FALSE, 
                alternative = "two.sided"), compute_subsampling_sensitivity = list(B = 251, alpha = 0.05, 
                subsampling_type = NULL, scaling = "sqrt_n", show_progress = TRUE, reimpute_missing_vals_each_resample = FALSE), 
            compute_rand_confidence_interval = list(alpha = 0.05, r = 501, pval_epsilon = 0.005, show_progress = TRUE, 
                ci_search_control = NULL), compute_rand_two_sided_pval = list(r = 501, delta = 0, na.rm = TRUE, 
                show_progress = TRUE, permutations = NULL, alternative = "two.sided"), compute_rand_bootstrap_confidence_interval = list(
                alpha = 0.05, B = 501, pval_epsilon = 0.005, show_progress = TRUE, bootstrap_type = NULL, 
                type = "percentile", reimpute_missing_vals_each_resample = FALSE), compute_rand_bootstrap_two_sided_pval = list(
                B = 501, delta = 0, na.rm = TRUE, show_progress = TRUE, bootstrap_type = NULL, type = "percentile", 
                min_fraction_usable_samples = 0.95, reimpute_missing_vals_each_resample = FALSE, alternative = "two.sided"), 
            compute_exact_confidence_interval = list(), compute_exact_two_sided_pval_for_treatment_effect = list(), 
            compute_lik_ratio_bootstrap_confidence_interval = list(alpha = 0.05, B = 199, show_progress = FALSE, 
                min_number_usable_samples = 5L, max_attempts_per_replicate = 2L), compute_lik_ratio_bootstrap_two_sided_pval = list(
                delta = 0, B = 199, show_progress = FALSE, min_number_usable_samples = 5L, max_attempts_per_replicate = 2L), 
            compute_param_bootstrap_confidence_interval = list(alpha = 0.05, B = 199, show_progress = FALSE, 
                min_number_usable_samples = 5L, max_attempts_per_replicate = 2L), compute_param_bootstrap_pval = list(
                delta = "<required>", B = 199, show_progress = FALSE, min_number_usable_samples = 5L, 
                max_attempts_per_replicate = 2L), compute_param_bootstrap_estimate = list(B = 199, show_progress = FALSE, 
                min_number_usable_samples = 5L, max_attempts_per_replicate = 2L), compute_lik_ratio_bartlett_confidence_interval = list(
                alpha = 0.05, B = 99), compute_lik_ratio_bartlett_two_sided_pval = list(delta = 0, B = 99), 
            compute_lik_ratio_bartlett_approx_confidence_interval = list(alpha = 0.05, B = 99), compute_lik_ratio_bartlett_approx_two_sided_pval = list(
                delta = 0, B = 99), compute_jackknife_std_error = list(unit = "auto"), compute_jackknife_estimate = list(
                unit = "auto"), compute_jackknife_bias_estimate = list(unit = "auto"), compute_jackknife_wald_confidence_interval = list(
                alpha = 0.05, unit = "auto"), compute_jackknife_wald_two_sided_pval = list(delta = 0, 
                unit = "auto"), approximate_bootstrap_distribution_beta_hat_T = list(B = 501, show_progress = TRUE, 
                bootstrap_type = NULL, reimpute_missing_vals_each_resample = FALSE), approximate_bayesian_bootstrap_distribution_beta_hat_T = list(
                B = 501, show_progress = TRUE, weighting_unit_type = NULL), approximate_m_out_of_n_bootstrap_distribution_beta_hat_T = list(
                B = 501, m = NULL, show_progress = TRUE, bootstrap_type = NULL, scaling = "sqrt_n", reimpute_missing_vals_each_resample = FALSE), 
            approximate_subsampling_distribution_beta_hat_T = list(B = 501, b = NULL, show_progress = TRUE, 
                subsampling_type = NULL, scaling = "sqrt_n", reimpute_missing_vals_each_resample = FALSE), 
            approximate_rand_bootstrap_distribution_beta_hat_T = list(B = 501, delta = 0, show_progress = TRUE, 
                bootstrap_type = NULL, reimpute_missing_vals_each_resample = FALSE), approximate_randomization_distribution_beta_hat_T = list(
                r = 501, delta = 0, show_progress = TRUE, permutations = NULL), approximate_jackknife_distribution_beta_hat_T = list(
                unit = "auto")), no_effect_by_estimand = list(conditional = 0), rand_bootstrap_ci_types = c("percentile", 
        "studentized", "symmetric-percentile-t", "smoothed"), rand_bootstrap_pval_types = c("percentile", 
        "studentized", "symmetric-percentile-t", "smoothed"), rand_ci_types = "standard", rand_pval_has_alternative = TRUE, 
        rand_pval_has_type = FALSE, rand_pval_types = "standard", response_types = "survival", subsampling_ci_types = "basic", 
        subsampling_pval_types = "centered", testing_types = c("wald", "score", "gradient", "lik_ratio"
        ), wald_df_types = "class_default", wald_se_types = c("class_default", "jackknife"), wald_unavailable = FALSE), 
    InferenceSurvivalWeibullRegr = list(asymp_native = FALSE, bayesian_bootstrap_ci_types = c("percentile", 
    "basic", "wald", "studentized", "bootstrap-t", "bca"), bayesian_bootstrap_pval_types = c("percentile", 
    "symmetric", "wald", "studentized", "bootstrap-t", "bca"), bootstrap_ci_type_methods = character(0), 
        bootstrap_ci_types = c("percentile", "basic", "studentized", "bootstrap-t", "symmetric-percentile-t", 
        "bca", "prepivoted", "double-bootstrap", "calibrated", "smoothed"), bootstrap_pval_types = c("percentile", 
        "symmetric", "studentized", "bootstrap-t", "bca"), capabilities = c("bartlett_approximation", 
        "bayesian_bootstrap", "jackknife", "likelihood_tests", "nonparametric_bootstrap", "parametric_likelihood_bootstrap", 
        "randomization_bootstrap", "randomization_bootstrap_ci", "randomization_ci", "randomization_test", 
        "standard_model_cache", "wald"), default_procedure = "wald", default_se_procedure = "wald", delta_shift_by_estimand = list(
            conditional = TRUE), estimands = "conditional", estimate_types = c("raw", "param_bootstrap", 
        "jackknife_bc"), has_log_rank_test = FALSE, information = c("auto", "observed"), jackknife_units = c("observation", 
        "block", "cluster", "pair", "matched_set", "permuted_block", "observation_within_block"), likelihood_test_variance_default = "model", 
        likelihood_test_variances = "model", m_out_of_n_ci_types = "basic", m_out_of_n_pval_types = "centered", 
        method_defaults = list(compute_wald_confidence_interval = list(alpha = 0.05), compute_wald_two_sided_pval = list(
            delta = 0), compute_asymp_confidence_interval = list(alpha = 0.05), compute_asymp_two_sided_pval = list(
            delta = 0), compute_bootstrap_confidence_interval = list(alpha = 0.05, B = 501, type = NULL, 
            na.rm = TRUE, show_progress = TRUE, min_number_usable_samples = 5L, reimpute_missing_vals_each_resample = FALSE, 
            bootstrap_type = NULL), compute_bootstrap_two_sided_pval = list(delta = 0, B = 501, type = NULL, 
            na.rm = FALSE, show_progress = TRUE, min_number_usable_samples = 5L, min_fraction_usable_samples = 0.95, 
            reimpute_missing_vals_each_resample = FALSE, alternative = "two.sided", bootstrap_type = NULL), 
            compute_bayesian_bootstrap_confidence_interval = list(alpha = 0.05, B = 501, type = NULL, 
                na.rm = TRUE, show_progress = TRUE, min_number_usable_samples = 5L, weighting_unit_type = NULL), 
            compute_bayesian_bootstrap_two_sided_pval = list(delta = 0, B = 501, type = NULL, na.rm = FALSE, 
                show_progress = TRUE, min_number_usable_samples = 5L, weighting_unit_type = NULL, min_fraction_usable_samples = 0.95, 
                alternative = "two.sided"), compute_m_out_of_n_bootstrap_confidence_interval = list(alpha = 0.05, 
                B = 501, m = NULL, type = "basic", show_progress = TRUE, min_number_usable_samples = 5L, 
                bootstrap_type = NULL, scaling = "sqrt_n", min_fraction_usable_samples = 0.8, reimpute_missing_vals_each_resample = FALSE), 
            compute_m_out_of_n_bootstrap_two_sided_pval = list(delta = 0, B = 501, m = NULL, type = "centered", 
                show_progress = TRUE, min_number_usable_samples = 5L, bootstrap_type = NULL, scaling = "sqrt_n", 
                min_fraction_usable_samples = 0.8, reimpute_missing_vals_each_resample = FALSE, alternative = "two.sided"), 
            compute_subsampling_confidence_interval = list(alpha = 0.05, B = 501, b = NULL, type = "basic", 
                show_progress = TRUE, min_number_usable_samples = 5L, subsampling_type = NULL, scaling = "sqrt_n", 
                min_fraction_usable_samples = 0.8, reimpute_missing_vals_each_resample = FALSE), compute_subsampling_two_sided_pval = list(
                delta = 0, B = 501, b = NULL, type = "centered", show_progress = TRUE, min_number_usable_samples = 5L, 
                subsampling_type = NULL, scaling = "sqrt_n", min_fraction_usable_samples = 0.8, reimpute_missing_vals_each_resample = FALSE, 
                alternative = "two.sided"), compute_subsampling_sensitivity = list(B = 251, alpha = 0.05, 
                subsampling_type = NULL, scaling = "sqrt_n", show_progress = TRUE, reimpute_missing_vals_each_resample = FALSE), 
            compute_rand_confidence_interval = list(alpha = 0.05, r = 501, pval_epsilon = 0.005, show_progress = TRUE, 
                type = NULL, ci_search_control = NULL), compute_rand_two_sided_pval = list(r = 501, delta = 0, 
                na.rm = TRUE, show_progress = TRUE, permutations = NULL, alternative = "two.sided"), 
            compute_rand_bootstrap_confidence_interval = list(alpha = 0.05, B = 501, pval_epsilon = 0.005, 
                show_progress = TRUE, bootstrap_type = NULL, type = "percentile", reimpute_missing_vals_each_resample = FALSE), 
            compute_rand_bootstrap_two_sided_pval = list(B = 501, delta = 0, na.rm = TRUE, show_progress = TRUE, 
                bootstrap_type = NULL, type = "percentile", min_fraction_usable_samples = 0.95, reimpute_missing_vals_each_resample = FALSE, 
                alternative = "two.sided"), compute_exact_confidence_interval = list(), compute_exact_two_sided_pval_for_treatment_effect = list(), 
            compute_lik_ratio_bootstrap_confidence_interval = list(alpha = 0.05, B = 199, show_progress = FALSE, 
                min_number_usable_samples = 5L, max_attempts_per_replicate = 2L), compute_lik_ratio_bootstrap_two_sided_pval = list(
                delta = 0, B = 199, show_progress = FALSE, min_number_usable_samples = 5L, max_attempts_per_replicate = 2L), 
            compute_param_bootstrap_confidence_interval = list(alpha = 0.05, B = 199, show_progress = FALSE, 
                min_number_usable_samples = 5L, max_attempts_per_replicate = 2L), compute_param_bootstrap_pval = list(
                delta = "<required>", B = 199, show_progress = FALSE, min_number_usable_samples = 5L, 
                max_attempts_per_replicate = 2L), compute_param_bootstrap_estimate = list(B = 199, show_progress = FALSE, 
                min_number_usable_samples = 5L, max_attempts_per_replicate = 2L), compute_lik_ratio_bartlett_confidence_interval = list(
                alpha = 0.05, B = 99), compute_lik_ratio_bartlett_two_sided_pval = list(delta = 0, B = 99), 
            compute_lik_ratio_bartlett_approx_confidence_interval = list(alpha = 0.05, B = 99), compute_lik_ratio_bartlett_approx_two_sided_pval = list(
                delta = 0, B = 99), compute_jackknife_std_error = list(unit = "auto"), compute_jackknife_estimate = list(
                unit = "auto"), compute_jackknife_bias_estimate = list(unit = "auto"), compute_jackknife_wald_confidence_interval = list(
                alpha = 0.05, unit = "auto"), compute_jackknife_wald_two_sided_pval = list(delta = 0, 
                unit = "auto"), approximate_bootstrap_distribution_beta_hat_T = list(B = 501, show_progress = TRUE, 
                bootstrap_type = NULL, reimpute_missing_vals_each_resample = FALSE), approximate_bayesian_bootstrap_distribution_beta_hat_T = list(
                B = 501, show_progress = TRUE, weighting_unit_type = NULL), approximate_m_out_of_n_bootstrap_distribution_beta_hat_T = list(
                B = 501, m = NULL, show_progress = TRUE, bootstrap_type = NULL, scaling = "sqrt_n", reimpute_missing_vals_each_resample = FALSE), 
            approximate_subsampling_distribution_beta_hat_T = list(B = 501, b = NULL, show_progress = TRUE, 
                subsampling_type = NULL, scaling = "sqrt_n", reimpute_missing_vals_each_resample = FALSE), 
            approximate_rand_bootstrap_distribution_beta_hat_T = list(B = 501, delta = 0, show_progress = TRUE, 
                bootstrap_type = NULL, reimpute_missing_vals_each_resample = FALSE), approximate_randomization_distribution_beta_hat_T = list(
                r = 501, delta = 0, show_progress = TRUE, permutations = NULL), approximate_jackknife_distribution_beta_hat_T = list(
                unit = "auto")), no_effect_by_estimand = list(conditional = 0), rand_bootstrap_ci_types = c("percentile", 
        "studentized", "symmetric-percentile-t", "smoothed"), rand_bootstrap_pval_types = c("percentile", 
        "studentized", "symmetric-percentile-t", "smoothed"), rand_ci_types = "standard", rand_pval_has_alternative = TRUE, 
        rand_pval_has_type = FALSE, rand_pval_types = "standard", response_types = "survival", subsampling_ci_types = "basic", 
        subsampling_pval_types = "centered", testing_types = c("wald", "score", "gradient", "lik_ratio", 
        "lik_ratio_bartlett_approx"), wald_df_types = "class_default", wald_se_types = c("class_default", 
        "jackknife"), wald_unavailable = FALSE))
