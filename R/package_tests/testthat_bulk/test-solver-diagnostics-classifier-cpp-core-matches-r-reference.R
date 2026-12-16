# v1.1.0-TODO-3 (optimizer_diagnostics_report.md TODO-3): edi_classify_fit() runs its checks and
# matrix work in the C++ core edi_classify_fit_core_cpp(). This file keeps the R classifier the core
# replaced, verbatim apart from the namespace prefixes, the two Newton-decrement
# diagnostics (DECISION-v1.1.0-TODO-325) and the divergence-first check (DECISION-v1.1.0-TODO-325c), as the reference, and checks the two agree
# verdict for verdict on thousands of synthetic fits: every reason code, fixed parameters and the
# zero-row cascade, correlation conditioning, the reduce_information hook, condition numbers either
# side of the rcond <= sqrt(eps) threshold, NA / Inf / missing fields, and fields that need base R's
# coercion (strings, factors, data frames, partial `$` names).
library(testthat)
library(EDI)

# The R classifier before the move to C++ (inference_solver_diagnostics.R at f0bc7378).
.edi_classify_fit_r_reference = function(mod, j_treat, policy = EDI:::edi_fit_usability_policy(), require_variance = FALSE,
		check_treatment = TRUE, fixed_idx = NULL, require_information_pd = TRUE, optimizer = NULL){
	reciprocal_condition = NA_real_
	b = if (is.null(mod)) numeric(0) else suppressWarnings(as.numeric(mod$b))
	result = function(reason, variance = NA_real_){
		usable = is.na(reason)
		boundary_hit = if (is.null(mod)) NA else EDI:::.edi_scalar_or_na(mod$variance_boundary_hit, as.logical)
		category = if (usable) {
			if (isTRUE(boundary_hit)) "variance_boundary" else NA_character_
		} else unname(EDI:::EDI_SOLVER_DIAGNOSTIC_CODES[reason])
		severity = if (!usable) "failure" else if (isTRUE(boundary_hit)) "warning" else "ok"
		finite_b = b[is.finite(b)]
		list(
			usable = usable,
			reason = reason,
			category = category,
			severity = severity,
			variance = variance,
			diagnostics = list(
				converged = if (is.null(mod)) NA else EDI:::.edi_scalar_or_na(mod$converged, as.logical),
				hit_iteration_cap = if (is.null(mod)) NA else EDI:::.edi_scalar_or_na(mod$hit_iteration_cap, as.logical),
				iterations = if (is.null(mod)) NA_integer_ else EDI:::.edi_scalar_or_na(if (!is.null(mod$num_iter)) mod$num_iter else mod$iterations, as.integer),
				gradient_norm = if (is.null(mod)) NA_real_ else EDI:::.edi_scalar_or_na(mod$gradient_norm),
				information_min_eigenvalue = if (is.null(mod)) NA_real_ else EDI:::.edi_scalar_or_na(mod$min_eigenvalue_information),
				information_condition_number = if (is.finite(reciprocal_condition) && reciprocal_condition > 0) 1 / reciprocal_condition else NA_real_,
				coefficient_abs_max = if (length(finite_b)) max(abs(finite_b)) else NA_real_,
				boundary_hit = boundary_hit,
				boundary_type = if (isTRUE(boundary_hit)) "variance_component" else NULL,
				optimizer = optimizer,
				optimizer_code = NA_integer_,
				diagnostic_category = category,
				diagnostic_severity = severity,
				# DECISION-v1.1.0-TODO-325: edi_classify_fit() appends the decrement fields after the core.
				newton_decrement = if (is.list(mod)) EDI:::.edi_scalar_or_na(mod$newton_decrement) else NA_real_,
				decrement_plateau = if (is.list(mod)) EDI:::.edi_scalar_or_na(mod$decrement_plateau, as.logical) else NA
			)
		)
	}

	if (is.null(mod)) return(result("fit_unavailable"))
	# DECISION-v1.1.0-TODO-325c (a), the one change since f0bc7378: a finite treatment coefficient beyond the
	# ceiling is separation before (and whether or not) the fit converged.
	if (check_treatment) {
		j_div = suppressWarnings(as.integer(j_treat)[1L])
		beta_div = if (is.finite(j_div) && j_div >= 1L && j_div <= length(b)) b[j_div] else NA_real_
		if (is.finite(beta_div) && abs(beta_div) > policy$max_abs_treatment_coef) return(result("extreme_treatment_coefficient"))
	}
	if (!isTRUE(mod$converged)) return(result("not_converged"))
	if (policy$require_iteration_cap_clear && !identical(mod$hit_iteration_cap, FALSE)) return(result("iteration_cap_reached"))
	if (policy$require_finite_gradient) {
		gradient_norm = suppressWarnings(as.numeric(mod$gradient_norm)[1L])
		if (length(gradient_norm) == 0L || !is.finite(gradient_norm)) return(result("gradient_norm_nonfinite"))
	}

	j_treat = suppressWarnings(as.integer(j_treat)[1L])
	if (policy$check_all_coefficients) {
		if (!is.finite(j_treat) || j_treat < 1L || j_treat > length(b) || any(!is.finite(b))) {
			return(result("coefficients_nonfinite"))
		}
	}
	if (check_treatment) {
		beta = if (is.finite(j_treat) && j_treat >= 1L && j_treat <= length(b)) b[j_treat] else NA_real_
		if (!is.finite(beta)) return(result("coefficients_nonfinite"))
		if (abs(beta) > policy$max_abs_treatment_coef) return(result("extreme_treatment_coefficient"))
	}

	information = NULL
	for (field in policy$information_fields) {
		if (!is.null(mod[[field]])) {
			information = mod[[field]]
			break
		}
	}
	chol_information_free = NULL
	free_idx = integer(0)
	if (is.null(information)) {
		if (policy$information_required) return(result("information_unavailable"))
	} else {
		information = tryCatch(as.matrix(information), error = function(e) NULL)
		if (is.null(information) || nrow(information) < 1L || nrow(information) != ncol(information) ||
				(policy$check_information_dimension && nrow(information) != length(b)) ||
				any(!is.finite(information))) {
			return(result("information_unavailable"))
		}
		information = (information + t(information)) / 2

		if (require_information_pd) {
			# Parameters held fixed during optimization (a delta-constrained null
			# fit, e.g. fit_null()'s fixed_idx = j_treat) are structurally
			# unidentified in the returned information matrix -- excluding the
			# fixed dimension(s) can in turn leave OTHER parameters unidentified
			# too (e.g. a stereotype-model loading whose only nonzero information
			# entries were cross-terms with the now-fixed treatment coefficient,
			# so its row collapses to all-zero once that column is dropped).
			# Cascade the exclusion until no further all-zero rows remain, then
			# check PD/conditioning only over the parameters that are genuinely
			# identified at this fit.
			free_idx = seq_len(nrow(information))
			if (!is.null(fixed_idx)) {
				fixed_idx = suppressWarnings(as.integer(fixed_idx))
				fixed_idx = fixed_idx[is.finite(fixed_idx) & fixed_idx >= 1L & fixed_idx <= nrow(information)]
				free_idx = setdiff(free_idx, fixed_idx)
				repeat {
					if (length(free_idx) < 1L) break
					sub = information[free_idx, free_idx, drop = FALSE]
					row_max = apply(abs(sub), 1L, max)
					zero_local = which(row_max <= 1e-8)
					if (length(zero_local) == 0L) break
					free_idx = free_idx[-zero_local]
				}
			}
			if (length(free_idx) < 1L) return(result("information_unavailable"))
			information_free = information[free_idx, free_idx, drop = FALSE]
			if (is.null(fixed_idx) && is.function(policy$reduce_information)) {
				reduced = policy$reduce_information(information_free, mod)
				if (is.character(reduced)) return(result(reduced[1L]))
				information_free = reduced
				free_idx = integer(0) # reduced coordinates no longer map to b
			}
			if (identical(policy$conditioning, "correlation")) {
				# Conditioning should measure dependence between directions, not their units.
				information_diagonal = diag(information_free)
				if (any(information_diagonal <= 0)) return(result("information_not_positive_definite"))
				information_scale = sqrt(information_diagonal)
				information_check = t(information_free / information_scale) / information_scale
				if (any(!is.finite(information_check))) return(result("information_not_positive_definite"))
			} else {
				information_check = information_free
			}
			chol_check = tryCatch(chol(information_check), error = function(e) NULL)
			if (is.null(chol_check)) return(result("information_not_positive_definite"))
			reciprocal_condition = tryCatch(rcond(information_check), error = function(e) NA_real_)
			if (!is.finite(reciprocal_condition) || reciprocal_condition <= sqrt(.Machine$double.eps)) {
				return(result("information_ill_conditioned"))
			}
			if (identical(policy$conditioning, "raw")) chol_information_free = chol_check
		}
	}

	variance = NA_real_
	for (field in policy$variance_fields) {
		if (!is.null(mod[[field]])) {
			variance = suppressWarnings(as.numeric(mod[[field]])[1L])
			break
		}
	}
	if (length(variance) == 0L) variance = NA_real_
	if (policy$variance_from_information && (!is.finite(variance) || variance <= 0) &&
			!is.null(chol_information_free) && j_treat %in% free_idx) {
		j_free_pos = match(j_treat, free_idx)
		variance = tryCatch(chol2inv(chol_information_free)[j_free_pos, j_free_pos], error = function(e) NA_real_)
	}
	if (require_variance && (!is.finite(variance) || variance <= 0)) {
		return(result("treatment_variance_unavailable", variance))
	}
	result(NA_character_, variance)
}


