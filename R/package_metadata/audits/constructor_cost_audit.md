# `$new()` construction-cost audit (2026-12-15)

Owner request, 2026-12-15: "run an audit of `$new()` on each object to understand what it costs". This is a measurement
and report only. No package code was changed. Raw data next to this file: `constructor_cost_audit.csv` (per class x response type x n x formula), `constructor_cost_audit_breakdown.csv` (profiled subset) and `constructor_cost_audit_designs.csv`.

## Headline

- **A `$new()` costs about 14 ms of CPU** (median over 404 cells: 89 classes x 6 response types x n in {50, 1000} x
  formula in {`~ 1`, `~ .`}; IQR 11-17 ms; range 4-27 ms). That is in state 2, the working tree with the defunct stubs
  removed. With the stubs (state 1) it was about 2.7 ms more, about 16.5 ms.
- **Construction is most of a cheap call.** The median first `compute_estimate()` is 2-6 ms and the median Wald
  `compute_pval(procedure = edi_wald())` is 6-7 ms. So construction is **56%** of construct + estimate + Wald in
  state 2 (IQR 38-64%) and **about 61%** in state 1. In two thirds of the cells, `$new()` costs more than the estimate
  and the Wald p-value together. The exceptions are the classes whose fits take seconds (KK CLMM/GLMM, KK GEE).
- **The cost is a fixed per-object overhead, not a function of the class or of n.** It changes little between n = 50
  and n = 1000 (median 13 ms vs 15 ms) and between `~ 1` and `~ .` (12.8 vs 15 ms).
- **Where the time goes (state 2, 18 profiled cells, mean):**
  - the design's covariate pipeline, re-run on every construction: **36%**;
  - R6 object creation: **26%**;
  - the inference model matrix and formula work: **15%**;
  - the perfect-predictor check: 5%;
  - registry and design gates: 4%;
  - argument validation: 3%;
  - lazy-component installs: 3% (14% on the KK g-computation classes);
  - other: 7%.

  In state 1 the defunct stubs were a further **21%** of construction.

## Method and machine notes

**Fixtures.** The calibration study's own fixtures (`R/package_tests/calibration/calibration_study_common.R`):
`cal_study_gen_X()` (p = 5: three normals and two binary factors), `cal_study_potential_outcomes()` with
`cal_class_dgp()`'s DGP per class, and `cal_study_run_design()`, seeded with `cal_study_seed(rt, n, 1)`.

**Classes and designs.**
- **Discovery.** The classes come from the registry, `EDI:::applicable_inference_class_names_for_design()`, run on a
  `DesignFixedBernoulli` (the iid classes) and on a `DesignFixedBinaryMatch` (the classes applicable only to a matched
  design, i.e. the KK classes), for each of the six response types, with IVWC classes dropped.
- **Count.** That gives 89 distinct classes. `InferenceAllSimple*` classes appear under several response types.
- **Formula.** Every class gets `model_formula = ~ 1` and `~ .`, passed explicitly as the calibration harness does.
- **Design reuse.** Each cell constructs repeatedly on one design object, as the harness does within a replicate.

**Timing.**
- **CPU time, not wall clock.** The clock is process CPU time (`proc.time()` user + system). The machine was at
  100% on all 12 cores throughout (load average 33-47 from other work). A first attempt with `bench::mark()` wall
  clock gave 70-500 ms per `$new()` and multi-second Wald calls: scheduler waits, not work. It was discarded.
- **Repetitions.** `$new()` is timed in 7 batches of k calls each (k chosen so that a batch is at least about 40 ms).
  The median of the batch means is reported, and the minimum is in the CSV.
- **Estimate and Wald.** `compute_estimate()` (first call on a fresh object) and then `compute_pval(procedure =
  edi_wald())` on the same object are each timed once per fresh object, 3 times (once if they took more than 3 s), and
  the median is reported.
- **Resolution and noise.** CPU-time resolution is about 1 ms, so the estimate and Wald columns are coarse for the
  cheap classes. Even CPU time is inflated by cache and memory contention on a saturated machine. Treat absolute
  numbers as accurate to about +-30% and compare within a run.
- **Caps.** Every R process ran under `taskset -c 0,1 nice -n 10`, with OMP and BLAS at 2 threads.

**The two states, and what happened to each.**
- **State 1: the installed EDI with the defunct stubs.** It was measured in full in a first run (same scripts, 332
  cells, median `$new()` 13.0 ms CPU, construction share 64%). That run's raw CSV was lost when the session restarted.
  Before it could be re-run, the user's own reinstalls replaced the installed EDI (at 17:04, and again at about 18:17
  and 18:27) with builds of the working tree that **no longer contain the stubs**. So state 1 cannot be re-measured
  through `library(EDI)`.
- **How the stub cost was measured instead.** The pre-removal installer (`git show HEAD:` of
  `unified_api_defunct.R` and `unified_api_defunct_table.R`) was evaluated into an environment whose parent is the EDI
  namespace. Its `edi_install_defunct_procedure_methods()` was then run on 150 freshly built objects of each profiled
  class, in the same process. That gives 2.3-3.5 ms per object, median 2.7 ms.
- **State-1 columns are estimates.** The state-1 columns below are state 2 plus that 2.7 ms. This agrees with the
  first run's same-window pairs (n = 50 continuous classes: 10-15 ms with stubs, 6-9 ms without).
- **State 2: the working tree.** `pkgload::load_all("R/EDI", compile = FALSE)` was used for the per-class sweep at
  17:04-18:14 (stub files already deleted).
- **What the profiles ran on.** After that sweep, `R/EDI/src/EDI.so` became unloadable (an undefined symbol from a
  build in progress), so the profiles ran on the reinstalled package (installed 18:27, a stub-free build of the same
  tree).

**Profiling.**
- **Subset.** 18 cells: one class per response type (ContinOLS, IncidLogRegr, PropBetaRegr, CountPoisson,
  OrdinalPropOddsRegr, SurvivalCoxPHRegr), plus IncidExactFisher as a cheap non-model class, plus the 10 classes with
  the slowest state-1 `$new()` at n = 1000 `~ .`. ContinOLS is also profiled at n = 50 `~ 1`.
- **Sampling.** `Rprof(interval = 0.001)` (CPU-time sampling) ran over 300 constructions per cell.
- **Attribution.** Each sample is assigned to the first category whose functions appear anywhere on its stack, in
  this order:
  1. the design covariate re-pass (the anonymous call directly under `super$initialize`, which is
     `private$des_obj_priv_int$covariate_impute_if_necessary_and_then_create_model_matrix()`);
  2. the perfect-predictor check;
  3. registry and design gates;
  4. the inference model matrix and formula;
  5. checkmate and argument validation;
  6. the verb-wrapper installs;
  7. lazy-component installs;
  8. R6 itself (samples with no `initialize` frame);
  9. anything else.

**Scripts.** The scripts are in `$TMPDIR/ctor_audit/` (`audit.R`, `profile.R`, `stubcost.R`, `breakdown.R`,
`designs.R`).

## Per-class table

Times are CPU ms. "state 1 (est.)" = state 2 + 2.7 ms (see Method). The construction share is `$new()` / (`$new()` +
first `compute_estimate()` + Wald `compute_pval()`). A class with no Wald procedure (the exact tests, Newcombe,
PropKKGLMM, stereotype at `~ 1`, ...) refuses it; its Wald column is the time of the refusal (`wald_ok = FALSE` in the
CSV).

