# v1.1.0-TODO-299 (unified_procedure_api.md TODO-6): per-call estimate_type and estimand. A verb
# computes under its own estimate type and estimand as the call's estimate context
# (unified_api_family_estimate.R): the object's stored switches are never written, the
# context-dependent caches are partitioned by context, and the resampling worker hooks receive the
# call's type as an argument. The expectations of test-estimate-type-switch-drives-estimate-and-
# resampling.R carried over to the per-call form, plus: a call never changes the stored state, and
# its result equals the stored-switch (setter) path.

library(testthat)
library(EDI)

pc_design <- function(seed = 20261203L, n = 40L, response_type = "continuous"){
	set.seed(seed)
	des <- DesignSeqOneByOneBernoulli$new(n = n, response_type = response_type, verbose = FALSE)
	for (i in seq_len(n)) des$add_one_subject_to_experiment_and_assign(data.frame(x1 = rnorm(1)))
	w <- des$get_w()
	y <- switch(response_type,
		continuous = 0.5 * w + rnorm(n),
		incidence = rbinom(n, 1, plogis(-0.2 + 0.8 * w)),
		count = rpois(n, exp(0.2 + 0.4 * w))
	)
	des$add_all_subject_responses(y)
	des
}

pc_new <- function(generator, des, ...){
	inf <- generator$new(des, verbose = FALSE, ...)
	inf$set_seed(11L)
	inf$num_cores <- 1L
	inf
}

pc_priv <- function(inf) inf$.__enclos_env__$private

# The stored switches and the context: what a call must leave exactly as it found it.
pc_stored <- function(inf){
	p <- pc_priv(inf)
	list(estimate_type = p$estimate_type, estimand = p$estimand, context = p$estimate_context,
		get_estimate_type = edi_test_get_estimate_type(inf), get_estimand = edi_test_get_estimand(inf))
}

# The TODO-6 verbs diff (unified_api_verbs.R, coordinator-owned) takes estimand / estimate_type out of
# the work-object pool; until it is applied the pool still emulates them.
pc_skip_unless_verbs_threaded <- function(){
	skip_if(any(c("estimand", "estimate_type") %in% names(EDI:::EDI_UNIFIED_CONTEXT_SWITCHES)),
		"unified_api_verbs.R still pools estimand / estimate_type (TODO-6 verbs diff not applied)")
}

# A test-only type, as in test-estimate-type-switch-drives-estimate-and-resampling.R: the raw
# estimate plus 0.25 with a call counter. It neither resamples nor supplies a standard error, so the
# bootstrap and randomization paths accept it.
pc_calls <- new.env()
pc_calls$n <- 0L
PcMockShiftOLS <- R6::R6Class("PcMockShiftOLS", inherit = InferenceContinOLS, lock_objects = FALSE,
	private = list(
		# v1.1.0-TODO-299 Phase 4 item R3: a vocabulary entry names a private method
		compute_mock_shift_estimate = function(){
			pc_calls$n <- pc_calls$n + 1L
			private$compute_raw_estimate(estimate_only = TRUE) + 0.25
		},
		estimate_type_vocabulary = function() c(super$estimate_type_vocabulary(),
			list(mock_shift = list(private_method = "compute_mock_shift_estimate", se_method = NULL, returns_vector = FALSE,
				nests_resampling = FALSE, families = c("bootstrap", "randomization"))))
	)
)
# Registers the mock in the class registry (the setters read it) and in the unified class-support
# table (the verbs read it), both restored when the calling test ends.
pc_register_mock <- function(env = parent.frame()){
	reg <- EDI:::EDI_INFERENCE_CLASS_REGISTRY
	if (exists("PcMockShiftOLS", envir = reg, inherits = FALSE)) rm("PcMockShiftOLS", envir = reg)
	parent_meta <- EDI:::get_inference_class_metadata("InferenceContinOLS")
	meta <- parent_meta[setdiff(names(parent_meta), c("name", "parent", "direct_components"))]
	meta$estimate_types <- c("raw", "param_bootstrap", "jackknife_bc", "mock_shift")
	meta$exported <- FALSE
	EDI:::register_inference_class("PcMockShiftOLS", parent = "InferenceContinOLS", metadata = meta,
		direct_components = character())
	support <- EDI:::EDI_UNIFIED_CLASS_SUPPORT
	old_support <- support
	support$PcMockShiftOLS <- support$InferenceContinOLS
	support$PcMockShiftOLS$estimate_types <- c(support$InferenceContinOLS$estimate_types, "mock_shift")
	utils::assignInNamespace("EDI_UNIFIED_CLASS_SUPPORT", support, ns = "EDI")
	withr::defer({
		utils::assignInNamespace("EDI_UNIFIED_CLASS_SUPPORT", old_support, ns = "EDI")
		rm("PcMockShiftOLS", envir = reg)
		EDI:::clear_inference_effective_metadata_cache()
	}, envir = env)
}
pc_counted <- function(expr){
	n0 <- pc_calls$n
	force(expr)
	pc_calls$n - n0
}

