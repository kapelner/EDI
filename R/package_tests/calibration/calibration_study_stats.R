# Mergeable sufficient statistics for the published calibration study
# (release_v1_2_0.md TODO-36). A campaign is ~800k replicates and ~40M result rows;
# no step ever re-reads them. Each shard reduces its own rows to per-cell counts
# and sums (cal_stats_from_rows), the publish step adds a wave's shards to the
# campaign's running totals (cal_stats_merge), and analyze_calibration_study.R
# works on the totals alone. No EDI needed.
#
# Two tables, both keyed by the cell plus effect_label:
#   tests  per (cell, inf_procedure): reps, n_p, rej (p < 0.05), rej10 (p < 0.10), n_ci,
#          cov (CI holds estimand_true; n_ci counts finite CIs with a known estimand_true), cdf_<u> = #{p <= u} at CAL_STATS_U
#          (the p-value calibration curve), fit_secs; and (v1.1.0-TODO-323, shards from that commit on) n_se, sum_se,
#          sum_se2: count, sum and sum of squares of the CI-width-implied standard error (b - a) / (2 z_0.975) over the
#          finite CIs of positive width (no estimand_true needed), for the convergence study's SE-ratio. Stats written
#          before those columns lack them: every reader treats them as optional (absent = the SE-ratio is skipped).
#   est    per estimand cell (no inf_procedure; one beta_T_hat per replicate): reps, n_est
#          (finite), n_below / n_above (beta_T_hat below / above estimand_true: a
#          sign test of median-unbiasedness, which unlike a median merges), sum_d,
#          sum_d2 (d = beta_T_hat - estimand_true), null_value, estimand_true.

# stage: "screen" (replicates 1..9999) or "confirm" (the two-stage gate's fresh
# replicates, CAL_STUDY_CONFIRM_REP0 + 1 on): kept apart so a confirmation is
# judged on its new replicates alone.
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

