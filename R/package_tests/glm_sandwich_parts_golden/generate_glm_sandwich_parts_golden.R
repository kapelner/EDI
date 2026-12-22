# Generates R/EDI/tests/testthat/fixtures/glm_sandwich_parts_golden.R for
# test-glm-fitters-sandwich-parts.R (v1.1.0-TODO-294, plan TODO-14 to TODO-16:
# new_feature_plans/v1_1_0/hc_sandwich_standard_errors_all_classes.md).
#
# Records, per case, the inputs and every element each fitter returned BEFORE the sandwich_parts / X_fit
# additions (generated 2026-12-06 from that day's EDI build). Elements added by those TODOs
# (sandwich_parts, X_fit, the G-computation delta-method gradients) are dropped, so rerunning the script on
# a newer build records the same pre-existing elements. Doubles are written in hex so they round-trip.
#
# Run from R/ (the repo's R directory):
#   Rscript package_tests/glm_sandwich_parts_golden/generate_glm_sandwich_parts_golden.R
# with EDI loadable (library(EDI) or pkgload::load_all("EDI", compile = FALSE) beforehand via EDI_LOAD_ALL=1).

if (identical(Sys.getenv("EDI_LOAD_ALL"), "1")) {
	pkgload::load_all("EDI", compile = FALSE, quiet = TRUE)
} else {
	suppressPackageStartupMessages(library(EDI))
}
edi_ns = asNamespace("EDI")
K = function(name) get(name, envir = edi_ns, inherits = FALSE)

new_elements = c("sandwich_parts", "X_fit", "grad_rd", "grad_log_rr", "grad_md", "newton_decrement", "decrement_plateau")

set.seed(20261206)
n = 80
w = rep(0:1, length.out = n)
x1 = rnorm(n)
x2 = rnorm(n)
X = cbind(1, w, x1, x2)
colnames(X) = c("(Intercept)", "treatment", "x1", "x2")
X_rd = cbind(X, x12 = x1 + x2)                # rank-deficient: x12 = x1 + x2
eta = -0.3 + 0.6 * w + 0.5 * x1 - 0.4 * x2
y_bin = rbinom(n, 1, plogis(eta))
y_frac = plogis(eta + rnorm(n, sd = 0.8))     # fractional response in (0, 1)
y_probit = rbinom(n, 1, pnorm(0.7 * eta))
y_pois = rpois(n, exp(0.4 + 0.3 * w + 0.3 * x1 - 0.2 * x2))
y_nb = rnbinom(n, mu = exp(0.6 + 0.4 * w + 0.3 * x1 - 0.2 * x2), size = 1.5)
y_nb_pois = rpois(n, exp(0.2 + 0.1 * x1))     # NB fit near the Poisson boundary
y_logbin = rbinom(n, 1, exp(-1.6 + 0.4 * w + 0.2 * x1 - 0.2 * x2))
y_identbin = rbinom(n, 1, pmin(pmax(0.35 + 0.2 * w + 0.08 * x1, 0.05), 0.95))
cl = rep(seq_len(n / 2), each = 2)[sample.int(n)]

