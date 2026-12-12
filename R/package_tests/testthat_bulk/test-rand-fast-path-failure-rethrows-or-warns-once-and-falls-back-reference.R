# Untested-code audit, 2026-12-02: covers R/EDI/R/inference_all_abstract_rand.R:249-256
# (approximate_randomization_distribution_beta_hat_T; region unt-9c058494cc6e).
# Reference: Plain-R difference in means, mean(y[W[,b]==1]) - mean(y[W[,b]==0]), for each supplied
# reference allocation at delta = 0. The documented rethrow and warning messages for the guard branch.
# Verified on commit 5cf7c37ab791 under pkgload::load_all(compile = FALSE): passed; executed 7 of 7
# target lines (6.0 s).

library(testthat)
library(EDI)

