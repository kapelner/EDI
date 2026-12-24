# Whether a class's fast randomization/bootstrap path already operates on the model
# (link) scale rather than the raw response scale, so compute_rand_two_sided_pval()
# knows not to double-apply a response-scale transform.
inference_uses_model_scale_randomization_transform = function(inf_obj) {
	capabilities = tryCatch(inf_obj$capabilities(), error = function(e) character())
	inference_model_scale_randomization_transform_for(class(inf_obj), capabilities)
}

# Detail for a randomization CI that is NA (v1.0.6-TODO-90).
rand_ci_na_detail = function() {
	paste0("The search for the interval's bounds could not find deltas whose randomization p-values ",
		"cross alpha (typically too few finite null-distribution draws at the deltas tried, or ",
		"compute_pval(procedure = edi_randomization()) is NA). Check compute_pval(procedure = edi_randomization()) at delta = 0, or ",
		"use a bootstrap or asymptotic interval.")
}

# Same decision from a class lineage and a capability vector, without an
# object (TODO-119 capability audit, 2026-10-22): lets
# get_effective_capabilities() decide the randomization-CI scale mismatch from
# the registry alone, and avoids recursing through inf_obj$capabilities().
inference_model_scale_randomization_transform_for = function(classes, capabilities) {
	model_scale_capabilities = c(
		"standard_model_cache",
		"count_likelihood_plumbing",
		"kk_gee",
		"kk_glmm",
		"kk_passthrough"
	)
	any(model_scale_capabilities %in% capabilities) ||
		any(c("InferencePropQuantileRegr", "InferencePropGCompMeanDiff", "InferenceCountHurdleNegBin",
			"InferenceCountQuasiPoisson", "InferenceCountRobustPoisson") %in% classes)
}

# The Wald / asymptotic seed intervals that bracket the randomization CI search (and decide whether a Wald fallback
# interval exists) are built at level 1 - min(2 * alpha, 0.99). Owner ruling 2026-12-12 ("the Wald seed use
# min(2 * alpha, 0.99)"): through 1.0.x the seed level was alpha * 2, which is not a valid level for alpha >= 0.5: on
# a class that validates alpha (InferenceContinOLS, InferenceCountPoisson, ...) the seed call failed there and the
# Wald seed and fallback silently disappeared; on the others it gave a reversed interval (v1.1.0-TODO-299). Below alpha =
# 0.495 the seed is unchanged (exactly alpha * 2). edi_rand_ci_seed_z() is the matching normal quantile, so a seed
# interval's half-width divided by it is the SE guess (qnorm(1 - alpha) whenever the cap does not bind).
EDI_RAND_CI_SEED_ALPHA_MAX = 0.99
edi_rand_ci_seed_alpha = function(alpha) min(2 * alpha, EDI_RAND_CI_SEED_ALPHA_MAX)
edi_rand_ci_seed_z = function(alpha) stats::qnorm(1 - edi_rand_ci_seed_alpha(alpha) / 2)

