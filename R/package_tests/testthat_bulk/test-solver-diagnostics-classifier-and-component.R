# v1.1.0-TODO-3 (optimizer_diagnostics_report.md TODO-3): the shared fit classifier
# edi_classify_fit(), the stats::optim() classifier, and the SolverDiagnostics component
# (get_last_fit_diagnostics()) on InferenceOrdinalStereotypeLogitRegr,
# InferenceOrdinalKKCondAdjCatLogitRegr and InferenceIncidKKCondLogitOneLik.
library(testthat)
library(EDI)

# ---- stereotype: the classifier policy reproduces the former class-local guard ----------------

# The guard as it stood before the move (inference_ordinal_stereotype_logit.R, 2026-12-13), verbatim
# apart from the namespace prefixes.
legacy_stereotype_fit_is_usable <- function(fit, require_standard_error = FALSE, check_treatment = TRUE, fixed_idx = NULL, require_information_pd = TRUE){
	if (is.null(fit) || !isTRUE(fit$converged)) return(FALSE)
	if (check_treatment) {
		beta = suppressWarnings(as.numeric(fit$b)[1L])
		if (!is.finite(beta) || abs(beta) > 10) return(FALSE)
	}
	information = fit$fisher_information
	if (!is.null(information)) {
		information = suppressWarnings(as.matrix(information))
		if (nrow(information) < 1L || nrow(information) != ncol(information) || any(!is.finite(information))) {
			return(FALSE)
		}
		information = (information + t(information)) / 2
		if (require_information_pd) {
			free_idx = seq_len(nrow(information))
			if (!is.null(fixed_idx)) {
				fixed_idx_int = suppressWarnings(as.integer(fixed_idx))
				fixed_idx_int = fixed_idx_int[is.finite(fixed_idx_int) & fixed_idx_int >= 1L & fixed_idx_int <= nrow(information)]
				free_idx = setdiff(free_idx, fixed_idx_int)
				repeat {
					if (length(free_idx) < 1L) break
					sub = information[free_idx, free_idx, drop = FALSE]
					row_max = apply(abs(sub), 1L, max)
					zero_local = which(row_max <= 1e-8)
					if (length(zero_local) == 0L) break
					free_idx = free_idx[-zero_local]
				}
			}
			if (length(free_idx) < 1L) return(FALSE)
			information_free = information[free_idx, free_idx, drop = FALSE]
			if (is.null(fixed_idx)) {
				reduced = EDI:::.stereotype_boundary_reduced_information(
					information, EDI:::.stereotype_n_alpha(information, length(fit$b)), length(fit$b))
				if (reduced$n_flat > 0L) {
					if (length(fit$b) < 2L) return(FALSE)
					information_free = reduced$information
				}
			}
			information_diagonal = diag(information_free)
			if (any(information_diagonal <= 0)) return(FALSE)
			information_scale = sqrt(information_diagonal)
			information_cor = t(information_free / information_scale) / information_scale
			if (any(!is.finite(information_cor))) return(FALSE)
			is_positive_definite = !is.null(tryCatch(chol(information_cor), error = function(e) NULL))
			reciprocal_condition = tryCatch(rcond(information_cor), error = function(e) NA_real_)
			if (!is_positive_definite || !is.finite(reciprocal_condition) || reciprocal_condition <= sqrt(.Machine$double.eps)) {
				return(FALSE)
			}
		}
	}
	if (require_standard_error) {
		ssq = suppressWarnings(as.numeric(fit$ssq_b_j %||% fit$ssq_b_1)[1L])
		if (!is.finite(ssq) || ssq <= 0) return(FALSE)
	}
	TRUE
}

stereotype_private <- function(n = 40L, seed = 1L) {
	set.seed(seed)
	des <- DesignFixediBCRD$new(n = n, response_type = "ordinal", verbose = FALSE)
	des$add_all_subjects_to_experiment(data.frame(x = rnorm(n)))
	des$assign_w_to_all_subjects()
	des$add_all_subject_responses(sample(1:3, n, replace = TRUE))
	InferenceOrdinalStereotypeLogitRegr$new(des, verbose = FALSE)$.__enclos_env__$private
}

stereotype_kernel_fits <- function() {
	fits <- list()
	for (seed in 1:40) {
		set.seed(seed)
		n <- sample(c(25L, 40L, 80L), 1L)
		K <- sample(3:4, 1L)
		p_x <- sample(0:2, 1L)
		X <- cbind(treatment = rbinom(n, 1, 0.5))
		if (p_x > 0L) X <- cbind(X, matrix(rnorm(n * p_x), n, p_x, dimnames = list(NULL, paste0("x", seq_len(p_x)))))
		eta <- sample(c(0, 0.8, 4), 1L) * X[, 1] + if (p_x > 0L) 0.5 * X[, 2] else 0
		y <- as.integer(cut(eta + rlogis(n), c(-Inf, sort(rnorm(K - 1L)), Inf), labels = FALSE))
		if (length(unique(y)) < 3L) next
		r <- tryCatch(fast_stereotype_logit_cpp(X, y, warm_start_params = NULL, warm_start_fisher_info = NULL,
			estimate_only = TRUE), error = function(e) NULL)
		if (is.null(r)) next
		r <- tryCatch(EDI:::.stereotype_attach_information(r, X, y, length(unique(y)) - 1L, with_se = TRUE),
			error = function(e) r)
		fits[[length(fits) + 1L]] <- r
	}
	fits
}

