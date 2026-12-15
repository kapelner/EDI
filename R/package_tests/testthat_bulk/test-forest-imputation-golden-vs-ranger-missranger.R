library(testthat)
library(EDI)

# Golden tests for EDI's native random-forest imputation against the packages it replaced.
#   1. The forest core in src/ranger/ (pruned from ranger 0.18.0) is as accurate as the ranger R
#      package (out-of-bag error and predictions on new data), for regression and classification.
#   2. Its output does not depend on the thread count, and a fixed seed gives pinned values.
#   3. .edi_missranger_impl() / .edi_missranger_predict_impl(), under both rng = "edi" and
#      rng = "r_compat", impute about as well as missRanger 2.6.1 and are seed-reproducible.
# Owner ruling 2026-12-15: the forest core draws from edi_rng::RRng (portable across standard
# libraries) instead of std::mt19937_64 + <random>, so forests are no longer bit-identical to
# ranger's; the tests check equivalent accuracy instead of identity.
# ranger and missRanger are no longer EDI dependencies; the comparisons skip without them.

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

test_that("the forest core is as accurate as the ranger package", {
	skip_if_no_native_forest()
	skip_if_not_installed("ranger", "0.18.0")
	train = get0("edi_ranger_train_cpp", envir = asNamespace("EDI"))
	predict_fn = get0("edi_ranger_predict_cpp", envir = asNamespace("EDI"))
	set.seed(1)
	res = NULL
	for (n in c(100, 1000)) for (p in c(2, 5, 12)) for (task in c("reg", "cls2", "cls4")) {
		X = as.data.frame(matrix(rnorm(n * p), n, p))
		X$f = factor(sample(letters[1:3], n, TRUE), levels = c("c", "a", "b", "z"))
		X$i = sample(1:5, n, TRUE)
		y = switch(task, reg = X[[1]] + 0.5 * X$i + rnorm(n), cls2 = factor(ifelse(X[[1]] + rnorm(n) > 0, "u", "v")),
			cls4 = factor(cut(X[[1]] + rnorm(n, sd = 0.5), c(-Inf, -1, 0, 1, Inf), labels = c("s", "q", "r", "p"))))
		newX = as.data.frame(matrix(rnorm(n * p), n, p))
		newX$f = factor(sample(letters[1:3], n, TRUE), levels = levels(X$f))
		newX$i = sample(1:5, n, TRUE)
		new_y = switch(task, reg = newX[[1]] + 0.5 * newX$i, newX[[1]] > 0)
		seed = runif(1, 1, .Machine$integer.max)
		for (cfg in list(list(mtry = NULL, mns = NULL, md = NULL, rep = TRUE, sf = 1),
				list(mtry = 2, mns = 3, md = 4, rep = FALSE, sf = 0.632))) {
			fit = suppressWarnings(ranger::ranger(x = X, y = y, num.trees = 200, seed = seed, num.threads = 1L,
				verbose = FALSE, mtry = cfg$mtry, min.node.size = cfg$mns, max.depth = cfg$md, replace = cfg$rep,
				sample.fraction = cfg$sf))
			pr = stats::predict(fit, newX, seed = 3L, num.threads = 1L)$predictions
			tt = if (fit$treetype == "Regression") 3L else 1L
			e = train(data.matrix(X), as.numeric(y), tt, 200L, if (is.null(cfg$mtry)) 0L else cfg$mtry,
				if (is.null(cfg$mns)) 0L else cfg$mns, if (is.null(cfg$md)) 0L else cfg$md, cfg$rep, cfg$sf, 1L, seed)
			ep = predict_fn(e$forest, data.matrix(newX), 3L, 1L)
			test_err = function(pred) if (tt == 3L) mean((pred - new_y)^2) else
				if (task == "cls2") mean((pred == 1) != new_y) else NA_real_
			res = rbind(res, data.frame(tt = tt, oob_r = fit$prediction.error, oob_e = e$prediction.error,
				test_r = test_err(as.numeric(pr)), test_e = test_err(ep),
				agree = if (tt == 3L) stats::cor(as.numeric(pr), ep) else mean(as.numeric(pr) == ep)))
		}
	}
	# Same algorithm, different random stream: errors agree on average and predictions largely coincide.
	reg = res[res$tt == 3L, ]
	cls = res[res$tt == 1L, ]
	expect_lt(abs(mean(reg$oob_e / reg$oob_r) - 1), 0.05)
	expect_lt(abs(mean(cls$oob_e - cls$oob_r)), 0.02)
	expect_lt(abs(mean(reg$test_e / reg$test_r) - 1), 0.05)
	expect_lt(abs(mean(cls$test_e - cls$test_r, na.rm = TRUE)), 0.02)
	expect_gt(min(reg$agree), 0.95)
	expect_gt(mean(cls$agree), 0.9)
})

