library(testthat)
library(EDI)

# v1.0.7-TODO-185: the reweighted KK GEE fit never returned a standard error, so the studentized
# Bayesian bootstrap of InferencePropKKGEE, InferenceIncidKKGEE and InferenceCountPoissonKKGEE was
# always NA. The refit's standard error uses the weights as cluster multiplicities.

make_kk_gee_fit <- function(response_type, cls, n = 60L) {
	X <- data.frame(x1 = rnorm(n), x2 = rnorm(n))
	des <- DesignFixedBinaryMatch$new(n = n, response_type = response_type, verbose = FALSE)
	des$add_all_subjects_to_experiment(X)
	des$assign_w_to_all_subjects()
	eta <- 0.3 * des$get_w() + 0.4 * X$x1
	des$add_all_subject_responses(switch(response_type,
		proportion = plogis(eta + rnorm(n, sd = 0.5)), incidence = as.numeric(rbinom(n, 1, plogis(eta))),
		count = as.numeric(rpois(n, exp(1 + eta)))))
	cls$new(des, verbose = FALSE)
}
gee_cases <- list(
	proportion = list(InferencePropKKGEE, binomial()),
	incidence = list(InferenceIncidKKGEE, binomial()),
	count = list(InferenceCountPoissonKKGEE, poisson())
)
set_pair_context <- function(inf, m) inf$.__enclos_env__$private$current_bayesian_bootstrap_context <-
	list(row_to_unit = match(m, unique(m)), unit_group_id = rep(1L, length(unique(m))), n_units = length(unique(m)))

test_that("the refit's standard error matches a base-R sandwich that counts each pair w_g times", {
	set.seed(18501)
	for (rt in names(gee_cases)) {
		inf <- make_kk_gee_fit(rt, gee_cases[[rt]][[1L]])
		p <- inf$.__enclos_env__$private
		m <- p$m
		set_pair_context(inf, m)
		w_g <- rexp(length(unique(m)))
		est <- inf$compute_estimate_with_bootstrap_weights(w_g)
		se <- p$weighted_refit_se()
		p$fit_weighted_gee_with_fallback(w_g[match(m, unique(m))])
		fit <- p$cached_values$weighted_gee_fit
		fam <- gee_cases[[rt]][[2L]]
		fd <- p$build_gee_fit_data()
		X <- cbind(1, as.matrix(fd$dat))
		eta <- drop(X %*% fit$beta)
		mu <- fam$linkinv(eta); D <- X * fam$mu.eta(eta); r <- fd$y_sorted - mu
		B <- M <- matrix(0, ncol(X), ncol(X))
		w_pair <- w_g[match(fd$id_sorted[!duplicated(fd$id_sorted)], unique(m))]
		for (g in seq_along(w_pair)) {
			i <- which(fd$id_sorted == unique(fd$id_sorted)[g])
			s <- sqrt(fam$variance(mu[i]))
			V <- outer(s, s) * matrix(c(1, fit$alpha, fit$alpha, 1), 2L)
			A <- t(D[i, ]) %*% solve(V)
			B <- B + w_pair[g] * A %*% D[i, ]
			M <- M + w_pair[g] * tcrossprod(A %*% r[i])
		}
		V_ref <- solve(B) %*% M %*% solve(B) * mean(w_pair)
		j <- p$gee_treatment_index(fit$beta)
		expect_equal(se, sqrt(V_ref[j, j]), tolerance = 1e-6, info = rt)

		# The weights' overall scale does not matter, and unit weights give the observed fit's standard error.
		inf$compute_estimate_with_bootstrap_weights(7 * w_g)
		expect_equal(p$weighted_refit_se(), se, tolerance = 1e-5, info = rt)
		set_pair_context(inf, m)
		inf$compute_estimate_with_bootstrap_weights(rep(1, length(w_g)))
		se_unit <- p$weighted_refit_se()
		observed <- p$fit_gee()
		expect_equal(se_unit, sqrt(observed$vcov[j, j]), tolerance = 1e-5, info = rt)
		expect_true(is.finite(est))
		inf$compute_estimate_with_bootstrap_weights(w_g, estimate_only = TRUE)
		expect_true(is.na(p$weighted_refit_se()))
	}
})

test_that("weights that differ within a pair give no standard error", {
	set.seed(18502)
	inf <- make_kk_gee_fit("proportion", InferencePropKKGEE)
	p <- inf$.__enclos_env__$private
	p$current_bayesian_bootstrap_context <- list(row_to_unit = 1:60, unit_group_id = rep(1L, 60L), n_units = 60L)
	expect_true(is.finite(inf$compute_estimate_with_bootstrap_weights(rexp(60))))
	expect_true(is.na(p$weighted_refit_se()))
})

test_that("the studentized Bayesian bootstrap returns an interval and a p-value", {
	set.seed(18503)
	for (rt in names(gee_cases)) {
		inf <- make_kk_gee_fit(rt, gee_cases[[rt]][[1L]])
		proc <- edi_bootstrap(weights = "bayesian", type = "studentized", B = 99)
		ctl <- edi_control(show_progress = FALSE)
		ci <- as.numeric(inf$compute_ci(procedure = proc, control = ctl))
		est <- as.numeric(inf$compute_estimate())
		expect_true(all(is.finite(ci)) && ci[1L] < est && est < ci[2L], info = rt)
		pv <- as.numeric(inf$compute_pval(procedure = proc, control = ctl))
		expect_true(is.finite(pv) && pv > 0 && pv <= 1, info = rt)
	}
})
