#ifdef EDI_CORE_ONLY
#include <Eigen/Dense>
#include "na_real_core.h"
inline bool R_IsNA(double x) { return std::isnan(x); }
#else
#include <RcppEigen.h>
#ifdef _OPENMP
#include <omp.h>
#endif
#endif
// EDI_KERNEL_NUM_THREADS() for the OpenMP pragma below; every other kernel
// gets it transitively via _helper_functions_core.h, which this file does
// not include.
#include "omp_policy.h"
#include "survival_km.h"
#include "edi_distributions.h"
#include <algorithm> // for std::sort
#include <cmath>
#include <limits>
#include <stdexcept> // for std::invalid_argument (NA/NaN event-time guard)
#include <string>
#include <vector>

#ifndef EDI_CORE_ONLY
using namespace Rcpp;
#endif
using namespace Eigen;

// File-local struct and helper for the parallel BRT kernel.
// Avoids all Rcpp wrap/unwrap in the per-draw inner loop so OpenMP can be used safely.
namespace {

enum class SurvivalStat { Median, RestrictedMean };

SurvivalStat parse_survival_stat(const std::string& requested_stat) {
    if (requested_stat == "median") return SurvivalStat::Median;
    if (requested_stat == "restricted_mean") return SurvivalStat::RestrictedMean;
    throw std::invalid_argument("requested_stat must be 'median' or 'restricted_mean'.");
}

struct SurvEntry { double time; int status; };

// NA/NaN guard for event-time inputs. Every KM group-walk in this file scans
// sorted times with `while (time[j] == current_time)`; a NaN time makes that
// comparison false even for j == i, so the outer loop's `i = j` never
// advances -- an infinite, uninterruptible (no R checkpoints) hang. NaN also
// breaks std::sort's strict-weak-ordering precondition (UB). Callers must
// therefore reject NaN input up front: the Rcpp entry points stop() with a
// clear message, and the OpenMP-safe inline kernel returns NA_REAL (throwing
// inside a parallel region is not an option). First hit in the wild: the
// slow-path bootstrap machinery fed the design's raw NA-for-censored `y`
// into the KM median kernel (fix_inference_hierarchy.md, Follow-Ups,
// "NA-y subset-clone bootstrap hang", 2026-08-17).
inline bool any_nan_time(const double* x, int n) {
    for (int i = 0; i < n; ++i) if (std::isnan(x[i])) return true;
    return false;
}

// Compute KM median or RMST for one sorted group; utimes/sprobs are reused across calls.
inline double rmst_from_km(const std::vector<double>& times,
                           const std::vector<double>& survival_probs,
                           double tau) {
    double rmst = 0.0;
    for (size_t i = 0; i < times.size() && times[i] < tau; ++i) {
        const double interval_end = (i + 1 < times.size())
            ? std::min(times[i + 1], tau)
            : tau;
        rmst += survival_probs[i] * (interval_end - times[i]);
    }
    return rmst;
}

inline double km_stat_inline(SurvEntry* grp, int ng, bool do_rmst,
                              std::vector<double>& utimes, std::vector<double>& sprobs,
                              double rmst_tau = NA_REAL) {
    if (ng == 0) return NA_REAL;
    for (int i = 0; i < ng; ++i) if (std::isnan(grp[i].time)) return NA_REAL;
    std::sort(grp, grp + ng, [](const SurvEntry& a, const SurvEntry& b){ return a.time < b.time; });
    utimes.clear(); sprobs.clear();
    utimes.push_back(0.0); sprobs.push_back(1.0);
    double sp = 1.0;
    for (int i = 0; i < ng; ) {
        double ct = grp[i].time;
        int ar = ng - i, ev = 0, j = i;
        while (j < ng && grp[j].time == ct) { if (grp[j].status == 1) ev++; j++; }
        if (ev > 0) { sp *= 1.0 - (double)ev / ar; utimes.push_back(ct); sprobs.push_back(sp); }
        i = j;
    }
    if (!do_rmst) {
        // survival::quantile.survfit's median conventions (edi_km::km_step_quantile):
        // the first time S(t) <= 0.5 + tol; when S sits at 0.5 (within tol) over a
        // stretch, the midpoint of the stretch, which ends at the next event time or,
        // when no event follows, at the last observed time grp[ng - 1].time.
        const double q = edi_km::km_step_quantile(utimes, sprobs, 0.5, grp[ng - 1].time);
        return std::isnan(q) ? NA_REAL : q;
    } else {
        const double tau = std::isfinite(rmst_tau)
            ? std::min(rmst_tau, grp[ng - 1].time)
            : grp[ng - 1].time;
        return rmst_from_km(utimes, sprobs, tau);
    }
}

} // namespace

