# v1.0.6-TODO-76: two separation gaps left by v1.0.6-TODO-72.
# (1) InferenceOrdinalKKGEE has its own ordinal GEE dispatch, so the TODO-118 check
#     never ran: with every treated subject in the top category its asymptotic CI
#     was (21.33, 25.80) and p ~ 1e-95, silently. Now it warns once
#     (edi_logistic_separation_warning) and the asymptotic p-value / CI are NA.
# (2) The KK GEE jackknife on a separated design returned finite nonsense
#     (incidence: jackknife estimate -384, SE 434, p 0.38) with no warning. The
#     jackknife driver now returns NA (reason "jackknife_full_data_separation")
#     with a warning when the full-data fit is separated.
# Point estimates (compute_estimate()) are unchanged throughout.
# v1.1.0-TODO-294 TODO-24 (DECISION-v1.1.0-TODO-294ag, owner 2026-12-16): with the
# native ordinal GEE, the separated ordinal fixture below (every treated subject in
# the top category) makes the pairs' response table perfectly ordered, so the local
# odds ratio is infinite and the fit is refused: the estimate itself is NA with
# reason ordinal_kk_gee_association_infinite (one edi_nonestimable_estimate_warning),
# instead of a diverged finite estimate with a separation warning.

make_kk14_design_122 = function(response_type, y_fun, n = 40, seed = 1) {
	set.seed(seed)
	des = DesignSeqOneByOneKK14$new(n = n, response_type = response_type, verbose = FALSE)
	for (i in seq_len(n)) des$add_one_subject_to_experiment_and_assign(data.frame(x1 = rnorm(1), x2 = rnorm(1)))
	des$add_all_subject_responses(y_fun(des$get_w()))
	des
}

collect_warnings_122 = function(expr) {
	classes = character()
	messages = character()
	value = withCallingHandlers(expr, warning = function(w) {
		classes <<- c(classes, class(w)[1L])
		messages <<- c(messages, conditionMessage(w))
		invokeRestart("muffleWarning")
	})
	list(value = value, classes = classes, messages = messages)
}

separated_ordinal_y = function(w) ifelse(w == 1, 4, sample(1:4, length(w), replace = TRUE))

test_that("ordinal GEE retains Wald inference with an extreme fitted cumulative logit", {
	skip_if_not_installed("nbpMatching")
	skip_if_not_installed("ordinal")
	set.seed(1)
	n = 100L
	x = rnorm(n)
	x[n] = 35
	des = DesignFixedBinaryMatch$new(n = n, response_type = "ordinal", verbose = FALSE)
	des$add_all_subjects_to_experiment(data.frame(x = x))
	des$assign_w_to_all_subjects()
	w = des$get_w()
	y = as.integer(cut(0.9 * x + 0.35 * w + rlogis(n), c(-Inf, -0.7, 0.9, Inf)))
	des$add_all_subject_responses(y)
	ref = ordinal::clm(ordered(y) ~ w + x)
	expect_identical(ref$convergence$code, 0L)
	expect_lt(max(abs(stats::coef(ref))), 5)
	inf = InferenceOrdinalKKGEE$new(des, verbose = FALSE)
	private = inf$.__enclos_env__$private
	fit = private$fit_ordinal_gee_mod_with_fallback()
	expect_gt(max(abs(fit$linear.predictors)), stats::qlogis(1 - 1e-8))
	expect_false(EDI:::edi_ordinal_cumulative_data_separated(cbind(w, x), y))
	expect_true(EDI:::edi_ordinal_cumulative_data_separated(cbind(w, x),
		ifelse(w == 1, 3L, rep(1:2, length.out = n))))
	ci = NULL
	expect_no_warning(ci <- edi_test_removed_method(inf, "compute_asymp_confidence_interval")(), class = "edi_logistic_separation_warning")
	expect_true(all(is.finite(ci)))
	expect_true(is.finite(edi_test_removed_method(inf, "compute_asymp_two_sided_pval")()))
})

