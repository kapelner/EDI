# v1.1.0-TODO-294 (hc_sandwich_standard_errors_all_classes.md) TODO-7, plan test 5: the weak-null size of the
# studentized randomization test with each HC type EDI now computes per replicate, on the count and proportion
# *spread* cells of harness.R at n_T = 24 (n = 96, complete randomization, sharp-null reference at delta = 0).
# Same DGPs, replicate scheme and p-value rule as harness.R; the statistic is estimate / SE with the SE from the
# studentized resampling worker hook EDI:::edi_studentized_replicate_se() (the class's sandwich implementation,
# C++ engine hc_meat_cpp()) for se = HC0, HC2, HC3, next to the raw estimate and the class's own SE.
# Loads the checkout with pkgload::load_all(compile = FALSE) (no build). Run from this directory:
#   Rscript harness_hc_types.R <jobs> <reps> <r>     (jobs = row(s) of jobs.csv, comma-separated; writes
#                                                     res_hc/job_<job>_nT<n_T><tag>.csv per cell; a cell whose file
#                                                     exists is skipped, so a killed run resumes)
# One R process runs every (job, n_T) cell in turn (EDI is loaded once).
# Environment (all optional): HC_HARNESS_NT = n_T, comma-separated (default 24; n = 4 n_T, control arm 3x as in the n_min rule of the
# studentized plan's TODO-7); HC_HARNESS_SE = comma-separated SE types (default "HC0,HC2,HC3"; "HC0,HC1" for the
# tier-3 classes, studentized plan TODO-7d); HC_HARNESS_TAG = file-name suffix; HC_HARNESS_BUDGET_S = wall-clock cap
# in seconds per cell, one value or one per HC_HARNESS_NT value (default 3 x the job's budget_s); HC_HARNESS_PSEUDO = 1 also fits a balanced n = 4000 sample for the
# pseudo-true value (a cell is a null for the class only when it is < 0.4 SE at this n); HC_HARNESS_SEED_OFFSET =
# an integer added to the cell's seed, for a top-up run of new data sets (use a new HC_HARNESS_TAG and pool).
# Columns obs_fail_<se> count the data sets whose observed SE was non-finite or zero (no p-value for them);
# mean_drop_ / max_drop_ are the mean and largest per-data-set share of null draws dropped for the same reason.
suppressMessages(pkgload::load_all(file.path(Sys.getenv("EDI_REPO", "../../.."), "R/EDI"), compile = FALSE, quiet = TRUE))
source(file.path(Sys.getenv("EDI_REPO", "../../.."), "R/EDI/tests/testthat/helper-fixed-design-test-fixture.R"))
args = commandArgs(TRUE)
job_ids = as.integer(strsplit(args[1], ",", fixed = TRUE)[[1]]); reps = as.integer(args[2]); r = as.integer(args[3])
nT_values = as.integer(strsplit(Sys.getenv("HC_HARNESS_NT", "24"), ",", fixed = TRUE)[[1]]); alpha = 0.05
se_types = strsplit(Sys.getenv("HC_HARNESS_SE", "HC0,HC2,HC3"), ",", fixed = TRUE)[[1]]
tag = Sys.getenv("HC_HARNESS_TAG", "")
lev5 = 1:5
rcat = function(n, p) factor(sample(lev5, n, TRUE, p), levels = lev5, ordered = TRUE)

dgps = list(
	cnt_spread  = list(rt = "count",      gen = function(x, w) ifelse(w == 1, rnbinom(length(x), mu = 3, size = 0.4), rpois(length(x), 3))),
	prop_spread = list(rt = "proportion", gen = function(x, w) { m = 0.5; phi = ifelse(w == 1, 1.2, 40); pmin(pmax(rbeta(length(x), m * phi, (1 - m) * phi), 1e-4), 1 - 1e-4) }),
	# the remaining cells of harness.R (same generators)
	cont_spread = list(rt = "continuous", gen = function(x, w) ifelse(w == 1, rnorm(length(x), 0, 3), rnorm(length(x), 0, 1))),
	ord_spread  = list(rt = "ordinal",    gen = function(x, w) { y = rcat(length(x), c(.05, .2, .5, .2, .05)); y1 = rcat(length(x), c(.3, .1, .2, .1, .3)); y[w == 1] = y1[w == 1]; y }),
	cnt_dist    = list(rt = "count",      gen = function(x, w) rnbinom(length(x), mu = exp(1 + 0.5 * x), size = 0.8)),
	prop_dist   = list(rt = "proportion", gen = function(x, w) { m = plogis(0.5 * x); y = rbeta(length(x), m * 3, (1 - m) * 3); y[runif(length(x)) < 0.1] = 0; y[runif(length(x)) < 0.05] = 1; y }),
	ord_dist    = list(rt = "ordinal",    gen = function(x, w) { p = plogis(outer(0.8 * x, c(-1.5, -0.5, 0.5, 1.5), function(a, b) b - a)); u = runif(length(x)); factor(1 + rowSums(u > p), levels = lev5, ordered = TRUE) })
)

jobs = read.csv("jobs.csv", stringsAsFactors = FALSE)
pval = function(t, tb) { tb = tb[is.finite(tb)]; if (!is.finite(t) || length(tb) < 10) return(NA_real_)
	min(1, 2 * (1 + min(sum(tb >= t - 1e-12), sum(tb <= t + 1e-12))) / (1 + length(tb))) }
rate = function(p) { p = p[is.finite(p)]; if (!length(p)) return(c(NA, NA, 0)); c(mean(p <= alpha), sqrt(mean(p <= alpha) * (1 - mean(p <= alpha)) / length(p)), length(p)) }

