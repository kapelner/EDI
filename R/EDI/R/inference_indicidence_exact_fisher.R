#' Exact Fisher incidence component source
#'
#' Source list for the exact Fisher incidence component.
#'
#' @keywords internal
ExactFisherIncidenceSource = list(
	public = list(
		# Initialize exact Fisher inference for incidence outcomes.
		# Documented via @R6method below (see InferenceIncidExactFisher$initialize).
		initialize = function(des_obj, model_formula = NULL,  verbose = FALSE, smart_cold_start_default = NULL){
			if (should_run_asserts()) {
				stop_if_design_incompatible(private$design_compatibility_reason, des_obj, list(
					exact_fisher_requires_ibcrd_blocking_or_matching_design = "Fisher exact inference requires iBCRD, blocking, or matching designs."
				))
			}
			super$initialize(des_obj, verbose = verbose, model_formula = model_formula, smart_cold_start_default = smart_cold_start_default)
			if (should_run_asserts()) {
				assertNoCensoring(private$any_censoring)
			}
		},
		# Computes the exact-Fisher estimate. Documented via @R6method
		# below (see InferenceIncidExactFisher$compute_estimate).
		compute_estimate = function(estimate_only = FALSE){
			# DECISION-v1.1.0-TODO-5b (b): the estimate for the current estimate type.
			if (edi_estimate_type_is_active(private)) return(private$compute_current_typed_estimate())
			private$get_exact_fisher_log_or_estimate()
		}
	),
	private = list(
		default_exact_type = "Fisher",
		resolve_exact_type = function(type){
			if (is.null(type)) type = private$default_exact_type
			if (should_run_asserts()) {
				assertChoice(type, private$supported_exact_types())
			}
			type
		},
		normalize_exact_inference_args = function(type, args_for_type = NULL){
			edi_exact_incidence_args(type, args_for_type, private$supported_exact_types())
		},
		assert_exact_inference_params = function(type, args_for_type){
			args = edi_validate_exact_incidence_args(private, type, args_for_type, private$supported_exact_types())
			if (should_run_asserts()) {
				if (!private$design_supports_exact_fisher()) {
					stop("Fisher exact inference requires iBCRD, blocking, or matching designs.")
				}
			}
			invisible(args)
		},
		compute_exact_confidence_interval_by_type = function(type, alpha, args_for_type){
			if (should_run_asserts()) {
				assert_open_unit_interval(alpha)
				private$assert_exact_inference_params(type, args_for_type)
			}
			switch(type,
				Fisher = private$ci_exact_fisher(alpha)
			)
		},
		compute_exact_two_sided_pval_for_treatment_effect_by_type = function(type, delta, args_for_type, alternative = "two.sided"){
			if (should_run_asserts()) {
				assertNumeric(delta, len = 1, finite = TRUE, any.missing = FALSE)
				private$assert_exact_inference_params(type, args_for_type)
			}
			switch(type,
				Fisher = private$pval_exact_fisher(delta, alternative = alternative)
			)
		},
		# Mechanical family-membership translation of the same 5 classes previously
		# named by class identity (fix_design_hierarchy.md, "Class-Identity Dispatch
		# Replacement") -- not a new capability, since the underlying eligibility
		# reasons are genuinely heterogeneous (iBCRD designs are eligible *because* they
		# have no stratification at all, using a single overall table; the blocking-
		# family designs are eligible because they *do* have real per-stratum
		# structure), so introducing one shared "exact_fisher_eligible" flag across both
		# groups would paper over that distinction rather than express it.
		design_supports_exact_fisher = function(){
			isTRUE(private$des_obj$randomization_family() %in% c(
				"complete_randomization", "blocked", "spbr", "random_block_size"
			)) || private$has_match_structure
		},
		# Self/private-free so it's safe to call unbound against a candidate
		# des_obj before construction (private$has_match_structure above is
		# itself just des_obj$is_a_kk_matching_capable(), set verbatim from the
		# constructor argument -- confirmed by reading Inference$initialize(),
		# not assumed). Mirrors design_supports_exact_fisher()'s own condition
		# exactly; kept separate since that one is a private *instance* method
		# while this one takes des_obj as a parameter. See infer_inference_
		# design_compatibility_reason_fn() in inference_class_registry.R.
		design_compatibility_reason = function(des_obj){
			eligible = isTRUE(des_obj$randomization_family() %in% c(
				"complete_randomization", "blocked", "spbr", "random_block_size"
			)) || isTRUE(des_obj$is_a_kk_matching_capable())
			if (!eligible) return("exact_fisher_requires_ibcrd_blocking_or_matching_design")
			NA_character_
		},
		# v1.1.0-TODO-299 (§4b): `alternative` goes to fisher.test() / mantelhaen.test() (the conditional
		# hypergeometric tail; "greater" = odds ratio above exp(delta)). The value carries the statistic:
		# the number of treated events (summed over strata), the sufficient statistic of the conditional test.
		pval_exact_fisher = function(delta_0, alternative = "two.sided"){
			test = private$get_exact_fisher_htest(delta_0 = delta_0, alternative = alternative)
			tabs = private$get_exact_fisher_tables()
			n11 = if (tabs$n_strata == 1L) tabs$table[1L, 1L] else sum(tabs$array[1L, 1L, ])
			structure(as.numeric(test$p.value), statistic = list(statistic = as.numeric(n11), df = NA_real_,
				name = "treated_events", reference = if (tabs$n_strata == 1L) "conditional hypergeometric" else "exact conditional Mantel-Haenszel"))
		},
		ci_exact_fisher = function(alpha){
			test = private$get_exact_fisher_htest(alpha = alpha, delta_0 = 0)
			ci = log(as.numeric(test$conf.int))
			names(ci) = edi_ci_names(alpha)
			ci
		},
		get_exact_fisher_log_or_estimate = function(){
			est = log(as.numeric(private$get_exact_fisher_htest()$estimate[[1]]))
			# The conditional MLE is infinite when the table is separated (e.g. every
			# discordant matched pair favors the same arm). Report that as nonestimable
			# instead of an "ok" fit with estimate +/-Inf (user ruling 2026-11-17). The
			# exact p-value and CI do not use this estimate and stay available.
			if (!is.finite(est)) {
				private$cache_nonestimable_estimate("exact_fisher_conditional_mle_infinite")
				# v1.0.6-TODO-191: say so instead of a bare NA; on every call, once per call
				# (DECISION-v1.0.7-TODO-234 (a); edi_warn_procedure_na() dedups within the call).
				y = private$y; w = private$w
				why = if (sum(y[w == 0] == 1, na.rm = TRUE) == 0) {
					"the control arm has no events"
				} else if (sum(y[w == 1] == 1, na.rm = TRUE) == 0) {
					"the treatment arm has no events"
				} else if (sum(y[w == 0] == 0, na.rm = TRUE) == 0) {
					"every control subject has an event"
				} else if (sum(y[w == 1] == 0, na.rm = TRUE) == 0) {
					"every treated subject has an event"
				} else {
					"the stratified table is separated"
				}
				edi_warn_procedure_na(self, private, procedure = "estimate",
					reason = "exact_fisher_conditional_mle_infinite",
					detail = paste0("The conditional MLE of the odds ratio is infinite because ", why,
						". The exact confidence interval and p-value do not use it and remain valid."))
				return(NA_real_)
			}
			est
		},
		get_exact_fisher_htest = function(alpha = 0.05, delta_0 = 0, alternative = "two.sided"){
			if (should_run_asserts()) {
				assert_open_unit_interval(alpha)
				assertNumeric(delta_0, len = 1, finite = TRUE, any.missing = FALSE)
			}
			is_default_call = (abs(alpha - 0.05) < .Machine$double.eps && abs(delta_0) < .Machine$double.eps) && identical(alternative, "two.sided")
			if (is_default_call && !is.null(private$cached_values$incid_exact_fisher_htest)) {
				return(private$cached_values$incid_exact_fisher_htest)
			}
			fisher_tables = private$get_exact_fisher_tables()
			conf_level = 1 - alpha
			result = if (fisher_tables$n_strata == 1L) {
				# Native fisher.test() (same p-value, conditional MLE and interval to rounding).
				edi_fisher_exact_test(
					fisher_tables$table,
					alternative = alternative,
					or = exp(delta_0),
					conf.level = conf_level
				)
			} else {
				# Owner ruling 2026-12-03: a refusal, so it runs whether or not assertions are on (with them off, a
				# nonzero delta used to be ignored silently).
				if (abs(delta_0) > sqrt(.Machine$double.eps)) {
					edi_raise_unsupported_procedure(self, "exact_test", "stratified_fisher_nonzero_delta_not_supported",
						why = "the stratified (Mantel-Haenszel) exact test has no shifted-null version",
						label = "stratified exact inference at a nonzero delta",
						alternative = "Test delta = 0, or use an unstratified design.")
				}
				# Native mantelhaen.test(exact = TRUE) (same p-value, conditional MLE and interval to rounding).
				edi_fisher_exact_test(
					fisher_tables$array,
					alternative = alternative,
					conf.level = conf_level
				)
			}
			if (is_default_call) {
				private$cached_values$incid_exact_fisher_htest = result
			}
			result
		},
		get_exact_fisher_tables = function(){
			if (!is.null(private$cached_values$incid_exact_fisher_tables)) {
				return(private$cached_values$incid_exact_fisher_tables)
			}
			fisher_tables =
					if (private$has_match_structure) {
					private$build_exact_fisher_tables_kk()
				} else if (isTRUE(private$des_obj$randomization_family() %in% c("blocked", "spbr", "random_block_size"))) {
					private$build_exact_fisher_tables_blocking()
				} else {
					private$format_exact_fisher_tables(list(private$build_exact_fisher_2x2_table(seq_len(private$n))))
				}
			private$cached_values$incid_exact_fisher_tables = fisher_tables
			fisher_tables
		},
		build_exact_fisher_tables_blocking = function(){
			strata_cols = private$des_obj_priv_int$strata_cols
			if (is.null(strata_cols) || length(strata_cols) == 0L) {
				return(private$format_exact_fisher_tables(list(private$build_exact_fisher_2x2_table(seq_len(private$n)))))
			}
			Xraw = private$des_obj_priv_int$Xraw
			strata_keys = vapply(seq_len(private$n), function(i){
				private$get_exact_fisher_strata_key(Xraw[i, ], strata_cols)
			}, character(1))
			strata_indices = split(seq_len(private$n), strata_keys)
			private$format_exact_fisher_tables(lapply(strata_indices, private$build_exact_fisher_2x2_table))
		},
		get_exact_fisher_strata_key = function(x_row, strata_cols){
			paste(vapply(strata_cols, function(col){
				val = x_row[[col]]
				if (is.na(val)) "NA" else as.character(val)
			}, character(1)), collapse = "|")
		},
		build_exact_fisher_tables_kk = function(){
			m_vec = private$des_obj_priv_int$m
			if (should_run_asserts()) {
				if (is.null(m_vec)) {
					stop("Matching structure is unavailable for Fisher exact inference.")
				}
			}
			m_vec = as.integer(m_vec)
			m_vec[is.na(m_vec)] = 0L
			table_list = list()
			matched_ids = sort(unique(m_vec[m_vec > 0L]))
			for (match_id in matched_ids) {
				table_list[[length(table_list) + 1L]] = private$build_exact_fisher_2x2_table(which(m_vec == match_id))
			}
			reservoir_indices = which(m_vec == 0L)
			if (length(reservoir_indices) > 0L) {
				table_list[[length(table_list) + 1L]] = private$build_exact_fisher_2x2_table(reservoir_indices)
			}
			private$format_exact_fisher_tables(table_list)
		},
		build_exact_fisher_2x2_table = function(indices){
			i_t = private$w[indices] == 1L
			i_c = private$w[indices] == 0L
			y_idx = private$y[indices]
			matrix(
				c(
					sum(y_idx[i_t] == 1L, na.rm = TRUE),
					sum(y_idx[i_c] == 1L, na.rm = TRUE),
					sum(y_idx[i_t] == 0L, na.rm = TRUE),
					sum(y_idx[i_c] == 0L, na.rm = TRUE)
				),
				nrow = 2,
				dimnames = list(c("treated", "control"), c("case", "noncase"))
			)
		},
		format_exact_fisher_tables = function(table_list){
			table_list = Filter(function(tab) sum(tab[1, ]) > 0L && sum(tab[2, ]) > 0L, table_list)
			if (length(table_list) == 0L) {
				stop("Cannot compute Fisher exact inference: no informative strata are available.")
			}
			if (length(table_list) == 1L) {
				return(list(n_strata = 1L, table = table_list[[1]]))
			}
			table_array = array(
				0,
				dim = c(2L, 2L, length(table_list)),
				dimnames = c(dimnames(table_list[[1]]), list(NULL))
			)
			for (k in seq_along(table_list)) {
				table_array[, , k] = table_list[[k]]
			}
			list(n_strata = length(table_list), array = table_array)
		}
	)
)

