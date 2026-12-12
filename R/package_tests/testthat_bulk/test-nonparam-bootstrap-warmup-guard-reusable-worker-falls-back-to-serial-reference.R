# Untested-code audit, 2026-12-02: covers R/EDI/R/inference_all_abstract_non_param_boot.R:678-682
# (approximate_bootstrap_distribution_beta_hat_T; region unt-a41ea5821d23).
# Reference: A plain-R treated-minus-control mean difference on each recorded bootstrap row set
# (closed form). Also the documented warm-up fallback to one core, and equality with the num_cores =
# 1 result (contract section 4.3).
# Verified on commit 5cf7c37ab791 under pkgload::load_all(compile = FALSE): passed; executed 5 of 5
# target lines (6.5 s).

library(testthat)
library(EDI)

test_that("bootstrap warm-up at num_cores = 2 times the reusable worker, falls back to one core and returns the per-draw mean differences", {
		# Gate crossed: the object's num_cores override is 2 (> 1), so the warm-up guard at
		# non_param_boot.R:676 runs, and use_reusable_bootstrap_worker() is TRUE, so the
		# reusable-worker warm-up closure (:678-682) is the one timed. B = 4 and no fork
		# cluster: the guard keeps 2 cores only if one replicate takes over 0.3 * 2 / 4 =
		# 0.15 s. A 20-row mean difference takes well under 1 ms, so the guard falls back
		# to 1 core (margin of more than 100x).
		CustomBoot = getFromNamespace("InferenceCustomBoot", "EDI")
		ReusableMeanDiffBoot = R6::R6Class(
			"AuditReusableWarmupMeanDiffBoot",
			inherit = CustomBoot,
			lock_objects = FALSE,
			public = list(
				fit = function(estimate_only = FALSE) {
					dat = self$get_analysis_data()
					list(estimate = mean(dat$y[dat$w == 1]) - mean(dat$y[dat$w == 0]))
				}
			),
			private = list(
				audit_rec = NULL,
				supports_reusable_bootstrap_worker = function() TRUE,
				create_bootstrap_worker_state = function() {
					if (!is.null(private$audit_rec)) private$audit_rec$creates = private$audit_rec$creates + 1L
					list(worker = new.env(parent = emptyenv()))
				},
				load_bootstrap_sample_into_worker = function(worker_state, indices) {
					i = if (is.list(indices)) indices$i_b else indices
					assign("i", as.integer(i), envir = worker_state$worker)
					invisible(worker_state)
				},
				compute_bootstrap_worker_estimate = function(worker_state) {
					if (!is.null(private$audit_rec)) private$audit_rec$estimates = private$audit_rec$estimates + 1L
					i = get("i", envir = worker_state$worker)
					yb = as.numeric(private$y)[i]
					wb = as.numeric(private$w)[i]
					mean(yb[wb == 1]) - mean(yb[wb == 0])
				}
			)
		)
		n = 20L
		B = 4L
		w = rep(c(0, 1), each = n / 2L)
		set.seed(20261202)
		y = round(rnorm(n) + w, 3)
		make_des = function() {
			des = DesignFixedBernoulli$new(n = n, response_type = "continuous", verbose = FALSE)
			des$add_all_subjects_to_experiment(data.frame(x = rep(c(4, 1, 7, 2, 9, 3, 8, 5, 10, 6), 2)))
			des$overwrite_all_subject_assignments(w)
			des$add_all_subject_responses(y)
			des
		}
		# No global fork cluster, so the guard uses the 0.3 s lazy-creation overhead.
		unset_num_cores()
		run = function(cores) {
			inf = ReusableMeanDiffBoot$new(make_des(), verbose = FALSE)
			inf$set_seed(5L)
			# A first call (cache key B = 1) installs the lazily loaded bootstrap component.
			invisible(resampled_draws(inf$compute_se(procedure = edi_bootstrap(B = 1L), control = edi_control(show_progress = FALSE))))
			priv = inf$.__enclos_env__$private
			rec = new.env()
			rec$creates = 0L
			rec$estimates = 0L
			rec$draws = list()
			priv$audit_rec = rec
			orig_draw = priv$bootstrap_sample_indices
			unlockBinding("bootstrap_sample_indices", priv)
			priv$bootstrap_sample_indices = function(n, bootstrap_type = NULL) {
				d = orig_draw(n, bootstrap_type)
				rec$draws[[length(rec$draws) + 1L]] = d
				d
			}
			if (cores > 1L) inf$num_cores = cores
			expect_true(isTRUE(priv$use_reusable_bootstrap_worker()))
			vals = resampled_draws(inf$compute_se(procedure = edi_bootstrap(B = B), control = edi_control(show_progress = FALSE)))
			list(vals = as.numeric(vals), draws = rec$draws, creates = rec$creates, estimates = rec$estimates)
		}
		r1 = run(1L)
		r2 = run(2L)
		expect_length(r2$draws, B)
		# The two warm-up calls each create a reusable worker and estimate once on draw 1;
		# the main loop (demoted to serial) is the same in both runs.
		expect_identical(r2$creates - r1$creates, 2L)
		expect_identical(r2$estimates - r1$estimates, 2L)
		# Plain-R definition: the treated-minus-control mean on each resampled row set.
		ref = vapply(r2$draws, function(d) {
			i = if (is.list(d)) as.integer(d$i_b) else as.integer(d)
			yb = y[i]
			wb = w[i]
			mean(yb[wb == 1]) - mean(yb[wb == 0])
		}, numeric(1))
		# Closed-form arithmetic on the same rows: only floating-point rounding differs.
		expect_equal(r2$vals, ref, tolerance = 1e-12)
		# The num_cores = 2 request gives the same seeded distribution as num_cores = 1.
		expect_identical(r2$vals, r1$vals)
})
