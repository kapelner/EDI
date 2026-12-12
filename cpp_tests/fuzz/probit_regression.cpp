// libFuzzer harness: fast_probit_regression_internal (R/EDI/src/fast_probit_regression.cpp), its own IRLS loop and
// the shared L-BFGS (any other algorithm name runs IRLS). Added to check whether the kernels with their own
// Newton/IRLS loop share the logistic gap of v1.0.7-TODO-214. Inputs: 1-40 rows, 1-4 columns, 0/1 responses (the R
// and Python wrappers validate y), weights that may be zero, covariates that may be NaN, +-Inf or extreme
// (separation is common at this size), and an optional warm start. A classed failure (std::exception) is fine; a
// crash, a sanitizer report, or converged = true with non-finite coefficients is a finding.
#include "fuzz_input.h"

#include "_helper_functions_core.h"

#include <optional>
#include <stdexcept>
#include <string>

ModelResult fast_probit_regression_internal(
    const Eigen::Ref<const Eigen::MatrixXd>& X, const Eigen::Ref<const Eigen::VectorXd>& y,
    const Eigen::Ref<const Eigen::VectorXd>& weights, std::optional<Eigen::VectorXd> warm_start_beta,
    bool smart_cold_start, int maxit, double tol, std::optional<Eigen::VectorXi> fixed_idx,
    std::optional<Eigen::VectorXd> fixed_values, std::string optimization_alg,
    std::optional<Eigen::VectorXd> warm_start_weights, std::optional<Eigen::MatrixXd> warm_start_fisher_info,
    bool estimate_only);

extern "C" int LLVMFuzzerTestOneInput(const uint8_t* data, size_t size) {
    FuzzedDataProvider in(data, size);
    const int n = in.ConsumeIntegralInRange<int>(1, 40);
    const int p = in.ConsumeIntegralInRange<int>(1, 4);
    const bool special_x = in.ConsumeBool();
    const std::string alg = in.ConsumeBool() ? "lbfgs" : "irls";
    const bool smart = in.ConsumeBool();
    const bool estimate_only = in.ConsumeBool();

    Eigen::VectorXd y(n), w(n);
    for (int i = 0; i < n; ++i) {
        y[i] = in.ConsumeBool() ? 1.0 : 0.0;
        w[i] = in.ConsumeIntegralInRange<int>(0, 7) == 0 ? 0.0 : in.ConsumeFloatingPointInRange<double>(0.1, 5.0);
    }
    const Eigen::MatrixXd X = edi_fuzz::matrix(in, n, p, special_x);
    std::optional<Eigen::VectorXd> warm;
    if (in.ConsumeBool()) {
        Eigen::VectorXd b(p);
        for (int q = 0; q < p; ++q) b[q] = edi_fuzz::value(in, special_x);
        warm = b;
    }

    try {
        const ModelResult r = fast_probit_regression_internal(X, y, w, warm, smart, 30, 1e-8, std::nullopt,
                                                                std::nullopt, alg, std::nullopt, std::nullopt,
                                                                estimate_only);
        if (r.b.size() != p) std::abort();
        edi_fuzz::require_finite_if_converged(r.converged, r.b, "probit_regression");
    } catch (const std::exception&) {
        // Classed failure: allowed.
    }
    return 0;
}
