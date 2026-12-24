# Changelog

All notable changes to `edi_kernels` are documented here. The version
number tracks `R/EDI/DESCRIPTION`'s `Version` field (see
`metadata/finished_features/v1_0_0/python_bindings_package_spec.md`'s
"Versioning" checklist item) — a `.postN` suffix is used for
Python-packaging-only changes that don't touch `R/EDI/src/*.cpp`.

## [Unreleased]

### Added

- Public kernels accept `api="canonical"` to use zero-based coefficient
  indices and common result keys. Existing calls keep legacy indexing and
  result keys during the transition and emit a `DeprecationWarning` when they
  use the legacy conventions.

### Changed

- `fast_ordinal_clmm(link="cauchit")` warns when a group has more than two rows. The random-effect
  integral is approximate there and the fit can be wrong at a random-effect standard deviation of
  about 1 or more. Results are unchanged; the other links are accurate on such groups.

- Renamed `pnorm_fast` / `dnorm_fast` to `fast_pnorm` / `fast_dnorm`, matching every other
  `fast_*` math utility. The old names still work but raise a `DeprecationWarning` and will be
  removed in a future release; they are no longer in `__all__`, so `from edi_kernels import *`
  does not bring them in. The C++ helpers in `R/EDI/src/fast_erfc.h` are unchanged.

- KK21 covariate weights (`kk21_continuous_weights_cpp`,
  `kk21_stepwise_continuous_weights_cpp`, shared with R): a covariate that
  predicts the responses so far exactly, with at least 5 residual degrees of
  freedom, now gets the weight instead of `eps` / `NA`. Perfect predictors
  split it uniformly when nothing else carries weight; otherwise they take 90%
  and the rest share 10% by their usual weights. Weights without a perfect
  predictor are unchanged (v1.0.7-TODO-50).

- `fast_probit_regression`: with `estimate_only=False` the result now holds
  `observed_information` (minus the Hessian of the, optionally weighted,
  log-likelihood at `b`), and `vcov` / `ssq_b_2` invert it instead of the
  expected information `XtWX` (unchanged), so they match R's
  `fast_probit_regression_with_var_cpp` again (DECISION-v1.1.0-TODO-311e).

### Fixed

- `fast_neg_bin`, `fast_hurdle_negbin` and `fast_truncated_negbin_count`: the likelihood, score and
  information are accurate when the dispersion theta is past 1e4 (the Poisson limit), where rounding
  error used to give wrong log-likelihoods or stop the fit. Every converged fit with an estimated theta
  past 1e4 now has `dispersion_at_poisson_boundary = True`, and hurdle fits accept a starting
  `log(theta)` up to 700 (was 20).

- `fast_log_pnorm` now evaluates both tails of the normal log-CDF
  (v1.0.7-TODO-60).
- `fast_beta_regression` now returns the fitted negative log-likelihood in
  `neg_loglik`, including in estimate-only mode (v1.0.7-TODO-123).

### Documentation

- Clarified that `smart_cold_start` defaults to `False` for
  `fast_logistic_regression` and `True` for `fast_probit_regression`.
  Each default matches the corresponding R kernel.
- `ols_hc2_post_fit`: the docstring now places it in the R package's
  `edi_wald()` vocabulary. It is the `"HC2"` type, the only robust-SE type
  Python exposes; Python has no `edi_wald()`, no `se` / `df` / `nuisance`
  argument, no other HC or CR type and no degrees-of-freedom rule. R's default
  pairs HC2 with the Bell-McCaffrey t reference on least-squares fits, which
  Python does not compute. A leverage-1 unit gets a finite, very large variance
  here, where R's `edi_wald(se = "HC2")` returns NA
  (`hc_sandwich_standard_errors_all_classes.md` TODO-9).

## [1.0.5] - 2026-12-10

Kernel-level changes in `R/EDI/src/*.cpp` since the `py-v1.0.2` tag, so per
the versioning rule above this is a real version, not a `.postN`. It tracks
the R 1.0.4 correctness release and the 1.0.5 development version described
in `R/EDI/NEWS.md` (no Python 1.0.4 was released); the Python
bindings compile the same kernel sources and inherit these fixes verbatim.
Fixes that live only in the R layer are described in `R/EDI/NEWS.md` and do
not apply here. Seeded output is unchanged: the portable Fisher-Yates shuffle
and thread-count-independent draws affect only R-side designs, and no shuffle
or permutation function is exposed in Python.

### Added

- Input checks for every kernel (v1.0.6-TODO-101). Each exported function
  is now a thin Python wrapper (same name, signature, docstring and type
  stub) around the compiled `_core` function. It checks its inputs first and
  raises `ValueError` naming the bad argument: finite numeric data, 0/1
  treatment and event vectors (`w`, `w_r`, `dead`), matching lengths
  (`X` rows, `y`, `w`, `group_id`, `weights`, ...; also `coef_hat` against
  the columns of `X_fit`), counts (`maxit`, `n_gh`, `K`, `j`, `j_T`), and
  choices (`reference`, `requested_stat`, `method`, `family`, `link`).
  Arguments that use NaN on purpose (censoring codes in
  `fast_weibull_regression_general`, the non-finite `y` values that
  `wilcox_hl_point_estimate` drops, and the elementwise math utilities) are
  not checked for finiteness. Before this, a 1/2- or -1/1-coded `w` made
  `wilcox_hl_point_estimate`, `get_survival_stat_diff` and
  `fast_ridit_analysis` return `nan` with no error, and a 1/2-coded `w`
  made `fast_logrank_stats` return a sign-flipped `beta_hat`
  (v1.0.6-TODO-86).
  Mismatched lengths could read past the end of the shorter array (for
  example `fast_lbeta` loops over `a` and indexes `b`).
- `set_checks(enabled)` and `get_checks()`, the Python version of R's
  `should_run_asserts()`. `set_checks(False)` skips the optional checks
  (finite values, ranges, counts, choices), which cost about 20 µs a call.
  The 0/1 and matching-length checks always run. The rules live in one
  table, `edi_kernels._checks.KERNELS`. `python/tests/test_input_checks.py`
  checks that table against the type stub, the R exports, and the R
  checkmate rules in `R/dev_tests/checkmate_argument_contracts.csv`.
  No C++ changed (the wrappers are pure Python; users get them with the next
  wheel). Calls that were already valid give the same results.
- Variance outputs for `fast_ols`, `fast_logistic_regression`,
  `fast_probit_regression`, `fast_poisson_regression` and `fast_neg_bin`
  (v1.0.6-TODO-87). With `estimate_only=False` each now also returns
  `vcov` (the coefficient covariance matrix; for `fast_neg_bin` over
  `[beta, log(theta)]`) and `ssq_b_2` (the variance of coefficient 2, usually
  the treatment), and `fast_ols` also returns `sigma2_hat`. These are the
  numbers R's `*_with_var_cpp` twins return (checked against EDI 1.0.4 to
  8 significant digits); read `vcov[j - 1, j - 1]` for R's `ssq_b_j`.
  Fixed coefficients (`fixed_idx`) have `nan` rows and columns, and a
  singular information matrix gives an all-`nan` `vcov` instead of an
  error. The Python wrappers compute them from the `XtWX`, `b`, `X` and `y`
  the kernels already return, so no C++ changed and no new binding was
  needed.
