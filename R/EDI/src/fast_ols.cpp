#ifdef EDI_CORE_ONLY
#include "_helper_functions_core.h"
#include "result_map.h"
#else
#include "_helper_functions.h"
#include "result_map_rcpp.h"
#include <RcppEigen.h>
#endif

#include "_rand_score_helpers.h"

#ifndef EDI_CORE_ONLY
using namespace Rcpp;
#endif

// Internal pure C++ logic
ModelResult fast_ols_internal(const Eigen::Ref<const Eigen::MatrixXd>& X,
                              const Eigen::Ref<const Eigen::VectorXd>& y,
                              std::optional<Eigen::VectorXi> fixed_idx = std::nullopt,
                              std::optional<Eigen::VectorXd> fixed_values = std::nullopt,
                              bool estimate_only = false) {
    const int n = X.rows();
    const int p = X.cols();
    FixedParamSpec fixed_spec = make_fixed_param_spec(p, fixed_idx, fixed_values);
    const int p_free = fixed_spec.free_idx.size();
    
    Eigen::VectorXd y_adj = y;
    for (int j = 0; j < fixed_spec.fixed_idx.size(); ++j) {
        y_adj.noalias() -= X.col(fixed_spec.fixed_idx[j]) * fixed_spec.fixed_values[j];
    }

    ModelResult res;
    res.b = Eigen::VectorXd::Zero(p);
    for (int j = 0; j < fixed_spec.fixed_idx.size(); ++j) res.b[fixed_spec.fixed_idx[j]] = fixed_spec.fixed_values[j];

    if (p_free > 0) {
        Eigen::MatrixXd XtX_free(p_free, p_free);
        Eigen::VectorXd Xty_free(p_free);
        Eigen::VectorXd beta_free;

        if (p_free == p) {
            XtX_free = symmetric_crossprod(X);
            Xty_free.noalias() = X.transpose() * y_adj;
            Eigen::LDLT<Eigen::MatrixXd> ldlt(XtX_free);
            if (ldlt.info() == Eigen::Success) {
                beta_free = ldlt.solve(Xty_free);
            } else {
                Eigen::ColPivHouseholderQR<Eigen::MatrixXd> qr(X);
                beta_free = qr.solve(y_adj);
            }
        } else {
            Eigen::MatrixXd X_free(n, p_free);
            for (int j = 0; j < p_free; ++j) X_free.col(j) = X.col(fixed_spec.free_idx[j]);
            XtX_free = symmetric_crossprod(X_free);
            Xty_free.noalias() = X_free.transpose() * y_adj;
            Eigen::LDLT<Eigen::MatrixXd> ldlt(XtX_free);
            if (ldlt.info() == Eigen::Success) {
                beta_free = ldlt.solve(Xty_free);
            } else {
                Eigen::ColPivHouseholderQR<Eigen::MatrixXd> qr(X_free);
                beta_free = qr.solve(y_adj);
            }
        }

        for (int j = 0; j < p_free; ++j) res.b[fixed_spec.free_idx[j]] = beta_free[j];
        if (!estimate_only) res.XtWX = expand_free_covariance(p, fixed_spec, XtX_free, false);
    } else {
        if (!estimate_only) res.XtWX = Eigen::MatrixXd::Zero(p, p);
    }

    if (!res.b.allFinite()) {
        res.b = Eigen::VectorXd::Constant(p, std::numeric_limits<double>::quiet_NaN());
    }
    return res;
}


// v1.1.0-TODO-300 (randomization_score_statistic_all_classes.md TODO-3): per-unit scores of the OLS treatment
// coefficient at the null fit, for the score randomization statistic T(w) = sum_i w_i r_i. X_null is the design
// with every column that contains w removed (the treatment column; for InferenceContinLin also its w x Xc
// interactions; for the KK one-likelihood class the stacked null design of kk_stacked_null_design_cpp()). The score
// of beta_T at the null is sum_i w_i e_i / sigma^2 with e the null least-squares residuals; sigma^2 is a constant
// for every redraw, so r_i = e_i. Rank-deficient X_null is projected onto the span of its independent columns.
edi::ResultMap ols_null_unit_scores_internal(const Eigen::Ref<const Eigen::MatrixXd>& X_null,
                                             const Eigen::Ref<const Eigen::VectorXd>& y) {
    if (X_null.rows() != y.size())
        throw std::invalid_argument("ols_null_unit_scores: X_null and y must have the same number of rows");
    if (!X_null.allFinite() || !y.allFinite())
        throw std::invalid_argument("ols_null_unit_scores: X_null and y must be finite");
    int rank = 0;
    const Eigen::VectorXd e = edi_rand_score::projection_residuals(X_null, y, &rank);
    return edi::ResultMap()
        .set("unit_scores", e)
        .set("rank", rank);
}