test_that("InferenceOrdinalKKGEE refuses the fit with a recorded reason when the pairs' responses are perfectly ordered", {
	des = make_kk14_design_122("ordinal", separated_ordinal_y)
	expect_true(all(des$get_y()[des$get_w() == 1] == 4))
	inf = InferenceOrdinalKKGEE$new(des)
	res = collect_warnings_122(list(
		est = inf$compute_estimate(),
		p = edi_test_removed_method(inf, "compute_asymp_two_sided_pval")(),
		ci = edi_test_removed_method(inf, "compute_asymp_confidence_interval")(),
		est2 = inf$compute_estimate()
	))
	expect_identical(sum(res$classes == "edi_nonestimable_estimate_warning"), 1L)
	expect_true(any(grepl("ordinal_kk_gee_association_infinite", res$messages, fixed = TRUE)))
	expect_false("edi_logistic_separation_warning" %in% res$classes)
	expect_true(is.na(res$value$est))
	expect_true(is.na(res$value$est2))
	expect_true(is.na(res$value$p))
	expect_true(all(is.na(res$value$ci)))
	expect_true(inf$is_nonestimable("estimate"))
	expect_identical(inf$.__enclos_env__$private$cached_values$nonestimable_reason, "ordinal_kk_gee_association_infinite")
	# randomization: every draw has the same pairs' responses, so the observed statistic is NA too
	p_rand = suppressWarnings(inf$compute_pval(procedure = edi_randomization(r = 19L)))
	expect_true(is.na(as.numeric(p_rand)))
})

test_that("InferenceOrdinalKKGEE gives no separation warning and finite Wald results on ordinary data", {
	des = make_kk14_design_122("ordinal", function(w) sample(1:4, length(w), replace = TRUE), seed = 2)
	inf = InferenceOrdinalKKGEE$new(des)
	res = collect_warnings_122(list(p = edi_test_removed_method(inf, "compute_asymp_two_sided_pval")(), ci = edi_test_removed_method(inf, "compute_asymp_confidence_interval")()))
	expect_false("edi_logistic_separation_warning" %in% res$classes)
	expect_true(is.finite(res$value$p))
	expect_true(all(is.finite(res$value$ci)))
})

test_that("KK GEE jackknife returns NA with a reason when the full-data fit is separated", {
	skip_if_not_installed("geepack")
	des = make_kk14_design_122("incidence", function(w) ifelse(w == 1, 1, rbinom(length(w), 1, 0.4)))
	inf = InferenceIncidKKGEE$new(des)
	jk = edi_wald(se = edi_jackknife())
	res = collect_warnings_122(list(
		p = inf$compute_pval(procedure = jk),
		ci = inf$compute_ci(procedure = jk),
		jest = inf$compute_estimate(estimate_type = "jackknife_bc", procedure = edi_jackknife()),
		est = inf$compute_estimate()
	))
	expect_true(is.na(res$value$p))
	expect_true(all(is.na(res$value$ci)))
	expect_true(is.na(res$value$jest))
	# DECISION-v1.1.0-TODO-302: no geepack fallback; the separated C++ fit's estimate is NA (it was ~50).
	expect_true(is.na(res$value$est))
	# one separation warning for the object, plus one NA warning per jackknife call
	expect_identical(sum(res$classes == "edi_logistic_separation_warning"), 1L)
	na_msgs = res$messages[res$classes == "edi_procedure_na_warning"]
	expect_length(na_msgs, 3L)
	expect_true(all(grepl("jackknife_full_data_separation", na_msgs, fixed = TRUE)))

	# a fresh object asked only for the jackknife still sees the separation
	inf2 = InferenceIncidKKGEE$new(des)
	res2 = collect_warnings_122(inf2$compute_pval(procedure = jk))
	expect_true(is.na(res2$value))
	expect_identical(sum(res2$classes == "edi_logistic_separation_warning"), 1L)
	expect_true(any(grepl("jackknife_full_data_separation", res2$messages, fixed = TRUE)))
})

test_that("InferenceOrdinalKKGEE estimate-only and SE paths agree on the refusal", {
	des = make_kk14_design_122("ordinal", separated_ordinal_y)
	inf = InferenceOrdinalKKGEE$new(des)
	est = suppressWarnings(inf$compute_estimate(estimate_only = TRUE))
	expect_true(is.na(est))
	res = collect_warnings_122(edi_test_removed_method(inf, "compute_asymp_two_sided_pval")())
	expect_true(is.na(res$value))
	expect_false("edi_logistic_separation_warning" %in% res$classes)
	expect_identical(inf$.__enclos_env__$private$cached_values$nonestimable_reason, "ordinal_kk_gee_association_infinite")
})

