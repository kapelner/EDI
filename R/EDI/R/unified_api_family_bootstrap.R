# v1.1.0-TODO-299 Phase 2 family file (b): the nonparametric bootstrap (ordinary, Bayesian weights,
# m-out-of-n) and subsampling. Owned by the bootstrap family agent (R/dev_tests/unified_api_golden/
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

# Refs: v1.1.0-TODO-299 Phase 4
#' Whether the implementation behind a resolved call takes `arg` by name (edi_unified_call_old() drops
#' arguments an implementation does not declare, so a value it cannot take must be refused, not passed).
#' Read from the class-support table: `method_defaults` lists, per procedure key, every argument of the
#' class's implementation (declared, no formals probe).
#' @keywords internal
#' @noRd
edi_unified_procedure_takes = function(support, key, arg) {
	!is.null(key) && arg %in% names(support$method_defaults[[key]] %||% list())
}

#' The `resample` values a call supports: every scheme when the implementation takes its 1.0.x argument
#' (bootstrap_type / weighting_unit_type / subsampling_type; class-specific implementations that do
#' not take it support only "design_default"), and not the nested bootstrap CI types (their inner
#' bootstrap always uses the design default). Whether the design has blocks is the predicate's job.
#' @keywords internal
#' @noRd
edi_unified_bootstrap_resample_values = function(ctx, mode) {
	vocab = EDI_BOOTSTRAP_FAMILY_VOCABULARY
	if (!edi_unified_procedure_takes(ctx$support, attr(ctx$spec, "procedure_key", exact = TRUE), vocab$resample_old_arg[[mode]])) return(vocab$resample_default)
	if (identical(mode, "ordinary") && isTRUE(ctx$spec$args$type %in% vocab$nested_types)) return(vocab$resample_default)
	vocab$resample
}

