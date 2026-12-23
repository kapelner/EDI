library(testthat)
library(EDI)

# v1.1.0-TODO-300 (randomization_score_statistic_all_classes.md TODO-13, continuous part): the score-based
# randomization CI of the additive-shift continuous classes, compute_ci(edi_randomization(statistic = "score")) and
# compute_rand_confidence_interval(type = "score"). Under H_delta: y(1) = y(0) + delta the imputed control outcomes
# y - delta w are w-free, so one null fit per delta serves every redraw; the score p-value p(delta) =
# compute_score_rand_pval(delta = delta) is inverted on ONE set of reference allocations shared by every delta.
# Least squares (OLS, Lin, KK OLS): r(delta) = r0 - delta M w, solved in closed form in C++ (rand_score_linear_ci_cpp());
# robust and quantile regression (and their KK versions): one null fit per delta and a bracketing / bisection search.
# Checked here: p(delta) against a hand computation (the hook at delta equals the hook at 0 on the shifted data, and
# for OLS lm residuals) on supplied permutations; CI endpoints against brute-force inversion on a delta grid; the
# closed form against the search and its endpoints exact; the draws not depending on delta (verb, old method and
# private method agree); KK classes; the KK QR tau refusal; replay designs (KK21: the score CI needs one set of draws
# for every delta, DECISION-v1.0.7-TODO-229; KK21stepwise) and non-additive classes refused; the
# transform refusal; coverage by simulation (300 reps, n = 50, t3 errors, loose band) for each class; width against
# the default statistic's CI.

score_ci_exports_loaded <- function() {
	ok <- tryCatch({
		EDI:::ols_null_unit_scores_cpp(cbind(1, c(0, 1, 2)), c(1, 2, 4))
		EDI:::robust_null_unit_scores_cpp(cbind(1, c(0, 1, 2)), c(1, 2, 4))
		EDI:::quantile_null_rank_scores_cpp(cbind(1, c(0, 1, 2)), c(0, 1, -1), 0.5)
		d <- EDI:::kk_stacked_null_design_cpp(c(1, 2, 4), matrix(numeric(0), 3, 0), c(1L, 1L, 0L))
		EDI:::kk_stacked_row_scores_to_units_cpp(c(1, 1), d$unit_a, d$unit_b, 3L)
		EDI:::rand_score_linear_ci_cpp(c(1, -1, 0), c(0.5, -0.5, 0), c(1, 0, 0), cbind(c(0, 1, 0), c(0, 0, 1)), 0.5)
		TRUE
	}, error = function(e) FALSE)
	isTRUE(ok)
}
skip_without_score_ci_exports <- function() {
	skip_if_not(score_ci_exports_loaded(),
		"needs the owner's build: the v1.1.0-TODO-300 continuous score CI export (rand_score_linear_ci_cpp) is not in the loaded EDI.so")
}
skip_if_not_installed("quantreg")

cont_bernoulli <- function(seed, n = 50L, effect = 0.5) {
	set.seed(seed)
	des <- DesignFixedBernoulli$new(n = n, response_type = "continuous", verbose = FALSE)
	X <- data.frame(x1 = rnorm(n), x2 = rnorm(n))
	des$add_all_subjects_to_experiment(X)
	des$assign_w_to_all_subjects()
	des$add_all_subject_responses(effect * des$get_w() + 0.6 * X$x1 + rt(n, df = 3))
	des
}

cont_kk14 <- function(seed, n = 50L, effect = 0.5) {
	set.seed(seed)
	des <- DesignSeqOneByOneKK14$new(response_type = "continuous", n = n, verbose = FALSE)
	X <- data.frame(x1 = rnorm(n), x2 = rnorm(n))
	for (i in seq_len(n)) des$add_one_subject_to_experiment_and_assign(X[i, , drop = FALSE])
	des$add_all_subject_responses(effect * des$get_w() + 0.8 * X$x1 + rt(n, df = 3))
	des
}