// ---------------------------------------------------------------------------------------------------------------
// edi_lm_fit: a native replacement for stats::lm.fit() / stats::lm.wfit() (owner decision 2026-12-14: no lm.fit /
// lm.wfit in package code; fast_ols-style normal equations plus an explicit rank check).
//
// Rank rule (reproduces lm.fit's choice of aliased columns). lm.fit calls LINPACK dqrdc2 with tol = 1e-7: columns
// are processed left to right, and a column whose norm remaining after projection onto the columns already kept
// falls below tol times its original norm is moved to the end (aliased). The FIRST columns of a collinear set are
// kept, later ones dropped. Here:
//   * Fast path: form X'X (X'WX on the sqrt(w)-scaled positive-weight rows) and take its UNPIVOTED Cholesky
//     factor L in the natural column order (a pivoted LDLT would reorder columns and break the left-to-right
//     correspondence). With D = diag(X'X), L_n = D^{-1/2} L is the Cholesky factor of the column-normalized
//     cross-product, and r_j = (L_n)_jj is exactly dqrdc2's remaining-norm ratio for column j when no column has
//     been dropped before it. The computed L_n is exact for a perturbation of size ~p * eps of the normalized
//     cross-product, which moves r_j^2 by a RELATIVE amount up to ~kappa_n^2 * p * eps (kappa_n = condition number
//     of the normalized X, estimated as ||L_n||_inf * ||L_n^{-1}||_inf, an overestimate). The fast path is taken only
//     when kappa_n^2 * p * eps <= 1e-2 (every r_j then known to 1%) AND every r_j >= 1e-5 (a hundred times
//     dqrdc2's tol): dqrdc2 then certainly keeps every column too, and the coefficients come from the Cholesky
//     solve. Their difference from lm.fit is of order kappa(X)^2 * 1e-16 (accepted by the owner). Column scaling
//     does not count against the gate (it is normalized away), so badly scaled but otherwise sound designs stay fast.
//     A pivot test alone is not enough: a nearly dependent earlier column inflates the error of later pivots, and
//     an exactly dependent column can then show a pivot ratio above 1e-5.
//   * Slow path (the gate fails, the factorization fails, a column is zero, or n < p): an exact port of
//     dqrdc2's limited-pivoting Householder QR on X decides the aliased set, and the kept coefficients are solved
//     from that QR (as lm.fit does), so near-collinear fits agree with lm.fit to rounding.
// Weights: as lm.wfit, weights must be finite and >= 0; rows with w == 0 are left out of the fit (their fitted
// values are x'b with aliased coefficients taken as 0) and df.residual = (#positive weights) - rank.
// ---------------------------------------------------------------------------------------------------------------
struct EdiLmFitResult {
    Eigen::MatrixXd coef;       // p x m, NaN for aliased columns
    Eigen::MatrixXd fitted;     // n x m
    Eigen::MatrixXd residuals;  // n x m (unweighted, as lm.wfit returns them)
    Eigen::VectorXi pivot;      // 0-based column order: kept columns first (in original order), then aliased
    int rank = 0;
    int n_used = 0;             // rows in the fit (positive weights)
    bool used_qr = false;       // true when the dqrdc2 slow path decided the rank
};

static constexpr double EDI_LM_FIT_DQRDC2_TOL = 1e-7;
static constexpr double EDI_LM_FIT_FAST_PATH_MIN_RATIO = 1e-5;
static constexpr double EDI_LM_FIT_FAST_PATH_MAX_REL_ERR = 1e-2;

// Exact port of LINPACK dqrdc2 (R's src/appl/dqrdc2.f): limited-pivoting Householder QR. x is overwritten with
// R's qr()$qr layout, qraux and jpvt (0-based) with qr()$qraux / qr()$pivot - 1. Returns the rank (qr()$rank).
// The loop stops once every remaining column is aliased (the Fortran goes on transforming the aliased columns);
// that changes only the trailing aliased columns of x and their qraux entries, which no consumer here reads
// (dqrsl and dqrqy use only the first rank Householder transformations).
static int edi_dqrdc2_factor(Eigen::MatrixXd& x, double tol, Eigen::VectorXi& jpvt, Eigen::VectorXd& qraux) {
    const int n = static_cast<int>(x.rows());
    const int p = static_cast<int>(x.cols());
    qraux.resize(p);
    Eigen::VectorXd work1(p), work2(p);
    jpvt.resize(p);
    for (int j = 0; j < p; ++j) {
        jpvt[j] = j;
        qraux[j] = x.col(j).norm();
        work1[j] = qraux[j];
        work2[j] = (qraux[j] == 0.0) ? 1.0 : qraux[j];
    }
    const int lup = std::min(n, p);
    int k = p + 1;  // 1-based, as in the Fortran
    for (int l1 = 1; l1 <= lup; ++l1) {
        const int l = l1 - 1;
        // Cycle negligible columns to the end (limited pivoting).
        while (!(l1 >= k || qraux[l] >= work2[l] * tol)) {
            Eigen::VectorXd t = x.col(l);
            for (int j = l + 1; j < p; ++j) x.col(j - 1) = x.col(j);
            x.col(p - 1) = t;
            const int ii = jpvt[l];
            const double tq = qraux[l], tw1 = work1[l], tw2 = work2[l];
            for (int j = l + 1; j < p; ++j) {
                jpvt[j - 1] = jpvt[j];
                qraux[j - 1] = qraux[j];
                work1[j - 1] = work1[j];
                work2[j - 1] = work2[j];
            }
            jpvt[p - 1] = ii;
            qraux[p - 1] = tq;
            work1[p - 1] = tw1;
            work2[p - 1] = tw2;
            --k;
        }
        if (l1 >= k) break;  // every remaining column is aliased; k can no longer change
        if (l1 == n) continue;
        const int len = n - l;
        double nrmxl = x.col(l).tail(len).norm();
        if (nrmxl == 0.0) continue;
        if (x(l, l) != 0.0) nrmxl = std::copysign(nrmxl, x(l, l));
        x.col(l).tail(len) /= nrmxl;
        x(l, l) = 1.0 + x(l, l);
        for (int j = l + 1; j < p; ++j) {
            const double t = -x.col(l).tail(len).dot(x.col(j).tail(len)) / x(l, l);
            x.col(j).tail(len) += t * x.col(l).tail(len);
            if (qraux[j] != 0.0) {
                double tt = 1.0 - std::pow(std::fabs(x(l, j)) / qraux[j], 2);
                tt = std::max(tt, 0.0);
                if (std::fabs(tt) < 1e-6) {
                    qraux[j] = x.col(j).tail(len - 1).norm();
                    work1[j] = qraux[j];
                } else {
                    qraux[j] = qraux[j] * std::sqrt(tt);
                }
            }
        }
        qraux[l] = x(l, l);
        x(l, l) = -nrmxl;
    }
    return std::min(k - 1, n);
}

