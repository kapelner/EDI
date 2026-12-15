// Target A of the native C++ suite (v1.0.7-TODO-12; native_cpp_test_suite.md TODO-3): edge cases of the shared
// optimizers in R/EDI/src/_helper_functions_core.h, on small analytic objectives with known optima.
//
// Functors follow the header's contract: operator()(params, grad) returns the NEGATIVE log-likelihood and fills its
// gradient; hessian(params) returns its Hessian. The optimizers report no stop-reason enum, so each exit is checked
// through the fields that encode it: `converged`, `hit_iteration_cap`, `niter`, `gradient_norm`.
//
// Header-only: compiles no R/EDI/src .cpp file.

#include "_helper_functions_core.h"
#include "greedy_pairwise_swap_engine.h"

#include <catch_amalgamated.hpp>

#include <cmath>
#include <functional>
#include <limits>

using Catch::Matchers::WithinAbs;
using Catch::Matchers::WithinRel;

TEST_CASE("A one-ulp tie in a swap round is resolved by subject index", "[optimizer][design]") {
    const std::vector<int> treated{2, 0};
    const std::vector<int> control{4, 3};
    for (double perturbation : {-2.0, std::nextafter(-2.0, -3.0)}) {
        const auto scan = [&](const auto&, const auto& visit) {
            visit(0, 0, perturbation);
            visit(1, 1, -2.0);
            visit(1, 0, -1.0);
        };
        const auto choice = edi_search::best_improving_swap(treated, control, 0.0, scan);
        REQUIRE(choice.first == 1);
        REQUIRE(choice.second == 1);
    }
}

namespace {

constexpr double kNaN = std::numeric_limits<double>::quiet_NaN();
constexpr double kInf = std::numeric_limits<double>::infinity();

// An objective assembled from three callables, with call counters so a test can make it misbehave mid-run.
struct Objective {
    std::function<double(const Eigen::VectorXd&)> f;
    std::function<Eigen::VectorXd(const Eigen::VectorXd&)> g;
    std::function<Eigen::MatrixXd(const Eigen::VectorXd&)> h;
    int value_calls = 0;
    int hessian_calls = 0;

    double operator()(const Eigen::VectorXd& x, Eigen::VectorXd& grad) {
        ++value_calls;
        grad = g(x);
        return f(x);
    }
    Eigen::MatrixXd hessian(const Eigen::VectorXd& x) {
        ++hessian_calls;
        return h(x);
    }
};

Eigen::VectorXd vec(std::initializer_list<double> v) {
    Eigen::VectorXd out(static_cast<int>(v.size()));
    int i = 0;
    for (double d : v) out[i++] = d;
    return out;
}

Eigen::MatrixXd mat1(double d) { return Eigen::MatrixXd::Constant(1, 1, d); }

// Rosenbrock: minimum 0 at (1, 1); Newton from (-1.2, 1) needs damping and several iterations.
Objective rosenbrock() {
    Objective o;
    o.f = [](const Eigen::VectorXd& x) { return 100 * std::pow(x[1] - x[0] * x[0], 2) + std::pow(1 - x[0], 2); };
    o.g = [](const Eigen::VectorXd& x) {
        return vec({-400 * x[0] * (x[1] - x[0] * x[0]) - 2 * (1 - x[0]), 200 * (x[1] - x[0] * x[0])});
    };
    o.h = [](const Eigen::VectorXd& x) {
        Eigen::MatrixXd H(2, 2);
        H << 1200 * x[0] * x[0] - 400 * x[1] + 2, -400 * x[0], -400 * x[0], 200;
        return H;
    };
    return o;
}

}  // namespace

// --- 1. A stall before the gradient tolerance --------------------------------------------------------------------
// v1.0.5 G1 patch 01 / TODO-123: a line-search failure is accepted as convergence only when the point really is the
// optimum. Here the reported gradient is biased by +0.5, so at the true minimiser x = 1 of f = (x - 1)^2 the Newton
// step points uphill along f and every halving fails: a stall with |g| = 0.5, far above tol.
TEST_CASE("Newton: a stall away from the gradient tolerance is not reported as converged", "[optimizer][stall]") {
    Objective o;
    o.f = [](const Eigen::VectorXd& x) { return (x[0] - 1) * (x[0] - 1); };
    o.g = [](const Eigen::VectorXd& x) { return vec({2 * (x[0] - 1) + 0.5}); };
    o.h = [](const Eigen::VectorXd&) { return mat1(2.0); };

    const LikelihoodFitResult fit = optimize_likelihood_newton(o, vec({1.0}), 50, 1e-8);
    CHECK_FALSE(fit.converged);
    CHECK_FALSE(fit.hit_iteration_cap);
    CHECK(fit.niter == 0);                      // no step was ever accepted
    CHECK(fit.params[0] == 1.0);                // and none was taken
    CHECK_THAT(fit.gradient_norm, WithinAbs(0.5, 1e-15));
    CHECK(std::isfinite(fit.value));
}

