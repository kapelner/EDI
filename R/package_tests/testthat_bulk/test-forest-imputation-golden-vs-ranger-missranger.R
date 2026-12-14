library(testthat)
library(EDI)

# Golden tests for EDI's native random-forest imputation against the packages it replaced.
#   1. The forest core in src/ranger/ (pruned from ranger 0.18.0) against the ranger R package:
#      same data, seed and settings give bit-identical forests (split values), out-of-bag
#      predictions, OOB prediction error and predictions on new data, with 1 and 2 threads.
#   2. .edi_missranger_impl(rng = "r_compat") / .edi_missranger_predict_impl(rng = "r_compat") against
#      missRanger 2.6.1 (+ ranger 0.18.0): after the same set.seed() the imputations are
#      bit-identical, for numeric, factor, logical and mixed data, MCAR and MAR patterns, 5-50%
#      missing, n 20-1000, p 2-20, and for the incremental predict step across several arrivals.
# ranger and missRanger are no longer EDI dependencies; these tests skip without them.

skip_if_no_native_forest = function() {
	skip_if_not(is.function(get0("edi_ranger_train_cpp", envir = asNamespace("EDI"))),
		"installed EDI predates the native forest imputation (RcppExports not regenerated)")
}

golden_X = function(n, p, frac, pattern = c("MCAR", "MAR"), types = c("mixed", "numeric", "factor"), seed = 1L) {
	pattern = match.arg(pattern)
	types = match.arg(types)
	set.seed(seed)
	X = as.data.frame(matrix(rnorm(n * p), n, p))
	if (types != "numeric") {
		X$f1 = factor(sample(c("a", "b", "c"), n, TRUE))
		X$f2 = factor(ifelse(X[[1]] + rnorm(n) > 0, "hi", "lo"), levels = c("lo", "hi", "unused"))
	}
	if (types == "mixed") {
		X$i = sample(1:5, n, TRUE)
		X$l = runif(n) < 0.3
	}
	if (types == "factor") X = X[, c("V1", "f1", "f2")]
	for (v in names(X)) {
		prob = if (pattern == "MCAR" || v == "V1") rep(frac, n) else frac * 2 * stats::plogis(X$V1)
		X[[v]][runif(n) < prob] = NA
	}
	X
}

test_that("the forest core is bit-identical to the ranger package", {
	skip_if_no_native_forest()
	skip_if_not_installed("ranger", "0.18.0")
	train = get0("edi_ranger_train_cpp", envir = asNamespace("EDI"))
	predict_fn = get0("edi_ranger_predict_cpp", envir = asNamespace("EDI"))
	set.seed(1)
	for (n in c(20, 100, 1000)) for (p in c(2, 5, 12)) for (task in c("reg", "cls2", "cls4", "logical")) {
		X = as.data.frame(matrix(rnorm(n * p), n, p))
		X$f = factor(sample(letters[1:3], n, TRUE), levels = c("c", "a", "b", "z"))
		X$i = sample(1:5, n, TRUE)
		X$l = runif(n) < 0.4
		y = switch(task, reg = X[[1]] + rnorm(n), cls2 = factor(ifelse(X[[1]] + rnorm(n) > 0, "u", "v")),
			cls4 = factor(sample(c("p", "q", "r", "s"), n, TRUE), levels = c("s", "q", "r", "p", "unused")),
			logical = X[[1]] + rnorm(n) > 0)
		seed = runif(1, 0, .Machine$integer.max)
		pseed = runif(1, 0, .Machine$integer.max)
		for (nt in 1:2) {
			for (cfg in list(list(mtry = NULL, mns = NULL, md = NULL, rep = TRUE, sf = 1),
					list(mtry = 2, mns = 3, md = 4, rep = FALSE, sf = 0.632))) {
				fit = suppressWarnings(ranger::ranger(x = X, y = y, num.trees = 50, seed = seed, num.threads = nt,
					verbose = FALSE, mtry = cfg$mtry, min.node.size = cfg$mns, max.depth = cfg$md, replace = cfg$rep,
					sample.fraction = cfg$sf))
				newX = X[sample(n, min(n, 30)), ]
				pr = stats::predict(fit, newX, seed = pseed, num.threads = nt)$predictions
				tt = if (fit$treetype == "Regression") 3L else 1L
				e = train(data.matrix(X), as.numeric(y), tt, 50L, if (is.null(cfg$mtry)) 0L else cfg$mtry,
					if (is.null(cfg$mns)) 0L else cfg$mns, if (is.null(cfg$md)) 0L else cfg$md, cfg$rep, cfg$sf, nt, seed)
				ep = predict_fn(e$forest, data.matrix(newX), pseed, nt)
				label = paste(n, p, task, nt, cfg$rep)
				expect_identical(e$forest$split.values, fit$forest$split.values, label = label)
				expect_identical(e$predictions, as.numeric(fit$predictions), label = label)
				expect_identical(e$prediction.error, fit$prediction.error, label = label)
				expect_identical(ep, as.numeric(pr), label = label)
			}
		}
	}
})

