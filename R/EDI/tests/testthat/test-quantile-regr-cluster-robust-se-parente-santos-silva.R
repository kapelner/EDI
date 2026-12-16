# v1.1.0-TODO-294 TODO-12 (plan new_feature_plans/v1_1_0/hc_sandwich_standard_errors_all_classes.md, test 8's tier-4
# quantile row; DECISION-v1.1.0-TODO-294z): edi_wald(se = "CR0" / "CR0b" / "CR1") on the four quantile-regression
# classes is the cluster sandwich of Parente & Santos Silva (2016): subgradient scores x_i (tau - 1{r_i < 0}) summed
# per cluster (interpolated points scored tau), with Powell's kernel-density bread (sum_i f_i x_i x_i')^-1; Gaussian
# kernel (quantreg::summary.rq(se = "ker")) and Hall-Sheather bandwidth by default, the uniform kernel (Stata qreg2)
# and the Bofinger bandwidth through edi_wald(quantile_kernel = , quantile_bandwidth = ). Checked here:
#   * every class x kernel x bandwidth x CR type against an R coding of Parente & Santos Silva's A^-1 B A^-1 / n
#     (times G/(G - 1) for CR0b, G/(G - 1) (n - 1)/(n - k) for CR1) at the class's fit, to 1e-8; df "clusters" = G - 1;
#   * InferenceContinQuantileRegr's CR1 within MC error of quantreg::boot.rq(cluster = ) (Hagemann's wild gradient
#     bootstrap);
#   * refusals (HC types, "classical", CR2 / CR3, CR on a design without clusters, a non-default kernel / bandwidth
#     with the class's own SE or on another class, an unknown kernel);
#   * the defaults (own "nid" SE on a design without clusters; CR1 + t(G - 1) on a cluster or KK design);
#   * the option plumbing (printed spec, diagnostics, memoization, get_vcov()).

qcr_cluster_design = function(rt = "continuous", G = 24L, seed = 2941201L) {
	set.seed(seed)
	sizes = rep(c(2L, 3L, 4L, 5L), length.out = G)
	cl = rep(seq_len(G), sizes)
	n = length(cl)
	wc = rep(c(1, 0), length.out = G)
	w = wc[cl]
	x = stats::rnorm(n)
	u = rep(stats::rnorm(G, sd = 0.7), sizes)
	eta = 0.5 * w + 0.4 * x + u + stats::rt(n, 4) * (1 + 0.3 * abs(x))
	y = if (identical(rt, "proportion")) stats::plogis(0.6 * eta) else eta
	des = DesignFixedCluster$new(n = n, response_type = rt, cluster_col = "cl", verbose = FALSE)
	des$add_all_subjects_to_experiment(data.frame(x = x, cl = factor(cl)))
	des$overwrite_all_subject_assignments(w)
	des$add_all_subject_responses(y)
	list(des = des, cl = cl)
}

qcr_kk_design = function(rt = "continuous", n = 70L, seed = 2941202L) {
	set.seed(seed)
	X = data.frame(x1 = stats::rnorm(n), x2 = stats::rnorm(n))
	des = DesignSeqOneByOneKK21$new(n = n, response_type = rt, verbose = FALSE)
	for (i in seq_len(n)) {
		w = des$add_one_subject_to_experiment_and_assign(X[i, ])
		eta = 0.5 * w + 0.4 * X$x1[i] + stats::rt(1, 4)
		des$add_one_subject_response(i, if (identical(rt, "proportion")) stats::plogis(0.6 * eta) else eta)
	}
	des
}

qcr_unit_design = function(n = 40L, seed = 2941203L) {
	set.seed(seed)
	x = stats::rnorm(n)
	w = rep(c(1, 0), length.out = n)
	des = DesignFixedTestFixture$new(n = n, response_type = "continuous", verbose = FALSE)
	des$add_all_subjects_to_experiment(data.frame(x = x))
	des$overwrite_all_subject_assignments(w)
	des$add_all_subject_responses(0.5 * w + 0.4 * x + stats::rt(n, 4))
	des
}

