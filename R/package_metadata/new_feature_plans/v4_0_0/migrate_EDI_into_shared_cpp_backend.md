# Migrate EDI into a Shared C++ Inference Backend

Date: 2026-08-27

Status: architecture, feasibility, and phased implementation report. Effort
estimates are planning ranges, not delivery commitments.

Release: **v4.0.0 (tentative, low priority)** — moved from v2.0.0 on
2026-09-19 by user decision; see
`../../future_release_plans/release_v4_0_0.md`.

> **Related plans:** `more_language_bindings.md` defines the language demand
> and packaging strategy. This report defines the deeper migration required
> to make statistical inference—not only model-fitting kernels—available from
> the shared backend. It depends on the completed standalone-core work in
> `../../finished_features/v1_0_0/sexp_removal_rcppeigen_conversion_spec.md` and the
> existing Python package described by
> `../../finished_features/v1_0_0/python_bindings_package_spec.md`. Global ordering is in
> `_master.md`.

## Executive recommendation

EDI should converge on one implementation of model fitting and statistical
inference:

```text
R/EDI/src C++ kernels and inference engine
                  |
                  v
        versioned libedi_core C ABI
          /       |       |       \
         R      Python   JVM     other bindings
```

The C ABI is a stable, language-neutral calling contract exported by a shared
native library. It is not the public ergonomic API of any one language. R,
Python, Java, C#, JavaScript, Julia, MATLAB, Stata, Rust, Go, and other clients
should each retain a thin layer for their own arrays, exceptions, objects,
documentation, and package conventions.

This is feasible, but exposing the current fitting functions is only the
beginning. Most of EDI's bootstrap, randomization, score, and likelihood-ratio
inference is orchestrated in R. It constructs model-specific closures, clones
objects, generates design-aware draws, manages seeds and workers, refits
models, caches results, and translates numerical failures. Those workflows
cannot be made portable by adding `extern "C"` to the current helper
functions.

The recommended boundary is incremental:

1. make all inference algebra and model evaluation R-free C++;
2. expose score and likelihood-ratio tests and confidence intervals through
   an opaque analysis handle;
3. expose a **draws-in, inference-out** batch API in which callers provide
   bootstrap indices, Bayesian weights, or randomized assignments;
4. move only broadly reusable draw generation and execution policy into C++;
5. add a native **design handle** (see "Native design protocol (Phase D)"
   below) so that assignment generation, sequential allocation, and
   design-aware resampling also come from the shared core rather than from
   host-supplied matrices; this runs alongside step 3 and is not deferred
   behind native draw generation;
6. treat arbitrary user statistics, R-package-backed solvers, and complete R6
   workflow parity as a later and separately justified scope.

This yields a useful cross-language inference library without first porting
the entire R object model. A practical first release is approximately **20–35
engineer-weeks** after the basic C ABI exists. Broad parity with the current R
inference system is approximately **50–90 engineer-weeks**, with substantial
uncertainty from model-family coverage and advanced resampling variants.

## Goals

- One mathematical implementation for R, Python, and future language
  bindings.
- Stable C ABI contracts for fitting, tests, intervals, and resampling.
- Preserve the existing public R and `edi_kernels` Python APIs during
  migration.
- Allow zero-copy input for compatible dense arrays.
- Preserve design-aware inference by making design inputs explicit rather
  than silently approximating them.
- Give every replicate a machine-readable outcome and retain aggregate
  failure diagnostics.
- Generate declarations, defaults, result schemas, and conformance fixtures
  from one manifest.
- Make the native library independently testable, versionable, and
  distributable.

## Non-goals for the first release

- Reimplementing all R6 design, response, and inference classes in every
  language. (Designs are handled once, natively, in the core through the
  design protocol below; each host language does not re-port them.)
- Calling R from `libedi_core`.
- Allowing foreign-language callbacks to execute inside OpenMP workers.
- Guaranteeing arbitrary user-defined statistics across the C ABI.
- Reproducing bit-identical random streams across all host languages.
- Browser JavaScript support; that is a separate WebAssembly project.
- Declaring a model to support bootstrap merely because its fit kernel exists.

## Why a C ABI

C++ does not provide one stable binary interface across compilers, standard
libraries, build modes, or exception runtimes. Exported C++ names, STL
containers, Eigen objects, templates, and exceptions are therefore poor
contracts for packages built by unrelated language toolchains.

A C ABI is a deliberately small interface using `extern "C"` symbols,
fixed-width primitive types, plain structs with versioned layouts, raw buffer
views, opaque handles, and integer status codes. The implementation can remain
modern C++; only the binary boundary is C-compatible.

The ABI must never expose:

- `std::vector`, `std::string`, templates, or Eigen types;
- C++ exceptions or compiler-specific enum layouts;
- R `SEXP`, Rcpp objects, or Python objects;
- the internal layout of `edi::ResultMap`; or
- ownership rules that depend on a host language's garbage collector.

The ABI should expose:

- a version and capability query;
- explicit array element type, dimensions, strides, and mutability;
- opaque model/analysis/result handles where caller-owned buffers are not
  sufficient;
- `edi_status` on every fallible operation;
- thread-local error detail retrievable immediately after failure;
- an EDI allocator/deallocator pair for EDI-owned memory; and
- explicit cancellation, seed, resource, and diagnostic policies.

## Why not expose all of EDI through language-to-R bridges?

### Short answer

We can, and for some deployments we should. An R bridge is the fastest route
to the complete current R feature set. It is a useful integration mode for
internal applications, research environments that already standardize on R,
rare workflows not yet migrated to C++, and validation of native results.

It is not a substitute for the C ABI when the intended product is an
idiomatic, independently installable package for another language. A bridge
makes R, the EDI R package, its compiled dependencies, its process/runtime
rules, and usually an object-conversion or service layer part of every
installation. The consumer is remotely controlling or embedding R; it is not
consuming a native EDI library.

The decision is therefore not “bridge or C ABI” for every use case:

| Intended use | Recommended integration |
|---|---|
| Prototype or internal analysis where R is already installed | Language-to-R bridge |
| Immediate access to the complete R6 workflow/design surface | R bridge, explicitly marketed as R-backed |
| Central statistical service used by several applications | Managed Rserve/service deployment can be appropriate |
| Native package installed through PyPI, Maven, NuGet, npm, Julia, or similar | C ABI plus idiomatic binding |
| Low-latency repeated fitting/resampling in a concurrent host | C ABI batch interface |
| Arbitrary R user extensions or custom R statistics | R-backed mode unless/until a plug-in contract exists |
| Parity testing during migration | Run both; R is the reference oracle |

### The examples do not all bridge in the required direction

The names are easy to conflate:

