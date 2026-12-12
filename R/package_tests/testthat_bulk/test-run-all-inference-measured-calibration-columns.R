# v1.0.7-TODO-16 item 3: the measured null size / coverage from the shipped
# calibration campaign table (R/EDI/inst/extdata/calibration_measured.csv.gz)
# is shown next to the expected rate: as `measured_*` columns of
# run_all_inference() results, and as a summary table in each inference class's
# "Small-sample behaviour" help section (rd_ss_measured_lines()).
# Needs the package internals: run under pkgload::load_all("R/EDI", compile = FALSE).
library(testthat)

mc_internals = function(name) get(name, envir = asNamespace("EDI"))
mc_skip = function() {
	skip_if_not(exists("edi_inference_validity_measured_columns", envir = asNamespace("EDI")), "package predates the measured columns")
	skip_if(is.null(mc_internals("edi_procedure_validity_measured_table")()), "no shipped calibration table")
}
mc_repo_dir = function() {
	dir = normalizePath(testthat::test_path(), mustWork = FALSE)
	for (i in 1:8) {
		if (file.exists(file.path(dir, "R", "EDI", "DESCRIPTION"))) return(dir)
		dir = dirname(dir)
	}
	NA_character_
}
mc_design = function(n, prob_T = 0.5, response_type = "continuous") {
	des = DesignFixedBernoulli$new(n = n, response_type = response_type, prob_T = prob_T, verbose = FALSE)
	des$add_all_subjects_to_experiment(data.frame(x1 = rnorm(n), x2 = rnorm(n)))
	des$assign_w_to_all_subjects()
	des$add_all_subject_responses(rnorm(n) + des$get_w())
	des
}
mc_row = function(design, class, procedure, formula, n, response_type = "continuous") {
	tab = mc_internals("edi_procedure_validity_measured_table")()
	tab[tab$design == design & tab$class == class & tab$procedure == procedure & tab$formula == formula &
		tab$n == n & tab$response_type == response_type & tab$effect == "null", , drop = FALSE]
}

test_that("campaign formula: no covariates -> ~1, any covariate -> ~.", {
	mc_skip()
	f = mc_internals("edi_procedure_validity_campaign_formula")
	expect_identical(f(c(NA, "", "~1", "y ~ 1", "~ x1 + x2", "y ~ x1", "~x1")), c("~1", "~1", "~1", "~1", "~.", "~.", "~."))
})

test_that("measured columns: the matching campaign cell at the closest n at or below the subject count", {
	mc_skip()
	set.seed(20261206)
	cols = mc_internals("edi_inference_validity_measured_columns")
	des = mc_design(60L, prob_T = 0.2)
	m = cols(des, c("InferenceContinLin", "InferenceContinLin", "InferenceContinLin"), c("wald", "wald", "rand"),
		c("~ x1 + x2", NA, "~ x1 + x2"))
	expect_identical(names(m), mc_internals("EDI_INFERENCE_SUITE_MEASURED_COLUMNS"))
	expect_true(all(m$measured_n == 50))
	expect_identical(m$measured_formula, c("~.", "~1", "~."))
	ref = mc_row("DesignFixedBernoulli@prob_T=0.2", "InferenceContinLin", "wald", "~.", 50)
	expect_identical(nrow(ref), 1L)
	expect_equal(m$measured_size[1L], ref$rej / ref$reps)
	expect_equal(m$measured_coverage[1L], ref$cov / ref$reps_ci)
	expect_equal(m$measured_size_lower[1L], stats::qbeta(0.025, ref$rej, ref$reps - ref$rej + 1))
	expect_true(m$measured_size_lower[1L] <= m$measured_size[1L] && m$measured_size[1L] <= m$measured_size_upper[1L])
	ref1 = mc_row("DesignFixedBernoulli@prob_T=0.2", "InferenceContinLin", "wald", "~1", 50)
	expect_equal(m$measured_size[2L], ref1$rej / ref1$reps)
	# rand has no interval in the campaign: size present, coverage NA.
	expect_false(is.na(m$measured_size[3L]))
	expect_true(is.na(m$measured_coverage[3L]))
	expect_true(all(startsWith(m$measured_campaign, attr(mc_internals("edi_procedure_validity_measured_table")(), "campaign"))))
	# Larger designs move to the largest campaign n at or below the subject count.
	large = mc_design(300L, prob_T = 0.2)
	matched = cols(large, "InferenceContinLin", "wald", "~ x1")
	details = get_inference_procedure_validity(large, "InferenceContinLin", "wald")$measured
	details = details[details$closest_n & details$formula == "~.", , drop = FALSE]
	expect_equal(matched$measured_n, 200)
	expect_identical(matched$measured_formula, "~.")
	expect_equal(details$n, matched$measured_n)
	expect_equal(details$size, matched$measured_size)
	expect_true(all(cols(mc_design(20L), "InferenceContinLin", "wald", "~ x1")$measured_n == 50))
})

