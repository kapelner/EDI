# Robust sandwich variance machinery lives in C++ (src/robust_sandwich_engine.cpp): the HC/CR engine
# hc_meat_cpp() and the ports robust_sandwich_meat_cpp(), robust_sandwich_variance_from_xtwx_cpp() and
# cluster_robust_cr2_variance_cpp() that replaced the R helpers formerly in this file
# (hc_sandwich_standard_errors_all_classes.md TODO-13). R keeps only the component source and dispatch.

RobustSandwichSource = list(
	public = list(),
	private = list(
		robust_sandwich_meat_from_residuals = function(X, residuals) {
			robust_sandwich_meat_cpp(X, residuals)
		},
		robust_sandwich_variance_from_xtwx = function(X, residuals, XtWX, j) {
			robust_sandwich_variance_from_xtwx_cpp(X, residuals, XtWX, j)
		}
	)
)

#' Cluster ids of the design behind an Inference object, or NULL when the
#' design is not cluster-capable / ids are unavailable.
#'
#' @keywords internal
#' @noRd
design_cluster_ids_for_inference = function(des_obj, des_priv, n) {
	if (is.null(des_obj) || is.null(des_priv)) return(NULL)
	if (!isTRUE(tryCatch(des_obj$is_a_cluster_capable(), error = function(e) FALSE))) return(NULL)
	col = des_priv$cluster_col
	Xraw = des_priv$Xraw
	if (is.null(col) || is.null(Xraw) || !(col %in% names(Xraw))) return(NULL)
	ids = as.character(Xraw[seq_len(n), ][[col]])
	if (anyNA(ids)) return(NULL)
	ids
}

#' Interim warning: classes whose Wald SE or likelihood-based
#' (score / gradient / LR / Bartlett / parametric-bootstrap) procedures treat
#' subjects as independent, used on a cluster-capable design.
#'
#' Called from the shared entry points (the Wald helpers in \code{InferenceAsymp},
#' the likelihood-test / CI-inversion helpers, and the parametric-bootstrap
#' public methods). Warns at most once per inference object per procedure
#' \code{family}. Silent on non-cluster designs, while a resampling operation
#' (rand / bootstrap / jackknife / parametric-bootstrap worker) is active, and
#' for Wald inference whose SE is already cluster-robust (OLS / Lin CR2).
#' The condition has class \code{edi_cluster_independence_warning}, so
#' \code{suppressWarnings(expr, classes = "edi_cluster_independence_warning")}
#' silences it selectively.
#'
#' @keywords internal
#' @noRd
edi_warn_cluster_independence_once = function(self, private, family = c("wald", "likelihood")) {
	family = match.arg(family)
	if (!is.null(private$active_resampling_operation)) return(invisible(FALSE))
	des = private$des_obj
	if (is.null(des) || !isTRUE(tryCatch(des$is_a_cluster_capable(), error = function(e) FALSE))) return(invisible(FALSE))
	if (family == "wald" && isTRUE(private$cached_values$cluster_robust_se_applied)) return(invisible(FALSE))
	if (family %in% private$cluster_independence_warned) return(invisible(FALSE))
	private$cluster_independence_warned = c(private$cluster_independence_warned, family)
	what = if (family == "wald") {
		"Wald standard error, p-value and confidence interval"
	} else {
		"likelihood-based (score, gradient, likelihood-ratio, Bartlett, parametric-bootstrap) tests and intervals"
	}
	# Suggest only the procedures this class supports (v1.0.6-TODO-79: RMST, LogRank etc.
	# refuse compute_rand_confidence_interval()).
	has = function(cap) isTRUE(tryCatch(self$supports(cap)[[1L]], error = function(e) FALSE))
	jackknife_unit = NULL
	if (has("jackknife")) {
		jackknife_unit = "cluster"
		if (is.function(private$jackknife_block_size_gt_one_unsupported) &&
				private$jackknife_block_size_gt_one_unsupported("cluster")) {
			blocks = des$get_block_ids()
			n_blocks = length(unique(blocks[is.finite(blocks) & blocks > 0L]))
			jackknife_unit = if (n_blocks >= EDI_JACKKNIFE_MIN_DELETION_UNITS) "block" else NULL
		}
	}
	alternatives = c(
		if (has("randomization_test") && has("randomization_ci")) "compute_pval(procedure = edi_randomization()) / compute_ci(procedure = edi_randomization())"
		else if (has("randomization_test")) "compute_pval(procedure = edi_randomization())",
		if (has("nonparametric_bootstrap")) paste0("compute_pval(procedure = edi_bootstrap()) / ",
			"compute_ci(procedure = edi_bootstrap()) (these resample whole clusters)"),
		if (!is.null(jackknife_unit)) sprintf(
			"compute_pval() / compute_ci() with procedure = edi_wald(se = edi_jackknife(unit = \"%s\"))", jackknife_unit)
	)
	alt_text = if (length(alternatives) == 0L) "" else paste0("Cluster-aware alternatives: ",
		if (length(alternatives) == 1L) alternatives else paste0(
			paste(alternatives[-length(alternatives)], collapse = ", "), ", or ", alternatives[length(alternatives)]), ". ")
	msg = paste0(
		class(self)[1L], " on a cluster design: the ", what, " treat subjects as independent, ",
		"ignoring within-cluster correlation, so they may be too narrow (p-values too small). ",
		alt_text,
		"Suppress with suppressWarnings(expr, classes = \"edi_cluster_independence_warning\")."
	)
	warning(structure(
		class = c("edi_cluster_independence_warning", "warning", "condition"),
		list(message = msg, call = NULL)
	))
	invisible(TRUE)
}

#' Record why a swallowed likelihood-test computation failed.
#'
#' Called from the \code{tryCatch} error handlers of the shared likelihood-test
#' machinery so that \code{edi_warn_lik_test_unavailable_once()} can quote the
#' reason. Stored in \code{private$cached_values$likelihood_test_failure_reason},
#' a character vector named by testing type. \code{overwrite = FALSE} keeps an
#' earlier (more specific) message. Never errors and never changes results.
#'
#' @keywords internal
#' @noRd
edi_note_lik_test_failure = function(private, testing_type, reason, overwrite = TRUE) {
	try({
		if (is.null(private$cached_values)) return(invisible(NULL))
		msg = if (inherits(reason, "condition")) conditionMessage(reason) else as.character(reason)[1L]
		if (is.na(msg) || !nzchar(msg)) return(invisible(NULL))
		testing_type = as.character(testing_type)[1L]
		cur = private$cached_values$likelihood_test_failure_reason
		if (is.null(cur)) cur = character()
		if (!overwrite && testing_type %in% names(cur)) return(invisible(NULL))
		cur[testing_type] = msg
		private$cached_values$likelihood_test_failure_reason = cur
	}, silent = TRUE)
	invisible(NULL)
}

#' Testing type encoded in a warm-start cache key such as
#' \code{"likelihood_test:score"} or \code{"lik_ratio_ci"}.
#'
#' @keywords internal
#' @noRd
edi_lik_test_type_from_cache_key = function(cache_key) {
	sub("_ci$", "", sub("^likelihood_test:", "", as.character(cache_key)[1L]))
}

# TODO-177 (2026-11-07): TRUE when a null-refit warm start can be reused:
# a non-empty numeric vector with every element finite. An empty vector
# (\code{as.numeric(NULL$b)} from a failed refit) or a NaN / Inf start is
# never stored and never passed on.
#
#'
#' @keywords internal
#' @noRd
edi_warm_start_usable = function(start) {
	is.numeric(start) && length(start) > 0L && all(is.finite(start))
}

# TODO-177 (2026-11-07): TRUE when a null refit may seed the next warm
# start: non-NULL and not reporting \code{converged = FALSE}.
#
#'
#' @keywords internal
#' @noRd
edi_null_refit_usable = function(fit) {
	if (is.null(fit)) return(FALSE)
	conv = tryCatch(fit[["converged"]], error = function(e) NULL)
	!isFALSE(conv)
}

# TODO-177 (2026-11-07): one null-restricted refit for the warm-start
# wrappers (\code{make_warm_fit_null_wrapper}). An unusable start (see
# \code{edi_warm_start_usable}) is dropped. If a warm-started refit fails
# (error, NULL or \code{converged = FALSE}) it is retried once with
# \code{start = NULL}, which is what a fresh object does, so a failed or
# stale warm start cannot make \code{p(delta)} depend on the call history.
# When the first attempt succeeds the result is exactly the old one-attempt
# result. An error is recorded only when the final attempt has no fit.
#
#'
#' @keywords internal
#' @noRd
edi_fit_null_with_warm_retry = function(private, spec, cache_key, delta, start, accepts_start) {
	attempt = function(st) {
		err = NULL
		fit = tryCatch(
			if (accepts_start) spec$fit_null(delta, start = st) else spec$fit_null(delta),
			error = function(e) { err <<- e; NULL }
		)
		list(fit = fit, err = err)
	}
	if (!isTRUE(accepts_start) || !edi_warm_start_usable(start)) start = NULL
	res = attempt(start)
	first_err = res$err
	if (!is.null(start) && !edi_null_refit_usable(res$fit)) {
		res = attempt(NULL)
	}
	if (is.null(res$fit)) {
		err = res$err %||% first_err
		if (!is.null(err)) edi_note_lik_test_failure(private, edi_lik_test_type_from_cache_key(cache_key), err)
	}
	res$fit
}

# Refs: DECISION-v1.0.7-TODO-234
#' General guard: a likelihood test (score / gradient / LR /
#' Bartlett) came back NA although the Wald result for the same estimate is
#' finite. Emits a classed warning \code{edi_lik_test_unavailable_warning}
#' (fields \code{testing_type}, \code{reason}) on every public call that returns
#' the NA, at most once per call and testing type. Never changes any returned value; call it BEFORE
#' \code{cache_nonestimable_se()}/\code{cache_nonestimable_estimate()}, which
#' blank the Wald quantities.
#'
#' Silent while a resampling operation (rand / bootstrap / jackknife /
#' parametric-bootstrap worker) is active, when the estimate itself is
#' non-estimable, when the Wald p-value is not finite either (legitimate
#' non-estimability), and when \code{edi_lik_test_wald_fallback} already
#' announced this testing type. If an earlier likelihood-test failure already
#' blanked the Wald SE (reason ending in \code{_test_unavailable}), Wald is
#' treated as having been finite.
#'
#' @keywords internal
#' @noRd
edi_warn_lik_test_unavailable_once = function(self, private, testing_type, delta = 0, reason = NULL) {
	if (!is.null(private$active_resampling_operation)) return(invisible(FALSE))
	testing_type = as.character(testing_type)[1L]
	if (is.na(testing_type) || identical(testing_type, "wald")) return(invisible(FALSE))
	cv = private$cached_values
	if (is.null(cv)) return(invisible(FALSE))
	# DECISION-v1.0.7-TODO-234 (a): no per-object ledger for the NA itself; once per call. A Wald fallback
	# already announced for this testing type (a substitution, not an NA) still silences it.
	if (testing_type %in% (cv$lik_test_wald_fallback_warned %||% character())) return(invisible(FALSE))
	if (isTRUE(self$is_nonestimable("estimate"))) return(invisible(FALSE))
	prior_lik_failure = isTRUE(cv$nonestimable) && grepl("_test_unavailable$", as.character(cv$nonestimable_reason %||% ""))
	if (!prior_lik_failure) {
		if (isTRUE(self$is_nonestimable())) return(invisible(FALSE))
		wald_p = tryCatch(suppressWarnings(as.numeric(private$compute_wald_two_sided_pval_impl(delta))[1L]), error = function(e) NA_real_)
		if (!is.finite(wald_p)) return(invisible(FALSE))
	}
	if (!edi_na_warning_first_in_call(self, paste0("edi_lik_test_unavailable_warning|", testing_type))) return(invisible(FALSE))
	if (is.null(reason) || !nzchar(reason)) {
		reason = (cv$likelihood_test_failure_reason %||% character())[testing_type]
		if (is.null(reason) || length(reason) == 0L || is.na(reason)) {
			reason = edi_lik_test_unrecorded_failure_reason(private, testing_type)
		}
	}
	reason = unname(as.character(reason)[1L])
	warning(structure(
		class = c("edi_lik_test_unavailable_warning", "warning", "condition"),
		list(
			message = paste0(
				class(self)[1L], ": the ", testing_type, " test is unavailable (NA) although the Wald result is finite. ",
				"Reason: ", reason, ". The NA is returned unchanged; use testing_type = \"wald\" (or a resampling-based ",
				"p-value / interval) if you need a result for this estimate. ",
				"Suppress with suppressWarnings(expr, classes = \"edi_lik_test_unavailable_warning\")."
			),
			call = NULL,
			testing_type = testing_type,
			reason = reason
		)
	))
	invisible(TRUE)
}

# Refs: v1.0.7-TODO-138
#' The reason quoted when a likelihood test returned NA and nothing recorded why.
#'
#' The old fixed text ("no error message was recorded (the
#' null-restricted refit, score, or log-likelihood evaluation returned a
#' non-finite or unusable value)") was quoted even when the real cause was that
#' the class has no Bartlett factor of that kind at all, and it never mentioned
#' the Bartlett factor. This names the unsupported case first, then the steps
#' that can return a non-finite value for this testing type.
#'
#' @keywords internal
#' @noRd
edi_lik_test_unrecorded_failure_reason = function(private, testing_type) {
	testing_type = as.character(testing_type)[1L]
	flag = switch(testing_type,
		lik_ratio_bartlett_approx = "supports_bartlett_likelihood_ratio_approx",
		lik_ratio_bartlett_exact = "supports_bartlett_likelihood_ratio_exact",
		NULL)
	if (!is.null(flag)) {
		supported = tryCatch(isTRUE(private[[flag]]()), error = function(e) TRUE)
		if (!supported) return(edi_bartlett_unsupported_reason(testing_type))
		return(paste0("no specific failure was recorded: the null-restricted refit, the log-likelihood, or the ",
			if (identical(testing_type, "lik_ratio_bartlett_approx")) "Monte-Carlo" else "closed-form",
			" Bartlett correction factor was non-finite, non-positive or unavailable"))
	}
	"no specific failure was recorded: the null-restricted refit, the score, or the log-likelihood evaluation returned a non-finite or unusable value"
}

# Refs: v1.0.7-TODO-138
#' Why a Bartlett-corrected likelihood-ratio test is unavailable on a class that
#' does not implement that kind of factor.
#'
#' @keywords internal
#' @noRd
edi_bartlett_unsupported_reason = function(testing_type) {
	if (identical(as.character(testing_type)[1L], "lik_ratio_bartlett_exact")) {
		"this class has no exact (closed-form) Bartlett correction factor (supports_bartlett_likelihood_ratio_exact() is FALSE), so there is no exact Bartlett-corrected test to compute; see get_supported_values(\"asymp\", \"test\") for the types this class runs"
	} else {
		"this class has no approximate (Monte-Carlo) Bartlett correction factor (supports_bartlett_likelihood_ratio_approx() is FALSE, e.g. no parametric-bootstrap null simulator), so there is no approximate Bartlett-corrected test to compute; see get_supported_values(\"asymp\", \"test\") for the types this class runs"
	}
}

