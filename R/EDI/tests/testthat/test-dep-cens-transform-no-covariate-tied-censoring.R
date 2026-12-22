# v1.0.7-TODO-252: InferenceSurvivalDepCensTransformRegr with no covariates (design [1, w]).
# Sleuth3::ex0431 (embedded below): 58 subjects, every control subject dead, and the only censored
# subjects are in the treatment arm, all censored at the same (largest) time. The design then
# fits the censored log-times exactly, so the censoring scale has no positive MLE (the
# likelihood rises without bound as sigma_cens -> 0) and every start fails. Before e8054fe8 the
# clamped fast_log_pnorm() zeroed the Mills ratio below -8, so LBFGS stopped early and reported
# an estimate; the exact log-CDF exposes the unbounded likelihood. The fit must name that reason,
# and ordinary (untied) censoring on the same no-covariate layout must still give a finite estimate.

.dc_no_cov_design = function(n = 58L, seed = 201L){
	set.seed(seed)
	des = DesignFixedBinaryMatch$new(n = n, response_type = "survival", m = rep(seq_len(n / 2L), each = 2L), verbose = FALSE)
	des$add_all_subjects_to_experiment(data.frame(row.names = seq_len(n)))
	des$assign_w_to_all_subjects()
	w = des$get_w()
	time = round(exp(rnorm(n, 3 + 0.3 * w, 0.8)), 1)
	dead = rep(1L, n)
	cens = which(w == 1)[1:3]
	dead[cens] = 0L
	time[cens] = c(15, 40, 90)
	des$add_all_subject_responses(ys = ifelse(dead == 1, time, NA),
		y_Ls = ifelse(dead == 1, NA, time), y_Rs = ifelse(dead == 1, NA, Inf))
	des
}

test_that("DepCensTransform with no covariates and untied censoring gives a finite estimate", {
	inf = InferenceSurvivalDepCensTransformRegr$new(.dc_no_cov_design(), verbose = FALSE)
	est = suppressWarnings(inf$compute_estimate(), classes = "edi_dep_cens_rho_boundary_warning")
	expect_true(is.finite(est))
	expect_lt(abs(est), 2)
})

# Sleuth3::ex0431 (Sleuth3 1.0-6, GPL (>= 2); redistribution "yes" in
# R/package_metadata/experimental_datasets.csv and dataset_license_audit.md): survival times,
# Censor (1 = censored), and Group as w, in the row order of R/package_tests/real_data_catalog.R.
.dc_ex0431 = list(
	time = c(2, 6, 8, 10, 12, 12, 14, 14, 14, 16, 16, 16, 18, 18, 18, 20, 22, 22, 26, 34, 36, 38, 40, 48,
		2, 2, 4, 4, 4, 6, 6, 8, 10, 10, 12, 14, 16, 16, 16, 18, 20, 22, 32, 36, 46, 46, 48, 48, 58, 58,
		66, 72, 72, 82, 122, 122, 122, 122),
	w = rep(c(0L, 1L), c(24L, 34L)),
	dead = rep(c(1L, 0L), c(55L, 3L))
)

test_that("DepCensTransform names the reason when the censored times are fit exactly (ex0431)", {
	d = .dc_ex0431
	des = DesignFixedBernoulli$new(n = 58L, response_type = "survival", prob_T = mean(d$w), verbose = FALSE)
	des$add_all_subjects_to_experiment(data.frame(row.names = seq_len(58L)))
	des$assign_w_to_all_subjects(w_precomputed = as.numeric(d$w))
	des$add_all_subject_responses(ys = ifelse(d$dead == 1, d$time, NA),
		y_Ls = ifelse(d$dead == 1, NA, d$time), y_Rs = ifelse(d$dead == 1, NA, Inf))
	inf = InferenceSurvivalDepCensTransformRegr$new(des, verbose = FALSE)
	est = suppressWarnings(inf$compute_estimate(), classes = "edi_nonestimable_estimate_warning")
	expect_true(is.na(est))
	expect_identical(inf$get_nonestimable_reason(), "dep_cens_censoring_times_fit_exactly")
})

# DECISION-v1.0.7-TODO-252 (b): the fit is refused up front when the likelihood provably has no
# maximum, even if some start would stop and report convergence. The check must not refuse a
# design whose censored log-times are fit exactly but whose MLE still exists, which happens when
# a dead subject outlives the exactly fitted censoring line.
.dc_unbounded_reason = function(time, dead, X){
	des = DesignFixedBernoulli$new(n = length(time), response_type = "survival", prob_T = 0.5, verbose = FALSE)
	des$add_all_subjects_to_experiment(data.frame(row.names = seq_along(time)))
	des$assign_w_to_all_subjects(w_precomputed = as.numeric(X[, 2]))
	des$add_all_subject_responses(ys = ifelse(dead == 1, time, NA),
		y_Ls = ifelse(dead == 1, NA, time), y_Rs = ifelse(dead == 1, NA, Inf))
	inf = InferenceSurvivalDepCensTransformRegr$new(des, verbose = FALSE)
	inf$.__enclos_env__$private$dep_cens_unbounded_likelihood_reason(X)
}

