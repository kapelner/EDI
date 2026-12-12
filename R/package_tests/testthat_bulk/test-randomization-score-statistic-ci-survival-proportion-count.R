library(testthat)
library(EDI)

# v1.1.0-TODO-300 (randomization_score_statistic_all_classes.md TODO-13, survival / proportion / count parts;
# DECISION-v1.1.0-TODO-300f and its two amendments): the score randomization statistic at delta != 0 and its CI,
# compute_ci(edi_randomization(statistic = "score")), on each response type's shift (the one its default
# randomization CI inverts):
#   survival (Weibull AFT): log-time shift, treated times times exp(delta), censoring times shifted alongside, general
#     censoring through randomization_null_censoring_bounds(); InferenceSurvivalWeibullRegr,
#     InferenceSurvivalKKWeibullMarginal, InferenceSurvivalGLMMWeibullFrailtyNormalOneLik, ...LoggammaOneLik;
#   proportion: logit shift, refused with exact 0 / 1; the delta interval is reported for the logit-scale classes and
#     mapped to the mean difference tau(delta) = mean(y(1) - y(0)) for InferencePropGCompMeanDiff;
#   count: rounded log shift y(1) = round(y(0) exp(delta)), approximate (rounding; zeros never move).
# Under H_delta the imputed control outcomes y0(delta) are w-free, so one null fit per delta serves every redraw.
# Checked here: the imputation; p(delta) against a hand computation (the hook at delta = the hook at 0 on a copy whose
# response is y0) on supplied draws, also through the verb; CI endpoints against brute-force grid inversion; censoring
# under the shift and an interval-censored case; tau monotone and the mapped interval against a hand inversion; the
# exact-0/1 refusal; replay (DECISION-v1.0.7-TODO-229) / transform / marginal-estimand refusals; coverage by simulation (proportion under a
# constant logit shift; count at low and moderate means incl. a zero-heavy case, reported, not asserted to nominal);
# width and time against the default statistic's CI.

score_ci_exports_loaded <- function() {
	ok <- tryCatch({
		EDI:::count_null_unit_scores_cpp("poisson", c(0, 1, 3), cbind(1, c(0, 1, 2)), c(0.1, 0.2))
		d <- EDI:::kk_stacked_null_design_cpp(c(1, 2, 4), matrix(numeric(0), 3, 0), c(1L, 1L, 0L))
		EDI:::kk_cpoisson_null_unit_scores_cpp(d$X, c(1, 2, 4), d$unit_a, d$unit_b, numeric(ncol(d$X)))
		EDI:::weibull_null_unit_scores_cpp(cbind(1, c(0, 1, 2, 3)), c(1, 2, 3, 4), dead = c(1, 1, 0, 1), general = FALSE)
		EDI:::proportion_null_unit_scores_cpp("fractional_logit", matrix(1, 4, 1), c(0.2, 0.4, 0.6, 0.5))
		EDI:::zoib_null_unit_scores_cpp(c(0.2, 0.4, 0.6, 0.5, 0), matrix(1, 5, 1), matrix(1, 5, 1))
		EDI:::kk_gee_null_unit_scores_cpp(cbind(1, c(0, 1, 0, 1)), c(1, 2, 0, 3), 1:4, "poisson")
		EDI:::kk_glmm_null_unit_scores_cpp("poisson", matrix(1, 4, 1), c(1, 2, 0, 3), c(1L, 1L, 2L, 3L), n_units = 4L)
		EDI:::kk_clayton_null_unit_scores_cpp(matrix(1, 4, 1), c(1, 2, 3, 4), c(1, 0, 1, 1), matrix(c(1L, 2L), 1))
		TRUE
	}, error = function(e) FALSE)
	isTRUE(ok)
}
skip_without_score_ci_exports <- function() {
	skip_if_not(score_ci_exports_loaded(),
		"needs the owner's build: the v1.1.0-TODO-300 survival / proportion / KK mixed score exports are not in the loaded EDI.so")
}
skip_if_not_installed("quantreg")

