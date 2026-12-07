# v1.0.7-TODO-152 (docs-scenarios finding ds-proportion-44883784401-f4): with exact 1s but no exact
# 0s and an uncentred covariate (age in years), InferencePropZeroOneInflatedBetaRegr returned an NA
# Wald CI with no warning (seeds 1, 2, 4, 5, 6), and on seed 3 a finite CI while is_nonestimable()
# said TRUE. Root cause: the empty zero submodel's age slope ran off to ~-4, its information block
# collapsed to ~1e-33, the joint information was declared singular and vcov came back all NA. The
# joint fit now standardizes covariates (and back-transforms), drops an empty boundary submodel,
# warns when the SE is still unavailable, and keeps is_nonestimable() consistent with the CI.

zoib_todo152_data = function(seed) {
	set.seed(seed)
	n = 150
	X = data.frame(age = round(rnorm(n, 45, 12)), female = rbinom(n, 1, 0.5))
	w = rbinom(n, 1, 0.5)
	mu = plogis(-0.8 + 0.6 * w - 0.02 * (X$age - 45) + 0.3 * X$female)
	y = rbeta(n, mu * 12, (1 - mu) * 12)
	y[sample(which(w == 0), 7)] = 1
	y[sample(which(w == 1), 1)] = 1
	list(X = X, w = w, y = y)
}

zoib_todo152_inf = function(y, w, X, ...) {
	des = DesignFixedBernoulli$new(n = length(y), response_type = "proportion", verbose = FALSE)
	des$add_all_subjects_to_experiment(X)
	des$overwrite_all_subject_assignments(w)
	des$add_all_subject_responses(y)
	InferencePropZeroOneInflatedBetaRegr$new(des, ...)
}

test_that("ZOIB: raw and centred covariates give the same CI, and is_nonestimable() agrees, with 1s but no 0s", {
	for (seed in 1:6) {
		d = zoib_todo152_data(seed)
		inf_raw = zoib_todo152_inf(d$y, d$w, d$X)
		inf_cen = zoib_todo152_inf(d$y, d$w, transform(d$X, age = (age - 45) / 12))
		expect_no_warning(ci_raw <- inf_raw$compute_ci(procedure = edi_wald()))
		ci_cen = inf_cen$compute_ci(procedure = edi_wald())
		expect_true(all(is.finite(ci_raw)), info = paste("seed", seed))
		expect_equal(as.numeric(ci_raw), as.numeric(ci_cen), tolerance = 1e-6, info = paste("seed", seed))
		expect_equal(inf_raw$compute_estimate(), inf_cen$compute_estimate(), tolerance = 1e-6)
		expect_true(is.finite(inf_raw$compute_pval(procedure = edi_wald())))
		expect_false(inf_raw$is_nonestimable(), info = paste("seed", seed))
		expect_false(inf_cen$is_nonestimable(), info = paste("seed", seed))
	}
})

test_that("ZOIB: the treatment estimate with an empty zero submodel matches betareg on the interior rows", {
	skip_if_not_installed("betareg")
	d = zoib_todo152_data(1)
	inf = zoib_todo152_inf(d$y, d$w, d$X)
	df = data.frame(y = d$y, w = d$w, d$X)
	ref = stats::coef(betareg::betareg(y ~ w + age + female, data = df, subset = y < 1))[["w"]]
	expect_equal(as.numeric(inf$compute_estimate()), ref, tolerance = 1e-5)
	# The dropped zero submodel is held at the boundary: zero probability ~ 0 for every subject.
	mod = inf$.__enclos_env__$private$cached_mod
	q = ncol(mod$X_zero_one)
	p = ncol(mod$X)
	b_zero = mod$params[(p + 2L):(p + 1L + q)]
	expect_true(all(as.numeric(mod$X_zero_one %*% b_zero) < -20))
})

test_that("ZOIB: an unavailable SE warns once and sets is_nonestimable() with an NA CI", {
	d = zoib_todo152_data(1)
	inf = zoib_todo152_inf(d$y, d$w, d$X)
	priv = inf$.__enclos_env__$private
	orig_fit = priv$zoib_fit_standardized
	unlockBinding("zoib_fit_standardized", priv)
	unlockBinding("compute_standard_error_from_information_matrix", priv)
	priv$zoib_fit_standardized = function(...) {
		res = orig_fit(...)
		res$vcov[] = NA_real_
		res
	}
	priv$compute_standard_error_from_information_matrix = function(...) NA_real_
	expect_warning(est <- inf$compute_estimate(), "standard error is unavailable")
	expect_true(is.finite(est))
	expect_true(inf$is_nonestimable())
	expect_identical(as.character(inf$get_nonestimable_reason()), "model_standard_error_unavailable")
	# DECISION-v1.0.7-TODO-182: an NA is explained by the call that returns it (warn on every call).
	expect_warning(ci <- inf$compute_ci(procedure = edi_wald()), "standard error is unavailable")
	expect_true(all(is.na(ci)))
})
