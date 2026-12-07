# v1.1.0-TODO-299 Phase 4 (unified_procedure_api.md §9, plan TODO-7): defunct stubs for the public
# procedure methods, setters and getters removed in EDI 1.1.0 (no deprecation period,
# DECISION-v1.1.0-TODO-299b). Each stub computes nothing: it stops with a classed
# `edi_defunct_procedure_method` error naming the call that replaces it. The table of removed methods
# and their replacements, EDI_DEFUNCT_PROCEDURE_METHODS (unified_api_defunct_table.R), is generated
# from the migration map, which also generates the NEWS migration table.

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
edi_stop_defunct_procedure_method = function(method, class_name = NULL) {
	stop(edi_defunct_procedure_method_condition(method, class_name = class_name))
}

#' Install the defunct stubs on a new inference object (root `Inference$initialize()`). A stub is a
#' closure over the method name only. A name a class still binds publicly is left alone, and so is an object
#' whose public environment is locked (a user's subclass built with R6's default `lock_objects = TRUE`).
#'
#' Each stub is an active binding: reading it gives the stub; ASSIGNING to it (`inf$<removed> = f`,
#' `assign("<removed>", f, envir = inf)`) replaces the private method that now implements the procedure
#' (EDI_PROCEDURE_KEYS / edi_test_removed_method()'s name rule), which is what such an assignment replaced in
#' 1.0.x (the tests that stub an implementation keep working). A clone() copies the plain stub.
#' @keywords internal
#' @noRd
edi_install_defunct_procedure_methods = function(self) {
	if (environmentIsLocked(self)) return(invisible(NULL))
	stubs = edi_defunct_procedure_stubs()
	priv = self$.__enclos_env__$private
	for (nm in setdiff(names(stubs), names(self))) {
		makeActiveBinding(nm, edi_defunct_procedure_binding(stubs[[nm]], priv, edi_defunct_private_name(nm)), self)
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

edi_defunct_procedure_binding = function(stub, priv, private_name) {
	force(stub); force(priv); force(private_name)
	function(value) {
		if (missing(value)) return(stub)
		if (exists(private_name, envir = priv, inherits = FALSE) && bindingIsLocked(private_name, priv)) edi_unlock_binding_cpp(private_name, priv)
		assign(private_name, value, envir = priv)
		invisible(value)
	}
}

# The stubs are built once per session and shared by every object.
EDI_DEFUNCT_PROCEDURE_STUB_CACHE = new.env(parent = emptyenv())
edi_defunct_procedure_stubs = function() {
	if (is.null(EDI_DEFUNCT_PROCEDURE_STUB_CACHE$stubs)) {
		EDI_DEFUNCT_PROCEDURE_STUB_CACHE$stubs = lapply(stats::setNames(nm = names(EDI_DEFUNCT_PROCEDURE_METHODS)), edi_defunct_procedure_stub)
	}
	EDI_DEFUNCT_PROCEDURE_STUB_CACHE$stubs
}

edi_defunct_procedure_stub = function(method) {
	force(method)
	stub = function(...) edi_stop_defunct_procedure_method(method)
	environment(stub) = list2env(list(method = method), parent = asNamespace("EDI"))
	attr(stub, "edi_defunct_procedure_method") = method
	stub
}
