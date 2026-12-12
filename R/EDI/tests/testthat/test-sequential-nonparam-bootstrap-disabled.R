make_sequential_bootstrap_policy_design = function(name, response_type = "continuous") {
	set.seed(911)
	n = 24L
	X = data.frame(x = sin(seq_len(n)), stratum = rep(c("a", "b"), n / 2L))
	args = list(n = n, response_type = response_type)
	if (name %in% c("DesignSeqOneByOnePocockSimon", "DesignSeqOneByOneSPBR")) {
		args$strata_cols = "stratum"
	}
	des = do.call(getExportedValue("EDI", name)$new, args)
	for (i in seq_len(n)) {
		w = des$add_one_subject_to_experiment_and_assign(X[i, , drop = FALSE])
		y = if (response_type == "incidence") as.numeric(i %% 3L == 0L) else cos(i) + 0.3 * w
		des$add_one_subject_response(i, y)
	}
	des
}

# The verbs refuse resampling on a dependent sequential design at the capability
# gate (edi_validate_call() -> edi_unified_raise_capability()), before any 1.0.x
# method runs: an edi_unsupported_procedure_error whose reason is
# "design_restriction" ("resampling subjects does not reproduce a sequential
# design"). The 1.0.x "does not support" wording is not what the verbs say
# (v1.1.0-TODO-299 unified verb API), so match the condition, not the message.
expect_sequential_design_restriction = function(expr, info = NULL) {
	err = expect_error(expr, class = "edi_unsupported_procedure_error", info = info)
	expect_identical(err$reason, "design_restriction", info = info)
	expect_match(conditionMessage(err), "does not reproduce a sequential", fixed = TRUE, info = info)
	invisible(err)
}

test_that("dependent sequential allocation families reject nonparametric bootstrap", {
	for (name in c(
		"DesignSeqOneByOneiBCRD",
		"DesignSeqOneByOneEfron", "DesignSeqOneByOneUrn",
		"DesignSeqOneByOneAtkinson", "DesignSeqOneByOnePocockSimon",
		"DesignSeqOneByOneRandomBlockSize", "DesignSeqOneByOneSPBR",
		"DesignSeqOneByOneKK14", "DesignSeqOneByOneKK21", "DesignSeqOneByOneKK21stepwise"
	)) {
		des = make_sequential_bootstrap_policy_design(name)
		inf = InferenceContinOLS$new(des)
		inf$num_cores = 1L
		expect_false(unname(inf$supports("nonparametric_bootstrap")), info = name)
		expect_false("nonparametric_bootstrap" %in% inf$capabilities(), info = name)
		expect_true(is.finite(inf$compute_estimate()), info = name)
		for (method in EDI:::public_methods_for_capability$nonparametric_bootstrap) {
			expect_error(edi_test_removed_method(inf, sub("_private$", "", method))(), "This method is not supported", info = paste(name, method))
		}
		expect_identical(EDI:::run_all_inference_class_applicable_methods(
			"InferenceContinOLS", c("bootstrap", "m_out_of_n_bootstrap", "subsampling"), des
		), character())
		expect_identical(EDI:::run_all_inference_probe_supported_types(
			"InferenceContinOLS", des, list(), "bootstrap", "ci"
		), character())
	}
})

test_that("concrete sequential Bernoulli retains iid row bootstrap", {
	des = make_sequential_bootstrap_policy_design("DesignSeqOneByOneBernoulli")
	inf = InferenceContinOLS$new(des)
	inf$num_cores = 1L
	expect_true(unname(inf$supports("nonparametric_bootstrap")))
	expect_true("nonparametric_bootstrap" %in% inf$capabilities())
	expect_length(resampled_draws(inf$compute_se(procedure = edi_bootstrap(B = 5L), control = edi_control(show_progress = FALSE))), 5L)
	expect_true(unname(inf$supports("randomization_bootstrap")))
	expect_true(is.finite(inf$compute_pval(procedure = edi_rand_bootstrap(B = 51L), control = edi_control(show_progress = FALSE))))
	expect_true("bootstrap" %in% EDI:::run_all_inference_class_applicable_methods(
		"InferenceContinOLS", "bootstrap", des
	))
})

