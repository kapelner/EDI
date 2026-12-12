# Prototype weak-null size check for the studentized randomization test (v1.1.0-TODO-289, plan TODO-7b).
# Uses the INSTALLED EDI only (no compile). For each (class, DGP) job:
#   1. pseudo-true value: fit the class once on a big sample (n_big, balanced arms) from the same DGP;
#   2. reps replicates at n = 96 (24 treated / 72 control, complete randomization);
#      for each, r permuted assignments (sharp null at delta = 0: y fixed), refit, and compute two-sided p-values for
#      raw  : the class estimate
#      own  : estimate / the class's own SE (private$get_standard_error())
#      sand : external estimate / external sandwich-type SE (glm HC0, betareg HC0, polr sandwich, rq "nid",
#             Brunner-Munzel for rank classes), when an external analogue exists.
# Output: one CSV row per job with rejection rates at alpha = 0.05 and MC SEs.
suppressMessages({library(EDI); library(sandwich); library(MASS)})
source(file.path(Sys.getenv("EDI_REPO", "../../.."), "R/EDI/tests/testthat/helper-fixed-design-test-fixture.R")) # run from this directory: Rscript harness.R <job> <reps> <r>
args = commandArgs(TRUE)
job_id = as.integer(args[1]); reps = as.integer(args[2]); r = as.integer(args[3])
n = 96; nT = 24; alpha = 0.05

# ---------------- DGPs: list(rt, gen(n, w) -> data.frame(x, y)) ----------------
lev5 = 1:5
rcat = function(n, p) factor(sample(lev5, n, TRUE, p), levels = lev5, ordered = TRUE)
dgps = list(
	# weak null (same functional, different spread; the small arm is the noisy one)
	inc_spread  = list(rt = "incidence",  gen = function(x, w) rbinom(length(x), 1, plogis(ifelse(w == 1, -2, 2) * x))),
	cnt_spread  = list(rt = "count",      gen = function(x, w) ifelse(w == 1, rnbinom(length(x), mu = 3, size = 0.4), rpois(length(x), 3))),
	prop_spread = list(rt = "proportion", gen = function(x, w) { m = 0.5; phi = ifelse(w == 1, 1.2, 40); pmin(pmax(rbeta(length(x), m * phi, (1 - m) * phi), 1e-4), 1 - 1e-4) }),
	cont_spread = list(rt = "continuous", gen = function(x, w) ifelse(w == 1, rnorm(length(x), 0, 3), rnorm(length(x), 0, 1))),
	ord_spread  = list(rt = "ordinal",    gen = function(x, w) { y = rcat(length(x), c(.05, .2, .5, .2, .05)); y1 = rcat(length(x), c(.3, .1, .2, .1, .3)); y[w == 1] = y1[w == 1]; y }),
	# distributional null: y(1), y(0) independent draws from the same conditional law (sharp null false)
	cnt_dist    = list(rt = "count",      gen = function(x, w) rnbinom(length(x), mu = exp(1 + 0.5 * x), size = 0.8)),
	prop_dist   = list(rt = "proportion", gen = function(x, w) { m = plogis(0.5 * x); y = rbeta(length(x), m * 3, (1 - m) * 3); y[runif(length(x)) < 0.1] = 0; y[runif(length(x)) < 0.05] = 1; y }),
	ord_dist    = list(rt = "ordinal",    gen = function(x, w) { p = plogis(outer(0.8 * x, c(-1.5, -0.5, 0.5, 1.5), function(a, b) b - a)); u = runif(length(x)); factor(1 + rowSums(u > p), levels = lev5, ordered = TRUE) }),
	inc_dist    = list(rt = "incidence",  gen = function(x, w) rbinom(length(x), 1, plogis(-0.3 + x)))
)

