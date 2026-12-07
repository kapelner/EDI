test_that("SimulationFramework discovers randomization inference by capability", {
	sf = SimulationFramework$new(
		response_type = "continuous",
		design_classes_and_params = list(),
		inference_classes_and_params = list(),
		n = 4L,
		p = 1L,
		verbose = FALSE
	)
	priv = sf$.__enclos_env__$private
	priv$inf_types = c("estimate", "rand_pval", "rand_ci")
	priv$current_response_type = "continuous"

	fake_inference = function(capabilities) {
		env = new.env(parent = emptyenv())
		env$supports = function(capability) {
			stats::setNames(capability %in% capabilities, capability)
		}
		env
	}
	# DECISION-v1.1.0-TODO-299y: every call key is planned; a request the object does not offer is
	# recorded as a refused row by the worker, decided by sim_request_supported().
	expect_identical(priv$.valid_inference_types(fake_inference(character())), c("estimate", "rand_pval", "rand_ci"))
	reqs = EDI:::sim_parse_inference_procedures(list(rand = edi_randomization()))
	supported = function(caps, key) EDI:::sim_request_supported(reqs[[key]], reqs[[key]]$spec, fake_inference(caps), "continuous")
	expect_true(supported("randomization_test", "rand_pval"))
	expect_false(supported("randomization_test", "rand_ci"))
	expect_true(supported(c("randomization_test", "randomization_ci"), "rand_ci"))
	expect_false(supported(character(), "rand_pval"))
	expect_false(EDI:::sim_request_supported(reqs$rand_ci, reqs$rand_ci$spec,
		fake_inference(c("randomization_test", "randomization_ci")), "incidence"))
})
