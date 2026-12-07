# v1.1.0-TODO-299 (unified_procedure_api.md §4, §4a, §4b, §6; Phase 2 family (d)): edi_exact() through
# the verbs. The Zhang combination is a spec argument (DECISION-v1.1.0-TODO-299k) refused for the other
# exact types; one-sided p-values (DECISION-v1.1.0-TODO-299a) for Fisher (conditional hypergeometric
# tail), Binomial (binomial tail) and Zhang (one-sided components combined by Fisher / min_p; Stouffer
# refused); test_statistic() on every exact p-value.

exact_fixture = function(class_name, kind) {
	des = unified_api_fixture_design("incidence", kind)
	inf = suppressWarnings(get(class_name, envir = asNamespace("EDI"))$new(des))
	try(inf$num_cores <- 1L, silent = TRUE)
	inf
}

exact_cases = function() list(
	list(cl = "InferenceIncidExactFisher", kind = "ibcrd"),
	list(cl = "InferenceIncidExactBinomial", kind = "kk14"),
	list(cl = "InferenceIncidExactZhang", kind = "kk14"),
	list(cl = "InferenceIncidExactZhang", kind = "bernoulli")
)

test_that("edi_exact() two-sided p-values and CIs equal the old exact methods", {
	for (cs in exact_cases()) {
		inf = exact_fixture(cs$cl, cs$kind)
		old_p = edi_test_removed_method(inf, "compute_exact_two_sided_pval_for_treatment_effect")()
		old_ci = suppressWarnings(edi_test_removed_method(inf, "compute_exact_confidence_interval")())
		expect_equal(as.numeric(inf$compute_pval(procedure = edi_exact())), as.numeric(old_p), tolerance = 1e-12, info = cs$cl)
		expect_equal(as.numeric(suppressWarnings(inf$compute_ci(procedure = edi_exact()))), as.numeric(old_ci), tolerance = 1e-10, info = cs$cl)
		# the default procedure of an exact class is edi_exact()
		expect_identical(procedure_used(inf$compute_pval())$family, "exact")
	}
})

test_that("edi_exact(combination = ) is the 1.0.x args_for_type of the Zhang test", {
	inf = exact_fixture("InferenceIncidExactZhang", "kk14")
	for (cmb in EDI:::EDI_EXACT_ZHANG_COMBINATIONS) {
		aft = list(Zhang = list(combination_method = cmb))
		expect_equal(as.numeric(inf$compute_pval(procedure = edi_exact(combination = cmb))),
			edi_test_removed_method(inf, "compute_exact_two_sided_pval_for_treatment_effect")(args_for_type = aft), tolerance = 1e-12, info = cmb)
		expect_equal(as.numeric(suppressWarnings(inf$compute_ci(procedure = edi_exact(combination = cmb)))),
			as.numeric(suppressWarnings(edi_test_removed_method(inf, "compute_exact_confidence_interval")(args_for_type = aft))), tolerance = 1e-10, info = cmb)
		expect_identical(procedure_used(inf$compute_pval(procedure = edi_exact(combination = cmb)))$args$combination, cmb)
	}
	# "auto" resolves to the 1.0.x default
	expect_identical(procedure_used(inf$compute_pval(procedure = edi_exact()))$args$combination, EDI:::EDI_EXACT_ZHANG_DEFAULT_COMBINATION)
	# the schema rejects an unknown combination at construction
	expect_error(edi_exact(combination = "Tippett"), class = "edi_invalid_argument")
})

test_that("a combination is refused for the non-Zhang exact types", {
	for (cl in c("InferenceIncidExactFisher", "InferenceIncidExactBinomial")) {
		inf = exact_fixture(cl, if (cl == "InferenceIncidExactFisher") "ibcrd" else "kk14")
		expect_identical(procedure_used(inf$compute_pval(procedure = edi_exact()))$args$combination, "not_applicable")
		expect_error(inf$compute_pval(procedure = edi_exact(combination = "Stouffer")), class = "edi_unsupported_procedure")
		expect_error(inf$compute_ci(procedure = edi_exact(combination = "min_p")), class = "edi_unsupported_procedure")
	}
	inf = exact_fixture("InferenceIncidExactFisher", "ibcrd")
	expect_error(inf$compute_pval(procedure = edi_exact(type = "Zhang")), class = "edi_unsupported_procedure")
})