#' Make a Wald-interval substitution under a likelihood label visible.
#'
#' Called by \code{finalize_inverted_ci()} when an inverted score / gradient /
#' LR / Bartlett interval is unusable and the Wald interval is returned in its
#' place, and by \code{invert_test_pval_confidence_interval()} when there is no
#' likelihood specification and Wald p-values are inverted under a likelihood
#' label. The reason is always recorded in
#' \code{private$cached_values$ci_fallback_reason} (character vector named by
#' testing type, first reason wins) so callers and tests can inspect it. A
#' classed warning (\code{edi_lik_ci_wald_fallback}, which also inherits
#' \code{edi_lik_test_wald_fallback}; fields \code{testing_type}, \code{reason})
#' is emitted at most once per object and testing type, sharing the
#' \code{lik_test_wald_fallback_warned} ledger with the p-value fallback so the
#' same substitution never warns twice, and never inside a resampling worker.
#' The returned interval is never changed.
#'
#' @keywords internal
#' @noRd
edi_warn_ci_wald_fallback_once = function(self, private, testing_type, reason) {
	testing_type = as.character(testing_type)[1L]
	if (is.na(testing_type) || identical(testing_type, "wald")) return(invisible(FALSE))
	cv = private$cached_values
	if (is.null(cv)) return(invisible(FALSE))
	reason = unname(as.character(reason)[1L])
	fail = unname((cv$likelihood_test_failure_reason %||% character())[testing_type])
	if (length(fail) == 1L && !is.na(fail) && nzchar(fail)) reason = paste0(reason, "; underlying failure: ", fail)
	rec = cv$ci_fallback_reason %||% character()
	if (!(testing_type %in% names(rec))) {
		rec[testing_type] = reason
		private$cached_values$ci_fallback_reason = rec
	}
	if (!is.null(private$active_resampling_operation)) return(invisible(FALSE))
	warned = cv$lik_test_wald_fallback_warned %||% character()
	if (testing_type %in% warned) return(invisible(FALSE))
	private$cached_values$lik_test_wald_fallback_warned = c(warned, testing_type)
	warning(structure(
		class = c("edi_lik_ci_wald_fallback", "edi_lik_test_wald_fallback", "warning", "condition"),
		list(
			message = paste0(
				class(self)[1L], ": the ", testing_type, " confidence interval could not be obtained by test inversion (",
				reason, "), so the returned interval is the Wald interval, NOT a ", testing_type, " interval. ",
				"Use compute_ci(procedure = edi_wald()) explicitly if that is what you want. ",
				"Suppress with suppressWarnings(expr, classes = \"edi_lik_test_wald_fallback\")."
			),
			call = NULL,
			testing_type = testing_type,
			reason = reason
		)
	))
	invisible(TRUE)
}

# Explain a bootstrap p-value that is \code{NA} only because some replicates
# were non-finite (TODO-116 follow-up).
#
# v1.0.6-TODO-155: \code{compute_rand_bootstrap_two_sided_pval()} (default
# \code{na.rm = TRUE}) uses it too when called with \code{na.rm = FALSE}
# (\code{rand_bootstrap = TRUE}: its own wording, as
# na.rm = FALSE is not its default). The optional logical \code{valid} (one
# entry per draw) replaces \code{is.finite(boot_distr)} for studentized draws,
# which also need a finite positive standard error.
#
# Refs: DECISION-v1.0.7-TODO-234
#'
#' \code{compute_pval()} with \code{procedure = edi_bootstrap()} or
#' \code{edi_bootstrap(weights = "bayesian")} defaults to
#' \code{na.rm = FALSE} and returns \code{NA} if any replicate is non-finite,
#' while the matching confidence-interval methods always drop non-finite
#' replicates. Emits a classed warning \code{edi_bootstrap_nonfinite_na_warning}
#' (fields \code{n_nonfinite}, \code{n_total}) on every call that returns the NA,
#' once per call, saying how many replicates were non-finite and that
#' \code{na.rm = TRUE} would drop them. Never changes any returned value.
#' Silent while a resampling operation is active.
#'
#'
#' @keywords internal
#' @noRd
edi_warn_bootstrap_nonfinite_na_once = function(self, private, boot_distr, fn = "compute_bootstrap_two_sided_pval", rand_bootstrap = FALSE, valid = NULL) {
	if (!is.null(private$active_resampling_operation)) return(invisible(FALSE))
	boot_distr = as.numeric(boot_distr)
	if (is.null(valid)) valid = is.finite(boot_distr)
	k = sum(!valid)
	if (k == 0L) return(invisible(FALSE))
	# DECISION-v1.0.7-TODO-234 (a): every call that returns this NA warns, once per call.
	if (!edi_na_warning_first_in_call(self, paste0("edi_bootstrap_nonfinite_na_warning|", fn, "|", isTRUE(rand_bootstrap)))) return(invisible(FALSE))
	msg = if (isTRUE(rand_bootstrap)) paste0(
		class(self)[1L], ": ", edi_procedure_call_label(fn), " returned NA because ", k, " of ", length(valid),
		" null-distribution draws were non-finite and na.rm = FALSE returns NA if any draw is non-finite. ",
		"The default na.rm = TRUE drops them (subject to min_fraction_usable_samples). ",
		"Suppress with suppressWarnings(expr, classes = \"edi_bootstrap_nonfinite_na_warning\")."
	) else paste0(
		class(self)[1L], ": ", edi_procedure_call_label(fn), " returned NA because ", k, " of ", length(boot_distr),
		" bootstrap replicates were non-finite (na.rm = FALSE, the default, returns NA if any replicate is non-finite). ",
		"The bootstrap confidence interval drops non-finite replicates, so it can be finite for the same object; ",
		"na.rm = TRUE would drop them here too (with fewer usable replicates the result is less reliable). ",
		"Suppress with suppressWarnings(expr, classes = \"edi_bootstrap_nonfinite_na_warning\")."
	)
	warning(structure(
		class = c("edi_bootstrap_nonfinite_na_warning", "warning", "condition"),
		list(message = msg, call = NULL, n_nonfinite = k, n_total = length(valid))
	))
	invisible(TRUE)
}

#' Warn on every call (once per call) when a BCa CI or p-value is NA on the boundary
#'
#' Emits one classed warning (\code{edi_bootstrap_bca_boundary_warning}, fields
#' \code{B}, \code{type}, \code{reason}, \code{what} = \code{"interval"} or
#' \code{"p-value"}) on every public call, at most once per call, type and \code{what}
#' when the BCa adjusted probabilities land on the order-statistic boundary (reason ending in \code{adjustment_on_boundary}) while every
#' bootstrap draw is finite. Never changes any returned value. Silent while a
#' resampling operation is active.
#'
#' @keywords internal
#' @noRd
edi_warn_bca_boundary_once = function(self, private, B, type = "bca", reason, alpha = 0.05, what = "interval") {
	if (!is.null(private$active_resampling_operation)) return(invisible(FALSE))
	if (grepl("unstable_bias_or_acceleration$", as.character(reason)[1L])) {
		return(edi_warn_bca_unstable_once(self, private, B, type, reason, what))
	}
	if (!grepl("adjustment_on_boundary$", as.character(reason)[1L])) return(invisible(FALSE))
	# DECISION-v1.0.7-TODO-234 (a): every call that returns the NA warns, once per call (no per-object ledger).
	key = paste0("edi_bootstrap_bca_boundary_warning|", type, "/", what, ":", reason)
	if (!edi_na_warning_first_in_call(self, key)) return(invisible(FALSE))
	# v1.0.6-TODO-51: "increase B" is advice only when B is below the recommended 501. At
	# B >= 501 the boundary comes from the data (an extreme bias correction or acceleration),
	# not from too few order statistics, so recommending the B just used is wrong.
	advice = if (B < 501) {
		k = round(alpha / 2 * (B + 1), 1)
		paste0(": the nominal tail is only ~", k, " order statistics; increase B (>= 501 recommended) ",
			"or use type = \"percentile\". ")
	} else {
		paste0(": the bias correction and acceleration estimated from these data push the adjusted tail ",
			"onto the most extreme bootstrap draws, so a larger B will not fix it; use type = \"percentile\". ")
	}
	msg = paste0(
		class(self)[1L], ": BCa adjustment on the boundary at B = ", B, advice,
		"The returned ", what, " is NA. ",
		"Suppress with suppressWarnings(expr, classes = \"edi_bootstrap_bca_boundary_warning\")."
	)
	warning(structure(
		class = c("edi_bootstrap_bca_boundary_warning", "warning", "condition"),
		list(message = msg, call = NULL, B = B, type = type, reason = as.character(reason)[1L], what = what)
	))
	invisible(TRUE)
}

#' Warn on every call (once per call) when a BCa CI or p-value is NA because the bias correction or
#' acceleration is unstable
#'
#' \code{bca_ci_core()} / \code{bca_pval_core()} return NA with a reason ending in
#' \code{unstable_bias_or_acceleration} when \eqn{|z_0| > 2.5}, \eqn{|a| > 1}, either is
#' not finite, or the BCa denominator \eqn{1 - a(z_0 + z)} is (near) zero. Emits one
#' \code{edi_bootstrap_bca_unstable_warning} (fields \code{B}, \code{type}, \code{reason},
#' \code{what} = \code{"interval"} or \code{"p-value"}) per call, type and \code{what}.
#' Called through \code{edi_warn_bca_boundary_once()}, so it shares its "silent while a
#' resampling operation is active" guard. Never changes any returned value.
#'
#' @keywords internal
#' @noRd
edi_warn_bca_unstable_once = function(self, private, B, type = "bca", reason, what = "interval") {
	if (!is.null(private$active_resampling_operation)) return(invisible(FALSE))
	# DECISION-v1.0.7-TODO-234 (a): every call that returns the NA warns, once per call (no per-object ledger).
	if (!edi_na_warning_first_in_call(self, paste0("edi_bootstrap_bca_unstable_warning|", type, "/", what, ":", reason))) return(invisible(FALSE))
	msg = paste0(
		class(self)[1L], ": BCa bias correction or acceleration is unstable at B = ", B,
		" (the estimate lies in the far tail of the bootstrap draws, or the jackknife acceleration ",
		"is extreme), so the BCa adjustment is undefined; use type = \"percentile\". ",
		"The returned ", what, " is NA. ",
		"Suppress with suppressWarnings(expr, classes = \"edi_bootstrap_bca_unstable_warning\")."
	)
	warning(structure(
		class = c("edi_bootstrap_bca_unstable_warning", "warning", "condition"),
		list(message = msg, call = NULL, B = B, type = type, reason = as.character(reason)[1L], what = what)
	))
	invisible(TRUE)
}

# Number of subjects whose fitted constrained-binomial MLE sits on the
# parameter-space boundary (TODO-128 / TODO-179, v1.0.5)
#
#'
#' Log link: \eqn{\eta = X\beta \ge -(10^{-8} + margin)} (fitted probability
#' \eqn{\exp(\eta) = 1}); identity link: \eqn{\mu \ge 1 - (10^{-8} + margin)}
#' or \eqn{\mu \le 10^{-8} + margin}. The fitting kernels stop \code{1e-8}
#' short of the bound. Returns \code{NA_integer_} when the linear predictor
#' cannot be formed.
#'
#' @keywords internal
#' @noRd
edi_binomial_mle_n_on_boundary = function(X_fit, b, link = c("log", "identity"), margin = 1e-6) {
	link = match.arg(link)
	if (is.null(X_fit) || is.null(b)) return(NA_integer_)
	eta = tryCatch(as.numeric(as.matrix(X_fit) %*% as.numeric(b)), error = function(e) NULL)
	if (!length(eta) || anyNA(eta)) return(NA_integer_)
	edge = 1e-8 + margin
	as.integer(if (link == "log") sum(eta >= -edge) else sum(eta >= 1 - edge) + sum(eta <= edge))
}

# Warn once per object when a constrained-binomial MLE sits on the
# parameter-space boundary (TODO-128, v1.0.5)
#
#'
#' Called right after the full-data fit of \code{InferenceIncidLogBinomial}
#' (log link: \eqn{\exp(X\beta) \le 1}, bound at \eqn{\eta = 0}) and
#' \code{InferenceIncidBinomialIdentityRiskDiff} (identity link: bounds at
#' \eqn{\mu = 0} and \eqn{\mu = 1}). If any fitted linear predictor lies
#' within \code{margin} of a bound (the fitting kernels stop \code{1e-8}
#' short of it), the MLE is on the boundary, so the Wald and score standard
#' errors and intervals, which assume an interior maximum, may be
#' unreliable. Emits one classed warning
#' \code{edi_binomial_mle_boundary_warning} (fields \code{link},
#' \code{n_on_boundary}) at most once per inference object. Never changes any
#' returned value. Silent while a resampling operation is active.
#'
#' @keywords internal
#' @noRd
edi_warn_binomial_mle_boundary_once = function(self, private, X_fit, b, link = c("log", "identity"), margin = 1e-6) {
	if (!is.null(private$active_resampling_operation)) return(invisible(FALSE))
	if (isTRUE(private$cached_values$binomial_mle_boundary_warned)) return(invisible(FALSE))
	link = match.arg(link)
	n_on_boundary = edi_binomial_mle_n_on_boundary(X_fit, b, link, margin)
	if (is.na(n_on_boundary) || n_on_boundary == 0L) return(invisible(FALSE))
	private$cached_values$binomial_mle_boundary_warned = TRUE
	bound_txt = if (link == "log") "fitted probability exp(X b) = 1" else "fitted probability 0 or 1"
	# v1.0.5 TODO-179 (owner decision 2026-11-09): the log-link class returns NA
	# for its Wald p-value and interval at a boundary MLE (see
	# edi_log_binomial_wald_unavailable_at_boundary()).
	wald_txt = if (link == "log") {
		"The Wald p-value and confidence interval are NA here (the inverse information is too small at the boundary); score standard errors, p-values and confidence intervals assume an interior maximum and may be unreliable. "
	} else if (ncol(as.matrix(X_fit)) > 2L) {
		# DECISION-v1.0.7-TODO-7b: the covariate-adjusted identity-link Wald is NA here too
		# (edi_binomial_identity_wald_unavailable_at_boundary()).
		"The Wald p-value and confidence interval are NA here (the Wald standard error assumes an interior maximum); score standard errors, p-values and confidence intervals assume an interior maximum and may be unreliable. "
	} else {
		"Wald and score standard errors, p-values and confidence intervals assume an interior maximum and may be unreliable. "
	}
	msg = paste0(
		class(self)[1L], ": the maximum-likelihood estimate is on the boundary of the parameter space (",
		n_on_boundary, " subject(s) at ", bound_txt, "). ", wald_txt,
		"Consider bootstrap ",
		"(compute_ci(procedure = edi_bootstrap())) or likelihood-ratio (procedure = edi_asymp(test = \"lik_ratio\")) intervals. ",
		"Suppress with suppressWarnings(expr, classes = \"edi_binomial_mle_boundary_warning\")."
	)
	warning(structure(
		class = c("edi_binomial_mle_boundary_warning", "warning", "condition"),
		list(message = msg, call = NULL, link = link, n_on_boundary = n_on_boundary)
	))
	invisible(TRUE)
}

