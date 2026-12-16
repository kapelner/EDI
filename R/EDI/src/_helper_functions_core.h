#ifndef EDI_HELPERS_CORE_H
#define EDI_HELPERS_CORE_H

// Portable (Rcpp/R-free) subset of _helper_functions.h: everything except
// the handful of functions that inherently need Rcpp types (Rcpp::Nullable
// arguments, Rcpp::List return values). _helper_functions.h itself is now a
// thin wrapper that includes this file and adds just those Rcpp-coupled
// pieces back -- see that file for the split rationale.
//
// EDI_CORE_ONLY: defined by a non-R (e.g. future Python/pybind11) build to
// get a genuinely Rcpp/R-free compile of this header, including its own
// BLAS declaration instead of R's R_ext/BLAS.h. Undefined (the default,
// used by the R package build today, via _helper_functions.h) preserves the
// exact existing behavior byte-for-byte -- this branch is not exercised by
// the current build at all.
//
// Internal Rcpp::stop()/R_finite()/NA_REAL uses below were converted to
// throw std::invalid_argument(...)/std::isfinite()/quiet_NaN() unconditionally
// (not behind the EDI_CORE_ONLY guard): this exact substitution was already
// implemented and verified end-to-end for 25 other internal call sites this
// session (see perf_experiments_final.md / python_bindings_package_spec.md
// "Error Handling" -- Rcpp's BEGIN_RCPP/END_RCPP catches std::exception
// identically to Rcpp::exception, and R_finite/std::isfinite and
// NA_REAL/quiet_NaN() are behaviorally identical for every consumer in this
// codebase, verified empirically: R's is.na() returns TRUE for both).

// R's CXXFLAGS includes -UNDEBUG which overrides PKG_CXXFLAGS's -DNDEBUG.
// Source-level #define takes effect after command-line flags, so re-defining
// NDEBUG HERE (before ALL includes) disables C assert() for Eigen/LBFGSpp
// headers. Without this, Eigen's BDCSVD and LBFGSpp line search both fire
// abort() on numerical edge cases, crashing R. Kept here (not just in the
// Rcpp-facing wrapper) since this header can be included on its own.
#ifndef NDEBUG
#define NDEBUG
#endif

#include "fast_gamma_functions.h"
#include "ordinal_fixed_link_helpers.h"
#include "optimization_starts.h"
#include "fast_erfc.h"
#include "omp_policy.h"
#include "edi_simd.h"

#ifdef EDI_CORE_ONLY
#include <Eigen/Dense>
// Dependency-free declaration of the one BLAS routine symmetric_crossprod()
// below uses (DSYRK), via the standard CBLAS C ABI rather than the raw
// Fortran interface R's own R_ext/BLAS.h uses. Deliberately NOT the raw
// Fortran symbol (dsyrk_ + hidden trailing CHARACTER-length arguments,
// FCONE/FCLEN in R's header): that convention is compiler/BLAS-build
// specific (confirmed the hard way -- linking this against a reference BLAS
// build with a mismatched trailing-argument convention corrupted the heap,
// even though the exact same call works fine against the MKL build R itself
// links against). CBLAS is a standardized, ABI-stable C interface every
// mainstream BLAS provider (MKL, OpenBLAS, reference CBLAS, Accelerate)
// implements identically, with no hidden/compiler-convention-dependent
// arguments -- declared here directly rather than assuming a system
// <cblas.h> is available, matching only the enum integer values the CBLAS
// standard fixes (CblasColMajor=102, CblasUpper=121, CblasTrans=112).
extern "C" {
    void cblas_dsyrk(int layout, int uplo, int trans,
                      int n, int k,
                      double alpha, const double* a, int lda,
                      double beta, double* c, int ldc);
}
using BLAS_INT_CORE = int;
#else
#include <RcppEigen.h>
#include <R_ext/BLAS.h>
#endif

#include <optimization/LBFGS.h>
#include <vector>
#include <set>
#include <limits>
#include <cmath>
#include <string>
#include <type_traits>
#include <optional>
#include <stdexcept>
#ifdef _OPENMP
#include <omp.h>
#endif

using Eigen::VectorXd;
using Eigen::MatrixXd;

// Both functions below touch R's C API (Rcpp::checkUserInterrupt()'s
// longjmp/exception machinery, and evaluating the "proc.time" R call) --
// neither is safe to call from anything but R's single main thread. Found
// 2026-09-13: kernels that call these from inside a #pragma omp parallel
// region (e.g. compute_coxph_rand_bootstrap_parallel_cpp's per-draw Cox
// refit loop, via edi_check_R_user_interrupt_every() below) crash the whole
// process on a worker thread the instant checkUserInterrupt() decides to
// fire -- the resulting Rcpp::internal::InterruptedException can't legally
// cross the parallel-region/thread boundary (OpenMP requires exceptions to
// be caught in the same thread that's inside the region), so the C++
// runtime calls std::terminate()/abort() instead of unwinding cleanly.
// That 2026-09-13 gdb session saw the SIGABRT only on libgomp worker threads
// (a Ctrl-C), which is why the first guard skipped only nonzero thread ids.
// The guard is omp_get_level() > 0, not omp_get_thread_num() != 0 (v1.1.0-TODO-275, 2026-11-29):
// GCC outlines every `#pragma omp parallel` body and makes an exception that
// escapes it call std::terminate on ANY thread, the master included, and even
// when the region is serialized by an if() clause or num_threads(1). The old
// thread-0 guard let the master poll R inside a region: an expired
// setTimeLimit() deadline turned edi_check_time_budget()'s proc.time() call into
// an Rcpp exception on the master, and R aborted (gdb: __cxa_call_terminate
// under GOMP_parallel in compute_coxph_rand_bootstrap_cpp, at num_cores 1 and
// 4). omp_get_level() counts enclosing parallel regions, active or inactive, so
// these checks now run only outside every region; R notices the interrupt or
// the deadline when the region ends. Without OpenMP the guard compiles away.
// Enforced by scripts/check_cpp_safety.py (r-api-via-call).
inline void edi_check_R_user_interrupt() {
#ifndef EDI_CORE_ONLY
#ifdef _OPENMP
    if (omp_get_level() > 0) return;
#endif
    Rcpp::checkUserInterrupt();
#endif
}

// Rcpp::checkUserInterrupt() detects an expired setTimeLimit() elapsed
// deadline the same way it detects Ctrl-C: via a longjmp straight to R's top
// level, bypassing every enclosing tryCatch (including R.utils::withTimeout's
// own). A .Call that hits this mid-loop crashes the whole R session instead of
// being gracefully skipped by callers like comprehensive_tests.R's safe_call().
// Evaluating a trivial R call instead routes through Rf_eval, which is where R
// checks that same deadline for a normal, catchable "error" condition -- so
// checking the deadline this way lets a slow bootstrap replicate be caught and
// skipped rather than taking down the process. Verified empirically: an Rcpp
// loop polling checkUserInterrupt() past the deadline crashes past tryCatch;
// the same loop polling proc.time() instead raises a catchable TimeoutException.
// Same worker-thread hazard as edi_check_R_user_interrupt() above (evaluating
// an Rcpp::Function call is exactly as R-API-bound as checkUserInterrupt()
// is) -- same guard, same reasoning.
inline void edi_check_time_budget() {
#ifndef EDI_CORE_ONLY
#ifdef _OPENMP
    if (omp_get_level() > 0) return;
#endif
    static Rcpp::Function proc_time("proc.time");
    proc_time();
#endif
}

inline void edi_check_R_user_interrupt_every(int iter, int stride = 16) {
    if (stride <= 1 || iter % stride == 0) {
        edi_check_R_user_interrupt();
        edi_check_time_budget();
    }
}

// Pure C++ result structure to avoid R List contention
struct ModelResult {
    Eigen::VectorXd b;
    Eigen::VectorXd mu;
    Eigen::MatrixXd XtWX;
    Eigen::VectorXd score;
    double neg_ll;
    double ssq_b_j;
    double ssq_b_2;
    double dispersion;
    double sigma2_hat;
    int num_iter;
    bool converged;
    // TRUE iff the fitter exited by exhausting maxit rather than via its own
    // stopping criterion (gradient tol, singular Hessian, non-finite step,
    // etc.) -- distinct from and complementary to `converged`, which prior to
    // this field being introduced was conflated with "did not hit maxit" on
    // some fitters. Not yet populated by every ModelResult producer; only
    // trust it where the call site is documented as setting it.
    bool hit_iteration_cap;
    // Gradient/score norm at the returned b, populated from values already
    // computed as part of the fitter's own convergence check (never a new
    // evaluation, except where noted at the call site). NaN if unavailable.
    double gradient_norm;
    // Minimum eigenvalue of the (free-parameter block of the) observed
    // information/Hessian at the returned b -- fallback-path-only, same
    // rationale and NaN-default-means-not-computed contract as
    // LikelihoodFitResult::min_eigenvalue_information above
    // (optimizer_diagnostics_report.md TODO-1). Not yet populated by every
    // ModelResult producer; only trust it where the call site sets it.
    double min_eigenvalue_information;
    // TRUE when a NegBin-family fit was accepted at the theta -> infinity
    // (Poisson) boundary after all non-dispersion parameters converged.
    bool dispersion_at_poisson_boundary;
    // DECISION-v1.1.0-TODO-325: the Newton decrement lambda = sqrt(g' H^-1 g) at the returned point (the
    // gradient in standard-error units) as the shared optimizers judged it, NaN when not judged; and TRUE when
    // the fit was accepted on the rounding-plateau rule (convergence_tol < lambda <= 1e-4).
    double newton_decrement;
    bool decrement_plateau;

    ModelResult() : neg_ll(std::numeric_limits<double>::quiet_NaN()),
        ssq_b_j(std::numeric_limits<double>::quiet_NaN()),
        ssq_b_2(std::numeric_limits<double>::quiet_NaN()),
        dispersion(std::numeric_limits<double>::quiet_NaN()),
        sigma2_hat(std::numeric_limits<double>::quiet_NaN()),
        num_iter(0), converged(false), hit_iteration_cap(false),
        gradient_norm(std::numeric_limits<double>::quiet_NaN()),
        min_eigenvalue_information(std::numeric_limits<double>::quiet_NaN()),
        dispersion_at_poisson_boundary(false),
        newton_decrement(std::numeric_limits<double>::quiet_NaN()),
        decrement_plateau(false) {}
};

// Pure C++ internal helpers

// (M + M^T) / 2, returned as M itself when M is exactly symmetric (so a symmetric input is used bit for bit, with no
// rounding or overflow from the averaging). DECISION-v1.1.0-TODO-321m: both solver branches below must see the same
// matrix; Eigen's LDLT reads only the lower triangle, the LU the whole matrix.
inline Eigen::MatrixXd edi_symmetrize_square_matrix(const Eigen::Ref<const Eigen::MatrixXd>& M) {
    if (M.rows() != M.cols() || (M.array() == M.transpose().array()).all()) return M;
    return 0.5 * (M + M.transpose());
}

// Entry (j, j) (1-based) of S^{-1} for a symmetric S, the one solver rule shared by compute_diagonal_inverse_entry()
// and edi_inverse_information_diagonal_entry_internal() (fast_ols.cpp). DECISION-v1.1.0-TODO-321n:
//  - the diagonally pivoted LDLT succeeds with no negative D (S positive semidefinite): its solve, exactly as before.
//    For positive definite S that is the inverse. A D of exactly 0 with info() == Success means the remaining
//    column was exactly zero (structural singularity, e.g. an exactly duplicated or all-zero column); the solve then
//    zeroes that component, a generalized inverse whose entry is the true variance for any coefficient that is
//    still estimable, and is kept unchanged (DECISION-v1.1.0-TODO-321o).
//  - otherwise (a negative D, or a zero pivot with a nonzero column, i.e. S indefinite): partial-pivoting LU, R's
//    solve() algorithm (LAPACK dgesv). Eigen's LDLT has no 2x2 pivots, so on an indefinite S its solve could act as
//    a silent pseudo-inverse (e.g. [[1e-12, 1], [1, 1e-12]] gave entry [1,1] = 0, solve() gives -1e-12).
// Returns NaN when S has a non-finite entry or the LU solve is not finite (indefinite and exactly singular); a
// negative value (indefinite S) is returned as is, the caller decides what a non-positive variance means. used_lu,
// when given, says which branch ran (in-session instrumentation and tests).
inline double edi_symmetric_inverse_diagonal_entry(const Eigen::MatrixXd& S, int j, bool* used_lu = nullptr) {
    const double nan = std::numeric_limits<double>::quiet_NaN();
    if (used_lu) *used_lu = false;
    const Eigen::Index n = S.rows();
    if (n == 0 || S.cols() != n || j < 1 || j > n || !S.allFinite()) return nan;
    const Eigen::VectorXd e = Eigen::VectorXd::Unit(n, j - 1);
    Eigen::LDLT<Eigen::MatrixXd> ldlt(S);
    if (ldlt.info() == Eigen::Success && (ldlt.vectorD().array() >= 0.0).all()) {
        const Eigen::VectorXd x = ldlt.solve(e);
        if (x.allFinite()) return x(j - 1);
    }
    if (used_lu) *used_lu = true;
    Eigen::PartialPivLU<Eigen::MatrixXd> lu(S);
    const Eigen::VectorXd x = lu.solve(e);
    if (!x.allFinite()) return nan;
    return x(j - 1);
}

// Variance entry used by about 25 C++ fitters: entry (j, j) of M^{-1}, M symmetrized first. NaN is the failure
// signal (callers map NaN and non-positive values to NA / -1 / a fallback).
inline double compute_diagonal_inverse_entry(const Eigen::Ref<const Eigen::MatrixXd>& M, int j) {
    return edi_symmetric_inverse_diagonal_entry(edi_symmetrize_square_matrix(M), j);
}

struct WeibullStart {
    Eigen::VectorXd beta;
    double log_sigma;

    WeibullStart() : log_sigma(0.0) {}
};

struct OrdinalStart {
    Eigen::VectorXd alpha;
    Eigen::VectorXd beta;
};

// R-facing exports
double eigen_compute_single_entry_on_diagonal_of_inverse_matrix_cpp(Eigen::MatrixXd M, int j);
Eigen::MatrixXd eigen_Xt_times_diag_w_times_X_cpp(Eigen::Map<Eigen::MatrixXd> X, Eigen::Map<Eigen::VectorXd> w);

using RowMajorMatrixXd = Eigen::Matrix<double, Eigen::Dynamic, Eigen::Dynamic, Eigen::RowMajor>;

struct ContiguousGroupLayout {
    std::vector<int> start;
    std::vector<int> size;
    int G;
    int max_size;

    ContiguousGroupLayout() : G(0), max_size(0) {}
};

template <typename GroupIdAccessor>
inline ContiguousGroupLayout build_contiguous_group_layout(int n, GroupIdAccessor group_id_at) {
    ContiguousGroupLayout layout;
    if (n <= 0) return layout;

    int start = 0;
    while (start < n) {
        const auto group_id = group_id_at(start);
        int end = start + 1;
        while (end < n && group_id_at(end) == group_id) ++end;
        const int sz = end - start;
        layout.start.push_back(start);
        layout.size.push_back(sz);
        if (sz > layout.max_size) layout.max_size = sz;
        start = end;
    }

    layout.G = static_cast<int>(layout.start.size());
    return layout;
}

// R has separate controls for R workers and package OpenMP threads. Replicate
// kernels follow the package thread budget; Python builds keep the explicit
// num_cores argument through EDI_KERNEL_NUM_THREADS().
inline bool should_parallelize_replicates(int n_work_items,
                                          int item_size,
                                          int num_cores,
                                          int min_items = 128,
                                          long long min_total_work = 20000) {
    int available_threads = EDI_KERNEL_NUM_THREADS(num_cores);
    return available_threads > 1 &&
           n_work_items >= min_items &&
           static_cast<long long>(n_work_items) * static_cast<long long>(item_size) >= min_total_work;
}