- `fast_zero_one_inflated_beta` now returns what R's export returns: `b`,
  `log_phi`, `zero_one_b0`, `zero_one_b1`, `vcov`, `observed_information`,
  `fisher_information`, `information`, `information_type`, `hessian` and
  `min_eigenvalue_information`. It takes `estimate_only` (default `False`;
  see Changed) (v1.0.6-TODO-333).
- `fast_robust_regression` now returns `min_eigenvalue_information` and,
  unless `estimate_only`, `ssq_b_j` (`nan` where R gives `NA`) and
  `fisher_information`, as R's export does (v1.0.6-TODO-333).
- `fast_clogit_plus_glmm`'s `weights_disc` and `weights_conc` arguments are
  now in the type stub and the input checks (v1.0.6-TODO-333).

### Changed

- `fast_zero_one_inflated_beta`: a default call (`estimate_only=False`) now
  also computes the Hessian and the information matrices, so it is slower;
  `estimate_only=True` keeps the old, estimate-only path (v1.0.6-TODO-333).

- The `fast_ordinal_*` cumulative-link kernels no longer return a
  `fisher_information` key: it held the observed Hessian. Use
  `observed_information` / `information` (v1.0.6-TODO-215).
- `fast_logistic_regression` and `fast_probit_regression` no longer return
  `ssq_b_j`, `dispersion` and `sigma2_hat`, and `fast_poisson_regression` no
  longer returns `dispersion`: the C++ never filled them, so they were always
  `nan` (v1.0.6-TODO-87). `ssq_b_2` is now filled (see Added) and is left
  out when `estimate_only=True`.
- `fast_wilcox_hl`: the Hodges-Lehmann variance is recalibrated. The
  rank-sum variance was too small by a factor of 2 pi / 3 in the balanced
  case, and the matched-pairs Walsh variance now carries the same factor.
  Standard errors and confidence intervals change.
- `fast_ridit_analysis`: a category missing from the reference group now
  scores the cumulative reference mass below it instead of averaging the
  neighbouring ridits. With `reference="treatment"` the estimate is
  `0.5 - mean_ridit_c`, so the estimate keeps the treated-minus-control
  orientation for every `reference`.
- `fast_ridit_analysis`: the returned `se` is now the DeLong (1988) standard
  error of the underlying Mann-Whitney contrast,
  Var(V10)/n_T + Var(V01)/n_C (times n_C/N for a pooled reference). The old
  SE treated the reference arm's ridit scores as fixed, ignoring that arm's
  sampling variability, so it was too small. It now matches the R class
  `InferenceOrdinalRidit`. Standard errors (and any interval built from them)
  get larger; the estimate is unchanged.
- `gee_pairs_singletons`: the exchangeable correlation estimate now uses
  geepack's Pearson dispersion correction and degrees-of-freedom
  denominators, and no longer changes when all weights are rescaled
  together. Estimates move.
- `fast_poisson_glmm`: the default `n_gh` (Gauss-Hermite nodes) is now 60
  (was 20), so default results move. The cold start adds a fixed-effects
  Poisson fit as a further start, and an error is raised if no start gives a
  finite fit.
- `get_survival_stat_diff(..., "restricted_mean")`: both arms are now
  integrated to a shared horizon, the smaller of the two arms' largest
  times. Before, each arm was integrated to its own last time, so the
  estimate changes whenever the arms' follow-up differs.
- `fast_log_binomial_regression` and `fast_identity_binomial_regression`
  (and their `_with_var` variants): the IRLS solver handles the
  mean-support boundary properly. Rows at the boundary are held fixed in the
  step, a step that line-search halving shrank to nothing no longer counts
  as convergence, and near the boundary `converged=True` requires the KKT
  conditions to hold. The identity link damps cycling after 20 iterations.
  Two new result fields: `kkt_converged` and `n_active_bounds`. Interior fits
  are unchanged; boundary fits move or now report `converged=False` where
  they used to report `True`.
- `fast_zinb_with_var`: a new `covariance_type` result field says how the
  covariance was formed (`"pseudo_inverse_identified_coordinates"` for a
  singular information block, `"observed_conditional_on_*_boundary"` at a
  boundary fit).
- `optimization_alg="newton_raphson"` (any kernel): a fit whose line search
  stalls at an optimum, with a gradient small relative to the Hessian scale,
  is now reported as `converged=True`. It used to be `False`.
- Warm starts are validated: a `warm_start_beta`, `warm_start_params` or
  `warm_start_fisher_info` of the wrong length or shape (or non-finite) now
  raises an error instead of being silently ignored. This covers nearly
  every kernel that takes one: linear, logistic, probit, Poisson, negative
  binomial, log- and identity-binomial, beta, zero/one-inflated beta,
  zero-inflated negative binomial, zero-augmented Poisson, the hurdle models,
  the ordinal models (including stereotype), Cox, general Weibull, Weibull
  frailty, the Gaussian LMM, the Poisson, logistic, ordinal and hurdle
  Poisson GLMMs, `fast_clogit_plus_glmm`, `fast_cpoisson_combined`, GEE and
  the dependent-censoring transform. `fast_coxph_regression` also now passes
  `warm_start_fisher_info` through to the optimizer.
- `fixed_idx` / `fixed_values` are validated up front (length mismatch and
  out-of-range indices raise) in the kernels that accept them. Indices are
  1-based, as the corrected docstrings now say.
