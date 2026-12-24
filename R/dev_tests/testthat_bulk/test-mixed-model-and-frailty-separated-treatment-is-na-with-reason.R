library(testthat)
library(EDI)

# v1.0.7-TODO-287: when the treatment separates the responses the mixed-model, frailty and dependent-censoring likelihoods
# have no maximum. Their optimizers stop far out, where the gradient and the information are both about 0, and called
# the fit converged: p-values down to 1e-60 on data where a likelihood-ratio test gives about 0.1. The classes now
# decide it from the data (edi_treatment_separated()), with no ceiling on the size of the coefficient, and return NA with a
# reason. A covariate that separates on its own, or a separated zero part, does not make the treatment effect infinite.

matched_design <- function(response_type, y = NULL, n = 60L, seed = 1L, event = NULL) {
	set.seed(seed)
	des <- DesignFixedBinaryMatch$new(n = n, response_type = response_type, seed = seed, verbose = FALSE)
	des$add_all_subjects_to_experiment(data.frame(x = rnorm(n)))
	des$assign_w_to_all_subjects()
	w <- des$get_w()
	x <- des$.__enclos_env__$private$Xraw$x
	if (is.function(y)) y <- y(w, x)
	if (is.null(event)) des$add_all_subject_responses(y) else {
		e <- event(w)
		des$add_all_subject_responses(ys = ifelse(e, y, NA), y_Ls = ifelse(e, NA, y), y_Rs = ifelse(e, NA, Inf))
	}
	des
}
survival_times <- function(w, x) round(exp(1 + 0.3 * x + 0.6 * log(rexp(length(w)))) + 0.01, 3)
wald <- function(inf) {
	reasons <- character()
	value <- withCallingHandlers(c(estimate = as.numeric(inf$compute_estimate()), pval = as.numeric(inf$compute_pval(procedure = edi_wald()))),
		warning = function(w) { reasons <<- c(reasons, w$reason %||% ""); invokeRestart("muffleWarning") })
	list(value = value, reasons = reasons)
}

separated <- list(
	survival = list(y = survival_times, event = function(w) w != 1, reason = "kk_weibull_frailty_extreme_treatment_coefficient",
		classes = c("InferenceSurvivalGLMMWeibullFrailtyLoggammaOneLik", "InferenceSurvivalGLMMWeibullFrailtyNormalOneLik")),
	survival = list(y = survival_times, event = function(w) w != 1, reason = "dep_cens_extreme_treatment_coefficient",
		classes = "InferenceSurvivalDepCensTransformRegr"),
	count = list(y = function(w, x) ifelse(w == 1, 0, rpois(length(w), 2)), reason = "kk_glmm_extreme_treatment_coefficient",
		classes = "InferenceCountKKGLMM"),
	ordinal = list(y = function(w, x) ifelse(w == 1, 3, 1) + rbinom(length(w), 1, 0.5), reason = "kk_clmm_extreme_treatment_coefficient",
		classes = c("InferenceOrdinalKKCLMM", "InferenceOrdinalKKCLMMProbit", "InferenceOrdinalKKCLMMCauchit", "InferenceOrdinalKKCLMMCloglog")),
	ordinal = list(y = function(w, x) ifelse(w == 1, 3, 1) + rbinom(length(w), 1, 0.5), reason = "kk_glmm_extreme_treatment_coefficient",
		classes = "InferenceOrdinalKKGLMM"),
	proportion = list(y = function(w, x) ifelse(w == 1, 1, rbinom(length(w), 1, 0.5)), reason = "joint_likelihood_extreme_treatment_coefficient",
		classes = "InferencePropKKGLMM"),
	incidence = list(y = function(w, x) ifelse(w == 1, 1, rbinom(length(w), 1, 0.5)), reason = "joint_likelihood_extreme_treatment_coefficient",
		classes = "InferenceIncidKKCondLogitGLMMOneLik")
)

test_that("a separated treatment gives NA with a separation reason, with and without covariates", {
	for (i in seq_along(separated)) {
		case <- separated[[i]]
		des <- matched_design(names(separated)[i], case$y, event = case$event)
		for (class_name in case$classes) for (formula in list(~1, ~.)) {
			res <- wald(get(class_name)$new(des, model_formula = formula, verbose = FALSE))
			info <- paste(class_name, deparse(formula))
			expect_true(all(is.na(res$value)), info = info)
			expect_true(case$reason %in% res$reasons, info = info)
			expect_identical(EDI:::EDI_FIT_PROBLEM_REASONS[[case$reason]], "separation", info = info)
		}
	}
})

test_that("the same classes still report a treatment that does not separate", {
	mixed <- list(
		survival = list(y = survival_times, event = function(w) seq_along(w) %% 5 != 0),
		count = list(y = function(w, x) rpois(length(w), exp(0.3 * w))),
		ordinal = list(y = function(w, x) sample(1:4, length(w), TRUE)))
	classes <- lapply(split(separated, names(separated)), function(s) unlist(lapply(s, `[[`, "classes")))
	for (response_type in names(mixed)) {
		des <- matched_design(response_type, mixed[[response_type]]$y, event = mixed[[response_type]]$event)
		for (class_name in classes[[response_type]]) {
			res <- suppressWarnings(wald(get(class_name)$new(des, model_formula = ~., verbose = FALSE)))
			expect_true(is.finite(res$value[["estimate"]]), info = class_name)
			expect_lt(abs(res$value[["estimate"]]), 3)
		}
	}
})

