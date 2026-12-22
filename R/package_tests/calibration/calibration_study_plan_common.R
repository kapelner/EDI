# What the published calibration study plans to run, and how far it has got (v1.0.5 TODO-203,
# new_feature_plans/v1_0_5/calibration_class_major_campaign_order.md). Shared by the planner
# (plan_calibration_study.R) and the analysis (analyze_calibration_study.R,
# convergence_calibration_study.R). No EDI needed: the class list is the campaign's roster.csv, written once per
# campaign by build_calibration_study_roster.R (the workflow's `roster` job, from the EDI built at the pinned commit)
# and frozen for the campaign; nothing is committed.
#
# A UNIT is one inference class on one (response type, design, n, effect), with all its procedures
# (they share one fit on the same data, so they are never split). The campaign plan is every unit
# with its screening replicates, sorted class-major:
#   effect (null before the power effects), response type, inference class, design, n.
# A BLOCK is (effect, response type, class): the unit of "finished". Once a block's screening
# replicates are all done its flagged tests get confirmation replicates (replicate numbers above
# CAL_PLAN_CONFIRM_REP0), planned right after the block.
#
# Multiple testing: the screen is Benjamini-Hochberg over every test the whole plan contains
# (m_total, known in advance from the roster); a test enters with its p-value when its unit's
# screening replicates are all done and counts as p = 1 until then, so a flag is never withdrawn
# by later results (cal_bh_q()). The confirmation level is 0.01 / m_total, fixed in advance.

# Kept in sync with calibration_study_common.R (sourcing that needs EDI). There is no design list here: the designs
# (and their sort rank) are the campaign roster's, discovered from the installed EDI by the roster job.
# read.csv() calls in this file go through read_csv_fast(): fread-backed, same
# result as read.csv (R/package_tests/read_csv_fast.R), loaded from the checkout.
if (!exists("read_csv_fast", mode = "function")) local({
	script = sub("^--file=", "", grep("^--file=", commandArgs(FALSE), value = TRUE)[1])
	for (d in c(getwd(), if (!is.na(script)) dirname(script))) {
		top = tryCatch(suppressWarnings(system2("git", c("-C", shQuote(d), "rev-parse", "--show-toplevel"), stdout = TRUE, stderr = FALSE)), error = function(e) character())
		helper = if (length(top)) file.path(top[1], "R", "package_tests", "read_csv_fast.R") else ""
		if (nzchar(helper) && file.exists(helper)) { sys.source(helper, envir = parent.env(environment())); break }
	}
	if (!exists("read_csv_fast", mode = "function")) stop("read_csv_fast.R not found: run from inside the EDI git checkout.", call. = FALSE)
})

CAL_PLAN_RESPONSE_TYPES <- c("continuous", "incidence", "proportion", "count", "ordinal", "survival")
# `real_null` (v1.1.0-TODO-271) is the real-data null wave: real covariates and outcomes from CRAN-hosted trials, the
# assignment redrawn from a design independently of them (calibration_real_null.R, README_real_null.md). It comes
# first, so a campaign's first waves are the real-data null.
CAL_PLAN_EFFECTS <- c("real_null", "null", "power20", "power50", "power80")
# Effects under which the sharp null holds: size and coverage of the null value are gated (analyze_calibration_study.R).
CAL_PLAN_NULL_EFFECTS <- c("real_null", "null")

# The discrete Hodges–Lehmann shift is a lattice target. Its non-null coverage
# is descriptive (v1.0.7-TODO-218). Keep running the full set of replicates.
cal_plan_coverage_report_only <- function(response_type, inf_class, effect) {
	!effect %in% CAL_PLAN_NULL_EFFECTS & inf_class == "InferenceAllSimpleWilcox" &
		response_type %in% c("count", "ordinal")
}