- `fast_coxph_regression` and `fast_stratified_coxph_regression`: the default
  `maxit` is now 100 (was 20), matching the R kernels, which were raised from
  20 to 100 because the cap stopped some fits one to three iterations short.
  Fits that converged before still return the same result; fits that hit the
  old cap now run on to convergence (v1.0.6-TODO-72, GitHub issue #33).
- `fast_ordinal_clmm`: `converged` is now judged by the projected gradient
  (KKT at the `sigma -> 0` lower bound), with a threshold of 1e-4. It used
  to be L-BFGS's own flag, which also counted a stall in the relative change
  of the objective as convergence. A multistart winner that fails the test
  is polished with a tight L-BFGS restart and then damped Newton steps. When
  a winner sits at the `sigma -> 0` boundary far from stationary, every
  start is polished and the best one re-selected, since another start's
  basin can hold the interior optimum. With `n_gh` above 20 (the default
  stays 20), the starts run on a 20-node rule and only the best is refit on
  the requested rule; the reported fit is the requested rule's optimum.
  Fits can move, and some that used to report `converged=True` now report
  `False` (v1.1.0-TODO-265).

### Fixed

- Likelihood kernels that use the shared L-BFGS / Newton wrapper (NegBin,
  Poisson, probit, beta, ZINB and others) and the Poisson and probit IRLS
  kernels use a scale-aware convergence rule, so ill-conditioned or large-scale
  designs no longer stop early or report a correct fit as unconverged
  (v1.0.6-TODO-169, v1.0.6-TODO-170).
- `fast_neg_bin` now returns the negative log-likelihood (`neg_loglik`, equal to
  -`logLik` from R's `fast_neg_bin_cpp`) and the fitted means `mu = exp(X b)`;
  both were previously `nan` / empty (v1.0.6-TODO-188).
- `fast_clayton_weibull_aft_optim`: the dependence parameter is capped at
  `log_theta = 6` (`log_theta_at_upper_bound` reports a capped optimum), a
  stale-gradient bug is fixed, and the likelihood ratios are overflow-safe.
- Multi-start fitting for the Poisson GLMM, logistic GLMM and ordinal CLMM
  kernels.
- `fast_logistic_glmm`: the Hessian entry for `log_sigma` applied `sigma`
  twice.
- `fast_zero_augmented_poisson_with_var`: a singular or non-finite free
  information block now returns a `NaN` covariance and
  `information_invertible = False` instead of inverting blindly.
  `fast_zinb_with_var` sets `information_invertible = False` too, but returns
  a pseudo-inverse: only the coordinates the data cannot identify are `NaN`
  (see `covariance_type` above).
- `fast_coxph_regression` and `fast_stratified_coxph_regression`: the risk-set
  sums are accumulated from the end. The old running difference cancelled to
  rounding noise when one subject dominated, which gave wrong
  log-likelihoods. Newton-Raphson (the Python default) now refuses a step
  that does not lower the negative log-likelihood. A fit could previously
  diverge and still report `converged=True`.
- `fast_probit_regression`: a fit with a row whose linear predictor is past
  the +/-8 clamp on the wrong side of its outcome now reports
  `converged=False`. Such saturated fits used to report convergence with a
  zero gradient.
- Ordinal kernels (`fast_ordinal_regression`, the probit, cauchit and cloglog
  variants, `fast_adjacent_category_logit`,
  `fast_continuation_ratio_regression`): when a non-binary covariate is badly
  scaled, a fit that fails a Newton-decrement check is reported as
  `converged=False` rather than converged. Estimates are never changed, and
  fits with well-scaled covariates are identical.
- `fast_dep_cens_transform_optim`: the gradient for `atanh(rho)` is zeroed at
  its +/-3 clamp. L-BFGS used to keep pushing on that flat coordinate, fail
  and return `NaN` (about 19% of bootstrap-like resamples).
- `fast_robust_regression`: non-finite values in `X` or `y` now raise
  `ValueError` instead of silently returning zero coefficients.
- `fast_weibull_regression_general`: the smart cold start used a mistyped
  Euler constant (0.5722 instead of 0.5772). Only the starting values change.
- `fast_poisson_regression`: with large counts the first IRLS step from the
  default zero start overshot, no step-halving was accepted, and the fit
  stopped at `b = 0` with `converged=False`. When the zero cold start fails
  to converge, the kernel now refits once from the `log(y + 0.1)` start
  (`glm()`'s starting values) and returns that fit if it converges. A fit
  that converges from the zero start is unchanged (v1.0.6-TODO-394,
  v1.0.6-TODO-395, v1.0.6-TODO-396).
- `fast_hurdle_negbin`: near the Poisson limit (very large `theta_hat`),
  where the observed information is not positive definite, the count fit
  falls back to the expected information. That series now uses four running
  sums per row; it used to build a one-row model for every term, which made
  a single fit take from seconds to hours. Ordinary fits are unchanged. At
  the Poisson limit, where `theta_hat` is effectively infinite either way,
  the coefficients can move slightly (by 5e-5 in one test fit)
  (v1.0.6-TODO-411).

### Documentation

- `fast_gaussian_lmm`, `fast_poisson_glmm`, `fast_logistic_glmm` and
  `fast_hurdle_poisson_glmm`: the docstrings said `X` has "no intercept
  column", but these models need one (beta_0 is the intercept; the R classes
  pass columns intercept, treatment, covariates). Leaving it out fits a
  different model (v1.0.6-TODO-85). The `.pyi` stub is fixed now; the
  compiled docstrings are fixed in the binding sources and ship with the
  next wheel. The ordinal and Cox kernels really do take `X` without an
  intercept, and their docstrings are unchanged.
- Docstrings and the `.pyi` stubs describe the ridit orientation, the
  Clayton `log_theta` cap, `information_invertible`, and the 1-based
  `fixed_idx` convention. The `.pyi` stub now shows `fast_poisson_glmm`'s
  `n_gh = 60` default, and the `fast_zinb_with_var` docstring describes its
  pseudo-inverse covariance.

### Packaging and build

- 32-bit ARM builds (piwheels) now compile one source file per translation
  unit with a single-slot compile pool and lower GCC garbage-collector
  thresholds, after 1.0.1 and 1.0.2 ran out of memory there. Other platforms
  keep the unity build.
- OpenMP kernels no longer call `omp_set_num_threads`; they scope the thread
  count to each parallel region, so the global OpenMP setting is not changed
  by a kernel call. Numerical results are unaffected.
- The default build is now portable: no `-march=native` unless you opt in
  with `-DEDI_PY_PORTABLE=OFF` (pip:
  `--config-settings=cmake.define.EDI_PY_PORTABLE=OFF`) or `EDI_PORTABLE=0`,
  the same default as the R package. Before, a plain `pip wheel` or
  `pip install .`, and every install from the sdist, built for the build
  machine's CPU. A wheel built that way on an AVX-512 machine crashed
  `import edi_kernels` with SIGILL on an AVX2-only CPU
  (ds-python-kernels-44358267779-f1, v1.0.6-TODO-284). The PyPI wheels were
  already portable and are not affected. CI now disassembles every Linux
  x86-64 wheel and fails on any AVX or AVX-512 instruction
  (`.github/scripts/check_wheel_isa.py`). The READMEs state the CPU
  baseline: any 64-bit x86 CPU.

### Tests

- `test_glmm_x_includes_intercept.py` checks that `fast_gaussian_lmm` with
  the documented `X` layout reproduces `InferenceContinKKGLMM`'s estimate, and
  `test_glm_variance_outputs.py` checks the new variance outputs against R's
  `*_with_var_cpp` kernels.
- New or updated Python tests cover the Clayton/Weibull AFT optimizer,
  dependent-censoring transform, logistic and Poisson GLMMs, logistic
  regression, ordinal CLMM, ridit analysis, general Weibull regression,
  zero-augmented Poisson, zero-inflated negative binomial, GEE pairs and
  singletons, and the survival statistic difference.

## [1.0.2] - 2026-09-24

Kernel-level changes in `R/EDI/src/*.cpp` since the `v1.0.1` tag, so per the
versioning rule above this release is not a `.postN`; it tracks
`R/EDI/DESCRIPTION`'s own `1.0.1` -> `1.0.2` bump. The Python bindings
compile the same sources and inherit these fixes verbatim. Fixes that live
only in the R layer (randomization worker caches, `stable_signature`,
class-level standard-error logic) are described in `R/EDI/NEWS.md` and do
not apply here.

### Fixed

- `fast_probit_regression`: the L-BFGS objective held a dangling
  `Eigen::Ref` to a temporary (its constructor argument), producing
  non-deterministic optimizer results and `NaN` negative log-likelihoods.
  The objective now owns a row-major copy of the design matrix.
- `fast_log_binomial_regression`: zero-weight rows no longer constrain the
  `[0, 1]` mean support (they are absent from the likelihood), so valid fits
  are no longer rejected because of them.
- `fast_robust_regression`: `method` other than `"M"`/`"MM"` is rejected up
  front (including before the OpenMP region of the bootstrap kernel, where
  an exception would terminate the process).
- `generate_permutations_*` (Efron biased-coin): the assignment probability
  compares raw arm counts, as `DesignSeqOneByOneEfron::assign_wt()` does, so
  permutations follow the design's rule for every `prob_T` (ties use
  `prob_T`); previously weighted counts were compared, which differs for
  `prob_T != 0.5`.
- `fast_weibull_regression` and `fast_coxph_regression`: with fixed
  (held) coefficients, the covariance is computed from the free-parameter
  information block only and expanded back, so the fixed rows' `NaN`s cannot
  contaminate the free standard errors (the Cox robust sandwich too).
- `fast_wilcox_hl`: the interrupt poll is skipped whenever an OpenMP
  parallel region is active, since R's interrupt machinery is restricted to
  the main R thread.
- `fast_zero_one_inflated_beta`: a `warm_start_params` vector whose length is not
  `p + 1 + 2 * p_zero_one` (or a mis-sized `warm_start_fisher_info`, or `X`,
  `X_zero_one` and `y` with different row counts) is now rejected with an
  ordinary error. Previously the optimizer read and wrote past the parameter
  buffer (heap corruption found under valgrind, which could abort the process
  later).
- `fast_ordinal_clmm`: mismatched `X`/`y`/`group_id` lengths now raise a
  clear error instead of reading out of bounds.

### Documentation

- `fast_zero_augmented_poisson`: the documented return on an internal optimizer
  exception now matches what the kernel already returned in 1.0.1 (a full
  diagnostic list with `converged = FALSE`, starting-value `params` and
  information, and `exception_message`, not a bare two-field list). No
  behavior change.
- `edi_kernels/__init__.py` gained a module-level docstring spelling out
  "EDI (Experimental Design and Inference)" (same name-collision rationale as
  the `1.0.0.post5` metadata rewrite -- "EDI" alone reads as Electronic Data
  Interchange to a search engine) and summarizing what the package binds, so
  `help(edi_kernels)` and `python -c "import edi_kernels; help(edi_kernels)"`
  now describe the project instead of returning nothing.

### Changed

- README (PyPI page) benchmark tables refreshed from a fresh
  `benchmark_model_fits_python.py` run (single core, fixed per-class RNG seeds
  so datasets no longer shift when benchmark rows are added or reordered).
  Absolute timings are not comparable to earlier releases' tables.

## [1.0.1] - 2026-09-14

Kernel-level changes in `R/EDI/src/*.cpp` (commits `831be080`, `c289adfa`,
`5e8f4578`, 2026-09-03 to 2026-09-07), so per the versioning rule above this
release is not a `.postN`; it tracks `R/EDI/DESCRIPTION`'s own `1.0.0` ->
`1.0.1` bump. The fixes below came out of the R package's comprehensive-suite
testing rounds; the Python bindings compile the same sources, so they
inherit them verbatim.

### Fixed

- `fast_zinb` / `fast_zinb_with_var`: zero-inflated negative-binomial fits
  whose zero-inflation submodel has nothing to explain (no excess zeros in
  the data) no longer return an arbitrary large-magnitude zero-inflation
  intercept with a spurious `converged=True`. The logit score in that block
  vanishes exponentially as the intercept runs to minus infinity, so the
  L-BFGS gradient-norm stopping rule was satisfied at intercepts as shallow
  as about -15, well short of any real optimum. A new boundary fallback in
  `fast_zinb.cpp` detects the collapse (every observation's zero-inflation
  linear predictor at or below -10, i.e. pi below ~4.5e-5, with a
  near-stationary count/dispersion block) and refits the reduced plain
  negative-binomial likelihood with the zero-inflation part switched off,
  which has no numerical landmine at that boundary. The returned `params`
  stay in the full ZINB layout: the zero-inflation slopes are zeroed and its
  intercept is anchored at -10 so the vector remains an evaluable point.
  Only the pi -> 0 direction is handled; pi -> 1 for every observation is
  left to the ordinary fit path.
- `fast_zinb_with_var` results gain a `zero_inflation_at_boundary` bool
  (alongside the existing `dispersion_at_poisson_boundary`) and report
  `reduced_model = "NegBinNoZI"` when that fallback supplied the fit. In
  that case `vcov` is computed conditional on the boundary: the whole
  zero-inflation coefficient block is dropped from the information matrix
  before inversion (mirroring the single-index dispersion treatment at the
  Poisson boundary), since that block is not identified once pi == 0
  identically. `fast_zinb`'s point-estimate-only dict is unchanged in shape
  (it never surfaced `reduced_model` either).
- `fast_zinb` / `fast_zinb_with_var` with `fixed_idx`/`fixed_values`: when
  the dispersion hit the Poisson boundary and the reduced ZIP refit took
  over, the caller's zero-based `fixed_idx` was handed to a helper that
  expects one-based indices, so the constrained refit pinned the parameter
  *before* the requested one (for example the intercept instead of the
  treatment coefficient). Off-by-one corrected; unconstrained fits and fits
  that never reach the Poisson boundary were unaffected.
- `LikelihoodFitResult` (`_helper_functions_core.h`) gained the
  `zero_inflation_at_boundary` member, defaulting to `false` for every
  non-ZINB likelihood. Anyone consuming that struct through the vendored
  headers should note the added field.

### CI

- Dropped the Bullseye/Python 3.9 ARMv7 sdist-parity job from
  `build-wheels.yml`. piwheels now lists Bullseye as end-of-life and runs
  only Bookworm and Trixie builders for this package, and Debian 11 left
  LTS on 2026-08-31, after which its security-suite packages started
  disappearing from the mirrors while the `debian:bullseye` image's base
  packages still pin those exact versions, so the container could no
  longer resolve an `apt-get install` at all. The Bookworm/3.11 and
  Trixie/3.13 parity jobs are unchanged; x86/macOS/Windows 3.9 wheels are
  still built by cibuildwheel.

### Not affecting `edi_kernels`

Listed so the source diff and this log reconcile; none of these reach the
Python module.

- `fast_clogit_plus_glmm.cpp`: the R-side `get_clogit_plus_glmm_hessian_cpp`
  wrapper was returning the *negated* information matrix (negative definite),
  which made every R score test built on it silently return NA. That wrapper
  sits inside an `#ifndef EDI_CORE_ONLY` block and is not compiled into the
  Python build; `fast_clogit_plus_glmm` here already used the objective's
  positive information matrix directly, so its `vcov`/`hessian` were correct
  before and after.
- `fast_coxph_regression.cpp`: roxygen documentation only, for the
  `delta` argument of the R-side Cox randomization-bootstrap routine (which
  is not bound in Python). No code change.
- `fast_zinb.cpp`'s Rcpp entry point `fast_zinb_cpp` (also
  `EDI_CORE_ONLY`-excluded) additionally pads its score vector to full
  length at the ZIP limit and reports a
  `"observed_conditional_on_zero_inflation_boundary"` covariance type; both
  are R-only output fields.
