library(testthat)
library(EDI)

# inference_survival_rmst.R (InferenceSurvivalRestrictedMeanDiff) already has
# weighted/bootstrap-weights and all-censored bootstrap-fallback coverage in
# test-rmst-weighted-and-fallback-coverage.R. This file targets what that one
# does not reach: the ordinary (unweighted) compute_estimate()/
# compute_asymp_confidence_interval()/compute_asymp_two_sided_pval() Wald path
# with a genuinely finite Greenwood SE, the delta != 0 unsupported branch, the
# always-error compute_rand_confidence_interval(), and the left-/interval-
# censoring (has_general_censoring) dispatch to the Turnbull-NPMLE estimator
# and its bootstrap-fallback SE.

# Independent reference: per-arm KM restricted-mean and its Greenwood-type
# variance, computed from survival::survfit() output rather than calling any
# EDI internal, mirroring the variance formula documented in
# fast_survival_stats.cpp (Var(RMST) = sum_j A(t_j)^2 * d_j / (n_j*(n_j-d_j))).
# 2026-10-08: tau is now a shared horizon across both arms (the smaller of
# the two arms' own maxima), not each arm's own max(y) -- see
# inference_survival_rmst.R's updated roxygen and fast_survival_stats.cpp's
# rmst_from_km()/shared_tau plumbing (commit 288e6643). A per-arm-varying
# truncation horizon makes the RMST difference biased/non-comparable; this
# reference must use the same shared horizon the kernel now does.
km_rmst_and_se <- function(y, dead, tau) {
  fit <- survival::survfit(survival::Surv(y, dead) ~ 1)
  times <- c(0, fit$time)
  surv <- c(1, fit$surv)
  # Mirrors fast_survival_stats.cpp's rmst_from_km(): stop once a knot
  # reaches tau, clipping the final included interval at tau.
  area <- 0
  for (i in seq_along(times)) {
    if (times[i] >= tau) break
    interval_end <- if (i < length(times)) min(times[i + 1L], tau) else tau
    area <- area + surv[i] * (interval_end - times[i])
  }

  ev <- data.frame(time = fit$time, n.risk = fit$n.risk, n.event = fit$n.event, surv = fit$surv)
  ev <- ev[ev$n.event > 0 & ev$time < tau, , drop = FALSE]
  K <- nrow(ev)
  if (K == 0L) return(list(rmst = area, se = 0))
  A <- numeric(K)
  A[K] <- ev$surv[K] * (tau - ev$time[K])
  if (K > 1L) for (k in (K - 1L):1L) A[k] <- A[k + 1L] + ev$surv[k] * (ev$time[k + 1L] - ev$time[k])
  var_rmst <- 0
  for (k in seq_len(K)) {
    nj <- ev$n.risk[k]; dj <- ev$n.event[k]
    if (nj > dj) var_rmst <- var_rmst + A[k]^2 * dj / (nj * (nj - dj))
  }
  list(rmst = area, se = sqrt(var_rmst))
}

rmst_wald_fixture <- function() {
  ctrl_y <- c(1, 2, 3, 4, 5, 6); ctrl_dead <- c(1, 0, 1, 1, 0, 1)
  trt_y  <- c(1.5, 2.5, 3, 4, 5, 7); trt_dead <- c(1, 1, 0, 1, 1, 0)
  y <- c(ctrl_y, trt_y); dead <- c(ctrl_dead, trt_dead); w <- rep(0:1, each = 6L)

  des <- DesignFixedBernoulli$new(n = 12L, response_type = "survival", verbose = FALSE)
  des$add_all_subjects_to_experiment(data.frame(x = seq_len(12L)))
  des$overwrite_all_subject_assignments(w)
  des$add_all_subject_responses(
    ifelse(dead == 1, y, NA_real_),
    ifelse(dead == 0, y, NA_real_),
    ifelse(dead == 0, Inf, NA_real_)
  )

  shared_tau <- min(max(ctrl_y), max(trt_y))
  ref_c <- km_rmst_and_se(ctrl_y, ctrl_dead, shared_tau)
  ref_t <- km_rmst_and_se(trt_y, trt_dead, shared_tau)
  list(
    inf = InferenceSurvivalRestrictedMeanDiff$new(des, verbose = FALSE),
    rmst_diff = ref_t$rmst - ref_c$rmst,
    se_diff = sqrt(ref_t$se^2 + ref_c$se^2)
  )
}

