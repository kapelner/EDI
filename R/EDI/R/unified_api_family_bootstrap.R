# v1.1.0-TODO-299 Phase 2 family file (b): the nonparametric bootstrap (ordinary, Bayesian weights,
# m-out-of-n) and subsampling. Owned by the bootstrap family agent (R/package_tests/unified_api_golden/
# PHASE2_FILE_OWNERSHIP.md). Registers schema entries, constructors and hooks with
# edi_register_unified_family().
#
# Every legal value comes from EDI_BOOTSTRAP_FAMILY_VOCABULARY (inference_ext_exchangeable_resampling_units.R),
# the same list the old compute_* methods check against (plan §4c), so the schema and the methods
# cannot drift. Phase 2 (b) wires:
#   - `resample` (DECISION-v1.1.0-TODO-299k) on every scheme: 1.0.x bootstrap_type (ordinary and
#     m-out-of-n), weighting_unit_type (weights = "bayesian") and subsampling_type (edi_subsampling());
#     "design_default" is 1.0.x NULL; a non-default value is refused on a design without blocks by the
#     named predicate blocking_design_resample, which holds the rule itself;
#   - one-sided p-values (plan §4b, DECISION-v1.1.0-TODO-299a) for the signed types;
#   - results that carry the draws their own computation used (captured inside the old method through
#     edi_bootstrap_capture(), never recomputed), the test statistic and, for the n-out-of-n schemes,
#     the bootstrap bias estimate.

EDI_UNIFIED_BOOTSTRAP_CI_TYPES = Reduce(union, lapply(EDI_BOOTSTRAP_FAMILY_VOCABULARY$types[c("ordinary", "bayesian", "m_out_of_n")], `[[`, "ci"))
EDI_UNIFIED_BOOTSTRAP_PVAL_TYPES = Reduce(union, lapply(EDI_BOOTSTRAP_FAMILY_VOCABULARY$types[c("ordinary", "bayesian", "m_out_of_n")], `[[`, "pval"))
EDI_UNIFIED_BOOTSTRAP_TYPE_ARG = edi_schema_arg("choice", union(EDI_UNIFIED_BOOTSTRAP_CI_TYPES, EDI_UNIFIED_BOOTSTRAP_PVAL_TYPES), verbs = c("pval", "ci"),
	by_verb = list(pval = EDI_UNIFIED_BOOTSTRAP_PVAL_TYPES, ci = EDI_UNIFIED_BOOTSTRAP_CI_TYPES),
	m_out_of_n_by_verb = EDI_BOOTSTRAP_FAMILY_VOCABULARY$types$m_out_of_n,
	# the types whose `se` argument applies: they divide by a standard error (the Bayesian "wald" type
	# divides by the SD of the draws)
	studentized = c(EDI_BOOTSTRAP_FAMILY_VOCABULARY$se_types, "wald"),
	second_level = c(EDI_BOOTSTRAP_FAMILY_VOCABULARY$nested_types, EDI_BOOTSTRAP_FAMILY_VOCABULARY$smoothed_types),
	reads_estimate_type = EDI_BOOTSTRAP_FAMILY_VOCABULARY$reads_estimate_type,
	one_sided = setdiff(EDI_BOOTSTRAP_FAMILY_VOCABULARY$one_sided_pval_types, EDI_BOOTSTRAP_FAMILY_VOCABULARY$symmetric_types),
	doc = "interval / p-value type; the legal set per verb is by_verb (m-out-of-n: m_out_of_n_by_verb)")
# The bootstrap types that divide by a standard error (the schema's bootstrap `type` entry); also read
# by the randomization-bootstrap family.
EDI_UNIFIED_STUDENTIZED_TYPES = EDI_UNIFIED_BOOTSTRAP_TYPE_ARG$studentized
EDI_UNIFIED_RESAMPLE_VALUES = EDI_BOOTSTRAP_FAMILY_VOCABULARY$resample

edi_unified_bootstrap_mode = function(spec) {
	if (identical(spec$args$weights, "bayesian")) return("bayesian")
	if (!is.null(spec$args$m)) return("m_out_of_n")
	"ordinary"
}

