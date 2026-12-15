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

#ifndef EDI_RANGER_FOREST_H_
#define EDI_RANGER_FOREST_H_

#include <vector>
#include <memory>
#include "../RNG.h" // EDI: portable R-compatible Mersenne-Twister (edi_rng::RRng), not <random>
#include <thread>
#include <exception>

#include "globals.h"
#include "Tree.h"
#include "Data.h"

namespace ranger {

class Forest {
public:
  Forest();

  Forest(const Forest&) = delete;
  Forest& operator=(const Forest&) = delete;

  virtual ~Forest() = default;

  // EDI: upstream's initR()/init() reduced to the settings EDI uses
  // (no importance, split weights, always-split variables, case/class weights,
  // manual inbag, holdout, unordered factors, regularization, node stats,
  // alternative split rules or memory-saving splitting).
  void init(std::unique_ptr<Data> input_data, uint mtry, uint num_trees, uint seed, uint num_threads,
      uint min_node_size, uint min_bucket, bool prediction_mode, bool sample_with_replacement, double sample_fraction,
      uint max_depth);
  virtual void initInternal() = 0;

  // Grow (with OOB error) or predict
  void run(bool compute_oob_error);

  std::vector<std::vector<std::vector<size_t>>> getChildNodeIDs() {
    std::vector<std::vector<std::vector<size_t>>> result;
    for (auto& tree : trees) {
      result.push_back(tree->getChildNodeIDs());
    }
    return result;
  }
  std::vector<std::vector<size_t>> getSplitVarIDs() {
    std::vector<std::vector<size_t>> result;
    for (auto& tree : trees) {
      result.push_back(tree->getSplitVarIDs());
    }
    return result;
  }
  std::vector<std::vector<double>> getSplitValues() {
    std::vector<std::vector<double>> result;
    for (auto& tree : trees) {
      result.push_back(tree->getSplitValues());
    }
    return result;
  }
  double getOverallPredictionError() const {
    return overall_prediction_error;
  }
  const std::vector<double>& getPredictions() const {
    return predictions;
  }
  size_t getNumTrees() const {
    return num_trees;
  }
  uint getMtry() const {
    return mtry;
  }
  uint getMinNodeSize() const {
    return min_node_size;
  }
  size_t getNumIndependentVariables() const {
    return num_independent_variables;
  }

protected:
  void grow();
  virtual void growInternal() = 0;

  // Predict using existing tree from file and data as prediction data
  void predict();
  virtual void allocatePredictMemory() = 0;
  virtual void predictInternal(size_t sample_idx) = 0;

  void computePredictionError();
  virtual void computePredictionErrorInternal() = 0;

  // Multithreading methods for growing/prediction
  void growTreesInThread(uint thread_idx);
  void predictTreesInThread(uint thread_idx, const Data* prediction_data, bool oob_prediction);
  void predictInternalInThread(uint thread_idx);

  // EDI: run fn(thread_idx) on num_threads std::threads and rethrow the first
  // exception after joining (an exception escaping a std::thread would call
  // std::terminate and take the R session down).
  template<typename F>
  void runInThreads(F fn) {
    std::vector<std::exception_ptr> errors(num_threads);
    std::vector<std::thread> threads;
    threads.reserve(num_threads);
    for (uint i = 0; i < num_threads; ++i) {
      threads.emplace_back([&fn, &errors, i]() {
        try {
          fn(i);
        } catch (...) {
          errors[i] = std::current_exception();
        }
      });
    }
    for (auto &thread : threads) {
      thread.join();
    }
    for (auto& e : errors) {
      if (e) {
        std::rethrow_exception(e);
      }
    }
  }

  size_t num_trees;
  uint mtry;
  uint min_node_size;
  uint min_bucket;
  size_t num_independent_variables;
  uint seed;
  size_t num_samples;
  bool prediction_mode;
  bool sample_with_replacement;
  double sample_fraction;
  uint max_depth;

  // Multithreading
  uint num_threads;
  std::vector<uint> thread_ranges;

  std::vector<std::unique_ptr<Tree>> trees;
  std::unique_ptr<Data> data;

  std::vector<double> predictions;
  double overall_prediction_error;

  // Random number generator
  edi_rng::RRng random_number_generator{1u}; // EDI: reseeded in init()
};

} // namespace ranger

#endif /* EDI_RANGER_FOREST_H_ */
