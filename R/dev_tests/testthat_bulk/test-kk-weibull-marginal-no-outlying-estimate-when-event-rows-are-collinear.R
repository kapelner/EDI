library(testthat)
library(EDI)

# v1.0.7-TODO-231: a factor's reference level can have no events (on diamonds, the two subjects with clarity I1 were
# censored). The other dummies are then collinear with the intercept on the event rows. The Weibull fitter started from least
# squares on those rows, with coefficients near 1e14 (cured by v1.0.7-TODO-217). On simulated covariates it reported
# convergence away from the maximum; on diamonds it stopped after two iterations with sigma near 1e76 or more and gave
# treatment estimates of 20 to 40 on data without an effect.

skip_if_not_installed("survival")
quiet <- function(expr) suppressMessages(suppressWarnings(expr))

# Centered, scaled dummies, as the comprehensive tests' diamonds data; no effect, noise SD 0.25 on the log scale.
make_design <- function(seed, n = 60L) {
	set.seed(seed)
	a <- factor(sample(rep(LETTERS[1:5], c(3L, 12L, 15L, 15L, 15L))))
	b <- factor(sample(letters[1:4], n, replace = TRUE))
	x <- rnorm(n)
	X <- model.matrix(~ a + b + x)[, -1L]
	X <- as.data.frame(scale(X) / ncol(X))
	des <- DesignFixedBinaryMatch$new(n = n, response_type = "survival", seed = seed, verbose = FALSE)
	des$add_all_subjects_to_experiment(X)
	quiet(des$assign_w_to_all_subjects())
	time <- exp(0.5 + 0.3 * x + rnorm(n, sd = 0.25))
	event <- a != "A" & runif(n) > 0.1
	des$add_all_subject_responses(ys = ifelse(event, time, NA), y_Ls = ifelse(event, NA, 0.7 * time), y_Rs = ifelse(event, NA, Inf))
	list(des = des, X = as.matrix(X), w = des$get_w(), time = ifelse(event, time, 0.7 * time), event = event)
}
seeds <- 1:12

test_that("the reference level without events makes the event rows collinear, not the design", {
	for (seed in seeds) {
		d <- make_design(seed)
		X <- cbind(1, d$w, d$X)
		expect_identical(qr(X)$rank, ncol(X))
		expect_lt(qr(X[d$event, ])$rank, ncol(X))
	}
})

test_that("the full-sample estimate is survreg's on the columns the class kept", {
	for (seed in seeds) {
		d <- make_design(seed)
		inf <- InferenceSurvivalKKWeibullMarginal$new(d$des, model_formula = ~., verbose = FALSE)
		estimate <- as.numeric(quiet(inf$compute_estimate()))
		expect_lt(abs(estimate), 1, label = paste("|estimate|, seed", seed))
		kept <- inf$.__enclos_env__$private$best_X_colnames
		reference <- quiet(survival::survreg(survival::Surv(d$time, d$event) ~ d$w + d$X[, kept, drop = FALSE], dist = "weibull"))
		expect_equal(estimate, unname(coef(reference)[2L]), tolerance = 1e-3, label = paste("estimate, seed", seed))
	}
})

test_that("the jackknife estimate is moderate, or NA with a warning", {
	for (seed in seeds[1:4]) {
		inf <- InferenceSurvivalKKWeibullMarginal$new(make_design(seed)$des, model_formula = ~., verbose = FALSE)
		classes <- character()
		estimate <- withCallingHandlers(
			as.numeric(suppressMessages(inf$compute_estimate(estimate_type = "jackknife_bc", procedure = edi_jackknife()))),
			warning = function(w) { classes <<- c(classes, class(w)); invokeRestart("muffleWarning") })
		if (is.na(estimate)) expect_true("edi_procedure_na_warning" %in% classes) else expect_lt(abs(estimate), 1.5)
	}
})

