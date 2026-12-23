# v1.1.0-TODO-299 Phase 4 (removal step): the public per-procedure methods, setters and getters were removed
# (DECISION-v1.1.0-TODO-299b) and are absent from every object (their defunct stubs were removed too,
# DECISION-v1.1.0-TODO-299as); the migration map still lists their names. Tests that
# pin a 1.0.x implementation's own behaviour (its refusals, caches, internals, the legacy fixtures' overrides)
# reach that implementation through these helpers instead: the private method that now implements it (the
# procedure-key table EDI_PROCEDURE_KEYS names it), or, on a test fixture that defines the method itself, the
# fixture's own method. Tests of user-facing behaviour use the verbs.

#' The implementation behind a removed public method on `obj`: the object's own public method when a test
#' fixture defines one, else the private method that implements it.
edi_test_removed_method = function(obj, method) {
	# a plain list or other non-R6 value (a table keyed by method name, a component's public / private list):
	# an ordinary element read, as `obj$method` was
	if (!is.environment(obj) || !exists(".__enclos_env__", envir = obj, inherits = FALSE)) {
		el = obj[[method]]
		if (is.null(el) && is.list(obj)) {
			special = c(approximate_jackknife_distribution_beta_hat_T = "jackknife_replicates_private",
				compute_jackknife_estimate = "estimate_type_jackknife_bc", compute_jackknife_bias_estimate = "estimate_type_jackknife_bias",
				compute_param_bootstrap_estimate = "estimate_type_param_bootstrap")
			el = obj[[if (method %in% names(special)) special[[method]] else paste0(method, "_private")]]
		}
		return(el)
	}
	f = obj[[method]]
	if (is.function(f)) return(f)
	priv = obj$.__enclos_env__$private
	# v1.1.0-TODO-299: the testing type, information preference and likelihood-test variance are no longer
	# stored on the object; they are a verb call's call-scoped context. A test that pins the private
	# implementations sets that context on the object (left in place, as the 1.0.x setters left the stored value).
	ctx = edi_test_call_context_accessor(obj, priv, method)
	if (!is.null(ctx) || method %in% names(EDI_TEST_CALL_CONTEXT_FIELDS)) return(ctx)
	special = c(approximate_jackknife_distribution_beta_hat_T = "jackknife_replicates_private",
		compute_jackknife_estimate = "estimate_type_jackknife_bc", compute_jackknife_bias_estimate = "estimate_type_jackknife_bias",
		compute_param_bootstrap_estimate = "estimate_type_param_bootstrap")
	name = if (method %in% names(special)) special[[method]] else paste0(method, "_private")
	g = priv[[name]]
	# NULL when the object has no implementation (as `obj$method` was NULL for a class without the method)
	if (!is.function(g)) return(NULL)
	g
}

#' The 1.0.x set_estimand() / set_estimate_type() effect for tests that pin the private implementations: the
#' object's effective estimand / estimate type (what those implementations read) is switched and the result
#' caches move to that context's partition, as the removed setters did. Validation as the setters did it.
edi_test_set_estimand = function(obj, estimand) {
	priv = obj$.__enclos_env__$private
	if (!is.function(priv$get_supported_estimands_impl)) {
		stop(structure(class = c("edi_estimand_not_supported", "error", "condition"), list(call = NULL,
			message = sprintf("%s does not support set_estimand(): it reports only the conditional estimand.", class(obj)[1L]))))
	}
	estimand = priv$normalize_estimand(estimand)
	supported = priv$get_supported_estimands_impl()
	if (!estimand %in% supported) {
		stop(class(obj)[1L], " does not support estimand = \"", estimand, "\". Supported values are: ", paste(supported, collapse = ", "), call. = FALSE)
	}
	EDI:::edi_estimate_context_enter(priv, NULL, estimand)
	invisible(obj)
}

edi_test_get_estimand = function(obj) EDI:::edi_effective_estimand(obj$.__enclos_env__$private)

edi_test_set_estimate_type = function(obj, estimate_type = "raw") {
	priv = obj$.__enclos_env__$private
	supported = obj$get_supported_estimate_types()
	if (!(estimate_type %in% supported)) {
		stop(EDI:::edi_estimate_type_condition(obj, "edi_estimate_type_not_supported",
			sprintf("%s does not support estimate_type = \"%s\". Supported values are: %s.", class(obj)[1L], estimate_type,
				paste0("\"", supported, "\"", collapse = ", ")), estimate_type, supported = supported))
	}
	EDI:::edi_estimate_context_enter(priv, estimate_type, NULL)
	invisible(obj)
}

edi_test_get_estimate_type = function(obj) EDI:::edi_effective_estimate_type(obj$.__enclos_env__$private)

