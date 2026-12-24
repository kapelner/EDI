# Source-level support for the inference-component dependency audit (TODO-97).
# This intentionally lives with the test tooling: production dispatch remains
# unchanged, while the graph is derived from parsed checkout sources and the
# already-created R6 generators.

inference_component_source_ast_index <- function(source_root) {
	files <- list.files(source_root, pattern = "\\.R$", full.names = TRUE)
	index <- list()
	parsed <- lapply(files, function(path) tryCatch(parse(path, keep.source = TRUE), error = function(e) {
		stop("Could not parse inference source ", path, ": ", conditionMessage(e), call. = FALSE)
	}))
	# Shared factories (define_incidence_likelihood_class() and the like): functions whose last expression is one
	# define_inference_class() call. A class built by one is indexed as that call with the arguments filled in.
	factories <- list()
	for (expr in unlist(lapply(parsed, as.list), recursive = FALSE)) {
		if (!is.call(expr) || !as.character(expr[[1L]])[1L] %in% c("<-", "=") || !is.symbol(expr[[2L]])) next
		def <- expr[[3L]]
		if (!is.call(def) || !identical(def[[1L]], as.name("function"))) next
		last <- def[[3L]]
		if (is.call(last) && identical(last[[1L]], as.name("{"))) last <- last[[length(last)]]
		if (is.call(last) && identical(last[[1L]], as.name("define_inference_class"))) {
			factories[[as.character(expr[[2L]])]] <- list(formals = as.list(def[[2L]]), call = last)
		}
	}
	expand_factory_call <- function(factory, call) {
		fn <- function() NULL
		formals(fn) <- factory$formals
		supplied <- as.list(match.call(fn, call))[-1L]
		do.call(substitute, list(factory$call, utils::modifyList(factory$formals, supplied)))
	}
	for (i in seq_along(files)) {
		path <- files[[i]]
		for (expr in parsed[[i]]) {
			if (!is.call(expr) || !is.symbol(expr[[1L]])) next
			operator <- as.character(expr[[1L]])
			if (!(operator %in% c("<-", "=", "assign"))) next
			if (identical(operator, "assign")) next
			lhs <- expr[[2L]]
			if (!is.symbol(lhs)) next
			class_name <- as.character(lhs)
			rhs <- expr[[3L]]
			if (!is.call(rhs)) next
			fun <- rhs[[1L]]
			fun_name <- if (is.symbol(fun)) as.character(fun) else if (
				is.call(fun) && length(fun) >= 3L && identical(as.character(fun[[1L]]), "::")
			) as.character(fun[[3L]]) else ""
			if (fun_name %in% c("define_inference_class", "R6Class")) {
				index[[class_name]] <- list(path = normalizePath(path), call = rhs)
			} else if (fun_name %in% names(factories)) {
				index[[class_name]] <- list(path = normalizePath(path), call = expand_factory_call(factories[[fun_name]], rhs))
			}
		}
	}
	index
}

inference_component_literal_string_vector <- function(expr, context) {
	if (is.null(expr)) return(character())
	if (is.character(expr)) return(expr)
	if (is.call(expr) && identical(as.character(expr[[1L]]), "c")) {
		args <- as.list(expr)[-1L]
		if (length(args) == 0L) return(character())
		ok <- vapply(args, is.character, logical(1L))
		if (!all(ok) || any(lengths(args) != 1L)) {
			stop(context, " has a non-literal components= expression: ",
				paste(deparse(expr), collapse = ""), call. = FALSE)
		}
		return(unname(vapply(args, `[[`, character(1L), 1L)))
	}
	stop(context, " has a non-literal components= expression: ",
		paste(deparse(expr), collapse = ""), call. = FALSE)
}

inference_component_call_argument <- function(call, name) {
	args <- as.list(call)[-1L]
	arg_names <- names(args)
	if (is.null(arg_names)) return(NULL)
	hit <- which(!is.na(arg_names) & arg_names == name)
	if (length(hit) == 0L) NULL else args[[hit[[1L]]]]
}

inference_component_source_order <- function(source_ast, class_name) {
	entry <- source_ast[[class_name]]
	if (is.null(entry)) stop("No parsed class definition for ", class_name, call. = FALSE)
	components_expr <- inference_component_call_argument(entry$call, "components")
	inference_component_literal_string_vector(components_expr, class_name)
}

inference_component_method_refs <- function(fn) {
	refs <- list()
	walk <- function(node, call_head = FALSE) {
		if (!is.call(node) && !is.expression(node)) return(invisible(NULL))
		if (is.call(node) && is.call(node[[1L]]) && length(node[[1L]]) >= 3L &&
				identical(as.character(node[[1L]][[1L]]), "$") &&
				is.symbol(node[[1L]][[2L]]) && is.symbol(node[[1L]][[3L]])) {
			receiver <- as.character(node[[1L]][[2L]])
			if (receiver %in% c("self", "private", "super")) {
				refs[[length(refs) + 1L]] <<- list(receiver = receiver, method = as.character(node[[1L]][[3L]]))
			}
		}
		for (i in seq_along(node)) walk(node[[i]])
		invisible(NULL)
	}
	walk(body(fn))
	refs
}

inference_component_same_function <- function(a, b) {
	is.function(a) && is.function(b) && identical(a, b)
}

inference_component_graph_surface <- function(ns, class_names) {
	rows <- lapply(class_names, function(class_name) {
		meta <- get("get_inference_class_metadata", envir = ns)(class_name)
		if (!identical(meta$abstract, FALSE)) return(NULL)
		generator <- get(class_name, envir = ns, inherits = FALSE)
		public <- private <- character()
		current <- generator
		while (!is.null(current)) {
			owner <- current$classname
			public <- c(public, paste0(names(current$public_methods) %||% character(), "@", owner))
			private <- c(private, paste0(names(current$private_methods) %||% character(), "@", owner))
			current <- current$get_inherit()
		}
		data.frame(
			class = class_name,
			components = paste(get("get_effective_components", envir = ns)(class_name), collapse = "|"),
			public_methods = paste(sort(unique(public)), collapse = "|"),
			private_methods = paste(sort(unique(private)), collapse = "|"),
			stringsAsFactors = FALSE
		)
	})
	rows <- Filter(Negate(is.null), rows)
	out <- do.call(rbind, rows)
	rownames(out) <- NULL
	out
}

