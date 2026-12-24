#ifdef EDI_CORE_ONLY
#include "_helper_functions_core.h"
#include "result_map.h"
#else
#include "_helper_functions.h"
#include "result_map_rcpp.h"
#include <RcppEigen.h>
#endif
#include <cmath>
#include <algorithm>
#include <stdexcept>
#include <limits>
#include <cstdint>
#include <utility>
#include <vector>
#include "_rand_score_helpers.h"
#ifdef _OPENMP
#include <omp.h>
#endif

#ifndef EDI_CORE_ONLY
using namespace Rcpp;
#endif

// --- Weight Functions ---

// Huber weight function
double huber_w(double r, double c) {
    double abs_r = std::abs(r);
    if (abs_r <= c) return 1.0;
    return c / abs_r;
}

// Tukey's Bisquare (Biweight) weight function
double bisquare_w(double r, double c) {
    double abs_r = std::abs(r);
    if (abs_r <= c) {
        double tmp = 1.0 - (r / c) * (r / c);
        return tmp * tmp;
    }
    return 0.0;
}

// --- S-estimator start for "MM" (fast-S) ---
//
// "MM" is Yohai's (1987) MM-estimator, as MASS::rlm(method = "MM") computes it:
// (1) an S-estimate of regression with Tukey's bisquare rho at k0 = 1.548 and
// breakdown 0.5 (MASS::lqs(method = "S", k0 = 1.548)); (2) bisquare IRLS at the
// efficiency constant 4.685 from the S coefficients, with the scale held fixed at
// the S scale. The S scale s solves sum_i chi(r_i / s) = (n - p) b with
// chi(u) = min(1, 3t - 3t^2 + t^3), t = (u / k0)^2, b = 0.5 -- the same (n - p)
// denominator as MASS::lqs, so the scale (and the MM weights it drives) match.
//
// The S-estimate is searched for with the fast-S algorithm of Salibian-Barrera
// and Yohai (2006, JCGS 15:414-427): kS_nsamp elemental starts, each refined by
// kS_refine_steps concentration (I-)steps (one bisquare WLS step + one
// fixed-point scale step), a scale test that skips the full scale solve for a
// start that cannot beat the current kS_best_keep best, and full refinement of
// those best to convergence; the smallest scale wins. 500 starts, 2 refinement
// steps and 5 kept starts are the paper's (and robustbase::lmrob's) defaults.
//
// Determinism: EDI results must not depend on R's RNG stream or on thread count.
// The elemental sets come from a private splitmix64 stream with a fixed seed,
// created afresh on every call (no state shared between calls or threads), with
// an explicit rejection-sampled bounded integer (not std::uniform_int_distribution,
// whose output is implementation-defined), so the same (X, y) always gives the
// same estimate on every platform and thread count. Elemental sets are drawn by
// nonsingular subsampling (Koller and Stahel 2017): rows of a random permutation
// are added only if they raise the rank, so designs with binary treatment or
// dummy columns, where most random p-subsets are singular, still yield p
// independent rows per draw. MASS::lqs draws its sets from R's RNG, so the two
// agree up to the randomness of the search, not to rounding.
//
// Warm start: a warm start (resampling draws pass the full-data or previous
// draw's estimate) is one more candidate start; it does not replace the
// elemental search. Skipping the search and refining the S-estimate from the
// warm start alone was tried (2026-12-14) and rejected: the bisquare S
// objective at k0 = 1.548 has many local minima, and on bootstrap draws of a
// contaminated fixture (n = 200, 20% leverage points) the local refinement
// stopped at a larger S scale than the full search, with a different
// treatment estimate (by up to 0.5, sd of the draws 0.33), in about 5% of
// draws. That changes the estimator, not just its search, so every fit, warm
// or cold, runs the full search.
namespace edi_fast_s {

constexpr double kS_k0 = 1.548;          // MASS::lqs / rlm(method = "MM") default
constexpr double kS_b = 0.5;             // breakdown point
constexpr int kS_nsamp = 500;
constexpr int kS_refine_steps = 2;
constexpr int kS_best_keep = 5;
constexpr int kS_final_maxit = 500;
constexpr double kS_final_tol = 1e-10;
constexpr std::uint64_t kS_seed = 0x5EEDF0A57E2006ULL;  // fixed, arbitrary

struct SplitMix64 {
    std::uint64_t state;
    explicit SplitMix64(std::uint64_t seed) : state(seed) {}
    std::uint64_t next() {
        std::uint64_t z = (state += 0x9E3779B97F4A7C15ULL);
        z = (z ^ (z >> 30)) * 0xBF58476D1CE4E5B9ULL;
        z = (z ^ (z >> 27)) * 0x94D049BB133111EBULL;
        return z ^ (z >> 31);
    }
    // Uniform integer in [0, m), m >= 1, by rejection (no modulo bias).
    std::uint64_t below(std::uint64_t m) {
        const std::uint64_t threshold = (0 - m) % m;
        std::uint64_t x;
        do { x = next(); } while (x < threshold);
        return x % m;
    }
};

inline double chi(double u) {
    const double t = (u / kS_k0) * (u / kS_k0);
    if (t >= 1.0) return 1.0;
    return t * (3.0 - 3.0 * t + t * t);
}

inline double sum_chi(const Eigen::VectorXd& r, double s) {
    double acc = 0.0;
    const double inv_s = 1.0 / s;
    for (Eigen::Index i = 0; i < r.size(); ++i) acc += chi(r[i] * inv_s);
    return acc;
}

inline double mad_of(const Eigen::VectorXd& r) {
    std::vector<double> a(r.size());
    for (Eigen::Index i = 0; i < r.size(); ++i) a[i] = std::abs(r[i]);
    const std::size_t n = a.size();
    if (n == 0) return 0.0;
    const auto mid = a.begin() + n / 2;
    std::nth_element(a.begin(), mid, a.end());
    double med = *mid;
    if (n % 2 == 0) med = (*std::max_element(a.begin(), mid) + med) / 2.0;
    return med / 0.6745;
}

// Solves sum chi(r / s) = denom for s by MASS::lqs's fixed-point iteration
// s <- s sqrt(sum chi(r / s) / denom), from s_init (MAD when s_init <= 0).
// Returns 0 when at least half the residuals are exactly 0 (exact fit).
inline double s_scale(const Eigen::VectorXd& r, double denom, double s_init, double tol, int maxit) {
    double s = (s_init > 0.0 && std::isfinite(s_init)) ? s_init : mad_of(r);
    if (!(s > 0.0) || !std::isfinite(s)) return 0.0;
    for (int it = 0; it < maxit; ++it) {
        const double s_new = s * std::sqrt(sum_chi(r, s) / denom);
        if (!(s_new > 0.0) || !std::isfinite(s_new)) return 0.0;
        const bool done = std::abs(s_new / s - 1.0) < tol;
        s = s_new;
        if (done) break;
    }
    return s;
}

// Case weights (v1.0.7-TODO-184): row i counts cw[i] times, as cw[i] copies of it
// would. cw == nullptr is the unweighted fit, which runs the code above unchanged.
inline double sum_chi_weighted(const Eigen::VectorXd& r, double s, const double* cw) {
    if (cw == nullptr) return sum_chi(r, s);
    double acc = 0.0;
    const double inv_s = 1.0 / s;
    for (Eigen::Index i = 0; i < r.size(); ++i) acc += cw[i] * chi(r[i] * inv_s);
    return acc;
}

// Weighted median(|r|) / 0.6745, the median of the sample with cw[i] copies of row i
// (MASS::rlm's wmad() for wt.method = "case"). Zero-weight rows are ignored. `ord` is
// caller storage, so a call does not allocate once it has its size.
inline double weighted_mad(const Eigen::VectorXd& r, const double* cw,
                           std::vector<std::pair<double, double>>& ord) {
    ord.clear();
    ord.reserve(static_cast<std::size_t>(r.size()));
    double total = 0.0;
    for (Eigen::Index i = 0; i < r.size(); ++i) {
        if (cw[i] > 0.0) { ord.emplace_back(std::abs(r[i]), cw[i]); total += cw[i]; }
    }
    if (ord.empty()) return 0.0;
    std::sort(ord.begin(), ord.end());
    double cum = 0.0;
    for (std::size_t k = 0; k < ord.size(); ++k) {
        cum += ord[k].second;
        if (2.0 * cum > total) return ord[k].first / 0.6745;
        if (2.0 * cum == total && k + 1 < ord.size()) return (ord[k].first + ord[k + 1].first) / 2.0 / 0.6745;
    }
    return ord.back().first / 0.6745;
}

inline double s_scale_weighted(const Eigen::VectorXd& r, double denom, double s_init, double tol, int maxit,
                               const double* cw, std::vector<std::pair<double, double>>& ord) {
    if (cw == nullptr) return s_scale(r, denom, s_init, tol, maxit);
    double s = (s_init > 0.0 && std::isfinite(s_init)) ? s_init : weighted_mad(r, cw, ord);
    if (!(s > 0.0) || !std::isfinite(s)) return 0.0;
    for (int it = 0; it < maxit; ++it) {
        const double s_new = s * std::sqrt(sum_chi_weighted(r, s, cw) / denom);
        if (!(s_new > 0.0) || !std::isfinite(s_new)) return 0.0;
        const bool done = std::abs(s_new / s - 1.0) < tol;
        s = s_new;
        if (done) break;
    }
    return s;
}

// Preallocated buffers for the I-steps (one per fast_s_estimate call, so no
// sharing across threads). wy, d and ldlt (v1.0.7-TODO-275) keep the weighted
// response, the LDLT diagonal D and the factorization itself across I-steps;
// a fresh LDLT allocated three buffers and the copy of D one more on every
// step. Every value is computed as before (bit-identical).
struct SWork {
    Eigen::VectorXd w, sw, r_new, b_new, rhs, wy, d;
    Eigen::MatrixXd Xs, XtWX;
    Eigen::LDLT<Eigen::MatrixXd> ldlt;
    const double* cw = nullptr;                    // case weights (length n), or none
    Eigen::VectorXd sqrt_cw;                       // their square roots (sized once, only with cw)
    std::vector<std::pair<double, double>> ord;    // weighted_mad() storage
    SWork(int n, int p) : w(n), sw(n), r_new(n), b_new(p), rhs(p), wy(n), d(p), Xs(n, p), XtWX(p, p), ldlt(p) {}
};

// One concentration (I-)step: bisquare weights at k0 for the current residuals
// and scale, one weighted least-squares solve, then one fixed-point scale step
// (MASS::lqs's S loop). False when X'WX is not numerically positive definite.
inline bool i_step(const Eigen::MatrixXd& X, const Eigen::VectorXd& y, double denom,
                   Eigen::VectorXd& b, Eigen::VectorXd& r, double& s, SWork& ws) {
    const Eigen::Index n = y.size();
    const double inv = 1.0 / (s * kS_k0);
    for (Eigen::Index i = 0; i < n; ++i) {
        const double u = r[i] * inv;
        const double t = 1.0 - u * u;
        ws.w[i] = (t > 0.0) ? t * t : 0.0;
        ws.sw[i] = (t > 0.0) ? t : 0.0;   // sqrt(w)
    }
    if (ws.cw != nullptr) {
        for (Eigen::Index i = 0; i < n; ++i) {
            ws.w[i] *= ws.cw[i];
            ws.sw[i] *= ws.sqrt_cw[i];
        }
    }
    ws.Xs.noalias() = ws.sw.asDiagonal() * X;
    ws.XtWX.setZero();
    ws.XtWX.selfadjointView<Eigen::Lower>().rankUpdate(ws.Xs.transpose());
    Eigen::LDLT<Eigen::MatrixXd>& ldlt = ws.ldlt;
    ldlt.compute(ws.XtWX);   // reads the lower triangle
    if (ldlt.info() != Eigen::Success) return false;
    ws.d = ldlt.vectorD();
    const Eigen::VectorXd& d = ws.d;
    const double dmax = d.cwiseAbs().maxCoeff();
    if (!(dmax > 0.0) || d.minCoeff() <= 1e-12 * dmax) return false;
    ws.wy = ws.w.cwiseProduct(y);
    ws.rhs.noalias() = X.transpose() * ws.wy;
    ws.b_new = ldlt.solve(ws.rhs);
    if (!ws.b_new.allFinite()) return false;
    ws.r_new.noalias() = y - X * ws.b_new;
    const double s_new = s * std::sqrt(sum_chi_weighted(ws.r_new, s, ws.cw) / denom);
    if (!std::isfinite(s_new)) return false;
    b = ws.b_new;
    r.swap(ws.r_new);
    s = s_new;
    return true;
}

struct SEstimate {
    Eigen::VectorXd b;
    double scale = std::numeric_limits<double>::quiet_NaN();
    bool ok = false;
};

struct SCandidate {
    Eigen::VectorXd b;
    double scale;
};

// Refines a start to convergence (I-steps until the relative scale change is
// below kS_final_tol). Returns false if a WLS step fails.
inline bool refine_full(const Eigen::MatrixXd& X, const Eigen::VectorXd& y, double denom, SCandidate& cand, SWork& ws) {
    Eigen::VectorXd r = y - X * cand.b;
    double s = cand.scale;
    if (!(s > 0.0)) s = s_scale_weighted(r, denom, -1.0, 1e-8, 200, ws.cw, ws.ord);
    if (!(s > 0.0)) { cand.scale = 0.0; return true; }  // exact fit of >= half the data
    for (int it = 0; it < kS_final_maxit; ++it) {
        const double s_old = s;
        if (!i_step(X, y, denom, cand.b, r, s, ws)) return false;
        if (!(s > 0.0)) { s = 0.0; break; }
        if (std::abs(s / s_old - 1.0) < kS_final_tol) break;
    }
    cand.scale = s;
    return true;
}

// Fast-S regression estimate of y on X (all columns free). `extra_starts` are
// refined alongside the nsamp elemental starts. ok = false only when no start
// could be evaluated (n <= p, or X rank deficient with no extra start). With case
// weights `cw` the sample size is their sum and zero-weight rows are never drawn.
inline SEstimate fast_s_estimate(const Eigen::MatrixXd& X, const Eigen::VectorXd& y,
                                 const std::vector<Eigen::VectorXd>& extra_starts, int nsamp,
                                 const double* cw = nullptr) {
    SEstimate out;
    const int n = static_cast<int>(X.rows());
    const int p = static_cast<int>(X.cols());
    if (n <= p) return out;
    double denom = double(n - p) * kS_b;
    if (cw != nullptr) {
        denom = (Eigen::Map<const Eigen::VectorXd>(cw, n).sum() - double(p)) * kS_b;
        if (!(denom > 0.0)) return out;
    }
    if (p == 0) {
        std::vector<std::pair<double, double>> ord;
        out.b = Eigen::VectorXd(0);
        out.scale = s_scale_weighted(y, denom, -1.0, kS_final_tol, kS_final_maxit, cw, ord);
        out.ok = std::isfinite(out.scale);
        return out;
    }

    SWork ws(n, p);
    if (cw != nullptr) {
        ws.cw = cw;
        ws.sqrt_cw = Eigen::Map<const Eigen::VectorXd>(cw, n).cwiseSqrt();
        ws.ord.reserve(static_cast<std::size_t>(n));
    }
    std::vector<SCandidate> best;  // ascending scale, at most kS_best_keep
    auto offer = [&](const Eigen::VectorXd& b, double s) {
        if (!std::isfinite(s)) return;
        if ((int)best.size() == kS_best_keep && s >= best.back().scale) return;
        SCandidate c{b, s};
        auto pos = std::upper_bound(best.begin(), best.end(), s,
            [](double v, const SCandidate& e) { return v < e.scale; });
        best.insert(pos, c);
        if ((int)best.size() > kS_best_keep) best.pop_back();
    };
    // Evaluates one start: kS_refine_steps I-steps, then the scale test and solve.
    auto evaluate = [&](Eigen::VectorXd b) {
        if (!b.allFinite()) return;
        Eigen::VectorXd r = y - X * b;
        double s = (cw == nullptr) ? mad_of(r) : weighted_mad(r, cw, ws.ord);
        if (!(s > 0.0)) { offer(b, 0.0); return; }
        for (int k = 0; k < kS_refine_steps; ++k) {
            if (!i_step(X, y, denom, b, r, s, ws)) return;
            if (!(s > 0.0)) { offer(b, 0.0); return; }
        }
        if ((int)best.size() == kS_best_keep) {
            // sum chi is decreasing in s: if it is >= denom at the current k-th
            // best scale, this start's scale cannot be smaller.
            if (sum_chi_weighted(r, best.back().scale, cw) >= denom) return;
            s = s_scale_weighted(r, denom, best.back().scale, 1e-8, 200, cw, ws.ord);
        } else {
            s = s_scale_weighted(r, denom, s, 1e-8, 200, cw, ws.ord);
        }
        offer(b, s);
    };

    for (const Eigen::VectorXd& b0 : extra_starts) {
        if (b0.size() == p) evaluate(b0);
    }

    if (nsamp > 0) {
        SplitMix64 rng(kS_seed);
        std::vector<int> perm(n);
        for (int i = 0; i < n; ++i) perm[i] = i;
        Eigen::MatrixXd Q(p, p);   // orthonormal basis of the chosen rows (columns)
        Eigen::MatrixXd Xs(p, p);
        Eigen::VectorXd ys(p);
        for (int draw = 0; draw < nsamp; ++draw) {
            edi_check_R_user_interrupt_every(draw + 1);
            // Nonsingular subsampling: walk a fresh random permutation (partial
            // Fisher-Yates over the persistent index array) and keep a row only
            // when it is linearly independent of the rows already kept.
            int k = 0;
            for (int i = 0; i < n && k < p; ++i) {
                const int j = i + static_cast<int>(rng.below(static_cast<std::uint64_t>(n - i)));
                std::swap(perm[i], perm[j]);
                const int row = perm[i];
                if (cw != nullptr && !(cw[row] > 0.0)) continue;
                Eigen::VectorXd v = X.row(row).transpose();
                const double vnorm = v.norm();
                if (!(vnorm > 0.0)) continue;
                for (int pass = 0; pass < 2; ++pass) {  // re-orthogonalize once for stability
                    for (int q = 0; q < k; ++q) v -= Q.col(q).dot(v) * Q.col(q);
                }
                const double rnorm = v.norm();
                if (rnorm <= 1e-8 * vnorm) continue;
                Q.col(k) = v / rnorm;
                Xs.row(k) = X.row(row);
                ys[k] = y[row];
                ++k;
            }
            if (k < p) break;  // X is rank deficient: no elemental set exists
            Eigen::PartialPivLU<Eigen::MatrixXd> lu(Xs);
            evaluate(lu.solve(ys));
        }
    }

    if (best.empty()) return out;
    SCandidate winner{Eigen::VectorXd(), std::numeric_limits<double>::infinity()};
    for (SCandidate cand : best) {
        if (!refine_full(X, y, denom, cand, ws)) continue;
        if (cand.scale < winner.scale) winner = cand;
    }
    if (!std::isfinite(winner.scale)) return out;
    out.b = winner.b;
    out.scale = winner.scale;
    out.ok = true;
    return out;
}

}  // namespace edi_fast_s

