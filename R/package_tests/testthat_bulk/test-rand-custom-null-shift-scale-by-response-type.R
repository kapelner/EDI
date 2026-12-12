library(testthat)
library(EDI)

# v1.0.6-TODO-207 (audit ids ds-custom-statistic-44358267779-f1, -f5, -f6):
# InferenceRandCustom's fast randomization path re-added the null shift to every
# draw additively (y + delta * w), although y_delta had delta removed on the
# transform_responses scale (log for count/survival, logit for proportion under
# the default "none" mapping of compute_rand_two_sided_pval()). Its nonzero-delta
# reference distributions matched no sharp null, and its survival randomization
# CI fed log times to the user's statistic. The fast path now re-applies delta
# with the base class's shift_randomization_responses(), and the survival CI
# inverts the class's own p-value (log shift of the raw times).
#
# A custom statistic that reproduces a built-in class's statistic must now give
# that class's draws, p-values and survival CI.

rand_custom_shift_fixture = function(response_type, seed = 5L, n = 60L, positive_counts = FALSE) {
	set.seed(seed)
	X = data.frame(x1 = rnorm(n))
	d = DesignFixedBernoulli$new(n = n, response_type = response_type, verbose = FALSE)
	d$add_all_subjects_to_experiment(X)
	d$assign_w_to_all_subjects()
	w = d$get_w()
	if (response_type == "survival") {
		et = rexp(n, exp(-0.7 * w))
		fu = runif(n, 0.5, 3)
		cz = et > fu
		d$add_all_subject_responses(ys = ifelse(cz, NA, et), y_Ls = ifelse(cz, fu, NA), y_Rs = ifelse(cz, Inf, NA))
	} else if (response_type == "count") {
		y = rpois(n, exp(1 + 0.5 * w))
		if (positive_counts) y = pmax(1L, y)
		d$add_all_subject_responses(y)
	} else if (response_type == "proportion") {
		d$add_all_subject_responses(plogis(rnorm(n, 0.5 * w)))
	} else {
		d$add_all_subject_responses(1 + X$x1 + w + rnorm(n))
	}
	list(des = d, x1 = X$x1)
}

# Statistics equal to the built-in classes' estimates (treatment coefficient with
# the x1 covariate), and the built-in class each one reproduces.
rand_custom_shift_cases = list(
	survival = list(
		builtin = function() InferenceSurvivalWeibullRegr,
		stat = function(x1) function(y, w, dead) unname(coef(survival::survreg(survival::Surv(y, dead) ~ w + x1, dist = "weibull"))[2]),
		transform = "log",
		tol = 1e-3
	),
	count = list(
		builtin = function() InferenceCountPoisson,
		stat = function(x1) function(y, w, dead) unname(coef(glm(y ~ w + x1, family = poisson))[2]),
		transform = "log",
		tol = 1e-6
	),
	proportion = list(
		builtin = function() InferencePropFractionalLogit,
		stat = function(x1) function(y, w, dead) unname(suppressWarnings(coef(glm(y ~ w + x1, family = quasibinomial)))[2]),
		transform = "logit",
		tol = 1e-6
	)
)

for (response_type in names(rand_custom_shift_cases)) local({
	rt = response_type
	case = rand_custom_shift_cases[[rt]]
	test_that(paste0("InferenceRandCustom nonzero-delta draws and p-values match the built-in class on ", rt), {
		if (rt == "survival") skip_if_not_installed("survival")
		# An explicit log transform requires strictly positive responses.
		fx = rand_custom_shift_fixture(rt, positive_counts = rt == "count")
		b = case$builtin()$new(fx$des)
		cu = InferenceRandCustom$new(fx$des, custom_randomization_statistic_function = case$stat(fx$x1))
		expect_equal(cu$compute_estimate(), b$compute_estimate(), tolerance = case$tol)
		b$set_seed(3)
		perms = b$.__enclos_env__$private$generate_permutations(20L)
		db = edi_test_removed_method(b, "approximate_randomization_distribution_beta_hat_T")(r = 20L, delta = 0.3,
			transform_responses = case$transform, permutations = perms, show_progress = FALSE)
		dc = edi_test_removed_method(cu, "approximate_randomization_distribution_beta_hat_T")(r = 20L, delta = 0.3,
			transform_responses = case$transform, permutations = perms, show_progress = FALSE)
		# Before the fix: max |difference| 0.14 (survival), 0.21 (count); proportion
		# draws left [0, 1] and the statistic errored.
		expect_equal(dc, db, tolerance = case$tol)
		# Default transform_responses = "none" resolves per response type.
		b$set_seed(1)
		cu$set_seed(1)
		expect_equal(
			edi_result_strip(cu$compute_pval(delta = 0.3, procedure = edi_randomization(r = 49L), control = edi_control(show_progress = FALSE))),
			edi_result_strip(b$compute_pval(delta = 0.3, procedure = edi_randomization(r = 49L, statistic = "estimate"), control = edi_control(show_progress = FALSE)))
		)
	})
})

