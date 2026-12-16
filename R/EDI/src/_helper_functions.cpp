#include "_helper_functions.h"

#ifndef EDI_CORE_ONLY
using namespace Rcpp;


//typedef Eigen::Map<Eigen::MatrixXd> MapMat;
//typedef Eigen::Map<Eigen::VectorXd> MapVec;

// [[Rcpp::export]]
Eigen::MatrixXd eigen_Xt_times_X_cpp( const Eigen::Map<Eigen::MatrixXd>& X) {

	
	return X.transpose() * X;
}

// [[Rcpp::export]]
double eigen_compute_single_entry_on_diagonal_of_inverse_matrix_cpp( const Eigen::Map<Eigen::MatrixXd>& M,
		int j) {

	
    return compute_diagonal_inverse_entry(M, j);
}

// [[Rcpp::export]]
Eigen::MatrixXd eigen_Xt_times_diag_w_times_X_cpp(const Eigen::Map<Eigen::MatrixXd>& X, SEXP w) {
	NumericVector w_r_coerced(w); Eigen::Map<const Eigen::VectorXd> w_vec_coerced(w_r_coerced.begin(), w_r_coerced.size());


	

	
	return weighted_crossprod(X, w_vec_coerced);
}

// [[Rcpp::export]]
Rcpp::List likelihood_ratio_test_from_negloglik_cpp(double unrestricted_neg_loglik,
                                                    double null_neg_loglik,
                                                    int df = 1) {
	return likelihood_ratio_test_from_negloglik(unrestricted_neg_loglik, null_neg_loglik, df);
}

// [[Rcpp::export]]
Rcpp::List score_test_from_score_information_cpp( const Eigen::Map<Eigen::VectorXd>& score,
		const Eigen::Map<Eigen::MatrixXd>& information,
		int tested_idx) {

	

	
	return score_test_from_score_information(score, information, tested_idx);
}

// [[Rcpp::export]]
Rcpp::List gradient_test_from_restricted_score_cpp( const Eigen::Map<Eigen::VectorXd>& score,
		double unrestricted_estimate,
		double null_value,
		int tested_idx) {

	
	return gradient_test_from_restricted_score(score, unrestricted_estimate, null_value, tested_idx);
}

// [[Rcpp::export]]
double mean_cpp( const Eigen::Map<Eigen::VectorXd>& x) {
	if (x.size() == 0) return NA_REAL;
	// Fixed reduction order, independent of where R allocated the vector.
	double total = x[0];
	for (Eigen::Index i = 1; i < x.size(); ++i) total += x[i];
	return total / static_cast<double>(x.size());
}

// [[Rcpp::export]]
double var_cpp( const Eigen::Map<Eigen::VectorXd>& x) {
	if (x.size() <= 1) return NA_REAL;
	const double center = mean_cpp(x);
	double total = 0.0;
	for (Eigen::Index i = 0; i < x.size(); ++i) {
		const double delta = x[i] - center;
		total += delta * delta;
	}
	return total / static_cast<double>(x.size() - 1);
}

// BEGIN edi_classify_fit_core (v1.1.0-TODO-3)
// The numerical core of the fit-usability classifier edi_classify_fit()
// (R/inference_solver_diagnostics.R). The R wrapper only passes the fit and
// the policy through; everything else -- reading the fit's fields, the
// reason-code cascade, the free-block extraction, the correlation scaling, the Cholesky
// PD test, rcond(), the variance from the inverse information and the
// code -> category / severity mapping -- runs here.
// The matrix work calls the same LAPACK routines base R's chol() (dpotrf),
// rcond() (dlange + dgetrf + dgecon) and chol2inv() (dpotri) call, in the same
// order, so verdicts and numbers are bit-for-bit those of the R classifier it
// replaced (kept as .edi_classify_fit_r_reference() in the test helpers).
#include <Rversion.h>
#include <R_ext/Lapack.h>
#include <algorithm>
#include <climits>
#include <cfloat>
#include <cmath>
#include <cstring>
#include <vector>

