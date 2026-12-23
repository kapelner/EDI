#!/usr/bin/env Rscript

`%||%` = function(x, y) if (is.null(x)) y else x

script_path = sub("^--file=", "", grep("^--file=", commandArgs(FALSE), value = TRUE)[1] %||% "dev_tests/generate_public_argument_combinations.R")
repo_root = normalizePath(file.path(dirname(script_path), ".."), mustWork = FALSE)
if (!dir.exists(file.path(repo_root, "EDI"))) {
	repo_root = normalizePath(getwd(), mustWork = TRUE)
}

source(file.path(repo_root, "dev_tests", "public_argument_combination_constraints.R"))
source(file.path(repo_root, "dev_tests", "public_argument_combination_fixtures.R"))

generator_tier_rank = c(smoke = 1L, ci = 2L, nightly = 3L, release = 4L)

registry_path = file.path(repo_root, "dev_tests", "public_argument_contract_registry.rds")
cases_path = file.path(repo_root, "dev_tests", "public_argument_combination_cases.csv")
rejected_path = file.path(repo_root, "dev_tests", "public_argument_combination_rejected_candidates.csv")
coverage_path = file.path(repo_root, "dev_tests", "public_argument_combination_coverage.csv")

# Inference targets are verb x procedure family entries (unified_verb_entries() below), keyed
# "<class>::<verb>:<family>"; their `target` column stays "<class>::<verb>" (the public method).
default_smoke_target_filter = paste(
	"^InferenceAllSimpleAverageDiff::compute_ci:bootstrap$",
	"^InferenceAllSimpleAverageDiff::compute_pval:randomization$",
	"^DesignFixedBernoulli::add_all_subject_responses$",
	sep = "|"
)

default_smoke_fixture_ids = c(
	"fixed_bernoulli_continuous_smoke",
	"fixed_bernoulli_survival_censored_smoke"
)

read_registry = function(path = registry_path) {
	if (!file.exists(path)) {
		stop("Missing dev_tests/public_argument_contract_registry.rds. Run Phase 2 first.", call. = FALSE)
	}
	readRDS(path)
}

# ---------------------------------------------------------------------------------------------
# v1.1.0-TODO-299 Phase 4 (DECISION-v1.1.0-TODO-299w (a)): the unified verbs. The per-procedure methods
# (compute_bootstrap_confidence_interval(), compute_rand_two_sided_pval(), ...) are gone; a public
# inference call is now a verb with a procedure spec, e.g.
#   inf$compute_ci(alpha = 0.05, procedure = EDI::edi_bootstrap(B = 5L, type = 'bca'))
# The registry holds the argument domains of the verbs, the procedure specs and edi_control() as
# class-less entries ("compute_ci::compute_ci", "edi_bootstrap::edi_bootstrap", "edi_control::edi_control",
# built from the family schema by extract_unified_api_schema_contracts.R), never per class. This section
# crosses them into one entry per (inference class, verb, procedure family):
#   - the classes are those declared in the class-support table (EDI_UNIFIED_CLASS_SUPPORT) and exported;
#   - the families are those of the family schema (EDI_UNIFIED_FAMILY_SCHEMA), each with the spec arguments
#     the schema applies to that verb;
#   - the domains are the verb's arguments (bare names), the spec's ("procedure.<arg>") and, for a
#     resampling family, a few edi_control() arguments ("control.<arg>").
# case_candidate() folds the prefixed domains back into one `procedure = EDI::edi_<family>(...)` and one
# `control = EDI::edi_control(...)` argument, and asks the package's own validator (edi_validate_call(),
# the check every verb call runs first) whether the class takes that call on the fixture: a call it
# refuses is "unsupported", as a method a class did not have was before.
# ---------------------------------------------------------------------------------------------

unified_verb_methods = high_priority_fixture_methods

# edi_jackknife() is a standard-error spec (edi_wald(se = edi_jackknife())), never the procedure of
# compute_ci() / compute_pval(); it is reached through edi_wald()'s `se` domain.
unified_non_procedure_families = "jackknife"

# The edi_control() arguments a resampling family's cases vary (the 1.0.x resampling methods took them as
# formals); the rest of edi_control() keeps its defaults.
unified_control_args = c("min_number_usable_samples", "na.rm", "show_progress")
unified_resampling_count_args = c("B", "r", "b")

# The validator's refusals: the conditions inf$get_supported_values() treats as "not offered".
unified_refusal_classes = c("edi_unsupported_procedure", "edi_invalid_argument", "edi_estimand_not_supported",
	"edi_estimate_type_procedure_unsupported", "edi_estimate_type_not_supported")

edi_internal = function(name) {
	load_edi_for_fixtures()
	get(name, envir = asNamespace("EDI"))
}

unified_procedure_families = function() {
	setdiff(sort(ls(edi_internal("EDI_UNIFIED_FAMILY_SCHEMA"))), unified_non_procedure_families)
}

unified_inference_classes = function() {
	support = edi_internal("EDI_UNIFIED_CLASS_SUPPORT")
	declared = if (is.environment(support)) ls(support) else names(support)
	sort(intersect(declared, getNamespaceExports("EDI")))
}

is_unified_verb_entry = function(entry) !is.null(entry$unified_family)

unified_component_entry = function(registry, name) {
	entry = registry[[paste(name, name, sep = "::")]]
	if (is.null(entry)) {
		stop("Registry has no entry for ", name, ": rerun extract_unified_api_schema_contracts.R and public_argument_contract_registry.R.", call. = FALSE)
	}
	entry
}

prefixed_domains = function(domains, prefix) {
	if (!length(domains)) return(list())
	stats::setNames(domains, paste0(prefix, names(domains)))
}

unified_verb_invariants = function(verb) {
	switch(verb,
		compute_ci = c("no_unexpected_error", "ci_length_2", "ci_ordered"),
		compute_pval = c("no_unexpected_error", "pval_in_0_1"),
		"no_unexpected_error"
	)
}

real_labels = function(x) {
	x = as.character(x %||% character())
	x[!is.na(x) & nzchar(x) & !x %in% c("none", "no_extra_combination_constraints")]
}