#' The formal argument names of an object's method, looking through a lazy-component stub (a
#' `function(...)` that installs its component on first call) to the component's real method, so the
#' check never installs anything on the caller's object.
#' @keywords internal
#' @noRd
edi_unified_bootstrap_method_formals = function(inf, method) {
	if (is.null(method)) return(character())
	f = tryCatch(inf[[method]], error = function(e) NULL)
	if (!is.function(f)) return(character())
	comp = attr(f, "inference_lazy_component_stub", exact = TRUE)
	if (!is.null(comp)) {
		d = tryCatch(get_lazy_component_dispatch(comp, class(inf)[1L]), error = function(e) NULL)
		f = d$public[[method]] %||% d$private[[method]]
		if (!is.function(f)) return(character())
	}
	names(formals(f))
}

#' Whether the old method behind a resolved call takes `arg` by name (edi_unified_call_old() drops
#' arguments a method does not declare, so a value it cannot take must be refused, not passed).
#' @keywords internal
#' @noRd
edi_unified_bootstrap_method_takes = function(inf, spec, arg) {
	arg %in% edi_unified_bootstrap_method_formals(inf, attr(spec, "old_method", exact = TRUE))
}

#' The `resample` values a call supports: every scheme when the old method takes its 1.0.x argument
#' (bootstrap_type / weighting_unit_type / subsampling_type; class-specific implementations that do
#' not take it support only "design_default"), and not the nested bootstrap CI types (their inner
#' bootstrap always uses the design default). Whether the design has blocks is the predicate's job.
#' @keywords internal
#' @noRd
edi_unified_bootstrap_resample_values = function(ctx, mode) {
	vocab = EDI_BOOTSTRAP_FAMILY_VOCABULARY
	if (!edi_unified_bootstrap_method_takes(ctx$inf, ctx$spec, vocab$resample_old_arg[[mode]])) return(vocab$resample_default)
	if (identical(mode, "ordinary") && isTRUE(ctx$spec$args$type %in% vocab$nested_types)) return(vocab$resample_default)
	vocab$resample
}

#' resample = "within_blocks" / "resample_blocks" needs a blocking design. The rule itself
#' (edi_bootstrap_resample_defined()), the same one the old methods' assert_valid_bootstrap_type()
#' applies, evaluated whether or not package assertions are on.
#' @keywords internal
#' @noRd
edi_unified_predicate_blocking_design_resample = list(
	doc = sprintf("resample = \"within_blocks\" / \"resample_blocks\" needs a blocking design (%s)",
		paste(EDI_BOOTSTRAP_FAMILY_VOCABULARY$blocking_designs, collapse = ", ")),
	fn = function(inf, value) edi_bootstrap_resample_defined(inf$.__enclos_env__$private$des_obj, value))

#' Old-method arguments shared by the bootstrap and subsampling families: the resampling scheme under
#' its 1.0.x name and the alternative of a one-sided p-value.
#' @keywords internal
#' @noRd
edi_unified_bootstrap_scheme_args = function(ctx, x, mode) {
	a = ctx$a
	r = a$resample
	if (is.character(r) && length(r) == 1L && !(r %in% c(EDI_BOOTSTRAP_FAMILY_VOCABULARY$resample_default, "not_applicable"))) {
		x[EDI_BOOTSTRAP_FAMILY_VOCABULARY$resample_old_arg[[mode]]] = list(r)
	}
	alt = ctx$call$alternative %||% "two.sided"
	if (identical(ctx$verb, "pval") && !identical(alt, "two.sided")) x$alternative = alt
	x
}