run_cell = function(job_id, nT) {
out_file = sprintf("res_hc/job_%03d_nT%d%s.csv", job_id, nT, tag)
if (file.exists(out_file)) { message("skip ", out_file, " (exists)"); return(invisible(NULL)) }
n = 4L * nT
job = jobs[job_id, ]
if (!(job$dgp %in% names(dgps))) stop("harness_hc_types.R has no generator for dgp ", job$dgp)
dg = dgps[[job$dgp]]; cls_gen = get(job$cls, envir = asNamespace("EDI"))

# estimate, the class's own SE, and the HC types from the worker hook, on one fit
fit_class = function(x, y, w) {
	des = DesignFixedTestFixture$new(n = length(y), response_type = dg$rt, verbose = FALSE)
	des$add_all_subjects_to_experiment(data.frame(x = x)); des$overwrite_all_subject_assignments(w)
	des$add_all_subject_responses(y)
	inf = suppressWarnings(suppressMessages(cls_gen$new(des, verbose = FALSE)))
	est = tryCatch(suppressWarnings(as.numeric(inf$compute_estimate(estimate_only = FALSE))[1]), error = function(e) NA_real_)
	own = tryCatch(suppressWarnings(EDI:::edi_studentized_replicate_se(inf, "class_default")), error = function(e) NA_real_)
	hc = vapply(se_types, function(s) tryCatch(suppressWarnings(EDI:::edi_studentized_replicate_se(inf, s)), error = function(e) NA_real_), numeric(1))
	c(est = est, own = own, hc)
}
budget_s = as.numeric(strsplit(Sys.getenv("HC_HARNESS_BUDGET_S", as.character(as.numeric(job$budget_s) * 3)), ",", fixed = TRUE)[[1]])
budget_s = budget_s[min(match(nT, nT_values), length(budget_s))]
pseudo = c(est = NA_real_, se_n = NA_real_)
if (identical(Sys.getenv("HC_HARNESS_PSEUDO"), "1")) {
	set.seed(1000 + job_id); nb = 4000; xb = rnorm(nb); wb = rep(0:1, nb / 2)
	big = tryCatch(fit_class(xb, dg$gen(xb, wb), wb), error = function(e) c(est = NA, own = NA))
	pseudo = c(est = unname(big["est"]), se_n = unname(big["own"]) * sqrt(nb / n))
}
set.seed(2000 + job_id + 7919L * (nT != 24L) + as.integer(Sys.getenv("HC_HARNESS_SEED_OFFSET", "0")))
stats = c("raw", "own", se_types)
out = matrix(NA_real_, reps, length(stats), dimnames = list(NULL, stats))
drop_share = matrix(NA_real_, reps, length(se_types), dimnames = list(NULL, se_types))
obs_fail = matrix(FALSE, reps, length(se_types), dimnames = list(NULL, se_types))
t_start = Sys.time()
# the cell's result over the first k data sets (written every 5 data sets as a checkpoint, complete = FALSE, so a
# killed run keeps what it measured; a later run skips any cell with a file, partial or not)
cell_result = function(k, complete) {
	rates = t(sapply(stats, function(s) rate(out[seq_len(k), s])))
	ds = drop_share[seq_len(k), , drop = FALSE]; of = obs_fail[seq_len(k), , drop = FALSE]
	data.frame(job = job_id, cls = job$cls, dgp = job$dgp, n = n, n_T = nT, r = r,
		pseudo_true = pseudo[["est"]], pseudo_true_se_n = pseudo[["se_n"]],
		as.list(setNames(as.vector(t(rates)), as.vector(outer(c("size", "mcse", "n"), stats, function(a, b) paste0(a, "_", b))))),
		as.list(setNames(colMeans(ds, na.rm = TRUE), paste0("mean_drop_", se_types))),
		as.list(setNames(apply(ds, 2, max, na.rm = TRUE), paste0("max_drop_", se_types))),
		as.list(setNames(colSums(of), paste0("obs_fail_", se_types))),
		complete = complete, secs = round(as.numeric(difftime(Sys.time(), t_start, units = "secs"))))
}
dir.create("res_hc", showWarnings = FALSE)
k_done = 0L
for (i in seq_len(reps)) {
	x = rnorm(n); w = sample(rep(0:1, c(n - nT, nT))); y = dg$gen(x, w)
	o = fit_class(x, y, w)
	D = replicate(r, fit_class(x, y, sample(w)))
	out[i, "raw"] = pval(o["est"], D["est", ])
	out[i, "own"] = pval(o["est"] / o["own"], D["est", ] / D["own", ])
	for (s in se_types) {
		out[i, s] = if (is.finite(o[s]) && o[s] > 0) pval(o["est"] / o[s], D["est", ] / D[s, ]) else NA_real_
		obs_fail[i, s] = !(is.finite(o[s]) && o[s] > 0)
		drop_share[i, s] = mean(!is.finite(D[s, ]) | D[s, ] <= 0)
	}
	k_done = i
	if (i %% 5L == 0L) write.csv(cell_result(i, FALSE), out_file, row.names = FALSE)
	if (difftime(Sys.time(), t_start, units = "secs") > budget_s) break
}
res = cell_result(k_done, TRUE)
write.csv(res, out_file, row.names = FALSE)
print(res[, c("job", "cls", "n_T", grep("^size_|^n_raw|secs", names(res), value = TRUE))])
invisible(res)
}

for (nT in nT_values) for (job_id in job_ids) run_cell(job_id, nT)
