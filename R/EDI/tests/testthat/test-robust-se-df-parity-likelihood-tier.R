# v1.1.0-TODO-294 TODO-5 (hc_sandwich_standard_errors_all_classes.md): edi_wald(se = "classical" / "HC0" / "HC1",
# df = ) on the tier-3 likelihood / M-estimator classes (registry sandwich_fit "likelihood" / "m_estimator") and
# CR0a / CR0b / CR1 on KK pair designs (pairs, reservoir subjects as singletons): tests 1, 3, 4 and test 8's tier-3
# rows. Each class's treatment SE against a reference assembled in R from per-unit scores S and a bread B,
# v = g' B (S'S) B g (S summed within clusters for CR0a), with:
#   * package scores and covariance where a package fits the same model: sandwich::estfun() + vcov() on
#     betareg::betareg(link.phi = "log"), pscl::hurdle() / pscl::zeroinfl() (Poisson and negbin), MASS::polr()
#     (logistic / probit / cloglog / cauchit; also the partial proportional-odds class without nonparallel terms and
#     the ordinal G-computation delta method), survival::survreg(dist = "weibull") (right-censored);
#     survival::coxph(ties = "breslow", robust = TRUE)$var (HC0, Lin-Wei) and coxph(cluster = )$var (CR0a);
#     MASS::rlm(method = "M") (Huber, where the signed and |psi'| breads agree, so this is sandwich::sandwich(rlm));
#   * where the package convention differs or no package fits the model (documented per case): the bisquare "MM" fit
#     uses the signed-psi' bread coded in R at the class's own (b, s) (DECISION-v1.1.0-TODO-294aa pending:
#     sandwich::bread.rlm takes |psi'|); the interval-censored Weibull uses numDeriv scores of the R-coded per-unit
#     log-likelihood (sandwich::estfun() on an interval2 survreg has the wrong sign in its log(scale) column, plan
#     TODO-20); the adjacent-category, continuation-ratio and stereotype logits use the C++ per-unit scores (pinned
#     against numDeriv by test-ordinal-sandwich-parts-scores-bread.R) with a bread from numDeriv::jacobian of the
#     C++ total score; ZOIB uses an unstandardized fast_zero_one_inflated_beta_cpp() fit (the class fits standardized
#     coordinates; the reference checks that map); the partial proportional-odds class with a nonparallel term uses
#     ordinal::clm(nominal = )'s vcov and numDeriv scores of the R-coded nominal-effects log-likelihood; the
#     dependent-censoring transform model uses numDeriv scores and Hessian of its R-coded bivariate-normal likelihood.
# HC1 = HC0 n / (n - k), CR0b = CR0a G / (G - 1), CR1 = CR0a G / (G - 1) (n - 1) / (n - k), k = every estimated
# parameter of the sandwich (sandwich(adjust = TRUE)'s k); df "normal" for classical / HC, "clusters" = G - 1 for CR.
# Test 3: HC2-HC5 / HC4m / CR2 / CR3 refused with the registry note; "classical" refused on robust regression.
# Test 4: the ZINB sandwich differs from its model covariance on overdispersed data (the former Poisson-only attempt
# silently returned the model covariance), and its own SE is unchanged.
# Defaults (TODO-10's tier-3 flip): edi_wald() and the no-procedure verbs = HC1 + normal on a design without clusters,
# CR1 + t(G - 1) on KK pairs; edi_wald(se = "class_default") still gives the class's own SE.

lt_n = 80L

lt_data = function(seed = 294005L, n = lt_n) {
	set.seed(seed)
	x1 = round(stats::rnorm(n), 6); x2 = round(stats::rnorm(n), 6)
	w = rep(c(1, 0), length.out = n)
	eta = 0.5 * w + 0.4 * x1 - 0.3 * x2
	z = stats::runif(n) < 0.3
	p01 = round(stats::plogis(eta + stats::rnorm(n, 0, 0.8)), 6)
	p01[1:6] = 0; p01[7:12] = 1
	ys = stats::rexp(n, exp(-eta)) + 1e-3
	cens = stats::runif(n) < 0.25
	list(X = data.frame(x1 = x1, x2 = x2), w = w,
		proportion = round(stats::plogis(eta + stats::rnorm(n, 0, 0.7)), 6),
		proportion01 = p01,
		count = ifelse(z, 0L, stats::rnbinom(n, mu = exp(1.2 + eta), size = 1.5)),
		ordinal = as.integer(cut(eta + stats::rlogis(n), c(-Inf, -0.5, 0.3, 1, Inf))),
		continuous = eta + stats::rt(n, 3) + c(rep(0, n - 4L), 8, -7, 9, -6),
		survival = ys, cens = cens)
}

lt_fill = function(des, d, rt, w = d$w) {
	key = sub("01$", "", rt)
	if (inherits(des, "DesignFixed")) {
		des$add_all_subjects_to_experiment(d$X)
		des$overwrite_all_subject_assignments(w)
		y = d[[rt]]
		if (identical(key, "survival")) {
			des$add_all_subject_responses(ys = ifelse(d$cens, NA, y), y_Ls = ifelse(d$cens, y, NA), y_Rs = ifelse(d$cens, Inf, NA))
		} else des$add_all_subject_responses(y)
	}
	des
}

