# Refs: DECISION-v1.1.0-TODO-299af; v1.1.0-TODO-299
#' Inference for A Sequential Design
#'
#' An abstract R6 Class that estimates, tests and provides intervals for a
#' treatment effect in a completed design.
#' This class takes a completed \code{Design} object as an input where this object
#' contains data for a fully completed experiment (i.e. all treatment
#' assignments were allocated and all responses were collected).
#'
#' @section Perfect predictors among the covariates:
#' At construction (or, if too few responses are recorded yet, lazily at the first
#' fit) the object checks whether the response, on a scale suited to its type, is an
#' exact linear function of the treatment and the covariates: \code{y} (continuous),
#' \code{log y} over exact event times with every censored time's interval containing
#' the fitted time (survival), \code{logit(y)} over interior values (proportion),
#' \code{y} or \code{log1p(y)} (count), the 0/1 response (incidence) or the category
#' codes (ordinal). The check is a least-squares residual check (residual sum of
#' squares about 0 relative to the total), skipped when there are fewer than 5
#' residual degrees of freedom. An exact fit on the treatment alone is a real
#' treatment effect and is left alone. Otherwise the smallest set of covariate
#' columns whose removal breaks the exact fit is dropped from the covariates this
#' object uses (the treatment is never dropped; with several smallest sets, their
#' union is dropped), and one warning of class \code{edi_perfect_predictor_warning}
#' (fields \code{dropped}, \code{scales}) names them: in a randomized experiment this
#' almost always means leakage (the outcome, or a variable measured after treatment,
#' among the covariates). Every later estimate, interval, test and resampling
#' replicate uses the reduced covariates. Only linear relations on that scale are
#' caught. Separation (some combination of treatment and covariates splitting the
#' outcomes) can happen by chance, so it is never handled here: classes warn about it
#' but keep the covariates. Classes whose fit does not use the covariates skip the
#' check.
#'
#' @section Linearly dependent covariate columns are dropped without warning:
#' When the covariate matrix (from the design, or from \code{model_formula}) is
#' rank-deficient, the columns that are linear combinations of the others are
#' dropped \strong{silently}: no warning or message is issued and the fit goes on
#' with the remaining columns. Typical causes are aliased factor dummies, a
#' covariate entered twice (or rescaled, e.g. \code{x} and \code{2 * x + 3}), and an
#' interaction already spanned by its main effects. Which column of a dependent set
#' is kept follows the pivot order of a QR decomposition (tolerance \code{1e-7}),
#' so a dropped column's effect is absorbed by the kept ones and the treatment
#' estimate is unaffected. The rank test runs on a centred, unit-norm copy of the
#' columns, so large covariate units or offsets do not by themselves get a column
#' dropped. The treatment column is never dropped this way. The one case that
#' warns is when the treatment itself lies in the span of the covariates (the
#' treatment effect is not identified): a warning of class
#' \code{edi_treatment_not_identified_warning} names the dropped columns.
#'
#' @section Warnings under the unified verbs:
#' Some data warnings (estimate on the parameter boundary, cluster independence
#' assumed, a dropped covariate column, no zero inflation, high dimension for the
#' randomization bootstrap) fire once per object on the shared fit: the estimate,
#' \code{edi_wald()} and \code{edi_asymp()} calls. A resampling call
#' (\code{edi_bootstrap()}, \code{edi_jackknife()} bias correction,
#' \code{edi_randomization()}, \code{edi_param_bootstrap()}) runs on an isolated
#' copy of the object, so it raises such a warning once per call, never once per
#' draw; a repeated call answered from the memo raises the warnings of the call
#' that computed it. Suppress one by its class with
#' \code{suppressWarnings(expr, classes = )}.
#'
#' @section Extending:
#' The unified verbs (\code{compute_estimate()}, \code{compute_se()},
#' \code{compute_pval()}, \code{compute_ci()}) memoize each result on the resolved
#' call, the data and the object's documented settings. A subclass
#' that keeps other private state which changes results (for example a tuning
#' constant users can set) must return that state from a private
#' \code{unified_state_key()} method, which is added to the memo and work-object
#' keys, or its users must call \code{clear_cache()} after changing it; otherwise a
#' result memoized before the change is returned.
#'
#' @keywords internal
Inference = R6::R6Class("Inference",
	lock_objects = FALSE,
	public = list(
		#' @description Initialize an estimation and test object after the design is completed.
		#' @param des_obj         A completed \code{Design} object whose entire n subjects are
		#'   assigned and response y is recorded within.
		#' @param verbose Whether to print progress messages.
		#' @param harden  Whether to apply robustness measures (default \code{TRUE}). When
		#'   \code{TRUE}, the inference methods employ defensive strategies including QR-based
		#'   rank reduction of the design matrix, progressive correlation-threshold dropping,
		#'   and fallback fits (e.g.\ robust survival regression, treatment-only models) to
		#'   avoid crashes on ill-conditioned data. When \code{FALSE}, the vanilla algorithm
		#'   runs on the full design matrix as supplied; any rank deficiency or convergence
		#'   failure will surface as an error rather than being silently worked around. Set to
		#'   \code{FALSE} when you want to verify that the raw model converges without
		#'   intervention.
		#' @param model_formula   Optional formula for covariate adjustment. If \code{NULL} (default),
		#'   the formula from the design object is used and its pre-computed design matrix is
		#'   reused. If a formula is provided, a new design matrix is constructed from the
		#'   design's imputed covariates. An \code{offset()} term is refused with an
		#'   error: offsets are not supported yet.
		#' @param smart_cold_start_default Whether to use smart cold start values by default for
		#'   likelihood-based models. Explicit starts always override this object-level policy.
		#'   \code{NULL} (default) consults the global cold-start dispatch policy.
		#' @param seed Integer seed for reproducibility.
		#' @template return-new
		initialize = function(des_obj, verbose = FALSE, harden = TRUE, model_formula = NULL, smart_cold_start_default = NULL, seed = NULL){
			if (is.null(smart_cold_start_default)) {
				smart_cold_start_default = edi_cold_start_dispatch_policy(class(self)[1])
			}
			edi_refuse_formula_offset(model_formula, context = "model_formula")
			if (should_run_asserts()) {
				assertClass(des_obj, "Design")
				assertFlag(verbose)
				assertFlag(harden)
				assertFlag(smart_cold_start_default)
				des_obj$assert_all_responses_recorded()
				assertFormulaContext(model_formula, data = NULL, context = "model_formula")
			}
			# Root-level response-type and KK-design gates (per user request, 2026-08-21:
			# "can this be ascertainable from the name of the class itself? Then be placed in
			# the root class Inference?"), enforced once here from the registry's own
			# response_types and requires_kk_matching_design metadata, the same source
			# discovery (applicable_inference_class_names()) filters on, so construction and
			# discovery cannot disagree. They replace the per-class assertResponseType() and
			# is_a_kk_matching_capable() checks concrete initializers used to carry (owner
			# ruling 2026-12-04; class-specific exceptions to the name-derived response types
			# go in EDI_INFERENCE_RESPONSE_TYPE_EXCLUSIONS). Always on, like the even-allocation
			# gate below: they decide whether the object can exist, not an assertion. Skipped
			# for classes absent from the registry (ad hoc test generators, user extensions).
			edi_assert_inference_design_registry_compatible(self, des_obj)
			# Single construction-time gate for the even-allocation requirement
			# (release_v1_0_5.md TODO-183): the registry's requires_even_allocation,
			# read from private$requires_even_allocation(), which discovery
			# (is_inference_class_compatible_with_design_metadata()) also filters on.
			# Always on, like Design$initialize()'s supports_unequal_allocation check.
			if (isTRUE(private$requires_even_allocation()) && !isTRUE(des_obj$get_prob_T() == 0.5)) {
				stop(class(self)[1L], " requires even treatment allocation (prob_T = 0.5).", call. = FALSE)
			}
			private$harden = harden
			private$smart_cold_start_default = smart_cold_start_default
			private$cached_values = list()
			private$any_censoring = des_obj$any_censoring()
			private$has_general_censoring = des_obj$has_general_censoring()
			if (private$has_general_censoring && !private$supports_interval_or_left_censored_data()) {
				stop(
					class(self)[1L],
					" does not support left- or interval-censored survival data (this Design ",
					"has at least one subject with a finite y_R). This class only accepts exact ",
					"and right-censored (y_R = Inf) responses. See ?InferenceSurvivalCoxPHRegr ",
					"for a model that also accepts left- and interval-censored responses."
				)
			}
			private$des_obj = des_obj
			apply_inference_design_restrictions(self, des_obj)
			private$des_obj_priv_int = des_obj$.__enclos_env__$private
			private$y = if (private$has_general_censoring) des_obj$get_y() else des_obj$get_effective_time()
			private$y_temp = private$y
			private$w = private$des_obj_priv_int$w
			private$dead = des_obj$get_effective_dead()
			private$y_L = des_obj$get_y_L()
			private$y_R = des_obj$get_y_R()
			# KK14/KK21/KK21stepwise share the on-the-fly reservoir-plus-matched-pair
			# structure (as opposed to e.g. DesignFixedBinaryMatch's fully-paired, no-
			# reservoir structure), so private$is_KK distinguishes "matched_set" (with a
			# reservoir) from "pair" resampling semantics downstream -- a randomization-
			# family read, not a DesignFixedBinaryMatch-style capability, since it's
			# about the KK on-the-fly *family* specifically (fix_design_hierarchy.md,
			# "Class-Identity Dispatch Replacement").
			private$is_KK = isTRUE(des_obj$randomization_family() %in% c("kk14", "kk21", "kk21_stepwise"))
			private$has_match_structure = des_obj$is_a_kk_matching_capable()
			private$n = des_obj$get_n()
			private$prob_T = des_obj$get_prob_T()
			private$supports_design_resampling = isTRUE(des_obj$supports_resampling())
			# Narrower than supports_design_resampling above: these two gate only the
			# methods that actually invoke the design's own randomization mechanism (a
			# plain randomization draw, or a bootstrap randomization test that
			# re-randomizes resampled data) -- see Design$supports_randomization_draw()/
			# supports_resampling_replay()'s documentation for why they're split from
			# the general resampling check (fix_design_hierarchy.md, "Observational
			# Design Migration").
			private$supports_design_randomization_draw = isTRUE(des_obj$supports_randomization_draw())
			private$supports_design_resampling_replay = isTRUE(des_obj$supports_resampling_replay())
			# Handle model_formula and X matrix construction
			if (is.null(model_formula)) {
				private$model_formula = des_obj$get_design_formula()
				# Ensure the design matrix is built
				private$X = private$get_X()
			} else {
				# Ensure design is ready (v1.1.0-TODO-330: returns at once when the design is unchanged)
				private$des_obj_priv_int$covariate_impute_if_necessary_and_then_create_model_matrix()
				# v1.1.0-TODO-330: every Inference object built on this design with this formula
				# gets the same matrix; take it from the design's cache when the key matches.
				mm_key = edi_inference_model_matrix_cache_key(private$des_obj_priv_int, model_formula)
				cached_X = edi_inference_model_matrix_cache_get(private$des_obj_priv_int, mm_key)
				if (!is.null(cached_X)) {
					private$model_formula = model_formula
					private$X = cached_X
				} else {
					X_imp_analysis = des_obj$get_X_imp()
					analysis_col_names = names(X_imp_analysis)[!startsWith(names(X_imp_analysis), ".assignment_only_")]
					X_imp_analysis = if (length(analysis_col_names)) {
						as.data.frame(X_imp_analysis)[, analysis_col_names, drop = FALSE]
					} else {
						as.data.frame(X_imp_analysis)[, integer(0), drop = FALSE]
					}
				
					if (identical(des_obj$get_missingness_method(), "impute")) {
						formula_vars = all.vars(model_formula)
						required_vars = setdiff(formula_vars, ".")
						check_vars = if ("." %in% formula_vars) names(X_imp_analysis) else required_vars
						all_missing = edi_all_missing_covariates(X_imp_analysis, check_vars)
						absent = setdiff(required_vars, names(X_imp_analysis))
						if (length(absent)) {
							all_missing = c(all_missing, edi_all_missing_covariates(des_obj$get_X_raw(), absent))
						}
						unavailable = intersect(required_vars, all_missing)
						if (length(unavailable)) {
							stop("model_formula references covariates missing for every subject and excluded from analysis after imputation: ",
								paste(unavailable, collapse = ", "), ".", call. = FALSE)
						}
						if (length(all_missing)) {
							X_imp_analysis = X_imp_analysis[, setdiff(names(X_imp_analysis), all_missing), drop = FALSE]
						}
					}
					if (should_run_asserts()) {
						assertFormulaContext(model_formula, X_imp_analysis, context = "model_formula")
					}
					private$model_formula = model_formula
					# Path #3: final numeric design matrix
					private$X = create_model_matrix_from_features(private$model_formula, X_imp_analysis)
					# TODO-111: a zero-column covariate frame (data.table) reports nrow 0,
					# so the helper returns a 0 x 0 matrix; rebuild it as t x 0.
					if (ncol(private$X) == 0L && nrow(private$X) != des_obj$get_t()) {
						private$X = matrix(NA_real_, nrow = des_obj$get_t(), ncol = 0L)
					}
					edi_inference_model_matrix_cache_put(private$des_obj_priv_int, mm_key, private$X)
				}
				# TODO-103: a user formula that uses the cluster column is collinear with
				# treatment under cluster assignment (treatment is constant within cluster).
				cl_col = tryCatch(private$des_obj_priv_int$cluster_col, error = function(e) NULL)
				if (length(cl_col) == 1L && isTRUE(tryCatch(des_obj$is_a_cluster_capable(), error = function(e) FALSE)) &&
					cl_col %in% all.vars(model_formula)) {
					warning(structure(
						class = c("edi_cluster_col_in_model_formula_warning", "warning", "condition"),
						list(message = paste0(
							"model_formula uses the cluster column '", cl_col, "' on a cluster-randomized design. ",
							"Treatment is constant within clusters, so treatment is collinear (aliased) with the cluster ",
							"indicators: the treatment coefficient will be a between-cluster contrast of the remaining ",
							"clusters or not identifiable. Drop '", cl_col, "' from model_formula (it is excluded from the ",
							"default covariates for this reason) and use cluster-robust / cluster-aware inference instead. ",
							"Suppress with suppressWarnings(expr, classes = \"edi_cluster_col_in_model_formula_warning\")."),
							call = NULL)))
				}
			}
			
			private$verbose = verbose
			private$seed = seed
			private$cached_values$rand_distr_cache = list()
			private$cached_values$m_cache = list()
			private$cached_values$likelihood_test_eval_cache = list()
			private$install_weighted_refit_isolation()
			# v1.1.0-TODO-299 Phase 1: the unified compute_estimate() verb wraps the class's own
			# compute_estimate() (unified_api_verbs.R, edi_unified_install_estimate_verb()).
			edi_unified_install_estimate_verb(self, private)
			# v1.0.6-TODO-108: drop covariates that predict the response exactly given
			# treatment (leakage), once, before any fit. Pending (re-run lazily from
			# get_X()) when too few responses are recorded yet.
			edi_perfect_predictor_check(self, private)
			if (private$verbose){
				cat(paste0(
					"Initialized inference methods for a ",
					class(des_obj)[1],
					" design and response type ",
					des_obj$get_response_type(),
					".\n"
				))
			}
		},
		#' @description Returns the effective metadata-backed capabilities for this inference object.
		#' @return A character vector of capability names.
		capabilities = function(){
			if (!exists("get_effective_capabilities", mode = "function")) return(character())
			# External and test subclasses are not populated into the package registry.
			# R6 includes ancestors in class(self), so inherit metadata from the nearest
			# registered generator instead of failing closed on the unregistered leaf.
			for (class_name in class(self)) {
				if (exists(class_name, envir = EDI_INFERENCE_CLASS_REGISTRY, inherits = FALSE)) {
					# Passes self (2026-09-15), not just class_name, so callers of
					# $supports()/$capabilities() get the same live-gate refinement
					# (EDI_INFERENCE_LIVE_CAPABILITY_GATES) as calling
					# get_effective_capabilities() directly with a live object --
					# previously only direct callers benefited; $supports()/
					# $capabilities() themselves stayed purely static. class_name
					# (the resolved, possibly-ancestor registry match, not
					# necessarily class(self)[1]) is still passed as the name/
					# cache-key argument, so the external/test-subclass ancestor
					# fallback above is completely unaffected -- self only adds
					# the live-gate layer on top, exactly like passing des_obj.
					return(get_effective_capabilities(class_name, private$des_obj, live_obj = self))
				}
			}
			character()
		},
		#' @description Returns whether this inference object supports a metadata-backed capability.
		#' @param capability Capability name or names, as \code{capabilities()} lists them; e.g. \code{"wald"} (the class has a Wald standard error, \code{edi_wald()}), \code{"asymptotic_inference"} (asymptotic inference, \code{edi_asymp(test = "native")} or \code{"log_rank"}), \code{"likelihood_tests"}, \code{"jackknife"}.
		#' @return A logical vector aligned with \code{capability}.
		supports = function(capability){
			if (!is.character(capability) || length(capability) < 1L || anyNA(capability)) {
				stop("`capability` must be a non-empty character vector with no missing values.", call. = FALSE)
			}
			stats::setNames(capability %in% self$capabilities(), capability)
		},
		# Refs: DECISION-v1.1.0-TODO-5b
		#' @description Computes the treatment-effect estimate. Concrete subclasses
		#'   implement the model-specific estimator, such as a fitted regression
		#'   coefficient, maximum-likelihood parameter, estimating-equation solution,
		#'   mean or risk contrast, survival contrast, or rank statistic. Interval,
		#'   p-value, bootstrap, jackknife, and randomization methods use this method
		#'   as the canonical point-estimate contract. Under an estimate type other
		#'   than \code{"raw"} (the call's \code{estimate_type} argument) it returns that
		#'   type's estimate instead: every class's \code{compute_estimate()} first
		#'   checks the type.
		#' @param estimate_only If TRUE, skip variance component calculations.
		#'   Ignored under a type other than \code{"raw"}.
		#' @return A numeric treatment estimate.
		compute_estimate = function(estimate_only = FALSE){
			stop("Must be implemented by concrete class.")
		},
		#' @description Returns whether the most recent inference attempt explicitly marked the
		#' result as non-estimable.
		#' @param type Which stage to query: \code{"any"}, \code{"estimate"}, or \code{"se"}.
		#' @return A logical scalar.
		is_nonestimable = function(type = c("any", "estimate", "se")){
			type = match.arg(type)
			if (!isTRUE(private$cached_values$nonestimable)) return(FALSE)
			stage = private$cached_values$nonestimable_stage
			if (identical(type, "any")) return(TRUE)
			if (identical(type, "estimate")) return(identical(stage, "estimate"))
			if (identical(type, "se")) return(identical(stage, "se"))
			FALSE
		},
		#' @description Returns the reason recorded for the most recent explicit non-estimability.
		#' @return A character scalar or \code{NULL}.
		get_nonestimable_reason = function(){
			private$cached_values$nonestimable_reason
		},
		#' @description Returns the stage recorded for the most recent explicit non-estimability.
		#' @return A character scalar or \code{NULL}.
		get_nonestimable_stage = function(){
			private$cached_values$nonestimable_stage
		},
		# Refs: v1.1.0-TODO-299 (unified_procedure_api.md section 7); v1.1.0-TODO-298 part 3; DECISION-v1.1.0-TODO-299t (c); DECISION-v1.1.0-TODO-5i
		#' @description Prints a coefficient summary table (Estimate / Std. Error /
		#' statistic / p-value) for the most recent fit and returns it invisibly. Works for
		#' every inference class: model-based classes show the full coefficient table when
		#' coefficient names and a covariance matrix are available, otherwise (including
		#' classes without a fitted model, such as randomization-only classes) a one-row
		#' treatment summary. Pieces that are unavailable (e.g. a Wald standard error) are
		#' shown as \code{NA}; this method never errors because one is missing. The table carries
		#' two Wald confidence-interval columns at the 95% level (t quantiles when the class has a finite df).
		#' With any of the unified arguments given,
		#' it instead prints a data frame whose \code{treatment} row (estimate, SE,
		#' p-value, CI and the resolved procedure) is built from \code{compute_estimate()},
		#' \code{compute_se()}, \code{compute_pval()} and \code{compute_ci()} with the
		#' same procedure, followed by the intercept and covariate (beta_j) rows
		#' when the class has a full fit (\code{get_coefficients()}).
		#' The beta_j rows: Wald SE from the fit's covariance matrix (the sandwich matrix under
		#' \code{edi_wald(se = "HC3")} and the other HC / CR types); the corrected coefficient vector
		#' when the \code{estimate_type} produced one; percentile bootstrap intervals from the same
		#' resamples (same B, seed and resampling scheme) as the treatment's under
		#' \code{edi_bootstrap()} (Wald when those are not available). Under any other procedure
		#' (randomization, exact, likelihood-ratio, score, gradient, Bartlett, jackknife, ...), which has no
		#' result for the intercept and covariates, the table has the treatment row only, with a note;
		#' \code{get_summary()} without a procedure, or with \code{edi_wald()}, shows their Wald rows.
		#' The \code{procedure} column and the \code{notes} attribute say which procedure each row used.
		#' @param alpha Significance level of the interval column.
		#' @param procedure A procedure spec (\code{edi_wald()}, ...), a shorthand or \code{"auto"}.
		#' @param estimate_type \code{"auto"} or one of \code{$get_supported_estimate_types()}.
		#' @param estimand \code{"auto"} (the class's default estimand, \code{"conditional"} on every class today), an
		#'   \code{\link{edi_estimand}()} spec, or a registered estimand name as shorthand for
		#'   \code{edi_estimand(<name>)}; the class offers the estimands its registry entry lists (others raise
		#'   \code{edi_estimand_not_supported}). It also sets the scale of the randomization families'
		#'   sharp-null shift.
		#' @param control An \code{edi_control()} object.
		#' @param fit A fit spec: \code{edi_ml()} (plain maximum likelihood, the default and the only fit
		#'   in this release). Part of the memo key.
		#' @return Invisibly, the printed summary as a numeric matrix (a data frame
		#'   with the unified arguments).
		get_summary = function(alpha = 0.05, procedure = "auto", estimate_type = "auto", estimand = "auto", control = NULL, fit = edi_ml()){
			if (!missing(alpha) || !missing(procedure) || !missing(estimate_type) || !missing(estimand) || !missing(control) || !missing(fit)) {
				return(edi_unified_summary(self, private, alpha, procedure, estimate_type, estimand, control %||% edi_control(), fit))
			}
			est_ret = edi_summary_ensure_fit(private)
			fallback = private$cached_values$model_fit_fallback
			if (is.list(fallback) && isTRUE(fallback$used)) {
				cat("Model fit fallback: ", fallback$fitted_model, "\n", sep = "")
				if (!is.null(fallback$requested_model)) cat("Requested model: ", fallback$requested_model, "\n", sep = "")
				if (!is.null(fallback$reason)) cat("Fallback reason: ", fallback$reason, "\n", sep = "")
				if (length(fallback$omitted_conditional %||% character(0))) {
					cat("Omitted conditional covariates: ", paste(fallback$omitted_conditional, collapse = ", "), "\n", sep = "")
				}
				if (length(fallback$omitted_auxiliary %||% character(0))) {
					cat("Omitted auxiliary covariates: ", paste(fallback$omitted_auxiliary, collapse = ", "), "\n", sep = "")
				}
				cat("Omitted coefficient rows are shown as NA because those terms were not included in the fallback fit.\n")
			}
			tab = edi_summary_treatment_ci_from_verb(self, private, edi_build_summary_table(self, private, est_ret))
			mod = private$cached_mod
			# DECISION-v1.1.0-TODO-294u (d): where the default Wald SE is a sandwich type, every row uses it
			robust = edi_summary_default_robust_table(self, private, tab)
			if (!is.null(robust)) {
				tab = robust
				cat(attr(tab, "se_header"), "\n", sep = "")
				print(structure(tab, se_header = NULL))
			} else {
				tab = edi_summary_sync_treatment_wald(self, private, tab)
			}
			if (!is.null(robust)) {
				# printed above
			} else if (!is.null(mod) && is.object(mod) && is.null(private$cached_values$summary_table)) {
				# A genuine fitted-model object (lm, glm, ...): its own summary method is richest.
				shown = tryCatch({print(summary(mod)); TRUE}, error = function(e) FALSE)
				if (!shown) print(tab)
			} else {
				print(structure(tab, se_note = NULL))
			}
			if (!is.null(attr(tab, "se_note"))) cat(attr(tab, "se_note"), "\n", sep = "")
			if (isTRUE(private$cached_values$nonestimable)) {
				cat("Note: the most recent fit was flagged non-estimable (", private$cached_values$nonestimable_reason %||% "no reason recorded", ").\n", sep = "")
			}
			invisible(tab)
		},
		# Refs: DECISION-v1.1.0-TODO-299t (c); DECISION-v1.1.0-TODO-5i; v1.1.0-TODO-299 (unified_procedure_api.md §3); DECISION-v1.1.0-TODO-272d
		#' @description Standard error of the treatment effect.
		#'   Accepts the SE-producing procedures:
		#'   \code{edi_wald()}, \code{edi_bootstrap()} (n-out-of-n, ordinary or
		#'   Bayesian weights) and \code{edi_jackknife()}.
		#' @param procedure A procedure spec, a shorthand or \code{"auto"} (the class's
		#'   registered default: its Wald SE, else the jackknife).
		#' @param estimate_type \code{"auto"} (\code{"raw"}) or one of
		#'   \code{$get_supported_estimate_types()}.
		#' @param estimand \code{"auto"} (the class's default estimand, \code{"conditional"} on every class today), an
		#'   \code{\link{edi_estimand}()} spec, or a registered estimand name as shorthand for
		#'   \code{edi_estimand(<name>)}; the class offers the estimands its registry entry lists (others raise
		#'   \code{edi_estimand_not_supported}). It also sets the scale of the randomization families'
		#'   sharp-null shift.
		#' @param control An \code{edi_control()} object.
		#' @param fit A fit spec: \code{edi_ml()} (plain maximum likelihood, the default and the only fit
		#'   in this release). Part of the memo key.
		#' @return An \code{edi_result} (a numeric scalar carrying its resolved spec). A missing, zero or
		#'   non-finite Wald-type standard error gives \code{NA} with \code{attr(, "nonestimable_reason")}
		#'   saying why, not an error.
		compute_se = function(procedure = "auto", estimate_type = "auto", estimand = "auto", control = edi_control(), fit = edi_ml()){
			edi_unified_verb(self, private, "se", procedure, estimate_type, estimand, control = control, fit = fit)
		},
		# Refs: DECISION-v1.1.0-TODO-299t (c); DECISION-v1.1.0-TODO-5i; DECISION-v1.1.0-TODO-272d; v1.1.0-TODO-299 (unified_procedure_api.md §3)
		#' @description P-value for H0: treatment effect = \code{delta}.
		#' @param delta Null treatment effect.
		#' @param alternative \code{"two.sided"}, \code{"less"} or \code{"greater"}
		#'   (one-sided only where the family supports it).
		#' @param procedure A procedure spec, a shorthand or \code{"auto"} (the class's
		#'   registered default procedure).
		#' @param estimate_type \code{"auto"} or one of \code{$get_supported_estimate_types()}.
		#' @param estimand \code{"auto"} (the class's default estimand, \code{"conditional"} on every class today), an
		#'   \code{\link{edi_estimand}()} spec, or a registered estimand name as shorthand for
		#'   \code{edi_estimand(<name>)}; the class offers the estimands its registry entry lists (others raise
		#'   \code{edi_estimand_not_supported}). It also sets the scale of the randomization families'
		#'   sharp-null shift.
		#' @param control An \code{edi_control()} object.
		#' @param fit A fit spec: \code{edi_ml()} (plain maximum likelihood, the default and the only fit
		#'   in this release). Part of the memo key.
		#' @return An \code{edi_result} (a numeric scalar carrying its resolved spec). A Wald-type p-value
		#'   whose standard error is missing, zero or non-finite is \code{NA} with
		#'   \code{attr(, "nonestimable_reason")} saying why, not an error.
		compute_pval = function(delta = 0, alternative = "two.sided", procedure = "auto", estimate_type = "auto", estimand = "auto", control = edi_control(), fit = edi_ml()){
			edi_unified_verb(self, private, "pval", procedure, estimate_type, estimand, delta = delta, alternative = alternative, control = control, fit = fit)
		},
		# Refs: DECISION-v1.1.0-TODO-299t (c); DECISION-v1.1.0-TODO-5i; DECISION-v1.1.0-TODO-272d; v1.1.0-TODO-299 (unified_procedure_api.md §3)
		#' @description Confidence interval for the treatment effect.
		#' @param alpha Significance level (the interval has level \code{1 - alpha}).
		#' @param procedure A procedure spec, a shorthand or \code{"auto"}.
		#' @param estimate_type \code{"auto"} or one of \code{$get_supported_estimate_types()}.
		#' @param estimand \code{"auto"} (the class's default estimand, \code{"conditional"} on every class today), an
		#'   \code{\link{edi_estimand}()} spec, or a registered estimand name as shorthand for
		#'   \code{edi_estimand(<name>)}; the class offers the estimands its registry entry lists (others raise
		#'   \code{edi_estimand_not_supported}). It also sets the scale of the randomization families'
		#'   sharp-null shift.
		#' @param control An \code{edi_control()} object.
		#' @param fit A fit spec: \code{edi_ml()} (plain maximum likelihood, the default and the only fit
		#'   in this release). Part of the memo key.
		#' @return An \code{edi_result} (a numeric vector of length 2 carrying its resolved spec). A Wald-type
		#'   interval whose standard error is missing, zero or non-finite is \code{c(NA, NA)} with
		#'   \code{attr(, "nonestimable_reason")} saying why, not an error.
		compute_ci = function(alpha = 0.05, procedure = "auto", estimate_type = "auto", estimand = "auto", control = edi_control(), fit = edi_ml()){
			edi_unified_verb(self, private, "ci", procedure, estimate_type, estimand, alpha = alpha, control = control, fit = fit)
		},
		# Refs: DECISION-v1.1.0-TODO-299ai
		#' @description The values of one choice argument of a procedure spec that this object accepts
		#'   for a verb: exactly the values the verbs' argument check accepts,
		#'   read from the class registry (a subclass without its own entry takes its nearest registered
		#'   ancestor's) and from the object's design and data where support depends on them. Replaces the
		#'   1.0.x \code{get_supported_testing_types()}, \code{get_supported_information_preferences()} and
		#'   \code{get_supported_*bootstrap*_types()} getters.
		#' @param family The spec family: \code{"wald"}, \code{"asymp"}, \code{"param_bootstrap"},
		#'   \code{"bootstrap"}, \code{"subsampling"}, \code{"randomization"}, \code{"rand_bootstrap"},
		#'   \code{"exact"} or \code{"jackknife"} (the spec constructor \code{edi_<family>()}).
		#' @param arg A choice argument of that spec, e.g. \code{"type"}, \code{"test"}, \code{"se"}.
		#' @param verb \code{"pval"}, \code{"ci"}, \code{"se"} or \code{"estimate"}; \code{NULL} (default)
		#'   takes the first of these the argument applies to.
		#' @param ... Other arguments of the spec that the answer depends on, e.g.
		#'   \code{weights = "bayesian"} for the Bayesian bootstrap's types.
		#' @return A character vector (empty when the object offers no value, e.g. the family is not
		#'   supported). A family, argument or verb outside the schema is an error of class
		#'   \code{edi_invalid_argument}.
		#' @examples
		#' set.seed(1)
		#' des = DesignFixedBernoulli$new(n = 20, response_type = "continuous")
		#' des$add_all_subjects_to_experiment(data.frame(x = rnorm(20)))
		#' des$assign_w_to_all_subjects()
		#' des$add_all_subject_responses(rnorm(20))
		#' inf = InferenceContinOLS$new(des)
		#' inf$get_supported_values("bootstrap", "type", "ci")
		#' inf$get_supported_values("bootstrap", "type", "pval", weights = "bayesian")
		#' inf$get_supported_values("asymp", "test", "pval")
		get_supported_values = function(family, arg, verb = NULL, ...){
			edi_unified_get_supported_values(self, family, arg, verb, ...)
		},
		# Refs: v1.1.0-TODO-299 (unified_procedure_api.md §8)
		#' @description Drop every memoized unified-verb result, the pooled work
		#'   objects and the object's result caches.
		#'   Results are memoized on the resolved call,
		#'   the data and the object's documented settings; a subclass that keeps
		#'   other result-affecting state must return it from its private
		#'   \code{unified_state_key()} hook, or its users must call
		#'   \code{clear_cache()} after changing that state.
		#' @return \code{self}, invisibly.
		clear_cache = function(){
			edi_unified_clear_cache(self, private)
		},
		# Refs: v1.1.0-TODO-299 (unified_procedure_api.md §8)
		#' @description Number of memoized unified-verb results and the memory the
		#'   object's caches use.
		#' @return A named numeric vector: \code{entries}, \code{bytes}.
		cache_size = function(){
			edi_unified_cache_size(self, private)
		},
		# Refs: v1.1.0-TODO-298 part 1 (unified_procedure_api.md TODO-8)
		#' @description The named coefficient vector of the most recent full fit (intercept,
		#'   treatment and covariates):
		#'   exactly the Estimate column of the \code{get_summary()} coefficient table. The same
		#'   vector for every class that shows a full table: a model-based class whose fit has
		#'   named coefficients and whose treatment coefficient is identifiable by name. Fits the
		#'   model first when no fit is cached; never errors.
		#' @return A named numeric vector, or \code{NULL} when the class has no full fit
		#'   (model-free classes such as a log-rank class, and classes whose coefficient names do
		#'   not identify the treatment).
		get_coefficients = function(){
			edi_unified_get_coefficients(self, private)
		},
		# Refs: v1.1.0-TODO-298 part 1 (unified_procedure_api.md TODO-8); DECISION-v1.1.0-TODO-294u; DECISION-v1.1.0-TODO-298d (c)
		#' @description The covariance matrix of \code{get_coefficients()} behind a Wald standard
		#'   error: the matrix whose treatment diagonal entry is the square of
		#'   \code{compute_se(procedure = procedure)}, so it matches the Wald test and interval the
		#'   verbs compute with the same \code{procedure}. By default (\code{"auto"}) that is the
		#'   default \code{edi_wald()}, so \code{sqrt(diag(get_vcov()))} is the Std. Error column of
		#'   the no-argument \code{get_summary()} table: the sandwich (HC2, or CR2 on a cluster or
		#'   KK-pair design) on classes whose default Wald SE is one, the class's own model-based
		#'   covariance elsewhere. \code{get_vcov(edi_wald(se = "class_default"))} is the class's own
		#'   model-based covariance (for \code{InferenceContinOLS}, \code{vcov(lm())}), and
		#'   \code{get_vcov(edi_wald(se = "HC3"))} (or another HC / CR type the class offers) that
		#'   sandwich, built from the same fit. Fits the model first when no fit is cached.
		#' @param procedure \code{"auto"} (default) or an \code{edi_wald()} spec. A standard error
		#'   the class does not offer, or one for which it computes only the treatment's standard
		#'   error and not the full matrix, is refused with an error of class
		#'   \code{edi_unsupported_procedure}; any other procedure is an \code{edi_invalid_argument}.
		#' @return A symmetric numeric matrix with the coefficient names as row and column names,
		#'   or \code{NULL} when the class has no full fit or keeps no covariance matrix.
		get_vcov = function(procedure = "auto"){
			edi_unified_get_vcov(self, private, procedure)
		},
		# Refs: unified_procedure_api.md §3b
		#' @description The subsampling sensitivity diagnostic (the renamed
		#'   \code{compute_subsampling_sensitivity()}),
		#'   with B, scaling and seed taken from an \code{edi_subsampling()} spec.
		#' @param procedure An \code{edi_subsampling()} spec or \code{"auto"}.
		#' @param control An \code{edi_control()} object.
		#' @param ... Other arguments of the sensitivity diagnostic (\code{alpha}, \code{b_pow_of_n_grid}, \code{b_grid}, \code{objective}, \code{target}, \code{volatility_window}, \code{min_finite_fraction}).
		#' @return The sensitivity diagnostic list.
		get_subsampling_sensitivity = function(procedure = "auto", control = edi_control(), ...){
			edi_unified_subsampling_sensitivity(self, private, procedure, control, ...)
		},
		#' @description Duplicate this inference object
		#' @param verbose 	A flag indicating whether messages should be displayed.
		#' @param make_fork_cluster 	Whether the duplicate should be allowed to create a fork 
		#'   cluster. Default FALSE.
		#' @return 			A new \code{Inference} object with the same data
		duplicate = function(verbose = FALSE, make_fork_cluster = FALSE){
			i = self$clone()
			edi_rebind_lazy_components_after_clone(i, source_private = private)
			i$.__enclos_env__$private$verbose = verbose
			i$.__enclos_env__$private$fork_cluster = NULL
			i$.__enclos_env__$private$cached_values = list()
			i$.__enclos_env__$private$cached_values$m_cache = private$cached_values$m_cache
			i$.__enclos_env__$private$cached_values$t0s_rand = private$cached_values$t0s_rand
			i$.__enclos_env__$private$cached_values$t0s_rand_slopes = private$cached_values$t0s_rand_slopes
			# v1.1.0-TODO-299: duplicates (resampling workers included) never carry the verb memo.
			i$.__enclos_env__$private$unified_memo = NULL
			i$.__enclos_env__$private$unified_pool = NULL
			i$.__enclos_env__$private$unified_call_cache = NULL
			# v1.1.0-TODO-299 TODO-6: the other contexts' parked caches stay with the original; a
			# duplicate keeps the estimate context in effect (a worker built during a verb call
			# computes under that call's estimate type and estimand).
			i$.__enclos_env__$private$estimate_context_store = NULL
			i$.__enclos_env__$private$cached_values$t0s_rand_permutation_signature = private$cached_values$t0s_rand_permutation_signature
			i$.__enclos_env__$private$cached_values$likelihood_test_eval_cache = list()
			if (!is.null(private$active_resampling_operation)) {
				ws_val = edi_warm_start_dispatch_policy(class(self)[1], private$active_resampling_operation, n = private$des_obj$get_t())
				i$.__enclos_env__$private$fit_warm_start_enabled = ws_val
				i$.__enclos_env__$private$null_fit_warm_start_enabled = ws_val
				i$.__enclos_env__$private$active_resampling_operation = private$active_resampling_operation
			}
			if (private$has_private_method("custom_randomization_statistic_function") &&
				!is.null(i$.__enclos_env__$private$custom_randomization_statistic_function)){
				clone_private = i$.__enclos_env__$private
				fn = clone_private$custom_randomization_statistic_function
				if (bindingIsLocked("custom_randomization_statistic_function", clone_private)) {
					# Use a trick to avoid CRAN check for unsafe unlockBinding
					get("unlockBinding", envir = asNamespace("base"))("custom_randomization_statistic_function", clone_private)
				}
				clone_private[["custom_randomization_statistic_function"]] = fn
			}
			if (private$has_private_method("compiled_cpp_stat_src") &&
				!is.null(private[["compiled_cpp_stat_src"]])){
				clone_private = i$.__enclos_env__$private
				src = private[["compiled_cpp_stat_src"]]
				if (bindingIsLocked("compiled_cpp_stat_src", clone_private)) {
					get("unlockBinding", envir = asNamespace("base"))("compiled_cpp_stat_src", clone_private)
				}
				clone_private[["compiled_cpp_stat_src"]] = src
			}
			i
		},
		#' @description Return the response vector used by inference extension classes.
		#'
		#' This accessor is part of the supported extension contract for user-defined
		#' R6 inference classes. Prefer this method over direct access to private
		#' fields.
		#'
		#' @return A numeric response vector.
		get_response = function(){
			private$y
		},
		#' @description Return the treatment-assignment vector used by inference extension classes.
		#'
		#' This accessor is part of the supported extension contract for user-defined
		#' R6 inference classes. Treatment is encoded as 0/1.
		#'
		#' @return A numeric or integer 0/1 treatment vector.
		get_treatment = function(){
			private$w
		},
		#' @description Return the processed covariate matrix used by inference extension classes.
		#'
		#' This accessor returns the design object's model-matrix covariates, after
		#' the package's missingness handling and encoding, minus any columns
		#' dropped by the perfect-predictor check (so it can have fewer columns
		#' than the design object's own matrix). It may be \code{NULL} if no
		#' covariates are available.
		#'
		#' @return A numeric matrix of covariates or \code{NULL}.
		get_covariates = function(){
			X = private$des_obj$get_X()
			# v1.0.6-TODO-108: columns dropped as perfect predictors are not used by inference.
			drop = private$perfect_predictor_dropped
			if (length(drop) && !is.null(X) && !is.null(colnames(X)) && any(colnames(X) %in% drop)) {
				X = X[, !(colnames(X) %in% drop), drop = FALSE]
			}
			X
		},
		#' @description Return a data frame with response, treatment, censoring status, and covariates.
		#'
		#' This accessor is the preferred data interface for user-defined R6
		#' inference classes. It avoids reliance on private implementation fields.
		#' The returned data frame always contains \code{y}, \code{w}, and
		#' \code{dead}; covariate columns are appended when available.
		#'
		#' @return A data frame suitable for user-defined model fitting.
		get_analysis_data = function(){
			out = data.frame(
				y = private$y,
				w = private$w,
				dead = private$dead
			)
			X = self$get_covariates()
			if (!is.null(X) && length(X) > 0L) {
				X = as.data.frame(X)
				if (is.null(names(X)) || any(names(X) == "")) {
					names(X) = paste0("x", seq_len(ncol(X)))
				}
				out = cbind(out, X)
			}
			out
		},
		#' @description Return the completed design object backing this inference object.
		#'
		#' This accessor is part of the supported extension contract. Extension
		#' classes should use this method instead of \code{private$des_obj}.
		#'
		#' @return The completed \code{Design} object.
		get_design_object = function(){
			private$des_obj
		},
		#' @description Return the response type for the backing design.
		#'
		#' @return A character scalar such as \code{"continuous"},
		#'   \code{"incidence"}, \code{"proportion"}, \code{"count"},
		#'   \code{"survival"}, or \code{"ordinal"}.
		get_response_type = function(){
			private$des_obj$get_response_type()
		},
		#' @description Look up what EDI's validity registry says about the inference
		#'   procedures this object supports by default (or a chosen subset): the
		#'   regime (\code{"asymptotic"} or \code{"finite_sample"}), the expected
		#'   order of the size error, the effective-sample-size rule together with
		#'   its realised value for this object's data, the regularity of the
		#'   problem, and the basis and reference of each claim. Nothing is fitted.
		#'   The same lookup without data is
		#'   \code{\link{get_inference_procedure_validity}()}.
		#' @param procedure \code{NULL} (default) for every supported procedure, or
		#'   procedure labels as used in the \code{method} column of
		#'   \code{\link[=InferenceSuite]{run_all_inference}()} results (e.g. \code{"wald"}).
		#' @return A list with \code{expectation} (a data frame, one row per
		#'   procedure, see \code{\link{get_inference_procedure_validity}()}),
		#'   \code{measured} (\code{NULL}: no measured calibration values are
		#'   shipped yet) and \code{measured_note}.
		get_procedure_validity = function(procedure = NULL){
			edi_procedure_validity_for_object(self, procedure)
		},
		#' @description The estimands this object accepts as the verbs'
		#'   \code{estimand} argument. Classes without the
		#'   \code{\link[EDI:InferenceMarginalEstimand]{MarginalEstimand}} component
		#'   cannot switch, so this stops with an error of class
		#'   \code{"edi_estimand_not_supported"}.
		#' @return Does not return on classes without the component.
		get_supported_estimands = function(){
			private$stop_estimand_not_supported("get_supported_estimands()")
		},
		#' @description The point-estimate types this object can be requested
		#'   with the verbs' \code{estimate_type} argument. Each type is a different estimator
		#'   of the same estimand, computed from the same fitted model (a post-fit
		#'   correction), and is requested by name:
		#'   \itemize{
		#'     \item \code{"raw"}: the class's own estimator, always available (the
		#'       default);
		#'     \item \code{"param_bootstrap"}: the parametric-bootstrap
		#'       bias-corrected estimate, \code{$compute_estimate(estimate_type = "param_bootstrap")},
		#'       on classes whose parametric bootstrap can simulate from the fitted
		#'       model;
		#'     \item \code{"jackknife_bc"}: the delete-1 jackknife bias-corrected
		#'       estimate, \code{$compute_estimate(estimate_type = "jackknife_bc")}, on classes with the
		#'       \code{\link[EDI:InferenceJackknife]{jackknife}} that do not report it
		#'       as permanently unsupported.
		#'   }
		#'   The list is read from the inference class registry, the single source
		#'   of truth for it (the constructor's check and the verbs' \code{estimate_type} check
		#'   read the same entry); nothing is computed. Unless a class declares its
		#'   types, they follow its capabilities: \code{"param_bootstrap"} with the
		#'   parametric likelihood bootstrap, \code{"jackknife_bc"} with the
		#'   jackknife. Support that depends on this object rather than on the class
		#'   (whether the parametric bootstrap can simulate from this fit) is checked
		#'   when the estimate is computed.
		#'   Firth's penalized-likelihood estimate is not an estimate type: it solves
		#'   a different estimating equation (a different fit), not a correction of
		#'   this one.
		#' @return A character vector, starting with \code{"raw"}.
		get_supported_estimate_types = function(){
			edi_registered_estimate_types(class(self))
		},
		#' @description Return the model formula used for covariate adjustment.
		#' @return A formula object or \code{NULL}.
		get_model_formula = function(){
			private$model_formula
		},
		#' @description Set the optimizer used by likelihood-based inference implementations.
		#'   Changing the optimizer clears the object's cached results.
		#' @param optimization_alg The optimizer name: \code{"newton_raphson"} or
		#'   \code{"lbfgs"}, plus \code{"irls"} when IRLS is allowed (see
		#'   \code{allow_irls}). Unambiguous abbreviations (e.g. \code{"newton"}) are
		#'   accepted via \code{\link[base]{match.arg}}; any other value is an error.
		#'   \code{NULL} (the default) selects \code{default}.
		#' @param allow_irls 		Whether \code{"irls"} (Iteratively Reweighted Least Squares)
		#'   is an accepted value. Defaults to the object's current setting, which the
		#'   class constructor sets (\code{TRUE} only for classes with an IRLS fit, such
		#'   as \code{InferenceIncidLogRegr} and \code{InferenceIncidProbitRegr}).
		#' @param default 			The optimizer used when \code{optimization_alg} is
		#'   \code{NULL}. When missing or \code{NULL} it comes from the optimization
		#'   dispatch policy for this class (see
		#'   \code{\link{get_optimization_dispatch_policy}} and
		#'   \code{\link{set_optimization_dispatch_policy}}): \code{"newton_raphson"}
		#'   unless the policy names another optimizer for the class (for example
		#'   \code{"lbfgs"} for \code{InferenceSurvivalWeibullRegr}).
		#' @return Invisibly returns \code{self}.
		set_optimization_alg = function(optimization_alg = NULL, allow_irls = private$optimization_alg_allow_irls, default = private$optimization_alg_default){
			private$optimization_alg_allow_irls = allow_irls
			if (missing(default) || is.null(default)) {
				default = edi_optimization_dispatch_policy(class(self)[1])
			}
			private$optimization_alg_default = default
			new_optimization_alg = .normalize_optimizer_algorithm(
				optimization_alg,
				allow_irls = allow_irls,
				default = default
			)
			if (!identical(private$optimization_alg, new_optimization_alg) && length(private$cached_values) > 0L){
				private$cached_values = list()
			}
			private$optimization_alg = new_optimization_alg
			invisible(self)
		},
		#' @description Return the optimizer used by likelihood-based inference implementations.
		#' @return A character string naming the optimizer, or \code{NULL} when none has been set.
		get_optimization_alg = function(){
			private$optimization_alg
		},
		#' @description Set the stopping tolerance of the likelihood optimizers for this object. A fit is
		#'   converged when its gradient, measured in standard-error units (the Newton decrement
		#'   \eqn{\sqrt{g^\top H^{-1} g}}{sqrt(g' H^-1 g)}), is at most \code{convergence_tol}, so the
		#'   estimate is within about that many standard errors of the maximum likelihood estimate, whatever
		#'   the sample size or the scale of the data. The value is used by every fit the object runs
		#'   (the estimate, null and constrained refits, bootstrap and randomization replicates, and
		#'   confidence-interval inversion). Changing it clears the object's cached results and warm starts.
		#'   Only classes fitted by EDI's L-BFGS / Newton-Raphson likelihood optimizers use it; for the
		#'   others it has no effect.
		#' @param convergence_tol A single number between \code{1e-12} and \code{1e-2}, or \code{NULL}
		#'   (the default) to follow the package-wide value (\code{1e-6} unless changed with
		#'   \code{set_optimization_dispatch_policy(list(convergence_tol = ...))}). Values above
		#'   \code{1e-4} warn.
		#' @return Invisibly returns \code{self}.
		set_convergence_tol = function(convergence_tol = NULL){
			# DECISION-v1.1.0-TODO-325: per-object override of the shared optimizers' stopping rule.
			if (!is.null(convergence_tol)) convergence_tol = edi_validate_convergence_tol(convergence_tol)
			old_effective = self$get_convergence_tol()
			private$convergence_tol = convergence_tol
			if (!identical(old_effective, self$get_convergence_tol())) private$clear_convergence_dependent_state()
			invisible(self)
		},
		#' @description Return the stopping tolerance of the likelihood optimizers this object uses (see
		#'   \code{set_convergence_tol()}): its own value, else the package-wide one.
		#' @return A single number.
		get_convergence_tol = function(){
			private$convergence_tol %||% edi_convergence_tol_policy()
		},
		#' @description Set the seed for reproducibility. The seed governs every
		#'   resampling procedure of this object whose spec leaves \code{seed = "auto"}
		#'   (the randomization test and interval, the bootstraps, subsampling and the
		#'   other resampling families) and the parallel resampling workers. A procedure's
		#'   draws are made inside a save/restore of the caller's global \code{.Random.seed},
		#'   and the seed is part of the design-level randomization-draw cache key.
		#'
		#'   \code{seed = "auto"} resolves in this order: (1) the seed set here or in the
		#'   constructor; (2) the design's own \code{seed}; (3) when neither is set, one
		#'   integer drawn from the session RNG the first time any Inference object on the
		#'   design needs it, and then stored on the design. Every Inference object on an
		#'   unseeded design therefore uses that same seed: they share the design's cached
		#'   randomization draws (drawn once, not once per object), and their randomization
		#'   tests are computed against the same assignments, so differences between their
		#'   p-values come from the statistics, not from Monte Carlo noise. Steps (1) and (2)
		#'   never touch the session RNG. A seed given in the procedure spec
		#'   (e.g. \code{edi_randomization(seed = 5)}) overrides all three for that call.
		#'
		#'   For independent draws per analysis, give each Inference object its own seed
		#'   (\code{set_seed()} or the constructor's \code{seed}), or pass a seed in each
		#'   procedure spec. A design copied with \code{duplicate()} keeps the stored session
		#'   seed (as it keeps the cached draws).
		#' @param seed Integer seed for reproducibility.
		#' @return Called for its side effect of storing \code{seed} on the object; the return value is not meaningful.
		set_seed = function(seed) { private$seed = seed },
		#' @description Drop the design-level cache of randomization permutations
		#'   (shared by every inference object built on this design), so the next
		#'   randomization p-value / confidence interval redraws its permutations.
		#' @return \code{self}, invisibly.
		clear_randomization_cache = function() {
			private$des_obj_priv_int$permutations_cache = list()
			invisible(self)
		}
		),
	active = list(
		#' @field num_cores Current number of cores for this inference object.
		#'   Defaults to the global budget unless overridden on the object.
		num_cores = function(value) {
			if (missing(value)) {
				if (!is.null(private$num_cores_override)) return(private$num_cores_override)
				return(get_num_cores())
			}
			if (should_run_asserts()) {
				checkmate::assertCount(value, positive = TRUE)
			}
			private$num_cores_override = as.integer(value)
			invisible(self)
		}
	),
	private = list(
		finalize = function(){
			# We no longer own the cluster, it is global.
		},
		# Recodes a {0,1}-valued vector or matrix to a signed {-1,+1} contrast.
		# Needed only by InferenceIncidCMH/InferenceIncidExtendedRobins, whose
		# variance formulas require E_w[y'w] = 0 under any randomization scheme
		# (only true for signed coding); every other class consumes {0,1} directly.
		get_w_signed = function(w){
			2 * w - 1
		},
		# Capability check: can this concrete Inference class consume left-
		# or interval-censored survival data (Design$has_general_censoring())?
		# Default FALSE -- most survival classes still only understand
		# exact/right-censored data via get_effective_time()/
		# get_effective_dead() (see design_abstract.R). A class that adds
		# real support (e.g. InferenceSurvivalCoxPHRegr's native port of
		# icenReg's ic_sp() fit, v1.2.0-TODO-282) overrides this to TRUE via define_inference_class()'s
		# overrides$private mechanism. Checked once, centrally, in
		# initialize() below -- see interval_censored_survival_response.md
		# TODO-6.
		supports_interval_or_left_censored_data = function(){
			FALSE
		},
		# Capability check: does this concrete Inference class require a
		# blocking design (Design$is_blocking_design())? Default FALSE -- most
		# classes work on any design; a class whose initialize() unconditionally
		# rejects non-blocking designs (e.g. InferenceIncidExtendedRobins)
		# overrides this to TRUE. Mirrors supports_interval_or_left_censored_
		# data() above: a trivial, argument-less, self/private-free literal so
		# infer_inference_requires_blocking_design() (inference_class_
		# registry.R) can invoke the nearest ancestor's copy directly from the
		# generator's own private_methods list, without constructing an
		# instance, to populate InferenceSuite discovery metadata.
		requires_blocking_design = function(){
			FALSE
		},
		# Capability check: does this concrete Inference class require even
		# treatment allocation (des_obj$get_prob_T() == 0.5)? Default FALSE; a
		# class whose estimator or SE assumes 1:1 arms (InferenceIncidCMH,
		# InferenceIncidExtendedRobins) overrides this to TRUE. Same
		# argument-less literal pattern as requires_blocking_design() above, read
		# by infer_inference_requires_even_allocation() for the registry. The
		# inference-side counterpart of the design registry's
		# supports_unequal_allocation (release_v1_0_5.md TODO-183).
		requires_even_allocation = function(){
			FALSE
		},
		# Declares what treatment-effect quantity this class's compute_estimate()
		# reports -- e.g. "mean_difference", "log_odds_ratio", "log_hazard_ratio" --
		# for cross-class comparison (InferenceSuite$run_all_inference()'s
		# Combined Evidence Metric groups classes by this to avoid a
		# many-near-identical-methods family outvoting a lone distinct one; see
		# inference_suite_inspect.md's "Combined Evidence Metric" section and
		# marginal_estimand_report.md). Default NA_character_ -- declaring a
		# value is opt-in, not required; most classes have never needed to name
		# their estimand since there was no cross-class comparison consuming it
		# until now. A class that wants to participate overrides this to a
		# fixed string. Mirrors requires_blocking_design() above exactly: a
		# trivial, argument-less, self/private-free literal so
		# infer_inference_estimand_type() (inference_class_registry.R) can
		# invoke the nearest ancestor's copy directly from the generator's own
		# private_methods list, without constructing an instance, to populate
		# the class metadata registry. Declare-only -- no switching capability;
		# that is the separate, heavier `MarginalEstimand` component
		# (marginal_estimand_report.md), not this.
		get_estimand_type = function(){
			NA_character_
		},
		# TRUE while a corrected estimate is being built from the raw one (the
		# jackknife, the parametric bootstrap, compute_raw_estimate()): every
		# compute_estimate() on this object, and on the clones made meanwhile,
		# then returns the raw estimate, so a correction never recurses.
		estimate_type_force_raw = FALSE,
		# DECISION-v1.1.0-TODO-299ah: the randomization sharp-null shift of the running verb call (the response type's
		# scale), set and restored by edi_unified_with_state(); NULL outside a call (the response type's shift).
		rand_call_shift = NULL,
		# DECISION-v1.1.0-TODO-299g: TRUE while a verb call runs an exact randomization test
		# (edi_randomization(enumeration = "exact"), resolved); generate_permutations() then returns every
		# assignment of the design but the realized one. Set and restored by edi_unified_with_state(); clones share it.
		rand_call_enumeration = NULL,
		# The estimate-type vocabulary (v1.1.0-TODO-299 Phase 4 item R3), one entry
		# per type:
		#   private_method   the PRIVATE method that computes the estimate from the
		#                    raw fit (never a public method); it runs with
		#                    compute_estimate() raw (edi_typed_estimate()) and takes
		#                    the tuning_args of its tuning spec
		#   se_method        the private method giving this type's own standard
		#                    error, or NULL: the raw fit's SE. The Wald path
		#                    (edi_wald(), the class's own asymptotic test) uses it
		#                    where "wald" / "asymp" is in `families`
		#   returns_vector   TRUE when private_method returns the corrected
		#                    coefficient vector (named; the treatment entry is the
		#                    estimate), so get_summary() can show corrected
		#                    covariate rows (plan §7, v1.1.0-TODO-298)
		#   nests_resampling TRUE when the estimate is itself a resampling estimate:
		#                    refused on the bootstrap and randomization paths
		#                    (DECISION-v1.1.0-TODO-5e)
		#   families         the procedure families whose statistic reads this type
		#                    (the likelihood tests ignore every type, DECISION-v1.1.0-TODO-5a)
		#   tuning_family    the family of compute_estimate(procedure = ), the
		#                    tuning spec of a resampling type (NULL: no tuning);
		#                    tuning_default() / tuning_verb / tuning_args(spec, control)
		#                    its default spec, the verb its spec resolves under and
		#                    the private_method arguments it gives
		#   available / unavailable_reason  optional object-level support
		# Adding a correction (e.g. "cox_snell"): one entry here naming its private
		# method(s), the private method(s) on the classes that compute it, and the
		# type in the `estimate_types` of those classes' registry declarations
		# (define_inference_class() metadata and unified_api_class_support.R).
		estimate_type_vocabulary = function(){
			list(
				raw = list(private_method = "compute_raw_estimate", se_method = NULL, returns_vector = FALSE, nests_resampling = FALSE,
					families = unique(unlist(EDI_UNIFIED_FAMILIES_BY_VERB, use.names = FALSE)), tuning_family = NULL),
				param_bootstrap = list(private_method = "estimate_type_param_bootstrap", se_method = NULL, returns_vector = FALSE,
					nests_resampling = TRUE, families = c("bootstrap", "randomization"),
					tuning_family = "param_bootstrap", tuning_verb = "estimate",
					tuning_default = function() edi_param_bootstrap(statistic = "estimate"),
					tuning_args = function(spec, control) c(list(B = spec$args$B, show_progress = FALSE,
						max_attempts_per_replicate = spec$args$max_attempts_per_replicate),
						if (!identical(control$min_number_usable_samples, "auto")) list(min_number_usable_samples = control$min_number_usable_samples)),
					available = function(self, private) is.function(private$supports_param_bootstrap_estimate) &&
						isTRUE(private$supports_param_bootstrap_estimate()),
					unavailable_reason = "its parametric bootstrap cannot simulate from this fit (supports_param_bootstrap_estimate() is FALSE)."),
				jackknife_bc = list(private_method = "estimate_type_jackknife_bc", se_method = NULL, returns_vector = FALSE,
					nests_resampling = TRUE, families = c("bootstrap", "randomization"),
					tuning_family = "jackknife", tuning_verb = "se",
					tuning_default = function() edi_jackknife(),
					tuning_args = function(spec, control) list(unit = spec$args$unit))
			)
		},
		# The private methods the vocabulary names (Phase 4 item R3) are the class's own:
		# estimate_type_param_bootstrap() (InferenceParamBootstrap and its overrides) and
		# estimate_type_jackknife_bc() (InferenceJackknife and its overrides; the jackknife bias is
		# estimate_type_jackknife_bias()). The 1.0.x public compute_param_bootstrap_estimate(),
		# compute_jackknife_estimate() and compute_jackknife_bias_estimate() were removed in Phase 4.
		# Whether this class's randomization statistic
		# (compute_treatment_estimate_during_randomization_inference()) is its
		# treatment estimate. A class whose statistic is something else (a rank
		# statistic, a z score) overrides this to FALSE, and its randomization test
		# then refuses a type other than "raw" instead of resampling a different
		# statistic (InferenceAllKKWilcoxIVWC).
		randomization_statistic_is_estimate = function(){
			TRUE
		},
		# The raw estimate (the class's own estimator) whatever the current type.
		# Every internal caller that builds a corrected estimate from the raw one
		# calls this (DECISION-v1.1.0-TODO-5b (b)).
		compute_raw_estimate = function(...){
			prev = private$estimate_type_force_raw
			private$estimate_type_force_raw = TRUE
			on.exit(private$estimate_type_force_raw <- prev, add = TRUE)
			self$compute_estimate(...)
		},
		# The single typed-estimate helper: the estimate for the current type.
		# compute_estimate() routes here under a type other than "raw", and so do
		# the bootstrap worker and randomization statistic hooks. Under "raw" it is
		# exactly self$compute_estimate(...). A non-raw value is cached per type
		# (the cache is dropped when the type changes).
		compute_current_typed_estimate = function(...){
			# v1.1.0-TODO-299 (TODO-6): the effective type (a running verb call's, else the
			# stored switch); the typed value is cached in the context's partition.
			edi_typed_estimate(self, private, edi_effective_estimate_type(private), ...)
		},
		seed = NULL,
		# v1.1.0-TODO-299 Phase 1 (unified_api_verbs.R): the class's own compute_estimate()
		# behind the unified wrapper, the memo of verb results, and a per-object seed drawn
		# once when no seed was set, used only when the design cannot hold the shared session
		# seed (DECISION-v1.1.0-TODO-328: the draw normally lives on the design).
		compute_estimate_impl = NULL,
		unified_memo = NULL,
		unified_seed = NULL,
		unified_pool = NULL,
		unified_sig_cache = NULL,
		unified_call_cache = NULL,
		unified_static_caps = NULL,
		unified_lazy_installed = FALSE,
		# Draw-capture env set by edi_unified_bootstrap_dispatch_captured() while a bootstrap verb runs.
		# Declared so a user R6 subclass (locked private env) can bind it.
		unified_draws_capture = NULL,
		# The resolved sandwich `se` of a studentized resampling verb while it runs (edi_with_studentized_se(),
		# v1.1.0-TODO-294 TODO-7; NULL otherwise). Declared for the same reason.
		unified_studentized_se = NULL,
		# Per-estimate-context cache store (unified_api_family_estimate.R); declared for the same reason.
		estimate_context_store = NULL,
		estimate_context = NULL,
		# v1.1.0-TODO-299: key material for the unified verbs' memo, work-object pool and resolution
		# caches. By default the declared model-defining state (Phase 4 item R5: every constructor
		# argument or option in EDI_UNIFIED_MODEL_STATE, unified_api_verbs.R, that the object has). A
		# subclass whose own private state changes results (e.g. a tuning constant it lets users set)
		# overrides this to return that state (the declared state is still keyed), declares the field
		# in EDI_UNIFIED_MODEL_STATE, or its users must call clear_cache() after changing it;
		# otherwise a memoized result from before the change is returned.
		unified_state_key = function(){
			structure(edi_unified_model_state(private), edi_model_state = TRUE)
		},
		harden = TRUE,
		# Declared here so subclasses built with R6's default lock_objects = TRUE
		# (e.g. test-local Slow* classes) can still receive these bootstrap fields.
		bootstrap_qr_rank_certificate = NULL,
		bootstrap_qr_positive_weights = NULL,
		des_obj = NULL,		des_obj_priv_int = NULL,
		m = NULL,
		is_KK = NULL,
		has_match_structure = NULL,
		supports_design_resampling = FALSE,
		supports_design_randomization_draw = FALSE,
		supports_design_resampling_replay = FALSE,
		any_censoring = NULL,
		has_general_censoring = FALSE,
		warned_no_parallel = FALSE,
		weighted_refit_impl = NULL,
		weighted_refit_depth = 0L,
		last_weighted_refit = NULL,
		# Weighted (bootstrap-weight) refits reuse the same cache slots as the ordinary
		# unweighted fit. To keep the two apart for every class at once, the instance's
		# compute_estimate_with_bootstrap_weights() is replaced (once, at construction) by a
		# wrapper that rolls the cached results back after each call and records the weighted
		# call's own outcome in private$last_weighted_refit.
		install_weighted_refit_isolation = function(){
			if (!is.null(private$weighted_refit_impl)) return(invisible(NULL))
			orig = self[["compute_estimate_with_bootstrap_weights"]]
			# A lazy-component stub is not the real method yet; install_lazy_inference_component() calls back
			# here once the component (and so the real method) has been installed.
			if (!is.function(orig) || !is.null(attr(orig, "inference_lazy_component_stub", exact = TRUE))) return(invisible(NULL))
			private$weighted_refit_impl = orig
			wrapper = function(...) private$run_isolated_weighted_refit(...)
			environment(wrapper) = environment(orig)
			unlock = get("unlockBinding", envir = asNamespace("base"))
			if (bindingIsLocked("compute_estimate_with_bootstrap_weights", self)) {
				unlock("compute_estimate_with_bootstrap_weights", self)
			}
			self[["compute_estimate_with_bootstrap_weights"]] = wrapper
			invisible(NULL)
		},
		run_isolated_weighted_refit = function(...){
			if (private$weighted_refit_depth > 0L) return(private$weighted_refit_impl(...))
			saved_values = private$cached_values
			has_mod = exists("cached_mod", envir = private, inherits = FALSE)
			saved_mod = if (has_mod) private$cached_mod else NULL
			# The weighted fit also leaves its solution in the warm-start slots; without rolling those back the
			# next unweighted fit starts from it and stops at a different point within solver tolerance.
			saved_warm = list(
				start = private$fit_warm_start, type = private$fit_warm_start_type,
				fisher = private$fit_warm_start_fisher, weights = private$fit_warm_start_weights
			)
			private$weighted_refit_depth = private$weighted_refit_depth + 1L
			# Some classes return the weighted estimate without storing it in cached_values$beta_hat_T
			# (leaving the unweighted value there), so record what the call actually returned.
			weighted_value = NULL
			# v1.0.7-TODO-109 (-116, -118, -119): a weighted refit that returns a non-finite
			# estimate is recorded as non-estimable even when the class's own failure path did
			# not call cache_nonestimable_estimate().
			weighted_nonfinite = FALSE
			on.exit({
				cv = private$cached_values
				flag_nonfinite = weighted_nonfinite && !isTRUE(cv$nonestimable)
				private$last_weighted_refit = list(
					beta_hat_T = weighted_value %||% (if (weighted_nonfinite) NA_real_ else cv$beta_hat_T),
					s_beta_hat_T = cv$s_beta_hat_T,
					df = cv$df,
					nonestimable = isTRUE(cv$nonestimable) || weighted_nonfinite,
					nonestimable_stage = if (flag_nonfinite) "estimate" else cv$nonestimable_stage,
					nonestimable_reason = if (flag_nonfinite) "weighted_refit_estimate_not_finite" else cv$nonestimable_reason,
					cached_values = cv,
					cached_mod = if (exists("cached_mod", envir = private, inherits = FALSE)) private$cached_mod else NULL,
					# The weighted fit's own warm start, captured before it's rolled back below so
					# a subsequent unweighted fit doesn't inherit it. Read this (not
					# get_fit_warm_start(), which reflects the rolled-back state) to inspect what
					# the weighted call itself converged to.
					fit_warm_start = list(
						start = private$fit_warm_start, type = private$fit_warm_start_type,
						fisher = private$fit_warm_start_fisher, weights = private$fit_warm_start_weights
					)
				)
				private$cached_values = saved_values
				private$fit_warm_start = saved_warm$start
				private$fit_warm_start_type = saved_warm$type
				private$fit_warm_start_fisher = saved_warm$fisher
				private$fit_warm_start_weights = saved_warm$weights
				if (has_mod) {
					private$cached_mod = saved_mod
				} else if (exists("cached_mod", envir = private, inherits = FALSE)) {
					try(rm("cached_mod", envir = private), silent = TRUE)
				}
				private$weighted_refit_depth = private$weighted_refit_depth - 1L
			}, add = TRUE)
			out = private$weighted_refit_impl(...)
			v = suppressWarnings(as.numeric(out)[1L])
			if (length(v) == 1L && is.finite(v)) weighted_value = v else weighted_nonfinite = TRUE
			out
		},
		# Outcome of the most recent weighted refit (its standard error, non-estimability).
		weighted_refit_se = function(){
			as.numeric(private$last_weighted_refit$s_beta_hat_T %||% NA_real_)[1L]
		},
		weighted_refit_is_nonestimable = function(type = "any"){
			r = private$last_weighted_refit
			if (is.null(r) || !isTRUE(r$nonestimable)) return(FALSE)
			identical(type, "any") || identical(r$nonestimable_stage, type)
		},
		fork_cluster = NULL,
		verbose = FALSE,
		n = NULL,
		p = NULL,
		prob_T = NULL,
		y = NULL,
		w = NULL,
		dead = NULL,
		y_L = NULL,
		y_R = NULL,
		y_temp = NULL,
		X = NULL,
		# v1.0.6-TODO-108 perfect-predictor check: NULL (not run), "pending" (too few
		# responses; re-run lazily), "done"; the unreduced covariates; the dropped names.
		perfect_predictor_state = NULL,
		perfect_predictor_full_X = NULL,
		perfect_predictor_n_recorded = NULL,
		perfect_predictor_dropped = character(0),
		model_formula = NULL,
		smart_cold_start_default = NULL,
		optimization_alg = NULL,
		# DECISION-v1.1.0-TODO-325: NULL follows the package-wide policy (get_convergence_tol()).
		convergence_tol = NULL,
		# Drop every result computed under another convergence_tol: cached fits and values, and the warm
		# starts (a warm start from a looser fit would carry its distance from the maximum into the next fit).
		clear_convergence_dependent_state = function(){
			private$cached_values = list()
			if (is.function(private$clear_fit_warm_start)) private$clear_fit_warm_start()
			private$likelihood_null_warm_cache = NULL
			if (exists("cached_mod", envir = private, inherits = FALSE)) private$cached_mod = NULL
			invisible(NULL)
		},
		optimization_alg_allow_irls = FALSE,
		optimization_alg_default = "lbfgs",
		active_resampling_operation = NULL,
		cluster_independence_warned = NULL,
		# edi_warn_count_arm_without_events_once() has warned on this object (v1.0.7-TODO-290).
		count_arm_without_events_warned = FALSE,
		fit_warm_start_enabled = TRUE,
		null_fit_warm_start_enabled = TRUE,
		reusable_bootstrap_worker_enabled = TRUE,
		fit_warm_start = NULL,
		fit_warm_start_type = NULL,
		fit_warm_start_fisher = NULL,
		fit_warm_start_weights = NULL,
		likelihood_null_warm_cache = NULL,
		reduced_design_keep_cache = NULL,
		fixed_covariate_keep_cache = NULL,
		# fit_with_hardened_qr_column_dropping()'s last rank-deficient keep set
		# (v1.0.7-TODO-251); revalidated on every use, so it never goes stale.
		hardened_qr_keep_hint = NULL,
		cached_design_matrix = NULL,
		cached_w_for_design_matrix = NULL,
		cached_harden_for_design_matrix = NULL,
		cached_hardened_X_cov = NULL,
		cached_reduced_X = NULL,
		cached_X_full_for_reduced = NULL,
		cached_keep_for_reduced = NULL,
		cached_j_treat_for_reduced = NULL,
		cached_vc_params = NULL,
		xm_structural = NULL,
		xm_m_vec = NULL,
		lin_xm_structural = NULL,
		lin_xm_m_vec = NULL,
			cached_values = list(),
			num_cores_override = NULL,
		# Returns the number of C++ OpenMP threads to use for a parallel C++ function
		# with n_work_items items of work. Caps threads so that each thread handles
		# at least 10 items; for tiny r/B values this prevents thread-management
		# overhead from dominating over the actual computation.
		n_cpp_threads = function(n_work_items) {
			min(self$num_cores, max(1L, as.integer(n_work_items) %/% 10L))
		},
		parallel_dispatch_policy = function(operation) {
			edi_parallel_dispatch_policy(
				inference_class = class(self)[1],
				response_type = private$des_obj$get_response_type(),
				operation = operation
			)
		},
		effective_parallel_cores = function(operation, requested_cores = self$num_cores) {
			requested_cores = max(1L, as.integer(requested_cores))
			policy = private$parallel_dispatch_policy(operation)
			if (requested_cores > 1L && isTRUE(policy$force_serial)) {
				return(1L)
			}
			requested_cores
		},
		clear_nonestimable_state = function(){
			private$cached_values$nonestimable = FALSE
			private$cached_values$nonestimable_reason = NULL
			private$cached_values$nonestimable_stage = NULL
			invisible(NULL)
		},
		warm_start_on_separation_boundary = function(start){
			FALSE
		},
		clear_fit_warm_start = function(){
			private$fit_warm_start = NULL
			private$fit_warm_start_type = NULL
			private$fit_warm_start_fisher = NULL
			private$fit_warm_start_weights = NULL
			invisible(NULL)
		},
		set_fit_warm_start = function(start, type = c("beta", "params"), fisher = NULL, weights = NULL, force_pd = TRUE){
			if (!isTRUE(private$fit_warm_start_enabled)) {
				private$clear_fit_warm_start()
				return(invisible(NULL))
			}
			# v1.0.6-TODO-216: a class can refuse a start that sits on a separation
			# boundary (warm_start_on_separation_boundary(), FALSE by default); such
			# a start is never stored, so later fits cold-start like a fresh object.
			if (isTRUE(private$warm_start_on_separation_boundary(start))) {
				private$clear_fit_warm_start()
				return(invisible(NULL))
			}
			
			# Resampling fits should not replace the primary MLE warm state.
			# Randomization is the intentional exception: for concave likelihoods
			# it chains sequentially across permutations by updating the worker
			# warm start after each successful null fit (nonconcave ones restart
			# every permutation from the full-data MLE; see
			# compute_randomization_distr_via_reused_worker_states()).
			if (!is.null(private$active_resampling_operation) &&
					!identical(private$active_resampling_operation, "rand")) {
				return(invisible(NULL))
			}
			
			if (isTRUE(force_pd)) {
				# Direct trusted path: skip all checks
				private$fit_warm_start = start
				private$fit_warm_start_type = if (is.character(type)) type[1L] else "beta"
				private$fit_warm_start_fisher = fisher
				private$fit_warm_start_weights = weights
				return(invisible(NULL))
			}
			
			type = match.arg(type)
			if (is.null(start)) {
				private$clear_fit_warm_start()
				return(invisible(NULL))
			}
			start = as.numeric(start)
			if (!length(start) || any(!is.finite(start))) {
				private$clear_fit_warm_start()
				return(invisible(NULL))
			}
			private$fit_warm_start = start
			private$fit_warm_start_type = type
			
			if (!is.null(fisher) && is.matrix(fisher)) {
				fisher = as.matrix(fisher)
				if (nrow(fisher) == length(start) && ncol(fisher) == length(start) && all(is.finite(fisher))) {
					fisher = (fisher + t(fisher)) / 2
					is_pd = isTRUE(tryCatch({
						chol(fisher)
						TRUE
					}, error = function(e) FALSE))
					private$fit_warm_start_fisher = if (is_pd) fisher else NULL
				} else {
					private$fit_warm_start_fisher = NULL
				}
			} else {
				private$fit_warm_start_fisher = NULL
			}
			
			if (!is.null(weights)) {
				weights = as.numeric(weights)
				if (length(weights) > 0 && all(is.finite(weights))) {
					private$fit_warm_start_weights = weights
				} else {
					private$fit_warm_start_weights = NULL
				}
			} else {
				private$fit_warm_start_weights = NULL
			}
			invisible(NULL)
		},
		get_fit_warm_start = function(type = c("beta", "params")){
			if (!isTRUE(private$fit_warm_start_enabled)) return(NULL)
			type = match.arg(type)
			if (!identical(private$fit_warm_start_type, type)) return(NULL)
			start = private$fit_warm_start
			if (is.null(start) || !length(start) || any(!is.finite(start))) return(NULL)
			start
		},
		get_fit_warm_start_for_length = function(type = c("beta", "params"), expected_length = NULL){
			start = private$get_fit_warm_start(match.arg(type))
			if (is.null(start) || is.null(expected_length)) return(start)
			expected_length = as.integer(expected_length)[1L]
			if (!is.finite(expected_length) || expected_length < 1L) return(NULL)
			if (length(start) != expected_length) return(NULL)
			start
		},
		get_fit_warm_start_fisher = function(expected_dim = NULL){
			if (!isTRUE(private$fit_warm_start_enabled)) return(NULL)
			fisher = private$fit_warm_start_fisher
			if (is.null(fisher)) return(NULL)
			if (!is.null(expected_dim)) {
				expected_dim = as.integer(expected_dim)[1L]
				if (nrow(fisher) != expected_dim || ncol(fisher) != expected_dim) return(NULL)
			}
			fisher
		},
		get_fit_warm_start_weights = function(expected_n = NULL){
			if (!isTRUE(private$fit_warm_start_enabled)) return(NULL)
			w = private$fit_warm_start_weights
			if (is.null(w)) return(NULL)
			if (!is.null(expected_n)) {
				expected_n = as.integer(expected_n)[1L]
				if (length(w) != expected_n) return(NULL)
			}
			w
		},
		clear_likelihood_null_warm_cache = function(){
			private$likelihood_null_warm_cache = list()
			invisible(NULL)
		},
		clear_likelihood_test_eval_cache = function(){
			private$cached_values$likelihood_test_eval_cache = list()
			invisible(NULL)
		},
		get_likelihood_test_eval_cache = function(){
			cache = private$cached_values$likelihood_test_eval_cache
			# v1.1.0-TODO-299: the memo holds values computed under one information preference and
			# likelihood-test variance (the call's context); under another it is dropped, and a changed
			# information preference forgets the information source last used, as the 1.0.x setters did.
			cc = edi_likelihood_test_cache_context(private)
			was = private$cached_values$likelihood_test_eval_cache_context
			if (!identical(was, cc)) {
				if (!is.null(was) && !identical(was[["information"]], cc[["information"]])) private$information_source_used = NULL
				cache = list()
				private$cached_values$likelihood_test_eval_cache = cache
				private$cached_values$likelihood_test_eval_cache_context = cc
			}
			if (is.null(cache)) {
				cache = list()
				private$cached_values$likelihood_test_eval_cache = cache
			}
			cache
		},
		normalize_likelihood_test_delta = function(delta){
			delta = as.numeric(delta)[1L]
			if (!is.finite(delta)) return(delta)
			if (identical(delta, 0) || abs(delta) < .Machine$double.eps) return(0)
			delta
		},
		likelihood_test_delta_key = function(testing_type, delta){
			delta = private$normalize_likelihood_test_delta(delta)
			paste0(as.character(testing_type)[1L], "::", sprintf("%.17g", delta))
		},
		get_likelihood_test_eval_entry = function(testing_type, delta){
			cache = private$get_likelihood_test_eval_cache()
			cache[[private$likelihood_test_delta_key(testing_type, delta)]]
		},
		set_likelihood_test_eval_entry = function(testing_type, delta, entry){
			cache = private$get_likelihood_test_eval_cache()
			cache[[private$likelihood_test_delta_key(testing_type, delta)]] = entry
			private$cached_values$likelihood_test_eval_cache = cache
			invisible(entry)
		},
		get_likelihood_null_warm_state = function(key){
			if (!isTRUE(private$null_fit_warm_start_enabled)) return(NULL)
			cache = private$likelihood_null_warm_cache
			if (is.null(cache) || is.null(cache[[key]])) return(NULL)
			cache[[key]]
		},
		set_likelihood_null_warm_state = function(key, delta, start){
			if (!isTRUE(private$null_fit_warm_start_enabled)) return(invisible(NULL))
			if (is.null(private$likelihood_null_warm_cache)) private$likelihood_null_warm_cache = list()
			private$likelihood_null_warm_cache[[key]] = list(delta = as.numeric(delta)[1L], start = start)
			invisible(NULL)
		},
		use_reusable_bootstrap_worker = function(){
			isTRUE(private$reusable_bootstrap_worker_enabled) &&
				private$has_private_method("supports_reusable_bootstrap_worker") &&
				isTRUE(tryCatch(private$supports_reusable_bootstrap_worker(), error = function(e) FALSE))
		},
		cache_nonestimable_estimate = function(reason = "not_estimable"){
			private$cached_values$beta_hat_T = NA_real_
			private$cached_values$s_beta_hat_T = NA_real_
			private$cached_values$nonestimable = TRUE
			private$cached_values$nonestimable_reason = as.character(reason)[1L]
			private$cached_values$nonestimable_stage = "estimate"
			if (is.null(private$cached_values$df)) private$cached_values$df = NA_real_
			invisible(NULL)
		},
		# A request for a procedure this class does not support (documented
		# stub). Unlike cache_nonestimable_se()/cache_nonestimable_estimate()
		# it must NOT touch the estimate/SE/df caches or the nonestimable
		# state: the fit itself is fine, only the requested procedure is not
		# available (TODO-116). It signals a classed warning
		# (edi_unsupported_procedure) so callers are not silently handed NA,
		# and records the reason for diagnostics.
		# v1.0.6-TODO-149 item (4): the shared error for the root set_estimand() /
		# get_supported_estimands(), which classes composing MarginalEstimand replace.
		stop_estimand_not_supported = function(method){
			cls = class(self)[1L]
			stop(structure(
				class = c("edi_estimand_not_supported", "error", "condition"),
				list(
					message = sprintf(paste0("%s does not support %s: only its default (\"conditional\") estimand ",
						"is available, i.e. the treatment effect the class reports (for a regression model, the ",
						"model-scale coefficient); marginal estimands are not available for this class in this release."),
						cls, method),
					call = NULL,
					inference_class = cls
				)
			))
		},
		signal_unsupported_procedure = function(reason){
			reason = as.character(reason)[1L]
			private$cached_values$unsupported_procedure_reason = reason
			warning(structure(
				class = c("edi_unsupported_procedure", "warning", "condition"),
				list(
					message = sprintf("%s: this procedure is not supported by %s (%s); returning NA.",
						class(self)[1L], class(self)[1L], reason),
					call = NULL,
					reason = reason
				)
			))
			invisible(NULL)
		},
		# A failure that belongs to ONE procedure (jackknife, a bootstrap CI,
		# a gated asymptotic path, ...) while the primary fit is fine. Unlike
		# cache_nonestimable_se()/cache_nonestimable_estimate() it never
		# touches the estimate/SE/df caches or the nonestimable flag, so the
		# Wald SE, p-value and is_nonestimable() are unchanged (TODO-116). The
		# reason is kept per procedure in
		# cached_values$procedure_failure_reason[[procedure]].
		cache_procedure_failure = function(procedure, reason){
			pf = private$cached_values$procedure_failure_reason
			if (!is.list(pf)) pf = list()
			pf[[as.character(procedure)[1L]]] = as.character(reason)[1L]
			private$cached_values$procedure_failure_reason = pf
			invisible(NULL)
		},
		cache_nonestimable_se = function(reason = "standard_error_unavailable"){
			if (is.null(private$cached_values$beta_hat_T)) private$cached_values$beta_hat_T = NA_real_
			private$cached_values$s_beta_hat_T = NA_real_
			private$cached_values$nonestimable = TRUE
			private$cached_values$nonestimable_reason = as.character(reason)[1L]
			private$cached_values$nonestimable_stage = "se"
			if (is.null(private$cached_values$df)) private$cached_values$df = NA_real_
			invisible(NULL)
		},
			par_lapply = function(X, FUN, n_cores = self$num_cores, budget = 1L, show_progress = FALSE, export_list = NULL){
				if (length(X) == 0L) return(list())
				n_cores = max(1L, min(as.integer(n_cores), length(X)))
				budget = max(1L, as.integer(budget))
				deadline = suppressWarnings(as.numeric(getOption("EDI.ci_timeout_deadline", default = NA_real_))[1L])
				has_deadline = is.finite(deadline)
				check_deadline = function(label = "Parallel task") {
					if (has_deadline && proc.time()[["elapsed"]] >= deadline) {
						stop(paste0(label, " reached elapsed time limit"), call. = FALSE)
					}
					invisible(NULL)
				}
				# Do not let the worker wrapper's lexical environment retain X, chunks,
				# or other parent-call temporaries. The payload for a worker is the
				# assigned chunk plus the FUN it actually needs, not the whole batch.
				deadline_env = new.env(parent = baseenv())
				deadline_env$has_deadline = has_deadline
				deadline_env$deadline = deadline
				environment(check_deadline) = deadline_env
				# In the comprehensive-test harness the parent process owns the timeout.
				# Do deadline-bound work serially so socket/fork workers cannot hide a slow
				# chunk from R.utils::withTimeout or stale worker options.
				if (has_deadline) n_cores = 1L
				chunk_count = min(length(X), max(1L, 4L * n_cores))
				chunk_size = max(1L, ceiling(length(X) / chunk_count))
				chunks = split(X, ceiling(seq_along(X) / chunk_size))
				# Run a whole chunk under the requested worker budget so we do not
				# pay scheduler/export overhead once per iteration.
				RUN_CHUNK = function(chunk) {
					check_deadline()
					ns = asNamespace("EDI")
					edi_env = ns$edi_env
					prev_override = edi_env$num_cores_override
					prev_threads = edi_env$last_set_threads
					if (is.null(prev_threads) || length(prev_threads) != 1L || !is.finite(prev_threads)) {
						prev_threads = 1L
					}
					assign("num_cores_override", budget, envir = edi_env)
					ns$set_package_threads(budget)
					on.exit({
						assign("num_cores_override", prev_override, envir = edi_env)
						ns$set_package_threads(prev_threads)
					}, add = TRUE)
					out = lapply(chunk, function(x) {
						check_deadline()
						FUN(x)
					})
					check_deadline()
					out
				}
				run_chunk_env = new.env(parent = asNamespace("EDI"))
				run_chunk_env$FUN = FUN
				run_chunk_env$budget = budget
				run_chunk_env$check_deadline = check_deadline
				environment(RUN_CHUNK) = run_chunk_env
				flatten_chunk_results = function(results) {
					if (length(results) == 0L) return(list())
					unlist(results, recursive = FALSE, use.names = FALSE)
				}
				if (n_cores <= 1L) {
					if (!is.null(private$seed)) {
						had = exists(".Random.seed", envir = .GlobalEnv, inherits = FALSE)
						if (had) old = get(".Random.seed", envir = .GlobalEnv, inherits = FALSE)
						on.exit(if (had) assign(".Random.seed", old, envir = .GlobalEnv) else rm(".Random.seed", envir = .GlobalEnv), add = TRUE)
						set.seed(private$seed)
					}
					return(RUN_CHUNK(X))
				}
				# v1.0.7-TODO-74: user-written methods (a custom fit()) may call helpers
				# defined in the global environment after the workers started; ship them.
				user_globals = collect_user_global_dependencies(self)
				if (length(user_globals)) {
					export_list = c(export_list, user_globals[setdiff(names(user_globals), names(export_list))])
				}
				global_cl = get_global_fork_cluster()
				global_mirai_cores = get_global_mirai_cores()
				if (!is.null(global_cl)){
					worker_cl = global_cl[seq_len(min(n_cores, length(global_cl)))]
					if (!is.null(private$seed)) parallel::clusterSetRNGStream(worker_cl, private$seed)
					tryCatch({
						if (!is.null(export_list) && length(export_list) > 0L) {
							export_env = list2env(export_list, parent = emptyenv())
							parallel::clusterExport(worker_cl, names(export_list), envir = export_env)
						}
						flatten_chunk_results(parallel::parLapply(worker_cl, chunks, RUN_CHUNK))
					}, error = function(e) {
					# If the persistent cluster has been killed externally (for example by a
					# timeout watchdog), replace it with a fresh one and retry once.
					# This prevents stale socket connections from poisoning subsequent calls.
					msg = conditionMessage(e)
						if (.Platform$OS.type == "unix" &&
							grepl("connection|serialize|unserialize|postNode|sendData|recvData", msg, ignore.case = TRUE)) {
							try(parallel::stopCluster(global_cl), silent = TRUE)
							fresh_cl = make_configured_fork_cluster(n_cores)
							edi_env$global_fork_cluster = fresh_cl
							fresh_worker_cl = fresh_cl[seq_len(min(n_cores, length(fresh_cl)))]
							if (!is.null(private$seed)) parallel::clusterSetRNGStream(fresh_worker_cl, private$seed)
							return(flatten_chunk_results(parallel::parLapply(fresh_worker_cl, chunks, RUN_CHUNK)))
						}
							stop(e)
					})
				} else if (!is.null(global_mirai_cores)){
					ensure_mirai_daemons(global_mirai_cores)
					seed_val = private$seed
					submit_chunk = function(chunk, i) {
						chunk_seed = if (!is.null(seed_val)) seed_val + i else NULL
						mirai::mirai({
							if (!is.null(chunk_seed)) set.seed(chunk_seed)
							if (length(user_globals)) list2env(user_globals, envir = globalenv())
							RUN_CHUNK(chunk)
						}, RUN_CHUNK = RUN_CHUNK, chunk = chunk, chunk_seed = chunk_seed, user_globals = user_globals)
					}
					results = run_mirai_window(chunks, submit_chunk, min(n_cores, global_mirai_cores))
					if (is.null(results)) {
						stop(
							"mirai daemons died while running inference chunks; ",
							"aborting instead of hanging. Rerun, use num_cores = 1, or investigate ",
							"daemon launch failures (system load, memory pressure, R_LIBS ",
							"visibility for workers)."
						)
					}
					flatten_chunk_results(results)
				} else if (.Platform$OS.type != "unix"){
					if (!isTRUE(private$warned_no_parallel)){
						message("Parallelism (num_cores > 1) requires the 'mirai' package on non-Unix systems. Install it with install.packages('mirai'). Falling back to serial computation.")
						private$warned_no_parallel = TRUE
					}
					RUN_CHUNK(X)
				} else {
					# Unix with no pre-existing cluster: create one lazily and cache it for
					# subsequent calls, giving the same persistent-cluster performance path.
					lazy_cl = make_configured_fork_cluster(n_cores)
					edi_env$global_fork_cluster = lazy_cl
					lazy_worker_cl = lazy_cl[seq_len(min(n_cores, length(lazy_cl)))]
					if (!is.null(private$seed)) parallel::clusterSetRNGStream(lazy_worker_cl, private$seed)
					flatten_chunk_results(parallel::parLapply(lazy_worker_cl, chunks, RUN_CHUNK))
				}
			},
		stable_signature = function(obj){
			# Memoization cache key over the FULL serialized content. An earlier
			# strided ~258-byte subsample was O(1) but collided for distinct
			# 0/1 integer permutation matrices of the same shape (differing
			# only at unsampled bytes), so a cached randomization distribution
			# could be served for a different permutation set. digest's
			# xxhash64 over the raw serialization is a single C pass, cheap
			# enough for the r-by-n w_mat that is re-hashed on every CI-search
			# bisection step.
			raw_sig = serialize(obj, NULL, xdr = FALSE)
			n_bytes = length(raw_sig)
			if (n_bytes == 0L) return("0:0")
			paste(n_bytes, digest::digest(raw_sig, algo = "xxhash64", serialize = FALSE), sep = ":")
		},
		extract_dollar_paths = function(expr){
			# Deliberately retain both a complete `$` chain and the prefix chains
			# encountered while walking its parent expression (for example a$b$c
			# yields c("a", "b", "c") and c("a", "b")).  This conservative,
			# documented contract is pinned by the focused helper regression.
			paths = list()
			if (is.call(expr)) {
				if (identical(expr[[1]], as.name("$")) && length(expr) == 3L) {
					path = private$resolve_dollar_path(expr)
					if (!is.null(path)) paths = c(paths, list(path))
				}
				for (i in seq_along(expr)[-1]) {
					paths = c(paths, private$extract_dollar_paths(expr[[i]]))
				}
			}
			paths
		},
		resolve_dollar_path = function(expr){
			if (is.symbol(expr)) return(as.character(expr))
			if (is.call(expr) && identical(expr[[1]], as.name("$")) && length(expr) == 3L) {
				parent_path = private$resolve_dollar_path(expr[[2]])
				child_name = if (is.symbol(expr[[3]])) as.character(expr[[3]]) else NULL
				if (is.null(parent_path) || is.null(child_name)) return(NULL)
				return(c(parent_path, child_name))
			}
			NULL
		},
		has_private_method = function(method_name){
			method_name %in% names(private)
		},
			object_has_private_method = function(obj, method_name){
				method_name %in% names(obj$.__enclos_env__$private)
			},
			get_or_create_fork_cluster = function(){
				cl = get_global_fork_cluster()
				if (should_run_asserts()) {
					if (is.null(cl)) {
						stop("No global fork cluster is initialized. Call set_num_cores() first.")
					}
				}
				cl
			},
			# Design-mechanism refusals (owner ruling 2026-12-03): the registry already drops these
			# capabilities for the design (get_design_mechanism_excluded_inference_capabilities()), so they
			# raise the classed unsupported-procedure error and run whether or not assertions are on.
			assert_design_supports_resampling = function(method_family){
				if (isTRUE(private$supports_design_resampling)) return(invisible(NULL))
				edi_raise_unsupported_procedure_message(self, edi_design_refusal_procedure(method_family),
					"design_has_no_resampling", paste0(method_family, " is not available for plain DesignFixed objects. Use asymptotic inference or a concrete design subclass."))
			},
			# Narrower than assert_design_supports_resampling above: for methods that
			# actually invoke the design's own randomization mechanism (see
			# Design$supports_randomization_draw()/supports_resampling_replay()'s
			# documentation, fix_design_hierarchy.md "Observational Design Migration").
			assert_design_supports_randomization_draw = function(method_family){
				if (isTRUE(private$supports_design_randomization_draw)) return(invisible(NULL))
				edi_raise_unsupported_procedure_message(self, edi_design_refusal_procedure(method_family),
					"design_has_no_randomization_draw", paste0(method_family, " is not available for this design (no randomization mechanism to draw a fresh assignment from). Use asymptotic inference, plain nonparametric/Bayesian bootstrap, or a concrete design subclass with a randomization mechanism."))
			},
			assert_design_supports_resampling_replay = function(method_family){
				if (isTRUE(private$supports_design_resampling_replay)) return(invisible(NULL))
				edi_raise_unsupported_procedure_message(self, edi_design_refusal_procedure(method_family),
					"design_has_no_resampling_replay", paste0(method_family, " is not available for this design (no randomization mechanism to replay against resampled data). Use asymptotic inference, plain nonparametric/Bayesian bootstrap, or a concrete design subclass with a randomization mechanism."))
			},
		create_design_matrix = function(){
			dm = private$cached_design_matrix
			if (!is.null(dm)) return(dm)
			
			Xc = private$cached_hardened_X_cov
			if (is.null(Xc)) {
				Xc_raw = private$get_X()
				if (is.null(Xc_raw) || !ncol(Xc_raw)) {
					Xc = NULL
				} else {
					Xc = as.matrix(Xc_raw)
					if (is.null(colnames(Xc))) {
						colnames(Xc) = paste0("x", seq_len(ncol(Xc)))
					}
					if (isTRUE(private$harden)){
						Xc = drop_highly_correlated_cols(Xc, threshold = 0.999)$M
					}
					private$cached_hardened_X_cov = Xc
				}
			}

			if (is.null(Xc)) {
				X_full = cbind(`(Intercept)` = 1, treatment = private$w)
			} else {
				X_full = cbind(`(Intercept)` = 1, treatment = private$w, Xc)
			}
			
			if (isTRUE(private$harden) && ncol(X_full) > 2L){
				# v1.0.7-TODO-251: the shared kernel, intercept and treatment required;
				# warns once if the treatment is not identified (DECISION-v1.0.7-TODO-254).
				X_full = edi_reduce_preserve_cols(X_full, c(1L, 2L), treatment_col = 2L, self = self, private = private)$X
			}
			private$cached_design_matrix = X_full
			X_full
		},
		get_X = function(){
			# v1.0.6-TODO-108: lazy perfect-predictor check when responses were missing at construction.
			if (identical(private$perfect_predictor_state, "pending")) edi_perfect_predictor_check(self, private, lazy = TRUE)
			if (!is.null(private$X)) return(private$X)  # transient bootstrap override
			# Sequential designs can retain the previous matrix while adding a
			# subject marks it stale.  Inference construction must not capture that
			# shorter matrix: it needs the same lazy-current guarantee as the
			# design's public get_X().
			if (is.null(private$des_obj_priv_int$X) ||
					isTRUE(private$des_obj_priv_int$model_matrix_stale))
				private$des_obj_priv_int$covariate_impute_if_necessary_and_then_create_model_matrix()
			private$des_obj_priv_int$X
		},
		reduce_treatment_only_design_fast = function(X_full){
			if (is.null(dim(X_full)) || ncol(X_full) != 2L || nrow(X_full) == 0L) return(NULL)
			X_mat = as.matrix(X_full)
			intercept = as.numeric(X_mat[, 1L])
			treatment = as.numeric(X_mat[, 2L])
			if (any(!is.finite(intercept)) || any(!is.finite(treatment))) return(NULL)
			if (any(intercept != intercept[1L])) return(NULL)
			if (any(treatment != treatment[1L])) {
				private$reduced_design_keep_cache = c(1L, 2L)
				return(list(X = X_mat, keep = c(1L, 2L), j_treat = 2L))
			}
			list(X = NULL, keep = 1L, j_treat = NA_integer_)
		},
		try_cached_reduced_design_keep = function(X_full, keep = private$reduced_design_keep_cache){
			if (is.null(keep) || !length(keep)) return(NULL)
			
			# Fast track: if we have a fully cached reduced matrix and X_full is the same
			if (!is.null(private$cached_reduced_X) && 
				identical(X_full, private$cached_X_full_for_reduced) &&
				identical(keep, private$cached_keep_for_reduced)) {
				return(list(X = private$cached_reduced_X, keep = keep, j_treat = private$cached_j_treat_for_reduced))
			}

			keep = sort(unique(as.integer(keep)))
			if (any(!is.finite(keep)) || any(keep < 1L) || any(keep > ncol(X_full)) || !(2L %in% keep)) {
				return(NULL)
			}
			X_try = as.matrix(X_full[, keep, drop = FALSE])
			
			# Avoid QR for simple treatment-only designs
			if (ncol(X_try) == 2L) {
				fast = private$reduce_treatment_only_design_fast(X_try)
				if (!is.null(fast) && !is.null(fast$X)) {
					res = list(X = X_try, keep = keep, j_treat = match(2L, keep))
					private$cached_reduced_X = res$X
					private$cached_X_full_for_reduced = X_full
					private$cached_keep_for_reduced = keep
					private$cached_j_treat_for_reduced = res$j_treat
					return(res)
				}
				return(NULL)
			}
			
			if (qr(X_try)$rank != ncol(X_try)) return(NULL)
			res = list(X = X_try, keep = keep, j_treat = match(2L, keep))
			private$cached_reduced_X = res$X
			private$cached_X_full_for_reduced = X_full
			private$cached_keep_for_reduced = keep
			private$cached_j_treat_for_reduced = res$j_treat
			return(res)
		},
		reduce_design_matrix_preserving_treatment = function(X_full){
			if (!private$harden) {
				X_mat = as.matrix(X_full)
				return(list(X = X_mat, keep = seq_len(ncol(X_mat)), j_treat = 2L))
			}
			fast = private$reduce_treatment_only_design_fast(X_full)
			if (!is.null(fast)) return(fast)
			cached = private$try_cached_reduced_design_keep(X_full)
			if (!is.null(cached)) return(cached)
			# DECISION-v1.0.7-TODO-254: the shared helper (design order, treatment check).
			reduced = edi_reduce_preserve_cols(as.matrix(X_full), c(1L, 2L), treatment_col = 2L, self = self, private = private)
			keep = as.integer(reduced$keep)
			if (!(2L %in% keep)) return(list(X = NULL, keep = keep, j_treat = NA_integer_))
			private$reduced_design_keep_cache = keep
			list(
				X = reduced$X,
				keep = keep,
				j_treat = match(2L, keep)
			)
		},
		reduce_design_matrix_preserving_treatment_fixed_covariates = function(X_full){
			if (!private$harden) {
				X_mat = as.matrix(X_full)
				return(list(X = X_mat, keep = seq_len(ncol(X_mat)), j_treat = 2L))
			}
			fast = private$reduce_treatment_only_design_fast(X_full)
			if (!is.null(fast)) return(fast)
			if (is.null(dim(X_full)) || ncol(X_full) <= 2L) return(private$reduce_design_matrix_preserving_treatment(X_full))
			cached = private$try_cached_reduced_design_keep(X_full)
			if (!is.null(cached)) return(cached)
			other_cols = c(1L, seq.int(3L, ncol(X_full)))
			keep_other = private$fixed_covariate_keep_cache
			if (is.null(keep_other) || !length(keep_other) || any(keep_other < 1L) || any(keep_other > ncol(X_full)) || !(1L %in% keep_other)) {
				X_other = as.matrix(X_full[, other_cols, drop = FALSE])
				reduced_other = edi_reduce_preserve_cols(X_other, 1L)
				keep_other = other_cols[as.integer(reduced_other$keep)]
				private$fixed_covariate_keep_cache = keep_other
			}
			X_other_reduced = as.matrix(X_full[, keep_other, drop = FALSE])
			treatment = as.numeric(X_full[, 2L])
			if (any(!is.finite(treatment)) || any(!is.finite(X_other_reduced))) {
				return(private$reduce_design_matrix_preserving_treatment(X_full))
			}
			X_trial = cbind(X_other_reduced, treatment)
			if (qr(X_trial)$rank <= ncol(X_other_reduced)) {
				return(private$reduce_design_matrix_preserving_treatment(X_full))
			}
			keep = sort(c(keep_other, 2L))
			private$reduced_design_keep_cache = keep
			list(
				X = as.matrix(X_full[, keep, drop = FALSE]),
				keep = keep,
				j_treat = match(2L, keep)
			)
		},
		reduce_design_matrix_preserving_treatment_matrix = function(X_full){
			private$reduce_design_matrix_preserving_treatment(X_full)$X
		},
		warn_hardened_column_drop = function(X_mat, rank_attempt, dropped_idx){
			if (!is.null(private$active_resampling_operation)) return(invisible(FALSE))
			if (isTRUE(private$cached_values$covariate_dropped_warned)) return(invisible(FALSE))
			col_names = colnames(X_mat)
			if (is.null(col_names)) col_names = paste0("column ", seq_len(ncol(X_mat)))
			col_names[!nzchar(col_names)] = paste0("column ", which(!nzchar(col_names)))
			cls = edi_classify_hardened_drop(rank_attempt$fit, col_names[rank_attempt$keep], private$max_abs_reasonable_coef)
			edi_warn_covariate_dropped_once(self, private, col_names[sort(dropped_idx)], cls$reason, cls$diverged)
		},
		fit_with_hardened_qr_column_dropping = function(X_full, fit_fun, fit_ok, required_cols = 1L, implicit_intercept = FALSE){
			# Returns list(fit, X, keep, fit_accepted). `fit_accepted` is fit_ok's verdict
			# on the returned fit (TRUE / FALSE); it is absent only on the zero-column path,
			# where fit_ok is not consulted. A FALSE fit still comes back (the caller
			# decides), as it always has (v1.0.7-TODO-222).
			fit_error = function(e) {
				if (is_edi_control_condition(e)) stop(e)
				NULL
			}
			X_mat = as.matrix(X_full)
			if (is.null(dim(X_mat))){
				X_mat = matrix(X_mat, ncol = 1L)
			}
			if (!ncol(X_mat)){
				return(list(
					fit = tryCatch(fit_fun(X_mat), error = fit_error),
					X = X_mat,
					keep = integer()
				))
			}
			required_cols = sort(unique(as.integer(required_cols)))
			required_cols = required_cols[
				is.finite(required_cols) &
				required_cols >= 1L &
				required_cols <= ncol(X_mat)
			]
			fit_fun_formals = names(formals(fit_fun))
			fit_fun_accepts_keep = "keep" %in% fit_fun_formals || "..." %in% fit_fun_formals
			# Reusable bootstrap workers can certify the exact unweighted draw
			# matrix before fitting. Bayesian-bootstrap draws can certify the
			# unchanged base matrix when every row weight is strictly positive;
			# positive row scaling preserves column rank. In either case, try the
			# ordinary full-column fit first and retain the hardened QR path if
			# that fit is unusable. This avoids repeating R's QR/closure setup on
			# draws whose rank was already established without changing the
			# rank-deficient fallback.
			bootstrap_rank_certificate = private$bootstrap_qr_rank_certificate
			can_use_bootstrap_rank_certificate = isTRUE(private$harden) &&
				ncol(X_mat) > length(required_cols) &&
				!isTRUE(implicit_intercept) &&
				is.list(bootstrap_rank_certificate) &&
				identical(bootstrap_rank_certificate$mode, "unweighted") &&
				is.matrix(bootstrap_rank_certificate$X) &&
				identical(unname(X_mat), unname(bootstrap_rank_certificate$X))
			if (!can_use_bootstrap_rank_certificate &&
					isTRUE(private$harden) &&
					ncol(X_mat) > length(required_cols) &&
					!isTRUE(implicit_intercept) &&
					isTRUE(private$bootstrap_qr_positive_weights)) {
				if (is.list(bootstrap_rank_certificate) &&
						identical(bootstrap_rank_certificate$mode, "weighted_positive") &&
						is.matrix(bootstrap_rank_certificate$X) &&
						identical(unname(X_mat), unname(bootstrap_rank_certificate$X))) {
					can_use_bootstrap_rank_certificate = TRUE
				} else {
					qr_X = qr(X_mat)
					if (qr_X$rank == ncol(X_mat)) {
						bootstrap_rank_certificate = list(mode = "weighted_positive", X = X_mat)
						private$bootstrap_qr_rank_certificate = bootstrap_rank_certificate
						can_use_bootstrap_rank_certificate = TRUE
					}
				}
			}
			if (isTRUE(can_use_bootstrap_rank_certificate)) {
				keep_all = seq_len(ncol(X_mat))
				fast_attempt = list(
					fit = tryCatch({
						if (fit_fun_accepts_keep) fit_fun(X_mat, keep_all) else fit_fun(X_mat)
					}, error = fit_error),
					X = X_mat,
					keep = keep_all
				)
				if (isTRUE(fit_ok(fast_attempt$fit, fast_attempt$X, fast_attempt$keep))) {
					fast_attempt$fit_accepted = TRUE
					return(fast_attempt)
				}
			}
			attempt_fit = function(keep){
				X_try = X_mat[, keep, drop = FALSE]
				colnames(X_try) = colnames(X_mat)[keep]
				list(
					fit = tryCatch({
						if (fit_fun_accepts_keep) fit_fun(X_try, keep) else fit_fun(X_try)
					}, error = fit_error),
					X = X_try,
					keep = keep
				)
			}
			if (!private$harden || ncol(X_mat) <= length(required_cols)){
				# v1.0.7-TODO-222: no column can be dropped here, so the fit is returned
				# as is, but fit_ok still judges it and the verdict is reported as
				# `fit_accepted`, as on every other path. A caller whose fit_ok carries a
				# bound its own post-fit check lacks (e.g. |beta_T| <= 10) can then refuse
				# a treatment-only fit the same way it refuses a covariate fit whose every
				# column subset failed. An error inside fit_ok counts as not accepted.
				only_attempt = attempt_fit(seq_len(ncol(X_mat)))
				only_attempt$fit_accepted = tryCatch(
					isTRUE(fit_ok(only_attempt$fit, only_attempt$X, only_attempt$keep)),
					error = function(e) { if (is_edi_control_condition(e)) stop(e); FALSE }
				)
				return(only_attempt)
			}
			# Threshold models (ordinal cumulative-link / continuation-ratio / stereotype) have no
			# intercept column in X but an implicit one per stage: a set of columns that sums to a
			# constant (e.g. both dummies of a two-level factor) is collinear with it even though
			# qr(X) alone calls it full rank, and the fit then starts from garbage (~1e13 thresholds)
			# and stops after one iteration. `implicit_intercept = TRUE` adds a constant column to the
			# rank check.
			if (!isTRUE(implicit_intercept)) {
				if (!exists("qr_X", inherits = FALSE)) qr_X = qr(X_mat)
				if (qr_X$rank == ncol(X_mat)) {
					private$bootstrap_qr_rank_certificate = list(mode = "unweighted", X = X_mat)
				}
			}
			# v1.0.7-TODO-251 (owner request 2026-11-29): the rank set comes from the
			# shared kernel via edi_reduce_preserve_cols(), with the required columns
			# kept. Full rank skips it (keep = every column, as before). A rank-deficient
			# set is remembered and revalidated on the next call (one qr()), so
			# resampling draws do not rerun the kernel.
			if (!isTRUE(implicit_intercept) && qr_X$rank == ncol(X_mat)) {
				rank_cols = seq_len(ncol(X_mat))
			} else {
				can_hint = exists("hardened_qr_keep_hint", envir = private, inherits = FALSE)
				hint = if (can_hint) private$hardened_qr_keep_hint else NULL
				hint_keep = if (is.list(hint) && identical(hint$p, ncol(X_mat)) && identical(hint$required, required_cols) &&
						identical(hint$implicit, isTRUE(implicit_intercept))) hint$keep else NULL
				# The treatment column, for the not-identified warning (DECISION-v1.0.7-TODO-254):
				# the required column named treatment / w, else the only required column,
				# else the second of c(1, 2) (column 1 is then the intercept).
				req_names = colnames(X_mat)[required_cols]
				t_col = required_cols[req_names %in% c("treatment", "w")][1L]
				if (is.na(t_col)) t_col = if (length(required_cols) == 1L) required_cols else if (length(required_cols) >= 2L) required_cols[2L] else NA_integer_
				reduced = edi_reduce_preserve_cols(X_mat, required_cols, implicit_intercept = implicit_intercept, keep_hint = hint_keep,
					treatment_col = t_col, self = self, private = private)
				rank_cols = reduced$keep
				if (can_hint && isTRUE(reduced$rank_deficient)) {
					private$hardened_qr_keep_hint = list(p = ncol(X_mat), required = required_cols,
						implicit = isTRUE(implicit_intercept), keep = reduced$keep)
				}
			}
			keep = sort(unique(c(required_cols, rank_cols)))
			if (!length(keep)) keep = seq_len(ncol(X_mat))
			# Same drop order as the old R-QR pivot (kept columns in design order,
			# last first): the non-convergence walk below (v1.1.0-TODO-277) is unchanged.
			removable = rev(setdiff(keep, required_cols))
			best_attempt = attempt_fit(keep)
			rank_attempt = best_attempt
			if (isTRUE(fit_ok(best_attempt$fit, best_attempt$X, best_attempt$keep))){
				best_attempt$fit_accepted = TRUE
				return(best_attempt)
			}
			best_attempt$fit_accepted = FALSE
			if (!length(removable)){
				return(best_attempt)
			}
			for (k in seq_along(removable)){
				keep_try = sort(setdiff(keep, removable[seq_len(k)]))
				if (!all(required_cols %in% keep_try)) next
				attempt = attempt_fit(keep_try)
				if (isTRUE(fit_ok(attempt$fit, attempt$X, attempt$keep))){
					# v1.0.6-TODO-92: a covariate dropped beyond the QR rank set
					# changes the model; say so (once per object, silent inside
					# resampling, no numeric change). Collinear drops stay silent.
					if (is.function(private$warn_hardened_column_drop)) private$warn_hardened_column_drop(X_mat, rank_attempt, setdiff(keep, keep_try))
					attempt$fit_accepted = TRUE
					return(attempt)
				}
				attempt$fit_accepted = FALSE
				best_attempt = attempt
			}
			# Every subset failed fit_ok: the last attempt comes back, flagged
			# `fit_accepted = FALSE` (v1.0.7-TODO-222).
			best_attempt
		},
		# @description Computes an exact two-sided p-value. Subclasses that support exact
		#   inference override this; inference objects that do not support exact methods
		#   throw an error.
		# @param ... Other arguments passed to the method.
		# @return Nothing: this base method always raises an error. Exact-inference classes override it and return a numeric scalar p-value in \eqn{[0, 1]}.
		compute_exact_two_sided_pval_for_treatment_effect_private = function(...){
			edi_stop_unsupported_procedure(self, "exact_test")
		},
		# @description Computes an exact confidence interval. Subclasses that support exact
		#   inference override this; inference objects that do not support exact methods
		#   throw an error.
		# @param ... Other arguments passed to the method.
		# @return Nothing: this base method always raises an error. Exact-inference classes override it and return a numeric vector of length 2, the lower and upper confidence bounds.
		compute_exact_confidence_interval_private = function(...){
			edi_stop_unsupported_procedure(self, "exact_test")
		},
		# @description Computes an asymptotic two-sided p-value. Subclasses that support
		#   asymptotic inference override this; inference objects that do not support
		#   asymptotic methods throw an error.
		# @param delta Null treatment effect.
		# @return Nothing: this base method always raises an error. Classes with asymptotic inference override it and return a numeric scalar p-value in \eqn{[0, 1]}.
		compute_asymp_two_sided_pval_private = function(delta = 0){
			# DECISION-v1.1.0-TODO-299am: asymptotic inference is its own capability (not `wald`, a Wald SE)
			edi_stop_unsupported_procedure(self, "asymptotic_inference")
		},
		# @description Computes an asymptotic confidence interval. Subclasses that support
		#   asymptotic inference override this; inference objects that do not support
		#   asymptotic methods throw an error.
		# @param alpha Significance level.
		# @return Nothing: this base method always raises an error. Classes with asymptotic inference override it and return a numeric vector of length 2, the lower and upper confidence bounds.
		compute_asymp_confidence_interval_private = function(alpha = 0.05){
			edi_stop_unsupported_procedure(self, "asymptotic_inference")
		}
	)
)

