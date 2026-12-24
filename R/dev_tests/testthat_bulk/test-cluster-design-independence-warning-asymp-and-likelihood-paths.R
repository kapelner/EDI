library(testthat)
library(EDI)
# edi_wald(se = "class_default") pins the class's own Wald SE here: since hc_sandwich_standard_errors_all_classes.md TODO-10 the default
# edi_wald() is the ruled robust type (HC2 / CR2) on the tier-1 / tier-2 classes (DECISION-v1.1.0-TODO-294).

# TODO-103 interim warning: classes whose Wald SE / likelihood-based procedures treat
# subjects as independent warn ONCE per object per procedure family on cluster designs.

cls = "edi_cluster_independence_warning"

make_cluster_des_rt = function(response_type, G = 20L, m = 10L, seed = 3L, Design = DesignFixedCluster){
	set.seed(seed)
	n = G * m
	cl = rep(seq_len(G), each = m)
	u = rnorm(G, sd = 0.5)[cl]
	X = data.frame(pretest = rnorm(n), school = factor(cl))
	des = Design$new(n = n, response_type = response_type, cluster_col = "school", verbose = FALSE)
	des$add_all_subjects_to_experiment(X)
	des$assign_w_to_all_subjects()
	w = des$get_w()
	eta = 0.3 * w + 0.3 * X$pretest + u
	if (response_type == "continuous") des$add_all_subject_responses(eta + rnorm(n))
	if (response_type == "incidence") des$add_all_subject_responses(rbinom(n, 1, plogis(eta)))
	if (response_type == "count") des$add_all_subject_responses(rpois(n, exp(eta)))
	if (response_type == "survival") des$add_all_subject_responses(rexp(n, exp(eta)) + 0.01)
	if (response_type == "ordinal") des$add_all_subject_responses(as.integer(cut(eta + rlogis(n), c(-Inf, -0.5, 0.5, 1.5, Inf))))
	if (response_type == "proportion") des$add_all_subject_responses(plogis(eta + rnorm(n, sd = 0.5)))
	des
}

count_cluster_warnings = function(expr) {
	n = 0L
	withCallingHandlers(
		suppressMessages(expr),
		warning = function(w) {
			if (inherits(w, cls)) { n <<- n + 1L; invokeRestart("muffleWarning") }
		}
	)
	n
}

test_that("Wald inference warns exactly once per object on a cluster design (logit, Poisson, Cox)", {
	for (spec in list(c("incidence", "InferenceIncidLogRegr"), c("count", "InferenceCountPoisson"), c("survival", "InferenceSurvivalCoxPHRegr"))) {
		cls_gen = tryCatch(get(spec[2]), error = function(e) NULL)
		skip_if(is.null(cls_gen), paste("class not found:", spec[2]))
		inf = cls_gen$new(make_cluster_des_rt(spec[1]))
		n1 = count_cluster_warnings({
			inf$compute_ci(procedure = edi_wald(se = "class_default"))
			inf$compute_pval(procedure = edi_wald(se = "class_default"))
			edi_result_strip(inf$compute_ci(alpha = 0.1, procedure = edi_wald(se = "class_default")))
		})
		expect_equal(n1, 1L, info = spec[2])
	}
})

test_that("the cluster-independence warning names the cluster-aware routes and is suppressible by class", {
	inf = InferenceIncidLogRegr$new(make_cluster_des_rt("incidence"))
	w = tryCatch(edi_result_strip(inf$compute_pval(procedure = edi_wald(se = "class_default"))), warning = function(w) w)
	expect_s3_class(w, cls)
	expect_match(conditionMessage(w), "compute_pval(procedure = edi_randomization())", fixed = TRUE)
	expect_match(conditionMessage(w), "compute_ci(procedure = edi_bootstrap())", fixed = TRUE)
	expect_match(conditionMessage(w), "unit = \"cluster\"", fixed = TRUE)
	inf2 = InferenceIncidLogRegr$new(make_cluster_des_rt("incidence"))
	expect_no_warning(suppressWarnings(inf2$compute_pval(procedure = edi_wald(se = "class_default")), classes = cls))
})

