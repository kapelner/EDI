#ifdef EDI_CORE_ONLY
#include "_helper_functions_core.h"
#include "result_map.h"
#else
#include "_helper_functions.h"
#include "result_map_rcpp.h"
#include <RcppEigen.h>
#include <Rmath.h>
#endif
#include <stdexcept>
#include "likelihood_sandwich_parts.h"

#ifndef EDI_CORE_ONLY
using namespace Rcpp;
#endif

namespace {

// Helper for log1pexp(x) = log(1 + exp(x))
double log1pexp(double x) {
    if (x > 0) return x + std::log1p(std::exp(-x));
    return std::log1p(std::exp(x));
}

class ZeroAugmentedPoisson {
private:
    const Eigen::Ref<const Eigen::VectorXd> m_y;
    const Eigen::Ref<const Eigen::MatrixXd> m_X;
    const Eigen::Ref<const Eigen::MatrixXd> m_Xzi;
    const int m_n;
    const int m_p_cond;
    const int m_p_zi;
    const bool m_is_hurdle;
    // v1.1.0-TODO-321: optional case weights (nullptr = unit weights). Each row's
    // log-likelihood, score and Hessian contribution is multiplied by its weight
    // (glmmTMB's `weights =` convention); zero-weight rows are skipped.
    const Eigen::VectorXd* m_wt;
    // DECISION-v1.1.0-TODO-325e: optional per-row offset added to the zero-part linear
    // predictor (nullptr = none). The ridge-limit fit below gives the rows of a separated
    // face an offset of +-kZapRidgeFaceOffset; the +-700 clamp then holds their zero
    // probability at exactly 1 / 0 in double precision.
    const Eigen::VectorXd* m_off_zi;
    // Preallocated scratch vectors — avoid heap allocation on every operator() call.
    // operator() is non-const so no mutable needed; optimizer holds functor by non-const ref.
    Eigen::VectorXd m_eta_cond, m_eta_zi, m_w_cond, m_w_zi;

public:
    ZeroAugmentedPoisson(const Eigen::Ref<const Eigen::VectorXd>& y,
                         const Eigen::Ref<const Eigen::MatrixXd>& X,
                         const Eigen::Ref<const Eigen::MatrixXd>& Xzi,
                         bool is_hurdle,
                         const Eigen::VectorXd* weights = nullptr,
                         const Eigen::VectorXd* zero_offset = nullptr) :
        m_y(y), m_X(X), m_Xzi(Xzi), m_n(X.rows()),
        m_p_cond(X.cols()), m_p_zi(Xzi.cols()), m_is_hurdle(is_hurdle),
        m_wt((weights != nullptr && weights->size() == X.rows()) ? weights : nullptr),
        m_off_zi((zero_offset != nullptr && zero_offset->size() == X.rows()) ? zero_offset : nullptr),
        m_eta_cond(m_n), m_eta_zi(m_n), m_w_cond(m_n), m_w_zi(m_n) {}

    double operator()(const Eigen::VectorXd& params, Eigen::VectorXd& grad) {
        m_eta_cond.noalias() = m_X   * params.head(m_p_cond);
        m_eta_zi.noalias()   = m_Xzi * params.tail(m_p_zi);
        if (m_off_zi != nullptr) m_eta_zi += *m_off_zi;

        double neg_ll = 0.0;
        m_w_cond.setZero();
        m_w_zi.setZero();

        for (int i = 0; i < m_n; ++i) {
            const double wi = (m_wt != nullptr) ? (*m_wt)[i] : 1.0;
            if (wi == 0.0) continue;
            const double neg_ll_before = neg_ll;
            const double eta_c = std::min(m_eta_cond[i], 700.0);
            const double eta_z = std::max(std::min(m_eta_zi[i], 700.0), -700.0);
            const double lam   = std::exp(eta_c);
            // Compute exp(-eta_z) once; reuse for sigmoid AND log1pexp to save one exp() per obs.
            const double en    = std::exp(-eta_z);
            const double p     = 1.0 / (1.0 + en);
            // log1pexp(eta_z) via the stable identity that reuses en:
            //   eta_z > 0: eta_z + log1p(exp(-eta_z))  [exp(-eta_z) < 1]
            //   eta_z <= 0: log1p(1/exp(-eta_z))        [1/exp(-eta_z) < 1]
            const double lse   = (eta_z > 0.0)
                ? eta_z + std::log1p(en)
                : std::log1p(1.0 / en);

            if (m_is_hurdle) {
                if (m_y[i] == 0) {
                    neg_ll -= std::log(std::max(p, 1e-15));
                    m_w_zi[i] = -(1.0 - p);
                } else {
                    const double eml = std::exp(-lam);
                    const double log1m_eml = (lam > 0.6931471805599453)
                        ? std::log1p(-eml)
                        : std::log(-std::expm1(-lam));
                    neg_ll -= (-lse + m_y[i] * eta_c - lam - log1m_eml);
                    m_w_zi[i]   = p;
                    m_w_cond[i] = -(m_y[i] - lam / (1.0 - eml));
                }
            } else {
                if (m_y[i] == 0) {
                    const double eml       = std::exp(-lam);
                    const double prob_zero = p + (1.0 - p) * eml;
                    neg_ll -= std::log(std::max(prob_zero, 1e-15));
                    const double inv_pz = 1.0 / prob_zero;
                    m_w_zi[i]   = -(p * (1.0 - p) * (1.0 - eml)) * inv_pz;
                    m_w_cond[i] =  (1.0 - p) * lam * eml * inv_pz;
                } else {
                    neg_ll -= (-lse + m_y[i] * eta_c - lam);
                    m_w_zi[i]   = p;
                    m_w_cond[i] = -(m_y[i] - lam);
                }
            }
            if (wi != 1.0) {
                neg_ll = neg_ll_before + wi * (neg_ll - neg_ll_before);
                m_w_zi[i]   *= wi;
                m_w_cond[i] *= wi;
            }
        }

        grad.resize(m_p_cond + m_p_zi);
        grad.head(m_p_cond).noalias() = m_X.transpose()   * m_w_cond;
        grad.tail(m_p_zi).noalias()   = m_Xzi.transpose() * m_w_zi;

        return neg_ll;
    }

