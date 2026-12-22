# v1.1.0-TODO-294 TODO-7 (hc_sandwich_standard_errors_all_classes.md): the `se =` argument of the studentized
# resampling specs. edi_bootstrap() (studentized, bootstrap-t, symmetric-percentile-t) and edi_rand_bootstrap()
# (studentized, symmetric-percentile-t) take edi_wald()'s values from the same class-support entries; the worker
# hooks get the resolved `se` as an argument and compute each replicate's SE with the class's sandwich
# implementation (C++ engine) on that replicate's fit; each `se` keys its own draws; "class_default" reproduces
# the 1.0.x numbers. edi_randomization(statistic = "studentized") takes the same values once its statistic ships.

# The 1.0.x numbers (B = 39; 59 for the randomization-bootstrap interval), captured 2026-12-16 by loading the
# checkout with the seven resampling / unified-API files changed here restored to their state before this change
# (pkgload::load_all(compile = FALSE)); NA = refused (no randomization-bootstrap interval on a 0/1 response).
STUD_SE_CLASS_DEFAULT_GOLDEN = list(ols_unit = list(boot_stud_ci = c(0.0659863197522197, 0.890952404249167
), boot_t_pval = 0.0512820512820513, boot_spt_ci = c(0.153223583543229, 
0.936437281467484), rboot_stud_pval = 0.05, rboot_spt_ci = c(0.065659440038105, 
1.05897740982423)), logit_unit = list(boot_stud_ci = c(-1.14627046590881, 
0.97420518407088), boot_t_pval = 0.769230769230769, boot_spt_ci = c(-1.17455620906495, 
0.914887399850883), rboot_stud_pval = 0.8, rboot_spt_ci = NA_real_), 
    ols_cluster = list(boot_stud_ci = c(-0.13737964839129, 3.55214260334678
    ), boot_t_pval = 0.102564102564103, boot_spt_ci = c(-1.16720901416845, 
    3.26116828616241), rboot_stud_pval = 0.15, rboot_spt_ci = c(-73.0664934400265, 
    75.1604527120205)), ols_binmatch = list(boot_stud_ci = c(-0.941889968465074, 
    1.1113249805711), boot_t_pval = 0.692307692307692, boot_spt_ci = c(-0.804546379994804, 
    1.20991399981122), rboot_stud_pval = 0.45, rboot_spt_ci = c(-0.973183925802828, 
    1.39814934121443)))

stud_binmatch_design = function() {
	set.seed(29407L); n = 40L
	X = data.frame(x1 = round(stats::rnorm(n), 6), x2 = round(stats::rnorm(n), 6))
	des = DesignFixedBinaryMatch$new(n = n, response_type = "continuous", verbose = FALSE, seed = 29407L)
	des$add_all_subjects_to_experiment(X); des$assign_w_to_all_subjects()
	w = des$get_w(); des$add_all_subject_responses(round(1 + 0.5 * w + 0.4 * X$x1 + stats::rnorm(n, sd = 0.7 + 0.8 * w), 6))
	des
}

stud_golden_new = function(k) {
	inf = switch(k,
		ols_unit = InferenceContinOLS$new(unified_api_fixture_design("continuous", "bernoulli"), verbose = FALSE),
		logit_unit = InferenceIncidLogRegr$new(unified_api_fixture_design("incidence", "bernoulli"), verbose = FALSE),
		ols_cluster = InferenceContinOLS$new(rse_lin_cluster_design("continuous"), verbose = FALSE),
		ols_binmatch = InferenceContinOLS$new(stud_binmatch_design(), verbose = FALSE))
	inf$num_cores = 1L
	inf
}

stud_ctx = function(class_name) list(support = EDI:::EDI_UNIFIED_CLASS_SUPPORT[[class_name]])

# rows / design of one resampled sample, for the external references
stud_frame = function(des, i_b, w = NULL) {
	X = as.data.frame(des$get_X())
	X = X[i_b, setdiff(names(X), "cl"), drop = FALSE]
	data.frame(y = des$get_y()[i_b], w = if (is.null(w)) des$get_w()[i_b] else w, X)
}

# Cluster ids of a cluster bootstrap draw, built independently of EDI's rule: walk i_b, each segment is one whole
# cluster (all of its rows), so a cluster drawn twice is two clusters.
stud_draw_clusters = function(labels, i_b) {
	sizes = table(labels)
	ids = integer(length(i_b)); p = 1L; g = 0L
	while (p <= length(i_b)) {
		lab = labels[i_b[p]]; s = sizes[[as.character(lab)]]; g = g + 1L
		seg = p:(p + s - 1L)
		stopifnot(all(labels[i_b[seg]] == lab), length(unique(i_b[seg])) == s)
		ids[seg] = g; p = p + s
	}
	ids
}

