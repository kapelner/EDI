# v1.1.0-TODO-299 (unified_procedure_api.md §4, §4a, §4c): the core of the family schema.
#
# Each procedure family (spec constructor) registers its schema and its hooks with
# edi_register_unified_family() from its own file, R/EDI/R/unified_api_family_*.R (Phase 2 layout,
# R/package_tests/unified_api_golden/PHASE2_FILE_OWNERSHIP.md). For every argument of a spec: its kind,
# its full set of legal values or its range, its default (a constant or "auto") and the verbs it
# applies to. The spec constructors and edi_validate_call() check arguments against this table and
# nothing else (§4c), and the checkmate assertions are generated from it (edi_schema_check()), so the
# constructor gate and the verb gate cannot drift. What a CLASS supports (a subset of these values)
# lives in the class-support table (declared per class in unified_api_class_support.R); values that are legal
# here but not supported by a class are refused when the verb runs, with the classed
# edi_unsupported_procedure error. The vocabulary beyond the plan's first draft is the owner's
# DECISION-v1.1.0-TODO-299j / -299k (plan §4a).

#' @keywords internal
#' @noRd
edi_schema_arg = function(kind, values = NULL, default = "auto", verbs = c("se", "pval", "ci"),
                          lower = NULL, upper = NULL, aliases = NULL, resolved_only = character(),
                          null_ok = FALSE, object_ok = FALSE, number_ok = FALSE, doc = "", ...) {
	c(list(kind = kind, values = values, default = default, verbs = verbs, lower = lower, upper = upper,
		aliases = aliases, resolved_only = resolved_only, null_ok = null_ok, object_ok = object_ok,
		number_ok = number_ok, doc = doc), list(...))
}

EDI_UNIFIED_SE_VALUES = c("class_default", "classical", "HC0", "HC1", "HC2", "HC3", "HC4", "HC5", "HC4m",
	"CR0a", "CR0b", "CR1", "CR2a", "CR2b", "CR3", "jackknife", "bootstrap")
EDI_UNIFIED_SE_ALIASES = c(CR0 = "CR0a", CR2 = "CR2b")

# ---- the family registry -------------------------------------------------------------------------

#' The family schema (§4c table 1), one entry per family, filled by edi_register_unified_family().
#' @keywords internal
#' @noRd
EDI_UNIFIED_FAMILY_SCHEMA = new.env(parent = emptyenv())
#' The families' hooks (resolution, class support, dispatch, ...), filled the same way.
#' @keywords internal
#' @noRd
EDI_UNIFIED_FAMILIES = new.env(parent = emptyenv())
#' Character shorthands accepted for `procedure` (§3), registered by the families.
#' @keywords internal
#' @noRd
EDI_UNIFIED_PROCEDURE_SHORTHANDS = new.env(parent = emptyenv())
#' Named predicates (§4c): object- or data-dependent support, registered once by name.
#' @keywords internal
#' @noRd
EDI_UNIFIED_PREDICATES = new.env(parent = emptyenv())

#' Register one procedure family: its schema (constructor name, label, verbs, args) and its hooks.
#' Hooks (all optional; edi_unified_family_hook() supplies the defaults):
#'   mode(spec)                                   sub-mode of the family (e.g. bootstrap weighting)
#'   capability(verb, mode, spec)                 registry capability the call needs
#'   supported_values(arg, ctx)                   class-supported subset of a choice argument (NULL = no restriction)
#'   pre_validate(inf, spec, verb, support)       refusals before resolution
#'   resolve(ctx)                                 list(args, seed_needed, method, attrs): every "auto" made concrete;
#'                                                `attrs` are resolved values set as attributes of the spec
#'   post_validate(inf, spec, verb, support)      refusals after resolution
#'   check_verb_args(inf, spec, verb, out, where) edi_invalid_argument for a resolved spec argument that does not
#'                                                suit the call's verb arguments (e.g. B too small for alpha)
#'   value_predicates                             list(list(arg, values, requires)) evaluated by the validator
#'   one_sided(spec, support, inf)                TRUE when alternative = "less" / "greater" is wired
#'                                                (`inf`, the inference object, is passed when the hook
#'                                                takes `...` or an `inf` argument)
#'   estimate_type_rule(inf, spec, verb, et, info) NULL (allowed) or a condition to raise
#'   call_state(self, call, state)                the stored switches the call needs (e.g. testing type)
#'   old_args(ctx)                                arguments for the old public method
#'   dispatch(ctx)                                list(value, statistic, diagnostics); default: call the old method
#'   draws_plan(call), draws_shared(call)          resampling draws behind a result
#'   design_free(spec)                            resolution depends only on class / design class / response type
#' @keywords internal
#' @noRd
edi_register_unified_family = function(name, schema, hooks = list(), shorthands = list(), predicates = list()) {
	assign(name, schema, envir = EDI_UNIFIED_FAMILY_SCHEMA)
	assign(name, hooks, envir = EDI_UNIFIED_FAMILIES)
	for (nm in names(shorthands)) assign(nm, shorthands[[nm]], envir = EDI_UNIFIED_PROCEDURE_SHORTHANDS)
	for (nm in names(predicates)) assign(nm, predicates[[nm]], envir = EDI_UNIFIED_PREDICATES)
	invisible(NULL)
}