// edi_dqrdc2_factor() followed by the dqrsl Q'y step and the back-solve on the kept columns. x is overwritten.
// Returns the rank; coef_kept (rank x m) is in pivot order.
static int edi_lm_fit_dqrdc2_solve(Eigen::MatrixXd& x, const Eigen::MatrixXd& Y, double tol,
                                   Eigen::VectorXi& jpvt, Eigen::MatrixXd& coef_kept) {
    const int n = static_cast<int>(x.rows());
    Eigen::VectorXd qraux;
    const int rank = edi_dqrdc2_factor(x, tol, jpvt, qraux);
    // dqrsl: qty = Q'Y using the first min(rank, n - 1) Householder transformations.
    Eigen::MatrixXd qty = Y;
    const int ju = std::min(rank, n - 1);
    for (int j = 0; j < ju; ++j) {
        if (qraux[j] == 0.0) continue;
        const int len = n - j;
        const double diag = x(j, j);
        x(j, j) = qraux[j];
        for (int c = 0; c < qty.cols(); ++c) {
            const double t = -x.col(j).tail(len).dot(qty.col(c).tail(len)) / x(j, j);
            qty.col(c).tail(len) += t * x.col(j).tail(len);
        }
        x(j, j) = diag;
    }
    coef_kept = x.topLeftCorner(rank, rank).triangularView<Eigen::Upper>().solve(qty.topRows(rank));
    return rank;
}

// ---------------------------------------------------------------------------------------------------------------
// edi_null_space: native replacement for MASS::Null(M) (v1.2.0 work: removing the last MASS::Null call, from
// edi_binomial_bound_kkt_core()). Returns an orthonormal basis of the orthogonal complement of the column space of
// the n x p matrix M, computed exactly as MASS::Null does: qr(M) by LINPACK dqrdc2 with tol = 1e-7 (shared port
// above, so the rank decision is R's), then columns rank+1..n of qr.Q(complete = TRUE), i.e. dqrqy (dqrsl job
// 10000) applied to the identity with the first min(rank, n - 1) Householder transformations in reverse order.
// The columns therefore match MASS::Null to rounding, signs included. Full column rank n gives an n x 0 matrix.
// Rank 0 (M is zero, or has no columns): the complement is all of R^n and the n x n identity is returned. This
// deliberately differs from MASS::Null, which returns only the first ncol(M) columns of the identity in that case
// (and errors when ncol(M) > n). Non-finite M throws.
// ---------------------------------------------------------------------------------------------------------------
Eigen::MatrixXd edi_null_space_internal(const Eigen::Ref<const Eigen::MatrixXd>& M) {
    if (!M.allFinite()) throw std::invalid_argument("edi_null_space: NA/NaN/Inf in 'M'");
    const int n = static_cast<int>(M.rows());
    if (n == 0) return Eigen::MatrixXd(0, 0);
    if (M.cols() == 0) return Eigen::MatrixXd::Identity(n, n);
    Eigen::MatrixXd x = M;
    Eigen::VectorXi jpvt;
    Eigen::VectorXd qraux;
    const int rank = edi_dqrdc2_factor(x, EDI_LM_FIT_DQRDC2_TOL, jpvt, qraux);
    if (rank == 0) return Eigen::MatrixXd::Identity(n, n);
    // Only columns rank..n-1 of Q = H_1 ... H_ju are needed: apply the transformations to those identity columns.
    const int m = n - rank;
    Eigen::MatrixXd Q = Eigen::MatrixXd::Zero(n, m);
    for (int c = 0; c < m; ++c) Q(rank + c, c) = 1.0;
    const int ju = std::min(rank, n - 1);
    for (int j = ju - 1; j >= 0; --j) {
        if (qraux[j] == 0.0) continue;
        const int len = n - j;
        const double diag = x(j, j);
        x(j, j) = qraux[j];
        for (int c = 0; c < m; ++c) {
            const double t = -x.col(j).tail(len).dot(Q.col(c).tail(len)) / x(j, j);
            Q.col(c).tail(len) += t * x.col(j).tail(len);
        }
        x(j, j) = diag;
    }
    return Q;
}