# calls of the C++ sandwich engine while `code` runs
stud_engine_counter = function(code) {
	ns = asNamespace("EDI")
	orig = get("hc_meat_cpp", envir = ns)
	calls = 0L
	counting = function(...) { calls <<- calls + 1L; orig(...) }
	unlockBinding("hc_meat_cpp", ns); assign("hc_meat_cpp", counting, envir = ns); lockBinding("hc_meat_cpp", ns)
	on.exit({ unlockBinding("hc_meat_cpp", ns); assign("hc_meat_cpp", orig, envir = ns); lockBinding("hc_meat_cpp", ns) })
	force(code)
	calls
}

stud_ols_new = function(des) { i = rse_lin_new("InferenceContinOLS", des); i$num_cores = 1L; i }
stud_logit_new = function(des) { i = rse_glm_new("InferenceIncidLogRegr", des); i$num_cores = 1L; i }

test_that("class support: the studentized specs take edi_wald()'s values on their studentized types, from the registry", {
	for (cl in c(names(RSE_LIN_CLASSES), names(RSE_GLM_CLASSES))) {
		ctx = stud_ctx(cl)
		wald = ctx$support$wald_se_types
		expect_setequal(EDI:::edi_unified_studentized_se_values(ctx, TRUE), setdiff(wald, "jackknife"))
		expect_true(all(c("classical", "HC2", "CR2b") %in% EDI:::edi_unified_studentized_se_values(ctx, TRUE)), info = cl)
		# a non-studentized type and the Bayesian bootstrap read no sandwich SE
		expect_false(any(EDI:::edi_unified_studentized_se_values(ctx, FALSE) %in% EDI:::EDI_UNIFIED_WALD_SANDWICH_SE), info = cl)
		expect_false(any(EDI:::edi_unified_studentized_se_values(ctx, TRUE, "bayesian") %in% EDI:::EDI_UNIFIED_WALD_SANDWICH_SE), info = cl)
	}
	# every class: exactly edi_wald()'s list (so a tier's types arrive here in the change that ships them for
	# edi_wald(), and a class whose tier has not shipped lists none)
	for (cl in names(EDI:::EDI_UNIFIED_CLASS_SUPPORT)) {
		sv = EDI:::edi_unified_studentized_se_values(stud_ctx(cl), TRUE)
		expect_setequal(sv, setdiff(EDI:::EDI_UNIFIED_CLASS_SUPPORT[[cl]]$wald_se_types, "jackknife"))
	}
})

test_that("OLS, unit design: each bootstrap / bootstrap-randomization replicate's SE is the named type on that replicate (sandwich::vcovHC)", {
	skip_on_cran()
	skip_if_not_installed("sandwich")
	des = unified_api_fixture_design("continuous", "bernoulli")
	inf = stud_ols_new(des)
	priv = inf$.__enclos_env__$private
	set.seed(29471L)
	for (b in 1:3) {
		dr = priv$bootstrap_sample_indices(priv$n)
		d = stud_frame(des, dr$i_b)
		m = stats::lm(y ~ ., data = d)
		for (se in c("HC0", "HC1", "HC2", "HC3")) {
			st = priv$bootstrap_replication_stats(dr, require_se = TRUE, se_type = se)
			expect_equal(unname(st[["theta"]]), unname(stats::coef(m)[["w"]]), tolerance = 1e-10)
			expect_equal(unname(st[["se"]]), sqrt(sandwich::vcovHC(m, type = se)["w", "w"]), tolerance = 1e-8, info = paste(b, se))
		}
		st = priv$bootstrap_replication_stats(dr, require_se = TRUE, se_type = "classical")
		expect_equal(unname(st[["se"]]), summary(m)$coefficients["w", 2], tolerance = 1e-8)
		# the class's own SE path is the 1.0.x one
		expect_identical(priv$bootstrap_replication_stats(dr, require_se = TRUE), priv$bootstrap_replication_stats(dr, require_se = TRUE, se_type = "class_default"))
	}
	draws = priv$generate_rand_bootstrap_draws(3L, materialize_w = TRUE)
	for (dr in draws) {
		d = stud_frame(des, dr$i_b, w = dr$w_b)
		m = stats::lm(y ~ ., data = d)
		for (se in c("HC0", "HC2", "HC3")) {
			st = priv$run_rand_bootstrap_iteration_with_se(dr, 0, "none", priv$y, se_type = se)
			expect_equal(unname(st[["t0"]]), unname(stats::coef(m)[["w"]]), tolerance = 1e-10)
			expect_equal(unname(st[["se0"]]), sqrt(sandwich::vcovHC(m, type = se)["w", "w"]), tolerance = 1e-8, info = se)
		}
	}
})