// Column-major branch of weighted_crossprod() below, writing X'diag(w)X into
// caller-owned storage: `out` is resized to p x p and `wXj` (the column buffer)
// to n, both no-ops once they have those sizes, so an IRLS loop can reuse them
// across iterations without allocating (v1.0.7-TODO-268). weighted_crossprod()
// calls this for column-major X, so there is one body and the two cannot drift
// (v1.0.7-TODO-273). Works for any X but is only fast for column-major storage.
template<typename Derived, typename WDerived>
inline void weighted_crossprod_colmajor_into(const Eigen::MatrixBase<Derived>& X,
                                             const Eigen::MatrixBase<WDerived>& w,
                                             Eigen::MatrixXd& out,
                                             Eigen::VectorXd& wXj) {
    const int n = X.rows();
    const int p = X.cols();
    if (w.rows() != n) {
        throw std::invalid_argument("weighted_crossprod: weight vector has incompatible dimensions");
    }
    out.resize(p, p);
    wXj.resize(n);
    for (int j = 0; j < p; ++j) {
        wXj.noalias() = (w.array() * X.col(j).array()).matrix();
        for (int k = j; k < p; ++k) {
            const double acc = wXj.dot(X.col(k));
            out(j, k) = acc;
            if (k != j) out(k, j) = acc;
        }
    }
}

template<typename Derived, typename WDerived>
inline Eigen::MatrixXd weighted_crossprod(const Eigen::MatrixBase<Derived>& X,
                                          const Eigen::MatrixBase<WDerived>& w) {
    const int n = X.rows();
    const int p = X.cols();
    if (w.rows() != n) {
        throw std::invalid_argument("weighted_crossprod: weight vector has incompatible dimensions");
    }

    if (Derived::IsRowMajor) {
        RowMajorMatrixXd res = RowMajorMatrixXd::Zero(p, p);
        for (int i = 0; i < n; ++i) {
            double wi = w(i);
            if (wi == 0.0) continue;
            for (int j = 0; j < p; ++j) {
                double xij = X(i, j);
                double w_xij = wi * xij;
                // MSVC's default -openmp (OpenMP 2.0) doesn't support the
                // simd construct at all (error C7660: requires
                // -openmp:experimental) -- unlike every other target this
                // header builds for (g++/clang via R and the manylinux/
                // macOS portable-wheel builds), which all support it fine.
                // This is a vectorization hint only, safe to omit on MSVC
                // rather than pass an extra compiler flag just for this.
#ifndef _MSC_VER
EDI_SIMD
#endif
                for (int k = j; k < p; ++k) {
                    res(j, k) += w_xij * X(i, k);
                }
            }
        }
        res.triangularView<Eigen::Lower>() = res.transpose();
        return res;
    }

    // col-major: column-pair DSYR — upper triangle only, halves FLOPs vs full GEMM
    Eigen::MatrixXd res;
    Eigen::VectorXd wXj;
    weighted_crossprod_colmajor_into(X, w, res, wXj);
    return res;
}

// Overload for Map
template<typename WDerived>
inline Eigen::MatrixXd weighted_crossprod(const Eigen::Map<const Eigen::Matrix<double, Eigen::Dynamic, Eigen::Dynamic, Eigen::RowMajor>>& X,
                                          const Eigen::MatrixBase<WDerived>& w) {
    return weighted_crossprod<Eigen::Map<const RowMajorMatrixXd>, WDerived>(X, w);
}

// Exact/right-censored Weibull AFT negative log-likelihood.  This is shared
// by the public Weibull kernel and the KK21 survival-weight kernels so their
// optimization target cannot drift apart.  Parameters are [beta, log(sigma)].
class WeibullAFTLikelihood {
private:
    const Eigen::Ref<const Eigen::VectorXd> m_y;
    const Eigen::Ref<const Eigen::VectorXd> m_dead;
    const Eigen::Ref<const Eigen::MatrixXd> m_X;
    const int m_n;
    const int m_p;
    const Eigen::VectorXd m_log_y;
    Eigen::VectorXd m_eta;
    Eigen::ArrayXd m_w;
    Eigen::ArrayXd m_exp_w;
    Eigen::VectorXd m_d_eta;
    Eigen::VectorXd m_beta_weights;
    Eigen::VectorXd m_cross_weights;

public:
    WeibullAFTLikelihood(const Eigen::Ref<const Eigen::VectorXd>& y,
                         const Eigen::Ref<const Eigen::VectorXd>& dead,
                         const Eigen::Ref<const Eigen::MatrixXd>& X) :
        m_y(y), m_dead(dead), m_X(X), m_n(y.size()), m_p(X.cols()),
        m_log_y(y.array().log().matrix()), m_eta(m_n), m_w(m_n),
        m_exp_w(m_n), m_d_eta(m_n), m_beta_weights(m_n),
        m_cross_weights(m_n) {}

    double operator()(const Eigen::VectorXd& params, Eigen::VectorXd& grad) {
        const auto beta = params.head(m_p);
        const double log_sigma = params[m_p];
        const double sigma = std::exp(log_sigma);

        m_eta.noalias() = m_X * beta;
        m_w = ((m_log_y - m_eta) / sigma).array().min(700.0);
        m_exp_w = m_w.exp();
        const auto dead = m_dead.array();
        const double loglik = (dead * (m_w - log_sigma - m_log_y.array()) - m_exp_w).sum();
        m_d_eta = ((m_exp_w - dead) / sigma).matrix();
        const double d_ll_d_log_sigma = (m_exp_w * m_w - dead * (m_w + 1.0)).sum();

        grad.setZero();
        grad.head(m_p).noalias() = -m_X.transpose() * m_d_eta;
        grad[m_p] = -d_ll_d_log_sigma;
        return -loglik;
    }

    Eigen::MatrixXd hessian(const Eigen::VectorXd& params) {
        const int total_p = params.size();
        Eigen::MatrixXd H = Eigen::MatrixXd::Zero(total_p, total_p);
        const auto beta = params.head(m_p);
        const double sigma = std::exp(params[m_p]);
        m_eta.noalias() = m_X * beta;
        m_w = ((m_log_y - m_eta) / sigma).array().min(700.0);
        m_exp_w = m_w.exp();
        m_beta_weights = (m_exp_w / (sigma * sigma)).matrix();
        m_cross_weights =
            ((m_exp_w * (m_w + 1.0) - m_dead.array()) / sigma).matrix();

        H.topLeftCorner(m_p, m_p).noalias() = weighted_crossprod(m_X, m_beta_weights);
        H.topRightCorner(m_p, 1).noalias() = m_X.transpose() * m_cross_weights;
        H(m_p, m_p) = (m_exp_w * (m_w.square() + m_w) - m_dead.array() * m_w).sum();
        H.bottomLeftCorner(1, m_p) = H.topRightCorner(m_p, 1).transpose();
        return H;
    }
};

template <typename Derived, typename WDerived, typename YDerived>
inline Eigen::VectorXd weighted_crossprod_rhs(const Eigen::MatrixBase<Derived>& X,
                                              const Eigen::MatrixBase<WDerived>& w,
                                              const Eigen::MatrixBase<YDerived>& y) {
    const int n = X.rows();
    const int p = X.cols();
    if (w.rows() != n || w.cols() != 1 || y.rows() != n || y.cols() != 1) {
        throw std::invalid_argument("weighted_crossprod_rhs: vectors have incompatible dimensions");
    }

    if (Derived::IsRowMajor) {
        Eigen::VectorXd res = Eigen::VectorXd::Zero(p);
        for (int i = 0; i < n; ++i) {
            double wi_yi = w(i) * y(i);
            if (wi_yi == 0.0) continue;
#ifndef _MSC_VER
EDI_SIMD
#endif
            for (int j = 0; j < p; ++j) {
                res(j) += X(i, j) * wi_yi;
            }
        }
        return res;
    }

    return X.transpose() * w.cwiseProduct(y);
}

// Overload for Map
template<typename WDerived, typename YDerived>
inline Eigen::VectorXd weighted_crossprod_rhs(const Eigen::Map<const Eigen::Matrix<double, Eigen::Dynamic, Eigen::Dynamic, Eigen::RowMajor>>& X,
                                              const Eigen::MatrixBase<WDerived>& w,
                                              const Eigen::MatrixBase<YDerived>& y) {
    const int n = X.rows();
    const int p = X.cols();
    if (w.rows() != n || w.cols() != 1 || y.rows() != n || y.cols() != 1) {
        throw std::invalid_argument("weighted_crossprod_rhs: vectors have incompatible dimensions");
    }

    Eigen::VectorXd res = Eigen::VectorXd::Zero(p);
    for (int i = 0; i < n; ++i) {
        double wi_yi = w(i) * y(i);
        if (wi_yi == 0.0) continue;
#ifndef _MSC_VER
EDI_SIMD
#endif
        for (int j = 0; j < p; ++j) {
            res(j) += X(i, j) * wi_yi;
        }
    }
    return res;
}

// Compute X^T X using BLAS DSYRK (half FLOPs vs full DGEMM, BLAS-optimized)
template<typename Derived>
inline Eigen::MatrixXd symmetric_crossprod(const Eigen::MatrixBase<Derived>& X) {
#ifdef EDI_CORE_ONLY
    const BLAS_INT_CORE n = static_cast<BLAS_INT_CORE>(X.rows());
    const BLAS_INT_CORE p = static_cast<BLAS_INT_CORE>(X.cols());
    Eigen::MatrixXd res(p, p);
    if (p == 0) return res;
    const double alpha = 1.0, beta = 0.0;
    const BLAS_INT_CORE lda = static_cast<BLAS_INT_CORE>(X.derived().outerStride());
    const BLAS_INT_CORE ldc = p;
    // layout=CblasColMajor(102), uplo=CblasUpper(121), trans=CblasTrans(112)
    cblas_dsyrk(102, 121, 112, p, n, alpha, X.derived().data(), lda, beta, res.data(), ldc);
#else
    const BLAS_INT n = static_cast<BLAS_INT>(X.rows());
    const BLAS_INT p = static_cast<BLAS_INT>(X.cols());
    Eigen::MatrixXd res(p, p);
    if (p == 0) return res;
    const double alpha = 1.0, beta = 0.0;
    const BLAS_INT lda = static_cast<BLAS_INT>(X.derived().outerStride());
    const BLAS_INT ldc = p;
    F77_CALL(dsyrk)("U", "T", &p, &n, &alpha, X.derived().data(), &lda, &beta, res.data(), &ldc FCONE FCONE);
#endif
    res.triangularView<Eigen::Lower>() = res.transpose();
    return res;
}

struct FixedParamSpec {
    Eigen::VectorXi fixed_idx;
    Eigen::VectorXi free_idx;
    Eigen::VectorXd fixed_values;
    bool has_fixed;

    FixedParamSpec() : has_fixed(false) {}
};

inline FixedParamSpec make_fixed_param_spec(
    int n_params,
    std::optional<Eigen::VectorXi> fixed_idx = std::nullopt,
    std::optional<Eigen::VectorXd> fixed_values = std::nullopt
) {
    FixedParamSpec spec;

    if (!fixed_idx.has_value()) {
        spec.free_idx.resize(n_params);
        for (int i = 0; i < n_params; ++i) spec.free_idx[i] = i;
        return spec;
    }

    const Eigen::VectorXi& fixed_idx_r = *fixed_idx;
    if (fixed_idx_r.size() == 0) {
        spec.free_idx.resize(n_params);
        for (int i = 0; i < n_params; ++i) spec.free_idx[i] = i;
        return spec;
    }
    if (!fixed_values.has_value()) {
        throw std::invalid_argument("fixed_values must be supplied when fixed_idx is non-empty");
    }
    const Eigen::VectorXd& fixed_values_r = *fixed_values;
    if (fixed_values_r.size() != fixed_idx_r.size()) {
        throw std::invalid_argument("fixed_idx and fixed_values must have the same length");
    }

    std::vector<int> fixed_zero_based(fixed_idx_r.size());
    std::set<int> seen;
    for (int i = 0; i < fixed_idx_r.size(); ++i) {
        int idx = fixed_idx_r[i] - 1;
        if (idx < 0 || idx >= n_params) {
            throw std::invalid_argument("fixed_idx entries must be one-based indices within the parameter vector");
        }
        if (!seen.insert(idx).second) {
            throw std::invalid_argument("fixed_idx cannot contain duplicate entries");
        }
        if (!std::isfinite(fixed_values_r[i])) {
            throw std::invalid_argument("fixed_values must be finite");
        }
        fixed_zero_based[i] = idx;
    }

    spec.has_fixed = true;
    spec.fixed_idx.resize(fixed_zero_based.size());
    spec.fixed_values.resize(fixed_zero_based.size());
    std::vector<int> is_fixed(n_params, 0);
    for (int i = 0; i < static_cast<int>(fixed_zero_based.size()); ++i) {
        spec.fixed_idx[i] = fixed_zero_based[i];
        spec.fixed_values[i] = fixed_values_r[i];
        is_fixed[fixed_zero_based[i]] = 1;
    }

    int n_free = n_params - fixed_zero_based.size();
    if (n_free <= 0) {
        throw std::invalid_argument("at least one parameter must remain free");
    }
    spec.free_idx.resize(n_free);
    int k = 0;
    for (int i = 0; i < n_params; ++i) {
        if (!is_fixed[i]) spec.free_idx[k++] = i;
    }

    return spec;
}

inline Eigen::VectorXd subset_vector(const Eigen::VectorXd& x, const Eigen::VectorXi& idx) {
    Eigen::VectorXd out(idx.size());
    for (int i = 0; i < idx.size(); ++i) out[i] = x[idx[i]];
    return out;
}

// IRLS-style weighted score vector + symmetric weighted crossproduct
// (X'WX-shaped) matrix, computed column-by-column in one fused pass.
// Templated on the residual/weight expression types so callers can pass
// either an owned Eigen::VectorXd or an unevaluated Eigen expression
// (e.g. an .array() result) without a materializing copy.
//
// Canonical shared definition: previously copy-pasted byte-for-byte into
// the anonymous namespace of both fast_logistic_regression.cpp and
// fast_probit_regression.cpp, which is harmless per-TU but a hard
// redefinition error if those files are ever merged into one translation
// unit (see unity_build_collision_audit.md).
template<typename RDerived, typename WDerived>
inline void score_weighted_crossprod_colwise_assign(const Eigen::MatrixXd& X,
                                                    const Eigen::MatrixBase<RDerived>& residual,
                                                    const Eigen::MatrixBase<WDerived>& w,
                                                    Eigen::VectorXd& score,
                                                    Eigen::MatrixXd& out) {
    const int n = X.rows();
    const int p = X.cols();
    score.setZero();
    out.setZero();
    if (p == 0) return;
    // Loop interchange: one pass over the rows, rank-1 update of the lower
    // triangle (column j, rows j..p-1, contiguous). Every accumulator out(k,j)
    // is still 0.0 + sum over i in i-order of (xj[i]*w[i])*xk[i], and score[j]
    // of xj[i]*residual[i], so each entry has the same operation sequence as
    // the per-column passes; but for a fixed i the updates over k are
    // independent, so the inner loop vectorizes instead of being bound by a
    // serial add-latency chain per accumulator.
    Eigen::VectorXd row(p);
    double* rw = row.data();
    const double* Xd = X.data();
    const Eigen::Index ldx = X.outerStride();
    double* od = out.data();
    const Eigen::Index ldo = out.outerStride();
    double* sc = score.data();
    for (int i = 0; i < n; ++i) {
        for (int k = 0; k < p; ++k) rw[k] = Xd[i + static_cast<Eigen::Index>(k) * ldx];
        const double wi = w[i];
        const double ri = residual[i];
        for (int j = 0; j < p; ++j) {
            const double xij = rw[j];
            sc[j] += xij * ri;
            const double xjw = xij * wi;
            double* oj = od + static_cast<Eigen::Index>(j) * ldo;
            for (int k = j; k < p; ++k) oj[k] += xjw * rw[k];
        }
    }
    for (int j = 0; j < p; ++j) {
        for (int k = j + 1; k < p; ++k) out(j, k) = out(k, j);
    }
}

inline Eigen::MatrixXd subset_matrix(const Eigen::MatrixXd& M, const Eigen::VectorXi& row_idx, const Eigen::VectorXi& col_idx) {
    for (int i = 0; i < row_idx.size(); ++i) {
        if (row_idx[i] < 0 || row_idx[i] >= M.rows()) {
            throw std::invalid_argument("subset_matrix: row index out of bounds");
        }
    }
    for (int j = 0; j < col_idx.size(); ++j) {
        if (col_idx[j] < 0 || col_idx[j] >= M.cols()) {
            throw std::invalid_argument("subset_matrix: column index out of bounds");
        }
    }
    Eigen::MatrixXd out(row_idx.size(), col_idx.size());
    for (int i = 0; i < row_idx.size(); ++i) {
        for (int j = 0; j < col_idx.size(); ++j) {
            out(i, j) = M(row_idx[i], col_idx[j]);
        }
    }
    return out;
}

