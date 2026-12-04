# `InferenceAdvisor`: Choose the Inference Procedure Without Seeing the Assignment

> **Architecture (2026-12-04):** follows `unified_procedure_api.md` (v1.1.0-TODO-299; ruled 2026-12-04,
> DECISION-v1.1.0-TODO-5h (d)): the advisor's candidates are **(class, resolved procedure spec)** pairs, e.g.
> `edi_wald(se = "HC2")`, `edi_asymp(test = "lik_ratio")`, `edi_randomization(statistic = "studentized")`, rather
> than method-sentinel strings, and its recommendation is a spec the user passes to `compute_pval()` /
> `compute_ci()`. Provenance records `format(spec)`. See TODO-6, TODO-7, TODO-9, TODO-14.

> **Release:** v1.1.0-TODO-290 (`../../future_release_plans/release_v1_1_0.md`). Added 2026-12-01 (agent, owner
> request), from a design conversation with the owner. v1.1.0 is the inference-quality release; this plan sits beside
> `model_selection_framework.md` (v1.1.0-TODO-17y), which chooses among models after the fact, and
> `calibration_stress_study.md` (v1.1.0-TODO-288), which measures size package-wide. The advisor measures it on one
> dataset, under one design.
>
> **Builds on (reused, not duplicated):**
> - `SimulationFramework` (`R/EDI/R/simulations_framework.R`): `X_mat`, `Nrep_W`, `Nrep_Y_w`, `betaT`,
>   `custom_replication_data_generator`, `custom_apply_treatment_and_noise`, `make_estimand_fn`, fork workers, caching
>   and resume.
> - `InferenceSuite` (`R/EDI/R/inference_suite.R`): `discover_applicable_inference_classes()` /
>   `Design$applicable_inference_class_names()` for the candidate list, `run_all_inference_class_applicable_methods()`
>   for the method sentinels, and the Cauchy combination behind `run_all_inference()`.
> - The calibration study's truth machinery (`R/package_tests/calibration/calibrate_study_truths.R`,
>   `calibration_study_truths.csv`): betaT → per-class true value by large-sample fits.
> - `EDI_INFERENCE_PROCEDURE_REGIME` (`R/EDI/R/inference_procedure_regime.R`): which procedures are exact by
>   construction and which need their size measured.
> - `InferenceRandCustom` (`R/EDI/R/inference_rand_custom.R`) and `compute_rand_two_sided_pval()`
>   (`inference_all_abstract_rand.R`): the vehicle for "any statistic, randomization reference".
>
> **Depends on:** nothing unshipped for Phase A. Phase C (randomization LR / gradient statistics) is additive.
> Uses `studentized_randomization_test_weak_null.md` (v1.1.0-TODO-289) when it ships: its studentized statistic is
> this plan's default randomization candidate (weak-null robustness, §2 and §6). Until then the candidates are the
> existing `rand` / `rand_score` statistics.

## 1. What it does

Given a design, the covariates `X` and optionally the pooled outcomes `y` (never the realized assignment `w`), the
advisor redraws assignments from the design, simulates outcomes under a grid of effects, runs every applicable
inference procedure, and returns one table: size, power at each effect, CI coverage and CI width per procedure and
reference distribution. A rule (§7) turns the table into a recommendation, which `InferenceSuite` then runs and reports
with its provenance.

The choice uses no information that depends on `w`, so it cannot inflate Type I error. This is the logic of Hogg's
adaptive test (selector computed from the pooled sample) and of ICH E9's blind data review; the plan does not claim
it is a new idea.

## 2. The information rule (the core contract)

Allowed: anything computed from `(X, y)` without `w`. Under the sharp null `y = y(0)` is the same under every
assignment, so a pooled summary is a constant across the randomization distribution, and a randomization test that is
already conditional on the pooled data stays exact whichever statistic the summary picks.

| Allowed (pooled, no `w`) | Not allowed (depends on `w`) |
|---|---|
| moments of `y` (variance, skewness, kurtosis, tail weight), ties | anything split by arm: variance ratio, censoring or event rate per arm |
| event rate, total events, smallest ordinal category count | residuals from any model that includes treatment |
| overall censoring fraction | the estimate, its SE, any p-value |
| overdispersion, shape from a model of `y` on `X` without treatment | |

Caveats the documentation must state:

- **Censoring.** The pooled censoring fraction is invariant only if treatment affects neither event times nor
  censoring. An exact survival randomization test already assumes that, so selection adds no new risk.
- **Asymptotic tests.** Choosing Wald / score / LR by pooled moments does not make them exact. Their size given those
  moments is measured directly (§4, size generator), with `y` fixed and `w` redrawn.
- **Weak null.** If effects vary across units, pooled `y` depends on `w`; selection is then only approximately
  harmless. Studentized statistics are the default candidates for that reason.

**The constructor (canonical, 2026-12-01).** Comments cite the owner rulings; defaults without one are the agent's
proposal. There is no argument for `w`, and `design` must have gone through `design_strip_w()`.