perturb <- function(fit) {
	out <- list(fit)
	f <- fit; f$converged <- FALSE; out[[length(out) + 1L]] <- f
	f <- fit; f$b[1] <- 12; out[[length(out) + 1L]] <- f
	f <- fit; f$b[1] <- NaN; out[[length(out) + 1L]] <- f
	f <- fit; f$fisher_information <- NULL; out[[length(out) + 1L]] <- f
	f <- fit; f$ssq_b_j <- NULL; f$ssq_b_1 <- 0.4; out[[length(out) + 1L]] <- f
	f <- fit; f$ssq_b_j <- NA_real_; out[[length(out) + 1L]] <- f
	f <- fit; f$hit_iteration_cap <- TRUE; f$gradient_norm <- NaN; out[[length(out) + 1L]] <- f
	if (!is.null(fit$fisher_information)) {
		f <- fit; f$fisher_information[1, 1] <- Inf; out[[length(out) + 1L]] <- f
		f <- fit; f$fisher_information <- fit$fisher_information * 0; out[[length(out) + 1L]] <- f
		info <- fit$fisher_information; info[, 1] <- info[, 2]; info[1, ] <- info[2, ]
		f <- fit; f$fisher_information <- info; out[[length(out) + 1L]] <- f
	}
	out
}

test_that("the stereotype policy gives the former guard's verdict on every fit and flag combination", {
	priv <- stereotype_private()
	fits <- stereotype_kernel_fits()
	expect_gt(length(fits), 20L)
	cases <- unlist(lapply(fits, perturb), recursive = FALSE)
	cases <- c(cases, list(NULL))
	n_compared <- 0L
	n_rejected <- 0L
	for (i in seq_along(cases)) {
		fit <- cases[[i]]
		j_fixed <- if (is.null(fit$params)) 3L else length(fit$params) - length(fit$b) + 1L
		for (se in c(FALSE, TRUE)) for (ct in c(TRUE, FALSE)) for (pd in c(TRUE, FALSE)) for (fx in list(NULL, j_fixed)) {
			old <- legacy_stereotype_fit_is_usable(fit, se, ct, fx, pd)
			new <- priv$stereotype_fit_is_usable(fit, require_standard_error = se, check_treatment = ct,
				fixed_idx = fx, require_information_pd = pd)
			expect_identical(new, old, info = sprintf("case %d se=%s ct=%s pd=%s fixed=%s", i, se, ct, pd, !is.null(fx)))
			n_compared <- n_compared + 1L
			n_rejected <- n_rejected + !old
		}
	}
	# Both verdicts occur, so agreement is not vacuous.
	expect_gt(n_rejected, 0L)
	expect_lt(n_rejected, n_compared)
})

# ---- the classifier's codes, categories and schema --------------------------------------------

kernel_fit <- function(b = c(1.5, 0.2), ssq_b_j = 0.3, ...) {
	modifyList(list(b = b, ssq_b_j = ssq_b_j, converged = TRUE, hit_iteration_cap = FALSE, num_iter = 7L,
		gradient_norm = 1e-9, fisher_information = diag(length(b))), list(...))
}

