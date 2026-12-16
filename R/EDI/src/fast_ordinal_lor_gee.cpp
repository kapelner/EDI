// Self-contained: needs only Eigen (and RcppEigen for the R wrapper), not the
// package-wide helper headers. NDEBUG before the first Eigen include, as
// _helper_functions.h does (R's CXXFLAGS carry -UNDEBUG).
#ifndef NDEBUG
#define NDEBUG
#endif
#ifndef EDI_CORE_ONLY
// [[Rcpp::depends(RcppEigen)]]
#include <RcppEigen.h>
#endif
#include <Eigen/Dense>
#include <algorithm>
#include <cmath>
#include <limits>
#include <map>
#include <stdexcept>
#include <string>
#include <vector>

// Proportional-odds local-odds-ratio GEE for ordinal responses in clusters of
// one or two subjects (KK matched pairs and reservoir singletons), the fit
// behind InferenceOrdinalKKGEE (v1.1.0-TODO-294, plan
// new_feature_plans/v1_1_0/hc_sandwich_standard_errors_all_classes.md TODO-24;
// replaces multgee::ordLORgee per DECISION-v1.1.0-TODO-294y, owner 2026-12-16).
//
// It reproduces multgee::ordLORgee(LORstr = "uniform", link = "logit") for
// clusters of size <= 2 (Touloumis, Agresti & Kateri 2013, Biometrics 69(3),
// 633-640; Touloumis 2015, JSS 64(8)):
//   * Marginal model: logit P(Y_i <= j) = alpha_j + x_i' beta, j = 1..K-1, with
//     the K observed response levels coded 1..K in sorted order (multgee's
//     parameterization; the R caller negates beta for EDI's sign convention).
//   * Response vector per subject: the K-1 category indicators 1{Y_i = j}.
//   * Association: one common log local odds ratio phi ("uniform"), estimated
//     once, before the GEE, from the K x K table of (first member, second member)
//     categories over the pairs, by the linear-by-linear Poisson log-linear model
//     counts ~ factor(x) + factor(y) + x:y (multgee's fitmm() via gnm). Its MLE
//     solves sum_ab a b (mu_ab(phi) - N_ab) = 0, where mu(phi) is exp(phi a b)
//     scaled by IPF to the observed margins; that 1-d equation is solved here.
//   * Working covariance of a pair: the joint category probabilities come from
//     IPF of exp(phi a b) to the two members' marginal probabilities (multgee's
//     ipfp(), same row-then-column scheme and stopping rule).
//   * Fisher scoring b <- b + I0^-1 sum_g U_g, U_g = D_g' V_g^-1 (y_g - pi_g),
//     I0 = sum_g D_g' V_g^-1 D_g, with multgee's stopping criterion
//     max_j |b_new - b|_j / max(|b_j|, 1e-6) <= tol; naive covariance I0^-1 and
//     robust covariance I0^-1 (sum_g U_g U_g') I0^-1, both at the final b.
// Differences from multgee (documented): tighter default tolerances (multgee's
// tol = 1e-3, maxiter = 15, IPF tol 1e-6 can be passed to reproduce it); a
// rejected step (invalid fitted probabilities) is halved rather than stopping
// the fit; the start is the marginal cutpoints with beta = 0 unless given
// (multgee starts at VGAM's proportional-odds fit; the converged root is the same).