EdiLmFitResult edi_lm_fit_internal(const Eigen::Ref<const Eigen::MatrixXd>& X,
                                   const Eigen::Ref<const Eigen::MatrixXd>& Y,
                                   const Eigen::VectorXd* w = nullptr) {
    const int n = static_cast<int>(X.rows());
    const int p = static_cast<int>(X.cols());
    const int m = static_cast<int>(Y.cols());
    if (Y.rows() != n) throw std::invalid_argument("edi_lm_fit: incompatible dimensions");
    if (n == 0) throw std::invalid_argument("edi_lm_fit: 0 (non-NA) cases");
    if (!X.allFinite()) throw std::invalid_argument("edi_lm_fit: NA/NaN/Inf in 'x'");
    if (!Y.allFinite()) throw std::invalid_argument("edi_lm_fit: NA/NaN/Inf in 'y'");

    // Rows in the fit and their sqrt-weights.
    Eigen::MatrixXd Xs_store, Ys_store;
    bool weighted = false;
    if (w != nullptr) {
        if (w->size() != n) throw std::invalid_argument("edi_lm_fit: incompatible dimensions");
        for (int i = 0; i < n; ++i) {
            if (!std::isfinite((*w)[i]) || (*w)[i] < 0.0)
                throw std::invalid_argument("edi_lm_fit: missing or negative weights not allowed");
        }
        weighted = true;
        int n_pos = 0;
        for (int i = 0; i < n; ++i) if ((*w)[i] > 0.0) ++n_pos;
        if (n_pos == 0) throw std::invalid_argument("edi_lm_fit: 0 (non-NA) cases");
        Xs_store.resize(n_pos, p);
        Ys_store.resize(n_pos, m);
        for (int i = 0, r = 0; i < n; ++i) {
            if ((*w)[i] > 0.0) {
                const double sw = std::sqrt((*w)[i]);
                Xs_store.row(r) = X.row(i) * sw;
                Ys_store.row(r) = Y.row(i) * sw;
                ++r;
            }
        }
    }
    const Eigen::Ref<const Eigen::MatrixXd> Xs = weighted ? Eigen::Ref<const Eigen::MatrixXd>(Xs_store) : X;
    const Eigen::Ref<const Eigen::MatrixXd> Ys = weighted ? Eigen::Ref<const Eigen::MatrixXd>(Ys_store) : Y;
    const int n_used = static_cast<int>(Xs.rows());

    EdiLmFitResult res;
    res.n_used = n_used;
    res.coef = Eigen::MatrixXd::Constant(p, m, std::numeric_limits<double>::quiet_NaN());
    bool done = false;
    if (p == 0) {
        res.rank = 0;
        res.pivot.resize(0);
        done = true;
    } else if (n_used >= p) {
        const Eigen::MatrixXd XtX = symmetric_crossprod(Xs);
        Eigen::LLT<Eigen::MatrixXd> llt(XtX);
        if (llt.info() == Eigen::Success) {
            bool clear = true;
            Eigen::MatrixXd Ln = llt.matrixL();
            for (int j = 0; j < p && clear; ++j) {
                const double djj = XtX(j, j);
                if (!(djj > 0.0)) { clear = false; break; }
                Ln.row(j) /= std::sqrt(djj);
                if (!(Ln(j, j) >= EDI_LM_FIT_FAST_PATH_MIN_RATIO)) clear = false;
            }
            if (clear) {
                const Eigen::MatrixXd Ln_inv =
                    Ln.triangularView<Eigen::Lower>().solve(Eigen::MatrixXd::Identity(p, p));
                const double kappa_n = Ln.cwiseAbs().rowwise().sum().maxCoeff() *
                                       Ln_inv.cwiseAbs().rowwise().sum().maxCoeff();
                const double eps = std::numeric_limits<double>::epsilon();
                if (!(kappa_n * kappa_n * p * eps <= EDI_LM_FIT_FAST_PATH_MAX_REL_ERR)) clear = false;
            }
            if (clear) {
                const Eigen::MatrixXd B = llt.solve(Xs.transpose() * Ys);
                if (B.allFinite()) {
                    res.coef = B;
                    res.rank = p;
                    res.pivot = Eigen::VectorXi::LinSpaced(p, 0, p - 1);
                    done = true;
                }
            }
        }
    }
    if (!done) {
        res.used_qr = true;
        Eigen::MatrixXd x = Xs;
        Eigen::VectorXi jpvt;
        Eigen::MatrixXd coef_kept;
        res.rank = edi_lm_fit_dqrdc2_solve(x, Ys, EDI_LM_FIT_DQRDC2_TOL, jpvt, coef_kept);
        res.pivot = jpvt;
        for (int r = 0; r < res.rank; ++r) res.coef.row(jpvt[r]) = coef_kept.row(r);
    }
    Eigen::MatrixXd coef0 = res.coef;
    for (int j = 0; j < p; ++j) for (int c = 0; c < m; ++c) if (std::isnan(coef0(j, c))) coef0(j, c) = 0.0;
    res.fitted = X * coef0;
    res.residuals = Y - res.fitted;
    return res;
}

