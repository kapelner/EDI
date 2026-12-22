# v1.1.0-TODO-299 (unified_procedure_api.md §4a, DECISION-v1.1.0-TODO-299k): the sharp-null shift
# scales, the one table both the unified verbs (the shift edi_randomization() / edi_rand_bootstrap() take
# from the call's estimand, DECISION-v1.1.0-TODO-299t (c): edi_estimand_rand_shift(),
# R/EDI/R/unified_api_estimand.R) and the 1.0.x transform_responses argument read.
# EDI_RAND_SHIFT_TRANSFORM maps each shift to the 1.0.x token that means exactly that model:
# "additive" is its own token, because 1.0.x "none" means "resolve by response type" on the p-values
# but "additive" on approximate_randomization_distribution_*() (the two meanings 299k ends).
EDI_RAND_SHIFT_TRANSFORM = c(additive = "additive", multiplicative = "log", logit = "logit")
# Legal 1.0.x transform_responses values: "none" (resolve by response type on the p-values, additive on
# the distributions) and the explicit tokens.
EDI_RAND_TRANSFORM_VALUES = c("none", unname(EDI_RAND_SHIFT_TRANSFORM))
# shift = "auto" (and 1.0.x "none" on the p-values and the CIs) by response type; any other response
# type is additive.
EDI_RAND_AUTO_SHIFT_BY_RESPONSE = c(proportion = "logit", count = "multiplicative", survival = "multiplicative")

#' The shift "auto" resolves to for a response type.
#' @keywords internal
#' @noRd
edi_rand_auto_shift = function(response_type) {
	s = EDI_RAND_AUTO_SHIFT_BY_RESPONSE[response_type]
	if (length(s) != 1L || is.na(s)) "additive" else unname(s)
}

#' The 1.0.x transform token the p-value / CI code resolves "none" to: "none" (additive) or "log" / "logit".
#' @keywords internal
#' @noRd
edi_rand_auto_transform = function(response_type) {
	s = edi_rand_auto_shift(response_type)
	if (identical(s, "additive")) "none" else unname(EDI_RAND_SHIFT_TRANSFORM[[s]])
}

# Refs: DECISION-v1.1.0-TODO-299ah
#' The transform 1.0.x transform_responses = "none" resolves to on this object: the running verb call's shift
#' (private$rand_call_shift), else the response type's.
#' @keywords internal
#' @noRd
edi_rand_call_auto_transform = function(private) {
	sh = private$rand_call_shift
	if (is.character(sh) && length(sh) == 1L && !is.na(sh)) {
		return(if (identical(sh, "additive")) "none" else unname(EDI_RAND_SHIFT_TRANSFORM[[sh]]))
	}
	edi_rand_auto_transform(private$des_obj_priv_int$response_type)
}

validate_randomization_transform = function(transform_responses, private, allow_zero_counts = FALSE){
	if (identical(transform_responses, private$cached_values$validated_randomization_transform) &&
			!is.null(transform_responses)) return(transform_responses)
	if (!is.character(transform_responses) || length(transform_responses) != 1L ||
			!transform_responses %in% EDI_RAND_TRANSFORM_VALUES) {
		stop("transform_responses must be one of ", paste0('"', EDI_RAND_TRANSFORM_VALUES, '"', collapse = ", "), ".", call. = FALSE)
	}
	# An explicit additive shift is the additive ("none") path below the p-value's resolution step.
	if (transform_responses %in% c("none", "additive")) return("none")

	y = private$y
	if (transform_responses == "log") {
		invalid = if (allow_zero_counts) y < 0 else y <= 0
		domain = if (allow_zero_counts) "non-negative count responses" else "strictly positive responses"
	} else {
		invalid = y < 0 | y > 1
		domain = "responses in [0, 1]"
	}
	bad_values = unique(y[which(invalid)])
	if (length(bad_values)) {
		stop('transform_responses = "', transform_responses, '" requires ', domain,
			". Offending response values: ", paste(utils::head(bad_values, 6L), collapse = ", "),
			if (length(bad_values) > 6L) ", ..." else "", ".", call. = FALSE)
	}
	transform_responses
}

# Nested distribution calls use the p-value method's already resolved transform.
# CI inversion also supplies an additive shift to its private, pre-transformed copy.
with_validated_randomization_transform = function(private, transform_responses, code){
	previous = private$cached_values$validated_randomization_transform
	private$cached_values$validated_randomization_transform = transform_responses
	on.exit(private$cached_values$validated_randomization_transform <- previous)
	force(code)
}

resolve_randomization_pval_transform = function(transform_responses, private){
	# An explicit "additive" is additive whatever the response type (it is not resolved).
	if (identical(transform_responses, "additive")) return(validate_randomization_transform(transform_responses, private))
	transform_responses = validate_randomization_transform(transform_responses, private)
	if (transform_responses != "none") return(transform_responses)

	response_type = private$des_obj_priv_int$response_type
	transform_responses = edi_rand_call_auto_transform(private)
	# The default count shift multiplies integer counts and preserves zeros.
	validate_randomization_transform(transform_responses, private, allow_zero_counts = response_type == "count")
}

# The NA a randomization p-value returns when the observed statistic is NA, explained
# (v1.0.7-TODO-235; DECISION-v1.0.7-TODO-234: every call that returns it warns, once
# per call, silent inside resampling). The reason is the fit's recorded one when the
# estimate is non-estimable, else "randomization_observed_statistic_unavailable". No
# second warning when this call already explained an NA (e.g. the fit's own warning).
rand_observed_statistic_na = function(self, private, nonestimable) {
	if (!edi_na_warning_raised_in_call(self)) {
		reason = if (nonestimable) private$cached_values$nonestimable_reason %||% "estimate_unavailable" else "randomization_observed_statistic_unavailable"
		edi_warn_procedure_na(self, private, procedure = "randomization p-value", reason = reason,
			detail = "The treatment estimate on the observed assignment is NA, so there is no statistic to compare with the null draws.")
	}
	NA_real_
}

compute_randomization_pval_from_draws = function(self, private, r, delta, transform_responses,
		show_progress, permutations, cache_key, zero_one_logit_clamp, alternative, cache_affine = TRUE) {
	private$ensure_resampling_distribution_cache("rand")
	t = edi_randomization_statistic(private)
	if (is.function(self$is_nonestimable) && isTRUE(self$is_nonestimable("estimate"))) return(rand_observed_statistic_na(self, private, TRUE))
	if (length(t) != 1 || !is.finite(t)) {
		if (isTRUE(private$harden)) edi_record_procedure_failure(self, private, "randomization_observed_statistic_unavailable", "estimate")
		return(rand_observed_statistic_na(self, private, FALSE))
	}
	mc_pval = private$compute_two_sided_pval_with_sequential_mc(
		t = t,
		r = r,
		delta = delta,
		transform_responses = transform_responses,
		show_progress = show_progress,
		permutations = permutations,
		cache_key = cache_key,
		zero_one_logit_clamp = zero_one_logit_clamp,
		alternative = alternative
	)
	if (!is.null(mc_pval)) return(mc_pval)
	t0s = private$get_randomization_distribution_prefix(
		r = r,
		delta = delta,
		transform_responses = transform_responses,
		show_progress = show_progress,
		permutations = permutations,
		cache_key = cache_key,
		zero_one_logit_clamp = zero_one_logit_clamp
	)
	if (cache_affine) {
		private$cache_additive_delta_shift_distribution(t0s, r, delta, transform_responses, permutations)
	}
	private$compute_two_sided_randomization_pval_from_t0s(t0s, t, alternative)
}

# Tail-count -> randomization p-value, n = number of finite reference draws.
# v1.2.0-TODO-207 (owner ruling 2026-11-23): the exact Monte Carlo rule that
# counts the observed statistic as one draw (Phipson and Smyth 2010):
# per tail (1 + b) / (1 + n). "two.sided" doubles the smaller tail and caps
# at 1, min(1, 2 * (1 + min(n_ge, n_le)) / (1 + n)), so its smallest value is
# 2 / (n + 1); "greater"/"less" are the single tails (smallest 1 / (n + 1)),
# for non-negative / one-tailed-by-construction statistics (TODO-113). The
# rule before 1.0.5 was b / n with a floor of 2 / n (1 / n one-sided), whose
# null size at n = 201 and alpha = 0.05 was about 5.9%.
# A plain function, not a private method, because
# compute_rand_two_sided_pval() is spliced into mixins whose contracts list
# the private methods they need.
rand_pval_from_tail_counts = function(n_ge, n_le, n, alternative = "two.sided"){
	switch(alternative,
		greater = min(1, (1 + n_ge) / (1 + n)),
		less = min(1, (1 + n_le) / (1 + n)),
		min(1, 2 * (1 + min(n_ge, n_le)) / (1 + n))
	)
}
# Same rule for a two-sided p-value from an absolute (symmetric) statistic:
# n_abs_ge = #{|T_m| >= |T_obs|} over n finite draws, p = (1 + n_abs_ge) / (1 + n),
# no doubling (v1.2.0-TODO-207). Smallest value 1 / (n + 1).
rand_pval_from_abs_count = function(n_abs_ge, n){
	min(1, (1 + n_abs_ge) / (1 + n))
}

# Tail counts of a randomization distribution, with draws tied to the observed
# statistic counted in BOTH tails. A draw is a tie when it is within
# EDI_TIE_REL_TOL * scale of t, where scale = max(|t|, max |t0s|) over the
# finite draws (cross_platform_reproducibility.md TODO-3).
# Why: a redraw that reproduces the observed allocation (or one with the same
# sufficient table) gives the observed statistic only up to rounding, and an
# exact >= / <= then counted it or not depending on the build's floating-point
# path: seeded 1-core and 2-core sessions disagreed by 2/r on Linux CI
# (TODO-112 test, bulk run 42638595069).
# Why the scale includes the draws, not just |t|: when t is 0 in exact
# arithmetic (a balanced discrete outcome), rounding leaves tied draws at
# +-1e-17, which a tolerance proportional to |t| alone (0) never caught
# (InferenceOrdinalRidit, n = 12: 127 of 248 exact ties fell below t = 0,
# p = 0.9935 instead of the enumerated 1). Rounding error in a draw is
# relative to the magnitude of the quantities it was computed from, which the
# distribution's own magnitude tracks; using max(1, |t|) instead would not be
# invariant to the response's units.
# Counting ties in both tails is the conservative convention and makes the
# p-value deterministic.
# v1.2.0-TODO-263 (owner ruling 2026-11-23, option (a)): the (1 + b) / (1 + B) rule counts
# the observed allocation once, so it must not also be one of the B reference draws.
#
# Replay. A fixed design draws its allocation with set.seed(design seed) followed by one
# draw, and randomization draws come from a seed-less duplicate under set.seed(draw seed).
# When the draw seed is the design seed (no inference seed, or the same value), the first
# reference draw is the realized allocation again (iBCRD and Bernoulli do this; Blocking,
# sequential and KK designs, whose redraws use another stream or generator, do not). Called
# right after set.seed(seed): if the first draw from that state is identical to the realized
# assignment vector, it is consumed, so every reference draw comes after it; otherwise the RNG
# is put back to set.seed(seed) and nothing changes. The decision depends only on the seed and
# the design's own generator, never on a random redraw happening to equal w, so a legitimate
# chance match later in the stream is kept. The RNG state is cached on the design per
# (seed, w), so expensive generators (optimal, rerandomization) peek once.
rand_skip_replayed_realized_draw = function(private, seed){
	design_seed = private$des_obj_priv_int$seed
	if (is.null(design_seed) || length(design_seed) != 1L ||
			!isTRUE(suppressWarnings(as.integer(design_seed) == as.integer(seed)))) return(invisible(FALSE))
	w = as.numeric(private$w)
	if (!length(w) || anyNA(w)) return(invisible(FALSE))
	key = paste0(as.integer(seed), "|", paste(w, collapse = ""))
	cache = private$des_obj_priv_int$rand_replay_skip_cache
	if (is.null(cache)) cache = list()
	hit = cache[[key]]
	if (!is.null(hit)) {
		if (!isFALSE(hit)) assign(".Random.seed", hit, envir = .GlobalEnv)
		return(invisible(!isFALSE(hit)))
	}
	d1 = tryCatch({
		d = private$des_obj$duplicate()
		as.numeric(d$draw_ws_according_to_design(1L)[, 1L])
	}, error = function(e) NULL)
	replay = !is.null(d1) && length(d1) == length(w) && all(d1 == w)
	if (replay) {
		cache[[key]] = get(".Random.seed", envir = .GlobalEnv, inherits = FALSE)
	} else {
		cache[[key]] = FALSE
		set.seed(seed)
	}
	private$des_obj_priv_int$rand_replay_skip_cache = cache
	invisible(replay)
}

# v1.2.0-TODO-263: a user-supplied full enumeration of the assignment space contains the
# realized allocation by construction; remove exactly one copy (matched by the assignment
# vector, not the statistic) so it is counted once, through the +1. The p-value is then
# b / N_W over all N_W allocations, the exact permutation p-value. Random draws are left alone:
# the +1 rule is exact for them as they are, even when one equals w by chance.
# An enumeration is recognised when permutations$enumeration is TRUE (any design; the realized
# w must be among the first r columns), or, when it is NULL, when the first r columns are
# pairwise distinct, all have the realized number treated, have no m_mat, and number
# choose(n, n_T): that is the whole complete-randomization support. enumeration = FALSE turns
# the check off. Returns list(permutations, r, dropped).
rand_drop_realized_from_enumeration = function(permutations, w, r){
	out = list(permutations = permutations, r = r, dropped = FALSE)
	if (is.null(permutations) || is.null(permutations$w_mat)) return(out)
	flag = permutations$enumeration
	if (isFALSE(flag)) return(out)
	W = permutations$w_mat
	r = as.integer(r)
	if (ncol(W) < r) return(out)
	w = as.numeric(w)
	if (nrow(W) != length(w)) return(out)
	# The O(1) tests come before anything that touches all n x r entries of W: a randomization CI
	# search calls this once per p-value evaluation, and for random draws (flag NULL) r is never
	# choose(n, n_T), so the column scans below were the CI's largest cost (v1.0.6-TODO-235).
	if (!isTRUE(flag) && (!is.null(permutations$m_mat) || !isTRUE(all.equal(r, choose(length(w), sum(w)))))) return(out)
	W = W[, seq_len(r), drop = FALSE]
	is_w = colSums(abs(W - w)) == 0
	if (!isTRUE(flag)) {
		n_T = sum(w)
		if (!any(is_w) || any(colSums(W) != n_T) || anyDuplicated(t(W)) > 0L) return(out)
	} else if (!any(is_w)) {
		stop("permutations$enumeration = TRUE, but the realized allocation is not among the first r = ", r,
			" columns of permutations$w_mat.", call. = FALSE)
	}
	j = which(is_w)[1L]
	keep = setdiff(seq_len(r), j)
	permutations$w_mat = W[, keep, drop = FALSE]
	if (!is.null(permutations$m_mat)) permutations$m_mat = permutations$m_mat[, keep, drop = FALSE]
	if (!is.null(permutations$draw_seeds)) permutations$draw_seeds = permutations$draw_seeds[keep]
	permutations$enumeration = FALSE
	list(permutations = permutations, r = r - 1L, dropped = TRUE)
}

# v1.1.0-TODO-300: the refusal of compute_rand_two_sided_pval(type = "score") on a class without the
# score hook (private rand_score_residuals()). Classed edi_unsupported_procedure error.
rand_score_refuse_not_offered = function(self) {
	edi_raise_unsupported_procedure(self, "randomization_test", "rand_score_statistic_not_offered",
		label = "the score randomization statistic (type = \"score\" / edi_randomization(statistic = \"score\"))",
		alternative = paste0("The classes that offer it: ", paste(edi_rand_score_statistic_classes(), collapse = ", "), "."))
}

# v1.1.0-TODO-300 (randomization_score_statistic_all_classes.md TODO-13): TRUE when the class's score hook takes
# `delta`, i.e. the class is an additive-shift class whose score statistic tests H_delta: y(1) = y(0) + delta for any
# delta (the null fit on the imputed control outcomes y - delta w) and so also inverts into a score CI.
rand_score_hook_takes_delta = function(private) {
	is.function(private$rand_score_residuals) && "delta" %in% names(formals(private$rand_score_residuals))
}

# v1.1.0-TODO-300 (randomization_score_statistic_all_classes.md TODO-13, survival / proportion / count parts;
# DECISION-v1.1.0-TODO-300f and its two amendments): the sharp null H_delta of a non-continuous score class is the
# response type's shift, the same one its default randomization CI inverts (shift_randomization_responses()):
# survival log time (treated times times exp(delta), event and censoring times alike, indicators unchanged; general
# censoring: the treated units' y_L / y_R rescaled the same way, randomization_null_censoring_bounds(w_new = 0)),
# proportion logit (logit y(1) = logit y(0) + delta), count rounded log (y(1) = round(y(0) exp(delta)), approximate:
# rounding, and zeros never move). The imputed control outcomes y0(delta) are w-free given the data, so one null fit
# on them serves every redraw. Returns list(y, y_L, y_R) (bounds NULL without general censoring).
rand_score_imputed_controls = function(private, delta) {
	delta = as.numeric(delta)
	rt = private$des_obj_priv_int$response_type
	w = as.numeric(private$w)
	tr = which(w == 1)
	y = private$y
	out = list(y = y, y_L = NULL, y_R = NULL)
	if (identical(delta, 0) || !length(tr)) return(out)
	if (identical(rt, "survival")) {
		out$y[tr] = y[tr] * exp(-delta)
		if (isTRUE(private$has_general_censoring)) {
			b = private$randomization_null_censoring_bounds(w_new = rep(0, length(w)), delta = delta,
				transform_responses = "log", response_type = "survival")
			out$y_L = b$y_L
			out$y_R = b$y_R
		}
	} else if (identical(rt, "count")) {
		y0 = round(as.numeric(y[tr]) * exp(-delta))
		if (is.integer(y)) y0 = as.integer(y0)
		out$y[tr] = y0
	} else if (identical(rt, "proportion")) {
		out$y[tr] = stats::plogis(stats::qlogis(as.numeric(y[tr])) - delta)
	} else {
		out$y = as.numeric(y) - delta * w
	}
	out
}

