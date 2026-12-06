# v1.1.0-TODO-5 (expanded_estimate_report.md TODO-2): the stateful estimate-type switch of
# DECISION-v1.1.0-TODO-5a (a′) with compute_estimate() following it (DECISION-v1.1.0-TODO-5b (b)).
# Pins: the constructor argument (daughter checkmate gate, root gate at first use), the
# setter/getter, cache isolation across type changes, byte-identical "raw" resampling, a
# test-only mocked type flowing into compute_estimate(), the bootstrap and the randomization
# test, and the refusals: nested resampling (DECISION-v1.1.0-TODO-5e), Wald / score / LR
# (DECISION-v1.1.0-TODO-5f) and every procedure that does not read the type yet.

library(testthat)
library(EDI)

et_design <- function(seed = 20261203L, n = 40L, response_type = "continuous"){
	set.seed(seed)
	des <- DesignSeqOneByOneBernoulli$new(n = n, response_type = response_type, verbose = FALSE)
	for (i in seq_len(n)) des$add_one_subject_to_experiment_and_assign(data.frame(x1 = rnorm(1)))
	w <- des$get_w()
	y <- switch(response_type,
		continuous = 0.5 * w + rnorm(n),
		incidence = rbinom(n, 1, plogis(-0.2 + 0.8 * w))
	)
	des$add_all_subject_responses(y)
	des
}

et_new <- function(generator, des, ...){
	inf <- generator$new(des, verbose = FALSE, ...)
	inf$set_seed(11L)
	inf$num_cores <- 1L
	inf
}

# A test-only type: the raw estimate plus 0.25, so every value it reaches is recognisable, and a
# call counter, so a path that silently used the raw statistic is caught. It does not resample
# and supplies no standard error, like the future "cox_snell". Its support is declared the only
# way a class declares it, in its registry entry (the single source of truth, owner ruling
# 2026-12-03); the class adds the type's meaning (method) to its vocabulary.
et_calls <- new.env()
et_calls$n <- 0L
MockShiftOLS <- R6::R6Class("MockShiftOLS", inherit = InferenceContinOLS, lock_objects = FALSE,
	public = list(
		compute_mock_shift_estimate = function(){
			et_calls$n <- et_calls$n + 1L
			private$compute_raw_estimate(estimate_only = TRUE) + 0.25
		}
	),
	private = list(
		estimate_type_vocabulary = function() c(super$estimate_type_vocabulary(),
			list(mock_shift = list(method = "compute_mock_shift_estimate", nests_resampling = FALSE, supplies_se = FALSE)))
	)
)
et_register_mock <- function(env = parent.frame()){
	reg <- EDI:::EDI_INFERENCE_CLASS_REGISTRY
	if (exists("MockShiftOLS", envir = reg, inherits = FALSE)) rm("MockShiftOLS", envir = reg)
	parent_meta <- EDI:::get_inference_class_metadata("InferenceContinOLS")
	meta <- parent_meta[setdiff(names(parent_meta), c("name", "parent", "direct_components"))]
	meta$estimate_types <- c("raw", "param_bootstrap", "jackknife_bc", "mock_shift")
	meta$exported <- FALSE
	EDI:::register_inference_class("MockShiftOLS", parent = "InferenceContinOLS", metadata = meta,
		direct_components = parent_meta$direct_components)
	withr::defer({
		rm("MockShiftOLS", envir = reg)
		EDI:::clear_inference_effective_metadata_cache()
	}, envir = env)
}
et_counted <- function(expr){
	n0 <- et_calls$n
	force(expr)
	et_calls$n - n0
}