test_that("per-call estimate_type and estimand never change the stored switches, also when the call fails", {
	des_c <- pc_design(response_type = "count")
	inf <- pc_new(InferenceCountPoisson, des_c)
	before <- pc_stored(inf)
	expect_identical(before$get_estimand, "conditional")
	inf$compute_estimate(estimand = "marginal_mean_diff")
	inf$compute_estimate(estimate_type = "jackknife_bc")
	inf$compute_ci(estimand = "marginal_ratio")
	inf$compute_pval(procedure = edi_bootstrap(B = 19, type = "percentile", seed = 4), estimand = "marginal_mean_diff")
	expect_identical(pc_stored(inf), before)
	# A refused / failing call leaves the context too.
	expect_error(inf$compute_ci(estimate_type = "jackknife_bc"), class = "edi_estimate_type_wald_unsupported")
	NoSim <- R6::R6Class("NoSimPoisson", inherit = InferenceCountPoisson, lock_objects = FALSE,
		private = list(supports_param_bootstrap_estimate = function() FALSE))
	nosim <- pc_new(NoSim, des_c)
	before_ns <- pc_stored(nosim)
	expect_error(nosim$compute_estimate(estimate_type = "param_bootstrap"))
	expect_identical(pc_stored(nosim), before_ns)

	# An object whose stored switches are not the defaults: a call naming other values computes under
	# the call's values and leaves the stored ones.
	stored <- pc_new(InferenceCountPoisson, des_c)
	edi_test_set_estimand(stored, "marginal_mean_diff")
	edi_test_set_estimate_type(stored, "jackknife_bc")
	before_s <- pc_stored(stored)
	fresh <- pc_new(InferenceCountPoisson, des_c)
	expect_equal(as.numeric(stored$compute_estimate(estimand = "conditional", estimate_type = "raw")),
		fresh$compute_estimate(), tolerance = 1e-10)
	expect_identical(pc_stored(stored), before_s)
	expect_identical(edi_test_get_estimand(stored), "marginal_mean_diff")
	expect_identical(edi_test_get_estimate_type(stored), "jackknife_bc")
})

