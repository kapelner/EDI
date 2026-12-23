# Experimental Design and Inference (EDI) Software <img src="R/EDI/man/figures/logo.png" align="right" height="139" alt="EDI (Experimental Design and Inference) hex logo" />

[![CRAN](https://img.shields.io/cran/v/EDI.svg)](https://CRAN.R-project.org/package=EDI)
[![CRAN downloads](https://cranlogs.r-pkg.org/badges/grand-total/EDI)](https://CRAN.R-project.org/package=EDI)
[![R-CMD-check](https://github.com/kapelner/EDI/actions/workflows/R-CMD-check.yaml/badge.svg)](https://github.com/kapelner/EDI/actions/workflows/R-CMD-check.yaml)
[![R codecov](https://img.shields.io/codecov/c/github/kapelner/EDI/main?flag=r&label=R%20codecov)](https://app.codecov.io/gh/kapelner/EDI/flags/r)
[![Calibration study](https://github.com/kapelner/EDI/actions/workflows/calibration-study.yml/badge.svg)](https://github.com/kapelner/EDI/actions/workflows/calibration-study.yml)\
[![PyPI](https://img.shields.io/pypi/v/edi_kernels.svg)](https://pypi.org/project/edi_kernels/)
[![PyPI downloads](https://img.shields.io/pepy/dt/edi-kernels?label=PyPI%20downloads)](https://pepy.tech/projects/edi-kernels)
[![Python tests](https://github.com/kapelner/EDI/actions/workflows/test-coverage-python.yml/badge.svg)](https://github.com/kapelner/EDI/actions/workflows/test-coverage-python.yml)
[![Python codecov](https://img.shields.io/codecov/c/github/kapelner/EDI/main?flag=python&label=Python%20codecov)](https://app.codecov.io/gh/kapelner/EDI/flags/python) [![C++ codecov](https://img.shields.io/codecov/c/github/kapelner/EDI/main?flag=cpp&label=C%2B%2B%20codecov)](https://app.codecov.io/gh/kapelner/EDI/flags/cpp)\
![Platforms](https://img.shields.io/badge/platform-linux%20%7C%20macOS%20%7C%20windows-lightgrey)
[![Last commit](https://img.shields.io/github/last-commit/kapelner/EDI)](https://github.com/kapelner/EDI/commits/main)
[![License: GPL v3](https://img.shields.io/badge/License-GPLv3-blue.svg)](LICENSE)
[![DOI](https://zenodo.org/badge/DOI/10.5281/zenodo.22170035.svg)](https://doi.org/10.5281/zenodo.22170035)

**EDI** (Experimental Design and Inference) is software that marries experimental
designs (fixed and sequential) and inference procedures
(exact, asymptotic, and distribution-free) tailored to each design and
response type (continuous, incidence, count, proportion, survival with
left/right/interval censoring, and ordinal). The core estimation and
variance-computing kernels are written in C++ (Eigen + LBFGS++) for speed.

EDI is not related to Electronic Data Interchange (the business-document
exchange standard) or to equity, diversity, and inclusion; it is a statistics
package for the design and analysis of randomized experiments.

**EDI replaces the SeqExpMatch package.** SeqExpMatch is deprecated and no longer
maintained; every one of its designs and inference procedures, including the
Kapelner and Krieger matching-on-the-fly designs, is available in EDI, which is
faster, more general and actively maintained.

This repo hosts the eponymous R package `EDI` under [`R/EDI`](R/EDI), with R6
classes for designs, inference, and simulation. It also hosts the distinct
Python package [`edi_kernels`](python/README.md), built with `pybind11` and no
R/Rcpp dependency, which provides high-speed bare-metal bindings to the shared
C++ core. See the [Python README](python/README.md) for its installation, usage,
and benchmark results.

## Highlights

- **Designs and inference that match.** 24 design classes (13 fixed, 11
  sequential), each paired with the inference procedures that are actually
  valid for it.
- **Six response types, 100+ inference classes.** Continuous, incidence,
  count, proportion, survival (with left/right/interval censoring), and
  ordinal — each with design-appropriate estimators and estimands:

  | Response family | Inference classes |
  | --- | ---: |
  | Incidence | 25 |
  | Ordinal | 19 |
  | Survival | 18 |
  | Count | 13 |
  | Continuous | 11 |
  | Proportion | 9 |
  | Any type | 8 |

- **14 inference procedures from one object.** Wald, exact, score,
  likelihood ratio (plain and two Bartlett-corrected variants), gradient,
  nonparametric bootstrap, Bayesian bootstrap, parametric bootstrap (direct
  and likelihood-ratio-calibrated), jackknife, randomization (design-based)
  test, and randomization-bootstrap — every one yielding both a p-value and
  a confidence interval from the same fitted `Inference` object.
- **Six resampling flavors.** The i.i.d. nonparametric bootstrap alone
  offers 10 interval types (percentile, basic, studentized, bootstrap-t,
  symmetric percentile-t, BCa, prepivoted, double, calibrated, smoothed);
  m-out-of-n bootstrap, subsampling, Bayesian bootstrap, parametric bootstrap,
  and randomization-bootstrap round out the set.
- **`InferenceSuite`.** Run every applicable procedure at once and get a
  results table, combined-evidence summary, and CI-forest plots per estimand.
- **Fast.** The estimation kernels are C++ (Eigen + LBFGS++), OpenMP-parallel,
  built with machine-specific flags, and runtime-tuned to your hardware — see
  [Tuning Local Builds](#tuning-local-builds) and
  [Why `EDI` targets the CPU](#why-edi-targets-the-cpu-and-not-gpus-tpus-or-quantum-hardware).
- **Published monthly calibration study.** Every inference class is tested on
  every design it applies to, each month, on GitHub's runners: size,
  confidence-interval coverage and null bias under the null, coverage and bias
  against each estimator's true value away from the null, and power on
  identical data across designs. All results, failures included, are public:
  see the [calibration study results](https://github.com/kapelner/EDI/tree/calibration-results).
- **Design bakeoffs.** A `SimulationFramework` for comparing designs and
  inference procedures on power, coverage, and bias before you run the trial.

## Contents

- [Installation](#installation)
- [Getting Started](#getting-started)
- [Design bakeoffs via SimulationFramework](#design-bakeoffs-via-simulationframework)
- [Setting a seed for reproducible output](#setting-a-seed-for-reproducible-output)
- [Vignettes](#vignettes)
- [Real experimental datasets](#real-experimental-datasets)
- [Future Releases](#future-releases)
- [Tuning Local Builds](#tuning-local-builds) · [Optimizing R itself](R/metadata/R_OPTIMIZATION.md) · [Local performance tuning](#local-performance-tuning) · [Why CPU-only](#why-edi-targets-the-cpu-and-not-gpus-tpus-or-quantum-hardware)
- [Contributing](#contributing) · [License](#license) · [Citation](#citation)

## R package

The R package includes the code used to reproduce the simulations in the
methods papers behind the KK-family designs and estimators (run
`citation("EDI")` for the software citation). The best on-ramp after
installing is [Getting Started](#getting-started) below and the
[vignettes](#vignettes).

> **Benchmark reports:** speed and correctness of every model-fitting kernel against its R canonical baseline, in two builds:
> * [Nightly, on GitHub-hosted runners](https://kapelner.github.io/EDI/benchmarks/): the default portable build (`EDI_PORTABLE=1`) that CRAN, R-universe and GitHub installs give you, on a shared 4-vCPU VM. Updated every night; its timings are what a typical install sees.
> * [Release snapshot, on the maintainer's machine](https://rawcdn.githack.com/kapelner/EDI/main/R/benchmark/benchmark_model_fits_R.html) (last generated 2026-11-08): the same default EDI build, compiled by an R toolchain built with optimized flags (`-O3 -march=native -funroll-loops`). Regenerated before each release, so it shows what an optimized R toolchain can reach rather than the latest code. See [Tuning Local Builds](#tuning-local-builds) to compile R and EDI this way yourself.
> * [Design balance on real trials](https://kapelner.github.io/EDI/benchmarks/design-balance/) compares covariate balance and assignment time across EDI designs. The weekly benchmark reruns when design code changes.

> **Inference path audit:** [Rendered comprehensive-tests coverage and estimability report](https://rawcdn.githack.com/kapelner/EDI/main/R/dev_tests/path_audits.html) — supported inference paths and their latest observed percent estimability.

### Installation

Requires R ≥ 3.5.0 (≥ 4.0.0 is recommended for best performance). Install the
released version from [CRAN](https://CRAN.R-project.org/package=EDI):

```r
install.packages("EDI")
```

Prebuilt binaries of the latest tagged release (Linux, macOS, and Windows — no
compiler toolchain needed) are also available from
[R-universe](https://kapelner.r-universe.dev):

```r
install.packages("EDI",
  repos = c("https://kapelner.r-universe.dev", "https://cloud.r-project.org"))
```

RECOMMENDED: install the development version straight from GitHub without cloning
(requires a C++ compiler toolchain for R packages, e.g. Rtools on Windows,
Xcode command line tools on macOS, or `r-base-dev` on Debian/Ubuntu — the R
package lives in the `R/EDI` subdirectory of this repo).
Every install of `EDI` (CRAN, R-universe, or GitHub source) uses the same
standard, portable build so results match everywhere; if you want more speed,
compile it yourself with `EDI_PORTABLE=0` and optimized libraries, as described
in [Tuning Local Builds](#tuning-local-builds):

```r
remotes::install_github("kapelner/EDI", subdir = "R/EDI")
```

Or from a local clone:

```r
# from the repository root
install.packages("R/EDI", repos = NULL, type = "source")
```

### Getting Started

#### Quick start

Design the experiment, assign treatments, record responses, infer:

```r
library(EDI)

n = 100
X = data.frame(age = rnorm(n, 60, 8), weight = rnorm(n, 80, 12))

des = DesignFixedRerandomization$new(n = n, response_type = "continuous", prop_acceptable = 0.1)
des$add_all_subjects_to_experiment(X)
des$assign_w_to_all_subjects()             # the design randomizes treatment
y = rnorm(n) + 0.5 * des$get_w()           # (your real outcomes go here)
des$add_all_subject_responses(ys = y)

inf = InferenceContinOLS$new(des)
inf$compute_estimate()                     # covariate-adjusted treatment effect
inf$compute_ci()                           # asymptotic 95% CI (the class's default procedure)
inf$compute_pval(procedure = edi_randomization())  # randomization (design-based) test over the design's own draws
inf$get_summary()                          # treatment row plus intercept and covariate (beta_j) rows
```

Every design and inference class follows this same shape; the examples below
show historical data, sequential designs, censored survival responses, and
running every applicable procedure at once.

#### Historical experimental data example

You often already have data from a completed experiment — covariates, the
treatment that was actually assigned, and the observed outcome — rather than
a fresh design you're about to randomize. Load it into a matching `Design`
subclass by passing the recorded assignment vector to
`assign_w_to_all_subjects(w_precomputed = ...)`, then run the inference
procedure appropriate to how the data were collected. The `Design` must match
how the assignment was actually made, because randomization inference re-runs
that design to build its null distribution.

##### Simulated data

A trial that was block-randomized by sex, with a survival (time-to-event)
outcome:

```r
library(EDI)

n = 40
X = data.frame(
    age = rnorm(n, 60, 8),
    sex = factor(sample(c("M", "F"), n, replace = TRUE))
)
# the treatment actually assigned, historically: block-randomized by sex,
# i.e. within each sex, half the subjects (rounded) were treated
w = integer(n)
for (s in levels(X$sex)) {
    idx = which(X$sex == s)
    w[idx] = sample(rep(0 : 1, length.out = length(idx)))
}
event_time = rexp(n, 0.1)            # observed time (event or censoring)
event_occurred = rbinom(n, 1, 0.8)   # 1 = death/event observed, 0 = right-censored

des = DesignFixedBlocking$new(n = n, response_type = "survival", strata_cols = "sex",
                              equal_block_sizes = FALSE) # the two strata need not be the same size
des$add_all_subjects_to_experiment(X)
des$assign_w_to_all_subjects(w_precomputed = w)
des$add_all_subject_responses(
    ys   = ifelse(event_occurred == 1, event_time, NA),
    y_Ls = ifelse(event_occurred == 0, event_time, NA),
    y_Rs = ifelse(event_occurred == 0, Inf, NA)
)

inf = InferenceSurvivalWeibullRegr$new(des)
inf$compute_estimate()
inf$compute_pval()

# Likelihood-score p-value and confidence interval (asymptotic, no resampling)
inf$compute_pval(procedure = edi_asymp(test = "score"))
inf$compute_ci(procedure = edi_asymp(test = "score"))

# Nonparametric bootstrap p-value and confidence interval
inf$set_seed(42)
inf$compute_pval(procedure = edi_bootstrap(type = "percentile")) # the default (BCa) is NA with 2 blocks
inf$compute_ci(procedure = edi_bootstrap())

# Randomization (design-based) test and its inverted confidence interval
inf$compute_pval(procedure = edi_randomization())
inf$compute_ci(procedure = edi_randomization())

# Parametric bootstrap likelihood-ratio p-value and confidence interval
inf$compute_pval(procedure = edi_param_bootstrap())
inf$compute_ci(procedure = edi_param_bootstrap())
```

##### Real data

The same analysis on a real trial: the International Chronic Granulomatous
Disease (CGD) Cooperative Study's trial of gamma interferon against placebo,
which ships with the `survival` package (an `EDI` dependency, so nothing extra
to install). It randomized its 128 patients in permuted blocks within each of
13 clinical centers, so the matching `Design` blocks on `center`. The outcome
is the time to each patient's first serious infection; patients still
infection-free at the end of follow-up are right-censored.

CGD is one of 271 real randomized experiments in `EDI`'s dataset catalog,
drawn from 124 CRAN packages, Harvard Dataverse, GitHub and ICPSR. They cover
medicine, agriculture, economics, public health, education and a dozen other
fields; every response type `EDI` handles, from continuous to survival; and
trials from 6 to about 2.5 million subjects. For each one the catalog records
the treatment column, the outcomes, the license and how treatment was
assigned. See [Real experimental datasets](#real-experimental-datasets) for
the full catalog.

```r
library(EDI)

# Chronic granulomatous disease (CGD) trial: gamma interferon vs. placebo,
# randomized in permuted blocks within each of 13 clinical centers
# (International CGD Cooperative Study Group, 1991). One row per patient:
# the time to their first serious infection.
cgd1 = subset(survival::cgd, enum == 1)
X = cgd1[, c("center", "age", "sex", "inherit", "steroids", "propylac")]
w = as.integer(cgd1$treat == "rIFN-g")
infected = cgd1$status == 1  # 0 = censored at the end of follow-up

des = DesignFixedBlocking$new(n = nrow(X), response_type = "survival", strata_cols = "center",
                              equal_block_sizes = FALSE) # centers enrolled 4 to 26 patients
des$add_all_subjects_to_experiment(X)
des$assign_w_to_all_subjects(w_precomputed = w)
des$add_all_subject_responses(
    ys   = ifelse(infected, cgd1$tstop, NA),
    y_Ls = ifelse(infected, NA, cgd1$tstop),
    y_Rs = ifelse(infected, NA, Inf)
)

inf = InferenceSurvivalWeibullRegr$new(des)
inf$compute_estimate()                   # log time-ratio, adjusted for the covariates
inf$compute_pval()
inf$compute_ci(procedure = edi_asymp(test = "score"))

# Randomization test that re-randomizes within center, as the trial did
inf$set_seed(42)
inf$compute_pval(procedure = edi_randomization())
```

The estimate equals `survival::survreg()`'s Weibull fit with the same
covariates: on interferon, the time to a first serious infection is about
e<sup>1.05</sup> ≈ 2.8 times as long.

#### Sequential experimental data example

Sequential (matching-on-the-fly) designs assign treatment one subject at a
time as covariates arrive, then take the full response vector once every
subject has been enrolled.

##### Simulated data

Pocock and Simon (1975) minimization balancing on `sex`, with a binary
(incidence) outcome analyzed via probit regression:

```r
library(EDI)

n = 60
des = DesignSeqOneByOnePocockSimon$new(n = n, response_type = "incidence", strata_cols = "sex")
for (i in seq_len(n)) {
    x_i = data.frame(sex = factor(sample(c("M", "F"), 1), levels = c("M", "F")))
    des$add_one_subject_to_experiment_and_assign(x_i)
}
des$add_all_subject_responses(rbinom(n, 1, 0.5))

inf = InferenceIncidProbitRegr$new(des)
inf$compute_estimate()
inf$compute_pval()
```

##### Real data

None of the trials in the [dataset catalog](#real-experimental-datasets) was
assigned by a sequential design, and a sequential design always draws its own
assignment, so this example replays a real trial's patients through one. The
trial is the Medical Research Council's 1948 study of streptomycin for
pulmonary tuberculosis, often called the first modern randomized controlled
trial, from the `medicaldata` package (`install.packages("medicaldata")`). Its 107 patients
arrive one at a time and Pocock–Simon minimization assigns each on sex,
condition at admission and lung cavitation; the example then compares the
balance with the trial's own allocation. The real outcomes were observed under
the trial's assignment, not this one, so the outcome is simulated.

```r
library(EDI)
library(medicaldata)

# The Medical Research Council's 1948 streptomycin trial for pulmonary
# tuberculosis, often called the first modern randomized controlled trial.
# Replay its 107 patients one at a time through Pocock-Simon minimization on
# sex, condition at admission and lung cavitation. The data don't record the
# order patients were enrolled in, so they arrive in a random order.
set.seed(1948)
tb = strep_tb[sample(nrow(strep_tb)), ]
X = as.data.frame(tb[, c("gender", "baseline_condition", "baseline_cavitation")])

des = DesignSeqOneByOnePocockSimon$new(n = nrow(X), response_type = "incidence",
    strata_cols = c("gender", "baseline_condition", "baseline_cavitation"), seed = 1)
for (i in seq_len(nrow(X))) {
    des$add_one_subject_to_experiment_and_assign(X[i, ])
}
w = des$get_w()

# Treated-minus-control count at each level of the three factors: minimization
# vs. the trial's actual allocation (sealed envelopes, stratified by sex and
# hospital)
margins = function(w) unlist(lapply(X, function(f) tapply(2 * w - 1, f, sum)))
w_trial = as.integer(tb$arm == "Streptomycin")
imbalance = rbind(minimization = margins(w), trial = margins(w_trial))
imbalance
rowSums(abs(imbalance))

# The patients' real outcomes were observed under the trial's assignment, not
# this one, so the outcome here is simulated (true probit effect: 0.8)
y = rbinom(nrow(X), 1, pnorm(-0.3 + 0.8 * w))
des$add_all_subject_responses(y)

inf = InferenceIncidProbitRegr$new(des)
inf$compute_estimate()
inf$compute_pval()
```

Summed over the seven factor levels, minimization leaves an imbalance of 9
patients where the trial's allocation left 15, most of it the 6 extra
streptomycin patients among those admitted in poor condition.

#### Inference Suite example

Rather than picking a single inference procedure by hand, `InferenceSuite`
discovers and runs every procedure applicable to a design/response-type
combination at once, and summarizes their combined evidence as a single
Cauchy-combined p-value. Ordinal responses have the richest set of
applicable procedures (proportional odds, continuation ratio, adjacent
category, stereotype logit, and more), so they make a good showcase:

```r
library(EDI)

n = 80
X = data.frame(x1 = rnorm(n))
des = DesignFixedBernoulli$new(n = n, response_type = "ordinal")
des$add_all_subjects_to_experiment(X)
des$assign_w_to_all_subjects()
des$add_all_subject_responses(factor(sample(1:4, n, replace = TRUE), ordered = TRUE))

suite = InferenceSuite$new(des)
res = suite$run_all_inference()   # every procedure, with p-values and CIs

suite$get_results(wide = TRUE) # one row per (class, procedure) request fit
res$results                   # long: one row per call (estimate, se, pval, ci)
res$combined_evidence$pval    # the Cauchy-combined p-value across all usable rows
res$combined_evidence$n_classes_used

print(res)
.....
Combined evidence against the sharp null across 18 estimands
(155 inferences, weighting = uniform within estimand):
p = 0.000261

Per-estimand breakdown
Estimand: cauchit link effect (11 inferences):     p = 0.000314
Estimand: cauchit link effect cond (6 inferences): p = 0.001100
Estimand: cloglog link effect (10 inferences):     p = 0.000198
Estimand: cloglog link effect cond (6 inferences): p = 0.000286
Estimand: HL shift (4 inferences):                 p = 0.000388
Estimand: logodds adj cat (10 inferences):         p = 0.000198
Estimand: logodds adj cat cond (5 inferences):     p = 0.215000
Estimand: logodds cont ratio (11 inferences):      p = 0.000217
Estimand: logodds partial prop (6 inferences):     p = 0.000286
Estimand: logodds prop (15 inferences):            p = 0.000211
Estimand: logodds prop cond (16 inferences):       p = 0.000223
Estimand: mann whitney effect (6 inferences):      p = 0.000286
Estimand: mean Δ (18 inferences):                  p = 0.000286
Estimand: probit ordinal (11 inferences):          p = 0.000217
Estimand: probit ordinal cond (6 inferences):      p = 0.000286
Estimand: sign test effect (4 inferences):         p = 0.000195
Estimand: stereotype link effect (4 inferences):   p = 0.000133
Estimand: stoch ordering trend (6 inferences):     p = 0.000286
```

```r
# One CI-forest plot per estimand, keyed by estimand name
res$plots$ci_forest[["logodds cont ratio"]]
```

Each plot stacks every applicable procedure's confidence interval for that
estimand over an "Estimates" box-and-whisker subplot (if there are multiple
different estimate values), with the estimand's own Cauchy-combined p-value as the title:

![InferenceSuite CI-forest plot for the "logodds cont ratio" estimand, showing confidence intervals from multiple inference procedures (bootstrap, Bayes bootstrap, parametric bootstrap, gradient, likelihood ratio, score, jackknife, Wald) stacked above a combined estimates plot, titled "95% CIs (combined p = 0.000178)"](R/metadata/figures/inference_suite_logodds_cont_ratio_ci.png)

See `?InferenceSuite` for the Combined Evidence Metric's interpretation and
caveats — it is a joint test that *some* procedure detected a signal, not an
estimate of any single effect size.

### Design bakeoffs via SimulationFramework

Besides comparing inference procedures on one fixed design,
`SimulationFramework` can run several *designs* head-to-head under an
identical data-generating process. Pass more than one design class in
`design_classes_and_params` and `$summarize()` reports `power`/`MSE`/
`coverage` broken out by design. Designs with required constructor arguments
(e.g. `DesignSeqOneByOnePocockSimon`'s `strata_cols`) get a sensible default
auto-injected if you don't supply one — here, comparing Pocock and Simon
(1975) minimization against the stepwise-weighted KK21 matching-on-the-fly
design, both analyzed with beta regression on a proportion outcome:

```r
library(EDI)

sim = SimulationFramework$new(
    response_type = "proportion",
    design_classes_and_params = list(
        DesignSeqOneByOnePocockSimon,
        DesignSeqOneByOneKK21stepwise
    ),
    inference_classes_and_params = list(InferencePropBetaRegr),
    inference_procedures = list(wald = edi_wald()), quantities = c("estimate", "pval"),
    n = 60L, p = 4L, betaT = 0.15, Nrep_W = 40L,
    results_filename = tempfile(fileext = ".csv"),
    continue_from_last_result_row = FALSE,
    verbose = FALSE
)
sim$run()

report = SimulationFrameworkReport$new(sim)
report$summarize()[, .(design, power, MSE)]
```

```
                          design power         MSE
                          <char> <num>       <num>
1: DesignSeqOneByOneKK21stepwise 0.775 0.002522346
2:  DesignSeqOneByOnePocockSimon 0.650 0.004210140
```

Here KK21's outcome-weighted matching wins on both counts: higher power and
lower MSE than Pocock-Simon's covariate-only minimization, since KK21 also
uses the *response* to weight covariates it matches on.

(A `Nrep_W` of 40 keeps this quick to run; use a larger value, e.g. 1000+,
for a bakeoff you'd actually draw conclusions from.)

Re-running the same comparison at `betaT = 0` (no true treatment effect)
checks each design/inference combination's Type I error calibration instead
of its power — the `size` column should sit near `alpha` (0.05 here), with
`size_pval` the exact binomial test of `H0: true size = alpha`:

```r
sim0 = SimulationFramework$new(
    response_type = "proportion",
    design_classes_and_params = list(
        DesignSeqOneByOnePocockSimon,
        DesignSeqOneByOneKK21stepwise
    ),
    inference_classes_and_params = list(InferencePropBetaRegr),
    inference_procedures = list(wald = edi_wald()), quantities = c("estimate", "pval"),
    n = 60L, p = 4L, betaT = 0, Nrep_W = 40L,
    results_filename = tempfile(fileext = ".csv"),
    continue_from_last_result_row = FALSE,
    verbose = FALSE
)
sim0$run()

report0 = SimulationFrameworkReport$new(sim0)
report0$summarize()[, .(design, size, size_pval)]
```

```
                          design  size size_pval
                          <char> <num>     <num>
1: DesignSeqOneByOneKK21stepwise  0.05         1
2:  DesignSeqOneByOnePocockSimon  0.05         1
```

Both designs land exactly at the nominal 5% level here, with `size_pval = 1`
(no evidence against correct calibration) — as expected, since only the
*power* comparison above depends on the true `betaT`, not the null.

### Setting a seed for reproducible output

Every layer accepts a `seed` for deterministic output, and reproducibility
only holds when `num_cores` (see `set_num_cores()`) is also the same across
runs — some designs' draws are only seed-reproducible single-threaded.

```r
# Design: pass seed to $new()
des = DesignFixedBernoulli$new(n = 100, response_type = "continuous", seed = 42)
des$add_all_subjects_to_experiment(X)
identical(des$draw_ws_according_to_design(r = 500), des$draw_ws_according_to_design(r = 500))  # TRUE

# Inference: call $set_seed() after construction
inf = InferenceAllSimpleAverageDiff$new(des)
inf$set_seed(42)
inf$compute_pval(procedure = edi_randomization(r = 999))
inf$compute_ci(procedure = edi_bootstrap(B = 999))

# SimulationFramework: pass seed to $new()
sim = SimulationFramework$new(
    response_type = "continuous",
    design_classes_and_params = list(DesignFixedBernoulli),
    inference_classes_and_params = list(InferenceAllSimpleAverageDiff),
    inference_procedures = list(wald = edi_wald()), quantities = c("estimate", "pval"),
    n = 50L, Nrep_W = 200L, seed = 321
)
sim$run()
```

A design's `$duplicate()` clears the copy's seed — used internally to hand
each parallel resampling worker its own RNG stream instead of replaying the
parent's.

### Vignettes

See the following for more information:

```r
vignette("reproducibility",     package = "EDI")  # RNG/seed conventions across designs, bootstrap, and simulation
vignette("extending-edi",       package = "EDI")  # writing your own Design/Inference R6 subclasses
vignette("backend-contracts",   package = "EDI")  # how the C++ core is shared between the R (Rcpp) and Python (pybind11) bindings
vignette("notation-glossary",   package = "EDI")  # symbols/naming conventions shared across Design*/Inference* classes and docs
vignette("validation-evidence", package = "EDI")  # index into the test suite showing each model family computes what it claims
```

Or read them online, rendered from the current `main` branch:

* [Get Started with EDI](https://kapelner.github.io/EDI/articles/EDI.html)
* [Reproducibility: RNG and Seed Conventions](https://kapelner.github.io/EDI/articles/reproducibility.html)
* [Extending EDI with Your Own Inference and Design Classes](https://kapelner.github.io/EDI/articles/extending-edi.html)
* [Backend Contracts: fast_* and C++ Utilities](https://kapelner.github.io/EDI/articles/backend-contracts.html)
* [Notation Glossary](https://kapelner.github.io/EDI/articles/notation-glossary.html)
* [Validation Evidence](https://kapelner.github.io/EDI/articles/validation-evidence.html)
* [Which procedure can I trust at my sample size?](https://kapelner.github.io/EDI/articles/procedure-trust.html)
* [Cookbook: Continuous Outcome, End to End](https://kapelner.github.io/EDI/articles/cookbook-continuous.html)
* [Cookbook: Count Outcome, End to End](https://kapelner.github.io/EDI/articles/cookbook-count.html)
* [Cookbook: Incidence (Binary) Outcome, End to End](https://kapelner.github.io/EDI/articles/cookbook-incidence.html)
* [Cookbook: Ordinal Outcome, End to End](https://kapelner.github.io/EDI/articles/cookbook-ordinal.html)
* [Cookbook: Proportion Outcome, End to End](https://kapelner.github.io/EDI/articles/cookbook-proportion.html)
* [Cookbook: Survival Outcome with Censoring, End to End](https://kapelner.github.io/EDI/articles/cookbook-survival.html)

The full function and class reference is the [reference manual (PDF)](https://cran.r-project.org/web/packages/EDI/EDI.pdf) on CRAN (for the CRAN release) or the [pkgdown reference](https://kapelner.github.io/EDI/reference/) (for `main`).

## Real experimental datasets

`EDI` maintains a curated, license-audited catalog of **271 real randomized
experiments**. They come from 124 CRAN packages
(248 datasets), Harvard Dataverse (15), GitHub (6) and ICPSR (2), and span
medicine (115), agriculture (37), economics (22), public health, education,
psychology, political science, engineering, ecology and more. Between them
they cover every response type `EDI` handles: continuous (133 datasets),
incidence (49), survival (48), count (26), ordinal (18) and proportion (16);
many have more than one. They range from 6 to about 2.5 million subjects
(median 135). A second catalog lists **100 observational datasets**.

Each catalog row gives the source and pinned version, the license and whether
the data may be redistributed, the sample size, the number of covariates, the
treatment column, every outcome with its response type and censoring, any
cluster column, and how treatment was assigned: documented from the study
itself where possible, otherwise the design the arm sizes suggest.

* [Experimental datasets](metadata/experimental_datasets.md) ([CSV](metadata/experimental_datasets.csv))
* [Observational datasets](metadata/observational_datasets.md) ([CSV](metadata/observational_datasets.csv))
* [License audit](metadata/dataset_license_audit.md)

`metadata/download_experimental_datasets.R` fetches and normalizes
every dataset in the experimental catalog except the two ICPSR studies, whose
terms of use require a manual download. Datasets whose license does not allow
redistribution are flagged when they are downloaded.

## Future Releases

Development continues along a planned 1.x line (inference quality and CPU
performance in v1.1.0; kernels and engines in v1.2.0; design extensions in
v1.3.0; response and data extensions in v1.4.0) toward a 2.0.0 that adds
multi-arm designs, new response shapes, and optional compute backends. See
[ROADMAP.md](ROADMAP.md) for the per-release roadmap
with a short summary of every planned feature; the authoritative scope and
work breakdowns live in `metadata/future_release_plans/` and
`metadata/new_feature_plans/`.

## Tuning Local Builds

> **Optimizing R itself:** [R_OPTIMIZATION.md](R/metadata/R_OPTIMIZATION.md) covers
> rebuilding R with optimized flags, LTO, and profile-guided optimization
> (7–12% faster on `EDI`'s comprehensive test suite, with identical results),
> with step-by-step reinstall instructions for both options.

`EDI`'s `configure` script resolves its compiler flags at install time based
on a handful of environment variables. A plain `R CMD INSTALL R/EDI` builds
the same portable configuration as CRAN; set `EDI_PORTABLE=0` to opt into the
tuned, machine-specific build:

| Variable | Default | Effect |
| --- | --- | --- |
| `EDI_PORTABLE` | `1` | `0` opts into the tuned build: `-march=native -mtune=native` plus the other non-portable flags below. The binary then only runs on CPUs like the one it was built on, and floating-point results can differ in the last bits from the standard build. |
| `EDI_NATIVE_SPEED` | `1` | With `EDI_PORTABLE=0`, adds `-O3`; `0` leaves `CXXFLAGS` at R's own default optimization level. |
| `EDI_NATIVE_LTO` | `0` | `1` adds `-flto` on top of the native-speed flags. Off by default — GCC/RcppEigen LTO builds have shown severe slowdowns on some of the small model-fit kernels. |
| `EDI_DISABLE_VECTORIZATION` | `0` | `1` adds `-DEIGEN_DONT_VECTORIZE -DEIGEN_UNALIGNED_VECTORIZE=0 -fno-tree-vectorize`, for isolating SIMD's contribution when benchmarking. |
| `EDI_DEBUG_SYMBOLS` | `0` | `1` adds `-g1 -fno-omit-frame-pointer` (profiler-friendly symbols) instead of stripping with `-g0`. |
| `EDI_UNITY` | `1` | Compiles `src/*.cpp` as ~10 merged "unity" translation units instead of one object per file, which amortizes RcppEigen's per-TU header-parsing cost. Set `0` for a targeted/incremental edit-compile loop on a single kernel file. |

With `EDI_PORTABLE=0`, the non-portable build also carries
`-march=native -mtune=native -Wno-ignored-attributes` unconditionally, plus
`-DNDEBUG -DEIGEN_NO_DEBUG` and `-fstack-protector` regardless of
`EDI_PORTABLE`. To opt into the tuned build:

```sh
EDI_PORTABLE=0 R CMD INSTALL R/EDI
```

To compare plain native versus native plus link-time optimization:

```sh
EDI_PORTABLE=0 R CMD INSTALL R/EDI
EDI_PORTABLE=0 EDI_NATIVE_LTO=1 R CMD INSTALL R/EDI
```

To benchmark the three builds back-to-back, run:

```sh
bash scripts/benchmark_build_modes.sh
```

To compare the current working tree, the current tree with vectorization
disabled, and the last committed `HEAD` snapshot across several hot C++ kernels,
run:

```sh
bash scripts/benchmark_simd_matrix.sh
```

This uses `EDI_DISABLE_VECTORIZATION=1` to add `-DEIGEN_DONT_VECTORIZE` and
`-fno-tree-vectorize` for the no-vectorization build.

To benchmark a randomization CI workload at `num_cores = 3` across the same
three build modes, run:

```sh
bash scripts/benchmark_randomization_ci_build_modes.sh
```

For linear randomization statistics (mean difference, OLS, Lin, and the
verified KK OLS one-likelihood estimator), a CI search computes one complete
zero-effect null distribution and reuses exact affine shifts for every tested
effect. To compare that reuse with the general refit-at-each-effect path over
the supported size grid, run `Rscript R/benchmark/benchmark_randomization_ci_affine_reuse.R`.

## Local performance tuning

Compiler flags aren't the only per-machine tuning `EDI` does. At runtime,
`tune_EDI_for_this_machine()` benchmarks four independent axes on your own
hardware — cold-start dispatch, warm-start dispatch, optimizer-algorithm
choice, and parallel (fork-cluster) execution — against the package's shipped
defaults, and persists only the deviations that win by a real margin (median
time at least 5% better, and by more than twice the candidate's own
interquartile spread) and pass a correctness gate (both settings are re-fit
on identical synthetic data and their outputs compared; a disagreement
discards the deviation rather than applying it):

```r
tune_EDI_for_this_machine()                    # standard effort; run on an idle machine
tune_EDI_for_this_machine(effort = "quick")    # coarser grid, fewer replicates
tune_EDI_for_this_machine(effort = "thorough") # full grid, more replicates (long duration)
```

The result is saved to a per-user config file and applied automatically the
next time `library(EDI)` loads. Use `get_local_EDI_optimization()` to inspect
what's saved and `clear_local_EDI_optimization()` to return to the shipped
defaults.

**The parallel axis is the one exception.** Its preferred core count is
*recorded only* — it is never applied automatically, at load time or
otherwise. Instead, `library(EDI)` (and a saved tuning being applied) prints
a message reporting the preferred count and telling you to opt in yourself:

```
EDI: this machine's saved tuning found parallel execution fastest at 4
cores. This is not applied automatically -- call set_num_cores(4) to opt in.
```

You still have to call `set_num_cores(4)` (or whatever count the message
names) yourself for parallel execution to actually take effect — see
"Setting a seed for reproducible output" above for why `num_cores` also
matters for reproducibility.

## Why `EDI` targets the CPU (and not GPUs, TPUs, or quantum hardware)

All of the tuning above targets the CPU. That is deliberate: for the
workloads `EDI` is built for — designed experiments with roughly n < 1,000
subjects and B < 2,000 bootstrap or randomization replicates — accelerators
cannot help:

- **The total work is milliseconds.** An OLS or GLM fit at n = 1,000, p = 10
  is ~10⁵ flops, a few microseconds on one core; B = 2,000 of them is tens of
  milliseconds single-threaded. A GPU's fixed costs — kernel launch latency,
  host↔device transfer, first-use context setup — match or exceed the entire
  job.
- **The kernels are small, double-precision, iterative, and branchy.** IRLS,
  Newton with line search, bisection CIs, Laplace-approximated mixed models,
  Cox partial likelihoods, greedy and annealing design searches are sequential
  dependency chains with data-dependent branching — the wrong shape for GPUs
  and TPUs (throughput engines for large uniform tensor work; TPUs are
  bf16/int8 matmul units). The design matrix fits in L2 cache, so memory
  bandwidth, the one thing accelerators have in abundance, is irrelevant.
- **The batch is too small to amortize anything.** Batched GPU linear algebra
  needs thousands of simultaneous matrices to saturate the device; B < 2,000
  tiny fits would leave it mostly idle.
- **Quantum hardware maps onto parts of `EDI`, but the gain is limited.** The
  model fits are not quantum targets — data loading, readout, and
  dequantization erase every claimed linear-algebra speedup at `EDI`'s `n`
  and `p`. Two things do map cleanly: the design layer's binary-allocation
  searches (`DesignFixedOptimal` and its block variant are
  cardinality-constrained QUBOs, runnable on today's annealers and Ising
  machines) and the inference layer's Monte Carlo replicate loops (the
  amplitude-estimation setting, quadratic speedup in `1/ε`). The first is at
  best competitive with the package's own MILP and C++ annealing solvers, and
  any practical win at `n` in the hundreds more likely comes from a
  quantum-*inspired* classical solver; the second needs fault-tolerant
  hardware that does not exist. See
  [`quantum_upgrade.md`](metadata/new_feature_plans/v4_0_0/quantum_upgrade.md)
  for the mapping, qubit-count estimates, and the planned optional
  QUBO-export hook.

**Where a GPU could still help.** The GPU-shaped computations are the
embarrassingly parallel outer loops: one small kernel over many independent
permutations or resamples (`ols_distr_parallel.cpp`,
`fast_wilcox_hl.cpp`, `ridit_distr_parallel.cpp`,
`kk_compound_distr_parallel.cpp`, the bootstrap loops), the pairwise-distance
and design-search kernels behind `DesignFixedOptimal`, matching, and
rerandomization, and `SimulationFramework`'s replicate loop. For simple
statistics — mean differences, fixed-design OLS, rank sums — at B well beyond
2,000, or simulation studies running thousands of full inferences, a batched
GPU implementation could beat a multi-core CPU. Inside the n < 1,000,
B < 2,000 regime, launch and transfer overhead still dominates, so this is a
future direction, not a limitation of the current design. See
[`gpu_optimizations.md`](metadata/new_feature_plans/v4_0_0/gpu_optimizations.md)
for the ranked candidates and the backend/dispatch design an optional GPU
path would need.

In this regime the costs that matter are CPU-side, and the package tunes for
them on the user's own hardware. Thread fork/join overhead versus
per-replicate work is measured directly: the parallel axis of
`tune_EDI_for_this_machine()` benchmarks bootstrap and randomization-CI
workloads across a core-count grid and finds the crossover where multi-core
beats serial on that machine, which is why parallel execution is opt-in via
`set_num_cores()` rather than always-on. The cold-start, warm-start, and
optimizer axes handle the other latency-dominated pieces the same way. The
remainder — R↔C++ dispatch overhead per call and algebraic reuse inside a
replicate loop (e.g. factoring a fixed design once) — is addressed in the
C++/Eigen kernels themselves, on top of OpenMP parallelism and the
hardware-specific compiler flags above. One library choice is left to the
user: the `XᵀX` cross-product at the heart of every IRLS/Newton iteration is
routed through whichever BLAS R is linked against (via `DSYRK`), so an
optimized BLAS (OpenBLAS, MKL, Accelerate) speeds that kernel over reference
BLAS. It is not required — at designed-experiment sizes the call is
microseconds either way — but it is free speed if your R already has one. At
designed-experiment scale, the CPU is the right hardware target, and driving
it to its ceiling is the route to speed.

## For AI agents

If you are an AI agent (Claude Code, Copilot, Codex, Cursor, Gemini, …)
working with or on EDI, start here — in this order:

1. **[`AGENTS.md`](AGENTS.md)** — repo map, entry points, how to install
   (CRAN, R-universe, GitHub), and the one hard rule (never rebuild `R/EDI`
   without being asked). `CLAUDE.md`, `GEMINI.md`, `.github/copilot-instructions.md`
   and `.cursor/rules/` all point here.
2. **[`llms.txt`](https://kapelner.github.io/EDI/llms.txt)** / **[`llms-full.txt`](https://kapelner.github.io/EDI/llms-full.txt)** —
   a summary of the package, and the entire built documentation as one
   plain-text file for a single fetch.
3. **[`capability_matrix.json`](R/dev_tests/capability_matrix.json)** —
   which inference class supports which design family × response type ×
   method, generated from the class registries (also as
   [`capability_matrix.csv`](R/dev_tests/capability_matrix.csv) /
   [`design_matrix.csv`](R/dev_tests/design_matrix.csv)).
4. **Cookbooks** — one complete, runnable design → assign → record → infer
   script per response type: [`vignette("cookbook-continuous")`](R/EDI/vignettes/cookbook-continuous.Rmd)
   and its `-incidence`, `-count`, `-proportion`, `-survival`, `-ordinal`
   siblings.
5. **Devcontainer** (`.devcontainer/`) — R, Python, every dependency,
   LaTeX, profilers and `ccache`, with both packages built; also
   `.github/workflows/copilot-setup-steps.yml` for Copilot's coding agent.
6. **[`CONTRIBUTING.md`](CONTRIBUTING.md)** — the checks required before
   starting and before pushing, the PR checklist, and the per-change-type
   protocols (new class, kernel, seeded code).

## Contributing

Issues and pull requests are welcome at
[github.com/kapelner/EDI](https://github.com/kapelner/EDI). Start with
[`CONTRIBUTING.md`](CONTRIBUTING.md) (procedure) and [`AGENTS.md`](AGENTS.md)
(repo map and conventions, e.g. never running a full package rebuild without
being asked).

Adding a new `Inference*` model (a new estimation/testing procedure for an
existing design/response-type combination) touches capability metadata,
argument checking, documentation, unit and integration tests, C++ core
hygiene, the R/Python core split, and registration in the comprehensive test
harness — it's more than just getting the point estimate right. Follow
[`metadata/contracts/new_model_creation.md`](metadata/contracts/new_model_creation.md)
end to end before opening a PR for one.

Adding or refactoring code in a file that already exists has its own, shorter
contract:
[`metadata/contracts/coverage_test_writing.md`](metadata/contracts/coverage_test_writing.md)
— how to classify a coverage gap, when to broaden an existing test instead of
adding one, what makes an assertion count (an independent reference, both
sides of a branch), and the one rule that matters most: coverage is confirmed
by a real instrumented CI measurement, never by a test that merely looks
relevant.

Adding a new `Design*` class (a new randomization scheme for an existing
timing family — fixed or sequential) touches the same breadth of wiring on
the design side: component/capability metadata via `define_design_class()`
and the design class registry, argument checking, documentation, unit and
integration tests, C++ core hygiene for designs with a compiled kernel (e.g.
`DesignFixedOptimal`'s allocation search), the R/Python core split, and
registration in the comprehensive test harness. Start from
[`vignette("extending-edi")`](R/EDI/vignettes/extending-edi.Rmd) and
[`metadata/finished_features/v1_0_0/fix_design_hierarchy.md`](metadata/finished_features/v1_0_0/fix_design_hierarchy.md)
for the architecture; there is no single step-by-step PR contract for the
design side yet (unlike `new_model_creation.md`), so treat that document's
structure as the template, adapted to `EDI_DESIGN_CLASS_REGISTRY` /
`design_class_factory.R` and the design-family rows of the comprehensive test
harness.

## License

GPL-3 — see [`LICENSE`](LICENSE).

## Citation

If you use this software, please cite it — see [`CITATION.cff`](CITATION.cff)
or, from R, run `citation("EDI")`. Every release is archived on Zenodo; the
DOI below always resolves to the latest version:
[10.5281/zenodo.22170035](https://doi.org/10.5281/zenodo.22170035).

## Lines of Code

[![Core functionality](https://img.shields.io/endpoint?url=https://gist.githubusercontent.com/kapelner/3d96a820d6b5d6fba041fc31bc9bf36a/raw/loc-badge.json)](https://gist.github.com/kapelner/3d96a820d6b5d6fba041fc31bc9bf36a#file-loc-md) [![Tests, diagnostics, benchmarks, etc](https://img.shields.io/endpoint?url=https://gist.githubusercontent.com/kapelner/3d96a820d6b5d6fba041fc31bc9bf36a/raw/loc-badge-tests.json)](https://gist.github.com/kapelner/3d96a820d6b5d6fba041fc31bc9bf36a#file-loc-md) (click either for the full per-language breakdown)
