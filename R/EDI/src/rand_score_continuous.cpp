#ifdef EDI_CORE_ONLY
#include "_helper_functions_core.h"
#include "result_map.h"
#else
#include "_helper_functions.h"
#include "result_map_rcpp.h"
#include <RcppEigen.h>
#endif
#include "_rand_score_helpers.h"
#include <algorithm>
#include <cmath>
#include <map>
#include <stdexcept>
#include <utility>
#include <vector>

#ifndef EDI_CORE_ONLY
using namespace Rcpp;
#endif

// v1.1.0-TODO-300 (randomization_score_statistic_all_classes.md TODO-3): the continuous classes' score randomization
// statistic T(w) = sum_i w_i r_i, where r_i is unit i's contribution to the treatment coefficient's score at the
// null fit (treatment effect 0, every term containing w removed). This file holds the pieces that are not a plain
// per-unit transform of one existing kernel: the quantile-regression rank scores (Koenker) and the KK
// one-likelihood classes' stacked null design with its map from stacked rows back to units.

// Regression rank scores of a quantile-regression null fit (Gutenbrunner and Jureckova 1992; Koenker 2005, 3.5).
// The score of the treatment coefficient at the null fit is sum_i w_i b_i with b_i = a_i - (1 - tau), where a is the
// dual (rank-score) solution of the null fit: a_i = 1 above the fitted quantile, 0 below, and for the observations
// the fit interpolates (zero residuals, the "basic" set B) the values that make X_null' b = 0. So
// b_i = tau - 1{e_i < 0} off B, and b_B solves X_B' b_B = -X_N' b_N. With exactly rank(X_null) basic observations the
// solution is unique and equals quantreg's dual; with more (ties at the fitted quantile, e.g. tied responses or an
// exact fit) it is the minimum-norm solution, which splits the tied units symmetrically around 0 (a unit on the fit
// scores 0 when nothing constrains it). b_B is clipped to the dual bounds [tau - 1, tau]. A residual counts as zero
// when |e_i| <= tol * max(1, max |e|).
edi::ResultMap quantile_null_rank_scores_internal(const Eigen::Ref<const Eigen::MatrixXd>& X_null,
                                                  const Eigen::Ref<const Eigen::VectorXd>& residuals,
                                                  double tau,
                                                  double tol = 1e-10) {
    const int n = static_cast<int>(residuals.size());
    if (X_null.rows() != n)
        throw std::invalid_argument("quantile_null_rank_scores: X_null and residuals must have the same number of rows");
    if (n == 0) throw std::invalid_argument("quantile_null_rank_scores: no observations");
    if (!(tau > 0.0 && tau < 1.0)) throw std::invalid_argument("quantile_null_rank_scores: tau must be in (0, 1)");
    if (!X_null.allFinite() || !residuals.allFinite())
        throw std::invalid_argument("quantile_null_rank_scores: X_null and residuals must be finite");
    const std::vector<int> keep = edi_rand_score::independent_columns(X_null);
    const Eigen::MatrixXd Xk = edi_rand_score::select_columns(X_null, keep);
    const int p = static_cast<int>(Xk.cols());
    const double zero_tol = tol * std::max(1.0, residuals.cwiseAbs().maxCoeff());
    Eigen::VectorXd b(n);
    std::vector<int> basic;
    for (int i = 0; i < n; ++i) {
        if (std::abs(residuals[i]) <= zero_tol) {
            basic.push_back(i);
            b[i] = 0.0;
        } else {
            b[i] = residuals[i] > 0.0 ? tau : tau - 1.0;
        }
    }
    const int nb = static_cast<int>(basic.size());
    if (nb > 0 && p > 0) {
        // rhs = -X_N' b_N, i.e. -(X' b) with b_B = 0.
        const Eigen::VectorXd rhs = -(Xk.transpose() * b);
        Eigen::MatrixXd XBt(p, nb);
        for (int k = 0; k < nb; ++k) XBt.col(k) = Xk.row(basic[k]).transpose();
        Eigen::CompleteOrthogonalDecomposition<Eigen::MatrixXd> cod(XBt);
        const Eigen::VectorXd bB = cod.solve(rhs);
        for (int k = 0; k < nb; ++k) {
            const double v = std::isfinite(bB[k]) ? bB[k] : 0.0;
            b[basic[k]] = std::min(tau, std::max(tau - 1.0, v));
        }
    }
    const double dual_residual = (p > 0) ? (Xk.transpose() * b).norm() : 0.0;
    return edi::ResultMap()
        .set("unit_scores", b)
        .set("n_basic", nb)
        .set("rank", p)
        .set("dual_residual", dual_residual);
}