#' Dispatch a bootstrap / subsampling p-value or interval to its old method, capturing the draws and
#' the test statistic the method's own computation used (edi_bootstrap_capture(); plan §6 / §8). The
#' draws are never recomputed, so the old method's value is untouched (an earlier attempt that drew
#' first and reused the draws moved iterative fits through their warm starts), and the result never
#' needs a reference to the inference object. Returns list(value, draws, draws_note, statistic, bias,
#' diagnostics); `draws` is always present (NULL with a draws_note when the computation records none).
#' @keywords internal
#' @noRd
edi_unified_bootstrap_dispatch_captured = function(ctx) {
	alt = ctx$call$alternative %||% "two.sided"
	method = attr(ctx$spec, "old_method", exact = TRUE)
	if (identical(ctx$verb, "pval") && !identical(alt, "two.sided") && !edi_unified_bootstrap_method_takes(ctx$self, ctx$spec, "alternative")) {
		edi_unified_raise(ctx$self, ctx$spec$family, "one_sided_not_supported",
			why = sprintf("alternative = \"%s\" with %s: %s has its own %s(), which has no one-sided p-value",
				alt, format(ctx$spec), class(ctx$self)[1L], method), label = "a one-sided p-value")
	}
	priv = ctx$private
	cap = new.env(parent = emptyenv())
	cap$owner = priv
	prev = priv$unified_draws_capture
	priv$unified_draws_capture = cap
	on.exit(priv$unified_draws_capture <- prev, add = TRUE)
	value = ctx$old()
	draws = get0("draws", envir = cap, inherits = FALSE)
	statistic = get0("statistic", envir = cap, inherits = FALSE)
	estimate = get0("estimate", envir = cap, inherits = FALSE)
	mode = edi_unified_spec_mode(ctx$spec) %||% ctx$spec$family
	diagnostics = list()
	if (!is.null(draws)) diagnostics$usable_replicates = sum(is.finite(draws))
	# The bootstrap bias estimate mean(theta*) - theta_hat, for the n-out-of-n schemes (an m-out-of-n
	# or subsample replicate estimates a different-size estimator, so its mean says nothing about the
	# bias of theta_hat).
	bias = NULL
	if (!is.null(draws) && is.numeric(estimate) && mode %in% c("ordinary", "bayesian")) {
		fin = draws[is.finite(draws)]
		if (length(fin)) bias = mean(fin) - estimate
	}
	note = NULL
	if (is.null(draws)) {
		type = ctx$spec$args$type
		note = if (isTRUE(type %in% EDI_UNIFIED_BOOTSTRAP_TYPE_ARG$second_level)) {
			sprintf("the \"%s\" interval calibrates or smooths with further resampling, so it has no single set of draws", type)
		} else {
			sprintf("%s's own %s() does not record the draws it used", class(ctx$self)[1L], method)
		}
	}
	list(value = value, draws = draws, draws_note = note, statistic = statistic, bias = bias, diagnostics = diagnostics)
}

# ---- edi_bootstrap() ----------------------------------------------------------------------------------

