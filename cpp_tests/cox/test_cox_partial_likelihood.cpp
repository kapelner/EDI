// Target B of the native C++ suite (v1.0.7-TODO-12; native_cpp_test_suite.md TODO-4): the Cox partial likelihood
// (Breslow ties) in R/EDI/src/fast_coxph_regression.cpp, its backward risk-set sum (G1 patch 08c) and the Newton
// descent guard (patch 08), on tiny risk sets whose values are worked out by hand.
//
// CoxData, compute_cox_neg_ll_only, compute_cox_ll_grad_hess_fast and cox_newton_raphson live in that file's
// anonymous namespace, so the file is included into this test's translation unit. It is the only R/EDI/src source
// this target compiles.

#include "fast_coxph_regression.cpp"

#include <catch_amalgamated.hpp>

#include <cmath>
#include <limits>
#include <string>
#include <vector>

using Catch::Matchers::WithinAbs;
using Catch::Matchers::WithinRel;

namespace {

// Straightforward O(n^2) Breslow negative log partial likelihood for one covariate, in long double with
// log-sum-exp: the reference the kernel is checked against.
double reference_neg_ll(const std::vector<double>& t, const std::vector<int>& d, const std::vector<double>& x,
                        double b) {
    long double nll = 0.0L;
    std::vector<double> event_times;
    for (std::size_t i = 0; i < t.size(); ++i)
        if (d[i] && std::find(event_times.begin(), event_times.end(), t[i]) == event_times.end())
            event_times.push_back(t[i]);
    for (double tk : event_times) {
        long double m = -INFINITY;
        for (std::size_t j = 0; j < t.size(); ++j) if (t[j] >= tk) m = std::max<long double>(m, b * x[j]);
        long double s0 = 0.0L, sum_eta = 0.0L;
        int dk = 0;
        for (std::size_t j = 0; j < t.size(); ++j) {
            if (t[j] >= tk) s0 += std::exp((long double)(b * x[j]) - m);
            if (t[j] == tk && d[j]) { sum_eta += b * x[j]; ++dk; }
        }
        nll -= sum_eta - dk * (std::log(s0) + m);
    }
    return static_cast<double>(nll);
}

struct Data {
    std::vector<double> t;
    std::vector<int> d;
    std::vector<double> x;

    CoxData cox() const {
        const int n = static_cast<int>(t.size());
        Eigen::VectorXd y(n), dead(n);
        Eigen::MatrixXd X(n, 1);
        for (int i = 0; i < n; ++i) { y[i] = t[i]; dead[i] = d[i]; X(i, 0) = x[i]; }
        return CoxData(y, dead, X);
    }
    double nll_only(double b) const {
        CoxData c = cox();
        CoxWorkspace ws(c.n, c.p);
        return compute_cox_neg_ll_only(c, {b}, ws);
    }
    // Value, score and information from the gradient/Hessian routine.
    double nll_grad_hess(double b, double& grad, double& hess) const {
        CoxData c = cox();
        CoxWorkspace ws(c.n, c.p);
        Eigen::VectorXd g(1);
        Eigen::MatrixXd h(1, 1);
        const double v = compute_cox_ll_grad_hess_fast(c, {b}, g, h, false, ws);
        grad = g[0];
        hess = h(0, 0);
        return v;
    }
    edi::ResultMap fit(const std::string& alg) const {
        const int n = static_cast<int>(t.size());
        Eigen::VectorXd y(n), dead(n);
        Eigen::MatrixXd X(n, 1);
        for (int i = 0; i < n; ++i) { y[i] = t[i]; dead[i] = d[i]; X(i, 0) = x[i]; }
        return fast_coxph_regression_internal(X, y, dead, std::nullopt, false, false, 100, 1e-9, std::nullopt,
                                              std::nullopt, alg);
    }
};

template <typename T>
T get(const edi::ResultMap& r, const std::string& name) {
    const T* v = r.get_if<T>(name);
    REQUIRE(v != nullptr);
    return *v;
}

double coef(const edi::ResultMap& r) { return get<Eigen::VectorXd>(r, "coefficients")[0]; }

// The value, score and information at b agree with the reference, by both routines.
void check_against_reference(const Data& data, double b) {
    INFO("b = " << b);
    const double ref = reference_neg_ll(data.t, data.d, data.x, b);
    CHECK_THAT(data.nll_only(b), WithinRel(ref, 1e-12) || WithinAbs(ref, 1e-13));
    double g = 0, h = 0;
    CHECK_THAT(data.nll_grad_hess(b, g, h), WithinRel(ref, 1e-12) || WithinAbs(ref, 1e-13));
    const double eps = 1e-5;
    const double g_fd = (reference_neg_ll(data.t, data.d, data.x, b + eps) -
                         reference_neg_ll(data.t, data.d, data.x, b - eps)) / (2 * eps);
    CHECK_THAT(g, WithinAbs(g_fd, 1e-6));
    double g_plus = 0, g_minus = 0, unused = 0;
    data.nll_grad_hess(b + eps, g_plus, unused);
    data.nll_grad_hess(b - eps, g_minus, unused);
    CHECK_THAT(h, WithinAbs((g_plus - g_minus) / (2 * eps), 1e-5));
}

}  // namespace

