# Untested-code audit, 2026-12-02: covers R/EDI/R/globals.R:975-979 (unset_num_cores; region
# unt-b1180b80dcf6).
# Reference: The documented contract of unset_num_cores(): it stops any global mirai cluster recorded
# in the package environment, returns to serial execution (get_num_cores() == 1) and returns
# invisible NULL.
# Verified on commit 5cf7c37ab791 under pkgload::load_all(compile = FALSE): passed; executed 3 of 4
# target lines (4.9 s).

library(testthat)
library(EDI)

test_that("unset_num_cores clears the mirai core count and pool target and returns to serial execution", {
		env = EDI:::edi_env
		calls = character()
		# check_package_installed is mocked to FALSE so the teardown never calls
		# mirai::daemons(); no daemons are started or stopped by this test.
		testthat::local_mocked_bindings(
			check_package_installed = function(package_name) {
				calls <<- c(calls, package_name)
				FALSE
			},
			.package = "EDI"
		)
		# The state set_num_cores(3, force_mirai = TRUE) leaves behind (globals.R:919).
		assign("global_mirai_num_cores", 3L, envir = env)
		assign("mirai_pool_target", 3L, envir = env)
		expect_identical(EDI:::get_global_mirai_cores(), 3L)
		out = unset_num_cores()
		# Documented return: invisible NULL.
		expect_null(out)
		# The mirai branch consulted the mirai installation check.
		expect_true("mirai" %in% calls)
		# Documented effect: the mirai cluster state is gone and execution is serial.
		expect_null(env$global_mirai_num_cores)
		expect_null(env$mirai_pool_target)
		expect_null(EDI:::get_global_mirai_cores())
		expect_identical(EDI:::get_num_cores(), 1L)
})
