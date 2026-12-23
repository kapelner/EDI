InferenceAlwaysFailsPval <- R6::R6Class(
	"InferenceAlwaysFailsPval",
	inherit = InferenceAllSimpleAverageDiff,
	public = list(
		# v1.1.0-TODO-299: the simulation calls the compute_pval() quantity.
		compute_pval = function(...) {
			stop("intentional p-value failure for testing")
		}
	)
)

test_that("unregistered inference subclasses inherit ancestor capabilities", {
	des = DesignSeqOneByOneBernoulli$new(n = 4L, response_type = "continuous")
	for (i in seq_len(4L)) {
		des$add_one_subject_to_experiment_and_assign(data.frame(x = i))
	}
	des$add_all_subject_responses(c(0, 2, 1, 3))

	inf = InferenceAlwaysFailsPval$new(des, verbose = FALSE)
	expect_identical(inf$capabilities(), EDI:::get_effective_capabilities("InferenceAllSimpleAverageDiff"))
	expect_true(inf$supports("wald")[["wald"]])
})

test_that("SimulationFramework accepts merged design classes and params", {
	set.seed(20260429)
	sim <- SimulationFramework$new(
		response_type = "continuous",
		design_classes_and_params = list(
			DesignFixedBernoulli,
			DesignFixedBlocking = list(B_target = 2L)
		),
		inference_classes_and_params = list(
			InferenceAllSimpleAverageDiff = list(max_resample_attempts = 10L)
		),
		n = 8L,
		p = 2L,
		Nrep_W = 1L, Nrep_Y_w = 1L,
		betaT = 0,
		results_filename = tempfile(fileext = ".csv"),
		continue_from_last_result_row = FALSE,
		verbose = FALSE,
		inference_procedures = list(wald = edi_wald()), quantities = c("estimate", "pval"),
		turn_off_asserts_for_speed = FALSE
	)

	sim$run()
	report <- SimulationFrameworkReport$new(sim)
	raw <- report$get_results()
	sm <- report$summarize()

	# DECISION-v1.1.0-TODO-299y: long results, one row per call.
	expect_identical(names(raw), EDI:::EDI_SIM_RESULT_COLUMNS)
	expect_false(any(c("ci_lo", "ci_hi", "ci_a", "ci_b", "inference_type") %in% names(raw)))
	expect_true("wald" %in% raw[quantity == "pval"]$request)
	expect_true(all(is.na(raw[quantity == "estimate"]$request)))
	expect_true("wald" %in% sm$request)
	expect_equal(sort(sm$design), sort(c(
		"DesignFixedBernoulli",
		"DesignFixedBlocking (B_target=2L)"
	)))
	expect_true("design_params" %in% names(sm))
	expect_true("B_target=2L" %in% sm$design_params)
	expect_true("max_resample_attempts=10L" %in% sm$inference_params)
	expect_true(format(edi_wald()) %in% sm$procedure)
})

test_that("SimulationFramework preserves DesignFixedBlocking NULL strata_cols semantics", {
	set.seed(20260506)
	sim <- SimulationFramework$new(
		response_type = "incidence",
		design_classes_and_params = list(
			DesignFixedBlocking = list(B_target = 4L, exact_num_blocks = TRUE)
		),
		inference_classes_and_params = list(InferenceIncidCMH),
		inference_procedures = list(wald = edi_wald()), quantities = c("estimate", "pval"),
		n = 8L,
		p = 1L,
		Nrep_W = 1L, Nrep_Y_w = 1L,
		betaT = 0,
		results_filename = tempfile(fileext = ".csv"),
		continue_from_last_result_row = FALSE,
		verbose = FALSE,
		turn_off_asserts_for_speed = FALSE
	)

	priv <- sim$.__enclos_env__$private
	priv$current_n <- 8L
	priv$current_p <- 1L
	priv$current_betaT <- 0
	priv$current_cond_exp_func_model <- "linear"
	priv$current_response_type <- "incidence"
	dat <- list(
		X = data.frame(x = 1:8),
		y_linear_model = as.numeric(scale(1:8))
	)
	combos <- priv$.build_valid_combos_for_current_cell(dat)
	designs <- unique(vapply(combos, `[[`, "", "design"))
	expect_true("DesignFixedBlocking (B_target=4L, exact_num_blocks=TRUE)" %in% designs)
})