test_that("the constructor argument sets the type; daughters gate it with checkmate, the root with set_estimate_type()", {
	et_register_mock()
	des <- et_design()
	inf <- et_new(InferenceContinOLS, des, estimate_type = "jackknife_bc")
	expect_identical(inf$get_estimate_type(), "jackknife_bc")
	raw <- et_new(InferenceContinOLS, des)
	expect_identical(inf$compute_estimate(), raw$compute_jackknife_estimate())
	expect_identical(et_new(InferenceContinOLS, des, estimate_type = "raw")$get_estimate_type(), "raw")
	expect_identical(et_new(MockShiftOLS, des, estimate_type = "mock_shift")$get_estimate_type(), "mock_shift")

	# Daughter checkmate gates: a type outside the class's legal set, or not a string.
	expect_error(InferenceAllSimpleAverageDiff$new(des, estimate_type = "param_bootstrap"),
		"Must be element of set \\{'raw','jackknife_bc'\\}")
	expect_error(InferenceContinOLS$new(des, estimate_type = "cox_snell"), "Must be element of set")
	expect_error(InferenceContinOLS$new(des, estimate_type = 3), "estimate_type")
	expect_true("estimate_type" %in% names(formals(InferenceContinOLS$public_methods$initialize)))
	expect_identical(formals(Inference$public_methods$initialize)$estimate_type, "raw")

	# Object-level support (not the class's) is refused when the estimate is computed, never
	# silently raw: here the parametric bootstrap cannot simulate from this object.
	NoSim <- R6::R6Class("NoSimOLS", inherit = InferenceContinOLS, lock_objects = FALSE,
		private = list(supports_param_bootstrap_estimate = function() FALSE))
	nosim <- NoSim$new(des, estimate_type = "param_bootstrap")
	expect_identical(nosim$get_estimate_type(), "param_bootstrap")
	expect_error(nosim$compute_estimate(), class = "edi_estimate_type_not_supported")
})

test_that("setter and getter; illegal values are refused by the root and change nothing", {
	et_register_mock()
	des <- et_design()
	inf <- et_new(MockShiftOLS, des)
	expect_identical(inf$get_estimate_type(), "raw")
	expect_invisible(inf$set_estimate_type("mock_shift"))
	expect_identical(inf$get_estimate_type(), "mock_shift")
	err <- expect_error(inf$set_estimate_type("cox_snell"), class = "edi_estimate_type_not_supported")
	expect_match(conditionMessage(err), "has no estimate_type = \"cox_snell\"", fixed = TRUE)
	expect_identical(err$supported, c("raw", "param_bootstrap", "jackknife_bc", "mock_shift"))
	expect_identical(inf$get_estimate_type(), "mock_shift")
	ad <- et_new(InferenceAllSimpleAverageDiff, des)
	expect_error(ad$set_estimate_type("param_bootstrap"), class = "edi_estimate_type_not_supported")
	expect_identical(ad$get_estimate_type(), "raw")
})

test_that("compute_estimate() follows the type; the typed value has its own cache slot", {
	et_register_mock()
	des <- et_design()
	inf <- et_new(MockShiftOLS, des)
	raw <- inf$compute_estimate()
	raw_only <- inf$compute_estimate(estimate_only = TRUE)
	inf$set_estimate_type("mock_shift")
	expect_equal(inf$compute_estimate(), raw + 0.25)
	expect_equal(inf$compute_estimate(estimate_only = TRUE), raw_only + 0.25)
	# The raw slot readers use is untouched.
	priv <- inf$.__enclos_env__$private
	expect_identical(priv$cached_values$beta_hat_T, raw)
	expect_equal(priv$cached_values$typed_estimate$mock_shift, raw + 0.25)
	expect_identical(priv$compute_raw_estimate(), raw)
	inf$set_estimate_type("raw")
	expect_identical(inf$compute_estimate(), raw)
	expect_null(priv$cached_values$typed_estimate)
})

test_that("with type \"raw\" bootstrap and randomization results and RNG streams are unchanged", {
	et_register_mock()
	des <- et_design()
	run <- function(inf){
		set.seed(99)
		out <- list(
			boot_ci = inf$compute_bootstrap_confidence_interval(B = 40, type = "percentile", show_progress = FALSE),
			boot_bca = suppressWarnings(inf$compute_bootstrap_confidence_interval(B = 40, type = "bca", show_progress = FALSE),
				classes = "edi_bootstrap_bca_boundary_warning"),
			boot_p = suppressWarnings(inf$compute_bootstrap_two_sided_pval(B = 40, show_progress = FALSE),
				classes = "edi_bootstrap_bca_boundary_warning"),
			boot_p_pct = inf$compute_bootstrap_two_sided_pval(B = 40, type = "percentile", show_progress = FALSE),
			rand_p = inf$compute_rand_two_sided_pval(r = 49, show_progress = FALSE),
			rand_ci = inf$compute_rand_confidence_interval(r = 49, show_progress = FALSE)
		)
		out$rng <- get(".Random.seed", envir = .GlobalEnv)
		out
	}
	base <- run(et_new(InferenceContinOLS, des))
	expect_identical(run(et_new(InferenceContinOLS, des, estimate_type = "raw")), base)
	round_trip <- et_new(MockShiftOLS, des)
	round_trip$set_estimate_type("mock_shift")
	round_trip$compute_estimate()
	round_trip$set_estimate_type("raw")
	expect_identical(run(round_trip), base)
})