# ---- synthetic fits ----------------------------------------------------------------------------

# A symmetric p x p matrix with eigenvalues spread over `log10_cond` decades.
cf_spd = function(p, log10_cond = runif(1, 0, 4), scale = 10^runif(p, -2, 2)) {
	Q = qr.Q(qr(matrix(rnorm(p * p), p, p)))
	ev = 10^seq(0, -log10_cond, length.out = p)
	M = Q %*% diag(ev, p) %*% t(Q)
	M = M * outer(scale, scale)
	(M + t(M)) / 2
}

cf_pick = function(...) { x = list(...); x[[sample.int(length(x), 1L)]] }

cf_information = function(p) {
	kind = sample(c("pd", "pd", "pd", "near", "near", "neg", "asym", "zero_rows", "na", "inf", "wrong_dim",
		"nonsquare", "vector", "scalar", "df", "char", "int", "lgl"), 1L)
	switch(kind,
		pd = cf_spd(p),
		# rcond near sqrt(.Machine$double.eps) ~ 1.5e-8, i.e. condition numbers around 7e7
		near = cf_spd(p, log10_cond = runif(1, 6.5, 9), scale = if (runif(1) < 0.5) rep(1, p) else 10^runif(p, -1, 1)),
		neg = { M = cf_spd(p); e = eigen(M, symmetric = TRUE); e$values[p] = -abs(e$values[p]) * runif(1, 0, 2); e$vectors %*% diag(e$values, p) %*% t(e$vectors) },
		asym = { M = cf_spd(p); M + matrix(rnorm(p * p, sd = 0.01 * max(abs(M))), p, p) },
		zero_rows = { M = cf_spd(p); z = sample.int(p, sample.int(max(1L, p - 1L), 1L)); M[z, ] = 0; M[, z] = 0
			if (runif(1) < 0.5) { M[z, z] = 1e-10 }; if (runif(1) < 0.3 && p > 2) { k = setdiff(seq_len(p), z)[1L]; M[k, z] = M[z, k] = 1e-3 }; M },
		na = { M = cf_spd(p); M[sample.int(p * p, 1L)] = cf_pick(NA_real_, NaN); M },
		inf = { M = cf_spd(p); M[sample.int(p * p, 1L)] = cf_pick(Inf, -Inf); M },
		wrong_dim = cf_spd(p + cf_pick(1L, -1L, 2L)),
		nonsquare = matrix(rnorm(p * (p + 1L)), p, p + 1L),
		vector = as.numeric(cf_spd(p))[seq_len(p)],
		scalar = runif(1, -1, 3),
		df = as.data.frame(cf_spd(p)),
		char = { M = cf_spd(p); matrix(as.character(M), p, p) },
		int = { M = round(cf_spd(p) * 10); storage.mode(M) = "integer"; M },
		lgl = matrix(TRUE, p, p) | diag(p) > 0)
}

