library(testthat)
library(EDI)

# v1.0.6-TODO-58: checkmate's assertNumeric() defaults to any.missing = TRUE,
# so alpha = NA, delta = NA, pval_epsilon = NA, tau = NA, ... used to pass the
# argument checks and come back as an NA interval or p-value. Every
# assertNumeric() on such a scalar now says any.missing = FALSE. This file
# calls the public inference entry points with an NA argument and expects an
# error instead of a returned value.
#
# v1.0.7-TODO-45 extends the check to class overrides and lazy methods
# without relying on the class's individual assertions.

na_arg_fixtures = local({
	cache = NULL
	function() {
		if (!is.null(cache)) return(cache)
		set.seed(100)
		n = 24L
		X = data.frame(x1 = rnorm(n), x2 = rnorm(n))
		ys = list(
			continuous = rnorm(n), incidence = rbinom(n, 1, 0.5), proportion = runif(n, 0.05, 0.95),
			count = c(rep(0L, 8L), rpois(n - 8L, 3)), survival = rexp(n) + 0.1, ordinal = sample(1:4, n, TRUE)
		)
		mk = function(gen, rt) {
			d = gen$new(n = n, response_type = rt, verbose = FALSE)
			d$add_all_subjects_to_experiment(X)
			d$assign_w_to_all_subjects()
			d$add_all_subject_responses(ys[[rt]])
			d
		}
		out = list()
		for (rt in names(ys)) {
			out[[paste0("bern_", rt)]] = mk(DesignFixedBernoulli, rt)
			out[[paste0("match_", rt)]] = suppressWarnings(mk(DesignFixedBinaryMatch, rt))
		}
		cache <<- out
		out
	}
})

na_arg_build = function(cn) {
	gen = get(cn, envir = asNamespace("EDI"))
	for (d in na_arg_fixtures()) {
		inf = tryCatch(suppressWarnings(suppressMessages(gen$new(d, verbose = FALSE))), error = function(e) NULL)
		if (!is.null(inf)) return(inf)
	}
	NULL
}

# Calls inf[[method]] with `arg` = NA (plus small B / r). Returns "error" with
# the message, or "returned".
na_arg_call = function(inf, method, arg, fm) {
	f = edi_test_removed_method(inf, method)
	args = stats::setNames(list(NA_real_), arg)
	if ("B" %in% fm) args$B = 11L
	if ("r" %in% fm) args$r = 11L
	if ("show_progress" %in% fm) args$show_progress = FALSE
	tryCatch({
		suppressWarnings(suppressMessages(do.call(f, args)))
		list(outcome = "returned", msg = "")
	}, error = function(e) list(outcome = "error", msg = conditionMessage(e)))
}

na_arg_inference_classes = function() {
	exps = sort(grep("^Inference", getNamespaceExports("EDI"), value = TRUE))
	exps = setdiff(exps, c("InferenceSuite", "InferenceRandCustom"))
	Filter(function(cn) inherits(get(cn, envir = asNamespace("EDI")), "R6ClassGenerator"), exps)
}

test_that("inference intervals and p-values reject missing test arguments", {
	n_checked = 0L
	skipped = character()
	for (cn in na_arg_inference_classes()) {
		inf = na_arg_build(cn)
		if (is.null(inf) && length(pk <- inference_fixture_missing_packages(cn, na_arg_fixtures()))) {
			skipped[cn] = paste(pk, collapse = ", ")
			next
		}
		expect_false(is.null(inf), info = paste(cn, "has no fixture"))
		if (is.null(inf)) next
		meths = grep("^compute_.*(confidence_interval|pval)", edi_test_procedure_method_names(inf), value = TRUE)
		for (m in meths) {
			method = edi_test_removed_method(inf, m)
			component = attr(method, "inference_lazy_component_stub", exact = TRUE)
			if (!is.null(component)) {
				d = EDI:::get_lazy_component_dispatch(component, cn)
				method = d$public[[m]] %||% d$private[[edi_test_private_name(m)]]
			}
			if (!is.function(method)) next
			for (arg in intersect(c("alpha", "delta", "pval_epsilon"), names(formals(method)))) {
				res = na_arg_call(inf, m, arg, names(formals(method)))
				context = paste0(cn, "$", m, "(", arg, " = NA)")
				expect_identical(res$outcome, "error", info = context)
				# checkmate words it "Argument '<arg>' contains missing values"; the unified verbs' argument check
				# (v1.1.0-TODO-299) words it "invalid `<arg>` = NA. May not be NA". Either names the argument.
				expect_match(res$msg, paste0("Argument '", arg, "' contains missing values|invalid `", arg, "` = NA"),
					info = context)
				n_checked = n_checked + 1L
			}
		}
	}
	expect_gt(n_checked, 1400L)
	skip_inference_fixtures_missing_packages(skipped)
})

