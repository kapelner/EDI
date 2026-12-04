library(testthat)
library(EDI)

# v1.0.7-TODO-52: drop_linearly_dependent_cols() ran its rank test on the raw design matrix,
# so at a large covariate offset (survival::colon, age + 3e4) Eigen's rank came out 10 of 11
# and an innocent column (surg) was dropped silently: InferenceContinOLS gave 167.94 against
# lm's 163.77. The rank test now runs on a centred, unit-norm copy.

colon_ols <- function(shift = 0, mult = 1) {
	skip_if_not_installed("survival")
	d <- subset(survival::colon, etype == 2 & rx %in% c("Obs", "Lev+5FU"))
	d <- d[stats::complete.cases(d), ]
	w <- as.numeric(d$rx == "Lev+5FU")
	Xc <- data.frame(age = d$age * mult + shift, sex = d$sex, obstruct = d$obstruct, perfor = d$perfor,
		adhere = d$adhere, nodes = d$nodes, differ = d$differ, extent = d$extent, surg = d$surg)
	list(d = d, w = w, Xc = Xc)
}

test_that("a large covariate offset or scale no longer drops an independent column", {
	for (v in list(c(0, 1), c(3e4, 1), c(1e5, 1), c(0, 1000))) {
		f <- colon_ols(v[1], v[2])
		M <- cbind(1, f$w, as.matrix(f$Xc))
		expect_identical(EDI:::drop_linearly_dependent_cols(M)$js, seq_len(ncol(M)), info = paste(v, collapse = ","))
		reduced <- EDI:::edi_reduce_preserve_cols(M, 1:2, treatment_col = 2L)
		expect_identical(reduced$keep, seq_len(ncol(M)), info = paste(v, collapse = ","))
		expect_identical(reduced$X, M)
		implicit <- EDI:::edi_reduce_preserve_cols(M[, -1, drop = FALSE], 1L, implicit_intercept = TRUE)
		expect_identical(implicit$keep, seq_len(ncol(M) - 1L))
		des <- DesignFixedBernoulli$new(n = nrow(f$d), response_type = "continuous", verbose = FALSE)
		des$add_all_subjects_to_experiment(f$Xc)
		des$.__enclos_env__$private$w <- f$w
		des$add_all_subject_responses(f$d$time)
		ref <- stats::coef(stats::lm(f$d$time ~ f$w + ., data = f$Xc))[[2L]]
		expect_equal(InferenceContinOLS$new(des, verbose = FALSE)$compute_estimate(), ref, tolerance = 1e-8,
			info = paste(v, collapse = ","))
	}
})

test_that("genuinely collinear columns are still dropped, at any offset", {
	f <- colon_ols()
	for (shift in c(0, 1e5)) {
		M <- cbind(1, f$w, f$Xc$age + shift, 2 * f$Xc$age + 3, f$Xc$sex)
		expect_identical(EDI:::drop_linearly_dependent_cols(M)$js, c(1L, 2L, 3L, 5L))
		expect_identical(EDI:::edi_reduce_preserve_cols(M, 1:2)$keep, c(1L, 2L, 3L, 5L))
	}
	M <- cbind(1, f$w, f$Xc$age, f$Xc$age)
	expect_length(EDI:::drop_linearly_dependent_cols(M, required_cols = 1:2)$js, 3L)
})
