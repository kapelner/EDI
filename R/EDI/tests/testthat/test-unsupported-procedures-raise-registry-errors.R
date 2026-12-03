# Owner ruling 2026-12-03: a procedure a class never supports is declared once, in the inference registry
# (EDI_INFERENCE_EXCLUDED_CAPABILITIES, with its reason in EDI_INFERENCE_UNSUPPORTED_PROCEDURE_REASONS). Asking for
# it is a programming mistake, so it raises an error of class edi_unsupported_procedure_error, whether or not
# assertions are on. Failures that depend on the data still warn and return NA. These used to be hand-written
# stubs that warned and returned NA.

unsupported_design = function(response_type, n = 50L, seed = 3L) {
	set.seed(seed)
	d = DesignFixedBernoulli$new(n = n, response_type = response_type, verbose = FALSE)
	d$add_all_subjects_to_experiment(data.frame(x1 = rnorm(n)))
	d$assign_w_to_all_subjects()
	y = switch(response_type,
		continuous = rnorm(n),
		count = rpois(n, 2) * rbinom(n, 1, 0.8),
		survival = rexp(n))
	d$add_all_subject_responses(y)
	d
}

unsupported_instance = function(cls) {
	ns = asNamespace("EDI")
	rt = intersect(EDI:::infer_inference_response_types(cls), c("count", "survival", "continuous"))[1L]
	if (grepl("KK", cls)) {
		set.seed(3L); n = 50L
		d = DesignSeqOneByOneKK14$new(n = n, response_type = rt, verbose = FALSE)
		X = data.frame(x1 = rnorm(n))
		for (i in seq_len(n)) d$add_one_subject_to_experiment_and_assign(X[i, , drop = FALSE])
		y = rnorm(n)
		for (i in seq_len(n)) d$add_one_subject_response(i, y[i])
	} else {
		d = unsupported_design(rt)
	}
	suppressWarnings(get(cls, envir = ns)$new(d))
}

test_that("the registry's reasons and its excluded capabilities agree", {
	reasons = EDI:::EDI_INFERENCE_UNSUPPORTED_PROCEDURE_REASONS
	excluded = EDI:::EDI_INFERENCE_EXCLUDED_CAPABILITIES
	for (cls in names(reasons)) {
		for (proc in setdiff(names(reasons[[cls]]), "bca_bootstrap")) {
			expect_true(proc %in% excluded[[cls]], info = paste(cls, proc))
			expect_false(proc %in% get_effective_capabilities(cls), info = paste(cls, proc))
		}
	}
})

test_that("every public method of a declared-unsupported capability raises the classed error", {
	reasons = EDI:::EDI_INFERENCE_UNSUPPORTED_PROCEDURE_REASONS
	methods_for = EDI:::public_methods_for_capability
	for (cls in names(reasons)) {
		inf = unsupported_instance(cls)
		for (proc in setdiff(names(reasons[[cls]]), "bca_bootstrap")) {
			for (m in intersect(methods_for[[proc]], names(inf))) {
				if (!grepl("^compute_", m)) next
				err = tryCatch(suppressWarnings(inf[[m]]()), error = function(e) e)
				expect_s3_class(err, "edi_unsupported_procedure_error")
				if (inherits(err, "edi_unsupported_procedure_error")) {
					expect_identical(err$reason, reasons[[cls]][[proc]]$reason, info = paste(cls, m))
					expect_identical(err$procedure, proc, info = paste(cls, m))
				}
				# the same with assertions off
				old = options(edi.run_asserts = FALSE)
				err_off = tryCatch(suppressWarnings(inf[[m]]()), error = function(e) e)
				options(old)
				expect_s3_class(err_off, "edi_unsupported_procedure_error")
			}
		}
		if (!is.null(reasons[[cls]]$bca_bootstrap)) {
			err = tryCatch(inf$compute_bootstrap_confidence_interval(type = "bca", B = 21, show_progress = FALSE),
				error = function(e) e)
			expect_s3_class(err, "edi_unsupported_procedure_error")
		}
	}
})

test_that("a Wald-only class refuses score / LR / gradient and Bartlett calls with the classed error", {
	inf = InferenceIncidModifiedPoisson$new({
		set.seed(4); n = 60
		d = DesignFixedBernoulli$new(n = n, response_type = "incidence", verbose = FALSE)
		d$add_all_subjects_to_experiment(data.frame(x1 = rnorm(n)))
		d$assign_w_to_all_subjects()
		d$add_all_subject_responses(rbinom(n, 1, 0.4))
		d
	})
	for (m in c("compute_score_two_sided_pval", "compute_score_confidence_interval",
			"compute_lik_ratio_two_sided_pval", "compute_lik_ratio_confidence_interval",
			"compute_gradient_two_sided_pval", "compute_gradient_confidence_interval",
			"compute_lik_ratio_bartlett_exact_two_sided_pval", "compute_lik_ratio_bartlett_exact_confidence_interval",
			"compute_lik_ratio_bartlett_approx_two_sided_pval", "compute_lik_ratio_bartlett_approx_confidence_interval")) {
		expect_error(inf[[m]](), class = "edi_unsupported_procedure_error", info = m)
	}
	expect_true(is.finite(inf$compute_asymp_two_sided_pval()))
})

