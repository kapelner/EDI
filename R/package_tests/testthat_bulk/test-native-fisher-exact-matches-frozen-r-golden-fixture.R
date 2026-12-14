library(testthat)
library(EDI)

# Native exact conditional test (edi_fisher_exact_test()) against frozen stats::fisher.test() /
# stats::mantelhaen.test(exact = TRUE) outputs in R/package_tests/fisher_exact_golden/fisher_exact_golden.csv
# (written by generate_fisher_exact_golden.R next to it; the R version is recorded per row). The same fixture is
# meant for the Python core's parity tests. p-values: 1e-13 relative; estimate and limits: 1e-10 relative, or
# within 2 * uniroot()'s default tol on the scale t = min(psi, 1/psi) on a uniroot path flip.

E = asNamespace("EDI")
skip_if_not(exists("edi_fisher_exact_cpp", envir = E), "this EDI build lacks the native exact conditional test (rebuild needed)")
FX = get("edi_fisher_exact_test", envir = E)

find_fixture = function() {
	for (p in c(file.path("..", "fisher_exact_golden", "fisher_exact_golden.csv"),
			file.path("R", "package_tests", "fisher_exact_golden", "fisher_exact_golden.csv"),
			file.path("..", "..", "package_tests", "fisher_exact_golden", "fisher_exact_golden.csv"))) {
		if (file.exists(p)) return(p)
	}
	NULL
}

test_that("every frozen fisher.test / mantelhaen.test case is reproduced", {
	path = find_fixture()
	skip_if(is.null(path), "fisher_exact_golden.csv not found")
	g = utils::read.csv(path, colClasses = "character")
	expect_gt(nrow(g), 50)
	tol = .Machine$double.eps^0.25
	num = function(v) as.numeric(v)
	near = function(e, r, info) {
		if (identical(e, r) || (is.infinite(r) && isTRUE(e == r))) return(invisible())
		if (abs(e - r) <= 1e-10 * abs(r)) return(invisible())
		ts = function(q) if (q <= 1) q else 1 / q
		expect_true(abs(ts(e) - ts(r)) <= 2 * tol, info = info)
	}
	for (i in seq_len(nrow(g))) {
		row = g[i, ]
		cells = lapply(row[c("a", "b", "c", "d")], function(v) as.numeric(strsplit(v, ";", fixed = TRUE)[[1]]))
		K = length(cells$a)
		x = if (row$stratified == "1") {
			arr = array(0, c(2L, 2L, K)); arr[1, 1, ] = cells$a; arr[1, 2, ] = cells$b; arr[2, 1, ] = cells$c; arr[2, 2, ] = cells$d; arr
		} else matrix(c(cells$a, cells$c, cells$b, cells$d), 2)
		e = FX(x, or = num(row$or), alternative = row$alternative, conf.level = num(row$conf_level))
		info = paste("case", row$case)
		expect_equal(e$p.value, num(row$p_value), tolerance = 1e-13, info = info)
		near(unname(e$estimate), num(row$estimate), info)
		near(e$conf.int[1], num(row$conf_low), info)
		near(e$conf.int[2], num(row$conf_high), info)
	}
})
