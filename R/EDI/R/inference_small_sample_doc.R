# Generated "Small-sample behaviour" help-page section (v1.0.5 TODO-195).
# It also appends the generated "Wald standard errors" section, rd_wald_se_section() (end of file,
# hc_sandwich_standard_errors_all_classes.md TODO-9).
#
# `rd_small_sample_section(class_name)` is called from a roxygen `@eval` tag in
# every concrete inference class's roxygen block. It renders the class's
# expected size / coverage-error orders from the convergence-rate registry
# (inference_procedure_regime.R) and the citations from REFERENCES.md, so the
# help pages keep no second copy of a rate, regime or reference. Not exported,
# not used at run time: it only executes while the Rd files are generated.

#' Short descriptions of the effective-n rules (`EDI_CONVERGENCE_N_EFF`).
#' @keywords internal
#' @noRd
RD_SS_N_EFF_LABEL = c(
	n = "subjects", n_pairs = "matched pairs", n_pairs_plus_reservoir = "pairs + reservoir",
	n_min_arm = "smaller arm", n_events = "events", n_nonzero = "nonzero counts",
	n_clusters = "clusters", n_strata = "strata"
)

#' What each non-regular regularity class means, in one sentence. A regular
#' parametric model needs none.
#' @keywords internal
#' @noRd
RD_SS_N_EFF_SENTENCE = c(
	n = "the number of subjects", n_pairs = "the number of matched pairs",
	n_pairs_plus_reservoir = "the number of matched pairs plus reservoir subjects",
	n_min_arm = "the size of the smaller arm", n_events = "the number of events",
	n_nonzero = "the number of nonzero counts", n_clusters = "the number of clusters",
	n_strata = "the number of strata"
)

#' @keywords internal
#' @noRd
RD_SS_REGULARITY_NOTE = c(
	boundary = "the maximum-likelihood estimate can sit on the boundary of the parameter space, where the usual chi-square and normal limits fail",
	variance_component = "a random-effect variance near zero is a non-standard limit that affects the standard tests",
	mixture = "the mixing probability can sit on the boundary and the information can be singular",
	nonparametric_rate = "the standard error needs a nonparametric (kernel sparsity) estimate, so the rate is slower than the parametric one",
	design_mismatch = "the variance formula ignores the design's covariate balancing, so the procedure is conservative by an amount that does not vanish with n (an upper-bound statement: it is zero when the balanced covariates are not prognostic)",
	other = "a non-standard limit or an estimated scale, so the regular-model rate is not established"
)

#' Reads REFERENCES.md and returns a named character vector (citation key ->
#' one-paragraph citation text, already converted to Rd). The file is only
#' present in a source checkout, so this returns `character(0)` when it cannot
#' be found and the section then lists bare keys.
#' @keywords internal
#' @noRd
rd_ss_references_md = function() {
	cands = c("EDI/REFERENCES.md", "REFERENCES.md", "R/EDI/REFERENCES.md",
		system.file("REFERENCES.md", package = "EDI"))
	path = Find(function(p) nzchar(p) && file.exists(p), cands)
	if (is.null(path)) return(character(0L))
	lines = readLines(path, warn = FALSE)
	starts = grep("^- \\*\\*\\[[A-Za-z0-9]+\\]\\*\\*", lines)
	out = character(length(starts))
	for (i in seq_along(starts)) {
		end = starts[i]
		while (end + 1L <= length(lines) && nzchar(trimws(lines[end + 1L])) && !grepl("^- \\*\\*\\[", lines[end + 1L])) end = end + 1L
		txt = paste(trimws(lines[starts[i]:end]), collapse = " ")
		names(out)[i] = sub("^- \\*\\*\\[([A-Za-z0-9]+)\\]\\*\\*.*$", "\\1", txt)
		txt = sub("^- \\*\\*\\[[A-Za-z0-9]+\\]\\*\\*\\s*", "", txt)
		# Keep the bibliographic text only: cut at the first em dash (the "Used by:" tail,
		# or Kallus's long annotation).
		txt = sub(paste0("\\s*", intToUtf8(8212L), ".*$"), "", txt)
		if (!grepl("[.)]$", txt)) txt = paste0(txt, ".")
		txt = gsub("%", "\\\\%", txt)
		txt = gsub("\\*([^*]+)\\*", "\\\\emph{\\1}", txt)
		out[i] = txt
	}
	stats::setNames(out, names(out))
}