// Portable (EDI_CORE_ONLY-safe) sibling of get_survival_stat_for_group
// below: identical KM-median/RMST algorithm, just Eigen::Ref inputs instead
// of SEXP, so a separate Python binding translation unit can call it
// (and get_survival_stat_diff_result below, in the same TU, avoiding that
// function's wrap()/SEXP round-trip through get_survival_stat_for_group).
static double get_survival_stat_for_group_result_at_tau(
        const Eigen::Ref<const Eigen::VectorXd>& y,
        const Eigen::Ref<const Eigen::VectorXi>& dead,
        SurvivalStat stat,
        double rmst_tau) {
    int n = static_cast<int>(y.size());
    if (n == 0) return NA_REAL;
    // See any_nan_time() above: NaN times hang the group walk and break the
    // sort. Portable (EDI_CORE_ONLY-safe) function, so throw a std::exception
    // rather than Rcpp::stop; Rcpp converts it to an R error at the .Call
    // boundary and pybind11 translates it for the Python TU.
    if (any_nan_time(y.data(), n)) {
        throw std::invalid_argument(
            "get_survival_stat_for_group_result: y contains NA/NaN event times; "
            "survival kernels require finite (effective) times -- resolve censored "
            "subjects to their censoring time (Design$get_effective_time()) first.");
    }

    struct Subject { double time; int status; };
    std::vector<Subject> subjects(n);
    for (int i = 0; i < n; ++i) subjects[i] = {y[i], dead[i]};
    std::sort(subjects.begin(), subjects.end(), [](const Subject& a, const Subject& b) {
        return a.time < b.time;
    });

    double survival_prob = 1.0;
    std::vector<double> unique_times;
    std::vector<double> survival_probs;
    unique_times.push_back(0.0);
    survival_probs.push_back(1.0);

    for (int i = 0; i < n; ) {
        double current_time = subjects[i].time;
        int at_risk_at_time = n - i;
        int event_count_at_time = 0;

        int j = i;
        while (j < n && subjects[j].time == current_time) {
            if (subjects[j].status == 1) event_count_at_time++;
            j++;
        }

        if (event_count_at_time > 0) {
            survival_prob *= (1.0 - (double)event_count_at_time / at_risk_at_time);
            unique_times.push_back(current_time);
            survival_probs.push_back(survival_prob);
        }

        i = j;
    }

    if (stat == SurvivalStat::Median) {
        // survival::quantile.survfit's conventions; see km_stat_inline().
        const double q = edi_km::km_step_quantile(unique_times, survival_probs, 0.5, subjects.back().time);
        return std::isnan(q) ? NA_REAL : q;
    }

    const double tau = std::isfinite(rmst_tau)
        ? std::min(rmst_tau, subjects.back().time)
        : subjects.back().time;
    return rmst_from_km(unique_times, survival_probs, tau);
}

double get_survival_stat_for_group_result(const Eigen::Ref<const Eigen::VectorXd>& y,
                                          const Eigen::Ref<const Eigen::VectorXi>& dead,
                                          const std::string& requested_stat) {
    return get_survival_stat_for_group_result_at_tau(y, dead, parse_survival_stat(requested_stat), NA_REAL);
}

// Portable (EDI_CORE_ONLY-safe) sibling of get_survival_stat_diff below.
double get_survival_stat_diff_result(const Eigen::Ref<const Eigen::VectorXd>& y,
                                     const Eigen::Ref<const Eigen::VectorXi>& dead,
                                     const Eigen::Ref<const Eigen::VectorXi>& w,
                                     const std::string& requested_stat) {
    const SurvivalStat stat = parse_survival_stat(requested_stat);
    std::vector<double> y_control_std, y_treatment_std;
    std::vector<int> dead_control_std, dead_treatment_std;
    for (int i = 0; i < w.size(); ++i) {
        if (w[i] == 0) {
            y_control_std.push_back(y[i]);
            dead_control_std.push_back(dead[i]);
        } else {
            y_treatment_std.push_back(y[i]);
            dead_treatment_std.push_back(dead[i]);
        }
    }

    Eigen::Map<const Eigen::VectorXd> y_control(y_control_std.data(), y_control_std.size());
    Eigen::Map<const Eigen::VectorXi> dead_control(dead_control_std.data(), dead_control_std.size());
    Eigen::Map<const Eigen::VectorXd> y_treatment(y_treatment_std.data(), y_treatment_std.size());
    Eigen::Map<const Eigen::VectorXi> dead_treatment(dead_treatment_std.data(), dead_treatment_std.size());

    double shared_tau = NA_REAL;
    if (stat == SurvivalStat::RestrictedMean && !y_control_std.empty() && !y_treatment_std.empty()) {
        shared_tau = std::min(
            *std::max_element(y_control_std.begin(), y_control_std.end()),
            *std::max_element(y_treatment_std.begin(), y_treatment_std.end()));
    }
    double stat_control = get_survival_stat_for_group_result_at_tau(
        y_control, dead_control, stat, shared_tau);
    double stat_treatment = get_survival_stat_for_group_result_at_tau(
        y_treatment, dead_treatment, stat, shared_tau);

    if (R_IsNA(stat_treatment) || R_IsNA(stat_control)) return NA_REAL;
    return stat_treatment - stat_control;
}

