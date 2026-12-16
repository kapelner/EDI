#ifdef EDI_CORE_ONLY
#include "_helper_functions_core.h"
#include <stdexcept>
#else
// [[Rcpp::depends(RcppEigen)]]
#include "_helper_functions.h"
#endif
#include "robust_sandwich_engine.h"
#include <algorithm>
#include <cmath>
#include <limits>
#include <map>
#include <stdexcept>
#include <string>
#include <vector>

#ifndef EDI_CORE_ONLY
using namespace Rcpp;
#endif

// Shared HC / CR sandwich engine (v1.1.0-TODO-294 TODO-13; plan
// new_feature_plans/v1_1_0/hc_sandwich_standard_errors_all_classes.md, "The
// estimators", "Cluster designs", design points 2 and 4, "C++ machinery";
// owner rulings DECISION-v1.1.0-TODO-294a / b / c, 2026-12-03).
//
// V = B M B with bread B and meat M:
//   HC types:  M = sum_i omega_i s_i s_i'   (s_i = unit i's score)
//              omega as in sandwich:::meatHC (HC4/HC4m/HC5 use p = round(trace(H)),
//              HC4m gamma = (1, 1.5), HC5 k = 0.7, exactly sandwich 3.1's defaults).
//   CR0a/CR0b/CR1: M = c * sum_g u_g u_g', u_g = sum_{i in g} s_i, with c = 1 (CR0a,
//              Liang-Zeger = clubSandwich "CR0" = vcovCL(HC0, cadjust = FALSE)),
//              G/(G-1) (CR0b = vcovCL(HC0)), G/(G-1) * (n-1)/(n-k) (CR1 =
//              vcovCL(HC1) = clubSandwich "CR1S", NOT clubSandwich "CR1").
//   CR2a/CR2b/CR3: M = sum_g Xw_g' At_g r_g r_g' At_g' Xw_g, r the whitened working
//              residual, with the FULL block H_gg = Xw_g B Xw_g' (not its diagonal):
//                CR2a  At_g = (I - H_gg)^(-1/2)                       (whitened BM)
//                CR2b  At_g = [Theta_g (I - H_gg) Theta_g]^(-1/2) Theta_g (clubSandwich
//                      GLM form A_g = Theta^1/2 G^(-1/2) Theta^1/2 on raw residuals
//                      e = Theta^1/2 r, rewritten on the whitened scale)
//                CR3   At_g = (I - H_gg)^(-1)
//              Moore-Penrose: eigenvalues at or below eigen_tol * max(1, max eigenvalue)
//              are dropped. A block with none left contributes zero (ruling -294c).
// Bell-McCaffrey df (HC2 / CR2a / CR2b, contrast c): with w_g = At_g' Xw_g B c and
// u_g = (I - H)' E_g w_g, V = sum_g (u_g' eps)^2 is Satterthwaite-matched under
// eps ~ (0, sigma2 I + rho blockdiag(J_g)):  df = tr(K)^2 / ||K||_F^2, K = U' Omega U.
//   df_bell_mccaffrey: rho = 0 (working independence; clubSandwich "Satterthwaite",
//         dfadjust IK = FALSE).
//   df_imbens_kolesar: Imbens-Kolesar 2016 (dfadjust IK = TRUE, port of dfadjust 1.1.0):
//         rho = (sum_g (1'e_g)^2 - e'e) / (sum_g n_g^2 - n) (0 when the denominator is
//         0), sigma2 = max(e'e / n - rho, 0); unweighted OLS only. Without clusters
//         (HC2) dfadjust uses working independence, so df_imbens_kolesar = df_bell_mccaffrey there.
// K is never formed: U'U = D_wsq - V'(2B - BCB)V and U'Z = D_wsum - V'BF with
// C = Xw'Xw, so the traces cost O(G k^2 + k^3).