#' @keywords internal
#' @noRd
rd_ss_split_keys = function(x) {
	x = x[!is.na(x)]
	if (!length(x)) return(character(0L))
	unique(unlist(strsplit(x, ",\\s*"), use.names = FALSE))
}

#' @keywords internal
#' @noRd
rd_ss_order_text = function(order, unknown = is.na(order)) {
	vapply(seq_along(order), function(i) {
		o = order[i]
		if (unknown[i]) return("unknown")
		if (is.infinite(o)) return("exact")
		if (o == 0) return("\\eqn{O(1)}{O(1)}")
		p = if (isTRUE(all.equal(o, 2 / 3))) "2/3" else format(o)
		sprintf("\\eqn{O(n_{eff}^{-%s})}{O(n_eff^-%s)}", p, p)
	}, character(1L))
}

#' @keywords internal
#' @noRd
rd_ss_basis_text = function(basis) {
	c(theory = "theory", literature = "literature", assumed_default = "assumed default",
		empirical = "empirical", unknown = "unknown")[basis]
}

#' @keywords internal
#' @noRd
rd_ss_keys_text = function(k) ifelse(is.na(k) | !nzchar(k), "-", paste0("[", gsub(", ", "], [", k), "]"))

#' @keywords internal
#' @noRd
rd_ss_design_text = function(d) {
	generic = d == "@prob_T"  # the registry key for any design with unequal allocation
	d = sub("@prob_T=", " (prob_T = ", d, fixed = TRUE)
	ifelse(generic, "any design with unequal allocation (\\code{prob_T} not 0.5)",
		paste0("\\code{", ifelse(grepl("(prob_T", d, fixed = TRUE), paste0(d, ")"), d), "}"))
}

# Refs: v1.0.7-TODO-16
#' Reads the shipped calibration table for Rd generation:
#' the source checkout's copy first (roxygen runs from `R/` on sourced files),
#' then the installed one. Returns the data.frame with attributes `campaign`
#' and `edi_commit`, or `NULL` when no copy is found.
#' @keywords internal
#' @noRd
rd_ss_measured_table = function() {
	rel = file.path("inst", "extdata", "calibration_measured.csv.xz")
	cands = c(file.path("EDI", rel), rel, file.path("R", "EDI", rel),
		system.file("extdata", "calibration_measured.csv.xz", package = "EDI"))
	path = Find(function(p) nzchar(p) && file.exists(p), cands)
	if (is.null(path)) return(NULL)
	tab = tryCatch(utils::read.csv(path, stringsAsFactors = FALSE, check.names = FALSE), error = function(e) NULL)
	if (is.null(tab)) return(NULL)
	meta_path = sub("\\.csv\\.xz$", ".csv.dcf", path)
	meta = if (file.exists(meta_path)) tryCatch(read.dcf(meta_path), error = function(e) NULL) else NULL
	get_meta = function(k) if (!is.null(meta) && k %in% colnames(meta)) unname(meta[1L, k]) else NA_character_
	attr(tab, "campaign") = get_meta("campaign")
	attr(tab, "edi_commit") = get_meta("edi_commit")
	tab
}