    Eigen::MatrixXd hessian(const Eigen::VectorXd& params) {
        int total_p = m_p_cond + m_p_zi;
        Eigen::MatrixXd H = Eigen::MatrixXd::Zero(total_p, total_p);
        m_eta_cond.noalias() = m_X   * params.head(m_p_cond);
        m_eta_zi.noalias()   = m_Xzi * params.tail(m_p_zi);
        if (m_off_zi != nullptr) m_eta_zi += *m_off_zi;
        const double* eta_cond = m_eta_cond.data();
        const double* eta_zi = m_eta_zi.data();

        double* H_data = H.data();
        for (int i = 0; i < m_n; ++i) {
            const double wi = (m_wt != nullptr) ? (*m_wt)[i] : 1.0;
            if (wi == 0.0) continue;
            double eta_c = std::min(eta_cond[i], 700.0);
            double lambda = std::exp(eta_c);
            double eta_z = std::max(std::min(eta_zi[i], 700.0), -700.0);
            double pi = 1.0 / (1.0 + std::exp(-eta_z));
            double pi_prime = pi * (1.0 - pi);
            const double* xci = m_X.data() + i;    // xci[j * m_n] == X(i,j)
            const double* xzi = m_Xzi.data() + i;  // xzi[j * m_n] == Xzi(i,j)

            const auto add_diagonal_blocks = [&](double h_cc, double h_zz) {
                h_cc *= wi;
                h_zz *= wi;
                // cond-cond block (upper triangle)
                for (int c = 0; c < m_p_cond; ++c) {
                    const double s = h_cc * xci[c * m_n];
                    for (int r = 0; r <= c; ++r)
                        H_data[r + c * total_p] += s * xci[r * m_n];
                }
                // zi-zi block (upper triangle)
                for (int c = 0; c < m_p_zi; ++c) {
                    const double s = h_zz * xzi[c * m_n];
                    for (int r = 0; r <= c; ++r)
                        H_data[(m_p_cond + r) + (m_p_cond + c) * total_p] += s * xzi[r * m_n];
                }
            };

            if (m_is_hurdle) {
                // zi-zi block (upper triangle): rows/cols m_p_cond..total_p-1
                for (int c = 0; c < m_p_zi; ++c) {
                    const double s = wi * pi_prime * xzi[c * m_n];
                    for (int r = 0; r <= c; ++r)
                        H_data[(m_p_cond + r) + (m_p_cond + c) * total_p] += s * xzi[r * m_n];
                }
                if (m_y[i] > 0) {
                    double exp_ml = std::exp(-lambda);
                    double denom = std::max(1.0 - exp_ml, 1e-15);
                    double h_cond = wi * lambda * (denom - lambda * exp_ml) / (denom * denom);
                    // cond-cond block (upper triangle): rows/cols 0..m_p_cond-1
                    for (int c = 0; c < m_p_cond; ++c) {
                        const double s = h_cond * xci[c * m_n];
                        for (int r = 0; r <= c; ++r)
                            H_data[r + c * total_p] += s * xci[r * m_n];
                    }
                }
            } else {
                if (m_y[i] == 0) {
                    double r = std::exp(-lambda);
                    double q = std::max(pi + (1.0 - pi) * r, 1e-15);
                    double pi_second = pi_prime * (1.0 - 2.0 * pi);
                    double q_z = pi_prime * (1.0 - r);
                    double q_zz = pi_second * (1.0 - r);
                    double q_c = -(1.0 - pi) * lambda * r;
                    double q_cc = (1.0 - pi) * r * (lambda * lambda - lambda);
                    double q_zc = pi_prime * lambda * r;

                    double h_cc = q_c * q_c / (q * q) - q_cc / q;
                    double h_zz = q_z * q_z / (q * q) - q_zz / q;
                    double h_cz = q_c * q_z / (q * q) - q_zc / q;

                    add_diagonal_blocks(h_cc, h_zz);
                    // cond-zi cross block (full, not symmetric)
                    for (int c = 0; c < m_p_zi; ++c)
                        for (int r = 0; r < m_p_cond; ++r)
                            H_data[r + (m_p_cond + c) * total_p] += wi * h_cz * xci[r * m_n] * xzi[c * m_n];
                } else {
                    add_diagonal_blocks(lambda, pi_prime);
                }
            }
        }
        // Reflect upper triangle to lower (handles cond-cond, zi-zi, and cond-zi/zi-cond blocks)
        for (int c = 0; c < total_p; ++c)
            for (int r = 0; r < c; ++r)
                H_data[c + r * total_p] = H_data[r + c * total_p];
        return H;
    }

    Eigen::MatrixXd expected_hessian(const Eigen::VectorXd& params) {
        int total_p = m_p_cond + m_p_zi;
        Eigen::MatrixXd H = Eigen::MatrixXd::Zero(total_p, total_p);
        m_eta_cond.noalias() = m_X   * params.head(m_p_cond);
        m_eta_zi.noalias()   = m_Xzi * params.tail(m_p_zi);
        if (m_off_zi != nullptr) m_eta_zi += *m_off_zi;
        const double* eta_cond = m_eta_cond.data();
        const double* eta_zi = m_eta_zi.data();

        double* H_data = H.data();
        for (int i = 0; i < m_n; ++i) {
            const double wi = (m_wt != nullptr) ? (*m_wt)[i] : 1.0;
            if (wi == 0.0) continue;
            double eta_c = std::min(eta_cond[i], 700.0);
            double lambda = std::exp(eta_c);
            double eta_z = std::max(std::min(eta_zi[i], 700.0), -700.0);
            double pi = 1.0 / (1.0 + std::exp(-eta_z));
            double pi_prime = pi * (1.0 - pi);
            const double* xci = m_X.data() + i;
            const double* xzi = m_Xzi.data() + i;

            if (m_is_hurdle) {
                for (int c = 0; c < m_p_zi; ++c) {
                    const double s = wi * pi_prime * xzi[c * m_n];
                    for (int r = 0; r <= c; ++r)
                        H_data[(m_p_cond + r) + (m_p_cond + c) * total_p] += s * xzi[r * m_n];
                }

                double exp_ml = std::exp(-lambda);
                double denom = std::max(1.0 - exp_ml, 1e-15);
                double h_cond = lambda * (denom - lambda * exp_ml) / (denom * denom);
                double p_positive = 1.0 - pi;
                for (int c = 0; c < m_p_cond; ++c) {
                    const double s = wi * p_positive * h_cond * xci[c * m_n];
                    for (int r = 0; r <= c; ++r)
                        H_data[r + c * total_p] += s * xci[r * m_n];
                }
            } else {
                double r0 = std::exp(-lambda);
                double q0 = std::max(pi + (1.0 - pi) * r0, 1e-15);
                double p_positive = (1.0 - pi) * (1.0 - r0);
                double pi_second = pi_prime * (1.0 - 2.0 * pi);
                double q_z = pi_prime * (1.0 - r0);
                double q_zz = pi_second * (1.0 - r0);
                double q_c = -(1.0 - pi) * lambda * r0;
                double q_cc = (1.0 - pi) * r0 * (lambda * lambda - lambda);
                double q_zc = pi_prime * lambda * r0;

                double h0_cc = q_c * q_c / (q0 * q0) - q_cc / q0;
                double h0_zz = q_z * q_z / (q0 * q0) - q_zz / q0;
                double h0_cz = q_c * q_z / (q0 * q0) - q_zc / q0;

                double h_cc = wi * (q0 * h0_cc + p_positive * lambda);
                double h_zz = wi * (q0 * h0_zz + p_positive * pi_prime);
                double h_cz = wi * (q0 * h0_cz);

                for (int c = 0; c < m_p_cond; ++c) {
                    const double s = h_cc * xci[c * m_n];
                    for (int rr = 0; rr <= c; ++rr)
                        H_data[rr + c * total_p] += s * xci[rr * m_n];
                }
                for (int c = 0; c < m_p_zi; ++c) {
                    const double s = h_zz * xzi[c * m_n];
                    for (int rr = 0; rr <= c; ++rr)
                        H_data[(m_p_cond + rr) + (m_p_cond + c) * total_p] += s * xzi[rr * m_n];
                }
                for (int c = 0; c < m_p_zi; ++c)
                    for (int rr = 0; rr < m_p_cond; ++rr)
                        H_data[rr + (m_p_cond + c) * total_p] += h_cz * xci[rr * m_n] * xzi[c * m_n];
            }
        }
        for (int c = 0; c < total_p; ++c)
            for (int r = 0; r < c; ++r)
                H_data[c + r * total_p] = H_data[r + c * total_p];
        return H;
    }
};

} // namespace

// ---------------------------------------------------------------------------
// DECISION-v1.1.0-TODO-325e (owner, 2026-12-16): certify a ZIP / hurdle-Poisson fit whose
// zero part is separated, so the count-part (treatment) estimate is reported.
//
// When the zero part is separated (e.g. one arm has no zeros) its likelihood has no finite
// maximum: zero-part coefficients run off along a ridge, the information is singular there,
// and the shared optimizer's scale-free rule (DECISION-v1.1.0-TODO-325) gives no verdict, so
// the fit ended converged = FALSE and the estimate was NA. As for ZINB
// (DECISION-v1.1.0-TODO-326b, fast_zinb_ridge_limit_cpp()), the fit is completed in the
// ridge limit. Let gamma_r be the zero-part coefficients where the optimizer stopped and
// eta_i = Xzi_i gamma_r. The rows with positive weight split into
//   S+ = {eta_i >= 10, y_i = 0}                 pi_i -> 1 (structural / hurdle zeros),
//   S- = {eta_i <= -10} (hurdle: and y_i > 0)   pi_i -> 0,
//   F  = the rest                               pi_i = expit(eta_i) stays interior.
// Q (q x r) is an orthonormal basis of the row space of Xzi_F and d = (I - Q Q') gamma_r,
// so Xzi_F d = 0. When sign(Xzi_i d) is +1 on S+ and -1 on S- (the face certificate), the
// ray gamma = Q alpha + t d, t -> infinity, drives exactly S+ to pi = 1 and S- to pi = 0
// and leaves eta_F = Xzi_F Q alpha unchanged; along it the log-likelihood converges to that
// of a reduced model in which the count part and alpha are ordinarily estimable (S+ rows
// contribute log 1 = 0, S- rows their Poisson / zero-truncated Poisson count density). That
// reduced model is fitted by the shared driver and must converge by its scale-free rule
// (gradient in SE units <= convergence_tol on its free block, positive definite
// information): the separated directions are exactly the zero-part directions in the null
// space of Xzi_F, which affect only the separated rows, so no direction with a nonzero
// gradient is dropped. If the reduced fit drives a free row past |eta| = 10 (a further
// separation inside F), that row joins the face and the reduced model is refit (at most 4
// passes). The certified fit must also be no worse than where the optimizer stopped.
// Nothing happens for a converged fit, a fit with a fixed zero-part coefficient, a fit with
// no |eta| >= 10, or a fit whose zero part is identified from F (d = 0, an interior
// optimum with extreme rows); a reduced model that is not positive definite at its optimum
// (truly indefinite) is not converged and certifies nothing.
//
// The returned zero-part coefficients are Q alpha + t d with t >= 1 the smallest value
// putting every separated row at |eta| >= kZapRidgeReportMargin (fitted zero probability
// within 1e-13 of 0 / 1), so the full likelihood at the returned point equals the limit to
// that accuracy. The count-part covariance is that of the reduced model (zap_ridge_count_
// covariance()); the zero-part standard errors are NA (DECISION-v1.1.0-TODO-326b: no
// pseudo-inverse).
constexpr double kZapRidgeEtaEdge = 10.0;
constexpr double kZapRidgeFaceOffset = 1000.0;
constexpr double kZapRidgeReportMargin = 30.0;
constexpr int kZapRidgeMaxPasses = 4;

