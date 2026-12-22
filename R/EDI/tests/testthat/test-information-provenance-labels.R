# v1.1.0-TODO-313 (c): every likelihood class's information hooks against the label the registry gives them
# (EDI_INFERENCE_INFORMATION_PROVENANCE, inference_class_registry.R). For each class with a likelihood parameter
# layout, on a small fixture (n = 48; negative-binomial counts for the NB classes), at BOTH the full MLE and a null
# fit with the treatment coefficient fixed at a nonzero delta, the "fisher", "observed" and legacy hooks (what
# get_information_matrix() returns for each source) are compared with
#   - the observed information: a numDeriv Hessian of an independent R log-likelihood (binary GLMs, Poisson, NB,
#     truncated NB, cumulative-link ordinal, beta), else of the spec's neg_loglik / a C++ neg-loglik kernel at
#     perturbed parameters, else minus the symmetrised numDeriv Jacobian of the spec's score;
#   - the expected information, where feasible: closed forms (binary GLMs, Poisson), exact enumeration over the
#     outcome (cumulative-link ordinal, zero-truncated NB), or the exact plug-in of E[log y], E[log(1 - y)] (beta).
# A hook labelled "expected" must match the expected reference and, where observed and expected differ on the
# fixture, not the observed one; "observed" must match the observed reference; "equal_by_theory" must match both
# (at both points for equal_where = "everywhere", at the MLE only for "at_mle_only"). The negative controls at the
# end swap labels and check that the checker fails, so a mislabel like DECISION-v1.1.0-TODO-306 / -311a / -311d
# fails this test.
#
# Documented skips (no reference can be built without reimplementing the model in the test):
# - InferenceCountZeroInflatedNegBin entirely: its spec's score and hooks read only cached fit fields, its full fit
#   carries no derivatives, and there is no exported ZINB negative log-likelihood kernel;
# - the expected reference for InferencePropZeroOneInflatedBetaRegr (mixture likelihood; its beta part shares the
#   kernel checked on InferencePropBetaRegr);
# - the score sign: a reference built from the score Jacobian is normalised to a positive trace, since this test
#   checks which matrix a hook returns, not the sign convention of spec$score.

skip_on_cran()
skip_if_not_installed("numDeriv")

lbl_rel = function(a, b) {
	a = tryCatch(as.matrix(a), error = function(e) NULL); b = tryCatch(as.matrix(b), error = function(e) NULL)
	if (is.null(a) || is.null(b) || !identical(dim(a), dim(b)) || any(!is.finite(a)) || any(!is.finite(b))) return(NA_real_)
	norm(a - b, "F") / max(norm(b, "F"), 1e-12)
}

# A copy of `fit` at parameters `theta`, with every cached derivative / objective field removed, so hooks and
# scores recompute (the layouts are the registry's parameter_layout blocks).
lbl_fit_at = function(fit, theta) {
	f = fit
	for (nm in c("score", "observed_information", "fisher_information", "expected_information", "information",
			"hessian", "neg_loglik", "neg_ll", "neg_log_lik", "loglik", "rss", "vcov")) f[[nm]] = NULL
	nb = length(fit$b %||% fit$coefficients %||% numeric())
	for (nm in c("params", "par", "best_par")) if (!is.null(fit[[nm]])) f[[nm]] = theta
	if (!is.null(fit$b)) f$b = theta[seq_len(length(fit$b))]
	if (!is.null(fit$coefficients)) f$coefficients = theta[seq_len(length(fit$coefficients))]
	if (!is.null(fit$theta_hat)) f$theta_hat = exp(theta[nb + 1L])
	if (!is.null(fit$phi)) f$phi = exp(theta[nb + 1L])
	if (!is.null(fit$log_sigma) && length(theta) > nb) f$log_sigma = theta[nb + 1L]
	f
}