#ifndef EDI_CORE_ONLY
// [[Rcpp::export]]
List fast_ols_cpp(const Eigen::Map<Eigen::MatrixXd>& X, SEXP y,
                  Rcpp::Nullable<Rcpp::IntegerVector> fixed_idx = R_NilValue,
                  Rcpp::Nullable<Rcpp::NumericVector> fixed_values = R_NilValue) {
    NumericVector y_r(y);
    Eigen::Map<const Eigen::VectorXd> y_vec(y_r.begin(), y_r.size());
    ModelResult res = fast_ols_internal(
        X, y_vec,
        nullable_to_optional<Eigen::VectorXi>(fixed_idx),
        nullable_to_optional<Eigen::VectorXd>(fixed_values),
        true
    );
    return edi::to_rcpp_list(edi::ResultMap().set("b", res.b));
}

// v1.1.0-TODO-294, plan TODO-16: every result ends with X_fit, the design as fitted (after the
// caller's column dropping), so a fit cached by InferenceIncidRiskDiff carries the
// X its sandwich needs.
// [[Rcpp::export]]
List fast_ols_with_var_cpp(const Eigen::Map<Eigen::MatrixXd>& X, SEXP y,
                           int j = 2,
                           Rcpp::Nullable<Rcpp::IntegerVector> fixed_idx = R_NilValue,
                           Rcpp::Nullable<Rcpp::NumericVector> fixed_values = R_NilValue) {
    NumericVector y_r(y);
    Eigen::Map<const Eigen::VectorXd> y_in(y_r.begin(), y_r.size());
    const int n = X.rows();
    const int p = X.cols();
    FixedParamSpec fixed_spec = make_fixed_param_spec(
        p,
        nullable_to_optional<Eigen::VectorXi>(fixed_idx),
        nullable_to_optional<Eigen::VectorXd>(fixed_values)
    );
    const int p_free = fixed_spec.free_idx.size();

    Eigen::VectorXd y_to_use = y_in;
    for (int k = 0; k < fixed_spec.fixed_idx.size(); ++k) {
        y_to_use.noalias() -= X.col(fixed_spec.fixed_idx[k]) * fixed_spec.fixed_values[k];
    }
    const double yTy = y_to_use.squaredNorm();

    Eigen::VectorXd beta = Eigen::VectorXd::Zero(p);
    for (int k = 0; k < fixed_spec.fixed_idx.size(); ++k) beta[fixed_spec.fixed_idx[k]] = fixed_spec.fixed_values[k];

    Eigen::VectorXd beta_free;
    Eigen::MatrixXd XtX_free(p_free, p_free);
    Eigen::VectorXd Xty_free(p_free);
    bool converged = false;

    if (p_free == p) {
        XtX_free = symmetric_crossprod(X);
        Xty_free.noalias() = X.transpose() * y_to_use;
        
        Eigen::LDLT<Eigen::MatrixXd> ldlt(XtX_free);
        if (ldlt.info() == Eigen::Success) {
            beta_free = ldlt.solve(Xty_free);
            beta = beta_free;
            converged = true;
            
            double sse = std::max(0.0, yTy - beta_free.dot(Xty_free));
            double sigma2_hat = sse / (n - p);
            
            auto compute_ssq = [&](int col_idx) {
                if (col_idx < 0 || col_idx >= p) return NA_REAL;
                return sigma2_hat * ldlt.solve(Eigen::VectorXd::Unit(p, col_idx))(col_idx);
            };
            
            double ssq_j = compute_ssq(j - 1);
            double ssq_2 = (j == 2) ? ssq_j : compute_ssq(1);

            return edi::to_rcpp_list(edi::ResultMap()
                .set("b", beta)
                .set("XtX", XtX_free)
                .set("ssq_b_j", ssq_j)
                .set("ssq_b_2", ssq_2)
                .set("sigma2_hat", sigma2_hat)
                .set("converged", true)
                .set("X_fit", Eigen::MatrixXd(X)));
        } else {
            Eigen::ColPivHouseholderQR<Eigen::MatrixXd> qr(X);
            beta_free = qr.solve(y_to_use);
            beta = beta_free;
        }
    } else {
        Eigen::MatrixXd X_free(n, p_free);
        for (int k = 0; k < p_free; ++k) X_free.col(k) = X.col(fixed_spec.free_idx[k]);
        XtX_free = symmetric_crossprod(X_free);
        Xty_free.noalias() = X_free.transpose() * y_to_use;

        Eigen::LDLT<Eigen::MatrixXd> ldlt(XtX_free);
        if (ldlt.info() == Eigen::Success) {
            beta_free = ldlt.solve(Xty_free);
            for (int k = 0; k < p_free; ++k) beta[fixed_spec.free_idx[k]] = beta_free[k];
            converged = true;
            
            double sse = std::max(0.0, yTy - beta_free.dot(Xty_free));
            double sigma2_hat = sse / (n - p_free);
            
            auto compute_ssq = [&](int f_idx) {
                return sigma2_hat * ldlt.solve(Eigen::VectorXd::Unit(p_free, f_idx))(f_idx);
            };

            auto free_idx_of = [&](int k) -> int {
                for (int jj = 0; jj < p_free; ++jj) if (fixed_spec.free_idx[jj] == k) return jj;
                return -1;
            };

            int f_j = (j > 0 && j <= p) ? free_idx_of(j - 1) : -1;
            double ssq_j = (f_j >= 0) ? compute_ssq(f_j) : NA_REAL;
            int f_2 = (p >= 2) ? free_idx_of(1) : -1;
            double ssq_2 = (f_2 >= 0) ? ((f_2 == f_j) ? ssq_j : compute_ssq(f_2)) : NA_REAL;

            return edi::to_rcpp_list(edi::ResultMap()
                .set("b", beta)
                .set("XtX", expand_free_covariance(p, fixed_spec, XtX_free, false))
                .set("ssq_b_j", ssq_j)
                .set("ssq_b_2", ssq_2)
                .set("sigma2_hat", sigma2_hat)
                .set("converged", true)
                .set("X_fit", Eigen::MatrixXd(X)));
        } else {
            Eigen::ColPivHouseholderQR<Eigen::MatrixXd> qr(X_free);
            beta_free = qr.solve(y_to_use);
            for (int k = 0; k < p_free; ++k) beta[fixed_spec.free_idx[k]] = beta_free[k];
        }
    }

    double sse = std::max(0.0, yTy - beta_free.dot(Xty_free));
    return edi::to_rcpp_list(edi::ResultMap()
        .set("b", beta)
        .set("converged", converged)
        .set("sigma2_hat", sse / (n - p_free))
        .set("X_fit", Eigen::MatrixXd(X)));
}
// v1.1.0-TODO-300: thin wrapper of ols_null_unit_scores_internal(): list(unit_scores = null residuals, rank).
// [[Rcpp::export]]
List ols_null_unit_scores_cpp(const Rcpp::NumericMatrix& X_null, const Rcpp::NumericVector& y) {
    Eigen::Map<const Eigen::MatrixXd> map_X(X_null.begin(), X_null.rows(), X_null.cols());
    Eigen::Map<const Eigen::VectorXd> map_y(y.begin(), y.size());
    edi::ResultMap res;
    try {
        res = ols_null_unit_scores_internal(map_X, map_y);
    } catch (const std::exception& e) {
        Rcpp::stop(e.what());
    }
    return edi::to_rcpp_list(res);
}

