library(testthat)
library(EDI)

# TODO-190 (v1.0.5): edi_test_removed_method(InferenceIncidLogBinomial, "compute_gradient_confidence_interval")() returns the
# likelihood-ratio interval when gradient inversion gives no usable interval. That substitution used
# to be silent (LR bounds under the gradient label, and an "NA is returned unchanged" warning that
# was wrong). It now warns once with class edi_lik_ci_lik_ratio_fallback and records the reason in
# cached_values$ci_fallback_reason["gradient"], like the Wald-fallback convention (TODO-115).
#
# Seeds: incidence calibration reps (cal_run_rep() seed formula, cal_rt_index("incidence") = 2,
# DesignFixedBernoulli, null effect, `~.`). In 1600 reps (n = 50 / 200, prob_T 0.5 / 0.2, `~1` / `~.`)
# the substitution fired only at n = 50 `~.` (reps 31 @ 0.5; 4, 30, 81 @ 0.2): the MLE has a y = 1
# row at exp(X b) = 1 and the gradient test is undefined at delta = estimate (boundary null fit not
# a Kuhn-Tucker point to tolerance / multipliers not identified).

cal_incidence_rep <- function(n, rep, prob_T = 0.5) {
	set.seed(1e6 * 2L + 7L * n + rep)
	X <- data.frame(x1 = stats::rnorm(n), x2 = stats::rbinom(n, 1L, 0.5))
	des <- if (prob_T == 0.5) DesignFixedBernoulli$new(n = n, response_type = "incidence") else
		DesignFixedBernoulli$new(n = n, response_type = "incidence", prob_T = prob_T)
	des$add_all_subjects_to_experiment(X)
	des$assign_w_to_all_subjects()
	des$add_all_subject_responses(ys = stats::rbinom(n, 1L, stats::plogis(-0.5 + 0.5 * X$x1 + 0.5 * X$x2)))
	InferenceIncidLogBinomial$new(des, model_formula = ~ ., verbose = FALSE)
}

quiet_boundary <- function(expr) suppressWarnings(expr, classes = "edi_binomial_mle_boundary_warning")
cv <- function(o) o$.__enclos_env__$private$cached_values

# v1.0.7-TODO-4: the boundary-convergence fix in fast_log_binomial_regression.cpp reaches the MLE at
# these four reps (both binding rows held; rep 31's nll 29.164186 instead of 29.164199), and the
# gradient test is then defined at delta = estimate, so no substitution fires. The tests that need a
# substitution to fire run only on a binary without that fix; the TODO-4 test runs only with it.
has_todo4_boundary_fix <- function() {
	o <- cal_incidence_rep(50L, 31L)
	quiet_boundary(o$compute_estimate())
	nll <- o$.__enclos_env__$private$cached_mod$neg_ll
	isTRUE(is.finite(nll) && nll < 29.16419)
}

test_that("n = 50 rep 31: the LR interval is returned with a classed warning and a recorded reason", {
	skip_if(has_todo4_boundary_fix(), "v1.0.7-TODO-4: this rep no longer substitutes")
	o <- cal_incidence_rep(50L, 31L)
	w <- NULL
	ci <- withCallingHandlers(quiet_boundary(edi_result_strip(o$compute_ci(procedure = edi_asymp(test = "gradient")))),
		edi_lik_ci_lik_ratio_fallback = function(cnd) { w <<- cnd; invokeRestart("muffleWarning") })
	expect_s3_class(w, "edi_lik_ci_lik_ratio_fallback")
	expect_identical(w$testing_type, "gradient")
	expect_identical(w$substitute, "lik_ratio")
	expect_match(conditionMessage(w), "NOT a gradient interval", fixed = TRUE)
	lr <- quiet_boundary(edi_result_strip(o$compute_ci(procedure = edi_asymp(test = "lik_ratio"))))
	expect_equal(unname(ci), unname(lr), tolerance = 1e-8)
	expect_equal(unname(ci), c(-1.3235562, -0.1303495), tolerance = 1e-6)
	expect_named(ci, c("2.5%", "97.5%"))
	rec <- cv(o)$ci_fallback_reason[["gradient"]]
	expect_match(rec, "likelihood-ratio interval was returned", fixed = TRUE)
	expect_match(rec, "Kuhn-Tucker", fixed = TRUE)
	expect_false(o$is_nonestimable())
})