struct ZapRidgeCertificate {
    bool certified = false;
    std::vector<int> face;   // +1 (pi = 1), -1 (pi = 0), 0 (free), per row
    Eigen::MatrixXd Q;       // p_zi x r orthonormal basis of the identified zero-part directions
    int n_structural_zero = 0;
    int n_no_inflation = 0;
};

namespace {

std::vector<int> zap_ridge_face_of(const Eigen::VectorXd& eta_z, const Eigen::Ref<const Eigen::VectorXd>& y,
                                   const Eigen::VectorXd* weights, bool is_hurdle) {
    std::vector<int> face(eta_z.size(), 0);
    for (int i = 0; i < eta_z.size(); ++i) {
        if (weights != nullptr && !((*weights)[i] > 0.0)) continue;
        if (eta_z[i] >= kZapRidgeEtaEdge && y[i] <= 0.0) face[i] = 1;
        // A hurdle zero driven to P(y = 0) -> 0 has likelihood -> 0, never a supremum.
        else if (eta_z[i] <= -kZapRidgeEtaEdge && (!is_hurdle || y[i] > 0.0)) face[i] = -1;
    }
    return face;
}

// Orthonormal basis (q x r) of the row space of Xzi over the free rows with positive weight
// (SVD, rank tolerance 1e-9 relative to the largest singular value, as for ZINB).
Eigen::MatrixXd zap_ridge_basis(const Eigen::Ref<const Eigen::MatrixXd>& Xzi, const std::vector<int>& face,
                                const Eigen::VectorXd* weights) {
    std::vector<int> rows;
    for (int i = 0; i < Xzi.rows(); ++i) {
        if (weights != nullptr && !((*weights)[i] > 0.0)) continue;
        if (face[i] == 0) rows.push_back(i);
    }
    const int q = static_cast<int>(Xzi.cols());
    if (rows.empty() || q == 0) return Eigen::MatrixXd(q, 0);
    Eigen::MatrixXd Xn(rows.size(), q);
    for (size_t a = 0; a < rows.size(); ++a) Xn.row(a) = Xzi.row(rows[a]);
    Eigen::JacobiSVD<Eigen::MatrixXd> svd(Xn, Eigen::ComputeFullV);
    const Eigen::VectorXd sv = svd.singularValues();
    int rank = 0;
    if (sv.size() > 0 && sv[0] > 0.0)
        for (int k = 0; k < sv.size(); ++k) rank += sv[k] > 1e-9 * sv[0];
    return svd.matrixV().leftCols(rank);
}

// The face certificate: Xzi_i d has the face's sign, with a margin, on every separated row.
bool zap_ridge_certified(const Eigen::Ref<const Eigen::MatrixXd>& Xzi, const std::vector<int>& face,
                         const Eigen::VectorXd& d, const Eigen::VectorXd* weights) {
    const double dn = d.norm();
    if (!(dn > 0.0) || !d.allFinite()) return false;
    for (int i = 0; i < Xzi.rows(); ++i) {
        if (face[i] == 0 || (weights != nullptr && !((*weights)[i] > 0.0))) continue;
        const double v = Xzi.row(i).dot(d);
        if (!(face[i] * v > 1e-8 * Xzi.row(i).norm() * dn)) return false;
    }
    return true;
}

Eigen::VectorXd zap_ridge_offset(const std::vector<int>& face) {
    Eigen::VectorXd off(face.size());
    for (size_t i = 0; i < face.size(); ++i) off[i] = face[i] * kZapRidgeFaceOffset;
    return off;
}

// The reduced model's fixed-parameter spec: the count-part coefficients fixed in the full
// model stay fixed (same positions; the zero part is never fixed here).
FixedParamSpec zap_ridge_reduced_spec(const FixedParamSpec& fixed_spec, int n_red) {
    if (!fixed_spec.has_fixed || fixed_spec.fixed_idx.size() == 0) return make_fixed_param_spec(n_red);
    Eigen::VectorXi idx1 = fixed_spec.fixed_idx.array() + 1;
    return make_fixed_param_spec(n_red, idx1, fixed_spec.fixed_values);
}

bool zap_certify_zero_part_ridge(const Eigen::Ref<const Eigen::MatrixXd>& X,
                                 const Eigen::Ref<const Eigen::VectorXd>& y,
                                 const Eigen::Ref<const Eigen::MatrixXd>& Xzi,
                                 bool is_hurdle, const Eigen::VectorXd* weights,
                                 const FixedParamSpec& fixed_spec, int maxit, double tol,
                                 double convergence_tol, LikelihoodFitResult& fit, ZapRidgeCertificate& cert) {
    const int pc = static_cast<int>(X.cols()), pz = static_cast<int>(Xzi.cols());
    const int n = static_cast<int>(X.rows());
    if (fit.converged || pz == 0 || fit.params.size() != pc + pz || !fit.params.allFinite() ||
        !std::isfinite(fit.value))
        return false;
    for (int i = 0; i < fixed_spec.fixed_idx.size(); ++i)
        if (fixed_spec.fixed_idx[i] >= pc) return false;
    const Eigen::VectorXd* wp = (weights != nullptr && weights->size() == n) ? weights : nullptr;

    Eigen::VectorXd gamma_r = fit.params.tail(pz);
    const Eigen::VectorXd eta0 = Xzi * gamma_r;
    double max_abs = 0.0;
    for (int i = 0; i < n; ++i) {
        if (wp != nullptr && !((*wp)[i] > 0.0)) continue;
        max_abs = std::max(max_abs, std::abs(eta0[i]));
    }
    if (max_abs < kZapRidgeEtaEdge) return false;

    std::vector<int> face = zap_ridge_face_of(eta0, y, wp, is_hurdle);
    Eigen::VectorXd beta = fit.params.head(pc);
    Eigen::VectorXd gamma_cur = gamma_r;
    Eigen::MatrixXd Q, Z;
    Eigen::VectorXd d, off, alpha;
    LikelihoodFitResult red;
    bool settled = false;
    for (int pass = 0; pass < kZapRidgeMaxPasses; ++pass) {
        bool any_face = false;
        for (int f : face) any_face = any_face || f != 0;
        if (!any_face) return false;
        Q = zap_ridge_basis(Xzi, face, wp);
        d = gamma_r - Q * (Q.transpose() * gamma_r);
        if (!zap_ridge_certified(Xzi, face, d, wp)) return false;
        const int r = static_cast<int>(Q.cols());
        Z = Xzi * Q;
        off = zap_ridge_offset(face);
        ZeroAugmentedPoisson lim(y, X, Z, is_hurdle, wp, &off);
        Eigen::VectorXd u(pc + r);
        u.head(pc) = beta;
        u.tail(r) = Q.transpose() * gamma_cur;
        const FixedParamSpec red_spec = zap_ridge_reduced_spec(fixed_spec, pc + r);
        red = optimize_fixed_likelihood(lim, u, red_spec, maxit, tol, "newton_raphson", "lbfgs", 0, nullptr,
                                        convergence_tol);
        if (red.params.size() != pc + r || !red.params.allFinite()) return false;
        beta = red.params.head(pc);
        alpha = red.params.tail(r);
        // A free row driven past the edge: a further separation inside F.
        const Eigen::VectorXd eta_f = Z * alpha;
        std::vector<int> grown = face;
        bool grew = false;
        for (int i = 0; i < n; ++i) {
            if (face[i] != 0 || (wp != nullptr && !((*wp)[i] > 0.0))) continue;
            if (eta_f[i] >= kZapRidgeEtaEdge && y[i] <= 0.0) { grown[i] = 1; grew = true; }
            else if (eta_f[i] <= -kZapRidgeEtaEdge && (!is_hurdle || y[i] > 0.0)) { grown[i] = -1; grew = true; }
        }
        if (!grew) { settled = true; break; }
        // The refined face's ray: far along the old separating direction d (orthogonal to the
        // smaller free row space as well), plus the reduced fit's own run-off inside the old F.
        face = grown;
        gamma_cur = Q * alpha;
        gamma_r = (1e6 * (1.0 + gamma_cur.norm()) / d.norm()) * d + gamma_cur;
    }
    if (!settled || !red.converged) return false;

    // The returned point: far enough along d that every separated row is at the limit.
    const Eigen::VectorXd base = Z * alpha;
    const Eigen::VectorXd slope = Xzi * d;
    double t = 1.0;
    for (int i = 0; i < n; ++i) {
        if (face[i] == 0 || (wp != nullptr && !((*wp)[i] > 0.0))) continue;
        t = std::max(t, (kZapRidgeReportMargin - face[i] * base[i]) / (face[i] * slope[i]));
    }
    Eigen::VectorXd params(pc + pz);
    params.head(pc) = beta;
    params.tail(pz) = Q * alpha + t * d;
    ZeroAugmentedPoisson full(y, X, Xzi, is_hurdle, wp);
    Eigen::VectorXd g(pc + pz);
    const double value = full(params, g);
    if (!params.allFinite() || !std::isfinite(value) ||
        value > fit.value + 1e-8 * (1.0 + std::abs(fit.value)))
        return false;

    fit.params = params;
    fit.value = value;
    fit.converged = true;
    fit.hit_iteration_cap = false;
    fit.niter += red.niter;
    fit.gradient_norm = red.gradient_norm;
    fit.newton_decrement = red.newton_decrement;
    fit.decrement_plateau = red.decrement_plateau;
    cert.certified = true;
    cert.face = face;
    cert.Q = Q;
    cert.n_structural_zero = 0;
    cert.n_no_inflation = 0;
    for (int f : face) { cert.n_structural_zero += f == 1; cert.n_no_inflation += f == -1; }
    return true;
}

} // namespace

