library(testthat)
library(EDI)

# v1.0.7-TODO-133: InferenceSuite print output and the Combined Evidence section.
# (1) the print header and summary() report row counts and class counts separately, and
#     combined_evidence$n_classes_used counts only rows with positive weight;
# (2) a one-row estimand group shows its own p-value (breakdown lines and the CI-forest label),
#     not NA;
# (3) the Cauchy combination no longer floors small p-values at 1e-4: it matches the Liu-Xie
#     formula on the raw p-values, and the upper end is still capped at 1 - 1e-4;
# (4) numeric table cells are never wrapped or truncated ("-4.22e-06" stays one cell).

ns <- asNamespace("EDI")
G <- function(nm) get(nm, envir = ns)

liu_xie <- function(p, w = rep(1 / length(p), length(p))) {
	w <- w / sum(w)
	stats::pcauchy(sum(w * stats::qcauchy(p, lower.tail = FALSE)), lower.tail = FALSE)
}

test_that("Cauchy combination matches the Liu-Xie formula to 1e-8 on a table of 21 mostly tiny p-values (no 1e-4 floor)", {
	combine <- G("run_all_inference_combine_pvalues")
	# Shaped like the ordinal F10 table from docs-scenarios run 44883784401: 21 inputs, 19 of them
	# far below 1e-4. The old [1e-4, 1 - 1e-4] clip returned ~1.05e-4, above 19 of the 21 inputs.
	p <- c(4.22e-06, 1.1e-12, 3.0e-09, 7.5e-07, 2.2e-08, 5.0e-10, 1.3e-06, 8.8e-11, 6.1e-05, 2.4e-07,
		9.9e-09, 3.3e-06, 4.4e-14, 1.7e-05, 2.9e-08, 5.5e-07, 6.6e-10, 7.7e-06, 8.1e-09, 0.03, 0.41)
	w <- c(rep(1 / 19, 19), 1, 1) / 3
	fit <- combine(p, w)
	expect_equal(fit$n_used, 21L)
	expect_equal(fit$pval, liu_xie(p, w), tolerance = 1e-8)
	expect_lt(abs(fit$pval - liu_xie(p, w)) / liu_xie(p, w), 1e-8)
	expect_lt(fit$pval, 1e-4)
	fit_eq <- combine(p)
	expect_equal(fit_eq$pval, liu_xie(p), tolerance = 1e-8)
	expect_lt(abs(fit_eq$pval - liu_xie(p)) / liu_xie(p), 1e-8)
	# Accurate far below the precision 0.5 - p would keep: tan((0.5 - p) * pi) saturates once p < ~1e-17.
	tiny <- combine(c(1e-20, 1e-20))
	expect_equal(tiny$pval, 1e-20, tolerance = 1e-6)
})

test_that("Cauchy combination: exact 0 and 1 stay finite, the upper cap is 1 - pval_eps, and n_used counts only positive weights", {
	combine <- G("run_all_inference_combine_pvalues")
	ext <- combine(c(0, 1, 0.5))
	expect_true(is.finite(ext$stat)); expect_true(is.finite(ext$pval))
	expect_lt(ext$pval, 1e-200)
	capped <- combine(c(1, 0.2))
	expect_equal(capped$pval, liu_xie(c(1 - 1e-4, 0.2)), tolerance = 1e-10)
	expect_equal(combine(c(0.1, 0.2, 0.3), c(1, 0, 1))$n_used, 2L)
	expect_equal(combine(c(0.1, 0.2, 0.3), c(1, 0, 1))$pval, liu_xie(c(0.1, 0.3)), tolerance = 1e-12)
	# Identity: k identical p-values combine to that p-value.
	expect_equal(G("cct_combine_pvalues")(rep(0.15, 4)), 0.15, tolerance = 1e-12)
	expect_equal(G("cct_combine_pvalues")(rep(0.5, 3)), 0.5, tolerance = 1e-15)
})

test_that("numeric cells are never wrapped or truncated: '-4.22e-06' prints as one intact cell", {
	wrap2 <- G("run_all_inference_wrap_cell_2lines")
	trunc1 <- G("run_all_inference_truncate_1line")
	expect_identical(wrap2("-4.22e-06", 8L), c("-4.22e-06", ""))
	expect_identical(wrap2("-1.23e+10", 5L), c("-1.23e+10", ""))
	expect_identical(trunc1("-4.22e-06", 8L), "-4.22e-06")
	# Text tokens still hard-wrap as before.
	expect_identical(wrap2("abcdefghijklmnop", 5L), c("abcd-", "efghi"))
	is_num <- G("run_all_inference_is_numeric_cell")
	expect_identical(is_num(c("-4.22e-06", "0.0", "1230000", "1.26e-01", "NA", "wald", "e-06", "OLS")),
		c(TRUE, TRUE, TRUE, TRUE, FALSE, FALSE, FALSE, FALSE))
	headers <- G("EDI_INFERENCE_SUITE_LIVE_TABLE_HEADERS")
	vals <- c("OLS", "", "mean diff", "-4.22e-06", "1.00e-06", "-6.18e-06", "-2.26e-06", "1.00e-04", "wald", "", "ok")
	lines <- G("run_all_inference_fmt_wrapped_row")(vals, headers)
	expect_true(grepl("-4.22e-06", lines[[1]], fixed = TRUE))
	expect_true(grepl("-6.18e-06", lines[[1]], fixed = TRUE))
	expect_false(grepl("e--", paste(lines, collapse = "\n"), fixed = TRUE))
	expect_false(grepl("(^|\\s)06(\\s|$)", lines[[2]]))
	# Every column still starts at the same offset on both physical lines.
	expect_identical(nchar(lines[[1]]), nchar(lines[[2]]))
})

