# Target C (native_cpp_test_suite.md TODO-5): libFuzzer harnesses, added only with -DEDI_FUZZ=ON (clang).
# Layout fixed by .github/workflows/nightly.yml (fuzz-discover, fuzz): one harness per fuzz/<name>.cpp, built as
# target fuzz_<name>; committed seeds and past crashes in fuzz/corpus/<name>/. Every fuzz/*.cpp needs a target here.
#
# edi_add_fuzzer(<name> EDI_SOURCES <R/EDI/src file names>): only the files that harness needs.
function(edi_add_fuzzer name)
    cmake_parse_arguments(ARG "NEEDS_BLAS" "" "EDI_SOURCES" ${ARGN})
    set(edi_files "")
    foreach(f IN LISTS ARG_EDI_SOURCES)
        list(APPEND edi_files ${EDI_SRC_DIR}/${f})
    endforeach()
    add_executable(fuzz_${name} ${CMAKE_CURRENT_SOURCE_DIR}/${name}.cpp ${edi_files})
    target_include_directories(fuzz_${name} PRIVATE ${CMAKE_CURRENT_SOURCE_DIR})
    target_link_libraries(fuzz_${name} PRIVATE edi_core_settings)
    target_compile_options(fuzz_${name} PRIVATE -fsanitize=fuzzer,address,undefined -fno-omit-frame-pointer
                                                -fno-sanitize-recover=undefined)
    target_link_options(fuzz_${name} PRIVATE -fsanitize=fuzzer,address,undefined)
    if(ARG_NEEDS_BLAS)
        target_link_libraries(fuzz_${name} PRIVATE ${BLAS_LIBRARIES})
    endif()
endfunction()

edi_add_fuzzer(coxph EDI_SOURCES fast_coxph_regression.cpp)
edi_add_fuzzer(logistic_regression EDI_SOURCES fast_logistic_regression.cpp)
edi_add_fuzzer(poisson_regression EDI_SOURCES fast_poisson_regression.cpp)
edi_add_fuzzer(probit_regression EDI_SOURCES fast_probit_regression.cpp)
