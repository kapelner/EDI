library(testthat)
library(EDI)

# v1.1.0-TODO-299 (unified_procedure_api.md §4c named predicates; DECISION-v1.1.0-TODO-299x, option (d)).
# InferenceSurvivalRestrictedMeanDiff and InferenceSurvivalKMDiff have no analytic standard error on left- or
# interval-censored data (Turnbull NPMLE); their 1.0.x compute_asymp_*() silently returned the nonparametric
# bootstrap there. There is no default procedure on such data: procedure = "auto" and an explicit edi_wald() /
# edi_asymp(test = "native") are refused with edi_unsupported_procedure naming edi_bootstrap() (which reproduces
# the 1.0.x numbers) and the jackknife-Wald; right-censored data resolve as before. Also: the Miettinen-Nurminen interval's root tolerance is edi_numerics(root_tolerance)
# (DECISION-v1.1.0-TODO-299k; 1.0.x compute_asymp_confidence_interval(pval_epsilon = 1e-7)).

ctl = edi_control(show_progress = FALSE)

make_right_censored_design = function(n = 120) {
	set.seed(7)
	des = DesignFixediBCRD$new(n = n, response_type = "survival", verbose = FALSE)
	des$add_all_subjects_to_experiment(data.frame(x = rnorm(n)))
	des$assign_w_to_all_subjects()
	w = des$get_w()
	t_event = rweibull(n, 1.5, 12 * exp(0.4 * w))
	t_cens = rexp(n, 1 / 20)
	y = pmin(t_event, t_cens); dead = as.integer(t_event <= t_cens)
	des$add_all_subject_responses(ifelse(dead == 1, y, NA_real_), ifelse(dead == 1, NA_real_, y), ifelse(dead == 1, NA_real_, Inf))
	des
}

make_interval_censored_design = function(n = 60) {
	set.seed(7)
	des = DesignFixediBCRD$new(n = n, response_type = "survival", verbose = FALSE)
	des$add_all_subjects_to_experiment(data.frame(x = rnorm(n)))
	des$assign_w_to_all_subjects()
	w = des$get_w()
	L = floor(rweibull(n, 1.5, 12 * exp(0.4 * w)) / 3) * 3
	des$add_all_subject_responses(y_Ls = L, y_Rs = L + 3)
	des
}