# The shared compute_asymp_confidence_interval() body of the classes whose fit
# lives in private$shared(): assert alpha, fit (cached), then the t/z interval
# from s_beta_hat_T and the df. A missing SE gives c(NA, NA) here, unlike the
# InferenceAsymp default, whose get_standard_error() stop()s, so this cannot
# be pulled up into a base class (v1.1.0-TODO-272).
edi_asymp_ci_from_shared_s_and_df = function(private, alpha){
	if (should_run_asserts()) {
		assert_open_unit_interval(alpha)
	}
	private$shared()
	private$compute_z_or_t_ci_from_s_and_df(alpha)
}

# The matching compute_asymp_two_sided_pval() body: assert delta, fit
# (cached), then the t/z p-value from s_beta_hat_T and the df. Only for
# classes whose private$shared() returns early once s_beta_hat_T is cached,
# so callers need no `if (is.null(s_beta_hat_T))` guard (v1.1.0-TODO-272).
edi_asymp_pval_from_shared_s_and_df = function(private, delta){
	if (should_run_asserts()) {
		assertNumeric(delta, len = 1, finite = TRUE, any.missing = FALSE)
	}
	private$shared()
	private$compute_z_or_t_two_sided_pval_from_s_and_df(delta)
}

# The full coefficient vector and covariance of the object's last fit, as get_summary(), get_coefficients()
# and get_vcov() read them (v1.1.0-TODO-298 part 1). Returns list(coef, vcov, tn) -- `coef` a named numeric
# vector, `vcov` the matching square matrix with dimnames or NULL when the class keeps none, `tn` the
# treatment's coefficient name -- or NULL when the class has no full fit (model-free classes, classes that
# cache no names, KK OLS-style internal column names where the treatment is not identifiable by name).
# Never errors. A class that caches `full_coefficients` / `full_vcov` is read as cached; a class whose fit
# is a plain list with named (or design-column-named) `b` and a square `vcov` is read from that list when
# its treatment coefficient reproduces the cached treatment estimate.
edi_full_fit_pieces = function(self, private, ensure = TRUE){
	if (isTRUE(ensure)) edi_summary_ensure_fit(private)
	cv = private$cached_values
	mod = private$cached_mod
	plain = is.list(mod) && !is.object(mod)
	cf = cv$full_coefficients
	V = cv$full_vcov
	tn = cv$treatment_coef_name_used %||% "treatment"
	from_mod = FALSE
	drop_slot = NULL
	if (plain && is.null(cf) && length(mod$b) > 0L) {
		b = suppressWarnings(as.numeric(mod$b))
		nms = names(mod$b)
		if (is.null(nms) && is.matrix(mod$X) && ncol(mod$X) == length(b)) nms = colnames(mod$X)
		ctx_X = cv$likelihood_test_context$X
		if (is.null(nms) && is.matrix(ctx_X) && ncol(ctx_X) == length(b)) nms = colnames(ctx_X)
		if (is.null(nms) && is.matrix(private$cached_design_matrix) && ncol(private$cached_design_matrix) == length(b)) nms = colnames(private$cached_design_matrix)
		# a Cox fit has no intercept: its coefficient vector carries a 0 in the intercept's slot ahead of the
		# design columns (the likelihood-test context's X), which is not a coefficient
		drop_first = is.null(nms) && is.matrix(ctx_X) && ncol(ctx_X) == length(b) - 1L && isTRUE(b[1L] == 0)
		if (drop_first) {
			nms = colnames(ctx_X)
			b = b[-1L]
		}
		if (!is.null(nms) && !anyNA(nms) && all(nzchar(nms)) && !anyDuplicated(nms)) {
			cf = stats::setNames(b, nms)
			from_mod = TRUE
			if (drop_first) drop_slot = 1L
		}
	}
	if (plain && is.null(V) && is.matrix(mod$vcov)) V = mod$vcov
	if (plain && is.null(V) && from_mod && is.matrix(mod$fisher_information) && nrow(mod$fisher_information) >= length(cf)) {
		# the information of all parameters (e.g. Weibull's log scale last): the coefficient block of its inverse
		Vf = tryCatch(solve(mod$fisher_information), error = function(e) NULL)
		if (is.matrix(Vf)) V = Vf[seq_along(cf), seq_along(cf), drop = FALSE]
	}
	if (!is.null(drop_slot) && is.matrix(V) && nrow(V) == length(cf) + 1L) V = V[-drop_slot, -drop_slot, drop = FALSE]
	# Only trust a full table when the treatment coefficient is identifiable by name;
	# some classes (e.g. KK OLS) carry internally generated column names.
	if (is.null(cf) || is.null(names(cf)) || !length(cf) || !(tn %in% names(cf))) return(NULL)
	cf = stats::setNames(suppressWarnings(as.numeric(cf)), names(cf))
	if (from_mod) {
		# a list-fit read by position must reproduce the class's own treatment estimate
		bt = suppressWarnings(as.numeric(cv$beta_hat_T))
		if (length(bt) != 1L || !isTRUE(all.equal(unname(cf[tn]), bt, tolerance = 1e-6))) return(NULL)
	}
	if (is.matrix(V) && nrow(V) == length(cf) && ncol(V) == length(cf)) {
		V = matrix(suppressWarnings(as.numeric(V)), nrow(V), ncol(V))
		dimnames(V) = list(names(cf), names(cf))
	} else {
		V = NULL
	}
	list(coef = cf, vcov = V, tn = tn)
}

