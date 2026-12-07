library(testthat)
library(EDI)

# v1.1.0-TODO-300 (randomization_score_statistic_all_classes.md TODO-4): the score randomization statistic
# (edi_randomization(statistic = "score"); compute_rand_two_sided_pval(type = "score") where the old method has `type`)
# for the incidence model classes: InferenceIncidLogRegr, InferenceIncidProbitRegr, InferenceIncidLogBinomial,
# InferenceIncidBinomialIdentityRiskDiff, InferenceIncidModifiedPoisson, InferenceIncidRiskDiff,
# InferenceIncidGCompRiskDiff / RiskRatio, InferenceIncidKKGCompRiskDiff / RiskRatio, InferenceIncidKKModifiedPoisson
# and the KK one-likelihood InferenceIncidKKCondLogitOneLik. Each class's private rand_score_residuals() returns the
# per-unit scores r_i of its treatment coefficient at the null fit (the treatment column removed), computed by the C++
# cores incidence_null_unit_scores_cpp(), kk_clogit_null_unit_scores_cpp() and (linear probability model)
# ols_null_unit_scores_cpp(). Checked here: the scores against test-only R formulas and glm() null fits, numeric
# derivatives in beta_T, sum_i w_i r_i against the kernels' total treatment score on the design that carries w,
# w-invariance, KK orientation invariance, the replay-design refusal, p-values against a hand computation on supplied
# permutations (verb and old method), the delta / transform refusals, the Zhang exact test unchanged, separated data
# (finite score p-value where the refit statistic is NA), a null fit separated by a covariate, low prevalence, null
# size by simulation and agreement with the refit statistic's p-value.

score_exports_loaded <- function() {
	ok <- tryCatch({
		EDI:::incidence_null_unit_scores_cpp("logit", c(0, 1, 1), cbind(1, c(0, 1, 2)), c(0.1, 0.2))
		d <- EDI:::kk_stacked_null_design_cpp(c(1, 0, 1), matrix(numeric(0), 3, 0), c(1L, 1L, 0L))
		EDI:::kk_clogit_null_unit_scores_cpp(d$X, c(1, 0, 1), d$unit_a, d$unit_b, numeric(ncol(d$X)))
		EDI:::ols_null_unit_scores_cpp(cbind(1, c(0, 1, 2)), c(0, 1, 1))
		TRUE
	}, error = function(e) FALSE)
	isTRUE(ok)
}
skip_without_score_exports <- function() {
	skip_if_not(score_exports_loaded(),
		"needs the owner's build: the v1.1.0-TODO-300 incidence score exports are not in the loaded EDI.so")
}

inc_bernoulli <- function(seed, n = 60L, effect = 0, kind = c("std", "low", "sep", "quasi", "covsep")) {
	kind <- match.arg(kind)
	set.seed(seed)
	des <- DesignFixedBernoulli$new(n = n, response_type = "incidence", verbose = FALSE)
	X <- data.frame(x1 = rnorm(n), x2 = rnorm(n))
	des$add_all_subjects_to_experiment(X)
	des$assign_w_to_all_subjects()
	w <- des$get_w()
	y <- switch(kind,
		std = rbinom(n, 1, 0.15 + 0.5 * stats::plogis(-0.4 + effect * w + 0.6 * X$x1) * (1 - 0.15)),
		low = rbinom(n, 1, stats::plogis(-2.2 + effect * w + 0.3 * X$x1)),
		sep = as.integer(w == 1),
		quasi = ifelse(w == 1, 1L, rbinom(n, 1, 0.3)),
		covsep = as.integer(X$x1 > 0))
	des$add_all_subject_responses(y)
	des
}

inc_kk14 <- function(seed, n = 60L, effect = 0, kind = c("std", "sep")) {
	kind <- match.arg(kind)
	set.seed(seed)
	des <- DesignSeqOneByOneKK14$new(response_type = "incidence", n = n, verbose = FALSE)
	X <- data.frame(x1 = rnorm(n), x2 = rnorm(n))
	for (i in seq_len(n)) des$add_one_subject_to_experiment_and_assign(X[i, , drop = FALSE])
	w <- des$get_w()
	y <- if (kind == "sep") as.integer(w == 1) else rbinom(n, 1, stats::plogis(-0.3 + effect * w + 0.8 * X$x1))
	des$add_all_subject_responses(y)
	des
}

