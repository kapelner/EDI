#!/usr/bin/env Rscript
# Records every output of the installed EDI on the exact-match dataset set
# (v1.1.0-TODO-284), for compare_exact_match_outputs.R to compare bit for bit.
#
# The merge gate (.github/workflows/agent-pr-gate.yml) runs this script twice on
# one runner, once against the base branch's EDI and once against the PR's, always
# using the BASE branch's copy of this script and of datasets/, so a PR cannot
# change what it is checked against. An agent's PR may auto-merge only when every
# recorded output is identical() (v1.1.0-TODO-284); anything else goes to the owner
# with a difference report (v1.1.0-TODO-285).
#
# What is recorded, for each seed and each thread count:
#   - Design draws: for every concrete design class, r seed-pinned allocations
#     from draw_ws_according_to_design(), and for sequential designs the
#     one-at-a-time allocation, on four covariate sets (ordinary, discrete ties,
#     near-singular, many strata).
#   - Inference: for every exported concrete Inference class, on every dataset of a
#     response type it supports: the allocation it was fitted on, then
#     compute_estimate(), compute_se(), compute_pval() and compute_ci() with the
#     class's default procedure, and (first seed only) a randomization p-value and a
#     bootstrap CI. Each value is the whole returned object, attributes included
#     (diagnostics, draws, the procedure spec), plus the warnings it raised; an
#     error is recorded as its class and message. Functions, environments and
#     external pointers inside a value are replaced by a fixed token.
# Every call starts from set.seed() of a seed fixed by the call's own key, so the
# outputs do not depend on the order the units run in, or on the shard.
#
# A call still running after EDI_EXACT_MATCH_CALL_TIMEOUT seconds (default 300) is
# stopped and recorded as a timeout. The comparison never calls a timeout a match:
# it is inconclusive and goes to the owner.
#
# Usage:
#   Rscript run_exact_match_outputs.R --lib <library with EDI> --out <outputs.rds>
#     [--threads 1,2,max] [--seeds 1,2] [--shard k/K] [--units <file>]
#     [--classes <regex>] [--datasets <regex>] [--list-units]
# --shard k/K runs the k-th of K slices of the units (k from 1), split by a hash
# of the unit id.
# --units reads one unit id per line ("inference|<dataset>|<class>" or
# "design|<dataset>|<design>"), e.g. to rerun the units that differed.
# --list-units prints the selected unit ids and exits.
# Exit status: 0 ok, 2 harness error (bad arguments, dataset md5 mismatch, EDI not
# loadable).

harness_fail = function(...) {
	cat("exact-match harness error: ", ..., "\n", sep = "", file = stderr())
	quit(status = 2L, save = "no")
}

parse_args = function(args) {
	opts = list(lib = NULL, out = NULL, threads = "1,2,max", seeds = "1,2", shard = "1/1", units = NULL,
		classes = NULL, datasets = NULL, list_units = FALSE)
	i = 1L
	while (i <= length(args)) {
		a = args[[i]]
		if (a == "--list-units") { opts$list_units = TRUE; i = i + 1L; next }
		if (!startsWith(a, "--") || i == length(args)) harness_fail("bad argument ", a)
		key = gsub("-", "_", substring(a, 3L))
		if (!key %in% names(opts)) harness_fail("unknown option ", a)
		opts[[key]] = args[[i + 1L]]
		i = i + 2L
	}
	opts
}
opts = parse_args(commandArgs(trailingOnly = TRUE))
if (is.null(opts$out) && !opts$list_units) harness_fail("--out is required")

# The folder holding datasets/: this script's own (EDI_EXACT_MATCH_HOME overrides it,
# for a run that sources this file from another script).
here = local({
	if (nzchar(Sys.getenv("EDI_EXACT_MATCH_HOME"))) return(Sys.getenv("EDI_EXACT_MATCH_HOME"))
	args = commandArgs(trailingOnly = FALSE)
	f = sub("^--file=", "", args[grep("^--file=", args)])
	if (length(f)) dirname(normalizePath(f)) else file.path("R", "package_tests", "exact_match")
})