inline Eigen::VectorXd apply_fixed_values(Eigen::VectorXd params, const FixedParamSpec& spec) {
    if (spec.fixed_idx.size() != spec.fixed_values.size()) {
        throw std::invalid_argument("fixed_idx and fixed_values must have the same length");
    }
    for (int i = 0; i < spec.fixed_idx.size(); ++i) {
        if (spec.fixed_idx[i] < 0 || spec.fixed_idx[i] >= params.size()) {
            throw std::invalid_argument("fixed_idx entry is out of bounds for the parameter vector");
        }
        params[spec.fixed_idx[i]] = spec.fixed_values[i];
    }
    return params;
}

// Validate externally supplied starts before an optimizer (and, in several
// kernels, before an OpenMP region) can consume them. Eigen permits assigning
// a dynamic-size vector to another dynamic-size vector; without this boundary
// check, a malformed direct R/Python call could shrink the coefficient vector
// and cause an unchecked later product to access invalid memory.
inline void require_length(const std::optional<Eigen::VectorXd>& value,
                           Eigen::Index expected,
                           const char* what) {
    if (value.has_value() && value->size() != expected) {
        throw std::invalid_argument(std::string(what) + " must have length " + std::to_string(expected));
    }
}

inline void require_length(const Eigen::VectorXd* value,
                           Eigen::Index expected,
                           const char* what) {
    if (value != nullptr && value->size() != expected) {
        throw std::invalid_argument(std::string(what) + " must have length " + std::to_string(expected));
    }
}

inline void require_square_matrix(const std::optional<Eigen::MatrixXd>& value,
                                  Eigen::Index expected,
                                  const char* what) {
    if (value.has_value() &&
        (value->rows() != expected || value->cols() != expected)) {
        throw std::invalid_argument(std::string(what) + " must have dimensions " +
                                    std::to_string(expected) + " x " + std::to_string(expected));
    }
}

inline Eigen::VectorXd expand_free_params(const Eigen::VectorXd& free_params,
                                          const Eigen::VectorXd& full_template,
                                          const FixedParamSpec& spec) {
    Eigen::VectorXd full = apply_fixed_values(full_template, spec);
    for (int i = 0; i < spec.free_idx.size(); ++i) {
        full[spec.free_idx[i]] = free_params[i];
    }
    return full;
}

inline Eigen::MatrixXd expand_free_covariance(int n_params,
                                              const FixedParamSpec& spec,
                                              const Eigen::MatrixXd& cov_free,
                                              bool fixed_as_na = true) {
    Eigen::MatrixXd cov(n_params, n_params);
    if (fixed_as_na) {
        cov.setConstant(std::numeric_limits<double>::quiet_NaN());
    } else {
        cov.setZero();
    }
    for (int i = 0; i < spec.free_idx.size(); ++i) {
        for (int j = 0; j < spec.free_idx.size(); ++j) {
            cov(spec.free_idx[i], spec.free_idx[j]) = cov_free(i, j);
        }
    }
    return cov;
}

// Invert a free-parameter information block without silently accepting a
// singular or non-finite matrix.  FullPivLU is used only for the decision:
// the value for every invertible input still comes from MatrixXd::inverse(),
// preserving the pre-guard numerical result at the five migrated call sites.
// The status is returned separately so bindings can expose the rejection to
// later diagnostics instead of inferring it from the NaN covariance alone.
inline Eigen::MatrixXd invert_free_information(const Eigen::MatrixXd& information,
                                               bool& information_invertible) {
    const int n = information.rows();
    if (n == 0) {
        information_invertible = true;
        return Eigen::MatrixXd(0, 0);
    }
    if (information.cols() != n || !information.allFinite()) {
        information_invertible = false;
        return Eigen::MatrixXd::Constant(
            information.rows(), information.cols(),
            std::numeric_limits<double>::quiet_NaN());
    }
    Eigen::FullPivLU<Eigen::MatrixXd> lu(information);
    information_invertible = lu.isInvertible();
    if (!information_invertible) {
        return Eigen::MatrixXd::Constant(
            n, n, std::numeric_limits<double>::quiet_NaN());
    }
    return information.inverse();
}

inline Eigen::MatrixXd symmetric_pseudo_inverse(const Eigen::MatrixXd& M, double tol = 1e-10) {
    Eigen::MatrixXd Msym = (M + M.transpose()) / 2.0;
    if (!Msym.allFinite()) {
        return Eigen::MatrixXd::Constant(M.rows(), M.cols(), std::numeric_limits<double>::quiet_NaN());
    }
    Eigen::SelfAdjointEigenSolver<Eigen::MatrixXd> es(Msym);
    if (es.info() != Eigen::Success) {
        return Eigen::MatrixXd::Constant(M.rows(), M.cols(), std::numeric_limits<double>::quiet_NaN());
    }
    const Eigen::VectorXd evals = es.eigenvalues();
    const double max_abs_eval = evals.cwiseAbs().maxCoeff();
    Eigen::VectorXd inv_evals(evals.size());
    for (int i = 0; i < evals.size(); ++i) {
        inv_evals[i] = (max_abs_eval > 0.0 && std::abs(evals[i]) > tol * max_abs_eval) ? 1.0 / evals[i] : 0.0;
    }
    return es.eigenvectors() * inv_evals.asDiagonal() * es.eigenvectors().transpose();
}

inline double plogis_safe(double x) {
    if (x >= 0.0) { const double z = std::exp(-x); return 1.0 / (1.0 + z); }
    const double z = std::exp(x); return z / (1.0 + z);
}

inline double dplogis_safe(double x) {
    const double p = plogis_safe(x);
    return p * (1.0 - p);
}

inline Eigen::ArrayXd plogis_array_safe(const Eigen::ArrayXd& x) {
    Eigen::ArrayXd res(x.size());
    for (int i = 0; i < x.size(); ++i) {
        if (x[i] >= 0.0) {
            const double z = std::exp(-x[i]);
            res[i] = 1.0 / (1.0 + z);
        } else {
            const double z = std::exp(x[i]);
            res[i] = z / (1.0 + z);
        }
    }
    return res;
}

// Vectorized (Eigen select, not a scalar loop) equivalent of
// plogis_array_safe above -- previously copy-pasted byte-for-byte into the
// anonymous namespace of both fast_cpoisson_combined.cpp and
// gcomp_speedups.cpp, which is harmless per-TU but a hard redefinition
// error if those files are ever merged into one translation unit (see
// unity_build_collision_audit.md). Kept as a separate function from
// plogis_array_safe (not consolidated into it) since it's a different
// implementation strategy, not just a duplicate -- consolidating them is a
// separate, out-of-scope performance decision.
inline Eigen::ArrayXd plogis_array(const Eigen::ArrayXd& eta) {
    const Eigen::Array<bool, Eigen::Dynamic, 1> nonnegative = (eta >= 0.0);
    const Eigen::ArrayXd pos = 1.0 / (1.0 + (-eta).exp());
    const Eigen::ArrayXd neg_exp = eta.exp();
    const Eigen::ArrayXd neg = neg_exp / (1.0 + neg_exp);
    return nonnegative.select(pos, neg);
}

inline double log1pexp_safe(double x) {
    if (x > 0.0) return x + std::log1p(std::exp(-x));
    return std::log1p(std::exp(x));
}

// Element-wise finiteness check, equivalent to Eigen's own x.allFinite()
// (both exclude NaN and +/-Inf) -- kept as a free function rather than
// switched to .allFinite() at every call site, since this exists purely to
// deduplicate two previously-diverging call-site conventions (see below),
// not to introduce a new one. Eigen::Ref parameters (not plain
// const Eigen::MatrixXd&/VectorXd&) so this also accepts blocks/maps, a
// strict generalization of both prior copies' signatures -- every existing
// call site passing a plain Eigen::MatrixXd/VectorXd object still binds via
// Ref's converting constructor.
//
// Canonical shared definitions: previously copy-pasted into the anonymous
// namespace of both fast_log_binomial_regression.cpp and
// robust_post_fit_speedups.cpp with different parameter-passing
// conventions (Eigen::Ref here vs. plain const-ref there), which made them
// overloads rather than exact redefinitions -- so merging those two files
// into one translation unit didn't error with "redefinition" but with
// "call ... is ambiguous" at every call site (see
// unity_build_collision_audit.md).
inline bool all_finite_vec(const Eigen::Ref<const Eigen::VectorXd>& x) {
    for (int i = 0; i < x.size(); ++i) {
        if (!std::isfinite(x[i])) return false;
    }
    return true;
}

inline bool all_finite_mat(const Eigen::Ref<const Eigen::MatrixXd>& X) {
    for (int j = 0; j < X.cols(); ++j) {
        for (int i = 0; i < X.rows(); ++i) {
            if (!std::isfinite(X(i, j))) return false;
        }
    }
    return true;
}

// Vectorizable accurate log1p for z > -1: built from Eigen's packet .log() so it
// SIMD-vectorizes, unlike Eigen's .log1p() (which falls back to scalar std::log1p).
// Kahan correction keeps full precision even where (1+z) rounds to 1.
inline Eigen::ArrayXd fast_log1p_arr(const Eigen::ArrayXd& z) {
    const Eigen::ArrayXd u = 1.0 + z;
    const Eigen::ArrayXd r = u.log() * (z / (u - 1.0));
    return (u == 1.0).select(z, r);
}

inline Eigen::ArrayXd log1pexp_array_safe(const Eigen::ArrayXd& x) {
    // softplus = max(x,0) + log1p(exp(-|x|)); branchless + fully vectorized (packet exp/log
    // via fast_log1p_arr). Numerically identical to the per-branch std::log1p form.
    const Eigen::ArrayXd z = (-x.abs()).exp();
    return x.max(0.0) + fast_log1p_arr(z);
}

// Scalar log(1+exp(x)) avoiding glibc log1p dispatch entirely.
// atanh identity: log1p(z) = 2*s*(1 + s²/3 + … + s^18/19) where s = z/(2+z).
// For |x| ≤ 37, s = exp(-|x|)/(2+exp(-|x|)) ≤ 1/3 → 10-term Horner error < 5e-12.
inline double fast_log1pexp(double x) {
    if (x > 37.0) return x;
    if (x < -37.0) return std::exp(x);
    const double z  = std::exp(-std::abs(x));
    const double s  = z / (2.0 + z);
    const double s2 = s * s;
    const double p  = 1.0 + s2 * (1.0/3.0 + s2 * (1.0/5.0 + s2 * (1.0/7.0 +
                      s2 * (1.0/9.0 + s2 * (1.0/11.0 + s2 * (1.0/13.0 +
                      s2 * (1.0/15.0 + s2 * (1.0/17.0 + s2/19.0))))))));
    return (x >= 0.0 ? x : 0.0) + 2.0 * s * p;
}

// Vectorized log1pexp — branch-free, fully SIMD-vectorizable (no .log() or .select()).
// Same 10-term atanh Horner as fast_log1pexp; each Eigen operation compiles to one AVX2 instruction.
inline Eigen::ArrayXd log1pexp_array_fast(const Eigen::ArrayXd& x) {
    const Eigen::ArrayXd z  = (-x.abs()).exp();
    const Eigen::ArrayXd s  = z / (2.0 + z);
    const Eigen::ArrayXd s2 = s * s;
    const Eigen::ArrayXd p  = 1.0 + s2 * (1.0/3.0 + s2 * (1.0/5.0 + s2 * (1.0/7.0 +
                               s2 * (1.0/9.0 + s2 * (1.0/11.0 + s2 * (1.0/13.0 +
                               s2 * (1.0/15.0 + s2 * (1.0/17.0 + s2/19.0))))))));
    return x.max(0.0) + 2.0 * s * p;
}

inline bool try_safe_ols_solve(const Eigen::MatrixXd& X,
                               const Eigen::VectorXd& y,
                               Eigen::VectorXd& beta_out) {
    const int p = X.cols();
    if (X.rows() == 0 || p == 0 || y.size() != X.rows() ||
        !X.allFinite() || !y.allFinite()) {
        beta_out = Eigen::VectorXd::Zero(p);
        return false;
    }
    Eigen::ColPivHouseholderQR<Eigen::MatrixXd> qr(X);
    beta_out = qr.solve(y);
    if (!beta_out.allFinite()) {
        beta_out = Eigen::VectorXd::Zero(p);
        return false;
    }
    return true;
}

inline Eigen::VectorXd safe_ols_solve(const Eigen::MatrixXd& X,
                                      const Eigen::VectorXd& y) {
    Eigen::VectorXd beta_out;
    try_safe_ols_solve(X, y, beta_out);
    return beta_out;
}

inline bool vector_is_usable_start(const Eigen::VectorXd& x, int expected_size = -1) {
    return x.allFinite() && (expected_size < 0 || x.size() == expected_size);
}

inline Eigen::VectorXd finalize_warm_start_beta(const Eigen::VectorXd& smart_cold_start,
                                           const Eigen::VectorXd& legacy_start,
                                           const FixedParamSpec& fixed_spec,
                                           bool use_smart) {
    Eigen::VectorXd out = use_smart && vector_is_usable_start(smart_cold_start, legacy_start.size()) ?
        smart_cold_start : legacy_start;
    return apply_fixed_values(out, fixed_spec);
}

inline Eigen::VectorXd ols_smart_cold_start_beta(const Eigen::MatrixXd& X,
                                      const Eigen::VectorXd& y) {
    return safe_ols_solve(X, y);
}

inline Eigen::VectorXd ols_smart_cold_start_beta_on_log1p(const Eigen::MatrixXd& X,
                                               const Eigen::VectorXd& y) {
    const int p = X.cols();
    if (y.size() != X.rows() || !y.allFinite()) return Eigen::VectorXd::Zero(p);
    if ((y.array() <= -1.0).any()) return Eigen::VectorXd::Zero(p);
    return safe_ols_solve(X, y.array().log1p().matrix());
}

inline Eigen::VectorXd ols_smart_cold_start_beta_or_legacy(const Eigen::MatrixXd& X,
                                                const Eigen::VectorXd& y,
                                                const Eigen::VectorXd& legacy_start,
                                                const FixedParamSpec& fixed_spec) {
    Eigen::VectorXd beta_out;
    const bool ok = try_safe_ols_solve(X, y, beta_out);
    return finalize_warm_start_beta(beta_out, legacy_start, fixed_spec, ok);
}

inline Eigen::VectorXd ols_smart_cold_start_beta_on_log1p_or_legacy(const Eigen::MatrixXd& X,
                                                         const Eigen::VectorXd& y,
                                                         const Eigen::VectorXd& legacy_start,
                                                         const FixedParamSpec& fixed_spec) {
    Eigen::VectorXd beta_out = Eigen::VectorXd::Zero(X.cols());
    const bool ok = y.size() == X.rows() && y.allFinite() && !(y.array() <= -1.0).any() &&
        try_safe_ols_solve(X, y.array().log1p().matrix(), beta_out);
    return finalize_warm_start_beta(beta_out, legacy_start, fixed_spec, ok);
}

inline Eigen::VectorXd weibull_start_to_params(const WeibullStart& start) {
    Eigen::VectorXd params(start.beta.size() + 1);
    params.head(start.beta.size()) = start.beta;
    params[start.beta.size()] = start.log_sigma;
    return params;
}

inline WeibullStart weibull_start_from_params(const Eigen::VectorXd& params) {
    WeibullStart out;
    if (params.size() == 0) return out;
    out.beta = params.head(params.size() - 1);
    out.log_sigma = params[params.size() - 1];
    return out;
}

inline bool weibull_start_is_usable(const WeibullStart& start, int p) {
    return start.beta.size() == p && start.beta.allFinite() && std::isfinite(start.log_sigma);
}

