// edi_balanced_clustering.h -- native balanced (equal-size) clustering used by
// DesignFixedOptimalBlocks(method = "K-way").
//
// Header-only and free of the R / Rcpp API, so it builds under EDI_CORE_ONLY.
// The Rcpp wrapper is optimal_blocks_balanced_clustering_cpp() in
// optimal_blocks_distance.cpp.
//
// ---------------------------------------------------------------------------
// Provenance and licences
//
// The algorithm is a port of balanced_clustering(x, K, method = "centroid")
// from the R package anticlust (version 0.8.14), i.e. its internal
// nn_centroid_clustering(): compute every unit's Euclidean distance to the
// centroid of the full data once; then, until no units remain, take the
// remaining unit farthest from that centroid (first index on ties), join it
// with its nearest neighbours among the remaining units until the group is
// full, give the group the next cluster id, and remove it; finally relabel the
// clusters 1..K in order of first appearance.
//   anticlust: Copyright (c) 2018-2025 Martin Papenberg and the anticlust
//   contributors, MIT licence (full notice in inst/COPYRIGHTS). Meik Michalke contributed the centroid-based
//   clustering algorithm.
//
// anticlust finds the nearest neighbours with RANN::nn2(), a kd-tree search
// from the ANN library. Which of several equidistant units joins a group is
// decided by the order in which that search visits them, so to reproduce
// anticlust's labels exactly (also on discrete covariates with ties and on
// duplicated rows) the kd-tree build (sliding-midpoint splitting rule, bucket
// size 1, the ANN_KD_SUGGEST default) and the standard k-nearest-neighbour
// search (eps = 0) below are ported from ANN 1.1.2 as vendored in RANN 2.6.2:
//   ANN: Copyright (c) 1997-2010 University of Maryland and Sunil Arya and
//   David Mount. Distributed under the GNU Lesser General Public License
//   (LGPL) version 2.1 or later (see inst/COPYRIGHTS).
// The arithmetic is kept in the same order as ANN's so that distances, box
// distances and the resulting tie-breaks match bit for bit.
// ---------------------------------------------------------------------------

#ifndef EDI_BALANCED_CLUSTERING_H
#define EDI_BALANCED_CLUSTERING_H

#include <cfloat>
#include <cmath>
#include <cstddef>
#include <vector>

namespace edi_balanced_clustering {

// ---- ANN kd-tree (sliding-midpoint, bucket size 1) ------------------------

class AnnKdTree {
public:
	// pts: row-major n x dim array (point i at pts + i * dim); must outlive the tree.
	AnnKdTree(const double* pts, int n, int dim) : pts_(pts), n_(n), dim_(dim), pidx_(n) {
		for (int i = 0; i < n; ++i) pidx_[i] = i;
		nodes_.reserve(2 * static_cast<std::size_t>(n) + 1);
		bnd_lo_.assign(dim, 0.0);
		bnd_hi_.assign(dim, 0.0);
		if (n == 0) { root_ = -1; return; }
		encl_rect(0, n, bnd_lo_, bnd_hi_);           // annEnclRect
		std::vector<double> lo = bnd_lo_, hi = bnd_hi_;
		root_ = build(0, n, lo, hi);                  // rkd_tree
	}

	// ANNkd_tree::annkSearch with eps = 0: indices (0-based, into the point
	// array) of the k nearest points to q, nearest first.
	void k_search(const double* q, int k, std::vector<int>& nn_idx) {
		q_ = q;
		k_ = k;
		mk_n_ = 0;
		mk_key_.assign(k + 1, 0.0);
		mk_info_.assign(k + 1, -1);
		search(root_, box_distance(q));
		nn_idx.resize(k);
		for (int i = 0; i < k; ++i) nn_idx[i] = (i < mk_n_) ? mk_info_[i] : -1;
	}

private:
	struct Node {
		int type;          // 0 = empty leaf (KD_TRIVIAL), 1 = leaf, 2 = split
		int cut_dim;
		double cut_val;
		double cd_lo, cd_hi;  // cell bounds along cut_dim (cd_bnds)
		int child_lo, child_hi;
		int bkt;           // leaf: offset of its bucket in pidx_
		int n_pts;         // leaf: number of points in the bucket
	};