fixed2 = list(fixed_idx = 2L, fixed_values = 0)
glm_cases = function(fn, y, extra = list()) {
	list(
		basic = list(fn = fn, args = c(list(X = X, y = y), extra)),
		fixed = list(fn = fn, args = c(list(X = X, y = y), fixed2, extra)),
		rankdef = list(fn = fn, args = c(list(X = X_rd, y = y), extra))
	)
}
cases = c(
	setNames(glm_cases("fast_logistic_regression_with_var_cpp", y_bin), paste0("logit_", c("basic", "fixed", "rankdef"))),
	list(fraclogit_basic = list(fn = "fast_logistic_regression_with_var_cpp", args = list(X = X, y = y_frac))),
	setNames(glm_cases("fast_probit_regression_with_var_cpp", y_probit), paste0("probit_", c("basic", "fixed", "rankdef"))),
	setNames(glm_cases("fast_poisson_regression_with_var_cpp", y_pois), paste0("poisson_", c("basic", "fixed", "rankdef"))),
	setNames(glm_cases("fast_quasipoisson_regression_with_var_cpp", y_nb), paste0("quasipoisson_", c("basic", "fixed", "rankdef"))),
	setNames(glm_cases("fast_log_binomial_regression_with_var_cpp", y_logbin), paste0("logbin_", c("basic", "fixed", "rankdef"))),
	setNames(glm_cases("fast_identity_binomial_regression_with_var_cpp", y_identbin), paste0("identbin_", c("basic", "fixed", "rankdef"))),
	list(
		negbin_basic = list(fn = "fast_neg_bin_with_var_cpp", args = list(X = X, y = y_nb)),
		negbin_fixed = list(fn = "fast_neg_bin_with_var_cpp", args = list(X = X, y = y_nb, fixed_idx = 2L, fixed_values = 0)),
		negbin_fixed_theta = list(fn = "fast_neg_bin_with_var_cpp", args = list(X = X, y = y_nb, fixed_idx = 5L, fixed_values = log(2))),
		negbin_rankdef = list(fn = "fast_neg_bin_with_var_cpp", args = list(X = X_rd, y = y_nb)),
		negbin_poisson_boundary = list(fn = "fast_neg_bin_with_var_cpp", args = list(X = X, y = y_nb_pois)),
		negbin_tight = list(fn = "fast_neg_bin_with_var_cpp", args = list(X = X, y = y_nb, eps_g = 1e-10, maxit = 5000L)),
		ols_basic = list(fn = "fast_ols_with_var_cpp", args = list(X = X, y = y_bin, j = 2L)),
		ols_fixed = list(fn = "fast_ols_with_var_cpp", args = list(X = X, y = y_bin, j = 2L, fixed_idx = 3L, fixed_values = 0.1)),
		ols_rankdef = list(fn = "fast_ols_with_var_cpp", args = list(X = X_rd, y = y_bin, j = 2L))
	)
)

fit_logit = K("fast_logistic_regression_with_var_cpp")(X = X, y = y_bin)
mu_logit = as.numeric(plogis(X %*% fit_logit$b))
fit_frac = K("fast_logistic_regression_with_var_cpp")(X = X, y = y_frac)
mu_frac = as.numeric(plogis(X %*% fit_frac$b))
cases = c(cases, list(
	gcomp_logistic = list(fn = "gcomp_logistic_post_fit_cpp",
		args = list(X_fit = X, y = y_bin, coef_hat = as.numeric(fit_logit$b), mu_hat = mu_logit, j_treat = 2L)),
	gcomp_fractional = list(fn = "gcomp_fractional_logit_post_fit_cpp",
		args = list(X_fit = X, y = y_frac, coef_hat = as.numeric(fit_frac$b), mu_hat = mu_frac, j_treat = 2L)),
	gcomp_cluster = list(fn = "gcomp_logistic_cluster_post_fit_cpp",
		args = list(X_fit = X, y = y_bin, coef_hat = as.numeric(fit_logit$b), mu_hat = mu_logit,
			cluster_id = as.integer(cl), j_treat = 2L))
))

run = function(cs) tryCatch(do.call(K(cs$fn), cs$args), error = function(e) list(error = conditionMessage(e)))
for (nm in names(cases)) {
	out = run(cases[[nm]])
	cases[[nm]]$expected = out[setdiff(names(out), new_elements)]
}

glm_sandwich_parts_golden = cases
out_file = file.path("EDI", "tests", "testthat", "fixtures", "glm_sandwich_parts_golden.R")
con = file(out_file, "w")
writeLines(c(
	"# Golden inputs and outputs for test-glm-fitters-sandwich-parts.R (v1.1.0-TODO-294,",
	"# hc_sandwich_standard_errors_all_classes.md TODO-14 to TODO-16): every element the GLM / NegBin / OLS _with_var fitters and the",
	"# logistic G-computation post-fit functions returned before the sandwich_parts / X_fit additions (the EDI build of",
	"# 2026-12-06). Doubles are written in hex so they round-trip exactly. Generated by",
	"# R/package_tests/glm_sandwich_parts_golden/generate_glm_sandwich_parts_golden.R, do not edit by hand.",
	"glm_sandwich_parts_golden = "), con)
dput(glm_sandwich_parts_golden, file = con,
	control = c("keepNA", "keepInteger", "niceNames", "showAttributes", "hexNumeric"))
close(con)
cat("wrote", out_file, "with", length(cases), "cases\n")