test_that("per-call results equal the stored-switch (setter) path", {
	des_c <- pc_design(response_type = "count")
	for (es in c("marginal_mean_diff", "marginal_ratio")) {
		set_obj <- pc_new(InferenceCountPoisson, des_c)
		edi_test_set_estimand(set_obj, es)
		call_obj <- pc_new(InferenceCountPoisson, des_c)
		expect_equal(as.numeric(call_obj$compute_estimate(estimand = es)), set_obj$compute_estimate(), info = es)
		expect_equal(as.numeric(call_obj$compute_ci(estimand = es, procedure = edi_wald())),
			as.numeric(edi_test_removed_method(set_obj, "compute_wald_confidence_interval")()), info = es)
		# The bootstrap with the same seed: the old method under the setter, the verb with the call's estimand.
		set_b <- pc_new(InferenceCountPoisson, des_c)
		edi_test_set_estimand(set_b, es)
		set.seed(7); set_b$set_seed(7)
		old_ci <- edi_test_removed_method(set_b, "compute_bootstrap_confidence_interval")(B = 39, type = "percentile", show_progress = FALSE)
		call_b <- pc_new(InferenceCountPoisson, des_c)
		new_ci <- call_b$compute_ci(estimand = es, procedure = edi_bootstrap(B = 39, type = "percentile", seed = 7))
		expect_equal(as.numeric(new_ci), as.numeric(old_ci), tolerance = 1e-10, info = es)
	}
	des <- pc_design()
	set_obj <- edi_test_set_estimate_type(pc_new(InferenceContinOLS, des), "jackknife_bc")
	call_obj <- pc_new(InferenceContinOLS, des)
	expect_equal(as.numeric(call_obj$compute_estimate(estimate_type = "jackknife_bc")), set_obj$compute_estimate())
	expect_equal(as.numeric(call_obj$compute_estimate(estimate_type = "jackknife_bc")), edi_test_removed_method(call_obj, "compute_jackknife_estimate")())
})

test_that("compute_estimate(estimate_type =) follows the type; the typed value lives in its context's partition", {
	des <- pc_design()
	inf <- pc_new(InferenceContinOLS, des)
	raw <- inf$compute_estimate()
	jk <- inf$compute_estimate(estimate_type = "jackknife_bc")
	expect_equal(as.numeric(jk), edi_test_removed_method(inf, "compute_jackknife_estimate")())
	expect_false(isTRUE(all.equal(as.numeric(jk), raw)))
	expect_equal(estimated_bias(jk), raw - as.numeric(jk), tolerance = 1e-10)
	priv <- pc_priv(inf)
	# The raw slot readers use is untouched and the typed value is not in the effective (raw) slots.
	expect_identical(priv$cached_values$beta_hat_T, raw)
	expect_null(priv$cached_values$typed_estimate)
	expect_identical(inf$compute_estimate(), raw)
})

test_that("with estimate_type = \"raw\" the verbs give the old methods' bootstrap and randomization results", {
	des <- pc_design()
	old <- pc_new(InferenceContinOLS, des)
	new <- pc_new(InferenceContinOLS, des)
	set.seed(99); old$set_seed(99)
	o_ci <- edi_test_removed_method(old, "compute_bootstrap_confidence_interval")(B = 40, type = "percentile", show_progress = FALSE)
	n_ci <- new$compute_ci(estimate_type = "raw", procedure = edi_bootstrap(B = 40, type = "percentile", seed = 99))
	expect_equal(as.numeric(n_ci), as.numeric(o_ci), tolerance = 1e-12)
	old2 <- pc_new(InferenceContinOLS, des)
	set.seed(98); old2$set_seed(98)
	o_p <- edi_test_removed_method(old2, "compute_rand_two_sided_pval")(r = 49, show_progress = FALSE)
	n_p <- new$compute_pval(estimate_type = "raw", procedure = edi_randomization(r = 49, seed = 98, statistic = "estimate"))
	expect_equal(as.numeric(n_p), o_p)
})

