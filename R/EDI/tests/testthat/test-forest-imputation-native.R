# Native random-forest covariate imputation (R/helper_forest_imputation.R on the forest core in
# src/ranger/, derived from ranger 0.18.0). Default rng = "edi" seeding: reproducible from the seed,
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
	a = EDI:::edi_missranger(X, num_threads = 1L, base_seed = 3L)
	expect_identical(.Random.seed, before)
	b = EDI:::edi_missranger(X, num_threads = 2L, base_seed = 3L)
	expect_identical(a, b)
	expect_false(anyNA(a))
	for (v in names(X)) {
		obs = !is.na(X[[v]])
		expect_equal(as.vector(a[[v]][obs]), as.vector(X[[v]][obs]))
	}
	expect_true(is.factor(a$f) && identical(levels(a$f), levels(X$f)))
	expect_true(is.logical(a$l))
	d = EDI:::edi_missranger(X, num_threads = 1L, base_seed = 4L)
	expect_false(identical(a, d))
})

test_that("default incremental predict: reproducible, thread-invariant, RNG untouched, fills new rows", {
	skip_if_no_native_forest()
	X = forest_fixture(n = 150L)
	old = X[1:120, ]
	new = X[121:150, ]
	fit = EDI:::edi_missranger(old, num_threads = 1L, keep_forests = TRUE, base_seed = 8L)
	expect_false(anyNA(fit$data))
	set.seed(5)
	before = .Random.seed
	p1 = EDI:::edi_missranger_predict(fit, new, seed = 8L, num_threads = 1L)
	expect_identical(.Random.seed, before)
	p2 = EDI:::edi_missranger_predict(fit, new, seed = 8L, num_threads = 2L)
	expect_identical(p1, p2)
	expect_false(anyNA(p1))
	obs = !is.na(new$x1)
	expect_equal(p1$x1[obs], new$x1[obs])
})

test_that("nothing to impute returns the data unchanged; a single column falls back to univariate draws", {
	skip_if_no_native_forest()
	X = data.frame(a = rnorm(20), b = rnorm(20))
	expect_identical(EDI:::edi_missranger(X, base_seed = 1L), X)
	Y = data.frame(a = c(NA, 2, 3, 4, NA, 6))
	out = EDI:::edi_missranger(Y, base_seed = 1L)
	expect_false(anyNA(out))
	expect_true(all(out$a %in% c(2, 3, 4, 6)))
})