cf_hook = function() {
	kind = sample(c("stereotype", "identity", "code", "na_code", "random", "nonsquare", "empty", "drop_last"), 1L)
	switch(kind,
		stereotype = function(information, mod){
			n_b = length(mod$b)
			reduced = EDI:::.stereotype_boundary_reduced_information(information, EDI:::.stereotype_n_alpha(information, n_b), n_b)
			if (reduced$n_flat == 0L) return(information)
			if (n_b < 2L) return("loading_boundary_treatment_only")
			reduced$information
		},
		identity = function(information, mod) information,
		code = function(information, mod) "loading_boundary_treatment_only",
		na_code = function(information, mod) NA_character_,
		random = local({
			# Deterministic in its input, so the core and the reference see the same reduction.
			seed = sample.int(1e6, 1L)
			function(information, mod) {
				old = get(".Random.seed", globalenv())
				on.exit(assign(".Random.seed", old, globalenv()))
				set.seed(seed + nrow(information))
				cf_spd(nrow(information), log10_cond = runif(1, 0, 9))
			}
		}),
		nonsquare = function(information, mod) matrix(1, nrow(information), nrow(information) + 1L),
		empty = function(information, mod) matrix(0, 0L, 0L),
		drop_last = function(information, mod) information[-nrow(information), -nrow(information), drop = FALSE])
}