| Class | Response | Design | n | Formula | `$new()` state 1 (est.) | `$new()` state 2 | 1st `compute_estimate()` | Wald `compute_pval()` | Construction share (state 2) |
|---|---|---|---|---|---|---|---|---|---|
| AllSimpleAverageDiff | continuous | Bernoulli | 50 | `~.` | 10.2 | 7.5 | 0 | 2 | 79% |
| AllSimpleAverageDiff | continuous | Bernoulli | 50 | `~1` | 9.2 | 6.6 | 0 | 289 | 2% |
| AllSimpleAverageDiff | continuous | Bernoulli | 1000 | `~.` | 13.3 | 10.7 | 0 | 4 | 73% |
| AllSimpleAverageDiff | continuous | Bernoulli | 1000 | `~1` | 10.2 | 7.5 | 0 | 3 | 71% |
| AllSimpleMeanDiffPooledVar | continuous | Bernoulli | 50 | `~.` | 8.7 | 6.0 | 0 | 4 | 60% |
| AllSimpleMeanDiffPooledVar | continuous | Bernoulli | 50 | `~1` | 8.3 | 5.6 | 0 | 5 | 53% |
| AllSimpleMeanDiffPooledVar | continuous | Bernoulli | 1000 | `~.` | 10.5 | 7.8 | 0 | 3 | 72% |
| AllSimpleMeanDiffPooledVar | continuous | Bernoulli | 1000 | `~1` | 12.0 | 9.3 | 1 | 5 | 61% |
| AllSimpleWilcox | continuous | Bernoulli | 50 | `~.` | 8.5 | 5.8 | 0 | 3 | 66% |
| AllSimpleWilcox | continuous | Bernoulli | 50 | `~1` | 8.6 | 5.9 | 1 | 3 | 60% |
| AllSimpleWilcox | continuous | Bernoulli | 1000 | `~.` | 14.3 | 11.7 | 3 | 3 | 66% |
| AllSimpleWilcox | continuous | Bernoulli | 1000 | `~1` | 9.3 | 6.6 | 3 | 5 | 45% |
| BaiAdjustedTKK14 | continuous | BinaryMatch | 50 | `~.` | 11.7 | 9.0 | 0 | 6 | 60% |
| BaiAdjustedTKK14 | continuous | BinaryMatch | 50 | `~1` | 8.8 | 6.1 | 0 | 9 | 40% |
| BaiAdjustedTKK14 | continuous | BinaryMatch | 1000 | `~.` | 10.8 | 8.2 | 0 | 46 | 15% |
| BaiAdjustedTKK14 | continuous | BinaryMatch | 1000 | `~1` | 9.8 | 7.2 | 0 | 37 | 16% |
| BaiAdjustedTKK21 | continuous | BinaryMatch | 50 | `~.` | 11.0 | 8.3 | 0 | 6 | 58% |
| BaiAdjustedTKK21 | continuous | BinaryMatch | 50 | `~1` | 9.8 | 7.1 | 0 | 6 | 54% |
| BaiAdjustedTKK21 | continuous | BinaryMatch | 1000 | `~.` | 12.4 | 9.8 | 0 | 40 | 20% |
| BaiAdjustedTKK21 | continuous | BinaryMatch | 1000 | `~1` | 10.9 | 8.2 | 0 | 24 | 26% |
| ContinKKGLMM | continuous | BinaryMatch | 50 | `~.` | 12.4 | 9.8 | 2 | 4 | 62% |
| ContinKKGLMM | continuous | BinaryMatch | 50 | `~1` | 12.3 | 9.7 | 1 | 4 | 66% |
| ContinKKGLMM | continuous | BinaryMatch | 1000 | `~.` | 11.7 | 9.0 | 10 | 3 | 41% |
| ContinKKGLMM | continuous | BinaryMatch | 1000 | `~1` | 9.8 | 7.2 | 2 | 4 | 54% |
| ContinKKOLSOneLik | continuous | BinaryMatch | 50 | `~.` | 16.2 | 13.5 | 1 | 5 | 69% |
| ContinKKOLSOneLik | continuous | BinaryMatch | 50 | `~1` | 10.5 | 7.8 | 1 | 3 | 66% |
| ContinKKOLSOneLik | continuous | BinaryMatch | 1000 | `~.` | 13.9 | 11.2 | 1 | 4 | 69% |
| ContinKKOLSOneLik | continuous | BinaryMatch | 1000 | `~1` | 11.1 | 8.4 | 1 | 5 | 58% |
| ContinKKQuantileRegrOneLik | continuous | BinaryMatch | 50 | `~.` | 16.2 | 13.5 | 7 | 6 | 51% |
| ContinKKQuantileRegrOneLik | continuous | BinaryMatch | 50 | `~1` | 12.7 | 10.0 | 8 | 6 | 42% |
| ContinKKQuantileRegrOneLik | continuous | BinaryMatch | 1000 | `~.` | 15.3 | 12.7 | 3 | 3 | 68% |
| ContinKKQuantileRegrOneLik | continuous | BinaryMatch | 1000 | `~1` | 13.2 | 10.5 | 4 | 5 | 54% |
| ContinKKRobustRegrOneLik | continuous | BinaryMatch | 50 | `~.` | 19.3 | 16.7 | 7 | 6 | 56% |
| ContinKKRobustRegrOneLik | continuous | BinaryMatch | 50 | `~1` | 15.4 | 12.8 | 3 | 7 | 56% |
| ContinKKRobustRegrOneLik | continuous | BinaryMatch | 1000 | `~.` | 15.7 | 13.0 | 17 | 4 | 38% |
| ContinKKRobustRegrOneLik | continuous | BinaryMatch | 1000 | `~1` | 10.7 | 8.0 | 13 | 3 | 33% |
| ContinLin | continuous | Bernoulli | 50 | `~.` | 10.5 | 7.8 | 2 | 4 | 56% |
| ContinLin | continuous | Bernoulli | 50 | `~1` | 9.3 | 6.7 | 1 | 5 | 53% |
| ContinLin | continuous | Bernoulli | 1000 | `~.` | 15.9 | 13.2 | 2 | 7 | 60% |
| ContinLin | continuous | Bernoulli | 1000 | `~1` | 10.9 | 8.2 | 1 | 6 | 54% |
| ContinOLS | continuous | Bernoulli | 50 | `~.` | 10.7 | 8.0 | 1 | 5 | 57% |
| ContinOLS | continuous | Bernoulli | 50 | `~1` | 8.8 | 6.1 | 1 | 3 | 61% |
| ContinOLS | continuous | Bernoulli | 1000 | `~.` | 15.9 | 13.2 | 2 | 6 | 62% |
| ContinOLS | continuous | Bernoulli | 1000 | `~1` | 12.4 | 9.8 | 1 | 6 | 58% |
| ContinQuantileRegr | continuous | Bernoulli | 50 | `~.` | 9.7 | 7.0 | 5 | 4 | 44% |
| ContinQuantileRegr | continuous | Bernoulli | 50 | `~1` | 9.4 | 6.7 | 2 | 4 | 53% |
| ContinQuantileRegr | continuous | Bernoulli | 1000 | `~.` | 12.0 | 9.3 | 11 | 4 | 38% |
| ContinQuantileRegr | continuous | Bernoulli | 1000 | `~1` | 10.7 | 8.0 | 4 | 3 | 53% |
| ContinRobustRegr | continuous | Bernoulli | 50 | `~.` | 9.4 | 6.7 | 6 | 3 | 43% |
| ContinRobustRegr | continuous | Bernoulli | 50 | `~1` | 9.8 | 7.1 | 4 | 3 | 50% |
| ContinRobustRegr | continuous | Bernoulli | 1000 | `~.` | 10.9 | 8.2 | 49 | 3 | 14% |
| ContinRobustRegr | continuous | Bernoulli | 1000 | `~1` | 11.5 | 8.8 | 26 | 2 | 24% |
| AllSimpleAverageDiff | count | Bernoulli | 50 | `~.` | 19.2 | 16.5 | 0 | 8 | 67% |
| AllSimpleAverageDiff | count | Bernoulli | 50 | `~1` | 13.7 | 11.0 | 0 | 5 | 69% |
| AllSimpleAverageDiff | count | Bernoulli | 1000 | `~.` | 17.7 | 15.0 | 1 | 5 | 71% |
| AllSimpleAverageDiff | count | Bernoulli | 1000 | `~1` | 15.4 | 12.8 | 0 | 6 | 68% |
| AllSimpleMeanDiffPooledVar | count | Bernoulli | 50 | `~.` | 18.0 | 15.3 | 0 | 8 | 66% |
| AllSimpleMeanDiffPooledVar | count | Bernoulli | 50 | `~1` | 14.2 | 11.5 | 0 | 9 | 56% |
| AllSimpleMeanDiffPooledVar | count | Bernoulli | 1000 | `~.` | 17.7 | 15.0 | 0 | 7 | 68% |
| AllSimpleMeanDiffPooledVar | count | Bernoulli | 1000 | `~1` | 15.4 | 12.8 | 0 | 7 | 65% |
| AllSimpleWilcox | count | Bernoulli | 50 | `~.` | 14.7 | 12.0 | 2 | 10 | 50% |
| AllSimpleWilcox | count | Bernoulli | 50 | `~1` | 14.2 | 11.5 | 2 | 6 | 59% |
| AllSimpleWilcox | count | Bernoulli | 1000 | `~.` | 18.7 | 16.0 | 23 | 6 | 36% |
| AllSimpleWilcox | count | Bernoulli | 1000 | `~1` | 15.7 | 13.0 | 24 | 5 | 31% |
| CountHurdleNegBin | count | Bernoulli | 50 | `~.` | 19.3 | 16.7 | 49 | 12 | 22% |
| CountHurdleNegBin | count | Bernoulli | 50 | `~1` | 14.9 | 12.2 | 63 | 13 | 14% |
| CountHurdleNegBin | count | Bernoulli | 1000 | `~.` | 19.3 | 16.7 | 20 | 12 | 34% |
| CountHurdleNegBin | count | Bernoulli | 1000 | `~1` | 16.3 | 13.7 | 18 | 15 | 29% |
| CountHurdlePoisson | count | Bernoulli | 50 | `~.` | 20.0 | 17.3 | 16 | 13 | 37% |
| CountHurdlePoisson | count | Bernoulli | 50 | `~1` | 17.4 | 14.8 | 165 | 12 | 8% |
| CountHurdlePoisson | count | Bernoulli | 1000 | `~.` | 26.2 | 23.5 | 22 | 12 | 41% |
| CountHurdlePoisson | count | Bernoulli | 1000 | `~1` | 20.0 | 17.3 | 10 | 14 | 42% |
| CountKKCondPoissonOneLik | count | BinaryMatch | 50 | `~.` | 25.7 | 23.0 | 169 | 9 | 11% |
| CountKKCondPoissonOneLik | count | BinaryMatch | 50 | `~1` | 17.3 | 14.7 | 598 | 8 | 2% |
| CountKKCondPoissonOneLik | count | BinaryMatch | 1000 | `~.` | 25.7 | 23.0 | 3162 | 6 | 1% |
| CountKKCondPoissonOneLik | count | BinaryMatch | 1000 | `~1` | 24.3 | 21.7 | 1749 | 8 | 1% |
| CountKKGLMM | count | BinaryMatch | 50 | `~.` | 25.2 | 22.5 | 151 | 25 | 11% |
| CountKKGLMM | count | BinaryMatch | 50 | `~1` | 19.3 | 16.7 | 54 | 14 | 20% |
| CountKKGLMM | count | BinaryMatch | 1000 | `~.` | 23.7 | 21.0 | 2456 | 296 | 1% |
| CountKKGLMM | count | BinaryMatch | 1000 | `~1` | 20.3 | 17.7 | 954 | 90 | 2% |
| CountKKHurdlePoissonOneLik | count | BinaryMatch | 50 | `~.` | 22.7 | 20.0 | 71 | 5 | 21% |
| CountKKHurdlePoissonOneLik | count | BinaryMatch | 50 | `~1` | 19.7 | 17.0 | 28 | 10 | 31% |
| CountKKHurdlePoissonOneLik | count | BinaryMatch | 1000 | `~.` | 22.2 | 19.5 | 737 | 6 | 3% |
| CountKKHurdlePoissonOneLik | count | BinaryMatch | 1000 | `~1` | 20.0 | 17.3 | 567 | 7 | 3% |
| CountNegBin | count | Bernoulli | 50 | `~.` | 18.2 | 15.5 | 115 | 8 | 11% |
| CountNegBin | count | Bernoulli | 50 | `~1` | 14.7 | 12.0 | 3 | 7 | 55% |
| CountNegBin | count | Bernoulli | 1000 | `~.` | 23.2 | 20.5 | 6 | 10 | 56% |
| CountNegBin | count | Bernoulli | 1000 | `~1` | 20.3 | 17.7 | 5 | 10 | 54% |
| CountPoisson | count | Bernoulli | 50 | `~.` | 19.7 | 17.0 | 5 | 8 | 57% |
| CountPoisson | count | Bernoulli | 50 | `~1` | 20.3 | 17.7 | 3 | 9 | 60% |
| CountPoisson | count | Bernoulli | 1000 | `~.` | 18.7 | 16.0 | 4 | 9 | 55% |
| CountPoisson | count | Bernoulli | 1000 | `~1` | 16.7 | 14.0 | 4 | 8 | 54% |
| CountPoissonKKGEE | count | BinaryMatch | 50 | `~.` | 17.7 | 15.0 | 20 | 608 | 2% |
| CountPoissonKKGEE | count | BinaryMatch | 50 | `~1` | 18.0 | 15.3 | 3 | 184 | 8% |
| CountPoissonKKGEE | count | BinaryMatch | 1000 | `~.` | 20.2 | 17.5 | 42 | 24342 | 0% |
| CountPoissonKKGEE | count | BinaryMatch | 1000 | `~1` | 20.3 | 17.7 | 5 | 3041 | 1% |
| CountQuasiPoisson | count | Bernoulli | 50 | `~.` | 17.7 | 15.0 | 2 | 8 | 60% |
| CountQuasiPoisson | count | Bernoulli | 50 | `~1` | 16.2 | 13.5 | 2 | 10 | 53% |
| CountQuasiPoisson | count | Bernoulli | 1000 | `~.` | 19.7 | 17.0 | 2 | 7 | 65% |
| CountQuasiPoisson | count | Bernoulli | 1000 | `~1` | 17.2 | 14.5 | 2 | 9 | 57% |
| CountRobustPoisson | count | Bernoulli | 50 | `~.` | 17.0 | 14.3 | 3 | 9 | 54% |
| CountRobustPoisson | count | Bernoulli | 50 | `~1` | 15.7 | 13.0 | 1 | 14 | 46% |
| CountRobustPoisson | count | Bernoulli | 1000 | `~.` | 22.0 | 19.3 | 5 | 11 | 55% |
| CountRobustPoisson | count | Bernoulli | 1000 | `~1` | 17.2 | 14.5 | 1 | 8 | 62% |
| CountZeroInflatedNegBin | count | Bernoulli | 50 | `~.` | 21.0 | 18.3 | 14 | 17 | 37% |
| CountZeroInflatedNegBin | count | Bernoulli | 50 | `~1` | 19.7 | 17.0 | 18 | 11 | 37% |
| CountZeroInflatedNegBin | count | Bernoulli | 1000 | `~.` | 28.2 | 25.5 | 39 | 16 | 32% |
| CountZeroInflatedNegBin | count | Bernoulli | 1000 | `~1` | 19.7 | 17.0 | 11 | 11 | 44% |
| CountZeroInflatedPoisson | count | Bernoulli | 50 | `~.` | 24.2 | 21.5 | 16 | 12 | 43% |
| CountZeroInflatedPoisson | count | Bernoulli | 50 | `~1` | 17.7 | 15.0 | 27 | 14 | 27% |
| CountZeroInflatedPoisson | count | Bernoulli | 1000 | `~.` | 23.7 | 21.0 | 42 | 14 | 27% |
| CountZeroInflatedPoisson | count | Bernoulli | 1000 | `~1` | 20.7 | 18.0 | 17 | 11 | 39% |
| AllSimpleAverageDiff | incidence | Bernoulli | 50 | `~.` | 13.7 | 11.0 | 0 | 5 | 69% |
| AllSimpleAverageDiff | incidence | Bernoulli | 50 | `~1` | 12.7 | 10.0 | 0 | 5 | 67% |
| AllSimpleAverageDiff | incidence | Bernoulli | 1000 | `~.` | 22.7 | 20.0 | 0 | 8 | 71% |
| AllSimpleAverageDiff | incidence | Bernoulli | 1000 | `~1` | 24.7 | 22.0 | 1 | 8 | 71% |
| AllSimpleMeanDiffPooledVar | incidence | Bernoulli | 50 | `~.` | 14.3 | 11.6 | 0 | 7 | 62% |
| AllSimpleMeanDiffPooledVar | incidence | Bernoulli | 50 | `~1` | 12.9 | 10.2 | 0 | 7 | 59% |
| AllSimpleMeanDiffPooledVar | incidence | Bernoulli | 1000 | `~.` | 22.7 | 20.0 | 1 | 9 | 67% |
| AllSimpleMeanDiffPooledVar | incidence | Bernoulli | 1000 | `~1` | 18.0 | 15.3 | 0 | 9 | 63% |
| IncidBinomialIdentityRiskDiff | incidence | Bernoulli | 50 | `~.` | 15.1 | 12.4 | 5 | 15 | 38% |
| IncidBinomialIdentityRiskDiff | incidence | Bernoulli | 50 | `~1` | 10.4 | 7.8 | 73 | 43 | 6% |
| IncidBinomialIdentityRiskDiff | incidence | Bernoulli | 1000 | `~.` | 26.7 | 24.0 | 9 | 9 | 57% |
| IncidBinomialIdentityRiskDiff | incidence | Bernoulli | 1000 | `~1` | 19.7 | 17.0 | 3 | 8 | 61% |
| IncidCMH | incidence | Bernoulli | 50 | `~.` | 9.8 | 7.1 | 0 | 6 | 54% |
| IncidCMH | incidence | Bernoulli | 50 | `~1` | 9.1 | 6.4 | 0 | 8 | 45% |
| IncidCMH | incidence | Bernoulli | 1000 | `~.` | 23.0 | 20.3 | 1 | 150 | 12% |
| IncidCMH | incidence | Bernoulli | 1000 | `~1` | 20.3 | 17.7 | 0 | 161 | 10% |
| IncidExactBinomial | incidence | BinaryMatch | 50 | `~.` | 14.4 | 11.8 | 1 | 6 | 63% |
| IncidExactBinomial | incidence | BinaryMatch | 50 | `~1` | 14.3 | 11.7 | 0 | 10 | 54% |
| IncidExactBinomial | incidence | BinaryMatch | 1000 | `~.` | 18.7 | 16.0 | 1 | 6 | 70% |
| IncidExactBinomial | incidence | BinaryMatch | 1000 | `~1` | 15.4 | 12.8 | 0 | 7 | 65% |
| IncidExactFisher | incidence | BinaryMatch | 50 | `~.` | 11.8 | 9.1 | 2 | 6 | 53% |
| IncidExactFisher | incidence | BinaryMatch | 50 | `~1` | 12.7 | 10.0 | 10 | 4 | 42% |
| IncidExactFisher | incidence | BinaryMatch | 1000 | `~.` | 18.2 | 15.5 | 25 | 6 | 33% |
| IncidExactFisher | incidence | BinaryMatch | 1000 | `~1` | 13.7 | 11.0 | 20 | 5 | 31% |
| IncidExactZhang | incidence | Bernoulli | 50 | `~.` | 8.2 | 5.5 | 0 | 3 | 65% |
| IncidExactZhang | incidence | Bernoulli | 50 | `~1` | 8.1 | 5.4 | 0 | 3 | 64% |
| IncidExactZhang | incidence | Bernoulli | 1000 | `~.` | 15.7 | 13.0 | 0 | 5 | 72% |
| IncidExactZhang | incidence | Bernoulli | 1000 | `~1` | 13.5 | 10.8 | 0 | 5 | 68% |
| IncidExtendedRobins | incidence | BinaryMatch | 50 | `~.` | 17.0 | 14.3 | 1 | 5 | 70% |
| IncidExtendedRobins | incidence | BinaryMatch | 50 | `~1` | 14.3 | 11.7 | 1 | 6 | 62% |
| IncidExtendedRobins | incidence | BinaryMatch | 1000 | `~.` | 18.2 | 15.5 | 1 | 6 | 69% |
| IncidExtendedRobins | incidence | BinaryMatch | 1000 | `~1` | 17.7 | 15.0 | 1 | 6 | 68% |
| IncidGCompRiskDiff | incidence | Bernoulli | 50 | `~.` | 10.1 | 7.4 | 2 | 4 | 55% |
| IncidGCompRiskDiff | incidence | Bernoulli | 50 | `~1` | 10.3 | 7.6 | 1 | 4 | 60% |
| IncidGCompRiskDiff | incidence | Bernoulli | 1000 | `~.` | 22.7 | 20.0 | 6 | 8 | 59% |
| IncidGCompRiskDiff | incidence | Bernoulli | 1000 | `~1` | 20.7 | 18.0 | 3 | 7 | 64% |
| IncidGCompRiskRatio | incidence | Bernoulli | 50 | `~.` | 14.0 | 11.3 | 2 | 4 | 65% |
| IncidGCompRiskRatio | incidence | Bernoulli | 50 | `~1` | 10.7 | 8.0 | 1 | 8 | 47% |
| IncidGCompRiskRatio | incidence | Bernoulli | 1000 | `~.` | 19.3 | 16.7 | 5 | 8 | 56% |
| IncidGCompRiskRatio | incidence | Bernoulli | 1000 | `~1` | 16.7 | 14.0 | 2 | 8 | 58% |
| IncidKKCondLogitGLMMOneLik | incidence | BinaryMatch | 50 | `~.` | 21.0 | 18.3 | 3 | 79 | 18% |
| IncidKKCondLogitGLMMOneLik | incidence | BinaryMatch | 50 | `~1` | 18.7 | 16.0 | 2 | 6 | 67% |
| IncidKKCondLogitGLMMOneLik | incidence | BinaryMatch | 1000 | `~.` | 26.0 | 23.3 | 4 | 8 | 66% |
| IncidKKCondLogitGLMMOneLik | incidence | BinaryMatch | 1000 | `~1` | 20.7 | 18.0 | 3 | 7 | 64% |
| IncidKKCondLogitOneLik | incidence | BinaryMatch | 50 | `~.` | 18.3 | 15.7 | 3 | 7 | 61% |
| IncidKKCondLogitOneLik | incidence | BinaryMatch | 50 | `~1` | 14.7 | 12.0 | 2 | 7 | 57% |
| IncidKKCondLogitOneLik | incidence | BinaryMatch | 1000 | `~.` | 24.7 | 22.0 | 4 | 6 | 69% |
| IncidKKCondLogitOneLik | incidence | BinaryMatch | 1000 | `~1` | 20.0 | 17.3 | 2 | 6 | 68% |
| IncidKKGCompRiskDiff | incidence | BinaryMatch | 50 | `~.` | 20.7 | 18.0 | 3 | 7 | 64% |
| IncidKKGCompRiskDiff | incidence | BinaryMatch | 50 | `~1` | 16.7 | 14.0 | 2 | 11 | 52% |
| IncidKKGCompRiskDiff | incidence | BinaryMatch | 1000 | `~.` | 27.7 | 25.0 | 6 | 6 | 68% |
| IncidKKGCompRiskDiff | incidence | BinaryMatch | 1000 | `~1` | 22.7 | 20.0 | 4 | 18 | 48% |
| IncidKKGCompRiskRatio | incidence | BinaryMatch | 50 | `~.` | 25.7 | 23.0 | 4 | 8 | 66% |
| IncidKKGCompRiskRatio | incidence | BinaryMatch | 50 | `~1` | 21.7 | 19.0 | 2 | 7 | 68% |
| IncidKKGCompRiskRatio | incidence | BinaryMatch | 1000 | `~.` | 23.7 | 21.0 | 6 | 5 | 66% |
| IncidKKGCompRiskRatio | incidence | BinaryMatch | 1000 | `~1` | 24.0 | 21.3 | 3 | 6 | 70% |
| IncidKKGEE | incidence | BinaryMatch | 50 | `~.` | 21.0 | 18.3 | 21 | 5 | 41% |
| IncidKKGEE | incidence | BinaryMatch | 50 | `~1` | 17.3 | 14.7 | 3 | 7 | 60% |
| IncidKKGEE | incidence | BinaryMatch | 1000 | `~.` | 20.7 | 18.0 | 42 | 7 | 27% |
| IncidKKGEE | incidence | BinaryMatch | 1000 | `~1` | 18.3 | 15.7 | 4 | 6 | 61% |
| IncidKKModifiedPoisson | incidence | BinaryMatch | 50 | `~.` | 21.0 | 18.3 | 3 | 6 | 67% |
| IncidKKModifiedPoisson | incidence | BinaryMatch | 50 | `~1` | 20.2 | 17.5 | 1 | 6 | 71% |
| IncidKKModifiedPoisson | incidence | BinaryMatch | 1000 | `~.` | 20.3 | 17.7 | 5 | 8 | 58% |
| IncidKKModifiedPoisson | incidence | BinaryMatch | 1000 | `~1` | 20.3 | 17.7 | 2 | 7 | 66% |
| IncidKKNewcombeRiskDiff | incidence | BinaryMatch | 50 | `~.` | 20.3 | 17.7 | 0 | 5 | 78% |
| IncidKKNewcombeRiskDiff | incidence | BinaryMatch | 50 | `~1` | 17.2 | 14.5 | 0 | 9 | 62% |
| IncidKKNewcombeRiskDiff | incidence | BinaryMatch | 1000 | `~.` | 22.3 | 19.7 | 0 | 6 | 77% |
| IncidKKNewcombeRiskDiff | incidence | BinaryMatch | 1000 | `~1` | 16.7 | 14.0 | 0 | 7 | 67% |
| IncidLogBinomial | incidence | Bernoulli | 50 | `~.` | 15.7 | 13.0 | 4 | 8 | 52% |
| IncidLogBinomial | incidence | Bernoulli | 50 | `~1` | 11.7 | 9.0 | 1 | 4 | 64% |
| IncidLogBinomial | incidence | Bernoulli | 1000 | `~.` | 20.7 | 18.0 | 9 | 7 | 53% |
| IncidLogBinomial | incidence | Bernoulli | 1000 | `~1` | 17.0 | 14.3 | 5 | 7 | 54% |
| IncidLogRegr | incidence | Bernoulli | 50 | `~.` | 12.7 | 10.0 | 2 | 5 | 59% |
| IncidLogRegr | incidence | Bernoulli | 50 | `~1` | 15.4 | 12.8 | 2 | 6 | 61% |
| IncidLogRegr | incidence | Bernoulli | 1000 | `~.` | 21.7 | 19.0 | 3 | 8 | 63% |
| IncidLogRegr | incidence | Bernoulli | 1000 | `~1` | 17.0 | 14.3 | 3 | 8 | 57% |
| IncidMiettinenNurminenRiskDiff | incidence | Bernoulli | 50 | `~.` | 14.2 | 11.5 | 0 | 4 | 74% |
| IncidMiettinenNurminenRiskDiff | incidence | Bernoulli | 50 | `~1` | 10.2 | 7.5 | 0 | 22 | 25% |
| IncidMiettinenNurminenRiskDiff | incidence | Bernoulli | 1000 | `~.` | 17.3 | 14.7 | 0 | 6 | 71% |
| IncidMiettinenNurminenRiskDiff | incidence | Bernoulli | 1000 | `~1` | 18.9 | 16.2 | 0 | 5 | 76% |
| IncidModifiedPoisson | incidence | Bernoulli | 50 | `~.` | 12.4 | 9.8 | 2 | 6 | 55% |
| IncidModifiedPoisson | incidence | Bernoulli | 50 | `~1` | 12.3 | 9.7 | 2 | 5 | 58% |
| IncidModifiedPoisson | incidence | Bernoulli | 1000 | `~.` | 21.3 | 18.7 | 3 | 8 | 63% |
| IncidModifiedPoisson | incidence | Bernoulli | 1000 | `~1` | 17.7 | 15.0 | 2 | 10 | 56% |
| IncidNewcombeRiskDiff | incidence | Bernoulli | 50 | `~.` | 12.1 | 9.4 | 0 | 3 | 76% |
| IncidNewcombeRiskDiff | incidence | Bernoulli | 50 | `~1` | 8.4 | 5.8 | 0 | 3 | 66% |
| IncidNewcombeRiskDiff | incidence | Bernoulli | 1000 | `~.` | 16.7 | 14.0 | 0 | 4 | 78% |
| IncidNewcombeRiskDiff | incidence | Bernoulli | 1000 | `~1` | 16.4 | 13.8 | 0 | 5 | 73% |
| IncidProbitRegr | incidence | Bernoulli | 50 | `~.` | 15.9 | 13.2 | 2 | 7 | 60% |
| IncidProbitRegr | incidence | Bernoulli | 50 | `~1` | 11.4 | 8.8 | 2 | 4 | 59% |
| IncidProbitRegr | incidence | Bernoulli | 1000 | `~.` | 25.7 | 23.0 | 3 | 9 | 66% |
| IncidProbitRegr | incidence | Bernoulli | 1000 | `~1` | 21.3 | 18.7 | 3 | 9 | 61% |
| IncidRiskDiff | incidence | Bernoulli | 50 | `~.` | 11.7 | 9.0 | 1 | 4 | 64% |
| IncidRiskDiff | incidence | Bernoulli | 50 | `~1` | 11.3 | 8.6 | 1 | 8 | 49% |
| IncidRiskDiff | incidence | Bernoulli | 1000 | `~.` | 18.7 | 16.0 | 2 | 8 | 62% |
| IncidRiskDiff | incidence | Bernoulli | 1000 | `~1` | 16.3 | 13.7 | 2 | 9 | 55% |
| IncidWald | incidence | Bernoulli | 50 | `~.` | 11.7 | 9.0 | 1 | 6 | 56% |
| IncidWald | incidence | Bernoulli | 50 | `~1` | 10.7 | 8.0 | 0 | 5 | 62% |
| IncidWald | incidence | Bernoulli | 1000 | `~.` | 20.3 | 17.7 | 1 | 7 | 69% |
| IncidWald | incidence | Bernoulli | 1000 | `~1` | 17.0 | 14.3 | 0 | 6 | 70% |
| AllSimpleAverageDiff | ordinal | Bernoulli | 50 | `~.` | 14.3 | 11.7 | 0 | 5 | 70% |
| AllSimpleAverageDiff | ordinal | Bernoulli | 50 | `~1` | 13.1 | 10.4 | 0 | 4 | 72% |
| AllSimpleAverageDiff | ordinal | Bernoulli | 1000 | `~.` | 17.7 | 15.0 | 1 | 7 | 65% |
| AllSimpleAverageDiff | ordinal | Bernoulli | 1000 | `~1` | 15.3 | 12.7 | 0 | 5 | 72% |
| AllSimpleMeanDiffPooledVar | ordinal | Bernoulli | 50 | `~.` | 14.2 | 11.5 | 0 | 7 | 62% |
| AllSimpleMeanDiffPooledVar | ordinal | Bernoulli | 50 | `~1` | 12.3 | 9.7 | 0 | 7 | 58% |
| AllSimpleMeanDiffPooledVar | ordinal | Bernoulli | 1000 | `~.` | 16.9 | 14.2 | 1 | 7 | 64% |
| AllSimpleMeanDiffPooledVar | ordinal | Bernoulli | 1000 | `~1` | 16.3 | 13.7 | 1 | 6 | 66% |
| AllSimpleWilcox | ordinal | Bernoulli | 50 | `~.` | 13.7 | 11.0 | 2 | 7 | 55% |
| AllSimpleWilcox | ordinal | Bernoulli | 50 | `~1` | 13.7 | 11.0 | 2 | 6 | 58% |
| AllSimpleWilcox | ordinal | Bernoulli | 1000 | `~.` | 21.2 | 18.5 | 21 | 13 | 35% |
| AllSimpleWilcox | ordinal | Bernoulli | 1000 | `~1` | 19.3 | 16.7 | 21 | 8 | 36% |
| OrdinalAdjCatLogitRegr | ordinal | Bernoulli | 50 | `~.` | 19.3 | 16.7 | 3 | 9 | 58% |
| OrdinalAdjCatLogitRegr | ordinal | Bernoulli | 50 | `~1` | 14.9 | 12.2 | 3 | 7 | 55% |
| OrdinalAdjCatLogitRegr | ordinal | Bernoulli | 1000 | `~.` | 21.0 | 18.3 | 12 | 7 | 49% |
| OrdinalAdjCatLogitRegr | ordinal | Bernoulli | 1000 | `~1` | 21.2 | 18.5 | 5 | 7 | 61% |
| OrdinalCauchitRegr | ordinal | Bernoulli | 50 | `~.` | 18.7 | 16.0 | 4 | 5 | 64% |
| OrdinalCauchitRegr | ordinal | Bernoulli | 50 | `~1` | 16.2 | 13.5 | 4 | 8 | 53% |
| OrdinalCauchitRegr | ordinal | Bernoulli | 1000 | `~.` | 21.0 | 18.3 | 12 | 7 | 49% |
| OrdinalCauchitRegr | ordinal | Bernoulli | 1000 | `~1` | 18.4 | 15.8 | 7 | 6 | 55% |
| OrdinalCloglogRegr | ordinal | Bernoulli | 50 | `~.` | 18.7 | 16.0 | 8 | 8 | 50% |
| OrdinalCloglogRegr | ordinal | Bernoulli | 50 | `~1` | 15.0 | 12.3 | 37 | 6 | 22% |
| OrdinalCloglogRegr | ordinal | Bernoulli | 1000 | `~.` | 19.0 | 16.3 | 41 | 5 | 26% |
| OrdinalCloglogRegr | ordinal | Bernoulli | 1000 | `~1` | 19.3 | 16.7 | 31 | 6 | 31% |
| OrdinalContRatioRegr | ordinal | Bernoulli | 50 | `~.` | 21.7 | 19.0 | 4 | 18 | 46% |
| OrdinalContRatioRegr | ordinal | Bernoulli | 50 | `~1` | 16.4 | 13.8 | 2 | 9 | 56% |
| OrdinalContRatioRegr | ordinal | Bernoulli | 1000 | `~.` | 19.0 | 16.3 | 6 | 7 | 56% |
| OrdinalContRatioRegr | ordinal | Bernoulli | 1000 | `~1` | 17.0 | 14.3 | 2 | 8 | 59% |
| OrdinalGCompMeanDiff | ordinal | Bernoulli | 50 | `~.` | 17.0 | 14.3 | 3 | 6 | 61% |
| OrdinalGCompMeanDiff | ordinal | Bernoulli | 50 | `~1` | 13.7 | 11.0 | 1 | 58 | 16% |
| OrdinalGCompMeanDiff | ordinal | Bernoulli | 1000 | `~.` | 17.0 | 14.3 | 9 | 6 | 49% |
| OrdinalGCompMeanDiff | ordinal | Bernoulli | 1000 | `~1` | 16.0 | 13.3 | 9 | 5 | 49% |
| OrdinalJonckheereTerpstraTest | ordinal | Bernoulli | 50 | `~.` | 21.0 | 18.3 | 1 | 10 | 62% |
| OrdinalJonckheereTerpstraTest | ordinal | Bernoulli | 50 | `~1` | 15.2 | 12.5 | 0 | 36 | 26% |
| OrdinalJonckheereTerpstraTest | ordinal | Bernoulli | 1000 | `~.` | 18.7 | 16.0 | 1 | 5 | 73% |
| OrdinalJonckheereTerpstraTest | ordinal | Bernoulli | 1000 | `~1` | 15.7 | 13.0 | 0 | 5 | 72% |
| OrdinalKKCLMM | ordinal | BinaryMatch | 50 | `~.` | 16.0 | 13.3 | 140 | 5 | 8% |
| OrdinalKKCLMM | ordinal | BinaryMatch | 50 | `~1` | 17.3 | 14.7 | 92 | 7 | 13% |
| OrdinalKKCLMM | ordinal | BinaryMatch | 1000 | `~.` | 14.9 | 12.2 | 1435 | 5 | 1% |
| OrdinalKKCLMM | ordinal | BinaryMatch | 1000 | `~1` | 23.3 | 20.7 | 911 | 4 | 2% |
| OrdinalKKCLMMCauchit | ordinal | BinaryMatch | 50 | `~.` | 17.9 | 15.2 | 194 | 7 | 7% |
| OrdinalKKCLMMCauchit | ordinal | BinaryMatch | 50 | `~1` | 15.7 | 13.0 | 53 | 7 | 18% |
| OrdinalKKCLMMCauchit | ordinal | BinaryMatch | 1000 | `~.` | 13.9 | 11.2 | 2077 | 3 | 0% |
| OrdinalKKCLMMCauchit | ordinal | BinaryMatch | 1000 | `~1` | 13.4 | 10.8 | 724 | 5 | 2% |
| OrdinalKKCLMMCloglog | ordinal | BinaryMatch | 50 | `~.` | 19.7 | 17.0 | 259 | 6 | 6% |
| OrdinalKKCLMMCloglog | ordinal | BinaryMatch | 50 | `~1` | 16.2 | 13.5 | 157 | 7 | 8% |
| OrdinalKKCLMMCloglog | ordinal | BinaryMatch | 1000 | `~.` | 11.7 | 9.0 | 3174 | 4 | 0% |
| OrdinalKKCLMMCloglog | ordinal | BinaryMatch | 1000 | `~1` | 11.5 | 8.8 | 1278 | 3 | 1% |
| OrdinalKKCLMMProbit | ordinal | BinaryMatch | 50 | `~.` | 15.3 | 12.7 | 161 | 10 | 7% |
| OrdinalKKCLMMProbit | ordinal | BinaryMatch | 50 | `~1` | 15.7 | 13.0 | 75 | 6 | 14% |
| OrdinalKKCLMMProbit | ordinal | BinaryMatch | 1000 | `~.` | 11.7 | 9.0 | 1924 | 3 | 0% |
| OrdinalKKCLMMProbit | ordinal | BinaryMatch | 1000 | `~1` | 13.9 | 11.2 | 944 | 3 | 1% |
| OrdinalKKCondAdjCatLogitRegr | ordinal | BinaryMatch | 50 | `~.` | 18.2 | 15.5 | 6 | 4 | 61% |
| OrdinalKKCondAdjCatLogitRegr | ordinal | BinaryMatch | 50 | `~1` | 17.7 | 15.0 | 8 | 5 | 54% |
| OrdinalKKCondAdjCatLogitRegr | ordinal | BinaryMatch | 1000 | `~.` | 17.7 | 15.0 | 58 | 5 | 19% |
| OrdinalKKCondAdjCatLogitRegr | ordinal | BinaryMatch | 1000 | `~1` | 12.5 | 9.8 | 46 | 3 | 17% |
| OrdinalKKGEE | ordinal | BinaryMatch | 50 | `~.` | 17.9 | 15.2 | 115 | 6 | 11% |
| OrdinalKKGEE | ordinal | BinaryMatch | 50 | `~1` | 15.9 | 13.2 | 67 | 6 | 15% |
| OrdinalKKGEE | ordinal | BinaryMatch | 1000 | `~.` | 18.7 | 16.0 | 711 | 5 | 2% |
| OrdinalKKGEE | ordinal | BinaryMatch | 1000 | `~1` | 15.7 | 13.0 | 609 | 5 | 2% |
| OrdinalKKGLMM | ordinal | BinaryMatch | 50 | `~.` | 22.0 | 19.3 | 260 | 9 | 7% |
| OrdinalKKGLMM | ordinal | BinaryMatch | 50 | `~1` | 18.2 | 15.5 | 143 | 5 | 10% |
| OrdinalKKGLMM | ordinal | BinaryMatch | 1000 | `~.` | 20.3 | 17.7 | 5266 | 7 | 0% |
| OrdinalKKGLMM | ordinal | BinaryMatch | 1000 | `~1` | 16.3 | 13.7 | 1021 | 6 | 1% |
| OrdinalOrderedProbitRegr | ordinal | Bernoulli | 50 | `~.` | 19.4 | 16.8 | 4 | 6 | 63% |
| OrdinalOrderedProbitRegr | ordinal | Bernoulli | 50 | `~1` | 25.2 | 22.5 | 4 | 7 | 67% |
| OrdinalOrderedProbitRegr | ordinal | Bernoulli | 1000 | `~.` | 19.3 | 16.7 | 14 | 6 | 46% |
| OrdinalOrderedProbitRegr | ordinal | Bernoulli | 1000 | `~1` | 17.3 | 14.7 | 5 | 5 | 60% |
| OrdinalPairedSignTest | ordinal | BinaryMatch | 50 | `~.` | 17.7 | 15.0 | 0 | 6 | 71% |
| OrdinalPairedSignTest | ordinal | BinaryMatch | 50 | `~1` | 14.7 | 12.0 | 0 | 9 | 57% |
| OrdinalPairedSignTest | ordinal | BinaryMatch | 1000 | `~.` | 19.0 | 16.3 | 1 | 5 | 73% |
| OrdinalPairedSignTest | ordinal | BinaryMatch | 1000 | `~1` | 16.7 | 14.0 | 0 | 5 | 74% |
| OrdinalPartialProportionalOddsRegr | ordinal | Bernoulli | 50 | `~.` | 15.3 | 12.7 | 3 | 9 | 51% |
| OrdinalPartialProportionalOddsRegr | ordinal | Bernoulli | 50 | `~1` | 13.7 | 11.0 | 2 | 5 | 61% |
| OrdinalPartialProportionalOddsRegr | ordinal | Bernoulli | 1000 | `~.` | 17.7 | 15.0 | 6 | 5 | 58% |
| OrdinalPartialProportionalOddsRegr | ordinal | Bernoulli | 1000 | `~1` | 14.7 | 12.0 | 10 | 5 | 44% |
| OrdinalPropOddsRegr | ordinal | Bernoulli | 50 | `~.` | 17.4 | 14.8 | 5 | 8 | 53% |
| OrdinalPropOddsRegr | ordinal | Bernoulli | 50 | `~1` | 16.2 | 13.5 | 3 | 6 | 60% |
| OrdinalPropOddsRegr | ordinal | Bernoulli | 1000 | `~.` | 18.0 | 15.3 | 8 | 5 | 54% |
| OrdinalPropOddsRegr | ordinal | Bernoulli | 1000 | `~1` | 19.0 | 16.3 | 12 | 7 | 46% |
| OrdinalRidit | ordinal | Bernoulli | 50 | `~.` | 15.2 | 12.5 | 1 | 7 | 61% |
| OrdinalRidit | ordinal | Bernoulli | 50 | `~1` | 13.4 | 10.8 | 0 | 7 | 61% |
| OrdinalRidit | ordinal | Bernoulli | 1000 | `~.` | 13.1 | 10.4 | 1 | 5 | 63% |
| OrdinalRidit | ordinal | Bernoulli | 1000 | `~1` | 12.9 | 10.2 | 1 | 4 | 67% |
| OrdinalStereotypeLogitRegr | ordinal | Bernoulli | 50 | `~.` | 18.0 | 15.3 | 151 | 6 | 9% |
| OrdinalStereotypeLogitRegr | ordinal | Bernoulli | 50 | `~1` | 15.4 | 12.8 | 2 | 15 | 43% |
| OrdinalStereotypeLogitRegr | ordinal | Bernoulli | 1000 | `~.` | 13.9 | 11.2 | 143 | 5 | 7% |
| OrdinalStereotypeLogitRegr | ordinal | Bernoulli | 1000 | `~1` | 12.4 | 9.8 | 1 | 5 | 62% |
| AllSimpleAverageDiff | proportion | Bernoulli | 50 | `~.` | 16.3 | 13.7 | 1 | 11 | 53% |
| AllSimpleAverageDiff | proportion | Bernoulli | 50 | `~1` | 18.7 | 16.0 | 0 | 7 | 70% |
| AllSimpleAverageDiff | proportion | Bernoulli | 1000 | `~.` | 26.7 | 24.0 | 0 | 8 | 75% |
| AllSimpleAverageDiff | proportion | Bernoulli | 1000 | `~1` | 25.7 | 23.0 | 0 | 11 | 68% |
| AllSimpleMeanDiffPooledVar | proportion | Bernoulli | 50 | `~.` | 17.7 | 15.0 | 0 | 8 | 65% |
| AllSimpleMeanDiffPooledVar | proportion | Bernoulli | 50 | `~1` | 16.7 | 14.0 | 1 | 7 | 64% |
| AllSimpleMeanDiffPooledVar | proportion | Bernoulli | 1000 | `~.` | 29.2 | 26.5 | 1 | 10 | 71% |
| AllSimpleMeanDiffPooledVar | proportion | Bernoulli | 1000 | `~1` | 22.7 | 20.0 | 1 | 15 | 56% |
| AllSimpleWilcox | proportion | Bernoulli | 50 | `~.` | 15.7 | 13.0 | 1 | 9 | 56% |
| AllSimpleWilcox | proportion | Bernoulli | 50 | `~1` | 14.7 | 12.0 | 1 | 10 | 52% |
| AllSimpleWilcox | proportion | Bernoulli | 1000 | `~.` | 24.3 | 21.7 | 22 | 8 | 42% |
| AllSimpleWilcox | proportion | Bernoulli | 1000 | `~1` | 23.3 | 20.7 | 22 | 9 | 40% |
| PropBetaRegr | proportion | Bernoulli | 50 | `~.` | 18.7 | 16.0 | 2 | 11 | 55% |
| PropBetaRegr | proportion | Bernoulli | 50 | `~1` | 18.2 | 15.5 | 3 | 10 | 54% |
| PropBetaRegr | proportion | Bernoulli | 1000 | `~.` | 24.7 | 22.0 | 7 | 8 | 60% |
| PropBetaRegr | proportion | Bernoulli | 1000 | `~1` | 26.0 | 23.3 | 6 | 13 | 55% |
| PropFractionalLogit | proportion | Bernoulli | 50 | `~.` | 20.7 | 18.0 | 3 | 11 | 56% |
| PropFractionalLogit | proportion | Bernoulli | 50 | `~1` | 19.7 | 17.0 | 2 | 12 | 55% |
| PropFractionalLogit | proportion | Bernoulli | 1000 | `~.` | 23.3 | 20.7 | 6 | 11 | 55% |
| PropFractionalLogit | proportion | Bernoulli | 1000 | `~1` | 24.2 | 21.5 | 3 | 10 | 62% |
| PropGCompMeanDiff | proportion | Bernoulli | 50 | `~.` | 21.0 | 18.3 | 4 | 10 | 57% |
| PropGCompMeanDiff | proportion | Bernoulli | 50 | `~1` | 19.0 | 16.3 | 2 | 12 | 54% |
| PropGCompMeanDiff | proportion | Bernoulli | 1000 | `~.` | 26.7 | 24.0 | 8 | 13 | 53% |
| PropGCompMeanDiff | proportion | Bernoulli | 1000 | `~1` | 23.7 | 21.0 | 3 | 9 | 64% |
| PropKKGEE | proportion | BinaryMatch | 50 | `~.` | 19.3 | 16.7 | 15 | 5 | 46% |
| PropKKGEE | proportion | BinaryMatch | 50 | `~1` | 15.4 | 12.8 | 3 | 6 | 59% |
| PropKKGEE | proportion | BinaryMatch | 1000 | `~.` | 22.0 | 19.3 | 43 | 6 | 28% |
| PropKKGEE | proportion | BinaryMatch | 1000 | `~1` | 17.0 | 14.3 | 5 | 5 | 59% |
| PropKKGLMM | proportion | BinaryMatch | 50 | `~.` | 20.7 | 18.0 | 10 | 31 | 30% |
| PropKKGLMM | proportion | BinaryMatch | 50 | `~1` | 20.7 | 18.0 | 8 | 21 | 38% |
| PropKKGLMM | proportion | BinaryMatch | 1000 | `~.` | 23.3 | 20.7 | 161 | 317 | 4% |
| PropKKGLMM | proportion | BinaryMatch | 1000 | `~1` | 21.0 | 18.3 | 123 | 239 | 5% |
| PropKKQuantileRegrOneLik | proportion | BinaryMatch | 50 | `~.` | 23.0 | 20.3 | 7 | 6 | 61% |
| PropKKQuantileRegrOneLik | proportion | BinaryMatch | 50 | `~1` | 18.7 | 16.0 | 5 | 6 | 59% |
| PropKKQuantileRegrOneLik | proportion | BinaryMatch | 1000 | `~.` | 19.2 | 16.5 | 6 | 5 | 60% |
| PropKKQuantileRegrOneLik | proportion | BinaryMatch | 1000 | `~1` | 18.3 | 15.7 | 5 | 6 | 59% |
| PropQuantileRegr | proportion | Bernoulli | 50 | `~.` | 18.7 | 16.0 | 8 | 6 | 53% |
| PropQuantileRegr | proportion | Bernoulli | 50 | `~1` | 16.7 | 14.0 | 5 | 8 | 52% |
| PropQuantileRegr | proportion | Bernoulli | 1000 | `~.` | 22.2 | 19.5 | 28 | 10 | 34% |
| PropQuantileRegr | proportion | Bernoulli | 1000 | `~1` | 20.0 | 17.3 | 12 | 7 | 48% |
| PropZeroOneInflatedBetaRegr | proportion | Bernoulli | 50 | `~.` | 20.7 | 18.0 | 8 | 9 | 51% |
| PropZeroOneInflatedBetaRegr | proportion | Bernoulli | 50 | `~1` | 17.3 | 14.7 | 4 | 6 | 60% |
| PropZeroOneInflatedBetaRegr | proportion | Bernoulli | 1000 | `~.` | 25.2 | 22.5 | 20 | 10 | 43% |
| PropZeroOneInflatedBetaRegr | proportion | Bernoulli | 1000 | `~1` | 21.7 | 19.0 | 8 | 8 | 54% |
| AllSimpleAverageDiff | survival | Bernoulli | 50 | `~.` | 14.7 | 12.0 | 0 | 6 | 67% |
| AllSimpleAverageDiff | survival | Bernoulli | 50 | `~1` | 14.7 | 12.0 | 0 | 6 | 67% |
| AllSimpleAverageDiff | survival | Bernoulli | 1000 | `~.` | 13.3 | 10.6 | 0 | 6 | 64% |
| AllSimpleAverageDiff | survival | Bernoulli | 1000 | `~1` | 11.7 | 9.0 | 0 | 5 | 64% |
| SurvivalCoxPHRegr | survival | Bernoulli | 50 | `~.` | 17.3 | 14.7 | 2 | 8 | 60% |
| SurvivalCoxPHRegr | survival | Bernoulli | 50 | `~1` | 15.9 | 13.2 | 1 | 6 | 65% |
| SurvivalCoxPHRegr | survival | Bernoulli | 1000 | `~.` | 14.5 | 11.8 | 3 | 6 | 57% |
| SurvivalCoxPHRegr | survival | Bernoulli | 1000 | `~1` | 16.3 | 13.7 | 1 | 4 | 73% |
| SurvivalDepCensTransformRegr | survival | Bernoulli | 50 | `~.` | 17.7 | 15.0 | 29 | 7 | 29% |
| SurvivalDepCensTransformRegr | survival | Bernoulli | 50 | `~1` | 15.2 | 12.5 | 13 | 10 | 35% |
| SurvivalDepCensTransformRegr | survival | Bernoulli | 1000 | `~.` | 16.9 | 14.2 | 101 | 6 | 12% |
| SurvivalDepCensTransformRegr | survival | Bernoulli | 1000 | `~1` | 14.2 | 11.5 | 60 | 6 | 15% |
| SurvivalGehanWilcox | survival | Bernoulli | 50 | `~.` | 14.7 | 12.0 | 0 | 6 | 67% |
| SurvivalGehanWilcox | survival | Bernoulli | 50 | `~1` | 12.9 | 10.2 | 0 | 8 | 56% |
| SurvivalGehanWilcox | survival | Bernoulli | 1000 | `~.` | 12.8 | 10.2 | 0 | 3 | 77% |
| SurvivalGehanWilcox | survival | Bernoulli | 1000 | `~1` | 12.2 | 9.5 | 0 | 3 | 76% |
| SurvivalGLMMWeibullFrailtyLoggammaOneLik | survival | BinaryMatch | 50 | `~.` | 15.9 | 13.2 | 4 | 4 | 62% |
| SurvivalGLMMWeibullFrailtyLoggammaOneLik | survival | BinaryMatch | 50 | `~1` | 11.9 | 9.2 | 14 | 5 | 33% |
| SurvivalGLMMWeibullFrailtyLoggammaOneLik | survival | BinaryMatch | 1000 | `~.` | 14.9 | 12.2 | 22 | 4 | 32% |
| SurvivalGLMMWeibullFrailtyLoggammaOneLik | survival | BinaryMatch | 1000 | `~1` | 14.7 | 12.0 | 18 | 3 | 36% |
| SurvivalGLMMWeibullFrailtyNormalOneLik | survival | BinaryMatch | 50 | `~.` | 17.0 | 14.3 | 16 | 4 | 42% |
| SurvivalGLMMWeibullFrailtyNormalOneLik | survival | BinaryMatch | 50 | `~1` | 12.9 | 10.2 | 3 | 5 | 56% |
| SurvivalGLMMWeibullFrailtyNormalOneLik | survival | BinaryMatch | 1000 | `~.` | 15.4 | 12.8 | 78 | 4 | 14% |
| SurvivalGLMMWeibullFrailtyNormalOneLik | survival | BinaryMatch | 1000 | `~1` | 13.2 | 10.5 | 33 | 3 | 23% |
| SurvivalKKLWACoxPHOneLik | survival | BinaryMatch | 50 | `~.` | 23.3 | 20.7 | 1 | 3 | 84% |
| SurvivalKKLWACoxPHOneLik | survival | BinaryMatch | 50 | `~1` | 14.0 | 11.3 | 1 | 5 | 65% |
| SurvivalKKLWACoxPHOneLik | survival | BinaryMatch | 1000 | `~.` | 14.4 | 11.8 | 3 | 4 | 63% |
| SurvivalKKLWACoxPHOneLik | survival | BinaryMatch | 1000 | `~1` | 13.5 | 10.8 | 2 | 5 | 61% |
| SurvivalKKRankRegrOneLik | survival | BinaryMatch | 50 | `~.` | 14.7 | 12.0 | 4 | 4 | 60% |
| SurvivalKKRankRegrOneLik | survival | BinaryMatch | 50 | `~1` | 13.1 | 10.4 | 5 | 4 | 54% |
| SurvivalKKRankRegrOneLik | survival | BinaryMatch | 1000 | `~.` | 15.7 | 13.0 | 946 | 3 | 1% |
| SurvivalKKRankRegrOneLik | survival | BinaryMatch | 1000 | `~1` | 12.2 | 9.5 | 320 | 4 | 3% |
| SurvivalKKStratCoxPHOneLik | survival | BinaryMatch | 50 | `~.` | 16.3 | 13.7 | 5 | 4 | 60% |
| SurvivalKKStratCoxPHOneLik | survival | BinaryMatch | 50 | `~1` | 10.9 | 8.2 | 2 | 5 | 54% |
| SurvivalKKStratCoxPHOneLik | survival | BinaryMatch | 1000 | `~.` | 15.5 | 12.8 | 21 | 4 | 34% |
| SurvivalKKStratCoxPHOneLik | survival | BinaryMatch | 1000 | `~1` | 13.5 | 10.8 | 4 | 3 | 61% |
| SurvivalKKWeibullMarginal | survival | BinaryMatch | 50 | `~.` | 13.5 | 10.8 | 2 | 4 | 64% |
| SurvivalKKWeibullMarginal | survival | BinaryMatch | 50 | `~1` | 11.5 | 8.9 | 2 | 5 | 56% |
| SurvivalKKWeibullMarginal | survival | BinaryMatch | 1000 | `~.` | 13.3 | 10.7 | 2 | 3 | 68% |
| SurvivalKKWeibullMarginal | survival | BinaryMatch | 1000 | `~1` | 12.5 | 9.8 | 1 | 4 | 66% |
| SurvivalKMDiff | survival | Bernoulli | 50 | `~.` | 15.7 | 13.0 | 0 | 8 | 62% |
| SurvivalKMDiff | survival | Bernoulli | 50 | `~1` | 14.7 | 12.0 | 1 | 9 | 55% |
| SurvivalKMDiff | survival | Bernoulli | 1000 | `~.` | 14.4 | 11.8 | 1 | 6 | 63% |
| SurvivalKMDiff | survival | Bernoulli | 1000 | `~1` | 11.7 | 9.0 | 1 | 4 | 64% |
| SurvivalLogRank | survival | Bernoulli | 50 | `~.` | 15.7 | 13.0 | 0 | 6 | 68% |
| SurvivalLogRank | survival | Bernoulli | 50 | `~1` | 13.3 | 10.6 | 0 | 5 | 68% |
| SurvivalLogRank | survival | Bernoulli | 1000 | `~.` | 15.2 | 12.5 | 1 | 5 | 68% |
| SurvivalLogRank | survival | Bernoulli | 1000 | `~1` | 12.4 | 9.8 | 1 | 5 | 62% |
| SurvivalRestrictedMeanDiff | survival | Bernoulli | 50 | `~.` | 17.2 | 14.5 | 0 | 6 | 71% |
| SurvivalRestrictedMeanDiff | survival | Bernoulli | 50 | `~1` | 12.9 | 10.2 | 1 | 10 | 48% |
| SurvivalRestrictedMeanDiff | survival | Bernoulli | 1000 | `~.` | 15.1 | 12.4 | 1 | 7 | 61% |
| SurvivalRestrictedMeanDiff | survival | Bernoulli | 1000 | `~1` | 10.9 | 8.2 | 1 | 6 | 54% |
| SurvivalStratCoxPHRegr | survival | Bernoulli | 50 | `~.` | 16.7 | 14.0 | 2 | 4 | 70% |
| SurvivalStratCoxPHRegr | survival | Bernoulli | 50 | `~1` | 12.2 | 9.5 | 1 | 5 | 61% |
| SurvivalStratCoxPHRegr | survival | Bernoulli | 1000 | `~.` | 14.4 | 11.8 | 2 | 4 | 66% |
| SurvivalStratCoxPHRegr | survival | Bernoulli | 1000 | `~1` | 13.7 | 11.0 | 1 | 4 | 69% |
| SurvivalWeibullRegr | survival | Bernoulli | 50 | `~.` | 15.4 | 12.8 | 2 | 6 | 61% |
| SurvivalWeibullRegr | survival | Bernoulli | 50 | `~1` | 13.9 | 11.2 | 4 | 4 | 58% |
| SurvivalWeibullRegr | survival | Bernoulli | 1000 | `~.` | 16.7 | 14.0 | 1 | 6 | 67% |
| SurvivalWeibullRegr | survival | Bernoulli | 1000 | `~1` | 14.1 | 11.4 | 1 | 4 | 70% |

