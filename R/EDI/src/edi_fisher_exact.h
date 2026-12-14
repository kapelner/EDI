#ifndef EDI_FISHER_EXACT_H
#define EDI_FISHER_EXACT_H

// Exact conditional inference for the odds ratio of one 2x2 table (Fisher's exact test) and for the common odds
// ratio of a stratified 2x2xK table (the exact conditional Mantel-Haenszel test): p-value at a given odds ratio,
// conditional maximum-likelihood estimate and exact confidence interval. Pure numerics, no R API, so it builds
// under EDI_CORE_ONLY (Python) as well as in the R package.
//
// Model. Condition on all margins. In stratum k with column-1 total m_k (cases), column-2 total n_k and row-1
// total t_k (treated), the (1,1) cell X_k has the noncentral hypergeometric law
//   P(X_k = x) proportional to choose(m_k, x) choose(n_k, t_k - x) psi^x,   max(0, t_k - n_k) <= x <= min(m_k, t_k),
// with psi the (common) odds ratio (Fisher 1935; Cornfield 1956). S = sum_k X_k, the sufficient statistic for
// psi, has the convolution of these laws, i.e. f_0(s) psi^s / sum_u f_0(u) psi^u with f_0 the convolution of the
// central (psi = 1) hypergeometric densities (Gart 1970; Mehta, Patel & Gray 1985). K = 1 is Fisher's test.
//
//  * p-value at psi_0: "less" = P(S <= s), "greater" = P(S >= s), "two.sided" = the probability of the outcomes
//    no more likely than the observed one, P(u) <= P(s) (1 + 1e-7), the relative fuzz making exact ties count
//    (the minimum-likelihood rule of stats::fisher.test / stats::mantelhaen.test). psi_0 = 0 or Inf put all mass
//    at the lower / upper end of the support.
//  * conditional MLE: solves E_psi[S] = s (the conditional score equation; Cornfield 1956), 0 at s = lo and Inf
//    at s = hi.
//  * confidence limits: the psi at which the relevant tail probability equals alpha (alpha = (1 - level) / 2
//    per side for two-sided, 1 - level for one-sided), Cornfield's (1956) exact limits.
//
// Every root is found on the bounded scale R uses -- t in [0, 1] when the root is below psi = 1, else psi = 1/t
// with t in [DBL_EPSILON, 1] -- with Brent's (1973) zeroin in the bookkeeping stats::uniroot() uses
// (zeroin_uniroot_order() below), so it takes uniroot()'s evaluation sequence step for step. With the default tol = DBL_EPSILON^0.25 (uniroot()'s
// default) the result therefore reproduces R's own (uniroot-limited, about 1e-4 absolute on the t scale)
// estimate and limits; pass a small tol (e.g. 1e-300) for the root to full double precision.
//
// Densities are computed the way R's are, so results agree with R to rounding: the 2x2 case works with the log
// central density and the normalised density exp(l(u) + u log psi - max) / sum (sums in long double, like R's
// sum()); the 2x2xK case convolves the per-stratum central densities on the linear scale, normalises at the end,
// and takes the log (so outcomes whose central probability underflows double get probability 0 at every psi,
// exactly as in R). Per-stratum log densities use Loader's (2000) saddle-point form of the binomial pmf
// (Stirling-error and deviance terms), accurate to a few ulp even for large counts, where a difference of
// lgamma values loses about log10(lgamma(N)) digits.
//
// Consolidation note: zeroin_uniroot_order() is local because edi_brent_root() (_helper_functions_core.h), checked
// 2026-12-14, does not follow uniroot()'s sequence (it tracks the previous step the Forsythe-Malcolm-Moler way, so
// its iterates and its uniroot-tolerance roots differ from R's, e.g. by 4e-5 for exp(5t) - 2 on [0, 1]). Fold the two
// together once the shared one reproduces uniroot().
//
// The Stirling-error and deviance terms come from edi_distributions.h (edi_dist_detail::stirlerr / bd0). The
// binomial pmf is assembled here rather than with edi_dbinom() because the hypergeometric decomposition needs
// q = (N - draws) / N passed separately (edi_dbinom forms 1 - p, which loses q's low bits when p is near 1).
//
// References: Fisher, R. A. (1935) J. R. Stat. Soc. 98, 39-82. Cornfield, J. (1956) Proc. 3rd Berkeley Symp. 4,
// 135-148. Gart, J. J. (1970) Biometrika 57, 471-475. Mehta, C. R., Patel, N. R. & Gray, R. (1985) JASA 80,
// 969-973. Loader, C. (2000) "Fast and Accurate Computation of Binomial Probabilities". Brent, R. P. (1973)
// Algorithms for Minimization without Derivatives, ch. 4.

