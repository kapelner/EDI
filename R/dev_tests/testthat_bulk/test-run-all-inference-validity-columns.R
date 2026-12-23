# v1.0.5 TODO-194: run_all_inference() gains validity columns read from the
# procedure-regime and convergence-rate registry (R/EDI/R/inference_procedure_regime.R)
# on the design's realised data. DECISION-v1.1.0-TODO-299y: the long results carry
# `regime` and `n_eff` on estimate rows (the wide view copies them); `size_order` /
# `rate_basis` stay available from edi_inference_validity_columns() /
# get_procedure_validity().
library(testthat)

internals = function(name) get(name, envir = asNamespace("EDI"))
skip_if_no_validity = function() skip_if_not(exists("edi_inference_validity_columns", envir = asNamespace("EDI")), "package predates the validity columns")

run_suite = function(des, classes) {
	suite = InferenceSuite$new(des)
	capture.output({ res <- suite$run_all_inference(quantities = c("estimate", "se", "pval"), screen = TRUE, plots = FALSE, classes = classes) })
	tbl = suite$get_results(wide = TRUE)
	attr(tbl, "long") = res$results
	tbl
}

# The procedure kind of a default-set request ("<kind>" or "<kind>_<type>").
request_kind = function(request) {
	kinds = names(internals("EDI_INFERENCE_SUITE_SENTINEL_SPECS"))
	ifelse(request %in% kinds, request, sub("_[^_]+$", "", request))
}

test_that("validity columns: presence, types, additive and in the registry's vocabulary", {
	skip_if_no_validity()
	set.seed(20261110)
	n = 30L
	des = DesignFixedBernoulli$new(n = n, response_type = "continuous", verbose = FALSE)
	des$add_all_subjects_to_experiment(data.frame(x1 = rnorm(n)))
	des$assign_w_to_all_subjects()
	des$add_all_subject_responses(rnorm(n) + des$get_w())
	tbl = run_suite(des, "InferenceAllSimpleAverageDiff")
	long = attr(tbl, "long")
	new_cols = c("regime", "n_eff")
	expect_true(all(new_cols %in% names(tbl)))
	for (cl in new_cols) expect_type(tbl[[cl]], "character")
	# In the long results they sit on the estimate rows only, after `result`, with `weight` last.
	nm = names(long)
	expect_identical(nm, internals("EDI_INFERENCE_SUITE_LONG_COLUMNS"))
	expect_true(match("result", nm) < match("regime", nm) && match("regime", nm) < match("n_eff", nm))
	expect_identical(tail(nm, 1L), "weight")
	expect_true(all(!is.na(long$regime[long$quantity == "estimate"])))
	expect_true(all(is.na(long$regime[long$quantity != "estimate"])))
	expect_true(all(is.na(long$n_eff[long$quantity != "estimate"])))
	expect_true(all(tbl$regime %in% c("asymptotic", "finite_sample")))
	kinds = request_kind(tbl$request)
	expect_identical(tbl$regime, internals("inference_procedure_regime")(kinds))
	expect_true(all(grepl("^n = 30$", tbl$n_eff)))
	# size_order / rate_basis of the same requests, from the registry helper.
	v = internals("edi_inference_validity_columns")(des, tbl$inference_class, kinds)
	expect_identical(v$regime, tbl$regime)
	expect_true(all(v$rate_basis %in% internals("EDI_CONVERGENCE_BASIS")))
	expect_true(all(grepl("^(exact|O\\(1\\)|unknown|O\\(n_eff\\^-[0-9/]+\\))$", v$size_order)))
	# Finite-sample rows (exact / rand) are exact; asymptotic rows have an order.
	fin = tbl$regime == "finite_sample"
	expect_true(any(fin))
	expect_true(all(v$size_order[fin] == "exact"))
	expect_true(all(v$rate_basis[fin] == "theory"))
	expect_false(any(v$size_order[!fin] == "exact"))
})

test_that("validity columns: matched design reports n_pairs from the realised matching", {
	skip_if_no_validity()
	set.seed(20261110)
	n = 30L
	des = DesignFixedBinaryMatch$new(n = n, response_type = "ordinal", verbose = FALSE)
	des$add_all_subjects_to_experiment(data.frame(x1 = rnorm(n)))
	des$assign_w_to_all_subjects()
	des$add_all_subject_responses(sample(1:4, n, replace = TRUE))
	tbl = run_suite(des, "InferenceOrdinalPairedSignTest")
	expect_gt(NROW(tbl), 0L)
	expect_true(all(tbl$n_eff == "n_pairs = 15"))
	counts = internals("edi_inference_validity_counts")(des)
	expect_equal(unname(counts[["n_pairs"]]), 15)
	expect_equal(unname(counts[["n_pairs_plus_reservoir"]]), 15)
})

test_that("validity columns: unequal allocation reports n_min_arm", {
	skip_if_no_validity()
	set.seed(20261110)
	n = 50L
	des = DesignFixedBernoulli$new(n = n, response_type = "continuous", prob_T = 0.2, verbose = FALSE)
	des$add_all_subjects_to_experiment(data.frame(x1 = rnorm(n)))
	des$assign_w_to_all_subjects()
	w = des$get_w()
	des$add_all_subject_responses(rnorm(n) + w)
	tbl = run_suite(des, "InferenceAllSimpleAverageDiff")
	expected = sprintf("n_min_arm = %d", min(sum(w == 1), sum(w == 0)))
	asy = tbl$regime == "asymptotic"
	expect_true(any(asy))
	expect_true(all(tbl$n_eff[asy] == expected))
	# Finite-sample procedures keep the class/procedure rule: allocation is not their business.
	expect_true(all(tbl$n_eff[!asy] == sprintf("n = %d", n)))
})

test_that("validity helpers: order rendering, NA handling and empty input", {
	skip_if_no_validity()
	render = internals("edi_inference_validity_render_order")
	expect_identical(render(c(Inf, 0, NA, 1, 2, 2 / 3)),
		c("exact", "O(1)", "unknown", "O(n_eff^-1)", "O(n_eff^-2)", "O(n_eff^-2/3)"))
	des = DesignFixedBernoulli$new(n = 10L, response_type = "continuous", verbose = FALSE)
	des$add_all_subjects_to_experiment(data.frame(x1 = rnorm(10L)))
	des$assign_w_to_all_subjects()
	des$add_all_subject_responses(rnorm(10L))
	cols = internals("edi_inference_validity_columns")
	odd = cols(des, c("InferenceAllSimpleAverageDiff", "InferenceAllSimpleAverageDiff"), c("wald", NA))
	expect_identical(odd$regime, c("asymptotic", NA))
	expect_true(all(is.na(unlist(odd[2L, ]))))
	zero = cols(des, character(0), character(0))
	expect_identical(NROW(zero), 0L)
	expect_identical(names(zero), c("regime", "n_eff", "size_order", "rate_basis"))
	# A counts rule that does not apply to the design is NA, and says so in the label.
	expect_true(is.na(internals("edi_inference_validity_n_eff")(des, "n_pairs")))
	expect_identical(cols(des, "InferenceOrdinalPairedSignTest", "wald")$n_eff, "n_pairs = NA")
})