# ---- Real-data null wave (v1.1.0-TODO-271) --------------------------------------------------------------------------
# A real-data unit's design label is "real:<id>:<RedrawDesign>": <id> is a row of calibration_real_null_units.csv (one
# outcome of one catalog trial), <RedrawDesign> the EDI design the assignment is redrawn from. It stands where a
# simulated unit has its design label (keys, ledger, plan.csv, the stats' `design` column), and its n is the outcome's
# own n (roster column n_fixed). The choices below are owner decisions to confirm (PENDING_DECISIONS.md); each is one
# constant here, the dataset list is calibration_real_null_units.csv.
# DECISION-v1.1.0-TODO-271b: outcomes with fewer complete cases are left out of the roster.
CAL_REAL_NULL_MIN_N <- 30L
# DECISION-v1.1.0-TODO-271c: screening replicates per real-data unit (the planner's --real-null-reps default).
CAL_REAL_NULL_REPS <- 500L
# DECISION-v1.1.0-TODO-271d: the exactness check of the randomization tests (redrawn from the wave's own design, so
# exact by construction). "anticonservative": only a size above the binomial band fails (a harness bug); a conservative
# one (e.g. a test of a heavily tied outcome whose randomization distribution is discrete) is reported and passes.
# "two_sided": both sides fail.
CAL_REAL_NULL_EXACT_RULE <- "anticonservative"
CAL_REAL_NULL_EXACT_PROCEDURES <- c("rand", "rand_score")
cal_real_is_label <- function(x) startsWith(as.character(x), "real:")
cal_real_label <- function(id, redraw_design) paste0("real:", id, ":", redraw_design)
# The unit id of a real-data label (NA for any other label).
cal_real_id <- function(x) ifelse(cal_real_is_label(x), sub("^real:([^:]*):.*$", "\\1", x), NA_character_)
# The design the assignment is redrawn from; any other label is returned unchanged (so it can stand in for the design
# wherever a design class is needed, e.g. the registry's convergence expectation).
cal_real_redraw_design <- function(x) ifelse(cal_real_is_label(x), sub("^real:[^:]*:", "", x), x)
CAL_PLAN_CONFIRM_REP0 <- 10000L   # = CAL_STUDY_CONFIRM_REP0
# Which designs are "matched" (the package's KK-matching-capable designs, whose applicable class set is the
# matched-pair one: more, slower classes) is not hand-kept: the roster job records it per design from the installed
# EDI (`des$is_a_kk_matching_capable()`, the predicate the package's own class discovery uses) in the roster's
# `matched` column, and plan.csv carries it on as `family`. cal_plan_set_matched() is called when either is read;
# cal_plan_family() refuses to guess before that.
cal_plan_state <- new.env(parent = emptyenv())
cal_plan_set_matched <- function(designs) assign("matched", unique(as.character(designs)), envir = cal_plan_state)
# Classes whose KK random-effects fits take 4-40 single-core minutes per replicate at n = 1000 on the
# matched designs: fewer replicates (user decision 2026-11-09, release_v1_2_0.md TODO-36).
CAL_PLAN_SLOW_CLASSES <- list(
	count = "InferenceCountKKGLMM",
	ordinal = c("InferenceOrdinalKKCLMM", "InferenceOrdinalKKCLMMCauchit", "InferenceOrdinalKKCLMMCloglog",
		"InferenceOrdinalKKCLMMProbit")
)

cal_plan_family <- function(design_label) {
	matched <- get0("matched", envir = cal_plan_state, inherits = FALSE)
	if (is.null(matched)) stop("matched designs unknown: read the campaign roster (cal_plan_read_roster) or plan.csv first")
	ifelse(design_label %in% matched, "matched", "iid")
}
cal_plan_is_slow <- function(design_label, inf_class) cal_plan_family(design_label) == "matched" & inf_class %in% unlist(CAL_PLAN_SLOW_CLASSES)
cal_plan_design_label <- function(design, prob_T) ifelse(!is.na(prob_T) & abs(prob_T - 0.5) > 1e-9, paste0(design, "@prob_T=", prob_T), design)
cal_plan_key <- function(response_type, design, n, effect, inf_class) paste(response_type, design, n, effect, inf_class, sep = "|")
cal_plan_block <- function(effect, response_type, inf_class) paste(effect, response_type, inf_class, sep = "|")