namespace edi_ordinal_lor_gee {

using Eigen::MatrixXd;
using Eigen::VectorXd;

struct OrdinalLorGeeData {
	int n = 0;
	int q = 0;          // covariate columns (no intercept)
	int K = 0;          // observed categories
	int p = 0;          // K - 1 + q
	MatrixXd X;
	std::vector<int> ycat;                  // 0-based category per subject
	std::vector<double> levels;             // sorted observed levels
	std::vector<std::vector<int>> clusters; // members (row indices, data order)
	std::vector<int> cluster_code;          // 0-based cluster per subject
	std::vector<double> cluster_value;      // original id per cluster (sorted)
};

struct OrdinalLorGeeEval {
	bool valid = false;
	MatrixXd eta;   // n x (K-1)
	MatrixXd dens;  // n x (K-1), dF/deta
	MatrixXd prob;  // n x K category probabilities
};

static inline double plogis_(double x) {
	return 1.0 / (1.0 + std::exp(-x));
}

static inline double dlogis_(double x) {
	const double e = std::exp(-std::fabs(x));
	return e / ((1.0 + e) * (1.0 + e));
}

// multgee::ipfp(): scale rows to rowm, stop when the column sums are within tol,
// scale columns to colm, stop when the row sums are within tol. A zero target
// margin zeroes its row / column (never 0 / 0: the pair table of the local odds
// ratio estimate can have an empty category in one position).
static inline double ipfp_factor(double target, double sum) {
	return (target > 0.0) ? target / sum : 0.0;
}

MatrixXd ipfp(const MatrixXd& init, const VectorXd& rowm, const VectorXd& colm, int maxit, double tol) {
	MatrixXd ans = init;
	VectorXd rowsums = ans.rowwise().sum();
	for (int it = 0; it < maxit; ++it) {
		for (int r = 0; r < ans.rows(); ++r) ans.row(r) *= ipfp_factor(rowm[r], rowsums[r]);
		VectorXd colsums = ans.colwise().sum().transpose();
		if (((colsums - colm).array().abs() <= tol).all()) break;
		for (int c = 0; c < ans.cols(); ++c) ans.col(c) *= ipfp_factor(colm[c], colsums[c]);
		rowsums = ans.rowwise().sum();
		if (((rowsums - rowm).array().abs() <= tol).all()) break;
	}
	return ans;
}

// exp(phi * a * b), a, b = 1..K, rescaled to sum 1 (multgee's prop.table(LORterm),
// so IPF from it stops where multgee's does). Formed on the log scale, less its
// maximum, so a large |phi| cannot overflow.
MatrixXd uniform_lor_seed(int K, double phi) {
	MatrixXd lg(K, K);
	for (int a = 0; a < K; ++a) for (int b = 0; b < K; ++b) lg(a, b) = phi * (a + 1.0) * (b + 1.0);
	const double mx = lg.maxCoeff();
	MatrixXd seed(K, K);
	for (int a = 0; a < K; ++a) for (int b = 0; b < K; ++b) seed(a, b) = std::max(std::exp(lg(a, b) - mx), 1e-300);
	return seed / seed.sum();
}

// The same local odds ratios with centred scores (a smaller dynamic range), for
// the estimation of phi.
MatrixXd uniform_lor_seed_centred(int K, double phi) {
	MatrixXd lg(K, K);
	const double c = 0.5 * (K + 1);
	for (int a = 0; a < K; ++a) for (int b = 0; b < K; ++b) lg(a, b) = phi * ((a + 1) - c) * ((b + 1) - c);
	const double mx = lg.maxCoeff();
	MatrixXd seed(K, K);
	for (int a = 0; a < K; ++a) for (int b = 0; b < K; ++b) seed(a, b) = std::max(std::exp(lg(a, b) - mx), 1e-300);
	return seed / seed.sum();
}

// Search bound on |phi| (a local odds ratio of exp(15) ~ 3.3e6). When the pair
// table is perfectly ordered (e.g. an L shape: one member of every pair in the top
// category) the MLE is infinite and the root is not bracketed within it. multgee
// then went on with whatever large finite value gnm stopped at; this fit refuses
// instead (infinite = true; DECISION-v1.1.0-TODO-294ag, owner 2026-12-16).
constexpr double kPhiSearchBound = 15.0;

// MLE of the common log local odds ratio from the pair table N (K x K). Sets
// infinite (and returns NaN) when it is not finite.
double estimate_uniform_phi(const MatrixXd& N, int ipfp_maxit, double ipfp_tol, bool& infinite) {
	infinite = false;
	const int K = static_cast<int>(N.rows());
	const double total = N.sum();
	if (!(total > 0.0)) throw std::invalid_argument("ordinal_lor_gee: no matched pairs to estimate the local odds ratio from.");
	const MatrixXd P = N / total;
	const VectorXd rowm = P.rowwise().sum();
	const VectorXd colm = P.colwise().sum().transpose();
	int nonempty_rows = 0, nonempty_cols = 0;
	for (int a = 0; a < K; ++a) { if (rowm[a] > 0.0) ++nonempty_rows; if (colm[a] > 0.0) ++nonempty_cols; }
	if (nonempty_rows < 2 || nonempty_cols < 2) {
		throw std::invalid_argument("ordinal_lor_gee: the local odds ratio is not identified (the pairs' responses span fewer than two categories in a position).");
	}
	double target = 0.0;
	for (int a = 0; a < K; ++a) for (int b = 0; b < K; ++b) target += (a + 1.0) * (b + 1.0) * P(a, b);
	auto g = [&](double phi) {
		const MatrixXd mu = ipfp(uniform_lor_seed_centred(K, phi), rowm, colm, ipfp_maxit, ipfp_tol);
		double s = 0.0;
		for (int a = 0; a < K; ++a) for (int b = 0; b < K; ++b) s += (a + 1.0) * (b + 1.0) * mu(a, b);
		if (!std::isfinite(s)) throw std::runtime_error("ordinal_lor_gee: the local odds ratio estimate failed (non-finite fitted table).");
		return s - target;
	};
	// g is nondecreasing in phi; bracket the root, then Brent (zeroin).
	const double phi_max = kPhiSearchBound;
	double lo = -1.0, hi = 1.0;
	double glo = g(lo), ghi = g(hi);
	while (glo > 0.0 && lo > -phi_max) { hi = lo; ghi = glo; lo = std::max(2.0 * lo, -phi_max); glo = g(lo); }
	while (ghi < 0.0 && hi < phi_max) { lo = hi; glo = ghi; hi = std::min(2.0 * hi, phi_max); ghi = g(hi); }
	if (glo == 0.0) return lo;
	if (ghi == 0.0) return hi;
	if (glo > 0.0 || ghi < 0.0) { infinite = true; return std::numeric_limits<double>::quiet_NaN(); }
	double a = lo, b = hi, fa = glo, fb = ghi, c = a, fc = fa, d = b - a, e = d;
	for (int it = 0; it < 200; ++it) {
		if (std::fabs(fc) < std::fabs(fb)) { a = b; b = c; c = a; fa = fb; fb = fc; fc = fa; }
		const double tol1 = 2.0 * std::numeric_limits<double>::epsilon() * std::fabs(b) + 1e-14;
		const double xm = 0.5 * (c - b);
		if (std::fabs(xm) <= tol1 || fb == 0.0) return b;
		if (std::fabs(e) >= tol1 && std::fabs(fa) > std::fabs(fb)) {
			double s = fb / fa, pp, qq;
			if (a == c) { pp = 2.0 * xm * s; qq = 1.0 - s; }
			else {
				const double qa = fa / fc, r = fb / fc;
				pp = s * (2.0 * xm * qa * (qa - r) - (b - a) * (r - 1.0));
				qq = (qa - 1.0) * (r - 1.0) * (s - 1.0);
			}
			if (pp > 0.0) qq = -qq; else pp = -pp;
			if (2.0 * pp < std::min(3.0 * xm * qq - std::fabs(tol1 * qq), std::fabs(e * qq))) { e = d; d = pp / qq; }
			else { d = xm; e = d; }
		} else { d = xm; e = d; }
		a = b; fa = fb;
		b += (std::fabs(d) > tol1) ? d : (xm > 0.0 ? tol1 : -tol1);
		fb = g(b);
		if ((fb > 0.0 && fc > 0.0) || (fb < 0.0 && fc < 0.0)) { c = a; fc = fa; d = b - a; e = d; }
	}
	return b;
}

OrdinalLorGeeEval evaluate(const OrdinalLorGeeData& dat, const VectorXd& b) {
	OrdinalLorGeeEval ev;
	const int n = dat.n, K = dat.K, Km1 = K - 1, q = dat.q;
	ev.eta.resize(n, Km1);
	ev.dens.resize(n, Km1);
	ev.prob.resize(n, K);
	VectorXd xb = VectorXd::Zero(n);
	if (q > 0) xb = dat.X * b.tail(q);
	bool ok = true;
	for (int i = 0; i < n; ++i) {
		double prev = 0.0;
		for (int j = 0; j < Km1; ++j) {
			const double e = b[j] + xb[i];
			ev.eta(i, j) = e;
			ev.dens(i, j) = dlogis_(e);
			const double F = plogis_(e);
			ev.prob(i, j) = F - prev;
			prev = F;
		}
		ev.prob(i, Km1) = 1.0 - prev;
		for (int j = 0; j < K; ++j) {
			const double pij = ev.prob(i, j);
			if (!(pij > 0.0 && pij < 1.0)) ok = false;
		}
	}
	ev.valid = ok;
	return ev;
}

// D_i (K-1 x p): d pi_ir / d alpha_c = f_c [r = c] - f_c [r = c + 1];
// d pi_ir / d beta = (f_r - f_{r-1}) x_i (multgee's derivmclm()).
MatrixXd unit_derivative(const OrdinalLorGeeData& dat, const OrdinalLorGeeEval& ev, int i) {
	const int Km1 = dat.K - 1, q = dat.q;
	MatrixXd D = MatrixXd::Zero(Km1, dat.p);
	for (int r = 0; r < Km1; ++r) {
		D(r, r) = ev.dens(i, r);
		if (r > 0) D(r, r - 1) = -ev.dens(i, r - 1);
		const double fr = ev.dens(i, r) - (r > 0 ? ev.dens(i, r - 1) : 0.0);
		for (int c = 0; c < q; ++c) D(r, Km1 + c) = fr * dat.X(i, c);
	}
	return D;
}

struct OrdinalLorGeeAccum {
	MatrixXd I0;       // sum_g D_g' V_g^-1 D_g
	VectorXd H;        // sum_g U_g
	MatrixXd I1;       // sum_g U_g U_g'
	MatrixXd score_g;  // G x p
	MatrixXd scores;   // n x p, per-subject parts of U_g
};

OrdinalLorGeeAccum accumulate(const OrdinalLorGeeData& dat, const OrdinalLorGeeEval& ev, const MatrixXd& lor_seed,
                              int ipfp_maxit, double ipfp_tol, bool keep_scores) {
	const int K = dat.K, Km1 = K - 1, p = dat.p;
	const int G = static_cast<int>(dat.clusters.size());
	OrdinalLorGeeAccum acc;
	acc.I0 = MatrixXd::Zero(p, p);
	acc.H = VectorXd::Zero(p);
	acc.I1 = MatrixXd::Zero(p, p);
	if (keep_scores) {
		acc.score_g = MatrixXd::Zero(G, p);
		acc.scores = MatrixXd::Zero(dat.n, p);
	}
	for (int g = 0; g < G; ++g) {
		const std::vector<int>& mem = dat.clusters[g];
		const int Ti = static_cast<int>(mem.size());
		const int m = Ti * Km1;
		VectorXd pr(m), res(m);
		MatrixXd D(m, p);
		for (int t = 0; t < Ti; ++t) {
			const int i = mem[t];
			for (int j = 0; j < Km1; ++j) {
				pr[t * Km1 + j] = ev.prob(i, j);
				res[t * Km1 + j] = (dat.ycat[i] == j ? 1.0 : 0.0) - ev.prob(i, j);
			}
			D.block(t * Km1, 0, Km1, p) = unit_derivative(dat, ev, i);
		}
		MatrixXd S = MatrixXd::Zero(m, m);
		for (int t = 0; t < Ti; ++t) {
			for (int j = 0; j < Km1; ++j) S(t * Km1 + j, t * Km1 + j) = pr[t * Km1 + j];
		}
		if (Ti == 2) {
			const VectorXd p1 = ev.prob.row(mem[0]).transpose();
			const VectorXd p2 = ev.prob.row(mem[1]).transpose();
			const MatrixXd joint = ipfp(lor_seed, p1, p2, ipfp_maxit, ipfp_tol);
			S.block(0, Km1, Km1, Km1) = joint.topLeftCorner(Km1, Km1);
			S.block(Km1, 0, Km1, Km1) = joint.topLeftCorner(Km1, Km1).transpose();
		}
		S.noalias() -= pr * pr.transpose();
		Eigen::LDLT<MatrixXd> ldlt(S);
		if (ldlt.info() != Eigen::Success || !(ldlt.vectorD().array() > 0.0).all()) {
			throw std::runtime_error("ordinal_lor_gee: a cluster's working covariance is singular.");
		}
		const MatrixXd VinvD = ldlt.solve(D);
		const VectorXd Vinvr = ldlt.solve(res);
		acc.I0.noalias() += D.transpose() * VinvD;
		const VectorXd U = D.transpose() * Vinvr;
		acc.H += U;
		acc.I1.noalias() += U * U.transpose();
		if (keep_scores) {
			acc.score_g.row(g) = U.transpose();
			for (int t = 0; t < Ti; ++t) {
				acc.scores.row(mem[t]) = (D.block(t * Km1, 0, Km1, p).transpose() * Vinvr.segment(t * Km1, Km1)).transpose();
			}
		}
	}
	return acc;
}

static MatrixXd inverse_pd(const MatrixXd& A, const char* what) {
	const MatrixXd As = 0.5 * (A + A.transpose());
	Eigen::FullPivLU<MatrixXd> lu(As);
	if (!lu.isInvertible()) throw std::runtime_error(std::string("ordinal_lor_gee: ") + what + " is singular.");
	return lu.inverse();
}

struct OrdinalLorGeeFit {
	VectorXd coefficients;
	MatrixXd naive;
	MatrixXd robust;
	MatrixXd I0;
	MatrixXd I1;
	MatrixXd scores;
	MatrixXd score_g;
	VectorXd estimating_equation;
	OrdinalLorGeeEval ev;
	double phi = 0.0;
	// false when the fit is refused without an error (unavailable_reason says why).
	bool available = true;
	std::string unavailable_reason;
	bool converged = false;
	int iterations = 0;
	double criterion = 0.0;
	int step_halvings = 0;
	double robust_min_eigen = 0.0;
	double robust_max_eigen = 0.0;
	double naive_min_eigen = 0.0;
};

OrdinalLorGeeData build_data(const MatrixXd& X, const VectorXd& y, const VectorXd& cluster_id) {
	OrdinalLorGeeData dat;
	dat.n = static_cast<int>(y.size());
	dat.q = static_cast<int>(X.cols());
	if (dat.n < 2) throw std::invalid_argument("ordinal_lor_gee: need at least two subjects.");
	if (X.rows() != dat.n || cluster_id.size() != dat.n) throw std::invalid_argument("ordinal_lor_gee: X, y and cluster_id must have the same number of rows.");
	if (!X.allFinite() || !y.allFinite() || !cluster_id.allFinite()) throw std::invalid_argument("ordinal_lor_gee: X, y and cluster_id must be finite.");
	dat.X = X;
	dat.levels.assign(y.data(), y.data() + dat.n);
	std::sort(dat.levels.begin(), dat.levels.end());
	dat.levels.erase(std::unique(dat.levels.begin(), dat.levels.end()), dat.levels.end());
	dat.K = static_cast<int>(dat.levels.size());
	if (dat.K <= 2) throw std::invalid_argument("ordinal_lor_gee: the response must have more than two observed categories.");
	dat.p = dat.K - 1 + dat.q;
	dat.ycat.resize(dat.n);
	for (int i = 0; i < dat.n; ++i) {
		dat.ycat[i] = static_cast<int>(std::lower_bound(dat.levels.begin(), dat.levels.end(), y[i]) - dat.levels.begin());
	}
	std::map<double, int> code;
	for (int i = 0; i < dat.n; ++i) code.emplace(cluster_id[i], 0);
	int G = 0;
	for (auto& kv : code) { kv.second = G++; dat.cluster_value.push_back(kv.first); }
	dat.clusters.assign(G, std::vector<int>());
	dat.cluster_code.resize(dat.n);
	for (int i = 0; i < dat.n; ++i) {
		const int g = code[cluster_id[i]];
		dat.cluster_code[i] = g;
		dat.clusters[g].push_back(i);
	}
	bool any_pair = false;
	for (const auto& mem : dat.clusters) {
		if (mem.size() > 2) throw std::invalid_argument("ordinal_lor_gee: clusters must have one or two members.");
		if (mem.size() == 2) any_pair = true;
	}
	if (!any_pair) throw std::invalid_argument("ordinal_lor_gee: there are no repeated responses (no cluster has two members).");
	// Full column rank of [1, X] (multgee's VGAM start refuses rank-deficient designs).
	MatrixXd Z(dat.n, dat.q + 1);
	Z.col(0).setOnes();
	if (dat.q > 0) Z.rightCols(dat.q) = X;
	Eigen::ColPivHouseholderQR<MatrixXd> qr(Z);
	if (qr.rank() < dat.q + 1) throw std::invalid_argument("ordinal_lor_gee: the design (intercept and predictors) is not of full column rank.");
	return dat;
}

MatrixXd pair_table(const OrdinalLorGeeData& dat) {
	MatrixXd N = MatrixXd::Zero(dat.K, dat.K);
	for (const auto& mem : dat.clusters) {
		if (mem.size() == 2) N(dat.ycat[mem[0]], dat.ycat[mem[1]]) += 1.0;
	}
	return N;
}

OrdinalLorGeeFit fit(const OrdinalLorGeeData& dat, const VectorXd* start, const double* phi_fixed,
                     double tol, int maxit, double ipfp_tol, int ipfp_maxit) {
	OrdinalLorGeeFit out;
	const int K = dat.K, Km1 = K - 1, p = dat.p;
	bool phi_infinite = false;
	out.phi = (phi_fixed != nullptr) ? *phi_fixed : estimate_uniform_phi(pair_table(dat), 100000, 1e-14, phi_infinite);
	if (phi_infinite) {
		out.available = false;
		out.unavailable_reason = "association_infinite";
		return out;
	}
	if (!std::isfinite(out.phi)) throw std::invalid_argument("ordinal_lor_gee: the local odds ratio must be finite.");
	// multgee's seed (so a loose IPF tolerance stops where multgee's does), or the
	// centred one when its dynamic range would underflow.
	const MatrixXd seed = (std::fabs(out.phi) * (K * K - 1.0) < 600.0) ? uniform_lor_seed(K, out.phi) : uniform_lor_seed_centred(K, out.phi);

	VectorXd b = VectorXd::Zero(p);
	bool have_start = false;
	if (start != nullptr) {
		if (start->size() != p) throw std::invalid_argument("ordinal_lor_gee: start has the wrong length.");
		have_start = start->allFinite();
		for (int j = 1; j < Km1 && have_start; ++j) if ((*start)[j] < (*start)[j - 1]) have_start = false;
		if (have_start) {
			b = *start;
			if (!evaluate(dat, b).valid) { have_start = false; b.setZero(); }
		}
	}
	if (!have_start) {
		std::vector<double> cnt(K, 0.0);
		for (int i = 0; i < dat.n; ++i) cnt[dat.ycat[i]] += 1.0;
		double cum = 0.0;
		for (int j = 0; j < Km1; ++j) {
			cum += cnt[j] / dat.n;
			b[j] = std::log(cum / (1.0 - cum));
		}
	}
	OrdinalLorGeeEval ev = evaluate(dat, b);
	if (!ev.valid) throw std::runtime_error("ordinal_lor_gee: invalid fitted probabilities at the start.");

	double crit = std::numeric_limits<double>::infinity();
	int iter = 0;
	VectorXd b_prev = b;
	OrdinalLorGeeEval ev_prev = ev;
	for (; iter < maxit; ++iter) {
		OrdinalLorGeeAccum acc;
		try {
			acc = accumulate(dat, ev, seed, ipfp_maxit, ipfp_tol, false);
		} catch (const std::exception&) {
			// A diverging (separated) fit can reach fitted probabilities whose working
			// covariance is numerically singular: stop at the last iterate where it was
			// not, and report non-convergence. At the start there is nothing to fall back to.
			if (iter == 0) throw;
			b = b_prev;
			ev = ev_prev;
			crit = std::numeric_limits<double>::infinity();
			break;
		}
		const MatrixXd naive = inverse_pd(acc.I0, "the GEE information matrix");
		VectorXd step = naive * acc.H;
		if (!step.allFinite()) throw std::runtime_error("ordinal_lor_gee: non-finite Fisher-scoring step.");
		VectorXd b_new = b + step;
		OrdinalLorGeeEval ev_new = evaluate(dat, b_new);
		int halvings = 0;
		while (!ev_new.valid && halvings < 30) {
			step *= 0.5;
			b_new = b + step;
			ev_new = evaluate(dat, b_new);
			++halvings;
		}
		if (!ev_new.valid) break;  // no valid step: keep b, report non-convergence
		out.step_halvings += halvings;
		crit = 0.0;
		for (int j = 0; j < p; ++j) crit = std::max(crit, std::fabs(b[j] - b_new[j]) / std::max(std::fabs(b[j]), 1e-6));
		b_prev = b;
		ev_prev = ev;
		b = b_new;
		ev = ev_new;
		if (crit <= tol) { ++iter; break; }
	}
	out.iterations = iter;
	out.criterion = crit;
	out.converged = (crit <= tol);

	OrdinalLorGeeAccum acc;
	try {
		acc = accumulate(dat, ev, seed, ipfp_maxit, ipfp_tol, true);
	} catch (const std::exception&) {
		if (iter == 0 || b == b_prev) throw;
		b = b_prev;
		ev = ev_prev;
		out.converged = false;
		acc = accumulate(dat, ev, seed, ipfp_maxit, ipfp_tol, true);
	}
	out.coefficients = b;
	out.I0 = acc.I0;
	out.I1 = acc.I1;
	out.naive = inverse_pd(acc.I0, "the GEE information matrix");
	out.robust = out.naive * acc.I1 * out.naive;
	out.scores = acc.scores;
	out.score_g = acc.score_g;
	out.estimating_equation = acc.H;
	out.ev = ev;
	Eigen::SelfAdjointEigenSolver<MatrixXd> es_r(0.5 * (out.robust + out.robust.transpose()), Eigen::EigenvaluesOnly);
	out.robust_min_eigen = es_r.eigenvalues().minCoeff();
	out.robust_max_eigen = es_r.eigenvalues().maxCoeff();
	Eigen::SelfAdjointEigenSolver<MatrixXd> es_n(0.5 * (acc.I0 + acc.I0.transpose()), Eigen::EigenvaluesOnly);
	out.naive_min_eigen = es_n.eigenvalues().minCoeff();
	return out;
}

} // namespace edi_ordinal_lor_gee