test_that("a per-call mocked type flows into the bootstrap and randomization workers; caches do not leak", {
	pc_register_mock()
	des <- pc_design()
	inf <- pc_new(PcMockShiftOLS, des)
	before <- pc_stored(inf)
	ci_raw <- inf$compute_ci(procedure = edi_bootstrap(B = 30, type = "percentile", seed = 2))
	n <- pc_counted(ci_mock <- inf$compute_ci(procedure = edi_bootstrap(B = 30, type = "percentile", seed = 2),
		estimate_type = "mock_shift"))
	# one typed estimate per replicate (plus the observed one at most)
	expect_gte(n, 30L)
	expect_equal(as.numeric(ci_mock), as.numeric(ci_raw) + 0.25, tolerance = 1e-8)
	expect_equal(resampled_draws(ci_mock), resampled_draws(ci_raw) + 0.25, tolerance = 1e-8)
	expect_equal(as.numeric(inf$compute_estimate(estimate_type = "mock_shift")), inf$compute_estimate() + 0.25)
	# Randomization: the observed statistic and the draws are typed; a shift leaves the p-value.
	p_raw <- inf$compute_pval(procedure = edi_randomization(r = 49, seed = 5, statistic = "estimate"))
	expect_gt(pc_counted(p_mock <- inf$compute_pval(procedure = edi_randomization(r = 49, seed = 5, statistic = "estimate"),
		estimate_type = "mock_shift")), 0L)
	expect_equal(as.numeric(p_mock), as.numeric(p_raw))
	# Back to raw: the raw results, not the typed ones, and nothing typed was computed for them.
	expect_identical(pc_counted(ci_back <- inf$compute_ci(procedure = edi_bootstrap(B = 30, type = "percentile", seed = 2))), 0L)
	expect_equal(as.numeric(ci_back), as.numeric(ci_raw))
	expect_identical(pc_stored(inf), before)
	# The interval types that need replicate SEs / a jackknife of the raw estimate are refused, not raw.
	expect_error(inf$compute_ci(procedure = edi_bootstrap(B = 20, type = "bca"), estimate_type = "mock_shift"),
		class = "edi_estimate_type_procedure_unsupported")
})

test_that("the worker hook takes the call's type as an argument, not from the worker's state", {
	pc_register_mock()
	des <- pc_design()
	inf <- pc_new(PcMockShiftOLS, des)
	raw <- inf$compute_estimate()
	worker <- inf$duplicate(verbose = FALSE)
	expect_identical(edi_test_get_estimate_type(worker), "raw")
	expect_equal(EDI:::edi_worker_typed_estimate(worker, "mock_shift"), raw + 0.25)
	expect_identical(edi_test_get_estimate_type(worker), "raw")
	hook <- function(worker_state, ...) "own hook"
	expect_identical(EDI:::edi_typed_worker_hook(pc_priv(inf), hook, "raw"), hook)
	typed <- EDI:::edi_typed_worker_hook(pc_priv(inf), hook, "mock_shift")
	expect_equal(typed(list(worker = worker)), raw + 0.25)
	# The type is resolved once, when the hook is built: a later change of the object's stored type
	# does not reach a hook already built.
	edi_test_set_estimate_type(inf, "mock_shift")
	expect_identical(EDI:::edi_typed_worker_hook(pc_priv(inf), hook, "raw"), hook)
})

test_that("types that resample, Wald and the procedures that do not read the type are refused per call", {
	des <- pc_design()
	inf <- pc_new(InferenceContinOLS, des)
	for (type in c("jackknife_bc", "param_bootstrap")) {
		expect_error(inf$compute_ci(procedure = edi_bootstrap(B = 20, type = "percentile"), estimate_type = type),
			class = "edi_estimate_type_nested_resampling", info = type)
		expect_error(inf$compute_pval(procedure = edi_bootstrap(B = 20, type = "percentile"), estimate_type = type),
			class = "edi_estimate_type_nested_resampling", info = type)
		expect_error(inf$compute_pval(procedure = edi_randomization(r = 20), estimate_type = type),
			class = "edi_estimate_type_nested_resampling", info = type)
		expect_error(inf$compute_ci(estimate_type = type), class = "edi_estimate_type_wald_unsupported", info = type)
		expect_error(inf$compute_pval(estimate_type = type), class = "edi_estimate_type_wald_unsupported", info = type)
	}
	expect_error(inf$compute_se(procedure = edi_jackknife(), estimate_type = "jackknife_bc"),
		class = "edi_estimate_type_procedure_unsupported")
	expect_identical(edi_test_get_estimate_type(inf), "raw")
})