test_that("Fisher and Binomial one-sided p-values: discrete duality and the two-sided rule", {
	for (cs in exact_cases()[1:2]) {
		inf = exact_fixture(cs$cl, cs$kind)
		for (d in c(-0.5, 0, 0.7)) {
			p2 = as.numeric(inf$compute_pval(procedure = edi_exact(), delta = d))
			pg = as.numeric(inf$compute_pval(procedure = edi_exact(), delta = d, alternative = "greater"))
			pl = as.numeric(inf$compute_pval(procedure = edi_exact(), delta = d, alternative = "less"))
			# p_greater + p_less = 1 + P(X = x) >= 1 (discrete reference distribution)
			expect_gte(pg + pl, 1 - 1e-12)
			expect_lte(pg + pl, 2)
			if (cs$cl == "InferenceIncidExactBinomial") {
				# the equal-tail two-sided rule is twice the smaller tail
				expect_equal(p2, min(1, 2 * min(pg, pl)), tolerance = 1e-12)
				st = test_statistic(inf$compute_pval(procedure = edi_exact(), delta = d, alternative = "greater"))
				expect_equal(pg + pl - 1, stats::dbinom(st$statistic, st$df, stats::plogis(d)), tolerance = 1e-12)
			}
		}
	}
	# Fisher's one-sided p-value is fisher.test()'s
	inf = exact_fixture("InferenceIncidExactFisher", "ibcrd")
	des = unified_api_fixture_design("incidence", "ibcrd")
	tab = table(factor(des$get_w(), c(1, 0)), factor(des$get_y(), c(1, 0)))
	for (alt in c("greater", "less")) {
		expect_equal(as.numeric(inf$compute_pval(procedure = edi_exact(), delta = 0.3, alternative = alt)),
			stats::fisher.test(tab, or = exp(0.3), alternative = alt)$p.value, tolerance = 1e-12, info = alt)
	}
})

test_that("exact one-sided p-values move in opposite directions as delta crosses the estimate", {
	for (cs in exact_cases()) {
		inf = exact_fixture(cs$cl, cs$kind)
		combos = if (cs$cl == "InferenceIncidExactZhang") EDI:::EDI_EXACT_ZHANG_ONE_SIDED_COMBINATIONS else "auto"
		for (cmb in combos) {
			sp = edi_exact(combination = cmb)
			ds = c(-3, -1, 0, 1, 3)
			pg = vapply(ds, function(d) as.numeric(inf$compute_pval(procedure = sp, delta = d, alternative = "greater")), 0)
			pl = vapply(ds, function(d) as.numeric(inf$compute_pval(procedure = sp, delta = d, alternative = "less")), 0)
			# "greater" (log OR above delta) loses evidence as delta rises; "less" gains it
			expect_true(all(diff(pg) >= -1e-12), info = paste(cs$cl, cs$kind, cmb))
			expect_true(all(diff(pl) <= 1e-12), info = paste(cs$cl, cs$kind, cmb))
			expect_lt(pg[1], pg[length(ds)])
			expect_gt(pl[1], pl[length(ds)])
		}
	}
})

test_that("Fisher and Binomial exact CIs are the inversion of the one-sided tests at alpha / 2", {
	for (cs in exact_cases()[1:2]) {
		inf = exact_fixture(cs$cl, cs$kind)
		ci = as.numeric(suppressWarnings(inf$compute_ci(procedure = edi_exact(), alpha = 0.1)))
		skip_if_not(all(is.finite(ci)))
		expect_equal(as.numeric(inf$compute_pval(procedure = edi_exact(), delta = ci[1], alternative = "greater")), 0.05, tolerance = 1e-3, info = cs$cl)
		expect_equal(as.numeric(inf$compute_pval(procedure = edi_exact(), delta = ci[2], alternative = "less")), 0.05, tolerance = 1e-3, info = cs$cl)
	}
})