#include "edi_distributions.h"       // edi_dist_detail::stirlerr, bd0

#include <algorithm>
#include <cfloat>
#include <cmath>
#include <limits>
#include <vector>

namespace edi_fisher_exact {

enum Alternative : int { TWO_SIDED = 0, LESS = 1, GREATER = 2 };

enum Status : int {
    OK = 0,
    ROOT_NO_SIGN_CHANGE = 1, // a tail / score equation had no bracketed root (R's uniroot() would stop)
    ROOT_NOT_CONVERGED = 2,  // maxit reached (R's uniroot() would warn and return its last iterate)
    BAD_INPUT = 3            // negative / non-finite count, bad odds ratio, conf_level, or empty table
};

// ---------------------------------------------------------------------------------------------------------------
// Log binomial pmf (Loader 2000).
// ---------------------------------------------------------------------------------------------------------------

// log P(Bin(n, p) = x) for integer 0 <= x <= n, given p and q = 1 - p computed separately.
inline double log_dbinom(long x, long n, double p, double q) {
    if (x < 0 || x > n) return -std::numeric_limits<double>::infinity();
    if (x == 0) {
        if (n == 0) return 0.0;
        if (q == 0.0) return -std::numeric_limits<double>::infinity();
        return static_cast<double>(n) * (p < 0.5 ? std::log1p(-p) : std::log(q));
    }
    if (x == n) {
        if (p == 0.0) return -std::numeric_limits<double>::infinity();
        return static_cast<double>(n) * (q < 0.5 ? std::log1p(-q) : std::log(p));
    }
    if (p == 0.0 || q == 0.0) return -std::numeric_limits<double>::infinity();
    const double xd = static_cast<double>(x), nd = static_cast<double>(n);
    using edi_dist_detail::bd0;
    using edi_dist_detail::stirlerr;
    const double lc = stirlerr(nd) - stirlerr(xd) - stirlerr(nd - xd) - bd0(xd, nd * p) - bd0(nd - xd, nd * q);
    const double lf = edi_dist_detail::kLn2Pi + std::log(xd) + std::log1p(-xd / nd);
    return lc - 0.5 * lf;
}

// log P(X = x) for X ~ hypergeometric: x of the `draws` items drawn are among the `white` white items of a
// population of white + black. Written as a ratio of binomial pmfs at p = draws / N (any p cancels; this one
// keeps every term near its mode).
inline double log_dhyper(long x, long white, long black, long draws) {
    const long N = white + black;
    if (x < 0 || x > white || draws - x < 0 || draws - x > black) return -std::numeric_limits<double>::infinity();
    if (N == 0) return 0.0;
    const double p = static_cast<double>(draws) / static_cast<double>(N);
    const double q = static_cast<double>(N - draws) / static_cast<double>(N);
    return log_dbinom(x, white, p, q) + log_dbinom(draws - x, black, p, q) - log_dbinom(draws, N, p, q);
}

// ---------------------------------------------------------------------------------------------------------------
// Conditional distribution of S given the margins.
// ---------------------------------------------------------------------------------------------------------------

struct CondDist {
    long lo = 0, hi = 0;
    // Stratified (2x2xK) semantics: the psi = 1 density is the stored linear dc, as in mantelhaen.test(); for the
    // 2x2 case it is recomputed from logdc like any other psi, and the psi = 1 tails are hypergeometric tails.
    bool stratified = false;
    std::vector<double> logdc; // log central density over lo..hi (may hold -Inf in the stratified case)
    std::vector<double> dc;    // central density over lo..hi (stratified case only)
    mutable std::vector<double> work;
};

// 2x2 table [[a, b], [c, d]] (rows treated / control, columns case / non-case): X = a, m = a + c cases,
// n = b + d non-cases, t = a + b treated.
inline CondDist make_dist_2x2(long a, long b, long c, long d) {
    CondDist D;
    const long m = a + c, n = b + d, t = a + b;
    D.lo = std::max(0L, t - n);
    D.hi = std::min(t, m);
    D.logdc.resize(static_cast<std::size_t>(D.hi - D.lo + 1));
    for (long u = D.lo; u <= D.hi; ++u) D.logdc[static_cast<std::size_t>(u - D.lo)] = log_dhyper(u, m, n, t);
    return D;
}

// K strata, cells a[k], b[k], c[k], d[k] as above. f_0 = the convolution of the per-stratum central densities on
// the linear scale, normalised once at the end; logdc = log(f_0).
inline CondDist make_dist_2x2xk(const long* a, const long* b, const long* c, const long* d, int K) {
    CondDist D;
    D.stratified = true;
    std::vector<double> conv(1, 1.0), next, dens;
    for (int k = 0; k < K; ++k) {
        const long m = a[k] + c[k], n = b[k] + d[k], t = a[k] + b[k];
        const long ylo = std::max(0L, t - n), yhi = std::min(m, t);
        D.lo += ylo;
        D.hi += yhi;
        const std::size_t w = static_cast<std::size_t>(yhi - ylo + 1);
        dens.resize(w);
        for (std::size_t j = 0; j < w; ++j) dens[j] = std::exp(log_dhyper(ylo + static_cast<long>(j), m, n, t));
        next.assign(conv.size() + w - 1, 0.0);
        for (std::size_t j = 0; j < w; ++j) {
            const double u = dens[j];
            for (std::size_t i = 0; i < conv.size(); ++i) next[i + j] += conv[i] * u;
        }
        conv.swap(next);
    }
    double total = 0.0;
    for (double v : conv) total += v;
    D.dc.resize(conv.size());
    D.logdc.resize(conv.size());
    for (std::size_t j = 0; j < conv.size(); ++j) {
        D.dc[j] = conv[j] / total;
        D.logdc[j] = std::log(D.dc[j]);
    }
    return D;
}

// A product R rounds before adding it to something. R's vector arithmetic never fuses a multiply-add, but with
// FMA instructions (e.g. -march=native) the compiler may contract "a + b * c" into one rounding; that changes the
// last bit of a log density, which uniroot()'s path can amplify into a different root at its 1e-4 tolerance. A
// volatile round trip keeps the separate rounding there; without FMA nothing can be fused and this is a no-op.
#if defined(__FP_FAST_FMA)
inline double unfused_product(double x, double y) {
    volatile double v = x * y;
    return v;
}
#else
inline double unfused_product(double x, double y) { return x * y; }
#endif

// Normalised density at 0 < psi < Inf into D.work; returns a pointer to it (or to dc at psi = 1, stratified).
inline const std::vector<double>& density(const CondDist& D, double psi) {
    if (D.stratified && psi == 1.0) return D.dc;
    const double lr = std::log(psi);
    const std::size_t L = D.logdc.size();
    std::vector<double>& p = D.work;
    p.resize(L);
    double mx = -std::numeric_limits<double>::infinity();
    for (std::size_t i = 0; i < L; ++i) {
        p[i] = D.logdc[i] + unfused_product(lr, static_cast<double>(D.lo + static_cast<long>(i)));
        if (p[i] > mx) mx = p[i];
    }
    long double S = 0.0L;
    for (std::size_t i = 0; i < L; ++i) {
        p[i] = std::exp(p[i] - mx);
        S += p[i];
    }
    const double Sd = static_cast<double>(S);
    for (std::size_t i = 0; i < L; ++i) p[i] /= Sd;
    return p;
}

// E_psi[S].
inline double mean_at(const CondDist& D, double psi) {
    if (psi == 0.0) return static_cast<double>(D.lo);
    if (psi == std::numeric_limits<double>::infinity()) return static_cast<double>(D.hi);
    const std::vector<double>& p = density(D, psi);
    long double s = 0.0L;
    for (std::size_t i = 0; i < p.size(); ++i) s += static_cast<double>(D.lo + static_cast<long>(i)) * p[i];
    return static_cast<double>(s);
}

// P_psi(S <= q) (upper = false) or P_psi(S >= q) (upper = true).
inline double tail_at(const CondDist& D, long q, double psi, bool upper) {
    if (psi == 0.0) return (upper ? q <= D.lo : q >= D.lo) ? 1.0 : 0.0;
    if (psi == std::numeric_limits<double>::infinity()) return (upper ? q <= D.hi : q >= D.hi) ? 1.0 : 0.0;
    long double s = 0.0L;
    if (!D.stratified && psi == 1.0) { // central hypergeometric tail from the log pmf (stats::phyper's value)
        for (std::size_t i = 0; i < D.logdc.size(); ++i) {
            const long u = D.lo + static_cast<long>(i);
            if (upper ? u >= q : u <= q) s += std::exp(D.logdc[i]);
        }
        return std::min(1.0, static_cast<double>(s));
    }
    const std::vector<double>& p = density(D, psi);
    for (std::size_t i = 0; i < p.size(); ++i) {
        const long u = D.lo + static_cast<long>(i);
        if (upper ? u >= q : u <= q) s += p[i];
    }
    return static_cast<double>(s);
}

inline double pvalue(const CondDist& D, long s, double psi0, int alternative) {
    if (alternative == LESS) return tail_at(D, s, psi0, false);
    if (alternative == GREATER) return tail_at(D, s, psi0, true);
    if (psi0 == 0.0) return s == D.lo ? 1.0 : 0.0;
    if (psi0 == std::numeric_limits<double>::infinity()) return s == D.hi ? 1.0 : 0.0;
    const std::vector<double>& p = density(D, psi0);
    const double thr = p[static_cast<std::size_t>(s - D.lo)] * (1.0 + 1e-7);
    long double tot = 0.0L;
    for (double v : p) if (v <= thr) tot += v;
    return static_cast<double>(tot);
}

// Brent (1973) zeroin in the bookkeeping of the public-domain C zeroin (Netlib, O. Keselyov), the form R's
// uniroot() uses: the previous step is b - a at the top of each iteration; interpolation (secant / inverse
// quadratic) is accepted only if it lands within 3/4 of the bracket and shrinks faster than half the previous step.
template <typename F>
inline double zeroin_uniroot_order(F&& f, double a, double b, double fa, double fb, double tol, int maxit,
                                   int& iterations, bool& converged) {
    const double eps = std::numeric_limits<double>::epsilon();
    double c = a, fc = fa;
    iterations = 0;
    converged = true;
    if (fa == 0.0) return a;
    if (fb == 0.0) return b;
    for (int it = 0; it <= maxit; ++it) {
        const double prev_step = b - a;
        if (std::fabs(fc) < std::fabs(fb)) {
            a = b; b = c; c = a;
            fa = fb; fb = fc; fc = fa;
        }
        const double tol_act = 2.0 * eps * std::fabs(b) + tol / 2.0;
        double new_step = (c - b) / 2.0;
        if (std::fabs(new_step) <= tol_act || fb == 0.0) return b;
        if (std::fabs(prev_step) >= tol_act && std::fabs(fa) > std::fabs(fb)) {
            double p, q;
            const double cb = c - b;
            if (a == c) { // secant through (b, fb), (a, fa)
                const double t1 = fb / fa;
                p = cb * t1;
                q = 1.0 - t1;
            } else { // inverse quadratic through a, b, c
                const double qq = fa / fc, t1 = fb / fc, t2 = fb / fa;
                p = t2 * (cb * qq * (qq - t1) - (b - a) * (t1 - 1.0));
                q = (qq - 1.0) * (t1 - 1.0) * (t2 - 1.0);
            }
            if (p > 0) q = -q; else p = -p;
            if (p < (0.75 * cb * q - std::fabs(tol_act * q) / 2.0) && p < std::fabs(prev_step * q / 2.0)) {
                new_step = p / q;
            }
        }
        if (std::fabs(new_step) < tol_act) new_step = new_step > 0 ? tol_act : -tol_act;
        a = b; fa = fb;
        b += new_step;
        fb = f(b);
        ++iterations;
        if ((fb > 0 && fc > 0) || (fb < 0 && fc < 0)) { c = a; fc = fa; }
    }
    converged = false;
    return b;
}

// Root of g on [lower, upper] as stats::uniroot() finds it (g evaluated at both ends first; no sign change is an
// error there, status ROOT_NO_SIGN_CHANGE here).
template <typename G>
inline double uniroot_like(G&& g, double lower, double upper, double tol, int maxit, int& status) {
    const double fl = g(lower), fu = g(upper);
    if (std::isnan(fl) || std::isnan(fu) || fl * fu > 0) {
        status = ROOT_NO_SIGN_CHANGE;
        return std::numeric_limits<double>::quiet_NaN();
    }
    // uniroot() hands zeroin values truncated to +-DBL_MAX
    const double big = std::numeric_limits<double>::max();
    int iterations = 0;
    bool converged = true;
    const double root = zeroin_uniroot_order(g, lower, upper, std::max(-big, std::min(big, fl)),
                                             std::max(-big, std::min(big, fu)), tol, maxit, iterations, converged);
    if (!converged && status == OK) status = ROOT_NOT_CONVERGED;
    return root;
}

// Conditional MLE of psi.
inline double cond_mle(const CondDist& D, long s, double tol, int maxit, int& status) {
    if (s == D.lo) return 0.0;
    if (s == D.hi) return std::numeric_limits<double>::infinity();
    const double sd = static_cast<double>(s);
    const double mu = mean_at(D, 1.0);
    if (mu > sd) return uniroot_like([&](double t) { return mean_at(D, t) - sd; }, 0.0, 1.0, tol, maxit, status);
    if (mu < sd) {
        return 1.0 / uniroot_like([&](double t) { return mean_at(D, 1.0 / t) - sd; }, DBL_EPSILON, 1.0, tol, maxit,
                                  status);
    }
    return 1.0;
}

// Upper limit: P_psi(S <= s) = alpha.
inline double upper_limit(const CondDist& D, long s, double alpha, double tol, int maxit, int& status) {
    if (s == D.hi) return std::numeric_limits<double>::infinity();
    const double p = tail_at(D, s, 1.0, false);
    if (p < alpha) {
        return uniroot_like([&](double t) { return tail_at(D, s, t, false) - alpha; }, 0.0, 1.0, tol, maxit, status);
    }
    if (p > alpha) {
        return 1.0 / uniroot_like([&](double t) { return tail_at(D, s, 1.0 / t, false) - alpha; }, DBL_EPSILON, 1.0,
                                  tol, maxit, status);
    }
    return 1.0;
}

// Lower limit: P_psi(S >= s) = alpha.
inline double lower_limit(const CondDist& D, long s, double alpha, double tol, int maxit, int& status) {
    if (s == D.lo) return 0.0;
    const double p = tail_at(D, s, 1.0, true);
    if (p > alpha) {
        return uniroot_like([&](double t) { return tail_at(D, s, t, true) - alpha; }, 0.0, 1.0, tol, maxit, status);
    }
    if (p < alpha) {
        return 1.0 / uniroot_like([&](double t) { return tail_at(D, s, 1.0 / t, true) - alpha; }, DBL_EPSILON, 1.0,
                                  tol, maxit, status);
    }
    return 1.0;
}

struct Result {
    double p_value = std::numeric_limits<double>::quiet_NaN();
    double estimate = std::numeric_limits<double>::quiet_NaN();
    double conf_low = std::numeric_limits<double>::quiet_NaN();
    double conf_high = std::numeric_limits<double>::quiet_NaN();
    long s = 0, lo = 0, hi = 0;
    int status = BAD_INPUT;
};

// Full test. K = 1 with stratified = false is stats::fisher.test() on the 2x2 table; stratified = true is
// stats::mantelhaen.test(exact = TRUE) (which R defines for K >= 2 only, and only at psi0 = 1; other psi0 use the
// same conditional law and the same p-value rules). The estimate / interval do not depend on psi0.
inline Result exact_test(const long* a, const long* b, const long* c, const long* d, int K, bool stratified,
                         double psi0, int alternative, double conf_level, bool want_estimate, bool want_ci,
                         double tol = std::pow(DBL_EPSILON, 0.25), int maxit = 1000) {
    Result R;
    if (K < 1 || (!stratified && K != 1) || std::isnan(psi0) || psi0 < 0.0 || alternative < 0 || alternative > 2 ||
        (want_ci && !(conf_level >= 0.0 && conf_level <= 1.0)) || !(tol > 0.0) || maxit < 0) {
        return R;
    }
    for (int k = 0; k < K; ++k) {
        if (a[k] < 0 || b[k] < 0 || c[k] < 0 || d[k] < 0) return R;
    }
    const CondDist D = stratified ? make_dist_2x2xk(a, b, c, d, K) : make_dist_2x2(a[0], b[0], c[0], d[0]);
    long s = 0;
    for (int k = 0; k < K; ++k) s += a[k];
    R.s = s;
    R.lo = D.lo;
    R.hi = D.hi;
    R.status = OK;
    R.p_value = pvalue(D, s, psi0, alternative);
    if (want_estimate) R.estimate = cond_mle(D, s, tol, maxit, R.status);
    if (want_ci) {
        if (alternative == LESS) {
            R.conf_low = 0.0;
            R.conf_high = upper_limit(D, s, 1.0 - conf_level, tol, maxit, R.status);
        } else if (alternative == GREATER) {
            R.conf_low = lower_limit(D, s, 1.0 - conf_level, tol, maxit, R.status);
            R.conf_high = std::numeric_limits<double>::infinity();
        } else {
            const double alpha = (1.0 - conf_level) / 2.0;
            R.conf_low = lower_limit(D, s, alpha, tol, maxit, R.status);
            R.conf_high = upper_limit(D, s, alpha, tol, maxit, R.status);
        }
    }
    return R;
}

} // namespace edi_fisher_exact

#endif // EDI_FISHER_EXACT_H