namespace edi_sandwich {

bool parse_sandwich_type(const std::string& name, SandwichType& out) {
	static const std::map<std::string, SandwichType> lookup = {
		{"HC0", SandwichType::HC0}, {"HC1", SandwichType::HC1}, {"HC2", SandwichType::HC2},
		{"HC3", SandwichType::HC3}, {"HC4", SandwichType::HC4}, {"HC4m", SandwichType::HC4m},
		{"HC5", SandwichType::HC5},
		{"CR0", SandwichType::CR0a}, {"CR0a", SandwichType::CR0a}, {"CR0b", SandwichType::CR0b},
		{"CR1", SandwichType::CR1},
		{"CR2", SandwichType::CR2b}, {"CR2a", SandwichType::CR2a}, {"CR2b", SandwichType::CR2b},
		{"CR3", SandwichType::CR3}
	};
	auto it = lookup.find(name);
	if (it == lookup.end()) return false;
	out = it->second;
	return true;
}

std::string sandwich_type_name(SandwichType type) {
	switch (type) {
		case SandwichType::HC0: return "HC0";
		case SandwichType::HC1: return "HC1";
		case SandwichType::HC2: return "HC2";
		case SandwichType::HC3: return "HC3";
		case SandwichType::HC4: return "HC4";
		case SandwichType::HC4m: return "HC4m";
		case SandwichType::HC5: return "HC5";
		case SandwichType::CR0a: return "CR0a";
		case SandwichType::CR0b: return "CR0b";
		case SandwichType::CR1: return "CR1";
		case SandwichType::CR2a: return "CR2a";
		case SandwichType::CR2b: return "CR2b";
		case SandwichType::CR3: return "CR3";
	}
	return "";
}

bool sandwich_type_is_cluster(SandwichType type) {
	return type == SandwichType::CR0a || type == SandwichType::CR0b || type == SandwichType::CR1 ||
	       type == SandwichType::CR2a || type == SandwichType::CR2b || type == SandwichType::CR3;
}

bool sandwich_type_needs_leverage(SandwichType type) {
	return !(type == SandwichType::HC0 || type == SandwichType::HC1 || type == SandwichType::CR0a ||
	         type == SandwichType::CR0b || type == SandwichType::CR1);
}

double bell_mccaffrey_df(const Eigen::MatrixXd& Xw, const Eigen::MatrixXd& bread,
                         const Eigen::VectorXd& wsq, const Eigen::VectorXd& wsum,
                         const Eigen::MatrixXd& V, const Eigen::MatrixXd& F,
                         double rho, double sigma2) {
	// K = Delta + V'Q1 + P2'V with
	//   Delta = diag(sigma2 wsq + rho wsum^2),
	//   Q1 = -sigma2 M V - rho L D + rho L L' V,  P2 = -rho L D,
	//   M = 2B - BCB, L = BF, D = diag(wsum).
	const Eigen::MatrixXd B = 0.5 * (bread + bread.transpose());
	const Eigen::MatrixXd C = Xw.transpose() * Xw;
	const Eigen::MatrixXd M = 2.0 * B - B * C * B;
	Eigen::VectorXd delta = sigma2 * wsq;
	Eigen::MatrixXd Q1 = -sigma2 * (M * V);
	Eigen::MatrixXd P2 = Eigen::MatrixXd::Zero(V.rows(), V.cols());
	if (rho != 0.0) {
		const Eigen::MatrixXd L = B * F;
		const Eigen::MatrixXd LD = L * wsum.asDiagonal();
		delta += rho * wsum.cwiseAbs2();
		Q1 += -rho * LD + rho * (L * (L.transpose() * V));
		P2 = -rho * LD;
	}
	const Eigen::VectorXd xdiag = V.cwiseProduct(Q1).colwise().sum().transpose() +
	                              P2.cwiseProduct(V).colwise().sum().transpose(); // diag of V'Q1 + P2'V
	const double tr_K = delta.sum() + xdiag.sum();
	const Eigen::MatrixXd Q1Vt = Q1 * V.transpose();
	const Eigen::MatrixXd Q1P2t = Q1 * P2.transpose();
	const Eigen::MatrixXd VVt = V * V.transpose();
	const Eigen::MatrixXd VP2t = V * P2.transpose();
	const double tr_X2 = Q1Vt.cwiseProduct(Q1Vt.transpose()).sum() +
	                     2.0 * Q1P2t.cwiseProduct(VVt.transpose()).sum() +
	                     VP2t.cwiseProduct(VP2t.transpose()).sum();
	const double frob_sq = delta.squaredNorm() + 2.0 * delta.dot(xdiag) + tr_X2;
	return tr_K * tr_K / frob_sq;
}

SandwichResult compute_robust_sandwich(const SandwichInput& in) {
	const double nan = std::numeric_limits<double>::quiet_NaN();
	if (in.bread == nullptr) throw std::invalid_argument("bread is required");
	const Eigen::MatrixXd& bread = *in.bread;
	const int k = static_cast<int>(bread.rows());
	if (k < 1 || bread.cols() != k) throw std::invalid_argument("bread must be a non-empty square matrix");
	if (!bread.allFinite()) throw std::invalid_argument("non-finite bread");

	const SandwichType type = in.type;
	const bool is_cluster = sandwich_type_is_cluster(type);
	const bool needs_lev = sandwich_type_needs_leverage(type);
	const bool adjusted_cr = (type == SandwichType::CR2a || type == SandwichType::CR2b || type == SandwichType::CR3);
	const std::string tname = sandwich_type_name(type);

	if (needs_lev && in.Xw == nullptr) {
		throw std::invalid_argument(tname + " needs the leverage of a hat matrix, which this fit does not define "
		                            "(Xw = NULL); only HC0, HC1, CR0a, CR0b and CR1 are available");
	}
	if (!in.cluster_codes.empty() &&
	    (type == SandwichType::HC4 || type == SandwichType::HC4m || type == SandwichType::HC5)) {
		throw std::invalid_argument(tname + " has no standard cluster version (its weights are per-unit "
		                            "functions of h_ii); use a CR type on a cluster design");
	}
	if (is_cluster && in.cluster_codes.empty()) {
		throw std::invalid_argument(tname + " needs cluster ids");
	}
	if (adjusted_cr && in.resid == nullptr) {
		throw std::invalid_argument(tname + " needs the (whitened working) residuals");
	}
	if (type == SandwichType::CR2b && in.theta == nullptr) {
		throw std::invalid_argument("CR2b (and its alias CR2) needs theta = V(mu) / prior weight per unit "
		                            "(all 1 for an unweighted OLS fit); use CR2a for the whitened form");
	}

	int n = -1;
	if (in.scores != nullptr) n = static_cast<int>(in.scores->rows());
	else if (in.Xw != nullptr) n = static_cast<int>(in.Xw->rows());
	if (n < 1) throw std::invalid_argument("need scores, or Xw and resid, with at least one row");
	if (in.scores != nullptr) {
		if (in.scores->rows() != n || in.scores->cols() != k) throw std::invalid_argument("scores must be n x k with k = ncol(bread)");
		if (!in.scores->allFinite()) throw std::invalid_argument("non-finite scores");
	}
	if (in.Xw != nullptr) {
		if (in.Xw->rows() != n || in.Xw->cols() != k) throw std::invalid_argument("Xw must be n x k with k = ncol(bread)");
		if (!in.Xw->allFinite()) throw std::invalid_argument("non-finite Xw");
	}
	if (in.resid != nullptr) {
		if (in.resid->size() != n) throw std::invalid_argument("resid must have length n");
		if (!in.resid->allFinite()) throw std::invalid_argument("non-finite residuals");
	}
	if (!std::isfinite(in.theta_rho) || !(in.theta_rho > -1.0) || !(in.theta_rho < 1.0)) {
		throw std::invalid_argument("theta_rho must be in (-1, 1)");
	}
	if (in.theta != nullptr) {
		if (in.theta->size() != n) throw std::invalid_argument("theta must have length n");
		if (!in.theta->allFinite() || !(in.theta->minCoeff() > 0.0)) throw std::invalid_argument("theta must be finite and positive");
	}
	if (is_cluster) {
		if (static_cast<int>(in.cluster_codes.size()) != n) throw std::invalid_argument("cluster ids must have length n");
		if (in.n_clusters < 1) throw std::invalid_argument("no clusters");
		for (int c : in.cluster_codes) {
			if (c < 0 || c >= in.n_clusters) throw std::invalid_argument("cluster code out of range");
		}
	}
	if (in.contrast != nullptr && in.contrast->size() != k) throw std::invalid_argument("contrast must have length k");

	Eigen::MatrixXd S;
	if (!adjusted_cr) {
		if (in.scores != nullptr) {
			S = *in.scores;
		} else {
			if (in.Xw == nullptr || in.resid == nullptr) throw std::invalid_argument("need scores, or Xw and resid");
			S = in.Xw->array().colwise() * in.resid->array();
		}
	}

	SandwichResult out;
	out.n = n;
	out.k = k;
	out.df_residual = static_cast<double>(n - k);
	out.df_clusters = nan;
	out.df_bell_mccaffrey = nan;
	out.df_imbens_kolesar = nan;
	out.ik_rho = nan;
	out.ik_sigma2 = nan;
	out.n_clusters = is_cluster ? in.n_clusters : 0;

	if (!is_cluster) {
		Eigen::VectorXd omega = Eigen::VectorXd::Ones(n);
		if (type == SandwichType::HC1) {
			omega.setConstant(static_cast<double>(n) / static_cast<double>(n - k));
		} else if (needs_lev) {
			const Eigen::MatrixXd& X = *in.Xw;
			if (in.hat != nullptr) {
				if (in.hat->size() != n) throw std::invalid_argument("hat must have length n");
				if (!in.hat->allFinite()) throw std::invalid_argument("non-finite hat diagonal");
			}
			const Eigen::VectorXd h = (in.hat != nullptr) ? Eigen::VectorXd(*in.hat)
			                                              : Eigen::VectorXd((X * bread).cwiseProduct(X).rowwise().sum());
			out.hat = h;
			const double lev_tol = 1.0 - std::sqrt(std::numeric_limits<double>::epsilon());
			for (int i = 0; i < n; ++i) if (!(h[i] <= lev_tol)) out.leverage_one_units.push_back(i);
			const double p_round = static_cast<double>(std::lround(h.sum()));
			const double h_max = h.maxCoeff();
			const bool clamp = in.one_minus_h_floor > 0.0;
			for (int i = 0; i < n; ++i) {
				const double one_m_h = clamp ? std::max(1.0 - h[i], in.one_minus_h_floor) : 1.0 - h[i];
				const double nh_p = static_cast<double>(n) * h[i] / p_round;
				switch (type) {
					case SandwichType::HC2: omega[i] = 1.0 / one_m_h; break;
					case SandwichType::HC3: omega[i] = 1.0 / (one_m_h * one_m_h); break;
					case SandwichType::HC4: omega[i] = std::pow(one_m_h, -std::min(4.0, nh_p)); break;
					case SandwichType::HC4m: omega[i] = std::pow(one_m_h, -(std::min(1.0, nh_p) + std::min(1.5, nh_p))); break;
					case SandwichType::HC5: {
						const double alpha = std::min(nh_p, std::max(4.0, static_cast<double>(n) * 0.7 * h_max / p_round));
						omega[i] = 1.0 / std::sqrt(std::pow(one_m_h, alpha));
						break;
					}
					default: break;
				}
			}
		}
		out.omega = omega;
		if (!out.leverage_one_units.empty() && !(in.one_minus_h_floor > 0.0)) {
			out.meat = Eigen::MatrixXd::Constant(k, k, nan);
			out.vcov = Eigen::MatrixXd::Constant(k, k, nan);
			return out;
		}
		out.meat = (S.array().colwise() * omega.array()).matrix().transpose() * S;
		if (type == SandwichType::HC2 && in.contrast != nullptr) {
			// Each unit is its own cluster: wsum_i = w_i, F = Xw'.
			const Eigen::MatrixXd& X = *in.Xw;
			const Eigen::VectorXd Bc = bread * (*in.contrast);
			const Eigen::VectorXd w = (X * Bc).cwiseProduct(omega.cwiseSqrt());
			const Eigen::MatrixXd V = (X.array().colwise() * w.array()).matrix().transpose(); // k x n
			const Eigen::MatrixXd F0 = Eigen::MatrixXd::Zero(k, n);
			out.df_bell_mccaffrey = bell_mccaffrey_df(X, bread, w.cwiseAbs2(), w, V, F0, 0.0, 1.0);
			// dfadjust without clusters uses working independence even with IK = TRUE.
			if (in.unweighted_ols) out.df_imbens_kolesar = out.df_bell_mccaffrey;
		}
	} else {
		const int G = in.n_clusters;
		out.df_clusters = static_cast<double>(G - 1);
		if (!adjusted_cr) {
			Eigen::MatrixXd U = Eigen::MatrixXd::Zero(G, k);
			for (int i = 0; i < n; ++i) U.row(in.cluster_codes[i]) += S.row(i);
			out.meat = U.transpose() * U;
			const double Gd = static_cast<double>(G);
			if (type == SandwichType::CR0b) {
				out.meat *= Gd / (Gd - 1.0);
			} else if (type == SandwichType::CR1) {
				out.meat *= (Gd / (Gd - 1.0)) * (static_cast<double>(n - 1) / static_cast<double>(n - k));
			}
		} else {
			const Eigen::MatrixXd& X = *in.Xw;
			const Eigen::VectorXd& e = *in.resid;
			std::vector<std::vector<int>> members(G);
			for (int i = 0; i < n; ++i) members[in.cluster_codes[i]].push_back(i);
			const bool want_df = (type != SandwichType::CR3 && in.contrast != nullptr);
			Eigen::VectorXd Bc, wsq, wsum;
			Eigen::MatrixXd V, F;
			if (want_df) {
				Bc = bread * (*in.contrast);
				wsq = Eigen::VectorXd::Zero(G);
				wsum = Eigen::VectorXd::Zero(G);
				V = Eigen::MatrixXd::Zero(k, G);
				F = Eigen::MatrixXd::Zero(k, G);
			}
			out.meat = Eigen::MatrixXd::Zero(k, k);
			if (in.keep_adjustments) out.adjustments.resize(G);
			for (int g = 0; g < G; ++g) {
				const std::vector<int>& idx = members[g];
				const int ng = static_cast<int>(idx.size());
				if (ng == 0) {
					if (in.keep_adjustments) out.adjustments[g] = Eigen::MatrixXd(0, 0);
					continue;
				}
				Eigen::MatrixXd Xg(ng, k);
				Eigen::VectorXd eg(ng);
				Eigen::VectorXd thg = Eigen::VectorXd::Ones(ng);
				for (int r = 0; r < ng; ++r) {
					Xg.row(r) = X.row(idx[r]);
					eg[r] = e[idx[r]];
					if (type == SandwichType::CR2b) thg[r] = (*in.theta)[idx[r]];
				}
				Eigen::MatrixXd Mg = Eigen::MatrixXd::Identity(ng, ng) - Xg * bread * Xg.transpose();
				Mg = 0.5 * (Mg + Mg.transpose());
				// CR2b's Theta_g: diag(theta_g), or with an exchangeable working correlation (theta_rho != 0,
				// v1.1.0-TODO-294 TODO-6) the GEE working covariance diag(sqrt(theta)) R(rho) diag(sqrt(theta)).
				const bool block_theta = (type == SandwichType::CR2b && in.theta_rho != 0.0 && ng > 1);
				Eigen::MatrixXd Tg;
				if (block_theta) {
					const Eigen::VectorXd sq = thg.cwiseSqrt();
					Tg = Eigen::MatrixXd::Constant(ng, ng, in.theta_rho);
					Tg.diagonal().setOnes();
					Tg = sq.asDiagonal() * Tg * sq.asDiagonal();
					Mg = Tg * Mg * Tg;
					Mg = 0.5 * (Mg + Mg.transpose());
				} else if (type == SandwichType::CR2b) {
					Mg = thg.asDiagonal() * Mg * thg.asDiagonal();
				}
				Eigen::SelfAdjointEigenSolver<Eigen::MatrixXd> es(Mg);
				if (es.info() != Eigen::Success) throw std::runtime_error("eigendecomposition of I - H_gg failed");
				const Eigen::VectorXd& lam = es.eigenvalues();
				const Eigen::MatrixXd& vec = es.eigenvectors();
				const double cutoff = in.eigen_tol * std::max(1.0, lam.maxCoeff());
				Eigen::VectorXd f = Eigen::VectorXd::Zero(ng);
				int n_keep = 0;
				for (int r = 0; r < ng; ++r) {
					if (lam[r] > cutoff) {
						f[r] = (type == SandwichType::CR3) ? 1.0 / lam[r] : 1.0 / std::sqrt(lam[r]);
						++n_keep;
					}
				}
				if (n_keep == 0) out.zero_block_clusters.push_back(g);
				Eigen::MatrixXd Ag = vec * f.asDiagonal() * vec.transpose();
				if (block_theta) Ag = Ag * Tg;
				else if (type == SandwichType::CR2b) Ag = Ag * thg.asDiagonal();
				const Eigen::VectorXd sg = Xg.transpose() * (Ag * eg);
				out.meat.noalias() += sg * sg.transpose();
				if (want_df) {
					const Eigen::VectorXd wg = Ag.transpose() * (Xg * Bc);
					wsq[g] = wg.squaredNorm();
					wsum[g] = wg.sum();
					V.col(g) = Xg.transpose() * wg;
					F.col(g) = Xg.colwise().sum().transpose();
				}
				if (in.keep_adjustments) out.adjustments[g] = Ag;
			}
			if (want_df) {
				out.df_bell_mccaffrey = bell_mccaffrey_df(X, bread, wsq, wsum, V, F, 0.0, 1.0);
				if (in.unweighted_ols) {
					// Imbens-Kolesar working model, as dfadjust::dfadjustSE(IK = TRUE, rho0 = FALSE).
					const double ssr = e.squaredNorm();
					double den = -static_cast<double>(n);
					double sum_cl_sq = 0.0;
					for (int g = 0; g < G; ++g) {
						const double ng = static_cast<double>(members[g].size());
						den += ng * ng;
						double sg = 0.0;
						for (int i : members[g]) sg += e[i];
						sum_cl_sq += sg * sg;
					}
					const double rho = (den > 0.0) ? (sum_cl_sq - ssr) / den : 0.0;
					const double sigma2 = std::max(ssr / static_cast<double>(n) - rho, 0.0);
					out.ik_rho = rho;
					out.ik_sigma2 = sigma2;
					out.df_imbens_kolesar = bell_mccaffrey_df(X, bread, wsq, wsum, V, F, rho, sigma2);
				}
			}
		}
	}
	Eigen::MatrixXd vcov = bread * out.meat * bread.transpose();
	out.vcov = 0.5 * (vcov + vcov.transpose());
	return out;
}

} // namespace edi_sandwich