#ifndef EDI_CORE_ONLY

//' Proportional-odds local-odds-ratio GEE for ordinal responses in pairs
//'
//' The fit behind \code{InferenceOrdinalKKGEE}: a cumulative-logit marginal model
//' \eqn{\mathrm{logit}\,P(Y_i \le j) = \alpha_j + x_i'\beta} (\eqn{j = 1, \dots, K-1},
//' the \eqn{K} observed levels in sorted order) fitted by GEE on the category
//' indicators, with clusters of one or two subjects and a working association of one
//' common ("uniform") log local odds ratio \eqn{\phi}, estimated from the pairs' K x K
//' table by the linear-by-linear Poisson log-linear model; the pair's joint category
//' probabilities come from iterative proportional fitting. This is
//' \code{multgee::ordLORgee(LORstr = "uniform", link = "logit")} for clusters of size
//' at most two (Touloumis, Agresti and Kateri 2013), with tighter default tolerances.
//'
//' @param X n x q predictor matrix without an intercept column.
//' @param y Length-n ordinal response (numeric codes; at least three distinct values).
//' @param cluster_id Length-n cluster ids (each cluster has one or two subjects).
//' @param start Optional length \eqn{K-1+q} start \eqn{(\alpha, \beta)}; ignored if
//'   invalid. \code{NULL}: marginal cutpoints, \eqn{\beta = 0}.
//' @param tol Stopping tolerance on \eqn{\max_j |\Delta b_j| / \max(|b_j|, 10^{-6})}
//'   (multgee's criterion; its default is 1e-3).
//' @param maxit Maximum Fisher-scoring iterations (multgee: 15). 0 evaluates at
//'   \code{start} without iterating.
//' @param ipfp_tol,ipfp_maxit IPF tolerance (absolute, on the margins) and iteration
//'   cap for the pair covariance (multgee: 1e-6, 200).
//' @param phi Optional fixed log local odds ratio (skips its estimation).
//' @return A list: \code{coefficients} (cutpoints then \eqn{\beta}),
//'   \code{robust_vcov}, \code{naive_vcov}, \code{phi}, \code{available}
//'   (\code{TRUE}), \code{unavailable_reason} (\code{NA}), \code{converged},
//'   \code{iterations}, \code{criterion}, \code{step_halvings}, \code{levels},
//'   \code{linear_predictors} (n x (K-1)), \code{fitted_probabilities} (n x K),
//'   \code{estimating_equation} (\eqn{\sum_g U_g}), \code{robust_min_eigen},
//'   \code{robust_max_eigen}, \code{naive_min_eigen}, \code{pair_table}, and
//'   \code{sandwich_parts}: \code{scores} (n x p per-subject parts of the cluster
//'   score, \eqn{s_i = D_i' [V_g^{-1}(y_g - \pi_g)]_i}, summing to
//'   \eqn{U_g = D_g' V_g^{-1}(y_g - \pi_g)} within a cluster), \code{score_g}
//'   (G x p cluster scores, clusters in sorted id order), \code{cluster_ids}
//'   (length n, 1-based codes into the rows of \code{score_g}), \code{cluster_values}
//'   (the sorted original ids), \code{bread} (\eqn{I_0^{-1}}, the naive covariance),
//'   \code{information} (\eqn{I_0}). The CR0 sandwich \code{bread \%*\% crossprod(score_g) \%*\% bread}
//'   is \code{robust_vcov}. There is no hat matrix, so only CR0 / CR1 apply.
//'   When the pairs' K x K table is perfectly ordered, the MLE of \eqn{\phi} is
//'   infinite and the fit is refused without an error: the list is then only
//'   \code{available = FALSE}, \code{unavailable_reason = "association_infinite"},
//'   \code{phi = NA}, \code{levels} and \code{pair_table}. Other refusals
//'   (rank-deficient design, fewer than three categories, no pair, a cluster of
//'   more than two) are errors.
//' @keywords internal
//' @noRd
// [[Rcpp::export]]
Rcpp::List ordinal_lor_gee_cpp(Rcpp::NumericMatrix X,
                               Rcpp::NumericVector y,
                               Rcpp::NumericVector cluster_id,
                               Rcpp::Nullable<Rcpp::NumericVector> start = R_NilValue,
                               double tol = 1e-10,
                               int maxit = 100,
                               double ipfp_tol = 1e-13,
                               int ipfp_maxit = 10000,
                               Rcpp::Nullable<Rcpp::NumericVector> phi = R_NilValue) {
	namespace olg = edi_ordinal_lor_gee;
	if (!(tol > 0.0) || maxit < 0 || !(ipfp_tol > 0.0) || ipfp_maxit < 1) {
		Rcpp::stop("ordinal_lor_gee_cpp: tol and ipfp_tol must be positive, maxit >= 0, ipfp_maxit >= 1.");
	}
	try {
		const Eigen::MatrixXd Xe = Eigen::Map<Eigen::MatrixXd>(X.begin(), X.nrow(), X.ncol());
		const Eigen::VectorXd ye = Eigen::Map<Eigen::VectorXd>(y.begin(), y.size());
		const Eigen::VectorXd ide = Eigen::Map<Eigen::VectorXd>(cluster_id.begin(), cluster_id.size());
		const olg::OrdinalLorGeeData dat = olg::build_data(Xe, ye, ide);
		Eigen::VectorXd start_v;
		const Eigen::VectorXd* start_p = nullptr;
		if (start.isNotNull()) {
			Rcpp::NumericVector s(start);
			start_v = Eigen::Map<Eigen::VectorXd>(s.begin(), s.size());
			start_p = &start_v;
		}
		double phi_v = 0.0;
		const double* phi_p = nullptr;
		if (phi.isNotNull()) {
			Rcpp::NumericVector ph(phi);
			if (ph.size() != 1) Rcpp::stop("ordinal_lor_gee_cpp: phi must be a single number.");
			phi_v = ph[0];
			phi_p = &phi_v;
		}
		const olg::OrdinalLorGeeFit f = olg::fit(dat, start_p, phi_p, tol, maxit, ipfp_tol, ipfp_maxit);
		Rcpp::NumericVector levels(dat.levels.begin(), dat.levels.end());
		if (!f.available) {
			return Rcpp::List::create(
				Rcpp::Named("available") = false,
				Rcpp::Named("unavailable_reason") = f.unavailable_reason,
				Rcpp::Named("phi") = NA_REAL,
				Rcpp::Named("levels") = levels,
				Rcpp::Named("pair_table") = olg::pair_table(dat)
			);
		}
		Rcpp::IntegerVector codes(dat.n);
		for (int i = 0; i < dat.n; ++i) codes[i] = dat.cluster_code[i] + 1;
		Rcpp::NumericVector cluster_values(dat.cluster_value.begin(), dat.cluster_value.end());
		Rcpp::List parts = Rcpp::List::create(
			Rcpp::Named("scores") = f.scores,
			Rcpp::Named("score_g") = f.score_g,
			Rcpp::Named("cluster_ids") = codes,
			Rcpp::Named("cluster_values") = cluster_values,
			Rcpp::Named("bread") = f.naive,
			Rcpp::Named("information") = f.I0
		);
		return Rcpp::List::create(
			Rcpp::Named("coefficients") = f.coefficients,
			Rcpp::Named("robust_vcov") = f.robust,
			Rcpp::Named("naive_vcov") = f.naive,
			Rcpp::Named("phi") = f.phi,
			Rcpp::Named("available") = true,
			Rcpp::Named("unavailable_reason") = Rcpp::CharacterVector::create(NA_STRING),
			Rcpp::Named("converged") = f.converged,
			Rcpp::Named("iterations") = f.iterations,
			Rcpp::Named("criterion") = f.criterion,
			Rcpp::Named("step_halvings") = f.step_halvings,
			Rcpp::Named("levels") = levels,
			Rcpp::Named("linear_predictors") = f.ev.eta,
			Rcpp::Named("fitted_probabilities") = f.ev.prob,
			Rcpp::Named("estimating_equation") = f.estimating_equation,
			Rcpp::Named("robust_min_eigen") = f.robust_min_eigen,
			Rcpp::Named("robust_max_eigen") = f.robust_max_eigen,
			Rcpp::Named("naive_min_eigen") = f.naive_min_eigen,
			Rcpp::Named("pair_table") = olg::pair_table(dat),
			Rcpp::Named("sandwich_parts") = parts
		);
	} catch (const std::exception& e) {
		Rcpp::stop(e.what());
	}
	return R_NilValue;
}

#endif