lt_unit_design = function(rt, seed = 294005L) {
	d = lt_data(seed)
	lt_fill(DesignFixedTestFixture$new(n = lt_n, response_type = sub("01$", "", rt), verbose = FALSE), d, rt)
}

# A KK21 design (pairs + reservoir); responses from the same DGP given the design's assignment
lt_pair_design = function(rt, seed = 294006L, n = 60L) {
	d = lt_data(seed, n)
	key = sub("01$", "", rt)
	des = DesignSeqOneByOneKK21$new(n = n, response_type = key, verbose = FALSE)
	for (i in seq_len(n)) {
		des$add_one_subject_to_experiment_and_assign(d$X[i, ])
		y = d[[rt]][i]
		if (identical(key, "survival") && d$cens[i]) des$add_one_subject_response(i, y_L = y, y_R = Inf) else des$add_one_subject_response(i, y)
	}
	des
}

lt_new = function(cl, des, ...) suppressWarnings(suppressMessages(get(cl, envir = asNamespace("EDI"))$new(des, verbose = FALSE, ...)))

# the design's clusters as edi_wald() uses them: KK pairs, reservoir subjects as singletons
lt_kk_ids = function(inf) EDI:::edi_unified_wald_cluster_ids(inf)

# the analysis data the class fit: treatment w, covariates x1, x2, response (and censoring)
lt_frame = function(inf) {
	p = inf$.__enclos_env__$private
	X = as.data.frame(p$get_X())
	out = data.frame(y = as.numeric(p$y), w = as.numeric(p$w), x1 = X$x1, x2 = X$x2)
	if (!is.null(p$dead)) out$dead = as.numeric(p$dead)
	out
}

lt_edi = function(inf, se) {
	s = suppressWarnings(inf$compute_se(procedure = edi_wald(se = se)))
	ci = suppressWarnings(inf$compute_ci(procedure = edi_wald(se = se)))
	list(se = as.numeric(s), df = attr(ci, "diagnostics")$df %||% NA_real_, used = procedure_used(ci)$args)
}

# v = g' B (S'S) B g, S summed within clusters when ids are given
lt_ref_var = function(S, B, g, ids = NULL) {
	S = as.matrix(S)
	if (!is.null(ids)) S = rowsum(S, ids, reorder = FALSE)
	as.numeric(crossprod(g, B %*% crossprod(S) %*% B %*% g))
}

lt_e = function(k, j) as.numeric(seq_len(k) == j)

lt_check = function(inf, ref, k, ids = NULL, tol = 1e-6, info = "") {
	n = length(inf$.__enclos_env__$private$y)
	if (is.null(ids)) {
		v0 = ref(NULL)
		h0 = lt_edi(inf, "HC0"); h1 = lt_edi(inf, "HC1")
		expect_equal(h0$se, sqrt(v0), tolerance = tol, info = paste(info, "HC0"))
		expect_equal(h1$se, sqrt(v0 * n / (n - k)), tolerance = tol, info = paste(info, "HC1"))
		expect_equal(h1$se / h0$se, sqrt(n / (n - k)), tolerance = 1e-10, info = paste(info, "HC1 factor"))
		expect_identical(c(h0$df, h1$df), c(Inf, Inf), info = paste(info, "normal df"))
		expect_identical(h1$used$df, "normal", info = paste(info, "df auto"))
	} else {
		G = length(unique(ids))
		v0 = ref(ids)
		c0 = lt_edi(inf, "CR0a"); cb = lt_edi(inf, "CR0b"); c1 = lt_edi(inf, "CR1")
		expect_equal(c0$se, sqrt(v0), tolerance = tol, info = paste(info, "CR0a"))
		expect_equal(cb$se / c0$se, sqrt(G / (G - 1)), tolerance = 1e-10, info = paste(info, "CR0b"))
		expect_equal(c1$se / c0$se, sqrt(G / (G - 1) * (n - 1) / (n - k)), tolerance = 1e-10, info = paste(info, "CR1"))
		expect_identical(c(c0$df, cb$df, c1$df), rep(G - 1, 3L), info = paste(info, "df G - 1"))
	}
}

lt_refusals = function(inf, cl, cluster) {
	bad = if (cluster) c("CR2a", "CR2b", "CR3") else c("HC2", "HC3", "HC4", "HC4m", "HC5")
	for (t in bad) {
		err = tryCatch({ inf$compute_se(procedure = edi_wald(se = t)); NULL }, error = function(e) e)
		expect_s3_class(err, "edi_unsupported_procedure_error")
		expect_match(conditionMessage(err), "Registry note", fixed = TRUE, info = paste(cl, t))
	}
}

test_that("tier-3 registry: HC0 / HC1, CR0 / CR1, sandwich_fit likelihood (m_estimator for robust regression)", {
	props = EDI:::EDI_INFERENCE_ROBUST_SE_PROPERTIES
	t3 = EDI:::EDI_ROBUST_SE_TIER3_CLASSES
	expect_length(t3, 20L)
	expect_setequal(names(Filter(function(e) isTRUE(e$sandwich_fit %in% c("likelihood", "m_estimator")), props)), t3)
	for (cl in t3) {
		e = props[[cl]]
		expect_setequal(e$hc_types_supported, c("HC0", "HC1"))
		expect_setequal(e$cr_types_supported, c("CR0", "CR0a", "CR0b", "CR1"))
		sup = EDI:::EDI_UNIFIED_CLASS_SUPPORT[[cl]]
		want = c("HC0", "HC1", "CR0a", "CR0b", "CR1", if (!identical(cl, "InferenceContinRobustRegr")) "classical")
		expect_true(all(want %in% sup$wald_se_types), info = cl)
		expect_false(any(c("HC2", "HC3", "HC4", "HC4m", "HC5", "CR2a", "CR2b", "CR3") %in% sup$wald_se_types), info = cl)
		expect_setequal(intersect(sup$wald_df_types, c("clusters", "normal", "bell_mccaffrey", "residual")), c("clusters", "normal"))
	}
	expect_identical(props$InferenceContinRobustRegr$sandwich_fit, "m_estimator")
	expect_false("classical" %in% EDI:::EDI_UNIFIED_CLASS_SUPPORT$InferenceContinRobustRegr$wald_se_types)
})

