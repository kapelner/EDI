# v1.0.7-TODO-289: a studentized Bayesian-bootstrap interval divides each replicate by that replicate's own standard
# error. 30 classes offered the type although their reweighted refit computes no standard error, so every call ran all
# its refits and returned NA. Sweep over every public class: a class offers the type exactly when its reweighted refit
# returns a standard error; otherwise the call is refused before any refit, and the class support table says so.

studentized_types <- c("studentized", "bootstrap-t")

replicate_standard_errors <- function(class_name) {
	for (kind in c("ibcrd", "kk14", "bernoulli")) {
		response_type <- (EDI:::EDI_UNIFIED_CLASS_SUPPORT[[class_name]]$response_types %||% "continuous")[1L]
		se <- tryCatch(suppressWarnings(suppressMessages({
			inf <- get(class_name)$new(unified_api_fixture_design(response_type, kind), verbose = FALSE)
			inf$num_cores <- 1L
			inf$compute_estimate()
			private <- inf$.__enclos_env__$private
			private$seed <- 1L
			private$approximate_bayesian_bootstrap_statistics_beta_hat_T(B = 3L, show_progress = FALSE, na.rm = FALSE, require_se = TRUE)
		})), error = function(e) NULL)
		if (!is.null(se) && any(is.finite(se$theta))) return(list(inf = inf, se = se$se[is.finite(se$theta)]))
	}
	NULL
}

test_that("every public class offers the studentized Bayesian bootstrap exactly when its refit has a standard error", {
	skip_on_cran()
	checked <- refused <- character()
	for (class_name in names(EDI:::EDI_UNIFIED_CLASS_SUPPORT)) {
		support <- EDI:::EDI_UNIFIED_CLASS_SUPPORT[[class_name]]
		if (!("bayesian_bootstrap" %in% support$capabilities)) next
		offered <- studentized_types %in% support$bayesian_bootstrap_ci_types
		expect_identical(studentized_types %in% support$bayesian_bootstrap_pval_types, offered, info = class_name)
		expect_identical(length(unique(offered)), 1L, info = class_name)
		run <- replicate_standard_errors(class_name)
		if (is.null(run)) next
		checked <- c(checked, class_name)
		expect_identical(any(is.finite(run$se) & run$se > 0), offered[1L], info = class_name)
		if (offered[1L]) next
		refused <- c(refused, class_name)
		private <- run$inf$.__enclos_env__$private
		private$cached_values$bayes_boot_stats_cache <- NULL
		for (type in studentized_types) {
			procedure <- edi_bootstrap(weights = "bayesian", type = type, B = 19L)
			for (call in list(function() run$inf$compute_ci(procedure = procedure), function() run$inf$compute_pval(procedure = procedure))) {
				err <- tryCatch(call(), error = function(e) e)
				expect_s3_class(err, "edi_unsupported_procedure")
				expect_identical(err$reason, "bayesian_bootstrap_replicate_standard_error_not_available", info = class_name)
			}
		}
		expect_null(private$cached_values$bayes_boot_stats_cache, info = class_name) # no refit was run
	}
	expect_gte(length(checked), 80L)
	expect_length(refused, 33L)
})

test_that("a refused class keeps the other Bayesian types, and a class with the standard error keeps the studentized one", {
	skip_on_cran()
	inf <- unified_api_fixture_object("InferencePropFractionalLogit")
	for (type in c("percentile", "basic", "wald")) {
		expect_true(all(is.finite(as.numeric(inf$compute_ci(procedure = edi_bootstrap(weights = "bayesian", type = type, B = 49L, seed = 1))))), info = type)
	}
	expect_error(inf$compute_ci(procedure = edi_bootstrap(weights = "bayesian", type = "studentized", B = 49L)),
		"type = \"percentile\"", fixed = TRUE)
	inf <- unified_api_fixture_object("InferenceContinOLS")
	expect_true(all(is.finite(as.numeric(inf$compute_ci(procedure = edi_bootstrap(weights = "bayesian", type = "studentized", B = 49L, seed = 1))))))
})
