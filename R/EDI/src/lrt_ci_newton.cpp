// First, so its NDEBUG define precedes every Eigen include; provides edi_brent_root() (v1.1.0-TODO-17w).
#include "_helper_functions_core.h"
#include <RcppEigen.h>
#include <cmath>
#include <algorithm>
#include "fast_gamma_functions.h"
#include "edi_distributions.h"

// [[Rcpp::depends(RcppEigen)]]

using namespace Rcpp;

// TODO-172: largest |p - alpha| accepted for a non-converged bound (see lrt_ci_nr_cpp).
static const double LRT_CI_TOL_P_ACCEPT = 1e-4;
// DECISION-v1.1.0-TODO-311h (owner addendum 2026-12-13): a collapsed bracket is a bound only if it sits on a
// crossing of alpha, |p - alpha| <= the crossing tolerance `p_cross_tol` (at the returned bound in
// pval_invert_ci_cpp(); for the iterate nearest alpha in lrt_ci_nr_cpp()). Both kernels take it from the R caller
// (EDI_CI_INVERSION_CROSSING_TOL in inference_ext_ci_inversion.R: tight for deterministic p-values, a band for
// Monte Carlo ones).

// Internal result of evaluating p and dp/d(delta) at a single point.
struct LrtEval {
	double p;
	double dp;
	bool valid;
	LrtEval() : p(R_NaReal), dp(R_NaReal), valid(false) {}
};

// Evaluate the LRT p-value and its derivative at delta via R callbacks.
// Envelope theorem: dp/d(delta) = 2 * f_chi2(T) * score[j-1]
static LrtEval eval_lrt(
	Function& fit_null_fn,
	Function& neg_loglik_fn,
	Function& score_fn,
	double delta,
	double full_negloglik,
	int j   // 1-indexed treatment position in score vector
) {
	LrtEval res;

	SEXP null_fit_sexp;
	try {
		null_fit_sexp = fit_null_fn(delta);
	} catch (...) {
		return res;
	}
	if (Rf_isNull(null_fit_sexp)) return res;
	RObject null_fit(null_fit_sexp);

	double null_nll;
	try {
		RObject nll_sexp = neg_loglik_fn(null_fit);
		if (Rf_isNull(nll_sexp)) return res;
		null_nll = as<double>(nll_sexp);
	} catch (...) {
		return res;
	}
	if (!R_finite(null_nll)) return res;

	double T_stat = std::max(2.0 * (null_nll - full_negloglik), 0.0);
	res.p = fast_pchisq_upper(T_stat, 1.0);   // upper tail, df = 1
	res.valid = true;

	// Derivative via envelope theorem (optional — missing dp just forces bisection)
	try {
		RObject sc_sexp = score_fn(null_fit);
		if (!Rf_isNull(sc_sexp)) {
			NumericVector sc(sc_sexp);
			if (j >= 1 && j <= (int)sc.size()) {
				double score_j = sc[j - 1];
				if (T_stat > 0.0 && R_finite(score_j)) {
					res.dp = 2.0 * edi_dchisq_df1(T_stat) * score_j;
				}
			}
		}
	} catch (...) {
		// dp stays NA; loop falls back to pure bisection step
	}

	return res;
}