## Breakdown of the profiled subset

The state-2 ms column is the CPU per `$new()` during profiling. Categories (x) through (f) are percentages of state-2
time. Column (a) is the stubs' share of state-1 time: stub ms / (state 2 + stub ms), with the stub cost measured
directly per class (Method).

| Class | n | Formula | state 2 ms | stubs ms (state 1) | state 1 ms | (a) stubs % of state 1 | (x) design covariate re-pass | (g) perfect-predictor check | (b) registry/design gates | (d) inference model matrix/formula | (c) arg validation | (h) verb wrappers | (l) lazy components | (e) R6 `new()` | (f) other class-specific |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| ContinOLS | 50 | `~1` | 10.7 | 2.9 | 13.6 | 21% | 36% | 3% | 8% | 8% | 3% | 4% | 0% | 32% | 5% |
| ContinOLS | 1000 | `~.` | 14.7 | 2.4 | 17.1 | 14% | 35% | 6% | 5% | 20% | 2% | 1% | 0% | 26% | 6% |
| IncidLogRegr | 1000 | `~.` | 16.2 | 2.7 | 18.9 | 14% | 29% | 5% | 3% | 26% | 2% | 0% | 4% | 24% | 7% |
| PropBetaRegr | 1000 | `~.` | 13.1 | 2.3 | 15.4 | 15% | 34% | 4% | 4% | 15% | 4% | 1% | 0% | 32% | 7% |
| CountPoisson | 1000 | `~.` | 15.4 | 3.4 | 18.8 | 18% | 37% | 6% | 5% | 15% | 4% | 1% | 0% | 28% | 5% |
| OrdinalPropOddsRegr | 1000 | `~.` | 18.0 | 2.8 | 20.8 | 14% | 29% | 4% | 4% | 14% | 3% | 0% | 6% | 35% | 5% |
| SurvivalCoxPHRegr | 1000 | `~.` | 17.3 | 3.4 | 20.7 | 16% | 33% | 6% | 3% | 16% | 3% | 1% | 0% | 32% | 6% |
| IncidExactFisher | 1000 | `~.` | 7.1 | 3.5 | 10.6 | 33% | 51% | 0% | 4% | 16% | 3% | 1% | 0% | 17% | 7% |
| CountZeroInflatedNegBin | 1000 | `~.` | 11.6 | 2.9 | 14.4 | 20% | 32% | 7% | 3% | 12% | 3% | 1% | 0% | 32% | 10% |
| IncidKKGCompRiskDiff | 1000 | `~.` | 11.4 | 2.6 | 14.0 | 19% | 41% | 5% | 4% | 11% | 2% | 0% | 11% | 19% | 7% |
| IncidKKGCompRiskRatio | 1000 | `~.` | 9.7 | 2.6 | 12.3 | 21% | 37% | 7% | 4% | 10% | 2% | 1% | 14% | 19% | 8% |
| CountZeroInflatedPoisson | 1000 | `~.` | 9.7 | 2.4 | 12.1 | 20% | 35% | 7% | 3% | 13% | 3% | 1% | 0% | 29% | 9% |
| ContinKKRobustRegrOneLik | 1000 | `~.` | 11.0 | 2.6 | 13.6 | 19% | 32% | 6% | 6% | 17% | 2% | 1% | 5% | 22% | 9% |
| IncidKKCondLogitOneLik | 1000 | `~.` | 8.8 | 2.5 | 11.3 | 22% | 32% | 9% | 3% | 16% | 2% | 1% | 5% | 27% | 6% |
| IncidKKCondLogitGLMMOneLik | 1000 | `~.` | 9.1 | 2.4 | 11.4 | 21% | 35% | 4% | 3% | 16% | 2% | 0% | 0% | 33% | 7% |
| IncidExactBinomial | 1000 | `~.` | 6.2 | 2.5 | 8.7 | 28% | 50% | 8% | 6% | 15% | 1% | 0% | 0% | 11% | 7% |
| IncidExtendedRobins | 1000 | `~.` | 7.2 | 3.3 | 10.5 | 32% | 40% | 0% | 8% | 18% | 4% | 1% | 0% | 23% | 6% |
| ContinLin | 1000 | `~.` | 9.2 | 3.5 | 12.6 | 27% | 38% | 4% | 4% | 18% | 3% | 1% | 0% | 29% | 4% |
| **Mean** | | | 11.5 | 2.8 | 14.3 | 21% | 36% | 5% | 4% | 15% | 3% | 1% | 3% | 26% | 7% |

