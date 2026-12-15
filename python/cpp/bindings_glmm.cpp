// Binds GLMM-family model-fitting kernels. fast_poisson_glmm_internal is
// *defined* in R/EDI/src/fast_poisson_glmm.cpp, which is compiled as its own
// source in this same CMake target (see ../CMakeLists.txt) -- it is
// declared, not redefined, here. Nothing under python/ is a copy of
// anything in R/EDI/src.

#include <pybind11/pybind11.h>
#include <pybind11/eigen.h>
#include <pybind11/stl.h>
#include "result_map_pybind.h"
#include <Eigen/Dense>
#include <optional>
#include <string>

namespace py = pybind11;

edi::ResultMap fast_poisson_glmm_internal(
    const Eigen::Ref<const Eigen::MatrixXd>& X,
    const Eigen::Ref<const Eigen::VectorXd>& y,
    const Eigen::Ref<const Eigen::VectorXi>& group_id,
    int j_T,
    std::optional<Eigen::VectorXd> warm_start_params,
    bool smart_cold_start,
    bool estimate_only,
    int n_gh,
    int maxit,
    double eps_g,
    std::optional<Eigen::VectorXi> fixed_idx,
    std::optional<Eigen::VectorXd> fixed_values,
    std::string optimization_alg,
    std::optional<Eigen::MatrixXd> warm_start_fisher_info,
    std::optional<Eigen::VectorXd> row_weights
);

edi::ResultMap fast_gaussian_lmm_internal(
    const Eigen::Ref<const Eigen::MatrixXd>& X,
    const Eigen::Ref<const Eigen::VectorXd>& y,
    const Eigen::Ref<const Eigen::VectorXi>& group_id,
    std::optional<Eigen::VectorXd> warm_start_params,
    std::optional<Eigen::VectorXd> warm_start_beta,
    bool estimate_only,
    int maxit,
    double eps_g,
    std::optional<Eigen::VectorXi> fixed_idx,
    std::optional<Eigen::VectorXd> fixed_values,
    std::string optimization_alg,
    std::optional<Eigen::MatrixXd> warm_start_fisher_info,
    std::optional<Eigen::VectorXd> weights
);

edi::ResultMap fast_hurdle_poisson_glmm_internal(
    const Eigen::Ref<const Eigen::MatrixXd>& X,
    const Eigen::Ref<const Eigen::VectorXd>& y,
    const Eigen::Ref<const Eigen::VectorXi>& group_id,
    int j_T,
    std::optional<Eigen::VectorXd> warm_start_params,
    bool smart_cold_start,
    bool estimate_only,
    int n_gh,
    int maxit,
    double eps_g,
    std::string optimization_alg,
    std::optional<Eigen::VectorXi> fixed_idx,
    std::optional<Eigen::VectorXd> fixed_values,
    std::optional<Eigen::MatrixXd> warm_start_fisher_info
);

edi::ResultMap fast_clogit_plus_glmm_internal(
    const Eigen::Ref<const Eigen::MatrixXd>& X_disc,
    const Eigen::Ref<const Eigen::VectorXd>& y_disc,
    const Eigen::Ref<const Eigen::MatrixXd>& X_conc,
    const Eigen::Ref<const Eigen::VectorXd>& y_conc,
    const Eigen::Ref<const Eigen::VectorXi>& group_conc,
    bool has_discordant,
    bool has_concordant,
    std::optional<Eigen::VectorXd> warm_start_params,
    std::optional<Eigen::VectorXd> warm_start_beta,
    bool estimate_only,
    double max_abs_log_sigma,
    int maxit,
    double eps_g,
    std::optional<Eigen::VectorXi> fixed_idx,
    std::optional<Eigen::VectorXd> fixed_values,
    std::string optimization_alg,
    std::optional<Eigen::MatrixXd> warm_start_fisher_info,
    std::optional<Eigen::VectorXd> weights_disc,
    std::optional<Eigen::VectorXd> weights_conc,
    int n_gh
);

