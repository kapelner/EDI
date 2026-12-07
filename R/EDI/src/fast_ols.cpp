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
#endif // EDI_CORE_ONLY