inline WeibullStart weibull_aft_start(const Eigen::MatrixXd& X,
                                      const Eigen::VectorXd& y,
                                      const Eigen::VectorXd& dead) {
    WeibullStart out;
    const int n = X.rows();
    const int p = X.cols();
    out.beta = Eigen::VectorXd::Zero(p);
    if (y.size() != n || dead.size() != n || n == 0 || p == 0 ||
        !X.allFinite() || !y.allFinite() || !dead.allFinite()) {
        return out;
    }

    std::vector<int> uncensored_rows;
    std::vector<int> positive_rows;
    uncensored_rows.reserve(n);
    positive_rows.reserve(n);
    for (int i = 0; i < n; ++i) {
        if (y[i] > 0.0) {
            positive_rows.push_back(i);
            if (dead[i] > 0.0) uncensored_rows.push_back(i);
        }
    }

    // v1.0.7-TODO-217: the OLS start must come from a full-rank design. When a factor
    // level has no events, the event rows make the intercept a combination of that
    // factor's dummies; the default-threshold pivoted QR does not see the rank loss
    // (it holds only to rounding after standardization) and returns coefficients near
    // 1e14, from which L-BFGS stops at once and reports convergence. Use the event rows
    // only when they are full rank, else all positive rows, else no smart start.
    auto full_rank_rows = [&](const std::vector<int>& rows) {
        if (static_cast<int>(rows.size()) < p) return false;
        Eigen::MatrixXd Xr(rows.size(), p);
        for (int i = 0; i < static_cast<int>(rows.size()); ++i) Xr.row(i) = X.row(rows[i]);
        Eigen::ColPivHouseholderQR<Eigen::MatrixXd> qr(Xr);
        qr.setThreshold(1e-9);
        return qr.rank() == p;
    };
    const std::vector<int>* rows_ptr = nullptr;
    if (static_cast<int>(uncensored_rows.size()) > p && full_rank_rows(uncensored_rows)) {
        rows_ptr = &uncensored_rows;
    } else if (full_rank_rows(positive_rows)) {
        rows_ptr = &positive_rows;
    } else {
        // Signal "no usable smart start" so the caller falls back to its legacy start.
        out.log_sigma = std::numeric_limits<double>::quiet_NaN();
        return out;
    }
    const std::vector<int>& rows_used = *rows_ptr;

    Eigen::MatrixXd X_sub(rows_used.size(), p);
    Eigen::VectorXd log_y(rows_used.size());
    for (int i = 0; i < static_cast<int>(rows_used.size()); ++i) {
        const int row = rows_used[i];
        X_sub.row(i) = X.row(row);
        log_y[i] = std::log(y[row]);
    }

    // R survival package (survreg) uses Method of Moments on the log scale:
    // mean(log_y) + Euler's gamma and var(log_y) / 1.64.
    // Here we apply this to the OLS fit on uncensored data.
    constexpr double euler_gamma = 0.5772156649015329;
    Eigen::VectorXd log_y_adj = log_y.array() + euler_gamma;
    out.beta = safe_ols_solve(X_sub, log_y_adj);
    if (!out.beta.allFinite()) {
        out.beta = Eigen::VectorXd::Zero(p);
        return out;
    }

    Eigen::VectorXd resid = log_y_adj - X_sub * out.beta;
    const double denom = std::max(1.0, static_cast<double>(rows_used.size() - p));
    const double std_resid_sq = std::max(0.0, resid.squaredNorm() / denom);
    // survreg uses var / 1.645 for the squared scale
    out.log_sigma = 0.5 * std::log(std::max(1e-8, std_resid_sq / 1.6449));
    return out;
}

// Weibull AFT negative log-likelihood (exact / right-censored), up to the constant
// sum(dead * log y), used only to compare candidate starts. params = [beta, log_sigma];
// rows with y <= 0 are skipped (the same rows for every candidate).
inline double weibull_aft_start_neg_loglik(const Eigen::MatrixXd& X,
                                           const Eigen::VectorXd& y,
                                           const Eigen::VectorXd& dead,
                                           const Eigen::VectorXd& params) {
    const int p = X.cols();
    if (params.size() != p + 1 || !params.allFinite()) return std::numeric_limits<double>::infinity();
    const double log_sigma = params[p];
    const double inv_sigma = std::exp(-log_sigma);
    const Eigen::VectorXd eta = X * params.head(p);
    double nll = 0.0;
    for (int i = 0; i < X.rows(); ++i) {
        if (!(y[i] > 0.0)) continue;
        const double z = (std::log(y[i]) - eta[i]) * inv_sigma;
        const double ez = std::exp(z);
        nll += ez;
        if (dead[i] > 0.0) nll -= z - log_sigma;
    }
    return std::isfinite(nll) ? nll : std::numeric_limits<double>::infinity();
}

inline WeibullStart weibull_aft_start_or_legacy(const Eigen::MatrixXd& X,
                                                const Eigen::VectorXd& y,
                                                const Eigen::VectorXd& dead,
                                                const WeibullStart& legacy_start,
                                                const FixedParamSpec& fixed_spec) {
    WeibullStart smart = weibull_aft_start(X, y, dead);
    Eigen::VectorXd legacy_params = apply_fixed_values(weibull_start_to_params(legacy_start), fixed_spec);
    if (!weibull_start_is_usable(smart, X.cols())) return weibull_start_from_params(legacy_params);
    Eigen::VectorXd smart_params = apply_fixed_values(weibull_start_to_params(smart), fixed_spec);
    // v1.0.7-TODO-217: backstop against a wild smart start. Drop it when its negative
    // log-likelihood is non-finite or clearly worse than the legacy start's (by more than
    // max(1, 10%)). A strict "no worse" rule is too eager: on well-behaved data the OLS
    // start can be marginally worse than the zero start (58.2 vs 57.1 on an n = 40
    // intercept + treatment fit) yet L-BFGS ends closer to the MLE from it.
    const double nll_smart = weibull_aft_start_neg_loglik(X, y, dead, smart_params);
    const double nll_legacy = weibull_aft_start_neg_loglik(X, y, dead, legacy_params);
    const double margin = std::max(1.0, 0.1 * std::abs(nll_legacy));
    if (!std::isfinite(nll_smart) || (std::isfinite(nll_legacy) && nll_smart > nll_legacy + margin)) {
        return weibull_start_from_params(legacy_params);
    }
    return weibull_start_from_params(smart_params);
}

inline double ordinal_link_quantile(edi_ordinal::Link link, double p) {
    const double pp = std::min(1.0 - 1e-8, std::max(1e-8, p));
    switch (link) {
    case edi_ordinal::Link::Logit:
        return std::log(pp / (1.0 - pp));
    case edi_ordinal::Link::Probit:
        return fast_qnorm(pp);
    case edi_ordinal::Link::Cloglog:
        return std::log(-std::log(1.0 - pp));
    case edi_ordinal::Link::Cauchit:
        return std::tan(M_PI * (pp - 0.5));
    }
    return 0.0;
}

inline double ordinal_eta_sign(edi_ordinal::Link link) {
    return link == edi_ordinal::Link::Cloglog ? 1.0 : -1.0;
}

inline Eigen::VectorXd ordinal_start_to_params(const OrdinalStart& start) {
    Eigen::VectorXd params(start.alpha.size() + start.beta.size());
    params.head(start.alpha.size()) = start.alpha;
    params.tail(start.beta.size()) = start.beta;
    return params;
}

inline OrdinalStart ordinal_start_from_params(const Eigen::VectorXd& params, int p) {
    OrdinalStart out;
    const int n_alpha = std::max(0, static_cast<int>(params.size()) - p);
    out.alpha = params.head(n_alpha);
    out.beta = params.tail(p);
    return out;
}

inline bool ordinal_start_is_usable(const OrdinalStart& start, int p, int n_alpha) {
    if (start.beta.size() != p || start.alpha.size() != n_alpha ||
        !start.beta.allFinite() || !start.alpha.allFinite()) {
        return false;
    }
    for (int k = 1; k < n_alpha; ++k) {
        if (!(start.alpha[k] > start.alpha[k - 1])) return false;
    }
    return true;
}

inline OrdinalStart ordinal_smart_cold_start(const Eigen::MatrixXd& X,
                                           const Eigen::VectorXd& y,
                                           edi_ordinal::Link link) {
    OrdinalStart out;
    const int n = X.rows();
    const int p = X.cols();
    out.beta = Eigen::VectorXd::Zero(p);
    if (y.size() != n || n == 0 || !X.allFinite() || !y.allFinite()) return out;

    const std::vector<double> levels = edi_ordinal::init_levels(y);
    const int K = static_cast<int>(levels.size());
    const int n_alpha = std::max(0, K - 1);
    out.alpha = Eigen::VectorXd::Zero(n_alpha);
    if (n_alpha == 0) return out;

    std::vector<int> counts(K, 0);
    for (int i = 0; i < n; ++i) {
        for (int k = 0; k < K; ++k) {
            if (y[i] <= levels[k]) {
                counts[k]++;
                break;
            }
        }
    }
    int cumulative_count = 0;
    for (int k = 0; k < n_alpha; ++k) {
        cumulative_count += counts[k];
        const double p_k = static_cast<double>(cumulative_count) / static_cast<double>(n);
        out.alpha[k] = ordinal_link_quantile(link, p_k);
    }
    for (int k = 1; k < n_alpha; ++k) {
        if (!(out.alpha[k] > out.alpha[k - 1])) {
            out.alpha[k] = out.alpha[k - 1] + 1e-4;
        }
    }
    return out;
}

inline OrdinalStart ordinal_smart_cold_start_or_legacy(const Eigen::MatrixXd& X,
                                                      const Eigen::VectorXd& y,
                                                      edi_ordinal::Link link,
                                                      const OrdinalStart& legacy_start,
                                                      const FixedParamSpec& fixed_spec) {
    const int n_alpha = legacy_start.alpha.size();
    OrdinalStart smart = ordinal_smart_cold_start(X, y, link);
    Eigen::VectorXd params = ordinal_start_to_params(
        ordinal_start_is_usable(smart, X.cols(), n_alpha) ? smart : legacy_start
    );
    params = apply_fixed_values(params, fixed_spec);
    return ordinal_start_from_params(params, X.cols());
}

template <typename Functor>
inline Eigen::VectorXd numerical_gradient(const Functor& fun, const Eigen::VectorXd& par) {
    const int n = par.size();
    Eigen::VectorXd grad(n);
    for (int i = 0; i < n; ++i) {
        double h = 1e-5 * std::max(1.0, std::abs(par[i]));
        Eigen::VectorXd p_plus = par, p_minus = par;
        p_plus[i] += h; p_minus[i] -= h;
        grad[i] = (fun.value(p_plus) - fun.value(p_minus)) / (2.0 * h);
    }
    return grad;
}

template <typename Functor>
inline Eigen::MatrixXd numerical_hessian(Functor& fun, const Eigen::VectorXd& par) {
    const int n = par.size();
    Eigen::MatrixXd hess(n, n);
    for (int i = 0; i < n; ++i) {
        double h = 1e-4 * std::max(1.0, std::abs(par[i]));
        Eigen::VectorXd p_plus = par, p_minus = par;
        p_plus[i] += h; p_minus[i] -= h;

        Eigen::VectorXd g_plus(n), g_minus(n);
        fun(p_plus, g_plus);
        fun(p_minus, g_minus);

        hess.col(i) = (g_plus - g_minus) / (2.0 * h);
    }
    return (hess + hess.transpose()) / 2.0;
}

struct LikelihoodFitResult {
    Eigen::VectorXd params;
    double value;
    int niter;
    bool converged;
    // TRUE iff the optimizer exhausted maxit without meeting the
    // gradient-norm convergence criterion (mutually exclusive with
    // `converged`) -- see optimizer_diagnostics_report.md TODO-4. Not
    // populated by every producer of this struct; only trust it where the
    // call site is documented as setting it.
    bool hit_iteration_cap;
    // Gradient norm at the returned params. Populated from values the
    // optimizer already computes as part of its own stopping check (LBFGSpp's
    // internal m_gnorm; Newton's per-iteration grad.norm()) -- never a new
    // evaluation. NaN if unavailable (e.g. the optimizer errored before any
    // gradient was computed).
    double gradient_norm;
    // Minimum eigenvalue of the (free-parameter block of the) observed
    // information/Hessian at the returned params -- a near-zero or negative
    // value flags near-non-identifiability/ill-conditioning independent of
    // whether the gradient looks small. Fallback-path-only by design
    // (optimizer_diagnostics_report.md TODO-1): computing it is an O(p^3)
    // eigendecomposition on top of an O(n*p^2) Hessian build, so it is only
    // evaluated when `!converged` already flagged the fit as suspect, not on
    // every clean fit. NaN when not computed (converged fits, or fits whose
    // functor/params weren't in a state where the Hessian could be built).
    double min_eigenvalue_information;
    // NegBin-family-only diagnostic; false for all generic optimizer results.
    bool dispersion_at_poisson_boundary;
    // ZINB-only diagnostic; false for all other likelihoods. TRUE when the
    // zero-inflation submodel's fitted probability collapsed to ~0 for
    // every observation and the returned fit is a reduced (zi-off) plain
    // NegBin refit rather than a converged finite-parameter ZINB fit -- see
    // fast_zinb.cpp's zi-boundary fallback.
    bool zero_inflation_at_boundary;
    // Non-empty when a reduced model (for example ZIP at the NegBin
    // Poisson boundary) supplied the returned coefficient fit.
    std::string reduced_model;
    // DECISION-v1.1.0-TODO-325: see ModelResult::newton_decrement / decrement_plateau.
    double newton_decrement;
    bool decrement_plateau;

    LikelihoodFitResult() :
        value(std::numeric_limits<double>::quiet_NaN()),
        niter(0),
        converged(false),
        hit_iteration_cap(false),
        gradient_norm(std::numeric_limits<double>::quiet_NaN()),
        min_eigenvalue_information(std::numeric_limits<double>::quiet_NaN()),
        dispersion_at_poisson_boundary(false),
        zero_inflation_at_boundary(false),
        reduced_model(),
        newton_decrement(std::numeric_limits<double>::quiet_NaN()),
        decrement_plateau(false) {}
};

inline std::string normalize_optimizer_algorithm(const std::string& optimization_alg,
                                                 const std::string& default_optimization_alg,
                                                 bool allow_irls) {
    std::string alg = optimization_alg.empty() ? default_optimization_alg : optimization_alg;
    if (alg == "nr" || alg == "newton" || alg == "newton-raphson") {
        alg = "newton_raphson";
    } else if (alg == "l-bfgs" || alg == "L-BFGS" || alg == "LBFGS") {
        alg = "lbfgs";
    }

    if (alg == "lbfgs" || alg == "newton_raphson" || (allow_irls && alg == "irls")) {
        return alg;
    }
    if (allow_irls) {
        throw std::invalid_argument("optimization_alg must be one of 'irls', 'lbfgs', or 'newton_raphson'");
    }
    throw std::invalid_argument("optimization_alg must be one of 'lbfgs' or 'newton_raphson'");
}

template <typename LikelihoodFunctor>
inline double likelihood_value(LikelihoodFunctor& fun,
                               const Eigen::VectorXd& params) {
    Eigen::VectorXd grad(params.size());
    return fun(params, grad);
}

template <typename LikelihoodFunctor>
inline Eigen::VectorXd likelihood_score(LikelihoodFunctor& fun,
                                        const Eigen::VectorXd& params) {
    Eigen::VectorXd grad(params.size());
    fun(params, grad);
    return -grad;
}

template <typename LikelihoodFunctor>
inline Eigen::MatrixXd likelihood_information(LikelihoodFunctor& fun,
                                              const Eigen::VectorXd& params) {
    return fun.hessian(params);
}

inline Eigen::MatrixXd covariance_from_information(const Eigen::MatrixXd& information) {
    if (!information.allFinite()) {
        return Eigen::MatrixXd::Constant(information.rows(), information.cols(), std::numeric_limits<double>::quiet_NaN());
    }
    Eigen::LDLT<Eigen::MatrixXd> ldlt((information + information.transpose()) / 2.0);
    if (ldlt.info() == Eigen::Success) {
        Eigen::MatrixXd inv = ldlt.solve(Eigen::MatrixXd::Identity(information.rows(), information.cols()));
        if (inv.allFinite()) return (inv + inv.transpose()) / 2.0;
    }
    Eigen::MatrixXd pinv = symmetric_pseudo_inverse(information);
    return (pinv + pinv.transpose()) / 2.0;
}

template <typename FullFunctor>
class FixedParameterFunctor {
private:
    FullFunctor& m_fun;
    const FixedParamSpec& m_spec;
    const Eigen::VectorXd& m_full_template;

public:
    FixedParameterFunctor(FullFunctor& fun,
                          const FixedParamSpec& spec,
                          const Eigen::VectorXd& full_template) :
        m_fun(fun), m_spec(spec), m_full_template(full_template) {}

