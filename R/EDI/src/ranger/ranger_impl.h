#ifndef EDI_RANGER_IMPL_H
#define EDI_RANGER_IMPL_H

// Implementation of the vendored ranger 0.18.0 core plus edi_ranger_core.h.
// Include from EXACTLY ONE translation unit (imputation_helpers.cpp in the R
// package; one binding .cpp in a future Python build): the vendored .inl files
// hold ranger's non-inline .cpp bodies, so a second inclusion is a duplicate
// definition at link time. This keeps the R package's build system unchanged
// (no new top-level src/*.cpp, so neither Makevars nor configure's unity
// groups need regenerating).
//
// Provenance: ranger 0.18.0, CRAN source tarball, src/ directory. Authors:
// Marvin N. Wright (aut, cre), Stefan Wager (ctb), Philipp Probst (ctb). The
// C++ core files carry ranger's MIT notice (kept verbatim at the top of each
// file); the ranger R package as a whole is GPL-3, the same license as EDI.
//
// Files vendored (src/ranger/): globals.h, utility.h/.inl, Data.h/.inl,
// DataDouble.h, DataChar.h, DataFloat.h, Forest.h/.inl, ForestRegression.h/.inl,
// ForestClassification.h/.inl, Tree.h/.inl, TreeRegression.h/.inl,
// TreeClassification.h/.inl.
// Files NOT vendored (unused by EDI): ForestSurvival, ForestProbability,
// TreeSurvival, TreeProbability, DataSparse (Eigen sparse input), DataRcpp,
// rangerCpp.cpp, utilityRcpp.cpp, RcppExports.cpp, AAA_check_cpp14.cpp.
// The alternative split rules inside the kept files (extratrees, maxstat,
// beta, hellinger, poisson) and ranger's file I/O members are left in place:
// they are unreachable from EDI's entry points, and removing code from inside
// upstream functions would make each future ranger update a hand merge.
//
// EDI modifications to the vendored files (behaviour unchanged):
//   1. each .cpp renamed .inl (compiled only through this header);
//   2. include guards prefixed EDI_RANGER_ (the generic DATA_H_/TREE_H_/
//      UTILITY_H_ guards could collide inside EDI's unity translation units);
//   3. an "EDI: vendored ..." comment under each file's license notice;
//   4. utility.inl mylgamma(): the lgamma_r-free branch is also taken on any
//      _WIN32 toolchain (upstream keyed it on its own WIN_R_BUILD flag, which
//      EDI's build does not define; mingw has no lgamma_r);
//   5. warnings that -Wall -Wextra raise in the vendored code are silenced
//      locally below with diagnostic pragmas (no code edits).
// R_BUILD is never defined: the core uses its standalone (non-Rcpp) code
// paths, which differ from ranger's R build only in progress output and in
// polling R for user interrupts while trees grow.

#include "edi_ranger_core.h"

#include <cmath>
#include <limits>
#include <memory>
#include <stdexcept>
#include <utility>

#if defined(__GNUC__) || defined(__clang__)
#pragma GCC diagnostic push
#pragma GCC diagnostic ignored "-Wunused-parameter"
#pragma GCC diagnostic ignored "-Wignored-qualifiers"
#pragma GCC diagnostic ignored "-Wsign-compare"
#pragma GCC diagnostic ignored "-Wunused-variable"
#pragma GCC diagnostic ignored "-Wunused-but-set-variable"
#pragma GCC diagnostic ignored "-Wmisleading-indentation"
#pragma GCC diagnostic ignored "-Wimplicit-fallthrough"
#if defined(__clang__)
#pragma GCC diagnostic ignored "-Wunknown-warning-option"
#endif
#endif

#include "globals.h"
#include "utility.h"
#include "Data.h"
#include "DataDouble.h"
#include "DataChar.h"
#include "DataFloat.h"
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

// Column-major in-memory data, the portable twin of ranger's DataRcpp
// (same get_x/get_y semantics, std::vector storage instead of Rcpp matrices).
class DataEdi : public ranger::Data {
public:
	DataEdi(std::vector<double> x_in, std::vector<double> y_in, std::vector<std::string> names,
			std::size_t n_rows, std::size_t n_cols, bool has_na) :
			x(std::move(x_in)), y(std::move(y_in)) {
		this->variable_names = std::move(names);
		this->num_rows = n_rows;
		this->num_cols = n_cols;
		this->num_cols_no_snp = n_cols;
		this->any_na = has_na;
	}
	DataEdi(const DataEdi&) = delete;
	DataEdi& operator=(const DataEdi&) = delete;
	~DataEdi() override = default;

