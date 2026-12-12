#!/usr/bin/env Rscript

# read.csv() calls in this file go through read_csv_fast(): fread-backed, same
# result as read.csv (R/package_tests/read_csv_fast.R), loaded from the checkout.
if (!exists("read_csv_fast", mode = "function")) local({
	script = sub("^--file=", "", grep("^--file=", commandArgs(FALSE), value = TRUE)[1])
	for (d in c(getwd(), if (!is.na(script)) dirname(script))) {
		top = tryCatch(suppressWarnings(system2("git", c("-C", shQuote(d), "rev-parse", "--show-toplevel"), stdout = TRUE, stderr = FALSE)), error = function(e) character())
		helper = if (length(top)) file.path(top[1], "R", "package_tests", "read_csv_fast.R") else ""
		if (nzchar(helper) && file.exists(helper)) { sys.source(helper, envir = parent.env(environment())); break }
	}
	if (!exists("read_csv_fast", mode = "function")) stop("read_csv_fast.R not found: run from inside the EDI git checkout.", call. = FALSE)
})

rds_path = "package_tests/public_argument_contract_registry.rds"
csv_path = "package_tests/public_argument_contract_registry.csv"
if (!file.exists(rds_path) || !file.exists(csv_path)) {
	stop("Missing public argument contract registry artifacts. Run package_tests/public_argument_contract_registry.R first.", call. = FALSE)
}

registry = readRDS(rds_path)
flat = read_csv_fast(csv_path, stringsAsFactors = FALSE)

if (!length(registry)) stop("Registry is empty.", call. = FALSE)
if (!nrow(flat)) stop("Flattened registry is empty.", call. = FALSE)

required_entry_fields = c("domains", "constraints", "invariants", "tier_metadata")
bad_entries = names(registry)[vapply(registry, function(entry) {
	any(!required_entry_fields %in% names(entry))
}, logical(1))]
if (length(bad_entries)) {
	stop("Registry entries missing required fields: ", paste(head(bad_entries), collapse = ", "), call. = FALSE)
}

required_sources = c("checkmate_choices", "checkmate_count", "checkmate_flag", "formal_default", "formula_rule", "runtime_tier")
missing_sources = setdiff(required_sources, unique(flat$source))
if (length(missing_sources)) {
	stop("Missing expected registry value sources: ", paste(missing_sources, collapse = ", "), call. = FALSE)
}

required_tiers = c("smoke", "ci", "nightly", "release")
missing_tiers = setdiff(required_tiers, unique(flat$tier))
if (length(missing_tiers)) {
	stop("Missing expected tiers: ", paste(missing_tiers, collapse = ", "), call. = FALSE)
}

# v1.1.0-TODO-299 Phase 4 (DECISION-v1.1.0-TODO-299w (a)): the per-procedure methods are gone; the inference
# API is the verbs and the procedure specs, whose domains come from the registry schema
# (unified_api_schema_contracts.csv). The generator crosses them per class (unified_verb_entries()).
high_priority_methods = c(
	"compute_pval",
	"compute_ci",
	"edi_wald",
	"edi_asymp",
	"edi_bootstrap",
	"edi_randomization",
	"edi_control"
)
missing_hp = setdiff(high_priority_methods, unique(flat$method_name))
if (length(missing_hp)) {
	stop("Missing high-priority verbs / procedure specs with argument contracts: ", paste(missing_hp, collapse = ", "), call. = FALSE)
}
schema_flat = flat[flat$api_kind == "unified_schema", , drop = FALSE]
if (!all(c("B", "type") %in% schema_flat$arg[schema_flat$method_name == "edi_bootstrap"]) ||
	!"min_number_usable_samples" %in% schema_flat$arg[schema_flat$method_name == "edi_control"]) {
	stop("Expected edi_bootstrap(B, type) and edi_control(min_number_usable_samples) domains from the registry schema.", call. = FALSE)
}

if (!any(grepl("type != 'bca' || fixture$supports_jackknife", flat$constraints, fixed = TRUE))) {
	stop("Expected the bca/jackknife combination constraint.", call. = FALSE)
}
if (!any(grepl("ci_length_2", flat$invariants, fixed = TRUE))) {
	stop("Expected confidence interval invariants.", call. = FALSE)
}
if (!any(grepl("pval_in_0_1", flat$invariants, fixed = TRUE))) {
	stop("Expected p-value invariants.", call. = FALSE)
}

message(
	"Phase 2 registry smoke test passed with ",
	length(registry), " entries and ", nrow(flat), " flattened value rows."
)