test_that("likelihood tests ignore a per-call estimate type and say so", {
	des_i <- pc_design(response_type = "incidence", n = 60L)
	lg <- pc_new(InferenceIncidLogRegr, des_i)
	for (test in c("score", "lik_ratio")) {
		a <- lg$compute_pval(procedure = edi_asymp(test = test), estimate_type = "jackknife_bc")
		b <- lg$compute_pval(procedure = edi_asymp(test = test))
		expect_identical(as.numeric(a), as.numeric(b), info = test)
		expect_identical(attr(a, "estimate_type"), "jackknife_bc (ignored by this test)", info = test)
	}
	expect_false(identical(as.numeric(lg$compute_estimate(estimate_type = "jackknife_bc")), lg$compute_estimate()))
	expect_identical(edi_test_get_estimate_type(lg), "raw")
})

test_that("likelihood-test intervals are exactly the raw ones under a per-call estimate type", {
	# Before the TODO-6 verbs diff the inverted score / LR interval under estimate_type =
	# "jackknife_bc" moved by ~4e-7 from the raw one (the search read the corrected estimate); the
	# diff runs a test that ignores the type under "raw".
	pc_skip_unless_verbs_threaded()
	des_i <- pc_design(response_type = "incidence", n = 60L)
	for (test in c("score", "lik_ratio")) {
		ci_a <- pc_new(InferenceIncidLogRegr, des_i)$compute_ci(procedure = edi_asymp(test = test), estimate_type = "jackknife_bc")
		ci_b <- pc_new(InferenceIncidLogRegr, des_i)$compute_ci(procedure = edi_asymp(test = test))
		expect_identical(as.numeric(ci_a), as.numeric(ci_b), info = test)
		expect_identical(attr(ci_a, "estimate_type"), "jackknife_bc (ignored by this test)", info = test)
	}
})

test_that("per-call estimand and estimate type need no pooled work object; the caller's caches are kept", {
	pc_skip_unless_verbs_threaded()
	des_c <- pc_design(response_type = "count")
	inf <- pc_new(InferenceCountPoisson, des_c)
	inf$compute_estimate()
	inf$compute_estimate(estimand = "marginal_mean_diff")
	inf$compute_estimate(estimate_type = "jackknife_bc")
	inf$compute_ci(estimand = "marginal_ratio")
	expect_identical(unname(inf$cache_size()["pool_objects"]), 0)
	# The conditional jackknife pieces survive a marginal call and are the conditional ones.
	j1 <- inf$compute_se(procedure = edi_jackknife())
	inf$compute_se(procedure = edi_jackknife(), estimand = "marginal_mean_diff")
	j2 <- inf$compute_se(procedure = edi_jackknife())
	expect_equal(as.numeric(j2), as.numeric(j1))
	inf$clear_cache()
	expect_null(pc_priv(inf)$estimate_context_store)
})