// The other side of the same rule: a fit that ends at the optimum with |g| > tol only because the objective is
// badly scaled (rounding at the minimiser of 0.5 * 1e10 * (x - 1/3)^2 leaves |g| ~ 1e-6) IS converged.
TEST_CASE("Newton: a badly scaled fit that ends at the optimum is converged", "[optimizer][stall]") {
    const double s = 1e10, c = 1.0 / 3.0;
    Objective o;
    o.f = [=](const Eigen::VectorXd& x) { return 0.5 * s * (x[0] - c) * (x[0] - c) + 7.0; };
    o.g = [=](const Eigen::VectorXd& x) { return vec({s * (x[0] - c)}); };
    o.h = [=](const Eigen::VectorXd&) { return mat1(s); };

    const LikelihoodFitResult fit = optimize_likelihood_newton(o, vec({5.0}), 50, 1e-10);
    CHECK(fit.converged);
    CHECK_FALSE(fit.hit_iteration_cap);
    CHECK_THAT(fit.params[0], WithinRel(c, 1e-12));
}

// --- 2. A non-descent Newton direction --------------------------------------------------------------------------
// f = (x^2 - 1)^2 at x = 0.1 has negative curvature: the raw Newton step heads to the local MAXIMUM at 0.
TEST_CASE("Newton: a non-descent direction is never accepted; the wrapper falls back to L-BFGS", "[optimizer][descent]") {
    auto make = [] {
        Objective o;
        o.f = [](const Eigen::VectorXd& x) { return std::pow(x[0] * x[0] - 1, 2); };
        o.g = [](const Eigen::VectorXd& x) { return vec({4 * x[0] * (x[0] * x[0] - 1)}); };
        o.h = [](const Eigen::VectorXd& x) { return mat1(12 * x[0] * x[0] - 4); };
        return o;
    };
    const Eigen::VectorXd x0 = vec({0.1});
    const double f0 = std::pow(0.01 - 1, 2);

    SECTION("plain Newton refuses the uphill step and stops where it started") {
        Objective o = make();
        const LikelihoodFitResult fit = optimize_likelihood_newton(o, x0, 50, 1e-8);
        CHECK_FALSE(fit.converged);
        CHECK(fit.params[0] == 0.1);
        CHECK(fit.value <= f0);
    }
    SECTION("Newton then L-BFGS reaches a true minimum at +-1") {
        Objective o = make();
        const LikelihoodFitResult fit = optimize_likelihood_newton_then_lbfgs(o, x0, 100, 1e-8);
        CHECK(fit.converged);
        CHECK_THAT(std::abs(fit.params[0]), WithinAbs(1.0, 1e-6));
        CHECK_THAT(fit.value, WithinAbs(0.0, 1e-10));
    }
}