// DECISION-v1.1.0-TODO-325e / 326b: covariance of the count part at a certified ridge fit,
// from the observed information of the reduced (ridge-limit) model over its free
// coordinates (free count coefficients, then alpha = Q' gamma), never a pseudo-inverse.
// vcov (total_p x total_p) is NaN outside the free count block; returns false (vcov all
// NaN) when that information is singular, i.e. the count part is not identified either.
bool zap_ridge_count_covariance(const Eigen::Ref<const Eigen::MatrixXd>& X,
                                const Eigen::Ref<const Eigen::VectorXd>& y,
                                const Eigen::Ref<const Eigen::MatrixXd>& Xzi,
                                bool is_hurdle, const Eigen::VectorXd* weights,
                                const FixedParamSpec& fixed_spec, const ZapRidgeCertificate& cert,
                                const Eigen::VectorXd& params, Eigen::MatrixXd& vcov) {
    const int pc = static_cast<int>(X.cols()), pz = static_cast<int>(Xzi.cols());
    const int r = static_cast<int>(cert.Q.cols());
    const double nan = std::numeric_limits<double>::quiet_NaN();
    vcov = Eigen::MatrixXd::Constant(pc + pz, pc + pz, nan);
    const Eigen::MatrixXd Z = Xzi * cert.Q;
    const Eigen::VectorXd off = zap_ridge_offset(cert.face);
    ZeroAugmentedPoisson lim(y, X, Z, is_hurdle, weights, &off);
    Eigen::VectorXd u(pc + r);
    u.head(pc) = params.head(pc);
    u.tail(r) = cert.Q.transpose() * params.tail(pz);
    const Eigen::MatrixXd H = lim.hessian(u);
    std::vector<int> count_free;
    for (int i = 0; i < fixed_spec.free_idx.size(); ++i)
        if (fixed_spec.free_idx[i] < pc) count_free.push_back(fixed_spec.free_idx[i]);
    const int m = static_cast<int>(count_free.size());
    if (m == 0) return false;
    Eigen::VectorXi red_free(m + r);
    for (int a = 0; a < m; ++a) red_free[a] = count_free[a];
    for (int j = 0; j < r; ++j) red_free[m + j] = pc + j;
    const Eigen::MatrixXd J = subset_matrix(H, red_free, red_free);
    if (!J.allFinite()) return false;
    bool invertible = false;
    const Eigen::MatrixXd J_inv = invert_free_information(0.5 * (J + J.transpose()), invertible);
    if (!invertible || !J_inv.allFinite()) return false;
    for (int a = 0; a < m; ++a) {
        if (!(J_inv(a, a) > 0.0)) return false;
        for (int b = 0; b < m; ++b) vcov(count_free[a], count_free[b]) = 0.5 * (J_inv(a, b) + J_inv(b, a));
    }
    return true;
}

// v1.1.0-TODO-321: case-weighted fit (weights == nullptr is the unweighted fit). The
// unweighted fast_zap_internal below keeps its signature (the Python binding declares it).
LikelihoodFitResult fast_zap_weighted_internal(const Eigen::Ref<const Eigen::MatrixXd>& X,
                                      const Eigen::Ref<const Eigen::VectorXd>& y,
                                      const Eigen::Ref<const Eigen::MatrixXd>& Xzi,
                                      bool is_hurdle,
                                      const Eigen::VectorXd* weights,
                                      std::optional<Eigen::VectorXd> warm_start_params = std::nullopt,
                                      bool smart_cold_start = true,
                                      int maxit = 1000,
                                      double tol = 1e-8,
                                      std::optional<Eigen::VectorXi> fixed_idx = std::nullopt,
                                      std::optional<Eigen::VectorXd> fixed_values = std::nullopt,
                                      std::string optimization_alg = "lbfgs",
                                      std::optional<Eigen::MatrixXd> warm_start_fisher_info = std::nullopt,
                                      double convergence_tol = kEdiDefaultConvergenceTol,
                                      ZapRidgeCertificate* ridge = nullptr) {
    int total_p = X.cols() + Xzi.cols();
    Eigen::VectorXd params(total_p);
    if (warm_start_params.has_value()) {
        if (warm_start_params->size() != total_p)
            throw std::invalid_argument("warm_start_params must have length ncol(X) + ncol(Xzi)");
        if (!warm_start_params->allFinite())
            throw std::invalid_argument("warm_start_params must contain only finite values");
        params = *warm_start_params;
    } else if (smart_cold_start) {
        params = edi_opt::zap_smart_cold_start(X, Xzi, y);
    } else {
        params.setZero();
        double mean_y = y.mean();
        if (mean_y > 0) params[0] = std::log(mean_y);
    }
    FixedParamSpec fixed_spec = make_fixed_param_spec(total_p, fixed_idx, fixed_values);

    ZeroAugmentedPoisson fun(y, X, Xzi, is_hurdle, weights);
    Eigen::MatrixXd H_start;
    const Eigen::MatrixXd* h_ptr = nullptr;
    if (warm_start_fisher_info.has_value()) {
        H_start = *warm_start_fisher_info;
        if (H_start.rows() != total_p || H_start.cols() != total_p)
            throw std::invalid_argument("warm_start_fisher_info must be square with ncol(X) + ncol(Xzi) rows");
        if (!H_start.allFinite())
            throw std::invalid_argument("warm_start_fisher_info must contain only finite values");
        h_ptr = &H_start;
    }

    // DECISION-v1.1.0-TODO-325: converged iff the gradient in SE units is <= convergence_tol.
    LikelihoodFitResult fit = optimize_fixed_likelihood(fun, params, fixed_spec, maxit, tol, optimization_alg, "lbfgs",
                                                        0, h_ptr, convergence_tol);
    // DECISION-v1.1.0-TODO-325e: a fit stopped on a zero-part separation ridge is completed in
    // the ridge limit (see zap_certify_zero_part_ridge()).
    ZapRidgeCertificate local_cert;
    zap_certify_zero_part_ridge(X, y, Xzi, is_hurdle, weights, fixed_spec, maxit, tol, convergence_tol, fit,
                                ridge != nullptr ? *ridge : local_cert);
    return fit;
}

