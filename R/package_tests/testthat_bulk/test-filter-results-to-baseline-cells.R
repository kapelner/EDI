# v1.0.5 release cut, step 4 (DECISION-v1.0.5-TODO-206): filter_results_to_baseline_cells.R keeps only result rows whose
# (response type, inference label, design) the baseline tables cover. Base R + data.table, no EDI.

find_baseline_cell_filter = function() {
	for (d in c(getwd(), dirname(getwd()), dirname(dirname(getwd())))) {
		top = tryCatch(suppressWarnings(system2("git", c("-C", shQuote(d), "rev-parse", "--show-toplevel"), stdout = TRUE, stderr = FALSE)), error = function(e) character())
		f = if (length(top)) file.path(top[1], "R", "package_tests", "filter_results_to_baseline_cells.R") else ""
		if (nzchar(f) && file.exists(f)) return(f)
	}
	testthat::skip("filter_results_to_baseline_cells.R not found")
}

testthat::test_that("rows on designs or labels the baseline tables lack are dropped", {
	env = new.env()
	suppressPackageStartupMessages(library(data.table))
	sys.source(find_baseline_cell_filter(), envir = env)
	size = data.table::data.table(inference_class = "InferenceOrdinalPairedSignTest", design = "FixedBinaryMatch", response_type = "ordinal")
	mse = data.table::data.table(inference_class = "InferenceAllSimpleAverageDiff", design = c("Bernoulli", "FixediBCRD"), response_type = "ordinal")
	cells = env$baseline_cells_from_tables(list(size, mse, size))
	testthat::expect_identical(nrow(cells), 3L)
	rows = data.table::data.table(
		response_type = c("ordinal", "ordinal", "ordinal", "ordinal", "count"),
		inference_class = c("InferenceOrdinalPairedSignTest", "InferenceOrdinalPairedSignTest", "InferenceAllSimpleAverageDiff", "InferenceNew", "InferenceAllSimpleAverageDiff"),
		design = c("FixedBinaryMatch", "Bernoulli", "FixediBCRD", "Bernoulli", "Bernoulli"),
		result_1 = as.character(1:5))
	kept = env$filter_rows_to_baseline_cells(rows, cells)
	testthat::expect_setequal(kept$result_1, c("1", "3"))
	testthat::expect_identical(names(kept), names(rows))
})