priv_of <- function(inf) inf$.__enclos_env__$private
scores_of <- function(inf) priv_of(inf)$rand_score_residuals()
hand_pval <- function(t0s, t) {
	tol <- EDI:::rand_tie_tolerance(t0s, t)
	ge <- sum(t0s >= t - tol); le <- sum(t0s <= t + tol)
	min(1, 2 * (1 + min(ge, le)) / (1 + length(t0s)))
}
num_grad <- function(f, x, h = 1e-5) vapply(seq_along(x), function(k) {
	e <- replace(numeric(length(x)), k, h)
	(f(x + e) - f(x - e)) / (2 * h)
}, numeric(1))
with_w <- function(X0, w) cbind(X0[, 1L, drop = FALSE], treatment = w, X0[, -1L, drop = FALSE])
ins0 <- function(b) c(b[1L], 0, b[-1L])  # coefficients on with_w(): beta_T = 0 after the intercept
pv_score <- function(inf, r = 199L, ...) edi_result_strip(inf$compute_pval(procedure = edi_randomization(r = r, statistic = "score", ...),
	control = edi_control(show_progress = FALSE)))
pv_refit <- function(inf, r = 199L) edi_result_strip(inf$compute_pval(procedure = edi_randomization(r = r),
	control = edi_control(show_progress = FALSE)))

glm_classes <- c(logit = "InferenceIncidLogRegr", probit = "InferenceIncidProbitRegr", log = "InferenceIncidLogBinomial",
	identity = "InferenceIncidBinomialIdentityRiskDiff", poisson = "InferenceIncidModifiedPoisson")
bern_classes <- c(unname(glm_classes), "InferenceIncidRiskDiff", "InferenceIncidGCompRiskDiff", "InferenceIncidGCompRiskRatio")
kk_classes <- c("InferenceIncidKKGCompRiskDiff", "InferenceIncidKKGCompRiskRatio", "InferenceIncidKKModifiedPoisson",
	"InferenceIncidKKCondLogitOneLik")
link_inv <- list(logit = stats::plogis, probit = stats::pnorm, log = exp, identity = identity, poisson = exp)
# Test-only per-unit log-likelihoods (the package computes the scores in C++ only, DECISION-v1.1.0-TODO-300b).
ll_of <- function(link, y, eta) {
	if (link == "poisson") return(sum(stats::dpois(y, exp(eta), log = TRUE)))
	mu <- link_inv[[link]](eta)
	sum(ifelse(y == 1, log(mu), log1p(-mu)))
}

test_that("the incidence model classes are in the generated score class list; GLMM / GEE and model-free ones are not", {
	cls <- EDI:::edi_rand_score_statistic_classes()
	expect_true(all(c(bern_classes, kk_classes) %in% cls))
	# InferenceIncidKKGEE and InferenceIncidKKCondLogitGLMMOneLik joined in plan TODO-9 (test-randomization-score-statistic-kk-mixed.R)
	expect_false(any(c("InferenceIncidWald",
		"InferenceIncidCMH", "InferenceIncidNewcombeRiskDiff") %in% cls))
	inf <- InferenceIncidWald$new(inc_bernoulli(1), verbose = FALSE)
	expect_error(pv_score(inf, r = 51L), class = "edi_unsupported_procedure")
})