test_that("SimulationFramework defaults to csv.bz2 results and rejects unsupported extensions", {
	sim <- SimulationFramework$new(
		response_type = "continuous",
		design_classes_and_params = list(DesignFixedBernoulli),
		inference_classes_and_params = list(InferenceAllSimpleAverageDiff),
		verbose = FALSE,
		continue_from_last_result_row = FALSE
	)

	expect_equal(sim$.__enclos_env__$private$results_filename, "simulation_framework_results.csv.bz2")

	expect_error(
		SimulationFramework$new(
			response_type = "continuous",
			design_classes_and_params = list(DesignFixedBernoulli),
			inference_classes_and_params = list(InferenceAllSimpleAverageDiff),
			results_filename = tempfile(fileext = ".txt"),
			verbose = FALSE,
			continue_from_last_result_row = FALSE
		),
		"results_filename must end in either '.csv' or '.csv.bz2'"
	)
})

test_that("SimulationFramework supports X_mat with DesignFixedBlocking explicit m", {
	X_mat <- matrix(
		c(-1.2, -0.8, -0.3, 0.1, 0.4, 0.9, 1.3, 1.8),
		ncol = 1L
	)
	colnames(X_mat) <- "x1"
	m_vec <- c(1L, 1L, 2L, 2L, 3L, 3L, 4L, 4L)

	sim <- SimulationFramework$new(
		response_type = "incidence",
		design_classes_and_params = list(
			DesignFixedBlocking = list(
				m = m_vec,
				equal_block_sizes = TRUE
			)
		),
		inference_classes_and_params = list(InferenceIncidCMH),
		inference_procedures = list(wald = edi_wald()), quantities = c("estimate", "pval"),
		n = 8L,
		p = 1L,
		X_mat = X_mat,
		cov_draw_method = NULL,
		Nrep_W = 1L, Nrep_Y_w = 1L,
		results_filename = tempfile(fileext = ".csv"),
		continue_from_last_result_row = FALSE,
		verbose = FALSE,
		stop_on_error = TRUE,
		turn_off_asserts_for_speed = FALSE
	)

	sim$run()
	res <- SimulationFrameworkReport$new(sim)$get_results()
	expect_equal(nrow(res), 2L)  # the estimate and the Wald p-value (one row per call)
	expect_true(grepl("DesignFixedBlocking", res$design[[1L]], fixed = TRUE))

	priv <- sim$.__enclos_env__$private
	rep_data <- priv$.generate_data_from_X(X_mat)
	des <- priv$.build_design(
		DesignFixedBlocking,
		rep_data$X,
		rep_data$y_linear_model,
		list(m = m_vec, equal_block_sizes = TRUE)
	)
	expect_equal(des$get_block_ids(), as.integer(m_vec))
})

test_that("SimulationFramework supports X_mat with DesignFixedBinaryMatch explicit m", {
	X_mat <- matrix(
		c(-1.2, -0.8, -0.3, 0.1, 0.4, 0.9, 1.3, 1.8),
		ncol = 1L
	)
	colnames(X_mat) <- "x1"
	m_vec <- c(1L, 1L, 2L, 2L, 3L, 3L, 4L, 4L)

	sim <- SimulationFramework$new(
		response_type = "continuous",
		design_classes_and_params = list(
			DesignFixedBinaryMatch = list(
				m = m_vec
			)
		),
		inference_classes_and_params = list(InferenceAllSimpleAverageDiff),
		inference_procedures = list(wald = edi_wald()), quantities = c("estimate", "pval"),
		n = 8L,
		p = 1L,
		X_mat = X_mat,
		cov_draw_method = NULL,
		Nrep_W = 1L, Nrep_Y_w = 1L,
		results_filename = tempfile(fileext = ".csv"),
		continue_from_last_result_row = FALSE,
		verbose = FALSE,
		stop_on_error = TRUE,
		turn_off_asserts_for_speed = FALSE
	)

	sim$run()
	res <- SimulationFrameworkReport$new(sim)$get_results()
	expect_equal(nrow(res), 2L)  # the estimate and the Wald p-value (one row per call)
	expect_true(grepl("DesignFixedBinaryMatch", res$design[[1L]], fixed = TRUE))

	priv <- sim$.__enclos_env__$private
	rep_data <- priv$.generate_data_from_X(X_mat)
	des <- priv$.build_design(
		DesignFixedBinaryMatch,
		rep_data$X,
		rep_data$y_linear_model,
		list(m = m_vec)
	)
	expect_equal(des$get_block_ids(), as.integer(m_vec))
})

test_that("SimulationFramework validates merged inference constructor params", {
	expect_error(
		SimulationFramework$new(
			response_type = "continuous",
			design_classes_and_params = list(DesignFixedBernoulli),
			inference_classes_and_params = list(
				InferenceAllSimpleAverageDiff = list(not_a_constructor_arg = TRUE)
			),
			results_filename = tempfile(fileext = ".csv"),
			continue_from_last_result_row = FALSE,
			verbose = FALSE
		),
		"not accepted by initialize"
	)
})