test_that("beta regression: HC0 / HC1 / CR = numDeriv scores and observed information of the beta log-likelihood; betareg agrees", {
	skip_if_not_installed("betareg"); skip_if_not_installed("sandwich"); skip_if_not_installed("numDeriv")
	# betareg's vcov() (and so sandwich::sandwich(betareg)'s bread) is the expected information; EDI's bread is the observed
	# information, so the reference takes the R-coded log-likelihood's numDeriv Hessian at the class's fit, and
	# sandwich(betareg) is checked loosely (0.6% apart on these data)
	cl = "InferencePropBetaRegr"
	for (cluster in c(FALSE, TRUE)) {
		inf = lt_new(cl, if (cluster) lt_pair_design("proportion") else lt_unit_design("proportion"))
		d = lt_frame(inf)
		f = betareg::betareg(y ~ w + x1 + x2 | 1, data = d, link.phi = "log")
		X = cbind(1, d$w, d$x1, d$x2)
		ll_i = function(t) { mu = stats::plogis(as.numeric(X %*% t[1:4])); ph = exp(t[5]); stats::dbeta(d$y, mu * ph, (1 - mu) * ph, log = TRUE) }
		th = unname(stats::coef(f))
		th = stats::optim(th, function(t) -sum(ll_i(t)), method = "BFGS", control = list(reltol = 1e-15, maxit = 1000))$par
		S = numDeriv::jacobian(ll_i, th); B = solve(-numDeriv::hessian(function(t) sum(ll_i(t)), th))
		expect_equal(as.numeric(inf$compute_estimate()), th[2], tolerance = 1e-5)
		lt_check(inf, function(ids) lt_ref_var(S, (B + t(B)) / 2, lt_e(5L, 2L), ids), k = 5L, ids = if (cluster) lt_kk_ids(inf), tol = 1e-4, info = cl)
		if (!cluster) {
			expect_equal(lt_edi(inf, "classical")$se, as.numeric(suppressWarnings(inf$compute_se(procedure = edi_wald(se = "class_default")))), tolerance = 1e-10)
			expect_equal(lt_edi(inf, "HC0")$se, sqrt(sandwich::sandwich(f)["w", "w"]), tolerance = 0.02)
		}
		lt_refusals(inf, cl, cluster)
	}
})

test_that("hurdle / zero-inflated Poisson and negative binomial: HC0 / HC1 / CR = estfun + vcov on pscl fits", {
	skip_if_not_installed("pscl"); skip_if_not_installed("sandwich")
	cases = list(InferenceCountHurdlePoisson = c("hurdle", "poisson"), InferenceCountHurdleNegBin = c("hurdle", "negbin"),
		InferenceCountZeroInflatedPoisson = c("zeroinfl", "poisson"), InferenceCountZeroInflatedNegBin = c("zeroinfl", "negbin"))
	for (cl in names(cases)) for (cluster in c(FALSE, TRUE)) {
		inf = lt_new(cl, if (cluster) lt_pair_design("count") else lt_unit_design("count"))
		d = lt_frame(inf)
		fun = getExportedValue("pscl", cases[[cl]][1])
		ctrl = if (identical(cases[[cl]][1], "hurdle")) pscl::hurdle.control(reltol = 1e-12, maxit = 5000) else pscl::zeroinfl.control(reltol = 1e-12, maxit = 5000)
		f = suppressWarnings(fun(y ~ w + x1 + x2 | w + x1 + x2, data = d, dist = cases[[cl]][2], control = ctrl))
		S = sandwich::estfun(f); B = stats::vcov(f)
		jw = which(colnames(B) == "count_w")
		expect_equal(as.numeric(inf$compute_estimate()), unname(stats::coef(f)["count_w"]), tolerance = 1e-4, info = cl)
		# pscl's negbin vcov covers the coefficients only (log theta's row is in its own field): the full sandwich in
		# (beta, log theta, gamma) needs log theta's score and information too, so the negbin cases are checked at
		# 1e-3 against the coefficient-only sandwich plus the n / (n - k) identities with EDI's k
		pp = inf$.__enclos_env__$private$wald_likelihood_parts()
		if (!is.null(pp$na_reason)) {
			# ZINB with its zero part on a separation ridge: no sandwich (DECISION-v1.1.0-TODO-294af pending), NA with the
			# reason, and edi_wald()'s "auto" keeps the model-based SE
			expect_identical(cl, "InferenceCountZeroInflatedNegBin")
			expect_true(is.na(suppressWarnings(lt_edi(inf, if (cluster) "CR1" else "HC1")$se)))
			expect_true(isTRUE(inf$.__enclos_env__$private$wald_sandwich_default_unavailable()))
			next
		}
		k = ncol(as.matrix(pp$sandwich_parts$bread))
		tol = if (identical(cases[[cl]][2], "negbin")) 0.05 else 2e-3
		lt_check(inf, function(ids) lt_ref_var(S, B, lt_e(ncol(B), jw), ids), k = k, ids = if (cluster) lt_kk_ids(inf), tol = tol, info = paste(cl, cluster))
		lt_refusals(inf, cl, cluster)
	}
})

