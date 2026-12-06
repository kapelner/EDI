# DECISION-v1.0.6-TODO-303 (a) and DECISION-v1.0.6-TODO-373 (a), owner 2026-12-03 (v1.0.7-TODO-76, v1.0.7-TODO-157):
# an incidence response gets the draw-based randomization p-value at delta = 0 on every design that can redraw its
# assignments, not only on Bernoulli, matched and rerandomization designs. It used to refuse ("an incidence response
# has no randomization test on this design") on Factorial, Blocking, iBCRD, Efron, urn and the like, while
# supports("randomization_test") said TRUE. Nonzero delta stays refused (a 0/1 response cannot be shifted).

incid_fixed_design = function(ctor, n = 24L, seed = 1L, ...) {
	set.seed(seed)
	des = ctor(n = n, response_type = "incidence", verbose = FALSE, ...)
	des$add_all_subjects_to_experiment(data.frame(x = rnorm(n), s = factor(rep(c("a", "b"), length.out = n))))
	des$assign_w_to_all_subjects()
	des$add_all_subject_responses(rbinom(n, 1, 0.4 + 0.2 * des$get_w()))
	des
}

incid_seq_design = function(ctor, n = 24L, seed = 1L) {
	set.seed(seed)
	des = ctor(n = n, response_type = "incidence", verbose = FALSE)
	for (i in seq_len(n)) des$add_one_subject_to_experiment_and_assign(data.frame(x1 = rnorm(1), x2 = rnorm(1)))
	des$add_all_subject_responses(rbinom(n, 1, 0.4 + 0.2 * des$get_w()))
	des
}

expect_incid_rand_pval_available = function(inf) {
	expect_true(inf$supports_rand_pval_for_incidence())
	p = inf$compute_pval(procedure = edi_randomization(r = 51L), control = edi_control(show_progress = FALSE))
	expect_true(is.numeric(p) && length(p) == 1L && is.finite(p) && p > 0 && p <= 1)
	expect_error(inf$compute_pval(delta = 0.1, procedure = edi_randomization(r = 51L), control = edi_control(show_progress = FALSE)))
}

test_that("incidence randomization p-value runs at delta = 0 on Blocking, iBCRD and Factorial", {
	designs = list(
		blocking = incid_fixed_design(function(...) DesignFixedBlocking$new(strata_cols = "s", design_formula = ~ x + s, seed = 1, ...)),
		ibcrd = incid_fixed_design(function(...) DesignFixediBCRD$new(...)),
		factorial = incid_fixed_design(function(...) DesignFixedFactorial$new(factors = list(treatment = 2), ...))
	)
	for (nm in names(designs)) {
		inf = InferenceIncidRiskDiff$new(designs[[nm]], verbose = FALSE)
		expect_incid_rand_pval_available(inf)
	}
})

test_that("incidence randomization p-value runs at delta = 0 on sequential Efron and urn designs", {
	for (ctor in list(DesignSeqOneByOneEfron$new, DesignSeqOneByOneUrn$new)) {
		inf = InferenceIncidLogRegr$new(incid_seq_design(ctor), verbose = FALSE)
		expect_incid_rand_pval_available(inf)
	}
})

test_that("InferenceIncidKKGEE returns a randomization p-value on a KK design (DECISION-v1.0.6-TODO-373)", {
	skip_if_not_installed("geepack")
	inf = InferenceIncidKKGEE$new(incid_seq_design(DesignSeqOneByOneKK14$new, n = 40L))
	p = inf$compute_pval(procedure = edi_randomization(r = 31L), control = edi_control(show_progress = FALSE))
	expect_true(is.finite(p) && p > 0 && p <= 1)
	expect_error(inf$compute_pval(delta = 0.1, procedure = edi_randomization(r = 31L), control = edi_control(show_progress = FALSE)))
})