#' Randomization-based Confidence Intervals
#'
#' Abstract class for randomization-based confidence interval inference.
#'
#' @eval rd_rand_score_statistic_section()
#' @keywords internal
InferenceRandCI = R6::R6Class("InferenceRandCI",
	lock_objects = FALSE,
	inherit = InferenceRand,
	public = list(
	),
	private = list(
		is_a_rand_ci = function() TRUE,
		check_randomization_ci_deadline = function(ci_search_control = NULL, label = "Randomization CI bisection"){
			deadline = if (is.list(ci_search_control)) ci_search_control$timeout_deadline else NULL
			if (is.null(deadline)) deadline = getOption("EDI.ci_timeout_deadline", default = NA_real_)
			deadline = suppressWarnings(as.numeric(deadline)[1L])
			if (is.na(deadline) || !is.finite(deadline)) return(invisible(FALSE))
			guard_sec = suppressWarnings(as.numeric(getOption("EDI.ci_timeout_guard_sec", default = 0.5))[1L])
			if (!is.finite(guard_sec) || guard_sec < 0) guard_sec = 0
			if (unname(proc.time()[["elapsed"]]) >= deadline - guard_sec) {
				stop(paste0(label, " reached elapsed time limit"), call. = FALSE)
			}
			invisible(FALSE)
		},
		# v1.0.6-TODO-202: not gated on should_run_asserts(); a `type` this response cannot
		# use would otherwise be silently ignored.
		assert_no_incidence_only_randomization_args = function(resp_type, type, args_for_type){
			if (!is.null(type)) {
				stop("Randomization type dispatch is only supported for incidence outcomes.")
			}
			if (!is.null(args_for_type)) {
				stop("args_for_type is only used for incidence randomization inference.")
			}
			invisible(NULL)
		},
		compute_randomization_ci_pval_cached = function(inf_obj, r, delta, transform_responses, permutations, ci_search_control, ci_pval_cache){
			cache_enabled = isTRUE(ci_search_control$pval_cache_enable) && !is.null(ci_pval_cache)
			if (cache_enabled) {
				cache_key = private$normalize_delta_for_cache(delta, ci_search_control$pval_cache_resolution)
				if (!is.null(ci_pval_cache[[cache_key]])) return(ci_pval_cache[[cache_key]])
			}
			# The CI search control is also the control consumed by the inference
			# object's sequential-MC p-value path. Keep the copy's current setting
			# visible for this call so high-precision confirmation's mc_enable=FALSE
			# request actually evaluates the complete fixed permutation set.
			obj_private = inf_obj$.__enclos_env__$private
			old_mc_control = obj_private$randomization_mc_control
			obj_private$randomization_mc_control = ci_search_control
			on.exit({ obj_private$randomization_mc_control = old_mc_control }, add = TRUE)
			# v1.0.6-TODO-90: one p-value per delta, so its NA warning is muffled here;
			# compute_rand_confidence_interval() warns once if the CI itself ends NA.
			pval = with_validated_randomization_transform(obj_private, transform_responses,
				tryCatch(
					edi_muffle_rand_pval_na_warnings(as.numeric(inf_obj$.__enclos_env__$private$compute_rand_two_sided_pval_private(
						r,
						delta = delta,
						transform_responses = transform_responses,
						na.rm = FALSE,
						show_progress = FALSE,
						permutations = permutations
					))),
					error = function(e) NA_real_
				)
			)
			if (length(pval) == 0L) pval = NA_real_ else pval = pval[1]
			if (cache_enabled) ci_pval_cache[[cache_key]] = pval
			pval
		},
		normalize_randomization_ci_search_control = function(ci_search_control, r, pval_epsilon){
			default_mc_batch = min(as.integer(r), max(25L, as.integer(ceiling(2 * sqrt(as.integer(r))))))
			defaults = list(
				fallback = "fallback",
				seed = "asymp_then_boot",
				max_radius_se_mult = 25,
				max_radius_scale_mult = 6,
				max_expansions = 7L,
				seed_boot_B = max(51L, min(as.integer(r), 201L)),
				pval_cache_enable = TRUE,
				pval_cache_resolution = pval_epsilon,
				mc_enable = as.integer(r) >= 200L,
				mc_batch_size = default_mc_batch,
				mc_min_draws = min(as.integer(r), max(100L, 2L * default_mc_batch)),
				mc_conf_level = 0.99,
				fit_warm_start_enable = TRUE,
				fit_reuse_factorizations = TRUE,
				timeout_deadline = getOption("EDI.ci_timeout_deadline", default = NA_real_),
				# See `high_precision_confirm_and_refine_ci_bound()`'s own
				# comment for what this buys: a full-enumeration (no early
				# stopping) re-check of each converged bound, with a short
				# full-precision re-bisection only if that check disagrees.
				# Off by default only makes sense for callers who have
				# already verified their own tolerance for the early-stopped
				# sequential-MC bisection's noise (e.g. repeated internal
				# calls in a bootstrap/simulation loop where the extra
				# per-call cost dominates); `compute_rand_confidence_interval()`
				# itself always leaves this on.
				high_precision_confirm = TRUE
			)
			if (should_run_asserts()) {
				assertList(ci_search_control, null.ok = TRUE)
			}
			ctrl = utils::modifyList(defaults, if (is.null(ci_search_control)) list() else ci_search_control)
			if (should_run_asserts()) {
				# v1.1.0-TODO-299 (§4c): the legal values come from the unified registry.
				assertChoice(ctrl$fallback, EDI_UNIFIED_RANDOMIZATION_ON_SEARCH_FAILURE)
				assertChoice(ctrl$seed, EDI_UNIFIED_NUMERICS_SCHEMA$ci_search_seed$values)
			}
			if (should_run_asserts()) {
				assertNumber(ctrl$max_radius_se_mult, lower = 0, finite = TRUE)
				assertNumber(ctrl$max_radius_scale_mult, lower = 0, finite = TRUE)
			}
			if (should_run_asserts()) {
				assertCount(ctrl$max_expansions, positive = TRUE)
				assertCount(ctrl$seed_boot_B, positive = TRUE)
				assertFlag(ctrl$pval_cache_enable)
			}
			if (should_run_asserts()) {
				assertNumber(ctrl$pval_cache_resolution, lower = .Machine$double.eps, finite = TRUE)
			}
			if (should_run_asserts()) {
				assertFlag(ctrl$mc_enable)
				assertCount(ctrl$mc_batch_size, positive = TRUE)
				assertCount(ctrl$mc_min_draws, positive = TRUE)
			}
			if (should_run_asserts()) {
				assert_open_unit_interval(ctrl$mc_conf_level)
			}
			if (should_run_asserts()) {
				assertFlag(ctrl$fit_warm_start_enable)
				assertFlag(ctrl$fit_reuse_factorizations)
				assertFlag(ctrl$high_precision_confirm)
			}
			ctrl$max_expansions = as.integer(ctrl$max_expansions)
			ctrl$seed_boot_B = as.integer(ctrl$seed_boot_B)
			ctrl$pval_cache_resolution = as.numeric(ctrl$pval_cache_resolution)
			ctrl$timeout_deadline = suppressWarnings(as.numeric(ctrl$timeout_deadline)[1L])
			ctrl$mc_batch_size = min(as.integer(r), as.integer(ctrl$mc_batch_size))
			ctrl$mc_min_draws = min(as.integer(r), max(as.integer(ctrl$mc_batch_size), as.integer(ctrl$mc_min_draws)))
			ctrl
		},
		normalize_exact_inference_args = function(type, args_for_type = NULL, pval_epsilon = NULL){
			zhang_normalize_exact_inference_args(type, args_for_type = args_for_type, pval_epsilon = pval_epsilon)
		},
		assert_exact_inference_params = function(type, args_for_type){
			zhang_assert_exact_inference_params(self, type, args_for_type)
		},
		compute_exact_confidence_interval_rand = function(type, alpha, args_for_type){
			private$assert_design_supports_randomization_draw("Randomization inference")
			if (should_run_asserts()) {
				assert_open_unit_interval(alpha)
				private$assert_exact_inference_params(type, args_for_type)
			}
			zhang_exact_ci_by_type(self, type, alpha, args_for_type)
		},
		compute_exact_two_sided_pval_rand = function(type, delta, args_for_type){
			private$assert_design_supports_randomization_draw("Randomization inference")
			if (should_run_asserts()) {
				assertNumeric(delta, len = 1, finite = TRUE, any.missing = FALSE)
				private$assert_exact_inference_params(type, args_for_type)
			}
			zhang_exact_pval_by_type(self, type, delta, args_for_type)
		},
		build_randomization_ci_search_bounds = function(inf_obj, r, alpha, transform_arg, permutations, ci_search_control, ci_pval_cache){
			normalize_ci = function(ci){
				ci = as.numeric(ci)
				if (length(ci) < 2L || !all(is.finite(ci[1:2]))) return(c(NA_real_, NA_real_))
				sort(ci[1:2])
			}
			obj_private = inf_obj$.__enclos_env__$private
			permutation_signature = if (is.null(permutations)) NULL else obj_private$stable_signature(permutations)
			has_current_affine_cache = !is.null(permutation_signature) &&
				!is.null(obj_private$cached_values$t0s_rand_permutation_signature) &&
				identical(obj_private$cached_values$t0s_rand_permutation_signature, permutation_signature) &&
				length(obj_private$cached_values$t0s_rand) >= r &&
				length(obj_private$cached_values$t0s_rand_slopes) >= r
			if (isTRUE(obj_private$supports_additive_delta_shift(transform_arg)) && !has_current_affine_cache) {
				# The affine cache is valid only for a full-r delta-zero distribution.
				# It must also come from this CI's fixed permutation set: a prior
				# p-value can leave a complete cache for different permutations.
				# Disable sequential stopping for this one warm-up; every later delta is
				# then O(r) arithmetic on the same fixed permutation set.
				old_mc_control = obj_private$randomization_mc_control
				full_control = ci_search_control
				full_control$mc_enable = FALSE
				obj_private$randomization_mc_control = full_control
				on.exit({ obj_private$randomization_mc_control = old_mc_control }, add = TRUE)
				private$compute_randomization_ci_pval_cached(inf_obj, r, 0, transform_arg, permutations, full_control, ci_pval_cache)
			}
			est = as.numeric(inf_obj$compute_estimate())
			if (length(est) == 0L || !is.finite(est[1])) est = NA_real_ else est = est[1]
			seed_cis = private$get_randomization_ci_seed_candidates(inf_obj, alpha)
			wald_ci = normalize_ci(seed_cis$wald_ci)
			asym_ci = normalize_ci(seed_cis$asym_ci)
			if (!is.finite(est) && all(is.finite(wald_ci))) est = mean(wald_ci)
			if (!is.finite(est) && all(is.finite(asym_ci))) est = mean(asym_ci)
			response_scale = edi_sd(obj_private$y, na.rm = TRUE)
			if (!is.finite(response_scale) || response_scale <= 0) response_scale = edi_iqr(obj_private$y, na.rm = TRUE) / 1.349
			if (!is.finite(response_scale) || response_scale <= 0) response_scale = 1
			if (!is.finite(est)) est = edi_median(obj_private$y, na.rm = TRUE)
			if (!is.finite(est)) est = 0
			se_guess = NA_real_
			if (all(is.finite(wald_ci))) se_guess = max(abs(wald_ci - est)) / edi_rand_ci_seed_z(alpha)
			if (!is.finite(se_guess) && all(is.finite(asym_ci))) se_guess = max(abs(asym_ci - est)) / edi_rand_ci_seed_z(alpha)
			if (!is.finite(se_guess) || se_guess <= 0) se_guess = response_scale / sqrt(max(1, obj_private$n))
			if (!is.finite(se_guess) || se_guess <= 0) se_guess = response_scale
			# A class whose compute_estimate() is not on the additive-delta scale
			# (e.g. InferenceRandCustom with a t statistic) supplies a delta-scale
			# centre and SE through this optional hook; the search is centred there
			# and the Wald/asymptotic seeds (which are on the statistic's scale) are
			# not used.
			delta_seed = if (is.function(obj_private$get_randomization_ci_delta_scale_seed)) obj_private$get_randomization_ci_delta_scale_seed() else NULL
			if (!is.null(delta_seed) && is.finite(delta_seed$est) && is.finite(delta_seed$se) && delta_seed$se > 0) {
				est = as.numeric(delta_seed$est)
				se_guess = as.numeric(delta_seed$se)
				wald_ci = c(NA_real_, NA_real_)
				asym_ci = c(NA_real_, NA_real_)
			}
			default_seed_ci = sort(c(est - 2 * se_guess, est + 2 * se_guess))
			fallback_ci = if (all(is.finite(wald_ci))) wald_ci else if (all(is.finite(asym_ci))) asym_ci else c(NA_real_, NA_real_)
			# v1.1.0-TODO-299 (DECISION-v1.1.0-TODO-299o): which procedure the fallback interval comes from.
			fallback_source = if (all(is.finite(wald_ci))) "wald" else if (all(is.finite(asym_ci))) "asymptotic" else NA_character_
			seed_ci = switch(ci_search_control$seed,
				asymp_then_boot = if (all(is.finite(wald_ci))) wald_ci else if (all(is.finite(asym_ci))) asym_ci else default_seed_ci,
				boot_then_asymp = if (all(is.finite(wald_ci))) wald_ci else if (all(is.finite(asym_ci))) asym_ci else default_seed_ci,
				asymp_only = if (all(is.finite(wald_ci))) wald_ci else if (all(is.finite(asym_ci))) asym_ci else c(NA_real_, NA_real_),
				boot_only = if (all(is.finite(wald_ci))) wald_ci else if (all(is.finite(asym_ci))) asym_ci else c(NA_real_, NA_real_),
				none = default_seed_ci
			)
			max_radius = max(ci_search_control$max_radius_se_mult * se_guess, ci_search_control$max_radius_scale_mult * response_scale, 1)
			min_radius = min(max(se_guess, 10 * .Machine$double.eps), max_radius)
			# The inversion needs an interior point that the test accepts (p >= alpha).
			# If the centre is rejected, look for an accepted delta on a coarse grid
			# around it; if there is none, do not bisect inside a band of rejected
			# deltas (that returns a "CI" no accepted delta lies in).
			pval_at_est = private$compute_randomization_ci_pval_cached(inf_obj, r, est, transform_arg, permutations, ci_search_control, ci_pval_cache)
			if (!is.finite(pval_at_est) || pval_at_est < alpha) {
				grid = est + se_guess * c(-0.5, 0.5, -1, 1, -2, 2, -4, 4, -8, 8)
				grid = grid[abs(grid - est) <= max_radius]
				best_pval = if (is.finite(pval_at_est)) pval_at_est else -Inf
				best_delta = est
				for (g in grid) {
					private$check_randomization_ci_deadline(ci_search_control, "Randomization CI seed search")
					pg = private$compute_randomization_ci_pval_cached(inf_obj, r, g, transform_arg, permutations, ci_search_control, ci_pval_cache)
					if (is.finite(pg) && pg > best_pval) { best_pval = pg; best_delta = g }
					if (is.finite(pg) && pg >= alpha) break
				}
				if (best_pval < alpha) {
					# No finite p-value at any delta tried: the randomization statistic is
					# unavailable (not "rejected everywhere"), so keep the historical
					# behaviour -- NA bounds, which the caller turns into the fallback
					# CI or an NA CI flagged non-estimable -- rather than erroring.
					# Only a finite-but-all-rejected search is an error.
					if (all(is.finite(fallback_ci)) || !is.finite(best_pval)) {
						return(list(est = est, l = NA_real_, u = NA_real_, fallback_ci = fallback_ci, fallback_source = fallback_source))
					}
					stop("Randomization CI search could not find any shift delta with randomization p-value >= alpha (best p = ",
						signif(best_pval, 3), " at delta = ", signif(best_delta, 4),
						"); the test rejects every delta tried, so no confidence interval can be inverted. ",
						"Check that the statistic responds to an additive shift of the treated responses.", call. = FALSE)
				}
				est = best_delta
			}
			l = max(seed_ci[1], est - max_radius)
			u = min(seed_ci[2], est + max_radius)
			if (!is.finite(l) || l >= est) l = est - min_radius
			if (!is.finite(u) || u <= est) u = est + min_radius
			l = private$expand_bound(inf_obj, l, est, r, transform_arg, permutations, alpha, TRUE, max_radius, ci_search_control$max_expansions, ci_search_control, ci_pval_cache)
			u = private$expand_bound(inf_obj, u, est, r, transform_arg, permutations, alpha, FALSE, max_radius, ci_search_control$max_expansions, ci_search_control, ci_pval_cache)
			list(est = est, l = l, u = u, fallback_ci = fallback_ci, fallback_source = fallback_source)
		},
		# DECISION-v1.1.0-TODO-299r (owner 2026-12-06): the fallback interval returned when the randomization CI
		# search fails is computed at the requested level 1 - alpha. Through 1.0.x it reused the search's seed
		# interval, computed with alpha * 2 (a 90% interval for a 95% request). The seeds stay at
		# edi_rand_ci_seed_alpha(alpha) = min(2 * alpha, 0.99) (owner ruling 2026-12-12): they only bracket the search.
		randomization_ci_fallback_at_level = function(inf_obj, source, alpha){
			if (is.null(source) || is.na(source) || !is.function(inf_obj$.__enclos_env__$private$compute_asymp_confidence_interval_private)) return(c(NA_real_, NA_real_))
			ci = tryCatch({
				if (identical(source, "wald")) {
					# v1.1.0-TODO-299: the Wald interval as a call-scoped testing type on the worker, restored after
					restore_tt = edi_with_wald_call_context(inf_obj$.__enclos_env__$private)
					if (is.function(restore_tt)) on.exit(restore_tt(), add = TRUE)
				}
				as.numeric(inf_obj$.__enclos_env__$private$compute_asymp_confidence_interval_private(alpha = alpha))
			}, error = function(e) c(NA_real_, NA_real_))
			if (length(ci) < 2L || !all(is.finite(ci[1:2]))) return(c(NA_real_, NA_real_))
			sort(ci[1:2])
		},
		get_randomization_ci_seed_candidates = function(inf_obj, alpha){
			normalize_ci = function(ci){
				ci = as.numeric(ci)
				if (length(ci) < 2L || !all(is.finite(ci[1:2]))) return(c(NA_real_, NA_real_))
				sort(ci[1:2])
			}
			wald_ci = c(NA_real_, NA_real_)
			asym_ci = c(NA_real_, NA_real_)
			# Behavior check, NOT class identity: `is(inf_obj, "InferenceAsymp")`
			# was FALSE for every class migrated to define_inference_class()
			# (parent = Inference, Wald arriving as a component), which silently
			# dropped the Wald/asymp seed candidates -- and with them the
			# fallback_ci -- from every migrated class's randomization CI: where
			# the pre-migration class returned the Wald-seeded fallback when the
			# bisection could not converge, the migrated class returned c(NA, NA).
			# Found 2026-08-17 by the InferenceCountKKHurdlePoissonIVWC migration
			# golden (legacy ladder fixture finite, migrated NA). The method
			# calls inside are individually tryCatch-protected, so probing by
			# method presence is safe for any class shape.
			if (is.function(inf_obj$.__enclos_env__$private$compute_asymp_confidence_interval_private)) {
				asym_ci = normalize_ci(tryCatch(inf_obj$.__enclos_env__$private$compute_asymp_confidence_interval_private(alpha = edi_rand_ci_seed_alpha(alpha)), error = function(e) c(NA_real_, NA_real_)))
				supported = tryCatch(inf_obj$.__enclos_env__$private$get_supported_testing_types_private(), error = function(e) character())
				if ("wald" %in% supported) {
					wald_ci = normalize_ci(tryCatch({
						restore_tt = edi_with_wald_call_context(inf_obj$.__enclos_env__$private)
						if (is.function(restore_tt)) on.exit(restore_tt(), add = TRUE)
						inf_obj$.__enclos_env__$private$compute_asymp_confidence_interval_private(alpha = edi_rand_ci_seed_alpha(alpha))
					}, error = function(e) c(NA_real_, NA_real_)))
				}
			}
			list(wald_ci = wald_ci, asym_ci = asym_ci)
		},
		expand_bound = function(inf_obj, bound, est, r, transform_arg, permutations, target_pval, lower, max_radius, max_expansions, ci_search_control, ci_pval_cache){
			evaluate_pval = function(delta) {
				private$compute_randomization_ci_pval_cached(inf_obj, r, delta, transform_arg, permutations, ci_search_control, ci_pval_cache)
			}
			if (!is.finite(bound) || !is.finite(est) || !is.finite(max_radius) || max_radius <= 0) return(NA_real_)
			bound = if (lower) max(bound, est - max_radius) else min(bound, est + max_radius)
			private$check_randomization_ci_deadline(ci_search_control, "Randomization CI bound expansion")
			pval_bound = evaluate_pval(bound)
			private$check_randomization_ci_deadline(ci_search_control, "Randomization CI bound expansion")
			if (is.finite(pval_bound) && pval_bound < target_pval) return(bound)
			step = abs(est - bound)
			if (!is.finite(step) || step <= 0) step = min(max_radius / 4, 1)
			for (iter in seq_len(max_expansions)) {
				private$check_randomization_ci_deadline(ci_search_control, "Randomization CI bound expansion")
				step = min(step * 2, max_radius)
				candidate = if (lower) est - step else est + step
				pval_candidate = evaluate_pval(candidate)
				private$check_randomization_ci_deadline(ci_search_control, "Randomization CI bound expansion")
				if (is.finite(pval_candidate) && pval_candidate < target_pval) return(candidate)
				if (step >= max_radius) break
			}
			# Conservative fallback: no bracket found within max_radius.
			# Return the search boundary so the bisection can detect and report it.
			if (lower) est - max_radius else est + max_radius
		},
		# Final high-precision confirmation pass (per user request, 2026-08-26,
		# after the "CI's that do not cover zero but have pval>5%" /
		# off-center-CI reports). Every p-value the bisection above consults
		# may itself be a noisy early-stopped Monte Carlo estimate
		# (`mc_enable`, `compute_two_sided_pval_with_sequential_mc()`) --
		# individually reliable only at its own per-look confidence
		# (`mc_conf_level`, default 0.99), but a single bound's search can
		# consult it up to ~30+ times (bracket repair, expansion, bisection),
		# and the bisection has no way to notice or correct a wrong look
		# once it has already steered the bracket on it. Paying full
		# precision (`mc_enable = FALSE`, every requested draw, no early
		# stopping) at EVERY one of those looks was already measured
		# elsewhere in this package to be ~5x slower for a similar
		# correction-factor search (see `get_bartlett_factor_approx()`'s own
		# comment) and would reintroduce the exact runtime blowup that
		# motivated adding sequential MC early stopping in the first place.
		# Instead: trust the cheap bisection to get close fast, then spend
		# ONE full-precision re-check at the point it converged to, and only
		# pay for a short additional full-precision re-bisection (bounded at
		# 15 extra evaluations, not 30) in the rare case that check
		# disagrees about which side of `pval_th` the bound actually falls
		# on. This is a pragmatic stopgap, not a full fix -- it corrects
		# whatever noise survived to the FINAL converged bound, but does not
		# control the overall search's multiplicity/error rate the way a
		# genuine anytime-valid confidence sequence redesign would (see
		# `metadata/new_feature_plans/` for that deeper redesign,
		# not yet implemented).
		high_precision_confirm_and_refine_ci_bound = function(l, u, lower, r, transform_responses, permutations, ci_search_control, pval_th, tol){
			if (!isTRUE(ci_search_control$high_precision_confirm)) return(if (lower) l else u)
			full_precision_control = utils::modifyList(ci_search_control, list(mc_enable = FALSE))
			# A fresh, unshared cache: the cheap (possibly early-stopped)
			# p-values already sitting in the caller's `ci_pval_cache` for
			# these exact deltas must NOT be reused here, or this whole pass
			# would just read back the noisy answer it exists to check.
			full_pval_cache = new.env(parent = emptyenv())
			evaluate_full = function(delta) {
				private$check_randomization_ci_deadline(ci_search_control, "Randomization CI high-precision confirmation")
				private$compute_randomization_ci_pval_cached(self, r, delta, transform_responses, permutations, full_precision_control, full_pval_cache)
			}
			pval_l = evaluate_full(l)
			pval_u = evaluate_full(u)
			if (!is.finite(pval_l) || !is.finite(pval_u)) return(if (lower) l else u)
			if ((pval_l - pval_th) * (pval_u - pval_th) > 0) {
				# Full precision says both ends of the cheap bisection's final
				# bracket land on the SAME side of the threshold -- the
				# crossing the cheap pass thought it found there was Monte
				# Carlo noise, not a real one. There is nothing reliable to
				# bisect between (no verified sign change), so fall back to
				# the conservative (outer) end of the search range for this
				# bound's direction -- wider than necessary, never narrower
				# than justified.
				#
				# Bug fixed 2026-09-06: this used to pick `l` whenever
				# `pval_l` was non-significant, which is correct for a LOWER
				# bound (there `l` really is the outer/conservative end) but
				# wrong for an UPPER bound, where `l = est` (the point
				# estimate) and `pval_l` at the estimate is essentially
				# always non-significant -- so every "conservative upper
				# bound" case silently collapsed the returned upper limit to
				# the point estimate, producing badly-too-narrow intervals.
				# Confirmed by simulation: empirical coverage was ~51-61%
				# instead of ~95% for InferenceContinLin/OLS/QuantileRegr and
				# the KK OneLik classes before this fix.
				non_sig_end = if (lower) l else u
				return(non_sig_end)
			}
			l2 = l; u2 = u; pval_l2 = pval_l; pval_u2 = pval_u
			for (iter in seq_len(15L)) {
				private$check_randomization_ci_deadline(ci_search_control, "Randomization CI high-precision confirmation")
				if (abs(u2 - l2) <= tol || abs(pval_u2 - pval_l2) <= tol) break
				m = (l2 + u2) / 2
				pval_m = evaluate_full(m)
				if (!is.finite(pval_m)) break
				# The accepted side is above the lower bound and below the upper bound.
				if (pval_m >= pval_th) {
					if (lower) { u2 = m; pval_u2 = pval_m } else { l2 = m; pval_l2 = pval_m }
				} else {
					if (lower) { l2 = m; pval_l2 = pval_m } else { u2 = m; pval_u2 = pval_m }
				}
			}
			if (lower) l2 else u2
		},
			compute_ci_by_inverting_the_randomization_test_iteratively = function(r, l, u, pval_th, tol, transform_responses, lower, show_progress = TRUE, permutations = NULL, ci_search_control = NULL, ci_pval_cache = NULL){
			evaluate_pval = function(delta) {
				private$compute_randomization_ci_pval_cached(self, r, delta, transform_responses, permutations, ci_search_control, ci_pval_cache)
			}
			private$check_randomization_ci_deadline(ci_search_control, "Randomization CI bisection")
			pval_l = evaluate_pval(l)
			private$check_randomization_ci_deadline(ci_search_control, "Randomization CI bisection")
			pval_u = evaluate_pval(u)
			private$check_randomization_ci_deadline(ci_search_control, "Randomization CI bisection")
			if (length(pval_l) == 0) pval_l = NA_real_; if (length(pval_u) == 0) pval_u = NA_real_
			for (k in seq_len(30L)) {
				private$check_randomization_ci_deadline(ci_search_control, "Randomization CI bisection")
				if (!is.na(pval_l) && !is.na(pval_u)) break
				if (is.na(pval_l)) { l = (l + u) / 2; pval_l = evaluate_pval(l) }
				private$check_randomization_ci_deadline(ci_search_control, "Randomization CI bisection")
				if (is.na(pval_u)) { u = (l + u) / 2; pval_u = evaluate_pval(u) }
				private$check_randomization_ci_deadline(ci_search_control, "Randomization CI bisection")
			}
			if (is.na(pval_l) || is.na(pval_u) || !all(is.finite(c(l, u)))) return(NA_real_)
			# Conservative bound: p-value at the search boundary still >= alpha,
			# meaning the true CI bound lies beyond the search radius.
			# Return the boundary as a valid (conservative) one-sided limit.
			if (lower && is.finite(pval_l) && pval_l >= pval_th) {
				message(sprintf(
					"Randomization CI lower bound is conservative: p-value at search boundary delta=%.4g is %.4g >= %.4g. True CI lower bound may extend further left. (rand_ci_conservative_count++)",
					l, pval_l, pval_th))
				private[["rand_ci_conservative_count"]] = (if (is.null(private[["rand_ci_conservative_count"]])) 0L else private[["rand_ci_conservative_count"]]) + 1L
				return(private$high_precision_confirm_and_refine_ci_bound(l, u, lower, r, transform_responses, permutations, ci_search_control, pval_th, tol))
			}
			if (!lower && is.finite(pval_u) && pval_u >= pval_th) {
				message(sprintf(
					"Randomization CI upper bound is conservative: p-value at search boundary delta=%.4g is %.4g >= %.4g. True CI upper bound may extend further right. (rand_ci_conservative_count++)",
					u, pval_u, pval_th))
				private[["rand_ci_conservative_count"]] = (if (is.null(private[["rand_ci_conservative_count"]])) 0L else private[["rand_ci_conservative_count"]]) + 1L
				return(private$high_precision_confirm_and_refine_ci_bound(l, u, lower, r, transform_responses, permutations, ci_search_control, pval_th, tol))
			}
			iter = 0; progress_label = if (lower) "CI lower" else "CI upper"
			repeat {
				private$check_randomization_ci_deadline(ci_search_control, "Randomization CI bisection")
				pval_span = abs(pval_u - pval_l)
				if ((abs(u - l)) <= tol || pval_span <= tol) {
					if (isTRUE(show_progress)) cat(sprintf("\r%s iter=%d pval_span=%.6g (target<=%.6g) done\n", progress_label, iter, pval_span, tol))
					return(private$high_precision_confirm_and_refine_ci_bound(l, u, lower, r, transform_responses, permutations, ci_search_control, pval_th, tol))
				}
				m = (l + u) / 2.0; pval_m = evaluate_pval(m)
				private$check_randomization_ci_deadline(ci_search_control, "Randomization CI bisection")
				if (is.na(pval_m)) { if (lower) { l = m; pval_l = 0 } else { u = m; pval_u = 0 }; iter = iter + 1; next }
				if (pval_m >= pval_th && lower) { u = m; pval_u = pval_m }
				else if (pval_m >= pval_th && !lower) { l = m; pval_l = pval_m }
				else if (lower) { l = m; pval_l = pval_m }
				else { u = m; pval_u = pval_m }
				iter = iter + 1
				if (isTRUE(show_progress)) cat(sprintf("\r%s iter=%d pval_span=%.6g (target<=%.6g)", progress_label, iter, pval_span, tol))
			}
		},
		# @description Compute a randomization-based two-sided p-value for the treatment effect.
		# @param r Number of randomization vectors.
		# @param delta Null treatment effect value.
		# @param transform_responses Response transformation to apply during the test. For
		#   survival responses the default \code{"none"} resolves to \code{"log"}, which
		#   multiplies the recorded times of the
		#   units treated under each reference allocation by \eqn{e^\delta}, event and
		#   censoring times alike, with censoring indicators unchanged -- the rank-based
		#   AFT residual construction (Tsiatis 1990; Wei, Ying and Lin 1990; Jin, Lin, Wei
		#   and Ying 2003); see \code{compute_rand_confidence_interval()} for the assumptions.
		#   Allowed values: \code{"none"} (the default), \code{"log"} and \code{"logit"}.
		#   \code{"none"} resolves by response type: an additive shift for continuous
		#   responses, \code{"logit"} for proportion and \code{"log"} for count and survival.
		#   \code{"log"} multiplies the treated responses by \eqn{e^\delta}{exp(delta)}
		#   (counts are then rounded); \code{"logit"} adds \eqn{\delta} on the logit scale
		#   (see \code{zero_one_logit_clamp}). An explicit \code{"log"} requires strictly
		#   positive responses and \code{"logit"} requires responses in \eqn{[0, 1]}.
		#   With \code{delta = 0} validation still runs and the responses are left as observed.
		# @param na.rm Drop non-finite draws. They are always dropped (\code{na.rm = FALSE} does not keep
		#   them); at least \eqn{\max(10, \lfloor r/10 \rfloor)}{max(10, floor(r/10))} finite draws are
		#   required, otherwise \code{NA}. See \code{InferenceRand$compute_pval(procedure = edi_randomization())}.
		# @param show_progress Whether to show progress.
		# @param permutations Optional pre-generated assignment draws.
		#   \code{NULL} (the default) draws them from the design. Otherwise a list with
		#   element \code{w_mat}, a numeric \eqn{n \times r}{n x r} matrix of 0/1 assignment
		#   vectors (one column per draw, rows in subject order, 1 = treatment) with at least
		#   \code{r} columns, and optionally \code{m_mat}, a matching \eqn{n \times r}{n x r}
		#   matrix of block/match ids per draw (\code{NULL} otherwise). A bare assignment
		#   matrix is equivalent to \code{list(w_mat = ...)}. The first \code{r} columns
		#   are used. Supply assignments from the design's randomization mechanism for a valid test.
		# @param type \code{NULL} (default), \code{"score"} or \code{"Zhang"}.
		#   \code{NULL} computes the p-value from the randomization draws with the class's own
		#   statistic (the treatment estimate, refit on every draw).
		#
		#   \code{"score"} (v1.1.0-TODO-300) uses the score statistic at the null fit instead: the
		#   class's model is fit once with the treatment effect fixed at 0, each unit's score
		#   contribution \eqn{r_i} for the treatment parameter is taken from that fit, and the
		#   statistic is \eqn{T(w) = \sum_i w_i r_i}{T(w) = sum_i w_i r_i}, so each redraw costs one
		#   inner product and no refit. Under the sharp null of no effect the responses do not change
		#   with \eqn{w}, so the test is exact like any randomization test; it is a different
		#   statistic from the default, so its p-values and power differ (it is locally most
		#   powerful against small effects in the model's treatment direction). It uses the same
		#   draws (cached under its own key), tail counts, tie rule, \eqn{(1 + b)/(1 + B)} counting
		#   and sequential Monte Carlo early stop as the default statistic. It tests only
		#   \code{delta = 0} with \code{transform_responses = "none"} and \code{args_for_type = NULL}
		#   (anything else is an error); the randomization confidence interval does not use it.
		#   Its scores come from the observed design structure (e.g. the observed pairs). On a
		#   \code{DesignSeqOneByOneKK21} design that replays its draws
		#   (\code{condition_on_ws_for_rand_tests = FALSE}) it is exact at \code{delta = 0}: KK21's
		#   pairs depend on the responses, the covariates and the matching cutoff's own random draws,
		#   never on the assignment, so the observed pairs serve every replayed assignment and the
		#   replays' own pairings are ignored; there \code{delta != 0} and the score interval are
		#   refused (an \code{edi_unsupported_procedure} error, reason
		#   \code{rand_score_replay_requires_delta_zero}), since the replayed draws change with the
		#   null delta. On \code{DesignSeqOneByOneKK21stepwise} with
		#   \code{condition_on_ws_for_rand_tests = FALSE} (its weights regress on \eqn{w}, so its pairs
		#   depend on the assignment), or with \code{permutations} that carry their own pairings (an
		#   \code{m_mat}, or draws with \code{m_vec}) on a design that does not replay, it returns
		#   \code{NA} with an \code{edi_unsupported_procedure} warning.
		#   On \code{DesignSeqOneByOneKK21stepwise} with the default
		#   \code{condition_on_ws_for_rand_tests = TRUE} it is approximate in the same way as the
		#   default statistic. If
		#   the null fit fails the p-value is \code{NA} with a warning. The classes that offer it are
		#   listed in the section "Score randomization statistic" (generated from the class
		#   registry); every other class refuses it with an \code{edi_unsupported_procedure} error.
		#
		#   \code{"Zhang"} instead returns the Zhang exact combined test (see
		#   \code{\link[EDI:InferenceIncidExactZhang]{InferenceIncidExactZhang}}); it applies
		#   only to incidence responses on a Bernoulli or matching design. For any other
		#   response or design, \code{"Zhang"} is an error; other strings
		#   (for example \code{"Fisher"} or \code{"exact"}) are rejected.
		# @param args_for_type \code{NULL} or a list keyed by \code{type}, used only with
		#   \code{type = "Zhang"}: \code{list(Zhang = list(combination_method = "Stouffer"))},
		#   where \code{combination_method} is \code{"Fisher"} (default), \code{"Stouffer"}
		#   or \code{"min_p"}.
		# @param zero_one_logit_clamp Clamping distance from the 0/1 boundaries used by the
		#   \code{"logit"} response transform: responses are clamped to
		#   \code{[zero_one_logit_clamp, 1 - zero_one_logit_clamp]} before taking the logit,
		#   so exact 0 and 1 values stay finite. Default \code{.Machine$double.eps}.
		# @param alternative \code{"two.sided"} (default), \code{"greater"} or \code{"less"};
		#   see \code{InferenceRand$compute_pval(procedure = edi_randomization())}. Use \code{"greater"} for a
		#   non-negative, one-tailed-by-construction statistic (squared difference, chi-square).
		#   The observed allocation counts as one of the \eqn{B} finite draws: two-sided is
		#   \eqn{\min(1, 2(1 + \min(b_{\ge}, b_{\le}))/(1 + B))}{min(1, 2 (1 + min(b_ge, b_le)) / (1 + B))}
		#   (doubled smaller tail, smallest value \eqn{2/(B + 1)}), one-sided
		#   \eqn{(1 + b)/(1 + B)} (smallest \eqn{1/(B + 1)}); exact (size at most \eqn{\alpha},
		#   Phipson and Smyth 2010) and never 0; the realized allocation is never counted twice
		#   (see \code{InferenceRand$compute_pval(procedure = edi_randomization())}). \code{type = "Zhang"} is an exact test that
		#   does not use the draws.
		# @return A two-sided p-value (a single-tail p-value when \code{alternative} is not \code{"two.sided"}).
		compute_rand_two_sided_pval_private = function(r = 501, delta = 0, transform_responses = "none", na.rm = TRUE, show_progress = TRUE, permutations = NULL, type = NULL, args_for_type = NULL, zero_one_logit_clamp = .Machine$double.eps, alternative = "two.sided"){
			edi_estimate_type_gate(self, private, "randomization", "compute_rand_two_sided_pval")
			# v1.1.0-TODO-300: the score statistic, shared by every class with the rand_score_residuals() hook
			# (private$compute_score_rand_pval() in InferenceRand); a class without it refuses (classed error).
			if (identical(type, "score")) {
				if (!is.function(private$compute_score_rand_pval)) rand_score_refuse_not_offered(self)
				return(private$compute_score_rand_pval(r = r, delta = delta, transform_responses = transform_responses,
					permutations = permutations, args_for_type = args_for_type, alternative = alternative))
			}
			# v1.0.6-TODO-42 / v1.0.6-TODO-64: same incidence delta guard for every statistic form.
			# Owner ruling 2026-12-03: refused through the registry (EDI_INFERENCE_NONZERO_DELTA_UNSUPPORTED).
			edi_stop_nonzero_delta_unsupported(self, "randomization_test", delta)
			private$assert_design_supports_randomization_draw("Randomization inference")
			if (should_run_asserts()) {
				assertFlag(na.rm)
			}
			# v1.0.6-TODO-202: the `type` dispatch and these two refusals are behaviour, not
			# assertions, so they run whatever the assertion setting. They used to sit inside
			# `if (should_run_asserts())`, so with assertions off `type = "Zhang"` was ignored and
			# the randomization-draw p-value came back instead, with no message.
			if (private$should_use_zhang_incidence_randomization() && !identical(transform_responses, "none")) {
				edi_raise_unsupported_procedure_message(self, "randomization_test", "transform_responses_incidence_not_supported", "transform_responses is not supported for incidence randomization inference.")
			}
			# Exact incidence tests only when explicitly requested via `type`; the
			# default p-value always comes from the randomization draws.
			if (!is.null(type) && private$should_use_zhang_incidence_randomization()){
				rand_type = type
				exact_args = private$normalize_exact_inference_args(
					rand_type,
					args_for_type = args_for_type
				)
				return(private$compute_exact_two_sided_pval_rand(rand_type, delta, exact_args))
			}
			private$assert_no_incidence_only_randomization_args(private$des_obj_priv_int$response_type, type, args_for_type)
			# Not super$compute_rand_two_sided_pval_private(): a class composed via
			# define_inference_class() that splices this method in as a raw function
			# copy (not real inheritance -- see the "generic self-aliased overrides"
			# pattern in e.g. inference_incidence_gcomp.R, inference_incidence_risk_diff.R)
			# has no InferenceRand ancestor for super$ to resolve against under the
			# shallow `inherit = Inference` hierarchy -- super$compute_rand_two_sided_pval_private
			# is simply absent there, so calling it throws "attempt to apply
			# non-function" (caught by test-simulation-framework-advanced.R against
			# InferenceIncidRiskDiff). Rebinding the borrowed function's environment to
			# the current call's (which already has correctly-bound self/private/super
			# for whichever class this method was spliced into, by the same R6
			# construction-time rebinding that makes self$/private$ work in every other
			# spliced-in method) lets self/private resolve correctly regardless of the
			# real inheritance chain, without requiring every class that splices this
			# public method in to also splice in a matching private helper.
			core_fn = InferenceRand$private_methods$compute_rand_two_sided_pval_private
			environment(core_fn) = environment()
			core_fn(
				r = r,
				delta = delta,
				transform_responses = transform_responses,
				na.rm = na.rm,
				show_progress = show_progress,
				permutations = permutations,
				zero_one_logit_clamp = zero_one_logit_clamp,
				alternative = alternative
			)
		},
		# @description Computes a randomization-based confidence interval by inverting the
		#   randomization test: the interval is the set of \eqn{\delta} for which the two-sided
		#   randomization p-value of the sharp null "treatment effect \eqn{= \delta}" is at
		#   least \code{alpha}. For each candidate \eqn{\delta} the control potential
		#   outcomes are first imputed under that sharp null by removing the hypothesized
		#   effect from the units that were actually treated; then, for each reference
		#   allocation \eqn{w_b}, the effect is applied to the units treated under
		#   \eqn{w_b} — on the response type's scale (additive for continuous responses,
		#   multiplicative \eqn{e^\delta} for counts and survival times, a logit shift for
		#   proportions) — the estimator is recomputed, and the observed estimate is
		#   compared with the resulting reference distribution. This is the
		#   impute-then-permute construction of Rosenbaum (2002, ch. 2) and Imbens and
		#   Rubin (2015, ch. 5): \eqn{y_{sim} = y - \delta w_{obs} + \delta w_b} on the
		#   additive scale. For mean-difference, OLS, Lin, and verified KK OLS
		#   one-likelihood estimators, EDI computes one full \eqn{\delta=0} null
		#   distribution and reuses its exact per-permutation affine shifts throughout
		#   the CI search; other estimators retain the general refit-at-each-\eqn{\delta} path.
		#
		#   \strong{Survival responses.} The sharp null is an accelerated-failure-time
		#   (AFT) effect: for units treated under \eqn{w_b} the recorded time is multiplied
		#   by \eqn{e^\delta} — \emph{both} event times and censoring times — and the
		#   censoring indicator is carried over unchanged. Equivalently, the test is run on
		#   the residual times \eqn{\log y_i - \delta w_i} of every observation, censored
		#   or not. This is the residual construction underlying rank-based inference for
		#   the AFT model: Tsiatis (1990) shows that linear rank statistics computed on
		#   these residuals have mean zero at the true \eqn{\delta} under independent
		#   censoring, even though the residual censoring distribution then depends on
		#   treatment; Wei, Ying and Lin (1990) invert exactly this family of tests to
		#   obtain confidence intervals for AFT regression coefficients; Jin, Lin, Wei and
		#   Ying (2003) give the modern estimation and inference machinery for the same
		#   model. The alternative of rescaling only the event times and re-deriving the
		#   censoring indicator is not identifiable, because a unit's censoring time is
		#   unobserved whenever its event was. Two assumptions therefore apply: (i)
		#   independent censoring (\eqn{C \perp T \mid w}) for the asymptotic validity of
		#   the inverted test, and (ii) for the \emph{finite-sample exactness} of the
		#   permutation version specifically, that censoring times are on the same
		#   accelerated clock as event times (\eqn{C_i(1) = e^\delta C_i(0)}), which is
		#   plausible for health-driven dropout and does not hold for calendar-time
		#   administrative censoring; under administrative censoring the interval is
		#   asymptotically, not exactly, valid. Because \eqn{\delta} is a log time-ratio,
		#   this construction is coherent only for classes whose estimand is on that scale
		#   (the Weibull AFT, marginal Weibull, Weibull-frailty, and rank-regression
		#   classes); classes whose estimand is a log hazard ratio cannot invert an AFT
		#   shift without a parametric link between the two scales and refuse this method
		#   (the six classes in \code{EDI_LOG_HAZARD_RATIO_INFERENCE_CLASSES} — the Cox
		#   family — which also do not advertise the \code{randomization_ci} capability, so
		#   \code{InferenceSuite} never offers it for them; their randomization p-value and
		#   randomization-bootstrap CI are unaffected).
		#
		#   \strong{Estimand scale.} The shift scale must be the estimand's own scale. For
		#   proportion, count and ordinal responses the sharp null is a logit shift, a
		#   log (multiplicative) shift and an additive shift of the integer levels
		#   respectively, so a class whose estimate is a raw-scale mean difference or a
		#   rank effect (for example \code{InferenceAllSimpleAverageDiff} on a proportion
		#   or count, \code{InferencePropGCompMeanDiff}, \code{InferenceOrdinalRidit},
		#   \code{InferenceOrdinalJonckheereTerpstraTest}) refuses this method with an error
		#   instead of returning bounds on another scale; its randomization p-value and
		#   randomization-bootstrap CI remain available (a class with no randomization
		#   bootstrap, such as \code{InferenceRandCustom}, keeps only the p-value at
		#   \code{delta = 0}). The same refusal applies on
		#   survival responses to classes whose estimate is a raw-scale (time-unit) mean
		#   difference or Hodges-Lehmann shift, since the survival search inverts a
		#   log-time shift.
		#
		#   \strong{Monte Carlo error.} The reference distribution uses \code{r} random
		#   allocations, so the p-value at each candidate \eqn{\delta} and hence both
		#   endpoints carry Monte Carlo error (of order \code{1/sqrt(r)} in p-value
		#   units); repeated calls with fresh draws give slightly different endpoints, and
		#   an interval that looks inconsistent with the randomization p-value near the
		#   \code{alpha} boundary usually reflects this noise. Increase \code{r} to reduce
		#   it. No Monte Carlo standard error is returned with the interval. The interval
		#   is the set of \eqn{\delta} whose two-sided randomization p-value
		#   \eqn{\min(1, 2(1 + \min(b_{\ge}, b_{\le}))/(1 + B))}{min(1, 2 (1 + min(b_ge, b_le)) / (1 + B))}
		#   (the observed allocation counted as one draw; see
		#   \code{compute_rand_two_sided_pval()}) is at least \code{alpha}; because the
		#   smallest p-value is \eqn{2/(B + 1)}, \code{r} must satisfy
		#   \eqn{2/(r + 1) < \alpha} (\code{r >= 40} at \code{alpha = 0.05}) for the
		#   test to reject anywhere.
		#
		# @references Tsiatis, A. A. (1990). Estimating regression parameters using linear
		#   rank tests for censored data. \emph{The Annals of Statistics}, 18(1), 354-372,
		#   \doi{10.1214/aos/1176347504}. Wei, L. J., Ying, Z., and Lin, D. Y. (1990).
		#   Linear regression analysis of censored survival data based on rank tests.
		#   \emph{Biometrika}, 77(4), 845-851, \doi{10.1093/biomet/77.4.845}. Jin, Z., Lin,
		#   D. Y., Wei, L. J., and Ying, Z. (2003). Rank-based inference for the accelerated
		#   failure time model. \emph{Biometrika}, 90(2), 341-353,
		#   \doi{10.1093/biomet/90.2.341}.
		# @param alpha  				Significance level.
		# @param r  	Number of randomization vectors.
		# @param pval_epsilon  		Bisection tolerance.
		# @param show_progress  	Show progress.
		# @param type \code{NULL} (default: the class's own statistic) or \code{"score"}: the
		#   score-based randomization CI (v1.1.0-TODO-300), offered by the additive-shift
		#   classes with the score statistic (the continuous model classes; see the section
		#   "Score randomization statistic"). It inverts the score p-value of
		#   \eqn{H_\delta: y(1) = y(0) + \delta} on one set of \code{r} draws shared by every
		#   \eqn{\delta}: the least-squares classes in closed form, the others by a search
		#   with one null fit per \eqn{\delta}. \code{"Zhang"} is not usable here
		#   (randomization CIs are disabled for incidence responses); any other value is an error.
		#   Also \code{compute_ci(edi_randomization(statistic = "score"))}.
		# @param args_for_type Must be \code{NULL}.
		# @param ci_search_control Optional control list for randomization-CI search. Supported
		#   entries are \code{fallback}, \code{seed}, \code{max_radius_se_mult} (default 25),
		#   \code{max_radius_scale_mult} (default 6), \code{max_expansions} (default 7),
		#   \code{seed_boot_B}, Monte Carlo settings \code{mc_enable}, \code{mc_batch_size},
		#   \code{mc_min_draws}, and \code{mc_conf_level}, midpoint-cache settings
		#   \code{pval_cache_enable} and \code{pval_cache_resolution}, and model-fit
		#   reuse settings \code{fit_warm_start_enable} and
		#   \code{fit_reuse_factorizations}. Set \code{mc_enable = FALSE} to force
		#   full enumeration of all requested randomization draws.
		#   The search radius is \code{max(max_radius_se_mult * se_guess, max_radius_scale_mult * sd(y), 1)}.
		#   When the randomization p-value does not drop below \code{alpha} anywhere within
		#   the search radius (e.g. the test has low power or the design has few unique
		#   permutations), a \emph{conservative} CI bound is returned at the search boundary
		#   rather than \code{NA}. This guarantees a valid (though possibly wide) interval.
		#   Each such event emits a \code{message()} and increments the private field
		#   \code{rand_ci_conservative_count} for monitoring. \code{high_precision_confirm}
		#   (default \code{TRUE}) re-checks each converged bound with one full-enumeration
		#   (no early stopping) p-value evaluation and, only if that disagrees with the
		#   early-stopped bisection's conclusion, spends a short additional full-precision
		#   re-bisection to correct it -- a final high-precision confirmation pass that
		#   catches sequential-Monte-Carlo early-stopping noise the cheap bisection has no
		#   way to notice on its own.
		#   For left- or interval-censored survival data, each null shift moves the
		#   treated subjects' censoring bounds \code{y_L} and \code{y_R} as it moves
		#   exact times (multiplicatively on the default \code{"log"} scale; bounds of 0
		#   and \code{Inf} stay put).
		#   A randomization CI is refused for proportion responses that contain exact 0 or 1
		#   values when the sharp null is imposed on the logit scale (exact 0/1 cannot be
		#   shifted there); use a likelihood-based, asymptotic or bootstrap CI instead.
		# @param permutations Optional pre-generated assignment draws (at least \code{r}), used for
		#   every candidate \eqn{\delta} instead of the design's own draws.
		# @return Randomization CI. Bounds may be conservative (wider than necessary) when the
		#   p-value inversion cannot be completed within the search radius; see
		#   \code{ci_search_control} for details.
		compute_rand_confidence_interval_private = function(alpha = 0.05, r = 501, pval_epsilon = 0.005, show_progress = TRUE, type = NULL, args_for_type = NULL, ci_search_control = NULL, permutations = NULL){
			edi_estimate_type_gate(self, private, "randomization", "compute_rand_confidence_interval")
			# v1.1.0-TODO-300 (randomization_score_statistic_all_classes.md TODO-13): the score-based CI, shared by
			# every additive-shift class with the score hook (private compute_score_rand_confidence_interval()).
			if (identical(type, "score")) {
				if (!is.function(private$compute_score_rand_confidence_interval) || !is.function(private$rand_score_residuals))
					rand_score_refuse_not_offered(self)
				if (!is.null(args_for_type)) stop("args_for_type is not used with type = \"score\".", call. = FALSE)
				return(private$compute_score_rand_confidence_interval(alpha = alpha, r = r, pval_epsilon = pval_epsilon,
					show_progress = show_progress, permutations = permutations, ci_search_control = ci_search_control))
			}
			if (inherits(self, "InferenceRandCustom")) assertInt(r, lower = 10L)
			# Under general censoring the nonzero-delta nulls the inversion needs shift
			# y_L / y_R along with y (v1.0.6-TODO-95 follow-up, owner decision
			# 2026-11-18), so the CI is no longer refused there.
			if (inference_is_ordinal_model_coefficient_class(class(self)[1L])) {
				stop(structure(class = c("edi_unsupported_procedure_error", "edi_unsupported_procedure", "error", "condition"),
					list(call = NULL, procedure = "randomization_ci", reason = "ordinal_model_coefficient_randomization_ci_not_supported",
						inference_class = class(self)[1L],
						message = "Randomization confidence intervals are not implemented for ordinal model-coefficient estimands.")))
			}
			if (inference_is_log_hazard_ratio_class(class(self)[1L])) {
				# Owner ruling 2026-12-03: the classed unsupported-procedure error (message unchanged).
				stop(structure(class = c("edi_unsupported_procedure_error", "edi_unsupported_procedure", "error", "condition"),
					list(call = NULL, procedure = "randomization_ci", reason = "log_hazard_ratio_randomization_ci_scale_mismatch",
						inference_class = class(self)[1L], message = paste0(
					"Randomization confidence intervals are not supported for ", class(self)[1L],
					" because the estimator units (Log-Hazard Ratio) are inconsistent with the ",
					"randomization test's required transformed scale (Log-Time Ratio / AFT effect): ",
					"the search would be seeded and bracketed on the log-hazard-ratio axis while the ",
					"sharp null is imposed on the log-time axis, and the Cox model estimates no shape ",
					"parameter that could convert between them. The randomization p-value and the ",
					"randomization-bootstrap CI remain available."))))
			}
			private$assert_design_supports_randomization_draw("Randomization inference")
			if (should_run_asserts()) {
				assert_open_unit_interval(alpha)
				assertCount(r, positive = TRUE); assertNumeric(pval_epsilon, len = 1, lower = .Machine$double.xmin, upper = 1, any.missing = FALSE)
				assertFlag(show_progress); show_progress = isTRUE(show_progress) && self$num_cores == 1
			}
			# v1.0.7-TODO-284: checked here because the search turns an error in one of its p-values into NA.
			permutations = normalize_randomization_permutations(permutations, private$n, r)
			ci_search_control = private$normalize_randomization_ci_search_control(ci_search_control, r, pval_epsilon)
			ci_search_control$mc_stop_threshold = alpha
			private$check_randomization_ci_deadline(ci_search_control, "Randomization CI setup")
			dispatch_cores = private$effective_parallel_cores("rand_ci", self$num_cores)
			if (dispatch_cores != self$num_cores) {
				serial_inf = self$duplicate(verbose = private$verbose)
				serial_inf$num_cores = dispatch_cores
				return(serial_inf$.__enclos_env__$private$compute_rand_confidence_interval_private(
					alpha = alpha,
					r = r,
					pval_epsilon = pval_epsilon,
					show_progress = show_progress,
					type = type,
					args_for_type = args_for_type,
					ci_search_control = ci_search_control,
					permutations = permutations
				))
			}
			resp_type = private$des_obj_priv_int$response_type
			# Randomization CIs are temporarily disabled for every incidence
			# response (per user decision, 2026-08-27), including the Zhang
			# exact-combined dispatch below that previously handled the
			# common case: `zhang_ci_exact_combined()` computes ONE CI from
			# the raw 2x2 treatment/outcome contingency table, always on the
			# log-odds-ratio scale, with no transform back to the calling
			# class's own estimand -- so a mean-difference, raw-risk-ratio,
			# or probit-scale class got that same log-odds-ratio-scale CI
			# reported verbatim as if it were on its own scale (found
			# 2026-08-27: every incidence class sharing one design reported
			# the identical CI bounds regardless of estimand). The shared
			# Zhang p-value (tested at delta = 0, the sharp null) is
			# unaffected by this and stays scale-invariantly correct -- only
			# the CI reuse was wrong -- but this blocks both together since
			# blocking `compute_rand_confidence_interval()` here is the
			# actual mechanism available; `compute_rand_two_sided_pval()`'s
			# own Zhang dispatch is untouched.
			# See metadata/new_feature_plans/
			# v1_1_0/incidence_randomization_cis.md for the investigation and the
			# real per-estimand-scale fix, slated for v1.1.0.
			if (resp_type == "incidence") {
				stop(
					"Randomization confidence intervals are temporarily disabled for ",
					"incidence responses (2026-08-27): the Zhang exact-combined CI this ",
					"used to dispatch to is computed once on the log-odds-ratio scale from ",
					"the raw 2x2 contingency table and was being reported verbatim for ",
					"every incidence class regardless of its own estimand's scale, giving ",
					"wrong-scale bounds for anything other than a log-odds-ratio estimand.",
					call. = FALSE
				)
			}
			# v1.0.6-TODO-202: always enforced (an ignored `type` is a silent wrong answer).
			private$assert_no_incidence_only_randomization_args(resp_type, type, args_for_type)
			is_glm = inference_uses_model_scale_randomization_transform(self)
			# TODO-119: refuse when the shift scale is not the estimand's scale.
			scale_mismatch = inference_randomization_ci_scale_mismatch(class(self), resp_type, is_glm)
			if (!is.null(scale_mismatch)) {
				inference_stop_rand_ci_scale_mismatch(self, resp_type, scale_mismatch)
			}
			# TODO-119 / G6: exact 0/1 proportions cannot be shifted on the logit scale.
			if (inference_randomization_ci_exact_zero_one_refusal(resp_type, is_glm, private$y)) {
				inference_stop_rand_ci_exact_zero_one(class(self)[1L])
			}
			refusal = zero_augmented_randomization_ci_failure(self, private, alpha)
			if (!is.null(refusal)) return(refusal)
			temp_inf = if (resp_type %in% c("count", "proportion", "survival")) self$duplicate() else self
			transform_arg = "none"
			# v1.0.6-TODO-207: a class whose statistic is defined on raw survival times
			# (InferenceRandCustom) inverts its own p-value -- "log" shift of the raw
			# times -- rather than seeing log times under an additive shift. Only the
			# transform choice changes here; the TODO-119 scale check above still uses
			# the class's capability-based is_glm.
			if (resp_type == "survival" && !is_glm &&
					is.function(private$randomization_ci_shifts_raw_survival_times) &&
					isTRUE(private$randomization_ci_shifts_raw_survival_times())) {
				is_glm = TRUE
			}
			
			if (resp_type == "count"){
				validate_randomization_transform("log", private, allow_zero_counts = TRUE)
				transform_arg = if (is_glm) "log" else "already_transformed"
				if (!is_glm) temp_inf$.__enclos_env__$private$y = log1p(temp_inf$.__enclos_env__$private$y)
			} else if (resp_type == "proportion"){
				validate_randomization_transform("logit", private)
				transform_arg = if (is_glm) "logit" else "already_transformed"
				y_clamped = pmax(.Machine$double.eps, pmin(1 - .Machine$double.eps, temp_inf$.__enclos_env__$private$y))
				temp_inf$.__enclos_env__$private$y = if (is_glm) y_clamped else logit(y_clamped)
			} else if (resp_type == "survival"){
				validate_randomization_transform("log", private)
				transform_arg = if (is_glm) "log" else "already_transformed"
				if (!is_glm) temp_inf$.__enclos_env__$private$y = log(pmax(.Machine$double.eps, temp_inf$.__enclos_env__$private$y))
			}
			if (resp_type %in% c("count", "proportion", "survival")) temp_inf$.__enclos_env__$private$cached_values = list()
			old_mc_control = temp_inf$.__enclos_env__$private$randomization_mc_control
			temp_inf$.__enclos_env__$private$randomization_mc_control = ci_search_control
			on.exit({ temp_inf$.__enclos_env__$private$randomization_mc_control = old_mc_control }, add = TRUE)
			# Own the reusable randomization-worker cache for this whole CI
			# search (both bounds, every bisection step -- see
			# `compute_randomization_distr_via_reused_worker_states()`'s
			# `reuse_key` comment): the nested `compute_two_sided_pval_with_
			# sequential_mc()` calls this triggers (via `evaluate_pval()` ->
			# `compute_rand_two_sided_pval()`) each register as a nested
			# session via the depth counter and do not clear the cache
			# themselves, so the same duplicated worker survives across the
			# whole search instead of being rebuilt on every bisection step.
			temp_priv = temp_inf$.__enclos_env__$private
			temp_priv$begin_rand_worker_reuse_session()
			on.exit(temp_priv$end_rand_worker_reuse_session(), add = TRUE)
			precompute_permutations = isTRUE(temp_priv$supports_additive_delta_shift(transform_arg)) || !(
				is.finite(suppressWarnings(as.numeric(ci_search_control$timeout_deadline)[1L])) &&
				isTRUE(ci_search_control$mc_enable) &&
				as.integer(ci_search_control$mc_batch_size) < as.integer(r)
			)
			perms = if (!is.null(permutations)) permutations else if (precompute_permutations) temp_inf$.__enclos_env__$private$generate_permutations(r) else NULL
			private$check_randomization_ci_deadline(ci_search_control, "Randomization CI permutation setup")
			ci_pval_cache = if (isTRUE(ci_search_control$pval_cache_enable)) new.env(parent = emptyenv()) else NULL
			bounds = private$build_randomization_ci_search_bounds(temp_inf, r, alpha, transform_arg, perms, ci_search_control, ci_pval_cache)
			if (!all(is.finite(c(bounds$l, bounds$u)))) {
				fallback_ci = private$randomization_ci_fallback_at_level(temp_inf, bounds$fallback_source, alpha)
				fallback_mode = ci_search_control$fallback
				if (identical(fallback_mode, "error")) {
					# v1.1.0-TODO-299: classed, so edi_randomization(on_search_failure = "error") can be caught.
					stop(structure(class = c("edi_rand_ci_search_failed", "error", "condition"), list(call = NULL,
						message = "Randomization CI search failed to bracket the target p-value within the configured search radius.")))
				}
				if (identical(fallback_mode, "na") || length(fallback_ci) < 2L || !all(is.finite(fallback_ci[1:2]))) {
					edi_record_procedure_failure(self, private, "rand_ci_search_bounds_failed", "se")
					# v1.0.6-TODO-90: the per-delta p-value warnings are muffled during the search, so the CI warns once.
					edi_warn_procedure_na(self, private, procedure = "randomization confidence interval",
						reason = "rand_ci_search_bounds_failed", detail = rand_ci_na_detail())
					ci = edi_na_ci(alpha)
				} else {
					ci = sort(fallback_ci[1:2])
					edi_rand_ci_fallback_note(bounds$fallback_source, alpha, "rand_ci_search_bounds_failed")
				}
				if (length(ci) != 2L) ci = edi_na_ci(alpha)
				names(ci) = edi_ci_names(alpha)
				return(ci)
			}
			# Run the lower and upper bounds sequentially and reserve all available
			# cores for the inner p-value computations inside each bisection step.
			ci = c(
				temp_inf$.__enclos_env__$private$compute_ci_by_inverting_the_randomization_test_iteratively(
					r, bounds$l, bounds$est, alpha, pval_epsilon, transform_arg, TRUE, show_progress, perms, ci_search_control, ci_pval_cache
				),
				temp_inf$.__enclos_env__$private$compute_ci_by_inverting_the_randomization_test_iteratively(
					r, bounds$est, bounds$u, alpha, pval_epsilon, transform_arg, FALSE, show_progress, perms, ci_search_control, ci_pval_cache
				)
			)
			if (length(ci) != 2L || !all(is.finite(ci[1:2]))) {
				fallback_ci = private$randomization_ci_fallback_at_level(temp_inf, bounds$fallback_source, alpha)
				if (length(fallback_ci) >= 2L && all(is.finite(fallback_ci[1:2]))) {
					ci = sort(fallback_ci[1:2])
					edi_rand_ci_fallback_note(bounds$fallback_source, alpha, "rand_ci_bisection_failed")
				} else {
					edi_record_procedure_failure(self, private, "rand_ci_bisection_failed", "se")
					edi_warn_procedure_na(self, private, procedure = "randomization confidence interval",
						reason = "rand_ci_bisection_failed", detail = rand_ci_na_detail())
					ci = edi_na_ci(alpha)
				}
			}
			names(ci) = edi_ci_names(alpha)
			ci
		}
	)
)
inference_stop_rand_ci_scale_mismatch = function(inf, response_type, reason, pval_call = "compute_pval(procedure = edi_randomization())") {
	available = if (is.function(inf$.__enclos_env__$private$compute_rand_bootstrap_confidence_interval_private)) {
		"The randomization p-value and the randomization-bootstrap CI remain available."
	} else {
		paste0("The randomization p-value at delta = 0 (", pval_call, ") remains available.")
	}
	built_in_help = if (inherits(inf, "InferenceRandCustom")) {
		switch(response_type,
			count = " For a built-in count model, see ?InferenceCountPoisson.",
			proportion = " For a built-in proportion model, see ?InferencePropFractionalLogit.",
			"")
	} else ""
	edi_raise_unsupported_procedure_message(inf, "randomization_ci", "randomization_ci_not_supported", paste0(
		"Randomization confidence intervals are not supported for ", class(inf)[1L],
		" with ", response_type, " responses: ", reason, ". ", available, built_in_help
	))
}

# Refs: v1.1.0-TODO-299
#' The testing type "wald" as the call-scoped context of a worker object (the randomization CI's Wald seed
#' and fallback intervals). The class checks "wald" first (a Wald-only class too, whose
#' check_testing_type_private() accepts only "wald"), as the 1.0.x set_testing_type("wald") did. Returns the
#' restore function of edi_enter_asymp_call_context(), or NULL when nothing was set.
#' @keywords internal
#' @noRd
edi_with_wald_call_context = function(priv) {
	if (!edi_has_asymp_call_context(priv) && is.function(priv$check_testing_type_private)) priv$check_testing_type_private("wald")
	edi_enter_asymp_call_context(priv, testing_type = "wald")
}
