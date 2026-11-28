# C++ Thread- and Memory-Safety Lint

> **Release:** v1.1.0-TODO-275 (`../../future_release_plans/release_v1_1_0.md`). Added 2026-11-29 (agent, owner
> request), from the same review as `thread_sanitizer_openmp_kernels.md` (v1.1.0-TODO-274): what would make the
> compiled code more stable, short of porting it to Rust.
>
> **Depends on:** none for Phase 1. Phase 2 needs the owner decision below.
>
> **Related:**
> - `scripts/check_thread_determinism.py` (pre-push): the existing static gate on parallel regions (RNG streams,
>   thread-ordered sums). This plan adds a sibling with its own rules and reuses its region parser.
> - `scripts/check_core_no_rcpp.py`: keeps R headers out of the `EDI_CORE_ONLY` core.
> - `thread_sanitizer_openmp_kernels.md`: the dynamic half (data races, found by running the code).
> - The rchk leg of `R-CMD-check-cran-extra` in `.github/workflows/R-CMD-check.yaml`: already gates every push on
>   PROTECT errors in EDI's `src/` (the class of the KK21 `f(wrap(X), wrap(y))` crash), so PROTECT checks are not
>   repeated here.

## Why

Two things that crash an R session cannot be caught at compile time in C++. Today nothing checks them
automatically:

1. **R API use from a worker thread.** R's API (allocation, `Rcpp::stop`, R's RNG, `Rcpp::Function` callbacks,
   `Rcout`) is single-threaded. A call from inside an OpenMP region can corrupt R's heap or garbage collector, and
   the failure shows up far from the cause. `audit-thread-rng.yml` looks for this once a month by reading the code;
   nothing blocks it at push time.
2. **An exception escaping an OpenMP region.** A C++ exception thrown inside a parallel region that is not caught
   inside the same region calls `std::terminate`, which kills R without an error message. `Rcpp::stop` is an
   exception, so this overlaps (1), but plain `throw`, Eigen allocation failures (`std::bad_alloc`) and
   `std::vector::at` count too.

Raw ownership (`new`/`delete`/`malloc`/`free`) is the third rule: rare in `src/` now, and the lint keeps it that way.

## Measured state (2026-11-29, text scan with comments and strings removed)

- **Direct R API use and `throw`/`try`/`catch` inside the 55 OpenMP regions: none.** The only hit was a false
  positive: `rng.unif_rand()` at `design_optimal_annealing_search.cpp:212` is EDI's own `edi_rng::RRng` method, not
  R's `unif_rand()`. That region also calls the user's compiled `custom_fn`, but only with
  `if(parallel_ok)` false for the custom objective (line 159), so it runs on one thread.
- So the open risk is **transitive**: functions called from a region (a model fit, a helper in
  `_helper_functions_core.h`) that reach the R API or throw. The direct scan cannot see these. Phase 2 is about
  them.
- **Raw allocation: 3 `new` and 1 `delete` in all of `src/`, no `malloc`/`free`.** (An earlier rough count in the
  2026-11-29 conversation that put 15-16 hits in `kk21_weights.cpp` and `fast_log_binomial_regression.cpp` matched
  comments and identifiers; it was wrong.)
  - `result_key_store.cpp:45,52`: a global `std::unordered_set*` created and deleted by hand.
  - `fast_coxph_regression.cpp:797,814`: `new std::vector<CoxData>` filled with `emplace_back` *before*
    `Rcpp::XPtr` takes ownership, so it leaks if `emplace_back` or the Eigen copies inside it throw.

## Phase 1: direct rules, pre-push

New script `scripts/check_cpp_safety.py`, its tests in `scripts/test_check_cpp_safety.py`, its allowlist in
`scripts/check_cpp_safety_allowlist.csv` (same columns and rules as `check_thread_determinism_allowlist.csv`: a
substring match, a required reason, and a stale entry fails the check). It imports the region parser from
`check_thread_determinism.py` rather than copying it. Wired into `scripts/pre-push` as `precheck_cpp_safety`, next to
`precheck_thread_determinism` and on the same trigger (any change under `R/EDI/src`). A pure text scan, under a
second, so it keeps the hook lean.

