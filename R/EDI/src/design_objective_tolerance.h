#ifndef EDI_DESIGN_OBJECTIVE_TOLERANCE_H
#define EDI_DESIGN_OBJECTIVE_TOLERANCE_H

#include <algorithm>
#include <cmath>

namespace edi_search {

// sqrt(DBL_EPSILON) for binary64, matching EDI_TIE_REL_TOL in helper_math.R.
inline constexpr double objective_relative_tolerance = 0x1p-26;

inline double objective_tie_margin(double value) {
	return std::isfinite(value) ? objective_relative_tolerance * std::max(1.0, std::abs(value)) : 0.0;
}

inline double objective_tie_upper(double value) {
	return value + objective_tie_margin(value);
}

} // namespace edi_search

#endif // EDI_DESIGN_OBJECTIVE_TOLERANCE_H
