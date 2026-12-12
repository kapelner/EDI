library(testthat)
library(EDI)
library(data.table)

# edi_test_removed_method(InferenceIncidExactBinomial, "compute_exact_two_sided_pval_for_treatment_effect")()
# was only ever checked at delta = 0 (R/EDI/tests/testthat/test-incidence-exact-binomial.R,
# the classic McNemar case), never at a nonzero null log-odds-ratio shift, which
# argument. Under H0: log(OR) = delta_0, the discordant-pair count d_plus follows
# Binomial(d_plus + d_minus, p_0) with p_0 = plogis(delta_0). The class uses the
# central/equal-tail p-value so it inverts its Clopper--Pearson interval; Zhang's
# separate exported kernel intentionally continues to use its minlike rule.

make_matched_pair_design <- function(favor_treatment_pairs, favor_control_pairs) {
	n_pairs <- favor_treatment_pairs + favor_control_pairs
	x_dat <- data.table(
		x1 = seq_len(2L * n_pairs) * ifelse(rep(c(TRUE, FALSE), n_pairs), -1, 1),
		x2 = rep(0:1, length.out = 2L * n_pairs)
	)
	des <- DesignFixedBinaryMatch$new(n = nrow(x_dat), response_type = "incidence", verbose = FALSE)
	des$add_all_subjects_to_experiment(x_dat)
	des$assign_w_to_all_subjects()
	des$.__enclos_env__$private$ensure_matching_structure_computed()
	m <- as.integer(des$.__enclos_env__$private$m)
	w <- des$get_w()
	y <- integer(length(w))
	pair_ids <- sort(unique(m[m > 0L]))
	for (k in seq_along(pair_ids)) {
		idx <- which(m == pair_ids[k])
		if (k <= favor_treatment_pairs) {
			y[idx[w[idx] == 1L]] <- 1L
			y[idx[w[idx] == 0L]] <- 0L
		} else {
			y[idx[w[idx] == 1L]] <- 0L
			y[idx[w[idx] == 0L]] <- 1L
		}
	}
	des$add_all_subject_responses(y)
	des
}

central_binom_pval <- function(x, n, p) {
	min(1, 2 * min(stats::pbinom(x, n, p), stats::pbinom(x - 1L, n, p, lower.tail = FALSE)))
}

test_that("Exact-binomial two-sided p-value at nonzero delta matches the central shift reference", {
	skip_if_not_installed("nbpMatching")
	des <- make_matched_pair_design(favor_treatment_pairs = 7L, favor_control_pairs = 2L)
	inf <- InferenceIncidExactBinomial$new(des, verbose = FALSE)
	stats <- inf$.__enclos_env__$private$get_exact_binomial_stats()
	expect_identical(stats$d_plus, 7L)
	expect_identical(stats$d_minus, 2L)

	for (delta in c(0, 0.3, -0.5, 1.1, -1.4)) {
		pval_pkg <- edi_result_strip(inf$compute_pval(delta = delta, procedure = edi_exact()))
		p0 <- stats::plogis(delta)
		pval_ref <- central_binom_pval(stats$d_plus, stats$d_plus + stats$d_minus, p0)
		expect_equal(pval_pkg, pval_ref, tolerance = 1e-10)
	}
})

test_that("Exact-binomial central p-value and Clopper--Pearson interval are coherent away from zero", {
	d_plus <- 0L; d_minus <- 5L; delta <- 0.01; alpha <- 0.05
	des <- make_matched_pair_design(favor_treatment_pairs = d_plus, favor_control_pairs = d_minus)
	inf <- InferenceIncidExactBinomial$new(des, verbose = FALSE)
	ci <- inf$compute_ci(alpha = alpha, procedure = edi_exact())
	pval <- inf$compute_pval(delta = delta, procedure = edi_exact())
	expect_true(delta >= ci[[1L]] && delta <= ci[[2L]])
	expect_gte(pval, alpha)
	# The retained Zhang kernel is minlike and differs at this nonzero null.
	expect_lt(EDI:::zhang_exact_binom_pval_cpp(d_plus, d_minus, delta), alpha)
})

test_that("Exact-binomial rejects the p-value/CI computation when there are no discordant pairs (the private pval_exact_binomial() 'return(1)' zero-discordant branch is unreachable via the public API, since assert_exact_inference_params() stops first)", {
	skip_if_not_installed("nbpMatching")
	x_dat <- data.table(x1 = c(-1, 1, -1.01, 1.01), x2 = c(0, 0, 1, 1))
	des <- DesignFixedBinaryMatch$new(n = nrow(x_dat), response_type = "incidence", verbose = FALSE)
	des$add_all_subjects_to_experiment(x_dat)
	des$assign_w_to_all_subjects()
	des$.__enclos_env__$private$ensure_matching_structure_computed()
	m <- as.integer(des$.__enclos_env__$private$m)
	w <- des$get_w()
	y <- rep(1L, length(w))
	des$add_all_subject_responses(y)
	inf <- InferenceIncidExactBinomial$new(des, verbose = FALSE)
	stats <- inf$.__enclos_env__$private$get_exact_binomial_stats()
	expect_identical(stats$d_plus + stats$d_minus, 0L)
	expect_error(
		inf$compute_pval(delta = 0.5, procedure = edi_exact()),
		"at least one discordant matched pair"
	)
	# The unreachable branch itself still behaves as documented when called directly.
	expect_equal(inf$.__enclos_env__$private$pval_exact_binomial(0.5), 1)
})

# docs-claims audit, finding docs-claims-ddab9b480: "the interval and test invert
# one another for every null value" -- across several tables, the p-value is alpha
# at each Clopper--Pearson endpoint, above alpha just inside and at most alpha
# just outside.
test_that("Exact-binomial p-value equals alpha at the CI endpoints and inverts the CI on several tables", {
	skip_if_not_installed("nbpMatching")
	alpha <- 0.05
	eps <- 1e-4
	for (tab in list(c(7L, 2L), c(3L, 3L), c(1L, 6L), c(5L, 0L))) {
		des <- make_matched_pair_design(favor_treatment_pairs = tab[1], favor_control_pairs = tab[2])
		inf <- InferenceIncidExactBinomial$new(des, verbose = FALSE)
		lab <- paste(tab, collapse = "/")
		ci <- inf$compute_ci(alpha = alpha, procedure = edi_exact())
		pv <- function(d) edi_result_strip(inf$compute_pval(delta = d, procedure = edi_exact()))
		for (k in 1:2) {
			e <- ci[[k]]
			if (!is.finite(e)) next  # d+ = 0 or d- = 0 gives an infinite endpoint
			inward <- if (k == 1L) 1 else -1
			expect_equal(pv(e), alpha, tolerance = 1e-6, info = paste(lab, k))
			expect_gt(pv(e + inward * eps), alpha)
			expect_lte(pv(e - inward * eps), alpha)
		}
		# interior points are accepted, far exterior points rejected
		mid <- if (all(is.finite(ci))) mean(ci) else if (is.finite(ci[[1]])) ci[[1]] + 1 else ci[[2]] - 1
		expect_gt(pv(mid), alpha)
	}
})
