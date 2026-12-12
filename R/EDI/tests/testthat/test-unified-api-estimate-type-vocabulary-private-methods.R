# v1.1.0-TODO-299, Phase 4 item R3 (unified_procedure_api.md §14 "Roadmap-audit additions"): each estimate-type
# vocabulary entry (inference_all_abstract.R) is {private_method, se_method, returns_vector, nests_resampling,
# families} plus the compute_estimate(procedure = ) tuning family; no entry names a public method; the Wald path
# uses a type's se_method when it has one; the tuning family is read from the entry.

library(testthat)
library(EDI)

vocab_fields = c("private_method", "se_method", "returns_vector", "nests_resampling", "families")

test_that("every vocabulary entry has the R3 shape and names private methods only", {
	vocab = EDI:::Inference$private_methods$estimate_type_vocabulary()
	expect_true(all(c("raw", "param_bootstrap", "jackknife_bc") %in% names(vocab)))
	families = unique(unlist(EDI:::EDI_UNIFIED_FAMILIES_BY_VERB))
	for (et in names(vocab)) {
		e = vocab[[et]]
		expect_true(all(vocab_fields %in% names(e)), info = et)
		expect_false("method" %in% names(e), info = et)
		expect_false("supplies_se" %in% names(e), info = et)
		expect_true(is.character(e$private_method) && length(e$private_method) == 1L, info = et)
		expect_true(is.null(e$se_method) || (is.character(e$se_method) && length(e$se_method) == 1L), info = et)
		expect_true(is.logical(e$returns_vector) && length(e$returns_vector) == 1L, info = et)
		expect_true(is.logical(e$nests_resampling) && length(e$nests_resampling) == 1L, info = et)
		expect_true(all(e$families %in% families), info = et)
		if (!is.null(e$tuning_family)) {
			expect_true(e$tuning_family %in% ls(EDI:::EDI_UNIFIED_FAMILY_SCHEMA), info = et)
			expect_true(is.function(e$tuning_default) && is.function(e$tuning_args), info = et)
			expect_identical(e$tuning_default()$family, e$tuning_family, info = et)
		}
	}
	# the corrections nest resampling and supply no SE of their own, so the Wald family is not theirs
	for (et in c("param_bootstrap", "jackknife_bc")) {
		expect_true(vocab[[et]]$nests_resampling, info = et)
		expect_null(vocab[[et]]$se_method, info = et)
		expect_false("wald" %in% vocab[[et]]$families, info = et)
	}
	expect_identical(vocab$param_bootstrap$tuning_family, "param_bootstrap")
	expect_identical(vocab$jackknife_bc$tuning_family, "jackknife")
	expect_null(vocab$raw$tuning_family)
	expect_true("wald" %in% vocab$raw$families)
})

test_that("the named methods are private methods of the objects, never public ones", {
	skip_on_cran()
	for (cl in c("InferenceContinOLS", "InferenceCountPoisson", "InferenceIncidLogRegr", "InferenceSurvivalCoxPHRegr")) {
		inf = unified_api_fixture_object(cl)
		priv = inf$.__enclos_env__$private
		for (e in priv$estimate_type_vocabulary()) {
			for (m in c(e$private_method, e$se_method)) {
				expect_true(is.function(priv[[m]]), info = paste(cl, m))
				expect_null(inf[[m]], info = paste(cl, m))
			}
		}
	}
})

test_that("the typed estimates and their compute_estimate(procedure = ) tuning run through the private methods", {
	skip_on_cran()
	pois = unified_api_fixture_object("InferenceCountPoisson")
	old = pois$duplicate()
	jk = pois$compute_estimate(estimate_type = "jackknife_bc")
	expect_equal(as.numeric(jk), edi_test_removed_method(old, "compute_jackknife_estimate")())
	jk_obs = pois$compute_estimate(estimate_type = "jackknife_bc", procedure = edi_jackknife(unit = "observation"))
	expect_equal(as.numeric(jk_obs), edi_test_removed_method(pois$duplicate(), "compute_jackknife_estimate")(unit = "observation"))
	expect_identical(procedure_used(jk_obs)$args$unit, "observation")
	# a procedure of another family is refused, naming the vocabulary's tuning family
	expect_error(pois$compute_estimate(estimate_type = "jackknife_bc", procedure = edi_bootstrap()), class = "edi_invalid_argument")
	expect_error(pois$compute_estimate(procedure = edi_jackknife()), class = "edi_invalid_argument")
})

