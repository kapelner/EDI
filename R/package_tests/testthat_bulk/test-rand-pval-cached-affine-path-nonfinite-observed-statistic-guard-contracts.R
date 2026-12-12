# Untested-code audit, 2026-11-24: covers R/EDI/R/inference_all_abstract_rand.R:601-602
# (compute_rand_two_sided_pval; region unt-c489a8a7fa0b).
# Reference: Plain-R difference in arm means for each permutation column (the cached null draws), and
# the guard's documented contract: NA_real_ plus the reason
# 'randomization_observed_statistic_unavailable'.
# Verified on commit f52f53392559 under pkgload::load_all(compile = FALSE): passed; executed 2 of 2
# target lines (5.7 s).

library(testthat)
library(EDI)

