#!/usr/bin/env Rscript
# v1.1.0-TODO-299 (unified_procedure_api.md §14, R7): verb-keyed golden snapshot. Every case of the
# 1.0.x corpus (capture_unified_api_golden_1_0_x.R, captured 2026-12-04 through the old per-procedure
# methods, kept as the historical record in unified_api_golden.rds) is translated once, through the
# old -> new migration map (R/EDI/inst/extdata/unified_api_migration_map.csv), into the verb call that
# replaced it (compute_estimate / compute_se / compute_pval / compute_ci with an explicit procedure
# spec), stored as R code in the plan, run on the same fixture with the same seed, and keyed by the
# spec the verb resolved (procedure key + printed spec + estimand + per-call arguments). The result is
# the baseline for Phase 5 and later items (v1.2.0-TODO-204, -208, -269), which change verb values on
# purpose and compare against this snapshot, not the 1.0.x one.
#
# `compare` checks the verb snapshot against the 1.0.x snapshot under the D2 rule
# (compare_to_unified_api_golden.R) with the accepted exceptions (accepted_golden_exceptions.csv).
#
# Nothing under R/EDI is changed. EDI is loaded with pkgload::load_all(compile = FALSE) from the
# working tree (never compiled here).
#
# Usage (always capped at 2 cores; see README.md):
#   Rscript capture_unified_api_golden.R plan    [--out DIR] [--classes A,B]
#   Rscript capture_unified_api_golden.R run     [--out DIR] --shard k --nshards K [--budget-sec S]
#   Rscript capture_unified_api_golden.R rerun   [--out DIR] --frac 0.05 [--budget-sec S]
#   Rscript capture_unified_api_golden.R redo    [--out DIR] --ids-file F
#   Rscript capture_unified_api_golden.R merge   [--out DIR]
#   Rscript capture_unified_api_golden.R compare [--out DIR]
# (run_unified_api_golden.sh drives plan -> shards -> rerun -> merge -> compare.)
#
# Each case is computed on a FRESH inference object (built on a design rebuilt deterministically
# from a fixed seed), then set.seed(seed) and $set_seed(seed) immediately before the verb call. The
# Monte Carlo specs carry the same seed explicitly (as the Phase 1 gate did), so every case is
# independent of every other case and of the order they run in.

# compile = FALSE, explicitly, always (EDI/CLAUDE.md). Skipped when EDI is already loaded (e.g.
# when compare_to_unified_api_golden.R sources this file inside a later phase's session).
if (!("EDI" %in% loadedNamespaces())) {
	suppressPackageStartupMessages({
		pkgload::load_all("/home/kapelner/workspace/EDI/R/EDI", compile = FALSE, quiet = TRUE, export_all = FALSE)
	})
}

`%||%` = function(x, y) if (is.null(x)) y else x

GOLDEN_DIR_DEFAULT = "/home/kapelner/workspace/EDI/R/package_tests/unified_api_golden"
GOLDEN_SEED = 20261204L          # seed set before every call
GOLDEN_DESIGN_SEED = 20261205L   # seed used to build every fixture design
GOLDEN_N = 48L                   # subjects per design (divisible by 2, 4, 6, 8: blocks work)
GOLDEN_B = 49L                   # bootstrap-family replicates (B)
GOLDEN_R = 99L                   # randomization draws (r)
GOLDEN_R_DISTR = 49L             # draws for approximate_*_distribution_* calls
GOLDEN_DELTA_ALT = 0.25          # the one nonzero delta used for p-values
GOLDEN_TIME_LIMIT = as.numeric(Sys.getenv("EDI_GOLDEN_TIME_LIMIT", "60"))          # seconds per call (setTimeLimit, elapsed)
EN = asNamespace("EDI")

# ---------------------------------------------------------------------------------------------
# Thread / core caps (owner: every agent run at 2 cores; each worker process uses one).
# ---------------------------------------------------------------------------------------------
golden_cap_threads = function() {
	Sys.setenv(OMP_NUM_THREADS = "1", OPENBLAS_NUM_THREADS = "1", MKL_NUM_THREADS = "1")
	invisible(suppressMessages(try(EN$set_num_cores(1L), silent = TRUE)))
	invisible(suppressMessages(try(EN$set_package_threads(1L), silent = TRUE)))
}

# ---------------------------------------------------------------------------------------------
# Fixture designs. One builder, keyed by (response_type, kind); deterministic from
# GOLDEN_DESIGN_SEED. kinds: ibcrd, bernoulli, kk14, kk21, blocking; suffixes "_uncens"
# (survival without censoring) and "_endpoints" (proportion with exact 0 / 1 values).
# ---------------------------------------------------------------------------------------------
golden_covariates = function(n) {
	set.seed(GOLDEN_DESIGN_SEED)
	data.frame(
		x1 = round(stats::rnorm(n), 6),
		x2 = rep(c(0, 1, 1, 0), length.out = n),
		stratum = factor(rep(c("a", "b"), each = n / 2L))
	)
}

golden_responses = function(response_type, w01, X, variant = "") {
	n = length(w01)
	set.seed(GOLDEN_DESIGN_SEED + 1L)
	if (response_type == "continuous") {
		y = 1 + 0.5 * w01 + 0.4 * X$x1 - 0.3 * X$x2 + stats::rnorm(n, sd = 0.8)
		return(list(y = round(y, 6), dead = rep(1, n)))
	}
	if (response_type == "incidence") {
		y = stats::rbinom(n, 1, stats::plogis(-0.2 + 0.7 * w01 + 0.5 * X$x1))
		return(list(y = y, dead = rep(1, n)))
	}
	if (response_type == "count") {
		y = stats::rpois(n, exp(0.3 + 0.4 * w01 + 0.3 * X$x1))
		return(list(y = y, dead = rep(1, n)))
	}
	if (response_type == "proportion") {
		y = stats::plogis(-0.2 + 0.5 * w01 + 0.3 * X$x1 + stats::rnorm(n, sd = 0.4))
		y = round(pmin(0.98, pmax(0.02, y)), 6)
		if (identical(variant, "endpoints")) { y[c(3, 11, 19)] = 0; y[c(6, 14, 22)] = 1 }
		return(list(y = y, dead = rep(1, n)))
	}
	if (response_type == "ordinal") {
		eta = 0.6 * w01 + 0.5 * X$x1 - 0.3 * X$x2
		u = stats::rlogis(n)
		y = as.integer(cut(eta + u, breaks = c(-Inf, -0.8, 0.3, 1.3, Inf), labels = FALSE))
		return(list(y = y, dead = rep(1, n)))
	}
	if (response_type == "survival") {
		t_lat = stats::rexp(n, rate = exp(-0.3 - 0.4 * w01 + 0.2 * X$x1))
		if (identical(variant, "uncens")) return(list(y = round(t_lat, 6), dead = rep(1, n)))
		cens = stats::rexp(n, rate = 0.25)
		return(list(y = round(pmin(t_lat, cens), 6), dead = as.integer(t_lat <= cens)))
	}
	stop("unknown response_type ", response_type)
}