# KK pairs with reservoir subjects as singletons, as the design's clusters
qcr_kk_pair_ids = function(des) {
	m = as.integer(des$.__enclos_env__$private$m); m[is.na(m)] = 0L
	r = which(m == 0L)
	if (length(r)) m[r] = max(c(0L, m)) + seq_along(r)
	m
}

# R reference, coded from Parente & Santos Silva (2016) and quantreg::summary.rq / bandwidth.rq (independent of the
# C++): the residuals u at beta; bandwidth h = bandwidth.rq(tau, n, hs), halved until (tau - h, tau + h) is in (0, 1);
# scale c = (qnorm(tau + h) - qnorm(tau - h)) min(sd(u), IQR(u) / 1.34); f_i = dnorm(u_i / c) / c (Gaussian) or
# 1{|u_i| <= c} / (2c) (uniform); A = sum f_i x_i x_i' / n; S_g = sum_{i in g} x_i (tau - 1{u_i < 0}) (|u_i| <= sqrt(eps)
# counts as not negative); B = sum_g S_g S_g' / n; V = A^-1 B A^-1 / n (CR0a), times the CR0b / CR1 factors.
qcr_ref_vcov = function(X, y, beta, tau, cl, kernel, bandwidth, type) {
	n = nrow(X); k = ncol(X)
	u = c(y - X %*% beta)
	h = quantreg::bandwidth.rq(tau, n, hs = identical(bandwidth, "hall_sheather"))
	while ((tau - h < 0) || (tau + h > 1)) h = h / 2
	cc = (stats::qnorm(tau + h) - stats::qnorm(tau - h)) * min(stats::sd(u), (stats::quantile(u, 0.75) - stats::quantile(u, 0.25)) / 1.34)
	f = if (identical(kernel, "gaussian")) stats::dnorm(u / cc) / cc else (abs(u) <= cc) / (2 * cc)
	A = crossprod(X, f * X) / n
	psi = tau - as.numeric(u < 0 & abs(u) > sqrt(.Machine$double.eps))
	S = rowsum(X * psi, cl)
	B = crossprod(S) / n
	V = solve(A) %*% B %*% solve(A) / n
	G = nrow(S)
	fac = switch(type, CR0 = 1, CR0b = G / (G - 1), CR1 = G / (G - 1) * (n - 1) / (n - k))
	list(V = unname(V) * fac, G = G)
}

qcr_kernels = c("gaussian", "uniform")
qcr_bandwidths = c("hall_sheather", "bofinger")

# every kernel x bandwidth x CR type of `inf` vs the reference at the class's own fit, clusters `cl_of(X)`
qcr_check_class = function(inf, cl_of, info) {
	p = inf$.__enclos_env__$private
	est = suppressWarnings(as.numeric(inf$compute_estimate()))
	inp = p$cached_values$quantile_sandwich_inputs
	X = as.matrix(inp$X); y = inp$y; j = inp$j_treat; tau = p$tau
	# the cached fit is quantreg's own fit on the class's rows (with the class's solver), and its treatment coefficient
	# is the class's estimate
	method = p$quantile_full_method %||% NA_character_
	if (is.na(method)) method = "br"
	b_ref = as.numeric(stats::coef(suppressWarnings(quantreg::rq(y ~ X - 1, tau = tau, method = method))))
	expect_equal(inp$coefficients, b_ref, tolerance = 1e-8, info = info)
	expect_equal(inp$coefficients[j], est, tolerance = 1e-10, info = info)
	cl = cl_of(X)
	for (kern in qcr_kernels) for (bw in qcr_bandwidths) for (type in c("CR0", "CR0b", "CR1")) {
		ref = qcr_ref_vcov(X, y, inp$coefficients, tau, cl, kern, bw, type)
		spec = edi_wald(se = type, quantile_kernel = kern, quantile_bandwidth = bw)
		lab = paste(info, kern, bw, type)
		expect_equal(as.numeric(inf$compute_se(procedure = spec)), sqrt(ref$V[j, j]), tolerance = 1e-8, info = lab)
		ci = inf$compute_ci(procedure = spec)
		d = attr(ci, "diagnostics")
		expect_equal(d$df, ref$G - 1, info = lab)
		expect_identical(c(d$quantile_kernel, d$quantile_bandwidth), c(kern, bw), info = lab)
		q = stats::qt(0.975, ref$G - 1)
		expect_equal(as.numeric(ci), est + c(-1, 1) * q * sqrt(ref$V[j, j]), tolerance = 1e-8, info = lab)
	}
}

