#include <Rcpp.h>
#include <unordered_set>
#include "RNG.h"
// The vendored ranger core is compiled in this translation unit only (see ranger/ranger_impl.h).
#include "ranger/ranger_impl.h"

using namespace Rcpp;

// [[Rcpp::export]]
LogicalVector columns_have_missingness_cpp(List df) {
	int n_cols = df.size();
	LogicalVector has_missing(n_cols);

	for (int j = 0; j < n_cols; ++j) {
	SEXP col = df[j];
	int col_type = TYPEOF(col);
	bool found_na = false;

	switch(col_type) {
		case REALSXP: {
		NumericVector vec(col);
		for (int i = 0; i < vec.size(); ++i) {
			if (NumericVector::is_na(vec[i])) {
			found_na = true;
			break;
			}
		}
		break;
		}
		case INTSXP: {
		IntegerVector vec(col);
		for (int i = 0; i < vec.size(); ++i) {
			if (IntegerVector::is_na(vec[i])) {
			found_na = true;
			break;
			}
		}
		break;
		}
		case STRSXP: {
		CharacterVector vec(col);
		for (int i = 0; i < vec.size(); ++i) {
			if (CharacterVector::is_na(vec[i])) {
			found_na = true;
			break;
			}
		}
		break;
		}
		case LGLSXP: {
		LogicalVector vec(col);
		for (int i = 0; i < vec.size(); ++i) {
			if (LogicalVector::is_na(vec[i])) {
			found_na = true;
			break;
			}
		}
		break;
		}
		default:
		found_na = false;
	}

	has_missing[j] = found_na;
	}

	// Set names if the input has names
	SEXP names_attr = Rf_getAttrib(df, R_NamesSymbol);
	if (names_attr != R_NilValue) {
	has_missing.names() = CharacterVector(names_attr);
	}

	return has_missing;
}

// [[Rcpp::export]]
List create_missingness_indicators_cpp(List df, IntegerVector col_indices) {
	int n_cols = col_indices.size();
	int n_rows = 0;

	if (df.size() > 0) {
	SEXP first_col = df[0];
	n_rows = Rf_length(first_col);
	}

	List result(n_cols);
	CharacterVector result_names(n_cols);

	for (int j = 0; j < n_cols; ++j) {
	int col_idx = col_indices[j] - 1; // R to C++ indexing
	SEXP col = df[col_idx];
	int col_type = TYPEOF(col);

	IntegerVector indicator(n_rows);

	switch(col_type) {
		case REALSXP: {
		NumericVector vec(col);
		for (int i = 0; i < n_rows; ++i) {
			indicator[i] = NumericVector::is_na(vec[i]) ? 1 : 0;
		}
		break;
		}
		case INTSXP: {
		IntegerVector vec(col);
		for (int i = 0; i < n_rows; ++i) {
			indicator[i] = IntegerVector::is_na(vec[i]) ? 1 : 0;
		}
		break;
		}
		case STRSXP: {
		CharacterVector vec(col);
		for (int i = 0; i < n_rows; ++i) {
			indicator[i] = CharacterVector::is_na(vec[i]) ? 1 : 0;
		}
		break;
		}
		case LGLSXP: {
		LogicalVector vec(col);
		for (int i = 0; i < n_rows; ++i) {
			indicator[i] = LogicalVector::is_na(vec[i]) ? 1 : 0;
		}
		break;
		}
		default:
		// Unknown type, mark all as 0
		std::fill(indicator.begin(), indicator.end(), 0);
	}

	result[j] = indicator;

	// Generate name for this indicator column
	CharacterVector col_names = df.names();
	if (col_names.size() > col_idx) {
		std::string base_name = Rcpp::as<std::string>(col_names[col_idx]);
		result_names[j] = base_name + "_is_missing";
	} else {
		result_names[j] = "V" + std::to_string(col_idx + 1) + "_is_missing";
	}
	}

	result.names() = result_names;
	return result;
}