golden_add_responses = function(des, resp, sequential) {
	if (sequential || any(resp$dead == 0)) {
		for (i in seq_along(resp$y)) {
			if (resp$dead[i] == 1) des$add_one_subject_response(i, y = resp$y[i])
			else des$add_one_subject_response(i, y_L = resp$y[i], y_R = Inf)
		}
	} else {
		des$add_all_subject_responses(resp$y)
	}
}

golden_build_design = function(response_type, kind) {
	parts = strsplit(kind, "_", fixed = TRUE)[[1]]
	base = parts[1]; variant = if (length(parts) > 1) parts[2] else ""
	n = GOLDEN_N
	X = golden_covariates(n)
	set.seed(GOLDEN_DESIGN_SEED)
	sequential = base %in% c("kk14", "kk21")
	des = switch(base,
		ibcrd = EN$DesignFixediBCRD$new(response_type = response_type, n = n, seed = GOLDEN_DESIGN_SEED, design_formula = ~ x1 + x2),
		bernoulli = EN$DesignFixedBernoulli$new(response_type = response_type, n = n, seed = GOLDEN_DESIGN_SEED, design_formula = ~ x1 + x2),
		blocking = EN$DesignFixedBlocking$new(strata_cols = "stratum", response_type = response_type, n = n, seed = GOLDEN_DESIGN_SEED),
		kk14 = EN$DesignSeqOneByOneKK14$new(response_type = response_type, n = n, seed = GOLDEN_DESIGN_SEED, design_formula = ~ x1 + x2),
		kk21 = EN$DesignSeqOneByOneKK21$new(response_type = response_type, n = n, seed = GOLDEN_DESIGN_SEED, design_formula = ~ x1 + x2),
		stop("unknown design kind ", kind)
	)
	if (sequential) {
		for (i in seq_len(n)) des$add_one_subject_to_experiment_and_assign(X[i, , drop = FALSE])
	} else {
		des$add_all_subjects_to_experiment(X)
		des$assign_w_to_all_subjects()
	}
	w01 = as.integer(des$get_w() == 1)
	golden_add_responses(des, golden_responses(response_type, w01, X, variant), sequential)
	des
}

golden_design_signature = function(des) {
	digest::digest(list(des$get_y(), des$get_w(), des$get_y_L(), des$get_y_R()), algo = "md5")
}

GOLDEN_DESIGN_CACHE = new.env()
golden_get_design = function(response_type, kind) {
	key = paste(response_type, kind, sep = "__")
	if (!exists(key, envir = GOLDEN_DESIGN_CACHE, inherits = FALSE)) {
		assign(key, golden_build_design(response_type, kind), envir = GOLDEN_DESIGN_CACHE)
	}
	get(key, envir = GOLDEN_DESIGN_CACHE, inherits = FALSE)
}

# Candidate design kinds for a class / response type, in preference order. The first one the
# class constructs on and estimates on is used.
golden_design_candidates = function(meta, response_type) {
	if (isTRUE(meta$requires_kk_matching_design)) {
		k = c("kk14", "kk21")
	} else if (isTRUE(meta$requires_blocking_design)) {
		k = c("blocking")
	} else {
		k = c("ibcrd", "bernoulli", "kk14", "blocking")
	}
	if (response_type == "survival") k = c(k, paste0(k, "_uncens"))
	if (response_type == "proportion") k = c(k, paste0(k, "_endpoints"))
	unique(k)
}

# ---------------------------------------------------------------------------------------------
# Building an inference object for a case.
# ---------------------------------------------------------------------------------------------
golden_new_inference = function(class_name, des) {
	gen = get(class_name, envir = EN)
	args = list(des_obj = des)
	if (class_name == "InferenceRandCustom") {
		args$custom_randomization_statistic_function = function(y, w, dead) mean(y[w == 1]) - mean(y[w == 0])
	}
	inf = do.call(gen$new, args)
	try(inf$num_cores <- 1L, silent = TRUE)
	inf
}

GOLDEN_KNOWN_RX = "^(compute_|approximate_randomization_distribution_beta_hat_T$)"

safe = function(expr, default = NULL) tryCatch(expr, error = function(e) default)

golden_args_str = function(args) {
	if (!length(args)) return("")
	paste(vapply(names(args), function(nm) {
		v = args[[nm]]
		paste0(nm, "=", if (is.null(v)) "NULL" else paste(deparse(v), collapse = ""))
	}, character(1)), collapse = ", ")
}

# Small resampling sizes and show_progress = FALSE. Decided by method name (not formals(): methods

# The 1.0.x setters (set_testing_type() and friends) were removed in Phase 4; a verb case carries
# their values as verb arguments / spec arguments instead. Kept so 1.0.x-era callers fail loudly.
GOLDEN_SETTER_ORDER = c("estimand", "estimate_type", "information_preference", "testing_type")
golden_apply_setters = function(inf, setters) {
	if (length(setters)) stop("the 1.0.x setters were removed in v1.1.0 (v1.1.0-TODO-299 Phase 4); ",
		"translate them with golden_verb_call() (see capture_unified_api_golden_1_0_x.R for the 1.0.x capture)")
	inf
}

# ---------------------------------------------------------------------------------------------
# Translation of a 1.0.x case into its verb call (the rules of the Phase 1 gate,
# gate_unified_api_phase1.R, which now calls this). Returns the call as R code, so the plan is
# self-contained and readable: the old method name only survives as the case's `legacy_method`.
# ---------------------------------------------------------------------------------------------
GOLDEN_MIGRATION_MAP_FILE = "/home/kapelner/workspace/EDI/R/EDI/inst/extdata/unified_api_migration_map.csv"
golden_migration_map = local({
	cache = NULL
	function() {
		if (is.null(cache)) cache <<- utils::read.csv(GOLDEN_MIGRATION_MAP_FILE, stringsAsFactors = FALSE, na.strings = character())
		cache
	}
})
GOLDEN_MC_FAMILIES = c("bootstrap", "param_bootstrap", "subsampling", "randomization", "rand_bootstrap", "asymp")

