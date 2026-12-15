# Bit-for-bit guards (v1.0.7-TODO-273): the probit workspace crossprod copy (R/EDI/src/irls_crossprod_workspace.h)
# against its original in _helper_functions_core.h, and the shared weighted_crossprod_colmajor_into() against the
# pre-refactor weighted_crossprod() body. Header-only: compiles no R/EDI/src .cpp file.
edi_add_test(test_crossprod_copies SOURCES test_crossprod_copies_match_originals.cpp)
