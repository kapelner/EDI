#!/usr/bin/env Rscript

# read.csv() calls in this file go through read_csv_fast(): fread-backed, same
# result as read.csv (R/dev_tests/read_csv_fast.R), loaded from the checkout.
if (!exists("read_csv_fast", mode = "function")) local({
	script = sub("^--file=", "", grep("^--file=", commandArgs(FALSE), value = TRUE)[1])
	for (d in c(getwd(), if (!is.na(script)) dirname(script))) {
		top = tryCatch(suppressWarnings(system2("git", c("-C", shQuote(d), "rev-parse", "--show-toplevel"), stdout = TRUE, stderr = FALSE)), error = function(e) character())
		helper = if (length(top)) file.path(top[1], "R", "dev_tests", "read_csv_fast.R") else ""
		if (nzchar(helper) && file.exists(helper)) { sys.source(helper, envir = parent.env(environment())); break }
	}
	if (!exists("read_csv_fast", mode = "function")) stop("read_csv_fast.R not found: run from inside the EDI git checkout.", call. = FALSE)
})

script_path = sub("^--file=", "", grep("^--file=", commandArgs(FALSE), value = TRUE)[1])
if (!length(script_path) || is.na(script_path)) script_path = "dev_tests/smoke_test_run_public_argument_combinations.R"
repo_root = normalizePath(file.path(dirname(script_path), ".."), mustWork = FALSE)
if (!dir.exists(file.path(repo_root, "EDI"))) {
	repo_root = normalizePath(getwd(), mustWork = TRUE)
}

source(file.path(repo_root, "dev_tests", "generate_public_argument_combinations.R"))
source(file.path(repo_root, "dev_tests", "run_public_argument_combinations.R"))

expect_true = function(x, msg) {
	if (!isTRUE(x)) stop(msg, call. = FALSE)
}

tmp_dir = file.path(tempdir(), paste0("public_arg_runner_smoke_", Sys.getpid()))
dir.create(tmp_dir, showWarnings = FALSE)
cases = generate_public_argument_combinations(
	tier = "smoke",
	target_filter = "^InferenceAllSimpleAverageDiff::compute_ci:bootstrap$|^InferenceAllSimpleAverageDiff::compute_pval:randomization$|^DesignFixedBernoulli::add_all_subject_responses$",
	fixture_ids = c("fixed_bernoulli_continuous_smoke", "fixed_bernoulli_survival_censored_smoke")
)
cases_file = file.path(tmp_dir, "cases.csv")
results_file = file.path(tmp_dir, "results.csv")
failures_file = file.path(tmp_dir, "failures.csv")
write.csv(cases, cases_file, row.names = FALSE)

results = run_public_argument_combinations(
	tier = "smoke",
	timeout_sec = 10,
	cases_file = cases_file,
	results_file = results_file,
	failures_file = failures_file
)

required_cols = c(
	"case_id", "api_kind", "class_name", "function_name", "method_name",
	"fixture_id", "argument_signature", "tier", "status", "duration_time_sec",
	"warning_message", "message_text", "output_type", "output_shape",
	"invariant_status", "error_message", "output_outcome", "na_reason"
)
expect_true(all(required_cols %in% names(results)), "Runner results are missing required schema columns.")
expect_true(nrow(results) == nrow(cases), "Runner did not write one result row per selected case.")
expect_true(any(results$status == "ok"), "Runner did not execute any valid case successfully.")
expect_true(any(results$status == "skipped_slow"), "Runner did not preserve skipped_slow cases.")
expect_true(!any(results$status == "error"), "Runner produced unexpected errors in smoke test.")
expect_true(file.exists(results_file), "Results CSV was not written.")
expect_true(file.exists(failures_file), "Failures CSV was not written.")

persisted_before_resume = read_csv_fast(results_file, stringsAsFactors = FALSE)
results_again = run_public_argument_combinations(
	tier = "smoke",
	timeout_sec = 10,
	cases_file = cases_file,
	results_file = results_file,
	failures_file = failures_file
)
persisted_after_resume = read_csv_fast(results_file, stringsAsFactors = FALSE)
expect_true(identical(persisted_before_resume, persisted_after_resume), "Runner resume behavior is not deterministic by case_id.")
expect_true(identical(persisted_after_resume$case_id, results_again$case_id), "Runner resume returned different case IDs.")

