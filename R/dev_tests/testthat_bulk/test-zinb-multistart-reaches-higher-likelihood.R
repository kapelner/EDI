library(testthat)
library(EDI)

# v1.1.0-TODO-326 (2026-12-15): fast_zinb_cpp()'s fit_zinb() runs a deterministic multistart when its first fit
# ends at a boundary (the zero-inflation-off NegBinNoZI refit or the ZIP limit), near one (some fitted zero
# probability outside [0.0067, 0.9933]) or unconverged: an EM-style start, "split" starts that put zero inflation on
# one end of each zero-part column, and the two boundary models refit from the first fit, keeping the lowest
# negative log-likelihood (ties keep the first fit). In the 2026-12-15 stress of 1,016 fits this took the fits that
# end more than 1e-4 below the best pscl / glmmTMB likelihood from 43 to 1 (worst gap 1.02 -> 0.0019).
#
# The fixtures are three draws from that stress (seed k * 7919, see the TODO): a fit that stopped at the NegBinNoZI
# refit, one that stopped at an interior local optimum with finite theta, and a weighted one whose best fit is the ZIP
# limit with zero inflation in one treatment arm only. The reference values are glmmTMB's (pscl agrees to 1e-4).

zinb_native_available = function() {
	is.loaded("_EDI_fast_zinb_cpp", PACKAGE = "EDI")
}

zinb_multistart_case = function(which) {
	switch(which,
		no_zi_trap = list(
			w = c(0, 1, 0, 1, 0, 1, 0, 1, 1, 1, 0, 0, 0, 0, 0, 0, 1, 1, 1, 1),
			x1 = c(0.853938325747819, -2.20792212094936, -1.77121198425059, -0.0522048936618556, 1.14699068943011,
				-0.593115305122697, -0.533923894840222, -0.130271889305268, 1.15599937797814, 0.119517576868668,
				-1.62266967764969, -0.849517354021765, -0.477889794935969, 0.400086505471434, -0.878291536283845,
				2.19565391376065, -1.20002638100303, 1.46138488701854, 0.0975005880793015, -2.50555028664619),
			y = c(0, 0, 1, 2, 6, 11, 2, 5, 12, 7, 2, 2, 1, 1, 1, 3, 0, 1, 5, 0), wt = NULL),
		finite_theta_local = list(
			w = c(1, 1, 0, 0, 0, 1, 1, 0, 0, 1, 0, 0, 1, 0, 1, 1, 1, 0, 1, 0),
			x1 = c(0.141023158018551, -0.88931189844808, -0.799532613104319, 1.08897045203081, 0.401124113118309,
				1.04994688953056, -0.433176375827812, 0.683490023032426, -0.503109676621924, -1.34418784771613,
				-1.78047727691635, 0.782549710853947, 1.37459004073607, 1.4526615742799, -1.17699314627988,
				0.0194135679006878, -0.548970361363998, -0.0978068779523188, -1.11682353913726, -0.239447637861545),
			y = c(0, 7, 1, 0, 1, 1, 1, 1, 1, 2, 1, 1, 2, 0, 0, 3, 1, 0, 0, 2), wt = NULL),
		weighted_zip_split = list(
			w = c(0, 1, 1, 0, 0, 0, 0, 1, 1, 0, 0, 0, 1, 1, 1, 1, 0, 0, 0, 1),
			x1 = c(0.918714035184254, -1.314953025365, 0.785147273775325, 0.0559867834218403, -1.16238733459331,
				0.361165724635569, -0.324161900911716, 0.568563376557507, 0.219286630336589, 0.32219456103971,
				-0.527180628599363, 0.734563239604549, 0.126909247491277, -0.860379113790284, -0.165424656627265,
				-0.363091160923137, -0.132986591112174, 0.393116615788021, 0.673246810063288, -1.6231064031686),
			y = c(3, 0, 7, 2, 1, 3, 1, 0, 2, 3, 1, 3, 1, 1, 1, 0, 0, 0, 4, 1),
			wt = c(0.788932290048737, 2.38602283577978, 1.57033547679666, 0.47578677851382, 0.274555296854728,
				0.191086390066591, 0.146845142452638, 0.657671731467523, 1.88854240842482, 0.677226302506966,
				1.65166065592023, 1.34292792405758, 0.414709097210442, 1.01489547582139, 3.00857751429163,
				1.01101809235729, 0.342440509171052, 0.226633327615752, 1.61595174679229, 0.314181003850084)))
}