test_that("tau, acc, delta_0 and root_tolerance reject NA", {
	fx = na_arg_fixtures()
	expect_error(InferenceContinQuantileRegr$new(fx$bern_continuous, tau = NA_real_, verbose = FALSE), "missing values")
	expect_error(InferencePropQuantileRegr$new(fx$bern_proportion, tau = NA_real_, verbose = FALSE), "missing values")
	expect_error(InferenceContinKKQuantileRegrOneLik$new(fx$match_continuous, tau = NA_real_, verbose = FALSE), "missing values")
	expect_error(InferenceContinKKQuantileRegrIVWC$new(fx$match_continuous, tau = NA_real_, verbose = FALSE), "missing values")
	expect_error(InferenceContinKKRobustRegrOneLik$new(fx$match_continuous, acc = NA_real_, verbose = FALSE), "missing values")
	expect_error(InferenceContinKKRobustRegrIVWC$new(fx$match_continuous, acc = NA_real_, verbose = FALSE), "missing values")

	# get_exact_fisher_htest() is private; its public callers are the exact methods
	fisher = InferenceIncidExactFisher$new(fx$match_incidence, verbose = FALSE)
	fisher_priv = fisher$.__enclos_env__$private
	expect_error(fisher_priv$get_exact_fisher_htest(delta_0 = NA_real_), "missing values")
	expect_error(fisher_priv$get_exact_fisher_htest(alpha = NA_real_), "missing values")

	pois = InferenceCountPoisson$new(fx$bern_count, verbose = FALSE)
	# v1.1.0-TODO-299: root_tolerance is edi_numerics(root_tolerance = ) (DECISION-v1.1.0-TODO-299k); NA is refused there.
	err = expect_error(pois$compute_ci(procedure = edi_param_bootstrap(statistic = "lik_ratio", B = 39L),
		control = edi_control(numerics = edi_numerics(root_tolerance = NA_real_))), class = "edi_invalid_argument")
	expect_identical(err$argument, "root_tolerance")
})

test_that("open unit interval guards name the invalid probability", {
	fx = na_arg_fixtures()
	for (inf in list(InferenceContinOLS$new(fx$bern_continuous),
		InferenceOrdinalPropOddsRegr$new(fx$bern_ordinal), InferenceOrdinalRidit$new(fx$bern_ordinal))) {
		# v1.1.0-TODO-299: the verb checks alpha before any class code: classed edi_invalid_argument naming the argument.
		for (alpha in c(0, 1, 1.5)) {
			err = expect_error(inf$compute_ci(alpha = alpha, procedure = edi_wald()), class = "edi_invalid_argument")
			expect_identical(err$argument, "alpha")
			expect_match(conditionMessage(err), paste0("invalid `alpha` = ", alpha), fixed = TRUE)
		}
	}
	expect_error(InferenceContinQuantileRegr$new(fx$bern_continuous, tau = 1),
		"tau must be strictly between 0 and 1 (got 1).", fixed = TRUE)
	expect_error(InferencePropQuantileRegr$new(fx$bern_proportion, tau = 1),
		"tau must be strictly between 0 and 1 (got 1).", fixed = TRUE)
	expect_error(DesignFixedBernoulli$new(response_type = "continuous", n = 24L, prob_T = 1),
		"prob_T must be strictly between 0 and 1 (got 1).", fixed = TRUE)
})