#ifndef EDI_CORE_ONLY
namespace {

// Maps an R vector of cluster ids (factor / integer / double / character /
// logical) onto 0-based codes, ordered by sorted id value. NA ids are refused.
int robust_sandwich_encode_clusters(SEXP ids, int n, std::vector<int>& codes) {
	if (Rf_length(ids) != n) Rcpp::stop("cluster_ids must have length n = %d", n);
	codes.assign(n, 0);
	switch (TYPEOF(ids)) {
		case INTSXP:
		case LGLSXP: {
			const int* v = (TYPEOF(ids) == INTSXP) ? INTEGER(ids) : LOGICAL(ids);
			std::map<int, int> lev;
			for (int i = 0; i < n; ++i) {
				if (v[i] == NA_INTEGER) Rcpp::stop("cluster_ids must not contain NA");
				lev.emplace(v[i], 0);
			}
			int c = 0;
			for (auto& kv : lev) kv.second = c++;
			for (int i = 0; i < n; ++i) codes[i] = lev[v[i]];
			return c;
		}
		case REALSXP: {
			const double* v = REAL(ids);
			std::map<double, int> lev;
			for (int i = 0; i < n; ++i) {
				if (ISNAN(v[i])) Rcpp::stop("cluster_ids must not contain NA");
				lev.emplace(v[i], 0);
			}
			int c = 0;
			for (auto& kv : lev) kv.second = c++;
			for (int i = 0; i < n; ++i) codes[i] = lev[v[i]];
			return c;
		}
		case STRSXP: {
			std::map<std::string, int> lev;
			for (int i = 0; i < n; ++i) {
				if (STRING_ELT(ids, i) == NA_STRING) Rcpp::stop("cluster_ids must not contain NA");
				lev.emplace(std::string(CHAR(STRING_ELT(ids, i))), 0);
			}
			int c = 0;
			for (auto& kv : lev) kv.second = c++;
			for (int i = 0; i < n; ++i) codes[i] = lev[std::string(CHAR(STRING_ELT(ids, i)))];
			return c;
		}
		default:
			Rcpp::stop("cluster_ids must be a factor, integer, numeric, character or logical vector");
	}
	return 0;
}

Eigen::VectorXi robust_sandwich_one_based(const std::vector<int>& v) {
	Eigen::VectorXi out(static_cast<int>(v.size()));
	for (size_t i = 0; i < v.size(); ++i) out[static_cast<int>(i)] = v[i] + 1;
	return out;
}

} // namespace

