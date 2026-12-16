#ifndef EDI_ROBUST_SANDWICH_ENGINE_H
#define EDI_ROBUST_SANDWICH_ENGINE_H

// Portable (EDI_CORE_ONLY-safe, Rcpp-free) interface of the shared
// heteroskedasticity- / cluster-robust sandwich engine (v1.1.0-TODO-294
// TODO-13, plan new_feature_plans/v1_1_0/hc_sandwich_standard_errors_all_classes.md,
// design point 2 and "C++ machinery"). Fit code in other translation units
// calls compute_robust_sandwich() on its `sandwich_parts` (per-unit scores,
// bread, and where a hat matrix exists the weighted design Xw = W^1/2 X and
// the working residuals); the R-facing wrappers live in
// robust_sandwich_engine.cpp. Definitions are in that .cpp, so this header is
// safe to include from any number of translation units (and from the unity
// groups configure generates).

#include <Eigen/Dense>
#include <string>
#include <vector>

namespace edi_sandwich {

// CR2a: the whitened Bell-McCaffrey adjustment A_g = (I - H_gg)^(-1/2) on the
// W^1/2-weighted rows and working residuals. CR2b: clubSandwich's
// variance-weighted form A_g = Theta_g^1/2 [Theta_g (I - H_gg) Theta_g]^(-1/2) Theta_g^1/2
// with Theta = V(mu) on raw residuals (DECISION-v1.1.0-TODO-294a, owner 2026-12-03).
// "CR2" parses to CR2b. With Theta = I (OLS) the two are identical.
// CR0a: Liang-Zeger, no small-sample factor (clubSandwich "CR0",
// sandwich::vcovCL(type = "HC0", cadjust = FALSE)); CR0b: CR0a * G/(G - 1)
// (vcovCL(type = "HC0") at its default cadjust = TRUE). "CR0" parses to CR0a.
enum class SandwichType { HC0, HC1, HC2, HC3, HC4, HC4m, HC5, CR0a, CR0b, CR1, CR2a, CR2b, CR3 };

// Which Bell-McCaffrey df (DECISION-v1.1.0-TODO-294b, owner 2026-12-03):
// df_bell_mccaffrey = Satterthwaite under working independence (clubSandwich coef_test
// "Satterthwaite", dfadjust::dfadjustSE(IK = FALSE)); df_imbens_kolesar = Imbens-Kolesar
// (2016) under an estimated equicorrelated working model
// (dfadjust::dfadjustSE(IK = TRUE)), defined for unweighted OLS only.
enum class BmDfType { bell_mccaffrey, imbens_kolesar };

// Parses "HC0" ... "HC5", "HC4m", "CR0" (= "CR0a"), "CR0a", "CR0b", "CR1", "CR2" (= "CR2b"), "CR2a", "CR2b", "CR3";
// returns false on anything else.
bool parse_sandwich_type(const std::string& name, SandwichType& out);
std::string sandwich_type_name(SandwichType type);
bool sandwich_type_is_cluster(SandwichType type);
// HC2-HC5, HC4m, CR2a, CR2b, CR3: need the hat diagonal / H_gg blocks, i.e. Xw.
bool sandwich_type_needs_leverage(SandwichType type);

struct SandwichInput {
	// n x k per-unit scores (all parameters). May be null when Xw and resid are
	// given: the scores are then Xw_i * resid_i (the OLS / GLM working score).
	const Eigen::MatrixXd* scores = nullptr;
	// n x k weighted design (X for OLS, W^1/2 X for a GLM). Null for tier-3
	// likelihoods without a hat matrix: leverage types are then refused.
	const Eigen::MatrixXd* Xw = nullptr;
	// length-n (working, W^1/2-scaled for a GLM) residuals. Needed by CR2/CR3
	// and when scores is null.
	const Eigen::VectorXd* resid = nullptr;
	// k x k bread (inverse information / (Xw'Xw)^-1).
	const Eigen::MatrixXd* bread = nullptr;
	SandwichType type = SandwichType::HC0;
	// 0-based cluster codes in [0, n_clusters), length n; empty for HC types.
	std::vector<int> cluster_codes;
	int n_clusters = 0;
	// Variance function per unit, Theta_i = V(mu_i) / prior weight_i (all 1 for
	// OLS / an unweighted fit). Required by CR2b: never defaulted, so a weighted
	// fit cannot silently get the unweighted adjustment. resid stays the
	// whitened working residual (y - mu) / sqrt(Theta) as for every other type.
	const Eigen::VectorXd* theta = nullptr;
	// v1.1.0-TODO-294 TODO-6: an exchangeable working correlation rho within each
	// cluster (a GEE fit). CR2b's Theta_g is then the GEE working covariance
	// diag(sqrt(theta_g)) [(1 - rho) I + rho J] diag(sqrt(theta_g)), as
	// clubSandwich::vcovCR(geeglm) forms it; rho = 0 (default) is diag(theta_g).
	double theta_rho = 0.0;
	// Optional length-k contrast for the Bell-McCaffrey df (HC2, CR2a, CR2b).
	const Eigen::VectorXd* contrast = nullptr;
	// The fit is an unweighted OLS fit (Xw = X, resid = y - X b): df_imbens_kolesar, which
	// dfadjust defines only for OLS, is computed only then.
	bool unweighted_ols = false;
	// Keep the per-cluster adjustment matrices (CR2 / CR3) in the result.
	bool keep_adjustments = false;
	// Optional precomputed hat diagonal (length n) for the leverage HC types, e.g.
	// one cached across resamples on a fixed design. Null: h_ii is formed from Xw
	// and bread.
	const Eigen::VectorXd* hat = nullptr;
	// 0 (default): a unit with h_ii >= 1 - sqrt(eps) makes vcov/meat NaN
	// (leverage_one_units). > 0: legacy clamp of ols_hc2_post_fit_cpp, 1 - h_ii is
	// replaced by max(1 - h_ii, one_minus_h_floor) and the result stays finite
	// (leverage_one_units is still filled).
	double one_minus_h_floor = 0.0;
	// Eigenvalues of I - H_gg at or below this times max(1, max eigenvalue)
	// are dropped (Moore-Penrose); matches cluster_robust_cr2_variance().
	double eigen_tol = 1e-10;
};

struct SandwichResult {
	Eigen::MatrixXd vcov;  // bread * meat * bread, symmetrized
	Eigen::MatrixXd meat;
	Eigen::VectorXd omega; // per-unit multipliers on s_i s_i' (HC types only)
	Eigen::VectorXd hat;   // hat diagonal (leverage HC types only)
	// Per-cluster adjustment on the whitened scale (CR2a/CR2b/CR3, on request):
	// the score of cluster g is Xw_g' Atilde_g resid_g. Atilde = (I - H_gg)^(-1/2)
	// (CR2a), [Theta(I - H_gg)Theta]^(-1/2) Theta (CR2b), (I - H_gg)^(-1) (CR3).
	std::vector<Eigen::MatrixXd> adjustments;
	int n = 0;
	int k = 0;
	int n_clusters = 0;
	double df_residual = 0.0;  // n - k
	double df_clusters = 0.0;  // G - 1 (CR types), else NaN
	double df_bell_mccaffrey = 0.0;         // working-independence BM df for the contrast (HC2/CR2a/CR2b), else NaN
	double df_imbens_kolesar = 0.0;         // Imbens-Kolesar df (unweighted OLS only), else NaN
	double ik_rho = 0.0;       // df_imbens_kolesar's estimated within-cluster covariance rho (NaN when not computed)
	double ik_sigma2 = 0.0;    // df_imbens_kolesar's estimated error variance (NaN when not computed)
	// Units with h_ii >= 1 - sqrt(eps) for a leverage HC type (0-based); vcov/meat are NaN then.
	std::vector<int> leverage_one_units;
	// Clusters whose I - H_gg had no eigenvalue above the tolerance (0-based):
	// their adjustment matrix is zero (Moore-Penrose), so they contribute zero to
	// the meat (clubSandwich's behaviour; DECISION-v1.1.0-TODO-294c, owner 2026-12-03).
	std::vector<int> zero_block_clusters;
};

// Throws std::invalid_argument on refusals (leverage type without Xw, HC4/HC4m/HC5
// on a cluster design, CR type without cluster ids, dimension mismatch, non-finite input).
SandwichResult compute_robust_sandwich(const SandwichInput& in);

// Satterthwaite df of sum_g (u_g' eps)^2 with u_g = (I - H)' E_g w_g and
// eps ~ (0, sigma2 I + rho * blockdiag(J_g)), from per-cluster summaries:
// wsq_g = ||w_g||^2, wsum_g = 1'w_g, V = [Xw_g' w_g] (k x G), F = [Xw_g' 1]
// (k x G). rho = 0, sigma2 = 1 gives df_bell_mccaffrey. Cost O(G k^2 + k^3); K is never formed.
double bell_mccaffrey_df(const Eigen::MatrixXd& Xw, const Eigen::MatrixXd& bread,
                         const Eigen::VectorXd& wsq, const Eigen::VectorXd& wsum,
                         const Eigen::MatrixXd& V, const Eigen::MatrixXd& F,
                         double rho, double sigma2);

} // namespace edi_sandwich

#endif