test_that("SimulationFramework procedure specs are validated when built, before any run", {
	# v1.1.0-TODO-299: method arguments live in the specs, which check them against the family schema.
	expect_error(edi_bootstrap(type = "not_a_type"), class = "edi_invalid_argument")
	expect_error(edi_randomization(r = -1L), class = "edi_invalid_argument")
})

test_that("SimulationFramework true mean-difference estimands match DGP scale", {
	get_true_estimand <- function(response_type, y_linear_model, betaT, ...) {
		sim <- SimulationFramework$new(
			response_type = response_type,
			design_classes_and_params = list(DesignFixedBernoulli),
			inference_classes_and_params = list(InferenceAllSimpleAverageDiff),
			inference_procedures = list(wald = edi_wald()), quantities = c("estimate", "pval"),
			n = length(y_linear_model),
			p = 1L,
			Nrep_W = 1L, Nrep_Y_w = 1L,
			betaT = betaT,
			X_mat = matrix(y_linear_model, ncol = 1L),
			results_filename = tempfile(fileext = ".csv"),
			continue_from_last_result_row = FALSE,
			verbose = FALSE,
			turn_off_asserts_for_speed = FALSE,
			...
		)
		priv <- sim$.__enclos_env__$private
		priv$compute_true_mean_diff_ate(y_linear_model)
	}

	eta <- c(-1, -0.25, 0.5, 1.25)
	betaT <- 0.7

	expect_equal(
		get_true_estimand("incidence", eta, betaT, incidence_clamp = 1e-6),
		mean(pmin(1 - 1e-6, pmax(1e-6, plogis(eta + betaT))) -
			pmin(1 - 1e-6, pmax(1e-6, plogis(eta)))),
		tolerance = 1e-12
	)
	expect_equal(
		get_true_estimand("proportion", eta, betaT, proportion_clamp = 1e-6),
		mean(pmin(1 - 1e-6, pmax(1e-6, plogis(eta + betaT))) -
			pmin(1 - 1e-6, pmax(1e-6, plogis(eta)))),
		tolerance = 1e-12
	)
	expect_equal(
		get_true_estimand("count", eta, betaT, count_clamp = 1e-6),
		mean(pmax(1e-6, exp(eta + betaT)) - pmax(1e-6, exp(eta))),
		tolerance = 1e-12
	)
	expect_equal(
		get_true_estimand("ordinal", eta, betaT, sd_noise = 0, n_ordinal_levels = 4L),
		mean(pmin(4L, pmax(1L, round(eta + betaT))) - pmin(4L, pmax(1L, round(eta)))),
		tolerance = 1e-12
	)
})

test_that("SimulationFramework accepts vector grids for n, p, betaT, and cond_exp_func_model", {
	sim <- suppressWarnings(SimulationFramework$new(
		response_type = "continuous",
		design_classes_and_params = list(DesignFixedBernoulli),
		inference_classes_and_params = list(InferenceAllSimpleAverageDiff),
		inference_procedures = list(wald = edi_wald()), quantities = c("estimate", "pval"),
		n = c(6L, 8L),
		p = c(2L, 5L),
		Nrep_W = 1L, Nrep_Y_w = 1L,
		betaT = c(0, 1),
		cond_exp_func_model = c("linear", "nonlinear"),
		results_filename = tempfile(fileext = ".csv"),
		continue_from_last_result_row = FALSE,
		verbose = FALSE,
		turn_off_asserts_for_speed = FALSE
	))

	sim$run()
	raw <- SimulationFrameworkReport$new(sim)$get_results()
	sm <- SimulationFrameworkReport$new(sim)$summarize()

	expect_true(all(c("cond_exp_func_model", "n", "p", "betaT") %in% names(raw)))
	expect_true(all(c("cond_exp_func_model", "n", "p", "betaT") %in% names(sm)))
	expect_equal(data.table::uniqueN(sm[, .(cond_exp_func_model, n, p, betaT)]), 12L)
	expect_false(any(sm$cond_exp_func_model == "nonlinear" & sm$p < 5L))
})

