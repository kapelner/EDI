# Target B (native_cpp_test_suite.md TODO-4): Cox partial likelihood, backward sum and descent guard.
# The test #includes R/EDI/src/fast_coxph_regression.cpp (its internals are in an anonymous namespace), so that is
# the one R/EDI/src file this target compiles; EDI_SOURCES stays empty to avoid compiling it twice.
edi_add_test(test_cox SOURCES test_cox_partial_likelihood.cpp)
