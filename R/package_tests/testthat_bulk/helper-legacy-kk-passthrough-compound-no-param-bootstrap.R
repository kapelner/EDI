# v1.1.0-TODO-272: `InferenceKKPassThroughCompoundNoParamBootstrap` is no longer a
# package class. Nothing in the package inherited it; its only consumers were the KK
# migration golden tests, whose legacy generators used it as their `inherit =`
# parent to reproduce the frozen pre-migration ladder. This helper rebuilds it from
# the same `define_inference_class()` call the package used (deleted from
# R/EDI/R/inference_all_abstract_KK_passthrough_compound.R), so the golden tests
# still compare against that exact shape: same classname, parent
# `InferenceAsympLik`, `KKCompound` component, the shared host methods in
# `kk_passthrough_compound_host_public`, and the same overrides.
#
# This file is duplicated verbatim in R/EDI/tests/testthat and
# R/package_tests/testthat_bulk; keep the two copies identical.
legacy_kk_passthrough_compound_no_param_bootstrap_generator = function() {
	EDI:::define_inference_class(
		classname = "InferenceKKPassThroughCompoundNoParamBootstrap",
		inherit = EDI:::InferenceAsympLik,
		components = "KKCompound",
		public = EDI:::kk_passthrough_compound_host_public,
		private = list(
			is_a_kk_passthrough_compound_no_param_bootstrap = function() TRUE
		),
		overrides = list(
			public = c(
				"initialize", "approximate_bootstrap_distribution_beta_hat_T",
				"compute_estimate_with_bootstrap_weights"
			),
			private = "compute_basic_match_data"
		)
	)
}

# R6 stores `inherit =` unevaluated and evaluates it later in the generator's
# `parent_env`. The legacy generators use `parent_env = asNamespace("EDI")`, where a
# test helper is not visible, so `inherit = some_helper()` cannot work. Instead,
# write the placeholder symbol `LegacyKKPassThroughCompoundNoParamBootstrap` where
# the parent goes (at any depth, including inside a nested `inherit =` expression)
# and wrap the generator expression in this function: it replaces the symbol with
# the rebuilt generator object itself before evaluating the expression in the
# caller's frame, and R6 evaluating a generator object just returns it.
with_legacy_kk_passthrough_compound_no_param_bootstrap = function(expr) {
	expr = substitute(expr)
	expr = do.call(substitute, list(expr, list(
		LegacyKKPassThroughCompoundNoParamBootstrap = legacy_kk_passthrough_compound_no_param_bootstrap_generator()
	)))
	eval(expr, parent.frame())
}
