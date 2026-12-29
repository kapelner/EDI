# Untested-code audit, 2026-12-29: covers R/EDI/R/simulations_framework.R:1213-1217 (run; region
# unt-38a9abeffa65).
# Reference: The documented contract in run() (simulations_framework.R:1205-1229): with num_cores > 1
# under an outer budget > 1, the nested budget is 1 while the run executes (through
# num_cores_override when the mirai pool is kept, through set_num_cores(1L) otherwise), and the outer
# budget is restored on exit. Results must equal the num_cores = 1 run (vignette('reproducibility');
# serial seeding is seed + rep, simulations_framework.R:2217). The tolerance of 1e-12 allows only
# floating-point noise, because both runs take the same serial path.
# Verified on commit 7a9736e7064e under pkgload::load_all(compile = FALSE): passed; executed 4 of 4
# target lines (5.9 s).

library(testthat)
library(EDI)

test_that("SimulationFramework forces the nested core budget to 1 under an outer parallel budget and restores it", {
		skip_on_os("windows")
		env = EDI:::edi_env
		orig_check = EDI:::check_package_installed
		make_sim = function(cores) {
			SimulationFramework$new(
				response_type = "continuous",
				design_classes_and_params = list(DesignFixedBernoulli),
				inference_classes_and_params = list(InferenceAllSimpleAverageDiff),
				inference_procedures = "wald", quantities = c("estimate", "pval"),
				n = 20L, Nrep_W = 3L, Nrep_Y_w = 1L, seed = 321,
				num_cores = cores,
				results_filename = tempfile(fileext = ".csv"), verbose = FALSE,
				continue_from_last_result_row = FALSE
			)
		}
		sim_values = function(sim) {
			res = as.data.frame(SimulationFrameworkReport$new(sim)$get_results())
			res = res[order(res$rep, res$quantity), , drop = FALSE]
			res$value
		}
		# Save the global parallel state and put it back whatever happens.
		saved = list(
			global_fork_cluster = env$global_fork_cluster,
			global_mirai_num_cores = env$global_mirai_num_cores,
			num_cores_override = env$num_cores_override,
			mirai_has_been_used = env$mirai_has_been_used
		)
		on.exit(for (nm in names(saved)) assign(nm, saved[[nm]], envir = env), add = TRUE)
		set_state = function(fork_cl, mirai_cores) {
			assign("global_fork_cluster", fork_cl, envir = env)
			assign("global_mirai_num_cores", mirai_cores, envir = env)
			assign("num_cores_override", NULL, envir = env)
		}

		# Baseline: num_cores = 1 in a serial session (the branch is not entered).
		set_state(NULL, NULL)
		baseline_sim = make_sim(1L)
		baseline_sim$run()
		baseline = sim_values(baseline_sim)
		expect_length(baseline, 6L)
		expect_true(all(is.finite(baseline)))

		# Runs num_cores = 2 under an outer budget of 2. No worker processes start:
		# mirai_has_been_used = TRUE rules out the fork path and the mocked
		# check_package_installed('mirai') = FALSE sends the run to the serial fallback.
		run_under_outer_budget = function(fork_cl, mirai_cores) {
			set_state(fork_cl, mirai_cores)
			assign("mirai_has_been_used", TRUE, envir = env)
			calls = list()
			seen = integer()
			local_mocked_bindings(
				set_num_cores = function(num_cores, force_mirai = FALSE) {
					calls[[length(calls) + 1L]] <<- list(num_cores = as.integer(num_cores), force_mirai = force_mirai)
					assign("global_fork_cluster", if (num_cores > 1L) vector("list", as.integer(num_cores)) else NULL, envir = env)
					invisible(NULL)
				},
				check_package_installed = function(package_name) {
					if (identical(package_name, "mirai")) {
						seen <<- c(seen, as.integer(EDI:::get_num_cores()))
						return(FALSE)
					}
					orig_check(package_name)
				},
				.package = "EDI"
			)
			sim = make_sim(2L)
			sim$run()
			list(values = sim_values(sim), calls = calls, seen = seen,
				cores_after = EDI:::get_num_cores(), override_after = env$num_cores_override)
		}

		# (a) Outer budget from a 2-worker fork cluster, no mirai pool: run() calls
		# set_num_cores(1L) on entry and set_num_cores(2L, force_mirai = FALSE) on exit.
		fork_case = run_under_outer_budget(vector("list", 2L), NULL)
		expect_identical(fork_case$seen[[1L]], 1L)
		expect_identical(fork_case$calls, list(
			list(num_cores = 1L, force_mirai = FALSE),
			list(num_cores = 2L, force_mirai = FALSE)
		))
		expect_identical(fork_case$cores_after, 2L)
		expect_null(fork_case$override_after)
		expect_equal(fork_case$values, baseline, tolerance = 1e-12)

		# (b) Outer budget from a 2-daemon mirai pool that the run may keep: the budget
		# is capped through num_cores_override = 1 and set_num_cores() is never called.
		mirai_case = run_under_outer_budget(NULL, 2L)
		expect_identical(mirai_case$seen[[1L]], 1L)
		expect_length(mirai_case$calls, 0L)
		expect_identical(mirai_case$cores_after, 2L)
		expect_null(mirai_case$override_after)
		expect_equal(mirai_case$values, baseline, tolerance = 1e-12)
})
