# Interval counterpart of replay_comprehensive_null_pvalue_cells.R (same data sets, noise, designs, B and arguments):
# replays confidence-interval cells of comprehensive_tests.R under the null (beta_T = 0) with fresh seeds. From the
# repository root:
#
#   Rscript R/dev_tests/replay_comprehensive_null_interval_cells.R <rows> <datasets> <seconds> <out.csv> <seed0>
#
# <rows>: ids of replay_comprehensive_null_interval_cells_rows.csv (v1.0.7-TODO-185's 146 rows, with the release run's
# attempted / invalid / covered counts). REPLAY_COVARIATES=k keeps the first k covariates; REPLAY_DROP_LEVERAGE=k drops
# the k subjects with the highest leverage. <out.csv> is appended to: id, replicate, dataset, design, formula, units,
# covariates, estimate, lower, upper, covered (NA = refused or failed), seconds, message. Coverage of a row = covered /
# finite intervals.
args = commandArgs(trailingOnly = TRUE)
if (length(args) != 5L) stop("usage: <rows> <datasets> <seconds> <out.csv> <seed0>", call. = FALSE)
script_dir = dirname(normalizePath(sub("^--file=", "", grep("^--file=", commandArgs(FALSE), value = TRUE)[1L])))
ids = eval(parse(text = args[1L]))
dataset_names = strsplit(args[2L], ",", fixed = TRUE)[[1L]]
time_limit = as.numeric(args[3L])
out = args[4L]
s = as.integer(args[5L])
for (pkg in c("PTE", "datasets", "mlbench", "AppliedPredictiveModeling", "dplyr", "ggplot2", "data.table", "EDI")) {
	suppressWarnings(suppressPackageStartupMessages(library(pkg, character.only = TRUE)))
}
# Named definitions of the harness and of the p-value replay, evaluated from their source.
take_from = function(file, names) for (e in parse(file.path(script_dir, file), keep.source = FALSE)) {
	if (is.call(e) && as.character(e[[1L]])[1L] %in% c("=", "<-") && is.symbol(e[[2L]]) && as.character(e[[2L]]) %in% names) eval(e, globalenv())
}
take_from("comprehensive_tests.R", c("SD_NOISE_BY_RESPONSE_TYPE", "sd_noise_for", "apply_treatment_effect_and_noise"))
take_from("replay_comprehensive_null_pvalue_cells.R", c("beta_T", "prob_censoring", "B", "null_design", "procedure_of", "response_types"))
set.seed(1)
max_n_dataset = 148
source(file.path(script_dir, "_dataset_load.R"))

n_drop = as.integer(Sys.getenv("REPLAY_DROP_LEVERAGE", "0"))
n_cov = as.integer(Sys.getenv("REPLAY_COVARIATES", "0"))
for (dataset_name in dataset_names) {
	D = datasets_and_response_models[[dataset_name]]
	D$X = as.data.frame(D$X)
	if (n_drop > 0L) {
		q = qr(cbind(1, as.matrix(D$X)))
		out_rows = order(rowSums(qr.Q(q)[, seq_len(q$rank)]^2), decreasing = TRUE)[seq_len(n_drop)]
		D$X = D$X[-out_rows, , drop = FALSE]
		D$y_original = lapply(D$y_original, function(y) as.numeric(y)[-out_rows])
	}
	if (n_cov > 0L) D$X = D$X[, seq_len(min(n_cov, ncol(D$X))), drop = FALSE]
	datasets_and_response_models[[dataset_name]] = D
}

run_ci = function(inf, procedure) {
	msg = ""
	start = proc.time()[3L]
	ci = tryCatch(withCallingHandlers(
		as.numeric(inf$compute_ci(procedure = procedure, control = edi_control(show_progress = FALSE)))[1:2],
		warning = function(w) {
			msg <<- paste0(msg, conditionMessage(w))
			invokeRestart("muffleWarning")
		}), error = function(e) {
			msg <<- paste("ERROR", conditionMessage(e))
			c(NA_real_, NA_real_)
		})
	list(ci = ci, seconds = proc.time()[3L] - start, msg = gsub("[,\"\n ]+", "_", substr(msg, 1L, 140L)))
}

rows = fread(file.path(script_dir, "replay_comprehensive_null_interval_cells_rows.csv"), na.strings = c("", "NA"))[id %in% ids]
start = proc.time()[3L]
in_time = function() proc.time()[3L] - start < time_limit
while (in_time()) {
	s = s + 1L
	for (class_name in unique(rows$class)) for (dataset_name in dataset_names) {
		response_type = response_types[[which(startsWith(sub("^Inference", "", class_name), names(response_types)))]]
		D = datasets_and_response_models[[dataset_name]]
		if (is.null(D$y_original[[response_type]]) || !in_time()) next
		design = if (grepl("KK|Frailty", class_name)) "DesignFixedBinaryMatch" else c("DesignFixediBCRD", "DesignFixedBernoulli")[1L + s %% 2L]
		des = null_design(D, response_type, design, 2000000L + s * 20L + match(dataset_name, names(datasets_and_response_models)))
		null_value = if (grepl("RiskRatio", class_name)) 1 else 0
		class_rows = rows[class == class_name]
		for (r in seq_len(nrow(class_rows))) {
			row = class_rows[r]
			mf = if (is.na(row$formula)) NULL else as.formula(row$formula)
			inf = tryCatch(suppressWarnings(get(class_name)$new(des, model_formula = mf)), error = function(e) NULL)
			if (is.null(inf)) next
			est = tryCatch(suppressWarnings(as.numeric(inf$compute_estimate())[1L]), error = function(e) NA_real_)
			priv = inf$.__enclos_env__$private
			n_units = priv$get_exchangeable_units(unit = "auto", resampling_type = NULL)$n_units
			p_eff = priv$resampling_effective_p()
			m = as.integer(max(5, p_eff + 2, min(floor(n_units^0.7), floor(n_units / 2)))) # the harness's m and b
			set.seed(s * 100L + row$id)
			res = run_ci(inf, if (row$fn == "randomization") edi_randomization(r = B) else procedure_of(row$fn, m))
			cat(paste(row$id, s, dataset_name, design, if (is.na(row$formula)) "" else row$formula, n_units, p_eff, signif(est, 6),
				signif(res$ci[1L], 6), signif(res$ci[2L], 6), as.integer(res$ci[1L] <= null_value & null_value <= res$ci[2L]),
				round(res$seconds, 2), res$msg, sep = ","), "\n", sep = "", file = out, append = TRUE)
		}
	}
}
