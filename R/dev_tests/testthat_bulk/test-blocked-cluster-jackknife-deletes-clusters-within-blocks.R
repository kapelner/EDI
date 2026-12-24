library(testthat)
library(EDI)
# v1.0.7-TODO-37 (DECISION-v1.0.6-TODO-74): on DesignFixedBlockedCluster the "auto" / "cluster" jackknife deletes one cluster
# at a time with the blocks as strata. References here are written out independently of the package.

make_blocked_cluster = function(clusters_per_block, sizes = 5L, response_type = "continuous", seed = 1L) {
	set.seed(seed)
	K = sum(clusters_per_block)
	cl = rep(seq_len(K), rep_len(sizes, K))
	n = length(cl)
	block = rep(seq_along(clusters_per_block), clusters_per_block)
	X = data.frame(school = factor(cl), district = factor(block[cl]), pretest = rnorm(n))[sample(n), ]
	cl = as.integer(as.character(X$school))
	des = DesignFixedBlockedCluster$new(n = n, response_type = response_type, cluster_col = "school",
		strata_cols = "district", seed = seed)
	des$add_all_subjects_to_experiment(X)
	des$assign_w_to_all_subjects()
	eta = 0.3 * des$get_w() + 0.3 * X$pretest + rnorm(K, sd = 0.5)[cl]
	y = switch(response_type, continuous = eta + rnorm(n), incidence = rbinom(n, 1, plogis(eta)), count = rpois(n, exp(eta)))
	des$add_all_subject_responses(y)
	list(des = des, data = data.frame(X, y = y, w = des$get_w()))
}

# Wolter (2007, Sec. 4.5): replicates rescaled to reweighted ones, variance summed over strata.
stratified_reference = function(data, fit) {
	theta = fit(data)
	clusters = unique(as.character(data$school))
	jack = vapply(clusters, function(k) fit(data[data$school != k, ]), numeric(1))
	h = as.character(data$district[match(clusters, data$school)])
	N = length(jack)
	n_h = as.vector(table(h)[h])
	star = theta + n_h * (N - 1) / (N * (n_h - 1)) * (jack - theta)
	centre = ave(star, h)
	list(se = sqrt(sum((n_h - 1) / n_h * (star - centre)^2)), estimate = theta - sum((centre - theta) * (n_h - 1) / n_h),
		df = N - length(unique(h)))
}

muffle_na = function(expr) {
	msg = character()
	value = withCallingHandlers(expr, edi_procedure_na_warning = function(w) {
		msg <<- c(msg, conditionMessage(w))
		invokeRestart("muffleWarning")
	})
	list(value = value, msg = paste(msg, collapse = " "))
}

test_that("OLS: SE, p-value and interval equal a stratified delete-one-cluster jackknife done with lm()", {
	fit = function(d) unname(coef(lm(y ~ w + pretest + district, d))["w"])
	for (f in list(make_blocked_cluster(rep(4L, 4L)), make_blocked_cluster(c(3L, 4L, 6L), sizes = c(2L, 7L, 4L), seed = 5L))) {
		ref = stratified_reference(f$data, fit)
		inf = InferenceContinOLS$new(f$des, model_formula = ~ pretest + district)
		for (unit in c("auto", "cluster")) {
			expect_equal(as.numeric(inf$compute_se(procedure = edi_jackknife(unit = unit))), ref$se, tolerance = 1e-8)
			ci = as.numeric(inf$compute_ci(procedure = edi_wald(se = edi_jackknife(unit = unit))))
			expect_equal(ci, ref$estimate + c(-1, 1) * qt(0.975, ref$df) * ref$se, tolerance = 1e-8)
			p = as.numeric(inf$compute_pval(procedure = edi_wald(se = edi_jackknife(unit = unit))))
			expect_equal(p, 2 * pt(-abs(ref$estimate / ref$se), ref$df), tolerance = 1e-8)
		}
	}
})

test_that("a nonlinear class matches the same reference", {
	f = make_blocked_cluster(rep(4L, 4L), sizes = 8L, response_type = "incidence", seed = 3L)
	ref = stratified_reference(f$data, function(d) unname(coef(glm(y ~ w, binomial(), d, control = list(epsilon = 1e-14)))["w"]))
	inf = InferenceIncidLogRegr$new(f$des, model_formula = ~ 1)
	expect_equal(as.numeric(inf$compute_se(procedure = edi_jackknife())), ref$se, tolerance = 1e-5)
})

test_that("a block with one treated and one control cluster is refused, also when other blocks are larger", {
	for (per_block in list(rep(2L, 6L), c(4L, 4L, 4L, 2L))) {
		f = make_blocked_cluster(per_block)
		inf = InferenceContinOLS$new(f$des, model_formula = ~ pretest + district)
		res = muffle_na(inf$compute_se(procedure = edi_jackknife(unit = "cluster")))
		expect_true(is.na(as.numeric(res$value)))
		expect_match(res$msg, "one treated and one control cluster")
		expect_false(grepl('use unit = "cluster"', res$msg, fixed = TRUE))
	}
})

test_that("too few degrees of freedom, BCa, the default bootstrap type and the count gate are as before", {
	few = InferenceContinOLS$new(make_blocked_cluster(3L)$des, model_formula = ~ pretest)
	res = muffle_na(few$compute_se(procedure = edi_jackknife()))
	expect_true(is.na(as.numeric(res$value)))
	expect_match(res$msg, "degrees of freedom")
	inf = InferenceContinOLS$new(make_blocked_cluster(rep(4L, 4L))$des, model_formula = ~ pretest)
	for (weights in c("multinomial", "bayesian")) {
		res = muffle_na(inf$compute_ci(procedure = edi_bootstrap(B = 51, type = "bca", weights = weights)))
		expect_true(all(is.na(as.numeric(res$value))), info = weights)
		expect_match(res$msg, "percentile", info = weights)
	}
	logit = InferenceIncidLogRegr$new(make_blocked_cluster(rep(4L, 4L), response_type = "incidence")$des)
	expect_identical(EDI:::edi_bootstrap_dispatch_policy(class(logit), object = logit), "percentile")
	poisson = InferenceCountPoisson$new(make_blocked_cluster(rep(4L, 4L), response_type = "count")$des, model_formula = ~ 1)
	expect_warning(p <- poisson$compute_pval(procedure = edi_wald(se = "class_default")), class = "edi_unsupported_procedure")
	expect_true(is.na(as.numeric(p)))
	expect_true(is.finite(as.numeric(suppressWarnings(poisson$compute_se(procedure = edi_jackknife())))))
})
