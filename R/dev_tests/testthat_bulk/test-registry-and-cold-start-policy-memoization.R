# v1.1.0-TODO-332: the registry and cold-start policy lookups made on every Inference $new() are
# memoized. These tests check that the memoized answers equal the uncached ones, that every way
# of changing the policy or the registries is seen at once, and that the `exported = NA` sentinel
# is stored back only once the namespace exports are known.
library(testthat)
library(EDI)

memo_probe_design = function(n = 16L, seed = 332L) {
	set.seed(seed)
	des = DesignFixedBernoulli$new(n = n, response_type = "continuous", seed = seed)
	des$add_all_subjects_to_experiment(data.frame(x = rnorm(n)))
	des$assign_w_to_all_subjects()
	des$add_all_subject_responses(0.4 * des$get_w() + rnorm(n))
	des
}

with_saved_cold_start_policy = function(code) {
	edi_env = get("edi_env", envir = asNamespace("EDI"))
	old = edi_env$cold_start_dispatch_policy_config
	on.exit(assign("cold_start_dispatch_policy_config", old, envir = edi_env), add = TRUE)
	force(code)
}

test_that("memoized cold-start policy equals the uncached rule for every registered class", {
	with_saved_cold_start_policy({
		EDI::set_cold_start_dispatch_policy(reset = TRUE)
		config = EDI:::edi_env$cold_start_dispatch_policy_config
		for (cls in ls(EDI:::EDI_INFERENCE_CLASS_REGISTRY)) {
			expected = EDI:::edi_cold_start_dispatch_policy_uncached(config, cls)
			expect_identical(EDI:::edi_cold_start_dispatch_policy(cls), expected, info = cls)
			expect_identical(EDI:::edi_cold_start_dispatch_policy(cls), expected, info = cls) # memo hit
		}
		expect_false(EDI:::edi_cold_start_dispatch_policy("InferenceIncidLogRegr"))
		expect_true(EDI:::edi_cold_start_dispatch_policy("InferenceContinOLS"))
	})
})

test_that("a cold-start policy change mid-session is seen by the memo and by new objects", {
	with_saved_cold_start_policy({
		des = memo_probe_design()
		EDI::set_cold_start_dispatch_policy(reset = TRUE)
		smart_default = function() InferenceContinOLS$new(des)$.__enclos_env__$private$smart_cold_start_default
		expect_true(EDI:::edi_cold_start_dispatch_policy("InferenceContinOLS"))
		expect_true(smart_default())

		# the exported setter
		EDI::set_cold_start_dispatch_policy(list(inference_class_overrides = c("^InferenceContinOLS$" = FALSE)))
		expect_false(EDI:::edi_cold_start_dispatch_policy("InferenceContinOLS"))
		expect_false(smart_default())

		# reset
		EDI::set_cold_start_dispatch_policy(reset = TRUE)
		expect_true(EDI:::edi_cold_start_dispatch_policy("InferenceContinOLS"))
		expect_true(smart_default())

		# a direct assignment, as the machine tuner and some tests do
		edi_env = EDI:::edi_env
		cfg = edi_env$cold_start_dispatch_policy_config
		cfg$default = FALSE
		assign("cold_start_dispatch_policy_config", cfg, envir = edi_env)
		expect_false(EDI:::edi_cold_start_dispatch_policy("InferenceContinOLS"))
		expect_false(smart_default())

		# an explicit argument still wins over the policy
		obj = InferenceContinOLS$new(des, smart_cold_start_default = TRUE)
		expect_true(obj$.__enclos_env__$private$smart_cold_start_default)
	})
})