    double operator()(const Eigen::VectorXd& free_params, Eigen::VectorXd& grad_free) {
        Eigen::VectorXd full_params = expand_free_params(free_params, m_full_template, m_spec);
        Eigen::VectorXd grad_full(full_params.size());
        double val = m_fun(full_params, grad_full);
        grad_free = subset_vector(grad_full, m_spec.free_idx);
        return val;
    }

    Eigen::MatrixXd hessian(const Eigen::VectorXd& free_params) {
        Eigen::VectorXd full_params = expand_free_params(free_params, m_full_template, m_spec);
        Eigen::MatrixXd H_full = m_fun.hessian(full_params);
        return subset_matrix(H_full, m_spec.free_idx, m_spec.free_idx);
    }

    template <typename F = FullFunctor>
    auto expected_hessian(const Eigen::VectorXd& free_params)
        -> decltype(std::declval<F&>().expected_hessian(std::declval<const Eigen::VectorXd&>())) {
        Eigen::VectorXd full_params = expand_free_params(free_params, m_full_template, m_spec);
        Eigen::MatrixXd H_full = m_fun.expected_hessian(full_params);
        return subset_matrix(H_full, m_spec.free_idx, m_spec.free_idx);
    }

    Eigen::VectorXd expand(const Eigen::VectorXd& free_params) const {
        return expand_free_params(free_params, m_full_template, m_spec);
    }
};

template <typename LikelihoodFunctor>
class InterruptibleLikelihoodFunctor {
private:
    LikelihoodFunctor& m_fun;
    int m_eval_count;

public:
    explicit InterruptibleLikelihoodFunctor(LikelihoodFunctor& fun) :
        m_fun(fun), m_eval_count(0) {}

    double operator()(const Eigen::VectorXd& params, Eigen::VectorXd& grad) {
        edi_check_R_user_interrupt_every(m_eval_count++);
        return m_fun(params, grad);
    }
};

// v1.0.6-TODO-117 / v1.0.6-TODO-118 (2026-11-20; PATCHED, needs owner build): the shared scale-aware convergence rule.
// The optimizers' gradient test |g| < tol is absolute, so it is not invariant to
// the scale or location of the covariates: with a column like age x 1000 or
// age + 1e5, rounding keeps |g| above tol at the optimum (a correct fit is
// reported as not converged), and L-BFGS, whose relative-decrease stop fires
// long before the optimum on such ill-conditioned problems, was reported as
// converged with a large gradient left (fast_neg_bin_cpp on the colon design:
// treatment -0.2478 vs the MLE -0.211, gradient 4.95). The Newton decrement
// lambda^2 = g' H^{-1} g (twice the decrease a further Newton step predicts) is
// invariant to any linear reparametrization of the parameters, so the rule is
// lambda^2 <= tol * (2 |f| + 0.1), with f the negative log-likelihood: glm()'s
// relative deviance tolerance, the same rule as the logistic IRLS and
// log-binomial / identity-binomial fixes (fast_logistic_regression.cpp,
// fast_log_binomial_regression.cpp). lambda^2 is computed on the
// column-equilibrated matrix S H S (S = diag(H)^{-1/2}): the same number in
// exact arithmetic, but the LDLT stays usable when the columns differ in scale
// by orders of magnitude. No verdict (ok = false) when H is not finite or not
// numerically positive definite (a boundary or non-identified fit); callers
// then keep their previous verdict.
struct NewtonDecrementResult {
    bool ok = false;
    double lambda2 = std::numeric_limits<double>::quiet_NaN();
    Eigen::VectorXd step;   // H^{-1} g (so params - step is the Newton point)
};

inline NewtonDecrementResult newton_decrement(const Eigen::VectorXd& grad,
                                              const Eigen::MatrixXd& H) {
    NewtonDecrementResult out;
    const int k = static_cast<int>(grad.size());
    if (k == 0 || H.rows() != k || H.cols() != k || !grad.allFinite() || !H.allFinite()) return out;
    const Eigen::VectorXd diag = H.diagonal();
    if (!(diag.minCoeff() > 0.0)) return out;
    const Eigen::VectorXd s = diag.cwiseSqrt().cwiseInverse();
    const Eigen::MatrixXd Hs = s.asDiagonal() * (0.5 * (H + H.transpose())) * s.asDiagonal();
    Eigen::LDLT<Eigen::MatrixXd> ldlt(Hs);
    if (ldlt.info() != Eigen::Success || !ldlt.isPositive()) return out;
    const Eigen::VectorXd D = ldlt.vectorD();
    if (!(D.minCoeff() > 1e-13 * D.maxCoeff())) return out;
    const Eigen::VectorXd gs = s.cwiseProduct(grad);
    const Eigen::VectorXd z = ldlt.solve(gs);
    if (!z.allFinite()) return out;
    out.step = s.cwiseProduct(z);
    out.lambda2 = gs.dot(z);
    out.ok = std::isfinite(out.lambda2) && out.lambda2 >= 0.0;
    return out;
}

// The relative (glm()-style) form: lambda^2 <= tol * (2 |f| + 0.1). Since DECISION-v1.1.0-TODO-325 the shared
// optimizers below no longer use it (its threshold grows with |f|, so with n and the data's scale); it is kept for
// the IRLS / Fisher-scoring kernels' own glm()-equivalent verdicts (newton_decrement_converged()) and for the GLMM
// engine's warm-start screen.
inline bool newton_decrement_within_tol(double lambda2, double neg_loglik, double tol) {
    return std::isfinite(lambda2) && std::isfinite(neg_loglik) &&
           lambda2 <= tol * (2.0 * std::abs(neg_loglik) + 0.1);
}

// DECISION-v1.1.0-TODO-325 (owner ruling 2026-12-15): the shared optimizers' stopping rule is scale free. A point is
// converged iff the Newton decrement lambda = sqrt(g' H^-1 g), the gradient in standard-error units (to first
// order max_j |theta_j - theta_hat_j| / SE_j <= lambda), is at most `convergence_tol` (default 1e-6), whatever the
// kernel's own `tol` (which keeps steering LBFGSpp's stops and Newton's step-size exit). A point where H is not
// finite or not numerically positive definite gets no verdict and is not converged (a kernel with a real boundary
// optimum certifies it itself). When rounding stops progress above convergence_tol (a full Newton step no longer
// lowers lambda, or no step lowers the objective), the point is accepted only if lambda <= kEdiDecrementPlateauTol
// and is flagged (LikelihoodFitResult::decrement_plateau). Users set convergence_tol package-wide
// (set_optimization_dispatch_policy(list(convergence_tol = ...))) or per object (set_convergence_tol()); every
// kernel on these optimizers takes it as a trailing argument.
constexpr double kEdiDefaultConvergenceTol = 1e-6;
constexpr double kEdiConvergenceTolMin = 1e-12;
constexpr double kEdiConvergenceTolMax = 1e-2;
constexpr double kEdiDecrementPlateauTol = 1e-4;

// R validates the value; a non-finite or non-positive one from another caller means the default, and the range is
// clamped to [1e-12, 1e-2].
inline double edi_sanitize_convergence_tol(double convergence_tol) {
    if (!std::isfinite(convergence_tol) || !(convergence_tol > 0.0)) return kEdiDefaultConvergenceTol;
    return std::min(kEdiConvergenceTolMax, std::max(kEdiConvergenceTolMin, convergence_tol));
}

inline double edi_decrement_plateau_tol(double convergence_tol) {
    return std::max(kEdiDecrementPlateauTol, edi_sanitize_convergence_tol(convergence_tol));
}

// lambda from lambda^2 (NaN when not usable).
inline double newton_decrement_lambda(double lambda2) {
    return (std::isfinite(lambda2) && lambda2 >= 0.0) ? std::sqrt(lambda2) : std::numeric_limits<double>::quiet_NaN();
}

inline bool newton_decrement_within_se_tol(double lambda2, double convergence_tol) {
    const double lambda = newton_decrement_lambda(lambda2);
    return std::isfinite(lambda) && lambda <= edi_sanitize_convergence_tol(convergence_tol);
}

// IRLS / Fisher-scoring form: score and information at the returned point.
// TRUE only when the rule can be evaluated and holds.
inline bool newton_decrement_converged(const Eigen::VectorXd& score,
                                       const Eigen::MatrixXd& information,
                                       double neg_loglik,
                                       double tol) {
    const NewtonDecrementResult nd = newton_decrement(score, information);
    return nd.ok && newton_decrement_within_tol(nd.lambda2, neg_loglik, tol);
}

template <class T, class = void>
struct has_hessian_method : std::false_type {};

template <class T>
struct has_hessian_method<T, decltype(void(
    std::declval<T&>().hessian(std::declval<const Eigen::VectorXd&>())
))> : std::true_type {};

// The functor's own Hessian of the objective when it has one, else a central
// difference of its gradient (the probit / logistic L-BFGS objectives).
template <class F>
inline Eigen::MatrixXd objective_hessian_for_convergence(F& fun, const Eigen::VectorXd& params) {
    if constexpr (has_hessian_method<F>::value) {
        return fun.hessian(params);
    } else {
        return numerical_hessian(fun, params);
    }
}

template <class T, class = void>
struct has_expected_hessian_method : std::false_type {};

template <class T>
struct has_expected_hessian_method<T, decltype(void(
    std::declval<T&>().expected_hessian(std::declval<const Eigen::VectorXd&>())
))> : std::true_type {};

// Newton decrement on the observed Hessian; where that is not positive definite
// (far from the optimum, e.g. a poor start on badly scaled columns) and the
// functor has an expected information, on that instead (Fisher scoring: still a
// descent direction, and the rule is still scale invariant).
template <class F>
inline NewtonDecrementResult objective_newton_decrement(F& fun,
                                                        const Eigen::VectorXd& params,
                                                        const Eigen::VectorXd& grad) {
    NewtonDecrementResult nd = newton_decrement(grad, objective_hessian_for_convergence(fun, params));
    if constexpr (has_expected_hessian_method<F>::value) {
        if (!nd.ok) nd = newton_decrement(grad, fun.expected_hessian(params));
    }
    return nd;
}

// Generic-functor form: TRUE when the rule holds at params (one gradient and
// one Hessian evaluation). DECISION-v1.1.0-TODO-325: the rule is the scale-free
// lambda <= convergence_tol; `tol` is no longer used (kept for source
// compatibility). `lambda_out`, when given, receives lambda (NaN if not judged).
template <class F>
inline bool likelihood_newton_decrement_converged(F& fun,
                                                  const Eigen::VectorXd& params,
                                                  double tol,
                                                  double convergence_tol = kEdiDefaultConvergenceTol,
                                                  double* lambda_out = nullptr) {
    (void)tol;
    if (lambda_out) *lambda_out = std::numeric_limits<double>::quiet_NaN();
    if (params.size() == 0 || !params.allFinite()) return false;
    Eigen::VectorXd p = params;
    Eigen::VectorXd grad(p.size());
    const double f = fun(p, grad);
    if (!std::isfinite(f) || !grad.allFinite()) return false;
    const NewtonDecrementResult nd = objective_newton_decrement(fun, p, grad);
    if (!nd.ok) return false;
    if (lambda_out) *lambda_out = newton_decrement_lambda(nd.lambda2);
    return newton_decrement_within_se_tol(nd.lambda2, convergence_tol);
}

// DECISION-v1.1.0-TODO-325: no longer used by the shared optimizers (a point with no positive-definite curvature is
// not converged there); kept for source compatibility.
inline bool lbfgs_boundary_stop_usable(double value, double gradient_norm) {
    // Reject only grossly nonstationary stops when curvature is unusable.
    // Both the gradient and the objective are totals over observations.
    constexpr double kMaxRelativeGradient = 0.05;
    return std::isfinite(value) && std::isfinite(gradient_norm) &&
           gradient_norm <= kMaxRelativeGradient * std::max(1.0, std::abs(value));
}

// v1.0.6-TODO-117: finish an L-BFGS run with damped Newton steps.
// DECISION-v1.1.0-TODO-325: converged iff lambda = sqrt(g' H^-1 g) <= convergence_tol
// (scale free; the kernel's `tol` no longer decides). While the Hessian is
// usable and lambda is above convergence_tol, take damped Newton steps (step
// halving on the objective; near the optimum, where the objective's change falls
// below rounding, a full step that does not raise it beyond rounding and shrinks
// the gradient also counts). When rounding stops progress (no step accepted, or
// a full step no longer lowers lambda) the point is accepted only if
// lambda <= max(1e-4, convergence_tol), flagged as a plateau. A point where H is
// not positive definite is not converged (the old fallback, a gradient within 5%
// of |f|, is gone). A start that already passes is returned unchanged (bit for
// bit). `lbfgs_stopped_itself` (LBFGSpp stopped before its cap) guarantees the
// finish at least 10 steps beyond the caller's remaining budget `max_steps`.
template <class F>
inline void lbfgs_finish_with_newton_decrement(F& fun,
                                               LikelihoodFitResult& fit,
                                               Eigen::VectorXd grad,
                                               double tol,
                                               bool lbfgs_stopped_itself,
                                               int max_steps,
                                               double convergence_tol = kEdiDefaultConvergenceTol) {
    (void)tol;
    const double ctol = edi_sanitize_convergence_tol(convergence_tol);
    const double plateau_tol = edi_decrement_plateau_tol(ctol);
    // At most 50 Newton steps; at least 10 when L-BFGS stopped on its own.
    const int kMaxPolish = std::max(0, std::min(50, std::max(max_steps, lbfgs_stopped_itself ? 10 : 0)));
    fit.newton_decrement = std::numeric_limits<double>::quiet_NaN();
    fit.decrement_plateau = false;
    if (fit.params.size() == 0 || !fit.params.allFinite() || !std::isfinite(fit.value) ||
        grad.size() != fit.params.size() || !grad.allFinite()) {
        fit.converged = false;
        return;
    }
    Eigen::VectorXd params = fit.params;
    double value = fit.value;
    bool converged = false;
    bool plateau = false;
    bool last_step_full = false;
    double lambda = std::numeric_limits<double>::quiet_NaN();
    double prev_lambda = std::numeric_limits<double>::infinity();
    int n_steps = 0;
    for (int it = 0; it <= kMaxPolish; ++it) {
        edi_check_R_user_interrupt_every(it);
        // The verdict uses the observed Hessian only (a stationary point where it is not positive definite is no
        // maximum); the expected information, where the functor has one, only supplies a Fisher-scoring step.
        NewtonDecrementResult nd = newton_decrement(grad, objective_hessian_for_convergence(fun, params));
        const bool observed_ok = nd.ok;
        if constexpr (has_expected_hessian_method<F>::value) {
            if (!nd.ok) nd = newton_decrement(grad, fun.expected_hessian(params));
        }
        if (!nd.ok) {
            // No positive-definite curvature here: no verdict, so not converged.
            lambda = std::numeric_limits<double>::quiet_NaN();
            break;
        }
        lambda = observed_ok ? newton_decrement_lambda(nd.lambda2) : std::numeric_limits<double>::quiet_NaN();
        if (observed_ok && lambda <= ctol) { converged = true; break; }
        if (observed_ok && n_steps > 0 && last_step_full && lambda <= plateau_tol && !(lambda < 0.5 * prev_lambda)) {
            // A full Newton step no longer lowers lambda: the rounding floor.
            converged = true;
            plateau = true;
            break;
        }
        if (it == kMaxPolish) break;
        double t = 1.0;
        bool accepted = false;
        const double gnorm = grad.norm();
        while (t > 1e-4) {
            Eigen::VectorXd cand = params - t * nd.step;
            Eigen::VectorXd g_c(cand.size());
            const double v_c = fun(cand, g_c);
            if (std::isfinite(v_c) && g_c.allFinite()) {
                const bool decreased = v_c < value;
                const bool flat_but_better = t == 1.0 &&
                    v_c <= value + 1e-13 * std::max(1.0, std::abs(value)) && g_c.norm() < gnorm;
                if (decreased || flat_but_better) {
                    params = cand;
                    value = v_c;
                    grad = g_c;
                    accepted = true;
                    break;
                }
            }
            t *= 0.5;
        }
        if (!accepted) {
            // No step lowers the objective any more: accept only a rounding plateau.
            if (observed_ok && lambda <= plateau_tol) { converged = true; plateau = true; }
            break;
        }
        last_step_full = (t == 1.0);
        prev_lambda = observed_ok ? lambda : std::numeric_limits<double>::infinity();
        ++n_steps;
    }
    fit.params = params;
    fit.value = value;
    fit.gradient_norm = grad.norm();
    fit.niter += n_steps;
    fit.converged = converged;
    fit.newton_decrement = lambda;
    fit.decrement_plateau = converged && plateau;
}

