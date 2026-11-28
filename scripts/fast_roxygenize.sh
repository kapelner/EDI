#!/usr/bin/env bash
#
# Regenerate EDI's Rd files and Rcpp exports without building the package:
# runs R/fast_roxygenize.R (Rcpp::compileAttributes + roxygen2::roxygenize on
# the sourced R files; nothing is compiled).
#
# Usage, from anywhere in the checkout:
#   ./scripts/fast_roxygenize.sh
#   EDI_ROXYGEN2_ANY=true ./scripts/fast_roxygenize.sh   # skip the roxygen2 pin check
#
# The script must run from R/ (it reads EDI/ and ../.github/workflows/audit.yml),
# so this wrapper changes there first. Extra arguments go to Rscript's script.

set -euo pipefail

repo_root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$repo_root/R"
exec Rscript fast_roxygenize.R "$@"