edi_register_unified_family("bootstrap",
	schema = list(
		constructor = "edi_bootstrap", label = "bootstrap", verbs = c("se", "pval", "ci"),
		args = list(
			type = EDI_UNIFIED_BOOTSTRAP_TYPE_ARG,
			B = edi_schema_arg("count", lower = 1),
			resample = edi_schema_arg("choice", EDI_UNIFIED_RESAMPLE_VALUES,
				doc = "1.0.x bootstrap_type (and weighting_unit_type for weights = \"bayesian\", DECISION-v1.1.0-TODO-299k)"),
			seed = edi_schema_arg("seed"),
			weights = edi_schema_arg("choice", c("multinomial", "bayesian"), default = "multinomial"),
			m = edi_schema_arg("count", lower = 1, default = NULL, null_ok = TRUE, doc = "NULL = n-out-of-n; an integer or \"auto\" = m-out-of-n"),
			scaling = edi_schema_arg("choice", EDI_BOOTSTRAP_FAMILY_VOCABULARY$scaling, default = "sqrt_n", object_ok = TRUE,
				doc = "m-out-of-n scaling: \"sqrt_n\", list(rate_exponent = ) or a function of the size"),
			se = edi_schema_arg("choice", EDI_UNIFIED_SE_VALUES, aliases = EDI_UNIFIED_SE_ALIASES)
		)
	),
	hooks = list(
		mode = edi_unified_bootstrap_mode,
		capability = function(verb, mode, spec) if (identical(mode, "bayesian")) "bayesian_bootstrap" else "nonparametric_bootstrap",
		supported_values = function(arg, ctx) {
			s = ctx$support; ci = identical(ctx$verb, "ci")
			switch(arg,
				type = switch(ctx$mode,
					ordinary = if (ci) s$bootstrap_ci_types else s$bootstrap_pval_types,
					bayesian = if (ci) s$bayesian_bootstrap_ci_types else s$bayesian_bootstrap_pval_types,
					m_out_of_n = if (ci) s$m_out_of_n_ci_types else s$m_out_of_n_pval_types),
				resample = edi_unified_bootstrap_resample_values(ctx, ctx$mode),
				weights = c(if ("nonparametric_bootstrap" %in% ctx$caps) "multinomial", if ("bayesian_bootstrap" %in% ctx$caps) "bayesian"),
				se = s$wald_se_types,
				scaling = ctx$sch$scaling$values,
				NULL)
		},
		pre_validate = function(inf, spec, verb, support) {
			if (identical(verb, "se") && identical(edi_unified_bootstrap_mode(spec), "m_out_of_n")) {
				edi_unified_refuse(inf, "bootstrap", verb, "m", spec$args$m, "NULL", "m_out_of_n_bootstrap_has_no_se")
			}
		},
		resolve = function(ctx) {
			a = ctx$args; is_auto = ctx$is_auto; verb = ctx$verb; ci = identical(verb, "ci"); private = ctx$private; inf = ctx$inf
			mode = edi_unified_bootstrap_mode(ctx$spec)
			method = switch(mode,
				ordinary = if (identical(verb, "se")) "approximate_bootstrap_distribution_beta_hat_T" else if (ci) "compute_bootstrap_confidence_interval" else "compute_bootstrap_two_sided_pval",
				bayesian = if (identical(verb, "se")) "approximate_bayesian_bootstrap_distribution_beta_hat_T" else if (ci) "compute_bayesian_bootstrap_confidence_interval" else "compute_bayesian_bootstrap_two_sided_pval",
				m_out_of_n = if (ci) "compute_m_out_of_n_bootstrap_confidence_interval" else "compute_m_out_of_n_bootstrap_two_sided_pval")
			md = function(arg) ctx$method_default(method, arg)
			if (is_auto(a$B)) a$B = as.integer(md("B") %||% 501L)
			if (is_auto(a$resample)) a$resample = EDI_BOOTSTRAP_FAMILY_VOCABULARY$resample_default
			if (is_auto(a$m)) a$m = "floor(n_units^0.7)"
			if (identical(verb, "se")) {
				a$type = "not_applicable"
			} else if (is_auto(a$type)) {
				a$type = switch(mode,
					ordinary = {
						d = md("type")
						if (!is.null(d)) d else if (is.function(private$get_bootstrap_type)) tolower(private$get_bootstrap_type(NULL))
						else tolower(edi_bootstrap_dispatch_policy(class(inf), object = inf))
					},
					# the Bayesian bootstrap's type = NULL rule: `type %||% "percentile"`
					# (inference_all_abstract_bayesian_bootstrap.R, compute_bayesian_bootstrap_*()).
					bayesian = md("type") %||% "percentile",
					m_out_of_n = md("type") %||% ctx$sch$type$m_out_of_n_by_verb[[verb]])
			}
			if (is_auto(a$se)) a$se = if (a$type %in% EDI_UNIFIED_STUDENTIZED_TYPES) "class_default" else "not_applicable"
			list(args = a, seed_needed = TRUE, method = method)
		},
		value_predicates = list(list(arg = "resample", values = setdiff(EDI_UNIFIED_RESAMPLE_VALUES, EDI_BOOTSTRAP_FAMILY_VOCABULARY$resample_default),
			requires = "blocking_design_resample")),
		# One-sided p-values (plan §4b): the signed types of every scheme; "symmetric" is refused. A class
		# whose own p-value method has no `alternative` is refused when the call dispatches.
		one_sided = function(spec, support) isTRUE(spec$args$type %in% EDI_UNIFIED_BOOTSTRAP_TYPE_ARG$one_sided),
		estimate_type_rule = function(inf, spec, verb, et, info) {
			if (!identical(edi_unified_bootstrap_mode(spec), "ordinary") || identical(verb, "se")) return("other")
			parent = "edi_estimate_type_procedure_unsupported"
			if (isTRUE(info$nests_resampling)) {
				return(edi_estimate_type_condition(inf, c("edi_estimate_type_nested_resampling", parent),
					sprintf("%s: %s is refused under estimate_type = \"%s\": that estimate is itself a resampling estimate (DECISION-v1.1.0-TODO-5e).",
						class(inf)[1L], format(spec), et), et, procedure = format(spec)))
			}
			if (!(spec$args$type %in% EDI_UNIFIED_BOOTSTRAP_TYPE_ARG$reads_estimate_type)) {
				return(edi_estimate_type_condition(inf, parent, sprintf("%s: %s is refused under estimate_type = \"%s\" (only percentile / basic / symmetric read the type).",
					class(inf)[1L], format(spec), et), et, procedure = format(spec)))
			}
			NULL
		},
		old_args = function(ctx) {
			a = ctx$a; add = ctx$add; ex = ctx$ex; verb = ctx$verb
			x = c(ctx$scalar, ctx$ctrl)
			x = add(x, "B", a$B, ex("B"))
			if (!identical(verb, "se")) x = add(x, "type", a$type, ex("type"))
			if (identical(ctx$mode, "m_out_of_n")) {
				x = add(x, "m", a$m, ex("m") && is.numeric(a$m))
				x = add(x, "scaling", a$scaling, !identical(a$scaling, "sqrt_n"))
			}
			x = edi_unified_bootstrap_scheme_args(ctx, x, ctx$mode)
			if (identical(verb, "se")) x = x[intersect(names(x), c("B", "show_progress", "reimpute_missing_vals_each_resample",
				EDI_BOOTSTRAP_FAMILY_VOCABULARY$resample_old_arg[[ctx$mode]]))]
			x
		},
		dispatch = function(ctx) {
			if (!identical(ctx$verb, "se")) return(edi_unified_bootstrap_dispatch_captured(ctx))
			d = ctx$draws %||% stop("the bootstrap distribution could not be computed")
			fin = d[is.finite(d)]
			list(value = if (length(fin) >= 2L) stats::sd(fin) else NA_real_, diagnostics = list(usable_replicates = length(fin)))
		},
		# The draws of compute_se() (its value is their SD); a p-value or interval returns the draws its
		# own computation recorded (dispatch above). The plan is also what the coordinator's legacy lazy
		# path recomputes from, so it names the same scheme and scaling as the call.
		draws_plan = function(call) {
			a = call$spec$args; sp = list(show_progress = FALSE)
			resample_arg = function(r) if (is.character(r) && !(r %in% c(EDI_BOOTSTRAP_FAMILY_VOCABULARY$resample_default, "not_applicable"))) r
			switch(edi_unified_bootstrap_mode(call$spec),
				ordinary = list("approximate_bootstrap_distribution_beta_hat_T", c(list(B = a$B, bootstrap_type = resample_arg(a$resample)), sp)),
				bayesian = list("approximate_bayesian_bootstrap_distribution_beta_hat_T", c(list(B = a$B, weighting_unit_type = resample_arg(a$resample)), sp)),
				m_out_of_n = list("approximate_m_out_of_n_bootstrap_distribution_beta_hat_T", c(list(B = a$B, m = if (is.numeric(a$m)) a$m,
					bootstrap_type = resample_arg(a$resample), scaling = if (!identical(a$scaling, "sqrt_n")) a$scaling), sp)))
		},
		draws_shared = function(call) {
			identical(call$verb, "se") || !(call$spec$args$type %in% EDI_UNIFIED_BOOTSTRAP_TYPE_ARG$second_level)
		}
	),
	shorthands = list(bootstrap = list("bootstrap"), bayesian_bootstrap = list("bootstrap", weights = "bayesian"),
		m_out_of_n_bootstrap = list("bootstrap", m = "auto")),
	predicates = list(blocking_design_resample = edi_unified_predicate_blocking_design_resample)
)