test_that("campaign subject counts include recorded censored responses", {
	set.seed(20261206)
	des = DesignFixedBernoulli$new(n = 4L, response_type = "survival", verbose = FALSE)
	des$add_all_subjects_to_experiment(data.frame(x = 1:4))
	des$assign_w_to_all_subjects()
	des$add_one_subject_response(1L, y = 2)
	des$add_one_subject_response(2L, y_L = 0, y_R = 1)
	des$add_one_subject_response(3L, y_L = 3, y_R = Inf)
	expect_equal(mc_internals("edi_procedure_validity_subject_count")(des), 3)
})

test_that("measured columns: NA when the campaign has no matching cell, never an error", {
	mc_skip()
	set.seed(20261206)
	cols = mc_internals("edi_inference_validity_measured_columns")
	des = mc_design(50L)
	odd = cols(des, c("InferenceContinLin", "InferenceContinLin", "InferenceContinLin", "NoSuchClass"),
		c(NA, "no_such_procedure", "bayes_boot", "wald"), "~ x1")
	expect_true(all(is.na(odd$measured_size)))
	expect_true(all(is.na(odd$measured_campaign)))
	# An unequal allocation the campaign did not run.
	expect_true(is.na(cols(mc_design(50L, prob_T = 0.3), "InferenceContinLin", "wald", "~ x1")$measured_size))
	zero = cols(des, character(0), character(0))
	expect_identical(NROW(zero), 0L)
	expect_identical(names(zero), mc_internals("EDI_INFERENCE_SUITE_MEASURED_COLUMNS"))
})

test_that("run_all_inference(): measured columns sit between n_eff and weight, filled on estimate rows", {
	mc_skip()
	set.seed(20261206)
	des = mc_design(50L, prob_T = 0.2)
	suite = InferenceSuite$new(des)
	capture.output(res <- suite$run_all_inference(screen = TRUE, plots = FALSE,
		classes = "InferenceContinLin", procedures = c("wald", "rand"), r = 49))
	mcols = mc_internals("EDI_INFERENCE_SUITE_MEASURED_COLUMNS")
	long = res$results
	wide = suite$get_results(wide = TRUE)
	for (tbl in list(long, wide)) {
		nm = names(tbl)
		expect_true(all(mcols %in% nm))
		expect_identical(nm[match("n_eff", nm) + seq_along(mcols)], mcols)
		expect_identical(nm[match("n_eff", nm) + length(mcols) + 1L], "weight")
		for (cl in setdiff(mcols, c("measured_formula", "measured_campaign"))) expect_type(tbl[[cl]], "double")
		expect_type(tbl$measured_campaign, "character")
		expect_type(tbl$measured_formula, "character")
	}
	expect_true(all(is.na(long$measured_size[long$verb != "estimate"])))
	wald = wide[wide$request %in% "wald", , drop = FALSE]
	expect_gt(nrow(wald), 0L)
	expected = mc_internals("edi_inference_validity_measured_columns")(des, wald$inference_class, "wald", wald$cov_model)
	expect_equal(wald$measured_size, expected$measured_size)
	expect_identical(wald$measured_formula, expected$measured_formula)
	expect_false(anyNA(wald$measured_size))
})

test_that("help pages: the measured summary renders and the shipped Rd files carry it", {
	mc_skip()
	lines_fn = mc_internals("rd_ss_measured_lines")
	tab = mc_internals("rd_ss_measured_table")()
	skip_if(is.null(tab), "calibration table not found from the working directory")
	out = lines_fn("InferenceContinLin", c("rand", "wald", "bootstrap"), tab)
	expect_true(any(grepl(attr(tab, "campaign"), out, fixed = TRUE)))
	expect_true(any(grepl("under no treatment effect", out, fixed = TRUE)))
	expect_true(any(grepl("^\\\\code\\{wald\\} \\\\tab ", out)))
	expect_false(any(grepl("^\\\\code\\{bootstrap\\}", out)))  # not in the campaign: no row
	none = lines_fn("NoSuchClass", "wald", tab)
	expect_true(grepl("has no cells for this class", none[1L], fixed = TRUE))
	expect_identical(lines_fn("InferenceContinLin", "wald", NULL), character(0))
	# Sync: each class's Rd holds exactly the block the helper renders for its table's procedures.
	repo = mc_repo_dir()
	skip_if(is.na(repo), "checkout not found")
	for (cls in c("InferenceContinLin", "InferenceAllSimpleAverageDiff", "InferenceIncidExactBinomial")) {
		rd = readLines(file.path(repo, "R", "EDI", "man", paste0(cls, ".Rd")), warn = FALSE)
		t0 = grep("^\\\\tabular\\{lllllll\\}", rd)[1L]
		t1 = t0; while (grepl(" \\\\cr$", rd[t1])) t1 = t1 + 1L
		procs = sub("^\\\\code\\{([^}]*)\\}.*$", "\\1", rd[(t0 + 1L):t1])
		block = lines_fn(cls, procs, tab)
		block = block[nzchar(block)]
		got = rd[(t1 + 1L):length(rd)]
		got = got[nzchar(got)][seq_along(block)]
		expect_identical(got, block, info = cls)
	}
})
