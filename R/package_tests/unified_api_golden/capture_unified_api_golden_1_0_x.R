#!/usr/bin/env Rscript
# v1.1.0-TODO-299, Phase 0 of R/package_metadata/new_feature_plans/v1_1_0/unified_procedure_api.md:
# golden snapshot of what every public per-procedure method of every exported inference class
# returns today (compute_asymp_*, compute_wald_*, compute_score_*, ..., compute_jackknife_*,
# approximate_randomization_distribution_beta_hat_T, and compute_estimate under
# set_testing_type / set_information_preference / set_estimate_type / set_estimand), so that
# later phases, which replace them with compute_estimate / compute_se / compute_pval /
# compute_ci and delete the old methods, can prove they return the same numbers
# (see compare_to_unified_api_golden.R and README.md in this folder).
#
# Nothing under R/EDI is changed. EDI is loaded with pkgload::load_all(compile = FALSE) from the
# working tree (never compiled here).
#
# Usage (always capped at 2 cores; see README.md):
#   Rscript capture_unified_api_golden.R plan  [--out DIR] [--classes A,B]
#   Rscript capture_unified_api_golden.R run   [--out DIR] --shard k --nshards K [--budget-sec S]
#   Rscript capture_unified_api_golden.R rerun [--out DIR] --frac 0.1 [--budget-sec S]
#   Rscript capture_unified_api_golden.R merge [--out DIR]
#
# Each case is computed on a FRESH inference object (built on a design rebuilt deterministically
# from a fixed seed), with the setters applied, then set.seed(seed) and $set_seed(seed)
# immediately before the call. So every case is independent of every other case and of the
# order they run in, and a later phase can recompute any single case on its own.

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

# Setters are applied in this fixed order on the fresh object.
GOLDEN_SETTER_ORDER = c("estimand", "estimate_type", "information_preference", "testing_type")
golden_apply_setters = function(inf, setters) {
	for (s in intersect(GOLDEN_SETTER_ORDER, names(setters))) {
		fn = inf[[paste0("set_", s)]]
		if (!is.function(fn)) stop(sprintf("setter set_%s not present", s))
		fn(setters[[s]])
	}
	inf
}

# ---------------------------------------------------------------------------------------------
# Method -> capability map from the package's own registry (contracts_mixins.R).
# ---------------------------------------------------------------------------------------------
golden_method_capability = function() {
	pm = EN$public_methods_for_capability
	out = character()
	for (cap in names(pm)) for (m in pm[[cap]]) if (is.na(out[m])) out[m] = cap
	out
}

# The public procedure-method families the refactor removes (plan §1, §3b). Any public
# compute_* / approximate_* method on an object that is not matched here is still captured
# with its defaults (family "other_public").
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
# supplied through lazily-loaded components are `function(...)` stubs until first called).
GOLDEN_B_RX = "bootstrap|subsampling|lik_ratio_bartlett_approx|lik_ratio_bartlett_(two_sided_pval|confidence_interval)$"
GOLDEN_R_RX = "^compute_rand_(two_sided_pval|confidence_interval)$|^approximate_randomization_distribution"
GOLDEN_PROGRESS_RX = "bootstrap|subsampling|^compute_rand_|^approximate_(randomization|rand_bootstrap|bootstrap|bayesian_bootstrap|m_out_of_n|subsampling)"
GOLDEN_NESTED_BOOT_TYPES = c("double-bootstrap", "prepivoted", "calibrated")  # B^2 cost: B = GOLDEN_B_NESTED
GOLDEN_B_NESTED = 19L
# The nested bootstrap CI types run >= 25 x 25 refits on a 5-point alpha grid whatever B is
# (ci_calibrated_bootstrap(): n_outer, n_inner floored at 25), ~10 s per call on the fastest
# classes and past the time limit on the slow ones. To stay inside the ~1 h budget they are
# captured only for these classes (one cheap class per response type, plus the all-type mean
# difference); on every other class those cases are planned but recorded "skipped_budget".
GOLDEN_NESTED_BOOT_CLASSES = c("InferenceAllSimpleMeanDiffPooledVar", "InferenceContinOLS", "InferenceIncidLogRegr",
	"InferenceCountPoisson", "InferencePropBetaRegr", "InferenceOrdinalPropOddsRegr", "InferenceSurvivalCoxPHRegr")