CAL_PLAN_ROSTER_COLS <- c("response_type", "design", "design_rank", "matched", "inf_class", "n_size", "n_cov", "secs_n50")

# The campaign's roster. Refuses to plan without one (no committed fallback: a stale class list would silently
# drop the classes added since).
cal_plan_read_roster <- function(path) {
	if (is.null(path) || !nzchar(path)) stop("--roster FILE is required: the campaign's roster.csv (build_calibration_study_roster.R)")
	if (!file.exists(path)) stop("class roster not found: ", path, " (build_calibration_study_roster.R writes it in the first wave)")
	r <- read_csv_fast(path, stringsAsFactors = FALSE)
	if (!all(CAL_PLAN_ROSTER_COLS %in% names(r)) || !nrow(r)) stop("class roster ", path, " is empty or lacks columns ", paste(setdiff(CAL_PLAN_ROSTER_COLS, names(r)), collapse = ", "))
	r$matched <- as.logical(r$matched)
	if (anyNA(r$matched)) stop("class roster ", path, ": column `matched` must be TRUE / FALSE")
	cal_plan_set_matched(r$design[r$matched])
	r
}

# The campaign plan: one row per unit, in run order. Columns: response_type, design (label), n,
# effect, inf_class, family, reps (screening replicates), rep_from (1), n_tests (the unit's upper bound
# on tests: size + coverage under the null, coverage away from it; with gate_bias also the null bias tests), n_bias
# (v1.1.0-TODO-323: those bias tests, 0 without gate_bias), secs_n50, key, block, rank.
cal_plan_units <- function(roster, rts = CAL_PLAN_RESPONSE_TYPES, designs = unique(roster$design), ns = c(50L, 200L, 1000L),
		effects = CAL_PLAN_EFFECTS, power_ns = c(50L, 200L), null_reps = 1000L, power_reps = 500L, slow_null_reps = 500L,
		slow_reduced_n = 1000L, slow_power_ns = 50L, real_null_reps = CAL_REAL_NULL_REPS, gate_bias = FALSE) {
	if (!"matched" %in% names(roster) || anyNA(as.logical(roster$matched))) stop("the roster needs a logical `matched` column")
	cal_plan_set_matched(roster$design[as.logical(roster$matched)])
	# Real-data rows (v1.1.0-TODO-271): only effect real_null, at the outcome's own n (n_fixed), whatever --designs / --ns
	# say; simulated rows never get real_null.
	is_real <- cal_real_is_label(roster$design)
	if (!"n_fixed" %in% names(roster)) roster$n_fixed <- NA_integer_
	r <- roster[!is_real & roster$response_type %in% rts & roster$design %in% designs, , drop = FALSE]
	rr <- if ("real_null" %in% effects) roster[is_real & roster$response_type %in% rts & !is.na(roster$n_fixed), , drop = FALSE] else roster[0, , drop = FALSE]
	effects <- setdiff(effects, "real_null")
	if (!nrow(r) && !nrow(rr)) return(NULL)
	g <- expand.grid(i = seq_len(nrow(r)), n = as.integer(ns), effect = effects, stringsAsFactors = FALSE)
	u <- data.frame(response_type = r$response_type[g$i], design = r$design[g$i], design_rank = r$design_rank[g$i], n = g$n, effect = g$effect, inf_class = r$inf_class[g$i],
		n_size = r$n_size[g$i], n_cov = r$n_cov[g$i], n_est_tests = cal_plan_n_est(r)[g$i], secs_n50 = r$secs_n50[g$i], stringsAsFactors = FALSE)
	if (nrow(rr)) u <- rbind(data.frame(response_type = rr$response_type, design = rr$design, design_rank = rr$design_rank,
		n = as.integer(rr$n_fixed), effect = "real_null", inf_class = rr$inf_class, n_size = rr$n_size, n_cov = rr$n_cov,
		n_est_tests = cal_plan_n_est(rr), secs_n50 = rr$secs_n50, stringsAsFactors = FALSE), u)
	slow <- cal_plan_is_slow(u$design, u$inf_class)
	keep <- u$effect %in% CAL_PLAN_NULL_EFFECTS | (!slow & u$n %in% power_ns) | (slow & u$n %in% slow_power_ns)
	u <- u[keep, , drop = FALSE]
	slow <- slow[keep]
	u$family <- cal_plan_family(u$design)
	u$reps <- ifelse(u$effect == "null", as.integer(null_reps), ifelse(u$effect == "real_null", as.integer(real_null_reps), as.integer(power_reps)))
	u$reps[slow & u$effect == "null" & u$n >= slow_reduced_n] <- as.integer(min(null_reps, slow_null_reps))
	u$rep_from <- 1L
	u$n_tests <- ifelse(u$effect %in% CAL_PLAN_NULL_EFFECTS, u$n_size + u$n_cov, u$n_cov)
	u$n_tests[cal_plan_coverage_report_only(u$response_type, u$inf_class, u$effect)] <- 0L
	# v1.1.0-TODO-323: null bias tests (simulated null only; the real-data null's bias is not gated).
	u$n_bias <- if (isTRUE(gate_bias)) ifelse(u$effect == "null", as.integer(u$n_est_tests), 0L) else rep(0L, nrow(u))
	u$n_tests <- u$n_tests + u$n_bias
	u$key <- cal_plan_key(u$response_type, u$design, u$n, u$effect, u$inf_class)
	u$block <- cal_plan_block(u$effect, u$response_type, u$inf_class)
	o <- order(match(u$effect, CAL_PLAN_EFFECTS), cal_rt_rank(u$response_type), u$inf_class, u$design_rank,
		u$design, u$n)
	u <- u[o, , drop = FALSE]
	u$rank <- seq_len(nrow(u))
	rownames(u) <- NULL
	u[c("response_type", "design", "design_rank", "n", "effect", "inf_class", "family", "reps", "rep_from", "n_tests", "n_bias", "secs_n50", "key", "block", "rank")]
}

