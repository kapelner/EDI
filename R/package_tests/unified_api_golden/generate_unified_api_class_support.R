#!/usr/bin/env Rscript
# v1.1.0-TODO-299, Phase 1 (unified_procedure_api.md TODO-2, §4c): generate the class-support table
# R/EDI/R/unified_api_class_support_generated.R from TODAY's code, so that "auto" resolution and the
# registry checks of the new verbs reproduce the 1.0.x behaviour before the DECISION-v1.1.0-TODO-299g
# default changes.
#
# What it harvests, per exported inference class (union over the golden fixtures of the class):
#   * the live capabilities (inf$capabilities(), i.e. the registry plus live gates);
#   * the literal choice lists the old methods validate against, read from the object that holds
#     them: get_supported_{bootstrap,bayesian_bootstrap,rand_bootstrap}_{ci,pval}_types() (the private
#     bootstrap_*_types / bayesian_bootstrap_*_types / rand_bootstrap_*_types fields, which are the
#     assertChoice() lists), get_supported_testing_types(), get_supported_information_preferences(),
#     get_supported_estimate_types(), get_supported_estimands(), the exact type
#     (private$default_exact_type, the single value of each class's resolve_exact_type() assertChoice()),
#     the jackknife units (normalize_jackknife_unit()'s literal list), the m-out-of-n / subsampling
#     types (EDI_BOOTSTRAP_FAMILY_VOCABULARY, Phase 2), and the likelihood-test variances and their
#     default (Phase 2, family (a));
#   * the formals defaults of every old public procedure method (B, r, type, pval_epsilon, ...): the
#     values "auto" resolves to (type = NULL is recorded as NULL and resolved at call time by the same
#     private resolver the old method uses, e.g. get_bootstrap_type());
#   * whether compute_asymp_*() is the class's own test rather than Wald ("native"): read from the
#     golden snapshot (compute_asymp_* vs compute_wald_* at the same alpha / delta, or Wald refused).
#
# Usage (from the repo root, 2 cores):
#   OMP_NUM_THREADS=2 nice taskset -c 0,1 Rscript R/package_tests/unified_api_golden/generate_unified_api_class_support.R

suppressPackageStartupMessages(pkgload::load_all("R/EDI", compile = FALSE, quiet = TRUE))
source("R/package_tests/unified_api_golden/compare_to_unified_api_golden.R")
golden = load_unified_api_golden()
`%||%` = function(x, y) if (is.null(x)) y else x

OLD_METHODS = c(
	"compute_wald_confidence_interval", "compute_wald_two_sided_pval",
	"compute_asymp_confidence_interval", "compute_asymp_two_sided_pval",
	"compute_bootstrap_confidence_interval", "compute_bootstrap_two_sided_pval",
	"compute_bayesian_bootstrap_confidence_interval", "compute_bayesian_bootstrap_two_sided_pval",
	"compute_m_out_of_n_bootstrap_confidence_interval", "compute_m_out_of_n_bootstrap_two_sided_pval",
	"compute_subsampling_confidence_interval", "compute_subsampling_two_sided_pval", "compute_subsampling_sensitivity",
	"compute_rand_confidence_interval", "compute_rand_two_sided_pval",
	"compute_rand_bootstrap_confidence_interval", "compute_rand_bootstrap_two_sided_pval",
	"compute_exact_confidence_interval", "compute_exact_two_sided_pval_for_treatment_effect",
	"compute_lik_ratio_bootstrap_confidence_interval", "compute_lik_ratio_bootstrap_two_sided_pval",
	"compute_param_bootstrap_confidence_interval", "compute_param_bootstrap_pval", "compute_param_bootstrap_estimate",
	"compute_lik_ratio_bartlett_confidence_interval", "compute_lik_ratio_bartlett_two_sided_pval",
	"compute_lik_ratio_bartlett_approx_confidence_interval", "compute_lik_ratio_bartlett_approx_two_sided_pval",
	"compute_jackknife_std_error", "compute_jackknife_estimate", "compute_jackknife_bias_estimate",
	"compute_jackknife_wald_confidence_interval", "compute_jackknife_wald_two_sided_pval",
	"compute_asymp_log_rank_two_sided_pval_for_treatment_effect",
	"approximate_bootstrap_distribution_beta_hat_T", "approximate_bayesian_bootstrap_distribution_beta_hat_T",
	"approximate_m_out_of_n_bootstrap_distribution_beta_hat_T", "approximate_subsampling_distribution_beta_hat_T",
	"approximate_rand_bootstrap_distribution_beta_hat_T", "approximate_randomization_distribution_beta_hat_T",
	"approximate_jackknife_distribution_beta_hat_T")