test_that("the mocked type flows into the bootstrap and the randomization test, and caches do not leak", {
	et_register_mock()
	des <- et_design()
	inf <- et_new(MockShiftOLS, des)
	set.seed(2); b_raw <- inf$approximate_bootstrap_distribution_beta_hat_T(B = 30, show_progress = FALSE)
	ci_raw <- inf$compute_bootstrap_confidence_interval(B = 30, type = "percentile", show_progress = FALSE)
	r_raw <- inf$approximate_randomization_distribution_beta_hat_T(r = 30, show_progress = FALSE)
	p_raw <- inf$compute_rand_two_sided_pval(r = 49, show_progress = FALSE)
	rci_raw <- inf$compute_rand_confidence_interval(r = 49, show_progress = FALSE)

	inf$set_estimate_type("mock_shift")
	# Bootstrap: every replicate is the worker's typed estimate (one mock call per replicate);
	# the raw distribution cached above is not returned.
	n <- et_counted(b_mock <- {set.seed(2); inf$approximate_bootstrap_distribution_beta_hat_T(B = 30, show_progress = FALSE)})
	expect_identical(n, 30L)
	expect_equal(b_mock, b_raw + 0.25, tolerance = 1e-8)
	expect_equal(inf$compute_bootstrap_confidence_interval(B = 30, type = "percentile", show_progress = FALSE),
		ci_raw + 0.25, tolerance = 1e-8)
	expect_equal(inf$compute_bootstrap_confidence_interval(B = 30, type = "basic", show_progress = FALSE),
		inf$compute_bootstrap_confidence_interval(B = 30, type = "basic", show_progress = FALSE))
	expect_true(is.finite(inf$compute_bootstrap_two_sided_pval(B = 30, type = "percentile", show_progress = FALSE)))
	expect_true(is.finite(inf$compute_bootstrap_two_sided_pval(B = 30, type = "symmetric", show_progress = FALSE)))
	# The default p-value type (BCa) needs the jackknife of the raw estimate: refused, not raw.
	expect_error(inf$compute_bootstrap_two_sided_pval(B = 30, show_progress = FALSE),
		class = "edi_estimate_type_procedure_unsupported")
	# Randomization: the observed statistic and every draw are typed (a shift leaves the
	# p-value and the inverted interval where they were).
	n <- et_counted(r_mock <- inf$approximate_randomization_distribution_beta_hat_T(r = 30, show_progress = FALSE))
	expect_gte(n, 30L)
	expect_equal(r_mock, r_raw + 0.25, tolerance = 1e-8)
	expect_gt(et_counted(p_mock <- inf$compute_rand_two_sided_pval(r = 49, show_progress = FALSE)), 0L)
	expect_identical(p_mock, p_raw)
	expect_gt(et_counted(rci_mock <- inf$compute_rand_confidence_interval(r = 49, show_progress = FALSE)), 0L)
	expect_equal(unname(rci_mock), unname(rci_raw), tolerance = 0.02)

	# Back to raw: the raw results again, not the typed ones.
	inf$set_estimate_type("raw")
	expect_identical(et_counted(b_back <- {set.seed(2); inf$approximate_bootstrap_distribution_beta_hat_T(B = 30, show_progress = FALSE)}), 0L)
	expect_identical(b_back, b_raw)
	# (equal, not identical: two raw calls in a row already differ in the last bits on this path)
	expect_equal(inf$approximate_randomization_distribution_beta_hat_T(r = 30, show_progress = FALSE), r_raw, tolerance = 1e-10)
})