```r
adv = InferenceAdvisor$new(
  design,                     # required; must come from design_strip_w() (inert, w all NA)          [290g]
  X               = NULL,     # only if the design has no subjects (sequential before the trial,
                              #   simulated future trial); error if the design already has X
  cov_draw_method = NULL,     # alternative to X for sequential designs with no pilot rows
  y               = NULL,     # blind review: pooled y for a design without responses;
                              #   error if the design already has y
  baselines       = NULL,     # required when there is no y (design stage): list of assumed outcome
                              #   models; size must pass on every one (worst case)
  effects,                    # target effect(s) for power / coverage                       [open: 290h]
  cross_estimand  = TRUE,     # all applicable classes compete                                      [290f]
  estimand        = NULL,     # required with cross_estimand = FALSE; checkmate::assertChoice against
                              #   the estimand tags of the design's applicable classes              [290f]
  rule            = advisor_rule(),                                             # [open: 290j, placement]
  rand_ci         = FALSE,    # randomization CIs "not assessed" unless TRUE
  num_cores       = 1L,
  seed            = NULL
)
adv$advise()   # table + recommended test / CI pair + provenance record

advisor_rule(
  alpha            = 0.05,
  candidates       = NULL,               # NULL = every applicable class x method
  size_target      = 0.07,               # true size the size check must catch ...                  [290d]
  size_power       = 0.80,               # ... with this power; Nrep_W_size derived from these and K [290d]
  coverage_target  = 0.93,               # mirror target for the CI coverage gate              [290d, 290e]
  ranking          = "worst_case_power", # tie-break: shortest median CI width among CIs passing
                                         #   the coverage gate                                      [290c]
  summary_map      = NULL,               # optional pooled-summary -> candidate filter
  auc_levels       = c(0.6, 0.7, 0.8),
  fallback         = "studentized_rand",
  Nrep_power       = NULL                # replicates for the power / coverage runs          [open: 290i]
)
```

