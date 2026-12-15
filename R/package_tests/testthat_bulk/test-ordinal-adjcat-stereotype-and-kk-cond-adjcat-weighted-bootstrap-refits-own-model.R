library(testthat)
library(EDI)

# v1.1.0-TODO-320 (DECISION-v1.1.0-TODO-320 (a)): InferenceOrdinalAdjCatLogitRegr,
# InferenceOrdinalStereotypeLogitRegr and InferenceOrdinalKKCondAdjCatLogitRegr refit their OWN model under
# bootstrap weights (compute_estimate_with_bootstrap_weights()), not the proportional-odds MASS::polr surrogate
# they used before. Checked here: all-one weights reproduce compute_estimate(); integer weights equal the class's
# estimate on the correspondingly replicated data (subjects, or KK pairs); a failed weighted fit is NA with the
# class's reason (no other model substituted); and the Bayesian-bootstrap spread is on the class's own scale
# (close to the nonparametric bootstrap of the same estimator on a seeded fixture).

skip_unless_weights_compiled <- function(fn_name) {
	f <- get(fn_name, envir = asNamespace("EDI"))
	ok <- tryCatch({ f(cbind(c(0, 1, 0, 1, 1, 0)), c(1, 2, 3, 1, 2, 3), weights = rep(1, 6)); TRUE }, error = function(e) {
		if (grepl("Incorrect number of arguments|unused argument", conditionMessage(e))) FALSE else TRUE
	})
	if (!ok) skip(paste0(fn_name, ": the installed EDI.so has no weights argument yet (rebuild needed)"))
}

ordinal_data <- function(n, Kc, seed) {
	set.seed(seed)
	x1 <- rnorm(n); x2 <- rbinom(n, 1, 0.5)
	w <- sample(rep(c(0, 1), length.out = n))
	lat <- 0.6 * w + 0.5 * x1 + 0.3 * x2 + rlogis(n)
	y <- as.integer(cut(lat, quantile(lat, seq(0, 1, length.out = Kc + 1)), include.lowest = TRUE))
	list(x1 = x1, x2 = x2, w = w, y = y)
}

bernoulli_design <- function(d, idx = seq_along(d$y)) {
	des <- DesignFixedBernoulli$new(n = length(idx), response_type = "ordinal", verbose = FALSE)
	des$add_all_subjects_to_experiment(data.frame(x1 = d$x1[idx], x2 = d$x2[idx]))
	des$overwrite_all_subject_assignments(d$w[idx])
	des$add_all_subject_responses(d$y[idx])
	des
}

with_bb_context <- function(inf) {
	priv <- inf$.__enclos_env__$private
	priv$current_bayesian_bootstrap_context <- priv$build_bayesian_bootstrap_context()
	priv
}

for (case in list(
	list(cls = "InferenceOrdinalAdjCatLogitRegr", kernel = "fast_adjacent_category_logit_cpp", reason = "adj_cat_weighted_fit_failed", rep_tol = 1e-6),
	list(cls = "InferenceOrdinalStereotypeLogitRegr", kernel = "fast_stereotype_logit_cpp", reason = "stereotype_logit_weighted_fit_failed", rep_tol = 1e-3)
)) local({
	cls <- case$cls; gen <- get(cls)
	test_that(paste0(cls, ": the weighted refit is the class's own estimator (all-one weights, replicated subjects)"), {
		skip_unless_weights_compiled(case$kernel)
		d <- ordinal_data(80L, 4L, 1L)
		inf <- gen$new(bernoulli_design(d), verbose = FALSE)
		est <- inf$compute_estimate()
		priv <- with_bb_context(inf)
		expect_equal(inf$compute_estimate_with_bootstrap_weights(rep(1, 80)), est, tolerance = 1e-6)
		set.seed(5); wi <- sample(0:3, 80L, replace = TRUE)
		ew <- inf$compute_estimate_with_bootstrap_weights(as.numeric(wi))
		er <- gen$new(bernoulli_design(d, rep(seq_len(80L), wi)), verbose = FALSE)$compute_estimate()
		# The stereotype kernel stops slightly short of the optimum (gradient ~1e-3; the replicated fit starts cold,
		# the weighted one from the full fit), so the two agree to ~1e-4 there; the adjacent-category ones to ~1e-9.
		expect_equal(ew, er, tolerance = case$rep_tol)
		expect_gt(abs(ew - est), 1e-3)
		expect_true(is.na(priv$weighted_refit_se()))
		# the weighted draw leaves the object's own estimate untouched
		expect_equal(inf$compute_estimate(), est)
	})

	test_that(paste0(cls, ": a failed weighted fit is NA with its own reason, not a substitute model"), {
		skip_unless_weights_compiled(case$kernel)
		d <- ordinal_data(60L, 3L, 2L)
		inf <- gen$new(bernoulli_design(d), verbose = FALSE)
		inf$compute_estimate()
		priv <- with_bb_context(inf)
		w_one_cat <- as.numeric(d$y == 1L)          # one category left: no likelihood to fit
		expect_true(is.na(inf$compute_estimate_with_bootstrap_weights(w_one_cat)))
		expect_identical(priv$last_weighted_refit$nonestimable_reason, case$reason)
	})
})

