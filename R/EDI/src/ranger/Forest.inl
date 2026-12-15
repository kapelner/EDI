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

#include <cmath>
#include <algorithm>
#include <stdexcept>
#include <string>
#include <thread>

#include "utility.h"
#include "Forest.h"

namespace ranger {

Forest::Forest() :
    num_trees(0), mtry(0), min_node_size(0), min_bucket(0), num_independent_variables(0), seed(0), num_samples(0),
        prediction_mode(false), sample_with_replacement(true), sample_fraction(1), max_depth(0), num_threads(1),
        data { }, overall_prediction_error(NAN) {
}

void Forest::init(std::unique_ptr<Data> input_data, uint mtry, uint num_trees, uint seed, uint num_threads,
    uint min_node_size, uint min_bucket, bool prediction_mode, bool sample_with_replacement, double sample_fraction,
    uint max_depth) {

  // Initialize data
  this->data = std::move(input_data);

  // Initialize random number generator and set seed.
  // EDI: upstream draws from std::random_device when seed == 0; EDI always
  // passes an explicit seed, so 0 is rejected instead.
  if (seed == 0) {
    throw std::runtime_error("seed must be nonzero.");
  }
  random_number_generator = edi_rng::RRng(static_cast<std::uint32_t>(seed));

  // Set number of threads (EDI: always explicit, at least 1)
  this->num_threads = num_threads < 1 ? 1 : num_threads;

  // Set member variables
  this->num_trees = num_trees;
  this->mtry = mtry;
  this->seed = seed;
  this->min_node_size = min_node_size;
  this->min_bucket = min_bucket;
  this->prediction_mode = prediction_mode;
  this->sample_with_replacement = sample_with_replacement;
  this->sample_fraction = sample_fraction;
  this->max_depth = max_depth;

  // Set number of samples and variables
  num_samples = data->getNumRows();
  num_independent_variables = data->getNumCols();

  initInternal();

  // Check if mtry is in valid range
  if (this->mtry > num_independent_variables) {
    throw std::runtime_error("mtry can not be larger than number of variables in data.");
  }

  // Check if any observations samples
  if ((size_t) num_samples * sample_fraction < 1) {
    throw std::runtime_error("sample_fraction too small, no observations sampled.");
  }
}

void Forest::run(bool compute_oob_error) {

  if (prediction_mode) {
    predict();
  } else {
    grow();

    if (compute_oob_error) {
      computePredictionError();
    }
  }
}

void Forest::grow() {

  // Create thread ranges
  equalSplit(thread_ranges, 0, num_trees - 1, num_threads);

  // Call special grow functions of subclasses. There trees must be created.
  growInternal();

  // Init trees, create a seed for each tree, based on main seed
  for (size_t i = 0; i < num_trees; ++i) {
    // EDI: per-tree streams from the tree index (edi_rng::seed_for_index), so a tree's draws do not
    // depend on which thread grows it or on the platform's <random>.
    uint tree_seed = edi_rng::seed_for_index(seed, i);
    trees[i]->init(data.get(), mtry, num_samples, tree_seed, min_node_size, min_bucket, sample_with_replacement,
        sample_fraction, max_depth);
  }

  // Grow trees in multiple threads
  runInThreads([this](uint i) { growTreesInThread(i); });
}

void Forest::predict() {

  // Predict trees in multiple threads
  runInThreads([this](uint i) { predictTreesInThread(i, data.get(), false); });

  // Aggregate predictions
  allocatePredictMemory();
  runInThreads([this](uint i) { predictInternalInThread(i); });
}

void Forest::computePredictionError() {

  // Predict trees in multiple threads
  runInThreads([this](uint i) { predictTreesInThread(i, data.get(), true); });

  // Call special function for subclasses
  computePredictionErrorInternal();
}

void Forest::growTreesInThread(uint thread_idx) {
  if (thread_ranges.size() > thread_idx + 1) {
    for (size_t i = thread_ranges[thread_idx]; i < thread_ranges[thread_idx + 1]; ++i) {
      trees[i]->grow();
    }
  }
}

void Forest::predictTreesInThread(uint thread_idx, const Data* prediction_data, bool oob_prediction) {
  if (thread_ranges.size() > thread_idx + 1) {
    for (size_t i = thread_ranges[thread_idx]; i < thread_ranges[thread_idx + 1]; ++i) {
      trees[i]->predict(prediction_data, oob_prediction);
    }
  }
}

void Forest::predictInternalInThread(uint thread_idx) {
  // Create thread ranges
  std::vector<uint> predict_ranges;
  equalSplit(predict_ranges, 0, num_samples - 1, num_threads);

  if (predict_ranges.size() > thread_idx + 1) {
    for (size_t i = predict_ranges[thread_idx]; i < predict_ranges[thread_idx + 1]; ++i) {
      predictInternal(i);
    }
  }
}

} // namespace ranger