test_that("the cache partition: slots move per context, nothing is dropped, a stale stamp empties the store", {
	priv <- new.env()
	priv$cached_values <- list(boot_distr_cache = list(k = 1), typed_estimate = list(jackknife_bc = 2),
		jackknife_summary = list(a = 3), beta_hat_T = 0.5, rand_distr_cache = list())
	swap <- EDI:::edi_estimate_context_swap
	swap(priv, "raw|conditional", "raw|marginal_mean_diff", stamp = "s1")
	# The fit is shared; the context slots are parked.
	expect_identical(priv$cached_values$beta_hat_T, 0.5)
	expect_null(priv$cached_values$boot_distr_cache)
	expect_null(priv$cached_values$jackknife_summary)
	expect_identical(priv$cached_values$rand_distr_cache, list())
	priv$cached_values$boot_distr_cache <- list(k = "marginal")
	swap(priv, "raw|marginal_mean_diff", "raw|conditional", stamp = "s1")
	expect_identical(priv$cached_values$boot_distr_cache, list(k = 1))
	expect_identical(priv$cached_values$typed_estimate, list(jackknife_bc = 2))
	expect_identical(priv$estimate_context_store$caches[["raw|marginal_mean_diff"]]$boot_distr_cache, list(k = "marginal"))
	# A different stamp (the data or the fit settings changed): the parked partitions are dropped.
	swap(priv, "raw|conditional", "raw|marginal_mean_diff", stamp = "s2")
	expect_null(priv$cached_values$boot_distr_cache)
	expect_identical(names(priv$estimate_context_store$caches), "raw|conditional")

	# The setter wrappers use the same partition: a round trip keeps the first context's caches.
	des <- pc_design()
	inf <- pc_new(InferenceContinOLS, des)
	set.seed(2); b1 <- edi_test_removed_method(inf, "approximate_bootstrap_distribution_beta_hat_T")(B = 20, show_progress = FALSE)
	edi_test_set_estimate_type(inf, "jackknife_bc")
	expect_null(pc_priv(inf)$cached_values$boot_distr_cache)
	edi_test_set_estimate_type(inf, "raw")
	set.seed(3); b2 <- edi_test_removed_method(inf, "approximate_bootstrap_distribution_beta_hat_T")(B = 20, show_progress = FALSE)
	expect_identical(b2, b1)
})

test_that("a per-call estimand or estimate type never changes what later calls on the object return", {
	# Phase 1 review HIGH 1 (a marginal call leaked into the next conditional Wald CI on
	# InferenceCountPoisson: [-0.0308, 1.6944] instead of [-0.0403, 0.7280]), rechecked for TODO-6 by
	# the coordinator: the conditional results after a call in another context equal a clean object's,
	# with the conditional fit cached first or not. Before the isolation in the TODO-6 diff a per-call
	# jackknife_bc estimate on a fresh InferencePropZeroOneInflatedBetaRegr moved its later raw
	# estimate and Wald CI by ~2e-5.
	skip_on_cran()
	num <- function(x) {
		v <- tryCatch(suppressWarnings(x), error = function(e) NA_real_)
		if (is.list(v)) v <- unlist(Filter(is.numeric, unclass(v)))
		as.numeric(unlist(v))
	}
	measure <- function(o) {
		out <- list(
			# the class's own Wald (the default edi_wald() is HC2 since hc_sandwich_standard_errors_all_classes.md TODO-10)
			ci = num(o$compute_ci(procedure = edi_wald(se = "class_default"))),
			asymp_ci = num(edi_test_removed_method(o, "compute_asymp_confidence_interval")()),
			wald_p = num(edi_test_removed_method(o, "compute_wald_two_sided_pval")()),
			est = num(o$compute_estimate()))
		utils::capture.output(out$summary <- num(o$get_summary()))
		out
	}
	perturb <- list(
		marginal_ci = function(o) o$compute_ci(estimand = "marginal_mean_diff", procedure = edi_wald()),
		marginal_estimate = function(o) o$compute_estimate(estimand = "marginal_mean_diff"),
		jackknife_bc = function(o) o$compute_estimate(estimate_type = "jackknife_bc"))
	for (cl in c("InferenceCountPoisson", "InferenceIncidLogRegr", "InferencePropZeroOneInflatedBetaRegr")) {
		base <- suppressWarnings(unified_api_fixture_object(cl))
		if (is.null(base)) next
		clean <- function() { o <- base$duplicate(); o$clear_cache(); o }
		ref <- measure(clean())
		if (identical(cl, "InferenceCountPoisson")) expect_equal(ref$ci, c(-0.0403, 0.7280), tolerance = 1e-3)
		for (pn in names(perturb)) for (conditional_first in c(TRUE, FALSE)) {
			o <- clean()
			if (conditional_first) invisible(num(o$compute_ci(procedure = edi_wald(se = "class_default"))))
			invisible(num(perturb[[pn]](o)))
			expect_identical(measure(o), ref, info = paste(cl, pn, if (conditional_first) "conditional first" else "perturb first"))
			expect_identical(edi_test_get_estimand(o), "conditional")
			expect_identical(edi_test_get_estimate_type(o), "raw")
		}
	}
})

