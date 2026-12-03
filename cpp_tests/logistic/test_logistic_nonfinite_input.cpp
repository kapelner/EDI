// Logistic kernel (R/EDI/src/fast_logistic_regression.cpp) on non-finite input (v1.0.7-TODO-214; native C++ suite,
// v1.0.7-TODO-12). Found by the logistic_regression fuzz harness: with finite but huge covariates and an infinite warm
// start, eta was infinite, mu saturated at y exactly, the score was 0, and IRLS reported converged = true at the
// non-finite start after one iteration. A non-finite covariate or warm start now gives the unavailable result (NaN,
// not converged), as v1.0.7-TODO-208 did for Cox.

#include "_helper_functions_core.h"

#include <catch_amalgamated.hpp>

#include <cmath>
#include <limits>
#include <optional>
#include <string>

ModelResult fast_logistic_regression_internal(
    const Eigen::Ref<const Eigen::MatrixXd>& X, const Eigen::Ref<const Eigen::VectorXd>& y,
    const Eigen::Ref<const Eigen::VectorXd>& weights, std::optional<Eigen::VectorXd> warm_start_beta,
    bool smart_cold_start, int maxit, double tol, std::optional<Eigen::VectorXi> fixed_idx,
    std::optional<Eigen::VectorXd> fixed_values, std::string optimization_alg,
    std::optional<Eigen::VectorXd> warm_start_weights, std::optional<Eigen::MatrixXd> warm_start_fisher_info,
    bool estimate_only);

namespace {

const double kNaN = std::numeric_limits<double>::quiet_NaN();
const double kInf = std::numeric_limits<double>::infinity();
const char* const kAlgs[] = {"irls", "newton_raphson", "lbfgs"};

ModelResult fit(const Eigen::MatrixXd& X, const Eigen::VectorXd& y, std::optional<Eigen::VectorXd> warm,
                const std::string& alg, bool estimate_only, bool smart = true) {
    const Eigen::VectorXd w = Eigen::VectorXd::Ones(y.size());
    return fast_logistic_regression_internal(X, y, w, std::move(warm), smart, 50, 1e-8, std::nullopt, std::nullopt,
                                             alg, std::nullopt, std::nullopt, estimate_only);
}

void check_unavailable(const ModelResult& r, int p, bool estimate_only) {
    CHECK_FALSE(r.converged);
    CHECK_FALSE(r.hit_iteration_cap);
    REQUIRE(r.b.size() == p);
    for (int j = 0; j < p; ++j) CHECK(std::isnan(r.b[j]));
    if (!estimate_only) CHECK(std::isnan(r.XtWX(0, 0)));
}

// A small overlapping data set with an interior MLE.
Eigen::MatrixXd small_X() {
    Eigen::MatrixXd X(8, 2);
    X << 1, -1.5, 1, -0.7, 1, 0.2, 1, 1.1, 1, -0.3, 1, 0.8, 1, 1.9, 1, -1.2;
    return X;
}
Eigen::VectorXd small_y() {
    Eigen::VectorXd y(8);
    y << 0, 1, 0, 1, 0, 0, 1, 1;
    return y;
}

}  // namespace

TEST_CASE("Logistic: the fuzz input (huge covariates, infinite warm start) is not converged", "[logistic][nonfinite]") {
    // The decoded crash input: n = 1, p = 4, newton_raphson, smart cold start, estimate_only.
    Eigen::MatrixXd X(1, 4);
    X << 0, -1e300, -33.203, 1e300;
    Eigen::VectorXd y(1);
    y << 1;
    Eigen::VectorXd w(1);
    w << 0.926275;
    Eigen::VectorXd warm(4);
    warm << 1e-300, -1e300, 1e-300, kInf;
    for (bool estimate_only : {true, false}) {
        INFO("estimate_only = " << estimate_only);
        const ModelResult r = fast_logistic_regression_internal(X, y, w, warm, true, 30, 1e-8, std::nullopt,
                                                                std::nullopt, "newton_raphson", std::nullopt,
                                                                std::nullopt, estimate_only);
        check_unavailable(r, 4, estimate_only);
    }
}

TEST_CASE("Logistic: a non-finite covariate or warm start gives an unavailable fit, never converged",
          "[logistic][nonfinite]") {
    for (const char* alg : kAlgs) {
        for (bool estimate_only : {true, false}) {
            INFO("alg = " << alg << ", estimate_only = " << estimate_only);
            for (double bad : {kNaN, kInf, -kInf}) {
                INFO("bad = " << bad);
                Eigen::MatrixXd X = small_X();
                X(3, 1) = bad;
                check_unavailable(fit(X, small_y(), std::nullopt, alg, estimate_only), 2, estimate_only);
                Eigen::VectorXd warm(2);
                warm << 0.1, bad;
                check_unavailable(fit(small_X(), small_y(), warm, alg, estimate_only), 2, estimate_only);
            }
        }
    }
}

TEST_CASE("Logistic: finite input still fits (control)", "[logistic][nonfinite]") {
    for (const char* alg : kAlgs) {
        INFO("alg = " << alg);
        const ModelResult r = fit(small_X(), small_y(), std::nullopt, alg, false);
        CHECK(r.converged);
        CHECK(r.b.allFinite());
        CHECK(std::isfinite(r.neg_ll));
    }
}