# Fits the model behind get_summary() / get_coefficients() / get_vcov() when no full fit is cached yet.
# Never errors. Returns the estimate it computed, or NULL.
edi_summary_ensure_fit = function(private){
	cv0 = private$cached_values
	if (is.null(cv0$beta_hat_T) || (is.null(cv0$summary_table) && is.null(cv0$s_beta_hat_T))) {
		return(tryCatch(
			private$compute_raw_estimate(estimate_only = FALSE),
			error = function(e) tryCatch(private$compute_raw_estimate(), error = function(e2) NULL)
		))
	}
	NULL
}

# Two Wald confidence-interval columns (level 1 - alpha) appended to a coefficient table whose first two
# columns are the estimate and its SE: t quantiles when `df` is finite and positive, else normal
# (v1.1.0-TODO-298 part 1).
edi_summary_add_ci_columns = function(tab, df, alpha = 0.05){
	if (!(is.matrix(tab) || is.data.frame(tab)) || ncol(tab) < 2L) return(tab)
	df = suppressWarnings(as.numeric(df))
	q = if (length(df) == 1L && is.finite(df) && df > 0) stats::qt(1 - alpha / 2, df) else stats::qnorm(1 - alpha / 2)
	est = suppressWarnings(as.numeric(tab[, 1L]))
	se = suppressWarnings(as.numeric(tab[, 2L]))
	se[!is.finite(se)] = NA_real_
	out = cbind(as.matrix(tab), est - q * se, est + q * se)
	colnames(out)[ncol(out) - 1:0] = sprintf(c("%g%% lower", "%g%% upper"), 100 * (1 - alpha))
	out
}

