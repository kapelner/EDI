# Fixtures shared with the package's own tests: sourced from R/EDI/tests/testthat rather than copied, so the two
# suites cannot drift apart. These files only define functions and constants.
for (shared_helper in c("helper-unified-api-fixtures.R", "helper-robust-se-linear-fixtures.R", "helper-robust-se-glm-fixtures.R")) {
	source(testthat::test_path("..", "..", "EDI", "tests", "testthat", shared_helper), local = TRUE)
}
rm(shared_helper)