model_classes <- c("InferenceContinOLS", "InferenceContinLin", "InferenceContinRobustRegr", "InferenceContinQuantileRegr")
kk_classes <- c("InferenceContinKKOLSOneLik", "InferenceContinKKRobustRegrOneLik", "InferenceContinKKQuantileRegrOneLik")
linear_classes <- c("InferenceContinOLS", "InferenceContinLin", "InferenceContinKKOLSOneLik")
design_for <- function(cl) if (cl %in% kk_classes) cont_kk14 else cont_bernoulli

priv_of <- function(inf) inf$.__enclos_env__$private
no_progress <- edi_control(show_progress = FALSE)

hand_pval <- function(t0s, t) {
	tol <- EDI:::rand_tie_tolerance(t0s, t)
	ge <- sum(t0s >= t - tol); le <- sum(t0s <= t + tol)
	min(1, 2 * (1 + min(ge, le)) / (1 + length(t0s)))
}

# The same class on the same design with the responses replaced by y - delta w (the data H_delta imputes).
shifted_copy <- function(cl, des, delta, ...) {
	inf <- get(cl)$new(des, verbose = FALSE, ...)
	p <- priv_of(inf)
	p$y <- p$y - delta * p$w
	p$cached_values <- list()
	inf
}

test_that("p(delta) equals a hand computation on supplied permutations (the null fit on y - delta w)", {
	skip_without_score_ci_exports()
	for (cl in c(model_classes, kk_classes)) {
		des <- design_for(cl)(11)
		inf <- get(cl)$new(des, verbose = FALSE)
		p <- priv_of(inf)
		W <- p$generate_permutations(199L)$w_mat
		for (delta in c(-0.7, 0.4, 1.3)) {
			r_delta <- p$rand_score_residuals(delta = delta)
			# The hook at delta is the hook at 0 on the shifted data, so it is w-free (the shifted data's hook never
			# sees the realized w except through y - delta w).
			r_ref <- priv_of(shifted_copy(cl, des, delta))$rand_score_residuals()
			expect_equal(r_delta, r_ref, tolerance = 1e-10, info = paste(cl, delta))
			ref <- hand_pval(as.numeric(crossprod(W, r_ref)), sum(p$w * r_ref))
			expect_identical(p$compute_score_rand_pval(r = 199L, delta = delta, permutations = list(w_mat = W)), ref,
				info = paste(cl, delta))
			pv <- edi_result_strip(inf$compute_pval(delta = delta, procedure = edi_randomization(r = 199L, statistic = "score",
				permutations = list(w_mat = W)), control = no_progress))
			expect_identical(pv, ref, info = paste(cl, delta))
		}
	}
	# OLS against lm(): the null residuals of y - delta w on 1 + X.
	des <- cont_bernoulli(12)
	inf <- InferenceContinOLS$new(des, verbose = FALSE)
	p <- priv_of(inf)
	X <- as.matrix(des$get_X())
	e <- unname(residuals(lm(I(p$y - 0.8 * p$w) ~ X)))
	expect_equal(p$rand_score_residuals(delta = 0.8), e, tolerance = 1e-10)
	# Least squares: linear in delta with slope M w.
	expect_equal(p$rand_score_residuals(delta = 0.8), p$rand_score_residuals() - 0.8 * p$rand_score_delta_slope(), tolerance = 1e-10)
	# The cache key carries delta: a second delta on the same draws is not the first one's cached value.
	W <- p$generate_permutations(99L)$w_mat
	p1 <- p$compute_score_rand_pval(r = 99L, delta = 3, permutations = list(w_mat = W))
	p2 <- p$compute_score_rand_pval(r = 99L, delta = -3, permutations = list(w_mat = W))
	p0 <- p$compute_score_rand_pval(r = 99L, delta = 0, permutations = list(w_mat = W))
	expect_true(p1 < 0.1 && p2 < 0.1 && p0 > p1)
})