# The score hook of a class on the survival / proportion / count shift (plan TODO-13): at delta = 0 the cached null
# scores (count_rand_score_cached(), as before); at delta != 0 compute() runs with the object's response (and, under
# general censoring, its bounds) replaced by the imputed control outcomes y0(delta) for the duration of the call and
# restored after it, so every family helper that reads private$y fits its null model on y0 unchanged. Nothing computed
# at delta != 0 is cached (a CI search visits many deltas once each); the object's cache is restored as it was. Only
# the conditional estimand moves with delta: a two-part class's marginal estimand (and any other) has no shift null
# (DECISION-v1.1.0-TODO-300f: count-part estimand), so delta != 0 is refused there.
rand_score_at_delta = function(self, private, key, compute, delta = 0) {
	delta = as.numeric(delta)
	if (length(delta) != 1L || !is.finite(delta)) return(NULL)
	if (identical(delta, 0)) return(count_rand_score_cached(private, key, compute))
	estimand = edi_effective_estimand(private)
	if (!identical(estimand, "conditional")) {
		edi_raise_unsupported_procedure(self, "randomization_test", "rand_score_shift_requires_conditional_estimand",
			why = paste0("the score statistic's shifted sharp null (delta != 0) is defined for the conditional estimand only, not \"",
				estimand, "\""),
			label = "the score randomization statistic at delta != 0 (and its CI)",
			alternative = "Use the conditional estimand, or delta = 0.")
	}
	imp = rand_score_imputed_controls(private, delta)
	general = !is.null(imp$y_L)
	saved = list(y = private$y, cached_values = private$cached_values)
	if (general) {
		saved$y_L = private$y_L
		saved$y_R = private$y_R
	}
	on.exit({
		private$y = saved$y
		private$cached_values = saved$cached_values
		if (general) {
			private$y_L = saved$y_L
			private$y_R = saved$y_R
		}
	}, add = TRUE)
	private$y = imp$y
	if (general) {
		private$y_L = imp$y_L
		private$y_R = imp$y_R
	}
	private$cached_values = list()
	res = tryCatch(compute(), error = function(e) {
		if (inherits(e, "edi_unsupported_procedure")) stop(e)
		NULL
	})
	if (is.null(res) || length(res) != private$n || !all(is.finite(as.numeric(res)))) return(NULL)
	as.numeric(res)
}

# The CI's and the shifted p-value's refusals of the shift scale (plan TODO-13): a proportion with an exact 0 or 1
# response cannot be shifted on the logit scale (v1.0.5-TODO-119; the default randomization CI's classed refusal).
rand_score_check_shift_domain = function(self, private) {
	if (identical(private$des_obj_priv_int$response_type, "proportion") &&
			inference_randomization_ci_exact_zero_one_refusal("proportion", TRUE, private$y)) {
		inference_stop_rand_ci_exact_zero_one(class(self)[1L])
	}
	invisible(NULL)
}

# The proportion score CI's mean-difference map (DECISION-v1.1.0-TODO-300f amended): under the logit shift H_delta
# both potential outcomes of every unit are imputed from the observed y, y_i(0) = expit(logit y_i - delta w_i) and
# y_i(1) = expit(logit y_i + delta (1 - w_i)), and tau(delta) = mean(y(1) - y(0)) is strictly increasing in delta
# (each term is). delta = -Inf / Inf give the limits (treated units y_i - 0 / ..., control units 1 - y_i / ...).
rand_score_logit_shift_mean_difference = function(y, w, delta) {
	l = stats::qlogis(as.numeric(y))
	w = as.numeric(w)
	vapply(as.numeric(delta), function(d) {
		if (!is.finite(d)) {
			s = sign(d)
			y1 = ifelse(w == 1, stats::plogis(l), if (s > 0) 1 else 0)
			y0 = ifelse(w == 1, if (s > 0) 0 else 1, stats::plogis(l))
			return(mean(y1 - y0))
		}
		mean(stats::plogis(l + d * (1 - w)) - stats::plogis(l - d * w))
	}, numeric(1L))
}

# Plan TODO-13 (count part; DECISION-v1.1.0-TODO-300v (a), owner 2026-12-07): the classes whose score CI is the
# connected component of the acceptance set containing the start rather than its hull (DECISION-v1.1.0-TODO-300m item
# 3): the zero-inflated count classes, whose count-part estimand's score stops rejecting once the shift has turned the
# treated control counts into zeros (see rand_score_confidence_interval()).
EDI_RAND_SCORE_CI_CONNECTED_COMPONENT_CLASSES = c("InferenceCountZeroInflatedPoisson", "InferenceCountZeroInflatedNegBin")

# DECISION-v1.1.0-TODO-300v (owner 2026-12-07): the hurdle classes refuse the score CI. Under the rounded log shift
# their count-part score covered 0.917 at moderate means (300 reps, about 2.5 SE below 0.95) and its interval reached
# the search radius in about 260 of 300 zero-heavy runs. Their score p-value at delta = 0 is unaffected.
EDI_RAND_SCORE_CI_REFUSED_CLASSES = c("InferenceCountHurdlePoisson", "InferenceCountHurdleNegBin",
	"InferenceCountKKHurdlePoissonOneLik")

# Refs: v1.1.0-TODO-299 §4c
#' The score randomization CI's paths (a named vocabulary, not a literal choice list).
#' @keywords internal
#' @noRd
EDI_RAND_SCORE_CI_METHODS = c("auto", "closed_form", "search")

# v1.1.0-TODO-300 (randomization_score_statistic_all_classes.md TODO-13): the score-based randomization CI of an
# additive-shift class, {delta : p(delta) >= alpha} with p(delta) the score randomization p-value of H_delta
# (compute_score_rand_pval(delta = delta)) on ONE set of reference allocations shared by every delta (drawn once,
# or supplied; replay designs are refused: KK21 replay because its draws change with delta, DECISION-v1.0.7-TODO-229,
# and KK21stepwise replay, DECISION-v1.1.0-TODO-300e). Two-sided p-value convention as everywhere:
# min(1, 2 (1 + min(b_ge, b_le)) / (1 + B)), ties in both tails. Every delta uses all r draws: a delta costs one null
# fit plus a crossprod, so the sequential-MC early stop buys nothing here (DECISION-v1.1.0-TODO-300m).
# - Least squares (a class with private rand_score_delta_slope(): OLS, Lin, KK OLS): r(delta) = r0 - delta m is
#   linear in delta, so the acceptance set is solved exactly in C++ (rand_score_linear_ci_cpp(): a sweep of the
#   draws' crossing points); the hull of the set is reported, -Inf / Inf when it is unbounded.
# - Otherwise (robust and quantile regression, their KK versions): one null fit per delta through the hook; the
#   p-value is a step function of delta, not monotone in general, so the search starts at an accepted delta (the
#   estimate, else a coarse grid around it), expands outward by doubling (with a two-step look-ahead past the first
#   rejection, so an isolated rejected step does not end the interval early) and bisects the last accepted / first
#   rejected bracket to pval_epsilon * se_guess, reporting the rejected end (conservative, as the default CI does).
#   No crossing within the search radius gives the radius boundary with a message (as the default CI).
# method = "closed_form" / "search" force a path (tests: the two agree on least squares).
# Survival / proportion / count classes (plan TODO-13, DECISION-v1.1.0-TODO-300f): delta is the response type's shift
# (rand_score_imputed_controls()), the search runs on that scale (log time / logit / log1p spread), exact 0 / 1
# proportions refuse, and a proportion class whose estimate is the mean difference reports [tau(lo), tau(hi)]
# (rand_score_logit_shift_mean_difference()). Count intervals are approximate (rounded shift, a step-function p-value).
rand_score_confidence_interval = function(self, private, alpha = 0.05, r = 501, pval_epsilon = 0.005,
		permutations = NULL, ci_search_control = NULL, method = "auto") {
	if (!is.function(private$rand_score_residuals)) rand_score_refuse_not_offered(self)
	if (!rand_score_hook_takes_delta(private)) {
		edi_raise_unsupported_procedure(self, "randomization_ci", "rand_score_ci_requires_additive_shift",
			why = "its score statistic tests only delta = 0 (no sharp null at delta != 0 on its model's scale)",
			label = "the score randomization confidence interval (edi_randomization(statistic = \"score\"))",
			alternative = "Use the default randomization statistic's interval or another procedure.")
	}
	if (class(self)[1L] %in% EDI_RAND_SCORE_CI_REFUSED_CLASSES) {
		edi_raise_unsupported_procedure(self, "randomization_ci", "rand_score_ci_hurdle_not_supported",
			why = paste0("under the rounded log shift its count-part score interval undercovers and often runs to the ",
				# DECISION-v1.1.0-TODO-300v
				"search radius"),
			label = "the score randomization confidence interval (edi_randomization(statistic = \"score\"))",
			alternative = "Use the default randomization statistic's interval or another procedure.")
	}
	private$assert_design_supports_randomization_draw("Randomization inference")
	if (should_run_asserts()) {
		assert_open_unit_interval(alpha)
		assertCount(r, positive = TRUE)
		assertNumber(pval_epsilon, lower = .Machine$double.xmin, upper = 1)
		assertChoice(method, EDI_RAND_SCORE_CI_METHODS)
		assertList(ci_search_control, null.ok = TRUE)
	}
	# Plan TODO-13 (survival / proportion / count parts): delta is on the response type's shift scale
	# (rand_score_imputed_controls()); exact 0 / 1 proportions refuse (v1.0.5-TODO-119), as the default CI does.
	resp_type = private$des_obj_priv_int$response_type
	rand_score_check_shift_domain(self, private)
	ctrl = utils::modifyList(list(fallback = "fallback", max_radius_se_mult = 25, max_radius_scale_mult = 6),
		if (is.null(ci_search_control)) list() else ci_search_control)
	reasons = private$rand_score_reason_names()
	# A failed interval: NA with one warning, or the classed error edi_randomization(on_search_failure = "error")
	# asks for. There is no Wald fallback: the score interval never silently becomes another procedure.
	fail = function(reason, detail) {
		if (identical(ctrl$fallback, "error")) {
			stop(structure(class = c("edi_rand_ci_search_failed", "error", "condition"), list(call = NULL,
				message = paste0("Score randomization CI failed (", reason, "): ", detail))))
		}
		edi_record_procedure_failure(self, private, reason, "se")
		edi_warn_procedure_na(self, private, procedure = "randomization confidence interval (statistic = \"score\")",
			reason = reason, detail = detail)
		edi_na_ci(alpha)
	}
	refusal = zero_augmented_randomization_ci_failure(self, private, alpha)
	if (!is.null(refusal)) return(refusal)
	W = private$rand_score_draw_matrix(r, permutations, reasons, fixed_delta_only = TRUE, refusal_procedure = "randomization_ci")
	if (is.null(W)) return(edi_na_ci(alpha))
	# The randomization p-value's floor (compute_two_sided_randomization_pval_from_t0s(): at least 10 draws, the score
	# p-value returns NA below it). Without it a tiny r makes every delta accepted (the smallest attainable p-value is
	# above alpha) and the interval came back (-Inf, Inf) silently, ignoring on_search_failure.
	if (ncol(W) < 10L) {
		return(fail("randomization_too_few_finite_estimates", paste0("Only ", ncol(W),
			" null-distribution draws were requested; at least 10 are needed. Increase r.")))
	}
	n = private$n
	w = as.numeric(private$w)
	r0 = private$rand_score_residuals()
	if (is.null(r0) || length(r0) != n || !all(is.finite(r0))) return(fail(reasons$null_fit_unavailable, reasons$null_fit_detail))
	r0 = as.numeric(r0)
	edi_rand_draws_sink_record_ci(private, crossprod(W, r0))
	finish = function(ci) {
		ci = as.numeric(ci)
		names(ci) = edi_ci_names(alpha)
		ci
	}
	has_slope = is.function(private$rand_score_delta_slope)
	if (identical(method, "closed_form") && !has_slope)
		stop("method = \"closed_form\" needs scores linear in delta (the least-squares classes).", call. = FALSE)
	if (has_slope && !identical(method, "search")) {
		m = private$rand_score_delta_slope()
		if (is.null(m) || length(m) != n || !all(is.finite(m))) return(fail(reasons$null_fit_unavailable, reasons$null_fit_detail))
		res = rand_score_linear_ci_cpp(r0, as.numeric(m), w, W, alpha, EDI_TIE_REL_TOL)
		if (as.integer(res$n_components) < 1L)
			return(fail("rand_score_ci_no_accepted_delta", "The score randomization test rejects every delta (increase r)."))
		return(finish(c(res$lower, res$upper)))
	}
	pval_at = function(delta) {
		rd = if (identical(delta, 0)) r0 else private$rand_score_residuals(delta = delta)
		if (is.null(rd) || length(rd) != n || !all(is.finite(rd))) return(NA_real_)
		rd = as.numeric(rd)
		tails = rand_tail_counts(as.numeric(crossprod(W, rd)), sum(w * rd))
		rand_pval_from_tail_counts(tails[["ge"]], tails[["le"]], ncol(W), "two.sided")
	}
	accepted = function(p) is.finite(p) && p >= alpha
	# Plan TODO-13: the search runs on the shift scale. The class's estimate is on it for the survival (log time
	# ratio), count (log rate ratio) and logit-scale proportion classes; a proportion class whose estimate is the mean
	# difference (InferencePropGCompMeanDiff) starts from the difference of the arms' mean logits instead, and its
	# delta interval is mapped to the mean difference at the end (DECISION-v1.1.0-TODO-300f amended).
	tags = unlist(EDI_INFERENCE_ESTIMAND_TAGS[intersect(class(self), names(EDI_INFERENCE_ESTIMAND_TAGS))], use.names = FALSE)
	maps_to_mean_difference = identical(resp_type, "proportion") && "mean_difference" %in% tags
	y_shift_scale = as.numeric(private$y)
	if (identical(resp_type, "survival")) {
		y_shift_scale = c(y_shift_scale, if (isTRUE(private$has_general_censoring)) c(as.numeric(private$y_L), as.numeric(private$y_R)))
		y_shift_scale = log(y_shift_scale[is.finite(y_shift_scale) & y_shift_scale > 0])
	} else if (identical(resp_type, "count")) {
		y_shift_scale = log1p(pmax(0, y_shift_scale))
	} else if (identical(resp_type, "proportion")) {
		y_shift_scale = stats::qlogis(y_shift_scale)
	}
	if (maps_to_mean_difference) {
		l1 = y_shift_scale[w == 1]; l0 = y_shift_scale[w == 0]
		est = mean(l1) - mean(l0)
		se0 = sqrt(edi_var(l1) / length(l1) + edi_var(l0) / length(l0))
		seed_ci = est + c(-1, 1) * edi_rand_ci_seed_z(alpha) * se0
	} else {
		est = suppressWarnings(tryCatch(as.numeric(self$compute_estimate())[1L], error = function(e) NA_real_))
		seeds = if (is.function(private$get_randomization_ci_seed_candidates)) {
			tryCatch(suppressWarnings(private$get_randomization_ci_seed_candidates(self, alpha)), error = function(e) NULL)
		} else NULL
		seed_ci = if (!is.null(seeds) && all(is.finite(seeds$wald_ci))) seeds$wald_ci else if (!is.null(seeds)) seeds$asym_ci else c(NA_real_, NA_real_)
	}
	scale = edi_sd(y_shift_scale, na.rm = TRUE)
	if (!is.finite(scale) || scale <= 0) scale = 1
	if (!is.finite(est)) est = if (all(is.finite(seed_ci))) mean(seed_ci) else 0
	# the seed interval is at level 1 - edi_rand_ci_seed_alpha(alpha) (owner ruling 2026-12-12), hence its own quantile
	se_guess = if (all(is.finite(seed_ci))) max(abs(seed_ci - est)) / edi_rand_ci_seed_z(alpha) else NA_real_
	if (!is.finite(se_guess) || se_guess <= 0) se_guess = scale / sqrt(max(1, n))
	max_radius = max(ctrl$max_radius_se_mult * se_guess, ctrl$max_radius_scale_mult * scale, 1)
	tol = pval_epsilon * se_guess
	if (!accepted(pval_at(est))) {
		grid = est + se_guess * c(-0.5, 0.5, -1, 1, -2, 2, -4, 4, -8, 8)
		hit = NA_real_
		for (g in grid) if (accepted(pval_at(g))) { hit = g; break }
		if (!is.finite(hit))
			return(fail("rand_score_ci_no_accepted_delta", "No shift delta near the estimate has a score randomization p-value >= alpha."))
		est = hit
	}
	# DECISION-v1.1.0-TODO-300v (a): the zero-inflated count classes report the connected component of the acceptance set
	# that contains the start (fixed steps of se_guess outward, no look-ahead), not its hull: far out the rounded log shift
	# turns the treated control counts into zeros, which leave the count part, so their count-part score stops rejecting
	# and the hull would run to the search radius.
	connected = class(self)[1L] %in% EDI_RAND_SCORE_CI_CONNECTED_COMPONENT_CLASSES
	bound = function(s) {
		a = est
		step = se_guess
		b = NA_real_
		while (is.na(b)) {
			if (step >= max_radius) {
				message(sprintf("Score randomization CI %s bound is conservative: the p-value is still >= %.4g at the search radius %.4g.",
					if (s < 0) "lower" else "upper", alpha, max_radius))
				return(est + s * max_radius)
			}
			cand = est + s * step
			p_cand = pval_at(cand)
			if (accepted(p_cand)) {
				a = cand
				step = if (connected) step + se_guess else 2 * step
				next
			}
			# A null fit that fails at an isolated delta (NA; seen for the ZINB at a rounding step of y0) neither
			# accepts nor rejects: step past it.
			if (!is.finite(p_cand)) {
				step = if (connected) step + se_guess else 2 * step
				next
			}
			if (connected) {
				b = cand
				next
			}
			ahead = est + s * pmin(c(2, 4) * step, max_radius)
			hit = NA_real_
			for (x in ahead) if (accepted(pval_at(x))) hit = x
			if (is.finite(hit)) {
				a = hit
				step = 2 * abs(hit - est)
			} else b = cand
		}
		for (k in seq_len(200L)) {
			if (abs(b - a) <= tol) break
			mid = (a + b) / 2
			p_mid = pval_at(mid)
			# NA (failed null fit) counts as accepted here, so the reported end stays a delta the test rejected.
			if (accepted(p_mid) || !is.finite(p_mid)) a = mid else b = mid
		}
		b
	}
	ci_delta = c(bound(-1), bound(1))
	if (!maps_to_mean_difference) return(finish(ci_delta))
	# The mean-difference interval [tau(delta_lo), tau(delta_hi)] (tau strictly increasing); the logit-shift interval
	# it came from is kept as an attribute.
	ci = finish(rand_score_logit_shift_mean_difference(private$y, w, ci_delta))
	attr(ci, "rand_score_logit_shift_ci") = finish(ci_delta)
	ci
}