# Refs: DECISION-v1.1.0-TODO-299ac (1)
#' The `type` values a call supports. The bootstrap schemes are
#' design-gated (a sequential design refuses the nonparametric bootstrap), so when the object offers the
#' scheme's capability on its own design the subset is read live: the object's own assertChoice() lists
#' (private bootstrap_*_types / bayesian_bootstrap_*_types, which the old methods check against) and the
#' family vocabulary for m-out-of-n and subsampling. The static class-support table is the fallback
#' (the object holds no list, or does not offer the scheme, in which case the capability gate refuses).
#' @keywords internal
#' @noRd
edi_unified_bootstrap_type_values = function(ctx, mode) {
	s = ctx$support; side = if (identical(ctx$verb, "ci")) "ci" else "pval"
	static = switch(mode,
		ordinary = s[[paste0("bootstrap_", side, "_types")]],
		bayesian = s[[paste0("bayesian_bootstrap_", side, "_types")]],
		m_out_of_n = s[[paste0("m_out_of_n_", side, "_types")]],
		subsampling = s[[paste0("subsampling_", side, "_types")]])
	cap = if (identical(mode, "bayesian")) "bayesian_bootstrap" else "nonparametric_bootstrap"
	if (!is.function(ctx$has_cap) || !isTRUE(ctx$has_cap(cap))) return(static)
	priv = ctx$inf$.__enclos_env__$private
	live = switch(mode,
		ordinary = priv[[paste0("bootstrap_", side, "_types")]],
		bayesian = priv[[paste0("bayesian_bootstrap_", side, "_types")]],
		m_out_of_n = EDI_BOOTSTRAP_FAMILY_VOCABULARY$types$m_out_of_n[[side]],
		subsampling = EDI_BOOTSTRAP_FAMILY_VOCABULARY$types$subsampling[[side]])
	# v1.0.7-TODO-289: the Bayesian studentized types are declared off per class (no per-replicate standard error); the
	# object's own list is the family vocabulary and does not know that.
	if (identical(mode, "bayesian") && is.character(live) && length(live) && length(static)) return(intersect(live, static))
	if (is.character(live) && length(live)) live else static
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
#' needs a reference to the inference object. Returns list(value, draws, statistic, bias, diagnostics);
#' `draws` only when the computation recorded them.
#' @keywords internal
#' @noRd
edi_unified_bootstrap_dispatch_captured = function(ctx) {
	alt = ctx$call$alternative %||% "two.sided"
	method = attr(ctx$spec, "procedure_key", exact = TRUE)
	if (identical(ctx$verb, "pval") && !identical(alt, "two.sided") && !edi_unified_procedure_takes(ctx$support, method, "alternative")) {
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
	out = list(value = value, statistic = statistic, bias = bias, diagnostics = diagnostics)
	# Without recorded draws (a class's own implementation, or a second-level interval) the `draws`
	# element is left out, so the core keeps its 1.0.x-equivalent path for this result: a lazy
	# recomputation where the plan is shared, else its draws_note.
	if (!is.null(draws)) out["draws"] = list(draws)
	out
}

# ---- edi_bootstrap() ----------------------------------------------------------------------------------

edi_register_unified_family("bootstrap",
	schema = list(
		constructor = "edi_bootstrap", label = "bootstrap", verbs = c("se", "pval", "ci"),
		args = list(
			type = EDI_UNIFIED_BOOTSTRAP_TYPE_ARG,
			B = edi_schema_arg("count", lower = 1),
			resample = edi_schema_arg("choice", EDI_UNIFIED_RESAMPLE_VALUES,
				# DECISION-v1.1.0-TODO-299k
				doc = "1.0.x bootstrap_type (and weighting_unit_type for weights = \"bayesian\")"),
			seed = edi_schema_arg("seed"),
			weights = edi_schema_arg("choice", c("multinomial", "bayesian"), default = "multinomial"),
			m = edi_schema_arg("count", lower = 1, default = NULL, null_ok = TRUE, doc = "NULL = n-out-of-n; an integer or \"auto\" = m-out-of-n",
				# DECISION-v1.1.0-TODO-299ad (c)
				list_hint = paste0("The list-valued selector form of 1.0.x was dropped; select m first, ",
					"m = obj$select_optimal_m_out_of_n_bootstrap(...)$m_optimal, then pass edi_bootstrap(m = m).")),
			scaling = edi_schema_arg("choice", EDI_BOOTSTRAP_FAMILY_VOCABULARY$scaling, default = "sqrt_n", object_ok = TRUE,
				doc = "m-out-of-n scaling: \"sqrt_n\", list(rate_exponent = ) or a function of the size"),
			se = edi_schema_arg("choice", EDI_UNIFIED_SE_VALUES, aliases = EDI_UNIFIED_SE_ALIASES)
		)
	),
	hooks = list(
		mode = edi_unified_bootstrap_mode,
		capability = function(verb, mode, spec) if (identical(mode, "bayesian")) "bayesian_bootstrap" else "nonparametric_bootstrap",
		supported_values = function(arg, ctx) {
			switch(arg,
				type = edi_unified_bootstrap_type_values(ctx, ctx$mode),
				resample = edi_unified_bootstrap_resample_values(ctx, ctx$mode),
				# DECISION-v1.1.0-TODO-299ac (1): both schemes are design-gated, so read live.
				weights = c(if (isTRUE(ctx$has_cap("nonparametric_bootstrap"))) "multinomial", if (isTRUE(ctx$has_cap("bayesian_bootstrap"))) "bayesian"),
				# v1.1.0-TODO-294 TODO-7: edi_wald()'s values on the studentized types (sandwich types per replicate)
				se = edi_unified_studentized_se_values(ctx, isTRUE(ctx$spec$args$type %in% EDI_UNIFIED_STUDENTIZED_TYPES), ctx$mode),
				scaling = ctx$sch$scaling$values,
				NULL)
		},
		pre_validate = function(inf, spec, verb, support) {
			if (identical(verb, "se") && identical(edi_unified_bootstrap_mode(spec), "m_out_of_n")) {
				edi_unified_refuse(inf, "bootstrap", verb, "m", spec$args$m, "NULL", "m_out_of_n_bootstrap_has_no_se")
			}
			# v1.1.0-TODO-294 TODO-7: an explicit sandwich se this call cannot use, with the registry's reason
			mode = edi_unified_bootstrap_mode(spec)
			# v1.0.7-TODO-289: refused before the refits, which could only end in NA
			offered = support[[paste0("bayesian_bootstrap_", if (identical(verb, "ci")) "ci" else "pval", "_types")]]
			if (identical(mode, "bayesian") && !identical(verb, "se") && is.character(spec$args$type) && length(spec$args$type) == 1L &&
					spec$args$type %in% EDI_BOOTSTRAP_FAMILY_VOCABULARY$t_types && length(offered) && !(spec$args$type %in% offered)) {
				edi_unified_raise(inf, "bootstrap", "bayesian_bootstrap_replicate_standard_error_not_available",
					why = sprintf("edi_bootstrap(weights = \"bayesian\", type = \"%s\") for compute_%s(): the studentized types divide each replicate by its own standard error, and this class's reweighted refit computes only the estimate; use type = \"percentile\"%s, or type = \"studentized\" with the default multinomial weights if the class offers it",
						spec$args$type, verb, paste0(" (or ", paste0("\"", setdiff(offered, "percentile"), "\"", collapse = ", "), ")")),
					label = "a studentized Bayesian bootstrap")
			}
			edi_unified_studentized_refuse_unsupported(inf, spec, verb, support,
				intersect(EDI_UNIFIED_STUDENTIZED_TYPES, unlist(EDI_BOOTSTRAP_FAMILY_VOCABULARY$types[[mode]][c("pval", "ci")])), mode)
		},
		resolve = function(ctx) {
			a = ctx$args; is_auto = ctx$is_auto; verb = ctx$verb; ci = identical(verb, "ci"); private = ctx$private; inf = ctx$inf
			mode = edi_unified_bootstrap_mode(ctx$spec)
			method = switch(mode,
				ordinary = if (identical(verb, "se")) "bootstrap:draws" else if (ci) "bootstrap:ci" else "bootstrap:pval",
				bayesian = if (identical(verb, "se")) "bootstrap:bayesian:draws" else if (ci) "bootstrap:bayesian:ci" else "bootstrap:bayesian:pval",
				m_out_of_n = if (ci) "bootstrap:m_out_of_n:ci" else "bootstrap:m_out_of_n:pval")
			md = function(arg) ctx$method_default(method, arg)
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
			# v1.1.0-TODO-294 TODO-7: "auto" through the edi_wald() resolver once the resampling flip is on
			if (is_auto(a$se)) a$se = if (a$type %in% EDI_UNIFIED_STUDENTIZED_TYPES) edi_unified_studentized_auto_se(ctx, mode) else "not_applicable"
			edi_unified_studentized_refuse_estimand(inf, list(family = "bootstrap", args = a), verb, ctx$estimand)
			# DECISION-v1.1.0-TODO-299g: 25 draws per tail of an interval (50 for BCa / studentized types), else 999
			if (is_auto(a$B)) a$B = edi_default_bootstrap_B(verb, a$type, ctx$call$alpha)
			list(args = a, seed_needed = TRUE, method = method)
		},
		value_predicates = list(list(arg = "resample", values = setdiff(EDI_UNIFIED_RESAMPLE_VALUES, EDI_BOOTSTRAP_FAMILY_VOCABULARY$resample_default),
			requires = "blocking_design_resample"),
			# v1.1.0-TODO-294 TODO-7: the design dependence of the sandwich types, as for edi_wald()
			list(arg = "se", values = EDI_UNIFIED_WALD_CR_SE, requires = "cluster_design"),
			list(arg = "se", values = EDI_UNIFIED_WALD_UNIT_ONLY_SE, requires = "no_cluster_design")),
		# One-sided p-values (plan §4b): the signed types of every scheme; "symmetric" is refused. A class
		# whose own p-value method has no `alternative` is refused when the call dispatches.
		one_sided = function(spec, support) isTRUE(spec$args$type %in% EDI_UNIFIED_BOOTSTRAP_TYPE_ARG$one_sided),
		estimate_type_rule = function(inf, spec, verb, et, info) {
			if (!identical(edi_unified_bootstrap_mode(spec), "ordinary") || identical(verb, "se")) return("other")
			parent = "edi_estimate_type_procedure_unsupported"
			if (isTRUE(info$nests_resampling)) {
				return(edi_estimate_type_condition(inf, c("edi_estimate_type_nested_resampling", parent),
					# DECISION-v1.1.0-TODO-5e
					sprintf("%s: %s is refused under estimate_type = \"%s\": that estimate is itself a resampling estimate.",
						class(inf)[1L], format(spec), et), et, procedure = format(spec)))
			}
			# Phase 4 item R3: the families whose statistic reads the type (vocabulary `families`)
			if (!("bootstrap" %in% info$families)) return("other")
			if (!(spec$args$type %in% EDI_UNIFIED_BOOTSTRAP_TYPE_ARG$reads_estimate_type)) {
				return(edi_estimate_type_condition(inf, parent, sprintf("%s: %s is refused under estimate_type = \"%s\" (only percentile / basic / symmetric read the type).",
					class(inf)[1L], format(spec), et), et, procedure = format(spec)))
			}
			NULL
		},
		old_args = function(ctx) {
			a = ctx$a; add = ctx$add; ex = ctx$ex; verb = ctx$verb
			x = c(ctx$scalar, ctx$ctrl)
			# DECISION-v1.1.0-TODO-299g: the resolved B always (its "auto" is no longer the old method's default)
			x = add(x, "B", a$B, is.numeric(a$B))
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
			# v1.1.0-TODO-294 TODO-7: the resolved se reaches the worker hooks for this call only
			if (!identical(ctx$verb, "se")) return(edi_with_studentized_se(ctx$private, ctx$a$se, function() edi_unified_bootstrap_dispatch_captured(ctx)))
			d = ctx$draws %||% stop("the bootstrap distribution could not be computed")
			fin = d[is.finite(d)]
			list(value = if (length(fin) >= 2L) edi_sd(fin) else NA_real_, diagnostics = list(usable_replicates = length(fin)))
		},
		# The draws of compute_se() (its value is their SD); a p-value or interval returns the draws its
		# own computation recorded (dispatch above). The plan is also what the coordinator's legacy lazy
		# path recomputes from, so it names the same scheme and scaling as the call.
		draws_plan = function(call) {
			a = call$spec$args; sp = list(show_progress = FALSE)
			# v1.1.0-TODO-299 (Phase 3 residue): the draws honour edi_control(reimpute_missing_vals_each_resample = TRUE)
			# like the call itself (compute_se() and resampled_draws() ignored it); edi_unified_call_old() drops it for
			# a method without that formal.
			if (isTRUE(call$control$reimpute_missing_vals_each_resample)) sp$reimpute_missing_vals_each_resample = TRUE
			resample_arg = function(r) if (is.character(r) && !(r %in% c(EDI_BOOTSTRAP_FAMILY_VOCABULARY$resample_default, "not_applicable"))) r
			switch(edi_unified_bootstrap_mode(call$spec),
				ordinary = list("bootstrap:draws", c(list(B = a$B, bootstrap_type = resample_arg(a$resample)), sp)),
				bayesian = list("bootstrap:bayesian:draws", c(list(B = a$B, weighting_unit_type = resample_arg(a$resample)), sp)),
				m_out_of_n = list("bootstrap:m_out_of_n:draws", c(list(B = a$B, m = if (is.numeric(a$m)) a$m,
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
#'   On a fixed blocking design with two blocks, an explicit \code{"bca"}
#'   request returns an unavailable result with a classed warning. Request
#'   \code{type = "percentile"} separately where supported.
#' @param resample \code{"auto"}, \code{"design_default"}, \code{"within_blocks"} or \code{"resample_blocks"}
#'   (1.0.x \code{bootstrap_type}, \code{weighting_unit_type} for \code{weights = "bayesian"}, and
#'   \code{subsampling_type} for \code{edi_subsampling()}); the last two need a blocking design.
#' @param weights \code{"multinomial"} (ordinary bootstrap) or \code{"bayesian"} (Dirichlet weights).
#' @param m \code{NULL} (n-out-of-n), \code{"auto"} or an integer (m-out-of-n bootstrap).
#' @param scaling m-out-of-n / subsampling scaling (\code{"sqrt_n"}, a \code{list(rate_exponent = )} or a function).
#'   Subsampling draws its units without replacement, so its centred draws are also divided by
#'   \eqn{\sqrt{1 - b/n}} (\eqn{n} units in all).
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
			b = edi_schema_arg("count", lower = 1, verbs = c("pval", "ci"),
				# DECISION-v1.1.0-TODO-299ad (c)
				list_hint = paste0("The list-valued selector form of 1.0.x was dropped; select b first, ",
					"b = obj$select_optimal_b_subsampling(...)$b_optimal, then pass edi_subsampling(b = b).")),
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
			type = edi_unified_bootstrap_type_values(ctx, "subsampling"),
			scaling = ctx$sch$scaling$values,
			resample = edi_unified_bootstrap_resample_values(ctx, "subsampling"),
			NULL),
		resolve = function(ctx) {
			a = ctx$args; is_auto = ctx$is_auto; verb = ctx$verb
			method = if (identical(verb, "ci")) "subsampling:ci" else "subsampling:pval"
			if (is_auto(a$b)) a$b = "floor(n_units^0.7)"
			if (is_auto(a$type)) a$type = ctx$method_default(method, "type") %||% ctx$sch$type$by_verb[[verb]]
			# DECISION-v1.1.0-TODO-299g
			if (is_auto(a$B)) a$B = edi_default_bootstrap_B(verb, a$type, ctx$call$alpha)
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
			x = add(x, "B", a$B, is.numeric(a$B)); x = add(x, "b", a$b, ex("b") && is.numeric(a$b))
			x = add(x, "type", a$type, ex("type")); x = add(x, "scaling", a$scaling, !identical(a$scaling, "sqrt_n"))
			edi_unified_bootstrap_scheme_args(ctx, x, "subsampling")
		},
		dispatch = edi_unified_bootstrap_dispatch_captured,
		draws_plan = function(call) {
			a = call$spec$args
			r = a$resample
			list("subsampling:draws", c(list(B = a$B, b = if (is.numeric(a$b)) a$b,
				subsampling_type = if (is.character(r) && !(r %in% c(EDI_BOOTSTRAP_FAMILY_VOCABULARY$resample_default, "not_applicable"))) r,
				scaling = if (!identical(a$scaling, "sqrt_n")) a$scaling), list(show_progress = FALSE),
				if (isTRUE(call$control$reimpute_missing_vals_each_resample)) list(reimpute_missing_vals_each_resample = TRUE)))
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
	edi_unified_run_isolated(self, list(seed = seed), function() do.call(private$compute_subsampling_sensitivity_private, args))
}

# ---- the `se` of the studentized resampling specs (v1.1.0-TODO-294 TODO-7) ------------------------------
#
# edi_bootstrap(type = <studentized>), edi_rand_bootstrap(type = <studentized>) and edi_randomization(statistic =
# "studentized") divide by a standard error. Their `se` takes the edi_wald() vocabulary, checked against the same
# class-support entries (wald_se_types, generated from the robust-SE registry), so a class's sandwich types reach
# these specs in the change that ships them for edi_wald(): nothing here lists a class. The family's dispatch hook
# hands the resolved `se` to the computation for the duration of the call (private$unified_studentized_se, the
# unified plan's per-call settings rule, its section 10; never stored state), and the worker hooks take it as an
# argument: each replicate's SE is the class's sandwich implementation (edi_unified_wald_sandwich_fit(), the C++
# engine hc_meat_cpp()) on that replicate's fit. "class_default" runs the 1.0.x code unchanged (each replicate's
# s_beta_hat_T), so its numbers and its caches are exactly as before; every other value keys its own caches.

# Refs: v1.1.0-TODO-294 TODO-7; DECISION-v1.1.0-TODO-299ar
#' Whether `se = "auto"` on the studentized resampling specs follows the registry's ruled default
#' (se_type_default / cr_type_default through edi_unified_wald_auto_se(), the resolver edi_wald() uses). FALSE keeps
#' 1.0.x's "class_default". On since 2026-12-22 (the unified API's Phase 5 flip 2 for the resampling families,
#' DECISION-v1.1.0-TODO-294ar), after the bootstrap-t calibration cell (`boot_t`) was run with it off and on
#' (R/dev_tests/calibration/studentized_boot_se_auto_calibration.R).
#' @keywords internal
#' @noRd
EDI_UNIFIED_STUDENTIZED_SE_AUTO_FOLLOWS_WALD = TRUE

#' The `se` value a studentized resampling call resolves "auto" to: the edi_wald()
#' resolver's ruled default (the class's own SE when the switch above is off), the same SE a bare edi_wald() call uses. The Bayesian bootstrap keeps
#' the class's own SE (its replicates are weighted refits, which have no sandwich implementation).
#' @keywords internal
#' @noRd
edi_unified_studentized_auto_se = function(ctx, mode = "ordinary") {
	if (!isTRUE(EDI_UNIFIED_STUDENTIZED_SE_AUTO_FOLLOWS_WALD) || identical(mode, "bayesian")) return("class_default")
	edi_unified_wald_auto_se(ctx$inf, ctx$support, ctx$call$estimate_type, ctx$estimand)$se
}

#' The `se` a studentized resampling computation reads while a verb runs on this object: the resolved sandwich
#' type the family dispatch handed it, else "class_default" (outside a verb call, and for the class's own SE).
#' @keywords internal
#' @noRd
edi_studentized_se_type = function(private) {
	se = private$unified_studentized_se
	if (is.character(se) && length(se) == 1L && se %in% EDI_UNIFIED_WALD_SANDWICH_SE) se else "class_default"
}

#' Run `fn` with the call's resolved `se` handed to the studentized computation on `private` (restored on exit,
#' so a nested or later call never sees it). Only the sandwich values are handed over; every other value leaves
#' the 1.0.x path untouched.
#' @keywords internal
#' @noRd
edi_with_studentized_se = function(private, se, fn) {
	prev = private$unified_studentized_se
	private$unified_studentized_se = if (is.character(se) && length(se) == 1L && se %in% EDI_UNIFIED_WALD_SANDWICH_SE) se else NULL
	on.exit(private$unified_studentized_se <- prev, add = TRUE)
	fn()
}

#' Cluster ids of one resampled sample (a bootstrap or bootstrap-randomization draw: rows i_b of the object), for
#' the CR types. Every drawn cluster is its own cluster, also when the same cluster is drawn twice: a KK draw
#' numbers its drawn pairs (m_vec_b, reservoir 0 = singletons); a cluster design's draw lists each drawn cluster's
#' rows contiguously and in ascending order (resample_group_rows_cpp()), so a new cluster starts where the label
#' changes or the row index does not increase. NULL when the object's design has no clusters.
#' @keywords internal
#' @noRd
edi_resampling_draw_cluster_ids = function(inf, draw) {
	if (!is.null(draw$m_vec_b)) {
		m = as.integer(draw$m_vec_b)
		m[is.na(m)] = 0L
		return(compute_cluster_ids_cpp(m))
	}
	parent = edi_unified_wald_cluster_ids(inf)
	if (is.null(parent)) return(NULL)
	i_b = as.integer(draw$i_b)
	lab = parent[i_b]
	k = length(i_b)
	if (k < 1L) return(integer())
	new_cluster = c(TRUE, lab[-1L] != lab[-k] | i_b[-1L] <= i_b[-k])
	cumsum(new_cluster)
}

#' The standard error of `inf`'s current fit under the sandwich type `se`: the class's sandwich implementation
#' (edi_unified_wald_sandwich_fit(), every number from the C++ engine), on the fit compute_estimate() just made.
#' Clears the object's sandwich memo first, since a resampling worker's memo describes its previous replicate, and
#' takes the replicate's cluster ids for a CR type (`cluster_ids`, NULL = the object's own design). NA when the
#' sandwich is unavailable (e.g. a leverage-one unit, a constant response within each arm), as for edi_wald().
#' @keywords internal
#' @noRd
edi_studentized_sandwich_se = function(inf, se, cluster_ids = NULL) {
	priv = inf$.__enclos_env__$private
	priv$cached_values$wald_sandwich = NULL
	priv$cached_values$resampling_cluster_ids = cluster_ids
	on.exit(priv$cached_values$resampling_cluster_ids <- NULL, add = TRUE)
	fit = tryCatch(edi_unified_wald_sandwich_fit(inf, priv, se), error = function(e) list(se = NA_real_))
	s = suppressWarnings(as.numeric(fit$se)[1L])
	if (length(s) != 1L || !is.finite(s) || s <= 0) return(NA_real_)
	if (identical(edi_wald_outcome_arm_status(priv), "no_outcome_variation_within_arms")) return(NA_real_)
	s
}

#' One replicate's standard error for a studentized resampling statistic: the class's own (s_beta_hat_T, 1.0.x)
#' under "class_default", else the named sandwich type on the replicate's fit (edi_studentized_sandwich_se()). The
#' worker hooks call this with the resolved `se` as an argument. A class whose replicate fits cache another SE than its
#' observed fit supplies private$studentized_replicate_own_se(), so numerator and denominator follow one rule.
#' @keywords internal
#' @noRd
edi_studentized_replicate_se = function(inf, se = "class_default", cluster_ids = NULL) {
	if (identical(se, "class_default")) {
		priv = inf$.__enclos_env__$private
		if (is.function(priv$studentized_replicate_own_se)) return(priv$studentized_replicate_own_se())
		return(as.numeric(priv$cached_values$s_beta_hat_T)[1L])
	}
	edi_studentized_sandwich_se(inf, se, cluster_ids)
}

#' The observed-data standard error of a studentized resampling statistic under the call's `se`: NULL under
#' "class_default" (the caller keeps its 1.0.x infer_original_se()), else the sandwich type on the object's fit
#' (memoized with the edi_wald() sandwich of the same type, cached_values$wald_sandwich).
#' @keywords internal
#' @noRd
edi_studentized_observed_se = function(self, private) {
	se = edi_studentized_se_type(private)
	if (identical(se, "class_default")) return(NULL)
	fit = tryCatch({
		# the sandwich describes (and checks itself against) the class's own fit
		self$compute_estimate(estimate_only = FALSE)
		edi_unified_wald_sandwich_fit(self, private, se)
	}, error = function(e) list(se = NA_real_))
	s = suppressWarnings(as.numeric(fit$se)[1L])
	if (length(s) != 1L || !is.finite(s) || s <= 0) return(NA_real_)
	if (identical(edi_wald_outcome_arm_status(private), "no_outcome_variation_within_arms")) return(NA_real_)
	s
}

#' The `se` values a studentized resampling call accepts (edi_bootstrap(), edi_rand_bootstrap(),
#' edi_randomization(statistic = "studentized")), class support from the registry as edi_wald()'s: on a studentized
#' type of a scheme whose replicates have the class's sandwich implementation, every value edi_wald() lists
#' (wald_se_types: the class's own SE, "classical" and the HC / CR types its tier ships, and the jackknife where
#' registered); otherwise (a non-studentized type, which reads no SE; the Bayesian bootstrap, whose replicates are
#' weighted refits) the values without the sandwich types, as before. Never "jackknife": no worker computes a
#' jackknife SE per replicate (it used to be accepted and silently ignored).
#' @keywords internal
#' @noRd
edi_unified_studentized_se_values = function(ctx, studentized, mode = "ordinary") {
	# the jackknife SE has no per-replicate implementation here (refused by edi_unified_studentized_refuse_unsupported())
	sandwich = isTRUE(studentized) && !identical(mode, "bayesian")
	setdiff(edi_unified_studentized_se_types(ctx$support, sandwich = sandwich), "jackknife")
}

#' Refuse an explicit sandwich `se` a studentized resampling call cannot use, before resolution, with the reason:
#' a type the class's registry does not list (its tier note, and whether the type applies but is not shipped yet,
#' as edi_wald() says); any sandwich type on the Bayesian bootstrap; any sandwich type on an explicit
#' non-studentized type (which reads no SE). `type_arg` names the spec's type argument ("type", or "statistic" for
#' edi_randomization()).
#' @keywords internal
#' @noRd
edi_unified_studentized_refuse_unsupported = function(inf, spec, verb, support, studentized_values, mode = "ordinary", type_arg = "type") {
	se = spec$args$se
	if (!(is.character(se) && length(se) == 1L) || se %in% c("auto", "class_default", "not_applicable")) return(invisible(NULL))
	if (se %in% names(EDI_UNIFIED_SE_ALIASES)) se = EDI_UNIFIED_SE_ALIASES[[se]]
	family = spec$family
	label = paste0("this ", EDI_UNIFIED_FAMILY_SCHEMA[[family]]$label %||% family, " procedure")
	ctor = EDI_UNIFIED_FAMILY_SCHEMA[[family]]$constructor
	# the validator lets se = "jackknife" past its class-support check (edi_wald() turns it into a spec), so refuse it
	# here: no worker computes a delete-one jackknife SE for every replicate
	if (identical(se, "jackknife")) {
		edi_unified_raise(inf, family, paste0(family, "_jackknife_se_not_supported"),
			why = sprintf("%s(se = \"jackknife\") for compute_%s(): a studentized resampling statistic would need a delete-one jackknife (n refits) inside every replicate, which EDI does not compute; use se = \"class_default\" (or \"auto\") or a sandwich type the class lists, or edi_wald(se = \"jackknife\") for the jackknife Wald procedure",
				ctor, verb),
			label = label)
	}
	sv = support$wald_se_types %||% "class_default"
	if (!(se %in% sv)) {
		e = edi_unified_robust_se_entry(inf)
		pending = !is.null(e) && se %in% c(e$hc_types_applicable, e$cr_types_applicable,
			ifelse(e$cr_types_applicable %in% names(EDI_UNIFIED_SE_ALIASES), EDI_UNIFIED_SE_ALIASES[e$cr_types_applicable], e$cr_types_applicable))
		note = if (!is.null(e) && is.character(e$hc_note) && !is.na(e$hc_note)) e$hc_note else NULL
		edi_unified_raise(inf, family, paste0(family, "_se_not_supported"),
			why = paste0(sprintf("%s(se = \"%s\") for compute_%s(); the class registry lists %s (the values edi_wald() accepts)", ctor, se, verb,
				paste0("\"", sv, "\"", collapse = ", ")),
				# v1.1.0-TODO-294 (its robust-SE tier)
				if (pending) ". The type applies to this class, but EDI has not shipped it yet (planned for EDI v1.1.0; see the EDI roadmap on GitHub)",
				if (!is.null(note)) paste0(". Registry note: ", sub("\\.$", "", note))),
			label = label)
	}
	if (identical(mode, "bayesian")) {
		edi_unified_raise(inf, family, "bayesian_bootstrap_sandwich_se_not_supported",
			why = sprintf("%s(weights = \"bayesian\", se = \"%s\") for compute_%s(): a Bayesian-bootstrap replicate is a weighted refit, and the sandwich SE types are implemented for the unweighted fit only, so the studentized Bayesian bootstrap uses the class's own SE (se = \"class_default\" or \"auto\"); the ordinary bootstrap (weights = \"multinomial\") takes se = \"%s\"",
				ctor, se, verb, se),
			label = label)
	}
	tv = spec$args[[type_arg]]
	if (is.character(tv) && length(tv) == 1L && !identical(tv, "auto") && !(tv %in% studentized_values)) {
		edi_unified_raise(inf, family, paste0(family, "_se_not_applicable_to_type"),
			why = sprintf("%s(%s = \"%s\", se = \"%s\") for compute_%s(): `se` is the standard error a studentized statistic divides by, and %s = \"%s\" divides by none; %s",
				ctor, type_arg, tv, se, verb, type_arg, tv,
				if (length(studentized_values)) sprintf("use %s = %s with se = \"%s\", or leave se = \"auto\"", type_arg,
					paste0("\"", studentized_values, "\"", collapse = " / "), se) else "this scheme has no studentized type, so leave se = \"auto\""),
			label = label)
	}
	invisible(NULL)
}

#' Refuse a sandwich `se` on a studentized resampling call under an estimand whose sandwich the class does not
#' compute (the rule edi_wald() applies, edi_unified_wald_sandwich_estimand_rule()), after resolution.
#' @keywords internal
#' @noRd
edi_unified_studentized_refuse_estimand = function(inf, spec, verb, estimand) {
	se = spec$args$se
	if (!(is.character(se) && length(se) == 1L && se %in% EDI_UNIFIED_WALD_SANDWICH_SE)) return(invisible(NULL))
	if (!is.na(edi_unified_wald_sandwich_estimand_rule(inf, estimand))) return(invisible(NULL))
	family = spec$family
	edi_unified_raise(inf, family, paste0(family, "_se_not_supported_for_estimand"),
		why = sprintf("%s(se = \"%s\") for compute_%s() with estimand = \"%s\": %s's sandwich SE types are the SE of the fitted treatment coefficient, not of the per-call \"%s\" estimand; use se = \"class_default\" (or \"auto\") for this estimand",
			EDI_UNIFIED_FAMILY_SCHEMA[[family]]$constructor, se, verb, estimand, class(inf)[1L], estimand),
		label = paste0("this ", EDI_UNIFIED_FAMILY_SCHEMA[[family]]$label %||% family, " procedure"))
}
