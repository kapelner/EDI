# Calibration stress study (v1.1.0-TODO-288; plan
# R/package_metadata/new_feature_plans/v1_1_0/calibration_stress_study.md): the scenario
# generators. Builds on calibration_study_common.R (designs, class rosters, task runner)
# and changes only the data: covariates and potential outcomes per scenario.
#
# Every scenario except `hetero_arm` is a SHARP null: y(1) = y(0) for every subject (both
# are the same draw), so every class's estimand sits at its null value whatever the model.
# `hetero_arm` is the weak-null cell (DECISION-v1.1.0-TODO-288a): mean difference 0, arm
# SDs 1 (control) and 4 (treated) from the same standard-normal draw.
#
# Nothing here touches the monthly study's generators: its `default` path is unchanged.

if (!exists("cal_study_run_design", mode = "function")) {
	script_dir_stress <- if (exists("script_dir")) script_dir else
		dirname(normalizePath(sub("^--file=", "", grep("^--file=", commandArgs(FALSE), value = TRUE)[1L])))
	script_dir <- script_dir_stress
	source(file.path(script_dir_stress, "calibration_study_common.R"))
}

# Scenario table: id, the response types it applies to, whether it changes X, and a note.
CAL_STRESS_SCENARIOS <- list(
	base             = list(rts = CAL_RESPONSE_TYPES),
	rare_events_02   = list(rts = "incidence"),
	rare_events_05   = list(rts = "incidence"),
	zero_heavy       = list(rts = "count"),
	overdispersed    = list(rts = "count"),
	t3               = list(rts = "continuous"),
	lognormal        = list(rts = "continuous"),
	outliers         = list(rts = "continuous"),
	hetero_arm       = list(rts = "continuous"),
	heavy_censoring_80 = list(rts = "survival"),
	heavy_censoring_90 = list(rts = "survival"),
	tied_times       = list(rts = "survival"),
	rare_category    = list(rts = "ordinal"),
	exact_01         = list(rts = "proportion"),
	skewed_X         = list(rts = CAL_RESPONSE_TYPES, x = TRUE),
	leverage_X       = list(rts = CAL_RESPONSE_TYPES, x = TRUE),
	rare_level_X     = list(rts = CAL_RESPONSE_TYPES, x = TRUE),
	wide_X           = list(rts = CAL_RESPONSE_TYPES, x = TRUE)
)
CAL_STRESS_WEAK_NULL <- "hetero_arm"

# Seeds: the monthly study's n * 1e4 + rep collides on the stress grid (n 10/15/16/20/30, 10,000 reps). Here the seed is
# a polynomial string hash of "stress|<scenario>|<response type>|<n>" (base 131, mod 2^31 - 1; exact in doubles) plus
# rep * 7919: common random numbers across designs (as in the monthly study), distinct streams across scenarios /
# response types / n.
cal_stress_hash <- function(s) {
	h <- 0
	for (b in as.integer(charToRaw(s))) h <- (h * 131 + b) %% 2147483647
	h
}
cal_stress_seed <- function(scenario, response_type, n, rep) {
	as.integer((cal_stress_hash(sprintf("stress|%s|%s|%d", scenario, response_type, as.integer(n))) + rep * 7919) %% 2147483647)
}

cal_stress_std_lognormal <- function(k) (exp(stats::rnorm(k)) - exp(0.5)) / sqrt((exp(1) - 1) * exp(1))

# Covariates. The base is the monthly study's (x1-x3 N(0,1), x4/x5 binary P = 0.5); X scenarios change one thing.
cal_stress_gen_X <- function(n, scenario) {
	X <- cal_study_gen_X(n)
	switch(scenario,
		skewed_X = { X$x1 <- cal_stress_std_lognormal(n); X$x2 <- cal_stress_std_lognormal(n); X$x3 <- cal_stress_std_lognormal(n) },
		leverage_X = {
			k <- if (n >= 20L) 2L else 1L
			X$x1[seq_len(k)] <- sample(c(-1, 1), k, replace = TRUE) * stats::runif(k, 6, 8)
		},
		rare_level_X = { X$x4 <- factor(stats::rbinom(n, 1L, 0.05), levels = 0:1) },
		wide_X = if (n >= 20L) for (j in 6:10) X[[paste0("x", j)]] <- stats::rnorm(n)
	)
	X
}