RNGkind("Mersenne-Twister", "Inversion", "Rejection")
Sys.setenv(NOT_CRAN = "true")
loaded = tryCatch({
	suppressPackageStartupMessages(library(EDI, lib.loc = opts$lib))
	TRUE
}, error = function(e) conditionMessage(e))
if (!isTRUE(loaded)) harness_fail("cannot load EDI from ", if (is.null(opts$lib)) ".libPaths()" else opts$lib, ": ", loaded)
ns = asNamespace("EDI")

# ---- datasets ---------------------------------------------------------------------------------------
manifest = utils::read.csv(file.path(here, "datasets", "MANIFEST.csv"), stringsAsFactors = FALSE)
read_dataset = function(name) {
	path = file.path(here, "datasets", paste0(name, ".csv"))
	expected = manifest$md5[manifest$name == name]
	if (!file.exists(path) || !identical(unname(tools::md5sum(path)), expected))
		harness_fail("dataset ", name, " is missing or does not match its MANIFEST.csv md5")
	utils::read.csv(path, stringsAsFactors = FALSE)
}
datasets = setNames(lapply(manifest$name, read_dataset), manifest$name)
hard_case = setNames(manifest$hard_case, manifest$name)
response_type_of = setNames(manifest$response_type, manifest$name)

# ---- settings ---------------------------------------------------------------------------------------
max_threads = parallel::detectCores(logical = TRUE)
if (is.na(max_threads)) max_threads = 1L
thread_counts = unique(vapply(strsplit(opts$threads, ",")[[1L]], function(t)
	if (t == "max") as.integer(max_threads) else as.integer(t), integer(1)))
seeds = as.integer(strsplit(opts$seeds, ",")[[1L]])
call_timeout = as.numeric(Sys.getenv("EDI_EXACT_MATCH_CALL_TIMEOUT", "300"))
resampling_r = 19L
design_draws_r = 25L

# ---- capturing one call -----------------------------------------------------------------------------
canon = function(x) {
	if (is.function(x)) return("<function>")
	if (is.environment(x)) return("<environment>")
	if (typeof(x) %in% c("externalptr", "weakref", "bytecode", "promise")) return(paste0("<", typeof(x), ">"))
	if (R6::is.R6(x)) return(paste0("<R6:", class(x)[1L], ">"))
	a = attributes(x)
	if (is.list(x) && !is.data.frame(x)) {
		x = lapply(x, canon)
	} else if (is.data.frame(x)) {
		x = lapply(as.list(x), canon)
		class(x) = "data.frame"
	}
	if (length(a)) {
		for (nm in names(a)) if (!nm %in% c("names", "class", "row.names")) a[[nm]] = canon(a[[nm]])
		attributes(x) = a
	}
	x
}

seed_for = function(key) {
	# A seed fixed by the call's key: order and shard independent.
	bytes = as.integer(charToRaw(key))
	as.integer(sum(bytes * seq_along(bytes)) %% 2147483647L)
}

# Runs expr_fn() from a seed fixed by key. Returns list(raw, record): raw is the value
# (NULL on an error or timeout), record what is compared: list(value, warnings) with
# value canonicalized, list(error_class, error) inside value on an error, or
# "<timeout>".
capture_raw = function(key, expr_fn) {
	warns = character()
	set.seed(seed_for(key))
	setTimeLimit(elapsed = call_timeout, transient = TRUE)
	on.exit(setTimeLimit(elapsed = Inf), add = TRUE)
	failed = FALSE
	val = withCallingHandlers(
		tryCatch(expr_fn(), error = function(e) {
			failed <<- TRUE
			msg = conditionMessage(e)
			if (grepl("reached elapsed time limit|reached CPU time limit", msg)) structure(list(), class = "exact_match_timeout")
			else list(error_class = class(e)[1L], error = msg)
		}),
		warning = function(w) {
			warns <<- c(warns, paste0(class(w)[1L], ": ", conditionMessage(w)))
			invokeRestart("muffleWarning")
		},
		message = function(m) invokeRestart("muffleMessage")
	)
	setTimeLimit(elapsed = Inf)
	if (inherits(val, "exact_match_timeout")) return(list(raw = NULL, record = "<timeout>"))
	list(raw = if (failed) NULL else val, record = list(value = canon(val), warnings = warns))
}
capture = function(key, expr_fn) capture_raw(key, expr_fn)$record