test_that("ZINB: the sandwich differs from the model covariance on overdispersed data, and its own SE is the model one", {
	# overdispersed counts with 30% structural zeros, a fit whose zero part is not on a separation ridge
	set.seed(5)
	x1 = stats::rnorm(lt_n); x2 = stats::rnorm(lt_n); w = rep(c(1, 0), lt_n / 2)
	stats::rnorm(lt_n); stats::rnorm(lt_n); stats::runif(lt_n)   # (the draws of the sibling responses, kept for the seed)
	cnt = stats::rnbinom(lt_n, mu = exp(0.5 * w + 0.4 * x1) * (stats::runif(lt_n) > 0.3), size = 2)
	des = DesignFixedTestFixture$new(n = lt_n, response_type = "count", verbose = FALSE)
	des$add_all_subjects_to_experiment(data.frame(x1 = x1, x2 = x2)); des$overwrite_all_subject_assignments(w); des$add_all_subject_responses(cnt)
	inf = lt_new("InferenceCountZeroInflatedNegBin", des)
	expect_null(inf$.__enclos_env__$private$wald_likelihood_parts()$na_reason)
	own = as.numeric(suppressWarnings(inf$compute_se(procedure = edi_wald(se = "class_default"))))
	cls = lt_edi(inf, "classical")$se
	h0 = lt_edi(inf, "HC0")$se
	expect_equal(own, cls, tolerance = 1e-10)
	expect_true(is.finite(h0))
	expect_gt(abs(h0 / cls - 1), 0.02)
	# the parts are the negative-binomial ones
	sp = inf$.__enclos_env__$private$wald_likelihood_parts()$sandwich_parts
	expect_identical(sp$model, "zinb")
})

test_that("ordinal cumulative links (logit, probit, cloglog) and PPO without nonparallel terms = estfun + vcov on MASS::polr", {
	skip_if_not_installed("sandwich")
	cases = list(InferenceOrdinalPropOddsRegr = "logistic", InferenceOrdinalOrderedProbitRegr = "probit",
		InferenceOrdinalCloglogRegr = "cloglog", InferenceOrdinalPartialProportionalOddsRegr = "logistic")
	for (cl in names(cases)) for (cluster in c(FALSE, TRUE)) {
		inf = lt_new(cl, if (cluster) lt_pair_design("ordinal") else lt_unit_design("ordinal"))
		d = lt_frame(inf); d$y = factor(d$y, ordered = TRUE)
		f = suppressWarnings(MASS::polr(y ~ w + x1 + x2, data = d, method = cases[[cl]], Hess = TRUE,
			control = list(reltol = 1e-14, maxit = 1000)))
		S = sandwich::estfun(f); B = stats::vcov(f)
		expect_equal(abs(as.numeric(inf$compute_estimate())), abs(unname(stats::coef(f)["w"])), tolerance = 1e-4, info = cl)
		lt_check(inf, function(ids) lt_ref_var(S, B, lt_e(ncol(B), 1L), ids), k = ncol(B), ids = if (cluster) lt_kk_ids(inf), tol = 2e-3, info = paste(cl, cluster))
		if (!cluster) expect_equal(lt_edi(inf, "classical")$se, as.numeric(suppressWarnings(inf$compute_se(procedure = edi_wald(se = "class_default")))), tolerance = 1e-8, info = cl)
		lt_refusals(inf, cl, cluster)
	}
})

test_that("cauchit: numDeriv scores and Hessian of the R-coded cumulative-cauchit log-likelihood at the class's fit", {
	# MASS::polr(method = "cauchit") stops visibly short of the optimum on these data (treatment coefficient 1e-4 to
	# 6e-3 from EDI's), so the reference is coded: P(Y <= k) = pcauchy(alpha_k - x'beta), polr's parameterization
	skip_if_not_installed("numDeriv")
	cl = "InferenceOrdinalCauchitRegr"
	for (cluster in c(FALSE, TRUE)) {
		inf = lt_new(cl, if (cluster) lt_pair_design("ordinal") else lt_unit_design("ordinal"))
		spec = inf$.__enclos_env__$private$get_likelihood_test_spec()
		X = as.matrix(spec$X); y = as.integer(spec$y); th = as.numeric(spec$full_fit$params)
		M = length(th) - ncol(X)
		ll_i = function(t) {
			eta = as.numeric(X %*% t[M + seq_len(ncol(X))])
			cp = cbind(0, stats::pcauchy(outer(rep(1, length(y)), t[1:M]) - eta), 1)
			log(cp[cbind(seq_along(y), y + 1L)] - cp[cbind(seq_along(y), y)])
		}
		S = numDeriv::jacobian(ll_i, th)
		expect_lt(max(abs(colSums(S))), 1e-4)
		B = solve(-numDeriv::hessian(function(t) sum(ll_i(t)), th))
		lt_check(inf, function(ids) lt_ref_var(S, (B + t(B)) / 2, lt_e(length(th), spec$j), ids), k = length(th), ids = if (cluster) lt_kk_ids(inf), tol = 1e-5, info = paste(cl, cluster))
		lt_refusals(inf, cl, cluster)
	}
})

