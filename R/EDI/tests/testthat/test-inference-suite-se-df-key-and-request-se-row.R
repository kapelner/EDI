# DECISION-v1.1.0-TODO-294x
# The InferenceSuite tables (print(), the live screen = TRUE table and the HTML report) keep their columns and
# print a key under the table, one line per (class, request) with the resolved `se` / `df` of the request (as
# procedure_used() reports them, plus the reference distribution a df rule gave); requests with no SE are left
# out. The `se` row of a Wald request is compute_se() of that request's own `se`, so it agrees with the
# request's p-value and interval; other requests keep the class's default SE (compute_se(procedure = edi_wald())).

se_df_key_suite_design = function(kk = FALSE, n = 40L, seed = 2941L) {
	set.seed(seed)
	X = data.frame(x1 = rnorm(n), x2 = rnorm(n))
	if (kk) {
		des = DesignSeqOneByOneKK21$new(n = n, response_type = "continuous", verbose = FALSE)
		for (i in seq_len(n)) {
			w = des$add_one_subject_to_experiment_and_assign(X[i, ])
			des$add_one_subject_response(i, 0.5 * w + 0.4 * X$x1[i] + rnorm(1))
		}
	} else {
		des = DesignFixedBernoulli$new(n = n, response_type = "continuous", verbose = FALSE)
		des$add_all_subjects_to_experiment(X)
		des$assign_w_to_all_subjects()
		des$add_all_subject_responses(1 + 0.5 * des$get_w() + 0.3 * X$x1 + rnorm(n))
	}
	des
}

se_df_key_run = function(des, classes, procedures, screen = TRUE, html = FALSE, output_dir = tempdir()) {
	suite = InferenceSuite$new(des)
	live = utils::capture.output(res <- suppressWarnings(suppressMessages(suite$run_all_inference(
		screen = screen, html = html, plots = FALSE, classes = classes, procedures = procedures, num_cores = 1L,
		output_dir = output_dir))))
	list(res = res, live = live)
}

# The key text of one task, built from its p-value result's procedure_used() and format() (not hard-coded).
se_df_key_expected = function(long, cls, request) {
	i = which(long$inference_class == cls & long$request == request & long$quantity == "pval")
	expect_length(i, 1L)
	r = long$result[[i]]
	sp = procedure_used(r)
	a = sp$args[intersect(c("se", "df"), names(sp$args))]
	a = a[!vapply(a, function(v) identical(v, "not_applicable"), logical(1L))]
	parts = vapply(names(a), function(nm) sprintf("%s = %s", nm, if (is.character(a[[nm]])) sprintf("\"%s\"", a[[nm]]) else format(a[[nm]])), character(1L))
	# The reference format(<result>) prints for a df rule (", reference: t(37)").
	proc_line = grep("^procedure: ", format(r), value = TRUE)
	ref = regmatches(proc_line, regexpr("reference: [^,]+$", proc_line))
	paste(c(parts, ref), collapse = ", ")
}

se_df_key_label = function(cls, request) {
	paste(EDI:::inference_class_short_label(cls, NA_real_), EDI:::request_short_label(request), sep = " / ")
}

# The key lines of a printed table: everything after the "SE / df key:" header up to the first blank line.
se_df_key_block = function(lines) {
	h = which(lines == "SE / df key:")
	expect_length(h, 1L)
	rest = lines[-seq_len(h)]
	end = which(!nzchar(trimws(rest)))
	if (length(end)) rest = rest[seq_len(end[[1L]] - 1L)]
	rest
}

se_df_key_check = function(block, long, cls, request) {
	lab = se_df_key_label(cls, request)
	line = block[startsWith(trimws(block), paste0(lab, " "))]
	expect_length(line, 1L)
	# The fields are padded into aligned columns: collapse the padding after each ", " before comparing.
	got = gsub(",\\s+", ", ", sub("^\\s+", "", sub(lab, "", trimws(line), fixed = TRUE)))
	expect_identical(got, se_df_key_expected(long, cls, request), info = paste(cls, request))
}

se_df_key_se_row = function(long, cls, request) {
	i = which(long$inference_class == cls & long$request == request & long$quantity == "se")
	expect_length(i, 1L)
	long$value[[i]]
}