// The KK one-likelihood classes (InferenceContinKKOLSOneLik, ...RobustRegrOneLik, ...QuantileRegrOneLik) fit one
// stacked model: a row per matched pair, d_k = y_T - y_C on [0 | 1 | x_T - x_C], and a row per reservoir unit,
// y_i on [1 | w_i | x_i], with the treatment column second. Its null design drops the treatment column. The pair
// rows are written in a fixed orientation (the pair's lower-indexed unit a minus the other unit b), so the design does
// not depend on w: the observed orientation is s_k (y_a - y_b) with s_k = w_a - w_b = +-1, and least squares, the
// symmetric M-estimators and median regression give the same null fit for either sign. A pair row's score
// psi(s_k e_k) = s_k psi(e_k) (psi odd) is then (w_a - w_b) psi(e_k): unit a gets +psi(e_k), unit b gets -psi(e_k).
// A reservoir row's score w_i psi(e_i) gives unit i psi(e_i). The layout is fixed by the design's structure only
// (pairs present, unmatched units present), never by the reservoir's arm counts, which change with w: a pairs-only
// design has no intercept (the class's pairs-only layout [1 | x_d] minus the treatment column), a reservoir-only one is
// [1 | X]. pair_id: 1..m for matched units (an id held by exactly two units), anything else (0, negative) is
// reservoir; an id held by other than two units is treated as reservoir.
struct KKStackedNullDesign {
    Eigen::MatrixXd X;
    Eigen::VectorXd y;
    std::vector<int> unit_a;   // 0-based unit of the row (pair rows: the lower-indexed unit)
    std::vector<int> unit_b;   // 0-based second unit of a pair row, -1 for a reservoir row
    int m = 0;
    int n_reservoir = 0;
};

KKStackedNullDesign kk_stacked_null_design_internal(const Eigen::Ref<const Eigen::VectorXd>& y,
                                                    const Eigen::Ref<const Eigen::MatrixXd>& X,
                                                    const Eigen::Ref<const Eigen::VectorXi>& pair_id) {
    const int n = static_cast<int>(y.size());
    const int p = static_cast<int>(X.cols());
    if (X.rows() != n || pair_id.size() != n)
        throw std::invalid_argument("kk_stacked_null_design: y, X and pair_id must have the same number of rows");
    if (!y.allFinite() || !X.allFinite())
        throw std::invalid_argument("kk_stacked_null_design: y and X must be finite");
    std::map<int, std::vector<int>> members;
    for (int i = 0; i < n; ++i) if (pair_id[i] > 0) members[pair_id[i]].push_back(i);
    std::vector<std::pair<int, int>> pairs;
    std::vector<bool> paired(n, false);
    for (const auto& kv : members) {
        if (kv.second.size() != 2) continue;
        const int a = std::min(kv.second[0], kv.second[1]);
        const int b = std::max(kv.second[0], kv.second[1]);
        pairs.emplace_back(a, b);
        paired[a] = true;
        paired[b] = true;
    }
    std::sort(pairs.begin(), pairs.end());
    std::vector<int> reservoir;
    for (int i = 0; i < n; ++i) if (!paired[i]) reservoir.push_back(i);
    KKStackedNullDesign out;
    out.m = static_cast<int>(pairs.size());
    out.n_reservoir = static_cast<int>(reservoir.size());
    const int rows = out.m + out.n_reservoir;
    const bool intercept = out.n_reservoir > 0;
    const int off = intercept ? 1 : 0;
    out.X = Eigen::MatrixXd::Zero(rows, off + p);
    out.y = Eigen::VectorXd::Zero(rows);
    int r = 0;
    for (const auto& ab : pairs) {
        out.y[r] = y[ab.first] - y[ab.second];
        if (p > 0) out.X.row(r).segment(off, p) = X.row(ab.first) - X.row(ab.second);
        out.unit_a.push_back(ab.first);
        out.unit_b.push_back(ab.second);
        ++r;
    }
    for (int i : reservoir) {
        out.y[r] = y[i];
        if (intercept) out.X(r, 0) = 1.0;
        if (p > 0) out.X.row(r).segment(off, p) = X.row(i);
        out.unit_a.push_back(i);
        out.unit_b.push_back(-1);
        ++r;
    }
    return out;
}