// Refs: v1.1.0-TODO-294 TODO-13
//' Heteroskedasticity- and cluster-robust sandwich covariance (shared engine)
//'
//' The one kernel behind every \code{se_type}: from a
//' fit's \code{sandwich_parts} it forms \eqn{V = B M B} for HC0, HC1, HC2, HC3,
//' HC4, HC4m, HC5 (unit level) or CR0a, CR0b, CR1, CR2a, CR2b, CR3 (clustered).
//' The leverage types form the hat diagonal (HC2-HC5, HC4m) or each cluster's
//' full block \eqn{H_{gg} = X_{w,g} B X_{w,g}'} (CR2a, CR2b, CR3) from \code{Xw}
//' and \code{bread}, with Moore-Penrose inverse (square) roots; a cluster whose
//' block has no positive eigenvalue contributes zero and is counted in
//' \code{zero_block_clusters}. HC weights follow \code{sandwich:::meatHC}
//' (HC4m \eqn{\gamma = (1, 1.5)}, HC5 \eqn{k = 0.7}, \eqn{p = } round(trace(H))).
//' CR0a (alias CR0) has no small-sample factor (clubSandwich \code{"CR0"}); CR0b
//' is CR0a times \eqn{G/(G-1)} (\code{sandwich::vcovCL(type = "HC0")}); CR1 is
//' CR0a times \eqn{G/(G-1) \cdot (n-1)/(n-k)} (\code{vcovCL(type = "HC1")},
//' clubSandwich \code{"CR1S"}). CR2a is the whitened Bell-McCaffrey adjustment
//' \eqn{(I - H_{gg})^{-1/2}}; CR2b (alias CR2) is clubSandwich's
//' variance-weighted form \eqn{\Theta^{1/2}[\Theta(I - H_{gg})\Theta]^{-1/2}\Theta^{1/2}},
//' \eqn{\Theta = V(\mu)}; they coincide when \eqn{\Theta} is constant within clusters.
//'
//' @param scores n x k per-unit score matrix, or \code{NULL} to use
//'   \code{Xw * resid} (OLS / GLM working scores).
//' @param resid Length-n whitened working residuals (\eqn{(y - \mu)/\sqrt{V(\mu)}}
//'   for a GLM, \eqn{y - X\hat\beta} for OLS); needed for CR2a / CR2b / CR3 and
//'   when \code{scores} is \code{NULL}.
//' @param Xw n x k weighted design (X for OLS, \eqn{W^{1/2}X} for a GLM), or
//'   \code{NULL} for a fit without a hat matrix (then only HC0, HC1, CR0a, CR0b, CR1).
//' @param bread k x k bread.
//' @param type One of \code{"HC0"}, \code{"HC1"}, \code{"HC2"}, \code{"HC3"},
//'   \code{"HC4"}, \code{"HC4m"}, \code{"HC5"}, \code{"CR0"} (= \code{"CR0a"}),
//'   \code{"CR0a"}, \code{"CR0b"}, \code{"CR1"}, \code{"CR2"} (= \code{"CR2b"}),
//'   \code{"CR2a"}, \code{"CR2b"}, \code{"CR3"}.
//' @param cluster_ids Length-n cluster ids (required for CR types; HC4, HC4m and
//'   HC5 are refused when given).
//' @param contrast Optional length-k contrast; for HC2, CR2a and CR2b the
//'   Bell-McCaffrey df of \eqn{c'\hat\beta} are returned.
//' @param theta Length-n \eqn{V(\mu_i)}/prior weight (all 1 for OLS); required by
//'   CR2b / CR2.
//' @param theta_rho An exchangeable working correlation within each cluster (a GEE fit,
//'   in (-1, 1)); CR2b's \eqn{\Theta_g} is then the working covariance
//'   \eqn{\mathrm{diag}(\sqrt\theta_g) R(\rho) \mathrm{diag}(\sqrt\theta_g)}, as
//'   \code{clubSandwich::vcovCR()} on a \code{geepack::geeglm} fit. 0 (default): \eqn{\mathrm{diag}(\theta_g)}.
//' @param df_type Which df \code{df_bm} reports: \code{"bell_mccaffrey"} (working
//'   independence, the default) or \code{"imbens_kolesar"} (Imbens-Kolesar, unweighted OLS only).
//' @param unweighted_ols \code{TRUE} when the inputs come from an unweighted OLS
//'   fit; \code{df_imbens_kolesar} is computed only then.
//' @param return_omega Return the per-unit HC multipliers and hat diagonal.
//' @param return_adjustments Return the per-cluster whitened-scale adjustment matrices.
//' @param warn Warn (and return NA) on leverage one.
//' @return A list: \code{vcov}, \code{meat}, \code{type} (resolved name),
//'   \code{n}, \code{k}, \code{n_clusters}, \code{df_residual} (n - k),
//'   \code{df_clusters} (G - 1, CR types), \code{df_bell_mccaffrey}, \code{df_imbens_kolesar},
//'   \code{df_bm} (the one \code{df_type} selects), \code{ik_rho}, \code{ik_sigma2}
//'   (df_imbens_kolesar's working-model estimates), \code{na_reason} (\code{NA} or
//'   \code{"leverage_one"}), \code{leverage_one_units}, \code{zero_block_clusters}
//'   (1-based), and on request \code{omega}, \code{hat}, \code{adjustments}.
//' @keywords internal
//' @noRd
// [[Rcpp::export]]
List hc_meat_cpp(Rcpp::Nullable<Rcpp::NumericMatrix> scores,
                 Rcpp::Nullable<Rcpp::NumericVector> resid,
                 Rcpp::Nullable<Rcpp::NumericMatrix> Xw,
                 const Eigen::Map<Eigen::MatrixXd> bread,
                 std::string type,
                 Rcpp::Nullable<Rcpp::RObject> cluster_ids = R_NilValue,
                 Rcpp::Nullable<Rcpp::NumericVector> contrast = R_NilValue,
                 Rcpp::Nullable<Rcpp::NumericVector> theta = R_NilValue,
                 std::string df_type = "bell_mccaffrey",
                 bool unweighted_ols = false,
                 bool return_omega = false,
                 bool return_adjustments = false,
                 bool warn = true,
                 double theta_rho = 0.0) {
	edi_sandwich::SandwichInput in;
	in.theta_rho = theta_rho;
	if (!edi_sandwich::parse_sandwich_type(type, in.type)) {
		Rcpp::stop("unknown sandwich type \"%s\"; use HC0, HC1, HC2, HC3, HC4, HC4m, HC5, CR0, CR0a, CR0b, CR1, CR2, CR2a, CR2b or CR3", type);
	}
	if (df_type != "bell_mccaffrey" && df_type != "imbens_kolesar") Rcpp::stop("df_type must be \"bell_mccaffrey\" or \"imbens_kolesar\"");
	const std::string resolved = edi_sandwich::sandwich_type_name(in.type);
	if (df_type == "imbens_kolesar" && !unweighted_ols) {
		Rcpp::stop("df_type = \"imbens_kolesar\" (dfadjust IK = TRUE) is defined for unweighted OLS fits only; "
		           "pass unweighted_ols = TRUE for an OLS fit, or use df_type = \"bell_mccaffrey\"");
	}
	Eigen::MatrixXd bread_m = bread;
	Eigen::MatrixXd scores_m, Xw_m;
	Eigen::VectorXd resid_v, contrast_v, theta_v;
	if (scores.isNotNull()) { scores_m = Rcpp::as<Eigen::MatrixXd>(scores.get()); in.scores = &scores_m; }
	if (Xw.isNotNull()) { Xw_m = Rcpp::as<Eigen::MatrixXd>(Xw.get()); in.Xw = &Xw_m; }
	if (resid.isNotNull()) { resid_v = Rcpp::as<Eigen::VectorXd>(resid.get()); in.resid = &resid_v; }
	if (contrast.isNotNull()) { contrast_v = Rcpp::as<Eigen::VectorXd>(contrast.get()); in.contrast = &contrast_v; }
	if (theta.isNotNull()) { theta_v = Rcpp::as<Eigen::VectorXd>(theta.get()); in.theta = &theta_v; }
	in.bread = &bread_m;
	in.keep_adjustments = return_adjustments;
	in.unweighted_ols = unweighted_ols;
	if (cluster_ids.isNotNull()) {
		const int n = in.scores ? static_cast<int>(scores_m.rows()) : (in.Xw ? static_cast<int>(Xw_m.rows()) : -1);
		if (n < 1) Rcpp::stop("need scores, or Xw and resid");
		in.n_clusters = robust_sandwich_encode_clusters(cluster_ids.get(), n, in.cluster_codes);
	}

	edi_sandwich::SandwichResult res;
	try {
		res = edi_sandwich::compute_robust_sandwich(in);
	} catch (const std::exception& ex) {
		Rcpp::stop(ex.what());
	}

	const bool is_cluster = edi_sandwich::sandwich_type_is_cluster(in.type);
	std::string na_reason;
	if (!res.leverage_one_units.empty()) {
		na_reason = "leverage_one";
		if (warn) {
			Rcpp::warning("%s is undefined: %d unit(s) have leverage h_ii = 1; returning NA (leverage_one)",
			              resolved, static_cast<int>(res.leverage_one_units.size()));
		}
	}
	auto na_if_nan = [](double x) { return std::isnan(x) ? NA_REAL : x; };
	const double df_bm = (df_type == "imbens_kolesar") ? res.df_imbens_kolesar : res.df_bell_mccaffrey;

	List out = List::create(
		Named("vcov") = res.vcov,
		Named("meat") = res.meat,
		Named("type") = resolved,
		Named("n") = res.n,
		Named("k") = res.k,
		Named("n_clusters") = is_cluster ? res.n_clusters : NA_INTEGER,
		Named("df_residual") = res.df_residual,
		Named("df_clusters") = na_if_nan(res.df_clusters),
		Named("df_bell_mccaffrey") = na_if_nan(res.df_bell_mccaffrey),
		Named("df_imbens_kolesar") = na_if_nan(res.df_imbens_kolesar),
		Named("df_bm") = na_if_nan(df_bm),
		Named("ik_rho") = na_if_nan(res.ik_rho),
		Named("ik_sigma2") = na_if_nan(res.ik_sigma2),
		Named("na_reason") = na_reason.empty() ? Rcpp::CharacterVector::create(NA_STRING) : Rcpp::CharacterVector::create(na_reason),
		Named("leverage_one_units") = robust_sandwich_one_based(res.leverage_one_units),
		Named("zero_block_clusters") = robust_sandwich_one_based(res.zero_block_clusters)
	);
	if (return_omega && !is_cluster) {
		out["omega"] = res.omega;
		out["hat"] = res.hat.size() > 0 ? Rcpp::wrap(res.hat) : R_NilValue;
	}
	if (return_adjustments && is_cluster) {
		List adj(static_cast<int>(res.adjustments.size()));
		for (size_t g = 0; g < res.adjustments.size(); ++g) adj[static_cast<int>(g)] = res.adjustments[g];
		out["adjustments"] = adj;
	}
	return out;
}