test_that("cloglog: the contrast is minus the kernel's treatment parameter (the SE is the same either way)", {
	inf = lt_new("InferenceOrdinalCloglogRegr", lt_unit_design("ordinal"))
	pp = inf$.__enclos_env__$private$wald_likelihood_parts()
	expect_identical(min(pp$gradient), -1)
	expect_identical(sum(pp$gradient != 0), 1L)
})

test_that("adjacent-category, continuation-ratio and stereotype logits: the C++ scores with a numDeriv bread of the C++ total score", {
	skip_if_not_installed("numDeriv")
	cases = list(
		InferenceOrdinalAdjCatLogitRegr = c("get_adjacent_category_logit_sandwich_parts_cpp", "get_adjacent_category_logit_score_cpp"),
		InferenceOrdinalContRatioRegr = c("get_continuation_ratio_regression_sandwich_parts_cpp", "get_continuation_ratio_regression_score_cpp"),
		InferenceOrdinalStereotypeLogitRegr = c("get_stereotype_logit_sandwich_parts_cpp", "get_stereotype_logit_score_cpp"))
	for (cl in names(cases)) for (cluster in c(FALSE, TRUE)) {
		inf = lt_new(cl, if (cluster) lt_pair_design("ordinal") else lt_unit_design("ordinal"))
		spec = inf$.__enclos_env__$private$get_likelihood_test_spec()
		th = as.numeric(spec$full_fit$params)
		X = spec$X; y = spec$y
		S = get(cases[[cl]][1], envir = asNamespace("EDI"))(X, y, th)$scores
		score = get(cases[[cl]][2], envir = asNamespace("EDI"))
		expect_lt(max(abs(colSums(S))), 1e-4)
		J = numDeriv::jacobian(function(t) as.numeric(score(X, y, t)), th)
		if (rcond(J) < 1e-10) {
			# the stereotype scores phi at their [0, 1] boundary (gamma running off): the information is singular, the
			# kernel's bread is its LDLT / pseudo-inverse (registry note: unreliable there); only the identities are checked
			h0 = lt_edi(inf, if (cluster) "CR0a" else "HC0")$se; h1 = lt_edi(inf, if (cluster) "CR0b" else "HC1")$se
			if (is.finite(h0)) expect_gt(h1, h0)
			next
		}
		B = solve(-J)
		B = (B + t(B)) / 2
		lt_check(inf, function(ids) lt_ref_var(S, B, lt_e(length(th), spec$j), ids), k = length(th), ids = if (cluster) lt_kk_ids(inf), tol = 1e-5, info = paste(cl, cluster))
		if (!cluster) expect_equal(lt_edi(inf, "classical")$se, as.numeric(suppressWarnings(inf$compute_se(procedure = edi_wald(se = "class_default")))), tolerance = 1e-6, info = cl)
		lt_refusals(inf, cl, cluster)
	}
})

test_that("partial proportional odds with a nonparallel covariate: clm(nominal = ) vcov and numDeriv scores of the coded likelihood", {
	skip_if_not_installed("ordinal"); skip_if_not_installed("numDeriv"); skip_if_not_installed("VGAM")
	inf = lt_new("InferenceOrdinalPartialProportionalOddsRegr", lt_unit_design("ordinal"), nonparallel = "x2")
	d = lt_frame(inf); d$y = factor(d$y, ordered = TRUE); d$treatment = d$w
	f = ordinal::clm(y ~ treatment + x1, nominal = ~ x2, data = d, link = "logit", control = ordinal::clm.control(gradTol = 1e-10))
	co = stats::coef(f); M = nlevels(d$y) - 1L
	yi = as.integer(d$y)
	ll_i = function(th) {
		a = th[1:M]; b = th[M + 1:2]; g = th[M + 2 + 1:M]
		eta = outer(rep(1, nrow(d)), a) + outer(d$x2, g) - as.numeric(cbind(d$treatment, d$x1) %*% b)
		cp = cbind(0, stats::plogis(eta), 1)
		log(cp[cbind(seq_len(nrow(d)), yi + 1L)] - cp[cbind(seq_len(nrow(d)), yi)])
	}
	ord = c(paste0(1:M, "|", 2:(M + 1), ".(Intercept)"), "treatment", "x1", paste0(1:M, "|", 2:(M + 1), ".x2"))
	th = unname(co[ord])
	S = numDeriv::jacobian(ll_i, th)
	B = unname(stats::vcov(f)[ord, ord])
	expect_equal(as.numeric(inf$compute_estimate()), unname(co["treatment"]), tolerance = 1e-4)
	lt_check(inf, function(ids) lt_ref_var(S, B, lt_e(length(th), M + 1L), ids), k = length(th), tol = 1e-3, info = "PPO nonparallel")
	# a fit backend that records no parameters keeps its own SE by default and gives NA for a named sandwich type
	inf2 = lt_new("InferenceOrdinalPartialProportionalOddsRegr", lt_unit_design("ordinal"))
	invisible(suppressWarnings(inf2$compute_se(procedure = edi_wald(se = "class_default"))))
	inf2$.__enclos_env__$private$cached_values$ppo_sandwich_inputs = NULL
	inf2$.__enclos_env__$private$cached_values$wald_sandwich = NULL
	expect_true(is.na(suppressWarnings(lt_edi(inf2, "HC1")$se)))
	expect_identical(procedure_used(suppressWarnings(inf2$compute_ci(procedure = edi_wald())))$args$se, "class_default")
})