# Number of subjects whose fitted logistic probability is numerically 0 or 1
# (v1.0.6-TODO-63)
#
#'
#' Counts rows of \code{X_fit} with fitted probability
#' \eqn{\mathrm{plogis}(X\beta)} below \code{eps} or above \code{1 - eps},
#' i.e. \eqn{|X\beta| \ge \mathrm{qlogis}(1 - eps)} (about 18.4 at the default
#' \code{eps = 1e-8}). Under (quasi-)complete separation the maximum
#' likelihood estimate does not exist and the fitter stops with some fitted
#' probabilities on the edge. \code{glm()}'s check uses \code{eps = 10 *
#' .Machine$double.eps}, but the EDI fitters stop earlier (a fit separated on
#' treatment alone ends near \eqn{|X\beta| \approx 23}), so a looser edge is
#' used. Returns \code{NA_integer_} when the linear predictor cannot be formed.
#' \code{link = "probit"} uses \eqn{\Phi(X\beta)} instead,
#' i.e. \eqn{|X\beta| \ge \Phi^{-1}(1 - eps)} (about 5.6 at the default; a
#' probit fit separated on treatment alone ends near \eqn{|X\beta| \approx 7}).
#'
#' @keywords internal
#' @noRd
edi_logistic_n_fitted_extreme = function(X_fit, b, eps = 1e-8, link = c("logit", "probit")) {
	link = match.arg(link)
	if (is.null(X_fit) || is.null(b)) return(NA_integer_)
	eta = tryCatch(as.numeric(as.matrix(X_fit) %*% as.numeric(b)), error = function(e) NULL)
	if (!length(eta) || anyNA(eta)) return(NA_integer_)
	edge = if (link == "probit") stats::qnorm(1 - eps) else stats::qlogis(1 - eps)
	as.integer(sum(abs(eta) >= edge))
}

# Exact check for (quasi-)complete separation of binary or fractional data
# (v1.0.6-TODO-173)
#
#'
#' \code{edi_logistic_n_fitted_extreme()} is a screen, not a test: one
#' high-leverage subject can have a fitted probability within 1e-8 of 0 or 1
#' in a fit whose MLE exists. This function decides separation from the data
#' alone. The binary-response MLE (and the independence GEE solution) fails
#' to exist iff there is a direction \eqn{d} with \eqn{x_i^\top d \ge 0} for
#' every \eqn{y_i > 0}, \eqn{x_i^\top d \le 0} for every \eqn{y_i < 1}, and
#' \eqn{Xd \ne 0} (Albert and Anderson 1984; a fractional \eqn{0 < y_i < 1}
#' imposes both, i.e. \eqn{x_i^\top d = 0}). With \eqn{A} the stacked rows
#' \eqn{x_i} (\eqn{y_i > 0}) and \eqn{-x_i} (\eqn{y_i < 1}), Stiemke's lemma
#' says no such \eqn{d} exists iff \eqn{A^\top\lambda = 0} for some
#' \eqn{\lambda > 0}, i.e. (scaling to \eqn{\lambda \ge 1}) iff the
#' nonnegative least-squares problem \eqn{\min_{\mu \ge 0}
#' \|A^\top\mu + A^\top 1\|} has residual 0. That NNLS is solved by
#' Lawson-Hanson after scaling the rows of \eqn{A} to unit length (which does
#' not change separation). Rank-deficient \code{X} is fine. Agrees with the
#' Konis (2007) linear program on 3,200 random fixtures (complete,
#' quasi-complete, overlapping, fractional). Returns \code{TRUE} (separated),
#' \code{FALSE} (MLE exists) or \code{NA} when the inputs are unusable.
#'
#' @keywords internal
#' @noRd
edi_binary_data_separated = function(X, y, tol = 1e-7) {
	X = tryCatch(as.matrix(X), error = function(e) NULL)
	y = suppressWarnings(as.numeric(y))
	if (is.null(X) || !length(y) || nrow(X) != length(y) || !ncol(X) || any(!is.finite(X)) || any(!is.finite(y))) return(NA)
	if (any(y < 0 | y > 1)) return(NA)
	A = rbind(X[y > 0, , drop = FALSE], -X[y < 1, , drop = FALSE])
	row_norm = sqrt(rowSums(A^2))
	A = A[row_norm > 0, , drop = FALSE] / row_norm[row_norm > 0]
	if (!nrow(A)) return(FALSE)
	M = t(A)
	edi_nnls_residual_positive(M, -rowSums(M), tol)
}

# Lawson-Hanson nonnegative least squares: TRUE when min_{x >= 0} ||M x - target|| > 0, i.e. target is not in the
# cone of M's columns.
edi_nnls_residual_positive = function(M, target, tol = 1e-7) {
	m = ncol(M)
	scale_tol = tol * max(1, sqrt(sum(target^2)))
	maxit = 3L * (m + nrow(M)) + 30L
	x = numeric(m)
	passive = logical(m)
	grad = drop(crossprod(M, target))
	it = 0L
	while (any(!passive & grad > scale_tol) && it < maxit) {
		it = it + 1L
		passive[which.max(ifelse(passive, -Inf, grad))] = TRUE
		repeat {
			it = it + 1L
			z = numeric(m)
			cf = edi_lm_fit(M[, passive, drop = FALSE], target)$coefficients
			cf[is.na(cf)] = 0
			z[passive] = cf
			if (all(z[passive] > 0) || it >= maxit) break
			q = passive & z <= 0
			alpha = min(x[q] / (x[q] - z[q]))
			x = x + alpha * (z - x)
			passive = passive & x > 1e-15
			x[!passive] = 0
			if (!any(passive)) break
		}
		x = pmax(z, 0)
		grad = drop(crossprod(M, target - M %*% x))
	}
	sqrt(sum((M %*% x - target)^2)) > scale_tol
}

# v1.0.7-TODO-287: does the TREATMENT coefficient diverge? The check above asks for any separating direction d; this one
# asks for one with d_j != 0, so a covariate that separates on its own (treatment effect finite) is not flagged.
# `lower` / `upper` list the rows (of the linear predictor's design matrix) whose predictor the likelihood does not
# penalize for rising / falling: a separating d has lower %*% d >= 0 and upper %*% d <= 0 (a row in both is held fixed).
# By Farkas' lemma a d with s d_j > 0 (s = 1 or -1) exists iff -s e_j is not a nonnegative combination of the rows of
# A = rbind(lower, -upper), one nonnegative least-squares problem per sign. A random intercept does not matter: along d
# the conditional likelihood rises for every value of it, so the integrated likelihood rises too. This is a proof from
# the data, not a ceiling on the fitted coefficient; no threshold on its size is used.
edi_coefficient_separated = function(lower, upper, j, tol = 1e-7) {
	A = rbind(lower, -upper)
	if (!ncol(A) || any(!is.finite(A))) return(NA)
	# rescaling columns and rows changes neither the signs nor which coefficients are zero
	col_max = apply(abs(A), 2L, max)
	A = sweep(A, 2L, ifelse(col_max > 0, col_max, 1), "/")
	row_norm = sqrt(rowSums(A^2))
	A = A[row_norm > 0, , drop = FALSE] / row_norm[row_norm > 0]
	if (!nrow(A)) return(FALSE)
	A = unique(A)
	e_j = replace(numeric(ncol(A)), j, 1)
	edi_nnls_residual_positive(t(A), -e_j, tol) || edi_nnls_residual_positive(t(A), e_j, tol)
}

# The rows of edi_coefficient_separated() per model. X holds the intercept except for "ordinal" (cutpoints); `y` is the
# count, the 1-based or any ordered category, or for "survival" the event indicator (0 = right-censored).
#   poisson:  exp(-mu) rises as mu falls, so a zero count lets the predictor fall; a positive count holds it.
#   survival: a censored time's S(t) rises as the predictor (log time) rises; an event holds it.
#   ordinal:  cumulative link; category k holds cut_k - x'b from below and cut_(k-1) - x'b from above.
edi_treatment_separated = function(X, y, j, model = c("poisson", "survival", "ordinal")) {
	model = match.arg(model)
	X = tryCatch(as.matrix(X), error = function(e) NULL)
	if (is.null(X) || nrow(X) != length(y) || anyNA(y)) return(NA)
	if (identical(model, "poisson")) return(edi_coefficient_separated(X[y > 0, , drop = FALSE], X, j))
	if (identical(model, "survival")) return(edi_coefficient_separated(X, X[y != 0, , drop = FALSE], j))
	level = match(y, sort(unique(y)))
	K = max(level)
	if (K < 2L) return(NA)
	X = sweep(X, 2L, colMeans(X)) # the cutpoints absorb a shift of a covariate
	cut_rows = function(rows, cut) cbind(diag(K - 1L)[cut, , drop = FALSE], -X[rows, , drop = FALSE])
	top = which(level < K); bottom = which(level > 1L)
	edi_coefficient_separated(cut_rows(top, level[top]), cut_rows(bottom, level[bottom] - 1L), K - 1L + j)
}

# In the proportional-odds model (McCullagh 1980, doi:10.1111/j.2517-6161.1980.tb01109.x),
# each observed category has probability F(upper) - F(lower). A separating
# direction can move finite upper bounds up and finite lower bounds down,
# with at least one strict move. Conversely, a diverging sequence with
# likelihood bounded away from zero must keep each finite upper bound
# bounded below and lower bound bounded above. Its limiting normalized
# direction satisfies these signs, after removing null directions.
# Each observed middle category also imposes the ordering of its two
# cutpoint increments, so the adjacent constraints suffice. Use a column
# per cutpoint and one shared slope across all these binary inequalities.
edi_ordinal_cumulative_data_separated = function(X, y) {
	if (is.null(X) || anyNA(y)) return(NA)
	level = match(y, sort(unique(y)))
	K = length(unique(level))
	if (K < 2L || nrow(X) != length(level)) return(NA)
	upper = which(level < K)
	lower = which(level > 1L)
	cut = c(level[upper], level[lower] - 1L)
	# Center and scale the covariate columns first. Every stacked row has exactly one cutpoint indicator, so the
	# constant is in their span: centering leaves the column space, and so the verdict, unchanged, as does a
	# positive rescaling of a column. Without it the row normalization in edi_binary_data_separated() let a
	# covariate with a large mean (x + 100) swamp the indicators and report separation on data that are not
	# separated (the ordinal classes' uncentred-covariate fixture, v1.0.6-TODO-107 follow-up).
	X = as.matrix(X)
	if (ncol(X)) {
		X = sweep(X, 2L, colMeans(X))
		sds = sqrt(colSums(X^2) / max(1L, nrow(X) - 1L))
		ok = is.finite(sds) & sds > 0
		if (any(ok)) X[, ok] = sweep(X[, ok, drop = FALSE], 2L, sds[ok], "/")
	}
	stack = cbind(diag(K - 1L)[cut, , drop = FALSE], X[c(upper, lower), , drop = FALSE])
	edi_binary_data_separated(stack, c(rep(1L, length(upper)), rep(0L, length(lower))))
}

# Warn once per object when a logistic fit shows (quasi-)complete separation
# (v1.0.6-TODO-63)
#
# Called right after a full-data logistic fit is accepted. If any fitted
# probability is numerically 0 or 1 (see
# \code{edi_logistic_n_fitted_extreme()}), the data are (quasi-)completely
# separated: the MLE does not exist, the reported coefficient is wherever the
# fitter stopped, and Wald standard errors, p-values and intervals are not
# meaningful. This is the condition \code{glm()} reports as "fitted
# probabilities numerically 0 or 1 occurred". Emits one classed warning
# \code{edi_logistic_separation_warning} (fields \code{n_extreme},
# \code{n}) at most once per inference object. Never changes any returned
# value. Silent while a resampling operation is active, so resampling inner
# loops never repeat it. \code{advice}, when given, replaces the default
# "Consider ..." sentence (v1.0.6-TODO-72: the KK GEE classes, which have no
# likelihood-ratio test and return NA Wald results under separation).
# \code{link = "probit"} (v1.0.6-TODO-73, \code{InferenceIncidProbitRegr})
# checks \eqn{\Phi(X\beta)} instead; the warning keeps the class
# \code{edi_logistic_separation_warning} for every binary link (one class to
# catch or suppress) and carries the link in its \code{link} field.
#
#'
#'
#' @keywords internal
#' @noRd
edi_warn_logistic_separation_once = function(self, private, X_fit, b, eps = 1e-8, advice = NULL, link = c("logit", "probit")) {
	link = match.arg(link)
	if (!is.null(private$active_resampling_operation)) return(invisible(FALSE))
	if (isTRUE(private$cached_values$logistic_separation_warned)) return(invisible(FALSE))
	n_extreme = edi_logistic_n_fitted_extreme(X_fit, b, eps, link = link)
	if (is.na(n_extreme) || n_extreme == 0L) return(invisible(FALSE))
	n = nrow(as.matrix(X_fit))
	edi_warn_separation_once(self, private, paste0(
		"fitted probabilities numerically 0 or 1 occurred (", n_extreme, " of ", n, " subject(s))"
	), link, advice, n_extreme, n)
}

# estimate_na = TRUE: the caller reports the estimate as NA (no fit to report), so the message says so instead of
# "the reported estimate is where the fitter stopped" (v1.1.0-TODO-302: KK GEE without the geepack fallback).
edi_warn_separation_once = function(self, private, detail, link, advice = NULL, n_extreme = NA_integer_, n = NA_integer_,
		estimate_na = FALSE) {
	if (!is.null(private$active_resampling_operation)) return(invisible(FALSE))
	if (isTRUE(private$cached_values$logistic_separation_warned)) return(invisible(FALSE))
	private$cached_values$logistic_separation_warned = TRUE
	msg = paste0(
		class(self)[1L], ": ", detail,
		"; the data look (quasi-)completely separated, so the maximum-likelihood estimate does not exist ",
		if (isTRUE(estimate_na)) "and the estimate is returned as NA. Wald standard errors, p-values and confidence "
		else "and the reported estimate is where the fitter stopped. Wald standard errors, p-values and confidence ",
		"intervals are not meaningful here. ",
		if (length(advice) && nzchar(advice[1L])) paste0(advice[1L], " ") else paste0(
			"Consider a likelihood-ratio test (procedure = edi_asymp(test = \"lik_ratio\")), ",
			"a randomization test (compute_pval(procedure = edi_randomization())), an exact incidence method, or fewer covariates. "
		),
		"Suppress with suppressWarnings(expr, classes = \"edi_logistic_separation_warning\")."
	)
	warning(structure(
		class = c("edi_logistic_separation_warning", "warning", "condition"),
		list(message = msg, call = NULL, n_extreme = n_extreme, n = n, link = link)
	))
	invisible(TRUE)
}

