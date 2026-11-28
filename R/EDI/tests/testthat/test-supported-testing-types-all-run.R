library(testthat)

# v1.0.7-TODO-138: a testing type that get_supported_testing_types() lists must actually run.
# The docs-scenarios run 44883784401 found types that were listed and then refused:
#   * InferenceCountKKGLMM listed lik_ratio_bartlett_approx, but its compute_asymp_*() switch had
#     no case for it ("Unsupported testing_type").
#   * InferenceIncidGCompRiskDiff / RiskRatio, their KK variants and InferencePropGCompMeanDiff
#     listed "wald" but had no set_testing_type() at all ("attempt to apply non-function").
#   * On InferenceIncidLogRegr the public compute_lik_ratio_bartlett_exact_*() ran although the
#     class has no exact Bartlett factor and came back NA with "no error message was recorded";
#     a bad set_testing_type() value listed all types instead of the class's own.
#
# This file sweeps every concrete registered class on small, cheap fixtures (a Bernoulli design,
# a KK14 matching design and a blocked design, chosen by each class's declared design
# requirements) and checks, for every listed testing type, that set_testing_type() accepts it
# and that compute_asymp_two_sided_pval() / compute_asymp_confidence_interval() either return a
# usable result or refuse informatively: an error that is not a dispatch failure, or an NA that
# comes with a warning or a recorded non-estimability reason. A dispatch failure ("Unsupported
# testing_type", "does not support testing_type", "attempt to apply non-function") and the old
# reason-less "no error message was recorded" text always fail.
#
# The Monte-Carlo Bartlett confidence interval re-simulates at every root-finding step, so for
# lik_ratio_bartlett_approx only the p-value is computed here, plus a check that the interval
# dispatch reaches the Bartlett path rather than the switch's stop().

TT_SWEEP_N = 40L
TT_SWEEP_SEED = 20261128L
TT_SWEEP_RESPONSE_TYPES = c("continuous", "incidence", "count", "proportion", "ordinal", "survival")

tt_sweep_covariates = function(n, with_block = FALSE) {
	x = data.frame(x = stats::rnorm(n), z = stats::rbinom(n, 1, 0.5))
	if (with_block) x$blk = rep(c("a", "b"), each = n %/% 2L)[seq_len(n)]
	x
}

# Noisy responses (separation-free on these seeds), with a few zeros for counts so the
# zero-inflated classes are identified.
tt_sweep_responses = function(response_type, w01, x) {
	n = length(w01)
	lp = -0.2 + 0.5 * w01 + 0.3 * x$x - 0.2 * x$z
	switch(response_type,
		continuous = list(y = 1 + lp + stats::rnorm(n), dead = NULL),
		incidence = list(y = stats::rbinom(n, 1, stats::plogis(lp)), dead = NULL),
		count = {
			y = stats::rpois(n, exp(0.7 + 0.3 * w01 + 0.2 * x$x))
			y[stats::runif(n) < 0.2] = 0L
			list(y = y, dead = NULL)
		},
		proportion = list(y = pmin(0.95, pmax(0.05, stats::plogis(lp + stats::rnorm(n, sd = 0.5)))), dead = NULL),
		ordinal = list(y = as.integer(cut(lp + stats::rlogis(n), c(-Inf, -0.8, 0, 0.8, Inf), labels = FALSE)), dead = NULL),
		survival = {
			t = stats::rexp(n, exp(-1 - 0.3 * w01 + 0.2 * x$x))
			cens = stats::rexp(n, 0.05)
			list(y = pmin(t, cens), dead = as.integer(t <= cens))
		}
	)
}

tt_sweep_design = function(arm, response_type) {
	n = TT_SWEEP_N
	EDI:::inference_migration_with_seed(TT_SWEEP_SEED, {
		if (arm == "kk") {
			x = tt_sweep_covariates(n)
			des = DesignSeqOneByOneKK14$new(n = n, response_type = response_type, verbose = FALSE)
			EDI:::inference_migration_add_subjects(des, x)
			w01 = as.integer(des$.__enclos_env__$private$w == 1L)
			r = tt_sweep_responses(response_type, w01, x)
			EDI:::add_all_subject_responses_seq(des, r$y, deads = r$dead)
			return(des)
		}
		x = tt_sweep_covariates(n, with_block = arm == "blocking")
		des = if (arm == "blocking") {
			DesignFixedBlocking$new(n = n, response_type = response_type, strata_cols = "blk",
				equal_block_sizes = TRUE, verbose = FALSE)
		} else {
			DesignFixediBCRD$new(n = n, response_type = response_type, verbose = FALSE)
		}
		des$add_all_subjects_to_experiment(x)
		des$assign_w_to_all_subjects()
		w01 = as.integer(des$get_w() == 1L)
		r = tt_sweep_responses(response_type, w01, x)
		if (is.null(r$dead)) {
			des$add_all_subject_responses(r$y)
		} else {
			# Right-censored subjects go in as y_L = time, y_R = Inf.
			ev = r$dead == 1L
			des$add_all_subject_responses(ifelse(ev, r$y, NA_real_),
				y_Ls = ifelse(ev, NA_real_, r$y), y_Rs = ifelse(ev, NA_real_, Inf))
		}
		des
	})
}