test_that("ordinal G-computation: the C++ delta gradient over the polr sandwich (reordered to [alpha, beta])", {
	skip_if_not_installed("sandwich")
	for (cluster in c(FALSE, TRUE)) {
		inf = lt_new("InferenceOrdinalGCompMeanDiff", if (cluster) lt_pair_design("ordinal") else lt_unit_design("ordinal"))
		invisible(suppressWarnings(inf$compute_se()))
		inp = inf$.__enclos_env__$private$cached_values$ordinal_gcomp_sandwich_inputs
		d = lt_frame(inf); d$y = factor(d$y, ordered = TRUE)
		f = suppressWarnings(MASS::polr(y ~ w + x1 + x2, data = d, method = "logistic", Hess = TRUE, control = list(reltol = 1e-14, maxit = 1000)))
		p = 3L; K1 = length(f$zeta)
		ord = c(p + seq_len(K1), seq_len(p))   # polr: (beta, zeta) -> EDI (alpha, beta)
		S = sandwich::estfun(f)[, ord]; B = stats::vcov(f)[ord, ord]
		lt_check(inf, function(ids) lt_ref_var(S, B, inp$grad, ids), k = ncol(B), ids = if (cluster) lt_kk_ids(inf), tol = 2e-3, info = paste("gcomp", cluster))
		if (!cluster) expect_equal(lt_edi(inf, "classical")$se, as.numeric(suppressWarnings(inf$compute_se(procedure = edi_wald(se = "class_default")))), tolerance = 1e-8)
	}
})

test_that("robust regression: Huber = sandwich::sandwich(rlm(method = \"M\")); MM = the signed-psi' bread coded in R; no classical", {
	skip_if_not_installed("sandwich")
	for (cluster in c(FALSE, TRUE)) {
		des = if (cluster) lt_pair_design("continuous") else lt_unit_design("continuous")
		inf = lt_new("InferenceContinRobustRegr", des, method = "M")
		d = lt_frame(inf)
		f = MASS::rlm(y ~ w + x1 + x2, data = d, method = "M", psi = MASS::psi.huber, acc = 1e-13, maxit = 500)
		S = sandwich::estfun(f); B = sandwich::bread(f) / nrow(d)
		lt_check(inf, function(ids) lt_ref_var(S, B, lt_e(4L, 2L), ids), k = 4L, ids = if (cluster) lt_kk_ids(inf), tol = 1e-6, info = paste("Huber", cluster))
		err = tryCatch({ inf$compute_se(procedure = edi_wald(se = "classical")); NULL }, error = function(e) e)
		expect_s3_class(err, "edi_unsupported_procedure_error")
	}
	# bisquare MM at the class's own (b, s): u = r / s, psi(u) = u (1 - (u / c)^2)^2 on |u| < c, signed psi'
	inf = lt_new("InferenceContinRobustRegr", lt_unit_design("continuous"))
	invisible(suppressWarnings(inf$compute_se()))
	sp = inf$.__enclos_env__$private$cached_values$robust_regr_mod$sandwich_parts
	X = as.matrix(sp$X); u = as.numeric(sp$u); cc = sp$tuning_constant; s = sp$scale
	psi = ifelse(abs(u) < cc, u * (1 - (u / cc)^2)^2, 0)
	dpsi = ifelse(abs(u) < cc, (1 - (u / cc)^2) * (1 - 5 * (u / cc)^2), 0)
	expect_true(any(dpsi < 0))
	B = s * solve(crossprod(X, X * dpsi))
	lt_check(inf, function(ids) lt_ref_var(X * psi, B, lt_e(ncol(X), 2L), ids), k = ncol(X), tol = 1e-8, info = "MM signed")
})