# The treatment row's two CI columns of the no-argument table are the class's own Wald interval
# (compute_ci(procedure = edi_wald()), the 1.0.x compute_asymp_confidence_interval()) whenever it is available,
# so the table never disagrees with the interval even where that is not estimate +/- q * SE (the design-
# conservative union of the count likelihood classes); otherwise the table's own Wald columns stay
# (v1.1.0-TODO-298 part 1, the v1.0.7-TODO-86 rule). Never errors.
edi_summary_treatment_ci_from_verb = function(self, private, tab){
	if (!is.matrix(tab) || ncol(tab) < 6L) return(tab)
	i = edi_summary_treatment_row(tab, private$cached_values$treatment_coef_name_used %||% "treatment", private$cached_values$beta_hat_T)
	if (is.na(i)) return(tab)
	ci = tryCatch(suppressWarnings(as.numeric(self$compute_ci(alpha = 0.05, procedure = edi_wald(se = "class_default")))), error = function(e) NULL)
	if (length(ci) == 2L && all(is.finite(ci))) tab[i, ncol(tab) - 1:0] = ci
	tab
}

# The table's treatment row where edi_summary_default_robust_table() does not apply: its SE, statistic and p-value are the
# default Wald's, so the row agrees with compute_se() / compute_pval() / its own CI columns (v1.0.7-TODO-296: two classes
# showed another SE). When that SE is unavailable for this fit the fitted model's own stay, and a note says so. A class with
# no Wald SE keeps its row. Never errors.
edi_summary_sync_treatment_wald = function(self, private, tab){
	if (!is.matrix(tab) || ncol(tab) < 4L) return(tab)
	i = edi_summary_treatment_row(tab, private$cached_values$treatment_coef_name_used %||% "treatment", private$cached_values$beta_hat_T)
	if (is.na(i)) return(tab)
	one = function(expr) tryCatch(suppressMessages(suppressWarnings(as.numeric(expr))), error = function(e) NULL)
	se = one(self$compute_se(procedure = edi_wald()))
	if (length(se) != 1L) return(tab)
	if (!is.finite(se)) {
		if (is.finite(tab[i, 2L])) attr(tab, "se_note") = paste0("Note: the default Wald standard error is not available for this fit; ",
			"the table shows the fitted model's own. compute_se() says why.")
		return(tab)
	}
	tab[i, 2L] = se
	tab[i, 3L] = tab[i, 1L] / se
	p = one(self$compute_pval(procedure = edi_wald()))
	if (length(p) == 1L) tab[i, 4L] = p
	tab
}