test_that("types that resample are refused on the bootstrap and randomization paths", {
	des <- et_design()
	for (type in c("jackknife_bc", "param_bootstrap")) {
		inf <- et_new(InferenceContinOLS, des, estimate_type = type)
		expect_error(inf$compute_bootstrap_confidence_interval(B = 20, show_progress = FALSE),
			class = "edi_estimate_type_nested_resampling")
		expect_error(inf$compute_bootstrap_two_sided_pval(B = 20, show_progress = FALSE),
			class = "edi_estimate_type_nested_resampling")
		expect_error(inf$approximate_bootstrap_distribution_beta_hat_T(B = 20, show_progress = FALSE),
			class = "edi_estimate_type_nested_resampling")
		expect_error(inf$compute_rand_two_sided_pval(r = 20, show_progress = FALSE),
			class = "edi_estimate_type_nested_resampling")
		err <- expect_error(inf$compute_rand_confidence_interval(r = 20, show_progress = FALSE),
			class = "edi_estimate_type_procedure_unsupported")
		expect_s3_class(err, "edi_estimate_type_nested_resampling")
		expect_match(conditionMessage(err), "DECISION-v1.1.0-TODO-5e", fixed = TRUE)
	}
	# The jackknife and the parametric bootstrap themselves still run (from the raw estimate).
	jk <- et_new(InferenceContinOLS, des, estimate_type = "jackknife_bc")
	expect_true(is.finite(jk$compute_jackknife_estimate()))
	expect_true(is.finite(jk$compute_jackknife_bias_estimate()))
	expect_true(is.finite(jk$compute_estimate()))
	pb <- et_new(InferenceContinOLS, des, estimate_type = "param_bootstrap")
	set.seed(3); expect_true(is.finite(pb$compute_estimate()))
})

test_that("Wald is refused under a non-raw type; score, gradient, LR and Bartlett tests are independent of it", {
	et_register_mock()
	des <- et_design()
	inf <- et_new(MockShiftOLS, des, estimate_type = "mock_shift")
	expect_error(inf$compute_asymp_confidence_interval(), class = "edi_estimate_type_wald_unsupported")
	expect_error(inf$compute_asymp_two_sided_pval(), class = "edi_estimate_type_wald_unsupported")
	expect_error(inf$compute_wald_confidence_interval(), class = "edi_estimate_type_wald_unsupported")
	inf$set_estimate_type("raw")
	expect_length(inf$compute_asymp_confidence_interval(), 2L)

	# testing_type selects and corrects the test statistic, estimate_type the point estimate:
	# every non-Wald testing_type comes from the likelihood and gives the same p-value and
	# interval whatever the estimate type, while compute_estimate() is the corrected value.
	des_i <- et_design(response_type = "incidence", n = 60L)
	raw <- et_new(InferenceIncidLogRegr, des_i)
	jk <- et_new(InferenceIncidLogRegr, des_i, estimate_type = "jackknife_bc")
	tts <- setdiff(raw$get_supported_testing_types(), "wald")
	expect_true(all(c("score", "gradient", "lik_ratio", "lik_ratio_bartlett_approx") %in% tts))
	for (tt in tts) {
		raw$set_testing_type(tt)
		jk$set_testing_type(tt)
		set.seed(5); x <- c(raw$compute_asymp_two_sided_pval(), raw$compute_asymp_confidence_interval())
		set.seed(5); y <- c(jk$compute_asymp_two_sided_pval(), jk$compute_asymp_confidence_interval())
		expect_identical(y, x, info = tt)
		expect_identical(jk$get_estimate_type(), "jackknife_bc", info = tt)
	}
	expect_false(identical(jk$compute_estimate(), raw$compute_estimate()))
	jk$set_testing_type("wald")
	expect_error(jk$compute_asymp_two_sided_pval(), class = "edi_estimate_type_wald_unsupported")
	# The parametric-bootstrap LR test is a likelihood-ratio test too.
	raw_b <- et_new(InferenceIncidLogRegr, des_i)
	set.seed(6); lr_raw <- raw_b$compute_lik_ratio_bootstrap_two_sided_pval(B = 19)
	set.seed(6); lr_jk <- jk$compute_lik_ratio_bootstrap_two_sided_pval(B = 19)
	expect_identical(lr_jk, lr_raw)
})