# v1.0.7-TODO-18: a run stopped by its time limit, or killed, keeps the cases it finished and resumes with the rest.
partial_file = file.path(tmp_dir, "results_partial.csv")
partial = run_public_argument_combinations(tier = "smoke", timeout_sec = 10, cases_file = cases_file, results_file = partial_file,
	failures_file = failures_file, max_minutes = 0)
expect_true(nrow(partial) == 1L && nrow(read_csv_fast(partial_file)) == 1L, "A time-limited run did not stop after its first case with the result on file.")
resumed = run_public_argument_combinations(tier = "smoke", timeout_sec = 10, cases_file = cases_file, results_file = partial_file, failures_file = failures_file)
expect_true(identical(sort(resumed$case_id), sort(results$case_id)), "A stopped run did not resume with the remaining cases.")
killed_file = file.path(tmp_dir, "results_killed.csv")
real_run_case = run_case
n_run = 0L
run_case = function(...) { n_run <<- n_run + 1L; if (n_run > 5L) stop("killed"); real_run_case(...) }
try(run_public_argument_combinations(tier = "smoke", timeout_sec = 10, cases_file = cases_file, results_file = killed_file,
	failures_file = failures_file, save_every = 2L), silent = TRUE)
run_case = real_run_case
expect_true(nrow(read_csv_fast(killed_file)) == 4L, "A killed run did not keep the results saved so far.")
source(file.path(repo_root, "dev_tests", "run_public_argument_combination_nightly.R"))
slices = lapply(1:3, function(k) nightly_slice(cases, paste0(k, "/3"))$case_id)
expect_true(identical(sort(unlist(slices)), sort(cases$case_id)) && !anyDuplicated(unlist(slices)), "Nightly slices do not split the cases.")
expect_true(identical(nightly_slice(cases, ""), cases), "No slice did not keep every case.")
expect_true(inherits(try(nightly_slice(cases, "4/3"), silent = TRUE), "try-error"), "An impossible slice was accepted.")

expect_true(all(results$output_outcome[results$status == "ok"] %in% c("finite", "warned_na", "recorded_na", "silent_na", "nonfinite", "non_numeric")), "ok cases carry an error outcome.")
expect_true(all(results$output_outcome[results$status == "skipped_slow"] == "not_run"), "Constraint-rejected cases are not marked not_run.")

# output_outcome vocabulary (v1.0.7-TODO-41): a silent NA is its own outcome, apart from a warned one.
expect_true(identical(classify_output_outcome(list(status = "ok", result = c(1, 2), warning_message = "")), "finite"), "Finite output misclassified.")
expect_true(identical(classify_output_outcome(list(status = "ok", result = c(NA_real_, NA_real_), warning_message = "")), "silent_na"), "Silent NA misclassified.")
expect_true(identical(classify_output_outcome(list(status = "ok", result = NA_real_, warning_message = "not estimable")), "warned_na"), "Warned NA misclassified.")
expect_true(identical(classify_output_outcome(list(status = "error", error_message = "missing value where TRUE/FALSE needed")), "unclear_error"), "Internal R error not marked unclear.")
expect_true(identical(classify_output_outcome(list(status = "error", error_message = "B must be at least 10.")), "clear_error"), "EDI's own error marked unclear.")

# Resuming over a results file written before output_outcome existed keeps working.
legacy = read_csv_fast(results_file, stringsAsFactors = FALSE)
legacy$output_outcome = NULL
legacy = legacy[-1L, , drop = FALSE]
write.csv(legacy, results_file, row.names = FALSE)
results_legacy = run_public_argument_combinations(tier = "smoke", timeout_sec = 10, cases_file = cases_file, results_file = results_file, failures_file = failures_file)
expect_true(nrow(results_legacy) == nrow(cases) && "output_outcome" %in% names(results_legacy), "Resume over a pre-output_outcome results file failed.")

