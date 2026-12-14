# Generates fixtures/icsp_ph_icenreg_golden.rds: icenReg::ic_sp(model = "ph") reference fits on
# seeded interval-censored fixtures, frozen so the native-port golden tests
# (test-icsp-ph-native-port-matches-icenreg-golden.R) run without icenReg installed.
# v1.2.0-TODO-282. Run from R/package_tests/testthat_bulk with icenReg installed:
#   Rscript fixtures/icsp_ph_icenreg_golden_generate.R
icsp_golden_cases = function() {
	mk = function(name, n, p, kind, seed, bs_seed, B) {
		set.seed(seed)
		X = matrix(rnorm(n * p), n, p)
		X[, 1] = rbinom(n, 1, 0.5)
		colnames(X) = c("treatment", "x1", "x2")[seq_len(p)]
		beta = c(0.6, -0.4, 0.3)[seq_len(p)]
		T = rweibull(n, shape = 1.3, scale = exp(-(X %*% beta) / 1.3))
		L = R = numeric(n)
		if (kind == "current_status") {
			C = runif(n, 0.2, 2)
			L = ifelse(T <= C, 0, C)
			R = ifelse(T <= C, C, Inf)
		} else if (kind == "mixed") {
			# exact, interval, right- and left-censored rows
			type = sample(c("exact", "interval", "right", "left"), n, replace = TRUE, prob = c(0.2, 0.5, 0.15, 0.15))
			for (i in seq_len(n)) {
				if (type[i] == "exact") { L[i] = R[i] = T[i] }
				else if (type[i] == "interval") { a = runif(1, 0, 0.6); L[i] = max(0, T[i] - a); R[i] = T[i] + runif(1, 0, 0.6) }
				else if (type[i] == "right") { L[i] = T[i] * runif(1, 0.3, 1); R[i] = Inf }
				else { L[i] = 0; R[i] = T[i] / runif(1, 0.3, 1) }
			}
		} else if (kind == "ties") {
			# visits on an integer-ish grid: many shared endpoints
			visits = seq(0.25, 2.5, by = 0.25)
			for (i in seq_len(n)) {
				before = visits[visits < T[i]]
				L[i] = if (length(before)) max(before) else 0
				R[i] = if (T[i] > max(visits)) Inf else min(visits[visits >= T[i]])
			}
		}
		list(name = name, n = n, p = p, kind = kind, L = L, R = R, X = X, bs_seed = bs_seed, B = B)
	}
	list(
		mk("current_status_n200_p1", 200, 1, "current_status", 101, 11, 50),
		mk("mixed_n50_p2", 50, 2, "mixed", 202, 22, 50),
		mk("ties_n200_p3", 200, 3, "ties", 303, 33, 50),
		mk("mixed_n1000_p2", 1000, 2, "mixed", 404, 44, 20)
	)
}

if (sys.nframe() == 0L) {
	stopifnot(requireNamespace("icenReg", quietly = TRUE))
	cases = icsp_golden_cases()
	out = lapply(cases, function(cs) {
		dat = as.data.frame(cs$X)
		dat$.L = cs$L; dat$.R = cs$R
		fmla = stats::as.formula(paste("cbind(.L, .R) ~", paste(colnames(cs$X), collapse = " + ")))
		f0 = suppressWarnings(icenReg::ic_sp(fmla, data = dat, model = "ph", bs_samples = 0))
		set.seed(cs$bs_seed)
		fb = suppressWarnings(icenReg::ic_sp(fmla, data = dat, model = "ph", bs_samples = cs$B))
		cs$ref = list(coefficients = f0$coefficients, llk = f0$llk, iterations = f0$iterations,
			p_hat = f0$p_hat, T_bull_Intervals = unname(f0$T_bull_Intervals),
			bs_coefficients = fb$coefficients, var = fb$var, bsMat = fb$bsMat)
		cs
	})
	attr(out, "icenReg_version") = as.character(utils::packageVersion("icenReg"))
	attr(out, "R_version") = R.version.string
	attr(out, "generated") = as.character(Sys.Date())
	saveRDS(out, "fixtures/icsp_ph_icenreg_golden.rds", version = 2)
}