#' The public method names of `obj` plus the removed procedure methods it still implements privately (by
#' their 1.0.x names, reachable through edi_test_removed_method()), for tests that sweep every procedure.
edi_test_procedure_method_names = function(obj) {
	priv = obj$.__enclos_env__$private
	stubs = edi_test_removed_procedure_method_names()
	has_impl = vapply(stubs, function(m) is.function(tryCatch(edi_test_removed_method(obj, m), error = function(e) NULL)), logical(1))
	union(setdiff(names(obj), stubs), stubs[has_impl])
}

#' The 1.0.x public procedure methods, setters and getters removed in EDI 1.1.0, read from the migration map
#' (inst/extdata/unified_api_migration_map.csv; the rule the removed generator of the defunct-stub table used).
edi_test_removed_procedure_method_names = local({
	cache = NULL
	function() {
		if (is.null(cache)) {
			map_file = system.file("extdata", "unified_api_migration_map.csv", package = "EDI")
			if (!nzchar(map_file)) return(character(0))
			map = utils::read.csv(map_file, stringsAsFactors = FALSE, na.strings = character())
			map = map[map$kind %in% c("method", "setter", "getter", "class_method") & map$old_method != "compute_estimate", , drop = FALSE]
			cache <<- unique(trimws(sub("\\s*\\(.*$", "", map$old_method)))
		}
		cache
	}
})

#' Replace the implementation behind a removed public method on `obj` (what assigning `obj$<removed> = f` did
#' through the defunct stub before the stubs were removed): the private method edi_test_private_name() names.
#' Use as `edi_test_removed_method(obj, "approximate_bootstrap_distribution_beta_hat_T") <- function(...) draws`.
`edi_test_removed_method<-` = function(obj, method, value) {
	priv = obj$.__enclos_env__$private
	name = edi_test_private_name(method)
	if (!exists(name, envir = priv, inherits = FALSE)) stop(sprintf("%s has no private %s() behind %s()", class(obj)[1L], name, method))
	if (bindingIsLocked(name, priv)) unlockBinding(name, priv)
	assign(name, value, envir = priv)
	obj
}

#' The private name a removed method's implementation has (edi_test_removed_method()'s rule).
edi_test_private_name = function(method) {
	special = c(approximate_jackknife_distribution_beta_hat_T = "jackknife_replicates_private",
		compute_jackknife_estimate = "estimate_type_jackknife_bc", compute_jackknife_bias_estimate = "estimate_type_jackknife_bias",
		compute_param_bootstrap_estimate = "estimate_type_param_bootstrap")
	if (method %in% names(special)) special[[method]] else paste0(method, "_private")
}

#' The 1.0.x setters / getters of the asymptotic switches, as test shims over the call-scoped context
#' (v1.1.0-TODO-299): a setter checks the value with the class's check_*_private() and leaves it set as the
#' context; a getter reads the value in effect. NULL on an object without the likelihood tier (as the
#' getters were missing there; the Wald tier's setter only checked "wald").
EDI_TEST_CALL_CONTEXT_FIELDS = c(set_testing_type = "testing_type", get_testing_type = "testing_type",
	set_information_preference = "information_preference", get_information_preference = "information_preference",
	set_likelihood_test_variance = "likelihood_test_variance", get_likelihood_test_variance = "likelihood_test_variance")
edi_test_call_context_accessor = function(obj, priv, method) {
	what = EDI_TEST_CALL_CONTEXT_FIELDS[method]
	if (is.na(what)) return(NULL)
	setter = startsWith(method, "set_")
	if (!EDI:::edi_has_asymp_call_context(priv)) {
		if (setter && identical(what[[1L]], "testing_type") && is.function(priv$check_testing_type_private)) {
			return(function(testing_type = "wald") { priv$check_testing_type_private(testing_type); invisible(obj) })
		}
		return(NULL)
	}
	what = what[[1L]]
	getter = switch(what, testing_type = EDI:::edi_call_testing_type, information_preference = EDI:::edi_call_information_preference,
		likelihood_test_variance = EDI:::edi_call_likelihood_test_variance)
	if (!setter) return(function() getter(priv))
	check = priv[[paste0("check_", what, "_private")]]
	formals_default = formals(check)[[1L]]
	f = function(value) {
		v = check(value)
		if (!identical(getter(priv), v)) {
			assign(paste0("call_", what), v, envir = priv)
			# the 1.0.x setters of the information preference and the variance cleared the likelihood-test memo
			if (!identical(what, "testing_type") && is.function(priv$clear_likelihood_test_eval_cache)) priv$clear_likelihood_test_eval_cache()
			if (identical(what, "information_preference")) priv$information_source_used = NULL
		}
		invisible(obj)
	}
	formals(f)$value = eval(formals_default, environment(check))
	f
}
