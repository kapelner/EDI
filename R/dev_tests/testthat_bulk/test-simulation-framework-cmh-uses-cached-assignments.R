library(testthat)
library(EDI)

# SimulationFramework used to lose every replicate of the non-blocking fixed designs whose assignments it caches
# (DesignFixedGreedy, DesignFixedRerandomization, ...) and to drop the block-based inference classes on
# DesignFixedMatchingGreedyPairSwitching. InferenceIncidCMH also used the matched-pairs variance on the latter,
# whose pairs are not randomized independently.

cmh_priv = function(obj) obj$.__enclos_env__$private

cmh_sim = function(designs, inferences, hook = NULL, num_cores = 1L, Nrep_W = 12L, n = 16L, p = 2L) {
	sim = SimulationFramework$new(
		response_type = "incidence", design_classes_and_params = designs,
		inference_classes_and_params = inferences, inference_procedures = list(wald = "wald"),
		n = n, p = p, Nrep_W = Nrep_W, betaT = 0.5, random_X_draws = FALSE, seed = 11L,
		custom_apply_treatment_and_noise = hook, num_cores = num_cores,
		results_filename = tempfile(fileext = ".csv"), continue_from_last_result_row = FALSE,
		stop_on_error = FALSE, verbose = FALSE
	)
	suppressMessages(sim$run())
	sim
}
cmh_rows = function(sim) as.data.frame(data.table::rbindlist(cmh_priv(sim)$raw_results, fill = TRUE))

cached_designs = list(
	DesignFixedGreedy = list(objective = "mahal_dist"),
	DesignFixedMatchingGreedyPairSwitching = list(objective = "mahal_dist"),
	DesignFixedRerandomization = list(prop_acceptable = 0.1)
)

test_that("the three designs give every row, and CMH's standard error is computed from the cached assignments", {
	skip_if_not_installed("nbpMatching")
	seen = list()
	hook = function(y_linear_model, w, state) {
		y = stats::rbinom(length(w), 1, stats::plogis(y_linear_model + state$betaT * w))
		seen[[length(seen) + 1L]] <<- list(y = y, w = w)
		list(y = y, dead = rep(1, length(w)))
	}
	sim = cmh_sim(cached_designs, list(InferenceIncidWald, InferenceIncidCMH, InferenceIncidExtendedRobins), hook)
	res = cmh_rows(sim)
	expect_length(cmh_priv(sim)$error_log, 0L)

	# estimate, pval and ci per replicate; Extended Robins needs blocks, so only the matched design has it
	counts = table(res$design, res$inference_class)
	expect_true(all(counts[, c("InferenceIncidWald", "InferenceIncidCMH")] == 36L))
	expect_identical(sort(as.integer(counts[, "InferenceIncidExtendedRobins"])), c(0L, 0L, 36L))

	labels = unlist(cmh_priv(sim)$design_labels)
	cache_dir = cmh_priv(sim)$.simulation_cache_dir()
	on.exit(unlink(cache_dir, recursive = TRUE), add = TRUE)
	expect_length(seen, 3L * 12L)
	for (di in seq_along(labels)) {
		cache_file = list.files(cache_dir, pattern = sub(" .*", "", labels[di]), full.names = TRUE)
		expect_length(cache_file, 1L)
		W = readRDS(cache_file)$value$ws
		expect_identical(dim(W), c(16L, 12L))
		for (rep in 1:12) {
			s = seen[[(rep - 1L) * 3L + di]]
			se = 2 / 16 * sqrt(mean(drop(s$y %*% (2 * W - 1))^2))
			ci = res[res$design == labels[di] & res$inference_class == "InferenceIncidCMH" & res$quantity == "ci" & res$rep == rep, ]
			if (se > 0) expect_equal((ci$upper - ci$lower) / 2, stats::qnorm(0.975) * se, tolerance = 1e-10)
		}
	}
})