#' One hook of a family, or its default.
#' @keywords internal
#' @noRd
edi_unified_family_hook = function(family, hook) {
	h = get0(family, envir = EDI_UNIFIED_FAMILIES, inherits = FALSE)[[hook]]
	if (!is.null(h)) return(h)
	switch(hook,
		mode = function(spec) NULL,
		capability = function(verb, mode, spec) NA_character_,
		supported_values = function(arg, ctx) NULL,
		pre_validate = function(inf, spec, verb, support) invisible(NULL),
		post_validate = function(inf, spec, verb, support) invisible(NULL),
		check_verb_args = function(inf, spec, verb, out, where) invisible(NULL),
		one_sided = function(spec, support) FALSE,
		estimate_type_rule = function(inf, spec, verb, et, info) "other",
		call_state = function(self, call, state) state,
		draws_plan = function(call) NULL,
		draws_shared = function(call) TRUE,
		design_free = function(spec) FALSE,
		ignores_estimate_type = function(spec) FALSE,
		value_predicates = list(),
		NULL)
}

#' The verb-level arguments (alpha, delta, alternative), checked from this table too.
#' @keywords internal
#' @noRd
EDI_UNIFIED_VERB_SCHEMA = list(
	alpha = edi_schema_arg("number", lower = .Machine$double.xmin, upper = 1, default = 0.05, verbs = "ci"),  # 1.0.x: (double.xmin, 1)
	delta = edi_schema_arg("number", default = 0, verbs = "pval"),
	alternative = edi_schema_arg("choice", c("two.sided", "less", "greater"), default = "two.sided", verbs = "pval")
)

#' edi_control() arguments: operational settings. Those that can change a result (na.rm, the usable
#' sample floors, reimputation) are recorded in every result's spec (§4, §6).
#' @keywords internal
#' @noRd
EDI_UNIFIED_CONTROL_SCHEMA = list(
	show_progress = edi_schema_arg("flag", default = "auto"),
	num_cores = edi_schema_arg("count", lower = 1),
	min_number_usable_samples = edi_schema_arg("count", lower = 1),
	min_fraction_usable_samples = edi_schema_arg("number", lower = 0, upper = 1),
	na.rm = edi_schema_arg("flag"),
	reimpute_missing_vals_each_resample = edi_schema_arg("flag"),
	cache_limit = edi_schema_arg("count", lower = 0, default = 100L),
	numerics = edi_schema_arg("object", default = NULL, null_ok = TRUE, doc = "an edi_numerics() object (NULL: edi_numerics())")
)
EDI_UNIFIED_RESULT_CHANGING_CONTROLS = c("min_number_usable_samples", "min_fraction_usable_samples", "na.rm",
	"reimpute_missing_vals_each_resample", "numerics")

# Refs: DECISION-v1.1.0-TODO-299k
#' edi_numerics() entries: numerical tuning of how a procedure converges,
#' never which procedure runs. "auto" = the old method's own default (1.0.x reproducible under D2). The
#' ci_search_control entries of the randomization CI keep their 1.0.x names; its `seed` is renamed
#' `ci_search_seed` (it picks the search's starting bracket). Its `fallback` entry is not here: it
#' decides whether a failed search returns the Wald / asymptotic interval instead (a procedure choice,
#' left for an owner ruling).
#' @keywords internal
#' @noRd
EDI_UNIFIED_NUMERICS_SCHEMA = list(
	zero_one_logit_clamp = edi_schema_arg("number", lower = 0, upper = 0.5, doc = "clamp of exact 0 / 1 responses on the logit scale"),
	root_tolerance = edi_schema_arg("number", lower = 0, doc = "root-finding tolerance of the parametric-bootstrap LR interval"),
	max_root_iterations = edi_schema_arg("count", lower = 0, doc = "root-finding iterations of the parametric-bootstrap LR interval (0 = outer bracket only, as in 1.0.x)"),
	max_expansions = edi_schema_arg("count", lower = 1, doc = "bracket expansions of a CI search (randomization and bootstrap-randomization)"),
	ci_search_seed = edi_schema_arg("choice", c("asymp_then_boot", "boot_then_asymp", "asymp_only", "boot_only", "none"),
		doc = "starting bracket of the randomization CI search (ci_search_control$seed)"),
	max_radius_se_mult = edi_schema_arg("number", lower = 0),
	max_radius_scale_mult = edi_schema_arg("number", lower = 0),
	seed_boot_B = edi_schema_arg("count", lower = 1),
	pval_cache_enable = edi_schema_arg("flag"),
	pval_cache_resolution = edi_schema_arg("number", lower = 0),
	mc_enable = edi_schema_arg("flag"),
	mc_batch_size = edi_schema_arg("count", lower = 1),
	mc_min_draws = edi_schema_arg("count", lower = 1),
	mc_conf_level = edi_schema_arg("number", lower = 0, upper = 1),
	fit_warm_start_enable = edi_schema_arg("flag"),
	fit_reuse_factorizations = edi_schema_arg("flag"),
	timeout_deadline = edi_schema_arg("number", lower = 0),
	high_precision_confirm = edi_schema_arg("flag")
)
# The ci_search_control names of the entries that live in the randomization CI's control list.
EDI_UNIFIED_CI_SEARCH_ENTRIES = c(seed = "ci_search_seed", max_radius_se_mult = "max_radius_se_mult",
	max_radius_scale_mult = "max_radius_scale_mult", max_expansions = "max_expansions", seed_boot_B = "seed_boot_B",
	pval_cache_enable = "pval_cache_enable", pval_cache_resolution = "pval_cache_resolution", mc_enable = "mc_enable",
	mc_batch_size = "mc_batch_size", mc_min_draws = "mc_min_draws", mc_conf_level = "mc_conf_level",
	fit_warm_start_enable = "fit_warm_start_enable", fit_reuse_factorizations = "fit_reuse_factorizations",
	timeout_deadline = "timeout_deadline", high_precision_confirm = "high_precision_confirm")