Notes on the categories:
- **(x) The design covariate re-pass.**
  - **What runs.** `Inference$initialize()` calls
    `private$des_obj_priv_int$covariate_impute_if_necessary_and_then_create_model_matrix()` whenever `model_formula` is
    given. The call is at `R/EDI/R/inference_all_abstract.R:182`, and the function is at
    `R/EDI/R/design_abstract.R:1202`.
  - **What it does each time.** It copies `Xraw` to a data.table and scans the columns for missingness
    (`columns_have_missingness_cpp`). It counts unique values per column (`count_unique_values_cpp`, alone about 6.5%
    of all samples). It then rebuilds the *design's own* model matrix (`model.matrix` plus
    `drop_linearly_dependent_cols` on `design_formula`).
  - **Why it is wasted.** All of this happens on every object, although the design has not changed since the last
    object was built on it. About 14% of construction is the design's model-matrix rebuild inside this re-pass; the
    other 22% is the copy and scan work.
- **(d) The inference model matrix.** This is the second `model.frame()` + `model.matrix()` +
  `drop_linearly_dependent_cols()`, for the inference's own formula, at `inference_all_abstract.R:215`. So
  `model.matrix()` runs twice per object, about 19% of samples inclusive.
- **(e) R6 `new()`.** Leaf time is in `lockBinding` (6%), `list2env` (5%) and `assign_func_envs`'
  `lapply`/`FUN` (6%).
  - **Why it is large.** The public classes flatten their capability components into their own `private` list. They
    carry **median 341 private methods** (range 76-448: ZeroInflatedPoisson/HurdlePoisson 448, the exact tests 76-86)
    and about 43 public methods. R6 re-environments and locks every one of them on every `new()`.
  - **Scaling.** A synthetic two-level R6 class with trivial methods costs 1.2 ms with 100 private methods, 6.7 ms
    with 340 and 11.8 ms with 450 (`bench::mark`, same loaded machine).
  - **Consistent with the profiles.** The exact tests, with about 80 methods, have the smallest R6 share (9-17%).