unified_verb_entry = function(class_name, verb, family, registry, family_schema) {
	verb_entry = unified_component_entry(registry, verb)
	spec_entry = unified_component_entry(registry, paste0("edi_", family))
	control_entry = unified_component_entry(registry, "edi_control")
	short_verb = sub("^compute_", "", verb)
	schema_args = get(family, envir = family_schema)$args
	spec_args = names(schema_args)[vapply(schema_args, function(a) short_verb %in% (a$verbs %||% short_verb), logical(1))]
	spec_args = intersect(spec_args, names(spec_entry$domains))
	resampling = any(spec_args %in% unified_resampling_count_args)
	control_args = if (resampling) intersect(unified_control_args, names(control_entry$domains)) else character()
	components = list(verb_entry, spec_entry, if (resampling) control_entry)
	components = components[!vapply(components, is.null, logical(1))]
	constraints = unique(real_labels(unlist(lapply(components, function(e) e$constraints))))
	slow = sort(unique(real_labels(unlist(lapply(components, function(e) e$slow_path_labels)))))
	domains = c(verb_entry$domains, prefixed_domains(spec_entry$domains[spec_args], "procedure."),
		prefixed_domains(control_entry$domains[control_args], "control."))
	tiers = sort(unique(unlist(lapply(domains, function(d) d$tier))))
	list(
		target = paste(class_name, verb, sep = "::"),
		api_name = class_name,
		api_kind = "r6_public_method",
		class_name = class_name,
		method_name = verb,
		unified_family = family,
		unified_constructor = paste0("edi_", family),
		domains = domains,
		constraints = if (length(constraints)) constraints else "no_extra_combination_constraints",
		invariants = unified_verb_invariants(verb),
		tier_metadata = list(available_tiers = tiers, min_tier = if ("smoke" %in% tiers) "smoke" else tiers[1L]),
		optional_dependencies = "none",
		slow_path_labels = if (length(slow)) slow else "none",
		unsupported_contexts = "none",
		source_contract_count = sum(vapply(domains, nrow, integer(1))),
		source_contract_lines = c(paste0("unified_schema:", verb), paste0("unified_schema:edi_", family),
			if (resampling) "unified_schema:edi_control")
	)
}

# Named "<class>::<verb>:<family>"; generate_public_argument_combinations() filters on these names.
unified_verb_entries = function(registry, class_names = unified_inference_classes(), verbs = unified_verb_methods, families = unified_procedure_families()) {
	family_schema = edi_internal("EDI_UNIFIED_FAMILY_SCHEMA")
	out = list()
	for (class_name in class_names) for (verb in verbs) for (family in families) {
		out[[paste0(class_name, "::", verb, ":", family)]] = unified_verb_entry(class_name, verb, family, registry, family_schema)
	}
	out
}

# The class-less schema entries only feed unified_verb_entries(); they are not called on their own.
expand_registry_for_generation = function(registry) {
	schema_only = vapply(registry, function(entry) identical(entry$api_kind %||% "", "unified_schema"), logical(1))
	if (!any(schema_only)) return(registry)
	c(registry[!schema_only], unified_verb_entries(registry))
}

# Folds the "procedure.<arg>" / "control.<arg>" expressions into one spec constructor call each. A spec
# argument at its schema default is left out (the spec resolves it, as a user's call would); the verb's own
# arguments keep their explicit defaults, as every registry target's do. Returns the call's argument
# expressions, labels, and the bare-named argument values the constraint layer reads (B, type,
# show_progress, min_number_usable_samples, ...).
unified_verb_call = function(entry, exprs, labels, fixture) {
	nms = names(exprs)
	is_spec = startsWith(nms, "procedure.")
	is_control = startsWith(nms, "control.")
	keep = labels != "default" & !grepl("^<fixture", exprs)
	fold = function(sel, prefix, constructor) {
		parts = exprs[sel & keep]
		inner = if (length(parts)) paste(paste0(sub(prefix, "", names(parts)), "=", parts), collapse = ",") else ""
		sprintf("EDI::%s(%s)", constructor, inner)
	}
	out_exprs = exprs[!is_spec & !is_control]
	out_exprs = out_exprs[order(names(out_exprs))]
	out_exprs[["procedure"]] = fold(is_spec, "^procedure\\.", entry$unified_constructor)
	if (any(is_control & keep)) out_exprs[["control"]] = fold(is_control, "^control\\.", "edi_control")
	out_labels = labels[!is_spec & !is_control]
	out_labels = c(out_labels[order(names(out_labels))], procedure = entry$unified_constructor, labels[is_spec | is_control])
	constraint_args = lapply(exprs, eval_value_expr, fixture = fixture)
	names(constraint_args) = sub("^(procedure|control)\\.", "", nms)
	# A resampling count left at "auto" is the class's default size (hundreds of draws): the slow-path
	# constraint treats it as large, as it treated the 1.0.x formal default B = 501.
	for (nm in intersect(unified_resampling_count_args, names(constraint_args))) {
		if (identical(constraint_args[[nm]], "auto")) constraint_args[[nm]] = Inf
	}
	list(exprs = out_exprs, labels = out_labels, constraint_args = constraint_args)
}

# One receiver per (class, fixture), built as the runner builds it (construct_r6_receiver()).
unified_receiver_cache = new.env(parent = emptyenv())

unified_receiver = function(class_name, fixture) {
	key = paste(class_name, fixture$fixture_id, sep = "\r")
	if (!exists(key, envir = unified_receiver_cache, inherits = FALSE)) {
		constructor = tryCatch(getExportedValue("EDI", class_name), error = function(e) NULL)
		obj = if (is.null(constructor)) NULL else tryCatch(constructor$new(des_obj = fixture$design), error = function(e) NULL)
		if (is.null(obj) && !is.null(constructor)) obj = tryCatch(constructor$new(fixture$design), error = function(e) NULL)
		assign(key, obj, envir = unified_receiver_cache)
	}
	get(key, envir = unified_receiver_cache, inherits = FALSE)
}

# The documented size rule of an m-out-of-n bootstrap (edi_bootstrap(m = )) and of subsampling
# (edi_subsampling(b = )): max(5, p_eff + 2) <= size <= floor(n_units / 2) (?InferenceAllSimpleAverageDiff,
# resolve_resampling_size()). The schema only knows size >= 1 and edi_validate_call() does not check the
# data, so a size outside the rule is "unsupported" on this fixture (on the n = 8 fixtures every explicit
# size is); p_eff is approximated by the fixture's covariate count.
unified_size_refusal = function(constraint_args, fixture) {
	meta = fixture$metadata
	n_units = as_numberish(meta$n_exchangeable_units %||% meta$n)
	if (is.na(n_units)) return("")
	lo = max(5, as_numberish(meta$p %||% 0) + 2)
	hi = floor(n_units / 2)
	for (nm in intersect(c("m", "b"), names(constraint_args))) {
		size = as_numberish(constraint_args[[nm]])
		if (!is.na(size) && is.finite(size) && (size < lo || size > hi)) {
			return(sprintf("%s = %s is outside the documented size rule %s <= %s <= %s for this fixture", nm, size, lo, nm, hi))
		}
	}
	""
}

