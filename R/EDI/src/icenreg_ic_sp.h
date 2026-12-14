// icenreg_ic_sp.h -- semiparametric interval-censored proportional-hazards fit
// (the algorithm behind icenReg::ic_sp(model = "ph")), ported into EDI
// (v1.2.0-TODO-282) so InferenceSurvivalCoxPHRegr no longer depends on icenReg.
//
// ---------------------------------------------------------------------------
// Origin and copyright
//
// The numerical code below is copied, with the changes listed further down,
// from the R package icenReg 2.0.16 (CRAN source tarball icenReg_2.0.16.tar.gz):
//   src/icenReg_files/ic_sp_ch.h          (icm_Abst / icm_ph classes)
//       Created by Cliff Anderson Bergman on 5/25/15.
//   src/icenReg_files/ic_sp_ch.cpp        (likelihood, ICM step, conditional
//       Newton-Raphson step for the regression parameters, run(), findMI())
//       Created by Cliff Anderson Bergman on 5/25/15.
//   src/icenReg_files/ic_sp_gradDescent.cpp (constrained gradient-ascent step)
//       Created by Cliff Anderson Bergman on 10/9/15.
//   src/icenReg_files/basicUtilities.cpp  (pavaForOptim, findSurroundingVals,
//       vector helpers)  Created by Cliff Anderson Bergman on 5/16/15.
//   src/icenReg_files/myPAVAalgorithm.cpp (weighted PAVA)
//       Created by Cliff Anderson Bergman on 8/16/15.
// and the R driver logic of icenReg's R/ic_sp.R and R/internal_utilities.R
// (adjustIntervals, findMaximalIntersections, fit_ICPH, bs_sampleData,
// getBS_coef, covariate recentring).
//
// icenReg: Copyright (C) Clifford Anderson-Bergman (author and maintainer).
// icenReg is licensed under the GNU Lesser General Public License,
// version >= 2.0 and < 3 ("LGPL (>= 2.0, < 3)"). As permitted by section 3 of
// the GNU LGPL version 2.1, this copy is distributed under the terms of the
// GNU General Public License version 3, the license of EDI; see
// inst/COPYRIGHTS.
//
// Algorithm references (from icenReg's documentation):
//   Pan, W. (1999). Extending the iterative convex minorant algorithm to the
//     Cox model for interval-censored data. JCGS 8(1), 109-120.
//   Wellner, J. A. and Zhan, Y. (1997). A hybrid algorithm for computation of
//     the maximum likelihood estimator from censored data. JASA 92, 945-959.
//   Anderson-Bergman, C. Revisiting the iterative convex minorant algorithm
//     for interval censored survival regression models (preprint).
//
// Changes from icenReg (EDI, 2026):
//   * Only the proportional-hazards model (icm_ph) is kept; the proportional-
//     odds class, the EM / experimental / VEM steps and every routine not on
//     the ic_sp(model = "ph") path were dropped. The virtual base class was
//     folded into one concrete class.
//   * R API types (SEXP, REAL, Rprintf, R_NegInf, ISNAN) were replaced by
//     std:: equivalents so the header compiles under EDI_CORE_ONLY with no R.
//     icenReg's own min()/max() overloads are kept as icsp_min()/icsp_max()
//     with the same NaN semantics; the "likelihood decreased" diagnostic print
//     was dropped.
//   * The R-level driver pieces (interval adjustment, Turnbull intervals,
//     covariate recentring, the bootstrap refits and their covariance) were
//     moved into C++ (icsp_ph_fit(), icsp_ph_bootstrap()). The bootstrap
//     resampling counts are still drawn in R, exactly as icenReg draws them,
//     and passed in, so results match icenReg given the same RNG state.
//   * The arithmetic of each step is otherwise unchanged, so fits agree with
//     icenReg to rounding.
// ---------------------------------------------------------------------------

#ifndef EDI_ICENREG_IC_SP_H
#define EDI_ICENREG_IC_SP_H

#include <Eigen/Dense>
#include <algorithm>
#include <cmath>
#include <cstdint>
#include <limits>
#include <vector>