add_surv <- function(des, y, d) {
	des$add_all_subject_responses(ys = ifelse(d == 1, y, NA_real_), y_Ls = ifelse(d == 1, NA_real_, y),
		y_Rs = ifelse(d == 1, NA_real_, Inf))
}
new_des <- function(kk, rt, n) {
	if (kk) {
		des <- DesignSeqOneByOneKK14$new(response_type = rt, n = n, verbose = FALSE)
		X <- data.frame(x1 = rnorm(n), x2 = rnorm(n))
		for (i in seq_len(n)) des$add_one_subject_to_experiment_and_assign(X[i, , drop = FALSE])
	} else {
		des <- DesignFixedBernoulli$new(n = n, response_type = rt, verbose = FALSE)
		X <- data.frame(x1 = rnorm(n), x2 = rnorm(n))
		des$add_all_subjects_to_experiment(X)
		des$assign_w_to_all_subjects()
	}
	list(des = des, X = X, w = des$get_w())
}
# A true log-time shift with the censoring times shifted alongside (the sharp null holds exactly).
surv_data <- function(seed, kk = FALSE, n = 50L, effect = 0.5) {
	set.seed(seed)
	d <- new_des(kk, "survival", n)
	t0 <- stats::rweibull(n, 1.5, exp(0.6 * d$X$x1)); c0 <- stats::rexp(n, 0.3)
	add_surv(d$des, pmin(t0, c0) * exp(effect * d$w), as.numeric(t0 <= c0))
	d$des
}
# A constant logit shift of beta control outcomes.
prop_data <- function(seed, kk = FALSE, n = 50L, effect = 0.5, zeros = 0L, ones = 0L) {
	set.seed(seed)
	d <- new_des(kk, "proportion", n)
	mu <- stats::plogis(0.2 + 0.5 * d$X$x1)
	y0 <- stats::rbeta(n, mu * 12, (1 - mu) * 12)
	y <- ifelse(d$w == 1, stats::plogis(stats::qlogis(y0) + effect), y0)
	if (zeros > 0L) y[sample(n, zeros)] <- 0
	if (ones > 0L) y[sample(which(y > 0), ones)] <- 1
	d$des$add_all_subject_responses(y)
	d$des
}
# Independent Poisson / NB counts with rate ratio exp(effect); "zero" is the zero-heavy NB (size 1, mean ~0.5).
count_data <- function(seed, kk = FALSE, n = 50L, effect = 0.4, kind = c("pois", "zero")) {
	kind <- match.arg(kind)
	set.seed(seed)
	d <- new_des(kk, "count", n)
	mu <- if (kind == "zero") exp(-0.8 + 0.4 * d$X$x1 + effect * d$w) else exp(0.6 + 0.3 * d$X$x1 + effect * d$w)
	d$des$add_all_subject_responses(if (kind == "zero") stats::rnbinom(n, size = 1, mu = mu) else stats::rpois(n, mu))
	d$des
}

surv_classes <- c(InferenceSurvivalWeibullRegr = FALSE, InferenceSurvivalKKWeibullMarginal = TRUE,
	InferenceSurvivalGLMMWeibullFrailtyNormalOneLik = TRUE, InferenceSurvivalGLMMWeibullFrailtyLoggammaOneLik = TRUE)
prop_classes <- c(InferencePropBetaRegr = FALSE, InferencePropFractionalLogit = FALSE, InferencePropZeroOneInflatedBetaRegr = FALSE,
	InferencePropGCompMeanDiff = FALSE, InferencePropQuantileRegr = FALSE, InferencePropKKQuantileRegrOneLik = TRUE)
count_classes <- c(InferenceCountPoisson = FALSE, InferenceCountQuasiPoisson = FALSE, InferenceCountRobustPoisson = FALSE,
	InferenceCountNegBin = FALSE, InferenceCountHurdlePoisson = FALSE, InferenceCountHurdleNegBin = FALSE,
	InferenceCountZeroInflatedPoisson = FALSE, InferenceCountZeroInflatedNegBin = FALSE,
	InferenceCountKKCondPoissonOneLik = TRUE, InferenceCountKKGLMM = TRUE, InferenceCountPoissonKKGEE = TRUE,
	InferenceCountKKHurdlePoissonOneLik = TRUE)
