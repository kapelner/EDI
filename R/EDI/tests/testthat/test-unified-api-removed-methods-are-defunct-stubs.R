# v1.1.0-TODO-299 Phase 4 (unified_procedure_api.md §9, plan TODO-7): the public per-procedure methods, setters
# and getters are removed. Each answers with an edi_defunct_procedure_method error naming the call that replaces
# it; the stubs compute nothing; the table they read is generated from the migration map, as the NEWS table is.

defunct_fixture = function() {
	set.seed(20261207L)
	n = 40L
	des = DesignFixedBernoulli$new(n = n, response_type = "continuous", verbose = FALSE)
	des$add_all_subjects_to_experiment(data.frame(x1 = rnorm(n)))
	des$assign_w_to_all_subjects()
	des$add_all_subject_responses(rnorm(n) + des$get_w())
	inf = InferenceContinOLS$new(des, verbose = FALSE)
	inf$set_seed(7L)
	inf
}

test_that("every removed method is a stub that errors with edi_defunct_procedure_method and names its replacement", {
	inf = defunct_fixture()
	tab = EDI:::EDI_DEFUNCT_PROCEDURE_METHODS
	expect_gte(length(tab), 60L)
	for (m in names(tab)) {
		expect_true(is.function(inf[[m]]), info = m)
		err = tryCatch(inf[[m]](), error = function(e) e)
		expect_s3_class(err, "edi_defunct_procedure_method")
		expect_s3_class(err, "defunctError")
		expect_identical(err$method, m)
		expect_identical(err$replacement, tab[[m]])
		expect_match(conditionMessage(err), paste0("`", m, "()` was removed in EDI 1.1.0; use "), fixed = TRUE)
		expect_match(conditionMessage(err), tab[[m]], fixed = TRUE)
	}
	# a stub computes nothing: the object's caches are untouched by any number of calls
	before = names(inf$.__enclos_env__$private$cached_values)
	for (m in names(tab)) try(inf[[m]](alpha = 0.1, B = 5), silent = TRUE)
	expect_identical(names(inf$.__enclos_env__$private$cached_values), before)
})

test_that("the replacement each stub names runs on a class that supports the procedure", {
	inf = defunct_fixture()
	tab = EDI:::EDI_DEFUNCT_PROCEDURE_METHODS
	verb_calls = tab[grepl("^(compute_(ci|pval|se|estimate)|get_subsampling_sensitivity|get_supported_values)\\(", tab)]
	ran = 0L
	for (m in names(verb_calls)) {
		expr = str2lang(paste0("inf$", verb_calls[[m]]))
		# small B / r so the test is cheap; the call's own spec is kept
		res = tryCatch(suppressWarnings(eval(expr)), edi_unsupported_procedure = function(e) NULL, error = function(e) e)
		expect_false(inherits(res, "error"), info = paste(m, "->", verb_calls[[m]], if (inherits(res, "error")) conditionMessage(res)))
		if (!is.null(res) && !inherits(res, "error")) ran = ran + 1L
	}
	expect_gte(ran, 25L)
	# the draws replacements read resampled_draws() of a verb result
	draws_calls = tab[grepl("^resampled_draws\\(", tab)]
	for (m in names(draws_calls)) {
		call_txt = sub("^resampled_draws\\((.*)\\)$", "\\1", draws_calls[[m]])
		res = tryCatch(suppressWarnings(resampled_draws(eval(str2lang(paste0("inf$", call_txt))))),
			edi_unsupported_procedure = function(e) NULL, error = function(e) e)
		expect_false(inherits(res, "error"), info = m)
	}
})

test_that("the defunct table is the migration map's (generated), and no exported class keeps a removed public method", {
	map_file = system.file("extdata", "unified_api_migration_map.csv", package = "EDI")
	skip_if(!nzchar(map_file), "migration map not installed")
	map = utils::read.csv(map_file, stringsAsFactors = FALSE, na.strings = character())
	map = map[map$kind %in% c("method", "setter", "getter", "class_method") & map$old_method != "compute_estimate", ]
	names_in_map = unique(trimws(sub("\\s*\\(.*$", "", map$old_method)))
	tab = EDI:::EDI_DEFUNCT_PROCEDURE_METHODS
	expect_setequal(names(tab), names_in_map)
	for (nm in names(tab)) expect_identical(tab[[nm]], map$replacement[trimws(sub("\\s*\\(.*$", "", map$old_method)) == nm][1L], info = nm)
	ns = asNamespace("EDI")
	for (cl in names(EDI:::EDI_UNIFIED_CLASS_SUPPORT)) {
		gen = get0(cl, envir = ns)
		if (!inherits(gen, "R6ClassGenerator")) next
		cur = gen
		while (!is.null(cur)) {
			expect_length(intersect(names(cur$public_methods), names(tab)), 0L)
			cur = cur$get_inherit()
		}
	}
})

test_that("the randomization specs refuse the removed shift argument with edi_defunct_argument", {
	for (ctor in list(edi_randomization, edi_rand_bootstrap)) {
		err = tryCatch(ctor(shift = "additive"), error = function(e) e)
		expect_s3_class(err, "edi_defunct_argument")
		expect_match(conditionMessage(err), "estimand")
		err = tryCatch(ctor(transform_responses = "log"), error = function(e) e)
		expect_s3_class(err, "edi_defunct_argument")
		expect_error(ctor(not_an_argument = 1), class = "edi_invalid_argument")
	}
})

