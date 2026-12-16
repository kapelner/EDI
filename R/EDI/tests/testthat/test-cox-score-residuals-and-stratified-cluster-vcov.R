# v1.1.0-TODO-294 plan TODO-20 (hc_sandwich_standard_errors_all_classes.md): the Cox Lin-Wei score residuals come out
# of C++ (get_coxph_score_residuals_cpp(), and `score_residuals` / `vcov_model` on the fitters when `cluster` is
# given), and fast_stratified_coxph_regression_cpp() takes `cluster` (the robust vcov summed over strata).
#
# Checked against survival (EDI's partial likelihood is Breslow's, so the references use ties = "breslow"; the data
# have tied times): residuals(coxph, type = "score"); colSums against get_coxph_score_cpp() /
# get_stratified_coxph_score_cpp(); coxph(robust = TRUE) (HC0 = every unit its own cluster), coxph(cluster = id) and
# coxph(... + survival::strata(s), cluster = id) for the robust vcov; coxph's naive.var for `vcov_model`.

edi_ns = asNamespace("EDI")
K = function(name) get(name, envir = edi_ns, inherits = FALSE)

make_cox_data = function(n, seed) {
	set.seed(seed)
	X = cbind(treatment = rep(0:1, length.out = n), x1 = rnorm(n), x2 = rbinom(n, 1, 0.4))
	t_lat = rexp(n, 0.2 * exp(drop(X %*% c(0.5, -0.3, 0.25))))
	cens = rexp(n, 0.08)
	# Rounded to create tied event and censoring times.
	y = pmax(round(pmin(t_lat, cens), 1), 0.1)
	list(X = X, y = y, dead = as.numeric(t_lat <= cens), n = n)
}

cox_df = function(d, ...) data.frame(y = d$y, dead = d$dead, d$X, ...)

test_that("Cox score residuals equal residuals(coxph, type = 'score') (Breslow, tied times) and sum to the score", {
	skip_if_not_installed("survival")
	d = make_cox_data(120L, 41)
	expect_gt(sum(duplicated(d$y[d$dead == 1])), 0L)
	fit_r = survival::coxph(survival::Surv(y, dead) ~ treatment + x1 + x2, data = cox_df(d), ties = "breslow")
	U = K("get_coxph_score_residuals_cpp")(d$X, d$y, d$dead, as.numeric(stats::coef(fit_r)))
	expect_equal(unname(U), unname(residuals(fit_r, type = "score")), tolerance = 1e-8)
	beta_off = c(0.2, 0.1, -0.4)
	U_off = K("get_coxph_score_residuals_cpp")(d$X, d$y, d$dead, beta_off)
	expect_equal(colSums(U_off), as.numeric(K("get_coxph_score_cpp")(d$X, d$y, d$dead, beta_off)), tolerance = 1e-8)
	# Case weights: each row times its weight (residuals(type = "score") is unweighted in survival).
	wt = runif(d$n, 0.5, 2)
	fit_w = survival::coxph(survival::Surv(y, dead) ~ treatment + x1 + x2, data = cox_df(d), ties = "breslow",
		weights = wt)
	U_w = K("get_coxph_score_residuals_cpp")(d$X, d$y, d$dead, as.numeric(stats::coef(fit_w)), weights = wt)
	expect_equal(unname(U_w), unname(residuals(fit_w, type = "score") * wt), tolerance = 1e-8)
})

test_that("unstratified Cox fitter returns score residuals, the model vcov and the Lin-Wei robust / cluster vcov", {
	skip_if_not_installed("survival")
	d = make_cox_data(120L, 42)
	# HC0 (Lin-Wei robust = every unit its own cluster).
	fit_hc = K("fast_coxph_regression_cpp")(d$X, d$y, d$dead, cluster = seq_len(d$n))
	ref_hc = survival::coxph(survival::Surv(y, dead) ~ treatment + x1 + x2, data = cox_df(d), ties = "breslow",
		robust = TRUE)
	expect_equal(unname(fit_hc$vcov), unname(stats::vcov(ref_hc)), tolerance = 1e-7)
	expect_equal(unname(fit_hc$vcov_model), unname(ref_hc$naive.var), tolerance = 1e-7)
	expect_equal(unname(fit_hc$score_residuals), unname(residuals(ref_hc, type = "score")), tolerance = 1e-7)
	# The returned residuals reproduce the returned vcov through the sandwich engine (CR0a).
	expect_equal(K("hc_meat_cpp")(fit_hc$score_residuals, NULL, NULL, fit_hc$vcov_model, "HC0")$vcov, fit_hc$vcov,
		tolerance = 1e-12)
	# Clustered.
	id = sample(rep(seq_len(30L), each = 4L))
	fit_cl = K("fast_coxph_regression_cpp")(d$X, d$y, d$dead, cluster = id)
	ref_cl = survival::coxph(survival::Surv(y, dead) ~ treatment + x1 + x2, data = cox_df(d, id = id),
		ties = "breslow", cluster = id)
	expect_equal(unname(fit_cl$vcov), unname(stats::vcov(ref_cl)), tolerance = 1e-7)
	expect_equal(K("hc_meat_cpp")(fit_cl$score_residuals, NULL, NULL, fit_cl$vcov_model, "CR0a", cluster_ids = id)$vcov,
		fit_cl$vcov, tolerance = 1e-12)
	# Without `cluster` the result is as before: no new fields, vcov = the model vcov.
	fit_plain = K("fast_coxph_regression_cpp")(d$X, d$y, d$dead)
	expect_null(fit_plain$score_residuals)
	expect_null(fit_plain$vcov_model)
	expect_equal(fit_plain$vcov, fit_cl$vcov_model, tolerance = 1e-12)
	expect_error(K("fast_coxph_regression_cpp")(d$X, d$y, d$dead, cluster = id[-1]), "one entry per row")
})

