library(testthat)
library(EDI)

# InferenceAllKKWilcoxIVWC's five public jackknife methods (inference_all_KK_wilcox_ivwc.R) each
# unconditionally report non-estimable and cache the class-specific reason
# "kk_wilcox_hl_jackknife_not_supported" (distinct from InferenceAllSimpleWilcox's sibling
# "wilcox_hl_jackknife_not_supported", already covered by test-wilcox-jackknife-always-nonestimable-
# and-suite-task-filter-reference.R -- confirmed via a codebase-wide grep that the "kk_"-prefixed
# reason string, unlike its simple-Wilcox sibling, had zero test references anywhere despite
# InferenceAllKKWilcoxIVWC itself being otherwise well-tested elsewhere). Same NA-plus-cached-reason
# contract as the simple-Wilcox sibling; reached on a real KK14-matched design instance, mirroring the
# existing test's structure and assertions but for the KK compound class and its own reason string.

kk_wilcox_fx <- function(n = 12L, seed = 1L) {
	set.seed(seed)
	des <- DesignSeqOneByOneKK14$new(n = n, response_type = "continuous", verbose = FALSE)
	X <- data.frame(x1 = rnorm(n))
	for (i in seq_len(n)) {
		w_i <- des$add_one_subject_to_experiment_and_assign(X[i, , drop = FALSE])
		des$add_one_subject_response(i, rnorm(1) + 0.35 * w_i)
	}
	inf <- InferenceAllKKWilcoxIVWC$new(des, verbose = FALSE)
	list(inf = inf, des = des)
}

test_that("jackknife_always_nonestimable() is TRUE for the KK Wilcox IVWC class", {
	f <- kk_wilcox_fx()
	expect_true(f$inf$.__enclos_env__$private$jackknife_always_nonestimable())
})

# TODO-116: unsupported-procedure stubs signal a classed `edi_unsupported_procedure` warning, return NA, record
# cached_values$unsupported_procedure_reason, and leave is_nonestimable() and the Wald caches untouched.


test_that("KK Wilcox fast randomization accepts the dispatcher's double permutation matrices", {
	f <- kk_wilcox_fx(n = 20L, seed = 7L)
	p <- f$inf$.__enclos_env__$private
	p$compute_basic_match_data()
	# `generate_permutations()` caches assignment matrices as doubles.  The
	# native fast kernel maps them as MatrixXi, so this boundary conversion must
	# happen here rather than relying on the fallback to conceal a type error.
	w <- as.numeric(p$w)
	m <- as.numeric(p$m); m[is.na(m)] <- 0
	perms_double <- list(w_mat = cbind(w, 1 - w), m_mat = cbind(m, m))
	expect_identical(typeof(perms_double$w_mat), "double")
	expect_identical(typeof(perms_double$m_mat), "double")
	got_double <- p$compute_fast_randomization_distr(
		p$y, perms_double, delta = 0, transform_responses = "none"
	)
	perms_integer <- list(
		w_mat = matrix(as.integer(perms_double$w_mat), nrow = length(w)),
		m_mat = matrix(as.integer(perms_double$m_mat), nrow = length(m))
	)
	got_integer <- p$compute_fast_randomization_distr(
		p$y, perms_integer, delta = 0, transform_responses = "none"
	)
	expect_length(got_double, 2L)
	expect_true(all(is.finite(got_double)))
	expect_equal(got_double, got_integer, tolerance = 1e-10)
})

# Owner ruling 2026-12-03: the inference registry declares this procedure unsupported for the class, so it is not
# advertised and every call raises an error of class edi_unsupported_procedure_error carrying the reason (it used
# to warn and return NA). The fit's estimate and state are left alone.
expect_unsupported_error <- function(expr, reason) {
	err <- tryCatch(expr, error = function(e) e)
	expect_s3_class(err, "edi_unsupported_procedure_error")
	if (inherits(err, "edi_unsupported_procedure_error")) expect_identical(err$reason, reason)
	invisible(err)
}

test_that("every jackknife method raises the registry's classed error (kk_wilcox_hl_jackknife_not_supported) and leaves the fit alone", {
	inf <- kk_wilcox_fx(seed = 2L)$inf
	est <- suppressWarnings(inf$compute_estimate())
	expect_false(inf$supports("jackknife"))
	# v1.1.0-TODO-299 Phase 4: the five removed compute_jackknife_*() methods are reached through their verb calls
	jackknife_calls <- list(
		estimate = function() inf$compute_estimate(estimate_type = "jackknife_bc", procedure = edi_jackknife()),
		bias_estimate = function() estimated_bias(inf$compute_estimate(estimate_type = "jackknife_bc", procedure = edi_jackknife())),
		std_error = function() inf$compute_se(procedure = edi_jackknife()),
		wald_two_sided_pval = function() inf$compute_pval(procedure = edi_wald(se = edi_jackknife())),
		wald_confidence_interval = function() inf$compute_ci(procedure = edi_wald(se = edi_jackknife()))
	)
	for (call in jackknife_calls) expect_unsupported_error(call(), "kk_wilcox_hl_jackknife_not_supported")
	expect_identical(suppressWarnings(inf$compute_estimate()), est)
})
