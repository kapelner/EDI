// Native core of edi_robust_likelihood_adjustment() (R/inference_ext_likelihood_test_memoization.R):
// the robust (sandwich) recalibration of a likelihood test of coefficient j from the score U,
// the information A and the n x k per-subject score contributions S, all at the
// null-restricted fit (v1.1.0-TODO-174). The R wrapper only validates its inputs and calls
// this; DECISION-v1.1.0-TODO-325f moved the numerical work here.
//
// The solve mirrors base R's solve(A) step for step (La_solve: LAPACK dgesv on a copy of A
// against the identity, refusing an exactly singular U factor; then dlange("1") of A and
// dgecon("1") on the LU factor, refusing a reciprocal condition number below
// .Machine$double.eps, solve()'s default tol), so a matrix solve() accepts gives the same
// inverse and a matrix it refuses is refused here too. S a is BLAS dgemv, as R's S %*% a, and
// the sums accumulate in long double, as R's sum(), so near-singular inputs (where V cancels)
// also agree with the R version it replaced.
#include <Rcpp.h>
#include <R_ext/Lapack.h>
#include <R_ext/BLAS.h>
#include <cfloat>
#include <cmath>
#include <vector>

namespace edi_robust_lik_adj_detail {

// base R's solve(A) of a k x k column-major matrix: false where solve() would throw (or the
// inverse is not finite).
inline bool solve_like_base_r(const std::vector<double>& A, int k, std::vector<double>& inv) {
	if (k < 1) return false;
	std::vector<double> lu(A);
	inv.assign(static_cast<size_t>(k) * k, 0.0);
	for (int i = 0; i < k; ++i) inv[i + static_cast<size_t>(k) * i] = 1.0;
	std::vector<int> ipiv(k);
	int info = 0;
	F77_CALL(dgesv)(&k, &k, lu.data(), &k, ipiv.data(), inv.data(), &k, &info);
	if (info != 0) return false; // info > 0: "system is exactly singular"
	std::vector<double> work(4 * static_cast<size_t>(k));
	const double anorm = F77_CALL(dlange)("1", &k, &k, A.data(), &k, work.data() FCONE);
	double rcond = 0.0;
	F77_CALL(dgecon)("1", &k, lu.data(), &k, &anorm, &rcond, work.data(), ipiv.data(), &info FCONE);
	if (info != 0 || !(rcond >= DBL_EPSILON)) return false; // "system is computationally singular"
	for (double v : inv) if (!std::isfinite(v)) return false;
	return true;
}

struct Adjustment {
	bool ok = false;
	double score_statistic = NA_REAL;
	double variance_ratio = NA_REAL;
	double signed_score = NA_REAL;
};

// U (k), A (k x k), S (n x k), all column-major; j0 zero-based. solved is set false only when
// the solve itself failed (the case the singular-information fallback handles).
inline Adjustment adjust(const std::vector<double>& U, const std::vector<double>& A, const std::vector<double>& S,
		int n, int k, int j0, double meat_scale, bool& solved) {
	Adjustment out;
	std::vector<double> sym(static_cast<size_t>(k) * k), inv;
	for (int c = 0; c < k; ++c) for (int r = 0; r < k; ++r)
		sym[r + static_cast<size_t>(k) * c] = (A[r + static_cast<size_t>(k) * c] + A[c + static_cast<size_t>(k) * r]) / 2;
	solved = solve_like_base_r(sym, k, inv);
	if (!solved) return out;
	// a = row j of A^{-1}
	std::vector<double> a(k);
	for (int l = 0; l < k; ++l) a[l] = inv[j0 + static_cast<size_t>(k) * l];
	const double model_var = inv[j0 + static_cast<size_t>(k) * j0];
	// V = meat_scale * a' S' S a = meat_scale * sum((S a)^2)
	std::vector<double> Sa(n > 0 ? n : 1, 0.0);
	long double ss = 0.0L;
	if (n > 0) {
		const double one = 1.0, zero = 0.0;
		const int inc = 1;
		F77_CALL(dgemv)("N", &n, &k, &one, S.data(), &n, a.data(), &inc, &zero, Sa.data(), &inc FCONE);
		for (int i = 0; i < n; ++i) { const double sq = Sa[i] * Sa[i]; ss += sq; }
	}
	const double robust_var = meat_scale * static_cast<double>(ss);
	if (!std::isfinite(model_var) || model_var <= 0 || !std::isfinite(robust_var) || robust_var <= DBL_EPSILON * model_var) return out;
	long double aU = 0.0L;
	for (int l = 0; l < k; ++l) { const double p = a[l] * U[l]; aU += p; }
	const double aUd = static_cast<double>(aU);
	out.ok = true;
	out.score_statistic = aUd * aUd / robust_var;
	out.variance_ratio = model_var / robust_var;
	out.signed_score = aUd / std::sqrt(robust_var);
	return out;
}

} // namespace edi_robust_lik_adj_detail