- **(a) The defunct stubs.** `edi_install_defunct_procedure_methods()` was called at `inference_all_abstract.R:255` in
  HEAD; the function is at `unified_api_defunct.R:62` in HEAD.
  - **What it did per object.** It made 70 `makeActiveBinding()` calls. Each name also went through
    `edi_defunct_private_name()` → `edi_procedure_key_of_legacy()`, which rebuilds a `vapply()` over the 49
    `EDI_PROCEDURE_KEYS` on every call (about 40 µs each, so about 2.8 ms per object).
  - **Status.** Already removed in the working tree.
- **Smaller items.**
  - **(g) The perfect-predictor check.** `edi_perfect_predictor_check()` (`inference_all_abstract.R:251` →
    `:2431`) re-runs the leakage search on every object.
  - **(b) Registry and design gates.** These run `edi_assert_inference_design_registry_compatible()` (`:122`),
    `apply_inference_design_restrictions()` (`:146`), `edi_cold_start_dispatch_policy()` (`:100`, a `grepl` loop over
    the override patterns), and the `des_obj$supports_*()` / `randomization_family()` registry reads. Also
    `get_inference_class_metadata()` (`inference_class_registry.R:3763`) and `get_design_class_metadata()`
    (`design_class_registry.R:412`) call `getNamespaceExports("EDI")` on every read while a record's `exported` is
    still `NA`. That is 1% of samples.
  - **(c) checkmate asserts.** About 3%.
  - **(h) The two verb-wrapper installs.** Under 1%.