#ifndef EDI_CORE_ONLY
//' Calculates the median or restricted mean survival time for a single group
//'
//' @param y Numeric vector of survival times.
//' @param dead Integer vector of event indicators (1=event, 0=censored).
//' @param requested_stat A string, either "median" or "restricted_mean".
//' @return The calculated statistic.
//' @keywords internal
// [[Rcpp::export]]
double get_survival_stat_for_group(SEXP y, SEXP dead, std::string requested_stat) {
    const SurvivalStat stat = parse_survival_stat(requested_stat);
	IntegerVector dead_r_coerced(dead); Eigen::Map<const Eigen::VectorXi> dead_vec_coerced(dead_r_coerced.begin(), dead_r_coerced.size());
	NumericVector y_r_coerced(y); Eigen::Map<const Eigen::VectorXd> y_vec_coerced(y_r_coerced.begin(), y_r_coerced.size());


    

    
    // Combine y_vec_coerced and dead_vec_coerced into a data frame-like structure for sorting
    int n = y_vec_coerced.size();
    if (n == 0) {
        return NA_REAL;
    }
    if (any_nan_time(y_vec_coerced.data(), n)) {
        Rcpp::stop("get_survival_stat_for_group: y contains NA/NaN event times; "
                   "survival kernels require finite (effective) times.");
    }

    struct Subject {
        double time;
        int status;
    };

    std::vector<Subject> subjects(n);
    for (int i = 0; i < n; ++i) {
        subjects[i] = {y_vec_coerced[i], dead_vec_coerced[i]};
    }

    // Sort subjects by time
    std::sort(subjects.begin(), subjects.end(), [](const Subject& a, const Subject& b) {
        return a.time < b.time;
    });

    // Calculate Kaplan-Meier survival probability
    double survival_prob = 1.0;
    std::vector<double> unique_times;
    std::vector<double> survival_probs;

    unique_times.push_back(0.0);
    survival_probs.push_back(1.0);

    double last_unique_time = -1.0;
    int at_risk = n;
    int event_count_at_time = 0;
    int at_risk_at_time = n;

    for (int i = 0; i < n; ) {
        double current_time = subjects[i].time;
        at_risk_at_time = n - i;
        event_count_at_time = 0;

        int j = i;
        while (j < n && subjects[j].time == current_time) {
            if (subjects[j].status == 1) {
                event_count_at_time++;
            }
            j++;
        }

        if (event_count_at_time > 0) {
            survival_prob *= (1.0 - (double)event_count_at_time / at_risk_at_time);
            unique_times.push_back(current_time);
            survival_probs.push_back(survival_prob);
        }

        i = j;
    }

    if (stat == SurvivalStat::Median) {
        // survival::quantile.survfit's conventions; see km_stat_inline(). NA when
        // the curve never reaches 0.5.
        const double q = edi_km::km_step_quantile(unique_times, survival_probs, 0.5, subjects.back().time);
        return std::isnan(q) ? NA_REAL : q;
    }

    return rmst_from_km(unique_times, survival_probs, subjects.back().time);
}


//' Calculates the difference in a survival statistic (median or restricted mean)
//' between two groups (treatment vs control)
//'
//' @param y Numeric vector of survival times.
//' @param dead Integer vector of event indicators (1=event, 0=censored).
//' @param w Integer vector of treatment assignments (1=treatment, 0=control).
//' @param requested_stat A string, either "median" or "restricted_mean".
//' @return The difference in the statistic (treatment - control).
//' @keywords internal
// [[Rcpp::export]]
double get_survival_stat_diff(SEXP y, SEXP dead, SEXP w, std::string requested_stat) {
    const SurvivalStat stat = parse_survival_stat(requested_stat);
	IntegerVector dead_r_coerced(dead); Eigen::Map<const Eigen::VectorXi> dead_vec_coerced(dead_r_coerced.begin(), dead_r_coerced.size());
	IntegerVector w_r_coerced(w); Eigen::Map<const Eigen::VectorXi> w_vec_coerced(w_r_coerced.begin(), w_r_coerced.size());
	NumericVector y_r_coerced(y); Eigen::Map<const Eigen::VectorXd> y_vec_coerced(y_r_coerced.begin(), y_r_coerced.size());


    

    

    
    if (any_nan_time(y_vec_coerced.data(), (int)y_vec_coerced.size())) {
        Rcpp::stop("get_survival_stat_diff: y contains NA/NaN event times; "
                   "survival kernels require finite (effective) times.");
    }
    std::vector<int> control_indices_std, treatment_indices_std;
    for (int i = 0; i < w_vec_coerced.size(); ++i) {
        if (w_vec_coerced[i] == 0) {
            control_indices_std.push_back(i);
        } else {
            treatment_indices_std.push_back(i);
        }
    }

    std::vector<double> y_control_std, y_treatment_std;
    std::vector<int> dead_control_std, dead_treatment_std;

    for (int idx : control_indices_std) {
        y_control_std.push_back(y_vec_coerced[idx]);
        dead_control_std.push_back(dead_vec_coerced[idx]);
    }
    for (int idx : treatment_indices_std) {
        y_treatment_std.push_back(y_vec_coerced[idx]);
        dead_treatment_std.push_back(dead_vec_coerced[idx]);
    }

    double shared_tau = NA_REAL;
    if (stat == SurvivalStat::RestrictedMean && !y_control_std.empty() && !y_treatment_std.empty()) {
        shared_tau = std::min(
            *std::max_element(y_control_std.begin(), y_control_std.end()),
            *std::max_element(y_treatment_std.begin(), y_treatment_std.end()));
    }
    double stat_control = get_survival_stat_for_group_result_at_tau(
        Eigen::Map<const Eigen::VectorXd>(y_control_std.data(), y_control_std.size()),
        Eigen::Map<const Eigen::VectorXi>(dead_control_std.data(), dead_control_std.size()),
        stat, shared_tau);
    double stat_treatment = get_survival_stat_for_group_result_at_tau(
        Eigen::Map<const Eigen::VectorXd>(y_treatment_std.data(), y_treatment_std.size()),
        Eigen::Map<const Eigen::VectorXi>(dead_treatment_std.data(), dead_treatment_std.size()),
        stat, shared_tau);

    if (R_IsNA(stat_treatment) || R_IsNA(stat_control)) {
        return NA_REAL;
    }

    return stat_treatment - stat_control;
}


