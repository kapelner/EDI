# Logistic kernel edge cases (v1.0.7-TODO-214): non-finite covariates and warm starts. Compiles only
# R/EDI/src/fast_logistic_regression.cpp.
edi_add_test(test_logistic SOURCES test_logistic_nonfinite_input.cpp EDI_SOURCES fast_logistic_regression.cpp)
