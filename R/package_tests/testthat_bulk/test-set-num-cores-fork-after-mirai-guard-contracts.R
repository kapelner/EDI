# Untested-code audit, 2026-12-22: covers R/EDI/R/globals.R:1007-1009 (set_num_cores; region
# unt-6dff4778b98c).
# Reference: The documented error contract of set_num_cores(): with mirai already used and fork
# parallelism requested, it stops with the 'Cannot switch from mirai-backed parallelism to fork-based
# parallelism' message and registers no cluster.
# Verified on commit 95196c7b25d0 under pkgload::load_all(compile = FALSE): passed; executed 3 of 3
# target lines (5.4 s).

library(testthat)
library(EDI)

test_that("set_num_cores() refuses to switch to fork-based parallelism after mirai has been used in the session", {
		# The guard is on the Unix fork branch (globals.R:1005-1011); CI runs Linux.
		expect_identical(.Platform$OS.type, "unix")
		edi_env <- EDI:::edi_env
		old_flag <- edi_env$mirai_has_been_used
		on.exit({
			unset_num_cores()
			edi_env$mirai_has_been_used <- old_flag
		}, add = TRUE)
		unset_num_cores()

		edi_env$mirai_has_been_used <- TRUE
		expect_error(
			set_num_cores(2L),
			"Cannot switch from mirai-backed parallelism to fork-based parallelism in the same R session. Restart R or keep using force_mirai = TRUE.",
			fixed = TRUE
		)
		# The guard fires before any cluster is created or registered.
		expect_null(edi_env$global_fork_cluster)
		expect_null(edi_env$global_mirai_num_cores)
		# The flag itself is left as it was (the guard only reads it).
		expect_true(isTRUE(edi_env$mirai_has_been_used))
})