# Central-difference Hessian with steps 1e-4 * max(1, |x_i|) (second-order accurate; numDeriv's Richardson
# Hessian was unstable on the log-binomial likelihood near the edge of its feasible region).
lbl_hessian = function(f, x) {
	k = length(x); h = 1e-4 * pmax(1, abs(x)); H = matrix(0, k, k); f0 = f(x)
	for (i in seq_len(k)) for (j in i:k) {
		ei = replace(numeric(k), i, h[i]); ej = replace(numeric(k), j, h[j])
		H[i, j] = H[j, i] = if (i == j) (f(x + ei) - 2 * f0 + f(x - ei)) / h[i]^2 else
			(f(x + ei + ej) - f(x + ei - ej) - f(x - ei + ej) + f(x - ei - ej)) / (4 * h[i] * h[j])
	}
	H
}

lbl_theta = function(spec, fit) {
	if (is.function(spec$extract_start)) as.numeric(spec$extract_start(fit)) else as.numeric(fit$params %||% fit$b)
}

# ---- independent log-likelihoods and expected informations --------------------------------------------------

lbl_binary = function(linkinv, mu_eta) function(spec) {
	X = as.matrix(spec$X); y = as.numeric(spec$y)
	list(
		nll = function(t) { mu = pmin(pmax(linkinv(as.numeric(X %*% t)), 1e-15), 1 - 1e-15); -sum(y * log(mu) + (1 - y) * log(1 - mu)) },
		expected = function(t) {
			eta = as.numeric(X %*% t); mu = linkinv(eta)
			if (any(mu <= 1e-8 | mu >= 1 - 1e-8)) return(NULL)
			crossprod(X, X * (mu_eta(eta)^2 / (mu * (1 - mu))))
		})
}
lbl_poisson = function(spec) {
	X = as.matrix(spec$X); y = as.numeric(spec$y)
	list(nll = function(t) { eta = as.numeric(X %*% t); -sum(y * eta - exp(eta)) },
		expected = function(t) crossprod(X, X * exp(as.numeric(X %*% t))))
}
lbl_negbin = function(spec) {
	X = as.matrix(spec$X); y = as.numeric(spec$y); p = ncol(X)
	list(nll = function(t) -sum(stats::dnbinom(y, size = exp(t[p + 1L]), mu = exp(as.numeric(X %*% t[1:p])), log = TRUE)),
		expected = function(t) NULL)
}
# the zero-truncated NB count part of the hurdle (rows with y > 0)
lbl_truncated_negbin = function(spec) {
	pos = as.numeric(spec$y) > 0
	X = as.matrix(spec$X)[pos, , drop = FALSE]; y = as.numeric(spec$y)[pos]; p = ncol(X)
	logp = function(t, yy, XX) {
		mu = exp(as.numeric(XX %*% t[1:p])); r = exp(t[p + 1L])
		stats::dnbinom(yy, size = r, mu = mu, log = TRUE) - log1p(-stats::dnbinom(0, size = r, mu = mu))
	}
	list(nll = function(t) -sum(logp(t, y, X)),
		expected = function(t) {
			mu = exp(as.numeric(X %*% t[1:p])); r = exp(t[p + 1L])
			ymax = max(stats::qnbinom(1 - 1e-12, size = r, mu = mu), 5L)
			grid = expand.grid(i = seq_len(nrow(X)), yy = seq_len(ymax))
			pr = exp(logp(t, grid$yy, X[grid$i, , drop = FALSE]))
			G = numDeriv::jacobian(function(s) logp(s, grid$yy, X[grid$i, , drop = FALSE]), t)
			crossprod(G, G * pr)
		})
}
lbl_cumlink = function(cdf, eta_sign) function(spec) {
	X = as.matrix(spec$X); y = as.integer(factor(spec$y)); K = max(y); n = nrow(X); a = seq_len(K - 1L)
	probs = function(t) {
		Z = outer(eta_sign * as.numeric(X %*% t[-a]), t[a], "+")
		Fz = cbind(0, matrix(cdf(Z), n), 1)
		pmax(Fz[, -1L, drop = FALSE] - Fz[, -(K + 1L), drop = FALSE], 1e-300)
	}
	list(nll = function(t) -sum(log(probs(t)[cbind(seq_len(n), y)])),
		expected = function(t) {
			P = probs(t)
			G = numDeriv::jacobian(function(s) as.vector(log(probs(s))), t)
			crossprod(G, G * as.vector(P))
		})
}
lbl_beta = function(spec) {
	X = as.matrix(spec$X); y = as.numeric(spec$y); p = ncol(X)
	ll = function(t, Ly, L1y) {
		mu = stats::plogis(as.numeric(X %*% t[1:p])); phi = exp(t[p + 1L])
		sum(lgamma(phi) - lgamma(mu * phi) - lgamma((1 - mu) * phi) + (mu * phi - 1) * Ly + ((1 - mu) * phi - 1) * L1y)
	}
	list(nll = function(t) -ll(t, log(y), log1p(-y)),
		# the log-likelihood is linear in log y and log(1 - y): plugging in their expectations at t gives E[-H] exactly
		expected = function(t) {
			mu = stats::plogis(as.numeric(X %*% t[1:p])); phi = exp(t[p + 1L])
			Ly = digamma(mu * phi) - digamma(phi); L1y = digamma((1 - mu) * phi) - digamma(phi)
			-numDeriv::hessian(function(s) ll(s, Ly, L1y), t)
		})
}

