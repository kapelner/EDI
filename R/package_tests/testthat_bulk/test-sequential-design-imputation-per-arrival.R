# v1.0.7-TODO-237: sequential designs re-ran the forest imputation (then missRanger) on every arrival once t > p + 2 whenever covariates
# had missing values (33 s for 50 STAR subjects with Atkinson, vs 0.09 s with the NAs pre-filled).
# Pins: (1) SPBR and RandomBlockSize, whose rules read only the raw strata, no longer impute per arrival and
# assign exactly as before; (2) sequential_imputation = "full" re-imputes all t rows at every arrival; (3) the default "incremental" imputes only
# from subjects 1..t and keeps earlier rows' values between refits; (4) the constructor arguments are
# validated and survive clone(); (5) with complete covariates both settings assign bit-identically.
# The owner ruling of 2026-11-27 made both settings constructor arguments, "incremental" the default.

seq_missing_X = function(n = 60, seed = 5) {
	set.seed(seed)
	X = data.frame(
		g = factor(sample(c("a", "b"), n, TRUE)),
		x1 = rnorm(n), x2 = rnorm(n), x3 = rnorm(n),
		f = factor(sample(c("u", "v", "w"), n, TRUE))
	)
	X$x1[sample(n, 10)] = NA
	X$x2[sample(n, 8)] = NA
	X$f[sample(n, 6)] = NA
	X
}

# Counts full imputation fits (EDI's native missRanger port, .edi_missranger_impl()) and the rows each one saw.
count_missranger_calls = function(expr) {
	orig = getFromNamespace(".edi_missranger_impl", "EDI")
	calls = list()
	testthat::local_mocked_bindings(
		`.edi_missranger_impl` = function(data, ...) { calls[[length(calls) + 1L]] <<- NROW(data); orig(data, ...) },
		.package = "EDI"
	)
	force(expr)
	unlist(calls)
}

run_seq = function(gen, X, args = list(), before_first = NULL, each = NULL) {
	des = do.call(gen$new, c(list(response_type = "continuous", n = nrow(X), seed = 3), args))
	if (!is.null(before_first)) before_first(des)
	set.seed(17)
	for (i in seq_len(nrow(X))) {
		des$add_one_subject_to_experiment_and_assign(X[i, , drop = FALSE])
		if (!is.null(each)) each(des, i)
	}
	des
}

test_that("SPBR and RandomBlockSize skip per-arrival imputation and assign exactly as before", {
	skip_on_cran()
	X = seq_missing_X()
	force_old = function(des) des$.__enclos_env__$private$assignment_rule_reads_model_matrix = TRUE
	for (gen in list(DesignSeqOneByOneSPBR, DesignSeqOneByOneRandomBlockSize)) {
		args = list(strata_cols = "g", sequential_imputation = "full")
		n_new = count_missranger_calls(new_des <- run_seq(gen, X, args))
		n_old = count_missranger_calls(old_des <- run_seq(gen, X, args, before_first = force_old))
		expect_length(n_new, 0L)
		expect_gt(length(n_old), 0L)
		expect_identical(new_des$get_w(), old_des$get_w())
		# The model matrix is still built on demand, from all n rows, identically.
		expect_identical(new_des$get_X(), old_des$get_X())
	}
})

test_that("sequential_imputation = \"full\" re-imputes all t rows at every arrival that reads the model matrix", {
	skip_on_cran()
	X = seq_missing_X()
	sizes = count_missranger_calls(run_seq(DesignSeqOneByOneAtkinson, X, list(sequential_imputation = "full")))
	expect_gt(length(sizes), 0L)
	expect_identical(sizes, seq.int(nrow(X) - length(sizes) + 1L, nrow(X)))
})