// --- All ties ------------------------------------------------------------------------------------------------------
TEST_CASE("Cox: every subject dies at the same time", "[cox][ties]") {
    // One event time, risk set = everyone, d = n. Score at 0 is sum(x) - n * mean(x) = 0, so b_hat = 0 exactly,
    // with -log PL(0) = n log n and information n * var_pop(x) = 4 * 2.5 = 10.
    const Data data{{5, 5, 5, 5}, {1, 1, 1, 1}, {-1, 0, 2, 3}};
    CHECK_THAT(data.nll_only(0.0), WithinRel(4 * std::log(4.0), 1e-14));
    double g = 1, h = 0;
    data.nll_grad_hess(0.0, g, h);
    CHECK_THAT(g, WithinAbs(0.0, 1e-14));
    CHECK_THAT(h, WithinRel(10.0, 1e-14));
    for (double b : {-0.7, 0.3, 1.5}) check_against_reference(data, b);

    const auto alg = GENERATE(as<std::string>{}, "newton_raphson", "lbfgs");
    INFO("optimizer " << alg);
    const edi::ResultMap r = data.fit(alg);
    CHECK(get<bool>(r, "converged"));
    CHECK_THAT(coef(r), WithinAbs(0.0, 1e-7));
    CHECK_THAT(get<double>(r, "neg_ll"), WithinRel(4 * std::log(4.0), 1e-12));
    CHECK_THAT(get<Eigen::MatrixXd>(r, "vcov")(0, 0), WithinRel(0.1, 1e-6));
}

TEST_CASE("Cox: tied event and censoring at one time keep the censored subject at risk", "[cox][ties]") {
    // t = 2 for all; deaths at x = 1, 2, censored at x = 3. -log PL(b) = -(3b - 2 log(e^b + e^2b + e^3b)).
    const Data data{{2, 2, 2}, {1, 1, 0}, {1, 2, 3}};
    for (double b : {-1.0, 0.0, 0.4, 2.0}) {
        const double closed = -(3 * b - 2 * std::log(std::exp(b) + std::exp(2 * b) + std::exp(3 * b)));
        CHECK_THAT(data.nll_only(b), WithinRel(closed, 1e-13));
        check_against_reference(data, b);
    }
}

// --- A single event ------------------------------------------------------------------------------------------------
TEST_CASE("Cox: a single event", "[cox][single]") {
    // Death at t = 1 (x = 0); censored at t = 2 (x = 1) and t = 3 (x = -1). -log PL(b) = log(1 + e^b + e^-b),
    // minimised at b = 0 with value log 3 and information 2/3. Rows are given out of time order on purpose.
    const Data data{{3, 1, 2}, {0, 1, 0}, {-1, 0, 1}};
    for (double b : {-2.0, 0.0, 0.7}) {
        CHECK_THAT(data.nll_only(b), WithinRel(std::log(1 + std::exp(b) + std::exp(-b)), 1e-14));
        check_against_reference(data, b);
    }
    const auto alg = GENERATE(as<std::string>{}, "newton_raphson", "lbfgs");
    INFO("optimizer " << alg);
    const edi::ResultMap r = data.fit(alg);
    CHECK(get<bool>(r, "converged"));
    CHECK_THAT(coef(r), WithinAbs(0.0, 1e-7));
    CHECK_THAT(get<double>(r, "neg_ll"), WithinRel(std::log(3.0), 1e-12));
    CHECK_THAT(get<Eigen::MatrixXd>(r, "vcov")(0, 0), WithinRel(1.5, 1e-6));
}