test_that("clear_inference_effective_metadata_cache() drops the policy and design-exclusion memos", {
	with_saved_cold_start_policy({
		EDI::set_cold_start_dispatch_policy(reset = TRUE)
		invisible(EDI:::edi_cold_start_dispatch_policy("InferenceContinOLS"))
		des = memo_probe_design()
		invisible(EDI:::get_design_class_excluded_inference_capabilities(des))
		expect_false(is.null(EDI:::edi_env$cold_start_dispatch_policy_memo))
		expect_gt(length(ls(EDI:::EDI_DESIGN_EXCLUDED_INFERENCE_CAPABILITIES_CACHE)), 0L)
		EDI:::clear_inference_effective_metadata_cache()
		expect_null(EDI:::edi_env$cold_start_dispatch_policy_memo)
		expect_length(ls(EDI:::EDI_DESIGN_EXCLUDED_INFERENCE_CAPABILITIES_CACHE), 0L)
		expect_true(EDI:::edi_cold_start_dispatch_policy("InferenceContinOLS"))
	})
})

test_that("memoized design-class exclusions equal the table lookup, including the Bernoulli exception", {
	tbl = EDI:::EDI_INFERENCE_DESIGN_EXCLUDED_CAPABILITIES
	uncached = function(classes) {
		if (identical(classes[1L], "DesignSeqOneByOneBernoulli")) return(character())
		unique(as.character(unlist(tbl[intersect(classes, names(tbl))], use.names = FALSE)))
	}
	EDI:::clear_inference_effective_metadata_cache()
	probes = c(lapply(names(tbl), function(nm) structure(list(), class = c(nm, "Design"))),
		list(structure(list(), class = c("DesignSeqOneByOneBernoulli", "DesignSeqOneByOne", "Design")),
			structure(list(), class = c("DesignUserMemoProbe", "DesignFixed", "Design"))))
	for (rep in 1:2) for (p in probes) {
		expect_identical(EDI:::get_design_class_excluded_inference_capabilities(p), uncached(class(p)), info = class(p)[1L])
	}
})

test_that("`exported = NA` is resolved once and stored back, only when the exports are known", {
	reg_i = EDI:::EDI_INFERENCE_CLASS_REGISTRY
	reg_d = EDI:::EDI_DESIGN_CLASS_REGISTRY
	saved_i = get("InferenceContinOLS", envir = reg_i)
	saved_d = get("DesignFixedBernoulli", envir = reg_d)
	on.exit({ assign("InferenceContinOLS", saved_i, envir = reg_i); assign("DesignFixedBernoulli", saved_d, envir = reg_d) }, add = TRUE)
	exports = getNamespaceExports("EDI")
	expect_true(all(c("InferenceContinOLS", "DesignFixedBernoulli") %in% exports))

	put_na = function() {
		r = saved_i; r$exported = NA; assign("InferenceContinOLS", r, envir = reg_i)
		r = saved_d; r$exported = NA; assign("DesignFixedBernoulli", r, envir = reg_d)
	}

	# exports not known yet (as during sourcing or .onLoad()): answered, but not stored
	put_na()
	local_mocked_bindings(edi_registry_live_exports = function() NULL, .package = "EDI")
	expect_false(EDI:::get_inference_class_metadata("InferenceContinOLS")$exported)
	expect_false(EDI:::get_design_class_metadata("DesignFixedBernoulli")$exported)
	expect_true(is.na(get("InferenceContinOLS", envir = reg_i)$exported))
	expect_true(is.na(get("DesignFixedBernoulli", envir = reg_d)$exported))
	expect_false(EDI:::inference_class_registry_as_list()[["InferenceContinOLS"]]$exported)
	expect_true(is.na(get("InferenceContinOLS", envir = reg_i)$exported))
	local_mocked_bindings(edi_registry_live_exports = function() {
		x = getNamespaceExports("EDI"); if (length(x)) x else NULL
	}, .package = "EDI")

	# exports known: resolved and stored, so the next read does not look them up
	expect_true(EDI:::get_inference_class_metadata("InferenceContinOLS")$exported)
	expect_true(EDI:::get_design_class_metadata("DesignFixedBernoulli")$exported)
	expect_identical(get("InferenceContinOLS", envir = reg_i)$exported, TRUE)
	expect_identical(get("DesignFixedBernoulli", envir = reg_d)$exported, TRUE)
	local_mocked_bindings(edi_registry_live_exports = function() stop("exports looked up again"), .package = "EDI")
	expect_true(EDI:::get_inference_class_metadata("InferenceContinOLS")$exported)
	expect_true(EDI:::get_design_class_metadata("DesignFixedBernoulli")$exported)

	# the list readers store back too
	local_mocked_bindings(edi_registry_live_exports = function() {
		x = getNamespaceExports("EDI"); if (length(x)) x else NULL
	}, .package = "EDI")
	put_na()
	expect_true(EDI:::inference_class_registry_as_list()[["InferenceContinOLS"]]$exported)
	expect_true(EDI:::design_class_registry_as_list()[["DesignFixedBernoulli"]]$exported)
	expect_identical(get("InferenceContinOLS", envir = reg_i)$exported, TRUE)
	expect_identical(get("DesignFixedBernoulli", envir = reg_d)$exported, TRUE)

	# an explicitly registered value is never overwritten
	r = saved_i; r$exported = FALSE; assign("InferenceContinOLS", r, envir = reg_i)
	expect_false(EDI:::get_inference_class_metadata("InferenceContinOLS")$exported)
})