# Refs: v1.0.7-TODO-16 item 3
#' Rd lines summarising the measured null size and coverage of one class's
#' procedures from the shipped calibration table: per
#' procedure, the median and range over the campaign's designs, covariate
#' formulas and response types at the smallest and largest campaign n. The
#' per-design cells with exact intervals are left to
#' `get_inference_procedure_validity()`, so the Rd stays small.
#'
#' @param class_name Inference class name.
#' @param procs Procedure labels in display order.
#' @param tab The table (`rd_ss_measured_table()`), or `NULL`.
#' @return Character vector of Rd lines (empty when `tab` is `NULL`).
#' @keywords internal
#' @noRd
rd_ss_measured_lines = function(class_name, procs, tab = rd_ss_measured_table()) {
	if (is.null(tab)) return(character(0L))
	campaign = attr(tab, "campaign"); commit = attr(tab, "edi_commit")
	src = sprintf("calibration campaign \\code{%s}%s", campaign,
		if (is.na(commit)) "" else sprintf(" (simulated at EDI commit \\code{%s})", substr(commit, 1L, 8L)))
	rows = tab[tab$class == class_name & tab$effect == "null" & tab$procedure %in% procs & tab$reps > 0, , drop = FALSE]
	if (!nrow(rows)) {
		return(c(sprintf("Measured: the %s has no cells for this class, so no measured size is shown.", src), ""))
	}
	ns = sort(unique(rows$n)); n_show = unique(c(min(ns), max(ns)))
	f3 = function(x) formatC(x, format = "f", digits = 3L)
	summ = function(x) if (!length(x)) "-" else if (length(x) == 1L) f3(x) else
		sprintf("%s (%s to %s)", f3(stats::median(x)), f3(min(x)), f3(max(x)))
	cell = function(x) paste(x, collapse = " \\tab ")
	lines = character(0L)
	for (p in intersect(procs, unique(rows$procedure))) {
		r = rows[rows$procedure == p, , drop = FALSE]
		size = vapply(n_show, function(nn) { s = r[r$n == nn, , drop = FALSE]; summ(s$rej / s$reps) }, character(1L))
		cov = vapply(n_show, function(nn) { s = r[r$n == nn & r$reps_ci > 0, , drop = FALSE]; summ(s$cov / s$reps_ci) }, character(1L))
		lines = c(lines, cell(c(sprintf("\\code{%s}", p), size, cov)))
	}
	hdr = cell(sprintf("\\strong{%s}", c("Procedure", sprintf("Size, n = %d", n_show), sprintf("Coverage, n = %d", n_show))))
	n_cells = nrow(unique(rows[, c("design", "formula", "response_type"), drop = FALSE]))
	reps = range(rows$reps)
	c(
		sprintf("Measured null size and coverage, from %s:", src),
		"Monte Carlo estimates under no treatment effect,",
		sprintf("%s replicates per cell. Each entry is the median (and range) over the %d design, covariate-formula",
			if (reps[1L] == reps[2L]) format(reps[1L], big.mark = ",") else
				sprintf("%s to %s", format(reps[1L], big.mark = ","), format(reps[2L], big.mark = ",")), n_cells),
		"(\\code{~1}, \\code{~.}) and response-type cells the campaign ran, of the rejection rate of the level-0.05",
		"test (size) and of the coverage of the 95\\% interval (\\code{-}: no interval in the campaign). Values",
		"measured at an older commit do not reflect later fixes. Each design's cells, with exact intervals:",
		sprintf("\\code{get_inference_procedure_validity(design, \"%s\")$measured}.", class_name),
		"",
		sprintf("\\tabular{l%s}{%s \\cr", strrep("l", 2L * length(n_show)), hdr),
		paste0(lines, c(rep(" \\cr", length(lines) - 1L), "}")),
		""
	)
}