# ---- units ------------------------------------------------------------------------------------------
design_cases = list(
	DesignFixedBernoulli = list(build = function(n) DesignFixedBernoulli$new(n = n, response_type = "continuous")),
	DesignFixedRerandomization = list(build = function(n) DesignFixedRerandomization$new(n = n, response_type = "continuous", obj_val_cutoff = Inf)),
	DesignFixedGreedy = list(build = function(n) DesignFixedGreedy$new(n = n, response_type = "continuous")),
	DesignFixedGreedyDOptimal = list(build = function(n) DesignFixedGreedyDOptimal$new(n = n, response_type = "continuous")),
	DesignFixedMatchingGreedyPairSwitching = list(build = function(n) DesignFixedMatchingGreedyPairSwitching$new(n = n, response_type = "continuous")),
	DesignFixedBinaryMatch = list(build = function(n) DesignFixedBinaryMatch$new(n = n, response_type = "continuous")),
	DesignFixediBCRD = list(build = function(n) DesignFixediBCRD$new(n = n, response_type = "continuous")),
	DesignFixedBlocking = list(strata = TRUE, build = function(n) DesignFixedBlocking$new(n = n, response_type = "continuous", strata_cols = "s")),
	DesignFixedCluster = list(strata = TRUE, build = function(n) DesignFixedCluster$new(n = n, response_type = "continuous", cluster_col = "cl")),
	DesignFixedBlockedCluster = list(strata = TRUE, build = function(n) DesignFixedBlockedCluster$new(n = n, response_type = "continuous", strata_cols = "s", cluster_col = "cl")),
	DesignFixedFactorial = list(build = function(n) DesignFixedFactorial$new(factors = list(treatment = 2), n = n, response_type = "continuous")),
	DesignFixedOptimal = list(r = 1L, build = function(n) DesignFixedOptimal$new(n = n, response_type = "continuous")),
	DesignFixedOptimalBlocks = list(build = function(n) DesignFixedOptimalBlocks$new(n = n, response_type = "continuous")),
	DesignSeqOneByOneAtkinson = list(sequential = TRUE, build = function(n) DesignSeqOneByOneAtkinson$new(n = n, response_type = "continuous")),
	DesignSeqOneByOneBernoulli = list(sequential = TRUE, build = function(n) DesignSeqOneByOneBernoulli$new(n = n, response_type = "continuous")),
	DesignSeqOneByOneEfron = list(sequential = TRUE, build = function(n) DesignSeqOneByOneEfron$new(n = n, response_type = "continuous")),
	DesignSeqOneByOneiBCRD = list(sequential = TRUE, build = function(n) DesignSeqOneByOneiBCRD$new(n = n, response_type = "continuous")),
	DesignSeqOneByOneKK14 = list(sequential = TRUE, build = function(n) DesignSeqOneByOneKK14$new(n = n, response_type = "continuous")),
	DesignSeqOneByOneKK21 = list(sequential = TRUE, responses = TRUE, build = function(n) DesignSeqOneByOneKK21$new(n = n, response_type = "continuous")),
	DesignSeqOneByOneKK21stepwise = list(sequential = TRUE, responses = TRUE, build = function(n) DesignSeqOneByOneKK21stepwise$new(n = n, response_type = "continuous")),
	DesignSeqOneByOnePocockSimon = list(strata = TRUE, sequential = TRUE, build = function(n) DesignSeqOneByOnePocockSimon$new(n = n, response_type = "continuous", strata_cols = "s")),
	DesignSeqOneByOneRandomBlockSize = list(sequential = TRUE, build = function(n) DesignSeqOneByOneRandomBlockSize$new(n = n, response_type = "continuous")),
	DesignSeqOneByOneSPBR = list(strata = TRUE, sequential = TRUE, build = function(n) DesignSeqOneByOneSPBR$new(n = n, response_type = "continuous", strata_cols = "s")),
	DesignSeqOneByOneUrn = list(sequential = TRUE, build = function(n) DesignSeqOneByOneUrn$new(n = n, response_type = "continuous"))
)
# A design class added to EDI without a case here is recorded as uncovered (an
# output of its own), so the gate notices it rather than silently skipping it.
registered_designs = sort(Filter(function(cn) inherits(get(cn, envir = ns), "R6ClassGenerator"),
	grep("^Design", getNamespaceExports("EDI"), value = TRUE)))