test_that("one-sided Zhang combines one-sided component p-values; Stouffer is refused", {
	inf = exact_fixture("InferenceIncidExactZhang", "kk14")
	st = EDI:::zhang_get_exact_stats(inf)
	expect_gt(st$m, 0L)
	expect_gt(st$nRT * st$nRC, 0L)
	d = 0.2
	pM = EDI:::zhang_compute_exact_one_sided_pval_matched_pairs(inf, d, "greater")
	pR = EDI:::zhang_compute_exact_one_sided_pval_reservoir(inf, d, "greater")
	expect_equal(as.numeric(inf$compute_pval(procedure = edi_exact(combination = "Fisher"), delta = d, alternative = "greater")),
		stats::pchisq(-2 * (log(pM) + log(pR)), df = 4, lower.tail = FALSE), tolerance = 1e-12)
	expect_equal(as.numeric(inf$compute_pval(procedure = edi_exact(combination = "min_p"), delta = d, alternative = "greater")),
		1 - (1 - min(pM, pR))^2, tolerance = 1e-12)
	expect_error(inf$compute_pval(procedure = edi_exact(combination = "Stouffer"), alternative = "greater"), class = "edi_unsupported_procedure")
	expect_no_error(inf$compute_pval(procedure = edi_exact(combination = "Stouffer")))
	# Bernoulli design (reservoir only): the one-sided Zhang test is the one-sided Fisher test
	inf_b = exact_fixture("InferenceIncidExactZhang", "bernoulli")
	des = unified_api_fixture_design("incidence", "bernoulli")
	tab = table(factor(des$get_w(), c(1, 0)), factor(des$get_y(), c(1, 0)))
	expect_equal(as.numeric(inf_b$compute_pval(alternative = "less", delta = -0.4)),
		stats::fisher.test(tab, or = exp(-0.4), alternative = "less")$p.value, tolerance = 1e-12)
})

test_that("test_statistic() on exact p-values", {
	inf = exact_fixture("InferenceIncidExactFisher", "ibcrd")
	st = test_statistic(inf$compute_pval(procedure = edi_exact()))
	des = unified_api_fixture_design("incidence", "ibcrd")
	expect_identical(st$name, "treated_events")
	expect_equal(st$statistic, sum(des$get_y()[des$get_w() == 1]))
	inf = exact_fixture("InferenceIncidExactBinomial", "kk14")
	st = test_statistic(inf$compute_pval())
	expect_identical(st$name, "discordant_pairs_treated_event")
	expect_true(st$statistic <= st$df)
	inf = exact_fixture("InferenceIncidExactZhang", "kk14")
	st = test_statistic(inf$compute_pval(procedure = edi_exact(combination = "Fisher")))
	expect_identical(st$name, "chisq")
	expect_identical(st$df, 4)
	expect_equal(stats::pchisq(st$statistic, 4, lower.tail = FALSE), as.numeric(inf$compute_pval(procedure = edi_exact(combination = "Fisher"))), tolerance = 1e-12)
	st = test_statistic(inf$compute_pval(procedure = edi_exact(combination = "Stouffer")))
	expect_identical(st$name, "z")
	expect_equal(2 * stats::pnorm(-abs(st$statistic)), as.numeric(inf$compute_pval(procedure = edi_exact(combination = "Stouffer"))), tolerance = 1e-12)
})

# ---- the exact Jonckheere-Terpstra test (DECISION-v1.1.0-TODO-299q) ----------------------------------------

jt_design = function(effect) {
	n = 40L; set.seed(20261206L)
	des = DesignFixediBCRD$new(response_type = "ordinal", n = n, seed = 20261206L)
	des$add_all_subjects_to_experiment(data.frame(x1 = stats::rnorm(n)))
	des$assign_w_to_all_subjects()
	w = as.integer(des$get_w() == 1)
	set.seed(20261207L)
	des$add_all_subject_responses(as.integer(cut(effect * w + stats::rlogis(n), c(-Inf, -0.8, 0.3, 1.3, Inf), labels = FALSE)))
	des
}

# Until the coordinator's capability / class-support entry lands (exact_test on the JT class), the verb is
# exercised under a temporary, restored patch of the class-support table and the object's capability cache.
jt_with_exact_support = function(inf, env = parent.frame()) {
	ns = asNamespace("EDI")
	cl = "InferenceOrdinalJonckheereTerpstraTest"
	pr = inf$.__enclos_env__$private
	if (!("Jonckheere_Terpstra" %in% ns$EDI_UNIFIED_CLASS_SUPPORT[[cl]]$exact_types)) {
		old = ns$EDI_UNIFIED_CLASS_SUPPORT
		S = old
		S[[cl]]$exact_types = "Jonckheere_Terpstra"
		S[[cl]]$capabilities = union(S[[cl]]$capabilities, "exact_test")
		unlockBinding("EDI_UNIFIED_CLASS_SUPPORT", ns)
		assign("EDI_UNIFIED_CLASS_SUPPORT", S, envir = ns)
		withr::defer({ assign("EDI_UNIFIED_CLASS_SUPPORT", old, envir = ns); lockBinding("EDI_UNIFIED_CLASS_SUPPORT", ns) }, envir = env)
	}
	pr$unified_static_caps = union(EDI:::get_effective_capabilities(cl, pr$des_obj), "exact_test")
	inf
}