test_that("InferenceOrdinalKKGEE jackknife returns NA with a reason when the full fit is refused", {
	des = make_kk14_design_122("ordinal", separated_ordinal_y)
	inf = InferenceOrdinalKKGEE$new(des)
	res = collect_warnings_122(edi_test_removed_method(inf, "compute_jackknife_wald_two_sided_pval")())
	expect_true(is.na(res$value))
	expect_true(any(grepl("jackknife_original_estimate_unavailable|ordinal_kk_gee_association_infinite", res$messages)))
})

test_that("InferenceOrdinalKKGEE bootstrap and jackknife treat refused replicates as NA fits", {
	# Pairs' responses perfectly ordered (L shape) except one pair: the full fit is
	# available, but leave-one-pair-out / resampled data without that pair are refused.
	set.seed(5)
	n = 40L
	des = DesignFixedBinaryMatch$new(n = n, response_type = "ordinal", verbose = FALSE)
	des$add_all_subjects_to_experiment(data.frame(x1 = rnorm(n)))
	des$assign_w_to_all_subjects()
	w = des$get_w()
	gid = EDI:::kk_glmm_group_ids(des$.__enclos_env__$private$m, n)
	y = ifelse(w == 1, 4L, sample(1:3, n, replace = TRUE))
	first_pair = which(gid == min(gid[duplicated(gid)]))
	y[first_pair] = c(1L, 2L)
	des$add_all_subject_responses(y)
	inf = InferenceOrdinalKKGEE$new(des, verbose = FALSE)
	expect_true(is.finite(suppressWarnings(inf$compute_estimate())))
	reps = suppressWarnings(inf$.__enclos_env__$private$jackknife_replicates_private())
	expect_true(anyNA(reps))
	expect_true(any(is.finite(reps)))
	ci = suppressWarnings(inf$compute_ci(procedure = edi_bootstrap(B = 39L)))
	expect_length(as.numeric(ci), 2L)
})

test_that("KK GEE jackknife is unaffected on ordinary data, and the Poisson KK GEE never reports separation", {
	skip_if_not_installed("geepack")
	des = make_kk14_design_122("incidence", function(w) rbinom(length(w), 1, ifelse(w == 1, 0.6, 0.4)))
	inf = InferenceIncidKKGEE$new(des)
	res = collect_warnings_122(edi_test_removed_method(inf, "compute_jackknife_wald_two_sided_pval")())
	expect_false("edi_logistic_separation_warning" %in% res$classes)
	expect_false(any(grepl("jackknife_full_data_separation", res$messages, fixed = TRUE)))
	expect_false(isTRUE(inf$.__enclos_env__$private$jackknife_full_fit_is_separated()))

	des_c = make_kk14_design_122("count", function(w) rpois(length(w), ifelse(w == 1, 4, 2)))
	inf_c = InferenceCountPoissonKKGEE$new(des_c)
	expect_false(isTRUE(inf_c$.__enclos_env__$private$jackknife_full_fit_is_separated()))
})

test_that("separated cumulative-link data retain finite LR p-values but refuse Wald inference", {
	set.seed(7)
	n = 30L
	des = DesignFixedBernoulli$new(n = n, response_type = "ordinal", seed = 7)
	des$add_all_subjects_to_experiment(data.frame(x1 = rnorm(n)))
	des$assign_w_to_all_subjects()
	des$add_all_subject_responses(ifelse(des$get_w() == 1, 1L, sample(1:5, n, TRUE)))
	inf = InferenceOrdinalPropOddsRegr$new(des)
	expect_warning(suppressWarnings(ci <- edi_test_removed_method(inf, "compute_asymp_confidence_interval")(),
		classes = "edi_wald_unavailable_warning"), class = "edi_logistic_separation_warning")
	expect_true(all(is.na(ci)))
	expect_warning(p <- edi_test_removed_method(inf, "compute_asymp_two_sided_pval")(), class = "edi_wald_unavailable_warning")
	expect_true(is.na(p))
	expect_warning(lr_ci <- edi_test_removed_method(inf, "compute_lik_ratio_confidence_interval")(), class = "edi_procedure_na_warning")
	expect_true(all(is.na(lr_ci)))
	expect_lt(edi_test_removed_method(inf, "compute_lik_ratio_two_sided_pval")(), 1e-5)
})