// Maps the stacked null design's row scores back to units (see kk_stacked_null_design_internal()): a pair row's
// score goes to its unit a with + and to its unit b with -, a reservoir row's to its unit. unit_a / unit_b 0-based.
Eigen::VectorXd kk_stacked_row_scores_to_units_internal(const Eigen::Ref<const Eigen::VectorXd>& row_scores,
                                                        const std::vector<int>& unit_a,
                                                        const std::vector<int>& unit_b,
                                                        int n) {
    const int rows = static_cast<int>(row_scores.size());
    if (static_cast<int>(unit_a.size()) != rows || static_cast<int>(unit_b.size()) != rows)
        throw std::invalid_argument("kk_stacked_row_scores_to_units: row_scores, unit_a and unit_b must have the same length");
    Eigen::VectorXd r = Eigen::VectorXd::Zero(n);
    for (int k = 0; k < rows; ++k) {
        if (unit_a[k] < 0 || unit_a[k] >= n || unit_b[k] >= n)
            throw std::invalid_argument("kk_stacked_row_scores_to_units: unit index out of range");
        r[unit_a[k]] += row_scores[k];
        if (unit_b[k] >= 0) r[unit_b[k]] -= row_scores[k];
    }
    return r;
}


// v1.1.0-TODO-300 (randomization_score_statistic_all_classes.md TODO-13): the closed-form score randomization CI of
// the least-squares classes (InferenceContinOLS, InferenceContinLin, InferenceContinKKOLSOneLik). Under the sharp
// null H_delta (y(1) = y(0) + delta) the imputed control outcomes are y - delta w, and the null least-squares scores
// are linear in delta: r(delta) = M (y - delta w) = r0 - delta m, m = M w (r0 and m mapped to units as the class's
// hook maps them). With the reference allocations W (n x B, the same columns for every delta) the observed-minus-draw
// statistic is D_b(delta) = (w - w_b)' r(delta) = c_b - delta d_b, c_b = (w - w_b)' r0, d_b = (w - w_b)' m. The tail
// counts are ge(delta) = #{b : D_b <= 0} (draws at or above the observed statistic) and le(delta) = #{b : D_b >= 0},
// a tie (D_b = 0) counted in both, and the two-sided p-value is min(1, 2 (1 + min(ge, le)) / (1 + B)), the package's
// convention (DECISION-v1.2.0-TODO-207). Each draw with d_b != 0 changes tails once, at delta_b = c_b / d_b, so p is a
// step function of delta: this sweeps the sorted crossing points once (O(B log B)) and returns the exact acceptance
// set {delta : p(delta) >= alpha} as its connected components (closed; a crossing point is accepted whenever a
// neighbouring open piece is, since its draw counts in both tails there) and their hull [lower, upper] (-Inf / Inf
// when the set is unbounded). Ties are exact at the crossing points; a draw is constant in delta when
// |d_b| <= 64 eps n max|m| (rounding of the two dot products), and a constant draw is a tie when
// |c_b| <= tie_rel_tol * max(|w' r0|, max_b |w_b' r0|) (the shared tie tolerance's scale at delta = 0).
edi::ResultMap rand_score_linear_ci_internal(const Eigen::Ref<const Eigen::VectorXd>& r0,
                                             const Eigen::Ref<const Eigen::VectorXd>& m,
                                             const Eigen::Ref<const Eigen::VectorXd>& w,
                                             const Eigen::Ref<const Eigen::MatrixXd>& W,
                                             double alpha,
                                             double tie_rel_tol) {
    const int n = static_cast<int>(r0.size());
    const int B = static_cast<int>(W.cols());
    if (m.size() != n || w.size() != n || W.rows() != n)
        throw std::invalid_argument("rand_score_linear_ci: r0, m, w and the rows of W must have the same length");
    if (B < 1) throw std::invalid_argument("rand_score_linear_ci: W needs at least one column");
    if (!(alpha > 0.0 && alpha < 1.0)) throw std::invalid_argument("rand_score_linear_ci: alpha must be in (0, 1)");
    if (!r0.allFinite() || !m.allFinite() || !w.allFinite() || !W.allFinite())
        throw std::invalid_argument("rand_score_linear_ci: r0, m, w and W must be finite");
    const Eigen::VectorXd t0 = W.transpose() * r0;
    const Eigen::VectorXd s0 = W.transpose() * m;
    const double t_obs = w.dot(r0);
    const double s_obs = w.dot(m);
    const Eigen::VectorXd c = (-t0).array() + t_obs;
    const Eigen::VectorXd d = (-s0).array() + s_obs;
    const double eps_d = 64.0 * std::numeric_limits<double>::epsilon() * std::max(1, n) *
        std::max(m.cwiseAbs().maxCoeff(), std::numeric_limits<double>::min());
    const double tol_c = tie_rel_tol * std::max(std::abs(t_obs), t0.cwiseAbs().maxCoeff());
    const double Bd = static_cast<double>(B);
    auto accept = [&](long ge, long le) {
        const double p = std::min(1.0, 2.0 * (1.0 + static_cast<double>(std::min(ge, le))) / (1.0 + Bd));
        return p >= alpha;
    };
    long ge = 0, le = 0;
    std::vector<std::pair<double, int>> events;  // (crossing point, +1 for d_b > 0, -1 for d_b < 0)
    events.reserve(B);
    int n_constant = 0;
    for (int b = 0; b < B; ++b) {
        if (std::abs(d[b]) <= eps_d) {
            ++n_constant;
            if (c[b] <= tol_c) ++ge;
            if (c[b] >= -tol_c) ++le;
        } else if (d[b] > 0.0) {
            ++le;  // D_b = c_b - delta d_b >= 0 for delta <= c_b / d_b
            events.emplace_back(c[b] / d[b], 1);
        } else {
            ++ge;  // D_b <= 0 for delta <= c_b / d_b
            events.emplace_back(c[b] / d[b], -1);
        }
    }
    std::sort(events.begin(), events.end());
    // The pieces in order: open (-inf, x1), {x1}, (x1, x2), ..., {xK}, (xK, inf). Each accepted piece extends the
    // current component; a rejected piece closes it.
    std::vector<double> comp_lo, comp_hi;
    bool open = false;
    double cur_lo = 0.0, last_hi = 0.0;
    const double inf = std::numeric_limits<double>::infinity();
    auto visit = [&](bool acc, double lo, double hi) {
        if (acc) {
            if (!open) { open = true; cur_lo = lo; }
            last_hi = hi;
        } else if (open) {
            comp_lo.push_back(cur_lo);
            comp_hi.push_back(last_hi);
            open = false;
        }
    };
    double prev = -inf;
    size_t k = 0;
    while (k < events.size()) {
        const double x = events[k].first;
        long a_pos = 0, a_neg = 0;
        while (k < events.size() && events[k].first == x) {
            if (events[k].second > 0) ++a_pos; else ++a_neg;
            ++k;
        }
        visit(accept(ge, le), prev, x);             // the open piece (prev, x)
        visit(accept(ge + a_pos, le + a_neg), x, x); // the point x: entering draws tie
        ge += a_pos - a_neg;
        le += a_neg - a_pos;
        prev = x;
    }
    visit(accept(ge, le), prev, inf);
    if (open) { comp_lo.push_back(cur_lo); comp_hi.push_back(last_hi); }
    const int K = static_cast<int>(comp_lo.size());
    const double nan = std::numeric_limits<double>::quiet_NaN();
    Eigen::VectorXd lo_v(K), hi_v(K);
    for (int j = 0; j < K; ++j) { lo_v[j] = comp_lo[j]; hi_v[j] = comp_hi[j]; }
    return edi::ResultMap()
        .set("lower", K > 0 ? comp_lo.front() : nan)
        .set("upper", K > 0 ? comp_hi.back() : nan)
        .set("n_components", K)
        .set("component_lower", lo_v)
        .set("component_upper", hi_v)
        .set("n_breakpoints", static_cast<int>(events.size()))
        .set("n_constant_draws", n_constant)
        .set("t_obs", t_obs)
        .set("slope_obs", s_obs);
}