- `_helper_functions_core.h`'s `edi_check_R_user_interrupt()`/
  `edi_check_time_budget()` gained a guard against crashing on a worker
  thread when called from inside `#pragma omp parallel`
  (`compute_coxph_rand_bootstrap_parallel_cpp`'s per-draw refit loop;
  commit `c4dbf91f`). Both functions' entire bodies are already
  `#ifndef EDI_CORE_ONLY`-gated to no-ops, so the guard — and the crash it
  fixes — exists only in the R build; nothing changes for the Python
  module.

## [1.0.0.post6] - 2026-08-31

Packaging-only release addressing the remaining piwheels build failures;
none of these changes touches `R/EDI/src/*.cpp`.

### Fixed

- Fixed the Bookworm/Python 3.11 and Trixie/Python 3.13 piwheels builds,
  which reached the C++ compiler in `1.0.0.post5` but exhausted worker memory
  while Ninja compiled several large unity translation units concurrently.
  Bullseye/Python 3.9 had already succeeded and published ARMv6/ARMv7 wheels.
- Properly disabled pybind11's automatic release-mode LTO by defining
  `CMAKE_INTERPROCEDURAL_OPTIMIZATION=OFF` before `pybind11_add_module`.
  The previous target-level `-fno-lto` appeared before pybind11's appended
  `-flto=auto` and was therefore ineffective.