namespace edi_classify_fit_detail {

// Whether x carries any attribute (ATTRIB() left R's API in 4.5, ANY_ATTRIB() replaced it).
inline bool has_attributes(SEXP x) {
#if defined(R_VERSION) && R_VERSION >= R_Version(4, 5, 0)
	return ANY_ATTRIB(x);
#else
	return ATTRIB(x) != R_NilValue;
#endif
}

// Inputs the core coerces itself: NULL and class-less logical / integer /
// double vectors. Anything else (strings, factors, data frames, ...) makes the
// core return NULL so the R wrapper coerces with base R first.
inline bool plain(SEXP x) {
	if (Rf_isNull(x)) return true;
	const int t = TYPEOF(x);
	return (t == LGLSXP || t == INTSXP || t == REALSXP) && !Rf_isObject(x);
}

// base R's as.integer() of one double.
inline int int_from_real(double v) {
	if (ISNAN(v) || v >= static_cast<double>(INT_MAX) + 1.0 || v <= static_cast<double>(INT_MIN)) return NA_INTEGER;
	return static_cast<int>(v);
}

// as.numeric(x)[i]
inline double real_at(SEXP x, R_xlen_t i) {
	switch (TYPEOF(x)) {
	case LGLSXP: { const int v = LOGICAL(x)[i]; return v == NA_LOGICAL ? NA_REAL : static_cast<double>(v); }
	case INTSXP: { const int v = INTEGER(x)[i]; return v == NA_INTEGER ? NA_REAL : static_cast<double>(v); }
	default: return REAL(x)[i];
	}
}

// as.integer(x)[i]
inline int int_at(SEXP x, R_xlen_t i) {
	switch (TYPEOF(x)) {
	case LGLSXP: return LOGICAL(x)[i];
	case INTSXP: return INTEGER(x)[i];
	default: return int_from_real(REAL(x)[i]);
	}
}

// as.logical(x)[i]
inline int lgl_at(SEXP x, R_xlen_t i) {
	switch (TYPEOF(x)) {
	case LGLSXP: return LOGICAL(x)[i];
	case INTSXP: { const int v = INTEGER(x)[i]; return v == NA_INTEGER ? NA_LOGICAL : (v != 0); }
	default: { const double v = REAL(x)[i]; return ISNAN(v) ? NA_LOGICAL : (v != 0.0); }
	}
}

// .edi_scalar_or_na(x, as.numeric / as.integer / as.logical): the first element, NA when empty.
inline double real1(SEXP x) { return (Rf_isNull(x) || XLENGTH(x) < 1) ? NA_REAL : real_at(x, 0); }
inline int int1(SEXP x) { return (Rf_isNull(x) || XLENGTH(x) < 1) ? NA_INTEGER : int_at(x, 0); }
inline int lgl1(SEXP x) { return (Rf_isNull(x) || XLENGTH(x) < 1) ? NA_LOGICAL : lgl_at(x, 0); }

// identical(x, value) for a length-one character value.
inline bool identical_string(SEXP x, const char* value) {
	return TYPEOF(x) == STRSXP && XLENGTH(x) == 1 && !has_attributes(x) &&
		STRING_ELT(x, 0) != NA_STRING && std::strcmp(CHAR(STRING_ELT(x, 0)), value) == 0;
}

// mod[[name]] on a list: the first exact name match, else NULL.
// `names` stays PROTECTed while Rf_translateCharUTF8 (which may allocate) runs, so rchk can see it is safe.
inline SEXP list_bracket(SEXP x, const char* name) {
	if (TYPEOF(x) != VECSXP) return R_NilValue;
	SEXP names = PROTECT(Rf_getAttrib(x, R_NamesSymbol));
	R_xlen_t hit = -1;
	if (names != R_NilValue) {
		const R_xlen_t n = XLENGTH(x);
		for (R_xlen_t i = 0; i < n; ++i) {
			if (std::strcmp(Rf_translateCharUTF8(STRING_ELT(names, i)), name) == 0) { hit = i; break; }
		}
	}
	UNPROTECT(1);
	return hit < 0 ? R_NilValue : VECTOR_ELT(x, hit);
}

// mod$name on a list: the first exact name match, else the one name that starts with `name`
// (NULL when none or several do), as base R's `$` partial matching.
inline SEXP list_dollar(SEXP x, const char* name) {
	if (TYPEOF(x) != VECSXP) return R_NilValue;
	SEXP names = PROTECT(Rf_getAttrib(x, R_NamesSymbol));
	R_xlen_t exact = -1, partial = -1;
	int n_partial = 0;
	if (names != R_NilValue) {
		const size_t len = std::strlen(name);
		const R_xlen_t n = XLENGTH(x);
		for (R_xlen_t i = 0; i < n; ++i) {
			const char* nm = Rf_translateCharUTF8(STRING_ELT(names, i));
			if (std::strncmp(nm, name, len) == 0) {
				if (nm[len] == '\0') { exact = i; break; }
				if (++n_partial == 1) partial = i;
			}
		}
	}
	UNPROTECT(1);
	if (exact >= 0) return VECTOR_ELT(x, exact);
	return n_partial == 1 ? VECTOR_ELT(x, partial) : R_NilValue;
}

inline SEXP policy_field(SEXP policy, const char* name) {
	SEXP names = Rf_getAttrib(policy, R_NamesSymbol);
	const R_xlen_t n = XLENGTH(policy);
	for (R_xlen_t i = 0; i < n && names != R_NilValue; ++i) {
		if (std::strcmp(CHAR(STRING_ELT(names, i)), name) == 0) return VECTOR_ELT(policy, i);
	}
	Rcpp::stop("edi_classify_fit: the policy has no field '%s'", name);
}

inline bool policy_flag(SEXP policy, const char* name) {
	SEXP v = policy_field(policy, name);
	const int f = lgl1(v);
	if (!plain(v) || f == NA_LOGICAL) Rcpp::stop("edi_classify_fit: policy field '%s' must be TRUE or FALSE", name);
	return f != 0;
}

struct FitDiagnostics {
	bool mod_null = true;
	int converged = NA_LOGICAL;
	int hit_iteration_cap = NA_LOGICAL;
	int iterations = NA_INTEGER;
	double gradient_norm = NA_REAL;
	double min_eigenvalue = NA_REAL;
	int boundary_hit = NA_LOGICAL;
	double coefficient_abs_max = NA_REAL;
};

// The classification list of edi_classify_fit(), built in place.
inline SEXP make_result(SEXP reason, double variance, double reciprocal_condition, const FitDiagnostics& d,
		SEXP optimizer, SEXP codes) {
	PROTECT(reason);
	const bool usable = (reason == NA_STRING);
	const bool boundary = (d.boundary_hit != NA_LOGICAL && d.boundary_hit != 0);
	SEXP category = NA_STRING;
	if (usable) {
		if (boundary) category = Rf_mkChar("variance_boundary");
	} else {
		SEXP code_names = Rf_getAttrib(codes, R_NamesSymbol);
		const char* r = CHAR(reason);
		for (R_xlen_t i = 0; i < XLENGTH(codes) && code_names != R_NilValue; ++i) {
			if (std::strcmp(CHAR(STRING_ELT(code_names, i)), r) == 0) { category = STRING_ELT(codes, i); break; }
		}
	}
	PROTECT(category);
	SEXP severity = PROTECT(Rf_mkChar(!usable ? "failure" : (boundary ? "warning" : "ok")));

	const char* diag_names[] = {"converged", "hit_iteration_cap", "iterations", "gradient_norm",
		"information_min_eigenvalue", "information_condition_number", "coefficient_abs_max", "boundary_hit",
		"boundary_type", "optimizer", "optimizer_code", "diagnostic_category", "diagnostic_severity"};
	SEXP diag = PROTECT(Rf_allocVector(VECSXP, 13));
	SEXP diag_nm = PROTECT(Rf_allocVector(STRSXP, 13));
	for (int i = 0; i < 13; ++i) SET_STRING_ELT(diag_nm, i, Rf_mkChar(diag_names[i]));
	Rf_setAttrib(diag, R_NamesSymbol, diag_nm);
	SET_VECTOR_ELT(diag, 0, Rf_ScalarLogical(d.converged));
	SET_VECTOR_ELT(diag, 1, Rf_ScalarLogical(d.hit_iteration_cap));
	SET_VECTOR_ELT(diag, 2, Rf_ScalarInteger(d.iterations));
	SET_VECTOR_ELT(diag, 3, Rf_ScalarReal(d.gradient_norm));
	SET_VECTOR_ELT(diag, 4, Rf_ScalarReal(d.min_eigenvalue));
	SET_VECTOR_ELT(diag, 5, Rf_ScalarReal(R_FINITE(reciprocal_condition) && reciprocal_condition > 0 ?
		1.0 / reciprocal_condition : NA_REAL));
	SET_VECTOR_ELT(diag, 6, Rf_ScalarReal(d.coefficient_abs_max));
	SET_VECTOR_ELT(diag, 7, Rf_ScalarLogical(d.boundary_hit));
	if (boundary) SET_VECTOR_ELT(diag, 8, Rf_mkString("variance_component"));
	SET_VECTOR_ELT(diag, 9, optimizer);
	SET_VECTOR_ELT(diag, 10, Rf_ScalarInteger(NA_INTEGER));
	SET_VECTOR_ELT(diag, 11, Rf_ScalarString(category));
	SET_VECTOR_ELT(diag, 12, Rf_ScalarString(severity));

	const char* out_names[] = {"usable", "reason", "category", "severity", "variance", "diagnostics"};
	SEXP out = PROTECT(Rf_allocVector(VECSXP, 6));
	SEXP out_nm = PROTECT(Rf_allocVector(STRSXP, 6));
	for (int i = 0; i < 6; ++i) SET_STRING_ELT(out_nm, i, Rf_mkChar(out_names[i]));
	Rf_setAttrib(out, R_NamesSymbol, out_nm);
	SET_VECTOR_ELT(out, 0, Rf_ScalarLogical(usable ? 1 : 0));
	SET_VECTOR_ELT(out, 1, Rf_ScalarString(reason));
	SET_VECTOR_ELT(out, 2, Rf_ScalarString(category));
	SET_VECTOR_ELT(out, 3, Rf_ScalarString(severity));
	SET_VECTOR_ELT(out, 4, Rf_ScalarReal(variance));
	SET_VECTOR_ELT(out, 5, diag);
	UNPROTECT(7);
	return out;
}

// chol(A) succeeds (base R's La_chol: dpotrf on the upper triangle). A is
// overwritten with the factor.
inline bool cholesky_upper(std::vector<double>& A, int n) {
	if (n < 1) return false; // chol() refuses a 0 x 0 matrix
	for (int j = 0; j < n; ++j) for (int i = j + 1; i < n; ++i) A[i + static_cast<size_t>(n) * j] = 0.0;
	int info = 0;
	F77_CALL(dpotrf)("U", &n, A.data(), &n, &info FCONE);
	return info == 0;
}

// rcond(A) (base R's La_dgecon with norm "O"); NA where rcond() would throw.
inline double reciprocal_condition_number(std::vector<double> A, int n) {
	if (n < 1) return R_PosInf; // rcond() of a 0 x 0 matrix
	std::vector<double> work(4 * static_cast<size_t>(n));
	std::vector<int> iwork(n), ipiv(n);
	const double anorm = F77_CALL(dlange)("O", &n, &n, A.data(), &n, work.data() FCONE);
	int info = 0;
	F77_CALL(dgetrf)(&n, &n, A.data(), &n, ipiv.data(), &info);
	if (info < 0) return NA_REAL;
	if (info > 0) return 0.0;
	double rc = NA_REAL;
	F77_CALL(dgecon)("O", &n, A.data(), &n, &anorm, &rc, work.data(), iwork.data(), &info FCONE);
	return info == 0 ? rc : NA_REAL;
}

// chol2inv(R)[k, k] (base R's La_chol2inv: dpotri on the factor); NA where it would throw.
inline double inverse_diagonal_from_cholesky(std::vector<double> R, int n, int k) {
	int info = 0;
	F77_CALL(dpotri)("U", &n, R.data(), &n, &info FCONE);
	return info == 0 ? R[k + static_cast<size_t>(n) * k] : NA_REAL;
}

} // namespace edi_classify_fit_detail

