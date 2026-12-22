# Untested-code audit, 2026-12-22: covers R/EDI/R/globals.R:1040-1040 (unset_num_cores; region
# unt-5bf969fdeb3e).
# Reference: The documented contract of unset_num_cores() (globals.R:1019-1023): it stops any global
# mirai cluster (daemons(0)), resets the core count to serial and returns invisible NULL. The
# tryCatch also means a teardown error must not stop the state from being cleared.
# Verified on commit 95196c7b25d0 under pkgload::load_all(compile = FALSE): passed; executed 1 of 1
# target lines (5.7 s).

library(testthat)
library(EDI)

test_that("unset_num_cores stops a recorded mirai pool with daemons(0) and clears the pool state even when daemons() errors", {
	env <- EDI:::edi_env
	saved <- list(cores = env$global_mirai_num_cores, target = env$mirai_pool_target, cl = env$global_fork_cluster)
	on.exit({
		assign("global_mirai_num_cores", saved$cores, envir = env)
		assign("mirai_pool_target", saved$target, envir = env)
		assign("global_fork_cluster", saved$cl, envir = env)
	}, add = TRUE)

	# No real daemon is started: mirai::daemons is replaced in mirai's namespace, as in
	# test-mirai-window-submission-order-limit-and-daemon-death-reference.R.
	calls <- list()
	local_mocked_bindings(
		daemons = function(n, ...) {
			calls[[length(calls) + 1L]] <<- if (missing(n)) NULL else n
			invisible(NULL)
		},
		.package = "mirai"
	)
	assign("global_fork_cluster", NULL, envir = env)
	assign("global_mirai_num_cores", 3L, envir = env)
	assign("mirai_pool_target", 3L, envir = env)

	expect_null(unset_num_cores())
	# Documented teardown: daemons(0) exactly once, pool state cleared, threads back to serial.
	expect_identical(length(calls), 1L)
	expect_equal(calls[[1L]], 0)
	expect_null(env$global_mirai_num_cores)
	expect_null(env$mirai_pool_target)
	expect_identical(env$last_set_threads, 1L)

	# An error from daemons() is swallowed and the pool state is still cleared.
	local_mocked_bindings(
		daemons = function(n, ...) stop("simulated daemon teardown failure"),
		.package = "mirai"
	)
	assign("global_mirai_num_cores", 2L, envir = env)
	assign("mirai_pool_target", 2L, envir = env)
	expect_null(unset_num_cores())
	expect_null(env$global_mirai_num_cores)
	expect_null(env$mirai_pool_target)
	expect_identical(env$last_set_threads, 1L)
})