namespace edi_icenreg {

static const double ICSP_POS_INF = std::numeric_limits<double>::infinity();
static const double ICSP_NEG_INF = -std::numeric_limits<double>::infinity();

// icenReg's max(double, double) / min(double, double) (basicUtilities.cpp):
// kept verbatim because their NaN behaviour differs from std::max/std::min.
inline double icsp_max(double a, double b) { if (a > b) return a; return b; }
inline double icsp_min(double a, double b) { if (a < b) return a; return b; }

inline void icsp_mult_vec(double a, std::vector<double>& vec) {
    const int thisSize = static_cast<int>(vec.size());
    for (int i = 0; i < thisSize; i++) vec[i] *= a;
}

inline void icsp_add_vec(double lambda, const std::vector<double>& a, std::vector<double>& vec) {
    const int thisSize = static_cast<int>(vec.size());
    if (thisSize != static_cast<int>(a.size())) return;
    for (int i = 0; i < thisSize; i++) vec[i] += a[i] * lambda;
}

inline double icsp_signVal(double x) { if (x > 0) return 1.0; return -1.0; }

inline double icsp_directional_derv(const std::vector<double>& derv, const std::vector<double>& delta) {
    const int k = static_cast<int>(derv.size());
    if (k != static_cast<int>(delta.size())) return 0.0;
    double ans = 0.0;
    for (int i = 0; i < k; i++) ans += derv[i] * delta[i];
    return ans;
}

inline void icsp_makeUnitVector(std::vector<double>& v) {
    double sum = 0;
    const int k = static_cast<int>(v.size());
    for (int i = 0; i < k; i++) sum += std::fabs(v[i]);
    for (int i = 0; i < k; i++) v[i] = v[i] / sum;
}

// ---- myPAVAalgorithm.cpp ----------------------------------------------------
inline void icsp_weighted_pool(double* y, double* w, int start, int stop) {
    double sum_weights = 0, sum_weightedResponse = 0;
    for (int i = start; i <= stop; i++) {
        sum_weightedResponse += y[i] * w[i];
        sum_weights += w[i];
    }
    sum_weightedResponse = sum_weightedResponse / sum_weights;
    for (int i = start; i <= stop; i++) y[i] = sum_weightedResponse;
}

inline void icsp_weighted_pava(double* y, double* w, int n_in) {
    int numberPools, ind, k;
    int n = n_in;
    if (n <= 1) return;
    n--;
    do {
        ind = 0;
        numberPools = 0;
        while (ind < n) {
            k = ind;
            while (k < n && y[k] >= y[k + 1]) k++;
            if (y[ind] != y[k]) {
                icsp_weighted_pool(y, w, ind, k);
                numberPools++;
            }
            ind = k + 1;
        }
    } while (numberPools > 0);
}

inline void icsp_pava(double* y, double* w, int n) {
    double maxAbsW = 0;
    for (int i = 0; i < n; i++) maxAbsW = icsp_max(maxAbsW, std::fabs(w[i]));
    if (maxAbsW == 0) return;
    icsp_weighted_pava(y, w, n);
}

inline void icsp_pavaForOptim(const std::vector<double>& d1, const std::vector<double>& d2,
                              const std::vector<double>& x, std::vector<double>& prop_delta) {
    const int k = static_cast<int>(d1.size());
    if (k != static_cast<int>(d2.size()) || k != static_cast<int>(x.size())) return;
    prop_delta.resize(k);
    std::vector<double> y(k);
    std::vector<double> w(k);
    for (int i = 0; i < k; i++) {
        y[i] = -d1[i] / d2[i] + x[i];
        w[i] = d2[i] / 2;
    }
    if (k > 0) icsp_pava(&y[0], &w[0], k);
    for (int i = 0; i < k; i++) prop_delta[i] = y[i] - x[i];
}

// ---- Turnbull (maximal-intersection) intervals: findMI() ---------------------
inline int icsp_isValueInInterval(double val, double l, double r) {
    if (val < l) return -1;
    if (val > r) return 1;
    return 0;
}

inline int icsp_findSurroundingVals(double val, const std::vector<double>& leftVec,
                                    const std::vector<double>& rightVec, bool isLeft) {
    int a = 0;
    int b = static_cast<int>(leftVec.size()) - 1;
    if (b == 0) return 0;
    if (icsp_isValueInInterval(val, ICSP_NEG_INF, rightVec[0]) == 0) return 0;
    if (icsp_isValueInInterval(val, leftVec[b], ICSP_POS_INF) == 0) return b;
    int maxTries = b;
    int propInd = (a + b) / 2;
    int tries = 0;
    int testVal;
    while (b - a > 1 && tries < maxTries) {
        tries++;
        propInd = (a + b) / 2;
        testVal = icsp_isValueInInterval(val, leftVec[propInd], rightVec[propInd]);
        if (testVal == 0) return propInd;
        if (testVal == -1) b = propInd; else a = propInd;
    }
    if (a == b) return a;
    if (isLeft) return b;
    return a;
}

struct IcspTurnbull {
    std::vector<int> l_inds, r_inds;   // 0-based Turnbull index of each observation's ends
    std::vector<double> mi_l, mi_r;    // Turnbull intervals [mi_l, mi_r]
};

// icenReg's findMaximalIntersections(lower, upper): R's sort(unique(c(l, u)))
// with %in% membership flags, then findMI().
inline IcspTurnbull icsp_find_maximal_intersections(const std::vector<double>& lower,
                                                    const std::vector<double>& upper) {
    const int n = static_cast<int>(lower.size());
    std::vector<double> allVals(lower);
    allVals.insert(allVals.end(), upper.begin(), upper.end());
    std::sort(allVals.begin(), allVals.end());
    allVals.erase(std::unique(allVals.begin(), allVals.end()), allVals.end());
    std::vector<double> sl(lower), su(upper);
    std::sort(sl.begin(), sl.end());
    std::sort(su.begin(), su.end());
    const int k = static_cast<int>(allVals.size());
    IcspTurnbull out;
    out.mi_l.reserve(k);
    out.mi_r.reserve(k);
    bool foundLeft = false;
    double last_left = ICSP_NEG_INF;
    for (int i = 0; i < k; i++) {
        const bool isL = std::binary_search(sl.begin(), sl.end(), allVals[i]);
        const bool isR = std::binary_search(su.begin(), su.end(), allVals[i]);
        if (!foundLeft) foundLeft = isL;
        if (isL) last_left = allVals[i];
        if (foundLeft && isR) {
            out.mi_l.push_back(last_left);
            out.mi_r.push_back(allVals[i]);
            foundLeft = false;
        }
    }
    out.l_inds.resize(n);
    out.r_inds.resize(n);
    for (int i = 0; i < n; i++) {
        out.l_inds[i] = icsp_findSurroundingVals(lower[i], out.mi_l, out.mi_r, true);
        out.r_inds[i] = icsp_findSurroundingVals(upper[i], out.mi_l, out.mi_r, false);
    }
    return out;
}

// ---- icm_ph (ic_sp_ch.h / ic_sp_ch.cpp / ic_sp_gradDescent.cpp) -------------
class IcmPh {
public:
    struct NodeInfo { std::vector<int> l, r; };
    struct ObInf { int l, r; double pob; };

    std::vector<ObInf> obs_inf;
    std::vector<NodeInfo> node_inf;
    Eigen::VectorXd baseCH;      // baseline log cumulative hazards; [0] = -Inf, [k-1] = +Inf
    double intercept;
    Eigen::VectorXd backupCH;
    Eigen::VectorXd propVec;
    Eigen::VectorXd base_p_obs;
    Eigen::VectorXd etas;
    Eigen::VectorXd expEtas;
    Eigen::VectorXd reg_par;
    Eigen::MatrixXd covars;
    Eigen::VectorXd reg_d1;
    Eigen::MatrixXd reg_d2;
    std::vector<double> w;
    double maxBaseChg;
    double h;
    bool hasCovars;
    bool updateCovars;
    bool startGD;
    std::vector<double> baseS, baseP, baseP_backup, base_p_derv, prop_p;
    std::vector<double> dob_dp_both, dob_dp_rightOnly;
    double almost_inf;
    int failedGA_counts;
    int iter;
    bool useFullHess;