test_that("a per-call jackknife_bc estimate and its bias never depend on the caller's history", {
	# The isolated context starts from a fresh fit state (every cached_* fit field cleared, the raw fit
	# first), and the bias reads the same jackknife as the estimate: InferenceContinKKGLMM's bias moved
	# from 0.0181 to 0.0069 after a prior compute_estimate() (its cached_vc_params warm start), and
	# InferenceOrdinalKKGEE's by rel 1.6e-4 without the raw fit first.
	skip_on_cran()
	for (cl in c("InferenceContinKKGLMM", "InferenceOrdinalKKGEE")) {
		base <- suppressWarnings(unified_api_fixture_object(cl))
		if (is.null(base)) next
		clean <- function() { o <- base$duplicate(); o$clear_cache(); o }
		fresh <- suppressWarnings(clean()$compute_estimate(estimate_type = "jackknife_bc"))
		warm <- clean()
		invisible(suppressWarnings(warm$compute_estimate()))
		invisible(suppressWarnings(warm$compute_ci(procedure = edi_wald())))
		after <- suppressWarnings(warm$compute_estimate(estimate_type = "jackknife_bc"))
		# (Equality with the old methods on freshly constructed objects is the golden gate's job: the
		# fixture objects here already carry a fit, which the old methods, unlike the verb, reuse.)
		expect_true(is.finite(estimated_bias(fresh)), info = cl)
		expect_identical(estimated_bias(after), estimated_bias(fresh), info = cl)
		expect_identical(as.numeric(after), as.numeric(fresh), info = cl)
	}
})

test_that("a seeded call after compute_estimate() starts from a consistent fresh fit state", {
	# Phase 3 finding: a seeded verb call emptied cached_values but kept cached_mod, so
	# InferenceContinKKGLMM's get_likelihood_test_spec() found a fit and no likelihood-test context and
	# the parametric-bootstrap interval was NA ("param_bootstrap_estimate_spec_unavailable"). The
	# seeded-call isolation, the isolated estimate context, work objects and clear_cache() now reset
	# the whole fit state together (edi_reset_fit_state()).
	skip_on_cran()
	set.seed(20261118)
	n <- 60
	X <- data.frame(age = round(rnorm(n, 55, 10)), severity = round(rnorm(n), 2))
	y0 <- 0.05 * (X$age - 55) + 1.2 * X$severity + rnorm(n)
	d <- DesignSeqOneByOneKK14$new(response_type = "continuous", n = n, seed = 7041, verbose = FALSE)
	for (i in 1:n) {
		w <- d$add_one_subject_to_experiment_and_assign(X[i, , drop = FALSE])
		d$add_one_subject_response(i, y0[i] + 0.6 * w)
	}
	spec <- edi_param_bootstrap(statistic = "estimate", B = 49L)
	ctl <- edi_control(show_progress = FALSE)
	fresh <- InferenceContinKKGLMM$new(d, verbose = FALSE)
	fresh$set_seed(1)
	ci_fresh <- fresh$compute_ci(procedure = spec, control = ctl)
	warm <- InferenceContinKKGLMM$new(d, verbose = FALSE)
	warm$set_seed(1)
	invisible(warm$compute_estimate())
	ci_warm <- warm$compute_ci(procedure = spec, control = ctl)
	expect_true(all(is.finite(as.numeric(ci_warm))))
	expect_identical(as.numeric(ci_warm), as.numeric(ci_fresh))
	# clear_cache() leaves a consistent state too
	warm$clear_cache()
	expect_identical(as.numeric(warm$compute_ci(procedure = spec, control = ctl)), as.numeric(ci_fresh))
	# and the stored fit of the caller survives the seeded call
	expect_identical(warm$compute_estimate(), fresh$compute_estimate())
})