# Builds the coefficient summary printed by get_summary(). Never errors: every
# unavailable piece (SE, df, names, vcov) degrades to NA or to a one-row
# treatment summary. Carries two Wald CI columns at the 95% level (v1.1.0-TODO-298 part 1).
edi_build_summary_table = function(self, private, est_ret = NULL){
	cv = private$cached_values
	df0 = suppressWarnings(as.numeric(cv$df))
	st = cv$summary_table
	if ((is.matrix(st) || is.data.frame(st)) && nrow(st) > 0L) return(edi_summary_add_ci_columns(st, df0))
	df = df0
	use_t = length(df) == 1L && is.finite(df) && df > 0
	cn = if (use_t) c("Estimate", "Std. Error", "t value", "Pr(>|t|)") else c("Estimate", "Std. Error", "z value", "Pr(>|z|)")
	pfun = function(stat) if (use_t) 2 * stats::pt(-abs(stat), df) else 2 * stats::pnorm(-abs(stat))
	pieces = edi_full_fit_pieces(self, private, ensure = FALSE)
	if (!is.null(pieces)) {
		cf = pieces$coef
		tn = pieces$tn
		V = pieces$vcov
		se = rep(NA_real_, length(cf))
		if (is.matrix(V)) {
			dv = diag(V)
			se = ifelse(is.finite(dv) & dv > 0, sqrt(dv), NA_real_)
		}
		# v1.0.7-TODO-86: the treatment row shows the Wald SE (s_beta_hat_T), so the
		# table never disagrees with the CI, when that row is the estimate itself.
		bt = suppressWarnings(as.numeric(cv$beta_hat_T))
		if ("s_beta_hat_T" %in% names(cv) && length(bt) == 1L && isTRUE(all.equal(unname(cf[tn]), bt))) {
			s_w = suppressWarnings(as.numeric(cv$s_beta_hat_T))
			se[match(tn, names(cf))] = if (length(s_w) == 1L && is.finite(s_w) && s_w > 0) s_w else NA_real_
		}
		stat = cf / se
		tab = cbind(cf, se, stat, pfun(stat))
		dimnames(tab) = list(names(cf), cn)
		return(edi_summary_add_ci_columns(tab, df))
	}
	est = cv$beta_hat_T
	if (is.null(est)) est = est_ret
	est = suppressWarnings(as.numeric(est))
	if (length(est) != 1L) est = NA_real_
	se = cv$s_beta_hat_T
	if (is.null(se) && is.function(private$get_standard_error)) {
		se = tryCatch(private$get_standard_error(), error = function(e) NULL)
	}
	se = suppressWarnings(as.numeric(se))
	if (length(se) != 1L || !is.finite(se) || se <= 0) se = NA_real_
	stat = est / se
	tab = matrix(c(est, se, stat, pfun(stat)), nrow = 1L, dimnames = list("treatment", cn))
	edi_summary_add_ci_columns(tab, df)
}