golden_fill_defaults = function(method, fn, args) {
	f = names(formals(fn))
	has = function(a) a %in% f || identical(f, "...")
	if (grepl(GOLDEN_PROGRESS_RX, method) && !grepl("bartlett", method) && is.null(args$show_progress)) args$show_progress = FALSE
	if (grepl(GOLDEN_B_RX, method) && is.null(args$B)) {
		args$B = if (!is.null(args$type) && args$type %in% GOLDEN_NESTED_BOOT_TYPES) GOLDEN_B_NESTED else GOLDEN_B
	}
	if (grepl(GOLDEN_R_RX, method) && is.null(args$r)) args$r = GOLDEN_R
	if (!grepl(GOLDEN_B_RX, method) && "B" %in% f && is.null(args$B)) args$B = GOLDEN_B
	if (!grepl(GOLDEN_R_RX, method) && "r" %in% f && is.null(args$r)) args$r = GOLDEN_R_DISTR
	if (!grepl(GOLDEN_PROGRESS_RX, method) && "show_progress" %in% f && is.null(args$show_progress)) args$show_progress = FALSE
	args
}

# Build the case list for one (class, response_type, design kind) from a live probe object.
golden_cases_for_object = function(inf, class_name, response_type, design_kind) {
	cap_of = golden_method_capability()
	caps = safe(inf$capabilities(), character())
	pub = ls(inf)
	pub = pub[vapply(pub, function(m) is.function(inf[[m]]), logical(1))]
	procs = sort(grep("^(compute_|approximate_)", pub, value = TRUE))
	cases = list()
	add = function(method, args = list(), setters = list(), family = method) {
		if (!(method %in% pub)) return(invisible())
		fn = inf[[method]]
		args = golden_fill_defaults(method, fn, args)
		cap = unname(cap_of[method])
		supported = is.na(cap) || cap %in% caps
		budget_skip = !is.null(args$type) && args$type %in% GOLDEN_NESTED_BOOT_TYPES &&
			!(class_name %in% GOLDEN_NESTED_BOOT_CLASSES)
		cases[[length(cases) + 1L]] <<- list(
			class = class_name, response_type = response_type, design_kind = design_kind,
			method = method, family = family, args = args, setters = setters,
			capability = if (is.na(cap)) NA_character_ else cap,
			supported_by_registry = supported,
			skipped_budget = budget_skip
		)
	}
	ci_alphas = function(m, extra = list(), setters = list()) {
		for (a in c(0.05, 0.1)) add(m, c(list(alpha = a), extra), setters)
	}
	pv_deltas = function(m, extra = list(), setters = list()) {
		for (d in c(0, GOLDEN_DELTA_ALT)) add(m, c(list(delta = d), extra), setters)
	}

	# --- point estimate, estimate types, estimands -------------------------------------------
	add("compute_estimate")
	ets = setdiff(safe(inf$get_supported_estimate_types(), character()), "raw")
	for (et in ets) {
		st = list(estimate_type = et)
		add("compute_estimate", setters = st)
		# the bootstrap / randomization statistics read the estimate type (built 2026-12-03)
		add("compute_bootstrap_two_sided_pval", list(delta = 0), st)
		add("compute_bootstrap_confidence_interval", list(alpha = 0.05), st)
		add("compute_rand_two_sided_pval", list(delta = 0), st)
		add("compute_asymp_two_sided_pval", list(delta = 0), st)
	}
	estimands = safe(inf$get_supported_estimands(), character())
	default_estimand = safe(inf$get_estimand(), NA_character_)
	for (es in setdiff(estimands, default_estimand)) {
		st = list(estimand = es)
		add("compute_estimate", setters = st)
		add("compute_asymp_confidence_interval", list(alpha = 0.05), st)
		add("compute_asymp_two_sided_pval", list(delta = 0), st)
		add("compute_wald_confidence_interval", list(alpha = 0.05), st)
		add("compute_bootstrap_confidence_interval", list(alpha = 0.05), st)
		add("compute_bootstrap_two_sided_pval", list(delta = 0), st)
		add("compute_jackknife_std_error", list(), st)
		add("compute_rand_two_sided_pval", list(delta = 0), st)
	}

	# --- asymptotic / Wald, testing types, information preference ----------------------------
	ci_alphas("compute_asymp_confidence_interval"); pv_deltas("compute_asymp_two_sided_pval")
	tts = setdiff(safe(inf$get_supported_testing_types(), character()), "wald")
	for (tt in tts) {
		st = list(testing_type = tt)
		add("compute_asymp_confidence_interval", list(alpha = 0.05), st)
		pv_deltas("compute_asymp_two_sided_pval", setters = st)
	}
	ips = safe(inf$get_supported_information_preferences(), character())
	for (ip in ips) {
		st = list(information_preference = ip)
		add("compute_asymp_confidence_interval", list(alpha = 0.05), st)
		add("compute_asymp_two_sided_pval", list(delta = 0), st)
		if ("score" %in% tts) {
			st2 = list(information_preference = ip, testing_type = "score")
			add("compute_asymp_confidence_interval", list(alpha = 0.05), st2)
			add("compute_asymp_two_sided_pval", list(delta = 0), st2)
		}
	}
	for (fam in c("wald", "score", "lik_ratio", "gradient", "lik_ratio_bartlett",
	              "lik_ratio_bartlett_approx", "lik_ratio_bartlett_exact")) {
		ci_alphas(paste0("compute_", fam, "_confidence_interval"))
		pv_deltas(paste0("compute_", fam, "_two_sided_pval"))
	}
	add("compute_asymp_log_rank_two_sided_pval_for_treatment_effect", list(delta = 0))

	# --- parametric bootstrap ------------------------------------------------------------------
	ci_alphas("compute_lik_ratio_bootstrap_confidence_interval")
	pv_deltas("compute_lik_ratio_bootstrap_two_sided_pval")
	add("compute_param_bootstrap_estimate")
	ci_alphas("compute_param_bootstrap_confidence_interval")
	pv_deltas("compute_param_bootstrap_pval")

	# --- exact ------------------------------------------------------------------------------
	ci_alphas("compute_exact_confidence_interval")
	pv_deltas("compute_exact_two_sided_pval_for_treatment_effect")
	if ("compute_exact_confidence_interval" %in% pub && "exact_test" %in% caps) {
		for (ty in c("Fisher", "Binomial", "Zhang")) {
			add("compute_exact_confidence_interval", list(alpha = 0.05, type = ty))
			add("compute_exact_two_sided_pval_for_treatment_effect", list(delta = 0, type = ty))
		}
	}

	# --- randomization -----------------------------------------------------------------------
	pv_deltas("compute_rand_two_sided_pval")
	for (alt in c("greater", "less")) {
		for (d in c(0, GOLDEN_DELTA_ALT)) add("compute_rand_two_sided_pval", list(delta = d, alternative = alt))
	}
	if (response_type == "incidence") {
		add("compute_rand_two_sided_pval", list(delta = 0, type = "Zhang"))
	}
	ci_alphas("compute_rand_confidence_interval")
	add("approximate_randomization_distribution_beta_hat_T", list(r = GOLDEN_R_DISTR, delta = 0))

	# --- randomization bootstrap -------------------------------------------------------------
	pv_deltas("compute_rand_bootstrap_two_sided_pval")
	for (ty in safe(inf$get_supported_rand_bootstrap_pval_types(), character())) {
		add("compute_rand_bootstrap_two_sided_pval", list(delta = 0, type = ty))
	}
	for (bt in c("within_blocks", "resample_blocks")) {
		add("compute_rand_bootstrap_two_sided_pval", list(delta = 0, bootstrap_type = bt))
	}
	ci_alphas("compute_rand_bootstrap_confidence_interval")
	for (ty in safe(inf$get_supported_rand_bootstrap_ci_types(), character())) {
		add("compute_rand_bootstrap_confidence_interval", list(alpha = 0.05, type = ty))
	}

	# --- nonparametric bootstrap ---------------------------------------------------------------
	ci_alphas("compute_bootstrap_confidence_interval")
	for (ty in safe(inf$get_supported_bootstrap_ci_types(), character())) {
		add("compute_bootstrap_confidence_interval", list(alpha = 0.05, type = ty))
	}
	pv_deltas("compute_bootstrap_two_sided_pval")
	for (ty in safe(inf$get_supported_bootstrap_pval_types(), character())) {
		add("compute_bootstrap_two_sided_pval", list(delta = 0, type = ty))
	}
	for (m in c("compute_bootstrap_confidence_interval_basic", "compute_bootstrap_confidence_interval_bca",
	            "compute_bootstrap_confidence_interval_studentized")) add(m, list(alpha = 0.05))

	# --- Bayesian bootstrap ------------------------------------------------------------------
	ci_alphas("compute_bayesian_bootstrap_confidence_interval")
	for (ty in safe(inf$get_supported_bayesian_bootstrap_ci_types(), character())) {
		add("compute_bayesian_bootstrap_confidence_interval", list(alpha = 0.05, type = ty))
	}
	pv_deltas("compute_bayesian_bootstrap_two_sided_pval")
	for (ty in safe(inf$get_supported_bayesian_bootstrap_pval_types(), character())) {
		add("compute_bayesian_bootstrap_two_sided_pval", list(delta = 0, type = ty))
	}

	# --- m-out-of-n bootstrap and subsampling --------------------------------------------------
	ci_alphas("compute_m_out_of_n_bootstrap_confidence_interval")
	pv_deltas("compute_m_out_of_n_bootstrap_two_sided_pval")
	for (bt in c("within_blocks", "resample_blocks")) {
		add("compute_m_out_of_n_bootstrap_two_sided_pval", list(delta = 0, bootstrap_type = bt))
	}
	ci_alphas("compute_subsampling_confidence_interval")
	pv_deltas("compute_subsampling_two_sided_pval")
	add("compute_subsampling_sensitivity")

	# --- jackknife ---------------------------------------------------------------------------
	add("compute_jackknife_std_error"); add("compute_jackknife_estimate"); add("compute_jackknife_bias_estimate")
	ci_alphas("compute_jackknife_wald_confidence_interval")
	pv_deltas("compute_jackknife_wald_two_sided_pval")
	for (u in c("observation", "cluster", "block", "pair", "matched_set", "permuted_block", "observation_within_block")) {
		add("compute_jackknife_std_error", list(unit = u))
	}

	# --- every other public compute_* / approximate_* method, at its defaults -----------------
	known = unique(vapply(cases, `[[`, character(1), "method"))
	skip_other = c("compute_estimate_with_bootstrap_weights")  # internal hook (needs a weight vector)
	for (m in setdiff(procs, c(known, skip_other))) {
		fm = names(formals(inf[[m]]))
		extra = list()
		if ("delta" %in% fm && is.symbol(formals(inf[[m]])$delta)) extra$delta = 0
		if ("r" %in% fm) extra$r = GOLDEN_R_DISTR
		add(m, extra, family = "other_public")
	}
	for (i in seq_along(cases)) cases[[i]]$family = cases[[i]]$family %||% cases[[i]]$method
	cases
}