golden_parse_arg_map = function(s) {
	if (!nzchar(s)) return(list())
	parts = strsplit(strsplit(s, ";", fixed = TRUE)[[1]], "=", fixed = TRUE)
	stats::setNames(lapply(parts, `[`, 2L), vapply(parts, `[`, character(1), 1L))
}

# A target may carry a value map in brackets, `where:what[old->new|old->new]`. `new` is a literal
# value, or `spec:<arg>` to route that value to another spec argument.
golden_split_value_map = function(target) {
	m = regmatches(target, regexec("^([^\\[]*)\\[(.*)\\]$", target))[[1]]
	if (!length(m)) return(list(target = target, map = NULL))
	pairs = strsplit(strsplit(m[3L], "|", fixed = TRUE)[[1]], "->", fixed = TRUE)
	list(target = m[2L], map = stats::setNames(vapply(pairs, `[`, character(1), 2L), vapply(pairs, `[`, character(1), 1L)))
}

# A call to a constructor with literal arguments: f(a = 1, b = "x").
golden_ctor_call = function(fname, args) as.call(c(list(as.name(fname)), args))

#' The verb call replacing 1.0.x golden case `case` on an object whose class support is `sup`
#' (`edi_unified_class_support(inf)`). Returns list(call = <inf$verb(...) call>, post = "value" |
#' "draws" | "bias", family).
golden_verb_call = function(case, sup) {
	`%||%` = function(x, y) if (is.null(x)) y else x
	map = golden_migration_map()
	row = map[map$old_method == case$method & map$kind == "method", , drop = FALSE]
	if (nrow(row) != 1L) stop("no migration-map row for ", case$method)
	am = golden_parse_arg_map(row$arg_map)
	spec_args = if (nzchar(row$spec_fixed)) as.list(parse(text = paste0("list(", row$spec_fixed, ")"))[[1]])[-1L] else list()
	verb_args = list(); ctrl_args = list(); passthrough = list(); ctrl_numerics = list()
	for (nm in names(case$args)) {
		vm = golden_split_value_map(am[[nm]] %||% "unmapped")
		target = vm$target
		val = case$args[[nm]]
		where = sub(":.*$", "", target); what = sub("^[^:]*:", "", target)
		if (!is.null(vm$map) && is.character(val) && length(val) == 1L && val %in% names(vm$map)) {
			new_val = vm$map[[val]]
			if (startsWith(new_val, "spec:")) what = sub("^spec:", "", new_val) else val = new_val
		}
		if (where == "spec") {
			if (is.null(val)) next
			spec_args[[what]] = val
		} else if (where == "spec_se") {
			spec_args$se = golden_ctor_call("edi_jackknife", stats::setNames(list(val), what))
		} else if (where == "verb") {
			verb_args[what] = list(val)
		} else if (where == "control" && startsWith(what, "numerics$")) {
			ctrl_numerics[[sub("^numerics\\$", "", what)]] = val
		} else if (where == "control") {
			ctrl_args[[what]] = val
		} else if (where == "passthrough") {
			passthrough[[nm]] = val
		} else if (where %in% c("drop", "dropped")) {
			next
		} else {
			stop("argument `", nm, "` of ", case$method, " has no target in the migration map (", target, ")")
		}
	}
	setters = case$setters
	if (!is.null(setters$estimate_type)) verb_args$estimate_type = setters$estimate_type
	if (!is.null(setters$estimand)) verb_args$estimand = setters$estimand
	family = row$family
	if (identical(family, "asymp_switch")) {
		tt = setters$testing_type %||% "wald"
		if (identical(tt, "wald")) {
			family = if (isTRUE(sup$asymp_native)) "asymp" else "wald"
			if (identical(family, "asymp")) spec_args$test = "native"
		} else {
			family = "asymp"; spec_args$test = tt
		}
	}
	if (!is.null(setters$information_preference) && family %in% c("wald", "asymp")) {
		spec_args$information = if (identical(setters$information_preference, "auto")) "adaptive" else setters$information_preference
	}
	if (family %in% GOLDEN_MC_FAMILIES) spec_args$seed = case$seed
	if (length(ctrl_numerics)) ctrl_args$numerics = golden_ctor_call("edi_numerics", ctrl_numerics)
	ctrl = golden_ctor_call("edi_control", ctrl_args)
	# DECISION-v1.1.0-TODO-299l: on a class whose old delta was on a ratio scale (no-effect value 1), the
	# verb's delta is the shift from no effect: old delta = 1 -> 0; any other old value is refused.
	# Only for old methods whose delta defaulted to NULL (resolved by default_null_value()).
	if (!is.null(verb_args$delta)) {
		d = sup$method_defaults[[EN$edi_procedure_key_of_legacy(case$method)]]
		if ("delta" %in% names(d) && is.null(d[["delta"]])) {
			verb_args$delta = verb_args$delta - (sup$no_effect_by_estimand[[verb_args$estimand %||% "conditional"]] %||% 0)
		}
	}
	spec = if (!nzchar(family)) NULL else golden_ctor_call(get("EDI_UNIFIED_FAMILY_SCHEMA", envir = EN)[[family]]$constructor, spec_args)
	verb_fn = function(name) call("$", as.name("inf"), as.name(name))
	cl = switch(row$verb,
		estimate = {
			if (identical(case$method, "compute_estimate")) {
				as.call(c(list(verb_fn("compute_estimate")), list(estimate_type = verb_args$estimate_type %||% "auto",
					estimand = verb_args$estimand %||% "auto", control = ctrl)))
			} else {
				et = if (identical(family, "param_bootstrap")) "param_bootstrap" else "jackknife_bc"
				as.call(c(list(verb_fn("compute_estimate")), list(estimate_type = et, estimand = verb_args$estimand %||% "auto",
					procedure = spec, control = ctrl)))
			}
		},
		se = as.call(c(list(verb_fn("compute_se")), list(procedure = spec, estimate_type = verb_args$estimate_type %||% "auto",
			estimand = verb_args$estimand %||% "auto", control = ctrl))),
		pval = as.call(c(list(verb_fn("compute_pval")), verb_args, list(procedure = spec, control = ctrl))),
		ci = as.call(c(list(verb_fn("compute_ci")), verb_args, list(procedure = spec, control = ctrl))),
		sensitivity = as.call(c(list(verb_fn("get_subsampling_sensitivity")), list(procedure = spec, control = ctrl), passthrough)),
		stop("unknown verb ", row$verb))
	list(call = cl, post = row$result, family = family)
}