test_that("CI endpoints agree with brute-force inversion of the score p-value on a delta grid", {
	skip_without_score_ci_exports()
	for (cl in c(model_classes, kk_classes)) {
		des <- design_for(cl)(21)
		inf <- get(cl)$new(des, verbose = FALSE)
		p <- priv_of(inf)
		W <- p$generate_permutations(199L)$w_mat
		ci <- p$compute_score_rand_confidence_interval(alpha = 0.05, r = 199L, permutations = list(w_mat = W))
		expect_true(all(is.finite(ci)) && ci[1] < ci[2], info = cl)
		h <- 0.01
		grid <- seq(ci[1] - 0.4, ci[2] + 0.4, by = h)
		pv <- vapply(grid, function(d) p$compute_score_rand_pval(r = 199L, delta = d, permutations = list(w_mat = W)), numeric(1))
		acc <- grid[pv >= 0.05]
		# The grid's accepted hull lies inside the CI and within one grid step (+ the search tolerance) of it.
		slack <- h + 0.01
		expect_true(ci[1] <= min(acc) + 1e-9 && ci[1] >= min(acc) - slack, info = paste(cl, ci[1], min(acc)))
		expect_true(ci[2] >= max(acc) - 1e-9 && ci[2] <= max(acc) + slack, info = paste(cl, ci[2], max(acc)))
		# Away from the endpoints the grid accepts inside and rejects outside.
		expect_true(all(pv[grid > ci[1] + slack & grid < ci[2] - slack] >= 0.05), info = cl)
		expect_true(all(pv[grid < ci[1] - slack | grid > ci[2] + slack] < 0.05), info = cl)
	}
})

test_that("least squares: the closed form is exact at its endpoints and agrees with the search", {
	skip_without_score_ci_exports()
	for (cl in linear_classes) {
		des <- design_for(cl)(31)
		inf <- get(cl)$new(des, verbose = FALSE)
		p <- priv_of(inf)
		W <- p$generate_permutations(199L)$w_mat
		perms <- list(w_mat = W)
		ci_cf <- p$compute_score_rand_confidence_interval(alpha = 0.05, r = 199L, permutations = perms, method = "closed_form")
		ci_auto <- p$compute_score_rand_confidence_interval(alpha = 0.05, r = 199L, permutations = perms)
		ci_s <- p$compute_score_rand_confidence_interval(alpha = 0.05, r = 199L, permutations = perms, method = "search")
		expect_identical(ci_auto, ci_cf, info = cl)
		expect_equal(unname(ci_s), unname(ci_cf), tolerance = 0.01, info = cl)
		# The search reports the rejected end of its final bracket: never inside the exact interval.
		expect_true(ci_s[1] <= ci_cf[1] + 1e-12 && ci_s[2] >= ci_cf[2] - 1e-12, info = cl)
		pval <- function(d) p$compute_score_rand_pval(r = 199L, delta = d, permutations = perms)
		eps <- 1e-6
		expect_true(pval(ci_cf[1] + eps) >= 0.05 && pval(ci_cf[1] - eps) < 0.05, info = cl)
		expect_true(pval(ci_cf[2] - eps) >= 0.05 && pval(ci_cf[2] + eps) < 0.05, info = cl)
		# The C++ solve on hand-built inputs: the same interval from the class's r0 and M w.
		res <- EDI:::rand_score_linear_ci_cpp(p$rand_score_residuals(), p$rand_score_delta_slope(), as.numeric(p$w), W, 0.05)
		expect_identical(c(res$lower, res$upper), unname(ci_cf), info = cl)
		expect_identical(res$n_components, 1L, info = cl)
	}
	# A toy problem with a known answer: an unbounded acceptance set when alpha is below the smallest p-value.
	res <- EDI:::rand_score_linear_ci_cpp(c(1, -1, 0.5, -0.5), c(1, -1, 0.5, -0.5), c(1, 0, 1, 0),
		cbind(c(0, 1, 0, 1), c(1, 1, 0, 0)), alpha = 0.5)
	expect_true(res$n_components >= 1L)
	res_all <- EDI:::rand_score_linear_ci_cpp(c(1, -1, 0.5, -0.5), c(1, -1, 0.5, -0.5), c(1, 0, 1, 0),
		cbind(c(0, 1, 0, 1), c(1, 1, 0, 0)), alpha = 0.01)
	expect_identical(c(res_all$lower, res_all$upper), c(-Inf, Inf))
})

