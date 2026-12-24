# v1.1.0-TODO-299, Phase 4 item R2 (unified_procedure_api.md §3, §14 "Roadmap-audit additions"): the estimand
# registry (unified_api_estimand.R). The package-level schema (scale, no-effect value, delta rule, Suite tag,
# randomization-testable flag, arguments), the edi_estimand() spec and its string shorthand, the resolved spec
# in the memo key and in procedure_used(), the per-class declaration fields (default_estimand,
# families_by_estimand, derived no_effect_by_estimand / delta_shift_by_estimand), the naming table keyed by
# (class, estimand), and DECISION-v1.1.0-TODO-299t (c): the randomization families' sharp-null shift comes from
# the estimand's scale and equals the 1.0.x "auto" transform for every class and its default estimand.

library(testthat)
library(EDI)

support_tbl = function() EDI:::EDI_UNIFIED_CLASS_SUPPORT

test_that("the estimand schema registers today's estimands with valid fields and no arguments", {
	nm = EDI:::edi_estimand_names()
	expect_identical(nm, c("conditional", "marginal_mean_diff", "marginal_ratio"))
	for (e in nm) {
		info = EDI:::edi_estimand_info(e)
		expect_true(identical(info$scale, "class") || info$scale %in% EDI:::EDI_ESTIMAND_SCALES, info = e)
		expect_true(identical(info$delta, "class") || info$delta %in% EDI:::EDI_ESTIMAND_DELTA_RULES, info = e)
		expect_true(is.logical(info$randomization_testable) && length(info$randomization_testable) == 1L, info = e)
		expect_identical(info$args, list(), info = e)
	}
	expect_true(EDI:::edi_estimand_info("conditional")$randomization_testable)
	expect_false(EDI:::edi_estimand_info("marginal_mean_diff")$randomization_testable)
	expect_false(EDI:::edi_estimand_info("marginal_ratio")$randomization_testable)
	expect_identical(EDI:::edi_estimand_info("marginal_ratio")$scale, "ratio")
	expect_null(EDI:::edi_estimand_info("risk_difference"))
	# every scale's shift is a 1.0.x shift model
	expect_true(all(EDI:::EDI_ESTIMAND_SCALE_SHIFT %in% names(EDI:::EDI_RAND_SHIFT_TRANSFORM)))
	# the declared families-by-verb constant is the registered family schema
	sch = EDI:::EDI_UNIFIED_FAMILY_SCHEMA
	for (v in names(EDI:::EDI_UNIFIED_FAMILIES_BY_VERB)) {
		reg = Filter(function(f) v %in% sch[[f]]$verbs, ls(sch))
		expect_setequal(EDI:::EDI_UNIFIED_FAMILIES_BY_VERB[[v]], reg)
	}
})

test_that("edi_estimand(): string shorthand, case, unknown names and arguments, printing", {
	e = edi_estimand("conditional")
	expect_s3_class(e, "edi_estimand")
	expect_identical(e$estimand, "conditional")
	expect_identical(edi_estimand("Marginal_Mean_Diff")$estimand, "marginal_mean_diff")
	expect_identical(format(e), "edi_estimand(\"conditional\")")
	expect_output(print(edi_estimand("marginal_ratio")), "edi_estimand(\"marginal_ratio\")", fixed = TRUE)
	err = tryCatch(edi_estimand("risk_difference"), error = function(e) e)
	expect_s3_class(err, "edi_estimand_not_supported")
	expect_s3_class(err, "edi_invalid_argument")
	expect_error(edi_estimand("conditional", time = 12), class = "edi_invalid_argument")
	expect_error(edi_estimand("conditional", 12), class = "edi_invalid_argument")
	expect_identical(EDI:::edi_as_estimand("auto"), "auto")
	expect_identical(EDI:::edi_as_estimand("conditional"), e)
	expect_error(EDI:::edi_as_estimand(3), class = "edi_invalid_argument")
	expect_error(EDI:::edi_as_estimand("bogus"), class = "edi_estimand_not_supported")
})

