// v1.0.7-TODO-273: two bit-for-bit guards on the buffer-taking crossprods of the probit and robust IRLS loops.
//  - The probit loop calls a workspace-taking copy of a shared helper (R/EDI/src/irls_crossprod_workspace.h), kept as
//    a copy so the loop's inlining stays as measured in v1.0.7-TODO-262. Its fits are bit-identical to the old code
//    only while the copy does exactly what its original does, so this test requires identical bits from
//      probit_score_crossprod_ws() vs score_weighted_crossprod_colwise_assign()
//    and an edit to one side alone fails here.
//  - The robust loop calls the shared weighted_crossprod_colmajor_into() (_helper_functions_core.h), which is also the
//    body of weighted_crossprod()'s column-major branch (DECISION-v1.0.7-TODO-273, option (b)). This test requires
//    both to give the same bits as the column-major body weighted_crossprod() had before the refactor, copied below as
//    reference_weighted_crossprod_colmajor(), so a change to the shared body's arithmetic fails here.

#include "_helper_functions_core.h"
#include "irls_crossprod_workspace.h"

#include <catch_amalgamated.hpp>

#include <cmath>
#include <cstring>
#include <limits>
#include <random>
#include <string>

namespace {

bool same_bits(const Eigen::MatrixXd& a, const Eigen::MatrixXd& b) {
    if (a.rows() != b.rows() || a.cols() != b.cols()) return false;
    return a.size() == 0 || std::memcmp(a.data(), b.data(), sizeof(double) * static_cast<size_t>(a.size())) == 0;
}

// The column-major branch of weighted_crossprod() as it was before v1.0.7-TODO-273 moved it into
// weighted_crossprod_colmajor_into(), verbatim. Do not edit: it is the fixed reference for the shared body.
template <typename Derived, typename WDerived>
Eigen::MatrixXd reference_weighted_crossprod_colmajor(const Eigen::MatrixBase<Derived>& X,
                                                      const Eigen::MatrixBase<WDerived>& w) {
    const int n = X.rows();
    const int p = X.cols();
    Eigen::MatrixXd res(p, p);
    Eigen::VectorXd wXj(n);
    for (int j = 0; j < p; ++j) {
        wXj.noalias() = (w.array() * X.col(j).array()).matrix();
        for (int k = j; k < p; ++k) {
            const double acc = wXj.dot(X.col(k));
            res(j, k) = acc;
            if (k != j) res(k, j) = acc;
        }
    }
    return res;
}

struct Case {
    Eigen::MatrixXd X;
    Eigen::VectorXd w, w2, r;
    std::string label;
};

// x_kind: 0 Gaussian, 1 intercept plus magnitudes from 1e-8 to 1e7, 2 sparse integer values (ties, exact zeros).
// w_kind: 0 uniform (0, 1), 1 many exact zeros, 2 tiny plus a few huge, 3 negative, 4 0/1, 5 a NaN and an Inf.
Case make_case(int n, int p, int x_kind, int w_kind, std::mt19937_64& g) {
    std::normal_distribution<double> N(0.0, 1.0);
    std::uniform_real_distribution<double> U(0.0, 1.0);
    Case c;
    c.X.resize(n, p);
    for (int i = 0; i < n; ++i) {
        for (int j = 0; j < p; ++j) {
            double v = N(g);
            if (x_kind == 1) v = (j == 0) ? 1.0 : v * std::pow(10.0, static_cast<int>(U(g) * 16) - 8);
            if (x_kind == 2) v = (U(g) < 0.3) ? 0.0 : std::round(v * 3.0);
            c.X(i, j) = v;
        }
    }
    c.w.resize(n);
    c.w2.resize(n);
    c.r.resize(n);
    for (int i = 0; i < n; ++i) {
        double v = U(g);
        switch (w_kind) {
            case 1: v = (U(g) < 0.4) ? 0.0 : v; break;
            case 2: v = v * v * v * 1e-12 + ((U(g) < 0.1) ? 1e6 : 0.0); break;
            case 3: v = N(g); break;
            case 4: v = (i % 3 == 0) ? 0.0 : 1.0; break;
            case 5:
                if (i == n / 2) v = std::numeric_limits<double>::quiet_NaN();
                else if (i == n / 3) v = std::numeric_limits<double>::infinity();
                break;
            default: break;
        }
        c.w[i] = v;
        c.w2[i] = U(g) * 2.0;
        c.r[i] = N(g);
    }
    c.label = "n=" + std::to_string(n) + " p=" + std::to_string(p) + " x_kind=" + std::to_string(x_kind) +
              " w_kind=" + std::to_string(w_kind);
    return c;
}

template <typename F>
void for_each_case(F&& f) {
    std::mt19937_64 g(20261215u);
    for (int n : {0, 1, 2, 3, 5, 7, 16, 40, 199, 1000}) {
        for (int p : {0, 1, 2, 3, 4, 5, 8, 13, 31}) {
            for (int x_kind = 0; x_kind < 3; ++x_kind) {
                for (int w_kind = 0; w_kind < 6; ++w_kind) f(make_case(n, p, x_kind, w_kind, g));
            }
        }
    }
}

} // namespace