    // -- model-specific link functions (icm_ph) --
    static double basHaz2CondS(double ch, double eta) {
        if (ch == ICSP_NEG_INF) return 1;
        if (ch == ICSP_POS_INF) return 0;
        return std::exp(-std::exp(ch + eta));
    }
    static double baseS2CondS(double s, double eta) {
        if (s >= 1.0) return 1.0;
        if (s <= 0.0) return 0.0;
        double logCH = std::log(-std::log(s));
        return std::exp(-std::exp(logCH + eta));
    }
    static double reg_d1_lnk(double ch, double xb, double log_p) {
        double term1 = -std::exp(ch + xb);
        return -std::exp(term1 + ch + xb - log_p);
    }
    static double reg_d2_lnk(double ch, double xb, double log_p) {
        double term1 = -std::exp(ch + xb);
        double term2 = std::exp(term1 - log_p);
        return term1 * term2 + term1 * term1 * term2;
    }
    void stablizeBCH() {
        int k = static_cast<int>(baseCH.size());
        double thisChange = baseCH[k - 2] - 2.0;
        intercept += thisChange;
        for (int i = 1; i < (k - 1); i++) baseCH[i] -= thisChange;
        update_etas();
    }

    // -- likelihood tools --
    void update_p_ob(int i) {
        double chl = baseCH[obs_inf[i].l];
        double chr = baseCH[obs_inf[i].r + 1];
        double eta = etas[i];
        obs_inf[i].pob = basHaz2CondS(chl, eta) - basHaz2CondS(chr, eta);
    }
    double sum_llk() {
        int n = static_cast<int>(obs_inf.size());
        double ans = 0;
        for (int i = 0; i < n; i++) {
            update_p_ob(i);
            ans += std::log(obs_inf[i].pob) * w[i];
        }
        if (std::isnan(ans)) ans = ICSP_NEG_INF;
        return ans;
    }
    double par_llk(int ind) {
        int num_l = static_cast<int>(node_inf[ind].l.size());
        int num_r = static_cast<int>(node_inf[ind].r.size());
        double ans = 0;
        int thisInd;
        for (int i = 0; i < num_l; i++) {
            thisInd = node_inf[ind].l[i];
            update_p_ob(thisInd);
            ans += std::log(obs_inf[thisInd].pob) * w[thisInd];
        }
        for (int i = 0; i < num_r; i++) {
            thisInd = node_inf[ind].r[i];
            update_p_ob(thisInd);
            ans += std::log(obs_inf[thisInd].pob) * w[thisInd];
        }
        if (std::isnan(ans)) ans = ICSP_NEG_INF;
        return ans;
    }
    void update_etas() {
        etas = covars * reg_par;
        for (int i = 0; i < etas.size(); i++) {
            etas[i] += intercept;
            expEtas[i] = std::exp(etas[i]);
        }
    }
    void recenterBCH() {
        int k = static_cast<int>(baseCH.size());
        for (int i = 1; i < (k - 1); i++) baseCH[i] += intercept;
    }
    void icm_addPar(const std::vector<double>& delta) {
        int p_k = static_cast<int>(delta.size());
        int a_k = static_cast<int>(baseCH.size());
        if ((p_k + 2) != a_k) return;
        for (int i = 0; i < p_k; i++) baseCH[i + 1] += delta[i];
    }

    // -- setup_icm() --
    // l_inds / r_inds: 0-based Turnbull indices; covars_in: n x p; reg_start: length p.
    void setup(const std::vector<int>& l_inds, const std::vector<int>& r_inds,
               const Eigen::MatrixXd& covars_in, const std::vector<double>& w_in,
               const std::vector<double>& reg_start) {
        h = 0.0001;
        almost_inf = 1.0 / h;
        int n = static_cast<int>(l_inds.size());
        base_p_obs.resize(n);
        etas.resize(n);
        expEtas.resize(n);
        w.resize(n);
        intercept = 0.0;
        for (int i = 0; i < n; i++) {
            etas[i] = 0;
            expEtas[i] = 1;
            base_p_obs[i] = 0;
            w[i] = w_in[i];
        }
        covars = covars_in;
        int reg_k = static_cast<int>(covars.cols());
        hasCovars = reg_k > 0;
        reg_d1.resize(reg_k);
        reg_d2.resize(reg_k, reg_k);
        reg_par.resize(reg_k);
        for (int i = 0; i < reg_k; i++) {
            reg_par[i] = reg_start[i];
            reg_d1[i] = 0.0;   // icenReg leaves these uninitialised until the first NR step
        }
        int maxInd = 0;
        for (int i = 0; i < n; i++) maxInd = std::max(maxInd, r_inds[i]);
        baseCH.resize(maxInd + 2);
        for (int i = 0; i <= maxInd; i++) baseCH[i] = ICSP_NEG_INF;
        baseCH[maxInd + 1] = ICSP_POS_INF;
        baseS.resize(maxInd + 2);
        baseS[0] = 1.0;
        baseS[maxInd + 1] = 0;
        obs_inf.resize(n);
        node_inf.assign(maxInd + 2, NodeInfo());
        for (int i = 0; i < n; i++) {
            int this_l = l_inds[i];
            int this_r = r_inds[i];
            obs_inf[i].l = this_l;
            obs_inf[i].r = this_r;
            obs_inf[i].pob = 0.0;
            node_inf[this_l].l.push_back(i);
            node_inf[this_r + 1].r.push_back(i);
        }
        double stepSize = -1.0 / (1.0 + baseS.size());
        double curVal = 1.0;
        for (int i = 1; i < (maxInd + 1); i++) {
            curVal += stepSize;
            baseS[i] = curVal;
        }
        baseS_2_baseCH();
        startGD = false;
        failedGA_counts = 0;
        iter = 0;
    }