test_that("a parameterised estimand's arguments are schema-checked, resolved and keyed", {
	# a test-only registration (removed at the end), as the plans that add e.g. survival_diff_at will do
	on.exit({
		rm("test_time_point", envir = EDI:::EDI_ESTIMAND_SCHEMA)
		assign(".order", setdiff(get(".order", envir = EDI:::EDI_ESTIMAND_SCHEMA), "test_time_point"), envir = EDI:::EDI_ESTIMAND_SCHEMA)
	}, add = TRUE)
	EDI:::edi_register_estimand("test_time_point", scale = "additive", no_effect = 0, delta = "real_line_shift",
		tag = "test_time_point", randomization_testable = FALSE,
		args = list(time = EDI:::edi_schema_arg("number", lower = 0, resolve = function(inf, spec) 7)))
	expect_identical(edi_estimand("test_time_point", time = 12)$args$time, 12)
	expect_error(edi_estimand("test_time_point", time = -1), class = "edi_invalid_argument")
	expect_identical(format(edi_estimand("test_time_point", time = 12)), "edi_estimand(\"test_time_point\", time = 12)")
	sup = list(estimands = c("conditional", "test_time_point"), default_estimand = "conditional")
	ols = unified_api_fixture_object("InferenceContinOLS")
	r = EDI:::edi_resolve_estimand(ols, sup, edi_estimand("test_time_point"), "w")
	expect_identical(r$args$time, 7)
	expect_true(isTRUE(attr(r, "resolved")))
	expect_false(identical(EDI:::edi_estimand_key(edi_estimand("test_time_point", time = 1)),
		EDI:::edi_estimand_key(edi_estimand("test_time_point", time = 2))))
	expect_error(EDI:::edi_resolve_estimand(ols, list(estimands = "conditional"), edi_estimand("test_time_point", time = 1), "w"),
		class = "edi_estimand_not_supported")
})

test_that("the verbs take the spec or its shorthand; auto is the class default; the spec is keyed and printed", {
	skip_on_cran()
	pois = unified_api_fixture_object("InferenceCountPoisson")
	a = pois$compute_ci(estimand = "marginal_mean_diff")
	b = pois$compute_ci(estimand = edi_estimand("marginal_mean_diff"))
	expect_identical(as.numeric(a), as.numeric(b))
	expect_identical(attr(b, "estimand"), "marginal_mean_diff")
	expect_identical(attr(b, "estimand_spec")$estimand, "marginal_mean_diff")
	# the shorthand and the spec are one memo entry; another estimand is another
	call = function(es) EDI:::edi_unified_validate_cached("ci", pois, pois$.__enclos_env__$private,
		list(procedure = "auto", estimate_type = "auto", estimand = es, control = edi_control()))
	k = function(es) EDI:::edi_unified_memo_key(pois, pois$.__enclos_env__$private, call(es))
	expect_identical(k("marginal_mean_diff"), k(edi_estimand("marginal_mean_diff")))
	expect_identical(k("auto"), k("conditional"))
	expect_false(identical(k("conditional"), k("marginal_mean_diff")))
	expect_identical(call("auto")$estimand, support_tbl()$InferenceCountPoisson$default_estimand)
	# procedure_used() carries the resolved estimand spec and prints it
	pu = procedure_used(b)
	expect_identical(attr(pu, "estimand")$estimand, "marginal_mean_diff")
	expect_output(print(pu), "estimand: edi_estimand(\"marginal_mean_diff\")", fixed = TRUE)
	expect_false(grepl("estimand", format(pu), fixed = TRUE))
	# a class without the estimand refuses it, as before
	ols = unified_api_fixture_object("InferenceContinOLS")
	expect_error(ols$compute_ci(estimand = "marginal_mean_diff"), class = "edi_estimand_not_supported")
	expect_error(ols$compute_ci(estimand = "risk_difference"), class = "edi_estimand_not_supported")
})

