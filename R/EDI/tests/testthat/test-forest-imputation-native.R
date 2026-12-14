# Native random-forest covariate imputation (R/helper_forest_imputation.R on the forest core in
# src/ranger/, derived from ranger 0.18.0), through the public edi_missranger() /
# edi_missranger_predict(). EDI-native seeding: reproducible from the seed,
# identical across thread counts, never touches R's RNG, fills every gap and keeps observed values.
# Bit-identity against the ranger and missRanger packages (rng = "r_compat") is checked in
# package_tests/testthat_bulk/test-forest-imputation-golden-vs-ranger-missranger.R.

skip_if_no_native_forest = function() {
	skip_if_not(is.function(get0("edi_ranger_train_cpp", envir = asNamespace("EDI"))),
		"installed EDI predates the native forest imputation (RcppExports not regenerated)")
}

forest_fixture = function(n = 120L, seed = 11L, frac = 0.2) {
	set.seed(seed)
	X = data.frame(
		x1 = rnorm(n),
		x2 = rnorm(n),
		i3 = sample(1:6, n, TRUE),
		f = factor(sample(c("a", "b", "c"), n, TRUE)),
		l = runif(n) < 0.4
	)
	X$x2 = X$x2 + X$x1
	for (v in names(X)) X[[v]][runif(n) < frac] = NA
	X
}

test_that("forest train / predict: valid OOB error, thread-count invariant, deterministic", {
	skip_if_no_native_forest()
	set.seed(1)
	x = matrix(rnorm(600), 200, 3)
	y = x[, 1] + rnorm(200)
	train = get0("edi_ranger_train_cpp", envir = asNamespace("EDI"))
	predict_fn = get0("edi_ranger_predict_cpp", envir = asNamespace("EDI"))
	a = train(x, y, 3L, 100L, 0L, 0L, 0L, TRUE, 1, 1L, 123)
	b = train(x, y, 3L, 100L, 0L, 0L, 0L, TRUE, 1, 2L, 123)
	expect_identical(a, b)
	expect_true(a$prediction.error > 0 && a$prediction.error < var(y))
	expect_identical(predict_fn(a$forest, x[1:10, , drop = FALSE], 7, 1L), predict_fn(a$forest, x[1:10, , drop = FALSE], 7, 2L))
	yc = factor(ifelse(x[, 1] > 0, "u", "v"))
	cl = train(x, as.numeric(yc), 1L, 100L, 0L, 0L, 0L, TRUE, 1, 2L, 5)
	expect_true(all(predict_fn(cl$forest, x, 9, 2L) %in% c(1, 2)))
	expect_error(train(x, y, 3L, 10L, 0L, 0L, 0L, TRUE, 1, 1L, 0), "seed")
	x_na = x
	x_na[1, 1] = NA
	expect_error(train(x_na, y, 3L, 10L, 0L, 0L, 0L, TRUE, 1, 1L, 1), "missing")
})

test_that("default imputation: reproducible, thread-invariant, leaves .Random.seed alone, keeps observed values", {
	skip_if_no_native_forest()
	X = forest_fixture()
	set.seed(2024)
	before = .Random.seed
	a = edi_missranger(X, num_threads = 1L, seed = 3L)
	expect_identical(.Random.seed, before)
	b = edi_missranger(X, num_threads = 2L, seed = 3L)
	expect_identical(a, b)
	expect_false(anyNA(a))
	for (v in names(X)) {
		obs = !is.na(X[[v]])
		expect_equal(as.vector(a[[v]][obs]), as.vector(X[[v]][obs]))
	}
	expect_true(is.factor(a$f) && identical(levels(a$f), levels(X$f)))
	expect_true(is.logical(a$l))
	d = edi_missranger(X, num_threads = 1L, seed = 4L)
	expect_false(identical(a, d))
})

test_that("default incremental predict: reproducible, thread-invariant, RNG untouched, fills new rows", {
	skip_if_no_native_forest()
	X = forest_fixture(n = 150L)
	old = X[1:120, ]
	new = X[121:150, ]
	fit = edi_missranger(old, num_threads = 1L, keep_forests = TRUE, seed = 8L)
	expect_false(anyNA(fit$data))
	set.seed(5)
	before = .Random.seed
	p1 = edi_missranger_predict(fit, new, seed = 8L, num_threads = 1L)
	expect_identical(.Random.seed, before)
	p2 = edi_missranger_predict(fit, new, seed = 8L, num_threads = 2L)
	expect_identical(p1, p2)
	expect_false(anyNA(p1))
	obs = !is.na(new$x1)
	expect_equal(p1$x1[obs], new$x1[obs])
})

test_that("nothing to impute returns the data unchanged; a single column falls back to univariate draws", {
	skip_if_no_native_forest()
	X = data.frame(a = rnorm(20), b = rnorm(20))
	expect_identical(edi_missranger(X, seed = 1L), X)
	Y = data.frame(a = c(NA, 2, 3, 4, NA, 6))
	out = edi_missranger(Y, seed = 1L)
	expect_false(anyNA(out))
	expect_true(all(out$a %in% c(2, 3, 4, 6)))
})

test_that("public API: argument validation", {
	X = forest_fixture(n = 40L)
	expect_error(edi_missranger(as.matrix(X)), "data")
	expect_error(edi_missranger(X, num_trees = 0), "num_trees")
	expect_error(edi_missranger(X, mtry = -1), "mtry")
	expect_error(edi_missranger(X, sample_fraction = 1.5), "sample_fraction")
	expect_error(edi_missranger(X, sample_fraction = 0), "sample_fraction")
	expect_error(edi_missranger(X, maxiter = 0), "maxiter")
	expect_error(edi_missranger(X, seed = -1), "seed")
	expect_error(edi_missranger(X, num_threads = 0), "num_threads")
	expect_error(edi_missranger(X, keep_forests = NA), "keep_forests")
	expect_error(edi_missranger_predict(list(), X), "edi_missranger")
})

test_that("public API: settings, data.table round trip, keep_forests object and predict defaults", {
	skip_if_no_native_forest()
	X = forest_fixture(n = 80L)
	a = edi_missranger(X, num_trees = 30, mtry = 2, min_node_size = 3, max_depth = 6, replace = FALSE,
		maxiter = 3, seed = 5, num_threads = 2)
	expect_s3_class(a, "data.frame")
	expect_false(anyNA(a))
	expect_identical(a, edi_missranger(X, num_trees = 30, mtry = 2, min_node_size = 3, max_depth = 6,
		replace = FALSE, maxiter = 3, seed = 5, num_threads = 1))
	expect_false(identical(a, edi_missranger(X, num_trees = 30, seed = 5)))
	# mtry larger than the number of predictors is capped, not an error
	expect_false(anyNA(edi_missranger(X, num_trees = 20, mtry = 50, seed = 1)))
	dt = data.table::as.data.table(X)
	expect_true(data.table::is.data.table(edi_missranger(dt, num_trees = 20, seed = 1)))
	fit = edi_missranger(X[1:60, ], num_trees = 30, keep_forests = TRUE, seed = 9)
	expect_s3_class(fit, "edi_missranger")
	expect_output(print(fit), "imputed variables")
	expect_identical(fit$seed, 9)
	expect_identical(edi_missranger_predict(fit, X[61:80, ]), edi_missranger_predict(fit, X[61:80, ], seed = 9))
	expect_false(anyNA(edi_missranger_predict(fit, X[61:80, ], iter = 1)))
	complete = fit$data[1:5, ]
	expect_identical(edi_missranger_predict(fit, complete), complete)
})