inference_classes = sort(Filter(function(cn) {
	g = get(cn, envir = ns)
	inherits(g, "R6ClassGenerator") && !isTRUE(tryCatch(EDI:::infer_inference_abstract(cn), error = function(e) FALSE))
}, setdiff(grep("^Inference", getNamespaceExports("EDI"), value = TRUE), c("InferenceSuite", "InferenceRandCustom"))))

slow = tryCatch(EDI::EDI_COMPREHENSIVE_SLOW_PATHS, error = function(e) list())
slow_rand = as.character(slow$rand)
slow_boot = as.character(slow$bootstrap)

units = character()
for (ds in names(datasets)[response_type_of[names(datasets)] == "design"]) {
	strata_set = all(c("s", "cl") %in% names(datasets[[ds]]))
	for (dn in names(design_cases)) if (isTRUE(design_cases[[dn]]$strata) == strata_set) units = c(units, paste("design", ds, dn, sep = "|"))
}
for (cls in inference_classes) {
	rts = tryCatch(EDI:::infer_inference_response_types(cls), error = function(e) character())
	for (ds in names(datasets)[response_type_of[names(datasets)] %in% rts]) units = c(units, paste("inference", ds, cls, sep = "|"))
}
units = sort(units)
if (!is.null(opts$classes)) units = units[grepl(opts$classes, vapply(strsplit(units, "|", fixed = TRUE), `[`, "", 3L))]
if (!is.null(opts$datasets)) units = units[grepl(opts$datasets, vapply(strsplit(units, "|", fixed = TRUE), `[`, "", 2L))]
if (!is.null(opts$units)) {
	wanted = trimws(readLines(opts$units, warn = FALSE))
	units = intersect(units, wanted[nzchar(wanted)])
}
shard = as.integer(strsplit(opts$shard, "/", fixed = TRUE)[[1L]])
if (length(shard) != 2L || anyNA(shard) || shard[1L] < 1L || shard[1L] > shard[2L]) harness_fail("bad --shard ", opts$shard)
# By a hash of the unit id, not its position: a class one side has and the other
# lacks must not move every other unit to another shard.
units = units[vapply(units, seed_for, integer(1)) %% shard[2L] == shard[1L] - 1L]
if (opts$list_units) { writeLines(units); quit(status = 0L, save = "no") }

# ---- running ----------------------------------------------------------------------------------------
outputs = list()
record = function(key, value) outputs[[key]] <<- value

reveal = function(des, ds, w) {
	d = datasets[[ds]]
	y = ifelse(w == 1L, d$y1, d$y0)
	if (response_type_of[[ds]] == "survival") {
		event = y <= d$cens
		des$add_all_subject_responses(ys = ifelse(event, y, NA_real_), y_Ls = ifelse(event, NA_real_, d$cens),
			y_Rs = ifelse(event, NA_real_, Inf))
	} else {
		des$add_all_subject_responses(y)
	}
	des
}

# The allocation's seed depends on the dataset, the seed and the design only: every class
# and every thread count of a seed is fitted on the same w.
fitted_design = function(design_name, ds, seed) {
	d = datasets[[ds]]
	X = d[, grep("^x_", names(d)), drop = FALSE]
	gen = get(design_name, envir = ns)
	des = gen$new(n = nrow(d), response_type = response_type_of[[ds]], verbose = FALSE)
	des$add_all_subjects_to_experiment(X)
	set.seed(seed_for(paste("assign", ds, paste0("seed=", seed), design_name, sep = "|")))
	des$assign_w_to_all_subjects()
	reveal(des, ds, des$get_w())
}