golden_case_key = function(cs) {
	setters = if (length(cs$setters)) golden_args_str(cs$setters) else ""
	paste(cs$class, cs$response_type, cs$design_kind, setters, cs$method, golden_args_str(cs$args), sep = " | ")
}

# ---------------------------------------------------------------------------------------------
# Plan: choose a design per (class, response type) and enumerate cases.
# ---------------------------------------------------------------------------------------------
golden_exported_classes = function() {
	reg = EN$inference_class_registry_as_list()
	ex = getNamespaceExports("EDI")
	nm = names(reg)
	keep = vapply(nm, function(x) {
		m = EN$get_inference_class_metadata(x)
		!isTRUE(m$abstract) && isTRUE(m$exported) && x %in% ex
	}, logical(1))
	sort(nm[keep])
}

golden_plan = function(out_dir, class_filter = NULL) {
	golden_cap_threads()
	classes = golden_exported_classes()
	if (length(class_filter)) classes = intersect(classes, class_filter)
	all_cases = list(); design_log = list()
	for (cl in classes) {
		meta = EN$get_inference_class_metadata(cl)
		rts = meta$response_types %||% character()
		if (cl == "InferenceRandCustom") rts = "continuous"
		missing_pk = EN$missing_required_packages_for_inference_class(cl)
		for (rt in rts) {
			chosen = NA_character_; why = character()
			if (length(missing_pk)) {
				why = paste("missing packages:", paste(missing_pk, collapse = ","))
			} else for (kind in golden_design_candidates(meta, rt)) {
				res = tryCatch({
					des = golden_get_design(rt, kind)
					reason = EN$inference_class_design_compatibility_reason(cl, des)
					if (!is.na(reason)) stop("design_compatibility_reason: ", reason)
					inf = suppressWarnings(golden_new_inference(cl, des))
					set.seed(GOLDEN_SEED); inf$set_seed(GOLDEN_SEED)
					est = suppressWarnings(inf$compute_estimate())
					if (!is.numeric(est) || !all(is.finite(est))) stop("non-finite estimate")
					list(ok = TRUE, inf = inf, des = des)
				}, error = function(e) list(ok = FALSE, msg = conditionMessage(e)))
				if (isTRUE(res$ok)) {
					chosen = kind
					cs = golden_cases_for_object(res$inf, cl, rt, kind)
					sig = golden_design_signature(res$des)
					for (i in seq_along(cs)) cs[[i]]$design_signature = sig
					all_cases = c(all_cases, cs)
					break
				}
				why = c(why, sprintf("%s: %s", kind, substr(res$msg, 1, 200)))
			}
			design_log[[length(design_log) + 1L]] = data.frame(
				class = cl, response_type = rt, design_kind = chosen,
				tried = paste(why, collapse = " || "), stringsAsFactors = FALSE)
			cat(sprintf("[plan] %-55s %-11s design=%-16s cases=%d\n", cl, rt, chosen,
				sum(vapply(all_cases, function(c) c$class == cl && c$response_type == rt, logical(1)))))
		}
	}
	keys = vapply(all_cases, golden_case_key, character(1))
	if (anyDuplicated(keys)) {
		all_cases = all_cases[!duplicated(keys)]; keys = keys[!duplicated(keys)]
	}
	ids = substr(vapply(keys, function(k) digest::digest(k, algo = "md5", serialize = FALSE), character(1)), 1, 16)
	stopifnot(!anyDuplicated(ids))
	for (i in seq_along(all_cases)) { all_cases[[i]]$case_id = unname(ids[i]); all_cases[[i]]$key = unname(keys[i]); all_cases[[i]]$seed = GOLDEN_SEED }
	names(all_cases) = ids
	plan = list(
		created = format(Sys.time(), tz = "UTC", usetz = TRUE),
		edi_version = as.character(utils::packageVersion("EDI")),
		git_head = safe(system("git -C /home/kapelner/workspace/EDI rev-parse HEAD", intern = TRUE), NA_character_),
		constants = list(seed = GOLDEN_SEED, design_seed = GOLDEN_DESIGN_SEED, n = GOLDEN_N, B = GOLDEN_B,
		                 r = GOLDEN_R, r_distr = GOLDEN_R_DISTR, delta_alt = GOLDEN_DELTA_ALT, time_limit = GOLDEN_TIME_LIMIT),
		cases = all_cases,
		designs = do.call(rbind, design_log)
	)
	saveRDS(plan, file.path(out_dir, "plan.rds"))
	cat(sprintf("[plan] %d classes, %d cases\n", length(classes), length(all_cases)))
	invisible(plan)
}

