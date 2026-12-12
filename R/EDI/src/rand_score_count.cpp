#ifdef EDI_CORE_ONLY
#include "_helper_functions_core.h"
#include "result_map.h"
#else
#include "_helper_functions.h"
#include "result_map_rcpp.h"
#include <RcppEigen.h>
#endif
#include <algorithm>
#include <cmath>
#include <limits>
#include <stdexcept>
#include <string>
#include <vector>

#ifndef EDI_CORE_ONLY
using namespace Rcpp;
#endif

// v1.1.0-TODO-300 (randomization_score_statistic_all_classes.md TODO-5): the count classes' score randomization
// statistic T(w) = sum_i w_i r_i, where r_i is unit i's contribution to the score of the treatment coefficient at
// the null fit (every term containing w removed from every model part, so the fit does not depend on the
// assignment). The treatment enters each part's linear predictor as beta_T w_i, so unit i's contribution to the
// score of that part's beta_T is w_i times d log f(y_i) / d eta_i at the null fit. The cores below take the null
// fit's parameters (fitted by the classes' existing C++ kernels on the null designs) and return those per-unit
// eta-derivatives; sum_i w_i r_i equals the kernels' total treatment score (get_poisson_regression_score_cpp(),
// get_negbin_regression_score_cpp(), get_zero_augmented_poisson_score_cpp(), get_hurdle_negbin_count_score_cpp(),
// fast_zinb_cpp()'s score, get_cpoisson_combined_score_cpp()) evaluated at the null parameters with beta_T = 0 on
// the design that carries the observed w (the package's tests check this).
//
// Models (`model`):
//   "poisson"        log mu = X b:                     count_i = y - mu
//   "negbin"         NB2, Var = mu + mu^2 / theta:     count_i = (y - mu) theta / (theta + mu)
//   "hurdle_poisson" P(Y = 0) = expit(Xz g); Y | Y > 0 zero-truncated Poisson(lambda):
//                    count_i = 1{y > 0} (y - lambda / (1 - e^-lambda)),  zero_i = 1{y = 0} - P(Y = 0)
//   "hurdle_negbin"  as hurdle_poisson with a zero-truncated NB2 count part (f0 = (theta / (theta + mu))^theta):
//                    count_i = 1{y > 0} [(y - mu) theta / (theta + mu) - f0 / (1 - f0) theta mu / (theta + mu)]
//   "zip"            structural-zero probability p = expit(Xz g) mixed with Poisson(lambda):
//                    y = 0: count_i = -q lambda, zero_i = (1 - p)(1 - e^-lambda)(1 - q),  q = (1 - p) e^-lambda / P(0)
//                    y > 0: count_i = y - lambda, zero_i = -p
//   "zinb"           as zip with an NB2 count part: e^-lambda -> f0, lambda -> theta mu / (theta + mu) in the y = 0
//                    branch, y - lambda -> (y - mu) theta / (theta + mu) in the y > 0 branch.
// theta = NA / Inf (or > 1e12) gives the Poisson limit of the NB2 formulas. The zero-part eta-derivative is computed only
// when the zero part is given (X_zero with at least one column); otherwise it is 0.
//
// Multi-part models score the class's reported estimand (plan rule 4). The conditional estimand is the count part's
// beta_T: r_i = count_i. The marginal estimands of the hurdle Poisson and ZIP classes (g-computation mean difference
// or log ratio of E[Y] at w = 1 vs 0) move with both parts' treatment coefficients; their gradient at the null fit in
// (beta_T count, gamma_T zero) is a = (mean_i m_i' (count), mean_i m_i' (zero)) with m_i = (1 - p_i) g(lambda_i)
// (g(lambda) = lambda / (1 - e^-lambda) for the hurdle, lambda for ZIP), i.e. a_count = mean_i (1 - p_i) lambda_i
// g'(lambda_i), a_zero = -mean_i p_i (1 - p_i) g(lambda_i). The log ratio's gradient is the mean difference's divided
// by mean_i m_i > 0, so both give the same test. DECISION-v1.1.0-TODO-300n (b): the statistic weights each part's score
// by its inverse treatment information, r_i = (a_count / I_count) count_i + (a_zero / I_zero) zero_i, so that it orders
// the redraws like the refit marginal estimate (to first order a' I^-1 S). The informations are w-free: I_part =
// sum over ALL units of the per-unit expected (Fisher) information of that part's eta at the null fit, which is
// proportional to the expected information of the treatment coordinate under any design with a fixed treated
// fraction (the realized-w information sum_i w_i I_i would make the direction depend on w, plan rule 3). Per unit:
//   hurdle_poisson  I_count,i = (1 - p_i) lambda_i g'(lambda_i) (the truncated Poisson's Var(Y | Y > 0) times
//                   P(Y > 0)), I_zero,i = p_i (1 - p_i); the likelihood factorizes, so there is no cross information
//                   (and a_count / I_count = 1 / n).
//   zip             with f0 = e^-lambda, P0 = p + (1 - p) f0, q = (1 - p) f0 / P0 and the y = 0 eta-derivatives
//                   s_c = -q lambda, s_z = (1 - p)(1 - f0)(1 - q):
//                   I_count,i = P0 s_c^2 + (1 - p)(lambda - lambda^2 f0),  I_zero,i = P0 s_z^2 + (1 - p)(1 - f0) p^2,
//                   I_cross,i = P0 s_c s_z - p (1 - p) lambda f0.
// ZIP's cross information is not used: the weights are the diagonal ones of the ruling (the decision's evidence used
// them; the cross-part choice and its agreement numbers are recorded in the plan's TODO-5 note). It is returned
// (`information` = (I_count, I_zero, I_cross)) with the raw gradient (`gradient`). A part whose information is at
// rounding level (a zero part held at the non-inflated boundary: p ~ 1e-18) gets weight 0; its score is ~0 too.