test_that("registry and class support: the four quantile classes offer CR0a / CR0b / CR1 and the quantile kernel / bandwidth options, nothing else", {
	props = EDI:::EDI_INFERENCE_ROBUST_SE_PROPERTIES
	qcl = c("InferenceContinQuantileRegr", "InferencePropQuantileRegr", "InferenceContinKKQuantileRegrOneLik", "InferencePropKKQuantileRegrOneLik")
	expect_setequal(names(Filter(function(e) isTRUE(e$wald_quantile_options_supported), props)), qcl)
	for (cl in names(props)) expect_true(is.logical(props[[cl]]$wald_quantile_options_supported) && length(props[[cl]]$wald_quantile_options_supported) == 1L, info = cl)
	for (cl in qcl) {
		e = props[[cl]]
		expect_identical(e$robust_se_current, "nid", info = cl)
		expect_identical(e$sandwich_fit, "cluster", info = cl)
		expect_length(e$hc_types_supported, 0L)
		sup = EDI:::EDI_UNIFIED_CLASS_SUPPORT[[cl]]
		expect_identical(sup$wald_se_types, c("class_default", "CR0a", "CR0b", "CR1"), info = cl)
		expect_identical(sup$wald_df_types, c("class_default", "clusters", "normal"), info = cl)
		expect_identical(sup$wald_se_types, EDI:::edi_unified_wald_registry_support(cl, sup$capabilities)$wald_se_types, info = cl)
		expect_identical(EDI:::edi_unified_wald_quantile_option_values(cl, "kernel"), c("gaussian", "uniform"))
		expect_identical(EDI:::edi_unified_wald_quantile_option_values(cl, "bandwidth"), c("hall_sheather", "bofinger"))
	}
	expect_identical(EDI:::edi_unified_wald_quantile_option_values("InferenceContinOLS", "kernel"), "gaussian")
	expect_identical(EDI:::edi_unified_wald_quantile_option_values("InferenceContinOLS", "bandwidth"), "hall_sheather")
})

test_that("non-KK quantile classes on a cluster-randomized design: CR types = Parente & Santos Silva at the class's fit (both kernels, both bandwidths)", {
	skip_if_not_installed("quantreg")
	for (rt in c("continuous", "proportion")) {
		d = qcr_cluster_design(rt)
		cl_name = if (identical(rt, "continuous")) "InferenceContinQuantileRegr" else "InferencePropQuantileRegr"
		inf = get(cl_name)$new(d$des)
		qcr_check_class(inf, function(X) d$cl, cl_name)
	}
})

test_that("non-KK quantile classes on a KK design: CR types cluster by KK pair (reservoir subjects as singletons)", {
	skip_if_not_installed("quantreg")
	for (rt in c("continuous", "proportion")) {
		des = qcr_kk_design(rt)
		cl_name = if (identical(rt, "continuous")) "InferenceContinQuantileRegr" else "InferencePropQuantileRegr"
		inf = get(cl_name)$new(des)
		expect_identical(length(qcr_kk_pair_ids(des)), length(inf$.__enclos_env__$private$y))
		qcr_check_class(inf, function(X) qcr_kk_pair_ids(des), paste(cl_name, "KK"))
	}
})