# ---- conditions ---------------------------------------------------------------------------------

#' The schema-violation condition (§4c): the argument, the value given and the legal values.
#' @keywords internal
#' @noRd
edi_invalid_argument_condition = function(where, argument, value, legal, detail = NULL) {
	shown = if (is.null(value)) "NULL" else if (is.atomic(value) && length(value) <= 3L) paste(format(value), collapse = ", ") else paste0("<", class(value)[1L], ">")
	legal_txt = if (length(legal)) paste0(" Legal values: ", paste(legal, collapse = ", "), ".") else ""
	structure(class = c("edi_invalid_argument", "error", "condition"), list(
		message = paste0(where, ": invalid `", argument, "` = ", shown, ".", if (!is.null(detail)) paste0(" ", detail) else "", legal_txt),
		call = NULL, argument = argument, value = value, legal = legal, where = where))
}

edi_stop_invalid_argument = function(where, argument, value, legal, detail = NULL) {
	stop(edi_invalid_argument_condition(where, argument, value, legal, detail))
}

# ---- checkmate assertions generated from the schema ---------------------------------------------

#' Build the checkmate check for one schema argument (choice -> checkChoice, count -> checkCount,
#' number -> checkNumber, flag -> checkFlag, seed -> checkCount / "auto"). Returns a function of the
#' value giving TRUE or a message, exactly checkmate's check* contract.
#' @keywords internal
#' @noRd
edi_schema_assertion = function(arg) {
	function(x) edi_schema_check(arg, x)
}

#' The generated check itself, applied directly (no closure per call).
#' @keywords internal
#' @noRd
edi_schema_check = function(arg, x) {
	if (is.null(x)) return(if (isTRUE(arg$null_ok)) TRUE else "Must not be NULL")
	if (is.character(x) && length(x) == 1L && identical(x, "auto") &&
			(identical(arg$default, "auto") || arg$kind %in% c("seed", "count"))) return(TRUE)
	switch(arg$kind,
		choice = {
			if (isTRUE(arg$object_ok) && (is.list(x) || is.function(x) || inherits(x, "edi_spec"))) return(TRUE)
			if (isTRUE(arg$number_ok) && is.numeric(x)) {
				return(checkmate::checkNumber(x, lower = arg$lower %||% -Inf, finite = FALSE))
			}
			checkmate::checkChoice(x, c(arg$values, names(arg$aliases)))
		},
		count = {
			chk = checkmate::checkCount(x, positive = isTRUE((arg$lower %||% 0) >= 1))
			# a lower bound above 1 (edi_randomization(max_N_W_exact_enumeration = ), DECISION-v1.1.0-TODO-299aq)
			if (isTRUE(chk) && !is.null(arg$lower) && arg$lower > 1 && x < arg$lower) sprintf("Must be >= %s", format(arg$lower)) else chk
		},
		number = checkmate::checkNumber(x, lower = arg$lower %||% -Inf, upper = arg$upper %||% Inf, finite = TRUE),
		flag = checkmate::checkFlag(x),
		seed = checkmate::checkCount(x),
		object = TRUE,
		TRUE)
}