# The nightly sweep must dispatch to each design's actual methods, and a
# mutating design call must leave the fixture available for the next case.
design_cases = generate_public_argument_combinations(
	tier = "nightly",
	target_filter = "^(DesignSeqOneByOnePocockSimon|ObservationalDesignMatching)::overwrite_all_subject_assignments$"
)
design_fixtures = build_public_argument_fixtures("nightly", unique(design_cases$fixture_id))
expect_true(length(design_fixtures) == 2L, "Expected separate sequential and observational receivers.")
for (i in seq_len(nrow(design_cases))) {
	case = design_cases[i, , drop = FALSE]
	fixture = design_fixtures[[case$fixture_id]]
	expect_true(identical(class(fixture$design)[1L], case$class_name), "Design case selected a fixture of the wrong class.")
	executed = execute_valid_case(case, fixture, 10)
	expect_true(identical(executed$status, "ok") && identical(executed$receiver$get_w(), fixture$w),
		"Design case did not record the fixture assignment.")
}
matching = design_fixtures[["design_receiver__ObservationalDesignMatching"]]
case = design_cases[which(design_cases$class_name == "ObservationalDesignMatching")[1L], , drop = FALSE]
receiver = construct_r6_receiver(case, matching)
receiver$overwrite_all_subject_assignments(1 - matching$w)
expect_true(identical(matching$design$get_w(), matching$w), "Mutating a receiver changed its fixture.")

enrollment = generate_public_argument_combinations(
	tier = "nightly", target_filter = "^DesignSeqOneByOnePocockSimon::add_one_subject$"
)
fixture = design_fixtures[["design_receiver__DesignSeqOneByOnePocockSimon"]]
enrolled = execute_valid_case(enrollment[1L, , drop = FALSE], fixture, 10)
expect_true(identical(enrolled$status, "ok") && enrolled$receiver$get_t() == 1L,
	"Enrollment case must add one subject to an empty design.")
expect_true(fixture$design$get_t() == fixture$metadata$n, "Enrollment case changed the completed fixture.")

design_calls = generate_public_argument_combinations(
	tier = "nightly",
	target_filter = "^(DesignFixedBernoulli::transform_y|DesignFixedBlockedCluster::(set_m|add_all_subject_matched_pair_ids)|DesignSeqOneByOneiBCRD::set_m)$"
)
design_cases_fixtures = build_public_argument_fixtures("nightly", unique(design_calls$fixture_id))
for (i in seq_len(nrow(design_calls))) {
	case = design_calls[i, , drop = FALSE]
	f = design_cases_fixtures[[case$fixture_id]]
	expect_true(identical(case$constraint_status, "valid"), "Expected a runnable design case.")
	executed = execute_valid_case(case, f, 10)
	expect_true(identical(executed$status, "ok"), executed$error_message)
	if (case$method_name == "transform_y") {
		expect_true(identical(executed$result, f$design$get_y()), "Identity transform changed the fixture response.")
	} else if (case$class_name == "DesignFixedBlockedCluster") {
		ids = executed$receiver$get_block_ids()
		strata = f$data$stratum
		expect_true(identical(match(ids, unique(ids)), match(strata, unique(strata))),
			"Block IDs disagree with randomization strata.")
	}
}

constructors = generate_public_argument_combinations(
	tier = "nightly", target_filter = "^ObservationalDesignMatching::initialize$"
)
expect_true(any(constructors$constraint_status == "unsupported") && any(constructors$constraint_status == "valid"),
	"Matching constructor sweep must distinguish odd n from the valid fixture size.")
case = constructors[which(constructors$constraint_status == "valid")[1L], , drop = FALSE]
created = execute_valid_case(case, matching, 10)
expect_true(identical(created$status, "ok") && inherits(created$result, "ObservationalDesignMatching") &&
	created$result$get_n() == matching$metadata$n && created$result$get_t() == 0L,
	"Constructor case must create a fresh observation design.")

message("public argument combination runner smoke test passed with ", nrow(results), " results")
