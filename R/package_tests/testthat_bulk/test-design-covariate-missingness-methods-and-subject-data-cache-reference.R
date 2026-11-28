library(testthat)
library(EDI)

# Design's private covariate_impute_if_necessary_and_then_create_model_matrix()
# (missingness_method = "error" / "drop_column" / "impute", with and without
# missingness indicators, constant-column dropping) and
# compute_all_subject_data()'s per-t cache with always-fresh w / y slices. No
# existing test reference passed a non-default missingness_method or checked the
# model matrix these branches build.

miss_covariates <- function(n = 30L, seed = 3L) {
	set.seed(seed)
	X <- data.frame(a = rnorm(n), b = rnorm(n), cc = rep(1, n), d = sample(c("u", "v"), n, TRUE))
	X$a[c(2, 5)] <- NA
	X$d[4] <- NA
	X
}

miss_design <- function(method = "impute", indicators = FALSE, X = miss_covariates()) {
	des <- DesignFixedBernoulli$new(
		n = nrow(X), response_type = "continuous", missingness_method = method,
		include_is_missing_as_a_new_feature = indicators, verbose = FALSE
	)
	des$add_all_subjects_to_experiment(X)
	des$assign_w_to_all_subjects()
	des
}

run_build <- function(des) {
	priv <- des$.__enclos_env__$private
	priv$covariate_impute_if_necessary_and_then_create_model_matrix()
	priv
}

test_that("fixed enrollment names subjects and missing columns before storing the batch", {
	des <- DesignFixedBernoulli$new(response_type = "continuous", missingness_method = "error")
	before <- list(n = des$get_n(), t = des$get_t(), X = as.data.frame(des$get_X_raw()), w = des$get_w())
	expect_error(des$add_all_subjects_to_experiment(miss_covariates()),
		"subject 2 \\(a\\); subject 4 \\(d\\); subject 5 \\(a\\)")
	expect_identical(list(n = des$get_n(), t = des$get_t(), X = as.data.frame(des$get_X_raw()), w = des$get_w()), before)
	clean <- miss_covariates(24L); clean$a[is.na(clean$a)] <- 0; clean$d[is.na(clean$d)] <- "u"
	des$add_all_subjects_to_experiment(clean)
	expect_equal(des$get_n(), nrow(clean))
	expect_equal(des$get_t(), nrow(clean))
	expect_false(anyNA(run_build(des)$Ximp))
})

test_that("fixed design model matrices are lazy and preserve draws and inference inputs", {
	n <- 24L
	X <- data.frame(x = seq_len(n), z = factor(rep(c("a", "b"), n / 2L)))
	y <- sin(seq_len(n))

	make_pair <- function(factory) {
		lazy <- factory()
		eager <- factory()
		lazy$add_all_subjects_to_experiment(X)
		eager$add_all_subjects_to_experiment(X)

		lazy_priv <- lazy$.__enclos_env__$private
		expect_true(isTRUE(lazy_priv$model_matrix_stale))
		expect_null(lazy_priv$X)
		expect_null(lazy_priv$Ximp)

		# Reproduce the pre-change timing for the comparison object.
		eager_X <- eager$get_X()
		expect_false(isTRUE(eager$.__enclos_env__$private$model_matrix_stale))
		lazy$assign_w_to_all_subjects()
		eager$assign_w_to_all_subjects()
		expect_identical(lazy$get_w(), eager$get_w())
		expect_identical(lazy$get_X(), eager_X)
		expect_identical(lazy$get_X_imp(), eager$get_X_imp())

		lazy$add_all_subject_responses(y)
		eager$add_all_subject_responses(y)
		list(lazy = lazy, eager = eager)
	}

	pairs <- list(
		make_pair(function() DesignFixedBernoulli$new(n = n, response_type = "continuous", seed = 91L)),
		make_pair(function() DesignFixediBCRD$new(n = n, response_type = "continuous", seed = 92L)),
		make_pair(function() DesignFixedBlocking$new(
			n = n, response_type = "continuous", strata_cols = "z",
			B_target = 2L, equal_block_sizes = TRUE, seed = 93L
		))
	)
	for (p in pairs) {
		fit_lazy <- InferenceContinOLS$new(p$lazy)
		fit_eager <- InferenceContinOLS$new(p$eager)
		expect_identical(fit_lazy$compute_estimate(), fit_eager$compute_estimate())
	}
})