# The verb call as the user writes it, with the accessor that extracts the recorded part.
golden_wrap_post = function(cl, post) switch(post %||% "value", draws = call("resampled_draws", cl), bias = call("estimated_bias", cl), cl)

golden_call_text = function(cl) paste(deparse(cl, width.cutoff = 500L, control = c("keepNA", "keepInteger", "niceNames")), collapse = " ")

# Evaluate a verb call on `inf` (the constructors resolve from the attached / namespace EDI).
golden_eval_verb_call = function(cl, inf) eval(cl, envir = list(inf = inf), enclos = EN)

golden_post = function(res, post) switch(post %||% "value", draws = resampled_draws(res), bias = estimated_bias(res), res)

# The key of a verb result: the spec the verb resolved (procedure key + printed spec), the resolved
# estimand spec and the per-call arguments the result records.
golden_resolved_key = function(res) {
	sp = attr(res, "spec", exact = TRUE)
	if (is.null(attr(res, "quantity", exact = TRUE)) && !inherits(sp, "edi_spec")) return(NA_character_)
	pk = if (inherits(sp, "edi_spec")) attr(sp, "procedure_key", exact = TRUE) %||% "" else "estimate"
	sp_txt = if (inherits(sp, "edi_spec")) paste(utils::capture.output(print(sp)), collapse = " ") else "point estimate (no procedure)"
	es = attr(res, "estimand_spec", exact = TRUE)
	es_txt = if (is.null(es)) "" else paste(utils::capture.output(print(es)), collapse = " ")
	extra = attributes(res)[intersect(c("quantity", "alpha", "delta", "alternative", "estimate_type"), names(attributes(res)))]
	extra_txt = paste(vapply(names(extra), function(n) paste0(n, "=", paste(format(extra[[n]], digits = 15), collapse = ",")), character(1)), collapse = "; ")
	paste(pk, sp_txt, es_txt, extra_txt, sep = " | ")
}

golden_case_key = function(cs) {
	paste(cs$class, cs$response_type, cs$design_kind, cs$verb_call_text, sep = " | ")
}

# ---------------------------------------------------------------------------------------------
# Plan: every 1.0.x case that was run (ok / error) or refused by the capability registry
# (unsupported), translated into its verb call. Cases the 1.0.x capture skipped for time are not
# planned (no reference value).
# ---------------------------------------------------------------------------------------------
GOLDEN_LEGACY_RDS = "/home/kapelner/workspace/EDI/R/package_tests/unified_api_golden/unified_api_golden.rds"
golden_plan = function(out_dir, class_filter = NULL) {
	golden_cap_threads()
	legacy = readRDS(GOLDEN_LEGACY_RDS)
	idx = legacy$index[legacy$index$status %in% c("ok", "error", "unsupported"), , drop = FALSE]
	if (length(class_filter)) idx = idx[idx$class %in% class_filter, , drop = FALSE]
	all_cases = list(); sup_cache = list(); untranslated = character()
	for (id in idx$case_id) {
		cs = legacy$cases[[id]]
		fx = paste(cs$class, cs$response_type, cs$design_kind)
		if (is.null(sup_cache[[fx]])) {
			des = golden_get_design(cs$response_type, cs$design_kind)
			if (!identical(golden_design_signature(des), cs$design_signature)) stop("fixture design changed: ", fx)
			inf = suppressWarnings(golden_new_inference(cs$class, des))
			sup_cache[[fx]] = EN$edi_unified_class_support(inf)
		}
		tr = tryCatch(golden_verb_call(cs, sup_cache[[fx]]), error = function(e) e)
		if (inherits(tr, "error")) { untranslated = c(untranslated, sprintf("%s %s: %s", id, cs$method, conditionMessage(tr))); next }
		vc = list(class = cs$class, response_type = cs$response_type, design_kind = cs$design_kind,
			design_signature = cs$design_signature, seed = cs$seed,
			verb_call = tr$call, verb_call_text = golden_call_text(golden_wrap_post(tr$call, tr$post)), post = tr$post, family = tr$family,
			legacy_case_id = id, legacy_status = legacy$results[[id]]$status %||% NA_character_,
			# the 1.0.x method and arguments, kept for run-order priority, the D2 comparison's
			# Monte Carlo / integer rules and the cross-reference to the historical corpus
			method = cs$method, args = cs$args, setters = cs$setters)
		all_cases[[length(all_cases) + 1L]] = vc
	}
	keys = vapply(all_cases, golden_case_key, character(1))
	dup = duplicated(keys)
	if (any(dup)) cat(sprintf("[plan] %d 1.0.x cases map to an already planned verb call (kept once; legacy ids listed in `legacy_aliases`)\n", sum(dup)))
	aliases = split(vapply(all_cases, `[[`, character(1), "legacy_case_id"), keys)
	all_cases = all_cases[!dup]; keys = keys[!dup]
	ids = substr(vapply(keys, function(k) digest::digest(k, algo = "md5", serialize = FALSE), character(1)), 1, 16)
	stopifnot(!anyDuplicated(ids))
	for (i in seq_along(all_cases)) {
		all_cases[[i]]$case_id = unname(ids[i]); all_cases[[i]]$key = unname(keys[i])
		all_cases[[i]]$legacy_aliases = setdiff(aliases[[keys[i]]], all_cases[[i]]$legacy_case_id)
	}
	names(all_cases) = ids
	plan = list(
		created = format(Sys.time(), tz = "UTC", usetz = TRUE),
		edi_version = as.character(utils::packageVersion("EDI")),
		git_head = safe(system("git -C /home/kapelner/workspace/EDI rev-parse HEAD", intern = TRUE), NA_character_),
		constants = list(seed = GOLDEN_SEED, design_seed = GOLDEN_DESIGN_SEED, n = GOLDEN_N, B = GOLDEN_B,
		                 r = GOLDEN_R, r_distr = GOLDEN_R_DISTR, delta_alt = GOLDEN_DELTA_ALT, time_limit = GOLDEN_TIME_LIMIT),
		legacy_meta = legacy$meta,
		cases = all_cases,
		designs = legacy$designs,
		untranslated = untranslated
	)
	saveRDS(plan, file.path(out_dir, "plan_verbs.rds"))
	cat(sprintf("[plan] %d verb cases from %d 1.0.x cases; %d untranslated\n", length(all_cases), nrow(idx), length(untranslated)))
	if (length(untranslated)) writeLines(untranslated, file.path(out_dir, "work_verbs", "untranslated.txt"))
	invisible(plan)
}