	const double* pts_;
	int n_, dim_;
	std::vector<int> pidx_;
	std::vector<Node> nodes_;
	std::vector<double> bnd_lo_, bnd_hi_;
	int root_;
	// search state
	const double* q_ = nullptr;
	int k_ = 0;
	int mk_n_ = 0;
	std::vector<double> mk_key_;
	std::vector<int> mk_info_;

	// PA(i, d) on the sub-array starting at offset `off`
	inline double pa(int off, int i, int d) const {
		return pts_[static_cast<std::size_t>(pidx_[off + i]) * dim_ + d];
	}
	inline void paswap(int off, int a, int b) {
		const int tmp = pidx_[off + a];
		pidx_[off + a] = pidx_[off + b];
		pidx_[off + b] = tmp;
	}

	void encl_rect(int off, int n, std::vector<double>& lo, std::vector<double>& hi) const {
		for (int d = 0; d < dim_; ++d) {
			double lo_bnd = pa(off, 0, d);
			double hi_bnd = pa(off, 0, d);
			for (int i = 0; i < n; ++i) {
				if (pa(off, i, d) < lo_bnd) lo_bnd = pa(off, i, d);
				else if (pa(off, i, d) > hi_bnd) hi_bnd = pa(off, i, d);
			}
			lo[d] = lo_bnd;
			hi[d] = hi_bnd;
		}
	}

	double spread(int off, int n, int d) const {  // annSpread
		double mn = pa(off, 0, d), mx = pa(off, 0, d);
		for (int i = 1; i < n; ++i) {
			const double c = pa(off, i, d);
			if (c < mn) mn = c;
			else if (c > mx) mx = c;
		}
		return mx - mn;
	}

	void min_max(int off, int n, int d, double& mn, double& mx) const {  // annMinMax
		mn = pa(off, 0, d);
		mx = pa(off, 0, d);
		for (int i = 1; i < n; ++i) {
			const double c = pa(off, i, d);
			if (c < mn) mn = c;
			else if (c > mx) mx = c;
		}
	}

	void plane_split(int off, int n, int d, double cv, int& br1, int& br2) {  // annPlaneSplit
		int l = 0;
		int r = n - 1;
		for (;;) {
			while (l < n && pa(off, l, d) < cv) l++;
			while (r >= 0 && pa(off, r, d) >= cv) r--;
			if (l > r) break;
			paswap(off, l, r);
			l++; r--;
		}
		br1 = l;
		r = n - 1;
		for (;;) {
			while (l < n && pa(off, l, d) <= cv) l++;
			while (r >= br1 && pa(off, r, d) > cv) r--;
			if (l > r) break;
			paswap(off, l, r);
			l++; r--;
		}
		br2 = l;
	}

	// sl_midpt_split
	void sl_midpt_split(int off, int n, const std::vector<double>& lo, const std::vector<double>& hi,
	                    int& cut_dim, double& cut_val, int& n_lo) {
		const double ann_err = 0.001;
		double max_length = hi[0] - lo[0];
		for (int d = 1; d < dim_; ++d) {
			const double length = hi[d] - lo[d];
			if (length > max_length) max_length = length;
		}
		double max_spread = -1;
		cut_dim = 0;
		for (int d = 0; d < dim_; ++d) {
			if ((hi[d] - lo[d]) >= (1 - ann_err) * max_length) {
				const double spr = spread(off, n, d);
				if (spr > max_spread) {
					max_spread = spr;
					cut_dim = d;
				}
			}
		}
		const double ideal_cut_val = (lo[cut_dim] + hi[cut_dim]) / 2;
		double mn, mx;
		min_max(off, n, cut_dim, mn, mx);
		if (ideal_cut_val < mn) cut_val = mn;
		else if (ideal_cut_val > mx) cut_val = mx;
		else cut_val = ideal_cut_val;
		int br1, br2;
		plane_split(off, n, cut_dim, cut_val, br1, br2);
		if (ideal_cut_val < mn) n_lo = 1;
		else if (ideal_cut_val > mx) n_lo = n - 1;
		else if (br1 > n / 2) n_lo = br1;
		else if (br2 < n / 2) n_lo = br2;
		else n_lo = n / 2;
	}