test_that("logit, unit design: each replicate's SE is the named type on that replicate (sandwich::vcovHC on glm)", {
	skip_on_cran()
	skip_if_not_installed("sandwich")
	des = rse_glm_unit_design("InferenceIncidLogRegr")
	des_b = DesignFixedBernoulli$new(n = des$get_n(), response_type = "incidence", verbose = FALSE)
	d0 = rse_glm_unit_data()
	rse_glm_fill(des_b, data.frame(x = d0$x), d0$w, d0$yb)
	inf = stud_logit_new(des_b)
	priv = inf$.__enclos_env__$private
	set.seed(29472L)
	n_ok = 0L
	for (b in 1:6) {
		dr = priv$bootstrap_sample_indices(priv$n)
		d = stud_frame(des_b, dr$i_b)
		m = suppressWarnings(stats::glm(y ~ ., data = d, family = stats::binomial(), control = stats::glm.control(epsilon = 1e-14, maxit = 100)))
		if (!m$converged) next
		n_ok = n_ok + 1L
		for (se in c("HC0", "HC1", "HC2", "HC3", "classical")) {
			st = priv$bootstrap_replication_stats(dr, require_se = TRUE, se_type = se)
			ref = if (identical(se, "classical")) sqrt(stats::vcov(m)["w", "w"]) else sqrt(sandwich::vcovHC(m, type = se)["w", "w"])
			expect_equal(unname(st[["theta"]]), unname(stats::coef(m)[["w"]]), tolerance = 1e-6)
			expect_equal(unname(st[["se"]]), ref, tolerance = 1e-6, info = paste(b, se))
		}
	}
	expect_gte(n_ok, 3L)
})

test_that("cluster designs: a replicate's CR SE uses the replicate's own clusters (a cluster drawn twice is two clusters)", {
	skip_on_cran()
	skip_if_not_installed("sandwich")
	skip_if_not_installed("clubSandwich")
	# OLS on a cluster-randomized design
	des = rse_lin_cluster_design("continuous")
	inf = stud_ols_new(des)
	priv = inf$.__enclos_env__$private
	labels = rse_lin_cluster_data()$cl
	set.seed(29473L)
	saw_duplicate = FALSE
	for (b in 1:3) {
		dr = priv$bootstrap_sample_indices(priv$n)
		ids = stud_draw_clusters(labels, dr$i_b)
		saw_duplicate = saw_duplicate || length(unique(ids)) > length(unique(labels[dr$i_b]))
		expect_identical(as.integer(EDI:::edi_resampling_draw_cluster_ids(inf, dr)), ids)
		d = stud_frame(des, dr$i_b)
		m = stats::lm(y ~ ., data = d)
		st = function(se) priv$bootstrap_replication_stats(dr, require_se = TRUE, se_type = se)[["se"]]
		expect_equal(unname(st("CR2b")), sqrt(as.matrix(clubSandwich::vcovCR(m, cluster = ids, type = "CR2"))["w", "w"]), tolerance = 1e-8)
		expect_equal(unname(st("CR1")), sqrt(sandwich::vcovCL(m, cluster = ids, type = "HC1")["w", "w"]), tolerance = 1e-8)
		expect_equal(unname(st("CR0a")), sqrt(sandwich::vcovCL(m, cluster = ids, type = "HC0", cadjust = FALSE)["w", "w"]), tolerance = 1e-8)
		expect_equal(unname(st("HC2")), sqrt(sandwich::vcovHC(m, type = "HC2")["w", "w"]), tolerance = 1e-8)
	}
	expect_true(saw_duplicate)
	# logit on a pair-clustered design (20 pairs)
	desp = rse_glm_pair_design("InferenceIncidLogRegr")
	infp = stud_logit_new(desp)
	privp = infp$.__enclos_env__$private
	labp = rse_glm_pair_data()$cl
	set.seed(29474L)
	n_ok = 0L
	for (b in 1:5) {
		dr = privp$bootstrap_sample_indices(privp$n)
		ids = stud_draw_clusters(labp, dr$i_b)
		d = stud_frame(desp, dr$i_b)
		m = suppressWarnings(stats::glm(y ~ ., data = d, family = stats::binomial(), control = stats::glm.control(epsilon = 1e-14, maxit = 100)))
		if (!m$converged) next
		n_ok = n_ok + 1L
		st = function(se) privp$bootstrap_replication_stats(dr, require_se = TRUE, se_type = se)[["se"]]
		expect_equal(unname(st("CR1")), sqrt(sandwich::vcovCL(m, cluster = ids, type = "HC1")["w", "w"]), tolerance = 1e-6)
		expect_equal(unname(st("CR3")), sqrt(as.matrix(clubSandwich::vcovCR(m, cluster = ids, type = "CR3"))["w", "w"]), tolerance = 1e-6)
	}
	expect_gte(n_ok, 3L)
	# a bootstrap-randomization draw on the cluster design: its clusters, its fresh assignment
	drr = priv$generate_rand_bootstrap_draws(2L, materialize_w = TRUE)
	for (dr in drr) {
		ids = stud_draw_clusters(labels, dr$i_b)
		m = stats::lm(y ~ ., data = stud_frame(des, dr$i_b, w = dr$w_b))
		st = priv$run_rand_bootstrap_iteration_with_se(dr, 0, "none", priv$y, se_type = "CR2b")
		expect_equal(unname(st[["se0"]]), sqrt(as.matrix(clubSandwich::vcovCR(m, cluster = ids, type = "CR2"))["w", "w"]), tolerance = 1e-8)
	}
})

