## Covered
- EDI 1.0.7 API: `procedures = list(name = edi_wald(), edi_wald(se = edi_jackknife()), "lik_ratio", "score", edi_randomization(r =), edi_bootstrap(type =, B =))`; request names become the `request` column; `quantities`, `basic_bootstrap`, `r`, `B`, `estimand = c(...)`.
- `DesignSeqOneByOneKK14` count design (n = 120): 15 classes incl. KKCondPoissonOneLik, KKGLMM, KKHurdlePoissonOneLik, PoissonKKGEE. 6 requests x 15 classes with CIs: 2.2 min at 2 cores. Default set on 5 classes, p-values only, r = B = 199: 18 s.
- Suite vs one-by-one, including randomization rows: exact. Reproduce a rand row by passing the `seed = <int>` from the long table's `procedure` string to `edi_randomization(seed = )`.
- Reference checks: MASS::glm.nb (estimate, LR), clubSandwich CR2 + Satterthwaite on `des$get_matching_cluster_ids()` (matches the suite's CR2b / Bell-McCaffrey Wald for Poisson on a KK design), glm g-computation for `marginal_mean_diff`.
- Marginal estimands: only InferenceCountPoisson (of Poisson/NegBin/RobustPoisson) offers them; `marginal_ratio` is reported on the log scale (equals the coefficient for a log link).

## Not reached
- Nonparametric bootstrap on a fixed design under 1.0.7 (refused on sequential designs, F1). Bayesian bootstrap runs on KK14: re-check old F5/F6 there.
- `formulas`, `estimate_type = c("raw","jackknife_bc")`, `combined_evidence_weights` keyed by task id `"Class[formula]{request}"`, `html`/`pdf`/JSON under 1.0.7, null effect, a missing covariate, `edi_randomization(enumeration = "exact")` on a small complete-randomization design.
- `on_search_failure = "na"/"error"` for randomization CIs; one-sided `alternative` through the suite (if possible).
- n_eff for NegBin/Poisson on a KK design says `n = 120`, although their Wald uses matched pairs as clusters (64). Is that intended?

## Workarounds
- `screen = FALSE, html = FALSE` errors ("at least one of `screen`/`html` must be TRUE"). Use `screen = TRUE` and redirect output.
- Hurdle-class randomization rows: the p-value uses the score statistic but the CI uses the refit "estimate" statistic (documented under `statistic`). To check the CI against the test, call `compute_pval(delta =, procedure = edi_randomization(statistic = "estimate", seed =))`.
- The design's matched-pair ids for external sandwich checks: `des$get_matching_cluster_ids()`.

## Confusing docs
- Randomization CIs on counts: the rounded log shift makes p(delta) step-shaped and non-monotone (KKHurdlePoisson: p = 0.044 at delta 0.224, 0.092 at 0.3). Several classes' lower bounds sit at about -0.223 = -log(1.25), a rounding step for y = 2. Documented as "approximate", but nothing in the suite flags it.
- `lik_ratio_bartlett_approx` uses B = 99 Monte Carlo draws by default, and the suite's `B` does not change it. On KKCondPoissonOneLik the "corrected" p moved from the LR's 0.301 to 0.109 (suite) and 0.19 to 0.22 (seeds 1, 2, 11). Its validity reference says the factor's noise "is not a function of n" and names an internal file (`inference_ext_bartlett_approx.R`).
- `get_procedure_validity()` references cite internal R file names. `measured_note` is NULL (the help says a note is returned).
- `?Inference` `compute_estimate()` usage shows only `estimate_only`, yet `estimand = ` works.
- `?print.EDIInferenceSuiteResults` still points to the unexported `run_all_inference_format_pretty_table()`.
