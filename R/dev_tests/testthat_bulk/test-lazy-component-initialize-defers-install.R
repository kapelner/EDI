# v1.1.0-TODO-333: a class whose constructor comes from a lazy component (the stub `initialize`) runs only that
# component's real initialize() at construction; the rest of the component is installed by the first other stub
# that is called. These checks pin that construction installs nothing for the classes the constructor-cost audit
# named, that the deferred object gives the same answers as one whose component was installed eagerly, and that
# clone() / duplicate() of an object constructed this way still work.

.defer_loaded = function(obj) {
	priv = obj$.__enclos_env__$private
	unique(c(
		get0(".__loaded_lazy_components", envir = priv, inherits = FALSE, ifnotfound = character()),
		attr(priv, ".__loaded_lazy_components", exact = TRUE) %||% character()
	))
}

.defer_install_now = function(obj) {
	f = obj$initialize
	comp = attr(f, "inference_lazy_component_stub", exact = TRUE)
	g = function() NULL
	body(g) = substitute(FN(self, private, class(self)[1L], COMP),
		list(FN = EDI:::install_lazy_inference_component, COMP = comp))
	environment(g) = environment(f)
	g()
	invisible(obj)
}

.defer_design = function(response_type, matched, n = 60L) {
	set.seed(333)
	des = if (matched) {
		DesignFixedBinaryMatch$new(n = n, response_type = response_type, m = rep(seq_len(n / 2L), each = 2L), verbose = FALSE)
	} else {
		DesignFixedBernoulli$new(n = n, response_type = response_type, verbose = FALSE)
	}
	des$add_all_subjects_to_experiment(data.frame(x1 = rnorm(n), x2 = runif(n)))
	des$assign_w_to_all_subjects()
	lp = 0.4 * des$get_w() + 0.3 * des$get_X()[, 1L]
	switch(response_type,
		continuous = des$add_all_subject_responses(lp + rnorm(n)),
		incidence = des$add_all_subject_responses(rbinom(n, 1L, stats::plogis(lp))),
		ordinal = des$add_all_subject_responses(as.integer(cut(lp + rlogis(n), c(-Inf, -1, 0.4, 1.5, Inf))))
	)
	des
}

.defer_cases = list(
	list(cls = "InferenceIncidKKGCompRiskDiff", rt = "incidence", matched = TRUE),
	list(cls = "InferenceIncidKKGCompRiskRatio", rt = "incidence", matched = TRUE),
	list(cls = "InferenceIncidLogRegr", rt = "incidence", matched = FALSE),
	list(cls = "InferenceOrdinalPropOddsRegr", rt = "ordinal", matched = FALSE),
	list(cls = "InferenceContinKKRobustRegrOneLik", rt = "continuous", matched = TRUE),
	list(cls = "InferenceIncidKKCondLogitOneLik", rt = "incidence", matched = TRUE)
)

test_that("constructing a class with a lazy-component initialize installs no component", {
	set_num_cores(1)
	for (case in .defer_cases) {
		gen = get(case$cls, envir = asNamespace("EDI"))
		expect_false(is.null(attr(gen$public_methods$initialize, "inference_lazy_component_stub", exact = TRUE)),
			info = paste(case$cls, "no longer has a lazy-component initialize; this test needs another class"))
		des = .defer_design(case$rt, case$matched)
		inf = gen$new(des, model_formula = ~ ., verbose = FALSE)
		expect_identical(.defer_loaded(inf), character(), info = case$cls)
		# First real use installs the component as before.
		inf$compute_estimate()
		expect_true(length(.defer_loaded(inf)) > 0L, info = case$cls)
	}
})

test_that("deferred and eagerly installed objects give identical results, clone() and duplicate() included", {
	set_num_cores(1)
	for (case in .defer_cases) {
		gen = get(case$cls, envir = asNamespace("EDI"))
		des = .defer_design(case$rt, case$matched)
		deferred = gen$new(des, model_formula = ~ ., verbose = FALSE)
		eager = .defer_install_now(gen$new(des, model_formula = ~ ., verbose = FALSE))
		expect_identical(deferred$compute_estimate(), eager$compute_estimate(), info = case$cls)
		expect_identical(
			tryCatch(deferred$compute_pval(procedure = edi_wald()), error = conditionMessage),
			tryCatch(eager$compute_pval(procedure = edi_wald()), error = conditionMessage),
			info = case$cls)
		set.seed(7)
		b_deferred = tryCatch(deferred$compute_ci(procedure = edi_bootstrap(B = 21)), error = conditionMessage)
		set.seed(7)
		b_eager = tryCatch(eager$compute_ci(procedure = edi_bootstrap(B = 21)), error = conditionMessage)
		expect_identical(b_deferred, b_eager, info = case$cls)

		# A raw clone of a never-used object installs on its own first use, into itself only.
		fresh = gen$new(des, model_formula = ~ ., verbose = FALSE)
		cl = fresh$clone()
		expect_identical(cl$compute_estimate(), eager$compute_estimate(), info = case$cls)
		expect_identical(.defer_loaded(fresh), character(), info = paste(case$cls, "clone's install reached the original"))
		dup = fresh$duplicate()
		expect_identical(dup$compute_estimate(), eager$compute_estimate(), info = case$cls)
	}
})

test_that("a plain R6 subclass of a lazy-initialize class constructs and fits", {
	set_num_cores(1)
	UserLogit = R6::R6Class("UserLogit", inherit = InferenceIncidLogRegr)
	des = .defer_design("incidence", FALSE)
	inf = UserLogit$new(des, verbose = FALSE)
	expect_identical(.defer_loaded(inf), character())
	expect_equal(inf$compute_estimate(), InferenceIncidLogRegr$new(des, verbose = FALSE)$compute_estimate())
})
