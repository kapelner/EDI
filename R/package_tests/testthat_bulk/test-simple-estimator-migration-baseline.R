library(testthat)
library(EDI)

simple_estimator_expected_classes = c(
	"InferenceAllSimpleAverageDiff",
	"InferenceAllSimpleMeanDiffPooledVar",
	"InferenceAllKKMeanDiffIVWC",
	"InferenceAllSimpleWilcox",
	"InferenceAllKKWilcoxIVWC"
)

# Private-owner counts (2026-09-21): +7 on every class for the weighted-refit isolation
# members (weighted_refit_impl/_depth, last_weighted_refit, install_/run_isolated_...,
# weighted_refit_se, weighted_refit_is_nonestimable); the KK IVWC class nets +1 because the
# dead reused-worker KK bootstrap methods (6) were deleted in a18354bc.
# add_rand_bootstrap_smooth_noise is now a shared private implementation hook.
# 2026-09-23: +1 more on every class for reused_worker_preserved_cache_keys, the new
# shared private field from stale_worker_cache_resampling.md's cache-reset fix.
# Keep the exact structural snapshots, including that intentional new binding.
# 2026-10-11: +4 more on the three simple_mean_difference classes, +3 more on
# the two wilcoxon_rank classes (314->318, 317->321, 325->329, 299->302,
# 312->315) from private fields/methods added to shared bases since the last
# snapshot update; re-confirmed via EDI:::simple_estimator_behavior_manifest()
# against the real registry, not guessed.
# 2026-10-22: +1 public on every class (clear_randomization_cache(), Inference; seeded
# randomization draws) and +6 private owners on every class: effective_draw_seed,
# seed_global_rng_for_draws (seeded randomization draws), bootstrap_outcome_scale,
# signal_unsupported_procedure + cache_procedure_failure (TODO-116 procedure-failure
# handling), cluster_independence_warned (cluster-design independence warning).
# Counts re-confirmed via EDI:::simple_estimator_behavior_manifest().
# 2026-10-22 (later): +1 private owner on every class for
# finalize_bootstrap_statistics_matrix (v1.0.5 TODO-57 bootstrap-statistics cache,
# NonparametricBootstrap). Re-confirmed via the manifest: 327/330/338/311/324.
# 2026-10-22 (v1.0.5 TODO-97): -1 private owner on every class for the deleted
# load_resampling_draw_into_worker() dispatcher (decision 2); the ResamplingCore
# extraction itself moves methods between components without changing any class's
# private owner set. Re-confirmed via EDI:::simple_estimator_behavior_manifest()
# after the refactor: 326/329/337/310/323.
# 2026-11-03 (v1.0.5 TODO-183): +1 private owner on every class for the
# requires_even_allocation() capability flag on the Inference root. Re-confirmed via
# EDI:::simple_estimator_behavior_manifest(): 327/330/338/311/324.
# 2026-11-10: +1 public method on every class for get_procedure_validity() on the
# Inference root (procedure validity lookup, commit 168c2e92): 66/66/66/60/60.
# 2026-11-16: +1 private method on every class for rand_likelihood_is_nonconcave()
# (rand warm-start chaining gated on likelihood_concave; release_v1_0_6.md TODO-6):
# private owners 328/331/339/312/325.
# 2026-11-18 (abd7e49d, v1.0.6 fixes): +8 private owners on every class -- the
# helpers warn_hardened_column_drop (v1.0.6-TODO-92), randomization_null_censoring_bounds
# and rand_bootstrap_null_censoring_bounds (v1.0.6-TODO-95), bootstrap_estimand_on_link_scale,
# bootstrap_link_scale_ci_plausible, jackknife_full_fit_is_separated, plus their supporting
# private fields. Private owners 336/339/347/320/333 at the committed source.
# 2026-11-19 (v1.0.6-TODO-122): +4 private owners on every class for the
# perfect_predictor_* fields (dropped/full_X/n_recorded/state) added by v1.0.6-TODO-108.
# Re-confirmed via EDI:::simple_estimator_behavior_manifest() against a HEAD copy: these four
# names are the only difference. Private owners 340/343/351/324/337.
# 2026-11-19 (same re-pin): +2 more private owners on every class for
# bootstrap_estimand_is_raw_ratio and bootstrap_ci_estimates_extreme
# (NonparametricBootstrap, v1.0.6-TODO-109 / v1.0.6-TODO-121 work, uncommitted when pinned).
# Re-confirmed via the manifest: private owners 342/345/353/326/339.
# 2026-11-19 (v1.0.6-TODO-139): +1 private owner on every class for
# resampling_centered_pivot_for_inference (NonparametricBootstrap; shared m-out-of-n /
# subsampling CI and p-value setup). Re-confirmed via the manifest: it is the only new name.
# Private owners 343/346/354/327/340.
# 2026-11-19 (v1.0.6-TODO-141): +1 private owner on every class for
# select_resampling_size_from_spec (NonparametricBootstrap; list b / m size selection shared
# by the generic setup and the risk-ratio log-scale pivots). Re-confirmed via the manifest.
# Private owners 344/347/355/328/341.
# 2026-11-19 (v1.0.6-TODO-1): +2 private owners on every class for jackknife_stratified_layout
# and jackknife_replicate_strata (NonparametricBootstrap; the permuted-block / within-stratum
# jackknife units). Private owners 346/349/357/330/343.
# 2026-11-19 (v1.0.6-TODO-149 item (4)): +3 public methods on every class for the root
# set_estimand() / get_estimand() / get_supported_estimands() (classed
# edi_estimand_not_supported error; MarginalEstimand overrides them) and +1 private owner
# for stop_estimand_not_supported(). Also +1 private owner on InferenceAllKKMeanDiffIVWC for
# compute_weighted_estimate_ivwc (v1.0.6-TODO-158, 5bdb9dfb, not pinned until now).
# Re-confirmed via EDI:::simple_estimator_behavior_manifest(): public 69/69/69/63/63,
# private owners 347/350/359/331/344.
# 2026-11-24 (d06dbb6f, v1.0.6-TODO-216): +1 private owner on every class for
# warm_start_on_separation_boundary() on the Inference root (count-model warm-start guard).
# Private owners 348/351/360/332/345.
# 2026-12-07 (v1.1.0-TODO-299 Phase 4): the removed public procedure methods are private `<name>_private`
# implementations, and inference_public_method_names() now lists private methods too (the capability tables name
# the private implementations), so current_public_methods counts the private methods: 354/358/364/337/347.
# Private owners 416/420/427/396/407 (the `_private` implementations, plus the verb-API private helpers added in
# Phases 3-4). Duplicate private owners: compute_asymp_confidence_interval_private and
# compute_asymp_two_sided_pval_private are defined on the class and on the Inference root (as their public
# predecessors were); InferenceAllKKWilcoxIVWC also overrides randomization_statistic_is_estimate() (fc14c6d9,
# 2026-12-03). Re-confirmed via EDI:::simple_estimator_behavior_manifest().
simple_estimator_expected_current = list(
	InferenceAllSimpleAverageDiff = list(
		family = "simple_mean_difference",
		parent = "Inference",
		public_count = 354L,
		private_owner_count = 416L,
		duplicate_private_owner_count = 2L,
		target_components = c(
			"RandomizationTest", "RandomizationCI", "NonparametricBootstrap",
			"RandomizationBootstrap", "RandomizationBootstrapCI",
			"BayesianBootstrap", "Jackknife", "Wald"
		),
		dropped_capabilities = c("likelihood_tests", "parametric_likelihood_bootstrap")
	),
	InferenceAllSimpleMeanDiffPooledVar = list(
		family = "simple_mean_difference",
		parent = "Inference",
		public_count = 358L,
		private_owner_count = 420L,
		duplicate_private_owner_count = 2L,
		target_components = c(
			"RandomizationTest", "RandomizationCI", "NonparametricBootstrap",
			"RandomizationBootstrap", "RandomizationBootstrapCI",
			"BayesianBootstrap", "Jackknife", "Wald"
		),
		dropped_capabilities = c("likelihood_tests", "parametric_likelihood_bootstrap")
	),
	InferenceAllKKMeanDiffIVWC = list(
		family = "simple_mean_difference",
		parent = "Inference",
		public_count = 364L,
		private_owner_count = 427L,
		duplicate_private_owner_count = 2L,
		target_components = c(
			"RandomizationTest", "RandomizationCI", "NonparametricBootstrap",
			"RandomizationBootstrap", "RandomizationBootstrapCI",
			"BayesianBootstrap", "Jackknife", "Wald",
			"KKPassThrough", "KKCompound"
		),
		dropped_capabilities = "likelihood_tests"
	),
	InferenceAllSimpleWilcox = list(
		family = "wilcoxon_rank",
		parent = "Inference",
		public_count = 337L,
		private_owner_count = 396L,
		duplicate_private_owner_count = 2L,
		target_components = c(
			"RandomizationTest", "RandomizationCI", "NonparametricBootstrap",
			"RandomizationBootstrap", "RandomizationBootstrapCI", "Jackknife", "Wald"
		),
		dropped_capabilities = c("bayesian_bootstrap", "likelihood_tests", "parametric_likelihood_bootstrap")
	),
	InferenceAllKKWilcoxIVWC = list(
		family = "wilcoxon_rank",
		parent = "Inference",
		public_count = 347L,
		private_owner_count = 407L,
		duplicate_private_owner_count = 3L,
		target_components = c(
			"RandomizationTest", "RandomizationCI", "NonparametricBootstrap",
			"RandomizationBootstrap", "RandomizationBootstrapCI", "Jackknife", "Wald",
			"KKWilcoxIVWC"
		),
		dropped_capabilities = c("bayesian_bootstrap", "likelihood_tests", "parametric_likelihood_bootstrap")
	)
)

