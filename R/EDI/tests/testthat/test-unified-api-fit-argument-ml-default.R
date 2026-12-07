# v1.1.0-TODO-299 (unified verbs), DECISION-v1.1.0-TODO-5i (c): every verb takes a per-call `fit` spec;
# edi_ml() (plain maximum likelihood) is the default and the only fit in v1.1.0, changes no result, is
# recorded on the result and is part of the memo key; anything else is refused naming edi_ml().

fit_arg_fixture = function(seed = 21L, n = 60L) {
	set.seed(seed)
	des = DesignFixedBernoulli$new(n = n, response_type = "incidence", verbose = FALSE)
	des$add_all_subjects_to_experiment(data.frame(x1 = rnorm(n)))
	des$assign_w_to_all_subjects()
	des$add_all_subject_responses(rbinom(n, 1, plogis(-0.2 + 0.6 * des$get_w())))
	inf = InferenceIncidLogRegr$new(des, verbose = FALSE)
	inf$num_cores = 1L
	inf
}

test_that("edi_ml() is a fit spec that formats as its constructor", {
	f = edi_ml()
	expect_s3_class(f, "edi_fit")
	expect_s3_class(f, "edi_fit_ml")
	expect_false(inherits(f, "edi_spec"))
	expect_identical(EDI:::format.edi_fit(f), "edi_ml()")
	expect_output(EDI:::print.edi_fit(f), "edi_ml()", fixed = TRUE)
})

test_that("every verb has fit = edi_ml() as its default argument", {
	inf = fit_arg_fixture()
	for (verb in c("compute_se", "compute_pval", "compute_ci", "get_summary")) {
		expect_identical(deparse(formals(inf[[verb]])$fit), "edi_ml()", info = verb)
	}
	expect_true("fit" %in% names(formals(inf$compute_estimate)))
})

test_that("fit = edi_ml() changes no result and is recorded on the result", {
	inf = fit_arg_fixture()
	pairs = list(
		list(inf$compute_estimate(estimate_type = "raw"), inf$compute_estimate(estimate_type = "raw", fit = edi_ml())),
		list(inf$compute_se(), inf$compute_se(fit = edi_ml())),
		list(inf$compute_pval(), inf$compute_pval(fit = edi_ml())),
		list(inf$compute_ci(), inf$compute_ci(fit = edi_ml())),
		list(inf$compute_pval(procedure = edi_asymp(test = "lik_ratio")), inf$compute_pval(procedure = edi_asymp(test = "lik_ratio"), fit = edi_ml())))
	fresh = fit_arg_fixture()
	for (p in pairs) {
		expect_identical(as.numeric(p[[1L]]), as.numeric(p[[2L]]))
		expect_s3_class(attr(p[[2L]], "fit"), "edi_fit_ml")
	}
	# the same number as on a fresh object that never saw a fit argument
	expect_identical(as.numeric(fresh$compute_ci(fit = edi_ml())), as.numeric(inf$compute_ci()))
})

test_that("anything but a supported fit spec is refused with an error naming edi_ml()", {
	inf = fit_arg_fixture()
	for (bad in list("ml", "firth", list(fit = "ml"), edi_wald(), structure(list(fit = "firth", args = list()), class = c("edi_fit_firth", "edi_fit")))) {
		expect_error(inf$compute_ci(fit = bad), "edi_ml()", fixed = TRUE, class = "edi_invalid_argument")
		expect_error(inf$compute_pval(fit = bad), class = "edi_invalid_argument")
		expect_error(inf$compute_se(fit = bad), class = "edi_invalid_argument")
		expect_error(inf$compute_estimate(fit = bad), class = "edi_invalid_argument")
	}
})

test_that("the fit is part of the memo key", {
	inf = fit_arg_fixture()
	priv = inf$.__enclos_env__$private
	call = list(verb = "ci", spec = NULL, estimand = "conditional", estimate_type = "raw", alpha = 0.05,
		control = edi_control(), fit = edi_ml())
	other = call
	other$fit = structure(list(fit = "ml", args = list(penalty = 1)), class = c("edi_fit_ml", "edi_fit"))
	expect_false(identical(EDI:::edi_unified_memo_key(inf, priv, call), EDI:::edi_unified_memo_key(inf, priv, other)))
	# a call without a fit (an internal caller) keys like the edi_ml() default
	nofit = call
	nofit$fit = NULL
	expect_identical(EDI:::edi_unified_memo_key(inf, priv, call), EDI:::edi_unified_memo_key(inf, priv, nofit))
	# and a repeated verb call with fit = edi_ml() is a memo hit
	a = inf$compute_ci(fit = edi_ml())
	b = inf$compute_ci(fit = edi_ml())
	expect_identical(as.numeric(a), as.numeric(b))
})
