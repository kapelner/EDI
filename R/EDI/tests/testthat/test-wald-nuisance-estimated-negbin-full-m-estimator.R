# DECISION-v1.1.0-TODO-294f (v1.1.0-TODO-294, hc_sandwich_standard_errors_all_classes.md TODO-4): edi_wald(nuisance = ).
# The default "held_fixed" holds a separately estimated nuisance parameter (NegBin's log theta) at its estimate, the
# sandwich::vcovHC(MASS::glm.nb) convention every existing SE follows, so it changes no output and is left out of the
# printed spec. "estimated" is the full M-estimator sandwich in (beta, log theta), offered where the robust-SE registry
# sets wald_nuisance_supported (InferenceCountNegBin), with se = "HC0" / "HC1" only; HC1 multiplies by n / (n - k)
# with k counting log theta. The reference is derived independently in R as in test-glm-fitters-sandwich-parts.R:
# per-unit scores by numDeriv::jacobian of dnbinom(y_i, size = exp(log theta), mu = exp(x_i' beta), log = TRUE), the
# bread by solve(-numDeriv::hessian) of their sum, both at EDI's estimate, V = B (S'S) B.

nb_unit_negbin = function() {
	d = rse_glm_data("unit")
	des = DesignFixedTestFixture$new(n = nrow(d), response_type = "count", verbose = FALSE)
	rse_glm_fill(des, data.frame(x = d$x), d$w, d$yc)
	list(inf = rse_glm_new("InferenceCountNegBin", des), d = d)
}

nb_refusal_reason = function(expr) {
	e = tryCatch({ force(expr); NULL }, edi_unsupported_procedure = function(e) e)
	if (is.null(e)) NA_character_ else e$reason
}

test_that("the schema and registry: nuisance defaults to \"held_fixed\", is left out of the printed spec, NegBin alone offers \"estimated\"", {
	expect_identical(edi_wald()$args$nuisance, "held_fixed")
	expect_identical(format(edi_wald()), "edi_wald(se = \"auto\", df = \"auto\", information = \"auto\")")
	expect_identical(format(edi_wald(se = "HC1", nuisance = "held_fixed")), format(edi_wald(se = "HC1")))
	expect_match(format(edi_wald(se = "HC1", nuisance = "estimated")), "nuisance = \"estimated\"", fixed = TRUE)
	expect_error(edi_wald(nuisance = "profiled"), class = "edi_invalid_argument")
	props = EDI:::EDI_INFERENCE_ROBUST_SE_PROPERTIES
	expect_identical(names(Filter(function(e) isTRUE(e$wald_nuisance_supported), props)), "InferenceCountNegBin")
	for (nm in names(props)) expect_true(is.logical(props[[nm]]$wald_nuisance_supported) && length(props[[nm]]$wald_nuisance_supported) == 1L, info = nm)
	expect_identical(EDI:::edi_unified_wald_nuisance_values("InferenceCountNegBin"), c("held_fixed", "estimated"))
	expect_identical(EDI:::edi_unified_wald_nuisance_values("InferenceCountPoisson"), "held_fixed")
})

test_that("nuisance = \"held_fixed\" (explicit or default) reproduces the existing outputs and spec text", {
	skip_on_cran()
	skip_without_glm_sandwich_parts()
	inf = nb_unit_negbin()$inf
	for (se in c("class_default", "classical", "HC0", "HC1", "HC3")) {
		a = inf$compute_ci(procedure = edi_wald(se = se))
		b = inf$compute_ci(procedure = edi_wald(se = se, nuisance = "held_fixed"))
		expect_identical(as.numeric(a), as.numeric(b), info = se)
		expect_identical(format(procedure_used(a)), format(procedure_used(b)), info = se)
		expect_false(grepl("nuisance", format(procedure_used(a)), fixed = TRUE), info = se)
		expect_null(attr(a, "diagnostics")$nuisance)
		expect_identical(as.numeric(inf$compute_se(procedure = edi_wald(se = se))),
			as.numeric(inf$compute_se(procedure = edi_wald(se = se, nuisance = "held_fixed"))), info = se)
	}
})