CAL_STATS_CELL <- c("response_type", "design", "prob_T", "inf_class", "formula", "n", "n_nominal", "effect_label", "stage")
CAL_STATS_Z975 <- stats::qnorm(0.975)
# Columns a shard from v1.1.0-TODO-323 on adds to tests (absent in older stats; cal_stats_merge keeps a total NA when
# any part lacks them, so a partial sum is never mistaken for a complete one).
CAL_STATS_OPTIONAL_TESTS <- c("n_se", "sum_se", "sum_se2")
# The warning-kind columns (v1.1.0-TODO-327) are optional in both tables the same way: CAL_WARN_STATS_COLS below.
# Warning kinds (v1.1.0-TODO-327). cal_run_tasks() records each row's warning keys per phase (warn_est, warn_ci,
# warn_pval: the warning's class, or "simpleWarning:<message key>"; calibration_fast_tier_common.R). The statistics
# count, per cell, the rows with each kind (cal_warning_kind(), first matching rule wins):
#   refusal            the class refused the procedure on purpose (edi_unsupported_procedure and the *_refused /
#                      *unsupported* classes): documented behaviour, also visible as status "unsupported".
#   covariate_dropped  the fit dropped covariates beyond plain collinearity and refit (edi_covariate_dropped_warning,
#                      including the treatment-only fallback; edi_no_covariates_left_warning).
#   procedure_fallback the procedure handed back another procedure's result (edi_lik_ci_wald_fallback, ...).
#   boundary           the MLE is on or near the parameter-space boundary: separation, perfect prediction, fitted
#                      probabilities 0 or 1, an infinite / non-finite / diverged coefficient, treatment not identified.
#   nonconvergence     an optimizer or root finder did not converge, or a singular Hessian.
#   unavailable        the procedure returned NA and said why (edi_procedure_na_warning and its subclasses, ...).
#   other              anything else.
# Model-changing kinds (CAL_WARN_MODEL_CHANGING) are the ones the summary flags when they occur in more than
# CAL_WARN_FLAG_SHARE of a cell's rows (owner decisions DECISION-v1.1.0-TODO-327a / 327b, PENDING_DECISIONS.md). Report only.
# Stats columns: warn_any (rows with any warning) and warn_<kind>, in tests (rows of the cell and procedure, any
# phase) and est (replicates of the estimand cell, estimate phase). Optional, like the SE columns: stats from rows
# without warning columns lack them, and every reader treats absent (or a merged NA) as "not reported".
CAL_WARN_KINDS <- c("refusal", "covariate_dropped", "procedure_fallback", "boundary", "nonconvergence", "unavailable", "other")
CAL_WARN_MODEL_CHANGING <- c("covariate_dropped", "boundary", "nonconvergence")
CAL_WARN_FLAG_SHARE <- 0.05
CAL_WARN_ROW_COLS <- c("warn_est", "warn_ci", "warn_pval")
CAL_WARN_STATS_COLS <- c("warn_any", paste0("warn_", CAL_WARN_KINDS))
CAL_WARN_KIND_RULES <- list(
	refusal = "unsupported|refused|not_supported",
	covariate_dropped = "^edi_covariate_dropped_warning$|^edi_no_covariates_left_warning$|covariate.*dropped|dropped_covariate",
	procedure_fallback = "fallback",
	boundary = paste0("boundary|separation|perfect_predictor|not_identified|diverged|not_finite|infinite|",
		"numerically_|converged_before"),
	nonconvergence = "converg|iteration|maxit|hessian|positive_definite|singular",
	unavailable = "unavailable|_na_warning|nonestimable|not_reached|nonfinite|non_finite"
)
# Keys whose name would match the wrong rule, classified by name first.
CAL_WARN_KIND_EXACT <- c(
	edi_bootstrap_bca_boundary_warning = "unavailable",  # the BCa tail sits on the bootstrap draws' edge: NA result, not a fit boundary
	edi_bootstrap_bca_unstable_warning = "unavailable",
	edi_kk_strat_cox_ivwc_reservoir_dropped_warning = "procedure_fallback"  # the matched-pair estimate alone
)
# Kind of each warning key (vectorised).
cal_warning_kind <- function(key) {
	key <- tolower(as.character(key))
	out <- rep("other", length(key))
	exact <- unname(CAL_WARN_KIND_EXACT[key])
	done <- !is.na(exact)
	out[done] <- exact[done]
	for (kind in names(CAL_WARN_KIND_RULES)) {
		hit <- !done & grepl(CAL_WARN_KIND_RULES[[kind]], key)
		out[hit] <- kind
		done <- done | hit
	}
	out
}
# Per row: a logical matrix (rows x CAL_WARN_KINDS) of the kinds among the keys in `cols` of `d`, or NULL when `d`
# lacks those columns (rows from before v1.1.0-TODO-327).
cal_warn_row_kinds <- function(d, cols = CAL_WARN_ROW_COLS) {
	if (!all(cols %in% names(d))) return(NULL)
	txt <- do.call(paste, c(lapply(d[cols], function(v) { v <- as.character(v); v[is.na(v)] <- ""; v }), sep = "|"))
	m <- matrix(FALSE, nrow(d), length(CAL_WARN_KINDS), dimnames = list(NULL, CAL_WARN_KINDS))
	keys <- strsplit(txt, "|", fixed = TRUE)
	for (i in seq_along(keys)) {
		k <- keys[[i]][nzchar(keys[[i]])]
		if (length(k)) m[i, unique(cal_warning_kind(k))] <- TRUE
	}
	m
}
cal_warn_counts <- function(m) {
	if (is.null(m)) return(NULL)
	c(warn_any = sum(rowSums(m) > 0), stats::setNames(colSums(m), paste0("warn_", colnames(m))))
}
# Per cell row of a tests / est table: the model-changing kinds whose share of `reps` exceeds `share`, as one
# "kind (k/reps)" string ("" when none or not reported).
cal_warn_flags <- function(d, share = CAL_WARN_FLAG_SHARE, kinds = CAL_WARN_MODEL_CHANGING) {
	out <- rep("", nrow(d))
	reps <- as.numeric(d$reps)
	for (kind in kinds) {
		col <- paste0("warn_", kind)
		if (!(col %in% names(d))) next
		k <- as.numeric(d[[col]])
		hit <- !is.na(k) & !is.na(reps) & reps > 0 & k / reps > share
		lab <- sprintf("%s (%d/%d)", kind, as.integer(k), as.integer(reps))
		out[hit] <- ifelse(nzchar(out[hit]), paste(out[hit], lab[hit], sep = "; "), lab[hit])
	}
	out
}
CAL_STATS_U <- c(0.001, 0.005, 0.01, 0.025, 0.05, 0.1, 0.2, 0.3, 0.4, 0.5, 0.6, 0.7, 0.8, 0.9)
cal_stats_u_cols <- function() sprintf("cdf_%s", format(CAL_STATS_U, scientific = FALSE, drop0trailing = TRUE))

