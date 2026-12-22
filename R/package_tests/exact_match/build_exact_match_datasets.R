#!/usr/bin/env Rscript
# Builds the fixed dataset set of the exact-match merge gate (v1.1.0-TODO-284).
#
# The gate runs every inference class and every design on these datasets with the
# base branch's EDI and with a PR's EDI, and lets an agent's PR auto-merge only when
# every output is bit-identical (compare_exact_match_outputs.R). The set oversamples
# the cases where a changed solver, start or summation order shows up first: boundary
# fits, separation, ties, heavy censoring, tiny n, near-singular covariates and many
# strata. Every dataset also has an ordinary sibling, so an ordinary change is seen
# too.
#
# Each dataset holds covariates (x_*), and potential outcomes: y0 and y1 (the
# response under control and under treatment), plus, for survival, a censoring time
# cens. The harness assigns w with a seed-pinned design draw and reveals
# y = ifelse(w == 1, y1, y0); for survival the observed time is min(y, cens) and the
# subject is right-censored when cens < y. Storing potential outcomes rather than one
# allocation lets the same dataset serve every design: separation holds for any w
# (y1 all 1, y0 all 0), and censoring is fixed by cens, not by the draw.
#
# The CSVs are committed and versioned (SET_VERSION, MANIFEST.csv). Numbers are
# written with 17 significant digits so they read back bit-identical. Never edit a
# CSV by hand: change this file, bump SET_VERSION, rerun it and commit the result.
# The gate reads the committed CSVs, never this script, so a change here takes
# effect only through the regenerated files (and both are owner-reviewed paths,
# .github/CODEOWNERS).
#
# Usage: Rscript R/package_tests/exact_match/build_exact_match_datasets.R
# Base R only; does not load EDI.

SET_VERSION = 1L

here = local({
	args = commandArgs(trailingOnly = FALSE)
	f = sub("^--file=", "", args[grep("^--file=", args)])
	if (length(f)) dirname(normalizePath(f)) else file.path("R", "package_tests", "exact_match")
})
out_dir = file.path(here, "datasets")
dir.create(out_dir, showWarnings = FALSE, recursive = TRUE)

# Mersenne-Twister / Inversion / Rejection: the R >= 3.6 defaults, fixed so the
# set does not depend on the R session that builds it.
RNGkind("Mersenne-Twister", "Inversion", "Rejection")

covariates = function(n, p = 2L, near_singular = FALSE) {
	X = as.data.frame(matrix(rnorm(n * p), n, p))
	names(X) = paste0("x_", seq_len(p))
	if (near_singular) X$x_2 = X$x_1 + rnorm(n, sd = 1e-7)
	X
}

datasets = list()
add = function(name, response_type, hard_case, df) {
	datasets[[name]] <<- list(response_type = response_type, hard_case = hard_case, df = df)
}

# Continuous.
set.seed(2840101L); X = covariates(60L)
add("continuous_ordinary", "continuous", "none",
	cbind(X, y0 = X$x_1 + rnorm(60L), y1 = X$x_1 + 0.5 + rnorm(60L)))
set.seed(2840102L); X = covariates(12L)
add("continuous_tiny_n", "continuous", "tiny_n",
	cbind(X, y0 = X$x_1 + rnorm(12L), y1 = X$x_1 + 0.5 + rnorm(12L)))
set.seed(2840103L); X = covariates(40L, near_singular = TRUE)
add("continuous_near_singular_heavy_tail", "continuous", "near_singular",
	cbind(X, y0 = X$x_1 + rt(40L, df = 2), y1 = X$x_1 + 0.5 + rt(40L, df = 2)))

# Incidence.
set.seed(2840201L); X = covariates(60L)
add("incidence_ordinary", "incidence", "none",
	cbind(X, y0 = rbinom(60L, 1L, plogis(X$x_1)), y1 = rbinom(60L, 1L, plogis(X$x_1 + 0.7))))
set.seed(2840202L); X = covariates(30L)
add("incidence_separation", "incidence", "separation",
	cbind(X, y0 = rep(0L, 30L), y1 = rep(1L, 30L)))
set.seed(2840203L); X = covariates(40L)
y0 = integer(40L); y0[c(3L, 17L)] = 1L
y1 = integer(40L); y1[c(8L, 29L, 33L)] = 1L
add("incidence_rare_events", "incidence", "rare_events", cbind(X, y0 = y0, y1 = y1))
set.seed(2840204L); X = covariates(12L)
add("incidence_tiny_n", "incidence", "tiny_n",
	cbind(X, y0 = rbinom(12L, 1L, 0.4), y1 = rbinom(12L, 1L, 0.6)))

# Proportion.
set.seed(2840301L); X = covariates(60L)
add("proportion_ordinary", "proportion", "none",
	cbind(X, y0 = plogis(X$x_1 + rnorm(60L, sd = 0.5)), y1 = plogis(X$x_1 + 0.5 + rnorm(60L, sd = 0.5))))