test_that("the constructors no longer take estimate_type", {
	inf = defunct_fixture()
	des = inf$.__enclos_env__$private$des_obj
	expect_error(InferenceContinOLS$new(des, estimate_type = "raw"), "unused argument")
})

# v1.1.0-TODO-299 Phase 4 review: on a class whose 1.0.x compute_asymp_*() was the class's own asymptotic test
# (class support asymp_native_test = TRUE), the stub names edi_asymp(test = "native"), not edi_wald().
test_that("compute_asymp_*() stubs name edi_asymp(test = \"native\") on the classes with their own asymptotic test", {
	skip_on_cran()
	native = names(Filter(function(s) isTRUE(s[["asymp_native_test", exact = TRUE]]), EDI:::EDI_UNIFIED_CLASS_SUPPORT))
	expect_true(all(c("InferenceIncidMiettinenNurminenRiskDiff", "InferenceIncidNewcombeRiskDiff", "InferenceSurvivalGehanWilcox",
		"InferenceSurvivalKMDiff", "InferencePropGCompMeanDiff") %in% native))
	nat = EDI:::EDI_DEFUNCT_PROCEDURE_METHODS_ASYMP_NATIVE
	expect_setequal(names(nat), c("compute_asymp_confidence_interval", "compute_asymp_two_sided_pval"))
	for (cl in native) {
		inf = unified_api_fixture_object(cl)
		if (is.null(inf)) next
		for (m in names(nat)) {
			err = tryCatch(inf[[m]](), error = function(e) e)
			expect_s3_class(err, "edi_defunct_procedure_method")
			expect_identical(err$replacement, nat[[m]], info = paste(cl, m))
			expect_identical(err$inference_class, cl)
			expect_match(conditionMessage(err), "edi_asymp(test = \"native\")", fixed = TRUE)
			# the named replacement runs
			res = tryCatch(suppressWarnings(eval(str2lang(paste0("inf$", nat[[m]])))), error = function(e) e)
			expect_false(inherits(res, "error"), info = paste(cl, m))
		}
	}
	# every other class keeps edi_wald()
	ols = defunct_fixture()
	expect_identical(tryCatch(ols$compute_asymp_two_sided_pval(), error = function(e) e)$replacement, "compute_pval(procedure = edi_wald())")
})

test_that("the migration map's native replacements are the generated table's", {
	map_file = system.file("extdata", "unified_api_migration_map.csv", package = "EDI")
	skip_if(!nzchar(map_file), "migration map not installed")
	map = utils::read.csv(map_file, stringsAsFactors = FALSE, na.strings = character())
	nat = map[nzchar(map$replacement_asymp_native), ]
	expect_identical(EDI:::EDI_DEFUNCT_PROCEDURE_METHODS_ASYMP_NATIVE[nat$old_method], stats::setNames(nat$replacement_asymp_native, nat$old_method))
})

# v1.1.0-TODO-299 Phase 4 review: assigning through a stub replaces the private implementation only where the
# replacement verb dispatches to it; otherwise the assignment would have no effect, so it is refused.
test_that("assigning through a stub works where the verb dispatches to that private method and is refused otherwise", {
	inf = defunct_fixture()
	# compute_pval(edi_wald(se = edi_jackknife())) dispatches to the private jackknife-Wald p-value
	inf$compute_jackknife_wald_two_sided_pval = function(delta = 0, ...) 0.25
	expect_identical(as.numeric(inf$compute_pval(procedure = edi_wald(se = edi_jackknife()))), 0.25)
	# compute_pval(edi_wald()) dispatches to the Wald private method, not the asymptotic one
	for (m in c("compute_asymp_two_sided_pval", "compute_asymp_confidence_interval")) {
		err = tryCatch(assign(m, function(...) 0.5, envir = inf), error = function(e) e)
		expect_s3_class(err, "edi_defunct_procedure_method_assignment")
		expect_s3_class(err, "edi_defunct_procedure_method")
		expect_match(conditionMessage(err), "would have no effect", fixed = TRUE)
		expect_match(conditionMessage(err), "compute_wald_", fixed = TRUE)
	}
	p = as.numeric(inf$compute_pval(procedure = edi_wald()))
	expect_false(isTRUE(all.equal(p, 0.5)))
	# setters / getters and private methods the object does not have
	expect_error(inf$set_testing_type <- function(...) NULL, class = "edi_defunct_procedure_method_assignment")
	expect_error(inf$compute_bootstrap_confidence_interval_bca <- function(...) NULL, class = "edi_defunct_procedure_method_assignment")
	# the stub still reads as the stub after a refused assignment
	expect_s3_class(tryCatch(inf$compute_asymp_two_sided_pval(), error = function(e) e), "edi_defunct_procedure_method")
})

test_that("on a native class, assigning compute_asymp_two_sided_pval reaches edi_asymp(test = \"native\")", {
	skip_on_cran()
	inf = unified_api_fixture_object("InferenceSurvivalGehanWilcox", "survival")
	skip_if(is.null(inf))
	inf = inf$duplicate()
	inf$compute_asymp_two_sided_pval = function(delta = 0, ...) 0.375
	expect_identical(as.numeric(inf$compute_pval(procedure = edi_asymp(test = "native"))), 0.375)
})
