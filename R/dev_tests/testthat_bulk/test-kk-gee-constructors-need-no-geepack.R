library(testthat)
library(EDI)

# v1.1.0 (DECISION-v1.1.0-TODO-321): the KK GEE classes fit only with the internal Rcpp GEE solver; the
# geepack engine and its constructor guards were removed. The classes construct and fit with geepack
# (mocked as) unavailable, and passing use_rcpp is an unused-argument error. InferenceOrdinalKKGEE still
# needs multgee (its fit is multgee::ordLORgee).

kk_gee_des <- function(rt, gen, seed = 1L, n = 30L) {
	set.seed(seed)
	des <- DesignSeqOneByOneKK14$new(n = n, response_type = rt, verbose = FALSE)
	for (i in seq_len(n)) des$add_one_subject_to_experiment_and_assign(data.frame(x1 = rnorm(1)))
	des$add_all_subject_responses(gen(n))
	des
}

test_that("the KK GEE classes construct and fit with geepack (mocked as) unavailable, and refuse use_rcpp", {
	cases <- list(
		list(cls = InferenceIncidKKGEE, des = kk_gee_des("incidence", function(n) rbinom(n, 1, 0.5))),
		list(cls = InferenceCountPoissonKKGEE, des = kk_gee_des("count", function(n) rpois(n, 2), seed = 2L)),
		list(cls = InferencePropKKGEE, des = kk_gee_des("proportion", function(n) runif(n, 0.05, 0.95), seed = 3L))
	)
	for (cs in cases) {
		with_mocked_bindings(
			check_package_installed = function(pkg, ...) !identical(pkg, "geepack"),
			.package = "EDI",
			code = {
				inf <- cs$cls$new(cs$des, verbose = FALSE)
				expect_true(is.finite(inf$compute_estimate()))
			}
		)
		expect_error(cs$cls$new(cs$des, use_rcpp = FALSE, verbose = FALSE), "unused argument")
	}
})

# docs-claims audit, finding docs-claims-dfabf84ea: InferenceOrdinalKKGEE always requires 'multgee' and errors at
# construction without it.
test_that("InferenceOrdinalKKGEE errors at construction when multgee is (mocked as) unavailable", {
	set.seed(3L)
	n <- 30L
	des <- DesignSeqOneByOneKK14$new(n = n, response_type = "ordinal", verbose = FALSE)
	for (i in seq_len(n)) des$add_one_subject_to_experiment_and_assign(data.frame(x1 = rnorm(1)))
	des$add_all_subject_responses(sample(1:4, n, replace = TRUE))
	with_mocked_bindings(
		check_package_installed = function(pkg, ...) !identical(pkg, "multgee"),
		.package = "EDI",
		code = expect_error(
			InferenceOrdinalKKGEE$new(des, verbose = FALSE),
			"Package 'multgee' is required for InferenceOrdinalKKGEE. Please install it.",
			fixed = TRUE
		)
	)
})