test_that("unweighted compute_estimate matches an independent KM restricted-mean contrast and populates s_beta_hat_T", {
  f <- rmst_wald_fixture()
  expect_equal(f$inf$compute_estimate(), f$rmst_diff, tolerance = 1e-9)
  expect_equal(f$inf$.__enclos_env__$private$cached_values$s_beta_hat_T, f$se_diff, tolerance = 1e-9)

  # estimate_only = TRUE must skip the s_beta_hat_T side effect.
  f2 <- rmst_wald_fixture()
  expect_equal(f2$inf$compute_estimate(estimate_only = TRUE), f2$rmst_diff, tolerance = 1e-9)
  expect_null(f2$inf$.__enclos_env__$private$cached_values$s_beta_hat_T)
})

test_that("compute_asymp_confidence_interval uses the Greenwood-based Wald interval when SE is finite", {
  f <- rmst_wald_fixture()
  for (alpha in c(0.05, 0.2)) {
    ci <- edi_result_strip(f$inf$compute_ci(alpha = alpha, procedure = "auto"))
    mult <- stats::qnorm(1 - alpha / 2)
    expect_equal(unname(ci), c(f$rmst_diff - mult * f$se_diff, f$rmst_diff + mult * f$se_diff), tolerance = 1e-9)
  }
})

test_that("compute_asymp_two_sided_pval at delta = 0 matches the two-sided z-test, and a nonzero null is the shifted z-test", {
  f <- rmst_wald_fixture()
  f$inf$compute_estimate()
  pval <- edi_result_strip(f$inf$compute_pval(procedure = "auto"))
  z <- f$rmst_diff / f$se_diff
  expect_equal(pval, 2 * min(stats::pnorm(z), 1 - stats::pnorm(z)), tolerance = 1e-9)

  f2 <- rmst_wald_fixture()
  f2$inf$compute_estimate()
  # v1.1.0-TODO-299: compute_pval(procedure = edi_wald()) is the 1.0.x Wald test (compute_wald_two_sided_pval()),
  # which takes a shifted null; the 1.0.x compute_asymp_two_sided_pval() "TO-DO" refusal of a nonzero delta has no
  # verb. A nonzero delta now gives the Wald p-value at that null.
  z2 <- (f2$rmst_diff - 0.5) / f2$se_diff
  expect_equal(edi_result_strip(f2$inf$compute_pval(delta = 0.5, procedure = "auto")), 2 * stats::pnorm(-abs(z2)), tolerance = 1e-9)
})

test_that("compute_asymp_two_sided_pval no longer returns a silent Inf when called before compute_estimate() (bug fixed)", {
  # Previously: unlike compute_asymp_confidence_interval() (which guards with
  # `if (is.null(private$cached_values$beta_hat_T)) self$compute_estimate()`),
  # compute_asymp_two_sided_pval() had no such guard: calling it on a fresh
  # object with neither compute_estimate() nor compute_asymp_confidence_interval()
  # called first divided a NULL beta_hat_T by a freshly computed s_beta_hat_T,
  # yielding a zero-length z and a silent Inf (with a "no non-missing arguments
  # to min" warning) instead of the correct p-value. Fixed by adding the same
  # `if (is.null(private$cached_values$beta_hat_T)) self$compute_estimate()`
  # guard used by compute_asymp_confidence_interval().
  f <- rmst_wald_fixture()
  pval <- edi_result_strip(f$inf$compute_pval(procedure = "auto"))
  z <- f$rmst_diff / f$se_diff
  expect_equal(pval, 2 * min(stats::pnorm(z), 1 - stats::pnorm(z)), tolerance = 1e-9)
  expect_true(is.finite(pval))
})

