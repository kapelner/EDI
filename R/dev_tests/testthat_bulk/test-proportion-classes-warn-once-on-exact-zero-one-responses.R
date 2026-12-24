library(testthat)
library(EDI)

# v1.0.7-TODO-151: beta regression squeezes, and quantile regression on the logit scale replaces, responses of exactly
# 0 or 1. Each says so once, when the object is built, with the counts and with classes that take such responses.

exact_zero_one_design = function(kk = FALSE, n = 40L, n_zero = 3L, n_one = 2L, seed = 11L) {
	set.seed(seed)
	x1 = rnorm(n)
	des = (if (kk) DesignFixedBinaryMatch else DesignFixediBCRD)$new(n = n, response_type = "proportion", verbose = FALSE)
	des$add_all_subjects_to_experiment(data.frame(x1 = x1))
	des$assign_w_to_all_subjects()
	y = plogis(0.5 * des$get_w() + 0.4 * x1 + rlogis(n))
	at = sample.int(n, n_zero + n_one)
	y[at] = rep(0:1, c(n_zero, n_one))
	des$add_all_subject_responses(y)
	des
}

collect_warnings = function(expr) {
	msgs = character()
	value = withCallingHandlers(expr, warning = function(w) {
		msgs <<- c(msgs, conditionMessage(w))
		invokeRestart("muffleWarning")
	})
	list(value = value, exact = grep("exact 0", msgs, value = TRUE))
}

cases = list(
	list(cls = "InferencePropBetaRegr", kk = FALSE, counts = "3 exact 0 responses and 2 exact 1 responses",
		alternatives = c("InferencePropFractionalLogit", "InferencePropZeroOneInflatedBetaRegr")),
	list(cls = "InferencePropQuantileRegr", kk = FALSE, counts = "3 exact 0 and 2 exact 1 responses",
		alternatives = c("InferencePropFractionalLogit", "InferencePropGCompMeanDiff")),
	list(cls = "InferencePropKKQuantileRegrOneLik", kk = TRUE, counts = "3 exact 0 and 2 exact 1 responses",
		alternatives = c("InferencePropKKGEE", "InferencePropKKGLMM")),
	list(cls = "InferencePropKKQuantileRegrIVWC", kk = TRUE, counts = "3 exact 0 and 2 exact 1 responses",
		alternatives = c("InferencePropKKGEE", "InferencePropKKGLMM"))
)

for (case in cases) local({
	case = case
	test_that(paste(case$cls, "warns once at construction, never in fits, copies or resampling refits"), {
		if (grepl("Quantile", case$cls)) skip_if_not_installed("quantreg")
		generator = get(case$cls, envir = asNamespace("EDI"))
		built = collect_warnings(generator$new(exact_zero_one_design(case$kk)))
		expect_length(built$exact, 1L)
		expect_match(built$exact, case$counts, fixed = TRUE)
		for (alternative in case$alternatives) expect_match(built$exact, alternative, fixed = TRUE)
		expect_false(grepl("[^ -~]", built$exact)) # ASCII, so it prints in any locale
		inf = built$value
		inf$num_cores = 1L
		inf$set_seed(1)
		later = collect_warnings({
			inf$compute_estimate()
			inf$compute_ci()
			inf$compute_pval()
			inf$compute_ci(procedure = edi_bootstrap(type = "percentile", B = 49))
			inf$compute_pval(procedure = edi_randomization(r = 19))
			inf$compute_pval(procedure = edi_rand_bootstrap(B = 19))
			inf$duplicate()$compute_estimate()
		})
		expect_true(is.finite(later$value))
		expect_length(later$exact, 0L)
	})

	test_that(paste(case$cls, "is silent when every response is inside (0, 1)"), {
		if (grepl("Quantile", case$cls)) skip_if_not_installed("quantreg")
		generator = get(case$cls, envir = asNamespace("EDI"))
		expect_length(collect_warnings(generator$new(exact_zero_one_design(case$kk, n_zero = 0L, n_one = 0L)))$exact, 0L)
	})

	test_that(paste("the classes", case$cls, "points to fit the same exact 0 / 1 responses without that warning"), {
		for (alternative in case$alternatives) {
			fit = collect_warnings({
				inf = get(alternative, envir = asNamespace("EDI"))$new(exact_zero_one_design(case$kk))
				inf$compute_estimate()
			})
			expect_true(is.finite(fit$value), info = alternative)
			expect_length(fit$exact, 0L)
		}
	})
})

test_that("the quantile warning names tau", {
	skip_if_not_installed("quantreg")
	built = collect_warnings(InferencePropQuantileRegr$new(exact_zero_one_design(), tau = 0.1))
	expect_match(built$exact, "tau = 0.1 quantile", fixed = TRUE)
})

test_that("InferenceSuite keeps the warning on the class's rows and does not raise it itself", {
	skip_if_not_installed("quantreg")
	suite = InferenceSuite$new(exact_zero_one_design())
	utils::capture.output(run <- collect_warnings(suite$run_all_inference(
		screen = TRUE, plots = FALSE, num_cores = 1L, procedures = list(edi_wald()),
		quantities = c("estimate", "pval"), max_secs_per_class = 60)))
	expect_length(run$exact, 0L)
	rows = run$value$results
	for (cls in c("InferencePropBetaRegr", "InferencePropQuantileRegr")) {
		expect_true(any(grepl("exact 0", rows$warnings[rows$inference_class == cls])), info = cls)
	}
})