// --- 3. An optimum on the parameter boundary --------------------------------------------------------------------
TEST_CASE("an optimum on the boundary of the parameter space", "[optimizer][boundary]") {
    SECTION("at infinity (complete separation): converges on the vanishing gradient with a large finite estimate") {
        // One logistic observation y = 1, x = 1: f(b) = log(1 + exp(-b)), infimum 0 as b -> +Inf.
        auto make = [] {
            Objective o;
            o.f = [](const Eigen::VectorXd& b) { return log1pexp_safe(-b[0]); };
            o.g = [](const Eigen::VectorXd& b) { return vec({-plogis_safe(-b[0])}); };
            o.h = [](const Eigen::VectorXd& b) { return mat1(dplogis_safe(b[0])); };
            return o;
        };
        const auto alg = GENERATE(as<std::string>{}, "newton_raphson", "lbfgs");
        Objective o = make();
        const LikelihoodFitResult fit = optimize_likelihood(o, vec({0.0}), 200, 1e-8, alg, "newton_raphson");
        INFO("optimizer " << alg);
        CHECK(std::isfinite(fit.params[0]));
        CHECK(fit.params[0] > 10.0);
        CHECK(std::isfinite(fit.value));
        CHECK(fit.value < 1e-4);
        CHECK_FALSE(fit.hit_iteration_cap);
    }
    SECTION("at a hard wall (f = x on x > 0, undefined below): stays inside, finite, not converged") {
        // The infimum 0 sits on the wall x = 0, where the gradient is still 1: no interior point is stationary.
        Objective o;
        o.f = [](const Eigen::VectorXd& x) { return x[0] > 0 ? x[0] : kNaN; };
        o.g = [](const Eigen::VectorXd& x) { return vec({x[0] > 0 ? 1.0 : kNaN}); };
        o.h = [](const Eigen::VectorXd&) { return mat1(0.0); };
        const LikelihoodFitResult fit = optimize_likelihood_newton_then_lbfgs(o, vec({2.0}), 100, 1e-8);
        CHECK_FALSE(fit.converged);
        CHECK(fit.params.allFinite());
        CHECK(fit.params[0] > 0.0);
        CHECK(std::isfinite(fit.value));
        CHECK(fit.value <= 2.0);
    }
}