#' @rdname edi_wald
#' @param type The interval / p-value type of the family (\code{"auto"}: the class's 1.0.x default).
#'   One-sided p-values (\code{compute_pval(alternative = "greater" / "less")}) are offered for the
#'   signed types (percentile, studentized, bootstrap-t, bca, the Bayesian wald, and the m-out-of-n /
#'   subsampling centered type), not for \code{"symmetric"}.
#' @param resample \code{"auto"}, \code{"design_default"}, \code{"within_blocks"} or \code{"resample_blocks"}
#'   (1.0.x \code{bootstrap_type}, \code{weighting_unit_type} for \code{weights = "bayesian"}, and
#'   \code{subsampling_type} for \code{edi_subsampling()}); the last two need a blocking design.
#' @param weights \code{"multinomial"} (ordinary bootstrap) or \code{"bayesian"} (Dirichlet weights).
#' @param m \code{NULL} (n-out-of-n), \code{"auto"} or an integer (m-out-of-n bootstrap).
#' @param scaling m-out-of-n / subsampling scaling (\code{"sqrt_n"}, a \code{list(rate_exponent = )} or a function).
#' @export
edi_bootstrap = function(type = "auto", B = "auto", resample = "auto", seed = "auto", weights = "multinomial",
                         m = NULL, scaling = "sqrt_n", se = "auto") {
	edi_new_spec("bootstrap", edi_spec_args_from_frame(formals(sys.function()), environment()))
}