// --- Internal IRLS Logic ---

struct RobustModelResult {
    Eigen::VectorXd b;
    Eigen::VectorXd w;
    Eigen::MatrixXd XtWX;
    Eigen::MatrixXd X_free;
    double XtX_inv_diag_j;
    double scale;
    int num_iter;
    bool converged;
    bool hit_iteration_cap;
    double ssq_b_j;
    // Fallback-path-only (optimizer_diagnostics_report.md TODO-1): minimum
    // eigenvalue of the weighted-crossprod information at the returned b,
    // computed only when !converged. NaN when not computed.
    double min_eigenvalue_information;

    RobustModelResult() : XtX_inv_diag_j(std::numeric_limits<double>::quiet_NaN()), scale(std::numeric_limits<double>::quiet_NaN()), num_iter(0), converged(false), hit_iteration_cap(false), ssq_b_j(std::numeric_limits<double>::quiet_NaN()), min_eigenvalue_information(std::numeric_limits<double>::quiet_NaN()) {}
};

// `case_weights` (v1.0.7-TODO-184): row i counts case_weights[i] times (MASS::rlm's
// wt.method = "case"): weighted start, weighted MAD or S scale, and weights
// case_weight * robust weight in every least-squares step; the robust weight itself
// depends on the unscaled residual. For "MM" the S step is weighted too (rlm leaves it
// unweighted), so that integer weights equal row replication. Absent, or all 1: the
// unweighted fit, bit for bit.
RobustModelResult fast_robust_regression_case_weighted_internal(
    const Eigen::Ref<const Eigen::MatrixXd>& X,
    const Eigen::Ref<const Eigen::VectorXd>& y,
    const std::optional<Eigen::VectorXd>& case_weights,
    std::optional<Eigen::VectorXd> warm_start_beta = std::nullopt,
    bool smart_cold_start = true,
    std::string method = "MM",
    double c = 1.345, // Huber constant
    double c_bisquare = 4.685, // Bisquare constant
    int maxit = 50,
    double tol = 1e-7,
    double scale_est = -1.0, // If negative, compute MAD
    std::optional<Eigen::VectorXi> fixed_idx = std::nullopt,
    std::optional<Eigen::VectorXd> fixed_values = std::nullopt,
    std::optional<Eigen::VectorXd> warm_start_weights = std::nullopt,
    std::optional<Eigen::MatrixXd> warm_start_fisher_info = std::nullopt,
    bool estimate_only = false,
    int variance_j = 0
) {
    if (method != "M" && method != "MM") {
        throw std::invalid_argument("method must be \"M\" (Huber) or \"MM\", got \"" + method + "\"");
    }
    int n = X.rows();
    int p = X.cols();
    // Non-finite input used to flow through the IRLS (Eigen QR / MAD / weights)
    // and come back as a 0 coefficient, which R callers could not tell from a
    // genuine estimate (release_v1_0_5.md TODO-131: NA KK pair differences gave
    // an all-zero BRT null). Refuse it instead. Callers inside OpenMP regions
    // (compute_robust_rand_bootstrap_parallel_cpp) must pre-check and skip, since
    // an exception escaping a parallel region terminates the process.
    if (!X.allFinite() || !y.allFinite()) {
        throw std::invalid_argument("fast_robust_regression: X and y must be finite (non-finite input is nonestimable)");
    }
    require_length(warm_start_beta, p, "warm_start_beta");
    require_length(warm_start_weights, n, "warm_start_weights");
    require_length(case_weights, n, "weights");
    const double* cw = nullptr;
    if (case_weights.has_value()) {
        const Eigen::VectorXd& cwv = *case_weights;
        if (!cwv.allFinite() || (n > 0 && cwv.minCoeff() < 0.0) || !(cwv.sum() > 0.0)) {
            throw std::invalid_argument("weights must be finite and nonnegative with a positive sum");
        }
        if ((cwv.array() != 1.0).any()) cw = cwv.data();
    }
    require_square_matrix(warm_start_fisher_info, p, "warm_start_fisher_info");
    FixedParamSpec fixed_spec = make_fixed_param_spec(p, fixed_idx, fixed_values);
    const int p_free = fixed_spec.free_idx.size();
    Eigen::MatrixXd X_free(n, p_free);
    for (int j = 0; j < p_free; ++j) X_free.col(j) = X.col(fixed_spec.free_idx[j]);
    Eigen::VectorXd y_adj = y;
    for (int j = 0; j < fixed_spec.fixed_idx.size(); ++j) {
        y_adj.noalias() -= X.col(fixed_spec.fixed_idx[j]) * fixed_spec.fixed_values[j];
    }
    RobustModelResult res;
    res.X_free = X_free;
    int free_variance_j = -1;
    if (variance_j > 0) {
        const int variance_j0 = variance_j - 1;
        for (int jj = 0; jj < fixed_spec.free_idx.size(); ++jj) {
            if (fixed_spec.free_idx[jj] == variance_j0) {
                free_variance_j = jj;
                break;
            }
        }
    }

    // 1. Initial estimate
    Eigen::VectorXd b_free;
    if (warm_start_beta.has_value()) {
        Eigen::VectorXd b_start = apply_fixed_values(*warm_start_beta, fixed_spec);
        b_free = subset_vector(b_start, fixed_spec.free_idx);
    } else if (smart_cold_start) {
        Eigen::ColPivHouseholderQR<Eigen::MatrixXd> qr;
        if (cw == nullptr) {
            qr.compute(X_free);
            b_free = qr.solve(y_adj);
        } else {
            const Eigen::VectorXd sqrt_cw = case_weights->cwiseSqrt();
            qr.compute(sqrt_cw.asDiagonal() * X_free);
            b_free = qr.solve(sqrt_cw.cwiseProduct(y_adj));
        }
        if (!estimate_only && free_variance_j >= 0) {
            Eigen::MatrixXd R = Eigen::MatrixXd::Zero(p_free, p_free);
            R.triangularView<Eigen::Upper>() =
                qr.matrixR().topLeftCorner(p_free, p_free).template triangularView<Eigen::Upper>();
            Eigen::MatrixXd RtR = R.transpose() * R;
            Eigen::VectorXd e_orig = Eigen::VectorXd::Unit(p_free, free_variance_j);
            Eigen::VectorXd e_piv = qr.colsPermutation().transpose() * e_orig;
            Eigen::LDLT<Eigen::MatrixXd> ldlt(RtR);
            if (ldlt.info() == Eigen::Success) {
                Eigen::VectorXd z = ldlt.solve(e_piv);
                if (z.allFinite()) {
                    res.XtX_inv_diag_j = e_piv.dot(z);
                }
            }
        }
    } else {
        b_free = Eigen::VectorXd::Zero(p_free);
    }
    res.b = Eigen::VectorXd::Zero(p);
    for (int j = 0; j < p_free; ++j) res.b[fixed_spec.free_idx[j]] = b_free[j];
    for (int j = 0; j < fixed_spec.fixed_idx.size(); ++j) res.b[fixed_spec.fixed_idx[j]] = fixed_spec.fixed_values[j];

    Eigen::VectorXd r = y - X * res.b;

    // 1b. "MM": replace the start by the S-estimate and take its scale (see
    // edi_fast_s above): the fast-S elemental search, with the warm start, or
    // else the least-squares fit (smart_cold_start), as one more candidate
    // start. Only when X_free has no elemental
    // set and no usable start (rank deficient, or n <= p) does this fall
    // through to the start's MAD below; the WLS step then fails as well.
    bool have_s_scale = false;
    double s_scale_value = std::numeric_limits<double>::quiet_NaN();
    if (method == "MM" && scale_est < 0) {
        std::vector<Eigen::VectorXd> extra_starts;
        if (warm_start_beta.has_value() || smart_cold_start) extra_starts.push_back(b_free);
        edi_fast_s::SEstimate s_fit = edi_fast_s::fast_s_estimate(X_free, y_adj, extra_starts, edi_fast_s::kS_nsamp, cw);
        if (s_fit.ok) {
            b_free = s_fit.b;
            for (int j = 0; j < p_free; ++j) res.b[fixed_spec.free_idx[j]] = b_free[j];
            r = y - X * res.b;
            s_scale_value = s_fit.scale;
            have_s_scale = true;
        }
    }

    // 2. Scale estimation. "M": MAD of residuals, median(|r|) / 0.6745, as
    // MASS::rlm, re-estimated from the current residuals at the top of every IRLS
    // iteration, exactly like MASS::rlm(method = "M", scale.est = "MAD"). "MM":
    // the S scale from step 1b, held fixed, as MASS::rlm(method = "MM")
    // (v1.0.6-TODO-15).
    // abs_r is reused by every call (before and inside the IRLS loop) rather than
    // allocated per call (v1.0.7-TODO-268); every element is overwritten first.
    std::vector<double> abs_r(cw == nullptr ? n : 0);
    std::vector<std::pair<double, double>> abs_r_cw;  // weighted_mad() storage, sized once
    if (cw != nullptr) abs_r_cw.reserve(static_cast<std::size_t>(n));
    auto mad_scale = [n, cw, &abs_r, &abs_r_cw](const Eigen::VectorXd& resid) {
        if (cw != nullptr) return edi_fast_s::weighted_mad(resid, cw, abs_r_cw);
        for (int i = 0; i < n; ++i) abs_r[i] = std::abs(resid[i]);
        double median_abs_r;
        if (n < 512) {
            // Full sorting is faster for small vectors because selection has higher fixed overhead.
            std::sort(abs_r.begin(), abs_r.end());
            median_abs_r = (n % 2 == 0) ? (abs_r[n / 2 - 1] + abs_r[n / 2]) / 2.0 : abs_r[n / 2];
        } else {
            const auto upper_mid = abs_r.begin() + n / 2;
            std::nth_element(abs_r.begin(), upper_mid, abs_r.end());
            median_abs_r = *upper_mid;
            if (n % 2 == 0) {
                const double lower_mid = *std::max_element(abs_r.begin(), upper_mid);
                median_abs_r = (lower_mid + median_abs_r) / 2.0;
            }
        }
        return median_abs_r / 0.6745;
    };
    const bool update_scale_each_iter = (method == "M") && (scale_est < 0);
    if (have_s_scale) {
        res.scale = s_scale_value;
    } else if (scale_est < 0) {
        res.scale = mad_scale(r);
    } else {
        res.scale = scale_est;
    }

    // "MM" (fixed scale) floors the scale so the weights never divide by zero.
    // "M" leaves the start scale unclamped so the exact-fit stop at the top of
    // iteration 1 can fire: with a start whose MAD is 0, MASS::rlm returns the
    // start and reports convergence, and so must this loop (v1.0.6-TODO-172).
    // A tiny positive MAD is used as is, as rlm does and as later iterations do.
    if (!update_scale_each_iter && res.scale < 1e-10) res.scale = 1e-10;

    // 3. IRLS loop
    res.w = Eigen::VectorXd::Ones(n);
    if (cw != nullptr) res.w = *case_weights;
    Eigen::VectorXd b_old = b_free;
    bool numerical_failure = false;
    // Hoisted out of the loop (was loop-local) so the last iteration's value
    // survives to the fallback-eigenvalue diagnostic after the loop
    // (optimizer_diagnostics_report.md TODO-1).
    Eigen::MatrixXd XtWX;
    // Workspace reused across IRLS iterations (v1.0.7-TODO-268): the weighted
    // crossproduct's column buffer, the right-hand side and its weighted response,
    // the LDLT factorization and the previous residuals ("M" only). XtWX stays
    // empty until the first WLS step so the exact-fit check below still sees it.
    Eigen::VectorXd wXj(n);
    Eigen::VectorXd wy(n);
    Eigen::VectorXd XtWy(p_free);
    Eigen::LDLT<Eigen::MatrixXd> ldlt(p_free);
    Eigen::VectorXd r_old;
    if (update_scale_each_iter) r_old.resize(n);

    for (int iter = 1; iter <= maxit; ++iter) {
        edi_check_R_user_interrupt_every(iter);
        res.num_iter = iter;
        if (update_scale_each_iter && iter > 1) {
            res.scale = mad_scale(r);
        }
        if (update_scale_each_iter && res.scale <= 0.0) {
            // Exact fit (MAD 0): MASS::rlm stops here, returns the current
            // coefficients and reports convergence. At iteration 1 no WLS step
            // has run yet, so the information matrix is built from the current
            // weights (all 1, as rlm's returned w) (v1.0.6-TODO-172).
            res.scale = 1e-10;
            res.converged = true;
            if (!estimate_only) {
                if (XtWX.rows() == 0) XtWX = weighted_crossprod(X_free, res.w);
                res.XtWX = expand_free_covariance(p, fixed_spec, XtWX, false);
            }
            break;
        }
        
        // Update weights
        if (iter == 1 && warm_start_weights.has_value()) {
            const Eigen::VectorXd& ww = *warm_start_weights;
            if (ww.size() != n) throw std::invalid_argument("warm_start_weights must have length equal to nrow(X)");
            res.w = ww;
        } else {
            // Fused, allocation-free weight update (same per-element arithmetic
            // as the former u / abs_u / tmp array temporaries).
            const double scale_i = res.scale;
            const double* rp = r.data();
            double* wp = res.w.data();
            if (method == "M") {
                for (int i = 0; i < n; ++i) {
                    const double abs_u = std::abs(rp[i] / scale_i);
                    wp[i] = (abs_u <= c) ? 1.0 : c / abs_u;
                }
            } else {
                for (int i = 0; i < n; ++i) {
                    const double u = rp[i] / scale_i;
                    const double us = u / c_bisquare;
                    const double t = 1.0 - us * us;
                    wp[i] = (std::abs(u) <= c_bisquare) ? t * t : 0.0;
                }
            }
        }

        if (cw != nullptr) res.w.array() *= case_weights->array();

        // Solve Weighted Least Squares
        if (iter == 1 && warm_start_fisher_info.has_value()) {
            const Eigen::MatrixXd& info_full = *warm_start_fisher_info;
            if (info_full.rows() != p || info_full.cols() != p) throw std::invalid_argument("warm_start_fisher_info must be a p x p matrix");
            XtWX = subset_matrix(info_full, fixed_spec.free_idx, fixed_spec.free_idx);
        } else {
            weighted_crossprod_colmajor_into(X_free, res.w, XtWX, wXj);
        }
        // The column-major branch of weighted_crossprod_rhs(), into reused storage.
        wy.noalias() = res.w.cwiseProduct(y_adj);
        XtWy.noalias() = X_free.transpose() * wy;

        ldlt.compute(XtWX);
        if (ldlt.info() != Eigen::Success) { numerical_failure = true; break; } // Numerical failure

        b_free = ldlt.solve(XtWy);
        for (int j = 0; j < p_free; ++j) res.b[fixed_spec.free_idx[j]] = b_free[j];
        if (update_scale_each_iter) r_old.swap(r);
        r.noalias() = y - X * res.b;

        // Check convergence. "M" uses MASS::rlm's test.vec = "resid" criterion
        // (relative change in the residual vector <= tol, rlm's `acc`), so that
        // with the same start, scale update and tolerance it stops on the same
        // iteration as rlm (v1.0.6-TODO-15); "MM" keeps the relative
        // coefficient-change criterion.
        const bool conv_now = update_scale_each_iter
            ? std::sqrt((r_old - r).squaredNorm() / std::max(1e-20, r_old.squaredNorm())) <= tol
            : (b_free - b_old).norm() / (b_free.norm() + 1e-10) < tol;
        if (conv_now) {
            res.converged = true;
            if (!estimate_only) res.XtWX = expand_free_covariance(p, fixed_spec, XtWX, false);
            break;
        }
        b_old = b_free;
    }

    // NOT redefined to gradient-norm-based (optimizer_diagnostics_report.md
    // TODO-4): this IRLS loop is a fixed-point iteration on reweighted least
    // squares, not a gradient-based optimizer. Its stopping rules are "M": the
    // exact-fit stop (MAD scale 0) or MASS::rlm's relative residual-vector
    // change <= tol; "MM": relative coefficient change < tol. There is no
    // already-computed M-estimator score/gradient here to reuse "for free"
    // (TODO-1's threading principle), and fabricating one would be new
    // computation, not a diagnostics-layer exposure. `hit_iteration_cap` is
    // still meaningful without touching `converged`'s definition: TRUE iff the
    // loop ran out of `maxit` iterations without either converging (by any
    // rule above) or hitting the numerical-failure exit above.
    res.hit_iteration_cap = !res.converged && !numerical_failure;
    // Reuses XtWX (free-parameter-space, last iteration's value) -- no new
    // computation. Independent of the convergence-criterion decision above:
    // this diagnostic only needs a curvature/information matrix, which XtWX
    // legitimately is regardless of what stopping rule produced it
    // (optimizer_diagnostics_report.md TODO-1).

    return res;
}