test_that("wald and hc1: the key lists each (class, request)'s resolved se / df; the se row is that request's compute_se()", {
	des = se_df_key_suite_design()
	classes = c("InferenceContinOLS", "InferenceAllSimpleMeanDiffPooledVar")
	run = se_df_key_run(des, classes, list(wald = edi_wald(), hc1 = edi_wald(se = "HC1")))
	long = run$res$results
	printed = utils::capture.output(print(run$res))
	block = se_df_key_block(printed)
	expect_length(block, 4L)
	for (cls in classes) for (rq in c("wald", "hc1")) se_df_key_check(block, long, cls, rq)
	# The df rule's number is shown (OLS: HC2 with the Bell-McCaffrey df by default; HC1 with the residual df).
	expect_true(any(grepl("reference: t(", block, fixed = TRUE)))
	expect_true(grepl("se = \"HC1\"", block[startsWith(trimws(block), se_df_key_label("InferenceContinOLS", "hc1"))], fixed = TRUE))
	# The se row is compute_se() of the request's own se, on a fresh object with the same data.
	for (cls in classes) {
		inf = get(cls)$new(des)
		expect_equal(se_df_key_se_row(long, cls, "wald"), as.numeric(inf$compute_se(procedure = edi_wald())), tolerance = 1e-10, info = cls)
		expect_equal(se_df_key_se_row(long, cls, "hc1"), as.numeric(inf$compute_se(procedure = edi_wald(se = "HC1"))), tolerance = 1e-10, info = cls)
		# ... and the se row's recorded procedure names that se.
		i = which(long$inference_class == cls & long$request == "hc1" & long$quantity == "se")
		expect_identical(procedure_used(long$result[[i]])$args$se, "HC1", info = cls)
	}
	# Under HC1 the OLS SE differs from the default (HC2) SE: the table's se column now follows the request.
	expect_false(isTRUE(all.equal(se_df_key_se_row(long, "InferenceContinOLS", "hc1"), se_df_key_se_row(long, "InferenceContinOLS", "wald"))))
	# The table's columns are unchanged: no se / df column.
	expect_identical(names(EDI:::run_all_inference_build_display_table(EDI:::run_all_inference_wide(long))$display),
		c("inference class", "cov mod", "estimand", "est", "se", "ci_lower", "ci_upper", "pval", "pval method", "weight", "status"))
	# The live (screen = TRUE) table prints the same key lines.
	expect_identical(se_df_key_block(run$live), block)
})

test_that("a request with no SE (randomization) gets no key line and keeps the class's default SE in its se row", {
	des = se_df_key_suite_design()
	run = se_df_key_run(des, "InferenceContinOLS", list(hc1 = edi_wald(se = "HC1"), rand = edi_randomization(r = 49L)))
	long = run$res$results
	block = se_df_key_block(utils::capture.output(print(run$res)))
	expect_length(block, 1L)
	se_df_key_check(block, long, "InferenceContinOLS", "hc1")
	expect_false(any(grepl(se_df_key_label("InferenceContinOLS", "rand"), block, fixed = TRUE)))
	inf = InferenceContinOLS$new(des)
	expect_equal(se_df_key_se_row(long, "InferenceContinOLS", "rand"), as.numeric(inf$compute_se(procedure = edi_wald())), tolerance = 1e-10)
})

test_that("cluster design: a CR request's key line shows its CR se and cluster df; its se row is the CR SE", {
	des = se_df_key_suite_design(kk = TRUE)
	run = se_df_key_run(des, "InferenceContinOLS", list(wald = edi_wald(), cr1 = edi_wald(se = "CR1"), cr2 = edi_wald(se = "CR2b")))
	long = run$res$results
	block = se_df_key_block(utils::capture.output(print(run$res)))
	for (rq in c("wald", "cr1", "cr2")) se_df_key_check(block, long, "InferenceContinOLS", rq)
	expect_true(grepl("se = \"CR1\"", block[startsWith(trimws(block), se_df_key_label("InferenceContinOLS", "cr1"))], fixed = TRUE))
	inf = InferenceContinOLS$new(des)
	for (rq in c("cr1", "cr2")) {
		se_type = c(cr1 = "CR1", cr2 = "CR2b")[[rq]]
		expect_equal(se_df_key_se_row(long, "InferenceContinOLS", rq), as.numeric(inf$compute_se(procedure = edi_wald(se = se_type))), tolerance = 1e-10, info = rq)
	}
	expect_identical(se_df_key_block(run$live), block)
})

