library(testthat)
library(EDI)

# TODO-9 (inference_suite_plan.md, tracked elsewhere as "inference_suite_
# inspect.md" -- same plan, stale name): full grid, unlocked 2026-08-23 once
# fix_inference_hierarchy.md's Phase 1D (Base Deletion etc.) closed, so a
# class's likelihood_tier/optional-method columns are now stable. Covers the
# full DESIGN-CLASS axis (BCRD, blocking, KK, greedy, D-optimal; continuous/
# incidence only, since exercising every response type against every design
# class is combinatorially unnecessary once both axes are independently
# covered) x the full RESPONSE-TYPE axis (all six response types, each x
# {iid iBCRD, KK14 matched pair}). Structural assertions
# (`expect_valid_run_all_inference_report()`: schema shape, design_family
# labeling, return-object shape) apply everywhere;
# `expect_canonical_class_ok()` layers a tighter, class-specific check (a
# named canonical class for that response type reports status == "ok" with a
# finite estimate, not just "some row is ok") on the iid block of each of the
# four newly-added response types.

expect_valid_run_all_inference_report = function(des_obj, expected_design_family, alpha = 0.05, basic_bootstrap = FALSE) {
	suite = InferenceSuite$new(des_obj)
	out = capture.output({
		res <- suite$run_all_inference(quantities = c("estimate", "se", "pval"), screen = TRUE, html = FALSE, alpha = alpha, plots = FALSE, basic_bootstrap = basic_bootstrap)
	})

	expect_s3_class(res, "EDIInferenceSuiteResults")
	expect_true(is.list(res))
	expect_identical(
		names(res),
		c("results", "compute_conf_intervals", "design", "alpha", "resample_counts",
		  "unavailable_due_to_missing_packages", "combined_evidence", "plots", "files",
		  "timestamp", "total_secs", "edi_version")
	)

	# DECISION-v1.1.0-TODO-299y: long storage (one row per call) plus the wide view accessor.
	long = res$results
	expect_identical(names(long), EDI:::EDI_INFERENCE_SUITE_LONG_COLUMNS)
	expect_true(is.list(long$result))
	expect_true(all(long$quantity %in% EDI:::EDI_INFERENCE_SUITE_QUANTITIES))
	expect_true(all(long$status %in% EDI:::EDI_INFERENCE_SUITE_CALL_STATUSES))
	tbl = suite$get_results(wide = TRUE)
	expect_identical(names(tbl), EDI:::EDI_INFERENCE_SUITE_WIDE_COLUMNS)
	expect_identical(tbl, EDI:::run_all_inference_wide(long))
	# The default request set fans out to one wide row per applicable request
	# per class, so the row count is >= the class count -- but every applicable
	# class must appear at least once, and no unrequested class should ever appear.
	expect_true(nrow(tbl) >= length(suite$applicable_design_classes))
	expect_identical(sort(unique(tbl$inference_class)), sort(suite$applicable_design_classes))
	expect_identical(sort(unique(long$inference_class)), sort(suite$applicable_design_classes))

	if (nrow(tbl) > 0L) {
		expect_true(all(tbl$design_family == expected_design_family))
		expect_true(all(tbl$status %in% c("ok", "nonest", "error", "refused")))
		expect_true(any(tbl$status == "ok"))
		ok = tbl[tbl$status == "ok", , drop = FALSE]
		# A status == "ok" row must have a finite estimate; a class with no
		# CI/p-value capability legitimately reports NA there without being a failure.
		expect_true(all(is.finite(ok$estimate)))
		# An `ok` call row carries no message, except the estimate row of a class
		# with no applicable request ("estimate only").
		ok_long = long[long$status == "ok", , drop = FALSE]
		expect_true(all(is.na(ok_long$message) | (is.na(ok_long$request) & ok_long$quantity == "estimate")))
		# A call row that is not ok says why.
		bad_long = long[long$status != "ok", , drop = FALSE]
		expect_true(all(!is.na(bad_long$message)))
	}

	expect_identical(res$design$design_family, expected_design_family)
	expect_identical(res$design$n, des_obj$get_n())
	expect_identical(res$alpha, alpha)
	expect_null(res$files$html)
	expect_null(res$files$pdf)
	expect_null(res$files$json)

	res
}

# Tighter, class-specific check layered on top of the structural helper above
# (TODO-9's "full grid ... with tighter, class-specific assertions", now that
# fix_inference_hierarchy.md's Phase 1D closed 2026-08-23 and a class's
# likelihood_tier/optional-method columns are stable): asserts a specific,
# well-known canonical class for this response type reports status == "ok"
# with a finite estimate -- not just "some row, somewhere, is ok".
expect_canonical_class_ok = function(res, class_name) {
	tbl = EDI:::run_all_inference_wide(res$results)
	row = tbl[tbl$inference_class == class_name, , drop = FALSE]
	expect_gt(nrow(row), 0L, label = sprintf("%s present in the results", class_name))
	expect_true(any(row$status == "ok"), label = sprintf("%s has an 'ok' row", class_name))
	ok_row = row[row$status == "ok", , drop = FALSE][1, ]
	expect_true(is.finite(ok_row$estimate))
}

# Builds the long results (DECISION-v1.1.0-TODO-299y: one row per call) of a hand-written wide table, for tests
# that feed synthetic results to print() / summary() / the renderers: per wide row an estimate, SE, p-value and
# CI call row. The estimate row carries the row's `status`, `weight`, `regime`, `n_eff`; the p-value / CI rows
# the row's `pval_status` / `ci_status` (default "ok"). run_all_inference_wide() of the result gives the table back.
suite_wide_to_long = function(tbl, request = "wald") {
	get_col = function(nm, i, na) if (!is.null(tbl[[nm]])) tbl[[nm]][[i]] else na
	chunks = lapply(seq_len(nrow(tbl)), function(i) {
		base = list(inference_class = tbl$inference_class[[i]], response_type = get_col("response_type", i, "continuous"),
			design_family = get_col("design_family", i, "iid"), likelihood_tier = get_col("likelihood_tier", i, NA_character_),
			cov_model = get_col("cov_model", i, NA_character_), estimand = get_col("estimand", i, NA_character_),
			tau = get_col("tau", i, NA_real_), estimate_type = get_col("estimate_type", i, "raw"),
			request = get_col("request", i, request))
		rows = EDI:::run_all_inference_task_rows(base, c("estimate", "se", "pval", "ci"))
		rows$value[1:3] = c(get_col("estimate", i, NA_real_), get_col("se", i, NA_real_), get_col("pval", i, NA_real_))
		rows$lower[4] = get_col("ci_lower", i, NA_real_)
		rows$upper[4] = get_col("ci_upper", i, NA_real_)
		rows$status = c(get_col("status", i, "ok"), "ok", get_col("pval_status", i, "ok"), get_col("ci_status", i, "ok"))
		rows$family[2:4] = c("wald", get_col("family", i, "wald"), get_col("family", i, "wald"))
		rows$weight[1] = get_col("weight", i, NA_real_)
		rows$regime[1] = get_col("regime", i, NA_character_)
		rows$n_eff[1] = get_col("n_eff", i, NA_character_)
		rows
	})
	long = EDI:::run_all_inference_bind_rows(chunks)
	attr(long, "compute_conf_intervals") = TRUE
	long
}