// ---------------------------------------------------------------------------
// C++ ports of the R helpers in R/helper_robust_sandwich.R (v1.1.0-TODO-294
// TODO-13). Same inputs, same outputs, same NULL / NA conditions, so the R
// callers can switch to them after the next rebuild and the R versions can be
// deleted.
// ---------------------------------------------------------------------------

namespace {

bool robust_sandwich_solve_like_r(const Eigen::MatrixXd& A, Eigen::MatrixXd& inv) {
	// base::solve() refuses a (computationally) singular matrix: LAPACK dgesv,
	// then reciprocal condition number (1-norm) below .Machine$double.eps.
	if (A.rows() == 0 || A.rows() != A.cols() || !A.allFinite()) return false;
	Eigen::PartialPivLU<Eigen::MatrixXd> lu(A);
	const double rc = lu.rcond();
	if (!(rc >= std::numeric_limits<double>::epsilon())) return false;
	inv = lu.inverse();
	return inv.allFinite();
}

} // namespace

//' HC0 meat from residuals (C++ port of robust_sandwich_meat_from_residuals)
//'
//' \code{crossprod(X, X * residuals^2)}; \code{NULL} for an empty / mismatched /
//' non-finite input.
//' @keywords internal
//' @noRd
// [[Rcpp::export]]
SEXP robust_sandwich_meat_cpp(const Eigen::Map<Eigen::MatrixXd> X, const Eigen::Map<Eigen::VectorXd> residuals) {
	if (X.rows() == 0 || X.cols() == 0 || residuals.size() != X.rows()) return R_NilValue;
	if (!X.allFinite() || !residuals.allFinite()) return R_NilValue;
	Eigen::MatrixXd Xm = X;
	Eigen::VectorXd r = residuals;
	Eigen::MatrixXd bread = Eigen::MatrixXd::Identity(Xm.cols(), Xm.cols());
	edi_sandwich::SandwichInput in;
	in.Xw = &Xm;
	in.resid = &r;
	in.bread = &bread;
	in.type = edi_sandwich::SandwichType::HC0;
	return Rcpp::wrap(edi_sandwich::compute_robust_sandwich(in).meat);
}

