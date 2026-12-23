# Real-data null wave of the monthly calibration study (v1.1.0-TODO-271; README_real_null.md). Sourced after
# calibration_study_common.R (EDI loaded) by the runner (run_calibration_study.R) and the roster builder
# (build_calibration_study_roster.R). The label helpers and the decision constants (CAL_REAL_NULL_*) are in
# calibration_study_plan_common.R, which the planner and the analysis read without EDI.
#
# A unit keeps one real trial's covariates X and one outcome y (complete cases, real_data_catalog.R) and discards the
# trial's assignment. Each replicate draws a fresh w from the unit's redraw design, independently of (X, y), so the
# treatment has no effect on any subject: every test of tau = 0 should reject at its nominal rate, under the outcome
# distribution and y | X the procedure would meet in practice. For a model-based class the pseudo-true treatment
# coefficient is 0 too (w is independent of (X, y)), so coverage of the null value is tested like size.
#
# The data are the catalog's pinned CRAN releases, fetched as source tarballs and cached (EDI_REAL_DATA_CACHE); nothing
# is committed or uploaded.

if (!exists("cal_real_is_label", mode = "function")) source(file.path(script_dir_study, "calibration_study_plan_common.R"))
if (!exists("rdc_resolve", mode = "function")) source(file.path(script_dir_study, "..", "real_data_catalog.R"))

CAL_REAL_NULL_UNITS_CSV <- file.path(script_dir_study, "calibration_real_null_units.csv")
CAL_REAL_NULL_REDRAW_DESIGNS <- c("DesignFixedBernoulli", "DesignFixediBCRD", "DesignFixedBlocking")

# The configured units (calibration_real_null_units.csv). Columns: id, dataset_key, response_type, outcome,
# redraw_design, subsample_n, label.
cal_real_units_config <- function(path = CAL_REAL_NULL_UNITS_CSV) {
	u <- utils::read.csv(path, stringsAsFactors = FALSE, comment.char = "#", strip.white = TRUE, na.strings = "",
		colClasses = c(outcome = "character", subsample_n = "integer"))
	stopifnot(!anyDuplicated(u$id), all(grepl("^[A-Za-z0-9_]+$", u$id)), all(u$response_type %in% CAL_RESPONSE_TYPES),
		all(u$redraw_design %in% CAL_REAL_NULL_REDRAW_DESIGNS))
	u$label <- cal_real_label(u$id, u$redraw_design)
	u
}

# The loaded unit of a label: list(label, id, response_type, redraw_design, trial, s (the outcome's complete cases,
# rdc_outcome_subset()), n (the n a replicate runs at), subsample_n), or list(skip = reason). Cached per process.
cal_real_cache <- new.env(parent = emptyenv())
cal_real_load <- function(label, config = cal_real_units_config()) {
	if (!is.null(hit <- cal_real_cache[[label]])) return(hit)
	cfg <- config[config$label == label, , drop = FALSE]
	if (nrow(cfg) != 1L) stop("real-data label ", label, " is not in ", basename(CAL_REAL_NULL_UNITS_CSV))
	out <- tryCatch({
		cat_df <- rdc_catalog()
		row <- cat_df[cat_df$key == cfg$dataset_key, , drop = FALSE]
		if (nrow(row) != 1L) stop("no CRAN-hosted, redistributable catalog row with key ", cfg$dataset_key)
		trial <- rdc_resolve(row[1L, ])
		if (!is.null(trial[["skip"]])) stop("catalog row ", cfg$dataset_key, " skipped: ", trial[["skip"]])
		types <- vapply(trial$outcomes, `[[`, "", "type")
		onames <- vapply(trial$outcomes, `[[`, "", "name")
		k <- which(types == cfg$response_type & (is.na(cfg$outcome) | onames == cfg$outcome))[1L]
		if (is.na(k)) stop(sprintf("%s has no %s outcome%s", cfg$dataset_key, cfg$response_type,
			if (is.na(cfg$outcome)) "" else paste0(" named ", cfg$outcome)))
		s <- rdc_outcome_subset(trial, k)
		if (cfg$redraw_design == "DesignFixedBlocking" && (is.null(trial$group_col) || is.na(trial$group_col)))
			stop(cfg$dataset_key, ": DesignFixedBlocking needs the trial's blocking column, and the catalog gives none")
		n_all <- nrow(s$X)
		n <- if (is.na(cfg$subsample_n) || cfg$subsample_n >= n_all) n_all else as.integer(cfg$subsample_n)
		list(label = label, id = cfg$id, response_type = cfg$response_type, redraw_design = cfg$redraw_design, trial = trial,
			s = s, n = n, n_all = n_all, subsample_n = if (n < n_all) n else NA_integer_)
	}, error = function(e) list(label = label, skip = conditionMessage(e)))
	assign(label, out, envir = cal_real_cache)
	out
}

