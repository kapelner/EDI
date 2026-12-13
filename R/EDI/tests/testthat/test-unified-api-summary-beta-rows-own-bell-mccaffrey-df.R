# v1.1.0-TODO-298 / DECISION-v1.1.0-TODO-298b (c): under a coefficient-specific df (Bell-McCaffrey) every beta_j row of
# get_summary() uses that coefficient's own df; the treatment row keeps the treatment contrast's.
test_that("beta_j rows use each coefficient's own Bell-McCaffrey df", {
	skip_on_cran()
	ols = unified_api_fixture_object("InferenceContinOLS")$duplicate()
	tab = NULL
	capture.output(tab <- ols$get_summary(procedure = edi_wald(se = "HC2", df = "bell_mccaffrey")))
	pr = ols$.__enclos_env__$private
	parts = pr$wald_linear_parts()
	X = as.matrix(parts$X); y = as.numeric(parts$y)
	b = solve(crossprod(X), crossprod(X, y))
	e = as.numeric(y - X %*% b)
	bread = ols_hc2_setup_cpp(X)$bread
	k = ncol(X)
	dfs = vapply(seq_len(k), function(j) hc_meat_cpp(NULL, e, X, bread, "HC2", contrast = as.numeric(seq_len(k) == j), unweighted_ols = TRUE, warn = FALSE)$df_bell_mccaffrey, numeric(1))
	names(dfs) = colnames(X)
	expect_gt(length(unique(round(dfs, 6))), 1L)
	cov_rows = setdiff(rownames(tab), "treatment")
	expect_true(all(cov_rows %in% names(dfs)))
	z = tab[cov_rows, "Estimate"] / tab[cov_rows, "Std. Error"]
	expect_equal(unname(tab[cov_rows, "p-value"]), unname(2 * stats::pt(-abs(z), df = dfs[cov_rows])), tolerance = 1e-8)
	expect_true(any(grepl("own bell_mccaffrey df", attr(tab, "notes"))))
})