test_that("other non-blocking fixed designs run with CMH, and the number of cores does not change the results", {
	designs = list(DesignFixedBernoulli, DesignFixedRerandomization = list(prop_acceptable = 0.1))
	one = suppressWarnings(cmh_sim(designs, list(InferenceIncidCMH)))
	expect_length(cmh_priv(one)$error_log, 0L)
	expect_equal(nrow(cmh_rows(one)), 2L * 12L * 3L)
	skip_on_os("windows")
	two = suppressWarnings(cmh_sim(designs, list(InferenceIncidCMH), num_cores = 2L))
	sorted = function(sim) { r = cmh_rows(sim); r = r[order(r$design, r$rep, r$quantity), ]; rownames(r) = NULL; r }
	expect_equal(sorted(two), sorted(one))
})

test_that("outside the framework CMH uses draws, not the pairs formula, on the pair-switching design only", {
	skip_if_not_installed("nbpMatching")
	set.seed(5)
	n = 64L
	X = as.data.frame(matrix(rnorm(n * 10L), n))
	y = rbinom(n, 1, plogis(rowSums(X) / 2))
	completed = function(generator) {
		des = generator$new(n = n, response_type = "incidence")
		des$add_all_subjects_to_experiment(X)
		des$assign_w_to_all_subjects()
		des$add_all_subject_responses(y)
		des
	}
	se = function(des) cmh_priv(InferenceIncidCMH$new(des))$get_standard_error()
	pairs_se = function(des) {
		ones = tapply(y, des$get_block_ids(), sum)
		2 / n * sqrt(sum(ones * (2 - ones)))
	}
	user_subclass = R6::R6Class("UserPairSwitching", inherit = DesignFixedMatchingGreedyPairSwitching, lock_objects = FALSE)
	for (generator in list(DesignFixedMatchingGreedyPairSwitching, user_subclass)) {
		des = completed(generator)
		W = des$draw_ws_according_to_design(20000L)
		expect_equal(se(des), 2 / n * sqrt(mean(drop(y %*% (2 * W - 1))^2)), tolerance = 0.03)
		expect_lt(se(des), 0.98 * pairs_se(des))
	}
	pairs = completed(DesignFixedBinaryMatch)
	expect_equal(se(pairs), pairs_se(pairs), tolerance = 1e-12)
})

test_that("a bootstrap resample does not reuse assignments cached for the original subjects", {
	set.seed(3)
	des = DesignFixedGreedy$new(n = 16L, response_type = "incidence")
	des$add_all_subjects_to_experiment(data.frame(x1 = rnorm(16), x2 = rnorm(16)))
	des$assign_w_to_all_subjects()
	des$add_all_subject_responses(rep(c(0, 1, 1, 0), 4))
	W = des$draw_ws_according_to_design(50L)
	des_priv = cmh_priv(des)
	des_priv$cmh_se_w_mat = W
	inf =cmh_priv(InferenceIncidCMH$new(des))
	expect_identical(cmh_priv(des$duplicate())$cmh_se_w_mat, W)
	worker = inf$create_design_backed_bootstrap_worker_state()
	inf$load_bootstrap_sample_into_design_backed_worker(worker, c(1:15, 1L))
	expect_null(worker$worker_des_priv$cmh_se_w_mat)
	expect_identical(des_priv$cmh_se_w_mat, W)
})

test_that("an unexpected planning failure is recorded and warned about; an inapplicable class stays silent", {
	expect_warning(
		sim <- cmh_sim(list(DesignFixediBCRD), list(InferenceIncidWald, InferenceIncidCMH = list(se_est_num_vectors = -1L))),
		"DesignFixediBCRD with InferenceIncidCMH .* gives no result rows .*se_est_num_vectors"
	)
	log = cmh_priv(sim)$error_log
	expect_identical(vapply(log, `[[`, "", "stage"), "inference_planning")
	expect_identical(unique(cmh_rows(sim)$inference_class), "InferenceIncidWald")

	expect_no_warning(sim <- cmh_sim(list(DesignFixedGreedy), list(InferenceIncidWald, InferenceIncidExtendedRobins)))
	expect_length(cmh_priv(sim)$error_log, 0L)
})
