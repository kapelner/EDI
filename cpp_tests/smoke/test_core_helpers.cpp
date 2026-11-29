// Scaffold smoke test for the native C++ suite (v1.0.7-TODO-12, native_cpp_test_suite.md TODO-2).
// It proves that _helper_functions_core.h compiles under EDI_CORE_ONLY with no R headers, that Catch2 and
// CTest discovery work, and that both float-matcher styles behave. It is not a kernel-result test.

#include "_helper_functions_core.h"

#include <catch_amalgamated.hpp>

#include <cmath>
#include <limits>

using Catch::Matchers::WithinAbs;
using Catch::Matchers::WithinRel;
using Catch::Matchers::WithinULP;

TEST_CASE("plogis_safe is the logistic CDF and stays finite in both tails", "[smoke]") {
    CHECK(plogis_safe(0.0) == 0.5);
    const double x = GENERATE(-3.0, -0.5, 0.25, 2.0);
    CHECK_THAT(plogis_safe(x), WithinRel(1.0 / (1.0 + std::exp(-x)), 1e-15));
    CHECK_THAT(plogis_safe(x) + plogis_safe(-x), WithinULP(1.0, 2));
    CHECK(plogis_safe(-800.0) == 0.0);
    CHECK(plogis_safe(800.0) == 1.0);
}

TEST_CASE("log1pexp_safe does not overflow", "[smoke]") {
    CHECK_THAT(log1pexp_safe(0.0), WithinRel(std::log(2.0), 1e-15));
    CHECK(log1pexp_safe(1000.0) == 1000.0);
    CHECK_THAT(log1pexp_safe(-1000.0), WithinAbs(0.0, 1e-300));
    CHECK(std::isfinite(log1pexp_safe(std::numeric_limits<double>::max())));
}

TEST_CASE("all_finite_vec rejects NaN and both infinities", "[smoke]") {
    Eigen::VectorXd v(3);
    v << 1.0, -2.0, 3.0;
    CHECK(all_finite_vec(v));
    SECTION("NaN") { v[1] = std::numeric_limits<double>::quiet_NaN(); CHECK_FALSE(all_finite_vec(v)); }
    SECTION("+Inf") { v[2] = std::numeric_limits<double>::infinity(); CHECK_FALSE(all_finite_vec(v)); }
    SECTION("-Inf") { v[0] = -std::numeric_limits<double>::infinity(); CHECK_FALSE(all_finite_vec(v)); }
}