lbl_reference_family = list(
	InferenceIncidLogRegr = lbl_binary(stats::plogis, stats::dlogis),
	InferenceIncidProbitRegr = lbl_binary(stats::pnorm, stats::dnorm),
	InferenceIncidLogBinomial = lbl_binary(exp, exp),
	InferenceIncidBinomialIdentityRiskDiff = lbl_binary(identity, function(eta) rep(1, length(eta))),
	InferenceCountPoisson = lbl_poisson,
	InferenceIncidModifiedPoisson = lbl_poisson,
	InferenceCountNegBin = lbl_negbin,
	InferenceCountHurdleNegBin = lbl_truncated_negbin,
	InferenceOrdinalPropOddsRegr = lbl_cumlink(stats::plogis, -1),
	InferenceOrdinalOrderedProbitRegr = lbl_cumlink(stats::pnorm, -1),
	InferenceOrdinalCauchitRegr = lbl_cumlink(stats::pcauchy, -1),
	InferenceOrdinalCloglogRegr = lbl_cumlink(function(z) -expm1(-exp(z)), 1),
	InferencePropBetaRegr = lbl_beta
)

# C++ neg-loglik kernels for classes whose spec reads only cached fit fields
lbl_reference_kernel = list(
	InferenceSurvivalGLMMWeibullFrailtyNormalOneLik = function(spec) function(t) get_weibull_frailty_neg_loglik_cpp(spec$X, spec$y, spec$dead, spec$group_id, t),
	InferenceOrdinalKKGLMM = function(spec) {
		if (is.null(spec$X) || is.null(spec$group_id)) return(NULL)
		y = as.integer(factor(spec$y)); function(t) get_ordinal_glmm_neg_loglik_cpp(spec$X, y, spec$group_id, t, max(y))
	}
)

