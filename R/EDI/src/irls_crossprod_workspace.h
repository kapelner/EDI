#ifndef EDI_IRLS_CROSSPROD_WORKSPACE_H
#define EDI_IRLS_CROSSPROD_WORKSPACE_H

// Workspace-taking copy of a shared cross-product helper in
// _helper_functions_core.h, used by the probit IRLS loop, which reuses a
// caller-owned row buffer instead of allocating it every iteration. It is a
// copy, not a wrapper, on purpose (v1.0.7-TODO-273): routing the shared helper
// through one buffer-taking body was bit-identical but changed how GCC inlined
// the probit loop (out-of-line call, slower with native flags; forcing it
// inline changed a NaN fixture's result bits). The copy must keep exactly the
// operation order of its original. cpp_tests/crossprod_copies/ checks it
// against its original bit for bit on varied inputs, so a change to one side
// alone fails that test. The robust IRLS loop's buffer-taking crossprod is not
// a copy: it calls the shared weighted_crossprod_colmajor_into() (owner
// ruling, DECISION-v1.0.7-TODO-273).

#include "_helper_functions_core.h"

// Internal linkage, as when this lived in fast_probit_regression.cpp's
// anonymous namespace, so the compiler's inlining choices there are unchanged.
namespace {

// score_weighted_crossprod_colwise_assign() (_helper_functions_core.h) with a
// caller-owned row buffer of size p, so the IRLS loop does not allocate it on
// every iteration (v1.0.7-TODO-262). Same operation order as the shared
// helper, so results are bit-identical; keep the two in step.
inline void probit_score_crossprod_ws(const Eigen::MatrixXd& X,
                                      const Eigen::VectorXd& residual,
                                      const Eigen::VectorXd& w,
                                      Eigen::VectorXd& score,
                                      Eigen::MatrixXd& out,
                                      Eigen::VectorXd& row) {
    const int n = X.rows();
    const int p = X.cols();
    score.setZero();
    out.setZero();
    if (p == 0) return;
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

} // namespace

#endif // EDI_IRLS_CROSSPROD_WORKSPACE_H