test_that("the draws do not depend on delta: verb, old method and private method give the same interval", {
	skip_without_score_ci_exports()
	for (cl in c("InferenceContinOLS", "InferenceContinRobustRegr", "InferenceContinKKQuantileRegrOneLik")) {
		des <- design_for(cl)(41)
		a <- get(cl)$new(des, verbose = FALSE); a$set_seed(7)
		res <- a$compute_ci(procedure = edi_randomization(r = 199L, statistic = "score"), control = no_progress)
		ci_verb <- edi_result_strip(res)
		b <- get(cl)$new(des, verbose = FALSE); b$set_seed(7)
		W <- priv_of(b)$generate_permutations(199L)$w_mat
		ci_priv <- priv_of(b)$compute_score_rand_confidence_interval(alpha = 0.05, r = 199L, permutations = list(w_mat = W))
		expect_equal(unname(ci_verb), unname(ci_priv), tolerance = 1e-12, info = cl)
		if (cl == "InferenceContinOLS") {
			c2 <- get(cl)$new(des, verbose = FALSE); c2$set_seed(7)
			expect_identical(unname(edi_test_removed_method(c2, "compute_rand_confidence_interval")(r = 199L, type = "score", show_progress = FALSE)), unname(ci_priv))
		}
		# The verb's supplied permutations are used as given.
		d <- get(cl)$new(des, verbose = FALSE)
		ci_perm <- edi_result_strip(d$compute_ci(procedure = edi_randomization(r = 199L, statistic = "score",
			permutations = list(w_mat = W)), control = no_progress))
		expect_equal(unname(ci_perm), unname(ci_priv), tolerance = 1e-12, info = cl)
	}
})

test_that("fewer than 10 draws: the score CI honours on_search_failure instead of returning (-Inf, Inf)", {
	skip_without_score_ci_exports()
	# Below the randomization p-value's 10-draw floor every delta used to be accepted (smallest p-value above alpha).
	for (cl in c("InferenceContinOLS", "InferenceContinRobustRegr")) {  # closed form and search
		inf <- get(cl)$new(cont_bernoulli(11), verbose = FALSE)
		for (osf in c("fallback", "na")) {
			expect_warning(ci <- as.numeric(inf$compute_ci(alpha = 0.4, procedure = edi_randomization(r = 5L, statistic = "score",
				on_search_failure = osf), control = no_progress)), class = "edi_procedure_na_warning")
			expect_true(all(is.na(ci)), info = paste(cl, osf))
		}
		expect_error(inf$compute_ci(alpha = 0.4, procedure = edi_randomization(r = 5L, statistic = "score", on_search_failure = "error"),
			control = no_progress), class = "edi_rand_ci_search_failed")
		ci <- as.numeric(inf$compute_ci(procedure = edi_randomization(r = 49L, statistic = "score"), control = no_progress))
		expect_true(all(is.finite(ci)), info = cl)
	}
})

test_that("KK quantile regression refuses the score CI with pairs at tau != 0.5", {
	skip_without_score_ci_exports()
	inf <- InferenceContinKKQuantileRegrOneLik$new(cont_kk14(7), tau = 0.3, verbose = FALSE)
	err <- tryCatch(inf$compute_ci(procedure = edi_randomization(r = 51L, statistic = "score"), control = no_progress),
		error = function(e) e)
	expect_s3_class(err, "edi_unsupported_procedure")
	expect_identical(err$reason, "rand_score_kk_quantile_requires_median")
})

test_that("replay designs refuse the score CI: KK21 (delta = 0 only) and KK21stepwise (DECISION-v1.0.7-TODO-229)", {
	skip_without_score_ci_exports()
	build <- function(ctor) {
		set.seed(3); n <- 40L
		des <- ctor$new(response_type = "continuous", n = n, verbose = FALSE, condition_on_ws_for_rand_tests = FALSE)
		X <- data.frame(x = rnorm(n)); y <- 0.5 * X$x + rnorm(n)
		for (t in seq_len(n)) {
			des$add_one_subject_to_experiment_and_assign(X[t, , drop = FALSE])
			EDI:::add_bounded_response_to_design(des, t, list(y = y[t], y_L = NA, y_R = NA))
		}
		des
	}
	expect_score_kk21_replay_ci_rules(build, c("InferenceContinKKOLSOneLik", "InferenceContinKKRobustRegrOneLik", "InferenceContinOLS"))
})