// --- 4. Non-finite objective, gradient or Hessian: on entry and mid-run -----------------------------------------
TEST_CASE("non-finite input fails cleanly, never throws", "[optimizer][nonfinite]") {
    auto quadratic = [] {
        Objective o;
        o.f = [](const Eigen::VectorXd& x) { return 0.5 * (x - vec({1.0, -2.0})).squaredNorm(); };
        o.g = [](const Eigen::VectorXd& x) { return Eigen::VectorXd(x - vec({1.0, -2.0})); };
        o.h = [](const Eigen::VectorXd&) { return Eigen::MatrixXd(Eigen::MatrixXd::Identity(2, 2)); };
        return o;
    };

    SECTION("NaN start: both optimizers report failure") {
        const auto alg = GENERATE(as<std::string>{}, "newton_raphson", "lbfgs");
        INFO("optimizer " << alg);
        Objective o = quadratic();
        LikelihoodFitResult fit;
        REQUIRE_NOTHROW(fit = optimize_likelihood(o, vec({kNaN, 0.0}), 50, 1e-8, alg, "newton_raphson"));
        CHECK_FALSE(fit.converged);
    }
    SECTION("NaN start: Newton fails at once, not at the cap") {
        Objective o = quadratic();
        const LikelihoodFitResult fit = optimize_likelihood_newton(o, vec({kNaN, 0.0}), 50, 1e-8);
        CHECK_FALSE(fit.converged);
        CHECK_FALSE(fit.hit_iteration_cap);
        CHECK(o.value_calls <= 2);
    }
    SECTION("objective +Inf at the start: plain Newton fails") {
        Objective o = quadratic();
        o.f = [](const Eigen::VectorXd&) { return kInf; };
        LikelihoodFitResult fit;
        REQUIRE_NOTHROW(fit = optimize_likelihood_newton(o, vec({0.0, 0.0}), 50, 1e-8));
        CHECK_FALSE(fit.converged);
    }
    SECTION("NaN gradient at the start: Newton stops at iteration 0") {
        Objective o = quadratic();
        o.g = [](const Eigen::VectorXd&) { return vec({kNaN, 0.0}); };
        const LikelihoodFitResult fit = optimize_likelihood_newton(o, vec({0.0, 0.0}), 50, 1e-8);
        CHECK_FALSE(fit.converged);
        CHECK(fit.niter == 0);
        CHECK(std::isnan(fit.gradient_norm));
    }
    SECTION("NaN Hessian at the start: Newton stops; the wrapper recovers through L-BFGS") {
        Objective plain = quadratic();
        plain.h = [](const Eigen::VectorXd&) { return Eigen::MatrixXd(Eigen::MatrixXd::Constant(2, 2, kNaN)); };
        const LikelihoodFitResult newton = optimize_likelihood_newton(plain, vec({0.0, 0.0}), 50, 1e-8);
        CHECK_FALSE(newton.converged);
        CHECK(newton.params == vec({0.0, 0.0}));

        Objective wrapped = quadratic();
        wrapped.h = plain.h;
        const LikelihoodFitResult fit = optimize_likelihood_newton_then_lbfgs(wrapped, vec({0.0, 0.0}), 100, 1e-8);
        // DECISION-v1.1.0-TODO-325: convergence is certified by the Newton decrement, which needs a usable
        // Hessian; with a NaN Hessian there is no verdict, so L-BFGS reaches the optimum but not "converged".
        CHECK_FALSE(fit.converged);
        CHECK_THAT(fit.params[0], WithinAbs(1.0, 1e-6));
        CHECK_THAT(fit.params[1], WithinAbs(-2.0, 1e-6));
    }
    SECTION("objective NaN past a cliff mid-run: the step is halved back into the finite region") {
        // f = exp(x) - 2x (minimum at log 2) is defined only for x < 1. The first full Newton step from x = -3
        // lands at about 2.9; halving brings it back.
        Objective o;
        o.f = [](const Eigen::VectorXd& x) { return x[0] < 1 ? std::exp(x[0]) - 2 * x[0] : kNaN; };
        o.g = [](const Eigen::VectorXd& x) { return vec({x[0] < 1 ? std::exp(x[0]) - 2 : kNaN}); };
        o.h = [](const Eigen::VectorXd& x) { return mat1(std::exp(x[0])); };
        const LikelihoodFitResult fit = optimize_likelihood_newton(o, vec({-3.0}), 100, 1e-10);
        CHECK(fit.converged);
        CHECK_THAT(fit.params[0], WithinRel(std::log(2.0), 1e-9));
    }
    SECTION("Hessian turns NaN after two iterations: Newton stops unconverged, the wrapper finishes") {
        Objective plain = rosenbrock();
        auto good_h = plain.h;
        plain.h = [&plain, good_h](const Eigen::VectorXd& x) {
            return plain.hessian_calls > 2 ? Eigen::MatrixXd(Eigen::MatrixXd::Constant(2, 2, kNaN)) : good_h(x);
        };
        const LikelihoodFitResult newton = optimize_likelihood_newton(plain, vec({-1.2, 1.0}), 100, 1e-8);
        CHECK_FALSE(newton.converged);
        CHECK(newton.params.allFinite());
        CHECK(std::isfinite(newton.value));

        Objective wrapped = rosenbrock();
        auto good_h2 = wrapped.h;
        wrapped.h = [&wrapped, good_h2](const Eigen::VectorXd& x) {
            return wrapped.hessian_calls > 2 ? Eigen::MatrixXd(Eigen::MatrixXd::Constant(2, 2, kNaN)) : good_h2(x);
        };
        const LikelihoodFitResult fit = optimize_likelihood_newton_then_lbfgs(wrapped, vec({-1.2, 1.0}), 1000, 1e-8);
        // DECISION-v1.1.0-TODO-325: no usable Hessian at the end, so no Newton-decrement verdict: not converged.
        CHECK_FALSE(fit.converged);
        CHECK_THAT(fit.params[0], WithinAbs(1.0, 1e-4));
        CHECK_THAT(fit.params[1], WithinAbs(1.0, 1e-4));
    }
}

// Regressions for v1.0.7-TODO-207: two defects this suite found on 2026-11-29, pinned as [!shouldfail] until the
// fix (2026-11-29) dropped the tags.
TEST_CASE("L-BFGS: a non-finite objective is never reported as converged", "[optimizer][nonfinite]") {
    // F1: optimize_likelihood_lbfgs used to judge convergence on the gradient alone. With f = +Inf everywhere and a
    // finite gradient that vanishes at (1, -2), it returned converged = true with value = +Inf, and the
    // Newton-then-L-BFGS wrapper (the default for "newton_raphson") inherited it. Now a non-finite value is never
    // converged, and a non-finite start fails at once.
    const auto alg = GENERATE(as<std::string>{}, "newton_raphson", "lbfgs");
    INFO("optimizer " << alg);
    Objective o;
    o.f = [](const Eigen::VectorXd&) { return kInf; };
    o.g = [](const Eigen::VectorXd& x) { return Eigen::VectorXd(x - vec({1.0, -2.0})); };
    o.h = [](const Eigen::VectorXd&) { return Eigen::MatrixXd(Eigen::MatrixXd::Identity(2, 2)); };
    const LikelihoodFitResult fit = optimize_likelihood(o, vec({0.0, 0.0}), 50, 1e-8, alg, "newton_raphson");
    CHECK_FALSE(fit.converged);
    CHECK_FALSE(fit.hit_iteration_cap);
}

