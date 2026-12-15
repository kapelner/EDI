#ifndef EDI_RANGER_CORE_H
#define EDI_RANGER_CORE_H

// Portable (EDI_CORE_ONLY-safe, no R/Rcpp headers) entry points into the
// random-forest core vendored from ranger 0.18.0 (Marvin N. Wright et al.;
// C++ core MIT, R package GPL-3; see inst/COPYRIGHTS). EDI grows forests only
// to impute missing covariates (see edi_impute_missing_covariates() in
// R/helper_forest_imputation.R), so only regression and classification forests
// with ranger's default split rules are exposed here.
//
// These functions mirror what ranger's R wrapper (rangerCpp.cpp + ranger() /
// predict.ranger.forest()) passes to the C++ core for missRanger's calls:
// importance "none", splitrule variance (regression) / gini (classification),
// respect.unordered.factors = "ignore", no case or class weights, no
// split-select weights, no inbag, no regularization, save.memory = FALSE,
// oob.error = TRUE on training. Features must not contain NaN (missRanger
// only ever trains and predicts on completed features).
//
// Random numbers (owner, 2026-12-15): every draw comes from edi_rng::RRng (RNG.h)
// through edi_rng::bounded_rand / fisher_yates_shuffle, not from std::mt19937_64
// and <random> distributions, whose algorithms differ between standard
// libraries. A seed therefore gives the same forest on every platform, but no
// longer the same forest as the ranger R package (whose algorithm this still is).
//
// Thread-count invariance: tree i is seeded with edi_rng::seed_for_index(seed, i)
// and classification ties are drawn from a copy of the forest generator, so the
// forest, its out-of-bag predictions and its predictions do not depend on num_threads.
// A seed of 0 makes ranger draw from std::random_device; callers must never
// pass 0.
//
// The implementation (the vendored .inl bodies) is compiled exactly once, by
// the translation unit that includes "ranger_impl.h" (imputation_helpers.cpp
// in the R package). Other translation units include only this header.

#include <cstddef>
#include <cstdint>
#include <string>
#include <vector>

namespace edi_ranger {

// A grown forest, in the layout of ranger's R `forest` object (child.nodeIDs,
// split.varIDs, split.values, class.values; every variable is ordered, so
// is.ordered is not stored).
struct ForestModel {
	int treetype = 3;                 // 1 = classification, 3 = regression (ranger's codes)
	std::size_t num_trees = 0;
	std::size_t num_independent_variables = 0;
	std::vector<std::vector<std::vector<std::size_t>>> child_nodeIDs;
	std::vector<std::vector<std::size_t>> split_varIDs;
	std::vector<std::vector<double>> split_values;
	std::vector<double> class_values; // classification only
};

struct TrainSettings {
	int treetype = 3;
	unsigned int num_trees = 500;
	unsigned int mtry = 0;            // 0 = ranger default (floor(sqrt(p)), at least 1)
	unsigned int min_node_size = 0;   // 0 = ranger default (5 regression, 1 classification)
	unsigned int min_bucket = 0;      // 0 = ranger default (1)
	unsigned int max_depth = 0;       // 0 = unlimited
	bool replace = true;
	double sample_fraction = 1.0;
	unsigned int num_threads = 1;
	std::uint32_t seed = 1;           // must be nonzero
};

struct TrainResult {
	ForestModel forest;
	std::vector<double> oob_predictions; // NaN where a row was never out of bag
	double prediction_error = 0.0;       // OOB MSE (regression) or misclassification rate
	unsigned int mtry = 0;
	unsigned int min_node_size = 0;
};

// x: column-major n x p matrix of numeric features (factor codes, 0/1
// logicals); y: length-n response (numeric for regression, class codes for
// classification). Throws std::runtime_error on invalid input.
TrainResult train_forest(const TrainSettings& settings, const double* x, std::size_t n, std::size_t p,
	const double* y);

// Predicts n rows of x (column-major, same p and column order as training).
// seed matters only for classification ties.
std::vector<double> predict_forest(const ForestModel& forest, const double* x, std::size_t n, std::size_t p,
	std::uint32_t seed, unsigned int num_threads);

} // namespace edi_ranger

#endif // EDI_RANGER_CORE_H
