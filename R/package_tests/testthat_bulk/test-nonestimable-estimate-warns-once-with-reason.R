library(testthat)
library(EDI)

# v1.0.7-TODO-145: a non-estimable full-data fit used to return NA (or a 0 / a
# diverged estimate) with no warning. Each case below must now return NA, have
# is_nonestimable() TRUE with the named reason, and raise exactly one
# edi_nonestimable_estimate_warning (an edi_procedure_na_warning) per public
# call that returns the NA (DECISION-v1.0.7-TODO-182 (a): once per call, no
# per-object flag); the CI and p-value calls may explain it with their own NA warning.
# The InferenceOrdinalRidit case is the Ridit piece of v1.0.7-TODO-109.

collect_warnings <- function(expr) {
	ws <- list()
	value <- withCallingHandlers(expr, warning = function(w) {
		ws[[length(ws) + 1L]] <<- w
		invokeRestart("muffleWarning")
	})
	list(value = value, warnings = ws)
}

expect_one_nonestimable_warning <- function(inf, reason) {
	is_ne <- function(w) inherits(w, "edi_nonestimable_estimate_warning")
	is_na_warning <- function(w) inherits(w, "edi_procedure_na_warning")
	first <- collect_warnings(inf$compute_estimate())
	ne <- Filter(is_ne, first$warnings)
	# DECISION-v1.0.7-TODO-182 (a): every later public call that returns the NA explains it again
	# (the CI and p-value may do so with their own edi_procedure_na_warning subclass, e.g. Wald-unavailable),
	# and an estimate call repeats the non-estimable warning itself.
	for (call in list(function() edi_result_strip(inf$compute_ci(procedure = edi_wald())), function() edi_result_strip(inf$compute_pval(procedure = edi_wald())))) {
		expect_gte(length(Filter(is_na_warning, collect_warnings(call())$warnings)), 1L)
	}
	expect_length(Filter(is_ne, collect_warnings(inf$compute_estimate())$warnings), 1L)
	expect_true(is.na(first$value))
	expect_true(inf$is_nonestimable())
	expect_true(inf$is_nonestimable("estimate"))
	expect_identical(inf$get_nonestimable_reason(), reason)
	expect_length(ne, 1L)
	expect_true(inherits(ne[[1L]], "edi_procedure_na_warning"))
	expect_identical(ne[[1L]]$reason, reason)
	expect_match(conditionMessage(ne[[1L]]), reason, fixed = TRUE)
	expect_true(all(is.na(inf$compute_ci(procedure = edi_wald()))))
	invisible(ne[[1L]])
}

incidence_zero_treated_events <- function(n = 40L) {
	set.seed(1)
	des <- DesignFixedBernoulli$new(response_type = "incidence", n = n, seed = 1L, verbose = FALSE)
	des$add_all_subjects_to_experiment(data.frame(x1 = rnorm(n)))
	des$assign_w_to_all_subjects()
	w <- des$get_w()
	y <- rbinom(n, 1, 0.4)
	y[w == 1] <- 0L
	des$add_all_subject_responses(y)
	des
}

kk_incidence_zero_treated_events <- function(n = 40L) {
	set.seed(2)
	des <- DesignSeqOneByOneKK14$new(response_type = "incidence", n = n, verbose = FALSE)
	X <- data.frame(x = rnorm(n))
	for (i in seq_len(n)) des$add_one_subject_to_experiment_and_assign(X[i, , drop = FALSE])
	w <- des$get_w()
	y <- rbinom(n, 1, 0.5)
	y[w == 1] <- 0L
	des$add_all_subject_responses(y)
	des
}

ordinal_single_category <- function(n = 40L) {
	set.seed(1)
	des <- DesignFixedBernoulli$new(response_type = "ordinal", n = n, seed = 1L, verbose = FALSE)
	des$add_all_subjects_to_experiment(data.frame(x1 = rnorm(n)))
	des$assign_w_to_all_subjects()
	des$add_all_subject_responses(rep(2L, n))
	des
}

test_that("InferenceIncidLogBinomial with a zero-event arm warns once with the reason and exact / risk-difference advice", {
	des <- incidence_zero_treated_events()
	w <- expect_one_nonestimable_warning(InferenceIncidLogBinomial$new(des, verbose = FALSE),
		"log_binomial_arm_without_events")
	expect_match(conditionMessage(w), "InferenceIncidExactFisher", fixed = TRUE)
	# the same for a zero-event control arm
	set.seed(5); n <- 40L
	des2 <- DesignFixedBernoulli$new(response_type = "incidence", n = n, seed = 1L, verbose = FALSE)
	des2$add_all_subjects_to_experiment(data.frame(x1 = rnorm(n)))
	des2$assign_w_to_all_subjects()
	y <- rbinom(n, 1, 0.4); y[des2$get_w() == 0] <- 0L
	des2$add_all_subject_responses(y)
	expect_one_nonestimable_warning(InferenceIncidLogBinomial$new(des2, verbose = FALSE),
		"log_binomial_arm_without_events")
})

test_that("InferenceIncidKKCondLogitOneLik with no treated events warns once", {
	des <- kk_incidence_zero_treated_events()
	expect_one_nonestimable_warning(InferenceIncidKKCondLogitOneLik$new(des, verbose = FALSE),
		"kk_clogit_combined_extreme_treatment_coefficient")
})

test_that("InferenceIncidKKCondLogitGLMMOneLik with no treated events returns NA (not a diverged estimate) and warns once", {
	des <- kk_incidence_zero_treated_events()
	expect_one_nonestimable_warning(InferenceIncidKKCondLogitGLMMOneLik$new(des, verbose = FALSE),
		"joint_likelihood_extreme_treatment_coefficient")
})

