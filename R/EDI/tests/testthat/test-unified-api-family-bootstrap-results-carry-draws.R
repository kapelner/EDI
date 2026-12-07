# v1.1.0-TODO-299 (unified_procedure_api.md §6, §8; DECISION-v1.1.0-TODO-299m), Phase 2 family (b): a
# bootstrap / Bayesian / m-out-of-n / subsampling p-value or interval carries the draws its own
# computation used (recorded inside the old method, never recomputed), so resampled_draws() returns
# exactly those draws and the result holds no reference to the inference object (saveRDS() of a
# result stores numbers only). The p-value also carries its test statistic, and the n-out-of-n
# schemes the bootstrap bias estimate mean(theta*) - theta_hat. Needs the coordinator's verbs change
# that keeps a family's returned draws (proposed in the family (b) report); skipped until it lands.

library(testthat)

bs3_core_keeps_family_draws = function() {
	any(grepl("\"draws\" %in% names(out)", deparse(body(EDI:::edi_unified_verb_compute)), fixed = TRUE))
}

bs3_object = function(class_name = "InferenceContinOLS") {
	inf = unified_api_fixture_object(class_name)
	inf$set_seed(20261204L)
	inf
}

bs3_has_environment = function(x) {
	any(vapply(attributes(x), function(a) is.environment(a) || (is.list(a) && any(vapply(a, is.environment, logical(1)))), logical(1)))
}

test_that("resampled_draws() returns exactly the draws the procedure used, for every scheme", {
	skip_if_not(bs3_core_keeps_family_draws(), "needs the coordinator's verbs change keeping a family's returned draws")
	inf = bs3_object()
	cases = list(
		list(edi_bootstrap(type = "percentile", B = 49L), function(o) edi_test_removed_method(o, "approximate_bootstrap_distribution_beta_hat_T")(B = 49L, show_progress = FALSE)),
		list(edi_bootstrap(weights = "bayesian", type = "percentile", B = 49L), function(o) edi_test_removed_method(o, "approximate_bayesian_bootstrap_distribution_beta_hat_T")(B = 49L, show_progress = FALSE)),
		list(edi_bootstrap(m = "auto", B = 49L), function(o) edi_test_removed_method(o, "approximate_m_out_of_n_bootstrap_distribution_beta_hat_T")(B = 49L, show_progress = FALSE)),
		list(edi_subsampling(B = 49L), function(o) edi_test_removed_method(o, "approximate_subsampling_distribution_beta_hat_T")(B = 49L, show_progress = FALSE)))
	for (cs in cases) {
		ref_obj = inf$duplicate()
		ref_obj$set_seed(20261204L)
		ref = as.numeric(cs[[2]](ref_obj))
		for (verb in c("pval", "ci")) {
			res = suppressWarnings(if (verb == "pval") inf$compute_pval(procedure = cs[[1]]) else inf$compute_ci(procedure = cs[[1]]))
			expect_equal(as.numeric(resampled_draws(res)), ref, tolerance = 1e-12, label = paste(format(cs[[1]]), verb))
			expect_false(bs3_has_environment(res), label = paste(format(cs[[1]]), verb, "holds an environment"))
		}
	}
})

test_that("a result stores numbers only: saveRDS() does not serialize the inference object", {
	skip_if_not(bs3_core_keeps_family_draws(), "needs the coordinator's verbs change keeping a family's returned draws")
	inf = bs3_object()
	res = inf$compute_pval(procedure = edi_bootstrap(type = "percentile", B = 99L))
	f = tempfile(fileext = ".rds")
	on.exit(unlink(f), add = TRUE)
	saveRDS(res, f)
	g = tempfile(fileext = ".rds")
	on.exit(unlink(g), add = TRUE)
	saveRDS(inf, g)
	expect_lt(file.size(f), 10000)
	expect_lt(file.size(f), file.size(g) / 10)
	back = readRDS(f)
	expect_equal(as.numeric(resampled_draws(back)), as.numeric(resampled_draws(res)))
})

test_that("studentized results carry the replicate estimates with their standard errors", {
	skip_if_not(bs3_core_keeps_family_draws(), "needs the coordinator's verbs change keeping a family's returned draws")
	inf = bs3_object()
	for (proc in list(edi_bootstrap(type = "studentized", B = 29L), edi_bootstrap(weights = "bayesian", type = "studentized", B = 29L))) {
		res = suppressWarnings(inf$compute_ci(procedure = proc))
		d = resampled_draws(res)
		expect_true(is.numeric(d) && length(d) > 0L, label = format(proc))
		expect_length(attr(d, "se"), length(d))
	}
})

test_that("second-level types have no single set of draws, and say so", {
	skip_if_not(bs3_core_keeps_family_draws(), "needs the coordinator's verbs change keeping a family's returned draws")
	inf = bs3_object()
	res = suppressWarnings(inf$compute_ci(procedure = edi_bootstrap(type = "double-bootstrap", B = 19L)))
	err = tryCatch(resampled_draws(res), error = function(e) e)
	expect_s3_class(err, "edi_no_draws")
	expect_match(conditionMessage(err), "second-level", fixed = TRUE)
})

test_that("p-values carry their signed test statistic and the n-out-of-n schemes the bootstrap bias", {
	skip_if_not(bs3_core_keeps_family_draws(), "needs the coordinator's verbs change keeping a family's returned draws")
	inf = bs3_object()
	est = as.numeric(inf$compute_estimate())
	p = inf$compute_pval(procedure = edi_bootstrap(type = "percentile", B = 49L), delta = 0.1)
	st = test_statistic(p)
	expect_equal(st$statistic, est - 0.1, tolerance = 1e-12)
	expect_identical(st$kind, "estimate_minus_delta")
	d = resampled_draws(p)
	expect_equal(estimated_bias(p), mean(d[is.finite(d)]) - est, tolerance = 1e-12)
	# signs: positive statistic <=> estimate above delta, for every signed type
	for (proc in list(edi_bootstrap(type = "studentized", B = 29L), edi_bootstrap(weights = "bayesian", type = "wald", B = 49L),
			edi_bootstrap(m = "auto", B = 49L), edi_subsampling(B = 49L))) {
		above = test_statistic(suppressWarnings(inf$compute_pval(procedure = proc, delta = est - 1)))$statistic
		below = test_statistic(suppressWarnings(inf$compute_pval(procedure = proc, delta = est + 1)))$statistic
		expect_gt(above, 0, label = format(proc))
		expect_lt(below, 0, label = format(proc))
	}
	# m-out-of-n / subsampling: no bias (their replicates estimate a smaller-sample estimator)
	expect_null(estimated_bias(inf$compute_pval(procedure = edi_subsampling(B = 49L))))
})