// --- An empty risk set at the last time ---------------------------------------------------------------------------
TEST_CASE("Cox: the last time has no one left at risk but its own subject, or no event at all", "[cox][riskset]") {
    SECTION("last time censored only: it adds nothing") {
        // Deaths at t = 1 (x = 0) and t = 2 (x = 1), then a censoring at t = 3 (x = 2).
        const Data data{{1, 2, 3}, {1, 1, 0}, {0, 1, 2}};
        for (double b : {-1.0, 0.0, 0.5}) {
            const double closed = std::log(1 + std::exp(b) + std::exp(2 * b)) - (b - std::log(std::exp(b) + std::exp(2 * b)));
            CHECK_THAT(data.nll_only(b), WithinRel(closed, 1e-13));
            check_against_reference(data, b);
        }
    }
    SECTION("last time a lone death: its own term is eta - log(e^eta) = 0") {
        // Same as above but the t = 3 subject dies: the NLL must not change.
        const Data censored{{1, 2, 3}, {1, 1, 0}, {0, 1, 2}};
        const Data lone{{1, 2, 3}, {1, 1, 1}, {0, 1, 2}};
        for (double b : {-1.0, 0.0, 0.5}) {
            CHECK_THAT(lone.nll_only(b), WithinRel(censored.nll_only(b), 1e-14));
            check_against_reference(lone, b);
        }
    }
    SECTION("no events at all: the fit is unavailable (NaN), not a number") {
        const Data data{{1, 2, 3}, {0, 0, 0}, {0, 1, 2}};
        CHECK(data.nll_only(0.4) == 0.0);
        const edi::ResultMap r = data.fit("newton_raphson");
        CHECK_FALSE(get<bool>(r, "converged"));
        CHECK(std::isnan(coef(r)));
    }
}

// --- Backward risk-set sum (patch 08c) and descent guard (patch 08) -----------------------------------------------
TEST_CASE("Cox: the backward risk-set sum stays exact when one subject dominates", "[cox][patch08]") {
    // eta = 160 for the first death, 0 for the rest. After that subject leaves the risk set, a forward running
    // difference cancels to rounding noise (the old code: neg-ll -509 where the truth is +363.7 on the Survey 2
    // fixture). Exact: log(1 + 2 e^-160) + log 2 = log 2 to double precision.
    const Data data{{1, 2, 3}, {1, 1, 1}, {1, 0, 0}};
    CHECK_THAT(data.nll_only(160.0), WithinRel(std::log(2.0), 1e-14));
    double g = 0, h = 0;
    CHECK_THAT(data.nll_grad_hess(160.0, g, h), WithinRel(std::log(2.0), 1e-14));
    check_against_reference(data, 160.0);
}

TEST_CASE("Cox: Newton on a monotone likelihood never accepts an increase and reports its own point", "[cox][patch08]") {
    // The covariate orders the deaths exactly, so -log PL decreases toward a limit as b -> +Inf. Each accepted step
    // must lower the NLL (patch 08's guard), and the returned neg_ll must belong to the returned beta.
    const Data data{{1, 2, 3, 4, 5}, {1, 1, 1, 1, 1}, {4, 3, 2, 1, 0}};
    const edi::ResultMap r = data.fit("newton_raphson");
    const double b = coef(r);
    CHECK(std::isfinite(b));
    CHECK(b > 5.0);
    const double nll = get<double>(r, "neg_ll");
    CHECK(std::isfinite(nll));
    CHECK(nll <= data.nll_only(0.0));
    CHECK_THAT(nll, WithinAbs(data.nll_only(b), 1e-8));
    CHECK_FALSE(get<bool>(r, "hit_iteration_cap"));
}

