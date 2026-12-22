# v1.1.0-TODO-294 plan TODO-25 (hc_sandwich_standard_errors_all_classes.md): the calibration gate for
# edi_asymp(variance = "auto") resolving to "robust". Null size of the model-based and the robust (Kent 1982 / Boos
# 1992) score and likelihood-ratio tests per class, at n = 50 and 200, formulas ~ 1 and ~ ., on the calibration
# study's data (calibration_study_common.R: p = 5 covariates, the class's CAL_DGP_BY_CLASS response model, effect 0,
# DesignFixedBernoulli at prob_T = 0.5). Replicates run rep-outer, so every cell has the same count when the time box
# ends the run; rows are appended to the output CSV as they finish. Single process, no parallel workers.
#
# Usage (from the checkout, against load_all(compile = FALSE) or the installed EDI):
#   Rscript R/package_tests/calibration/robust_likelihood_variance_calibration.R --out <dir> [--reps 1000]
#     [--secs 9900] [--load-all 1] [--classes InferenceCountZeroInflatedNegBin,...]
# --classes restricts the run to the listed classes (each also needs a CAL_DGP_BY_CLASS model); v1.1.0-TODO-25 added
# InferenceCountZeroInflatedNegBin, which is not in the default list (its robust tests came after the 2026-12-16 run).
# Analysis: summarize_robust_likelihood_variance_calibration() at the bottom (--summarize 1 --out <dir>).
args = commandArgs(trailingOnly = TRUE)
opt = function(name, default) { i = match(paste0("--", name), args); if (is.na(i)) default else args[[i + 1L]] }
out_dir = opt("out", NA); stopifnot(!is.na(out_dir)); dir.create(out_dir, showWarnings = FALSE, recursive = TRUE)
repo = system2("git", c("rev-parse", "--show-toplevel"), stdout = TRUE)
script_dir = file.path(repo, "R", "package_tests", "calibration")
CLASSES = list(  # most-used first
	ordinal = c("InferenceOrdinalPropOddsRegr"),
	survival = c("InferenceSurvivalWeibullRegr", "InferenceSurvivalCoxPHRegr"),
	proportion = c("InferencePropBetaRegr"),
	count = c("InferenceCountZeroInflatedPoisson", "InferenceCountHurdleNegBin"),
	ordinal = c("InferenceOrdinalOrderedProbitRegr", "InferenceOrdinalCloglogRegr", "InferenceOrdinalAdjCatLogitRegr",
		"InferenceOrdinalContRatioRegr", "InferenceOrdinalCauchitRegr", "InferenceOrdinalStereotypeLogitRegr"),
	proportion = c("InferencePropZeroOneInflatedBetaRegr"),
	survival = c("InferenceSurvivalStratCoxPHRegr")
)
only = opt("classes", NA)
if (!is.na(only)) {
	only = strsplit(only, ",", fixed = TRUE)[[1L]]
	extra = setdiff(only, unlist(CLASSES, use.names = FALSE))
	CLASSES = lapply(CLASSES, intersect, only)
	if ("InferenceCountZeroInflatedNegBin" %in% extra) CLASSES = c(CLASSES, list(count = "InferenceCountZeroInflatedNegBin"))
	CLASSES = CLASSES[lengths(CLASSES) > 0L]
}
NS = c(50L, 200L)
FORMULAS = list("~1" = ~ 1, "~." = ~ .)
TESTS = c("score", "lik_ratio")

