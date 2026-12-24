# v1.0.7-TODO-284: compute_ci(edi_randomization(statistic = "estimate", permutations = )) inverts the test on the
# caller's assignments. It used to drop them silently and draw the design's own. Checked: the OLS interval against a
# brute-force inversion with lm() refits on the supplied draws, two different sets of draws in every class that offers
# the interval, the accepted forms of `permutations`, and the refusals.

supplied_draws_pval <- function(delta, y, w, x, W) {
	refit <- function(yy, ww) unname(coef(lm(yy ~ ww + x))[2L])
	observed <- refit(y, w)
	draws <- vapply(seq_len(ncol(W)), function(b) refit(y - delta * w + delta * W[, b], W[, b]), numeric(1L))
	min(1, 2 * (1 + min(sum(draws >= observed), sum(draws <= observed))) / (1 + ncol(W)))
}

test_that("the OLS interval is the inversion of the test on the supplied draws", {
	set.seed(2)
	n <- 40L; x <- rnorm(n); w <- rep(0:1, n / 2L); y <- x + w + rnorm(n)
	des <- DesignFixediBCRD$new(n = n, response_type = "continuous", verbose = FALSE)
	des$add_all_subjects_to_experiment(data.frame(x = x))
	des$overwrite_all_subject_assignments(w)
	des$add_all_subject_responses(y)
	set.seed(1)
	intervals <- lapply(1:2, function(i) {
		W <- replicate(99L, sample(w))
		ci <- as.numeric(InferenceContinOLS$new(des, verbose = FALSE)$compute_ci(procedure =
			edi_randomization(r = 99, seed = 5, statistic = "estimate", pval_epsilon = 1e-4, permutations = list(w_mat = W))))
		p <- function(delta) supplied_draws_pval(delta, y, w, x, W)
		expect_lt(p(ci[1L] - 0.005), 0.05)
		expect_gte(p(ci[1L] + 0.005), 0.05)
		expect_gte(p(ci[2L] - 0.005), 0.05)
		expect_lt(p(ci[2L] + 0.005), 0.05)
		# a matrix and a list of draws are the same draws
		for (form in list(W, lapply(seq_len(ncol(W)), function(b) list(w = W[, b])))) {
			expect_equal(as.numeric(InferenceContinOLS$new(des, verbose = FALSE)$compute_ci(procedure =
				edi_randomization(r = 99, seed = 5, statistic = "estimate", pval_epsilon = 1e-4, permutations = form))), ci, tolerance = 1e-8)
		}
		ci
	})
	expect_gt(max(abs(intervals[[1L]] - intervals[[2L]])), 0.01)
})

test_that("supplied draws that do not fit the call are an error, not a result", {
	inf <- unified_api_fixture_object("InferenceContinOLS")
	w <- as.numeric(inf$.__enclos_env__$private$w)
	W <- replicate(60L, sample(w))
	expect_error(inf$compute_ci(procedure = edi_randomization(r = 61, statistic = "estimate", permutations = W)), "at least r = 61")
	expect_error(inf$compute_ci(procedure = edi_randomization(r = 60, statistic = "estimate", permutations = W[-1L, ])), "rows")
	expect_error(edi_rand_bootstrap(permutations = W), class = "edi_invalid_argument")
})

# 60 assignments that keep the treated count within each matched pair and among the unmatched subjects
matched_draws <- function(inf, seed) {
	private <- inf$.__enclos_env__$private
	group <- private$m
	group <- if (is.null(group)) rep(0, private$n) else ifelse(is.na(group), 0, group)
	set.seed(seed)
	replicate(60L, stats::ave(as.numeric(private$w), group, FUN = function(v) v[sample.int(length(v))]))
}

test_that("other estimators, responses and matched designs honour the supplied draws", {
	skip_on_cran()
	for (class_name in c("InferenceAllSimpleAverageDiff", "InferenceContinKKOLSOneLik", "InferenceCountPoisson",
			"InferencePropFractionalLogit", "InferenceSurvivalWeibullRegr")) {
		interval <- function(seed) {
			inf <- unified_api_fixture_object(class_name)
			as.numeric(suppressWarnings(suppressMessages(inf$compute_ci(procedure = edi_randomization(r = 60, seed = 5,
				statistic = "estimate", permutations = list(w_mat = matched_draws(inf, seed)), on_search_failure = "na")))))
		}
		first <- interval(1L)
		expect_true(all(is.finite(first)), info = class_name)
		expect_identical(interval(1L), first, info = class_name)
		expect_gt(max(abs(interval(2L) - first)), 1e-3)
	}
})

test_that("no class can drop the supplied draws silently", {
	drops <- character()
	for (class_name in names(EDI:::EDI_UNIFIED_CLASS_SUPPORT)) {
		if (!("randomization_ci" %in% EDI:::get_effective_capabilities(class_name))) next
		inf <- unified_api_fixture_object(class_name)
		if (is.null(inf) || "permutations" %in% names(formals(EDI:::edi_procedure_impl(inf, "randomization:ci")))) next
		drops <- c(drops, class_name)
		if (identical(inf$get_response_type(), "incidence")) next # no randomization interval at all
		expect_error(inf$compute_ci(procedure = edi_randomization(r = 60, statistic = EDI:::edi_unified_randomization_statistic(inf),
			permutations = matched_draws(inf, 1L))), class = "edi_unsupported_procedure", info = class_name)
	}
	expect_setequal(drops, c("InferenceContinKKQuantileRegrIVWC", "InferencePropKKQuantileRegrIVWC"))
})