cal_stats_prepare <- function(d) {
	# No table yet (cal_stats_read() of a missing file, e.g. a first wave whose every shard stepped aside for a
	# nightly run): pass the NULL through, so callers' "No results yet" checks see it (run 43720849531 crashed here).
	if (is.null(d)) return(NULL)
	d$formula[is.na(d$formula)] <- ""
	if (!("prob_T" %in% names(d))) d$prob_T <- 0.5
	d$prob_T[is.na(d$prob_T)] <- 0.5
	if (!("effect_label" %in% names(d))) d$effect_label <- "null"
	if (!("n_nominal" %in% names(d))) d$n_nominal <- d$n
	if (!("stage" %in% names(d))) d$stage <- rep("screen", nrow(d))
	d$stage[is.na(d$stage)] <- "screen"
	d
}

# What coverage and bias are measured against: estimand_true (the null value under
# the null, the truth table's value at a power effect, NA where it has none);
# rows written before that column existed fall back to the null value.
cal_stats_target <- function(d) if ("estimand_true" %in% names(d)) d$estimand_true else d$null_value

cal_stats_from_rows <- function(d) {
	d <- cal_stats_prepare(d)
	ucols <- cal_stats_u_cols()
	tkey <- do.call(paste, c(d[c(CAL_STATS_CELL, "inf_procedure")], sep = "\r"))
	tests <- do.call(rbind, lapply(split(seq_len(nrow(d)), tkey), function(idx) {
		x <- d[idx, ]
		p <- x$pval[is.finite(x$pval)]
		target <- cal_stats_target(x)
		fin_ci <- is.finite(x$ci_beta_T_a) & is.finite(x$ci_beta_T_b) & is.finite(target)
		cdf <- vapply(CAL_STATS_U, function(u) sum(p <= u), numeric(1L))
		# CI-width-implied SE (v1.1.0-TODO-323): exact for a Wald interval, a width summary for the others.
		se <- (x$ci_beta_T_b - x$ci_beta_T_a) / (2 * CAL_STATS_Z975)
		se <- se[is.finite(se) & se > 0]
		out <- data.frame(x[1L, c(CAL_STATS_CELL, "inf_procedure")], reps = nrow(x), n_p = length(p), rej = sum(p < 0.05),
			rej10 = sum(p < 0.10), n_ci = sum(fin_ci),
			cov = sum(fin_ci & x$ci_beta_T_a <= target & target <= x$ci_beta_T_b, na.rm = TRUE),
			fit_secs = sum(x$fit_secs, na.rm = TRUE), stringsAsFactors = FALSE)
		out[ucols] <- as.list(cdf)
		out$n_se <- length(se); out$sum_se <- sum(se); out$sum_se2 <- sum(se^2)
		# Warning kinds (v1.1.0-TODO-327), any phase; only when the rows recorded warnings.
		wc <- cal_warn_counts(cal_warn_row_kinds(x))
		if (!is.null(wc)) out[names(wc)] <- as.list(wc)
		out
	}))
	ekey <- do.call(paste, c(d[CAL_STATS_CELL], sep = "\r"))
	est <- do.call(rbind, lapply(split(seq_len(nrow(d)), ekey), function(idx) {
		x <- d[idx, ]
		x <- x[order(!is.finite(x$beta_T_hat)), ]
		x <- x[!duplicated(x$rep), ]
		target <- cal_stats_target(x)
		dev <- x$beta_T_hat - target
		f <- is.finite(dev)
		out <- data.frame(x[1L, CAL_STATS_CELL], reps = nrow(x), n_est = sum(f), n_below = sum(dev[f] < 0),
			n_above = sum(dev[f] > 0), sum_d = sum(dev[f]), sum_d2 = sum(dev[f]^2),
			null_value = x$null_value[which(is.finite(x$null_value))[1L]],
			estimand_true = target[which(is.finite(target))[1L]], stringsAsFactors = FALSE)
		# Warning kinds of the estimate phase (v1.1.0-TODO-327), one per replicate (the row kept above).
		wc <- cal_warn_counts(cal_warn_row_kinds(x, "warn_est"))
		if (!is.null(wc)) out[names(wc)] <- as.list(wc)
		out
	}))
	rownames(tests) <- NULL
	rownames(est) <- NULL
	list(tests = tests, est = est)
}

