library(testthat)

internal_reference_pattern <- "package_metadata|[[:alnum:]_.-]+[.]md\\b|TODO-[0-9]+"

internal_reference <- function(text) {
  text <- gsub("\\bREFERENCES[.]md\\b", "", text, perl = TRUE)
  grepl(internal_reference_pattern, text, perl = TRUE)
}

test_that("R runtime strings do not point to internal documents or TODOs", {
  src <- test_path("..", "..", "EDI", "R")
  files <- list.files(src, pattern = "[.]R$", full.names = TRUE)
  expect_gt(length(files), 0L)
  hits <- unlist(lapply(files, function(path) {
    parsed <- utils::getParseData(parse(path, keep.source = TRUE))
    bad <- parsed$token == "STR_CONST" & internal_reference(parsed$text)
    if (any(bad)) paste0(basename(path), ":", parsed$line1[bad], ": ", parsed$text[bad])
  }), use.names = FALSE)
  expect_length(hits, 0L)
})

test_that("roxygen and shipped help do not cite internal documents or TODOs", {
  root <- test_path("..", "..", "EDI")
  source_dirs <- file.path(root, c("R", "src", "man-roxygen"))
  files <- list.files(source_dirs, pattern = "[.](R|cpp|h)$", full.names = TRUE)
  help <- list.files(file.path(root, "man"), pattern = "[.]Rd$", full.names = TRUE)
  expect_gt(length(files), 0L)
  expect_gt(length(help), 0L)
  hits <- unlist(lapply(c(files, help), function(path) {
    lines <- readLines(path, warn = FALSE)
    is_doc <- endsWith(path, ".Rd") | grepl("^\\s*(#|//)'", lines)
    bad <- which(is_doc & internal_reference(lines))
    if (length(bad)) paste0(basename(path), ":", bad, ": ", lines[bad])
  }), use.names = FALSE)
  expect_length(hits, 0L)

  suite <- readLines(file.path(root, "man", "InferenceSuite.Rd"), warn = FALSE)
  internal_suite_names <- c("EDI_INFERENCE_SUITE_METHOD_SENTINELS",
    "is_inference_class_compatible_with_design_metadata",
    "infer_inference_requires_blocking_design", "inference_class_registry.R")
  expect_false(any(vapply(internal_suite_names, function(name) {
    any(grepl(name, suite, fixed = TRUE))
  }, logical(1L))))
})
