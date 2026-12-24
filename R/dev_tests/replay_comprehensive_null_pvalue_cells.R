# Replays p-value cells of comprehensive_tests.R under the null (beta_T = 0) with fresh seeds, without the harness:
# the harness's data sets, noise and assignment, B = r = 151, FixedBinaryMatch (or KK21stepwise) for the matched-pair
# classes and iBCRD / Bernoulli for the others, the installed EDI. Run from the repository root:
#
#   Rscript R/dev_tests/replay_comprehensive_null_pvalue_cells.R <rows> <datasets> <seconds> <out.csv> <seed0>
#   e.g. ... "c(33,47)" "diamonds,abalone" 300 /some/dir/out.csv 5000
#
# <rows>: ids of replay_comprehensive_null_pvalue_cells_rows.csv (1-61: v1.0.7-TODO-184; 101-199:
# v1.0.7-TODO-187, in the order of the findings CSV). <seed0>: use a different
# start for every run whose results are pooled. REPLAY_KK21=1 uses the KK21stepwise design for the matched-pair classes;
# REPLAY_PROB_T=0.2 treats 20% (the other classes only), as the harness's unequal-allocation cells do.
# <out.csv> is appended to: id, replicate, dataset, design, formula, units, covariates, m, p-value (NA = refused or
# failed), seconds, message. Size of a row = rejections / finite p-values.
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
# The harness's own noise functions, evaluated from its source.
for (e in parse(file.path(script_dir, "comprehensive_tests.R"), keep.source = FALSE)) {
	if (is.call(e) && as.character(e[[1L]])[1L] %in% c("=", "<-") && is.symbol(e[[2L]]) &&
		as.character(e[[2L]]) %in% c("SD_NOISE_BY_RESPONSE_TYPE", "sd_noise_for", "apply_treatment_effect_and_noise")) eval(e, globalenv())
}
set.seed(1)
max_n_dataset = 148
source(file.path(script_dir, "_dataset_load.R"))
beta_T = 0
prob_censoring = 0.15
B = 151L

null_design = function(D, response_type, design, seed) {
	set.seed(seed)
	X = as.data.frame(D$X)
	n = nrow(X) - nrow(X) %% 4L
	X = X[seq_len(n), , drop = FALSE]
	y = D$y_original[[response_type]]
	t_f = quantile(y, 0.95)
	dead = rep(1, n)
	if (response_type == "survival") for (i in seq_len(n)) if (runif(1) < prob_censoring || y[i] >= t_f) {
		y[i] = runif(1, 0, y[i])
		dead[i] = 0
	}
	design_args = list(response_type = response_type, n = n, design_formula = ~ ., verbose = FALSE)
	if (nzchar(Sys.getenv("REPLAY_PROB_T")) && design %in% c("DesignFixediBCRD", "DesignFixedBernoulli")) design_args$prob_T = as.numeric(Sys.getenv("REPLAY_PROB_T"))
	des = suppressWarnings(do.call(get(design)$new, design_args))
	add = function(t, w_t) {
		y_t = apply_treatment_effect_and_noise(y[t], w_t, response_type)
		if (response_type == "survival" && dead[t] == 0) {
			des$add_one_subject_response(t, y_L = max(y_t, .Machine$double.eps), y_R = Inf)
		} else {
			des$add_one_subject_response(t, y = y_t)
		}
	}
	if (inherits(des, "DesignSeqOneByOne")) {
		for (t in seq_len(n)) add(t, des$add_one_subject_to_experiment_and_assign(X[t, , drop = FALSE]))
	} else {
		des$add_all_subjects_to_experiment(X)
		des$assign_w_to_all_subjects()
		w = des$get_w()
		for (t in seq_len(n)) add(t, w[t])
	}
	des
}

