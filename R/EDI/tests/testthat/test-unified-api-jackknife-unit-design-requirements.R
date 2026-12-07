# v1.1.0-TODO-299 (unified_procedure_api.md §4c, Phase 4 review): a jackknife deletion unit the object's design
# cannot delete by ("pair" / "matched_set" without a matching design, "permuted_block" without an SPBR or
# RandomBlockSize design, "cluster" without a clustered design, "block" / "observation_within_block" without a
# blocking design) is refused in validation with edi_unsupported_procedure and a reason naming the design
# requirement (the named predicate jackknife_unit_design), also inside edi_wald(se = edi_jackknife(unit = )), and
# get_supported_values("jackknife", "unit") leaves it out. A unit the design has but whose SE is NA carries the
# jackknife's own reason (DECISION-v1.1.0-TODO-272d), the one its warning names.

test_that("jackknife units the iBCRD design cannot support are refused with the design requirement and not listed", {
	inf = InferenceContinOLS$new(unified_api_fixture_design("continuous", "ibcrd"))
	refused = c(pair = "jackknife_unit_requires_matching_design", matched_set = "jackknife_unit_requires_matching_design",
		permuted_block = "jackknife_unit_requires_permuted_block_design", cluster = "jackknife_unit_requires_cluster_design")
	for (u in names(refused)) {
		for (call in list(function() inf$compute_se(procedure = edi_jackknife(unit = u)),
				function() inf$compute_ci(procedure = edi_wald(se = edi_jackknife(unit = u))),
				function() inf$compute_pval(procedure = edi_wald(se = edi_jackknife(unit = u))))) {
			err = tryCatch(call(), error = function(e) e)
			expect_s3_class(err, "edi_unsupported_procedure")
			expect_identical(err$reason, refused[[u]], info = u)
			expect_match(conditionMessage(err), sprintf("edi_jackknife(unit = \"%s\") needs", u), fixed = TRUE)
		}
	}
	sv = inf$get_supported_values("jackknife", "unit")
	expect_length(intersect(sv, names(refused)), 0L)
	expect_true(all(c("observation", "block", "observation_within_block") %in% sv))
})

test_that("on KK14 the matching units are offered and the permuted-block unit is refused", {
	inf = InferenceContinOLS$new(unified_api_fixture_design("continuous", "kk14"))
	sv = inf$get_supported_values("jackknife", "unit")
	expect_true(all(c("pair", "matched_set") %in% sv))
	expect_false("permuted_block" %in% sv)
	expect_false("cluster" %in% sv)
	err = tryCatch(inf$compute_se(procedure = edi_jackknife(unit = "permuted_block")), error = function(e) e)
	expect_s3_class(err, "edi_unsupported_procedure")
	expect_identical(err$reason, "jackknife_unit_requires_permuted_block_design")
	expect_true(is.finite(as.numeric(suppressWarnings(inf$compute_se(procedure = edi_jackknife(unit = "pair"))))))
})

test_that("a jackknife SE that is NA carries the jackknife's own reason, as its warning does", {
	inf = InferenceContinOLS$new(unified_api_fixture_design("continuous", "ibcrd"))
	# the iBCRD blocks hold more than one subject, so leave-one-observation-out is NA (1.0.x behaviour kept)
	for (call in list(function() inf$compute_se(procedure = edi_jackknife(unit = "observation")),
			function() inf$compute_se(procedure = edi_wald(se = edi_jackknife(unit = "observation"))),
			function() inf$compute_ci(procedure = edi_wald(se = edi_jackknife(unit = "observation"))))) {
		inf$clear_cache()
		w = NULL
		r = withCallingHandlers(call(), edi_procedure_na_warning = function(c) { w <<- c; invokeRestart("muffleWarning") })
		expect_true(all(is.na(as.numeric(r))))
		expect_match(attr(r, "nonestimable_reason"), "jackknife_block_size_gt_one_not_supported", fixed = TRUE)
		expect_false(is.null(w))
		expect_match(conditionMessage(w), "jackknife_block_size_gt_one_not_supported", fixed = TRUE)
	}
})

test_that("the jackknife bias-corrected estimate refuses a unit the design does not have", {
	inf = InferenceContinOLS$new(unified_api_fixture_design("continuous", "ibcrd"))
	err = tryCatch(inf$compute_estimate(estimate_type = "jackknife_bc", procedure = edi_jackknife(unit = "pair")), error = function(e) e)
	expect_s3_class(err, "edi_unsupported_procedure")
	expect_identical(err$reason, "jackknife_unit_requires_matching_design")
	expect_true(is.finite(as.numeric(inf$compute_estimate(estimate_type = "jackknife_bc", procedure = edi_jackknife(unit = "block")))))
})