all_classes <- c(surv_classes, prop_classes, count_classes)
# DECISION-v1.1.0-TODO-300v (owner 2026-12-07): the zero-inflated classes report the connected component; the hurdle
# classes refuse the score CI (their score p-value at any delta is still offered).
two_part_count <- c("InferenceCountZeroInflatedPoisson", "InferenceCountZeroInflatedNegBin")
hurdle_count <- c("InferenceCountHurdlePoisson", "InferenceCountHurdleNegBin", "InferenceCountKKHurdlePoissonOneLik")
data_for <- function(cl, seed, ...) {
	kk <- all_classes[[cl]]
	if (cl %in% names(surv_classes)) surv_data(seed, kk, ...) else if (cl %in% names(prop_classes)) prop_data(seed, kk, ...) else count_data(seed, kk, ...)
}

priv_of <- function(inf) inf$.__enclos_env__$private
no_progress <- edi_control(show_progress = FALSE)
hand_pval <- function(t0s, t) {
	tol <- EDI:::rand_tie_tolerance(t0s, t)
	ge <- sum(t0s >= t - tol); le <- sum(t0s <= t + tol)
	min(1, 2 * (1 + min(ge, le)) / (1 + length(t0s)))
}
# The imputed control outcomes by hand (the same shift as the default randomization CI's, inverse, at the observed w).
hand_y0 <- function(p, delta) {
	y <- p$y; w <- as.numeric(p$w); tr <- w == 1
	switch(p$des_obj_priv_int$response_type,
		survival = { y[tr] <- y[tr] * exp(-delta); y },
		count = { y[tr] <- round(y[tr] * exp(-delta)); y },
		proportion = { y[tr] <- stats::plogis(stats::qlogis(y[tr]) - delta); y })
}
# The same class on the same design with the response (and bounds) replaced by the imputed control outcomes.
shifted_copy <- function(cl, des, delta) {
	inf <- get(cl)$new(des, verbose = FALSE)
	p <- priv_of(inf)
	y0 <- hand_y0(p, delta)
	if (isTRUE(p$has_general_censoring)) {
		tr <- as.numeric(p$w) == 1
		yl <- p$y_L; yr <- p$y_R
		yl[tr] <- yl[tr] * exp(-delta); yr[tr] <- yr[tr] * exp(-delta)
		p$y_L <- yl; p$y_R <- yr
	}
	p$y <- y0
	p$cached_values <- list()
	inf
}
score_ci_quiet <- function(p, ...) suppressMessages(p$compute_score_rand_confidence_interval(...))

test_that("the imputed control outcomes are each response type's shift (inverse, at the observed w)", {
	ds <- surv_data(1)
	p <- priv_of(InferenceSurvivalWeibullRegr$new(ds, verbose = FALSE))
	imp <- EDI:::rand_score_imputed_controls(p, 0.7)
	tr <- p$w == 1
	expect_equal(imp$y[tr], p$y[tr] * exp(-0.7))
	expect_identical(imp$y[!tr], p$y[!tr])
	# censored and event times alike
	expect_true(any(p$dead[tr] == 0) && any(p$dead[tr] == 1))
	expect_null(imp$y_L)
	dc <- count_data(1)
	p <- priv_of(InferenceCountPoisson$new(dc, verbose = FALSE))
	imp <- EDI:::rand_score_imputed_controls(p, 0.4)
	expect_equal(as.numeric(imp$y), as.numeric(hand_y0(p, 0.4)))
	expect_true(all(imp$y == round(imp$y)))
	# approximate: rounding is not invertible
	tr <- p$w == 1
	expect_false(isTRUE(all.equal(round(imp$y[tr] * exp(0.4)), as.numeric(p$y[tr]))))
	dp <- prop_data(1)
	p <- priv_of(InferencePropBetaRegr$new(dp, verbose = FALSE))
	imp <- EDI:::rand_score_imputed_controls(p, -0.3)
	expect_equal(imp$y, hand_y0(p, -0.3))
	expect_identical(EDI:::rand_score_imputed_controls(p, 0)$y, p$y)
})

