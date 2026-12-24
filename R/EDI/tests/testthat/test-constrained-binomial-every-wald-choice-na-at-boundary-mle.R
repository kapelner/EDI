# v1.0.7-TODO-291: when the maximum-likelihood estimate of InferenceIncidBinomialIdentityRiskDiff or
# InferenceIncidLogBinomial lies on the boundary of the parameter space, no Wald choice may give a p-value or an
# interval. edi_wald(information = "fisher") did. Every SE choice of edi_wald() is checked on a matched design (cluster
# types) and an unmatched one (unit types), and off the boundary the Fisher choice still answers.

boundary_design <- function(matched, slope, seed = 1L, n = 120L) {
	set.seed(seed)
	X <- as.data.frame(scale(data.frame(x1 = rnorm(n), x2 = rnorm(n), x3 = rnorm(n), x4 = rnorm(n))) / 4)
	des <- (if (matched) DesignFixedBinaryMatch else DesignFixedBernoulli)$new(n = n, response_type = "incidence", seed = seed, verbose = FALSE)
	des$add_all_subjects_to_experiment(X)
	des$assign_w_to_all_subjects()
	des$add_all_subject_responses(rbinom(n, 1, plogis(qlogis(0.35) + slope * (2 * X$x1 - 1.5 * X$x2 + X$x3) + 0.3 * des$get_w())))
	des
}
links <- c(InferenceIncidBinomialIdentityRiskDiff = "identity", InferenceIncidLogBinomial = "log")
fitted_design <- function(inf) inf$.__enclos_env__$private$cached_values$likelihood_test_context$X
subjects_on_boundary <- function(inf, class_name) EDI:::edi_binomial_mle_n_on_boundary(fitted_design(inf),
	as.numeric(inf$.__enclos_env__$private$cached_mod$b), links[[class_name]])
collect <- function(expr) {
	reasons <- character()
	value <- withCallingHandlers(expr, warning = function(w) {
		reasons <<- c(reasons, class(w)[1L], w$reason %||% "")
		invokeRestart("muffleWarning")
	})
	list(value = as.numeric(value), reasons = reasons)
}

test_that("no Wald choice gives a p-value or interval at a boundary MLE", {
	skip_on_cran()
	for (matched in c(FALSE, TRUE)) {
		des <- boundary_design(matched, slope = 2)
		choices <- c(list(default = edi_wald(), class_default = edi_wald(se = "class_default"), fisher = edi_wald(information = "fisher"),
			fisher_t = edi_wald(information = "fisher", df = 20), observed = edi_wald(information = "observed")),
			lapply(stats::setNames(nm = c("classical", "HC0", "HC1", "HC2", "HC3", if (matched) c("CR0a", "CR0b", "CR1", "CR2a", "CR2b", "CR3") else c("HC4", "HC4m", "HC5"))),
				function(se) edi_wald(se = se)))
		for (class_name in names(links)) {
			inf <- get(class_name)$new(des, model_formula = ~., verbose = FALSE)
			suppressWarnings(inf$compute_estimate())
			expect_gt(subjects_on_boundary(inf, class_name), 0L)
			for (choice in names(choices)) {
				info <- paste(class_name, choice, if (matched) "matched" else "unmatched")
				for (res in list(collect(inf$compute_pval(procedure = choices[[choice]])), collect(inf$compute_ci(procedure = choices[[choice]])))) {
					expect_true(all(is.na(res$value)), info = info)
					expect_true(any(c("edi_wald_mle_boundary_unavailable", "wald_mle_on_parameter_space_boundary") %in% res$reasons), info = info)
				}
			}
		}
	}
})

test_that("off the boundary the Fisher-information Wald interval is estimate +- z sqrt((X'WX)^-1)", {
	skip_on_cran()
	des <- boundary_design(FALSE, slope = 0)
	for (class_name in names(links)) {
		inf <- get(class_name)$new(des, model_formula = ~., verbose = FALSE)
		est <- as.numeric(suppressWarnings(inf$compute_estimate()))
		expect_identical(subjects_on_boundary(inf, class_name), 0L)
		X <- fitted_design(inf)
		eta <- drop(X %*% as.numeric(inf$.__enclos_env__$private$cached_mod$b))
		weight <- if (links[[class_name]] == "identity") 1 / (eta * (1 - eta)) else exp(eta) / (1 - exp(eta))
		se <- sqrt(solve(crossprod(X, weight * X))[2L, 2L])
		ci <- as.numeric(inf$compute_ci(procedure = edi_wald(information = "fisher")))
		expect_equal(ci, est + c(-1, 1) * qnorm(0.975) * se, tolerance = 1e-5)
	}
})