// R entry of edi_lm_fit_internal(), shaped like stats::lm.fit() / lm.wfit(): X a double matrix, Y a double vector
// or n x m matrix (a vector maps as n x 1), w NULL or weights. coefficients carry lm.fit's default names x1..xp
// (edi_lm_fit() puts colnames(X) on them) and NA for aliased columns; with one response, coefficients, residuals
// and fitted.values are vectors, else matrices.
// [[Rcpp::export]]
List edi_lm_fit_cpp(const Eigen::Map<Eigen::MatrixXd>& X, const Eigen::Map<Eigen::MatrixXd>& Y,
                    Rcpp::Nullable<Rcpp::NumericVector> w = R_NilValue) {
    const int n = static_cast<int>(X.rows());
    const int p = static_cast<int>(X.cols());
    const int m = static_cast<int>(Y.cols());
    if (n == 0) Rcpp::stop("0 (non-NA) cases");
    if (Y.rows() != n) Rcpp::stop("incompatible dimensions");
    Eigen::VectorXd w_vec;
    const Eigen::VectorXd* w_ptr = nullptr;
    if (w.isNotNull()) {
        Rcpp::NumericVector w_r(w.get());
        if (w_r.size() != n) Rcpp::stop("incompatible dimensions");
        w_vec = Eigen::Map<const Eigen::VectorXd>(w_r.begin(), w_r.size());
        w_ptr = &w_vec;
    }
    EdiLmFitResult res;
    try {
        res = edi_lm_fit_internal(X, Y, w_ptr);
    } catch (const std::exception& e) {
        Rcpp::stop(e.what());
    }
    Rcpp::NumericVector coef_r(static_cast<R_xlen_t>(p) * m);
    for (int c = 0; c < m; ++c) for (int j = 0; j < p; ++j) {
        const double v = res.coef(j, c);
        coef_r[j + static_cast<R_xlen_t>(c) * p] = std::isnan(v) ? NA_REAL : v;
    }
    Rcpp::NumericVector resid_r(res.residuals.data(), res.residuals.data() + static_cast<size_t>(n) * m);
    Rcpp::NumericVector fitted_r(res.fitted.data(), res.fitted.data() + static_cast<size_t>(n) * m);
    if (m == 1) {
        Rcpp::CharacterVector coef_names(p);
        for (int j = 0; j < p; ++j) coef_names[j] = std::string("x") + std::to_string(j + 1);
        coef_r.attr("names") = coef_names;
    } else {
        coef_r.attr("dim") = Rcpp::IntegerVector::create(p, m);
        resid_r.attr("dim") = Rcpp::IntegerVector::create(n, m);
        fitted_r.attr("dim") = Rcpp::IntegerVector::create(n, m);
    }
    Rcpp::IntegerVector pivot_r(p);
    for (int j = 0; j < p; ++j) pivot_r[j] = res.pivot[j] + 1;
    return Rcpp::List::create(
        Rcpp::Named("coefficients") = coef_r,
        Rcpp::Named("residuals") = resid_r,
        Rcpp::Named("fitted.values") = fitted_r,
        Rcpp::Named("rank") = res.rank,
        Rcpp::Named("pivot") = pivot_r,
        Rcpp::Named("df.residual") = res.n_used - res.rank,
        Rcpp::Named("used_qr") = res.used_qr);
}

