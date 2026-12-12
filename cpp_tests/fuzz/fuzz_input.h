// Shared input decoding for the libFuzzer harnesses (native_cpp_test_suite.md TODO-5, v1.0.7-TODO-12).
// Turns the fuzzer's bytes into small model inputs: random shapes, ordinary values, and a steady share of NaN,
// +-Inf, huge, tiny, zero and repeated values, which is where kernels break.
#ifndef EDI_FUZZ_INPUT_H
#define EDI_FUZZ_INPUT_H

#include <fuzzer/FuzzedDataProvider.h>

#include <Eigen/Dense>

#include <cmath>
#include <cstdio>
#include <cstdlib>
#include <limits>

namespace edi_fuzz {

inline double special_or_regular(FuzzedDataProvider& in) {
    switch (in.ConsumeIntegralInRange<int>(0, 15)) {
        case 0: return std::numeric_limits<double>::quiet_NaN();
        case 1: return std::numeric_limits<double>::infinity();
        case 2: return -std::numeric_limits<double>::infinity();
        case 3: return 1e300;
        case 4: return -1e300;
        case 5: return 1e-300;
        case 6: return 0.0;
        case 7: return 1.0;
        default: return in.ConsumeFloatingPointInRange<double>(-50.0, 50.0);
    }
}

// Mostly finite values; specials only when `allow_special`.
inline double value(FuzzedDataProvider& in, bool allow_special) {
    return allow_special ? special_or_regular(in) : in.ConsumeFloatingPointInRange<double>(-20.0, 20.0);
}

inline Eigen::MatrixXd matrix(FuzzedDataProvider& in, int n, int p, bool allow_special) {
    Eigen::MatrixXd X(n, p);
    for (int j = 0; j < p; ++j)
        for (int i = 0; i < n; ++i) X(i, j) = value(in, allow_special);
    return X;
}

// The contract every harness enforces beyond "no crash, no sanitizer report": a fit that says converged returns
// finite coefficients.
inline void require_finite_if_converged(bool converged, const Eigen::VectorXd& coef, const char* what) {
    if (converged && !coef.allFinite()) {
        std::fprintf(stderr, "%s: converged = true with non-finite coefficients\n", what);
        std::abort();
    }
}

}  // namespace edi_fuzz

#endif