# ---- edi_subsampling() --------------------------------------------------------------------------------

edi_register_unified_family("subsampling",
	schema = list(
		constructor = "edi_subsampling", label = "subsampling", verbs = c("pval", "ci"),
		args = list(
			b = edi_schema_arg("count", lower = 1, verbs = c("pval", "ci")),
			B = edi_schema_arg("count", lower = 1, verbs = c("pval", "ci")),
			type = edi_schema_arg("choice", union(EDI_BOOTSTRAP_FAMILY_VOCABULARY$types$subsampling$pval, EDI_BOOTSTRAP_FAMILY_VOCABULARY$types$subsampling$ci),
				verbs = c("pval", "ci"), by_verb = EDI_BOOTSTRAP_FAMILY_VOCABULARY$types$subsampling),
			scaling = edi_schema_arg("choice", EDI_BOOTSTRAP_FAMILY_VOCABULARY$scaling, default = "sqrt_n", object_ok = TRUE, verbs = c("pval", "ci")),
			seed = edi_schema_arg("seed", verbs = c("pval", "ci")),
			# DECISION-v1.1.0-TODO-299k: 1.0.x subsampling_type.
			resample = edi_schema_arg("choice", EDI_UNIFIED_RESAMPLE_VALUES, verbs = c("pval", "ci"),
				doc = "1.0.x subsampling_type")
		)
	),
	hooks = list(
		mode = function(spec) "subsampling",
		capability = function(verb, mode, spec) "nonparametric_bootstrap",
		supported_values = function(arg, ctx) switch(arg,
			type = if (identical(ctx$verb, "ci")) ctx$support$subsampling_ci_types else ctx$support$subsampling_pval_types,
			scaling = ctx$sch$scaling$values,
			resample = edi_unified_bootstrap_resample_values(ctx, "subsampling"),
			NULL),
		resolve = function(ctx) {
			a = ctx$args; is_auto = ctx$is_auto; verb = ctx$verb
			method = if (identical(verb, "ci")) "compute_subsampling_confidence_interval" else "compute_subsampling_two_sided_pval"
			if (is_auto(a$B)) a$B = as.integer(ctx$method_default(method, "B") %||% 501L)
			if (is_auto(a$b)) a$b = "floor(n_units^0.7)"
			if (is_auto(a$type)) a$type = ctx$method_default(method, "type") %||% ctx$sch$type$by_verb[[verb]]
			if (is_auto(a$resample)) a$resample = EDI_BOOTSTRAP_FAMILY_VOCABULARY$resample_default
			list(args = a, seed_needed = TRUE, method = method)
		},
		value_predicates = list(list(arg = "resample", values = setdiff(EDI_UNIFIED_RESAMPLE_VALUES, EDI_BOOTSTRAP_FAMILY_VOCABULARY$resample_default),
			requires = "blocking_design_resample")),
		# "centered" is the single tail of the signed scaled centred statistic (§4b); a ratio estimand's
		# symmetric p-value is refused inside the method (classed one_sided_not_supported).
		one_sided = function(spec, support) isTRUE(spec$args$type %in% EDI_UNIFIED_BOOTSTRAP_TYPE_ARG$one_sided),
		old_args = function(ctx) {
			a = ctx$a; add = ctx$add; ex = ctx$ex
			x = c(ctx$scalar, ctx$ctrl)
			x = add(x, "B", a$B, ex("B")); x = add(x, "b", a$b, ex("b") && is.numeric(a$b))
			x = add(x, "type", a$type, ex("type")); x = add(x, "scaling", a$scaling, !identical(a$scaling, "sqrt_n"))
			edi_unified_bootstrap_scheme_args(ctx, x, "subsampling")
		},
		dispatch = edi_unified_bootstrap_dispatch_captured,
		draws_plan = function(call) {
			a = call$spec$args
			r = a$resample
			list("approximate_subsampling_distribution_beta_hat_T", c(list(B = a$B, b = if (is.numeric(a$b)) a$b,
				subsampling_type = if (is.character(r) && !(r %in% c(EDI_BOOTSTRAP_FAMILY_VOCABULARY$resample_default, "not_applicable"))) r,
				scaling = if (!identical(a$scaling, "sqrt_n")) a$scaling), list(show_progress = FALSE)))
		}
	),
	shorthands = list(subsampling = list("subsampling"))
)