// Calculates standard variance using the formula from Uno et al
//
// \eqn{Var(RMST) = \sum_j A(t_j)^2 d_j / (n_j (n_j - d_j))}
// where \eqn{A(t_j) = \int_{t_j}^{\tau} S(u) du} is the remaining area under the KM
// curve from event time \eqn{t_j} to the last observation \eqn{\tau}.
// Here \eqn{d_j} is the number of events at \eqn{t_j}, and \eqn{n_j}
// is the number at risk just before \eqn{t_j}.
// Terms where n_j == d_j are omitted: S drops to 0 there, so A(t_j) = 0 and the
// contribution is 0 in the limit regardless of the undefined Greenwood denominator.
//
// @param y Numeric vector of survival times.
// @param dead Integer vector of event indicators (1=event, 0=censored).
// @return The standard error of the restricted mean.
// @keywords internal
static double get_restricted_mean_se_for_group_at_tau(SEXP y, SEXP dead, double rmst_tau) {
	IntegerVector dead_r_coerced(dead); Eigen::Map<const Eigen::VectorXi> dead_vec_coerced(dead_r_coerced.begin(), dead_r_coerced.size());
	NumericVector y_r_coerced(y); Eigen::Map<const Eigen::VectorXd> y_vec_coerced(y_r_coerced.begin(), y_r_coerced.size());


    

    
    int n = y_vec_coerced.size();
    if (n == 0) return NA_REAL;
    if (any_nan_time(y_vec_coerced.data(), n)) {
        Rcpp::stop("get_restricted_mean_se_for_group: y contains NA/NaN event times; "
                   "survival kernels require finite (effective) times.");
    }

    struct Subject { double time; int status; };
    std::vector<Subject> subjects(n);
    for (int i = 0; i < n; ++i) subjects[i] = {y_vec_coerced[i], dead_vec_coerced[i]};
    std::sort(subjects.begin(), subjects.end(), [](const Subject& a, const Subject& b) {
        return a.time < b.time;
    });

    const double tau = std::isfinite(rmst_tau)
        ? std::min(rmst_tau, subjects.back().time)
        : subjects.back().time;

    // Build KM event table: one entry per unique event time
    struct EventInfo { double time; double S_after; int n_j; int d_j; };
    std::vector<EventInfo> events;
    double S = 1.0;
    for (int i = 0; i < n; ) {
        double t = subjects[i].time;
        int n_at_risk = n - i;
        int d = 0;
        int j = i;
        while (j < n && subjects[j].time == t) {
            if (subjects[j].status == 1) d++;
            j++;
        }
        if (d > 0 && t < tau) {
            S *= (1.0 - (double)d / n_at_risk);
            events.push_back({t, S, n_at_risk, d});
        }
        i = j;
    }

    int K = (int)events.size();
    if (K == 0) return 0.0;  // no events: RMST equals tau with zero variance

    // Compute A(t_j) = integral_{t_j}^{tau} S(u) du via suffix sums.
    // S(u) = events[k].S_after for u in [events[k].time, events[k+1].time);
    // the final interval extends to tau.
    std::vector<double> A(K);
    A[K - 1] = events[K - 1].S_after * (tau - events[K - 1].time);
    for (int k = K - 2; k >= 0; --k) {
        A[k] = A[k + 1] + events[k].S_after * (events[k + 1].time - events[k].time);
    }

    // Var(RMST) = sum_j A(t_j)^2 * d_j / (n_j * (n_j - d_j)), skipping n_j == d_j
    double rmst_var = 0.0;
    for (int k = 0; k < K; ++k) {
        int nj = events[k].n_j;
        int dj = events[k].d_j;
        if (nj > dj) {
            rmst_var += A[k] * A[k] * (double)dj / ((double)nj * (nj - dj));
        }
    }

    return sqrt(rmst_var);
}

// [[Rcpp::export]]
double get_restricted_mean_se_for_group(SEXP y, SEXP dead) {
    return get_restricted_mean_se_for_group_at_tau(y, dead, NA_REAL);
}