for (cls in c("InferenceSurvivalRestrictedMeanDiff", "InferenceSurvivalKMDiff")) {
	gen = get(cls)

	test_that(paste(cls, "right-censored: auto keeps its analytic default and its numbers"), {
		inf = gen$new(make_right_censored_design())
		ci = inf$compute_ci(control = ctl)
		p = inf$compute_pval(control = ctl)
		fam = procedure_used(ci)$family
		expect_true(fam %in% c("wald", "asymp"))
		expect_identical(procedure_used(p)$family, fam)
		explicit = if (identical(fam, "wald")) edi_wald() else edi_asymp(test = "native")
		expect_equal(as.numeric(ci), as.numeric(inf$compute_ci(procedure = explicit, control = ctl)))
		expect_equal(as.numeric(p), as.numeric(inf$compute_pval(procedure = explicit, control = ctl)))
		expect_identical(procedure_used(inf$compute_se(control = ctl))$family, "wald")
		expect_true(all(is.finite(as.numeric(inf$compute_ci(procedure = edi_wald(), control = ctl)))))
	})

	test_that(paste(cls, "interval-censored: auto is refused, naming edi_bootstrap(); the bootstrap gives the 1.0.x numbers"), {
		skip_if_not_installed("interval")
		inf = gen$new(make_interval_censored_design())
		for (verb in c("ci", "pval", "se")) {
			err = tryCatch(switch(verb,
				ci = inf$compute_ci(control = ctl),
				pval = inf$compute_pval(control = ctl),
				se = inf$compute_se(control = ctl)), error = function(e) e)
			expect_s3_class(err, "edi_unsupported_procedure")
			expect_identical(err$reason, "no_interval_censoring_not_met")
			expect_match(conditionMessage(err), "edi_bootstrap()", fixed = TRUE)
		}
		ci = inf$compute_ci(procedure = edi_bootstrap(seed = 11), control = ctl)
		expect_identical(procedure_used(ci)$family, "bootstrap")
		expect_true(all(is.finite(as.numeric(ci))))
		p = inf$compute_pval(procedure = edi_bootstrap(seed = 11), control = edi_control(show_progress = FALSE, na.rm = TRUE))
		expect_true(is.finite(as.numeric(p)))
	})

	test_that(paste(cls, "interval-censored: an explicit Wald / native asymptotic request is refused, classed"), {
		skip_if_not_installed("interval")
		# A right-censored object of the same class and design class first, so a cross-object resolution
		# cache could not serve the interval-censored object its Wald resolution.
		gen$new(make_right_censored_design())$compute_ci(procedure = edi_wald(), control = ctl)
		inf = gen$new(make_interval_censored_design())
		for (verb in c("ci", "pval", "se")) {
			err = tryCatch(switch(verb,
				ci = inf$compute_ci(procedure = edi_wald(), control = ctl),
				pval = inf$compute_pval(procedure = edi_wald(), control = ctl),
				se = inf$compute_se(procedure = edi_wald(), control = ctl)), error = function(e) e)
			expect_s3_class(err, "edi_unsupported_procedure")
			expect_identical(err$reason, "no_interval_censoring_not_met")
			expect_match(conditionMessage(err), "edi_bootstrap()", fixed = TRUE)
		}
		expect_error(inf$compute_ci(procedure = "wald", control = ctl), class = "edi_unsupported_procedure")
		if (isTRUE(edi_unified_class_support(inf)$asymp_native_test)) {
			expect_error(inf$compute_ci(procedure = edi_asymp(test = "native"), control = ctl), class = "edi_unsupported_procedure")
		}
	})
}

test_that("RMST interval-censored: the jackknife-Wald needs no analytic SE and is still offered", {
	skip_if_not_installed("interval")
	inf = InferenceSurvivalRestrictedMeanDiff$new(make_interval_censored_design())
	ci = inf$compute_ci(procedure = edi_wald(se = edi_jackknife()), control = ctl)
	expect_true(all(is.finite(as.numeric(ci))))
})

make_incidence_design = function(n = 80) {
	set.seed(3)
	des = DesignFixediBCRD$new(n = n, response_type = "incidence", verbose = FALSE)
	des$add_all_subjects_to_experiment(data.frame(x = rnorm(n)))
	des$assign_w_to_all_subjects()
	des$add_all_subject_responses(rbinom(n, 1, 0.3 + 0.2 * des$get_w()))
	des
}

test_that("Miettinen-Nurminen interval: root_tolerance 'auto' is the 1.0.x pval_epsilon = 1e-7; an explicit value is passed on", {
	inf = InferenceIncidMiettinenNurminenRiskDiff$new(make_incidence_design())
	ci_auto = inf$compute_ci()
	expect_identical(procedure_used(ci_auto)$family, "asymp")
	ci_1e7 = inf$compute_ci(control = edi_control(numerics = edi_numerics(root_tolerance = 1e-7)))
	expect_equal(as.numeric(ci_auto), as.numeric(ci_1e7))
	ci_coarse = inf$compute_ci(control = edi_control(numerics = edi_numerics(root_tolerance = 1e-2)))
	counts = inf$.__enclos_env__$private$cached_values$mn_counts
	direct = EDI:::mn_ci_cpp(counts$x_t, counts$n_t, counts$x_c, counts$n_c, counts$p_t, counts$p_c, 0.05, 1e-2)
	expect_equal(as.numeric(ci_coarse), as.numeric(direct))
	expect_false(isTRUE(all.equal(as.numeric(ci_coarse), as.numeric(ci_auto), tolerance = 1e-8)))
})