# Bias tests per (roster row's) class unit (v1.1.0-TODO-323): one per formula, the roster's n_est (rosters from
# v1.1.0-TODO-323 on), else n_size, an upper bound (a class has at most one formula per p-value row).
cal_plan_n_est <- function(roster) if ("n_est" %in% names(roster)) as.integer(roster$n_est) else as.integer(roster$n_size)

# A follow-up's units (plan_calibration_study.R --units, v1.1.0-TODO-323): the listed (response type, design, n, effect,
# class) with their replicates (reps from rep_from), completed from the roster like cal_plan_units() rows, in the file's
# order (its priority). A unit whose class is not in the roster stops the plan.
cal_plan_units_from_file <- function(path, roster, gate_bias = FALSE) {
	f <- read_csv_fast(path, stringsAsFactors = FALSE)
	need <- c("response_type", "design", "n", "effect", "inf_class", "reps")
	if (!all(need %in% names(f))) stop("units file ", path, " lacks columns ", paste(setdiff(need, names(f)), collapse = ", "))
	if (!nrow(f)) return(NULL)
	cal_plan_set_matched(roster$design[as.logical(roster$matched)])
	ri <- match(paste(f$response_type, f$design, f$inf_class), paste(roster$response_type, roster$design, roster$inf_class))
	if (anyNA(ri)) stop("units file ", path, ": not in the roster: ", paste(unique(paste(f$response_type, f$design, f$inf_class)[is.na(ri)]), collapse = "; "))
	r <- roster[ri, , drop = FALSE]
	u <- data.frame(response_type = f$response_type, design = f$design, design_rank = r$design_rank, n = as.integer(f$n), effect = f$effect,
		inf_class = f$inf_class, family = cal_plan_family(f$design), reps = as.integer(f$reps),
		rep_from = if ("rep_from" %in% names(f)) as.integer(f$rep_from) else 1L, stringsAsFactors = FALSE)
	u$n_bias <- if (isTRUE(gate_bias)) ifelse(u$effect == "null", cal_plan_n_est(r), 0L) else rep(0L, nrow(u))
	u$n_tests <- ifelse(u$effect %in% CAL_PLAN_NULL_EFFECTS, r$n_size + r$n_cov, r$n_cov) + u$n_bias
	u$n_tests[cal_plan_coverage_report_only(u$response_type, u$inf_class, u$effect)] <- 0L
	u$secs_n50 <- r$secs_n50
	if ("secs_source" %in% names(r)) u$secs_source <- r$secs_source
	if ("cost_est" %in% names(f)) u$cost_est <- as.numeric(f$cost_est)
	u$key <- cal_plan_key(u$response_type, u$design, u$n, u$effect, u$inf_class)
	u$block <- cal_plan_block(u$effect, u$response_type, u$inf_class)
	u$rank <- seq_len(nrow(u))
	rownames(u) <- NULL
	u
}