test_that("GLM classes: scores are the null fit's eta-derivatives, sum(w r) is the kernel's treatment score at the null", {
	skip_without_score_exports()
	des <- inc_bernoulli(2, effect = 0.5)
	fams <- list(logit = stats::binomial(), probit = stats::binomial("probit"), log = stats::binomial("log"),
		identity = stats::binomial("identity"), poisson = stats::poisson())
	kern <- list(logit = EDI:::get_logistic_regression_score_cpp, probit = EDI:::get_probit_regression_score_cpp,
		log = EDI:::get_log_binomial_regression_score_cpp, identity = EDI:::get_identity_binomial_regression_score_cpp,
		poisson = EDI:::get_poisson_regression_score_cpp)
	for (lk in names(glm_classes)) {
		inf <- get(glm_classes[[lk]])$new(des, verbose = FALSE)
		p <- priv_of(inf)
		y <- as.numeric(p$y); w <- as.numeric(p$w)
		r <- scores_of(inf)
		dt <- EDI:::incidence_rand_score_glm(p, lk, detail = TRUE)
		expect_equal(r, dt$unit_scores, info = lk)
		X0 <- dt$X_null; b <- dt$beta
		expect_false("treatment" %in% colnames(X0), info = lk)
		expect_identical(dt$n_boundary, 0L, info = lk)
		# The null fit is the R glm() fit on the null design (an interior MLE here).
		ref <- suppressWarnings(stats::glm.fit(X0, y, family = fams[[lk]], start = b, control = stats::glm.control(epsilon = 1e-12, maxit = 100)))
		expect_equal(unname(b), unname(ref$coefficients), tolerance = 1e-5, info = lk)
		expect_lt(max(abs(dt$null_score)) / sum(abs(r)), 1e-5, label = lk)
		# Per unit: the derivative of each unit's log-likelihood in its linear predictor.
		eta <- drop(X0 %*% b)
		h <- 1e-6
		per_unit <- vapply(seq_along(y), function(i) {
			e <- replace(numeric(length(y)), i, h)
			(ll_of(lk, y, eta + e) - ll_of(lk, y, eta - e)) / (2 * h)
		}, numeric(1))
		expect_equal(r, per_unit, tolerance = 1e-6, info = lk)
		# beta_T score: numeric derivative and the class kernel's total score on the design with w (the log / identity
		# kernels' scores are themselves finite differences, hence the looser tolerance).
		expect_equal(num_grad(function(t) ll_of(lk, y, eta + w * t), 0), sum(w * r), tolerance = 1e-6, info = lk)
		S <- kern[[lk]](with_w(X0, w), y, ins0(b))
		expect_equal(unname(S[2]), sum(w * r), tolerance = if (lk %in% c("log", "identity")) 1e-5 else 1e-8, info = lk)
	}
})

test_that("risk difference (linear probability model): r = the null least-squares residuals; g-computation = logistic", {
	skip_without_score_exports()
	des <- inc_bernoulli(3, effect = 0.5)
	inf <- InferenceIncidRiskDiff$new(des, verbose = FALSE)
	p <- priv_of(inf)
	y <- as.numeric(p$y); w <- as.numeric(p$w)
	X0 <- cbind(1, as.matrix(p$get_X()))
	r <- scores_of(inf)
	expect_equal(r, unname(stats::lm.fit(X0, y)$residuals), tolerance = 1e-10)
	expect_equal(sum(w * r), sum(w * stats::lm.fit(X0, y)$residuals), tolerance = 1e-10)
	r_logit <- scores_of(InferenceIncidLogRegr$new(des, verbose = FALSE))
	for (cl in c("InferenceIncidGCompRiskDiff", "InferenceIncidGCompRiskRatio"))
		expect_equal(scores_of(get(cl)$new(des, verbose = FALSE)), r_logit, tolerance = 1e-8, info = cl)
	# The marginal estimands of the logistic class keep the same score (single index).
	lr <- InferenceIncidLogRegr$new(des, verbose = FALSE)
	edi_test_set_estimand(lr, "marginal_mean_diff")
	expect_equal(scores_of(lr), r_logit, tolerance = 1e-10)
})

test_that("the scores do not depend on w (another assignment, same y and X: identical r)", {
	skip_without_score_exports()
	des <- inc_bernoulli(4, effect = 0.6)
	for (cl in bern_classes) {
		r_a <- scores_of(get(cl)$new(des, verbose = FALSE))
		b <- get(cl)$new(des, verbose = FALSE)
		pb <- priv_of(b)
		set.seed(12); pb$w <- sample(pb$w)
		pb$cached_values <- list()
		expect_equal(scores_of(b), r_a, tolerance = 1e-8, info = cl)
	}
})

test_that("KK all-subject classes score the all-subject working model (the pairs only enter the SE)", {
	skip_without_score_exports()
	des <- inc_kk14(5, effect = 0.4)
	p <- priv_of(InferenceIncidKKGCompRiskDiff$new(des, verbose = FALSE))
	y <- as.numeric(p$y)
	X0 <- cbind(1, as.matrix(p$get_X()))
	r_logit <- unname(y - stats::glm.fit(X0, y, family = stats::binomial())$fitted.values)
	r_pois <- unname(y - stats::glm.fit(X0, y, family = stats::poisson())$fitted.values)
	for (cl in c("InferenceIncidKKGCompRiskDiff", "InferenceIncidKKGCompRiskRatio"))
		expect_equal(scores_of(get(cl)$new(des, verbose = FALSE)), r_logit, tolerance = 1e-6, info = cl)
	expect_equal(scores_of(InferenceIncidKKModifiedPoisson$new(des, verbose = FALSE)), r_pois, tolerance = 1e-6)
})