# v1.1.0-TODO-272 (class-architecture audit): the cached-shared-fit accessor
# that InferenceContinLin, InferenceContinOLS and both quantile-regression
# classes (via QuantileRegrSharedPrivate) use for private$get_standard_error()
# and private$get_degrees_of_freedom(). Returns private$cached_values[[key]],
# first calling private$shared() (with its defaults) once if that entry is
# NULL. A plain helper rather than a component method: Lin/OLS reach Wald only
# through ParametricLikelihoodBootstrap, Wald's own default accessors behave
# differently (no shared() contract), and each host keeps its one-line method
# so the `overrides` lists stay as they are.
edi_cached_value_after_shared_fit = function(private, key){
	# exact = FALSE keeps the `private$cached_values$<key>` (partial-matching
	# list `$`) semantics of the inline copies this replaced.
	if (is.null(private$cached_values[[key, exact = FALSE]])) private$shared()
	private$cached_values[[key, exact = FALSE]]
}

# ---------------------------------------------------------------------------
# v1.0.6-TODO-108: perfect predictors among the inference covariates.
#
# A covariate (or combination) that makes a type-appropriate transform of y an
# exact linear function of w and the covariates is almost always leakage (the
# outcome, or a post-treatment variable, among the covariates). The check is one
# least-squares residual check per transform, flagged when RSS <= tol * TSS. The
# smallest set of X columns whose removal breaks every exact fit is dropped from
# the inference's covariates (never w), with one edi_perfect_predictor_warning.
# Separation (the likelihood's maximum at infinite coefficients) is not handled
# here: it can happen by chance, so it only warns elsewhere and never drops.
# ---------------------------------------------------------------------------
EDI_PERFECT_PREDICTOR_MIN_RESID_DF = 5L        # residual-df guard against saturation
EDI_PERFECT_PREDICTOR_REL_TOL = 1e-10          # RSS / TSS at or below this is "exact"
EDI_PERFECT_PREDICTOR_MAX_SUBSET_FITS = 2000L  # cap on the minimal-set search