- On 32-bit ARM, CMake now serializes `_core` compilation through a one-slot
  Ninja job pool and reduces `UNITY_BUILD_BATCH_SIZE` from 10 to 4. Other
  architectures retain the existing parallel build and batch size.
- The ARMv7 sdist parity containers are now limited to 4 GiB of memory with
  swap disabled, so GitHub CI exercises a piwheels-like memory ceiling rather
  than silently borrowing the host runner's substantially larger allocation.

## [1.0.0.post5] - 2026-08-31

Packaging-only release — none of this touches `R/EDI/src/*.cpp`. Pure
registry-metadata/discoverability work (see the repo-root
`improve_discoverability.md` plan, Tier 1): the goal is that PyPI search —
and anyone, human or AI agent, searching by the statistical task they are
trying to do rather than by package name — can actually find this package.
"EDI" alone is a hopeless search term (it overwhelmingly means Electronic
Data Interchange), so the metadata now spells out "Experimental Design and
Inference" and the model families by name.

### Packaging

- `python/pyproject.toml`: rewrote the one-line `description` to be
  task-oriented ("Fast C++ statistical model-fitting kernels (GLM, GLMM,
  survival, count, ordinal, proportion models) from the EDI Experimental
  Design and Inference project -- pybind11 bindings, no R/Rcpp dependency")
  instead of implementation-only ("Python bindings for EDI's C++
  model-fitting kernels"), and added the previously entirely absent
  `keywords` (13: statistics, experimental-design, statistical-inference,
  randomization-inference, clinical-trials, glm, glmm, logistic-regression,
  negative-binomial, ordinal-regression, survival-analysis, eigen,
  high-performance) and `classifiers` (14: Development Status 5, Intended
  Audience Science/Research, Python 3.9-3.13, C++,
  Scientific/Engineering (:: Mathematics), Linux/macOS/Windows). No
  `License ::` classifier deliberately — PEP 639 forbids combining one with
  the existing SPDX `license = "GPL-3.0-only"` expression.
- Continued remediation of the failed
  [piwheels `edi-kernels` builds](https://www.piwheels.org/project/edi-kernels/).
  The ARMv7 sdist parity matrix now obtains binary NumPy dependencies from
  piwheels and installs the native Python, BLAS, pkg-config, and Eigen
  development packages needed for an actual source build. CMake's Eigen and
  LBFGSpp fallbacks now download pinned, SHA-256-verified release archives
  instead of requiring an undeclared `git` executable in minimal build
  environments.
- Consolidated every release-blocking validation into the wheel workflow's
  dependency graph: Python tests, coverage, wheels, sdist verification, and
  the Bullseye/Python 3.9, Bookworm/Python 3.11, and Trixie/Python 3.13 ARMv7
  sdist builds must all succeed before the PyPI publish job can start. The
  `pypi` GitHub environment additionally requires final manual approval.

### Documentation

- `python/README_PYPI.md`: removed the "(not yet on CRAN)" parenthetical
  from the R-package cross-reference — the CRAN submission is imminent, so
  the line would become stale misinformation on the PyPI page (which cannot
  be edited for an already-published version) the moment the release lands.
- `python/README.md`, `python/README_PYPI.md`, and `python/CITATION.cff`
  (title + abstract): the opening description now spells out "EDI
  (Experimental Design and Inference)" instead of the bare acronym — same
  name-collision rationale as the pyproject metadata rewrite above.
  `CITATION.cff`'s `version`/`date-released` also caught up (they still
  said `1.0.0.post3` / 2026-08-17).

## [1.0.0.post4] - 2026-08-30

Note this one is not packaging-only despite the `.postN` suffix — it fixes
correctness/memory-safety bugs in `R/EDI/src/*.cpp` kernels bound in Python
(`R/EDI/DESCRIPTION`'s `Version` remains `1.0.0`, unbumped).

### Fixed

- `fast_ordinal_glmm`: matched-pair `group_id`s that weren't contiguous in
  row order were silently split into singleton groups instead of being
  merged into their true group, because the adaptive-quadrature likelihood
  assumed rows were pre-sorted by group. Rows are now stable-sorted by
  `group_id` internally before the random-effect integration, so results no
  longer depend on input row order (`R/EDI/src/fast_ordinal_glmm.cpp`).
  The optimizer also now retries from multiple `log_sigma` starting points
  (including near the zero-variance boundary) and keeps the best finite
  fit, then applies a projected-score convergence check and, when needed,
  a damped-Newton polish. Near-zero random-effect variance is handled as a
  valid constrained boundary: its KKT-satisfied variance coordinate is
  omitted from convergence and treatment-variance calculations instead of
  causing an otherwise valid fixed-effect fit to fail. Excursions beyond
  `max_abs_log_sigma` now receive a differentiable quadratic penalty rather
  than an objective/gradient-inconsistent hard clamp. Result dictionaries
  additionally expose `score`, `newton_polish_attempted`,
  `newton_polish_accepted`, and `newton_polish_iterations`; invalid
  `X`/`y`/`group_id`/control arguments now raise instead of producing silent
  garbage.
- `fast_adjacent_category_logit`: probability and Hessian evaluation now use
  an additive log-space recurrence with log-sum-exp normalization. The old
  recurrence exponentiated raw thresholds and linear predictors before
  normalization, which could overflow to `Inf`/`NaN`, exhaust `maxit` on
  ordinary data, or return non-finite parameters from an all-zero start
  (`R/EDI/src/fast_adjacent_category_logit.cpp`).
- `fast_neg_bin`, `fast_zinb`, `fast_zinb_with_var`,
  `fast_hurdle_negbin`, and `fast_truncated_negbin_count` now recognize the
  negative-binomial Poisson limit as a valid constrained solution when
  `theta >= 1e4`, the non-dispersion score has converged, and a forward
  `log(theta)` probe confirms that the likelihood is still improving toward
  the boundary. Such fits no longer fail solely because the dispersion score
  cannot vanish at finite `theta`. Their result dictionaries now include
  `dispersion_at_poisson_boundary`; variance calculations condition on that
  boundary by excluding the nonregular dispersion coordinate
  (`R/EDI/src/_negbin_boundary_convergence.h` and the NegBin-family kernels).
  ZINB additionally evaluates the exact zero-inflated Poisson-limit objective
  and coefficient score when the finite-theta negative-binomial expression
  becomes non-finite at enormous `theta`, avoiding `lgamma`/cancellation
  overflow. Direct boundary acceptance still requires the analytic dispersion
  score to point toward increasing `theta` and the exact limit likelihood to
  be no worse than a finite `theta = 1e4` anchor, so an unrelated failed fit
  is not reclassified as converged. If those strict predicates reject the
  fit in the Poisson-limit region—or the finite-theta objective is itself
  non-finite—the kernel now attempts a reduced ZIP refit using the stable
  exact-limit likelihood, preserving fixed coefficient constraints. An
  ordinary failed ZINB fit with finite dispersion and a finite objective is
  never silently replaced by ZIP; only if an eligible reduced refit also
  fails does the kernel fall back to the generic boundary rule. A successful
  reduced refit returns the ZIP coefficients in the ZINB-shaped parameter
  vector with `log(theta) = log(1e4)`, sets
  `dispersion_at_poisson_boundary = True`, and `fast_zinb_with_var` tags the
  provenance as `reduced_model = "ZIP"`. Its score, information, and
  covariance are then derived from the reduced ZIP Hessian while excluding
  the nonregular dispersion coordinate (`R/EDI/src/fast_zinb.cpp`).
- `gee_pairs_singletons`: fixed a stack-buffer-overflow — the binding's
  locally mirrored `GEEResult` struct was missing the
  `hit_iteration_cap`/`gradient_norm` fields present in the real struct in
  `R/EDI/src/fast_gee.cpp`, so the compiled kernel wrote those two fields
  past the end of the caller's (shorter) stack-allocated struct, corrupting
  the stack. Reproduced reliably in editable/system-BLAS installs and hung
  the `python-tests.yml` CI workflow; PyPI's published `1.0.0.post3` wheel
  (built via `cibuildwheel`'s manylinux image) was unaffected
  (`python/cpp/bindings_incidence.cpp`).

### Packaging

- Attempted to fix the failed [piwheels `edi-kernels` builds](https://www.piwheels.org/project/edi-kernels/).
  Every `1.0.0.post3` build on piwheels' 32-bit Raspberry Pi workers failed
  during PEP 517 build-dependency resolution, before CMake or the C++
  compiler ran, because `scipy-openblas32` publishes no `armv7l`/`armv6l`
  wheel or source distribution. Both the build-system and runtime
  `scipy-openblas32` requirements are now restricted to the architectures
  for which it publishes wheels (`x86_64`, `AMD64`, `aarch64`, and `arm64`),
  allowing 32-bit ARM source builds to proceed to CMake's existing system-
  BLAS discovery (`python/pyproject.toml`). The package version was bumped to
  `1.0.0.post4`, and a tag/manual-triggered ARM sdist workflow now exercises
  Bullseye/Python 3.9, Bookworm/Python 3.11, and Trixie/Python 3.13 under
  emulated `linux/arm/v7` (`.github/workflows/arm-sdist-build.yml`). This is
  an attempted remediation pending a published `post4` piwheels build; the
  current piwheels project page still contains no successfully built files.

### Changed (breaking)

- Fit-result dictionaries across the binary/continuous/count/ordinal/
  proportion bindings (e.g. `fast_logistic_regression`,
  `fast_poisson_regression`, `fast_ordinal_regression`,
  `fast_continuation_ratio_regression`, `fast_beta_regression`, ...) now
  return `num_iter` instead of `iterations`, plus a new `hit_iteration_cap`
  boolean indicating whether the optimizer stopped because it hit the
  iteration cap rather than converging.
- `fast_continuation_ratio_regression`'s docstring sign convention was
  corrected and the augmented binary outcome was reversed to match it. The
  fitted model is now `logit(P(Y_i>k | Y_i>=k, x_i))`, i.e. the conditional
  probability of *continuing past* category `k`, not `P(Y_i=k | ...)` as in
  `1.0.0.post3`. Consequently the returned `alpha`, `b`, and `params` signs
  are reversed relative to the old stopping-probability parameterization;
  a positive `beta` now pushes toward higher categories of `y`, matching the
  other ordinal models in this package.

## [1.0.0.post3] - 2026-08-16

Note this one is not packaging-only despite the `.postN` suffix — in
addition to the CI/packaging and documentation fixes below, it touches
`R/EDI/src/fast_weibull_regression.cpp` directly (`R/EDI/DESCRIPTION`'s
`Version` remains `1.0.0`, unbumped). The R side's broader `y`/`y_L`/`y_R`
interval-censoring survival rework is a still-evolving, multi-class effort:
only Weibull AFT has a migrated fast C++ kernel so far;
`fast_coxph_regression.cpp`, `fast_weibull_frailty.cpp`, and the
KK-combined Clayton-copula/dep-censoring kernels are all still
`(y, dead)`-only, unchanged, confirmed directly.

### Changed (breaking)

- `fast_weibull_regression(X, y, dead, ...)` is gone. In its place:
  `fast_weibull_regression_general(X, y, y_L, y_R, ...)`, which fits exact
  (`y` finite, `y_L`/`y_R` `NaN`), left-censored (`y_L = 0`),
  right-censored (`y_R = inf`), and interval-censored (`y_L`/`y_R` both
  finite) responses through one kernel — right-censored data (the only
  case the old kernel handled) is the `y_L = y, y_R = inf` special case of
  the same likelihood, verified byte-identical to the old kernel's output
  before this switch (see `metadata/audits/
  fast_weibull_regression_cpp_deprecation.md`: `0` difference in
  coefficients/vcov/neg-loglik at `n=200/1000/5000`, no measurable
  performance regression at `n>=1000`). This follows
  `interval_censored_survival_response.md`'s TODO-18 through TODO-21: the
  R side gave the general kernel a portable `EDI_CORE_ONLY`-safe core
  (TODO-19), migrated every remaining R call site off the old kernel —
  the KK-combined Clayton-copula/frailty/marginal classes,
  `InferenceSurvivalWeibullRegr`'s own exact/right-censored fast path,
  benchmarks, and tests (TODO-20) — and only then was the legacy kernel
  and its score/Hessian siblings actually deleted, together with this new
  Python binding (TODO-21).
- Verified end-to-end, not just at the signature level: R's full relevant
  test suite (`test-weibull-*.R`, `test-brt-smoothed-weibull-kernel.R`,
  `test-rcpp-fitting-equivalence.R`, `test-rcpp-fitting-real-data.R`) — 8
  of 9 files pass outright; the 9th
  (`test-brt-weibull-kernel-matches-reference.R`) has the same 4 pre-
  existing failures TODO-3 already documented as unrelated to this
  migration (`compute_fast_rand_bootstrap_distr` vs. its own generic
  fallback on an unrelated KK-matched-design path). All 181 Python tests
  pass, including a new `test_fast_weibull_regression_general.py`
  (R-fixture parity + omitted-argument coverage). `README.md`'s and
  `README_PYPI.md`'s Survival examples both call the new function with
  real `y_L`/`y_R` arrays and were re-run against the freshly built
  package, not just read.
- `compute_weibull_rand_bootstrap_parallel_cpp` deliberately still takes
  `(y0, dead)`, not `y_L`/`y_R` — its bootstrap replicates are
  right-censored/exact by construction (the open decision point TODO-20
  flagged), so it does its own local exact/right-censored-bounds
  conversion inline rather than needing general interval-censoring
  support. Not bound in Python (out of scope, R-internal bootstrap
  helper).
- Minor, unrelated staleness noticed while verifying: `src/edi_kernels/
  _core.pyi`'s docstrings (not signatures — those match exactly) lag
  behind the current `bindings_*.cpp` docstring text for several
  functions, `fast_weibull_regression_general`/`fast_weibull_frailty`
  included, confirmed via a fresh `pybind11-stubgen` regeneration. Cosmetic
  only (signatures/types are correct), but a stub regeneration is owed
  before the next release regardless of this migration.

### Internal (no behavior change, build performance only)

- `R/EDI/src`'s unity-build collision audit and fix pass are complete (see
  `metadata/finished_features/v1_0_0/unity_build_collision_audit.md`
  and `release_v1_0_0.md`'s TODO-6) — a handful of duplicated file-scope
  helpers (`bounded_rand`, `DigammaFunctor`, `all_finite_mat`/`_vec`, etc.)
  across ~22 files were hoisted into shared headers or renamed apart, and
  one pre-existing ODR violation (`DigammaFunctor` defined at file scope
  in two files) was fixed regardless of unity. The full 105-file mega
  translation unit now compiles with zero errors. **None of this changes
  any kernel's numerical behavior or Python-visible API** — it only
  removes obstacles to merging `.cpp` files into fewer translation units
  for faster compiles.
- **Not yet wired up on either side** — this audit only proves unity
  builds are *possible*; nothing actually builds unified yet. Remaining,
  not done: (R side) the `configure`-emitted `Makevars` `OBJECTS` switch
  and `EDI_UNITY=0` dev escape hatch; (Python side) flipping CMake's
  native `UNITY_BUILD ON`/`UNITY_BUILD_BATCH_SIZE` in
  `python/CMakeLists.txt` — explicitly sequenced in
  `unity_build_collision_audit.md` as its own commit *after* wheel CI has
  cycled green on the post-audit per-file build, so unity-specific
  breakage stays distinguishable from audit-introduced breakage. Noted
  here in anticipation of that wiring landing: expect a wheel-build CI
  time reduction (source estimates ~6-7x on the R side, `~67 CPU-min` ->
  `~8-12 CPU-min`) with no change to `edi_kernels`' public API, install
  behavior, or numerical output — a CI-minutes win, not a user-facing one.

### Changed

- `.github/workflows/build-wheels.yml`: bumped `pypa/cibuildwheel` from
  `v2.23.4` to `v4.2.0` -- the older tag's composite action pinned
  `actions/setup-python@v5`, which GitHub now runs forcibly under Node 24
  with a deprecation warning on every wheel-build job; `v4.2.0`'s action
  uses `actions/setup-python@v7`, which targets Node 24 natively.
  Confirmed the new version parses `python/pyproject.toml`'s
  `[tool.cibuildwheel]` config identically (same cp39-cp313 x
  linux/macos/windows build matrix, via `cibuildwheel
  --print-build-identifiers`) before adopting it.
- `python/pyproject.toml`'s macOS `before-all` now runs
  `brew untap aws/tap` before `brew install libomp` -- `macos-latest`
  runners ship with this tap pre-installed and untrusted, which made
  Homebrew's tap-trust check print a warning on every `brew install`
  regardless of what was being installed. Untapping it (rather than
  setting `HOMEBREW_NO_REQUIRE_TAP_TRUST=1`, which Homebrew's own message
  says is unsupported and slated for removal) is harmless since nothing
  here uses `aws/tap`.

### Documentation

- Since the initial `1.0.0` release, package documentation has been vastly
  expanded and clarified, not just incrementally patched (`git diff
  py-v1.0.0 HEAD` across the doc-bearing files: +4,256/-84 lines net).
  Concretely: every one of the 8 `python/cpp/bindings_*.cpp` files gained
  full NumPy-style docstrings (`Parameters` sections) for every bound
  function, sourced from the R package's own Roxygen docs where a direct
  match exists and from the C++ implementation directly where it doesn't;
  a brand-new 1,616-line `src/edi_kernels/_core.pyi` type stub (plus a
  `py.typed` PEP 561 marker) was generated from that newly-documented
  module so types and docstrings can't drift apart; a brand-new, from-
  scratch `README_PYPI.md` (627 lines) replaced relying on `README.md`'s
  GitHub-relative links, with a runnable usage example and a benchmarked
  comparison-table entry for every one of the 63 public functions,
  verified end-to-end against the real installed package rather than
  assumed; and `README.md` itself grew by roughly 500 lines over the same
  span. `help(edi_kernels.<function>)` now works standalone, without an
  external doc site, for the first time.
- `python_bindings_package_spec.md` moved from `metadata/
  new_feature_plans/` to `metadata/finished_features/` now that
  all 14 of its TODOs are implemented and `1.0.0.post2` has shipped to
  PyPI. Fixed the 4 stale links this broke -- `python/README_PYPI.md`,
  `python/README.md`, this file's own versioning-policy pointer above, and
  a code comment in `.github/workflows/build-wheels.yml` -- all of which
  still pointed at the old `new_feature_plans/` path.

## [1.0.0.post2] - 2026-08-12

Packaging-only release — none of this touches `R/EDI/src/*.cpp`.

### Fixed

- `edi_kernels/__init__.py` only re-exported 1 of the 14 `fast_math`
  utility scalar kernels (`fast_pchisq_upper`) at the public top-level
  namespace — the other 13 (`fast_digamma`, `fast_trigamma`, `fast_lgamma`,
  `fast_lbeta`, `fast_dnbinom_mu`, `fast_qnorm`, `fast_log_pnorm`,
  `fast_log_dnorm`, `fast_erfc`, `pnorm_fast`, `dnorm_fast`, `fast_atan`,
  `fast_log1pexp`) were compiled into `_core` same as always but never
  surfaced through `from edi_kernels import ...`. Found by actually running
  `python/README_PYPI.md`'s own new Utilities example against the real
  published `1.0.0.post1` package rather than assuming it worked.

### Added

- `python/README_PYPI.md`: a full runnable example for every one of the 14
  `fast_math` utility functions (previously only `fast_pchisq_upper` had
  one), plus a dedicated "Utility (math kernel) speed gains" table mirroring
  the model-fitting one. Two model-fitting kernels
  (`fast_clayton_weibull_aft_optim`, `fast_dep_cens_transform_optim`) were
  also found to be completely unlisted in either comparison table despite
  having working examples already — added to "Kernels with no Python
  canonical baseline" (15 -> 17 entries).
- `python/README_PYPI.md`'s Proportion example now also covers
  `gee_pairs_singletons(..., "binomial")` on a `(0, 1)`-valued response —
  this is the exact kernel R's `InferencePropKKGEE` calls (GEE has no
  separate "proportion" family; the binomial working-variance/logit link
  already applies to any response in `[0, 1]`), confirmed by tracing
  `InferencePropKKGEE` -> `gee_family_str()` -> `gee_pairs_singletons_cpp`
  in `R/EDI/R/inference_mixin_kk_gee_shared.R`. Previously only shown with
  a strictly-binary response in the Incidence section.
- All 63 public `edi_kernels` functions audited end-to-end: every one has
  a runnable Usage example, and all 7 Usage code blocks execute cleanly
  against the real installed package.

## [1.0.0.post1] - 2026-08-11

Packaging-only release — none of this touches `R/EDI/src/*.cpp`, per this
file's own `.postN` scheme. (A first `py-v1.0.0.post1` tag push on
2026-08-11 failed at the `sdist` CI job before `publish` ran, so nothing
broken shipped under that version; the BLAS-fallback fix below landed
after that, and this is the tag actually released.) A survival-API
revision is planned for a future release and is not part of this one.

### Fixed

- The published `1.0.0` sdist could not be built from source at all —
  `CMakeLists.txt`'s `EDI_SRC_DIR` pointed at `../R/EDI/src`, which only
  exists as a sibling of `python/` in a live git checkout, not inside an
  extracted sdist tarball. Any install without a matching prebuilt wheel
  (e.g. Python 3.14, musllinux, non-x86/arm64) failed outright. Fixed via
  `pyproject.toml`'s `[tool.scikit-build.sdist.force-include]`, which
  vendors `R/EDI/src` into `vendor/EDI_src` inside the sdist only (never
  onto disk in a live checkout); `CMakeLists.txt` now prefers that
  vendored copy when present and falls back to the live sibling
  otherwise, plus fails configure with a clear message instead of an
  opaque pybind11 error if neither exists. `.github/workflows/
  build-wheels.yml`'s `build_sdist` job now actually extracts and
  installs the sdist it builds, in isolation from the checkout, before
  upload — the exact check that would have caught this before it shipped.
- The `scipy-openblas32` BLAS fallback (for platforms/environments with no
  system BLAS) was wired in for Windows only. A genuinely from-source
  install (the sdist path above, or a bare `pip install .`) has no
  `cibuildwheel` `before-all` step to install a system BLAS first, and a
  stock Linux environment can't be assumed to have one either — confirmed
  directly: a from-source install failed on a stock `ubuntu-latest` GitHub
  Actions runner with "No BLAS found ... and scipy-openblas32 isn't
  installed". `scipy-openblas32` is now an unconditional build dependency
  in `pyproject.toml`; `CMakeLists.txt`'s existing `find_package(BLAS)`
  logic still prefers a real system BLAS whenever one is found, so this is
  a pure fallback, not a change in what gets linked on platforms that
  already worked.

### Added

- Real per-argument docstrings (a full NumPy-style `Parameters` section)
  for all 49 bound model-fitting functions — sourced from the R package's
  own Roxygen documentation where a raw kernel has a direct match (15 of
  49), and from the C++ implementation directly where it doesn't (34 of
  49, confirmed empirically file-by-file, not assumed). `help(edi_kernels.
  <function>)` now works without an external doc site.
- `src/edi_kernels/_core.pyi` type stub and a `py.typed` marker (PEP 561),
  generated from the now-documented compiled module via `pybind11-
  stubgen` so types and docstrings can't drift apart. Neither existed
  before this release, despite `_core.pyi` being listed in the original
  package layout.
- `python/README_PYPI.md`: a PyPI-specific project description, separate
  from `python/README.md` (which stays for GitHub's own subfolder
  rendering). `python/README.md`'s relative links (`../R/...`, the
  generated benchmark report, etc.) 404 on a PyPI listing, since PyPI's
  renderer has no concept of "relative to this repo" — every link in the
  new file is an absolute `github.com/kapelner/EDI/...` URL instead.
  Verified with `twine check` against a real sdist build.