test_that("KK conditional logit: sum(w r) is the combined kernel's treatment score at its null fit; orientation invariance", {
	skip_without_score_exports()
	des <- inc_kk14(6, effect = 0.4)
	inf <- InferenceIncidKKCondLogitOneLik$new(des, verbose = FALSE)
	p <- priv_of(inf)
	y <- as.numeric(p$y); w <- as.numeric(p$w); X <- as.matrix(p$get_X())
	pid <- EDI:::kk_rand_score_pair_ids(p)
	ids <- setdiff(unique(pid), 0L)
	expect_true(length(ids) > 0 && any(pid == 0L))
	r <- scores_of(inf)
	for (k in ids) {
		u <- which(pid == k)
		expect_equal(sum(r[u]), 0, tolerance = 1e-12)
		if (y[u[1]] == y[u[2]]) expect_identical(r[u], c(0, 0))
	}
	dt <- EDI:::kk_clogit_rand_score_residuals(p, detail = TRUE)
	beta <- dt$beta
	# The class's own combined design (its builder, observed w): [0 | w_a - w_b | x_a - x_b] on discordant pairs,
	# [1 | w | x] on the reservoir; its logistic fit with beta_T fixed at 0 is the null fit above.
	m_idx <- which(pid > 0L); r_idx <- which(pid == 0L)
	cd <- EDI:::build_matching_combined_clogit_design_cpp(y[m_idx], w[m_idx], X[m_idx, , drop = FALSE], as.integer(pid[m_idx]),
		y[r_idx], w[r_idx], X[r_idx, , drop = FALSE])
	fit <- EDI:::fast_logistic_regression_with_var_cpp(cd$X_comb, cd$y_comb, j = 2L, fixed_idx = 2L, fixed_values = 0)
	expect_equal(as.numeric(fit$b), ins0(beta), tolerance = 1e-4)
	S <- EDI:::get_logistic_regression_score_cpp(cd$X_comb, cd$y_comb, ins0(beta))
	expect_equal(unname(S[2]), sum(w * r), tolerance = 1e-8)
	ll <- function(t) { eta <- drop(cd$X_comb %*% (ins0(beta) + c(0, t, rep(0, length(beta) - 1L)))); sum(cd$y_comb * eta - log1p(exp(eta))) }
	expect_equal(num_grad(ll, 0), sum(w * r), tolerance = 1e-6)
	# Flip treatment within pairs and redraw the reservoir: r unchanged.
	b <- InferenceIncidKKCondLogitOneLik$new(des, verbose = FALSE)
	pb <- priv_of(b)
	set.seed(13)
	w_new <- pb$w
	for (k in ids) if (runif(1) < 0.5) w_new[pid == k] <- 1 - w_new[pid == k]
	w_new[pid == 0L] <- rbinom(sum(pid == 0L), 1, 0.5)
	pb$w <- w_new
	pb$cached_values <- list()
	expect_equal(scores_of(b), r, tolerance = 1e-9)
})

test_that("replay designs refuse the score statistic for the KK incidence classes (DECISION-v1.1.0-TODO-300e)", {
	for (ctor in list(DesignSeqOneByOneKK21, DesignSeqOneByOneKK21stepwise)) {
		set.seed(3); n <- 40L
		des <- ctor$new(response_type = "incidence", n = n, verbose = FALSE, condition_on_ws_for_rand_tests = FALSE)
		X <- data.frame(x = rnorm(n)); y <- rbinom(n, 1, stats::plogis(0.8 * X$x))
		for (t in seq_len(n)) {
			des$add_one_subject_to_experiment_and_assign(X[t, , drop = FALSE])
			EDI:::add_bounded_response_to_design(des, t, list(y = y[t], y_L = NA, y_R = NA))
		}
		for (cl in c("InferenceIncidKKCondLogitOneLik", "InferenceIncidKKGCompRiskDiff")) {
			inf <- get(cl)$new(des, verbose = FALSE)
			cnd <- NULL
			pv <- withCallingHandlers(pv_score(inf, r = 31L),
				edi_unsupported_procedure = function(cond) { cnd <<- cond; invokeRestart("muffleWarning") })
			expect_true(is.na(pv), info = cl)
			expect_identical(cnd$reason, "rand_score_requires_fixed_pairs", info = cl)
		}
	}
})