# ---------------- external (sandwich-type) analogues ----------------
hc0 = function(m) sqrt(diag(sandwich::vcovHC(m, type = "HC0")))["w"]
ext = list(
	glm_logit   = function(d) { m = glm(y ~ w + x, binomial, d); c(coef(m)["w"], hc0(m)) },
	glm_probit  = function(d) { m = glm(y ~ w + x, binomial("probit"), d); c(coef(m)["w"], hc0(m)) },
	glm_pois    = function(d) { m = glm(y ~ w + x, poisson, d); c(coef(m)["w"], hc0(m)) },
	glm_nb      = function(d) { m = suppressWarnings(MASS::glm.nb(y ~ w + x, d)); c(coef(m)["w"], sqrt(diag(sandwich::sandwich(m)))["w"]) },
	glm_logbin  = function(d) { m = tryCatch(glm(y ~ w + x, binomial("log"), d, start = c(log(mean(d$y)), 0, 0)), error = function(e) NULL); if (is.null(m)) c(NA, NA) else c(coef(m)["w"], hc0(m)) },
	glm_qlogit  = function(d) { m = suppressWarnings(glm(y ~ w + x, quasibinomial, d)); c(coef(m)["w"], hc0(m)) },
	betareg     = function(d) { m = betareg::betareg(y ~ w + x, d); c(coef(m)["w"], sqrt(diag(sandwich::sandwich(m)))["w"]) },
	polr        = function(d) { m = suppressWarnings(MASS::polr(y ~ w + x, d, Hess = TRUE)); c(coef(m)["w"], sqrt(diag(sandwich::sandwich(m)))["w"]) },
	rq          = function(d) { m = quantreg::rq(y ~ w + x, 0.5, d); s = summary(m, se = "nid")$coefficients; c(s["w", 1], s["w", 2]) },
	bm          = function(d) { # Brunner-Munzel: estimate p = P(Y1 > Y0) + 0.5 P(=) - 0.5, rank-based SE
		y = as.numeric(d$y); g1 = y[d$w == 1]; g0 = y[d$w == 0]; n1 = length(g1); n0 = length(g0)
		R = rank(c(g1, g0)); R1 = R[1:n1]; R0 = R[-(1:n1)]; r1 = rank(g1); r0 = rank(g0)
		p = (mean(R1) - (n1 + 1) / 2) / n0
		s1 = sum((R1 - r1 - mean(R1) + (n1 + 1) / 2)^2) / (n1 - 1); s0 = sum((R0 - r0 - mean(R0) + (n0 + 1) / 2)^2) / (n0 - 1)
		se = sqrt(s1 / (n1 * n0^2) + s0 / (n0 * n1^2)); c(p - 0.5, se) }
)

jobs = read.csv("jobs.csv", stringsAsFactors = FALSE)
job = jobs[job_id, ]
dg = dgps[[job$dgp]]; cls_gen = get(job$cls); ext_fun = if (nzchar(job$ext)) ext[[job$ext]] else NULL

fit_class = function(x, y, w) {
	des = DesignFixedTestFixture$new(n = length(y), response_type = dg$rt, verbose = FALSE)
	des$add_all_subjects_to_experiment(data.frame(x = x)); des$overwrite_all_subject_assignments(w)
	des$add_all_subject_responses(y)
	inf = cls_gen$new(des, verbose = FALSE)
	est = tryCatch(suppressWarnings(as.numeric(inf$compute_estimate())[1]), error = function(e) NA_real_)
	se = tryCatch(suppressWarnings(as.numeric(inf$.__enclos_env__$private$get_standard_error())[1]), error = function(e) NA_real_)
	c(est, se)
}
fit_ext = function(x, y, w) if (is.null(ext_fun)) c(NA, NA) else tryCatch(suppressWarnings(as.numeric(ext_fun(data.frame(x = x, y = y, w = w)))), error = function(e) c(NA, NA))
pval = function(t, tb) { tb = tb[is.finite(tb)]; if (!is.finite(t) || length(tb) < 10) return(NA_real_)
	min(1, 2 * (1 + min(sum(tb >= t - 1e-12), sum(tb <= t + 1e-12))) / (1 + length(tb))) }

# pseudo-true value (balanced big sample)
set.seed(1000 + job_id)
nb = 4000; xb = rnorm(nb); wb = rep(0:1, nb / 2); yb = dg$gen(xb, wb)
big = tryCatch(fit_class(xb, yb, wb), error = function(e) c(NA, NA))
big_ext = fit_ext(xb, yb, wb)

out = matrix(NA_real_, reps, 3, dimnames = list(NULL, c("raw", "own", "sand")))
t_start = Sys.time()
for (i in seq_len(reps)) {
	x = rnorm(n); w = sample(rep(0:1, c(n - nT, nT))); y = dg$gen(x, w)
	o = fit_class(x, y, w); e = fit_ext(x, y, w)
	D = replicate(r, { wb = sample(w); c(fit_class(x, y, wb), fit_ext(x, y, wb)) })
	out[i, "raw"]  = pval(o[1], D[1, ])
	out[i, "own"]  = pval(o[1] / o[2], D[1, ] / D[2, ])
	out[i, "sand"] = pval(e[1] / e[2], D[3, ] / D[4, ])
	if (difftime(Sys.time(), t_start, units = "secs") > as.numeric(job$budget_s)) { out = out[seq_len(i), , drop = FALSE]; break }
}
rate = function(p) { p = p[is.finite(p)]; if (!length(p)) return(c(NA, NA, 0)); c(mean(p <= alpha), sqrt(mean(p <= alpha) * (1 - mean(p <= alpha)) / length(p)), length(p)) }
res = data.frame(job = job_id, cls = job$cls, group = job$group, dgp = job$dgp, ext = job$ext,
	pseudo_true = big[1], pseudo_true_se_n96 = big[2] * sqrt(nb / n), pseudo_true_ext = big_ext[1],
	t(sapply(c("raw", "own", "sand"), function(k) rate(out[, k]))) |> (\(m) setNames(as.vector(t(m)), as.vector(outer(c("size", "mcse", "n"), rownames(m), function(a, b) paste0(a, "_", b)))))() |> as.list() |> as.data.frame(),
	secs = round(as.numeric(difftime(Sys.time(), t_start, units = "secs"))))
write.csv(res, sprintf("res/job_%03d.csv", job_id), row.names = FALSE)