test_that("p(delta) equals a hand computation on supplied draws (the null fit on the imputed control outcomes)", {
	skip_without_score_ci_exports()
	for (cl in names(all_classes)) {
		des <- data_for(cl, 11)
		inf <- get(cl)$new(des, verbose = FALSE)
		p <- priv_of(inf)
		W <- p$generate_permutations(199L)$w_mat
		for (delta in c(-0.4, 0.3)) {
			r_delta <- p$rand_score_residuals(delta = delta)
			expect_true(length(r_delta) == p$n && all(is.finite(r_delta)), info = paste(cl, delta))
			r_ref <- priv_of(shifted_copy(cl, des, delta))$rand_score_residuals()
			expect_equal(r_delta, r_ref, tolerance = 1e-8, info = paste(cl, delta))
			ref <- hand_pval(as.numeric(crossprod(W, r_delta)), sum(p$w * r_delta))
			expect_identical(p$compute_score_rand_pval(r = 199L, delta = delta, permutations = list(w_mat = W)), ref,
				info = paste(cl, delta))
		}
		# the object's response and cache are restored (delta = 0 scores unchanged, still cached once)
		expect_identical(p$rand_score_residuals(), priv_of(get(cl)$new(des, verbose = FALSE))$rand_score_residuals(), info = cl)
	}
	# the verb's delta is on the same shift scale
	for (cl in c("InferenceSurvivalWeibullRegr", "InferencePropBetaRegr", "InferenceCountPoisson", "InferenceCountNegBin")) {
		des <- data_for(cl, 12)
		inf <- get(cl)$new(des, verbose = FALSE)
		p <- priv_of(inf)
		W <- p$generate_permutations(199L)$w_mat
		pv <- edi_result_strip(inf$compute_pval(delta = 0.3, procedure = edi_randomization(r = 199L, statistic = "score",
			permutations = list(w_mat = W)), control = no_progress))
		expect_identical(pv, p$compute_score_rand_pval(r = 199L, delta = 0.3, permutations = list(w_mat = W)), info = cl)
	}
})

test_that("the hurdle classes refuse the score CI (DECISION-v1.1.0-TODO-300v)", {
	skip_without_score_ci_exports()
	for (cl in hurdle_count) {
		inf <- get(cl)$new(data_for(cl, 21), verbose = FALSE)
		err <- tryCatch(priv_of(inf)$compute_score_rand_confidence_interval(r = 51L), error = function(e) e)
		expect_s3_class(err, "edi_unsupported_procedure")
		expect_identical(err$reason, "rand_score_ci_hurdle_not_supported", info = cl)
		expect_error(inf$compute_ci(procedure = edi_randomization(r = 51L, statistic = "score"), control = no_progress),
			class = "edi_unsupported_procedure_error", info = cl)
	}
})

test_that("CI endpoints agree with brute-force inversion of the score p-value on a delta grid", {
	skip_without_score_ci_exports()
	for (cl in setdiff(names(all_classes), hurdle_count)) {
		des <- data_for(cl, 21)
		inf <- get(cl)$new(des, verbose = FALSE)
		p <- priv_of(inf)
		W <- p$generate_permutations(199L)$w_mat
		radius_hit <- FALSE
		ci <- withCallingHandlers(p$compute_score_rand_confidence_interval(alpha = 0.05, r = 199L, permutations = list(w_mat = W)),
			message = function(m) { radius_hit <<- TRUE; invokeRestart("muffleMessage") })
		ci_d <- if (cl == "InferencePropGCompMeanDiff") attr(ci, "rand_score_logit_shift_ci") else ci
		expect_true(all(is.finite(ci_d)) && ci_d[1] < ci_d[2], info = cl)
		expect_false(radius_hit, info = cl)
		width <- diff(ci_d)
		h <- width / 60
		grid <- seq(ci_d[1] - 0.3 * width, ci_d[2] + 0.3 * width, by = h)
		pv <- vapply(grid, function(d) suppressWarnings(p$compute_score_rand_pval(r = 199L, delta = d, permutations = list(w_mat = W))), numeric(1))
		# a null fit can fail at an isolated delta (NA, counted as not accepted by the search); rare
		expect_true(sum(!is.finite(pv)) <= 2L, info = paste(cl, sum(!is.finite(pv))))
		ok <- is.finite(pv) & pv >= 0.05
		if (cl %in% two_part_count) {
			# DECISION-v1.1.0-TODO-300v (a): the connected run of accepted grid points that contains the interval's
			# middle (far out these classes accept again: the shift has turned the treated control counts into zeros).
			# (an isolated NA, a failed null fit, does not break the run)
			conn <- ok | !is.finite(pv)
			mid <- which.min(abs(grid - mean(ci_d)))
			lo <- mid; while (lo > 1L && conn[lo - 1L]) lo <- lo - 1L
			hi <- mid; while (hi < length(grid) && conn[hi + 1L]) hi <- hi + 1L
			ok[-(lo:hi)] <- FALSE
			pv[-(lo:hi)] <- 0
		}
		acc <- grid[ok]
		slack <- h + 0.02 * width
		expect_true(ci_d[1] <= min(acc) + 1e-9 && ci_d[1] >= min(acc) - slack, info = paste(cl, ci_d[1], min(acc)))
		expect_true(ci_d[2] >= max(acc) - 1e-9 && ci_d[2] <= max(acc) + slack, info = paste(cl, ci_d[2], max(acc)))
		expect_true(all(!ok[grid < ci_d[1] - slack | grid > ci_d[2] + slack]), info = cl)
	}
})