# ---------------------------------------------------------------------------------------------
# Running one case.
# ---------------------------------------------------------------------------------------------
# ---------------------------------------------------------------------------------------------
# Wall-clock fields inside list results (e.g. compute_subsampling_sensitivity()$grid_table$elapsed_sec)
# are not results; they are dropped from every captured value (and by the comparator).
GOLDEN_TIMING_NAME_RX = "(^|\\.)(elapsed|elapsed_sec|time_sec|seconds|runtime)(\\[|$)"
golden_drop_timing = function(r) {
	if (length(r$value_names) && length(r$value_names) == length(r$value)) {
		keep = !grepl(GOLDEN_TIMING_NAME_RX, r$value_names)
		r$value = r$value[keep]; r$value_names = r$value_names[keep]
	}
	r
}

golden_flatten_value = function(v) {
	if (is.null(v)) return(list(value = numeric(), value_names = character(), value_kind = "NULL"))
	if (inherits(v, "R6")) return(list(value = numeric(), value_names = character(), value_kind = "R6"))
	if (is.numeric(v) || is.logical(v)) {
		return(list(value = as.numeric(v), value_names = names(v) %||% character(), value_kind = class(v)[1]))
	}
	if (is.list(v)) {
		# recursive walk keeping only numeric / logical leaves (data.frame columns included), so a
		# list with character parts (e.g. compute_subsampling_sensitivity()) keeps its numbers
		vals = numeric(); nms = character()
		walk = function(x, path) {
			if (is.list(x)) {
				nm = names(x) %||% rep("", length(x))
				for (i in seq_along(x)) walk(x[[i]], paste0(path, if (nzchar(path)) "." else "", if (nzchar(nm[i])) nm[i] else i))
			} else if (is.numeric(x) || is.logical(x)) {
				vals <<- c(vals, as.numeric(x))
				nms <<- c(nms, if (length(x) == 1L) path else paste0(path, "[", seq_along(x), "]"))
			}
		}
		walk(v, "")
		return(golden_drop_timing(list(value = vals, value_names = nms, value_kind = paste0("list:", class(v)[1]))))
	}
	list(value = numeric(), value_names = character(), value_kind = paste0("other:", class(v)[1]))
}

golden_run_case = function(cs) {
	t0 = proc.time()[["elapsed"]]
	warnings = character()
	status = "ok"; cond_class = NA_character_; cond_msg = NA_character_; val = NULL
	nonest = NA_character_; rkey = NA_character_
	des = golden_get_design(cs$response_type, cs$design_kind)
	sig = golden_design_signature(des)
	if (!identical(sig, cs$design_signature)) stop("design signature mismatch for ", cs$response_type, "/", cs$design_kind)
	try(des$.__enclos_env__$private$permutations_cache <- list(), silent = TRUE)
	res = withCallingHandlers(
		tryCatch({
			inf = golden_new_inference(cs$class, des)
			set.seed(cs$seed); inf$set_seed(cs$seed)
			sink(nullfile()); on.exit(sink(), add = TRUE)
			setTimeLimit(elapsed = GOLDEN_TIME_LIMIT, transient = TRUE)
			on.exit(setTimeLimit(elapsed = Inf), add = TRUE)
			r = golden_eval_verb_call(cs$verb_call, inf)
			k = safe(golden_resolved_key(r), NA_character_)
			v = golden_post(r, cs$post)
			setTimeLimit(elapsed = Inf)
			nonest = safe(if (isTRUE(inf$is_nonestimable())) as.character(inf$get_nonestimable_reason() %||% "nonestimable") else NA_character_, NA_character_)
			list(v = v, nonest = nonest, key = k)
		}, error = function(e) {
			try(setTimeLimit(elapsed = Inf), silent = TRUE)
			list(err = e)
		}),
		warning = function(w) {
			warnings <<- c(warnings, paste0(class(w)[1], ": ", substr(conditionMessage(w), 1, 300)))
			invokeRestart("muffleWarning")
		},
		message = function(m) invokeRestart("muffleMessage")
	)
	setTimeLimit(elapsed = Inf)
	if (!is.null(res$err)) {
		e = res$err
		msg = conditionMessage(e)
		status = if (grepl("reached elapsed time limit|reached CPU time limit", msg)) "timeout" else "error"
		cond_class = paste(class(e), collapse = ",")
		cond_msg = substr(msg, 1, 500)
	} else {
		val = res$v; nonest = res$nonest; rkey = res$key
	}
	fv = golden_flatten_value(val)
	list(case_id = cs$case_id, status = status, cond_class = cond_class, cond_msg = cond_msg,
		warnings = unique(warnings), elapsed = proc.time()[["elapsed"]] - t0,
		value = fv$value, value_names = fv$value_names, value_kind = fv$value_kind, nonestimable = nonest,
		resolved_key = rkey)
}

# ---------------------------------------------------------------------------------------------
# Run a shard (resumable). Results are written in chunks; a marker file names the case in flight
# so the driver can record a hard kill as "timeout_hard".
# ---------------------------------------------------------------------------------------------
golden_done_ids = function(dir, prefix) {
	files = list.files(dir, pattern = paste0("^", prefix, "_chunk_.*\\.rds$"), full.names = TRUE)
	ids = character()
	for (f in files) ids = c(ids, names(safe(readRDS(f), list())))
	ids
}

GOLDEN_CHUNK_COUNTER = 0L
golden_write_chunk = function(dir, prefix, results) {
	if (!length(results)) return(invisible())
	GOLDEN_CHUNK_COUNTER <<- GOLDEN_CHUNK_COUNTER + 1L
	f = file.path(dir, sprintf("%s_chunk_%s_p%d_%05d.rds", prefix, format(Sys.time(), "%Y%m%d%H%M%S"), Sys.getpid(), GOLDEN_CHUNK_COUNTER))
	saveRDS(results, f)
}