test_that("compute_rand_confidence_interval always errors with the units-mismatch message", {
  f <- rmst_wald_fixture()
  # v1.1.0-TODO-299: the registry's classed refusal, reason rmst_randomization_ci_scale_mismatch.
  expect_error(
    f$inf$compute_ci(procedure = edi_randomization()),
    "does not support the randomization confidence interval: the randomization CI shifts survival times on the log scale",
    class = "edi_unsupported_procedure"
  )
})

general_censoring_design <- function() {
  # One interval-censored subject per arm (finite y_L and y_R) is sufficient
  # to flip Design$has_general_censoring() to TRUE; mix in exact-event and
  # ordinary right-censored subjects so the Turnbull fit is well identified.
  ys    <- c(1,   NA,  NA, 2.5, NA,  NA)
  y_Ls  <- c(NA,  3,   2,  NA,  4,   3)
  y_Rs  <- c(NA,  Inf, 5,  NA,  Inf, 6)
  w <- c(0, 0, 0, 1, 1, 1)
  des <- DesignFixedBernoulli$new(n = 6L, response_type = "survival", verbose = FALSE)
  des$add_all_subjects_to_experiment(data.frame(x = seq_len(6L)))
  des$overwrite_all_subject_assignments(w)
  des$add_all_subject_responses(ys, y_Ls, y_Rs)
  expect_true(des$has_general_censoring())
  des
}

test_that("general (interval-/left-) censoring routes compute_estimate through the Turnbull-NPMLE contrast", {
  skip_if_not_installed("interval")
  des <- general_censoring_design()
  inf <- InferenceSurvivalRestrictedMeanDiff$new(des, verbose = FALSE)
  reference <- EDI:::turnbull_npmle_stat_diff(
    des$get_y_L(), des$get_y_R(), des$get_w(), "restricted_mean", y = des$get_y()
  )
  expect_equal(inf$compute_estimate(estimate_only = TRUE), reference, tolerance = 1e-8)
})

test_that("general censoring: weighted re-estimation refits the weighted Turnbull NPMLE (DECISION-v1.2.0-TODO-282d), and Wald / native asymptotic procedures are refused", {
  skip_if_no_turnbull_native()
  des <- general_censoring_design()
  inf <- InferenceSurvivalRestrictedMeanDiff$new(des, verbose = FALSE)
  est <- InferenceSurvivalRestrictedMeanDiff$new(des, verbose = FALSE)$compute_estimate()
  p <- inf$.__enclos_env__$private
  p$current_bayesian_bootstrap_context <- p$build_bayesian_bootstrap_context()
  expect_identical(inf$compute_estimate_with_bootstrap_weights(rep(1, des$get_n())), est)
  inf <- InferenceSurvivalRestrictedMeanDiff$new(des, verbose = FALSE)

  # v1.1.0-TODO-299 / DECISION-v1.1.0-TODO-299x (d): 1.0.x compute_asymp_*() silently fell back to the
  # bootstrap here (no closed-form SE from interval::icfit()); under the verbs there is no default and the
  # Wald / native asymptotic procedures are refused, naming edi_bootstrap() as the replacement.
  for (proc in list("auto", edi_wald())) {
    err <- expect_error(inf$compute_ci(alpha = 0.1, procedure = proc), class = "edi_unsupported_procedure_error")
    expect_identical(err$reason, "no_interval_censoring_not_met")
    err <- expect_error(inf$compute_pval(procedure = proc), class = "edi_unsupported_procedure_error")
    expect_identical(err$reason, "no_interval_censoring_not_met")
  }
})

# ---- TODO-109: Turnbull path must keep exact events and use one shared tau ----

turnbull_km_area <- function(time, status, tau) {
  fit <- survival::survfit(survival::Surv(time, status) ~ 1)
  tt <- c(0, fit$time[fit$time < tau], tau)
  ss <- c(1, fit$surv[fit$time < tau])
  sum(ss * diff(tt))
}