#' Roxygen lines for the "Small-sample behaviour" section of one inference
#' class, for use as `@eval rd_small_sample_section("InferenceXxx")`.
#'
#' Rows are the class's capability-level procedures (the same applicability
#' rule the calibration planner uses), resolved on a balanced complete-
#' randomization design; designs for which the registry differs are listed
#' separately. Rates for which the registry has only the procedure's regular-
#' model default are labelled "assumed default"; classes with no known rate say
#' "unknown". Nothing is invented: every shown rate carries the registry's
#' citation keys, expanded from REFERENCES.md.
#'
#' @param class_name Name of a concrete, registered inference class.
#' @return Character vector of roxygen lines (no leading `#'`).
#' @keywords internal
#' @noRd
rd_small_sample_section = function(class_name) {
	stopifnot(is.character(class_name), length(class_name) == 1L)
	procs = names(EDI_INFERENCE_PROCEDURE_REGIME)
	procs = procs[vapply(procs, function(p) inference_class_has_method(class_name, p), logical(1L))]
	if (!length(procs)) stop("rd_small_sample_section: class '", class_name, "' supports no registered procedure", call. = FALSE)
	base_design = "DesignFixediBCRD"
	base = inference_convergence_expectation(base_design, class_name, procs)

	# Designs for which some resolved field differs from the balanced baseline.
	cls_hit = is.na(EDI_CONVERGENCE_OVERRIDES$class) | EDI_CONVERGENCE_OVERRIDES$class == class_name
	dkeys = unique(EDI_CONVERGENCE_OVERRIDES$design[cls_hit & !is.na(EDI_CONVERGENCE_OVERRIDES$design)])
	diffs = list()
	for (d in dkeys) {
		r = inference_convergence_expectation(d, class_name, procs)
		size_same = (is.na(r$size_order) & is.na(base$size_order)) |
			(!is.na(r$size_order) & !is.na(base$size_order) & r$size_order == base$size_order)
		changed = which(!(r$n_eff == base$n_eff & r$regularity == base$regularity & size_same))
		for (i in changed) {
			parts = character(0L)
			if (r$n_eff[i] != base$n_eff[i]) parts = c(parts, sprintf("the effective n is %s", RD_SS_N_EFF_SENTENCE[[r$n_eff[i]]]))
			if (!size_same[i]) {
				parts = c(parts, sprintf("the error order is %s (%s; %s)", rd_ss_order_text(r$size_order[i]),
					sub("_", " ", r$regularity[i]), rd_ss_keys_text(r$reference_key[i])))
			}
			diffs[[length(diffs) + 1L]] = data.frame(design = d, procedure = r$procedure[i],
				txt = paste(parts, collapse = "; "), key = r$reference_key[i], stringsAsFactors = FALSE)
		}
	}
	diffs = if (length(diffs)) do.call(rbind, diffs) else NULL

	keys = rd_ss_split_keys(base$reference_key)
	cell = function(x) paste(x, collapse = " \\tab ")
	rows = vapply(seq_len(NROW(base)), function(i) {
		cell(c(sprintf("\\code{%s}", base$procedure[i]),
			sub("_", " ", base$regime[i]),
			rd_ss_order_text(base$size_order[i], is.na(base$size_order[i])),
			RD_SS_N_EFF_LABEL[[base$n_eff[i]]],
			sub("_", " ", base$regularity[i]),
			rd_ss_basis_text(base$basis[i]),
			rd_ss_keys_text(base$reference_key[i])))
	}, character(1L))
	header = cell(sprintf("\\strong{%s}", c("Procedure", "Regime", "Error order", "Effective n", "Regularity", "Basis", "References")))

	out = c(
		"@section Small-sample behaviour:",
		"How fast the size (and coverage) error of each procedure is expected to vanish as the",
		"effective sample size \\eqn{n_{eff}}{n_eff} grows, from EDI's convergence-rate registry",
		"(\\code{inference_convergence_expectation()}). \\emph{Exact} procedures are valid at every",
		"n by construction; the others are asymptotic, so a small-sample excess is expected, and",
		"its constant is not given by an order. The table is the expectation for a balanced",
		"complete-randomization design; it is not a measured size. Reference keys are explained",
		"under References.",
		"",
		sprintf("\\tabular{lllllll}{%s \\cr", header),
		paste0(rows, c(rep(" \\cr", length(rows) - 1L), "}")),
		"",
		# v1.0.7-TODO-16 item 3: the measured counterpart of the table, from the shipped campaign table.
		rd_ss_measured_lines(class_name, base$procedure)
	)

	# Bias of the point estimate: stated from the asymptotic rows only (an exact-only class has none to describe).
	asy = base[base$regime == "asymptotic", , drop = FALSE]
	bias = unique(data.frame(o = asy$bias_order, b = asy$bias_basis, k = asy$bias_reference_key, stringsAsFactors = FALSE))
	if (NROW(bias) == 1L) {
		btxt = if (is.infinite(bias$o)) "The point estimate is unbiased under randomization"
			else sprintf("The point estimate's bias is of order \\eqn{O(n_{eff}^{-%s})}{O(n_eff^-%s)}", format(bias$o), format(bias$o))
		out = c(out, sprintf("%s (%s: %s).", btxt, rd_ss_basis_text(bias$b), rd_ss_keys_text(bias$k)), "")
	}

	if (any(base$basis == "assumed_default")) {
		out = c(out, "Rows with basis \\emph{assumed default}: the order shown is the procedure's rate in a",
			"regular parametric model, and the cited works establish it for that case only. EDI has not",
			"derived it for this class.", "")
	}
	if (any(base$basis == "unknown")) {
		out = c(out, "Rows with order \\emph{unknown}: no rate is known for this class and procedure, so none is",
			"claimed; the cited works describe the non-standard limit, not a rate. Expect a small-sample",
			"excess of unquantified size.", "")
	}
	reg = setdiff(unique(base$regularity), "regular")
	for (g in intersect(names(RD_SS_REGULARITY_NOTE), reg)) {
		out = c(out, sprintf("Regularity \\emph{%s}: %s.", sub("_", " ", g), RD_SS_REGULARITY_NOTE[[g]]), "")
	}
	# v1.0.7-TODO-139: the table is design-free, so say where the resampling
	# rows are refused (get_design_excluded_inference_capabilities()).
	if (any(base$procedure %in% c("bootstrap", "rand_bootstrap"))) {
		out = c(out, "The \\code{bootstrap} and \\code{rand_bootstrap} rows do not apply on sequential",
			"designs whose assignments depend on earlier subjects (every \\code{DesignSeqOneByOne} subclass",
			"except \\code{DesignSeqOneByOneBernoulli}, e.g. \\code{DesignSeqOneByOneKK14} and",
			"\\code{DesignSeqOneByOneKK21}); there the methods stop with an error. The randomization rows",
			"need a design with a randomization mechanism (not \\code{ObservationalDesign}).",
			"\\code{$supports()} reports what a given object can run.", "")
	}
	if (any(base$procedure %in% c("lik_ratio_bartlett_approx", "lik_ratio_bartlett_exact"))) {
		out = c(out, "The procedure list is by declared capability; an object can still report a procedure",
			"(for example a Bartlett correction) as unavailable through \\code{get_supported_values(\"asymp\", \"test\")}.", "")
	}

	if (!is.null(diffs)) {
		# One item per (change, procedure set); designs sharing both are listed together.
		per = split(diffs, paste(diffs$design, diffs$txt, sep = "\r"))
		cells = data.frame(
			design = vapply(per, function(g) g$design[1L], character(1L)),
			txt = vapply(per, function(g) g$txt[1L], character(1L)),
			procs = vapply(per, function(g) paste(g$procedure, collapse = ", "), character(1L)),
			key = vapply(per, function(g) g$key[1L], character(1L)), stringsAsFactors = FALSE)
		items = character(0L)
		for (s in unique(paste(cells$txt, cells$procs, sep = "\r"))) {
			g = cells[paste(cells$txt, cells$procs, sep = "\r") == s, , drop = FALSE]
			items = c(items, sprintf("\\item On %s, for %s: %s.",
				paste(rd_ss_design_text(g$design), collapse = ", "),
				paste0("\\code{", strsplit(g$procs[1L], ", ", fixed = TRUE)[[1L]], "}", collapse = ", "), g$txt[1L]))
			keys = union(keys, rd_ss_split_keys(g$key))
		}
		out = c(out, "Design-specific differences from the table:", "\\itemize{", items, "}", "")
	}

	if (NROW(bias) == 1L) keys = union(keys, rd_ss_split_keys(bias$k))
	md = rd_ss_references_md()
	refs = vapply(keys, function(k) {
		txt = unname(md[k])
		if (is.na(txt)) sprintf("[%s]", k) else sprintf("[%s] %s", k, txt)
	}, character(1L))
	# hc_sandwich_standard_errors_all_classes.md TODO-9: every class page also gets its generated
	# "Wald standard errors" section (rd_wald_se_section(), below), placed before the references.
	c(out, rd_wald_se_section(class_name),
		"@references", unlist(lapply(unname(refs), function(r) c(r, "")), use.names = FALSE))
}