LikelihoodFitResult fast_zap_internal(const Eigen::Ref<const Eigen::MatrixXd>& X,
                                      const Eigen::Ref<const Eigen::VectorXd>& y,
                                      const Eigen::Ref<const Eigen::MatrixXd>& Xzi,
                                      bool is_hurdle,
                                      std::optional<Eigen::VectorXd> warm_start_params = std::nullopt,
                                      bool smart_cold_start = true,
                                      int maxit = 1000,
                                      double tol = 1e-8,
                                      std::optional<Eigen::VectorXi> fixed_idx = std::nullopt,
                                      std::optional<Eigen::VectorXd> fixed_values = std::nullopt,
                                      std::string optimization_alg = "lbfgs",
                                      std::optional<Eigen::MatrixXd> warm_start_fisher_info = std::nullopt) {
    return fast_zap_weighted_internal(X, y, Xzi, is_hurdle, nullptr, warm_start_params, smart_cold_start, maxit, tol,
        fixed_idx, fixed_values, optimization_alg, warm_start_fisher_info);
}

// Portable (EDI_CORE_ONLY-safe) sibling of fast_zero_augmented_poisson_cpp
// below: fits via fast_zap_internal, then always takes the extra
// ZeroAugmentedPoisson::hessian(params) call, guarded against a singular or
// non-finite free block and inverted into vcov, returning
// edi::ResultMap directly instead of going through SEXP/Rcpp::List, so a
// separate Python binding translation unit can call it. Covers both ZIP
// (is_hurdle=false) and hurdle-Poisson (is_hurdle=true) since both share
// this one kernel. No estimate_only flag: fast_zap_internal/
// fast_zero_augmented_poisson already is the dedicated point-estimate-only
// backend, so this sibling's only reason to exist is the variance -- an
// estimate_only branch here would just be dead weight no caller needs.
edi::ResultMap fast_zap_with_var_internal(const Eigen::Ref<const Eigen::MatrixXd>& X,
                                          const Eigen::Ref<const Eigen::VectorXd>& y,
                                          const Eigen::Ref<const Eigen::MatrixXd>& Xzi,
                                          bool is_hurdle,
                                          std::optional<Eigen::VectorXd> warm_start_params = std::nullopt,
                                          bool smart_cold_start = true,
                                          int maxit = 1000,
                                          double tol = 1e-8,
                                          std::optional<Eigen::VectorXi> fixed_idx = std::nullopt,
                                          std::optional<Eigen::VectorXd> fixed_values = std::nullopt,
                                          std::string optimization_alg = "lbfgs",
                                          std::optional<Eigen::MatrixXd> warm_start_fisher_info = std::nullopt) {
    const int total_p = (int)X.cols() + (int)Xzi.cols();
    FixedParamSpec fixed_spec = make_fixed_param_spec(total_p, fixed_idx, fixed_values);

    ZapRidgeCertificate ridge;
    LikelihoodFitResult fit = fast_zap_weighted_internal(
        X, y, Xzi, is_hurdle, nullptr, warm_start_params, smart_cold_start, maxit, tol,
        fixed_idx, fixed_values, optimization_alg, warm_start_fisher_info, kEdiDefaultConvergenceTol, &ridge);

    Eigen::VectorXd params = fit.params;
    ZeroAugmentedPoisson fun(y, X, Xzi, is_hurdle);

    Eigen::MatrixXd observed_information = fun.hessian(params);
    bool information_invertible = false;
    Eigen::MatrixXd vcov;
    if (ridge.certified) {
        // DECISION-v1.1.0-TODO-325e: count block from the ridge-limit model, zero part NaN.
        information_invertible = zap_ridge_count_covariance(X, y, Xzi, is_hurdle, nullptr, fixed_spec, ridge,
                                                            params, vcov);
    } else {
        Eigen::MatrixXd H_free = subset_matrix(observed_information, fixed_spec.free_idx, fixed_spec.free_idx);
        Eigen::MatrixXd cov_free = invert_free_information(H_free, information_invertible);
        vcov = expand_free_covariance(total_p, fixed_spec, cov_free, true);
    }

    return edi::ResultMap()
        .set("zero_part_ridge_certified", ridge.certified)
        .set("params", params)
        .set("vcov", vcov)
        .set("information_invertible", information_invertible)
        .set("converged", fit.converged)
        .set("num_iter", fit.niter)
        .set("hit_iteration_cap", fit.hit_iteration_cap)
        .set("neg_ll", fit.value)
        .set("fisher_information", observed_information)
        .set("gradient_norm", fit.gradient_norm)
        .set("min_eigenvalue_information", fit.min_eigenvalue_information);
}

// v1.1.0-TODO-294, plan TODO-17: per-unit score contributions (n x (p + q), one row per
// unit) of the zero-inflated Poisson or hurdle Poisson log-likelihood at
// params = c(beta_count, gamma_zero); pi = expit(Xzi gamma) is P(structural zero) for
// ZIP and P(y = 0) for the hurdle. Row i is d log f_i / d params, times the case weight
// w_i when weights are given (zero-weight rows are zero), so the column sums are the
// total score. The C++ port of the former R zero_augmented_poisson_score_contributions(),
// with its guards kept so results are unchanged: lambda = exp(min(eta, 700)), the
// hurdle's 1 - exp(-lambda) and the ZIP's P(y = 0) floored at 1e-15.
Eigen::MatrixXd zap_score_contributions(const Eigen::Ref<const Eigen::VectorXd>& params,
                                        const Eigen::Ref<const Eigen::MatrixXd>& X,
                                        const Eigen::Ref<const Eigen::MatrixXd>& Xzi,
                                        const Eigen::Ref<const Eigen::VectorXd>& y,
                                        bool is_hurdle,
                                        const Eigen::VectorXd* weights = nullptr) {
    const int n = static_cast<int>(X.rows());
    const int p = static_cast<int>(X.cols());
    const int q = static_cast<int>(Xzi.cols());
    const Eigen::VectorXd eta_c = X * params.head(p);
    const Eigen::VectorXd eta_z = Xzi * params.segment(p, q);
    Eigen::MatrixXd S = Eigen::MatrixXd::Zero(n, p + q);
    for (int i = 0; i < n; ++i) {
        const double wi = (weights != nullptr && weights->size() == n) ? (*weights)[i] : 1.0;
        if (wi == 0.0) continue;
        const double lambda = std::exp(std::min(eta_c[i], 700.0));
        const double pi = 1.0 / (1.0 + std::exp(-eta_z[i]));
        double c_count = 0.0, c_zero = 0.0;
        if (is_hurdle) {
            if (y[i] == 0.0) {
                c_zero = 1.0 - pi;
            } else {
                const double denom = std::max(1.0 - std::exp(-lambda), 1e-15);
                c_count = y[i] - lambda / denom;
                c_zero = -pi;
            }
        } else {
            if (y[i] == 0.0) {
                const double e0 = std::exp(-lambda);
                const double A = std::max(pi + (1.0 - pi) * e0, 1e-15);
                c_count = -((1.0 - pi) * e0 * lambda / A);
                c_zero = pi * (1.0 - pi) * (1.0 - e0) / A;
            } else {
                c_count = y[i] - lambda;
                c_zero = -pi;
            }
        }
        if (wi != 1.0) {
            c_count *= wi;
            c_zero *= wi;
        }
        // The hurdle's zero rows carry no count-part score (the columns stay 0).
        if (!(is_hurdle && y[i] == 0.0)) S.row(i).head(p) = c_count * X.row(i);
        S.row(i).segment(p, q) = c_zero * Xzi.row(i);
    }
    return S;
}

