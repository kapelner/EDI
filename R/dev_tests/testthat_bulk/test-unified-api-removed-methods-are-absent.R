# v1.1.0-TODO-299 (DECISION-v1.1.0-TODO-299b, amended by DECISION-v1.1.0-TODO-299as): the 1.0.x public per-procedure
# methods, setters and getters are removed. An Inference object no longer carries a stub for any of them: the names
# are absent from a constructed (or duplicated) object, construction installs no active bindings for them, and a call
# to one is R's ordinary error for a missing method. The migration map (inst/extdata/unified_api_migration_map.csv)
# still documents each removed name and the call that replaces it, and every such replacement runs.

removed_methods_fixture = function() {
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

removed_methods_map = function() {
	map_file = system.file("extdata", "unified_api_migration_map.csv", package = "EDI")
	if (!nzchar(map_file)) return(NULL)
	map = utils::read.csv(map_file, stringsAsFactors = FALSE, na.strings = character())
	map = map[map$kind %in% c("method", "setter", "getter", "class_method") & map$old_method != "compute_estimate", , drop = FALSE]
	map$name = trimws(sub("\\s*\\(.*$", "", map$old_method))
	map[!duplicated(map$name), , drop = FALSE]
}

test_that("the removed method names are absent from a constructed object, with no active bindings", {
	map = removed_methods_map()
	skip_if(is.null(map), "migration map not installed")
	expect_gte(nrow(map), 60L)
	inf = removed_methods_fixture()
	for (obj in list(inf, inf$duplicate())) {
		present = map$name[vapply(map$name, function(nm) exists(nm, envir = obj, inherits = FALSE), logical(1))]
		expect_identical(present, character(0))
		active = Filter(function(nm) bindingIsActive(nm, obj), ls(obj, all.names = TRUE))
		expect_length(intersect(active, map$name), 0L)
		for (nm in map$name) expect_null(obj[[nm]], info = nm)
	}
	# the stub machinery itself is gone from the namespace
	ns = asNamespace("EDI")
	for (sym in c("EDI_DEFUNCT_PROCEDURE_METHODS", "EDI_DEFUNCT_PROCEDURE_METHODS_ASYMP_NATIVE",
		"edi_install_defunct_procedure_methods", "edi_defunct_procedure_binding", "edi_stop_defunct_procedure_method")) {
		expect_false(exists(sym, envir = ns, inherits = FALSE), info = sym)
	}
})

test_that("calling a removed method is R's ordinary error, not a classed defunct error", {
	inf = removed_methods_fixture()
	err = tryCatch(inf$compute_wald_two_sided_pval(), error = function(e) e)
	expect_s3_class(err, "error")
	expect_false(inherits(err, "edi_defunct_procedure_method"))
	expect_match(conditionMessage(err), "non-function")
})

test_that("no exported class keeps a removed public method", {
	map = removed_methods_map()
	skip_if(is.null(map), "migration map not installed")
	ns = asNamespace("EDI")
	for (cl in names(EDI:::EDI_UNIFIED_CLASS_SUPPORT)) {
		gen = get0(cl, envir = ns)
		if (!inherits(gen, "R6ClassGenerator")) next
		cur = gen
		while (!is.null(cur)) {
			expect_length(intersect(names(cur$public_methods), map$name), 0L)
			cur = cur$get_inherit()
		}
	}
})

test_that("the replacement the migration map names for each removed method runs on a class that supports it", {
	map = removed_methods_map()
	skip_if(is.null(map), "migration map not installed")
	inf = removed_methods_fixture()
	tab = stats::setNames(map$replacement, map$name)
	verb_calls = tab[grepl("^(compute_(ci|pval|se|estimate)|get_subsampling_sensitivity|get_supported_values)\\(", tab)]
	ran = 0L
	for (m in names(verb_calls)) {
		res = tryCatch(suppressWarnings(eval(str2lang(paste0("inf$", verb_calls[[m]])))),
			edi_unsupported_procedure = function(e) NULL, error = function(e) e)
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

test_that("the randomization specs refuse the removed shift / transform_responses as unknown arguments", {
	# DECISION-v1.1.0-TODO-299as (amended 2026-12-15): no edi_defunct_argument any more.
	for (ctor in list(edi_randomization, edi_rand_bootstrap)) {
		expect_error(ctor(shift = "additive"), class = "edi_invalid_argument")
		expect_error(ctor(transform_responses = "log"), class = "edi_invalid_argument")
		expect_error(ctor(not_an_argument = 1), class = "edi_invalid_argument")
	}
})

test_that("the constructors no longer take estimate_type", {
	inf = removed_methods_fixture()
	des = inf$.__enclos_env__$private$des_obj
	expect_error(InferenceContinOLS$new(des, estimate_type = "raw"), "unused argument")
})