# ---- Generated "Wald standard errors" help-page section (hc_sandwich_standard_errors_all_classes.md TODO-9) ----
#
# `rd_wald_se_section(class_name)` renders, for one concrete inference class, what `edi_wald()` does on it:
# its robust-SE tier (the sandwich-SE plan's tiers 1-4; NOT the likelihood tier that define_inference_class()
# declares for the inference registry), the `se` values it accepts and refuses, and what `se = "auto"` and
# `df = "auto"` resolve to. Everything is read from the sources of truth, so the help pages keep no second copy:
#   * EDI_INFERENCE_ROBUST_SE_PROPERTIES (inference_class_registry.R): the class's own SE, the applicable HC / CR
#     types, the sandwich implementation, the ruled defaults (se_type_default, cr_type_default and their df);
#   * EDI_UNIFIED_CLASS_SUPPORT (unified_api_class_support.R): the accepted wald_se_types / wald_df_types and the
#     capabilities;
#   * edi_unified_wald_auto_se() and edi_unified_wald_default_df() (unified_api_family_wald_asymp.R): the "auto"
#     rules themselves, called here, not restated.
# It is appended by rd_small_sample_section() (above), so every class page that carries
# the "Small-sample behaviour" section carries this one too. Not exported, not used at run time.

# Refs: hc_sandwich_standard_errors_all_classes.md
#' The robust-SE tiers of the HC sandwich plan, as shown on the help pages.
#' @keywords internal
#' @noRd
RD_WALD_SE_TIER_LABEL = c(
	"1" = "1 (linear model with an exact hat matrix)",
	"2" = "2 (GLM with a weighted hat matrix)",
	"3" = "3 (likelihood or M-estimator without a hat matrix)",
	"4" = "4 (correlated units: cluster-level sandwich only)",
	none = "none (the sandwich types do not apply)"
)

