# `ModelDiagnostics`: Per-Model Assumption Batteries, Registry-Declared

> **Release target: v1.3.0, the contract plus the Incidence GLM pilot only**
> (`release_v1_3_0.md → TODO-5..6`). v1.3.0 ships TODO-1 (decided), 2, 4, 5, 6
> and the Incidence battery (TODO-3). Everything else, the other twelve families
> of §3B, the §6 visualization layer and the full §2A battery behind every row,
> is v2.0.0 (TODO-7, TODO-8; `release_v2_0_0.md → TODO-6i`).
>
> **Depends on:** `InferenceSuite`'s shipped plumbing (registry discovery,
> per-class failure isolation, `num_cores`, `formulas`, screen/HTML reporting),
> reused rather than duplicated. Sits above `SolverDiagnostics`
> (`public_diagnostics_api_spec.md`), which owns numerical health, and shares
> its report surface: "converged fine, PH violated" is one row.
>
> **Sibling:** `model_selection_framework.md` is the relative half of model
> criticism ("which candidate fits best"); this plan is the absolute half
> ("do this model's own assumptions hold"). The sibling consumes this plan's
> typed check results as its assumption gates (§2). `design_diagnostics_framework.md`
> does the same for the design side; the two are meant to become one combined
> pre-analysis report. Global ordering: `_master.md` 5AH.
>
> **History, for the record:** split from the sibling 2026-09-02; first
> targeted v1.1.0 with a nine-family pilot; §3B/§3C/§6 added as v2.0.0 scope
> 2026-09-10; moved to v1.3.0 2026-10-20; pilot cut to Incidence 2026-10-22;
> contract decided 2026-11-27 (TODO-1).

Written 2026-09-02 (user proposal: `ModelDiagnostics(des_obj)` giving "a
whole host of model diagnostics for the different offered models, where
each model has different diagnostic checking functions based on its own
specific assumptions," across formulas `~1`, `~.`, `~.*w`,
nonparametrics).

Related:
[post_selection_inference_menu.md](../new_research_ideas/post_selection_inference_menu.md)
— the reference report on honest inference after diagnostics-gated
selection; this plan's gate constants (§2) are what make that report's
selection-inclusive test a pre-specified statistic.

## 1. Why

`InferenceSuite` reports what every applicable model *estimates*, but
nothing in the package checks whether any model's *assumptions hold* on
this data: no proportional-hazards check for the Cox classes, no
overdispersion check for the Poisson classes, no proportionality check
for the cumulative-logit classes, no calibration or residual diagnostics
anywhere user-visible. The gap matters most where the package's own
estimands lean on the outcome model — the g-computation and
marginal-estimand classes standardize over a fitted outcome model, so
that model's adequacy directly determines the estimate's quality — and
it matters for the suite's transparency story too: a table of forty
estimates is more honest when each row carries evidence about whether
its model believes in itself.

## 2. The architectural centerpiece: checks are declared, not switchboarded

**Classes declare their assumption checks the same way they declare
capabilities.** A new registry field (per class or per component, e.g.
`assumption_checks`) names each check, its applicability conditions, and
its implementation. `ModelDiagnostics$new(des_obj)` discovers applicable
classes exactly as `InferenceSuite` does, then discovers each class's
declared battery from the registry — no hand-maintained mapping from
~140 classes to their checks, and a newly added class brings its own
battery with it. A class with no declared battery fails the registry's
completeness test (every class has a §2A key; owner, 2026-11-27), so there is
no "no checks" row and no silent omission.

A check returns a **typed result** — statistic, p-value or qualitative
flag, severity, optional plot object — never free text, so the panel
renders uniformly and downstream consumers (the selection sibling's
gates; the HTML report) are mechanical.

Three contract requirements ratified 2026-09-02 (user decision, working
through the post-selection-inference mechanics with the sibling plan —
see its §5):