#' @rdname edi_wald
#' @param b Subsample size (\code{"auto"}: today's rule).
#' @export
edi_subsampling = function(b = "auto", B = "auto", type = "auto", scaling = "sqrt_n", seed = "auto", resample = "auto") {
	edi_new_spec("subsampling", edi_spec_args_from_frame(formals(sys.function()), environment()))
}

#' get_subsampling_sensitivity(procedure = edi_subsampling()) (§3b): the renamed
#' compute_subsampling_sensitivity(), taking its B, scaling, resampling scheme and seed from a
#' subsampling spec. A non-default `resample` is checked by the same named predicate as the verbs.
#' @keywords internal
#' @noRd
edi_unified_subsampling_sensitivity = function(self, private, procedure, control, ...) {
	spec = edi_as_spec(procedure)
	if (identical(spec, "auto")) spec = edi_subsampling()
	if (!identical(spec$family, "subsampling")) edi_stop_invalid_argument("get_subsampling_sensitivity()", "procedure", spec, "an edi_subsampling() spec")
	if (!("nonparametric_bootstrap" %in% tryCatch(self$capabilities(), error = function(e) character()))) {
		edi_unified_raise(self, "nonparametric_bootstrap", "nonparametric_bootstrap_not_supported")
	}
	explicit_B = !identical(spec$args$B, "auto")
	seed = if (identical(spec$args$seed, "auto")) edi_unified_object_seed(private) else spec$args$seed
	args = c(list(...), list(show_progress = if (identical(control$show_progress, "auto")) interactive() else isTRUE(control$show_progress)))
	if (explicit_B) args$B = spec$args$B
	if (!identical(spec$args$scaling, "sqrt_n")) args$scaling = spec$args$scaling
	r = spec$args$resample
	if (is.character(r) && !(r %in% c("auto", EDI_BOOTSTRAP_FAMILY_VOCABULARY$resample_default))) {
		if (!isTRUE(edi_unified_predicate_blocking_design_resample$fn(self, r))) {
			edi_unified_refuse(self, "subsampling", "pval", "resample", r, EDI_BOOTSTRAP_FAMILY_VOCABULARY$resample_default, "blocking_design_resample_not_met")
		}
		args$subsampling_type = r
	}
	edi_unified_run_isolated(self, list(seed = seed), function() do.call(self$compute_subsampling_sensitivity, args))
}