	double get_x(std::size_t row, std::size_t col) const override {
		std::size_t col_permuted = col;
		if (col >= num_cols) {
			col = getUnpermutedVarID(col);
			row = getPermutedSampleID(row);
		}
		if (col < num_cols_no_snp) {
			return x[col * num_rows + row];
		}
		return getSnp(row, col, col_permuted);
	}
	double get_y(std::size_t row, std::size_t col) const override {
		return y[col * num_rows + row];
	}
	void reserveMemory(std::size_t) override {}
	void set_x(std::size_t col, std::size_t row, double value, bool&) override {
		x[col * num_rows + row] = value;
	}
	void set_y(std::size_t col, std::size_t row, double value, bool&) override {
		y[col * num_rows + row] = value;
	}

private:
	std::vector<double> x;
	std::vector<double> y;
};

namespace detail {

inline std::vector<std::string> default_names(std::size_t p) {
	std::vector<std::string> names(p);
	for (std::size_t j = 0; j < p; ++j) names[j] = "x" + std::to_string(j + 1);
	return names;
}

inline bool any_nan(const double* x, std::size_t len) {
	for (std::size_t i = 0; i < len; ++i) {
		if (std::isnan(x[i])) return true;
	}
	return false;
}

} // namespace detail

TrainResult train_forest(const TrainSettings& s, const double* x, std::size_t n, std::size_t p,
		const double* y) {
	if (s.treetype != ranger::TREE_REGRESSION && s.treetype != ranger::TREE_CLASSIFICATION) {
		throw std::runtime_error("edi_ranger: only regression and classification forests are supported.");
	}
	if (n < 1 || p < 1) throw std::runtime_error("edi_ranger: need at least one row and one feature.");
	if (s.seed == 0) throw std::runtime_error("edi_ranger: seed must be nonzero.");
	if (s.num_trees < 1) throw std::runtime_error("edi_ranger: num_trees must be positive.");
	if (detail::any_nan(y, n)) throw std::runtime_error("edi_ranger: missing values in the response.");
	const bool has_na = detail::any_nan(x, n * p);
	std::unique_ptr<ranger::Data> data(new DataEdi(std::vector<double>(x, x + n * p), std::vector<double>(y, y + n),
		detail::default_names(p), n, p, has_na));

	std::unique_ptr<ranger::Forest> forest;
	if (s.treetype == ranger::TREE_CLASSIFICATION) {
		forest.reset(new ranger::ForestClassification());
	} else {
		forest.reset(new ranger::ForestRegression());
	}

	std::vector<uint> min_node_size{s.min_node_size};
	std::vector<uint> min_bucket{s.min_bucket};
	std::vector<std::vector<double>> split_select_weights;
	std::vector<std::string> always_split_variable_names;
	std::vector<std::string> unordered_variable_names;
	std::vector<double> cw;
	std::vector<std::vector<std::size_t>> manual_inbag;
	std::vector<double> sample_fraction{s.sample_fraction};
	std::vector<double> regularization_factor;

	forest->initR(std::move(data), s.mtry, s.num_trees, nullptr, s.seed, s.num_threads, ranger::IMP_NONE,
		min_node_size, min_bucket, split_select_weights, always_split_variable_names,
		false /* prediction_mode */, s.replace, unordered_variable_names, s.save_memory,
		ranger::LOGRANK /* splitrule code 1: variance / gini */, cw, manual_inbag,
		false /* predict_all */, false /* keep_inbag */, sample_fraction, ranger::DEFAULT_ALPHA,
		ranger::DEFAULT_MINPROP, ranger::DEFAULT_POISSON_TAU, false /* holdout */, ranger::RESPONSE,
		ranger::DEFAULT_NUM_RANDOM_SPLITS, false /* order_snps */, s.max_depth, regularization_factor,
		false /* regularization_usedepth */, false /* node_stats */);
	forest->run(false, true /* oob error */);

	TrainResult out;
	const auto& preds = forest->getPredictions();
	if (!preds.empty() && !preds[0].empty()) out.oob_predictions = preds[0][0];
	out.prediction_error = forest->getOverallPredictionError();
	out.mtry = forest->getMtry();
	out.min_node_size = forest->getMinNodeSize().empty() ? 0u : forest->getMinNodeSize()[0];
	out.forest.treetype = s.treetype;
	out.forest.num_trees = forest->getNumTrees();
	out.forest.num_independent_variables = forest->getNumIndependentVariables();
	out.forest.child_nodeIDs = forest->getChildNodeIDs();
	out.forest.split_varIDs = forest->getSplitVarIDs();
	out.forest.split_values = forest->getSplitValues();
	out.forest.is_ordered = forest->getIsOrderedVariable();
	if (s.treetype == ranger::TREE_CLASSIFICATION) {
		out.forest.class_values = static_cast<ranger::ForestClassification&>(*forest).getClassValues();
	}
	return out;
}