test_that("the unbounded-likelihood check flags ex0431 and spares a design with an MLE", {
	d = .dc_ex0431
	X = cbind(`(Intercept)` = 1, treatment = d$w)
	expect_identical(.dc_unbounded_reason(d$time, d$dead, X), "dep_cens_censoring_times_fit_exactly")

	# Censored subjects in both arms, each arm censored at one time, so [1, w] fits them exactly,
	# but a treated subject dies after the treated censoring time: the line cannot sit above it.
	w = rep(c(0, 1), each = 10)
	time = c(1:8, 20, 20, 1:7, 30, 15, 15)
	dead = c(rep(1, 8), 0, 0, rep(1, 8), 0, 0)
	expect_null(.dc_unbounded_reason(time, dead, cbind(1, w)))
	# The same layout with the late treated death moved before 15 is unbounded again.
	time[18] = 14
	expect_identical(.dc_unbounded_reason(time, dead, cbind(1, w)), "dep_cens_censoring_times_fit_exactly")
})

# v1.0.7-TODO-280: with every censored subject in one arm, the other arm's censoring mean runs to infinity, and rho is
# often on the kernel's clamp. Both are flat directions, so the shared stopping rule cannot pass; the kernel certifies the
# rest of the fit instead.
test_that("a DepCens fit on the rho clamp is certified, from every start, only where it is the maximum", {
	fit = EDI:::fast_dep_cens_transform_optim_cpp
	for (seed in c(201L, 205L, 218L)) {
		priv = InferenceSurvivalDepCensTransformRegr$new(.dc_no_cov_design(seed = seed), verbose = FALSE)$.__enclos_env__$private
		X = cbind(1, priv$w)
		b0 = EDI:::dep_cens_log_time_ols_start_cpp(X, priv$y)
		fits = lapply(c(-3, -2, 2, 3), function(a) fit(X, priv$y, priv$dead, warm_start_params = c(b0, b0, 0, 0, a), smart_cold_start = FALSE))
		expect_true(all(vapply(fits, `[[`, logical(1), "converged")), info = seed)
		best = fits[[which.min(vapply(fits, `[[`, numeric(1), "neg_loglik"))]]
		expect_true(best$rho_at_boundary, info = seed)
		expect_true(best$censoring_effect_unbounded, info = seed)
		expect_equal(abs(best$params[7]), 3, info = seed)
		expect_true(is.finite(best$vcov[2, 2]) && best$vcov[2, 2] > 0, info = seed)
		# no interior rho does better
		for (r in c(-2.5, -1, 0, 1, 2.5)) {
			inner = fit(X, priv$y, priv$dead, warm_start_params = replace(best$params, 7, r), smart_cold_start = FALSE,
				fixed_idx = 7L, fixed_values = r)
			expect_true(inner$converged, info = paste(seed, r))
			expect_gt(inner$neg_loglik, best$neg_loglik)
		}
	}
})

# DECISION-v1.0.7-TODO-280b: such a fit is reported with a warning.
.dc_rho_warnings = function(expr){
	found = list()
	value = withCallingHandlers(expr, edi_dep_cens_rho_boundary_warning = function(w) {
		found[[length(found) + 1L]] <<- w
		invokeRestart("muffleWarning")
	})
	list(value = value, warnings = found)
}

test_that("a DepCens fit with rho at its limit warns once per object, and not from resampling refits", {
	inf = InferenceSurvivalDepCensTransformRegr$new(.dc_no_cov_design(seed = 201L), verbose = FALSE)
	first = .dc_rho_warnings(inf$compute_estimate())
	expect_true(is.finite(first$value))
	expect_length(first$warnings, 1L)
	expect_equal(first$warnings[[1L]]$rho, tanh(3), tolerance = 1e-6)
	expect_match(conditionMessage(first$warnings[[1L]]), "may be too small", fixed = TRUE)
	again = .dc_rho_warnings({
		inf$compute_estimate()
		inf$compute_ci(procedure = edi_asymp(test = "lik_ratio"))
		suppressWarnings(inf$compute_ci(procedure = edi_bootstrap(B = 19)), classes = "edi_nonestimable_estimate_warning")
	})
	expect_length(again$warnings, 0L)
})

test_that("a DepCens fit with rho inside its limits does not warn", {
	set.seed(2)
	n = 200L
	des = DesignFixedBernoulli$new(n = n, response_type = "survival", verbose = FALSE)
	des$add_all_subjects_to_experiment(data.frame(x = rnorm(n)))
	des$assign_w_to_all_subjects()
	z = rnorm(n)
	t_event = exp(1 + 0.3 * des$get_w() + z)
	t_cens = exp(1.5 + 0.4 * z + sqrt(1 - 0.4^2) * rnorm(n))
	y = pmin(t_event, t_cens)
	dead = as.integer(t_event <= t_cens)
	des$add_all_subject_responses(ys = ifelse(dead == 1, y, NA), y_Ls = ifelse(dead == 1, NA, y), y_Rs = ifelse(dead == 1, NA, Inf))
	inf = InferenceSurvivalDepCensTransformRegr$new(des, verbose = FALSE)
	res = .dc_rho_warnings(inf$compute_estimate())
	expect_true(is.finite(res$value))
	expect_lt(abs(tail(inf$.__enclos_env__$private$cached_mod$b, 1L)), 3 - 1e-6)
	expect_length(res$warnings, 0L)
})