# A Poisson separating direction leaves the predictor unchanged on
# positive rows and decreases it on at least one zero row. The fractional
# response puts both inequalities on positive rows in the shared solver.
edi_poisson_wald_separated = function(X, y, b, eps = 1e-8) {
	if (is.null(X) || length(b) != ncol(X) || any(!is.finite(b))) return(FALSE)
	saw_boundary = any(drop(X %*% b)[y == 0] < log(eps))
	isTRUE(saw_boundary) && isTRUE(edi_binary_data_separated(X, ifelse(y > 0, 0.5, 0)))
}

count_arm_without_events = function(y, w) sum(y[w == 1], na.rm = TRUE) <= 0 || sum(y[w == 0], na.rm = TRUE) <= 0

COUNT_ARM_WITHOUT_EVENTS_DETAIL = paste0("One arm has no events, so the rate ratio is estimated as 0 or infinite and its log has no finite ",
	"estimate. Use a randomization test (compute_pval(procedure = edi_randomization())) or, where the class offers it, a ",
	"likelihood-ratio test (procedure = edi_asymp(test = \"lik_ratio\")).")

# TRUE when `private`'s class estimates a log rate ratio on count data (EDI_INFERENCE_ESTIMAND_TAGS) and one arm has no events.
edi_count_log_ratio_arm_without_events = function(self, private) {
	if (!identical(private$des_obj_priv_int$response_type, "count")) return(FALSE)
	tag = unlist(EDI_INFERENCE_ESTIMAND_TAGS[intersect(class(self), names(EDI_INFERENCE_ESTIMAND_TAGS))], use.names = FALSE)[1L]
	if (is.null(tag) || is.na(tag) || !startsWith(tag, "log_rate_ratio")) return(FALSE)
	y = as.numeric(private$y); w = as.numeric(private$w)
	length(y) > 0L && length(y) == length(w) && any(w == 1) && any(w == 0) && count_arm_without_events(y, w)
}

# Procedures that read the finite value where the fitter stopped (about -21 or 21) as an estimate, so they are refused when
# an arm has no events (v1.0.7-TODO-290). Every resample of units keeps the empty arm empty, so all bootstrap, subsampling and
# jackknife replicates sit at the same boundary value: these p-values were below 0.05 on every null data set tried, and the
# gradient statistic multiplies the score by that value. Likelihood-ratio, score, parametric-bootstrap and randomization
# p-values compare with a distribution computed under the null and stay. So does the bootstrap-randomization p-value at
# delta = 0; its interval does not, because a multiplicative shift never moves a zero count.
edi_count_arm_without_events_refuses = function(call) {
	spec = call$spec
	args = spec$args
	switch(spec$family,
		bootstrap = , subsampling = , jackknife = TRUE,
		wald = !identical(call$verb, "se") || inherits(args$se, "edi_spec"),
		asymp = isTRUE(args$test %in% c("gradient", "wald")),
		rand_bootstrap = identical(call$verb, "ci") || !isTRUE(all.equal(as.numeric(call$delta %||% 0), 0)),
		FALSE)
}

# Whether compute_estimate() gives a number, asked without its warnings and without using up the once-per-object one below.
edi_reports_finite_estimate_quietly = function(self, private) {
	warned = private$count_arm_without_events_warned
	on.exit(private$count_arm_without_events_warned <- warned, add = TRUE)
	est = tryCatch(suppressWarnings(suppressMessages(as.numeric(self$compute_estimate(estimate_only = TRUE)))), error = function(e) NA_real_)
	length(est) >= 1L && is.finite(est[1L])
}

# Once per object, not inside resampling: the reported estimate is a boundary value.
edi_warn_count_arm_without_events_once = function(self, private, estimate) {
	if (!is.null(private$active_resampling_operation) || isTRUE(private$count_arm_without_events_warned)) return(invisible(FALSE))
	if (length(estimate) != 1L || !is.finite(estimate) || !identical(edi_effective_estimand(private), "conditional")) return(invisible(FALSE))
	if (!edi_count_log_ratio_arm_without_events(self, private)) return(invisible(FALSE))
	private$count_arm_without_events_warned = TRUE
	warning(structure(class = c("edi_count_arm_without_events_warning", "warning", "condition"), list(
		message = paste0(class(self)[1L], ": the reported estimate (", format(signif(as.numeric(estimate), 4)),
			") is only where the fitter stopped. ", COUNT_ARM_WITHOUT_EVENTS_DETAIL,
			" Suppress with suppressWarnings(expr, classes = \"edi_count_arm_without_events_warning\")."),
		call = NULL)))
	invisible(TRUE)
}

# v1.0.7-TODO-186: why a log-link count model has no Wald inference for treatment, or NULL. With no events in one arm the
# rate ratio's estimate is 0 or infinite; IRLS stops near -21 on the log scale, and the sandwich there leaves out that
# arm's uncertainty (an interval such as [-21.7, -20.2] and p = 0 on null data). Separation of the covariates alone keeps
# a finite treatment coefficient and its Wald result.
edi_poisson_treatment_na_reason = function(X, y, w, b, j) {
	if (count_arm_without_events(y, w)) return("count_arm_without_events")
	if (length(b) >= j && is.finite(b[j]) && abs(b[j]) > POISSON_WARM_START_COEF_EDGE && edi_poisson_wald_separated(X, y, b)) return("count_treatment_effect_separated")
	NULL
}

edi_warn_modified_poisson_separation_once = function(self, private) {
	edi_warn_separation_once(self, private, "a separating direction drives fitted means to zero",
		link = "poisson_log", advice = "Consider a randomization test or an exact incidence method.")
}

# Warn once per object when the hardened refit drops a covariate
# (v1.0.6-TODO-92)
#
# \code{reason} is \code{"coefficient_diverged"} (some coefficient of the
# full-rank fit was non-finite or beyond \code{max_abs_reasonable_coef}, as
# under (quasi-)complete separation; \code{diverged} names those columns,
# which need not be the dropped ones: the loop drops covariates from the end
# of the QR pivot until the fit is usable),
# \code{"full_fit_unusable"} (the full-rank fit failed or was rejected by the
# class's fit checks for another reason, e.g. no usable standard error),
# \code{"treatment_only_fallback"} (every covariate was dropped after the
# covariate-adjusted fit failed), or \code{"aliased_on_positive_rows"}
# (zero-augmented count classes, v1.0.6-TODO-140: count-part covariates
# aliased on the rows with a positive count, dropped as \code{glm} drops
# aliased columns). Emits one classed warning
# \code{edi_covariate_dropped_warning} (fields \code{dropped}, \code{reason},
# \code{diverged}) at most once per inference object, never inside a
# resampling operation, and never changes any returned value.
#
#'
#' The hardened fitting paths (\code{fit_with_hardened_qr_column_dropping()}
#' and the g-computation drop loops) first drop columns that are linearly
#' dependent (QR rank) and then, if the fit on the remaining full-rank design
#' is still unusable, drop further covariates one at a time and refit. Only
#' that second kind of drop changes the model the user asked for, so only it
#' warns: \code{dropped} are the covariate columns removed beyond the QR rank
#' set. Plain collinearity drops do not warn (they are routine with factor
#' dummies or a strata column already in the design, and the dropped column
#' carries no information the kept ones lack).
#'
#'
#' @keywords internal
#' @noRd
edi_warn_covariate_dropped_once = function(self, private, dropped, reason = c("coefficient_diverged", "full_fit_unusable", "treatment_only_fallback", "aliased_on_positive_rows"), diverged = character(), every_call = FALSE) {
	reason = match.arg(reason)
	if (!is.null(private$active_resampling_operation)) return(invisible(FALSE))
	# every_call = TRUE (DECISION-v1.0.7-TODO-235, InferenceCountRobustPoisson's point-fit drop):
	# once per public call instead of once per object.
	if (!every_call && isTRUE(private$cached_values$covariate_dropped_warned)) return(invisible(FALSE))
	dropped = setdiff(as.character(dropped), c("(Intercept)", "treatment", ""))
	if (!length(dropped)) return(invisible(FALSE))
	if (every_call && !edi_na_warning_first_in_call(self, "edi_covariate_dropped_warning|every_call")) return(invisible(FALSE))
	diverged = as.character(diverged)
	if (!every_call) private$cached_values$covariate_dropped_warned = TRUE
	cap = suppressWarnings(as.numeric(private$max_abs_reasonable_coef))
	cap_txt = if (length(cap) == 1L && is.finite(cap)) paste0(" (max_abs_reasonable_coef = ", format(cap), ")") else ""
	why = switch(reason,
		coefficient_diverged = paste0(
			"the fit with all covariates had non-finite or implausibly large coefficients", cap_txt,
			if (length(diverged)) paste0(" for ", paste(diverged, collapse = ", ")) else "",
			", which usually means (quasi-)complete separation"
		),
		full_fit_unusable = "the fit with all covariates failed or did not pass the fit checks (e.g. no convergence or no usable standard error)",
		treatment_only_fallback = "the covariate-adjusted fit failed, so the treatment-only model was fit instead",
		aliased_on_positive_rows = paste0(
			"they are aliased (constant, or a linear combination of the intercept, treatment and earlier ",
			"columns) on the rows with a positive count, which alone determine the count-part coefficients; ",
			"as glm does with aliased columns, they are left out of the count part"
		)
	)
	msg = paste0(
		class(self)[1L], ": dropped covariate(s) ", paste(dropped, collapse = ", "),
		" and refit because ", why, ". The reported results are for the reduced model. ",
		"Suppress with suppressWarnings(expr, classes = \"edi_covariate_dropped_warning\")."
	)
	warning(structure(
		class = c("edi_covariate_dropped_warning", "warning", "condition"),
		list(message = msg, call = NULL, dropped = dropped, reason = reason, diverged = diverged)
	))
	invisible(TRUE)
}

#' Covariate-drop warning for the g-computation drop loops
#'
#' \code{fit} is the accepted fit from a g-computation
#' \code{fit_*_with_sandwich()} loop, which records the QR-rank column names
#' and coefficients of its first fit (\code{qr_rank_colnames},
#' \code{qr_rank_coefficients}). Covariates in that rank set but not in
#' \code{colnames(fit$X)} were dropped by the loop; with
#' \code{treatment_only_fallback = TRUE} every covariate of \code{X_full} was.
#' Calls \code{edi_warn_covariate_dropped_once()}.
#'
#' @keywords internal
#' @noRd
edi_warn_gcomp_covariate_drop = function(self, private, X_full, fit, treatment_only_fallback = FALSE) {
	if (!is.null(private$active_resampling_operation)) return(invisible(FALSE))
	if (isTRUE(private$cached_values$covariate_dropped_warned)) return(invisible(FALSE))
	if (is.null(fit) || is.null(fit$X)) return(invisible(FALSE))
	if (isTRUE(treatment_only_fallback)) {
		return(edi_warn_covariate_dropped_once(self, private, setdiff(colnames(X_full), colnames(fit$X)), "treatment_only_fallback"))
	}
	rank_cols = fit$qr_rank_colnames
	if (is.null(rank_cols)) return(invisible(FALSE))
	dropped = setdiff(rank_cols, colnames(fit$X))
	if (!length(dropped)) return(invisible(FALSE))
	cls = edi_classify_hardened_drop(list(b = fit$qr_rank_coefficients), rank_cols, private$max_abs_reasonable_coef)
	edi_warn_covariate_dropped_once(self, private, dropped, cls$reason, cls$diverged)
}

#' Reason and diverged columns for a hardened drop
#'
#' Reads the coefficients of the rejected full-rank fit (\code{b},
#' \code{coefficients}, \code{beta} or \code{coef}) and reports
#' \code{"coefficient_diverged"} with the offending column names when any is
#' non-finite or beyond \code{max_abs} (when \code{max_abs} is a finite
#' number), else \code{"full_fit_unusable"}.
#'
#' @keywords internal
#' @noRd
edi_classify_hardened_drop = function(fit, col_names, max_abs = NULL) {
	coefs = NULL
	if (is.list(fit)) {
		for (nm in c("b", "coefficients", "beta", "coef")) {
			v = tryCatch(fit[[nm]], error = function(e) NULL)
			if (is.numeric(v) && length(v)) { coefs = as.numeric(v); break }
		}
	}
	if (is.null(coefs)) return(list(reason = "full_fit_unusable", diverged = character()))
	cap = suppressWarnings(as.numeric(max_abs))
	has_cap = length(cap) == 1L && is.finite(cap)
	bad = !is.finite(coefs) | (if (has_cap) abs(coefs) > cap else FALSE)
	if (!any(bad)) return(list(reason = "full_fit_unusable", diverged = character()))
	nms = if (length(col_names) == length(coefs)) as.character(col_names)[bad] else character()
	list(reason = "coefficient_diverged", diverged = nms)
}