# Linear predictor with variance about 1 for the base covariates (the monthly study's), extended to x6..x10 for wide_X.
cal_stress_eta <- function(X) {
	extra <- grep("^x([6-9]|10)$", names(X), value = TRUE)
	num <- X$x1 + X$x2 + X$x3 + (as.integer(X$x4) - 1L) + (as.integer(X$x5) - 1L)
	if (!length(extra)) return(CAL_STUDY_COEF * num)
	(num + rowSums(as.matrix(X[extra]))) / sqrt(3 + 2 * 0.25 + length(extra))
}

# Constants solved once by Monte Carlo on the base covariates (fixed seed, 2e5 draws), cached per session.
cal_stress_constants <- local({
	cache <- NULL
	function() {
		if (!is.null(cache)) return(cache)
		old <- if (exists(".Random.seed", envir = globalenv())) get(".Random.seed", envir = globalenv()) else NULL
		on.exit(if (!is.null(old)) assign(".Random.seed", old, envir = globalenv()))
		set.seed(20261202L)
		eta <- cal_stress_eta(cal_study_gen_X(2e5))
		icpt <- function(target) stats::uniroot(function(a) mean(stats::plogis(a + eta)) - target, c(-15, 5))$root
		t <- stats::rweibull(length(eta), shape = 1.5, scale = exp(eta / 1.5))
		cens_rate <- function(target) stats::uniroot(function(r) mean(1 - exp(-r * t)) - target, c(1e-3, 1e3))$root
		lat <- eta + stats::rlogis(length(eta))
		cache <<- list(icpt_02 = icpt(0.02), icpt_05 = icpt(0.05), cens_80 = cens_rate(0.80), cens_90 = cens_rate(0.90),
			cut_top_01 = unname(stats::quantile(lat, 0.99)))
		cache
	}
})

cal_stress_surv <- function(t, cens) {
	ev <- t <= cens
	obs <- pmin(t, cens)
	list(ys = ifelse(ev, obs, NA), y_Ls = ifelse(ev, NA, obs), y_Rs = ifelse(ev, NA, Inf))
}

# y(0) for one scenario (the sharp-null draw), in cal_gen_y()'s shape.
cal_stress_gen_y0 <- function(response_type, X, scenario) {
	n <- nrow(X)
	eta <- cal_stress_eta(X)
	k <- cal_stress_constants()
	switch(scenario,
		rare_events_02 = return(list(ys = stats::rbinom(n, 1L, stats::plogis(k$icpt_02 + eta)))),
		rare_events_05 = return(list(ys = stats::rbinom(n, 1L, stats::plogis(k$icpt_05 + eta)))),
		zero_heavy = {
			mu <- exp(0.5 + 0.6 * eta)
			return(list(ys = ifelse(stats::runif(n) < 0.75, 0L, stats::rpois(n, mu))))
		},
		overdispersed = return(list(ys = stats::rnbinom(n, size = 0.7, mu = exp(0.5 + 0.6 * eta)))),
		t3 = return(list(ys = 1 + eta + stats::rt(n, 3) / sqrt(3))),
		lognormal = return(list(ys = 1 + eta + cal_stress_std_lognormal(n))),
		outliers = {
			e <- stats::rnorm(n)
			out <- stats::runif(n) < 0.05
			e[out] <- sample(c(-10, 10), sum(out), replace = TRUE)
			return(list(ys = 1 + eta + e))
		},
		heavy_censoring_80 = , heavy_censoring_90 = {
			t <- stats::rweibull(n, shape = 1.5, scale = exp(eta / 1.5))
			rate <- if (scenario == "heavy_censoring_80") k$cens_80 else k$cens_90
			return(cal_stress_surv(t, stats::rexp(n, rate)))
		},
		tied_times = {
			t <- ceiling(stats::rweibull(n, shape = 1.5, scale = exp(eta / 1.5)))
			cens <- ceiling(stats::rexp(n, 0.3))
			return(cal_stress_surv(t, cens))
		},
		rare_category = {
			lat <- eta + stats::rlogis(n)
			return(list(ys = factor(cut(lat, c(-Inf, -1, 0, 1, k$cut_top_01, Inf), labels = FALSE), levels = 1:5, ordered = TRUE)))
		},
		exact_01 = {
			mu <- stats::plogis(eta)
			y <- stats::rbeta(n, mu * 10, (1 - mu) * 10)
			bnd <- stats::runif(n) < 0.15
			y[bnd] <- as.numeric(stats::runif(sum(bnd)) < mu[bnd])
			return(list(ys = y))
		}
	)
	# base, the X scenarios, and anything else: the monthly study's own model on this X (proportion stays clamped).
	cal_gen_y(response_type, X, rep(0L, n), 0, base_eta = eta)
}

