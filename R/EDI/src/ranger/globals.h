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

#ifndef EDI_RANGER_GLOBALS_H_
#define EDI_RANGER_GLOBALS_H_

namespace ranger {

typedef unsigned int uint;

// Tree types (ranger's codes; EDI keeps classification and regression only)
enum TreeType {
  TREE_CLASSIFICATION = 1,
  TREE_REGRESSION = 3
};

// Default values
const uint DEFAULT_MIN_NODE_SIZE_CLASSIFICATION = 1;
const uint DEFAULT_MIN_NODE_SIZE_REGRESSION = 5;
const uint DEFAULT_MIN_BUCKET = 1;

// Threshold for q value split method switch
const double Q_THRESHOLD = 0.02;

} // namespace ranger

#endif /* EDI_RANGER_GLOBALS_H_ */
