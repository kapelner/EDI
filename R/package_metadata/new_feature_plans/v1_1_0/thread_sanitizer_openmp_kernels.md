# ThreadSanitizer for the OpenMP Kernels

> **Release:** v1.1.0-TODO-274 (`../../future_release_plans/release_v1_1_0.md`). Added 2026-11-29 (agent, owner
> request), from a review of where EDI's compiled code could be made more stable (the alternative considered,
> porting threaded kernels to Rust, was not pursued: these checks get most of its data-race safety without a second
> toolchain).
>
> **Depends on:** `../v1_0_7/native_cpp_test_suite.md` TODO-2 (CMake scaffold and shared core source list) and
> TODO-6 (the `cpp_tests/` CI job). Nothing here can start before the scaffold exists.
>
> **Related:**
> - `cpp_thread_and_memory_safety_lint.md` (v1.1.0-TODO-275): the static half. The lint finds R API calls and
>   escaping exceptions in parallel regions by reading the code; this plan finds data races by running it.
> - `native_cpp_tests_v1_1_0.md` target 1 (v1.1.0-TODO-193): moves the design-draw loops into `EDI_CORE_ONLY`;
>   each loop it moves becomes coverable here (Phase 2).
> - `cross_platform_reproducibility.md` (v1.1.0-TODO-48) and `scripts/check_thread_determinism.py`: determinism
>   across thread counts. A race is one way to lose determinism; this plan catches races that happen not to change
>   the output on the test data.
> - `.github/workflows/audit-thread-rng.yml`: the monthly Claude review of thread and RNG code. It reads code and
>   proves findings with a `set_num_cores()` test; it cannot see a race that leaves the result unchanged.

## Why

`R/EDI/src` has 55 `#pragma omp parallel` / `omp for` regions in 23 `.cpp` files. The checks that run today do
not look for data races:

- ASan/UBSan (sanitizer CI jobs, `scripts/sanitizer_valgrind_check.sh`, the planned `cpp_tests/` ASan build) find
  memory errors and undefined behaviour, not races.
- `check_thread_determinism.py` (pre-push) bans per-thread RNG streams and thread-ordered floating-point sums by
  text pattern. It does not see two threads writing the same buffer.
- valgrind's default tool serialises threads.

A race in a randomization or bootstrap kernel can be silent (a wrong p-value on some machines), flaky (a failure
seen only under load) or a crash. ThreadSanitizer (TSan) reports races when they happen, even when the output
looks right.

## Toolchain