test_that("sequential restrictions survive aliases, lazy loading, and clones", {
	des = make_sequential_bootstrap_policy_design("DesignSeqOneByOneKK14", "incidence")
	inf = InferenceIncidKKGCompRiskRatio$new(des)
	inf$num_cores = 1L
	# The *_generic aliases are private (DECISION-v1.1.0-TODO-272f); only the public entry points are wrapped.
	expect_null(inf$compute_bootstrap_confidence_interval_generic)
	for (method in c("compute_bootstrap_confidence_interval",
		"approximate_bootstrap_distribution_beta_hat_T")) {
		expect_error(edi_test_removed_method(inf, method)(), "This method is not supported")
	}
	# Since 2026-11-14 (owner ruling: the bootstrap is unproven on KK and other
	# adaptive sequential designs) the randomization bootstrap is excluded too.
	expect_error(edi_test_removed_method(inf, "get_supported_rand_bootstrap_pval_types")(), "This method is not supported")
	expect_sequential_design_restriction(inf$compute_pval(procedure = edi_rand_bootstrap(B = 5L), control = edi_control(show_progress = FALSE)))
	for (copy in list(inf, inf$clone(deep = TRUE), inf$duplicate(make_fork_cluster = FALSE))) {
		expect_false(unname(copy$supports("nonparametric_bootstrap")))
		expect_false(unname(copy$supports("randomization_bootstrap")))
		expect_false(unname(copy$supports("randomization_bootstrap_ci")))
		expect_sequential_design_restriction(resampled_draws(copy$compute_pval(procedure = edi_rand_bootstrap())))
		# v1.1.0-TODO-299 Phase 4 review fix (2), 2026-12-07: incidence drops randomization_bootstrap_ci altogether, so
		# this incidence class's rand-bootstrap CI is refused for its response type before the design restriction.
		err = expect_error(copy$compute_ci(procedure = edi_rand_bootstrap()), class = "edi_unsupported_procedure_error")
		expect_identical(err$reason, "randomization_bootstrap_ci_incidence_not_supported")
		expect_sequential_design_restriction(resampled_draws(copy$compute_se(procedure = edi_bootstrap())))
		expect_true(bindingIsLocked("compute_bootstrap_confidence_interval_private", copy$.__enclos_env__$private))  # private since v1.1.0-TODO-299 Phase 4
	}
})

test_that("fixed-design support and class metadata are not contaminated by sequential queries", {
	set.seed(123)
	des = DesignFixedBernoulli$new(n = 24L, response_type = "continuous")
	des$add_all_subjects_to_experiment(data.frame(x = sin(1:24)))
	des$assign_w_to_all_subjects()
	des$add_all_subject_responses(cos(1:24) + des$get_w())
	seq_des = make_sequential_bootstrap_policy_design("DesignSeqOneByOneKK14")
	class_caps = EDI:::get_effective_capabilities("InferenceContinOLS")
	expect_true("nonparametric_bootstrap" %in% class_caps)
	expect_false("nonparametric_bootstrap" %in% EDI:::get_effective_capabilities("InferenceContinOLS", seq_des))
	expect_identical(EDI:::get_effective_capabilities("InferenceContinOLS", des), class_caps)
	expect_identical(EDI:::get_effective_capabilities("InferenceContinOLS"), class_caps)
	inf = InferenceContinOLS$new(des)
	inf$num_cores = 1L
	expect_true(unname(inf$supports("nonparametric_bootstrap")))
	expect_length(resampled_draws(inf$compute_se(procedure = edi_bootstrap(B = 5L), control = edi_control(show_progress = FALSE))), 5L)
	expect_true("bootstrap" %in% EDI:::run_all_inference_class_applicable_methods("InferenceContinOLS", "bootstrap", des))
})

test_that("unregistered subclasses inherit the sequential restriction", {
	ExternalSequentialDesign = R6::R6Class("ExternalSequentialDesign",
		inherit = DesignSeqOneByOneBernoulli, lock_objects = FALSE)
	des = ExternalSequentialDesign$new(n = 12L, response_type = "continuous")
	for (i in 1:12) des$add_one_subject_to_experiment_and_assign(data.frame(x = sin(i)))
	des$add_all_subject_responses(cos(1:12))
	inf = InferenceContinOLS$new(des)
	expect_false(unname(inf$supports("nonparametric_bootstrap")))
	expect_sequential_design_restriction(inf$compute_pval(procedure = edi_bootstrap()))
})
