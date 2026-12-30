# v1.0.7-TODO-239: the incidence GLM randomization p-value (LogRegr, ProbitRegr,
# ModifiedPoisson) must not depend on whether compute_estimate() ran first. On
# quasi-separated data the full fit stores a near-singular Fisher warm start,
# and the observed-statistic refit started from it blew past the
# reasonableness cap, so the p-value was NA only after a prior estimate.

incid_rand_history_inf = function(cls, X, w, y){
	des = DesignFixedBernoulli$new(n = nrow(X), response_type = "incidence")
	des$add_all_subjects_to_experiment(X)
	des$assign_w_to_all_subjects(w_precomputed = w)
	des$add_all_subject_responses(ys = y)
	cls$new(des, verbose = FALSE)
}

incid_rand_history_data = function(){
	set.seed(1)
	n = 80
	X = data.frame(x1 = rnorm(n), x2 = rnorm(n), x3 = rbinom(n, 1, 0.5))
	w = rep(0:1, n / 2)
	y = as.numeric(w == 0)
	y[sample(which(w == 1 & X$x1 > 0), 1)] = 1
	list(X = X, w = w, y = y)
}

for (cls_name in c("InferenceIncidLogRegr", "InferenceIncidProbitRegr", "InferenceIncidModifiedPoisson")) {
	test_that(paste0(cls_name, ": rand p-value is the same with and without a prior compute_estimate()"), {
		d = incid_rand_history_data()
		cls = get(cls_name)
		fresh = incid_rand_history_inf(cls, d$X, d$w, d$y)
		set.seed(1)
		p_fresh = suppressWarnings(edi_test_removed_method(fresh, "compute_rand_two_sided_pval")(r = 19))

		estimated_first = incid_rand_history_inf(cls, d$X, d$w, d$y)
		suppressWarnings(estimated_first$compute_estimate())
		set.seed(1)
		p_after = suppressWarnings(edi_test_removed_method(estimated_first, "compute_rand_two_sided_pval")(r = 19))

		expect_true(is.finite(p_fresh))
		expect_true(is.finite(p_after))
		expect_equal(p_after, p_fresh)
	})
}

rand_history_boundary_design = function(response_type, matched) {
	set.seed(206L)
	n = 60L
	X = data.frame(x1 = rnorm(n), x2 = rbinom(n, 1, .5))
	des = if (matched) DesignFixedBinaryMatch$new(n = n, response_type = response_type, seed = 3L) else
		DesignFixediBCRD$new(n = n, response_type = response_type, prob_T = .5, seed = 3L)
	des$add_all_subjects_to_experiment(X)
	des$assign_w_to_all_subjects()
	w = des$get_w()
	y = switch(response_type,
		incidence = {
			y = as.numeric(w == 0)
			y[which(w == 0)[1:3]] = 0
			y
		},
		count = ifelse(w == 1, 0, rpois(n, exp(.5 + .3 * X$x1))),
		ordinal = {
			y = ifelse(w == 1, 1L, sample(1:4, n, replace = TRUE))
			y[which(w == 1)[1L]] = 2L
			y
		},
		proportion = {
			y = rbeta(n, 2, 3)
			y[w == 1] = 0
			y[which(w == 1)[1:4]] = .1
			y[which(w == 0)[1:8]] = 1
			y
		}
	)
	des$add_all_subject_responses(y)
	des
}

for (case in list(
	c("InferenceIncidKKModifiedPoisson", "incidence", TRUE),
	c("InferenceCountRobustPoisson", "count", FALSE),
	c("InferenceOrdinalGCompMeanDiff", "ordinal", FALSE),
	c("InferenceOrdinalCloglogRegr", "ordinal", FALSE),
	c("InferenceOrdinalCauchitRegr", "ordinal", FALSE),
	c("InferenceOrdinalAdjCatLogitRegr", "ordinal", FALSE),
	c("InferencePropZeroOneInflatedBetaRegr", "proportion", FALSE)
)) {
	test_that(paste(case[1L], "boundary-data randomization agrees with and without a prior estimate"), {
		des = rand_history_boundary_design(case[2L], as.logical(case[3L]))
		gen = get(case[1L])
		run = function(estimate_first) {
			inf = gen$new(des)
			inf$num_cores = 1L
			inf$set_seed(19L)
			if (estimate_first) suppressWarnings(inf$compute_estimate())
			p = suppressWarnings(edi_test_removed_method(inf, "compute_rand_two_sided_pval")(r = 19L, show_progress = FALSE))
			private = inf$.__enclos_env__$private
			statistic = suppressWarnings(private$compute_treatment_estimate_during_randomization_inference())
			c(p = p, statistic = statistic)
		}
		fresh = run(FALSE)
		expect_true(all(is.finite(fresh)))
		expect_equal(run(TRUE), fresh, tolerance = 1e-6)
	})
}

# The treated arm has no events, so the treatment separates the counts and the GLMM has no finite
# estimate (v1.0.7-TODO-287): the refit statistic is NA with or without a prior estimate, and the
# score statistic, which needs only the null fit, still gives the same p-value either way.
test_that("InferenceCountKKGLMM separated-data randomization agrees with and without a prior estimate", {
	des = rand_history_boundary_design("count", TRUE)
	run = function(estimate_first, statistic) {
		inf = InferenceCountKKGLMM$new(des)
		inf$num_cores = 1L
		inf$set_seed(19L)
		if (estimate_first) suppressWarnings(inf$compute_estimate())
		suppressWarnings(as.numeric(inf$compute_pval(procedure = edi_randomization(r = 19L, statistic = statistic))))
	}
	expect_true(is.na(run(FALSE, "estimate")))
	expect_true(is.na(run(TRUE, "estimate")))
	fresh = run(FALSE, "score")
	expect_true(is.finite(fresh))
	expect_equal(run(TRUE, "score"), fresh)
})