test_that("a user class registered mid-session is gated at construction straight away", {
	des = memo_probe_design()
	UserMemoProbe = R6::R6Class("InferenceContinOLSUserMemoProbe", inherit = InferenceContinOLS)
	name = "InferenceContinOLSUserMemoProbe"
	reg = EDI:::EDI_INFERENCE_CLASS_REGISTRY
	on.exit(if (exists(name, envir = reg, inherits = FALSE)) {
		rm(list = name, envir = reg); EDI:::clear_inference_effective_metadata_cache()
	}, add = TRUE)

	# unregistered: not gated
	expect_s3_class(UserMemoProbe$new(des), "InferenceContinOLSUserMemoProbe")
	# registered for incidence only: refused on a continuous design at once
	meta = EDI:::get_inference_class_metadata("InferenceContinOLS")
	meta$name = NULL; meta$exported = FALSE; meta$response_types = "incidence"
	EDI:::register_inference_class(name, parent = "InferenceContinOLS", metadata = meta)
	err = tryCatch(UserMemoProbe$new(des), error = function(e) e)
	expect_s3_class(err, "edi_inference_design_incompatible")
	expect_identical(err$reason, "response_type_not_supported")
	# re-registered for continuous: accepted again
	rm(list = name, envir = reg)
	meta$response_types = "continuous"
	EDI:::register_inference_class(name, parent = "InferenceContinOLS", metadata = meta)
	expect_s3_class(UserMemoProbe$new(des), "InferenceContinOLSUserMemoProbe")

	# the cold-start policy is looked up by the user class's own name
	with_saved_cold_start_policy({
		EDI::set_cold_start_dispatch_policy(reset = TRUE)
		expect_true(UserMemoProbe$new(des)$.__enclos_env__$private$smart_cold_start_default)
		EDI::set_cold_start_dispatch_policy(list(inference_class_overrides = c("^InferenceContinOLSUserMemoProbe$" = FALSE)))
		expect_false(UserMemoProbe$new(des)$.__enclos_env__$private$smart_cold_start_default)
		expect_true(InferenceContinOLS$new(des)$.__enclos_env__$private$smart_cold_start_default)
	})
})

test_that("design registry fields read by per-object design methods match the registry", {
	des = memo_probe_design()
	meta = EDI:::get_design_class_metadata("DesignFixedBernoulli")
	expect_identical(des$randomization_family(), meta$randomization_family)
	expect_identical(EDI:::design_class_metadata_field("DesignNotRegisteredMemoProbe", "abstract", FALSE), FALSE)
	expect_identical(EDI:::design_class_metadata_field("DesignNotRegisteredMemoProbe", "randomization_family", NA_character_), NA_character_)
	expect_identical(EDI:::design_class_metadata_field("DesignFixedBernoulli", "abstract", TRUE), meta$abstract)
})
