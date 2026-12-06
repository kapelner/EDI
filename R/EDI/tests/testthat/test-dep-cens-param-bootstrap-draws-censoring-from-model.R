# v1.0.7-TODO-216: InferenceSurvivalDepCensTransformRegr's parametric bootstrap must draw
# every unit's censoring time C from the fitted bivariate log-normal. It used to keep the
# observed censoring time of each unit censored in the data (C_use = ifelse(dead == 0,
# y_obs, C_sim)), so a censored unit's simulated time could never exceed its observed
# time, the replicates were not draws from the model being refit, and the bootstrap
# estimate sat about 0.6 bootstrap SD from the point estimate at n = 200 and n = 1000.

dep_cens_capture_draws = function(n = 200L, beta = 0.5, B = 15L, seed = 1L){
	set.seed(seed)
	x1 = rnorm(n); x2 = rnorm(n)
	des = DesignFixedBernoulli$new(n = n, response_type = "survival", verbose = FALSE)
	des$add_all_subjects_to_experiment(data.frame(x1 = x1, x2 = x2))
	des$assign_w_to_all_subjects()
	w = des$get_w()
	z1 = rnorm(n); z2 = 0.5 * z1 + sqrt(1 - 0.25) * rnorm(n)
	T_true = exp(1 + beta * w + 0.5 * x1 + 0.8 * z1)
	C_true = exp(1.5 + 0.3 * x1 + 0.8 * z2)
	y = pmin(T_true, C_true); dead = as.integer(T_true <= C_true)
	des$add_all_subject_responses(
		ys = ifelse(dead == 1L, y, NA),
		y_Ls = ifelse(dead == 1L, NA, y),
		y_Rs = ifelse(dead == 1L, NA, Inf)
	)
	inf = InferenceSurvivalDepCensTransformRegr$new(des, verbose = FALSE)
	inf$num_cores = 1L
	inf$compute_estimate()

	capture_dir = tempfile("dep_cens_draws_")
	old = Sys.getenv("EDI_CAPTURE_DEP_CENS_PARAM_BOOT_DRAW", unset = NA)
	Sys.setenv(EDI_CAPTURE_DEP_CENS_PARAM_BOOT_DRAW = capture_dir)
	on.exit({
		if (is.na(old)) Sys.unsetenv("EDI_CAPTURE_DEP_CENS_PARAM_BOOT_DRAW")
		else Sys.setenv(EDI_CAPTURE_DEP_CENS_PARAM_BOOT_DRAW = old)
		unlink(capture_dir, recursive = TRUE)
	}, add = TRUE)
	set.seed(seed + 1000L)
	suppressWarnings(inf$compute_estimate(estimate_type = "param_bootstrap", procedure = edi_param_bootstrap(statistic = "estimate", B = B)))
	draws = lapply(list.files(capture_dir, full.names = TRUE), readRDS)
	list(y = y, dead = dead, draws = draws)
}

test_that("dep-cens param bootstrap lets a censored unit's simulated time exceed its observed time", {
	skip_on_cran()
	res = dep_cens_capture_draws()
	expect_gt(length(res$draws), 0L)
	censored = which(res$dead == 0L)
	expect_gt(length(censored), 10L)
	# With C fixed at the observed censoring time, y_sim <= y_obs held for every censored
	# unit in every draw. Drawn from the model, many censored units land above it.
	share_above = vapply(res$draws, function(d) mean(d$y_sim[censored] > res$y[censored]), numeric(1))
	expect_true(all(is.finite(share_above)))
	expect_gt(mean(share_above), 0.2)
})

test_that("dep-cens param bootstrap draws come from one joint model, not per-unit observed censoring", {
	skip_on_cran()
	res = dep_cens_capture_draws()
	censored = which(res$dead == 0L)
	events = which(res$dead == 1L)
	# Under the old rule a unit censored in the data could be simulated as an event only
	# when its new T fell below its observed C; units that were events in the data had C
	# drawn from the model. Drawing C for everyone makes the simulated event rate of the
	# two groups depend only on their covariates, so neither group's simulated times are
	# bounded by the observed data.
	max_ratio = vapply(res$draws, function(d) max(d$y_sim[censored] / res$y[censored]), numeric(1))
	expect_true(all(max_ratio > 1))
	expect_true(all(vapply(res$draws, function(d) all(d$event_sim %in% c(0L, 1L)), logical(1))))
	expect_true(all(vapply(res$draws, function(d) length(d$y_sim) == length(res$y), logical(1))))
	expect_gt(length(events), 10L)
})