// R entry of edi_null_space_internal(), the native MASS::Null(): an orthonormal basis (n x (n - rank)) of the
// orthogonal complement of the column space of M. Internal (not exported from the package namespace).
// [[Rcpp::export]]
Eigen::MatrixXd edi_null_space_cpp(const Eigen::Map<Eigen::MatrixXd>& M) {
    try {
        return edi_null_space_internal(M);
    } catch (const std::exception& e) {
        Rcpp::stop(e.what());
    }
}
#endif // EDI_CORE_ONLY

// ---------------------------------------------------------------------------------------------------------------
// edi_qr_resid_crossprods: native replacement for the qr(Z) + qr.resid() block of the OLS additive-delta-shift
// cache (compute_additive_delta_shift_slopes() in inference_all_abstract_rand.R). Z (n x q) is factored ONCE by the
// shared dqrdc2 port (tol 1e-7, so rank and the aliased set are exactly R's qr(Z)); every column w_b of W (n x B)
// and the vector y are then residualized against Z, and only the inner products the caller needs are returned:
//   numer[b] = <resid(w_b), resid(y)>,  denom[b] = <resid(w_b), resid(w_b)>,
//   n_treated[b] = #{i : W(i, b) == 1},  col_sq_norm[b] = <w_b, w_b>,
//   rank = qr(Z)$rank,  largest_qr_diag = max |diag(qr(Z)$qr)[1:rank]| (0 when rank == 0).
// With Q = H_1 ... H_ju (ju = min(rank, n - 1), the transformations dqrsl applies), qr.resid(v) = Q [0; (Q'v)[rank:]],
// so <resid(a), resid(b)> = <(Q'a)[rank:], (Q'b)[rank:]> and the n x B residual matrix is never formed. Columns are
// transformed in blocks so each Householder step is one matrix-vector product over the block. Non-finite Z throws
// (as qr() errors); non-finite W or y entries propagate as NaN in the affected numer/denom.
// ---------------------------------------------------------------------------------------------------------------
struct EdiQrResidCrossprods {
    Eigen::VectorXd numer;
    Eigen::VectorXd denom;
    Eigen::VectorXd col_sq_norm;
    Eigen::VectorXi n_treated;
    int rank = 0;
    double largest_qr_diag = 0.0;
};

EdiQrResidCrossprods edi_qr_resid_crossprods_internal(const Eigen::Ref<const Eigen::MatrixXd>& Z,
                                                      const Eigen::Ref<const Eigen::MatrixXd>& W,
                                                      const Eigen::Ref<const Eigen::VectorXd>& y) {
    const int n = static_cast<int>(Z.rows());
    const int B = static_cast<int>(W.cols());
    if (W.rows() != n || y.size() != n) throw std::invalid_argument("edi_qr_resid_crossprods: incompatible dimensions");
    if (!Z.allFinite()) throw std::invalid_argument("edi_qr_resid_crossprods: NA/NaN/Inf in 'Z'");

    EdiQrResidCrossprods out;
    out.numer.resize(B);
    out.denom.resize(B);
    out.col_sq_norm.resize(B);
    out.n_treated.resize(B);
    for (int b = 0; b < B; ++b) {
        out.col_sq_norm[b] = W.col(b).squaredNorm();
        int cnt = 0;
        for (int i = 0; i < n; ++i) if (W(i, b) == 1.0) ++cnt;
        out.n_treated[b] = cnt;
    }
    if (n == 0) {
        out.numer.setZero();
        out.denom.setZero();
        return out;
    }

    Eigen::MatrixXd x = Z;
    Eigen::VectorXi jpvt;
    Eigen::VectorXd qraux;
    const int rank = (Z.cols() == 0) ? 0 : edi_dqrdc2_factor(x, EDI_LM_FIT_DQRDC2_TOL, jpvt, qraux);
    out.rank = rank;
    for (int l = 0; l < rank; ++l) out.largest_qr_diag = std::max(out.largest_qr_diag, std::fabs(x(l, l)));

    const int ju = std::min(rank, n - 1);
    // Applies H_ju' ... H_1' (= Q') in place to the columns of V, exactly as dqrsl's qty step.
    auto apply_qt = [&](Eigen::Ref<Eigen::MatrixXd> V) {
        for (int j = 0; j < ju; ++j) {
            if (qraux[j] == 0.0) continue;
            const int len_tail = n - j - 1;
            const auto u_tail = x.col(j).segment(j + 1, len_tail);
            Eigen::RowVectorXd t = qraux[j] * V.row(j);
            if (len_tail > 0) t.noalias() += u_tail.transpose() * V.middleRows(j + 1, len_tail);
            t /= -qraux[j];
            V.row(j) += qraux[j] * t;
            if (len_tail > 0) V.middleRows(j + 1, len_tail).noalias() += u_tail * t;
        }
    };

    const int m = n - rank;  // length of the residual coordinates
    Eigen::MatrixXd y_buf = y;
    apply_qt(y_buf);
    const Eigen::VectorXd ry = y_buf.col(0).tail(m);

    constexpr int block = 128;
    Eigen::MatrixXd buf(n, std::min(block, std::max(B, 1)));
    for (int b0 = 0; b0 < B; b0 += block) {
        const int nb = std::min(block, B - b0);
        buf.leftCols(nb) = W.middleCols(b0, nb);
        apply_qt(buf.leftCols(nb));
        const auto R = buf.leftCols(nb).bottomRows(m);
        out.denom.segment(b0, nb) = R.colwise().squaredNorm().transpose();
        out.numer.segment(b0, nb).noalias() = R.transpose() * ry;
    }
    return out;
}