#' Resampling procedure that owns a failure reason
#'
#' Maps a resampling-failure reason string to the procedure it belongs to
#' (\code{"bootstrap"}, \code{"bayesian_bootstrap"}, \code{"param_bootstrap"},
#' \code{"lik_ratio_bootstrap"}, \code{"lik_ratio_bootstrap_ci"}, \code{"rand_bootstrap"},
#' \code{"rand_bootstrap_ci"}). Returns \code{NULL} for reasons that describe
#' a failure of the primary fit itself (unavailable original estimate or
#' original standard error) and for reasons outside the core
#' bootstrap-family procedures.
#'
#' @keywords internal
#' @noRd
edi_resampling_procedure_for_reason = function(reason) {
	reason = as.character(reason)[1L]
	if (is.na(reason)) return(NULL)
	# Before the primary-fit rule: "lik_ratio_bootstrap_ci_pval_at_estimate_unavailable" is the
	# LR-bootstrap p-value failing at a finite estimate (the CI returns early on a non-finite
	# one), a failure of the interval, not of the primary fit (v1.0.6-TODO-151).
	if (grepl("^lik_ratio_bootstrap_ci_", reason)) return("lik_ratio_bootstrap_ci")
	if (grepl("(^|_)(estimate|original_standard_error)_unavailable$", reason)) return(NULL)
	if (grepl("^rand_bootstrap_ci_", reason)) return("rand_bootstrap_ci")
	if (grepl("^rand_ci_", reason)) return("rand_ci")
	if (grepl("^rand_bootstrap_", reason)) return("rand_bootstrap")
	if (grepl("^lik_ratio_bootstrap_", reason)) return("lik_ratio_bootstrap")
	if (grepl("^param_bootstrap_", reason)) return("param_bootstrap")
	if (grepl("^bayesian_bootstrap_", reason)) return("bayesian_bootstrap")
	if (grepl("^bootstrap_", reason)) return("bootstrap")
	if (grepl("^dep_cens_transform_bootstrap_", reason)) return("bootstrap")
	if (grepl("^kk_count_gee_jackknife_", reason)) return("jackknife")
	if (grepl("^jackknife_(too_few_positive_risk_ratio_estimates|log_risk_ratio_(standard_error|null)_unavailable)$", reason)) return("jackknife")
	if (grepl("^subsampling_", reason)) return("subsampling")
	if (grepl("^randomization_", reason)) return("randomization")
	if (grepl("^m_out_of_n_", reason)) return("m_out_of_n")
	# Likelihood tests (2026-10-22, TODO-116 lik-test stage): a failed score /
	# gradient / LR / Bartlett test or test-inversion CI is a failure of that
	# test, owned by the procedure named after the testing type. "wald_*"
	# reasons are deliberately not mapped (a failed Wald test is the primary
	# fit failing). Shared reasons ("test_inversion_confidence_interval_
	# unavailable", "*likelihood_test_spec_unavailable") carry no testing type
	# and are routed with an explicit `procedure = edi_lik_test_procedure(.)`.
	lik = regmatches(reason, regexec("^(lik_ratio_bartlett_approx|lik_ratio_bartlett_exact|score|gradient|lik_ratio)_(test_unavailable|confidence_interval_unavailable|ci_inversion_failed)$", reason))[[1L]]
	if (length(lik) == 3L) return(lik[2L])
	if (grepl("^dep_cens_transform_score_", reason)) return("score")
	if (grepl("^dep_cens_transform_lik_ratio_", reason)) return("lik_ratio")
	NULL
}

#' Procedure name for a likelihood testing type
#'
#' Returns \code{testing_type} when it names a likelihood test (score,
#' gradient, lik_ratio, or a Bartlett-corrected LR) and \code{NULL} otherwise
#' (Wald, unknown, NULL), so a Wald failure is never reclassified away from the
#' primary fit.
#'
#' @keywords internal
#' @noRd
edi_lik_test_procedure = function(testing_type) {
	tt = as.character(testing_type %||% NA_character_)[1L]
	if (!is.na(tt) && tt %in% c("score", "gradient", "lik_ratio", "lik_ratio_bartlett_approx", "lik_ratio_bartlett_exact")) tt else NULL
}

#' Record a bootstrap-family procedure failure without wiping the Wald state
#'
#' A failing resampling procedure (bootstrap, Bayesian bootstrap, parametric /
#' LR-calibrated bootstrap, randomization bootstrap and its CI) used to call
#' \code{cache_nonestimable_se()} / \code{cache_nonestimable_estimate()},
#' wiping a perfectly valid Wald estimate/SE and flipping
#' \code{is_nonestimable()}. When the reason belongs to such a procedure AND
#' the primary fit is currently valid (finite cached estimate, SE finite or not
#' yet computed, not already nonestimable) only
#' \code{cached_values$procedure_failure_reason[[procedure]]} is written.
#' Otherwise (primary fit already invalid, or an unrecognised reason) the
#' historical nonestimable behaviour is kept so a real primary failure is
#' never masked.
#'
#' @keywords internal
#' @noRd
edi_record_procedure_failure = function(self, private, reason, stage = c("se", "estimate"), procedure = NULL) {
	stage = match.arg(stage)
	reason = as.character(reason)[1L]
	proc = edi_resampling_procedure_for_reason(reason)
	# Explicit owner for reasons shared across procedures (e.g. the risk-ratio
	# pivot's "resampling_too_few_finite_estimates"); primary-fit reasons
	# (proc == NULL) are never reclassified.
	if (is.null(proc) && !is.null(procedure) && !is.na(reason) &&
		!grepl("(^|_)(estimate|original_standard_error)_unavailable$", reason)) proc = procedure
	cv = private$cached_values
	# Wald estimate not computed yet (e.g. a parametric bootstrap run first on a
	# fresh object): compute it so a procedure failure is not mistaken for a
	# primary failure.
	if (!is.null(proc) && is.null(cv$beta_hat_T)) {
		tryCatch(suppressWarnings(self$compute_estimate()), error = function(e) NULL)
		cv = private$cached_values
	}
	est = suppressWarnings(as.numeric(cv$beta_hat_T))
	se = suppressWarnings(as.numeric(cv$s_beta_hat_T))
	wald_ok = !is.null(proc) && !isTRUE(cv$nonestimable) &&
		length(est) == 1L && is.finite(est) &&
		(length(se) == 0L || (length(se) == 1L && is.finite(se)))
	if (wald_ok) private$cache_procedure_failure(proc, reason)
	else if (identical(stage, "se")) private$cache_nonestimable_se(reason)
	else private$cache_nonestimable_estimate(reason)
	invisible(NULL)
}

#' Forget a stale procedure failure before the procedure re-runs
#' @keywords internal
#' @noRd
edi_clear_procedure_failure = function(private, procedure) {
	pf = private$cached_values$procedure_failure_reason
	if (is.list(pf) && !is.null(pf[[procedure]])) {
		pf[[procedure]] = NULL
		private$cached_values$procedure_failure_reason = pf
	}
	invisible(NULL)
}

# Once per public call, never once per object (DECISION-v1.0.7-TODO-234, owner ruling 2026-11-29, option (a))
#
# Every public call that returns an NA estimate, CI, p-value or SE warns on that
# call, every time: no NA warning keeps an "already warned" flag on the object.
# One public call must still not repeat the same warning when its internals hit
# the NA twice (compute_asymp_confidence_interval() calling compute_estimate(),
# a CI search calling a p-value), so the dedup is call-scoped: the key is
# remembered in the evaluation frame of the outermost method of this object on
# the call stack, and is forgotten when that call returns. Returns TRUE when
# the warning keyed \code{key} has not yet been raised in the current call (and
# marks it raised), FALSE otherwise. With no method of \code{self} on the stack
# (a helper called directly) it always returns TRUE.
#
#' @keywords internal
#' @noRd
edi_na_warning_call_frame = function(self) {
	if (is.null(self)) return(NULL)
	n = sys.nframe() - 1L
	if (n < 1L) return(NULL)
	for (i in seq_len(n)) {
		env = tryCatch(environment(sys.function(i)), error = function(e) NULL)
		if (is.environment(env) && identical(get0("self", envir = env, inherits = FALSE), self)) return(sys.frame(i))
	}
	NULL
}

#' @keywords internal
#' @noRd
edi_na_warning_first_in_call = function(self, key) {
	frame = edi_na_warning_call_frame(self)
	if (is.null(frame)) return(TRUE)
	seen = get0(".edi_na_warnings_raised_in_call", envir = frame, inherits = FALSE) %||% character()
	if (key %in% seen) return(FALSE)
	assign(".edi_na_warnings_raised_in_call", c(seen, key), envir = frame)
	TRUE
}

# Warn that a public method is returning NA for a recorded reason
# (v1.0.6-TODO-67, the v1.0.6-TODO-54 rule)
#
#'
#' Call it right where a public method records a reason
#' (\code{cache_procedure_failure()} / \code{edi_record_procedure_failure()})
#' and hands the caller \code{NA}, so the user sees why instead of a silent
#' \code{NA}. Emits one warning of class \code{warning_class} (default
#' \code{edi_procedure_na_warning}) with fields \code{procedure} and
#' \code{reason}. Never changes any returned value or recorded state. Silent
#' while a resampling operation is active
#' (\code{private$active_resampling_operation}), so replicate fits in
#' bootstrap, jackknife or randomization inner loops never repeat it.
#'
#' @keywords internal
#' @noRd
edi_warn_procedure_na = function(self, private, procedure, reason, detail = NULL, warning_class = "edi_procedure_na_warning") {
	if (!is.null(private$active_resampling_operation)) return(invisible(FALSE))
	reason = as.character(reason)[1L]
	cls = unique(c(warning_class, "edi_procedure_na_warning"))
	if (!edi_na_warning_first_in_call(self, paste(cls[1L], procedure, reason, sep = "|"))) return(invisible(FALSE))
	msg = paste0(
		class(self)[1L], ": ", edi_procedure_display(procedure), " returned NA (reason: ", reason, ").",
		if (length(detail) && nzchar(detail)) paste0(" ", detail) else "",
		" Suppress with suppressWarnings(expr, classes = \"", cls[1L], "\")."
	)
	warning(structure(
		class = c(cls, "warning", "condition"),
		list(message = msg, call = NULL, procedure = procedure, reason = reason)
	))
	invisible(TRUE)
}

# Refs: DECISION-v1.0.7-TODO-234
#' The NA a Wald confidence interval or p-value returns when its standard
#' error is unavailable
#'
#' "If the user wants wald, we should always give wald": a Wald path whose
#' standard error is missing returns \code{NA}, never another procedure (several
#' classes used to substitute the nonparametric bootstrap). Records the reason
#' under \code{procedure_failure_reason$wald} and warns on every public call that
#' returns it, once per call (class \code{edi_wald_unavailable_warning}, also an
#' \code{edi_procedure_na_warning}; silent inside resampling).
#' Returns a named \code{c(NA, NA)} interval when
#' \code{alpha} is given, else \code{NA_real_}.
#'
#' @keywords internal
#' @noRd
edi_wald_unavailable_na = function(self, private, alpha = NULL, reason = "wald_standard_error_unavailable") {
	private$cache_procedure_failure("wald", reason)
	# DECISION-v1.0.7-TODO-234 (a): warn on every public call that returns this NA (no per-object flag);
	# edi_warn_procedure_na() keeps it to one warning per call. v1.0.7-TODO-235: one per call whatever
	# the reason, so a wrapper that re-checks after the shared z / t helper explained the NA adds no second one.
	if (!edi_na_warning_raised_in_call(self, "edi_wald_unavailable_warning|")) edi_warn_procedure_na(self, private,
		procedure = "the Wald confidence interval / p-value",
		reason = reason,
		detail = paste0(
			"The standard error it needs is unavailable for this fit, and no other procedure is substituted. ",
			# a bootstrap is refused there too (v1.0.7-TODO-290)
			if (identical(reason, "count_arm_without_events")) COUNT_ARM_WITHOUT_EVENTS_DETAIL
			else "For a resampling result call compute_ci(procedure = edi_bootstrap()) / compute_pval(procedure = edi_bootstrap())."
		),
		warning_class = "edi_wald_unavailable_warning")
	if (is.null(alpha)) return(NA_real_)
	ci = edi_na_ci(alpha)
	names(ci) = edi_ci_names(alpha)
	ci
}

# Sibling of \code{edi_wald_unavailable_na()} for the rank tests (log-rank,
# Gehan-Wilcoxon) per DECISION-v1.0.6-TODO-380d: the asymptotic p-value is
# \code{NA}, never the nonparametric bootstrap p-value (which stays its own
# method). Records the reason under \code{procedure_failure_reason$rank_test}
# and warns on every call that returns it, once per call (class
# \code{edi_rank_test_unavailable_warning}, also an \code{edi_procedure_na_warning};
# silent inside resampling; DECISION-v1.0.7-TODO-234).
#
#' The NA an asymptotic rank-test p-value returns when its null variance or
#' p-value is unavailable
#'
#'
#' @keywords internal
#' @noRd
edi_rank_test_unavailable_na = function(self, private, reason = "rank_test_asymptotic_pvalue_unavailable", why = NULL) {
	private$cache_procedure_failure("rank_test", reason)
	# DECISION-v1.0.7-TODO-234 (a): every call that returns this NA warns, once per call.
	# `why` (optional): a data-specific sentence saying why the test is undefined on this fit.
	edi_warn_procedure_na(self, private,
		procedure = "the asymptotic rank-test p-value",
		reason = reason,
		detail = paste0(
			if (length(why) && nzchar(why)) paste0(why, " ") else "",
			"The null variance / p-value it needs is unavailable for this fit, and no other procedure is substituted. ",
			"For a resampling result call compute_pval(procedure = edi_bootstrap()) or compute_pval(procedure = edi_randomization())."
		),
		warning_class = "edi_rank_test_unavailable_warning")
	NA_real_
}

# The NA a point estimate returns when the fit cannot produce one
# (v1.0.7-TODO-181)
#
#'
#' Sibling of \code{edi_wald_unavailable_na()} for \code{compute_estimate()}:
#' warns on every call, once per call (class \code{edi_estimate_unavailable_warning}, also an
#' \code{edi_procedure_na_warning}; silent inside resampling) with the reason
#' the fit recorded, and returns \code{NA_real_}. Found by the real-data crash
#' corpus: on trials of 4 to 20 subjects the linear and quantile classes
#' returned a silent \code{NA}.
#'
#' @keywords internal
#' @noRd
edi_estimate_unavailable_na = function(self, private, reason = NULL, detail = NULL) {
	reason = reason %||% private$cached_values$nonestimable_reason %||% "estimate_unavailable"
	edi_warn_procedure_na(self, private, procedure = "estimate", reason = reason, detail = detail,
		warning_class = "edi_estimate_unavailable_warning")
	NA_real_
}

#' Why a Wald standard error is unavailable: the fit's
#' recorded non-estimable reason, else no residual degrees of freedom, else the
#' generic \code{"wald_standard_error_unavailable"}.
#'
#' @keywords internal
#' @noRd
edi_wald_se_na_reason = function(private) {
	cv = private$cached_values
	if (!is.finite(cv$beta_hat_T %||% NA_real_) && length(cv$nonestimable_reason)) return(cv$nonestimable_reason)
	df = cv$df
	if (length(df) == 1L && is.finite(df) && df <= 0) return("no_residual_degrees_of_freedom")
	"wald_standard_error_unavailable"
}

# Has an NA warning already been raised in the current public call? (v1.0.7-TODO-235)
#
# Reads the call-scoped record that edi_na_warning_first_in_call() keeps, without
# marking anything. With \code{prefix} it only counts keys starting with it (e.g.
# \code{"edi_wald_unavailable_warning|"}). FALSE when no method of \code{self} is on
# the stack.
#
#' @keywords internal
#' @noRd
edi_na_warning_raised_in_call = function(self, prefix = NULL) {
	frame = edi_na_warning_call_frame(self)
	if (is.null(frame)) return(FALSE)
	seen = get0(".edi_na_warnings_raised_in_call", envir = frame, inherits = FALSE) %||% character()
	if (is.null(prefix)) return(length(seen) > 0L)
	any(startsWith(seen, prefix))
}

