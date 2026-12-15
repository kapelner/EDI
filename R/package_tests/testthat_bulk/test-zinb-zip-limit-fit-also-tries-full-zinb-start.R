library(testthat)
library(EDI)

# DECISION-v1.1.0-TODO-321f (owner, 2026-12-15): when fast_zinb_cpp()'s fit ends at the ZIP limit
# (theta -> infinity, reduced_model "ZIP"), the kernel also fits from full-ZINB starts (the ZIP
# coefficients with a moment estimate of theta; a negative-binomial start with small zero inflation)
# and keeps the higher likelihood. A tie keeps the ZIP-limit fit, so true ZIP data still returns the
# boundary solution.
#
# The weighted fixture below is the draw from the 2026-12-15 glmmTMB-removal stress (Bayesian-bootstrap
# Dirichlet weights, set 5 draw 12) where the ZIP-limit rule stopped at neg_ll 30.7548, 0.14 above the
# finite-theta optimum glmmTMB found (neg_ll 30.6103, log(theta) = 1.4935).
#
# v1.1.0-TODO-326 (2026-12-15), re-pinned per DECISION-v1.1.0-TODO-321h: the kernel's multistart now goes
# past glmmTMB's optimum to neg_ll 30.34353, with the zero part on a separation ridge (zero-part
# coefficients about 323 / -1184 / 1378, a step in x1) and log(theta) 0.93403. Old -> new: neg_ll 30.61027
# -> 30.34353, log(theta) 1.493477 -> 0.934031, treatment coefficient -0.33875 -> -0.31272. glmmTMB stays a
# reference only through the likelihood (the native fit is never below it).

zinb_native_available = function() {
	is.loaded("_EDI_fast_zinb_cpp", PACKAGE = "EDI")
}

zinb_zip_limit_case = function() {
	X = cbind(1,
		c(1, 0, 1, 0, 0, 1, 0, 1, 0, 1, 1, 0, 1, 1, 1, 0, 0, 0, 1, 0, 1, 1, 1, 0, 0, 0, 1, 0, 1, 1, 1, 1, 0, 1, 0, 1, 1, 0, 0, 0),
		c(0.11713669855841, 0.331902984203362, -0.219743199833013, -0.404341987829203, -0.646019089757559,
		  -1.10092669762085, -0.020241069043869, -0.859630180877858, -1.24813589456517, 2.08046467872013,
		  0.63564931626228, -0.474171062957135, -0.0181417348527479, 0.441775611781082, -1.14360648545507,
		  -0.172139535375201, 0.716705365915455, -0.300312640739018, 0.261740459312881, 1.04684836534501,
		  -0.916638037096082, 0.586896707329168, 0.138686722500672, -1.93711314195595, 0.673225746062365,
		  0.560845429943011, 1.23830017767695, 1.56466927198394, -0.779781577827863, 0.501977447226336,
		  0.403897028225053, 0.301689808510134, 2.0292713810532, 0.238581797721261, 0.655855469527304,
		  -0.234534097763191, 0.547983778406361, -0.612386508252508, 0.038265931888127, 1.26865712441251))
	y = c(0, 0, 0, 3, 0, 0, 0, 0, 0, 0, 0, 1, 3, 0, 5, 0, 0, 0, 0, 0, 0, 2, 0, 0, 0, 0, 0,
		0, 1, 0, 0, 2, 0, 2, 0, 0, 0, 2, 0, 0)
	wt = c(1.69001846370679, 0.180974125942043, 0.517717763522554, 1.22349552246221, 3.0535662676109,
		2.93643430060511, 0.0406948930691507, 0.236604932102845, 0.022410811987554, 0.525534987744399,
		4.87168328744437, 1.45432085126537, 0.556635675247435, 0.379152244850155, 0.321650352600835,
		0.608436558610979, 0.220862772548032, 0.0968633839497344, 0.0437674799869406, 0.0252944798506789,
		0.230572662926941, 0.366303482102809, 1.09729678259403, 0.676701779549123, 0.288382550432127,
		1.12067539355233, 0.60935718510632, 1.38712467500172, 1.93026901986688, 0.186993076401202,
		0.156855001412838, 0.269362989843659, 2.54229707141537, 4.72049818731651, 0.987496780416747,
		0.821805742819635, 0.31283790821649, 0.435100856896998, 2.72342882861804, 0.13052087040213)
	list(X = X, y = y, wt = wt)
}

test_that("a weighted fit that used to stop at the ZIP limit now reaches the higher finite-theta likelihood", {
	skip_if_not(zinb_native_available(), "native fast_zinb_cpp not loaded")
	f = get("fast_zinb_cpp", envir = asNamespace("EDI"))
	cs = zinb_zip_limit_case()

	r = f(cs$X, cs$X, cs$y, weights = cs$wt)

	expect_true(r$converged)
	expect_false(isTRUE(r$dispersion_at_poisson_boundary))
	expect_identical(r$reduced_model, "")
	# the ZIP-limit solution had neg_ll 30.7548; glmmTMB's finite-theta optimum is 30.61027
	expect_lt(r$neg_ll, 30.61027)
	expect_equal(r$neg_ll, 30.34353, tolerance = 1e-5)
	expect_equal(r$params[7L], 0.934031, tolerance = 1e-3)  # log(theta) (glmmTMB: 1.493477)
	expect_equal(r$params[2L], -0.312718, tolerance = 1e-3)  # count-model treatment coefficient (glmmTMB: -0.33875)

	# the estimate-only path runs the same fit
	r_est = f(cs$X, cs$X, cs$y, weights = cs$wt, estimate_only = TRUE)
	expect_identical(r_est$params, r$params)

	# deterministic
	expect_identical(f(cs$X, cs$X, cs$y, weights = cs$wt)$params, r$params)
})

test_that("true ZIP data still returns the Poisson-boundary (ZIP) solution, matching pscl's ZIP fit", {
	skip_if_not(zinb_native_available(), "native fast_zinb_cpp not loaded")
	f = get("fast_zinb_cpp", envir = asNamespace("EDI"))
	set.seed(3212L); n = 300L
	w = rbinom(n, 1, 0.5); x1 = rnorm(n)
	X = cbind(1, w, x1); Xz = cbind(1, w)
	y = rpois(n, exp(0.5 + 0.4 * w + 0.3 * x1)) * rbinom(n, 1, 0.6)

	r = f(X, Xz, y)

	expect_true(r$converged)
	expect_true(isTRUE(r$dispersion_at_poisson_boundary))
	expect_identical(r$reduced_model, "ZIP")
	expect_equal(r$params[6L], log(1e4), tolerance = 1e-12)  # kNegBinPoissonBoundaryLogTheta
	expect_identical(r$covariance_type, "observed_conditional_on_poisson_boundary")

	skip_if_not_installed("pscl")
	ref = suppressWarnings(pscl::zeroinfl(y ~ w + x1 | w, data = data.frame(y = y, w = w, x1 = x1), dist = "poisson"))
	# pscl's own optimizer stops at about 1e-4 relative accuracy
	expect_equal(unname(r$params[1:5]), unname(suppressWarnings(coef(ref))), tolerance = 1e-3)
})
