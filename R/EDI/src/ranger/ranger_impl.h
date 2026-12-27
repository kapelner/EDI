#ifndef EDI_RANGER_IMPL_H
#define EDI_RANGER_IMPL_H

// Implementation of the pruned ranger 0.18.0 core plus edi_ranger_core.h.
// Include from EXACTLY ONE translation unit (imputation_helpers.cpp in the R
// package; one binding .cpp in a future Python build): the .inl files hold
// ranger's non-inline .cpp bodies, so a second inclusion is a duplicate
// definition at link time. This keeps the R package's build system unchanged
// (no new top-level src/*.cpp, so neither Makevars nor configure's unity
// groups need regenerating).
//
// Provenance: ranger 0.18.0, CRAN source tarball, src/ directory. Authors:
// Marvin N. Wright (aut, cre), Stefan Wager (ctb), Philipp Probst (ctb). The
// C++ core files carry ranger's MIT notice (kept verbatim at the top of each
// file); the ranger R package as a whole is GPL-3, the same license as EDI.
//
// Kept (what missRanger's ranger() / predict() calls exercise): regression
// and classification trees and forests; bootstrap with replacement and
// sub-sampling without replacement (sample.fraction); the default split rules,
// variance (regression) and gini (classification), with ranger's small-q /
// large-q split search on the pre-sorted data; mtry, min.node.size, min.bucket
// (default only), max.depth, num.trees; out-of-bag predictions and the OOB
// prediction error; prediction on new data from the stored node arrays
// (child.nodeIDs, split.varIDs, split.values, class.values); the explicit
// forest seed with tree i seeded by edi_rng::seed_for_index(seed, i); classification ties broken
// from copies of the seeded generators; std::thread tree-parallelism.
//
// Removed: survival, probability and quantile forests (ForestSurvival,
// ForestProbability, TreeSurvival, TreeProbability); the extratrees, maxstat,
// beta, hellinger, poisson, logrank and C-index split rules; variable importance
// (impurity, corrected impurity, permutation, casewise/local); case weights,
// class weights and class-wise sampling; split.select.weights and
// always.split.variables; regularization; manual inbag and kept inbag counts;
// holdout mode; node statistics; terminal-node and predict.all prediction
// types; missing-value handling in features (na.learn); unordered-factor
// partitioning (respect.unordered.factors = "partition"/"order"); GenABEL/SNP
// data; the sparse (DataSparse) and Rcpp (DataRcpp) data classes and the
// float/char storage classes (Data now stores doubles itself); memory-saving
// splitting (save.memory); reading data and saving/loading forests via files;
// verbose and progress output and the R interrupt hooks; the Rcpp wrapper
// (rangerCpp.cpp, utilityRcpp.cpp, RcppExports.cpp).
//
// Behaviour notes: upstream draws a random seed from std::random_device when
// seed == 0; here seed 0 is an error. An exception thrown inside a worker
// thread is rethrown after the join instead of terminating the process.
// Golden tests (R/dev_tests/testthat_bulk/
// test-forest-imputation-golden-vs-ranger-missranger.R) check that the forest is as
// accurate as the ranger R package's for the kept settings, that it does not depend
// on the thread count, and pin its output for a fixed seed. Since 2026-12-15 the
// draws come from edi_rng::RRng, so the forests are no longer bit-identical to ranger's.

#include "edi_ranger_core.h"

#include <cmath>
#include <limits>
#include <memory>
#include <stdexcept>
#include <utility>

#include "globals.h"
#include "utility.h"
#include "Data.h"
#include "Tree.h"
#include "TreeRegression.h"
#include "TreeClassification.h"
#include "Forest.h"
#include "ForestRegression.h"
#include "ForestClassification.h"

#include "utility.inl"
#include "Data.inl"
#include "Tree.inl"
#include "TreeRegression.inl"
#include "TreeClassification.inl"
#include "Forest.inl"
#include "ForestRegression.inl"
#include "ForestClassification.inl"