    // -- ICM step on the baseline --
    void numericBaseDervsOne(int raw_ind, std::vector<double>& dvec) {
        dvec.resize(2);
        dvec[0] = 0;
        dvec[1] = 0;
        if (raw_ind <= 0 || raw_ind >= (baseCH.size() - 1)) return;
        h = h / 25.0;
        baseCH[raw_ind] += h;
        double llk_h = par_llk(raw_ind);
        baseCH[raw_ind] -= 2 * h;
        double llk_l = par_llk(raw_ind);
        baseCH[raw_ind] += h;
        double llk_st = par_llk(raw_ind);
        if (llk_l == ICSP_NEG_INF) {
            llk_l = llk_st;
            baseCH[raw_ind] += h / 2.0;
            llk_st = par_llk(raw_ind);
            baseCH[raw_ind] -= h / 2.0;
        }
        if (llk_h == ICSP_NEG_INF) {
            llk_h = llk_st;
            baseCH[raw_ind] -= h / 2.0;
            llk_st = par_llk(raw_ind);
            baseCH[raw_ind] += h / 2.0;
        }
        dvec[0] = (llk_h - llk_l) / (2.0 * h);
        dvec[1] = (llk_h + llk_l - 2.0 * llk_st) / (h * h);
        if (dvec[1] == ICSP_NEG_INF || std::isnan(dvec[1])) {
            h = h / 100.0;
            baseCH[raw_ind] += h;
            double llk_h2 = par_llk(raw_ind);
            baseCH[raw_ind] -= 2 * h;
            double llk_l2 = par_llk(raw_ind);
            baseCH[raw_ind] += h;
            double llk_st2 = par_llk(raw_ind);
            dvec[0] = (llk_h2 - llk_l2) / (2.0 * h);
            dvec[1] = (llk_h2 + llk_l2 - 2.0 * llk_st2) / (h * h);
            h *= 100.0;
        }
        h = h * 25.0;
    }
    void numericBaseDervsAllRaw(std::vector<double>& d1, std::vector<double>& d2) {
        int k = static_cast<int>(baseCH.size()) - 2;
        d1.resize(k);
        d2.resize(k);
        std::vector<double> ind_dervs(2);
        for (int i = 0; i < k; i++) {
            numericBaseDervsOne(i + 1, ind_dervs);
            d1[i] = ind_dervs[0];
            d2[i] = ind_dervs[1];
        }
    }
    void checkCH() {
        int k = static_cast<int>(baseCH.size());
        for (int i = 1; i < k; i++) {
            if (baseCH[i] < baseCH[i - 1]) baseCH[i] = baseCH[i - 1];
        }
    }
    void icm_step() {
        backupCH = baseCH;
        double llk_st = sum_llk();
        std::vector<double> d1;
        std::vector<double> d2;
        numericBaseDervsAllRaw(d1, d2);
        int thisSize = static_cast<int>(d1.size());
        for (int i = 0; i < thisSize; i++) {
            if (d2[i] == ICSP_NEG_INF) d2[i] = -almost_inf;
            if (std::isnan(d2[i])) {
                baseCH = backupCH;
                return;
            }
            if (d2[i] >= 0) {
                int sum_neg = 0;
                double sum_neg_d2s = 0.0;
                for (int j = 0; j < thisSize; j++) {
                    if (d2[j] < 0) {
                        sum_neg++;
                        sum_neg_d2s += d2[j];
                    }
                }
                double mean_neg_d2s = sum_neg_d2s / sum_neg;
                if (std::isnan(mean_neg_d2s)) mean_neg_d2s = -1.0;
                for (int j = 0; j < thisSize; j++) {
                    if (d2[j] >= 0) d2[j] = mean_neg_d2s;
                }
            }
        }
        std::vector<double> x(d1.size());
        thisSize = static_cast<int>(baseCH.size()) - 2;
        if (static_cast<int>(x.size()) != thisSize) return;
        for (int i = 0; i < thisSize; i++) x[i] = baseCH[i + 1];
        std::vector<double> prop(d1.size());
        icsp_pavaForOptim(d1, d2, x, prop);
        icm_addPar(prop);
        checkCH();
        double llk_new = sum_llk();
        icsp_mult_vec(-1.0, prop);
        int tries = 0;
        while (llk_st > llk_new && tries < 5) {
            tries++;
            icsp_mult_vec(0.5, prop);
            icm_addPar(prop);
            checkCH();
            llk_new = sum_llk();
        }
        if (llk_new < llk_st) {
            baseCH = backupCH;
            llk_new = sum_llk();
            icsp_mult_vec(0, prop);
        }
        maxBaseChg = 0;
        for (int i = 0; i < thisSize; i++) maxBaseChg = icsp_max(maxBaseChg, std::fabs(prop[i]));
    }