namespace edi_rand_score_count {

inline double expit(double x) {
    if (x >= 0.0) return 1.0 / (1.0 + std::exp(-x));
    const double e = std::exp(x);
    return e / (1.0 + e);
}

inline bool theta_is_poisson_limit(double theta) {
    return !std::isfinite(theta) || theta > 1e12;
}

// log f0 = log P_NB(Y = 0) = -theta log1p(mu / theta) (-mu in the Poisson limit).
inline double nb_log_f0(double mu, double theta) {
    if (theta_is_poisson_limit(theta)) return -mu;
    return -theta * std::log1p(mu / theta);
}

// theta mu / (theta + mu) (mu in the Poisson limit): -d log f0 / d eta and the NB2 working factor times mu.
inline double nb_shrunk_mu(double mu, double theta) {
    if (theta_is_poisson_limit(theta)) return mu;
    return theta * mu / (theta + mu);
}

// (y - mu) theta / (theta + mu): d log f_NB(y) / d eta for log mu = eta.
inline double nb_eta_score(double y, double mu, double theta) {
    if (theta_is_poisson_limit(theta)) return y - mu;
    return (y - mu) * theta / (theta + mu);
}

// f0 / (1 - f0) from log f0 (< 0), stable for f0 near 0 and near 1.
inline double odds_from_log_prob(double log_f0) {
    const double one_minus = -std::expm1(log_f0);
    if (!(one_minus > 0.0)) return std::numeric_limits<double>::infinity();
    return std::exp(log_f0) / one_minus;
}

enum class Model { poisson, negbin, hurdle_poisson, hurdle_negbin, zip, zinb };

inline Model parse_model(const std::string& m) {
    if (m == "poisson") return Model::poisson;
    if (m == "negbin") return Model::negbin;
    if (m == "hurdle_poisson") return Model::hurdle_poisson;
    if (m == "hurdle_negbin") return Model::hurdle_negbin;
    if (m == "zip") return Model::zip;
    if (m == "zinb") return Model::zinb;
    throw std::invalid_argument("count_null_unit_scores: unknown model '" + m + "'");
}

inline bool model_has_theta(Model m) { return m == Model::negbin || m == Model::hurdle_negbin || m == Model::zinb; }
inline bool model_is_two_part(Model m) { return m == Model::hurdle_poisson || m == Model::hurdle_negbin || m == Model::zip || m == Model::zinb; }

} // namespace edi_rand_score_count