# Why a Wald interval / p-value built from an estimate and its standard error is NA
# (v1.0.7-TODO-235). In order: a class-specific \code{cached_values$wald_na_reason};
# for an NA estimate, the fit's recorded reason (\code{cached_values$estimate_na_reason},
# else \code{nonestimable_reason}); an arm has fewer than two subjects; the
# outcome is constant within each arm (every variance-based standard error is zero); an
# NA estimate with no recorded reason; the standard error is exactly zero; the fit's recorded standard-error
# reason; else \code{edi_wald_se_na_reason()}.
#
#' @keywords internal
#' @noRd
edi_wald_na_reason = function(private, est, se, df = NA_real_) {
	cv = private$cached_values
	est = suppressWarnings(as.numeric(est))
	se = suppressWarnings(as.numeric(se))
	est_ok = length(est) == 1L && is.finite(est)
	if (length(cv$wald_na_reason)) return(as.character(cv$wald_na_reason)[1L])
	if (!est_ok && length(cv$estimate_na_reason %||% cv$nonestimable_reason)) return(as.character(cv$estimate_na_reason %||% cv$nonestimable_reason)[1L])
	arms = edi_wald_outcome_arm_status(private)
	if (identical(arms, "fewer_than_two_subjects_in_an_arm")) return(arms)
	if (est_ok && identical(arms, "no_outcome_variation_within_arms")) return(arms)
	if (!est_ok) return("estimate_unavailable")
	if (length(se) == 1L && !is.na(se) && se == 0) return("wald_standard_error_zero")
	if (identical(cv$nonestimable_stage, "se") && length(cv$nonestimable_reason)) return(as.character(cv$nonestimable_reason)[1L])
	df = suppressWarnings(as.numeric(df))
	if (length(df) == 1L && is.finite(df) && df <= 0) return("no_residual_degrees_of_freedom")
	edi_wald_se_na_reason(private)
}

# The arm-level reason a variance-based Wald standard error cannot be formed from the response, or NA:
# "fewer_than_two_subjects_in_an_arm", or "no_outcome_variation_within_arms" when the outcome is constant
# within each arm (every variance-based standard error is then zero in exact arithmetic, so a computed one is
# round-off). Shared by edi_wald_na_reason() and the sandwich SE types (edi_unified_wald_sandwich_dispatch()).
#
#' @keywords internal
#' @noRd
edi_wald_outcome_arm_status = function(private) {
	y = suppressWarnings(as.numeric(private$y))
	w = private$w
	if (!length(y) || length(y) != length(w)) return(NA_character_)
	y_t = y[w == 1 & is.finite(y)]
	y_c = y[w == 0 & is.finite(y)]
	if (length(y_t) < 2L || length(y_c) < 2L) return("fewer_than_two_subjects_in_an_arm")
	if (isTRUE(all(y_t == y_t[1L])) && isTRUE(all(y_c == y_c[1L]))) return("no_outcome_variation_within_arms")
	NA_character_
}

# TRUE when a Wald interval / p-value can be formed from \code{est} and \code{se}: one finite
# estimate and one finite, positive standard error (v1.0.7-TODO-235).
#
#' @keywords internal
#' @noRd
edi_wald_inputs_usable = function(est, se) {
	est = suppressWarnings(as.numeric(est))
	se = suppressWarnings(as.numeric(se))
	length(est) == 1L && length(se) == 1L && is.finite(est) && is.finite(se) && se > 0
}

# The NA a Wald interval or p-value returns from an unusable estimate / standard error,
# explained (v1.0.7-TODO-235; DECISION-v1.0.7-TODO-234: every public call that returns
# it warns, once per call). Routes through edi_wald_unavailable_na() with the reason from
# edi_wald_na_reason() (or \code{reason}), unless this call already raised a Wald NA
# warning, or the estimate is NA and this call already explained an NA (the estimate's
# own warning says why). Returns a named \code{c(NA, NA)} with \code{alpha}, else
# \code{NA_real_}.
#
#' @keywords internal
#' @noRd
edi_wald_na_explained = function(self, private, est, se, alpha = NULL, df = NA_real_, reason = NULL) {
	est_ok = length(est) == 1L && isTRUE(is.finite(suppressWarnings(as.numeric(est))))
	already = edi_na_warning_raised_in_call(self, "edi_wald_unavailable_warning|") ||
		(!est_ok && edi_na_warning_raised_in_call(self))
	if (already || !is.null(private$active_resampling_operation)) {
		if (is.null(alpha)) return(NA_real_)
		return(edi_na_ci(alpha))
	}
	edi_wald_unavailable_na(self, private, alpha = alpha, reason = reason %||% edi_wald_na_reason(private, est, se, df))
}

# The NA compute_estimate() returns, explained (v1.0.7-TODO-235): when \code{est} is not
# finite, warns through edi_estimate_unavailable_na() with \code{reason} (default
# \code{cached_values$estimate_na_reason}, else the fit's recorded non-estimable reason), unless this call already explained an NA (the fit's own
# warning). Returns \code{est} unchanged.
#
#' @keywords internal
#' @noRd
edi_estimate_na_explained = function(self, private, est, reason = private$cached_values$estimate_na_reason) {
	if (length(est) == 1L && !isTRUE(is.finite(suppressWarnings(as.numeric(est)))) &&
		is.null(private$active_resampling_operation) && !edi_na_warning_raised_in_call(self)) {
		edi_estimate_unavailable_na(self, private, reason = reason)
	}
	est
}

#' Has a procedure already recorded a failure reason?
#' @keywords internal
#' @noRd
edi_has_procedure_failure = function(private, procedure) {
	pf = private$cached_values$procedure_failure_reason
	is.list(pf) && !is.null(pf[[procedure]])
}

# Refs: v1.0.7-TODO-138
#' Refuse a direct call to a Bartlett-corrected likelihood-ratio method the class does not implement.
#'
#' The public \code{compute_lik_ratio_bartlett_exact_*()} /
#' \code{compute_lik_ratio_bartlett_approx_*()} methods refuse up front (since v1.0.7) instead of running the shared
#' machinery. Since the owner ruling of 2026-12-03 the refusal is an error of class
#' \code{edi_unsupported_procedure_error} (also \code{edi_bartlett_unsupported}; fields \code{testing_type},
#' \code{reason}); it used to be an \code{edi_bartlett_unsupported_warning} and \code{NA}.
#'
#' @keywords internal
#' @noRd
edi_bartlett_unsupported_na = function(self, private, testing_type, len = 1L) {
	# Owner ruling 2026-12-03: a Bartlett variant the class never supports is a programming mistake, so this
	# raises an error (it used to warn and return NA). The name is kept for its callers; it never returns.
	reason = edi_bartlett_unsupported_reason(testing_type)
	other = if (identical(testing_type, "lik_ratio_bartlett_exact")) "lik_ratio_bartlett_approx" else "lik_ratio_bartlett_exact"
	other_ok = tryCatch(other %in% private$get_supported_testing_types_with_bartlett(), error = function(e) FALSE)
	hint = if (isTRUE(other_ok)) paste0(" Use testing_type = \"", other, "\" (supported here) instead.") else ""
	private$cached_values$unsupported_procedure_reason = reason
	stop(structure(
		class = c("edi_unsupported_procedure_error", "edi_unsupported_procedure", "edi_bartlett_unsupported",
			"edi_lik_test_unavailable", "error", "condition"),
		list(
			message = paste0(class(self)[1L], " does not support the ", testing_type, " test: ", reason, ".", hint,
				" (unsupported procedure, reason \"", reason, "\")"),
			call = NULL,
			testing_type = testing_type,
			procedure = testing_type,
			reason = reason,
			inference_class = class(self)[1L]
		)
	))
}

# Refs: v1.0.7-TODO-138
#' Whether a direct Bartlett method should be refused up front.
#'
#' TRUE when the class runs likelihood tests at all but has no factor of
#' this kind, or when the class never offers this testing type (a Wald-only class). A class whose likelihood tests are switched off for this fit (for
#' example Cox on left-/interval-censored data, \code{supports_likelihood_tests()}
#' FALSE) keeps its own, more specific refusal, raised further down the call.
#'
#' @keywords internal
#' @noRd
edi_bartlett_refuse_up_front = function(private, testing_type) {
	flag = if (identical(testing_type, "lik_ratio_bartlett_exact")) {
		private$supports_bartlett_likelihood_ratio_exact
	} else {
		private$supports_bartlett_likelihood_ratio_approx
	}
	if (isTRUE(flag())) return(FALSE)
	lik_ok = tryCatch(isTRUE(private$supports_likelihood_tests()), error = function(e) TRUE)
	if (lik_ok) return(TRUE)
	# Owner ruling 2026-12-03: a class that never offers this testing type (a Wald-only class) refuses with the
	# classed error too, instead of running into an NA further down. edi_testing_type_refuse() is FALSE on left- or
	# interval-censored data, where the class keeps its own refusal.
	isTRUE(edi_testing_type_refuse(private, testing_type))
}

# ---- edi_wald(se = , df = ) on the tier-2 GLM classes (v1.1.0-TODO-294, hc_sandwich_standard_errors_all_classes.md TODO-4) ----

# Refs: hc_sandwich_standard_errors_all_classes.md TODO-14
#' The Wald parts of a GLM class's cached `_with_var` fit, for its private$wald_glm_parts() hook.
#'
#' `mod` is the fit the class's own estimate and SE come from (or a wrapper holding it as `mod$mod`);
#' its `sandwich_parts` (built in C++ by the fitter) are evaluated at that fit. `j` is the
#' treatment column of the fitted X (default: the fit's `j_treat`, else the likelihood-test context's, else 2).
#' `classical_variance` is the model-based variance "classical" reports (NULL: the treatment entry of the
#' fit's dispersion-1 bread). A fit that recorded why its SE is NA (`se_na_reason`, e.g. separation) gives
#' that reason for every sandwich type too. Returns NULL when there is no fit, or a list with
#' `na_reason` when the fit has no `sandwich_parts` (an EDI build from before the fitters returned them).
#' @keywords internal
#' @noRd
edi_wald_glm_parts_from_mod = function(private, mod, j = NULL, classical_variance = NULL) {
	if (is.null(mod)) return(NULL)
	sp = mod$sandwich_parts %||% mod$mod$sandwich_parts
	if (is.null(sp)) return(list(na_reason = "sandwich_parts_unavailable"))
	if (is.character(mod$se_na_reason) && length(mod$se_na_reason) == 1L && !is.na(mod$se_na_reason)) {
		return(list(na_reason = mod$se_na_reason))
	}
	j = as.integer(j %||% mod$j_treat %||% private$cached_values$likelihood_test_context$j_treat %||% 2L)[1L]
	b = as.numeric(mod$mod$b %||% mod$b)
	if (is.na(j) || j < 1L || j > length(b)) return(list(na_reason = "sandwich_design_unavailable"))
	list(sandwich_parts = sp, j = j, estimate = b[j], classical_variance = classical_variance)
}

#' The class's own model-based variance of the treatment coefficient (its cached SE squared), for the
#' classes whose class-default SE is the model-based one, so `se = "classical"` reproduces it exactly.
#' @keywords internal
#' @noRd
edi_wald_glm_class_variance = function(private) {
	s = suppressWarnings(as.numeric(private$cached_values$s_beta_hat_T)[1L])
	if (length(s) == 1L && is.finite(s) && s > 0) s^2 else NA_real_
}

# Refs: hc_sandwich_standard_errors_all_classes.md TODO-16; DECISION-v1.1.0-TODO-294k
#' The G-computation classes' Wald parts: the logistic working fit's post-fit `sandwich_parts` and the
#' delta-method gradient of the reported effect in the coefficients (`grad_rd`,
#' `grad_log_rr` or `grad_md`), as cached by the class's last full fit (cached_values$gcomp_wald_fit).
#' The risk ratio is propagated on the log scale (its class-default SE is RR x SE(log RR) and its interval
#' is exp(log RR +/- q SE(log RR))). "classical" is the delta method on the working fit's model-based
#' (inverse expected information) covariance: dispersion 1 for the two logistic classes, and for the
#' fractional-logit working fit (effect "md", InferencePropGCompMeanDiff) scaled by its Pearson dispersion
#' phi_hat, which the C++ post-fit returns as sandwich_parts$dispersion (the
#' convention of InferencePropFractionalLogit). A build whose post-fit lacks it gives "classical" NA with
#' reason "gcomp_dispersion_unavailable" (the HC / CR types are unaffected).
#' @keywords internal
#' @noRd
edi_wald_gcomp_parts = function(private, effect = c("rd", "rr", "md")) {
	effect = match.arg(effect)
	post = private$cached_values$gcomp_wald_fit$post_fit
	if (is.null(post)) return(NULL)
	if (is.null(post$sandwich_parts)) return(list(na_reason = "sandwich_parts_unavailable"))
	g = switch(effect, rd = post$grad_rd, rr = post$grad_log_rr, md = post$grad_md)
	est = switch(effect, rd = private$cached_values$rd, rr = private$cached_values$rr, md = private$cached_values$md)
	out = list(sandwich_parts = post$sandwich_parts, gradient = as.numeric(g), estimate = as.numeric(est)[1L],
		scale = if (identical(effect, "rr")) "log" else "identity")
	if (identical(effect, "md")) {
		phi = suppressWarnings(as.numeric(post$sandwich_parts$dispersion))
		if (length(phi) == 1L && is.finite(phi) && phi > 0) out$classical_dispersion = phi else out$classical_na_reason = "gcomp_dispersion_unavailable"
	}
	out
}

# Refs: v1.1.0-TODO-314
#' The Wald parts of a logistic GLM's marginal estimand, for InferenceIncidLogRegr's
#' private$wald_glm_marginal_parts(): the class's own fit's `sandwich_parts`, with the delta-method gradient of the
#' g-computation risk difference ("marginal_mean_diff") or log risk ratio ("marginal_ratio") in the coefficients as
#' the contrast, and the estimand's point as the estimate. The gradient comes from the C++ post-fit the
#' G-computation classes use (gcomp_logistic_post_fit_cpp(): grad_rd / grad_log_rr, treatment column 2 set to 1 and
#' 0 for everyone, as the class's logistic_marginal_functional()), so every sandwich type propagates through the
#' same delta method as InferenceIncidGCompRiskDiff / InferenceIncidGCompRiskRatio. The log risk ratio stays on the
#' identity scale here: the class reports log(RR) as its estimate. `point` is the class's own marginal estimate;
#' the C++ point must agree with it.
#' @keywords internal
#' @noRd
edi_wald_logistic_marginal_parts = function(private, mod, estimand, point) {
	base = edi_wald_glm_parts_from_mod(private, mod)
	if (is.null(base) || !is.null(base$na_reason)) return(base)
	X = mod$X
	b = as.numeric(mod$b)
	if (is.null(X) || ncol(as.matrix(X)) != length(b) || nrow(as.matrix(X)) != length(private$y) || !all(is.finite(b))) {
		return(list(na_reason = "sandwich_design_unavailable"))
	}
	X = as.matrix(X); storage.mode(X) = "double"
	post = tryCatch(gcomp_logistic_post_fit_cpp(X_fit = X, y = as.numeric(private$y), coef_hat = b,
		mu_hat = as.numeric(stats::plogis(X %*% b)), j_treat = 2L), error = function(e) NULL)
	if (is.null(post)) return(list(na_reason = "sandwich_marginal_gradient_unavailable"))
	ratio = identical(estimand, "marginal_ratio")
	g = as.numeric(if (ratio) post$grad_log_rr else post$grad_rd)
	est = as.numeric(if (ratio) post$log_rr else post$rd)[1L]
	if (!is.finite(est) || !all(is.finite(g))) return(list(na_reason = "sandwich_marginal_gradient_unavailable"))
	if (!(is.finite(point) && abs(est - point) <= 1e-8 * max(1, abs(point)))) return(list(na_reason = "sandwich_fit_differs_from_class_fit"))
	list(sandwich_parts = base$sandwich_parts, gradient = g, estimate = point, scale = "identity")
}