// The unweighted fit, under the signature the other callers and the Python binding use.
RobustModelResult fast_robust_regression_internal(
    const Eigen::Ref<const Eigen::MatrixXd>& X,
    const Eigen::Ref<const Eigen::VectorXd>& y,
    std::optional<Eigen::VectorXd> warm_start_beta = std::nullopt,
    bool smart_cold_start = true,
    std::string method = "MM",
    double c = 1.345, // Huber constant
    double c_bisquare = 4.685, // Bisquare constant
    int maxit = 50,
    double tol = 1e-7,
    double scale_est = -1.0, // If negative, compute MAD
    std::optional<Eigen::VectorXi> fixed_idx = std::nullopt,
    std::optional<Eigen::VectorXd> fixed_values = std::nullopt,
    std::optional<Eigen::VectorXd> warm_start_weights = std::nullopt,
    std::optional<Eigen::MatrixXd> warm_start_fisher_info = std::nullopt,
    bool estimate_only = false,
    int variance_j = 0
) {
    return fast_robust_regression_case_weighted_internal(
        X, y, std::nullopt, std::move(warm_start_beta), smart_cold_start, std::move(method), c, c_bisquare,
        maxit, tol, scale_est, std::move(fixed_idx), std::move(fixed_values), std::move(warm_start_weights),
        std::move(warm_start_fisher_info), estimate_only, variance_j);
}