test_that("stratified Cox score residuals and cluster vcov match coxph(... + survival::strata(s), cluster = id)", {
	skip_if_not_installed("survival")
	d = make_cox_data(150L, 43)
	# Unsorted, unequal strata so the per-stratum rows must be mapped back to input order.
	s = sample(rep(c(7L, 2L, 5L, 9L), times = c(50L, 30L, 45L, 25L)))
	id = sample(rep(seq_len(50L), each = 3L))
	ref_s = survival::coxph(survival::Surv(y, dead) ~ treatment + x1 + x2 + survival::strata(s), data = cox_df(d, s = s),
		ties = "breslow")
	beta_s = as.numeric(stats::coef(ref_s))
	U_s = K("get_coxph_score_residuals_cpp")(d$X, d$y, d$dead, beta_s, strata = s)
	expect_equal(unname(U_s), unname(residuals(ref_s, type = "score")), tolerance = 1e-8)
	beta_off = c(-0.1, 0.3, 0.2)
	expect_equal(colSums(K("get_coxph_score_residuals_cpp")(d$X, d$y, d$dead, beta_off, strata = s)),
		as.numeric(K("get_stratified_coxph_score_cpp")(d$X, d$y, d$dead, s, beta_off)), tolerance = 1e-8)

	fit_cl = K("fast_stratified_coxph_regression_cpp")(d$X, d$y, d$dead, strata = s, cluster = id)
	ref_cl = survival::coxph(survival::Surv(y, dead) ~ treatment + x1 + x2 + survival::strata(s),
		data = cox_df(d, s = s, id = id), ties = "breslow", cluster = id)
	expect_equal(as.numeric(fit_cl$coefficients), as.numeric(stats::coef(ref_cl)), tolerance = 1e-7)
	expect_equal(unname(fit_cl$vcov), unname(stats::vcov(ref_cl)), tolerance = 1e-7)
	expect_equal(unname(fit_cl$vcov_model), unname(ref_cl$naive.var), tolerance = 1e-7)
	expect_equal(unname(fit_cl$score_residuals), unname(residuals(ref_cl, type = "score")), tolerance = 1e-7)
	# HC0 on the stratified fit = coxph(strata(s), robust = TRUE).
	fit_hc = K("fast_stratified_coxph_regression_cpp")(d$X, d$y, d$dead, strata = s, cluster = seq_len(d$n))
	ref_hc = survival::coxph(survival::Surv(y, dead) ~ treatment + x1 + x2 + survival::strata(s), data = cox_df(d, s = s),
		ties = "breslow", robust = TRUE)
	expect_equal(unname(fit_hc$vcov), unname(stats::vcov(ref_hc)), tolerance = 1e-7)
	# Without `cluster` the result is unchanged (model-based vcov, no new fields).
	fit_plain = K("fast_stratified_coxph_regression_cpp")(d$X, d$y, d$dead, strata = s)
	expect_null(fit_plain$score_residuals)
	expect_equal(unname(fit_plain$vcov), unname(ref_s$var), tolerance = 1e-7)
	expect_error(K("fast_stratified_coxph_regression_cpp")(d$X, d$y, d$dead, strata = s, cluster = id[-1]),
		"one entry per row")
	# Weighted stratified cluster fit = coxph(weights =, strata(s), cluster = id).
	wt = runif(d$n, 0.5, 2)
	fit_w = K("fast_stratified_coxph_regression_cpp")(d$X, d$y, d$dead, strata = s, weights = wt, cluster = id)
	ref_w = survival::coxph(survival::Surv(y, dead) ~ treatment + x1 + x2 + survival::strata(s),
		data = cox_df(d, s = s, id = id), ties = "breslow", cluster = id, weights = wt)
	expect_equal(unname(fit_w$vcov), unname(stats::vcov(ref_w)), tolerance = 1e-6)
})

test_that("pair-stratified Cox with pair clusters (KK layout) matches coxph(strata(pair), cluster = pair)", {
	skip_if_not_installed("survival")
	d = make_cox_data(64L, 44)
	# 24 pairs plus 16 reservoir subjects: pairs are strata and clusters; the reservoir is one stratum, each
	# reservoir subject its own cluster.
	pair = c(rep(seq_len(24L), each = 2L), rep(0L, 16L))
	perm = sample(d$n)
	pair = pair[perm]
	strata = ifelse(pair == 0L, 1000L, pair)
	cl = ifelse(pair == 0L, 2000L + seq_len(d$n), pair)
	fit = K("fast_stratified_coxph_regression_cpp")(d$X, d$y, d$dead, strata = as.integer(strata), cluster = as.integer(cl))
	ref = survival::coxph(survival::Surv(y, dead) ~ treatment + x1 + x2 + survival::strata(strata),
		data = cox_df(d, strata = strata, cl = cl), ties = "breslow", cluster = cl)
	expect_equal(as.numeric(fit$coefficients), as.numeric(stats::coef(ref)), tolerance = 1e-7)
	expect_equal(unname(fit$vcov), unname(stats::vcov(ref)), tolerance = 1e-7)
	expect_equal(unname(fit$vcov_model), unname(ref$naive.var), tolerance = 1e-7)
})
