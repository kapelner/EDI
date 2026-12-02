# v1.1.0-TODO-292 (DECISION-v1.1.0-TODO-292, ruled 2026-12-02): every confidence interval EDI returns is a
# length-2 numeric vector named by EDI:::edi_ci_names(alpha), on success and on failure. The lower name is
# 100 * alpha / 2 to 4 significant digits plus "%", the upper is 100 minus the lower.

test_that("edi_ci_names() gives percent names rounded to 4 significant digits", {
	nm = EDI:::edi_ci_names
	expect_identical(nm(0.05), c("2.5%", "97.5%"))
	expect_identical(nm(0.1), c("5%", "95%"))
	expect_identical(nm(0.01), c("0.5%", "99.5%"))
	expect_identical(nm(0.001), c("0.05%", "99.95%"))
	expect_identical(nm(0.07), c("3.5%", "96.5%"))
	expect_identical(nm(0.1 / 3), c("1.667%", "98.333%"))
	# the upper name never rounds up to "100%", and tiny levels are never printed in scientific notation
	expect_identical(nm(1e-5), c("0.0005%", "99.9995%"))
	expect_identical(nm(1e-9), c("0.00000005%", "99.99999995%"))
	expect_identical(EDI:::edi_na_ci(0.05), c(`2.5%` = NA_real_, `97.5%` = NA_real_))
	expect_identical(EDI:::edi_name_ci(c(1, 2), 0.1), c(`5%` = 1, `95%` = 2))
})

ci_names_r_dir = function() {
	candidates = c(file.path("..", "..", "R"), file.path("R", "EDI", "R"), "R")
	hit = candidates[dir.exists(candidates) & file.exists(file.path(candidates, "helper_bootstrap_ci.R"))]
	if (length(hit)) hit[[1L]] else NA_character_
}

test_that("CI names are built only by edi_ci_names(), and no CI method returns an unnamed NA pair", {
	r_dir = ci_names_r_dir()
	skip_if(is.na(r_dir), "R/ source directory not reachable from the test working directory")
	hand_built = character()
	unnamed_na = character()
	for (f in list.files(r_dir, pattern = "\\.R$", full.names = TRUE)) {
		lines = readLines(f, warn = FALSE)
		code = !grepl("^\\s*#", lines)
		hb = which(code & grepl("alpha / 2) * 100", lines, fixed = TRUE))
		if (length(hb)) hand_built = c(hand_built, paste0(basename(f), ":", hb))
		na = which(code & grepl("return(c(NA_real_, NA_real_))", lines, fixed = TRUE))
		if (length(na)) unnamed_na = c(unnamed_na, paste0(basename(f), ":", na))
	}
	expect(length(hand_built) == 0L, paste0("CI names built by hand (use edi_ci_names(alpha)):\n",
		paste0("  ", hand_built, collapse = "\n")))
	# Internal helpers whose NA pair never reaches a user: the randomization p-value band and the
	# randomization-CI search-bound normaliser (build_randomization_ci_search_bounds / seed candidates).
	unnamed_na = unnamed_na[!grepl("^inference_all_abstract_rand(_ci)?\\.R:", unnamed_na)]
	expect(length(unnamed_na) == 0L, paste0("Unnamed c(NA_real_, NA_real_) returns (use edi_na_ci(alpha)):\n",
		paste0("  ", unnamed_na, collapse = "\n")))
})

ci_names_design = function(rt, n = 40L, seed = 292L) {
	set.seed(seed)
	X = data.frame(x1 = rnorm(n), x2 = rnorm(n))
	y = switch(rt, continuous = rnorm(n), incidence = rbinom(n, 1, 0.5), count = rpois(n, 2),
		survival = rexp(n), ordinal = sample(1:4, n, TRUE), proportion = runif(n, 0.05, 0.95))
	d = DesignFixedBernoulli$new(n = n, response_type = rt, verbose = FALSE)
	d$add_all_subjects_to_experiment(X)
	d$assign_w_to_all_subjects()
	d$add_all_subject_responses(y)
	d
}

test_that("representative classes name their intervals by edi_ci_names(), success and failure alike", {
	alpha = 0.1 / 3
	expected = c("1.667%", "98.333%")
	cases = list(
		OLS = function() InferenceContinOLS$new(ci_names_design("continuous")),
		Wilcox = function() InferenceAllSimpleWilcox$new(ci_names_design("continuous")),
		MN = function() InferenceIncidMiettinenNurminenRiskDiff$new(ci_names_design("incidence")),
		Newcombe = function() InferenceIncidNewcombeRiskDiff$new(ci_names_design("incidence")),
		Pois = function() InferenceCountPoisson$new(ci_names_design("count")),
		KM = function() InferenceSurvivalKMDiff$new(ci_names_design("survival")),
		PropOdds = function() InferenceOrdinalPropOddsRegr$new(ci_names_design("ordinal"))
	)
	for (nm in names(cases)) {
		inf = cases[[nm]]()
		ci = suppressWarnings(inf$compute_asymp_confidence_interval(alpha = alpha))
		expect_identical(names(ci), expected, info = paste(nm, "asymptotic"))
		ci = suppressWarnings(inf$compute_bootstrap_confidence_interval(alpha = alpha, B = 51L))
		expect_identical(names(ci), expected, info = paste(nm, "bootstrap"))
	}
	# Failure paths: the Wilcoxon jackknife is unsupported and returns NA bounds; they are named too.
	inf = cases$Wilcox()
	ci = suppressWarnings(inf$compute_jackknife_wald_confidence_interval(alpha = alpha))
	expect_true(all(is.na(ci)))
	expect_identical(names(ci), expected)
	# Miettinen-Nurminen with an empty control arm: no arm counts, so both bounds are NA.
	inf = cases$MN()
	inf$.__enclos_env__$private$w = rep(1, 40L)
	ci = suppressWarnings(inf$compute_asymp_confidence_interval(alpha = alpha))
	expect_true(all(is.na(ci)))
	expect_identical(names(ci), expected)
})