# v1.1.0-TODO-300: the concrete registered inference classes that offer the score randomization statistic (their
# R6 lineage has the private hook rand_score_residuals()). Read from the class registry, so the documentation
# list (rd_rand_score_statistic_section()) and the refusal message never need hand-editing.
edi_rand_score_statistic_classes = function() {
	ns = topenv(environment(edi_rand_score_statistic_classes))
	abstract = if (exists("EDI_INFERENCE_ABSTRACT_CLASS_NAMES", envir = ns)) get("EDI_INFERENCE_ABSTRACT_CLASS_NAMES", envir = ns) else character()
	has_hook = function(gen) {
		while (inherits(gen, "R6ClassGenerator")) {
			if (is.function(gen$private_methods[["rand_score_residuals"]])) return(TRUE)
			gen = gen$get_inherit()
		}
		FALSE
	}
	out = character()
	for (nm in sort(ls(EDI_INFERENCE_CLASS_REGISTRY))) {
		if (nm %in% abstract || startsWith(nm, "InferenceAbstract")) next
		gen = get0(nm, envir = ns, inherits = FALSE)
		if (inherits(gen, "R6ClassGenerator") && has_hook(gen)) out = c(out, nm)
	}
	out
}

# Refs: v1.1.0-TODO-300
#' Roxygen section listing the classes that offer the score randomization statistic
#'
#' Evaluated by roxygen on \code{InferenceRandCI}; generated from the class registry
#' (\code{edi_rand_score_statistic_classes()}), never hand-kept.
#' @return Character vector of roxygen lines (no leading \code{#'}).
#' @keywords internal
#' @noRd
rd_rand_score_statistic_section = function() {
	cls = edi_rand_score_statistic_classes()
	items = if (length(cls)) paste0("\\code{\\link[EDI:", cls, "]{", cls, "}}", collapse = ", ") else "none yet"
	c("@section Score randomization statistic:",
		paste0("\\code{compute_pval(procedure = edi_randomization(statistic = \"score\"))} ",
			"is offered by: ", items, ". Other classes refuse it with an \\code{edi_unsupported_procedure} error."),
		# Plan TODO-13: the score CI, from the same registry read (classes whose hook takes delta).
		"",
		paste0("The score-based randomization CI (\\code{compute_ci(procedure = edi_randomization(statistic = \"score\"))}) ",
			"is offered by the additive-shift ",
			"classes among them: ", rd_rand_score_ci_class_items(), "."),
		# DECISION-v1.0.7-TODO-229 (owner 2026-12-10, amending DECISION-v1.1.0-TODO-300e): replay designs.
		"",
		paste0("On a \\code{\\link[EDI:DesignSeqOneByOneKK21]{DesignSeqOneByOneKK21}} design that replays its draws ",
			"(\\code{condition_on_ws_for_rand_tests = FALSE}) the score p-value is exact at \\code{delta = 0} for every ",
			"class above: KK21's pairs depend on the responses, the covariates and the matching cutoff's own random draws, ",
			"never on the assignment, so the scores (built on the observed pairs) serve every replayed assignment and the ",
			"replays' own pairings are ignored. There the score p-value at \\code{delta != 0} and the score interval are ",
			"refused (reason \\code{rand_score_replay_requires_delta_zero}), because the replayed draws change with the null ",
			"delta. On \\code{\\link[EDI:DesignSeqOneByOneKK21stepwise]{DesignSeqOneByOneKK21stepwise}} replay designs the ",
			"score statistic is refused (its weights regress on the assignment, so its pairs depend on it)."))
}

# The registered classes whose score hook takes delta (the score CI), as Rd links.
rd_rand_score_ci_class_items = function() {
	ns = topenv(environment(rd_rand_score_ci_class_items))
	cls = Filter(function(nm) {
		gen = get0(nm, envir = ns, inherits = FALSE)
		while (inherits(gen, "R6ClassGenerator")) {
			f = gen$private_methods[["rand_score_residuals"]]
			if (is.function(f)) return("delta" %in% names(formals(f)))
			gen = gen$get_inherit()
		}
		FALSE
	}, edi_rand_score_statistic_classes())
	if (length(cls)) paste0("\\code{\\link[EDI:", cls, "]{", cls, "}}", collapse = ", ") else "none yet"
}

normalize_randomization_permutations = function(permutations, n, r){
	if (is.null(permutations)) return(NULL)
	if (is.matrix(permutations)) permutations = list(w_mat = permutations)
	check_assignments = function(w){
		if ((!is.numeric(w) && !is.logical(w)) || anyNA(w) || any(w != 0 & w != 1)) {
			stop("permutations must contain only 0/1 assignments without missing values.", call. = FALSE)
		}
	}
	if (is.list(permutations) && "w_mat" %in% names(permutations)) {
		w_mat = permutations[["w_mat"]]
		if (!is.matrix(w_mat)) stop("permutations$w_mat must be a matrix.", call. = FALSE)
		if (nrow(w_mat) != n) stop("permutations$w_mat must have ", n, " rows.", call. = FALSE)
		if (ncol(w_mat) < r) stop("permutations$w_mat must have at least r = ", r, " columns.", call. = FALSE)
		check_assignments(w_mat)
		m_mat = permutations[["m_mat"]]
		if (!is.null(m_mat) && (!is.matrix(m_mat) || !identical(dim(m_mat), dim(w_mat)))) {
			stop("permutations$m_mat must be a matrix with the same dimensions as permutations$w_mat.", call. = FALSE)
		}
		if (ncol(w_mat) > r) {
			indices = seq_len(r)
			permutations["w_mat"] = list(w_mat[, indices, drop = FALSE])
			if (!is.null(m_mat)) permutations["m_mat"] = list(m_mat[, indices, drop = FALSE])
			if (!is.null(permutations[["draw_seeds"]])) permutations["draw_seeds"] = list(permutations[["draw_seeds"]][indices])
		}
		return(permutations)
	}

	# Existing callers also pass a list of individual draws with w and optional m_vec.
	is_draw = function(draw) is.list(draw) && "w" %in% names(draw)
	if (!is.list(permutations) || !length(permutations) ||
			!all(vapply(permutations, is_draw, logical(1L)))) {
		stop("permutations must be an assignment matrix, a list with w_mat, or a list of draws with w.", call. = FALSE)
	}
	if (length(permutations) < r) stop("permutations must contain at least r = ", r, " draws.", call. = FALSE)
	for (draw in permutations) {
		w = draw[["w"]]
		if (!is.null(dim(w)) || length(w) != n) {
			stop("Each permutation w must be a vector with ", n, " assignments.", call. = FALSE)
		}
		check_assignments(w)
		if (!is.null(draw[["m_vec"]]) && length(draw[["m_vec"]]) != n) {
			stop("Each permutation m_vec must have ", n, " match IDs.", call. = FALSE)
		}
	}
	permutations[seq_len(r)]
}

rand_tie_tolerance = function(t0s, t){
	magnitudes = abs(t0s[is.finite(t0s)])
	# Take the lower empirical 99th percentile so even in a small set one
	# extreme refit cannot expand the tie window for the other draws. Keep the
	# original scale with only one or two draws, where there is no bulk to use.
	n = length(magnitudes)
	if (n <= 2L) return(EDI_TIE_REL_TOL * max(abs(t), magnitudes))
	rank = floor(0.99 * n)
	scale = max(abs(t), sort.int(magnitudes, partial = rank)[rank])
	EDI_TIE_REL_TOL * scale
}
rand_tail_counts = function(t0s, t){
	t0s = t0s[is.finite(t0s)]
	tol = rand_tie_tolerance(t0s, t)
	c(ge = sum(t0s >= t - tol), le = sum(t0s <= t + tol))
}

# v1.0.6-TODO-90: a randomization CI search evaluates the p-value once per delta, so the
# p-value's NA warning would repeat for every evaluation. The CI searches run their p-value
# calls through this, which drops only those p-value warnings (other warnings pass through);
# the CI then reports its own NA once.
EDI_RAND_PVAL_NA_PROCEDURES = c("randomization p-value", "randomization-bootstrap p-value")
edi_muffle_rand_pval_na_warnings = function(expr){
	withCallingHandlers(expr, edi_procedure_na_warning = function(w){
		if (isTRUE(w$procedure %in% EDI_RAND_PVAL_NA_PROCEDURES)) invokeRestart("muffleWarning")
	})
}

