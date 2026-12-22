# v1.0.7-TODO-182: the v1.0.5 release-cut results audit found compute_rand_confidence_interval(custom) covering 0%
# on count and proportion classes. The harness at that commit (f4eb9cd2) ran the custom-statistic CI, a mean
# difference, for every response type and scored it against the class's estimand (a log rate ratio, a logit
# effect), so the interval was on a different scale from the truth. InferenceRandCustom now refuses the
# randomization CI for count and proportion responses (its search would invert a log / logit shift, not the mean
# difference the statistic measures), and comprehensive_tests.R runs the custom CI for continuous and survival
# only (07b4e391). This pins the refusal and the continuous interval.

rand_custom_mean_diff = function(y, w, dead) {
	mean(y[w == 1L]) - mean(y[w == 0L])
}

rand_custom_fixture = function(response_type, n = 40L) {
	set.seed(1)
	X = data.frame(x = rnorm(n))
	des = DesignFixedBernoulli$new(n = n, response_type = response_type, verbose = FALSE)
	des$add_all_subjects_to_experiment(X)
	des$assign_w_to_all_subjects()
	w = des$get_w()
	y = switch(response_type,
		count = rpois(n, exp(0.5 + 0.4 * w)),
		proportion = plogis(0.4 * w + rnorm(n, 0, 0.5)),
		continuous = 0.4 * w + rnorm(n))
	des$add_all_subject_responses(y)
	InferenceRandCustom$new(des, custom_randomization_statistic_function = rand_custom_mean_diff, verbose = FALSE)
}

test_that("the custom-statistic randomization CI is refused for count and proportion responses", {
	for (rt in c("count", "proportion")) {
		inf = rand_custom_fixture(rt)
		expect_false(isTRUE(inf$supports("randomization_ci")[["randomization_ci"]]), info = rt)
		expect_error(inf$compute_ci(procedure = edi_randomization(r = 99L), control = edi_control(show_progress = FALSE)),
			paste0("not supported for InferenceRandCustom with ", rt, " responses"), info = rt)
	}
})

test_that("the custom-statistic randomization CI still runs for continuous responses", {
	inf = rand_custom_fixture("continuous")
	expect_true(isTRUE(inf$supports("randomization_ci")[["randomization_ci"]]))
	ci = as.numeric(inf$compute_ci(procedure = edi_randomization(r = 99L), control = edi_control(show_progress = FALSE)))
	expect_length(ci, 2L)
	expect_true(all(is.finite(ci)) && ci[1] < ci[2])
})