# "" when the class takes the call on this fixture, else why not. Validation only (nothing is fitted or
# drawn): a family with a seed gets seed = 1L, as inf$get_supported_values() does. An error that is not a
# refusal is left to the runner, which records it as the case's outcome.
unified_validator_refusal = function(entry, fixture, call_exprs) {
	inf = unified_receiver(entry$class_name, fixture)
	if (is.null(inf)) return(paste("Cannot construct receiver for", entry$class_name, "on", fixture$fixture_id))
	family_args = names(get(entry$unified_family, envir = edi_internal("EDI_UNIFIED_FAMILY_SCHEMA"))$args)
	proc = call_exprs[["procedure"]]
	if ("seed" %in% family_args && !grepl("(\\(|,)seed=", proc)) {
		proc = sub("\\)$", if (grepl("\\(\\)$", proc)) "seed=1L)" else ",seed=1L)", proc)
	}
	call_exprs[["procedure"]] = proc
	args = tryCatch(lapply(call_exprs, eval_value_expr, fixture = fixture), error = function(e) e)
	if (inherits(args, "error")) return("")
	validate = edi_internal("edi_validate_call")
	refused = tryCatch({
		validate(sub("^compute_", "", entry$method_name), inf, args)
		""
	}, error = function(e) {
		if (any(class(e) %in% unified_refusal_classes)) paste("validator refuses:", conditionMessage(e)) else ""
	})
	if (nzchar(refused)) return(refused)
	unified_nonzero_delta_refusal(entry, inf, args)
}

# Procedure names EDI_INFERENCE_NONZERO_DELTA_UNSUPPORTED uses for each unified family that can test a shifted null.
unified_nonzero_delta_procedures = list(randomization = "randomization_test")

# A nonzero `delta` some procedures refuse at compute time (e.g. randomization inference on a 0/1 response,
# v1.0.6-TODO-42), which edi_validate_call() does not check. Asks EDI's own edi_stop_nonzero_delta_unsupported(),
# so the rule stays in the registry (nightly run 48999941803 counted those refusals as unexpected errors).
unified_nonzero_delta_refusal = function(entry, inf, args) {
	procedure = unified_nonzero_delta_procedures[[entry$unified_family %||% ""]]
	if (is.null(procedure) || is.null(args[["delta"]])) return("")
	tryCatch({
		edi_internal("edi_stop_nonzero_delta_unsupported")(inf, procedure, args[["delta"]])
		""
	}, error = function(e) {
		if (any(class(e) %in% unified_refusal_classes)) paste("refused at a nonzero delta:", conditionMessage(e)) else ""
	})
}

tier_allows = function(value_tier, requested_tier) {
	value_rank = generator_tier_rank[[value_tier]]
	request_rank = generator_tier_rank[[requested_tier]]
	!is.null(value_rank) && !is.null(request_rank) && !is.na(value_rank) && !is.na(request_rank) && value_rank <= request_rank
}

target_response_family = function(entry) {
	txt = paste(entry$target %||% "", entry$class_name %||% "", entry$api_name %||% "", sep = " ")
	if (grepl("Survival|surv", txt, ignore.case = TRUE)) return("survival")
	if (grepl("Ordinal|ordinal", txt, ignore.case = TRUE)) return("ordinal")
	if (grepl("Count|count|Poisson|NegBin|Hurdle", txt, ignore.case = TRUE)) return("count")
	if (grepl("Prop|proportion|Beta", txt, ignore.case = TRUE)) return("proportion")
	if (grepl("Incid|incidence|Logit|Probit|Binomial|Risk", txt, ignore.case = TRUE)) return("incidence")
	if (grepl("Contin|continuous|Robust|Quantile|Mean", txt, ignore.case = TRUE)) return("continuous")
	NA_character_
}

target_design_type = function(entry) {
	txt = paste(entry$target %||% "", entry$class_name %||% "", entry$api_name %||% "", sep = " ")
	if (grepl("BlockedCluster|blocked_cluster", txt, ignore.case = TRUE)) return("blocked_cluster")
	if (grepl("Cluster", txt, ignore.case = TRUE)) return("clustered")
	if (grepl("Blocking|Blocks|CMH|Robins", txt, ignore.case = TRUE)) return("stratified")
	if (grepl("BinaryMatch|Matching", txt, ignore.case = TRUE)) return("matched")
	if (grepl("Greedy|Optimal|AOptimal", txt, ignore.case = TRUE)) return("search")
	if (grepl("SeqOneByOne|KK14|KK21|Efron|Atkinson", txt, ignore.case = TRUE)) return("sequential")
	if (grepl("Factorial", txt, ignore.case = TRUE)) return("factorial")
	if (grepl("Fixed", txt, ignore.case = TRUE)) return("fixed")
	NA_character_
}

is_high_priority_target = function(entry) {
	method = entry$method_name %||% ""
	method %in% high_priority_fixture_methods ||
		grepl("bootstrap|bayesian_bootstrap|rand|asymp", method, ignore.case = TRUE)
}

has_extra_constraints = function(entry) {
	constraints = entry$constraints %||% character()
	any(nzchar(constraints) & constraints != "no_extra_combination_constraints")
}

compatible_fixtures = function(entry, fixtures) {
	family = target_response_family(entry)
	design_type = target_design_type(entry)
	design_method = identical(entry$api_kind, "r6_public_method") &&
		public_argument_design_class(entry$class_name %||% "")
	if (design_method) {
		fixtures = fixtures[vapply(fixtures, function(fixture) {
			identical(fixture$metadata$class_name, entry$class_name)
		}, logical(1))]
	} else {
		fixtures = fixtures[!startsWith(names(fixtures), "design_receiver__")]
	}
	hits = fixtures
	if (!is.na(family)) {
		hits = hits[vapply(hits, function(fixture) identical(fixture$metadata$response_type, family), logical(1))]
	}
	if (!is.na(design_type)) {
		design_hits = hits[vapply(hits, function(fixture) identical(fixture$metadata$design_type, design_type), logical(1))]
		if (length(design_hits)) hits = design_hits
	}
	if (!length(hits)) {
		if (design_method) return(fixtures[seq_len(min(1L, length(fixtures)))])
		fallback = fixtures[vapply(fixtures, function(fixture) identical(fixture$metadata$fixture_id, "fixed_bernoulli_continuous_smoke"), logical(1))]
		if (length(fallback)) return(fallback)
		return(fixtures[seq_len(min(1L, length(fixtures)))])
	}
	hits[seq_len(min(2L, length(hits)))]
}