test_that("design version stamps use the session cache without changing the public value", {
	des <- DesignFixedBernoulli$new(n = 4L, response_type = "continuous")
	expect_identical(des$get_edi_version_created(), as.character(utils::packageVersion("EDI")))
	expect_identical(EDI:::edi_env$package_version, des$get_edi_version_created())
})

test_that("drop_column removes exactly the columns with missing values, then constant columns leave the model matrix", {
	priv <- run_build(miss_design("drop_column"))
	expect_equal(names(priv$Ximp), c("b", "cc"))
	expect_false(anyNA(priv$Ximp))
	expect_equal(colnames(priv$X), "b")
	expect_equal(unname(priv$X[, "b"]), miss_covariates()$b, tolerance = 1e-12)
})

test_that("drop_column warns once when all assignment covariates are removed", {
	set.seed(84)
	n <- 12L
	x <- data.frame(x1 = seq_len(n), x2 = sin(seq_len(n)))
	x$x1[2L] <- x$x2[3L] <- NA_real_

	check_design <- function(gen, x, expected_columns, expect_loss_warning, ...) {
		des <- gen$new(n = n, response_type = "continuous", missingness_method = "drop_column", verbose = FALSE, ...)
		warnings <- list()
		X <- withCallingHandlers({
			if (identical(gen, DesignSeqOneByOneKK14)) {
				for (i in seq_len(n)) des$add_one_subject_to_experiment_and_assign(x[i, , drop = FALSE])
			} else {
				des$add_all_subjects_to_experiment(x)
				des$assign_w_to_all_subjects()
			}
			des$get_X()
			des$get_X()
		}, edi_no_covariates_left_warning = function(w) {
			warnings[[length(warnings) + 1L]] <<- w
			invokeRestart("muffleWarning")
		})

		expect_equal(dim(X), c(n, length(expected_columns)))
		expect_identical(colnames(X), expected_columns)
		w <- des$get_w()
		expect_length(w, n)
		expect_true(all(w %in% c(0, 1)))
		if (expect_loss_warning) {
			expect_length(warnings, 1L)
			expect_identical(warnings[[1L]]$dropped_covariates, c("x1", "x2"))
			expect_match(conditionMessage(warnings[[1L]]), 'x1, x2.*missingness_method = "impute"')
		} else {
			expect_length(warnings, 0L)
		}
	}

	x_partial <- transform(x, x3 = cos(seq_len(n)))
	check_design(DesignFixedRerandomization, x, NULL, TRUE, prop_acceptable = 0.5)
	check_design(DesignFixedRerandomization, x_partial, "x3", FALSE, prop_acceptable = 0.5)
	check_design(DesignSeqOneByOneKK14, x, NULL, TRUE)
	check_design(DesignSeqOneByOneKK14, x_partial, "x3", FALSE)
	check_design(DesignFixedBernoulli, x, NULL, FALSE)
})

test_that("impute fills every NA, preserves observed values, and drops constant columns from the model matrix", {
	X <- miss_covariates()
	priv <- run_build(miss_design("impute", indicators = FALSE))
	expect_equal(names(priv$Ximp), c("a", "b", "cc", "d"))
	expect_false(anyNA(priv$Ximp))
	obs_a <- !is.na(X$a)
	expect_equal(priv$Ximp$a[obs_a], X$a[obs_a], tolerance = 1e-12)
	expect_equal(priv$Ximp$b, X$b, tolerance = 1e-12)
	obs_d <- !is.na(X$d)
	expect_equal(as.character(priv$Ximp$d[obs_d]), X$d[obs_d])
	expect_true(as.character(priv$Ximp$d[4]) %in% c("u", "v"))
	# Constant column `cc` stays in Ximp but is dropped from the numeric model
	# matrix; the two-level factor `d` becomes a single dummy column.
	expect_equal(colnames(priv$X), c("a", "b", "dv"))
	expect_equal(nrow(priv$X), nrow(X))
	expect_true(all(priv$X[, "dv"] %in% c(0, 1)))
})