#ifndef EDI_CORE_ONLY
namespace {
// v1.0.6-TODO-140 (4), 2026-11-19: argument checks for the exported kernels.
// Without them a y of the wrong length (numeric(0) aborted R with a segfault; a
// short y or an Xzi with fewer rows than X read past the end of y / Xzi and
// returned a "converged" fit of garbage) and a params vector of the wrong length
// read out of bounds. A NULL y gets an explicit message instead of Rcpp's
// coercion error (or a crash, depending on the Rcpp build). Named zap_* because a
// unity build puts several kernels' anonymous namespaces in one translation unit.
inline void zap_check_kernel_inputs(SEXP y, Eigen::Index n_X, Eigen::Index n_Xzi, const char* kernel) {
    if (Rf_isNull(y)) {
        Rcpp::stop("%s: y must be a numeric vector with one entry per row of X (got NULL)", kernel);
    }
    if (!Rf_isNumeric(y) && !Rf_isLogical(y)) {
        Rcpp::stop("%s: y must be a numeric vector", kernel);
    }
    const R_xlen_t n_y = Rf_xlength(y);
    if (n_y == 0 || n_X == 0) {
        Rcpp::stop("%s: y and X must have at least one row (y has %d entries, X has %d rows)", kernel, (int)n_y, (int)n_X);
    }
    if (n_y != (R_xlen_t)n_X) {
        Rcpp::stop("%s: y has %d entries but X has %d rows", kernel, (int)n_y, (int)n_X);
    }
    if (n_Xzi != n_X) {
        Rcpp::stop("%s: Xzi has %d rows but X has %d rows", kernel, (int)n_Xzi, (int)n_X);
    }
}

inline void zap_check_params_length(Eigen::Index n_params, Eigen::Index expected, const char* kernel) {
    if (n_params != expected) {
        Rcpp::stop("%s: params must have length ncol(X) + ncol(Xzi) = %d (got %d)", kernel, (int)expected, (int)n_params);
    }
}
} // namespace

// [[Rcpp::export]]
Eigen::VectorXd get_zero_augmented_poisson_score_cpp(const Eigen::Map<Eigen::MatrixXd>& X, SEXP y, const Eigen::Map<Eigen::MatrixXd>& Xzi, const Eigen::Map<Eigen::VectorXd>& params, bool is_hurdle) {
	zap_check_kernel_inputs(y, X.rows(), Xzi.rows(), "get_zero_augmented_poisson_score_cpp");
	zap_check_params_length(params.size(), X.cols() + Xzi.cols(), "get_zero_augmented_poisson_score_cpp");
	NumericVector y_r_coerced(y); Eigen::Map<const Eigen::VectorXd> y_vec_coerced(y_r_coerced.begin(), y_r_coerced.size());


    

    

    

    

	ZeroAugmentedPoisson fun(y_vec_coerced, X, Xzi, is_hurdle);
	Eigen::VectorXd grad(params.size());
	fun(params, grad);
	return -grad;
}

//' Zero-Augmented Poisson Per-Unit Score Contributions (C++)
//'
//' The n x (p + q) matrix of per-unit score contributions of the zero-inflated
//' Poisson (\code{is_hurdle = FALSE}) or hurdle Poisson (\code{is_hurdle = TRUE})
//' log-likelihood at \code{params = c(beta_count, gamma_zero)}; row i is the
//' gradient of unit i's log-likelihood (times its case weight when
//' \code{weights} is given), so the column sums are the total score. Its
//' crossproduct is the meat of the sandwich covariance.
//' @param params Numeric vector \code{c(beta_count, gamma_zero)}.
//' @param X Count-part design matrix (n x p).
//' @param Xzi Zero-part design matrix (n x q).
//' @param y Nonnegative counts, length n.
//' @param is_hurdle Logical; hurdle (\code{TRUE}) or zero-inflated mixture.
//' @param weights Optional nonnegative case weights, length n.
//' @return An n x (p + q) numeric matrix.
//' @keywords internal
//' @noRd
// [[Rcpp::export]]
Eigen::MatrixXd zero_augmented_poisson_score_contributions_cpp(const Eigen::Map<Eigen::VectorXd>& params, const Eigen::Map<Eigen::MatrixXd>& X, const Eigen::Map<Eigen::MatrixXd>& Xzi, SEXP y, bool is_hurdle = false, Rcpp::Nullable<Rcpp::NumericVector> weights = R_NilValue) {
	zap_check_kernel_inputs(y, X.rows(), Xzi.rows(), "zero_augmented_poisson_score_contributions_cpp");
	zap_check_params_length(params.size(), X.cols() + Xzi.cols(), "zero_augmented_poisson_score_contributions_cpp");
	NumericVector y_r_coerced(y); Eigen::Map<const Eigen::VectorXd> y_vec_coerced(y_r_coerced.begin(), y_r_coerced.size());
	std::optional<Eigen::VectorXd> weights_opt = nullable_to_optional<Eigen::VectorXd>(weights);
	if (weights_opt.has_value() && weights_opt->size() != X.rows())
		Rcpp::stop("zero_augmented_poisson_score_contributions_cpp: weights must have one entry per row of X");
	return zap_score_contributions(params, X, Xzi, y_vec_coerced, is_hurdle,
		weights_opt.has_value() ? &(*weights_opt) : nullptr);
}

// [[Rcpp::export]]
Eigen::MatrixXd get_zero_augmented_poisson_hessian_cpp(const Eigen::Map<Eigen::MatrixXd>& X, SEXP y, const Eigen::Map<Eigen::MatrixXd>& Xzi, const Eigen::Map<Eigen::VectorXd>& params, bool is_hurdle) {
	zap_check_kernel_inputs(y, X.rows(), Xzi.rows(), "get_zero_augmented_poisson_hessian_cpp");
	zap_check_params_length(params.size(), X.cols() + Xzi.cols(), "get_zero_augmented_poisson_hessian_cpp");
	NumericVector y_r_coerced(y); Eigen::Map<const Eigen::VectorXd> y_vec_coerced(y_r_coerced.begin(), y_r_coerced.size());


    

    

    

    

	ZeroAugmentedPoisson fun(y_vec_coerced, X, Xzi, is_hurdle);
	return -fun.hessian(params);
}

