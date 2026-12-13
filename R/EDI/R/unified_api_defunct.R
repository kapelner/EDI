# v1.1.0-TODO-299 Phase 4 (unified_procedure_api.md §9, plan TODO-7): defunct stubs for the public
# procedure methods, setters and getters removed in EDI 1.1.0 (no deprecation period,
# DECISION-v1.1.0-TODO-299b). Each stub computes nothing: it stops with a classed
# `edi_defunct_procedure_method` error naming the call that replaces it. The table of removed methods
# and their replacements, EDI_DEFUNCT_PROCEDURE_METHODS (unified_api_defunct_table.R), is generated
# from the migration map, which also generates the NEWS migration table.

# Refs: v1.1.0-TODO-299 Phase 4 review
#' The call that replaces a removed method on `inf` (or on any object when `inf` is NULL): the map's replacement,
#' except on a class whose 1.0.x compute_asymp_*() was the class's own asymptotic test (class support
#' `asymp_native_test = TRUE`: Miettinen-Nurminen, Newcombe, Gehan-Wilcoxon, KM difference, the proportion
#' g-computation mean difference, ...), where it is edi_asymp(test = "native").
#' @keywords internal
#' @noRd
edi_defunct_procedure_replacement = function(method, inf = NULL) {
	if (!is.null(inf) && method %in% names(EDI_DEFUNCT_PROCEDURE_METHODS_ASYMP_NATIVE) && edi_defunct_class_asymp_native(inf)) {
		return(EDI_DEFUNCT_PROCEDURE_METHODS_ASYMP_NATIVE[[method]])
	}
	EDI_DEFUNCT_PROCEDURE_METHODS[[method]]
}

edi_defunct_class_asymp_native = function(inf) {
	sup = tryCatch(edi_unified_class_support(inf) %||% edi_unified_live_support(inf), error = function(e) NULL)
	isTRUE(sup[["asymp_native_test", exact = TRUE]])
}

#' The `edi_defunct_procedure_method` condition for a removed method.
#' @keywords internal
#' @noRd
edi_defunct_procedure_method_condition = function(method, replacement = EDI_DEFUNCT_PROCEDURE_METHODS[[method]], class_name = NULL) {
	looks_like_call = grepl("^[A-Za-z_.][A-Za-z0-9_.]*\\(", replacement)
	use = if (looks_like_call) paste0("`", replacement, "`") else replacement
	structure(class = c("edi_defunct_procedure_method", "defunctError", "error", "condition"), list(
		message = sprintf("`%s()` was removed in EDI 1.1.0; use %s.", method, use),
		call = NULL, method = method, replacement = replacement, inference_class = class_name))
}

#' Stop for a removed method (the body of every stub).
#' @keywords internal
#' @noRd
edi_stop_defunct_procedure_method = function(method, class_name = NULL, replacement = EDI_DEFUNCT_PROCEDURE_METHODS[[method]]) {
	stop(edi_defunct_procedure_method_condition(method, replacement = replacement, class_name = class_name))
}

# Refs: v1.1.0-TODO-299 Phase 4 review
#' Install the defunct stubs on a new inference object (root `Inference$initialize()`). A name a class still
#' binds publicly is left alone, and so is an object whose public environment is locked (a user's subclass built
#' with R6's default `lock_objects = TRUE`).
#'
#' Each stub is an active binding. Reading it gives the stub for this object's class (it names the class's
#' replacement; edi_defunct_procedure_replacement()). ASSIGNING to it (`inf$<removed> = f`,
#' `assign("<removed>", f, envir = inf)`) replaces the private method that implements the procedure
#' (EDI_PROCEDURE_KEYS / edi_test_removed_method()'s name rule), which is what such an assignment replaced in
#' 1.0.x (the tests that stub an implementation keep working), but only where the replacement verb dispatches to
#' that private method. Otherwise the assignment would silently have no effect on the verbs, so it is refused
#' with an `edi_defunct_procedure_method` error saying how to override the procedure now
#' in these cases: a removed setter or getter; a private method this object does not have; compute_asymp_*() on a class
#' whose replacement is edi_wald() (whose verbs dispatch to the Wald implementation). duplicate() reinstalls the
#' bindings on its clone; a bare clone() keeps plain copies of the stubs.
#' @keywords internal
#' @noRd
edi_install_defunct_procedure_methods = function(self) {
	if (environmentIsLocked(self)) return(invisible(NULL))
	priv = self$.__enclos_env__$private
	for (nm in names(EDI_DEFUNCT_PROCEDURE_METHODS)) {
		if (exists(nm, envir = self, inherits = FALSE)) {
			# A clone() copies the stub as a plain function (bound to the source object): duplicate() calls this
			# again so the clone's binding is its own (v1.1.0-TODO-299 Phase 4 review: an assignment on a duplicate
			# used to overwrite the plain copy silently). A name the class itself binds is left alone.
			v = if (bindingIsActive(nm, self)) NULL else get(nm, envir = self, inherits = FALSE)
			if (!bindingIsActive(nm, self) && is.null(attr(v, "edi_defunct_procedure_method", exact = TRUE))) next
			rm(list = nm, envir = self)
		}
		makeActiveBinding(nm, edi_defunct_procedure_binding(nm, self, priv, edi_defunct_private_name(nm)), self)
	}
	invisible(NULL)
}