kk_design <- function(x1, w, m, y) {
	des <- DesignSeqOneByOneKK14$new(n = length(y), response_type = "ordinal", verbose = FALSE)
	for (i in seq_along(y)) des$add_one_subject_to_experiment_and_assign(data.frame(x1 = x1[i]))
	pr <- des$.__enclos_env__$private
	pr$m <- as.integer(m); pr$w <- as.numeric(w)
	des$add_all_subject_responses(y)
	des
}

kk_data <- function(n_pairs, n_single, seed) {
	set.seed(seed)
	n <- 2L * n_pairs + n_single
	x1 <- rnorm(n); w <- c(rep(c(0, 1), n_pairs), rbinom(n_single, 1, 0.5))
	m <- c(rep(seq_len(n_pairs), each = 2L), rep(0L, n_single))
	y <- as.integer(cut(0.4 * w + 0.3 * x1 + rlogis(n), c(-Inf, -0.6, 0.3, 1.1, Inf)))
	list(x1 = x1, w = w, m = m, y = y)
}

test_that("KK conditional adjacent-category: discordant pairs are taken in collect_discordant_pairs_cpp()'s order", {
	d <- kk_data(60L, 12L, 11L)
	inf <- InferenceOrdinalKKCondAdjCatLogitRegr$new(kk_design(d$x1, d$w, d$m, d$y), verbose = FALSE)
	inf$compute_estimate()
	priv <- inf$.__enclos_env__$private
	setup <- EDI:::ordinal_cond_clogit_compute_setup(priv)
	dsg <- EDI:::ordinal_cond_clogit_expanded_design(priv, expand_adjacent_category_data_cpp, EDI:::kk_cond_adj_cat_trials, setup)
	expect_length(dsg$row_subject, nrow(dsg$X_full))
	pr <- EDI:::kk_cond_clogit_discordant_pairs(dsg$expanded$y, dsg$expanded$strata)
	cc <- collect_discordant_pairs_cpp(as.double(dsg$expanded$y), as.double(dsg$X_full[, 1]),
		dsg$X_full[, -1, drop = FALSE] * 1.0, as.integer(dsg$expanded$strata))
	expect_identical(length(pr$i1), as.integer(cc$nd))
	expect_equal(as.numeric(cc$t_diffs), dsg$X_full[pr$i1, 1] - dsg$X_full[pr$i2, 1])
	expect_equal(unname(as.matrix(cc$X_diffs)), unname(dsg$X_full[pr$i1, -1, drop = FALSE] - dsg$X_full[pr$i2, -1, drop = FALSE]))
})