- `reticulate` embeds Python in an R session and is documented as an **R
  interface to Python**. It helps R code call Python; it does not by itself
  make an R package importable from Python. Python-to-R embedding is normally
  provided by a tool such as `rpy2`. See the
  [reticulate interface documentation](https://rstudio.github.io/reticulate/index.html)
  and [rpy2 documentation](https://rpy2.github.io/doc/latest/html/index.html).
- `rJava` is primarily the low-level interface for invoking a JVM from R. For
  Java-to-R, the related choices are JRI/REngine for in-process embedding or
  the REngine Rserve client for a separate R process. The Rserve project
  explicitly distinguishes JRI's linked, in-process model from Rserve's
  client/server model in its
  [official overview](https://www.rforge.net/Rserve/).
- `Rserve-Ruby-client`, `pyRserve`, Java REngine, JavaScript, PHP, C#, and
  other clients speak the Rserve protocol. They do provide language-to-R
  access, but require a running Rserve installation and are clients of an R
  service, not EDI-native bindings. Rserve's official page lists these clients
  and describes its TCP/IP or local-socket execution model.

These direction and deployment differences matter. There is no single bridge
package that can be wrapped once to yield equally maintained, idiomatic
packages in every target ecosystem.

### 1. Installation becomes a two-runtime deployment

A native EDI binding needs the language package and `libedi_core` plus its
declared native dependencies. An embedded-R binding additionally needs a
compatible R installation, the EDI R package, all of its R dependencies, the
bridge package/native extension, correctly configured library paths, and a
compatible shared R library. An Rserve client moves those dependencies to a
service host but adds server installation, process supervision,
authentication, TLS/network configuration, health checks, and capacity
management.

That may be entirely reasonable inside a controlled institution. It is a poor
default expectation for someone running `pip install`, adding a Maven/NuGet
dependency, deploying a Go/Rust executable, using a serverless platform, or
working in a locked-down enterprise environment. It also prevents the planned
Python benefit of wheels that do not require R or Python development headers.

### 2. It multiplies the compatibility matrix instead of narrowing it

Every bridge release must be tested across:

```text
host language/runtime version
    x bridge/client version
    x R version and platform build
    x EDI R package version
    x R dependency and compiled-library versions
    x BLAS/OpenMP/process configuration
```

Rserve reduces in-process linker conflicts, but the server and client protocol
versions still need coordinated testing. Embedding reduces network operations,
but creates a process containing two managed runtimes and their native
libraries. A C ABI does not eliminate platform testing; it makes one narrow,
versioned native contract the point that every binding tests.

### 3. Embedded R has different concurrency and lifecycle rules

R is a stateful runtime, not a reentrant numerical library that can be invoked
freely from arbitrary host threads. The `rpy2` low-level documentation warns
that unsynchronized multithreaded access to embedded R can crash and documents
a lock around critical R API access; initialization is process-global in
practice. See its
[multithreading discussion](https://rpy2.github.io/doc/v3.4.x/html/rinterface.html#multithreading).

That conflicts with the way Java/.NET/Node/Python servers commonly schedule
concurrent requests. A wrapper must serialize access, create separate worker
processes, or implement a pool of Rserve connections. Rserve states that
connections have separate workspaces and that concurrent threads must not
perform `eval` calls on the same connection without synchronization. These are
valid server semantics, but they are not the same as thread-safe independent
native analysis handles.

EDI's own bootstrap and randomization code also manages parallel workers.
Nesting host concurrency, Rserve processes, R parallelism, BLAS threads, and
OpenMP can cause oversubscription or process explosion. The shared backend can
instead own one documented inner-loop concurrency policy and expose batch
operations.

### 4. Data conversion and transport sit on the hottest path

An embedded bridge represents values in both the host and R memory/object
models. Conversion may copy matrices, rebuild data frames and factors, protect
R objects from garbage collection, and translate missing values, names,
classes, and index conventions. Some bridges can share selected array memory,
but complete R6 inference objects and resampling state are not portable array
views.

Rserve uses an efficient binary protocol, which is preferable to textual R
output, but large matrices and replicate-level results still cross a socket
and are serialized/deserialized. The official Rserve documentation describes
binary object transport and per-connection workspaces. Network/process
overhead may be negligible for a one-off long fit, but repeated CI inversion
and high-replicate resampling are precisely where a batch C ABI can keep data,
warm starts, and fit state inside one native analysis handle.

### 5. An R object interface is not a stable cross-language API

The easiest bridge wrapper sends R expressions and receives R lists or R6
objects. That exposes EDI's R function names, argument matching, formulas,
S3/R6 classes, warning text, global options, environments, and mutable object
state as an accidental foreign API. Each target language must still handwrite
conversions and decide how to present these constructs. A change that is
idiomatic and compatible within R may be a breaking change for a Java, C#,
Ruby, or JavaScript wrapper.

Using only typed wrapper functions on the R side improves this considerably,
but those wrappers then become a second language-neutral contract. EDI would
still need schemas, versions, result types, error categories, fixtures, and
client generation—the same contract work proposed for the C ABI—while
retaining the full R runtime requirement.

### 6. Error, cancellation, and resource behavior are harder to normalize

Foreign consumers expect typed exceptions/statuses, cancellation, deadlines,
memory limits, deterministic cleanup, and structured diagnostics. R conditions
include errors, warnings, messages, interrupts, and arbitrary user handlers.
An R session can also retain objects and options between calls. A bridge must
map all of this and decide whether a cancelled call leaves its session usable.

Rserve can isolate sessions and can run in object-capability (OCAP) mode, but a
production service still needs a deliberately restricted callable surface.
Allowing clients to evaluate arbitrary R expressions increases security and
operational risk. The [Rserve overview](https://www.rforge.net/Rserve/)
documents authentication, TLS, OCAP, connection-local workspaces, and its
threading constraints; using those features correctly is service engineering,
not free packaging.

### 7. It does not meet all target deployment environments

Some environments prohibit a child process or listening socket. Others do not
permit installing an R runtime dynamically, do not ship a compatible R build,
or require a single audited native dependency. Browser deployment would need
webR/WebAssembly and separately ported package dependencies; the
[webR documentation](https://docs.r-wasm.org/) describes a distinct
WebAssembly R runtime and notes platform resource constraints. Mobile,
embedded, serverless, and command-line distribution each add similar hurdles.

A small C-compatible library is not universally effortless, but it maps to
the native extension mechanisms already supported by the proposed language
ecosystems and can be packaged without an interpreter-level R dependency.

### 8. It preserves immediate functionality, not the desired source of truth

Using R as the permanent backend keeps the present split: fitting kernels are
portable C++, while inference policy remains implemented through R closures,
R6 state, and R worker orchestration. Python can either keep its separate
native fit surface or acquire a mandatory R dependency. Other bindings expose
R behavior indirectly and cannot independently test the mathematical library.

The C++ migration costs more initially because it moves the source of truth.
Its payoff is that R itself, Python, and every later language call the same
restricted fit, score/LR inversion, and batch resampling implementation. That
is the maintenance reduction this plan is intended to achieve.

### Where an R bridge remains the better choice

EDI should not reject bridges categorically. Provide or document an explicitly
R-backed option when one of these is true:

- a user needs complete Level W workflows before native migration reaches
  them;
- the deployment already operates a governed R/Rserve environment;
- an analysis depends on arbitrary R functions, formulas, extensions, or
  custom statistics that cannot cross the native ABI;
- request latency is dominated by a large fit and data movement is modest;
- independent R processes are desired for isolation; or
- the bridge is being used as the parity oracle for conformance testing.

An Rserve-based EDI service is preferable to separately embedding R in nine
language runtimes when complete R functionality is the requirement. It can
publish a narrow, versioned EDI service protocol rather than permit arbitrary
`eval`, pool isolated sessions, pin the full R environment, and centralize
operations. This is a deployable **service product**, not a native language
binding, and should be named and documented accordingly.

### Recommended hybrid policy

1. Continue the C ABI migration for Level K fitting and inference.
2. Use the R implementation as the statistical reference until R itself moves
   onto the shared engine.
3. Optionally specify one narrow EDI-over-Rserve service for users needing
   immediate Level W parity; do not create a different ad hoc bridge API per
   language.
4. Mark every language feature as `native`, `R-backed`, or `unavailable`.
5. Never silently fall back from native execution to an R service. The
   installation, performance, reproducibility, data-governance, and failure
   semantics differ materially and require explicit user choice.
6. Retire R-backed implementations feature by feature only when shared-core
   parity, diagnostics, and performance gates pass. Retain the service for
   genuinely R-extensible workflows if demand justifies it.

This policy obtains early full-function access without making an R runtime a
permanent hidden dependency of every EDI binding.

## Current state and migration gap

### Existing portable foundation

The Python build already demonstrates that the fit kernels can be compiled
without R. `python/CMakeLists.txt:8-15,171-223` builds sources from `R/EDI/src`
under `EDI_CORE_ONLY`. The current standalone path resolves the C++20, Eigen,
LBFGSpp, BLAS, and OpenMP dependencies. This is a strong base for
`libedi_core`; the proposal does not introduce a second mathematical source
tree.

The current portable surface is nevertheless primarily a collection of fit
kernels. The inference workflows remain above it.

### Score and likelihood-ratio tests

`R/EDI/R/inference_ext_likelihood_test_memoization.R:55-126` builds a
model-specific likelihood-test specification in R. That specification carries
the tested coefficient, full fit, restricted-fit closure, score and negative
log-likelihood closures, information evaluation, and warm starts.

`R/EDI/R/inference_ext_likelihood_test_memoization.R:128-217` then dispatches
to small C++ algebra helpers. The helpers currently return `Rcpp::List` values
from `R/EDI/src/_helper_functions.h`; they are native computations, but not a
standalone ABI. End-to-end inference still depends on R closures and
model-specific R dispatch.

### Confidence-interval inversion

The generic inversion paths in
`R/EDI/R/inference_ext_ci_inversion.R:57-260` pass R p-value or likelihood
callbacks into native root-search routines. `R/EDI/src/lrt_ci_newton.cpp:98-189`
and `:212-291` accept `Rcpp::Function` callbacks. That structure cannot be
called safely or efficiently from a language-neutral library, especially from
native worker threads.

The numerical algorithms can be retained, but they must call a native model
evaluator interface. Warm starts, Wald seeds, bracketing, maximum-absolute
bounds, degenerate intervals, and non-estimability reasons must become
explicit portable behavior.

### Bootstrap inference

`R/EDI/R/inference_all_abstract_non_param_boot.R:124-1891` owns much more than
an interval formula. It selects resampling units, generates draws, clones or
reuses workers, refits, manages seeds and parallelism, caches results, enforces
timeouts, and records failures. It also supports percentile, basic, Wald,
studentized/bootstrap-t, symmetric percentile-t, BCa, smoothed, calibrated,
double, prepivoted, m-out-of-n, and PRW variants.

The distribution summary in `R/EDI/R/helper_bootstrap_ci.R:5-22` is easy to
port. The hard part is defining what constitutes an exchangeable resampling
unit, rebuilding a valid analysis for every replicate, and preserving the
diagnostic semantics. BCa additionally needs jackknife influence information;
studentized intervals need a valid standard error for every replicate.

Bayesian bootstrap in
`R/EDI/R/inference_all_abstract_bayesian_bootstrap.R:82-250` adds Dirichlet
weights and design-aware weighting units. It should use the same batch engine,
but requires a weights contract rather than an index contract.

### Randomization inference

`R/EDI/R/inference_all_abstract_rand.R:131-351` checks design assumptions,
generates assignments, performs sharp-null response shifts, chooses fast batch
or reusable-worker execution, clones inference/design state, evaluates custom
statistics, and caches results. Its p-value logic at `:395-535` also includes
specialized branches and sequential Monte Carlo behavior.

There are many `compute_fast_randomization_distr` methods, but their existence
does not imply one general standalone engine. Some call true native batch
kernels; others still depend on R worker orchestration.

Bootstrap randomization compounds both workflows.
`R/EDI/R/inference_all_abstract_rand_bootstrap.R:201-361` resamples units,
draws a fresh assignment, applies the null shift, fits, and evaluates the
statistic. Its confidence-interval implementation in
`R/EDI/R/inference_all_abstract_rand_bootstrap_ci.R:27-485` adds common random
numbers, affine shortcuts for mean/OLS, studentized variants, smoothing,
bracket expansion, bisection, conservative boundaries, caching, and timeouts.

### Parametric likelihood-ratio bootstrap

`R/EDI/R/inference_all_abstract_param_boot.R:64-170` performs observed full
and restricted fits, simulates from the fitted null, and repeatedly performs
both fits with retry and failure diagnostics. Its interval path at `:206-339`
repeats the bootstrap p-value calculation inside a Monte Carlo-aware root
search.

The null simulator is model-family-specific. Many model classes implement
`simulate_under_lik_null`; some combinations are intentionally unsupported.
This work therefore requires a simulator registry and capability matrix, not
just a generic RNG call.

## Target native architecture

### Layer 1: R-free mathematical primitives

Extract or introduce value-returning C++ functions for:

- quadratic score statistics and rank/conditioning diagnostics;
- gradient tests from restricted scores;
- likelihood-ratio statistics from negative log likelihoods;
- asymptotic p-values and critical values;
- generic bracketing, bisection, and safeguarded Newton iteration;
- bootstrap distribution summaries; and
- finite-value filtering, quantiles, and Monte Carlo uncertainty.

These functions must accept ordinary C++ values and return typed structs. Rcpp
and host-language conversion belongs only in adapters.

### Layer 2: model-neutral evaluator

Introduce an internal, non-ABI C++ interface resembling:

```cpp
struct LikelihoodEvaluator {
    virtual FitResult fit_full(const FitOptions&) = 0;
    virtual FitResult fit_restricted(
        std::size_t tested_parameter,
        double null_value,
        const WarmStart* warm_start) = 0;
    virtual Evaluation evaluate(
        const FitResult& fit,
        EvaluationRequest request) = 0;
    virtual SimulatedData simulate_under_null(
        const FitResult& restricted_fit,
        std::uint64_t seed) = 0;
    virtual ~LikelihoodEvaluator() = default;
};
```

`Evaluation` should carry score, information, negative log likelihood,
coefficient and covariance data as requested. A capability bitset must state
which operations are valid for the selected model. Unsupported operations are
normal typed outcomes, not missing symbols or guessed fallbacks.

Each model family migrates its current likelihood-test specification into an
evaluator implementation. This is the largest reusable unit of work: once a
family supports restricted fitting and evaluation natively, score/LR tests,
their interval inversions, and parametric LR bootstrap can share it.

### Layer 3: immutable analysis description

Create an `AnalysisSpec` that contains all information now recovered from R6
objects and closures:

- response and model family;
- outcome, design matrix, weights, exposure, and offsets;
- treatment and tested-parameter mappings;
- groups, clusters, pairs, matched sets, blocks, and strata;
- survival time, event, censoring, truncation, and frailty fields;
- link, estimand, contrasts, and nuisance parameters;
- optimizer controls, tolerances, hardening options, and boundary policy; and
- design metadata required to validate supplied draws.

The specification should be immutable after analysis creation. Immutable
inputs make concurrency, caching, reproducibility, and host-language lifetime
rules substantially clearer.

### Layer 4: opaque C ABI handles

The first end-to-end ABI may resemble:

```c
typedef struct edi_analysis edi_analysis;

edi_status edi_analysis_create(
    const edi_model_spec* model,
    const edi_data_view* data,
    edi_analysis** out_analysis);

void edi_analysis_destroy(edi_analysis* analysis);

edi_status edi_score_test(
    edi_analysis* analysis,
    uint64_t tested_parameter,
    double null_value,
    const edi_test_options* options,
    edi_test_result* out_result);

edi_status edi_likelihood_ratio_test(
    edi_analysis* analysis,
    uint64_t tested_parameter,
    double null_value,
    const edi_test_options* options,
    edi_test_result* out_result);

edi_status edi_score_ci(
    edi_analysis* analysis,
    uint64_t tested_parameter,
    double confidence_level,
    const edi_ci_options* options,
    edi_ci_result* out_result);
```

The exact structs require an ABI review. Every public struct should begin with
`struct_size` and an ABI version so fields can be appended compatibly. Reserved
fields must be zero. Enum storage should use explicit fixed-width integer
fields at the boundary.

### Layer 5: batch resampling executor

The batch engine receives an immutable analysis plus a draw plan and produces
one typed record per replicate:

```text
draw input -> construct replicate view -> fit/evaluate -> statistic
           -> replicate status -> aggregate distribution and diagnostics
```

The native core should own parallel execution of native fits. A host binding
must not call back into Python, R, Java, or .NET from worker threads.

### Repository layout (owner decision, 2026-11-10)

When this migration extracts the R-free core, it moves to a root `core/`
directory (not `src/`, which would clash with `R/EDI/src/` and `python/src/`)
with its own native test suite in `core/tests/` (Catch2 v3, vendored, via
CTest; owner decision 2026-11-10). Each component owns its tests next to its code (`R/` for R,
`python/tests/` for Python, `core/tests/` for C++); there is no root `tests/`.
The root holds only cross-cutting material (`metadata/`, `scripts/`).

Why not earlier: as of 2026-11-10 there are no pure C++ tests (every kernel is
tested through testthat or pytest), every `R/EDI/src/*.cpp` references
Rcpp/Rmath/`SEXP`, and CRAN needs the sources inside `R/EDI/` for
`R CMD build`. A root `core/` therefore also needs a sync step that copies it
into `R/EDI/src/` before an R build (as `python/` already vendors
`vendor/EDI_src` for its sdist), and the targeted-compile workflow in
`CLAUDE.md` must be updated to match.

## ABI contracts required for inference

### Status and errors

At minimum distinguish:

- success;
- invalid argument or incompatible shape;
- unsupported model/capability;
- non-estimable parameter;
- singular or ill-conditioned information;
- optimizer non-convergence;
- numerical domain/overflow failure;
- insufficient usable replicates;
- timeout or cancellation;
- allocation failure; and
- internal invariant failure.

An aggregate call may succeed while individual replicates fail. Therefore the
result must contain both the call status and a replicate-status vector.
Returning only `NA`/`NaN` loses information required for diagnostics and
cross-language parity.

### Results

`edi_test_result` should include statistic, degrees of freedom, p-value,
estimate/null value, usable components, conditioning/rank information, fit
statuses, and warnings. `edi_ci_result` should include lower/upper endpoints,
endpoint openness, achieved p-values or objective values, iteration counts,
convergence state, and non-estimability/boundary reasons.

Resampling results additionally need requested/completed/usable counts,
replicate statistics, optional estimates/SEs, replicate statuses, seeds or
draw identifiers, failure-category counts, Monte Carlo standard error, and
whether a stopping rule was used.

Large variable-size outputs should use a size-query plus caller-owned-buffer
protocol or an opaque result handle with `edi_result_destroy`. Allocating with
one runtime and freeing with another is forbidden.

### Data and draws

Dense array views need element type, pointer, rank, dimensions, strides,
logical matrix order, and constness. The contract must define:

- whether indices are zero-based at the ABI boundary;
- whether a draw matrix is replicate-major or unit-major;
- how clusters/blocks map to rows;
- whether repeated indices are materialized or represented indirectly;
- how missing/non-finite values are treated;
- permitted aliasing between input and output;
- integer widths and overflow behavior; and
- whether noncontiguous input is supported or copied by the binding.

Use zero-based indices in the C ABI. R's wrapper should translate its public
one-based conventions.

### Randomness and reproducibility

The ABI must distinguish three modes:

1. caller-supplied draws: strongest cross-language parity;
2. core-generated draws from an explicit algorithm/version/seed; and
3. nondeterministic core generation requested explicitly.

For core-generated draws, record RNG algorithm, algorithm version, master
seed, stream-splitting rule, and number/order of draws. Reproducibility should
mean stable under a declared compatibility version; it should not be an
accidental property of thread scheduling.

## Feasibility by inference capability

| Capability | First useful ABI | Feasibility | Main missing work | Relative maintenance |
|---|---|---:|---|---:|
| LR statistic from supplied likelihoods | scalar utility | High | Rcpp-free result struct | Low |
| Score statistic from supplied score/information | buffer utility | High | typed matrices, rank diagnostics | Low |
| End-to-end LR test | analysis handle | High | restricted native refit/evaluator | Medium |
| End-to-end score test | analysis handle | Medium-high | model-native score/information | Medium-high |
| LR confidence interval | analysis handle + inverter | Medium-high | native callbacks, robust bracketing/warm starts | High |
| Score confidence interval | analysis handle + inverter | Medium | repeated restricted score evaluation | High |
| Percentile/basic CI from supplied distribution | vector utility | High | quantile policy and finite filtering | Low |
| Ordinary bootstrap with supplied indices | batch executor | Medium-high | replicate views and refits | Medium-high |
| Native ordinary bootstrap generation | resampling spec | Medium | exchangeability/design schema and RNG | High |
| Bayesian bootstrap with supplied weights | batch executor | Medium-high | weighted-family capability matrix | Medium-high |
| Studentized/bootstrap-t | batch executor | Medium | reliable replicate SE for every family | High |
| BCa | batch + jackknife | Medium | acceleration and design-aware delete units | High |
| Randomization with supplied assignments | batch executor | Medium-high | null transforms and design validation | Medium-high |
| Native randomization generation | design sampler | Medium | portable design hierarchy | High |
| Randomization CI | batch + inversion | Medium-low initially | nested evaluations and stable boundary search | Very high |
| Bootstrap-randomization test/CI | paired draw plan | Medium-low | compound resampling semantics | Very high |
| Parametric LR bootstrap | evaluator + simulators | Medium | per-family null simulator coverage | Very high |
| Adaptive/sequential design replay | design handle (Phase D) | Low until Phase D3; Medium after | serializable/cloneable design state, versioned RNG | High |

### Score and LR tests

These should be the first end-to-end inference features. The algebra is already
native; the central task is replacing R closures with `LikelihoodEvaluator`
implementations.

For every model family, declare separate capability flags for:

- full fitting;
- arbitrary single-parameter restriction;
- score vector;
- expected information;
- observed information;
- negative log likelihood;
- stable warm start; and
- null simulation.

LR testing needs full/restricted fits and comparable objective values. Score
testing needs a correct restricted score and information convention. The
capability matrix prevents a tempting but invalid assumption that all fitted
models support all tests.

Acceptance requires parity fixtures for interior nulls, boundary-adjacent
nulls, nuisance parameters, singular information, non-convergence, and
non-estimability—not only a happy-path p-value.

### Score and LR confidence intervals

CI inversion should live inside C++, immediately above the evaluator. Moving
only the root finder while retaining host callbacks would preserve the hardest
maintenance problem and introduce callback/lifetime/thread hazards.

The native interval algorithm must specify:

- confidence-level and tail conventions;
- initial estimate and Wald-based seed;
- left/right search and expansion rule;
- maximum iterations and absolute parameter bounds;
- safeguarded Newton versus bisection fallback;
- memoization key and warm-start selection;
- policy for failed intermediate fits;
- monotonicity violations and multiple crossings; and
- endpoint and interval failure diagnostics.

Tests and CIs should share cached restricted evaluations on an analysis
handle. Caching must be bounded and either handle-local or explicitly
synchronized.

### Nonparametric and Bayesian bootstrap

The first ABI should not generate draws. The caller supplies:

- an index matrix for case/unit bootstrap;
- a group-selection matrix plus group-to-row mapping for clustered designs;
- a weight matrix for Bayesian bootstrap; or
- a precomputed statistic vector when only interval summarization is needed.

The core validates each draw against the immutable analysis description and
runs refits in a batch. This preserves R's current design semantics and lets
other languages generate draws idiomatically without making those semantics
implicit.

Delivery order inside bootstrap support:

1. distribution summarization: percentile and basic intervals;
2. supplied-index ordinary bootstrap and Wald summaries;
3. supplied-weight Bayesian bootstrap;
4. studentized and symmetric percentile-t;
5. BCa with explicit jackknife deletion units;
6. smoothed and m-out-of-n variants;
7. calibrated, double, prepivoted, and PRW workflows.

Each advanced method needs its own capability and conformance fixtures. It
must not be represented as an option string accepted by every model.

### Randomization tests

The first useful API accepts complete assignment matrices. R can continue to
generate assignments from its existing design objects, while JVM/.NET/Python
clients can generate assignments from their own design layer or a simple
helper package. The core then applies a predefined null transform, refits, and
computes a predefined statistic ID.

Initial statistic IDs should cover EDI's common coefficient, score, LR, mean
difference, and studentized forms. Arbitrary user callbacks remain in the host
layer. If custom statistics later become essential, support either a separate
single-threaded callback API with explicit lifetime rules or a plug-in ABI;
do not mix managed callbacks into the normal parallel batch API.

Native assignment generation may follow for simple complete, blocked,
clustered, paired, and matched designs. Covariate-adaptive, sequential, or
response-adaptive designs require a versioned design state machine and belong
to a later workflow scope.

### Randomization confidence intervals

Randomization CIs invert a stochastic test and are substantially harder than
returning a randomization p-value. The implementation must preserve common
random numbers across candidate nulls, conservative discrete-p-value
boundaries, search caching, expansion limits, timeout/cancellation behavior,
and method-specific affine shortcuts.

Implement only after supplied-assignment randomization tests are stable. Start
with coefficient/mean/OLS cases and a fixed assignment matrix. Defer fully
general native-design inversion and randomization-bootstrap CIs.

### Parametric LR bootstrap

This feature should reuse the same restricted evaluator used by LR tests and
CIs, then add model-specific `simulate_under_null` implementations. For each
family, specify what is conditioned on, how nuisance parameters are chosen,
what censoring/group structure is preserved, and whether the simulator is
scientifically supported.

Start with one simple continuous family as a vertical slice, then add binary,
count, proportion, incidence, GLMM, and survival families only with dedicated
parity fixtures. CI inversion comes after the p-value path and should expose
Monte Carlo uncertainty and a deterministic common-random-number option.

## Measured speedup ranking (2026-11-30)

Added 2026-11-30 (agent, owner request): every conversion in the owner's
measured C++ speedup ranking has a plan item. "Speedup" is the measured or
bounded gain of the native path over today's R path, at n = 200 / n = 1000;
"Today" is the current wall time (n = 200 → n = 1000). Rows that need no
architecture change are scheduled early in `release_v1_2_0.md` rather than
waiting for v4.0.0.

| Rank | Conversion | Speedup n=200 / n=1000 | Today | Effort | Plan item | Depends on |
|---|---|---|---|---|---|---|
| 1 | Studentized / bootstrap-t replicates (SE per replicate) | 65–330× / 50–115× | 2.6 → 2.9 s (logistic) | S (R fix, days) then M (native SE, 2–4 wk) | R fix: v1.2.0-TODO-264 (8–19×). Native: `CPPABI-405`, `CPPABI-703` | R fix: none. Native: rank 2 |
| 2 | Nonparametric bootstrap batch executor (draws-in), GLM-type families | 10–70× / 7–60× | 137 → 378 ms (logistic) | L: 8–14 wk | `CPPABI-401`, `402`, `405` | rank 19 |
| 3 | Jackknife batch executor (leave-one-out) | 10–12× / 10–13× | 125 ms → 1.5 s (logistic) | M: 2–4 wk on rank 2 | `CPPABI-407` (new), deletion units from `CPPABI-703` | rank 2 |
| 4 | Randomization executor, families without a native distribution kernel (supplied assignments) | 8–11× / 5–6× | 119 → 236 ms (Poisson, r=200) | L (Phase 4); near-term prototype split into 17 ordered steps | near term: v1.2.0-TODO-270 (`../v1_2_0/native_randomization_refit_loop.md`). v4.0.0: `CPPABI-404` | rank 2; Phase D1 for native draws |
| 5 | Randomization CI inversion in C++ (common random numbers, bisection) | 5–9× / 4–9× | Poisson r=101: 0.9 → 2.9 s | L–XL | `CPPABI-704` | rank 4 |
| 6 | BCa intervals | 12–14× / 8–10× | 253 ms → 1.6 s (logistic) | S on ranks 2–3 | `CPPABI-703` | ranks 2, 3 |
| 7 | Subsampling and m-out-of-n bootstrap | 14–19× / 9–15× | 128–137 → 149–153 ms | S on rank 2 | `CPPABI-703` | rank 2 |
| 8 | Bootstrap-randomization (BRT) p-value | 11–16× / 11–15× | 139 → 293 ms (logistic, B=101) | L: compound draw plans | `CPPABI-706`; Phase D4 | ranks 2, 4 |
| 9 | Bayesian bootstrap executor (weights-in) | 7–8× / 6–7× | 76 → 157 ms (logistic) | M | `CPPABI-403` | rank 2 |
| 10 | Sequential designs as a native state machine | 8–35× / 5–32× | 200 arrivals: 35–281 ms; 1000: 0.17–1.8 s | L: 10–16 wk | Phase D1 (Efron), Phase D2 (Pocock-Simon, Atkinson, KK14) | `CPPABI-D003` (RNG) |
| 11 | LR CI with a native evaluator (no R callbacks) | 6–8× / 5–7× | 7 → 10 ms (logistic) | L: Phase 2 + Phase 3 | `CPPABI-102`, `201`–`203`, `301` | rank 19 |
| 12 | Score CI with a native evaluator | 8× / 4× | 19 → 23 ms (logistic) | comes with rank 11 | `CPPABI-203` | rank 11 |
| 13 | Parametric LR bootstrap p-value (native null simulators) | 6–7× / 3–4× | 133 → 163 ms (logistic, B=99) | M per family | `CPPABI-705` | rank 11 |
| 14 | Single-call inference through an analysis handle (Wald, LR test) | 11–16× / 7–10× | 3.5–3.9 → 4.6–5.0 ms per call | L: Phase 6 | `CPPABI-601`–`604` | ranks 11, 19 |
| 15 | Cox / survival bootstrap through the executor | 4–8× / 3–5× | 134 → 370 ms (Cox) | comes with rank 2 | `CPPABI-401`, `402` (survival kernels via `CPPABI-301`) | rank 2 |
| 16 | Bartlett-corrected LR (approx., B=99) | 4–5× / 2–3× | 43 → 71 ms (logistic) | S on rank 13 | `CPPABI-705` | rank 13 |
| 17 | Randomization p-value, classes with a native distribution kernel | 2–7× / 1.5–5× | mean diff 8 → 29 ms; OLS 18 → 69 ms (r=1000) | S–M | v1.2.0-TODO-265 | none |
| 18 | Exact (Zhang) CI inversion | 6× / 2× | 2.7 → 4.7 ms | S; low priority | v1.2.0-TODO-266 | none |
| 19 | Enablers: test algebra off Rcpp, root finders take C++ callables, bootstrap summaries + type-8 quantile | ≈1× | — | S: 1–2 wk | `CPPABI-101`, `102`, `103` | none |
| 20 | Expose the existing R-free design-draw cores to Python | none in R | — | S: days | v1.2.0-TODO-267 (partial Phase D1) | none |
| 21 | Nested bootstrap CIs: double-bootstrap, prepivoted, calibrated | 12–16× / 12–16× | 15–16 s → 35–39 s (logistic, outer B=50) | M once the executor exists | `CPPABI-707` (new; extends `703` calibrated, `706` double / prepivoted) | rank 2 |
| 22 | Smoothed bootstrap CI | 55–75× / 45–55× | 2.3 → 2.4 s (logistic) | S (R fix) then comes with rank 1 | R fix: v1.2.0-TODO-268. Native: `CPPABI-703` | R fix: none. Native: rank 1 |
| 23 | Bootstrap-randomization (BRT) CI | 8–10× / 9–12× | 1.6 → 3.9 s (Poisson, B=101) | L: CI inversion over compound draws | `CPPABI-708` (new; with `706`, Phase D4) | rank 8 |
| 24 | Jackknife-Wald CI | 11–13× / 15–19× | 166 ms → 2.8 s (logistic) | S on rank 3 | `CPPABI-709` (new) | rank 3 |
| 25 | Hurdle Poisson / NB in the executor | 10–11× / 4× | 629 → 699 ms | M: two-part model | `CPPABI-408` (new; evaluator via `301`) | rank 2 |
| 26 | Subsampling sensitivity (CI across 9 subsample sizes) | 9–11× / 9–10× | 544 → 813 ms (logistic, B=101) | S on rank 7 | `CPPABI-710` (new) | rank 7 |
| 27 | KM-median and RMST difference bootstraps | 7–14× / 6–16× | KM 110 → 207 ms; RMST 79 → 395 ms | S: kernels already native | `CPPABI-409` (new) | rank 2 |
| 28 | Weibull AFT in the executor (incl. interval-censored) | 9–10× / 7–8× | 198 → 374 ms | S–M | `CPPABI-410` (new) | rank 2 |
| 29 | Robust (MM) regression in the executor | 5–6× / 9–10× | 154 → 611 ms | M | `CPPABI-411` (new) | rank 2 |
| 30 | Modified / robust / quasi-Poisson (sandwich SE) in the executor | 7–8× / 6–7× | 141 → 342 ms | S–M | `CPPABI-412` (new) | rank 2 |
| 31 | LR parametric-bootstrap CI (root search) | 6–7× / 4–5× | 635 → 870 ms (logistic, B=49) | M after rank 13 | `CPPABI-711` (new; on `705`) | ranks 11, 13 |
| 32 | Beta regression / fractional logit in the executor | 6× / 3× | 378 → 652 ms | S–M | `CPPABI-413` (new) | rank 2 |
| 33 | Quantile regression in the executor | 5–8× / 3–5× | 247 → 507 ms | M–L | `CPPABI-414` (new); native LP solver is `../v1_2_0/quantile_regression_cpp_kernel_spec.md` | rank 2 |
| 34 | G-computation estimators in the executor | 4–5× / 4–5× | 217 → 474 ms (risk difference) | M | `CPPABI-415` (new) | rank 2 |
| 35 | Negative binomial in the executor | 4–5× / 4× | 214 → 537 ms | S–M | `CPPABI-416` (new) | rank 2 |
| 36 | Ordinal cumulative-link family in the executor | 3.5–5× / 2.5–3× | PO 256 → 530 ms | M | `CPPABI-417` (new) | rank 2 |
| 37 | Gradient CI with a native evaluator | 5–5.5× / 4× | 22 → 29 ms (logistic) | comes with rank 11 | `CPPABI-305` (new; on `201`–`203`) | rank 11 |
| 38 | Bartlett-corrected LR CI (approx.) | 3–3.5× / 2–2.4× | 0.97 → 1.7 s (logistic, B=49) | S after ranks 13, 16 | `CPPABI-712` (new; on `705`) | ranks 13, 16 |
| 39 | Binary-match design: native non-bipartite (blossom) matching | 3–6× / 2–3.5× | 28 → 628 ms (ingest + match + assign) | L | `CPPABI-D201` (new; Phase D2) | none |
| 40 | Design setup and data ingestion | 50–100× / 14–28× | 0.8 → 1.2 ms (iBCRD) | M: part of the design handle | `CPPABI-D101` (new; Phase D1) | none |

**Ranks 41–60: candidates from code inspection (added 2026-12-01, owner
request), not yet measured.** Each fills a gap the 40 measured rows leave:
a class that still calls an R package's solver, a family or path no row
covers, or a design capability described only in prose. Measure each with
the same setup as ranks 1–40 (`CPPABI-006`) before scheduling it, and put it
in measured order. (Corrected 2026-12-02: ranks 41 and 43 were first listed as
R-package replacements; their fits are already native, see the rows.) Items
marked **R-pkg** replace an R package's solver,
which this plan otherwise leaves `R-backed`; each needs a go at decision
checkpoint 5 (model capability plus demand).

| Rank | Conversion | Evidence (code) | Plan item | Depends on |
|---|---|---|---|---|
| 41 | KK CLMM classes in the executor (corrected 2026-12-02: the fit is already native, `fast_ordinal_clmm_cpp`; `ordinal::clmm` is only the `use_rcpp = FALSE` path) | ~1.4 s per randomization draw at n = 1000 is the native 60-node quadrature fit itself, so the gain is algorithmic: v1.2.0-TODO-269 | `CPPABI-306` | `CPPABI-302`, v1.2.0-TODO-269 |
| 42 | Native GEE for the KK GEE classes (**R-pkg**: `multgee::ordLORgee` for ordinal, which has no native path; `geepack::geeglm` fallback for count) | `inference_ordinal_KK_combined.R` ~L83, ~L167; `inference_mixin_kk_gee_shared.R` ~L672, ~L719 | `CPPABI-307` | `CPPABI-302` |
| 43 | Zero-inflated Poisson / NB in the executor (corrected 2026-12-02: fits are already native by default through `InferenceCountZeroAugmentedPoissonAbstract`; `glmmTMB` is only the `use_rcpp = FALSE` path) | 2–7 ms per draw, barely growing with n: per-draw R orchestration, which the executor removes | `CPPABI-308` | rank 2 |
| 44 | Weibull frailty GLMM (normal and log-gamma) in the executor | `inference_survival_GLMM_weibull_frailty_*.R`; grouped family | `CPPABI-309` | `CPPABI-302`, rank 2 |
| 45 | KK conditional-likelihood families (conditional logit, conditional Poisson, conditional adjacent-category, cond-logit GLMM) in the executor | `inference_incidence_KK_cond_logit*.R`, `inference_count_KK_cond_poisson.R`, `inference_ordinal_KK_cond_*.R` | `CPPABI-310` | rank 2 |
| 46 | Stratified Cox, KK stratified Cox and KK LWA Cox in the executor | `inference_survival_strat_cox.R`, `..._KK_strat_cox.R`, `..._KK_lwa_cox*.R` (rank 15 covers plain Cox only) | `CPPABI-311` | rank 15 |
| 47 | Log-rank, Gehan-Wilcoxon and KK rank regression natively (**R-pkg**: `survival::survdiff`, `survival::coxph` null fit) | `inference_survival_gehan_wilcox.R` ~L217, `inference_survival_log_rank.R` ~L340: every randomization draw reruns survival's R code | `CPPABI-312` | rank 4 |
| 48 | ZOIB, zero-augmented Poisson and composite-likelihood count in the executor | `inference_proportion_zero_one_inflated_beta.R`, `inference_count_zero_augmented_poisson_abstract.R`, `inference_count_composite_likelihood.R` (kernels exist) | `CPPABI-313` | rank 2 |
| 49 | Non-cumulative ordinal models (adjacent-category, stereotype with its multistart) in the executor | `inference_ordinal_adj_cat_logit.R`, `inference_ordinal_stereotype_logit.R` (multistart null refits) | `CPPABI-314` | rank 2 |
| 50 | KK compound estimators (matched pairs + reservoir, IVWC / OneLik combination) as one native replicate | `inference_all_abstract_KK_passthrough_compound.R`, `inference_mixin_kk_passthrough_compound.R`; affects every KK class | `CPPABI-418` | rank 2, per-family items |
| 51 | Covariate drop-on-instability walk inside a replicate | `../v1_1_0/covariate_drop_on_instability.md`: 28.8 fits per bootstrap draw instead of 0.9 | `CPPABI-419` | rank 2 |
| 52 | Rank statistics: Wilcoxon / Hodges-Lehmann CI, Jonckheere-Terpstra (**R-pkg**: `clinfun`), ridit, paired sign test | `inference_all_simple_wilcox.R` ~L353 (R `uniroot` search), `inference_ordinal_jonckheere_terpstra_test.R` | `CPPABI-420` | ranks 4, 19 |
| 53 | Sequential Monte Carlo p-value (early stopping) inside the executor | `inference_ext_sequential_mc_pval.R`: the stopping rule runs in R between batches | `CPPABI-421` | `CPPABI-401` cancellation |
| 54 | Dependent-censoring transform in the executor | `inference_survival_dep_cens_transform.R` (an R `optim` call per fit) | `CPPABI-422` | rank 2 |
| 55 | Randomization CI for quantile and other non-affine statistics (Robbins-Monro vs common-random-number bisection) | `inference_ext_quantile_rand_ci.R`; `release_v1_2_0.md` A/B case (CLMM refits per step) | `CPPABI-713` | rank 5 |
| 56 | Minimum-volatility subsample-size selector | `inference_ext_minimum_volatility_selector.R` | `CPPABI-714` | rank 26 |
| 57 | Small-sample incidence: Fisher exact conditional CI (**R-pkg**: `stats::fisher.test`), exact binomial, CMH, Newcombe and Miettinen-Nurminen score-CI inversion | `inference_indicidence_exact_fisher.R` ~L146 has no `_cpp` call | `CPPABI-715` | rank 19 |
| 58 | `InferenceSuite`: many inference classes on one analysis handle, sharing fits | `inference_suite.R` | `CPPABI-606` | rank 14 |
| 59 | Native blocked / clustered sampling replacing `randomizr` | the Tier A audit above ("must be reimplemented natively"); prose only until now | `CPPABI-D102` | `CPPABI-D003` |
| 60 | Whole-trial simulation driver: design → draws → inference in one native call (power and size studies) | ranks 10, 14 and 40 all note the cost is felt in simulation studies | `CPPABI-D401` | Phase D4, rank 14 |
| 61 | KK GLMM classes (count, ordinal, proportion, continuous): cheaper native fits, then the executor (added 2026-12-02, owner request) | Calibration campaign 2026-11-15-e36c7710: ~10% of all CPU time; `InferenceCountKKGLMM` Wald 123 s per replicate at n = 1000, randomization 222 s. Fits are already native (`fast_poisson_glmm_cpp`, `fast_ordinal_glmm_cpp`, `fast_gaussian_lmm_cpp`, `fast_clogit_plus_glmm_cpp`), with `glmmTMB` fallbacks | near term: v1.2.0-TODO-269; v4.0.0: `CPPABI-315` | `CPPABI-302` |

**Forward-compatibility rules for the near-term items (2026-12-01, owner
request: nothing done early may need rewriting for this migration).** The
v1.2.0 items (TODO-264..268) land long before v4.0.0, so each carries these
constraints:

1. **C++ is written as Layer 1 from day one.** Any new kernel or loop (TODO-265,
   TODO-266, and the quantile solver in `../v1_2_0/quantile_regression_cpp_kernel_spec.md`)
   is an `EDI_CORE_ONLY`-split core taking Eigen / `std::vector` values and
   returning a typed struct or `edi::ResultMap`, with a thin Rcpp wrapper. Root
   searches take a C++ callable, the `CPPABI-102` shape. The core then moves
   into `libedi_core` unchanged; only the wrapper is replaced.
2. **R-side speedups use the draws-in contract.** TODO-264 and TODO-268 add an
   estimate-plus-SE hook to the reusable bootstrap worker: "given one
   caller-supplied draw, return estimate, SE and a status". That is the
   per-replicate contract of `CPPABI-401` / `405`, so the R hook is the
   reference implementation `CPPABI-602` compares against, and families that
   stay `R-backed` keep it. The R loop body is deleted only by `CPPABI-605`,
   after the compatibility window.
3. **No new stream promises.** TODO-267's Python draws use today's RRng and
   must report the RNG they used (for example `rng = "RRng-v1"` in the result),
   so a later `CPPABI-D003` choice (Philox or other) is a new versioned option,
   not a silent change to seeded Python output. Python names and results follow
   the Phase 5 rule (public names kept; only the pybind11 glue is replaced).

Evidence notes carried from the ranking:

- Rank 1: 94% of the time is cloning a Design and an Inference per replicate
  (`duplicate()` / `copy_slice`); the percentile path costs 0.7–1.9 ms per
  replicate vs 13–14 ms here.
- Rank 2: OLS 15–70× / 13–60×, logistic 10–20× / 10–15×, Poisson 10–18× /
  7–10×. The optimistic end is a bare R loop over the same kernel, so a native
  loop is at least that fast. 116 of 125 concrete classes have no native
  bootstrap path.
- Rank 3: n refits, so cost is linear in n. It is also why
  `InferenceCountPoisson`'s LR p-value (1.6 s) and LR CI (1.3 s) are slow at
  n = 1000: both go through a design-conservative jackknife.
- Rank 5: Poisson 7–9× at both n; OLS 5–9× / 4–8× (leftover is base-R QR).
- Rank 6: BCa is the default bootstrap CI type for 90 of 125 classes; the
  jackknife dominates at large n, so this rides on rank 3.
- Rank 9 and 12, 13, 15, 16: the kernels already take 12–28% of the time, so
  headroom is smaller than for the ordinary bootstrap.
- Rank 10: Pocock-Simon 30–35×; Efron 25–35× / 14–24×; Atkinson 11–12× /
  5–6×; KK14 8–10× / 5–6×. Matters for simulation studies, not live trials.
- Rank 14: saves ~3–4 ms per call; adds up in simulation studies.
- Ranks 21–40 were added 2026-12-01 (owner request), same measurement setup.
- Rank 21: 25,469 kernel calls per CI at outer B=50; cost grows as outer B ×
  inner B. Native would bring these to roughly 1–3 s.
- Rank 22: same root cause as rank 1: `smooth = TRUE` skips the reusable
  worker (`approximate_bootstrap_statistics_beta_hat_T`, the
  `!require_se && !smooth` gate) and clones a Design + Inference per replicate.
- Rank 23: measured on Poisson because BRT CIs aren't offered for incidence;
  ~1,800–2,100 kernel calls per CI.
- Rank 24: one refit per deleted unit, ~1,100 kernel calls at n = 1000.
- Ranks 25 and 27–36 (family coverage in the executor): the share of time the
  kernel already takes bounds the gain. Hurdle 8% (n=200) to 21% (n=1000);
  Weibull 9–11%; MM 9–15%; modified Poisson 11–12% (sandwich SE assembled in
  R); beta 15–31%; g-comp 19–20% (prediction and averaging in R); NB 20–22%;
  ordinal 18–34% (`ordinal_fit_scaled()` centres and scales covariates in R
  on every call). KM / RMST kernels (`get_survival_stat_diff`,
  `get_restricted_mean_se_diff`) are cheap; the time is R resampling glue (KM
  11–14× / 6–8×, RMST 7–10× / 14–16×). Quantile: at n = 1000, 27% of the time
  is quantreg's Fortran (`rq.fit.br`), which a native loop alone won't speed up.
- Rank 26: runs the subsampling CI at 9 sizes (b = n^0.5 … n^0.9).
- Ranks 31 and 38: ~1,000–1,200 and ~4,200–4,600 kernel calls per CI; for
  Bartlett the kernels already take 25–35%.
- Rank 37: ~150 kernel calls per CI; small absolute time.
- Rank 39: nbpMatching's Fortran and distance prep take 33–57%; the rest is R
  glue. Affects `DesignFixedBinaryMatch` and the Bai / KK paths that use
  nbpMatching.
- Rank 40: no kernels at all (ingest, missingness handling and assignment are
  R). Only matters when simulations build thousands of designs.

## Recommended delivery phases

### Phase 0 — inventory and contracts (2–4 engineer-weeks)

- [ ] `CPPABI-001` Inventory every public fit and inference capability by
  response/model family.
- [ ] `CPPABI-002` Define the C ABI version, status taxonomy, ownership rules,
  array views, result structs, and thread-safety contract.
- [ ] `CPPABI-003` Define a machine-readable API/capability manifest.
- [ ] `CPPABI-004` Create golden R fixtures for fits, tests, intervals, and
  representative resampling runs.
- [ ] `CPPABI-005` Record which current behaviors are contractual versus
  accidental R implementation details.
- [ ] `CPPABI-006` (added 2026-12-01) Measure speedup-ranking candidates 41–60
  with the setup used for ranks 1–40 and re-rank them before any is
  scheduled; drop any that measure below ~2×.

Gate: the manifest can distinguish unsupported, not-yet-implemented, failed,
and non-estimable outcomes for every requested operation.

### Phase 1 — portable inference algebra (2–4 engineer-weeks)

- [ ] `CPPABI-101` Remove Rcpp types from score, gradient, and LR algebra.
- [ ] `CPPABI-102` Move CI search algorithms behind native callable objects.
- [ ] `CPPABI-103` Port bootstrap summaries and Monte Carlo diagnostics.
- [ ] `CPPABI-104` Add pure C++ unit fixtures plus C ABI conformance fixtures.

Gate: scalar/buffer-level utilities work without an R or Python runtime and
produce declared results on singular, boundary, and non-finite cases.

### Phase 2 — evaluator vertical slice (6–10 engineer-weeks)

- [ ] `CPPABI-201` Introduce `AnalysisSpec`, `LikelihoodEvaluator`, typed fit
  results, and capability flags.
- [ ] `CPPABI-202` Migrate one well-understood continuous family end to end.
- [ ] `CPPABI-203` Expose analysis creation/destruction, full/restricted fit,
  evaluation, score test, LR test, score CI, and LR CI.
- [ ] `CPPABI-204` Add bounded memoization and warm-start diagnostics.
- [ ] `CPPABI-205` Run identical serialized fixtures through C++, R adapter,
  and Python adapter.

Gate: no host callback occurs during tests or CI inversion, and the vertical
slice matches R within declared statistical and numerical tolerances.

### Phase 3 — common-family score/LR coverage (4–8 engineer-weeks)

- [ ] `CPPABI-301` Add binary, count, proportion, incidence, and survival
  evaluators in a risk-based order.
- [ ] `CPPABI-302` Add grouped/random-effect families only where their native
  restricted-fit and information contracts are complete.
- [ ] `CPPABI-303` Publish the generated capability matrix.
- [ ] `CPPABI-304` Add optimizer, boundary, singularity, and non-estimability
  fixture suites per family.
- [ ] `CPPABI-305` (added 2026-12-01, speedup ranking rank 37) Gradient CI on
  the native evaluator (`CPPABI-201`–`203`), with no R callback per step.
- [ ] `CPPABI-306`..`314` (added 2026-12-01, speedup ranking candidates
  41–49; measure first, `CPPABI-006`). Items replacing an R package's solver
  need a go at decision checkpoint 5.
  - [ ] `CPPABI-306` KK CLMM classes in the executor, on the native
    `fast_ordinal_clmm_cpp` fit (already native; corrected 2026-12-02) after
    v1.2.0-TODO-269 has cut its per-fit cost.
  - [ ] `CPPABI-307` Native GEE for the KK GEE classes: an ordinal GEE
    replacing `multgee::ordLORgee`, and no `geepack::geeglm` fallback for count.
  - [ ] `CPPABI-308` Zero-inflated Poisson and NB in the executor (fits are
    already native; corrected 2026-12-02).
  - [ ] `CPPABI-309` Weibull frailty GLMM (normal and log-gamma) evaluators.
  - [ ] `CPPABI-310` KK conditional-likelihood evaluators (conditional logit,
    conditional Poisson, conditional adjacent-category, cond-logit GLMM).
  - [ ] `CPPABI-311` Stratified Cox, KK stratified Cox and KK LWA Cox.
  - [ ] `CPPABI-312` Log-rank and Gehan-Wilcoxon statistics and KK rank
    regression, replacing `survival::survdiff` and the null `coxph` fit.
  - [ ] `CPPABI-313` ZOIB, zero-augmented Poisson and composite-likelihood count.
  - [ ] `CPPABI-314` Adjacent-category and stereotype ordinal models, with
    the stereotype multistart in C++.
- [ ] `CPPABI-315` (added 2026-12-02, speedup ranking rank 61) KK GLMM
  evaluators (Poisson, cumulative-logit, Gaussian LMM, clogit + GLMM) under
  `CPPABI-302`, built on the R-free cores v1.2.0-TODO-269 leaves behind, with
  no `glmmTMB` fallback inside the core.

Gate: bindings can query support before a call and never infer inference
coverage from the presence of a fit function.

### Phase 4 — draws-in batch inference (8–14 engineer-weeks)

- [ ] `CPPABI-401` Add batch replicate execution with deterministic ordering,
  cancellation, and replicate-level statuses.
- [ ] `CPPABI-402` Support supplied case/group bootstrap index matrices.
- [ ] `CPPABI-403` Support supplied Bayesian bootstrap weights. Weighted
  kernels exist for logistic and Poisson; add them for the other families
  (speedup ranking rank 9).
- [ ] `CPPABI-404` Support supplied randomization assignment matrices and
  predefined statistics/null transforms. Prototyped near term by v1.2.0-TODO-270
  (`../v1_2_0/native_randomization_refit_loop.md`), whose loop and family adapters
  are R-free cores reused here.
- [ ] `CPPABI-405` Add percentile, basic, Wald, and initial studentized
  summaries. Studentized needs a native per-replicate SE for each family
  (speedup ranking rank 1; the R-only worker fix is v1.2.0-TODO-264).
- [ ] `CPPABI-406` Define native inner-loop parallelism and oversubscription
  controls.
- [ ] `CPPABI-407` (added 2026-11-30, speedup ranking rank 3) Add a
  jackknife (leave-one-unit-out) batch executor on the `CPPABI-401` engine,
  with design-aware deletion units. It serves the jackknife CIs, BCa's
  acceleration (`CPPABI-703`) and the design-conservative p-values and LR
  CIs that run a jackknife today.
- [ ] `CPPABI-408`..`417` (added 2026-12-01, speedup ranking ranks 25,
  27–36) Bring each family below into the batch executor (`CPPABI-401`–`404`)
  with its per-replicate statistic computed natively. Each needs the
  family's evaluator from `CPPABI-301` and its own parity fixture:
  - [ ] `CPPABI-408` Hurdle Poisson / hurdle NB / KK hurdle: the two-part model
    in one replicate.
  - [ ] `CPPABI-409` `InferenceSurvivalKMDiff` and
    `InferenceSurvivalRestrictedMeanDiff`: drive `get_survival_stat_diff` /
    `get_restricted_mean_se_diff` from the executor (kernels already native).
  - [ ] `CPPABI-410` Weibull AFT, including interval-censored.
  - [ ] `CPPABI-411` Robust (MM) regression and KK robust regression.
  - [ ] `CPPABI-412` Modified, robust and quasi-Poisson: assemble the sandwich
    SE per replicate in C++.
  - [ ] `CPPABI-413` Beta regression and fractional logit.
  - [ ] `CPPABI-414` Quantile regression (continuous, proportion, KK). Gains
    past 3–5× at n = 1000 need the native `rq.fit.br` port in
    `../v1_2_0/quantile_regression_cpp_kernel_spec.md`.
  - [ ] `CPPABI-415` G-computation (risk difference / ratio, mean difference,
    KK g-comp): predict and marginalize per replicate in C++.
  - [ ] `CPPABI-416` Negative binomial (and hurdle NB's count part).
  - [ ] `CPPABI-417` Ordinal cumulative-link family (PO, ordered probit,
    cloglog, cauchit, partial PO): move `ordinal_fit_scaled()`'s centring and
    scaling into C++.
- [ ] `CPPABI-418`..`422` (added 2026-12-01, speedup ranking candidates
  50–54; measure first, `CPPABI-006`):
  - [ ] `CPPABI-418` KK compound estimators (matched pairs + reservoir,
    IVWC / OneLik combination) as one native replicate.
  - [ ] `CPPABI-419` The covariate drop-on-instability walk inside a
    replicate, starting from the point fit's keep set (the R-side cache is
    `../v1_1_0/covariate_drop_on_instability.md` M2; keep its rules).
  - [ ] `CPPABI-420` Rank statistics on supplied assignments: Wilcoxon and
    its Hodges-Lehmann CI (root search on a `CPPABI-102` callable),
    Jonckheere-Terpstra (no `clinfun`), ridit, paired sign test.
  - [ ] `CPPABI-421` Sequential Monte Carlo p-value: run the early-stopping
    rule inside the executor, using `CPPABI-401` cancellation.
  - [ ] `CPPABI-422` Dependent-censoring transform fit in the executor.

Gate: R can generate its existing draws, pass them to the core, and reproduce
the existing result distribution and failure accounting. At least Python and
one non-Python/non-R binding can consume the same fixture without callbacks.

### Phase 5 — make Python consume the C ABI (4–8 engineer-weeks)

Once the C ABI exists, Python should probably consume it too:

```text
R/EDI/src C++ kernels
          |
          v
   libedi_core C ABI
          |
          v
generated Python wrapper
          |
          v
 public edi_kernels API
```

A Python-level `ctypes` or CFFI wrapper can pass contiguous NumPy buffers
directly to `libedi_core`, translate status codes into Python exceptions, and
construct the existing result dictionaries.

This would replace much of the current duplicated surface:

- 4,317 lines of handwritten `bindings_*.cpp`;
- 36 lines of pybind-specific result conversion; and
- 1,618 lines of Python type stubs.

Not all 5,971 lines disappear. Documentation and idiomatic Python validation
remain, but declarations, defaults, result schemas, type signatures, and most
repetitive glue can be generated from the shared manifest.

Benefits:

- one native contract for every language;
- no separate mathematical binding logic for Python;
- new kernels and inference capabilities flow through the manifest;
- no pybind11 or Python development headers in the final architecture;
- potentially one platform wheel per architecture rather than separate
  CPython 3.9–3.13 extension wheels;
- independent testing of the exact `libedi_core` binary; and
- unchanged public `edi_kernels` names and result dictionaries.

Performance should remain effectively unchanged for model-fitting and
inference calls. Compatible contiguous NumPy arrays can be passed without a
copy. FFI overhead is insignificant relative to regression/GLMM fitting and
resampling. Scalar primitives should still be exposed in vectorized batches,
not invoked millions of times across the ABI.

Caveats:

- Python still needs a thin ergonomic layer for NumPy validation, optional
  arguments, exceptions, dictionaries, type hints, and documentation;
- the ABI must use caller-owned output buffers or carefully managed result
  handles;
- wheels must bundle the correct native library and compatible BLAS/OpenMP
  dependencies;
- noncontiguous or incorrectly typed arrays may require explicit copies; and
- pybind11 must not be deleted at the start of migration.

Migration steps:

1. implement the C ABI and shared conformance fixtures;
2. generate Python low-level declarations from the API manifest;
3. add an internal C-ABI Python backend without changing the public API;
4. run every existing Python test against both backends;
5. benchmark array conversion and result construction;
6. verify wheels and source installations on every supported platform;
7. make the C-ABI backend the default; and
8. remove pybind11 after at least one release cycle.

A smaller intermediate option is a tiny pybind11 module that calls the C ABI.
It reduces kernel-specific duplication but retains the CPython extension build
matrix. A pure Python `ctypes`/CFFI layer gives the larger maintenance
reduction.

Gate: public Python behavior, result schemas, documented exceptions, numerical
parity, and supported installation paths match the old backend. Both backends
remain selectable for one release cycle.

### Phase 6 — move R onto the shared engine (6–12 engineer-weeks)

- [ ] `CPPABI-601` Add thin R adapters that translate R objects to immutable
  analysis/draw specifications.
- [ ] `CPPABI-602` Run existing inference classes against old and shared
  backends using the same generated draws.
- [ ] `CPPABI-603` Preserve public R6 methods, result objects, warnings, and
  documentation.
- [ ] `CPPABI-604` Make the shared path default family by family.
- [ ] `CPPABI-605` remove duplicated R orchestration only after a release-cycle
  compatibility window.
- [ ] `CPPABI-606` (added 2026-12-01, speedup ranking candidate 58)
  `InferenceSuite` on one analysis handle: classes that share a model reuse
  one full / restricted fit instead of refitting per class.

Gate: the R package itself exercises the shared implementation; otherwise the
core will eventually drift from the reference implementation it was meant to
replace.

### Phase 7 — native draws and advanced methods (15–30 engineer-weeks)

- [ ] `CPPABI-701` Add a versioned RNG and simple design samplers.
- [ ] `CPPABI-702` Add design-aware cluster/block/pair bootstrap generation.
- [ ] `CPPABI-703` Add BCa, advanced studentized, smoothed, m-out-of-n, and
  selected calibrated methods. The nested (calibrated / double / prepivoted)
  CIs are delivered by `CPPABI-707`; do not build them twice.
- [ ] `CPPABI-704` Add randomization CI for the initial supported designs.
- [ ] `CPPABI-705` Add per-family parametric null simulators and LR bootstrap,
  and the approximate Bartlett-corrected LR that reuses them (speedup ranking
  ranks 13 and 16).
- [ ] `CPPABI-707` (added 2026-12-01, speedup ranking rank 21) Nested
  bootstrap CIs (double bootstrap, prepivoted, calibrated) with the inner loop
  running on the batch executor, so cost is outer B × inner B native refits.
- [ ] `CPPABI-708` (added 2026-12-01, rank 23) Bootstrap-randomization CI:
  invert the BRT p-value over compound draws (needs `CPPABI-706`, Phase D4).
- [ ] `CPPABI-709` (added 2026-12-01, rank 24) Jackknife-Wald CI on the
  `CPPABI-407` jackknife executor.
- [ ] `CPPABI-710` (added 2026-12-01, rank 26) Subsampling sensitivity (the
  subsampling CI at b = n^0.5 … n^0.9) as one batch call on the
  `CPPABI-703` subsampling path.
- [ ] `CPPABI-711` (added 2026-12-01, rank 31) LR parametric-bootstrap CI: the
  root search over `CPPABI-705`'s native null simulators.
- [ ] `CPPABI-712` (added 2026-12-01, rank 38) Approximate Bartlett-corrected
  LR CI on `CPPABI-705`.
- [ ] `CPPABI-713`..`715` (added 2026-12-01, speedup ranking candidates
  55–57; measure first, `CPPABI-006`):
  - [ ] `CPPABI-713` Randomization CI for quantile and other non-affine
    statistics: Robbins-Monro and common-random-number bisection natively,
    chosen by the v1.2.0 A/B result.
  - [ ] `CPPABI-714` Minimum-volatility subsample-size selector as one call
    on `CPPABI-710`.
  - [ ] `CPPABI-715` Small-sample incidence: Fisher exact conditional MLE and
    CI (no `stats::fisher.test`), exact binomial, CMH, and Newcombe /
    Miettinen-Nurminen score-CI inversion.
- [ ] `CPPABI-706` Evaluate double/prepivoted/PRW and
  bootstrap-randomization methods separately against observed demand.

Gate: every native generator can export its realized draws, replay them, and
match serial and parallel execution under its declared reproducibility
version.

Adaptive/sequential workflow migration is not included in this estimate. It is
covered by the design-state protocol in "Native design protocol (Phase D)"
below, which absorbs `CPPABI-701` and `CPPABI-702` for the design classes it
covers.

## Native design protocol (Phase D)

Date added: 2026-09-19. Status: proposal from a read-only audit of
`R/EDI/R/design_*.R`; nothing here has been prototyped.

### Why designs belong in the core

The phases above make inference native but leave the *design* with the host:
callers supply assignment matrices, bootstrap indices, and sequential
allocations. That gives a Stata or MATLAB user an inference engine without
EDI's defining feature, the coupling of a known randomization mechanism to
the analysis. Randomization tests and CIs are valid only against the null
distribution of the design that actually produced the data, so a host that
cannot draw from that design cannot run them honestly.

The design layer is also much smaller and more native than the inference
layer:

| Measure (2026-09-19) | Design | Inference |
|---|---:|---:|
| R files | 36 | 138 |
| R lines | 8,694 | 67,239 |

Roughly 27 of the 36 design files already reference `*_cpp` kernels (some
only in documentation comments; verify in D0). Native kernels already exist
for rerandomization search, complete randomization, greedy and pair-switching
matching, D-optimal greedy search, annealing-based optimal designs, Atkinson
assignment, binary matching, KK14/KK21 weights, and stratified/group
bootstrap indices (`design_fixed_greedy.cpp`,
`design_optimal_annealing_search.cpp`, `atkinson_assign.cpp`,
`binary_match_search.cpp`, `kk21_weights.cpp`, `bootstrap_match_indices.cpp`,
and others under `R/EDI/src`).

### What the audit found (the design surface, by portability tier)

**Tier A: RNG and bookkeeping only (portable once a versioned RNG exists).**
Fixed: IBCRD, Bernoulli, factorial, blocking, cluster, blocked cluster.
Sequential: Bernoulli, IBCRD, Efron biased coin, urn, SPBR, random block size.
About 54 lines across the design files call R's `sample`/`runif`/`rnorm`/
`rbinom`/`set.seed`; these are the reproducibility contract to replace.
`randomizr` is used in four files for blocked/clustered sampling and must be
reimplemented natively (small).

**Tier B: native kernels already exist; the R class is orchestration.**
Fixed: rerandomization, greedy, greedy D-optimal, greedy pair-switching,
binary match. Sequential: Pocock-Simon, Atkinson, KK14. Work is defining the
spec structs and moving parameter validation and state handling to C++.

**Tier C: needs additional native capability.**
- KK21 and KK21-stepwise call `MASS::glm.nb`, `MASS::polr`, and
  `survival::Surv/coxph` *inside the design* to compute covariate weights. They
  therefore depend on the same native fit kernels/evaluators as the inference
  phases (Phase 2–3) for the negative binomial, ordinal, and survival cases.
- `DesignFixedOptimal` and optimal blocks use `ompr`/`ROI` (MIP solvers) and,
  for blocks, `blockTools`. The native path is the existing annealing search;
  exact MIP solving stays **R-backed** and is reported as such in the
  capability matrix.

**Observational designs** (`ObservationalDesign`, matching, blocks) carry no
randomization mechanism. They need only a structure description (pairs,
blocks, clusters) as `AnalysisSpec` input and are already covered by the
supplied-draws bootstrap and Bayesian bootstrap APIs.

**Stays R-only:** `design_custom_extensions.R` (user-defined design classes),
class-registry reflection helpers, and reporting.

### The base-class contract to preserve

The audit shows the abstract classes already expose a small, handle-shaped
protocol, which is why this is feasible rather than a rewrite:

- Fixed designs: `add_all_subjects_to_experiment(X)`,
  `assign_w_to_all_subjects()`, `add_all_subject_responses(...)`,
  `overwrite_all_subject_assignments(w)`.
- Sequential designs: `add_one_subject_to_experiment_and_assign(x_new)`,
  `add_one_subject_response(t, y, ...)`.
- Shared: `draw_ws_according_to_design(r)` (the randomization-inference
  entry point), `capabilities()`/`supports()`, `randomization_family()`,
  `supports_randomization_draw()`, `supports_resampling_replay()`,
  `prepare_for_resampling_replay()`, `duplicate()`.

Each maps onto a handle operation below. The R6 classes remain the public
R interface and become thin adapters, consistent with Phase 6.

### Proposed ABI additions

```c
typedef struct edi_design edi_design;

edi_status edi_design_create(
    const edi_design_spec* spec,     /* class id, params, RNG, response type */
    edi_design** out_design);

edi_status edi_design_clone(const edi_design*, edi_design** out);  /* duplicate() */
void       edi_design_destroy(edi_design*);

/* fixed designs */
edi_status edi_design_add_subjects(edi_design*, const edi_data_view* X);
edi_status edi_design_assign_all(edi_design*, edi_array_view_out* w);

/* sequential designs */
edi_status edi_design_add_subject_and_assign(
    edi_design*, const edi_data_view* x_new, int32_t* out_w);
edi_status edi_design_record_response(
    edi_design*, uint64_t t, const edi_response* y);

/* randomization inference: r draws from the design's own mechanism */
edi_status edi_design_draw_assignments(
    edi_design*, uint64_t r, const edi_rng_spec* rng,
    edi_array_view_out* w_matrix);

/* replay, persistence, introspection */
edi_status edi_design_export_state(const edi_design*, edi_blob_out*);
edi_status edi_design_import_state(const edi_blob*, edi_design** out);
edi_status edi_design_capabilities(const edi_design*, edi_capabilities*);
```

Requirements that follow from the audit:

1. **Serializable, versioned state.** Sequential designs are functions of the
   history of covariates and prior assignments. `export_state`/`import_state`
   must round-trip exactly, including RNG position, so replay and the
   bootstrap-randomization workflow work without re-running history.
2. **Cloneable in O(state).** Randomization and resampling replay need many
   independent copies (today `duplicate()`); clones must share no mutable
   state and must be safe on separate threads.
3. **One declared RNG.** Algorithm, algorithm version, master seed, and
   per-draw stream-splitting rule are part of `edi_rng_spec` and of exported
   state (see "Randomness and reproducibility"). Draw `i` must not depend on
   thread count.
4. **Capabilities are per instance**, as in R (`is_blocking_design()` depends
   on construction-time state). The capability query returns the instance's
   flags, not the class's.
5. **No callbacks.** Custom design classes are not representable; they
   remain R-only and are reported `R-backed`/`unavailable`.

The design handle composes with the analysis handle: a native randomization
test takes an `edi_analysis` and an `edi_design`, draws assignments, applies
the null transform, refits, and returns the p-value with no host callback.
This removes the "native design sampler" and "native randomization
generation" blockers in the feasibility table.

### RNG parity with existing R results

Moving generation into C++ changes the random stream, so existing R users
will not reproduce old `set.seed` results bit for bit. Mitigation: (a) the R
adapter keeps a selectable R-RNG path for one release cycle, (b) native
generation is opt-in until the dual-backend tests pass, and (c) statistical
equivalence tests compare distributions (allocation balance, p-value
uniformity under the null, rerandomization acceptance rates) rather than
streams. This is a deliberate, documented compatibility break, not an
accident to discover later.

### Delivery phases

- [ ] **Phase D0: audit and contracts (2–3 engineer-weeks).**
  - [ ] `CPPABI-D001` Verify the tier assignment per class by reading each
    file (this plan's audit used file names, line counts, and grep only).
  - [ ] `CPPABI-D002` Specify `edi_design_spec`, state blob format, RNG spec,
    and the per-instance capability flags.
  - [ ] `CPPABI-D003` Decide the RNG (counter-based, e.g. Philox, is
    preferred for thread-count-independent draws) and its versioning rule.
  - [ ] `CPPABI-D004` Golden fixtures: realized assignment matrices and
    state blobs for one design per tier.

  Gate: every design class is classified `native`, `R-backed`, or
  `unavailable` in the manifest with a stated reason.

- [ ] **Phase D1: Tier A designs (4–6 engineer-weeks).** Native RNG, IBCRD,
  Bernoulli, blocking, cluster, blocked cluster, factorial; sequential
  Bernoulli, IBCRD, Efron, urn, SPBR, random block size; `draw_assignments`;
  state export/import; clone.
  - [ ] `CPPABI-D101` (added 2026-12-01, speedup ranking rank 40) Native
    design setup and data ingestion (missingness handling, covariate
    preparation, assignment) behind the design handle, for every design.
  - [ ] `CPPABI-D102` (added 2026-12-01, speedup ranking candidate 59)
    Native blocked and clustered sampling replacing `randomizr` in the four
    files that use it, on the `CPPABI-D003` RNG.

  Gate: distributional-equivalence tests vs. R pass; serial and parallel draws
  are identical under one seed; the supplied-assignments randomization test
  from Phase 4 runs with core-generated draws.

- [ ] **Phase D2: Tier B designs (6–10 engineer-weeks).** Rerandomization,
  greedy, greedy D-optimal, pair-switching, binary match; Pocock-Simon,
  Atkinson, KK14. Wrap existing kernels behind the handle; move parameter
  validation from R.
  - [ ] `CPPABI-D201` (added 2026-12-01, speedup ranking rank 39) Weighted
    non-bipartite (blossom) matching in C++ to replace nbpMatching for
    `DesignFixedBinaryMatch` and the Bai / KK paths that use it, including the
    distance preparation. Must match nbpMatching's optimal objective on shared
    inputs (ties may pair differently; document it).

  Gate: identical objective values/balance to the R path on shared realized
  assignments; sequential replay from exported state reproduces the
  original allocation sequence.

- [ ] **Phase D3: Tier C designs (6–12 engineer-weeks).** KK21 and
  KK21-stepwise on top of the native fit kernels for negative binomial,
  ordinal, and survival weights; native annealing optimal and optimal-blocks
  designs; MIP-solver paths marked `R-backed`.

  Gate: KK21 weights match the R path within declared tolerance on shared
  data, including failed-fit fallbacks; capability matrix lists exactly which
  optimal-design solvers are native.

- [ ] **Phase D4: wire designs into resampling and consumers (4–8
  engineer-weeks).** Randomization test/CI and bootstrap-randomization using
  design handles (`CPPABI-704`, `CPPABI-706` prerequisites); R adapters that
  construct design handles from R6 objects (extends `CPPABI-601`); one
  non-R binding (recommended: Python, then Julia or MATLAB) exposing
  designs.
  - [ ] `CPPABI-D401` (added 2026-12-01, speedup ranking candidate 60)
    Whole-trial simulation driver: for a design spec, an analysis spec and a
    data generator supplied as arrays, run design → draws → inference for
    many simulated trials in one native call (power, size and coverage
    studies), with per-trial statuses.

  Gate: the same serialized design fixture runs in C++, R, Python, and one
  more host, and produces identical realized draws under one seed.

Sequencing: D0 with Phase 0; D1 with Phase 4 (so the first randomization
test is end to end); D2–D3 in parallel with Phases 5–6; D4 last. D3 depends
on Phase 2–3 fit coverage for the affected families.

Estimate: 22–39 engineer-weeks, of which roughly 6–10 overlap
`CPPABI-701`/`CPPABI-702`. The range is wide because Tier C depends on
family coverage from earlier phases and the audit has not read the class
bodies.

### Risks specific to designs

| Risk | Consequence | Mitigation |
|---|---|---|
| Tier assignment based on grep, not reading | Hidden R state (options, environments) inflates Tier B/C | D001 reads every class before scheduling D2/D3. |
| RNG change breaks published seeds | Users cannot reproduce old results | Opt-in native path, retained R-RNG path for one release, documented break. |
| KK21 in-design fits diverge from inference fits | Same model fit two ways | Share the evaluator/fit kernel between design and inference. |
| MIP solver dependency | "Optimal" designs appear native but are not | Capability matrix distinguishes annealing (native) from MIP (R-backed). |
| State blob becomes an accidental public format | Frozen internals | Versioned, opaque blob; documented only as round-trippable within a version. |
| Custom design classes | Users expect extensibility everywhere | Explicitly R-only; manifest says so. |

### Definition of done for Phase D

- Every registered design class has a manifest entry: `native`, `R-backed`,
  or `unavailable`, with reason.
- Tier A and Tier B designs generate assignments, run sequentially, export
  and import state, and clone natively, with no host callback.
- A native randomization test runs from an `edi_design` plus `edi_analysis`
  with no caller-supplied assignments.
- Serial and parallel generation agree under the declared RNG version.
- R, Python, and one additional binding pass the shared design fixtures.
- Documentation states the RNG compatibility break and the R-only surfaces.

## Language priority and expected consumers

The detailed demand assumptions and ranges live in `more_language_bindings.md`.
They are estimates, not observed user counts. For migration planning, the
important ordering is:

1. Python and R, because they validate that the existing products consume the
   shared backend;
2. MATLAB, the largest estimated new package-level audience;
3. JVM (Java first, with Kotlin/Scala using the same artifact) and Stata;
4. .NET (C# first, with F#/Visual Basic using the same artifact);
5. Julia;
6. server-side JavaScript/TypeScript;
7. Rust and Go; and
8. Ruby, PHP, and Perl as community-led or demand-triggered bindings.

The C SDK is first in **delivery** order even though it has few direct end
users, because it enables every row above. Julia is a useful early technical
proof because its C calling support is direct. MATLAB and Stata are especially
important because their users routinely perform serious statistical
inference; proprietary CI/tooling and ecosystem-specific command conventions
make them more expensive than their native wrapper size suggests.

Other serious-inference ecosystems worth considering are SAS and Fortran.
SAS may have material clinical/regulatory demand, but product integration,
licensing, validation expectations, and distribution require a separate
business case. Fortran can consume the C ABI with ISO C binding and needs only
a small module, but is more useful as an interoperability surface than as a
large new package audience. Kotlin/Scala and F#/Visual Basic should not receive
separate native libraries; they should share JVM and .NET packages.

Demand must be measured after launch using registry downloads adjusted for CI,
documentation traffic, citations, support requests, opt-in surveys, and—most
importantly—retained active projects. Raw downloads alone should not determine
advanced inference priorities.

## Maintainability assessment

### What becomes cheaper

- Mathematical fixes occur once.
- Score/LR fitting and inversion share one evaluator per model family.
- Resampling methods share one batch executor and diagnostic model.
- Defaults, enums, field schemas, declarations, and fixtures are generated.
- Python no longer has a parallel handwritten kernel declaration surface.
- Language packages mostly own array conversion and ergonomic presentation.
- The same native artifact can be tested independently and then bundled.

### What remains expensive

- Every model family needs correct restricted-fit, information, weighting, and
  simulation capabilities.
- ABI compatibility becomes a long-term product promise.
- Native binaries still need OS/architecture, BLAS, OpenMP, signing, and
  packaging work.
- Each language needs installation testing and idiomatic documentation.
- Statistical behavior changes require conformance review, not only compiler
  success.
- Advanced resampling multiplies runtime, failure modes, and test duration.

### Expected steady-state ownership

The maintainable team shape is one core/API maintainer group plus ecosystem
maintainers. Core owners review mathematical behavior, ABI evolution,
capability metadata, and shared fixtures. Binding owners review language
ergonomics and packaging. No binding owner should copy or independently alter
the inference algorithms.

Adding a normal fit/test capability should update the evaluator, manifest,
generated declarations, fixtures, and documentation once. If adding it
requires handwritten changes in every language, the architecture has failed
its main maintainability objective.

## Verification strategy

### Shared conformance corpus

Store serialized, versioned fixtures containing input data/specification,
realized draws where relevant, expected capability flags, expected output
schema, numerical reference values and tolerances, and expected status/warning
categories.

Coverage must include:

- one valid example per family and operation;
- defaults and optional branches;
- boundary parameters and degenerate samples;
- singular/ill-conditioned information;
- optimizer failure and recovery;
- invalid dimensions and draw plans;
- partial replicate failure and insufficient usable replicates;
- deterministic serial/parallel replay;
- cancellation and time-budget expiration;
- repeated creation/destruction and concurrent independent handles; and
- allocation and cleanup paths.

Numerical tolerances should distinguish deterministic algebra, optimizer
solutions, and Monte Carlo output. Resampling parity should normally compare
the same realized draws, not merely two independently generated distributions.

### Dual-backend migration tests

During migration, generate randomness once and feed identical draws to the old
R/pybind paths and the new core. Compare fit parameters, test statistics,
p-values, interval endpoints, replicate inclusion/exclusion, failure reasons,
and public result schemas. Investigate systematic differences; do not loosen a
single global tolerance until tests pass.

### Performance gates

Measure setup, fit, inference, resampling throughput, memory high-water mark,
and array conversion separately. Required protections include:

- no copy for compatible contiguous NumPy/native buffers;
- no per-replicate host-language callback;
- bounded handle caches;
- controlled OpenMP/BLAS oversubscription; and
- batch APIs for small scalar computations.

## Risks and mitigations

| Risk | Consequence | Mitigation |
|---|---|---|
| ABI designed from today's Python surface only | Later inference cannot fit without breaking changes | Design handles, statuses, buffers, and capability queries around the inference workflows first. |
| Porting R closures literally | Unsafe callbacks and poor parallelism | Replace them with native evaluators and predefined statistic IDs. |
| Overpromising model parity | Scientifically invalid methods appear supported | Generated per-family/per-method capability matrix and typed unsupported status. |
| RNG drift | Cross-language results appear inconsistent | Caller-supplied draws first; version native RNG and export realized draws later. |
| Replicate failures hidden as NaN | Unreproducible or biased inference | Per-replicate statuses and aggregate failure thresholds. |
| BLAS/OpenMP collisions | Crashes or severe oversubscription | One artifact policy, symbol checks, runtime controls, and packaging CI. |
| Premature removal of R/pybind paths | Difficult rollback and behavior regressions | Dual backends for at least one release cycle. |
| Advanced-method scope explosion | Core migration never ships | Gate work by tiers and ship draws-in basic inference first. |
| ABI frozen too early | Permanent awkward contracts | Experimental version namespace until two host bindings and R exercise it. |
| Host object lifetime leaks | Use-after-free or memory leaks | Immutable copied metadata, explicit handle lifetime, documented buffer borrowing. |

## Effort and staffing estimate

The phases overlap, and model-family work parallelizes after the evaluator
contract stabilizes. Approximate marginal effort:

| Workstream | Estimate |
|---|---:|
| ABI/manifest and portable algebra | 2–4 engineer-weeks |
| Model-neutral evaluator plus one vertical slice | 6–10 engineer-weeks |
| Initial-family score/LR tests | 4–8 engineer-weeks |
| Score/LR interval parity | 4–8 engineer-weeks |
| Draws-in resampling ABI and executor | 8–14 engineer-weeks |
| Python C-ABI migration | 4–8 engineer-weeks |
| R shared-backend migration | 6–12 engineer-weeks |
| Native draw generation | 15–30 engineer-weeks |
| Native design protocol (Phase D; overlaps `CPPABI-701/702` by ~6–10) | 22–39 engineer-weeks |
| Advanced bootstrap/randomization/parametric variants | 15–30 engineer-weeks |

The **20–35 week practical first release** includes common-family score/LR
tests and intervals, caller-supplied bootstrap/randomization draws, common
summaries, shared fixtures, and an initial Python consumer. It assumes the
basic fit-kernel C ABI and binary packaging foundation proceed with it.

The **50–90 week broad-parity range** includes R migration, substantially more
model families, native draw generation, advanced bootstrap variants,
randomization CIs, and parametric LR bootstrap. It excludes full adaptive and
sequential workflow parity and excludes the ongoing cost of supporting every
language package.

At least one senior statistical-computing owner must review the evaluator,
null simulation, and resampling semantics. ABI and release engineering can be
shared with a systems/package engineer. Ecosystem bindings can proceed in
parallel only after the ABI has passed both R and Python use.

## Decision checkpoints

1. **After Phase 0:** Is the desired product Level K inference or full Level W
   workflow parity? Recommended answer: Level K inference **plus a native
   design handle** (Phase D), with R-package-backed solvers, custom
   extension classes, and reporting explicitly outside the native scope. Full
   Level W parity still needs its own plan.
2. **After the evaluator vertical slice:** Can all required model-specific R
   closures be represented without weakening inference semantics?
3. **After draws-in bootstrap/randomization:** Does observed use justify
   native design/RNG generation, or is host-supplied generation sufficient?
4. **After Python and R dual backends:** Is the ABI stable enough to promise
   compatibility to JVM/.NET/MATLAB/Stata consumers?
5. **Before each advanced method:** Is there both model capability and user
   demand sufficient to pay its testing and long-term maintenance cost?

## Definition of done for the first inference release

- `libedi_core` exposes a documented, versioned, exception-safe C ABI.
- The API manifest generates declarations, capability documentation, and
  fixture inventories with a drift-check mode.
- At least one continuous plus representative binary/count family supports
  native full/restricted fits, score/LR tests, and their CIs.
- Ordinary bootstrap and randomization accept caller-supplied draws and return
  replicate-level diagnostics.
- Percentile/basic/Wald summaries are portable; advanced methods are either
  supported explicitly or rejected explicitly.
- R, Python, and one additional language execute the same conformance corpus.
- Python retains its existing public function names and result dictionaries.
- Old and new R/Python backends agree under identical realized draws and remain
  selectable for one release cycle.
- Binary artifacts pass the supported OS/architecture packaging matrix with a
  documented BLAS/OpenMP policy.
- No inference call depends on an R/Python/managed callback from native worker
  threads.
- Capability documentation makes clear that fit support and inference support
  are separate claims.

## Final recommendation

Approve the migration as an **inference-engine program**, not as a wrapper
generation exercise. Start with the portable evaluator and score/LR vertical
slice, then ship caller-supplied resampling draws. Make Python and R consume
the same ABI before scaling to many languages. This sequence tests the real
contract, removes duplicated mathematical glue, and gives other ecosystems a
credible inference API without requiring an immediate rewrite of EDI's entire
R workflow layer.