cf_random_case = function() {
	p = sample.int(12L, 1L)
	b = rnorm(p, sd = cf_pick(0.5, 3, 8))
	if (runif(1) < 0.1) b[sample.int(p, 1L)] = cf_pick(NA_real_, NaN, Inf, -Inf)
	if (runif(1) < 0.1) b[1L] = cf_pick(10, -10, 10 + 1e-12, 2, 2 + 1e-9)
	mod = list(b = b)
	if (runif(1) < 0.05) mod = list(beta = b)              # mod$b partially matches "beta"
	if (runif(1) < 0.03) mod = list(beta = b, bb = b)      # two partial matches: mod$b is NULL
	if (runif(1) < 0.04) mod$b = cf_pick(as.character(b), factor(round(b, 1)), as.list(b), as.integer(round(b)), b > 0)
	mod$converged = if (runif(1) < 0.85) TRUE else cf_pick(FALSE, NA, NULL, 1, "TRUE", c(TRUE, TRUE), structure(TRUE, names = "a"))
	if (runif(1) < 0.03) { mod$converged_flag = TRUE; mod$converged = NULL } # mod$converged partially matches
	mod$hit_iteration_cap = if (runif(1) < 0.85) FALSE else cf_pick(TRUE, NA, NULL, 0, 0L, "FALSE", structure(FALSE, names = "a"), c(FALSE, FALSE))
	mod$gradient_norm = if (runif(1) < 0.85) 10^runif(1, -10, 0) else cf_pick(NA_real_, Inf, NaN, NULL, "1e-5", numeric(0), 3L)
	if (runif(1) < 0.7) mod$num_iter = cf_pick(7L, 12, 3.9, "5", 1e10, NA)
	if (runif(1) < 0.3) mod$iterations = cf_pick(4L, 2.5, "x")
	if (runif(1) < 0.5) mod$min_eigenvalue_information = cf_pick(runif(1), -runif(1), NA_real_, "0.5", 1L)
	if (runif(1) < 0.3) mod$variance_boundary_hit = cf_pick(TRUE, FALSE, NA, 1, 0L, "TRUE", "yes", c(TRUE, FALSE))
	n_par = if (runif(1) < 0.8) p else p + sample(0:3, 1L)
	info = if (runif(1) < 0.9) cf_information(n_par) else NULL
	slot = sample(c("fisher_information", "XtWX", "information"), 1L)
	mod[[slot]] = info
	if (runif(1) < 0.1) mod[[sample(c("fisher_information", "XtWX", "information"), 1L)]] = cf_information(n_par)
	if (runif(1) < 0.7) mod$ssq_b_j = cf_pick(runif(1), runif(1), -runif(1), 0, NA_real_, Inf, "0.3", numeric(0), 2L)
	if (runif(1) < 0.3) mod$ssq_b_1 = cf_pick(runif(1), -1, NA_real_)
	if (runif(1) < 0.02) mod = NULL

	policy = EDI:::edi_fit_usability_policy(
		max_abs_treatment_coef = cf_pick(Inf, 10, 2),
		require_iteration_cap_clear = runif(1) < 0.6,
		require_finite_gradient = runif(1) < 0.6,
		check_all_coefficients = runif(1) < 0.6,
		information_required = runif(1) < 0.6,
		check_information_dimension = runif(1) < 0.6,
		conditioning = cf_pick("raw", "correlation"),
		reduce_information = if (runif(1) < 0.3) cf_hook() else NULL,
		information_fields = cf_pick(c("fisher_information", "XtWX", "information"), "fisher_information", c("information", "XtWX"), character(0)),
		variance_fields = cf_pick("ssq_b_j", c("ssq_b_j", "ssq_b_1"), "ssq_b_1"),
		variance_from_information = runif(1) < 0.6)
	np = NROW(info)
	fixed_idx = if (runif(1) < 0.6) NULL else cf_pick(integer(0), 1L, sample.int(max(1L, np), min(2L, max(1L, np))),
		c(0L, np + 1L), NA_integer_, 1.7, c(TRUE, FALSE), "1")
	list(mod = mod, j_treat = if (runif(1) < 0.9) 1L else cf_pick(2, p, p + 1L, 0L, NA_integer_, 1.9, "1", -1L),
		policy = policy, require_variance = runif(1) < 0.4, check_treatment = runif(1) < 0.8, fixed_idx = fixed_idx,
		require_information_pd = runif(1) < 0.85, optimizer = cf_pick(NULL, "logistic_regression_with_var"))
}