#' Response transforms for the perfect-predictor check
#'
#' One entry per transform: \code{rows} (rows with a usable value), \code{z}
#' (the transform on those rows), \code{scale} (label for the warning) and, for
#' censored survival rows, \code{cens_rows}, \code{lower}, \code{upper} (the
#' log-time interval each censored row's fitted value must fall in).
#' @keywords internal
#' @noRd
edi_perfect_predictor_targets = function(private, response_type){
	y = suppressWarnings(as.numeric(private$y))
	ok = is.finite(y)
	tgt = function(rows, z, scale, ...) list(rows = rows, z = z, scale = scale, ...)
	switch(response_type,
		survival = {
			if (isTRUE(private$has_general_censoring)) {
				yL = suppressWarnings(as.numeric(private$y_L)); yR = suppressWarnings(as.numeric(private$y_R))
				if (length(yL) != length(y)) yL = rep(NA_real_, length(y))
				if (length(yR) != length(y)) yR = rep(NA_real_, length(y))
				exact = ok & y > 0
				cens = !exact & (!is.na(yL) | !is.na(yR))
				lower = ifelse(is.na(yL) | yL <= 0, -Inf, log(pmax(yL, .Machine$double.xmin)))
				upper = ifelse(is.na(yR) | !is.finite(yR), Inf, log(pmax(yR, .Machine$double.xmin)))
			} else {
				d = suppressWarnings(as.numeric(private$dead))
				if (length(d) != length(y)) d = rep(1, length(y))
				exact = ok & y > 0 & !is.na(d) & d == 1
				cens = ok & !is.na(d) & d == 0
				lower = ifelse(ok & y > 0, log(pmax(y, .Machine$double.xmin)), -Inf)
				upper = rep(Inf, length(y))
			}
			rows = which(exact)
			list(tgt(rows, log(y[rows]), "log(y) over exact event times",
				cens_rows = which(cens), lower = lower[cens], upper = upper[cens]))
		},
		proportion = {
			rows = which(ok & y > 0 & y < 1)
			list(tgt(rows, stats::qlogis(y[rows]), "logit(y) over interior values"))
		},
		count = {
			rows = which(ok & y >= 0)
			list(tgt(rows, y[rows], "y"), tgt(rows, log1p(y[rows]), "log1p(y)"))
		},
		incidence = list(tgt(which(ok), y[ok], "the 0/1 response")),
		ordinal = list(tgt(which(ok), y[ok], "the category codes")),
		list(tgt(which(ok), y[ok], "y"))
	)
}