#ifndef EDI_CORE_ONLY
// v1.1.0-TODO-300: thin wrapper of quantile_null_rank_scores_internal(). `residuals` are the null quantile fit's
// residuals on X_null (the design without the treatment column) at quantile tau.
// [[Rcpp::export]]
List quantile_null_rank_scores_cpp(const Rcpp::NumericMatrix& X_null, const Rcpp::NumericVector& residuals, double tau,
                                   double tol = 1e-10) {
    Eigen::Map<const Eigen::MatrixXd> map_X(X_null.begin(), X_null.rows(), X_null.cols());
    Eigen::Map<const Eigen::VectorXd> map_e(residuals.begin(), residuals.size());
    edi::ResultMap res;
    try {
        res = quantile_null_rank_scores_internal(map_X, map_e, tau, tol);
    } catch (const std::exception& e) {
        Rcpp::stop(e.what());
    }
    return edi::to_rcpp_list(res);
}

// v1.1.0-TODO-300: thin wrapper of kk_stacked_null_design_internal(). Returns list(X, y, unit_a, unit_b, m,
// n_reservoir) with unit_a / unit_b 1-based (unit_b = 0 on reservoir rows).
// [[Rcpp::export]]
List kk_stacked_null_design_cpp(const Rcpp::NumericVector& y, const Rcpp::NumericMatrix& X,
                                const Rcpp::IntegerVector& pair_id) {
    Eigen::Map<const Eigen::VectorXd> map_y(y.begin(), y.size());
    Eigen::Map<const Eigen::MatrixXd> map_X(X.begin(), X.rows(), X.cols());
    Eigen::Map<const Eigen::VectorXi> map_id(pair_id.begin(), pair_id.size());
    KKStackedNullDesign d;
    try {
        d = kk_stacked_null_design_internal(map_y, map_X, map_id);
    } catch (const std::exception& e) {
        Rcpp::stop(e.what());
    }
    Rcpp::IntegerVector ua(d.unit_a.size()), ub(d.unit_b.size());
    for (size_t k = 0; k < d.unit_a.size(); ++k) {
        ua[k] = d.unit_a[k] + 1;
        ub[k] = d.unit_b[k] + 1;
    }
    return Rcpp::List::create(
        Rcpp::Named("X") = Rcpp::wrap(d.X),
        Rcpp::Named("y") = Rcpp::wrap(d.y),
        Rcpp::Named("unit_a") = ua,
        Rcpp::Named("unit_b") = ub,
        Rcpp::Named("m") = d.m,
        Rcpp::Named("n_reservoir") = d.n_reservoir);
}