//' Robust (sandwich) likelihood-test adjustment, native core
//'
//' Called only by \code{edi_robust_likelihood_adjustment()}, which validates the inputs.
//' \code{NULL} when the information is singular (after the decoupled-parameter retry), the
//' dimensions disagree or the robust variance is not positive; else
//' \code{list(score_statistic, variance_ratio, signed_score)}.
//' @keywords internal
//' @noRd
// [[Rcpp::export(rng = false)]]
SEXP edi_robust_likelihood_adjustment_cpp(const Rcpp::NumericVector& score, const Rcpp::NumericMatrix& information,
		const Rcpp::NumericMatrix& contributions, int j, double meat_scale) {
	using namespace edi_robust_lik_adj_detail;
	const int k = information.nrow();
	const int n = contributions.nrow();
	if (k < 1 || information.ncol() != k || contributions.ncol() != k || score.size() != k || j < 1 || j > k) return R_NilValue;
	if (!std::isfinite(meat_scale) || meat_scale <= 0) return R_NilValue;
	std::vector<double> U(score.begin(), score.end());
	std::vector<double> A(information.begin(), information.end());
	std::vector<double> S(contributions.begin(), contributions.end());
	for (double v : U) if (!std::isfinite(v)) return R_NilValue;
	for (double v : A) if (!std::isfinite(v)) return R_NilValue;
	for (double v : S) if (!std::isfinite(v)) return R_NilValue;
	int j0 = j - 1;
	bool solved = true;
	Adjustment res = adjust(U, A, S, n, k, j0, meat_scale, solved);
	if (!solved) {
		// A nuisance parameter that has run off towards +-Inf (e.g. the zero-part coefficient of
		// an arm with no zeros, a separated zero part) has numerically nil information and nil
		// score contributions. A is PSD, so its row and column are nil too (|A_kl| <=
		// sqrt(A_kk A_ll)): the parameter decouples, and the limit of a and V as it diverges is
		// the same computation without it. Since DECISION-v1.1.0-TODO-325 the shared optimizer
		// walks such a coefficient far enough out (about -30 instead of -22 on the ZIP unified-API
		// fixture) that solve() refuses A; drop exactly those parameters and retry once
		// (DECISION-v1.1.0-TODO-325f). Only on that failure, so a nonsingular A is never changed.
		// One retry is the whole fixed point: the largest diagonal and the largest column sum of
		// squares survive the drop, so the reduced problem has no parameter left to drop.
		std::vector<double> d(k), s2(k);
		double max_d = 0.0, max_s2 = 0.0;
		for (int l = 0; l < k; ++l) {
			d[l] = std::fabs(A[l + static_cast<size_t>(k) * l]);
			long double acc = 0.0L;
			for (int i = 0; i < n; ++i) { const double v = S[i + static_cast<size_t>(n) * l]; const double sq = v * v; acc += sq; }
			s2[l] = static_cast<double>(acc);
			if (d[l] > max_d) max_d = d[l];
			if (s2[l] > max_s2) max_s2 = s2[l];
		}
		std::vector<int> keep;
		for (int l = 0; l < k; ++l) {
			const bool nil = l != j0 && d[l] <= 1e-10 * max_d && s2[l] <= 1e-10 * max_s2;
			if (!nil) keep.push_back(l);
		}
		const int kr = static_cast<int>(keep.size());
		if (kr == k || kr == 1) return R_NilValue; // nothing to drop, or only j would remain
		std::vector<double> Ur(kr), Ar(static_cast<size_t>(kr) * kr), Sr(static_cast<size_t>(n) * kr);
		int jr = -1;
		for (int c = 0; c < kr; ++c) {
			const int lc = keep[c];
			if (lc == j0) jr = c;
			Ur[c] = U[lc];
			for (int r = 0; r < kr; ++r) Ar[r + static_cast<size_t>(kr) * c] = A[keep[r] + static_cast<size_t>(k) * lc];
			for (int i = 0; i < n; ++i) Sr[i + static_cast<size_t>(n) * c] = S[i + static_cast<size_t>(n) * lc];
		}
		res = adjust(Ur, Ar, Sr, n, kr, jr, meat_scale, solved);
	}
	if (!res.ok) return R_NilValue;
	return Rcpp::List::create(
		Rcpp::Named("score_statistic") = res.score_statistic,
		Rcpp::Named("variance_ratio") = res.variance_ratio,
		Rcpp::Named("signed_score") = res.signed_score
	);
}
