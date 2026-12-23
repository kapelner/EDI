library(testthat)
library(EDI)

# InferenceMarginalEstimand (inference_all_abstract_marginal_estimand.R) is the
# shared set_estimand()/get_estimand()/get_supported_estimands() mixin composed
# by several classes (beta regression, ZOIB, zero-augmented Poisson) whose
# marginal_mean_diff/marginal_ratio delta-method paths already have dedicated
# tests this session. Those tests exercise concrete subclasses; the mixin's own
# contract -- case-insensitive normalization and the per-class
# "does not support estimand" rejection (distinct from normalize_estimand()'s
# syntax rejection, already covered in test-marginal-gcomp-helper-contracts.R)
# -- was never checked directly on the base mixin, which implicitly supports
# only "conditional" until a subclass overrides get_supported_estimands_impl().