// v1.1.0-TODO-300: thin wrapper of kk_stacked_row_scores_to_units_internal(); unit_a / unit_b 1-based as
// kk_stacked_null_design_cpp() returns them.
// [[Rcpp::export]]
Rcpp::NumericVector kk_stacked_row_scores_to_units_cpp(const Rcpp::NumericVector& row_scores,
                                                       const Rcpp::IntegerVector& unit_a,
                                                       const Rcpp::IntegerVector& unit_b, int n) {
    std::vector<int> ua(unit_a.size()), ub(unit_b.size());
    for (R_xlen_t k = 0; k < unit_a.size(); ++k) ua[k] = unit_a[k] - 1;
    for (R_xlen_t k = 0; k < unit_b.size(); ++k) ub[k] = unit_b[k] - 1;
    Eigen::Map<const Eigen::VectorXd> map_r(row_scores.begin(), row_scores.size());
    Eigen::VectorXd out;
    try {
        out = kk_stacked_row_scores_to_units_internal(map_r, ua, ub, n);
    } catch (const std::exception& e) {
        Rcpp::stop(e.what());
    }
    return Rcpp::wrap(out);
}

// v1.1.0-TODO-300 (plan TODO-13): thin wrapper of rand_score_linear_ci_internal(). W: the reference allocations
// (n x B), the same for every delta. Returns list(lower, upper, n_components, component_lower, component_upper,
// n_breakpoints, n_constant_draws, t_obs, slope_obs).
// [[Rcpp::export]]
List rand_score_linear_ci_cpp(const Rcpp::NumericVector& r0, const Rcpp::NumericVector& m, const Rcpp::NumericVector& w,
                              const Rcpp::NumericMatrix& W, double alpha, double tie_rel_tol = 1.4901161193847656e-08) {
    Eigen::Map<const Eigen::VectorXd> map_r0(r0.begin(), r0.size());
    Eigen::Map<const Eigen::VectorXd> map_m(m.begin(), m.size());
    Eigen::Map<const Eigen::VectorXd> map_w(w.begin(), w.size());
    Eigen::Map<const Eigen::MatrixXd> map_W(W.begin(), W.rows(), W.cols());
    edi::ResultMap res;
    try {
        res = rand_score_linear_ci_internal(map_r0, map_m, map_w, map_W, alpha, tie_rel_tol);
    } catch (const std::exception& e) {
        Rcpp::stop(e.what());
    }
    return edi::to_rcpp_list(res);
}
#endif // EDI_CORE_ONLY