# Run-order priority: point estimates and closed-form / asymptotic procedures first, then each
# resampling family at its defaults, then the per-argument variants. Used with the per-fixture
# budget below so that a slow class still gets its most important cases.
golden_case_priority = function(cs) {
	m = cs$method; a = cs$args
	if (m == "compute_estimate") return(1L)
	if (grepl("bartlett", m)) return(3L)
	if (!grepl("bootstrap|rand|subsampling|^approximate_", m)) return(2L)
	variant = !is.null(a$type) || !is.null(a$bootstrap_type) || !is.null(a$unit) ||
		!is.null(a$alternative) || isTRUE(a$alpha == 0.1) || isTRUE(a$delta != 0) || length(cs$setters) > 0
	if (!variant) 3L else 4L
}

# Per-(class, response type) wall budget (seconds of case time). Added after the first 30 min of
# the 2026-12-04 run showed a handful of slow classes (negative binomial / hurdle count models,
# whose randomization CIs and Bartlett CIs take 40-100 s per call at n = 48, B = 49, r = 99,
# and setTimeLimit cannot interrupt native code) would push the corpus to several hours. Once a
# fixture has used this much, its remaining cases are recorded "skipped_budget". NULL = no cap.
GOLDEN_FIXTURE_BUDGET_SEC = 150

golden_run_ids = function(plan, ids, dir, prefix, budget_sec, fixture_budget = GOLDEN_FIXTURE_BUDGET_SEC) {
	golden_cap_threads()
	dir.create(dir, showWarnings = FALSE, recursive = TRUE)
	marker = file.path(dir, paste0(prefix, "_inflight.txt"))
	done = golden_done_ids(dir, prefix)
	# A case left in flight by a killed process is recorded as a hard timeout and not retried.
	if (file.exists(marker)) {
		stuck = readLines(marker, warn = FALSE)
		# Only a kill by the driver's `timeout` (exit 124, passed in GOLDEN_LAST_RC) means the case
		# hung; after any other exit (a harness error) the case is simply run again.
		killed = Sys.getenv("GOLDEN_LAST_RC", "124") %in% c("124", "137")
		# A case that crashed its worker twice (e.g. an elapsed-time-limit error raised outside every handler
		# after a long native call) is recorded as a timeout instead of being retried forever.
		crash_flag = file.path(dir, paste0(prefix, "_crashed_", if (length(stuck)) stuck[1] else "none"))
		if (!killed && length(stuck) && nzchar(stuck[1]) && !(stuck[1] %in% done)) {
			if (file.exists(crash_flag)) killed = TRUE else file.create(crash_flag)
		}
		if (killed && length(stuck) && nzchar(stuck[1]) && !(stuck[1] %in% done)) {
			r = list(case_id = stuck[1], status = "timeout_hard", cond_class = NA_character_,
				cond_msg = "process killed by the driver while this case ran (uninterruptible native code or > driver limit)",
				warnings = character(), elapsed = NA_real_, value = numeric(), value_names = character(),
				value_kind = NA_character_, nonestimable = NA_character_)
			golden_write_chunk(dir, prefix, setNames(list(r), stuck[1]))
			done = c(done, stuck[1])
		}
		unlink(marker)
	}
	todo = setdiff(ids, done)
	fx = function(id) paste(plan$cases[[id]]$class, plan$cases[[id]]$response_type)
	if (length(todo)) {
		pri = vapply(todo, function(id) golden_case_priority(plan$cases[[id]]), integer(1))
		fxs = vapply(todo, fx, character(1))
		todo = todo[order(match(fxs, unique(fxs)), pri)]
	}
	spent = list()
	if (!is.null(fixture_budget)) {
		prev = golden_read_results(dir, prefix)
		for (id in intersect(names(prev), names(plan$cases))) { k = fx(id); el = prev[[id]]$elapsed %||% 0; if (!is.finite(el)) el = 1e6; spent[[k]] = (spent[[k]] %||% 0) + el }
	}
	cat(sprintf("[%s] %d cases to do (%d done)\n", prefix, length(todo), length(intersect(ids, done))))
	start = proc.time()[["elapsed"]]; buf = list(); last_flush = start
	for (id in todo) {
		writeLines(id, marker)
		k = fx(id)
		if (!is.null(fixture_budget) && (spent[[k]] %||% 0) > fixture_budget) {
			r = list(case_id = id, status = "skipped_budget", cond_class = NA_character_,
				cond_msg = sprintf("fixture time budget (%g s) used up before this case", fixture_budget),
				warnings = character(), elapsed = 0, value = numeric(), value_names = character(),
				value_kind = NA_character_, nonestimable = NA_character_)
		} else {
			# Outer guard: a time-limit error can fire inside the inner error handler itself (R checks
			# the elapsed limit on the handler's first call after a long native call), escaping the
			# inner tryCatch; catch it here so it never kills the worker.
			t_case = proc.time()[["elapsed"]]
			r = tryCatch(golden_run_case(plan$cases[[id]]), error = function(e) {
				try(setTimeLimit(elapsed = Inf), silent = TRUE)
				msg = conditionMessage(e)
				list(case_id = id, status = if (grepl("time limit", msg)) "timeout" else "error",
					cond_class = paste(class(e), collapse = ","), cond_msg = substr(msg, 1, 500),
					warnings = character(), elapsed = proc.time()[["elapsed"]] - t_case, value = numeric(),
					value_names = character(), value_kind = NA_character_, nonestimable = NA_character_)
			})
			try(setTimeLimit(elapsed = Inf), silent = TRUE)
			while (sink.number() > 0) sink()
		}
		spent[[k]] = (spent[[k]] %||% 0) + (if (is.na(r$elapsed)) 0 else r$elapsed)
		buf[[id]] = r
		now = proc.time()[["elapsed"]]
		if (length(buf) >= 50 || now - last_flush > 60) {
			golden_write_chunk(dir, prefix, buf); buf = list(); last_flush = now
		}
		if (now - start > budget_sec) break
	}
	golden_write_chunk(dir, prefix, buf)
	unlink(marker)
	remaining = length(setdiff(ids, golden_done_ids(dir, prefix)))
	cat(sprintf("[%s] remaining %d\n", prefix, remaining))
	invisible(remaining)
}

# ---------------------------------------------------------------------------------------------
# Merge: one golden RDS + a CSV index of every case.

# ---------------------------------------------------------------------------------------------
# Merge: one verb-keyed golden RDS + a CSV index of every case.
# ---------------------------------------------------------------------------------------------
golden_read_results = function(dir, prefix) {
	files = list.files(dir, pattern = paste0("^", prefix, "_chunk_.*\\.rds$"), full.names = TRUE)
	out = list()
	for (f in files) { x = readRDS(f); out[names(x)] = x }
	out
}