edi::ResultMap fast_logistic_glmm_internal(
    const Eigen::Ref<const Eigen::MatrixXd>& X,
    const Eigen::Ref<const Eigen::VectorXd>& y,
    const Eigen::Ref<const Eigen::VectorXi>& group_id,
    int j_T,
    std::optional<Eigen::VectorXd> warm_start_params,
    bool smart_cold_start,
    bool estimate_only,
    int n_gh,
    int maxit,
    double eps_g,
    std::string optimization_alg,
    std::optional<Eigen::VectorXi> fixed_idx,
    std::optional<Eigen::VectorXd> fixed_values,
    std::optional<Eigen::MatrixXd> warm_start_fisher_info
);

void bind_glmm(py::module_& m) {
    m.def("fast_poisson_glmm", [](const Eigen::Ref<const Eigen::MatrixXd>& X,
                                   const Eigen::Ref<const Eigen::VectorXd>& y,
                                   const Eigen::Ref<const Eigen::VectorXi>& group_id,
                                   int j_T,
                                   std::optional<Eigen::VectorXd> warm_start_params,
                                   bool smart_cold_start,
                                   bool estimate_only,
                                   int n_gh,
                                   int maxit,
                                   double eps_g,
                                   std::optional<Eigen::VectorXi> fixed_idx,
                                   std::optional<Eigen::VectorXd> fixed_values,
                                   std::string optimization_alg,
                                   std::optional<Eigen::MatrixXd> warm_start_fisher_info,
                                   std::optional<Eigen::VectorXd> row_weights) {
        return edi::to_py_dict(fast_poisson_glmm_internal(
            X, y, group_id, j_T, warm_start_params, smart_cold_start,
            estimate_only, n_gh, maxit, eps_g, fixed_idx, fixed_values,
            optimization_alg, warm_start_fisher_info, row_weights));
    },
    py::arg("X"), py::arg("y"), py::arg("group_id"), py::arg("j_T"),
    py::arg("warm_start_params") = py::none(),
    py::arg("smart_cold_start") = true,
    py::arg("estimate_only") = false,
    py::arg("n_gh") = 40,
    py::arg("maxit") = 300,
    py::arg("eps_g") = 1e-6,
    py::arg("fixed_idx") = py::none(),
    py::arg("fixed_values") = py::none(),
    py::arg("optimization_alg") = "lbfgs",
    py::arg("warm_start_fisher_info") = py::none(),
    py::arg("row_weights") = py::none(),
    "Fits a Poisson log-linear mixed model with a single Gaussian random\n"
    "intercept per group (e.g. a matched pair from a KK-style matched\n"
    "design): Y_ij ~ Poisson(mu_ij), log(mu_ij) = x_ij^T beta + u_i,\n"
    "u_i ~ Normal(0, sigma^2). The marginal likelihood for each group\n"
    "integrates the random intercept out via n_gh-point adaptive Gauss-Hermite\n"
    "quadrature, centred and scaled at each group's conditional mode of u_i\n"
    "(as fast_hurdle_poisson_glmm; DECISION-v1.1.0-TODO-324a). Otherwise it is\n"
    "the same GLMM engine used by fast_ordinal_glmm -- see that\n"
    "function's docstring, ported from its documented R sibling\n"
    "fast_ordinal_glmm_cpp, for the shared quadrature/optimization machinery:\n"
    "reparameterization, log_sigma clamping to +/- max_abs_log_sigma, the\n"
    "variance_boundary_hit diagnostic, and the finite-difference Hessian used\n"
    "for inference), then maximized on the log-sigma scale via L-BFGS over\n"
    "[beta, log_sigma]. j_T selects which beta coefficient's individual\n"
    "variance (ssq_b_T) is computed. No R-side roxygen documents this raw\n"
    "kernel directly (fast_poisson_glmm.cpp has none); shared adaptive-\n"
    "quadrature parameter meanings (group_id/j_T/n_gh/etc.) are grounded in\n"
    "R/EDI/man/ documentation for the sibling fast_ordinal_glmm_cpp. Analogous\n"
    "to statsmodels' PoissonBayesMixedGLM or R's lme4::glmer(family=poisson);\n"
    "see https://www.statsmodels.org/stable/mixed_linear.html.\n\n"
    "Parameters\n"
    "----------\n"
    "X : ndarray\n"
    "    Numeric matrix of predictors, including an intercept column (the\n"
    "    kernel does not add one); InferenceCountKKGLMM passes (intercept, w, covariates).\n"
    "y : ndarray\n"
    "    Numeric vector of count responses.\n"
    "group_id : ndarray of int\n"
    "    Group (random-intercept cluster) identifiers, one per row of X/y.\n"
    "j_T : int\n"
    "    0-based index of the treatment effect in the beta vector.\n"
    "warm_start_params : ndarray, optional\n"
    "    Optional starting values for all parameters [beta, log_sigma]. If\n"
    "    provided, smart_cold_start is ignored.\n"
    "smart_cold_start : bool, default True\n"
    "    If True, use an initial OLS-based guess when starting from scratch. Ignored\n"
    "    if a warm start is provided.\n"
    "estimate_only : bool, default False\n"
    "    If True, skip variance-component calculations.\n"
    "n_gh : int, default 40\n"
    "    Number of adaptive Gauss-Hermite quadrature nodes used to integrate out the\n"
    "    random intercept (40 keeps the treatment estimate within 1e-3 SE and\n"
    "    log_sigma within 1e-3 of a 100-node fit up to a pair SD of 3).\n"
    "maxit : int, default 300\n"
    "    Maximum number of iterations.\n"
    "eps_g : float, default 1e-6\n"
    "    Convergence tolerance for the gradient.\n"
    "fixed_idx : ndarray of int, optional\n"
    "    Optional 1-based indices of fixed parameters.\n"
    "fixed_values : ndarray, optional\n"
    "    Optional values for fixed parameters.\n"
    "optimization_alg : str, default \"lbfgs\"\n"
    "    Optimization algorithm.\n"
    "warm_start_fisher_info : ndarray, optional\n"
    "    Optional initial Fisher information matrix for the first iteration.\n"
    "row_weights : ndarray, optional\n"
    "    Optional nonnegative row weights. Each group's integrated log-likelihood\n"
    "    is multiplied by its group weight (zero-weight rows dropped; group weight =\n"
    "    mean of its rows' weights), so integer weights equal replicating groups.");

    m.def("fast_gaussian_lmm", [](const Eigen::Ref<const Eigen::MatrixXd>& X,
                                   const Eigen::Ref<const Eigen::VectorXd>& y,
                                   const Eigen::Ref<const Eigen::VectorXi>& group_id,
                                   std::optional<Eigen::VectorXd> warm_start_params,
                                   std::optional<Eigen::VectorXd> warm_start_beta,
                                   bool estimate_only,
                                   int maxit,
                                   double eps_g,
                                   std::optional<Eigen::VectorXi> fixed_idx,
                                   std::optional<Eigen::VectorXd> fixed_values,
                                   std::string optimization_alg,
                                   std::optional<Eigen::MatrixXd> warm_start_fisher_info,
                                   std::optional<Eigen::VectorXd> weights) {
        edi::ResultMap res = fast_gaussian_lmm_internal(
            X, y, group_id, warm_start_params, warm_start_beta, estimate_only,
            maxit, eps_g, fixed_idx, fixed_values, optimization_alg, warm_start_fisher_info, weights);
        return edi::to_py_dict(res);
    },
    py::arg("X"), py::arg("y"), py::arg("group_id"),
    py::arg("warm_start_params") = py::none(),
    py::arg("warm_start_beta") = py::none(),
    py::arg("estimate_only") = false,
    py::arg("maxit") = 300,
    py::arg("eps_g") = 1e-6,
    py::arg("fixed_idx") = py::none(),
    py::arg("fixed_values") = py::none(),
    py::arg("optimization_alg") = "lbfgs",
    py::arg("warm_start_fisher_info") = py::none(),
    py::arg("weights") = py::none(),
    "Fits a Gaussian linear mixed model with a single random intercept per\n"
    "group: Y_ij = x_ij^T beta + u_i + eps_ij, u_i ~ Normal(0, sigma_b^2),\n"
    "eps_ij ~ Normal(0, sigma_e^2) independent of u_i -- the continuous-\n"
    "response counterpart of fast_ordinal_glmm/fast_poisson_glmm, but here the\n"
    "random intercept has a closed-form marginal likelihood (compound-\n"
    "symmetric within-group covariance sigma_e^2*I + sigma_b^2*J), so no\n"
    "Gauss-Hermite quadrature is needed; both variance components are\n"
    "optimized on the log scale via L-BFGS jointly with beta. Returned 'b' is\n"
    "[beta, log_sigma_e, log_sigma_b] (plain array, not R's named vector). No\n"
    "R-side roxygen documents this raw kernel directly (fast_gaussian_lmm.cpp\n"
    "has none); shared parameter meanings are grounded in R/EDI/man/\n"
    "documentation for the sibling fast_ordinal_glmm_cpp. Analogous to\n"
    "statsmodels' MixedLM or R's lme4::lmer; see\n"
    "https://www.statsmodels.org/stable/mixed_linear.html.\n\n"
    "Parameters\n"
    "----------\n"
    "X : ndarray\n"
    "    Numeric matrix of predictors, including an intercept column (the\n"
    "    kernel does not add one); InferenceContinKKGLMM passes (intercept, w, covariates).\n"
    "y : ndarray\n"
    "    Numeric vector of continuous responses.\n"
    "group_id : ndarray of int\n"
    "    Group (random-intercept cluster) identifiers, one per row of X/y.\n"
    "warm_start_params : ndarray, optional\n"
    "    Optional starting values for all parameters [beta, log_sigma_e,\n"
    "    log_sigma_b].\n"
    "warm_start_beta : ndarray, optional\n"
    "    Optional starting values for the fixed-effect coefficients only.\n"
    "estimate_only : bool, default False\n"
    "    If True, skip variance-component calculations.\n"
    "maxit : int, default 300\n"
    "    Maximum number of iterations.\n"
    "eps_g : float, default 1e-6\n"
    "    Convergence tolerance for the gradient.\n"
    "fixed_idx : ndarray of int, optional\n"
    "    Optional 1-based indices of fixed parameters.\n"
    "fixed_values : ndarray, optional\n"
    "    Optional values for fixed parameters.\n"
    "optimization_alg : str, default \"lbfgs\"\n"
    "    Optimization algorithm.\n"
    "warm_start_fisher_info : ndarray, optional\n"
    "    Optional initial Fisher information matrix for the first iteration.\n"
    "weights : ndarray, optional\n"
    "    Optional nonnegative row weights. Each group's marginal log-likelihood is\n"
    "    multiplied by its group weight (zero-weight rows dropped; group weight =\n"
    "    mean of its rows' weights), so integer weights equal replicating groups.");

    m.def("fast_logistic_glmm", [](const Eigen::Ref<const Eigen::MatrixXd>& X,
                                    const Eigen::Ref<const Eigen::VectorXd>& y,
                                    const Eigen::Ref<const Eigen::VectorXi>& group_id,
                                    int j_T,
                                    std::optional<Eigen::VectorXd> warm_start_params,
                                    bool smart_cold_start,
                                    bool estimate_only,
                                    int n_gh,
                                    int maxit,
                                    double eps_g,
                                    std::string optimization_alg,
                                    std::optional<Eigen::VectorXi> fixed_idx,
                                    std::optional<Eigen::VectorXd> fixed_values,
                                    std::optional<Eigen::MatrixXd> warm_start_fisher_info) {
        edi::ResultMap res = fast_logistic_glmm_internal(
            X, y, group_id, j_T, warm_start_params, smart_cold_start, estimate_only,
            n_gh, maxit, eps_g, optimization_alg, fixed_idx, fixed_values, warm_start_fisher_info);
        return edi::to_py_dict(res);
    },
    py::arg("X"), py::arg("y"), py::arg("group_id"), py::arg("j_T"),
    py::arg("warm_start_params") = py::none(),
    py::arg("smart_cold_start") = true,
    py::arg("estimate_only") = false,
    py::arg("n_gh") = 20,
    py::arg("maxit") = 300,
    py::arg("eps_g") = 1e-6,
    py::arg("optimization_alg") = "lbfgs",
    py::arg("fixed_idx") = py::none(),
    py::arg("fixed_values") = py::none(),
    py::arg("warm_start_fisher_info") = py::none(),
    "Fits a logistic mixed model with a single Gaussian random intercept per\n"
    "group: Y_ij ~ Bernoulli(expit(x_ij^T beta + u_i)), u_i ~ Normal(0,\n"
    "sigma^2), using the same n_gh-point Gauss-Hermite marginal-likelihood\n"
    "quadrature and reparameterized log_sigma optimization as fast_poisson_glmm\n"
    "and fast_ordinal_glmm (see fast_ordinal_glmm's docstring, ported from its\n"
    "documented R sibling fast_ordinal_glmm_cpp, for the shared\n"
    "quadrature/optimization machinery). No R-side roxygen documents this raw\n"
    "kernel directly (fast_logistic_glmm.cpp has none) -- and unlike every\n"
    "other kernel in this module, this one currently has no R6 consumer class\n"
    "in R/EDI/R either (bound and working, but nothing in the R package calls\n"
    "it yet); parameter meanings are grounded in R/EDI/man/ documentation for\n"
    "the sibling fast_ordinal_glmm_cpp, which uses the same GLMM engine.\n"
    "Analogous to R's lme4::glmer(family=binomial) (statsmodels' BinomialBayesMixedGLM\n"
    "is the nearest Python analog, via a different -- variational Bayes --\n"
    "fitting approach); see https://www.statsmodels.org/stable/mixed_linear.html.\n\n"
    "Parameters\n"
    "----------\n"
    "X : ndarray\n"
    "    Numeric matrix of predictors, including an intercept column (the\n"
    "    kernel does not add one); the model is X beta + u_i with beta_0 the intercept.\n"
    "y : ndarray\n"
    "    Numeric vector of binary (0/1) responses.\n"
    "group_id : ndarray of int\n"
    "    Group (random-intercept cluster) identifiers, one per row of X/y.\n"
    "j_T : int\n"
    "    0-based index of the treatment effect in the beta vector.\n"
    "warm_start_params : ndarray, optional\n"
    "    Optional starting values for all parameters [beta, log_sigma]. If\n"
    "    provided, smart_cold_start is ignored.\n"
    "smart_cold_start : bool, default True\n"
    "    If True, use an initial OLS-based guess when starting from scratch. Ignored\n"
    "    if a warm start is provided.\n"
    "estimate_only : bool, default False\n"
    "    If True, skip variance-component calculations.\n"
    "n_gh : int, default 20\n"
    "    Number of Gauss-Hermite quadrature nodes used to integrate out the random\n"
    "    intercept.\n"
    "maxit : int, default 300\n"
    "    Maximum number of iterations.\n"
    "eps_g : float, default 1e-6\n"
    "    Convergence tolerance for the gradient.\n"
    "optimization_alg : str, default \"lbfgs\"\n"
    "    Optimization algorithm.\n"
    "fixed_idx : ndarray of int, optional\n"
    "    Optional 1-based indices of fixed parameters.\n"
    "fixed_values : ndarray, optional\n"
    "    Optional values for fixed parameters.\n"
    "warm_start_fisher_info : ndarray, optional\n"
    "    Optional initial Fisher information matrix for the first iteration.");

    m.def("fast_hurdle_poisson_glmm", [](const Eigen::Ref<const Eigen::MatrixXd>& X,
                                          const Eigen::Ref<const Eigen::VectorXd>& y,
                                          const Eigen::Ref<const Eigen::VectorXi>& group_id,
                                          int j_T,
                                          std::optional<Eigen::VectorXd> warm_start_params,
                                          bool smart_cold_start,
                                          bool estimate_only,
                                          int n_gh,
                                          int maxit,
                                          double eps_g,
                                          std::string optimization_alg,
                                          std::optional<Eigen::VectorXi> fixed_idx,
                                          std::optional<Eigen::VectorXd> fixed_values,
                                          std::optional<Eigen::MatrixXd> warm_start_fisher_info) {
        edi::ResultMap res = fast_hurdle_poisson_glmm_internal(
            X, y, group_id, j_T, warm_start_params, smart_cold_start, estimate_only,
            n_gh, maxit, eps_g, optimization_alg, fixed_idx, fixed_values, warm_start_fisher_info);
        return edi::to_py_dict(res);
    },
    py::arg("X"), py::arg("y"), py::arg("group_id"), py::arg("j_T"),
    py::arg("warm_start_params") = py::none(),
    py::arg("smart_cold_start") = true,
    py::arg("estimate_only") = false,
    py::arg("n_gh") = 40,
    py::arg("maxit") = 300,
    py::arg("eps_g") = 1e-6,
    py::arg("optimization_alg") = "lbfgs",
    py::arg("fixed_idx") = py::none(),
    py::arg("fixed_values") = py::none(),
    py::arg("warm_start_fisher_info") = py::none(),
    "Fits only the count part of a hurdle-Poisson mixed model: a\n"
    "zero-truncated Poisson count model with mean mu_ij = exp(x_ij^T beta+u_i),\n"
    "u_i ~ Normal(0, sigma^2), fitted on the rows with y > 0 (rows with y = 0\n"
    "are dropped). The logistic hurdle part (whether any count occurs) is not\n"
    "estimated by this kernel and no hurdle coefficients are returned (see\n"
    "fast_hurdle_negbin's docstring in bindings_count.cpp for the general\n"
    "hurdle-vs-zero-inflated distinction, here with a Poisson rather than\n"
    "negative-binomial count part). The random intercept's marginal\n"
    "likelihood is integrated out via n_gh-point adaptive Gauss-Hermite\n"
    "quadrature, centred at each pair's conditional mode of the random\n"
    "intercept (fast_ordinal_glmm/fast_poisson_glmm use the plain rule; see\n"
    "fast_ordinal_glmm's docstring for the shared optimization machinery). No R-side\n"
    "roxygen documents this raw kernel directly\n"
    "(fast_hurdle_poisson_glmm.cpp has none); parameter meanings are grounded\n"
    "in R/EDI/man/ documentation for the sibling fast_ordinal_glmm_cpp, which\n"
    "uses the same GLMM engine. No close single-call Python analog; combines\n"
    "a hurdle count model (statsmodels HurdleCountModel) with a random\n"
    "intercept (statsmodels MixedLM-style quadrature).\n\n"
    "Parameters\n"
    "----------\n"
    "X : ndarray\n"
    "    Numeric matrix of predictors, including an intercept column (the\n"
    "    kernel does not add one); InferenceCountKKHurdlePoissonOneLik passes (intercept, w, covariates).\n"
    "y : ndarray\n"
    "    Numeric vector of count responses.\n"
    "group_id : ndarray of int\n"
    "    Group (random-intercept cluster) identifiers, one per row of X/y.\n"
    "j_T : int\n"
    "    0-based index of the treatment effect in the beta vector.\n"
    "warm_start_params : ndarray, optional\n"
    "    Optional starting values for all parameters, length ncol(X) + 1, laid\n"
    "    out as [beta (ncol(X) entries), log_sigma]. If provided,\n"
    "    smart_cold_start is ignored.\n"
    "smart_cold_start : bool, default True\n"
    "    If True, use an initial OLS-based guess when starting from scratch. Ignored\n"
    "    if a warm start is provided.\n"
    "estimate_only : bool, default False\n"
    "    If True, skip variance-component calculations.\n"
    "n_gh : int, default 40\n"
    "    Number of adaptive Gauss-Hermite quadrature nodes used to integrate out\n"
    "    the random intercept.\n"
    "maxit : int, default 300\n"
    "    Maximum number of iterations.\n"
    "eps_g : float, default 1e-6\n"
    "    Convergence tolerance for the gradient.\n"
    "optimization_alg : str, default \"lbfgs\"\n"
    "    Optimization algorithm.\n"
    "fixed_idx : ndarray of int, optional\n"
    "    Optional 1-based indices of fixed parameters into the ncol(X) + 1\n"
    "    vector [beta, log_sigma].\n"
    "fixed_values : ndarray, optional\n"
    "    Optional values for fixed parameters.\n"
    "warm_start_fisher_info : ndarray, optional\n"
    "    Optional initial Fisher information matrix for the first iteration;\n"
    "    must be (ncol(X) + 1) x (ncol(X) + 1), ordered as [beta, log_sigma].");

    m.def("fast_clogit_plus_glmm", [](const Eigen::Ref<const Eigen::MatrixXd>& X_disc,
                                       const Eigen::Ref<const Eigen::VectorXd>& y_disc,
                                       const Eigen::Ref<const Eigen::MatrixXd>& X_conc,
                                       const Eigen::Ref<const Eigen::VectorXd>& y_conc,
                                       const Eigen::Ref<const Eigen::VectorXi>& group_conc,
                                       bool has_discordant,
                                       bool has_concordant,
                                       std::optional<Eigen::VectorXd> warm_start_params,
                                       std::optional<Eigen::VectorXd> warm_start_beta,
                                       bool estimate_only,
                                       double max_abs_log_sigma,
                                       int maxit,
                                       double eps_g,
                                       std::optional<Eigen::VectorXi> fixed_idx,
                                       std::optional<Eigen::VectorXd> fixed_values,
                                       std::string optimization_alg,
                                       std::optional<Eigen::MatrixXd> warm_start_fisher_info,
                                       int n_gh,
                                       std::optional<Eigen::VectorXd> weights_disc,
                                       std::optional<Eigen::VectorXd> weights_conc) {
        edi::ResultMap res = fast_clogit_plus_glmm_internal(
            X_disc, y_disc, X_conc, y_conc, group_conc, has_discordant, has_concordant,
            warm_start_params, warm_start_beta, estimate_only, max_abs_log_sigma, maxit, eps_g,
            fixed_idx, fixed_values, optimization_alg, warm_start_fisher_info,
            weights_disc, weights_conc, n_gh);
        return edi::to_py_dict(res);
    },
    py::arg("X_disc"), py::arg("y_disc"), py::arg("X_conc"), py::arg("y_conc"), py::arg("group_conc"),
    py::arg("has_discordant"), py::arg("has_concordant"),
    py::arg("warm_start_params") = py::none(),
    py::arg("warm_start_beta") = py::none(),
    py::arg("estimate_only") = false,
    py::arg("max_abs_log_sigma") = 8.0,
    py::arg("maxit") = 200,
    py::arg("eps_g") = 1e-5,
    py::arg("fixed_idx") = py::none(),
    py::arg("fixed_values") = py::none(),
    py::arg("optimization_alg") = "lbfgs",
    py::arg("warm_start_fisher_info") = py::none(),
    py::arg("n_gh") = 20,
    py::arg("weights_disc") = py::none(),
    py::arg("weights_conc") = py::none(),
    "Jointly fits a single shared beta across two structurally different\n"
    "binary-outcome likelihoods for a KK matched-pair-plus-reservoir design,\n"
    "combined into one log-likelihood and optimized together (the binary-\n"
    "outcome analogue of fast_cpoisson_combined in bindings_count.cpp, whose\n"
    "docstring documents the same pair-plus-reservoir combination strategy for\n"
    "Poisson counts): (1) a conditional-logit component (has_discordant=True)\n"
    "over discordant matched pairs (X_disc/y_disc) -- pairs with different\n"
    "outcomes have their pair-specific nuisance intercept conditioned out\n"
    "exactly, exactly as in ordinary matched-pair conditional logistic\n"
    "regression, contributing no random-effect term; and (2) a random-\n"
    "intercept logistic-GLMM component (has_concordant=True) over concordant/\n"
    "reservoir subjects (X_conc/y_conc, grouped by group_conc), fit the same\n"
    "way as fast_logistic_glmm via n_gh-point Gauss-Hermite quadrature (see\n"
    "fast_ordinal_glmm's docstring for the shared quadrature/optimization\n"
    "machinery, including the log_sigma clamp to +/- max_abs_log_sigma). Both\n"
    "components share the same beta; only the concordant component estimates\n"
    "a random-intercept variance. No R-side roxygen documents this raw kernel\n"
    "directly (fast_clogit_plus_glmm.cpp has none); shared parameter meanings\n"
    "are grounded in R/EDI/man/ documentation for the sibling\n"
    "fast_ordinal_glmm_cpp. Analogous to combining statsmodels'\n"
    "ConditionalLogit for the discordant-pair component with a\n"
    "lme4::glmer(family=binomial)-style random-intercept GLMM for the\n"
    "reservoir component; see\n"
    "https://www.statsmodels.org/stable/generated/statsmodels.discrete.conditional_models.ConditionalLogit.html.\n\n"
    "Parameters\n"
    "----------\n"
    "X_disc : ndarray\n"
    "    Predictor matrix for the discordant (matched-pair) subjects.\n"
    "y_disc : ndarray\n"
    "    Response vector for the discordant subjects.\n"
    "X_conc : ndarray\n"
    "    Predictor matrix for the concordant (reservoir) subjects.\n"
    "y_conc : ndarray\n"
    "    Response vector for the concordant subjects.\n"
    "group_conc : ndarray of int\n"
    "    Group (random-intercept cluster) identifiers for the concordant subjects.\n"
    "    Groups are built from runs of equal adjacent values (no sorting), so\n"
    "    X_conc/y_conc/group_conc rows must be ordered so each group is\n"
    "    contiguous; otherwise each run becomes its own group.\n"
    "has_discordant : bool\n"
    "    Whether any discordant pairs are present (enables the conditional-logit\n"
    "    component).\n"
    "has_concordant : bool\n"
    "    Whether any concordant/reservoir subjects are present (enables the\n"
    "    random-intercept-GLMM component).\n"
    "warm_start_params : ndarray, optional\n"
    "    Optional starting values for all parameters.\n"
    "warm_start_beta : ndarray, optional\n"
    "    Optional starting values for the coefficients only.\n"
    "estimate_only : bool, default False\n"
    "    If True, skip variance-component calculations.\n"
    "max_abs_log_sigma : float, default 8.0\n"
    "    Maximum allowed value for log(sigma) (the random-intercept SD), bounding\n"
    "    the optimizer away from a degenerate/unbounded variance-component\n"
    "    estimate.\n"
    "maxit : int, default 200\n"
    "    Maximum number of iterations.\n"
    "eps_g : float, default 1e-5\n"
    "    Convergence tolerance for the gradient.\n"
    "fixed_idx : ndarray of int, optional\n"
    "    Optional 1-based indices of fixed parameters into the parameter vector\n"
    "    [beta, log_sigma] when has_concordant is True, or [beta] otherwise.\n"
    "    0 or an out-of-range index raises.\n"
    "fixed_values : ndarray, optional\n"
    "    Optional values for fixed parameters.\n"
    "optimization_alg : str, default \"lbfgs\"\n"
    "    Optimization algorithm.\n"
    "warm_start_fisher_info : ndarray, optional\n"
    "    Optional initial Fisher information matrix for the first iteration.\n"
    "n_gh : int, default 20\n"
    "    Number of Gauss-Hermite quadrature nodes used to integrate out the random\n"
    "    intercept.\n"
    "weights_disc : ndarray, optional\n"
    "    Optional positive weights, one per discordant pair row of X_disc (R\n"
    "    passes Bayesian-bootstrap row weights here). None means unit weights.\n"
    "weights_conc : ndarray, optional\n"
    "    Optional positive weights, one per concordant/reservoir row of X_conc.\n"
    "    Each group's integrated log-likelihood is multiplied by the mean of its\n"
    "    rows' weights. None means unit weights.");
}