    // -- conditional Newton-Raphson step on the regression parameters --
    void calcAnalyticRegDervs(Eigen::MatrixXd& hess, Eigen::VectorXd& d1) {
        int k = static_cast<int>(reg_par.size());
        int n = static_cast<int>(etas.size());
        Eigen::VectorXd totCont(n), totCont2(n);
        for (int i = 0; i < n; i++) {
            double l_cont = 0, r_cont = 0, l_cont2 = 0, r_cont2 = 0;
            int lind = obs_inf[i].l;
            int rind = obs_inf[i].r;
            double pob = obs_inf[i].pob;
            double log_p = std::log(pob);
            double l_ch = baseCH[lind];
            double r_ch = baseCH[rind + 1];
            double eta = etas[i];
            if (l_ch > ICSP_NEG_INF) {
                l_cont = reg_d1_lnk(l_ch, eta, log_p);
                l_cont2 = reg_d2_lnk(l_ch, eta, log_p);
            }
            if (r_ch < ICSP_POS_INF) {
                r_cont = -reg_d1_lnk(r_ch, eta, log_p);
                r_cont2 = -reg_d2_lnk(r_ch, eta, log_p);
            }
            totCont[i] = l_cont + r_cont;
            totCont2[i] = l_cont2 + r_cont2 - totCont[i] * totCont[i];
        }
        hess.resize(k, k);
        d1.resize(k);
        for (int i = 0; i < k; i++) {
            d1[i] = 0;
            hess(i, i) = 0;
            if (useFullHess) {
                for (int j = 0; j < i; j++) { hess(i, j) = 0.0; hess(j, i) = 0.0; }
            }
        }
        for (int i = 0; i < n; i++) {
            double this_w = w[i];
            double this_totCont = totCont[i];
            double this_totCont2 = totCont2[i];
            for (int a = 0; a < k; a++) {
                double this_covar = covars(i, a);
                double this_w_covar = this_w * this_covar;
                d1[a] += this_w_covar * this_totCont;
                if (useFullHess) {
                    for (int b = 0; b < a; b++) {
                        hess(a, b) += this_w_covar * covars(i, b) * this_totCont2;
                        hess(b, a) = hess(a, b);
                    }
                }
                hess(a, a) += this_w_covar * this_covar * this_totCont2;
            }
        }
    }
    void covar_nr_step() {
        int k = static_cast<int>(reg_par.size());
        calcAnalyticRegDervs(reg_d2, reg_d1);
        double lk_0 = sum_llk();
        propVec.resize(k);
        if (useFullHess) {
            propVec = -reg_d2.fullPivLu().solve(reg_d1);
            double err = (reg_d2 * propVec + reg_d1).norm() / reg_d1.norm();
            if (err > .001) {
                for (int i = 0; i < k; i++) {
                    propVec[i] = 0;
                    if (reg_d2(i, i) < 0) propVec[i] = -reg_d1[i] / reg_d2(i, i);
                    else propVec[i] = icsp_signVal(reg_d1[i]) * 0.01;
                    if (std::isnan(propVec[i])) propVec[i] = 0;
                }
            }
        } else {
            for (int i = 0; i < k; i++) propVec[i] = -reg_d1[i] / reg_d2(i, i);
        }
        int tries = 0;
        reg_par += propVec;
        propVec *= -1;
        update_etas();
        double lk_new = sum_llk();
        while (lk_new < lk_0 && tries < 10) {
            tries++;
            propVec *= 0.5;
            reg_par += propVec;
            update_etas();
            lk_new = sum_llk();
        }
    }