	int build(int off, int n, std::vector<double>& lo, std::vector<double>& hi) {  // rkd_tree, bsp = 1
		Node node{};
		if (n <= 1) {
			node.type = (n == 0) ? 0 : 1;
			node.bkt = off;
			node.n_pts = n;
			nodes_.push_back(node);
			return static_cast<int>(nodes_.size()) - 1;
		}
		int cd;
		double cv;
		int n_lo;
		sl_midpt_split(off, n, lo, hi, cd, cv, n_lo);
		const double lv = lo[cd];
		const double hv = hi[cd];
		hi[cd] = cv;
		const int child_lo = build(off, n_lo, lo, hi);
		hi[cd] = hv;
		lo[cd] = cv;
		const int child_hi = build(off + n_lo, n - n_lo, lo, hi);
		lo[cd] = lv;
		node.type = 2;
		node.cut_dim = cd;
		node.cut_val = cv;
		node.cd_lo = lv;
		node.cd_hi = hv;
		node.child_lo = child_lo;
		node.child_hi = child_hi;
		nodes_.push_back(node);
		return static_cast<int>(nodes_.size()) - 1;
	}

	double box_distance(const double* q) const {  // annBoxDistance
		double dist = 0.0;
		double t;
		for (int d = 0; d < dim_; ++d) {
			if (q[d] < bnd_lo_[d]) {
				t = bnd_lo_[d] - q[d];
				dist = dist + t * t;
			} else if (q[d] > bnd_hi_[d]) {
				t = q[d] - bnd_hi_[d];
				dist = dist + t * t;
			}
		}
		return dist;
	}

	// ANNmin_k
	inline double max_key() const { return (mk_n_ == k_) ? mk_key_[k_ - 1] : DBL_MAX; }
	inline void insert(double kv, int inf) {
		int i;
		for (i = mk_n_; i > 0; i--) {
			if (mk_key_[i - 1] > kv) {
				mk_key_[i] = mk_key_[i - 1];
				mk_info_[i] = mk_info_[i - 1];
			} else {
				break;
			}
		}
		mk_key_[i] = kv;
		mk_info_[i] = inf;
		if (mk_n_ < k_) mk_n_++;
	}