test_that("edi_classify_fit maps each failure to its fixed code, category and severity", {
	policy <- EDI:::edi_fit_usability_policy(max_abs_treatment_coef = 10)
	check <- function(mod, code, category, ...) {
		cls <- EDI:::edi_classify_fit(mod, 1L, policy, ...)
		expect_identical(cls$reason, code)
		expect_identical(cls$category, category)
		expect_identical(cls$diagnostics$diagnostic_category, category)
		expect_identical(cls$severity, if (is.na(code)) "ok" else "failure")
		expect_true(is.na(code) || code %in% names(EDI:::EDI_SOLVER_DIAGNOSTIC_CODES))
		cls
	}
	ok <- check(kernel_fit(), NA_character_, NA_character_, require_variance = TRUE)
	expect_true(ok$usable)
	expect_equal(ok$variance, 0.3)
	expect_equal(ok$diagnostics$information_condition_number, 1)
	expect_equal(ok$diagnostics$coefficient_abs_max, 1.5)
	expect_identical(ok$diagnostics$iterations, 7L)
	check(NULL, "fit_unavailable", "fit_unavailable")
	check(kernel_fit(converged = FALSE), "not_converged", "not_converged")
	check(kernel_fit(hit_iteration_cap = TRUE), "iteration_cap_reached", "iteration_cap")
	check(kernel_fit(gradient_norm = NaN), "gradient_norm_nonfinite", "not_converged")
	check(kernel_fit(b = c(1, NA)), "coefficients_nonfinite", "nonfinite_estimate")
	check(kernel_fit(b = c(11, 0)), "extreme_treatment_coefficient", "separation")
	check(kernel_fit(fisher_information = NULL), "information_unavailable", "information_unavailable")
	check(kernel_fit(fisher_information = diag(c(1, -1))), "information_not_positive_definite", "near_singular_information")
	# Moderate estimate, huge finite SE: near-singular information, not separation.
	check(kernel_fit(ssq_b_j = 1e12, fisher_information = diag(c(1e-12, 1))), "information_ill_conditioned", "near_singular_information")
	check(kernel_fit(ssq_b_j = NA_real_), NA_character_, NA_character_, require_variance = TRUE) # derived from the information
	nov <- EDI:::edi_classify_fit(kernel_fit(ssq_b_j = NA_real_), 1L,
		EDI:::edi_fit_usability_policy(variance_from_information = FALSE), require_variance = TRUE)
	expect_identical(nov$reason, "treatment_variance_unavailable")
	expect_identical(nov$category, "standard_error_unavailable")
	# A variance-component boundary on a usable fit is a warning, not a failure.
	bnd <- EDI:::edi_classify_fit(kernel_fit(variance_boundary_hit = TRUE), 1L, policy)
	expect_true(bnd$usable)
	expect_identical(bnd$severity, "warning")
	expect_identical(bnd$diagnostics$boundary_type, "variance_component")
})

test_that("edi_assess_fit_usability keeps its list(usable, reason, variance) interface", {
	a <- EDI:::edi_assess_fit_usability(kernel_fit(b = c(11, 0)), 1L, max_abs_treatment_coef = 10)
	expect_false(a$usable)
	expect_identical(a$reason, "extreme_treatment_coefficient")
	expect_true(is.na(a$variance))
	expect_identical(a$classification$category, "separation")
})

test_that("edi_classify_optim_result maps optim convergence codes into the taxonomy", {
	f <- function(p) sum((p - 1)^2)
	ok <- EDI:::edi_classify_optim_result(stats::optim(c(0, 0), f), "Nelder-Mead")
	expect_true(ok$usable)
	expect_identical(ok$diagnostics$optimizer_code, 0L)
	expect_true(ok$diagnostics$converged)
	capped <- EDI:::edi_classify_optim_result(stats::optim(c(0, 0), f, control = list(maxit = 2)), "Nelder-Mead")
	expect_identical(capped$reason, "iteration_cap_reached")
	expect_identical(capped$category, "iteration_cap")
	expect_true(capped$diagnostics$hit_iteration_cap)
	expect_identical(EDI:::edi_classify_optim_result(list(par = 1, value = 0, convergence = 10L))$category, "simplex_degenerate")
	warned <- EDI:::edi_classify_optim_result(list(par = 1, value = 0, convergence = 51L))
	expect_true(warned$usable)
	expect_identical(warned$severity, "warning")
	expect_identical(EDI:::edi_classify_optim_result(list(par = 1, value = 0, convergence = 52L))$reason, "optimizer_error")
	expect_identical(EDI:::edi_classify_optim_result(list(par = NaN, value = 0, convergence = 0L))$reason, "coefficients_nonfinite")
	expect_identical(EDI:::edi_classify_optim_result(NULL)$reason, "fit_unavailable")
})

# ---- the component on its three classes --------------------------------------------------------

kk_ordinal_inf <- function(seed = 21L, n = 60L) {
	set.seed(seed)
	des <- DesignSeqOneByOneKK14$new(n = n, response_type = "ordinal", verbose = FALSE)
	X <- data.frame(x1 = rnorm(n))
	for (i in seq_len(n)) des$add_one_subject_to_experiment_and_assign(X[i, , drop = FALSE])
	w <- des$get_w()
	des$add_all_subject_responses(as.integer(cut(0.5 * w + 0.4 * X$x1 + rlogis(n), c(-Inf, -0.6, 0.6, Inf), labels = FALSE)))
	InferenceOrdinalKKCondAdjCatLogitRegr$new(des, verbose = FALSE)
}

kk_incid_inf <- function(seed = 3L, n = 60L) {
	set.seed(seed)
	des <- DesignSeqOneByOneKK14$new(n = n, response_type = "incidence", verbose = FALSE)
	X <- data.frame(x1 = rnorm(n))
	for (i in seq_len(n)) des$add_one_subject_to_experiment_and_assign(X[i, , drop = FALSE])
	w <- des$get_w()
	des$add_all_subject_responses(rbinom(n, 1, plogis(-0.3 + 0.8 * w + 0.5 * X$x1)))
	InferenceIncidKKCondLogitOneLik$new(des, verbose = FALSE)
}