test_that("the substitution warns once per object, and the held NA warning is not shown", {
	skip_if(has_todo4_boundary_fix(), "v1.0.7-TODO-4: this rep no longer substitutes")
	o <- cal_incidence_rep(50L, 31L)
	classes <- character()
	collect <- function(expr) withCallingHandlers(quiet_boundary(expr),
		warning = function(cnd) { classes <<- c(classes, class(cnd)[1L]); invokeRestart("muffleWarning") })
	collect(edi_result_strip(o$compute_ci(procedure = edi_asymp(test = "gradient"))))
	expect_identical(classes, "edi_lik_ci_lik_ratio_fallback")
	classes <- character()
	ci2 <- collect(edi_result_strip(o$compute_ci(alpha = 0.10, procedure = edi_asymp(test = "gradient"))))
	expect_length(classes, 0L)
	expect_true(all(is.finite(ci2)))
})

test_that("n = 50 rep 30 @ prob_T 0.2: the substituted LR interval is a real LR interval (TODO-179 feasible null start)", {
	skip_if(has_todo4_boundary_fix(), "v1.0.7-TODO-4: this rep no longer substitutes")
	# Until 2026-11-09 the LR inversion here also failed (every null-refit start
	# was infeasible beyond the estimate) and fell back to the Wald interval.
	# v1.0.5 TODO-179 added a strictly feasible last-resort start to fit_null.
	o <- cal_incidence_rep(50L, 30L, prob_T = 0.2)
	w <- NULL
	ci <- withCallingHandlers(quiet_boundary(edi_result_strip(o$compute_ci(procedure = edi_asymp(test = "gradient")))),
		edi_lik_ci_lik_ratio_fallback = function(cnd) { w <<- cnd; invokeRestart("muffleWarning") })
	expect_s3_class(w, "edi_lik_ci_lik_ratio_fallback")
	expect_identical(w$substitute, "lik_ratio")
	lr <- quiet_boundary(edi_result_strip(o$compute_ci(procedure = edi_asymp(test = "lik_ratio"))))
	expect_equal(unname(ci), unname(lr), tolerance = 1e-8)
	expect_false("lik_ratio" %in% names(cv(o)$ci_fallback_reason))
	spec <- o$.__enclos_env__$private$get_likelihood_test_spec()
	lr_at <- function(d) 2 * (spec$neg_loglik(spec$fit_null(d)) - spec$neg_loglik(spec$full_fit))
	expect_equal(c(lr_at(ci[[1L]]), lr_at(ci[[2L]])), rep(stats::qchisq(0.95, 1), 2L), tolerance = 1e-3)
})

test_that("when the LR inversion itself fell back to Wald, the substitute is reported as Wald", {
	o <- cal_incidence_rep(50L, 30L, prob_T = 0.2)
	quiet_boundary(o$compute_estimate())
	priv <- o$.__enclos_env__$private
	priv$cached_values$ci_fallback_reason <- c(lik_ratio = "the root search returned no finite bounds")
	w <- NULL
	withCallingHandlers(edi_warn_log_binomial_gradient_ci_lik_ratio_substitution_once(o, priv),
		edi_lik_ci_lik_ratio_fallback = function(cnd) { w <<- cnd; invokeRestart("muffleWarning") })
	expect_s3_class(w, "edi_lik_ci_lik_ratio_fallback")
	expect_identical(w$substitute, "wald")
	expect_match(cv(o)$ci_fallback_reason[["gradient"]], "itself the Wald interval", fixed = TRUE)
})