test_that("survival: censoring times move with the shift; interval censoring through the null bounds", {
	skip_without_score_ci_exports()
	des <- surv_data(31)
	inf <- InferenceSurvivalWeibullRegr$new(des, verbose = FALSE)
	p <- priv_of(inf)
	# shifting only the event times (censoring times left) is a different null: different scores
	alt <- InferenceSurvivalWeibullRegr$new(des, verbose = FALSE)
	pa <- priv_of(alt)
	tr <- pa$w == 1 & pa$dead == 1
	pa$y[tr] <- pa$y[tr] * exp(-0.5)
	expect_false(isTRUE(all.equal(p$rand_score_residuals(delta = 0.5), pa$rand_score_residuals())))
	# interval / left / right / exact mix
	set.seed(32); n <- 60L
	d <- new_des(FALSE, "survival", n)
	t <- stats::rweibull(n, 1.5, exp(0.5 * d$w + 0.5 * d$X$x1))
	kind <- sample(c("exact", "right", "interval", "left"), n, replace = TRUE, prob = c(0.4, 0.2, 0.3, 0.1))
	ys <- ifelse(kind == "exact", t, NA_real_)
	yL <- ifelse(kind == "right", t * 0.8, ifelse(kind == "interval", t * 0.7, ifelse(kind == "left", 0, NA_real_)))
	yR <- ifelse(kind == "right", Inf, ifelse(kind == "interval", t * 1.4, ifelse(kind == "left", t * 1.3, NA_real_)))
	d$des$add_all_subject_responses(ys = ys, y_Ls = yL, y_Rs = yR)
	inf <- InferenceSurvivalWeibullRegr$new(d$des, verbose = FALSE)
	p <- priv_of(inf)
	expect_true(isTRUE(p$has_general_censoring))
	imp <- EDI:::rand_score_imputed_controls(p, 0.6)
	b <- p$randomization_null_censoring_bounds(w_new = rep(0, n), delta = 0.6, transform_responses = "log", response_type = "survival")
	expect_identical(imp$y_L, b$y_L); expect_identical(imp$y_R, b$y_R)
	trw <- p$w == 1
	expect_equal(imp$y_L[trw], p$y_L[trw] * exp(-0.6))
	expect_true(all(imp$y_R[trw & is.infinite(p$y_R)] == Inf) && all(imp$y_L[trw & p$y_L %in% 0] == 0))
	r_delta <- p$rand_score_residuals(delta = 0.6)
	expect_equal(r_delta, priv_of(shifted_copy("InferenceSurvivalWeibullRegr", d$des, 0.6))$rand_score_residuals(), tolerance = 1e-8)
	# the bounds are restored after the call
	expect_identical(p$y_L, priv_of(InferenceSurvivalWeibullRegr$new(d$des, verbose = FALSE))$y_L)
	W <- p$generate_permutations(199L)$w_mat
	ci <- score_ci_quiet(p, r = 199L, permutations = list(w_mat = W))
	expect_true(all(is.finite(ci)) && ci[1] < ci[2])
	expect_true(p$compute_score_rand_pval(r = 199L, delta = mean(ci), permutations = list(w_mat = W)) >= 0.05)
	expect_true(p$compute_score_rand_pval(r = 199L, delta = ci[2] + 0.2, permutations = list(w_mat = W)) < 0.05)
	# (the frailty classes accept exact and right-censored data only: their constructors refuse general censoring)
})

