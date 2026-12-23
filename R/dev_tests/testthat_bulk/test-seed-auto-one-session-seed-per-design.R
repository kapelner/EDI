library(testthat)
library(EDI)

# v1.1.0-TODO-328 (DECISION-v1.1.0-TODO-328 (b)): with no seed on the Inference object or on the design,
# seed = "auto" draws one integer from the session RNG once per DESIGN, stores it on the design, and every
# Inference object on that design resolves it (so they share the design's cached randomization draws). An
# object seed, a spec seed and a design seed each override it; a failed validation leaves the session RNG
# and the design's stored seed untouched; a duplicated design keeps the stored seed; InferenceSuite's
# per-task seeding is unchanged.

seed_per_design_fixture = function(design_seed = NULL, n = 30L) {
	old = if (exists(".Random.seed", envir = globalenv(), inherits = FALSE)) get(".Random.seed", envir = globalenv()) else NULL
	on.exit(if (!is.null(old)) assign(".Random.seed", old, envir = globalenv()), add = TRUE)
	set.seed(328)
	X = data.frame(x1 = rnorm(n))
	d = DesignFixediBCRD$new(response_type = "continuous", n = n, seed = design_seed, verbose = FALSE)
	d$add_all_subjects_to_experiment(X)
	d$assign_w_to_all_subjects()
	d$add_all_subject_responses(X$x1 + 0.5 * d$get_w() + rnorm(n))
	d
}
session_seed_of = function(d) d$.__enclos_env__$private$unified_session_seed
perm_cache_of = function(d) d$.__enclos_env__$private$permutations_cache
rand_pval = function(inf, ...) inf$compute_pval(procedure = edi_randomization(r = 59, ...), control = edi_control(show_progress = FALSE))

test_that("two classes on one unseeded design resolve one seed, share one cached draw set and the same w_mat", {
	d = seed_per_design_fixture()
	expect_null(d$.__enclos_env__$private$seed)
	expect_null(session_seed_of(d))
	ols = InferenceContinOLS$new(d, verbose = FALSE)
	md = InferenceAllSimpleMeanDiffPooledVar$new(d, verbose = FALSE)
	set.seed(1)
	p1 = rand_pval(ols)
	s = session_seed_of(d)
	expect_true(is.integer(s) && length(s) == 1L)
	expect_identical(as.integer(attr(p1, "seed", exact = TRUE)), s)
	keys_after_first = names(perm_cache_of(d))
	expect_length(keys_after_first, 1L)
	expect_true(grepl(paste0("|", s, "|"), keys_after_first, fixed = TRUE))
	# a different session RNG state before the second class does not matter: the stored seed is reused
	set.seed(999); runif(7)
	p2 = rand_pval(md)
	expect_identical(as.integer(attr(p2, "seed", exact = TRUE)), s)
	expect_identical(session_seed_of(d), s)
	expect_identical(names(perm_cache_of(d)), keys_after_first)
	# both objects' randomization tests use the identical assignment matrix
	w_ols = EDI:::edi_unified_with_state(ols, ols$.__enclos_env__$private, list(seed = s),
		function() ols$.__enclos_env__$private$generate_permutations(59L))$w_mat
	w_md = EDI:::edi_unified_with_state(md, md$.__enclos_env__$private, list(seed = s),
		function() md$.__enclos_env__$private$generate_permutations(59L))$w_mat
	expect_identical(w_ols, w_md)
	expect_identical(w_ols, perm_cache_of(d)[[keys_after_first]]$w_mat)
	# the resolution itself, for the other resampling families, gives the same design seed
	expect_identical(EDI:::edi_validate_call("ci", md, list(procedure = edi_bootstrap()))$spec$args$seed, s)
	# and once drawn, resolving it no longer touches the session RNG
	set.seed(5); before = .Random.seed
	EDI:::edi_validate_call("pval", InferenceContinOLS$new(d, verbose = FALSE), list(procedure = edi_randomization()))
	expect_identical(.Random.seed, before)
})