test_that("rng = 'r_compat' imputations are bit-identical to missRanger", {
	skip_if_no_native_forest()
	skip_if_not_installed("ranger", "0.18.0")
	skip_if_not_installed("missRanger", "2.6.1")
	cases = expand.grid(n = c(20L, 100L, 1000L), p = c(2L, 8L, 20L), frac = c(0.05, 0.2, 0.5),
		pattern = c("MCAR", "MAR"), types = c("mixed", "numeric", "factor"), stringsAsFactors = FALSE)
	# n = 1000 with p = 20 takes minutes per missRanger run; keep the grid sample affordable
	cases = cases[!(cases$n == 1000L & cases$p == 20L), ]
	set.seed(42)
	cases = cases[sample(nrow(cases), 16L), ]
	for (k in seq_len(nrow(cases))) {
		cs = cases[k, ]
		X = golden_X(cs$n, cs$p, cs$frac, cs$pattern, cs$types, seed = k)
		nt = 1L + (k %% 2L)
		set.seed(100 + k)
		ref = suppressWarnings(missRanger::missRanger(X, verbose = 0, num.threads = nt))
		set.seed(100 + k)
		got = EDI:::.edi_missranger_impl(X, num_threads = nt, rng = "r_compat")
		expect_identical(got, ref, label = paste(unlist(cs), collapse = " "))
	}
})

test_that("rng = 'r_compat' incremental predict is bit-identical to predict.missRanger across arrivals", {
	skip_if_no_native_forest()
	skip_if_not_installed("ranger", "0.18.0")
	skip_if_not_installed("missRanger", "2.6.1")
	for (k in 1:4) {
		X = golden_X(160L, 4L, 0.2, if (k %% 2L) "MCAR" else "MAR", "mixed", seed = 50 + k)
		old = X[1:100, ]
		set.seed(7 + k)
		ref_fit = suppressWarnings(missRanger::missRanger(old, verbose = 0, num.threads = 2L, keep_forests = TRUE,
			data_only = FALSE))
		set.seed(7 + k)
		got_fit = EDI:::.edi_missranger_impl(old, num_threads = 2L, keep_forests = TRUE, rng = "r_compat")
		expect_identical(got_fit$data, ref_fit$data)
		for (a in seq(101L, 160L, by = 15L)) {
			new_rows = X[a:min(a + 14L, 160L), ]
			ref = suppressWarnings(stats::predict(ref_fit, newdata = new_rows, seed = 13L, verbose = 0L, num.threads = 2L))
			got = EDI:::.edi_missranger_predict_impl(got_fit, new_rows, seed = 13L, num_threads = 2L, rng = "r_compat")
			expect_identical(got, ref, label = paste("case", k, "arrival", a))
		}
	}
})