// Post-fit pieces of the R export fast_robust_regression_cpp that are not
// estimate_only: fills res.XtWX when the IRLS loop stopped before building it,
// and returns the sandwich variance of coefficient j (1-based), or nullopt
// (R: NA) when j indexes a fixed coefficient or the fit neither converged nor
// exhausted maxit. Shared with the Python binding
// (python/cpp/bindings_continuous.cpp) so both return the same ssq_b_j and
// fisher_information (audit decision rpy-parity-dd699435e).
std::optional<double> fast_robust_regression_ssq_b_j_internal(
    RobustModelResult& res,
    const Eigen::Ref<const Eigen::MatrixXd>& X,
    const Eigen::Ref<const Eigen::VectorXd>& y_vec,
    const std::string& method,
    double c,
    int j,
    int maxit,
    const FixedParamSpec& fixed_spec
) {
    if (!res.converged && res.XtWX.rows() == 0) {
        Eigen::MatrixXd XtWX_free = weighted_crossprod(res.X_free, res.w);
        res.XtWX = expand_free_covariance(X.cols(), fixed_spec, XtWX_free, false);
    }

    int n = X.rows();
    int p = X.cols();
    Eigen::VectorXd r = y_vec - X * res.b;
    
    std::optional<double> ssq_j;
    if (res.converged || res.num_iter == maxit) {
        Eigen::VectorXd psi_r(n);
        Eigen::ArrayXd psi_prime(n);
        const Eigen::ArrayXd u = r.array() / res.scale;
        if (method == "M") {
            const Eigen::ArrayXd abs_u = u.abs();
            const Eigen::ArrayXd sign_u = (u > 0.0).select(
                Eigen::ArrayXd::Ones(n),
                -Eigen::ArrayXd::Ones(n)
            );
            psi_r = (abs_u <= c).select(r.array(), c * res.scale * sign_u).matrix();
            psi_prime = (abs_u <= c).template cast<double>();
        } else {
            const double c_b = 4.685;
            const Eigen::ArrayXd abs_u = u.abs();
            const Eigen::ArrayXd u_scaled_sq = (u / c_b).square();
            const Eigen::ArrayXd tmp = 1.0 - u_scaled_sq;
            psi_r = (abs_u <= c_b).select(r.array() * tmp.square(), 0.0).matrix();
            psi_prime = (abs_u <= c_b).select(tmp * (1.0 - 5.0 * u_scaled_sq), 0.0);
        }
        
        double m = psi_prime.sum() / n;
        // Huber's (1981) small-sample correction kappa = 1 + p Var(psi') / (n mean(psi')^2),
        // as MASS:::summary.rlm applies it (Var with denominator n - 1). Without it the
        // SE was low by the factor 1 / kappa and the KK IVWC inverse-variance weights
        // disagreed with the MASS::rlm path (v1.0.6-TODO-15).
        const double p_free_d = double(fixed_spec.free_idx.size());
        const double var_psi_prime = (n > 1) ? (psi_prime - m).square().sum() / double(n - 1) : 0.0;
        const double kappa = 1.0 + p_free_d * var_psi_prime / (double(n) * m * m);
        double sum_psi_sq = psi_r.squaredNorm();
        double factor = (n / (double(n - fixed_spec.free_idx.size()))) * sum_psi_sq / (n * m * m) * kappa * kappa;

        if (j > 0 && j <= p) {
            const int j0 = j - 1;
            int free_j = -1;
            for (int jj = 0; jj < fixed_spec.free_idx.size(); ++jj) {
                if (fixed_spec.free_idx[jj] == j0) {
                    free_j = jj;
                    break;
                }
            }
            if (free_j >= 0) {
                double inv_diag = res.XtX_inv_diag_j;
                if (!std::isfinite(inv_diag)) {
                    Eigen::MatrixXd XtX = symmetric_crossprod(res.X_free);
                    inv_diag = compute_diagonal_inverse_entry(XtX, free_j + 1);
                }
                if (std::isfinite(inv_diag)) {
                    ssq_j = factor * inv_diag;
                }
            }
        }
    }

    return ssq_j;
}