test_that("the gate refuses to run for a procedure the registry does not declare", {
	inf = InferenceContinOLS$new(unsupported_design("continuous"))
	expect_error(EDI:::edi_stop_unsupported_procedure(inf, "jackknife"), "registry")
})

test_that("no hand-written warn-and-NA stub is left for a static refusal", {
	candidates = c(file.path("..", "..", "R"), file.path("R", "EDI", "R"), "R")
	r_dir = candidates[dir.exists(candidates) & file.exists(file.path(candidates, "inference_class_registry.R"))]
	skip_if(!length(r_dir), "R/ source directory not reachable from the test working directory")
	hits = character()
	for (f in list.files(r_dir[[1L]], pattern = "\\.R$", full.names = TRUE)) {
		lines = readLines(f, warn = FALSE)
		k = grep("signal_unsupported_procedure\\(\"", lines)
		if (length(k)) hits = c(hits, paste0(basename(f), ":", k, ": ", trimws(lines[k])))
	}
	# The KK CLMM score statistic's refusal depends on the design's pairing setting, not on the class.
	hits = hits[!grepl("kk_clmm_score_rand_requires_fixed_pairs", hits)]
	expect(length(hits) == 0L, paste0("Static refusals must go through the registry and edi_stop_unsupported_procedure():\n",
		paste0("  ", hits, collapse = "\n")))
})

# The nonzero-delta rules (EDI_INFERENCE_NONZERO_DELTA_UNSUPPORTED) and the remaining class-level refusals go through
# the same classed error, with assertions on or off (several of these used to be skipped with assertions off).
test_that("nonzero-delta refusals come from the registry and do not depend on the assertions switch", {
	set.seed(5); n = 50
	mk = function(rt, y) {
		d = DesignFixedBernoulli$new(n = n, response_type = rt, verbose = FALSE)
		d$add_all_subjects_to_experiment(data.frame(x1 = rnorm(n)))
		d$assign_w_to_all_subjects()
		d$add_all_subject_responses(y)
		d
	}
	surv = mk("survival", rexp(n))
	cases = list(
		list(inf = InferenceSurvivalLogRank$new(surv), call = function(i) i$compute_asymp_log_rank_two_sided_pval_for_treatment_effect(delta = 0.3)),
		list(inf = InferenceSurvivalGehanWilcox$new(surv), call = function(i) i$compute_asymp_two_sided_pval(delta = 0.3)),
		list(inf = InferenceIncidLogRegr$new(mk("incidence", rbinom(n, 1, 0.5))),
			call = function(i) i$compute_rand_two_sided_pval(r = 21, delta = 0.3, show_progress = FALSE))
	)
	for (cs in cases) {
		for (asserts in c(TRUE, FALSE)) {
			old = options(edi.run_asserts = asserts)
			err = tryCatch(cs$call(cs$inf), error = function(e) e)
			options(old)
			expect_s3_class(err, "edi_unsupported_procedure_error")
			if (inherits(err, "edi_unsupported_procedure_error")) expect_match(err$reason, "_nonzero_delta_not_supported$")
		}
	}
	# delta = 0 still runs
	expect_true(is.finite(InferenceSurvivalLogRank$new(surv)$compute_asymp_log_rank_two_sided_pval_for_treatment_effect()))
})

test_that("class-level refusals of the randomization CI, exact and asymptotic inference use the classed error", {
	set.seed(6); n = 50
	d = DesignFixedBernoulli$new(n = n, response_type = "survival", verbose = FALSE)
	d$add_all_subjects_to_experiment(data.frame(x1 = rnorm(n)))
	d$assign_w_to_all_subjects()
	d$add_all_subject_responses(rexp(n))
	reasons = EDI:::EDI_INFERENCE_UNSUPPORTED_PROCEDURE_REASONS
	for (cls in c("InferenceSurvivalLogRank", "InferenceSurvivalGehanWilcox", "InferenceSurvivalKMDiff",
			"InferenceSurvivalRestrictedMeanDiff", "InferenceSurvivalStratCoxPHRegr")) {
		inf = suppressWarnings(get(cls)$new(d))
		err = tryCatch(inf$compute_rand_confidence_interval(r = 21, show_progress = FALSE), error = function(e) e)
		expect_s3_class(err, "edi_unsupported_procedure_error")
		if (inherits(err, "edi_unsupported_procedure_error")) expect_identical(err$reason, reasons[[cls]]$randomization_ci$reason, info = cls)
	}
	ols = InferenceContinOLS$new({
		dd = DesignFixedBernoulli$new(n = n, response_type = "continuous", verbose = FALSE)
		dd$add_all_subjects_to_experiment(data.frame(x1 = rnorm(n))); dd$assign_w_to_all_subjects(); dd$add_all_subject_responses(rnorm(n)); dd
	})
	expect_error(ols$compute_exact_confidence_interval(), class = "edi_unsupported_procedure_error")
	expect_error(ols$compute_exact_two_sided_pval_for_treatment_effect(), class = "edi_unsupported_procedure_error")
})