namespace edi_ranger {

namespace detail {

inline void check_finite_features(const double* x, std::size_t len) {
	for (std::size_t i = 0; i < len; ++i) {
		if (std::isnan(x[i])) {
			throw std::runtime_error("missing values in the features.");
		}
	}
}

inline std::unique_ptr<ranger::Forest> make_forest(int treetype) {
	if (treetype == ranger::TREE_CLASSIFICATION) {
		return std::make_unique<ranger::ForestClassification>();
	}
	if (treetype == ranger::TREE_REGRESSION) {
		return std::make_unique<ranger::ForestRegression>();
	}
	throw std::runtime_error("only regression and classification forests are supported.");
}

} // namespace detail

TrainResult train_forest(const TrainSettings& s, const double* x, std::size_t n, std::size_t p, const double* y) {
	if (n < 1 || p < 1) throw std::runtime_error("need at least one row and one feature.");
	if (s.num_trees < 1) throw std::runtime_error("num_trees must be positive.");
	for (std::size_t i = 0; i < n; ++i) {
		if (std::isnan(y[i])) throw std::runtime_error("missing values in the response.");
	}
	detail::check_finite_features(x, n * p);
	std::unique_ptr<ranger::Forest> forest = detail::make_forest(s.treetype);
	std::unique_ptr<ranger::Data> data = std::make_unique<ranger::Data>(std::vector<double>(x, x + n * p),
		std::vector<double>(y, y + n), n, p);

	forest->init(std::move(data), s.mtry, s.num_trees, s.seed, s.num_threads, s.min_node_size, s.min_bucket,
		false /* prediction_mode */, s.replace, s.sample_fraction, s.max_depth);
	forest->run(true /* oob error */);

	TrainResult out;
	out.oob_predictions = forest->getPredictions();
	out.prediction_error = forest->getOverallPredictionError();
	out.mtry = forest->getMtry();
	out.min_node_size = forest->getMinNodeSize();
	out.forest.treetype = s.treetype;
	out.forest.num_trees = forest->getNumTrees();
	out.forest.num_independent_variables = forest->getNumIndependentVariables();
	out.forest.child_nodeIDs = forest->getChildNodeIDs();
	out.forest.split_varIDs = forest->getSplitVarIDs();
	out.forest.split_values = forest->getSplitValues();
	if (s.treetype == ranger::TREE_CLASSIFICATION) {
		out.forest.class_values = static_cast<ranger::ForestClassification&>(*forest).getClassValues();
	}
	return out;
}

std::vector<double> predict_forest(const ForestModel& fm, const double* x, std::size_t n, std::size_t p,
		std::uint32_t seed, unsigned int num_threads) {
	if (fm.num_trees < 1 || fm.child_nodeIDs.size() != fm.num_trees || fm.split_varIDs.size() != fm.num_trees ||
			fm.split_values.size() != fm.num_trees) {
		throw std::runtime_error("invalid forest.");
	}
	if (p != fm.num_independent_variables) {
		throw std::runtime_error("new data has a different number of features than the forest.");
	}
	for (std::size_t t = 0; t < fm.num_trees; ++t) {
		const std::size_t nodes = fm.split_values[t].size();
		if (fm.child_nodeIDs[t].size() != 2 || fm.child_nodeIDs[t][0].size() != nodes ||
				fm.child_nodeIDs[t][1].size() != nodes || fm.split_varIDs[t].size() != nodes) {
			throw std::runtime_error("invalid forest.");
		}
		for (std::size_t k = 0; k < nodes; ++k) {
			if (fm.child_nodeIDs[t][0][k] >= nodes || fm.child_nodeIDs[t][1][k] >= nodes || fm.split_varIDs[t][k] >= p) {
				throw std::runtime_error("invalid forest.");
			}
		}
	}
	if (n == 0) return std::vector<double>();
	detail::check_finite_features(x, n * p);
	std::unique_ptr<ranger::Forest> forest = detail::make_forest(fm.treetype);
	// The response is never read in prediction mode.
	std::unique_ptr<ranger::Data> data = std::make_unique<ranger::Data>(std::vector<double>(x, x + n * p),
		std::vector<double>(n, 0.0), n, p);

	// The values predict.ranger.forest() passes in prediction mode.
	forest->init(std::move(data), 0, static_cast<ranger::uint>(fm.num_trees), seed, num_threads, 0, 0,
		true /* prediction_mode */, true, 1.0, 0);

	auto child_nodeIDs = fm.child_nodeIDs;
	auto split_varIDs = fm.split_varIDs;
	auto split_values = fm.split_values;
	if (fm.treetype == ranger::TREE_CLASSIFICATION) {
		auto class_values = fm.class_values;
		static_cast<ranger::ForestClassification&>(*forest).loadForest(fm.num_trees, child_nodeIDs, split_varIDs,
			split_values, class_values);
	} else {
		static_cast<ranger::ForestRegression&>(*forest).loadForest(fm.num_trees, child_nodeIDs, split_varIDs,
			split_values);
	}
	forest->run(false);
	return forest->getPredictions();
}

} // namespace edi_ranger

#endif // EDI_RANGER_IMPL_H