- **Gate thresholds are declared constants.** Each check's declaration
  carries its disqualification threshold (e.g., "Schoenfeld rejects at
  0.05 → Cox cell disqualified") as a typed field, so the sibling's
  pipeline is a pure, pre-specified function — a requirement for the
  selection-inclusive randomization statistic to be well-defined, and
  the difference between a gate and a judgment call.
- ~~**Every check carries a `blindable` tag.** Covariate-side checks
  can run treatment-blinded; treatment-side checks inherently see `w`
  and cannot; the tag partitioned each battery into a blinded and an
  unblinded tranche that the sibling's `InferencePostSelection`
  dispatched its execution path off.~~ **Removed 2026-09-06 (user
  decision, "strip blinding … it's something that will never be
  implemented"; see the sibling's §5 removal note).** Every check runs
  on the model as fitted — with `w` in it, since `w` is part of the data
  — and every check re-runs on every randomization replicate. There is
  no tag, no tranche, and no cheaper execution path to dispatch to.
- ~~**`likelihood_tier = "none"` classes never disqualify.**~~ **Amended
  2026-11-27 (owner) into the gating rule below.** Tier-"none" classes do
  have checkable conditions (§2A), and some of them can fail; what never
  fails is their randomization inference, and that holds for every class.
- **What a check gates (amended 2026-11-27, owner).** A randomization test
  of the sharp null is exact for *any* statistic that is a fixed function of
  (y, X, w) computed the same way on every redraw: a misspecified model (e.g.
  OLS on a nonlinear response) keeps the test valid and only costs power.
  So each check declares what it gates. Every output falls in one of two
  groups (decided 2026-11-29, owner; [DECISION-v1.3.0-TODO-5d](../../future_release_plans/COMPLETED_DECISIONS.md#DECISION-v1.3.0-TODO-5d)):
  - **Model-based outputs** (what "the asymptotic outputs" means throughout
    this plan): Wald / score / LR / gradient p-values and the CIs that invert
    them, Bartlett-corrected LR, and every bootstrap p-value and CI
    (nonparametric, parametric, BCa, m-out-of-n, subsampling, jackknife). A
    bootstrap resamples the fitted model's estimator, so a misspecified model
    leaves it targeting the wrong quantity or with the wrong spread.
  - **Design-based and exact outputs**: randomization p-values and CIs, and
    exact conditional tests and their CIs (Fisher, exact binomial, Zhang,
    and any other exact permutation-distribution output), whose validity
    comes from the randomization or the conditioning, not from the model.
  - **Assumption checks** (every §2A check except the computability ones)
    gate the **model-based outputs** only. On the design-based and exact
    outputs a crossed threshold is a `warning` (lost power; and for an
    inverted CI, the effect model, e.g. a constant shift, may not hold),
    never a disqualification.
  - **Computability checks** (`separation`, `statistic_computable` and
    `statistic_deterministic` in §2A, plus SolverDiagnostics' convergence
    and multiple-optima rows) gate **all** outputs, the
    design-based and exact ones included: a statistic that is NA on some redraws, or
    depends on the optimizer's path, breaks the randomization test itself
    (cf. v1.1.0-TODO-270). Their data come from the actual randomization
    run (decided 2026-11-29, owner; [DECISION-v1.3.0-TODO-5i](../../future_release_plans/COMPLETED_DECISIONS.md#DECISION-v1.3.0-TODO-5i)):
    the NA count is read from the run's cached redraws, and the determinism
    check re-evaluates 5 of the run's assignment vectors against their
    cached values. ModelDiagnostics draws no redraws of its own.
  - **Implementation note (2026-11-29; no-C++ scope pending [DECISION-v1.3.0-TODO-5j](../../future_release_plans/PENDING_DECISIONS.md#DECISION-v1.3.0-TODO-5j)).**
    Both computability checks need only what the R layer already keeps, so
    v1.3.0 changes no C++:
    - `get_randomization_distribution_prefix()` caches every redraw's
      statistic in `rand_distr_cache`, keyed by the run's cache key
      (`R/EDI/R/inference_all_abstract_rand.R:1164-1192`); a failed redraw
      stays in the vector as a non-finite value, and
      `compute_two_sided_randomization_pval_from_t0s()` (`:1108`) already
      counts the finite ones.
    - The run's assignment vectors are rebuilt exactly from its draw seed
      (`generate_permutations(r)`) or are the user's `permutations`; the
      determinism check re-evaluates 5 of them through
      `approximate_randomization_distribution_beta_hat_T(permutations = ...)`,
      the same kernels the run used.
    - New, R only: a package-internal accessor on the inference object
      returning, per cache key, the number of draws, the number of
      non-finite draws and the permutation signature (the cache lives in
      `private$cached_values`).
    - Sequential MC early stopping: the run can stop before r draws; the
      count is over the draws actually made, the ones its p-value used.
    - Randomization CI search: one cache key per delta evaluated; the CI's
      `statistic_computable` row is the non-finite count summed over every
      delta the search evaluated.
    - Not in v1.3.0: *why* a redraw failed (non-convergence, separation,
      singular Hessian, iteration cap). The kernels return only the
      statistic; a per-redraw status code would change every kernel's return
      type. If wanted later it belongs with `SolverDiagnostics`
      (`public_diagnostics_api_spec.md`), the per-fit solver-status layer.
  - The sibling plan's guaranteed fallback is therefore any class's
    randomization inference that passes the computability checks; a
    tier-"none" class (no optimizer) always does.
  - **A check that errors (decided 2026-11-29, owner; [DECISION-v1.3.0-TODO-5f](../../future_release_plans/COMPLETED_DECISIONS.md#DECISION-v1.3.0-TODO-5f)).**
    Its row has `status = "error"`, the condition's message and class, and
    severity NA. A computability check that errors counts as a `failure`
    and gates every output: if the package cannot tell whether the statistic
    is computable, it cannot vouch for the randomization test. An assumption
    check that errors gates nothing, is left out of its cell's Holm family,
    and is shown in the report as "check could not run".

**User-settable thresholds (decided 2026-11-27, owner; [DECISION-v1.3.0-TODO-5a](../../future_release_plans/COMPLETED_DECISIONS.md#DECISION-v1.3.0-TODO-5a)).**
Each check's declared constant is only its default. The user overrides it
on the diagnostics run, never on the inference classes:
`ModelDiagnostics$new(des_obj, thresholds = list(<check_id> = <value>))`,
with the same argument on the sibling's selection constructor and on any
per-object entry point (e.g. `inf$compute_assumption_checks(thresholds = ...)`).
The list has two levels: a top-level check id applies to every class in the
run that declares that check (check ids are shared across classes by the
hybrid registry), and a top-level class key, written as the class name
without its `Inference` prefix, holds that class's exceptions:

```r
ModelDiagnostics$new(des_obj, thresholds = list(
	calibration    = c(warning = 0.10, failure = 0.01), # both cutoffs, every class that runs it
	link_linearity = 0.10,
	IncidLogBinomial = list(link_boundary = 0.995) # this class only
))
```

Check ids are lower snake_case (enforced when the registry is built) and
class keys start with an upper-case letter, so a top-level key is never
ambiguous. Precedence for one (class, check) cell: the class entry, then the
check-wide entry, then the declared constant. Errors, all on exact match with no partial matching: an unknown
check id; a class key that names no class in this run (e.g. one that does
not apply to the response type); a check the named class does not declare.
The report prints every overridden cell, its value and its source.

- **Value form** (owner, 2026-11-27): a single number sets the `failure`
  cutoff and leaves `warning` at its declared default; a named vector sets
  either or both, `c(warning = 0.10, failure = 0.01)`. A p-value check also
  accepts `min_effect` (2026-11-29), `c(failure = 0.01, min_effect = 0.10)`;
  `min_effect = 0` turns the practical-significance condition off for that
  check, and `min_effect` on a magnitude check errors. The names must be
  exactly `warning` / `failure` / `min_effect`; an unnamed vector errors. Each
  check declares its direction (a p-value check fails when *below* the
  cutoff, a magnitude check such as separation or link boundary when
  *above*), and a pair whose `warning` cutoff is more severe than its
  `failure` cutoff in that direction errors.

- **Every class has a row** (owner, 2026-11-27): the declared defaults
  table (§2A) has a key for all 103 concrete classes, and the registry's
  completeness test requires one for every class, so a new class without
  checks fails the test instead of passing silently. (Earlier the same day a
  missing key meant "no declared checks" for the tier-"none" classes; that
  was superseded once every class got a row.)
- **No global option** (owner, 2026-11-27): there is no
  `options()` setting for thresholds, not even as a session default. The
  `thresholds` argument and the declared constants are the only sources, so
  the object is the record: the values are pre-specified, shown in the
  report, and travel with the object to parallel workers and every
  randomization replicate.

**Multiple testing: Holm (decided 2026-11-29, owner; [DECISION-v1.3.0-TODO-5b](../../future_release_plans/COMPLETED_DECISIONS.md#DECISION-v1.3.0-TODO-5b)).**
Within each (class × formula cell), the p-value checks that ran (status `ok`
or `flagged`; `error`, `not_applicable` and `not_implemented` rows are left
out) form one family. Their p-values are Holm-adjusted (`p.adjust(method =
"holm")`) and each adjusted p-value is compared with that check's own
`warning` and `failure` cutoffs, including the warning-only (`pw`) checks.
With the default cutoffs this is exactly Holm's procedure, controlling the
cell's familywise error at 0.05 for failures and 0.10 for warnings; with
user cutoffs that differ across checks it is the same comparison against
each check's own cutoff. Magnitude checks are not adjusted. The family is
the cell, not the class and not the run: each cell is a separate analysis
the user may pre-specify, and pooling across formula cells or classes would
make one class's verdict depend on which others happened to apply. The
result row carries both `p_value` (raw) and `p_value_adjusted`, and the
report shows both. Without this, a class with three checks over four formula
cells fails something on clean data far more often than 5%.

**Practical significance (decided 2026-11-29, owner; [DECISION-v1.3.0-TODO-5c](../../future_release_plans/COMPLETED_DECISIONS.md#DECISION-v1.3.0-TODO-5c)).**
Goodness-of-fit tests reject trivial departures at n in the thousands
(Hosmer–Lemeshow, Brant, Schoenfeld) and miss large ones at n = 30. So every
p-value check also declares an **effect statistic**, a measure of how large
the departure is on a scale a user can judge (e.g. the largest calibration
error in probability, a dispersion ratio, an SE ratio), and a default
**`min_effect`**. A p-value check reaches a level only when both conditions
hold: its Holm-adjusted p-value is below that level's cutoff **and** its
effect statistic is at least `min_effect`. A significant but negligible
departure is `ok` and the report says so ("detectable, below the practical
threshold"). The effect statistic must not depend on the treatment
coefficient's magnitude or p-value (§5 rule 1): it is unchanged when only
`w`'s coefficient moves. Magnitude checks already are effect sizes and are
unchanged. The result row gains `effect` and `min_effect`. `min_effect` is
overridable like the cutoffs (value form below). The declared effect
statistic and default `min_effect` of each p-value check are in §2B
(proposed, pending [DECISION-v1.3.0-TODO-5e](../../future_release_plans/PENDING_DECISIONS.md#DECISION-v1.3.0-TODO-5e)).
A large effect with a non-significant p-value is an "underpowered" warning
(§2B, small n).

Checks run across the same formula grid the sibling plan uses (`~w`,
`~w + .`, `~w * .`, splines): an assumption can hold under one specification
and fail under another, and the panel should show that per cell.

## 2A. Declared default thresholds (decided 2026-11-27, owner)

These are the declared constants that `thresholds` overrides (§2,
[DECISION-v1.3.0-TODO-5a](../../future_release_plans/COMPLETED_DECISIONS.md#DECISION-v1.3.0-TODO-5a)).
Keys follow §2: the class name without `Inference`, then the check id.

- **Direction.** A p-value check fails when the p-value is *below* its
  cutoff. A magnitude check fails when the statistic is *above* it
  (separation, link_boundary, influence, dependence_sensitivity,
  quantile_crossing, quantile_ties, skew_vs_n, ties_share, zero_cells,
  statistic_computable, statistic_deterministic) or, for the minimum
  checks, *below* it (min_expected_cell, n_at_risk, sparse_categories,
  n_pairs; variance_positive fails at or below 0, and variance_component warns at or below 1e-8 relative to the outcome-scale variance (§2B)). `warning = NA` means the
  check has no warning level. Each check declares its direction in the registry.
- **Gates (§2).** `separation`, `statistic_computable` and
  `statistic_deterministic` are computability checks and gate every output; every other check gates the model-based outputs only (asymptotic,
  Bartlett and bootstrap) and is a `warning` on the design-based and exact
  outputs (randomization, exact tests).
- **`failure = NA` means warning only:** the check is reported, can reach
  `warning`, and can never disqualify. Used where the class's SEs are already
  robust to the violation (quasi / robust Poisson, HurdlePoisson's robust
  tests, HC and robust regression), and where a violation changes what the
  estimate means but not the test's validity (the warning-only rows of the
  tier-"none" block).
- **Every p-value check defaults to `warning = 0.10, failure = 0.05`**,
  compared against its Holm-adjusted p-value (§2, multiple testing), and
  also needs its effect statistic at or above its declared `min_effect`
  (§2B). `p` and `pw` below set only the two cutoffs; `min_effect` is
  declared per check, not per class.
- **Every class has a key** (all 103 concrete classes, 2026-11-27); the
  completeness test requires one for every class, so a new class without a
  row fails it.
- **Release split (amended 2026-11-29, owner).** The whole table, all 103
  rows, ships in v1.3.0 as the registry's declared defaults, so the
  completeness test runs from v1.3.0 on unchanged. Only the six Incidence
  rows' checks are implemented then (TODO-3); every other check returns a
  typed row with `status = "not_implemented"` (severity NA, gates nothing,
  shown in the report) until its family lands in the v2.0.0 rollout (TODO-7).
  A `thresholds` override naming such a check is accepted, since the check is
  declared. A row changes only by owner decision.

```r
p  = c(warning = 0.10, failure = 0.05)   # every p-value check
pw = c(warning = 0.10, failure = NA)     # p-value check, warning only

default_thresholds = list(

	# ---- Incidence GLM (the v1.3.0 pilot) ----
	# separation (mag): largest |coefficient|. failure = EDI_SEPARATION_THRESHOLD (1e6), so it agrees with
	# the internal guard; warning at 10 on the link scale (quasi-separation).
	# link_boundary (mag): largest fitted probability, log and identity links only.
	IncidLogRegr                = list(separation = c(warning = 10, failure = 1e6), calibration = p, link_linearity = p),
	IncidProbitRegr             = list(separation = c(warning = 10, failure = 1e6), calibration = p, link_linearity = p),
	IncidLogBinomial            = list(separation = c(warning = 10, failure = 1e6), calibration = p, link_linearity = p, link_boundary = c(warning = 0.99, failure = 0.999)),
	IncidBinomialIdentityRiskDiff = list(separation = c(warning = 10, failure = 1e6), calibration = p, link_linearity = p, link_boundary = c(warning = 0.99, failure = 0.999)),
	IncidModifiedPoisson        = list(separation = c(warning = 10, failure = 1e6), calibration = p, link_linearity = p, link_boundary = c(warning = 0.99, failure = 0.999)),
	IncidKKModifiedPoisson      = list(separation = c(warning = 10, failure = 1e6), calibration = p, link_linearity = p, link_boundary = c(warning = 0.99, failure = 0.999)),

	# ---- Cox PH / stratified Cox ----
	SurvivalCoxPHRegr           = list(proportional_hazards = p, functional_form = p),
	SurvivalStratCoxPHRegr      = list(proportional_hazards = p, functional_form = p),
	SurvivalKKLWACoxPHIVWC      = list(proportional_hazards = p, functional_form = p, component_heterogeneity = p),
	SurvivalKKLWACoxPHOneLik    = list(proportional_hazards = p, functional_form = p),
	SurvivalKKStratCoxPHIVWC    = list(proportional_hazards = p, functional_form = p, component_heterogeneity = p),
	SurvivalKKStratCoxPHOneLik  = list(proportional_hazards = p, functional_form = p),

	# ---- Poisson / quasi-Poisson / robust Poisson ----
	CountPoisson                = list(overdispersion = p,  zero_inflation = p, functional_form = p),
	CountQuasiPoisson           = list(overdispersion = pw, zero_inflation = p, functional_form = p),
	CountRobustPoisson          = list(overdispersion = pw, zero_inflation = p, functional_form = p),
	CountKKCondPoissonOneLik    = list(overdispersion = p,  zero_inflation = p, functional_form = p),

	# ---- Negative binomial / zero-inflated / hurdle ----
	CountNegBin                 = list(dispersion_adequacy = p, zero_inflation = p, functional_form = p),
	CountZeroInflatedNegBin     = list(dispersion_adequacy = p, mixture_support = p, functional_form = p),
	CountZeroInflatedPoisson    = list(overdispersion = p, mixture_support = p, functional_form = p),
	CountHurdleNegBin           = list(dispersion_adequacy = p, mixture_support = p, functional_form = p),
	CountHurdlePoisson          = list(overdispersion = pw, mixture_support = p, functional_form = p),  # robust tests by default (DECISION-v1.1.0-TODO-174)
	CountKKHurdlePoissonIVWC    = list(overdispersion = p, mixture_support = p, functional_form = p, component_heterogeneity = p),
	CountKKHurdlePoissonOneLik  = list(overdispersion = p, mixture_support = p, functional_form = p),

	# ---- Ordinal regression ----
	# parallel_lines = Brant; only the proportional-odds and adjacent-category members.
	OrdinalPropOddsRegr         = list(parallel_lines = p, category_collapsibility = p),
	OrdinalAdjCatLogitRegr      = list(parallel_lines = p, category_collapsibility = p),
	OrdinalKKCondAdjCatLogitRegr = list(parallel_lines = p, category_collapsibility = p),
	OrdinalCauchitRegr          = list(category_collapsibility = p, link_linearity = p),
	OrdinalCloglogRegr          = list(category_collapsibility = p, link_linearity = p),
	OrdinalOrderedProbitRegr    = list(category_collapsibility = p, link_linearity = p),
	OrdinalStereotypeLogitRegr  = list(category_collapsibility = p, link_linearity = p),
	OrdinalContRatioRegr        = list(category_collapsibility = p, link_linearity = p),   # never Brant

	# ---- OLS / robust ----
	# influence (mag): largest Cook's distance. Under HC / robust SEs heteroskedasticity is warning only.
	ContinOLS                   = list(heteroskedasticity = p,  residual_structure = p, influence = c(warning = 0.5, failure = 1)),
	ContinKKOLSIVWC             = list(heteroskedasticity = p,  residual_structure = p, influence = c(warning = 0.5, failure = 1), component_heterogeneity = p),
	ContinKKOLSOneLik           = list(heteroskedasticity = p,  residual_structure = p, influence = c(warning = 0.5, failure = 1)),
	ContinLin                   = list(heteroskedasticity = pw, residual_structure = p, influence = c(warning = 0.5, failure = 1)),
	ContinRobustRegr            = list(heteroskedasticity = pw, residual_structure = p, influence = c(warning = 0.5, failure = NA)),
	ContinKKRobustRegrIVWC      = list(heteroskedasticity = pw, residual_structure = p, influence = c(warning = 0.5, failure = NA), component_heterogeneity = p),
	ContinKKRobustRegrOneLik    = list(heteroskedasticity = pw, residual_structure = p, influence = c(warning = 0.5, failure = NA)),

	# ---- Beta / ZOIB / fractional logit ----
	PropBetaRegr                = list(boundary_mass = p, precision_submodel = p),
	PropZeroOneInflatedBetaRegr = list(boundary_mass = p, precision_submodel = p),
	PropFractionalLogit         = list(boundary_mass = p, link_linearity = p),

	# ---- GEE (quasi tier) ----
	CountPoissonKKGEE           = list(working_correlation = p),
	IncidKKGEE                  = list(working_correlation = p),
	OrdinalKKGEE                = list(working_correlation = p),
	PropKKGEE                   = list(working_correlation = p),

	# ---- GLMM ----
	ContinKKGLMM                = list(random_effect_distribution = p, variance_component = c(warning = 0, failure = NA)),
	CountKKGLMM                 = list(random_effect_distribution = p, variance_component = c(warning = 0, failure = NA)),
	OrdinalKKGLMM               = list(random_effect_distribution = p, variance_component = c(warning = 0, failure = NA)),
	OrdinalKKCLMM               = list(random_effect_distribution = p, variance_component = c(warning = 0, failure = NA)),
	OrdinalKKCLMMCauchit        = list(random_effect_distribution = p, variance_component = c(warning = 0, failure = NA)),
	OrdinalKKCLMMCloglog        = list(random_effect_distribution = p, variance_component = c(warning = 0, failure = NA)),
	OrdinalKKCLMMProbit         = list(random_effect_distribution = p, variance_component = c(warning = 0, failure = NA)),
	PropKKGLMM                  = list(random_effect_distribution = p, variance_component = c(warning = 0, failure = NA)),
	SurvivalGLMMWeibullFrailtyLoggammaIVWC   = list(random_effect_distribution = p, variance_component = c(warning = 0, failure = NA), cox_snell_fit = p, component_heterogeneity = p),
	SurvivalGLMMWeibullFrailtyLoggammaOneLik = list(random_effect_distribution = p, variance_component = c(warning = 0, failure = NA), cox_snell_fit = p),
	SurvivalGLMMWeibullFrailtyNormalIVWC     = list(random_effect_distribution = p, variance_component = c(warning = 0, failure = NA), cox_snell_fit = p, component_heterogeneity = p),
	SurvivalGLMMWeibullFrailtyNormalOneLik   = list(random_effect_distribution = p, variance_component = c(warning = 0, failure = NA), cox_snell_fit = p),

	# ---- Weibull parametric survival ----
	SurvivalWeibullRegr         = list(cox_snell_fit = p, loglog_linearity = p),
	SurvivalKKWeibullMarginal   = list(cox_snell_fit = p, loglog_linearity = p),

	# ---- Dependent-censoring transform ----
	# dependence_sensitivity (mag): largest shift in the estimate across the dependence-parameter range, in SE units.
	SurvivalDepCensTransformRegr = list(dependence_sensitivity = c(warning = 0.5, failure = 1), transform_gof = p),

	# ---- Conditional logistic, matched sets ----
	IncidKKCondLogitIVWC        = list(within_set_balance = p, conditional_calibration = p, component_heterogeneity = p),
	IncidKKCondLogitOneLik      = list(within_set_balance = p, conditional_calibration = p),
	IncidKKCondLogitGLMMIVWC    = list(within_set_balance = p, conditional_calibration = p, component_heterogeneity = p),
	IncidKKCondLogitGLMMOneLik  = list(within_set_balance = p, conditional_calibration = p),

	# ---- Quantile regression, joint likelihood ----
	# quantile_crossing (mag): share of observations whose fitted quantiles cross.
	ContinKKQuantileRegrOneLik  = list(quantile_crossing = c(warning = 0.01, failure = 0.05), pinball_gof = p),
	PropKKQuantileRegrOneLik    = list(quantile_crossing = c(warning = 0.01, failure = 0.05), pinball_gof = p),

	# ---- Tier "none" (§3C): detections with real failure cutoffs (gate asymptotic outputs) ----
	# component_heterogeneity (p): matched-pairs vs reservoir estimates differ (Cochran Q); every IVWC class.
	# min_expected_cell / n_at_risk (min count, fail BELOW); quantile_ties = share of y tied at the fitted
	# quantile (fails ABOVE); skew_vs_n = 25 * skewness^2 / n, Cochran's rule (fails ABOVE 1).
	AllSimpleMeanDiffPooledVar  = list(equal_variance = p),
	AllSimpleAverageDiff        = list(skew_vs_n = c(warning = 0.5, failure = 1)),
	AllKKMeanDiffIVWC           = list(component_heterogeneity = p),
	IncidWald                   = list(min_expected_cell = c(warning = 10, failure = 5)),
	IncidRiskDiff               = list(min_expected_cell = c(warning = 10, failure = 5)),
	SurvivalKMDiff              = list(n_at_risk = c(warning = 20, failure = 10), differential_censoring = p),
	SurvivalRestrictedMeanDiff  = list(n_at_risk = c(warning = 20, failure = 10), differential_censoring = p),
	ContinQuantileRegr          = list(quantile_ties = c(warning = 0.05, failure = 0.20)),
	PropQuantileRegr            = list(quantile_ties = c(warning = 0.05, failure = 0.20)),
	ContinKKQuantileRegrIVWC    = list(quantile_ties = c(warning = 0.05, failure = 0.20), component_heterogeneity = p),
	PropKKQuantileRegrIVWC      = list(quantile_ties = c(warning = 0.05, failure = 0.20), component_heterogeneity = p),
	# g-computation wrappers run their outcome model's checks (logit; proportional odds; fractional logit)
	IncidGCompRiskDiff          = list(separation = c(warning = 10, failure = 1e6), calibration = p, link_linearity = p),
	IncidGCompRiskRatio         = list(separation = c(warning = 10, failure = 1e6), calibration = p, link_linearity = p),
	IncidKKGCompRiskDiff        = list(separation = c(warning = 10, failure = 1e6), calibration = p, link_linearity = p),
	IncidKKGCompRiskRatio       = list(separation = c(warning = 10, failure = 1e6), calibration = p, link_linearity = p),
	OrdinalGCompMeanDiff        = list(parallel_lines = p, category_collapsibility = p),
	PropGCompMeanDiff           = list(boundary_mass = p, link_linearity = p),

	# ---- Tier "none" (§3C): warning only (the test stays valid; the estimate's meaning or power changes) ----
	# equal_shape (Fligner-Killeen p): Hodges-Lehmann reads as a shift only under equal shape.
	# or_homogeneity (Breslow-Day / Tarone p): the common OR summarizes nothing when it fails.
	# ties_share = share of tied observations (fails ABOVE); sparse_categories = smallest category count
	# (fails BELOW); zero_cells = number of empty cells (warns ABOVE 0).
	AllSimpleWilcox             = list(equal_shape = pw, ties_share = c(warning = 0.25, failure = NA)),
	AllKKWilcoxIVWC             = list(equal_shape = pw, ties_share = c(warning = 0.25, failure = NA), component_heterogeneity = p),
	OrdinalJonckheereTerpstraTest = list(ties_share = c(warning = 0.25, failure = NA), sparse_categories = c(warning = 10, failure = NA)),
	OrdinalRidit                = list(ties_share = c(warning = 0.25, failure = NA), sparse_categories = c(warning = 10, failure = NA)),
	OrdinalPairedSignTest       = list(ties_share = c(warning = 0.25, failure = NA)),   # share of zero differences
	SurvivalLogRank             = list(differential_censoring = p, proportional_hazards = pw, ties_share = c(warning = 0.25, failure = NA)),
	SurvivalGehanWilcox         = list(differential_censoring = p, ties_share = c(warning = 0.25, failure = NA)),
	SurvivalKKRankRegrIVWC      = list(differential_censoring = p, ties_share = c(warning = 0.25, failure = NA), component_heterogeneity = p),
	IncidCMH                    = list(or_homogeneity = pw),
	IncidExactBinomial          = list(zero_cells = c(warning = 0, failure = NA)),
	IncidExactFisher            = list(zero_cells = c(warning = 0, failure = NA)),
	IncidExactZhang             = list(zero_cells = c(warning = 0, failure = NA)),
	IncidMiettinenNurminenRiskDiff = list(zero_cells = c(warning = 0, failure = NA)),   # score-type: zero cells only warn
	IncidNewcombeRiskDiff       = list(zero_cells = c(warning = 0, failure = NA)),
	IncidKKNewcombeRiskDiff     = list(zero_cells = c(warning = 0, failure = NA), component_heterogeneity = p),  # heterogeneity only if it combines matched + reservoir: verify at implementation
	IncidExtendedRobins         = list(or_homogeneity = pw),   # RBG variance holds for sparse or large strata

	# ---- Tier "none" (§3C): further rows with failure cutoffs (gate asymptotic outputs) ----
	# n_pairs = number of matched pairs (fails BELOW); variance_positive = the adjusted variance estimate
	# (fails at or below 0; no warning level).
	BaiAdjustedTKK14            = list(n_pairs = c(warning = 20, failure = 10), variance_positive = c(warning = NA, failure = 0)),
	BaiAdjustedTKK21            = list(n_pairs = c(warning = 20, failure = 10), variance_positive = c(warning = NA, failure = 0)),
	OrdinalPartialProportionalOddsRegr = list(parallel_lines = p, category_collapsibility = p),   # Brant on the PO-constrained covariates

	# ---- Randomization-only user statistic: computability checks (gate ALL outputs) ----
	# statistic_computable = share of redraws where the statistic is NA / non-finite (fails ABOVE 0);
	# statistic_deterministic = largest |difference| between two calls on the same (y, X, w) (fails ABOVE 0).
	RandCustom                  = list(statistic_computable = c(warning = NA, failure = 0), statistic_deterministic = c(warning = NA, failure = 0))
	# Every class has a key; the completeness test requires one for every class.
)
```

## 2B. Check catalogue (added 2026-11-29, owner; effect statistics and `min_effect` proposed, pending [DECISION-v1.3.0-TODO-5e](../../future_release_plans/PENDING_DECISIONS.md#DECISION-v1.3.0-TODO-5e))

Every check id used in §2A, defined once. The registry's shared check lists
(§2, hybrid registry) are built from this table; a check id used in §2A and
missing here, or listed here and used nowhere, fails the completeness test.

- **Kind.** `p`: a p-value check (Holm-adjusted within the cell, §2, and
  needs its effect statistic at or above `min_effect`). `mag`: a magnitude
  check whose statistic is compared directly with the §2A cutoffs; ↑ fails
  when above, ↓ when below.
- **Gate.** `model`: gates the model-based outputs (asymptotic, Bartlett,
  bootstrap) and warns on the design-based and exact ones. `all`: a
  computability check, gates every output.
- **SE ratio** is the treatment coefficient's robust (sandwich or cluster)
  SE over its model-based SE: it measures how far the violation moves the
  inference the check gates without using the coefficient itself. A ratio
  `min_effect` is two-sided (`1.5` means outside [1/1.5, 1.5]).
- References marked † are `NEEDS VERIFICATION` (see References).

| Check id | Kind | Gate | Statistic / test | Effect statistic, default `min_effect` | Reference |
|---|---|---|---|---|---|
| `separation` | mag ↑ | all | largest absolute coefficient on the link scale; the internal `is_separated_coefficient_magnitude()` guard | — | `EDI_SEPARATION_THRESHOLD` |
| `statistic_computable` | mag ↑ | all | number of redraws whose statistic is NA or non-finite in the actual randomization run (its cached redraw vector in `rand_distr_cache`, NAs kept as non-finite entries); no separate redraws. Before that run exists the row is `not_applicable` ("computed with the randomization run") | — | — |
| `statistic_deterministic` | mag ↑ | all | largest absolute difference, above a 1e-8 relative tolerance, between the statistic re-evaluated on the observed data and on k = 5 of the run's own assignment vectors and the values the run cached for them. These 5 re-evaluations are the only extra fits the computability checks cost. Catches start- or warm-start-dependent optimizers (they drift on nearly every redraw); a rare nondeterminism (e.g. 1 evaluation in 1,000) can escape it | — | — |
| `calibration` | p | model | Hosmer–Lemeshow over risk deciles | largest absolute observed − predicted probability over deciles, 0.05 | Hosmer & Lemeshow 1980 † |
| `conditional_calibration` | p | model | Hosmer–Lemeshow-type statistic grouped within matched sets | as `calibration`, within sets, 0.05 | † (to define) |
| `link_linearity` | p | model | LR test of the model against one with a natural spline on each continuous covariate | largest change in fitted mean (probability for binary / ordinal / proportion), 0.05 | † |
| `functional_form` | p | model | spline LR test as `link_linearity`; Cox: cumulative martingale-residual test | largest change in fitted mean in outcome SDs (Cox: in linear predictor SDs), 0.10 | Lin, Wei & Ying 1993 † |
| `loglog_linearity` | p | model | LR test of the Weibull baseline against a flexible spline baseline | largest change in fitted log cumulative hazard, 0.10 | Royston & Parmar 2002 † |
| `proportional_hazards` | p | model | global scaled-Schoenfeld test | hazard ratio in the last vs first quarter of event times, any covariate, 1.25 | Grambsch & Therneau 1994 † |
| `overdispersion` | p | model | Cameron–Trivedi auxiliary regression | Pearson χ² / df, 1.5 | Cameron & Trivedi 1990 † |
| `dispersion_adequacy` | p | model | Pearson χ² by fitted-mean decile against the NB2 variance function | observed over model-implied variance, 1.5 | † |
| `zero_inflation` | p | model | score test for zero inflation | observed over expected zero count, 1.25 | van den Broek 1995; Ridout, Hinde & Demétrio 2001 † |
| `mixture_support` | p | model | observed vs fitted zero count of the mixture / hurdle, parametric-bootstrap calibrated | observed over expected zero count, 1.25 | † |
| `parallel_lines` | p | model | Brant test | largest deviation of a cutpoint-specific coefficient from the common one, log-odds, 0.25 | Brant 1990 † |
| `category_collapsibility` | p | model | Hausman-type comparison of coefficients after merging each pair of adjacent categories | largest coefficient change, log-odds, 0.25 | † |
| `heteroskedasticity` | p | model | studentized Breusch–Pagan | SE ratio, 1.2 | Breusch & Pagan 1979; Koenker 1981 † |
| `residual_structure` | p | model | D'Agostino–Pearson K² on the residuals | absolute residual skewness, 1.0 | D'Agostino & Pearson 1973 † |
| `influence` | mag ↑ | model | largest Cook's distance | — | Cook 1977 † |
| `boundary_mass` | p | model | Pearson test of observed vs expected counts at 0 and 1 | observed over expected share at a boundary, 1.25 | † |
| `precision_submodel` | p | model | LR test of constant precision against precision on the covariates | SE ratio, 1.2 | Ferrari & Cribari-Neto 2004 † |
| `link_boundary` | mag ↑ | model | largest fitted probability (log and identity links) | — | — |
| `working_correlation` | p | model | Rotnitzky–Jewell comparison of model-based and robust variance | SE ratio, 1.2 | Rotnitzky & Jewell 1990 † |
| `random_effect_distribution` | p | model | Shapiro–Wilk on the predicted random effects (known to be weak; report says so) | absolute skewness of predicted random effects, 1.0 | † |
| `variance_component` | mag ↓ | model | the estimated random-effect variance (frailty variance for the Weibull frailty classes); warns when it sits at the zero boundary (at or below 1e-8 relative to the outcome-scale variance), where the fit has collapsed to the fixed-effects model and its boundary SEs are unreliable; never fails. Changed 2026-11-29 from a p-value check, whose small p ("the variance is not zero") is not a failure | — | Self & Liang 1987 † (boundary behaviour) |
| `cox_snell_fit` | p | model | censoring-adjusted test of the Cox–Snell residuals against a unit exponential | largest vertical gap between their cumulative hazard and the identity line, 0.10 | Cox & Snell 1968 † |
| `dependence_sensitivity` | mag ↑ | model | largest shift in the treatment estimate as the copula dependence parameter runs over its declared range, in units of the estimate's SE, `max |Δβ̂| / SE`; a shift in SE units does not grow with the coefficient's size (§5 rule 1). Changed 2026-11-29 from a relative change | — | — |
| `transform_gof` | p | model | **to define** (§3B: no established test; likely parametric-bootstrap calibration) | TBD | — |
| `within_set_balance` | p | model | permutation test of within-set covariate differences | largest absolute standardized mean difference, 0.10 | — |
| `quantile_crossing` | mag ↑ | model | share of observations whose fitted quantiles at adjacent τ cross | — | — |
| `pinball_gof` | p | model | lack-of-fit test against a spline-augmented quantile model | relative pinball-loss reduction (R¹ gain), 0.05 | Koenker & Machado 1999; He & Zhu 2003 † |
| `quantile_ties` | mag ↑ | model | share of observations equal to the estimated quantile, either arm | — | — |
| `component_heterogeneity` | p | model | Cochran's Q (1 df) between the matched-pair and reservoir estimates | I², 0.50 | Higgins & Thompson 2002 † |
| `equal_variance` | p | model | Brown–Forsythe test | arm SD ratio, 1.5 | Brown & Forsythe 1974 † |
| `skew_vs_n` | mag ↑ | model | Cochran's rule: 25 γ₁² / n over each arm (γ₁ the arm's skewness), the larger arm value; above 1 the arm is smaller than the rule asks | — | Cochran 1977 † |
| `min_expected_cell` | mag ↓ | model | smallest expected count of the 2×2 table under independence | — | — |
| `n_at_risk` | mag ↓ | model | number at risk in the smaller arm at the last time used (the reported time for KM, τ for RMST) | — | — |
| `differential_censoring` | p | model | log-rank test on the censoring times (event as censored) between arms | absolute difference in censoring proportion, 0.10 | — |
| `n_pairs` | mag ↓ | model | number of matched pairs | — | — |
| `variance_positive` | mag ↓ | model | the adjusted-t variance estimate; fails at or below 0 | — | Bai, Romano & Shaikh 2022 † |
| `equal_shape` | p | model | Fligner–Killeen test after centring each arm at its median | arm IQR ratio, 1.5 | Fligner & Killeen 1976 † |
| `ties_share` | mag ↑ | model | share of observations in tied groups (event times for survival) | — | — |
| `sparse_categories` | mag ↓ | model | smallest per-arm count over outcome categories | — | — |
| `or_homogeneity` | p | model | Breslow–Day with Tarone's correction | largest over smallest stratum odds ratio, 2.0 | Breslow & Day 1980; Tarone 1985 † |
| `zero_cells` | mag ↑ | model | number of zero cells in the (stratified) 2×2 table | — | — |

**Small n (decided 2026-11-29, owner; [DECISION-v1.3.0-TODO-5h](../../future_release_plans/COMPLETED_DECISIONS.md#DECISION-v1.3.0-TODO-5h)).**
A p-value check whose effect statistic is at least **twice** `min_effect`
(on a ratio scale, at least `min_effect` squared, e.g. 2.25 for 1.5) but whose
adjusted p-value does not cross the warning cutoff is a `warning` labelled
"underpowered: large departure, not significant". It never fails and gates
nothing beyond what any warning does, so a small study still sees a big
departure it could not test.

## 3. Pilot families (the original nine; only Incidence ships in v1.3.0)

Full rollout is per-class work tracked like the path audit's per-class
metadata was; the pilot tranche (TODO-3) is:

| Class family | Assumption checks |
|---|---|
| Cox PH / stratified Cox | proportional hazards via scaled Schoenfeld residuals (Grambsch–Therneau); covariate functional form |
| Poisson / quasi-Poisson | overdispersion tests (Cameron–Trivedi); zero-inflation check against the observed zero count |
| Negative binomial / ZINB / hurdle | dispersion-parameter adequacy; mixture-component support |
| Logistic / probit | separation — surfacing the package's **existing internal** `EDI_SEPARATION_THRESHOLD` / `is_separated_coefficient_magnitude()` machinery as a user-visible diagnostic rather than only an internal guard; calibration (Hosmer–Lemeshow-style plus calibration plots); linearity of the link |
| Proportional odds | proportionality/parallel-lines test (Brant); category-collapsibility sanity |
| OLS / robust | residual structure, heteroskedasticity, influence — with the honest caveat, stated in the report, that under HC/sandwich SEs several classical checks matter less for the treatment coefficient |
| Beta / ZOIB / fractional logit | boundary-mass adequacy; precision-submodel checks |
| GEE (quasi tier) | working-correlation adequacy |
| GLMM classes | random-effect distribution and variance-component sanity |

## 3B. Full roster (added 2026-09-10, user decision — v2.0.0)

**Promoted from the open-ended "ledger" (§3's original framing) into scoped
v2.0.0 work.** Verified against `R/package_tests/public_api_inventory.csv`
(the same machine-generated inventory the comprehensive-suite quality gates
use) rather than estimated: EDI ships **102 concrete `Inference*` classes**
(103 `r6_class` rows tagged `Inference*`, minus `InferenceSuite` itself,
which is the orchestrator, not a fittable model). Classifying each by
`infer_inference_likelihood_tier()`'s actual regex
(`R/EDI/R/inference_class_registry.R:623`) gives:

- **66 classes** with `likelihood_tier` `full` (46), `partial` (11,
  Cox/conditional-logit family), or `quasi` (9, GEE/robust/composite) —
  these have a real parametric or quasi-likelihood model whose assumptions
  can be violated, and are this section's scope.
- **36 classes** with `likelihood_tier = "none"` — rank/exact/
  distribution-free tests, closed-form 2×2-table incidence estimators,
  g-computation wrappers that standardize over a *different* class's fit,
  and IVWC (variance-only, no joint likelihood) estimators. These have no
  likelihood but still get a battery (§2A, owner 2026-11-27); see §3C for the
  verified list.

The table below extends each of §3's nine pilot families with its **exact**
class membership (most families turn out broader than the pilot's
single-example naming suggested) and adds **four families the pilot never
named** — every `full`/`partial`/`quasi` class is accounted for exactly
once across the thirteen rows (6+4+7+6+8+7+3+4+12+2+1+4+2 = 66).

| Class family | Classes (exact, verified) | Assumption checks |
|---|---|---|
| Cox PH / stratified Cox | `InferenceSurvivalCoxPHRegr`, `InferenceSurvivalStratCoxPHRegr`, `InferenceSurvivalKKLWACoxPHIVWC`, `InferenceSurvivalKKLWACoxPHOneLik`, `InferenceSurvivalKKStratCoxPHIVWC`, `InferenceSurvivalKKStratCoxPHOneLik` (6) | as §3 |
| Poisson / quasi-Poisson / robust-Poisson | `InferenceCountPoisson`, `InferenceCountQuasiPoisson`, `InferenceCountRobustPoisson`, `InferenceCountKKCondPoissonOneLik` (4) | as §3's overdispersion/zero-inflation checks, but **lighter on `RobustPoisson`**: the mean-model (functional-form) check still applies; the variance-model overdispersion check matters less once the SE is already dispersion-robust by construction — same logic as the OLS/robust row below |
| Negative binomial / ZINB / hurdle | `InferenceCountNegBin`, `InferenceCountZeroInflatedNegBin`, `InferenceCountZeroInflatedPoisson`, `InferenceCountHurdleNegBin`, `InferenceCountHurdlePoisson`, `InferenceCountKKHurdlePoissonIVWC`, `InferenceCountKKHurdlePoissonOneLik` (7) | as §3 |
| Incidence GLM family (logit/probit/log/identity/modified-Poisson links) | `InferenceIncidLogRegr`, `InferenceIncidProbitRegr`, `InferenceIncidLogBinomial`, `InferenceIncidModifiedPoisson`, `InferenceIncidKKModifiedPoisson`, `InferenceIncidBinomialIdentityRiskDiff` (6) | as §3's separation/calibration/link-linearity checks; **log- and identity-link members additionally need a boundary check** — fitted probabilities can leave `[0,1]` under those links, unlike logit |
| Ordinal regression family (proportional-odds, adjacent-category, continuation-ratio, cauchit/cloglog/probit/stereotype links) | `InferenceOrdinalPropOddsRegr`, `InferenceOrdinalAdjCatLogitRegr`, `InferenceOrdinalCauchitRegr`, `InferenceOrdinalCloglogRegr`, `InferenceOrdinalContRatioRegr`, `InferenceOrdinalOrderedProbitRegr`, `InferenceOrdinalStereotypeLogitRegr`, `InferenceOrdinalKKCondAdjCatLogitRegr` (8) | Brant proportionality test for the proportional-odds and adjacent-category members; category-collapsibility sanity across all. **Continuation-ratio is proportional-odds-exempt by construction** (sequential-logit form) — its battery is the lighter functional-form/link check only, never Brant |
| OLS / robust | `InferenceContinOLS`, `InferenceContinLin`, `InferenceContinKKOLSIVWC`, `InferenceContinKKOLSOneLik`, `InferenceContinRobustRegr`, `InferenceContinKKRobustRegrIVWC`, `InferenceContinKKRobustRegrOneLik` (7) | as §3 |
| Beta / ZOIB / fractional logit | `InferencePropBetaRegr`, `InferencePropZeroOneInflatedBetaRegr`, `InferencePropFractionalLogit` (3) | as §3 |
| GEE (quasi tier) | `InferenceCountPoissonKKGEE`, `InferenceIncidKKGEE`, `InferenceOrdinalKKGEE`, `InferencePropKKGEE` (4) | as §3 |
| GLMM classes | `InferenceContinKKGLMM`, `InferenceCountKKGLMM`, `InferenceOrdinalKKGLMM`, `InferenceOrdinalKKCLMM`, `InferenceOrdinalKKCLMMCauchit`, `InferenceOrdinalKKCLMMCloglog`, `InferenceOrdinalKKCLMMProbit`, `InferencePropKKGLMM`, `InferenceSurvivalGLMMWeibullFrailtyLoggammaIVWC`, `InferenceSurvivalGLMMWeibullFrailtyLoggammaOneLik`, `InferenceSurvivalGLMMWeibullFrailtyNormalIVWC`, `InferenceSurvivalGLMMWeibullFrailtyNormalOneLik` (12) | as §3 |
| **Weibull parametric survival** *(new family)* | `InferenceSurvivalWeibullRegr`, `InferenceSurvivalKKWeibullMarginal` (2) | Cox-Snell residuals for overall fit adequacy; log-log survival linearity — the fully-parametric-baseline functional-form check Cox's semi-parametric baseline never needs |
| **Dependent-censoring transform** *(new family)* | `InferenceSurvivalDepCensTransformRegr` (1) | copula/dependence-parameter sensitivity (does the fitted failure–censoring association drive the estimate); bivariate transform goodness-of-fit. `NEEDS VERIFICATION` — no established off-the-shelf test is known for this specific model; likely needs a simulation-based (parametric-bootstrap) calibration check rather than a closed-form statistic |
| **Conditional logistic, matched-set** *(new family)* | `InferenceIncidKKCondLogitIVWC`, `InferenceIncidKKCondLogitOneLik`, `InferenceIncidKKCondLogitGLMMIVWC`, `InferenceIncidKKCondLogitGLMMOneLik` (4) | within-set covariate balance at the fitted model (not just at the design); a conditional-likelihood analogue of calibration, grouped by matched set rather than pooled Hosmer–Lemeshow |
| **Quantile regression, joint likelihood** *(new family)* | `InferenceContinKKQuantileRegrOneLik`, `InferencePropKKQuantileRegrOneLik` (2) | quantile-crossing check (do fitted quantiles at adjacent τ preserve order); pinball-loss-based goodness-of-fit (Koenker & Bassett 1978). No classical residual-normality assumption applies — quantile regression is semi-parametric by construction, the same "several classical checks don't apply" caveat as OLS/robust, stated explicitly here so the panel never renders a misleading residual plot for these two classes |

## 3C. None-tier catalogue (added 2026-09-10) — the 36 classes with no likelihood, and why

> **Amended 2026-11-27 (owner):** "no likelihood" is not "nothing to check".
> Most of these classes now have rows in §2A: detections with real failure
> cutoffs where a violation breaks their asymptotic p-values or CIs (pooled
> variance, small cells, few at risk, differential censoring, quantile ties,
> the g-comp wrappers' outcome model, IVWC component heterogeneity, skew),
> and warning-only checks where it changes only the estimate's meaning or
> the power (Wilcoxon shape, CMH OR homogeneity, log-rank PH, exact-test
> zero cells, rank-test ties and sparse categories). Their randomization
> inference is never disqualified by these (§2). The table's right-hand
> column below is the 2026-09-10 reasoning, kept for the record.

Documented explicitly rather than left as an assertion. Every class here
has a §2A row; the right-hand column says why it has no *likelihood*, not
why it has nothing to check:

| Group | Classes | Why no parametric assumption to check |
|---|---|---|
| Rank / distribution-free tests | `InferenceAllSimpleWilcox`, `InferenceAllKKWilcoxIVWC`, `InferenceOrdinalJonckheereTerpstraTest`, `InferenceOrdinalPairedSignTest`, `InferenceOrdinalRidit`, `InferenceSurvivalGehanWilcox`, `InferenceSurvivalLogRank`, `InferenceSurvivalKKRankRegrIVWC` (8; corrected 2026-09-10 — this row read 7 and omitted `KKRankRegrIVWC`, caught on a fresh re-verification against `public_api_inventory.csv` while scoping `inference_plots.md`) | test statistics are rank-based; validity comes from permutation/exchangeability, not a fitted likelihood |
| Simple mean/average-difference | `InferenceAllSimpleAverageDiff`, `InferenceAllSimpleMeanDiffPooledVar`, `InferenceAllKKMeanDiffIVWC`, `InferenceBaiAdjustedTKK14`, `InferenceBaiAdjustedTKK21`, `InferenceSurvivalKMDiff`, `InferenceSurvivalRestrictedMeanDiff` (7) | arithmetic contrasts (means, KM/RMST differences); nothing beyond the data to misspecify |
| Exact/closed-form incidence (2×2-table) | `InferenceIncidCMH`, `InferenceIncidExactBinomial`, `InferenceIncidExactFisher`, `InferenceIncidExactZhang`, `InferenceIncidExtendedRobins`, `InferenceIncidMiettinenNurminenRiskDiff`, `InferenceIncidNewcombeRiskDiff`, `InferenceIncidKKNewcombeRiskDiff`, `InferenceIncidRiskDiff`, `InferenceIncidWald` (10) | closed-form functions of table counts; no regression model fitted |
| G-computation risk-diff/ratio wrappers | `InferenceIncidGCompRiskDiff`, `InferenceIncidGCompRiskRatio`, `InferenceIncidKKGCompRiskDiff`, `InferenceIncidKKGCompRiskRatio`, `InferenceOrdinalGCompMeanDiff`, `InferencePropGCompMeanDiff` (6) | standardizes over an **outcome model owned by a different class** — any assumption check belongs to that underlying model, not this wrapper; a future TODO could thread the wrapped model's own battery through, but that is new plumbing, not a gap in this list |
| Quantile regression, IVWC (variance-only) | `InferenceContinQuantileRegr`, `InferenceContinKKQuantileRegrIVWC`, `InferencePropQuantileRegr`, `InferencePropKKQuantileRegrIVWC` (4) | rank-based variance estimator, no joint likelihood (contrast with the `OneLik` siblings in §3B, which do) |
| Ordinal partial-proportional-odds | `InferenceOrdinalPartialProportionalOddsRegr` (1) | classified `none` by the registry regex (matches neither `PropOdds` nor any `full` token as substrings). It does fit a cumulative-logit model, so §2A gives it `parallel_lines` and `category_collapsibility` (owner, 2026-11-27); whether its tier should be `full` is a separate registry question, not this plan's |
| Suite orchestrator (excluded, not counted in the 36) | `InferenceSuite` | not a fittable model |

## 6. Visualization (added 2026-09-10, user decision — v2.0.0)

TODO-5 ("assumption table, check plots, HTML") previously had zero design
detail — one unchecked line. Scoped here, consistent with `InferenceSuite`'s
existing `run_all_inference(plots=, html=)` visualization
(`R/EDI/R/inference_suite.R`) rather than inventing a separate visual
language:

- **Plot type per check**, `ggplot2`, one plot object per typed check
  result (§2's "optional plot object" field): Schoenfeld residuals vs. time
  (Cox PH family); a reliability/calibration diagram (incidence GLM family,
  Hosmer–Lemeshow-style); residual-vs-fitted + QQ + leverage, the
  `plot.lm()`-equivalent EDI currently lacks entirely (OLS/robust family);
  observed-vs-expected variance plot (Poisson/NegBin/hurdle families);
  a per-cutpoint coefficient plot for the Brant test (ordinal family);
  Cox-Snell residual plot (Weibull parametric survival); a
  working-correlation heatmap (GEE); a random-effect QQ plot
  (GLMM/CLMM/frailty family); a quantile-crossing plot (quantile-regression
  family).
- **HTML**: embed each check's plot in the shared report row next to its
  numeric result (§ "Boundaries" above already commits to "converged fine,
  PH violated" as one row) — an expandable/collapsible panel per
  (class × formula × check) cell, reusing
  `run_all_inference_render_html()`'s existing table-rendering conventions
  rather than a new HTML layer.
- **`plotly`/`DT`** (optional `Suggests`, gated the same way every other
  optional backend in this codebase is — `requireNamespace()`, never a hard
  dependency): `DT::datatable()` for a sortable/filterable assumption-check
  table in place of a static HTML table; `plotly::ggplotly()` wrapping each
  `ggplot2` diagnostic plot for hover-to-inspect points/residuals. This
  directly closes the "static only, no interactivity" gap already flagged
  against `InferenceSuite`'s own forest plot — worth offering the same
  `plotly` wrap there too once this lands, for one consistent interactivity
  story across both reports rather than two.
- Static (`ggplot2`/base HTML) stays the default; `plotly`/`DT` is opt-in
  (`interactive = TRUE` or similar) so a user without those packages
  installed gets the full report, just non-interactive — matching the
  no-Suggests CI leg's expectations.

## 4. Boundaries

- **R only (decided 2026-11-29, owner; [DECISION-v1.3.0-TODO-5g](../../future_release_plans/COMPLETED_DECISIONS.md#DECISION-v1.3.0-TODO-5g)).**
  No Python port of `ModelDiagnostics`, now or in the v2.0.0 rollout. The
  Python package has no `InferenceSuite` either, which this plan builds on.
  The cost of re-running every check on every randomization replicate falls
  on the selection sibling's selection-inclusive test, not on this plan's
  single pass over the observed data, so that budget belongs in
  `model_selection_framework.md`.

- **Below**: `SolverDiagnostics` (v1.1.0) owns numerical health —
  convergence, conditioning, identifiability. This plan owns statistical
  assumptions. One shared report (coordinate via TODO-2).
- **Beside**: design-side diagnostics (match quality, reservoir size,
  within-pair distance distributions for the KK designs) are a natural
  adjacent panel but **out of scope** — they diagnose the design, not a
  model; candidate follow-on plan.
- **Sibling**: comparative fit, formula-grid guardrails, CV folds,
  the selection-inclusive randomization test,
  and the pre-specification workflow all live in
  `model_selection_framework.md`. This plan's outputs feed that plan's
  selection table as gates/flags (its TODO decides gate-vs-flag
  semantics).

## 5. The honesty rules still bind

Assumption checking is standard good practice and lower-risk than
selection, but **diagnose-then-switch is data-driven selection through
the back door** (pretest bias). Two rules, inherited from the sibling
plan and enforced here too: (1) checks never display, sort, or gate on
treatment-effect magnitude or significance (~~and run treatment-blinded
where feasible, `blind = c("omit_w", "mask_w", "none")`~~ — blinding
modes dropped 2026-09-06, user; `w` is in every fit); (2) when a diagnostic motivates
switching models, the report routes to the sibling plan's honest exits
(selection-inclusive randomization test, sample splitting 5AE, selective
inference 5AF) rather than to the switched-to model's naive p-value.
Reporting diagnostics *alongside* a prespecified analysis, without
switching, needs no correction and is encouraged — that is this plan's
front-door workflow.

## Tests

- Battery discovery: every declared check → typed result shape or typed
  failure; never silence. A check with no implementation yet returns
  `status = "not_implemented"` (§2A, release split).
- Known-violation recovery: simulated non-PH hazards, overdispersed
  counts, and non-parallel ordinal lines are flagged by the
  corresponding battery at reasonable power; clean data is not flagged
  at gross excess of nominal size.
- Rule 1: no check result, severity, or gate is a function of the
  treatment coefficient's magnitude or p-value (assert on a fixture
  where only `w`'s coefficient changes between two fits).
- Gating (added 2026-11-27, widened 2026-11-29): an assumption check that
  crosses its failure cutoff disqualifies the model-based outputs
  (asymptotic, Bartlett, every bootstrap p-value and CI) and leaves the
  randomization and exact-test outputs qualified with a `warning`; a
  computability failure (separation, non-convergence) disqualifies all of
  them. The output-to-group map covers every public p-value and CI method
  (a method in no group fails the test).
- Practical significance (added 2026-11-29): at large n a trivial
  simulated departure (effect below `min_effect`) gets a significant
  adjusted p-value and stays `ok`; a departure above `min_effect` fails;
  `min_effect = 0` restores the p-value-only verdict; the effect statistic is
  unchanged on the rule-1 fixture. At small n a simulated departure of
  twice `min_effect` with a non-significant p-value gives the
  "underpowered" warning, never a failure.
- Holm (added 2026-11-29): on a fixture with known raw p-values the
  adjusted values equal `p.adjust(method = "holm")` over the cell's ran
  p-value checks; error / not_applicable / not_implemented rows and magnitude
  checks do not enter the family; a size simulation on clean data puts the
  per-cell rate of any `failure` at or below 0.05 (Monte Carlo error allowed).
- Check errors (added 2026-11-29): a computability check forced to error
  disqualifies every output; an assumption check forced to error gates
  nothing, leaves the cell's Holm family, and shows as "could not run".
- Catalogue (added 2026-11-29): the §2A check ids and the §2B rows are the
  same set; every row declares kind, direction and gate.
- Separation surfacing: the logistic battery's separation row agrees
  with the internal guard's determination on the same fit.
- Failure isolation: one pathological (class × formula × check) cell
  yields a typed status, never an aborted panel.
- Completeness (ships in v1.3.0, amended 2026-11-29): every one of the 103
  concrete classes (NAMESPACE `Inference*` exports minus `InferenceSuite`)
  has a §2A key and a registry battery; a class without one fails the test.
  The test does not change at the v2.0.0 rollout; what changes is how many
  checks return `not_implemented`. A second assertion pins the v1.3.0 set:
  the six Incidence classes have no `not_implemented` check.
- **(added 2026-09-10, v2.0.0)** Visualization: each §6 plot type renders
  without error on its family's pilot fixture; `plotly::ggplotly()`-wrapped
  and static versions of the same check agree on the underlying data (not
  just "both render"); `DT::datatable()` output is absent (falls back to
  a static table) when `DT` is not installed, verified on the no-Suggests
  CI leg.

## TODOs

- [x] TODO-1: **Decision gate (ask the user, no code).** **Decided 2026-11-27 (owner):** see [DECISION-v1.3.0-TODO-5](../../future_release_plans/COMPLETED_DECISIONS.md#DECISION-v1.3.0-TODO-5) (hybrid registry, typed result row, Incidence pilot approved, ok/warning/failure/NA severities, user-settable thresholds, passed only as the diagnostics run's `thresholds` argument (two-level list, no global option), [DECISION-v1.3.0-TODO-5a](../../future_release_plans/COMPLETED_DECISIONS.md#DECISION-v1.3.0-TODO-5a); §2). (a) Registry
  field shape (per class vs. per component) and the typed check-result
  contract; (b) ratify the §3 pilot tranche; (c) severity taxonomy and
  what the HTML report does with each level; (d) ~~`blind` default shared
  with the sibling plan~~ **moot (2026-09-06, user): blinding dropped
  from both plans**; (e) ~~**release placement of the pilots** — the
  declaration contract plus pilot batteries need no v2.0.0 substrate and
  could ship in a 1.x release ahead of the sibling; confirm or decline~~
  **decided (2026-09-05, user): confirmed — v1.1.0 (`TODO-17z`), in the
  same release as the sibling's Phase A rather than ahead of it; see the
  header.**
- [ ] TODO-2: **Declaration contract + shared report surface**: the
  registry field, typed result shape — **including the ratified
  per-check gate-threshold constant (§2; the `blindable` tag was
  dropped 2026-09-06)** —
  the `thresholds` override (§2), discovery, and one rendering table with `SolverDiagnostics` rows
  (coordinate with `public_diagnostics_api_spec.md`).
- [ ] TODO-3: **Pilot battery: Incidence GLM family only** (cut from nine families on 2026-10-22, user decision). Classes (§3B): `InferenceIncidLogRegr`, `InferenceIncidProbitRegr`, `InferenceIncidLogBinomial`, `InferenceIncidModifiedPoisson`, `InferenceIncidKKModifiedPoisson`, `InferenceIncidBinomialIdentityRiskDiff`. Checks: separation (surfacing `EDI_SEPARATION_THRESHOLD` / `is_separated_coefficient_magnitude()`), calibration, link linearity, plus the boundary check for log and identity links; each with a known-violation recovery test. Release home: `release_v1_3_0.md → TODO-6`.
  - The other eight pilot families (Cox, Poisson, NB/ZINB/hurdle, ordinal, OLS/robust, Beta/ZOIB/fractional logit, GEE, GLMM) move to TODO-7's full-roster rollout (v2.0.0), each as its own sub-item with a known-violation recovery test.
- [ ] TODO-4: **Formula-grid wiring** (consume the sibling's grid engine
  once it exists, or a minimal local grid if this plan ships first per
  TODO-1(e)).
- [ ] TODO-5: **Reporting (v1.3.0 minimal form)**: assumption table and
  plain HTML — enough for the pilot to ship usably; the full plot/interactivity
  layer is TODO-8 below (v2.0.0), not required for the pilot itself.
- [ ] TODO-6: **Documentation**: vignette fronting the
  report-alongside-prespecified-analysis workflow, roxygen, and a
  JSS-manuscript sentence when shipped.
- [ ] TODO-7 (added 2026-09-10, v2.0.0; widened 2026-10-22 to include the eight former pilot families): **Full-roster rollout** — §3B's
  thirteen families (four new beyond the original nine-family pilot;
  Weibull parametric survival, dependent-censoring transform, conditional
  logistic matched-set, quantile regression joint-likelihood) covering all
  66 `likelihood_tier != "none"` classes; §3C's none-tier catalogue shipped
  as verified documentation, including the `InferenceOrdinalPartialProportionalOddsRegr`
  classification worth double-checking (§3C's own note) before treating it
  as settled.
- [ ] TODO-8 (added 2026-09-10, v2.0.0): **Visualization layer** per §6 —
  one `ggplot2` plot function per check type (Schoenfeld residuals,
  calibration/reliability diagram, `plot.lm()`-equivalent residual/QQ/
  leverage panel, observed-vs-expected variance, Brant per-cutpoint plot,
  Cox-Snell residuals, working-correlation heatmap, random-effect QQ,
  quantile-crossing plot); HTML embedding in the shared report row;
  optional `plotly`/`DT` interactivity, `Suggests`-gated. Cross-reference:
  `inference_suite_interactive_reporting.md` (added 2026-09-10, also
  v2.0.0) is the matching retrofit onto `InferenceSuite`'s existing
  static forest plot and results table, scoped as its own plan rather
  than left as this note's aspiration.

## References

(Repo convention: entries marked `NEEDS VERIFICATION` were supplied from
general knowledge and must be checked against the primary source before
citation in roxygen/`REFERENCES.md`.)

- Box, G. E. P. (1980). "Sampling and Bayes' inference in scientific
  modelling and robustness." *JRSS-A*, 143(4), 383–430. (Model criticism
  umbrella.) `NEEDS VERIFICATION`.
- Grambsch, P. M., and Therneau, T. M. (1994). "Proportional hazards
  tests and diagnostics based on weighted residuals." *Biometrika*,
  81(3), 515–526. `NEEDS VERIFICATION` (pages).
- Brant, R. (1990). "Assessing proportionality in the proportional odds
  model for ordinal logistic regression." *Biometrics*, 46(4),
  1171–1178. `NEEDS VERIFICATION`.
- Cameron, A. C., and Trivedi, P. K. (1990). "Regression-based tests for
  overdispersion in the Poisson model." *Journal of Econometrics*, 46,
  347–364. `NEEDS VERIFICATION`.
- Hosmer, D. W., and Lemeshow, S. (1980). "Goodness of fit tests for the
  multiple logistic regression model." *Communications in Statistics —
  Theory and Methods*, A9(10), 1043–1069. `NEEDS VERIFICATION`.
- Madigan, D., Ryan, P. B., and Schuemie, M. (2013) — already
  `[MadiganRyanSchuemie2013]` in `REFERENCES.md` (the honesty framing).
- Cox, D. R., and Snell, E. J. (1968). "A general definition of residuals."
  *JRSS-B*, 30(2), 248–275. (Cox-Snell residuals, §3B Weibull family.)
  `NEEDS VERIFICATION`.
- Koenker, R., and Bassett, G. (1978). "Regression quantiles."
  *Econometrica*, 46(1), 33–50. (Pinball loss / quantile-regression
  goodness-of-fit, §3B quantile-regression family.) `NEEDS VERIFICATION`.