test_that("simple estimator migration groups are recorded", {
	EDI:::populate_inference_class_registry()
	groups = EDI:::simple_estimator_migration_groups()
	counts = EDI:::simple_estimator_migration_counts()

	expect_identical(
		groups$simple_mean_difference,
		c(
			"InferenceAllKKMeanDiffIVWC",
			"InferenceAllSimpleAverageDiff",
			"InferenceAllSimpleMeanDiffPooledVar"
		)
	)
	expect_identical(
		groups$wilcoxon_rank,
		c("InferenceAllKKWilcoxIVWC", "InferenceAllSimpleWilcox")
	)
	expect_identical(
		counts,
		data.frame(
			family = c("simple_mean_difference", "wilcoxon_rank"),
			total = c(3L, 2L),
			migrated = c(3L, 2L),
			pending = c(0L, 0L),
			stringsAsFactors = FALSE
		)
	)
})

test_that("simple estimator migration manifest records current structure", {
	EDI:::populate_inference_class_registry()
	manifest = EDI:::simple_estimator_behavior_manifest()

	expect_identical(names(manifest), simple_estimator_expected_classes)
	for (class_name in names(simple_estimator_expected_current)) {
		expected = simple_estimator_expected_current[[class_name]]
		record = manifest[[class_name]]

		expect_identical(record$family, expected$family, info = class_name)
		expect_identical(record$current_parent, expected$parent, info = class_name)
		expect_identical(length(record$current_public_methods), expected$public_count, info = class_name)
		expect_identical(length(record$private_owner_names), expected$private_owner_count, info = class_name)
		expect_true("add_rand_bootstrap_smooth_noise" %in% record$private_owner_names, info = class_name)
		if (is.na(expected$duplicate_private_owner_count)) {
			expect_true(length(record$duplicate_private_owner_names) > 0L, info = class_name)
		} else {
		expect_identical(length(record$duplicate_private_owner_names), expected$duplicate_private_owner_count, info = class_name)
		}
		expect_identical(record$migration_status, "migrated", info = class_name)
		expect_setequal(
			record$migration_evidence,
			EDI:::EDI_NO_LIKELIHOOD_MIGRATION_REQUIRED_EVIDENCE
		)
		expect_true("compute_estimate" %in% record$current_public_methods, info = class_name)
		expect_true("compute_asymp_confidence_interval_private" %in% record$current_public_methods, info = class_name)
		expect_true("compute_asymp_two_sided_pval_private" %in% record$current_public_methods, info = class_name)
		if (identical(record$family, "wilcoxon_rank")) {
			expect_true("compute_rand_bootstrap_confidence_interval_private" %in% record$current_public_methods, info = class_name)
		}
	}
})