test_that("a covariate that separates on its own does not remove the treatment effect", {
	# counts are 0 whenever z = 1: the coefficient of z diverges, the treatment log rate ratio does not
	set.seed(4)
	n <- 60L
	w <- rep(0:1, n / 2L)
	z <- rep(c(0, 0, 1), each = 2L, length.out = n)
	X <- cbind(1, w, z)
	y <- ifelse(z == 1, 0, rpois(n, 2))
	expect_true(EDI:::edi_treatment_separated(X, y, 3L, "poisson"))
	expect_false(EDI:::edi_treatment_separated(X, y, 2L, "poisson"))
	expect_true(EDI:::edi_treatment_separated(X, ifelse(w == 1, 0, y), 2L, "poisson"))
	# survival and ordinal: separation needs the covariate and the treatment together
	expect_false(EDI:::edi_treatment_separated(X, as.numeric(z == 0), 2L, "survival"))
	expect_true(EDI:::edi_treatment_separated(X, as.numeric(w == 0 | z == 0), 3L, "survival") ==
		EDI:::edi_treatment_separated(X, as.numeric(w == 0 | z == 0), 2L, "survival"))
})

test_that("the data check agrees with a linear program", {
	skip_if_not_installed("lpSolve")
	by_lp <- function(lower, upper, j) {
		A <- rbind(lower, -upper)
		p <- ncol(A)
		e_j <- replace(numeric(p), j, 1)
		any(vapply(c(1, -1), function(s) lpSolve::lp("max", rep(0, 2 * p), rbind(cbind(A, -A), s * c(e_j, -e_j)),
			c(rep(">=", nrow(A)), "="), c(rep(0, nrow(A)), 1))$status == 0, logical(1)))
	}
	set.seed(11)
	verdicts <- t(replicate(200L, {
		n <- sample(6:14, 1L); p <- sample(0:2, 1L)
		w <- sample(rep(0:1, length.out = n))
		Z <- cbind(w, matrix(round(rnorm(n * p), 1), n))
		X <- cbind(1, Z)
		y <- rpois(n, exp(-1 - sample(0:2, 1L) * w))
		event <- rbinom(n, 1, ifelse(w == 1, 0.2, 0.6))
		level <- match(o <- pmin(4, pmax(1, round(1 + sample(0:3, 1L) * 0.6 * w + runif(n, -0.5, 2.5)))), sort(unique(o)))
		K <- max(level)
		cut_rows <- function(i, k) cbind(diag(K - 1L)[k, , drop = FALSE], -Z[i, , drop = FALSE])
		top <- which(level < K); bottom <- which(level > 1L)
		c(EDI:::edi_treatment_separated(X, y, 2L, "poisson"), by_lp(X[y > 0, , drop = FALSE], X, 2L),
			EDI:::edi_treatment_separated(X, event, 2L, "survival"), by_lp(X, X[event != 0, , drop = FALSE], 2L),
			if (K > 1L) c(EDI:::edi_treatment_separated(Z, o, 1L, "ordinal"),
				by_lp(cut_rows(top, level[top]), cut_rows(bottom, level[bottom] - 1L), K)) else c(NA, NA))
	}))
	for (k in c(1L, 3L, 5L)) {
		expect_identical(verdicts[, k], verdicts[, k + 1L])
		expect_gt(length(unique(stats::na.omit(verdicts[, k]))), 1L)
	}
})

test_that("a separated zero part leaves the zero/one-inflated beta treatment effect as the interior fit has it", {
	des <- matched_design("proportion", function(w, x) {
		y <- plogis(0.4 * w + rnorm(length(w), sd = 0.6))
		ifelse(w == 0 & seq_along(w) %% 3 == 0, 0, y)
	}, n = 90L)
	res <- suppressWarnings(wald(InferencePropZeroOneInflatedBetaRegr$new(des, model_formula = ~1, verbose = FALSE)))
	y <- as.numeric(des$get_y()); w <- des$get_w(); interior <- y > 0 & y < 1
	nll <- function(p) { mu <- plogis(p[1] + p[2] * w[interior]); -sum(dbeta(y[interior], mu * exp(p[3]), (1 - mu) * exp(p[3]), log = TRUE)) }
	ref <- optim(c(0, 0, 1), nll, method = "BFGS", hessian = TRUE, control = list(reltol = 1e-14))
	expect_equal(res$value[["estimate"]], ref$par[2L], tolerance = 1e-3)
	expect_true(is.finite(res$value[["pval"]]))
})

test_that("the score randomization test still runs on separated data", {
	des <- matched_design("count", separated$count$y)
	p <- as.numeric(suppressWarnings(InferenceCountKKGLMM$new(des, model_formula = ~1, verbose = FALSE)$compute_pval(
		procedure = edi_randomization(r = 199, seed = 1, statistic = "score"))))
	expect_equal(p, 2 / 200)
})