## Comparison with a fit

Medians over the 404 state-2 cells (CPU ms):

| n | formula | `$new()` | first `compute_estimate()` | Wald `compute_pval()` | construction share, state 2 | state 1 (est.) |
|---|---|---|---|---|---|---|
| 50 | `~ 1` | 12.0 | 2 | 7 | 55% | 61% |
| 50 | `~ .` | 14.3 | 3 | 6 | 58% | 64% |
| 1000 | `~ 1` | 14.0 | 3 | 6 | 57% | 61% |
| 1000 | `~ .` | 16.0 | 6 | 6 | 56% | 60% |

Against the Wald call alone, `$new()` is 68% of `$new()` + Wald. The cells where construction is negligible are the
slow fits:
- **KK CLMM / KK GLMM ordinal.** `compute_estimate()` takes 1.3-5.3 s at n = 1000.
- **CountKKCondPoissonOneLik `~ .`.** 3.2 s.
- **CountPoissonKKGEE.** The Wald p-value takes 3.0 s at `~ 1` and **24 s** at `~ .` at n = 1000. This is not a
  regression: the count KK GEE class's Wald p-value is jackknife-calibrated (`use_kk_gee_jackknife_wald_calibration()`,
  `inference_mixin_kk_gee_shared.R:82`, used at `:636`), so one "Wald" call refits the model once per matched unit. It
  is worth knowing for the calibration harness's per-task budget.