// [[Rcpp::export]]
IntegerVector count_unique_values_cpp(List df) {
	int n_cols = df.size();
	IntegerVector unique_counts(n_cols);

	for (int j = 0; j < n_cols; ++j) {
	SEXP col = df[j];
	int col_type = TYPEOF(col);
	int unique_count = 0;

	switch(col_type) {
		case REALSXP: {
		NumericVector vec(col);
		std::unordered_set<double> unique_vals;
		for (int i = 0; i < vec.size(); ++i) {
			if (!NumericVector::is_na(vec[i])) {
			unique_vals.insert(vec[i]);
			}
		}
		unique_count = unique_vals.size();
		// Add 1 if there are any NAs (NA counts as a unique value)
		for (int i = 0; i < vec.size(); ++i) {
			if (NumericVector::is_na(vec[i])) {
			unique_count++;
			break;
			}
		}
		break;
		}
		case INTSXP: {
		IntegerVector vec(col);
		std::unordered_set<int> unique_vals;
		bool has_na = false;
		for (int i = 0; i < vec.size(); ++i) {
			if (IntegerVector::is_na(vec[i])) {
			has_na = true;
			} else {
			unique_vals.insert(vec[i]);
			}
		}
		unique_count = unique_vals.size() + (has_na ? 1 : 0);
		break;
		}
		case STRSXP: {
		CharacterVector vec(col);
		std::unordered_set<std::string> unique_vals;
		bool has_na = false;
		for (int i = 0; i < vec.size(); ++i) {
			if (CharacterVector::is_na(vec[i])) {
			has_na = true;
			} else {
			unique_vals.insert(Rcpp::as<std::string>(vec[i]));
			}
		}
		unique_count = unique_vals.size() + (has_na ? 1 : 0);
		break;
		}
		case LGLSXP: {
		LogicalVector vec(col);
		std::unordered_set<int> unique_vals;
		bool has_na = false;
		for (int i = 0; i < vec.size(); ++i) {
			if (LogicalVector::is_na(vec[i])) {
			has_na = true;
			} else {
			unique_vals.insert(vec[i]);
			}
		}
		unique_count = unique_vals.size() + (has_na ? 1 : 0);
		break;
		}
		default:
		unique_count = 0;
	}

	unique_counts[j] = unique_count;
	}

	// Set names if the input has names
	SEXP names_attr = Rf_getAttrib(df, R_NamesSymbol);
	if (names_attr != R_NilValue) {
	unique_counts.names() = CharacterVector(names_attr);
	}

	return unique_counts;
}

// ---------------------------------------------------------------------------
// Random-forest covariate imputation: R glue for the ranger 0.18.0 core
// vendored in src/ranger/ (Marvin N. Wright et al.; see inst/COPYRIGHTS). The
// chained-imputation loop that calls these lives in
// R/helper_forest_imputation.R.
// ---------------------------------------------------------------------------

namespace {

Rcpp::List edi_ranger_forest_to_list(const edi_ranger::ForestModel& f) {
	return Rcpp::List::create(
		Rcpp::Named("treetype") = f.treetype,
		Rcpp::Named("num.trees") = static_cast<double>(f.num_trees),
		Rcpp::Named("num.independent.variables") = static_cast<double>(f.num_independent_variables),
		Rcpp::Named("child.nodeIDs") = Rcpp::wrap(f.child_nodeIDs),
		Rcpp::Named("split.varIDs") = Rcpp::wrap(f.split_varIDs),
		Rcpp::Named("split.values") = Rcpp::wrap(f.split_values),
		Rcpp::Named("is.ordered") = Rcpp::wrap(f.is_ordered),
		Rcpp::Named("class.values") = Rcpp::wrap(f.class_values));
}

edi_ranger::ForestModel edi_ranger_forest_from_list(const Rcpp::List& l) {
	edi_ranger::ForestModel f;
	f.treetype = Rcpp::as<int>(l["treetype"]);
	f.num_trees = static_cast<std::size_t>(Rcpp::as<double>(l["num.trees"]));
	f.num_independent_variables = static_cast<std::size_t>(Rcpp::as<double>(l["num.independent.variables"]));
	f.child_nodeIDs = Rcpp::as<std::vector<std::vector<std::vector<std::size_t>>>>(l["child.nodeIDs"]);
	f.split_varIDs = Rcpp::as<std::vector<std::vector<std::size_t>>>(l["split.varIDs"]);
	f.split_values = Rcpp::as<std::vector<std::vector<double>>>(l["split.values"]);
	f.is_ordered = Rcpp::as<std::vector<bool>>(l["is.ordered"]);
	f.class_values = Rcpp::as<std::vector<double>>(l["class.values"]);
	return f;
}

// ranger's R wrapper passes its seed as a double that Rcpp truncates to
// unsigned int; do the same so a seed drawn by runif() maps identically.
std::uint32_t edi_ranger_seed_from_double(double seed) {
	if (!(seed >= 1.0) || seed > 4294967295.0) {
		Rcpp::stop("edi_ranger: seed must be in [1, 2^32 - 1].");
	}
	return static_cast<std::uint32_t>(seed);
}

unsigned int edi_ranger_threads(int num_threads) {
	return num_threads < 1 ? 1u : static_cast<unsigned int>(num_threads);
}

} // namespace

