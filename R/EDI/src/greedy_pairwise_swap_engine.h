#ifndef EDI_GREEDY_PAIRWISE_SWAP_ENGINE_H
#define EDI_GREEDY_PAIRWISE_SWAP_ENGINE_H

// Shared exhaustive best-improvement pairwise-swap local search engine
// (fix_design_hierarchy.md, TODO-31), extracted from three previously
// near-duplicate hand-rolled implementations: greedy_design_search_cpp's
// non-pair-mode exhaustive loop (design_fixed_greedy.cpp), and
// d_optimal_search_cpp/a_optimal_search_cpp's near-identical sorted-scan
// pruned loops (optimal_design_search.cpp).
//
// Two variants are provided, not one, because they are not behaviorally
// interchangeable:
//   - exhaustive_best_improvement_search(): the plain O(nt*nc)-per-round
//     scan every objective can use.
//   - exhaustive_best_improvement_search_pruned(): the sorted-scan
//     early-termination variant, which is only a VALID optimization for
//     objectives whose per-pair delta decomposes as
//     delta(i,j) >= outer_bound(i) + inner_bound(j) - prune_threshold(best_delta)
//     (true for the P/H quadratic-form objectives D-/A-optimal use; NOT
//     established for DesignFixedGreedy's Mahalanobis/abs-sum-diff
//     objectives, so greedy intentionally still uses the unpruned variant --
//     porting pruning there would need its own numerical derivation and
//     proof, not a mechanical refactor, and a wrong bound would silently
//     prune away real improving swaps rather than erroring).
//
// Both variants choose the same swap for a given allocation, including the
// subject-index rule for swaps tied within numerical tolerance.
// RNG streams for the *initial* allocation are unaffected either way, since
// this header only implements the post-initialization swap search.

#include <vector>
#include <algorithm>
#include <limits>
#include <utility>
#include "design_objective_tolerance.h"