# ---------------------------------------------------------------------------------------------
# Running one case.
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
	nonest = NA_character_
	if (!isTRUE(cs$supported_by_registry)) {
		return(list(case_id = cs$case_id, status = "unsupported", cond_class = NA_character_,
			cond_msg = sprintf("capability '%s' not in inf$capabilities()", cs$capability),
			warnings = character(), elapsed = 0, value = numeric(), value_names = character(),
			value_kind = NA_character_, nonestimable = NA_character_))
	}
	if (isTRUE(cs$skipped_budget)) {
		return(list(case_id = cs$case_id, status = "skipped_budget", cond_class = NA_character_,
			cond_msg = "nested bootstrap CI type not captured for this class (runtime budget)",
			warnings = character(), elapsed = 0, value = numeric(), value_names = character(),
			value_kind = NA_character_, nonestimable = NA_character_))
	}
	des = golden_get_design(cs$response_type, cs$design_kind)
	sig = golden_design_signature(des)
	if (!identical(sig, cs$design_signature)) stop("design signature mismatch for ", cs$response_type, "/", cs$design_kind)
	try(des$.__enclos_env__$private$permutations_cache <- list(), silent = TRUE)
	res = withCallingHandlers(
		tryCatch({
			inf = golden_new_inference(cs$class, des)
			golden_apply_setters(inf, cs$setters)
			fn = inf[[cs$method]]
			set.seed(cs$seed); inf$set_seed(cs$seed)
			sink(nullfile()); on.exit(sink(), add = TRUE)
			setTimeLimit(elapsed = GOLDEN_TIME_LIMIT, transient = TRUE)
			on.exit(setTimeLimit(elapsed = Inf), add = TRUE)
			v = do.call(fn, cs$args)
			setTimeLimit(elapsed = Inf)
			nonest = safe(if (isTRUE(inf$is_nonestimable())) as.character(inf$get_nonestimable_reason() %||% "nonestimable") else NA_character_, NA_character_)
			list(v = v, nonest = nonest)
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
		val = res$v; nonest = res$nonest
	}
	fv = golden_flatten_value(val)
	list(case_id = cs$case_id, status = status, cond_class = cond_class, cond_msg = cond_msg,
		warnings = unique(warnings), elapsed = proc.time()[["elapsed"]] - t0,
		value = fv$value, value_names = fv$value_names, value_kind = fv$value_kind, nonestimable = nonest)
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
golden_read_results = function(dir, prefix) {
	files = list.files(dir, pattern = paste0("^", prefix, "_chunk_.*\\.rds$"), full.names = TRUE)
	out = list()
	for (f in files) { x = readRDS(f); out[names(x)] = x }
	out
}

golden_merge = function(out_dir) {
	plan = readRDS(file.path(out_dir, "plan.rds"))
	work = file.path(out_dir, "work")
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
			family = cs$family, method = cs$method,
			setters = if (length(cs$setters)) golden_args_str(cs$setters) else "",
			args = golden_args_str(cs$args), seed = cs$seed, capability = cs$capability,
			status = if (is.null(r)) "not_run" else r$status,
			cond_class = if (is.null(r)) NA_character_ else r$cond_class,
			cond_msg = if (is.null(r)) NA_character_ else gsub("[\r\n]+", " ", r$cond_msg),
			n_warnings = if (is.null(r)) NA_integer_ else length(r$warnings),
			nonestimable = if (is.null(r)) NA_character_ else r$nonestimable,
			n_values = if (is.null(r)) NA_integer_ else length(r$value),
			elapsed = if (is.null(r)) NA_real_ else round(r$elapsed, 3),
			rerun = id %in% names(rerun),
			nondeterministic = FALSE,
			stringsAsFactors = FALSE)
	}))
	# Determinism: a rerun result that differs at all (status, condition, values bitwise) is flagged.
	for (id in intersect(names(rerun), ids)) {
		a = res[[id]]; b = rerun[[id]]
		if (is.null(a)) next
		same = identical(a$status, b$status) && identical(a$cond_class, b$cond_class) &&
			identical(a$value, b$value) && identical(a$value_names, b$value_names)
		# a timeout in either run says nothing about determinism (wall-clock dependent); not flagged
		if (a$status %in% c("timeout", "timeout_hard") || b$status %in% c("timeout", "timeout_hard")) same = TRUE
		if (!same) idx$nondeterministic[idx$case_id == id] = TRUE
	}
	golden = list(
		meta = plan[c("created", "edi_version", "git_head", "constants")],
		designs = plan$designs,
		index = idx,
		cases = plan$cases,
		results = res[intersect(ids, names(res))],
		rerun_results = rerun[intersect(ids, names(rerun))]
	)
	saveRDS(golden, file.path(out_dir, "unified_api_golden.rds"), compress = "xz")
	utils::write.csv(idx, file.path(out_dir, "unified_api_golden_cases.csv"), row.names = FALSE)
	cat(sprintf("[merge] %d cases; status: %s\n", nrow(idx), paste(names(table(idx$status)), table(idx$status), sep = "=", collapse = " ")))
	cat(sprintf("[merge] rerun %d; nondeterministic %d\n", sum(idx$rerun), sum(idx$nondeterministic)))
	invisible(golden)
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
	work = file.path(out_dir, "work")
	budget = as.numeric(opt("budget-sec", "900"))
	if (mode == "plan") {
		cls = opt("classes"); golden_plan(out_dir, if (is.null(cls)) NULL else strsplit(cls, ",")[[1]])
	} else if (mode == "run") {
		plan = readRDS(file.path(out_dir, "plan.rds"))
		k = as.integer(opt("shard", "1")); K = as.integer(opt("nshards", "1"))
		ids = names(plan$cases)
		# shard by class so each process keeps its fixtures warm; balanced by case count
		cls = vapply(plan$cases, `[[`, character(1), "class")
		tab = sort(table(cls), decreasing = TRUE)
		load = numeric(K); owner = character()
		for (c in names(tab)) { j = which.min(load); owner[c] = j; load[j] = load[j] + tab[[c]] }
		ids = ids[owner[cls] == as.character(k)]
		rem = golden_run_ids(plan, ids, work, sprintf("shard%02d", k), budget)
		quit(status = if (rem > 0) 3L else 0L)
	} else if (mode == "rerun") {
		plan = readRDS(file.path(out_dir, "plan.rds"))
		frac = as.numeric(opt("frac", "0.1"))
		ids = names(plan$cases)
		main = list()
		for (p in unique(sub("_chunk_.*$", "", list.files(work, pattern = "^shard[0-9]+_chunk_")))) { x = golden_read_results(work, p); main[names(x)] = x }
		sup = ids %in% names(main) & vapply(ids, function(id) isTRUE(main[[id]]$status %in% c("ok", "error")), logical(1))
		set.seed(99L)
		pick = sample(ids[sup], ceiling(frac * sum(sup)))
		# always include every randomization-distribution / OLS randomization case (known suspect)
		extra = ids[sup & vapply(plan$cases, function(c) grepl("rand", c$method) && c$class %in% c("InferenceContinOLS", "InferenceContinKKOLSOneLik", "InferenceContinKKOLSIVWC", "InferenceContinLin"), logical(1))]
		pick = rev(unique(c(pick, extra)))  # reversed order: different process state than the first run
		rem = golden_run_ids(plan, pick, work, "rerun", budget, fixture_budget = NULL)
		quit(status = if (rem > 0) 3L else 0L)
	} else if (mode == "redo") {
		# Recompute named cases (after a harness fix) without the fixture budget; written under the
		# prefix "shard99", whose chunks sort last, so they override the earlier results in merge.
		plan = readRDS(file.path(out_dir, "plan.rds"))
		ids = intersect(readLines(opt("ids-file")), names(plan$cases))
		for (f in list.files(work, pattern = "^shard99_chunk_", full.names = TRUE)) {
			x = readRDS(f); ids = setdiff(ids, names(x))
		}
		rem = golden_run_ids(plan, ids, work, "shard99", budget, fixture_budget = NULL)
		quit(status = if (rem > 0) 3L else 0L)
	} else if (mode == "merge") {
		golden_merge(out_dir)
	} else stop("unknown mode ", mode)
}

if (!interactive() && identical(sys.nframe(), 0L)) golden_main()