// Grows one regression (treetype 3) or classification (treetype 1) forest
// on the column-major numeric matrix x. Returns the forest (ranger's layout),
// the out-of-bag predictions and the out-of-bag prediction error.
// [[Rcpp::export]]
Rcpp::List edi_ranger_train_cpp(Rcpp::NumericMatrix x, Rcpp::NumericVector y, int treetype, int num_trees,
		int mtry, int min_node_size, int max_depth, bool replace, double sample_fraction, int num_threads,
		double seed) {
	if (y.size() != x.nrow()) Rcpp::stop("edi_ranger_train_cpp: y must have one entry per row of x.");
	if (mtry < 0 || min_node_size < 0 || max_depth < 0 || num_trees < 1) {
		Rcpp::stop("edi_ranger_train_cpp: invalid forest settings.");
	}
	if (!(sample_fraction > 0.0 && sample_fraction <= 1.0)) {
		Rcpp::stop("edi_ranger_train_cpp: sample_fraction must be in (0, 1].");
	}
	edi_ranger::TrainSettings s;
	s.treetype = treetype;
	s.num_trees = static_cast<unsigned int>(num_trees);
	s.mtry = static_cast<unsigned int>(mtry);
	s.min_node_size = static_cast<unsigned int>(min_node_size);
	s.max_depth = static_cast<unsigned int>(max_depth);
	s.replace = replace;
	s.sample_fraction = sample_fraction;
	s.num_threads = edi_ranger_threads(num_threads);
	s.seed = edi_ranger_seed_from_double(seed);
	edi_ranger::TrainResult r;
	try {
		r = edi_ranger::train_forest(s, x.begin(), static_cast<std::size_t>(x.nrow()),
			static_cast<std::size_t>(x.ncol()), y.begin());
	} catch (std::exception& e) {
		Rcpp::stop(std::string("random forest: ") + e.what());
	}
	return Rcpp::List::create(
		Rcpp::Named("forest") = edi_ranger_forest_to_list(r.forest),
		Rcpp::Named("predictions") = Rcpp::wrap(r.oob_predictions),
		Rcpp::Named("prediction.error") = r.prediction_error,
		Rcpp::Named("mtry") = static_cast<int>(r.mtry),
		Rcpp::Named("min.node.size") = static_cast<int>(r.min_node_size));
}

// Predicts the rows of x (same columns as training) from a forest returned
// by edi_ranger_train_cpp(); seed only breaks classification ties.
// [[Rcpp::export]]
Rcpp::NumericVector edi_ranger_predict_cpp(Rcpp::List forest, Rcpp::NumericMatrix x, double seed, int num_threads) {
	edi_ranger::ForestModel f = edi_ranger_forest_from_list(forest);
	std::vector<double> pred;
	try {
		pred = edi_ranger::predict_forest(f, x.begin(), static_cast<std::size_t>(x.nrow()),
			static_cast<std::size_t>(x.ncol()), edi_ranger_seed_from_double(seed), edi_ranger_threads(num_threads));
	} catch (std::exception& e) {
		Rcpp::stop(std::string("random forest prediction: ") + e.what());
	}
	return Rcpp::wrap(pred);
}

// EDI-native imputation seeding: a nonzero 32-bit seed for draw number
// `counter` of the imputation seeded with `base_seed` (SplitMix64, as in
// edi_rng::seed_for_index). Never touches R's RNG.
// [[Rcpp::export]]
double edi_imputation_seed_cpp(double base_seed, double counter) {
	std::uint64_t base = static_cast<std::uint64_t>(static_cast<std::int64_t>(base_seed));
	std::uint32_t s = edi_rng::seed_for_index(base, static_cast<std::uint64_t>(counter));
	return static_cast<double>(s == 0u ? 1u : s);
}

// k draws with replacement from 1..pool_size (1-based indices), from
// EDI's portable Mersenne-Twister seeded with `seed`. Never touches R's RNG.
// [[Rcpp::export]]
Rcpp::IntegerVector edi_sample_with_replacement_cpp(int pool_size, int k, double seed) {
	if (pool_size < 1 || k < 0) Rcpp::stop("edi_sample_with_replacement_cpp: invalid sizes.");
	edi_rng::RRng rng(static_cast<std::uint32_t>(seed));
	Rcpp::IntegerVector out(k);
	for (int i = 0; i < k; ++i) {
		out[i] = static_cast<int>(edi_rng::bounded_rand(rng, static_cast<std::uint32_t>(pool_size))) + 1;
	}
	return out;
}