# Replicates of a flagged unit's confirmation: --confirm-reps, or the smaller slow-class number.
cal_plan_confirm_reps <- function(design_label, inf_class, confirm_reps = 5000L, slow_confirm_reps = 1000L) {
	ifelse(cal_plan_is_slow(design_label, inf_class), as.integer(slow_confirm_reps), as.integer(confirm_reps))
}

# Number of tests of the whole plan (the m of the screen and of the confirmation level).
cal_plan_m_total <- function(units) if (is.null(units)) 0L else as.integer(sum(units$n_tests))

# Pilot only at the largest planned n of each simulated-null series. Stopping
# there can change its convergence verdict, but that verdict can re-level only
# the largest n, whose tests then contribute p = 1 to the screening family.
cal_plan_early_stop <- function(units, tests, done_by_unit) {
	first_look <- 500L
	pending <- stopped <- rep(FALSE, nrow(units))
	null <- units$effect == "null"
	if (!any(null)) return(list(pending = pending, stopped = stopped))
	largest <- rep(FALSE, nrow(units))
	series <- with(units[null, ], paste(response_type, design, inf_class, sep = "\r"))
	largest[null] <- units$n[null] == ave(units$n[null], series, FUN = max)
	eligible <- which(largest & units$rep_from == 1L & units$reps == 1000L & units$n_tests > 0L)
	if (!length(eligible)) return(list(pending = pending, stopped = stopped))

	# Only use statistics for an exact 1:500 ledger prefix. Aggregated counts
	# cannot reconstruct the first look once any later trial has been merged.
	completed <- vapply(units$key[eligible], function(key) {
		reps <- done_by_unit[[key]]
		if (any(reps > first_look)) return(NA)
		all(seq_len(first_look) %in% reps)
	}, logical(1L))
	pending[eligible[completed %in% FALSE]] <- TRUE
	ready <- eligible[completed %in% TRUE]
	if (!length(ready) || is.null(tests) || !nrow(tests)) return(list(pending = pending, stopped = stopped))

	tests <- tests[tests$stage == "screen" & tests$effect_label == "null", , drop = FALSE]
	keys <- with(tests, cal_plan_key(response_type, cal_plan_design_label(design, prob_T), n_nominal, effect_label, inf_class))
	rows <- split(seq_len(nrow(tests)), keys)
	for (i in ready) {
		look <- tests[rows[[units$key[i]]], , drop = FALSE]
		if (!nrow(look) || anyNA(look[c("reps", "n_p", "n_ci", "rej", "cov")]) ||
				any(look$reps != first_look) || anyDuplicated(look[c("formula", "inf_procedure")])) next
		# The frozen roster counts all eligible tests. Zero finite results do not
		# distinguish unsupported tests from eligible tests that failed to run.
		# Require the full planned count before treating the remaining slots as unsupported.
		finite <- c(look$n_p, look$n_ci)
		adverse <- c(look$rej, look$n_ci - look$cov)
		observed <- finite > 0L
		if (sum(observed) != units$n_tests[i] || any(finite[observed] < first_look / 2) ||
				any(finite < 0L | finite > first_look | adverse < 0L | adverse > finite)) next
		# The nominal 5% adverse-rate bound also covers a later, tighter rate gate.
		stopped[i] <- all(adverse[observed] / finite[observed] <= 0.045)
	}
	list(pending = pending, stopped = stopped)
}