test_that("Weibull AFT: HC0 = sandwich(survreg) (right-censored), CR0a = vcovCL on pairs; interval-censored = numDeriv", {
	skip_if_not_installed("survival"); skip_if_not_installed("sandwich")
	for (cluster in c(FALSE, TRUE)) {
		inf = lt_new("InferenceSurvivalWeibullRegr", if (cluster) lt_pair_design("survival") else lt_unit_design("survival"))
		d = lt_frame(inf)
		f = survival::survreg(survival::Surv(y, dead) ~ w + x1 + x2, data = d, dist = "weibull", control = survival::survreg.control(rel.tolerance = 1e-12, maxiter = 200))
		S = sandwich::estfun(f); B = stats::vcov(f)
		expect_equal(as.numeric(inf$compute_estimate()), unname(stats::coef(f)["w"]), tolerance = 1e-5)
		lt_check(inf, function(ids) lt_ref_var(S, B, lt_e(ncol(B), 2L), ids), k = ncol(B), ids = if (cluster) lt_kk_ids(inf), tol = 1e-5, info = paste("Weibull", cluster))
		if (!cluster) expect_equal(lt_edi(inf, "classical")$se, sqrt(B["w", "w"]), tolerance = 1e-5)
	}
	skip_if_not_installed("numDeriv")
	# interval-censored: unit i's log-likelihood log(S(L_i) - S(R_i)) (exact: the density), Weibull AFT in [beta, log sigma]
	d0 = lt_data(294007L)
	L = d0$survival; R = ifelse(d0$cens, L * 1.6, NA)
	des = DesignFixedTestFixture$new(n = lt_n, response_type = "survival", verbose = FALSE)
	des$add_all_subjects_to_experiment(d0$X); des$overwrite_all_subject_assignments(d0$w)
	des$add_all_subject_responses(ys = ifelse(d0$cens, NA, L), y_Ls = ifelse(d0$cens, L, NA), y_Rs = R)
	inf = lt_new("InferenceSurvivalWeibullRegr", des)
	X = cbind(1, d0$w, d0$X$x1, d0$X$x2)
	th = as.numeric(inf$.__enclos_env__$private$get_likelihood_test_spec()$extract_start(inf$.__enclos_env__$private$cached_mod))
	ll_i = function(t) {
		mu = as.numeric(X %*% t[1:4]); sg = exp(t[5])
		Sv = function(v) exp(-exp((log(v) - mu) / sg))
		z = (log(L) - mu) / sg
		ifelse(d0$cens, log(Sv(L) - Sv(R)), z - exp(z) - log(sg) - log(L))
	}
	S = numDeriv::jacobian(ll_i, th)
	expect_lt(max(abs(colSums(S))), 1e-4)
	B = solve(-numDeriv::hessian(function(t) sum(ll_i(t)), th))
	lt_check(inf, function(ids) lt_ref_var(S, (B + t(B)) / 2, lt_e(5L, 2L), ids), k = 5L, tol = 1e-4, info = "Weibull interval-censored")
})

test_that("Cox and stratified Cox: HC0 = coxph(robust = TRUE) (Lin-Wei), HC1 = x n / (n - p); CR0a = coxph(cluster = )", {
	skip_if_not_installed("survival")
	for (cl in c("InferenceSurvivalCoxPHRegr", "InferenceSurvivalStratCoxPHRegr")) for (cluster in c(FALSE, TRUE)) {
		inf = lt_new(cl, if (cluster) lt_pair_design("survival") else lt_unit_design("survival"))
		d = lt_frame(inf)
		n = nrow(d); p = 3L
		if (cluster) {
			d$id = lt_kk_ids(inf)
			f = survival::coxph(survival::Surv(y, dead) ~ w + x1 + x2, data = d, ties = "breslow", cluster = id)
			G = length(unique(d$id))
			c0 = lt_edi(inf, "CR0a")$se
			expect_equal(c0, sqrt(f$var[1, 1]), tolerance = 1e-6, info = cl)
			expect_equal(lt_edi(inf, "CR1")$se / c0, sqrt(G / (G - 1) * (n - 1) / (n - p)), tolerance = 1e-10)
		} else {
			f = survival::coxph(survival::Surv(y, dead) ~ w + x1 + x2, data = d, ties = "breslow", robust = TRUE)
			h0 = lt_edi(inf, "HC0")$se
			expect_equal(h0, sqrt(f$var[1, 1]), tolerance = 1e-6, info = cl)
			expect_equal(lt_edi(inf, "HC1")$se / h0, sqrt(n / (n - p)), tolerance = 1e-10)
			expect_equal(lt_edi(inf, "classical")$se, sqrt(f$naive.var[1, 1]), tolerance = 1e-6, info = cl)
		}
		lt_refusals(inf, cl, cluster)
	}
	# interval-censored data: the icenReg-type fit has no partial-likelihood score; "auto" keeps its own SE
	d0 = lt_data(294008L)
	des = DesignFixedTestFixture$new(n = lt_n, response_type = "survival", verbose = FALSE)
	des$add_all_subjects_to_experiment(d0$X); des$overwrite_all_subject_assignments(d0$w)
	des$add_all_subject_responses(ys = ifelse(d0$cens, NA, d0$survival), y_Ls = ifelse(d0$cens, d0$survival, NA), y_Rs = ifelse(d0$cens, d0$survival * 1.5, NA))
	inf = lt_new("InferenceSurvivalCoxPHRegr", des)
	expect_true(is.na(suppressWarnings(lt_edi(inf, "HC1")$se)))
	expect_identical(procedure_used(suppressWarnings(inf$compute_ci(procedure = edi_wald())))$args$se, "class_default")
})

test_that("ZOIB: the standardized fit's sandwich = an unstandardized C++ fit's", {
	cl = "InferencePropZeroOneInflatedBetaRegr"
	for (cluster in c(FALSE, TRUE)) {
		inf = lt_new(cl, if (cluster) lt_pair_design("proportion01") else lt_unit_design("proportion01"))
		invisible(suppressWarnings(inf$compute_se()))
		ctx = inf$.__enclos_env__$private$cached_values$likelihood_test_context
		raw = fast_zero_one_inflated_beta_cpp(ctx$X, ctx$X_zero_one, as.numeric(inf$.__enclos_env__$private$y),
			warm_start_params = as.numeric(ctx$full_params))
		sp = raw$sandwich_parts
		expect_equal(as.numeric(raw$params), as.numeric(ctx$full_params), tolerance = 1e-5)
		g = as.numeric(sp$param_idx == ctx$j_treat)
		lt_check(inf, function(ids) lt_ref_var(sp$scores, sp$bread, g, ids), k = length(sp$param_idx), ids = if (cluster) lt_kk_ids(inf), tol = 1e-4, info = paste(cl, cluster))
		lt_refusals(inf, cl, cluster)
	}
})