TEST_CASE("probit_score_crossprod_ws matches score_weighted_crossprod_colwise_assign bit for bit", "[crossprod]") {
    int n_cases = 0, n_mismatch = 0;
    for_each_case([&](const Case& c) {
        const int p = static_cast<int>(c.X.cols());
        Eigen::VectorXd s_ref(p), s_copy(p), row(p);
        Eigen::MatrixXd o_ref(p, p), o_copy(p, p);
        score_weighted_crossprod_colwise_assign(c.X, c.r, c.w, s_ref, o_ref);
        // Twice with the same buffers, the second time over the first call's output (the IRLS loop's reuse).
        for (int rep = 0; rep < 2; ++rep) {
            probit_score_crossprod_ws(c.X, c.r, c.w, s_copy, o_copy, row);
            ++n_cases;
            if (!same_bits(s_ref, s_copy) || !same_bits(o_ref, o_copy)) {
                ++n_mismatch;
                UNSCOPED_INFO("mismatch: " << c.label << " rep=" << rep);
            }
        }
    });
    INFO(n_cases << " comparisons");
    CHECK(n_cases == 2 * 10 * 9 * 3 * 6);
    CHECK(n_mismatch == 0);
}

TEST_CASE("weighted_crossprod_colmajor_into and weighted_crossprod match the pre-refactor body bit for bit", "[crossprod]") {
    int n_cases = 0, n_mismatch = 0;
    for_each_case([&](const Case& c) {
        auto check = [&](bool ok, const char* what) {
            ++n_cases;
            if (!ok) {
                ++n_mismatch;
                UNSCOPED_INFO("mismatch (" << what << "): " << c.label);
            }
        };
        const Eigen::MatrixXd ref_w2 = reference_weighted_crossprod_colmajor(c.X, c.w2);
        const Eigen::MatrixXd ref_w = reference_weighted_crossprod_colmajor(c.X, c.w);
        Eigen::MatrixXd out;
        Eigen::VectorXd wXj;
        // First call sizes the buffers; the second reuses them with other weights (the robust IRLS loop's reuse).
        weighted_crossprod_colmajor_into(c.X, c.w2, out, wXj);
        check(same_bits(ref_w2, out), "into, fresh buffers");
        weighted_crossprod_colmajor_into(c.X, c.w, out, wXj);
        check(same_bits(ref_w, out), "into, reused buffers");
        // The allocating wrapper, on a plain matrix and on a column-major block (the other callers' input kinds).
        check(same_bits(ref_w, weighted_crossprod(c.X, c.w)), "weighted_crossprod");
        const int n = static_cast<int>(c.X.rows());
        const int s0 = n / 4, sz = n - n / 4 - n / 5;
        // An empty X (n = 0 or p = 0) has a null data pointer, and middleRows() at a nonzero offset
        // computes null + offset, which UBSan rejects (Eigen's own code, not the kernel under test).
        // The block of an empty matrix is empty too, so that comparison holds trivially.
        if (c.X.size() == 0) {
            check(true, "weighted_crossprod, block (empty X)");
        } else {
            check(same_bits(reference_weighted_crossprod_colmajor(c.X.middleRows(s0, sz), c.w.segment(s0, sz)),
                            weighted_crossprod(c.X.middleRows(s0, sz), c.w.segment(s0, sz))),
                  "weighted_crossprod, block");
        }
    });
    INFO(n_cases << " comparisons");
    CHECK(n_cases == 4 * 10 * 9 * 3 * 6);
    CHECK(n_mismatch == 0);
}
