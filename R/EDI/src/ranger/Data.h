/*-------------------------------------------------------------------------------
This file is part of ranger.

Copyright (c) [2014-2018] [Marvin N. Wright]

This software may be modified and distributed under the terms of the MIT license.

Please note that the C++ core of ranger is distributed under MIT license and the
R package "ranger" under GPL3 license.
#-------------------------------------------------------------------------------*/
/* EDI: derived from the C++ core of ranger 0.18.0 (CRAN source tarball,
   https://cran.r-project.org/package=ranger; authors Marvin N. Wright, Stefan
   Wager, Philipp Probst). The ranger R package is GPL-3; its C++ core carries
   the MIT notice above, which is kept unchanged. EDI pruned this file to the
   regression / classification paths random-forest imputation uses and
   renamed .cpp bodies to .inl; the kept splitting, bootstrap, prediction and
   OOB-error code is upstream's statement for statement. See
   src/ranger/ranger_impl.h for what was removed. */

#ifndef EDI_RANGER_DATA_H_
#define EDI_RANGER_DATA_H_

#include <vector>
#include <cstddef>

#include "globals.h"

namespace ranger {

// EDI: upstream's abstract Data class with its in-memory double storage
// (DataDouble / DataRcpp) folded in. Column-major x (num_rows x num_cols) and
// a single response column y. No GenABEL/SNP data, no missing values (EDI
// never passes NaN features), no permuted columns (no corrected importance),
// no file loading, every variable ordered (respect.unordered.factors =
// "ignore").
class Data {
public:
  Data(std::vector<double> x, std::vector<double> y, size_t num_rows, size_t num_cols);

  Data(const Data&) = delete;
  Data& operator=(const Data&) = delete;

  double get_x(size_t row, size_t col) const {
    return x[col * num_rows + row];
  }

  double get_y(size_t row, size_t col) const {
    return y[col * num_rows + row];
  }

  void getAllValues(std::vector<double>& all_values, std::vector<size_t>& sampleIDs, size_t varID, size_t start,
      size_t end) const;

  size_t getIndex(size_t row, size_t col) const {
    return index_data[col * num_rows + row];
  }

  double getUniqueDataValue(size_t varID, size_t index) const {
    return unique_data_values[varID][index];
  }

  size_t getNumUniqueDataValues(size_t varID) const {
    return unique_data_values[varID].size();
  }

  void sort();

  size_t getNumCols() const {
    return num_cols;
  }

  size_t getNumRows() const {
    return num_rows;
  }

  size_t getMaxNumUniqueValues() const {
    return max_num_unique_values;
  }

protected:
  std::vector<double> x;
  std::vector<double> y;
  size_t num_rows;
  size_t num_cols;

  std::vector<size_t> index_data;
  std::vector<std::vector<double>> unique_data_values;
  size_t max_num_unique_values;
};

} // namespace ranger

#endif /* EDI_RANGER_DATA_H_ */