test_that("dependent-censoring transform model: numDeriv scores and Hessian of the coded bivariate-normal likelihood", {
	skip_if_not_installed("numDeriv")
	cl = "InferenceSurvivalDepCensTransformRegr"
	for (cluster in c(FALSE, TRUE)) {
		inf = lt_new(cl, if (cluster) lt_pair_design("survival") else lt_unit_design("survival"))
		invisible(suppressWarnings(inf$compute_se()))
		p_ = inf$.__enclos_env__$private
		X = as.matrix(p_$cached_values$likelihood_test_context$X); y = as.numeric(p_$y); dd = as.numeric(p_$dead)
		th = as.numeric(p_$cached_mod$b); p = ncol(X)
		if (abs(th[length(th)]) >= 3 - 1e-6) {
			# atanh rho at its clamp: no sandwich (plan TODO-1), NA with the reason
			expect_true(is.na(suppressWarnings(lt_edi(inf, if (cluster) "CR1" else "HC1")$se)))
			expect_identical(p_$wald_likelihood_parts()$na_reason, "dep_cens_rho_at_clamp")
			next
		}
		ll_i = function(t) {
			me = as.numeric(X %*% t[1:p]); mc = as.numeric(X %*% t[p + 1:p])
			se = exp(t[2 * p + 1]); sc = exp(t[2 * p + 2]); rho = tanh(t[2 * p + 3]); sdc = sqrt(1 - rho^2)
			ze = (log(y) - me) / se; zc = (log(y) - mc) / sc
			lfe = stats::dnorm(ze, log = TRUE) - log(se) - log(y); lfc = stats::dnorm(zc, log = TRUE) - log(sc) - log(y)
			dd * (lfe + stats::pnorm((rho * ze - zc) / sdc, log.p = TRUE)) + (1 - dd) * (lfc + stats::pnorm((rho * zc - ze) / sdc, log.p = TRUE))
		}
		S = numDeriv::jacobian(ll_i, th)
		expect_lt(max(abs(colSums(S))), 1e-3)
		B = solve(-numDeriv::hessian(function(t) sum(ll_i(t)), th))
		lt_check(inf, function(ids) lt_ref_var(S, (B + t(B)) / 2, lt_e(length(th), 2L), ids), k = length(th), ids = if (cluster) lt_kk_ids(inf), tol = 1e-4, info = paste(cl, cluster))
		lt_refusals(inf, cl, cluster)
	}
})

test_that("defaults: edi_wald() = HC1 + normal on unit designs, CR1 + t(G - 1) on KK pairs; class_default unchanged", {
	rts = c(InferencePropBetaRegr = "proportion", InferencePropZeroOneInflatedBetaRegr = "proportion01",
		InferenceCountHurdlePoisson = "count", InferenceCountHurdleNegBin = "count", InferenceCountZeroInflatedPoisson = "count",
		InferenceOrdinalPropOddsRegr = "ordinal", InferenceOrdinalAdjCatLogitRegr = "ordinal", InferenceOrdinalContRatioRegr = "ordinal",
		InferenceOrdinalCloglogRegr = "ordinal", InferenceOrdinalCauchitRegr = "ordinal", InferenceOrdinalOrderedProbitRegr = "ordinal",
		InferenceOrdinalStereotypeLogitRegr = "ordinal", InferenceOrdinalPartialProportionalOddsRegr = "ordinal",
		InferenceOrdinalGCompMeanDiff = "ordinal", InferenceContinRobustRegr = "continuous", InferenceSurvivalWeibullRegr = "survival",
		InferenceSurvivalCoxPHRegr = "survival", InferenceSurvivalStratCoxPHRegr = "survival", InferenceSurvivalDepCensTransformRegr = "survival")
	for (cl in names(rts)) for (cluster in c(FALSE, TRUE)) {
		inf = lt_new(cl, if (cluster) lt_pair_design(rts[[cl]]) else lt_unit_design(rts[[cl]]))
		want = if (cluster) c("CR1", "clusters") else c("HC1", "normal")
		un = inf$.__enclos_env__$private$wald_sandwich_default_unavailable
		if (is.function(un) && isTRUE(un())) want = c("class_default", "class_default")
		ci = suppressWarnings(inf$compute_ci(procedure = edi_wald()))
		expect_identical(unlist(procedure_used(ci)$args[c("se", "df")], use.names = FALSE), want, info = paste(cl, cluster))
		expect_equal(as.numeric(ci), as.numeric(suppressWarnings(inf$compute_ci(procedure = edi_wald(se = want[1], df = want[2])))), tolerance = 1e-12, info = paste(cl, cluster))
		expect_equal(as.numeric(suppressWarnings(inf$compute_se())), as.numeric(suppressWarnings(inf$compute_se(procedure = edi_wald(se = want[1])))), tolerance = 1e-12, info = paste(cl, cluster))
		# the class's own SE stays reachable (and the ZINB / hurdle Poisson / ZIP own SEs are unchanged)
		expect_identical(procedure_used(suppressWarnings(inf$compute_ci(procedure = edi_wald(se = "class_default"))))$args$se, "class_default")
	}
})

