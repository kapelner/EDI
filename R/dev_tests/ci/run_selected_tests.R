# Runs against an already loaded package; never loads or compiles source.
run_selected_tests = function(root, shard_file, tier, timing_file) {
	shard = jsonlite::fromJSON(shard_file)
	dir.create(dirname(timing_file), recursive = TRUE, showWarnings = FALSE)
	timings = data.frame(test_file = character(), runtime_tier = character(),
		elapsed_seconds = numeric(), status = character())
	failed = FALSE
	# One line per test file with a failed expectation or an error. timings.csv keeps "complete" for a
	# file whose tests ran to the end even when one failed (test_suite_health.py and refresh_manifest.py
	# read it that way), so callers that need the failing files (the compiled-code audit's benchmark
	# check, .github/scripts/compiled_code_verify.py) read this file instead.
	failed_file = file.path(dirname(timing_file), "failed_files.txt")
	writeLines(character(), failed_file)
	for (file in shard$test_files) {
		cat(sprintf("\n[%s] %s\n", tier, file))
		# Record an in-progress row before execution so a timeout identifies its culprit.
		row = data.frame(test_file = file, runtime_tier = tier, elapsed_seconds = NA_real_, status = "running")
		write.csv(rbind(timings, row), timing_file, row.names = FALSE)
		start = proc.time()[["elapsed"]]
		stem = sub("\\.R$", "", sub("^test-", "", basename(file)))
		pattern = paste0("^", gsub(".", "\\.", stem, fixed = TRUE), "$")
		tryCatch({
			results = testthat::test_dir(file.path(root, dirname(file)), filter = pattern,
				reporter = Sys.getenv("EDI_BULK_TESTS_REPORTER", "summary"), stop_on_failure = FALSE)
			df = as.data.frame(results)
			if (!nrow(df)) stop("Selected file produced no tests: ", file)
			file_failed = any(df$failed > 0 | df$error, na.rm = TRUE)
			if (file_failed) cat(file, "\n", sep = "", file = failed_file, append = TRUE)
			failed = failed || file_failed
			row$status = "complete"
		}, error = function(e) {
			message(conditionMessage(e))
			cat(file, "\n", sep = "", file = failed_file, append = TRUE)
			failed <<- TRUE
			row$status <<- "error"
		})
		row$elapsed_seconds = proc.time()[["elapsed"]] - start
		# A num_cores > 1 call with no cluster set up forks one and caches it for the
		# session (edi_env$global_fork_cluster). Every file in a shard shares one R
		# process, so a leaked pool outlives its test: under covr each fork is a copy
		# of a ~3 GB parent, and coverage shard 3 (run 42595736082) was OOM-killed
		# when the next file grew the parent. Stop any leftover workers between files.
		try(EDI::unset_num_cores(), silent = TRUE)
		timings = rbind(timings, row)
		write.csv(timings, timing_file, row.names = FALSE)
	}
	if (failed) {
		if (tier == "correctness") stop("Shard contained test failures or errors; see test output above.")
		warning("Coverage shard contained test failures or errors; correctness is gated separately.")
	}
	invisible(timings)
}
