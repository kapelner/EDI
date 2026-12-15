library(testthat)
library(EDI)

# v1.0.6-TODO-243: on a separated ZINB zero part the fit's path along the flat ridge amplifies the last bits of
# the likelihood, and those bits used to depend on where R kept the data (Eigen's vectorized sums over a Map of R
# memory peel up to the first packet-aligned element, so the summation order followed the pointer's address). On
# this diamonds-type dataset bit-identical copies of the same design gave negative log-likelihoods 202.26, 174.90
# or 174.40 and treatment estimates -0.249, -0.231 or -0.236, so a fresh InferenceCountZeroInflatedNegBin
# object's estimate seemed to depend on which method had been called first (earlier calls only moved R's
# allocations). fast_zinb.cpp now fits owned, aligned copies of the data, so the result depends on the values
# alone. No values are pinned: on another platform the (deterministic) fit may stop elsewhere on the ridge.

zinb_order_design = local({
	cache = NULL
	function() {
		if (!is.null(cache)) return(cache)
		skip_if_not_installed("ggplot2")
		diamonds = get("diamonds", envir = asNamespace("ggplot2"))
		set.seed(7)
		sub = as.data.frame(diamonds[sample(nrow(diamonds), 148, replace = TRUE), ])
		for (k in names(sub)) if (is.factor(sub[[k]])) sub[[k]] = as.character(sub[[k]])
		X = model.matrix(price ~ 0 + ., sub)
		X = apply(X, 2, scale) / ncol(X)
		X = X[, colSums(is.na(X)) == 0, drop = FALSE]
		yc = as.numeric(scale(log(sub$price)))
		yt = round(yc - min(yc))
		d = DesignFixedBernoulli$new(n = nrow(X), response_type = "count", verbose = FALSE)
		d$add_all_subjects_to_experiment(as.data.frame(X))
		d$assign_w_to_all_subjects()
		d$add_all_subject_responses(sapply(yt, function(l) rpois(1, pmax(.Machine$double.eps, l * exp(rnorm(1, 0, 0.1))))))
		cache <<- d
		d
	}
})

zinb_order_new = function() {
	suppressMessages(suppressWarnings(InferenceCountZeroInflatedNegBin$new(zinb_order_design(), verbose = FALSE)))
}

# Allocate a varying amount of R memory so the next copies land at other addresses.
zinb_shift_allocations = function(i) {
	junk = lapply(seq_len(1L + (7L * i) %% 50L), function(j) numeric(1L + (13L * i) %% 300L))
	invisible(length(junk))
}

test_that("fast_zinb_cpp gives bit-identical fits on fresh copies of the same data", {
	inf = zinb_order_new()
	priv = inf$.__enclos_env__$private
	spec = suppressWarnings(priv$get_likelihood_test_spec())
	skip_if(is.null(spec))
	fits = lapply(1:12, function(i) {
		zinb_shift_allocations(i)
		EDI:::fast_zinb_cpp(X = spec$X + 0, Xzi = spec$Xzi + 0, y = spec$y + 0,
			smart_cold_start = priv$smart_cold_start_default, estimate_only = FALSE,
			optimization_alg = priv$optimization_alg)
	})
	for (i in 2:12) {
		expect_identical(fits[[i]]$params, fits[[1L]]$params)
		expect_identical(fits[[i]]$neg_loglik, fits[[1L]]$neg_loglik)
		expect_identical(fits[[i]]$vcov, fits[[1L]]$vcov)
	}
})

test_that("a fresh object's estimate and standard error do not depend on what was called first", {
	first_calls = list(
		estimate = function(inf) NULL,
		likelihood_test_spec = function(inf) suppressWarnings(inf$.__enclos_env__$private$get_likelihood_test_spec()),
		lik_ratio_pval = function(inf) suppressWarnings(inf$compute_pval(procedure = edi_asymp(test = "lik_ratio"))),
		score_ci = function(inf) suppressWarnings(inf$compute_ci(procedure = edi_asymp(test = "score"))),
		wald_ci = function(inf) suppressWarnings(inf$compute_ci(procedure = edi_asymp())),
		shifted_allocations = function(inf) zinb_shift_allocations(17L)
	)
	res = lapply(first_calls, function(first) {
		inf = zinb_order_new()
		suppressMessages(first(inf))
		est = suppressMessages(suppressWarnings(as.numeric(inf$compute_estimate())))
		se = suppressMessages(suppressWarnings(as.numeric(inf$.__enclos_env__$private$get_standard_error())))
		c(estimate = est, se = se)
	})
	skip_if(!is.finite(res$estimate[["estimate"]]))
	for (nm in names(res)[-1L]) {
		expect_identical(res[[nm]][["estimate"]], res$estimate[["estimate"]], info = nm)
		expect_identical(res[[nm]][["se"]], res$estimate[["se"]], info = nm)
	}
})