Rules:

| Rule | What it flags | Allowlistable |
|---|---|---|
| `r-api-in-omp` | Inside an `omp parallel` / `for` / `task` / `taskloop` / `sections` region: `Rcpp::` names, `Rf_*`, `R_*`, `R::*`, unqualified R API (`wrap`, `as<`, `stop`, `warning`, `Rcout`, `Rcerr`, `checkUserInterrupt`), R vector and object types (`NumericVector`, `List`, `SEXP`, `RObject`, `Function`, `Environment`, …), `PROTECT`, and R's RNG (`unif_rand`, `norm_rand`, `exp_rand`, `GetRNGstate`, `PutRNGstate`) **called as free functions**; a member call such as `rng.unif_rand()` is not flagged. Also an `RcppParallel::Worker::operator()` body, if one is ever added (none today). | No |
| `throw-in-omp` | `throw`, or `.at(`, inside a region not enclosed by a `try { … } catch (...)` within the same region. | Yes, with a reason |
| `raw-alloc` | `new` (not placement `new`), `delete`, `malloc`, `calloc`, `realloc`, `free`, `R_Calloc`, `R_Free`, anywhere in `src/`. | Yes, with a reason (e.g. a deliberate C-API handoff) |

Code changes in the same change (behaviour unchanged):

- `result_key_store.cpp`: the global becomes `std::unique_ptr<std::unordered_set<uint64_t>>`; `clear` is `reset()`.
- `fast_coxph_regression.cpp:797,814`: build into `std::unique_ptr<std::vector<CoxData>>`, then hand
  `ptr.release()` to `Rcpp::XPtr` as its last step.

Each rule's tests in `test_check_cpp_safety.py` include the false positive above (`rng.unif_rand()` must pass), a
region with `if(...)` clauses and nested braces, and a region spanning a `#pragma omp for` inside `#pragma omp
parallel`.

## Phase 2: functions called from a region

Owner decision pending: [DECISION-v1.1.0-TODO-275](../../future_release_plans/PENDING_DECISIONS.md#DECISION-v1.1.0-TODO-275).
The options are in full there. In short:

- **(a) Clang call graph, in CI.** Parse every `src/` file with libclang (`clang++ -fsyntax-only` against the Rcpp,
  Eigen and R headers; no objects written, no `EDI.so`), build the call graph from each region's body, and flag any
  path to an R API function or to a `throw` not caught on the way. Accurate through overloads, templates and
  inlined helpers; blind only to function pointers and virtual calls. Parsing 113 files costs CPU minutes, so it
  runs in CI only (weekly and on `src/` changes); agents do not run it locally without asking, by the `CLAUDE.md`
  rule on anything that touches compiling `R/EDI`.
- **(b) Name resolution by text, pre-push.** Collect the names called in each region, find their definitions in
  `src/` by name, and recurse, flagging any reached body that breaks a Phase 1 rule. Cheap enough for pre-push.
  False positives where names are shared or overloaded (allowlisted with reasons); misses through templates,
  function pointers and virtual calls.
- **(c) A structural rule.** Every function called from a region must be defined in a file that compiles under
  `EDI_CORE_ONLY`, where `check_core_no_rcpp.py` already guarantees there are no R headers. Simple and strong, but
  all 16 R-only threaded files fail it today, so it first needs the refactor `native_cpp_tests_v1_1_0.md` target 1
  starts.

## TODOs

- [ ] TODO-1: `check_cpp_safety.py` with the three Phase 1 rules, its tests and an empty allowlist; wired into
  `scripts/pre-push`.
- [ ] TODO-2: The `result_key_store.cpp` and `fast_coxph_regression.cpp` ownership fixes, so `raw-alloc` starts with
  an empty allowlist.
- [ ] TODO-3: Owner decides Phase 2's method (DECISION-v1.1.0-TODO-275).
- [ ] TODO-4: Phase 2 as decided; fix or file (release-prefixed TODO) every violation it reports before the gate is
  turned on.

## Done when

The pre-push gate runs the three Phase 1 rules with an empty `raw-alloc` allowlist, and the Phase 2 check is running
as decided with every finding fixed or allowlisted with a reason.