test_that("SimulationFramework can write and reload csv.bz2 results", {
	results_file <- tempfile(fileext = ".csv.bz2")
	sim <- SimulationFramework$new(
		response_type = "continuous",
		design_classes_and_params = list(DesignFixedBernoulli),
		inference_classes_and_params = list(InferenceAllSimpleAverageDiff),
		inference_procedures = list(wald = edi_wald()), quantities = c("estimate", "pval"),
		n = 8L,
		p = 2L,
		Nrep_W = 1L, Nrep_Y_w = 1L,
		betaT = 0,
		results_filename = results_file,
		continue_from_last_result_row = TRUE,
		verbose = FALSE,
		turn_off_asserts_for_speed = FALSE
	)
	sim$run()
	raw_first <- SimulationFrameworkReport$new(sim)$get_results()

	expect_true(file.exists(results_file))
	expect_false(file.exists(file.path(
		dirname(results_file),
		paste0(".", sub("\\.csv\\.bz2$", "", basename(results_file)), "__staging.csv")
	)))

	sim_resume <- SimulationFramework$new(
		response_type = "continuous",
		design_classes_and_params = list(DesignFixedBernoulli),
		inference_classes_and_params = list(InferenceAllSimpleAverageDiff),
		inference_procedures = list(wald = edi_wald()), quantities = c("estimate", "pval"),
		n = 8L,
		p = 2L,
		Nrep_W = 1L, Nrep_Y_w = 1L,
		betaT = 0,
		results_filename = results_file,
		continue_from_last_result_row = TRUE,
		verbose = FALSE,
		turn_off_asserts_for_speed = FALSE
	)
	sim_resume$run()
	raw_second <- SimulationFrameworkReport$new(sim_resume)$get_results()

	expect_equal(nrow(raw_second), nrow(raw_first))
	expect_equal(raw_second$value, raw_first$value)
})

test_that("SimulationFramework persists and reuses pregenerated design cache objects", {
	skip_if_not_installed("nbpMatching")
	results_file <- tempfile(fileext = ".csv")
	make_sim <- function(reuse_cache) {
		SimulationFramework$new(
			response_type = "continuous",
			design_classes_and_params = list(DesignFixedBinaryMatch),
			inference_classes_and_params = list(InferenceAllSimpleAverageDiff),
			inference_procedures = list(wald = edi_wald()), quantities = c("estimate", "pval"),
			n = 8L,
			p = 2L,
			Nrep_W = 2L, Nrep_Y_w = 1L,
			betaT = 0,
			seed = 20260520L,
			random_X_draws = FALSE,
			results_filename = results_file,
			continue_from_last_result_row = FALSE,
			reuse_cache = reuse_cache,
			verbose = FALSE,
			turn_off_asserts_for_speed = FALSE
		)
	}

	sim_first <- make_sim(TRUE)
	sim_first$run()
	cache_dir <- sim_first$.__enclos_env__$private$.simulation_cache_dir()
	cache_files <- list.files(cache_dir, pattern = "\\.rds$", full.names = TRUE)
	expect_length(cache_files, 1L)
	cache_mtime_first <- file.info(cache_files)$mtime

	Sys.sleep(1.1)
	sim_reuse <- make_sim(TRUE)
	sim_reuse$run()
	expect_lte(as.numeric(difftime(file.info(cache_files)$mtime, cache_mtime_first, units = "secs")), 5)

	Sys.sleep(1.1)
	sim_refresh <- make_sim(FALSE)
	sim_refresh$run()
	expect_true(file.info(cache_files)$mtime > cache_mtime_first)
})

