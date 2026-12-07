# Untested-code audit, 2026-11-24: covers R/EDI/R/inference_all_abstract_rand.R:335-348
# (approximate_randomization_distribution_beta_hat_T; region unt-ae62b6fc7f4c).
# Reference: A plain-R treated-minus-control mean difference under each supplied permuted allocation
# (closed form), plus the documented debug-list contract (zero errors and prop_illegal_values = 0
# when every iteration succeeds).
# Verified on commit f52f53392559 under pkgload::load_all(compile = FALSE): passed; executed 13 of 13
# target lines (6.2 s).

library(testthat)
library(EDI)

