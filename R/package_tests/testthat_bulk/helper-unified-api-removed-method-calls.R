# v1.1.0-TODO-299 Phase 4 (removal step): the public per-procedure methods, setters and getters were removed
# (DECISION-v1.1.0-TODO-299b); calling one on an object gives an edi_defunct_procedure_method error. Tests that
# pin a 1.0.x implementation's own behaviour (its refusals, caches, internals, the legacy fixtures' overrides)
# reach that implementation through these helpers instead: the private method that now implements it (the
# procedure-key table EDI_PROCEDURE_KEYS names it), or, on a test fixture that defines the method itself, the
# fixture's own method. Tests of user-facing behaviour use the verbs.

#' The implementation behind a removed public method on `obj`: the object's own public method when a test
#' fixture defines one (not the defunct stub), else the private method that implements it.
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
	if (is.function(f) && is.null(attr(f, "edi_defunct_procedure_method", exact = TRUE))) return(f)
	priv = obj$.__enclos_env__$private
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
	stubs = names(EDI:::EDI_DEFUNCT_PROCEDURE_METHODS)
	has_impl = vapply(stubs, function(m) is.function(tryCatch(edi_test_removed_method(obj, m), error = function(e) NULL)), logical(1))
	union(setdiff(names(obj), stubs), stubs[has_impl])
}

#' The private name a removed method's implementation has (edi_test_removed_method()'s rule).
edi_test_private_name = function(method) {
	special = c(approximate_jackknife_distribution_beta_hat_T = "jackknife_replicates_private",
		compute_jackknife_estimate = "estimate_type_jackknife_bc", compute_jackknife_bias_estimate = "estimate_type_jackknife_bias",
		compute_param_bootstrap_estimate = "estimate_type_param_bootstrap")
	if (method %in% names(special)) special[[method]] else paste0(method, "_private")
}