test_that("an object seed, a spec seed and a design seed each override the design's stored session seed", {
	d = seed_per_design_fixture()
	base = InferenceContinOLS$new(d, verbose = FALSE)
	rand_pval(base)
	s = session_seed_of(d)
	# object seed (set_seed() and the constructor's seed)
	o = InferenceContinOLS$new(d, verbose = FALSE); o$set_seed(11L)
	expect_identical(as.integer(attr(rand_pval(o), "seed", exact = TRUE)), 11L)
	expect_identical(EDI:::edi_validate_call("ci", o, list(procedure = edi_bootstrap()))$spec$args$seed, 11L)
	# spec seed
	p_spec = rand_pval(InferenceAllSimpleMeanDiffPooledVar$new(d, verbose = FALSE), seed = 5L)
	expect_identical(as.integer(attr(p_spec, "seed", exact = TRUE)), 5L)
	# each override kept its own cached draws; the stored session seed is unchanged
	expect_identical(session_seed_of(d), s)
	expect_gte(length(perm_cache_of(d)), 3L)
	# design seed: the session draw is never made and the session RNG is not touched
	d7 = seed_per_design_fixture(design_seed = 7L)
	set.seed(3); before = .Random.seed
	p7 = rand_pval(InferenceContinOLS$new(d7, verbose = FALSE))
	expect_identical(.Random.seed, before)
	expect_identical(as.integer(attr(p7, "seed", exact = TRUE)), 7L)
	expect_null(session_seed_of(d7))
})

test_that("a failed validation leaves the session RNG and the design's stored seed untouched", {
	d = seed_per_design_fixture()
	inf = InferenceContinOLS$new(d, verbose = FALSE)
	set.seed(10); before = .Random.seed
	# a bootstrap CI with B too small for alpha is refused after seed = "auto" was resolved
	expect_error(inf$compute_ci(alpha = 0.05, procedure = edi_param_bootstrap(B = 5L)))
	expect_null(session_seed_of(d))
	expect_identical(.Random.seed, before)
	# a seed the design already holds survives a failed call
	rand_pval(inf)
	s = session_seed_of(d)
	inf2 = InferenceContinOLS$new(d, verbose = FALSE)
	set.seed(11); before = .Random.seed
	expect_error(inf2$compute_ci(alpha = 0.05, procedure = edi_param_bootstrap(B = 5L)))
	expect_identical(session_seed_of(d), s)
	expect_identical(.Random.seed, before)
})

test_that("a duplicated design keeps the stored session seed and its cached draws", {
	d = seed_per_design_fixture()
	p = rand_pval(InferenceContinOLS$new(d, verbose = FALSE))
	s = session_seed_of(d)
	d2 = d$duplicate()
	expect_identical(session_seed_of(d2), s)
	expect_identical(perm_cache_of(d2), perm_cache_of(d))
	p2 = rand_pval(InferenceContinOLS$new(d2, verbose = FALSE))
	expect_identical(as.integer(attr(p2, "seed", exact = TRUE)), s)
	expect_identical(edi_result_strip(p2), edi_result_strip(p))
	# a duplicate of a seeded design has no seed of its own (as before) and draws its own session seed
	d7 = seed_per_design_fixture(design_seed = 7L)
	d7c = d7$duplicate()
	expect_null(d7c$.__enclos_env__$private$seed)
	expect_null(session_seed_of(d7c))
	rand_pval(InferenceContinOLS$new(d7c, verbose = FALSE))
	expect_false(is.null(session_seed_of(d7c)))
	expect_null(session_seed_of(d7))
})

test_that("an inference duplicate (resampling worker copy) shares the design and resolves the same seed", {
	d = seed_per_design_fixture()
	inf = InferenceContinOLS$new(d, verbose = FALSE)
	p = rand_pval(inf)
	w = inf$duplicate()
	expect_identical(as.integer(attr(rand_pval(w), "seed", exact = TRUE)), session_seed_of(d))
})

test_that("InferenceSuite per-task seeding is unchanged: tasks do not read or keep the design's session seed", {
	d = seed_per_design_fixture()
	rand_pval(InferenceContinOLS$new(d, verbose = FALSE))
	s = session_seed_of(d)
	cache_keys = names(perm_cache_of(d))
	run = function(des) {
		suite = InferenceSuite$new(des)
		set.seed(7L)
		res = NULL
		utils::capture.output(res <- suppressWarnings(suppressMessages(suite$run_all_inference(
			quantities = "pval", screen = TRUE, html = FALSE, plots = FALSE, output_dir = tempdir(), num_cores = 1L,
			classes = c("InferenceAllSimpleAverageDiff", "InferenceContinOLS"), procedures = list(edi_randomization()), r = 19L))))
		tab = EDI:::run_all_inference_wide(res$results)
		tab[order(tab$inference_class, tab$request), c("inference_class", "request", "pval")]
	}
	with_stored = run(d)
	# the design's own stored seed and cache are put back
	expect_identical(session_seed_of(d), s)
	expect_identical(names(perm_cache_of(d)), cache_keys)
	# the same run on a fresh design (no stored seed) gives the same task results
	fresh = run(seed_per_design_fixture())
	rownames(with_stored) = rownames(fresh) = NULL
	expect_identical(with_stored, fresh)
})
