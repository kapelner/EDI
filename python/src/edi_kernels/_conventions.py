"""The Python API transition, applied outside the native bindings."""

import operator

import numpy as np


INPUT_INDICES = frozenset(("fixed_idx", "j", "j_treat"))
OUTPUT_INDICES = frozenset(("information_param_idx",))
RESULT_NAMES = {
    "b": "coefficients",
    "vcov": "covariance",
    "fisher_information": "information",
    "XtWX": "information",
}


def to_native_index(name, value):
    """Translate an explicit zero-based index to a native one-based index."""
    if value is None:
        return value
    limit = np.iinfo(np.int32).max
    if name == "fixed_idx":
        indices = np.asarray(value)
        if indices.size and (
            indices.dtype.kind not in "iu" or np.any(indices < 0) or np.any(indices >= limit)
        ):
            raise ValueError(f"{name} must contain nonnegative integer indices below {limit}")
        return indices.astype(np.int32) + 1
    if isinstance(value, (bool, np.bool_)):
        raise ValueError(f"{name} must be a zero-based integer index")
    try:
        index = operator.index(value)
    except TypeError:
        raise ValueError(f"{name} must be a zero-based integer index") from None
    if not 0 <= index < limit:
        raise ValueError(f"{name} must be a nonnegative integer index below {limit}")
    return index + 1


def canonical_result(kernel, result):
    """Return the canonical fields while preserving model-specific outputs."""
    if not isinstance(result, dict):
        return result
    out = {}
    for old, value in result.items():
        name = RESULT_NAMES.get(old, old)
        if old == "XtWX" and kernel == "fast_ols":
            name = "design_crossproduct"
        # Keep distinct matrices or vectors if a kernel already returns the
        # canonical field or if two different legacy fields would collide.
        if name in out or (name != old and name in result):
            name = old
        if old in OUTPUT_INDICES and value is not None:
            value = np.asarray(value) - 1
        out[name] = value
    return out