test_that("proportion: tau(delta) is strictly increasing and the g-computation CI is the mapped delta interval", {
	skip_without_score_ci_exports()
	des <- prop_data(41)
	g <- InferencePropGCompMeanDiff$new(des, verbose = FALSE)
	p <- priv_of(g)
	grid <- seq(-4, 4, by = 0.05)
	tau <- EDI:::rand_score_logit_shift_mean_difference(p$y, p$w, grid)
	expect_true(all(diff(tau) > 0))
	expect_equal(EDI:::rand_score_logit_shift_mean_difference(p$y, p$w, 0), 0)
	lim <- EDI:::rand_score_logit_shift_mean_difference(p$y, p$w, c(-Inf, Inf))
	expect_true(lim[1] < min(tau) && lim[2] > max(tau) && lim[1] >= -1 && lim[2] <= 1)
	# a hand imputation of both potential outcomes
	l <- stats::qlogis(p$y); w <- p$w
	expect_equal(EDI:::rand_score_logit_shift_mean_difference(p$y, w, 0.7),
		mean(ifelse(w == 1, p$y, stats::plogis(l + 0.7)) - ifelse(w == 1, stats::plogis(l - 0.7), p$y)))
	W <- p$generate_permutations(199L)$w_mat
	ci <- score_ci_quiet(p, r = 199L, permutations = list(w_mat = W))
	cd <- attr(ci, "rand_score_logit_shift_ci")
	expect_equal(as.numeric(ci), EDI:::rand_score_logit_shift_mean_difference(p$y, p$w, cd))
	# its delta interval inverts the same scores as the fractional logit's (same working model; searched from another
	# start, so equal up to the search tolerance)
	fl <- InferencePropFractionalLogit$new(des, verbose = FALSE)
	cf <- score_ci_quiet(priv_of(fl), r = 199L, permutations = list(w_mat = W))
	expect_equal(as.numeric(cd), as.numeric(cf), tolerance = 0.03)
	# hand inversion on a grid, then mapped
	gd <- seq(cd[1] - 0.3, cd[2] + 0.3, by = 0.005)
	pv <- vapply(gd, function(d) p$compute_score_rand_pval(r = 199L, delta = d, permutations = list(w_mat = W)), numeric(1))
	acc <- range(gd[pv >= 0.05])
	expect_equal(as.numeric(ci), EDI:::rand_score_logit_shift_mean_difference(p$y, p$w, acc), tolerance = 0.01)
	# the verb offers it (the refit statistic's randomization CI is refused for this class: its delta bounds are not
	# on the mean-difference scale; the default, "auto", is the score interval, DECISION-v1.1.0-TODO-300w (c))
	g2 <- InferencePropGCompMeanDiff$new(des, verbose = FALSE); g2$set_seed(3)
	cv <- edi_result_strip(suppressMessages(g2$compute_ci(procedure = edi_randomization(r = 199L, statistic = "score"), control = no_progress)))
	expect_true(all(is.finite(cv)) && cv[1] < g2$compute_estimate() && g2$compute_estimate() < cv[2])
	expect_error(InferencePropGCompMeanDiff$new(des, verbose = FALSE)$compute_ci(procedure = edi_randomization(r = 51L, statistic = "estimate"), control = no_progress))
})