# Potential outcomes. Sharp null: y1 is y0. hetero_arm (weak null): same z, SD 1 under control and 4 under treatment.
cal_stress_potential_outcomes <- function(response_type, X, scenario) {
	if (identical(scenario, "hetero_arm")) {
		eta <- cal_stress_eta(X)
		z <- stats::rnorm(nrow(X))
		return(list(y0 = list(ys = 1 + eta + z), y1 = list(ys = 1 + eta + 4 * z)))
	}
	y0 <- cal_stress_gen_y0(response_type, X, scenario)
	list(y0 = y0, y1 = y0)
}

# One replicate of one unit: rows in cal_run_tasks()' shape plus the unit's columns, or a single status row when the
# design cannot be built or assigned on this replicate's data (a yield outcome, not a harness error).
cal_stress_run_rep <- function(scenario, response_type, design_label, n_nominal, rep, classes,
		methods = CAL_STUDY_TIER1_METHODS, pval_only = CAL_STUDY_TIER1_PVAL_ONLY) {
	n <- cal_study_effective_n(design_label, n_nominal)
	set.seed(cal_stress_seed(scenario, response_type, n, rep))
	X <- cal_stress_gen_X(n, scenario)
	po <- cal_stress_potential_outcomes(response_type, X, scenario)
	t0 <- proc.time()[["elapsed"]]
	des <- tryCatch(suppressWarnings(suppressMessages(cal_study_run_design(design_label, response_type, X, po))),
		error = function(e) structure(conditionMessage(e), class = "cal_stress_design_error"))
	tab <- if (inherits(des, "cal_stress_design_error")) {
		data.frame(inference_class = NA_character_, method = NA_character_, formula = NA_character_, estimate = NA_real_,
			ci_a = NA_real_, ci_b = NA_real_, pval = NA_real_, null_value = NA_real_, p_at_ci_a = NA_real_, p_at_ci_b = NA_real_,
			fit_secs = round(proc.time()[["elapsed"]] - t0, 3L), status = "design_error", message = cal_clean_msg(unclass(des)),
			stringsAsFactors = FALSE)
	} else {
		tasks <- tryCatch(cal_study_task_list(des, classes, methods), error = function(e) NULL)
		if (is.null(tasks) || !length(tasks)) NULL else cal_run_tasks(des, classes, methods = methods, pval_only = pval_only, tasks = tasks)
	}
	if (is.null(tab)) return(NULL)
	entry <- cal_plan_entry(design_label)
	tab$scenario <- scenario
	tab$response_type <- response_type
	tab$design <- entry$design
	tab$prob_T <- entry$prob_T
	tab$n <- n
	tab$rep <- rep
	tab
}