golden_merge = function(out_dir) {
	plan = readRDS(file.path(out_dir, "plan_verbs.rds"))
	work = file.path(out_dir, "work_verbs")
	res = list()
	for (p in unique(sub("_chunk_.*$", "", list.files(work, pattern = "^shard[0-9]+_chunk_")))) {
		x = golden_read_results(work, p); res[names(x)] = x
	}
	rerun = golden_read_results(work, "rerun")
	res = lapply(res, golden_drop_timing); rerun = lapply(rerun, golden_drop_timing)
	ids = names(plan$cases)
	idx = do.call(rbind, lapply(ids, function(id) {
		cs = plan$cases[[id]]; r = res[[id]]
		data.frame(
			case_id = id, class = cs$class, response_type = cs$response_type, design_kind = cs$design_kind,
			family = cs$family, verb_call = cs$verb_call_text, post = cs$post, seed = cs$seed,
			resolved_key = if (is.null(r)) NA_character_ else r$resolved_key %||% NA_character_,
			status = if (is.null(r)) "not_run" else r$status,
			cond_class = if (is.null(r)) NA_character_ else r$cond_class,
			cond_msg = if (is.null(r)) NA_character_ else gsub("[\r\n]+", " ", r$cond_msg),
			n_warnings = if (is.null(r)) NA_integer_ else length(r$warnings),
			nonestimable = if (is.null(r)) NA_character_ else r$nonestimable,
			n_values = if (is.null(r)) NA_integer_ else length(r$value),
			elapsed = if (is.null(r)) NA_real_ else round(r$elapsed, 3),
			rerun = id %in% names(rerun),
			nondeterministic = FALSE,
			legacy_case_id = cs$legacy_case_id, legacy_method = cs$method, legacy_status = cs$legacy_status,
			legacy_aliases = paste(cs$legacy_aliases, collapse = ";"),
			stringsAsFactors = FALSE)
	}))
	for (id in intersect(names(rerun), ids)) {
		a = res[[id]]; b = rerun[[id]]
		if (is.null(a)) next
		same = identical(a$status, b$status) && identical(a$cond_class, b$cond_class) &&
			identical(a$value, b$value) && identical(a$value_names, b$value_names)
		if (a$status %in% c("timeout", "timeout_hard") || b$status %in% c("timeout", "timeout_hard")) same = TRUE
		if (!same) idx$nondeterministic[idx$case_id == id] = TRUE
	}
	golden = list(
		meta = c(plan[c("created", "edi_version", "git_head", "constants")], list(legacy = plan$legacy_meta, untranslated = plan$untranslated)),
		designs = plan$designs,
		index = idx,
		cases = plan$cases,
		results = res[intersect(ids, names(res))],
		rerun_results = rerun[intersect(ids, names(rerun))]
	)
	saveRDS(golden, file.path(out_dir, "unified_api_golden_verbs.rds"), compress = "xz")
	utils::write.csv(idx, file.path(out_dir, "unified_api_golden_verbs_cases.csv"), row.names = FALSE)
	cat(sprintf("[merge] %d cases; status: %s\n", nrow(idx), paste(names(table(idx$status)), table(idx$status), sep = "=", collapse = " ")))
	cat(sprintf("[merge] rerun %d; nondeterministic %d\n", sum(idx$rerun), sum(idx$nondeterministic)))
	invisible(golden)
}

load_unified_api_golden_verbs = function(dir = GOLDEN_DIR_DEFAULT) readRDS(file.path(dir, "unified_api_golden_verbs.rds"))