inference_component_call_graph <- function(source_root, ns = asNamespace("EDI")) {
	get_ns <- function(name) get(name, envir = ns, inherits = FALSE)
	source_ast <- inference_component_source_ast_index(source_root)
	get_ns("populate_inference_component_registry")()
	components <- get_ns("EDI_INFERENCE_COMPONENTS")
	component_names <- ls(components, all.names = TRUE)
	component_specs <- get_ns("EDI_COMPONENT_SPECS")
	component_methods <- lapply(component_names, function(name) {
		spec <- component_specs[[name]]
		source_name <- spec$source_name %||% name
		source <- get(source_name, envir = ns, inherits = TRUE)
		parts <- get_ns("inference_component_source_parts")(source)
		list(
			public = parts$public,
			private = parts$private,
			dependencies = spec$dependencies %||% character()
		)
	})
	names(component_methods) <- component_names
	component_method_index <- do.call(rbind, lapply(component_names, function(name) {
		do.call(rbind, lapply(c("public", "private"), function(slot) {
			method_names <- names(component_methods[[name]][[slot]]) %||% character()
			if (length(method_names) == 0L) return(NULL)
			data.frame(
				component = name, visibility = slot, method = method_names,
				stringsAsFactors = FALSE
			)
		}))
	}))
	if (is.null(component_method_index)) {
		component_method_index <- data.frame(
			component = character(), visibility = character(), method = character(),
			stringsAsFactors = FALSE
		)
	}
	class_names <- sort(names(get_ns("inference_class_registry_as_list")()))
	concrete <- class_names[vapply(class_names, function(name) {
		identical(get_ns("get_inference_class_metadata")(name)$abstract, FALSE)
	}, logical(1L))]
	parse_components <- function(class_name) {
		if (is.null(source_ast[[class_name]])) return(character())
		inference_component_source_order(source_ast, class_name)
	}
	component_closure_cache <- new.env(parent = emptyenv())
	component_closure <- function(direct) {
		if (length(direct) == 0L) return(character())
		key <- paste(direct, collapse = "\r")
		if (!exists(key, envir = component_closure_cache, inherits = FALSE)) {
			assign(key, get_ns("resolve_component_dependencies")(direct), envir = component_closure_cache)
		}
		get(key, envir = component_closure_cache, inherits = FALSE)
	}
	method_origin <- function(fn, candidates, owner, method_name) {
		lazy_component <- attr(fn, "inference_lazy_component_stub", exact = TRUE)
		if (!is.null(lazy_component) && lazy_component %in% candidates &&
				(method_name %in% names(component_methods[[lazy_component]]$public) ||
					method_name %in% names(component_methods[[lazy_component]]$private))) {
			return(lazy_component)
		}
		matches <- character()
		for (component_name in candidates) {
			for (slot in c("public", "private")) {
				methods <- component_methods[[component_name]][[slot]]
				if (length(methods) == 0L || !(method_name %in% names(methods))) next
				if (inference_component_same_function(fn, methods[[method_name]])) {
					matches <- c(matches, component_name)
				}
			}
		}
		if (length(matches) > 0L) return(matches[[1L]])
		if (identical(owner, "Inference")) "<root>" else paste0("<host>", owner)
	}
	method_body <- function(fn, origin, method_name, slot) {
		if (origin %in% names(component_methods) &&
				!is.null(attr(fn, "inference_lazy_component_stub", exact = TRUE))) {
			return(component_methods[[origin]][[slot]][[method_name]])
		}
		fn
	}
	methods_for <- function(generator) {
		out <- list()
		for (slot in c("public", "private")) {
			methods <- if (slot == "public") generator$public_methods else generator$private_methods
			if (length(methods) == 0L) next
			for (name in names(methods)) {
				if (is.function(methods[[name]])) out[[paste(slot, name, sep = "::")]] <- methods[[name]]
			}
		}
		out
	}
	lookup_in_chain <- function(generator, key) {
		current <- generator
		while (!is.null(current)) {
			methods <- methods_for(current)
			if (!is.null(methods[[key]])) return(list(fn = methods[[key]], owner = current$classname))
			current <- current$get_inherit()
		}
		NULL
	}
	rows <- list()
	calls <- list()
	edges <- list()
	class_component_rows <- list()
	method_ref_cache <- new.env(parent = emptyenv())
	for (class_name in concrete) {
		if (is.null(source_ast[[class_name]])) {
			stop("Concrete inference class has no parsed definition: ", class_name, call. = FALSE)
		}
		generator <- get(class_name, envir = ns, inherits = FALSE)
		chain <- list()
		current <- generator
		while (!is.null(current)) {
			chain[[length(chain) + 1L]] <- current
			current <- current$get_inherit()
		}
		# Component methods are merged in literal order inside each class; R6
		# inheritance then overlays child methods on their actual parent chain.
		dispatch <- list()
		origins <- list()
		for (layer in rev(chain)) {
			owner <- layer$classname
			direct_components <- parse_components(owner)
			class_component_rows[[owner]] <- direct_components
			layer_methods <- methods_for(layer)
			layer_candidates <- component_closure(direct_components)
			for (key in names(layer_methods)) {
				fn <- layer_methods[[key]]
				dispatch[[key]] <- list(fn = fn, owner = owner)
				method_name <- sub("^[^:]+::", "", key)
				origins[[key]] <- method_origin(fn, layer_candidates, owner, method_name)
			}
		}
		for (key in names(dispatch)) {
			parts <- strsplit(key, "::", fixed = TRUE)[[1L]]
			slot <- parts[[1L]]
			method <- parts[[2L]]
			from <- origins[[key]]
			ref_key <- paste(dispatch[[key]]$owner, key, sep = "\r")
			if (!exists(ref_key, envir = method_ref_cache, inherits = FALSE)) {
				body_fn <- method_body(dispatch[[key]]$fn, from, method, slot)
				assign(ref_key, inference_component_method_refs(body_fn), envir = method_ref_cache)
			}
			refs <- get(ref_key, envir = method_ref_cache, inherits = FALSE)
			# Host bodies do not contribute graph edges. Retain their `super$`
			# calls in the resolution table so the R6 parent-chain rule is testable
			# on raw-R6 leaves without scanning unrelated host self/private calls.
			if (grepl("^<host>", from)) {
				refs <- Filter(function(ref) identical(ref$receiver, "super"), refs)
			}
			for (ref in refs) {
				target_slot <- if (identical(ref$receiver, "private")) "private" else "public"
				target_key <- paste(target_slot, ref$method, sep = "::")
				resolved <- if (identical(ref$receiver, "super")) {
					owner_gen <- get(dispatch[[key]]$owner, envir = ns, inherits = FALSE)
					parent <- owner_gen$get_inherit()
					if (is.null(parent)) NULL else lookup_in_chain(parent, target_key)
				} else dispatch[[target_key]]
				target_origin <- if (is.null(resolved)) {
					NA_character_
				} else if (identical(ref$receiver, "super")) {
					method_origin(
						resolved$fn,
						component_closure(parse_components(resolved$owner)),
						resolved$owner,
						ref$method
					)
				} else origins[[target_key]] %||% NA_character_
				calls[[length(calls) + 1L]] <- data.frame(
					class = class_name, dispatch_owner = dispatch[[key]]$owner,
					body_origin = from, method = method,
					receiver = ref$receiver, target_method = ref$method,
					target_owner = if (is.null(resolved)) NA_character_ else resolved$owner,
					target_origin = target_origin,
					stringsAsFactors = FALSE
				)
				if (!grepl("^<", from) && !is.na(target_origin) &&
						!grepl("^<", target_origin)) {
					edges[[length(edges) + 1L]] <- data.frame(
						class = class_name, from = from, to = target_origin,
						method = method, target_method = ref$method,
						receiver = ref$receiver, stringsAsFactors = FALSE
					)
				}
			}
			rows[[length(rows) + 1L]] <- data.frame(
				class = class_name, method = method, visibility = slot,
				dispatch_owner = dispatch[[key]]$owner, body_origin = from,
				stringsAsFactors = FALSE
			)
		}
	}
	list(
		class_components = class_component_rows,
		component_sources = data.frame(
			component = component_names,
			source_name = vapply(component_names, function(name) {
				component_specs[[name]]$source_name %||% name
			}, character(1L)),
			stringsAsFactors = FALSE
		),
		component_methods = component_method_index,
		methods = if (length(rows)) do.call(rbind, rows) else data.frame(),
		calls = if (length(calls)) unique(do.call(rbind, calls)) else data.frame(),
		edges = if (length(edges)) unique(do.call(rbind, edges)) else data.frame(),
		surface = inference_component_graph_surface(ns, concrete),
		classes = concrete
	)
}