//' HC0 sandwich variance of one coefficient (C++ port of
//' robust_sandwich_variance_from_xtwx)
//'
//' Bread \eqn{(X'WX)^{-1}}, meat \code{crossprod(X, X * residuals^2)}; returns
//' the j-th diagonal of the sandwich, or \code{NA} when the inputs are unusable,
//' \code{XtWX} is singular, or the variance is negative / below
//' \code{.Machine$double.eps} (not estimable).
//' @keywords internal
//' @noRd
// [[Rcpp::export]]
double robust_sandwich_variance_from_xtwx_cpp(const Eigen::Map<Eigen::MatrixXd> X,
                                              const Eigen::Map<Eigen::VectorXd> residuals,
                                              const Eigen::Map<Eigen::MatrixXd> XtWX,
                                              int j) {
	const int k = static_cast<int>(X.cols());
	if (X.rows() == 0 || k == 0 || residuals.size() != X.rows()) return NA_REAL;
	if (!X.allFinite() || !residuals.allFinite()) return NA_REAL;
	Eigen::MatrixXd bread;
	if (!robust_sandwich_solve_like_r(XtWX, bread)) return NA_REAL;
	if (bread.rows() != k) return NA_REAL; // robust_sandwich_vcov(): bread and meat dims must agree
	Eigen::MatrixXd Xm = X;
	Eigen::VectorXd r = residuals;
	edi_sandwich::SandwichInput in;
	in.Xw = &Xm;
	in.resid = &r;
	in.bread = &bread;
	in.type = edi_sandwich::SandwichType::HC0;
	edi_sandwich::SandwichResult res = edi_sandwich::compute_robust_sandwich(in);
	if (!res.vcov.allFinite()) return NA_REAL;
	if (j < 1 || j > k) return NA_REAL;
	const double ssq = res.vcov(j - 1, j - 1);
	if (!std::isfinite(ssq) || ssq < 0.0) return NA_REAL;
	if (ssq < std::numeric_limits<double>::epsilon()) return NA_REAL;
	return ssq;
}