# The observed and expected references at `fit` (NULL when none can be built), and how the observed one was built.
lbl_references = function(cl, spec, fit) {
	t0 = lbl_theta(spec, fit)
	fam = lbl_reference_family[[cl]]
	if (!is.null(fam)) {
		r = fam(spec)
		return(list(observed = lbl_hessian(r$nll, t0), expected = r$expected(t0), route = "independent"))
	}
	kern = lbl_reference_kernel[[cl]]
	nll = if (is.null(kern)) NULL else tryCatch(kern(spec), error = function(e) NULL)
	if (!is.null(nll)) {
		v0 = tryCatch(nll(t0), error = function(e) NA_real_)
		fv = as.numeric(fit$neg_loglik %||% fit$neg_ll %||% NA_real_)[1L]
		if (is.finite(v0) && (!is.finite(fv) || abs(v0 - fv) <= 1e-6 * max(1, abs(fv)))) {
			return(list(observed = lbl_hessian(nll, t0), expected = NULL, route = "kernel"))
		}
	}
	nll = function(t) as.numeric(tryCatch(spec$neg_loglik(lbl_fit_at(fit, t)), error = function(e) NA_real_))[1L]
	v0 = nll(t0); v1 = nll(t0 + 1e-3)
	if (is.finite(v0) && is.finite(v1) && abs(v1 - v0) > 1e-10) {
		return(list(observed = lbl_hessian(nll, t0), expected = NULL, route = "spec_neg_loglik"))
	}
	sc = function(t) as.numeric(spec$score(lbl_fit_at(fit, t)))
	s0 = tryCatch(sc(t0), error = function(e) NULL)
	if (is.null(s0) || length(s0) != length(t0) || any(!is.finite(s0)) ||
			isTRUE(all.equal(s0, tryCatch(sc(t0 + 1e-3), error = function(e) s0)))) return(NULL)
	J = numDeriv::jacobian(sc, t0)
	H = -(J + t(J)) / 2
	if (sum(diag(H)) < 0) H = -H
	list(observed = H, expected = NULL, route = "spec_score")
}

# The three hooks as get_information_matrix() resolves them.
lbl_hooks = function(private, spec, fit) {
	get = function(src) tryCatch(private$get_information_matrix(spec = spec, fit = fit, preference = src), error = function(e) NULL)
	legacy = tryCatch(if (is.function(spec$information)) spec$information(fit) else fit[["information"]], error = function(e) NULL)
	list(fisher = get("fisher"), observed = get("observed"), legacy = legacy)
}

# TRUE when `hook` is consistent with `label` (a provenance kind) at a point; a character reason otherwise.
lbl_check = function(label, hook, ref, prov, point, j, tol) {
	obs = ref$observed; ex = ref$expected
	near = function(m, r) { d = lbl_rel(m, r); is.finite(d) && d < tol }
	if (identical(label, "none")) return(if (is.null(hook)) TRUE else "a matrix where the label says none")
	if (is.null(hook)) return("no matrix")
	switch(label,
		observed = if (near(hook, obs)) TRUE else sprintf("not the observed information (rel %.2g)", lbl_rel(hook, obs)),
		expected = {
			if (is.null(ex)) return(NA)
			if (!near(hook, ex)) return(sprintf("not the expected information (rel %.2g)", lbl_rel(hook, ex)))
			if (isTRUE(lbl_rel(obs, ex) > 10 * tol) && near(hook, obs)) return("indistinguishable from the observed information")
			TRUE
		},
		equal_by_theory = {
			if (identical(prov$equal_where, "at_mle_only") && !identical(point, "mle")) return(NA)
			if (!near(hook, obs)) return(sprintf("not the observed information (rel %.2g)", lbl_rel(hook, obs)))
			if (!is.null(ex) && !near(hook, ex)) return(sprintf("not the expected information (rel %.2g)", lbl_rel(hook, ex)))
			TRUE
		},
		hybrid = {
			h = as.matrix(hook); o = as.matrix(obs)
			if (!identical(dim(h), dim(o))) return("wrong dimension")
			zero = abs(h) < 1e-12 & abs(o) > 1e-8
			# observed blocks, with the zeroed cross / fixed-coordinate entries
			if (!any(zero) && !near(h, o)) return("neither observed nor a zeroed-block variant")
			if (lbl_rel(h[!zero], o[!zero]) > max(tol, 0.05)) return(sprintf("observed blocks off (rel %.2g)", lbl_rel(h[!zero], o[!zero])))
			TRUE
		},
		kkt_at_boundary = NA,
		sprintf("unknown label %s", label))
}