test_that("KK quantile OneLik classes: CR types = Parente & Santos Silva on the stacked rows, each row its own cluster", {
	skip_if_not_installed("quantreg")
	for (rt in c("continuous", "proportion")) {
		des = qcr_kk_design(rt)
		cl_name = if (identical(rt, "continuous")) "InferenceContinKKQuantileRegrOneLik" else "InferencePropKKQuantileRegrOneLik"
		inf = get(cl_name)$new(des)
		qcr_check_class(inf, function(X) seq_len(nrow(X)), cl_name)
		# the stacked rows: one per matched pair, one per reservoir subject
		p = inf$.__enclos_env__$private
		ks = p$cached_values$KKstats
		expect_identical(nrow(as.matrix(p$cached_values$quantile_sandwich_inputs$X)), as.integer(ks$m + ks$nRT + ks$nRC), info = cl_name)
	}
})

test_that("with every subject its own cluster the Gaussian CR0 is summary.rq(se = 'ker') up to the meat's tau(1 - tau)", {
	skip_if_not_installed("quantreg")
	# The KK OneLik class's rows are independent clusters: CR0's meat is sum psi_i^2 x_i x_i', whose expectation is
	# tau(1 - tau) X'X, the meat of summary.rq(se = "ker"); the two share the bread exactly.
	des = qcr_kk_design("continuous")
	inf = InferenceContinKKQuantileRegrOneLik$new(des)
	suppressWarnings(inf$compute_estimate())
	inp = inf$.__enclos_env__$private$cached_values$quantile_sandwich_inputs
	X = as.matrix(inp$X); tau = 0.5
	u = c(inp$y - X %*% inp$coefficients)
	ker = summary(suppressWarnings(quantreg::rq(inp$y ~ X - 1, tau = tau)), se = "ker", covariance = TRUE)$cov
	psi = tau - as.numeric(u < 0 & abs(u) > sqrt(.Machine$double.eps))
	# at tau = 0.5, psi_i^2 = 1/4 = tau(1 - tau) for every row, so CR0 = summary.rq(se = "ker") exactly
	expect_true(all(abs(psi^2 - tau * (1 - tau)) < 1e-15))
	j = inp$j_treat
	expect_equal(as.numeric(inf$compute_se(procedure = edi_wald(se = "CR0"))), sqrt(ker[j, j]), tolerance = 1e-8)
})

test_that("InferenceContinQuantileRegr's CR1 is within MC error of quantreg::boot.rq(cluster = )", {
	skip_on_cran()
	skip_if_not_installed("quantreg")
	d = qcr_cluster_design("continuous", G = 60L, seed = 2941204L)
	inf = InferenceContinQuantileRegr$new(d$des)
	suppressWarnings(inf$compute_estimate())
	inp = inf$.__enclos_env__$private$cached_values$quantile_sandwich_inputs
	set.seed(2941205L)
	B = suppressWarnings(quantreg::boot.rq(as.matrix(inp$X), inp$y, tau = 0.5, R = 400L, cluster = d$cl)$B)
	se_boot = stats::sd(B[, inp$j_treat])
	se_cr1 = as.numeric(inf$compute_se(procedure = edi_wald(se = "CR1")))
	# 400 draws give the bootstrap SD to about +/- 3.5% (1 SE). The two are asymptotically equivalent, but the wild
	# gradient bootstrap uses no density estimate, and at these cluster sizes (2 to 5) the Gaussian kernel bread runs
	# 5-30% above it (4 seeds checked 2026-12-16 with R = 2000; the uniform kernel 0-15%), so allow 40%.
	expect_lt(abs(se_cr1 / se_boot - 1), 0.4)
	se_unif = as.numeric(inf$compute_se(procedure = edi_wald(se = "CR1", quantile_kernel = "uniform")))
	expect_lt(abs(se_unif / se_boot - 1), 0.4)
})