KEEP_FORMALS = c("B", "r", "type", "pval_epsilon", "m", "b", "delta", "alpha", "na.rm", "min_number_usable_samples",
	"min_fraction_usable_samples", "max_attempts_per_replicate", "bootstrap_type", "scaling", "unit",
	"alternative", "permutations", "ci_search_control", "show_progress", "weighting_unit_type", "subsampling_type",
	"reimpute_missing_vals_each_resample")

# The jackknife unit list and the fixed resampling types, read from the source's literal lists.
src_dir = "R/EDI/R"
read_literal_choice = function(file, pattern) {
	lines = readLines(file.path(src_dir, file))
	hit = grep(pattern, lines, value = TRUE)
	vals = regmatches(hit, gregexpr("\"[^\"]+\"", hit))
	unique(gsub("\"", "", unlist(vals)))
}
# Phase 2 (family (d) / (e)): normalize_jackknife_unit() validates against EDI_JACKKNIFE_UNITS now (its old
# literal list is gone; reading the literals would give no units).
JACKKNIFE_UNITS = EDI_JACKKNIFE_UNITS
# v1.1.0-TODO-299 Phase 2 (b): the m-out-of-n / subsampling types live in the family vocabulary (the old
# methods' literal assertChoice() lists are gone; they read the same values).
MOFN_PVAL_TYPES = EDI_BOOTSTRAP_FAMILY_VOCABULARY$types$m_out_of_n$pval
MOFN_CI_TYPES = EDI_BOOTSTRAP_FAMILY_VOCABULARY$types$m_out_of_n$ci
SUBS_PVAL_TYPES = EDI_BOOTSTRAP_FAMILY_VOCABULARY$types$subsampling$pval
SUBS_CI_TYPES = EDI_BOOTSTRAP_FAMILY_VOCABULARY$types$subsampling$ci

real_method = function(inf, m) {
	f = inf[[m]]
	if (!is.function(f)) return(NULL)
	comp = attr(f, "inference_lazy_component_stub", exact = TRUE)
	if (!is.null(comp)) {
		try(install_lazy_inference_component(inf, inf$.__enclos_env__$private, class(inf)[1L], comp), silent = TRUE)
		f = inf[[m]]
		if (!is.null(attr(f, "inference_lazy_component_stub", exact = TRUE))) return(NULL)
	}
	f
}

formal_defaults = function(f) {
	fm = formals(f)
	fm = fm[intersect(names(fm), KEEP_FORMALS)]
	out = list()
	for (nm in names(fm)) {
		if (is.symbol(fm[[nm]]) && !nzchar(as.character(fm[[nm]]))) { out[nm] = list("<required>"); next }
		val = tryCatch(eval(fm[[nm]], baseenv()), error = function(e) paste0("<expr:", paste(deparse(fm[[nm]]), collapse = ""), ">"))
		out[nm] = list(val)
	}
	out
}

safe = function(expr) tryCatch(expr, error = function(e) NULL)

# Native asymptotic test detection from the snapshot.
native_from_golden = function(class_name) {
	idx = golden$index[golden$index$class == class_name & golden$index$setters == "", ]
	pick = function(method, arg, val) {
		ids = idx$case_id[idx$method == method]
		for (id in ids) if (isTRUE(all.equal(golden$cases[[id]]$args[[arg]], val))) return(golden$results[[id]])
		NULL
	}
	pairs = list(c("compute_asymp_confidence_interval", "compute_wald_confidence_interval", "alpha", 0.05),
		c("compute_asymp_two_sided_pval", "compute_wald_two_sided_pval", "delta", 0))
	native = FALSE
	for (p in pairs) {
		a = pick(p[1], p[3], as.numeric(p[4])); w = pick(p[2], p[3], as.numeric(p[4]))
		if (is.null(a) || !identical(a$status, "ok")) next
		if (is.null(w) || identical(w$status, "error")) { native = TRUE; next }
		if (!identical(w$status, "ok")) next
		av = as.numeric(a$value); wv = as.numeric(w$value)
		if (length(av) != length(wv) || any(is.finite(av) & abs(av - wv) > 1e-6 * pmax(1, abs(av)), na.rm = TRUE)) native = TRUE
	}
	native
}