test_that("proportion: exact 0 / 1 responses refuse the score CI and the shifted p-value (delta = 0 still runs)", {
	skip_without_score_ci_exports()
	des <- prop_data(42, zeros = 2L, ones = 1L)
	for (cl in names(prop_classes)) {
		if (prop_classes[[cl]]) next
		inf <- get(cl)$new(des, verbose = FALSE)
		p <- priv_of(inf)
		expect_error(p$compute_score_rand_confidence_interval(r = 51L), class = "edi_rand_ci_exact_zero_one_refused", info = cl)
		expect_error(inf$compute_ci(procedure = edi_randomization(r = 51L, statistic = "score"), control = no_progress), info = cl)
		expect_error(p$compute_score_rand_pval(r = 51L, delta = 0.4), class = "edi_rand_ci_exact_zero_one_refused", info = cl)
		pv <- suppressWarnings(p$compute_score_rand_pval(r = 51L))
		expect_true(is.finite(pv) || cl == "InferencePropZeroOneInflatedBetaRegr", info = cl)
	}
})

test_that("refusals: replay designs, transforms, a marginal estimand at delta != 0, classes without the shift", {
	skip_without_score_ci_exports()
	# DECISION-v1.0.7-TODO-229: KK21 replay refuses the score CI (its draws change with delta); KK21stepwise replay
	# refuses as before.
	build <- function(ctor) {
		set.seed(51); n <- 40L
		des <- ctor$new(response_type = "count", n = n, verbose = FALSE, condition_on_ws_for_rand_tests = FALSE)
		X <- data.frame(x = rnorm(n))
		for (t in seq_len(n)) {
			des$add_one_subject_to_experiment_and_assign(X[t, , drop = FALSE])
			EDI:::add_bounded_response_to_design(des, t, list(y = rpois(1, 2), y_L = NA, y_R = NA))
		}
		des
	}
	expect_score_kk21_replay_ci_rules(build, c("InferenceCountKKCondPoissonOneLik", "InferenceCountPoisson"),
		ci = function(inf, r) priv_of(inf)$compute_score_rand_confidence_interval(r = r))
	inf <- InferenceCountPoisson$new(count_data(52), verbose = FALSE)
	expect_error(priv_of(inf)$compute_score_rand_pval(r = 51L, delta = 0.5, transform_responses = "log"), "transform_responses")
	expect_error(edi_test_removed_method(inf, "compute_rand_confidence_interval")(r = 51L, type = "score", args_for_type = list(a = 1)), "args_for_type")
	# the hurdle Poisson's marginal estimand has no shift null: delta != 0 refused, delta = 0 runs
	hp <- InferenceCountHurdlePoisson$new(count_data(53), verbose = FALSE)
	ph <- priv_of(hp)
	edi_test_set_estimand(hp, "marginal_mean_diff")
	err <- tryCatch(ph$rand_score_residuals(delta = 0.4), error = function(e) e)
	expect_s3_class(err, "edi_unsupported_procedure")
	expect_identical(err$reason, "rand_score_shift_requires_conditional_estimand")
	expect_true(all(is.finite(ph$rand_score_residuals())))
	# Cox (log hazard ratio: no shift null) keeps refusing the score CI
	cox <- InferenceSurvivalCoxPHRegr$new(surv_data(54), verbose = FALSE)
	err <- tryCatch(priv_of(cox)$compute_score_rand_confidence_interval(r = 51L), error = function(e) e)
	expect_identical(err$reason, "rand_score_ci_requires_additive_shift")
	expect_error(cox$compute_ci(procedure = edi_randomization(r = 51L, statistic = "score"), control = no_progress))
	# the KK proportion GLMM (not in the decision's list) keeps the delta = 0 refusal
	kp <- InferencePropKKGLMM$new(prop_data(55, kk = TRUE), verbose = FALSE)
	expect_error(priv_of(kp)$compute_score_rand_pval(r = 51L, delta = 0.5), "delta = 0")
})

test_that("verb, old method and private method give the same interval on the same seed", {
	skip_without_score_ci_exports()
	for (cl in c("InferenceSurvivalWeibullRegr", "InferencePropBetaRegr", "InferenceCountNegBin")) {
		des <- data_for(cl, 61)
		a <- get(cl)$new(des, verbose = FALSE); a$set_seed(7)
		ci_verb <- edi_result_strip(suppressMessages(a$compute_ci(procedure = edi_randomization(r = 199L, statistic = "score"), control = no_progress)))
		b <- get(cl)$new(des, verbose = FALSE); b$set_seed(7)
		W <- priv_of(b)$generate_permutations(199L)$w_mat
		ci_priv <- score_ci_quiet(priv_of(b), alpha = 0.05, r = 199L, permutations = list(w_mat = W))
		expect_equal(unname(ci_verb), unname(ci_priv), tolerance = 1e-12, info = cl)
	}
})