cf_run = function(f, a) {
	tryCatch(suppressWarnings(f(a$mod, a$j_treat, a$policy, require_variance = a$require_variance,
		check_treatment = a$check_treatment, fixed_idx = a$fixed_idx,
		require_information_pd = a$require_information_pd, optimizer = a$optimizer)),
		error = function(e) structure(conditionMessage(e), class = "cf_error"))
}

# "" when the classifications agree: everything identical apart from the variance (1e-12 relative)
# and the condition number (1e-10 relative), which the core computes with the same LAPACK calls.
cf_compare = function(new, ref) {
	if (inherits(ref, "cf_error") || inherits(new, "cf_error")) {
		return(if (inherits(ref, "cf_error") && inherits(new, "cf_error")) "" else
			paste("error mismatch:", if (inherits(ref, "cf_error")) paste("reference", ref) else paste("core", new)))
	}
	near = function(x, y, tol) (is.na(x) && is.na(y) && identical(is.nan(x), is.nan(y))) ||
		(!is.na(x) && !is.na(y) && (x == y || abs(x - y) <= tol * max(abs(x), abs(y))))
	if (!identical(names(new), names(ref)) || !identical(names(new$diagnostics), names(ref$diagnostics))) return("names")
	for (f in c("usable", "reason", "category", "severity")) if (!identical(new[[f]], ref[[f]])) return(f)
	if (!is.double(new$variance) || !near(new$variance, ref$variance, 1e-12)) return("variance")
	for (f in names(ref$diagnostics)) {
		x = new$diagnostics[[f]]; y = ref$diagnostics[[f]]
		ok = if (f == "information_condition_number") is.double(x) && near(x, y, 1e-10) else identical(x, y)
		if (!ok) return(paste0("diagnostics$", f))
	}
	""
}

