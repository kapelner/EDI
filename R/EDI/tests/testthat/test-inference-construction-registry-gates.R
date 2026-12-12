# Inference$initialize() refuses a response type outside the class's registry response_types, and a
# design without KK matching for a class the registry flags requires_kk_matching_design, from the
# registry alone and whether or not assertions are on (owner ruling 2026-12-04). The per-class
# assertResponseType() and is_a_kk_matching_capable() checks these replace are gone.

gate_design = function(kind, response_type, n = 20L) {
	set.seed(4)
	d = switch(kind,
		bern = DesignFixedBernoulli$new(n = n, response_type = response_type, verbose = FALSE),
		match = DesignFixedBinaryMatch$new(n = n, response_type = response_type, verbose = FALSE))
	d$add_all_subjects_to_experiment(data.frame(x1 = rnorm(n)))
	d$assign_w_to_all_subjects()
	d$add_all_subject_responses(switch(response_type, continuous = rnorm(n), count = rpois(n, 2), ordinal = sample(1:4, n, TRUE)))
	d
}

test_that("a response type the registry does not list is refused, assertions on or off", {
	d = gate_design("bern", "count")
	for (asserts in c(TRUE, FALSE)) {
		old = options(edi.run_asserts = asserts)
		err = tryCatch(InferenceContinOLS$new(d, verbose = FALSE), error = function(e) e)
		options(old)
		expect_s3_class(err, "edi_inference_design_incompatible")
		if (inherits(err, "edi_inference_design_incompatible")) {
			expect_identical(err$reason, "response_type_not_supported")
			expect_match(conditionMessage(err), "does not support response type 'count'", fixed = TRUE)
		}
	}
})

test_that("a class flagged requires_kk_matching_design refuses a non-matching design, assertions on or off", {
	expect_true(EDI:::get_inference_class_metadata("InferenceContinKKOLSOneLik")$requires_kk_matching_design)
	d = gate_design("bern", "continuous")
	for (asserts in c(TRUE, FALSE)) {
		old = options(edi.run_asserts = asserts)
		err = tryCatch(InferenceContinKKOLSOneLik$new(d, verbose = FALSE), error = function(e) e)
		options(old)
		expect_s3_class(err, "edi_inference_design_incompatible")
		if (inherits(err, "edi_inference_design_incompatible")) expect_identical(err$reason, "requires_kk_matching_design")
	}
	expect_no_error(InferenceContinKKOLSOneLik$new(gate_design("match", "continuous"), verbose = FALSE))
})

test_that("InferenceAllKKWilcoxIVWC does not list incidence, matching what its constructor refuses", {
	expect_false("incidence" %in% EDI:::get_inference_class_metadata("InferenceAllKKWilcoxIVWC")$response_types)
	expect_false("incidence" %in% EDI:::get_inference_class_metadata("InferenceAllSimpleWilcox")$response_types)
})

test_that("no constructor carries its own response-type or KK-design check again", {
	r_dir = test_path("..", "..", "R")
	skip_if_not(dir.exists(r_dir), "package sources not available")
	hits = character()
	for (f in list.files(r_dir, pattern = "^inference.*\\.R$", full.names = TRUE)) {
		lines = readLines(f, warn = FALSE)
		code = !grepl("^\\s*#", lines)
		# The two remaining assertResponseType() calls guard shared incidence-only procedure helpers, not constructors.
		i = which(code & grepl("assertResponseType\\(", lines) &
			!grepl("assertResponseType = function|private\\$des_obj\\$get_response_type\\(\\), \"incidence\"", lines))
		j = which(code & grepl("stop\\(.*requires a KK matching-on-the-fly", lines))
		k = c(i, j)
		if (length(k)) hits = c(hits, paste0(basename(f), ":", k, ": ", trimws(lines[k])))
	}
	expect_identical(hits, character(), info = paste(hits, collapse = "\n"))
})
