# v1.1.0-TODO-299 (unified_procedure_api.md §4a, §4b, §6; Phase 2 family (c)): edi_randomization() and
# edi_rand_bootstrap(): `shift` resolution and domain refusals (DECISION-v1.1.0-TODO-299k / -299l),
# one-sided bootstrap-randomization p-values (DECISION-v1.1.0-TODO-299a), test_statistic(), the draws a
# result carries, and on_search_failure for the randomization CI (DECISION-v1.1.0-TODO-299o).

# The result's own draws and the fallback procedure reach the result through the verbs' hand-off of
# the family dispatch's `draws` / `procedure_used` (proposed unified_api_verbs.R diff, family (c) report).
family_draws_handoff = function() {
	b = paste(deparse(body(EDI:::edi_unified_verb_compute)), collapse = "\n")
	grepl("out$draws %||%", b, fixed = TRUE)
}
family_spec_handoff = function() {
	b = paste(deparse(body(EDI:::edi_unified_verb)), collapse = "\n")
	grepl("out$procedure_used %||%", b, fixed = TRUE)
}

rand_ols = function() InferenceContinOLS$new(unified_api_fixture_design("continuous"), verbose = FALSE)

test_that("shift = \"auto\" resolves by response type and explicit shifts mean that model", {
	ols = rand_ols()
	r = EDI:::edi_validate_call("pval", ols, list(procedure = edi_randomization(r = 49)))$spec
	expect_identical(r$args$shift, "additive")
	pois = InferenceCountPoisson$new(unified_api_fixture_design("count"), verbose = FALSE)
	expect_identical(EDI:::edi_validate_call("pval", pois, list(procedure = edi_randomization(r = 49)))$spec$args$shift, "multiplicative")
	prop = InferencePropFractionalLogit$new(unified_api_fixture_design("proportion"), verbose = FALSE)
	expect_identical(EDI:::edi_validate_call("pval", prop, list(procedure = edi_rand_bootstrap(B = 49)))$spec$args$shift, "logit")
	# auto = the 1.0.x p-value's own resolution (log for counts); explicit "multiplicative" is the same model
	old = pois$duplicate(); old$set_seed(2L)
	p_old = old$compute_rand_two_sided_pval(r = 49, delta = 0.2, show_progress = FALSE)
	p_auto = pois$compute_pval(delta = 0.2, procedure = edi_randomization(r = 49, seed = 2L))
	p_mult = pois$compute_pval(delta = 0.2, procedure = edi_randomization(r = 49, seed = 2L, shift = "multiplicative"))
	expect_equal(as.numeric(p_auto), p_old)
	expect_equal(as.numeric(p_mult), p_old)
	# explicit "additive" on a count is the additive shift (1.0.x "none" could not say this on the p-value)
	old2 = pois$duplicate(); old2$set_seed(2L)
	p_add_old = old2$compute_rand_two_sided_pval(r = 49, delta = 0.2, transform_responses = "additive", show_progress = FALSE)
	p_add = pois$compute_pval(delta = 0.2, procedure = edi_randomization(r = 49, seed = 2L, shift = "additive"))
	expect_equal(as.numeric(p_add), p_add_old)
	expect_identical(procedure_used(p_add)$args$shift, "additive")
})

test_that("shift domain checks and the CI scale are registry refusals", {
	ols = rand_ols()
	# continuous responses with non-positive values: no multiplicative shift; outside [0, 1]: no logit
	expect_error(ols$compute_pval(procedure = edi_randomization(r = 49, shift = "multiplicative")), class = "edi_unsupported_procedure")
	expect_error(ols$compute_pval(procedure = edi_rand_bootstrap(B = 49, shift = "logit")), class = "edi_unsupported_procedure")
	expect_true(exists("rand_shift_domain", envir = EDI:::EDI_UNIFIED_PREDICATES))
	# the interval is reported on the response type's scale only
	pois = InferenceCountPoisson$new(unified_api_fixture_design("count"), verbose = FALSE)
	expect_error(pois$compute_ci(procedure = edi_randomization(r = 49, shift = "additive")), class = "edi_unsupported_procedure")
	expect_error(pois$compute_ci(procedure = edi_rand_bootstrap(B = 49, shift = "additive")), class = "edi_unsupported_procedure")
})