# Largest planned n per null / non-null effect group (the "campaign's largest n" of the gate's unknown-rate rule and of the
# bias flag: fixed by the plan, not by how far the campaign has got).
cal_plan_largest_n <- function(units, null) {
	u <- units[(units$effect == "null") == null, ]
	if (nrow(u)) max(u$n) else -Inf
}

# Benjamini-Hochberg q-values of the p-values of the tests that have run, as if every one of the
# m_total tests of the plan were in the family and the others had p = 1. BH is monotone in the
# p-values, and a p = 1 test is never rejected, so a test flagged at any interim state is
# flagged at every later one. m_total = NULL (or below the number of tests that have run): the family is the
# tests that have run.
cal_bh_q <- function(p, m_total = NULL) {
	if (!length(p)) return(numeric())
	m <- max(if (is.null(m_total) || !is.finite(m_total)) length(p) else m_total, length(p))
	stats::p.adjust(p, method = "BH", n = m)
}

# Screening progress per unit: replicates done (the most any of the unit's rows has), and whether
# that reaches the plan. `tests`: the campaign's tests table (cal_stats_prepare()'d).
cal_unit_progress <- function(units, tests, stage = "screen") {
	units$reps_done <- 0
	if (is.null(tests) || !nrow(tests)) { units$done <- rep(FALSE, nrow(units)); return(units) }
	tests <- tests[tests$stage == stage, , drop = FALSE]
	if (nrow(tests)) {
		k <- cal_plan_key(tests$response_type, cal_plan_design_label(tests$design, tests$prob_T), tests$n_nominal, tests$effect_label, tests$inf_class)
		mx <- tapply(tests$reps, k, max)
		hit <- units$key %in% names(mx)
		units$reps_done[hit] <- as.numeric(mx[units$key[hit]])
	}
	units$done <- units$reps_done >= units$reps
	units
}

# Status of each class, separately for the null effect and for the power effects ("phase": the plan runs all null
# units before any power unit): "not started", "in progress" or "complete" (every screening unit of the class in that
# phase has all its replicates). One row per (response type, class) with null_status, nonnull_status and the overall
# status (complete when both are; not started when both are).
cal_class_progress <- function(units_progress) {
	phase <- ifelse(units_progress$effect %in% CAL_PLAN_NULL_EFFECTS, "null", "nonnull")   # the real-data null counts as null
	g <- paste(units_progress$response_type, units_progress$inf_class, sep = "|")
	first <- !duplicated(g)
	out <- units_progress[first, c("response_type", "inf_class")]
	f <- factor(g, levels = g[first])
	out$units <- as.integer(tapply(rep(1L, nrow(units_progress)), f, sum))
	out$units_done <- as.integer(tapply(units_progress$done, f, sum))
	st <- function(ph) {
		ix <- phase == ph
		if (!any(ix)) return(rep("none planned", nrow(out)))
		n <- tapply(rep(1L, sum(ix)), factor(g[ix], levels = levels(f)), sum)
		d <- tapply(units_progress$done[ix], factor(g[ix], levels = levels(f)), sum)
		s <- tapply(units_progress$reps_done[ix] > 0, factor(g[ix], levels = levels(f)), sum)
		ifelse(is.na(n), "none planned", ifelse(d >= n, "complete", ifelse(s > 0, "in progress", "not started")))
	}
	out$null_status <- unname(st("null"))
	out$nonnull_status <- unname(st("nonnull"))
	all_of <- function(v) function(a, b) (a == v | a == "none planned") & (b == v | b == "none planned")
	out$status <- ifelse(all_of("complete")(out$null_status, out$nonnull_status), "complete",
		ifelse(all_of("not started")(out$null_status, out$nonnull_status), "not started", "in progress"))
	out <- out[order(cal_rt_rank(out$response_type), out$inf_class), ]
	rownames(out) <- NULL
	out
}