# Seed of replicate `rep` of a unit: from the label (so units are independent) and rep (1..19999, screening and
# confirmation as in the simulated study). Every class of a unit sees the same draw of a replicate.
cal_real_seed <- function(label, rep) {
	if (rep < 1L || rep >= 2L * CAL_STUDY_CONFIRM_REP0) stop("cal_real_seed: rep must be in 1..19999")
	cp <- utf8ToInt(label)
	h <- sum(cp * seq_along(cp)) %% 30000L
	as.integer(1.5e9 + h * 2e4 + rep)
}

# The rows of a replicate: all complete cases, or a fresh subsample without replacement (subsample_n).
cal_real_rows <- function(u) {
	s <- u$s
	if (is.na(u$subsample_n)) return(s)
	idx <- sort(sample.int(u$n_all, u$subsample_n))
	sub <- function(v) if (is.null(v)) NULL else if (is.factor(v)) droplevels(v[idx]) else v[idx]
	list(X = s$X[idx, , drop = FALSE], w = s$w[idx], ys = sub(s$ys), y_Ls = sub(s$y_Ls), y_Rs = sub(s$y_Rs), type = s$type,
		name = s$name, groups = sub(s$groups), order = NULL)
}

# A fresh assignment from the unit's redraw design on rows `s`, with the real responses added. The design never sees
# the trial's w except through its treated share (Bernoulli / iBCRD prob_T).
cal_real_redraw <- function(u, s = u$s) {
	n <- nrow(s$X)
	rt <- u$response_type
	prob_T <- mean(s$w)
	des <- switch(u$redraw_design,
		DesignFixedBernoulli = EDI::DesignFixedBernoulli$new(n = n, response_type = rt, prob_T = prob_T),
		DesignFixediBCRD = EDI::DesignFixediBCRD$new(n = n, response_type = rt, prob_T = round(prob_T * n) / n),
		DesignFixedBlocking = EDI::DesignFixedBlocking$new(n = n, response_type = rt, strata_cols = u$trial$group_col,
			equal_block_sizes = FALSE),
		stop("unknown redraw design ", u$redraw_design))
	des$add_all_subjects_to_experiment(s$X)
	des$assign_w_to_all_subjects()
	rdc_add_responses(des, s)
	des
}

# Classes the wave runs on a unit: those the installed EDI applies to a redraw of it, minus the study's
# design-restricted classes off their design (CAL_STUDY_CLASS_DESIGN_ONLY, read with the redraw design).
cal_real_classes <- function(u) {
	if (!is.null(u[["skip"]])) return(character())
	set.seed(cal_real_seed(u$label, 1L))
	des <- cal_real_redraw(u, cal_real_rows(u))
	cls <- sort(EDI:::applicable_inference_class_names_for_design(des))
	cls[cal_study_class_design_allowed(cls, u$redraw_design)]
}

# v1.1.0-TODO-271 (owner 2026-12-07): the wave runs the score randomization statistic (`rand_score`,
# compute_pval(procedure = edi_randomization(statistic = "score")); v1.1.0-TODO-300) in place of the refit `rand` for
# every class whose installed EDI offers it, and keeps `rand` for the rest (e.g. the AllSimple classes, which refuse
# statistic = "score"). On hnp::cbb it holds its level and costs about a fifth of the refit test (TODO-271 re-timing,
# 2026-12-06). A class offers it through either private hook below; an EDI built before the hook keeps `rand`.
CAL_REAL_NULL_SCORE_HOOKS <- c("rand_score_residuals", "compute_clmm_score_rand_pval")
cal_real_has_score_rand <- function(cls_name, has_method = cal_class_has_private_method) {
	any(vapply(CAL_REAL_NULL_SCORE_HOOKS, function(m) isTRUE(has_method(cls_name, m)), logical(1L)))
}

# The wave's tasks: cal_study_task_list() without the simulated study's extra `rand_score` copies, then each `rand`
# task of a class with the score hook relabelled `rand_score` (one randomization test per (class, formula)).
cal_real_task_list <- function(des, classes, methods = CAL_STUDY_TIER1_METHODS, has_score = cal_real_has_score_rand) {
	tasks <- cal_study_task_list(des, classes, setdiff(methods, "rand_score"))
	if (!("rand_score" %in% methods) || !length(tasks)) return(tasks)
	unsupported <- attr(tasks, "unsupported")
	score <- list()
	out <- lapply(tasks, function(task) {
		if (!identical(task$method, "rand")) return(task)
		if (is.null(score[[task$cls_name]])) score[[task$cls_name]] <<- isTRUE(has_score(task$cls_name))
		if (!score[[task$cls_name]]) return(task)
		task$method <- "rand_score"
		task$result_name <- sub("\\{rand\\}$", "{rand_score}", task$result_name)
		task
	})
	attr(out, "unsupported") <- unsupported
	out
}