//' LRT confidence interval by Newton-Raphson + bisection (Rcpp implementation)
//'
//' Implements the bracket search + NR+bisection loop entirely in C++, calling
//' back into R only for \code{fit_null_fn}, \code{neg_loglik_fn}, and
//' \code{score_fn}. The derivative \eqn{dp/d\delta = 2 f_{\chi^2}(T) \cdot
//' \mathrm{score}[j]} follows from the envelope theorem.
//'
//' @param fit_null_fn   R function \code{delta -> list} (constrained null fit)
//' @param neg_loglik_fn R function \code{fit -> double} (negative log-likelihood)
//' @param score_fn      R function \code{fit -> numeric} (score vector)
//' @param est           Point estimate of the treatment effect
//' @param full_negloglik Negative log-likelihood of the unrestricted model
//' @param alpha         Significance level (e.g. 0.05)
//' @param step          Initial step size for exponential bracket search
//' @param lower_seed    Initial lower-bound candidate, typically the Wald lower CI
//' @param upper_seed    Initial upper-bound candidate, typically the Wald upper CI
//' @param j             1-indexed position of the treatment coefficient in the
//'   score vector
//' @param p_cross_tol   Largest \eqn{|p - \alpha|} accepted for a bound whose bracket
//'   collapsed without meeting \code{tol_p}
//' @param max_bracket   Maximum exponential bracket search iterations (default 60)
//' @param max_nr_iter   Maximum NR+bisection iterations per bound (default 25)
//' @param tol_p         P-value convergence tolerance (default 1e-7)
//' @param tol_bracket   Bracket-width convergence tolerance (default 1e-8)
//'
//' @details When the loop ends without meeting \code{tol_p} or \code{tol_bracket}, the
//' iterate whose p-value is closest to \code{alpha} is returned if it is within
//' \code{1e-4} of it; otherwise that bound is \code{NA}.
//'
//' @return Unnamed numeric vector of length 2: \code{[lower_bound, upper_bound]}
//' @keywords internal
//'
// [[Rcpp::export]]
NumericVector lrt_ci_nr_cpp(
	Function fit_null_fn,
	Function neg_loglik_fn,
	Function score_fn,
	double est,
	double full_negloglik,
	double alpha,
	double step,
	double lower_seed,
	double upper_seed,
	int j,
	double p_cross_tol,
	int max_bracket = 60,
	int max_nr_iter = 25,
	double tol_p     = 1e-7,
	double tol_bracket = 1e-8
) {
	NumericVector ci(2, R_NaReal);

	for (int dir_idx = 0; dir_idx < 2; ++dir_idx) {
		double direction = (dir_idx == 0) ? -1.0 : 1.0;
		double seed = (dir_idx == 0) ? lower_seed : upper_seed;

		// Phase 1: begin at the Wald-seeded candidate, then expand outward if needed.
		double delta_outer = R_NaReal;
		LrtEval ev_outer;
		if (R_finite(seed) && ((direction < 0.0 && seed < est) || (direction > 0.0 && seed > est))) {
			LrtEval ev_seed = eval_lrt(fit_null_fn, neg_loglik_fn, score_fn, seed, full_negloglik, j);
			if (ev_seed.valid && R_finite(ev_seed.p) && ev_seed.p <= alpha) {
				delta_outer = seed;
				ev_outer = ev_seed;
			}
		}
		if (!R_finite(delta_outer)) {
			for (int i = 0; i < max_bracket; ++i) {
				double d = est + direction * step * std::pow(2.0, (double)i);
				LrtEval ev = eval_lrt(fit_null_fn, neg_loglik_fn, score_fn, d, full_negloglik, j);
				if (ev.valid && R_finite(ev.p) && ev.p <= alpha) {
					delta_outer = d;
					ev_outer = ev;
					break;
				}
			}
		}
		if (!R_finite(delta_outer)) continue;

		// Phase 2: NR + bisection
		// Invariant: p(a) > alpha, p(b) <= alpha
		double a = est;
		double b = delta_outer;
		double delta = b;
		LrtEval ev = ev_outer;

		bool converged_p = false;
		bool bracket_collapsed = false;
		// TODO-172: the iterate whose p is closest to alpha. tol_p (1e-7) is
		// tighter than the null fits' own precision (p jitters ~1e-6 near the
		// root), so the loop often reaches max_nr_iter while already sitting on
		// the root. Newton steps that approach from one side only move that side
		// of the bracket, leaving the other end at `est`, so the old fallback
		// (a + b) / 2 could return a point halfway between the estimate and the
		// true bound (e.g. upper 1.10 where p = 0.0037; true root 0.83).
		double best_delta = delta;
		double best_gap = (ev.valid && R_finite(ev.p)) ? std::abs(ev.p - alpha) : R_PosInf;
		for (int k = 0; k < max_nr_iter; ++k) {
			if (ev.valid && std::abs(ev.p - alpha) < tol_p) {
				converged_p = true;
				break;
			}
			double lo = std::min(a, b);
			double hi = std::max(a, b);
			if (hi - lo < tol_bracket) {
				bracket_collapsed = true;
				break;
			}

			// Newton step; fall back to bisection if dp is zero/NA or step exits bracket
			double delta_nr = R_NaReal;
			if (ev.valid && R_finite(ev.dp) && std::abs(ev.dp) > 1e-15) {
				delta_nr = delta - (ev.p - alpha) / ev.dp;
			}

			double delta_new;
			if (R_finite(delta_nr) && delta_nr > lo && delta_nr < hi) {
				delta_new = delta_nr;
			} else {
				delta_new = (lo + hi) / 2.0;
			}

			LrtEval ev_new = eval_lrt(fit_null_fn, neg_loglik_fn, score_fn, delta_new, full_negloglik, j);
			if (!ev_new.valid || !R_finite(ev_new.p)) {
				// An isolated failed null fit does not invalidate either end of
				// the bracket. Try nearby interior points before giving up.
				const double midpoint = lo + (hi - lo) / 2.0;
				const double alternatives[] = {midpoint, lo + (midpoint - lo) / 2.0, midpoint + (hi - midpoint) / 2.0};
				for (double candidate : alternatives) {
					if (candidate == delta_new) continue;
					LrtEval candidate_eval = eval_lrt(fit_null_fn, neg_loglik_fn, score_fn, candidate, full_negloglik, j);
					if (!candidate_eval.valid || !R_finite(candidate_eval.p)) continue;
					delta_new = candidate;
					ev_new = candidate_eval;
					break;
				}
				if (!ev_new.valid || !R_finite(ev_new.p)) break;
			}

			if (ev_new.p > alpha) a = delta_new; else b = delta_new;
			delta = delta_new;
			ev = ev_new;
			double gap = std::abs(ev_new.p - alpha);
			if (gap < best_gap) {
				best_gap = gap;
				best_delta = delta_new;
			}
		}
		// The loop can also exit at max_nr_iter right after an iterate that meets tol_p.
		if (!converged_p && ev.valid && std::abs(ev.p - alpha) < tol_p) converged_p = true;

		if (converged_p) {
			ci[dir_idx] = delta;
		} else if (bracket_collapsed && best_gap <= p_cross_tol) {
			// DECISION-v1.1.0-TODO-311h: only a bracket that collapsed onto a crossing of alpha, not onto a jump in p.
			ci[dir_idx] = (a + b) / 2.0;
		} else if (best_gap <= LRT_CI_TOL_P_ACCEPT) {
			ci[dir_idx] = best_delta;
		} else {
			// Not converged and no iterate near the root: report NA so the caller's
			// finalize_inverted_ci() falls back (with a warning) instead of returning
			// an arbitrary point inside a wide bracket.
			ci[dir_idx] = R_NaReal;
		}
	}

	return ci;
}