# Adds tables of the same kind (NULLs allowed); sums every count / sum column,
# keeps the first null_value / estimand_true (constant within a cell). A column only some tables have (the optional
# SE columns, CAL_STATS_OPTIONAL_TESTS: a campaign's old totals plus shards from a newer commit) is NA in the others,
# and its total is NA wherever any part lacked it.
cal_stats_merge <- function(tabs, kind) {
	tabs <- Filter(function(x) !is.null(x) && nrow(x), tabs)
	if (!length(tabs)) return(NULL)
	tabs <- lapply(tabs, cal_stats_prepare)
	cols <- unique(unlist(lapply(tabs, names)))
	partial <- character()
	for (i in seq_along(tabs)) for (col in setdiff(cols, names(tabs[[i]]))) {
		tabs[[i]][[col]] <- rep(NA_real_, nrow(tabs[[i]]))
		partial <- union(partial, col)
	}
	all <- do.call(rbind, lapply(tabs, function(x) x[cols]))
	keys <- if (identical(kind, "tests")) c(CAL_STATS_CELL, "inf_procedure") else CAL_STATS_CELL
	const <- intersect(c("null_value", "estimand_true"), names(all))
	num <- setdiff(names(all), c(keys, const))
	k <- do.call(paste, c(all[keys], sep = "\r"))
	first <- !duplicated(k)
	out <- all[first, c(keys, const), drop = FALSE]
	g <- factor(k, levels = k[first])
	for (col in num) out[[col]] <- as.numeric(tapply(all[[col]], g, sum, na.rm = !(col %in% partial)))
	rownames(out) <- NULL
	out
}

cal_stats_read <- function(path) {
	if (!file.exists(path)) return(NULL)
	read_csv_fast(path, stringsAsFactors = FALSE, colClasses = c(formula = "character"), check.names = FALSE)
}
cal_stats_write <- function(x, path) {
	con <- gzfile(path, "w")
	on.exit(close(con))
	utils::write.csv(x, con, row.names = FALSE)
}

# Rate-derived level of the gate (v1.0.5 TODO-200, new_feature_plans/
# v1_0_5/calibration_rate_derived_gate.md; replaces TODO-192's step schedule). The level a
# cell is tested against comes from the procedure's regime (inference_procedure_regime.R)
# and the registry's expected order a of its size error (inference_convergence_expectation()):
#   finite-sample procedures (exact, rand, rand_score): size 0.05, coverage 0.95 at every n_eff.
#   asymptotic, known order a > 0: size min(CAL_GATE_CAP, 0.05 + c_a * n_eff^-a), coverage
#     1 - that, with c_a = (CAP - 0.05) * N_CAP^a, i.e. the level is the cap up to
#     n_eff = N_CAP and 0.05 + (CAP - 0.05) * (N_CAP / n_eff)^a beyond.
#   unknown order (NA or basis "unknown"): the cap at every n below the campaign's largest n,
#     the a = 1 level at it ("rate unknown: open a TODO to establish it").
#   expected order 0 (O(1) design mismatch): the a = 1 level, one-sided: only the
#     anticonservative side can fail (the size and coverage tests already are one-sided);
#     conservative results are reported, never failed.
# CAL_GATE_CAP and CAL_GATE_N_CAP are the only two constants (owner, 2026-11-10).
CAL_GATE_CAP <- 0.10
CAL_GATE_N_CAP <- 50
CAL_GATE_NOMINAL <- c(size = 0.05, coverage = 0.95)
# Bias flag (reported in every campaign): |bias| / SD above this at the campaign's largest n.
CAL_GATE_BIAS_SD_FLAG <- 0.1

