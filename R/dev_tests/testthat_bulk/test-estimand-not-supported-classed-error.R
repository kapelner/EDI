# v1.0.6-TODO-149 item (4): classes without the MarginalEstimand component used to fail
# set_estimand() with "attempt to apply non-function". The Inference root now provides
# set_estimand() / get_supported_estimands() that stop with a classed
# "edi_estimand_not_supported" error, and get_estimand() that returns "conditional";
# classes composing MarginalEstimand replace all three with the component's versions.
library(testthat)
library(EDI)

estimand_count_design = function(seed = 1L, n = 40L) {
	set.seed(seed)
	des = DesignSeqOneByOneBernoulli$new(n = n, response_type = "count", verbose = FALSE)
	for (i in seq_len(n)) {
		w = des$add_one_subject_to_experiment_and_assign(data.frame(x1 = rnorm(1)))
		des$add_one_subject_response(i, rpois(1, exp(0.5 + 0.3 * w)))
	}
	des
}