- `R/EDI/DESCRIPTION`'s `URL:` field now also lists the PyPI project page.

### Changed

- Benchmark-report links (in both READMEs) switched from
  `htmlpreview.github.io` to `githack.com`'s CDN mirror of this repo.
  Neither `htmlpreview.github.io` (needs client-side JS a plain link visit
  won't reliably trigger) nor an earlier attempt using jsDelivr's CDN
  mirror (serves GitHub files as `Content-Type: text/plain` regardless of
  extension, confirmed via response headers) actually render the report
  as a page in a real browser — `githack.com` does, confirmed the same
  way.

## [1.0.0] - 2026-08-05

Initial release.

### Added

- pybind11 bindings for all 33 `R/EDI/src` model-fitting kernels (37 bound
  Python functions total, counting the `_with_var` secondary entry points
  for `fast_log_binomial_regression`/`fast_identity_binomial_regression`),
  covering the continuous, binary, count, proportion, ordinal, incidence/
  GEE, survival, and GLMM/CLMM/LMM response-type families.
- An `EDI_CORE_ONLY` build path: every bound kernel compiles directly out
  of `R/EDI/src/*.cpp` with zero R/Rcpp/Rmath dependency, against vanilla
  Eigen + LBFGSpp fetched from their own upstream repositories. No kernel
  logic is duplicated or reimplemented in Python or in the `pybind11`
  binding layer.
- Every `Rcpp::Nullable<T>` argument exposed as a Python keyword argument
  with a working `std::optional`-based default — full optionality, not
  just the arguments a typical user needs.
- `python/tests/`: an R-fixture parity test for every bound kernel
  (`atol=1e-9, rtol=1e-9`) plus a dedicated omitted-argument test per
  kernel proving every optional parameter has a working default when left
  unset. 176 tests, all passing.
- `benchmarks/baselines.py`: a canonical-baseline registry (statsmodels,
  lifelines, scikit-survival, etc.) for the response-type families that
  have a clean Python equivalent, plus explicit Baseline Gap documentation
  for the families that don't (GLMM/CLMM/LMM, adjacent-category/
  continuation-ratio/stereotype ordinal, zero-one-inflated beta, Weibull
  frailty, KK-combined estimators) rather than silently omitting them.