# Whether the class's own Wald method refuses on its fixture (no Wald SE, e.g. Newcombe): then the
# default SE procedure is the jackknife.
wald_refused_in_golden = function(class_name) {
	idx = golden$index[golden$index$class == class_name & golden$index$setters == "" &
		golden$index$method == "compute_wald_confidence_interval", ]
	nrow(idx) > 0L && all(idx$status == "error")
}

fixtures = unique(golden$index[, c("class", "response_type", "design_kind")])
support = list()
for (i in seq_len(nrow(fixtures))) {
	cl = fixtures$class[i]
	id = golden$index$case_id[golden$index$class == cl & golden$index$response_type == fixtures$response_type[i]][1]
	inf = tryCatch(suppressWarnings(suppressMessages(build_golden_case_object(golden$cases[[id]], apply_setters = FALSE))),
		error = function(e) { message("cannot build ", cl, ": ", conditionMessage(e)); NULL })
	if (is.null(inf)) next
	priv = inf$.__enclos_env__$private
	caps = safe(inf$capabilities()) %||% character()
	e = support[[cl]] %||% list(response_types = character(), capabilities = character())
	e$response_types = union(e$response_types, fixtures$response_type[i])
	e$capabilities = sort(union(e$capabilities, caps))
	e$estimate_types = union(e$estimate_types, safe(inf$get_supported_estimate_types()) %||% "raw")
	e$estimands = union(e$estimands, c("conditional", safe(inf$get_supported_estimands())))
	# DECISION-v1.1.0-TODO-299l: per estimand, the old method's no-effect value (the default null its
	# delta = NULL resolves to, private$default_null_value(): RR = 1 on the g-computation risk-ratio
	# classes) and whether a nonzero delta is a shift on the real line (no-effect value 0).
	for (es in e$estimands) {
		ne = if (identical(es, "conditional") && is.function(priv$default_null_value)) as.numeric(safe(priv$default_null_value()) %||% 0) else 0
		e$no_effect_by_estimand[[es]] = ne
		e$delta_shift_by_estimand[[es]] = isTRUE(all.equal(ne, 0))
	}
	tt = if (is.function(inf$get_supported_testing_types)) safe(inf$get_supported_testing_types()) else NULL
	e$testing_types = union(e$testing_types, tt)
	ip = if (is.function(inf$get_supported_information_preferences)) safe(inf$get_supported_information_preferences()) else NULL
	e$information = union(e$information, ip)
	# Testing types and information preferences can depend on the estimand (e.g. InferenceCountPoisson:
	# only "wald" under a marginal estimand): record them per estimand, read live after set_estimand().
	for (es in setdiff(safe(inf$get_supported_estimands()) %||% character(), "conditional")) {
		alt = safe(suppressWarnings(build_golden_case_object(golden$cases[[id]], apply_setters = FALSE)))
		if (is.null(alt) || is.null(safe(alt$set_estimand(es)))) next
		tt_e = if (is.function(alt$get_supported_testing_types)) safe(alt$get_supported_testing_types()) else NULL
		ip_e = if (is.function(alt$get_supported_information_preferences)) safe(alt$get_supported_information_preferences()) else NULL
		e$testing_types_by_estimand[[es]] = union(e$testing_types_by_estimand[[es]], tt_e)
		e$information_by_estimand[[es]] = union(e$information_by_estimand[[es]], ip_e)
	}
	for (nm in c("bootstrap_ci_types", "bootstrap_pval_types", "bayesian_bootstrap_ci_types", "bayesian_bootstrap_pval_types",
			"rand_bootstrap_ci_types", "rand_bootstrap_pval_types")) {
		getter = paste0("get_supported_", nm)
		f = real_method(inf, getter)
		vals = if (is.function(f)) safe(f()) else NULL
		e[[nm]] = union(e[[nm]], vals)
	}
	e$exact_types = union(e$exact_types, safe(priv$default_exact_type))
	# Phase 2 (a): the likelihood-test variances the class supports and the one variance = "auto"
	# resolves to (DECISION-v1.1.0-TODO-174), read by the same functions the family uses live.
	if (is.function(inf$set_likelihood_test_variance)) {
		e$likelihood_test_variances = union(e$likelihood_test_variances, safe(edi_unified_lik_variance_support(inf, list())))
		e$likelihood_test_variance_default = e$likelihood_test_variance_default %||% safe(edi_unified_lik_variance_default(inf, list()))
	}
	rp = real_method(inf, "compute_rand_two_sided_pval")
	e$rand_pval_has_type = isTRUE(e$rand_pval_has_type) || (is.function(rp) && "type" %in% names(formals(rp)))
	e$rand_pval_has_alternative = isTRUE(e$rand_pval_has_alternative) || (is.function(rp) && "alternative" %in% names(formals(rp)))
	# Randomization types per verb: "standard" (type = NULL) always; "Zhang" where the p-value method takes
	# a `type` (the incidence Zhang dispatch, rand_pval types); the CI takes none.
	e$rand_pval_types = union(e$rand_pval_types, c("standard", if (is.function(rp) && "type" %in% names(formals(rp))) "Zhang"))
	e$rand_ci_types = "standard"
	e$has_log_rank_test = isTRUE(e$has_log_rank_test) || is.function(inf$compute_asymp_log_rank_two_sided_pval_for_treatment_effect)
	e$bootstrap_ci_type_methods = union(e$bootstrap_ci_type_methods,
		sub("^compute_bootstrap_confidence_interval_", "", grep("^compute_bootstrap_confidence_interval_", names(inf), value = TRUE)))
	defaults = e$method_defaults %||% list()
	for (m in OLD_METHODS) {
		f = real_method(inf, m)
		if (is.function(f) && is.null(defaults[[m]])) defaults[[m]] = formal_defaults(f)
	}
	e$method_defaults = defaults
	support[[cl]] = e
}