# ---------------------------------------------------------------------------------------------
# Compare the verb snapshot with the 1.0.x snapshot under D2 (compare_to_unified_api_golden.R).
# A 1.0.x case that ran compute_asymp_*() under set_testing_type(<test>) is compared with the 1.0.x
# value of the named method compute_<test>_*() on the same fixture and arguments when the plain
# comparison fails (DECISION-v1.1.0-TODO-299i: the old switch ignored the setter, the verb runs the
# named test), verdict "pass_named_method". Then the accepted exceptions are applied.
# ---------------------------------------------------------------------------------------------
golden_compare_verbs_to_legacy = function(out_dir) {
	if (!exists("golden_compare_one", mode = "function")) sys.source(file.path(GOLDEN_DIR_DEFAULT, "compare_to_unified_api_golden.R"), envir = globalenv())
	legacy = readRDS(GOLDEN_LEGACY_RDS)
	vg = load_unified_api_golden_verbs(out_dir)
	tol = golden_tolerances()
	nondet = stats::setNames(legacy$index$nondeterministic, legacy$index$case_id)
	vnondet = stats::setNames(vg$index$nondeterministic, vg$index$case_id)
	lidx = legacy$index
	sib_key = paste(lidx$class, lidx$response_type, lidx$design_kind, lidx$method, lidx$args, lidx$setters, sep = "|")
	rows = list()
	for (vid in vg$index$case_id) {
		vc = vg$cases[[vid]]; new = vg$results[[vid]]
		for (lid in c(vc$legacy_case_id, vc$legacy_aliases)) {
			case = legacy$cases[[lid]]; old = legacy$results[[lid]]
			nw = if (is.null(new)) list(status = "not_run") else new
			# an incremental comparison (merge of the chunks written so far): a case not run yet is pending
			cmp = if (identical(nw$status, "not_run")) list(verdict = "pending_not_run", detail = "", max_abs_diff = NA_real_, max_rel_diff = NA_real_) else
				golden_compare_one(case, old, nw, isTRUE(nondet[[lid]]) || isTRUE(vnondet[[vid]]), tol)
			tt = case$setters$testing_type
			if (identical(cmp$verdict, "fail") && !is.null(tt) && !identical(tt, "wald") &&
				grepl("^compute_asymp_(confidence_interval|two_sided_pval)$", case$method)) {
				named = sub("^compute_asymp_", paste0("compute_", tt, "_"), case$method)
				rest = case$setters[setdiff(names(case$setters), "testing_type")]
				k = paste(case$class, case$response_type, case$design_kind, named,
					golden_args_str(case$args[setdiff(names(case$args), "pval_epsilon")]),
					if (length(rest)) golden_args_str(rest) else "", sep = "|")
				sid = lidx$case_id[match(k, sib_key)]
				if (!is.na(sid) && identical(legacy$results[[sid]]$status, "ok")) {
					c2 = golden_compare_one(legacy$cases[[sid]], legacy$results[[sid]], nw, FALSE, tol)
					if (startsWith(c2$verdict, "pass")) cmp = list(verdict = "pass_named_method",
						detail = sprintf("DECISION-v1.1.0-TODO-299i: equals 1.0.x %s (%s; %s)", named, sid, c2$verdict),
						max_abs_diff = c2$max_abs_diff, max_rel_diff = c2$max_rel_diff)
				}
				# No comparable named-method case (e.g. a Monte Carlo test whose named case used another B):
				# accepted when the 1.0.x value equals the same call without the setter (the setter was ignored).
				if (identical(cmp$verdict, "fail")) {
					k0 = paste(case$class, case$response_type, case$design_kind, case$method, golden_args_str(case$args),
						if (length(rest)) golden_args_str(rest) else "", sep = "|")
					s0 = lidx$case_id[match(k0, sib_key)]
					# equal under D2 (the 1.0.x calls themselves differ at solver tolerance on some classes)
					same0 = !is.na(s0) && identical(legacy$results[[s0]]$status, "ok") &&
						startsWith(golden_compare_one(case, legacy$results[[s0]], list(status = "ok", value = old$value), FALSE, tol)$verdict, "pass")
					if (same0) {
						cmp$verdict = "accepted_setter_ignored"
						cmp$detail = sprintf("DECISION-v1.1.0-TODO-299i: 1.0.x ignored set_testing_type(\"%s\") (value = %s without it); the verb runs the named test; %s",
							tt, s0, cmp$detail)
					}
				}
			}
			rows[[length(rows) + 1L]] = data.frame(case_id = lid, verb_case_id = vid, class = case$class,
				response_type = case$response_type, method = case$method, args = golden_args_str(case$args),
				setters = golden_args_str(case$setters), verb_call = vc$verb_call_text,
				old_status = old$status %||% NA_character_, new_status = nw$status,
				verdict = cmp$verdict, detail = cmp$detail, max_abs_diff = cmp$max_abs_diff, max_rel_diff = cmp$max_rel_diff,
				stringsAsFactors = FALSE)
		}
	}
	cmp = do.call(rbind, rows)
	ex_file = file.path(GOLDEN_DIR_DEFAULT, "accepted_golden_exceptions.csv")
	ex = utils::read.csv(ex_file, stringsAsFactors = FALSE)
	hit = cmp$verdict == "fail" & cmp$case_id %in% ex$case_id
	cmp$verdict[hit] = "accepted_exception"
	cmp$detail[hit] = paste0(cmp$detail[hit], " [", ex$decision[match(cmp$case_id[hit], ex$case_id)], "]")
	utils::write.csv(cmp, file.path(out_dir, "unified_api_golden_verbs_vs_1_0_x.csv"), row.names = FALSE)
	cat("[compare] verdicts:\n"); print(table(cmp$verdict))
	bad = cmp[cmp$verdict == "fail", , drop = FALSE]
	if (nrow(bad)) {
		cat(sprintf("[compare] %d fails by class:\n", nrow(bad))); print(sort(table(bad$class), decreasing = TRUE))
	}
	invisible(cmp)
}

# ---------------------------------------------------------------------------------------------
# CLI
# ---------------------------------------------------------------------------------------------
golden_main = function(argv = commandArgs(trailingOnly = TRUE)) {
	if (!length(argv)) return(invisible())
	mode = argv[1]
	opt = function(name, default = NULL) {
		i = match(paste0("--", name), argv)
		if (is.na(i)) default else argv[i + 1L]
	}
	out_dir = opt("out", GOLDEN_DIR_DEFAULT)
	work = file.path(out_dir, "work_verbs")
	dir.create(work, showWarnings = FALSE, recursive = TRUE)
	budget = as.numeric(opt("budget-sec", "900"))
	plan_file = file.path(out_dir, "plan_verbs.rds")
	if (mode == "plan") {
		cls = opt("classes"); golden_plan(out_dir, if (is.null(cls)) NULL else strsplit(cls, ",")[[1]])
	} else if (mode == "run") {
		plan = readRDS(plan_file)
		k = as.integer(opt("shard", "1")); K = as.integer(opt("nshards", "1"))
		ids = names(plan$cases)
		cls = vapply(plan$cases, `[[`, character(1), "class")
		tab = sort(table(cls), decreasing = TRUE)
		load = numeric(K); owner = character()
		for (c in names(tab)) { j = which.min(load); owner[c] = j; load[j] = load[j] + tab[[c]] }
		ids = ids[owner[cls] == as.character(k)]
		# no fixture budget: every planned case completed in the 1.0.x run (the per-call time limit still applies)
		rem = golden_run_ids(plan, ids, work, sprintf("shard%02d", k), budget, fixture_budget = NULL)
		quit(status = if (rem > 0) 3L else 0L)
	} else if (mode == "rerun") {
		plan = readRDS(plan_file)
		frac = as.numeric(opt("frac", "0.05"))
		ids = names(plan$cases)
		main = list()
		for (p in unique(sub("_chunk_.*$", "", list.files(work, pattern = "^shard[0-9]+_chunk_")))) { x = golden_read_results(work, p); main[names(x)] = x }
		sup = ids %in% names(main) & vapply(ids, function(id) isTRUE(main[[id]]$status %in% c("ok", "error")), logical(1))
		set.seed(99L)
		pick = sample(ids[sup], ceiling(frac * sum(sup)))
		pick = rev(unique(pick))
		rem = golden_run_ids(plan, pick, work, "rerun", budget, fixture_budget = NULL)
		quit(status = if (rem > 0) 3L else 0L)
	} else if (mode == "redo") {
		plan = readRDS(plan_file)
		ids = intersect(readLines(opt("ids-file")), names(plan$cases))
		for (f in list.files(work, pattern = "^shard99_chunk_", full.names = TRUE)) {
			x = readRDS(f); ids = setdiff(ids, names(x))
		}
		rem = golden_run_ids(plan, ids, work, "shard99", budget, fixture_budget = NULL)
		quit(status = if (rem > 0) 3L else 0L)
	} else if (mode == "merge") {
		golden_merge(out_dir)
	} else if (mode == "compare") {
		golden_compare_verbs_to_legacy(out_dir)
	} else stop("unknown mode ", mode)
}

if (!interactive() && identical(sys.nframe(), 0L)) golden_main()