- `metadata/benchmark_model_fits_python.html`: a generated
  benchmark report in the same column shape as the R package's own
  `benchmark_model_fits_R.html`.
- Packaging: `python/README.md`, `python/LICENSE` (GPL-3.0-only, matching
  `R/EDI/DESCRIPTION`'s `License: GPL-3`), portable-wheel support via
  `[tool.cibuildwheel]` (manylinux_2_28, macOS x86_64+arm64, Windows with a
  `scipy-openblas32` BLAS fallback), and a CI pipeline
  (`.github/workflows/build-wheels.yml`) that builds every platform's wheel
  plus an sdist and publishes to PyPI via Trusted Publishing (OIDC) on a
  `py-v*` tag push.

### Known issues

- `fast_zero_one_inflated_beta`'s R-facing return list has no
  `converged`/`iterations`/`gradient_norm` fields, even though the
  underlying `LikelihoodFitResult` the Python binding surfaces does carry
  them — an R-side gap, not a Python binding bug.
- `estimate_only=True` omits the `vcov`/`params` keys entirely on some
  kernels (`fast_gaussian_lmm`, `fast_coxph_regression`,
  `fast_weibull_regression`) rather than setting them to `None` the way
  `fast_poisson_glmm` does — inconsistent across kernels, documented
  per-file in the affected parity tests.
- The published sdist cannot be built from source at all (`EDI_SRC_DIR`'s `../R/EDI/src` resolves outside the tarball) — affects any install without a matching prebuilt wheel (e.g. Python 3.14, musllinux, non-x86/arm64); see `metadata/finished_features/v1_0_0/python_bindings_package_spec.md` TODO-12.