for (cl in names(support)) {
	e = support[[cl]]
	e$asymp_native = native_from_golden(cl)
	if ("jackknife" %in% e$capabilities) e$jackknife_units = JACKKNIFE_UNITS
	# Wald SE / df values the class supports today: its own SE ("class_default") and, with the jackknife,
	# the jackknife-Wald SE. The v1.1.0-TODO-294 HC types are added here once that registry field ships.
	e$wald_se_types = c("class_default", if ("jackknife" %in% e$capabilities) "jackknife")
	e$wald_df_types = "class_default"
	if ("nonparametric_bootstrap" %in% e$capabilities) {
		e$m_out_of_n_pval_types = MOFN_PVAL_TYPES; e$m_out_of_n_ci_types = MOFN_CI_TYPES
		e$subsampling_pval_types = SUBS_PVAL_TYPES; e$subsampling_ci_types = SUBS_CI_TYPES
	}
	e$default_procedure = if (isTRUE(e$asymp_native)) "asymp:native" else if ("wald" %in% e$capabilities) "wald" else
		if ("exact_test" %in% e$capabilities) "exact" else if ("randomization_test" %in% e$capabilities) "randomization" else NA_character_
	e$wald_unavailable = wald_refused_in_golden(cl)
	e$default_se_procedure = if ("wald" %in% e$capabilities && !isTRUE(e$wald_unavailable)) "wald" else
		if ("jackknife" %in% e$capabilities) "jackknife" else NA_character_
	support[[cl]] = e[order(names(e))]
}
support = support[order(names(support))]

out_file = "R/EDI/R/unified_api_class_support_generated.R"
con = file(out_file, "w")
writeLines(c(
	"# GENERATED FILE: do not edit by hand. v1.1.0-TODO-299 Phase 1 (unified_procedure_api.md §4c, TODO-2).",
	"# Regenerate with R/package_tests/unified_api_golden/generate_unified_api_class_support.R.",
	sprintf("# Generated %s from the working tree (git HEAD %s), %d classes.", format(Sys.time(), "%Y-%m-%d %H:%M %Z"),
		tryCatch(system("git rev-parse --short HEAD", intern = TRUE), error = function(e) "?"), length(support)),
	"# The class-support table: per class, the capabilities and the subsets of the family schema's",
	"# choice values the class supports today (harvested from the old methods' literal lists), the",
	"# formals defaults that \"auto\" resolves to (1.0.x defaults), and default_procedure.",
	"#' @keywords internal",
	"#' @noRd",
	"EDI_UNIFIED_CLASS_SUPPORT = "), con)
txt = deparse(support, width.cutoff = 100L, control = c("keepNA", "keepInteger", "niceNames", "showAttributes"))
writeLines(txt, con)
close(con)
cat(sprintf("wrote %s: %d classes, %d lines\n", out_file, length(support), length(txt) + 9L))
