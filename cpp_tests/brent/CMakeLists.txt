# Brent 1-D root finder and minimizer (edi_brent_root / edi_brent_minimize) against R's uniroot() / optimize().
# Header-only (_helper_functions_core.h): compiles no R/EDI/src .cpp file.
edi_add_test(test_brent SOURCES test_brent_1d.cpp)