// The same variance with case weights (v1.0.7-TODO-184): summary.rlm()'s formula for wt.method = "case", every
// sum weighted and n = sum(weights). Called only with weights that are not all 1.
static std::optional<double> robust_regression_case_weighted_ssq_b_j(
    RobustModelResult& res,
    const Eigen::Ref<const Eigen::MatrixXd>& X,
    const Eigen::Ref<const Eigen::VectorXd>& y_vec,
    const Eigen::VectorXd& cw,
    const std::string& method,
    double c,
    int j,
    int maxit,
    const FixedParamSpec& fixed_spec
) {
    if (!res.converged && res.XtWX.rows() == 0) {
        res.XtWX = expand_free_covariance(X.cols(), fixed_spec, weighted_crossprod(res.X_free, res.w), false);
    }
    if (!res.converged && res.num_iter != maxit) return std::nullopt;
    int free_j = -1;
    for (int jj = 0; jj < fixed_spec.free_idx.size(); ++jj) {
        if (fixed_spec.free_idx[jj] == j - 1) { free_j = jj; break; }
    }
    if (free_j < 0) return std::nullopt;
    const Eigen::VectorXd r = y_vec - X * res.b;
    const double c_b = 4.685;
    double nn = 0.0, m1 = 0.0, m2 = 0.0, sum_psi_sq = 0.0;
    for (Eigen::Index i = 0; i < r.size(); ++i) {
        const double u = r[i] / res.scale;
        const double abs_u = std::abs(u);
        double w, psi_prime;
        if (method == "M") {
            w = (abs_u <= c) ? 1.0 : c / abs_u;
            psi_prime = (abs_u <= c) ? 1.0 : 0.0;
        } else {
            const double us2 = (u / c_b) * (u / c_b);
            const double tmp = 1.0 - us2;
            w = (abs_u <= c_b) ? tmp * tmp : 0.0;
            psi_prime = (abs_u <= c_b) ? tmp * (1.0 - 5.0 * us2) : 0.0;
        }
        const double psi_r = w * r[i];
        nn += cw[i];
        m1 += cw[i] * psi_prime;
        m2 += cw[i] * psi_prime * psi_prime;
        sum_psi_sq += cw[i] * psi_r * psi_r;
    }
    const double p_free = double(fixed_spec.free_idx.size());
    if (!(nn > p_free) || !(nn > 1.0)) return std::nullopt;
    const double mn = m1 / nn;
    const double kappa = 1.0 + p_free * (m2 - m1 * m1 / nn) / (nn - 1.0) / (nn * mn * mn);
    const double factor = sum_psi_sq / (nn - p_free) * kappa * kappa / (mn * mn);
    double inv_diag = res.XtX_inv_diag_j;   // of X' diag(cw) X here
    if (!std::isfinite(inv_diag)) {
        inv_diag = compute_diagonal_inverse_entry(weighted_crossprod(res.X_free, cw), free_j + 1);
    }
    if (!std::isfinite(inv_diag)) return std::nullopt;
    return factor * inv_diag;
}