TEST_CASE("L-BFGS: an unusable Hessian cannot certify a large-gradient stop", "[optimizer][stall]") {
    Objective o;
    o.h = [](const Eigen::VectorXd&) { return mat1(-1.0); };
    LikelihoodFitResult fit;
    fit.params = vec({0.0});
    fit.value = 100.0;
    SECTION("a small gradient no longer certifies a stop without positive-definite curvature") {
        // DECISION-v1.1.0-TODO-325: the gradient fallback for a non-positive-definite Hessian is gone;
        // kernels certify boundary optima themselves.
        lbfgs_finish_with_newton_decrement(o, fit, vec({0.1}), 1e-8, true, 1);
        CHECK_FALSE(fit.converged);
    }
    SECTION("a large gradient indicates a premature stop") {
        lbfgs_finish_with_newton_decrement(o, fit, vec({20.0}), 1e-8, true, 1);
        CHECK_FALSE(fit.converged);
    }
}

TEST_CASE("L-BFGS: a NaN start fails at once instead of running to the cap", "[optimizer][nonfinite]") {
    // F2: from a NaN start LBFGSpp used to iterate all maxit iterations (5002 objective calls for maxit = 50, each
    // line search exhausting its 100 trials) and the result said hit_iteration_cap = true, a cap rather than a
    // non-finite failure. Now the start is checked on LBFGSpp's first evaluation and the fit fails there.
    Objective o;
    o.f = [](const Eigen::VectorXd& x) { return 0.5 * (x - vec({1.0, -2.0})).squaredNorm(); };
    o.g = [](const Eigen::VectorXd& x) { return Eigen::VectorXd(x - vec({1.0, -2.0})); };
    o.h = [](const Eigen::VectorXd&) { return Eigen::MatrixXd(Eigen::MatrixXd::Identity(2, 2)); };
    const LikelihoodFitResult fit = optimize_likelihood_lbfgs(o, vec({kNaN, 0.0}), 50, 1e-8);
    CHECK_FALSE(fit.converged);
    CHECK_FALSE(fit.hit_iteration_cap);
    CHECK(o.value_calls <= 2);
}

// --- Non-finite start on a flat objective (v1.0.7-TODO-227) --------------------------------------------------------
// Found by the poisson_regression fuzz harness: with every weight 0 the objective and its gradient are 0 everywhere,
// even at an infinite warm start. Newton saw a zero gradient at the start and returned converged = true at iteration 0
// with the infinite point; v1.0.7-TODO-207's start check tests the value and gradient (finite here), not the point.
// Every entry point must fail at once on a non-finite start: not converged, not capped, the objective never called.
TEST_CASE("a non-finite start point fails at once, even where the objective is flat and finite",
          "[optimizer][nonfinite]") {
    auto flat = [] {
        Objective o;
        o.f = [](const Eigen::VectorXd&) { return 0.0; };
        o.g = [](const Eigen::VectorXd& x) { return Eigen::VectorXd::Zero(x.size()); };
        o.h = [](const Eigen::VectorXd& x) { return Eigen::MatrixXd::Zero(x.size(), x.size()); };
        return o;
    };
    for (double bad : {kInf, -kInf, kNaN}) {
        INFO("bad start coordinate = " << bad);
        const Eigen::VectorXd start = vec({0.5, bad});
        auto check = [&](const LikelihoodFitResult& fit, const Objective& o) {
            CHECK_FALSE(fit.converged);
            CHECK_FALSE(fit.hit_iteration_cap);
            CHECK(fit.niter == 0);
            CHECK(o.value_calls == 0);
        };
        SECTION("Newton") {
            Objective o = flat();
            check(optimize_likelihood_newton(o, start, 50, 1e-8), o);
        }
        SECTION("L-BFGS") {
            Objective o = flat();
            check(optimize_likelihood_lbfgs(o, start, 50, 1e-8), o);
        }
        SECTION("Newton then L-BFGS (the default path)") {
            Objective o = flat();
            check(optimize_likelihood_newton_then_lbfgs(o, start, 50, 1e-8), o);
        }
        SECTION("optimize_likelihood, both algorithms") {
            for (const char* alg : {"newton_raphson", "lbfgs"}) {
                INFO("alg = " << alg);
                Objective o = flat();
                check(optimize_likelihood(o, start, 50, 1e-8, alg, "newton_raphson"), o);
            }
        }
        SECTION("fixed-parameter wrapper, the non-finite coordinate free") {
            Objective o = flat();
            // fixed_idx is one-based; fixed values must be finite, so only a free coordinate can be non-finite.
            FixedParamSpec spec = make_fixed_param_spec(2, Eigen::VectorXi::Constant(1, 1), vec({0.5}));
            const LikelihoodFitResult fit = optimize_fixed_likelihood(o, start, spec, 50, 1e-8, "newton_raphson",
                                                                      "newton_raphson");
            check(fit, o);
        }
    }
}