// Per-unit eta-derivatives of the null fit's log-likelihood (see the table above) and the treatment score's per-unit
// contributions r for `direction` "conditional" (r = count part) or "marginal" (hurdle_poisson / zip only: the
// information-weighted gradient of the marginal mean contrast at the null fit, as above). X_count / X_zero are the
// null designs (no treatment column), beta_count / beta_zero the null fit's coefficients on them, theta the NB2 size (ignored by the
// Poisson models). Returns unit_scores (r), count, zero, direction (the weights of count and zero in r: (1, 0) for
// the conditional direction, (a_count / I_count, a_zero / I_zero) for the marginal one), gradient (a_count, a_zero;
// (1, 0) conditional), information ((I_count, I_zero, I_cross) summed over all units; NA conditional) and eta_count.
edi::ResultMap count_null_unit_scores_internal(const std::string& model_name,
                                               const Eigen::Ref<const Eigen::VectorXd>& y,
                                               const Eigen::Ref<const Eigen::MatrixXd>& X_count,
                                               const Eigen::Ref<const Eigen::VectorXd>& beta_count,
                                               const Eigen::Ref<const Eigen::MatrixXd>& X_zero,
                                               const Eigen::Ref<const Eigen::VectorXd>& beta_zero,
                                               double theta,
                                               const std::string& direction) {
    using namespace edi_rand_score_count;
    const Model model = parse_model(model_name);
    const int n = static_cast<int>(y.size());
    if (n == 0) throw std::invalid_argument("count_null_unit_scores: no observations");
    if (X_count.rows() != n || X_count.cols() != beta_count.size())
        throw std::invalid_argument("count_null_unit_scores: X_count must have length(y) rows and length(beta_count) columns");
    const bool has_zero = X_zero.cols() > 0;
    if (has_zero && (X_zero.rows() != n || X_zero.cols() != beta_zero.size()))
        throw std::invalid_argument("count_null_unit_scores: X_zero must have length(y) rows and length(beta_zero) columns");
    if (!has_zero && beta_zero.size() != 0)
        throw std::invalid_argument("count_null_unit_scores: beta_zero given without X_zero");
    if ((model == Model::zip || model == Model::zinb) && !has_zero)
        throw std::invalid_argument("count_null_unit_scores: the zero-inflated models need the zero part (X_zero, beta_zero)");
    if (!y.allFinite() || !X_count.allFinite() || !beta_count.allFinite() ||
            (has_zero && (!X_zero.allFinite() || !beta_zero.allFinite())))
        throw std::invalid_argument("count_null_unit_scores: y, the designs and the coefficients must be finite");
    for (int i = 0; i < n; ++i)
        if (y[i] < 0.0 || y[i] != std::floor(y[i]))
            throw std::invalid_argument("count_null_unit_scores: y must hold nonnegative integers");
    if (model_has_theta(model) && std::isfinite(theta) && !(theta > 0.0))
        throw std::invalid_argument("count_null_unit_scores: theta must be positive (NA or Inf for the Poisson limit)");
    const bool marginal = direction == "marginal";
    if (!marginal && direction != "conditional")
        throw std::invalid_argument("count_null_unit_scores: direction must be \"conditional\" or \"marginal\"");
    if (marginal && model != Model::hurdle_poisson && model != Model::zip)
        throw std::invalid_argument("count_null_unit_scores: the marginal direction is defined for hurdle_poisson and zip only");

    const Eigen::VectorXd eta_c = X_count * beta_count;
    const Eigen::VectorXd eta_z = has_zero ? Eigen::VectorXd(X_zero * beta_zero) : Eigen::VectorXd::Zero(n);
    const double th = model_has_theta(model) ? theta : std::numeric_limits<double>::infinity();
    Eigen::VectorXd count = Eigen::VectorXd::Zero(n);
    Eigen::VectorXd zero = Eigen::VectorXd::Zero(n);
    double a_count = 0.0, a_zero = 0.0;
    double info_count = 0.0, info_zero = 0.0, info_cross = 0.0;
    for (int i = 0; i < n; ++i) {
        const double mu = std::exp(std::min(eta_c[i], 700.0));
        const double yi = y[i];
        switch (model) {
        case Model::poisson:
            count[i] = yi - mu;
            break;
        case Model::negbin:
            count[i] = nb_eta_score(yi, mu, th);
            break;
        case Model::hurdle_poisson:
        case Model::hurdle_negbin: {
            if (yi > 0.0) {
                // d/d eta of log f(y) - log(1 - f0): the truncation adds -f0 / (1 - f0) * (-d log f0 / d eta).
                const double lf0 = nb_log_f0(mu, th);
                count[i] = nb_eta_score(yi, mu, th) - odds_from_log_prob(lf0) * nb_shrunk_mu(mu, th);
            }
            if (has_zero) zero[i] = (yi == 0.0 ? 1.0 : 0.0) - expit(eta_z[i]);
            break;
        }
        case Model::zip:
        case Model::zinb: {
            const double p = expit(eta_z[i]);
            if (yi == 0.0) {
                // q = (1 - p) f0 / P(0) = expit(log f0 - eta_z); p / P(0) = 1 - q.
                const double lf0 = nb_log_f0(mu, th);
                const double q = expit(lf0 - eta_z[i]);
                count[i] = -q * nb_shrunk_mu(mu, th);
                zero[i] = (1.0 - p) * (-std::expm1(lf0)) * (1.0 - q);
            } else {
                count[i] = nb_eta_score(yi, mu, th);
                zero[i] = -p;
            }
            break;
        }
        }
        if (marginal) {
            const double p = expit(eta_z[i]);
            double g, lam_gprime;
            if (model == Model::hurdle_poisson) {
                const double denom = -std::expm1(-mu);
                g = denom > 0.0 ? mu / denom : 1.0;          // lambda / (1 - e^-lambda) -> 1 as lambda -> 0
                lam_gprime = g * (1.0 - g + mu);             // lambda g'(lambda)
                info_count += (1.0 - p) * lam_gprime;
                info_zero += p * (1.0 - p);
            } else {
                g = mu;
                lam_gprime = mu;
                const double f0 = std::exp(-mu);
                const double q = expit(-mu - eta_z[i]);      // (1 - p) f0 / P0
                const double P0 = p + (1.0 - p) * f0;
                const double s_c = -q * mu;
                const double s_z = (1.0 - p) * (-std::expm1(-mu)) * (1.0 - q);
                info_count += P0 * s_c * s_c + (1.0 - p) * (mu - mu * mu * f0);
                info_zero += P0 * s_z * s_z + (1.0 - p) * (-std::expm1(-mu)) * p * p;
                info_cross += P0 * s_c * s_z - p * (1.0 - p) * mu * f0;
            }
            a_count += (1.0 - p) * lam_gprime;
            a_zero -= p * (1.0 - p) * g;
        }
    }
    Eigen::VectorXd r;
    Eigen::VectorXd dir(2), grad(2), info(3);
    if (marginal) {
        a_count /= n;
        a_zero /= n;
        grad << a_count, a_zero;
        info << info_count, info_zero, info_cross;
        // DECISION-v1.1.0-TODO-300n (b): inverse-information weights; a part at rounding-level information gets 0.
        const double tiny = 1e-12 * n;
        const double w_count = info_count > tiny ? a_count / info_count : 0.0;
        const double w_zero = info_zero > tiny ? a_zero / info_zero : 0.0;
        if (w_count == 0.0 && w_zero == 0.0)
            throw std::runtime_error("count_null_unit_scores: no treatment information at the null fit");
        r = w_count * count + w_zero * zero;
        dir << w_count, w_zero;
    } else {
        r = count;
        dir << 1.0, 0.0;
        grad << 1.0, 0.0;
        info.setConstant(std::numeric_limits<double>::quiet_NaN());
    }
    if (!r.allFinite()) throw std::runtime_error("count_null_unit_scores: non-finite scores at the null fit");
    return edi::ResultMap()
        .set("unit_scores", r)
        .set("count", count)
        .set("zero", zero)
        .set("direction", dir)
        .set("gradient", grad)
        .set("information", info)
        .set("eta_count", eta_c)
        .set("two_part", model_is_two_part(model));
}