#' What each robust_se_current value means, for the help pages.
#' @keywords internal
#' @noRd
RD_WALD_SE_CURRENT_LABEL = c(
	classical = "the model-based SE (inverse information, or the homoskedastic least-squares SE)",
	pooled = "the pooled two-sample variance",
	unpooled = "the unpooled (Neyman / Welch-type) two-sample variance",
	HC0 = "the HC0 sandwich", HC2 = "the HC2 sandwich",
	CR0 = "the CR0 cluster sandwich", CR2 = "the CR2 cluster sandwich",
	delta_HC0 = "the delta method on the working fit's HC0 sandwich",
	delta_CR0 = "the delta method on a pair-cluster sandwich",
	delta_classical = "the delta method on the working fit's model-based covariance",
	m_estimator = "the M-estimator sandwich",
	nid = "the quantreg 'nid' (Hendricks-Koenker) sandwich",
	jackknife_max = "the larger of the model-based SE and a jackknife SE",
	rank_based = "a rank-based or null-distribution SE",
	design_based = "a design-based variance",
	combined = "an inverse-variance combination of per-part SEs",
	none = "none (the class has no standard error)",
	user = "whatever the user-supplied statistic provides"
)

#' The robust-SE tier (1-4, or "none") of a robust-SE registry entry, derived from its fields: the shipped
#' sandwich implementation ("ols" = tier 1, "glm" = tier 2, "cluster" = tier 4); otherwise the applicable types (all seven HC types:
#' tier 1, the only unshipped all-HC class being least squares, a fact the registry test pins; HC0 / HC1 only:
#' tier 3; cluster types only: tier 4; nothing: "none").
#' @keywords internal
#' @noRd
rd_wald_se_tier = function(e) {
	fit = e$sandwich_fit
	if (is.character(fit) && length(fit) == 1L && !is.na(fit)) return(switch(fit, ols = "1", glm = "2", likelihood = , m_estimator = "3", cluster = "4", stop("unknown sandwich_fit ", fit)))
	hc = e$hc_types_applicable[!is.na(e$hc_types_applicable)]
	cr = e$cr_types_applicable[!is.na(e$cr_types_applicable)]
	if (setequal(hc, EDI_HC_SE_TYPES)) return("1")
	if (length(hc)) return("3")
	if (length(cr)) return("4")
	"none"
}

#' Map registry names (aliases "CR0", "CR2") to the schema's `se` names.
#' @keywords internal
#' @noRd
rd_wald_se_schema_names = function(x) {
	x = x[!is.na(x)]
	unique(ifelse(x %in% names(EDI_UNIFIED_SE_ALIASES), EDI_UNIFIED_SE_ALIASES[x], x))
}

