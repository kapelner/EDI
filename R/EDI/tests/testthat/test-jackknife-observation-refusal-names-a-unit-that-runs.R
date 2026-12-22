# v1.0.7-TODO-77: on a blocking design with too few blocks for leave-one-block-out, the
# unit = "observation" refusal used to send the user to unit = "block", which then failed too.
# Its advice must name a deletion unit that runs on the design at hand.

jk_blocking_fit = function(n_blocks, n = 40L) {
	set.seed(3L)
	X = data.frame(s = factor(rep(seq_len(n_blocks), length.out = n)), x = rnorm(n))
	des = DesignFixedBlocking$new(n = n, response_type = "continuous", strata_cols = "s")
	des$add_all_subjects_to_experiment(X)
	des$assign_w_to_all_subjects()
	des$add_all_subject_responses(rnorm(n) + des$get_w())
	InferenceContinOLS$new(des)
}

jk_observation_warning = function(inf) {
	msgs = character()
	withCallingHandlers(inf$compute_se(procedure = edi_wald(se = edi_jackknife(unit = "observation"))),
		warning = function(w) { msgs <<- c(msgs, conditionMessage(w)); invokeRestart("muffleWarning") })
	grep("jackknife_block_size_gt_one_not_supported", msgs, value = TRUE, fixed = TRUE)
}

test_that("with two blocks the observation refusal points to the within-block unit, which runs", {
	inf = jk_blocking_fit(2L)
	msg = jk_observation_warning(inf)
	expect_length(msg, 1L)
	expect_match(msg, "observation_within_block", fixed = TRUE)
	expect_false(grepl("use unit = \"block\"", msg, fixed = TRUE))
	se = suppressWarnings(inf$compute_se(procedure = edi_wald(se = edi_jackknife(unit = "observation_within_block"))))
	expect_true(is.finite(se))
	expect_true(is.na(suppressWarnings(inf$compute_se(procedure = edi_wald(se = edi_jackknife(unit = "block"))))))
})

test_that("with enough blocks the observation refusal offers both units, and both run", {
	n_blocks = EDI:::EDI_JACKKNIFE_MIN_DELETION_UNITS
	inf = jk_blocking_fit(n_blocks)
	msg = jk_observation_warning(inf)
	expect_length(msg, 1L)
	expect_match(msg, "use unit = \"block\"", fixed = TRUE)
	expect_match(msg, "observation_within_block", fixed = TRUE)
	for (u in c("block", "observation_within_block")) {
		expect_true(is.finite(suppressWarnings(inf$compute_se(procedure = edi_wald(se = edi_jackknife(unit = u))))), info = u)
	}
})