test_that("refusals: HC types, classical, CR2 / CR3, CR on a design without clusters, kernel / bandwidth options off the CR types or on other classes", {
	skip_if_not_installed("quantreg")
	d = qcr_cluster_design("continuous")
	for (inf in list(InferenceContinQuantileRegr$new(d$des), InferenceContinKKQuantileRegrOneLik$new(qcr_kk_design("continuous")))) {
		for (se in c("HC0", "HC1", "HC2", "classical", "CR2", "CR3")) {
			expect_error(inf$compute_se(procedure = edi_wald(se = se)), class = "edi_unsupported_procedure")
		}
		expect_error(inf$compute_ci(procedure = edi_wald(se = "CR1", df = "bell_mccaffrey")), class = "edi_unsupported_procedure")
		expect_error(inf$compute_ci(procedure = edi_wald(se = "CR1", df = "residual")), class = "edi_unsupported_procedure")
		# a non-default kernel / bandwidth goes with the CR types only
		expect_error(inf$compute_se(procedure = edi_wald(se = "class_default", quantile_kernel = "uniform")),
			class = "edi_unsupported_procedure", regexp = "go with se")
		expect_error(inf$compute_ci(procedure = edi_wald(se = "class_default", quantile_bandwidth = "bofinger")),
			class = "edi_unsupported_procedure")
	}
	# CR types need a cluster design; on a design without clusters "auto" is the class's own SE and a kernel choice is refused
	inf = InferenceContinQuantileRegr$new(qcr_unit_design())
	expect_error(inf$compute_se(procedure = edi_wald(se = "CR1")), class = "edi_unsupported_procedure")
	expect_error(inf$compute_se(procedure = edi_wald(quantile_kernel = "uniform")), class = "edi_unsupported_procedure")
	# another class: only the defaults
	ols = InferenceContinOLS$new(d$des)
	expect_error(ols$compute_se(procedure = edi_wald(se = "CR1", quantile_kernel = "uniform")),
		class = "edi_unsupported_procedure", regexp = "no kernel-density estimate")
	expect_error(ols$compute_se(procedure = edi_wald(se = "CR1", quantile_bandwidth = "bofinger")), class = "edi_unsupported_procedure")
	expect_true(is.finite(as.numeric(ols$compute_se(procedure = edi_wald(se = "CR1", quantile_kernel = "gaussian")))))
	# the vocabulary is checked at spec construction
	expect_error(edi_wald(quantile_kernel = "epanechnikov"), class = "edi_invalid_argument")
	expect_error(edi_wald(quantile_bandwidth = "silverman"), class = "edi_invalid_argument")
})