domain_values = function(domain, tier, include_any_if_empty = TRUE) {
	if (!nrow(domain)) return(domain)
	allowed = domain[vapply(domain$tier, tier_allows, logical(1), requested_tier = tier), , drop = FALSE]
	if (!nrow(allowed) && isTRUE(include_any_if_empty)) {
		allowed = domain[1L, , drop = FALSE]
	}
	row.names(allowed) = NULL
	allowed
}

default_domain_row = function(domain, tier) {
	if (!nrow(domain)) return(domain)
	default = domain[domain$label == "default", , drop = FALSE]
	if (nrow(default)) return(default[1L, , drop = FALSE])
	allowed = domain_values(domain, tier)
	allowed[1L, , drop = FALSE]
}

non_default_domain_rows = function(domain, tier, max_values = 3L) {
	rows = domain_values(domain, tier, include_any_if_empty = FALSE)
	rows = rows[rows$label != "default", , drop = FALSE]
	if (!nrow(rows)) return(rows)
	rows[seq_len(min(max_values, nrow(rows))), , drop = FALSE]
}

fixture_arg_expr = function(arg, value_expr) {
	if (arg %in% c("X_all", "X", "data", "newdata")) return("<fixture:data.frame>")
	if (arg %in% c("ys", "y")) return("<fixture:response>")
	if (arg %in% c("deads", "dead")) return("<fixture:dead>")
	if (arg == "y_Ls") return("<fixture:response_y_L>")
	if (arg == "y_Rs") return("<fixture:response_y_R>")
	if (arg %in% c("w", "w_precomputed")) return("<fixture:w>")
	if (arg %in% c("m", "m_vec")) return("<fixture:m>")
	# DesignFixedFactorial's factor-level list, not the covariates (<fixture:list>): the class accepts only
	# levels whose product is 2.
	if (arg == "factors") return("<fixture:factors>")
	value_expr
}

eval_value_expr = function(value_expr, fixture) {
	value_expr = trimws(as.character(value_expr))
	if (!nzchar(value_expr)) return(NULL)
	if (value_expr == "NULL") return(NULL)
	if (grepl("^<fixture:", value_expr)) {
		kind = sub("^<fixture:([^>]+)>$", "\\1", value_expr)
		if (kind == "data.frame") return(fixture$data)
		if (kind == "first_row") return(fixture$data[1L, , drop = FALSE])
		if (kind == "matrix") return(as.matrix(fixture$data))
		if (kind == "list") return(as.list(fixture$data))
		if (kind == "factors") return(list(treatment = 2))
		if (kind == "string") return(fixture$fixture_id)
		if (kind == "response") return(ifelse(fixture$dead == 1, fixture$response, NA_real_))
		if (kind == "response_transform") return(function(y_original) y_original)
		if (kind == "first_exact_response") return(fixture$response[which(fixture$dead == 1)[1L]])
		if (kind == "response_y_L") return(ifelse(fixture$dead == 1, NA_real_, fixture$response))
		if (kind == "response_y_R") return(ifelse(fixture$dead == 1, NA_real_, Inf))
		if (kind == "dead") return(fixture$dead)
		if (kind == "w") return(fixture$w)
		if (kind == "m") {
			if (inherits(fixture$design, "DesignFixedBlockedCluster")) {
				# The getter caches the block IDs, so read them on a copy.
				return(fixture$design$clone(deep = TRUE)$get_block_ids())
			}
			return(rep(seq_len(ceiling(fixture$metadata$n / 2L)), each = 2L)[seq_len(fixture$metadata$n)])
		}
		if (kind == "no_censoring") return(!fixture$metadata$has_censoring)
		if (startsWith(kind, "custom_stat_")) return(custom_statistic_value(sub("^custom_stat_", "", kind)))
		return(fixture)
	}
	if (grepl("^~", value_expr)) return(stats::as.formula(value_expr))
	tryCatch(eval(parse(text = value_expr), envir = baseenv()), error = function(e) value_expr)
}

signature_from_exprs = function(exprs) {
	if (!length(exprs)) return("<default>")
	paste(paste(names(exprs), exprs, sep = "="), collapse = ";")
}

stable_checksum = function(x) {
	ints = utf8ToInt(enc2utf8(x))
	if (!length(ints)) return("00000000")
	acc = 0
	for (i in seq_along(ints)) {
		acc = (acc * 33 + ints[i]) %% 4294967291
	}
	sprintf("%08x", as.integer(acc %% 2147483647))
}

case_id_for = function(entry, fixture_id, coverage_kind, signature) {
	prefix = gsub("[^A-Za-z0-9]+", "_", paste(entry$target, fixture_id, coverage_kind, sep = "__"))
	prefix = gsub("_+", "_", prefix)
	prefix = substr(prefix, 1L, 120L)
	paste(prefix, stable_checksum(signature), sep = "_")
}

case_candidate = function(entry, fixture, tier, coverage_kind, value_rows_by_arg) {
	exprs = vapply(value_rows_by_arg, function(row) row$value_expr[1L], character(1))
	exprs = mapply(fixture_arg_expr, names(exprs), exprs, USE.NAMES = TRUE)
	if (identical(entry$method_name, "add_one_subject") && "x_new" %in% names(exprs)) {
		exprs[["x_new"]] = "<fixture:first_row>"
	}
	if (identical(entry$method_name, "add_one_subject_response") && "y" %in% names(exprs)) {
		exprs[["y"]] = "<fixture:first_exact_response>"
		exprs = exprs[!names(exprs) %in% c("y_L", "y_R")]
	}
	labels = vapply(value_rows_by_arg, function(row) row$label[1L], character(1))
	if (is_unified_verb_entry(entry)) {
		call = unified_verb_call(entry, exprs, labels, fixture)
		exprs = call$exprs
		labels = call$labels
		constraint = constraint_context_result(args = call$constraint_args, fixture = fixture$metadata, tier = tier, registry_entry = entry)
		if (identical(constraint$status, "valid")) {
			refusal = unified_size_refusal(call$constraint_args, fixture)
			if (!nzchar(refusal)) refusal = unified_validator_refusal(entry, fixture, exprs)
			if (nzchar(refusal)) {
				constraint = list(status = "unsupported", reason = refusal,
					results = data.frame(source = "edi_validate_call", status = "unsupported", stringsAsFactors = FALSE))
			}
		}
	} else {
		args = lapply(exprs, eval_value_expr, fixture = fixture)
		names(args) = names(exprs)
		if (public_argument_design_constructor(entry)) args = design_constructor_inputs(entry$class_name, fixture, args)
		constraint = constraint_context_result(args = args, fixture = fixture$metadata, tier = tier, registry_entry = entry)
	}
	signature = signature_from_exprs(exprs)
	data.frame(
		case_id = case_id_for(entry, fixture$fixture_id, coverage_kind, signature),
		api_kind = entry$api_kind %||% "",
		class_name = entry$class_name %||% "",
		function_name = if (nzchar(entry$method_name %||% "")) "" else entry$api_name %||% "",
		method_name = entry$method_name %||% "",
		fixture_id = fixture$fixture_id,
		tier = tier,
		argument_signature = signature,
		argument_labels = signature_from_exprs(labels),
		argument_coverage_kind = coverage_kind,
		source_contracts = paste(entry$source_contract_lines %||% character(), collapse = ";"),
		constraint_status = constraint$status,
		constraint_reason = constraint$reason,
		constraint_sources = paste(unique(constraint$results$source[constraint$results$status != "valid"]), collapse = ";"),
		target = entry$target %||% "",
		invariants = paste(entry$invariants %||% character(), collapse = ";"),
		stringsAsFactors = FALSE
	)
}