#' Randomization-based Inference
#'
#' Abstract class for randomization-based inference.
#'
#' Randomization p-values count the observed allocation as one of the \eqn{B} finite
#' reference draws, \eqn{(1 + b)/(1 + B)} per tail (two-sided: the smaller tail doubled,
#' capped at 1), so they are exact and never 0; the realized allocation is never also one of
#' the reference draws; see \code{compute_pval(procedure = edi_randomization())}.
#'
#' @template rand-mc-pvalue-references
#' @keywords internal
InferenceRand = R6::R6Class("InferenceRand",
	# Legacy-ladder parent only (component sources take direct methods): keeps
	# the ResamplingCore helpers that moved out of this source on every ladder
	# generator (v1.0.5 TODO-97).
	inherit = InferenceResamplingCore,
	lock_objects = FALSE,
	public = list(
		# Refs: DECISION-v1.0.6-TODO-303
		#' @description Whether \code{compute_pval(procedure = edi_randomization())} is usable for an
		#'   incidence response on this instance. Always \code{TRUE}: since
		#'   2026-12-03 an incidence response gets the
		#'   draw-based randomization p-value on every design that can redraw its
		#'   assignments, at \code{delta = 0} (the sharp null of no effect). A nonzero
		#'   \code{delta} is still refused, because a 0/1 response cannot be shifted.
		#'   Kept so \code{InferenceSuite} and user code that call it keep working.
		#' @return A single logical.
		supports_rand_pval_for_incidence = function(){
			# Zhang-eligible incidence designs (matched-pair or Bernoulli, no
			# custom randomization statistic -- `should_use_zhang_incidence_
			# randomization()`) always support a "rand" p-value via the Zhang
			# exact-combined-test dispatch inside `compute_rand_two_sided_
			# pval()` below, even though the plain permutation path that
			# follows genuinely can't handle incidence responses. Fixed
			# 2026-08-23 (per user request) alongside that dispatch itself --
			# `compute_rand_confidence_interval()` already had this same
			# Zhang escape hatch, but `compute_rand_two_sided_pval()` never
			# did, so a "rand" CI could come back for a row whose "rand"
			# p-value always came back `NA` even though it was actually
			# computable.
			# v1.0.6-TODO-64: a custom statistic supplied as C++
			# (compiled_cpp_stat_fn) counts as custom just like the R-function
			# form; only checking the R field refused the C++ form even at delta = 0.
			# DECISION-v1.0.6-TODO-303 (a), owner 2026-12-03, "open it on all designs": the incidence refusal
			# for designs that are not Bernoulli, matched or rerandomization (Factorial, Blocking, iBCRD,
			# cluster, ...) is lifted. It dated from the Zhang dispatch removed 2026-10-20; the draw-based
			# p-value is exact under the sharp null on any design that can redraw.
			TRUE
		}
		),
	private = c(InferenceExtSequentialMCPval$private, list(
		# @description Computes the randomization distribution of the treatment effect estimate under the sharp null.
		#
		# @param r  					Number of randomization vectors. Default 501.
		# @param delta  				The null difference. Default 0.
		# @param transform_responses  Type of transformation. Default "none".
		#   Allowed values: \code{"none"} (the default), \code{"log"} and \code{"logit"}.
		#   Here \code{"none"} is an additive shift for every response type (unlike
		#   \code{compute_rand_two_sided_pval()}, which first resolves \code{"none"} to
		#   \code{"logit"} for proportion and \code{"log"} for count and survival responses).
		#   \code{"log"} multiplies the treated responses by \eqn{e^\delta}{exp(delta)}
		#   (counts are then rounded); \code{"logit"} adds \eqn{\delta} on the logit scale
		#   (see \code{zero_one_logit_clamp}). An explicit \code{"log"} requires strictly
		#   positive responses and \code{"logit"} requires responses in \eqn{[0, 1]}.
		#   With \code{delta = 0} validation still runs and the responses are left as observed.
		# @param show_progress  		Show progress bar. Default TRUE.
		# @param permutations  		Pre-computed permutations. Default NULL.
		#   \code{NULL} (the default) draws them from the design. Otherwise a list with
		#   element \code{w_mat}, a numeric \eqn{n \times r}{n x r} matrix of 0/1 assignment
		#   vectors (one column per draw, rows in subject order, 1 = treatment) with at least
		#   \code{r} columns, and optionally \code{m_mat}, a matching \eqn{n \times r}{n x r}
		#   matrix of block/match ids per draw (\code{NULL} otherwise). A bare assignment
		#   matrix is equivalent to \code{list(w_mat = ...)}. The first \code{r} columns
		#   are used. Supply assignments from the design's randomization mechanism for a valid test.
		# @param debug  				If \code{TRUE}, return a list with the distribution values and
		#   per-iteration diagnostics including error messages, warning messages, counts of each,
		#   and summary proportions for iterations with errors, warnings, and illegal (non-finite)
		#   values. Runs serially. Default \code{FALSE}.
		# @return 	When \code{debug = FALSE} (default), a numeric vector of length \code{r}. When
		#   \code{debug = TRUE}, a list with: \code{values}, \code{errors} (list of character
		#   vectors, one per iteration), \code{warnings} (list of character vectors, one per
		#   iteration), \code{num_errors}, \code{num_warnings},
		#   \code{prop_iterations_with_errors}, \code{prop_iterations_with_warnings}, and
		#   \code{prop_illegal_values}.
		# @param zero_one_logit_clamp Clamping distance from the 0/1 boundaries used by the
		#   \code{"logit"} response transform: responses are clamped to
		#   \code{[zero_one_logit_clamp, 1 - zero_one_logit_clamp]} before taking the logit,
		#   so exact 0 and 1 values stay finite. Default \code{.Machine$double.eps}.
		approximate_randomization_distribution_beta_hat_T_private = function(r = 501, delta = 0, transform_responses = "none", show_progress = TRUE, permutations = NULL, debug = FALSE, zero_one_logit_clamp = .Machine$double.eps){
			edi_estimate_type_gate(self, private, "randomization", "approximate_randomization_distribution_beta_hat_T")
			transform_responses = validate_randomization_transform(transform_responses, private)
			# v1.0.6-TODO-131: restore the caller's operation (not NULL) so a nested call keeps an outer one.
			prev_resampling_operation = private$active_resampling_operation
			private$active_resampling_operation = "rand"
			on.exit(private$active_resampling_operation <- prev_resampling_operation, add = TRUE)
			# Third top-level owner of the reusable randomization-worker cache's
			# session lifetime (see `compute_randomization_distr_via_reused_worker_
			# states()`'s `reuse_key` comment, and `compute_two_sided_pval_with_
			# sequential_mc()`'s identical begin/end pair for the other two). This
			# is a public, directly-callable method -- without its own session
			# boundary, two back-to-back calls on the same instance with the same
			# seed/permutations (the exact "is this seed-deterministic" contract
			# every caller relies on) would silently reuse call 1's worker_state,
			# including its sequentially-progressed base_fit_warm_start, as call
			# 2's *starting* point instead of the original MLE -- reproducible
			# only for classes without a compute_fast_randomization_distr() fast
			# path (e.g. hurdle/zero-inflated count classes), since only those
			# reach compute_randomization_distr_via_reused_worker_states() at all.
			# The depth counter makes this safe to nest inside an already-active
			# session too (e.g. reached via get_randomization_distribution_
			# prefix() from compute_two_sided_pval_with_sequential_mc()).
			private$begin_rand_worker_reuse_session()
			on.exit(private$end_rand_worker_reuse_session(), add = TRUE)
			private$assert_design_supports_randomization_draw("Randomization inference")
			if (should_run_asserts()) {
				assertNumeric(delta, len = 1, finite = TRUE, any.missing = FALSE); assertCount(r, positive = TRUE); assertFlag(debug)
			}
			permutations = normalize_randomization_permutations(permutations, private$n, r)
			mc_control_for_perms = private$randomization_mc_control
			defer_permutation_generation_for_mc =
				is.null(permutations) &&
				private$sequential_mc_control_enabled(mc_control_for_perms) &&
				as.integer(mc_control_for_perms$mc_batch_size) < as.integer(r) &&
				!private$rand_draws_depend_on_delta()
			if (is.null(permutations) && !defer_permutation_generation_for_mc) permutations = private$generate_permutations(r)
			if (defer_permutation_generation_for_mc) {
				restore_draw_rng = private$seed_global_rng_for_draws()
				on.exit(restore_draw_rng(), add = TRUE)
			}
			setup = private$setup_randomization_template_and_shifts(delta, transform_responses, zero_one_logit_clamp)
			permutations = private$permutations_for_delta(permutations, delta, transform_responses, setup$y_delta, zero_one_logit_clamp)
			# A class's fast kernel computes its raw statistic, so it is skipped under a
			# non-raw estimate type (DECISION-v1.1.0-TODO-5a (a')).
			if (!isTRUE(debug) && !is.null(permutations) && !edi_estimate_type_is_active(private) &&
					private$has_private_method("compute_fast_randomization_distr")) {
				fast_distr = tryCatch(
					private$compute_fast_randomization_distr(setup$y_delta, permutations, delta, transform_responses, zero_one_logit_clamp),
					error = function(e) {
						if (is_edi_control_condition(e) || should_run_asserts()) stop(e)
						warning_key = "fast_randomization_path_warning_emitted"
						if (!isTRUE(private$cached_values[[warning_key]])) {
							warning(sprintf("%s fast randomization path failed; using the worker fallback: %s", class(self)[1], conditionMessage(e)), call. = FALSE)
							private$cached_values[[warning_key]] = TRUE
						}
						private$cached_values$fast_randomization_path_error = conditionMessage(e)
						NULL
					}
				)
				if (!is.null(fast_distr)) return(fast_distr)
				# If fast path threw, fall through to the standard reusable-worker path below.
			}
			if (!isTRUE(debug) && !is.null(permutations) &&
				isTRUE(private$use_reusable_bootstrap_worker())) {
				actual_rand_cores = private$effective_parallel_cores("rand_pval", self$num_cores)
				return(private$compute_randomization_distr_via_reused_worker_states(
					permutations = permutations,
					delta = delta,
					transform_responses = transform_responses,
					actual_rand_cores = actual_rand_cores,
					show_progress = show_progress,
					setup = setup,
					zero_one_logit_clamp = zero_one_logit_clamp
				))
			}
			use_perms = !is.null(permutations) && (!is.null(permutations$w_mat) || length(permutations) >= r)
			inf_template = self$duplicate()
			des_template = setup$get_template()$duplicate()
			# Warm up the design template cache if it uses covariates. The Design
			# owns both the capability check and cache mutation; inference does not
			# reach through its private environment (fix_design_hierarchy.md,
			# Source Invariant #11).
			if (!is.null(des_template)) {
				is_verbose = isTRUE(private$verbose)
				if (is_verbose) cat("Warming up design cache... ")
				tryCatch({
					did_warm = des_template$warm_all_subject_data_cache()
					if (is_verbose) cat(if (isTRUE(did_warm)) "done.\n" else "not needed.\n")
				}, error = function(e) {
					if (is_verbose) cat("failed.\n")
				})
			}
			if (!is.null(inf_template) && private$has_match_structure && private$object_has_private_method(inf_template, "compute_basic_match_data"))
				inf_template$.__enclos_env__$private$compute_basic_match_data()
			if (isTRUE(debug)) {
				debug_results = if (isTRUE(private$use_reusable_bootstrap_worker())){
					# Fast path: use reused workers
					worker_state = private$create_bootstrap_worker_state()
					cleanup_worker = private$cleanup_bootstrap_worker_state
					if (is.function(cleanup_worker)) on.exit(cleanup_worker(worker_state), add = TRUE)
					lapply(seq_len(r), function(idx){
						iter_warns = character(0)
						iter_result = withCallingHandlers(
							tryCatch({
								# Generate permuted weights
								perm_w = if (use_perms) {
									if (!is.null(permutations$w_mat)) {
										j = ((idx - 1L) %% ncol(permutations$w_mat)) + 1L
										permutations$w_mat[, j]
									} else {
										perm_data = permutations[[idx]]
										if (is.list(perm_data) && !is.null(perm_data$w)) perm_data$w else perm_data
									}
								} else {
									sample(private$w)
								}
								# Load into worker
								private$load_randomization_draw_into_worker(
									worker_state = worker_state,
									draw = perm_w,
									delta = delta,
									transform_responses = transform_responses,
									setup = setup,
									zero_one_logit_clamp = zero_one_logit_clamp
								)
								# Compute estimate
								list(val = private$compute_randomization_worker_estimate(worker_state))
							}, error = function(e) {
								if (is_edi_control_condition(e)) stop(e)
								list(val = NA_real_, error = conditionMessage(e))
							}),
							warning = function(w) { iter_warns <<- c(iter_warns, conditionMessage(w)); invokeRestart("muffleWarning") }
						)
						list(
							val = as.numeric(iter_result$val)[1L],
							errors = if (!is.null(iter_result$error)) iter_result$error else character(0),
							warnings = iter_warns
						)
					})
				} else {
					# Standard path: duplicate objects (slow)
					lapply(seq_len(r), function(idx) {
						iter_warns = character(0)
						iter_result = withCallingHandlers(
							tryCatch({
								worker_des = if (!is.null(des_template)) setup$get_template()$duplicate() else NULL
								worker_inf = if (!is.null(inf_template)) self$duplicate(verbose = FALSE, make_fork_cluster = FALSE) else NULL
								private$run_randomization_iteration(worker_des, worker_inf, if (use_perms) idx else NULL, permutations, delta, transform_responses, setup$y_delta, setup$base_template_y, setup$base_template_dead, debug = TRUE, zero_one_logit_clamp = zero_one_logit_clamp)
							}, error = function(e) {
								if (is_edi_control_condition(e)) stop(e)
								list(val = NA_real_, error = conditionMessage(e))
							}),
							warning = function(w) { iter_warns <<- c(iter_warns, conditionMessage(w)); invokeRestart("muffleWarning") }
						)
						list(
							val = as.numeric(iter_result$val)[1L],
							errors = if (!is.null(iter_result$error)) iter_result$error else character(0),
							warnings = iter_warns
						)
					})
				}
				debug_results = debug_results[!vapply(debug_results, is.null, logical(1))]
				if (length(debug_results) == 0L) {
					stop("All randomization iterations failed or returned invalid results. Check for worker crashes or out-of-memory issues.")
				}
				values = sapply(debug_results, `[[`, "val")
				errors_list = lapply(debug_results, `[[`, "errors")
				warnings_list = lapply(debug_results, `[[`, "warnings")
				num_errors_vec = lengths(errors_list)
				num_warnings_vec = lengths(warnings_list)
				return(list(
					values = values,
					errors = errors_list,
					warnings = warnings_list,
					num_errors = num_errors_vec,
					num_warnings = num_warnings_vec,
					prop_iterations_with_errors = mean(num_errors_vec > 0),
					prop_iterations_with_warnings = mean(num_warnings_vec > 0),
					prop_illegal_values = mean(!is.finite(values))
				))
			}
			actual_rand_cores = private$effective_parallel_cores("rand_pval", self$num_cores)
			if (actual_rand_cores > 1L) {
				do_warmup_iter = function() {
					w_des = if (!is.null(des_template)) des_template$duplicate() else NULL
					w_inf = if (!is.null(inf_template)) inf_template$duplicate(make_fork_cluster = FALSE) else NULL
					private$run_randomization_iteration(w_des, w_inf, if(use_perms) 1L else NULL, permutations, delta, transform_responses, setup$y_delta, setup$base_template_y, setup$base_template_dead, zero_one_logit_clamp = zero_one_logit_clamp)
				}
				# Run warmup TWICE and use the second timing. The first call often pays
				# cold-start penalties (C++ JIT, OS page-cache misses, R bytecode compilation)
				# that inflate the estimate 5–15× vs steady-state cost, causing the guard to
				# wrongly choose parallel for small r values like r = 19.
				system.time(do_warmup_iter())  # First call: discarded (cold-start overhead)
				t_rand_warmup = system.time(do_warmup_iter())[[3]]  # Second call: representative cost
				# Existing cluster: ~10ms round-trip overhead. No cluster yet: ~300ms lazy creation.
				fork_overhead_estimate = if (!is.null(get_global_fork_cluster())) 0.01 else 0.3
				if (t_rand_warmup * r < fork_overhead_estimate * actual_rand_cores * 2.0) {
					actual_rand_cores = 1L
				}
			}
			# v1.0.7-TODO-74: each draw returns list(val, error) so a draw that errored
			# (in a worker or not) is not lost as an anonymous NA; see the warning below.
			draw_results = private$par_lapply(1:r, function(idx) {
				suppressWarnings({
					worker_des = if (!is.null(des_template)) des_template$duplicate() else NULL
					worker_inf = if (!is.null(inf_template)) inf_template$duplicate(make_fork_cluster = FALSE) else NULL
					private$run_randomization_iteration(worker_des, worker_inf, if(use_perms) idx else NULL, permutations, delta, transform_responses, setup$y_delta, setup$base_template_y, setup$base_template_dead, debug = TRUE, zero_one_logit_clamp = zero_one_logit_clamp)
				})
			}, n_cores = actual_rand_cores, show_progress = show_progress,
			export_list = list(
				des_template = des_template,
				inf_template = inf_template,
				permutations = permutations,
				delta = delta,
				setup = setup,
				use_perms = use_perms,
				zero_one_logit_clamp = zero_one_logit_clamp
			))
			beta_hat_T_diff_ws = vapply(draw_results, function(res) {
				v = if (is.list(res)) res$val else res
				if (length(v) == 0L) NA_real_ else as.numeric(v)[1L]
			}, numeric(1))
			draw_errors = unlist(lapply(draw_results, function(res) if (is.list(res)) res$error else NULL), use.names = FALSE)
			# v1.0.7-TODO-74: when every draw failed and at least one raised an error,
			# say why instead of handing back a vector of NA (a fit() helper missing on
			# the workers once looked exactly like an unstable estimator).
			if (length(draw_errors) && r > 0L && !any(is.finite(beta_hat_T_diff_ws))) {
				warning(sprintf(
					"%s: all %d randomization draws failed; %d raised an error. First error: %s",
					class(self)[1], as.integer(r), length(draw_errors), draw_errors[1L]
				), call. = FALSE)
			}
			beta_hat_T_diff_ws
		},
		# @description Computes a randomization-based p-value.
		# @param r  	Number of randomization vectors.
		# @param delta  				Null difference.
		# @param transform_responses  Transformation.
		#   Allowed values: \code{"none"} (the default), \code{"log"} and \code{"logit"}.
		#   \code{"none"} resolves by response type: an additive shift for continuous
		#   responses, \code{"logit"} for proportion and \code{"log"} for count and survival.
		#   \code{"log"} multiplies the treated responses by \eqn{e^\delta}{exp(delta)}
		#   (counts are then rounded); \code{"logit"} adds \eqn{\delta} on the logit scale
		#   (see \code{zero_one_logit_clamp}). An explicit \code{"log"} requires strictly
		#   positive responses and \code{"logit"} requires responses in \eqn{[0, 1]}.
		#   With \code{delta = 0} validation still runs and the responses are left as observed.
		# @param na.rm 				Drop non-finite draws. Non-finite reference statistics
		#   (draws whose statistic is \code{NA}, \code{NaN} or infinite) are always dropped
		#   silently and the p-value is computed over the finite draws only;
		#   \code{na.rm = FALSE} does not change this (it must still be a flag). See
		#   Details for the minimum number of finite draws required.
		# @param show_progress  	Show progress.
		# @param permutations  	Pre-computed permutations.
		#   \code{NULL} (the default) draws them from the design. Otherwise a list with
		#   element \code{w_mat}, a numeric \eqn{n \times r}{n x r} matrix of 0/1 assignment
		#   vectors (one column per draw, rows in subject order, 1 = treatment) with at least
		#   \code{r} columns, and optionally \code{m_mat}, a matching \eqn{n \times r}{n x r}
		#   matrix of block/match ids per draw (\code{NULL} otherwise). A bare assignment
		#   matrix is equivalent to \code{list(w_mat = ...)}. The first \code{r} columns
		#   are used. Supply assignments from the design's randomization mechanism for a valid test. Random draws are used as they are. A full enumeration of
		#   the assignment space contains the realized allocation, which the rule below
		#   already counts once, so one column identical to the realized assignment is
		#   removed before counting (the p-value is then the exact enumeration p-value,
		#   \eqn{b/N_W} over all \eqn{N_W} allocations). That happens when the list has
		#   \code{enumeration = TRUE} (an error if the realized allocation is not among the
		#   first \code{r} columns), or, with \code{enumeration} absent, when the first
		#   \code{r} columns are pairwise distinct, all have the realized number of treated
		#   units, number \code{choose(n, n_T)} and \code{m_mat} is \code{NULL} (the whole
		#   complete-randomization support); \code{enumeration = FALSE} turns it off.
		# @param zero_one_logit_clamp Clamping distance from the 0/1 boundaries used by the
		#   \code{"logit"} response transform: responses are clamped to
		#   \code{[zero_one_logit_clamp, 1 - zero_one_logit_clamp]} before taking the logit,
		#   so exact 0 and 1 values stay finite. Default \code{.Machine$double.eps}.
		# @param alternative One of \code{"two.sided"} (default), \code{"greater"} or
		#   \code{"less"}. Let \eqn{B} be the number of finite reference statistics
		#   \eqn{T_0}, \eqn{b_{\ge}}{b_ge} the number with \eqn{T_0 \ge t} and
		#   \eqn{b_{\le}}{b_le} the number with \eqn{T_0 \le t}. The observed allocation
		#   counts as one draw, so each tail is \eqn{(1 + b)/(1 + B)}. The default
		#   doubles the smaller tail and caps at 1,
		#   \eqn{\min(1, 2(1 + \min(b_{\ge}, b_{\le}))/(1 + B))}{min(1, 2 (1 + min(b_ge, b_le)) / (1 + B))},
		#   which assumes a signed, roughly symmetric statistic; its smallest value is
		#   \eqn{2/(B + 1)}. For a non-negative, one-tailed-by-construction
		#   statistic (a squared difference, a chi-square or omnibus statistic, an
		#   absolute value) the doubled smaller tail is wrong -- it counts the
		#   uninformative lower tail as evidence -- so pass \code{"greater"}, which
		#   returns the upper-tail p-value \eqn{(1 + b_{\ge})/(1 + B)}{(1 + b_ge) / (1 + B)}
		#   (no doubling, smallest value \eqn{1/(B + 1)}); \code{"less"} returns
		#   \eqn{(1 + b_{\le})/(1 + B)}{(1 + b_le) / (1 + B)}. This is the exact Monte Carlo
		#   p-value of Phipson and Smyth (2010): with \eqn{B} independent draws from the
		#   design the test rejects a true sharp null with probability at most
		#   \eqn{\alpha}, and the p-value is never 0. (Before EDI 1.0.5 the rule was
		#   \eqn{b/B} with a floor of \eqn{2/B}, whose size was above \eqn{\alpha} by
		#   about \eqn{1/B}.) A tie with \eqn{t} (within a relative
		#   tolerance) counts in both tails. The realized allocation is never counted
		#   twice: when the draws come from the design's own seed (no inference seed, or the
		#   same value), the first draw of that stream, which a seeded fixed design makes
		#   equal to its realized allocation, is skipped, and a supplied full enumeration has
		#   its copy removed (see \code{permutations}). A later random draw
		#   that equals the realized allocation by chance is kept, as the rule requires.
		# @details For survival outcomes with left- or interval-censoring, a nonzero
		#   \code{delta} shifts the censoring bounds \code{y_L} and \code{y_R} of the
		#   treated exactly as it shifts exact times: multiplicatively by
		#   \eqn{e^{\delta}}{exp(delta)} under the default \code{"log"} transform, so
		#   bounds of 0 and \code{Inf} stay where they are.
		#
		#   The p-value always comes from randomization draws of the assignment vector
		#   \eqn{w} from the design, for every response type including incidence on
		#   matched-pair and Bernoulli designs. (Before EDI 1.0.5 such incidence designs
		#   instead returned the Zhang exact combined test, which does not use the draws
		#   and was markedly more conservative; it is still available explicitly through
		#   the \code{type = "Zhang"} argument of classes that offer it.) Non-finite
		#   reference statistics are dropped (for any \code{na.rm}) and \eqn{B} above is
		#   the number of finite ones. At least \eqn{\max(10, \lfloor r/10 \rfloor)}{max(10, floor(r/10))} finite
		#   reference statistics are required (10\% of the draws, and never fewer than
		#   10), otherwise \code{NA} is returned.
		#   A nonzero \code{delta} is not supported for incidence responses. \code{delta}
		#   is a shift of the responses, not a value of the estimand: \code{delta = 0} is the
		#   sharp null of no effect for every class, including ratio estimands (risk ratio
		#   1, log risk ratio 0).
		# @return 	Randomization p-value.
		compute_rand_two_sided_pval_private = function(r = 501, delta = 0, transform_responses = "none", na.rm = TRUE, show_progress = TRUE, permutations = NULL, zero_one_logit_clamp = .Machine$double.eps, alternative = "two.sided"){
			edi_estimate_type_gate(self, private, "randomization", "compute_rand_two_sided_pval")
			alternative = match.arg(alternative, EDI_UNIFIED_VERB_SCHEMA$alternative$values)
			if (inherits(self, "InferenceRandCustom")) assertInt(r, lower = 10L)
			# v1.0.6-TODO-42 / v1.0.6-TODO-64: nonzero delta is refused on incidence however the
			# statistic is supplied (built-in, custom R function or custom C++); the
			# R-function form used to be exempt.
			# Owner ruling 2026-12-03: refused through the registry (EDI_INFERENCE_NONZERO_DELTA_UNSUPPORTED).
			edi_stop_nonzero_delta_unsupported(self, "randomization_test", delta)
			private$assert_design_supports_randomization_draw("Randomization inference")
			if (should_run_asserts()) {
				# v1.0.6-TODO-58: the delta check downstream (in
				# approximate_randomization_distribution_beta_hat_T()) is skipped when the
				# null distribution comes from the cache, so an NA delta returned a p-value.
				assertNumeric(delta, len = 1, finite = TRUE, any.missing = FALSE)
				assertFlag(na.rm)
			}
			transform_responses = resolve_randomization_pval_transform(transform_responses, private)
			permutations = normalize_randomization_permutations(permutations, private$n, r)
			# v1.2.0-TODO-263: a supplied full enumeration holds the realized allocation; drop one copy.
			enum = rand_drop_realized_from_enumeration(permutations, private$w, r)
			permutations = enum$permutations; r = enum$r
			# The p-value always comes from the randomization draws (w vectors), including
			# for incidence responses on matched-pair and Bernoulli designs. A
			# Zhang exact-combined-test dispatch used to live here (added 2026-08-23);
			# it ignored the design draws and was far more conservative than the draw-based
			# test (200 KK21stepwise nulls: reject@0.05 1% vs 3%, median p 0.82 vs 0.58),
			# so it was removed 2026-10-20 (user decision). The Zhang test remains available
			# explicitly via `type = "Zhang"` (RandCI classes) and the exact-inference API.
			mc_control_for_perms = private$randomization_mc_control
			defer_permutation_generation_for_mc =
				is.null(permutations) &&
				private$sequential_mc_control_enabled(mc_control_for_perms) &&
				as.integer(mc_control_for_perms$mc_batch_size) < as.integer(r) &&
				!private$rand_draws_depend_on_delta()
			if (is.null(permutations) && !defer_permutation_generation_for_mc) permutations = private$generate_permutations(r)
			if (defer_permutation_generation_for_mc) {
				restore_draw_rng = private$seed_global_rng_for_draws()
				on.exit(restore_draw_rng(), add = TRUE)
			}
			permutation_signature = if (is.null(permutations)) NULL else private$stable_signature(permutations)
			cache_key = private$build_randomization_distribution_cache_key(
				r, delta, transform_responses, permutations,
				permutation_signature = permutation_signature
			)
			can_reuse_affine = private$supports_additive_delta_shift(transform_responses) &&
				!is.null(permutation_signature) &&
				identical(private$cached_values$t0s_rand_permutation_signature, permutation_signature) &&
				length(private$cached_values$t0s_rand) >= r &&
				length(private$cached_values$t0s_rand_slopes) >= r
			if (can_reuse_affine) {
				t0s = private$cached_values$t0s_rand[seq_len(r)] +
					as.numeric(delta) * private$cached_values$t0s_rand_slopes[seq_len(r)]
				if (isTRUE(private$verbose)) message("Reusing the cached affine randomization distribution.")
				t = edi_randomization_statistic(private)
				if (is.function(self$is_nonestimable) && isTRUE(self$is_nonestimable("estimate"))) return(rand_observed_statistic_na(self, private, TRUE))
				if (length(t) != 1 || !is.finite(t)) {
					if (isTRUE(private$harden)) edi_record_procedure_failure(self, private, "randomization_observed_statistic_unavailable", "estimate")
					return(rand_observed_statistic_na(self, private, FALSE))
				}
				# v1.0.6-TODO-78: same max(10, floor(r/10)) finite-draw minimum (and
				# the same recorded failure reason) as the uncached path; this path
				# used to return NA only when no draw was finite.
				return(private$compute_two_sided_randomization_pval_from_t0s(t0s, t, alternative))
			}
			compute_randomization_pval_from_draws(self, private, r, delta, transform_responses,
				show_progress, permutations, cache_key, zero_one_logit_clamp, alternative)
		},
		randomization_mc_control = NULL,
		# TRUE when the design's randomization draws replay the design on the responses
		# (KK21 / KK21stepwise with condition_on_ws_for_rand_tests = FALSE), so the draws
		# and their pairs differ for every nonzero delta (v1.0.7-TODO-226).
		rand_draws_depend_on_delta = function(){
			f = private$des_obj_priv_int$rand_draws_depend_on_response
			is.function(f) && isTRUE(f())
		},
		# Exact test of H0: tau = delta != 0 on a replay design: replay draw j (same seed as
		# at delta = 0) with each earlier subject's response set to the null response under
		# the replay's own assignments, y_delta + delta * w (on the transform's scale), so
		# the draw's assignments and pairs are those the design would have produced under
		# H0. Other designs, delta = 0 and draws without seeds pass through unchanged.
		permutations_for_delta = function(permutations, delta, transform_responses, y_delta, zero_one_logit_clamp = .Machine$double.eps){
			if (is.null(permutations) || isTRUE(delta == 0) || is.null(permutations$draw_seeds) ||
					!private$rand_draws_depend_on_delta()) return(permutations)
			if (isTRUE(private$has_general_censoring)) {
				stop("Randomization tests with a nonzero delta are not available under interval or left censoring ",
					"when the design replays its draws (condition_on_ws_for_rand_tests = FALSE).", call. = FALSE)
			}
			seeds = as.integer(permutations$draw_seeds)
			key = paste0("delta_replay|", formatC(as.numeric(delta), digits = 17, format = "fg", flag = "#"), "|",
				transform_responses, "|", private$stable_signature(list(seeds, as.numeric(y_delta))))
			cached = private$des_obj_priv_int$permutations_cache[[key]]
			if (!is.null(cached)) return(cached)
			# The shift is elementwise, so each subject's null response is y_delta if the
			# replay assigns it control and y_delta shifted by delta if treated.
			null_responses = list(
				control = as.numeric(y_delta),
				treated = as.numeric(private$shift_randomization_responses(y = y_delta, w = rep(1, length(y_delta)),
					delta = delta, transform_responses = transform_responses,
					response_type = private$des_obj_priv_int$response_type,
					inverse = FALSE, zero_one_logit_clamp = zero_one_logit_clamp))
			)
			des = private$des_obj$duplicate()
			w_mat = des$.__enclos_env__$private$replay_sequential_draws(draw_seeds = seeds, null_responses = null_responses)
			m_mat = attr(w_mat, "m_mat")
			attributes(w_mat) = list(dim = dim(w_mat))
			storage.mode(w_mat) = "numeric"
			storage.mode(m_mat) = "integer"
			out = list(w_mat = w_mat, m_mat = m_mat, draw_seeds = seeds)
			private$des_obj_priv_int$permutations_cache[[key]] = out
			out
		},
		supports_additive_delta_shift = function(transform_responses = "none"){
			# A corrected estimate need not be affine in delta (DECISION-v1.1.0-TODO-5a (a')).
			!edi_estimate_type_is_active(private) &&
			identical(transform_responses, "none") &&
				!private$should_use_zhang_incidence_randomization() &&
				!private$rand_draws_depend_on_delta() &&
				any(EDI_INFERENCE_ADDITIVE_DELTA_SHIFT_CLASSES %in% class(self))
		},
		compute_additive_delta_shift_slopes = function(permutations, t0s = NULL){
			if (is.null(permutations$w_mat)) return(NULL)
			w_mat = as.matrix(permutations$w_mat)
			if (nrow(w_mat) != private$n || ncol(w_mat) == 0L) return(NULL)
			class_names = class(self)
			if (any(c("InferenceAllSimpleMeanDiffPooledVar", "InferenceAllSimpleAverageDiff") %in% class_names)) {
				w_obs = as.numeric(private$w)
				n_t = colSums(w_mat == 1)
				n_c = colSums(w_mat == 0)
				valid = n_t > 0L & n_c > 0L
				c_b = rep(NA_real_, ncol(w_mat))
				if (any(valid)) {
					c_b[valid] = colSums(w_mat[, valid, drop = FALSE] * w_obs) / n_t[valid] -
						colSums((1 - w_mat[, valid, drop = FALSE]) * w_obs) / n_c[valid]
				}
				return(1 - c_b)
			}
			if ("InferenceContinOLS" %in% class_names) {
				# For OLS, c_b = 1 - g_b where g_b is the treatment
				# coefficient from w_obs ~ 1 + w_b + X.  Residualize all
				# permutation columns against the fixed [1, X] block once, then
				# recover every g_b with columnwise inner products.  The generic
				# QR-per-draw path did one small R QR for each permutation and could
				# cost as much as (or more than) the CI search this cache is meant to
				# eliminate.
				X_full = private$create_design_matrix()
				X_covars = if (ncol(X_full) > 2L) {
					as.matrix(X_full[, -(1:2), drop = FALSE])
				} else {
					matrix(numeric(0), nrow = nrow(w_mat), ncol = 0L)
				}
				Z = cbind(1, X_covars)
				storage.mode(Z) = "double"
				storage.mode(w_mat) = "double"
				# One native call factors Z once (R's qr() rank rule, dqrdc2 tol 1e-7)
				# and returns, per permutation column, <resid(w_b), resid(w_obs)>,
				# <resid(w_b), resid(w_b)>, n_t and ||w_b||^2, plus the largest
				# |diag(R)| over the rank kept columns.
				cp = edi_qr_resid_crossprods_cpp(Z, w_mat, as.numeric(private$w))
				denom = cp$denom
				numer = cp$numer
				n_t = cp$n_treated
				rank_scale = pmax(cp$largest_qr_diag, sqrt(cp$col_sq_norm))
				valid = n_t > 0L & n_t < nrow(w_mat) & is.finite(denom) &
					sqrt(pmax(0, denom)) > 1e-7 * rank_scale
				slopes = rep(NA_real_, ncol(w_mat))
				slopes[valid] = 1 - numer[valid] / denom[valid]
				return(slopes)
			}
			if ("InferenceContinKKOLSOneLik" %in% class_names) {
				if (length(t0s) != ncol(w_mat)) return(NULL)
				t1 = tryCatch(private$approximate_randomization_distribution_beta_hat_T_private(
					r = ncol(w_mat), delta = 1, transform_responses = "none",
					show_progress = FALSE, permutations = permutations
				), error = function(e) NULL)
				if (length(t1) != length(t0s)) return(NULL)
				return(as.numeric(t1) - as.numeric(t0s))
			}
			if (!private$has_private_method("compute_rand_bootstrap_ci_affine_coefs")) return(NULL)
			draws = lapply(seq_len(ncol(w_mat)), function(b){
				list(i_b = seq_len(private$n), w_b = as.numeric(w_mat[, b]))
			})
			affine = tryCatch(private$compute_rand_bootstrap_ci_affine_coefs(draws), error = function(e) NULL)
			if (is.null(affine) || length(affine$c) != ncol(w_mat)) return(NULL)
			as.numeric(affine$c)
		},
		cache_additive_delta_shift_distribution = function(t0s, r, delta, transform_responses, permutations){
			if (!identical(as.numeric(delta), 0) ||
				!private$supports_additive_delta_shift(transform_responses) ||
				is.null(permutations) || length(t0s) != as.integer(r)) return(invisible(FALSE))
			slopes = private$compute_additive_delta_shift_slopes(permutations, t0s)
			if (length(slopes) != as.integer(r)) return(invisible(FALSE))
			private$cached_values$t0s_rand = as.numeric(t0s)
			private$cached_values$t0s_rand_slopes = as.numeric(slopes)
			private$cached_values$t0s_rand_permutation_signature = private$stable_signature(permutations)
			invisible(TRUE)
		},
		is_bernoulli_design = function(){
			private$des_obj$is_a_bernoulli_capable()
		},
		should_use_zhang_incidence_randomization = function(){
			private$des_obj_priv_int$response_type == "incidence" &&
				is.null(private$custom_randomization_statistic_function) &&
				is.null(private[["compiled_cpp_stat_fn"]]) &&
				(private$is_bernoulli_design() || isTRUE(private$has_match_structure)) &&
				# The Zhang exact-combined-test dispatch this gates
				# (compute_rand_two_sided_pval()/compute_rand_confidence_
				# interval()) calls private$compute_exact_two_sided_pval_rand()/
				# normalize_exact_inference_args(), which only exist on classes
				# that also compose RandomizationCI (InferenceRandCI) -- a
				# RandomizationTest-only class (e.g. InferenceCustomRand) has
				# neither. Without this check, a bare custom-randomization class
				# fitted to a Bernoulli/matched incidence design would report
				# Zhang-eligible here and then crash with "attempt to apply
				# non-function" inside the dispatch. Found via
				# test-inference-migration-harness.R's custom-randomization
				# migration golden test (CI run 32907016215, 2026-08-26).
				private$has_private_method("compute_exact_two_sided_pval_rand")
		},
		should_use_design_randomization_for_incidence = function(){
			isTRUE(private$des_obj$randomization_family() == "rerandomization")
		},
		normalize_delta_for_cache = function(delta, resolution = NULL){
			if (!is.finite(delta)) return("NA")
			if (!is.null(resolution) && is.finite(resolution) && resolution > 0) {
				delta = round(as.numeric(delta) / resolution) * resolution
			}
			format(as.numeric(delta), scientific = TRUE, digits = 17)
		},
		# TRUE when the first registered class in this object's class chain
		# declares likelihood_concave = FALSE. NA (no likelihood, or an
		# unregistered user subclass) and TRUE both return FALSE.
		rand_likelihood_is_nonconcave = function() {
			for (cls in class(self)) {
				if (exists(cls, envir = EDI_INFERENCE_CLASS_REGISTRY, inherits = FALSE)) {
					return(isFALSE(get(cls, envir = EDI_INFERENCE_CLASS_REGISTRY, inherits = FALSE)$likelihood_concave))
				}
			}
			FALSE
		},
		compute_randomization_distr_via_reused_worker_states = function(permutations, delta, transform_responses, actual_rand_cores, show_progress, setup, zero_one_logit_clamp) {
			nsim = if (!is.null(permutations$w_mat)) ncol(permutations$w_mat) else length(permutations)
			if (!isTRUE(nsim > 0L)) return(numeric(0))
			deadline = suppressWarnings(as.numeric(getOption("EDI.ci_timeout_deadline", default = NA_real_))[1L])
			check_deadline = function(label = "Randomization reusable-worker draw") {
				guard_sec = suppressWarnings(as.numeric(getOption("EDI.ci_timeout_guard_sec", default = 0.5))[1L])
				if (!is.finite(guard_sec) || guard_sec < 0) guard_sec = 0
				if (is.finite(deadline) && proc.time()[["elapsed"]] >= deadline - guard_sec) {
					stop(paste0(label, " reached elapsed time limit"), call. = FALSE)
				}
				invisible(NULL)
			}
			get_perm_w = if (!is.null(permutations$w_mat) && !is.null(permutations$m_mat)) {
				# Draws that carry their own pairs (KK21stepwise replay) hand the loader
				# both, so each draw's statistic uses that draw's pairs.
				w_mat_local = permutations$w_mat
				m_mat_local = permutations$m_mat
				function(i) list(w = w_mat_local[, i], m_vec = m_mat_local[, i])
			} else if (!is.null(permutations$w_mat)) {
				w_mat_local = permutations$w_mat
				function(i) w_mat_local[, i]
			} else {
				function(i) {
					p = permutations[[i]]
					if (is.list(p) && !is.null(p$w)) p$w else p
				}
			}
			chunk_n = max(1L, min(as.integer(actual_rand_cores), nsim))
			chunk_id = ceiling(seq_len(nsim) / ceiling(nsim / chunk_n))
			chunks = split(seq_len(nsim), chunk_id)
			contract = private$get_resampling_draw_contract("rand")
			# Every permutation's fit starts from the worker's base warm start (the
			# full-data MLE); warm starts are never chained from one permutation to the
			# next. Chaining (previously done for concave likelihoods) made each null
			# fit's start, and so its converged iterate, depend on how the permutations
			# were split into num_cores chunks, so the seeded randomization distribution
			# changed with set_num_cores() (v1.0.6-TODO-25). For nonconcave likelihoods
			# it could also carry a wrong local optimum forward (2026-11-16, see
			# rand_likelihood_is_nonconcave() and v1.0.6-TODO-6).
			# Serial dispatch (chunk_n == 1L, the common case: num_cores = 1 is
			# InferenceSuite's default) is where `create_bootstrap_worker_state()`'s
			# `self$duplicate()` + design `duplicate()` becomes the dominant cost when
			# this whole function is re-invoked many times -- sequential-MC batches
			# (fixed delta) and CI-search bisection steps (varying delta) alike. The
			# key is delta-INDEPENDENT (transform_responses only, 2026-08-24 --
			# widened from also requiring an exact delta match): `load_randomization_
			# perm_into_worker()` unconditionally overwrites every replicate's y/w/
			# fit_warm_start/caches from `worker_state$base_fit_warm_start` (itself
			# always the ORIGINAL pre-loop snapshot, since `worker_state` is a plain
			# list -- copy-on-write, not a shared mutable environment -- so per-
			# replicate warm-start progression inside one call's own loop never
			# writes back into this cache), so reusing the container across
			# different delta values changes nothing about what any individual
			# replicate computes; only the (expensive) duplicated design/inference
			# containers are reused. Session lifetime (when to clear this so a
			# stale worker never leaks into an unrelated later computation) is
			# owned by whichever top-level entry point is active --
			# `compute_two_sided_pval_with_sequential_mc()` for a standalone p-value
			# call, `compute_rand_confidence_interval()` for a CI search (covering
			# every bisection step across both bounds) -- via a reentrancy depth
			# counter (`cached_values$rand_worker_reuse_depth`), since the CI-search
			# path calls the p-value path internally and must not have the inner
			# call's own exit handler clear the cache the outer search still needs.
			# The parallel path (chunk_n > 1L, each chunk needs its own independent
			# worker anyway) is untouched.
			reuse_key = if (chunk_n == 1L) transform_responses else NULL
			get_worker_state = function() {
				cached = private$cached_values$reusable_rand_worker
				if (!is.null(reuse_key) && !is.null(cached) && identical(cached$key, reuse_key)) {
					return(cached$state)
				}
				state = private$create_bootstrap_worker_state()
				if (!is.null(reuse_key)) {
					private$cached_values$reusable_rand_worker = list(key = reuse_key, state = state)
				}
				state
			}
			run_chunk = function(idxs) {
				worker_state = get_worker_state()
				load_draw = private[[contract$loader]]
				estimate_draw = private[[contract$estimator]]
				out = numeric(length(idxs))
				for (k in seq_along(idxs)) {
					check_deadline()
					perm_w = get_perm_w(idxs[k])
					out[k] = tryCatch({
						load_draw(
							worker_state,
							perm_w,
							delta = delta,
							transform_responses = transform_responses,
							setup = setup,
							zero_one_logit_clamp = zero_one_logit_clamp
						)
						as.numeric(estimate_draw(worker_state))[1L]
					}, error = function(e) {
						if (is_edi_control_condition(e)) stop(e)
						NA_real_
					})
				}
				check_deadline()
				out
			}
			if (actual_rand_cores <= 1L) return(as.numeric(run_chunk(seq_len(nsim))))
			as.numeric(unlist(private$par_lapply(
				chunks,
				run_chunk,
				n_cores = actual_rand_cores,
				budget = 1L,
				show_progress = show_progress
			), use.names = FALSE))
		},
		# Cache keys this class needs carried across reused-worker resampling draws
		# (on top of EDI_REUSED_WORKER_CACHE_KEEP_KEYS). Classes that compute a
		# structural, assignment-independent cache once per worker -- e.g. the
		# `reduce_design_matrix_once()` column selections -- override this to name
		# those keys; everything else is dropped between draws so each draw refits.
		reused_worker_preserved_cache_keys = function(){
			character()
		},
		build_fast_randomization_worker_cache = function(prev_cache = NULL, preserve_cache_keys = character()){
			if (is.null(prev_cache)) {
				return(list(rand_distr_cache = list()))
			}
			cache = reused_worker_cached_values_for_next_draw(prev_cache, preserve_cache_keys)
			cache$rand_distr_cache = list()
			cache
		},
		compute_fast_randomization_distr_via_reused_worker = function(y, permutations, delta, transform_responses, preserve_cache_keys = character(), zero_one_logit_clamp = .Machine$double.eps){
			if (is.null(permutations)) return(NULL)
			nsim = if (!is.null(permutations$w_mat)) ncol(permutations$w_mat) else length(permutations)
			if (!isTRUE(nsim > 0L)) return(numeric(0))
			get_perm_data = if (!is.null(permutations$w_mat)) {
				w_mat = permutations$w_mat
				m_mat = permutations$m_mat
				function(i) {
					list(
						w = w_mat[, i],
						m_vec = if (!is.null(m_mat)) m_mat[, i] else NULL
					)
				}
			} else {
				function(i) permutations[[i]]
			}
			actual_rand_cores = min(private$effective_parallel_cores("rand_pval", self$num_cores), nsim)
			chunk_n = max(1L, min(as.integer(actual_rand_cores), nsim))
			chunk_id = ceiling(seq_len(nsim) / ceiling(nsim / chunk_n))
			chunks = split(seq_len(nsim), chunk_id)
			run_chunk = function(idxs) {
				worker = self$duplicate(verbose = FALSE, make_fork_cluster = FALSE)
				worker$num_cores = 1L
				w_priv = worker$.__enclos_env__$private
				worker_des = if (!is.null(w_priv$des_obj)) w_priv$des_obj$duplicate(verbose = FALSE) else NULL
				if (!is.null(worker_des)) private$sync_randomization_worker_state(worker_des, worker)
				worker_des_priv = if (!is.null(worker_des)) worker_des$.__enclos_env__$private else NULL
				base_m = w_priv$m
				base_cache = w_priv$cached_values
				base_y = as.numeric(y)
				w_priv$y = base_y
				w_priv$y_temp = w_priv$y
				if (!is.null(worker_des_priv)) {
					worker_des_priv$y = w_priv$y
					if (!is.null(base_m)) worker_des_priv$m = base_m
					private$sync_randomization_worker_state(worker_des, worker)
				}
				out = numeric(length(idxs))
				for (k in seq_along(idxs)) {
					perm_data = get_perm_data(idxs[k])
					if (!is.null(worker_des_priv)) {
						worker_des_priv$w = as.integer(perm_data$w)
						worker_des_priv$m = if (!is.null(perm_data$m_vec)) perm_data$m_vec else base_m
						y_sim = private$shift_randomization_responses(
							y = base_y, w = perm_data$w, delta = delta,
							transform_responses = transform_responses,
							response_type = worker_des_priv$response_type,
							inverse = FALSE, zero_one_logit_clamp = zero_one_logit_clamp
						)
						worker_des_priv$y = y_sim
						private$sync_randomization_worker_state(worker_des, worker)
					} else {
						w_priv$w = as.integer(perm_data$w)
						w_priv$m = if (!is.null(perm_data$m_vec)) perm_data$m_vec else base_m
						y_sim = private$shift_randomization_responses(
							y = base_y, w = perm_data$w, delta = delta,
							transform_responses = transform_responses,
							response_type = w_priv$des_obj_priv_int$response_type,
							inverse = FALSE, zero_one_logit_clamp = zero_one_logit_clamp
						)
						w_priv$y = y_sim
					}
					w_priv$cached_values = private$build_fast_randomization_worker_cache(
						if (k == 1L) base_cache else w_priv$cached_values,
						preserve_cache_keys = preserve_cache_keys
					)
					est = tryCatch(
						edi_randomization_statistic(w_priv, estimate_only = TRUE),
						error = function(e) {
							if (is_edi_control_condition(e)) stop(e)
							NA_real_
						}
					)
					if (is.function(worker$is_nonestimable) &&
					    isTRUE(worker$is_nonestimable("estimate"))) {
						est = NA_real_
					}
					if (is.list(est) && "b" %in% names(est)) est = est$b[1]
					out[k] = as.numeric(est)[1]
				}
				out
			}
			as.numeric(unlist(private$par_lapply(
				chunks,
				run_chunk,
				n_cores = actual_rand_cores,
				budget = 1L,
				show_progress = FALSE,
				export_list = list(
					permutations = permutations,
					y = y,
					transform_responses = transform_responses,
					preserve_cache_keys = preserve_cache_keys
				)
			), use.names = FALSE))
		},
		compute_two_sided_randomization_pval_from_t0s = function(t0s, t, alternative = "two.sided", procedure = "randomization p-value"){
			# v1.1.0-TODO-299: the draws and statistic this p-value used, for the unified verbs' result
			# (no-op unless a unified verb call on this object is collecting them).
			edi_rand_draws_sink_record(private, t0s, t)
			na_t0s = !is.finite(t0s)
			nsim_adj = sum(!na_t0s)
			min_required = max(10L, as.integer(length(t0s) * 0.10))
			if (nsim_adj < min_required) {
				if (isTRUE(private$harden)) edi_record_procedure_failure(self, private, "randomization_too_few_finite_estimates", "estimate")
				# v1.0.6-TODO-90: warn instead of a silent NA. Silent inside resampling
				# (edi_warn_procedure_na()); the CI searches, which call this once per
				# delta, muffle it (edi_muffle_rand_pval_na_warnings()) and report their own failure.
				# v1.0.6-TODO-143: when r itself is below the floor, every draw can be finite and the
				# estimator is not at fault; say so rather than blaming the estimator.
				detail = if (length(t0s) < min_required) {
					paste0("Only ", length(t0s), " null-distribution draws were requested (", nsim_adj, " finite); ",
						"at least ", min_required, " finite draws are needed. Increase r.")
				} else {
					paste0("Only ", nsim_adj, " of ", length(t0s), " null-distribution draws gave a finite ",
						"statistic; at least ", min_required, " are needed. The estimator fails on many re-randomized ",
						"assignments of this data; try a more stable estimator or more draws.")
				}
				edi_warn_procedure_na(self, private, procedure = procedure,
					reason = "randomization_too_few_finite_estimates",
					detail = detail)
				return(NA_real_)
			}
			tails = rand_tail_counts(t0s, t)
			rand_pval_from_tail_counts(tails[["ge"]], tails[["le"]], nsim_adj, alternative)
		},
		compute_two_sided_randomization_pval_band = function(t0s, t, conf_level){
			valid = is.finite(t0s)
			n = sum(valid)
			if (n == 0L) return(c(NA_real_, NA_real_))
			tails = rand_tail_counts(t0s, t)
			x_ge = tails[["ge"]]
			x_le = tails[["le"]]
			binom_band = function(x){
				alpha_band = 1 - conf_level
				lower = if (x <= 0L) 0 else stats::qbeta(alpha_band / 2, x, n - x + 1)
				upper = if (x >= n) 1 else stats::qbeta(1 - alpha_band / 2, x + 1, n - x)
				c(lower, upper)
			}
			band_ge = binom_band(x_ge)
			band_le = binom_band(x_le)
			band = c(2 * min(band_ge[1], band_le[1]), 2 * min(band_ge[2], band_le[2]))
			pmin(1, pmax(0, band))
		},
		subset_permutations = function(permutations, indices){
			if (is.null(permutations)) return(NULL)
			if (!is.null(permutations$w_mat)) {
				list(
					w_mat = permutations$w_mat[, indices, drop = FALSE],
					m_mat = if (!is.null(permutations$m_mat)) permutations$m_mat[, indices, drop = FALSE] else NULL,
					draw_seeds = if (!is.null(permutations$draw_seeds)) permutations$draw_seeds[indices] else NULL
				)
			} else {
				permutations[indices]
			}
		},
		# draw_t0s: NULL (the class's own statistic, approximate_randomization_distribution_beta_hat_T()) or a
		# function(permutations) returning one statistic per draw of the given draws (v1.1.0-TODO-300: the
		# score statistic, a dot product per draw).
		get_randomization_distribution_prefix = function(r, delta, transform_responses, show_progress, permutations, cache_key, batch_size = NULL, zero_one_logit_clamp = .Machine$double.eps, keep_nonfinite_cache = FALSE, draw_t0s = NULL){
			private$ensure_resampling_distribution_cache("rand")
			cached = if (!is.null(cache_key)) private$get_cached_resampling_distribution("rand", cache_key) else NULL
			# v1.0.6-TODO-114: the sequential-MC loop resumes from its own earlier
			# batches, which can all be non-finite; dropping them here would redraw
			# the same first batch forever (fixed permutations) or silently discard it.
			if (!isTRUE(keep_nonfinite_cache) && length(cached) > 0L && !any(is.finite(cached))) {
				cached = NULL
				if (!is.null(cache_key)) private$set_cached_resampling_distribution("rand", cache_key, NULL)
			}
			have = length(cached)
			target = if (is.null(batch_size)) as.integer(r) else min(as.integer(r), have + as.integer(batch_size))
			if (have < target) {
				idx = seq.int(have + 1L, target)
				new_t0s = if (is.function(draw_t0s)) as.numeric(draw_t0s(private$subset_permutations(permutations, idx))) else with_validated_randomization_transform(private, transform_responses,
					private$approximate_randomization_distribution_beta_hat_T_private(
						r = length(idx),
						delta = delta,
						transform_responses = transform_responses,
						show_progress = isTRUE(show_progress) && target >= r && have == 0L,
						permutations = private$subset_permutations(permutations, idx),
						zero_one_logit_clamp = zero_one_logit_clamp
					)
				)
				cached = c(cached, new_t0s)
				if (!is.null(cache_key)) private$set_cached_resampling_distribution("rand", cache_key, cached)
			}
			cached[seq_len(target)]
		},
		# draw_t0s: as for get_randomization_distribution_prefix(); a supplied statistic also skips the
		# additive-delta-shift cache (which belongs to the class's own statistic).
		compute_two_sided_pval_with_sequential_mc = function(t, r, delta, transform_responses, show_progress, permutations, cache_key, zero_one_logit_clamp = .Machine$double.eps, alternative = "two.sided", draw_t0s = NULL){
			mc_control = private$randomization_mc_control
			if (!private$sequential_mc_control_enabled(mc_control)) return(NULL)
			# The early-stopping band is the two-sided one; single-tail p-values use the full r draws.
			if (!identical(alternative, "two.sided")) return(NULL)
			batch_size = min(as.integer(r), as.integer(mc_control$mc_batch_size))
			min_draws = min(as.integer(r), as.integer(mc_control$mc_min_draws))
			if (batch_size <= 0L || min_draws <= 0L || batch_size >= as.integer(r)) return(NULL)
			conf_level = mc_control$mc_conf_level
			threshold = mc_control$mc_stop_threshold
			# This is one of two top-level entry points that own the reusable
			# randomization-worker cache's lifetime (see `compute_randomization_
			# distr_via_reused_worker_states()`'s `reuse_key` comment) -- a
			# standalone p-value call. The other is `compute_rand_confidence_
			# interval()` (a CI search, which calls this function internally once
			# per bisection step and must keep the SAME cached worker alive across
			# all of them). The reentrancy depth counter lets either one "win":
			# whichever is outermost clears the cache on its own entry/exit; a
			# nested call here (inside an active CI search) just increments/
			# decrements without disturbing it.
			private$begin_rand_worker_reuse_session()
			on.exit(private$end_rand_worker_reuse_session(), add = TRUE)
			r_int = as.integer(r)
			first_batch = TRUE
			repeat {
				t0s = private$get_randomization_distribution_prefix(
					r = r,
					delta = delta,
					transform_responses = transform_responses,
					show_progress = FALSE,
					permutations = permutations,
					cache_key = cache_key,
					batch_size = batch_size,
					zero_one_logit_clamp = zero_one_logit_clamp,
					keep_nonfinite_cache = !first_batch,
					draw_t0s = draw_t0s
				)
				first_batch = FALSE
				if (length(t0s) >= r_int) {
					if (!is.function(draw_t0s)) private$cache_additive_delta_shift_distribution(
						t0s, r, delta, transform_responses, permutations
					)
					return(private$compute_two_sided_randomization_pval_from_t0s(t0s, t))
				}
				# v1.0.6-TODO-114: a prefix with too few finite draws is not a final
				# answer; draw the next batch (the full r draws may have enough). Check
				# the finite-draw minimum of compute_two_sided_randomization_pval_from_t0s()
				# here so a short prefix neither warns nor records a hardened failure.
				n_valid = sum(is.finite(t0s))
				if (n_valid < min_draws || n_valid < max(10L, as.integer(length(t0s) * 0.10))) next
				p_hat = private$compute_two_sided_randomization_pval_from_t0s(t0s, t)
				if (is.finite(p_hat) && private$sequential_mc_band_excludes_threshold(t0s, t, threshold, conf_level)) return(p_hat)
			}
		},
		# v1.1.0-TODO-300 (randomization_score_statistic_all_classes.md TODO-1, scope rules 1-3 and 6): the score
		# randomization statistic, shared by every class that offers it. A class supplies only the private hook
		# rand_score_residuals(): the per-unit scores r_i of its null fit (treatment effect 0) for the treatment
		# parameter, or NULL (or non-finite values) when the null fit fails. The statistic is T(w) = sum_i w_i r_i:
		# under the sharp null y does not change with w, so the one null fit serves every redraw and each redraw is
		# a dot product. This method owns the draws, the cache key ("type=score|" + the usual key, so the score
		# never shares draws with the default statistic), the sequential-MC early stop (DECISION-v1.1.0-TODO-268
		# (b): the same compute_two_sided_pval_with_sequential_mc() as every statistic, in batches), the tail
		# counts and `alternative`. Refusals: no hook (classed edi_unsupported_procedure error); delta != 0,
		# transformed responses and args_for_type (errors: the scores are taken at the null fit, and for nonlinear
		# coefficients there is no sharp null at delta != 0); and draws that carry their own pairings
		# (v1.1.0-TODO-296: NA with a classed edi_unsupported_procedure warning, checked before drawing; KK21stepwise replay
		# too; on KK21 replay the replays' pairings are ignored and only delta = 0 runs, DECISION-v1.0.7-TODO-229).
		# A class may rename the refusal / failure reasons through the private field rand_score_reasons (a list
		# with any of requires_fixed_pairs, null_fit_unavailable, null_fit_detail).
		compute_score_rand_pval = function(r = 501, delta = 0, transform_responses = "none", permutations = NULL, args_for_type = NULL, alternative = "two.sided"){
			if (!is.function(private$rand_score_residuals)) rand_score_refuse_not_offered(self)
			private$assert_design_supports_randomization_draw("Randomization inference")
			if (should_run_asserts()) {
				assertCount(r, positive = TRUE)
				assertChoice(alternative, EDI_UNIFIED_VERB_SCHEMA$alternative$values)
			}
			# Plan TODO-13: an additive-shift class (its hook takes `delta`) tests H_delta: y(1) = y(0) + delta, scoring
			# the null fit on the imputed control outcomes y - delta w (w-free, so one null fit serves every redraw).
			# Every other class keeps the delta = 0 refusal (no sharp null at delta != 0, DECISION-v1.1.0-TODO-267b).
			if (length(delta) != 1L || !is.finite(as.numeric(delta)))
				stop("delta must be one finite number.", call. = FALSE)
			delta = as.numeric(delta)
			if (!isTRUE(all.equal(delta, 0)) && !rand_score_hook_takes_delta(private))
				stop("compute_pval(procedure = edi_randomization(statistic = \"score\")) tests only delta = 0 (the score is taken at the null fit).", call. = FALSE)
			if (isTRUE(all.equal(delta, 0))) delta = 0
			if (!identical(transform_responses, "none"))
				stop("compute_pval(procedure = edi_randomization(statistic = \"score\")) requires transform_responses = \"none\".", call. = FALSE)
			if (!is.null(args_for_type))
				stop("args_for_type is not used with type = \"score\".", call. = FALSE)
			# Plan TODO-13: delta is on the response type's shift scale (survival log time, proportion logit, count
			# rounded log; rand_score_imputed_controls()); a proportion with exact 0 / 1 cannot be shifted.
			if (!identical(delta, 0)) rand_score_check_shift_domain(self, private)
			reasons = private$rand_score_reason_names()
			w_mat = private$rand_score_draw_matrix(r, permutations, reasons, fixed_delta_only = !identical(delta, 0))
			if (is.null(w_mat)) return(NA_real_)
			permutations = list(w_mat = w_mat)
			r = ncol(w_mat)
			private$ensure_resampling_distribution_cache("rand")
			cache_key = paste0("type=score|", private$build_randomization_distribution_cache_key(r, delta, "none", permutations))
			res = if (identical(delta, 0)) private$rand_score_residuals() else private$rand_score_residuals(delta = delta)
			if (is.null(res) || NROW(res) != private$n || !all(is.finite(res))) {
				if (isTRUE(private$harden)) edi_record_procedure_failure(self, private, reasons$null_fit_unavailable, "estimate")
				edi_warn_procedure_na(self, private, procedure = "randomization p-value (type = \"score\")",
					reason = reasons$null_fit_unavailable, detail = reasons$null_fit_detail)
				return(NA_real_)
			}
			if (is.matrix(res) && isTRUE(attr(res, "rand_score_quadratic"))) {
				# Plan TODO-6 (DECISION-v1.1.0-TODO-300g (d)): a hook may return an n x q matrix R for the maximum
				# standardized score over a direction vector, T(w) = ||R' w||^2 (InferenceOrdinalStereotypeLogitRegr when
				# its null fit does not determine phi). T is non-negative and large means evidence, so the p-value is its
				# upper tail; a one-sided alternative has no meaning for it and is refused.
				if (!identical(alternative, "two.sided"))
					edi_raise_unsupported_procedure(self, "randomization_test", "rand_score_quadratic_requires_two_sided",
						why = "the score statistic here is a maximum over directions (a quadratic form), which has no sign",
						label = "a one-sided score randomization p-value",
						alternative = "Use alternative = \"two.sided\".")
				R = res
				storage.mode(R) = "double"
				t = sum(crossprod(R, as.numeric(private$w))^2)
				draw_t0s = function(p) colSums(crossprod(R, p$w_mat)^2)
				alternative = "greater"
				cache_key = paste0("quadratic|", cache_key)
			} else {
				res = as.numeric(res)
				t = sum(as.numeric(private$w) * res)
				draw_t0s = function(p) as.numeric(crossprod(p$w_mat, res))
			}
			mc_pval = private$compute_two_sided_pval_with_sequential_mc(t = t, r = r, delta = delta, transform_responses = "none",
				show_progress = FALSE, permutations = permutations, cache_key = cache_key, alternative = alternative,
				draw_t0s = draw_t0s)
			if (!is.null(mc_pval)) return(mc_pval)
			t0s = private$get_randomization_distribution_prefix(r = r, delta = delta, transform_responses = "none",
				show_progress = FALSE, permutations = permutations, cache_key = cache_key, draw_t0s = draw_t0s)
			private$compute_two_sided_randomization_pval_from_t0s(t0s, t, alternative)
		},
		# The score statistic's refusal / failure reasons (a class may rename them via rand_score_reasons).
		rand_score_reason_names = function(){
			reasons = list(requires_fixed_pairs = "rand_score_requires_fixed_pairs",
				null_fit_unavailable = "rand_score_null_fit_unavailable",
				null_fit_detail = "The model fit with the treatment effect fixed at 0 failed, so there are no scores.")
			if (is.list(private$rand_score_reasons)) reasons = utils::modifyList(reasons, private$rand_score_reasons)
			reasons
		},
		# The score statistic's reference allocations as an n x B matrix (supplied or drawn; the score p-value and the
		# score CI share them, plan TODO-13: one set of draws for every delta), or NULL after the replayed-pairing
		# refusal has been signalled.
		rand_score_draw_matrix = function(r, permutations, reasons, fixed_delta_only = FALSE, refusal_procedure = "randomization_test"){
			# An unnamed list of assignment vectors is accepted too (as the KK CLMM version did).
			if (is.list(permutations) && length(permutations) && is.null(names(permutations)) &&
					all(vapply(permutations, function(x) is.atomic(x) && is.null(dim(x)), logical(1L)))) {
				permutations = lapply(permutations, function(w) list(w = w))
			}
			# v1.1.0-TODO-296 (moved here from the KK CLMM classes): the scores come from the observed design
			# structure (e.g. its pairing), so the statistic is a fixed function of w only while that structure does
			# not depend on the realized assignment. Supplied draws that carry their own pairings (m_mat, or draws with
			# m_vec) and designs that replay their draws (KK21 / KK21stepwise with condition_on_ws_for_rand_tests =
			# FALSE) form other pairs per draw.
			# DECISION-v1.0.7-TODO-229 (owner 2026-12-10, revising DECISION-v1.1.0-TODO-300e): KK21's pairs depend on
			# the responses, the covariates and the matching cutoff's own random draws, never on w (v1.0.7-TODO-229:
			# with the cutoff made deterministic every replay reproduces the observed pairs; the cutoff consumes one
			# uniform per call and each reservoir coin one, so the coin values never move the cutoff draws). So the
			# observed pairs, and every score built from them, are independent of the realized assignment, and the
			# replayed draws are draws from the design's own assignment distribution: T(w) = sum w_i r_i with r from
			# the observed structure is exact on KK21 replay for every class. The replays' own pairings are ignored.
			# KK21stepwise still refuses: its weights regress on w, so its pairs depend on the assignment.
			# Replay draws change with delta (the matching reads the null responses), so on KK21 replay the score is
			# offered at delta = 0 only; its p-value at delta != 0 and its CI refuse (fixed_delta_only = TRUE asks).
			refuse_replayed_pairs = function() {
				private$signal_unsupported_procedure(reasons$requires_fixed_pairs)
				NULL
			}
			pairs_w_free = inherits(private$des_obj, "DesignSeqOneByOneKK21") &&
				!inherits(private$des_obj, "DesignSeqOneByOneKK21stepwise")
			replays = private$rand_draws_depend_on_delta
			replay_design = is.function(replays) && isTRUE(replays())
			if (replay_design && !pairs_w_free) return(refuse_replayed_pairs())
			if (replay_design && isTRUE(fixed_delta_only)) {
				edi_raise_unsupported_procedure(self, refusal_procedure, "rand_score_replay_requires_delta_zero",
					why = paste0("its replayed draws change with the null delta (the matching reads the null responses), ",
						# DECISION-v1.0.7-TODO-229
						"so one set of draws cannot serve every delta"),
					label = "the score randomization statistic at delta != 0 or its interval on a KK21 replay design",
					alternative = "Use delta = 0, the default randomization statistic, or condition_on_ws_for_rand_tests = TRUE.")
			}
			permutations = normalize_randomization_permutations(permutations, private$n, r)
			carries_pairs = function(p) !is.null(p) && (!is.null(p[["m_mat"]]) ||
				(is.null(names(p)) && any(vapply(p, function(d) is.list(d) && !is.null(d[["m_vec"]]), logical(1L)))))
			if (carries_pairs(permutations) && !replay_design) return(refuse_replayed_pairs())
			# v1.2.0-TODO-263: a supplied full enumeration holds the realized allocation; drop one copy (as the
			# default statistic does).
			enum = rand_drop_realized_from_enumeration(permutations, private$w, r)
			permutations = enum$permutations; r = enum$r
			if (is.null(permutations)) permutations = private$generate_permutations(r)
			if (carries_pairs(permutations) && !replay_design) return(refuse_replayed_pairs())
			w_mat = if (!is.null(permutations$w_mat)) permutations$w_mat else
				vapply(permutations, function(p) as.numeric(p$w), numeric(private$n))
			if (!is.matrix(w_mat)) w_mat = matrix(as.numeric(w_mat), nrow = private$n)
			storage.mode(w_mat) = "double"
			w_mat
		},
		# Plan TODO-13: the score randomization CI (additive-shift classes); see rand_score_confidence_interval().
		compute_score_rand_confidence_interval = function(alpha = 0.05, r = 501, pval_epsilon = 0.005, show_progress = FALSE,
				permutations = NULL, ci_search_control = NULL, method = EDI_RAND_SCORE_CI_METHODS){
			rand_score_confidence_interval(self, private, alpha = alpha, r = r, pval_epsilon = pval_epsilon,
				permutations = permutations, ci_search_control = ci_search_control, method = match.arg(method))
		},
		rand_score_reasons = NULL,
		# TODO-112: the seed that governs randomization draws. The inference
		# seed (`set_seed()` / constructor `seed`) wins; the design's own seed
		# is the fallback. NULL means "unseeded" (draws come from the caller's
		# global RNG stream, as before). Under the verbs the resolved seed = "auto"
		# (edi_unified_object_seed(): object, design, else the design's stored session
		# draw, DECISION-v1.1.0-TODO-328) is installed as private$seed for the call
		# (edi_unified_with_state()), so it reaches the draws and the cache key here.
		effective_draw_seed = function(){
			s = private$seed
			if (is.null(s)) s = private$des_obj_priv_int$seed
			if (is.null(s) || length(s) != 1L || !is.finite(suppressWarnings(as.numeric(s)))) return(NULL)
			as.integer(s)
		},
		# Seeds the global RNG with the effective seed for the rest of the
		# calling frame (sequential-MC path draws w per batch instead of via
		# generate_permutations()) and restores the caller's stream on exit.
		# Returns a restore function; no-op when unseeded.
		seed_global_rng_for_draws = function(){
			seed = private$effective_draw_seed()
			if (is.null(seed)) return(function() invisible(NULL))
			had = exists(".Random.seed", envir = .GlobalEnv, inherits = FALSE)
			if (had) old = get(".Random.seed", envir = .GlobalEnv, inherits = FALSE)
			set.seed(seed)
			# v1.2.0-TODO-263: never hand the realized allocation back as reference draw 1.
			rand_skip_replayed_realized_draw(private, seed)
			function() {
				if (had) assign(".Random.seed", old, envir = .GlobalEnv)
				else if (exists(".Random.seed", envir = .GlobalEnv, inherits = FALSE)) rm(".Random.seed", envir = .GlobalEnv)
				invisible(NULL)
			}
		},
		generate_permutations = function(r){
			if (should_run_asserts()) {
				assertCount(r, positive = TRUE)
			}
			# DECISION-v1.1.0-TODO-299g: an exact test uses every assignment of the design but the realized one
			# (r = N_W - 1 resolved by edi_resolve_rand_enumeration()); the +1 counts the realized one, so p = b / N_W.
			if (isTRUE(private$rand_call_enumeration)) {
				perms = edi_rand_enumerated_permutations(private, cap = as.integer(r) + 1L)
				if (is.null(perms) || ncol(perms$w_mat) != as.integer(r)) {
					stop("edi_randomization(enumeration = \"exact\"): the design's listed assignments (",
						if (is.null(perms)) "none, or not containing the realized assignment" else ncol(perms$w_mat) + 1L,
						") do not match r + 1 = ", as.integer(r) + 1L, ".", call. = FALSE)
				}
				return(perms)
			}
			design_sig = private$stable_signature(list(
				class = class(private$des_obj),
				n = private$n,
				prob_T = private$prob_T,
				m = private$des_obj_priv_int$m,
				strata_cols = private$des_obj_priv_int$strata_cols
			))
			draw_seed = private$effective_draw_seed()
			# The effective seed is part of the key: two inference objects with
			# different seeds on one design must not share draws (TODO-112).
			cache_key = paste0(as.integer(r), "|", if (is.null(draw_seed)) "unseeded" else draw_seed, "|", design_sig)
			cached = private$des_obj_priv_int$permutations_cache[[cache_key]]
			if (!is.null(cached)) return(cached)
			des_template = private$des_obj$duplicate()
			restore_rng = private$seed_global_rng_for_draws()
			on.exit(restore_rng(), add = TRUE)
			w_mat = des_template$draw_ws_according_to_design(as.integer(r))
			# A design whose draws form their own pairs (KK21stepwise replay with
			# condition_on_ws_for_rand_tests = FALSE) returns them as attr "m_mat";
			# every other design keeps its realized pairs (m_mat = NULL).
			m_mat = attr(w_mat, "m_mat")
			draw_seeds = attr(w_mat, "draw_seeds")
			attr(w_mat, "m_mat") = NULL
			attr(w_mat, "draw_seeds") = NULL
			if (!is.null(m_mat)) storage.mode(m_mat) = "integer"
			if (!is.matrix(w_mat)) {
				w_mat = matrix(as.numeric(w_mat), nrow = private$n)
			}
			storage.mode(w_mat) = "numeric"
			permutations = list(
				w_mat = w_mat,
				m_mat = m_mat,
				# Replay designs only: one seed per draw, so permutations_for_delta()
				# can replay the same draws under a nonzero delta.
				draw_seeds = draw_seeds
			)
			private$des_obj_priv_int$permutations_cache[[cache_key]] = permutations
			permutations
		},
		build_randomization_distribution_cache_key = function(
			r, delta, transform_responses, permutations, permutation_signature = NULL
		){
			delta_key = formatC(as.numeric(delta), digits = 17, format = "fg", flag = "#")
			perm_sig = if (is.null(permutation_signature)) {
				private$stable_signature(permutations)
			} else {
				permutation_signature
			}
			edi_estimate_type_cache_key(private, paste(as.integer(r), delta_key, transform_responses, perm_sig, sep = "|"))
		},
		# get_resampling_draw_contract(), ensure_resampling_distribution_cache(),
		# get_cached_resampling_distribution() and
		# set_cached_resampling_distribution() moved unchanged to ResamplingCore
		# (inference_all_abstract_resampling_core.R, v1.0.5 TODO-97, 2026-10-22).
		# Reentrant session boundary for `cached_values$reusable_rand_worker`
		# (see `compute_randomization_distr_via_reused_worker_states()`'s
		# `reuse_key` comment for why cross-delta reuse is safe). A depth
		# counter rather than a plain begin/end pair because two top-level
		# entry points share this cache's lifetime and can nest: a CI search
		# (`compute_rand_confidence_interval()`) calls the p-value path
		# (`compute_two_sided_pval_with_sequential_mc()`) once per bisection
		# step, and only the outermost caller's exit should actually clear
		# the cache -- an inner call clearing it on its own exit would
		# discard the container the still-running outer search needs for
		# its next step.
		begin_rand_worker_reuse_session = function(){
			depth = private$cached_values$rand_worker_reuse_depth %||% 0L
			private$cached_values$rand_worker_reuse_depth = depth + 1L
			if (depth == 0L) private$cached_values$reusable_rand_worker = NULL
			invisible(NULL)
		},
		end_rand_worker_reuse_session = function(){
			depth = max(0L, (private$cached_values$rand_worker_reuse_depth %||% 1L) - 1L)
			private$cached_values$rand_worker_reuse_depth = depth
			if (depth <= 0L) private$cached_values$reusable_rand_worker = NULL
			invisible(NULL)
		},
		load_randomization_draw_into_worker = function(worker_state, draw, delta, transform_responses, setup, zero_one_logit_clamp = .Machine$double.eps){
			perm_w = if (is.list(draw) && !is.null(draw$w)) draw$w else draw
			private$load_randomization_perm_into_worker(
				worker_state = worker_state,
				perm_w = perm_w,
				m_vec = if (is.list(draw)) draw$m_vec else NULL,
				delta = delta,
				transform_responses = transform_responses,
				y_delta = setup$y_delta,
				base_template_y = setup$base_template_y,
				base_template_dead = setup$base_template_dead,
				zero_one_logit_clamp = zero_one_logit_clamp
			)
		},
		compute_randomization_worker_estimate = function(worker_state){
			estimator = edi_estimate_type_worker_hook(private, private[["compute_bootstrap_worker_estimate"]])
			estimator(worker_state)
		},
		# The one place the sharp-null shift is applied to a response vector. With
		# inverse = TRUE it removes delta from the treated units of `w` (this is how
		# setup_randomization_template_and_shifts() builds y_delta); with inverse =
		# FALSE it re-imposes delta on the treated units of a draw's assignment.
		# Every randomization path (the reused-worker loops, the per-draw worker
		# loaders, and fast paths that evaluate a statistic in R on y_delta, e.g.
		# InferenceRandCustom) must re-impose with this helper and the same
		# transform_responses that produced y_delta, so the re-add inverts the
		# removal: "logit" shifts on the logit scale (clamped by
		# zero_one_logit_clamp), "log" multiplies by exp(delta) (rounded for
		# count), anything else ("none", "already_transformed", ...) is additive.
		# The "none" -> per-response-type default mapping happens upstream, in
		# compute_rand_two_sided_pval(), before y_delta is built.
		shift_randomization_responses = function(y, w, delta, transform_responses, response_type, inverse = FALSE, zero_one_logit_clamp = .Machine$double.eps){
			if (delta == 0) return(y)
			y_shifted = y
			idx_treated = which(w == 1)
			if (length(idx_treated) == 0L) return(y_shifted)
			signed_delta = if (isTRUE(inverse)) -delta else delta
			if (transform_responses == "logit") {
				y_shifted[idx_treated] = inv_logit(logit(y_shifted[idx_treated], zero_one_logit_clamp) + signed_delta, zero_one_logit_clamp)
				return(y_shifted)
			}
			if (transform_responses == "log" && response_type == "survival") {
				y_shifted[idx_treated] = y_shifted[idx_treated] * exp(signed_delta)
				return(y_shifted)
			}
			if (transform_responses == "log" && response_type == "count") {
				y_shifted[idx_treated] = as.integer(round(y_shifted[idx_treated] * exp(signed_delta)))
				return(y_shifted)
			}
			if (transform_responses == "log" && response_type != "count") {
				y_shifted[idx_treated] = y_shifted[idx_treated] * exp(signed_delta)
				return(y_shifted)
			}
			y_shifted[idx_treated] = y_shifted[idx_treated] + signed_delta
			y_shifted
		},
		# v1.0.6-TODO-95 (and its 2026-11-18 owner follow-up): under general (left-/
		# interval-) censoring a censored subject's y is NA, so the sharp null at a
		# nonzero delta must be imposed on its bounds too. Apply to y_L / y_R exactly
		# the shift y gets: remove it from the observed treated (inverse, at the
		# observed w), take rows i_b (all rows, in order, when NULL: the plain
		# randomization test), and re-impose it on the draw's treated (w_new). For
		# survival under the default "log" mapping the shift is multiplicative
		# (exp(delta)), so 0 and Inf bounds stay 0 and Inf; NA bounds (exact rows)
		# stay NA.
		randomization_null_censoring_bounds = function(w_new, delta, transform_responses, response_type, i_b = NULL, zero_one_logit_clamp = .Machine$double.eps){
			shift = function(v, w, inverse) private$shift_randomization_responses(
				y = v, w = w, delta = delta, transform_responses = transform_responses,
				response_type = response_type, inverse = inverse, zero_one_logit_clamp = zero_one_logit_clamp
			)
			y_L0 = shift(as.numeric(private$y_L), private$w, TRUE)
			y_R0 = shift(as.numeric(private$y_R), private$w, TRUE)
			if (!is.null(i_b)) {
				y_L0 = y_L0[i_b]
				y_R0 = y_R0[i_b]
			}
			list(y_L = shift(y_L0, w_new, FALSE), y_R = shift(y_R0, w_new, FALSE))
		},
		setup_randomization_template_and_shifts = function(delta, transform_responses, zero_one_logit_clamp = .Machine$double.eps){
			# Under general censoring a nonzero delta also shifts y_L / y_R (see
			# randomization_null_censoring_bounds(); v1.0.6-TODO-95 follow-up): the
			# template carries the delta-removed bounds, and each draw re-imposes the
			# shift on its own treated units (load_randomization_perm_into_worker(),
			# run_randomization_iteration()).
			shift_bounds = isTRUE(private$has_general_censoring) && isTRUE(delta != 0)
			bounds_delta = if (shift_bounds) {
				# w_new = 0 everywhere: the inverse shift only (the null-template bounds).
				private$randomization_null_censoring_bounds(
					w_new = rep(0, length(private$w)), delta = delta,
					transform_responses = transform_responses,
					response_type = private$des_obj_priv_int$response_type,
					zero_one_logit_clamp = zero_one_logit_clamp
				)
			} else NULL
			# `y_delta` (and the plain `base_template_y`/`base_template_dead`
			# vectors below) are all the reused-worker fast path -- the common
			# case, hit on every sequential-MC batch -- actually reads off this
			# list (see `load_randomization_draw_into_worker()`). A full duplicated
			# Design `template` object is only needed by the slower "standard"
			# duplicate-per-iteration path and its debug/parallel-warmup variants.
			# Compute the shift directly on the plain `y` vector (no design object
			# needed for that), and build `template` lazily via `get_template()` so
			# callers that never touch it -- e.g. every Poisson/NegBin/logistic/
			# OLS-family class going through the reused-worker path -- never pay a
			# `duplicate()` for a template they'll never use.
			# Owner ruling 2026-12-03: refused through the registry, whether or not assertions are on.
			edi_stop_nonzero_delta_unsupported(self, "randomization_test", delta)
			y_delta = if (delta != 0) {
				private$shift_randomization_responses(
					y = private$y,
					w = private$w,
					delta = delta,
					transform_responses = transform_responses,
					response_type = private$des_obj_priv_int$response_type,
					inverse = TRUE,
					zero_one_logit_clamp = zero_one_logit_clamp
				)
			} else {
				private$y
			}
			template_cache = NULL
			get_template = function() {
				if (is.null(template_cache)) {
					template_cache <<- private$des_obj$duplicate()
					template_cache$.__enclos_env__$private$y = y_delta
					if (shift_bounds) {
						template_cache$.__enclos_env__$private$y_L = bounds_delta$y_L
						template_cache$.__enclos_env__$private$y_R = bounds_delta$y_R
					}
				}
				template_cache
			}
			list(get_template = get_template, y_delta = y_delta, base_template_y = private$y, base_template_dead = private$dead, lightweight_custom_context = private$des_obj_priv_int)
		},
		load_randomization_perm_into_worker = function(worker_state, perm_w, delta, transform_responses, y_delta, base_template_y, base_template_dead, zero_one_logit_clamp = .Machine$double.eps, m_vec = NULL){
			inf_priv = if (!is.null(worker_state$worker_inf)) {
				worker_state$worker_inf$.__enclos_env__$private
			} else if (!is.null(worker_state$worker_priv)) {
				worker_state$worker_priv
			} else {
				worker_state$worker$.__enclos_env__$private
			}
			des_priv = if (!is.null(worker_state$worker_des)) {
				worker_state$worker_des$.__enclos_env__$private
			} else {
				worker_state$worker_des_priv
			}
			
			# Update design private state
			if (!is.null(des_priv)) des_priv$w = perm_w
			# A draw with its own pairs (m_vec) installs them; otherwise restore the
			# realized pairs, since this worker is reused across calls and a previous
			# call's draw may have left its pairs behind.
			if (isTRUE(private$has_match_structure) && (!is.null(m_vec) || !is.null(private$m))) {
				m_use = if (!is.null(m_vec)) m_vec else private$m
				if (!is.null(des_priv)) des_priv$m = m_use
				inf_priv$m = m_use
			}
			if (delta != 0) {
				y_sim = private$shift_randomization_responses(
					y = y_delta,
					w = perm_w,
					delta = delta,
					transform_responses = transform_responses,
					response_type = if (!is.null(des_priv)) des_priv$response_type else private$des_obj_priv_int$response_type,
					inverse = FALSE,
					zero_one_logit_clamp = zero_one_logit_clamp
				)
				if (!is.null(des_priv)) des_priv$y = y_sim
			} else {
				y_sim = base_template_y
				if (!is.null(des_priv)) des_priv$y = y_sim
			}
			
			# Sync to inference private state
			inf_priv$w = perm_w
			inf_priv$y = y_sim
			inf_priv$y_temp = y_sim
			inf_priv$dead = if (!is.null(des_priv)) des_priv$dead else base_template_dead
			# v1.0.6-TODO-95 follow-up: under general censoring the bounds carry the
			# same null shift as y. Set them on every draw, also at delta = 0, so a
			# worker reused across the deltas of a CI search never keeps the previous
			# delta's bounds (at delta = 0 they are the observed bounds, as before).
			if (isTRUE(private$has_general_censoring)) {
				bounds = if (delta != 0) {
					private$randomization_null_censoring_bounds(
						w_new = perm_w, delta = delta, transform_responses = transform_responses,
						response_type = if (!is.null(des_priv)) des_priv$response_type else private$des_obj_priv_int$response_type,
						zero_one_logit_clamp = zero_one_logit_clamp
					)
				} else list(y_L = private$y_L, y_R = private$y_R)
				if (!is.null(des_priv)) {
					des_priv$y_L = bounds$y_L
					des_priv$y_R = bounds$y_R
				}
				inf_priv$y_L = bounds$y_L
				inf_priv$y_R = bounds$y_R
			}
			# Reset the whole per-class estimate cache rather than an allowlist of
			# named keys. Each class guards its own `shared()` early-return on its
			# own key -- `beta_hat_T`/`s_beta_hat_T` for most, but `md` for the
			# G-computation mean-difference classes, `rd`/`rr` for the incidence
			# G-computation mixins, `lin_*_complete` for Lin, ... -- so an
			# allowlist silently skips the refit for every class not on it, and
			# draws 2..r then return draw 1's estimate (a degenerate, r-times
			# repeated "randomization distribution" and a p-value pinned at its
			# floor). Denylisting instead cannot miss a class; see
			# `EDI_REUSED_WORKER_CACHE_KEEP_KEYS` for what legitimately survives.
			inf_priv$cached_values = reused_worker_cached_values_for_next_draw(
				inf_priv$cached_values,
				# Preserved keys assume the pairs never change; drop them when they do.
				preserve_cache_keys = if (is.null(m_vec)) private$reused_worker_preserved_cache_keys() else character()
			)
			inf_priv$likelihood_null_warm_cache = list()
			
			worker_inf_obj = if (!is.null(worker_state[["worker_inf"]])) {
				worker_state[["worker_inf"]]
			} else if (!is.null(worker_state[["worker_priv"]])) {
				NULL
			} else {
				worker_state[["worker"]]
			}
			reset_reused_worker_private_caches(
				inf_priv,
				changed = "assignment",
				preserve_fields = if (inherits(worker_inf_obj, "InferenceContinRobustRegr")) "best_X_colnames" else character()
			)
			
			inf_priv$fit_warm_start = worker_state$base_fit_warm_start
			inf_priv$fit_warm_start_type = worker_state$base_fit_warm_start_type
			inf_priv$fit_warm_start_fisher = worker_state$base_fit_warm_start_fisher
			
			if (!is.null(inf_priv$compute_basic_match_data)) inf_priv$compute_basic_match_data()
			invisible(NULL)
		},
		sync_randomization_worker_state = function(thread_des_obj, thread_inf_obj){
			if (is.null(thread_des_obj) || is.null(thread_inf_obj)) return(invisible(NULL))
			des_priv = thread_des_obj$.__enclos_env__$private
			inf_priv = thread_inf_obj$.__enclos_env__$private
			inf_priv$des_obj = thread_des_obj
			inf_priv$des_obj_priv_int = des_priv
			inf_priv$w = des_priv$w
			inf_priv$y = des_priv$y
			inf_priv$y_temp = des_priv$y
			# Design no longer stores a raw dead field (y/y_L/y_R migration,
			# interval_censored_survival_response.md TODO-1) -- des_priv$dead is always
			# NULL now, so this used to silently null out inf_priv$dead on every sync.
			# dead never changes during randomization/permutation (only w, and y under a
			# nonzero delta shift), so simply leave whatever inf_priv$dead already holds
			# (inherited correctly at worker construction/duplication time) untouched.
			# Design$resample_assignment() already resamples y_L/y_R in
			# lockstep with y/w (see TODO-2 in
			# interval_censored_survival_response.md); this call site was the
			# one place that copy never reached the Inference worker's own
			# private$y_L/y_R, leaving them stale post-resample for any class
			# consuming them (TODO-4's Weibull general-censoring dispatch).
			inf_priv$y_L = des_priv$y_L
			inf_priv$y_R = des_priv$y_R
			if (private$has_match_structure) inf_priv$m = des_priv$m
			if (!is.null(inf_priv$compute_basic_match_data)) inf_priv$compute_basic_match_data()
			
			reset_reused_worker_private_caches(
				inf_priv,
				changed = "assignment",
				preserve_fields = if (inherits(thread_inf_obj, "InferenceContinRobustRegr")) "best_X_colnames" else character()
			)
			
			invisible(NULL)
		},
		run_randomization_iteration = function(thread_des_obj, thread_inf_obj, perm_idx, permutations, delta, transform_responses, y_delta, base_template_y, base_template_dead, debug = FALSE, zero_one_logit_clamp = .Machine$double.eps){
			use_perms = !is.null(perm_idx)
			get_perm_data = if (use_perms) {
				if (!is.null(permutations$w_mat)) {
					n_avail = ncol(permutations$w_mat)
					function(i) { j = ((i - 1L) %% n_avail) + 1L; list(w = permutations$w_mat[, j], m_vec = if (!is.null(permutations$m_mat)) permutations$m_mat[, j] else NULL) }
				} else function(i) permutations[[i]]
			} else NULL
			if (use_perms) {
				perm_data = get_perm_data(perm_idx)
				thread_des_obj$.__enclos_env__$private$w = perm_data$w
				if (!is.null(perm_data$m_vec)) thread_des_obj$.__enclos_env__$private$m = perm_data$m_vec
			} else {
				thread_des_obj$.__enclos_env__$private$resample_assignment()
			}
			if (delta != 0) {
				y_sim = private$shift_randomization_responses(
					y = y_delta,
					w = thread_des_obj$.__enclos_env__$private$w,
					delta = delta,
					transform_responses = transform_responses,
					response_type = thread_des_obj$.__enclos_env__$private$response_type,
					inverse = FALSE,
					zero_one_logit_clamp = zero_one_logit_clamp
				)
				thread_des_obj$.__enclos_env__$private$y = y_sim
				# v1.0.6-TODO-95 follow-up: the thread design is a fresh duplicate of
				# the null template, whose y_L / y_R already have delta removed (and were
				# resampled in lockstep with w above when no permutations were given);
				# re-impose the shift on this draw's treated, as for y.
				if (isTRUE(private$has_general_censoring)) {
					thread_des_priv = thread_des_obj$.__enclos_env__$private
					for (bound in c("y_L", "y_R")) {
						thread_des_priv[[bound]] = private$shift_randomization_responses(
							y = as.numeric(thread_des_priv[[bound]]),
							w = thread_des_priv$w,
							delta = delta,
							transform_responses = transform_responses,
							response_type = thread_des_priv$response_type,
							inverse = FALSE,
							zero_one_logit_clamp = zero_one_logit_clamp
						)
					}
				}
			}
			private$sync_randomization_worker_state(thread_des_obj, thread_inf_obj)
			iter_error = NULL
			estimate = tryCatch(
				edi_randomization_statistic(thread_inf_obj$.__enclos_env__$private, estimate_only = TRUE),
				error = function(e) {
					if (is_edi_control_condition(e)) stop(e)
					iter_error <<- conditionMessage(e)
					NA_real_
				}
			)
			if (is.function(thread_inf_obj$is_nonestimable) &&
			    isTRUE(thread_inf_obj$is_nonestimable("estimate"))) {
				estimate = NA_real_
			}
			val = if (is.list(estimate) && "b" %in% names(estimate)) as.numeric(estimate$b[1]) else as.numeric(estimate)
			if (isTRUE(debug)) return(list(val = val, error = iter_error))
			val
		},
		compute_treatment_estimate_during_randomization_inference = function(estimate_only = TRUE){
			# 2026-08-19 (fix_inference_hierarchy.md "Static Cleanup", "Ban semantic
			# classification through private method-name sniffing"): only the
			# kk_quantile_regr_ivwc capability check is live here -- classes composing
			# the KKQuantileRegrOneLik component always override this whole method
			# (inference_all_KK_quantile_regr_one_lik_abstract.R's own
			# compute_treatment_estimate_during_randomization_inference wins in the
			# component merge), so this base RandomizationTest-component version of the
			# method never actually runs for a OneLik-composing class; the former
			# is_a_kk_quantile_regr_one_lik probe branch was dead code.
			if (identical(private$des_obj_priv_int$response_type, "proportion") &&
			    "kk_quantile_regr_ivwc" %in% self$capabilities()){
				private$y = .sanitize_proportion_response(private$y, interior = TRUE)
				private$cached_values$KKstats = NULL
				private$cached_values$beta_hat_T = NULL
				private$cached_values$s_beta_hat_T = NULL
				if (!is.null(private$compute_basic_match_data)) private$compute_basic_match_data()
				return(self$compute_estimate(estimate_only = estimate_only))
			}
			self$compute_estimate(estimate_only = estimate_only)
		}
	))
)