test_that("one-sided bootstrap-randomization p-values: signed tails, duality, symmetric type refused", {
	ols = rand_ols()
	for (type in c("percentile", "studentized")) {
		sp = edi_rand_bootstrap(B = 49, seed = 3L, type = type)
		pg = suppressWarnings(ols$compute_pval(alternative = "greater", procedure = sp))
		pl = suppressWarnings(ols$compute_pval(alternative = "less", procedure = sp))
		p2 = suppressWarnings(ols$compute_pval(procedure = sp))
		# (1 + b) / (1 + B) tails: p_greater + p_less = 1 + (mass at the observed statistic, >= 1/(B + 1))
		expect_gte(as.numeric(pg) + as.numeric(pl), 1)
		expect_equal(as.numeric(p2), min(1, 2 * min(as.numeric(pg), as.numeric(pl))))
		# direction consistency: "greater" grows and "less" shrinks as delta passes the estimate
		est = as.numeric(ols$compute_estimate())
		hi = suppressWarnings(ols$compute_pval(delta = est + 2, alternative = "greater", procedure = sp))
		lo = suppressWarnings(ols$compute_pval(delta = est - 2, alternative = "greater", procedure = sp))
		expect_gt(as.numeric(hi), as.numeric(lo))
	}
	expect_error(ols$compute_pval(alternative = "less", procedure = edi_rand_bootstrap(B = 49, type = "symmetric-percentile-t")),
		class = "edi_unsupported_procedure")
	# the old method gives the same one-sided p-value
	o = ols$duplicate(); o$set_seed(3L)
	expect_equal(suppressWarnings(o$compute_rand_bootstrap_two_sided_pval(B = 49, alternative = "greater", show_progress = FALSE)),
		as.numeric(suppressWarnings(ols$compute_pval(alternative = "greater", procedure = edi_rand_bootstrap(B = 49, seed = 3L)))))
})

test_that("test_statistic() and resampled_draws() come from the computation, and a result holds no object", {
	skip_if_not(family_draws_handoff(), "needs the verbs' family-draws hand-off (proposed unified_api_verbs.R diff)")
	ols = rand_ols()
	p = ols$compute_pval(procedure = edi_randomization(r = 49, seed = 3L))
	expect_equal(unname(test_statistic(p)), as.numeric(ols$compute_estimate()))
	o = ols$duplicate(); o$set_seed(3L)
	expect_equal(resampled_draws(p), as.numeric(o$approximate_randomization_distribution_beta_hat_T(r = 49, show_progress = FALSE)))
	expect_false(is.environment(attr(p, "edi_draws")))
	f = tempfile(fileext = ".rds"); saveRDS(p, f)
	expect_lt(file.size(f), 5000)
	# p-value and interval from the same spec and seed share draws (§8)
	ci = ols$compute_ci(procedure = edi_randomization(r = 49, seed = 3L))
	expect_equal(resampled_draws(ci), resampled_draws(p))
	bp = suppressWarnings(ols$compute_pval(procedure = edi_rand_bootstrap(B = 49, seed = 3L)))
	bc = ols$compute_ci(procedure = edi_rand_bootstrap(B = 49, seed = 3L))
	expect_length(resampled_draws(bp), 49L)
	expect_equal(resampled_draws(bc), resampled_draws(bp))
	st = ols$compute_pval(procedure = edi_rand_bootstrap(B = 49, seed = 3L, type = "studentized"))
	expect_named(test_statistic(st), "studentized_pivot")
	expect_length(attr(resampled_draws(st), "se"), 49L)
})

test_that("on_search_failure: fallback names the Wald procedure, na and error as asked; compute_ci only", {
	ols = rand_ols()
	expect_error(ols$compute_pval(procedure = edi_randomization(on_search_failure = "na")), class = "edi_invalid_argument")
	expect_error(edi_randomization(on_search_failure = "maybe"), class = "edi_invalid_argument")
	# r = 5 is below the 10 finite draws a randomization p-value needs, so every p-value of the search is
	# NA and the search cannot bracket the interval.
	fb = suppressMessages(ols$compute_ci(procedure = edi_randomization(r = 5, seed = 1L)))
	expect_true(all(is.finite(as.numeric(fb))))
	expect_match(attr(fb, "diagnostics")$ci_search_fallback, "Wald interval")
	if (family_spec_handoff()) {
		expect_identical(procedure_used(fb)$family, "wald")
		expect_identical(attr(procedure_used(fb), "fallback_for")$family, "randomization")
	}
	expect_warning(na_ci <- ols$compute_ci(procedure = edi_randomization(r = 5, seed = 1L, on_search_failure = "na")),
		class = "edi_procedure_na_warning")
	expect_true(all(is.na(as.numeric(na_ci))))
	expect_error(ols$compute_ci(procedure = edi_randomization(r = 5, seed = 1L, on_search_failure = "error")),
		class = "edi_rand_ci_search_failed")
})

test_that("statistic = \"score\" reaches the KK CLMM score randomization test (1.0.x type = \"score\")", {
	skip_on_cran()
	inf = tryCatch(InferenceOrdinalKKCLMM$new(unified_api_fixture_design("ordinal", "kk14"), verbose = FALSE), error = function(e) NULL)
	skip_if(is.null(inf), "KK CLMM fixture unavailable")
	o = inf$duplicate(); o$set_seed(4L)
	old = suppressWarnings(o$compute_rand_two_sided_pval(r = 19, type = "score", show_progress = FALSE))
	new = suppressWarnings(inf$compute_pval(procedure = edi_randomization(r = 19, seed = 4L, statistic = "score")))
	expect_equal(as.numeric(new), old)
	expect_identical(procedure_used(new)$args$statistic, "score")
	ols = rand_ols()
	expect_error(ols$compute_pval(procedure = edi_randomization(r = 19, statistic = "score")), class = "edi_unsupported_procedure")
})