default_case_values = function(entry, tier) {
	rows = lapply(entry$domains, default_domain_row, tier = tier)
	names(rows) = names(entry$domains)
	rows
}

one_nondefault_candidates = function(entry, tier) {
	defaults = default_case_values(entry, tier)
	out = list()
	for (arg in names(entry$domains)) {
		rows = non_default_domain_rows(entry$domains[[arg]], tier, max_values = 1L)
		if (!nrow(rows)) next
		vals = defaults
		vals[[arg]] = rows[1L, , drop = FALSE]
		out[[length(out) + 1L]] = vals
	}
	out
}

pairwise_candidates = function(entry, tier, max_values_per_arg = 3L, max_candidates = 24L) {
	if (length(entry$domains) < 2L) return(list())
	defaults = default_case_values(entry, tier)
	values = lapply(entry$domains, non_default_domain_rows, tier = tier, max_values = max_values_per_arg)
	values = values[vapply(values, nrow, integer(1)) > 0L]
	if (length(values) < 2L) return(list())
	out = list()
	arg_pairs = utils::combn(names(values), 2L, simplify = FALSE)
	for (pair in arg_pairs) {
		left = values[[pair[1L]]]
		right = values[[pair[2L]]]
		grid = expand.grid(i = seq_len(nrow(left)), j = seq_len(nrow(right)))
		for (k in seq_len(nrow(grid))) {
			vals = defaults
			vals[[pair[1L]]] = left[grid$i[k], , drop = FALSE]
			vals[[pair[2L]]] = right[grid$j[k], , drop = FALSE]
			out[[length(out) + 1L]] = vals
			if (length(out) >= max_candidates) return(out)
		}
	}
	out
}

targeted_three_way_candidates = function(entry, tier) {
	high_risk_sets = list(
		c("type", "B", "min_number_usable_samples"),
		c("type", "B", "show_progress"),
		c("model_formula", "transform_responses", "type"),
		c("strata_cols", "cluster_col", "B"),
		# The same resampling triples on a verb entry (spec and edi_control() arguments, unified_verb_entry()).
		c("procedure.type", "procedure.B", "control.min_number_usable_samples"),
		c("procedure.type", "procedure.B", "control.show_progress")
	)
	defaults = default_case_values(entry, tier)
	out = list()
	for (arg_set in high_risk_sets) {
		if (!all(arg_set %in% names(entry$domains))) next
		vals = defaults
		for (arg in arg_set) {
			rows = non_default_domain_rows(entry$domains[[arg]], tier, max_values = 1L)
			if (nrow(rows)) vals[[arg]] = rows[1L, , drop = FALSE]
		}
		out[[length(out) + 1L]] = vals
	}
	out
}

tiny_exhaustive_candidates = function(entry, tier, max_cases = 16L) {
	if (length(entry$domains) == 0L || length(entry$domains) > 3L) return(list())
	values = lapply(entry$domains, domain_values, tier = tier, include_any_if_empty = FALSE)
	if (any(vapply(values, nrow, integer(1)) == 0L)) return(list())
	total = prod(vapply(values, nrow, integer(1)))
	if (total > max_cases) return(list())
	grid = expand.grid(lapply(values, function(x) seq_len(nrow(x))))
	out = vector("list", nrow(grid))
	for (i in seq_len(nrow(grid))) {
		vals = Map(function(domain, idx) domain[idx, , drop = FALSE], values, grid[i, ])
		names(vals) = names(values)
		out[[i]] = vals
	}
	out
}

dedupe_cases = function(cases) {
	if (!nrow(cases)) return(cases)
	keys = paste(cases$case_id, cases$argument_coverage_kind, sep = "\r")
	cases[!duplicated(keys), , drop = FALSE]
}

generate_cases_for_entry = function(entry, fixtures, tier) {
	fixtures = compatible_fixtures(entry, fixtures)
	rows = list()
	expand_combinations = has_extra_constraints(entry) || is_high_priority_target(entry)
	for (fixture in fixtures) {
		default_row = case_candidate(entry, fixture, tier, "default", default_case_values(entry, tier))
		if (public_argument_design_constructor(entry) && default_row$constraint_status != "valid") {
			rows[[length(rows) + 1L]] = case_candidate(entry, fixture, tier, "fixture_constructor", list())
		}
		# A procedure family the class refuses outright on this fixture (its default spec is refused, e.g.
		# edi_exact() on a regression class) keeps only the default row, marked "unsupported".
		family_refusal = if (is_unified_verb_entry(entry)) {
			unified_validator_refusal(entry, fixture, list(procedure = sprintf("EDI::%s()", entry$unified_constructor)))
		} else ""
		if (nzchar(family_refusal)) {
			default_row$constraint_status = "unsupported"
			default_row$constraint_reason = family_refusal
			default_row$constraint_sources = "edi_validate_call"
			rows[[length(rows) + 1L]] = default_row
			next
		}
		rows[[length(rows) + 1L]] = default_row
		for (vals in one_nondefault_candidates(entry, tier)) {
			rows[[length(rows) + 1L]] = case_candidate(entry, fixture, tier, "one_non_default", vals)
		}
		if (expand_combinations) {
			for (vals in pairwise_candidates(entry, tier)) {
				rows[[length(rows) + 1L]] = case_candidate(entry, fixture, tier, "pairwise", vals)
			}
			for (vals in targeted_three_way_candidates(entry, tier)) {
				rows[[length(rows) + 1L]] = case_candidate(entry, fixture, tier, "targeted_3way", vals)
			}
			for (vals in tiny_exhaustive_candidates(entry, tier)) {
				rows[[length(rows) + 1L]] = case_candidate(entry, fixture, tier, "tiny_exhaustive", vals)
			}
		}
	}
	dedupe_cases(do.call(rbind, rows))
}