namespace edi_search {

// Find the numerical minimum first. Pairwise "within tolerance" comparisons
// are not transitive; revisit a round only when it has a near tie, then pick
// the lexicographically first (treated subject, control subject) in the window.
template <typename Scan>
inline std::pair<int, int> best_improving_swap(
	const std::vector<int>& treated, const std::vector<int>& control,
	double epsilon, Scan scan
) {
	const double improvement_limit = -std::max(epsilon, objective_relative_tolerance);
	std::pair<int, int> best{-1, -1};
	double best_delta = improvement_limit;
	double runner_up = std::numeric_limits<double>::infinity();
	const auto cutoff = [&]() { return std::min(improvement_limit, objective_tie_upper(best_delta)); };
	scan(cutoff, [&](int ti, int ci, double delta) {
		if (delta < best_delta) {
			runner_up = best.first >= 0 ? best_delta : runner_up;
			best_delta = delta;
			best = {ti, ci};
		} else if (delta < improvement_limit && delta < runner_up) {
			runner_up = delta;
		}
	});
	if (best.first >= 0 && runner_up <= cutoff()) {
		scan(cutoff, [&](int ti, int ci, double delta) {
			if (delta < improvement_limit && delta <= cutoff() &&
			    std::pair{treated[ti], control[ci]} < std::pair{treated[best.first], control[best.second]}) {
				best = {ti, ci};
			}
		});
	}
	return best;
}

// The same choice as best_improving_swap() for a scan that visits every pair
// with a pure delta (the unpruned search), in one scan instead of two: the
// pairs that can still fall in the tie window are kept as they are visited.
// The window only shrinks as the minimum falls (objective_tie_upper() is
// increasing), so every pair in the final window was kept when visited, and
// the lowest (treated, control) subject pair among the kept pairs inside the
// final window is the pair a second scan would choose. Same draws, one scan
// (v1.1.0-TODO-329: the second scan made Greedy about 2x slower per draw).
template <typename Scan>
inline std::pair<int, int> best_improving_swap_one_scan(
	const std::vector<int>& treated, const std::vector<int>& control,
	double epsilon, Scan scan, std::vector<std::pair<std::pair<int, int>, double>>& window
) {
	const double improvement_limit = -std::max(epsilon, objective_relative_tolerance);
	std::pair<int, int> best{-1, -1};
	double best_delta = improvement_limit;
	double runner_up = std::numeric_limits<double>::infinity();
	const auto cutoff = [&]() { return std::min(improvement_limit, objective_tie_upper(best_delta)); };
	window.clear();
	double window_upper = cutoff();
	scan(cutoff, [&](int ti, int ci, double delta) {
		if (delta < best_delta) {
			runner_up = best.first >= 0 ? best_delta : runner_up;
			best_delta = delta;
			best = {ti, ci};
			window_upper = cutoff();
		} else if (delta < runner_up && delta < improvement_limit) {
			runner_up = delta;
		}
		if (delta <= window_upper && delta < improvement_limit) window.push_back({{ti, ci}, delta});
	});
	if (best.first >= 0 && runner_up <= cutoff()) {
		const double final_cutoff = cutoff();
		for (const auto& [pair, delta] : window) {
			if (delta <= final_cutoff &&
			    std::pair{treated[pair.first], control[pair.second]} < std::pair{treated[best.first], control[best.second]}) {
				best = pair;
			}
		}
	}
	return best;
}

template <typename Objective>
inline void apply_improving_swap(Objective& obj, std::vector<int>& treated,
	std::vector<int>& control, std::pair<int, int> choice) {
	int& i = treated[choice.first];
	int& j = control[choice.second];
	obj.apply_swap(i, j);
	std::swap(i, j);
}

// Each round scans every (treated, control) pair and applies the chosen swap
// until no improvement exceeds the tolerance. The vectors retain the final
// allocation's index partition.
//
// Objective must expose:
//   double delta(int i, int j) const   -- f(swap i<->j) - f(current);
//                                          negative means improving
//   void   apply_swap(int i, int j)    -- commit the swap, update any
//                                          internal incremental state
template <typename Objective>
inline void exhaustive_best_improvement_search(
	Objective& obj,
	std::vector<int>& treated,
	std::vector<int>& control,
	double epsilon = 0.0
) {
	const auto scan = [&](const auto&, const auto& visit) {
		const int nt = static_cast<int>(treated.size());
		const int nc = static_cast<int>(control.size());
		const int* const control_idx = control.data();
		for (int ti = 0; ti < nt; ti++) {
			const int i = treated[ti];
			for (int ci = 0; ci < nc; ci++) {
				visit(ti, ci, obj.delta(i, control_idx[ci]));
			}
		}
	};
	std::vector<std::pair<std::pair<int, int>, double>> window;
	while (true) {
		const auto choice = best_improving_swap_one_scan(treated, control, epsilon, scan, window);
		if (choice.first < 0) break;
		apply_improving_swap(obj, treated, control, choice);
	}
}

// Sorted-scan pruned variant of the same search, valid only when Objective
// additionally exposes a decomposable lower bound on delta(i,j):
//   double outer_bound(int i) const           -- "A[i]"
//   double inner_bound(int j) const           -- "B[j]"
//   double prune_threshold(double best_delta) const
//     -- such that delta(i,j) >= outer_bound(i) + inner_bound(j) -
//        prune_threshold(best_delta) is a VALID lower bound given the
//        current round's best delta found so far.
// `prune_threshold` takes the live best_delta rather than being a single
// fixed number because the two objectives already extracted here are not
// proven-safe under the same rule: D-optimal's bound is adaptive (provably
// safe to tighten as `best_delta` improves mid-round -- see
// d_optimal_search_cpp's derivation, ported verbatim into
// DOptimalPruneObjective), while A-optimal's bound is only proven against
// the round's *starting* objective value (a fixed threshold each round,
// ignoring `best_delta` entirely -- see a_optimal_search_cpp's derivation,
// ported verbatim into AOptimalPruneObjective in optimal_design_search.cpp).
// Applying D's adaptive rule to A's objective (or vice versa) would be an
// unproven bound -- silently pruning away a real improving swap is exactly
// the failure mode this split avoids. Each Objective's `prune_threshold`
// implementation encodes which rule is actually proven for its own math;
// the engine itself makes no assumption about which.
//
// Sorting treated/control ascending by outer_bound/inner_bound each round
// makes outer_bound(i) + inner_bound(j) non-decreasing along each axis,
// enabling the same early-termination structure d_optimal_search_cpp/
// a_optimal_search_cpp used independently before this extraction. Reaches
// the identical local optimum as the unpruned variant, just faster.
template <typename Objective>
inline void exhaustive_best_improvement_search_pruned(
	Objective& obj,
	std::vector<int>& treated,
	std::vector<int>& control,
	double epsilon = 0.0
) {
	if (treated.empty() || control.empty()) return;
	while (true) {
		std::stable_sort(treated.begin(), treated.end(), [&](int a, int b) {
			return obj.outer_bound(a) < obj.outer_bound(b);
		});
		std::stable_sort(control.begin(), control.end(), [&](int a, int b) {
			return obj.inner_bound(a) < obj.inner_bound(b);
		});

		const double inner_bound_min = obj.inner_bound(control.front());

		const auto scan = [&](const auto& cutoff, const auto& visit) {
			for (int ti = 0; ti < static_cast<int>(treated.size()); ti++) {
				const int i = treated[ti];
				const double outer_i = obj.outer_bound(i);
				if (outer_i + inner_bound_min > obj.prune_threshold(cutoff())) break;
				for (int ci = 0; ci < static_cast<int>(control.size()); ci++) {
					const int j = control[ci];
					if (outer_i + obj.inner_bound(j) > obj.prune_threshold(cutoff())) break;
					visit(ti, ci, obj.delta(i, j));
				}
			}
		};
		const auto choice = best_improving_swap(treated, control, epsilon, scan);
		if (choice.first < 0) break;
		apply_improving_swap(obj, treated, control, choice);
	}
}

} // namespace edi_search

#endif // EDI_GREEDY_PAIRWISE_SWAP_ENGINE_H