#' Check and normalize one argument against its schema entry; raises edi_invalid_argument.
#' @keywords internal
#' @noRd
edi_schema_check_arg = function(arg, value, where, name) {
	res = edi_schema_check(arg, value)
	if (!isTRUE(res)) {
		legal = c(if (identical(arg$default, "auto") || arg$kind == "seed") "auto", arg$values, names(arg$aliases))
		if (arg$kind == "count") legal = c(legal, sprintf("an integer >= %s", format(arg$lower %||% 0)))
		if (arg$kind == "number") legal = c(legal, sprintf("a number in [%s, %s]", format(arg$lower %||% -Inf), format(arg$upper %||% Inf)))
		# A schema argument may name the replacement for a value form the 1.0.x methods took (`list_hint`:
		# the list-valued m / b selector, DECISION-v1.1.0-TODO-299ad (c)).
		if (is.list(value) && !is.null(arg$list_hint)) res = paste0(res, ". ", arg$list_hint)
		edi_stop_invalid_argument(where, name, value, legal, detail = res)
	}
	if (is.character(value) && length(value) == 1L && !is.null(arg$aliases) && value %in% names(arg$aliases)) {
		value = unname(arg$aliases[[value]])
	}
	if (identical(arg$kind, "count") && is.numeric(value)) value = as.integer(value)
	if (identical(arg$kind, "seed") && is.numeric(value)) value = as.integer(value)
	value
}

# ---- spec objects ---------------------------------------------------------------------------------

#' Construct a spec, validated against the family schema only.
#' @keywords internal
#' @noRd
edi_new_spec = function(family, args) {
	schema = get0(family, envir = EDI_UNIFIED_FAMILY_SCHEMA, inherits = FALSE)
	where = paste0(schema$constructor, "()")
	unknown = setdiff(names(args), names(schema$args))
	if (length(unknown)) edi_stop_invalid_argument(where, unknown[1L], args[[unknown[1L]]], names(schema$args), "Unknown argument.")
	out = list()
	for (nm in names(schema$args)) {
		val = if (nm %in% names(args)) args[[nm]] else schema$args[[nm]]$default
		checked = edi_schema_check_arg(schema$args[[nm]], val, where, nm)
		out[nm] = list(checked)
	}
	# Cross-argument rules of a family (its schema's `check` function).
	if (is.function(schema$check)) schema$check(out, where)
	structure(list(family = family, args = out), class = c(paste0("edi_spec_", family), "edi_spec"))
}

edi_spec_args_from_frame = function(fn_formals, env) {
	out = list()
	for (nm in names(fn_formals)) out[nm] = list(get(nm, envir = env, inherits = FALSE))
	out
}

#' Operational settings for the unified inference verbs
#'
#' @param show_progress Show progress bars (\code{"auto"}: \code{interactive()}).
#' @param num_cores Cores (\code{"auto"}: the object's setting).
#' @param min_number_usable_samples,min_fraction_usable_samples Usable-replicate floors
#'   (\code{"auto"}: each method's default). Recorded in the result's spec.
#' @param na.rm Drop non-finite replicates (\code{"auto"}: each method's default). Recorded.
#' @param reimpute_missing_vals_each_resample Re-impute missing covariates per resample
#'   (\code{"auto"}: each method's default). Recorded.
#' @param cache_limit Maximum number of memoized results kept per object (oldest evicted first).
#' @param numerics An \code{edi_numerics()} object: numerical tuning (search and root-finding
#'   settings). Recorded in the result's spec and part of the memo key.
#' @return An object of class \code{edi_control}.
#' @export
edi_control = function(show_progress = "auto", num_cores = "auto", min_number_usable_samples = "auto",
                       min_fraction_usable_samples = "auto", na.rm = "auto",
                       reimpute_missing_vals_each_resample = "auto", cache_limit = 100L, numerics = NULL) {
	args = edi_spec_args_from_frame(formals(sys.function()), environment())
	out = list()
	for (nm in setdiff(names(EDI_UNIFIED_CONTROL_SCHEMA), "numerics")) {
		out[nm] = list(edi_schema_check_arg(EDI_UNIFIED_CONTROL_SCHEMA[[nm]], args[[nm]], "edi_control()", nm))
	}
	nu = args$numerics %||% edi_numerics()
	if (!inherits(nu, "edi_numerics")) edi_stop_invalid_argument("edi_control()", "numerics", nu, "an edi_numerics() object")
	out["numerics"] = list(nu)
	structure(out, class = "edi_control")
}