test_that("class declarations: default_estimand, families_by_estimand and the derived delta fields", {
	expect_true(all(c("default_estimand", "families_by_estimand") %in% EDI:::EDI_UNIFIED_CLASS_SUPPORT_FIELDS))
	for (cl in names(support_tbl())) {
		s = support_tbl()[[cl]]
		expect_true(s$default_estimand %in% s$estimands, info = cl)
		expect_identical(names(s$families_by_estimand), s$estimands, info = cl)
		expect_identical(s$families_by_estimand, EDI:::edi_estimand_families(s$estimands), info = cl)
		d = EDI:::edi_estimand_support_fields(cl, s$estimands)
		expect_identical(s$no_effect_by_estimand, d$no_effect_by_estimand, info = cl)
		expect_identical(s$delta_shift_by_estimand, d$delta_shift_by_estimand, info = cl)
		for (e in s$estimands) expect_false(is.null(EDI:::edi_estimand_info(e)), info = paste(cl, e))
	}
	# DECISION-v1.1.0-TODO-299l: the RR g-computation classes, no effect at 1 and no nonzero delta
	for (cl in c("InferenceIncidGCompRiskRatio", "InferenceIncidKKGCompRiskRatio")) {
		expect_identical(support_tbl()[[cl]]$no_effect_by_estimand, list(conditional = 1), info = cl)
		expect_identical(support_tbl()[[cl]]$delta_shift_by_estimand, list(conditional = FALSE), info = cl)
	}
	# a marginal estimand offers no shift-inverting interval; every other family and verb stays
	f = EDI:::edi_estimand_families(c("conditional", "marginal_mean_diff"))
	expect_identical(f$conditional, EDI:::EDI_UNIFIED_FAMILIES_BY_VERB)
	expect_false(any(c("randomization", "rand_bootstrap") %in% f$marginal_mean_diff$ci))
	expect_true(all(c("randomization", "rand_bootstrap") %in% f$marginal_mean_diff$pval))
	# the derived fields cannot be declared
	expect_error(EDI:::edi_declare_class_support("InferenceUnifiedApiEstimandDeclTest", capabilities = "wald", no_effect_by_estimand = list(conditional = 0)),
		"derived from the estimand registry")
	expect_false(exists("InferenceUnifiedApiEstimandDeclTest", envir = EDI:::EDI_UNIFIED_CLASS_SUPPORT_DECLARATIONS, inherits = FALSE))
})

test_that("a family the estimand does not support is refused through families_by_estimand", {
	skip_on_cran()
	ols = unified_api_fixture_object("InferenceContinOLS")
	sup = support_tbl()
	old = sup
	sup$InferenceContinOLS$families_by_estimand$conditional$pval = setdiff(sup$InferenceContinOLS$families_by_estimand$conditional$pval, "bootstrap")
	utils::assignInNamespace("EDI_UNIFIED_CLASS_SUPPORT", sup, ns = "EDI")
	on.exit(utils::assignInNamespace("EDI_UNIFIED_CLASS_SUPPORT", old, ns = "EDI"), add = TRUE)
	expect_error(EDI:::edi_validate_call("pval", ols, list(procedure = edi_bootstrap(B = 19))), class = "edi_unsupported_procedure")
	expect_silent(EDI:::edi_validate_call("pval", ols, list(procedure = edi_wald())))
})

test_that("the naming table: conditional = the class registry tag, marginal = the estimand's tag; every tag has properties", {
	tags = unique(unlist(EDI:::EDI_INFERENCE_ESTIMAND_TAGS))
	expect_setequal(setdiff(tags, names(EDI:::EDI_ESTIMAND_TAG_PROPERTIES)), character(0))
	for (p in EDI:::EDI_ESTIMAND_TAG_PROPERTIES) expect_true(p$scale %in% EDI:::EDI_ESTIMAND_SCALES)
	tab = EDI:::edi_estimand_naming_table()
	expect_identical(nrow(tab), sum(vapply(support_tbl(), function(s) length(s$estimands), integer(1))))
	for (i in seq_len(nrow(tab))) {
		want = if (identical(tab$estimand[i], "conditional")) { m = EDI:::get_inference_class_metadata(tab$class[i])$estimand; if (is.null(m)) NA_character_ else m } else tab$estimand[i]
		expect_identical(tab$tag[i], want, info = paste(tab$class[i], tab$estimand[i]))
	}
	# the Suite reads the table with the call's estimand
	expect_identical(EDI:::run_all_inference_estimand("InferenceCountPoisson"), "log_rate_ratio_conditional")
	expect_identical(EDI:::run_all_inference_estimand("InferenceCountPoisson", "marginal_mean_diff"), "marginal_mean_diff")
	expect_identical(EDI:::edi_estimand_name(c("SomeUserSubclass", "InferenceContinOLS")), "mean_difference")
})

