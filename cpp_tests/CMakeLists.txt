# Native C++ test suite for EDI's R-free core (v1.0.7-TODO-12; plan
# R/package_metadata/new_feature_plans/v1_0_7/native_cpp_test_suite.md). Moves to core/tests/ at v4.0.0.
#
# Builds R/EDI/src sources with EDI_CORE_ONLY defined (no R, no Rcpp) plus Catch2 v3 test binaries, run
# through CTest. See README.md for how to build and run it, and for the compile rule agents follow.
#
# Every test target lists ONLY the R/EDI/src files it needs (edi_add_test's EDI_SOURCES). Never point a
# target at the whole ${EDI_KERNEL_SOURCES} list to make it link; the CLAUDE.md whitelist for agent
# builds depends on per-target subsets. The full list is built only by the opt-in edi_core_full target
# (-DEDI_FULL_CORE=ON), for CI.

cmake_minimum_required(VERSION 3.18)
project(edi_cpp_tests LANGUAGES CXX)

set(CMAKE_CXX_STANDARD 20)
set(CMAKE_CXX_STANDARD_REQUIRED ON)
set(CMAKE_CXX_EXTENSIONS OFF)
if(NOT CMAKE_BUILD_TYPE AND NOT CMAKE_CONFIGURATION_TYPES)
    set(CMAKE_BUILD_TYPE RelWithDebInfo CACHE STRING "Build type" FORCE)
endif()

option(EDI_FULL_CORE "Also build every EDI_CORE_ONLY kernel the Python wheel builds (CI only; compiles ~40 files)" OFF)
option(EDI_FUZZ "Add the libFuzzer harnesses in fuzz/ (clang only; -fsanitize=fuzzer,address,undefined)" OFF)
set(EDI_SANITIZE "" CACHE STRING
    "Sanitizers for every target: empty, \"address,undefined\", or \"thread\" (TSan; see v1.1.0-TODO-274)")

set(EDI_SRC_DIR ${CMAKE_CURRENT_SOURCE_DIR}/../R/EDI/src)
if(NOT EXISTS ${EDI_SRC_DIR}/_helper_functions_core.h)
    message(FATAL_ERROR "EDI_SRC_DIR (${EDI_SRC_DIR}) is not R/EDI/src; build cpp_tests/ from a full checkout.")
endif()
# EDI_KERNEL_SOURCES: the list the Python wheel builds, shared so the two cannot drift.
include(${CMAKE_CURRENT_SOURCE_DIR}/../python/cmake/edi_core_sources.cmake)

# --- Dependencies --------------------------------------------------------------------------------
# Same pins as python/CMakeLists.txt. A system or vendored copy is preferred; the download fallback is
# for CI runners. Offline: pass -DEigen3_DIR=... and -DEDI_LBFGSPP_INCLUDE_DIR=<dir holding LBFGS.h>
# (RcppNumerical's include/optimization directory works).
include(FetchContent)
find_package(Eigen3 3.3 QUIET NO_MODULE)
if(Eigen3_FOUND)
    set(EDI_EIGEN_TARGET Eigen3::Eigen)
else()
    message(STATUS "Eigen3 not found; fetching the pinned 3.4.0 release.")
    FetchContent_Declare(eigen
        URL https://gitlab.com/libeigen/eigen/-/archive/3.4.0/eigen-3.4.0.tar.gz
        URL_HASH SHA256=8586084f71f9bde545ee7fa6d00288b264a2b7ac3607b974e54d13e7162c1c72)
    set(EIGEN_BUILD_DOC OFF CACHE BOOL "" FORCE)
    set(BUILD_TESTING OFF CACHE BOOL "" FORCE)
    set(EIGEN_BUILD_TESTING OFF CACHE BOOL "" FORCE)
    FetchContent_MakeAvailable(eigen)
    set(EDI_EIGEN_TARGET eigen)
endif()

find_path(EDI_LBFGSPP_INCLUDE_DIR NAMES LBFGS.h PATH_SUFFIXES LBFGSpp DOC "Directory containing LBFGS.h")
if(NOT EDI_LBFGSPP_INCLUDE_DIR)
    message(STATUS "LBFGSpp not found; fetching the pinned v0.4.0 release.")
    FetchContent_Populate(lbfgspp
        URL https://github.com/yixuan/LBFGSpp/archive/refs/tags/v0.4.0.tar.gz
        URL_HASH SHA256=39c4aaebd8b94ccdc98191d51913a31cddd618cc0869d99f07a4b6da83ca6254)
    set(EDI_LBFGSPP_INCLUDE_DIR ${lbfgspp_SOURCE_DIR}/include CACHE PATH "" FORCE)
endif()
# R/EDI/src includes <optimization/LBFGS.h> (RcppNumerical's layout); shim it, as the Python build does.
set(EDI_LBFGSPP_SHIM_DIR ${CMAKE_BINARY_DIR}/lbfgspp_shim)
file(MAKE_DIRECTORY ${EDI_LBFGSPP_SHIM_DIR})
if(NOT EXISTS ${EDI_LBFGSPP_SHIM_DIR}/optimization)
    file(CREATE_LINK ${EDI_LBFGSPP_INCLUDE_DIR} ${EDI_LBFGSPP_SHIM_DIR}/optimization SYMBOLIC)