# Refs: DECISION-v1.1.0-TODO-299k
#' Numerical tuning for the unified inference verbs
#'
#' Settings that change how a procedure converges, never which procedure runs.
#' Every entry defaults to \code{"auto"}, the old method's own
#' default, so results reproduce 1.0.x. Pass as \code{edi_control(numerics = edi_numerics(...))}.
#'
#' @param zero_one_logit_clamp Clamp of exact 0 / 1 responses on the logit scale (randomization).
#' @param root_tolerance,max_root_iterations Root finding of the parametric-bootstrap LR interval.
#' @param max_expansions Bracket expansions of a randomization / bootstrap-randomization CI search.
#' @param ci_search_seed Starting bracket of the randomization CI search (1.0.x \code{ci_search_control$seed}).
#'   The asymptotic seeds are the class's Wald / asymptotic intervals at level \eqn{1 - \min(2\alpha, 0.99)}{1 - min(2 alpha, 0.99)}.
#' @param max_radius_se_mult,max_radius_scale_mult,seed_boot_B,pval_cache_enable,pval_cache_resolution,mc_enable,mc_batch_size,mc_min_draws,mc_conf_level,fit_warm_start_enable,fit_reuse_factorizations,timeout_deadline,high_precision_confirm
#'   The other 1.0.x \code{ci_search_control} entries of \code{compute_rand_confidence_interval()}.
#' @return An object of class \code{edi_numerics}.
#' @export
edi_numerics = function(zero_one_logit_clamp = "auto", root_tolerance = "auto", max_root_iterations = "auto",
                        max_expansions = "auto", ci_search_seed = "auto", max_radius_se_mult = "auto",
                        max_radius_scale_mult = "auto", seed_boot_B = "auto", pval_cache_enable = "auto",
                        pval_cache_resolution = "auto", mc_enable = "auto", mc_batch_size = "auto", mc_min_draws = "auto",
                        mc_conf_level = "auto", fit_warm_start_enable = "auto", fit_reuse_factorizations = "auto",
                        timeout_deadline = "auto", high_precision_confirm = "auto") {
	args = edi_spec_args_from_frame(formals(sys.function()), environment())
	out = list()
	for (nm in names(EDI_UNIFIED_NUMERICS_SCHEMA)) {
		out[nm] = list(edi_schema_check_arg(EDI_UNIFIED_NUMERICS_SCHEMA[[nm]], args[[nm]], "edi_numerics()", nm))
	}
	structure(out, class = "edi_numerics")
}

#' The non-"auto" numerics entries, as a named list.
#' @keywords internal
#' @noRd
edi_unified_numerics_set = function(control) {
	nu = control$numerics
	if (is.null(nu)) return(list())
	nu = unclass(nu)
	nu[!vapply(nu, function(v) is.character(v) && identical(v, "auto"), logical(1))]
}

#' Coerce `procedure` (a spec, a character shorthand or "auto") to a spec or "auto".
#' @keywords internal
#' @noRd
edi_as_spec = function(procedure, where = "procedure") {
	if (inherits(procedure, "edi_spec")) return(procedure)
	if (is.character(procedure) && length(procedure) == 1L && !is.na(procedure)) {
		if (identical(procedure, "auto")) return("auto")
		sh = get0(procedure, envir = EDI_UNIFIED_PROCEDURE_SHORTHANDS, inherits = FALSE)
		if (!is.null(sh)) return(edi_new_spec(sh[[1L]], sh[-1L]))
	}
	edi_stop_invalid_argument(where, "procedure", procedure, c("auto", "an edi_*() spec", sort(ls(EDI_UNIFIED_PROCEDURE_SHORTHANDS))))
}

#' @export
format.edi_spec = function(x, ...) {
	a = x$args
	# An argument whose schema entry lists `print_omit` values is left out of the printed spec while it holds one
	# of them (DECISION-v1.1.0-TODO-294f: edi_wald()'s nuisance = "held_fixed", the value every 1.0.x Wald SE
	# means), so the spec text of every existing call is unchanged; the value stays in the spec and its memo key.
	sch = EDI_UNIFIED_FAMILY_SCHEMA[[x$family]]$args
	omit = vapply(names(a), function(nm) {
		po = sch[[nm]]$print_omit
		!is.null(po) && is.character(a[[nm]]) && length(a[[nm]]) == 1L && a[[nm]] %in% po
	}, logical(1))
	a = a[!omit]
	shown = vapply(names(a), function(nm) {
		v = a[[nm]]
		txt = if (is.null(v)) "NULL" else if (inherits(v, "edi_spec")) format(v) else if (is.function(v)) "<function>" else if (is.list(v)) "<list>" else if (is.character(v)) paste0("\"", v, "\"") else paste(format(v), collapse = ",")
		paste0(nm, " = ", txt)
	}, character(1))
	paste0(EDI_UNIFIED_FAMILY_SCHEMA[[x$family]]$constructor, "(", paste(shown, collapse = ", "), ")")
}

#' @export
print.edi_spec = function(x, ...) {
	cat(format(x), "\n", sep = "")
	# procedure_used(result) carries the call's resolved estimand spec (Phase 4 item R2)
	es = attr(x, "estimand", exact = TRUE)
	if (inherits(es, "edi_estimand")) cat("estimand: ", format(es), "\n", sep = "")
	invisible(x)
}

#' @export
print.edi_control = function(x, ...) {
	cat("edi_control(", paste(vapply(names(x), function(nm) paste0(nm, " = ", paste(format(x[[nm]]), collapse = ",")), character(1)), collapse = ", "), ")\n", sep = "")
	invisible(x)
}

#' @export
print.edi_numerics = function(x, ...) {
	set = unclass(x)[!vapply(unclass(x), function(v) is.character(v) && identical(v, "auto"), logical(1))]
	cat("edi_numerics(", paste(vapply(names(set), function(nm) paste0(nm, " = ", paste(format(set[[nm]]), collapse = ",")), character(1)), collapse = ", "), ")\n", sep = "")
	invisible(x)
}

