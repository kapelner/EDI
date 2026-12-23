library(testthat)
library(EDI)

# SimulationFramework's procedure-request helpers (simulations_framework.R; v1.1.0-TODO-299 replaced the
# 1.0.x inference-type -> method-name dispatch with procedure specs run through compute_pval() / compute_ci()):
#   .has_inf_type() / .any_inf_type() -- membership checks against the requested procedure keys.
#   sim_request_spec() -- the spec a request runs on one object: the request's own spec, else the suite
#      sentinel's for the class ("wald" is the class's own asymptotic test where its registry says so),
#      with B_boot / r_rand / pval_epsilon filling a count the spec leaves "auto".
#   sim_request_control() -- na.rm = TRUE where the 1.0.x simulation passed it, no progress bars.
#   sim_request_supported() -- the family's capability for the quantity (plus the 1.0.x class fallbacks and
#      the randomization-CI response-type rule).
# All reachable on a cheaply-constructed SimulationFramework instance and a real Inference object,
# without ever calling $run().

sim_fixture <- function() {
	SimulationFramework$new(
		response_type = "continuous", design_classes_and_params = list(DesignFixedBernoulli),
		inference_classes_and_params = list(InferenceAllSimpleAverageDiff),
		inference_procedures = list(wald = edi_wald()), quantities = c("estimate", "pval", "ci"),
		n = 20L, p = 1L, Nrep_W = 1L, Nrep_Y_w = 1L, betaT = 0,
		results_filename = tempfile(fileext = ".csv"), continue_from_last_result_row = FALSE,
		verbose = FALSE, turn_off_asserts_for_speed = FALSE)
}

inf_fixture <- function(n = 20L, seed = 1L) {
	set.seed(seed)
	des <- DesignFixedBernoulli$new(n = n, response_type = "continuous", seed = seed, verbose = FALSE)
	des$add_all_subjects_to_experiment(data.frame(x = rnorm(n)))
	des$assign_w_to_all_subjects()
	des$add_all_subject_responses(rnorm(n))
	InferenceAllSimpleAverageDiff$new(des)
}

test_that(".has_inf_type()/.any_inf_type() check membership against the requested procedure keys", {
	priv <- sim_fixture()$.__enclos_env__$private
	expect_identical(priv$inf_types, c("estimate", "wald_ci", "wald_pval"))  # the estimate call has its own key
	expect_true(priv$.has_inf_type("wald_ci"))
	expect_false(priv$.has_inf_type("bootstrap_ci"))
	expect_true(priv$.any_inf_type(c("bootstrap_ci", "wald_ci")))
	expect_false(priv$.any_inf_type(c("bootstrap_ci", "rand_ci")))
})

test_that("sim_request_spec() builds the sentinel spec of a default id and fills the counts the spec leaves auto", {
	reqs <- EDI:::sim_parse_inference_procedures(NULL)
	inf <- inf_fixture()
	spec <- function(key) EDI:::sim_request_spec(reqs[[key]], inf, 31L, 41L, 0.03)
	expect_identical(spec("wald_pval")$family, "wald")
	expect_identical(spec("exact_ci")$family, "exact")
	expect_identical(spec("bootstrap_ci")$args$B, 31L)
	expect_identical(spec("rand_pval")$args$r, 41L)
	expect_identical(spec("rand_pval")$args$pval_epsilon, "auto")   # only the CI's search takes it
	expect_identical(spec("rand_ci")$args$pval_epsilon, 0.03)
	# A user spec keeps its own tuning; only "auto" counts are filled.
	own <- EDI:::sim_parse_inference_procedures(list(b = edi_bootstrap(B = 7L, type = "percentile")), "ci")
	expect_identical(EDI:::sim_request_spec(own$b_ci, inf, 31L, 41L, 0.03)$args$B, 7L)
})

test_that("sim_request_control() passes na.rm = TRUE to the bootstrap and the randomization p-value only", {
	reqs <- EDI:::sim_parse_inference_procedures(NULL)
	inf <- inf_fixture(seed = 2L)
	ctl <- function(key) EDI:::sim_request_control(reqs[[key]], EDI:::sim_request_spec(reqs[[key]], inf, 31L, 41L, 0.03))
	expect_true(isTRUE(ctl("bootstrap_ci")$na.rm))
	expect_true(isTRUE(ctl("rand_pval")$na.rm))
	expect_identical(ctl("rand_ci")$na.rm, "auto")
	expect_identical(ctl("wald_pval")$na.rm, "auto")
	expect_false(ctl("wald_pval")$show_progress)
})

test_that("sim_request_supported() reads the class's capability for the quantity", {
	reqs <- EDI:::sim_parse_inference_procedures(NULL)
	inf <- inf_fixture(seed = 3L)
	ok <- function(key, rt = "continuous") EDI:::sim_request_supported(reqs[[key]], EDI:::sim_request_spec(reqs[[key]], inf, 31L, 41L, 0.03), inf, rt)
	expect_true(ok("wald_pval"))
	expect_true(ok("bootstrap_ci"))
	expect_false(ok("exact_pval"))
	expect_true(ok("rand_ci"))
	expect_false(ok("rand_ci", "survival"))
})