test_that("a class whose score tests only delta = 0 refuses the score CI and the verb does not offer it", {
	skip_without_score_ci_exports()
	set.seed(5); n <- 60L
	des <- DesignSeqOneByOneKK14$new(response_type = "ordinal", n = n, verbose = FALSE)
	X <- data.frame(x = rnorm(n))
	for (i in seq_len(n)) des$add_one_subject_to_experiment_and_assign(X[i, , drop = FALSE])
	des$add_all_subject_responses(sample(1:4, n, replace = TRUE))
	clmm <- InferenceOrdinalKKCLMM$new(des, verbose = FALSE)
	err <- tryCatch(priv_of(clmm)$compute_score_rand_confidence_interval(r = 51L), error = function(e) e)
	expect_s3_class(err, "edi_unsupported_procedure")
	expect_identical(err$reason, "rand_score_ci_requires_additive_shift")
	expect_error(clmm$compute_ci(procedure = edi_randomization(r = 51L, statistic = "score"), control = no_progress))
	expect_error(clmm$compute_pval(delta = 0.5, procedure = edi_randomization(r = 51L, statistic = "score")), "delta = 0")
})

test_that("transformed responses are refused by the score p-value at delta != 0", {
	skip_without_score_ci_exports()
	inf <- InferenceContinOLS$new(cont_bernoulli(8), verbose = FALSE)
	expect_error(priv_of(inf)$compute_score_rand_pval(r = 51L, delta = 0.5, transform_responses = "log"), "transform_responses")
	expect_error(edi_test_removed_method(inf, "compute_rand_two_sided_pval")(r = 51L, delta = 0.5, type = "score", transform_responses = "log"), "transform_responses")
	expect_error(edi_test_removed_method(inf, "compute_rand_confidence_interval")(r = 51L, type = "score", args_for_type = list(a = 1)), "args_for_type")
})

test_that("coverage by simulation (300 reps, n = 50, t3 errors, r = 199) is within a loose band for each class", {
	skip_without_score_ci_exports()
	skip_on_cran()
	for (cl in c(model_classes, kk_classes)) {
		covered <- vapply(seq_len(300L), function(s) {
			inf <- get(cl)$new(design_for(cl)(5000L + s), verbose = FALSE)
			inf$set_seed(s)
			ci <- suppressMessages(priv_of(inf)$compute_score_rand_confidence_interval(alpha = 0.05, r = 199L))
			isTRUE(ci[1] <= 0.5 && 0.5 <= ci[2])
		}, logical(1))
		# Nominal 0.95; the MC SE at 300 reps is ~0.013. Reported, asserted only loosely.
		expect_true(mean(covered) >= 0.89 && mean(covered) <= 0.995, info = paste(cl, mean(covered)))
	}
})

test_that("the score CI's width is close to the refit (estimate) statistic's CI on the same data", {
	skip_without_score_ci_exports()
	skip_on_cran()
	for (cl in c("InferenceContinOLS", "InferenceContinKKOLSOneLik")) {
		ratios <- vapply(1:5, function(s) {
			des <- design_for(cl)(6000L + s)
			a <- get(cl)$new(des, verbose = FALSE); a$set_seed(s)
			b <- get(cl)$new(des, verbose = FALSE); b$set_seed(s)
			cs <- edi_result_strip(a$compute_ci(procedure = edi_randomization(r = 199L, statistic = "score"), control = no_progress))
			cd <- suppressMessages(edi_result_strip(b$compute_ci(procedure = edi_randomization(r = 199L, statistic = "estimate"), control = no_progress)))
			diff(cs) / diff(cd)
		}, numeric(1))
		expect_true(all(is.finite(ratios)) && median(ratios) > 0.8 && median(ratios) < 1.25, info = paste(cl, paste(round(ratios, 3), collapse = " ")))
	}
})