test_that("procedures that do not read the type yet are refused, never silently raw", {
	et_register_mock()
	des <- et_design()
	inf <- et_new(MockShiftOLS, des, estimate_type = "mock_shift")
	for (type in c("bca", "studentized")) {
		expect_error(inf$compute_bootstrap_confidence_interval(B = 20, type = type, show_progress = FALSE),
			class = "edi_estimate_type_procedure_unsupported", info = type)
	}
	expect_error(inf$compute_bootstrap_two_sided_pval(B = 20, type = "bca", show_progress = FALSE),
		class = "edi_estimate_type_procedure_unsupported")
	expect_error(inf$compute_jackknife_wald_confidence_interval(), class = "edi_estimate_type_procedure_unsupported")
	expect_error(inf$compute_jackknife_std_error(), class = "edi_estimate_type_procedure_unsupported")
	expect_error(inf$compute_m_out_of_n_bootstrap_confidence_interval(B = 20, show_progress = FALSE),
		class = "edi_estimate_type_procedure_unsupported")
	expect_error(inf$compute_rand_bootstrap_two_sided_pval(B = 20, show_progress = FALSE),
		class = "edi_estimate_type_procedure_unsupported")
	if (is.function(inf$compute_bayesian_bootstrap_confidence_interval)) {
		expect_error(inf$compute_bayesian_bootstrap_confidence_interval(B = 20, show_progress = FALSE),
			class = "edi_estimate_type_procedure_unsupported")
	}
	if (is.function(inf$compute_param_bootstrap_confidence_interval)) {
		expect_error(inf$compute_param_bootstrap_confidence_interval(B = 20),
			class = "edi_estimate_type_procedure_unsupported")
	}
})

test_that("run_all_inference rows follow the type: corrected estimate, no raw SE, refused procedures explained", {
	des <- et_design()
	raw <- et_new(InferenceContinOLS, des)
	for (m in c("wald", "bootstrap")) {
		# v1.1.0-TODO-299: the type is run_all_inference()'s per-call estimate_type, not a constructor param.
		row <- EDI:::run_all_inference_one_class("InferenceContinOLS", des, params = list(),
			alpha = 0.05, design_family = "DesignSeqOneByOneBernoulli", response_type = "continuous", method = m,
			estimate_type = "jackknife_bc")
		expect_identical(row$estimate, raw$compute_jackknife_estimate(), info = m)
		expect_true(is.na(row$se), info = m)
		expect_true(is.na(row$ci_a) && is.na(row$pval), info = m)
		expect_match(row$message, "estimate_type = \"jackknife_bc\"", fixed = TRUE, info = m)
	}
})

test_that("for every registered class the constructor gate, set_estimate_type() and get_supported_estimate_types() all read the registry", {
	vocab <- names(EDI:::Inference$private_methods$estimate_type_vocabulary())
	reg <- EDI:::inference_class_registry_as_list()
	concrete <- names(Filter(function(r) identical(r$abstract, FALSE) && isTRUE(r$exported), reg))
	expect_gt(length(concrete), 50L)
	for (nm in concrete) {
		types <- EDI:::get_inference_class_estimate_types(nm)
		gen <- get(nm, envir = asNamespace("EDI"))
		# get_supported_estimate_types() and the daughter / root choice list, read for this class.
		fake_self <- structure(list(), class = c(nm, "R6"))
		expect_identical(EDI:::edi_registered_estimate_types(class(fake_self)), types, info = nm)
		gsupp <- EDI:::Inference$public_methods$get_supported_estimate_types
		environment(gsupp) <- list2env(list(self = fake_self), parent = asNamespace("EDI"))
		expect_identical(gsupp(), types, info = nm)
		# The constructor refuses, before anything else, every vocabulary type outside the entry.
		for (bad in setdiff(c(vocab, "cox_snell"), types)) {
			expect_error(gen$new(des_obj = NULL, estimate_type = bad),
				paste0("Must be element of set \\{", paste0("'", types, "'", collapse = ","), "\\}"), info = paste(nm, bad))
		}
	}
	# set_estimate_type() takes exactly the entry on live objects.
	des <- et_design()
	for (gen in list(InferenceContinOLS, InferenceAllSimpleAverageDiff, InferenceAllSimpleWilcox)) {
		inf <- et_new(gen, des)
		types <- EDI:::get_inference_class_estimate_types(class(inf)[1L])
		expect_identical(inf$get_supported_estimate_types(), types)
		for (t in vocab) {
			if (t %in% types) expect_silent(inf$set_estimate_type(t))
			else expect_error(inf$set_estimate_type(t), class = "edi_estimate_type_not_supported")
		}
	}
})