run_inference_unit = function(ds, cls) {
	gen = get(cls, envir = ns)
	for (seed in seeds) for (threads in thread_counts) {
		EDI:::set_package_threads(threads)
		prefix = paste("inference", ds, cls, paste0("seed=", seed), paste0("threads=", threads), sep = "|")
		# The class's own design family: Bernoulli, else a matched design (the KK classes).
		inf = NULL
		failures = list()
		for (design_name in c("DesignFixedBernoulli", "DesignFixedBinaryMatch")) {
			key = paste(prefix, design_name, sep = "|")
			built = capture_raw(key, function() {
				des = fitted_design(design_name, ds, seed)
				list(des = des, inf = gen$new(des, verbose = FALSE))
			})
			if (!is.null(built$raw)) {
				inf = built$raw$inf
				record(paste(prefix, "design", sep = "|"), list(design = design_name, warnings = built$record$warnings))
				record(paste(prefix, "w", sep = "|"), built$raw$des$get_w())
				break
			}
			failures[[design_name]] = built$record
		}
		if (is.null(inf)) {
			record(paste(prefix, "construct", sep = "|"), failures)
			next
		}
		quiet = edi_control(show_progress = FALSE)
		calls = list(
			estimate = function() inf$compute_estimate(),
			se = function() inf$compute_se(),
			pval = function() inf$compute_pval(),
			ci = function() inf$compute_ci()
		)
		if (seed == seeds[[1L]]) {
			if (!cls %in% slow_rand) calls$rand_pval = function() inf$compute_pval(procedure = edi_randomization(r = resampling_r), control = quiet)
			if (!cls %in% slow_boot) calls$boot_ci = function() inf$compute_ci(procedure = edi_bootstrap(B = resampling_r, type = "percentile"), control = quiet)
		}
		for (q in names(calls)) {
			key = paste(prefix, q, sep = "|")
			record(key, capture(key, calls[[q]]))
		}
	}
}

run_design_unit = function(ds, dn) {
	case = design_cases[[dn]]
	X = datasets[[ds]]
	if (isTRUE(case$strata)) {
		X$s = factor(X$s)
		X$cl = factor(X$cl)
	} else {
		X = X[, grep("^x_", names(X)), drop = FALSE]
	}
	n = nrow(X)
	y = X$x_1 + 0.3 * X$x_2 + 0.5 * sin(seq_len(n))
	r = if (is.null(case$r)) design_draws_r else case$r
	for (seed in seeds) for (threads in thread_counts) {
		EDI:::set_package_threads(threads)
		prefix = paste("design", ds, dn, paste0("seed=", seed), paste0("threads=", threads), sep = "|")
		des = NULL
		built = capture(paste(prefix, "build", sep = "|"), function() { des <<- case$build(n); TRUE })
		if (is.null(des)) { record(paste(prefix, "build", sep = "|"), built); next }
		if (isTRUE(case$sequential)) {
			key = paste(prefix, "w_seq", sep = "|")
			record(key, capture(key, function() {
				for (i in seq_len(n)) {
					des$add_one_subject_to_experiment_and_assign(X[i, , drop = FALSE])
					if (isTRUE(case$responses)) des$add_one_subject_response(i, y[i])
				}
				des$get_w()
			}))
		} else {
			capture(paste(prefix, "add", sep = "|"), function() des$add_all_subjects_to_experiment(X))
		}
		key = paste(prefix, "w_draws", sep = "|")
		record(key, capture(key, function() des$draw_ws_according_to_design(r)))
	}
}

started = Sys.time()
for (u in units) {
	parts = strsplit(u, "|", fixed = TRUE)[[1L]]
	t0 = Sys.time()
	if (parts[[1L]] == "design") run_design_unit(parts[[2L]], parts[[3L]]) else run_inference_unit(parts[[2L]], parts[[3L]])
	cat(sprintf("%6.1fs  %s\n", as.numeric(difftime(Sys.time(), t0, units = "secs")), u))
}
for (dn in setdiff(registered_designs, names(design_cases))) record(paste("design", "-", dn, "uncovered", sep = "|"), "no case in run_exact_match_outputs.R")

threads_obtained = vapply(thread_counts, function(t) { EDI:::set_package_threads(t); as.integer(EDI:::get_omp_max_threads_cpp()) }, integer(1))
meta = list(
	edi_version = as.character(utils::packageVersion("EDI", lib.loc = opts$lib)),
	edi_path = find.package("EDI", lib.loc = opts$lib),
	r_version = R.version.string, platform = R.version$platform,
	threads = thread_counts, threads_obtained = threads_obtained, seeds = seeds,
	shard = opts$shard, units = units, hard_case = hard_case, dataset_md5 = setNames(manifest$md5, manifest$name),
	set_version = unique(manifest$set_version), harness = "run_exact_match_outputs.R",
	elapsed_seconds = as.numeric(difftime(Sys.time(), started, units = "secs"))
)
saveRDS(list(meta = meta, outputs = outputs), opts$out)
cat(sprintf("Recorded %d outputs from %d units in %.0f s -> %s\n", length(outputs), length(units), meta$elapsed_seconds, opts$out))