test_that("default rng = 'edi' imputes about as well as missRanger on masked values", {
	skip_if_no_native_forest()
	skip_if_not_installed("missRanger", "2.6.1")
	rmse = function(a, b) sqrt(mean((a - b)^2))
	res = sapply(1:6, function(r) {
		set.seed(r)
		n = 300L
		X = data.frame(x1 = rnorm(n))
		X$x2 = X$x1 + rnorm(n, sd = 0.5)
		X$x3 = X$x1 - X$x2 + rnorm(n, sd = 0.5)
		X$f = factor(ifelse(X$x1 + rnorm(n, sd = 0.5) > 0, "u", "v"))
		full = X
		for (v in names(X)) X[[v]][runif(n) < 0.2] = NA
		set.seed(1000 + r)
		m = suppressWarnings(missRanger::missRanger(X, verbose = 0, num.threads = 1L))
		e = edi_missranger(X, num_threads = 1L, seed = r)
		c(m_x2 = rmse(m$x2[is.na(X$x2)], full$x2[is.na(X$x2)]), e_x2 = rmse(e$x2[is.na(X$x2)], full$x2[is.na(X$x2)]),
			m_f = mean(m$f[is.na(X$f)] != full$f[is.na(X$f)]), e_f = mean(e$f[is.na(X$f)] != full$f[is.na(X$f)]))
	})
	m = rowMeans(res)
	expect_lt(abs(m[["e_x2"]] - m[["m_x2"]]), 0.1 * m[["m_x2"]] + 0.05)
	expect_lt(abs(m[["e_f"]] - m[["m_f"]]), 0.05)
})

test_that("seeded designs with missing covariates are identical under r_compat and the old missRanger engine", {
	skip_if_no_native_forest()
	skip_if_not_installed("ranger", "0.18.0")
	skip_if_not_installed("missRanger", "2.6.1")
	set.seed(3)
	n = 40L
	X = data.frame(x1 = rnorm(n), x2 = rnorm(n), x3 = rnorm(n), f = factor(sample(c("a", "b", "c"), n, TRUE)))
	X$x1[sample(n, 6)] = NA
	X$x2[sample(n, 5)] = NA
	X$f[sample(n, 4)] = NA
	y = rnorm(n)
	run_design = function(use_old_engine) {
		if (use_old_engine) {
			# What design_abstract.R called before the native port
			testthat::local_mocked_bindings(
				`.edi_missranger_impl` = function(data, num_threads = 1L, keep_forests = FALSE, rng = "edi", base_seed = 1L) {
					if (keep_forests) {
						suppressWarnings(missRanger::missRanger(data, verbose = FALSE, num.threads = num_threads,
							keep_forests = TRUE, data_only = FALSE))
					} else {
						suppressWarnings(missRanger::missRanger(data, verbose = FALSE, num.threads = num_threads))
					}
				},
				`.edi_missranger_predict_impl` = function(object, newdata, seed, num_threads = 1L, iter = 4L, rng = "edi") {
					suppressWarnings(stats::predict(object, newdata = newdata, seed = seed, verbose = 0L,
						num.threads = num_threads))
				},
				.package = "EDI"
			)
		}
		des = DesignSeqOneByOneAtkinson$new(response_type = "continuous", n = n, seed = 9L, verbose = FALSE)
		des$.__enclos_env__$private$imputation_rng = "r_compat"
		set.seed(21)
		for (i in seq_len(n)) des$add_one_subject_to_experiment_and_assign(X[i, , drop = FALSE])
		des$add_all_subject_responses(y)
		inf = InferenceContinOLS$new(des, verbose = FALSE)
		list(w = des$get_w(), ximp = as.data.frame(des$.__enclos_env__$private$Ximp), est = inf$compute_estimate())
	}
	expect_identical(run_design(FALSE), run_design(TRUE))
})