generate_public_argument_combinations = function(tier = "smoke", target_filter = NULL, fixture_ids = NULL) {
	registry = expand_registry_for_generation(read_registry())
	if (!is.null(target_filter)) {
		keep = grepl(target_filter, names(registry)) |
			vapply(registry, function(entry) grepl(target_filter, entry$target %||% ""), logical(1))
		registry = registry[keep]
	}
	if (!length(registry)) stop("No registry entries selected.", call. = FALSE)
	fixtures = build_public_argument_fixtures(tier = tier, fixture_ids = fixture_ids)
	if (is.null(fixture_ids) && tier_allows("nightly", tier)) {
		classes = unique(vapply(registry, function(entry) entry$class_name %||% "", character(1)))
		specs = public_argument_design_fixture_specs(classes[public_argument_design_class(classes)])
		fixtures = c(fixtures, lapply(specs, build_public_argument_fixture))
	}
	rows = lapply(registry, generate_cases_for_entry, fixtures = fixtures, tier = tier)
	cases = dedupe_cases(do.call(rbind, rows))
	cases = cases[order(cases$target, cases$fixture_id, cases$argument_coverage_kind, cases$argument_signature), , drop = FALSE]
	row.names(cases) = NULL
	cases
}

coverage_from_cases = function(cases) {
	valid = cases[cases$constraint_status == "valid", , drop = FALSE]
	pairwise = valid[valid$argument_coverage_kind %in% c("pairwise", "targeted_3way", "tiny_exhaustive"), , drop = FALSE]
	data.frame(
		target = sort(unique(cases$target)),
		total_cases = as.integer(tabulate(match(cases$target, sort(unique(cases$target))))),
		valid_cases = as.integer(tabulate(match(valid$target, sort(unique(cases$target))), nbins = length(sort(unique(cases$target))))),
		valid_pairwise_or_higher_cases = as.integer(tabulate(match(pairwise$target, sort(unique(cases$target))), nbins = length(sort(unique(cases$target))))),
		stringsAsFactors = FALSE
	)
}

write_generation_outputs = function(cases, cases_file = cases_path, rejected_file = rejected_path, coverage_file = coverage_path) {
	write.csv(cases, cases_file, row.names = FALSE)
	rejected = cases[cases$constraint_status != "valid", , drop = FALSE]
	write.csv(rejected, rejected_file, row.names = FALSE)
	write.csv(coverage_from_cases(cases), coverage_file, row.names = FALSE)
	invisible(list(cases = cases_file, rejected = rejected_file, coverage = coverage_file))
}

# ---------------------------------------------------------------------------------------------
# Data-shape cases (v1.0.7-TODO-41). The cases above vary argument values on the canonical
# fixtures; these vary the data (public_argument_combination_fixtures.R, "Data-shape axes") and run
# a fixed set of inference methods at their defaults on each cell. Cells cover every legal pair of
# axis values (a greedy covering array over the full factorial, filtered by
# data_shape_cell_violations()), not the full factorial: ~2,000 legal cells shrink to the number
# needed to cover the largest pair product (inference class x design). Results go through
# run_case() like every other case, with an output_outcome column that separates a silent NA from
# a documented one, so the NA gate (v1.0.6-TODO-54) can fail on it.
# ---------------------------------------------------------------------------------------------

data_shape_inference_classes = list(
	continuous = c("InferenceAllSimpleAverageDiff", "InferenceAllSimpleWilcox", "InferenceContinOLS", "InferenceContinLin",
		"InferenceContinRobustRegr", "InferenceContinKKOLSOneLik"),
	incidence = c("InferenceAllSimpleAverageDiff", "InferenceIncidLogRegr", "InferenceIncidRiskDiff", "InferenceIncidExactFisher",
		"InferenceIncidKKCondLogitOneLik"),
	proportion = c("InferenceAllSimpleAverageDiff", "InferencePropBetaRegr", "InferencePropFractionalLogit", "InferencePropKKGEE"),
	count = c("InferenceAllSimpleAverageDiff", "InferenceCountPoisson", "InferenceCountNegBin", "InferenceCountKKCondPoissonOneLik"),
	ordinal = c("InferenceAllSimpleAverageDiff", "InferenceOrdinalPropOddsRegr", "InferenceOrdinalRidit", "InferenceOrdinalKKGEE"),
	survival = c("InferenceSurvivalKMDiff", "InferenceSurvivalRestrictedMeanDiff", "InferenceSurvivalLogRank",
		"InferenceSurvivalCoxPHRegr", "InferenceSurvivalWeibullRegr", "InferenceSurvivalKKStratCoxPHOneLik")
)

data_shape_kk_classes = c("InferenceContinKKOLSOneLik", "InferenceIncidKKCondLogitOneLik", "InferencePropKKGEE",
	"InferenceCountKKCondPoissonOneLik", "InferenceOrdinalKKGEE", "InferenceSurvivalKKStratCoxPHOneLik")

# Procedure -> (verb, argument signature, invariants). Every procedure runs at its defaults except the
# resampling size. B = 501 is the smallest B the BCa boundary warning accepts; below it the
# bootstrap interval is NA by design, which would hide every other failure. r = 101 is enough for a
# finite randomization p-value (the matrix checks finiteness and errors, not calibration).
# v1.1.0-TODO-299: each entry is a verb (`method`) with a procedure spec in its signature; the names
# are the comprehensive-harness labels. The asymptotic entries call the verb at procedure = "auto"
# (the class's default procedure; 1.0.x called compute_asymp_*()). Signatures are evaluated in baseenv(),
# hence the EDI:: prefixes.
ds_quiet = "control=EDI::edi_control(show_progress=FALSE)"
data_shape_methods = list(
	compute_estimate = list(method = "compute_estimate", args = "", invariants = "numeric_finite_or_documented_missing;estimate_shape_valid"),
	"compute_ci:auto" = list(method = "compute_ci", args = "", invariants = "ci_length_2;ci_ordered;numeric_finite_or_documented_missing"),
	"compute_pval:auto" = list(method = "compute_pval", args = "", invariants = "pval_in_0_1;strong_effect_detected"),
	"compute_ci:bootstrap" = list(method = "compute_ci", args = paste0("procedure=EDI::edi_bootstrap(B=501L);", ds_quiet), invariants = "ci_length_2;ci_ordered;numeric_finite_or_documented_missing"),
	"compute_pval:bootstrap" = list(method = "compute_pval", args = paste0("procedure=EDI::edi_bootstrap(B=501L);", ds_quiet), invariants = "pval_in_0_1;strong_effect_detected"),
	"compute_pval:randomization" = list(method = "compute_pval", args = paste0("procedure=EDI::edi_randomization(r=101L);", ds_quiet), invariants = "pval_in_0_1;strong_effect_detected"),
	# unit = "auto": the jackknife is where clustered designs silently gave NA (v1.0.7-TODO-37).
	"compute_ci:wald:se=jackknife" = list(method = "compute_ci", args = "procedure=EDI::edi_wald(se=EDI::edi_jackknife())", invariants = "ci_length_2;ci_ordered;numeric_finite_or_documented_missing")
)

