# Generates fixtures/aft_survreg_golden.rds, the frozen survival::survreg() reference for
# test-native-location-scale-aft-matches-survreg-golden.R (EDI's native Weibull / lognormal /
# log-logistic AFT kernel, fast_location_scale_aft_regression_cpp()) and the KK21 / KK21stepwise
# survival covariate weights as the survreg-based weight code computed them before it was replaced
# by the native kernel (2026-12).
#
# Run from the repo root (a git checkout containing commit b30ad115) with EDI loadable:
#   Rscript R/package_tests/testthat_bulk/fixtures/aft_survreg_golden_generate.R
#
# Cases: n in {10, 25, 60, 200, 1000} x target censoring {0, 0.3, 0.8} x p in {1, 2, 3} covariates
# (one binary when p >= 2), times rounded to 1 decimal (ties) in every third case. The survreg
# reference uses rel.tolerance = 1e-12, maxiter = 200, so its own stopping rule is not what limits
# the comparison; a fit is recorded as not converged when survreg used every iteration or errored.

suppressMessages(pkgload::load_all("R/EDI", compile = FALSE, quiet = TRUE))
stopifnot(requireNamespace("survival", quietly = TRUE))

dists = c("weibull", "lognormal", "loglogistic")
ctrl = survival::survreg.control(maxiter = 200, rel.tolerance = 1e-12, outer.max = 10)

ref_fit = function(y, dead, X, dist){
	df = data.frame(X)
	f = tryCatch(suppressWarnings(survival::survreg(survival::Surv(y, dead) ~ ., data = df, dist = dist, control = ctrl)),
		error = function(e) NULL)
	if (is.null(f)) return(list(ok = FALSE))
	list(
		ok = f$iter < ctrl$maxiter && all(is.finite(f$coefficients)),
		params = unname(c(f$coefficients, log(f$scale))),
		vcov = unname(f$var),
		loglik = f$loglik[2]
	)
}

# The survreg-based weight code as it stood before the native kernel: robust_survreg_with_surv_object()
# is taken verbatim from commit b30ad115 (the last commit with it), evaluated over the EDI namespace,
# followed by the callers' coefficient-table reads (design_seq_one_by_one_KK21*.R at that commit).
old_env = new.env(parent = asNamespace("EDI"))
eval(parse(text = system2("git", c("show", "b30ad115:R/EDI/R/helper_robust_regression.R"), stdout = TRUE)), envir = old_env)
old_abs_z = function(y, dead, cov, dist){
	mod = old_env$robust_survreg_with_surv_object(survival::Surv(y, dead), cov, dist = dist, jitter_seed = NULL)
	if (is.null(mod)) return(NULL)
	tab = suppressWarnings(summary(mod)$table)
	if (any(is.nan(tab))) return(NULL)
	if (nrow(tab) >= 2) abs(tab[2, 3]) else NA
}
old_kk21_weight = function(x, y, dead, j){
	for (dist in dists){
		w = old_abs_z(y, dead, x[, j], dist)
		if (is.null(w)) next
		if (!is.na(w)) return(w)
	}
	NA_real_  # the old code then fell back to OLS on log(y); recorded as NA (not a survreg weight)
}
old_stepwise_weights = function(X, y, dead, ws){
	p = ncol(X); weights = rep(NA_real_, p); dropped = integer(0); X_sw = X[, integer(0), drop = FALSE]
	repeat {
		todo = setdiff(seq_len(p), dropped)
		if (!length(todo)) break
		z = rep(NA_real_, p)
		for (j in todo){
			val = NA_real_
			for (dist in dists){
				w = old_abs_z(y, dead, cbind(X[, j], X_sw, ws), dist)
				if (is.null(w)) break
				if (!is.na(w)){ val = w; break }
			}
			if (is.na(val)){
				ols = lm(log(y) ~ cbind(X[, j], X_sw, ws))
				val = abs(stats::coef(suppressWarnings(summary(ols)))[2, 3])
			}
			z[j] = val
		}
		if (all(is.na(z[todo]))) break
		jm = which.max(z); weights[jm] = z[jm]; dropped = c(dropped, jm); X_sw = cbind(X_sw, X[, jm])
	}
	weights
}

cases = list()
k = 0L
for (n in c(10L, 25L, 60L, 200L, 1000L)) for (cens in c(0, 0.3, 0.8)) for (p in 1:3){
	k = k + 1L
	set.seed(1000L + k, kind = "Mersenne-Twister", normal.kind = "Inversion", sample.kind = "Rejection")
	X = matrix(rnorm(n * p), n, p)
	if (p >= 2) X[, 2] = rbinom(n, 1, 0.5)
	colnames(X) = paste0("x", seq_len(p))
	t_event = exp(0.5 + drop(X %*% seq(0.4, by = -0.25, length.out = p)) + 0.7 * log(rexp(n)))
	y = t_event; dead = rep(1, n)
	if (cens > 0){
		cr = uniroot(function(r) mean(rexp(n * 20, r) < rep(t_event, 20)) - cens, c(1e-4, 1e4))$root
		ct = rexp(n, cr)
		y = pmin(t_event, ct); dead = as.numeric(t_event <= ct)
	}
	if (k %% 3L == 0L) y = pmax(round(y, 1), 0.1)
	ws = rep(0:1, length.out = n)
	fits = lapply(dists, function(d) ref_fit(y, dead, X, d)); names(fits) = dists
	cases[[k]] = list(n = n, target_censoring = cens, p = p, ties = (k %% 3L == 0L), X = X, y = y, dead = dead, w = ws,
		survreg = fits,
		kk21_old_weights = vapply(seq_len(p), function(j) old_kk21_weight(X, y, dead, j), numeric(1)),
		kk21_stepwise_old_weights = old_stepwise_weights(X, y, dead, ws))
}

out = list(
	cases = cases,
	survival_version = as.character(utils::packageVersion("survival")),
	r_version = R.version.string,
	generated = as.character(Sys.Date())
)
saveRDS(out, "R/package_tests/testthat_bulk/fixtures/aft_survreg_golden.rds", version = 2)
cat("wrote", length(cases), "cases; survival", out$survival_version, "\n")
