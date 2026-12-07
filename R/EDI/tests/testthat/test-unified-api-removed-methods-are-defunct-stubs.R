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