test_that("a pair-matching design: a replicate's pairs are its clusters (m_vec_b)", {
	skip_on_cran()
	skip_if_not_installed("clubSandwich")
	des = stud_binmatch_design()
	inf = stud_ols_new(des)
	priv = inf$.__enclos_env__$private
	set.seed(29475L)
	dr = priv$bootstrap_sample_indices(priv$n)
	skip_if(is.null(dr$m_vec_b), "the design's bootstrap does not resample pairs")
	ids = EDI:::compute_cluster_ids_cpp(as.integer(dr$m_vec_b))
	m = stats::lm(y ~ ., data = stud_frame(des, dr$i_b))
	st = priv$bootstrap_replication_stats(dr, require_se = TRUE, se_type = "CR2b")
	expect_equal(unname(st[["se"]]), sqrt(as.matrix(clubSandwich::vcovCR(m, cluster = ids, type = "CR2"))["w", "w"]), tolerance = 1e-8)
})

test_that("end to end: the studentized interval pivots each replicate by its named-type SE and the observed estimate by the same type", {
	skip_on_cran()
	des = unified_api_fixture_design("continuous", "bernoulli")
	inf = stud_ols_new(des)
	est = as.numeric(inf$compute_estimate())
	for (se in c("HC2", "HC3")) {
		r = inf$compute_ci(procedure = edi_bootstrap(type = "studentized", B = 39, se = se))
		expect_identical(procedure_used(r)$args$se, se)
		d = resampled_draws(r)
		se_hat = as.numeric(inf$compute_se(procedure = edi_wald(se = se)))
		piv = (as.numeric(d) - est) / attr(d, "se")
		ok = is.finite(piv)
		q = stats::quantile(piv[ok], c(0.975, 0.025), type = 8, names = FALSE)
		expect_equal(as.numeric(r), c(est - q[1L] * se_hat, est - q[2L] * se_hat), tolerance = 1e-10, info = se)
		r0 = inf$compute_ci(procedure = edi_bootstrap(type = "studentized", B = 39, se = "class_default"))
		# the same resamples (same seed), different SEs
		expect_identical(as.numeric(resampled_draws(r0)), as.numeric(d))
		expect_false(isTRUE(all.equal(attr(resampled_draws(r0), "se"), attr(d, "se"))))
	}
	p = inf$compute_pval(procedure = edi_rand_bootstrap(type = "studentized", B = 39, se = "HC2"))
	expect_identical(procedure_used(p)$args$se, "HC2")
	expect_true(is.finite(as.numeric(p)))
	expect_true(is.finite(as.numeric(inf$compute_pval(procedure = edi_bootstrap(type = "bootstrap-t", B = 39, se = "HC1")))))
	expect_true(all(is.finite(as.numeric(inf$compute_ci(procedure = edi_rand_bootstrap(type = "symmetric-percentile-t", B = 59, se = "HC3"))))))
})

test_that("memoization: each se has its own entry and its own draws; returning to an se recomputes nothing", {
	skip_on_cran()
	des = unified_api_fixture_design("continuous", "bernoulli")
	inf = stud_ols_new(des)
	priv = inf$.__enclos_env__$private
	memo_n = function() length(priv$unified_memo$order)
	spec = function(se) edi_bootstrap(type = "studentized", B = 39, se = se)
	n0 = memo_n()
	calls_hc2 = stud_engine_counter(v_hc2 <- as.numeric(inf$compute_ci(procedure = spec("HC2"))))
	expect_gt(calls_hc2, 39L)
	n1 = memo_n()
	expect_gt(n1, n0)
	calls_hc3 = stud_engine_counter(v_hc3 <- as.numeric(inf$compute_ci(procedure = spec("HC3"))))
	expect_gt(calls_hc3, 39L)
	expect_gt(memo_n(), n1)
	expect_false(isTRUE(all.equal(v_hc2, v_hc3)))
	n2 = memo_n()
	# back to HC2 and HC3: memo hits, no engine call, bit-identical
	expect_identical(stud_engine_counter(expect_identical(as.numeric(inf$compute_ci(procedure = spec("HC2"))), v_hc2)), 0L)
	expect_identical(stud_engine_counter(expect_identical(as.numeric(inf$compute_ci(procedure = spec("HC3"))), v_hc3)), 0L)
	expect_identical(memo_n(), n2)
	# the class's own SE never calls the engine
	expect_identical(stud_engine_counter(inf$compute_ci(procedure = spec("class_default"))), 0L)
	# the internal draws cache keys the type: one entry per se (the class's own keeps its 1.0.x key)
	work = stud_ols_new(des)
	wp = work$.__enclos_env__$private
	for (se in c("class_default", "HC2", "HC3")) EDI:::edi_with_studentized_se(wp, se, function() wp$approximate_bootstrap_statistics_beta_hat_T(B = 19, show_progress = FALSE, require_se = TRUE))
	keys = names(wp$cached_values$boot_stats_cache)
	expect_setequal(keys, c("stats::19::plain::se", "stats::19::plain::se_type=HC2::se", "stats::19::plain::se_type=HC3::se"))
	# outside a verb call nothing is handed over
	expect_null(wp$unified_studentized_se)
	expect_identical(EDI:::edi_studentized_se_type(wp), "class_default")
})