# A test-only type with its own standard error: the Wald path must use its se_method.
se_calls = new.env()
se_calls$n = 0L
MockSeOLS = R6::R6Class("MockSeOLS", inherit = InferenceContinOLS, lock_objects = FALSE,
	private = list(
		compute_mock_se_estimate = function() private$compute_raw_estimate(estimate_only = TRUE) + 0.25,
		mock_se_method = function() { se_calls$n = se_calls$n + 1L; 0.5 },
		estimate_type_vocabulary = function() c(super$estimate_type_vocabulary(),
			list(mock_se = list(private_method = "compute_mock_se_estimate", se_method = "mock_se_method", returns_vector = FALSE,
				nests_resampling = FALSE, families = c("wald", "bootstrap", "randomization"))))
	)
)
register_mock_se = function(env = parent.frame()) {
	reg = EDI:::EDI_INFERENCE_CLASS_REGISTRY
	if (exists("MockSeOLS", envir = reg, inherits = FALSE)) rm("MockSeOLS", envir = reg)
	parent_meta = EDI:::get_inference_class_metadata("InferenceContinOLS")
	meta = parent_meta[setdiff(names(parent_meta), c("name", "parent", "direct_components"))]
	meta$estimate_types = c("raw", "param_bootstrap", "jackknife_bc", "mock_se")
	meta$exported = FALSE
	EDI:::register_inference_class("MockSeOLS", parent = "InferenceContinOLS", metadata = meta, direct_components = character())
	support = EDI:::EDI_UNIFIED_CLASS_SUPPORT
	old_support = support
	support$MockSeOLS = support$InferenceContinOLS
	support$MockSeOLS$estimate_types = c(support$InferenceContinOLS$estimate_types, "mock_se")
	utils::assignInNamespace("EDI_UNIFIED_CLASS_SUPPORT", support, ns = "EDI")
	withr::defer({
		utils::assignInNamespace("EDI_UNIFIED_CLASS_SUPPORT", old_support, ns = "EDI")
		rm("MockSeOLS", envir = reg)
		EDI:::clear_inference_effective_metadata_cache()
	}, envir = env)
}

test_that("edi_wald() under a type with an se_method uses that type's estimate and SE", {
	skip_on_cran()
	register_mock_se()
	ols = unified_api_fixture_object("InferenceContinOLS")
	inf = MockSeOLS$new(ols$.__enclos_env__$private$des_obj, verbose = FALSE)
	raw = as.numeric(inf$compute_estimate())
	est = inf$compute_estimate(estimate_type = "mock_se")
	expect_equal(as.numeric(est), raw + 0.25)
	n0 = se_calls$n
	se = inf$compute_se(procedure = edi_wald(), estimate_type = "mock_se")
	expect_equal(as.numeric(se), 0.5)
	expect_gt(se_calls$n, n0)
	ci = inf$compute_ci(procedure = edi_wald(), estimate_type = "mock_se")
	dfv = attr(ci, "diagnostics")$df
	q = if (is.finite(dfv)) stats::qt(0.975, dfv) else stats::qnorm(0.975)
	expect_equal(as.numeric(ci), raw + 0.25 + c(-1, 1) * q * 0.5)
	p = inf$compute_pval(procedure = edi_wald(), estimate_type = "mock_se", delta = 0.1)
	z = (raw + 0.25 - 0.1) / 0.5
	expect_equal(as.numeric(p), if (is.finite(dfv)) 2 * stats::pt(-abs(z), dfv) else 2 * stats::pnorm(-abs(z)))
	# raw calls are unchanged (the class's own Wald)
	expect_equal(as.numeric(inf$compute_ci(procedure = edi_wald())), as.numeric(ols$compute_ci(procedure = edi_wald())))
	# a correction without an SE of its own is still refused on the Wald path
	expect_error(inf$compute_ci(procedure = edi_wald(), estimate_type = "jackknife_bc"), class = "edi_estimate_type_wald_unsupported")
})