test_that("missingness indicators are added only for columns that had missing values", {
	X <- miss_covariates()
	priv <- run_build(miss_design("impute", indicators = TRUE))
	expect_true(all(c("a_is_missing", "d_is_missing") %in% names(priv$Ximp)))
	expect_false(any(c("b_is_missing", "cc_is_missing") %in% names(priv$Ximp)))
	expect_equal(as.integer(priv$Ximp$a_is_missing), as.integer(is.na(X$a)))
	expect_equal(as.integer(priv$Ximp$d_is_missing), as.integer(is.na(X$d)))
	expect_true(all(c("a_is_missing", "d_is_missing") %in% colnames(priv$X)))
})

test_that("with no missing values the imputation path is skipped and Ximp equals the raw covariates", {
	X <- miss_covariates()
	X$a[is.na(X$a)] <- 0
	X$d[is.na(X$d)] <- "u"
	priv <- run_build(miss_design("impute", indicators = TRUE, X = X))
	expect_equal(as.data.frame(priv$Ximp), as.data.frame(priv$Xraw), ignore_attr = TRUE)
	expect_false(any(grepl("_is_missing", names(priv$Ximp))))
	expect_equal(colnames(priv$X), c("a", "b", "dv"))
})

test_that("compute_all_subject_data caches the matrix work per t but always returns fresh w and y slices", {
	set.seed(9)
	n <- 12L
	des <- DesignFixedBernoulli$new(n = n, response_type = "continuous", verbose = FALSE)
	des$add_all_subjects_to_experiment(data.frame(x1 = rnorm(n), x2 = rnorm(n)))
	des$assign_w_to_all_subjects()
	y <- rnorm(n)
	des$add_all_subject_responses(y)
	priv <- des$.__enclos_env__$private

	d1 <- priv$compute_all_subject_data()
	expect_equal(as.numeric(d1$w_all_with_y_scaled), as.numeric(priv$w))
	expect_equal(as.numeric(d1$y_all), y)
	expect_true(!is.null(priv$all_subject_data_cache[[as.character(priv$t)]]))

	# Change w and y: the cached matrices are reused, the slices are not.
	priv$w <- rev(priv$w)
	des$add_all_subject_responses(y * 10)
	d2 <- priv$compute_all_subject_data()
	expect_equal(as.numeric(d2$w_all_with_y_scaled), as.numeric(priv$w))
	expect_equal(as.numeric(d2$y_all), y * 10)
	expect_identical(d2$X_all, d1$X_all)
	expect_identical(d2$X_all_scaled, d1$X_all_scaled)
})

test_that("inference formulas report all-missing covariates before constructing the model matrix", {
	n <- 24L
	x <- data.frame(x1 = seq_len(n), x2 = rep(c(1, 3, 2), n / 3L), x3 = NA_real_)
	x$x2[3L] <- NA_real_
	des <- miss_design(method = "impute", X = x)
	des$add_all_subject_responses(sin(seq_len(n)))
	for (gen in list(InferenceContinOLS, InferenceContinLin)) {
		expect_error(gen$new(des, model_formula = ~x1 + x3),
			"model_formula.*missing for every subject.*imputation: x3")
		expect_error(gen$new(des, model_formula = ~x3),
			"model_formula.*missing for every subject.*imputation: x3")
		expect_error(gen$new(des, model_formula = ~x4), "not present in the available covariates: x4")
		expect_true(is.finite(gen$new(des, model_formula = ~x1 + x2)$compute_estimate()))
		expect_true(is.finite(gen$new(des, model_formula = ~.)$compute_estimate()))
	}
	expect_true(all(is.na(des$get_X_raw()[["x3"]])))
	expect_false("x3" %in% colnames(des$get_X()))
	priv <- des$.__enclos_env__$private
	priv$verbose <- TRUE
	priv$model_matrix_stale <- TRUE
	expect_warning(des$get_X(), "Covariates missing for every subject.*imputation: x3")
})
