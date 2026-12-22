# Untested-code audit, 2026-12-22: covers R/EDI/R/local_machine_tuning.R:442-443
# (tune_EDI_for_this_machine; region unt-01ddc0482650).
# Reference: A plain-R running-mean substitution, matching the documented skipped-cell semantics
# (local_machine_tuning_axes.R:861-862: 'the caller's bar driver substitutes its running mean'). An
# NA time becomes the mean of the earlier cells' times, or 0 for the first cell.
# Verified on commit 95196c7b25d0 under pkgload::load_all(compile = FALSE): passed; executed 2 of 2
# target lines (5.4 s).

library(testthat)
library(EDI)

test_that("tune_EDI_for_this_machine() progress driver replaces a skipped cell's NA time with the running mean of earlier cells (0 if none)", {
		ns <- asNamespace("EDI")
		with_stub <- function(name, fn, code) {
			orig <- get(name, envir = ns)
			locked <- bindingIsLocked(name, ns)
			if (locked) unlockBinding(name, ns)
			assign(name, fn, envir = ns)
			on.exit({
				if (bindingIsLocked(name, ns)) unlockBinding(name, ns)
				assign(name, orig, envir = ns)
				if (locked) lockBinding(name, ns)
			}, add = TRUE)
			force(code)
		}

		# Per-cell times the stubbed engine reports; NA = a skipped cell.
		reported <- c(NA_real_, 3, NA_real_, 5)
		n_grid <- c(20L, 40L, 60L, 80L)   # 1 family x 4 n = 4 cells

		bar_calls <- list()
		bar_stub <- function(n_done, n_total, elapsed_secs_so_far, label = "Classes") {
			bar_calls[[length(bar_calls) + 1L]] <<- list(n_done = n_done, n_total = n_total, elapsed = elapsed_secs_so_far)
			""
		}
		families_stub <- function() data.frame(class = "InferenceCountPoisson", response_type = "count", stringsAsFactors = FALSE)
		cold_stub <- function(n_grid, reps, families = NULL, on_cell_done = NULL, ...) {
			for (s in reported) on_cell_done(s)
			list()
		}

		res <- NULL
		with_stub("run_all_inference_progress_bar_line", bar_stub,
			with_stub("edi_tuning_cold_start_families", families_stub,
				with_stub("edi_tuning_tune_cold_start", cold_stub, {
					invisible(capture.output(
						res <- tune_EDI_for_this_machine(effort = "quick", axes = "cold_start",
							families = "InferenceCountPoisson", n_grid = n_grid, reps = 1L,
							quiet = FALSE, dry_run = TRUE, force = TRUE)
					))
				})))

		# Plain-R reference: an NA cell takes the mean of the cells before it, or 0 if none.
		ref <- numeric(length(reported))
		for (i in seq_along(reported)) {
			s <- reported[i]
			if (is.na(s)) s <- if (i > 1L) mean(ref[seq_len(i - 1L)]) else 0
			ref[i] <- s
		}
		expect_equal(ref, c(0, 3, 1.5, 5))

		expect_equal(res$n_cells, 4L)
		# One initial bar render (0 done) plus one per cell.
		expect_length(bar_calls, 5L)
		expect_equal(vapply(bar_calls, function(b) as.integer(b$n_done), integer(1)), 0:4)
		expect_true(all(vapply(bar_calls, function(b) as.integer(b$n_total), integer(1)) == 4L))
		# Exact arithmetic on small doubles: tolerance 1e-12.
		expect_equal(bar_calls[[5]]$elapsed, ref, tolerance = 1e-12)
		expect_equal(bar_calls[[2]]$elapsed[1], 0, tolerance = 1e-12)
		expect_equal(bar_calls[[4]]$elapsed[3], 1.5, tolerance = 1e-12)
		expect_false(anyNA(bar_calls[[5]]$elapsed))
})