test_that("blocked-cluster jackknife advice follows the number of blocks", {
	for (blocks in c(4L, 6L)) {
		j = seq_len(12L * blocks)
		x = data.frame(school = factor(rep(seq_len(4L * blocks), each = 3L)),
			district = factor(rep(seq_len(blocks), each = 12L)), pretest = sin(j))
		des = DesignFixedBlockedCluster$new(n = length(j), response_type = "continuous",
			cluster_col = "school", strata_cols = "district")
		des$add_all_subjects_to_experiment(x)
		des$assign_w_to_all_subjects()
		des$add_all_subject_responses(cos(j / 7) + des$get_w() + x$pretest)
		inf = InferenceContinOLS$new(des, model_formula = ~ pretest)
		get_warning = function(unit) {
			msg = character()
			se = withCallingHandlers(inf$compute_se(procedure = edi_wald(se = edi_jackknife(unit = unit))),
				warning = function(w) {
					msg <<- c(msg, conditionMessage(w))
					invokeRestart("muffleWarning")
				})
			list(se = as.numeric(se), msg = paste(msg, collapse = " "))
		}
		# DECISION-v1.0.6-TODO-74 (owner 2026-12-24): deleting one cluster within its block is supported.
		for (unit in c("auto", "cluster")) expect_true(is.finite(get_warning(unit)$se), info = unit)
		res = get_warning("observation")
		expect_true(is.na(res$se))
		expect_match(res$msg, "cluster-aware")
		expect_match(res$msg, 'unit = "cluster"', fixed = TRUE)
		expect_false(grepl("observation_within_block", res$msg, fixed = TRUE))
		block = get_warning("block")
		expect_identical(is.finite(block$se), blocks == 6L)
		expect_false(grepl("model-based standard error", block$msg, fixed = TRUE))
		warning = tryCatch(inf$compute_pval(procedure = edi_asymp(test = "lik_ratio")),
			edi_cluster_independence_warning = identity)
		expect_s3_class(warning, cls)
		msg = conditionMessage(warning)
		expect_match(msg, 'unit = "cluster"', fixed = TRUE)
		expect_false(grepl('unit = "block"', msg, fixed = TRUE))
	}
})

test_that("OLS and Lin Wald inference stay silent on a cluster design", {
	for (gen in list(InferenceContinOLS, InferenceContinLin)) {
		inf = gen$new(make_cluster_des_rt("continuous"))
		expect_equal(count_cluster_warnings({
			inf$compute_ci(procedure = edi_wald(se = "class_default"))
			edi_result_strip(inf$compute_pval(procedure = edi_wald(se = "class_default")))
		}), 0L)
	}
})

test_that("a likelihood-based path warns once, including for OLS and Lin (CR2 covers Wald only)", {
	# DECISION-v1.1.0-TODO-299af (a): edi_asymp() runs on the shared fit and warns once per object; each
	# parametric-bootstrap verb call runs on an isolated work object and warns once per call (a memo hit
	# replays the call's warnings), never once per draw.
	inf = InferenceIncidLogRegr$new(make_cluster_des_rt("incidence"))
	expect_equal(count_cluster_warnings({
		inf$compute_pval(procedure = edi_asymp(test = "lik_ratio"))
		inf$compute_pval(delta = 0.1, procedure = edi_asymp(test = "lik_ratio"))
	}), 1L)
	for (gen in list(InferenceContinOLS, InferenceContinLin)) {
		inf = gen$new(make_cluster_des_rt("continuous"))
		lr_boot = function() try(suppressWarnings(inf$compute_pval(procedure = edi_param_bootstrap(statistic = "lik_ratio", B = 5),
			control = edi_control(show_progress = FALSE)), classes = "simpleWarning"), silent = TRUE)
		expect_equal(count_cluster_warnings({ lr_boot(); lr_boot() }), 2L, info = class(inf)[1])
		# Wald after the likelihood-family warning: still silent (CR2 SE)
		expect_equal(count_cluster_warnings(inf$compute_pval(procedure = edi_wald(se = "class_default"))), 0L, info = class(inf)[1])
	}
})

