# v1.1.0-TODO-294 (hc_sandwich_standard_errors_all_classes.md) TODO-7, plan test 5: the weak-null size of the
# studentized randomization test with each HC type EDI now computes per replicate, on the count and proportion
# *spread* cells of harness.R at n_T = 24 (n = 96, complete randomization, sharp-null reference at delta = 0).
# Same DGPs, replicate scheme and p-value rule as harness.R; the statistic is estimate / SE with the SE from the
# studentized resampling worker hook EDI:::edi_studentized_replicate_se() (the class's sandwich implementation,
# C++ engine hc_meat_cpp()) for se = HC0, HC2, HC3, next to the raw estimate and the class's own SE.
# Loads the checkout with pkgload::load_all(compile = FALSE) (no build). Run from this directory:
#   Rscript harness_hc_types.R <job> <reps> <r>      (job = row of jobs.csv; writes res_hc/job_<job>.csv)
suppressMessages(pkgload::load_all(file.path(Sys.getenv("EDI_REPO", "../../.."), "R/EDI"), compile = FALSE, quiet = TRUE))
source(file.path(Sys.getenv("EDI_REPO", "../../.."), "R/EDI/tests/testthat/helper-fixed-design-test-fixture.R"))
args = commandArgs(TRUE)
job_id = as.integer(args[1]); reps = as.integer(args[2]); r = as.integer(args[3])
n = 96; nT = as.integer(Sys.getenv("HC_HARNESS_NT", "24")); alpha = 0.05
se_types = c("HC0", "HC2", "HC3")

dgps = list(
	cnt_spread  = list(rt = "count",      gen = function(x, w) ifelse(w == 1, rnbinom(length(x), mu = 3, size = 0.4), rpois(length(x), 3))),
	prop_spread = list(rt = "proportion", gen = function(x, w) { m = 0.5; phi = ifelse(w == 1, 1.2, 40); pmin(pmax(rbeta(length(x), m * phi, (1 - m) * phi), 1e-4), 1 - 1e-4) })
)

jobs = read.csv("jobs.csv", stringsAsFactors = FALSE)
job = jobs[job_id, ]
if (!(job$dgp %in% names(dgps))) stop("harness_hc_types.R runs the count / proportion spread cells only")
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
pval = function(t, tb) { tb = tb[is.finite(tb)]; if (!is.finite(t) || length(tb) < 10) return(NA_real_)
	min(1, 2 * (1 + min(sum(tb >= t - 1e-12), sum(tb <= t + 1e-12))) / (1 + length(tb))) }

set.seed(2000 + job_id)
stats = c("raw", "own", se_types)
out = matrix(NA_real_, reps, length(stats), dimnames = list(NULL, stats))
drop_share = matrix(NA_real_, reps, length(se_types), dimnames = list(NULL, se_types))
t_start = Sys.time()
for (i in seq_len(reps)) {
	x = rnorm(n); w = sample(rep(0:1, c(n - nT, nT))); y = dg$gen(x, w)
	o = fit_class(x, y, w)
	D = replicate(r, fit_class(x, y, sample(w)))
	out[i, "raw"] = pval(o["est"], D["est", ])
	out[i, "own"] = pval(o["est"] / o["own"], D["est", ] / D["own", ])
	for (s in se_types) {
		out[i, s] = pval(o["est"] / o[s], D["est", ] / D[s, ])
		drop_share[i, s] = mean(!is.finite(D[s, ]) | D[s, ] <= 0)
	}
	if (difftime(Sys.time(), t_start, units = "secs") > as.numeric(job$budget_s) * 3) { out = out[seq_len(i), , drop = FALSE]; drop_share = drop_share[seq_len(i), , drop = FALSE]; break }
}
rate = function(p) { p = p[is.finite(p)]; if (!length(p)) return(c(NA, NA, 0)); c(mean(p <= alpha), sqrt(mean(p <= alpha) * (1 - mean(p <= alpha)) / length(p)), length(p)) }
rates = t(sapply(stats, function(k) rate(out[, k])))
res = data.frame(job = job_id, cls = job$cls, dgp = job$dgp, n = n, n_T = nT, r = r,
	as.list(setNames(as.vector(t(rates)), as.vector(outer(c("size", "mcse", "n"), stats, function(a, b) paste0(a, "_", b))))),
	as.list(setNames(colMeans(drop_share), paste0("mean_drop_", se_types))),
	as.list(setNames(apply(drop_share, 2, max), paste0("max_drop_", se_types))),
	secs = round(as.numeric(difftime(Sys.time(), t_start, units = "secs"))))
dir.create("res_hc", showWarnings = FALSE)
write.csv(res, sprintf("res_hc/job_%03d_nT%d.csv", job_id, nT), row.names = FALSE)
print(res)