test_that("nuisance = \"estimated\" with HC0 / HC1 is the full M-estimator sandwich in (beta, log theta) (numDeriv reference)", {
	skip_on_cran()
	skip_without_glm_sandwich_parts()
	skip_if_not_installed("numDeriv")
	x = nb_unit_negbin(); inf = x$inf; d = x$d
	est = as.numeric(inf$compute_estimate())
	mod = inf$.__enclos_env__$private$cached_mod
	X = cbind(1, d$w, d$x)
	y = d$yc
	n = nrow(X)
	expect_equal(as.numeric(mod$b)[2L], est, tolerance = 1e-12)
	par = c(as.numeric(mod$b), log(mod$theta_hat))
	ll_i = function(par) stats::dnbinom(y, size = exp(par[4]), mu = exp(as.numeric(X %*% par[1:3])), log = TRUE)
	S_ref = numDeriv::jacobian(ll_i, par)
	B_ref = solve(-numDeriv::hessian(function(par) sum(ll_i(par)), par))
	V_ref = B_ref %*% crossprod(S_ref) %*% B_ref
	se_hc0 = sqrt(V_ref[2L, 2L])
	k = 4L  # beta (3) + log theta
	se_hc1 = sqrt(V_ref[2L, 2L] * n / (n - k))

	r0 = inf$compute_se(procedure = edi_wald(se = "HC0", nuisance = "estimated"))
	expect_equal(as.numeric(r0), se_hc0, tolerance = 1e-6)
	r1 = inf$compute_se(procedure = edi_wald(se = "HC1", nuisance = "estimated"))
	expect_equal(as.numeric(r1), se_hc1, tolerance = 1e-6)
	# HC1 = HC0 x sqrt(n / (n - k)), k counting log theta, exactly
	expect_equal(as.numeric(r1) / as.numeric(r0), sqrt(n / (n - k)), tolerance = 1e-12)
	# the theta-fixed default differs on these overdispersed data
	held = as.numeric(inf$compute_se(procedure = edi_wald(se = "HC0")))
	expect_gt(abs(as.numeric(r0) / held - 1), 1e-6)

	# resolved spec: the diagnostics record the nuisance choice; r0 is a compute_se() result, which has no reference
	# distribution, so its df resolves to "not_applicable" (v1.1.0-TODO-299 Phase 4 review fix (7))
	expect_identical(procedure_used(r0)$args$nuisance, "estimated")
	expect_identical(procedure_used(r0)$args$df, "not_applicable")
	expect_match(format(procedure_used(r0)), "nuisance = \"estimated\"", fixed = TRUE)
	expect_identical(attr(r0, "diagnostics")$nuisance, "estimated")

	# p-value and CI are the plain Wald ones on that SE (normal, and t(df) with an explicit df)
	ci = as.numeric(inf$compute_ci(procedure = edi_wald(se = "HC0", nuisance = "estimated"), alpha = 0.05))
	expect_equal(ci, est + c(-1, 1) * stats::qnorm(0.975) * as.numeric(r0), tolerance = 1e-12)
	p = inf$compute_pval(procedure = edi_wald(se = "HC1", nuisance = "estimated"))
	expect_equal(as.numeric(p), 2 * stats::pnorm(-abs(est / as.numeric(r1))), tolerance = 1e-12)
	ci30 = as.numeric(inf$compute_ci(procedure = edi_wald(se = "HC1", df = 30, nuisance = "estimated"), alpha = 0.05))
	expect_equal(ci30, est + c(-1, 1) * stats::qt(0.975, 30) * as.numeric(r1), tolerance = 1e-12)
})

test_that("the sandwich memo and the result memo are keyed on nuisance", {
	skip_on_cran()
	skip_without_glm_sandwich_parts()
	inf = nb_unit_negbin()$inf
	a = as.numeric(inf$compute_se(procedure = edi_wald(se = "HC0")))
	b = as.numeric(inf$compute_se(procedure = edi_wald(se = "HC0", nuisance = "estimated")))
	a2 = as.numeric(inf$compute_se(procedure = edi_wald(se = "HC0")))
	b2 = as.numeric(inf$compute_se(procedure = edi_wald(se = "HC0", nuisance = "estimated")))
	expect_false(identical(a, b))
	expect_identical(a, a2)
	expect_identical(b, b2)
	cache = inf$.__enclos_env__$private$cached_values$wald_sandwich
	expect_true(all(c("HC0", "HC0|nuisance_estimated") %in% names(cache)))
})

test_that("nuisance = \"estimated\" is refused with every other se and on classes without a nuisance parameter", {
	skip_on_cran()
	inf = nb_unit_negbin()$inf
	for (se in c("HC2", "HC3", "HC4", "HC4m", "HC5", "classical", "class_default", "auto")) {
		for (verb in c("se", "pval", "ci")) {
			f = switch(verb, se = inf$compute_se, pval = inf$compute_pval, ci = inf$compute_ci)
			expect_identical(nb_refusal_reason(f(procedure = edi_wald(se = se, nuisance = "estimated"))), "wald_nuisance_se_not_supported", info = paste(se, verb))
		}
	}
	expect_identical(nb_refusal_reason(inf$compute_se(procedure = edi_wald(se = "jackknife", nuisance = "estimated"))), "wald_nuisance_se_not_supported")
	expect_identical(nb_refusal_reason(inf$compute_ci(procedure = edi_wald(se = edi_jackknife(), nuisance = "estimated"))), "wald_nuisance_se_not_supported")
	expect_error(inf$compute_se(procedure = edi_wald(se = "HC3", nuisance = "estimated")), "leverage", class = "edi_unsupported_procedure")
	# the cluster types, on a cluster design
	d = rse_glm_data("cluster")
	des = DesignFixedCluster$new(n = nrow(d), response_type = "count", cluster_col = "cl", verbose = FALSE)
	rse_glm_fill(des, data.frame(x = d$x, z = d$z, cl = factor(d$cl)), d$w, d$yc)
	clus = rse_glm_new("InferenceCountNegBin", des)
	for (se in c("CR0a", "CR0b", "CR1", "CR2a", "CR2b", "CR3")) {
		expect_identical(nb_refusal_reason(clus$compute_se(procedure = edi_wald(se = se, nuisance = "estimated"))), "wald_nuisance_se_not_supported", info = se)
	}
	# classes whose registry does not offer it, whatever the se
	for (cl in c("InferenceCountPoisson", "InferenceIncidLogRegr")) {
		o = rse_glm_new(cl, rse_glm_unit_design(cl))
		for (se in c("HC0", "HC1", "auto")) {
			expect_identical(nb_refusal_reason(o$compute_se(procedure = edi_wald(se = se, nuisance = "estimated"))), "wald_nuisance_not_supported", info = paste(cl, se))
		}
	}
	ols = DesignFixedTestFixture$new(n = 40L, response_type = "continuous", verbose = FALSE)
	set.seed(1); rse_glm_fill(ols, data.frame(x = stats::rnorm(40)), rep(0:1, 20), stats::rnorm(40))
	o = suppressWarnings(InferenceContinOLS$new(ols, verbose = FALSE))
	expect_error(o$compute_pval(procedure = edi_wald(se = "HC1", nuisance = "estimated")), "no separately estimated nuisance parameter", class = "edi_unsupported_procedure")
})