mk_results <- function() {
	tbl <- data.frame(
		inference_class = c("InferenceContinOLS", "InferenceContinOLS", "InferenceIncidLogRegr"),
		cov_model = c(NA, NA, NA),
		estimand = c("mean_difference", "mean_difference", "log_odds_ratio_marginal"),
		tau = NA_real_, estimate = c(-4.22e-06, 0.5, -0.5), se = c(1e-6, 0.3, 0.1),
		ci_lower = c(-6.18e-06, -0.1, -0.7), ci_upper = c(-2.26e-06, 1.1, -0.3),
		pval = c(1e-5, 0.2, 0.01),
		weight = c(0.25, 0.25, 0.5), status = "ok", stringsAsFactors = FALSE
	)
	structure(list(
		results = suite_wide_to_long(tbl),
		design = list(design_class = "DesignFixedBernoulli", response_type = "continuous", n = 40L),
		combined_evidence = list(weighting = "estimand_grouped", n_estimand_groups = 2L, n_classes_used = 3L, pval = 0.001),
		alpha = 0.05
	), class = "EDIInferenceSuiteResults")
}

test_that("print header says 'k rows / m classes'; summary() reports n_rows and labels row counts; a one-row group prints its own p", {
	x <- mk_results()
	out <- capture.output(print(x))
	expect_match(out[1], "^<EDIInferenceSuiteResults> 3 rows / 2 classes -- ")
	expect_false(any(grepl("class(es)", out, fixed = TRUE)))
	expect_false(any(grepl("e--", out, fixed = TRUE)))
	expect_true(any(grepl("-4.22e-06", out, fixed = TRUE)))
	# The log-odds group has one row (p = 0.01): its breakdown line shows that p, not NA.
	bd <- out[grepl("Estimand:", out, fixed = TRUE)]
	expect_length(bd, 2L)
	lo <- bd[grepl("(1 inferences)", bd, fixed = TRUE)]
	expect_length(lo, 1L)
	expect_false(grepl("p = +NA$", lo))
	expect_match(lo, "p = +0\\.0100+$")

	one <- x; one$results <- one$results[one$results$inference_class == "InferenceIncidLogRegr", , drop = FALSE]
	expect_match(capture.output(print(one))[1], "^<EDIInferenceSuiteResults> 1 row / 1 class -- ")

	s <- summary(x)
	expect_identical(s$n_classes, 2L)
	expect_identical(s$n_rows, 3L)
	ps <- capture.output(print(s))
	expect_true("  classes:            2" %in% ps)
	expect_true("  rows:               3" %in% ps)
	expect_true(any(grepl("^  significant rows \\(alpha = 0.05\\): 2$", ps)))
	# A summary object built without n_rows (older saved object) still prints, using the status total.
	s_old <- s; s_old$n_rows <- NULL
	expect_true("  rows:               3" %in% capture.output(print(s_old)))
})

test_that("run_all_inference(): rows vs classes in the header and summary, n_classes_used counts positive-weight rows", {
	set.seed(20261128)
	n <- 30L
	des <- DesignFixedBernoulli$new(n = n, response_type = "continuous", verbose = FALSE)
	des$add_all_subjects_to_experiment(data.frame(x1 = rnorm(n)))
	des$assign_w_to_all_subjects()
	w <- des$get_w()
	des$add_all_subject_responses(1 + 0.5 * w + rnorm(n))
	suite <- InferenceSuite$new(des)
	capture.output(res <- suite$run_all_inference(quantities = c("estimate", "se", "pval"), screen = TRUE, plots = FALSE,
		classes = c("InferenceContinOLS", "InferenceAllSimpleMeanDiffPooledVar"), procedures = list(edi_wald(), edi_randomization()), r = 51,
		combined_evidence_weighting = "custom", combined_evidence_weights = c(InferenceContinOLS = 1)))
	tbl <- suite$get_results(wide = TRUE)
	n_rows <- nrow(tbl); n_cls <- length(unique(tbl$inference_class))
	expect_gt(n_rows, n_cls)
	expect_match(capture.output(print(res))[1], sprintf("^<EDIInferenceSuiteResults> %d rows / %d classes -- ", n_rows, n_cls))
	expect_identical(summary(res)$n_rows, n_rows)
	expect_identical(summary(res)$n_classes, n_cls)
	pos <- is.finite(tbl$weight) & tbl$weight > 0 & is.finite(tbl$pval)
	expect_lt(sum(pos), n_rows)
	expect_identical(as.integer(res$combined_evidence$n_classes_used), sum(pos))
	expect_equal(res$combined_evidence$pval, liu_xie(tbl$pval[pos], tbl$weight[pos]), tolerance = 1e-10)
})