# Refs: v1.1.0-TODO-314; DECISION-v1.1.0-TODO-314
#' The Wald parts of a log-link count GLM's "marginal_mean_diff", for
#' the private$wald_glm_marginal_parts() hook of InferenceCountPoisson / InferenceCountQuasiPoisson (and any later
#' log-link count class): the class's own fit's `sandwich_parts`, with the delta-method gradient of the
#' g-computation mean difference mean(exp(X1 b)) - mean(exp(X0 b)) from the C++ kernel
#' gcomp_log_link_marginal_mean_diff_cpp() as the contrast (treatment column 2 set to 1 and 0, as
#' poisson_family_marginal_functional()). `point` is the class's own marginal estimate (the kernel's must agree);
#' `classical_dispersion` scales the model-based "classical" covariance (1 for Poisson, the Pearson phi for
#' quasi-Poisson, as the class's own marginal SE).
#' @keywords internal
#' @noRd
edi_wald_log_link_marginal_parts = function(private, mod, estimand, point, classical_dispersion = 1) {
	if (!identical(estimand, "marginal_mean_diff")) return(list(na_reason = "sandwich_marginal_estimand_unsupported"))
	base = edi_wald_glm_parts_from_mod(private, mod)
	if (is.null(base) || !is.null(base$na_reason)) return(base)
	X = mod$X
	b = as.numeric(mod$b)
	if (is.null(X) || ncol(as.matrix(X)) != length(b) || nrow(as.matrix(X)) != length(private$y) || !all(is.finite(b))) {
		return(list(na_reason = "sandwich_design_unavailable"))
	}
	X = as.matrix(X); storage.mode(X) = "double"
	k = tryCatch(gcomp_log_link_marginal_mean_diff_cpp(X_fit = X, coef_hat = b, j_treat = 2L), error = function(e) NULL)
	if (is.null(k)) return(list(na_reason = "sandwich_marginal_gradient_unavailable"))
	g = as.numeric(k$grad_md)
	est = as.numeric(k$md)[1L]
	if (!is.finite(est) || !all(is.finite(g))) return(list(na_reason = "sandwich_marginal_gradient_unavailable"))
	if (!(is.finite(point) && abs(est - point) <= 1e-8 * max(1, abs(point)))) return(list(na_reason = "sandwich_fit_differs_from_class_fit"))
	out = list(sandwich_parts = base$sandwich_parts, gradient = g, estimate = point, scale = "identity")
	phi = suppressWarnings(as.numeric(classical_dispersion)[1L])
	if (length(phi) == 1L && is.finite(phi) && phi > 0) out$classical_dispersion = phi else out$classical_na_reason = "classical_dispersion_unavailable"
	out
}

# Refs: hc_sandwich_standard_errors_all_classes.md design points 2 and 4, TODO-4
#' The Wald estimate, SE and df of a tier-2 GLM class for one resolved `se`:
#' the class's private$wald_glm_parts() gives its fit's `sandwich_parts` (X as fitted, the IRLS
#' working weights, W^1/2 X, the whitened working residuals, the per-unit scores, V(mu) and the bread
#' (X'WX)^-1) and the contrast (the treatment coefficient, or a G-computation class's delta-method
#' gradient). The C++ engine hc_meat_cpp() forms the weighted-hat leverage (h_ii of
#' W^1/2 X (X'WX)^-1 X'W^1/2, as sandwich::vcovHC.glm) or the per-cluster H_gg blocks, the HC / CR covariance
#' and the Bell-McCaffrey / G - 1 df of the contrast; R only takes the contrast's variance. Called by
#' edi_unified_wald_sandwich_fit(), which memoizes it per `se`.
#' @keywords internal
#' @noRd
edi_unified_wald_glm_sandwich_fit = function(self, private, se, nuisance = "held_fixed", estimand = NULL, kind = "glm", density = NULL) {
	na_fit = function(reason) list(estimate = NA_real_, se = NA_real_, na_reason = reason)
	# v1.1.0-TODO-294 TODO-6: the tier-4 cluster classes (sandwich_fit = "cluster") hand their parts through
	# private$wald_cluster_parts() (edi_wald_cluster_parts() below); the parts may carry their own cluster ids
	# (one per score row, for fits whose rows are not the design's subjects) and a GEE working correlation.
	cluster_kind = identical(kind, "cluster")
	# v1.1.0-TODO-294 TODO-5: the tier-3 likelihood / M-estimator classes hand their parts through
	# private$wald_likelihood_parts() (edi_wald_likelihood_parts() below): per-unit scores over every estimated
	# parameter and the inverse observed information (robust regression: the M-estimator bread), no hat matrix
	tier3_kind = kind %in% EDI_UNIFIED_WALD_TIER3_KINDS
	parts = if (tier3_kind) {
		if (!is.null(estimand)) list(na_reason = "sandwich_marginal_parts_unavailable") else
			if (!is.function(private$wald_likelihood_parts)) NULL else private$wald_likelihood_parts()
	} else if (cluster_kind) {
		if (!is.null(estimand)) list(na_reason = "sandwich_marginal_parts_unavailable") else
			if (!is.function(private$wald_cluster_parts)) NULL else
				# v1.1.0-TODO-294 plan TODO-12: the quantile classes' kernel-density bread takes the call's kernel / bandwidth
				if (is.null(density)) private$wald_cluster_parts() else private$wald_cluster_parts(density = density)
	} else if (!is.null(estimand)) {
	# v1.1.0-TODO-314: a marginal estimand with a delta-method sandwich (EDI_UNIFIED_WALD_SANDWICH_ESTIMANDS "delta"):
	# the class's private$wald_glm_marginal_parts(estimand) gives the same fit's sandwich_parts with the estimand's
	# C++ gradient as the contrast and the marginal point as the estimate
		if (is.function(private$wald_glm_marginal_parts)) private$wald_glm_marginal_parts(estimand) else list(na_reason = "sandwich_marginal_parts_unavailable")
	} else if (!is.function(private$wald_glm_parts)) NULL else if (identical(nuisance, "held_fixed")) private$wald_glm_parts() else
		private$wald_glm_parts(nuisance = nuisance)
	if (is.null(parts)) return(na_fit("sandwich_design_unavailable"))
	if (!is.null(parts$na_reason)) return(na_fit(parts$na_reason))
	tryCatch({
		sp = parts$sandwich_parts
		bread = as.matrix(sp$bread); storage.mode(bread) = "double"
		idx = as.integer(sp$param_idx)
		k = ncol(bread); n = nrow(as.matrix(sp$scores))
		own_ids = if (cluster_kind || tier3_kind) parts$cluster_ids else NULL
		if (length(idx) != k || n <= k) stop("sandwich_design_unusable")
		# a tier-3 fit's score rows are the units in its likelihood (InferenceSurvivalStratCoxPHRegr keeps only the
		# informative strata); a CR type then needs the parts' own cluster ids, one per row
		if (is.null(own_ids) && n != length(private$y) && !(tier3_kind && !(se %in% EDI_UNIFIED_WALD_CR_SE))) stop(if (tier3_kind) "sandwich_cluster_ids_of_fitted_rows_unavailable" else "sandwich_design_unusable")
		if (!is.null(own_ids) && length(own_ids) != n) stop("sandwich_design_unusable")
		g = if (!is.null(parts$gradient)) {
			gg = as.numeric(parts$gradient)
			if (length(gg) == k) gg else gg[idx]
		} else as.numeric(idx == parts$j)
		if (length(g) != k || !all(is.finite(g)) || !any(g != 0)) stop("sandwich_contrast_unavailable")
		est = as.numeric(parts$estimate)[1L]
		if (!is.finite(est)) stop("sandwich_fit_unavailable")
		# the class's own fit must be the one the sandwich describes
		est_class = suppressWarnings(as.numeric(private$cached_values$beta_hat_T)[1L])
		if (length(est_class) == 1L && is.finite(est_class) && abs(est - est_class) > 1e-8 * max(1, abs(est_class))) stop("sandwich_fit_differs_from_class_fit")
		res = list(estimate = est, n = n, k = k, df_residual = n - k, na_reason = NA_character_)
		# tier 4 offers the CR types only (the registry lists no "classical" / HC value for sandwich_fit "cluster")
		if (cluster_kind && !(se %in% EDI_UNIFIED_WALD_CR_SE)) stop("sandwich_type_not_offered_on_cluster_fit")
		# tier 3: no leverage (HC2-HC5 / HC4m and CR2 / CR3 are not listed); "classical" only where the bread is an
		# inverse information (not the M-estimator's)
		if (tier3_kind && !(se %in% c("classical", "HC0", "HC1", "CR0a", "CR0b", "CR1"))) stop("sandwich_type_not_offered_on_likelihood_fit")
		if (identical(kind, "m_estimator") && identical(se, "classical")) stop("sandwich_type_not_offered_on_likelihood_fit")
		if (identical(se, "classical")) {
			# DECISION-v1.1.0-TODO-294k: a quasi-likelihood working fit's model covariance carries its dispersion
			v = parts$classical_variance %||% ((parts$classical_dispersion %||% 1) * as.numeric(crossprod(g, bread %*% g)))
			if (!is.null(parts$classical_na_reason)) {
				v = NA_real_
				res$na_reason = parts$classical_na_reason
			} else if (!(is.finite(v) && v > 0)) res$na_reason = "classical_variance_unavailable"
		} else {
			cluster = se %in% EDI_UNIFIED_WALD_CR_SE
			ids = if (cluster) own_ids %||% edi_unified_wald_cluster_ids(self) else NULL
			if (cluster && is.null(ids)) stop("cluster_ids_unavailable")
			# a GEE fit's exchangeable working correlation, for CR2b's Theta (v1.1.0-TODO-294 TODO-6)
			rho = suppressWarnings(as.numeric(sp$theta_rho %||% 0)[1L])
			if (!(length(rho) == 1L && is.finite(rho))) rho = 0
			# the full M-estimator form (DECISION-v1.1.0-TODO-294f, nuisance = "estimated") has scores only: no leverage
			h = hc_meat_cpp(as.matrix(sp$scores), if (!is.null(sp$resid_whitened)) as.numeric(sp$resid_whitened), if (!is.null(sp$Xw)) as.matrix(sp$Xw), bread, se, cluster_ids = ids,
				contrast = if (se %in% EDI_UNIFIED_WALD_BM_SE) g else NULL,
				theta = if (identical(se, "CR2b")) as.numeric(sp$variance) else NULL,
				unweighted_ols = FALSE, warn = FALSE, theta_rho = rho)
			v = as.numeric(crossprod(g, h$vcov %*% g))
			# the full covariance over the fitted parameters, for the beta_j rows of get_summary() (v1.1.0-TODO-298 part 3)
			res$vcov = h$vcov
			res$vcov_param_idx = idx
			res$vcov_names = tryCatch(colnames(as.matrix(sp$X)), error = function(e) NULL)
			# tier 4: a cluster fit's parameters need not be the summary table's coefficients (stacked / differenced
			# rows, sign conventions), so only names the hook states align the full matrix; else the treatment row only
			if (cluster_kind || tier3_kind) {
				res$vcov_param_idx = NULL
				res$vcov_names = parts$coef_names
			}
			# DECISION-v1.1.0-TODO-298b (c): each coefficient's own df, computed on demand by get_summary()
			if (se %in% EDI_UNIFIED_WALD_BM_SE) res$df_for_contrast = function(cv) {
				h2 = hc_meat_cpp(as.matrix(sp$scores), if (!is.null(sp$resid_whitened)) as.numeric(sp$resid_whitened), if (!is.null(sp$Xw)) as.matrix(sp$Xw), bread, se, cluster_ids = ids,
					contrast = as.numeric(cv), theta = if (identical(se, "CR2b")) as.numeric(sp$variance) else NULL, unweighted_ols = FALSE, warn = FALSE, theta_rho = rho)
				list(df_bell_mccaffrey = h2$df_bell_mccaffrey, df_imbens_kolesar = NA_real_, df_clusters = h2$df_clusters)
			}
			res$na_reason = if (!is.na(h$na_reason)) h$na_reason else if (!(is.finite(v) && v > 0)) "sandwich_variance_unavailable" else NA_character_
			res$df_bell_mccaffrey = h$df_bell_mccaffrey
			res$df_imbens_kolesar = NA_real_
			res$df_clusters = h$df_clusters
			res$n_clusters = h$n_clusters
			res$zero_block_clusters = length(h$zero_block_clusters)
			res$leverage_one_units = length(h$leverage_one_units)
		}
		s = if (is.finite(v) && v > 0 && is.na(res$na_reason)) sqrt(v) else NA_real_
		if (identical(parts$scale, "log")) {
			# a ratio: the delta method runs on log(estimate); the SE on the estimate's scale is est x SE(log)
			if (!(est > 0)) stop("sandwich_ratio_not_positive")
			res$log_scale = TRUE
			res$log_estimate = log(est)
			res$log_se = s
			res$se = est * s
		} else {
			res$se = s
		}
		res
	}, error = function(e) na_fit(conditionMessage(e)))
}

