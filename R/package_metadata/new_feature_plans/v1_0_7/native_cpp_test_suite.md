# Native C++ Test Suite for the R-Free Core

> **Release:** v1.0.7 TODO-12 (`../../future_release_plans/release_v1_0_7.md`). Owner decision 2026-11-10,
> taken as an exception to that file's entry rule (new test infrastructure normally waits for v1.1.0). Phase 1
> adds tests and a CI job only. No package code, API or result changes.
>
> **Depends on:** none for Phase 1. Phase 2 needs a refactor of the design kernels, so it is **not** v1.0.7
> scope; it is recorded here so it is not lost.
>
> **Related:**
> - `../v4_0_0/migrate_EDI_into_shared_cpp_backend.md` → "Repository layout": this suite moves to `core/tests/`
>   when the R-free core moves to `core/`.
> - `../v1_1_0/cross_platform_reproducibility.md` (`release_v1_1_0.md` TODO-48).
> - `../../finished_features/v1_0_5/design_draws_depend_on_thread_count.md` (v1.0.5 TODO-95, closed).
> - `scripts/check_core_no_rcpp.py`: checks that the core includes no R headers. This suite checks that the core
>   builds, runs and behaves.

## Why

Every C++ kernel is tested today only through R (testthat) or Python (pytest, partly against R goldens). That
leaves gaps:

- **Templated internals are reached only through whole model fits.** `optimize_likelihood_newton` and the
  helpers in `_helper_functions_core.h` carry the v1.0.5 G1 fixes (patch 01's Newton-stall fix), but their edge
  cases are hard to set up from R: a stalled step, a non-descent direction, a maximum on the boundary,
  non-finite input. The same goes for the Cox Newton descent guard (patch 08).
- **Sanitizers and fuzzing are slow through R.** ASan, UBSan and libFuzzer run much faster on a native binary.
  Most memory bugs found so far (the probit lbfgs use-after-free, the unprotected temporaries in KK21) were in
  kernel code.
- **No one runs the R-free surface as it is.** `EDI_CORE_ONLY` code is compiled only inside the Python wheel.
  The v4.0.0 migration will build on it, so regressions there should be caught now.

What this suite is **not**: a C++ copy of the kernel-result tests. testthat and pytest already check fitted
values against goldens. Duplicating them adds maintenance and catches nothing new.

## Feasibility (checked 2026-11-10)

- The R-free core is the `EDI_CORE_ONLY` surface: 63 files in `R/EDI/src` carry the guard. `python/CMakeLists.txt`
  already builds about 40 kernels from it with `EDI_SRC_DIR` set to `../R/EDI/src`. Reuse that source list rather
  than keeping a second one (for example, factor it into a shared `.cmake` file both builds include).
- `_helper_functions_core.h` is in the core (8 `EDI_CORE_ONLY` guards; used by the Python build), so the
  optimizer targets are buildable natively.
- `fast_coxph_regression.cpp` has core-only parts (4 guards) and is in the Python build.
- **Not buildable natively yet:**
  - The design kernels (`design_fixed_greedy.cpp`, `design_optimal_annealing_search.cpp`,
    `rerandomization_helpers.cpp`, `optimal_design_search.cpp`) use Rcpp throughout and have no core-only path.
  - `RNG.h` has no core-only guard. It is extracted from R's GPL sources and is used only by the R build.
  - Both are Phase 2.

## Layout

```text
cpp_tests/                 root; moves to core/tests/ at v4.0.0
  CMakeLists.txt           builds the EDI_CORE_ONLY sources from R/EDI/src + the test binaries
  optimizer/               Phase 1 target A
  cox/                     Phase 1 target B
  fuzz/                    Phase 1 target C (libFuzzer harnesses)
  README.md                how to build and run; the compile rule below
```

**Framework: Catch2 v3** (owner decision, 2026-11-10), run through CTest (`catch_discover_tests`).

- Vendor the amalgamated `catch_amalgamated.hpp`/`.cpp` pair at a pinned release under `cpp_tests/third_party/`.
  Don't use CMake `FetchContent`: sandboxed agents have no network, and vendoring keeps CI reproducible.
- Compile the amalgamated `.cpp` once, as its own static library, shared by every test target.
- Float checks:
  - `WithinRel`/`WithinAbs` for D2-tolerance comparisons;
  - `WithinULP` or plain `==` for same-binary bit-for-bit comparisons.
- Edge-case tables use `GENERATE` and `SECTION`.
- Catch2 has no death tests. Where a test must crash (v4.0.0 ABI misuse), rely on the sanitizer build, or register
  a CTest test with `WILL_FAIL`.

Why Catch2 over GoogleTest:

- It has built-in matchers for both comparison kinds above. GoogleTest has only `EXPECT_NEAR` and a fixed 4-ULP
  `EXPECT_DOUBLE_EQ`.
- Edge-case tables take less boilerplate than GoogleTest's `TEST_P`.
- The vendored pair is small.
- GoogleTest's extras (death tests, GMock) aren't needed for testing pure functions.

## Phase 1 (v1.0.7)

### Target A: optimizer edge cases (`_helper_functions_core.h`)

Direct tests of `optimize_likelihood_newton` and its Newton-then-L-BFGS fallback on small analytic objectives with
known optima:

- a step that stalls before the gradient tolerance (patch 01's false non-convergence): it must report
  `converged = false`, not `true`;
- a non-descent Newton direction: it must fall back, not accept the step;
- an optimum on the parameter boundary;
- non-finite objective, gradient or Hessian on entry and mid-run: classed failure, no crash;
- the gradient-tolerance stop vs the max-iteration stop, each reporting the right reason.

### Target B: Cox Newton descent guard (`fast_coxph_regression.cpp`, core-only parts)

The patch-08 descent guard and the patch-08c backward-sum negative log-likelihood, tested on tiny risk sets where
the exact values can be worked out by hand:

- all ties;
- a single event;
- an empty risk set at the last time.

### Target C: sanitizers and fuzzing

- ASan and UBSan builds of every Phase 1 test, in CI.
- libFuzzer harnesses for two or three kernel entry points that take raw arrays (design matrix, response, weights).
  They feed random shapes, NaN/Inf and extreme values, and the kernel must either return a classed failure or a
  finite result, never crash or read out of bounds. Run locally and as a short CI job (time-boxed, for example
  60 s per harness); keep a corpus of past crashes as regression cases.
- **Nightly CI already waits for this target** (`.github/workflows/nightly.yml`, jobs `fuzz-discover` and `fuzz`;
  owner ruling 2026-11-14). It fuzzes each harness for 25 minutes on nights when `R/EDI/src/**` or `cpp_tests/**`
  changed, keeps the growing corpus in the Actions cache between nights, and uploads crashing inputs. Until
  `cpp_tests/fuzz/` exists it finds no harness and succeeds. Build TODO-5 to the layout it expects, or change the
  job with it:
  - `cpp_tests/CMakeLists.txt` has `option(EDI_FUZZ ...)`; with `-DEDI_FUZZ=ON` (clang) it adds the fuzz targets,
    compiled and linked with `-fsanitize=fuzzer,address,undefined`.
  - One harness per file, `cpp_tests/fuzz/<name>.cpp`, built as CMake target `fuzz_<name>`.
  - Seed inputs and past crashes in `cpp_tests/fuzz/corpus/<name>/` (committed); the job replays them first, as
    regression cases.

### CI

One new workflow job, separate from the R and Python jobs:

- CMake configure, build, ctest;
- a second build with `-fsanitize=address,undefined` running the same tests plus the time-boxed fuzz run;
- Linux first; add macOS if the Python wheel matrix already covers it cheaply.

It does not become a required check until it has been green for a few weeks.

### Compile rule (CLAUDE.md)

Building this suite compiles `R/EDI/src` files. `CLAUDE.md` whitelists it (owner, 2026-11-10) only for the subset of
files each test needs. Agents:

- build only the target being worked on, never `all`;
- use a build directory outside the checkout (`$TMPDIR`);
- never touch `EDI.so`, `configure`, the R package or the Python wheel;
- cap the build at `-j2`;
- time-box fuzz runs at 60 s.

So each CMake test target must list **only the `EDI_CORE_ONLY` sources it needs**, not the full shared core list.
TODO-2's shared source list is for the Python build and for CI's full run; per-target lists are subsets of it.

## Phase 2 (not v1.0.7; needs a refactor first)

Thread-count determinism of design draws: run the same seed at 1, 2 and 8 OpenMP threads in the same binary and
compare the allocations bit for bit (allowed under D3: same binary).

- This is a regression guard for the v1.0.5 TODO-95 fix (seeded per draw index, not per thread).
- It needs the parallel draw loops of the greedy, D-optimal, pair-switching and rerandomization kernels split into
  `EDI_CORE_ONLY` functions with no Rcpp.
- That split is a refactor, so it belongs in v1.1.0 (with `cross_platform_reproducibility.md`, TODO-48 there) or in
  the v4.0.0 migration, not here.
- `RNG.h` reference vectors belong to the same phase. Per owner decision D3 (`cross_platform_reproducibility.md`),
  require bit-for-bit only within the same binary. Across platforms, compare under D3's tolerances, because libm
  differs (glibc/Apple/UCRT) and Apple arm64 contracts floating-point operations.

## Done when (Phase 1)

- `cpp_tests/` builds with CMake from a clean checkout, reusing the Python build's core source list.
- Targets A and B pass.
- The sanitizer build runs them clean.
- Each fuzz harness runs its time box without a finding, or every finding is fixed or filed as a TODO.
- The CI workflow has a green run on `main`.
- Every test target builds from its own minimal source subset (the CLAUDE.md whitelist depends on it).

## TODOs

- [x] TODO-1: Owner decides (all decided 2026-11-10, owner):
  - ~~Catch2 or GoogleTest~~ decided: Catch2 v3, vendored (see "Layout");
  - ~~`cpp_tests/` as the location~~ decided: `cpp_tests/`;
  - ~~whether to whitelist agent builds of the suite in CLAUDE.md~~ decided 2026-11-10: whitelisted for the
    per-target file subset only (see "Compile rule").
- [x] TODO-2: Shared core source list for the Python build and `cpp_tests/`; CMake scaffold; one trivial test
  green. Done 2026-11-29 (agent):
  - The list moved to `python/cmake/edi_core_sources.cmake`, which `python/CMakeLists.txt` and
    `cpp_tests/CMakeLists.txt` both include. It sits under `python/` because the sdist packages only that tree.
    A configure-only run of the Python build still lists the same 40 kernels.
  - `cpp_tests/` has Catch2 v3.7.1 vendored (`third_party/catch2/`, hashes in its README), the
    `edi_add_test(<name> SOURCES … EDI_SOURCES …)` helper with per-target source lists, and these options:
    - `EDI_SANITIZE` (`address,undefined` or `thread`, the latter for v1.1.0-TODO-274);
    - `EDI_FUZZ` (adds `fuzz/` once that directory exists, in the layout `nightly.yml` expects);
    - `EDI_FULL_CORE` (the whole shared list as one object library, CI only).
  - `smoke/test_core_helpers.cpp` (target `test_smoke`, header-only, so it compiles no `R/EDI/src` file) passes
    3 of 3 under gcc, and under clang with `-DEDI_SANITIZE=address,undefined`. A clang configure with
    `-DEDI_FUZZ=ON` succeeds with no harnesses.
  - The LOC badge counts `cpp_tests/` as tests and skips `third_party/`. `.gitattributes` marks Catch2 as
    vendored.
- [x] TODO-3: Target A (optimizer edge cases). Done 2026-11-29 (agent): `cpp_tests/optimizer/` (target
  `test_optimizer`, header-only).
  - Six cases cover all five scenarios:
    - a stall away from the tolerance is not converged, while a badly scaled fit that ends at the optimum is;
    - a non-descent Newton step is refused, and the wrapper falls back to L-BFGS;
    - two boundary optima: complete separation, and a hard domain wall;
    - non-finite input: NaN and +Inf at the start, NaN gradient, NaN Hessian, NaN past a cliff mid-run, and a
      Hessian that turns NaN mid-run;
    - the gradient-tolerance stop vs the iteration-cap stop, for Newton and for L-BFGS.
  - It found two L-BFGS defects, filed as v1.0.7-TODO-207 and pinned as `[!shouldfail]` cases:
    - converged with an infinite objective;
    - a NaN start runs to the cap and reports it as a cap.
- [x] TODO-4: Target B (Cox descent guard and backward sum). Done 2026-11-29 (agent): `cpp_tests/cox/` (target
  `test_cox`). The test includes `fast_coxph_regression.cpp`, whose internals are in an anonymous namespace; that is
  the target's one `R/EDI/src` file.
  - Against hand-worked Breslow values and a long-double reference, it checks:
    - all ties, plus tied death and censoring at one time;
    - a single event, with rows out of time order;
    - an empty risk set at the last time: censored only, a lone death, and no events at all;
    - the backward sum when one subject dominates (eta = 160);
    - a monotone likelihood, where the returned `neg_ll` must belong to the returned beta.
  - The fits are checked with both optimizers. 162 assertions, all passing.
  - Patch 08's guard rejecting a step: covered 2026-12-02 (agent). No data set can trigger it, because the Cox NLL
    is convex and a true Newton direction always descends. The test instead passes a wrong `warm_start_fisher_info`
    (negative, or 1e-12), which replaces the Hessian on the first iteration: the fit stops at the start, not
    converged, not capped, with `neg_ll` belonging to the returned beta. With the guard deleted, the case fails.
- [x] TODO-5: Target C (ASan/UBSan build; 2-3 fuzz harnesses with a crash corpus). Done 2026-11-29 (agent):
  - Harnesses `cpp_tests/fuzz/coxph.cpp` and `logistic_regression.cpp`, with shared decoding in `fuzz_input.h` and
    32 minimized seeds each in `fuzz/corpus/<name>/`. Both run the time-boxed 60 s.
    - `logistic_regression`: clean (42k runs).
    - `coxph`: converged with NaN coefficients on non-finite covariates. Filed as v1.0.7-TODO-208; its crash input
      joins the corpus once that is fixed. With finite covariates only it was clean (315k runs).
  - Smoke, A and B pass under clang `-DEDI_SANITIZE=address,undefined`: 17 CTest cases, all passing.
- [x] TODO-6: Add the CI workflow and verify its first green run on `main`.
  - Status 2026-11-29 (agent): job written, `.github/workflows/cpp-tests.yml` (passes actionlint; both CMake
    configurations checked locally, configure only). Two jobs on pushes to main and PRs that touch `R/EDI/src/**`,
    `cpp_tests/**` or `python/cmake/**`:
    - `build` (gcc, `-DEDI_FULL_CORE=ON`, ctest);
    - `sanitize` (clang, ASan/UBSan, ctest, then 60 s per fuzz harness with the committed corpus replayed first).
  - First blocker cleared: v1.0.7-TODO-208, the crash the Cox harness found within a second, is fixed.
  - Decided 2026-12-06 (owner): the required check replays the committed fuzz inputs only; see
    [DECISION-v1.0.7-TODO-12](../../future_release_plans/COMPLETED_DECISIONS.md#DECISION-v1.0.7-TODO-12). Done:
    `sanitize` now replays each committed input once, and a new `fuzz-search` job (never required) runs the 60 s
    search. Promote `build` and `sanitize` only.
  - Verified 2026-12-15. The [first green run on `main`](https://github.com/kapelner/EDI/actions/runs/49417435442)
    tested `b0c41456`. The GCC full-core build and CTest, Clang ASan/UBSan tests and committed-corpus replay,
    and the separate 60-second fuzz searches all passed.
  - Required-check promotion follows a few weeks green. Drop the path filter or add an always-run gate first so
    skipped pull requests can satisfy the required checks.
- [x] TODO-7: File Phase 2 (design-draw thread determinism, `RNG.h` vectors) as a v1.1.0 TODO next to TODO-48. Done 2026-11-10: `release_v1_1_0.md` TODO-193, target 1 of `../v1_1_0/native_cpp_tests_v1_1_0.md`.