zinb_fit_case = function(cs, ...) {
	f = get("fast_zinb_cpp", envir = asNamespace("EDI"))
	X = cbind(1, cs$w, cs$x1)
	Xz = cbind(1, cs$w)
	f(X, Xz, cs$y, weights = cs$wt, ...)
}

zinb_check_against_pscl = function(cs, neg_ll) {
	skip_if_not_installed("pscl")
	wt = if (is.null(cs$wt)) rep(1, length(cs$y)) else cs$wt
	dat = data.frame(y = cs$y, w = cs$w, x1 = cs$x1, wt = wt)
	ref = suppressWarnings(pscl::zeroinfl(y ~ w + x1 | w, data = dat, dist = "negbin", weights = wt))
	# pscl's own optimizer stops at about 1e-4 relative accuracy; the native fit is never worse than that
	expect_lte(neg_ll, -as.numeric(stats::logLik(ref)) + 1e-4)
}

test_that("a fit that stopped at the zero-inflation-off (NegBinNoZI) refit now reaches the higher ZINB likelihood", {
	skip_if_not(zinb_native_available(), "native fast_zinb_cpp not loaded")
	cs = zinb_multistart_case("no_zi_trap")
	r = zinb_fit_case(cs)

	expect_true(r$converged)
	expect_false(isTRUE(r$zero_inflation_at_boundary))
	expect_identical(r$reduced_model, "")
	# the NegBinNoZI refit had neg_ll 41.8014; glmmTMB's optimum is 41.59835
	expect_lt(r$neg_ll, 41.7)
	expect_equal(r$neg_ll, 41.59835, tolerance = 1e-5)
	expect_equal(r$params[2L], 1.02367, tolerance = 1e-3)  # count-model treatment coefficient (was 0.8539)
	zinb_check_against_pscl(cs, r$neg_ll)

	# the estimate-only path runs the same fit, and the fit is deterministic
	expect_identical(zinb_fit_case(cs, estimate_only = TRUE)$params, r$params)
	expect_identical(zinb_fit_case(cs)$params, r$params)
})

test_that("a fit that stopped at a finite-theta local optimum now reaches the higher likelihood", {
	skip_if_not(zinb_native_available(), "native fast_zinb_cpp not loaded")
	cs = zinb_multistart_case("finite_theta_local")
	r = zinb_fit_case(cs)

	expect_true(r$converged)
	expect_identical(r$reduced_model, "")
	# the local optimum had neg_ll 28.9023; glmmTMB's optimum is 28.48707
	expect_lt(r$neg_ll, 28.8)
	expect_equal(r$neg_ll, 28.48707, tolerance = 1e-5)
	expect_equal(r$params[2L], 0.91878, tolerance = 1e-3)  # count-model treatment coefficient (was 0.6899)
	zinb_check_against_pscl(cs, r$neg_ll)
	expect_identical(zinb_fit_case(cs, estimate_only = TRUE)$params, r$params)
})

test_that("a weighted fit whose best model is the ZIP limit is no longer returned as the NegBinNoZI refit", {
	skip_if_not(zinb_native_available(), "native fast_zinb_cpp not loaded")
	cs = zinb_multistart_case("weighted_zip_split")
	r = zinb_fit_case(cs)

	expect_true(r$converged)
	expect_identical(r$reduced_model, "ZIP")
	expect_true(isTRUE(r$dispersion_at_poisson_boundary))
	# the NegBinNoZI refit had neg_ll 27.2093; glmmTMB's (theta -> infinity) optimum is 26.84731
	expect_equal(r$neg_ll, 26.84731, tolerance = 1e-5)
	expect_equal(r$params[2L], 0.28546, tolerance = 1e-3)  # count-model treatment coefficient (was 0.1684)
	expect_identical(zinb_fit_case(cs, estimate_only = TRUE)$params, r$params)
})