set.seed(2840302L); X = covariates(40L)
y0 = plogis(X$x_1 + rnorm(40L)); y1 = plogis(X$x_1 + 0.5 + rnorm(40L))
y0[c(2L, 11L)] = 0; y1[c(5L, 23L)] = 1; y0[19L] = 1e-9; y1[31L] = 1 - 1e-9
add("proportion_boundary", "proportion", "boundary", cbind(X, y0 = y0, y1 = y1))
set.seed(2840303L); X = covariates(12L)
add("proportion_tiny_n", "proportion", "tiny_n",
	cbind(X, y0 = plogis(rnorm(12L)), y1 = plogis(0.5 + rnorm(12L))))

# Count.
set.seed(2840401L); X = covariates(60L)
add("count_ordinary", "count", "none",
	cbind(X, y0 = rpois(60L, exp(0.5 + 0.3 * X$x_1)), y1 = rpois(60L, exp(0.8 + 0.3 * X$x_1))))
set.seed(2840402L); X = covariates(40L)
z0 = rbinom(40L, 1L, 0.7); z1 = rbinom(40L, 1L, 0.6)
add("count_zero_heavy_overdispersed", "count", "boundary",
	cbind(X, y0 = (1L - z0) * rnbinom(40L, size = 0.7, mu = 4), y1 = (1L - z1) * rnbinom(40L, size = 0.7, mu = 6)))
set.seed(2840403L); X = covariates(12L)
add("count_tiny_n", "count", "tiny_n", cbind(X, y0 = rpois(12L, 2), y1 = rpois(12L, 3)))

# Survival: event times y0 / y1 and one censoring time per subject.
set.seed(2840501L); X = covariates(60L)
add("survival_ordinary", "survival", "none",
	cbind(X, y0 = rexp(60L, exp(-0.3 * X$x_1)), y1 = rexp(60L, 0.7 * exp(-0.3 * X$x_1)), cens = rexp(60L, 0.3)))
set.seed(2840502L); X = covariates(40L)
add("survival_heavy_censoring_ties", "survival", "heavy_censoring",
	cbind(X, y0 = ceiling(rexp(40L, 0.5)), y1 = ceiling(rexp(40L, 0.35)), cens = ceiling(rexp(40L, 1.5))))
set.seed(2840503L); X = covariates(14L)
add("survival_tiny_n_ties", "survival", "ties",
	cbind(X, y0 = ceiling(3 * rexp(14L)), y1 = ceiling(4 * rexp(14L)), cens = rep(1e6, 14L)))

# Ordinal (levels 1..K).
set.seed(2840601L); X = covariates(60L)
add("ordinal_ordinary", "ordinal", "none",
	cbind(X, y0 = as.integer(cut(X$x_1 + rlogis(60L), c(-Inf, -1, 0, 1, Inf))),
		y1 = as.integer(cut(X$x_1 + 0.7 + rlogis(60L), c(-Inf, -1, 0, 1, Inf)))))
set.seed(2840602L); X = covariates(30L)
# K = 5 with level 3 never observed: a sparse / empty category.
y0 = c(1L, 2L, 4L, 5L)[as.integer(cut(X$x_1 + rlogis(30L), c(-Inf, -1, 0.5, 1.5, Inf)))]
y1 = c(1L, 2L, 4L, 5L)[as.integer(cut(X$x_1 + 0.7 + rlogis(30L), c(-Inf, -1, 0.5, 1.5, Inf)))]
add("ordinal_empty_category", "ordinal", "boundary", cbind(X, y0 = y0, y1 = y1))
set.seed(2840603L); X = covariates(14L)
add("ordinal_tiny_n_ties", "ordinal", "tiny_n",
	cbind(X, y0 = sample(1:3, 14L, TRUE), y1 = sample(1:3, 14L, TRUE)))

# Covariate sets for the design draws (no outcomes).
set.seed(2840701L)
add("design_ordinary", "design", "none", covariates(40L, p = 3L))
set.seed(2840702L)
add("design_discrete_ties", "design", "ties",
	data.frame(x_1 = sample(0:2, 24L, TRUE), x_2 = sample(0:2, 24L, TRUE), x_3 = sample(0:4, 24L, TRUE)))
set.seed(2840703L)
add("design_near_singular", "design", "near_singular", covariates(40L, p = 3L, near_singular = TRUE))
set.seed(2840704L)
X = covariates(60L)
X$s = rep(seq_len(15L), each = 4L)  # many strata: 15 strata of 4
X$cl = rep(seq_len(30L), each = 2L) # 30 clusters of 2, nested in the strata
add("design_many_strata", "design", "many_strata", X)

fmt = function(df) {
	as.data.frame(lapply(df, function(v) if (is.double(v)) sprintf("%.17g", v) else as.character(v)),
		stringsAsFactors = FALSE)
}
manifest = list()
for (name in names(datasets)) {
	d = datasets[[name]]
	path = file.path(out_dir, paste0(name, ".csv"))
	utils::write.csv(fmt(d$df), path, row.names = FALSE, quote = FALSE)
	manifest[[name]] = data.frame(name = name, response_type = d$response_type, hard_case = d$hard_case,
		n = nrow(d$df), set_version = SET_VERSION, md5 = unname(tools::md5sum(path)), stringsAsFactors = FALSE)
}
utils::write.csv(do.call(rbind, manifest), file.path(out_dir, "MANIFEST.csv"), row.names = FALSE)
cat("Wrote", length(datasets), "datasets (set version", SET_VERSION, ") to", out_dir, "\n")
