# v1.1.0-TODO-299 (unified_procedure_api.md §4c, Phase 2 family (c)): the randomization and
# bootstrap-randomization families take every legal value from the registry: complete schema entries,
# class-support subsets of the schema, and no literal choice list on a procedure argument in the
# family's old-method files.

test_that("the randomization families' schema entries are complete", {
	for (fam in c("randomization", "rand_bootstrap")) {
		sch = EDI:::EDI_UNIFIED_FAMILY_SCHEMA[[fam]]
		expect_false(is.null(sch), info = fam)
		ctor = get(sch$constructor, envir = asNamespace("EDI"))
		expect_setequal(setdiff(names(formals(ctor)), "..."), names(sch$args))
		for (nm in names(sch$args)) {
			a = sch$args[[nm]]
			expect_true(all(c("kind", "default", "verbs") %in% names(a)), info = paste(fam, nm))
			if (identical(a$kind, "choice")) expect_gt(length(a$values), 0L)
		}
		hooks = get(fam, envir = EDI:::EDI_UNIFIED_FAMILIES)
		expect_true(all(c("capability", "supported_values", "resolve", "old_args", "dispatch", "draws_plan", "one_sided") %in% names(hooks)), info = fam)
		for (vp in hooks$value_predicates) expect_true(exists(vp$requires, envir = EDI:::EDI_UNIFIED_PREDICATES), info = vp$requires)
	}
	# DECISION-v1.1.0-TODO-299t (c): no `shift` argument; the shift is the estimand's (EDI_ESTIMAND_SCALE_SHIFT)
	expect_null(EDI:::EDI_UNIFIED_FAMILY_SCHEMA$randomization$args$shift)
	expect_null(EDI:::EDI_UNIFIED_FAMILY_SCHEMA$rand_bootstrap$args$shift)
	expect_true(all(EDI:::EDI_ESTIMAND_SCALE_SHIFT %in% names(EDI:::EDI_RAND_SHIFT_TRANSFORM)))
	expect_identical(EDI:::EDI_UNIFIED_FAMILY_SCHEMA$rand_bootstrap$args$type$values, EDI:::EDI_RAND_BOOTSTRAP_TYPES)
	expect_identical(EDI:::EDI_UNIFIED_FAMILY_SCHEMA$randomization$args$on_search_failure$verbs, "ci")
})

test_that("every class's supported randomization values are a subset of the schema", {
	rb = EDI:::EDI_UNIFIED_FAMILY_SCHEMA$rand_bootstrap$args$type$values
	rt = EDI:::EDI_UNIFIED_FAMILY_SCHEMA$randomization$args$type$values
	for (cl in names(EDI:::EDI_UNIFIED_CLASS_SUPPORT)) {
		s = EDI:::EDI_UNIFIED_CLASS_SUPPORT[[cl]]
		expect_true(all(s$rand_bootstrap_pval_types %in% rb), info = cl)
		expect_true(all(s$rand_bootstrap_ci_types %in% rb), info = cl)
		expect_true(all(s$rand_pval_types %in% rt), info = cl)
		expect_true(all(s$rand_ci_types %in% rt), info = cl)
	}
})

test_that("no literal choice list on a procedure argument in the family's old-method files", {
	files = c("inference_all_abstract_rand.R", "inference_all_abstract_rand_ci.R", "inference_all_abstract_rand_bootstrap.R",
		"inference_all_abstract_rand_bootstrap_ci.R", "inference_ext_quantile_rand_ci.R", "inference_ext_sequential_mc_pval.R",
		"contracts_resampling_draws.R", "unified_api_family_randomization.R")
	src_dir = testthat::test_path("..", "..", "R")
	skip_if_not(dir.exists(src_dir), "package sources not available")
	for (f in files) {
		lines = readLines(file.path(src_dir, f), warn = FALSE)
		code = sub("#.*$", "", lines)
		hits = grep("(match\\.arg|assert_?[cC]hoice|checkChoice)\\([^)]*,\\s*c\\(\"", code, value = TRUE)
		expect_length(hits, 0L)
	}
})