tt_sweep_arm_of = function(entry) {
	if (isTRUE(entry$requires_kk_matching_design)) return("kk")
	if (isTRUE(entry$requires_blocking_design)) return("blocking")
	"bernoulli"
}

TT_SWEEP_DISPATCH_FAILURE = "Unsupported testing_type|does not support testing_type|attempt to apply non-function|no error message was recorded"

# Runs `expr`, collecting warnings; returns list(value, error, warnings).
tt_sweep_capture = function(expr) {
	warns = character()
	val = withCallingHandlers(
		tryCatch(expr, error = function(e) structure(list(msg = conditionMessage(e)), class = "tt_sweep_error")),
		warning = function(w) {
			warns <<- c(warns, conditionMessage(w))
			invokeRestart("muffleWarning")
		}
	)
	list(value = val, warnings = warns)
}

# NULL when the outcome is acceptable, else a one-line description of the problem.
tt_sweep_judge = function(res, inf, kind) {
	val = res$value
	all_text = c(res$warnings, if (inherits(val, "tt_sweep_error")) val$msg)
	if (any(grepl(TT_SWEEP_DISPATCH_FAILURE, all_text))) {
		return(paste0("dispatch failure: ", paste(grep(TT_SWEEP_DISPATCH_FAILURE, all_text, value = TRUE)[1L])))
	}
	if (inherits(val, "tt_sweep_error")) {
		# An error that is not a dispatch failure is a refusal; it must say something.
		if (nzchar(val$msg)) return(NULL)
		return("empty error message")
	}
	len = if (kind == "ci") 2L else 1L
	if (!is.numeric(val) || length(val) != len) return(paste0("malformed result of length ", length(val)))
	if (all(is.finite(val))) return(NULL)
	# NA: must come with a reason (a warning, or a recorded non-estimability reason).
	if (length(res$warnings)) return(NULL)
	reason = tryCatch(inf$get_nonestimable_reason(), error = function(e) NULL)
	if (isTRUE(tryCatch(inf$is_nonestimable(), error = function(e) FALSE)) && length(reason) && nzchar(reason[1L])) return(NULL)
	"NA with no warning and no recorded reason"
}

tt_sweep_pval = function(inf) {
	res = tt_sweep_capture(inf$compute_asymp_two_sided_pval(0))
	# Ratio-scale estimands (risk ratio) test delta = 1, not 0.
	if (inherits(res$value, "tt_sweep_error") && grepl("delta must be strictly positive", res$value$msg)) {
		res = tt_sweep_capture(inf$compute_asymp_two_sided_pval(1))
	}
	res
}