- **Clang with LLVM's `libomp` and the Archer OMPT tool**, not GCC/`libgomp`. `libgomp` is not built with TSan, so
  TSan cannot see its barriers and reports false races on every `omp for`. Archer (`libarcher.so`, shipped with
  LLVM's OpenMP runtime; present locally at `/usr/lib/llvm-21/lib/libarcher.so`) tells TSan about OpenMP's
  synchronisation.
- Flags: `-fsanitize=thread -fopenmp -g -O1 -fno-omit-frame-pointer`, linked against `libomp`. Runtime:
  `OMP_TOOL_LIBRARIES=libarcher.so`,
  `TSAN_OPTIONS="halt_on_error=1 second_deadlock_stack=1 suppressions=cpp_tests/tsan.supp"`,
  `ARCHER_OPTIONS="verbose=1"` on the first runs to confirm Archer loaded.
- `EIGEN_DONT_PARALLELIZE` defined, so the only threads are the kernel's own OpenMP team. If a target links a BLAS,
  use a single-threaded reference BLAS.
- TSan cannot share a build with ASan. Use its own build directory, `$TMPDIR/cpp_tests_build_tsan`, under the same
  `CLAUDE.md` whitelist rules as the other `cpp_tests/` builds: named targets only, never `all`; `-j2` or less;
  nothing written to `R/EDI/src`; no `EDI.so`, `configure`, R package or wheel build.
- `cpp_tests/tsan.supp` starts empty. A suppression is allowed only for a race inside a third-party header (Eigen,
  the C++ runtime) that is understood and harmless, each with a comment giving the reason, the TODO and the date.
  Never suppress a report located in EDI's code.

## Rejected: TSan over the R package

Running the R tests under TSan would cover every threaded file at once, but it needs an R built with TSan (R-hub
has no such container), it is a full `EDI` build with TSan flags (forbidden locally without the owner asking, and
roughly 10x slower in CI), and R's interpreter and its packages produce their own reports. The R-free `cpp_tests/`
binary avoids all three.

## Phase 1: the threaded kernels already in the core

Seven files with OpenMP regions already compile under `EDI_CORE_ONLY` (they are in `python/CMakeLists.txt`'s
`EDI_KERNEL_SOURCES`). Each gets a TSan target that calls its parallel entry point:

| File | Regions (line at 2026-11-29) | Shape |
|---|---|---|
| `fast_wilcox_hl.cpp` | 402, 469, 522, 612 | `parallel for schedule(dynamic)` over draws |
| `fast_coxph_regression.cpp` | 1167 | `parallel for schedule(dynamic)`, one Cox fit per draw |
| `fast_survival_stats.cpp` | 612 / 620 | `parallel` + `omp for`, per-thread reusable buffers |
| `fast_logrank.cpp` | 97 / 102 | `parallel` + `omp for schedule(static)` |
| `fast_robust_regression.cpp` | 546 / 551 | `parallel` + `omp for schedule(dynamic)` |
| `fast_stereotype_logit.cpp` | 1268 | `parallel for schedule(static)`, one fit per draw |
| `fast_adjacent_category_logit.cpp` | 577 | `parallel for schedule(static)`, one fit per draw |

Each target:

- Runs the entry point at 2 and 4 threads with enough draws (B ≥ 8 × threads) that every thread runs several
  iterations, and with `schedule(dynamic)` regions also at chunk size 1 if the entry point allows it, so threads
  interleave as much as possible.
- Includes at least one input that sends some draws down the failure path (a non-converged fit, a degenerate
  draw), because error-flag and status writes are the likeliest shared state.
- Also checks that the 2- and 4-thread outputs equal the 1-thread output bit for bit (the same-binary rule of
  `native_cpp_test_suite.md`). This is a cheap determinism check, not a replacement for `check_thread_determinism.py`.
- Is time-boxed: TSan runs 5-15x slower; keep each target under 60 s on the CI runner.

A race found here is fixed in the kernel in the same change that adds the target, or, if the fix is not obvious,
filed as its own TODO and the target marked as an expected failure that cites it. Never suppressed.

## Phase 2: kernels that move into the core

The other 16 threaded files are R-only today: `randomization_loop.cpp`, `rerandomization_helpers.cpp`,
`design_fixed_greedy.cpp`, `optimal_design_search.cpp`, `binary_match_search.cpp`,
`design_optimal_annealing_search.cpp`, `fast_bai_parallel.cpp`, `fast_jonckheere_terpstra.cpp`,
`fast_kk_wilcox_parallel.cpp`, `kk_compound_distr_parallel.cpp`, `ridit_distr_parallel.cpp`,
`ols_distr_parallel.cpp`, `rand_bootstrap_ols_parallel.cpp`, `rand_bootstrap_mean_diff_parallel.cpp`,
`simple_mean_diff_parallel.cpp` and `omp_control.cpp` (the last only sets thread counts).

- When `native_cpp_tests_v1_1_0.md` target 1 moves the greedy, D-optimal, pair-switching and rerandomization draw
  loops into `EDI_CORE_ONLY`, add a TSan target for each in the same change.
- Moving the remaining randomization and bootstrap kernels into the core only to test them under TSan is not in
  this plan. If Phase 1 finds races, propose that refactor as a v1.2.0 TODO with the Phase 1 findings as evidence;
  if Phase 1 is clean, leave it.

## CI

- A `tsan` leg in the `cpp_tests/` workflow from v1.0.7 TODO-6, next to the ASan/UBSan leg, using
  `ubuntu-latest`'s clang and `libomp-dev`.
- Runs on pushes and PRs that change any file in the Phase 1 table (and Phase 2 files as they are added), any
  header they include, `cpp_tests/`, or the workflow itself; plus weekly with the other long legs.
- Not a required check until 4 green weeks in a row, the same rule as the rest of the `cpp_tests/` job.

## TODOs

- [ ] TODO-1: TSan build configuration in `cpp_tests/CMakeLists.txt` (a `EDI_CPP_TESTS_TSAN` option: clang,
  `libomp`, Archer, `EIGEN_DONT_PARALLELIZE`), an empty `cpp_tests/tsan.supp`, and a smoke target with a
  deliberate race that must be reported (so a silent Archer load failure cannot pass as "clean").
- [ ] TODO-2: Phase 1 targets for the seven files in the table, one per file.
- [ ] TODO-3: Fix, or file and mark expected-fail, every race Phase 1 finds.
- [ ] TODO-4: CI `tsan` leg; promote it with the rest of the job after 4 green weeks.
- [ ] TODO-5: Phase 2 targets, each in the same change that moves a kernel into the core.

## Done when

TODO-1 to TODO-4 are ticked, the `tsan` leg is green at the release SHA with no suppression located in EDI's code,
and every race found has been fixed or has its own open TODO. TODO-5 stays open for as long as threaded kernels keep
moving into the core.