// v1.0.7-TODO-207 (F2): thrown out of LBFGSpp by LbfgsStartCheckFunctor when the
// start point's value or gradient is non-finite; carries what was evaluated there.
struct LbfgsNonFiniteStart {
    double value;
    double gradient_norm;
};

// v1.0.7-TODO-207 (F2): LBFGSpp evaluates the start first and does not check it,
// so from a NaN start it ran all maxit iterations (each line search using up its
// trials) and the result looked like an iteration cap. This wrapper checks that
// first evaluation (the one LBFGSpp makes anyway, so a finite fit costs no extra
// call) and aborts the run when it is non-finite. Later calls pass through.
template <typename F>
class LbfgsStartCheckFunctor {
private:
    F& m_fun;
    bool m_first;

public:
    explicit LbfgsStartCheckFunctor(F& fun) : m_fun(fun), m_first(true) {}

    double operator()(const Eigen::VectorXd& params, Eigen::VectorXd& grad) {
        const double value = m_fun(params, grad);
        if (m_first) {
            m_first = false;
            if (!std::isfinite(value) || !grad.allFinite()) {
                throw LbfgsNonFiniteStart{value, grad.allFinite() ? grad.norm()
                                                                  : std::numeric_limits<double>::quiet_NaN()};
            }
        }
        return value;
    }
};

template <typename LikelihoodFunctor>
inline LikelihoodFitResult optimize_likelihood_lbfgs(LikelihoodFunctor& fun,
                                                     Eigen::VectorXd params,
                                                     int maxit,
                                                     double tol,
                                                     int max_linesearch = 0,
                                                     double convergence_tol = kEdiDefaultConvergenceTol) {
    LBFGSpp::LBFGSParam<double> lbfgs_params;
    lbfgs_params.epsilon = tol;
    lbfgs_params.epsilon_rel = tol;
    lbfgs_params.past = 1;
    lbfgs_params.delta = tol;
    lbfgs_params.max_iterations = maxit;
    lbfgs_params.max_linesearch = (max_linesearch > 0) ? max_linesearch : 100;
    lbfgs_params.linesearch = LBFGSpp::LBFGS_LINESEARCH_BACKTRACKING_STRONG_WOLFE;

    LBFGSpp::LBFGSSolver<double> solver(lbfgs_params);
    LikelihoodFitResult fit;
    fit.params = params;
    // v1.0.7-TODO-227: a non-finite start point fails at once, before any evaluation. The start check below tests
    // the value and gradient there, which a flat objective (e.g. every weight 0) keeps finite even at +-Inf.
    if (!params.allFinite()) {
        fit.value = std::numeric_limits<double>::quiet_NaN();
        fit.niter = 0;
        fit.converged = false;
        fit.hit_iteration_cap = false;
        return fit;
    }
    InterruptibleLikelihoodFunctor<LikelihoodFunctor> interruptible_fun(fun);
    LbfgsStartCheckFunctor<InterruptibleLikelihoodFunctor<LikelihoodFunctor>> checked_fun(interruptible_fun);
    try {
        fit.niter = solver.minimize(checked_fun, fit.params, fit.value);
        // Already tracked internally at every iteration as part of LBFGSpp's
        // own stopping check (m_gnorm); reading it back is not a new evaluation.
        fit.gradient_norm = solver.final_grad_norm();
        // converged = gradient_norm < tol OR LBFGSpp's own criterion
        // (optimizer_diagnostics_report.md TODO-4, revised 2026-08-17 after
        // finding the pure-gradient-norm rule made ordinary, correctly-fit
        // LBFGS models routinely report converged=FALSE -- on real
        // log-likelihood surfaces the objective value plateaus, satisfying
        // LBFGSpp's relative-function-decrease criterion (delta/past), well
        // before the gradient norm actually drops below a tight `tol`; that
        // is normal floating-point behavior near a flat optimum, not a
        // failure. `niter < maxit` means LBFGSpp itself stopped via one of
        // its own criteria (gradient OR function-value) rather than
        // exhausting the iteration budget -- kept as an OR'd fallback so a
        // fit isn't misclassified as unconverged just because the gradient
        // check alone is stricter than what LBFGS can practically achieve.
        //
        // v1.0.6-TODO-117 (2026-11-20): "stopped before the cap" is no longer
        // convergence by itself. The relative-decrease stop (past = 1,
        // delta = tol) also fires far from the optimum on an ill-conditioned
        // problem (large-scale or offset covariates), and those fits were
        // reported converged with a large gradient left. A run the gradient
        // test rejects is now finished by lbfgs_finish_with_newton_decrement():
        // converged iff the scale-aware Newton-decrement rule holds, after
        // damped Newton steps if needed. The old `niter < maxit` verdict is
        // kept where no decrement is available only if the gradient is
        // reasonably small relative to the objective. Fits that pass the
        // decrement rule at LBFGSpp's stop are returned unchanged.
        //
        // DECISION-v1.1.0-TODO-325: every run is judged by the scale-free rule
        // lambda <= convergence_tol (the absolute `||g|| < tol` shortcut is
        // gone: a gradient of 1e-8 is far from the MLE when the information is
        // tiny), and the finish takes the 1-2 Newton steps it needs. A finish
        // that throws leaves the L-BFGS point, not converged.
        bool lbfgs_own_converged = (fit.niter < maxit);
        {
            const LikelihoodFitResult lbfgs_only = fit;
            try {
                lbfgs_finish_with_newton_decrement(fun, fit, solver.final_grad(), tol, lbfgs_own_converged,
                                                   maxit - fit.niter, convergence_tol);
#ifndef EDI_CORE_ONLY
            } catch (Rcpp::internal::InterruptedException&) {
                throw;
#endif
            } catch (...) {
                fit = lbfgs_only;
                fit.converged = false;
            }
        }
        fit.hit_iteration_cap = !lbfgs_own_converged && !fit.converged;
#ifndef EDI_CORE_ONLY
    } catch (Rcpp::internal::InterruptedException&) {
        throw;
#endif
    } catch (const LbfgsNonFiniteStart& start) {
        // v1.0.7-TODO-207 (F2): a non-finite start is a failure at once, not a
        // cap. The damped-Newton rescue below needs a finite start, so skip it.
        fit.params = params;
        fit.value = start.value;
        fit.gradient_norm = start.gradient_norm;
        fit.niter = 0;
        fit.converged = false;
        fit.hit_iteration_cap = false;
        return fit;
    } catch (...) {
        fit.value = std::numeric_limits<double>::quiet_NaN();
        fit.converged = false;
        fit.hit_iteration_cap = false;
        fit.niter = maxit;
    }
    // v1.0.7-TODO-207 (F1): the verdicts above judge the gradient (or LBFGSpp's
    // stop) alone, so a run ending at a non-finite value or point could be
    // reported converged. It never is; the rescue below may still replace it.
    if (fit.converged && (!std::isfinite(fit.value) || !fit.params.allFinite())) {
        fit.converged = false;
    }
    // v1.0.6-TODO-117: an L-BFGS run that ends non-finite (LBFGSpp's line
    // search throwing, or iterating into NaN: fast_neg_bin_cpp's smart cold
    // start with age x 1000 or age + 1e5 ran all maxit iterations to NaN) used
    // to come back NaN. Try the damped-Newton finish from the start point
    // instead (scale invariant; 2 steps to the MLE there). It replaces the
    // failure only if the rule holds; otherwise the failure stands as before.
    if (!fit.converged && (!std::isfinite(fit.value) || !fit.params.allFinite())) {
        try {
            Eigen::VectorXd p0 = params;
            Eigen::VectorXd g0(p0.size());
            const double f0 = fun(p0, g0);
            if (std::isfinite(f0) && g0.allFinite()) {
                LikelihoodFitResult rescue;
                rescue.params = p0;
                rescue.value = f0;
                rescue.niter = 0;
                lbfgs_finish_with_newton_decrement(fun, rescue, g0, tol, false, maxit, convergence_tol);
                if (rescue.converged) {
                    rescue.hit_iteration_cap = false;
                    fit = rescue;
                }
            }
#ifndef EDI_CORE_ONLY
        } catch (Rcpp::internal::InterruptedException&) {
            throw;
#endif
        } catch (...) {
        }
    }
    return fit;
}

template <class F>
inline Eigen::MatrixXd hessian_for_opt(F& fun, const Eigen::VectorXd& params) {
    // Newton-Raphson uses local observed curvature. Expected information belongs
    // to Fisher scoring/IRLS and inference, not generic Newton updates.
    return fun.hessian(params);
}

inline bool is_valid_warm_start_information(const Eigen::MatrixXd& H, int expected_dim) {
    if (H.rows() != expected_dim || H.cols() != expected_dim || !H.allFinite()) {
        return false;
    }
    Eigen::MatrixXd sym = (H + H.transpose()) / 2.0;
    Eigen::LLT<Eigen::MatrixXd> llt(sym);
    return llt.info() == Eigen::Success;
}

// DECISION-v1.1.0-TODO-325: no longer used by the shared Newton driver (its verdicts are the scale-free decrement
// rule); kept for source compatibility.
// TODO-123 (optimize_likelihood_newton_false_nonconvergence.md): accept a Newton
// terminal state that stalled at (numerically) the optimum. The gradient is a
// SUM over observations, so the absolute `tol` is not scale-free; tol * lambda_max(H)
// is the gradient size that corresponds to a parameter error of ~tol
// (|theta - theta*| ~ H^-1 g). 10x slack plus an absolute cap of 1e-4.
// Returns false for any non-finite quantity, so true failures are never loosened.
template <typename LikelihoodFunctor>
inline bool newton_stalled_at_optimum(LikelihoodFunctor& fun,
                                      const Eigen::VectorXd& params,
                                      double gnorm,
                                      double tol) {
    if (!std::isfinite(gnorm)) return false;
    Eigen::MatrixXd H = hessian_for_opt(fun, params);
    if (!H.allFinite()) return false;
    Eigen::SelfAdjointEigenSolver<Eigen::MatrixXd> es(
        0.5 * (H + H.transpose()), Eigen::EigenvaluesOnly);
    if (es.info() != Eigen::Success) return false;
    const double lam_max = es.eigenvalues().cwiseAbs().maxCoeff();
    if (!std::isfinite(lam_max)) return false;
    return gnorm < std::min(1e-4, 10.0 * tol * std::max(1.0, lam_max));
}

// DECISION-v1.1.0-TODO-325: the Newton iteration itself is unchanged (it stops on |g| < tol or on the step-size
// exit, which after quadratic convergence is at machine precision), but every verdict is the scale-free rule
// lambda <= convergence_tol on the observed Hessian at the returned point: the |g| < tol exit returns only when lambda
// passes (else Newton keeps stepping with the Hessian it already has); a step-size exit whose lambda is above
// convergence_tol keeps iterating; a stalled (line search) exit, or a run of full steps that no longer lower lambda,
// is accepted only as a flagged rounding plateau (lambda <= max(1e-4, convergence_tol)). The older relative-decrement
// and Hessian-scaled gradient acceptances (v1.0.6-TODO-118, TODO-123) are gone.
template <typename LikelihoodFunctor>
inline LikelihoodFitResult optimize_likelihood_newton_impl(LikelihoodFunctor& fun,
                                                           Eigen::VectorXd params,
                                                           int maxit,
                                                           double tol,
                                                           const Eigen::MatrixXd* warm_start_hessian,
                                                           double convergence_tol = kEdiDefaultConvergenceTol) {
    (void)warm_start_hessian;
    const double ctol = edi_sanitize_convergence_tol(convergence_tol);
    const double plateau_tol = edi_decrement_plateau_tol(ctol);
    LikelihoodFitResult fit;
    fit.params = params;
    // Carries the last finite gradient norm computed inside the loop below
    // out to the non-converged fallback return, so that path can report a
    // gradient norm too without a re-evaluation.
    double last_grad_norm = std::numeric_limits<double>::quiet_NaN();
    // Set only by the line-search-failure exit; the singular-Hessian and
    // non-finite exits never set it.
    bool stalled = false;
    double prev_lambda = std::numeric_limits<double>::infinity();
    int no_progress = 0;

    for (int iter = 0; iter < maxit; ++iter) {
        edi_check_R_user_interrupt_every(iter);
        Eigen::VectorXd grad(params.size());
        double current_value = fun(params, grad);
        if (!std::isfinite(current_value) || !grad.allFinite()) break;
        double gnorm = grad.norm();
        last_grad_norm = gnorm;

        Eigen::MatrixXd H = hessian_for_opt(fun, params);
        if (!H.allFinite()) break;
        const NewtonDecrementResult nd = newton_decrement(grad, H);
        const double lambda = nd.ok ? newton_decrement_lambda(nd.lambda2) : std::numeric_limits<double>::quiet_NaN();
        if (gnorm < tol && nd.ok && lambda <= ctol) {
            fit.value = current_value;
            fit.niter = iter;
            fit.converged = true;
            fit.params = params;
            fit.gradient_norm = gnorm;
            fit.newton_decrement = lambda;
            return fit;
        }
        // Three full steps in a row that left lambda essentially unchanged (not below 0.9 of the previous value),
        // at lambda <= max(1e-4, convergence_tol): the rounding floor, accepted and flagged. Slow (linear)
        // convergence still counts as progress, and above that bound Newton keeps iterating as before.
        if (nd.ok) {
            no_progress = (lambda < 0.9 * prev_lambda) ? 0 : no_progress + 1;
            prev_lambda = lambda;
            if (no_progress >= 3 && lambda <= plateau_tol) {
                fit.value = current_value;
                fit.niter = iter;
                fit.params = params;
                fit.gradient_norm = gnorm;
                fit.newton_decrement = lambda;
                fit.converged = true;
                fit.decrement_plateau = true;
                fit.hit_iteration_cap = false;
                return fit;
            }
        }

        Eigen::FullPivLU<Eigen::MatrixXd> lu(H);
        if (!lu.isInvertible()) break;
        Eigen::VectorXd step = lu.solve(grad);
        if (!step.allFinite()) break;

        double step_scale = 1.0;
        bool accepted = false;
        int step_iter = 0;
        while (step_scale > 1e-4) {
            edi_check_R_user_interrupt_every(step_iter++);
            Eigen::VectorXd candidate = params - step_scale * step;
            double candidate_value = likelihood_value(fun, candidate);
            bool take = std::isfinite(candidate_value) && candidate_value < current_value;
            // DECISION-v1.1.0-TODO-325: near the optimum the objective's change falls below rounding (|f| large); a
            // full step that does not raise it beyond rounding and shrinks the gradient is still progress (as in
            // the L-BFGS finish), so Newton reaches lambda <= convergence_tol instead of stalling above it.
            if (!take && step_scale == 1.0 && nd.ok && std::isfinite(candidate_value) &&
                candidate_value <= current_value + 1e-13 * std::max(1.0, std::abs(current_value))) {
                Eigen::VectorXd g_c(candidate.size());
                fun(candidate, g_c);
                take = g_c.allFinite() && g_c.norm() < gnorm;
            }
            if (take) {
                params = candidate;
                fit.value = candidate_value;
                accepted = true;
                break;
            }
            step_scale *= 0.5;
        }
        if (!accepted) { stalled = true; break; }
        if (step_scale < 1.0) no_progress = 0;  // a damped step is no evidence of a rounding floor

        fit.niter = iter + 1;
        if ((step_scale * step).norm() < tol) {
            // Step-size exit: judged at the post-step point by the scale-free
            // rule (one gradient and one Hessian). Above convergence_tol the
            // iteration continues (the parameters may be on a scale where a step
            // below `tol` is still many standard errors).
            double lambda_post = std::numeric_limits<double>::quiet_NaN();
            const bool ok_post = likelihood_newton_decrement_converged(fun, params, tol, ctol, &lambda_post);
            Eigen::VectorXd grad_post(params.size());
            fun(params, grad_post);
            last_grad_norm = grad_post.allFinite() ? grad_post.norm() : last_grad_norm;
            if (ok_post || !std::isfinite(lambda_post)) {
                fit.params = params;
                fit.gradient_norm = last_grad_norm;
                fit.newton_decrement = lambda_post;
                fit.converged = ok_post;
                fit.hit_iteration_cap = (fit.niter >= maxit) && !fit.converged;
                return fit;
            }
        }
    }

    // Every other exit (non-finite gradient/Hessian, singular Hessian,
    // line-search failure, maxit, step-size exits above convergence_tol at the
    // cap) is judged at the returned point. A FullPivLU "singular" exit on badly
    // scaled columns (age + 1e5) passes when the equilibrated Hessian is positive
    // definite and lambda is small; a stalled exit (no step lowers the
    // objective) is accepted as a flagged rounding plateau up to
    // max(1e-4, convergence_tol); a non-finite point or a non-PD Hessian fails.
    fit.params = params;
    fit.value = likelihood_value(fun, params);
    double lambda_end = std::numeric_limits<double>::quiet_NaN();
    const bool ok_end = std::isfinite(last_grad_norm) &&
        likelihood_newton_decrement_converged(fun, params, tol, ctol, &lambda_end);
    const bool plateau_end = !ok_end && stalled && std::isfinite(lambda_end) && lambda_end <= plateau_tol;
    fit.converged = ok_end || plateau_end;
    fit.decrement_plateau = plateau_end;
    fit.newton_decrement = lambda_end;
    fit.hit_iteration_cap = (fit.niter >= maxit) && !fit.converged;
    fit.gradient_norm = last_grad_norm;
    return fit;
}