test_that("simple estimator retained and dropped capability decisions are explicit", {
	EDI:::populate_inference_class_registry()
	manifest = EDI:::simple_estimator_behavior_manifest()

	for (class_name in names(simple_estimator_expected_current)) {
		expected = simple_estimator_expected_current[[class_name]]
		record = manifest[[class_name]]
		dropped_methods = EDI:::inference_optional_method_names_for_capabilities(expected$dropped_capabilities)

		expect_identical(record$target_parent, "Inference", info = class_name)
		expect_identical(record$target_components, expected$target_components, info = class_name)
		expect_true(all(record$intentional_public_methods %in% record$current_public_methods), info = class_name)
		remaining_dropped_methods = intersect(dropped_methods, record$current_public_methods)
		remaining_dropped_methods = setdiff(remaining_dropped_methods, c("get_supported_testing_types", "set_testing_type"))
		expect_true(all(remaining_dropped_methods %in% record$legacy_optional_surface), info = class_name)
		expect_false(any(dropped_methods %in% record$intentional_public_methods), info = class_name)
		expect_identical(record$legacy_optional_surface, character(), info = class_name)
	}
})

test_that("reviewed simple estimators are marked migrated through no-likelihood gate", {
	EDI:::populate_inference_class_registry()

	expect_silent(EDI:::mark_simple_estimator_classes_migrated(simple_estimator_expected_classes))
	for (class_name in simple_estimator_expected_classes) {
		expect_identical(
			EDI:::get_inference_hierarchy_migration_record(class_name)$migration_status,
			"migrated",
			info = class_name
		)
	}
})
