library(testthat)
library(EDI)

# v1.0.7-TODO-83 (owner ruling 2026-12-16, DECISION-v1.0.6-TODO-317 option (a)): an Inf / -Inf
# numeric covariate is refused at entry by add_all_subjects_to_experiment() and add_one_subject(),
# naming the column(s) and subject(s), before the design is changed, whatever missingness_method
# is. NA / NaN keep going to missingness_method as before; factor and character columns are
# unaffected.

inf_cov_X = function(n = 12L) {
	set.seed(83)
	data.frame(
		x1 = rnorm(n),
		x2 = rnorm(n),
		f = factor(rep(c("a", "b", "c"), length.out = n)),
		s = rep(c("u", "v"), length.out = n),
		stringsAsFactors = FALSE
	)
}

test_that("a fixed design refuses Inf in a covariate, naming x2 and row 3, and stays unchanged", {
	for (mm in c("impute", "drop_column", "error")) {
		X = inf_cov_X()
		X$x2[3] = Inf
		des = DesignFixedBernoulli$new(n = nrow(X), response_type = "continuous", missingness_method = mm, verbose = FALSE)
		err = expect_error(des$add_all_subjects_to_experiment(X), "subject 3 \\(x2\\)", class = "edi_infinite_covariate_error")
		expect_identical(err$columns, "x2")
		expect_identical(err$subjects, 3L)
		expect_identical(des$get_t(), 0L)
		expect_identical(nrow(des$get_X_raw()), 0L)
		# the same design then accepts the corrected data
		X$x2[3] = 0.5
		des$add_all_subjects_to_experiment(X)
		expect_identical(des$get_t(), nrow(X))
	}
})

test_that("the error lists every offending subject and column, and -Inf counts", {
	X = inf_cov_X()
	X$x1[c(2, 5)] = -Inf
	X$x2[5] = Inf
	des = DesignFixedBernoulli$new(n = nrow(X), response_type = "continuous", verbose = FALSE)
	err = expect_error(des$add_all_subjects_to_experiment(X), class = "edi_infinite_covariate_error")
	expect_match(conditionMessage(err), "subject 2 (x1); subject 5 (x1, x2)", fixed = TRUE)
	expect_false(grepl("TODO", conditionMessage(err)))
	expect_setequal(err$columns, c("x1", "x2"))
	expect_identical(err$subjects, c(2L, 5L))
})

test_that("a sequential design refuses -Inf at add_one_subject, naming the subject, and stays unchanged", {
	X = inf_cov_X()
	des = DesignSeqOneByOneBernoulli$new(n = nrow(X), response_type = "continuous", verbose = FALSE)
	for (i in 1:2) des$add_one_subject_to_experiment_and_assign(X[i, ])
	w_before = des$get_w()
	X_raw_before = des$get_X_raw()
	x3 = X[3, ]
	x3$x2 = -Inf
	expect_error(des$add_one_subject(x3), "subject 3 \\(x2\\)", class = "edi_infinite_covariate_error")
	expect_error(des$add_one_subject_to_experiment_and_assign(x3), "subject 3 \\(x2\\)", class = "edi_infinite_covariate_error")
	expect_identical(des$get_t(), 2L)
	expect_identical(des$get_w(), w_before)
	expect_equal(des$get_X_raw(), X_raw_before)
	# enrollment continues with a finite value
	des$add_one_subject_to_experiment_and_assign(X[3, ])
	expect_identical(des$get_t(), 3L)
})

test_that("a sequential design refuses Inf on the first subject and with asserts off", {
	X = inf_cov_X()
	X$x1[1] = Inf
	des = DesignSeqOneByOneBernoulli$new(n = nrow(X), response_type = "continuous", verbose = FALSE)
	expect_error(des$add_one_subject_to_experiment_and_assign(X[1, ]), "subject 1 \\(x1\\)", class = "edi_infinite_covariate_error")
	expect_identical(des$get_t(), 0L)
	old = EDI:::edi_env$asserts_user
	toggle_asserts(FALSE)
	on.exit(toggle_asserts(if (is.null(old)) TRUE else old), add = TRUE)
	des2 = DesignFixedBernoulli$new(n = nrow(X), response_type = "continuous", verbose = FALSE)
	expect_error(des2$add_all_subjects_to_experiment(X), class = "edi_infinite_covariate_error")
	expect_identical(des2$get_t(), 0L)
})

test_that("NA and NaN still go to missingness_method", {
	X = inf_cov_X()
	X$x2[3] = NaN
	X$x1[4] = NA
	# impute: accepted, the missing values stay missing in the raw covariates
	des = DesignFixedBernoulli$new(n = nrow(X), response_type = "continuous", missingness_method = "impute", verbose = FALSE)
	des$add_all_subjects_to_experiment(X)
	expect_identical(des$get_t(), nrow(X))
	expect_true(is.na(des$get_X_raw()$x2[3]))
	# drop_column: accepted
	des = DesignFixedBernoulli$new(n = nrow(X), response_type = "continuous", missingness_method = "drop_column", verbose = FALSE)
	des$add_all_subjects_to_experiment(X)
	expect_identical(des$get_t(), nrow(X))
	# error: refused by the missingness check, not the infinite-value check
	des = DesignFixedBernoulli$new(n = nrow(X), response_type = "continuous", missingness_method = "error", verbose = FALSE)
	err = expect_error(des$add_all_subjects_to_experiment(X), "Missing values detected in covariates")
	expect_false(inherits(err, "edi_infinite_covariate_error"))
	# sequential: a NaN subject is accepted under impute
	des = DesignSeqOneByOneBernoulli$new(n = nrow(X), response_type = "continuous", verbose = FALSE)
	for (i in 1:4) des$add_one_subject_to_experiment_and_assign(X[i, ])
	expect_identical(des$get_t(), 4L)
})

test_that("factor, character and logical covariates are unaffected", {
	X = inf_cov_X()
	X$s[2] = "Inf"
	X$f = factor(c("Inf", "-Inf", as.character(X$f[-(1:2)])))
	X$b = rep(c(TRUE, FALSE), length.out = nrow(X))
	des = DesignFixedBernoulli$new(n = nrow(X), response_type = "continuous", verbose = FALSE)
	des$add_all_subjects_to_experiment(X)
	expect_identical(des$get_t(), nrow(X))
	des = DesignSeqOneByOneBernoulli$new(n = nrow(X), response_type = "continuous", verbose = FALSE)
	for (i in 1:3) des$add_one_subject_to_experiment_and_assign(X[i, ])
	expect_identical(des$get_t(), 3L)
})