Fixed by rulings, no argument: size pass "<= alpha within Bonferroni tolerance" (290a); coverage gate on the
recommended CI only (290e); no rule locking, provenance record instead (290b). Open:
[DECISION-v1.1.0-TODO-290h](../../future_release_plans/PENDING_DECISIONS.md#DECISION-v1.1.0-TODO-290h) (form of
`effects`), [DECISION-v1.1.0-TODO-290i](../../future_release_plans/PENDING_DECISIONS.md#DECISION-v1.1.0-TODO-290i)
(replicates for the power / coverage runs),
[DECISION-v1.1.0-TODO-290j](../../future_release_plans/PENDING_DECISIONS.md#DECISION-v1.1.0-TODO-290j) (selection
settings inside `advisor_rule()` or top-level).

**`design_strip_w()` (owner, 2026-12-01,
[DECISION-v1.1.0-TODO-290g](../../future_release_plans/COMPLETED_DECISIONS.md#DECISION-v1.1.0-TODO-290g)).** An exported
convenience function; typical use `InferenceAdvisor$new(design = design_strip_w(design))`. It returns a deep clone of
the design with the assignment removed, and leaves the user's object untouched:

```r
design_strip_w = function(design){
  checkmate::assertR6(design, "Design")
  d = design$clone(deep = TRUE)
  d$.__enclos_env__$private$reset_assignment_state()   # w = NA; w-derived state cleared; stripped flag set
  d
}
```

- Unassigned is `rep(NA_real_, n)`, the convention `DesignFixed` initializes with (`design_fixed_abstract.R:118`), not
  `NULL`. The public `overwrite_all_subject_assignments()` cannot do this (it asserts a 0/1 vector).
- `reset_assignment_state()` is a private method on `Design`, extended by each family that holds state derived from
  `w`: KK match ids `m`, KK21 `covariate_weights` / `iteration_weights`, `permutations_cache`,
  `all_subject_data_cache`, and component state such as `xm_structural` and `boot_pair_rows`. Precedent: the
  KK21-stepwise redraw already resets `w`, `m` and both weight fields before replaying arrivals
  (`design_seq_one_by_one_KK21_stepwise.R:274`). It keeps `X` and `y` (and arrival order for sequential designs).
- It sets a private flag, `inert = TRUE`, that only this function sets.
- Works on an unassigned design too (e.g. a blinded statistician's design spec with `X` added): it then only clears
  caches and makes it inert.

**The returned design is inert and read-only (owner, 2026-12-01, amendment to DECISION-v1.1.0-TODO-290g).** It is a
container for the advisor, not a design:

- Every public method that changes state errors: adding subjects (`add_subject_to_experiment_and_assign()`,
  `add_all_subjects_to_experiment()`), assigning (`assign_w_to_all_subjects()`,
  `overwrite_all_subject_assignments()`), adding responses (`add_one_subject_response()`,
  `add_all_subject_responses()`), drawing or resampling assignments (`draw_ws_according_to_design()`,
  `resample_assignment()`, bootstrap draws), imputation and anything else that writes private state. Message: "this
  design was made by design_strip_w() and is read-only; it can only be passed to InferenceAdvisor$new()".
- Read-only accessors still work (`get_X()`, `get_y()`, `get_response_type()`, `get_n()`, `is_fixed_sample_size()`,
  `get_design_spec()`, `print()`; `get_w()` returns the all-`NA` vector).
- Every other consumer refuses it: `Inference*$new()`, `InferenceSuite$new()`, `SimulationFramework$new()` and
  `save`/`load` paths error with the same message. Only `InferenceAdvisor$new()` accepts it.
- The flag cannot be cleared through the public API, and `$clone()` of an inert design is still inert.
- Mechanism: one private guard, `assert_not_inert(method_name)`, called at the top of every state-changing method on
  `Design` and its families (and by the other consumers' constructors). Auditable by test: for every design class, call
  every public method on an inert instance; each one not in a short read-only allowlist must error with the message.
  A new public method that forgets the guard fails that test.
- **How the advisor still redraws: it never needs to unlock the object.** `SimulationFramework` does not reuse a
  design object; for every replicate it builds a fresh one from a class and constructor arguments
  (`design_classes_and_params`, `.build_design()` in `simulations_framework.R`), adds `X`, and runs that design's own
  randomization. So the advisor reads the spec from the inert design through a read-only accessor,
  `get_design_spec()` (class generator + the constructor arguments the design was built with), and passes
  `design_classes_and_params = list(<Class> = <args>)`. Drawing, resampling and every other state change stay blocked
  on the user's object, and no unlocked copy exists anywhere. Needs: each `Design` records its constructor arguments in
  `initialize()` (no such record exists today), and the advisor passes them all explicitly, so
  `.build_design()`'s auto-injected defaults (`strata_cols`, `cluster_col`, `factors`, `prop_acceptable`) never apply.

**The constructor accepts only stripped designs.** It checks the `inert` flag and, independently, that `design$get_w()` is all
`NA` (the one place the advisor may call `get_w()`); otherwise an error: "pass design_strip_w(design)". From then on the
advisor holds only the stripped clone.

**Where `X` and `y` come from.** The stripped design is the single source when it holds them; the arguments are only
for designs that do not:

- `X`: required when the design has no subjects (a sequential design before the trial, a simulated future trial), as
  real or pilot rows; otherwise `cov_draw_method`. Passing `X` when the design already has `X` is an error.
- `y`: the blind-review route (a statistician with `X` and pooled `y` but no treatment codes builds an unassigned
  design, strips it, and passes `y`). Passing `y` when the design already has `y` is an error. With neither, before
  mode needs `baselines`.

**The design object is required** (`checkmate::assertR6(design, "Design")`, no default). It is the source of three
things the advisor cannot work without: the assignment mechanism that every redraw follows, the response type
(`design$get_response_type()`), and the list of applicable classes
(`discover_applicable_inference_classes(design)`).

**Estimand scope (owner, 2026-12-01,
[DECISION-v1.1.0-TODO-290f](../../future_release_plans/COMPLETED_DECISIONS.md#DECISION-v1.1.0-TODO-290f)).** By
default (`cross_estimand = TRUE`) every applicable class competes, whatever its estimand, compared on the common
marginal axis of §5, and the output labels a recommendation that changes estimand as an estimand choice. With
`cross_estimand = FALSE`, only classes whose `EDI_INFERENCE_ESTIMAND_TAGS` tag equals `estimand` compete. Validation,
with checkmate, in the constructor:

- `checkmate::assertFlag(cross_estimand)`.
- `cross_estimand = FALSE`: `estimand` is required; `checkmate::assertChoice(estimand, valid)` where `valid` is the
  set of estimand tags of the classes applicable to this design (`discover_applicable_inference_classes(design)`,
  which already filters by response type and design structure). So the valid set follows the design's response type
  without a hand-kept table, and a missing or invalid estimand is an error naming the valid choices.
- `cross_estimand = TRUE` with an `estimand` given: an error (the argument would be silently ignored otherwise).

The help page and vignette state: a user who wants to follow ICH E9(R1) must set `cross_estimand = FALSE` and name the
estimand from the protocol (§11).

Nothing derived from `w` can reach `SimulationFramework`.

## 3. Two modes, one engine

| | Before `y` (design stage) | After `y` (blind review) |
|---|---|---|
| Control outcomes | synthetic baselines: pilot/historical data, or a list of assumed models (`baselines`: family, event rate, dispersion, censoring) | the real pooled `y` |
| `X` | real `X`, or pilot rows / `cov_draw_method` for sequential designs whose `X` does not exist yet | real `X` |
| Size | depends on the baselines: require size <= alpha on **every** baseline (worst case) | model-free under the sharp null |
| Validity of the choice | trivial (nothing observed) | through the pooled, no-`w` rule |
| Who may run it | anyone | someone without the treatment codes |

**No rule locking (owner, 2026-12-01,
[DECISION-v1.1.0-TODO-290b](../../future_release_plans/COMPLETED_DECISIONS.md#DECISION-v1.1.0-TODO-290b)).** The
advisor never receives `w`, and that is the whole protection. If the analyst has seen only `X` and the pooled `y`,
everything they do (including trying several rules and rerunning) is a function of `(X, y)`, which under the sharp
null is the same under every assignment, so the chosen test keeps its size. What breaks validity is seeing something
that depends on `w` (an `InferenceSuite` p-value or estimate, outcomes by arm) before choosing, and no lock inside EDI
can detect that. So the after run simply makes the choice: it never refuses and never warns about a missing lock. The
before run is still useful for planning (sample size, a provisional choice); its output does not bind the after run.

**Provenance, optional to use.** Every `$advise()` output carries a hash of the rule, of `X`, of the pooled `y` (after
mode), the package version, the seed and the time of the run, and `InferenceSuite` repeats them in its provenance
line (§9). A trial can file that record with its statistical analysis plan as evidence the choice was made before
unblinding; EDI does not check it.

**What the documentation says instead of "lock your rule":** run the advisor before anyone sees results that depend on
the assignment. That is the condition ICH E9 puts on the blind review (references below), and it sits outside the
software either way.

## 4. Generators (how outcomes are simulated)

The engine needs control outcomes and a treatment effect. Three generators, all with assignments redrawn from the
real design (never conditioning on the realized `w`):

1. **Size.** Keep `y` fixed, redraw `w`. No outcome model. Under the sharp null this is each procedure's actual size
   on this dataset, up to Monte Carlo error.
2. **Realistic.** Observed `y` as `y(0)`, so the real X-y relationship is kept; apply the class's effect model to
   treated units (§5). Adjusted procedures get exactly the benefit the real covariates would give them.
3. **Covariates useless (floor).** Shuffle `y` across units first (breaks X-y), then apply the same effect. Adjusted
   procedures pay their degrees-of-freedom cost and gain nothing.

Reporting: unadjusted procedures get one power number (the two generators agree up to MC error). Adjusted procedures
get a range `[floor, realistic]`; if the floor falls below the unadjusted power, the advisor flags adjustment as
risky at this n. Unadjusted power is **not** a guaranteed lower bound (Freedman 2008; Robinson & Jewell 1991), which
is why the floor is measured rather than assumed. Size never depends on any of this.

## 5. Effect models: delta is per class, betaT is not delta

Each inference class brings its own effect model and its own parameter `delta_c` (a logistic class: a logit-linear
shift; probit: probit-linear; count: log-linear; ordinal: cumulative-link; Cox: proportional hazards; continuous:
additive; survival AFT: time scaling with censoring times unchanged). `betaT` is `SimulationFramework`'s own
generator coefficient, not any class's `delta_c`; a conversion is required.

**Model hierarchy** (fit `y` on `X` only where needed, always pooled, never with `w`):

- No model: size; continuous additive (`y + delta`); survival AFT (event times × `exp(delta)`; potential censoring
  times travel in `rep_data`, from entry date and study end under administrative censoring).
- A pooled fit of `y` on `X` only for nonlinear links (logit, probit, log, cumulative, PH): it supplies each unit's
  baseline `eta_i`. **Cross-fit** (predict `eta_i` from the other folds; in-sample fits overfit at small n),
  **shrink** (Firth / ridge; plain MLE under separation gives `p_i` = 0 or 1 and the coupling divides by them), and
  **vary the signal**: rescale `eta` around its mean to target AUC 0.6 / 0.7 / 0.8 and require the choice to hold
  across the range.
- No-fit alternative for binary: one flip probability from the pooled event rate,
  `q = [expit(logit(pbar) + delta) - pbar] / (1 - pbar)`.

**Monotone coupling for binary** (observed `y_i` kept as `y_i(0)`): for `delta > 0`, a 1 stays 1 and a 0 flips with
probability `[expit(eta_i + delta) - p_i] / (1 - p_i)`; for `delta < 0`, a 1 flips to 0 with probability
`[p_i - expit(eta_i + delta)] / p_i`. This gives `P(Y(1) = 1 | x) = expit(eta_i + delta)` exactly. Probit: replace
`expit` with `Phi`. Counts: thinning / added events. Ordinal: shift the fitted cumulative probabilities. Cox: needs a
pooled baseline-hazard estimate. The coupling is for power and coverage only: it does not lift the refusal of nonzero
`delta` in incidence randomization tests (inverting a test needs a sharp hypothesis; a logit shift is random).

**betaT ↔ delta_c on the fixed `X`: fit to the full potential-outcome table.** Build the table with every unit twice,
once per arm, carrying the generator's expected outcomes (fractional `p_i(1)`, `p_i(0)` for binary). Fit class `c`'s
own model and formula to it: the treatment coefficient is `delta_c(betaT)` for this `X`, in one fit, with no MC or
assignment noise. `delta_c` is monotone in `betaT`, so a root-find gives "power at odds ratio 1.5". Non-collapsibility
is handled automatically (unadjusted logistic gets the marginal log OR, adjusted the conditional one). Classes that
cannot take fractional outcomes (Cox, KM differences, rank-based, CLMM) use a large Monte Carlo of the generator on
the same doubled table. The same fit is the coverage truth for class `c`.

**Axes.** Within a class: `delta_c`. Across classes: a common marginal axis computed from the same table (risk
difference, mean difference, RMST difference), listing each class's `delta_c` at each point ("at RD 0.10: logistic OR
1.52, probit 0.27, Wald power 72%, score 70%").

**Cross-class power must not give home-field advantage.** Generate under each class's model and run every class on
all of it: a generator × class grid. Pick the class whose power holds up across generators. Size compares directly
across classes (one sharp null); coverage and width compare only against each class's own truth.

## 6. Procedures and reference distributions

Every applicable class × method sentinel, in two forms:

- **Asymptotic reference** (normal / chi-squared): Wald, score, LR, gradient, bootstrap. Size measured (generator 1).
- **Randomization reference**: the same statistics referred to their randomization distribution. Size exact under the
  sharp null, so **not measured** (saves `Nrep_W × r_rand` fits each); power measured. Today `rand` uses the estimate,
  `rand_score` exists for some classes, and `compute_rand_two_sided_pval()` / `InferenceRandCustom` take a custom
  statistic. Randomization LR and gradient statistics complete the set (Phase C). Studentized statistics are default
  candidates (weak-null robustness).

**Cost budget per replicate:**

| Procedure | Size | Coverage | Width |
|---|---|---|---|
| Randomization | skip (exact) | one test at `delta_c` (opt-in, see below) | subsample (~100 reps) |
| Score, LR | measure | one test at `delta_c` (test/CI duality) | subsample |
| Wald | measure | direct | direct |
| Bootstrap (percentile, BCa) | measure | real CIs | real CIs |

Coverage via duality: an inverted CI covers `delta_c` exactly when the test of `H0: delta = delta_c` does not reject,
so one test replaces a bisection. It matches the bisection CI only up to `pval_epsilon` and only if the accepted set
is an interval: confirm on a subsample of real CIs.

**Randomization CIs are off by default** (`rand_ci = FALSE`, matching `InferenceSuite`'s `compute_conf_intervals`
default). Their coverage is not guaranteed: the CI inverts a sharp shift on the `transform_responses` scale, which is
not the true effect under logit / log-linear / PH generators or heterogeneous effects. Conditions:

1. Randomization **tests** stay in by default: size is free, and they are the fallback when no asymptotic procedure
   passes size.
2. Skipped CIs are reported as "not assessed", never silently dropped.
3. `rand_ci = TRUE` opts in (duality for coverage, subsample for width).
4. Automatic exception: continuous classes with an additive generator and `transform_responses = "none"`, where
   coverage is exact by construction; only width is measured, on a small subsample.
5. Bootstrap CIs are never skipped: cheaper than rand CIs and the most likely to fail at small n.

**Test/CI pairing.** With rand CIs skipped, a recommendation can pair a randomization p-value with a Wald or profile
CI; near the boundary they can disagree (p = 0.04, CI covers 0). The advisor recommends them as a pair, flags the
discordance risk, and prefers the CI from the same statistic as the test where one exists (score CI with the
randomization-score test).

## 7. The rule and the recommendation

A rule object (versioned, hashed) holds: candidate procedures; alpha; size tolerance; ranking criterion; the effect
model per class; and the no-pass fallback (the studentized randomization test of the default class).

**Default size pass (owner, 2026-12-01,
[DECISION-v1.1.0-TODO-290a](../../future_release_plans/COMPLETED_DECISIONS.md#DECISION-v1.1.0-TODO-290a)):** size
<= alpha within Bonferroni tolerance. A procedure fails only if a one-sided exact binomial test of H0: size <= alpha
rejects at 0.05 / K, K = the number of procedures whose size the run measures (randomization tests are not counted).
Because the burden is on showing inflation, the number of size redraws is **derived, not guessed**: the advisor
picks `Nrep_W_size` as the smallest count at which the Bonferroni-corrected binomial test detects a target true size
(default 0.07 at alpha = 0.05) with 80% power, given K. Exact binomial, 2026-12-01:

| True size | K = 1 | K = 10 | K = 30 | K = 60 |
|---|---|---|---|---|
| 0.06 | 3,250 | 6,150 | 7,350 | 8,200 |
| 0.07 | 900 | 1,650 | 2,050 | 2,200 |
| 0.08 | 450 | 800 | 950 | 1,050 |
| 0.10 | 200 | 300 | 400 | 450 |

(At K = 30, 1,000 redraws detect only a true size >= 0.079; 2,000 detect >= 0.071.) The size run is cheap relative
to the others: `y` is fixed, randomization tests are skipped, one fit per procedure per redraw. It uses its own
redraw count, separate from the power / coverage runs, which need far fewer. Optional saving: a group-sequential
check that stops redrawing for procedures already clearly passing or failing (alpha-spending within each procedure's
Bonferroni share). The output states the target, the power and the detectable size achieved; if the user caps
`Nrep_W_size` below the derived count, the advisor warns and prints the detectable size it actually achieves. Target
and power (owner, 2026-12-01,
[DECISION-v1.1.0-TODO-290d](../../future_release_plans/COMPLETED_DECISIONS.md#DECISION-v1.1.0-TODO-290d)): catch a
true size of 0.07 at alpha = 0.05 with 80% power (~2,000 redraws at K = 30); the coverage gate uses the mirror target,
true coverage 0.93 at nominal 0.95, which needs the same counts with K_ci in place of K.

**Default ranking (owner, 2026-12-01,
[DECISION-v1.1.0-TODO-290c](../../future_release_plans/COMPLETED_DECISIONS.md#DECISION-v1.1.0-TODO-290c)):** among
size-passing procedures, the highest worst-case power at the target effect across generators, before-mode baselines
and AUC levels; ties go to the shortest median CI width among CIs that pass the coverage gate below.

**Coverage gate on the recommended CI (owner, 2026-12-01,
[DECISION-v1.1.0-TODO-290e](../../future_release_plans/COMPLETED_DECISIONS.md#DECISION-v1.1.0-TODO-290e)).** The
recommendation is a test + CI pair; the gate applies to the CI half only. Tests keep the model-free size gate alone.

- A CI may be recommended only if its coverage is >= nominal within Bonferroni tolerance: it fails if a one-sided
  exact binomial test of H0: coverage >= 1 - alpha rejects at 0.05 / K_ci, K_ci = the number of CIs whose coverage
  the run measures. This mirrors the size rule: a CI fails only when it is shown to under-cover.
- Coverage is the worst case across the realistic and floor generators (and, before `y`, across baselines), each
  against the class's own truth from the potential-outcome-table fit (§5), so no single effect model decides it.
- A CI reported "not assessed" (randomization CIs under the default `rand_ci = FALSE`) cannot be recommended, except
  the case that is exact by construction: continuous classes with an additive generator and
  `transform_responses = "none"`.
- If no CI passes, the advisor recommends the test alone and states that no CI met the coverage gate.
- Why only the CI: coverage at delta = 0 of a test-inverted CI is 1 - size, already gated; coverage at delta != 0
  depends on the effect model, so it gates what is reported as an interval but never the validity of the test.
- Replicates: the same detectable-shortfall logic as size (DECISION-v1.1.0-TODO-290d: catch true coverage 0.93 at nominal 0.95 with 80% power); the coverage
  runs reuse the power runs, and a test-inverted CI costs one test per replicate (duality, §6).

Optionally the rule maps pooled summaries to candidates before simulation ("event rate < 10% → drop Wald"). Since the
map uses only pooled data, the whole adaptive procedure is still one test whose selector is a function of `(X, y)`,
as in Hogg's adaptive test.

`$advise()` returns: the table (procedure × reference × generator × delta: size with MC interval, power, coverage,
width, pass/fail), the recommendation (test + CI pair, with flags), and the provenance record (§3).

## 8. `SimulationFramework` mapping and the changes it needs

| Advisor need | `SimulationFramework` hook |
|---|---|
| user's `X` | `X_mat`, no random X draws |
| redraws under the real design (incl. sequential) | `Nrep_W`, each design class randomizes itself |
| pooled `y` / baselines as control outcomes | `custom_replication_data_generator` returns them in `rep_data` (no `w`) |
| generators and couplings | `custom_apply_treatment_and_noise(y_linear_model, w, rep_data, state)` |
| several outcome draws per assignment (random couplings) | `Nrep_Y_w` |
| effect grid | `betaT`, converted per class (§5); `betaT = 0` is size |
| candidate list | `inference_classes_and_params` from `discover_applicable_inference_classes()` |
| parallelism, caching, resume | built in |

Gaps:

- **Per-class truth.** `make_estimand_fn` returns one scalar used as truth for **all** inference classes. Coverage
  across classes needs a truth per class. Extend it (additively) to return a named vector / function of class, filled
  from the potential-outcome-table fit. Default behaviour unchanged.
- **Never `custom_dgp`.** It turns the design into a non-randomizing data container. The advisor must refuse it.
- **Response-adaptive sequential designs (KK21).** Under `delta != 0`, outcomes must be generated as each subject
  arrives, because the design learns from them. Check how the treatment hook is called for `DesignSeqOneByOne*`; if it
  is called once after full assignment, add a per-arrival path. In after mode, redraws replay the real arrival order
  (valid under the sharp null: each unit's `y` is fixed).
- **Survival.** Potential censoring times in `rep_data`; the hook already returns `dead`.

`InferenceAdvisor` itself is then: the information barrier, the configuration, the conversion of `delta_c` ↔ `betaT`,
the summary table, the rule engine and the provenance record.

## 9. `InferenceSuite` hook

`run_all_inference(advice = adv)`: runs the recommended procedure first and labels it "chosen by InferenceAdvisor
under rule <version>" with the advisor's provenance record (§3). It also restricts the Cauchy-combined p-value to the size-valid procedures: one
anti-conservative procedure can dominate the Cauchy combination, and the advisor's size table gives it an honest
footing even for users who ignore the recommendation. With `advice = NULL` the output is unchanged (additive rule).

The advisor is a separate class, not part of `InferenceSuite`, because the contracts differ: the suite uses `w` and
outputs p-values; the advisor's validity rests on never seeing them. It also runs at a different time (design stage)
and at a different cost (thousands of refits: `SimulationFramework`'s workload).

## 10. Validation

The calibration study becomes the advisor's validator: a few nested cells that treat "advise, then test" as one
procedure (advisor run on pooled `y`, then the chosen test on the real `w`) and confirm it holds size, including one
cell where the before and after runs disagree, and one weak-null cell (report-only).

## 11. Regulatory framing: ICH E9 blind review

After mode is an automated, documented version of the blind review that ICH E9 already describes. Quotes checked
against the PDFs on 2026-12-01; the help page and vignette cite these.

- **ICH E9, Statistical Principles for Clinical Trials (1998):**
  <https://database.ich.org/sites/default/files/E9_Guideline.pdf>
  - Glossary, "Blind Review": "The checking and assessment of data during the period of time between trial
    completion (the last observation on the last subject) and the breaking of the blind, for the purpose of
    finalising the planned analysis."
  - §7.1 Evaluation and Reporting: the pre-analysis review, blinded to treatment, may cover the analysis sets,
    transformations, outliers and covariates, and "the use of parametric or non-parametric methods may be
    reconsidered. Decisions made at this time should be described in the report, and should be distinguished from
    those made after the statistician has had access to the treatment codes". That is the advisor's job, and its
    provenance record (§3) is the description.
  - §5.1 Prespecification of the Analysis: the statistical analysis plan "should be reviewed and possibly updated as a
    result of the blind review of the data ... and should be finalised before breaking the blind. Formal records should
    be kept of when the statistical analysis plan was finalised as well as when the blind was subsequently broken."
    The documentation says: run the advisor before unblinding, and keep its output with that record.
  - §5.4 Data Transformation and §5.7 (covariate adjustment decisions "should always be taken blind to treatment, for
    example at the time of the blind review") are the same principle for the choices the advisor automates.
- **ICH E9(R1) addendum, Estimands and Sensitivity Analysis (2019):**
  <https://database.ich.org/sites/default/files/E9-R1_Step4_Guideline_2019_1203.pdf>
  - §A.5.1 Main Estimation: "For a given estimand, an aligned method of analysis, or estimator, should be
    implemented". The estimand comes first. Classes target different estimands (marginal vs conditional log odds
    ratio, probit coefficient, risk difference), so the documentation must say that choosing across classes is a
    choice of estimand, which E9(R1) expects in the protocol; the blind review chooses the estimator and test within
    it. The default (`cross_estimand = TRUE`) compares across estimands; the documentation says that a user who
    wants to follow E9(R1) must set `cross_estimand = FALSE` and name the protocol's estimand (§2).

## TODOs

Phase A (core, continuous + incidence):

- [ ] TODO-1: `design_strip_w()`, `Design` recording its constructor arguments plus the read-only `get_design_spec()`, and `Design`'s private `reset_assignment_state()` (one override per design family
  with `w`-derived state; assigning methods clear the stripped flag). Tests: (i) **no dependence on `w`**: two finished
  copies of the same design with the same `X` and `y` but different `w` give `identical()` private state after
  `design_strip_w()`, for every design class (catches any forgotten `w`-derived field, including in future classes);
  (ii) **inert**: on a stripped instance of every design class, every public method outside the read-only allowlist
  errors with the design_strip_w() message, and `Inference*$new()`, `InferenceSuite$new()` and
  `SimulationFramework$new()` refuse it; `$clone()` stays inert; (iii) `get_design_spec()` round-trips: for every class,
  a design rebuilt by `SimulationFramework` from the spec redraws with the same distribution as the original (same
  constructor arguments, no auto-injected defaults); (iv) the user's original object is unchanged.
- [ ] TODO-1b: `InferenceAdvisor` R6 class skeleton: constructor contract (required `design` via
  `checkmate::assertR6`; accept only a `design_strip_w()` design (flag and all-`NA` `w`); `X` / `y` only when the design
  lacks them; refuse `custom_dgp`; `cross_estimand` / `estimand` validation
  of §2), modes, `$advise()`, print/summary. Tests: missing design errors; an unstripped design errors with the
  `design_strip_w()` hint; `X` or `y` passed when the design has them errors; outside the constructor check, no code
  path calls `get_w()` (a test double throws); `cross_estimand = FALSE` with no estimand, or one not valid for the design's response type (e.g.
  `"log_hazard_ratio"` on an incidence design), errors with the valid choices listed; `cross_estimand = TRUE` with an
  estimand errors; `cross_estimand = FALSE` restricts candidates to that tag.
- [ ] TODO-2: `SimulationFramework`: per-class truth from `make_estimand_fn` (additive; default unchanged). Tests:
  existing simulation tests unchanged; a two-class run with different truths.
- [ ] TODO-3: Generators 1-3 (size, realistic, floor) through `custom_replication_data_generator` /
  `custom_apply_treatment_and_noise`, with `y` fixed across `Nrep_W`.
- [ ] TODO-4: Potential-outcome-table conversion `betaT ↔ delta_c` (GLM-type: one fit; others: large MC), root-find,
  marginal common axis. Tests: logistic marginal vs conditional OR on a fixed X; monotonicity.
- [ ] TODO-5: Effect models: continuous additive, binary monotone coupling (logit, probit) and constant-flip
  fallback; cross-fitted, shrunken pooled fit with AUC rescaling. Tests: coupling reproduces
  `P(Y(1)=1|x) = expit(eta + delta)` to MC error; separation does not produce p = 0/1.
- [ ] TODO-6: Procedure grid and cost budget (§6): skip size for rand; duality coverage for score/LR/rand; width
  subsample; `rand_ci = FALSE` default with the additive-continuous exception; "not assessed" rows.
  The grid is a list of procedure specs per class (generated from the registry's per-family supported values,
  `unified_procedure_api.md` TODO-2), each resolved by `edi_resolve_spec()` before it runs, so every row names
  exactly what was measured (`se`, `df`, `B`, `r`, statistic). One-sided candidates follow
  DECISION-v1.1.0-TODO-299a where the advisor offers them.
- [ ] TODO-7: Rule object, provenance record (hashes of rule, `X`, `y`; version, seed, time), recommendation engine,
  no-pass fallback, test/CI pairing flag. The recommendation is a resolved spec (plus class and `estimand`),
  stored in the rule object and printable as the exact `compute_pval()` / `compute_ci()` call to run.
  - Decided 2026-12-01 (owner): size <= alpha within Bonferroni tolerance; see [DECISION-v1.1.0-TODO-290a](../../future_release_plans/COMPLETED_DECISIONS.md#DECISION-v1.1.0-TODO-290a).
  - Decided 2026-12-01 (owner): catch true size 0.07 (coverage 0.93) with 80% power; see [DECISION-v1.1.0-TODO-290d](../../future_release_plans/COMPLETED_DECISIONS.md#DECISION-v1.1.0-TODO-290d).
  - Decided 2026-12-01 (owner): rank by worst-case power, shortest CI width as tie-break; see [DECISION-v1.1.0-TODO-290c](../../future_release_plans/COMPLETED_DECISIONS.md#DECISION-v1.1.0-TODO-290c).
  - Decided 2026-12-01 (owner): coverage gate on the recommended CI (>= nominal within Bonferroni tolerance, worst case over generators; not-assessed CIs cannot be recommended); see [DECISION-v1.1.0-TODO-290e](../../future_release_plans/COMPLETED_DECISIONS.md#DECISION-v1.1.0-TODO-290e).
- [ ] TODO-8: Before mode: `baselines` list and worst-case size; X source for sequential designs. After mode: real
  pooled `y`, no lock check.
  - Decided 2026-12-01 (owner): no rule locking; the after run makes the choice, provenance hashes only; see [DECISION-v1.1.0-TODO-290b](../../future_release_plans/COMPLETED_DECISIONS.md#DECISION-v1.1.0-TODO-290b).
  - Decided 2026-12-01 (owner): all classes compete by default; `cross_estimand = FALSE` + a valid `estimand` (checkmate, from the design's applicable classes) for ICH E9(R1); see [DECISION-v1.1.0-TODO-290f](../../future_release_plans/COMPLETED_DECISIONS.md#DECISION-v1.1.0-TODO-290f).
  - Decided 2026-12-01 (owner): only designs passed through `design_strip_w()` are accepted; see [DECISION-v1.1.0-TODO-290g](../../future_release_plans/COMPLETED_DECISIONS.md#DECISION-v1.1.0-TODO-290g).
  - Owner decision pending: [DECISION-v1.1.0-TODO-290h](../../future_release_plans/PENDING_DECISIONS.md#DECISION-v1.1.0-TODO-290h) (form of `effects`).
  - Owner decision pending: [DECISION-v1.1.0-TODO-290i](../../future_release_plans/PENDING_DECISIONS.md#DECISION-v1.1.0-TODO-290i) (replicates for the power / coverage runs).
  - Owner decision pending: [DECISION-v1.1.0-TODO-290j](../../future_release_plans/PENDING_DECISIONS.md#DECISION-v1.1.0-TODO-290j) (selection settings in `advisor_rule()` or top-level).
- [ ] TODO-9: `InferenceSuite$run_all_inference(advice = )`: provenance line, size-valid-only Cauchy combination.
  Suite rows are keyed by `format(spec)` after `unified_procedure_api.md` TODO-9, so the advice matches rows by
  resolved spec, not by method name.
- [ ] TODO-10: Sequential designs: verify the treatment hook timing for `DesignSeqOneByOne*`; per-arrival outcome
  generation for response-adaptive designs (KK21); arrival-order replay in after mode.
- [ ] TODO-11: Calibration validator cells (§10).
- [ ] TODO-12: Vignette section and help page: the information rule table, the two modes, the blind-review framing
  (§11), the one condition the user must meet (run the advisor before anyone sees results that depend on `w`), and
  the limits (asymptotic size is measured not guaranteed; weak null; censoring caveat; estimand choice).

Phase B (remaining response types):

- [ ] TODO-13: Count (log-linear thinning / added events), ordinal (cumulative-link shift), proportion, survival (AFT
  with potential censoring times; Cox PH via pooled baseline hazard).

Phase C (randomization versions of the remaining statistics):

- [ ] TODO-14: Randomization LR and gradient statistics (as `edi_randomization(statistic = "lik_ratio" |
  "gradient")` values: registry entries + private implementations, or via `InferenceRandCustom`), and
  studentized variants where missing.

## Standing constraints

Additive: with no advisor object passed, every existing output is unchanged. New classes go through
`define_inference_class()` conventions where applicable; any new kernel follows the SEXP/RcppEigen and unity-group
conventions. Seeds per draw index (v1.1.0-TODO-48 reproducibility).