# Bias gate (v1.1.0-TODO-323, owner request 2026-12-15; analyze_calibration_study.R --gate-bias, on in campaigns whose
# campaign.env has GATE_BIAS=1). Nominal: bias 0. The tolerance is on the standardized bias |bias| / SD (SD = the
# estimate's own Monte Carlo SD at that n) and is derived from the size level, so the two gates are one rule:
#   tol(n_eff) = the standardized bias delta that alone makes a two-sided 5% Wald test reject at the cell's size level,
#                Phi(-z + delta) + Phi(-z - delta) = cal_gate_size_level(n_eff, a), z = qnorm(0.975), with a = 2 b - 1
#                for the registry's bias order b.
# Why 2 b - 1: a bias O(n^-b) is O(n^(1/2 - b)) in SD units, and a Wald test's size excess from a standardized bias delta
# is about z phi(z) delta^2, so O(n^(1 - 2 b)). A regular estimator (b = 1) then gets the a = 1 size level: delta = 0.66
# at n_eff <= 50 (the 0.10 cap), 0.33 at 200, 0.15 at 1000. Rules, as for size (cal_gate_bias_levels()):
#   bias order Inf (unbiased by construction): tol 0 at every n (rule "finite");
#   unknown order: the cap below the campaign's largest n, the b = 1 level at it ("unknown");
#   b <= 1/2 (a <= 0): the cap at every n ("cap");
#   a `slower` bias convergence verdict at the cell's largest n: tol 0 (rule "rate_check", analyze_calibration_study.R).
# Test: H0 |bias| <= tol * SD, p = Phi(-(|b| - tol SD) / SE) + Phi(-(|b| + tol SD) / SE), SE = SD / sqrt(n_est): the
# exact normal p-value at the boundary |bias| = tol SD (with tol = 0 the two-sided z-test). Null cells only: at a power
# effect the truth is itself a Monte Carlo estimate (calibrate_study_truths.R, mc_sd about 0.016), larger than an
# O(1/n) bias at n = 1000, so those cells stay reported (bias_sd_large_n), not gated.
cal_gate_bias_delta <- function(size_level) {
	z <- stats::qnorm(0.975)
	vapply(size_level, function(l) {
		if (!is.finite(l) || l <= CAL_GATE_NOMINAL[["size"]]) return(0)
		f <- function(d) stats::pnorm(-z + d) + stats::pnorm(-z - d) - l
		stats::uniroot(f, c(0, 10), tol = 1e-10)$root
	}, numeric(1L))
}
# Tolerance and rule per element: `order` the registry's bias order (NA unknown), `basis` its basis.
cal_gate_bias_levels <- function(order, basis, n_eff, at_largest_n) {
	order <- as.numeric(order)
	unk <- is.na(order) | basis %in% "unknown"
	fin <- !unk & is.infinite(order)
	a <- ifelse(unk, ifelse(at_largest_n, 1, 0), ifelse(fin, Inf, 2 * order - 1))
	lvl <- ifelse(fin, CAL_GATE_NOMINAL[["size"]], cal_gate_size_level(n_eff, pmax(a, 0)))
	tol <- cal_gate_bias_delta(lvl)
	rule <- ifelse(fin, "finite", ifelse(unk, "unknown", ifelse(lvl >= CAL_GATE_CAP, "cap", "rate")))
	data.frame(rule = rule, bias_tol = tol, stringsAsFactors = FALSE)
}
# p-value of H0 |bias| <= tol * sd (see above).
cal_gate_bias_p <- function(bias, sd, n_est, tol) {
	se <- sd / sqrt(n_est)
	ifelse(is.finite(bias) & is.finite(se) & se > 0,
		stats::pnorm(-(abs(bias) - tol * sd) / se) + stats::pnorm(-(abs(bias) + tol * sd) / se), NA_real_)
}

# Low yield (v1.0.7-TODO-219). A cell is tested only on its finite results (analyze_calibration_study.R's MIN_FINITE),
# so a cell whose p-values or CIs are NA in most replicates used to drop out of the gate unseen. A cell with at least
# CAL_GATE_MIN_YIELD_REPS replicates is LOW YIELD when the share of replicates with a finite p-value (yield_p), or with a
# finite CI (yield_ci; not for the p-value-only procedures, nor for power cells, where a class with no true estimand has
# no coverage), is below CAL_GATE_MIN_YIELD. Reported as its own failure kind; whether it also counts in the gate is
# analyze_calibration_study.R's --gate-yield (owner decision DECISION-v1.0.7-TODO-219, PENDING_DECISIONS.md).
CAL_GATE_MIN_YIELD <- 0.5
CAL_GATE_MIN_YIELD_REPS <- 30L
# Kept in sync with CAL_STUDY_TIER1_PVAL_ONLY (calibration_study_common.R, which needs EDI; this file does not).
CAL_GATE_PVAL_ONLY_PROCEDURES <- c("rand", "rand_score")