endif()

find_package(OpenMP)
# Only kernels that call symmetric_crossprod() need BLAS (cblas_dsyrk); header-only tests do not.
find_package(BLAS QUIET)

# --- Sanitizers ----------------------------------------------------------------------------------
if(EDI_SANITIZE)
    add_compile_options(-fsanitize=${EDI_SANITIZE} -fno-omit-frame-pointer -fno-sanitize-recover=all)
    add_link_options(-fsanitize=${EDI_SANITIZE})
    if(EDI_SANITIZE STREQUAL "thread")
        # Eigen's own threading would add regions TSan cannot see through; EDI's OpenMP is what is tested.
        add_compile_definitions(EIGEN_DONT_PARALLELIZE)
    endif()
endif()

# --- Shared settings for every target ------------------------------------------------------------
add_library(edi_core_settings INTERFACE)
target_compile_definitions(edi_core_settings INTERFACE EDI_CORE_ONLY NDEBUG EIGEN_NO_DEBUG)
target_include_directories(edi_core_settings INTERFACE ${EDI_SRC_DIR} ${EDI_LBFGSPP_SHIM_DIR})
target_link_libraries(edi_core_settings INTERFACE ${EDI_EIGEN_TARGET})
if(OpenMP_CXX_FOUND)
    target_link_libraries(edi_core_settings INTERFACE OpenMP::OpenMP_CXX)
endif()
if(NOT MSVC)
    target_compile_options(edi_core_settings INTERFACE -Wno-ignored-attributes)
else()
    target_compile_definitions(edi_core_settings INTERFACE _USE_MATH_DEFINES)
endif()

# Catch2 v3.7.1, vendored amalgamated pair (no download; see third_party/catch2/README.md). Compiled once
# and shared by every test binary; it provides main().
add_library(catch2_main STATIC ${CMAKE_CURRENT_SOURCE_DIR}/third_party/catch2/catch_amalgamated.cpp)
target_include_directories(catch2_main PUBLIC ${CMAKE_CURRENT_SOURCE_DIR}/third_party/catch2)
list(APPEND CMAKE_MODULE_PATH ${CMAKE_CURRENT_SOURCE_DIR}/third_party/catch2)
include(CTest)
include(Catch)

# edi_add_test(<name> SOURCES <test .cpp files> [EDI_SOURCES <R/EDI/src file names>] [NEEDS_BLAS])
# EDI_SOURCES are file names relative to R/EDI/src: only the files this test needs.
function(edi_add_test name)
    cmake_parse_arguments(ARG "NEEDS_BLAS" "" "SOURCES;EDI_SOURCES" ${ARGN})
    set(edi_files "")
    foreach(f IN LISTS ARG_EDI_SOURCES)
        list(APPEND edi_files ${EDI_SRC_DIR}/${f})
    endforeach()
    add_executable(${name} ${ARG_SOURCES} ${edi_files})
    target_link_libraries(${name} PRIVATE edi_core_settings catch2_main)
    if(ARG_NEEDS_BLAS)
        if(NOT BLAS_FOUND)
            message(FATAL_ERROR "${name} needs BLAS (cblas_dsyrk) and none was found.")
        endif()
        target_link_libraries(${name} PRIVATE ${BLAS_LIBRARIES})
    endif()
    catch_discover_tests(${name} TEST_PREFIX "${name}:")
endfunction()

# --- Test targets ---------------------------------------------------------------------------------
add_subdirectory(smoke)        # TODO-2: proves the scaffold builds and runs (header-only)
add_subdirectory(optimizer)    # Target A (TODO-3): optimizer edge cases (header-only)
add_subdirectory(cox)          # Target B (TODO-4): Cox partial likelihood and descent guard
add_subdirectory(logistic)     # Logistic kernel on non-finite input (v1.0.7-TODO-214)
add_subdirectory(brent)        # Brent 1-D root finder / minimizer vs uniroot() / optimize() (header-only)
add_subdirectory(crossprod_copies) # Workspace crossprod copies vs their shared originals, bit for bit (v1.0.7-TODO-273; header-only)

if(EDI_FUZZ)
    if(NOT CMAKE_CXX_COMPILER_ID MATCHES "Clang")
        message(FATAL_ERROR "EDI_FUZZ=ON needs clang (libFuzzer).")
    endif()
    # Target C (TODO-5): fuzz/CMakeLists.txt defines one fuzz_<name> target per fuzz/<name>.cpp, the
    # layout .github/workflows/nightly.yml (fuzz-discover, fuzz) expects.
    if(EXISTS ${CMAKE_CURRENT_SOURCE_DIR}/fuzz/CMakeLists.txt)
        add_subdirectory(fuzz)
    else()
        message(STATUS "EDI_FUZZ=ON but fuzz/ has no harnesses yet.")
    endif()
endif()

# Every kernel the Python wheel builds, as one object library: catches an EDI_CORE_ONLY compile break
# anywhere in the shared list. CI only; agents never build it (CLAUDE.md).
if(EDI_FULL_CORE)
    add_library(edi_core_full OBJECT ${EDI_KERNEL_SOURCES})
    target_link_libraries(edi_core_full PRIVATE edi_core_settings)
endif()