test_that("every testing type get_supported_testing_types() lists runs or refuses informatively", {
	registry = EDI:::inference_class_registry_as_list()
	ns = asNamespace("EDI")
	problems = character()
	n_checked = 0L
	designs = list()
	for (classname in sort(names(registry))) {
		entry = registry[[classname]]
		if (isTRUE(entry$abstract)) next
		if (!exists(classname, envir = ns, inherits = FALSE)) next
		generator = get(classname, envir = ns)
		if (!R6::is.R6Class(generator)) next
		arm = tt_sweep_arm_of(entry)
		for (response_type in intersect(TT_SWEEP_RESPONSE_TYPES, entry$response_types)) {
			key = paste(arm, response_type)
			if (is.null(designs[[key]])) {
				designs[[key]] = tryCatch(tt_sweep_design(arm, response_type), error = function(e) {
					problems <<- c(problems, paste0("fixture ", key, " failed: ", conditionMessage(e)))
					NA
				})
			}
			des = designs[[key]]
			if (!is.environment(des)) next
			reason = tryCatch(EDI:::inference_class_design_compatibility_reason(classname, des), error = function(e) NA_character_)
			if (!is.na(reason)) next
			make = function() {
				inf = suppressWarnings(generator$new(des, verbose = FALSE))
				inf$num_cores = 1L
				inf
			}
			# A class the registry deems compatible with the fixture must construct on it.
			probe = tryCatch(make(), error = function(e) {
				problems <<- c(problems, paste0(classname, " (", key, "): constructor failed: ", conditionMessage(e)))
				NULL
			})
			# Classes with no asymptotic testing-type surface (exact tests) have nothing to check.
			if (is.null(probe) || !is.function(probe$get_supported_testing_types)) next
			types = probe$get_supported_testing_types()
			for (tt in types) {
				label = paste0(classname, " (", arm, "/", response_type, ") ", tt)
				inf = make()
				set_res = tt_sweep_capture(inf$set_testing_type(tt))
				if (inherits(set_res$value, "tt_sweep_error")) {
					problems = c(problems, paste0(label, ": set_testing_type() failed: ", set_res$value$msg))
					next
				}
				n_checked = n_checked + 1L
				p_problem = tt_sweep_judge(tt_sweep_pval(inf), inf, "pval")
				if (!is.null(p_problem)) problems = c(problems, paste0(label, " p-value: ", p_problem))
				if (tt == "lik_ratio_bartlett_approx") {
					# Check only that the interval dispatch reaches the Bartlett path (stubbed:
					# the real Monte-Carlo inversion is too slow for a sweep).
					priv = inf$.__enclos_env__$private
					if (exists("compute_lik_ratio_bartlett_approx_confidence_interval_impl", envir = priv, inherits = FALSE)) {
						unlockBinding("compute_lik_ratio_bartlett_approx_confidence_interval_impl", priv)
						priv$compute_lik_ratio_bartlett_approx_confidence_interval_impl = function(alpha, B = 99) c(-1, 1)
					}
					ci_res = tt_sweep_capture(inf$compute_asymp_confidence_interval(0.05))
					ci_problem = tt_sweep_judge(ci_res, inf, "ci")
					if (!is.null(ci_problem)) problems = c(problems, paste0(label, " CI: ", ci_problem))
				} else {
					ci_problem = tt_sweep_judge(tt_sweep_capture(inf$compute_asymp_confidence_interval(0.05)), inf, "ci")
					if (!is.null(ci_problem)) problems = c(problems, paste0(label, " CI: ", ci_problem))
				}
			}
		}
	}
	expect_gt(n_checked, 200L)
	expect_identical(problems, character(0), info = paste(problems, collapse = "\n"))
})

test_that("a bad testing_type lists only this class's supported types (InferenceIncidLogRegr)", {
	des = tt_sweep_design("bernoulli", "incidence")
	inf = InferenceIncidLogRegr$new(des, verbose = FALSE)
	supported = inf$get_supported_testing_types()
	expect_false("lik_ratio_bartlett_exact" %in% supported)
	err = tryCatch(inf$set_testing_type("bogus"), error = function(e) conditionMessage(e))
	expect_match(err, "InferenceIncidLogRegr", fixed = TRUE)
	expect_match(err, paste(supported, collapse = ", "), fixed = TRUE)
	expect_false(grepl("lik_ratio_bartlett_exact", err, fixed = TRUE))
	expect_error(inf$set_testing_type("lik_ratio_bartlett_exact"), "does not support testing_type")
})

test_that("unsupported exact Bartlett methods return NA with the real reason (InferenceIncidLogRegr)", {
	des = tt_sweep_design("bernoulli", "incidence")
	inf = InferenceIncidLogRegr$new(des, verbose = FALSE)
	w = NULL
	p = withCallingHandlers(inf$compute_lik_ratio_bartlett_exact_two_sided_pval(),
		warning = function(cnd) { w <<- cnd; invokeRestart("muffleWarning") })
	expect_identical(p, NA_real_)
	expect_s3_class(w, "edi_bartlett_unsupported_warning")
	expect_s3_class(w, "edi_lik_test_unavailable_warning")
	expect_match(conditionMessage(w), "no exact (closed-form) Bartlett correction factor", fixed = TRUE)
	expect_match(conditionMessage(w), "lik_ratio_bartlett_approx", fixed = TRUE)
	expect_false(grepl("no error message was recorded", conditionMessage(w), fixed = TRUE))
	ci = suppressWarnings(inf$compute_lik_ratio_bartlett_exact_confidence_interval(), classes = "edi_bartlett_unsupported_warning")
	expect_identical(ci, c(NA_real_, NA_real_))
	expect_warning(inf$compute_lik_ratio_bartlett_exact_confidence_interval(), class = "edi_bartlett_unsupported_warning")
})

test_that("InferenceCountKKGLMM runs lik_ratio_bartlett_approx through compute_asymp_*", {
	des = tt_sweep_design("kk", "count")
	inf = InferenceCountKKGLMM$new(des, verbose = FALSE)
	expect_true("lik_ratio_bartlett_approx" %in% inf$get_supported_testing_types())
	inf$set_testing_type("lik_ratio_bartlett_approx")
	p = suppressWarnings(inf$compute_asymp_two_sided_pval(0))
	expect_true(is.numeric(p) && length(p) == 1L)
	expect_true(is.na(p) || (p >= 0 && p <= 1))
})