#' Exact Fisher (Conditional Hypergeometric) Incidence Inference
#'
#' Performs exact conditional inference for binary (incidence) outcomes via
#' Fisher's exact test on one or more 2x2 (treated/control by case/noncase)
#' tables. Only iBCRD (complete-randomization), blocking and KK matching
#' designs are accepted; other designs (e.g. \code{DesignFixedBernoulli}) are
#' refused at construction. For an iBCRD design, which has no stratification
#' structure, a single overall 2x2 table is built and
#' \code{\link[stats]{fisher.test}} is used directly, giving the conditional
#' MLE odds ratio and its exact confidence interval/p-value. When the design
#' has \strong{blocking structure} (\code{DesignFixedBlocking},
#' \code{DesignSeqOneByOneSPBR}, \code{DesignSeqOneByOneRandomBlockSize}), a
#' separate 2x2 table is built per block-defining covariate stratum. When the
#' design has \strong{matched-pair structure} (KK matching-on-the-fly designs),
#' each matched pair becomes its own 2x2 table, with any reservoir (unmatched)
#' subjects pooled into one additional stratum table. In either stratified
#' case, \code{\link[stats]{mantelhaen.test}} (exact conditional test) is used
#' instead, giving the common odds ratio across strata; stratified inference
#' only supports testing/estimating against a null odds ratio of 1 (log odds
#' ratio 0) — a non-zero null shift is rejected with an error. Strata with no
#' treated or no control subjects are dropped before analysis; if no
#' informative strata remain, this errors rather than returning a degenerate
#' result.
#'
#' When an arm has no events (or only events), or the stratified table is otherwise
#' separated, the conditional MLE of the odds ratio is infinite: \code{compute_estimate()}
#' then returns \code{NA}, \code{is_nonestimable()} is \code{TRUE} with reason
#' \code{"exact_fisher_conditional_mle_infinite"}, and one warning of class
#' \code{edi_procedure_na_warning} names the cause. The exact confidence interval
#' (one-sided infinite) and p-value do not use the estimate and remain valid.
#'
#' @references Fisher, R. A. (1935). "The Logic of Inductive Inference."
#'   \emph{Journal of the Royal Statistical Society}, 98(1), 39-82,
#'   \doi{10.2307/2342435}, for the exact conditional test underlying
#'   \code{\link[stats]{fisher.test}}; Mantel, N., and Haenszel, W. (1959).
#'   "Statistical Aspects of the Analysis of Data from Retrospective Studies
#'   of Disease." \emph{Journal of the National Cancer Institute}, 22(4),
#'   719-748, for the stratified common-odds-ratio test used when the design
#'   provides multiple strata.
#'
#' @examples
#' des = DesignFixediBCRD$new(n = 20, response_type = 'incidence')
#' des$add_all_subjects_to_experiment(data.frame(x1 = rnorm(20)))
#' des$assign_w_to_all_subjects()
#' des$add_all_subject_responses(rbinom(20, 1, 0.5))
#' inf = InferenceIncidExactFisher$new(des)
#' inf$compute_estimate()
#' inf$compute_pval(procedure = edi_exact())
#' @name InferenceIncidExactFisher
#' @eval rd_small_sample_section("InferenceIncidExactFisher")
#' @export
InferenceIncidExactFisher = define_inference_class(
	classname = "InferenceIncidExactFisher",
	inherit = Inference,
	components = "ExactFisherIncidence",
	metadata = list(likelihood_tier = "none"),
	overrides = list(
		private = c(
			"default_exact_type",
			"resolve_exact_type",
			"normalize_exact_inference_args",
			"assert_exact_inference_params",
			"compute_exact_confidence_interval_by_type",
			"compute_exact_two_sided_pval_for_treatment_effect_by_type"
		)
	)
)

