# Native C++ tests for EDI's R-free core

CMake/CTest suite (Catch2 v3) for the `EDI_CORE_ONLY` code in `R/EDI/src`: the same sources the Python wheel
builds, compiled with no R and no Rcpp. Plan: `R/package_metadata/new_feature_plans/v1_0_7/native_cpp_test_suite.md`
(v1.0.7-TODO-12). The suite moves to `core/tests/` at v4.0.0.

It doesn't repeat the kernel-result tests that testthat and pytest already run against goldens. It tests what is
hard to reach through R: optimizer edge cases, tiny hand-checkable risk sets, sanitizer builds and fuzzing.

## Layout

| Path | What |
|---|---|
| `CMakeLists.txt` | Dependencies, options, `edi_add_test()` |
| `smoke/` | Scaffold check: header-only, compiles no `R/EDI/src` file |
| `optimizer/` | Target A, optimizer edge cases (TODO-3) |
| `cox/` | Target B, Cox partial likelihood, backward sum and descent guard (TODO-4) |
| `logistic/` | Logistic kernel on non-finite covariates and warm starts (v1.0.7-TODO-214) |
| `crossprod_copies/` | Bit-for-bit guards: the probit IRLS workspace crossprod copy (`R/EDI/src/irls_crossprod_workspace.h`) against its shared original, and the shared `weighted_crossprod_colmajor_into()` (used by the robust IRLS loop) against the pre-refactor `weighted_crossprod()` body (v1.0.7-TODO-273) |
| `fuzz/` | Target C, libFuzzer harnesses `coxph`, `logistic_regression`, `poisson_regression` and `probit_regression` (TODO-5); layout fixed by `.github/workflows/nightly.yml` |
| `third_party/catch2/` | Vendored Catch2 v3.7.1 (amalgamated pair and CTest discovery modules) |

The kernel source list is shared with the Python build: `python/cmake/edi_core_sources.cmake`.

CI: `.github/workflows/cpp-tests.yml` runs on PRs and pushes to main that touch `R/EDI/src/`, `cpp_tests/` or
`python/cmake/`, in three jobs:

- `build`: gcc with the full core.
- `sanitize`: clang under ASan/UBSan, plus a replay of every committed input in `fuzz/corpus/`, each run once. It is
  deterministic, so it can be a required check.
- `fuzz-search`: 60 s of new search per harness. It is random, so it is never a required check.

The long nightly fuzz is in `.github/workflows/nightly.yml`.

## Build and run

```sh
cmake -S cpp_tests -B "$TMPDIR/cpp_tests_build"
cmake --build "$TMPDIR/cpp_tests_build" --target test_smoke -j2
ctest --test-dir "$TMPDIR/cpp_tests_build" --output-on-failure
```

- **Dependencies:** Eigen 3 and LBFGSpp, both found on the system or downloaded at the same pins as the Python
  build. To build offline, pass `-DEigen3_DIR=…` and `-DEDI_LBFGSPP_INCLUDE_DIR=<dir with LBFGS.h>`. RcppNumerical's
  `include/optimization` directory works for the second.
- **OpenMP** is used when found.
- **BLAS** is needed only by a test that declares `NEEDS_BLAS`.

| Option | Effect |
|---|---|
| `-DEDI_SANITIZE=address,undefined` | ASan and UBSan on every target (use clang or gcc) |
| `-DEDI_SANITIZE=thread` | TSan, also sets `EIGEN_DONT_PARALLELIZE`. For v1.1.0-TODO-274, use clang with LLVM `libomp`; GCC's `libgomp` gives false positives |
| `-DEDI_FUZZ=ON` | Adds the `fuzz/` targets (clang only) |
| `-DEDI_FULL_CORE=ON` | Compiles every kernel in the shared list as one object library (CI only) |

## Adding a test

```cmake
edi_add_test(test_optimizer
    SOURCES test_newton_stall.cpp
    EDI_SOURCES fast_logistic_regression.cpp)   # only the R/EDI/src files this test needs
```

Tests are registered with CTest one per `TEST_CASE`, named `<target>:<test case>`. A known defect is pinned as a
`[!shouldfail]` test case that cites its TODO: it passes while the defect is there and fails once it is fixed, so
the fix must drop the tag.

## Fuzzing

```sh
cmake -S cpp_tests -B "$TMPDIR/cpp_tests_build_fuzz" -DCMAKE_CXX_COMPILER=clang++ -DEDI_FUZZ=ON
cmake --build "$TMPDIR/cpp_tests_build_fuzz" --target fuzz_coxph -j2
mkdir -p "$TMPDIR/corpus_coxph" "$TMPDIR/fuzz_crashes"
"$TMPDIR/cpp_tests_build_fuzz/fuzz/fuzz_coxph" -max_total_time=60 -artifact_prefix="$TMPDIR/fuzz_crashes/coxph-" \
  "$TMPDIR/corpus_coxph" cpp_tests/fuzz/corpus/coxph
```

- **Crash inputs:** `-artifact_prefix` sends crash, leak and timeout inputs to `$TMPDIR/fuzz_crashes/`; without it
  libFuzzer writes them to the current directory (the repo root ignores `/crash-*` etc. as a backstop).
- **Seeds:** the committed seeds are the last directory on the command line. libFuzzer reads them but writes new
  inputs only to the first directory.
- **Adding a harness:** add `fuzz/<name>.cpp`, give it an `edi_add_fuzzer(<name> EDI_SOURCES …)` line in
  `fuzz/CMakeLists.txt`, and commit a minimized seed set (`-merge=1`) in `fuzz/corpus/<name>/`.
- **Fixed crashes:** a crash input joins the corpus as a regression case once its bug is fixed.

## Compile rule (CLAUDE.md, owner 2026-11-10)

Building this suite compiles `R/EDI/src` files, so agents are whitelisted only within these limits:

- **One target at a time:** build only the target being worked on (`--target <name>`), never `all`, and never
  `-DEDI_FULL_CORE=ON`.
- **Minimal sources:** each target lists only the `R/EDI/src` files it needs. Don't widen a list to make it link.
- **Build outside the checkout:** use a build directory such as `$TMPDIR/cpp_tests_build`. Never write `.o` files
  into `R/EDI/src`.
- **Leave other builds alone:** never touch `EDI.so`, `configure`, the R package or the Python wheel.
- **Limits:** cap the build at `-j2`, and time-box fuzz runs at 60 s per harness.