TEST_CASE("Newton never reports a non-finite point as converged, even after a step overflows",
          "[optimizer][nonfinite]") {
    // f = 1 with gradient -1 at every finite point, f = 0 with gradient 0 at +Inf. From x = 1e308 with Hessian
    // 1e-308 the Newton step is +1e308, which overflows to +Inf; f drops to 0 there, so the step is accepted, and
    // the zero gradient then read as converged (checked on the pre-fix header: converged = true, x = inf).
    Objective o;
    o.f = [](const Eigen::VectorXd& x) { return std::isfinite(x[0]) ? 1.0 : 0.0; };
    o.g = [](const Eigen::VectorXd& x) { return vec({std::isfinite(x[0]) ? -1.0 : 0.0}); };
    o.h = [](const Eigen::VectorXd&) { return mat1(1e-308); };
    const LikelihoodFitResult fit = optimize_likelihood_newton(o, vec({1e308}), 50, 1e-8);
    REQUIRE(std::isinf(fit.params[0]));  // the overflow this case is about really happened
    CHECK_FALSE(fit.converged);
    CHECK_FALSE(fit.hit_iteration_cap);
}

// --- 5. Gradient-tolerance stop vs max-iteration stop -----------------------------------------------------------
TEST_CASE("the gradient-tolerance stop and the iteration-cap stop are reported apart", "[optimizer][stop]") {
    SECTION("Newton on Rosenbrock") {
        Objective done = rosenbrock();
        const LikelihoodFitResult fit = optimize_likelihood_newton(done, vec({-1.2, 1.0}), 100, 1e-8);
        CHECK(fit.converged);
        CHECK_FALSE(fit.hit_iteration_cap);
        CHECK(fit.niter < 100);
        CHECK(fit.gradient_norm < 1e-8);
        CHECK_THAT(fit.params[0], WithinAbs(1.0, 1e-8));
        CHECK_THAT(fit.params[1], WithinAbs(1.0, 1e-8));

        Objective capped = rosenbrock();
        const LikelihoodFitResult cap = optimize_likelihood_newton(capped, vec({-1.2, 1.0}), 2, 1e-8);
        CHECK_FALSE(cap.converged);
        CHECK(cap.hit_iteration_cap);
        CHECK(cap.niter == 2);
        CHECK(cap.gradient_norm > 1e-8);
    }
    SECTION("L-BFGS on Rosenbrock") {
        Objective done = rosenbrock();
        const LikelihoodFitResult fit = optimize_likelihood_lbfgs(done, vec({-1.2, 1.0}), 1000, 1e-8);
        CHECK(fit.converged);
        CHECK_FALSE(fit.hit_iteration_cap);
        CHECK_THAT(fit.params[0], WithinAbs(1.0, 1e-5));
        CHECK_THAT(fit.params[1], WithinAbs(1.0, 1e-5));

        Objective capped = rosenbrock();
        const LikelihoodFitResult cap = optimize_likelihood_lbfgs(capped, vec({-1.2, 1.0}), 3, 1e-8);
        CHECK_FALSE(cap.converged);
        CHECK(cap.hit_iteration_cap);
    }
    SECTION("a start already at the optimum stops at iteration 0") {
        Objective o = rosenbrock();
        const LikelihoodFitResult fit = optimize_likelihood_newton(o, vec({1.0, 1.0}), 100, 1e-8);
        CHECK(fit.converged);
        CHECK(fit.niter == 0);
        CHECK(fit.gradient_norm == 0.0);
    }
}