    // -- constrained gradient-ascent step on the baseline probabilities --
    void baseCH_2_baseS() {
        int k = static_cast<int>(baseCH.size());
        baseS.resize(k);
        baseS[0] = 1.0;
        baseS[k - 1] = 0.0;
        for (int i = 1; i < (k - 1); i++) baseS[i] = std::exp(-std::exp(baseCH[i]));
    }
    void baseS_2_baseP() {
        int k = static_cast<int>(baseS.size()) - 1;
        baseP.resize(k);
        for (int i = 0; i < k; i++) baseP[i] = baseS[i] - baseS[i + 1];
    }
    void baseP_2_baseS() {
        int k = static_cast<int>(baseP.size());
        baseS.resize(k + 1);
        baseS[0] = 1.0;
        for (int i = 1; i < k; i++) baseS[i] = baseS[i - 1] - baseP[i - 1];
        baseS[k] = 0.0;
    }
    void baseS_2_baseCH() {
        int k = static_cast<int>(baseS.size());
        baseCH.resize(k);
        baseCH[0] = ICSP_NEG_INF;
        baseCH[k - 1] = ICSP_POS_INF;
        for (int i = 1; i < (k - 1); i++) baseCH[i] = std::log(-std::log(baseS[i]));
    }
    double llk_from_p() {
        baseP_2_baseS();
        baseS_2_baseCH();
        return sum_llk();
    }
    double getMaxScaleSize(const std::vector<double>& p, const std::vector<double>& pp) {
        double max_scale = 2.0;
        int k = static_cast<int>(p.size());
        if (k != static_cast<int>(pp.size())) return 0.0;
        double thisMax = 1.0;
        for (int i = 0; i < k; i++) {
            if (pp[i] != 0 && p[i] > 0) {
                thisMax = icsp_max(-p[i] / pp[i], (1.0 - p[i]) / pp[i]);
                if (std::isnan(thisMax)) thisMax = 1.0;
            }
            max_scale = icsp_min(max_scale, thisMax);
        }
        return max_scale;
    }
    double cal_log_obs(double s1, double s2, double eta) {
        double l = baseS2CondS(s1, eta);
        double r = baseS2CondS(s2, eta);
        return std::log(l - r);
    }
    // numeric_dobs_dp(forGA = true): the only branch ic_sp(model = "ph") reaches.
    void numeric_dobs_dp() {
        int p_k = static_cast<int>(baseS.size());
        int k = p_k - 1;
        int n = static_cast<int>(etas.size());
        dob_dp_both.resize(n);
        dob_dp_rightOnly.resize(n);
        int lind, rind;
        double h_mult = 0.0001;
        h *= h_mult;
        double sl, sr, llk_h, llk_l, this_eta, this_h;
        for (int i = 0; i < n; i++) {
            sl = baseS[obs_inf[i].l];
            sr = baseS[obs_inf[i].r + 1];
            this_eta = etas[i];
            if (sl == 1.0 && sr == 0.0) {
                dob_dp_rightOnly[i] = 0;
                dob_dp_both[i] = 0;
            } else if (sr == 0) {
                dob_dp_rightOnly[i] = 0;
                this_h = icsp_min(sl / 2.0, h);
                sl -= this_h;
                llk_h = cal_log_obs(sl, sr, this_eta);
                sl += this_h * 2.0;
                llk_l = cal_log_obs(sl, sr, this_eta);
                dob_dp_both[i] = (llk_h - llk_l) / (2 * this_h);
            } else if (sl == 1.0) {
                this_h = icsp_min(sr / 2.0, h);
                sr -= this_h;
                llk_h = cal_log_obs(sl, sr, this_eta);
                sr += 2.0 * this_h;
                llk_l = cal_log_obs(sl, sr, this_eta);
                dob_dp_both[i] = (llk_h - llk_l) / (2 * this_h);
                dob_dp_rightOnly[i] = dob_dp_both[i];
            } else {
                this_h = icsp_min(sr / 2.0, h);
                sr -= this_h;
                llk_h = cal_log_obs(sl, sr, this_eta);
                sr += 2.0 * this_h;
                llk_l = cal_log_obs(sl, sr, this_eta);
                sr -= this_h;
                dob_dp_rightOnly[i] = (llk_h - llk_l) / (2 * this_h);
                sr -= this_h;
                sl -= this_h;
                llk_h = cal_log_obs(sl, sr, this_eta);
                sr += 2.0 * this_h;
                sl += 2.0 * this_h;
                llk_l = cal_log_obs(sl, sr, this_eta);
                dob_dp_both[i] = (llk_h - llk_l) / (2 * this_h);
            }
        }
        base_p_derv.resize(k);
        for (int j = k - 1; j >= 0; j--) {
            const NodeInfo* nd = &node_inf[j + 1];
            int k_r = static_cast<int>(nd->r.size());
            int k_l = static_cast<int>(nd->l.size());
            if (j != k - 1) base_p_derv[j] = base_p_derv[j + 1];
            else base_p_derv[j] = 0;
            for (int i = 0; i < k_r; i++) {
                rind = nd->r[i];
                base_p_derv[j] += dob_dp_rightOnly[rind] * w[rind];
            }
            for (int i = 0; i < k_l; i++) {
                lind = nd->l[i];
                base_p_derv[j] -= dob_dp_rightOnly[lind] * w[lind];
                base_p_derv[j] += dob_dp_both[lind] * w[lind];
            }
        }
        h = h / h_mult;
    }
    void gradientDescent_step() {
        if (failedGA_counts > 500) return;
        double org_llk = sum_llk();
        backupCH = baseCH;
        baseCH_2_baseS();
        baseS_2_baseP();
        numeric_dobs_dp();
        int k = static_cast<int>(base_p_derv.size());
        prop_p.resize(k);
        double prop_mean = 0;
        int act_sum = 0;
        double new_llk;
        std::vector<bool> isActive(k);
        for (int i = 0; i < k; i++) {
            if (baseP[i] > 0 && !std::isnan(base_p_derv[i])) {
                isActive[i] = true;
                act_sum++;
            } else {
                isActive[i] = false;
            }
        }
        for (int i = 0; i < k; i++) if (isActive[i]) prop_mean += base_p_derv[i];
        prop_mean = prop_mean / act_sum;
        for (int i = 0; i < k; i++) {
            if (isActive[i]) prop_p[i] = base_p_derv[i] - prop_mean;
            else prop_p[i] = 0.0;
        }
        icsp_makeUnitVector(prop_p);
        double scale_max = getMaxScaleSize(baseP, prop_p);
        for (int i = 0; i < k; i++) prop_p[i] *= -1.0;
        scale_max = icsp_min(scale_max, getMaxScaleSize(baseP, prop_p));
        for (int i = 0; i < k; i++) prop_p[i] *= -1.0;
        double delta_val = scale_max / 2.0;
        delta_val = icsp_min(delta_val, h);
        delta_val = delta_val / 10.0;
        double analytic_dd = icsp_directional_derv(base_p_derv, prop_p);
        if (delta_val == 0) {
            failedGA_counts++;
            baseCH = backupCH;
            new_llk = sum_llk();
            return;
        }
        icsp_add_vec(delta_val, prop_p, baseP);
        double llk_h = llk_from_p();
        icsp_add_vec(-2.0 * delta_val, prop_p, baseP);
        double llk_l = llk_from_p();
        icsp_add_vec(delta_val, prop_p, baseP);
        double llk_0 = llk_from_p();
        double d1 = (llk_h - llk_l) / (2 * delta_val);
        double d2 = (llk_h + llk_l - 2.0 * llk_0) / (delta_val * delta_val);
        if (iter % 2 == 0) d1 = analytic_dd;
        delta_val = -d1 / d2;
        if (!(delta_val > 0)) {
            failedGA_counts++;
            baseCH = backupCH;
            new_llk = sum_llk();
            return;
        }
        scale_max = getMaxScaleSize(baseP, prop_p);
        delta_val = icsp_min(delta_val, scale_max);
        icsp_add_vec(delta_val, prop_p, baseP);
        new_llk = llk_from_p();
        icsp_mult_vec(-1.0, prop_p);
        int tries = 0;
        double this_delta = delta_val;
        while (tries < 5 && new_llk < llk_0) {
            tries++;
            this_delta = this_delta / 2;
            icsp_add_vec(this_delta, prop_p, baseP);
            new_llk = llk_from_p();
        }
        if (new_llk < llk_0) {
            failedGA_counts++;
            baseCH = backupCH;
            new_llk = sum_llk();
            return;
        }
        if (org_llk > new_llk) {
            failedGA_counts++;
            baseCH = backupCH;
            new_llk = sum_llk();
        }
        (void)new_llk;
    }

