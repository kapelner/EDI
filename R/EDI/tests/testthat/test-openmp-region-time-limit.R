# v1.1.0-TODO-275: an R time limit that expires while a kernel is inside an OpenMP region must not abort R.
# Before 2026-11-29, edi_check_time_budget() / edi_check_R_user_interrupt() in _helper_functions_core.h skipped
# only nonzero thread ids, so the master thread polled R inside the region; the expired setTimeLimit() deadline
# became an Rcpp exception there and GCC's region wrapper called std::terminate (gdb: __cxa_call_terminate under
# GOMP_parallel in compute_coxph_rand_bootstrap_cpp), at num_cores 1 and 4 alike. The guard is now
# omp_get_level() > 0. The repro runs in a child R process so a regression fails this test instead of
# killing the test runner.

test_that("an expired time limit inside the parallel Cox bootstrap kernel does not abort R", {
	skip_on_cran()
	rscript = file.path(R.home("bin"), "Rscript")
	skip_if_not(file.exists(rscript) || file.exists(paste0(rscript, ".exe")), "Rscript not found")

	child = tempfile(fileext = ".R")
	on.exit(unlink(child), add = TRUE)
	writeLines(c(
		sprintf(".libPaths(%s)", paste(deparse(.libPaths()), collapse = "")),
		"suppressMessages(library(EDI))",
		"set.seed(1); n = 3000L; B = 600L",
		"y = rexp(n); dead = rbinom(n, 1, 0.7)",
		"i_mat = matrix(sample.int(n, n * B, replace = TRUE), n, B)",
		"w_mat = matrix(rbinom(n * B, 1, 0.5), n, B)",
		"for (nc in c(1L, 2L)) {",
		"  r = tryCatch({ setTimeLimit(elapsed = 0.05, transient = TRUE)",
		"                 EDI:::compute_coxph_rand_bootstrap_cpp(y, dead, i_mat, w_mat, 0, nc) },",
		"               error = function(e) 'caught')",
		"  setTimeLimit()",
		"  stopifnot(identical(r, 'caught') || (is.numeric(r) && length(r) == B))",
		"}",
		"cat('SURVIVED\\n')"
	), child)

	out = suppressWarnings(system2(rscript, c("--vanilla", shQuote(child)), stdout = TRUE, stderr = TRUE))
	status = attr(out, "status")
	expect_true(is.null(status) || identical(as.integer(status), 0L), info = paste(out, collapse = "\n"))
	expect_true(any(grepl("SURVIVED", out, fixed = TRUE)), info = paste(out, collapse = "\n"))
})