test_that("InferenceOrdinalRidit with every subject in one category is flagged ordinal_single_category", {
	expect_one_nonestimable_warning(InferenceOrdinalRidit$new(ordinal_single_category(), verbose = FALSE),
		"ordinal_single_category")
})

test_that("InferenceOrdinalPropOddsRegr with every subject in one category returns NA, not 0", {
	expect_one_nonestimable_warning(InferenceOrdinalPropOddsRegr$new(ordinal_single_category(), verbose = FALSE),
		"ordinal_single_category")
})

test_that("the other cumulative-link classes warn once through the shared model cache", {
	des <- ordinal_single_category()
	for (cl in c("InferenceOrdinalOrderedProbitRegr", "InferenceOrdinalCauchitRegr", "InferenceOrdinalCloglogRegr")) {
		inf <- get(cl)$new(des, verbose = FALSE)
		res <- collect_warnings(inf$compute_estimate())
		ne <- Filter(function(w) inherits(w, "edi_nonestimable_estimate_warning"), res$warnings)
		expect_true(is.na(res$value), info = cl)
		expect_true(inf$is_nonestimable("estimate"), info = cl)
		expect_length(ne, 1L)
		expect_identical(ne[[1L]]$reason, inf$get_nonestimable_reason(), info = cl)
	}
})

test_that("estimable fits raise no non-estimable warning, and resampling replicates never do", {
	set.seed(3); n <- 16L
	des <- DesignFixedBernoulli$new(response_type = "incidence", n = n, seed = 1L, verbose = FALSE)
	des$add_all_subjects_to_experiment(data.frame(x1 = rnorm(n)))
	des$assign_w_to_all_subjects()
	w <- des$get_w(); y <- integer(n)
	y[which(w == 1)[1:2]] <- 1L; y[which(w == 0)[1:2]] <- 1L
	des$add_all_subject_responses(y)
	inf <- InferenceIncidLogBinomial$new(des, verbose = FALSE)
	# with 2 events per arm many randomization draws have a zero-event arm
	res <- collect_warnings({
		inf$compute_estimate()
		edi_result_strip(inf$compute_pval(procedure = edi_randomization(r = 101)))
	})
	expect_true(is.finite(res$value))
	expect_false(any(vapply(res$warnings, inherits, logical(1), "edi_nonestimable_estimate_warning")))
	expect_false(inf$is_nonestimable("estimate"))

	set.seed(2); n <- 40L
	d2 <- DesignSeqOneByOneKK14$new(response_type = "incidence", n = n, verbose = FALSE)
	X <- data.frame(x = rnorm(n))
	for (i in seq_len(n)) d2$add_one_subject_to_experiment_and_assign(X[i, , drop = FALSE])
	d2$add_all_subject_responses(rbinom(n, 1, 0.3))
	for (cl in c("InferenceIncidKKCondLogitOneLik", "InferenceIncidKKCondLogitGLMMOneLik")) {
		o <- get(cl)$new(d2, verbose = FALSE)
		r2 <- collect_warnings({ o$compute_estimate(); edi_result_strip(o$compute_ci(procedure = edi_wald())) })
		expect_false(any(vapply(r2$warnings, inherits, logical(1), "edi_nonestimable_estimate_warning")), info = cl)
		expect_true(is.finite(o$compute_estimate()), info = cl)
	}
})

# DECISION-v1.0.7-TODO-145 (owner, 2026-11-29): the treatment cap is the
# constructor argument max_abs_reasonable_treatment_coef, same name and
# default (10) in the KK cond-logit OneLik and KK GLMM classes.
test_that("max_abs_reasonable_treatment_coef is a constructor option with default 10 in both KK cond-logit families", {
	set.seed(2); n <- 40L
	d2 <- DesignSeqOneByOneKK14$new(response_type = "incidence", n = n, verbose = FALSE)
	X <- data.frame(x = rnorm(n))
	for (i in seq_len(n)) d2$add_one_subject_to_experiment_and_assign(X[i, , drop = FALSE])
	d2$add_all_subject_responses(rbinom(n, 1, 0.3))
	reasons <- c(InferenceIncidKKCondLogitOneLik = "kk_clogit_combined_extreme_treatment_coefficient",
		InferenceIncidKKCondLogitGLMMOneLik = "joint_likelihood_extreme_treatment_coefficient")
	for (cl in names(reasons)) {
		gen <- get(cl)
		init <- if (cl == "InferenceIncidKKCondLogitOneLik") EDI:::IncidKKCondLogitOneLikLikelihoodSource$public$initialize else gen$public_methods$initialize
		expect_identical(formals(init)$max_abs_reasonable_treatment_coef, 10, info = cl)
		est <- gen$new(d2, verbose = FALSE)$compute_estimate()
		expect_true(is.finite(est) && abs(est) > 0, info = cl)
		expect_equal(gen$new(d2, max_abs_reasonable_treatment_coef = 10, verbose = FALSE)$compute_estimate(), est, info = cl)
		# a cap below the fitted |estimate| makes the same fit non-estimable
		expect_one_nonestimable_warning(gen$new(d2, max_abs_reasonable_treatment_coef = abs(est) / 2, verbose = FALSE),
			reasons[[cl]])
		expect_error(gen$new(d2, max_abs_reasonable_treatment_coef = -1, verbose = FALSE), info = cl)
	}
	expect_identical(formals(InferencePropKKGLMM$public_methods$initialize)$max_abs_reasonable_treatment_coef, 10)
	expect_identical(formals(InferenceIncidKKCondLogitGLMMIVWC$public_methods$initialize)$max_abs_reasonable_treatment_coef %||%
		formals(InferenceAbstractKKCondLogitGLMM$public_methods$initialize)$max_abs_reasonable_treatment_coef, 10)
})