test_that("Turnbull RMST keeps exact events (degenerate [t,t] intervals) and matches KM on exact+right-censored data", {
  skip_if_not_installed("interval")
  skip_if_not_installed("survival")
  y1 <- c(2, 4, 7, 9, 12); d1 <- c(1, 1, 0, 1, 0)   # treated
  y0 <- c(1, 3, 5, 6, 8);  d0 <- c(1, 0, 1, 1, 1)   # control
  y <- c(y1, y0); dead <- c(d1, d0); w <- rep(c(1, 0), each = 5)
  y_exact <- ifelse(dead == 1, y, NA_real_)
  y_L <- ifelse(dead == 1, NA_real_, y); y_R <- ifelse(dead == 1, NA_real_, Inf)
  tau <- min(max(y1), max(y0))
  ref <- turnbull_km_area(y1, d1, tau) - turnbull_km_area(y0, d0, tau)
  got <- EDI:::turnbull_npmle_stat_diff(y_L, y_R, w, "restricted_mean", y = y_exact)
  expect_equal(got, ref, tolerance = 1e-8)
  # Dropping y (the old behaviour) silently discards the exact events.
  expect_warning(old <- EDI:::turnbull_npmle_stat_diff(y_L, y_R, w, "restricted_mean"), "excluded")
  expect_false(isTRUE(all.equal(old, ref)))
})

test_that("Turnbull RMST uses one shared tau across arms and integrates all the way to it", {
  skip_if_not_installed("interval")
  skip_if_not_installed("survival")
  # Treated follow-up goes to 20, control only to 6; shared tau must be 6.
  y1 <- c(3, 8, 15, 20); d1 <- c(1, 1, 1, 0)
  y0 <- c(1, 2, 4, 6);   d0 <- c(1, 1, 1, 0)
  y <- c(y1, y0); dead <- c(d1, d0); w <- rep(c(1, 0), each = 4)
  y_exact <- ifelse(dead == 1, y, NA_real_)
  y_L <- ifelse(dead == 1, NA_real_, y); y_R <- ifelse(dead == 1, NA_real_, Inf)
  ref <- turnbull_km_area(y1, d1, 6) - turnbull_km_area(y0, d0, 6)
  expect_equal(EDI:::turnbull_npmle_stat_diff(y_L, y_R, w, "restricted_mean", y = y_exact), ref, tolerance = 1e-8)
  # Explicit tau is honoured and integrates to tau even past the last event.
  ref5 <- turnbull_km_area(y1, d1, 5) - turnbull_km_area(y0, d0, 5)
  expect_equal(EDI:::turnbull_npmle_stat_diff(y_L, y_R, w, "restricted_mean", y = y_exact, tau = 5), ref5, tolerance = 1e-8)
})

test_that("Turnbull-path RMST and KM-median estimates depend on exact-event times", {
  skip_if_not_installed("interval")
  mk <- function(ys) {
    y_Ls <- c(NA, 3, 2, NA, 4, 3, NA, NA, 1, 2)
    y_Rs <- c(NA, Inf, 5, NA, Inf, 6, NA, NA, 4, 7)
    des <- DesignFixedBernoulli$new(n = 10L, response_type = "survival", verbose = FALSE)
    des$add_all_subjects_to_experiment(data.frame(x = 1:10))
    des$overwrite_all_subject_assignments(c(0, 0, 0, 1, 1, 1, 0, 1, 0, 1))
    des$add_all_subject_responses(ys, y_Ls, y_Rs)
    des
  }
  d1 <- mk(c(1, NA, NA, 2.5, NA, NA, 3.5, 6, NA, NA))
  d2 <- mk(c(0.5, NA, NA, 4.5, NA, NA, 1.0, 9, NA, NA))
  r <- function(d) InferenceSurvivalRestrictedMeanDiff$new(d, verbose = FALSE)$compute_estimate(estimate_only = TRUE)
  m <- function(d) InferenceSurvivalKMDiff$new(d, verbose = FALSE)$compute_estimate(estimate_only = TRUE)
  expect_false(isTRUE(all.equal(r(d1), r(d2))))
  expect_false(isTRUE(all.equal(m(d1), m(d2))))
})
