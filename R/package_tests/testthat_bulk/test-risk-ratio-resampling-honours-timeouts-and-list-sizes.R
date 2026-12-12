# v1.0.6-TODO-141: three leftovers from v1.0.6-TODO-139.
# (1) The g-computation risk-ratio log-scale subsampling / m-out-of-n pivot
#     (compute_rr_resampling_pivot(), plain and KK) read the original estimate with
#     error = function(e) NA_real_, so a timeout became an NA result. It now uses
#     resampling_error_to_na, which re-throws control conditions.
# (2) The RR classes rejected a list-valued b / m ("b selection must be resolved before
#     drawing."). The size now goes through the same minimum-volatility selector as the
#     generic paths (select_resampling_size_from_spec()).
# (3) select_optimal_resample_size() turned any evaluator error, timeouts included, into a
#     non-estimable candidate. Control conditions now abort the selection.

rr_plain_des = function(seed = 5L, n = 80L){
	set.seed(seed)
	X = data.frame(x = rnorm(n))
	des = DesignFixediBCRD$new(n = n, response_type = "incidence", verbose = FALSE)
	des$add_all_subjects_to_experiment(X)
	des$assign_w_to_all_subjects()
	w = des$get_w()
	des$add_all_subject_responses(rbinom(n, 1, plogis(-0.3 + 0.8 * w + 0.5 * X$x)))
	des
}

rr_kk_des = function(n_pairs = 40L, seed = 6L){
	set.seed(seed)
	n = 2L * n_pairs
	x = rnorm(n)
	des = DesignFixedBinaryMatch$new(n = n, response_type = "incidence", m = rep(seq_len(n_pairs), each = 2L),
		verbose = FALSE)
	des$add_all_subjects_to_experiment(data.frame(x = x))
	w = rep(c(0, 1), n_pairs)
	des$overwrite_all_subject_assignments(w)
	des$add_all_subject_responses(rbinom(n, 1, plogis(-0.5 + 1.0 * w + 0.4 * x)))
	des
}

rr_new = function(kind, harden = TRUE){
	inf = if (kind == "plain") {
		InferenceIncidGCompRiskRatio$new(rr_plain_des(), verbose = FALSE)
	} else {
		InferenceIncidKKGCompRiskRatio$new(rr_kk_des(), verbose = FALSE)
	}
	inf$.__enclos_env__$private$harden = harden
	inf$num_cores = 1L
	inf
}

rr_stub_public = function(inf, name, fn){
	unlockBinding(name, inf)
	inf[[name]] = fn
	invisible(inf)
}

rr_fake_timeout = function() structure(
	class = c("TimeoutException", "error", "condition"),
	list(message = "fake timeout", call = NULL)
)

# v1.1.0-TODO-299: the four log-scale resampling paths through the verbs (m = "auto" is the 1.0.x m-out-of-n default).
rr_ctl = edi_control(show_progress = FALSE)
rr_calls = list(
	sub_ci = function(inf) inf$compute_ci(procedure = edi_subsampling(B = 20), control = rr_ctl),
	sub_pv = function(inf) inf$compute_pval(procedure = edi_subsampling(B = 20), control = rr_ctl),
	mn_ci = function(inf) inf$compute_ci(procedure = edi_bootstrap(m = "auto", B = 20), control = rr_ctl),
	mn_pv = function(inf) inf$compute_pval(procedure = edi_bootstrap(m = "auto", B = 20), control = rr_ctl)
)

test_that("a control condition raised by the original RR estimate is re-thrown on every log-scale resampling path", {
	for (kind in c("plain", "kk")) {
		for (cond in list(rr_fake_timeout(), simpleError("Estimate reached elapsed time limit"))) {
			for (nm in names(rr_calls)) {
				inf = rr_stub_public(rr_new(kind), "compute_estimate", function(...) stop(cond))
				expect_error(edi_test_removed_method(rr_calls, nm)(inf), conditionMessage(cond), fixed = TRUE, info = paste(kind, nm))
			}
		}
	}
})

test_that("an ordinary RR estimate error still gives NA with the original-estimate reason", {
	for (kind in c("plain", "kk")) {
		for (nm in names(rr_calls)) {
			inf = rr_stub_public(rr_new(kind), "compute_estimate", function(...) stop("ordinary failure"))
			out = suppressWarnings(edi_test_removed_method(rr_calls, nm)(inf))
			expect_true(all(is.na(out)), info = paste(kind, nm))
			# the verbs run on a work object: the reason travels on the result
			expect_identical(attr(out, "nonestimable_reason"),
				"resampling_original_estimate_unavailable", info = paste(kind, nm))
		}
	}
})

test_that("a failed RR size selection gives NA with the family's selection reason, hardened or not", {
	for (kind in c("plain", "kk")) {
		for (harden in c(TRUE, FALSE)) {
			for (family in c("subsampling", "m_out_of_n")) {
				sub = family == "subsampling"
				reason = if (sub) "subsampling_b_selection_failed" else "m_out_of_n_m_selection_failed"
				select_fun = if (sub) "select_optimal_b_subsampling" else "select_optimal_m_out_of_n_bootstrap"
				size_arg = if (sub) "b" else "m"
				fail_selector = function(...) stats::setNames(list(NA_integer_), paste0(size_arg, "_optimal"))
				info = paste(kind, harden, family)
				for (target in c("ci", "pval")) {
					inf = rr_stub_public(rr_new(kind, harden = harden), select_fun, fail_selector)
					fun = if (target == "ci") {
						if (sub) edi_test_removed_method(inf, "compute_subsampling_confidence_interval") else edi_test_removed_method(inf, "compute_m_out_of_n_bootstrap_confidence_interval")
					} else {
						if (sub) edi_test_removed_method(inf, "compute_subsampling_two_sided_pval") else edi_test_removed_method(inf, "compute_m_out_of_n_bootstrap_two_sided_pval")
					}
					args = list(B = 20, show_progress = FALSE)
					args[[size_arg]] = list(B = 20)
					out = suppressWarnings(do.call(fun, args))
					expect_true(all(is.na(out)), info = paste(info, target))
					failures = unlist(inf$.__enclos_env__$private$cached_values$procedure_failure_reason)
					expect_true(reason %in% failures, info = paste(info, target))
				}
			}
		}
	}
})

test_that("select_optimal_resample_size() re-throws control conditions but keeps ordinary evaluator errors per candidate", {
	inf = rr_new("plain")
	priv = inf$.__enclos_env__$private
	for (cond in list(rr_fake_timeout(), simpleError("Estimate reached elapsed time limit"))) {
		expect_error(priv$select_optimal_resample_size(size_grid = c(10L, 12L, 14L), evaluator = function(size) stop(cond)),
			conditionMessage(cond), fixed = TRUE)
	}
	res = priv$select_optimal_resample_size(size_grid = c(10L, 12L, 14L), evaluator = function(size) stop("ordinary failure"))
	expect_identical(res$status, "nonestimable")
	expect_true(all(res$grid_table$status == "error"))
	expect_true(all(res$grid_table$dominant_failure_reason == "ordinary failure"))
	# End to end: a timeout inside compute_estimate aborts the public selectors.
	for (select_fun in c("select_optimal_b_subsampling", "select_optimal_m_out_of_n_bootstrap")) {
		inf2 = rr_stub_public(rr_new("plain"), "compute_estimate", function(...) stop(rr_fake_timeout()))
		expect_error(edi_test_removed_method(inf2, select_fun)(B = 20, show_progress = FALSE), "fake timeout", fixed = TRUE, info = select_fun)
	}
})