#' compute_pval() / compute_ci() of a sandwich SE type on a ratio estimate (the G-computation risk ratio),
#' on the log scale as the class's own Wald test: the interval is exp(log est -/+ q * SE(log est)) and the
#' statistic z = (log est - log delta) / SE(log est), with q / the reference from t(df) or the normal. `delta`
#' is the ratio's null (1 for no effect). Returns list(value, diagnostics[, statistic]) as
#' edi_unified_wald_plain_value().
#' @keywords internal
#' @noRd
edi_unified_wald_log_scale_value = function(fit, dfv, verb, call, delta, diag) {
	if (identical(verb, "ci")) {
		alpha = call$alpha
		q = if (is.finite(dfv)) stats::qt(1 - alpha / 2, df = dfv) else stats::qnorm(1 - alpha / 2)
		ci = exp(c(fit$log_estimate - q * fit$log_se, fit$log_estimate + q * fit$log_se))
		names(ci) = edi_ci_names(alpha)
		return(list(value = ci, diagnostics = diag))
	}
	if (!(is.numeric(delta) && length(delta) == 1L && delta > 0)) stop("For RR inference, delta must be strictly positive.")
	z = (fit$log_estimate - log(delta)) / fit$log_se
	p_two = if (is.finite(dfv)) 2 * stats::pt(-abs(z), df = dfv) else 2 * stats::pnorm(-abs(z))
	alt = call$alternative %||% "two.sided"
	list(value = edi_one_sided_pval_from_signed(p_two, z, alt), diagnostics = diag,
		statistic = list(statistic = z, df = dfv, name = if (is.finite(dfv)) "t" else "z", reference = if (is.finite(dfv)) "t" else "normal"))
}

# Refs: DECISION-v1.1.0-TODO-294f; hc_sandwich_standard_errors_all_classes.md TODO-15
#' The NegBin class's Wald parts: from fast_neg_bin_with_var_cpp()'s `sandwich_parts`
#' either theta held at its estimate (`nuisance = "held_fixed"`, the default: the beta-block pieces
#' Xw = W^1/2 X with W = mu / (1 + mu / theta), the whitened working residuals, bread_beta = (X'WX)^-1 over
#' beta_param_idx and V(mu) = mu + mu^2 / theta, as sandwich::vcovHC(MASS::glm.nb)), or the full M-estimator in
#' (beta, log theta) (`nuisance = "estimated"`: the per-unit scores and the inverse observed information over the free
#' parameters; no hat matrix, so only HC0 / HC1, refused earlier for the other types).
#' @keywords internal
#' @noRd
edi_wald_negbin_parts = function(private, mod, nuisance = c("held_fixed", "estimated"), classical_variance = NULL) {
	nuisance = match.arg(nuisance)
	if (is.null(mod)) return(NULL)
	sp = mod$sandwich_parts
	if (is.null(sp)) return(list(na_reason = "sandwich_parts_unavailable"))
	j = as.integer(mod$j_treat %||% private$cached_values$likelihood_test_context$j_treat %||% 2L)[1L]
	b = as.numeric(mod$b)
	if (is.na(j) || j < 1L || j > length(b)) return(list(na_reason = "sandwich_design_unavailable"))
	parts = if (identical(nuisance, "held_fixed")) {
		if (is.null(sp$Xw) || is.null(sp$bread_beta)) return(list(na_reason = "sandwich_parts_unavailable"))
		list(param_idx = sp$beta_param_idx, Xw = sp$Xw, resid_whitened = sp$resid_whitened, bread = sp$bread_beta,
			scores = as.matrix(sp$Xw) * as.numeric(sp$resid_whitened), variance = sp$variance)
	} else {
		list(param_idx = sp$param_idx, scores = sp$scores, bread = sp$bread)
	}
	list(sandwich_parts = parts, j = j, estimate = b[j], classical_variance = classical_variance)
}

# ---- edi_wald(se = <CR type>) on the tier-4 cluster classes (v1.1.0-TODO-294, hc_sandwich_standard_errors_all_classes.md TODO-6) ----

# Refs: hc_sandwich_standard_errors_all_classes.md TODO-6 / TODO-21
#' The Wald parts of a tier-4 cluster class (registry sandwich_fit "cluster"), for its private$wald_cluster_parts()
#' hook: `sp` is a C++ sandwich_parts list over the fit's free parameters (per-row `scores`, the `bread` = inverse
#' information, `param_idx`; where a hat matrix exists also `Xw`, `resid_whitened`, `variance` and, for a GEE fit,
#' `theta_rho`), `cluster_ids` one id per score row (NULL: the rows are the design's subjects and the design's
#' clusters are used), `j` the treatment's position in the fit's parameter vector (or `gradient`, a contrast over
#' it), `estimate` the class's estimate (`scale = "log"` for a ratio, as edi_wald_gcomp_parts()). The class's own fit decides availability: when it recorded its SE (or its
#' estimate) as not estimable (separation, a refused fit, an unusable variance), every CR type is NA with that
#' reason, as for the tier-2 classes' se_na_reason. edi_unified_wald_glm_sandwich_fit(kind = "cluster") does the
#' rest through hc_meat_cpp().
#' @keywords internal
#' @noRd
edi_wald_cluster_parts = function(private, sp, cluster_ids = NULL, j = NULL, gradient = NULL, estimate = NULL,
		coef_names = NULL, scale = "identity") {
	cv = private$cached_values
	if (length(cv$nonestimable_reason) && !is.null(cv$nonestimable_stage)) return(list(na_reason = as.character(cv$nonestimable_reason)[1L]))
	if (is.null(sp)) return(list(na_reason = "sandwich_parts_unavailable"))
	if (isFALSE(sp$available)) return(list(na_reason = as.character(sp$reason %||% "sandwich_parts_unavailable")[1L]))
	if (is.null(sp$scores) || is.null(sp$bread)) return(list(na_reason = "sandwich_parts_unavailable"))
	if (is.null(sp$param_idx)) sp$param_idx = seq_len(ncol(as.matrix(sp$bread)))
	est = suppressWarnings(as.numeric(estimate %||% cv$beta_hat_T)[1L])
	if (!(length(est) == 1L && is.finite(est))) return(list(na_reason = "sandwich_fit_unavailable"))
	out = list(sandwich_parts = sp, estimate = est, cluster_ids = cluster_ids, coef_names = coef_names, scale = scale)
	if (!is.null(gradient)) out$gradient = as.numeric(gradient) else out$j = as.integer(j %||% 2L)[1L]
	out
}

# ---- edi_wald(se = "HC0" / "HC1" / CR0a / CR0b / CR1) on the tier-3 likelihood classes (v1.1.0-TODO-294 TODO-5) ----

# Refs: hc_sandwich_standard_errors_all_classes.md TODO-5 / TODO-17 / TODO-18 / TODO-19 / TODO-20
#' The Wald parts of a tier-3 class (registry sandwich_fit "likelihood" / "m_estimator"), for its
#' private$wald_likelihood_parts() hook: `sp` is a C++ sandwich_parts list (per-unit `scores` over every estimated
#' parameter, nuisance parameters included, so the sandwich is the full M-estimator one; `bread` = the inverse
#' observed information, or robust regression's M-estimator bread; `param_idx` into the fit's parameter vector,
#' default all; `available` / `reason` where the C++ says there is no sandwich), `j` the treatment's position in the
#' fit's parameter vector or `gradient` a contrast over it (the cloglog kernel's sign, the standardized ZOIB
#' coordinates, the ordinal G-computation delta method), `estimate` the class's estimate and `cluster_ids` one id per
#' score row when the rows are not the design's subjects (NULL: the design's own). HC1 is n / (n - k) and CR1
#' G / (G - 1) (n - 1) / (n - k) with k every estimated parameter (sandwich(adjust = TRUE)'s k; DECISION-v1.1.0-TODO-294n's
#' rule: a nuisance parameter whose estimation the sandwich counts is counted in k). Availability rules as
#' edi_wald_cluster_parts().
#' @keywords internal
#' @noRd
edi_wald_likelihood_parts = function(private, sp, j = NULL, gradient = NULL, estimate = NULL, cluster_ids = NULL, coef_names = NULL) {
	if (!is.null(sp) && is.null(sp$param_idx) && !is.null(sp$bread)) sp$param_idx = seq_len(ncol(as.matrix(sp$bread)))
	# `coef_names`: names of the fit's full parameter vector (the coefficient table's names for the coefficients, unique
	# placeholders for the nuisance parameters), so the full sandwich lines up with get_summary() / get_vcov() rows
	nm = if (!is.null(sp) && !is.null(coef_names) && max(as.integer(sp$param_idx)) <= length(coef_names)) coef_names[as.integer(sp$param_idx)] else NULL
	edi_wald_cluster_parts(private, sp, cluster_ids = cluster_ids, j = j, gradient = gradient, estimate = estimate, coef_names = nm)
}

# Refs: hc_sandwich_standard_errors_all_classes.md TODO-5 / TODO-18
#' The Wald parts of an ordinal likelihood class from its likelihood-test spec: spec$sandwich_parts(spec$full_fit)
#' (the C++ get_*_sandwich_parts_cpp() of the model at the full fit's params: per-unit scores in the kernel's
#' parameterization, cutpoints included, and the inverse observed information) with the treatment at spec$j.
#' `sign` = -1 where the kernel's treatment parameter is minus the reported coefficient (the cloglog kernel); the
#' variance does not depend on it, the contrast's direction does.
#' @keywords internal
#' @noRd
edi_wald_likelihood_parts_from_spec = function(private, sign = 1) {
	spec = tryCatch(private$get_likelihood_test_spec(), error = function(e) NULL)
	if (is.null(spec) || !is.function(spec$sandwich_parts) || is.null(spec$full_fit)) return(edi_wald_likelihood_parts(private, NULL))
	sp = tryCatch(spec$sandwich_parts(spec$full_fit), error = function(e) NULL)
	if (is.null(sp) || is.null(sp$bread)) return(edi_wald_likelihood_parts(private, NULL))
	k = ncol(as.matrix(sp$bread))
	j = as.integer(spec$j)[1L]
	if (!(length(j) == 1L && !is.na(j) && j >= 1L && j <= k)) return(list(na_reason = "sandwich_design_unavailable"))
	edi_wald_likelihood_parts(private, sp, gradient = sign * as.numeric(seq_len(k) == j))
}

# Refs: hc_sandwich_standard_errors_all_classes.md TODO-5 / TODO-17; DECISION-v1.1.0-TODO-294af
#' The Wald parts of hurdle Poisson, ZIP and ZINB (their private$wald_likelihood_parts()): the fit's C++
#' sandwich_parts (per-unit scores over every free parameter, count and zero parts and ZINB's log theta, and the
#' matching block of the inverse observed information), the treatment = count coefficient 2. `default_check = TRUE`
#' answers private$wald_sandwich_default_unavailable(): TRUE when the fit has no sandwich (ZINB on a zero-part
#' separation ridge or with a singular information, available = FALSE).
#' @keywords internal
#' @noRd
edi_wald_zero_augmented_parts = function(private, default_check = FALSE) {
	private$shared(estimate_only = FALSE)
	mod = private$cached_mod
	sp = if (is.list(mod)) (if (is.list(mod$mod)) mod$mod$sandwich_parts else NULL) %||% mod$sandwich_parts else NULL
	if (isTRUE(default_check)) return(is.list(sp) && isFALSE(sp$available))
	edi_wald_likelihood_parts(private, sp, j = 2L)
}

# ---- edi_wald(se = <CR type>) on the tier-4 random-effects classes (v1.1.0-TODO-294, hc_sandwich_standard_errors_all_classes.md TODO-11) ----

# Refs: hc_sandwich_standard_errors_all_classes.md TODO-11 / TODO-22
#' The Wald parts of a random-effects class (a GLMM / CLMM / frailty fit) from a plan TODO-22
#' *_cluster_sandwich_parts_cpp() export `sp`: one score row per cluster of the marginal likelihood (`score_g`, over
#' `param_idx`, the variance component left out where the export held it at its estimate), the bread = the inverse
#' observed information over the same parameters. `n_rows` is the number of data rows the likelihood is fitted on:
#' the cluster rows are laid out on that many rows (each cluster's score on one row, zero rows assigned to existing
#' clusters, so every sum per cluster is the cluster's score), so CR1's (n - 1) / (n - k) counts the fitted rows, as
#' for the other tier-4 classes (DECISION-v1.1.0-TODO-294aq pending); G = the clusters in the likelihood. `j` is the
#' treatment's position in the fit's full parameter vector and `estimate` that parameter's value in `params`, the
#' point the parts were evaluated at (the dispatcher checks it against the class's estimate). Layout only; every
#' number comes from the C++ export and hc_meat_cpp().
#' @keywords internal
#' @noRd
edi_wald_random_effect_parts = function(private, sp, n_rows, j, estimate) {
	if (is.null(sp) || isFALSE(sp$available) || is.null(sp$score_g) || is.null(sp$bread)) return(edi_wald_cluster_parts(private, sp))
	S = as.matrix(sp$score_g)
	G = nrow(S)
	idx = as.integer(sp$param_idx)
	if (!(as.integer(j) %in% idx)) return(list(na_reason = "sandwich_treatment_parameter_not_in_parts"))
	n_rows = max(as.integer(n_rows)[1L], G)
	if (n_rows > G) S = rbind(S, matrix(0, n_rows - G, ncol(S)))
	ids = c(seq_len(G), rep_len(seq_len(G), n_rows - G))
	parts = list(scores = S, bread = as.matrix(sp$bread), param_idx = idx, available = TRUE,
		sigma_fixed = isTRUE(sp$sigma_fixed), sigma_fixed_reason = as.character(sp$sigma_fixed_reason %||% ""))
	edi_wald_cluster_parts(private, parts, cluster_ids = ids, j = j, estimate = estimate)
}

# Refs: hc_sandwich_standard_errors_all_classes.md TODO-11 / TODO-22
#' The Wald parts of the Gaussian LMM class from gaussian_lmm_cluster_sandwich_parts_cpp(): its GLS pieces (Xw =
#' V_g^(-1/2) X_g, the whitened working residuals, the GLS bread (X'V^-1 X)^-1, one cluster id per row in the export's
#' row order, and the fitted exchangeable covariance as CR2b's working model: theta = v_e + v_b, theta_rho =
#' v_b / (v_e + v_b)). Both variance components are held at their estimates, as clubSandwich::vcovCR() on an lme4::lmer
#' fit, so CR0a-CR3 come from hc_meat_cpp() on the fixed effects.
#' @keywords internal
#' @noRd
edi_wald_lmm_gls_parts = function(private, sp, j, estimate) {
	if (is.null(sp) || isFALSE(sp$available) || is.null(sp$Xw) || is.null(sp$bread_gls)) return(edi_wald_cluster_parts(private, sp))
	Xw = as.matrix(sp$Xw)
	r = as.numeric(sp$resid_working)
	n = nrow(Xw)
	parts = list(scores = Xw * r, Xw = Xw, resid_whitened = r, bread = as.matrix(sp$bread_gls),
		param_idx = seq_len(ncol(Xw)), variance = rep_len(as.numeric(sp$theta), n),
		theta_rho = as.numeric(sp$theta_rho)[1L], available = TRUE)
	edi_wald_cluster_parts(private, parts, cluster_ids = as.numeric(sp$row_cluster_ids), j = j, estimate = estimate)
}
