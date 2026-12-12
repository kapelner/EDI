library(testthat)
library(EDI)

# InferenceRandCustom's private install_stat_cpp() (inference_rand_custom.R) has three distinct
# validation guards not exercised by test-inference-rand-custom.R (which only covers the source-string
# arity check and the bare-externalptr-missing-signature error):
#   1. An unsupported input type fails with its class and length.
#   2. A plain R function (not a source string, not an externalptr) with the wrong number of arguments
#      -- reuses the same "must accept 2 arguments... got N." message as the externalptr arity check,
#      but a genuinely different code branch (the function-arity check at the end of install_stat_cpp(),
#      never reached by the existing source-string-only arity test).
#   3. An RcppXPtrUtils::cppXPtr() pointer that DOES carry a recorded signature (so it passes the
#      "bare externalptr" check already covered elsewhere) but has the wrong arity (1 argument instead
#      of 2 or 3) -- confirmed reachable via a zero-hit grep for both the "not a" message and this
#      specific well-formed-but-wrong-arity externalptr scenario.

make_rand_custom_design = function(n = 20, seed = 1) {
	set.seed(seed)
	des = DesignFixedBernoulli$new(n = n, response_type = "continuous", verbose = FALSE)
	des$add_all_subjects_to_experiment(data.frame(x = sin(seq_len(n))))
	des$overwrite_all_subject_assignments(rep(c(0, 1), each = n / 2))
	des$add_all_subject_responses(c(seq_len(n / 2), seq_len(n / 2) + 2))
	des
}

test_that("a value that is neither a source string, a function, nor an externalptr is rejected with the documented message", {
	des <- make_rand_custom_design()
	expect_error(
		InferenceRandCustom$new(des, custom_randomization_statistic_cpp = 42),
		"Received class numeric of length 1.", fixed = TRUE
	)
	expect_error(
		InferenceRandCustom$new(des, custom_randomization_statistic_cpp = list(1, 2)),
		"Received class list of length 2.", fixed = TRUE
	)
})

test_that("a plain R function (not a source string) with the wrong arity is rejected via the function-arity branch, not the source-string one", {
	des <- make_rand_custom_design()
	expect_error(
		InferenceRandCustom$new(des, custom_randomization_statistic_cpp = function(y) sum(y)),
		"custom_randomization_statistic_cpp must accept 2 arguments \\(y, w\\) or 3 arguments \\(y, w, dead\\); got 1\\."
	)
	expect_error(
		InferenceRandCustom$new(des, custom_randomization_statistic_cpp = function(y, w, dead, extra) sum(y)),
		"got 4\\."
	)
})

test_that("a well-formed externalptr (carries a recorded signature) with the wrong arity is rejected via the externalptr-arity branch", {
	des <- make_rand_custom_design()
	xptr_one_arg <- RcppXPtrUtils::cppXPtr(
		"double f_one_arg(const Eigen::VectorXd& y) { return y.sum(); }",
		depends = "RcppEigen"
	)
	expect_error(
		InferenceRandCustom$new(des, custom_randomization_statistic_cpp = xptr_one_arg),
		"custom_randomization_statistic_cpp must accept 2 arguments \\(y, w\\) or 3 arguments \\(y, w, dead\\); got 1\\."
	)
})

test_that("custom-statistic source lines are joined before compilation and stored for workers", {
	des <- make_rand_custom_design()
	seen <- character()
	local_mocked_bindings(cached_cpp_compile = function(code) {
		seen <<- c(seen, code)
		function(y, w) mean(y[w == 1]) - mean(y[w == 0])
	}, .package = "EDI")
	lines <- c("double stat(NumericVector y, IntegerVector w) {", "  return 1;", "}")
	source <- paste(lines, collapse = "\n")
	a <- InferenceRandCustom$new(des, custom_randomization_statistic_cpp = lines)
	b <- InferenceRandCustom$new(des, custom_randomization_statistic_cpp = source)
	expect_identical(seen, rep(source, 2L))
	expect_identical(a$.__enclos_env__$private$compiled_cpp_stat_src, source)
	perms <- list(w_mat = replicate(25L, sample(des$get_w())))
	expect_identical(edi_result_strip(a$compute_pval(procedure = edi_randomization(r = 25L, permutations = perms), control = edi_control(show_progress = FALSE))),
		edi_result_strip(b$compute_pval(procedure = edi_randomization(r = 25L, permutations = perms), control = edi_control(show_progress = FALSE))))
	expect_error(InferenceRandCustom$new(des, custom_randomization_statistic_cpp = character()), "nonempty")
	expect_error(InferenceRandCustom$new(des, custom_randomization_statistic_cpp = c(lines, NA_character_)), "without NA")
})
