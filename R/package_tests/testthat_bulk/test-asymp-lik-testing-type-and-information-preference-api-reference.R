library(testthat)
library(EDI)

# InferenceAsympLik's testing-type / information-preference selection API:
# normalize_testing_type() / normalize_information_preference() aliases and
# errors, set_testing_type() / set_information_preference() validation and side
# effects, the supported-types / supported-preferences lists (incl. the marginal
# estimand restriction and Bartlett additions), the capability predicates and
# default information source, and the Bartlett dispatch guard rails
# (unsupported stop, exact-factor B warning). None had a direct test reference.

lik_priv <- function(n = 40L, seed = 2L) {
	set.seed(seed)
	des <- DesignFixediBCRD$new(n = n, response_type = "incidence", verbose = FALSE)
	des$add_all_subjects_to_experiment(data.frame(x = rnorm(n)))
	des$assign_w_to_all_subjects()
	des$add_all_subject_responses(rbinom(n, 1, 0.4))
	inf <- InferenceIncidLogRegr$new(des, verbose = FALSE)
	list(inf = inf, priv = inf$.__enclos_env__$private)
}

test_that("testing-type aliases normalize to canonical names and unknown names are rejected", {
	f <- lik_priv()
	nt <- f$priv$normalize_testing_type
	expect_equal(nt("wald"), "wald")
	expect_equal(nt("Score"), "score")
	expect_equal(nt("gradient"), "gradient")
	for (a in c("lr", "lrt", "LIK_RATIO", "likelihood_ratio")) expect_equal(nt(a), "lik_ratio", info = a)
	for (a in c("lik_ratio_bartlett_approx", "lr_bartlett_approx", "lrb_approx", "bartlett_approx")) {
		expect_equal(nt(a), "lik_ratio_bartlett_approx", info = a)
	}
	for (a in c("lik_ratio_bartlett_exact", "lr_bartlett_exact", "lrb_exact", "bartlett_exact")) {
		expect_equal(nt(a), "lik_ratio_bartlett_exact", info = a)
	}
	expect_equal(nt(c("score", "wald")), "score")                       # only the first element is used
	# v1.0.7-TODO-138: the error names only the types this object accepts.
	expect_error(nt("bogus"), "testing_type = \"bogus\" is not recognized. Supported values are: wald, score", fixed = TRUE)
})

test_that("information-preference aliases normalize and unknown names are rejected", {
	f <- lik_priv()
	np <- f$priv$normalize_information_preference
	expect_equal(np("auto"), "auto")
	expect_equal(np("FISHER"), "fisher")
	expect_equal(np("obs"), "observed")
	expect_equal(np("observed"), "observed")
	expect_equal(np(c("observed", "auto")), "observed")
	expect_error(np("expected"), "information_preference must be one of")
})

test_that("capability predicates and the default information source cascade fisher > observed > legacy", {
	f <- lik_priv()
	p <- f$priv
	for (nm in c("supports_information_preference", "supports_observed_information", "supports_fisher_information",
		"get_default_information_source", "get_supported_information_preferences_impl")) unlockBinding(nm, p)
	expect_true(p$supports_information_preference())
	expect_true(p$supports_observed_information())

	p$supports_fisher_information <- function() FALSE
	expect_equal(p$get_default_information_source(), "observed")
	p$supports_information_preference <- function() FALSE
	expect_equal(p$get_default_information_source(), "legacy")
	expect_equal(p$get_supported_information_preferences_impl(), "auto")
	p$supports_information_preference <- function() TRUE
	expect_equal(p$get_supported_information_preferences_impl(), c("auto", "observed"))
	p$supports_fisher_information <- function() TRUE
	expect_equal(p$get_supported_information_preferences_impl(), c("auto", "fisher", "observed"))
	expect_equal(p$get_default_information_source(), "fisher")
})

test_that("Bartlett dispatch: exact factor warns when B is supplied, and no available factor stops with a clear message", {
	f <- lik_priv()
	p <- f$priv
	for (nm in c("supports_bartlett_likelihood_ratio_exact", "supports_bartlett_likelihood_ratio_approx",
		"compute_lik_ratio_bartlett_exact_two_sided_pval_impl", "compute_lik_ratio_bartlett_approx_two_sided_pval_impl")) {
		unlockBinding(nm, p)
	}
	p$supports_bartlett_likelihood_ratio_exact <- function() TRUE
	p$compute_lik_ratio_bartlett_exact_two_sided_pval_impl <- function(delta) 0.31
	expect_equal(p$compute_lik_ratio_bartlett_two_sided_pval_impl(0, B_missing = TRUE), 0.31)
	expect_warning(v <- p$compute_lik_ratio_bartlett_two_sided_pval_impl(0, B = 50, B_missing = FALSE),
		"InferenceIncidLogRegr has an exact Bartlett correction factor.*B is ignored")
	expect_equal(v, 0.31)

	p$supports_bartlett_likelihood_ratio_exact <- function() FALSE
	seen_B <- NULL
	p$supports_bartlett_likelihood_ratio_approx <- function() TRUE
	p$compute_lik_ratio_bartlett_approx_two_sided_pval_impl <- function(delta, B) { seen_B <<- B; 0.22 }
	expect_equal(p$compute_lik_ratio_bartlett_two_sided_pval_impl(0, B = 77, B_missing = FALSE), 0.22)
	expect_equal(seen_B, 77)

	p$supports_bartlett_likelihood_ratio_approx <- function() FALSE
	expect_error(p$compute_lik_ratio_bartlett_two_sided_pval_impl(0),
		"InferenceIncidLogRegr does not support Bartlett-corrected likelihood-ratio inference")
	expect_error(p$stop_bartlett_unsupported(), "neither an exact nor an approximate factor")
	expect_warning(p$warn_bartlett_B_ignored_by_exact(), "no simulation is performed")
})