stereotype_inf <- function(seed = 5L, n = 80L) {
	set.seed(seed)
	des <- DesignFixediBCRD$new(n = n, response_type = "ordinal", verbose = FALSE)
	X <- data.frame(x1 = rnorm(n))
	des$add_all_subjects_to_experiment(X)
	des$assign_w_to_all_subjects()
	w <- des$get_w()
	des$add_all_subject_responses(as.integer(cut(0.8 * w + 0.5 * X$x1 + rlogis(n), c(-Inf, -0.5, 0.7, Inf), labels = FALSE)))
	InferenceOrdinalStereotypeLogitRegr$new(des, verbose = FALSE)
}

schema_fields <- c("converged", "hit_iteration_cap", "iterations", "gradient_norm", "information_min_eigenvalue",
	"information_condition_number", "coefficient_abs_max", "optimizer", "optimizer_code",
	"diagnostic_category", "diagnostic_severity", "boundary_hit")

test_that("get_last_fit_diagnostics is NULL before a fit and describes the reported fit after it", {
	for (make in list(kk_ordinal_inf, kk_incid_inf, stereotype_inf)) {
		inf <- make()
		lbl <- class(inf)[1L]
		expect_true(is.function(inf$get_last_fit_diagnostics), info = lbl)
		expect_null(inf$get_last_fit_diagnostics(), info = lbl)
		est <- inf$compute_estimate()
		expect_true(is.finite(est), info = lbl)
		d <- inf$get_last_fit_diagnostics()
		expect_named(d, "fit", info = lbl)
		expect_true(all(schema_fields %in% names(d$fit)), info = lbl)
		expect_true(isTRUE(d$fit$converged), info = lbl)
		expect_identical(d$fit$diagnostic_severity, "ok", info = lbl)
		expect_true(is.finite(d$fit$information_condition_number), info = lbl)
		expect_equal(d$fit$coefficient_abs_max >= abs(est) - 1e-12, TRUE, info = lbl)
	}
})

test_that("randomization draws do not overwrite the reported fit's diagnostics", {
	inf <- kk_ordinal_inf()
	inf$compute_estimate()
	before <- inf$get_last_fit_diagnostics()
	suppressWarnings(inf$compute_pval(procedure = edi_randomization(r = 25)))
	after <- inf$get_last_fit_diagnostics()
	expect_identical(after, before)
})

test_that("a rejected fit records a failure and names its reason with the family prefix", {
	inf <- kk_ordinal_inf()
	priv <- inf$.__enclos_env__$private
	e <- new.env()
	for (nm in c("m", "n", "y", "w")) assign(nm, priv[[nm]], envir = e)
	e$cached_values <- list()
	e$get_X <- function() priv$get_X()
	e$cache_nonestimable_estimate <- function(reason) e$reason <- reason
	e$active_resampling_operation <- NULL
	e$solver_diagnostics_record <- function(classification, role = "fit") e$recorded <- classification
	e$fit_with_hardened_qr_column_dropping <- function(X_full, required_cols, fit_fun, fit_ok) {
		mod <- list(b = c(1.5, 0.2), ssq_b_j = 1e12, converged = TRUE, hit_iteration_cap = FALSE,
			gradient_norm = 1e-9, fisher_information = diag(c(1e-12, 1)))
		list(fit = mod, keep = seq_len(ncol(X_full)), fit_accepted = isTRUE(fit_ok(mod, X_full, NULL)))
	}
	EDI:::ordinal_cond_clogit_shared_multi(e, EDI:::expand_adjacent_category_data_cpp, function(y_i, n_alpha) {
		t <- integer(0); if (y_i <= n_alpha) t <- c(t, y_i); if (y_i > 1) t <- c(t, y_i - 1L); sort(unique(t))
	})
	expect_identical(e$reason, "ordinal_cond_clogit_information_ill_conditioned")
	expect_identical(e$recorded$diagnostics$diagnostic_category, "near_singular_information")
	expect_identical(e$recorded$diagnostics$diagnostic_severity, "failure")
})

test_that("classes that do not compose SolverDiagnostics have no get_last_fit_diagnostics", {
	set.seed(9)
	des <- DesignFixediBCRD$new(n = 30, response_type = "continuous", verbose = FALSE)
	des$add_all_subjects_to_experiment(data.frame(x = rnorm(30)))
	des$assign_w_to_all_subjects()
	des$add_all_subject_responses(rnorm(30))
	expect_null(InferenceAllSimpleAverageDiff$new(des, verbose = FALSE)$get_last_fit_diagnostics)
})