//' Calculates the standard error of the difference in restricted mean survival times
//'
//' @param y Numeric vector of survival times.
//' @param dead Integer vector of event indicators (1=event, 0=censored).
//' @param w Integer vector of treatment assignments (1=treatment, 0=control).
//' @return The standard error of the difference.
//' @keywords internal
// [[Rcpp::export]]
double get_restricted_mean_se_diff(SEXP y, SEXP dead, SEXP w) {
	IntegerVector dead_r_coerced(dead); Eigen::Map<const Eigen::VectorXi> dead_vec_coerced(dead_r_coerced.begin(), dead_r_coerced.size());
	IntegerVector w_r_coerced(w); Eigen::Map<const Eigen::VectorXi> w_vec_coerced(w_r_coerced.begin(), w_r_coerced.size());
	NumericVector y_r_coerced(y); Eigen::Map<const Eigen::VectorXd> y_vec_coerced(y_r_coerced.begin(), y_r_coerced.size());


    

    

    
    std::vector<int> control_indices_std, treatment_indices_std;
    for (int i = 0; i < w_vec_coerced.size(); ++i) {
        if (w_vec_coerced[i] == 0) {
            control_indices_std.push_back(i);
        } else {
            treatment_indices_std.push_back(i);
        }
    }

    std::vector<double> y_control_std, y_treatment_std;
    std::vector<int> dead_control_std, dead_treatment_std;

    for (int idx : control_indices_std) {
        y_control_std.push_back(y_vec_coerced[idx]);
        dead_control_std.push_back(dead_vec_coerced[idx]);
    }
    for (int idx : treatment_indices_std) {
        y_treatment_std.push_back(y_vec_coerced[idx]);
        dead_treatment_std.push_back(dead_vec_coerced[idx]);
    }

    if (y_control_std.empty() || y_treatment_std.empty()) return NA_REAL;
    const double shared_tau = std::min(
        *std::max_element(y_control_std.begin(), y_control_std.end()),
        *std::max_element(y_treatment_std.begin(), y_treatment_std.end()));
    // Name each wrapped vector so it stays protected while the next one allocates.
    NumericVector y_control_r = wrap(y_control_std);
    IntegerVector dead_control_r = wrap(dead_control_std);
    NumericVector y_treatment_r = wrap(y_treatment_std);
    IntegerVector dead_treatment_r = wrap(dead_treatment_std);
    double se_control = get_restricted_mean_se_for_group_at_tau(
        y_control_r, dead_control_r, shared_tau);
    double se_treatment = get_restricted_mean_se_for_group_at_tau(
        y_treatment_r, dead_treatment_r, shared_tau);

    if (R_IsNA(se_treatment) || R_IsNA(se_control)) {
        return NA_REAL;
    }

    return sqrt(pow(se_treatment, 2.0) + pow(se_control, 2.0));
}


//' Parallel BRT kernel for KM-diff (median) and RMST-diff
//'
//' Each replicate resamples rows i_mat(.,b) and pairs them with assignment w_mat(.,b).
//' Sharp-null shift is multiplicative on treated times (exp(delta)). Uses an inline
//' pure-C++ KM calculator — no R objects inside the loop, so OpenMP is safe.
//' @param y0 Numeric vector of (effective) survival times; must not contain
//'   \code{NA}/\code{NaN}.
//' @param dead Integer vector of event indicators (1 = event, 0 = censored), same
//'   length as \code{y0}.
//' @param i_mat Integer matrix (n x nsim) of 1-based row indices into \code{y0}/\code{dead}:
//'   column \code{b} is the resample for replicate \code{b}.
//' @param w_mat Integer matrix (n x nsim) of 0/1 treatment assignments, paired by
//'   position with the rows of \code{i_mat}.
//' @param delta Null shift on the log-time scale: treated times are multiplied by
//'   \code{exp(delta)}.
//' @param do_rmst TRUE for RMST-diff, FALSE for median (KM-diff).
//' @param noise_mat Optional numeric matrix (n x nsim) added to the resampled times;
//'   \code{NULL} or a zero-length matrix means no noise.
//' @param num_cores Number of OpenMP threads.
//' @param rmst_tau Optional user RMST horizon. \code{NA} (default) keeps the
//'   shared horizon \code{min(arm maxima)}; a finite value uses
//'   \code{min(rmst_tau, arm maxima)} (equivalent to right-truncating at tau).
//'   Ignored when \code{do_rmst} is FALSE.
//' @return Numeric vector of length \code{ncol(i_mat)}: per replicate, the treated
//'   minus control KM median (or RMST), \code{NA} when an arm is empty or either
//'   statistic is not finite.
//' @keywords internal
// [[Rcpp::export]]
NumericVector compute_survival_stat_diff_rand_bootstrap_parallel_cpp(
    const NumericVector& y0,
    const IntegerVector& dead,
    const IntegerMatrix& i_mat,
    const IntegerMatrix& w_mat,
    double delta,
    bool do_rmst,
    Rcpp::Nullable<Rcpp::NumericMatrix> noise_mat,
    int num_cores,
    double rmst_tau = NA_REAL) {

  const int n = i_mat.nrow();
  const int nsim = i_mat.ncol();
  // Guard before the parallel region (throwing inside OpenMP is not allowed);
  // km_stat_inline's own NaN check is the per-replicate backstop for
  // NaN introduced via noise_mat.
  if (any_nan_time(y0.begin(), (int)y0.size())) {
    Rcpp::stop("compute_survival_stat_diff_rand_bootstrap_parallel_cpp: y0 contains "
               "NA/NaN event times; survival kernels require finite (effective) times.");
  }
  if (do_rmst && std::isfinite(rmst_tau) && rmst_tau <= 0.0) {
    Rcpp::stop("compute_survival_stat_diff_rand_bootstrap_parallel_cpp: rmst_tau must be positive.");
  }
  std::vector<double> results_vec(nsim, NA_REAL);
  const double* y0_ptr = y0.begin();
  const int* dead_ptr = dead.begin();
  const int* i_ptr = i_mat.begin();
  const int* w_ptr = w_mat.begin();
  double* res_ptr = results_vec.data();
  const double mult = std::exp(delta);

  // An empty (0-length) matrix, e.g. matrix(0, 0, 0), is Nullable::isNotNull() == TRUE
  // but has no data: treat it as absent so noise_ptr[b * n + i] is never read OOB.
  NumericMatrix noise_m;
  if (noise_mat.isNotNull()) noise_m = NumericMatrix(noise_mat);
  const bool has_noise = noise_m.size() > 0;
  const double* noise_ptr = has_noise ? noise_m.begin() : nullptr;

#pragma omp parallel if(EDI_KERNEL_NUM_THREADS(num_cores) > 1) num_threads(EDI_KERNEL_NUM_THREADS(num_cores))
  {
    // Per-thread reusable buffers: avoids heap allocation in the hot loop
    std::vector<SurvEntry> y_t(n), y_c(n);
    std::vector<double> utimes_t, utimes_c, sprobs_t, sprobs_c;
    utimes_t.reserve(n); sprobs_t.reserve(n);
    utimes_c.reserve(n); sprobs_c.reserve(n);

#pragma omp for schedule(dynamic)
    for (int b = 0; b < nsim; ++b) {
      const int* i_col = i_ptr + (size_t)b * n;
      const int* w_col = w_ptr + (size_t)b * n;
      int nt = 0, nc = 0;
      for (int i = 0; i < n; ++i) {
        const int row0 = i_col[i] - 1;  // i_mat is 1-based
        double yv = y0_ptr[row0];
        if (has_noise) yv += noise_ptr[(size_t)b * n + i];
        SurvEntry e;
        e.status = dead_ptr[row0];
        if (w_col[i] == 1) {
          e.time = (delta != 0.0) ? yv * mult : yv;
          y_t[nt++] = e;
        } else {
          e.time = yv;
          y_c[nc++] = e;
        }
      }
      if (nt == 0 || nc == 0) continue;
      double shared_tau = NA_REAL;
      if (do_rmst) {
        double max_t = y_t[0].time, max_c = y_c[0].time;
        for (int i = 1; i < nt; ++i) max_t = std::max(max_t, y_t[i].time);
        for (int i = 1; i < nc; ++i) max_c = std::max(max_c, y_c[i].time);
        shared_tau = std::min(max_t, max_c);
        // TODO-108: a user horizon can only shorten the shared horizon.
        if (std::isfinite(rmst_tau)) shared_tau = std::min(shared_tau, rmst_tau);
      }
      double stat_t = km_stat_inline(
        y_t.data(), nt, do_rmst, utimes_t, sprobs_t, shared_tau);
      double stat_c = km_stat_inline(
        y_c.data(), nc, do_rmst, utimes_c, sprobs_c, shared_tau);
      if (std::isfinite(stat_t) && std::isfinite(stat_c))
        res_ptr[b] = stat_t - stat_c;
    }
  }
  return wrap(results_vec);
}