	void search(int node_id, double box_dist) {
		if (node_id < 0) return;
		const Node& node = nodes_[node_id];
		if (node.type == 2) {  // ANNkd_split::ann_search
			const double cut_diff = q_[node.cut_dim] - node.cut_val;
			if (cut_diff < 0) {
				search(node.child_lo, box_dist);
				double box_diff = node.cd_lo - q_[node.cut_dim];
				if (box_diff < 0) box_diff = 0;
				box_dist = box_dist + (cut_diff * cut_diff - box_diff * box_diff);
				if (box_dist * 1.0 < max_key()) search(node.child_hi, box_dist);
			} else {
				search(node.child_hi, box_dist);
				double box_diff = q_[node.cut_dim] - node.cd_hi;
				if (box_diff < 0) box_diff = 0;
				box_dist = box_dist + (cut_diff * cut_diff - box_diff * box_diff);
				if (box_dist * 1.0 < max_key()) search(node.child_lo, box_dist);
			}
			return;
		}
		// ANNkd_leaf::ann_search (an empty leaf has n_pts = 0)
		double min_dist = max_key();
		for (int i = 0; i < node.n_pts; ++i) {
			const int idx = pidx_[node.bkt + i];
			const double* pp = pts_ + static_cast<std::size_t>(idx) * dim_;
			const double* qq = q_;
			double dist = 0;
			int d;
			for (d = 0; d < dim_; ++d) {
				const double t = *(qq++) - *(pp++);
				if ((dist = dist + t * t) > min_dist) break;
			}
			if (d >= dim_) {  // ANN_ALLOW_SELF_MATCH is true
				insert(dist, idx);
				min_dist = max_key();
			}
		}
	}
};

// ---- anticlust::nn_centroid_clustering -------------------------------------

namespace detail {

// anticlust:::is_distance_matrix on a square row-major m x m block
inline bool is_distance_matrix(const std::vector<double>& M, int m) {
	for (int i = 0; i < m; ++i) {
		for (int j = 0; j < i; ++j) {
			if (!(M[static_cast<std::size_t>(i) * m + j] == M[static_cast<std::size_t>(j) * m + i])) return false;
		}
	}
	for (int i = 1; i < m; ++i) {
		if (!(M[static_cast<std::size_t>(i) * m + i] == M[0])) return false;
	}
	return true;
}

// stable ascending order (R's order(), radix, ties by position) of row `target`
inline void order_row_first_s(const std::vector<double>& M, int m, int target, int s, std::vector<int>& out) {
	std::vector<int> ord(m);
	for (int i = 0; i < m; ++i) ord[i] = i;
	const double* row = &M[static_cast<std::size_t>(target) * m];
	std::vector<int> tmp(m);
	// bottom-up merge sort: stable, so ties keep their row order as in R
	for (int width = 1; width < m; width *= 2) {
		for (int lo = 0; lo < m; lo += 2 * width) {
			const int mid = (lo + width < m) ? lo + width : m;
			const int hi = (lo + 2 * width < m) ? lo + 2 * width : m;
			int a = lo, b = mid, k = lo;
			while (a < mid && b < hi) {
				// R's radix order treats -0 and 0 as equal; plain < does as well
				if (row[ord[b]] < row[ord[a]]) tmp[k++] = ord[b++];
				else tmp[k++] = ord[a++];
			}
			while (a < mid) tmp[k++] = ord[a++];
			while (b < hi) tmp[k++] = ord[b++];
		}
		ord.swap(tmp);
	}
	out.assign(ord.begin(), ord.begin() + s);
}

}  // namespace detail

// X: column-major n x p (as an R numeric matrix), finite values.
// K: number of clusters; n %% K must be 0. Returns labels in 1..K, identical
// to anticlust::balanced_clustering(X, K) (method = "centroid").
inline std::vector<int> balanced_clustering(const double* X, int n, int p, int K) {
	std::vector<int> labels(n, 0);
	if (n <= 0 || p <= 0 || K <= 0 || n % K != 0) return labels;
	const int s = n / K;  // group size (nn_centroid_clustering's K)

	// Working copy of the remaining rows, row-major, in their original order.
	int m = n;
	int pc = p;  // current column count (shrinks only in distance-matrix mode)
	std::vector<double> data(static_cast<std::size_t>(n) * p);
	for (int i = 0; i < n; ++i)
		for (int j = 0; j < p; ++j)
			data[static_cast<std::size_t>(i) * p + j] = X[static_cast<std::size_t>(j) * n + i];

	bool dist_mode = false;
	std::vector<double> distances(n);
	if (n == p && detail::is_distance_matrix(data, n)) {
		// to_matrix(): as.matrix(as.dist(x)) zeroes the diagonal
		for (int i = 0; i < n; ++i) data[static_cast<std::size_t>(i) * n + i] = 0.0;
		dist_mode = true;
		// distances_from_centroid() for a distance matrix: the row of the unit
		// whose largest distance is smallest (first on ties)
		int centroid = 0;
		double best = 0.0;
		for (int i = 0; i < n; ++i) {
			double mx = data[static_cast<std::size_t>(i) * n];
			for (int j = 1; j < n; ++j) {
				const double v = data[static_cast<std::size_t>(i) * n + j];
				if (v > mx) mx = v;
			}
			if (i == 0 || mx < best) { best = mx; centroid = i; }
		}
		for (int j = 0; j < n; ++j) distances[j] = data[static_cast<std::size_t>(centroid) * n + j];
	} else {
		// colMeans() and sqrt(colSums((t(x) - centroid)^2)) as R computes them:
		// long double accumulation, rounded to double at the end.
		std::vector<double> centroid(p);
		for (int j = 0; j < p; ++j) {
			long double sum = 0.0;
			for (int i = 0; i < n; ++i) sum += X[static_cast<std::size_t>(j) * n + i];
			sum /= n;
			centroid[j] = static_cast<double>(sum);
		}
		for (int i = 0; i < n; ++i) {
			long double sum = 0.0;
			for (int j = 0; j < p; ++j) {
				const double diff = X[static_cast<std::size_t>(j) * n + i] - centroid[j];
				const double sq = diff * diff;
				sum += sq;
			}
			distances[i] = std::sqrt(static_cast<double>(sum));
		}
	}

	std::vector<int> idx(n);
	for (int i = 0; i < n; ++i) idx[i] = i;
	std::vector<int> clustered;
	std::vector<char> drop;
	std::vector<double> next_data;
	int cluster_id = 1;
	std::vector<int> raw(n, 0);

	while (m > s - 1) {  // data_fits()
		// get_target(): which.max over the remaining distances
		int target = 0;
		for (int i = 1; i < m; ++i)
			if (distances[i] > distances[target]) target = i;

		// is_distance_matrix() is re-evaluated on the remaining data each round
		if (!dist_mode && m == pc && detail::is_distance_matrix(data, m)) dist_mode = true;

		if (dist_mode) {
			detail::order_row_first_s(data, m, target, s, clustered);
		} else {
			AnnKdTree tree(data.data(), m, pc);
			tree.k_search(&data[static_cast<std::size_t>(target) * pc], s, clustered);
		}

		drop.assign(m, 0);
		for (int c : clustered) {
			drop[c] = 1;
			raw[idx[c]] = cluster_id;
		}
		// subset_data_matrix(data, -clustered) and the parallel vectors
		const int m_new = m - s;
		if (dist_mode) {
			next_data.assign(static_cast<std::size_t>(m_new) * m_new, 0.0);
			int r = 0;
			for (int i = 0; i < m; ++i) {
				if (drop[i]) continue;
				int c2 = 0;
				for (int j = 0; j < m; ++j) {
					if (drop[j]) continue;
					next_data[static_cast<std::size_t>(r) * m_new + c2] = data[static_cast<std::size_t>(i) * m + j];
					++c2;
				}
				++r;
			}
			pc = m_new;
		} else {
			next_data.assign(static_cast<std::size_t>(m_new) * pc, 0.0);
			int r = 0;
			for (int i = 0; i < m; ++i) {
				if (drop[i]) continue;
				for (int j = 0; j < pc; ++j)
					next_data[static_cast<std::size_t>(r) * pc + j] = data[static_cast<std::size_t>(i) * pc + j];
				++r;
			}
		}
		data.swap(next_data);
		int r = 0;
		for (int i = 0; i < m; ++i) {
			if (drop[i]) continue;
			distances[r] = distances[i];
			idx[r] = idx[i];
			++r;
		}
		m = m_new;
		++cluster_id;
	}

	// order_cluster_vector(): relabel by order of first appearance
	std::vector<int> relabel(cluster_id + 1, 0);
	int next_label = 1;
	for (int i = 0; i < n; ++i) {
		const int c = raw[i];
		if (c == 0) continue;
		if (relabel[c] == 0) relabel[c] = next_label++;
		labels[i] = relabel[c];
	}
	return labels;
}

}  // namespace edi_balanced_clustering

#endif  // EDI_BALANCED_CLUSTERING_H
