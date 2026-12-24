library(testthat)
library(EDI)

# v1.0.7-TODO-186 (negative binomial: v1.0.7-TODO-290): with no events in one arm the log rate ratio has no finite estimate. The Poisson fit stops near -21, and
# the Wald interval was narrow around it (such as [-21.7, -20.2], p = 0) without a warning, also on data without an effect.

quiet <- function(expr) suppressMessages(suppressWarnings(expr))
no_progress <- edi_control(show_progress = FALSE)
make_design <- function(zero_arm = NULL, x_zero = FALSE, n = 60L) {
	set.seed(5)
	des <- DesignFixediBCRD$new(n = n, response_type = "count", seed = 3L, verbose = FALSE)
	x <- rep(0:1, length.out = n)
	des$add_all_subjects_to_experiment(data.frame(x = x))
	des$assign_w_to_all_subjects()
	w <- des$get_w()
	y <- rpois(n, 0.8)
	if (!is.null(zero_arm)) y[w == zero_arm] <- 0
	if (x_zero) y[x == 1] <- 0
	des$add_all_subject_responses(y)
	list(des = des, y = y, w = w)
}

for (cls in c("InferenceCountPoisson", "InferenceCountQuasiPoisson", "InferenceCountRobustPoisson", "InferenceCountNegBin")) local({
	cl <- cls
	generator <- getExportedValue("EDI", cl)
	test_that(paste(cl, "gives no Wald result, with a warning, when an arm has no events"), {
		for (zero_arm in 0:1) for (formula in c(~1, ~x)) for (se in c("auto", "classical", "HC2")) {
			inf <- generator$new(make_design(zero_arm)$des, model_formula = formula, verbose = FALSE)
			expect_warning(ci <- inf$compute_ci(procedure = edi_wald(se = se)), class = "edi_wald_unavailable_warning")
			expect_true(all(is.na(as.numeric(ci))))
			expect_true(is.na(as.numeric(quiet(inf$compute_pval(procedure = edi_wald(se = se))))))
		}
	})
	test_that(paste(cl, "keeps its Wald interval when only a covariate is separated"), {
		inf <- generator$new(make_design(x_zero = TRUE)$des, model_formula = ~x, verbose = FALSE)
		ci <- as.numeric(quiet(inf$compute_ci(procedure = edi_wald(se = "HC2"))))
		expect_true(all(is.finite(ci)))
		expect_lt(max(abs(ci)), 3)
	})
})

test_that("the Poisson likelihood tests do not fall back on the jackknife interval there", {
	f <- make_design(1L)
	inf <- InferenceCountPoisson$new(f$des, model_formula = ~1, verbose = FALSE)
	for (test in c("lik_ratio", "score")) expect_true(all(is.na(as.numeric(quiet(inf$compute_ci(procedure = edi_asymp(test = test)))))))
	ref <- quiet(anova(glm(f$y ~ 1, family = poisson), glm(f$y ~ f$w, family = poisson), test = "LRT"))[["Pr(>Chi)"]][2L]
	expect_equal(as.numeric(quiet(inf$compute_pval(procedure = edi_asymp(test = "lik_ratio")))), ref, tolerance = 1e-5)
	expect_true(is.finite(as.numeric(quiet(inf$compute_pval(procedure = edi_randomization(r = 99L), control = no_progress)))))
})

test_that("the negative binomial keeps its likelihood-ratio p-value there", {
	for (zero_arm in 0:1) {
		f <- make_design(zero_arm)
		inf <- InferenceCountNegBin$new(f$des, model_formula = ~1, verbose = FALSE)
		expect_gt(abs(as.numeric(quiet(inf$compute_estimate()))), 15)
		p <- as.numeric(quiet(inf$compute_pval(procedure = edi_asymp(test = "lik_ratio"))))
		expect_true(is.finite(p) && p > 0 && p < 0.01)
	}
})

test_that("the hurdle and zero-inflated negative binomial have no Wald result there either", {
	for (generator in list(InferenceCountHurdleNegBin, InferenceCountZeroInflatedNegBin)) for (zero_arm in 0:1) for (formula in c(~1, ~x)) {
		inf <- generator$new(make_design(zero_arm)$des, model_formula = formula, verbose = FALSE)
		expect_warning(ci <- suppressMessages(suppressWarnings(inf$compute_ci(procedure = edi_wald()), classes = "edi_covariate_dropped_warning")),
			class = "edi_wald_unavailable_warning")
		expect_true(all(is.na(as.numeric(ci))))
		expect_true(is.na(as.numeric(quiet(inf$compute_pval(procedure = edi_wald())))))
	}
})