// BRT variant of the KM survival-statistic difference (median or restricted mean):
// each replicate b resamples rows i_mat(., b) and pairs them with the fresh assignment
// w_mat(., b); the sharp-null shift is multiplicative on the treated times (delta on the
// log scale). Serial: the SEXP wrapper get_survival_stat_for_group allocates R objects, which is not
// thread-safe; the win over the R paths is eliminating per-replicate object duplication.
// [[Rcpp::export]]
NumericVector compute_survival_stat_diff_rand_bootstrap_serial_cpp(
    const NumericVector& y0,
    const IntegerVector& dead,
    const IntegerMatrix& i_mat,
    const IntegerMatrix& w_mat,
    double delta,
    std::string requested_stat) {

  const SurvivalStat stat = parse_survival_stat(requested_stat);
  const int n = i_mat.nrow();
  const int nsim = i_mat.ncol();
  if (any_nan_time(y0.begin(), (int)y0.size())) {
    Rcpp::stop("compute_survival_stat_diff_rand_bootstrap_serial_cpp: y0 contains "
               "NA/NaN event times; survival kernels require finite (effective) times.");
  }
  NumericVector results(nsim, NA_REAL);
  const double* y0_ptr = y0.begin();
  const int* dead_ptr = dead.begin();
  const int* i_ptr = i_mat.begin();
  const int* w_ptr = w_mat.begin();
  const double mult = std::exp(delta);

  std::vector<double> y_t, y_c;
  std::vector<int> d_t, d_c;

  for (int b = 0; b < nsim; ++b) {
    const int* i_col = i_ptr + (size_t)b * n;
    const int* w_col = w_ptr + (size_t)b * n;
    y_t.clear(); y_c.clear(); d_t.clear(); d_c.clear();
    for (int i = 0; i < n; ++i) {
      const int row0 = i_col[i] - 1; // i_mat is 1-based
      if (w_col[i] == 1) {
        y_t.push_back(delta != 0.0 ? y0_ptr[row0] * mult : y0_ptr[row0]);
        d_t.push_back(dead_ptr[row0]);
      } else {
        y_c.push_back(y0_ptr[row0]);
        d_c.push_back(dead_ptr[row0]);
      }
    }
    if (y_t.empty() || y_c.empty()) continue;
    double shared_tau = NA_REAL;
    if (stat == SurvivalStat::RestrictedMean) {
      shared_tau = std::min(
        *std::max_element(y_t.begin(), y_t.end()),
        *std::max_element(y_c.begin(), y_c.end()));
    }
    const double stat_t = get_survival_stat_for_group_result_at_tau(
      Eigen::Map<const Eigen::VectorXd>(y_t.data(), y_t.size()),
      Eigen::Map<const Eigen::VectorXi>(d_t.data(), d_t.size()),
      stat, shared_tau);
    const double stat_c = get_survival_stat_for_group_result_at_tau(
      Eigen::Map<const Eigen::VectorXd>(y_c.data(), y_c.size()),
      Eigen::Map<const Eigen::VectorXi>(d_c.data(), d_c.size()),
      stat, shared_tau);
    if (std::isfinite(stat_t) && std::isfinite(stat_c)) results[b] = stat_t - stat_c;
  }

  return results;
}
#endif // EDI_CORE_ONLY

