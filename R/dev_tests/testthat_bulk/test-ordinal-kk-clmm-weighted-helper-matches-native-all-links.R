library(testthat)
library(EDI)

# v1.0.5 TODO-31 (bug_fix_plans/v1_0_5/clmm_sigma_collapse_false_convergence.md TODO-2, E3; G6 #45
# (ii)(a), 2026-10-22). The Bayesian-bootstrap weighted refit (compute_weighted_clmm_estimate) used to
# call ordinal::clmm, whose cloglog/loglog names are swapped upstream; before that fix the cloglog BB
# refit fitted log-log (golden design: 0.2076 vs native 0.0869). Since v1.1.0-TODO-321 the refit is the
# native kernel with case weights. With unit weights it must reproduce the native point estimate on all
# four links (within 2e-3), and the native cloglog fit must agree with clmm's correctly named model
# (golden; edi_test_clmm_link_name() in helper-ordinal-clmm-link-names.R).

skip_if_not_installed("ordinal")

cls <- c(logit = "InferenceOrdinalKKCLMM", probit = "InferenceOrdinalKKCLMMProbit",
	cauchit = "InferenceOrdinalKKCLMMCauchit", cloglog = "InferenceOrdinalKKCLMMCloglog")

golden_design <- function(n = 60L, seed = 20260819L) {
	set.seed(seed)
	X <- data.frame(x1 = rnorm(n), x2 = rnorm(n))
	des <- DesignSeqOneByOneKK14$new(n = n, response_type = "ordinal", verbose = FALSE)
	for (i in seq_len(n)) {
		w_i <- des$add_one_subject_to_experiment_and_assign(X[i, , drop = FALSE])
		eta <- 0.4 * ((w_i + 1) / 2) + 0.2 * X$x1[i]
		u <- runif(1L)
		cuts <- plogis(c(-0.8, 0.2, 1.2) - eta)
		y <- if (u <= cuts[1L]) 1L else if (u <= cuts[2L]) 2L else if (u <= cuts[3L]) 3L else 4L
		des$add_one_subject_response(i, y)
	}
	des
}

# Same fixture as test-ordinal-kk-clmm-gradient-tolerance-matches-clmm.R (seed 302).
design_302 <- function(seed = 302L, n = 200L) {
	set.seed(seed)
	des <- DesignSeqOneByOneKK14$new(response_type = "ordinal", n = n, verbose = FALSE)
	X <- data.frame(x = rnorm(n))
	for (i in seq_len(n)) des$add_one_subject_to_experiment_and_assign(X[i, , drop = FALSE])
	w <- des$get_w()
	m <- des$.__enclos_env__$private$m[seq_len(n)]
	u <- ifelse(m > 0, rnorm(max(m))[pmax(m, 1)], 0) * 0.9
	y <- as.integer(cut(0.7 * w + 0.4 * X$x + u + rlogis(n), c(-Inf, -1, 0.5, Inf)))
	des$add_all_subject_responses(y)
	des
}

test_that("public Bayesian bootstrap refuses the Cauchit and Cloglog links", {
	des <- golden_design()
	procedure <- edi_bootstrap(weights = "bayesian", B = 19L)
	for (link in c("cauchit", "cloglog")) {
		inf <- get(cls[[link]])$new(des, verbose = FALSE)
		expect_false(isTRUE(inf$supports("bayesian_bootstrap")[[1L]]))
		expect_true(isTRUE(inf$supports("randomization_test")[[1L]]))
		for (call in list(inf$compute_pval, inf$compute_ci)) {
			err <- tryCatch(call(procedure = procedure), edi_unsupported_procedure_error = identity)
			expect_s3_class(err, "edi_unsupported_procedure_error")
			expect_identical(err$reason, "kk_clmm_bayesian_bootstrap_link_not_validated")
		}
	}
	for (link in c("logit", "probit")) {
		inf <- get(cls[[link]])$new(des, verbose = FALSE)
		expect_true(isTRUE(inf$supports("bayesian_bootstrap")[[1L]]))
	}
})

test_that("unit-weight native CLMM refit equals the native estimate on all four links", {
	designs <- list(golden = list(des = golden_design(), formula = ~ x1 + x2),
		seed302 = list(des = design_302(), formula = NULL))
	for (dn in names(designs)) for (link in names(cls)) {
		info <- paste(dn, link)
		inf <- get(cls[[link]])$new(designs[[dn]]$des, model_formula = designs[[dn]]$formula, verbose = FALSE)
		native <- unname(inf$compute_estimate(estimate_only = TRUE))
		p <- inf$.__enclos_env__$private
		bb <- p$compute_weighted_clmm_estimate(rep(1, p$n), estimate_only = TRUE)$beta_hat_T
		expect_true(is.finite(bb), info = info)
		expect_equal(bb, native, tolerance = 2e-3, scale = 1, info = info)
	}
})

test_that("native cloglog fit matches clmm's correctly named model (golden), not log-log", {
	des <- golden_design()
	inf <- InferenceOrdinalKKCLMMCloglog$new(des, model_formula = ~ x1 + x2, verbose = FALSE)
	est_native <- unname(inf$compute_estimate(estimate_only = TRUE))
	p <- inf$.__enclos_env__$private
	d <- data.frame(y = factor(p$y, ordered = TRUE), p$clmm_predictors_df(), group_id = factor(p$clmm_group_id()))
	right <- suppressWarnings(ordinal::clmm(y ~ w + x1 + x2 + (1 | group_id), data = d,
		link = edi_test_clmm_link_name("cloglog"), nAGQ = 20))
	wrong <- suppressWarnings(ordinal::clmm(y ~ w + x1 + x2 + (1 | group_id), data = d,
		link = setdiff(c("cloglog", "loglog"), edi_test_clmm_link_name("cloglog")), nAGQ = 20))
	expect_equal(est_native, unname(coef(right)["w"]), tolerance = 5e-3, scale = 1)
	expect_gt(abs(est_native - unname(coef(wrong)["w"])), 0.02)
})