// v1.1.0-TODO-300 (randomization_score_statistic_all_classes.md TODO-3): per-unit scores of the treatment
// coefficient of the M / "MM" regression at the null fit, for the score randomization statistic
// T(w) = sum_i w_i r_i. X_null is the design with the treatment column removed (for the KK one-likelihood class the
// stacked null design of kk_stacked_null_design_cpp()); it is reduced to independent columns first. The null fit is
// fast_robust_regression_internal() on X_null, cold, exactly as the class's own fit: "M" from the least-squares start
// with the MAD scale re-estimated every iteration; "MM" from the fast-S search with the S scale held fixed. The
// estimating equation of beta_T is sum_i w_i psi(e_i / s) / s = 0, so with s the null fit's scale (a constant for
// every redraw) r_i = psi(e_i / s): Huber psi (c = 1.345) for "M", Tukey bisquare psi (c = 4.685) for "MM". A scale
// of 0 (exact fit) uses the kernel's floor s = 1e-10, as the class's fit does.
edi::ResultMap robust_null_unit_scores_internal(const Eigen::Ref<const Eigen::MatrixXd>& X_null,
                                                const Eigen::Ref<const Eigen::VectorXd>& y,
                                                const std::string& method = "MM",
                                                int maxit = 50,
                                                double tol = 1e-7) {
    if (method != "M" && method != "MM")
        throw std::invalid_argument("robust_null_unit_scores: method must be \"M\" or \"MM\"");
    if (X_null.rows() != y.size())
        throw std::invalid_argument("robust_null_unit_scores: X_null and y must have the same number of rows");
    if (!X_null.allFinite() || !y.allFinite())
        throw std::invalid_argument("robust_null_unit_scores: X_null and y must be finite");
    if (maxit < 1) throw std::invalid_argument("robust_null_unit_scores: maxit must be positive");
    const double c_huber = 1.345;
    const double c_bisquare = 4.685;
    const std::vector<int> keep = edi_rand_score::independent_columns(X_null);
    Eigen::VectorXd e;
    double scale;
    bool converged;
    int num_iter = 0;
    if (keep.empty()) {
        e = y;
        scale = edi_rand_score::mad_scale(e);
        converged = true;
    } else {
        const Eigen::MatrixXd Xk = edi_rand_score::select_columns(X_null, keep);
        RobustModelResult fit = fast_robust_regression_internal(Xk, y, std::nullopt, true, method, c_huber, c_bisquare,
            maxit, tol, -1.0, std::nullopt, std::nullopt, std::nullopt, std::nullopt, true, 0);
        e = y - Xk * fit.b;
        scale = fit.scale;
        converged = fit.converged;
        num_iter = fit.num_iter;
    }
    if (!(scale > 1e-10) || !std::isfinite(scale)) scale = 1e-10;
    const int n = static_cast<int>(y.size());
    Eigen::VectorXd r(n);
    for (int i = 0; i < n; ++i) {
        const double u = e[i] / scale;
        r[i] = (method == "M") ? edi_rand_score::huber_psi(u, c_huber) : edi_rand_score::bisquare_psi(u, c_bisquare);
    }
    return edi::ResultMap()
        .set("unit_scores", r)
        .set("residuals", e)
        .set("scale", scale)
        .set("converged", converged)
        .set("num_iter", num_iter)
        .set("rank", static_cast<int>(keep.size()));
}

// v1.1.0-TODO-294 (hc_sandwich_standard_errors_all_classes.md, plan TODO-19): the M-estimator `sandwich_parts`
// of a robust-regression fit, evaluated at the returned coefficients b and the returned scale s (the "Common C++
// contract" of that plan; the shared engine robust_sandwich_engine.h takes `scores` and `bread`).
//
// psi is the one the fit used: Huber, psi(u) = max(-c, min(c, u)), psi'(u) = 1{|u| <= c}, c = `c_huber`
// (default 1.345), for method "M"; Tukey bisquare, psi(u) = u (1 - (u / c)^2)^2 on |u| <= c (else 0),
// psi'(u) = (1 - t)(1 - 5t), t = (u / c)^2, on t < 1 (else 0), c = `c_bisquare` (4.685), for "MM". These are
// MASS::psi.huber / MASS::psi.bisquare (MASS's psi(u) returns the weight psi(u) / u; deriv = 1 gives psi').
// The scale s is held at its estimate (not a parameter): for "M" the normalized MAD median|r| / 0.6745 computed
// at the top of the last IRLS iteration, for "MM" the S scale (both are what MASS::rlm returns as `s`).
//
// The estimating equation is sum_i x_i psi(r_i / s) = 0, r_i = y_i - x_i'b, so
//   scores       n x k, row i = x_i psi(r_i / s)        (= sandwich::estfun(MASS::rlm fit))
//   information  k x k, X' diag(psi'(r_i / s)) X / s     (minus the Jacobian of the estimating equation in b)
//   bread        information^-1 = s (X' diag(psi') X)^-1 (covariance_from_information: LDLT, pseudo-inverse
//                when singular)
// over the free columns `param_idx` (all columns unless the fit fixed some). HC0 = bread (scores' scores) bread
// is then the Huber (1967) M-estimator sandwich with the scale held fixed:
//   s^2 (X' D X)^-1 (sum_i psi(r_i / s)^2 x_i x_i') (X' D X)^-1,  D = diag(psi'(r_i / s)).
// It does not include the scale-estimation term (which vanishes asymptotically under symmetric errors); this is
// the convention of sandwich::sandwich(MASS::rlm fit). sandwich 3.1.1's bread.rlm uses |psi'| instead of psi'
// (it forms the bread from sqrt(|psi'|) x_i rows); for Huber psi' is 0 / 1 so the two agree exactly, for the
// bisquare they differ whenever some |r_i / s| lies in the descending zone (c / sqrt(5), c), where psi' < 0.
// `bread` is the M-estimator bread with the signed psi'; `bread_abs_psi_prime` = s (X' diag(|psi'|) X)^-1 is
// sandwich's version, so either convention can be read without recomputation. This is not MASS's own
// summary.rlm variance (Huber's kappa-corrected formula, the fit's ssq_b_j). There is no hat matrix (no Xw):
// the engine refuses HC2-HC5 on these parts (tier 3: HC0, HC1, CR0, CR1).
edi::ResultMap robust_regression_sandwich_parts(const Eigen::Ref<const Eigen::MatrixXd>& X,
                                                const Eigen::Ref<const Eigen::VectorXd>& y,
                                                const Eigen::VectorXd& b,
                                                double scale,
                                                const std::string& method,
                                                double c_huber,
                                                double c_bisquare,
                                                const Eigen::VectorXi& free_idx) {
    const int n = static_cast<int>(X.rows());
    const int k = static_cast<int>(free_idx.size());
    Eigen::MatrixXd X_free(n, k);
    Eigen::VectorXd param_idx(k);
    for (int j = 0; j < k; ++j) {
        X_free.col(j) = X.col(free_idx[j]);
        param_idx[j] = static_cast<double>(free_idx[j] + 1);
    }
    const Eigen::VectorXd r = y - X * b;
    Eigen::VectorXd u(n), psi(n), psi_prime(n);
    const bool huber = (method == "M");
    const double c = huber ? c_huber : c_bisquare;
    for (int i = 0; i < n; ++i) {
        const double ui = r[i] / scale;
        u[i] = ui;
        if (huber) {
            psi[i] = std::max(-c, std::min(c, ui));
            psi_prime[i] = (std::abs(ui) <= c) ? 1.0 : 0.0;
        } else {
            const double t = (ui / c) * (ui / c);
            psi[i] = (t < 1.0) ? ui * (1.0 - t) * (1.0 - t) : 0.0;
            psi_prime[i] = (t < 1.0) ? (1.0 - t) * (1.0 - 5.0 * t) : 0.0;
        }
    }
    const Eigen::MatrixXd scores = psi.asDiagonal() * X_free;
    const Eigen::MatrixXd information = X_free.transpose() * psi_prime.asDiagonal() * X_free / scale;
    const Eigen::MatrixXd information_abs = X_free.transpose() * psi_prime.cwiseAbs().asDiagonal() * X_free / scale;
    return edi::ResultMap()
        .set("method", method)
        .set("psi_function", std::string(huber ? "huber" : "bisquare"))
        .set("tuning_constant", c)
        .set("scale", scale)
        .set("X", Eigen::MatrixXd(X))
        .set("param_idx", param_idx)
        .set("residuals", r)
        .set("u", u)
        .set("psi", psi)
        .set("psi_prime", psi_prime)
        .set("scores", scores)
        .set("information", information)
        .set("bread", covariance_from_information(information))
        .set("bread_abs_psi_prime", covariance_from_information(information_abs));
}