#' What edi_wald(se = "auto", df = "auto") resolves to on a class, on a design without clusters
#' (`clustered = FALSE`) or with them, by calling edi_unified_wald_auto_se() itself with the design's cluster
#' structure supplied (the only thing it reads from a fitted object), then edi_unified_wald_default_df() for a
#' df the registry leaves open. Returns list(se, df).
#' @keywords internal
#' @noRd
rd_wald_se_auto = function(class_name, support, clustered) {
	resolve = edi_unified_wald_auto_se
	environment(resolve) = list2env(list(edi_unified_wald_cluster_ids = function(inf) if (clustered) 1L else NULL),
		parent = environment(edi_unified_wald_auto_se))
	r = resolve(class_name, support)
	list(se = r$se, df = r$df %||% edi_unified_wald_default_df(r$se, support))
}

#' The facts the "Wald standard errors" section shows for one class, as a list (also read by the test):
#' tier, own_se, wald (does edi_wald() run with the class's own SE), accepted, refused_pending (applicable,
#' waiting for the tier), refused_other, df_accepted, auto_unit, auto_cluster (list(se, df) each), and
#' explicit_df (named: accepted sandwich type -> what df = "auto" gives with it).
#' @keywords internal
#' @noRd
rd_wald_se_facts = function(class_name) {
	e = EDI_INFERENCE_ROBUST_SE_PROPERTIES[[class_name]]
	support = EDI_UNIFIED_CLASS_SUPPORT[[class_name]]
	if (is.null(e) || is.null(support)) stop("rd_wald_se_facts: '", class_name, "' is not in the robust-SE registry and the class-support table", call. = FALSE)
	caps = support$capabilities %||% character()
	accepted = EDI_UNIFIED_SE_VALUES[EDI_UNIFIED_SE_VALUES %in% support$wald_se_types]
	applicable = rd_wald_se_schema_names(c(e$hc_types_applicable, e$cr_types_applicable))
	refused = setdiff(EDI_UNIFIED_SE_VALUES, accepted)
	sandwich = intersect(accepted, EDI_UNIFIED_WALD_SANDWICH_SE)
	list(
		tier = rd_wald_se_tier(e),
		own_se = e$robust_se_current,
		note = e$hc_note,
		wald = "wald" %in% caps,
		asymp_native = isTRUE(support$asymp_native_test) && "asymptotic_inference" %in% caps,
		accepted = accepted,
		refused_pending = intersect(refused, applicable),
		refused_other = setdiff(refused, applicable),
		df_accepted = support$wald_df_types %||% "class_default",
		auto_unit = rd_wald_se_auto(class_name, support, clustered = FALSE),
		auto_cluster = rd_wald_se_auto(class_name, support, clustered = TRUE),
		explicit_df = stats::setNames(vapply(sandwich, edi_unified_wald_default_df, character(1L), support = support), sandwich)
	)
}

#' @keywords internal
#' @noRd
rd_wald_se_escape = function(x) gsub("([%{}])", "\\\\\\1", gsub("\\\\", "\\\\\\\\", x))

#' @keywords internal
#' @noRd
rd_wald_se_capitalize = function(x) paste0(toupper(substr(x, 1L, 1L)), substring(x, 2L))

#' @keywords internal
#' @noRd
rd_wald_se_codes = function(x) if (!length(x)) "none" else paste0("\\code{\"", x, "\"}", collapse = ", ")

#' One "auto" resolution as Rd text.
#' @keywords internal
#' @noRd
rd_wald_se_auto_text = function(a) {
	se = if (identical(a$se, "class_default")) "\\code{\"class_default\"} (the class's own SE)" else sprintf("\\code{\"%s\"}", a$se)
	df = if (identical(a$df, "class_default")) "\\code{\"class_default\"} (the class's own reference distribution)" else sprintf("\\code{\"%s\"}", a$df)
	sprintf("%s, with \\code{df = \"auto\"} giving %s", se, df)
}