test_that("SimulationFramework summarize preserves raw metric precision", {
	sim <- SimulationFramework$new(
		response_type = "continuous",
		design_classes_and_params = list(DesignFixedBernoulli),
		inference_classes_and_params = list(InferenceAllSimpleAverageDiff),
		inference_procedures = list(wald = edi_wald()), quantities = c("estimate", "pval", "ci"),
		n = 4L,
		p = 1L,
		Nrep_W = 1L, Nrep_Y_w = 1L,
		betaT = 0,
		results_filename = tempfile(fileext = ".csv"),
		continue_from_last_result_row = FALSE,
		verbose = FALSE
	)
	priv <- sim$.__enclos_env__$private
	priv$has_run <- TRUE
	priv$valid_combos <- lapply(c("estimate", "wald_ci", "wald_pval"), function(key) list(
		response_type = "continuous",
		cond_exp_func_model = "linear",
		n = 4L,
		p = 1L,
		betaT = 0,
		design = "DesignFixedBernoulli",
		inference = "InferenceAllSimpleAverageDiff",
		inference_type = key,
		simulation_mode = "standard"
	))
	# DECISION-v1.1.0-TODO-299y: one long row per call (estimate, p-value, CI) per replication.
	long_rows <- function(rep, estimate, ci_lo, ci_hi, pval) {
		base <- list(response_type = "continuous", cond_exp_func_model = "linear", n = 4L, p = 1L, betaT = 0,
			rep = rep, design = "DesignFixedBernoulli", inference_class = "InferenceAllSimpleAverageDiff",
			simulation_mode = "standard", status = "ok", truth = 0.5)
		data.table::rbindlist(list(
			c(base, list(request = NA_character_, quantity = "estimate", value = estimate, lower = NA_real_, upper = NA_real_)),
			c(base, list(request = "wald", quantity = "pval", value = pval, lower = NA_real_, upper = NA_real_)),
			c(base, list(request = "wald", quantity = "ci", value = NA_real_, lower = ci_lo, upper = ci_hi))
		))
	}
	priv$raw_results <- list(
		long_rows(1L, 1.234567, -0.5, 1.5, 0.5),
		long_rows(2L, 0.111111, 0.6, 1.0, 0.987654),
		long_rows(3L, 0.222222, 0.0, 1.2, 0.012345)
	)
	priv$results_idx <- 3L

	sm <- SimulationFrameworkReport$new(sim)$summarize()
	expect_equal(sm$MSE, mean(c((1.234567 - 0.5)^2, (0.111111 - 0.5)^2, (0.222222 - 0.5)^2)), tolerance = 1e-15)
	expect_equal(sm$size, 1 / 3, tolerance = 1e-15)
	expect_equal(sm$ci_length, mean(c(2.0, 0.4, 1.2)), tolerance = 1e-15)
	expect_equal(sm$coverage, 2 / 3, tolerance = 1e-15)
	expect_false(identical(sm$coverage, round(sm$coverage, 3)))
	expect_false(identical(sm$MSE, round(sm$MSE, 5)))
})

test_that("SimulationFramework stop_on_error TRUE fails fast on simulation path errors", {
	sim <- SimulationFramework$new(
		response_type = "continuous",
		design_classes_and_params = list(DesignFixedBernoulli),
		inference_classes_and_params = list(InferenceAlwaysFailsPval),
		inference_procedures = list(wald = edi_wald()), quantities = c("estimate", "pval"),
		n = 8L,
		p = 2L,
		Nrep_W = 1L, Nrep_Y_w = 1L,
		results_filename = tempfile(fileext = ".csv"),
		continue_from_last_result_row = FALSE,
		verbose = FALSE,
		stop_on_error = TRUE,
		turn_off_asserts_for_speed = FALSE
	)

	expect_error(
		sim$run(),
		"SimulationFramework stopped on error\\."
	)
})

test_that("SimulationFramework get_errors captures structured runtime errors when stop_on_error is FALSE", {
	sim <- SimulationFramework$new(
		response_type = "continuous",
		design_classes_and_params = list(DesignFixedBernoulli),
		inference_classes_and_params = list(
			InferenceAllSimpleAverageDiff,
			InferenceAlwaysFailsPval
		),
		inference_procedures = list(wald = edi_wald()), quantities = c("estimate", "pval"),
		n = 8L,
		p = 2L,
		Nrep_W = 1L, Nrep_Y_w = 1L,
		results_filename = tempfile(fileext = ".csv"),
		continue_from_last_result_row = FALSE,
		verbose = FALSE,
		stop_on_error = FALSE,
		turn_off_asserts_for_speed = FALSE
	)

	sim$run()
	res <- SimulationFrameworkReport$new(sim)$get_results()
	errs <- SimulationFrameworkReport$new(sim)$get_errors()

	# One estimate row and one p-value row per class (DECISION-v1.1.0-TODO-299y); the failed call is an error row.
	expect_equal(nrow(res), 4L)
	failed <- res[inference_class == "InferenceAlwaysFailsPval" & quantity == "pval"]
	expect_true(is.na(failed$value))
	expect_identical(failed$status, "error")
	expect_match(failed$message, "intentional p-value failure for testing")
	expect_length(errs, 1L)
	expect_equal(errs[[1L]]$stage, "inference_call")
	expect_equal(errs[[1L]]$rep, 1L)
	expect_equal(errs[[1L]]$design, "DesignFixedBernoulli")
	expect_equal(errs[[1L]]$inference, "InferenceAlwaysFailsPval")
	expect_equal(errs[[1L]]$inference_type, "wald_pval")
	expect_match(errs[[1L]]$error_message, "intentional p-value failure for testing")
	expect_identical(errs[[1L]]$inference_type_params, format(edi_wald()))
	expect_equal(sim$.__enclos_env__$private$stop_on_error, FALSE)
})
