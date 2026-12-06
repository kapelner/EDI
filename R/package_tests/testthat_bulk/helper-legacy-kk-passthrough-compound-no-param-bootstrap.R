# The retired KK compound bases survive only as migration fixtures. Both
# use KKCompound and the same bootstrap dispatcher as the live KK component.
legacy_kk_passthrough_compound_generator = function(parametric_bootstrap = TRUE) {
	classname = if (parametric_bootstrap) "InferenceKKPassThroughCompound" else
		"InferenceKKPassThroughCompoundNoParamBootstrap"
	parent = if (parametric_bootstrap) EDI:::InferenceParamBootstrap else EDI:::InferenceAsympLik
	host_public = list(
		initialize = function(des_obj, verbose = FALSE, harden = TRUE, model_formula = NULL,
				smart_cold_start_default = NULL, estimate_type = "raw") {
			checkmate::assert_choice(estimate_type, edi_estimate_type_choices(self))
			super$initialize(des_obj, verbose = verbose, harden = harden, model_formula = model_formula,
				smart_cold_start_default = smart_cold_start_default, estimate_type = estimate_type)
			private$init_kk_passthrough(des_obj)
		},
		compute_estimate_with_bootstrap_weights =
			EDI:::InferenceMixinKKPassThrough$public$compute_estimate_with_bootstrap_weights
	)
	environment(host_public$initialize) = asNamespace("EDI")
	EDI:::define_inference_class(
		classname = classname,
		inherit = parent,
		components = "KKCompound",
		public = host_public,
		overrides = list(
			public = c("initialize", "approximate_bootstrap_distribution_beta_hat_T",
				"compute_estimate_with_bootstrap_weights"),
			private = "compute_basic_match_data"
		)
	)
}

legacy_kk_passthrough_compound_no_param_bootstrap_generator = function() {
	legacy_kk_passthrough_compound_generator(parametric_bootstrap = FALSE)
}

# R6 evaluates the inherit expression later in the generator's parent_env.
# Substitute the fixture object itself so the parent need not be in EDI.
with_legacy_kk_passthrough_compound_no_param_bootstrap = function(expr) {
	expr = do.call(substitute, list(substitute(expr), list(
		LegacyKKPassThroughCompoundNoParamBootstrap = legacy_kk_passthrough_compound_no_param_bootstrap_generator()
	)))
	eval(expr, parent.frame())
}