    // -- icm_Abst::run() --
    double run(int maxIter, double tol, bool useGD, int baselineUpdates) {
        iter = 0;
        bool metOnce = false;
        double llk_old = ICSP_NEG_INF;
        double llk_new = sum_llk();
        bool regNon0 = false;
        int reg_k = static_cast<int>(reg_par.size());
        for (int i = 0; i < reg_k; i++) if (reg_par[i] != 0) regNon0 = true;
        if (regNon0) {
            if (hasCovars) stablizeBCH();
            if (useGD) gradientDescent_step();
            icm_step();
            if (useGD) gradientDescent_step();
            icm_step();
        }
        while (iter < maxIter && (llk_new - llk_old) > tol) {
            iter++;
            llk_old = llk_new;
            if (hasCovars && updateCovars) covar_nr_step();
            for (int i = 0; i < baselineUpdates; i++) {
                if (hasCovars) stablizeBCH();
                icm_step();
                if (useGD) gradientDescent_step();
            }
            llk_new = sum_llk();
            if (llk_new - llk_old > tol) metOnce = false;
            if (metOnce == false) {
                if (llk_new - llk_old <= tol) {
                    metOnce = true;
                    llk_old = llk_old - 2 * tol;
                }
            }
        }
        return llk_new;
    }
};

// ---- Drivers (icenReg's R-level fit_ICPH / ic_sp / getBS_coef, in C++) ------

struct IcspFitResult {
    int status = 0;              // 0 ok; 1 left end > right end; 2 singular covariates; 3 bad input
    std::vector<double> coefficients;
    std::vector<double> score;
    std::vector<double> p_hat;   // normalised Turnbull-interval masses
    std::vector<double> mi_l, mi_r;
    double llk = std::numeric_limits<double>::quiet_NaN();
    int iterations = 0;
};

// icenReg's control defaults (makeCtrls_icsp()): useGA = TRUE, maxIter = 10000,
// baseUpdates = 5; ic_sp() sets useFullHess = TRUE; the C++ tolerance is 1e-10.
struct IcspControls {
    bool useGA = true;
    int maxIter = 10000;
    int baseUpdates = 5;
    bool useFullHess = true;
    bool updateCovars = true;
};

// checkMatrix() / getBS_coef(): solve(t(cbind(x, 1)) %*% cbind(x, 1)) must
// succeed. R's solve() refuses an exactly singular matrix or one whose
// reciprocal condition number is below .Machine$double.eps.
inline bool icsp_design_invertible(const Eigen::MatrixXd& x, const std::vector<double>& rows_w = std::vector<double>()) {
    (void)rows_w;
    const int n = static_cast<int>(x.rows());
    const int p = static_cast<int>(x.cols());
    Eigen::MatrixXd xm(n, p + 1);
    xm.leftCols(p) = x;
    xm.col(p).setOnes();
    Eigen::MatrixXd xtx = xm.transpose() * xm;
    Eigen::PartialPivLU<Eigen::MatrixXd> lu(xtx);
    const double rc = lu.rcond();
    if (!(rc >= std::numeric_limits<double>::epsilon())) return false;
    return true;
}

// fit_ICPH(): yL / yR already adjusted (adjustIntervals) and x already centred.
inline IcspFitResult icsp_fit_icph(const std::vector<double>& yL, const std::vector<double>& yR,
                                   const Eigen::MatrixXd& x, const std::vector<double>& w,
                                   const IcspControls& ctrl) {
    IcspFitResult res;
    const int n = static_cast<int>(yL.size());
    for (int i = 0; i < n; i++) {
        if (yL[i] > yR[i]) { res.status = 1; return res; }
    }
    IcspTurnbull mi = icsp_find_maximal_intersections(yL, yR);
    IcmPh obj;
    obj.updateCovars = ctrl.updateCovars;
    std::vector<double> reg_start(static_cast<size_t>(x.cols()), 0.0);
    obj.setup(mi.l_inds, mi.r_inds, x, w, reg_start);
    obj.useFullHess = ctrl.useFullHess;
    const double tol = std::pow(10.0, -10.0);
    res.llk = obj.run(ctrl.maxIter, tol, ctrl.useGA, ctrl.baseUpdates);
    obj.recenterBCH();
    const int k = static_cast<int>(obj.baseCH.size());
    std::vector<double> S(k);
    for (int i = 0; i < k; i++) S[i] = std::exp(-std::exp(obj.baseCH[i]));
    res.p_hat.resize(k - 1);
    double sum_p = 0.0;
    for (int i = 0; i < k - 1; i++) { res.p_hat[i] = S[i + 1] - S[i]; sum_p += res.p_hat[i]; }
    for (int i = 0; i < k - 1; i++) res.p_hat[i] /= sum_p;
    const int p = static_cast<int>(obj.reg_par.size());
    res.coefficients.resize(p);
    res.score.resize(p);
    for (int i = 0; i < p; i++) { res.coefficients[i] = obj.reg_par[i]; res.score[i] = obj.reg_d1[i]; }
    res.iterations = obj.iter;
    res.mi_l = mi.mi_l;
    res.mi_r = mi.mi_r;
    return res;
}

// adjustIntervals(B = c(0, 1), eps = 1e-10): open left ends of censored rows.
inline void icsp_adjust_intervals(std::vector<double>& yL, const std::vector<double>& yR) {
    const double eps = 1e-10;
    for (size_t i = 0; i < yL.size(); i++) {
        if (yR[i] - yL[i] > (2 * eps)) yL[i] = yL[i] + eps;
    }
}

// icColMeans() + t(t(x) - offset): R's colMeans() accumulates in long double.
inline void icsp_center_columns(Eigen::MatrixXd& x) {
    const int n = static_cast<int>(x.rows());
    for (int j = 0; j < x.cols(); j++) {
        long double s = 0.0L;
        for (int i = 0; i < n; i++) s += x(i, j);
        s /= n;
        const double off = static_cast<double>(s);
        for (int i = 0; i < n; i++) x(i, j) = x(i, j) - off;
    }
}

// ---- Bootstrap (ic_sp's bs_samples) -----------------------------------------
//
// Two ways to draw the resamples (v1.2.0-TODO-282, owner decision 2026-12-14):
//  * EDI-native (the default): replicate b draws its n resample indices from
//    its own SplitMix64 stream, seeded from (base_seed, b) by
//    icsp_replicate_seed(). Seed per draw index, never per thread: the result
//    does not depend on the thread count or the schedule, and R's global RNG
//    (.Random.seed) is neither read nor advanced. Same generator style as
//    edi_fast_s in fast_robust_regression.cpp.
//  * R-compatible (internal, for golden tests against icenReg): the caller
//    draws the multiplicities in R exactly as icenReg's ic_sp() does and
//    passes them in as an n x B count matrix.
// Either way each replicate is a weighted refit on the rows it drew
// (icenReg's bs_sampleData() + getBS_coef()), and the covariance is cov() of
// the complete replicates.

struct IcspSplitMix64 {
    std::uint64_t state;
    explicit IcspSplitMix64(std::uint64_t seed) : state(seed) {}
    std::uint64_t next() {
        std::uint64_t z = (state += 0x9E3779B97F4A7C15ULL);
        z = (z ^ (z >> 30)) * 0xBF58476D1CE4E5B9ULL;
        z = (z ^ (z >> 27)) * 0x94D049BB133111EBULL;
        return z ^ (z >> 31);
    }
    // Uniform integer in [0, m), m >= 1, by rejection (no modulo bias).
    std::uint64_t below(std::uint64_t m) {
        const std::uint64_t threshold = (0 - m) % m;
        std::uint64_t x;
        do { x = next(); } while (x < threshold);
        return x % m;
    }
};

inline std::uint64_t icsp_replicate_seed(std::uint64_t base_seed, std::uint64_t b) {
    IcspSplitMix64 s(base_seed ^ 0xD1B54A32D192ED03ULL);
    const std::uint64_t a = s.next();
    IcspSplitMix64 t(a + (b + 1ULL) * 0x9E3779B97F4A7C15ULL);
    return t.next();
}

// Multiplicities of n draws with replacement from 0..n-1 for replicate b.
inline void icsp_native_counts(int n, std::uint64_t base_seed, int b, std::vector<int>& counts) {
    counts.assign(n, 0);
    IcspSplitMix64 rng(icsp_replicate_seed(base_seed, static_cast<std::uint64_t>(b)));
    for (int i = 0; i < n; i++) counts[static_cast<size_t>(rng.below(static_cast<std::uint64_t>(n)))]++;
}

// One replicate refit; returns false when icenReg would drop it (singular design / bad fit).
inline bool icsp_bootstrap_one(const std::vector<double>& yL, const std::vector<double>& yR,
                               const Eigen::MatrixXd& x, const std::vector<int>& counts,
                               const IcspControls& ctrl, std::vector<double>& coef) {
    const int n = static_cast<int>(yL.size());
    const int p = static_cast<int>(x.cols());
    std::vector<int> idx;
    for (int i = 0; i < n; i++) if (counts[i] > 0) idx.push_back(i);
    const int m = static_cast<int>(idx.size());
    Eigen::MatrixXd xb(m, p);
    std::vector<double> lb(m), rb(m), wb(m);
    for (int r = 0; r < m; r++) {
        xb.row(r) = x.row(idx[r]);
        lb[r] = yL[idx[r]];
        rb[r] = yR[idx[r]];
        wb[r] = static_cast<double>(counts[idx[r]]);
    }
    if (!icsp_design_invertible(xb)) return false;
    IcspFitResult fb = icsp_fit_icph(lb, rb, xb, wb, ctrl);
    if (fb.status != 0) return false;
    coef = fb.coefficients;
    return true;
}

struct IcspPhResult {
    IcspFitResult fit;
    Eigen::MatrixXd bs_coef;      // B x p, NaN rows for dropped replicates
    Eigen::MatrixXd vcov;         // p x p, empty when no bootstrap
    int bs_dropped = 0;
};

// ic_sp(cbind(L, R) ~ x, model = "ph", bs_samples = B) for unit case weights.
// bs_counts: n x B multiplicities (R-compatible mode); when it has 0 columns,
// B = n_boot replicates are drawn natively from base_seed. num_threads only
// splits replicates across OpenMP threads; it never changes the result.
inline IcspPhResult icsp_ph(std::vector<double> yL, std::vector<double> yR, Eigen::MatrixXd x,
                            const Eigen::MatrixXi& bs_counts, int n_boot, std::uint64_t base_seed,
                            int num_threads = 1, const IcspControls& ctrl = IcspControls()) {
    IcspPhResult out;
    const int n = static_cast<int>(yL.size());
    if (static_cast<int>(yR.size()) != n || x.rows() != n) { out.fit.status = 3; return out; }
    for (int i = 0; i < n; i++) if (std::isnan(yR[i])) yR[i] = ICSP_POS_INF;  // makeIntervals(): NA right end -> Inf
    icsp_adjust_intervals(yL, yR);
    if (!icsp_design_invertible(x)) { out.fit.status = 2; return out; }
    icsp_center_columns(x);
    std::vector<double> w(n, 1.0);
    out.fit = icsp_fit_icph(yL, yR, x, w, ctrl);
    if (out.fit.status != 0) return out;
    const bool r_compat = bs_counts.cols() > 0;
    if (r_compat && bs_counts.rows() != n) { out.fit.status = 3; return out; }
    const int B = r_compat ? static_cast<int>(bs_counts.cols()) : std::max(0, n_boot);
    const int p = static_cast<int>(x.cols());
    if (B == 0 || p == 0) return out;
    out.bs_coef = Eigen::MatrixXd::Constant(B, p, std::numeric_limits<double>::quiet_NaN());
    if (num_threads < 1) num_threads = 1;
#ifdef _OPENMP
#pragma omp parallel for num_threads(num_threads) schedule(dynamic, 1) if(num_threads > 1)
#endif
    for (int b = 0; b < B; b++) {
        std::vector<int> counts(n);
        if (r_compat) {
            for (int i = 0; i < n; i++) counts[i] = bs_counts(i, b);
        } else {
            icsp_native_counts(n, base_seed, b, counts);
        }
        std::vector<double> coef;
        if (icsp_bootstrap_one(yL, yR, x, counts, ctrl, coef)) {
            for (int j = 0; j < p; j++) out.bs_coef(b, j) = coef[j];
        }
    }
    // cov(bsMat) over the complete replicates (two-pass, long-double sums as in R's cov()).
    std::vector<int> keep;
    for (int b = 0; b < B; b++) if (!std::isnan(out.bs_coef(b, 0))) keep.push_back(b);
    out.bs_dropped = B - static_cast<int>(keep.size());
    const int nk = static_cast<int>(keep.size());
    out.vcov = Eigen::MatrixXd::Constant(p, p, std::numeric_limits<double>::quiet_NaN());
    if (nk < 2) return out;
    std::vector<double> mean(p);
    for (int j = 0; j < p; j++) {
        long double s = 0.0L;
        for (int r = 0; r < nk; r++) s += out.bs_coef(keep[r], j);
        s /= nk;
        long double t = 0.0L;
        for (int r = 0; r < nk; r++) t += (out.bs_coef(keep[r], j) - s);
        s += t / nk;
        mean[j] = static_cast<double>(s);
    }
    for (int a = 0; a < p; a++) {
        for (int c = 0; c <= a; c++) {
            long double s = 0.0L;
            for (int r = 0; r < nk; r++)
                s += (out.bs_coef(keep[r], a) - mean[a]) * (out.bs_coef(keep[r], c) - mean[c]);
            const double v = static_cast<double>(s / (nk - 1));
            out.vcov(a, c) = v;
            out.vcov(c, a) = v;
        }
    }
    return out;
}
}  // namespace edi_icenreg

#endif  // EDI_ICENREG_IC_SP_H
