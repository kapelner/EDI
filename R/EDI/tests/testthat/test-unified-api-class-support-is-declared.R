# v1.1.0-TODO-299, Phase 4 item R1 (unified_procedure_api.md §4c, §14 "Roadmap-audit additions"): the
# class-support table is declared per class (edi_declare_class_support(), unified_api_class_support.R),
# not generated from the old methods. Checks: every exported inference class has a declaration; the
# declared table equals the last generated one (frozen 2026-12-06); unregistered subclasses resolve
# through their nearest declared ancestor (DECISION-v1.1.0-TODO-299ad (a)); and neither the subclass
# overlay nor the live fallback probes a public procedure method or getter.

edi_exported_inference_classes = function() {
	ns = asNamespace("EDI")
	ex = getNamespaceExports("EDI")
	ex = ex[vapply(ex, function(n) grepl("^Inference", n) && inherits(get0(n, envir = ns), "R6ClassGenerator"), logical(1))]
	sort(setdiff(ex, "InferenceSuite"))
}

test_that("every exported inference class has a class-support declaration, and only those", {
	cls = edi_exported_inference_classes()
	declared = names(EDI:::EDI_UNIFIED_CLASS_SUPPORT)
	expect_gt(length(cls), 90L)
	expect_identical(setdiff(cls, declared), character(0))
	expect_identical(setdiff(declared, cls), character(0))
	expect_false(anyDuplicated(declared) > 0L)
	env = EDI:::EDI_UNIFIED_CLASS_SUPPORT_DECLARATIONS
	expect_setequal(setdiff(ls(env, all.names = TRUE), ".order"), declared)
	for (cl in declared) {
		e = EDI:::EDI_UNIFIED_CLASS_SUPPORT[[cl]]
		expect_true(is.character(e$capabilities), label = cl)
		expect_true(all(names(e) %in% EDI:::EDI_UNIFIED_CLASS_SUPPORT_FIELDS), label = cl)
	}
})

test_that("the declared table equals the last generated table (frozen 2026-12-06)", {
	# After a DELIBERATE declaration change, refresh the fixture from a load_all(compile = FALSE) session:
	#   f = "R/EDI/tests/testthat/fixtures/unified_api_class_support_frozen.R"; hdr = readLines(f, n = 6L)
	#   writeLines(c(hdr, "unified_api_class_support_frozen = ", deparse(EDI:::EDI_UNIFIED_CLASS_SUPPORT, width.cutoff = 100L,
	#     control = c("keepNA", "keepInteger", "niceNames", "showAttributes"))), f)
	fx = new.env()
	sys.source(test_path("fixtures", "unified_api_class_support_frozen.R"), envir = fx)
	frozen = fx$unified_api_class_support_frozen
	expect_identical(names(EDI:::EDI_UNIFIED_CLASS_SUPPORT), names(frozen))
	for (cl in names(frozen)) expect_identical(EDI:::EDI_UNIFIED_CLASS_SUPPORT[[cl]], frozen[[cl]], label = cl)
	expect_identical(EDI:::EDI_UNIFIED_CLASS_SUPPORT, frozen)
})

test_that("a declaration refuses unknown fields, a missing capabilities field and a second declaration", {
	expect_error(EDI:::edi_declare_class_support("InferenceUnifiedApiDeclTest", capabilities = "wald", no_such_field = 1),
		"unknown class-support field")
	expect_error(EDI:::edi_declare_class_support("InferenceUnifiedApiDeclTest", estimate_types = "raw"), "needs `capabilities`")
	expect_error(EDI:::edi_declare_class_support("InferenceContinOLS", capabilities = "wald"), "declared twice")
	expect_false(exists("InferenceUnifiedApiDeclTest", envir = EDI:::EDI_UNIFIED_CLASS_SUPPORT_DECLARATIONS, inherits = FALSE))
	# method_defaults: shared entries unless overridden, keyed by procedure key (EDI_PROCEDURE_KEYS)
	md = EDI:::edi_class_support_method_defaults(c("wald:ci", "randomization:pval"),
		overrides = list("randomization:pval" = list(r = 99)))
	expect_identical(md[["wald:ci"]], EDI:::EDI_UNIFIED_METHOD_DEFAULTS[["wald:ci"]])
	expect_identical(md[["randomization:pval"]], list(r = 99))
	expect_error(EDI:::edi_class_support_method_defaults("wald:ci", list("randomization:pval" = list())),
		"not listed")
})