# ---- fit specs (DECISION-v1.1.0-TODO-5i (c)) --------------------------------------------------------
# The `fit` argument of every verb names how the model is fitted, as a spec object. v1.1.0 has exactly
# one fit, edi_ml() (plain maximum likelihood, every class's fit today), the default; it changes no
# result. edi_firth(), edi_median_br() and edi_ridge(lambda = ) / L1 / elastic net follow in v1.4.0
# (release_v1_4_0.md TODO-14), each declaring in the registry which classes and procedures support it.
# The fit is part of the memo key, so a later fit gets its own cache entries.

EDI_UNIFIED_FIT_CONSTRUCTORS = c(ml = "edi_ml")

# Refs: DECISION-v1.1.0-TODO-5i
#' Model-fit specification for the unified inference verbs
#'
#' \code{edi_ml()} is plain maximum likelihood (for the non-likelihood classes, the class's own
#' estimating equation): the fit every class uses, and the default \code{fit} of
#' \code{compute_estimate()}, \code{compute_se()}, \code{compute_pval()}, \code{compute_ci()} and
#' \code{get_summary()}. It is the only fit in this release and changes no result; penalized and
#' adjusted-score fits (Firth, median bias reduction, ridge / lasso / elastic net) are planned for EDI v1.1.0
#' (see the EDI roadmap on GitHub).
#'
#' @return An object of class \code{edi_fit}.
#' @export
edi_ml = function() {
	structure(list(fit = "ml", args = list()), class = c("edi_fit_ml", "edi_fit"))
}

#' Validate a verb's `fit` argument: a supported fit spec, else an edi_invalid_argument error naming edi_ml().
#' @keywords internal
#' @noRd
edi_as_fit = function(fit, where = "fit") {
	if (inherits(fit, "edi_fit") && is.list(fit) && is.character(fit$fit) && length(fit$fit) == 1L &&
			fit$fit %in% names(EDI_UNIFIED_FIT_CONSTRUCTORS)) {
		return(fit)
	}
	edi_stop_invalid_argument(where, "fit", fit, "edi_ml()",
		"`fit` takes a fit spec; the only fit available is edi_ml() (plain maximum likelihood).")
}

#' The memo-key material of a fit spec.
#' @keywords internal
#' @noRd
edi_unified_fit_key = function(fit) {
	if (is.null(fit)) fit = edi_ml()
	list(fit$fit, fit$args)
}

#' @export
format.edi_fit = function(x, ...) {
	a = x$args
	shown = vapply(names(a), function(nm) paste0(nm, " = ", paste(format(a[[nm]]), collapse = ",")), character(1))
	paste0(EDI_UNIFIED_FIT_CONSTRUCTORS[[x$fit]] %||% paste0("edi_", x$fit), "(", paste(shown, collapse = ", "), ")")
}

#' @export
print.edi_fit = function(x, ...) {
	cat(format(x), "\n", sep = "")
	invisible(x)
}

# ---- procedure keys (v1.1.0-TODO-299 Phase 4) -------------------------------------------------------------
# Each procedure implementation the verbs dispatch to, keyed by family and verb ("<family>[:<mode>]:<verb>"),
# with the private method that implements it and the 1.0.x public method it replaced (kept for the
# migration map, the golden corpus and messages only). The class-support table's `method_defaults` are keyed
# by these keys; edi_procedure_private_name() turns a key into the private method the dispatch calls.