#' Roxygen lines for the "Wald standard errors" section of one inference class (no leading `#'`), for
#' rd_small_sample_section() to append.
#'
#' @param class_name Name of a concrete inference class in the robust-SE registry and the class-support table.
#' @return Character vector of roxygen lines.
#' @keywords internal
#' @noRd
rd_wald_se_section = function(class_name) {
	f = rd_wald_se_facts(class_name)
	cl_doc = edi_unified_predicate_cluster_design$doc
	out = c(
		"@section Wald standard errors:",
		"What \\code{compute_se()}, \\code{compute_ci()} and \\code{compute_pval()} use under",
		"\\code{procedure = edi_wald(se = , df = )}; see \\code{\\link{edi_wald}} for the vocabulary and the",
		"se / df pairing rules. Generated from EDI's robust-SE registry and class-support table.",
		"",
		"\\itemize{",
		sprintf("\\item \\strong{Robust-SE tier:} %s. (This is the tier of EDI's sandwich-SE support, not the likelihood tier of the class registry.) %s",
			RD_WALD_SE_TIER_LABEL[[f$tier]], rd_wald_se_escape(rd_wald_se_capitalize(sub("^Not applicable: ", "", f$note)))),
		sprintf("\\item \\strong{The class's own SE} (\\code{se = \"class_default\"}): %s.",
			RD_WALD_SE_CURRENT_LABEL[[f$own_se]] %||% rd_wald_se_escape(f$own_se))
	)
	if (!f$wald) {
		out = c(out, sprintf("\\item \\strong{\\code{edi_wald()}:} refused: the class has no Wald standard error%s. The sandwich types are not offered.",
			if (f$asymp_native) "; its asymptotic inference is its own test, \\code{edi_asymp(test = \"native\")}" else ""), "}", "")
		return(out)
	}
	acc_cr = intersect(f$accepted, EDI_UNIFIED_WALD_CR_SE)
	acc_unit = intersect(f$accepted, EDI_UNIFIED_WALD_UNIT_ONLY_SE)
	out = c(out,
		sprintf("\\item \\strong{Accepted \\code{se}:} %s.%s%s", rd_wald_se_codes(f$accepted),
			if (length(acc_cr)) sprintf(" The cluster-robust types (%s) need %s.", rd_wald_se_codes(acc_cr), cl_doc) else "",
			if (length(acc_unit)) sprintf(" %s need a design without clusters.", rd_wald_se_codes(acc_unit)) else ""),
		sprintf("\\item \\strong{Refused \\code{se}:} %s.%s",
			rd_wald_se_codes(f$refused_other),
			if (length(f$refused_pending)) sprintf(" Also refused for now, although they apply to this class: %s, %s",
				rd_wald_se_codes(f$refused_pending),
				if (f$tier %in% c("3", "4")) sprintf("until robust-SE tier %s ships them (until then this class offers its own SE only).", f$tier)
				else "until this class's sandwich implementation ships (until then it offers its own SE only).") else ""),
		if (identical(f$auto_unit, f$auto_cluster)) sprintf("\\item \\strong{\\code{se = \"auto\"}:} %s, on every design.", rd_wald_se_auto_text(f$auto_unit))
		else sprintf("\\item \\strong{\\code{se = \"auto\"}:} %s on a design without clusters; %s on %s.",
			rd_wald_se_auto_text(f$auto_unit), rd_wald_se_auto_text(f$auto_cluster), cl_doc),
		if (!(identical(f$auto_unit$se, "class_default") && identical(f$auto_cluster$se, "class_default")))
			"Under an estimate type other than \\code{\"raw\"}, or an estimand other than \\code{\"conditional\"}, \\code{\"auto\"} gives \\code{\"class_default\"}.",
		sprintf("\\item \\strong{Accepted \\code{df}:} %s, \\code{\"normal\"} or a positive number.", rd_wald_se_codes(setdiff(f$df_accepted, "normal")))
	)
	if (length(f$explicit_df)) {
		by_df = split(names(f$explicit_df), unname(f$explicit_df))
		out = c(out, sprintf("With an explicit sandwich \\code{se}, \\code{df = \"auto\"} gives %s.",
			paste(vapply(names(by_df), function(d) sprintf("\\code{\"%s\"} for %s", d, rd_wald_se_codes(by_df[[d]])), character(1L)), collapse = "; ")))
	}
	c(out, "}", "")
}