// v1.0.7-TODO-227: the Newton verdicts judge the gradient, so a point where a flat objective has a zero gradient
// (every weight 0) read as converged even when the point was +-Inf or NaN. A non-finite start now fails at once,
// before any evaluation, and a run that ends at a non-finite point (a step that overflowed) is never converged or
// capped. Finite runs are unchanged.
template <typename LikelihoodFunctor>
inline LikelihoodFitResult optimize_likelihood_newton(LikelihoodFunctor& fun,
                                                      Eigen::VectorXd params,
                                                      int maxit,
                                                      double tol,
                                                      const Eigen::MatrixXd* warm_start_hessian = nullptr,
                                                      double convergence_tol = kEdiDefaultConvergenceTol) {
    if (!params.allFinite()) {
        LikelihoodFitResult fit;
        fit.params = params;
        fit.value = std::numeric_limits<double>::quiet_NaN();
        fit.niter = 0;
        fit.converged = false;
        fit.hit_iteration_cap = false;
        return fit;
    }
    LikelihoodFitResult fit = optimize_likelihood_newton_impl(fun, std::move(params), maxit, tol, warm_start_hessian,
                                                              convergence_tol);
    if (!fit.params.allFinite()) {
        fit.converged = false;
        fit.hit_iteration_cap = false;
    }
    return fit;
}

template <typename LikelihoodFunctor>
inline LikelihoodFitResult optimize_likelihood_newton_then_lbfgs(LikelihoodFunctor& fun,
                                                                 Eigen::VectorXd params,
                                                                 int maxit,
                                                                 double tol,
                                                                 int max_linesearch = 0,
                                                                 const Eigen::MatrixXd* warm_start_hessian = nullptr,
                                                                 double convergence_tol = kEdiDefaultConvergenceTol) {
    LikelihoodFitResult newton_fit = optimize_likelihood_newton(fun, params, maxit, tol, warm_start_hessian,
                                                                convergence_tol);
    if (newton_fit.converged) {
        return newton_fit;
    }

    try {
        LikelihoodFitResult lbfgs_fit = optimize_likelihood_lbfgs(fun, newton_fit.params, maxit, tol, max_linesearch,
                                                                  convergence_tol);
        if (lbfgs_fit.converged) {
            return lbfgs_fit;
        }
        if (std::isfinite(lbfgs_fit.value) &&
            (!std::isfinite(newton_fit.value) || lbfgs_fit.value < newton_fit.value)) {
            return lbfgs_fit;
        }
#ifndef EDI_CORE_ONLY
    } catch (Rcpp::internal::InterruptedException&) {
        throw;
#endif
    } catch (...) {
        // Keep the best damped-Newton result when the fallback optimizer also fails.
    }

    return newton_fit;
}

template <typename FullFunctor>
inline LikelihoodFitResult optimize_fixed_likelihood_lbfgs(FullFunctor& fun,
                                                           Eigen::VectorXd params,
                                                           const FixedParamSpec& fixed_spec,
                                                           int maxit,
                                                           double tol,
                                                           int max_linesearch = 0,
                                                           double convergence_tol = kEdiDefaultConvergenceTol) {
    params = apply_fixed_values(params, fixed_spec);
    Eigen::VectorXd params_free = subset_vector(params, fixed_spec.free_idx);
    FixedParameterFunctor<FullFunctor> fixed_fun(fun, fixed_spec, params);
    LikelihoodFitResult fit = optimize_likelihood_lbfgs(fixed_fun, params_free, maxit, tol, (max_linesearch > 0 ? max_linesearch : 100),
                                                        convergence_tol);
    fit.params = fixed_fun.expand(fit.params);
    return fit;
}

template <typename FullFunctor, typename FitFree>
inline LikelihoodFitResult optimize_fixed_likelihood_with_curvature(
    FullFunctor& fun, Eigen::VectorXd params, const FixedParamSpec& fixed_spec,
    const Eigen::MatrixXd* warm_start_hessian, FitFree fit_free) {
    params = apply_fixed_values(params, fixed_spec);
    Eigen::VectorXd params_free = subset_vector(params, fixed_spec.free_idx);
    FixedParameterFunctor<FullFunctor> fixed_fun(fun, fixed_spec, params);

    Eigen::MatrixXd H_free;
    const Eigen::MatrixXd* h_ptr = nullptr;
    if (warm_start_hessian != nullptr) {
        H_free = subset_matrix(*warm_start_hessian, fixed_spec.free_idx, fixed_spec.free_idx);
        if (is_valid_warm_start_information(H_free, params_free.size())) {
            h_ptr = &H_free;
        }
    }

    LikelihoodFitResult fit = fit_free(fixed_fun, params_free, h_ptr);
    fit.params = fixed_fun.expand(fit.params);
    return fit;
}

template <typename FullFunctor>
inline LikelihoodFitResult optimize_fixed_likelihood_newton(FullFunctor& fun,
                                                            Eigen::VectorXd params,
                                                            const FixedParamSpec& fixed_spec,
                                                            int maxit,
                                                            double tol,
                                                            const Eigen::MatrixXd* warm_start_hessian = nullptr,
                                                            double convergence_tol = kEdiDefaultConvergenceTol) {
    return optimize_fixed_likelihood_with_curvature(fun, std::move(params), fixed_spec, warm_start_hessian,
        [&](auto& fixed_fun, const Eigen::VectorXd& params_free, const Eigen::MatrixXd* h_ptr) {
            return optimize_likelihood_newton(fixed_fun, params_free, maxit, tol, h_ptr, convergence_tol);
        });
}

template <typename FullFunctor>
inline LikelihoodFitResult optimize_fixed_likelihood(FullFunctor& fun,
                                                     Eigen::VectorXd params,
                                                     const FixedParamSpec& fixed_spec,
                                                     int maxit,
                                                     double tol,
                                                     const std::string& optimization_alg,
                                                     const std::string& default_optimization_alg,
                                                     int max_linesearch = 0,
                                                     const Eigen::MatrixXd* warm_start_hessian = nullptr,
                                                     double convergence_tol = kEdiDefaultConvergenceTol) {
    std::string alg = normalize_optimizer_algorithm(optimization_alg, default_optimization_alg, false);
    if (alg == "lbfgs") {
        return optimize_fixed_likelihood_lbfgs(fun, params, fixed_spec, maxit, tol, max_linesearch, convergence_tol);
    }
    return optimize_fixed_likelihood_with_curvature(fun, std::move(params), fixed_spec, warm_start_hessian,
        [&](auto& fixed_fun, const Eigen::VectorXd& params_free, const Eigen::MatrixXd* h_ptr) {
            return optimize_likelihood_newton_then_lbfgs(fixed_fun, params_free, maxit, tol, max_linesearch, h_ptr,
                                                         convergence_tol);
        });
}

template <typename LikelihoodFunctor>
inline LikelihoodFitResult optimize_likelihood(LikelihoodFunctor& fun,
                                               Eigen::VectorXd params,
                                               int maxit,
                                               double tol,
                                               const std::string& optimization_alg,
                                               const std::string& default_optimization_alg,
                                               int max_linesearch = 0,
                                               const Eigen::MatrixXd* warm_start_hessian = nullptr,
                                               double convergence_tol = kEdiDefaultConvergenceTol) {
    std::string alg = normalize_optimizer_algorithm(optimization_alg, default_optimization_alg, false);
    if (alg == "lbfgs") {
        return optimize_likelihood_lbfgs(fun, params, maxit, tol, max_linesearch, convergence_tol);
    }
    return optimize_likelihood_newton_then_lbfgs(fun, params, maxit, tol, max_linesearch, warm_start_hessian,
                                                 convergence_tol);
}

// DECISION-v1.1.0-TODO-324c (owner ruling 2026-12-16): the shared stopping rule's boundary case for a variance
// component at sigma -> 0. A random-effect kernel parametrizes the standard deviation as log sigma and clamps it at
// a lower bound (e.g. -8); when the MLE is sigma = 0 the optimizer runs log sigma down to that clamp, where the
// information is singular in log sigma, so the rule above (lambda = sqrt(g' H^-1 g) <= convergence_tol) gives no
// verdict and the fit is not converged. Such a fit is certified on the remaining (free) block, the KKT conditions
// of the problem in v = sigma^2 >= 0:
//   (1) every log sigma within `near` of its clamp is moved to the clamp (this may not raise the objective by more
//       than 1e-6 relative; at a real boundary optimum it lowers it), held there, and the other free parameters are
//       refitted with the shared optimizer, which must pass lambda <= convergence_tol on that block and not raise
//       the objective beyond rounding;
//   (2) at the refitted point the derivative in v points out of the feasible region: d f / d v >= 0 (f the negative
//       log-likelihood), computed from the log-sigma gradient as d f / d v = (d f / d log sigma) / (2 v). A negative
//       value is tolerated only when it is within convergence_tol in SE units, |d f / d v| / sqrt(d2 f / d v2) <=
//       convergence_tol, the curvature taken from the same derivative one unit of log sigma above the clamp;
//       otherwise the likelihood rises into the interior and the boundary is not the maximum.
// Returns certified = false (and leaves the caller's verdict alone) unless both hold. On success `fit` holds the
// boundary fit (the clamped log sigma values included) and `spec` the caller's fixed parameters plus the clamped
// ones, so the caller can invert the free block of the information for its covariance (the variance component's
// own SE is undefined at the boundary). Kernels whose log sigma carries the soft barrier of `_glmm_engine.h`
// (|log sigma| > 5) do not reach this case: the barrier makes their penalized optimum interior with a positive
// definite Hessian. The sigma -> infinity end is not covered (DECISION-v1.1.0-TODO-325d).
struct EdiVarianceLowerBound {
    int index;      // zero-based position of log sigma in the parameter vector
    double lower;   // the kernel's clamp for log sigma
};

struct EdiVarianceBoundaryCertification {
    bool certified = false;
    LikelihoodFitResult fit;
    FixedParamSpec spec;
    std::vector<int> at_bound;  // zero-based indices held at their clamps
};

template <typename FullFunctor>
inline EdiVarianceBoundaryCertification certify_variance_lower_bound(
    FullFunctor& fun, const LikelihoodFitResult& fit, const FixedParamSpec& fixed_spec,
    const std::vector<EdiVarianceLowerBound>& bounds, int maxit, double tol,
    double convergence_tol = kEdiDefaultConvergenceTol, double near = 3.0) {
    EdiVarianceBoundaryCertification out;
    const int n_par = static_cast<int>(fit.params.size());
    if (n_par == 0 || !fit.params.allFinite() || !std::isfinite(fit.value)) return out;
    const double ctol = edi_sanitize_convergence_tol(convergence_tol);
    std::vector<char> is_fixed(n_par, 0);
    for (int i = 0; i < fixed_spec.fixed_idx.size(); ++i) is_fixed[fixed_spec.fixed_idx[i]] = 1;
    Eigen::VectorXd par_c = fit.params;
    for (const EdiVarianceLowerBound& b : bounds) {
        if (b.index < 0 || b.index >= n_par || is_fixed[b.index] || !std::isfinite(b.lower)) continue;
        if (fit.params[b.index] <= b.lower + near) {
            out.at_bound.push_back(b.index);
            par_c[b.index] = b.lower;
        }
    }
    if (out.at_bound.empty()) return out;
    std::vector<int> fix_list;
    std::vector<double> fix_vals;
    for (int k = 0; k < n_par; ++k) {
        const bool held = is_fixed[k] ||
            std::find(out.at_bound.begin(), out.at_bound.end(), k) != out.at_bound.end();
        if (held) { fix_list.push_back(k + 1); fix_vals.push_back(par_c[k]); }  // make_fixed_param_spec: one-based
    }
    if (static_cast<int>(fix_list.size()) >= n_par) return out;
    try {
        Eigen::VectorXd grad_c(n_par);
        const double value_c = fun(par_c, grad_c);
        if (!std::isfinite(value_c) || value_c > fit.value + 1e-6 * std::max(1.0, std::abs(fit.value))) return out;
        const Eigen::VectorXi fidx = Eigen::Map<const Eigen::VectorXi>(fix_list.data(), (Eigen::Index)fix_list.size());
        const Eigen::VectorXd fval = Eigen::Map<const Eigen::VectorXd>(fix_vals.data(), (Eigen::Index)fix_vals.size());
        const FixedParamSpec spec = make_fixed_param_spec(n_par, fidx, fval);
        LikelihoodFitResult bf = optimize_fixed_likelihood(fun, par_c, spec, maxit, tol, "newton_raphson", "lbfgs", 0,
                                                           nullptr, ctol);
        if (!bf.converged || !std::isfinite(bf.value) || !bf.params.allFinite() ||
            bf.value > value_c + 1e-9 * std::max(1.0, std::abs(value_c))) return out;
        // (2) KKT sign of d f / d v at the refitted point, v = exp(2 log sigma).
        Eigen::VectorXd g0(n_par), g1(n_par);
        if (!std::isfinite(fun(bf.params, g0)) || !g0.allFinite()) return out;
        for (int k : out.at_bound) {
            const double s0 = bf.params[k];
            const double v0 = std::exp(2.0 * s0);
            const double fv0 = g0[k] / (2.0 * v0);
            if (!std::isfinite(fv0)) return out;
            if (fv0 >= 0.0) continue;
            Eigen::VectorXd p1 = bf.params;
            p1[k] = s0 + 1.0;
            if (!std::isfinite(fun(p1, g1)) || !std::isfinite(g1[k])) return out;
            const double v1 = std::exp(2.0 * p1[k]);
            const double curv = (g1[k] / (2.0 * v1) - fv0) / (v1 - v0);
            if (!(std::isfinite(curv) && curv > 0.0 && -fv0 / std::sqrt(curv) <= ctol)) return out;
        }
        bf.hit_iteration_cap = false;
        bf.niter += fit.niter;
        out.fit = bf;
        out.spec = spec;
        out.certified = true;
    } catch (...) {
        out.certified = false;
    }
    return out;
}