#' The private method a removed public method's name stands for.
#' @keywords internal
#' @noRd
edi_defunct_private_name = function(method) {
	key = edi_procedure_key_of_legacy(method)
	if (!is.na(key)) edi_procedure_private_name(key) else paste0(method, "_private")
}

#' Why assigning to a removed method would not reach the verbs (NULL when it does): see
#' edi_install_defunct_procedure_methods().
#' @keywords internal
#' @noRd
edi_defunct_assignment_refusal = function(method, self, priv, private_name) {
	replacement = edi_defunct_procedure_replacement(method, self)
	if (grepl("^(set|get)_", method)) {
		return(sprintf("it was a setter / getter; its replacement (%s) is a per-call argument or accessor with no implementation to replace", replacement))
	}
	if (!exists(private_name, envir = priv, inherits = FALSE) || !is.function(get(private_name, envir = priv, inherits = FALSE))) {
		return(sprintf("%s has no private %s() for %s to dispatch to", class(self)[1L], private_name, replacement))
	}
	key = edi_procedure_key_of_legacy(method)
	if (!is.na(key) && startsWith(key, "asymp:dispatch:") && !edi_defunct_class_asymp_native(self)) {
		wald = edi_procedure_private_name(if (endsWith(key, ":ci")) "wald:ci" else "wald:pval")
		return(sprintf("on %s its replacement %s dispatches to the private %s(), not to %s()", class(self)[1L], replacement, wald, private_name))
	}
	NULL
}

#' The refusal of an assignment to a removed method.
#' @keywords internal
#' @noRd
edi_defunct_assignment_condition = function(method, self, private_name, why) {
	replacement = edi_defunct_procedure_replacement(method, self)
	cond = edi_defunct_procedure_method_condition(method, replacement = replacement, class_name = class(self)[1L])
	cond$message = sprintf(paste0("Assigning to `%s` would have no effect: `%s()` was removed in EDI 1.1.0 (use `%s`), and %s. ",
		"To change what a verb computes, override the private implementation the verb dispatches to in a subclass ",
		"(R6::R6Class(inherit = %s, private = list(<method> = function(...) ...))), or replace it on this object ",
		"(inf$.__enclos_env__$private$<method> = f)."), method, method, replacement, why, class(self)[1L])
	class(cond) = c("edi_defunct_procedure_method_assignment", class(cond))
	cond$private_method = private_name
	cond
}

edi_defunct_procedure_binding = function(method, self, priv, private_name) {
	force(method); force(self); force(priv); force(private_name)
	function(value) {
		if (missing(value)) return(edi_defunct_procedure_stub(method, class(self)[1L], edi_defunct_procedure_replacement(method, self)))
		why = edi_defunct_assignment_refusal(method, self, priv, private_name)
		if (!is.null(why)) stop(edi_defunct_assignment_condition(method, self, private_name, why))
		if (exists(private_name, envir = priv, inherits = FALSE) && bindingIsLocked(private_name, priv)) edi_unlock_binding_cpp(private_name, priv)
		assign(private_name, value, envir = priv)
		invisible(value)
	}
}

#' A stub: a closure over the method name, the class and its replacement only (it holds no reference to the
#' object).
#' @keywords internal
#' @noRd
edi_defunct_procedure_stub = function(method, class_name = NULL, replacement = EDI_DEFUNCT_PROCEDURE_METHODS[[method]]) {
	stub = function(...) edi_stop_defunct_procedure_method(method, class_name, replacement)
	environment(stub) = list2env(list(method = method, class_name = class_name, replacement = replacement), parent = asNamespace("EDI"))
	attr(stub, "edi_defunct_procedure_method") = method
	stub
}