test_that("an unregistered subclass resolves through its nearest declared ancestor with the live overlay", {
	skip_on_cran()
	ols = unified_api_fixture_object("InferenceContinOLS")
	des = ols$.__enclos_env__$private$des_obj
	Sub = R6::R6Class("UnifiedApiDeclaredAncestorOLS", inherit = InferenceContinOLS, parent_env = globalenv())
	SubSub = R6::R6Class("UnifiedApiDeclaredAncestorOLS2", inherit = Sub, parent_env = environment())
	for (gen in list(Sub, SubSub)) {
		o = gen$new(des)
		expect_null(EDI:::EDI_UNIFIED_CLASS_SUPPORT[[class(o)[1L]]])
		s = EDI:::edi_unified_class_support(o)
		anc = EDI:::EDI_UNIFIED_CLASS_SUPPORT$InferenceContinOLS
		expect_identical(s$bootstrap_ci_types, anc$bootstrap_ci_types)
		expect_identical(s$method_defaults, anc$method_defaults)
		expect_identical(s$default_procedure, anc$default_procedure)
		expect_identical(s$testing_types, EDI:::edi_unified_live_testing_types(o))
		expect_equal(as.numeric(o$compute_pval(procedure = edi_wald())), as.numeric(ols$compute_pval(procedure = edi_wald())))
	}
})

test_that("the subclass overlay and the live fallback read no public procedure method or getter", {
	skip_on_cran()
	ols = unified_api_fixture_object("InferenceContinOLS")
	des = ols$.__enclos_env__$private$des_obj
	probed = function(...) stop("a public procedure method was probed", call. = FALSE)
	NoProbe = R6::R6Class("UnifiedApiNoProbeOLS", inherit = InferenceContinOLS, parent_env = globalenv(),
		public = list(get_supported_testing_types = probed, get_supported_information_preferences = probed,
			compute_rand_two_sided_pval = probed, compute_asymp_log_rank_two_sided_pval_for_treatment_effect = probed))
	o = NoProbe$new(des)
	s = EDI:::edi_unified_class_support(o)
	expect_identical(s$testing_types, edi_test_removed_method(ols, "get_supported_testing_types")())
	expect_identical(s$information, edi_test_removed_method(ols, "get_supported_information_preferences")())
	live = EDI:::edi_unified_live_support(o)
	expect_identical(live$testing_types, edi_test_removed_method(ols, "get_supported_testing_types")())
	expect_identical(live$rand_pval_types, EDI:::EDI_UNIFIED_LIVE_SUPPORT_DEFAULTS$rand_pval_types)
	expect_false(live$asymp_log_rank_test)
	# the 1.0.x fallback read these from the old methods; the source no longer does
	src = deparse(EDI:::edi_unified_live_support)
	expect_false(any(grepl("compute_rand_two_sided_pval|compute_asymp_log_rank|get_supported_testing_types\\(|formals\\(", src)))
	src = deparse(EDI:::edi_unified_subclass_support)
	expect_false(any(grepl("inf\\$get_supported_", src)))
})

test_that("the one-time class-support generator is gone (v1.1.0-TODO-299 Phase 4 removal step)", {
	gen = file.path(test_path(), "..", "..", "..", "package_tests", "unified_api_golden", "generate_unified_api_class_support.R")
	skip_if_not(dir.exists(dirname(gen)), "repository checkout only")
	expect_false(file.exists(gen))
	expect_false(file.exists(file.path(test_path(), "..", "..", "R", "unified_api_class_support_generated.R")))
})