test_that("coverage by simulation: proportion under a constant logit shift (asserted loosely)", {
	skip_without_score_ci_exports()
	skip_on_cran()
	for (cl in c("InferencePropBetaRegr", "InferencePropGCompMeanDiff")) {
		covered <- vapply(seq_len(100L), function(s) {
			set.seed(8000L + s)
			d <- new_des(FALSE, "proportion", 50L)
			mu <- stats::plogis(0.2 + 0.5 * d$X$x1)
			y0 <- stats::rbeta(50L, mu * 12, (1 - mu) * 12); y1 <- stats::plogis(stats::qlogis(y0) + 0.5)
			d$des$add_all_subject_responses(ifelse(d$w == 1, y1, y0))
			truth <- if (cl == "InferencePropGCompMeanDiff") mean(y1 - y0) else 0.5
			inf <- get(cl)$new(d$des, verbose = FALSE); inf$set_seed(s)
			ci <- score_ci_quiet(priv_of(inf), r = 199L)
			isTRUE(ci[1] <= truth && truth <= ci[2])
		}, logical(1))
		# nominal 0.95, exact under this DGP; MC SE ~0.022 at 100 reps
		expect_true(mean(covered) >= 0.87, info = paste(cl, mean(covered)))
	}
})

test_that("coverage by simulation: count at low and moderate means incl. a zero-heavy case (reported, approximate)", {
	skip_without_score_ci_exports()
	skip_on_cran()
	for (kind in c("pois", "zero")) for (cl in c("InferenceCountPoisson", "InferenceCountNegBin")) {
		res <- vapply(seq_len(60L), function(s) {
			inf <- get(cl)$new(count_data(9000L + s, kind = kind), verbose = FALSE); inf$set_seed(s)
			ci <- suppressWarnings(score_ci_quiet(priv_of(inf), r = 199L))
			c(isTRUE(ci[1] <= 0.4 && 0.4 <= ci[2]), all(is.finite(ci)))
		}, numeric(2))
		message(sprintf("score CI coverage, %s, %s counts (60 reps, n = 50, nominal 0.95, approximate): %.3f",
			cl, kind, mean(res[1, ])))
		# not asserted to nominal (the rounded shift is approximate); every interval is finite
		expect_true(all(res[2, ] == 1), info = paste(cl, kind))
		expect_true(mean(res[1, ]) >= 0.6, info = paste(cl, kind, mean(res[1, ])))
	}
})

test_that("width and time against the refit (estimate) statistic's CI on the same data", {
	skip_without_score_ci_exports()
	skip_on_cran()
	for (cl in c("InferenceSurvivalWeibullRegr", "InferencePropBetaRegr", "InferenceCountPoisson")) {
		out <- vapply(1:4, function(s) {
			des <- data_for(cl, 6000L + s)
			a <- get(cl)$new(des, verbose = FALSE); a$set_seed(s)
			b <- get(cl)$new(des, verbose = FALSE); b$set_seed(s)
			ts <- system.time(cs <- edi_result_strip(suppressMessages(a$compute_ci(procedure = edi_randomization(r = 199L, statistic = "score"), control = no_progress))))[["elapsed"]]
			td <- system.time(cd <- suppressWarnings(suppressMessages(edi_result_strip(b$compute_ci(procedure = edi_randomization(r = 199L, statistic = "estimate"), control = no_progress)))))[["elapsed"]]
			c(diff(cs) / diff(cd), ts, td)
		}, numeric(3))
		message(sprintf("%s: median width ratio score / estimate %.3f, median seconds %.2f / %.2f", cl,
			median(out[1, ]), median(out[2, ]), median(out[3, ])))
		expect_true(all(is.finite(out[1, ])) && median(out[1, ]) > 0.6 && median(out[1, ]) < 1.6, info = paste(cl, paste(round(out[1, ], 3), collapse = " ")))
	}
})