#ifndef EDI_CORE_ONLY
// ---------------------------------------------------------------------------
// Native replacements for the survival::survfit() pieces the nonparametric
// survival classes used (Kaplan-Meier curve, Greenwood SE, Brookmeyer-Crowley
// median interval, restricted mean and variance, weighted KM statistics, the
// Breslow null martingale contrast). Algorithms: survival_km.h. Golden tests
// against survival: R/package_tests/testthat_bulk/test-native-kaplan-meier-*.R.
// ---------------------------------------------------------------------------
namespace {

void km_fit_from_r(const NumericVector& y, const IntegerVector& dead,
                   const Rcpp::Nullable<Rcpp::NumericVector>& weights,
                   edi_km::KMCurve& km, const char* who) {
  const int n = y.size();
  if (dead.size() != n) Rcpp::stop("%s: y and dead must have the same length.", who);
  if (any_nan_time(y.begin(), n)) {
    Rcpp::stop("%s: y contains NA/NaN event times; survival kernels require finite (effective) times.", who);
  }
  if (weights.isNotNull()) {
    NumericVector wt(weights);
    if (wt.size() != n) Rcpp::stop("%s: weights must have the same length as y.", who);
    for (int i = 0; i < n; ++i) {
      if (!std::isfinite(wt[i]) || wt[i] < 0.0) Rcpp::stop("%s: weights must be finite and non-negative.", who);
    }
    edi_km::km_fit(y.begin(), dead.begin(), wt.begin(), n, km);
  } else {
    edi_km::km_fit(y.begin(), dead.begin(), nullptr, n, km);
  }
}

double normal_quantile_for_level(double conf_level) {
  if (!(conf_level > 0.0 && conf_level < 1.0)) Rcpp::stop("conf_level must lie strictly between 0 and 1.");
  return edi_qnorm(1.0 - (1.0 - conf_level) / 2.0);
}

} // namespace

//' Kaplan-Meier curve (survfit() layout) with Greenwood standard errors
//'
//' @param y Numeric survival times (no NA).
//' @param dead Integer event indicators (1 = event, 0 = censored).
//' @param weights Optional non-negative case weights (\code{NULL} = all 1).
//' @return A list with \code{time}, \code{n_risk}, \code{n_event}, \code{n_censor},
//'   \code{surv} and \code{std_err} (Greenwood SE of log S; with non-integer weights
//'   survfit() reports an infinitesimal-jackknife SE instead).
//' @keywords internal
// [[Rcpp::export]]
List km_curve_cpp(const NumericVector& y, const IntegerVector& dead,
                  Rcpp::Nullable<Rcpp::NumericVector> weights = R_NilValue) {
  edi_km::KMCurve km;
  km_fit_from_r(y, dead, weights, km, "km_curve_cpp");
  return List::create(
    _["time"] = wrap(km.time), _["n_risk"] = wrap(km.n_risk),
    _["n_event"] = wrap(km.n_event), _["n_censor"] = wrap(km.n_censor),
    _["surv"] = wrap(km.surv), _["std_err"] = wrap(km.std_err));
}

//' Kaplan-Meier median and its Brookmeyer-Crowley interval (log band)
//'
//' Same values as \code{quantile(survfit(Surv(y, dead) ~ 1, conf.int = conf_level), 0.5)}.
//' @inheritParams km_curve_cpp
//' @param conf_level Confidence level of the interval.
//' @return Numeric vector \code{c(median, lower, upper)}; \code{NA} where not reached.
//' @keywords internal
// [[Rcpp::export]]
NumericVector km_median_ci_cpp(const NumericVector& y, const IntegerVector& dead,
                               Rcpp::Nullable<Rcpp::NumericVector> weights = R_NilValue,
                               double conf_level = 0.95) {
  const double z = normal_quantile_for_level(conf_level);
  edi_km::KMCurve km;
  km_fit_from_r(y, dead, weights, km, "km_median_ci_cpp");
  const edi_km::KMMedianCI r = edi_km::km_median_ci(km, z);
  NumericVector out = NumericVector::create(
    _["median"] = std::isnan(r.median) ? NA_REAL : r.median,
    _["lower"] = std::isnan(r.lower) ? NA_REAL : r.lower,
    _["upper"] = std::isnan(r.upper) ? NA_REAL : r.upper);
  return out;
}

//' Per-arm Kaplan-Meier medians and Brookmeyer-Crowley limits
//'
//' @param y,dead,w Times, event indicators and 0/1 arm labels (no NA).
//' @param conf_level Confidence level.
//' @return Named numeric vector \code{m_T, l_T, u_T, m_C, l_C, u_C} (\code{NA} for an
//'   empty arm or a limit that is not reached).
//' @keywords internal
// [[Rcpp::export]]
NumericVector km_median_ci_by_arm_cpp(const NumericVector& y, const IntegerVector& dead,
                                      const IntegerVector& w, double conf_level = 0.95) {
  const int n = y.size();
  if (dead.size() != n || w.size() != n) Rcpp::stop("km_median_ci_by_arm_cpp: y, dead and w must have the same length.");
  if (any_nan_time(y.begin(), n)) {
    Rcpp::stop("km_median_ci_by_arm_cpp: y contains NA/NaN event times; survival kernels require finite (effective) times.");
  }
  const double z = normal_quantile_for_level(conf_level);
  double res[6];
  for (int arm = 1; arm >= 0; --arm) {
    std::vector<double> ya; std::vector<int> da;
    for (int i = 0; i < n; ++i) if (w[i] == arm) { ya.push_back(y[i]); da.push_back(dead[i]); }
    edi_km::KMCurve km;
    edi_km::km_fit(ya.data(), da.data(), nullptr, (int)ya.size(), km);
    const edi_km::KMMedianCI r = edi_km::km_median_ci(km, z);
    const int off = (arm == 1) ? 0 : 3;
    res[off] = r.median; res[off + 1] = r.lower; res[off + 2] = r.upper;
  }
  NumericVector out(6);
  for (int k = 0; k < 6; ++k) out[k] = std::isnan(res[k]) ? NA_REAL : res[k];
  out.attr("names") = CharacterVector::create("m_T", "l_T", "u_T", "m_C", "l_C", "u_C");
  return out;
}