test_that("se = \"class_default\" (and \"auto\" before the resampling flip) reproduce the 1.0.x numbers exactly", {
	skip_on_cran()
	flipped = isTRUE(EDI:::EDI_UNIFIED_STUDENTIZED_SE_AUTO_FOLLOWS_WALD)
	for (k in names(STUD_SE_CLASS_DEFAULT_GOLDEN)) {
		inf = stud_golden_new(k)
		g = STUD_SE_CLASS_DEFAULT_GOLDEN[[k]]
		q = function(e) suppressMessages(suppressWarnings(as.numeric(e)))
		for (se in if (flipped) "class_default" else c("auto", "class_default")) {
			expect_equal(q(inf$compute_ci(procedure = edi_bootstrap(type = "studentized", B = 39, se = se))), g$boot_stud_ci, tolerance = 1e-12, info = paste(k, se))
			expect_equal(q(inf$compute_pval(procedure = edi_bootstrap(type = "bootstrap-t", B = 39, se = se))), g$boot_t_pval, tolerance = 1e-12, info = paste(k, se))
			expect_equal(q(inf$compute_ci(procedure = edi_bootstrap(type = "symmetric-percentile-t", B = 39, se = se))), g$boot_spt_ci, tolerance = 1e-12, info = paste(k, se))
			expect_equal(q(inf$compute_pval(procedure = edi_rand_bootstrap(type = "studentized", B = 39, se = se))), g$rboot_stud_pval, tolerance = 1e-12, info = paste(k, se))
			if (!anyNA(g$rboot_spt_ci)) expect_equal(q(inf$compute_ci(procedure = edi_rand_bootstrap(type = "symmetric-percentile-t", B = 59, se = se))), g$rboot_spt_ci, tolerance = 1e-12, info = paste(k, se))
		}
		# "auto": the class's own SE before the flip, edi_wald()'s resolved default after it
		auto_se = if (flipped) procedure_used(inf$compute_se(procedure = edi_wald()))$args$se else "class_default"
		expect_identical(procedure_used(suppressWarnings(inf$compute_ci(procedure = edi_bootstrap(type = "studentized", B = 39))))$args$se, auto_se)
	}
})

# Runs `code` with the resampling "auto" switch set to `value` (restored on exit), so both settings are checked
# whichever one the tree ships.
stud_with_auto_flip = function(value, code) {
	ns = asNamespace("EDI")
	old = get("EDI_UNIFIED_STUDENTIZED_SE_AUTO_FOLLOWS_WALD", envir = ns)
	unlockBinding("EDI_UNIFIED_STUDENTIZED_SE_AUTO_FOLLOWS_WALD", ns)
	assign("EDI_UNIFIED_STUDENTIZED_SE_AUTO_FOLLOWS_WALD", value, envir = ns)
	on.exit({ assign("EDI_UNIFIED_STUDENTIZED_SE_AUTO_FOLLOWS_WALD", old, envir = ns); lockBinding("EDI_UNIFIED_STUDENTIZED_SE_AUTO_FOLLOWS_WALD", ns) })
	force(code)
}

test_that("se = \"auto\" keeps the class's own SE until the resampling flip; with the flip it is edi_wald()'s default", {
	skip_on_cran()
	expect_true(is.logical(EDI:::EDI_UNIFIED_STUDENTIZED_SE_AUTO_FOLLOWS_WALD) && length(EDI:::EDI_UNIFIED_STUDENTIZED_SE_AUTO_FOLLOWS_WALD) == 1L)
	# fresh objects per setting: a resolved "auto" is cached with the call, so the switch is a load-time constant
	stud_with_auto_flip(FALSE, {
		expect_identical(procedure_used(stud_ols_new(unified_api_fixture_design("continuous", "bernoulli"))$compute_ci(procedure = edi_bootstrap(type = "studentized", B = 19)))$args$se, "class_default")
		expect_identical(procedure_used(stud_ols_new(rse_lin_cluster_design("continuous"))$compute_pval(procedure = edi_rand_bootstrap(type = "studentized", B = 19)))$args$se, "class_default")
	})
	unit = stud_ols_new(unified_api_fixture_design("continuous", "bernoulli"))
	clus = stud_ols_new(rse_lin_cluster_design("continuous"))
	stud_with_auto_flip(TRUE, for (o in list(list(inf = unit, se = "HC2"), list(inf = clus, se = "CR2b"))) {
		expect_identical(procedure_used(o$inf$compute_ci(procedure = edi_bootstrap(type = "studentized", B = 19)))$args$se, o$se)
		expect_identical(procedure_used(o$inf$compute_pval(procedure = edi_rand_bootstrap(type = "studentized", B = 19)))$args$se, o$se)
		# the same SE edi_wald() resolves "auto" to
		expect_identical(procedure_used(o$inf$compute_se())$args$se, o$se)
		# the Bayesian bootstrap and the non-studentized types are unchanged
		expect_identical(procedure_used(o$inf$compute_ci(procedure = edi_bootstrap(type = "studentized", B = 19, weights = "bayesian")))$args$se, "class_default")
		expect_identical(procedure_used(o$inf$compute_ci(procedure = edi_bootstrap(type = "percentile", B = 19)))$args$se, "not_applicable")
	})
})