// ---------------------------------------------------------------------------------------------------------------
// edi_inverse_information_diagonal_entry: entry (j, j) of M^{-1} for an information matrix M, the whole numerical
// part of compute_variance_from_information_matrix() (inference_ext_information_matrix.R). Returns NaN with a
// reason (never a different engine's answer) when M is not finite, j is out of range, or M is rank-deficient by
// R's qr(M)$rank rule (the shared dqrdc2 port, tol 1e-7 -- the precheck the R code ran before). For a 1 x 1 M the
// result is 1 / M[1,1] when that entry is positive, else NaN.
// Solver: when the diagonally pivoted LDLT has a strictly positive D (M symmetric positive definite), its solve is
// used -- the same factorization and pivoting as compute_diagonal_inverse_entry(), so PD results are unchanged.
// Otherwise (indefinite or not symmetric) the solve uses partial-pivoting LU, R's solve() algorithm (LAPACK
// dgesv). Eigen's LDLT has no 2x2 pivots: on an indefinite matrix it can hit tiny or zero pivots, and its solve then
// silently zeroes those components (a pseudo-inverse) or loses accuracy, which is why this routine does not use it
// there. M is full rank by the precheck, so the LU is nonsingular. A negative entry (indefinite M) is returned as
// is; the caller decides what a non-positive variance means.
// ---------------------------------------------------------------------------------------------------------------
double edi_inverse_information_diagonal_entry_internal(const Eigen::Ref<const Eigen::MatrixXd>& M, int j,
                                                       std::string& reason) {
    const double nan = std::numeric_limits<double>::quiet_NaN();
    reason.clear();
    const int n = static_cast<int>(M.rows());
    if (n == 0 || M.cols() != n) { reason = "information matrix is not square"; return nan; }
    if (j < 1 || j > n) { reason = "coefficient index out of range"; return nan; }
    if (!M.allFinite()) { reason = "information matrix has non-finite entries"; return nan; }
    if (n == 1) {
        const double v = M(0, 0);
        if (v > 0.0) return 1.0 / v;
        reason = "1 x 1 information is not positive";
        return nan;
    }
    {
        Eigen::MatrixXd x = M;
        Eigen::VectorXi jpvt;
        Eigen::VectorXd qraux;
        const int rank = edi_dqrdc2_factor(x, EDI_LM_FIT_DQRDC2_TOL, jpvt, qraux);
        if (rank < n) {
            reason = "information matrix is rank-deficient (qr rank " + std::to_string(rank) + " < " +
                     std::to_string(n) + ")";
            return nan;
        }
    }
    const Eigen::VectorXd e = Eigen::VectorXd::Unit(n, j - 1);
    Eigen::LDLT<Eigen::MatrixXd> ldlt(M);
    if (ldlt.info() == Eigen::Success && (ldlt.vectorD().array() > 0.0).all()) {
        const Eigen::VectorXd sol = ldlt.solve(e);
        if (sol.allFinite()) return sol[j - 1];
    }
    Eigen::PartialPivLU<Eigen::MatrixXd> lu(M);
    const Eigen::VectorXd sol = lu.solve(e);
    if (!sol.allFinite()) { reason = "linear solve of the information matrix produced non-finite values"; return nan; }
    return sol[j - 1];
}

#ifndef EDI_CORE_ONLY
// R entry of edi_qr_resid_crossprods_internal(): Z (n x q) and W (n x B) double matrices, y a double vector.
// Returns list(numer, denom, n_treated, col_sq_norm, rank, largest_qr_diag). Internal.
// [[Rcpp::export]]
List edi_qr_resid_crossprods_cpp(const Eigen::Map<Eigen::MatrixXd>& Z, const Eigen::Map<Eigen::MatrixXd>& W,
                                 const Eigen::Map<Eigen::VectorXd>& y) {
    EdiQrResidCrossprods res;
    try {
        res = edi_qr_resid_crossprods_internal(Z, W, y);
    } catch (const std::exception& e) {
        Rcpp::stop(e.what());
    }
    return List::create(
        Named("numer") = res.numer,
        Named("denom") = res.denom,
        Named("n_treated") = res.n_treated,
        Named("col_sq_norm") = res.col_sq_norm,
        Named("rank") = res.rank,
        Named("largest_qr_diag") = res.largest_qr_diag);
}

// R entry of edi_inverse_information_diagonal_entry_internal(): list(value, reason); value is NA_real_ (and reason
// says why) when no inverse entry is available, reason is "" otherwise. M must be a double matrix. Internal.
// [[Rcpp::export]]
List edi_inverse_information_diagonal_entry_cpp(const Eigen::Map<Eigen::MatrixXd>& M, int j) {
    std::string reason;
    const double v = edi_inverse_information_diagonal_entry_internal(M, j, reason);
    return List::create(
        Named("value") = std::isnan(v) ? NA_REAL : v,
        Named("reason") = reason);
}
#endif // EDI_CORE_ONLY