test_that("parametric bootstrap warns once on a cluster design", {
	inf = InferenceIncidLogRegr$new(make_cluster_des_rt("incidence"))
	skip_if_not(isTRUE(inf$.__enclos_env__$private$is_a_param_bootstrap()), "class has no param bootstrap")
	# DECISION-v1.1.0-TODO-299af (a): once per parametric-bootstrap verb call (B = 10 draws, one warning each call)
	pb = function() suppressWarnings(inf$compute_pval(procedure = edi_param_bootstrap(statistic = "estimate", B = 10),
		control = edi_control(show_progress = FALSE)), classes = "simpleWarning")
	expect_equal(count_cluster_warnings({ pb(); pb() }), 2L)
})

test_that("no warning on a non-cluster design", {
	set.seed(4)
	n = 60
	des = DesignFixedBernoulli$new(n = n, response_type = "incidence", verbose = FALSE)
	des$add_all_subjects_to_experiment(data.frame(x = rnorm(n)))
	des$assign_w_to_all_subjects()
	des$add_all_subject_responses(rbinom(n, 1, 0.4))
	inf = InferenceIncidLogRegr$new(des)
	expect_equal(count_cluster_warnings({
		inf$compute_pval(procedure = edi_wald(se = "class_default"))
		edi_result_strip(inf$compute_pval(procedure = edi_asymp(test = "lik_ratio")))
	}), 0L)
})

test_that("randomization and bootstrap routes do not trigger the warning", {
	inf = InferenceCountPoisson$new(make_cluster_des_rt("count"))
	expect_equal(count_cluster_warnings({
		inf$compute_pval(procedure = edi_randomization(r = 21), control = edi_control(show_progress = FALSE))
		inf$compute_pval(procedure = edi_bootstrap(B = 21), control = edi_control(show_progress = FALSE))
		edi_result_strip(inf$compute_ci(procedure = edi_bootstrap(B = 21), control = edi_control(show_progress = FALSE)))
	}), 0L)
})

test_that("custom-Wald classes (pooled t, Wilcox, Newcombe, Miettinen-Nurminen, G-computation) warn once on a cluster design", {
	specs = list(
		c("continuous", "InferenceAllSimpleMeanDiffPooledVar"), c("continuous", "InferenceAllSimpleWilcox"),
		c("incidence", "InferenceIncidNewcombeRiskDiff"), c("incidence", "InferenceIncidMiettinenNurminenRiskDiff"),
		c("incidence", "InferenceIncidGCompRiskDiff"), c("ordinal", "InferenceOrdinalGCompMeanDiff"),
		c("proportion", "InferencePropGCompMeanDiff")
	)
	for (spec in specs) {
		gen = tryCatch(get(spec[2]), error = function(e) NULL)
		skip_if(is.null(gen), paste("class not found:", spec[2]))
		des = make_cluster_des_rt(spec[1])
		inf = gen$new(des)
		# v1.1.0-TODO-299: procedure = "auto" is each class's 1.0.x compute_asymp_*() (its own test where the
		# registry marks it asymp_native: Newcombe, Miettinen-Nurminen; the Wald otherwise).
		# Since hc_sandwich_standard_errors_all_classes.md TODO-10 the default Wald of a class with a sandwich_fit is CR2 on
		# a cluster design, which accounts for the clusters and does not warn; the class's own Wald still does.
		proc = if (!is.na(EDI:::EDI_INFERENCE_ROBUST_SE_PROPERTIES[[spec[2]]]$sandwich_fit)) edi_wald(se = "class_default") else "auto"
		n1 = count_cluster_warnings({
			inf$compute_ci(procedure = proc)
			inf$compute_pval(procedure = proc)
			edi_result_strip(inf$compute_ci(alpha = 0.1, procedure = proc))
		})
		expect_equal(n1, 1L, info = spec[2])
	}
})