The first `$new()` of a class in a session costs little extra (median 14 ms, the same as the warm median). The largest
first-call costs, 50-140 ms (OrdinalKKCLMMProbit, AllSimpleWilcox, the KK GLMM classes), are one-time lazy loads. The first Wald call of the session (AllSimpleAverageDiff, n = 50, `~ 1`: 289 ms) is likewise a
one-time load, not that class's cost.

## Designs

`$new()` and then adding n subjects (CPU ms, median of up to 5 repetitions; continuous response). Fixed designs:
`add_all_subjects_to_experiment()` + `assign_w_to_all_subjects()`. Sequential designs: n times
`add_one_subject_to_experiment_and_assign()` + `add_one_subject_response()`. With CPU-time resolution of 1 ms, `1` means
"at most about 1 ms". The designs are those of `cal_study_designs()` (every exported concrete design except the
cluster and factorial ones).

| Design | Sequential | small n | small n: `$new()` | small n: add + assign | n = 1000: `$new()` | n = 1000: add + assign |
|---|---|---|---|---|---|---|
| DesignFixedBernoulli | no | 50 | 1 | 1 | 2 | 1 |
| DesignFixediBCRD | no | 50 | 1 | 1 | 1 | 1 |
| DesignFixedBlocking | no | 50 | 1 | 1 | 1 | 2 |
| DesignFixedRerandomization | no | 50 | 1 | 4 | 1 | 6 |
| DesignFixedMatchingGreedyPairSwitching | no | 52 | 1 | 9 | 1 | 1145 |
| DesignFixedOptimal | no | 50 | 1 | 9 | 2 | 157 |
| DesignFixedBinaryMatch | no | 50 | 3 | 18 | 2 | 995 |
| DesignFixedGreedy | no | 50 | 1 | 3 | 1 | 48 |
| DesignFixedGreedyDOptimal | no | 50 | 1 | 4 | 1 | 17 |
| DesignFixedOptimalBlocks | no | 50 | 1 | 4 | 1 | 11 |
| DesignSeqOneByOneBernoulli | yes | 50 | 1 | 103 | 1 | 1152 |
| DesignSeqOneByOneiBCRD | yes | 50 | 1 | 47 | 1 | 1414 |
| DesignSeqOneByOneEfron | yes | 50 | 1 | 53 | 1 | 1259 |
| DesignSeqOneByOneAtkinson | yes | 50 | 1 | 136 | 1 | 4368 |
| DesignSeqOneByOnePocockSimon | yes | 50 | 1 | 23 | 1 | 571 |
| DesignSeqOneByOneRandomBlockSize | yes | 50 | 1 | 53 | 1 | 1031 |
| DesignSeqOneByOneSPBR | yes | 50 | 1 | 48 | 1 | 1012 |
| DesignSeqOneByOneUrn | yes | 50 | 1 | 33 | 1 | 740 |
| DesignSeqOneByOneKK14 | yes | 50 | 1 | 141 | 1 | 4098 |
| DesignSeqOneByOneKK21 | yes | 50 | 1 | 135 | 1 | 4105 |
| DesignSeqOneByOneKK21stepwise | yes | 50 | 1 | 133 | 1 | 4257 |