# Classes whose hooks are finite-difference Hessians get a looser tolerance (the Poisson GLMM's Gauss-Hermite
# Hessian is 0.4% off its score Jacobian at the null fit).
lbl_tolerance = function(cl) {
	if (cl %in% c("InferenceIncidLogBinomial", "InferenceIncidBinomialIdentityRiskDiff", "InferenceCountZeroInflatedNegBin",
			"InferenceOrdinalStereotypeLogitRegr", "InferenceSurvivalDepCensTransformRegr", "InferenceOrdinalKKGLMM",
			"InferenceSurvivalGLMMWeibullFrailtyNormalOneLik", "InferenceSurvivalGLMMWeibullFrailtyLoggammaOneLik",
			"InferenceContinKKGLMM")) 2e-3 else if (cl == "InferenceCountKKGLMM") 1e-2 else 2e-4
}

lbl_nb_object = function(class_name) {
	n = 48L; seed = 20261212L
	set.seed(seed)
	X = data.frame(x1 = round(stats::rnorm(n), 6), x2 = rep(c(0, 1, 1, 0), length.out = n))
	des = DesignFixediBCRD$new(response_type = "count", n = n, seed = seed, design_formula = ~ x1 + x2)
	des$add_all_subjects_to_experiment(X)
	des$assign_w_to_all_subjects()
	w = as.integer(des$get_w() == 1)
	set.seed(seed + 1L)
	des$add_all_subject_responses(stats::rnbinom(n, size = 1.5, mu = exp(1 + 0.4 * w + 0.3 * X$x1)))
	inf = suppressWarnings(suppressMessages(get(class_name, envir = asNamespace("EDI"))$new(des)))
	try(inf$num_cores <- 1L, silent = TRUE)
	inf
}

# structural zeros and overdispersion, so the zero-inflated NB fit is interior (the shared fixture's zero part is
# separated, where the hooks hold a boundary block, not the full information)
lbl_zinb_object = function(n = 400L, seed = 1L) {
	set.seed(seed)
	X = data.frame(x1 = round(stats::rnorm(n), 6), x2 = rep(c(0, 1, 1, 0), length.out = n))
	des = DesignFixediBCRD$new(response_type = "count", n = n, seed = seed, design_formula = ~ x1 + x2)
	des$add_all_subjects_to_experiment(X)
	des$assign_w_to_all_subjects()
	w = as.integer(des$get_w() == 1)
	set.seed(seed + 1L)
	des$add_all_subject_responses(stats::rbinom(n, 1, 0.7) * stats::rnbinom(n, size = 3, mu = exp(1.4 + 0.4 * w + 0.3 * X$x1)))
	suppressWarnings(suppressMessages(InferenceCountZeroInflatedNegBin$new(des)))
}

lbl_object = function(cl) {
	if (cl == "InferenceCountZeroInflatedNegBin") return(lbl_zinb_object())
	if (cl %in% c("InferenceCountNegBin", "InferenceCountHurdleNegBin")) lbl_nb_object(cl) else unified_api_fixture_object(cl)
}

# Per class and point: the labels' verdicts (TRUE, NA = not checkable, or a reason).
lbl_evaluate = function(cl, provenance = EDI:::edi_information_provenance(cl)) {
	inf = lbl_object(cl)
	if (is.null(inf)) return(NULL)
	private = inf$.__enclos_env__$private
	spec = suppressWarnings(private$get_likelihood_test_spec())
	if (is.null(spec)) return(NULL)
	full = spec$full_fit %||% private$cached_mod
	bh = lbl_theta(spec, full)[spec$j]
	delta = if (abs(bh) > 0.1) bh / 2 else 0.2
	null_at = function(d) tryCatch(suppressWarnings(spec$fit_null(d)), error = function(e) NULL)
	points = list(mle = full, null = null_at(delta))
	# a full fit that carries no derivatives (the summary object of the zero-inflated NB): the null fit at beta_hat
	if (is.null(lbl_hooks(private, spec, full)$observed)) points$mle = null_at(bh)
	out = list()
	for (pt in names(points)) {
		fit = points[[pt]]
		if (is.null(fit)) { out[[pt]] = list(skip = "no fit"); next }
		ref = suppressWarnings(lbl_references(cl, spec, fit))
		if (is.null(ref)) { out[[pt]] = list(skip = "no reference (hooks and score read cached fields only)"); next }
		hooks = lbl_hooks(private, spec, fit)
		out[[pt]] = c(lapply(c(fisher = "fisher", observed = "observed", legacy = "legacy"), function(h)
			lbl_check(provenance[[h]], hooks[[h]], ref, provenance, pt, spec$j, lbl_tolerance(cl))), route = ref$route)
	}
	out
}

