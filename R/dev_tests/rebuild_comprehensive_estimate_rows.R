# Rebuilds compute_estimate rows of comprehensive_tests.R at beta_T = 0 without its raw results: every case is seeded from
# its own key, so the harness's own data code gives the same data sets again (v1.0.7-TODO-186: mean bias, rmse and row
# count of the v1.0.5 release run's count rows came back to 4 decimals). From the repository root, with the installed EDI:
#
#   Rscript R/dev_tests/rebuild_comprehensive_estimate_rows.R <class> <response type> <datasets> <reps> <out.csv>
#   e.g. ... InferenceCountPoisson count "abalone,diamonds" 1:50 /tmp/est.csv
#
# <out.csv> is appended to: dataset, rep, design_formula, design, prob_T, model_formula, class, estimate, the sum of y per arm
# (y1, y0), the subjects with y > 0 per arm (nz1, nz0) and n1, n. The harness labels a row without "model_formula=" when
# the model and design formulas agree. Designs the class refuses are skipped.
args = commandArgs(trailingOnly = TRUE)
if (length(args) != 5L) stop("usage: <class> <response type> <datasets> <reps> <out.csv>", call. = FALSE)
script_dir = dirname(normalizePath(sub("^--file=", "", grep("^--file=", commandArgs(FALSE), value = TRUE)[1L])))
for (pkg in c("PTE", "datasets", "mlbench", "AppliedPredictiveModeling", "dplyr", "ggplot2", "data.table", "EDI")) {
	suppressWarnings(suppressPackageStartupMessages(library(pkg, character.only = TRUE)))
}
wanted = c("SD_NOISE_BY_RESPONSE_TYPE", "sd_noise_for", "apply_treatment_effect_and_noise", "run_tests_for_response",
	"comprehensive_case_seed", "coverage_truth_seed", "TESTED_DESIGNS", "COMPREHENSIVE_DESIGN_TYPE_CLASS",
	"design_type_prob_T_values", "COMPREHENSIVE_UNEQUAL_PROB_T", "COMPREHENSIVE_PROB_T_FILTER")
for (e in parse(file.path(script_dir, "comprehensive_tests.R"), keep.source = FALSE)) {
	if (is.call(e) && as.character(e[[1L]])[1L] %in% c("=", "<-") && is.symbol(e[[2L]]) && as.character(e[[2L]]) %in% wanted) eval(e, globalenv())
}
# Keep run_tests_for_response() up to the finished design object, and return that.
steps = as.list(body(run_tests_for_response))
stop_at = which(vapply(steps, function(e) is.call(e) && length(e) > 1L && identical(e[[2L]], as.name("is_kk_design")), NA))[1L]
if (is.na(stop_at)) stop("run_tests_for_response() changed: no is_kk_design assignment", call. = FALSE)
body(run_tests_for_response) = as.call(c(steps[seq_len(stop_at - 1L)], quote(return(des_obj))))
record_comprehensive_attempt_event = function(...) invisible()
set.seed(1)
max_n_dataset = 148
source(file.path(script_dir, "_dataset_load.R"))
beta_T = 0
prob_censoring = 0.15

for (rep_curr in eval(parse(text = args[4L]))) for (dataset_name in strsplit(args[3L], ",", fixed = TRUE)[[1L]]) {
	for (design_formula in c(~1, ~.)) for (design in TESTED_DESIGNS) for (p in design_type_prob_T_values(design)) {
		prob_T_curr = p
		set.seed(comprehensive_case_seed(dataset_name, 0, rep_curr, args[2L], design_formula, design, p))
		des = tryCatch(suppressMessages(suppressWarnings(run_tests_for_response(args[2L], design, dataset_name, design_formula))),
			error = function(e) NULL)
		if (is.null(des)) next
		for (model_formula in c(~1, ~.)) {
			inf = tryCatch(suppressWarnings(get(args[1L])$new(des, model_formula = model_formula)), error = function(e) NULL)
			if (is.null(inf)) next
			est = tryCatch(suppressWarnings(as.numeric(inf$compute_estimate())[1L]), error = function(e) NA_real_)
			y = des$get_y()
			w = des$get_w()
			fwrite(data.table(dataset = dataset_name, rep = rep_curr, design_formula = deparse(design_formula), design, prob_T = p,
				model_formula = deparse(model_formula), class = args[1L], estimate = est, y1 = sum(y[w == 1]), y0 = sum(y[w == 0]),
				nz1 = sum(y[w == 1] > 0), nz0 = sum(y[w == 0] > 0), n1 = sum(w == 1), n = length(y)), args[5L], append = TRUE)
		}
	}
}