//' Fast Zero-Inflated or Hurdle Poisson Regression (C++)
//'
//' Fits, by direct maximum likelihood, a two-component count model with a
//' Poisson log-link count component (\eqn{\lambda_i = \exp(x_i^\top\beta_{\mathrm{cond}})},
//' \code{X}) and a logit-link binary component
//' (\eqn{\pi_i = \mathrm{logit}^{-1}(x_{\mathrm{zi},i}^\top\beta_{\mathrm{zi}})},
//' \code{Xzi}). The two supported models differ in how \eqn{\pi_i} enters the
//' likelihood:
//' \itemize{
//'   \item \strong{Zero-inflated Poisson} (\code{is_hurdle = FALSE}): \eqn{\pi_i} is the
//'     probability of an \emph{always-zero} latent class, mixed with a Poisson count that
//'     can itself produce zeros, \eqn{\Pr(Y_i = 0) = \pi_i + (1-\pi_i) e^{-\lambda_i}} and
//'     \eqn{\Pr(Y_i = y \mid y > 0) = (1-\pi_i)\,\mathrm{Poisson}(y; \lambda_i)}.
//'   \item \strong{Hurdle Poisson} (\code{is_hurdle = TRUE}): \eqn{\pi_i = \Pr(Y_i = 0)}
//'     \emph{directly}, via a simple binary (zero vs. positive) logistic sub-model, and
//'     positive counts follow a \strong{zero-truncated} Poisson,
//'     \eqn{\Pr(Y_i = y \mid y > 0) = (1-\pi_i)\,\lambda_i^y e^{-\lambda_i} / \left(y!\,(1 -
//'     e^{-\lambda_i})\right)}.
//' }
//' Both branches share one likelihood/gradient/(analytic and expected) Hessian
//' implementation, switched at each observation by \code{is_hurdle}. Optimizes the
//' joint parameter vector \eqn{[\beta_{\mathrm{cond}}, \beta_{\mathrm{zi}}]} via
//' \code{optimization_alg} (default \code{"lbfgs"}). If the optimizer throws an
//' exception internally, this function does \strong{not} propagate an R error:
//' it returns a diagnostic list with \code{converged = FALSE}, evaluated at the
//' optimizer's starting values and including the caught \code{exception_message}
//' (see Value), so callers must check \code{converged} before using the estimates.
//'
//' @section Fixed parameters, warm starts:
//' \code{fixed_idx} (1-indexed into the joint parameter vector, \code{X}'s
//' coefficients first) and \code{fixed_values} optionally hold a subset of
//' parameters fixed at caller-supplied constant values rather than estimated.
//' \code{warm_start_params} supplies the full starting vector directly; otherwise,
//' if \code{smart_cold_start = TRUE} (the default), a model-specific heuristic
//' start is used, and if \code{FALSE}, all parameters start at zero except the
//' first conditional-model coefficient, initialized to \eqn{\log(\bar y)} (if
//' \eqn{\bar y > 0}). \code{warm_start_fisher_info}, if supplied, seeds the
//' curvature estimate used for the optimizer's first iteration.
//'
//' @param X Matrix of predictors for the conditional (Poisson count) component.
//' @param y Vector of nonnegative-integer count responses.
//' @param Xzi Matrix of predictors for the zero-inflation/hurdle (logistic) component.
//' @param is_hurdle If \code{TRUE}, fit a hurdle model; if \code{FALSE}, fit a
//'   zero-inflated model. See the description for the distinction.
//' @param warm_start_params Optional starting values for the joint
//'   \eqn{[\beta_{\mathrm{cond}}, \beta_{\mathrm{zi}}]} vector. If provided,
//'   \code{smart_cold_start} is ignored.
//' @param smart_cold_start Logical. If \code{TRUE} (the default) and no
//'   \code{warm_start_params} is supplied, use a model-specific heuristic initial guess;
//'   see the "Fixed parameters, warm starts" section.
//' @param estimate_only If \code{TRUE}, skip the post-fit Hessian/variance computation
//'   and return only \code{params}, \code{converged}, \code{neg_ll}/\code{neg_loglik}, and
//'   \code{gradient_norm}.
//' @param maxit Maximum number of optimizer iterations.
//' @param convergence_tol Stopping tolerance of the likelihood optimizer in standard-error units: the fit is converged when the Newton decrement \eqn{\sqrt{g^\top H^{-1} g}}{sqrt(g' H^-1 g)} is at most this value (default \code{1e-6}). The returned \code{newton_decrement} is the value reached (\code{NA} when it could not be judged) and \code{decrement_plateau} is \code{TRUE} when the fit was accepted on the rounding-plateau rule (above \code{convergence_tol} but at most \code{1e-4}).
//' @param tol Convergence tolerance.
//' @param fixed_idx Optional 1-indexed positions of parameters to hold fixed.
//' @param fixed_values Optional values, parallel to \code{fixed_idx}, of the fixed parameters.
//' @param optimization_alg Optimization algorithm (default \code{"lbfgs"}).
//' @param warm_start_fisher_info Optional initial curvature (Fisher/observed information) matrix.
//' @param weights Optional nonnegative case weights, one per row (\code{NULL}, the
//'   default, is the unweighted fit). Each row's log-likelihood, score and
//'   information contribution is multiplied by its weight, so integer weights equal
//'   row replication; zero-weight rows drop out.
//'
//' @return On optimizer failure (an internal exception, never an R error), and
//'   regardless of \code{estimate_only}: a list with \code{converged = FALSE},
//'   \code{num_iter = 0}, \code{hit_iteration_cap = FALSE}, \code{params} (the
//'   starting values the optimizer began from, after applying
//'   \code{fixed_idx}/\code{fixed_values}), \code{neg_ll}/\code{neg_loglik},
//'   \code{observed_information}/\code{fisher_information}/\code{information}
//'   (all evaluated at those starting values), \code{information_type} (always
//'   \code{"observed"}), \code{hessian}, \code{gradient_norm} (\code{NA} if not
//'   finite), \code{min_eigenvalue_information} (\code{NA}), \code{params_origin}
//'   (a message that terminal parameters are unavailable after the exception) and
//'   \code{exception_message} (the caught exception text).
//'   Otherwise, if \code{estimate_only = TRUE}: a list with \code{params} (the joint
//'   fitted \eqn{[\hat\beta_{\mathrm{cond}}, \hat\beta_{\mathrm{zi}}]} vector),
//'   \code{converged}, \code{neg_ll}/\code{neg_loglik} (two aliases), and
//'   \code{gradient_norm}. Otherwise, additionally: \code{vcov} (the joint
//'   variance-covariance matrix), \code{observed_information}/\code{fisher_information}/
//'   \code{information} (three aliases for the same observed-information matrix;
//'   \code{information_type} is always \code{"observed"}), \code{hessian} (the negative of
//'   that same matrix), and \code{coefficients} (a list with \code{cond} and \code{zi}
//'   sub-vectors splitting \code{params} back into its two components). The free
//'   information block is checked with \code{FullPivLU}; if it is singular or
//'   non-finite, \code{information_invertible} is \code{FALSE} and \code{vcov}
//'   contains \code{NaN} in its free-parameter block. The list ends with
//'   \code{sandwich_parts}, the pieces of the HC0 / HC1 sandwich: \code{model},
//'   \code{available}, \code{param_idx} (1-based positions of the parameters
//'   covered), \code{scores} (per-unit log-likelihood scores, one row per
//'   observation), \code{information} (the observed information over
//'   \code{param_idx}) and \code{bread} (its inverse); when \code{available} is
//'   \code{FALSE} only \code{reason} is given.
//'   Both forms include \code{zero_part_ridge_certified}: \code{TRUE} when the
//'   zero part is separated (some fitted zero probabilities run off to 0 or 1
//'   and the information is singular there) and the fit was completed in the
//'   separation limit, with those probabilities held at 0 or 1 and the count
//'   part and the zero-part directions still identified by the other subjects
//'   refitted to the convergence rule above. The returned zero-part
//'   coefficients then put every separated subject's zero logit at 30 or more
//'   in absolute value, and the full form adds
//'   \code{zero_part_separation_ridge = TRUE}, \code{covariance_type}
//'   (\code{"count_block_zero_part_separated"}, or
//'   \code{"zero_part_separated_count_unidentified"} when the count part is not
//'   identified in that limit), \code{zero_part_identified_basis},
//'   \code{ridge_face} (per subject: 1 = zero probability 1, -1 = 0, 0 = free),
//'   \code{n_structural_zero} and \code{n_no_inflation}; \code{vcov} has
//'   \code{NaN} zero-part rows and columns and its count block is the
//'   covariance of the separation-limit model, and no sandwich parts are given.
//' @export
//' @keywords internal
// [[Rcpp::export]]
List fast_zero_augmented_poisson_cpp( const Eigen::Map<Eigen::MatrixXd>& X,
		SEXP y,
		const Eigen::Map<Eigen::MatrixXd>& Xzi,
		bool is_hurdle,
		Nullable<NumericVector> warm_start_params = R_NilValue,
		bool smart_cold_start = true,
		bool estimate_only = false,
		int maxit = 1000,
		double tol = 1e-8,
		Rcpp::Nullable<Rcpp::IntegerVector> fixed_idx = R_NilValue,
		Rcpp::Nullable<Rcpp::NumericVector> fixed_values = R_NilValue,
		std::string optimization_alg = "lbfgs",
		Rcpp::Nullable<Rcpp::NumericMatrix> warm_start_fisher_info = R_NilValue,
		Rcpp::Nullable<Rcpp::NumericVector> weights = R_NilValue,
		double convergence_tol = 1e-6) {

    zap_check_kernel_inputs(y, X.rows(), Xzi.rows(), "fast_zero_augmented_poisson_cpp");
    // See fast_logistic_regression_with_var_cpp for why y is coerced here
    // rather than taken as a direct Eigen::Map.
    NumericVector y_r(y);
    Eigen::Map<const Eigen::VectorXd> y_vec(y_r.begin(), y_r.size());
    for (R_xlen_t i = 0; i < y_r.size(); ++i) {
        if (!std::isfinite(y_r[i]) || y_r[i] < 0.0) {
            Rcpp::stop("fast_zero_augmented_poisson_cpp: y must contain only finite nonnegative counts");
        }
    }
    // v1.1.0-TODO-321: optional case weights (finite, nonnegative, positive sum).
    std::optional<Eigen::VectorXd> weights_opt = nullable_to_optional<Eigen::VectorXd>(weights);
    if (weights_opt.has_value()) {
        if (weights_opt->size() != X.rows())
            Rcpp::stop("fast_zero_augmented_poisson_cpp: weights must have one entry per row of X");
        if (!weights_opt->allFinite() || (weights_opt->array() < 0.0).any() || weights_opt->sum() <= 0.0)
            Rcpp::stop("fast_zero_augmented_poisson_cpp: weights must be finite, nonnegative and have a positive sum");
    }
    const Eigen::VectorXd* weights_ptr = weights_opt.has_value() ? &(*weights_opt) : nullptr;
    int p_cond = X.cols();
    int p_zi = Xzi.cols();
    int total_p = p_cond + p_zi;

    FixedParamSpec fixed_spec = make_fixed_param_spec(
        total_p,
        nullable_to_optional<Eigen::VectorXi>(fixed_idx),
        nullable_to_optional<Eigen::VectorXd>(fixed_values));

    auto failed_fit_result = [&](const std::string& exception_message) {
        Eigen::VectorXd params = Eigen::VectorXd::Zero(total_p);
        std::optional<Eigen::VectorXd> supplied_start = nullable_to_optional<Eigen::VectorXd>(warm_start_params);
        if (supplied_start.has_value() && supplied_start->size() == total_p) {
            params = *supplied_start;
        } else if (smart_cold_start) {
            params = edi_opt::zap_smart_cold_start(X, Xzi, y_vec);
        } else {
            const double mean_y = y_vec.mean();
            if (mean_y > 0.0) params[0] = std::log(mean_y);
        }
        params = apply_fixed_values(params, fixed_spec);
        ZeroAugmentedPoisson diagnostic_fun(y_vec, X, Xzi, is_hurdle, weights_ptr);
        Eigen::VectorXd gradient(total_p);
        const double neg_loglik = diagnostic_fun(params, gradient);
        const Eigen::MatrixXd information = diagnostic_fun.hessian(params);
        const Eigen::MatrixXd neg_information = -information;
        return edi::to_rcpp_list(edi::ResultMap()
            .set("params", params)
            .set("converged", false)
            .set("num_iter", 0)
            .set("hit_iteration_cap", false)
            .set("neg_ll", neg_loglik)
            .set("neg_loglik", neg_loglik)
            .set("observed_information", information)
            .set("fisher_information", information)
            .set("information", information)
            .set("information_type", std::string("observed"))
            .set("hessian", neg_information)
            .set("gradient_norm", gradient.allFinite() ? gradient.norm() : NA_REAL)
            .set("min_eigenvalue_information", NA_REAL)
            .set("params_origin", std::string("optimizer entry; terminal parameters unavailable after exception"))
            .set("exception_message", exception_message));
    };

    // Argument-contract violations are errors for the R caller, like every
    // other exported kernel; the try below only converts optimizer failures
    // into the diagnostic failed-fit list.
    require_length(nullable_to_optional<Eigen::VectorXd>(warm_start_params), total_p, "warm_start_params");
    require_square_matrix(nullable_to_optional<Eigen::MatrixXd>(warm_start_fisher_info), total_p, "warm_start_fisher_info");

    LikelihoodFitResult fit;
    ZapRidgeCertificate ridge;
    try {
        fit = fast_zap_weighted_internal(
            X, y_vec, Xzi, is_hurdle, weights_ptr,
            nullable_to_optional<Eigen::VectorXd>(warm_start_params),
            smart_cold_start, maxit, tol,
            nullable_to_optional<Eigen::VectorXi>(fixed_idx),
            nullable_to_optional<Eigen::VectorXd>(fixed_values),
            optimization_alg,
            nullable_to_optional<Eigen::MatrixXd>(warm_start_fisher_info),
            convergence_tol, &ridge);
    } catch (Rcpp::internal::InterruptedException&) {
        throw;
    } catch (const std::exception& e) {
        return failed_fit_result(std::string(e.what()));
    } catch (...) {
        return failed_fit_result(std::string("unknown native exception"));
    }
    Eigen::VectorXd params = fit.params;
    ZeroAugmentedPoisson fun(y_vec, X, Xzi, is_hurdle, weights_ptr);

    if (estimate_only) {
        return edi::to_rcpp_list(edi::ResultMap()
            .set("params", params)
            .set("converged", fit.converged)
            .set("num_iter", fit.niter)
            .set("hit_iteration_cap", fit.hit_iteration_cap)
            .set("neg_ll", fit.value)
            .set("neg_loglik", fit.value)
            .set("gradient_norm", fit.gradient_norm)
            .set("newton_decrement", fit.newton_decrement)
            .set("decrement_plateau", fit.decrement_plateau)
            .set("min_eigenvalue_information", fit.min_eigenvalue_information)
            .set("zero_part_ridge_certified", ridge.certified));
    }

    Eigen::MatrixXd observed_information = fun.hessian(params);

    Eigen::MatrixXd H_free = subset_matrix(observed_information, fixed_spec.free_idx, fixed_spec.free_idx);
    bool information_invertible = false;
    Eigen::MatrixXd cov_free, vcov;
    if (ridge.certified) {
        // DECISION-v1.1.0-TODO-325e / 326b: the count block of the ridge-limit covariance;
        // the zero-part rows and columns are NaN (no pseudo-inverse).
        information_invertible = zap_ridge_count_covariance(X, y_vec, Xzi, is_hurdle, weights_ptr, fixed_spec, ridge,
                                                            params, vcov);
    } else {
        cov_free = invert_free_information(H_free, information_invertible);
        vcov = expand_free_covariance(total_p, fixed_spec, cov_free, true);
    }
    Eigen::MatrixXd neg_observed_information = -observed_information;

    List out = edi::to_rcpp_list(edi::ResultMap()
        .set("params", params)
        .set("vcov", vcov)
        .set("information_invertible", information_invertible)
        .set("converged", fit.converged)
        .set("num_iter", fit.niter)
        .set("hit_iteration_cap", fit.hit_iteration_cap)
        .set("neg_ll", fit.value)
        .set("neg_loglik", fit.value)
        .set("observed_information", observed_information)
        .set("fisher_information", observed_information)
        .set("information", observed_information)
        .set("information_type", std::string("observed"))
        .set("hessian", neg_observed_information)
        .set("gradient_norm", fit.gradient_norm)
        .set("newton_decrement", fit.newton_decrement)
        .set("decrement_plateau", fit.decrement_plateau)
        .set("min_eigenvalue_information", fit.min_eigenvalue_information));
    out["coefficients"] = List::create(
        Named("cond") = params.head(p_cond),
        Named("zi") = params.tail(p_zi)
    );
    // DECISION-v1.1.0-TODO-325e: a fit certified in the zero-part separation limit.
    out["zero_part_ridge_certified"] = ridge.certified;
    if (ridge.certified) {
        out["zero_part_separation_ridge"] = true;
        out["covariance_type"] = information_invertible
            ? "count_block_zero_part_separated" : "zero_part_separated_count_unidentified";
        out["zero_part_identified_basis"] = ridge.Q;
        out["ridge_face"] = Rcpp::IntegerVector(ridge.face.begin(), ridge.face.end());
        out["n_structural_zero"] = ridge.n_structural_zero;
        out["n_no_inflation"] = ridge.n_no_inflation;
    }
    // v1.1.0-TODO-294, plan TODO-17: per-unit scores over the free parameters and the
    // bread (the free block of vcov, the inverse observed information) for the HC0 / HC1
    // sandwich (likelihood_sandwich_parts.h).
    const std::string zap_model = is_hurdle ? "hurdle_poisson" : "zip";
    if (ridge.certified) {
        out.push_back(edi::to_rcpp_list(edi_lik_sandwich::likelihood_sandwich_parts_unavailable(zap_model,
            "the zero part is on a separation ridge")), "sandwich_parts");
    } else if (information_invertible && params.allFinite()) {
        out.push_back(edi::to_rcpp_list(edi_lik_sandwich::likelihood_sandwich_parts(zap_model,
            zap_score_contributions(params, X, Xzi, y_vec, is_hurdle, weights_ptr),
            fixed_spec.free_idx, H_free, cov_free)), "sandwich_parts");
    } else {
        out.push_back(edi::to_rcpp_list(edi_lik_sandwich::likelihood_sandwich_parts_unavailable(zap_model,
            "the observed information of the free parameters is not invertible")), "sandwich_parts");
    }
    return out;
}
#endif // EDI_CORE_ONLY