test_that("an ordinary fit (n = 200 rep 2) inverts the gradient test itself: no substitution", {
	o <- cal_incidence_rep(200L, 2L)
	gradient <- edi_asymp(test = "gradient")
	expect_no_warning(ci <- quiet_boundary(edi_result_strip(o$compute_ci(procedure = gradient))), class = "edi_lik_ci_lik_ratio_fallback")
	expect_true(all(is.finite(ci)))
	expect_false("gradient" %in% names(cv(o)$ci_fallback_reason))
	check <- cal_incidence_rep(200L, 2L)
	p <- vapply(ci, function(delta) as.numeric(quiet_boundary(check$compute_pval(delta = delta, procedure = gradient))), numeric(1))
	expect_lte(max(abs(p - 0.05)), 1e-3)
	lr <- quiet_boundary(edi_result_strip(o$compute_ci(procedure = edi_asymp(test = "lik_ratio"))))
	expect_false(isTRUE(all.equal(unname(ci), unname(lr), tolerance = 1e-6)))
})

test_that("rep 140 uses a warned LR interval when the gradient crossing cannot be verified", {
	# v1.0.7-TODO-7: the gradient test is defined at the estimate, but the
	# upper search encounters a jump near a change in the binding rows.
	# Reproduce the original bisection path when the kernel offers choices.
	invert <- EDI:::pval_invert_ci_cpp
	if ("method" %in% names(formals(invert))) {
		testthat::local_mocked_bindings(pval_invert_ci_cpp = function(...) invert(..., method = "bisection"), .package = "EDI")
	}
	o <- cal_incidence_rep(50L, 140L)
	gradient <- edi_asymp(test = "gradient")
	est <- as.numeric(quiet_boundary(o$compute_estimate()))
	p <- as.numeric(quiet_boundary(o$compute_pval(delta = est, procedure = gradient)))
	expect_gt(p, 0.05)
	w <- NULL
	ci <- withCallingHandlers(quiet_boundary(edi_result_strip(o$compute_ci(procedure = gradient))),
		edi_lik_ci_wald_fallback_withheld = function(cnd) invokeRestart("muffleWarning"),
		edi_lik_ci_lik_ratio_fallback = function(cnd) { w <<- cnd; invokeRestart("muffleWarning") })
	expect_s3_class(w, "edi_lik_ci_lik_ratio_fallback")
	expect_identical(w$substitute, "lik_ratio")
	expect_match(cv(o)$ci_fallback_reason[["gradient"]], "likelihood-ratio interval was returned", fixed = TRUE)
	expect_true(all(is.finite(ci)))

	# Check the substituted bounds against the profile likelihood itself.
	spec <- o$.__enclos_env__$private$get_likelihood_test_spec()
	lr_stat <- vapply(ci, function(delta) {
		2 * (spec$neg_loglik(spec$fit_null(delta)) - spec$neg_loglik(spec$full_fit))
	}, numeric(1))
	expect_equal(unname(lr_stat), rep(stats::qchisq(0.95, 1), 2L), tolerance = 1e-3)
})

test_that("v1.0.7-TODO-4: the four former substitution reps now invert the gradient test itself", {
	skip_if_not(has_todo4_boundary_fix(), "installed EDI.so predates v1.0.7-TODO-4")
	for (spec in list(c(31, 0.5), c(4, 0.2), c(30, 0.2), c(81, 0.2))) {
		o <- cal_incidence_rep(50L, as.integer(spec[1]), prob_T = spec[2])
		expect_no_warning(ci <- quiet_boundary(edi_result_strip(o$compute_ci(procedure = edi_asymp(test = "gradient")))), class = "edi_lik_ci_lik_ratio_fallback")
		expect_true(all(is.finite(ci)), info = paste(spec, collapse = "@"))
		expect_false("gradient" %in% names(cv(o)$ci_fallback_reason), info = paste(spec, collapse = "@"))

		# The binomial score must be orthogonal to the binding face. Compute
		# it from the likelihood and use QR so duplicate bound rows are safe.
		priv <- o$.__enclos_env__$private
		quiet_boundary(o$compute_estimate())
		X <- priv$build_design_matrix()
		eta <- drop(X %*% priv$cached_mod$b)
		active <- eta >= -1.01e-6
		expect_true(any(active))
		score <- drop(crossprod(X, ifelse(priv$y == 1, 1, exp(eta) / expm1(eta))))
		residual <- qr.resid(qr(t(X[active, , drop = FALSE])), score)
		expect_lte(max(abs(residual)), 1e-6)
	}
})