test_that("the p-value equals a hand computation on supplied permutations, through the verb and the old method", {
	skip_without_score_exports()
	cases <- list(list(cls = bern_classes, des = inc_bernoulli(8, effect = 0.4)),
		list(cls = kk_classes, des = inc_kk14(8, effect = 0.4)))
	for (cs in cases) for (cl in cs$cls) {
		inf <- get(cl)$new(cs$des, verbose = FALSE)
		p <- priv_of(inf)
		W <- p$generate_permutations(199L)$w_mat
		r <- scores_of(inf)
		ref <- hand_pval(as.numeric(crossprod(W, r)), sum(p$w * r))
		expect_identical(pv_score(inf, permutations = list(w_mat = W)), ref, info = cl)
		if ("type" %in% names(formals(edi_test_removed_method(inf, "compute_rand_two_sided_pval"))))
			expect_identical(edi_test_removed_method(inf, "compute_rand_two_sided_pval")(r = 199L, type = "score", permutations = list(w_mat = W),
				show_progress = FALSE), ref, info = cl)
	}
})

test_that("delta != 0 and transformed responses are refused (before any null fit, so no build needed)", {
	des <- inc_bernoulli(9)
	for (cl in bern_classes) {
		inf <- get(cl)$new(des, verbose = FALSE)
		expect_error(inf$compute_pval(delta = 0.5, procedure = edi_randomization(r = 51L, statistic = "score"),
			control = edi_control(show_progress = FALSE)), info = cl)
		expect_error(priv_of(inf)$compute_score_rand_pval(r = 51L, delta = 0.5), "delta = 0", info = cl)
		expect_error(priv_of(inf)$compute_score_rand_pval(r = 51L, transform_responses = "log"), "transform_responses", info = cl)
	}
	lr <- InferenceIncidLogRegr$new(des, verbose = FALSE)
	expect_error(edi_test_removed_method(lr, "compute_rand_two_sided_pval")(r = 51L, delta = 0.5, type = "score"), "delta = 0")
	kk <- InferenceIncidKKCondLogitOneLik$new(inc_kk14(9), verbose = FALSE)
	expect_error(edi_test_removed_method(kk, "compute_rand_two_sided_pval")(r = 51L, delta = 0.5, type = "score"), "delta = 0")
})

test_that("the Zhang exact incidence test is unchanged by the score type", {
	des <- inc_bernoulli(10, effect = 0.5)
	for (cl in c("InferenceIncidLogRegr", "InferenceIncidRiskDiff")) {
		inf <- get(cl)$new(des, verbose = FALSE)
		pz <- edi_test_removed_method(inf, "compute_rand_two_sided_pval")(type = "Zhang", show_progress = FALSE)
		expect_true(is.finite(pz) && pz > 0 && pz <= 1, info = cl)
		expect_identical(pz, edi_result_strip(InferenceIncidExactZhang$new(des, verbose = FALSE)$compute_pval()), info = cl)
	}
})