#ifndef EDI_CORE_ONLY
//' Fast Robust (M/MM-Estimator) Linear Regression (C++)
//'
//' Fits a robust linear regression by iteratively reweighted least squares (IRLS),
//' minimizing \eqn{\sum_i \rho(r_i / \hat\sigma)} for residuals \eqn{r_i = y_i -
//' x_i^\top\beta} and a robustness scale \eqn{\hat\sigma}, rather than
//' ordinary least squares' \eqn{\sum_i r_i^2}. \code{method = "M"} uses \strong{Huber's}
//' weight function \eqn{w(u) = 1} for \eqn{|u| \le c} and \eqn{w(u) = c/|u|}
//' otherwise (\code{c}, default 1.345, tuned for 95\% efficiency under normality),
//' with the scale the normalized median absolute deviation of the current residuals,
//' \eqn{\hat\sigma = \mathrm{median}(|r_i|) / 0.6745}, re-estimated at the start of
//' every IRLS iteration; convergence is declared when the relative change in the
//' residual vector, \eqn{\|r_{old} - r\| / \|r_{old}\|}, is at most \code{tol}. This is
//' exactly \code{MASS::rlm(method = "M", scale.est = "MAD", test.vec = "resid")}, with
//' \code{tol} playing the role of \code{acc}.
//'
//' \code{method = "MM"} (the default; any other value is an error) is Yohai's (1987)
//' high-breakdown MM-estimator, the estimator \code{MASS::rlm(method = "MM")} computes.
//' Step 1 is an S-estimate of regression with Tukey's bisquare \eqn{\rho} at
//' \eqn{k_0 = 1.548} and breakdown point 0.5: the \eqn{\beta} minimizing the scale
//' \eqn{s} that solves \eqn{\sum_i \chi(r_i / s) = (n - p)/2}, with
//' \eqn{\chi(u) = \min(1, 3t - 3t^2 + t^3)}, \eqn{t = (u / k_0)^2} (the scale equation
//' of \code{MASS::lqs(method = "S")}). Step 2 is bisquare IRLS,
//' \eqn{w(u) = (1 - (u/c_b)^2)^2} for \eqn{|u| \le c_b} and \eqn{0} otherwise, with
//' \eqn{c_b = 4.685} (95\% efficiency under normality; hardcoded here, though the
//' internal fitter accepts it), started at the S coefficients with the scale held fixed
//' at the S scale; convergence is declared when the relative change in \eqn{\beta}
//' falls below \code{tol}. The S-estimate is found by the fast-S algorithm
//' (Salibian-Barrera and Yohai 2006): 500 elemental starts, each concentrated by two
//' reweighting steps, the five best refined to convergence, the smallest scale kept.
//' The elemental sets come from a private random stream with a fixed seed, so the
//' result is reproducible: it does not use or change R's random number stream and does
//' not depend on the number of threads. \code{MASS::lqs} draws its elemental sets
//' from R's random number stream, so the two backends agree up to the randomness of
//' that search (typically to about \eqn{10^{-6}} relative on data with a clear S
//' minimum), not to rounding. The returned \code{scale} is the S scale.
//'
//' Each IRLS iteration re-weights and re-solves the weighted normal equations
//' \eqn{X^\top W X\, \beta = X^\top W y} via \code{Eigen::LDLT}. Column 1 of a real
//' design typically holds the intercept, but no columns are treated specially except
//' via \code{fixed_idx}.
//'
//' @section Fixed parameters, warm starts:
//' \code{fixed_idx} and \code{fixed_values} optionally hold a subset of coefficients
//' fixed at caller-supplied constant values (subtracted out of \code{y} as an
//' offset) rather than estimated. \code{warm_start_beta} supplies a starting
//' coefficient vector directly; otherwise, if \code{smart_cold_start = TRUE} (the
//' default), an ordinary QR least-squares fit seeds the start (and, when variance
//' will later be requested via \code{j}, also caches the QR-based \eqn{[(X^\top
//' X)^{-1}]_{jj}} entry for reuse in the variance formula below). For \code{"MM"}
//' without \code{warm_start_beta} the start is the S-estimate of the full elemental
//' search (the least-squares fit, when \code{smart_cold_start = TRUE}, is one more
//' candidate start in it). \code{warm_start_beta} is likewise one more candidate in
//' the same full search, never a replacement for it: the S objective has many local
//' minima, and a search started from the warm start alone can stop in one of them, so
//' a warm start does not change the \code{"MM"} estimate (beyond a rare tie between
//' minima) and does not make it cheaper. \code{warm_start_weights}
//' seeds the IRLS weights for the first iteration only (skipping that iteration's
//' Huber/bisquare weight computation); \code{warm_start_fisher_info} similarly seeds
//' the first iteration's \eqn{X^\top W X} curvature matrix.
//'
//' @param X A numeric matrix of predictors.
//' @param y A numeric vector of responses.
//' @param warm_start_beta Optional starting values for coefficients. If provided, \code{smart_cold_start} is ignored.
//' @param smart_cold_start Logical. If \code{TRUE} (the default) and no \code{warm_start_beta}
//'   is supplied, use an OLS (QR) initial guess; see the section "Fixed parameters, warm starts".
//' @param method Robust estimation method: \code{"M"} for Huber weighting with a MAD
//'   scale, \code{"MM"} (the default) for the MM-estimator (S-estimate start and scale,
//'   then Tukey bisquare weighting); any other value is an error; see the Description.
//' @param j 1-based index of the coefficient whose asymptotic variance to return in \code{ssq_b_j}.
//' @param c Huber tuning constant (default 1.345; only used when \code{method = "M"}).
//' @param maxit Maximum number of IRLS iterations.
//' @param tol Convergence tolerance: relative residual change for \code{"M"} (as
//'   \code{MASS::rlm}'s \code{acc}), relative coefficient change for \code{"MM"}.
//' @param fixed_idx Optional indices of fixed parameters.
//' @param fixed_values Optional values for fixed parameters.
//' @param warm_start_weights Optional initial working weights for the first IRLS iteration.
//' @param warm_start_fisher_info Optional initial curvature (\eqn{X^\top W X}) matrix for the first IRLS iteration.
//' @param estimate_only If \code{TRUE}, skip the post-fit asymptotic-variance computation
//'   and return only \code{coefficients}, \code{scale}, \code{converged}, and \code{num_iter} (plus diagnostics).
//' @param weights Optional nonnegative case weights, one per row: row \eqn{i} counts
//'   \code{weights[i]} times, as that many copies of it would (\code{MASS::rlm}'s
//'   \code{wt.method = "case"}). For \code{"MM"} the S-estimate is weighted too, which
//'   \code{MASS::rlm} does not do. \code{ssq_b_j} is then \code{summary.rlm}'s
//'   case-weight variance with \eqn{n} the sum of the weights. \code{NULL} (default) or
//'   all ones: the unweighted fit.
//'
//' @return If \code{estimate_only = TRUE}: a list with \code{coefficients}, \code{scale}
//'   (the robustness scale \eqn{\hat\sigma} used in the last iteration: the MAD for
//'   \code{"M"}, the S scale for \code{"MM"}), \code{converged}, \code{num_iter}.
//'   Otherwise, additionally: \code{ssq_b_j} and \code{fisher_information} (the final IRLS
//'   \eqn{X^\top W X} curvature matrix). \code{ssq_b_j} is computed only if the fit converged
//'   or ran the full \code{maxit} iterations, as the standard M-estimator asymptotic variance
//'   \eqn{\widehat{\mathrm{Var}}(\hat\beta_j) = \kappa^2 \left(\frac{n}{n-p}\right) \frac{\sum_i
//'   \psi(r_i)^2}{n\,\bar\psi'^2} \, [(X^\top X)^{-1}]_{jj}}, where \eqn{\psi} is the
//'   derivative of \eqn{\rho} (i.e. \eqn{\psi(r) = w(r/\hat\sigma)\,r}), \eqn{\bar\psi'} is
//'   the mean of \eqn{\psi'} across observations and \eqn{\kappa = 1 + p\,\mathrm{Var}(\psi') /
//'   (n\,\bar\psi'^2)} is Huber's (1981) small-sample correction, the same formula as
//'   \code{summary(MASS::rlm(...))} (default \code{method = "XtX"}), evaluated at the
//'   returned scale (for \code{"MM"} the S scale, as \code{summary.rlm} uses
//'   \code{object$s}); \code{NA} if \code{j} indexes a fixed
//'   coefficient or the fit neither converged nor exhausted \code{maxit}.
//'   Also \code{sandwich_parts}, the pieces of the M-estimator sandwich at the returned
//'   coefficients and scale \eqn{\hat\sigma} (held fixed): \code{scores}, the
//'   \eqn{n \times k} matrix with rows \eqn{x_i \psi(r_i/\hat\sigma)} (as
//'   \code{sandwich::estfun} on the matching \code{MASS::rlm} fit); \code{information},
//'   \eqn{X^\top \mathrm{diag}(\psi'(r_i/\hat\sigma)) X / \hat\sigma}; \code{bread}, its
//'   inverse; \code{bread_abs_psi_prime}, the same with \eqn{|\psi'|} (the form
//'   \code{sandwich::bread} uses, identical for Huber); and \code{psi}, \code{psi_prime},
//'   \code{u} (\eqn{r_i/\hat\sigma}), \code{residuals}, \code{X}, \code{param_idx} (the
//'   free columns covered), \code{method}, \code{psi_function}, \code{tuning_constant},
//'   \code{scale}. \code{bread} times the crossproduct of \code{scores} times \code{bread}
//'   is the heteroskedasticity-robust (HC0) M-estimator variance with the scale held fixed.
//'   \code{sandwich_parts} is not returned with \code{weights} other than all ones.
//' @export
//' @keywords internal
// [[Rcpp::export]]
List fast_robust_regression_cpp(
    const Eigen::Map<Eigen::MatrixXd>& X,
    SEXP y,
    Nullable<NumericVector> warm_start_beta = R_NilValue,
    bool smart_cold_start = true,
    std::string method = "MM",
    int j = 2,
    double c = 1.345,
    int maxit = 50,
    double tol = 1e-7,
    Rcpp::Nullable<Rcpp::IntegerVector> fixed_idx = R_NilValue,
    Rcpp::Nullable<Rcpp::NumericVector> fixed_values = R_NilValue,
    Rcpp::Nullable<Rcpp::NumericVector> warm_start_weights = R_NilValue,
    Rcpp::Nullable<Rcpp::NumericMatrix> warm_start_fisher_info = R_NilValue,
    bool estimate_only = false,
    Rcpp::Nullable<Rcpp::NumericVector> weights = R_NilValue
) {
    NumericVector y_r(y);
    Eigen::Map<const Eigen::VectorXd> y_vec(y_r.begin(), y_r.size());

    std::optional<Eigen::VectorXd> case_weights = nullable_to_optional<Eigen::VectorXd>(weights);
    if (case_weights.has_value() && (case_weights->array() == 1.0).all() && case_weights->size() == X.rows()) {
        case_weights = std::nullopt;
    }

    RobustModelResult res = fast_robust_regression_case_weighted_internal(
        X, y_vec, case_weights,
        nullable_to_optional<Eigen::VectorXd>(warm_start_beta),
        smart_cold_start, method, c, 4.685, maxit, tol, -1.0,
        nullable_to_optional<Eigen::VectorXi>(fixed_idx),
        nullable_to_optional<Eigen::VectorXd>(fixed_values),
        nullable_to_optional<Eigen::VectorXd>(warm_start_weights),
        nullable_to_optional<Eigen::MatrixXd>(warm_start_fisher_info),
        estimate_only, j);
    FixedParamSpec fixed_spec = make_fixed_param_spec(
        X.cols(),
        nullable_to_optional<Eigen::VectorXi>(fixed_idx),
        nullable_to_optional<Eigen::VectorXd>(fixed_values));

    if (estimate_only) {
        return edi::to_rcpp_list(edi::ResultMap()
            .set("coefficients", res.b)
            .set("scale", res.scale)
            .set("converged", res.converged)
            .set("num_iter", res.num_iter)
            .set("hit_iteration_cap", res.hit_iteration_cap)
            .set("min_eigenvalue_information", res.min_eigenvalue_information));
    }

    std::optional<double> ssq_j_opt = case_weights.has_value()
        ? robust_regression_case_weighted_ssq_b_j(res, X, y_vec, *case_weights, method, c, j, maxit, fixed_spec)
        : fast_robust_regression_ssq_b_j_internal(res, X, y_vec, method, c, j, maxit, fixed_spec);
    double ssq_j = ssq_j_opt.has_value() ? *ssq_j_opt : NA_REAL;

    List out = edi::to_rcpp_list(edi::ResultMap()
        .set("coefficients", res.b)
        .set("scale", res.scale)
        .set("converged", res.converged)
        .set("num_iter", res.num_iter)
        .set("hit_iteration_cap", res.hit_iteration_cap)
        .set("min_eigenvalue_information", res.min_eigenvalue_information)
        .set("ssq_b_j", ssq_j)
        .set("fisher_information", res.XtWX));
    // v1.1.0-TODO-294 plan TODO-19: the M-estimator sandwich pieces at (b, scale); see
    // robust_regression_sandwich_parts() above for exactly which sandwich they give.
    if (case_weights.has_value()) return out;
    out.push_back(edi::to_rcpp_list(robust_regression_sandwich_parts(
        X, y_vec, res.b, res.scale, method, c, 4.685, fixed_spec.free_idx)), "sandwich_parts");
    return out;
}