# Procedures only some drawn classes have. A drawn class that refuses one of data_shape_methods records
# "unsupported" for it (run_case()); these are the procedures it has instead.
data_shape_extra_methods = list(
	InferenceIncidExactFisher = list(
		"compute_pval:exact" = list(method = "compute_pval", args = "procedure=EDI::edi_exact()", invariants = "pval_in_0_1;strong_effect_detected"),
		"compute_ci:exact" = list(method = "compute_ci", args = "procedure=EDI::edi_exact()", invariants = "ci_length_2;ci_ordered;numeric_finite_or_documented_missing")
	)
)

data_shape_cell_axes = function() {
	c(data_shape_fixture_axes(), list(inference_class = unique(unlist(data_shape_inference_classes, use.names = FALSE))))
}

legal_data_shape_cells = function() {
	axes = data_shape_cell_axes()
	cells = expand.grid(axes, stringsAsFactors = FALSE, KEEP.OUT.ATTRS = FALSE)
	why = data_shape_cell_violations(
		cells,
		inference_classes_by_response = data_shape_inference_classes,
		kk_classes = data_shape_kk_classes,
		sequential_designs = names(Filter(function(d) isTRUE(d$sequential), data_shape_designs)),
		grouped_designs = names(Filter(function(d) isTRUE(d$grouped), data_shape_designs))
	)
	cells = cells[!nzchar(why), , drop = FALSE]
	row.names(cells) = NULL
	cells
}

# Greedy covering array (AETG-style): repeatedly take the legal cell that covers the most
# still-uncovered value pairs, until every pair some legal cell has is covered. Deterministic:
# ties go to the first cell in expand.grid order.
#
# Two passes. n = NULL breaks the whole design for some classes today (KK21 cannot even assign,
# v1.0.6-TODO-38; no n = NULL design can be analyzed, v1.0.6-TODO-39), so a single pass would cover
# many (inference class, censoring)-style pairs only on n = NULL cells that never reach the
# inference call. Pass 1 covers every pair among fixed-n cells; pass 2 adds cells only for the
# pairs that involve n = NULL.
greedy_pair_cover = function(cells, covered_keys = character()) {
	if (!nrow(cells)) return(list(cells = cells, keys = covered_keys))
	axes = names(cells)
	pairs = utils::combn(axes, 2L, simplify = FALSE)
	keys = vapply(pairs, function(p) paste(p[1L], cells[[p[1L]]], p[2L], cells[[p[2L]]], sep = "\r"), character(nrow(cells)))
	if (!is.matrix(keys)) keys = matrix(keys, nrow = nrow(cells))
	universe = unique(as.vector(keys))
	ids = matrix(match(keys, universe), nrow = nrow(cells))
	uncovered = !universe %in% covered_keys
	chosen = integer()
	while (any(uncovered)) {
		gain = rowSums(matrix(uncovered[ids], nrow = nrow(ids)))
		best = which.max(gain)
		if (gain[best] == 0L) break
		chosen = c(chosen, best)
		uncovered[ids[best, ]] = FALSE
	}
	list(cells = cells[chosen, , drop = FALSE], keys = union(covered_keys, universe[!uncovered]))
}

pairwise_data_shape_cells = function(cells = legal_data_shape_cells()) {
	fixed_n = cells$sample_size == "fixed"
	first = greedy_pair_cover(cells[fixed_n, , drop = FALSE])
	second = greedy_pair_cover(cells, covered_keys = first$keys)
	out = rbind(first$cells, second$cells)
	row.names(out) = NULL
	out
}

data_shape_case_row = function(fixture_id, class_name, method_name, args, invariants, tier, receiver_args = "", cell_label = "") {
	target = paste(class_name, method_name, sep = "::")
	signature = if (nzchar(args)) args else "<default>"
	data.frame(
		case_id = case_id_for(list(target = target), fixture_id, "data_shape", paste(signature, receiver_args, sep = "|")),
		api_kind = "r6_public_method",
		class_name = class_name,
		function_name = "",
		method_name = method_name,
		fixture_id = fixture_id,
		tier = tier,
		argument_signature = signature,
		argument_labels = cell_label,
		argument_coverage_kind = "data_shape",
		source_contracts = "",
		constraint_status = "valid",
		constraint_reason = "data-shape cell is legal",
		constraint_sources = "",
		target = target,
		invariants = invariants,
		receiver_args = receiver_args,
		stringsAsFactors = FALSE
	)
}

# The InferenceRandCustom block: R and C++ statistics returning one value, several values, NA, and
# (R only) NA on some permutations. The documented contract is one finite scalar
# (?InferenceRandCustom), so a several-value statistic must be refused (v1.0.6-TODO-44) and a nonzero
# delta on an incidence response must be refused however the statistic is given (v1.0.6-TODO-42).
custom_statistic_kinds = c("r_scalar", "r_vector", "r_na", "r_sometimes_na", "cpp_scalar", "cpp_vector", "cpp_na")

custom_statistic_value = function(kind) {
	mean_diff = function(y, w, dead) mean(y[w == 1]) - mean(y[w == 0])
	switch(kind,
		r_scalar = mean_diff,
		r_vector = function(y, w, dead) c(mean(y[w == 1]) - mean(y[w == 0]), stats::median(y[w == 1]) - stats::median(y[w == 0])),
		r_na = function(y, w, dead) NA_real_,
		r_sometimes_na = function(y, w, dead) if (w[1L] == 1) NA_real_ else mean(y[w == 1]) - mean(y[w == 0]),
		cpp_scalar = paste(
			"double ds_mean_diff(Rcpp::NumericVector y, Rcpp::IntegerVector w) {",
			"  double s1 = 0, s0 = 0; int n1 = 0, n0 = 0;",
			"  for (int i = 0; i < y.size(); i++) { if (w[i] == 1) { s1 += y[i]; n1++; } else { s0 += y[i]; n0++; } }",
			"  return s1 / n1 - s0 / n0;",
			"}", sep = "\n"),
		cpp_vector = paste(
			"Rcpp::NumericVector ds_mean_diff_vec(Rcpp::NumericVector y, Rcpp::IntegerVector w) {",
			"  double s1 = 0, s0 = 0; int n1 = 0, n0 = 0;",
			"  for (int i = 0; i < y.size(); i++) { if (w[i] == 1) { s1 += y[i]; n1++; } else { s0 += y[i]; n0++; } }",
			"  return Rcpp::NumericVector::create(s1 / n1 - s0 / n0, s1 / n1 + s0 / n0);",
			"}", sep = "\n"),
		cpp_na = paste(
			"double ds_always_na(Rcpp::NumericVector y, Rcpp::IntegerVector w) {",
			"  return NA_REAL;",
			"}", sep = "\n"),
		stop("Unknown custom statistic kind: ", kind, call. = FALSE)
	)
}