# Reviewed deltas against the TODO-1 golden
# (testthat_bulk/fixtures/inference_component_registry_baseline.csv), shared by
# the call-graph acceptance test and test-inference-class-registry.R so both
# compare the same surface the same way. `actual` and `baseline` are data frames
# with columns class/components/public_methods/private_methods; testthat's
# expectations must be attached by the caller.
inference_component_expect_reviewed_registry_baseline <- function(actual, baseline) {
	actual <- actual[order(actual$class), , drop = FALSE]
	baseline <- baseline[order(baseline$class), , drop = FALSE]
	# TODO-98 added these private guard methods after TODO-1's frozen baseline.
	# Keep that reviewed additive delta explicit rather than silently rewriting
	# the golden; unrelated method/component drift still fails the comparison.
	weibull_class <- "InferenceSurvivalWeibullRegr"
	weibull_row <- which(baseline$class == weibull_class)
	weibull_methods <- strsplit(baseline$private_methods[[weibull_row]], "|", fixed = TRUE)[[1L]]
	weibull_methods <- c(weibull_methods, paste0(c(
		"param_boot_compute_lik_ratio_bootstrap_confidence_interval",
		"param_boot_compute_lik_ratio_bootstrap_two_sided_pval",
		"stop_weibull_parametric_bootstrap_for_general_censoring"
	), "@", weibull_class))
	baseline$private_methods[[weibull_row]] <- paste(sort(unique(weibull_methods)), collapse = "|")
	# v1.0.5 TODO-57 (2026-10-22) added the NonparametricBootstrap private method
	# finalize_bootstrap_statistics_matrix, bound on the same host as its sibling
	# approximate_bootstrap_statistics_beta_hat_T. Reviewed additive delta.
	baseline$private_methods <- vapply(baseline$private_methods, function(s) {
		x <- strsplit(s, "|", fixed = TRUE)[[1L]]
		anchor <- grep("^approximate_bootstrap_statistics_beta_hat_T@", x, value = TRUE)
		if (!length(anchor)) return(s)
		host <- sub("^[^@]*@", "", anchor[1L])
		paste(sort(unique(c(x, paste0("finalize_bootstrap_statistics_matrix@", host)))), collapse = "|")
	}, character(1L), USE.NAMES = FALSE)
	# v1.0.5 TODO-97 decision 2 (2026-10-22) deleted the dynamic-dispatch
	# helper load_resampling_draw_into_worker(); its five callers call their
	# own loader directly. Reviewed removal delta: the method disappears from
	# every class that had it, on the same host, and nothing else changes.
	baseline$private_methods <- vapply(baseline$private_methods, function(s) {
		x <- strsplit(s, "|", fixed = TRUE)[[1L]]
		paste(x[!startsWith(x, "load_resampling_draw_into_worker@")], collapse = "|")
	}, character(1L), USE.NAMES = FALSE)
	# v1.0.6-TODO-225 (2026-11-23) deleted the Wald paths' bootstrap-fallback
	# helpers: CountLikelihoodPlumbing's count_bootstrap_fallback_ci()/_pval() and
	# the KK hurdle-Poisson OneLik's (already uncalled) warn_bootstrap_fallback_once().
	# A Wald request now gets Wald or NA. Reviewed removal delta: these names
	# disappear from every class that had them, and nothing else changes.
	baseline$private_methods <- vapply(baseline$private_methods, function(s) {
		x <- strsplit(s, "|", fixed = TRUE)[[1L]]
		gone <- sub("@.*$", "", x) %in% c("count_bootstrap_fallback_ci", "count_bootstrap_fallback_pval", "warn_bootstrap_fallback_once")
		paste(x[!gone], collapse = "|")
	}, character(1L), USE.NAMES = FALSE)
	# v1.0.5 TODO-97 Option A (2026-10-22) added the ResamplingCore component
	# (shared resampling cache/contract, jackknife-unit validators, extreme-
	# estimate guard, NULL create_bootstrap_worker_state() default) and
	# rewrote component dependencies to the measured call graph. Reviewed
	# deltas, each asserted exactly below rather than by refreshing the golden:
	# (1) components: ResamplingCore is added to every class that composed any
	#     resampling/Wald component (103 of 106) and to none of the three exact
	#     incidence classes; with it removed, every list equals the old list.
	#     The order is unchanged except for the classes in
	#     `todo97_reordered`, where a declared dependency now forces a
	#     component earlier (e.g. Wald -> NonparametricBootstrap places
	#     NonparametricBootstrap before Wald in the Count composite classes);
	#     there the set is unchanged and a source-loaded before/after dispatch
	#     comparison showed every method still binds the same body (the one
	#     binding that would have changed, InferenceCustomAsymp's four
	#     reusable-worker hooks, is pinned by host overrides with the old
	#     NonparametricBootstrap bodies).
	# (2) methods: the classes that gain ResamplingCore without previously
	#     composing the components its methods came from gain those methods,
	#     on their own host: InferenceCustomRand (and its subclass
	#     InferenceRandCustom) gain the jackknife-unit validators, the extreme
	#     guard and the worker-state default; InferenceCustomBoot gains the two
	#     jackknife-unit validators its NonparametricBootstrap code already
	#     called. No method is removed or rehosted.
	todo97_reordered <- c(
		"InferenceContinKKOLSOneLik", "InferenceContinKKQuantileRegrOneLik",
		"InferenceCountKKCondPoissonOneLik", "InferenceCountKKHurdlePoissonOneLik",
		"InferenceCountPoissonKKGEE", "InferenceCountQuasiPoisson",
		"InferenceCountRobustPoisson", "InferenceCustomAsymp",
		"InferenceIncidKKCondLogitOneLik", "InferenceIncidKKGEE",
		"InferenceOrdinalKKGEE", "InferencePropKKGEE",
		"InferencePropKKQuantileRegrOneLik", "InferenceSurvivalKKLWACoxPHOneLik",
		"InferenceSurvivalKKStratCoxPHOneLik"
	)
	todo97_no_core <- c("InferenceIncidExactBinomial", "InferenceIncidExactFisher", "InferenceIncidExactZhang")
	todo97_added_private <- list(
		InferenceCustomRand = c("assert_jackknife_supported", "bootstrap_estimates_extreme",
			"create_bootstrap_worker_state", "normalize_jackknife_unit"),
		InferenceRandCustom = c("assert_jackknife_supported", "bootstrap_estimates_extreme",
			"create_bootstrap_worker_state", "normalize_jackknife_unit"),
		InferenceCustomBoot = c("assert_jackknife_supported", "normalize_jackknife_unit")
	)
	todo97_host <- c(InferenceCustomRand = "InferenceCustomRand",
		InferenceRandCustom = "InferenceCustomRand", InferenceCustomBoot = "InferenceCustomBoot")
	for (class_name in names(todo97_added_private)) {
		row <- which(baseline$class == class_name)
		x <- strsplit(baseline$private_methods[[row]], "|", fixed = TRUE)[[1L]]
		expect_false(any(paste0(todo97_added_private[[class_name]], "@", todo97_host[[class_name]]) %in% x), info = class_name)
		baseline$private_methods[[row]] <- paste(sort(unique(c(x,
			paste0(todo97_added_private[[class_name]], "@", todo97_host[[class_name]])))), collapse = "|")
	}
	# v1.0.5 TODO-128 (2026-10-22) added the InferenceIncidLogBinomial private
	# helper logbin_feasible_warm_start_args (boundary-safe warm starts), on its
	# own host. Reviewed additive delta (recorded 2026-10-22 by the TODO-116
	# lik-test agent, which found it unrecorded; TODO-116 itself adds no method).
	logbin_row <- which(baseline$class == "InferenceIncidLogBinomial")
	logbin_methods <- strsplit(baseline$private_methods[[logbin_row]], "|", fixed = TRUE)[[1L]]
	expect_false("logbin_feasible_warm_start_args@InferenceIncidLogBinomial" %in% logbin_methods)
	baseline$private_methods[[logbin_row]] <- paste(sort(unique(c(logbin_methods,
		"logbin_feasible_warm_start_args@InferenceIncidLogBinomial"))), collapse = "|")
	# v1.0.5 TODO-31 (2026-10-22; bug_fix_plans/v1_0_5/clmm_sigma_collapse_false_convergence.md
	# TODO-4, G6 #45 (iii)(a)) added the private stationarity-acceptance helper
	# clmm_accept_fit on InferenceAbstractKKOrdinalCLMM, inherited by its four
	# concrete link leaves. Reviewed additive delta on the abstract host.
	for (clmm_class in c("InferenceOrdinalKKCLMM", "InferenceOrdinalKKCLMMProbit",
			"InferenceOrdinalKKCLMMCauchit", "InferenceOrdinalKKCLMMCloglog")) {
		clmm_row <- which(baseline$class == clmm_class)
		clmm_methods <- strsplit(baseline$private_methods[[clmm_row]], "|", fixed = TRUE)[[1L]]
		expect_false("clmm_accept_fit@InferenceAbstractKKOrdinalCLMM" %in% clmm_methods, info = clmm_class)
		baseline$private_methods[[clmm_row]] <- paste(sort(unique(c(clmm_methods,
			"clmm_accept_fit@InferenceAbstractKKOrdinalCLMM"))), collapse = "|")
	}
	# v1.0.5 TODO-23 (2026-10-23; calibration finding) added the private helper
	# weighted_restricted_mean_se_diff on InferenceSurvivalRestrictedMeanDiff, the
	# weighted SE used by the studentized Bayesian-bootstrap path. Reviewed
	# additive delta on its own host (no subclasses).
	rmst_row <- which(baseline$class == "InferenceSurvivalRestrictedMeanDiff")
	rmst_methods <- strsplit(baseline$private_methods[[rmst_row]], "|", fixed = TRUE)[[1L]]
	expect_false("weighted_restricted_mean_se_diff@InferenceSurvivalRestrictedMeanDiff" %in% rmst_methods)
	baseline$private_methods[[rmst_row]] <- paste(sort(unique(c(rmst_methods,
		"weighted_restricted_mean_se_diff@InferenceSurvivalRestrictedMeanDiff"))), collapse = "|")
	# eb6f4408 (2026-10-27) added the private helper bca_midrank_cdf (mid-rank
	# bootstrap CDF for the BCa z0) to InferenceExtBcaBootstrapCI, bound on the
	# same host as its caller bca_ci_core. Reviewed additive delta, anchored on
	# bca_ci_core so only classes that already had BCa gain it.
	baseline$private_methods <- vapply(baseline$private_methods, function(s) {
		x <- strsplit(s, "|", fixed = TRUE)[[1L]]
		anchor <- grep("^bca_ci_core@", x, value = TRUE)
		if (!length(anchor)) return(s)
		host <- sub("^[^@]*@", "", anchor[1L])
		paste(sort(unique(c(x, paste0("bca_midrank_cdf@", host)))), collapse = "|")
	}, character(1L), USE.NAMES = FALSE)
	# 06d8f2f9 (2026-11-03, mirai lifecycle / TLC spec) replaced the private
	# Inference method ensure_mirai_daemons() with the package-level function
	# of the same name in globals.R. Reviewed removal delta on every class.
	baseline$private_methods <- vapply(baseline$private_methods, function(s) {
		x <- strsplit(s, "|", fixed = TRUE)[[1L]]
		paste(x[x != "ensure_mirai_daemons@Inference"], collapse = "|")
	}, character(1L), USE.NAMES = FALSE)
	# v1.0.5 TODO-183 (2026-11-03) added the argument-less capability flag
	# requires_even_allocation() next to requires_blocking_design() on the
	# Inference root (default FALSE), overridden to TRUE on InferenceIncidCMH and
	# InferenceIncidExtendedRobins. Reviewed additive delta: every class gains it
	# on the root host, those two also on their own host, nothing else changes.
	baseline$private_methods <- vapply(seq_along(baseline$private_methods), function(i) {
		x <- strsplit(baseline$private_methods[[i]], "|", fixed = TRUE)[[1L]]
		expect_true("requires_blocking_design@Inference" %in% x, info = baseline$class[[i]])
		add <- "requires_even_allocation@Inference"
		if (baseline$class[[i]] %in% c("InferenceIncidCMH", "InferenceIncidExtendedRobins")) {
			add <- c(add, paste0("requires_even_allocation@", baseline$class[[i]]))
		}
		paste(sort(unique(c(x, add))), collapse = "|")
	}, character(1L))
	# 2026-11-03: InferenceSurvivalKMDiff's Wald CI/p-value moved to MOVER (Zou and
	# Donner 2008), adding the private helpers km_median_arm_bounds and
	# mover_half_widths on its own host (no subclasses). Reviewed additive delta.
	km_row <- which(baseline$class == "InferenceSurvivalKMDiff")
	km_methods <- strsplit(baseline$private_methods[[km_row]], "|", fixed = TRUE)[[1L]]
	baseline$private_methods[[km_row]] <- paste(sort(unique(c(km_methods,
		paste0(c("km_median_arm_bounds", "mover_half_widths"), "@InferenceSurvivalKMDiff")))), collapse = "|")
	# 2026-11-04: the zero-augmented count component (ZIP/ZINB/hurdle) gained the
	# private helpers zero_inflation_is_unidentified and zero_inflation_fixed_args
	# (no-zeros error on the user's data, non-inflated fit inside resampling),
	# bound on the abstract base that declares za_family. Reviewed additive delta:
	# only classes inheriting za_family from that base gain them.
	baseline$private_methods <- vapply(baseline$private_methods, function(s) {
		x <- strsplit(s, "|", fixed = TRUE)[[1L]]
		host <- "InferenceCountZeroAugmentedPoissonAbstract"
		if (!(paste0("za_family@", host) %in% x)) return(s)
		paste(sort(unique(c(x, paste0(c("zero_inflation_is_unidentified", "zero_inflation_fixed_args"), "@", host)))), collapse = "|")
	}, character(1L), USE.NAMES = FALSE)
	# v1.0.5 TODO-187 (b1e96231, 2026-11-04): the KK conditional-logit GLMM base
	# InferenceAbstractKKCondLogitGLMM gained the conditional-logit-plus-reservoir-
	# logit estimator helpers (off by default via uses_reservoir_logit() FALSE);
	# InferenceIncidKKCondLogitGLMMIVWC/OneLik override uses_reservoir_logit to
	# TRUE on their own hosts. Reviewed additive delta (recorded 2026-11-06): only
	# the classes already hosting methods on that base gain them.
	reservoir_host <- "InferenceAbstractKKCondLogitGLMM"
	reservoir_methods <- paste0(c("assemble_clogit_reservoir_logit", "clogit_reservoir_logit_coefs_out_of_bounds",
		"clogit_reservoir_logit_information", "clogit_reservoir_logit_score",
		"compute_clogit_reservoir_logit_weighted_estimate", "fit_clogit_reservoir_logit",
		"get_clogit_reservoir_logit_spec", "prepare_clogit_reservoir_logit_data",
		"shared_clogit_reservoir_logit", "uses_reservoir_logit"), "@", reservoir_host)
	reservoir_overriders <- c("InferenceIncidKKCondLogitGLMMIVWC", "InferenceIncidKKCondLogitGLMMOneLik")
	for (row in which(grepl(paste0("@", reservoir_host), baseline$private_methods, fixed = TRUE))) {
		x <- strsplit(baseline$private_methods[[row]], "|", fixed = TRUE)[[1L]]
		add <- reservoir_methods
		if (baseline$class[[row]] %in% reservoir_overriders) add <- c(add, paste0("uses_reservoir_logit@", baseline$class[[row]]))
		baseline$private_methods[[row]] <- paste(sort(unique(c(x, add))), collapse = "|")
	}
	# v1.0.5 TODO-197 (2026-11-10) added the public method get_procedure_validity()
	# (registry-backed validity lookup) on the Inference root. Reviewed additive
	# delta: every class gains it on the root host, nothing else changes.
	baseline$public_methods <- vapply(baseline$public_methods, function(s) {
		x <- strsplit(s, "|", fixed = TRUE)[[1L]]
		expect_false("get_procedure_validity@Inference" %in% x)
		paste(sort(unique(c(x, "get_procedure_validity@Inference"))), collapse = "|")
	}, character(1L), USE.NAMES = FALSE)
	# v1.0.6-TODO-149 item (4) (2026-11-19) added root versions of set_estimand(),
	# get_estimand() and get_supported_estimands() on Inference (classed
	# "edi_estimand_not_supported" error / "conditional"), which the MarginalEstimand
	# component's copies override on the classes that compose it, plus the private
	# helper stop_estimand_not_supported(). Reviewed additive delta: every class
	# gains exactly these four names on the root host, nothing else changes.
	baseline$public_methods <- vapply(baseline$public_methods, function(s) {
		x <- strsplit(s, "|", fixed = TRUE)[[1L]]
		add <- paste0(c("set_estimand", "get_estimand", "get_supported_estimands"), "@Inference")
		expect_false(any(add %in% x))
		paste(sort(unique(c(x, add))), collapse = "|")
	}, character(1L), USE.NAMES = FALSE)
	baseline$private_methods <- vapply(baseline$private_methods, function(s) {
		x <- strsplit(s, "|", fixed = TRUE)[[1L]]
		expect_false("stop_estimand_not_supported@Inference" %in% x)
		paste(sort(unique(c(x, "stop_estimand_not_supported@Inference"))), collapse = "|")
	}, character(1L), USE.NAMES = FALSE)
	# v1.0.6 (2026-11-16; release_v1_0_6.md TODO-6 records the change): rand
	# warm-start chaining is gated on the registry's likelihood_concave via the
	# private helper rand_likelihood_is_nonconcave() on InferenceRand. Reviewed
	# additive delta: every class with the randomization component gains it, on
	# the same host as its other rand private methods.
	baseline$private_methods <- vapply(baseline$private_methods, function(s) {
		x <- strsplit(s, "|", fixed = TRUE)[[1L]]
		host <- sub("^compute_randomization_ci_pval_cached@", "", grep("^compute_randomization_ci_pval_cached@", x, value = TRUE))
		if (length(host) != 1L) return(s)
		expect_false(any(startsWith(x, "rand_likelihood_is_nonconcave@")))
		paste(sort(unique(c(x, paste0("rand_likelihood_is_nonconcave@", host)))), collapse = "|")
	}, character(1L), USE.NAMES = FALSE)
	# abd7e49d (2026-11-18, v1.0.6 fixes) added private helpers only, none removed
	# or rehosted: warn_hardened_column_drop (v1.0.6-TODO-92) on Inference; the
	# randomization / rand-bootstrap censoring-bound helpers (v1.0.6-TODO-95); the
	# bootstrap link-scale and jackknife separation guards; KM-difference jackknife
	# and median warnings; RMST horizon helpers; GEE link helpers; the weighted
	# g-computation SE. Reviewed additive delta: a class may gain exactly these
	# method names, on whatever host it has them; anything else still fails.
	abd7e49d_added_private <- c(
		"warn_hardened_column_drop", "randomization_null_censoring_bounds",
		"rand_bootstrap_null_censoring_bounds", "bootstrap_estimand_on_link_scale",
		"bootstrap_link_scale_ci_plausible", "jackknife_full_fit_is_separated",
		"gee_fitted_linear_predictor", "gee_uses_logit_link", "ordinal_gee_max_abs_cumulative_logit",
		"weighted_gcomp_se_md", "jackknife_wald_ci_impl", "jackknife_wald_pval_impl",
		"jackknife_wald_with_reason", "km_jackknife_na_reason", "warn_km_median_not_reached_once",
		"rmst_default_horizon", "rmst_horizon",
		# 3dabce47 / 97e466f1 (2026-11-18/19, v1.0.6 fixes), also additions only: the
		# bootstrap extreme-estimate and raw-ratio-estimand guards, the shared
		# subsampling / m-out-of-n size selection and centered pivot, the quantile
		# regressions' weighted-refit helpers, and the Poisson within-block jackknife fallback (v1.1.0-TODO-218).
		"bootstrap_ci_estimates_extreme", "bootstrap_estimand_is_raw_ratio",
		"resampling_centered_pivot_for_inference", "select_resampling_size_from_spec",
		"compute_quantile_estimate_with_bootstrap_weights", "quantile_fit_response",
		"use_within_block_jackknife_fallback",
		# v1.0.6-TODO-146 (2026-11-19, addition only): the identity-binomial
		# warm-then-cold refit used by generate_mod() and the weighted bootstrap refit.
		"fit_identity_binomial_warm_then_cold",
		# v1.0.6-TODO-1 (2026-11-19, addition only): the stratified jackknife units'
		# deletion layout and per-replicate strata on NonparametricBootstrap.
		"jackknife_stratified_layout", "jackknife_replicate_strata",
		# v1.0.6-TODO-158 (2026-11-19, addition only): KK IVWC classes' weighted
		# (Bayesian-bootstrap) refit of their own estimator, which the KK compound
		# dispatcher calls instead of its removed mean-difference fallback.
		"compute_weighted_estimate_ivwc",
		# v1.0.6-TODO-207 (2026-11-20, addition only): InferenceRandCustom's flag that its
		# survival randomization CI shifts raw times (exp(delta) multiplier), read by the
		# shared randomization-CI code in inference_all_abstract_rand_ci.R.
		"randomization_ci_shifts_raw_survival_times",
		# v1.0.6-TODO-173 (2026-11-20, addition only): the KK GEE mixin's exact
		# separation check that confirms the |eta| screen before the SE is blanked.
		"gee_fit_data_separated",
		# d06dbb6f (2026-11-24, v1.0.6-TODO-216, addition only): the Inference root's
		# warm-start separation-boundary check (Poisson-family classes override it).
		"warm_start_on_separation_boundary",
		# 502a3c86 / cf4b5a29 (2026-11-24, addition only): the KK CLMM score-statistic
		# randomization p-value and its residuals.
		"clmm_score_residuals", "compute_clmm_score_rand_pval"
	)
	actual_private_by_class <- stats::setNames(strsplit(actual$private_methods, "|", fixed = TRUE), actual$class)
	baseline$private_methods <- vapply(seq_len(nrow(baseline)), function(i) {
		x <- strsplit(baseline$private_methods[[i]], "|", fixed = TRUE)[[1L]]
		live <- actual_private_by_class[[baseline$class[[i]]]]
		gained <- live[sub("@.*$", "", live) %in% abd7e49d_added_private]
		paste(sort(unique(c(x, gained))), collapse = "|")
	}, character(1L))
	# v1.1.0-TODO-174 (2026-11-25, addition only): the LikelihoodTests component
	# (InferenceAsympLik) gained set/get_likelihood_test_variance() next to
	# set_information_preference(), and the private robust-test helpers
	# supports_robust_likelihood_tests() (next to normalize_information_preference())
	# and compute_robust_likelihood_test_pval() (next to
	# get_memoized_likelihood_test_pval()), each on its anchor's host.
	todo174_add <- function(s, anchor, added) {
		x <- strsplit(s, "|", fixed = TRUE)[[1L]]
		hosts <- sub("^[^@]*@", "", grep(paste0("^", anchor, "@"), x, value = TRUE))
		if (!length(hosts)) return(s)
		paste(sort(unique(c(x, as.vector(outer(added, hosts, paste, sep = "@"))))), collapse = "|")
	}
	baseline$public_methods <- vapply(baseline$public_methods, todo174_add, character(1L),
		anchor = "set_information_preference", added = c("set_likelihood_test_variance", "get_likelihood_test_variance"), USE.NAMES = FALSE)
	baseline$private_methods <- vapply(baseline$private_methods, todo174_add, character(1L),
		anchor = "normalize_information_preference", added = "supports_robust_likelihood_tests", USE.NAMES = FALSE)
	baseline$private_methods <- vapply(baseline$private_methods, todo174_add, character(1L),
		anchor = "get_memoized_likelihood_test_pval", added = "compute_robust_likelihood_test_pval", USE.NAMES = FALSE)
	# v1.1.0-TODO-272 (2026-11-27, class-architecture audit): the internal
	# single-child InferenceAbstractKKModifiedPoisson was merged into
	# InferenceIncidKKModifiedPoisson, which now inherits
	# InferenceAbstractKKMarginalIncid directly. Reviewed rehost-only delta: on
	# that one class every method hosted on the removed abstract is now hosted on
	# the leaf; no method is added or dropped, and no other class changes.
	kkmp_row <- which(baseline$class == "InferenceIncidKKModifiedPoisson")
	expect_length(kkmp_row, 1L)
	for (slot in c("public_methods", "private_methods")) {
		x <- strsplit(baseline[[slot]][[kkmp_row]], "|", fixed = TRUE)[[1L]]
		expect_true(any(endsWith(x, "@InferenceAbstractKKModifiedPoisson")))
		x <- sub("@InferenceAbstractKKModifiedPoisson$", "@InferenceIncidKKModifiedPoisson", x)
		baseline[[slot]][[kkmp_row]] <- paste(sort(unique(x)), collapse = "|")
	}
	expect_false(any(grepl("@InferenceAbstractKKModifiedPoisson", c(actual$public_methods, actual$private_methods), fixed = TRUE)))
	# v1.1.0-TODO-5 (2026-12-02, DECISION-v1.1.0-TODO-5a, addition only): the Inference
	# root gained the stateless estimate-type dispatcher get_supported_estimate_types()
	# and compute_typed_estimate() (every class, root host). The same change made the
	# classes whose jackknife methods are permanent unsupported stubs (NegBin,
	# HurdleNegBin, DepCensTransform, the zero-augmented abstract) override
	# jackknife_always_nonestimable() to TRUE; that name was already listed on those
	# hosts (the Jackknife component's default), so the private surface is unchanged.
	baseline$public_methods <- vapply(baseline$public_methods, function(s) {
		x <- strsplit(s, "|", fixed = TRUE)[[1L]]
		paste(sort(unique(c(x, "compute_typed_estimate@Inference", "get_supported_estimate_types@Inference"))), collapse = "|")
	}, character(1L), USE.NAMES = FALSE)
	# v1.1.0-TODO-5 (2026-12-03, DECISION-v1.1.0-TODO-5a revised to (a'), -5b ruled (b)):
	# the stateless dispatcher became a stateful switch. Public: compute_typed_estimate()
	# removed (compute_estimate() now follows the type), set_estimate_type() and
	# get_estimate_type() added, all on the Inference root. Private, on the root:
	# compute_current_typed_estimate() (the single typed-estimate helper),
	# compute_raw_estimate(), estimate_type_vocabulary() and the flag
	# randomization_statistic_is_estimate(), which InferenceAllKKWilcoxIVWC also
	# overrides on its own host (its statistic is a W sum, not its estimate).
	baseline$public_methods <- vapply(baseline$public_methods, function(s) {
		x <- strsplit(s, "|", fixed = TRUE)[[1L]]
		x <- x[x != "compute_typed_estimate@Inference"]
		paste(sort(unique(c(x, "get_estimate_type@Inference", "set_estimate_type@Inference"))), collapse = "|")
	}, character(1L), USE.NAMES = FALSE)
	baseline$private_methods <- vapply(seq_along(baseline$private_methods), function(i) {
		x <- strsplit(baseline$private_methods[[i]], "|", fixed = TRUE)[[1L]]
		added <- c("compute_current_typed_estimate@Inference", "compute_raw_estimate@Inference",
			"estimate_type_vocabulary@Inference", "randomization_statistic_is_estimate@Inference")
		if (identical(baseline$class[[i]], "InferenceAllKKWilcoxIVWC")) {
			added <- c(added, "randomization_statistic_is_estimate@InferenceAllKKWilcoxIVWC")
		}
		paste(sort(unique(c(x, added))), collapse = "|")
	}, character(1L), USE.NAMES = FALSE)
	# v1.1.0-TODO-299 Phase 4 (2026-12-07; unified_procedure_api.md §9, §14 "Phase 4 gate"): reviewed
	# delta of the unified verb API's removal step, asserted per group:
	# (1) the 70 public per-procedure methods, setters and getters were removed (DECISION-v1.1.0-TODO-299b).
	#     The names come from the migration map (inst/extdata/unified_api_migration_map.csv; the defunct stubs
	#     that once answered for them were removed, DECISION-v1.1.0-TODO-299as), and every one leaves the
	#     public surface. The length is pinned: a removed name added later needs its own review here.
	# (2) each removed public method's implementation is private: `<name>_private`, or a special name (the
	#     jackknife replicates and the three estimate types, run by compute_estimate(estimate_type = )), and
	#     the setters of the asymptotic switches became check_*_private(): the testing type, information
	#     preference and likelihood-test variance are each call's resolved spec, applied as a call-scoped
	#     context (v1.1.0-TODO-299 R7 leftover (d), 2026-12-07; no stored slot, setter or getter remains).
	#     A class gains such a name, on whatever host now defines it, only when it had the public method.
	# (3) the verbs and the memo controls on the Inference root (compute_ci / compute_pval / compute_se,
	#     get_supported_values(), cache_size() / clear_cache(), get_subsampling_sensitivity(), get_coefficients() / get_vcov()).
	# (4) private helpers of the verb families, each cited to v1.1.0-TODO-299 in its source: the memo /
	#     pool state key (unified_state_key, R5), the one-sided p-values of the rank / sign tests
	#     (unified_one_sided_*, DECISION-v1.1.0-TODO-299a), the jackknife-Wald p-value core (and KMDiff's
	#     one-sided version), the exact family's type list and dispatch (supported_exact_types,
	#     compute_exact_pval_impl), and the randomization CI fallback at the requested level
	#     (randomization_ci_fallback_at_level, DECISION-v1.1.0-TODO-299r). On whatever host has them.
	# Deltas of the same period NOT explained by v1.1.0-TODO-299 are deliberately not accepted here (see the
	# plan's §14 log of 2026-12-07): they still fail this comparison until reviewed on their own.
	todo299_map <- utils::read.csv(system.file("extdata", "unified_api_migration_map.csv", package = "EDI"),
		stringsAsFactors = FALSE, na.strings = character())
	todo299_map <- todo299_map[todo299_map$kind %in% c("method", "setter", "getter", "class_method") &
		todo299_map$old_method != "compute_estimate", , drop = FALSE]
	todo299_stubs <- unique(trimws(sub("\\s*\\(.*$", "", todo299_map$old_method)))
	expect_identical(length(todo299_stubs), 70L)
	todo299_special <- c(approximate_jackknife_distribution_beta_hat_T = "jackknife_replicates_private",
		compute_jackknife_estimate = "estimate_type_jackknife_bc", compute_jackknife_bias_estimate = "estimate_type_jackknife_bias",
		compute_param_bootstrap_estimate = "estimate_type_param_bootstrap", set_testing_type = "check_testing_type_private",
		set_information_preference = "check_information_preference_private",
		set_likelihood_test_variance = "check_likelihood_test_variance_private")
	todo299_private_name <- function(m) ifelse(m %in% names(todo299_special), todo299_special[m], paste0(m, "_private"))
	todo299_helpers <- c("unified_state_key", "unified_one_sided_pval", "unified_one_sided_tests", "jackknife_wald_pval_core",
		"jackknife_wald_one_sided", "supported_exact_types", "compute_exact_pval_impl", "randomization_ci_fallback_at_level")
	# (get_coefficients() / get_vcov(): the accessors of v1.1.0-TODO-298 part 1, built by unified_procedure_api.md TODO-8)
	todo299_public_added <- paste0(c("cache_size", "clear_cache", "compute_ci", "compute_pval", "compute_se",
		"get_coefficients", "get_subsampling_sensitivity", "get_supported_values", "get_vcov"), "@Inference")
	actual_public_by_class <- stats::setNames(strsplit(actual$public_methods, "|", fixed = TRUE), actual$class)
	actual_private_by_class <- stats::setNames(strsplit(actual$private_methods, "|", fixed = TRUE), actual$class)
	for (i in seq_len(nrow(baseline))) {
		cls <- baseline$class[[i]]
		pub <- strsplit(baseline$public_methods[[i]], "|", fixed = TRUE)[[1L]]
		priv <- strsplit(baseline$private_methods[[i]], "|", fixed = TRUE)[[1L]]
		pub_names <- sub("@.*$", "", pub)
		removed <- unique(pub_names[pub_names %in% todo299_stubs])
		expect_false(any(sub("@.*$", "", actual_public_by_class[[cls]] %||% character()) %in% todo299_stubs), info = cls)
		expect_false(any(todo299_public_added %in% pub), info = cls)
		pub <- c(pub[!(pub_names %in% todo299_stubs)], todo299_public_added)
		live <- actual_private_by_class[[cls]] %||% character()
		live_names <- sub("@.*$", "", live)
		gained <- live[live_names %in% c(todo299_private_name(removed), todo299_helpers)]
		expect_false(any(gained %in% priv), info = cls)
		baseline$public_methods[[i]] <- paste(sort(unique(pub)), collapse = "|")
		baseline$private_methods[[i]] <- paste(sort(unique(c(priv, gained))), collapse = "|")
	}
	# Reviewed deltas recorded 2026-12-11 (owner request): the changes of 2026-11-26 .. 2026-12-07 that
	# landed while this comparison was already failing (it failed at fc14c6d9 before any v1.1.0-TODO-299
	# work). Each group was checked against its TODO / decision and the commit that introduced it. In each,
	# a class may gain exactly the listed private names, on whatever host it has them; the total number of
	# gained rows is pinned, so any further spread of a name needs its own review.
	reviewed_gain <- function(baseline, names, rows, label) {
		live_by_class <- stats::setNames(strsplit(actual$private_methods, "|", fixed = TRUE), actual$class)
		n <- 0L
		baseline$private_methods <- vapply(seq_len(nrow(baseline)), function(i) {
			x <- strsplit(baseline$private_methods[[i]], "|", fixed = TRUE)[[1L]]
			live <- live_by_class[[baseline$class[[i]]]] %||% character()
			gained <- setdiff(live[sub("@.*$", "", live) %in% names], x)
			n <<- n + length(gained)
			paste(sort(unique(c(x, gained))), collapse = "|")
		}, character(1L))
		expect_identical(n, as.integer(rows), info = label)
		baseline
	}
	# v1.0.7-TODO-226 (fc14c6d9, 2026-12-03): exact randomization tests at delta != 0 on KK21 / KK21stepwise
	# replay designs. InferenceRand gained rand_draws_depend_on_delta() and permutations_for_delta(); 103 classes x 2.
	baseline <- reviewed_gain(baseline, c("rand_draws_depend_on_delta", "permutations_for_delta"), 206L, "v1.0.7-TODO-226")
	# v1.1.0-TODO-300 (plan randomization_score_statistic_all_classes.md TODO-1..13, with v1.1.0-TODO-296 and
	# DECISION-v1.1.0-TODO-300e; 5927ab99, 2026-12-06): the score-statistic randomization test for every class.
	# The shared plumbing is on InferenceRand (103 classes x 4); the per-family residual hooks are
	# rand_score_residuals (65 classes); the additive-family CI slope is rand_score_delta_slope (3 OLS classes).
	baseline <- reviewed_gain(baseline, c("compute_score_rand_pval", "compute_score_rand_confidence_interval",
		"rand_score_draw_matrix", "rand_score_reason_names", "rand_score_residuals", "rand_score_delta_slope"), 480L, "v1.1.0-TODO-300")
	# v1.0.7-TODO-48 (4afef59c): the smoothed randomization-bootstrap bandwidth (sd(log y) / sqrt(n) for
	# survival), shared by the p-value and CI generators: rand_bootstrap_smooth_bandwidth(), 99 classes.
	baseline <- reviewed_gain(baseline, "rand_bootstrap_smooth_bandwidth", 99L, "v1.0.7-TODO-48")
	# v1.0.7-TODO-146 (docs-scenario finding ds-incidence-44883784401-f8; 4afef59c): separated parametric-
	# bootstrap refits count as extreme through a per-class hook. The default is FALSE on the
	# ParametricBootstrapEstimate mixin; InferenceIncidLogRegr overrides it. 40 classes.
	baseline <- reviewed_gain(baseline, "param_bootstrap_estimate_refit_separated", 40L, "v1.0.7-TODO-146")
	# v1.1.0-TODO-294 (plan hc_sandwich_standard_errors_all_classes.md TODO-2..4; 5927ab99): the HC / CR sandwich
	# SEs read each class's Wald pieces: wald_glm_parts (13), wald_linear_parts (8) and
	# wald_class_default_se (4). DECISION-v1.1.0-TODO-294l: InferenceIncidLogBinomial's
	# inverted_ci_wald_fallback_withheld (1).
	baseline <- reviewed_gain(baseline, c("wald_glm_parts", "wald_linear_parts", "wald_class_default_se"), 25L, "v1.1.0-TODO-294")
	baseline <- reviewed_gain(baseline, "inverted_ci_wald_fallback_withheld", 1L, "DECISION-v1.1.0-TODO-294l")
	# v1.1.0-TODO-314: the marginal-estimand sandwich parts (the C++ g-computation gradient as the sandwich contrast
	# under estimand = "marginal_mean_diff" / "marginal_ratio"): InferenceIncidLogRegr, then (DECISION-v1.1.0-TODO-314,
	# cdcd1c1b) InferenceCountPoisson and InferenceCountQuasiPoisson. 3 rows, each on its own host.
	baseline <- reviewed_gain(baseline, "wald_glm_marginal_parts", 3L, "v1.1.0-TODO-314")
	# Same plan, TODO-13 (fc14c6d9): the sandwich machinery moved to C++ (robust_sandwich_engine.cpp), so the
	# RobustSandwich component's R helpers robust_sandwich_vcov() / robust_sandwich_variance(), uncalled after
	# the port, left InferenceCountRobustPoisson. Reviewed removal, those 2 rows only.
	rp_row <- which(baseline$class == "InferenceCountRobustPoisson")
	rp <- strsplit(baseline$private_methods[[rp_row]], "|", fixed = TRUE)[[1L]]
	rp_gone <- paste0(c("robust_sandwich_vcov", "robust_sandwich_variance"), "@InferenceCountRobustPoisson")
	expect_true(all(rp_gone %in% rp))
	baseline$private_methods[[rp_row]] <- paste(setdiff(rp, rp_gone), collapse = "|")
	# v1.1.0-TODO-302 (KK GEE hang on sparse matched data; 124770d7 / 5927ab99): the KK GEE mixin's
	# pre-fit guard gee_data_separated_without_fit(). 4 classes. (Its sibling gee_response_is_constant() went with
	# the geepack engine, DECISION-v1.1.0-TODO-321.)
	baseline <- reviewed_gain(baseline, "gee_data_separated_without_fit", 4L, "v1.1.0-TODO-302")
	# v1.0.7-TODO-138 then v1.1.0-TODO-299: the 5 g-computation classes gained a Wald-only testing-type setter
	# (v1.0.7-TODO-138; never in this baseline). v1.1.0-TODO-299 Phase 4 made it check_testing_type_private()
	# (R7 leftover (d)). 5 rows.
	baseline <- reviewed_gain(baseline, "check_testing_type_private", 5L, "v1.0.7-TODO-138 + v1.1.0-TODO-299")
	# Single-class helpers, each cited in its source: InferenceSurvivalCoxPHRegr's nuisance-divergence
	# handling (DECISION-v1.0.7-TODO-240: coxph_treatment_ssq, record_coxph_nuisance_divergence,
	# warn_coxph_nuisance_diverged) and non-estimable warning (v1.0.7-TODO-235: warn_coxph_nonestimable);
	# InferenceSurvivalKMDiff's median-not-reached warnings (v1.0.7-TODO-234: explain_median_na,
	# km_median_warn_count, rand_pval_impl); InferencePropZeroOneInflatedBetaRegr's standardized fit
	# (v1.0.7-TODO-152: zoib_fit_standardized, zoib_standardization_map) and weighted inflation fit
	# (v1.0.7-TODO-98: zoib_weighted_inflation_softmax_fit); InferenceSurvivalDepCensTransformRegr's
	# unbounded-likelihood refusal (v1.0.7-TODO-252); InferencePropBetaRegr's warm-start length guard
	# (v1.1.0-TODO-272: beta_regr_warm_start_beta). One row each (12), on the class's own host.
	baseline <- reviewed_gain(baseline, c("coxph_treatment_ssq", "record_coxph_nuisance_divergence", "warn_coxph_nuisance_diverged",
		"warn_coxph_nonestimable", "explain_median_na", "km_median_warn_count", "rand_pval_impl", "zoib_fit_standardized",
		"zoib_standardization_map", "zoib_weighted_inflation_softmax_fit", "dep_cens_unbounded_likelihood_reason",
		"beta_regr_warm_start_beta"), 12L, "single-class helpers (v1.0.7-TODO-234/235/240/252/98/152, v1.1.0-TODO-272)")
	# DECISION-v1.1.0-TODO-272f (owner 2026-11-29, b00ad7f9): the 19 `*_generic` aliases became private. On the
	# 10 classes that carry them, each name moves from the public to the private list on the same host:
	# 64 rows each way.
	generic_moved <- 0L
	for (i in seq_len(nrow(baseline))) {
		pub <- strsplit(baseline$public_methods[[i]], "|", fixed = TRUE)[[1L]]
		moving <- pub[grepl("_generic@", pub, fixed = TRUE)]
		if (!length(moving)) next
		generic_moved <- generic_moved + length(moving)
		baseline$public_methods[[i]] <- paste(setdiff(pub, moving), collapse = "|")
		priv <- strsplit(baseline$private_methods[[i]], "|", fixed = TRUE)[[1L]]
		baseline$private_methods[[i]] <- paste(sort(unique(c(priv, moving))), collapse = "|")
	}
	expect_identical(generic_moved, 64L)
	# DECISION-v1.1.0-TODO-272h (b00ad7f9): pass-through initialize() on InferenceIncidKKCondLogitGLMMIVWC and
	# InferenceIncidKKModifiedPoisson, so each class's own help page documents its constructor. 2 rows, own host.
	for (cls in c("InferenceIncidKKCondLogitGLMMIVWC", "InferenceIncidKKModifiedPoisson")) {
		row <- which(baseline$class == cls)
		pub <- strsplit(baseline$public_methods[[row]], "|", fixed = TRUE)[[1L]]
		expect_false(paste0("initialize@", cls) %in% pub, info = cls)
		baseline$public_methods[[row]] <- paste(sort(unique(c(pub, paste0("initialize@", cls)))), collapse = "|")
	}
	# DECISION-v1.0.7-TODO-156 (owner 2026-12-03): the delete-1 jackknife is inconsistent for sample quantiles,
	# so the six quantile classes no longer compose the Jackknife component. They lose that component and its
	# three host-level private methods (compute_jackknife_summary, jackknife_always_nonestimable,
	# jackknife_cache_key). 6 x 3 rows. BCa keeps its acceleration from NonparametricBootstrap.
	quantile_classes <- c("InferenceContinQuantileRegr", "InferenceContinKKQuantileRegrIVWC", "InferenceContinKKQuantileRegrOneLik",
		"InferencePropQuantileRegr", "InferencePropKKQuantileRegrIVWC", "InferencePropKKQuantileRegrOneLik")
	for (cls in quantile_classes) {
		row <- which(baseline$class == cls)
		comps <- strsplit(baseline$components[[row]], "|", fixed = TRUE)[[1L]]
		expect_true("Jackknife" %in% comps, info = cls)
		baseline$components[[row]] <- paste(setdiff(comps, "Jackknife"), collapse = "|")
		priv <- strsplit(baseline$private_methods[[row]], "|", fixed = TRUE)[[1L]]
		gone <- paste0(c("compute_jackknife_summary", "jackknife_always_nonestimable", "jackknife_cache_key"), "@", cls)
		expect_true(all(gone %in% priv), info = cls)
		baseline$private_methods[[row]] <- paste(setdiff(priv, gone), collapse = "|")
	}
	# v1.1.0-TODO-3 (optimizer_diagnostics_report.md TODO-3; DECISION-v1.1.0-TODO-3b/3c, owner 2026-12-13): three
	# classes compose the SolverDiagnostics component, appended last. Each gains the public
	# get_last_fit_diagnostics() and the private solver_diagnostics_record() / solver_nonestimable_reason() on its own
	# host; stereotype logit also gains stereotype_classify_fit() (its guard as an edi_classify_fit() policy).
	# 3 components, 3 public rows, 7 private rows.
	solver_classes <- c("InferenceOrdinalKKCondAdjCatLogitRegr", "InferenceIncidKKCondLogitOneLik", "InferenceOrdinalStereotypeLogitRegr")
	for (cls in solver_classes) {
		row <- which(baseline$class == cls)
		comps <- strsplit(baseline$components[[row]], "|", fixed = TRUE)[[1L]]
		expect_false("SolverDiagnostics" %in% comps, info = cls)
		baseline$components[[row]] <- paste(c(comps, "SolverDiagnostics"), collapse = "|")
		pub <- strsplit(baseline$public_methods[[row]], "|", fixed = TRUE)[[1L]]
		baseline$public_methods[[row]] <- paste(sort(unique(c(pub, paste0("get_last_fit_diagnostics@", cls)))), collapse = "|")
		gained <- c("solver_diagnostics_record", "solver_nonestimable_reason")
		if (cls == "InferenceOrdinalStereotypeLogitRegr") gained <- c(gained, "stereotype_classify_fit")
		priv <- strsplit(baseline$private_methods[[row]], "|", fixed = TRUE)[[1L]]
		baseline$private_methods[[row]] <- paste(sort(unique(c(priv, paste0(gained, "@", cls)))), collapse = "|")
	}
	# DECISION-v1.1.0-TODO-321 (owner 2026-12-14): use_rcpp and the R-package engines it selected were removed, with
	# their private helpers: the KK GLMM glmmTMB fit (shared_glmm_tmb, fit_glmm; 3 classes), the KK CLMM ordinal::clmm
	# fit (shared_clmm, fit_clmm, fit_clm_fallback; 4 classes), the count KK GLMM glmmTMB-only weighted alias
	# (compute_weighted_glmm_bootstrap_estimate_generic), the KK robust MASS warning predicate
	# (is_rlm_nonconvergence_warning; 2 classes) and the stratified Cox survival::coxph() formula fit
	# (fit_cox_with_formula, format_mod_output, cox_partial_likelihood_fit_with_formula). Reviewed removal, 24 rows.
	todo321_gone <- c("shared_glmm_tmb", "fit_glmm", "shared_clmm", "fit_clmm", "fit_clm_fallback",
		"compute_weighted_glmm_bootstrap_estimate_generic", "is_rlm_nonconvergence_warning", "fit_cox_with_formula",
		"format_mod_output", "cox_partial_likelihood_fit_with_formula")
	todo321_n <- 0L
	baseline$private_methods <- vapply(baseline$private_methods, function(p) {
		x <- strsplit(p, "|", fixed = TRUE)[[1L]]
		drop <- sub("@.*$", "", x) %in% todo321_gone
		todo321_n <<- todo321_n + sum(drop)
		paste(x[!drop], collapse = "|")
	}, character(1L), USE.NAMES = FALSE)
	expect_identical(todo321_n, 24L, info = "DECISION-v1.1.0-TODO-321")
	# v1.1.0-TODO-321 (second pass, 2026-12-14): the KK GLMM weighted (bootstrap) refits are native only, so their
	# glmmTMB helpers were removed: the KKGLMM mixin's glmm_predictors_df_candidates, fit_glmm_on_data,
	# fit_weighted_glmm_on_data, .is_usable_glmm_fit and the hosts' glmm_family hook (3 classes x 5), and the KK
	# hurdle-Poisson IVWC's fit_hurdle_for_matched_pairs_glmm_tmb / build_glmm_formula. Reviewed removal, 17 rows.
	todo321b_gone <- c("glmm_predictors_df_candidates", "fit_glmm_on_data", "fit_weighted_glmm_on_data",
		".is_usable_glmm_fit", "glmm_family", "fit_hurdle_for_matched_pairs_glmm_tmb", "build_glmm_formula")
	todo321b_n <- 0L
	baseline$private_methods <- vapply(baseline$private_methods, function(p) {
		x <- strsplit(p, "|", fixed = TRUE)[[1L]]
		drop <- sub("@.*$", "", x) %in% todo321b_gone
		todo321b_n <<- todo321b_n + sum(drop)
		paste(x[!drop], collapse = "|")
	}, character(1L), USE.NAMES = FALSE)
	expect_identical(todo321b_n, 17L, info = "v1.1.0-TODO-321 KK GLMM glmmTMB helpers")
	# Reviewed deltas of 2026-12-13..16 (checked 2026-12-18 against each commit and its TODO; each count pinned):
	# (1) DECISION-v1.1.0-TODO-325 (352478dc): the per-object optimizer tolerance. Inference gained the public
	#     get_convergence_tol() / set_convergence_tol() and the private clear_convergence_dependent_state(), so every
	#     concrete class has them on the Inference host: 2 x 106 public rows, 106 private rows.
	reviewed_public_gain <- function(baseline, names, rows, label) {
		live_by_class <- stats::setNames(strsplit(actual$public_methods, "|", fixed = TRUE), actual$class)
		n <- 0L
		baseline$public_methods <- vapply(seq_len(nrow(baseline)), function(i) {
			x <- strsplit(baseline$public_methods[[i]], "|", fixed = TRUE)[[1L]]
			live <- live_by_class[[baseline$class[[i]]]] %||% character()
			gained <- setdiff(live[sub("@.*$", "", live) %in% names], x)
			n <<- n + length(gained)
			paste(sort(unique(c(x, gained))), collapse = "|")
		}, character(1L))
		expect_identical(n, as.integer(rows), info = label)
		baseline
	}
	# A reviewed removal: the listed private names leave every class that had them, on whatever host; count pinned.
	reviewed_loss <- function(baseline, names, rows, label) {
		n <- 0L
		baseline$private_methods <- vapply(baseline$private_methods, function(p) {
			x <- strsplit(p, "|", fixed = TRUE)[[1L]]
			drop <- sub("@.*$", "", x) %in% names
			n <<- n + sum(drop)
			paste(x[!drop], collapse = "|")
		}, character(1L), USE.NAMES = FALSE)
		expect_identical(n, as.integer(rows), info = label)
		baseline
	}
	baseline <- reviewed_public_gain(baseline, c("get_convergence_tol", "set_convergence_tol"), 212L, "DECISION-v1.1.0-TODO-325")
	baseline <- reviewed_gain(baseline, "clear_convergence_dependent_state", 106L, "DECISION-v1.1.0-TODO-325")
	# (2) v1.1.0-TODO-294 (hc_sandwich_standard_errors_all_classes.md TODO-5 / TODO-10..12; 825003a9, 061fcf7b, cdcd1c1b):
	#     the HC / CR Wald parts of the cluster (31) and likelihood (20) tiers, the default-availability hook of the
	#     zero-augmented, partial proportional odds and Cox classes (5) and InferenceCountRobustPoisson's sandwich
	#     call notices (DECISION-v1.0.7-TODO-235; 1). 57 rows.
	baseline <- reviewed_gain(baseline, c("wald_cluster_parts", "wald_likelihood_parts", "wald_sandwich_default_unavailable",
		"wald_sandwich_call_notices"), 57L, "v1.1.0-TODO-294 tiers 3-4")
	# (3) v1.0.7-TODO-21 (f0bc7378 / 7d90b3a9): the KK conditional-logit GLMM reservoir logit is solved natively,
	#     polished and checked for stationarity (3 names x 3 classes), and DECISION-v1.1.0-TODO-325c (061fcf7b): its
	#     joint-likelihood divergence check (3 classes). 12 rows, on InferenceAbstractKKCondLogitGLMM.
	baseline <- reviewed_gain(baseline, c("clogit_reservoir_logit_is_stationary", "polish_clogit_reservoir_logit",
		"solve_clogit_reservoir_logit_native", "joint_likelihood_treatment_diverged"), 12L, "v1.0.7-TODO-21 + DECISION-v1.1.0-TODO-325c")
	# (4) v1.0.6-TODO-238 (DECISION-v1.0.6-TODO-238 (b); 352478dc): the sigma_b = 0 kernel arguments for a design with
	#     no matched pair: clmm_sigma_zero_args (4 KK CLMM classes) and glmm_sigma_zero_args (InferenceOrdinalKKGLMM). 5 rows.
	baseline <- reviewed_gain(baseline, c("clmm_sigma_zero_args", "glmm_sigma_zero_args"), 5L, "v1.0.6-TODO-238")
	# (5) v1.1.0-TODO-321 (DECISION-v1.1.0-TODO-321c; 239dc517, a0609284): native replacements of the R-package fits:
	#     the zero-augmented weighted refit (3), the ordinal KK GLMM weighted refit (1), the native ordinal GEE's summary
	#     table (DECISION-v1.1.0-TODO-294y; 1) and the native Kaplan-Meier median limits of InferenceSurvivalKMDiff (1).
	#     6 rows. The R helpers they replace go below.
	baseline <- reviewed_gain(baseline, c("fit_zero_augmented_weighted_native", "weighted_ordinal_glmm_fit",
		"ordinal_gee_summary_table", "km_median_bc_arms"), 6L, "v1.1.0-TODO-321 native fits")
	# (6) v1.1.0-TODO-303 (cdcd1c1b): InferenceIncidKKNewcombeRiskDiff combines the Newcombe intervals by MOVER
	#     (newcombe_counts, newcombe_mover, newcombe_mover_pval; 3 rows) instead of its IVWC pooling (pool_estimates_ivwc
	#     removed below).
	baseline <- reviewed_gain(baseline, c("newcombe_counts", "newcombe_mover", "newcombe_mover_pval"), 3L, "v1.1.0-TODO-303")
	baseline <- reviewed_loss(baseline, "pool_estimates_ivwc", 1L, "v1.1.0-TODO-303")
	# (7) v1.1.0-TODO-321 removals (239dc517, a0609284): the pscl / glmmTMB model-frame and fit helpers of the
	#     zero-augmented count classes (za_family 6, build_formula_from_matrix 4, build_component_frame 3,
	#     fit_zero_augmented_model 3, build_hurdle_frame 1), the R conditional-Poisson likelihood pieces of
	#     InferenceCountKKCondPoissonOneLik (2) and the survival::survreg fallback of InferenceSurvivalKKWeibullMarginal (1).
	#     20 rows.
	baseline <- reviewed_loss(baseline, c("za_family", "build_formula_from_matrix", "build_component_frame", "fit_zero_augmented_model",
		"build_hurdle_frame", "weighted_cpoisson_neg_loglik", "weighted_cpoisson_score", "fit_weibull_marginal_survreg"), 20L,
		"v1.1.0-TODO-321 R helpers removed")
	# (8) a0609284: InferenceAsymp's invert_ci_to_find_two_sided_pval_for_treatment_effect() (a root search for the alpha
	#     whose Wald interval ends at delta) was removed; its one caller, InferenceSurvivalLogRank, now computes that
	#     p-value in closed form (compute_z_or_t_two_sided_pval_from_s_and_df()). 95 rows.
	baseline <- reviewed_loss(baseline, "invert_ci_to_find_two_sided_pval_for_treatment_effect", 95L, "a0609284 closed-form Wald p-value")
	# v1.2.0-TODO-281 (2026-12-14): the KK rank regression moved from aftgee::aftsrr() to EDI's native Gehan kernel.
	# (1) InferenceSurvivalKKRankRegrIVWC: aftsrr_for_matched_pairs() / aftsrr_for_reservoir() became
	#     rank_fit_for_matched_pairs() / rank_fit_for_reservoir() over a shared rank_fit_part(), on the class's own
	#     host. 2 rows out, 3 in.
	# (2) the new class InferenceSurvivalKKRankRegrOneLik: one row, composed exactly as
	#     InferenceSurvivalKKWeibullMarginal with its leaf component SurvivalKKRankRegrOneLik; it is not in the
	#     frozen baseline, so it is checked here and then set aside.
	rr_cls <- "InferenceSurvivalKKRankRegrIVWC"
	rr_row <- which(baseline$class == rr_cls)
	rr <- strsplit(baseline$private_methods[[rr_row]], "|", fixed = TRUE)[[1L]]
	rr_gone <- paste0(c("aftsrr_for_matched_pairs", "aftsrr_for_reservoir"), "@", rr_cls)
	expect_true(all(rr_gone %in% rr))
	rr_added <- paste0(c("rank_fit_part", "rank_fit_for_matched_pairs", "rank_fit_for_reservoir"), "@", rr_cls)
	baseline$private_methods[[rr_row]] <- paste(sort(unique(c(setdiff(rr, rr_gone), rr_added))), collapse = "|")
	onelik_row <- which(actual$class == "InferenceSurvivalKKRankRegrOneLik")
	expect_length(onelik_row, 1L)
	wm_components <- strsplit(actual$components[[which(actual$class == "InferenceSurvivalKKWeibullMarginal")]], "|", fixed = TRUE)[[1L]]
	expect_identical(strsplit(actual$components[[onelik_row]], "|", fixed = TRUE)[[1L]],
		sub("^SurvivalKKWeibullMarginal$", "SurvivalKKRankRegrOneLik", wm_components))
	actual <- actual[-onelik_row, , drop = FALSE]
	# v1.0.7-TODO-271 (444db56f, 2026-12-22) added the private helper
	# continue_capped_log_binomial_fit on InferenceIncidLogBinomial: a null fit that
	# stops at the kernel's iteration cap continues with a larger budget. Reviewed
	# additive delta on its own host (owner approval 2026-12-23).
	capped_row <- which(baseline$class == "InferenceIncidLogBinomial")
	capped_methods <- strsplit(baseline$private_methods[[capped_row]], "|", fixed = TRUE)[[1L]]
	expect_false("continue_capped_log_binomial_fit@InferenceIncidLogBinomial" %in% capped_methods)
	baseline$private_methods[[capped_row]] <- paste(sort(unique(c(capped_methods,
		"continue_capped_log_binomial_fit@InferenceIncidLogBinomial"))), collapse = "|")
	rownames(actual) <- rownames(baseline) <- NULL
	expect_identical(nrow(actual), 106L)
	expect_identical(actual$class, baseline$class)
	new_components <- strsplit(actual$components, "|", fixed = TRUE)
	old_components <- strsplit(baseline$components, "|", fixed = TRUE)
	has_core <- vapply(new_components, function(x) "ResamplingCore" %in% x, logical(1L))
	expect_identical(sum(has_core), 103L)
	expect_identical(sort(actual$class[!has_core]), sort(todo97_no_core))
	without_core <- lapply(new_components, setdiff, "ResamplingCore")
	reordered <- actual$class %in% todo97_reordered
	expect_identical(without_core[!reordered], old_components[!reordered])
	expect_identical(lapply(without_core[reordered], sort), lapply(old_components[reordered], sort))
	expect_false(any(mapply(identical, without_core[reordered], old_components[reordered])),
		info = "a listed reordered class is back in its old order; drop it from todo97_reordered")
	actual$components <- baseline$components <- NULL
	# v1.0.7-TODO-186 (2026-12-24): the no-width bootstrap interval check became the shared private helper
	# bootstrap_confidence_interval_degenerate of the nonparametric bootstrap, on every class that has one.
	baseline <- reviewed_gain(baseline, "bootstrap_confidence_interval_degenerate", 101L, "v1.0.7-TODO-186")
	# v1.0.7-TODO-185 (2026-12-24) added weighted_gee_bootstrap_se, the reweighted refit's standard error for the
	# studentized Bayesian bootstrap, beside fit_weighted_gee_with_fallback. Reviewed additive delta on that host.
	baseline$private_methods <- vapply(baseline$private_methods, function(s) {
		x <- strsplit(s, "|", fixed = TRUE)[[1L]]
		anchor <- grep("^fit_weighted_gee_with_fallback@", x, value = TRUE)
		if (!length(anchor)) return(s)
		paste(sort(unique(c(x, sub("^[^@]*", "weighted_gee_bootstrap_se", anchor[1L])))), collapse = "|")
	}, character(1L), USE.NAMES = FALSE)
	expect_identical(actual, baseline)
	invisible(TRUE)
}