procedure_of = function(fn, m) {
	f = sub("compute_pval:", "", fn, fixed = TRUE)
	type = if (grepl("type=", f, fixed = TRUE)) sub(".*type=", "", f) else "auto"
	if (grepl("^bootstrap:weights=bayesian", f)) return(edi_bootstrap(weights = "bayesian", B = B, type = type))
	if (f == "bootstrap:m_out_of_n") return(edi_bootstrap(B = B, m = m))
	if (f == "subsampling") return(edi_subsampling(B = B, b = m))
	if (grepl("^bootstrap", f)) return(edi_bootstrap(B = B, type = type))
	if (grepl("^rand_bootstrap", f)) return(edi_rand_bootstrap(B = B, type = type))
	if (f == "wald:se=jackknife") return(edi_wald(se = "jackknife"))
	if (f %in% c("wald", "asymp_default")) return(edi_wald())
	if (f == "randomization") return(edi_randomization(r = B))
	if (grepl("^asymp:test=lik_ratio_bartlett", f)) return(edi_asymp(test = sub("asymp:test=", "", f, fixed = TRUE), B = B))
	if (grepl("^param_bootstrap", f)) return(edi_param_bootstrap(statistic = "lik_ratio", B = B))
	if (grepl("^asymp:test=", f)) return(edi_asymp(test = sub("asymp:test=", "", f, fixed = TRUE)))
	stop("no procedure for ", fn, call. = FALSE)
}

run_pval = function(inf, procedure) {
	msg = ""
	start = proc.time()[3L]
	p = tryCatch(withCallingHandlers(
		as.numeric(inf$compute_pval(procedure = procedure, control = edi_control(show_progress = FALSE)))[1L],
		warning = function(w) {
			msg <<- paste0(msg, conditionMessage(w))
			invokeRestart("muffleWarning")
		}), error = function(e) {
			msg <<- paste("ERROR", conditionMessage(e))
			NA_real_
		})
	list(p = p, seconds = proc.time()[3L] - start, msg = gsub("[,\"\n ]+", "_", substr(msg, 1L, 140L)))
}

rows = fread(file.path(script_dir, "replay_comprehensive_null_pvalue_cells_rows.csv"), na.strings = c("", "NA"))[id %in% ids]
rows[!nzchar(formula), formula := NA_character_] # fread keeps a quoted "" as an empty string
response_types = c(Contin = "continuous", Count = "count", Incid = "incidence", Ordinal = "ordinal", Prop = "proportion", Survival = "survival")
kk21 = nzchar(Sys.getenv("REPLAY_KK21"))
start = proc.time()[3L]
in_time = function() proc.time()[3L] - start < time_limit
while (in_time()) {
	s = s + 1L
	for (class_name in unique(rows$class)) for (dataset_name in dataset_names) {
		response_type = response_types[[which(startsWith(sub("^Inference", "", class_name), names(response_types)))]]
		D = datasets_and_response_models[[dataset_name]]
		if (is.null(D$y_original[[response_type]]) || !in_time()) next
		is_kk = grepl("KK|Frailty", class_name)
		design = if (is_kk) (if (kk21) "DesignSeqOneByOneKK21stepwise" else "DesignFixedBinaryMatch") else
			c("DesignFixediBCRD", "DesignFixedBernoulli")[1L + s %% 2L]
		if (design == "DesignSeqOneByOneKK21stepwise" && ncol(D$X) > 20L) D$X = as.data.frame(D$X)[, seq_len(20L)] # as the harness
		seed = 1000000L + s * 20L + match(dataset_name, names(datasets_and_response_models))
		des = tryCatch(null_design(D, response_type, design, seed), error = function(e) {
			message(dataset_name, ": ", conditionMessage(e))
			NULL
		})
		if (is.null(des)) next
		class_rows = rows[class == class_name]
		for (r in seq_len(nrow(class_rows))) {
			row = class_rows[r]
			mf = if (is.na(row$formula)) NULL else as.formula(row$formula)
			inf = tryCatch(suppressWarnings(get(class_name)$new(des, model_formula = mf)), error = function(e) NULL)
			if (is.null(inf)) next
			priv = inf$.__enclos_env__$private
			n_units = priv$get_exchangeable_units(unit = "auto", resampling_type = NULL)$n_units
			p_eff = priv$resampling_effective_p()
			m = as.integer(max(5, p_eff + 2, min(floor(n_units^0.7), floor(n_units / 2)))) # the harness's m and b
			set.seed(s * 100L + row$id)
			res = run_pval(inf, procedure_of(row$fn, m))
			cat(paste(row$id, s, dataset_name, design, if (is.na(row$formula)) "" else row$formula, n_units, p_eff, m,
				signif(res$p, 6), round(res$seconds, 2), res$msg, sep = ","), "\n", sep = "", file = out, append = TRUE)
		}
	}
}