# One replicate of a real-data unit: rows in cal_study_run_rep()'s shape. design is the unit's label, prob_T NA (so the
# label is the key), n and n_nominal the unit's n, p the number of covariates, beta_T 0 and estimand_true the null value.
cal_real_run_rep <- function(label, rep, classes, methods = CAL_STUDY_TIER1_METHODS, pval_only = CAL_STUDY_TIER1_PVAL_ONLY) {
	u <- cal_real_load(label)
	if (!is.null(u[["skip"]])) stop("real-data unit ", label, " cannot be loaded: ", u[["skip"]])
	set.seed(cal_real_seed(label, rep))
	s <- cal_real_rows(u)
	des <- cal_real_redraw(u, s)
	# Shared resampling seed for the replicate's classes (owner, 2026-12-15; see cal_run_tasks()), drawn after the redraw.
	draw_seed <- sample.int(.Machine$integer.max, 1L)
	tab <- cal_run_tasks(des, classes, methods = methods, pval_only = pval_only, tasks = cal_real_task_list(des, classes, methods),
		seed = draw_seed)
	if (is.null(tab)) return(NULL)
	tab$response_type <- u$response_type
	tab$design <- label
	tab$prob_T <- NA_real_
	tab$n <- nrow(s$X)
	tab$n_nominal <- as.integer(u$n)
	tab$p <- ncol(s$X)
	tab$rep <- rep
	tab$effect_label <- "real_null"
	tab$beta_T <- 0
	tab$stage <- cal_study_stage(rep)
	tab$estimand_true <- tab$null_value
	names(tab)[names(tab) == "inference_class"] <- "inf_class"
	names(tab)[names(tab) == "method"] <- "inf_procedure"
	names(tab)[names(tab) == "estimate"] <- "beta_T_hat"
	names(tab)[names(tab) == "ci_a"] <- "ci_beta_T_a"
	names(tab)[names(tab) == "ci_b"] <- "ci_beta_T_b"
	tab
}

# Roster rows of the real-data units (build_calibration_study_roster.R): the roster's columns plus n_fixed (the unit's
# n). Units that cannot be loaded, or have fewer than `min_n` complete cases (DECISION-v1.1.0-TODO-271b), are left out
# with a message. secs_n50 is the unit's own single-core seconds per replicate at its n: from `costs` (a previous
# campaign's real_null rows, cal_roster_costs()) where it ran there, else `default_secs`.
cal_real_roster <- function(config = cal_real_units_config(), min_n = CAL_REAL_NULL_MIN_N, response_types = CAL_RESPONSE_TYPES,
		costs = NULL, default_secs = 2, methods = CAL_STUDY_TIER1_METHODS, pval_only = CAL_STUDY_TIER1_PVAL_ONLY) {
	parts <- list()
	for (lab in config$label[config$response_type %in% response_types]) {
		u <- cal_real_load(lab, config)
		if (!is.null(u[["skip"]])) { message(sprintf("real-data null: %s left out: %s", lab, u[["skip"]])); next }
		if (u$n < min_n) { message(sprintf("real-data null: %s left out: n = %d < %d", lab, u$n, min_n)); next }
		classes <- cal_real_classes(u)
		if (!length(classes)) { message(sprintf("real-data null: %s left out: no class applies", lab)); next }
		set.seed(cal_real_seed(lab, 1L))
		des <- cal_real_redraw(u, cal_real_rows(u))
		tasks <- cal_real_task_list(des, classes, methods)
		cls <- vapply(tasks, function(t) t$cls_name, character(1L))
		has_ci <- vapply(tasks, function(t) !(t$method %in% pval_only), logical(1L))
		# n_est (v1.1.0-TODO-323): the class's estimand cells, one per formula, as cal_roster_enumerate() counts them;
		# without it rbind() onto the synthetic roster fails ("undefined columns selected", run 49667076120).
		fml <- vapply(tasks, function(t) if (is.null(t$model_formula)) "" else deparse1(t$model_formula), character(1L))
		parts[[length(parts) + 1L]] <- data.frame(response_type = u$response_type, design = lab, matched = FALSE, inf_class = classes,
			n_size = as.integer(vapply(classes, function(k) sum(cls == k), numeric(1L))),
			n_cov = as.integer(vapply(classes, function(k) sum(cls == k & has_ci), numeric(1L))),
			n_est = as.integer(vapply(classes, function(k) length(unique(fml[cls == k])), numeric(1L))), n_fixed = as.integer(u$n),
			stringsAsFactors = FALSE)
	}
	if (!length(parts)) return(NULL)
	out <- do.call(rbind, parts)
	out$secs_n50 <- default_secs
	out$secs_source <- "default"
	out$design_rank <- 0L
	if (!is.null(costs) && nrow(costs)) {
		hit <- match(paste(out$response_type, out$design, out$inf_class, sep = "\r"), paste(costs$response_type, costs$design, costs$inf_class, sep = "\r"))
		out$secs_n50[!is.na(hit)] <- costs$secs_n50[hit[!is.na(hit)]]
		out$secs_source[!is.na(hit)] <- "previous"
	}
	out[out$n_size > 0L, , drop = FALSE]
}