Design `$new()` is about 1 ms for every design. The cost of a design is in assignment:
- **Sequential designs** cost about 1 ms per subject of R-level overhead (Bernoulli 1.15 s, iBCRD 1.4 s, Efron 1.3 s
  at n = 1000). Atkinson, KK14, KK21 and KK21stepwise cost about 4-4.4 ms per subject (4.1-4.4 s at n = 1000).
- **Fixed matching designs** cost about 1 s at n = 1000 (BinaryMatch, GreedyPairSwitching).
- **The other fixed designs** cost 1-160 ms.

Each design is built once per replicate in the calibration harness, while about 150-400 Inference objects are built on
it, so the Inference side dominates.

## Ranked findings: avoidable construction costs

Savings are per `$new()` in state 2 (mean profiled cell 11.5 ms CPU). With about 150-400 constructions per calibration
replicate, 1 ms per object is about 0.15-0.4 s per replicate.

1. **The design's covariate pipeline re-runs on every Inference object: 36%, about 4 ms.**
   - **Where.** `R/EDI/R/inference_all_abstract.R:182` calls
     `covariate_impute_if_necessary_and_then_create_model_matrix()` (`R/EDI/R/design_abstract.R:1202`).
   - **Why it runs per object.** The constructor wants a current `get_X_imp()` and cannot tell whether one is already
     there. So it re-copies `Xraw`, rescans it for missingness, recounts unique values and rebuilds the design's own
     model matrix.
   - **Fix.** Give the design a data-version counter, bumped by every subject, response or covariate mutation. Have
     the function return early when `Ximp`/`X` were built at the current version (and `t`). Only `rebuild_model_matrix_from_ximp`
     bootstrap designs and new subjects then pay. The constructor's call becomes a cheap check.
   - **Saving.** About 3.5-4 ms per object (30-35%). This is the largest single item, larger than the defunct stubs
     were.
2. **R6 instantiation of about 340 flattened private methods: 26%, about 3 ms.**
   - **Where.** The class generators. Capability components are copied into every class's `private` list (median 341,
     max 448). R6's portable `new()` reassigns the environment of every method and `lockBinding()`s it.
   - **Fix options (in rising order of risk).**
     - Move the large, rarely used component method sets (bootstrap, jackknife, subsampling, randomization-CI, BRT,
       likelihood-test machinery) to lazy components (`install_lazy_inference_component()` already exists). This
       installs them on first use instead of on every `new()`.
     - Or turn component methods that only read `self`/`private` into namespace functions called as `fn(self,
       private, ...)`, the pattern `edi_unified_*` already uses.
     - `portable = FALSE` would remove most of this cost, but it changes `self`/`private` scoping for user subclasses
       and is not recommended without a separate review.
   - **Saving.** Halving the per-object method count saves about 1.5-2 ms (synthetic scaling above).
3. **The defunct procedure stubs (state 1): 21% of state-1 construction, 2.3-3.5 ms (median 2.7).**
   - **Where.** HEAD `inference_all_abstract.R:255` and `unified_api_defunct.R:62`. It made 70 active bindings per
     object, each through `edi_procedure_key_of_legacy()`, which rebuilds a `vapply()` over 49 keys per lookup.
   - **Status.** **Already removed in the working tree.**
   - **Related.** `edi_procedure_key_of_legacy()` (`R/EDI/R/unified_api_schema.R:529`) still rebuilds the legacy-name
     vector on every call, about 40 µs. If anything on a hot path still calls it, hoist the
     `vapply(EDI_PROCEDURE_KEYS, ...)` to a constant built once.
   - **Saving.** About 2.7 ms (done).
4. **The model matrix is built twice, and the inference one is rebuilt for each object: 15%, about 1.7 ms.**
   - **Where.** `inference_all_abstract.R:215` (`create_model_matrix_from_features()`, `helper_model_matrix.R:73`:
     `model.frame` + `model.matrix` + `drop_linearly_dependent_cols`). The second build is the design's own one,
     inside finding 1.
   - **Why it runs per object.** Every class and every formula on the same design rebuilds the same `X` from the
     same `X_imp`.
   - **Fix.** Cache the reduced model matrix on the design, keyed by (data version, formula as deparsed text, the
     `.assignment_only_` / all-missing column filter). Return a copy or a read-only view. The perfect-predictor check
     (finding 5) can share the key. With finding 1 fixed, the design-formula matrix is also built once per version
     instead of once per object.
   - **Saving.** About 1.5 ms per object after the first object per formula (about 13%).
5. **The perfect-predictor (leakage) check re-runs per object: 5%, about 0.6 ms.**
   - **Where.** `inference_all_abstract.R:251` → `edi_perfect_predictor_check()` (`:2431`).
   - **Fix.** Its inputs are X (formula), w, y and the response type, all design-level, so cache its result (the drop
     set, or "none") on the design under the finding-4 key.
   - **Saving.** About 0.5 ms (4%).
6. **Registry and design gates: 4%, about 0.5 ms.**
   - **Where.** `edi_cold_start_dispatch_policy()` (`globals.R:1400`) loops `grepl()` over the override patterns for
     each construction. The class-level registry reads and the `getNamespaceExports("EDI")` re-resolution in
     `get_inference_class_metadata()`/`get_design_class_metadata()` (`inference_class_registry.R:3763`,
     `design_class_registry.R:412`) happen while `exported` is `NA`.
   - **Fix.** Resolve `exported` once and store it back into the record. Memoize the per-class policy and the
     per-(class, design class) gate answers in an environment cleared by `clear_inference_effective_metadata_cache()`.
   - **Saving.** About 0.3-0.4 ms (3%).
7. **Eager lazy-component installs on the KK g-computation classes: 11-14% on those classes, about 1.4 ms.**
   - **Where.** `install_lazy_inference_component()` runs from their `initialize()` (`self[[initialize]]` →
     `install_lazy_inference_component` on the stack). It runs for IncidKKGCompRiskDiff/RiskRatio, and at 4-6% for
     IncidLogRegr, OrdinalPropOddsRegr, ContinKKRobustRegrOneLik and IncidKKCondLogitOneLik.
   - **Fix.** Check why these components are needed at construction rather than at first use. If a constructor reads
     a component field, move that read into the component.
   - **Saving.** About 1 ms on those classes only.

Not worth the effort: the checkmate asserts (3%), the two verb-wrapper installs (under 1%) and the design field reads
(under 1%).

**Combined.** Findings 1, 2 (half), 4, 5 and 6 together would take a state-2 construction from about 11.5 to about
4-5 ms (about -60%). The calibration harness's construction share of a cheap call would then drop from about 56% to
about 30%.

## Proposed TODOs (not added to the release files)

All of these are performance work, not v1.0.5 regressions, so they belong in **v1.1.0** under its entry rule:
- Skip the design covariate re-pass when the design data have not changed (finding 1).
- Cache the per-formula reduced model matrix and the perfect-predictor result on the design (findings 4 and 5).
- Reduce the per-object R6 method count by moving rarely used component method sets to lazy components or to
  namespace functions (finding 2). This needs its own plan; it touches the component system and clone semantics (see
  the 2026-10-22 R6 lazy-install learning on `super` resolution).
- Memoize the class-level registry and policy answers used at construction, and resolve `exported` once (finding 6).
- Explain or defer the KK g-computation classes' eager component installs (finding 7).
- Calibration harness only, no package change: budget the count KK GEE "Wald" as a jackknife (24 s per call at n =
  1000 `~ .`).

## Surprises

- **The stubs were not the biggest cost.** The design re-pass (36%) and R6 itself (26%) are each larger than the
  stubs were (21% of state 1).
- **The design's own model matrix is rebuilt by every Inference object built on it.**
- **CountPoissonKKGEE's Wald p-value is a jackknife:** 24 s per call at n = 1000 with `~ .`.
- **Wall-clock benchmarking on this machine is useless while it is saturated.** A wall-clock `bench::mark` run put
  `$new()` at 70-500 ms. Use CPU time for any timing here, or rerun on an idle machine to confirm the absolute numbers.

## Remeasure after v1.1.0-TODO-330 (2026-12-15)

Findings 1, 4 and 5 were fixed by v1.1.0-TODO-330: the design's covariate pipeline returns early while the design is
unchanged, and the design caches the Inference `model_formula` matrices and the perfect-predictor results. Same
script (`audit.R`, `$new()` only, no estimate/Wald columns), same 404 cells, same machine, CPU time, run on the
working tree with `load_all(compile = FALSE)` just before and just after the change (raw data:
`constructor_cost_audit_todo330_remeasure.csv`). The machine was again fully loaded, so compare the two columns
with each other, not with the tables above.

| Cells | before (ms) | after (ms) |
|---|---|---|
| all 404, median (IQR) | 9.0 (7.6-10.8) | 5.0 (4.2-6.2) |
| n = 50, `~ 1` | 7.5 | 5.0 |
| n = 50, `~ .` | 8.4 | 5.0 |
| n = 1000, `~ 1` | 9.4 | 5.0 |
| n = 1000, `~ .` | 11.0 | 5.1 |
| the 18 profiled cells, mean | 11.6 | 6.2 |

- `$new()` is faster in 388 of the 404 cells; median saving 4.0 ms per object (about 45%), more than the audit's
  3.5-4 + 1.5 + 0.5 ms estimate at n = 1000 `~ .`. The 16 cells that are not faster are within the timing noise.
- The cost no longer grows with n or with the formula: about 5 ms everywhere. What is left is mostly R6 object
  creation (finding 2, v1.1.0-TODO-331) and the class-specific work.
- Results are unchanged: 420 (class, design, formula) cells built in sequence on shared designs, plus missing
  covariates (fixed and sequential designs, incremental and full imputation) and a leakage covariate, give
  identical inference matrices, design matrices, imputed covariates, dropped perfect predictors and estimates with
  the caches on and off.