// v1.1.0-TODO-17w: the polishing phase of pval_invert_ci_cpp() is bracketed root finding from
// _helper_functions_core.h on f(delta) = p(delta) - alpha by default; method = "bisection" keeps the earlier loop
// verbatim as an escape hatch. This is the one call site of the shared root finders (Brent-Dekker or ITP): repoint
// it here (e.g. at the planned edi_root_1d() dispatcher) and nowhere else. Both share edi_brent_root()'s contract:
// known endpoint values, no re-evaluation, NaN -> EDI_BRENT_NONFINITE with the last finite bracket kept.
template <typename F>
static inline EdiBrentRootResult pval_invert_root_1d(F&& f, double a, double b, double fa, double fb, double tol, int maxit, bool use_itp) {
	return use_itp ? edi_itp_root(f, a, b, fa, fb, tol, maxit) : edi_brent_root(f, a, b, fa, fb, tol, maxit);
}


//' CI inversion by p-value bracket search + Brent (default) or bisection (Rcpp implementation)
//'
//' Used by \code{invert_test_pval_confidence_interval} (score CI and any other
//' CI that inverts a scalar p-value function with no derivative available)
//' and by the gradient CI inverter.
//' The Wald bounds are tried first as bracket candidates before falling back
//' to exponential search. The bracket is then polished to \code{tol} in
//' delta-space by Brent's method on \eqn{p(\delta) - \alpha} (the default) or by
//' bisection (\code{method = "bisection"}). Both stop on a bracket narrower than
//' \code{tol} and return its end where \eqn{p \le \alpha}, so the two bounds agree
//' to within \code{tol}; Brent needs far fewer p-value evaluations on a smooth p.
//' A delta whose p-value is \code{NA} does not end the search: other points
//' inside the bracket are tried (and Brent restarts on the narrowed bracket). A
//' bound is returned only where the bracket has collapsed onto a crossing of
//' \code{alpha} (the p-value at the bound within \code{p_cross_tol} of
//' \code{alpha}); otherwise that bound is \code{NA}.
//'
//' @param pval_fn     R function \code{delta -> double} two-sided p-value
//' @param est         Point estimate of the treatment effect
//' @param alpha       Significance level (e.g. 0.05)
//' @param step        Initial step size for exponential bracket search
//' @param lower_seed  Wald lower CI bound (used as first bracket candidate;
//'   pass \code{NA_real_} to skip)
//' @param upper_seed  Wald upper CI bound (same)
//' @param p_cross_tol Largest \eqn{|p - \alpha|} accepted at the bound of the collapsed
//'   bracket: small for a deterministic p-value, a wider band for a Monte Carlo one.
//' @param max_bracket Maximum exponential bracket search iterations (default 60)
//' @param max_bisect  Maximum polishing iterations per bound, for either method (default 60)
//' @param tol         Bracket-width convergence tolerance in delta-space (default 1e-6)
//' @param method      \code{"brent"} (default), \code{"itp"} (the ITP method of Oliveira and Takahashi)
//'   or \code{"bisection"}
//'
//' @return Unnamed numeric vector of length 2: \code{[lower_bound, upper_bound]}
//' @keywords internal
//'
// [[Rcpp::export]]
NumericVector pval_invert_ci_cpp(
	Function pval_fn,
	double est,
	double alpha,
	double step,
	double lower_seed,
	double upper_seed,
	double p_cross_tol,
	int max_bracket = 60,
	int max_bisect  = 60,
	double tol      = 1e-6,
	std::string method = "brent"
) {
	NumericVector ci(2, R_NaReal);
	if (!R_finite(p_cross_tol) || p_cross_tol < 0.0) Rcpp::stop("pval_invert_ci_cpp: p_cross_tol must be a finite nonnegative number");
	if (method != "brent" && method != "itp" && method != "bisection") Rcpp::stop("pval_invert_ci_cpp: method must be \"brent\", \"itp\" or \"bisection\"");
	const bool use_brent = (method != "bisection");  // a bracketed root finder: Brent-Dekker or ITP
	const bool use_itp = (method == "itp");

	// Evaluate p at the estimate once — used to guard degenerate cases
	double p_est = R_NaReal;
	try {
		RObject s = pval_fn(est);
		if (!Rf_isNull(s)) p_est = as<double>(s);
	} catch (...) {}
	if (!R_finite(p_est)) return ci;
	// If p at the estimate is already below alpha the CI degenerates to a point
	if (p_est < alpha) { ci[0] = est; ci[1] = est; return ci; }

	auto eval_p = [&](double delta) -> double {
		try {
			RObject s = pval_fn(delta);
			if (Rf_isNull(s)) return R_NaReal;
			return as<double>(s);
		} catch (...) {
			return R_NaReal;
		}
	};

	for (int dir_idx = 0; dir_idx < 2; ++dir_idx) {
		double direction = (dir_idx == 0) ? -1.0 : 1.0;
		double seed = (dir_idx == 0) ? lower_seed : upper_seed;

		// Phase 1: bracket search
		// Invariant we need: p(a) > alpha (inner), p(b) <= alpha (outer)
		double a = est;   // always inner (p >= alpha)
		double b = R_NaReal;
		double p_b_found = R_NaReal;  // p at b, as Phase 1 evaluated it

		// Try Wald seed first
		if (R_finite(seed) && ((direction < 0.0 && seed < est) || (direction > 0.0 && seed > est))) {
			double p_seed = eval_p(seed);
			if (R_finite(p_seed) && p_seed <= alpha) {
				b = seed;
				p_b_found = p_seed;
			}
		}

		// Exponential fallback
		if (!R_finite(b)) {
			for (int i = 0; i < max_bracket; ++i) {
				double d = est + direction * step * std::pow(2.0, (double)i);
				double p_d = eval_p(d);
				if (R_finite(p_d) && p_d <= alpha) {
					b = d;
					p_b_found = p_d;
					break;
				}
			}
		}
		if (!R_finite(b)) continue;

		// DECISION-v1.1.0-TODO-311h: a delta whose p is NA (e.g. its null refit failed) no longer ends the search
		// with the outer bracket end as the bound (which could sit where p is far below alpha): other interior
		// points are tried, and the bound is returned only when the bracket has collapsed onto a crossing of alpha
		// (p at the bound within p_cross_tol of alpha); otherwise it is NA (finalize_inverted_ci() then falls
		// back or reports the interval unavailable).
		static const double nan_probe_fractions[] = {0.25, 0.75, 0.125, 0.875, 0.375, 0.625, 0.0625, 0.9375};

		if (!use_brent) {
			// Phase 2: bisection (method = "bisection": the pre-v1.1.0-TODO-17w loop, unchanged)
			// [a, b] bracket: p(a) > alpha, p(b) <= alpha
			double p_a = p_est;
			double p_b = eval_p(b);  // the bracket search already evaluated it (the R side memoizes p-values)
			bool collapsed = false, stuck = false;
			for (int k = 0; k < max_bisect; ++k) {
				double lo = std::min(a, b);
				double hi = std::max(a, b);
				if (hi - lo < tol) { collapsed = true; break; }
				double mid = (lo + hi) / 2.0;
				double p_mid = eval_p(mid);
				if (!R_finite(p_mid)) {
					for (double f : nan_probe_fractions) {
						const double cand = lo + f * (hi - lo);
						const double p_cand = eval_p(cand);
						if (R_finite(p_cand)) { mid = cand; p_mid = p_cand; break; }
					}
					if (!R_finite(p_mid)) { stuck = true; break; }
				}
				if (p_mid > alpha) { a = mid; p_a = p_mid; } else { b = mid; p_b = p_mid; }
			}
			if (!collapsed && !stuck && std::abs(a - b) < tol) collapsed = true;
			// The returned bound is b, so it is b's p-value that must sit at alpha. p at the inner end a is not required
			// to: an isolated null refit that lands elsewhere can put a far-off p there one bisection step from a true
			// root (InferenceCountNegBin LR on the golden count fixture: p 0.0646 at 1e-6 from p 0.049998).
			const bool crosses = collapsed && R_finite(p_a) && R_finite(p_b) && (alpha - p_b) <= p_cross_tol;
			ci[dir_idx] = crosses ? b : R_NaReal;
			continue;
		}

		// Phase 2 (v1.1.0-TODO-17w): pval_invert_root_1d() (Brent-Dekker or ITP) on f(delta) = p(delta) - alpha over the Phase-1 bracket, with the
		// endpoint values already known (f(a) = p_est - alpha > 0 or == 0, f(b) = p(b) - alpha <= 0), so no endpoint
		// is re-evaluated. A non-finite p (including +-Inf, which edi_brent_root() would otherwise clamp) is NaN to
		// the root finder, which then stops with the last finite bracket (EDI_BRENT_NONFINITE); the 311h probe above
		// is applied to that bracket and Brent restarts on the narrowed one. The iteration budget max_bisect counts
		// the root finder's evaluations (the failed one included) across restarts; the probes, as in the bisection
		// loop, do not count against it.
		auto f_brent = [&](double delta) -> double {
			const double p = eval_p(delta);
			return R_finite(p) ? p - alpha : std::numeric_limits<double>::quiet_NaN();
		};
		double x_in = a, f_in = p_est - alpha;       // inner end: p > alpha (or p == alpha)
		double x_out = b, f_out = p_b_found - alpha; // outer end: p <= alpha
		int budget = max_bisect;
		bool collapsed = false;
		for (;;) {
			const EdiBrentRootResult r = pval_invert_root_1d(f_brent, x_in, x_out, f_in, f_out, tol, std::max(budget, 0), use_itp);
			budget -= r.iterations;
			if (r.status != EDI_BRENT_CONVERGED && r.status != EDI_BRENT_MAXIT && r.status != EDI_BRENT_NONFINITE) break;
			// The final bracket [root, bracket_other] has f of opposite sign (or f(root) == 0); its f <= 0 end is the
			// outer (conservative) end, as b is in the bisection loop.
			if (r.f_root <= 0.0) { x_out = r.root; f_out = r.f_root; x_in = r.bracket_other; f_in = r.f_other; }
			else { x_in = r.root; f_in = r.f_root; x_out = r.bracket_other; f_out = r.f_other; }
			if (r.status == EDI_BRENT_CONVERGED) { collapsed = true; break; }
			if (r.status == EDI_BRENT_MAXIT || budget <= 0) { collapsed = std::abs(x_in - x_out) < tol; break; }
			// EDI_BRENT_NONFINITE: probe the bracket (311h), then restart on the narrowed bracket.
			const double lo = std::min(x_in, x_out), hi = std::max(x_in, x_out);
			if (hi - lo < tol) { collapsed = true; break; }
			bool found = false;
			for (double fr : nan_probe_fractions) {
				const double cand = lo + fr * (hi - lo);
				const double p_cand = eval_p(cand);
				if (!R_finite(p_cand)) continue;
				if (p_cand > alpha) { x_in = cand; f_in = p_cand - alpha; } else { x_out = cand; f_out = p_cand - alpha; }
				found = true;
				break;
			}
			if (!found) break;  // stuck: every probe failed, the bound is NA
		}
		const bool crosses = collapsed && R_finite(f_out) && f_out <= 0.0 && (-f_out) <= p_cross_tol;
		ci[dir_idx] = crosses ? x_out : R_NaReal;
	}

	return ci;
}