test_that("the forest core does not depend on the thread count and is pinned for a fixed seed", {
	skip_if_no_native_forest()
	train = get0("edi_ranger_train_cpp", envir = asNamespace("EDI"))
	predict_fn = get0("edi_ranger_predict_cpp", envir = asNamespace("EDI"))
	set.seed(20261215)
	n = 60L
	X = cbind(x1 = rnorm(n), x2 = rnorm(n), x3 = sample(1:4, n, TRUE))
	y = X[, 1] - 0.5 * X[, 2] + rnorm(n, sd = 0.3)
	yc = as.numeric(X[, 1] + rnorm(n) > 0) + 1
	fits = lapply(1:2, function(nt) list(
		reg = train(X, y, 3L, 20L, 0L, 0L, 0L, TRUE, 1, nt, 12345),
		cls = train(X, yc, 1L, 20L, 0L, 0L, 0L, FALSE, 0.632, nt, 777)))
	expect_identical(fits[[1]], fits[[2]])
	pred = lapply(1:2, function(nt) predict_fn(fits[[1]]$reg$forest, X[1:5, , drop = FALSE], 99, nt))
	expect_identical(pred[[1]], pred[[2]])
	# Values from EDI's portable generator (edi_rng::RRng), the same on every platform.
	reg = fits[[1]]$reg
	expect_equal(reg$prediction.error, 0.37662946778774259, tolerance = 1e-10)
	expect_equal(reg$predictions[1:3], c(0.48099316491635924, 0.39662457482160901, -1.2963784216183916), tolerance = 1e-10)
	expect_equal(pred[[1]][1:3], c(0.6107576370271548, 0.26116968013865877, -1.3503600786523893), tolerance = 1e-10)
	expect_equal(fits[[1]]$cls$prediction.error, 0.3, tolerance = 1e-12)
	expect_identical(as.numeric(fits[[1]]$cls$predictions[1:8]), c(2, 1, 1, 1, 1, 1, 1, 2))
})

test_that("rng = 'r_compat' and the incremental predict impute about as well as missRanger and are reproducible", {
	skip_if_no_native_forest()
	skip_if_not_installed("missRanger", "2.6.1")
	rmse = function(a, b) sqrt(mean((a - b)^2))
	res = sapply(1:4, function(k) {
		set.seed(k)
		n = 160L
		X = data.frame(x1 = rnorm(n))
		X$x2 = X$x1 + rnorm(n, sd = 0.5)
		X$f = factor(ifelse(X$x1 + rnorm(n, sd = 0.5) > 0, "u", "v"))
		full = X
		for (v in names(X)) X[[v]][runif(n) < 0.2] = NA
		old = X[1:100, ]
		set.seed(7 + k)
		ref_fit = suppressWarnings(missRanger::missRanger(old, verbose = 0, num.threads = 1L, keep_forests = TRUE,
			data_only = FALSE))
		set.seed(7 + k)
		got_fit = EDI:::.edi_missranger_impl(old, num_threads = 1L, keep_forests = TRUE, rng = "r_compat")
		set.seed(7 + k)
		again = EDI:::.edi_missranger_impl(old, num_threads = 2L, keep_forests = TRUE, rng = "r_compat")
		expect_identical(got_fit$data, again$data)
		new_rows = X[101:160, ]
		ref = suppressWarnings(stats::predict(ref_fit, newdata = new_rows, seed = 13L, verbose = 0L, num.threads = 1L))
		got = EDI:::.edi_missranger_predict_impl(got_fit, new_rows, seed = 13L, num_threads = 1L, rng = "r_compat")
		expect_identical(got, EDI:::.edi_missranger_predict_impl(got_fit, new_rows, seed = 13L, num_threads = 2L,
			rng = "r_compat"))
		expect_false(anyNA(got))
		m2 = is.na(new_rows$x2)
		c(m = rmse(ref$x2[m2], full$x2[101:160][m2]), e = rmse(got$x2[m2], full$x2[101:160][m2]),
			m0 = rmse(ref_fit$data$x2[is.na(old$x2)], full$x2[1:100][is.na(old$x2)]),
			e0 = rmse(got_fit$data$x2[is.na(old$x2)], full$x2[1:100][is.na(old$x2)]))
	})
	m = rowMeans(res)
	expect_lt(abs(m[["e"]] - m[["m"]]), 0.15 * m[["m"]] + 0.05)
	expect_lt(abs(m[["e0"]] - m[["m0"]]), 0.15 * m[["m0"]] + 0.05)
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

test_that("seeded designs with missing covariates are reproducible under the native imputation", {
	skip_if_no_native_forest()
	set.seed(3)
	n = 40L
	X = data.frame(x1 = rnorm(n), x2 = rnorm(n), x3 = rnorm(n), f = factor(sample(c("a", "b", "c"), n, TRUE)))
	X$x1[sample(n, 6)] = NA
	X$x2[sample(n, 5)] = NA
	X$f[sample(n, 4)] = NA
	y = rnorm(n)
	run_design = function(rng) {
		des = DesignSeqOneByOneAtkinson$new(response_type = "continuous", n = n, seed = 9L, verbose = FALSE)
		des$.__enclos_env__$private$imputation_rng = rng
		set.seed(21)
		for (i in seq_len(n)) des$add_one_subject_to_experiment_and_assign(X[i, , drop = FALSE])
		des$add_all_subject_responses(y)
		inf = InferenceContinOLS$new(des, verbose = FALSE)
		list(w = des$get_w(), ximp = as.data.frame(des$.__enclos_env__$private$Ximp), est = inf$compute_estimate())
	}
	for (rng in c("edi", "r_compat")) {
		a = run_design(rng)
		expect_identical(a, run_design(rng))
		expect_false(anyNA(a$ximp))
		expect_true(is.finite(a$est))
	}
})
