library(testthat)
library(EDI)

# Small predicates / derivations behind the inference suite and the zero-augmented count models:
#  * inference_class_split_caps_run: greedy left-to-right split of an all-caps run into the known class acronyms (longest table order), single letters otherwise
#  * run_all_inference_derive_method_priority: passes valid sentinel entries through unchanged, errors naming a sentinel with no spec builder
#  * zero_augmented_data_has_no_mle: TRUE only for HURDLE fits whose positive counts are all exactly 1 (NA / non-positive values ignored)
#  * inference_class_accepts_model_formula: inspects the effective R6 initializer,
#    including inherited methods and lazy component initializers.

ns <- asNamespace("EDI"); G <- function(nm) get(nm, envir = ns)

test_that("split_caps_run splits an all-caps run into the known acronyms in table order and single letters otherwise", {
	f <- G("inference_class_split_caps_run")
	expect_identical(f("KKCLMM"), c("KK", "CLMM"))
	expect_identical(f("IVWCKKGLMM"), c("IVWC", "KK", "GLMM"))
	expect_identical(f("GEE"), "GEE"); expect_identical(f("KK21"), "KK21"); expect_identical(f("KK14"), "KK14")
	expect_identical(f("XYZ"), c("X", "Y", "Z"))
	expect_identical(f("OLSRDRR"), c("OLS", "RD", "RR"))
	expect_identical(f(""), character(0))
	expect_identical(f("KKPHKMT"), c("KK", "PH", "KM", "T"))
	expect_true(all(nchar(G("EDI_INFERENCE_CLASS_ACRONYMS")) >= 1L))
})

test_that("derive_method_priority returns valid specs unchanged and names the stale sentinel in its error", {
	# v1.1.0-TODO-299: each sentinel needs a capability and a spec builder (EDI_INFERENCE_SUITE_SENTINEL_SPECS);
	# `harness_operation` is only the comprehensive harness's label.
	f <- G("run_all_inference_derive_method_priority")
	for (nm in c("EDI_INFERENCE_SUITE_CI_METHOD_PRIORITY", "EDI_INFERENCE_SUITE_PVAL_METHOD_PRIORITY")) {
		spec <- G(nm)
		expect_identical(f(spec), spec)
		expect_true(all(vapply(spec, function(e) all(c("capability", "harness_operation", "label") %in% names(e)), NA)))
	}
	bad <- list(list(label = "stale_label", harness_operation = "x", capability = "wald"))
	expect_error(f(bad), "sentinel 'stale_label' needs a capability and a spec builder")
	expect_error(f(list(list(label = "wald", capability = ""))), "sentinel 'wald'")
	expect_identical(f(list()), list())
	# Every sentinel's builder gives a spec of its declared family.
	specs <- G("EDI_INFERENCE_SUITE_SENTINEL_SPECS")
	for (lab in names(specs)) {
		sp <- specs[[lab]]$build(NA_character_, list(r = 9L, B = 9L), list())
		expect_s3_class(sp, "edi_spec")
		expect_identical(if (identical(lab, "jackknife")) "jackknife" else sp$family, specs[[lab]]$family, info = lab)
	}
})

test_that("zero_augmented_data_has_no_mle: hurdle fits whose positive counts are all one have no MLE; everything else does", {
	f <- G("zero_augmented_data_has_no_mle")
	expect_true(f(c(0, 1, 1, 0, 1), TRUE))
	expect_true(f(c(1, 1), TRUE))
	expect_false(f(c(0, 1, 2), TRUE))                                  # a count above 1 gives the truncated Poisson a finite MLE
	expect_false(f(c(1, 1, 1), FALSE))                                 # not a hurdle model
	expect_false(f(c(0, 0, 0), TRUE))                                  # no positives at all is a different degenerate case
	expect_false(f(numeric(0), TRUE))
	expect_true(f(c(NA, 1, 1, -3, 0), TRUE))                           # NA and non-positive values are ignored
	expect_false(f(c(1, 1, 2.5), TRUE))
})

test_that("inference_class_accepts_model_formula recognizes direct, lazy, and inherited constructors", {
	f <- G("inference_class_accepts_model_formula")
	for (nm in c("InferenceContinOLS", "InferenceCountPoisson", "InferenceAllSimpleWilcox",
	             "InferenceIncidLogRegr", "InferenceAsymp")) {
		expect_true(f(nm), info = nm)
	}
	expect_false(f("InferenceRandCustom"))
})

test_that("formula tasks fan out only for classes that accept model_formula", {
	formulas <- list(~ 1, ~ x1)
	tasks <- G("run_all_inference_build_tasks")(
		c("InferenceContinOLS", "InferenceIncidLogRegr", "InferenceRandCustom"),
		formulas = formulas, methods = character()
	)
	expect_length(tasks, 5L)
	expect_identical(vapply(tasks, `[[`, character(1L), "result_name"),
		c("InferenceContinOLS[~1]", "InferenceContinOLS[~x1]",
		  "InferenceIncidLogRegr[~1]", "InferenceIncidLogRegr[~x1]",
		  "InferenceRandCustom"))
	expect_identical(lapply(tasks[1:4], `[[`, "model_formula"), rep(formulas, 2L))
	expect_null(tasks[[5L]]$model_formula)
})