test_that("the C++ core classifies thousands of synthetic fits exactly as the R reference", {
	set.seed(20261214)
	n_cases = 6000L
	reasons = character(0)
	n_exact = 0L
	mismatches = character(0)
	for (i in seq_len(n_cases)) {
		a = suppressWarnings(cf_random_case()) # as.integer() of a non-finite b warns
		ref = cf_run(.edi_classify_fit_r_reference, a)
		new = cf_run(EDI:::edi_classify_fit, a)
		msg = cf_compare(new, ref)
		if (nzchar(msg)) mismatches = c(mismatches, sprintf("case %d: %s", i, msg))
		if (!inherits(ref, "cf_error")) {
			reasons = c(reasons, if (is.na(ref$reason)) "usable" else ref$reason)
			if (identical(new, ref)) n_exact = n_exact + 1L
		}
	}
	expect_identical(head(mismatches, 20L), character(0))
	# Every code the classifier can return turns up, so each branch was exercised.
	expect_true(all(c("usable", "fit_unavailable", "not_converged", "iteration_cap_reached", "gradient_norm_nonfinite",
		"coefficients_nonfinite", "extreme_treatment_coefficient", "loading_boundary_treatment_only",
		"information_unavailable", "information_not_positive_definite", "information_ill_conditioned",
		"treatment_variance_unavailable") %in% reasons))
	# The core calls the same LAPACK routines as chol(), rcond() and chol2inv(): bit-identical.
	expect_identical(n_exact, length(reasons))
})

test_that("near the rcond threshold the core and the reference reach the same verdict", {
	set.seed(7)
	tol = sqrt(.Machine$double.eps)
	n_flip_side = c(below = 0L, above = 0L)
	for (i in 1:1500) {
		p = sample(2:12, 1L)
		M = cf_spd(p, log10_cond = runif(1, log10(1 / tol) - 0.6, log10(1 / tol) + 0.6), scale = rep(1, p))
		for (conditioning in c("raw", "correlation")) {
			a = list(mod = list(b = c(0.3, rnorm(p - 1L)), converged = TRUE, hit_iteration_cap = FALSE, gradient_norm = 1e-8,
				fisher_information = M, ssq_b_j = NA_real_),
				j_treat = 1L, policy = EDI:::edi_fit_usability_policy(conditioning = conditioning), require_variance = TRUE,
				check_treatment = TRUE, fixed_idx = NULL, require_information_pd = TRUE, optimizer = NULL)
			ref = cf_run(.edi_classify_fit_r_reference, a)
			new = cf_run(EDI:::edi_classify_fit, a)
			expect_identical(cf_compare(new, ref), "", info = sprintf("case %d %s", i, conditioning))
			side = if (identical(ref$reason, "information_ill_conditioned")) "below" else "above"
			n_flip_side[side] = n_flip_side[side] + 1L
		}
	}
	expect_true(all(n_flip_side > 100L))
})

test_that("the fixed-parameter cascade, the hook and the variance from the information match on the adopters' fits", {
	set.seed(11)
	for (i in 1:400) {
		p = sample(2:10, 1L)
		M = cf_spd(p)
		z = sample.int(p, 1L)
		M[z, setdiff(seq_len(p), 1L)] = 0; M[setdiff(seq_len(p), 1L), z] = 0 # z only informed through b[1]
		mod = list(b = rnorm(p), converged = TRUE, hit_iteration_cap = FALSE, gradient_norm = 1e-9,
			fisher_information = M, ssq_b_j = cf_pick(NA_real_, -1, 0.2))
		for (fixed_idx in list(NULL, 1L, integer(0), c(1L, z))) for (conditioning in c("raw", "correlation")) {
			a = list(mod = mod, j_treat = cf_pick(1L, z, p), policy = EDI:::edi_fit_usability_policy(conditioning = conditioning,
				reduce_information = if (runif(1) < 0.5) cf_hook() else NULL), require_variance = runif(1) < 0.5,
				check_treatment = runif(1) < 0.5, fixed_idx = fixed_idx, require_information_pd = TRUE, optimizer = "x")
			expect_identical(cf_compare(cf_run(EDI:::edi_classify_fit, a), cf_run(.edi_classify_fit_r_reference, a)), "",
				info = sprintf("case %d", i))
		}
	}
})