// --- Non-finite input (v1.0.7-TODO-208) ----------------------------------------------------------------------------
TEST_CASE("Cox: a non-finite covariate or warm start gives an unavailable fit, never converged", "[cox][nonfinite]") {
    // A NaN or Inf covariate makes every risk-set sum NaN. The likelihood used to skip those terms, so the fit
    // "converged" on a flat zero with NaN coefficients. Found by the coxph fuzz harness.
    const double nan = std::numeric_limits<double>::quiet_NaN();
    const double inf = std::numeric_limits<double>::infinity();
    for (const std::string alg : {"newton_raphson", "lbfgs"}) {
        INFO("alg = " << alg);
        for (double bad : {nan, inf, -inf}) {
            INFO("bad covariate = " << bad);
            const Data data{{1, 2, 3, 4}, {1, 1, 0, 1}, {0.5, bad, -1.0, 2.0}};
            const edi::ResultMap r = data.fit(alg);
            CHECK_FALSE(get<bool>(r, "converged"));
            CHECK(std::isnan(coef(r)));
        }
        // Finite covariates, NaN warm start.
        Eigen::VectorXd y(4), dead(4);
        Eigen::MatrixXd X(4, 1);
        y << 1, 2, 3, 4;
        dead << 1, 1, 0, 1;
        X << 0.5, 0.0, -1.0, 2.0;
        const edi::ResultMap r = fast_coxph_regression_internal(X, y, dead, Eigen::VectorXd::Constant(1, nan), false,
                                                                false, 100, 1e-9, std::nullopt, std::nullopt, alg);
        CHECK_FALSE(get<bool>(r, "converged"));
        CHECK(std::isnan(coef(r)));
    }
}

// --- Descent guard firing (patch 08) -------------------------------------------------------------------------------
TEST_CASE("Cox: Newton rejects a step that halving cannot make descend and stops at its own point", "[cox][patch08]") {
    // The Cox NLL is convex, so a true Newton direction always descends and the guard
    // (`if (!(ll_candidate < ll + tol)) break;`) cannot fire on real data. A caller-supplied warm_start_fisher_info
    // replaces the Hessian on the first iteration, so a wrong one gives a step that 10 halvings cannot rescue: a
    // negative "information" points uphill, and a tiny one overshoots by ~1e12. Before patch 08 such a candidate was
    // accepted unconditionally (Survey 2: a fit diverged to bT = 166 reporting converged = TRUE).
    const Data data{{1, 2, 3, 4, 5, 6}, {1, 1, 1, 1, 1, 1}, {1, 0, 1, 1, 0, 0}};
    Eigen::VectorXd y(6), dead(6);
    Eigen::MatrixXd X(6, 1);
    for (int i = 0; i < 6; ++i) { y[i] = data.t[i]; dead[i] = data.d[i]; X(i, 0) = data.x[i]; }
    const Eigen::VectorXd start = Eigen::VectorXd::Zero(1);
    auto fit_with_info = [&](std::optional<Eigen::MatrixXd> info) {
        return fast_coxph_regression_internal(X, y, dead, start, false, false, 100, 1e-9, std::nullopt, std::nullopt,
                                              "newton_raphson", info);
    };

    double g0 = 0, h0 = 0;
    const double nll0 = data.nll_grad_hess(0.0, g0, h0);
    REQUIRE(std::abs(g0) > 0.1);  // the start is not the optimum, so any uphill step really increases the NLL
    REQUIRE(h0 > 0);

    SECTION("control: the true information at the start converges to an interior optimum") {
        const edi::ResultMap r = fit_with_info(Eigen::MatrixXd::Constant(1, 1, h0));
        CHECK(get<bool>(r, "converged"));
        CHECK(std::abs(coef(r)) > 0.1);
        CHECK(get<double>(r, "neg_ll") < nll0);
    }
    for (double bad : {-h0, 1e-12}) {
        DYNAMIC_SECTION("warm_start_fisher_info = " << bad) {
            const edi::ResultMap r = fit_with_info(Eigen::MatrixXd::Constant(1, 1, bad));
            CHECK_FALSE(get<bool>(r, "converged"));
            CHECK_FALSE(get<bool>(r, "hit_iteration_cap"));
            CHECK(get<int>(r, "num_iter") == 0);
            CHECK(coef(r) == 0.0);  // the rejected candidate is not taken
            // neg_ll belongs to the returned beta.
            CHECK_THAT(get<double>(r, "neg_ll"), WithinRel(nll0, 1e-14));
        }
    }
}