test_that("the default incremental mode imputes from subjects 1..t only and keeps earlier imputed rows between refits", {
	skip_on_cran()
	X = seq_missing_X()
	snapshots = list()
	keep = function(des, i) {
		ximp = des$.__enclos_env__$private$Ximp
		if (!is.null(ximp) && NROW(ximp) == i) snapshots[[i]] <<- as.data.frame(ximp)
	}
	sizes = count_missranger_calls(des <- run_seq(DesignSeqOneByOneAtkinson, X, each = keep))
	expect_identical(des$.__enclos_env__$private$sequential_imputation, "incremental")
	# Full fits happen only on the refit schedule (t grown by 25%), each on the rows enrolled so far.
	have = which(!vapply(snapshots, is.null, logical(1)))
	expect_lt(length(sizes), length(have))
	expect_true(all(diff(sizes) > 0))
	expect_true(all(sizes[-1L] >= ceiling(head(sizes, -1L) * 1.25)))
	for (i in have) {
		if (i %in% sizes || !((i - 1L) %in% have)) next
		prev = snapshots[[i - 1L]]
		cur = snapshots[[i]]
		# Between refits the earlier rows keep their values; only row i is new.
		expect_equal(cur[seq_len(i - 1L), names(prev)], prev, ignore_attr = TRUE)
	}
	# Observed values are never changed, and nothing is left missing.
	last = snapshots[[max(have)]]
	obs = !is.na(X$x1[seq_len(max(have))])
	expect_equal(last$x1[obs], X$x1[seq_len(max(have))][obs])
	expect_false(anyNA(last[, c("x1", "x2", "f")]))
	# A larger refit proportion refits less often.
	sizes_sparse = count_missranger_calls(run_seq(DesignSeqOneByOneAtkinson, X, list(imputation_refit_proportion = 1)))
	expect_lte(length(sizes_sparse), length(sizes))
})

test_that("sequential imputation arguments are validated, stored on every sequential design, and kept by clone()", {
	expect_error(DesignSeqOneByOneAtkinson$new(response_type = "continuous", n = 10, sequential_imputation = "bogus"))
	expect_error(DesignSeqOneByOneKK14$new(response_type = "continuous", n = 10, imputation_refit_proportion = 0), "greater than 0")
	expect_error(DesignSeqOneByOneKK21$new(response_type = "continuous", n = 10, imputation_refit_proportion = -1), "greater than 0")
	expect_error(DesignSeqOneByOneAtkinson$new(response_type = "continuous", n = 10, imputation_refit_proportion = NA_real_))
	gens = list(DesignSeqOneByOneAtkinson = list(), DesignSeqOneByOneKK14 = list(), DesignSeqOneByOneKK21 = list(),
		DesignSeqOneByOneKK21stepwise = list(), DesignSeqOneByOneBernoulli = list(), DesignSeqOneByOneiBCRD = list(),
		DesignSeqOneByOneEfron = list(), DesignSeqOneByOneUrn = list(), DesignSeqOneByOnePocockSimon = list(strata_cols = "g"),
		DesignSeqOneByOneSPBR = list(strata_cols = "g"), DesignSeqOneByOneRandomBlockSize = list(strata_cols = "g"))
	for (nm in names(gens)) {
		des = do.call(get(nm)$new, c(list(response_type = "continuous", n = 12, sequential_imputation = "full",
			imputation_refit_proportion = 0.5), gens[[nm]]))
		cl = des$clone(deep = TRUE)
		for (d in list(des, cl)) {
			expect_identical(d$.__enclos_env__$private$sequential_imputation, "full", info = nm)
			expect_identical(d$.__enclos_env__$private$imputation_refit_proportion, 0.5, info = nm)
		}
		def = do.call(get(nm)$new, c(list(response_type = "continuous", n = 12), gens[[nm]]))
		expect_identical(def$.__enclos_env__$private$sequential_imputation, "incremental", info = nm)
		expect_identical(def$.__enclos_env__$private$imputation_refit_proportion, 0.25, info = nm)
	}
})

test_that("with complete covariates full and incremental assign bit-identically and never impute", {
	skip_on_cran()
	X = seq_missing_X()
	X$x1[is.na(X$x1)] = 0; X$x2[is.na(X$x2)] = 0; X$f[is.na(X$f)] = "u"
	for (gen in list(DesignSeqOneByOneAtkinson, DesignSeqOneByOneKK14)) {
		n_full = count_missranger_calls(w_full <- run_seq(gen, X, list(sequential_imputation = "full"))$get_w())
		n_inc = count_missranger_calls(w_inc <- run_seq(gen, X)$get_w())
		expect_length(n_full, 0L)
		expect_length(n_inc, 0L)
		expect_identical(w_inc, w_full)
	}
})