// [[Rcpp::export]]
NumericVector compute_robust_rand_bootstrap_parallel_cpp(
    const NumericVector& y0,
    const NumericMatrix& Xc,
    const IntegerMatrix& i_mat,
    const IntegerMatrix& w_mat,
    double delta,
    std::string method,
    Rcpp::Nullable<Rcpp::NumericMatrix> noise_mat,
    int num_cores)
{
    // Validated here, before the OpenMP region: an exception thrown inside a parallel region would terminate R.
    if (method != "M" && method != "MM") {
        Rcpp::stop("method must be \"M\" (Huber) or \"MM\", got \"%s\"", method.c_str());
    }
    const int n      = i_mat.nrow();
    const int nsim   = i_mat.ncol();
    const int n_full = y0.size();
    const int p_cov  = Xc.ncol();
    const int p      = 2 + p_cov;  // intercept + treatment + covariates

    const double* y0_ptr = y0.begin();
    const double* xc_ptr = (p_cov > 0) ? Xc.begin() : nullptr;
    const int*    i_ptr  = i_mat.begin();
    const int*    w_ptr  = w_mat.begin();

    std::vector<double> results(nsim, NA_REAL);
    double* res_ptr = results.data();

    // An empty (0-length) matrix, e.g. matrix(0, 0, 0), is Nullable::isNotNull() == TRUE
    // but has no data: treat it as absent so noise_ptr[b * n + i] is never read OOB.
    NumericMatrix noise_m;
    if (noise_mat.isNotNull()) noise_m = NumericMatrix(noise_mat);
    const bool has_noise = noise_m.size() > 0;
    const double* noise_ptr = has_noise ? noise_m.begin() : nullptr;

#pragma omp parallel if(EDI_KERNEL_NUM_THREADS(num_cores) > 1) num_threads(EDI_KERNEL_NUM_THREADS(num_cores))
    {
        Eigen::VectorXd y_b(n);
        Eigen::MatrixXd X_b(n, p);

#pragma omp for schedule(dynamic)
        for (int b = 0; b < nsim; ++b) {
            const int* ic = i_ptr + (size_t)b * n;
            const int* wc = w_ptr + (size_t)b * n;

            int n_t = 0, n_c = 0;
            for (int i = 0; i < n; ++i) {
                const int r  = ic[i] - 1;
                const int wt = (wc[i] == 1) ? 1 : 0;
                X_b(i, 0) = 1.0;
                X_b(i, 1) = static_cast<double>(wt);
                for (int j = 0; j < p_cov; ++j)
                    X_b(i, j + 2) = xc_ptr[(size_t)j * n_full + r];
                double yv = y0_ptr[r];
                if (has_noise) yv += noise_ptr[(size_t)b * n + i];
                y_b(i) = yv + delta * wt;
                n_t += wt;
                n_c += (1 - wt);
            }
            if (n_t < 2 || n_c < 2) continue;
            // Non-finite resampled responses/covariates: the draw is nonestimable
            // (stays NA). Checked here because the IRLS core now throws on them and
            // must not be entered from inside the parallel region (TODO-131).
            if (!y_b.allFinite() || !X_b.allFinite()) continue;

            RobustModelResult res = fast_robust_regression_internal(
                X_b, y_b,
                std::nullopt, true, method,
                1.345, 4.685, 50, 1e-7, -1.0,
                std::nullopt, std::nullopt,
                std::nullopt, std::nullopt,
                true, 0);
            if (res.b.size() > 1 && std::isfinite(res.b[1]))
                res_ptr[b] = res.b[1];
        }
    }
    return wrap(results);
}

// v1.1.0-TODO-300: thin wrapper of robust_null_unit_scores_internal(): list(unit_scores = psi(e / s), residuals,
// scale (MAD for "M", S scale for "MM"), converged, num_iter, rank).
// [[Rcpp::export]]
List robust_null_unit_scores_cpp(const Rcpp::NumericMatrix& X_null, const Rcpp::NumericVector& y,
                                 std::string method = "MM", int maxit = 50, double tol = 1e-7) {
    Eigen::Map<const Eigen::MatrixXd> map_X(X_null.begin(), X_null.rows(), X_null.cols());
    Eigen::Map<const Eigen::VectorXd> map_y(y.begin(), y.size());
    edi::ResultMap res;
    try {
        res = robust_null_unit_scores_internal(map_X, map_y, method, maxit, tol);
    } catch (const std::exception& e) {
        Rcpp::stop(e.what());
    }
    return edi::to_rcpp_list(res);
}

#endif // EDI_CORE_ONLY