test_that("defaults: the class's own nid SE on a design without clusters; CR1 + t(G - 1) on cluster and KK designs", {
	skip_if_not_installed("quantreg")
	props = EDI:::EDI_INFERENCE_ROBUST_SE_PROPERTIES
	for (cl in c("InferenceContinQuantileRegr", "InferencePropQuantileRegr", "InferenceContinKKQuantileRegrOneLik", "InferencePropKKQuantileRegrOneLik")) {
		e = props[[cl]]
		expect_identical(c(e$se_type_default, e$df_type_default), c("nid", "class_default"), info = cl)
		expect_identical(c(e$cr_type_default, e$cr_df_type_default), c("CR1", "clusters"), info = cl)
	}
	unit = InferenceContinQuantileRegr$new(qcr_unit_design())
	p = suppressWarnings(unit$compute_pval())
	expect_identical(c(procedure_used(p)$args$se, procedure_used(p)$args$df), c("class_default", "class_default"))
	expect_equal(as.numeric(unit$compute_se()), as.numeric(unit$compute_se(procedure = edi_wald(se = "class_default"))), tolerance = 1e-12)
	d = qcr_cluster_design("continuous")
	for (inf in list(InferenceContinQuantileRegr$new(d$des), InferenceContinKKQuantileRegrOneLik$new(qcr_kk_design("continuous")))) {
		lab = class(inf)[1L]
		p = suppressWarnings(inf$compute_pval(procedure = edi_wald()))
		expect_identical(c(procedure_used(p)$args$se, procedure_used(p)$args$df), c("CR1", "clusters"), info = lab)
		expect_equal(as.numeric(p), as.numeric(inf$compute_pval(procedure = edi_wald(se = "CR1", df = "clusters"))), tolerance = 1e-12, info = lab)
		expect_equal(as.numeric(inf$compute_se()), as.numeric(inf$compute_se(procedure = edi_wald(se = "CR1"))), tolerance = 1e-12, info = lab)
		expect_equal(as.numeric(inf$compute_ci()), as.numeric(inf$compute_ci(procedure = edi_wald(se = "CR1"))), tolerance = 1e-12, info = lab)
		# a kernel choice with "auto" on a cluster design: auto resolves to CR1, so the choice applies
		expect_equal(as.numeric(inf$compute_se(procedure = edi_wald(quantile_kernel = "uniform"))),
			as.numeric(inf$compute_se(procedure = edi_wald(se = "CR1", quantile_kernel = "uniform"))), tolerance = 1e-12, info = lab)
	}
})

test_that("option plumbing: printed spec, memoization by kernel / bandwidth, get_vcov()", {
	skip_if_not_installed("quantreg")
	d = qcr_cluster_design("continuous")
	inf = InferenceContinQuantileRegr$new(d$des)
	s_g = inf$compute_se(procedure = edi_wald(se = "CR1"))
	s_u = inf$compute_se(procedure = edi_wald(se = "CR1", quantile_kernel = "uniform"))
	s_b = inf$compute_se(procedure = edi_wald(se = "CR1", quantile_bandwidth = "bofinger"))
	s_ub = inf$compute_se(procedure = edi_wald(se = "CR1", quantile_kernel = "uniform", quantile_bandwidth = "bofinger"))
	v = as.numeric(c(s_g, s_u, s_b, s_ub))
	expect_true(all(is.finite(v)))
	expect_identical(length(unique(round(v, 12))), 4L)
	# the defaults are left out of the printed spec; a choice is printed
	expect_false(grepl("quantile_", format(procedure_used(s_g))))
	expect_match(format(procedure_used(s_ub)), "quantile_kernel = \"uniform\", quantile_bandwidth = \"bofinger\"", fixed = TRUE)
	# naming the defaults is the same spec and number as leaving them out
	expect_identical(as.numeric(inf$compute_se(procedure = edi_wald(se = "CR1", quantile_kernel = "gaussian", quantile_bandwidth = "hall_sheather"))), as.numeric(s_g))
	# each choice is memoized separately on the object's fit
	keys = names(inf$.__enclos_env__$private$cached_values$wald_sandwich)
	expect_true(all(c("CR1", "CR1|quantile_uniform_hall_sheather", "CR1|quantile_gaussian_bofinger", "CR1|quantile_uniform_bofinger") %in% keys))
	expect_identical(as.numeric(inf$compute_se(procedure = edi_wald(se = "CR1"))), as.numeric(s_g))
	# get_vcov() carries the choice: the full Parente & Santos Silva matrix over the fit's coefficients
	inp = inf$.__enclos_env__$private$cached_values$quantile_sandwich_inputs
	ref = qcr_ref_vcov(as.matrix(inp$X), inp$y, inp$coefficients, 0.5, d$cl, "uniform", "bofinger", "CR1")$V
	V = inf$get_vcov(edi_wald(se = "CR1", quantile_kernel = "uniform", quantile_bandwidth = "bofinger"))
	expect_equal(unname(V), ref, tolerance = 1e-8)
	expect_identical(rownames(V), names(inf$get_coefficients()))
})