test_that("refusals carry the reason and leave the object as it was", {
	skip_on_cran()
	unit = stud_ols_new(unified_api_fixture_design("continuous", "bernoulli"))
	clus = stud_ols_new(rse_lin_cluster_design("continuous"))
	before = unit$compute_ci(procedure = edi_bootstrap(type = "studentized", B = 19))
	memo = length(unit$.__enclos_env__$private$unified_memo$order)
	refused = function(expr, reason, pattern) {
		err = tryCatch(expr, edi_unsupported_procedure = function(e) e)
		expect_s3_class(err, "edi_unsupported_procedure")
		expect_identical(err$reason, reason)
		expect_match(conditionMessage(err), pattern, fixed = TRUE)
	}
	# a CR type on a unit design / a unit-only HC type on a cluster design (the edi_wald() predicates)
	refused(unit$compute_ci(procedure = edi_bootstrap(type = "studentized", B = 19, se = "CR2")), "cluster_design_not_met", "CR2b")
	refused(unit$compute_pval(procedure = edi_rand_bootstrap(type = "studentized", B = 19, se = "CR1")), "cluster_design_not_met", "CR1")
	refused(clus$compute_ci(procedure = edi_bootstrap(type = "studentized", B = 19, se = "HC4")), "no_cluster_design_not_met", "HC4")
	# a type that divides by no SE
	refused(unit$compute_ci(procedure = edi_bootstrap(type = "percentile", B = 19, se = "HC2")), "bootstrap_se_not_applicable_to_type", "divides by none")
	refused(unit$compute_pval(procedure = edi_rand_bootstrap(type = "percentile", B = 19, se = "HC2")), "rand_bootstrap_se_not_applicable_to_type", "divides by none")
	refused(unit$compute_pval(procedure = edi_randomization(statistic = "estimate", r = 19, se = "HC2")), "randomization_se_not_applicable_to_type", "divides by none")
	# the Bayesian bootstrap's weighted refits
	refused(unit$compute_ci(procedure = edi_bootstrap(type = "studentized", B = 19, weights = "bayesian", se = "HC2")),
		"bayesian_bootstrap_sandwich_se_not_supported", "weighted refit")
	# the jackknife (was accepted and silently ignored)
	refused(unit$compute_ci(procedure = edi_bootstrap(type = "studentized", B = 19, se = "jackknife")), "bootstrap_jackknife_se_not_supported", "delete-one jackknife")
	refused(unit$compute_pval(procedure = edi_rand_bootstrap(type = "studentized", B = 19, se = "jackknife")), "rand_bootstrap_jackknife_se_not_supported", "delete-one jackknife")
	# a type the class's tier has not shipped: the registry's note
	if (!("HC1" %in% EDI:::EDI_UNIFIED_CLASS_SUPPORT$InferencePropBetaRegr$wald_se_types)) {
		beta = rse_glm_new("InferencePropBetaRegr", rse_glm_unit_design("InferencePropFractionalLogit"))
		refused(beta$compute_ci(procedure = edi_bootstrap(type = "studentized", B = 19, se = "HC1")), "bootstrap_se_not_supported", "not shipped it yet")
	}
	# nothing changed on the object
	expect_identical(length(unit$.__enclos_env__$private$unified_memo$order), memo)
	expect_identical(as.numeric(unit$compute_ci(procedure = edi_bootstrap(type = "studentized", B = 19))), as.numeric(before))
	expect_null(unit$.__enclos_env__$private$unified_studentized_se)
	# the studentized randomization statistic itself is still refused as not yet available
	refused(unit$compute_pval(procedure = edi_randomization(statistic = "studentized", se = "HC2")),
		"randomization_studentized_statistic_not_yet_available", "planned for EDI v1.1.0")
})

# ---- tier 3 (likelihood, HC0 / HC1) and tier 4 (KK pair clusters, CR types): the specs take them as edi_wald() does