std::vector<double> predict_forest(const ForestModel& fm, const double* x, std::size_t n, std::size_t p,
		std::uint32_t seed, unsigned int num_threads) {
	if (fm.num_trees < 1 || fm.child_nodeIDs.size() != fm.num_trees) {
		throw std::runtime_error("edi_ranger: invalid forest.");
	}
	if (p != fm.num_independent_variables) {
		throw std::runtime_error("edi_ranger: new data has a different number of features than the forest.");
	}
	if (seed == 0) throw std::runtime_error("edi_ranger: seed must be nonzero.");
	if (n == 0) return std::vector<double>();
	const bool has_na = detail::any_nan(x, n * p);
	// ranger's predict passes a 2 x 1 dummy response; get_y is never called in prediction.
	std::unique_ptr<ranger::Data> data(new DataEdi(std::vector<double>(x, x + n * p), std::vector<double>(n, 0.0),
		detail::default_names(p), n, p, has_na));

	std::unique_ptr<ranger::Forest> forest;
	if (fm.treetype == ranger::TREE_CLASSIFICATION) {
		forest.reset(new ranger::ForestClassification());
	} else if (fm.treetype == ranger::TREE_REGRESSION) {
		forest.reset(new ranger::ForestRegression());
	} else {
		throw std::runtime_error("edi_ranger: only regression and classification forests are supported.");
	}

	// The values predict.ranger.forest() passes in prediction mode.
	std::vector<uint> min_node_size{0};
	std::vector<uint> min_bucket{0};
	std::vector<std::vector<double>> split_select_weights;
	std::vector<std::string> always_split_variable_names;
	std::vector<std::string> unordered_variable_names;
	std::vector<double> cw;
	std::vector<std::vector<std::size_t>> manual_inbag;
	std::vector<double> sample_fraction{1.0};
	std::vector<double> regularization_factor;

	forest->initR(std::move(data), 0, static_cast<uint>(fm.num_trees), nullptr, seed, num_threads, ranger::IMP_NONE,
		min_node_size, min_bucket, split_select_weights, always_split_variable_names,
		true /* prediction_mode */, true, unordered_variable_names, false, ranger::LOGRANK, cw, manual_inbag,
		false, false, sample_fraction, 0.0, 0.0, 1.0, false, ranger::RESPONSE, 1, false, 0,
		regularization_factor, false, false);

	auto child_nodeIDs = fm.child_nodeIDs;
	auto split_varIDs = fm.split_varIDs;
	auto split_values = fm.split_values;
	auto is_ordered = fm.is_ordered;
	if (fm.treetype == ranger::TREE_CLASSIFICATION) {
		auto class_values = fm.class_values;
		static_cast<ranger::ForestClassification&>(*forest).loadForest(fm.num_trees, child_nodeIDs, split_varIDs,
			split_values, class_values, is_ordered);
	} else {
		static_cast<ranger::ForestRegression&>(*forest).loadForest(fm.num_trees, child_nodeIDs, split_varIDs,
			split_values, is_ordered);
	}
	forest->run(false, false);
	const auto& preds = forest->getPredictions();
	if (preds.empty() || preds[0].empty()) return std::vector<double>(n, std::numeric_limits<double>::quiet_NaN());
	return preds[0][0];
}

} // namespace edi_ranger

#if defined(__GNUC__) || defined(__clang__)
#pragma GCC diagnostic pop
#endif

#endif // EDI_RANGER_IMPL_H
