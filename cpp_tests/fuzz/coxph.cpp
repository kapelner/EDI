// libFuzzer harness: fast_coxph_regression_internal (R/EDI/src/fast_coxph_regression.cpp), both optimizers.
// Inputs: 1-40 subjects, 1-4 covariates, survival times with ties, any event pattern, covariates that may be NaN,
// +-Inf or extreme, and an optional warm start. A classed failure (std::exception) is fine; a crash, a sanitizer
// report, or converged = true with non-finite coefficients is a finding.
#include "fuzz_input.h"

#include "result_map.h"

#include <optional>
#include <stdexcept>
#include <string>

edi::ResultMap fast_coxph_regression_internal(
    const Eigen::Ref<const Eigen::MatrixXd>& X, const Eigen::Ref<const Eigen::VectorXd>& y,
    const Eigen::Ref<const Eigen::VectorXd>& dead, std::optional<Eigen::VectorXd> warm_start_beta,
    bool smart_cold_start, bool estimate_only, int maxit, double tol, std::optional<Eigen::VectorXi> fixed_idx,
    std::optional<Eigen::VectorXd> fixed_values, std::string optimization_alg,
    std::optional<Eigen::MatrixXd> warm_start_fisher_info);

extern "C" int LLVMFuzzerTestOneInput(const uint8_t* data, size_t size) {
    FuzzedDataProvider in(data, size);
    const int n = in.ConsumeIntegralInRange<int>(1, 40);
    const int p = in.ConsumeIntegralInRange<int>(1, 4);
    const bool special_x = in.ConsumeBool();
    const std::string alg = in.ConsumeBool() ? "lbfgs" : "newton_raphson";
    const bool smart = in.ConsumeBool();
    const bool estimate_only = in.ConsumeBool();

    Eigen::VectorXd y(n), dead(n);
    for (int i = 0; i < n; ++i) {
        // A few distinct times, so ties are common.
        y[i] = 1.0 + in.ConsumeIntegralInRange<int>(0, 7) * in.ConsumeFloatingPointInRange<double>(0.5, 2.0);
        dead[i] = in.ConsumeBool() ? 1.0 : 0.0;
    }
    const Eigen::MatrixXd X = edi_fuzz::matrix(in, n, p, special_x);
    std::optional<Eigen::VectorXd> warm;
    if (in.ConsumeBool()) {
        Eigen::VectorXd w(p);
        for (int q = 0; q < p; ++q) w[q] = edi_fuzz::value(in, special_x);
        warm = w;
    }

    try {
        const edi::ResultMap r = fast_coxph_regression_internal(X, y, dead, warm, smart, estimate_only, 30, 1e-9,
                                                                std::nullopt, std::nullopt, alg, std::nullopt);
        const bool* converged = r.get_if<bool>("converged");
        const Eigen::VectorXd* coef = r.get_if<Eigen::VectorXd>("coefficients");
        if (converged == nullptr || coef == nullptr || coef->size() != p) std::abort();
        edi_fuzz::require_finite_if_converged(*converged, *coef, "coxph");
    } catch (const std::exception&) {
        // Classed failure: allowed.
    }
    return 0;
}