test_that("the JT class declares the exact type; its exact p-value for every alternative", {
	inf = InferenceOrdinalJonckheereTerpstraTest$new(jt_design(0.8))
	pr = inf$.__enclos_env__$private
	expect_identical(pr$supported_exact_types(), "Jonckheere_Terpstra")
	expect_true("Jonckheere_Terpstra" %in% EDI:::EDI_UNIFIED_FAMILY_SCHEMA$exact$args$type$values)
	old = edi_test_removed_method(inf, "compute_exact_two_sided_pval_for_treatment_effect")()
	p2 = pr$compute_exact_pval_impl(alternative = "two.sided")
	pg = pr$compute_exact_pval_impl(alternative = "greater")
	pl = pr$compute_exact_pval_impl(alternative = "less")
	expect_equal(as.numeric(p2), old, tolerance = 1e-14)
	expect_equal(as.numeric(pg), pr$cached_values$p_upper, tolerance = 1e-14)
	expect_equal(as.numeric(pl), pr$cached_values$p_lower, tolerance = 1e-14)
	# discrete duality: the tails overlap by P(U = u_obs); the two-sided value is twice the smaller tail
	expect_gte(as.numeric(pg + pl), 1 - 1e-12)
	expect_equal(as.numeric(p2), min(1, 2 * min(pg, pl)), tolerance = 1e-14)
	expect_equal(attr(pg, "statistic")$statistic, pr$cached_values$jt_u_stat, tolerance = 1e-12)
	expect_error(pr$compute_exact_pval_impl(delta = 0.1, alternative = "greater"), class = "edi_unsupported_procedure")
})

test_that("exact JT one-sided p-values point the way of the estimate", {
	for (eff in c(1.2, -1.2)) {
		inf = InferenceOrdinalJonckheereTerpstraTest$new(jt_design(eff))
		pr = inf$.__enclos_env__$private
		est = as.numeric(inf$compute_estimate())
		pg = as.numeric(pr$compute_exact_pval_impl(alternative = "greater"))
		pl = as.numeric(pr$compute_exact_pval_impl(alternative = "less"))
		expect_identical(pg < pl, est > 0, info = eff)
		u = attr(pr$compute_exact_pval_impl(alternative = "greater"), "statistic")$statistic
		expect_identical(u > pr$cached_values$jt_n_treat * pr$cached_values$jt_n_control / 2, est > 0)
	}
})

test_that("edi_exact(type = \"Jonckheere_Terpstra\") through the verbs: p-values only, JT class only", {
	inf = jt_with_exact_support(InferenceOrdinalJonckheereTerpstraTest$new(jt_design(0.8)))
	p2 = inf$compute_pval(procedure = edi_exact())
	expect_identical(procedure_used(p2)$args$type, "Jonckheere_Terpstra")
	expect_equal(as.numeric(p2), edi_test_removed_method(inf, "compute_exact_two_sided_pval_for_treatment_effect")(), tolerance = 1e-14)
	pr = inf$.__enclos_env__$private
	expect_equal(as.numeric(inf$compute_pval(procedure = edi_exact(), alternative = "greater")), pr$cached_values$p_upper, tolerance = 1e-14)
	expect_equal(as.numeric(inf$compute_pval(procedure = edi_exact(), alternative = "less")), pr$cached_values$p_lower, tolerance = 1e-14)
	expect_identical(test_statistic(p2)$name, "U")
	# no exact CI: refused through the registry
	expect_error(inf$compute_ci(procedure = edi_exact()), class = "edi_unsupported_procedure")
	expect_error(inf$compute_pval(procedure = edi_exact(), delta = 0.2), class = "edi_unsupported_procedure")
	expect_error(inf$compute_pval(procedure = edi_exact(combination = "Fisher")), class = "edi_unsupported_procedure")
	# other exact classes refuse the type
	expect_error(exact_fixture("InferenceIncidExactFisher", "ibcrd")$compute_pval(procedure = edi_exact(type = "Jonckheere_Terpstra")), class = "edi_unsupported_procedure")
})