# One data set of the comprehensive tests at beta 0 (diamonds, matched pairs, replicate 27): rows of ggplot2::diamonds, times
# and censored subjects.
diamonds_rows <- c(22126, 25649, 48568, 12535, 32987, 12399, 47481, 35891, 25488, 38704, 51305, 14330, 17626, 33986,
	8465, 47051, 6563, 20205, 22281, 10844, 33432, 33487, 3045, 8615, 41381, 45196, 36366, 29670,
	37904, 9346, 13824, 8696, 39557, 7131, 32671, 20785, 51613, 10816, 49461, 11114, 7146, 11096,
	12597, 11878, 50512, 34558, 24450, 9086, 10148, 14504, 8613, 21432, 44660, 7793, 6217, 30249,
	53310, 26244, 12669, 47181, 32441, 23193, 40942, 20480, 51262, 49949, 19242, 53224, 23836, 10271,
	11564, 25186, 17649, 11260, 47541, 4182, 27416, 18540, 5390, 30929, 21842, 18144, 46058, 30407,
	36843, 15104, 27540, 32331, 36980, 15782, 9413, 33230, 22827, 20433, 9690, 12129, 47428, 51185,
	23423, 51965, 31184, 20189, 53923, 33734, 9383, 26593, 4749, 35250, 52540, 3418, 19268, 39961,
	27729, 4590, 29001, 11158, 43112, 4257, 31156, 28932, 10688, 45237, 26028, 15737, 28573, 45347,
	10185, 32916, 121, 8790, 10770, 30119, 33883, 3616, 45107, 43473, 34905, 30613, 47695, 12284,
	35520, 41806, 46464, 8411, 49722, 1926, 18197, 2833)
diamonds_time <- c(2.494, 1.632, 1.648, 2.615, 0.505, 2.879, 1.839, 0.711, 1.533, 1.318, 0.366, 2.306, 2.979, 1.05,
	2.129, 1.278, 2.112, 2.726, 3.77, 2.877, 0.592, 0.928, 0.382, 2.624, 0.943, 1.425, 0.662, 0.632,
	0.859, 1.561, 3.126, 0.754, 1.527, 1.836, 0.711, 5.422, 1.144, 2.08, 1.519, 2.15, 2.669, 2.951,
	2.218, 2.66, 2.653, 0.236, 1.731, 2.51, 2.155, 2.138, 3.314, 1.923, 0.309, 3.083, 2.048, 0.809,
	0.311, 3.34, 2.141, 1.679, 0.626, 2.957, 0.255, 2.531, 1.576, 1.312, 2.934, 2.061, 1.288, 3.375,
	1.505, 0.977, 3.029, 1.682, 0.745, 1.734, 0.743, 1.979, 0.263, 0.914, 2.781, 0.588, 0.89, 0.748,
	1.046, 5.295, 4.642, 0.533, 0.671, 3.273, 0.26, 0.766, 4.094, 4.097, 3.08, 2.784, 1.676, 1.425,
	3.324, 0.254, 0.458, 2.766, 1.49, 0.874, 0.522, 0.033, 1.591, 0.686, 1.696, 0.278, 3.982, 0.743,
	3.506, 1.04, 0.344, 1.839, 1.015, 2.519, 0.403, 0.516, 1.457, 0.56, 0.483, 0.58, 0.484, 1.666,
	1.874, 0.675, 1.889, 1.803, 2.989, 0.373, 0.544, 1.024, 1.327, 1.519, 0.457, 0.137, 1.621, 2.519,
	0.454, 0.909, 1.853, 3.088, 1.175, 2.116, 3.74, 1.859)
diamonds_censored <- c(2, 5, 9, 12, 15, 32, 46, 52, 58, 69, 72, 74, 75, 77, 78, 82, 83, 87, 90, 91,
	93, 106, 113, 114, 122, 124, 127, 134, 137, 142)

test_that("on diamonds pairs without an effect no within-pair assignment gives an outlying estimate", {
	skip_if_not_installed("ggplot2")
	rows <- as.data.frame(ggplot2::diamonds)[diamonds_rows, ]
	for (v in c("cut", "color", "clarity")) rows[[v]] <- as.character(rows[[v]])
	event <- !seq_len(148L) %in% diamonds_censored
	expect_identical(sum(rows$clarity == "I1"), 2L)
	expect_false(any(event[rows$clarity == "I1"]))
	X <- scale(model.matrix(price ~ 0 + ., rows)) / 24
	for (seed in 1:12) {
		set.seed(seed)
		des <- DesignFixedBinaryMatch$new(n = 148L, response_type = "survival", seed = seed, verbose = FALSE)
		des$add_all_subjects_to_experiment(as.data.frame(X))
		quiet(des$assign_w_to_all_subjects())
		des$add_all_subject_responses(ys = ifelse(event, diamonds_time, NA), y_Ls = ifelse(event, NA, diamonds_time),
			y_Rs = ifelse(event, NA, Inf))
		estimate <- as.numeric(quiet(InferenceSurvivalKKWeibullMarginal$new(des, model_formula = ~., verbose = FALSE)$compute_estimate()))
		expect_lt(abs(estimate), 1, label = paste("|estimate|, seed", seed))
	}
})