# beta regression on the tier-2 unit fixture's fractional response, on a Bernoulli design (the bootstrap refuses the
# plain test fixture design)
stud_beta_new = function() {
	d = rse_glm_unit_data()
	des = rse_glm_fill(DesignFixedBernoulli$new(n = nrow(d), response_type = "proportion", verbose = FALSE), data.frame(x = d$x), d$w, d$yp)
	i = rse_glm_new("InferencePropBetaRegr", des); i$num_cores = 1L; i
}

# the KK GEE on a fixed pair-matching design (the bootstrap does not resample a sequential KK14 design)
stud_kkgee_new = function() {
	set.seed(29408L); n = 40L
	X = data.frame(x1 = round(stats::rnorm(n), 6), x2 = round(stats::rnorm(n), 6))
	des = DesignFixedBinaryMatch$new(n = n, response_type = "incidence", verbose = FALSE, seed = 29408L)
	des$add_all_subjects_to_experiment(X); des$assign_w_to_all_subjects()
	w = des$get_w(); des$add_all_subject_responses(stats::rbinom(n, 1, stats::plogis(-0.2 + 0.3 * w + 0.5 * X$x1)))
	i = suppressWarnings(InferenceIncidKKGEE$new(des, verbose = FALSE)); i$num_cores = 1L; i
}

test_that("tier 3 (beta regression): each replicate's HC1 SE is edi_wald(se = \"HC1\") on that replicate's data", {
	skip_on_cran()
	expect_true(all(c("HC0", "HC1") %in% EDI:::edi_unified_studentized_se_values(stud_ctx("InferencePropBetaRegr"), TRUE)))
	d = rse_glm_unit_data()
	inf = stud_beta_new()
	priv = inf$.__enclos_env__$private
	refit = function(i_b, w) {
		des = rse_glm_fill(DesignFixedTestFixture$new(n = length(i_b), response_type = "proportion", verbose = FALSE),
			data.frame(x = d$x[i_b]), w, d$yp[i_b])
		sub = rse_glm_new("InferencePropBetaRegr", des)
		c(theta = as.numeric(sub$compute_estimate()), HC0 = as.numeric(sub$compute_se(procedure = edi_wald(se = "HC0"))),
			HC1 = as.numeric(sub$compute_se(procedure = edi_wald(se = "HC1"))))
	}
	set.seed(29481L)
	for (b in 1:2) {
		dr = priv$bootstrap_sample_indices(priv$n)
		ref = refit(dr$i_b, d$w[dr$i_b])
		for (se in c("HC0", "HC1")) {
			st = priv$bootstrap_replication_stats(dr, require_se = TRUE, se_type = se)
			expect_equal(unname(st[["theta"]]), unname(ref[["theta"]]), tolerance = 1e-6)
			expect_equal(unname(st[["se"]]), unname(ref[[se]]), tolerance = 1e-6, info = paste(b, se))
		}
	}
	dr = priv$generate_rand_bootstrap_draws(1L, materialize_w = TRUE)[[1L]]
	expect_false(is.null(dr$w_b))
	ref = refit(dr$i_b, dr$w_b)
	st = priv$run_rand_bootstrap_iteration_with_se(dr, 0, "none", priv$y, se_type = "HC1")
	expect_equal(unname(st[["se0"]]), unname(ref[["HC1"]]), tolerance = 1e-6)
	# end to end: the studentized interval pivots by HC1 and uses the observed edi_wald(se = "HC1")
	r = inf$compute_ci(procedure = edi_bootstrap(type = "studentized", B = 19, se = "HC1"))
	expect_identical(procedure_used(r)$args$se, "HC1")
	dd = resampled_draws(r)
	est = as.numeric(inf$compute_estimate())
	piv = (as.numeric(dd) - est) / attr(dd, "se")
	q = stats::quantile(piv[is.finite(piv)], c(0.975, 0.025), type = 8, names = FALSE)
	se_hat = as.numeric(inf$compute_se(procedure = edi_wald(se = "HC1")))
	expect_equal(as.numeric(r), c(est - q[1L] * se_hat, est - q[2L] * se_hat), tolerance = 1e-8)
	# a type tier 3 does not have is refused with the registry's reason
	err = tryCatch(inf$compute_ci(procedure = edi_bootstrap(type = "studentized", B = 19, se = "HC2")), edi_unsupported_procedure = function(e) e)
	expect_s3_class(err, "edi_unsupported_procedure")
})

