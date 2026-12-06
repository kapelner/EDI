# v1.0.5 release cut, wave 2 (2026-12-05): merge_comprehensive_study_wave.R stopped with "Object '..wave' not found"
# on every wave after the first, because data.table's ..prefix is not supported in i. A merge onto an existing ledger
# must keep the other waves' rows and replace only its own. Base R + data.table, no EDI.

find_cloud_merge = function() {
	for (d in c(getwd(), dirname(getwd()), dirname(dirname(getwd())))) {
		top = tryCatch(suppressWarnings(system2("git", c("-C", shQuote(d), "rev-parse", "--show-toplevel"), stdout = TRUE, stderr = FALSE)), error = function(e) character())
		f = if (length(top)) file.path(top[1], "R", "package_tests", "cloud", "merge_comprehensive_study_wave.R") else ""
		if (nzchar(f) && file.exists(f)) return(f)
	}
	testthat::skip("merge_comprehensive_study_wave.R not found")
}

# One finished call per wave: a plan row, a log.txt and a DONE file with its seconds.
toy_wave = function(root, wave, call_id, reps) {
	wdir = file.path(root, sprintf("wave-%d", wave)); cdir = file.path(wdir, "1", call_id)
	dir.create(cdir, recursive = TRUE)
	writeLines("log", file.path(cdir, "log.txt"))
	writeLines(c("ok", "seconds=12.5"), file.path(cdir, "DONE"))
	plan = file.path(root, sprintf("plan-%d.csv", wave))
	data.table::fwrite(data.table::data.table(job = 1L, proc = 0L, seq = 1L, call_id = call_id, response_type = "incidence",
		dataset = "pima", design = "Bernoulli", beta_T = 0, reps = reps, n_reps = 2L, classes = "InferenceA;InferenceB",
		class_regex = "^(InferenceA|InferenceB)( |$)", exclude_regex = "", est_sec = 60), plan)
	c(wave_dir = wdir, plan = plan)
}

run_merge = function(w, campaign, wave) {
	out = suppressWarnings(system2(file.path(R.home("bin"), "Rscript"), c(shQuote(find_cloud_merge()), "--wave-dir", shQuote(w[["wave_dir"]]),
		"--plan", shQuote(w[["plan"]]), "--campaign-dir", shQuote(campaign), "--wave", wave), stdout = TRUE, stderr = TRUE))
	list(status = if (is.null(attr(out, "status"))) 0L else attr(out, "status"), out = out)
}

testthat::test_that("a second wave's merge appends to the ledger, and re-merging it replaces only its own rows", {
	testthat::skip_if_not_installed("data.table")
	testthat::skip_if(!nzchar(Sys.which("xz")) || !nzchar(Sys.which("tar")), "xz/tar not available")
	root = withr::local_tempdir(); campaign = file.path(root, "c")
	w1 = toy_wave(root, 1L, "incidence-pima-Bernoulli-b0.0-s1-c1", "1,2")
	w2 = toy_wave(root, 2L, "incidence-pima-Bernoulli-b0.0-s1-c2", "3,4")
	r1 = run_merge(w1, campaign, 1L)
	testthat::expect_identical(r1$status, 0L, info = paste(r1$out, collapse = "\n"))
	r2 = run_merge(w2, campaign, 2L)
	testthat::expect_identical(r2$status, 0L, info = paste(r2$out, collapse = "\n"))
	r2b = run_merge(w2, campaign, 2L)
	testthat::expect_identical(r2b$status, 0L, info = paste(r2b$out, collapse = "\n"))
	ledger = data.table::fread(file.path(campaign, "ledger.csv"))
	testthat::expect_identical(as.integer(table(ledger$wave)[c("1", "2")]), c(4L, 4L))
	testthat::expect_setequal(ledger[wave == 2L]$rep, c(3L, 3L, 4L, 4L))
})