test_that("KK conditional adjacent-category: the weighted refit is the class's own conditional estimator", {
	d <- kk_data(150L, 20L, 12L)
	n <- length(d$y)
	inf <- InferenceOrdinalKKCondAdjCatLogitRegr$new(kk_design(d$x1, d$w, d$m, d$y), verbose = FALSE)
	est <- inf$compute_estimate()
	priv <- with_bb_context(inf)
	ctx <- priv$current_bayesian_bootstrap_context
	# not constant (so the refit runs, not the constant-weight shortcut), but numerically all one
	w1 <- rep(1, ctx$n_units); w1[1L] <- 1 + 1e-7
	# the full fit stops at its L-BFGS tolerance (~1e-5), the weighted IRLS refit at the optimum
	expect_equal(inf$compute_estimate_with_bootstrap_weights(w1), est, tolerance = 1e-4)
	# integer pair / reservoir weights equal replicating the pairs (each copy its own stratum)
	set.seed(4); wu <- sample(0:3, ctx$n_units, replace = TRUE)
	ew <- inf$compute_estimate_with_bootstrap_weights(as.numeric(wu))
	wsub <- wu[ctx$row_to_unit]
	idx <- rep(seq_len(n), wsub)
	copy <- sequence(wsub)
	m_new <- ifelse(d$m[idx] > 0L, (d$m[idx] - 1L) * 10L + copy, 0L)
	m_new[m_new > 0L] <- as.integer(factor(m_new[m_new > 0L]))
	er <- InferenceOrdinalKKCondAdjCatLogitRegr$new(kk_design(d$x1[idx], d$w[idx], m_new, d$y[idx]), verbose = FALSE)$compute_estimate()
	# the full fit stops at the L-BFGS tolerance, the weighted one at its own
	expect_equal(ew, er, tolerance = 1e-4)
	expect_gt(abs(ew - est), 1e-3)
})

test_that("KK conditional adjacent-category: a failed weighted fit is NA with its own reason", {
	d <- kk_data(60L, 12L, 13L)
	inf <- InferenceOrdinalKKCondAdjCatLogitRegr$new(kk_design(d$x1, d$w, d$m, d$y), verbose = FALSE)
	inf$compute_estimate()
	priv <- with_bb_context(inf)
	w0 <- rep(0, priv$current_bayesian_bootstrap_context$n_units); w0[1:3] <- 1   # too few discordant pairs left
	expect_true(is.na(inf$compute_estimate_with_bootstrap_weights(w0)))
	expect_identical(priv$last_weighted_refit$nonestimable_reason, "kk_cond_adj_cat_weighted_fit_failed")
})

test_that("the three classes offer the Bayesian bootstrap and its spread is on the class's own scale", {
	skip_on_cran()
	skip_unless_weights_compiled("fast_adjacent_category_logit_cpp")
	skip_unless_weights_compiled("fast_stereotype_logit_cpp")
	d <- ordinal_data(200L, 3L, 21L)
	kd <- kk_data(100L, 20L, 22L)
	objs <- list(
		InferenceOrdinalAdjCatLogitRegr$new(bernoulli_design(d), verbose = FALSE),
		InferenceOrdinalStereotypeLogitRegr$new(bernoulli_design(d), verbose = FALSE),
		InferenceOrdinalKKCondAdjCatLogitRegr$new(kk_design(kd$x1, kd$w, kd$m, kd$y), verbose = FALSE)
	)
	for (inf in objs) {
		expect_true(inf$supports("bayesian_bootstrap")[["bayesian_bootstrap"]])
		inf$set_seed(320L)
		ctl <- edi_control(show_progress = FALSE, num_cores = 1L)
		bb <- as.numeric(unlist(resampled_draws(inf$compute_se(procedure = edi_bootstrap(weights = "bayesian", B = 200L), control = ctl))))
		bb <- bb[is.finite(bb)]
		expect_gt(length(bb), 190L)
		# Reference spread of the same estimator: the nonparametric bootstrap, or for the KK class (whose sequential
		# KK14 design refuses subject resampling) its own Wald standard error.
		ref_se <- if (inherits(inf, "InferenceOrdinalKKCondAdjCatLogitRegr")) {
			as.numeric(inf$compute_se())
		} else {
			np <- as.numeric(unlist(resampled_draws(inf$compute_se(procedure = edi_bootstrap(B = 200L), control = ctl))))
			sd(np[is.finite(np)])
		}
		ratio <- sd(bb) / ref_se
		expect_gt(ratio, 0.75); expect_lt(ratio, 1.33)
		expect_equal(stats::median(bb), as.numeric(inf$compute_estimate()), tolerance = 0.5 * ref_se, scale = 1)
	}
})