lbl_classes = function() {
	lp = EDI:::EDI_INFERENCE_LIKELIHOOD_PROPERTIES
	sort(names(Filter(function(p) !is.null(p$parameter_layout), lp)))
}

test_that("every likelihood class has a registry information provenance", {
	expect_setequal(names(EDI:::EDI_INFERENCE_INFORMATION_PROVENANCE), lbl_classes())
})

test_that("each information hook returns the matrix its registry label says, at the MLE and at a null fit", {
	verdicts = list()
	for (cl in lbl_classes()) {
		v = lbl_evaluate(cl)
		verdicts[[cl]] = v
		if (is.null(v)) next
		for (pt in names(v)) for (h in c("fisher", "observed", "legacy")) {
			r = v[[pt]][[h]]
			if (is.null(r) || isTRUE(is.na(r))) next
			expect_true(isTRUE(r), label = sprintf("%s %s hook at the %s (label %s, reference %s): %s", cl, h, pt,
				EDI:::edi_information_provenance(cl)[[h]], v[[pt]]$route %||% "-", if (isTRUE(r)) "" else r))
		}
	}
	# coverage: the classes whose observed hook was checked at both points (everything except the documented skips)
	checked = names(Filter(function(v) !is.null(v) && isTRUE(v$mle$observed) && isTRUE(v$null$observed), verdicts))
	expect_identical(setdiff(lbl_classes(), checked), character(0))
	# every class whose Fisher hook is labelled "expected" had an expected reference, except the documented ZOIB skip
	for (cl in names(verdicts)) {
		if (!identical(EDI:::edi_information_provenance(cl)$fisher, "expected") || cl == "InferencePropZeroOneInflatedBetaRegr") next
		expect_true(isTRUE(verdicts[[cl]]$mle$fisher) && isTRUE(verdicts[[cl]]$null$fisher), label = paste(cl, "expected hook checked at both points"))
	}
})

test_that("a mislabelled hook fails the check (negative controls)", {
	swap = function(cl, ...) utils::modifyList(EDI:::edi_information_provenance(cl), list(...))
	# DECISION-v1.1.0-TODO-311d: a probit "observed" hook that returned the expected matrix
	v = lbl_evaluate("InferenceIncidProbitRegr", swap("InferenceIncidProbitRegr", observed = "expected", fisher = "observed"))
	expect_false(isTRUE(v$mle$observed)); expect_false(isTRUE(v$mle$fisher))
	# DECISION-v1.1.0-TODO-306: beta regression's observed Hessian under the Fisher name
	v = lbl_evaluate("InferencePropBetaRegr", swap("InferencePropBetaRegr", fisher = "observed", observed = "expected"))
	expect_false(isTRUE(v$null$fisher)); expect_false(isTRUE(v$null$observed))
	# DECISION-v1.1.0-TODO-311a: the hurdle NB count part
	v = lbl_evaluate("InferenceCountHurdleNegBin", swap("InferenceCountHurdleNegBin", fisher = "observed"))
	expect_false(isTRUE(v$mle$fisher))
	# a cumulative-link class claiming its expected hook equals the observed information everywhere
	v = lbl_evaluate("InferenceOrdinalCauchitRegr", swap("InferenceOrdinalCauchitRegr", fisher = "equal_by_theory", equal_where = "everywhere"))
	expect_false(isTRUE(v$null$fisher))
	# an observed-only class claiming its Fisher hook is the expected information (NB beta block differs)
	v = lbl_evaluate("InferenceCountHurdleNegBin", swap("InferenceCountHurdleNegBin", observed = "expected"))
	expect_false(isTRUE(v$mle$observed))
})
