# v1.1.0-TODO-272: InferenceAllKKWilcoxIVWC has no private
# expand_subject_or_block_weights_to_row_weights(). That is correct only while
# nothing it carries can call it: the helper is supplied by the BayesianBootstrap
# component, and its only callers are compute_estimate_with_bootstrap_weights()
# implementations (the KKPassThrough one among them), which only the Bayesian
# bootstrap drives. The class composes neither BayesianBootstrap nor that public
# method (inference_all_KK_wilcox_ivwc.R drops it from the spliced KKPassThrough
# public list). If either comes back, the class needs the helper too.

test_that("KK Wilcoxon IVWC composes no bootstrap-weight refit path", {
	expect_false("BayesianBootstrap" %in% get_effective_components("InferenceAllKKWilcoxIVWC"))
	gen = InferenceAllKKWilcoxIVWC
	expect_false("compute_estimate_with_bootstrap_weights" %in% names(gen$public_methods))
	expect_false("expand_subject_or_block_weights_to_row_weights" %in% names(gen$private_methods))

	refs = component_body_references(get_inference_component("KKWilcoxIVWC"))
	expect_false("expand_subject_or_block_weights_to_row_weights" %in% refs$private)
	expect_false("compute_estimate_with_bootstrap_weights" %in% refs$self)
})

test_that("KK Wilcoxon IVWC instance carries no caller of the row-weight expander", {
	set.seed(1)
	n = 40
	X = data.frame(x1 = rnorm(n), x2 = rnorm(n))
	des = DesignSeqOneByOneKK14$new(n = n, response_type = "continuous", verbose = FALSE)
	for (i in seq_len(n)) {
		w = des$add_one_subject_to_experiment_and_assign(X[i, , drop = FALSE])
		des$add_one_subject_response(i, X$x1[i] + w + rnorm(1))
	}
	inf = InferenceAllKKWilcoxIVWC$new(des)
	expect_true(is.finite(inf$compute_estimate()))
	expect_null(inf$compute_estimate_with_bootstrap_weights)

	priv = inf$.__enclos_env__$private
	expect_false(is.function(priv$expand_subject_or_block_weights_to_row_weights))
	calls_expander = function(env) {
		Filter(function(nm) {
			f = get(nm, envir = env)
			is.function(f) && any(grepl("private$expand_subject_or_block_weights_to_row_weights",
				deparse(f), fixed = TRUE))
		}, ls(env, all.names = TRUE))
	}
	expect_identical(calls_expander(priv), character())
	expect_identical(calls_expander(inf), character())
})