// The KK conditional-Poisson one-likelihood class (InferenceCountKKCondPoissonOneLik) on its null stacked design
// (kk_stacked_null_design_cpp(): pair rows [0 | x_a - x_b] in a fixed orientation, a the pair's lower-indexed unit;
// reservoir rows [1 | x_i]; the intercept column only when there is a reservoir). The pair part is the binomial of
// y_a given the pair total n_k = y_a + y_b with logit (x_a - x_b)' beta at beta_T = 0, which is the same for either
// orientation, so the null fit does not depend on w. A pair's score of beta_T is y_T - n_k p_T; written per unit,
// unit a gets y_a - n_k expit(eta_k) and unit b the negative, so w_a r_a + w_b r_b = y_T - n_k p_T for either
// treated unit. A reservoir unit gets its Poisson residual y_i - exp(eta_i). unit_a / unit_b 0-based, unit_b = -1 on
// reservoir rows. Returns unit_scores and row_scores.
edi::ResultMap kk_cpoisson_null_unit_scores_internal(const Eigen::Ref<const Eigen::MatrixXd>& X_stack,
                                                     const Eigen::Ref<const Eigen::VectorXd>& y,
                                                     const std::vector<int>& unit_a,
                                                     const std::vector<int>& unit_b,
                                                     const Eigen::Ref<const Eigen::VectorXd>& beta) {
    using edi_rand_score_count::expit;
    const int rows = static_cast<int>(X_stack.rows());
    const int n = static_cast<int>(y.size());
    if (static_cast<int>(unit_a.size()) != rows || static_cast<int>(unit_b.size()) != rows)
        throw std::invalid_argument("kk_cpoisson_null_unit_scores: unit_a and unit_b must have one entry per row of X_stack");
    if (X_stack.cols() != beta.size())
        throw std::invalid_argument("kk_cpoisson_null_unit_scores: beta must have one entry per column of X_stack");
    if (!X_stack.allFinite() || !y.allFinite() || !beta.allFinite())
        throw std::invalid_argument("kk_cpoisson_null_unit_scores: X_stack, y and beta must be finite");
    const Eigen::VectorXd eta = X_stack * beta;
    Eigen::VectorXd row_scores(rows);
    Eigen::VectorXd r = Eigen::VectorXd::Zero(n);
    for (int k = 0; k < rows; ++k) {
        const int a = unit_a[k], b = unit_b[k];
        if (a < 0 || a >= n || b >= n) throw std::invalid_argument("kk_cpoisson_null_unit_scores: unit index out of range");
        if (b >= 0) {
            const double nk = y[a] + y[b];
            row_scores[k] = y[a] - nk * expit(eta[k]);
            r[a] += row_scores[k];
            r[b] -= row_scores[k];
        } else {
            row_scores[k] = y[a] - std::exp(std::min(eta[k], 700.0));
            r[a] += row_scores[k];
        }
    }
    return edi::ResultMap().set("unit_scores", r).set("row_scores", row_scores);
}

