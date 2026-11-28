library(testthat)
library(EDI)

# InferenceIncidKKModifiedPoisson's build_design_matrix() delegates to
# private$create_design_matrix(). v1.1.0-TODO-272 merged the former single-child
# InferenceAbstractKKModifiedPoisson into this class, which removed the abstract's
# not-implemented build_design_matrix() guard (it could only be reached by
# instantiating the internal abstract directly); the abstract no longer exists.

test_that("InferenceIncidKKModifiedPoisson's build_design_matrix() delegates to create_design_matrix()", {
	set.seed(2); n <- 20L
	des <- DesignSeqOneByOneKK14$new(n = n, response_type = "incidence", verbose = FALSE)
	X <- data.frame(x1 = rnorm(n))
	for (i in seq_len(n)) des$add_one_subject_to_experiment_and_assign(X[i, , drop = FALSE])
	w <- des$get_w()
	des$add_all_subject_responses(rbinom(n, 1, plogis(0.3 * w)))

	inf <- InferenceIncidKKModifiedPoisson$new(des, verbose = FALSE)
	priv <- inf$.__enclos_env__$private
	expect_equal(priv$build_design_matrix(), priv$create_design_matrix())
})

test_that("InferenceIncidKKModifiedPoisson inherits InferenceAbstractKKMarginalIncid directly", {
	expect_identical(InferenceIncidKKModifiedPoisson$get_inherit()$classname, "InferenceAbstractKKMarginalIncid")
	expect_false(exists("InferenceAbstractKKModifiedPoisson", envir = asNamespace("EDI"), inherits = FALSE))
})
