# v1.0.7-TODO-271: InferenceIncidLogBinomial's null fit at delta = 0 could stop at the kernel's iteration cap
# (100) just short of an optimum that puts rows on exp(X b) = 1, reported unconverged, so the score, LR and
# gradient p-values were all NA (14 of 400 calibration replicates: DesignFixedBlocking, n = 50, `~.`, the
# log-link incidence data of campaign 2026-12-14-b0c41456). The class now continues such a fit from where it
# stopped. Replicates 82 (no row held at the cap, max eta -4.8e-4) and 300 (three rows held) are rebuilt
# here with the calibration study's own seeds and data generator.

if (!exists("read_csv_fast", mode = "function")) local({
	script = sub("^--file=", "", grep("^--file=", commandArgs(FALSE), value = TRUE)[1])
	for (d in c(getwd(), if (!is.na(script)) dirname(script))) {
		top = tryCatch(suppressWarnings(system2("git", c("-C", shQuote(d), "rev-parse", "--show-toplevel"), stdout = TRUE, stderr = FALSE)), error = function(e) character())
		helper = if (length(top)) file.path(top[1], "R", "package_tests", "read_csv_fast.R") else ""
		if (nzchar(helper) && file.exists(helper)) { sys.source(helper, envir = parent.env(environment())); break }
	}
	if (!exists("read_csv_fast", mode = "function")) stop("read_csv_fast.R not found: run from inside the EDI git checkout.", call. = FALSE)
})

library(testthat)

logbin_cal_dir = function() {
	dir = normalizePath(testthat::test_path(), mustWork = FALSE)
	for (i in 1:8) {
		d = file.path(dir, "R", "package_tests", "calibration")
		if (file.exists(file.path(d, "calibration_study_common.R"))) return(d)
		dir = dirname(dir)
	}
	NA_character_
}

logbin_cal_env = local({
	cal_dir = logbin_cal_dir()
	if (is.na(cal_dir) || !requireNamespace("EDI", quietly = TRUE)) NULL else {
		env = new.env()
		env$script_dir = cal_dir
		suppressPackageStartupMessages(library(EDI))
		sys.source(file.path(cal_dir, "calibration_study_common.R"), envir = env)
		env
	}
})

logbin_cal_rep = function(r) {
	with(logbin_cal_env, {
		n = cal_study_effective_n("DesignFixedBlocking", 50L)
		dgp = cal_class_dgp("InferenceIncidLogBinomial")
		set.seed(cal_study_seed("incidence", n, r))
		X = cal_study_gen_X(n)
		po = cal_study_potential_outcomes("incidence", X, cal_dgp_effect(0, dgp, study = TRUE), dgp = dgp)
		cal_study_run_design("DesignFixedBlocking", "incidence", X, po)
	})
}

for (r in c(82L, 300L)) local({
	rep_id = r
	test_that(sprintf("calibration rep %d: the delta = 0 null fit converges and every likelihood test has a p-value", rep_id), {
		skip_if(is.null(logbin_cal_env), "calibration harness or EDI not available")
		o = InferenceIncidLogBinomial$new(logbin_cal_rep(rep_id), model_formula = ~ .)
		suppressWarnings(o$compute_estimate())
		spec = o$.__enclos_env__$private$get_likelihood_test_spec()
		# The kernel alone still stops at its cap from the cold start: the continuation is what fixes it.
		cold = EDI:::fast_log_binomial_regression_cpp(spec$X, spec$y, fixed_idx = spec$j, fixed_values = 0, smart_cold_start = TRUE)
		expect_true(isTRUE(cold$hit_iteration_cap))
		f = suppressWarnings(spec$fit_null(0))
		expect_false(is.null(f))
		expect_true(isTRUE(f$converged))
		expect_lte(max(as.numeric(spec$X %*% f$b)), 0)
		# At least as good as the capped point.
		expect_lte(spec$neg_loglik(f), EDI:::edi_log_binomial_neg_loglik(spec$X, spec$y, cold$b) + 1e-12)
		for (test in c("lik_ratio", "score", "gradient")) {
			p = suppressWarnings(edi_result_strip(o$compute_pval(delta = 0, procedure = edi_asymp(test = test))))
			expect_true(is.finite(p) && p >= 0 && p <= 1, info = test)
		}
	})
})