#ifndef EDI_CORE_ONLY
// v1.1.0-TODO-300: thin wrapper of count_null_unit_scores_internal(). X_zero = NULL (or zero columns) leaves the zero
// part out; theta = NA (the default) or Inf is the Poisson limit.
// [[Rcpp::export]]
List count_null_unit_scores_cpp(std::string model, const Rcpp::NumericVector& y, const Rcpp::NumericMatrix& X_count,
                                const Rcpp::NumericVector& beta_count,
                                Rcpp::Nullable<Rcpp::NumericMatrix> X_zero = R_NilValue,
                                Rcpp::Nullable<Rcpp::NumericVector> beta_zero = R_NilValue,
                                double theta = NA_REAL, std::string direction = "conditional") {
    Eigen::Map<const Eigen::VectorXd> map_y(y.begin(), y.size());
    Eigen::Map<const Eigen::MatrixXd> map_Xc(X_count.begin(), X_count.rows(), X_count.cols());
    Eigen::Map<const Eigen::VectorXd> map_bc(beta_count.begin(), beta_count.size());
    Eigen::MatrixXd Xz(y.size(), 0);
    Eigen::VectorXd bz(0);
    if (X_zero.isNotNull()) {
        Rcpp::NumericMatrix m(X_zero.get());
        Xz = Eigen::Map<const Eigen::MatrixXd>(m.begin(), m.rows(), m.cols());
    }
    if (beta_zero.isNotNull()) {
        Rcpp::NumericVector v(beta_zero.get());
        bz = Eigen::Map<const Eigen::VectorXd>(v.begin(), v.size());
    }
    edi::ResultMap res;
    try {
        res = count_null_unit_scores_internal(model, map_y, map_Xc, map_bc, Xz, bz, theta, direction);
    } catch (const std::exception& e) {
        Rcpp::stop(e.what());
    }
    return edi::to_rcpp_list(res);
}

// v1.1.0-TODO-300: thin wrapper of kk_cpoisson_null_unit_scores_internal(); unit_a / unit_b 1-based as
// kk_stacked_null_design_cpp() returns them (unit_b = 0 on reservoir rows).
// [[Rcpp::export]]
List kk_cpoisson_null_unit_scores_cpp(const Rcpp::NumericMatrix& X_stack, const Rcpp::NumericVector& y,
                                      const Rcpp::IntegerVector& unit_a, const Rcpp::IntegerVector& unit_b,
                                      const Rcpp::NumericVector& beta) {
    Eigen::Map<const Eigen::MatrixXd> map_X(X_stack.begin(), X_stack.rows(), X_stack.cols());
    Eigen::Map<const Eigen::VectorXd> map_y(y.begin(), y.size());
    Eigen::Map<const Eigen::VectorXd> map_b(beta.begin(), beta.size());
    std::vector<int> ua(unit_a.size()), ub(unit_b.size());
    for (R_xlen_t k = 0; k < unit_a.size(); ++k) ua[k] = unit_a[k] - 1;
    for (R_xlen_t k = 0; k < unit_b.size(); ++k) ub[k] = unit_b[k] - 1;
    edi::ResultMap res;
    try {
        res = kk_cpoisson_null_unit_scores_internal(map_X, map_y, ua, ub, map_b);
    } catch (const std::exception& e) {
        Rcpp::stop(e.what());
    }
    return edi::to_rcpp_list(res);
}
#endif // EDI_CORE_ONLY