test_that("separation by w: the score p-value is finite and small where the refit statistic is NA", {
	skip_without_score_exports()
	refit_na <- character()
	for (kind in c("sep", "quasi")) {
		des <- inc_bernoulli(11, n = 40L, kind = kind)
		for (cl in bern_classes) {
			a <- get(cl)$new(des, verbose = FALSE); a$set_seed(1)
			ps <- suppressWarnings(pv_score(a))
			expect_true(is.finite(ps) && ps <= 0.05, info = paste(kind, cl, ps))
			if (kind == "sep") {
				b <- get(cl)$new(des, verbose = FALSE); b$set_seed(1)
				if (is.na(suppressWarnings(pv_refit(b)))) refit_na <- c(refit_na, cl)
			}
		}
	}
	# Under perfect separation the treatment MLE does not exist for these classes, so the refit statistic is NA.
	expect_true(all(c("InferenceIncidProbitRegr", "InferenceIncidGCompRiskDiff") %in% refit_na), info = paste(refit_na, collapse = ", "))
	des <- inc_kk14(11, n = 40L, kind = "sep")
	a <- InferenceIncidKKCondLogitOneLik$new(des, verbose = FALSE); a$set_seed(1)
	b <- InferenceIncidKKCondLogitOneLik$new(des, verbose = FALSE); b$set_seed(1)
	ps <- suppressWarnings(pv_score(a))
	expect_true(is.finite(ps) && ps <= 0.05, info = ps)
	expect_true(is.na(suppressWarnings(pv_refit(b))))
	# The old method skips the observed-estimate preflight for the score type.
	expect_true(is.finite(suppressWarnings(edi_test_removed_method(a, "compute_rand_two_sided_pval")(r = 99L, type = "score", show_progress = FALSE))))
})

test_that("a null fit separated by a covariate: the separated units score exactly 0 (all of them: p = 1)", {
	skip_without_score_exports()
	des <- inc_bernoulli(12, n = 40L, kind = "covsep")
	for (cl in c("InferenceIncidLogRegr", "InferenceIncidProbitRegr", "InferenceIncidGCompRiskDiff")) {
		inf <- get(cl)$new(des, verbose = FALSE)
		r <- scores_of(inf)
		expect_true(all(r == 0), info = cl)
		expect_identical(pv_score(inf, r = 99L), 1, info = cl)
	}
})

test_that("low prevalence: finite scores and p-values for every class", {
	skip_without_score_exports()
	des <- inc_bernoulli(13, n = 80L, kind = "low")
	expect_lt(mean(des$get_y()), 0.2)
	expect_gt(sum(des$get_y()), 5)
	for (cl in bern_classes) {
		inf <- get(cl)$new(des, verbose = FALSE)
		r <- scores_of(inf)
		expect_true(is.numeric(r) && length(r) == 80L && all(is.finite(r)), info = cl)
		pv <- pv_score(inf, r = 99L)
		expect_true(is.finite(pv) && pv > 0 && pv <= 1, info = cl)
	}
})

test_that("null size by simulation (300 reps, n = 50, alpha = 0.05) is within a loose band", {
	skip_without_score_exports()
	skip_on_cran()
	size_of <- function(cl, make_des, reps = 300L) {
		rej <- vapply(seq_len(reps), function(s) {
			inf <- get(cl)$new(make_des(1000L + s), verbose = FALSE)
			inf$set_seed(s)
			# The shared private method the verb dispatches to (the verb itself is checked above).
			pv <- suppressWarnings(priv_of(inf)$compute_score_rand_pval(r = 199L))
			isTRUE(pv <= 0.05)
		}, logical(1))
		mean(rej)
	}
	for (cl in c(unname(glm_classes), "InferenceIncidRiskDiff")) {
		sz <- size_of(cl, function(s) inc_bernoulli(s, n = 50L))
		expect_true(sz >= 0.01 && sz <= 0.10, info = paste(cl, sz))
	}
	sz <- size_of("InferenceIncidKKCondLogitOneLik", function(s) inc_kk14(s, n = 50L))
	expect_true(sz >= 0.01 && sz <= 0.10, info = paste("InferenceIncidKKCondLogitOneLik", sz))
})

test_that("the score p-value agrees with the refit statistic's p-value on the same data", {
	skip_without_score_exports()
	skip_on_cran()
	agree <- function(cl, make_des, reps = 25L) {
		ps <- t(vapply(seq_len(reps), function(s) {
			des <- make_des(2000L + s, effect = 1.2 * (s - 1) / (reps - 1))
			a <- get(cl)$new(des, verbose = FALSE); a$set_seed(s)
			b <- get(cl)$new(des, verbose = FALSE); b$set_seed(s)
			c(score = suppressWarnings(pv_score(a)), refit = suppressWarnings(pv_refit(b)))
		}, numeric(2)))
		stats::cor(ps[, "score"], ps[, "refit"], use = "complete.obs")
	}
	for (cl in c("InferenceIncidLogRegr", "InferenceIncidRiskDiff"))
		expect_gt(agree(cl, function(s, effect) inc_bernoulli(s, n = 50L, effect = effect)), 0.9, label = cl)
})
