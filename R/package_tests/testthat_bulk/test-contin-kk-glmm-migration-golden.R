library(testthat)
library(EDI)

# InferenceContinKKGLMM migration (fix_inference_hierarchy.md, "KK And IVWC
# Estimators", "Migrate KK GEE and GLMM classes"): flipped from the hybrid
# `define_inference_class(inherit = InferenceParamBootstrap, components =
# "KKGLMM")` state (already a factory call, but still R6-inheriting
# BayesianBootstrap/ParametricLikelihoodBootstrap instead of composing them
# explicitly) to `inherit = Inference` with `components = c("BayesianBootstrap",
# "ParametricLikelihoodBootstrap", "KKGLMM")` -- the same hybrid-state fix as
# InferenceOrdinalPropOddsRegr/InferenceOrdinalAdjCatLogitRegr earlier this
# stretch. No method bodies were touched (only pins/overrides/metadata
# added), so the legacy fixture below is the pre-migration file content
# verbatim (fixtures/legacy_contin_kk_glmm.R, copied from the committed
# source before this migration's edits, with the top-level class renamed to
# avoid colliding with the real migrated class) -- sourced into a child
# environment of the EDI namespace (not the namespace itself, which is
# locked against new top-level bindings) so `define_inference_class`/
# `InferenceParamBootstrap`/`KKGLMM` etc. resolve normally.
make_contin_kk_glmm_legacy_generator = function() {
	env = new.env(parent = asNamespace("EDI"))
	sys.source(testthat::test_path("fixtures", "legacy_contin_kk_glmm.R"), envir = env)
	get("InferenceContinKKGLMMLegacyOrig", envir = env)
}

contin_kk_glmm_golden_design = function(n = 24L, seed = 20260819L) {
	inference_migration_with_seed(seed, {
		X = data.frame(x1 = rnorm(n), x2 = rnorm(n))
		des = DesignSeqOneByOneKK14$new(n = n, response_type = "continuous", verbose = FALSE)
		for (i in seq_len(n)) {
			w_i = des$add_one_subject_to_experiment_and_assign(X[i, , drop = FALSE])
			des$add_one_subject_response(i, 0.6 * ((w_i + 1) / 2) + 0.3 * X$x1[i] + rnorm(1L, sd = 0.8))
		}
		des
	})
}

# v1.0.5 TODO-167 (9c9b2cab, 2026-10-29) deliberately changed the likelihood
# context after this migration: the Gaussian LMM information is now block-
# diagonal between beta and the variance parameters (expected information),
# and fit_null also refits from the full-fit start and keeps the lower nll.
# The frozen legacy fixture predates that fix, so every label built on the
# information matrix or the null fit legitimately differs from it (Wald by
# ~1.5e-6, score/LR CIs by up to ~0.19). Re-confirmed locally 2026-11-03:
# exactly these seven labels differ; all other labels still match the legacy.
# TODO-17 changes the randomization statistic to use treatment-free variances.
# Its draws have a separate dense-covariance reference in the GLS test file.
contin_kk_glmm_changed_labels = c(
	"wald_ci", "wald_pval", "score_ci", "score_pval",
	"lik_ratio_ci", "gradient_ci", "param_boot_ci", "randomization_distr"
)

test_that("InferenceContinKKGLMM migration produces identical outputs", {
	Legacy = make_contin_kk_glmm_legacy_generator()
	des = contin_kk_glmm_golden_design()
	legacy = Legacy$new(des)
	migrated = InferenceContinKKGLMM$new(des)
	for (label in names(inference_migration_method_calls)) {
		spec = inference_migration_method_calls[[label]]
		legacy$set_seed(20260819L)
		legacy_result = inference_migration_with_seed(20260819L,
			inference_migration_call_optional_method(legacy, spec$method, spec$args))
		migrated$set_seed(20260819L)
		migrated_result = inference_migration_with_seed(20260819L,
			inference_migration_call_optional_method(migrated, spec$method, spec$args))
		if (legacy_result$status %in% c("absent", "unsupported") &&
				migrated_result$status %in% c("absent", "unsupported")) {
			next
		}
		expect_identical(legacy_result$status, migrated_result$status, info = label)
		if (label %in% contin_kk_glmm_changed_labels) {
			# Intentional behavior change, not migration drift: only require a
			# finite migrated result.
			expect_true(all(is.finite(as.numeric(migrated_result$value))), info = label)
			next
		}
		if (identical(legacy_result$status, "ok")) {
			expect_equal(migrated_result$value, legacy_result$value, tolerance = 1e-6, info = label)
		}
	}
})

test_that("InferenceContinKKGLMM is marked migrated", {
	EDI:::populate_inference_class_registry()
	metadata = EDI:::get_inference_class_metadata("InferenceContinKKGLMM")
	expect_identical(metadata$parent, "Inference")
	manifest = EDI:::inference_hierarchy_migration_manifest_as_list()
	expect_identical(manifest[["InferenceContinKKGLMM"]]$migration_status, "migrated")
})