test_that("the HTML report contains the se / df key", {
	des = se_df_key_suite_design()
	out_dir = file.path(tempdir(), "se_df_key_html")
	dir.create(out_dir, showWarnings = FALSE)
	withr::local_options(browser = function(...) invisible(NULL))
	run = se_df_key_run(des, "InferenceContinOLS", list(wald = edi_wald(), hc1 = edi_wald(se = "HC1")), screen = FALSE, html = TRUE, output_dir = out_dir)
	long = run$res$results
	html = EDI:::run_all_inference_format_html_table(EDI:::run_all_inference_wide(long))$key_html
	expect_match(html, "<h2>SE / df key</h2>", fixed = TRUE)
	for (rq in c("wald", "hc1")) {
		fields = strsplit(se_df_key_expected(long, "InferenceContinOLS", rq), ", ", fixed = TRUE)[[1L]]
		item = sprintf("<tr><td>%s</td>%s</tr>", EDI:::htmltools_escape_or_identity(se_df_key_label("InferenceContinOLS", rq)),
			paste0("<td><code>", EDI:::htmltools_escape_or_identity(fields), "</code></td>", collapse = ""))
		expect_match(html, item, fixed = TRUE)
	}
	expect_true(file.exists(run$res$files$html))
	page = paste(readLines(run$res$files$html, warn = FALSE), collapse = "\n")
	expect_match(page, "<h2>SE / df key</h2>", fixed = TRUE)
})

test_that("a hand-built wide table (no resolved specs) prints no se / df key", {
	tbl = data.frame(inference_class = "InferenceContinOLS", cov_model = NA_character_, estimand = "mean_difference", tau = NA_real_,
		estimate = 1, se = 0.2, ci_lower = 0.6, ci_upper = 1.4, ci_status = "ok", request = "wald", family = "wald",
		pval = 0.01, pval_status = "ok", weight = 1, status = "ok", stringsAsFactors = FALSE)
	built = EDI:::run_all_inference_build_display_table(tbl)
	expect_length(built$se_df_key, 0L)
	expect_false(any(grepl("SE / df key", EDI:::run_all_inference_format_pretty_table(tbl), fixed = TRUE)))
	expect_identical(EDI:::run_all_inference_format_html_table(tbl)$key_html, "")
})

test_that("the text key pads the se, df and reference fields into aligned columns", {
	k = c("A / wald" = "se = \"classical\", df = \"residual\", reference: t(38)",
		"Longer label / hc1" = "se = \"HC2\", df = \"bell_mccaffrey\", reference: t(23.51)",
		"B / x" = "se = \"HC0\"")
	lines = EDI:::run_all_inference_se_df_key_lines(k)[-(1:2)]
	expect_identical(lines, c(
		"  A / wald            se = \"classical\", df = \"residual\",       reference: t(38)",
		"  Longer label / hc1  se = \"HC2\",       df = \"bell_mccaffrey\", reference: t(23.51)",
		"  B / x               se = \"HC0\""))
})

test_that("a Wald request the class does not offer (jackknife on NegBin) keeps the class's default SE in its se row", {
	set.seed(116)
	n = 60L
	des = DesignSeqOneByOneBernoulli$new(n = n, response_type = "count", verbose = FALSE)
	for (i in seq_len(n)) des$add_one_subject_to_experiment_and_assign(data.frame(x1 = rnorm(1)))
	des$add_all_subject_responses(as.integer(rnbinom(n, size = 2, mu = 3)))
	rows = EDI:::run_all_inference_one_class("InferenceCountNegBin", des, params = list(), alpha = 0.05,
		design_family = "DesignSeqOneByOneBernoulli", response_type = "count", method = "jackknife")
	expect_identical(rows$status[rows$quantity %in% c("pval", "ci")], c("refused", "refused"))
	expect_equal(rows$value[rows$quantity == "se"], as.numeric(InferenceCountNegBin$new(des)$compute_se(procedure = edi_wald())), tolerance = 1e-10)
})

test_that("a jackknife request (edi_wald(se = edi_jackknife())) shows the jackknife SE in its se row and in the key", {
	des = se_df_key_suite_design(n = 30L)
	run = se_df_key_run(des, "InferenceContinOLS", list(jackknife = "jackknife"))
	long = run$res$results
	inf = InferenceContinOLS$new(des)
	expect_equal(se_df_key_se_row(long, "InferenceContinOLS", "jackknife"), as.numeric(inf$compute_se(procedure = edi_wald(se = edi_jackknife()))), tolerance = 1e-10)
	block = se_df_key_block(utils::capture.output(print(run$res)))
	se_df_key_check(block, long, "InferenceContinOLS", "jackknife")
	expect_match(block, "se = edi_jackknife(", fixed = TRUE)
})
