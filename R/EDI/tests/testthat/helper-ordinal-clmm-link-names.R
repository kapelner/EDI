# The ordinal::clmm link name that fits EDI's ordinal model (golden tests only; EDI itself never calls
# ordinal). ordinal::clmm fits the log-log model when asked for link = "cloglog" and the cloglog model
# when asked for "loglog" (verified in ordinal 2026.7.26 against an independent stats::integrate()
# oracle, test-ordinal-clmm-cloglog-reference-link-name.R; ordinal::clm is correct). EDI's "cloglog" is
# P(Y <= k) = 1 - exp(-exp(z)). Constant mapping (v1.1.0-TODO-321 removed EDI's runtime probe).
edi_test_clmm_link_name <- function(link) {
	if (identical(link, "cloglog")) "loglog" else link
}