summarize_robust_likelihood_variance_calibration = function(d) {
	d = d[is.finite(d$pval), ]
	key = interaction(d$inf_class, d$n, d$formula, d$test, d$variance, drop = TRUE, sep = "|")
	s = do.call(rbind, lapply(split(d, key), function(x) data.frame(inf_class = x$inf_class[1], n = x$n[1], formula = x$formula[1],
		test = x$test[1], variance = x$variance[1], reps = nrow(x), size = mean(x$pval <= 0.05),
		mc_se = sqrt(mean(x$pval <= 0.05) * (1 - mean(x$pval <= 0.05)) / nrow(x)),
		fallback_share = mean(x$fallback), stringsAsFactors = FALSE)))
	# the calibration study's gate level (calibration_study_stats.R, order a = 1): 0.10 at n_eff <= 50,
	# 0.05 + 0.05 * 50 / n beyond; a cell fails when the one-sided 95% Clopper-Pearson lower bound exceeds it
	s$level = pmin(0.10, 0.05 + 0.05 * (50 / s$n))
	s$cp_lower = stats::qbeta(0.05, round(s$size * s$reps), round((1 - s$size) * s$reps) + 1)
	s$cp_lower[round(s$size * s$reps) == 0] = 0
	s$pass = s$cp_lower <= s$level
	s[order(s$inf_class, s$test, s$variance, s$n, s$formula), ]
}

if (identical(opt("summarize", "0"), "1")) {
	d = read.csv(file.path(out_dir, "rows.csv"), stringsAsFactors = FALSE)
	s = summarize_robust_likelihood_variance_calibration(d)
	write.csv(s, file.path(out_dir, "summary.csv"), row.names = FALSE)
	print(s, row.names = FALSE)
	quit(save = "no")
}

if (identical(opt("load-all", "1"), "1")) {
	suppressMessages(pkgload::load_all(file.path(repo, "R", "EDI"), compile = FALSE, quiet = TRUE))
} else suppressMessages(library(EDI))
suppressMessages(source(file.path(script_dir, "calibration_study_common.R")))
R_max = as.integer(opt("reps", "1000")); secs = as.numeric(opt("secs", "9900")); t_start = proc.time()[["elapsed"]]
rows_path = file.path(out_dir, "rows.csv")
cols = c("rep", "n", "response_type", "inf_class", "formula", "test", "variance", "pval", "fallback", "secs")
if (!file.exists(rows_path)) writeLines(paste(cols, collapse = ","), rows_path)

pv = function(inf, test, variance) {
	priv = inf$.__enclos_env__$private
	p = tryCatch(suppressWarnings(as.numeric(inf$compute_pval(procedure = edi_asymp(test = test, variance = variance),
		control = edi_control(show_progress = FALSE)))), error = function(e) NA_real_)
	fb = test %in% names(priv$cached_values$likelihood_test_variance_fallback)
	c(p = if (length(p) == 1L) p else NA_real_, fb = fb)
}

for (rep in seq_len(R_max)) {
	for (n in NS) for (rt in unique(names(CLASSES))) {
		cls = unlist(CLASSES[names(CLASSES) == rt], use.names = FALSE)
		for (cl in cls) {
			set.seed(cal_study_seed(rt, n, rep))
			X = cal_study_gen_X(n)
			po = cal_study_potential_outcomes(rt, X, 0, dgp = cal_class_dgp(cl))
			des = tryCatch(suppressWarnings(cal_study_run_design("DesignFixedBernoulli", rt, X, po)), error = function(e) NULL)
			if (is.null(des)) next
			out = NULL
			for (fn in names(FORMULAS)) {
				t0 = proc.time()[["elapsed"]]
				inf = tryCatch(suppressWarnings(get(cl, envir = asNamespace("EDI"))$new(des, model_formula = FORMULAS[[fn]])), error = function(e) NULL)
				for (test in TESTS) for (v in c("model", "robust")) {
					r = if (is.null(inf)) c(p = NA_real_, fb = FALSE) else pv(inf, test, v)
					out = rbind(out, data.frame(rep = rep, n = n, response_type = rt, inf_class = cl, formula = fn, test = test,
						variance = v, pval = r[["p"]], fallback = as.logical(r[["fb"]]),
						secs = round(proc.time()[["elapsed"]] - t0, 3), stringsAsFactors = FALSE))
				}
			}
			utils::write.table(out, rows_path, sep = ",", append = TRUE, col.names = FALSE, row.names = FALSE)
		}
	}
	el = proc.time()[["elapsed"]] - t_start
	cat(sprintf("rep %d done, %.0f s elapsed\n", rep, el)); flush.console()
	if (el > secs * rep / (rep + 1)) { cat("time box reached\n"); break }
}