test_that("the default custom count shift preserves zeros and rounds each multiplicative step", {
	fx = rand_custom_shift_fixture("count")
	y = fx$des$get_y()
	y[1L] = 0L
	fx$des$add_all_subject_responses(y)
	w = fx$des$get_w()
	delta = 0.6
	stat = function(y, w, dead) mean(y[w == 1]) - mean(y[w == 0])
	inf = InferenceRandCustom$new(fx$des, custom_randomization_statistic_function = stat)
	set.seed(38)
	draws = replicate(30L, sample(w))
	null_counts = round(y / exp(delta * w))
	reference = apply(draws, 2L, function(assignment) {
		stat(round(null_counts * exp(delta * assignment)), assignment, NULL)
	})
	observed = stat(y, w, NULL)
	expected = min(1, 2 * (1 + min(sum(reference >= observed), sum(reference <= observed))) / (length(reference) + 1))
	# v1.1.0-TODO-299 Phase 4 item R2 (DECISION-v1.1.0-TODO-299t (c)): no `shift` argument; the count estimand's
	# shift is the zero-preserving multiplicative one (1.0.x refused an explicit transform_responses = "log" on a zero
	# count; the rand_shift_domain predicate allows zeros for a count multiplicative shift).
	p = edi_result_strip(inf$compute_pval(delta = delta,
		procedure = edi_randomization(r = ncol(draws), permutations = draws), control = edi_control(show_progress = FALSE)))
	expect_equal(p, expected)
	expect_true(get("rand_shift_domain", envir = EDI:::EDI_UNIFIED_PREDICATES)$fn(inf, "multiplicative"))
})

test_that("custom count and proportion randomization CIs explain the estimand-scale refusal", {
	topics = c(count = "InferenceCountPoisson", proportion = "InferencePropFractionalLogit")
	for (response_type in names(topics)) {
		fx = rand_custom_shift_fixture(response_type)
		stat = function(y, w, dead) mean(y[w == 1]) - mean(y[w == 0])
		inf = InferenceRandCustom$new(fx$des, custom_randomization_statistic_function = stat)
		expect_error(
			inf$compute_ci(procedure = edi_randomization(r = 41L), control = edi_control(show_progress = FALSE)),
			paste0("InferenceRandCustom with ", response_type, " responses: .*raw response scale.*[?]", topics[[response_type]])
		)
	}
})

test_that("InferenceRandCustom survival randomization CI matches the built-in Weibull class", {
	skip_if_not_installed("survival")
	fx = rand_custom_shift_fixture("survival")
	case = rand_custom_shift_cases$survival
	b = case$builtin()$new(fx$des)
	cu = InferenceRandCustom$new(fx$des, custom_randomization_statistic_function = case$stat(fx$x1))
	# The CI evaluates the statistic on raw times (it used to see log times, where
	# survreg fails on the negative values).
	seen_min = Inf
	cu_watch = InferenceRandCustom$new(fx$des, custom_randomization_statistic_function = function(y, w, dead) {
		seen_min <<- min(seen_min, y)
		mean(log(y[w == 1])) - mean(log(y[w == 0]))
	})
	cu_watch$set_seed(1)
	ci_watch = cu_watch$compute_ci(procedure = edi_randomization(r = 39L), control = edi_control(show_progress = FALSE))
	expect_true(all(is.finite(ci_watch)))
	expect_gt(seen_min, 0)
	b$set_seed(1)
	cu$set_seed(1)
	ci_b = edi_result_strip(b$compute_ci(procedure = edi_randomization(r = 49L, pval_epsilon = 0.0005, statistic = "estimate"), control = edi_control(show_progress = FALSE)))
	ci_c = edi_result_strip(cu$compute_ci(procedure = edi_randomization(r = 49L, pval_epsilon = 0.0005), control = edi_control(show_progress = FALSE)))
	expect_true(all(is.finite(ci_c)))
	# The p-value is a step function of delta, so the two bisections can stop at
	# different points inside the same flat region.
	expect_equal(unname(ci_c), unname(ci_b), tolerance = 0.01)
})

test_that("InferenceRandCustom continuous \"none\" stays an additive shift", {
	fx = rand_custom_shift_fixture("continuous")
	md = function(y, w, dead) mean(y[w == 1]) - mean(y[w == 0])
	cu = InferenceRandCustom$new(fx$des, custom_randomization_statistic_function = md)
	priv = cu$.__enclos_env__$private
	cu$set_seed(2)
	perms = priv$generate_permutations(15L)
	y = priv$y
	w = priv$w
	expected = vapply(seq_len(ncol(perms$w_mat)), function(j) {
		wj = perms$w_mat[, j]
		md(y - 0.5 * w + 0.5 * wj, wj, NULL)
	}, numeric(1L))
	got = resampled_draws(cu$compute_pval(delta = 0.5, procedure = edi_randomization(r = 15L, permutations = perms), control = edi_control(show_progress = FALSE)))
	expect_equal(got, expected, tolerance = 1e-12)
	# Pinned values from before the fix (same seed and r). v1.2.0-TODO-207: no draw is as extreme,
	# so the smallest two-sided value 2 / (99 + 1); before the observed draw was counted it was 2 / 99.
	cu$set_seed(1)
	expect_equal(edi_result_strip(cu$compute_pval(delta = 0.5, procedure = edi_randomization(r = 99L), control = edi_control(show_progress = FALSE))), 2 / 100, tolerance = 1e-12)
})