// Refs: v1.0.6-TODO-22
//' CR2 (Bell-McCaffrey) cluster-robust variance of one OLS coefficient (C++
//' port of cluster_robust_cr2_variance)
//'
//' Returns \code{list(ssq, df, vcov)}: the CR2 variance of coefficient j, the
//' Bell-McCaffrey (Satterthwaite, working independence) df (G - 1 when that is
//' not finite / positive), and the full CR2 covariance; \code{NULL} when not
//' estimable (fewer than 3 clusters, non-finite input, singular X'X, or a
//' variance at the noise floor of the fit, relative to the scale of y).
//' @keywords internal
//' @noRd
// [[Rcpp::export]]
SEXP cluster_robust_cr2_variance_cpp(const Eigen::Map<Eigen::MatrixXd> X,
                                     const Eigen::Map<Eigen::VectorXd> y,
                                     const Eigen::Map<Eigen::VectorXd> coef_hat,
                                     SEXP cluster,
                                     int j) {
	const int n = static_cast<int>(X.rows());
	const int k = static_cast<int>(X.cols());
	if (Rf_length(cluster) != n || y.size() != n) return R_NilValue;
	if (TYPEOF(cluster) == STRSXP) {
		for (int i = 0; i < n; ++i) if (STRING_ELT(cluster, i) == NA_STRING) return R_NilValue;
	} else if (TYPEOF(cluster) == INTSXP) {
		for (int i = 0; i < n; ++i) if (INTEGER(cluster)[i] == NA_INTEGER) return R_NilValue;
	} else if (TYPEOF(cluster) == REALSXP) {
		for (int i = 0; i < n; ++i) if (ISNAN(REAL(cluster)[i])) return R_NilValue;
	}
	if (!X.allFinite() || !y.allFinite() || !coef_hat.allFinite()) return R_NilValue;
	if (coef_hat.size() != k || j < 1 || j > k) return R_NilValue;
	std::vector<int> codes;
	const int G = robust_sandwich_encode_clusters(cluster, n, codes);
	if (G < 3) return R_NilValue;
	Eigen::MatrixXd Xm = X;
	Eigen::MatrixXd bread;
	if (!robust_sandwich_solve_like_r(Xm.transpose() * Xm, bread)) return R_NilValue;
	Eigen::VectorXd e = y - Xm * coef_hat;
	Eigen::VectorXd c = Eigen::VectorXd::Zero(k);
	c[j - 1] = 1.0;
	edi_sandwich::SandwichInput in;
	in.Xw = &Xm;
	in.resid = &e;
	in.bread = &bread;
	in.type = edi_sandwich::SandwichType::CR2a; // = CR2b for OLS (Theta = I)
	in.cluster_codes = codes;
	in.n_clusters = G;
	in.contrast = &c;
	edi_sandwich::SandwichResult res;
	try {
		res = edi_sandwich::compute_robust_sandwich(in);
	} catch (const std::exception&) {
		return R_NilValue;
	}
	const double ssq = res.vcov(j - 1, j - 1);
	double fit_scale = 0.0;
	for (int i = 0; i < n; ++i) fit_scale = std::max(fit_scale, std::max(std::abs(y[i]), std::abs(y[i] - e[i])));
	const double r = 100.0 * std::numeric_limits<double>::epsilon() * fit_scale;
	const double noise_ssq = static_cast<double>(n) * r * r * std::abs(bread(j - 1, j - 1));
	if (!std::isfinite(ssq) || ssq <= noise_ssq || ssq <= 0.0) return R_NilValue;
	double df = static_cast<double>(G - 1);
	if (std::isfinite(res.df_bell_mccaffrey) && res.df_bell_mccaffrey > 0.0) df = res.df_bell_mccaffrey;
	return List::create(Named("ssq") = ssq, Named("df") = df, Named("vcov") = res.vcov);
}
#endif