# v1.0.7-TODO-132, DECISION-v1.0.6-TODO-340 (a)
test_that("every count class's estimand tag agrees with its declared default estimand", {
	sup = support_tbl()
	count = names(Filter(function(s) identical(s$response_types, "count"), sup))
	expect_true(all(c("InferenceCountPoisson", "InferenceCountQuasiPoisson", "InferenceCountRobustPoisson", "InferenceCountNegBin",
		"InferenceCountPoissonKKGEE") %in% count))
	expect_setequal(intersect(names(EDI:::EDI_INFERENCE_ESTIMAND_TAGS), grep("^InferenceCount", names(EDI:::EDI_INFERENCE_ESTIMAND_TAGS), value = TRUE)),
		grep("^InferenceCount", count, value = TRUE))
	for (cl in grep("^InferenceCount", count, value = TRUE)) {
		expect_identical(EDI:::run_all_inference_estimand(cl), paste0("log_rate_ratio_", sup[[cl]]$default_estimand), info = cl)
		# an estimand chosen per call keeps its own tag
		for (e in setdiff(sup[[cl]]$estimands, "conditional")) expect_identical(EDI:::run_all_inference_estimand(cl, e), e, info = paste(cl, e))
	}
})

test_that("DECISION-v1.1.0-TODO-299ah (revised): the shift is the response type's 1.0.x shift, refused on ordinal", {
	expect_identical(EDI:::EDI_ESTIMAND_SHIFT_REFUSED_RESPONSE_TYPES, "ordinal")
	n_shift = 0L; n_refused = 0L
	for (cl in names(support_tbl())) {
		s = support_tbl()[[cl]]
		for (rt in s$response_types) for (es in s$estimands) {
			scale = EDI:::edi_estimand_properties(cl, es)$scale
			r = EDI:::edi_estimand_rand_shift_for(rt, scale)
			info = paste(cl, rt, es, scale)
			if (identical(rt, "ordinal")) {
				expect_true(is.na(r$shift), info = info)
				expect_identical(r$rule, "rand_shift_undefined_for_response_type", info = info)
				n_refused = n_refused + 1L
			} else {
				# whatever the estimand's scale: the 1.0.x shift of the response type (no golden value changes)
				expect_identical(r$shift, EDI:::edi_rand_auto_shift(rt), info = info)
				expect_identical(r$rule, "response_type", info = info)
				n_shift = n_shift + 1L
			}
		}
	}
	expect_gt(n_shift, 100L)
	expect_gt(n_refused, 10L)
})

test_that("live objects: the resolved randomization specs carry the estimand's shift (DECISION-v1.1.0-TODO-299ah)", {
	skip_on_cran()
	for (cl in c("InferenceContinOLS", "InferenceCountPoisson", "InferencePropFractionalLogit", "InferenceIncidLogRegr",
			"InferenceSurvivalCoxPHRegr", "InferenceSurvivalRestrictedMeanDiff", "InferenceOrdinalPropOddsRegr")) {
		inf = unified_api_fixture_object(cl)
		if (is.null(inf)) next
		rt = inf$get_response_type()
		for (sp in list(edi_randomization(r = 19), edi_rand_bootstrap(B = 19))) {
			r = tryCatch(EDI:::edi_validate_call("pval", inf, list(procedure = sp))$spec, edi_unsupported_procedure = function(e) NULL)
			if (is.null(r)) next
			expect_identical(attr(r, "rand_shift"), EDI:::edi_estimand_rand_shift(inf, "conditional")$shift, info = paste(cl, sp$family))
		}
	}
})

test_that("DECISION-v1.1.0-TODO-299ah: ordinal delta != 0 and its randomization interval are refused; delta = 0 runs", {
	skip_on_cran()
	inf = unified_api_fixture_object("InferenceOrdinalPropOddsRegr")
	skip_if(is.null(inf), "fixture unavailable")
	o = inf$duplicate()
	expect_true(is.finite(as.numeric(o$compute_pval(procedure = edi_randomization(r = 19)))))
	err = tryCatch(o$compute_pval(delta = 0.5, procedure = edi_randomization(r = 19)), error = function(e) e)
	expect_s3_class(err, "edi_unsupported_procedure")
	expect_identical(err$reason, "rand_shift_undefined_for_response_type")
	err = tryCatch(o$compute_ci(procedure = edi_randomization(r = 40)), error = function(e) e)
	expect_s3_class(err, "edi_unsupported_procedure")
})