// [[Rcpp::export(rng = false)]]
SEXP edi_classify_fit_core_cpp(SEXP mod, SEXP fields, SEXP j_treat, SEXP policy, bool require_variance,
		bool check_treatment, SEXP fixed_idx, bool require_information_pd, SEXP optimizer, SEXP codes) {
	using namespace edi_classify_fit_detail;
	// The fit's fields: read from mod itself (`$` for the scalars and b, `[[` over the policy's
	// information_fields / variance_fields), or, when the R wrapper had to coerce them first, from
	// `fields`, a list holding exactly those values under fixed names.
	SEXP b, converged, hit_iteration_cap, gradient_norm, iterations, min_eigenvalue, boundary_hit;
	SEXP information = R_NilValue, variance = R_NilValue;
	if (Rf_isNull(fields)) {
		if (!Rf_isNull(mod) && (TYPEOF(mod) != VECSXP || Rf_isObject(mod))) return R_NilValue;
		b = list_dollar(mod, "b");
		converged = list_dollar(mod, "converged");
		hit_iteration_cap = list_dollar(mod, "hit_iteration_cap");
		gradient_norm = list_dollar(mod, "gradient_norm");
		iterations = list_dollar(mod, "num_iter");
		if (Rf_isNull(iterations)) iterations = list_dollar(mod, "iterations");
		min_eigenvalue = list_dollar(mod, "min_eigenvalue_information");
		boundary_hit = list_dollar(mod, "variance_boundary_hit");
		SEXP info_fields = policy_field(policy, "information_fields");
		for (R_xlen_t k = 0; k < XLENGTH(info_fields) && Rf_isNull(information); ++k) {
			information = list_bracket(mod, CHAR(STRING_ELT(info_fields, k)));
		}
		SEXP var_fields = policy_field(policy, "variance_fields");
		for (R_xlen_t k = 0; k < XLENGTH(var_fields) && Rf_isNull(variance); ++k) {
			variance = list_bracket(mod, CHAR(STRING_ELT(var_fields, k)));
		}
	} else {
		b = list_bracket(fields, "b");
		converged = list_bracket(fields, "converged");
		hit_iteration_cap = list_bracket(fields, "hit_iteration_cap");
		gradient_norm = list_bracket(fields, "gradient_norm");
		iterations = list_bracket(fields, "iterations");
		min_eigenvalue = list_bracket(fields, "min_eigenvalue");
		boundary_hit = list_bracket(fields, "boundary_hit");
		information = list_bracket(fields, "information");
		variance = list_bracket(fields, "variance");
	}
	if (!(plain(b) && plain(converged) && plain(hit_iteration_cap) && plain(gradient_norm) && plain(iterations) &&
			plain(min_eigenvalue) && plain(boundary_hit) && plain(information) && plain(variance) && plain(j_treat) &&
			plain(fixed_idx))) {
		return R_NilValue; // the R wrapper coerces with base R and calls again
	}

	FitDiagnostics d;
	double reciprocal_condition = NA_REAL;
	auto result = [&](SEXP reason, double var) {
		return make_result(reason, var, reciprocal_condition, d, optimizer, codes);
	};
	auto code = [](const char* s) { return Rf_mkChar(s); };

	if (Rf_isNull(mod)) return result(code("fit_unavailable"), NA_REAL);
	d.mod_null = false;
	d.converged = lgl1(converged);
	d.hit_iteration_cap = lgl1(hit_iteration_cap);
	d.iterations = int1(iterations);
	d.gradient_norm = real1(gradient_norm);
	d.min_eigenvalue = real1(min_eigenvalue);
	d.boundary_hit = lgl1(boundary_hit);

	const R_xlen_t n_b = Rf_isNull(b) ? 0 : XLENGTH(b);
	std::vector<double> bv(n_b);
	bool all_b_finite = true;
	for (R_xlen_t i = 0; i < n_b; ++i) {
		bv[i] = real_at(b, i);
		if (R_FINITE(bv[i])) {
			const double a = std::fabs(bv[i]);
			if (ISNAN(d.coefficient_abs_max) || a > d.coefficient_abs_max) d.coefficient_abs_max = a;
		} else {
			all_b_finite = false;
		}
	}

	const int j = int1(j_treat);
	const bool j_valid = j != NA_INTEGER && j >= 1 && j <= n_b;
	// DECISION-v1.1.0-TODO-325c (a): divergence is checked before convergence. Under (quasi-)separation the
	// treatment coefficient runs off and the information goes numerically singular, so the decrement stopping
	// rule (DECISION-v1.1.0-TODO-325) reports the fit not converged; a finite treatment coefficient beyond the
	// policy's ceiling is still named separation, converged or not. Treatment coefficient only: divergence in a
	// nuisance block is left to the checks below.
	if (check_treatment && j_valid && R_FINITE(bv[j - 1]) &&
			std::fabs(bv[j - 1]) > real1(policy_field(policy, "max_abs_treatment_coef"))) {
		return result(code("extreme_treatment_coefficient"), NA_REAL);
	}

	// isTRUE(mod$converged)
	const bool converged_true = TYPEOF(converged) == LGLSXP && XLENGTH(converged) == 1 &&
		LOGICAL(converged)[0] != NA_LOGICAL && LOGICAL(converged)[0] != 0;
	if (!converged_true) return result(code("not_converged"), NA_REAL);
	// identical(mod$hit_iteration_cap, FALSE)
	const bool cap_clear = TYPEOF(hit_iteration_cap) == LGLSXP && XLENGTH(hit_iteration_cap) == 1 &&
		!has_attributes(hit_iteration_cap) && LOGICAL(hit_iteration_cap)[0] == 0;
	if (policy_flag(policy, "require_iteration_cap_clear") && !cap_clear) return result(code("iteration_cap_reached"), NA_REAL);
	if (policy_flag(policy, "require_finite_gradient") && !R_FINITE(real1(gradient_norm))) {
		return result(code("gradient_norm_nonfinite"), NA_REAL);
	}

	if (policy_flag(policy, "check_all_coefficients") && (!j_valid || !all_b_finite)) {
		return result(code("coefficients_nonfinite"), NA_REAL);
	}
	if (check_treatment) {
		const double beta = j_valid ? bv[j - 1] : NA_REAL;
		if (!R_FINITE(beta)) return result(code("coefficients_nonfinite"), NA_REAL);
		const double cap = real1(policy_field(policy, "max_abs_treatment_coef"));
		if (std::fabs(beta) > cap) return result(code("extreme_treatment_coefficient"), NA_REAL);
	}

	std::vector<double> chol_free; // set only for raw conditioning with b-indexed coordinates
	std::vector<int> free_idx;     // 1-based
	int n_free = 0;
	if (Rf_isNull(information)) {
		if (policy_flag(policy, "information_required")) return result(code("information_unavailable"), NA_REAL);
	} else {
		// as.matrix(): a matrix keeps its dims, anything else becomes one column.
		R_xlen_t nr = XLENGTH(information), nc = 1;
		SEXP dims = Rf_getAttrib(information, R_DimSymbol);
		if (!Rf_isNull(dims) && XLENGTH(dims) == 2) {
			nr = INTEGER(dims)[0];
			nc = INTEGER(dims)[1];
		}
		bool info_ok = nr >= 1 && nr == nc &&
			!(policy_flag(policy, "check_information_dimension") && nr != n_b);
		const int n = static_cast<int>(nr);
		std::vector<double> I;
		if (info_ok) {
			I.resize(static_cast<size_t>(n) * n);
			for (size_t k = 0; k < I.size(); ++k) {
				I[k] = real_at(information, k);
				if (!R_FINITE(I[k])) { info_ok = false; break; }
			}
		}
		if (!info_ok) return result(code("information_unavailable"), NA_REAL);
		// (information + t(information)) / 2
		std::vector<double> S(I.size());
		for (int c = 0; c < n; ++c) for (int r = 0; r < n; ++r) {
			S[r + static_cast<size_t>(n) * c] = (I[r + static_cast<size_t>(n) * c] + I[c + static_cast<size_t>(n) * r]) / 2;
		}

		if (require_information_pd) {
			// Parameters held fixed in the fit are unidentified in its information, and dropping them
			// can leave others unidentified (an all-zero row): cascade the exclusion until none is left.
			free_idx.resize(n);
			for (int i = 0; i < n; ++i) free_idx[i] = i + 1;
			const bool fixed_given = !Rf_isNull(fixed_idx);
			if (fixed_given) {
				std::vector<char> is_fixed(n, 0);
				for (R_xlen_t k = 0; k < XLENGTH(fixed_idx); ++k) {
					const int f = int_at(fixed_idx, k);
					if (f != NA_INTEGER && f >= 1 && f <= n) is_fixed[f - 1] = 1;
				}
				std::vector<int> kept;
				for (int i : free_idx) if (!is_fixed[i - 1]) kept.push_back(i);
				free_idx.swap(kept);
				while (!free_idx.empty()) {
					std::vector<int> kept_rows;
					for (int r : free_idx) {
						double row_max = 0.0;
						for (int c : free_idx) row_max = std::max(row_max, std::fabs(S[(r - 1) + static_cast<size_t>(n) * (c - 1)]));
						if (row_max > 1e-8) kept_rows.push_back(r);
					}
					if (kept_rows.size() == free_idx.size()) break;
					free_idx.swap(kept_rows);
				}
			}
			if (free_idx.empty()) return result(code("information_unavailable"), NA_REAL);
			n_free = static_cast<int>(free_idx.size());
			std::vector<double> F(static_cast<size_t>(n_free) * n_free);
			for (int c = 0; c < n_free; ++c) for (int r = 0; r < n_free; ++r) {
				F[r + static_cast<size_t>(n_free) * c] = S[(free_idx[r] - 1) + static_cast<size_t>(n) * (free_idx[c] - 1)];
			}

			SEXP reduce = policy_field(policy, "reduce_information");
			bool square = true;
			if (!fixed_given && Rf_isFunction(reduce)) {
				// Plain PROTECTs instead of Rcpp temporaries: rchk flagged objects whose Rcpp destructors
				// ran while a value read from them was still live. An R error in reduce() throws through
				// Rcpp_fast_eval, and the exported wrapper's error handling resets the protect stack.
				SEXP F_r = PROTECT(Rf_allocMatrix(REALSXP, n_free, n_free));
				std::copy(F.begin(), F.end(), REAL(F_r));
				SEXP call = PROTECT(Rf_lang3(reduce, F_r, mod));
				SEXP reduced = PROTECT(Rcpp::Rcpp_fast_eval(call, R_GlobalEnv));
				if (TYPEOF(reduced) == STRSXP) {
					SEXP out = PROTECT(result(XLENGTH(reduced) > 0 ? STRING_ELT(reduced, 0) : NA_STRING, NA_REAL));
					UNPROTECT(4);
					return out;
				}
				SEXP rdims = Rf_getAttrib(reduced, R_DimSymbol);
				if (Rf_isNull(rdims) || XLENGTH(rdims) != 2 || !(TYPEOF(reduced) == REALSXP ||
						TYPEOF(reduced) == INTSXP || TYPEOF(reduced) == LGLSXP)) {
					UNPROTECT(3);
					Rcpp::stop("edi_classify_fit: reduce_information must return a numeric matrix or a reason code");
				}
				const int rr = INTEGER(rdims)[0], rc = INTEGER(rdims)[1];
				square = (rr == rc);
				n_free = rr;
				F.assign(static_cast<size_t>(rr) * rc, 0.0);
				for (size_t k = 0; k < F.size(); ++k) F[k] = real_at(reduced, k);
				UNPROTECT(3);
				free_idx.clear(); // reduced coordinates no longer map to b
			}
			// chol() of a non-square matrix throws: not positive definite.
			if (!square) return result(code("information_not_positive_definite"), NA_REAL);

			SEXP conditioning = policy_field(policy, "conditioning");
			const bool correlation = identical_string(conditioning, "correlation");
			std::vector<double> C;
			if (correlation) {
				// Conditioning measures dependence between directions, not their units:
				// t(F / s) / s, i.e. C[r, c] = (F[c, r] / s[c]) / s[r].
				std::vector<double> s(n_free);
				for (int i = 0; i < n_free; ++i) {
					const double di = F[i + static_cast<size_t>(n_free) * i];
					if (di <= 0) return result(code("information_not_positive_definite"), NA_REAL);
					s[i] = std::sqrt(di);
				}
				C.resize(F.size());
				for (int c = 0; c < n_free; ++c) for (int r = 0; r < n_free; ++r) {
					const double v = (F[c + static_cast<size_t>(n_free) * r] / s[c]) / s[r];
					if (!R_FINITE(v)) return result(code("information_not_positive_definite"), NA_REAL);
					C[r + static_cast<size_t>(n_free) * c] = v;
				}
			} else {
				C = F;
			}
			std::vector<double> chol_check = C;
			if (!cholesky_upper(chol_check, n_free)) return result(code("information_not_positive_definite"), NA_REAL);
			reciprocal_condition = reciprocal_condition_number(C, n_free);
			if (!R_FINITE(reciprocal_condition) || reciprocal_condition <= std::sqrt(DBL_EPSILON)) {
				return result(code("information_ill_conditioned"), NA_REAL);
			}
			if (identical_string(conditioning, "raw")) chol_free.swap(chol_check);
		}
	}

	double var = NA_REAL;
	if (!Rf_isNull(variance)) var = real1(variance);
	if (policy_flag(policy, "variance_from_information") && (!R_FINITE(var) || var <= 0) && !chol_free.empty() &&
			j != NA_INTEGER) {
		for (int k = 0; k < static_cast<int>(free_idx.size()); ++k) {
			if (free_idx[k] == j) { var = inverse_diagonal_from_cholesky(chol_free, n_free, k); break; }
		}
	}
	if (require_variance && (!R_FINITE(var) || var <= 0)) return result(code("treatment_variance_unavailable"), var);
	return result(NA_STRING, var);
}
// END edi_classify_fit_core (v1.1.0-TODO-3)
#endif // EDI_CORE_ONLY