// ---------------------------------------------------------------------------------------------------------------
// One-dimensional root finding and minimization (Brent). Written from the algorithm descriptions in R. P. Brent,
// "Algorithms for Minimization without Derivatives", Prentice-Hall (1973): procedure `zero` (ch. 4) and procedure
// `localmin` (ch. 5). Tolerance conventions follow Forsythe, Malcolm & Moler (1977) `zeroin`/`fmin`, the convention
// R's uniroot() and optimize() use, so results agree with them to within `tol`:
//   root:     stop when |c - b| / 2 <= 2 * DBL_EPSILON * |b| + tol / 2, or f(b) == 0;
//   minimum:  stop when |x - m| <= 2 * tol1 - (b - a) / 2, tol1 = sqrt(DBL_EPSILON) * |x| + tol / 3.
// No exceptions: failures are reported via `status` (the caller decides whether to stop/warn). As in R, f = +Inf is
// replaced by DBL_MAX and f = -Inf by -DBL_MAX (counted in n_nonfinite_replaced); f = NaN stops the search with
// status EDI_BRENT_NONFINITE (R errors with "invalid function value"). `iterations` counts evaluations of f made
// after the initial one(s), which is what uniroot()'s `iter` reports.
// ---------------------------------------------------------------------------------------------------------------
enum EdiBrentStatus : int {
    EDI_BRENT_CONVERGED = 0,
    EDI_BRENT_MAXIT = 1,           // maxit evaluations used without meeting the tolerance
    EDI_BRENT_NO_SIGN_CHANGE = 2,  // root: f(a), f(b) both nonzero with the same sign
    EDI_BRENT_NONFINITE = 3,       // f returned NaN
    EDI_BRENT_BAD_INPUT = 4        // non-finite a/b, tol <= 0 or maxit < 0
};

struct EdiBrentRootResult {
    double root = std::numeric_limits<double>::quiet_NaN();
    double f_root = std::numeric_limits<double>::quiet_NaN();
    int iterations = 0;
    bool converged = false;
    double estim_prec = std::numeric_limits<double>::quiet_NaN(); // width |c - b| of the final bracket
    // Other end c of the final bracket [root, bracket_other] (f_root, f_other of opposite sign, or f_root == 0), so
    // a caller can return the conservative side, or after EDI_BRENT_NONFINITE probe the bracket and restart.
    double bracket_other = std::numeric_limits<double>::quiet_NaN();
    double f_other = std::numeric_limits<double>::quiet_NaN();
    int status = EDI_BRENT_BAD_INPUT;
    int n_nonfinite_replaced = 0;
};

struct EdiBrentMinResult {
    double xmin = std::numeric_limits<double>::quiet_NaN();
    double fmin = std::numeric_limits<double>::quiet_NaN();
    int iterations = 0;
    bool converged = false;
    int status = EDI_BRENT_BAD_INPUT;
    int n_nonfinite_replaced = 0;
};

// R's replacement rule for non-finite objective values; returns false on NaN.
inline bool edi_brent_sanitize(double& v, int& n_replaced) {
    if (std::isfinite(v)) return true;
    if (std::isnan(v)) return false;
    v = v > 0 ? std::numeric_limits<double>::max() : -std::numeric_limits<double>::max();
    ++n_replaced;
    return true;
}

inline double edi_brent_default_tol() { return std::pow(std::numeric_limits<double>::epsilon(), 0.25); }

// Root of f in [a, b] (either order) given f(a) = fa and f(b) = fb, which must not have the same strict sign.
// bisection_only = true takes a midpoint step every iteration (same bracket bookkeeping and stopping rule).
template <typename F>
inline EdiBrentRootResult edi_brent_root(F&& f, double a, double b, double fa, double fb,
                                         double tol = edi_brent_default_tol(), int maxit = 1000,
                                         bool bisection_only = false) {
    EdiBrentRootResult res;
    if (!std::isfinite(a) || !std::isfinite(b) || !(tol > 0) || maxit < 0) return res;
    if (!edi_brent_sanitize(fa, res.n_nonfinite_replaced) || !edi_brent_sanitize(fb, res.n_nonfinite_replaced)) {
        res.status = EDI_BRENT_NONFINITE;
        return res;
    }
    const double eps = std::numeric_limits<double>::epsilon();
    if (fa == 0.0 || fb == 0.0) {
        res.root = res.bracket_other = fa == 0.0 ? a : b;
        res.f_root = res.f_other = 0.0;
        res.estim_prec = 0.0;
        res.converged = true;
        res.status = EDI_BRENT_CONVERGED;
        return res;
    }
    if ((fa > 0) == (fb > 0)) {
        res.status = EDI_BRENT_NO_SIGN_CHANGE;
        return res;
    }
    // b is the best estimate, c the contrapoint (f(b), f(c) of opposite sign), a the previous b.
    double c = a, fc = fa, d = b - a, e = d;
    for (;;) {
        if (std::fabs(fc) < std::fabs(fb)) {
            a = b; b = c; c = a;
            fa = fb; fb = fc; fc = fa;
        }
        const double tol1 = 2.0 * eps * std::fabs(b) + 0.5 * tol;
        const double m = 0.5 * (c - b);
        res.root = b;
        res.f_root = fb;
        res.estim_prec = std::fabs(c - b);
        res.bracket_other = c;
        res.f_other = fc;
        if (std::fabs(m) <= tol1 || fb == 0.0) {
            res.converged = true;
            res.status = EDI_BRENT_CONVERGED;
            return res;
        }
        if (res.iterations >= maxit) {
            res.status = EDI_BRENT_MAXIT;
            return res;
        }
        if (bisection_only || std::fabs(e) < tol1 || std::fabs(fa) <= std::fabs(fb)) {
            d = e = m; // bisection
        } else {
            // Secant (a == c) or inverse quadratic interpolation through (a, fa), (b, fb), (c, fc).
            double p, q, s = fb / fa;
            if (a == c) {
                p = 2.0 * m * s;
                q = 1.0 - s;
            } else {
                const double qq = fa / fc, r = fb / fc;
                p = s * (2.0 * m * qq * (qq - r) - (b - a) * (r - 1.0));
                q = (qq - 1.0) * (r - 1.0) * (s - 1.0);
            }
            if (p > 0) q = -q; else p = -p;
            s = e;
            e = d;
            if (2.0 * p < 3.0 * m * q - std::fabs(tol1 * q) && p < std::fabs(0.5 * s * q)) {
                d = p / q;
            } else {
                d = e = m;
            }
        }
        a = b;
        fa = fb;
        b += std::fabs(d) > tol1 ? d : (m > 0 ? tol1 : -tol1);
        fb = f(b);
        ++res.iterations;
        if (!edi_brent_sanitize(fb, res.n_nonfinite_replaced)) {
            res.status = EDI_BRENT_NONFINITE; // root/f_root keep the last finite best estimate
            return res;
        }
        if ((fb > 0) == (fc > 0)) {
            c = a; fc = fa;
            d = e = b - a;
        }
    }
}

// Same, evaluating f at both endpoints first (as uniroot() does).
template <typename F>
inline EdiBrentRootResult edi_brent_root(F&& f, double a, double b,
                                         double tol = edi_brent_default_tol(), int maxit = 1000) {
    if (!std::isfinite(a) || !std::isfinite(b)) return EdiBrentRootResult{};
    const double fa = f(a), fb = f(b);
    return edi_brent_root(f, a, b, fa, fb, tol, maxit);
}

// ITP (Interpolate, Truncate, Project) root finder: I. F. D. Oliveira and R. H. C. Takahashi (2020), "An Enhancement
// of the Bisection Method Average Performance Preserving Minmax Optimality", ACM Trans. Math. Softw. 47(1), Article 5.
// Each step takes the regula falsi point, truncates it toward the midpoint by kappa1 * |b - a|^kappa2, and projects it
// onto the ball around the midpoint that still guarantees at most n_{1/2} + n0 evaluations (n_{1/2} = bisection's
// count). Defaults kappa1 = 0.2 / (b0 - a0), kappa2 = 2, n0 = 1, the commonly quoted recommendation: kappa2 = 2 is
// inside the paper's [1, 1 + golden ratio) and gives order sqrt(2) on smooth simple roots; n0 = 1 is the smallest slack
// that keeps superlinear convergence and costs at most one evaluation over bisection; kappa1 scaled by the initial
// width makes the truncation scale-free. Same calling convention and result struct as edi_brent_root. Tolerance: ITP's
// epsilon is tol / 2 + 2 * DBL_EPSILON * max(|a0|, |b0|) and the search stops when the bracket [root, bracket_other] is
// at most 2 * epsilon (+ a few ulps) wide, i.e. no wider than tol + rounding, as for edi_brent_root; root is the end
// with the smaller |f|. In cpp_tests/brent it needs more evaluations than Brent on smooth roots (it wins on flat and
// near-tangent ones), for every kappa1 / kappa2 / n0 setting tried, so it is not the edi_root_1d default.
template <typename F>
inline EdiBrentRootResult edi_itp_root(F&& f, double a, double b, double fa, double fb,
                                       double tol = edi_brent_default_tol(), int maxit = 1000,
                                       double kappa1 = -1.0, double kappa2 = 2.0, int n0 = 1) {
    EdiBrentRootResult res;
    if (!std::isfinite(a) || !std::isfinite(b) || !(tol > 0) || maxit < 0) return res;
    if (!edi_brent_sanitize(fa, res.n_nonfinite_replaced) || !edi_brent_sanitize(fb, res.n_nonfinite_replaced)) {
        res.status = EDI_BRENT_NONFINITE;
        return res;
    }
    if (fa == 0.0 || fb == 0.0) {
        res.root = res.bracket_other = fa == 0.0 ? a : b;
        res.f_root = res.f_other = 0.0;
        res.estim_prec = 0.0;
        res.converged = true;
        res.status = EDI_BRENT_CONVERGED;
        return res;
    }
    if ((fa > 0) == (fb > 0)) {
        res.status = EDI_BRENT_NO_SIGN_CHANGE;
        return res;
    }
    if (a > b) { std::swap(a, b); std::swap(fa, fb); }
    const double macheps = std::numeric_limits<double>::epsilon();
    const double eps_itp = 0.5 * tol + 2.0 * macheps * std::max(std::fabs(a), std::fabs(b));
    if (!(kappa1 > 0)) kappa1 = 0.2 / (b - a);
    const double n_half = std::max(0.0, std::ceil(std::log2((b - a) / (2.0 * eps_itp))));
    const double n_max = n_half + n0;
    for (int j = 0;; ++j) {
        const bool a_best = std::fabs(fa) <= std::fabs(fb);
        res.root = a_best ? a : b;
        res.f_root = a_best ? fa : fb;
        res.bracket_other = a_best ? b : a;
        res.f_other = a_best ? fb : fa;
        res.estim_prec = b - a;
        // A few ulps of slack: the projection makes the bracket exactly 2 * eps_itp, up to the rounding of mid +- r.
        if (b - a <= 2.0 * eps_itp + 4.0 * macheps * std::max(std::fabs(a), std::fabs(b))) {
            res.converged = true;
            res.status = EDI_BRENT_CONVERGED;
            return res;
        }
        if (res.iterations >= maxit) {
            res.status = EDI_BRENT_MAXIT;
            return res;
        }
        const double half = 0.5 * (b - a), mid = a + half;
        const double r = std::max(0.0, eps_itp * std::ldexp(1.0, static_cast<int>(n_max) - j) - half);
        const double delta = kappa1 * std::pow(b - a, kappa2);
        double xf = a + (b - a) * (fa / (fa - fb));           // interpolation (regula falsi)
        if (!std::isfinite(xf)) xf = mid;
        const double sigma = mid >= xf ? 1.0 : -1.0;
        const double xt = delta <= std::fabs(mid - xf) ? xf + sigma * delta : mid; // truncation
        double x = std::fabs(xt - mid) <= r ? xt : mid - sigma * r;                // projection
        if (!(x > a && x < b)) x = mid;                                             // rounding guard
        double fx = f(x);
        ++res.iterations;
        if (!edi_brent_sanitize(fx, res.n_nonfinite_replaced)) {
            res.status = EDI_BRENT_NONFINITE; // root/f_root/bracket_other keep the last finite bracket
            return res;
        }
        if (fx == 0.0) {
            res.root = res.bracket_other = x;
            res.f_root = res.f_other = 0.0;
            res.estim_prec = 0.0;
            res.converged = true;
            res.status = EDI_BRENT_CONVERGED;
            return res;
        }
        if ((fx > 0) == (fa > 0)) { a = x; fa = fx; } else { b = x; fb = fx; }
    }
}

template <typename F>
inline EdiBrentRootResult edi_itp_root(F&& f, double a, double b,
                                       double tol = edi_brent_default_tol(), int maxit = 1000) {
    if (!std::isfinite(a) || !std::isfinite(b)) return EdiBrentRootResult{};
    const double fa = f(a), fb = f(b);
    return edi_itp_root(f, a, b, fa, fb, tol, maxit);
}

// Single entry point for bracketed 1-D root finding. Default Brent: on the owner's 2026-12-14 rule ITP had to match
// Brent's accuracy and use no more evaluations per case; it used more on most smooth cases (cpp_tests/brent). Takes
// known f(a), f(b) only (no endpoint-evaluating overload), so a double maxit can never be read as an endpoint value.
enum EdiRootMethod : int { EDI_ROOT_BRENT = 0, EDI_ROOT_ITP = 1, EDI_ROOT_BISECTION = 2 };

template <typename F>
inline EdiBrentRootResult edi_root_1d(F&& f, double a, double b, double fa, double fb,
                                      double tol = edi_brent_default_tol(), int maxit = 1000,
                                      EdiRootMethod method = EDI_ROOT_BRENT) {
    if (method == EDI_ROOT_ITP) return edi_itp_root(f, a, b, fa, fb, tol, maxit);
    return edi_brent_root(f, a, b, fa, fb, tol, maxit, method == EDI_ROOT_BISECTION);
}

// Local minimum of f on [a, b] (either order) by golden section + successive parabolic interpolation. If f is not
// unimodal on [a, b] this finds a local minimum: the same one optimize() finds, since the evaluation sequence is the same.
template <typename F>
inline EdiBrentMinResult edi_brent_minimize(F&& f, double a, double b,
                                            double tol = edi_brent_default_tol(), int maxit = 1000) {
    EdiBrentMinResult res;
    if (!std::isfinite(a) || !std::isfinite(b) || !(tol > 0) || maxit < 0) return res;
    if (a > b) std::swap(a, b);
    const double golden = 0.5 * (3.0 - std::sqrt(5.0)); // squared inverse of the golden ratio
    const double eps = std::sqrt(std::numeric_limits<double>::epsilon());
    const double tol3 = tol / 3.0;
    double x = a + golden * (b - a), w = x, v = x, d = 0.0, e = 0.0;
    double fx = f(x);
    if (!edi_brent_sanitize(fx, res.n_nonfinite_replaced)) {
        res.xmin = x;
        res.fmin = fx;
        res.status = EDI_BRENT_NONFINITE;
        return res;
    }
    double fw = fx, fv = fx;
    for (;;) {
        const double m = 0.5 * (a + b);
        const double tol1 = eps * std::fabs(x) + tol3, t2 = 2.0 * tol1;
        res.xmin = x;
        res.fmin = fx;
        if (std::fabs(x - m) <= t2 - 0.5 * (b - a)) {
            res.converged = true;
            res.status = EDI_BRENT_CONVERGED;
            return res;
        }
        if (res.iterations >= maxit) {
            res.status = EDI_BRENT_MAXIT;
            return res;
        }
        double p = 0.0, q = 0.0, r = 0.0;
        if (std::fabs(e) > tol1) { // fit a parabola through x, w, v
            r = (x - w) * (fx - fv);
            q = (x - v) * (fx - fw);
            p = (x - v) * q - (x - w) * r;
            q = 2.0 * (q - r);
            if (q > 0) p = -p; else q = -q;
            r = e;
            e = d;
        }
        if (std::fabs(p) < std::fabs(0.5 * q * r) && p > q * (a - x) && p < q * (b - x)) {
            d = p / q; // parabolic step, kept at least t2 inside [a, b]
            const double u = x + d;
            if (u - a < t2 || b - u < t2) d = x < m ? tol1 : -tol1;
        } else {
            e = (x < m ? b : a) - x; // golden-section step into the larger part
            d = golden * e;
        }
        const double u = x + (std::fabs(d) >= tol1 ? d : (d > 0 ? tol1 : -tol1));
        double fu = f(u);
        ++res.iterations;
        if (!edi_brent_sanitize(fu, res.n_nonfinite_replaced)) {
            res.status = EDI_BRENT_NONFINITE; // xmin/fmin keep the best point so far
            return res;
        }
        if (fu <= fx) {
            if (u < x) b = x; else a = x;
            v = w; fv = fw;
            w = x; fw = fx;
            x = u; fx = fu;
        } else {
            if (u < x) a = u; else b = u;
            if (fu <= fw || w == x) {
                v = w; fv = fw;
                w = u; fw = fu;
            } else if (fu <= fv || v == x || v == w) {
                v = u; fv = fu;
            }
        }
    }
}

#endif