custom_statistic_fixture_ids = function() {
	base = list(design = "fixed_bernoulli", sample_size = "fixed", group_sizes = "equal", censoring = "none", missing_covariate = "no")
	c(
		data_shape_fixture_id(utils::modifyList(base, list(response_type = "continuous", effect = "null"))),
		data_shape_fixture_id(utils::modifyList(base, list(response_type = "continuous", effect = "strong"))),
		data_shape_fixture_id(utils::modifyList(base, list(response_type = "incidence", effect = "null"))),
		data_shape_fixture_id(utils::modifyList(base, list(response_type = "survival", censoring = "right", effect = "null")))
	)
}

custom_statistic_cases = function(tier = "nightly") {
	rows = list()
	for (fixture_id in custom_statistic_fixture_ids()) {
		cell = parse_data_shape_fixture_id(fixture_id)
		for (kind in custom_statistic_kinds) {
			arg = if (startsWith(kind, "cpp_")) "custom_randomization_statistic_cpp" else "custom_randomization_statistic_function"
			receiver_args = paste0(arg, "=<fixture:custom_stat_", kind, ">")
			refused = if (kind %in% c("r_vector", "cpp_vector")) "documented_refusal" else ""
			add = function(method, args, invariants) {
				invariants = paste(c(invariants, refused)[nzchar(c(invariants, refused))], collapse = ";")
				rows[[length(rows) + 1L]] <<- data_shape_case_row(fixture_id, "InferenceRandCustom", method, args, invariants, tier,
					receiver_args = receiver_args, cell_label = paste0("custom_stat=", kind))
			}
			add("compute_estimate", "", "numeric_finite_or_documented_missing")
			rand = "procedure=EDI::edi_randomization(r=101L)"
			add("compute_pval", paste0(rand, ";control=EDI::edi_control(show_progress=FALSE)"), "pval_in_0_1;strong_effect_detected")
			add("compute_pval", paste0(rand, ";control=EDI::edi_control(show_progress=FALSE,na.rm=FALSE)"), "pval_in_0_1")
			if (identical(cell$response_type, "incidence")) {
				# The roxygen bans a nonzero delta on incidence responses (v1.0.6-TODO-42).
				add("compute_pval", paste0("delta=0.1;", rand, ";control=EDI::edi_control(show_progress=FALSE)"), "documented_refusal")
			}
			if (identical(cell$response_type, "continuous") && kind %in% c("r_scalar", "cpp_scalar")) {
				add("compute_ci", paste0(rand, ";control=EDI::edi_control(show_progress=FALSE)"), "ci_length_2;ci_ordered;numeric_finite_or_documented_missing")
			}
		}
	}
	do.call(rbind, rows)
}

# cell_filter: optional regular expression on the fixture id or inference class (e.g. "survival",
# "seq_kk21", "InferenceSurvivalKMDiff"). max_cells: keep the first max_cells covering-array cells.
generate_public_argument_data_shape_cases = function(tier = "nightly", cell_filter = NULL, max_cells = NULL, include_custom_statistics = TRUE) {
	cells = pairwise_data_shape_cells()
	fixture_ids = vapply(seq_len(nrow(cells)), function(i) data_shape_fixture_id(as.list(cells[i, , drop = FALSE])), character(1))
	keep = rep(TRUE, nrow(cells))
	if (!is.null(cell_filter)) keep = grepl(cell_filter, fixture_ids) | grepl(cell_filter, cells$inference_class)
	cells = cells[keep, , drop = FALSE]
	fixture_ids = fixture_ids[keep]
	if (!is.null(max_cells)) {
		take = seq_len(min(max_cells, nrow(cells)))
		cells = cells[take, , drop = FALSE]
		fixture_ids = fixture_ids[take]
	}
	rows = list()
	for (i in seq_len(nrow(cells))) {
		label = paste(paste(names(cells), unlist(cells[i, , drop = TRUE]), sep = "="), collapse = ";")
		methods = c(data_shape_methods, data_shape_extra_methods[[cells$inference_class[i]]])
		for (key in names(methods)) {
			spec = methods[[key]]
			rows[[length(rows) + 1L]] = data_shape_case_row(fixture_ids[i], cells$inference_class[i], spec$method %||% key, spec$args, spec$invariants, tier, cell_label = label)
		}
	}
	if (isTRUE(include_custom_statistics)) {
		custom = custom_statistic_cases(tier)
		if (!is.null(cell_filter)) custom = custom[grepl(cell_filter, custom$fixture_id) | grepl(cell_filter, custom$class_name), , drop = FALSE]
		rows[[length(rows) + 1L]] = custom
	}
	cases = dedupe_cases(do.call(rbind, rows))
	row.names(cases) = NULL
	cases
}

main = function() {
	args = commandArgs(trailingOnly = TRUE)
	tier = if (length(args) >= 1L && !is.na(args[1L]) && nzchar(args[1L])) args[1L] else "smoke"
	target_filter = if (length(args) >= 2L && !is.na(args[2L]) && nzchar(args[2L])) args[2L] else default_smoke_target_filter
	fixture_ids = if (length(args) >= 3L) strsplit(args[3L], ",", fixed = TRUE)[[1L]] else default_smoke_fixture_ids
	cases = generate_public_argument_combinations(tier = tier, target_filter = target_filter, fixture_ids = fixture_ids)
	write_generation_outputs(cases)
	message("Wrote ", nrow(cases), " public argument combination candidates.")
	message("Valid candidates: ", sum(cases$constraint_status == "valid"))
	message("Rejected candidates: ", sum(cases$constraint_status != "valid"))
}

called_as_generate_script = function() {
	file_arg = grep("^--file=", commandArgs(FALSE), value = TRUE)[1] %||% ""
	identical(basename(sub("^--file=", "", file_arg)), "generate_public_argument_combinations.R")
}

if (called_as_generate_script()) {
	main()
}