#' @keywords internal
#' @noRd
EDI_PROCEDURE_KEYS = list(
	"wald:ci" = c(private = "compute_wald_confidence_interval_private", legacy = "compute_wald_confidence_interval"),
	"wald:pval" = c(private = "compute_wald_two_sided_pval_private", legacy = "compute_wald_two_sided_pval"),
	"wald:jackknife:ci" = c(private = "compute_jackknife_wald_confidence_interval_private", legacy = "compute_jackknife_wald_confidence_interval"),
	"wald:jackknife:pval" = c(private = "compute_jackknife_wald_two_sided_pval_private", legacy = "compute_jackknife_wald_two_sided_pval"),
	"asymp:dispatch:ci" = c(private = "compute_asymp_confidence_interval_private", legacy = "compute_asymp_confidence_interval"),
	"asymp:dispatch:pval" = c(private = "compute_asymp_two_sided_pval_private", legacy = "compute_asymp_two_sided_pval"),
	"asymp:score:ci" = c(private = "compute_score_confidence_interval_private", legacy = "compute_score_confidence_interval"),
	"asymp:score:pval" = c(private = "compute_score_two_sided_pval_private", legacy = "compute_score_two_sided_pval"),
	"asymp:gradient:ci" = c(private = "compute_gradient_confidence_interval_private", legacy = "compute_gradient_confidence_interval"),
	"asymp:gradient:pval" = c(private = "compute_gradient_two_sided_pval_private", legacy = "compute_gradient_two_sided_pval"),
	"asymp:lik_ratio:ci" = c(private = "compute_lik_ratio_confidence_interval_private", legacy = "compute_lik_ratio_confidence_interval"),
	"asymp:lik_ratio:pval" = c(private = "compute_lik_ratio_two_sided_pval_private", legacy = "compute_lik_ratio_two_sided_pval"),
	"asymp:lik_ratio_bartlett:ci" = c(private = "compute_lik_ratio_bartlett_confidence_interval_private", legacy = "compute_lik_ratio_bartlett_confidence_interval"),
	"asymp:lik_ratio_bartlett:pval" = c(private = "compute_lik_ratio_bartlett_two_sided_pval_private", legacy = "compute_lik_ratio_bartlett_two_sided_pval"),
	"asymp:lik_ratio_bartlett_approx:ci" = c(private = "compute_lik_ratio_bartlett_approx_confidence_interval_private", legacy = "compute_lik_ratio_bartlett_approx_confidence_interval"),
	"asymp:lik_ratio_bartlett_approx:pval" = c(private = "compute_lik_ratio_bartlett_approx_two_sided_pval_private", legacy = "compute_lik_ratio_bartlett_approx_two_sided_pval"),
	"asymp:lik_ratio_bartlett_exact:ci" = c(private = "compute_lik_ratio_bartlett_exact_confidence_interval_private", legacy = "compute_lik_ratio_bartlett_exact_confidence_interval"),
	"asymp:lik_ratio_bartlett_exact:pval" = c(private = "compute_lik_ratio_bartlett_exact_two_sided_pval_private", legacy = "compute_lik_ratio_bartlett_exact_two_sided_pval"),
	"asymp:log_rank:pval" = c(private = "compute_asymp_log_rank_two_sided_pval_for_treatment_effect_private", legacy = "compute_asymp_log_rank_two_sided_pval_for_treatment_effect"),
	"param_bootstrap:lik_ratio:ci" = c(private = "compute_lik_ratio_bootstrap_confidence_interval_private", legacy = "compute_lik_ratio_bootstrap_confidence_interval"),
	"param_bootstrap:lik_ratio:pval" = c(private = "compute_lik_ratio_bootstrap_two_sided_pval_private", legacy = "compute_lik_ratio_bootstrap_two_sided_pval"),
	"param_bootstrap:estimate:ci" = c(private = "compute_param_bootstrap_confidence_interval_private", legacy = "compute_param_bootstrap_confidence_interval"),
	"param_bootstrap:estimate:pval" = c(private = "compute_param_bootstrap_pval_private", legacy = "compute_param_bootstrap_pval"),
	"param_bootstrap:estimate:estimate" = c(private = "estimate_type_param_bootstrap", legacy = "compute_param_bootstrap_estimate"),
	"bootstrap:ci" = c(private = "compute_bootstrap_confidence_interval_private", legacy = "compute_bootstrap_confidence_interval"),
	"bootstrap:pval" = c(private = "compute_bootstrap_two_sided_pval_private", legacy = "compute_bootstrap_two_sided_pval"),
	"bootstrap:draws" = c(private = "approximate_bootstrap_distribution_beta_hat_T_private", legacy = "approximate_bootstrap_distribution_beta_hat_T"),
	"bootstrap:bayesian:ci" = c(private = "compute_bayesian_bootstrap_confidence_interval_private", legacy = "compute_bayesian_bootstrap_confidence_interval"),
	"bootstrap:bayesian:pval" = c(private = "compute_bayesian_bootstrap_two_sided_pval_private", legacy = "compute_bayesian_bootstrap_two_sided_pval"),
	"bootstrap:bayesian:draws" = c(private = "approximate_bayesian_bootstrap_distribution_beta_hat_T_private", legacy = "approximate_bayesian_bootstrap_distribution_beta_hat_T"),
	"bootstrap:m_out_of_n:ci" = c(private = "compute_m_out_of_n_bootstrap_confidence_interval_private", legacy = "compute_m_out_of_n_bootstrap_confidence_interval"),
	"bootstrap:m_out_of_n:pval" = c(private = "compute_m_out_of_n_bootstrap_two_sided_pval_private", legacy = "compute_m_out_of_n_bootstrap_two_sided_pval"),
	"bootstrap:m_out_of_n:draws" = c(private = "approximate_m_out_of_n_bootstrap_distribution_beta_hat_T_private", legacy = "approximate_m_out_of_n_bootstrap_distribution_beta_hat_T"),
	"subsampling:ci" = c(private = "compute_subsampling_confidence_interval_private", legacy = "compute_subsampling_confidence_interval"),
	"subsampling:pval" = c(private = "compute_subsampling_two_sided_pval_private", legacy = "compute_subsampling_two_sided_pval"),
	"subsampling:draws" = c(private = "approximate_subsampling_distribution_beta_hat_T_private", legacy = "approximate_subsampling_distribution_beta_hat_T"),
	"subsampling:sensitivity" = c(private = "compute_subsampling_sensitivity_private", legacy = "compute_subsampling_sensitivity"),
	"randomization:ci" = c(private = "compute_rand_confidence_interval_private", legacy = "compute_rand_confidence_interval"),
	"randomization:pval" = c(private = "compute_rand_two_sided_pval_private", legacy = "compute_rand_two_sided_pval"),
	"randomization:draws" = c(private = "approximate_randomization_distribution_beta_hat_T_private", legacy = "approximate_randomization_distribution_beta_hat_T"),
	"rand_bootstrap:ci" = c(private = "compute_rand_bootstrap_confidence_interval_private", legacy = "compute_rand_bootstrap_confidence_interval"),
	"rand_bootstrap:pval" = c(private = "compute_rand_bootstrap_two_sided_pval_private", legacy = "compute_rand_bootstrap_two_sided_pval"),
	"rand_bootstrap:draws" = c(private = "approximate_rand_bootstrap_distribution_beta_hat_T_private", legacy = "approximate_rand_bootstrap_distribution_beta_hat_T"),
	"exact:ci" = c(private = "compute_exact_confidence_interval_private", legacy = "compute_exact_confidence_interval"),
	"exact:pval" = c(private = "compute_exact_two_sided_pval_for_treatment_effect_private", legacy = "compute_exact_two_sided_pval_for_treatment_effect"),
	"jackknife:se" = c(private = "compute_jackknife_std_error_private", legacy = "compute_jackknife_std_error"),
	"jackknife:draws" = c(private = "jackknife_replicates_private", legacy = "approximate_jackknife_distribution_beta_hat_T"),
	"jackknife:estimate" = c(private = "estimate_type_jackknife_bc", legacy = "compute_jackknife_estimate"),
	"jackknife:bias" = c(private = "estimate_type_jackknife_bias", legacy = "compute_jackknife_bias_estimate")
)