test_that("tier 4 (KK GEE on matched pairs): the studentized specs take its CR types; the pivot uses edi_wald(se = <type>)", {
	skip_on_cran()
	expect_true(all(c("CR1", "CR2b") %in% EDI:::edi_unified_studentized_se_values(stud_ctx("InferenceIncidKKGEE"), TRUE)))
	inf = stud_kkgee_new()
	est = as.numeric(inf$compute_estimate())
	ci_of = function(se) suppressWarnings(inf$compute_ci(procedure = edi_bootstrap(type = "studentized", B = 59, se = se)))
	r0 = ci_of("class_default")
	for (se in c("CR1", "CR2b")) {
		r = ci_of(se)
		expect_identical(procedure_used(r)$args$se, se)
		dd = resampled_draws(r)
		expect_true(all(is.finite(attr(dd, "se"))))
		piv = (as.numeric(dd) - est) / attr(dd, "se")
		q = stats::quantile(piv[is.finite(piv)], c(0.975, 0.025), type = 8, names = FALSE)
		se_hat = as.numeric(suppressWarnings(inf$compute_se(procedure = edi_wald(se = se))))
		expect_equal(as.numeric(r), c(est - q[1L] * se_hat, est - q[2L] * se_hat), tolerance = 1e-8, info = se)
		# same resamples as the class's own SE
		expect_identical(as.numeric(resampled_draws(r0)), as.numeric(dd))
	}
	# The class's own SE is the pair-cluster CR0a sandwich, so each replicate's CR1 is its CR0a times that replicate's
	# small-sample factor G / (G - 1) (n - 1) / (n - k) (> 1; G and k are the replicate's own, so the factor varies a
	# little between replicates); CR2b's per-cluster leverage adjustment gives a different interval.
	ratio = attr(resampled_draws(ci_of("CR1")), "se") / attr(resampled_draws(r0), "se")
	expect_true(all(ratio > 1 & ratio < 1.25))
	expect_false(isTRUE(all.equal(as.numeric(ci_of("CR2b")), as.numeric(r0))))
	# a per-subject HC type ignores the pairing and is refused (tier 4 lists CR types only)
	err = tryCatch(inf$compute_ci(procedure = edi_bootstrap(type = "studentized", B = 19, se = "HC1")), edi_unsupported_procedure = function(e) e)
	expect_s3_class(err, "edi_unsupported_procedure")
})

test_that("after the resampling flip, \"auto\" on tier 3 and tier 4 resolves to edi_wald()'s default for that class and design", {
	skip_on_cran()
	beta = stud_beta_new()
	gee = stud_kkgee_new()
	stud_with_auto_flip(TRUE, for (inf in list(beta, gee)) {
		wald_se = procedure_used(suppressWarnings(inf$compute_se(procedure = edi_wald())))$args$se
		boot = suppressWarnings(inf$compute_ci(procedure = edi_bootstrap(type = "studentized", B = 19)))
		expect_identical(procedure_used(boot)$args$se, wald_se)
		rb = suppressWarnings(inf$compute_pval(procedure = edi_rand_bootstrap(type = "studentized", B = 19)))
		expect_identical(procedure_used(rb)$args$se, wald_se)
		# identical to naming that type
		expect_identical(as.numeric(boot), as.numeric(suppressWarnings(inf$compute_ci(procedure = edi_bootstrap(type = "studentized", B = 19, se = wald_se)))))
	})
	# the ruled defaults: HC1 on tier 3 without clusters; on KK pairs the class's cluster default
	stud_with_auto_flip(TRUE, {
		expect_identical(procedure_used(beta$compute_ci(procedure = edi_bootstrap(type = "studentized", B = 19)))$args$se, "HC1")
		expect_true(procedure_used(suppressWarnings(gee$compute_ci(procedure = edi_bootstrap(type = "studentized", B = 19))))$args$se %in% EDI:::EDI_UNIFIED_WALD_CR_SE)
	})
	stud_with_auto_flip(FALSE, expect_identical(procedure_used(stud_beta_new()$compute_ci(procedure = edi_bootstrap(type = "studentized", B = 19)))$args$se, "class_default"))
})

test_that("the pooled-variance mean difference studentizes each resample by the pooled SE under se = \"auto\"", {
	skip_on_cran()
	# DECISION-v1.1.0-TODO-294ar: "auto" is "classical" here; "class_default" reads the shared mean-difference fit's unpooled SE
	set.seed(1); n = 40L
	des = DesignFixediBCRD$new(n = n, response_type = "continuous", verbose = FALSE)
	des$add_all_subjects_to_experiment(data.frame(x = rnorm(n)))
	des$assign_w_to_all_subjects()
	w = des$get_w(); y = rnorm(n, sd = ifelse(w == 1, 3, 1))
	des$add_all_subject_responses(y)
	inf = InferenceAllSimpleMeanDiffPooledVar$new(des)
	se = procedure_used(inf$compute_ci(procedure = edi_bootstrap(type = "studentized", B = 19)))$args$se
	expect_identical(se, "classical")
	i_b = sample(n, n, TRUE); yb = y[i_b]; tr = w[i_b] == 1
	pooled = sqrt((sum((yb[tr] - mean(yb[tr]))^2) + sum((yb[!tr] - mean(yb[!tr]))^2)) / (n - 2) * (1 / sum(tr) + 1 / sum(!tr)))
	r = inf$.__enclos_env__$private$bootstrap_replication_stats(list(i_b = i_b), require_se = TRUE, se_type = se)
	expect_equal(unname(r[["se"]]), pooled, tolerance = 1e-10)
})
