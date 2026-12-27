# Settled decisions

Findings the owner rejected, and conventions. The audit agents read this file and must not raise a finding that matches one below. The owner may edit it by hand.

- `R/EDI/R/design_fixed_greedy_d_optimal.R`: #'     refuses these; this class runs them. The identity above holds for any fixed -> #'     also accepts these (any prob_T in (0, 1)); the identity above holds for any fixed (rejected in PR #31; id 56a7cf7311b4)
- `R/EDI/R/design_seq_one_by_one_KK14.R`: #' all prior subjects' covariates, ridge-regularized by \code{.Machine$double.eps}) to -> #' all prior subjects' covariates, ridge-regularized by \code{sqrt(.Machine$double.eps)} times the mean covariate variance) to (rejected in PR #31; id 627088e196e7)
- `R/EDI/src/fast_cpoisson_combined.cpp`: //' skipped entirely, returning only \code{b}, \code{params}, and -> //' skipped entirely, returning \code{b}, \code{params}, the iteration diagnostics, and (rejected in PR #68; id cfd893a554bd)
- `R/EDI/src/fast_robust_regression.cpp`: //' any other value of \code{method} (including the default, \code{"MM"}) uses -> //' \code{method = "MM"} (the default; any other value is an error) uses (rejected in PR #84; id f11f08b79409)
- `R/EDI/src/fast_robust_regression.cpp`: //' @param method Robust estimation method: \code{"M"} for Huber weighting, anything else -> //' @param method Robust estimation method: \code{"M"} for Huber weighting, \code{"MM"} (rejected in PR #84; id 51d27261310c)
- `R/EDI/src/fast_robust_regression.cpp`: //'   (default \code{"MM"}) for Tukey bisquare weighting; see the Description. -> //'   (the default) for Tukey bisquare weighting; any other value is an error; see the Description. (rejected in PR #84; id 9c467bca3aae)
- `R/EDI/src/fast_robust_regression.cpp`: //'   (the MAD-based robustness scale \eqn{\hat\sigma} used in the last iteration), \code{converged}, \code{iterations}. -> //'   (the MAD-based robustness scale \eqn{\hat\sigma} used in the last iteration), \code{converged}, \code{num_iter}. (rejected in PR #84; id cb93f8232a7b)
- `R/EDI/src/na_real_core.h`: // package_metadata/finished_features/unity_build_collision_audit.md, whose -> // package_metadata/finished_features/v1_0_0/unity_build_collision_audit.md, whose (rejected in PR #84; id 86fe368414ae)