//' Restricted mean survival time and its Greenwood-type standard error
//'
//' Same values as the \code{rmean} / \code{se(rmean)} columns of
//' \code{print(survfit(Surv(y, dead) ~ 1), rmean = tau)}.
//' @inheritParams km_curve_cpp
//' @param tau Horizon (may exceed the last time; the curve is carried forward).
//' @return Numeric vector \code{c(rmst, se)}.
//' @keywords internal
// [[Rcpp::export]]
NumericVector km_rmst_cpp(const NumericVector& y, const IntegerVector& dead,
                          Rcpp::Nullable<Rcpp::NumericVector> weights = R_NilValue,
                          double tau = NA_REAL) {
  edi_km::KMCurve km;
  km_fit_from_r(y, dead, weights, km, "km_rmst_cpp");
  if (km.empty()) return NumericVector::create(_["rmst"] = NA_REAL, _["se"] = NA_REAL);
  const double h = std::isfinite(tau) ? tau : km.last_time();
  const edi_km::KMRmst r = edi_km::km_rmst(km, h);
  return NumericVector::create(_["rmst"] = r.rmst, _["se"] = std::sqrt(r.var));
}

//' One weighted Kaplan-Meier statistic for the Bayesian-bootstrap re-estimates
//'
//' @inheritParams km_curve_cpp
//' @param requested_stat \code{"median"} (survfit()/quantile() convention),
//'   \code{"restricted_mean"} (area under the curve on \code{[0, tau]}) or
//'   \code{"min_surv"} (lowest value of the curve; 1 when there are no rows).
//' @param tau Horizon for \code{"restricted_mean"}; \code{NA} = the last time. A
//'   horizon past the last time is clamped to it.
//' @return Numeric scalar (\code{NA} when a median is not reached or there are no rows).
//' @keywords internal
// [[Rcpp::export]]
double km_weighted_stat_cpp(const NumericVector& y, const IntegerVector& dead,
                            Rcpp::Nullable<Rcpp::NumericVector> weights,
                            std::string requested_stat, double tau = NA_REAL) {
  edi_km::KMCurve km;
  km_fit_from_r(y, dead, weights, km, "km_weighted_stat_cpp");
  if (requested_stat == "min_surv") {
    double m = 1.0;
    for (double s : km.surv) m = std::min(m, s);
    return m;
  }
  if (km.empty()) return NA_REAL;
  if (requested_stat == "median") {
    const double q = edi_km::km_step_quantile(km.time, km.surv, 0.5);
    return std::isnan(q) ? NA_REAL : q;
  }
  if (requested_stat == "restricted_mean") {
    const double h = std::isfinite(tau) ? std::min(tau, km.last_time()) : km.last_time();
    return edi_km::km_area_to(km, h);
  }
  Rcpp::stop("km_weighted_stat_cpp: requested_stat must be 'median', 'restricted_mean' or 'min_surv'.");
}

//' Weighted difference in mean null-model (Breslow) martingale residuals
//'
//' Treatment minus control; the value \code{coxph(Surv(y, dead) ~ 1, weights,
//' method = "breslow")} martingale residuals give, optionally multiplied by the pooled
//' weighted Kaplan-Meier \eqn{S(y_i^-)} (Peto-Prentice weights).
//' @param y,dead,w Times, event indicators and 0/1 arms.
//' @param row_weights Case weights; rows with a non-finite value or weight <= 0 are dropped.
//' @param peto_prentice Multiply each residual by \eqn{S(y_i^-)}.
//' @return Numeric scalar, \code{NA} when an arm has no positive weight.
//' @keywords internal
// [[Rcpp::export]]
double survival_null_martingale_mean_difference_cpp(const NumericVector& y, const IntegerVector& dead,
                                                    const IntegerVector& w, const NumericVector& row_weights,
                                                    bool peto_prentice = false) {
  const int n = y.size();
  if (dead.size() != n || w.size() != n || row_weights.size() != n) {
    Rcpp::stop("survival_null_martingale_mean_difference_cpp: y, dead, w and row_weights must have the same length.");
  }
  std::vector<int> d2(n);
  for (int i = 0; i < n; ++i) d2[i] = (dead[i] == NA_INTEGER) ? -1 : dead[i];
  const double r = edi_km::null_martingale_mean_difference(y.begin(), d2.data(), w.begin(),
                                                          row_weights.begin(), n, peto_prentice);
  return std::isnan(r) ? NA_REAL : r;
}
#endif // EDI_CORE_ONLY
