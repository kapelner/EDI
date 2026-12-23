library(testthat)
library(EDI)

# v1.0.7-TODO-130: (1) at 1 core, max_secs_per_class used an in-process setTimeLimit() that per-draw
# tryCatch()es swallowed (a 69 s ZINB was reported ok at a 2 s limit). Every task now runs in a forked
# child that is killed by PID, also at 1 core. (2) After set_num_cores(2), forked suite workers
# inherited the socket cluster; using it from a child broke the parent's workers. Children now forget
# the inherited handles and run serially.

skip_on_os("windows")
skip_on_cran()

test_that("max_secs_per_class at 1 core returns a timeout row instead of running on", {
	set.seed(1)
	n <- 150
	des <- DesignFixedBernoulli$new(n = n, response_type = "count", verbose = FALSE)
	des$add_all_subjects_to_experiment(data.frame(x1 = stats::rnorm(n), x2 = stats::rnorm(n)))
	des$assign_w_to_all_subjects()
	des$add_all_subject_responses(stats::rnbinom(n, mu = 2, size = 1) * stats::rbinom(n, 1, 0.7))
	suite <- InferenceSuite$new(des)
	# the refit statistic (a ZINB refit per draw) is what makes this task slow; the default score statistic
	# (DECISION-v1.1.0-TODO-300w (c)) finishes inside the limit
	t0 <- proc.time()[["elapsed"]]
	invisible(utils::capture.output(res <- suppressWarnings(suppressMessages(suite$run_all_inference(
		classes = "InferenceCountZeroInflatedNegBin", procedures = list(rand = edi_randomization(r = 1999L, statistic = "estimate")),
		quantities = c("estimate", "se", "pval"), max_secs_per_class = 2, num_cores = 1L, screen = TRUE)))))
	expect_lt(proc.time()[["elapsed"]] - t0, 30)
	expect_identical(suite$get_results(wide = TRUE)$status, "timeout")
})

test_that("after set_num_cores(2) suite workers give the 1-core p-values and the parent still works", {
	set.seed(1)
	n <- 60
	des <- DesignFixedBernoulli$new(n = n, response_type = "continuous", verbose = FALSE)
	des$add_all_subjects_to_experiment(data.frame(x1 = stats::rnorm(n)))
	des$assign_w_to_all_subjects()
	des$add_all_subject_responses(stats::rnorm(n))
	run <- function(nc) {
		set.seed(7)
		s <- InferenceSuite$new(des)
		invisible(utils::capture.output(r <- suppressMessages(s$run_all_inference(
			classes = c("InferenceContinOLS", "InferenceAllSimpleAverageDiff"), procedures = "rand", quantities = c("estimate", "se", "pval"), r = 199,
			num_cores = nc, screen = TRUE))))
		w <- s$get_results(wide = TRUE)
		w[order(w$inference_class), c("inference_class", "status", "pval")]
	}
	one <- run(1L)
	on.exit(unset_num_cores(), add = TRUE)
	set_num_cores(2)
	two <- run(2L)
	expect_identical(two$status, rep("ok", 2L))
	expect_equal(two$pval, one$pval)
	set.seed(3)
	expect_true(is.finite(InferenceContinOLS$new(des)$compute_pval(procedure = edi_randomization(r = 99), control = edi_control(show_progress = FALSE))))
})
