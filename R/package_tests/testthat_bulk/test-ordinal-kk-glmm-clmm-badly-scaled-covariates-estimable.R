library(testthat)
library(EDI)

# v1.0.7-TODO-53: InferenceOrdinalKKGLMM / InferenceOrdinalKKCLMM returned NA on survival::colon
# with age x 1000 or age + 1e5: the random-intercept kernels (L-BFGS on raw columns) stopped with
# converged = FALSE. Badly scaled covariates are now standardized before the fit
# (edi_standardize_badly_scaled_covariates()), which leaves beta_T unchanged, so every variant gives
# the ordinal::clmm estimate.

colon_ordinal_design <- function() {
	skip_if_not_installed("survival")
	d <- subset(survival::colon, etype == 2 & rx %in% c("Obs", "Lev+5FU"))
	d <- d[stats::complete.cases(d), ]
	C <- data.frame(age = d$age, sex = d$sex, obstruct = d$obstruct, perfor = d$perfor, adhere = d$adhere,
		nodes = d$nodes, differ = d$differ, extent = d$extent, surg = d$surg)
	y <- as.integer(cut(d$time, stats::quantile(d$time, 0:4 / 4), include.lowest = TRUE))
	set.seed(2)
	des <- DesignFixedBinaryMatch$new(n = nrow(d), response_type = "ordinal", verbose = FALSE)
	des$add_all_subjects_to_experiment(C)
	des$assign_w_to_all_subjects()
	list(des = des, C = C, y = y)
}

test_that("ordinal KK GLMM and CLMM estimates do not depend on covariate scale", {
	f <- colon_ordinal_design()
	ests <- list()
	for (v in c("raw", "age1000", "age1e5")) {
		Cv <- f$C
		if (v == "age1000") Cv$age <- Cv$age * 1000
		if (v == "age1e5") Cv$age <- Cv$age + 1e5
		des <- f$des$clone(deep = TRUE)
		des$.__enclos_env__$private$X <- as.matrix(Cv)
		des$add_all_subject_responses(f$y)
		for (cls in c("InferenceOrdinalKKGLMM", "InferenceOrdinalKKCLMM")) {
			o <- get(cls)$new(des, verbose = FALSE)
			e <- suppressWarnings(o$compute_estimate())
			expect_false(o$is_nonestimable(), info = paste(v, cls))
			ests[[paste(v, cls)]] <- e
		}
	}
	expect_equal(unname(unlist(ests)), rep(-0.2673433, length(ests)), tolerance = 1e-5)
})

test_that("only badly scaled covariate columns are standardized", {
	df <- data.frame(w = c(0, 1, 0, 1), a = c(1, 2, 3, 4), b = c(1, 2, 3, 4) * 1e4, c = c(1, 2, 3, 4) + 1e5)
	out <- EDI:::edi_standardize_badly_scaled_covariates(df, keep = "w")
	expect_identical(out$w, df$w)
	expect_identical(out$a, df$a)
	expect_equal(out$b, as.numeric(scale(df$b)))
	expect_equal(out$c, as.numeric(scale(df$c)))
})
