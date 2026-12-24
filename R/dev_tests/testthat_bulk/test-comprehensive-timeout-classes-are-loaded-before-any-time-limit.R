library(testthat)

# v1.0.7-TODO-183: "object '.staticInstance' not found" rows of the release-cut run.
# See the header of comprehensive_timeout_classes.R for the mechanism.

run_r_lines = function(lines){
	script = tempfile(fileext = ".R")
	on.exit(unlink(script))
	writeLines(c(
		sprintf(".libPaths(%s)", paste(deparse(.libPaths()), collapse = "")),
		"timed_out = function() tryCatch(",
		"\tR.utils::withTimeout(while (TRUE) sqrt(2), cpu = Inf, elapsed = 0.05, onTimeout = 'error'),",
		"\terror = function(e) paste0(class(e)[1L], ': ', conditionMessage(e)))",
		lines
	), script)
	suppressWarnings(system2(file.path(R.home("bin"), "Rscript"), shQuote(script), stdout = TRUE, stderr = FALSE))
}
helper_path = normalizePath(test_path("..", "comprehensive_timeout_classes.R"))

test_that("a class environment left empty by an interrupted load turns timeouts into the .staticInstance error", {
	skip_if_not_installed("R.utils")
	out = run_r_lines(c(
		"e = attr(R.utils::TimeoutException, '.env')",
		"rm(list = ls(e, all.names = TRUE), envir = e)",
		"cat('RESULT', timed_out(), '\\n')",
		"cat('RESULT', R.utils::withTimeout(1 + 1, cpu = Inf, elapsed = 5), '\\n')",
		sprintf("source(%s)", deparse(helper_path)),
		"cat('RESULT', tryCatch(preload_timeout_classes(), error = conditionMessage), '\\n')"
	))
	out = grep("^RESULT", out, value = TRUE)
	expect_length(out, 3L)
	expect_match(out[1L], "object '.staticInstance' not found", fixed = TRUE)
	expect_match(out[2L], "RESULT 2", fixed = TRUE)
	expect_match(out[3L], "R.utils class TimeoutException is only partly loaded", fixed = TRUE)
})

test_that("preloading leaves every timeout class complete, and a timeout is reported as a timeout", {
	skip_if_not_installed("R.utils")
	out = run_r_lines(c(
		sprintf("source(%s)", deparse(helper_path)),
		"loaded = preload_timeout_classes()",
		"cat('RESULT', all(c('Exception', 'Object', 'TimeoutException', 'Arguments') %in% loaded), '\\n')",
		"static = get('.staticInstance', envir = attr(R.utils::TimeoutException, '.env'))",
		"cat('RESULT', inherits(static, 'TimeoutException'), '\\n')",
		"cat('RESULT', timed_out(), '\\n')"
	))
	out = grep("^RESULT", out, value = TRUE)
	expect_length(out, 3L)
	expect_match(out[1L], "TRUE", fixed = TRUE)
	expect_match(out[2L], "TRUE", fixed = TRUE)
	expect_match(out[3L], "TimeoutException: reached elapsed time limit", fixed = TRUE)
})

test_that("the runner preloads the timeout classes before its first withTimeout() call", {
	runner = readLines(test_path("..", "comprehensive_tests.R"), warn = FALSE)
	preload = grep("^preload_timeout_classes\\(\\)", runner)
	with_timeout = grep("^[^#]*R\\.utils::withTimeout\\(", runner)
	expect_length(preload, 1L)
	expect_gt(length(with_timeout), 0L)
	expect_lt(preload, min(with_timeout))
})