#' Exact-fit test of one target on [1, w, X[, cols]]
#'
#' Returns \code{NA} below the residual-df guard, \code{TRUE} for an exact fit
#' (and, for survival, every censored row's fitted log time inside its interval),
#' else \code{FALSE}.
#' @keywords internal
#' @noRd
edi_perfect_predictor_is_exact = function(target, X, w, cols){
	rows = target$rows
	z = target$z
	if (length(rows) < 3L) return(NA)
	tss = sum((z - mean(z))^2)
	if (!is.finite(tss)) return(NA)
	A = cbind(1, w[rows], X[rows, cols, drop = FALSE])
	fit = edi_lm_fit(A, z)
	if (length(rows) - fit$rank < EDI_PERFECT_PREDICTOR_MIN_RESID_DF) return(NA)
	if (!(tss > 0)) return(FALSE)
	rss = sum(fit$residuals^2)
	if (!is.finite(rss) || rss > EDI_PERFECT_PREDICTOR_REL_TOL * tss) return(FALSE)
	cr = target$cens_rows
	if (length(cr)) {
		b = fit$coefficients
		b[is.na(b)] = 0
		pred = as.numeric(cbind(1, w[cr], X[cr, cols, drop = FALSE]) %*% b)
		atol = sqrt(EDI_PERFECT_PREDICTOR_REL_TOL) * max(1, edi_sd(z))
		if (any(!is.finite(pred)) || any(pred < target$lower - atol) || any(pred > target$upper + atol)) return(FALSE)
	}
	TRUE
}

#' Find perfect-predictor columns of X
#'
#' Returns \code{NULL} when the check cannot run (too few residual degrees of
#' freedom for every transform), else a list with \code{drop} (column indices,
#' possibly empty) and \code{scales} (the transforms that fit exactly).
#' Candidates are the columns with a nonzero coefficient in the minimum-norm
#' exact solution; subsets of them are tried by increasing size, and the union of
#' all breaking sets of the smallest size is dropped (with ties, e.g.
#' \code{y = x1 + x2}, dropping only one would leave the rest of the leak in).
#' @keywords internal
#' @noRd
edi_find_perfect_predictors = function(targets, X, w){
	p = ncol(X)
	all_cols = seq_len(p)
	full = vapply(targets, function(t) edi_perfect_predictor_is_exact(t, X, w, all_cols), logical(1))
	if (all(is.na(full))) return(NULL)
	# An exact fit driven by w alone is a real treatment effect, not leakage.
	w_only = vapply(targets, function(t) isTRUE(edi_perfect_predictor_is_exact(t, X, w, integer(0))), logical(1))
	flagged = which(!is.na(full) & full & !w_only)
	if (!length(flagged)) return(list(drop = integer(0), scales = character(0)))
	cand = integer(0)
	for (k in flagged) {
		t = targets[[k]]
		A = cbind(1, w[t$rows], X[t$rows, , drop = FALSE])
		sv = svd(A)
		d = sv$d
		keep = d > max(d) * 1e-9
		b = sv$v[, keep, drop = FALSE] %*% (crossprod(sv$u[, keep, drop = FALSE], t$z) / d[keep])
		scale_b = abs(b[-(1:2)]) * apply(A[, -(1:2), drop = FALSE], 2, edi_sd)
		cand = union(cand, which(is.finite(scale_b) & scale_b > 1e-8 * max(edi_sd(t$z), .Machine$double.eps)))
	}
	cand = sort(cand)
	if (!length(cand)) cand = all_cols
	breaks = function(S) {
		cols = setdiff(all_cols, S)
		all(vapply(targets[flagged], function(t) !isTRUE(edi_perfect_predictor_is_exact(t, X, w, cols)), logical(1)))
	}
	n_fits = 0L
	for (k in seq_along(cand)) {
		sets = if (k == 1L) as.list(cand) else utils::combn(cand, k, simplify = FALSE)
		if (n_fits + length(sets) > EDI_PERFECT_PREDICTOR_MAX_SUBSET_FITS) break
		n_fits = n_fits + length(sets)
		hit = Filter(breaks, sets)
		if (length(hit)) return(list(drop = sort(unique(unlist(hit))), scales = vapply(targets[flagged], `[[`, "", "scale")))
	}
	# Search too large: drop every candidate (removing them all breaks the fit
	# whenever any subset does).
	list(drop = if (breaks(cand)) cand else integer(0), scales = vapply(targets[flagged], `[[`, "", "scale"))
}


#' Run the perfect-predictor check on an Inference object
#'
#' Called once at the end of \code{Inference$initialize()} and, while the state
#' is \code{"pending"} (too few responses for the residual-df guard), lazily from
#' \code{private$get_X()} until enough responses are recorded. Never runs inside
#' a resampling operation or a weighted refit; copies (\code{duplicate()},
#' bootstrap workers, subset inferences) inherit the state and the reduced
#' \code{private$X}. Skipped for classes whose fit never reads the covariates.
#' @keywords internal
#' @noRd
edi_perfect_predictor_check = function(self, private, lazy = FALSE){
	if (lazy) {
		if (!is.null(private$active_resampling_operation) || isTRUE(private$weighted_refit_depth > 0L)) return(invisible(NULL))
		n_rec = sum(is.finite(suppressWarnings(as.numeric(private$y))))
		if (identical(n_rec, private$perfect_predictor_n_recorded)) return(invisible(NULL))
	}
	private$perfect_predictor_state = "done"
	if (class(self)[1L] %in% EDI_INFERENCE_CLASSES_IGNORING_COVARIATES) return(invisible(NULL))
	X = if (!is.null(private$perfect_predictor_full_X)) private$perfect_predictor_full_X else private$X
	if (is.null(X) || !is.matrix(X) && !is.data.frame(X) || ncol(X) == 0L) return(invisible(NULL))
	Xm = suppressWarnings(as.matrix(X))
	if (!is.numeric(Xm) || nrow(Xm) != length(private$y)) return(invisible(NULL))
	w = suppressWarnings(as.numeric(private$w))
	if (length(w) != nrow(Xm)) return(invisible(NULL))
	# Rows with a non-finite treatment or covariate are left out of the check.
	bad = !is.finite(w) | rowSums(!is.finite(Xm)) > 0L
	targets = edi_perfect_predictor_targets(private, private$des_obj$get_response_type())
	targets = lapply(targets, function(t) {
		keep = !bad[t$rows]
		t$z = t$z[keep]; t$rows = t$rows[keep]
		if (length(t$cens_rows)) {
			kc = !bad[t$cens_rows]
			t$cens_rows = t$cens_rows[kc]; t$lower = t$lower[kc]; t$upper = t$upper[kc]
		}
		t
	})
	# v1.1.0-TODO-330: the result depends only on these design-level inputs, so Inference objects
	# built on the same design with the same matrix share it (the warning below is still per object).
	pp_key = list(X = X, y = private$y, w = private$w, dead = private$dead, y_L = private$y_L, y_R = private$y_R,
		has_general_censoring = isTRUE(private$has_general_censoring), response_type = private$des_obj$get_response_type())
	pp_hit = edi_perfect_predictor_cache_get(private$des_obj_priv_int, pp_key)
	res = if (!is.null(pp_hit)) pp_hit$res else {
		r = tryCatch(edi_find_perfect_predictors(targets, Xm, w), error = function(e) list(drop = integer(0)))
		edi_perfect_predictor_cache_put(private$des_obj_priv_int, pp_key, r)
		r
	}
	if (is.null(res)) {
		# Too few responses: saturation, not leakage. Re-check lazily if more arrive.
		private$perfect_predictor_state = "pending"
		private$perfect_predictor_n_recorded = sum(is.finite(suppressWarnings(as.numeric(private$y))))
		return(invisible(NULL))
	}
	if (!length(res$drop)) return(invisible(NULL))
	nm = colnames(Xm)
	if (is.null(nm)) nm = paste0("x", seq_len(ncol(Xm)))
	dropped = nm[res$drop]
	if (is.null(private$perfect_predictor_full_X)) private$perfect_predictor_full_X = X
	private$X = X[, -res$drop, drop = FALSE]
	private$perfect_predictor_dropped = dropped
	if (lazy) {
		# Anything already derived from the full covariates is stale.
		private$cached_hardened_X_cov = NULL
		private$cached_design_matrix = NULL
		private$reduced_design_keep_cache = NULL
		private$cached_reduced_X = NULL
	}
	warning(structure(
		class = c("edi_perfect_predictor_warning", "warning", "condition"),
		list(message = paste0(
			class(self)[1L], ": covariate(s) ", paste(dropped, collapse = ", "),
			" predict the response exactly given treatment (", paste(unique(res$scales), collapse = " and "),
			" is an exact linear function of the treatment and these covariates). In a randomized experiment ",
			"this almost always means leakage: the outcome, or a variable measured after treatment, is among ",
			"the covariates. They were dropped from the covariates this object uses; every estimate, interval, ",
			"test and resampling result is for the model without them. ",
			"Suppress with suppressWarnings(expr, classes = \"edi_perfect_predictor_warning\")."),
			call = NULL, dropped = dropped, scales = unique(res$scales))))
	invisible(NULL)
}

# v1.1.0-TODO-330: design-level cache of perfect-predictor results, keyed by every input of the
# check (compared with identical(), so a changed response, assignment or matrix never matches).
# Returns list(res = <result>) on a hit (the result itself may be NULL: too few responses), else NULL.
edi_perfect_predictor_cache_get = function(des_priv, key) {
	if (!is.environment(des_priv) || !exists("perfect_predictor_cache", envir = des_priv, inherits = FALSE)) return(NULL)
	for (entry in des_priv$perfect_predictor_cache) {
		if (identical(entry$key, key)) return(list(res = entry$res))
	}
	NULL
}

edi_perfect_predictor_cache_put = function(des_priv, key, res) {
	if (!is.environment(des_priv) || !exists("perfect_predictor_cache", envir = des_priv, inherits = FALSE)) return(invisible(NULL))
	des_priv$perfect_predictor_cache = c(utils::tail(des_priv$perfect_predictor_cache, 15L), list(list(key = key, res = res)))
	invisible(NULL)
}

#' Remove perfect-predictor columns from a component matrix
#'
#' Classes that build extra covariate matrices from the design's imputed
#' covariates and their own component formulas (hurdle, zero-inflated,
#' zero-one-inflated beta) call this so columns the perfect-predictor check
#' dropped stay dropped there too. Identity when nothing was dropped.
#' @keywords internal
#' @noRd
edi_drop_perfect_predictor_cols = function(private, M){
	drop = private$perfect_predictor_dropped
	if (!length(drop) || is.null(M) || is.null(colnames(M))) return(M)
	hit = colnames(M) %in% drop
	if (!any(hit)) return(M)
	M[, !hit, drop = FALSE]
}

# ---------------------------------------------------------------------------
# Estimate types (DECISION-v1.1.0-TODO-5a (a'), -5b (b); v1.1.0-TODO-5,
# expanded_estimate_report.md TODO-2). Plain functions rather than private
# methods so the component contracts are unchanged; the state lives in the
# root's private$estimate_type / private$estimate_type_force_raw (read through
# edi_effective_estimate_type(), which a verb call's estimate context overrides:
# unified_api_family_estimate.R, v1.1.0-TODO-299 TODO-6), the
# vocabulary in private$estimate_type_vocabulary() and the single typed-estimate
# helper in private$compute_current_typed_estimate().
# ---------------------------------------------------------------------------

#' @keywords internal
#' @noRd
edi_estimate_type_condition = function(self, subclass, message, estimate_type, ...) {
	cls = class(self)[1L]
	structure(
		class = c(subclass, "error", "condition"),
		list(message = message, call = NULL, inference_class = cls, estimate_type = estimate_type, ...)
	)
}

# The registry entry of the nearest registered class in `class_names` (R6
# includes ancestors in class(self), so an unregistered subclass takes its
# parent's entry); "raw" alone when none is registered.
#' @keywords internal
#' @noRd
edi_registered_estimate_types = function(class_names) {
	for (nm in class_names) {
		if (exists(nm, envir = EDI_INFERENCE_CLASS_REGISTRY, inherits = FALSE)) {
			return(get_inference_class_estimate_types(nm))
		}
	}
	"raw"
}

# TRUE when compute_estimate() and the resampling hooks must use a corrected
# estimate: the type is not "raw" and no corrected estimate is being built from
# the raw one at the moment.
#' @keywords internal
#' @noRd
edi_estimate_type_is_active = function(private) {
	!identical(edi_effective_estimate_type(private), "raw") && !isTRUE(private$estimate_type_force_raw)
}

# Appends the estimate type to a resampling cache key under a non-raw type
# (raw keys are unchanged).
#' @keywords internal
#' @noRd
edi_estimate_type_cache_key = function(private, cache_key) {
	if (!edi_estimate_type_is_active(private)) return(cache_key)
	paste0(cache_key, "::estimate_type=", edi_effective_estimate_type(private))
}

# The procedure gate, the first statement of every public inference procedure
# (no-op under "raw"). family: "wald" (refused unless the type supplies its own
# standard error), "bootstrap" / "randomization" (the generic nonparametric
# bootstrap and randomization paths: refused only for a type that itself
# resamples, DECISION-v1.1.0-TODO-5e, or, for randomization, when the class's
# randomization statistic is not its estimate), "other" (procedures that do not
# read the type yet: refused).
#' @keywords internal
#' @noRd
edi_estimate_type_gate = function(self, private, family, procedure) {
	if (!edi_estimate_type_is_active(private)) return(invisible(NULL))
	type = edi_effective_estimate_type(private)
	info = private$estimate_type_vocabulary()[[type]] %||% list()
	cls = class(self)[1L]
	shown = edi_procedure_call_label(procedure)  # messages name the verb call; the condition's `procedure` field keeps the internal label
	parent = "edi_estimate_type_procedure_unsupported"
	# The likelihood-ratio, score and gradient tests (every non-Wald testing_type,
	# Bartlett-corrected variants included) and their intervals come from the
	# likelihood and never use the point estimate: they are independent of the
	# estimate type (owner ruling 2026-12-03, DECISION-v1.1.0-TODO-5a addendum).
	# testing_type selects and corrects the test statistic; estimate_type corrects
	# the point estimate. They run with compute_estimate() raw for the rest of the
	# calling method, so nothing inside them (a search centre, a start) picks up
	# the corrected estimate.
	likelihood_test = identical(family, "likelihood") ||
		(identical(family, "wald") && startsWith(procedure, "compute_asymp_") &&
			edi_has_asymp_call_context(private) && !identical(edi_call_testing_type(private), "wald"))
	if (likelihood_test) {
		edi_estimate_type_raw_until_exit(private, parent.frame())
		return(invisible(NULL))
	}
	if (identical(family, "wald")) {
		if ("wald" %in% info$families) return(invisible(NULL))
		stop(edi_estimate_type_condition(self, c("edi_estimate_type_wald_unsupported", parent),
			sprintf(paste0("%s: %s is not available under estimate_type = \"%s\": that type has no ",
				"standard error of its own, so a Wald / asymptotic interval or test would describe the raw ",
				"estimate. Use the bootstrap or randomization procedures, or estimate_type = \"raw\"."),
				cls, shown, type), type, procedure = procedure))
	}
	if (family %in% c("bootstrap", "randomization")) {
		if (isTRUE(info$nests_resampling)) {
			stop(edi_estimate_type_condition(self, c("edi_estimate_type_nested_resampling", parent),
				sprintf(paste0("%s: %s is refused under estimate_type = \"%s\": that estimate is itself a ",
					"resampling estimate, so every replicate would run a whole resampling procedure (about B x n ",
					# DECISION-v1.1.0-TODO-5e
					"or B x B fits). Use estimate_type = \"raw\"."),
					cls, shown, type), type, procedure = procedure))
		}
		if (identical(family, "randomization") && !isTRUE(private$randomization_statistic_is_estimate())) {
			stop(edi_estimate_type_condition(self, parent,
				sprintf(paste0("%s: %s is refused under estimate_type = \"%s\": this class's randomization ",
					"statistic is not its treatment estimate."), cls, shown, type), type, procedure = procedure))
		}
		return(invisible(NULL))
	}
	stop(edi_estimate_type_condition(self, parent,
		sprintf(paste0("%s: %s does not use the estimate type yet, so it is refused under estimate_type = ",
			"\"%s\". Under a type other than \"raw\" only compute_estimate(), the nonparametric bootstrap ",
			"(percentile / basic / symmetric) and the randomization p-value and interval follow the type."),
			cls, shown, type), type, procedure = procedure))
}

# Makes compute_estimate() raw on this object until `frame` (the calling
# method) exits, as base::on.exit() would there.
#' @keywords internal
#' @noRd
edi_estimate_type_raw_until_exit = function(private, frame) {
	prev = private$estimate_type_force_raw
	private$estimate_type_force_raw = TRUE
	restore = function() private$estimate_type_force_raw <- prev
	do.call(base::on.exit, list(as.call(list(restore)), TRUE, FALSE), envir = frame)
	invisible(NULL)
}

# The bootstrap interval / p-value types that work on a resampled corrected
# estimate: the ones that need only the replicate estimates (no replicate
# standard errors, no jackknife acceleration, no second-level bootstrap).
#' @keywords internal
#' @noRd
edi_estimate_type_bootstrap_type_gate = function(self, private, type, procedure) {
	if (!edi_estimate_type_is_active(private)) return(invisible(NULL))
	if (type %in% c("percentile", "basic", "symmetric")) return(invisible(NULL))
	stop(edi_estimate_type_condition(self, "edi_estimate_type_procedure_unsupported",
		sprintf(paste0("%s: %s with type = \"%s\" needs replicate standard errors, a jackknife or a second-level ",
			"bootstrap of the raw estimate, so it is refused under estimate_type = \"%s\"; use type = ",
			"\"percentile\" or \"basic\" (\"symmetric\" for the p-value)."),
			class(self)[1L], edi_procedure_call_label(procedure), type, edi_effective_estimate_type(private)),
		edi_effective_estimate_type(private), procedure = procedure))
}

# A reusable worker's statistic under a non-raw type: the worker's estimate for
# the current type (workers are clones, so they carry the type).
#' @keywords internal
#' @noRd
edi_worker_estimate_for_type = function(worker) {
	edi_worker_typed_estimate(worker, edi_effective_estimate_type(worker$.__enclos_env__$private))
}

# Wraps a resampling estimator hook: the hook itself under "raw" (unchanged
# behaviour), else the worker's estimate for the current type.
#' @keywords internal
#' @noRd
edi_estimate_type_worker_hook = function(private, hook) {
	# v1.1.0-TODO-299 (TODO-6): the call's type is resolved here and passed to the worker as an
	# argument (unified_api_family_estimate.R), not read from the worker's state.
	edi_typed_worker_hook(private, hook)
}

# The randomization statistic of an object (the observed one or a worker's):
# the class's hook under "raw", else the estimate for the current type.
#' @keywords internal
#' @noRd
edi_randomization_statistic = function(private, ...) {
	if (!edi_estimate_type_is_active(private)) {
		return(private$compute_treatment_estimate_during_randomization_inference(...))
	}
	private$compute_current_typed_estimate(estimate_only = TRUE)
}