#' @R6method InferenceIncidExactFisher$initialize
#' @template exact-fisher-initialize
NULL

#' @R6method InferenceIncidExactFisher$compute_estimate
#' @template exact-fisher-compute-estimate
#' @return The log of the conditional maximum-likelihood odds ratio (the Mantel-Haenszel common
#'   odds ratio for stratified designs), a numeric scalar. It is \code{NA_real_}, with a
#'   warning, when that estimate is infinite (a separated table); the exact p-value and
#'   confidence interval remain available.
NULL

# Native exact conditional odds-ratio test, returning the "htest" fields EDI reads from stats::fisher.test()
# (x a 2x2 matrix) or stats::mantelhaen.test(exact = TRUE) (x a 2x2xK array): p.value, estimate (conditional
# MLE of the odds ratio), conf.int and null.value. Same conditional distribution, p-value rules and root-finding
# scale as R; with the default tol (stats::uniroot()'s) the estimate and limits reproduce R's to rounding, and a
# small tol (e.g. 1e-300) solves them to full precision. Numerics in src/edi_fisher_exact.h.
edi_fisher_exact_test = function(x, or = 1, alternative = "two.sided", conf.level = 0.95, conf.int = TRUE,
		estimate = TRUE, tol = .Machine$double.eps^0.25, maxit = 1000L){
	stratified = length(dim(x)) == 3L
	cells = if (stratified) list(x[1L, 1L, ], x[1L, 2L, ], x[2L, 1L, ], x[2L, 2L, ]) else list(x[1L, 1L], x[1L, 2L], x[2L, 1L], x[2L, 2L])
	cells = lapply(cells, function(v) as.integer(round(v)))
	alt = match(alternative, c("two.sided", "less", "greater")) - 1L
	if (is.na(alt)) stop("alternative must be \"two.sided\", \"less\" or \"greater\".")
	res = edi_fisher_exact_cpp(cells[[1L]], cells[[2L]], cells[[3L]], cells[[4L]], stratified, as.numeric(or), alt,
		as.numeric(conf.level), isTRUE(conf.int), isTRUE(estimate), as.numeric(tol), as.integer(maxit))
	if (res$status == 3L) stop("Invalid table, odds ratio or confidence level for the exact conditional test.")
	if (res$status == 1L) stop("The exact conditional test could not bracket the root of a tail or score equation.")
	if (res$status == 2L) warning("The exact conditional test's root finder did not converge in maxit iterations.")
	or_name = if (stratified) "common odds ratio" else "odds ratio"
	ci = NULL
	if (isTRUE(conf.int)) {
		ci = c(res$conf_low, res$conf_high)
		attr(ci, "conf.level") = conf.level
	}
	structure(list(
		statistic = if (stratified) c(S = res$statistic) else NULL,
		p.value = res$p_value,
		conf.int = ci,
		estimate = if (isTRUE(estimate)) stats::setNames(res$estimate, or_name),
		null.value = stats::setNames(as.numeric(or), or_name),
		alternative = alternative,
		method = if (stratified) "Exact conditional test of independence in 2 x 2 x k tables" else "Fisher's Exact Test for Count Data",
		data.name = "x"
	), class = "htest")
}