#' The private method implementing a procedure key.
#' @keywords internal
#' @noRd
edi_procedure_private_name = function(key) {
	k = EDI_PROCEDURE_KEYS[[key]]
	if (is.null(k)) stop("unknown procedure key \"", key, "\"", call. = FALSE)
	k[["private"]]
}

#' The 1.0.x public method a procedure key replaced (for messages, the migration map and the golden corpus).
#' @keywords internal
#' @noRd
edi_procedure_legacy_name = function(key) EDI_PROCEDURE_KEYS[[key]][["legacy"]] %||% key

#' The procedure key of a 1.0.x method name (the golden corpus and the migration map are keyed by those).
#' @keywords internal
#' @noRd
edi_procedure_key_of_legacy = function(legacy) {
	keys = names(EDI_PROCEDURE_KEYS)
	leg = vapply(EDI_PROCEDURE_KEYS, `[[`, character(1), "legacy")
	keys[match(legacy, leg)]
}

#' How a message names a procedure that internal code still labels by its 1.0.x method name (estimate-type
#' gates, NA warnings, failure caches): the verb call that runs it, e.g.
#' "compute_bootstrap_confidence_interval" -> "compute_ci(procedure = edi_bootstrap())". A name that is not a
#' 1.0.x procedure method is returned as "name()".
#' @keywords internal
#' @noRd
edi_procedure_call_label = function(name) {
	nm = sub("\\(\\)$", "", as.character(name)[1L])
	key = edi_procedure_key_of_legacy(nm)
	if (is.na(key)) return(paste0(nm, "()"))
	edi_procedure_label(key)
}

#' Like edi_procedure_call_label(), but any other label (a family name such as "wald", a context such as
#' "bootstrap") is returned unchanged.
#' @keywords internal
#' @noRd
edi_procedure_display = function(name) {
	nm = sub("\\(\\)$", "", as.character(name)[1L])
	if (is.na(edi_procedure_key_of_legacy(nm))) return(as.character(name)[1L])
	edi_procedure_call_label(nm)
}

#' How a message names a procedure key: the verb call that runs it (e.g. "compute_ci(procedure =
#' edi_bootstrap(weights = \"bayesian\"))"); the draws and diagnostics keys by their accessor.
#' @keywords internal
#' @noRd
edi_procedure_label = function(key) {
	parts = strsplit(key, ":", fixed = TRUE)[[1L]]
	if (length(parts) < 2L) return(key)
	family = parts[1L]; verb = parts[length(parts)]; mode = if (length(parts) == 3L) parts[2L] else NULL
	args = if (is.null(mode)) "" else switch(family,
		asymp = if (identical(mode, "dispatch")) "" else sprintf("test = \"%s\"", mode),
		bootstrap = if (identical(mode, "bayesian")) "weights = \"bayesian\"" else if (identical(mode, "m_out_of_n")) "m = \"auto\"" else "",
		param_bootstrap = sprintf("statistic = \"%s\"", mode),
		wald = if (identical(mode, "jackknife")) "se = edi_jackknife()" else "",
		"")
	spec = sprintf("edi_%s(%s)", family, args)
	switch(verb,
		ci = sprintf("compute_ci(procedure = %s)", spec),
		pval = sprintf("compute_pval(procedure = %s)", spec),
		se = sprintf("compute_se(procedure = %s)", spec),
		estimate = sprintf("compute_estimate(procedure = %s)", spec),
		draws = sprintf("resampled_draws() of %s", spec),
		sensitivity = sprintf("get_subsampling_sensitivity(procedure = %s)", spec),
		key)
}