# Yield columns of a null (ci_side = TRUE) or power (ci_side = FALSE) cell table with reps, n_p, n_ci, inf_procedure:
# yield_p, yield_ci (NA where not judged), low_yield and low_yield_side ("p-value", "CI", "p-value and CI" or "").
cal_gate_low_yield <- function(d, floor = CAL_GATE_MIN_YIELD, min_reps = CAL_GATE_MIN_YIELD_REPS, ci_side = TRUE) {
	reps <- as.numeric(d$reps)
	yield_p <- ifelse(reps > 0, as.numeric(d$n_p) / reps, NA_real_)
	judge_ci <- isTRUE(ci_side) & !(d$inf_procedure %in% CAL_GATE_PVAL_ONLY_PROCEDURES)
	yield_ci <- ifelse(judge_ci & reps > 0, as.numeric(d$n_ci) / reps, NA_real_)
	enough <- !is.na(reps) & reps >= min_reps
	low_p <- enough & !is.na(yield_p) & yield_p < floor
	low_ci <- enough & !is.na(yield_ci) & yield_ci < floor
	data.frame(yield_p = yield_p, yield_ci = yield_ci, low_yield = low_p | low_ci,
		low_yield_side = ifelse(low_p & low_ci, "p-value and CI", ifelse(low_p, "p-value", ifelse(low_ci, "CI", ""))),
		stringsAsFactors = FALSE)
}

# Size level for effective n `n_eff` and order `a` (vectorised); the coverage level is 1 minus it.
cal_gate_size_level <- function(n_eff, a) {
	pmin(CAL_GATE_CAP, CAL_GATE_NOMINAL[["size"]] + (CAL_GATE_CAP - CAL_GATE_NOMINAL[["size"]]) * (CAL_GATE_N_CAP / n_eff)^a)
}

# Regime of each procedure label, from the registry (EDI_INFERENCE_PROCEDURE_REGIME,
# sourced from the checkout by the scripts that gate). A label it does not know stops
# the gate: never silently strict or lax. A variant label (EDI_INFERENCE_PROCEDURE_VARIANTS,
# e.g. rand_score, v1.1.0-TODO-269) takes its sentinel's regime.
cal_gate_regime <- function(procedure, regimes = EDI_INFERENCE_PROCEDURE_REGIME) {
	procedure <- as.character(procedure)
	base <- if (exists("inference_procedure_base_label", mode = "function")) inference_procedure_base_label(procedure) else procedure
	regime <- unname(regimes[base])
	unknown <- unique(procedure[is.na(regime)])
	if (length(unknown)) stop(sprintf(
		"calibration gate: procedure(s) [%s] have no regime in inference_procedure_regime.R; add them to EDI_INFERENCE_PROCEDURE_REGIME",
		paste(unknown, collapse = ", ")), call. = FALSE)
	regime
}

# Levels the gate tests each element against: a data.frame(regime, rule, size, coverage).
# `order` is the registry's expected order of the size error (NA when unknown), `basis` its
# basis, `n_eff` the nominal effective n, `at_largest_n` whether the element sits at the
# campaign's largest n (only the unknown rule looks at it). `rule` says which branch set
# the level: finite, rate (level below the cap), cap (level at the cap), unknown, mismatch.
cal_gate_levels <- function(regime, order, basis, n_eff, at_largest_n) {
	order <- as.numeric(order)
	unk <- regime != "finite_sample" & (is.na(order) | basis %in% "unknown")
	mism <- regime != "finite_sample" & !unk & order == 0
	a <- ifelse(unk, ifelse(at_largest_n, 1, 0), ifelse(mism, 1, order))
	size <- cal_gate_size_level(n_eff, a)
	rule <- ifelse(unk, "unknown", ifelse(mism, "mismatch", ifelse(size >= CAL_GATE_CAP, "cap", "rate")))
	fin <- regime == "finite_sample"
	cov <- 1 - size
	size[fin] <- CAL_GATE_NOMINAL[["size"]]
	cov[fin] <- CAL_GATE_NOMINAL[["coverage"]]
	rule[fin] <- "finite"
	data.frame(regime = regime, rule = rule, size = size, coverage = cov, stringsAsFactors = FALSE)
}

# Display order of response types in the published tables and figures (owner,
# 2026-11-09). Not CAL_RESPONSE_TYPES: its order sets cal_study_rt_index() and
# so the seeds. Unknown types sort last, alphabetically.
CAL_STUDY_RT_DISPLAY_ORDER <- c("continuous", "incidence", "count", "proportion", "survival", "ordinal")
cal_rt_rank <- function(rt) {
	r <- match(rt, CAL_STUDY_RT_DISPLAY_ORDER)
	ifelse(is.na(r), length(CAL_STUDY_RT_DISPLAY_ORDER) + rank(rt, ties.method = "min"), r)
}
