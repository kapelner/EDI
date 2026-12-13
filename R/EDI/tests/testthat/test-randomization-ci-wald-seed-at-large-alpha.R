# Owner ruling 2026-12-12 (v1.1.0-TODO-299): the Wald / asymptotic seed intervals of the randomization CI search are
# built at level 1 - min(2 * alpha, 0.99) (edi_rand_ci_seed_alpha()). They used alpha * 2, which is not a valid
# level for alpha >= 0.5: on a class that validates alpha (InferenceContinOLS, InferenceCountPoisson, ...) the seed
# call failed, so the Wald seed and the Wald fallback interval silently disappeared there; on the others it gave a
# reversed interval. Below alpha = 0.495 the seed level is exactly alpha * 2, as before.

rcs_fixture = function(cls = "InferenceContinOLS", n = 20L, seed = 123L) {
	set.seed(seed)
	des = DesignFixedBernoulli$new(n = n, response_type = "continuous", seed = seed)
	des$add_all_subjects_to_experiment(data.frame(x = rnorm(n)))
	des$assign_w_to_all_subjects()
	des$add_all_subject_responses(des$get_w() + rnorm(n, sd = 0.5))
	inf = get(cls)$new(des)
	inf$num_cores = 1L
	list(inf = inf, priv = inf$.__enclos_env__$private)
}

test_that("the seed level is min(2 * alpha, 0.99): unchanged below alpha = 0.495, capped above", {
	seed_alpha = EDI:::edi_rand_ci_seed_alpha
	expect_identical(EDI:::EDI_RAND_CI_SEED_ALPHA_MAX, 0.99)
	for (a in c(0.001, 0.025, 0.05, 0.1, 0.3, 0.49)) expect_identical(seed_alpha(a), 2 * a, info = a)
	for (a in c(0.495, 0.5, 0.6, 0.9)) expect_identical(seed_alpha(a), 0.99, info = a)
	# the matching quantile is qnorm(1 - alpha) where the cap does not bind, and positive where it does
	expect_identical(EDI:::edi_rand_ci_seed_z(0.05), stats::qnorm(1 - 0.05))
	expect_gt(EDI:::edi_rand_ci_seed_z(0.6), 0)
})

test_that("alpha = 0.6: the Wald seed and the Wald fallback are there (they were NA with alpha * 2 = 1.2)", {
	f = rcs_fixture()
	wald = function(a) sort(as.numeric(f$inf$compute_ci(alpha = a, procedure = edi_wald(se = "class_default", df = "class_default"))))
	sc = f$priv$get_randomization_ci_seed_candidates(f$inf, 0.6)
	ref = wald(0.99)
	expect_true(all(is.finite(sc$wald_ci)))
	expect_true(all(is.finite(sc$asym_ci)))
	expect_equal(sc$wald_ci, ref, tolerance = 1e-10)
	# alpha = 0.05 keeps the 90% Wald seed
	expect_equal(f$priv$get_randomization_ci_seed_candidates(f$inf, 0.05)$wald_ci, wald(0.1), tolerance = 1e-10)

	ctrl = f$priv$normalize_randomization_ci_search_control(NULL, r = 201, pval_epsilon = 0.005)
	ctrl$mc_stop_threshold = 0.6   # as compute_rand_confidence_interval() sets it (mc_stop_threshold = alpha)
	set.seed(2)
	b = f$priv$build_randomization_ci_search_bounds(f$inf, r = 201L, alpha = 0.6, transform_arg = "none",
		permutations = NULL, ci_search_control = ctrl, ci_pval_cache = new.env())
	expect_identical(b$fallback_source, "wald")
	expect_equal(b$fallback_ci, ref, tolerance = 1e-10)
	expect_true(is.finite(b$l) && is.finite(b$u))
	expect_lt(b$l, b$est)
	expect_gt(b$u, b$est)
})

test_that("alpha = 0.6: compute_ci(procedure = edi_randomization()) gives a finite interval narrower than the 95% one", {
	skip_on_cran()
	f = rcs_fixture()
	set.seed(3)
	ci60 = as.numeric(f$inf$compute_ci(alpha = 0.6, procedure = edi_randomization(r = 201)))
	f2 = rcs_fixture()
	set.seed(3)
	ci05 = as.numeric(f2$inf$compute_ci(alpha = 0.05, procedure = edi_randomization(r = 201)))
	expect_true(all(is.finite(ci60)))
	expect_true(all(is.finite(ci05)))
	expect_lt(ci60[1L], ci60[2L])
	expect_lt(diff(ci60), diff(ci05))
})
