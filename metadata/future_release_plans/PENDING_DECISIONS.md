# Pending owner decisions

Every open owner decision in the release TODOs lives here in full: the question, the context, the options with
their consequences, the evidence and any recommendation. Each has a stable id, `DECISION-v<version>-TODO-<n>`
(`DECISION-v1.0.6-TODO-294`), named after the TODO that raised it; a TODO with two independent decisions uses
`...-TODO-<n>a` / `...-TODO-<n>b`. The TODO entry keeps only a pointer line:

`  - Owner decision pending: [DECISION-v1.0.6-TODO-294](PENDING_DECISIONS.md#DECISION-v1.0.6-TODO-294) (<one-line question>).`

To resolve one: the owner decides; the section moves to [COMPLETED_DECISIONS.md](COMPLETED_DECISIONS.md) with the
ruling, the reasons and the date added; the TODO's pointer line becomes `  - Decided <date> (<who>): <option>; see
[DECISION-...](COMPLETED_DECISIONS.md#DECISION-...).`; the section and its table row are deleted here. Order: releases
newest first, and within a release, TODO numbers highest first (table and sections alike). Rule: see "Owner decisions: `PENDING_DECISIONS.md`,
`COMPLETED_DECISIONS.md` and `DISMISSED_DECISIONS.md`" in the repo's `CLAUDE.md`.

Last updated 2026-12-23.

## Summary

| Decision | TODO | Question |
|---|---|---|
| [DECISION-v4.0.0-TODO-5c](#DECISION-v4.0.0-TODO-5c) | [v4.0.0-TODO-5](release_v4_0_0.md) | NPU / AI-engine runtime adapter: pursue? |
| [DECISION-v4.0.0-TODO-5b](#DECISION-v4.0.0-TODO-5b) | [v4.0.0-TODO-5](release_v4_0_0.md) | Quantum optimization hook: implement at all? |
| [DECISION-v4.0.0-TODO-5a](#DECISION-v4.0.0-TODO-5a) | [v4.0.0-TODO-5](release_v4_0_0.md) | GPU backends: implement at all? |
| [DECISION-v1.4.0-TODO-14c](#DECISION-v1.4.0-TODO-14c) | [v1.4.0-TODO-14](release_v1_4_0.md) | Extend exact (analytic) Bartlett beyond `InferenceContinKKOLSOneLik`? |
| [DECISION-v1.4.0-TODO-14b](#DECISION-v1.4.0-TODO-14b) | [v1.4.0-TODO-14](release_v1_4_0.md) | Implement the Cox-Snell / Cordeiro-McCullagh bias corrections at all? |
| [DECISION-v1.4.0-TODO-14a](#DECISION-v1.4.0-TODO-14a) | [v1.4.0-TODO-14](release_v1_4_0.md) | Implement Firth at all? |
| [DECISION-v1.3.0-TODO-5j](#DECISION-v1.3.0-TODO-5j) | [v1.3.0-TODO-5](release_v1_3_0.md) | `ModelDiagnostics`: confirm no C++ change in v1.3.0 (computability checks use the R-side redraw cache; no per-redraw failure reasons)? |
| [DECISION-v1.3.0-TODO-5e](#DECISION-v1.3.0-TODO-5e) | [v1.3.0-TODO-5](release_v1_3_0.md) | `ModelDiagnostics`: confirm the effect statistics and default `min_effect` values of the p-value checks (plan §2B) |
| [DECISION-v1.2.0-TODO-286](#DECISION-v1.2.0-TODO-286) | [v1.2.0-TODO-286](release_v1_2_0.md) | K-way hold-out in `DesignFixedOptimalBlocks`: exact native Ward (identical blocks), or drop the Ward step for the centroid heuristic (blocks change when n mod B != 0)? |
| [DECISION-v1.1.0-TODO-335b](#DECISION-v1.1.0-TODO-335b) | [v1.1.0-TODO-335](release_v1_1_0.md) | Fit outcomes of severity `warning` (boundary optimum, limit model, rounding plateau, nuisance separation, fallback model): raise an R `warning()` or record them in the fit diagnostics only? |
| [DECISION-v1.1.0-TODO-335](#DECISION-v1.1.0-TODO-335) | [v1.1.0-TODO-335](release_v1_1_0.md) | Final numerical fit-failure taxonomy: the TODO's proposed codes plus the inventory's additions, a smaller set, or the full set plus a block attribute and a separate procedure-code table? |
| [DECISION-v1.1.0-TODO-334](#DECISION-v1.1.0-TODO-334) | [v1.1.0-TODO-334](release_v1_1_0.md) | `InferenceCountPoissonKKGEE` Wald: keep the refitted jackknife-Wald (plus a results-identical speed fix), replace it with a C++ one-step CR3-type sandwich, or go back to CR0; and does the calibration harness need a budget change? |
| [DECISION-v1.1.0-TODO-327b](#DECISION-v1.1.0-TODO-327b) | [v1.1.0-TODO-327](release_v1_1_0.md) | Calibration fit warnings: flag a cell when a model-changing kind occurs in more than 5% of its rows (built), or another share? |
| [DECISION-v1.1.0-TODO-327a](#DECISION-v1.1.0-TODO-327a) | [v1.1.0-TODO-327](release_v1_1_0.md) | Calibration fit warnings: which kinds count as model-changing (dropped covariates, boundary, non-convergence, as built)? |
| [DECISION-v1.1.0-TODO-325h](#DECISION-v1.1.0-TODO-325h) | [v1.1.0-TODO-325](release_v1_1_0.md) | ZIP / hurdle-Poisson separated-zero-part fits that the driver already accepts (decrement <= 1e-6 or the 1e-4 plateau) keep the plain inverse (zero-part SEs NaN or ~1e4): route them through the new ridge-limit face fit too, or leave them? |
| [DECISION-v1.1.0-TODO-325g](#DECISION-v1.1.0-TODO-325g) | [v1.1.0-TODO-325](release_v1_1_0.md) | Truncated NB count part (HurdleNegBin) at the Poisson limit: L-BFGS leaves log(theta) near 20, where the NB likelihood is too noisy for the coefficient decrement to reach 1e-6, so the fit (and the class estimate) is NA: certify with log(theta) held at a fixed value, certify at the exact Poisson limit, or accept NA? |
| [DECISION-v1.1.0-TODO-323e](#DECISION-v1.1.0-TODO-323e) | [v1.1.0-TODO-323](release_v1_1_0.md) | Calibration follow-ups: block the monthly campaign while one runs and keep their gate report-only (built), or otherwise? |
| [DECISION-v1.1.0-TODO-323d](#DECISION-v1.1.0-TODO-323d) | [v1.1.0-TODO-323](release_v1_1_0.md) | Calibration follow-up: replicate rule, core-hour budget and cell priority (significance-first, 2,000 core-hours, as built)? |
| [DECISION-v1.1.0-TODO-323c](#DECISION-v1.1.0-TODO-323c) | [v1.1.0-TODO-323](release_v1_1_0.md) | Gate bias at the power effects too, or keep it reported only (built)? |
| [DECISION-v1.1.0-TODO-323b](#DECISION-v1.1.0-TODO-323b) | [v1.1.0-TODO-323](release_v1_1_0.md) | Bias gate tolerance: derived from the size level (built), a fixed 0.1 SD, or the rate check alone? |
| [DECISION-v1.1.0-TODO-323a](#DECISION-v1.1.0-TODO-323a) | [v1.1.0-TODO-323](release_v1_1_0.md) | Gate the MSE and SE-ratio convergence verdicts, or keep them reported only (built)? |
| [DECISION-v1.1.0-TODO-319](#DECISION-v1.1.0-TODO-319) | [v1.1.0-TODO-319](release_v1_1_0.md) | `optimization_alg` on the classes that ignore it: wire it up, reject it, warn, or document? |
| [DECISION-v1.1.0-TODO-318c](#DECISION-v1.1.0-TODO-318c) | [v1.1.0-TODO-318](release_v1_1_0.md) | KK hurdle-Poisson: what should `use_rcpp = FALSE` do? |
| [DECISION-v1.1.0-TODO-318b](#DECISION-v1.1.0-TODO-318b) | [v1.1.0-TODO-318](release_v1_1_0.md) | KK hurdle-Poisson: add a guard for separated / flat matched likelihoods that the count guards miss? |
| [DECISION-v1.1.0-TODO-318a](#DECISION-v1.1.0-TODO-318a) | [v1.1.0-TODO-318](release_v1_1_0.md) | KK hurdle-Poisson native kernel: keep the shared log-sigma barrier at the sigma -> 0 boundary, or fit the sigma = 0 limit exactly? |
| [DECISION-v1.1.0-TODO-317](#DECISION-v1.1.0-TODO-317) | [v1.1.0-TODO-317](release_v1_1_0.md) | MM robust regression: should every resampling draw run the full S-estimator search? |
| [DECISION-v1.1.0-TODO-294au](#DECISION-v1.1.0-TODO-294au) | [v1.1.0-TODO-294](release_v1_1_0.md) | ZINB robust score / LR at a null fit on the zero-inflation-off or Poisson boundary: hold the pinned parameters (zero their score columns, as built, mirroring the model-based information), or give no robust p-value there (NA, model-based fallback)? |
| [DECISION-v1.1.0-TODO-294at](#DECISION-v1.1.0-TODO-294at) | [v1.1.0-TODO-294](release_v1_1_0.md) | `InferenceOrdinalCauchitRegr` and `InferenceContinRobustRegr` fail the tier-3 HC1 weak-null size gate (studentized plan TODO-7d): keep `"estimate"` as their randomization default (the plan's rule), add a minimum-n rule, or try another SE first? |
| [DECISION-v1.1.0-TODO-294as](#DECISION-v1.1.0-TODO-294as) | [v1.1.0-TODO-294](release_v1_1_0.md) | `InferenceSuite` `se` row of a Wald request the class does not offer (its p-value / CI rows refused): keep the class's default SE (built), or refuse the `se` row too? |
| [DECISION-v1.1.0-TODO-294aq](#DECISION-v1.1.0-TODO-294aq) | [v1.1.0-TODO-294](release_v1_1_0.md) | Random-effects cluster sandwich: in CR1's (n - 1) / (n - k), is n the data rows the likelihood is fitted on (built) or the number of clusters G (what `sandwich::vcovCL(type = "HC1")` gives on merDeriv's cluster-level scores)? |
| [DECISION-v1.1.0-TODO-294ap](#DECISION-v1.1.0-TODO-294ap) | [v1.1.0-TODO-294](release_v1_1_0.md) | Cox / stratified Cox: the robust (Lin-Wei) score / LR passed the calibration gate but was not better than the model-based tests and slightly larger at n = 200 with covariates: make it the `variance = "auto"` default (built), or keep `"model"` for the Cox classes? |
| [DECISION-v1.1.0-TODO-294an](#DECISION-v1.1.0-TODO-294an) | [v1.1.0-TODO-294](release_v1_1_0.md) | Tier-3 classes whose own SE is already a sandwich (hurdle Poisson / ZIP count-block HC0, robust regression's M-estimator SE): default HC1 (built, the tier rule) or keep their own SE? |
| [DECISION-v1.1.0-TODO-294am](#DECISION-v1.1.0-TODO-294am) | [v1.1.0-TODO-294](release_v1_1_0.md) | Random-effect cluster sandwich: when is the variance-component row dropped (held at its estimate)? At \|log sigma\| >= 5 (Clayton: log theta <= -5 or at its clamp 6) plus a not-positive-definite fallback (built), only on a not-positive-definite information, or on each kernel's own boundary flag? |
| [DECISION-v1.1.0-TODO-294ak](#DECISION-v1.1.0-TODO-294ak) | [v1.1.0-TODO-294](release_v1_1_0.md) | KK conditional-Poisson and KK hurdle-Poisson: the tier-4 default flip makes `edi_wald()` CR1 + t(G - 1) there, dropping their max(model SE, one-step pair-jackknife CR3) floor (DECISION-v1.2.0-TODO-269b): keep the flip (built, TODO-10's rule), or keep their own SE as the default? |
| [DECISION-v1.1.0-TODO-294aj](#DECISION-v1.1.0-TODO-294aj) | [v1.1.0-TODO-294](release_v1_1_0.md) | `InferenceContinKKRobustRegrOneLik`'s bootstrap-weighted refit computes its per-replicate SE as an OLS HC2 on the weighted rows while its own SE is the M-estimator variance: leave it (built; the resampling `se` is plan TODO-7's), or switch the replicate SE to the M-estimator variance? |
| [DECISION-v1.1.0-TODO-294ai](#DECISION-v1.1.0-TODO-294ai) | [v1.1.0-TODO-294](release_v1_1_0.md) | Tier-4 cluster classes: offer only the CR types (built), or also `se = "classical"` (the model-based SE from the fit's bread) where the bread is an inverse information? |
| [DECISION-v1.1.0-TODO-294ah](#DECISION-v1.1.0-TODO-294ah) | [v1.1.0-TODO-294](release_v1_1_0.md) | Tier-4 fits on differenced / per-unit rows (conditional logit, conditional adjacent-category logit, conditional Poisson, KK hurdle, KK robust regression): G = the units that enter the likelihood (built), or every KK unit including pairs with no information (the class's own jackknife / CR3 convention)? |
| [DECISION-v1.1.0-TODO-294af](#DECISION-v1.1.0-TODO-294af) | [v1.1.0-TODO-294](release_v1_1_0.md) | ZINB HC0 / HC1 when the zero part is on a separation ridge or the information is singular: no sandwich (fall back to the model-based SE with a recorded reason, as built), or a ridge-limit / pseudo-inverse sandwich? |
| [DECISION-v1.1.0-TODO-294ae](#DECISION-v1.1.0-TODO-294ae) | [v1.1.0-TODO-294](release_v1_1_0.md) | Studentized bootstrap-randomization with a named sandwich `se` whose observed SE is NA: return NA (built) or fall back to the percentile test as the class's own SE does? |
| [DECISION-v1.1.0-TODO-290j](#DECISION-v1.1.0-TODO-290j) | [v1.1.0-TODO-290](release_v1_1_0.md) | `InferenceAdvisor`: selection settings inside `advisor_rule()` or top-level? |
| [DECISION-v1.1.0-TODO-290i](#DECISION-v1.1.0-TODO-290i) | [v1.1.0-TODO-290](release_v1_1_0.md) | `InferenceAdvisor`: how many replicates for the power and coverage runs? |
| [DECISION-v1.1.0-TODO-290h](#DECISION-v1.1.0-TODO-290h) | [v1.1.0-TODO-290](release_v1_1_0.md) | `InferenceAdvisor`: in what form does the user give the target effect(s)? |
| [DECISION-v1.1.0-TODO-288d](#DECISION-v1.1.0-TODO-288d) | [v1.1.0-TODO-288](release_v1_1_0.md) | Stress campaign after the fallback removal (~300,000 core-hours at 10,000 reps): tier now (sequential 1,000 then 10,000), or first finish v1.1.0-TODO-304 (Weibull frailty, ordinal KK rand)? |
| [DECISION-v1.1.0-TODO-287](#DECISION-v1.1.0-TODO-287) | [v1.1.0-TODO-287](release_v1_1_0.md) | Auto-merge routes: count all of `R/EDI/` and `python/` as package code, and send every `python/` change to the owner? |
| [DECISION-v1.1.0-TODO-286](#DECISION-v1.1.0-TODO-286) | [v1.1.0-TODO-286](release_v1_1_0.md) | CODEOWNERS: also protect the owner's rulings and the audits' rules and allowlists; merge identity = Actions approves, a no-admin bot token merges? |
| [DECISION-v1.1.0-TODO-284](#DECISION-v1.1.0-TODO-284) | [v1.1.0-TODO-284](release_v1_1_0.md) | Exact-match gate: confirm what counts as an output (warnings included), the resampling sizes, and that a timeout or a moved main never auto-merges |
| [DECISION-v1.1.0-TODO-282](#DECISION-v1.1.0-TODO-282) | [v1.1.0-TODO-282](release_v1_1_0.md) | Pre-triage drafts: Sonnet via the Messages API, 150 items a run, one pinned issue, off until `EDI_PRETRIAGE=on`; days to ruling as the proxy for owner time? |
| [DECISION-v1.1.0-TODO-279](#DECISION-v1.1.0-TODO-279) | [v1.1.0-TODO-279](release_v1_1_0.md) | Prompt review: acceptance rule (never trade a dismissed finding for an accepted one), hold-out one batch in three, prompt only, frozen inputs on the public notes branch, off until `EDI_PROMPT_REVIEW=on`? |
| [DECISION-v1.1.0-TODO-278](#DECISION-v1.1.0-TODO-278) | [v1.1.0-TODO-278](release_v1_1_0.md) | Audit scores: what counts as accepted (a finding that just stops being found does not), which runs are scored, and Claude Code's list-price cost as the dollar figure? |
| [DECISION-v1.1.0-TODO-272b](#DECISION-v1.1.0-TODO-272b) | [v1.1.0-TODO-272](release_v1_1_0.md) | Class-architecture audit: keep the provisional thresholds, or retune before the first scheduled run? |
| [DECISION-v1.1.0-TODO-271d](#DECISION-v1.1.0-TODO-271d) | [v1.1.0-TODO-271](release_v1_1_0.md) | Real-data null exactness check: does a conservative randomization test (size below the binomial band) pass? |
| [DECISION-v1.1.0-TODO-271c](#DECISION-v1.1.0-TODO-271c) | [v1.1.0-TODO-271](release_v1_1_0.md) | Real-data null wave: 500 screening replicates per (outcome, class), gated like the simulated cells? |
| [DECISION-v1.1.0-TODO-271b](#DECISION-v1.1.0-TODO-271b) | [v1.1.0-TODO-271](release_v1_1_0.md) | Real-data null wave: leave out outcomes with fewer than 30 complete cases? |
| [DECISION-v1.1.0-TODO-271a](#DECISION-v1.1.0-TODO-271a) | [v1.1.0-TODO-271](release_v1_1_0.md) | Real-data null wave: which trials and outcomes (step 1's six, `hnp::cbb` replacing `polyps`)? |
| [DECISION-v1.1.0-TODO-264](#DECISION-v1.1.0-TODO-264) | [v1.1.0-TODO-264](release_v1_1_0.md) | `InferenceOrdinalKKCLMM` n = 1000 null bias re-measured at -0.05..-0.01 SD on complete replicates: tick on this targeted evidence, or wait for the next campaign? |
| [DECISION-v1.1.0-TODO-263](#DECISION-v1.1.0-TODO-263) | [v1.1.0-TODO-263](release_v1_1_0.md) | `InferenceSurvivalRestrictedMeanDiff`: the default horizon (smaller arm's largest time) is null-biased under unequal allocation; document only, or change the default horizon rule? |
| [DECISION-v1.1.0-TODO-262](#DECISION-v1.1.0-TODO-262) | [v1.1.0-TODO-262](release_v1_1_0.md) | `InferenceSurvivalKKStratCoxPHOneLik` gradient test 0.12 at n = 50 `~.` (confirmed, not a bug): accept as small-sample with an accepted row, or document / restrict the test? |
| [DECISION-v1.1.0-TODO-218](#DECISION-v1.1.0-TODO-218) | [v1.1.0-TODO-218](release_v1_1_0.md) | Should the stratified delete-1 jackknife replace leave-one-stratum-out for every `"block"` unit? |
| [DECISION-v1.1.0-TODO-200b](#DECISION-v1.1.0-TODO-200b) | [v1.1.0-TODO-200](release_v1_1_0.md) | Keep the Newton polish after the native L-BFGS logistic fit, and where should it live? |
| [DECISION-v1.1.0-TODO-200a](#DECISION-v1.1.0-TODO-200a) | [v1.1.0-TODO-200](release_v1_1_0.md) | Which reservoir rule is right for the two KK conditional-logit OneLik classes? |
| [DECISION-v1.1.0-TODO-3d](#DECISION-v1.1.0-TODO-3d) | [v1.1.0-TODO-3](release_v1_1_0.md) | Remaining direct `stats::optim()` calls: classify their stops, and should an iteration-cap or degenerate-simplex stop make the fit nonestimable? |
| [DECISION-v1.1.0-TODO-1](#DECISION-v1.1.0-TODO-1) | [v1.1.0-TODO-1](release_v1_1_0.md) | The v1.1.0 Phase 0 decision batch (ten cascading plan decisions) |
| [DECISION-v1.0.7-TODO-281c](#DECISION-v1.0.7-TODO-281c) | [v1.0.7-TODO-281](release_v1_0_7.md#todo-281) | Hurdle NegBin with the accurate kernels: every likelihood test at the Poisson limit becomes NA because refits refuse log(theta) above 20: raise the limit, cap the starts in R, or hold theta fixed? |
| [DECISION-v1.0.7-TODO-281b](#DECISION-v1.0.7-TODO-281b) | [v1.0.7-TODO-281](release_v1_0_7.md) | Remove the unused kernel `neg_loglik_nb_cpp()` (`log_lik_nb.cpp`), or keep and fix it? |
| [DECISION-v1.0.7-TODO-273b](#DECISION-v1.0.7-TODO-273b) | [v1.0.7-TODO-273](release_v1_0_7.md#todo-273) | Shared `weighted_crossprod()` body flips NaN sign bits (and `NA` against NaN) in native builds with NaN weights on block inputs: accept it, or go back to an inline body? |
| [DECISION-v1.0.7-TODO-219](#DECISION-v1.0.7-TODO-219) | [v1.0.7-TODO-219](release_v1_0_7.md#todo-219) | Calibration study: should low-yield cells (results finite in under half the replicates) fail the gate, and at what floor? |
| [DECISION-v1.0.7-TODO-262a](#DECISION-v1.0.7-TODO-262a) | [v1.0.7-TODO-262](release_v1_0_7.md#todo-262), [v1.0.7-TODO-266](release_v1_0_7.md#todo-266), [v1.0.7-TODO-269](release_v1_0_7.md#todo-269), [v1.0.7-TODO-274](release_v1_0_7.md#todo-274), [v1.0.7-TODO-275](release_v1_0_7.md#todo-275) | Close five compiled-code TODOs whose audit ids cannot clear, and dismiss those ids? |
| [DECISION-v1.0.7-TODO-253](#DECISION-v1.0.7-TODO-253) | [v1.0.7-TODO-253](release_v1_0_7.md#todo-253) | Add native tolerance for inference QR first, or change the rank policy of the two design kernels in the same change? |
| [DECISION-v1.0.7-TODO-244](#DECISION-v1.0.7-TODO-244) | [v1.0.7-TODO-244](release_v1_0_7.md#todo-244) | Add a model-plus-jackknife floor to ordinal Wald, including missing-SE cases? |
| [DECISION-v1.0.7-TODO-184](#DECISION-v1.0.7-TODO-184) | [v1.0.7-TODO-184](release_v1_0_7.md) | Bootstrap p-values and `InferenceContinLin` with too many parameters per unit: refuse (NA with a warning) or only warn? |
| [DECISION-v1.0.7-TODO-164](#DECISION-v1.0.7-TODO-164) | [v1.0.7-TODO-164](release_v1_0_7.md#todo-164) | Source tarball at 4.88 MB (CRAN limit 5 MB) and macOS tests at 38 min: what leaves the shipped tests? |
| [DECISION-v1.0.7-TODO-148c](#DECISION-v1.0.7-TODO-148c) | [v1.0.7-TODO-148](release_v1_0_7.md#todo-148) | Confirm the two test expectations changed with the ordinal L-BFGS tolerance (polr reference now `y ~ w + x`; pass-through test at the ordinal tolerance)? |
| [DECISION-v1.0.7-TODO-102](#DECISION-v1.0.7-TODO-102) | [v1.0.7-TODO-102](release_v1_0_7.md#todo-102) | HC2-HC5 with a unit at leverage 1: NA for the whole Wald result (today), a zero contribution from that unit, or HC1? |
| [DECISION-v1.0.7-TODO-55](#DECISION-v1.0.7-TODO-55) | [v1.0.7-TODO-55](release_v1_0_7.md#todo-55) | `betareg` calls: drop `start` (as built) or pass a complete start; and may the fallbacks' `b` drop `(phi)` (as built)? |
| [DECISION-v1.0.7-TODO-41](#DECISION-v1.0.7-TODO-41) | [v1.0.7-TODO-41](release_v1_0_7.md#todo-41) | Option matrix: three strong-effect cells fail for fixture reasons (separation, 10 clusters): change the fixture, skip on separated fits, or accept? |
| [DECISION-v1.0.7-TODO-40b](#DECISION-v1.0.7-TODO-40b) | [v1.0.7-TODO-40](release_v1_0_7.md#todo-40) | Which Python result keys should be standardized, and how should distinct matrices be named? |
| [DECISION-v1.0.7-TODO-40a](#DECISION-v1.0.7-TODO-40a) | [v1.0.7-TODO-40](release_v1_0_7.md#todo-40) | How should Python callers explicitly opt into zero-based indices during the migration release? |
| [DECISION-v1.0.6-TODO-409a](#DECISION-v1.0.6-TODO-409a) | [v1.0.6-TODO-227](release_v1_0_6.md#todo-227) | Calibration planner: keep halving a dead unit's shards below 4 replicates, or rely on the 180-minute timeout alone? |
| [DECISION-v1.0.6-TODO-409b](#DECISION-v1.0.6-TODO-409b) | [v1.0.6-TODO-227](release_v1_0_6.md#todo-227) | Calibration planner: after three dead 1-replicate shards, abandon the whole unit or only those replicates? |
| [DECISION-v1.0.6-TODO-403](#DECISION-v1.0.6-TODO-403) | [v1.0.7-TODO-100](release_v1_0_7.md#todo-100) | Objects saved under another EDI version keep their old method code: document only, warn on load, or rebind methods? |
| [DECISION-v1.0.6-TODO-402](#DECISION-v1.0.6-TODO-402) | [v1.0.7-TODO-99](release_v1_0_7.md#todo-99) | How should audit-written bug tests skipped without a TODO be surfaced? |
| [DECISION-v1.0.6-TODO-367](#DECISION-v1.0.6-TODO-367) | [v1.0.7-TODO-151](release_v1_0_7.md#todo-151) | `InferencePropQuantileRegr` on exact 0/1: Smithson-Verkuilen squeeze, or warn / error (results change)? |
| [DECISION-v1.0.6-TODO-342](#DECISION-v1.0.6-TODO-342) | [v1.0.7-TODO-134](release_v1_0_7.md#todo-134) | `InferenceSuite`: down-weight or exclude rows that raised a separation / boundary warning? |
| [DECISION-v1.0.6-TODO-340](#DECISION-v1.0.6-TODO-340) | [v1.0.7-TODO-132](release_v1_0_7.md#todo-132) | Retag the GLM / count-part coefficients `log_rate_ratio_conditional`? |
| [DECISION-v1.0.6-TODO-305](#DECISION-v1.0.6-TODO-305) | [v1.0.6-TODO-190](release_v1_0_6.md#todo-190) | Confirm that a one-level factor next to a two-level one (`list(dose = 1, arm = 2)`) now errors |
| [DECISION-v1.0.6-TODO-290](#DECISION-v1.0.6-TODO-290) | [v1.0.6-TODO-177](release_v1_0_6.md#todo-177) | Confirm KK `lambda` and `t_0_pct` allowed in the closed [0, 1] |
| [DECISION-v1.0.6-TODO-238a](#DECISION-v1.0.6-TODO-238a) | [v1.0.6-TODO-238](release_v1_0_6.md#todo-238) | KK ordinal no-pair rule: decide from the observed design for every refit, or per redraw? |
| [DECISION-v1.0.6-TODO-158](#DECISION-v1.0.6-TODO-158) | [v1.0.6-TODO-108](release_v1_0_6.md#todo-108) | Confirm the perfect-predictor detection's three judgment calls |
| [DECISION-v1.0.6-TODO-106](#DECISION-v1.0.6-TODO-106) | [v1.0.6-TODO-60](release_v1_0_6.md#todo-60) | Add `# checkmate-loose` opt-outs and put the explicit-defaults check in the pre-push hook? |
| [DECISION-v1.0.6-TODO-74](#DECISION-v1.0.6-TODO-74) | [v1.0.7-TODO-37](release_v1_0_7.md#todo-37) | Jackknife on `DesignFixedBlockedCluster`: implement a stratified delete-one-cluster jackknife, fix the advice, or both? |
| [DECISION-v1.0.6-TODO-43](#DECISION-v1.0.6-TODO-43) | [v1.0.7-TODO-34](release_v1_0_7.md#todo-34) | Delete the exported dead kernel `compute_coxph_rand_bootstrap_cpp`, or deprecate it first? |


## v4.0.0

<a id="DECISION-v4.0.0-TODO-5c"></a>
### DECISION-v4.0.0-TODO-5c: NPU / AI-engine runtime adapter: pursue?

- **TODO:** [v4.0.0-TODO-5](release_v4_0_0.md) (compute backends; moved from v2.0.0-TODO-6 on 2026-11-27, owner request); plan gate `npu_ai_engine_optimizations.md → (no go/no-go TODO; its TODO-1 is instrumentation)` ([plan](../new_feature_plans/v4_0_0/npu_ai_engine_optimizations.md)).
- **Context:** v2.0.0-TODO-6 lists it as an optional third backend after GPU and quantum. The plan starts by measuring real prediction shapes (TODO-1..4) before any adapter.
- **Options:** (a) defer together with GPU; (b) go; (c) no-go.
- **Recommendation (agent, 2026-11-27):** (a).
- **Raised:** release file scoping, 2026-08-27 (as part of DECISION-v2.0.0-TODO-1); split out 2026-11-27 as DECISION-v2.0.0-TODO-1k, then moved with the compute-backends track to v4.0.0 the same day (owner request).

<a id="DECISION-v4.0.0-TODO-5b"></a>
### DECISION-v4.0.0-TODO-5b: Quantum optimization hook: implement at all?

- **TODO:** [v4.0.0-TODO-5](release_v4_0_0.md) (compute backends; moved from v2.0.0-TODO-6 on 2026-11-27, owner request); plan gate `quantum_upgrade.md → TODO-1` ([plan](../new_feature_plans/v4_0_0/quantum_upgrade.md)).
- **Context:** v4.0.0-TODO-5 (formerly v2.0.0-TODO-6; quantum hook second). The plan recommends not pursuing it until its benchmark step (A1) has produced a benchmark.
- **Options:** (a) no-go; (b) go; (c) defer until a benchmark exists.
- **Recommendation (agent, 2026-11-27):** (a).
- **Raised:** release file scoping, 2026-08-27 (as part of DECISION-v2.0.0-TODO-1); split out 2026-11-27 as DECISION-v2.0.0-TODO-1j, then moved with the compute-backends track to v4.0.0 the same day (owner request).

<a id="DECISION-v4.0.0-TODO-5a"></a>
### DECISION-v4.0.0-TODO-5a: GPU backends: implement at all?

- **TODO:** [v4.0.0-TODO-5](release_v4_0_0.md) (compute backends; moved from v2.0.0-TODO-6 on 2026-11-27, owner request); plan gate `gpu_optimizations.md → TODO-1` ([plan](../new_feature_plans/v4_0_0/gpu_optimizations.md)).
- **Context:** v4.0.0-TODO-5 (formerly v2.0.0-TODO-6; GPU dispatch architecture first). The plan itself recommends trying algorithmic pruning or candidate-set restriction first and revisiting GPU only if real workloads have large n, many simulations and still need the full scan.
- **Options:** (a) no-go for now, revisit when a benchmarked workload needs it; (b) go; (c) defer.
- **Recommendation (agent, 2026-11-27):** (a).
- **Raised:** release file scoping, 2026-08-27 (as part of DECISION-v2.0.0-TODO-1); split out 2026-11-27 as DECISION-v2.0.0-TODO-1i, then moved with the compute-backends track to v4.0.0 the same day (owner request).

## v1.4.0

<a id="DECISION-v1.4.0-TODO-14c"></a>
### DECISION-v1.4.0-TODO-14c: Extend exact (analytic) Bartlett beyond `InferenceContinKKOLSOneLik`?

- **TODO:** [v1.4.0-TODO-14](release_v1_4_0.md) step 3 (corrections track); plan
  `../new_feature_plans/v1_4_0/likrat_correction_bartlett.md` TODO-1.
- **Context:** formerly step 6 of the v1.1.0 Phase 0 batch ([DECISION-v1.1.0-TODO-1](#DECISION-v1.1.0-TODO-1)); moved
  with the plan to v1.4.0 on 2026-12-06 (owner). The approximate Bartlett correction is package-wide; the exact one
  exists only for `InferenceContinKKOLSOneLik`. The Phase-2 targets (logit, probit, Poisson, modified Poisson,
  log-binomial, identity-binomial) each need a Cordeiro-style derivation; Phase 3 (ordinal, Cox, negative binomial,
  Weibull) after. It shares cumulant machinery with the score (Cordeiro-Ferrari) and gradient (Lemonte) corrections,
  built once in step 3. Model-based only (plan TODO-8, owner 2026-12-04).
- **Options:** (a) yes, Phase 2 tier, then Phase 3; (b) Phase 2 only; (c) no: keep exact Bartlett on the KK OLS class
  and rely on the approximate correction elsewhere.
- **Recommendation:** none yet; decide when v1.4.0 is scoped.
- **Raised:** 2026-08-14 (plan TODO-1); filed here 2026-12-06 by Claude when the plan moved.

<a id="DECISION-v1.4.0-TODO-14b"></a>
### DECISION-v1.4.0-TODO-14b: Implement the Cox-Snell / Cordeiro-McCullagh bias corrections at all?

- **TODO:** [v1.4.0-TODO-14](release_v1_4_0.md) step 2; plans `../new_feature_plans/v1_4_0/bias_correction_cox_snell.md`
  TODO-1 and `../new_feature_plans/v1_4_0/cordeiro_mccullagh_bias_correction_report.md` TODO-1 (one project).
- **Context:** formerly step 4 of the v1.1.0 Phase 0 batch; moved to v1.4.0 on 2026-12-06 (owner). Its API shape is
  settled: a new `estimate_type` value `"cox_snell"` (DECISION-v1.1.0-TODO-5a / 5h), built on a shared `X'WX` helper,
  Easy-tier GLMs first.
- **Options:** (a) go, Easy tier first; (b) no (the jackknife and parametric-bootstrap bias corrections already exist
  as `estimate_type` values).
- **Recommendation:** none yet.
- **Raised:** 2026-08-14 (plans' TODO-1); filed here 2026-12-06 by Claude when the plans moved.

<a id="DECISION-v1.4.0-TODO-14a"></a>
### DECISION-v1.4.0-TODO-14a: Implement Firth at all?

- **TODO:** [v1.4.0-TODO-14](release_v1_4_0.md) step 4; plan `../new_feature_plans/v1_4_0/firth_penalties_report.md` TODO-1.
- **Context:** formerly part of step 2 of the v1.1.0 Phase 0 batch; moved to v1.4.0 on 2026-12-06 (owner). Its API is
  settled: `fit = edi_firth()` on the verbs (DECISION-v1.1.0-TODO-5i), read by every family, with penalized LR /
  profile-penalized CIs (Heinze & Schemper 2002). Needs `SolverDiagnostics` (v1.1.0-TODO-3). Median bias reduction
  (step 6) is meant to follow Firth.
- **Options:** (a) go (plan Strategy 1: per-family analytic Firth score + information + constrained null fits);
  (b) no.
- **Recommendation:** none yet.
- **Raised:** 2026-08-14 (plan TODO-1); filed here 2026-12-06 by Claude when the plan moved.

## v1.3.0

<a id="DECISION-v1.3.0-TODO-5j"></a>
### DECISION-v1.3.0-TODO-5j: `ModelDiagnostics`: keep v1.3.0 free of C++ changes, leaving out per-redraw failure reasons?

- **TODO:** [v1.3.0-TODO-5](release_v1_3_0.md): **`ModelDiagnostics` — contract** (`model_diagnostics_framework.md` §2,
  "Implementation note").
- **Context:** [DECISION-v1.3.0-TODO-5i](COMPLETED_DECISIONS.md#DECISION-v1.3.0-TODO-5i) takes the computability data from
  the actual randomization run. The owner asked whether that needs C++ changes. Claude checked
  `R/EDI/R/inference_all_abstract_rand.R`: the run caches every redraw's statistic in R (`rand_distr_cache`,
  `:1164-1192`) with failures kept as non-finite values, and its assignment vectors are reproducible from the draw seed,
  so the NA count and the 5-redraw determinism check need only an R accessor.
- **Options:**
  - (a) **Recommended (Claude):** no C++ in v1.3.0. The rows report whether redraws were NA, not why. Per-redraw failure
    reasons, if wanted later, go with `SolverDiagnostics` (`public_diagnostics_api_spec.md`).
  - (b) Add a per-redraw status code (non-convergence / separation / singular / iteration cap) to every kernel's
    return in v1.3.0, so the report can say why redraws failed.
- **Consequences:** (a) costs one R accessor and keeps the pilot small; a user seeing "12 NA redraws" must
  investigate the cause themselves. (b) changes the return type of the kernels across the 100+ `.cpp` files and every
  R caller that unpacks them; memory is trivial (about 40 KB at B = 10,000), the cost is engineering and review.
- **Raised:** 2026-11-29 by Claude, answering the owner's question; owner asked for it to be recorded.

<a id="DECISION-v1.3.0-TODO-5e"></a>
### DECISION-v1.3.0-TODO-5e: `ModelDiagnostics`: which effect statistic and default `min_effect` for each p-value check?

- **TODO:** [v1.3.0-TODO-5](release_v1_3_0.md): **`ModelDiagnostics` — contract** (`model_diagnostics_framework.md` §2B).
- **Context:** [DECISION-v1.3.0-TODO-5c](COMPLETED_DECISIONS.md#DECISION-v1.3.0-TODO-5c) (owner, 2026-11-29) requires
  every p-value check to reach a practically significant effect before it can warn or fail. Each check needs a
  declared effect statistic and default `min_effect`; the values change which rows fail at every n.
- **Proposal (Claude, 2026-11-29):** the §2B table, e.g. calibration error 0.05 (probability), dispersion ratio 1.5,
  SE ratio (robust over model-based, treatment coefficient) 1.2 for heteroskedasticity / working correlation /
  precision, Brant cutpoint deviation 0.25 log-odds, early/late HR ratio 1.25 for PH, I² 0.50 for IVWC component
  heterogeneity, SMD 0.10 for within-set balance, censoring-share gap 0.10. `transform_gof` left TBD.
- **Already ruled from this section:** the small-n warning and the `variance_component` / `dependence_sensitivity`
  rows, [DECISION-v1.3.0-TODO-5h](COMPLETED_DECISIONS.md#DECISION-v1.3.0-TODO-5h) (owner, 2026-11-29). What is left is
  the effect statistic and default `min_effect` of each p-value check (§2B table) and `transform_gof`'s, still TBD.
- **Raised:** 2026-11-29 by Claude while writing up DECISION-v1.3.0-TODO-5c.

## v1.2.0

<a id="DECISION-v1.2.0-TODO-286"></a>
### DECISION-v1.2.0-TODO-286: K-way hold-out in `DesignFixedOptimalBlocks`: exact native Ward (identical blocks), or drop the Ward step for the centroid heuristic (blocks change when n mod B != 0)?

- **TODO:** [v1.2.0-TODO-286](release_v1_2_0.md): **Remove `stats::hclust` / `cutree` from the K-way hold-out**
- **Context:** when n is not divisible by B, `solve_kway_blocks` holds out r = n mod B units before balanced
  clustering. It picks them with a Ward clustering (`hclust(dist(X), "ward.D2")`, `cutree(k = B)`), taking the units
  farthest from their Ward cluster's centroid. This is the only remaining R clustering dependency of the default
  K-way blocks.
- **Options:**
  - (a) Exact: a native Ward. Either a nearest-neighbour-chain implementation (Lance-Williams update, O(n^2) time and
    memory) or vendored fastcluster (Muellner, BSD-2 C++ core), merging ties in hclust's order. Held-out units and
    blocks are identical to today's. More code to own.
  - (b) Simpler: drop the Ward step. Pick the r held-out units with the same centroid heuristic as balanced clustering
    (e.g. the r units farthest from the overall centroid, or the leftovers of the greedy pass). No clustering code
    needed, but K-way blocks change whenever n mod B != 0, so seeded designs and pinned results move.
- **Recommendation (Claude):** (a). The default design's blocks then stay reproducible across EDI versions. The Ward
  step runs once per design build, so the extra code costs nothing at run time.
- **Raised:** 2026-12-14 by Claude (owner question on replacing anticlust / blockTools / hclust).

## v1.1.0

<a id="DECISION-v1.1.0-TODO-335b"></a>
### DECISION-v1.1.0-TODO-335b: Fit outcomes of severity `warning` (boundary optimum, limit model, rounding plateau, nuisance separation, fallback model): raise an R `warning()` or record them in the fit diagnostics only?

- **TODO:** [v1.1.0-TODO-335](release_v1_1_0.md): **One source of truth for numerical fit failures, applied by every
  inference class that optimizes.**
- **Raised:** 2026-12-16 by Claude (v1.1.0-TODO-335 inventory agent). The TODO lists this question as an owner decision to
  file from the inventory.
- **Context:**
  - Under the proposed taxonomy a `warning` outcome leaves the estimate valid. The candidates are:
    - `boundary_optimum` (sigma^2 = 0, KKT active bound)
    - `limit_model` (NegBin -> Poisson, zero inflation vanishes, ZINB -> ZIP)
    - `rounding_plateau`
    - `nuisance_separation` (treatment estimate kept, affected SEs NA)
    - `design_rank_deficient` (covariates dropped)
    - the inventory's proposed `fallback_model_used`
  - What warns today is not consistent:
    - HurdleNegBin/ZA warn on zero-part separation (`edi_zero_part_separation_warning`).
    - Logit and probit warn on separation below the ceiling (`edi_logistic_separation_warning`).
    - Dropped covariates warn once per object (`warn_hardened_column_drop`).
    - "No zero inflation" is a `message`.
    - The classifier's `variance_boundary` category, every limit model, the plateau and every silent fallback raise
      nothing.
  - Warnings are already suppressed inside resampling workers, and most are once-per-object.
  - In the calibration campaigns, kinds that change the model are counted as fit warnings
    (DECISION-v1.1.0-TODO-327a/b). The choice here decides what they can count.
- **Options:**
  - (a) **Record only.** Every warning-severity outcome goes into `get_last_fit_diagnostics()`
    (`diagnostic_category`, `diagnostic_severity`) and into the result's diagnostics. No condition is signalled.
    Quietest. Users who never look at the diagnostics miss a sigma^2 = 0 fit or a Poisson-limit NegBin. Existing
    warnings that become `warning`-severity codes would be removed, which changes behaviour.
  - (b) **One classed R warning per object per code.** Class `edi_fit_diagnostic_warning` plus the code as a subclass
    (e.g. `edi_fit_boundary_optimum`), raised once per object and never inside resampling workers, and also recorded.
    Users can `suppressWarnings(classes = ...)` or filter by code. This makes the existing ad-hoc warnings uniform.
    More warnings appear in ordinary use, e.g. every NegBin fit at the Poisson limit and every GLMM at sigma^2 = 0.
  - (c) **Split by kind.** Warn (as in (b)) for outcomes that change the model the user asked for:
    `limit_model`, `design_rank_deficient`, `fallback_model_used`, and `nuisance_separation` (its SEs are NA). Record
    only the outcomes where the requested model's estimate is exact and nothing is substituted: `boundary_optimum`
    (a certified sigma^2 = 0 or an active KKT bound) and `rounding_plateau` (a convergence detail, at most 1e-4).
- **Evidence:** [fit_failure_taxonomy_inventory.md](../audits/fit_failure_taxonomy_inventory.md), sections 1
  (inconsistency 3, signals dropped) and 4 (fallbacks).
- **Recommendation (Claude):** (c). It matches the split the calibration fit-warning count already uses (model-changing
  kinds, DECISION-v1.1.0-TODO-327a). It keeps the existing separation and column-drop warnings in classed form. It does
  not add a warning to every certified boundary fit, which the owner has ruled a valid estimate
  (DECISION-v1.1.0-TODO-321d, 324c).

<a id="DECISION-v1.1.0-TODO-335"></a>
### DECISION-v1.1.0-TODO-335: Final numerical fit-failure taxonomy: the TODO's proposed codes plus the inventory's additions, a smaller set, or the full set plus a block attribute and a separate procedure-code table?

- **TODO:** [v1.1.0-TODO-335](release_v1_1_0.md): **One source of truth for numerical fit failures, applied by every
  inference class that optimizes.**
- **Raised:** 2026-12-16 by Claude (v1.1.0-TODO-335 inventory agent, step 1 of the TODO). The owner asked for one source of
  truth ("We have separation, nonconvergence, what else?") and for all the new failure codes to be added.
- **Context:**
  - The inventory covers 75 concrete optimizing classes.
    - The main fit goes through the shared classifier in only 4 of them: IncidKKCondLogitOneLik,
      OrdinalStereotypeLogitRegr, OrdinalKKCondAdjCatLogitRegr and CountHurdleNegBin. In 2 more only the weighted
      refit does.
    - 68 use class-local guards; 25 of those never read the main fit's `converged` flag. 1 is unchecked
      (OrdinalGCompMeanDiff).
  - About 230 fit-outcome strings map onto the TODO's codes (inventory section 2a). About 120 more are
    procedure-level aggregates: resampling summaries, CI searches, likelihood tests (section 2b).
  - Main findings:
    - Separation has more than 20 names and 9 ceilings (5 to 1e6), mostly applied to all coefficients.
    - Boundary and limit signals are computed and then dropped: the Weibull-frailty sigma = 0 certification is not
      returned, CLMM's boundary flag is never read, `decrement_plateau` is read by nothing.
    - `variance_boundary_hit` covers both sigma -> 0 and sigma -> infinity.
    - Four StandardModelCache classes overwrite their specific reason with `model_fit_unavailable`.
    - Most resampling refits fail with no reason at all.
    - `edi_classify_optim_result()` has no caller, so `simplex_degenerate` and `optimizer_warning` are unreachable.
  - Codes the inventory found missing (section 4):
    - `association_unbounded` (OrdinalKKGEE)
    - `parameters_not_identified` (stereotype)
    - `data_separated` (separation proven by the LP data checks, distinct from a coefficient ceiling)
    - `standard_error_above_ceiling` (finite SEs rejected by caps from 1.25 to 1e6)
    - `fallback_model_used` (a new `fallback_model` category, warning: treatment-only refits, IVWC substitutes, the
      ordinal OLS surrogate)
    - `nuisance_not_converged`, or a `block` attribute instead
    - `root_not_bracketed`
  - Changes to the TODO's list the inventory recommends:
    - Split the variance-boundary signal by end.
    - Move `loading_boundary_treatment_only` from separation to boundary_optimum.
    - `kkt_at_boundary` is an information-provenance label, not an emitted reason: keep it as such.
    - Every proposed code has at least one class that needs it.
- **Options:**
  - (a) **The TODO's proposed list plus every inventory addition**, all in `EDI_SOLVER_DIAGNOSTIC_CODES`, procedure
    outcomes included as codes.
    - Most complete: one table to look up.
    - About 45 codes, and it mixes single-fit outcomes with procedure summaries ("37 of 1000 bootstrap replicates
      failed" is not a property of a fit).
  - (b) **A smaller set.** The TODO's categories only: drop `zinb_zip_limit` into `zero_inflation_vanishes`, fold
    `association_unbounded` into `likelihood_unbounded` and `data_separated` into `extreme_treatment_coefficient`, and
    leave procedures and fallbacks out.
    - Fewer names.
    - Loses distinctions with different user advice: merge categories vs drop a covariate; proven separation vs a
      ceiling guess. Fallback estimators stay silent.
  - (c) **The TODO's list plus the inventory's fit-level additions, with structure:**
    - a `block` attribute (treatment / nuisance / zero_part / variance / dispersion / association) in the diagnostics,
      instead of block-specific codes such as `nuisance_not_converged`;
    - severity recorded per stage (estimate, SE), as `nonestimable_stage` already is;
    - procedure outcomes in a separate `EDI_PROCEDURE_DIAGNOSTIC_CODES` table (`resampling_original_estimate_unavailable`,
      `resampling_too_few_usable_replicates`, `resampling_replicates_extreme`, `resampling_interval_unstable`,
      `resampling_unit_selection_failed`, `ci_search_failed`, `lik_test_unavailable`), where each procedure also counts
      its failed replicates by fit code.
    - Under every option `simplex_degenerate` / `optimizer_warning` are kept, with `MASS::polr`, `ordinal::clm` and
      `VGAM::vglm` routed through `edi_classify_optim_result()` (or dropped, if the owner prefers).
    - Consequence of (c): the fit table stays about fit outcomes (about 35 codes), and refits inside procedures report
      the same codes as the main fit, which is what the TODO asks for. Step 3 grows: every procedure must collect
      per-replicate classifications.
  - Under all options:
    - Separation by ceiling applies to the treatment coefficient only, and divergence elsewhere is
      `nuisance_block_separation`. This changes verdicts in every class with a ceiling on all coefficients (logit 50,
      probit 10, and the 25 / 100 / 1e4 classes); the owner may want a separate ruling.
    - The class-specific ceilings need a ruling too: one package-wide value, or per family.
- **Evidence:** [fit_failure_taxonomy_inventory.md](../audits/fit_failure_taxonomy_inventory.md): every class (section 3),
  every reason string with file:line and its mapping (sections 2a/2b), the unmapped strings and proposed codes (section
  4), and the kernel-side signals the classifier needs (section 5).
- **Recommendation (Claude):** (c). A block attribute keeps the code list short while still saying which part of the
  model failed. A separate procedure table is the only way resampling refits can "use the same codes" without inventing
  a per-procedure name for every fit outcome. The recommendation also includes:
  - fix the overwritten-reason bug (inventory section 1, item 1) in step 3 whatever the ruling;
  - add the missing kernel flags (section 5) in step 2.

<a id="DECISION-v1.1.0-TODO-334"></a>
### DECISION-v1.1.0-TODO-334: `InferenceCountPoissonKKGEE` Wald: keep the refitted jackknife-Wald, replace it with a one-step CR3-type sandwich, or go back to CR0? And does the calibration harness need a budget change?

- **TODO:** [v1.1.0-TODO-334](release_v1_1_0.md): **`InferenceCountPoissonKKGEE`'s Wald p-value costs about 24 s per
  call at n = 1000 with `~ .`, because its standard error comes from a jackknife.**
- **Raised:** 2026-12-16 by Claude (v1.1.0-TODO-334 agent), at the owner's request to investigate.
- **Context (cause):**
  - Only the count class does this. `use_kk_gee_jackknife_wald_calibration()` (`inference_mixin_kk_gee_shared.R` ~L82)
    is TRUE only for `gee_response_type() == "count"`. For that class `compute_wald_*_impl` and
    `compute_asymp_*_private` return the delete-one jackknife-Wald (`compute_jackknife_wald_*_private`, unit "auto" =
    `"matched_set"`: one unit per KK pair, one per reservoir subject, the same units as the GEE clusters). It is
    centred at the bias-corrected jackknife estimate, with a normal reference. The incidence and proportion KK GEE
    classes use the kernel's sandwich (5-7 ms per Wald call at n = 1000). The ordinal one uses `multgee`.
  - The analytic sandwich exists. `gee_pairs_singletons_cpp_impl` (`fast_gee.cpp` ~L255-312) returns
    `vcov = B^-1 M B^-1`, a CR0 cluster sandwich with exchangeable working correlation and no G/(G-1). The count class
    computes it and then ignores it for the Wald test and CI.
  - Origin: commit a5f3964f (2026-07-10, "fixed bugs via running from comprehensive tests"). No decision, NEWS entry,
    learning or comment records why. The evidence below fits a small-sample fix: CR0 is too liberal for this class at
    n = 50. The class roxygen still says "standard errors are GEE sandwich (robust) standard errors".
  - Valid here? Yes. The estimand is the marginal log rate ratio. The working model is a Poisson log-link GEE with
    pairs and singletons as clusters. The KK matching makes within-pair dependence, which the cluster sandwich covers,
    and the design draws treatment independently of the residuals. The working correlation affects only efficiency.
    The variants below are standard cluster-robust estimators. CR3-type is Mancl and DeRouen (2001); the KK count
    GLMM classes already use it (DECISION-v1.2.0-TODO-269b).
- **Cost breakdown (Rprof, n = 1000, `DesignFixedBinaryMatch`, calibration fixture `cal_study_seed("count", 1000, 1)`,
  2 capped cores, CPU time):**
  - One Wald call takes 13.9 s at `~ .` and 1.7 s at `~ 1` (the audit measured 24 s and 3 s on a busier machine). It
    makes 500 leave-one-unit-out refits.
  - At `~ .`, 82% of that time is `gee_predictors_df_candidates()`. Under `harden = TRUE` every refit first builds the
    whole fallback list of design matrices (QR rank reduction plus `drop_highly_correlated_cols()` at 12 thresholds,
    each turned into a data.frame). That list is only used if the full-design fit fails, which it almost never does.
    The C++ GEE fits themselves are about 4% (`.Call`). At `~ 1` the list is skipped (one column), so the cost is the
    refits' R overhead.
  - The same eager list is built for every GEE fit in the count, incidence and proportion KK GEE classes, including
    each bootstrap and randomization redraw.
- **Results-identical speed fix (prototype, not applied):** in `fit_gee_with_fallback()`, try `gee_predictors_df()`
  first and build `gee_predictors_df_candidates()` only if that fit fails. The first candidate is the full design, so
  the sequence of fits, and every result, is unchanged.
  - Measured: Wald p-values identical (`identical()` TRUE) and jackknife replicates identical (max diff 0) on 8 cells.
  - Time: n = 1000 `~ .` 12.2 -> 2.3 s and 14.6 -> 3.4 s per Wald call; n = 50 `~ .` 0.77 -> 0.08 s and
    0.20 -> 0.09 s; `~ 1` unchanged.
  - This is a refactor, not a results change, so it may not need a ruling. It is listed here because it changes what
    the options below cost.
- **Evidence: SE ratio and null size (prototype in R, same algebra the C++ would run; calibration count DGP
  `"default"` (Poisson) plus `"count_zinb"` (overdispersed, misspecified for the Poisson working model);
  `DesignFixedBinaryMatch`, effect 0, G = n/2 clusters):**

  | n | DGP | formula | reps | CR0 / jk SE | CR3-type / jk SE (1st-99th pct) | size: jk-Wald (today) | CR0 | CR1 | CR3-type, normal | CR3-type, t(G-1) |
  |---|---|---|---|---|---|---|---|---|---|---|
  | 50 | Poisson | `~ 1` | 500 | 0.957 | 0.977 (0.90-1.00) | 0.054 | 0.070 | 0.068 | 0.068 | 0.052 |
  | 50 | Poisson | `~ .` | 500 | 0.912 | 0.986 (0.82-1.05) | 0.048 | 0.062 | 0.058 | 0.044 | 0.034 |
  | 50 | NB (zinb DGP) | `~ 1` | 300 | 0.919 | 0.938 (0.75-0.99) | 0.043 | 0.067 | 0.057 | 0.057 | 0.043 |
  | 50 | NB (zinb DGP) | `~ .` | 299 | 0.871 | 0.955 (0.72-1.04) | 0.033 | 0.064 | 0.057 | 0.040 | 0.033 |
  | 200 | Poisson | `~ 1` | 200 | 0.989 | 0.993 (0.98-1.00) | 0.035 | 0.040 | 0.035 | 0.035 | 0.030 |
  | 200 | Poisson | `~ .` | 200 | 0.984 | 0.998 (0.99-1.01) | 0.040 | 0.040 | 0.040 | 0.040 | 0.035 |
  | 1000 | Poisson | `~ 1` | 10 | 0.998 | 0.999 (0.998-0.999) | n/a | n/a | n/a | n/a | n/a |
  | 1000 | Poisson | `~ .` | 10 | 0.997 | 0.999 (0.999-1.000) | n/a | n/a | n/a | n/a | n/a |

  At n = 1000 there are only 10 replicates, so only the SE ratios are given; the jackknife there took 1.1 s (`~ 1`)
  and 10.2 s (`~ .`) per call, the prototype 23-47 ms.

  Size is the rejection rate at alpha = 0.05. The MCSE is 0.010 at 500 reps, 0.013 at 300 and 0.015 at 200.
  - The prototype's CR0 equals the package's `vcov` exactly.
  - At `~ 1` the one-step CR3 equals CR1 exactly. With only an intercept and the treatment, every pair has the same
    bread block, so (B - B_g)^-1 = G/(G-1) B^-1. The refitted jackknife is 2-6% larger than CR3 there because of the
    log link's curvature. That is why CR3 with a normal reference is liberal at n = 50 `~ 1` (0.068 against 0.054).
    A t(G-1) reference brings it back to 0.052.
  - Prototype cost is 3-13 ms per object (in R), against 80-900 ms for today's jackknife at n = 50-200.
- **Options:**
  - (a) Keep the refitted jackknife-Wald as the count class's Wald, and apply the lazy-candidate speed fix.
    - Results: unchanged (no NEWS "changes that alter results" entry, no calibration rows shift).
    - Cost: about 2-3.5 s per Wald call at n = 1000, still about 500 refits.
    - Docs: the class roxygen should say the Wald uses the jackknife (it says sandwich today).
  - (b) Replace it with a C++ CR3-type one-step sandwich, centred at the estimate, normal reference.
    - The one-step is theta_(-g) = theta_hat - (B - B_g)^-1 U_g. The C++ change would make
      `gee_pairs_singletons_cpp_impl` keep the per-cluster U_g and B_g it already forms and pass them to
      `kk_cluster_sandwich::cr3_variance` (`kk_cluster_sandwich.cpp`). The working correlation alpha is held at its
      estimate, as CR0 does.
    - Cost: milliseconds.
    - Results change. Size at n = 50 `~ 1` goes from 0.054 to 0.068, so it is slightly liberal there. Elsewhere it is
      within MCSE of the jackknife-Wald. The Wald CI changes the same way. NEWS entry; the class's Wald calibration
      rows shift.
  - (c) Like (b), with a t(G-1) reference. Size is 0.052 / 0.034 (Poisson) and 0.043 / 0.033 (NB) at n = 50, so it is
    conservative at `~ .`. A new df rule for this class needs `wald_df_types` and doc changes.
  - (d) Go back to the kernel's CR0 sandwich (what the incidence and proportion classes use). This is the cheapest
    option and needs no new C++, but it is liberal at n = 50 (0.062-0.070).
  - (e) CR3-type with the one-step bias-corrected centre, mirroring the jackknife-Wald's centre
    (DECISION-v1.1.0-TODO-294i). Size 0.057-0.068 at n = 50, so the centre does not help; listed for completeness.
- **Calibration harness (how the cell is budgeted now):**
  - The class is not on `CAL_PLAN_SLOW_CLASSES` (`calibration_study_plan_common.R`; count lists only
    `InferenceCountKKGLMM`), so it gets the full replicates: 1,000 null and 500 power. The slow-unit cap
    (DECISION-v1.1.0-TODO-269, 300 s per replicate, slow-list classes only) does not apply to it.
  - Shard sizing already accounts for its cost. The planner reads each class's measured `fit_secs` per replicate from
    the campaign's `stats/tests.csv.gz` (`resolve_cost_raw()`, `plan_calibration_study.R`) and sizes shards to the
    25-minute target. No shard times out because of it; the cost is core-hours only.
  - Cost at today's speed: about 27 s per n = 1000 replicate (`~ .` + `~ 1`). That is about 7.5 core-hours per
    matched design at 1,000 null replicates, against about 1,986 s per replicate for `InferenceCountKKGLMM` before
    its CR3 change.
  - (h1) Harness option: no change. Costs are measured and the shards are sized to them. Under (a) the cost falls to
    about 4-6 s per replicate.
  - (h2) Harness option: add the class to `CAL_PLAN_SLOW_CLASSES$count`: 500 null replicates at n = 1000 and power at
    n = 50 only. That halves its n = 1000 core-hours and widens the size MCSE from 0.007 to 0.010.
  - (h3) Harness option: skip the cell. Rejected in advance: it would leave the class's default Wald uncalibrated.
- **Recommendation (Claude):** (a) now, plus (h1). It is the only option that keeps today's size at n = 50 `~ 1`, it
  costs about 2-3.5 s per call, and the same fix speeds up every KK GEE redraw. Take (b) or (c) only when the robust-SE
  plan (`new_feature_plans/v1_1_0/hc_sandwich_standard_errors_all_classes.md`, tier 4, which already lists this class
  for CR0-CR3) offers CR3 for the KK GEE classes. (c) is the closest analytic match if you want the refits gone.

<a id="DECISION-v1.1.0-TODO-327b"></a>
### DECISION-v1.1.0-TODO-327b: Calibration fit warnings: flag a cell when a model-changing kind occurs in more than 5% of its rows (built), or another share?

- **TODO:** [v1.1.0-TODO-327](release_v1_1_0.md): **Calibration harness: record each fit's warnings instead of
  discarding them.**
- **Raised:** 2026-12-15, Claude (TODO-327 agent). A judgment call made while building the report.
- **Context:** `analyze_calibration_study.R` lists, in the summary's "Fit warnings" section, the cells where a
  model-changing warning kind (DECISION-v1.1.0-TODO-327a) occurs in more than a share of the cell's rows
  (`CAL_WARN_FLAG_SHARE` in `calibration_study_stats.R`, `--warn-share` on the command line). Every cell with any
  warning is in `warnings_summary.csv` whatever the share; the threshold only decides which ones the summary, the
  class pages and the triage name. Report only: nothing is gated.
- **Options:**
  - (a) 5% (built). A cell is named once one fit in twenty changed its model. The motivating case (campaign
    e36c7710, `InferenceIncidBinomialIdentityRiskDiff` `~.`, covariates dropped in 298 of 300 replicates) is far
    above it; so is the identity-binomial boundary MLE (about 6% at n = 1000 on HEAD).
  - (b) 1%: names more cells, including occasional separation at n = 50 in many incidence classes; noisier list.
  - (c) 20% or more: names only cells whose results are mostly about a different model.
  - (d) Any occurrence (share 0): every warned cell is named; the list becomes long.
- **Recommendation (Claude):** (a); revisit after the first campaign that records warnings shows how many cells each
  share names.

<a id="DECISION-v1.1.0-TODO-327a"></a>
### DECISION-v1.1.0-TODO-327a: Calibration fit warnings: which kinds count as model-changing (dropped covariates, boundary, non-convergence, as built)?

- **TODO:** [v1.1.0-TODO-327](release_v1_1_0.md): **Calibration harness: record each fit's warnings instead of
  discarding them.**
- **Raised:** 2026-12-15, Claude (TODO-327 agent). A judgment call made while building the warning kinds.
- **Context:** `cal_run_tasks()` now records every warning's key (its condition class, or for an unclassed
  `simpleWarning` a digit-free message key) per phase (`warn_est`, `warn_ci`, `warn_pval`). `cal_warning_kind()`
  (`calibration_study_stats.R`) maps each key to one of seven kinds by name rules, first match wins:
  `refusal` (`edi_unsupported_procedure`, `*_refused`: documented refusals, also status "unsupported"),
  `covariate_dropped` (`edi_covariate_dropped_warning`, incl. the treatment-only fallback; `edi_no_covariates_left_warning`),
  `procedure_fallback` (`edi_lik_ci_wald_fallback` and the other `*fallback*` classes; the KK stratified-Cox reservoir drop),
  `boundary` (separation, perfect predictor, MLE on the boundary incl. `edi_wald_mle_boundary_unavailable`, fitted
  probabilities 0 or 1, infinite / diverged / non-finite coefficients, treatment not identified),
  `nonconvergence` (`converg`, iteration limit, singular Hessian), `unavailable` (`edi_procedure_na_warning` and its
  subclasses, BCa NA results, KM median not reached) and `other`. Stats count rows per kind; the summary flags the
  model-changing kinds (`CAL_WARN_MODEL_CHANGING`).
- **Options:**
  - (a) Model-changing = `covariate_dropped`, `boundary`, `nonconvergence` (built). These change, or put in doubt, the
    model the rates describe. `procedure_fallback` is counted but not flagged: the fit is the one asked for, only the
    reported interval comes from another procedure.
  - (b) (a) plus `procedure_fallback`: a cell whose lik-ratio CI is often a Wald CI is not measuring the lik-ratio
    interval, which is just as misleading for calibration.
  - (c) `covariate_dropped` only, the case that motivated the TODO; boundary and non-convergence reported but not
    named.
- **Evidence:** EDI's classed warnings were grepped from `R/EDI/R` (2026-12-15); the kind rules are tested in
  `test-calibration-fit-warnings-recorded.R`.
- **Recommendation (Claude):** (a), or (b) if the owner treats a substituted procedure as a calibration problem.

<a id="DECISION-v1.1.0-TODO-325h"></a>
### DECISION-v1.1.0-TODO-325h: ZIP / hurdle-Poisson separated-zero-part fits that the driver already accepts keep the plain inverse: route them through the new ridge-limit face fit too, or leave them?

- **TODO:** [v1.1.0-TODO-325](release_v1_1_0.md): **Audit the shared optimizers' stopping rule: fits are reported
  converged short of the maximum.** (implementation of [DECISION-v1.1.0-TODO-325](COMPLETED_DECISIONS.md#DECISION-v1.1.0-TODO-325)).
- **Raised:** 2026-12-16, Claude (agent implementing [DECISION-v1.1.0-TODO-325e](COMPLETED_DECISIONS.md#DECISION-v1.1.0-TODO-325e)).
  A scope limit left open while building.
- **Context:** the 325e ridge-limit face fit (`zap_certify_zero_part_ridge()` in
  `src/fast_zero_augmented_poisson.cpp`) runs only when the shared driver did *not* converge. A fit on a separated
  zero-part ridge that the driver accepts itself (Newton decrement <= 1e-6, or the <= 1e-4 plateau) skips it and
  keeps the plain inverse of the information: its `vcov` is often all NaN, or its zero-part SEs are around 1e4.
  Certified fits instead report `covariance_type = "count_block_zero_part_separated"`, NaN zero-part rows/columns and
  the count block from the limit model, plus `edi_zero_part_separation_warning`. So two fits of the same kind of
  data can report differently depending on whether the driver happened to converge.
- **Options:**
  - (a) Route every fit with a separated zero part (some |Xzi gamma| >= 10 and a certifiable face) through the face
    fit, converged or not. Consistent output; changes currently converged results (zero-part SEs become NA with a
    reason, count SEs come from the limit model, estimates move by the small ridge-vs-limit difference).
  - (b) Leave it: only non-converged fits are certified (as built).
- **Recommendation (Claude):** (a), for consistency with DECISION-v1.1.0-TODO-326b (ZINB: zero-part SEs NA with a
  reason, no pseudo-inverse), after a check of how many currently converged calibration / bulk-test fits it changes.

<a id="DECISION-v1.1.0-TODO-325g"></a>
### DECISION-v1.1.0-TODO-325g: Truncated NB count part (HurdleNegBin) at the Poisson limit: the coefficient decrement cannot reach 1e-6 where L-BFGS leaves log(theta), so the fit is NA: certify with log(theta) held, certify at the exact Poisson limit, or accept NA?

- **TODO:** [v1.1.0-TODO-325](release_v1_1_0.md): **Audit the shared optimizers' stopping rule: fits are reported
  converged short of the maximum.** (implementation of [DECISION-v1.1.0-TODO-325](COMPLETED_DECISIONS.md#DECISION-v1.1.0-TODO-325)).
- **Raised:** 2026-12-16, Claude (agent implementing DECISION-v1.1.0-TODO-324c / 325b), from
  `R/dev_tests/testthat_bulk/test-randomization-score-statistic-count.R:401/404` and
  `test-randomization-score-statistic-ci-survival-proportion-count.R` (the `InferenceCountHurdleNegBin` checks, left
  failing).
- **Context:** on low-mean Poisson data (n = 80, 76% zeros, 19 positive counts, `count_bernoulli(10, kind = "low")`),
  `fast_truncated_negbin_count_cpp()` (`src/fast_hurdle_negbin.cpp`) runs log(theta) to 19.95 (23.5 with the
  treatment column), the Poisson limit. There the NB log-likelihood loses precision (its gradient is noise of order
  1e-5 at log(theta) 20 and 1e-3 at 25), so `accept_negbin_poisson_boundary_convergence()` fails both of its
  tests: the coefficient-block decrement is 7.6e-6 (needs <= 1e-6) and the coefficient gradient 1.0e-5 (needs
  <= 1e-6). The fit is not converged, so the score randomization null fit is unavailable
  (`rand_score_null_fit_unavailable`) and the class estimate itself is NA (`hurdle_negbin_not_converged`). The
  sigma -> 0 rule of DECISION-v1.1.0-TODO-324c does not apply: its scope note leaves the theta -> infinity end to
  the NegBin rule, which DECISION-v1.1.0-TODO-325b kept as built. ZINB already handles this end by refitting at the
  exact Poisson limit and reporting log(theta) = log(1e4).
- **Evidence (R prototype with the exported score / Hessian, same data):** refitting the coefficients by Newton with
  log(theta) held gives coefficient decrement 9.8e-11 at log(theta) = log(1e4), 1.6e-9 at 12, 3.6e-8 at 15, with
  d loglik / d log(theta) > 0 at each (the likelihood still rises toward the Poisson limit, so the boundary is the
  maximum). The coefficients at log(1e4) differ from the Poisson-limit (truncated Poisson) MLE by about 9e-5 in the
  intercept (about 1e-4 SE); at log(theta) = 15 by 4e-6.
- **More evidence (2026-12-18, Claude, triaging the v1.1.0-TODO-25 calibration finding):** this is also the cause of
  the "hurdle NegBin `~.` gives NA model-based score / LR p-values in about 51% of replicates" note in
  `hc_sandwich_standard_errors_all_classes.md` (TODO-25). On the calibration-study count data (plain Poisson counts,
  p = 5, DesignFixedBernoulli) the full fit, not the null refit, is NA (`hurdle_negbin_not_converged`): 15 of 40
  replicates at n = 50 and 20 of 40 at n = 200 with `~.`, 0 of 40 with `~1` (EDI.so of 2026-12-18 15:52). In the
  failing fits L-BFGS runs log(theta) to 30-37 (theta 1e13-1e16), where the exported count score is noise (norm up to
  1e14) and the Hessian gives NaN eigenvalues, so neither certification test can pass; one fit is derailed after 2
  iterations (coefficient score norm 605 at every log(theta)). At log(theta) = log(1e8) the coefficient-block decrement
  of the same fits is 7e-6 to 6e-4 (coefficients not re-optimized), so option (a) or (b) must refit the coefficients
  with log(theta) held, not just re-test the returned point. ZOIB, hurdle Poisson, ZIP and ZINB had no NA estimate on
  the same data (40 replicates per cell, both n, both formulas).
- **Options:**
  - (a) Hold log(theta) at log(1e4) (`kNegBinPoissonBoundaryLogTheta`, as ZINB reports) when it is past that value,
    refit the coefficients, and certify that block by lambda <= convergence_tol plus the sign of the log(theta)
    gradient. Simple and numerically clean; the coefficients are those at theta = 1e4, about 1e-4 SE from the
    Poisson-limit MLE.
  - (b) Certify at the exact Poisson limit: refit the coefficients with the truncated Poisson likelihood
    (theta = infinity) and check KKT in alpha = 1/theta (d f / d alpha >= 0 at alpha = 0), i.e. the DECISION-
    v1.1.0-TODO-324c rule in the dispersion's natural scale. The coefficients are the boundary MLE; needs a
    truncated Poisson objective (or the NB functor's limit) in the kernel. Would apply to negbin and hurdle NB
    through `accept_negbin_poisson_boundary_convergence()`.
  - (c) Accept NA: such data report the HurdleNegBin fit as not converged; change the tests to data whose count part
    is overdispersed.
- **Recommendation (Claude):** (b), for consistency with the sigma -> 0 rule and with ZINB's exact-limit refit;
  (a) is a smaller change with an error of about 1e-4 SE.

<a id="DECISION-v1.1.0-TODO-323e"></a>
### DECISION-v1.1.0-TODO-323e: Calibration follow-ups: block the monthly campaign while one runs and keep their gate report-only (built), or otherwise?

- **TODO:** [v1.1.0-TODO-323](release_v1_1_0.md#todo-323): **Calibration study convergence audit: gate the bias rate, fit MSE and SE-ratio, and re-run the `slower` cells at more sample sizes.**
- **Context:** a follow-up (`calibration-study.yml` input `followup_of`) is a campaign directory of its own, a chain of
  waves in the `calibration-study` concurrency group. Two chains in one group can cancel each other's pending dispatch
  (GitHub keeps one pending run per group), so a follow-up and a campaign must not run at the same time.
- **Built (2026-12-15, Claude):** the follow-up id `<date>-fu-<parent sha8>` sorts as the newest campaign, so (1) it is
  not started while the newest campaign is `running` unless `force_new`; (2) while it runs, the 18th-of-month cron
  campaign is skipped by the one-campaign guard (and starts on the next manual or monthly dispatch after it ends; a
  skipped cron is not retried); (3) nightly's `resume-calibration` resumes a broken follow-up chain. A follow-up of an
  older campaign is allowed. Its gate is re-run on the combined statistics but never fails the run (no `Gate verdict`
  step): it has no confirmation stage, so a new flag at n = 2000-5000 would be "confirmation could not run". It never
  starts the comprehensive study.
- **Options:**
  - (a) As built.
  - (b) Let the cron campaign preempt: the follow-up is marked abandoned when a campaign starts. Keeps the monthly
    cadence; a long follow-up may never finish.
  - (c) Give follow-ups a confirmation stage (5,000 fresh replicates per flagged test at its size) so their gate is a
    verdict. Costly at n = 5000 (per-replicate cost 5-25x that at n = 1000).
- **Recommendation (Claude):** (a); revisit (c) once one follow-up has shown how many flags it raises.
- **Raised:** 2026-12-15 by Claude (owner request 2026-12-15).

<a id="DECISION-v1.1.0-TODO-323d"></a>
### DECISION-v1.1.0-TODO-323d: Calibration follow-up: replicate rule, core-hour budget and cell priority (significance-first, 2,000 core-hours, as built)?

- **TODO:** [v1.1.0-TODO-323](release_v1_1_0.md#todo-323): **Calibration study convergence audit: gate the bias rate, fit MSE and SE-ratio, and re-run the `slower` cells at more sample sizes.**
- **Context:** campaign 2026-11-15-e36c7710 has 6,918 `slower` cell-metrics (size 1,948, coverage 4,731, bias 239);
  3,996 are null cells of size / coverage / bias (power cells have no true estimand at new sizes). Re-running all 697
  (class x design) units at n = 100, 400, 2000, 5000 is estimated at 15,200 single-core hours (about 4,560 shard-hours,
  roughly 12 days of the 16 free runner slots) with significance-first replicate counts.
- **Built (2026-12-15, Claude):** replicates per (unit, n) = (z_0.975 + z_0.8)^2 var / gap^2, where gap is the difference
  at n between the unit's top cell's fitted slower curve and the registry's order (both anchored at its fitted error at
  the smallest n), clamped to [1,000, 5,000]; sizes above 300 single-core seconds per replicate dropped; units by priority
  until 2,000 core-hours (`--budget-core-hours`). Default priority `significance` (smallest LR p first): on e36c7710 it
  takes 224 units / 885 unit-sizes / 909,170 replicates, 2,000 core-hours = about 600 shard-hours (1,592 planned shards,
  about 2-2.5 days), but those cells mostly have an error that does not shrink at all (a_hat near 0), so they get the
  1,000-replicate minimum and more points mainly confirm a known failure.
- **Options:**
  - (a) As built (significance-first, 2,000 core-hours).
  - (b) `--priority borderline` (largest LR p first, the verdicts most likely to change): 67 units, 268 unit-sizes,
    972,619 replicates (median 3,700 per size) for the same 2,000 core-hours.
  - (c) No budget: every unit (about 15,000-18,000 core-hours).
  - (d) Different clamps (e.g. up to 9,999 replicates, the screening range).
- **Recommendation (Claude):** (b) for the first follow-up: the measurement problem is in the close calls, not in the
  cells that fail by a mile.
- **Raised:** 2026-12-15 by Claude (owner request 2026-12-15).

<a id="DECISION-v1.1.0-TODO-323c"></a>
### DECISION-v1.1.0-TODO-323c: Gate bias at the power effects too, or keep it reported only (built)?

- **TODO:** [v1.1.0-TODO-323](release_v1_1_0.md#todo-323): **Calibration study convergence audit: gate the bias rate, fit MSE and SE-ratio, and re-run the `slower` cells at more sample sizes.**
- **Context:** power-effect bias is measured against `estimand_true` from `calibrate_study_truths.R`, a Monte Carlo
  estimate (mc_sd about 0.016 in the truth table) that is larger than an O(1/n) bias at n = 1000, and KK classes have no
  truth at all. A gate there would partly test the truth's own error.
- **Options:** (a) report only, `bias_sd_large_n` flag (built); (b) gate with the same tolerance, after recomputing the
  truths with mc_sd well below the n = 1000 tolerance (about 0.15 SD of the estimate); (c) gate now.
- **Recommendation (Claude):** (a) until the truths are tightened, then (b).
- **Raised:** 2026-12-15 by Claude (owner request 2026-12-15).

<a id="DECISION-v1.1.0-TODO-323b"></a>
### DECISION-v1.1.0-TODO-323b: Bias gate tolerance: derived from the size level (built), a fixed 0.1 SD, or the rate check alone?

- **TODO:** [v1.1.0-TODO-323](release_v1_1_0.md#todo-323): **Calibration study convergence audit: gate the bias rate, fit MSE and SE-ratio, and re-run the `slower` cells at more sample sizes.**
- **Context:** the owner asked for a rate-derived tolerance on |bias| consistent with the size / coverage levels.
- **Built (2026-12-15, Claude):** tolerance on |bias| / SD = the standardized bias that alone pushes a two-sided 5% Wald
  test to the cell's size level, with size order 2b - 1 for bias order b (a bias O(n^-b) is O(n^(1/2 - b)) in SD units and
  its size excess is about z phi(z) delta^2). For b = 1: 0.65 SD at n_eff <= 50, 0.33 at 200, 0.15 at 1000; 0 for an
  estimator unbiased by construction; 0 at the largest n for a `slower` bias verdict. Looser than the existing report-only
  flag (0.1 SD at the largest n).
- **Options:**
  - (a) As built.
  - (b) A fixed 0.1 SD at every n (stricter at small n: would fail many n = 50 MLE cells whose bias is expected).
  - (c) Gate only through the rate check (tolerance 0 at the largest n for `slower` cells; no test elsewhere).
- **Evidence:** e36c7710 re-gated with each rule: see the Amendment in `calibration_convergence_slopes.md`.
- **Recommendation (Claude):** (a): one rule for size and bias, and the bias it allows costs at most the size slack
  already allowed.
- **Raised:** 2026-12-15 by Claude (owner request 2026-12-15).

<a id="DECISION-v1.1.0-TODO-323a"></a>
### DECISION-v1.1.0-TODO-323a: Gate the MSE and SE-ratio convergence verdicts, or keep them reported only (built)?

- **TODO:** [v1.1.0-TODO-323](release_v1_1_0.md#todo-323): **Calibration study convergence audit: gate the bias rate, fit MSE and SE-ratio, and re-run the `slower` cells at more sample sizes.**
- **Context:** the owner asked for the MSE and SE-ratio fits and their expected orders; gating them was not asked.
  Every MSE / SE-ratio expectation is "assumed_default" except the quantile-regression (2/3) and design-mismatch (0)
  SE-ratio overrides and the unknowns. MSE is measured very precisely (relative SE about 4.5% at 1,000 replicates), so its
  power-law fit also picks up second-order terms (MSE = s^2/n (1 + c/n)): a `slower` MSE verdict may mean the
  higher-order term, not a defect. The SE-ratio has no data until a campaign with the new shard columns runs.
- **Options:** (a) report only (built); (b) gate the SE-ratio through a rate check (a `slower` verdict with a significant
  excess at the largest n fails); (c) gate both.
- **Recommendation (Claude):** (a) for now; reconsider (b) after the first campaign with SE columns.
- **Raised:** 2026-12-15 by Claude (owner request 2026-12-15).

<a id="DECISION-v1.1.0-TODO-319"></a>
### DECISION-v1.1.0-TODO-319: `optimization_alg` on the classes that ignore it: wire it up, reject it, warn, or document?

- **TODO:** [v1.1.0-TODO-319](release_v1_1_0.md): **Make `optimization_alg` mean what it says on every class**
- **Context:** The 2026-12-14 optimizer audit (`../audits/inference_optimizer_audit.md`) found the option takes effect on only 24 of the 59 iterative
  classes, and on 3 more only on some paths. The 28 others accept and store it through the public
  `$set_optimization_alg()` setter (several also in the constructor), then ignore it. The setter still clears the
  cache and changes the unified-API state key, so results look recomputed when nothing changed. About 12 entries in
  `get_optimization_dispatch_policy()` (`R/EDI/R/globals.R`) never take effect: the five `irls` entries (Poisson,
  QuasiPoisson, RobustPoisson, FractionalLogit, PropGComp), IncidModifiedPoisson, KKCondPoissonOneLik, and the six
  ordinal `lbfgs` entries, which only match the kernel default by coincidence. So the `tune_EDI_for_this_machine`
  optimizer axis measures nothing on those classes. Also, `"newton_raphson"` means IRLS in the logistic and probit
  kernels, and Newton with an L-BFGS fallback in `optimize_fixed_likelihood()`.
  Already fixed: `InferenceSurvivalStratCoxPHRegr` (it reported L-BFGS while running Newton) and
  `InferenceCountKKGLMM` (it accepted `"irls"`, which its kernel rejects, so every fit was NA).
- **Options:**
  - (a) Wire it through wherever the kernel supports both algorithms (e.g. the ordinal KKCLMM classes, stereotype,
    KKCondAdjCat, CoxPH, DepCens, KKWeibullMarginal, ZOIB, HurdleNegBin point fit, Loggamma point fit), and make
    the setter error on classes whose solver has no choice (IRLS-only Poisson/logit kernels, GEE, Newton-only
    KKCondPoisson).
  - (b) Error on any non-default value on classes that ignore it; no new wiring.
  - (c) Warn instead of error.
  - (d) Document per class which values have an effect; change nothing.
  In every option, delete the dead policy entries, or make the base constructor apply the policy so they take effect.
- **Recommendation (Claude):** (a): an option that is accepted and then ignored is a silent bug.
- **Raised:** 2026-12-14 by Claude (optimizer audit).

<a id="DECISION-v1.1.0-TODO-318c"></a>
### DECISION-v1.1.0-TODO-318c: KK hurdle-Poisson: what should `use_rcpp = FALSE` do?

- **TODO:** [v1.1.0-TODO-318](release_v1_1_0.md): **Native C++ kernel for the `InferenceCountKKHurdlePoissonOneLik` fit**
- **Context:** The argument is documented as "use glmmTMB", but it only checks that glmmTMB is installed; every fit
  uses the same EDI likelihood either way. This predates the port. The combined likelihood (truncated-Poisson GLMM
  on pairs plus Poisson on the reservoir) is not one standard glmmTMB model.
- **Options:**
  - (a) Implement a glmmTMB path (separate fits, or a custom joint fit), as the other KK GLMM classes have.
  - (b) Document that the argument has no effect on this class and deprecate it here.
  - (c) Remove it from this class's constructor (a breaking change for callers who pass it).
- **Recommendation (Claude):** (b): there is no glmmTMB model for this likelihood, so (a) would fit a different
  model.
- **Raised:** 2026-12-14 by Claude (the port agent's report).

<a id="DECISION-v1.1.0-TODO-318b"></a>
### DECISION-v1.1.0-TODO-318b: KK hurdle-Poisson: add a guard for separated / flat matched likelihoods that the count guards miss?

- **TODO:** [v1.1.0-TODO-318](release_v1_1_0.md): **Native C++ kernel for the `InferenceCountKKHurdlePoissonOneLik` fit**
- **Context:** On KK21, n = 50, sparse counts with covariates (seed 1), there are 7 positive matched counts and
  p = 4, and the likelihood is flat in 2 directions. The class's existing guards don't catch it: the old `optim` fit
  gave -19.7 and the new one -84 or -44 (L-BFGS / Newton). This predates the port. The new kernel's
  `min_eigenvalue_information` is about 1e-14 there.
- **Options:**
  - (a) Compose `SolverDiagnostics` on this class (v1.1.0-TODO-3 rollout) with a policy that rejects a near-singular
    information matrix and a treatment-coefficient cap; the fit becomes nonestimable with a `<prefix>_<code>`
    reason. Note that the information is (p+1)x(p+1) while `b` has p entries, so the policy needs
    `check_information_dimension = FALSE` or a `reduce_information` hook.
  - (b) An ad hoc guard in the class (minimum positive matched counts per parameter, or a coefficient cap).
  - (c) Leave as is.
- **Recommendation (Claude):** (a); it is the planned rollout and needs no class-specific rule.
- **Raised:** 2026-12-14 by Claude (the port agent's report).

<a id="DECISION-v1.1.0-TODO-318a"></a>
### DECISION-v1.1.0-TODO-318a: KK hurdle-Poisson native kernel: keep the shared log-sigma barrier at the sigma -> 0 boundary, or fit the sigma = 0 limit exactly?

- **TODO:** [v1.1.0-TODO-318](release_v1_1_0.md): **Native C++ kernel for the `InferenceCountKKHurdlePoissonOneLik` fit**
- **Context:** The new kernel `fast_kk_combined_hurdle_poisson_cpp` (`R/EDI/src/fast_hurdle_poisson_glmm.cpp`) uses
  the soft log-sigma barrier of the sibling GLMM kernels while optimizing. The barrier is removed from the reported
  likelihood, score and information. When the random-intercept variance goes to 0, the fit stops at the barrier
  (log sigma about -5), while an unbarriered `optim` drifts to about -8.
- **Evidence:** On 32 boundary fixtures, against a tightly converged `optim` (reltol 1e-15): coefficients within
  4.4e-5, negative log-likelihood at most 4.8e-4 higher. Against the old default `optim`: p-values within 6e-4.
- **Options:**
  - (a) Keep the shared barrier (as built). Consistent with the sibling GLMM kernels; leaves a small likelihood gap
    on boundary fits.
  - (b) Treat the boundary specially: detect sigma -> 0 and refit the sigma = 0 limit (the plain combined
    truncated-Poisson + Poisson model) exactly.
- **Recommendation (Claude):** (a) for now: the gap is far below the sampling error. Revisit if the classifier
  (v1.1.0-TODO-3) starts flagging boundary fits on this class.
- **Raised:** 2026-12-14 by Claude (the port agent's report).

<a id="DECISION-v1.1.0-TODO-317"></a>
### DECISION-v1.1.0-TODO-317: MM robust regression: should every resampling draw run the full S-estimator search?

- **TODO:** [v1.1.0-TODO-317](release_v1_1_0.md): **C++ `method = "MM"` robust regression is now a real MM-estimator**
- **Context:** The C++ `"MM"` in `fast_robust_regression_cpp` used to be bisquare IRLS started from least squares, with the
  scale fixed at the MAD of the starting residuals. It had no S-estimator start, so it was not high-breakdown, and it
  gave a different estimator from `MASS::rlm(method = "MM")`, the `use_rcpp = FALSE` path. It now runs a
  deterministic fast-S search (Salibian-Barrera & Yohai 2006): bisquare rho, breakdown 0.5, 500 elemental starts from
  a fixed internal splitmix64 stream (R's RNG is untouched and results don't depend on thread count), and 2 refinement
  steps each. The 5 best are fully refined, then bisquare IRLS runs at c = 4.685 with the S scale fixed. This is in
  commit f0bc7378. `"MM"` is the default `method` of `InferenceContinRobustRegr` and
  `InferenceContinKKRobustRegrOneLik`.
- **Evidence:** Coefficients match `MASS::rlm(method = "MM")` within 2e-7 to 3e-5 in 17 of 18 fixtures. In the 18th
  (clean data, n = 50, p = 10) EDI found the lower S minimum. Scale matches to 3e-5, SE to 1e-6. With 30% bad
  leverage points (true slope 2), the old path gave -1.94 and the new one 2.014 (rlm: 2.014). Cost of one cold fit:
  0.014-0.24 ms before, 1.3-38 ms now; rlm takes 5-60 ms. The 400-draw rand-bootstrap kernel (n = 200, p = 4)
  went from 0.025 s to 3.1 s, and a CI inversion repeats those draws for each delta.
- **Options:**
  - (a) Keep it exact (as built): every draw runs the full search, so every draw computes the MM-estimator.
  - (b) Use fewer starts on resampling draws (e.g. 50, always including the warm start). Cheaper, but agreement with
    the full search has to be measured first.
  - (c) Let warm-started draws skip the search and refine only from the warm start. About 20x faster, but in a
    bootstrap test (n = 200, 20% leverage points) about 5% of draws stopped at a different local minimum. Their
    treatment estimates were off by up to 0.5 against a draw sd of 0.33, so this changes the estimator.
- **Recommendation (Claude):** (a). The old path was fast only because it skipped the step that makes it MM, and the
  new one is still faster than `MASS::rlm`.
- **Raised:** 2026-12-14 by Claude (the MM fix agent's report).

<a id="DECISION-v1.1.0-TODO-294au"></a>
### DECISION-v1.1.0-TODO-294au: ZINB robust score / LR at a boundary null fit: hold the pinned parameters, or no robust p-value?

- **TODO:** [v1.1.0-TODO-294](release_v1_1_0.md): **HC0-HC5 sandwich SEs for every applicable class**, plan
  `new_feature_plans/v1_1_0/hc_sandwich_standard_errors_all_classes.md` TODO-25 (robust likelihood tests).
- **Raised:** 2026-12-18 by Claude (the agent adding ZINB to the robust score / LR).
- **Context:** `InferenceCountZeroInflatedNegBin` now offers `edi_asymp(variance = "robust")` for the score and LR
  tests, with per-unit scores from `zinb_score_contributions_cpp()` at the null fit. A ZINB fit can stop at two
  boundaries: the zero-inflation-off boundary (`zero_inflation_at_boundary`, reduced model NB without zero
  inflation) and the Poisson boundary (`dispersion_at_poisson_boundary`, theta -> infinity, reduced model ZIP). The
  model-based tests already treat those parameters as pinned: `boundary_information()` replaces their rows and columns
  of the information by unit diagonal entries. As built, the robust tests do the same: the per-unit score columns of
  the pinned parameters are set to zero (the Poisson-limit scores for a reduced ZIP fit), and the HC1 factor
  n / (n - k) counts only the unpinned parameters. That is what the fit's own `sandwich_parts` do for the Wald HC0 /
  HC1 SEs (the pinned parameters leave `param_idx`), and what hurdle NegBin's robust tests do at its Poisson boundary.
  The zero-part separation ridge is a different case (DECISION-v1.1.0-TODO-294af): there the spec gives no per-unit
  scores, so the robust p-value is NA and falls back to the model-based one with a recorded reason. How often a
  boundary null fit occurs in the calibration cells was not measured.
- **Options:**
  - (a) Keep as built: pinned parameters are held at their boundary values in the robust tests, as in the
    model-based information and the Wald sandwich.
  - (b) No robust p-value at a boundary null fit: NA, so the result reports the model-based p-value with
    `variance_used = "model"` and the reason. Fewer robust results, but no robust variance that conditions on a
    boundary the data put the fit on.
- **Recommendation (Claude):** (a). It is the same rule the Wald HC sandwich and hurdle NegBin already use, so the
  robust tests and the robust SEs agree on which parameters are estimated.

<a id="DECISION-v1.1.0-TODO-294at"></a>
### DECISION-v1.1.0-TODO-294at: Cauchit and robust regression fail the tier-3 HC1 size gate: keep `"estimate"`, add a minimum-n rule, or try another SE?

- **TODO:** [v1.1.0-TODO-294](release_v1_1_0.md): **HC0-HC5 sandwich SEs for every applicable class**, plan
  `new_feature_plans/v1_1_0/hc_sandwich_standard_errors_all_classes.md` TODO-7, and
  [v1.1.0-TODO-289](release_v1_1_0.md) (`new_feature_plans/v1_1_0/studentized_randomization_test_weak_null.md` TODO-7d,
  whose rule asks for this decision when a class is oversized).
- **Raised:** 2026-12-16 by Claude (plan TODO-7 agent).
- **Context:** TODO-7d checks the weak-null size of the HC1-studentized randomization test on the tier-3 classes
  (studentized plan §2c, "Tier-3 HC1 size runs"; *spread* cells, n = 4 n_T, r = 39, alpha 0.05, gate 0.05 + 2 MC SE).
  Six classes pass. Two do not:
  - `InferenceOrdinalCauchitRegr` (ordinal *spread*): HC1 0.210 at n_T = 24 (400 data sets, MC SE 0.020), 0.146 at
    n_T = 48 (82, MC SE 0.039); class SE 0.36 / 0.38, raw 0.54 / 0.55. The sandwich more than halves the oversize but
    the test stays well above 0.05; heavy-tailed cauchit estimates on this cell are the likely cause (2026-12-01 saw
    the same raw 0.515).
  - `InferenceContinRobustRegr` (N(0, 9) vs N(0, 1), symmetric, so the location shift is 0): HC1 0.125 at n_T = 24
    (400, MC SE 0.017), 0.100 at n_T = 48 (90, MC SE 0.032; inside the gate, 0.114, but not clearly at 0.05); class SE
    0.44 / 0.49, raw 0.45 / 0.49. Its HC bread is still DECISION-v1.1.0-TODO-294aa's open question (signed psi').
  The plan's rule: an oversized class keeps `"estimate"` as its randomization default; the owner decides on a
  minimum-n rule.
- **Options:**
  - (a) Both keep `statistic = "estimate"` as the default (the plan's rule); `"studentized"` stays available per call
    with a help-page note that its weak-null size is not controlled at these sizes.
  - (b) A minimum-n rule: `"studentized"` by default only from a measured n_T (needs the n_T = 30 / 48 / 96 grid; for
    cauchit no tested size passes yet).
  - (c) Before deciding, rerun with a different SE: HC3-like leverage adjustments do not exist on tier 3; candidates
    are the jackknife SE per draw (expensive) or, for robust regression, the |psi'| bread of 294aa.
- **Recommendation (Claude):** (a) now, with (c) for robust regression once 294aa is ruled; revisit cauchit only if a
  later run at n_T >= 96 passes.

<a id="DECISION-v1.1.0-TODO-294as"></a>
### DECISION-v1.1.0-TODO-294as: `InferenceSuite` `se` row of a Wald request the class does not offer: keep the class's default SE, or refuse the row?

- **TODO:** [v1.1.0-TODO-294](release_v1_1_0.md): **HC0-HC5 sandwich SEs for every applicable class**, plan
  `new_feature_plans/v1_1_0/hc_sandwich_standard_errors_all_classes.md` TODO-9 (building
  [DECISION-v1.1.0-TODO-294x](COMPLETED_DECISIONS.md#DECISION-v1.1.0-TODO-294x)).
- **Raised:** 2026-12-16 by Claude (the agent building 294x).
- **Context:** 294x makes the suite's `se` row of a Wald request (a request whose spec is an `edi_wald()`, which
  includes the `"jackknife"` request `edi_wald(se = edi_jackknife())`) use that request's own `se`. When the class
  does not offer the request at all (a planning refusal, or both its p-value and CI sides skipped by the capability /
  registry checks, e.g. `"jackknife"` on `InferenceCountNegBin`), its p-value and CI rows are `refused` and there is no
  p-value or interval for the SE to agree with. Asking for the request's SE there makes the verb refuse, so the row
  would be `refused` too and the task would lose the SE it has always had. When the class offers the request but the
  verb refuses its `se` type (e.g. an HC type the class has no sandwich for), the `se` row is refused alongside the
  p-value and CI under either option.
- **Built (option (a)):** a request the class does not offer keeps `compute_se(procedure = edi_wald())`, the class's
  default SE, as before (`run_all_inference_request_offered()` in `R/EDI/R/inference_suite.R`); the existing test
  `test-suite-unsupported-procedure-message.R` (a finite `se` on that row) stays as it was.
- **Options:**
  - (a) As built: default SE on the `se` row of a request the class does not offer.
  - (b) Refuse the `se` row with the request's reason, like its p-value and CI rows (the `se` value of such a task is
    then `NA`; `test-suite-unsupported-procedure-message.R` would change).
- **Recommendation (Claude):** (a): the task keeps its estimate and SE, as a class with no applicable request does
  (`request = NA`), and nothing in the row disagrees.

<a id="DECISION-v1.1.0-TODO-294aq"></a>
### DECISION-v1.1.0-TODO-294aq: Random-effects cluster sandwich: is n in CR1's (n - 1) / (n - k) the fitted rows or the clusters?

- **TODO:** [v1.1.0-TODO-294](release_v1_1_0.md): **HC0-HC5 sandwich SEs for every applicable class**, plan
  `new_feature_plans/v1_1_0/hc_sandwich_standard_errors_all_classes.md` TODO-11 (tier-4 random-effects fits).
- **Raised:** 2026-12-16 by Claude (plan TODO-11 agent).
- **Context:** a GLMM / CLMM / frailty marginal likelihood has one score per cluster (KK pair or reservoir subject),
  not per row, so the plan TODO-22 exports return G cluster scores. EDI's CR1 is G / (G - 1) (n - 1) / (n - k)
  (`sandwich::vcovCL(type = "HC1")`, clubSandwich "CR1S"), with n the sample size. Fed G cluster rows, the engine
  would read n = G and give G / (G - k); merDeriv + `sandwich::vcovCL(type = "HC1")` on a `glmerMod` gives the same,
  since its `estfun` has one row per cluster. The other tier-4 classes (plan TODO-6, e.g. the KK hurdle Poisson,
  whose likelihood is a GLMM too) count n over the rows in the likelihood. On the 60-unit KK smoke designs (about 35
  clusters, k = 5 to 7) the two choices differ by about 3 to 5% in the CR1 SE. CR0a and CR0b are the same either way.
- **Built (option (a)):** n = the data rows the likelihood is fitted on (subjects; for the clogit + GLMM, discordant
  pair rows plus concordant / reservoir rows), k = the parameters in the sandwich (the variance component counted
  unless held at its boundary). Done by laying the G cluster scores on n rows (`edi_wald_random_effect_parts()`).
  The Gaussian LMM's GLS sandwich has per-row pieces anyway, and its CR1 is clubSandwich's "CR1S" on `lmer` (n rows,
  k fixed effects).
- **Options:**
  - (a) As built: n = fitted rows, consistent with the other tier-4 classes and with the plan's CR1 definition.
  - (b) n = G: the cluster is the unit of the marginal likelihood; matches `vcovCL(HC1)` on merDeriv scores; a larger
    correction (G / (G - k)) when G is small.
- **Recommendation (Claude):** (a): the same CR1 for every KK class, and the small-G correction is the t(G - 1)
  reference's job.

<a id="DECISION-v1.1.0-TODO-294ap"></a>
### DECISION-v1.1.0-TODO-294ap: Cox / stratified Cox: make the robust score / LR the `variance = "auto"` default although it was not better than the model-based tests?

- **TODO:** [v1.1.0-TODO-294](release_v1_1_0.md): **HC0-HC5 sandwich SEs for every applicable class**, plan
  `new_feature_plans/v1_1_0/hc_sandwich_standard_errors_all_classes.md` TODO-25 (robust likelihood tests by default,
  DECISION-v1.1.0-TODO-294d).
- **Raised:** 2026-12-16 by Claude (plan TODO-25 agent).
- **Context:** DECISION-v1.1.0-TODO-294d: `edi_asymp(variance = "auto")` resolves to `"robust"` per class and test
  once the robust test passes the small-n calibration gate. The robust score / LR of `InferenceSurvivalCoxPHRegr` and
  `InferenceSurvivalStratCoxPHRegr` use the Breslow (Lin-Wei 1989) score residuals at the null fit. Both passed the
  gate (the calibration study's level: 0.10 at n = 50, 0.0625 at n = 200, one-sided Clopper-Pearson), so step B set
  both to `"robust"` like every other tier-3 class.
- **Evidence** (`R/dev_tests/calibration/robust_likelihood_variance_calibration.R`, 2026-12-16; calibration-study
  survival DGP: Weibull proportional hazards with exponential censoring, DesignFixedBernoulli, about 1670 replicates
  per cell, MC SE about 0.005), null size model / robust:
  | class, test | n = 50 `~1` | n = 50 `~.` | n = 200 `~1` | n = 200 `~.` |
  |---|---|---|---|---|
  | CoxPH score | 0.042 / 0.054 | 0.079 / 0.075 | 0.048 / 0.049 | 0.056 / 0.063 |
  | CoxPH LR | 0.042 / 0.051 | 0.078 / 0.069 | 0.048 / 0.049 | 0.053 / 0.062 |
  | StratCoxPH score | 0.042 / 0.054 | 0.064 / 0.076 | 0.048 / 0.049 | 0.051 / 0.059 |
  | StratCoxPH LR | 0.042 / 0.051 | 0.065 / 0.077 | 0.048 / 0.049 | 0.050 / 0.060 |
  Unlike the other classes (where the robust tests cut the model-based oversize, e.g. ZIP `~1` 0.15-0.18 to
  0.04-0.05), the Cox model is correctly specified on these data even with `~1` (a PH model with omitted covariates is
  not PH, but the misspecification is mild here), and the Lin-Wei sandwich is a bit anticonservative in small samples.
  The harness gave the stratified class no strata, so it is the unstratified fit; stratified data were not checked.
- **Options:**
  - (a) As built: `"robust"` for both tests on both classes (the rule of DECISION-v1.1.0-TODO-294d applied
    mechanically; model-based numbers with `edi_asymp(variance = "model")`).
  - (b) Keep `"model"` as the Cox classes' default (registry `likelihood_variance_default`, reason "robust not better
    than model in calibration"), robust per call.
  - (c) (a) now, and add a stratified / heavier-misspecification Cox scenario to the next calibration campaign before
    the release.
- **Recommendation (Claude):** (c): the rule is met and omitted covariates make Cox misspecified in general (the
  point of DECISION-v1.1.0-TODO-294d); the excess at n = 200 `~.` (about 0.01) is within the gate.

<a id="DECISION-v1.1.0-TODO-294an"></a>
### DECISION-v1.1.0-TODO-294an: Tier-3 classes whose own SE is already a sandwich (hurdle Poisson / ZIP count-block HC0, robust regression's M-estimator SE): default HC1 (built, the tier rule) or keep their own SE?

- **TODO:** [v1.1.0-TODO-294](release_v1_1_0.md): **HC0-HC5 sandwich SEs for every applicable class**, plan
  `../new_feature_plans/v1_1_0/hc_sandwich_standard_errors_all_classes.md` TODO-5 (tier 3) and TODO-10 (the default
  rollout).
- **Context:** DECISION-v1.1.0-TODO-294 makes HC1 the tier-3 default (CR1 + t(G - 1) on clusters) and keeps "classes
  with their own robust SE" (its examples: `nid`, Neyman, DeLong / Brunner-Munzel, the pair jackknife, KM). Three
  tier-3 classes already report a sandwich of their own:
  - `InferenceCountHurdlePoisson` and `InferenceCountZeroInflatedPoisson`: an HC0 score sandwich (count block for the
    hurdle, full for ZIP) with a model-based fallback. On the TODO-5 smoke data the new full-parameter
    `edi_wald(se = "HC0")` equals their own SE (block-diagonal bread for the hurdle), so the flip changes them only by
    HC1's n / (n - k) (k counts the zero part: 0.524 -> 0.552 at n = 80, k = 8) and drops the model-based fallback;
  - `InferenceContinRobustRegr`: its own M-estimator SE (`robust_se_current` "m_estimator") is not the score sandwich
    `edi_wald(se = "HC0")` builds (0.243 vs 0.235 HC0 / 0.241 HC1 on the smoke data).
  The tier-2 precedent flipped the HC0-type classes (`InferenceIncidModifiedPoisson`, `InferenceCountRobustPoisson`,
  the delta-HC0 G-computation classes) to HC2, i.e. treated an HC-family own SE as "not its own robust SE".
- **Options:**
  - (a) As built (step B of TODO-5): HC1 (CR1 on clusters) for all 20 tier-3 classes, following the tier-2 precedent;
    the old SEs stay reachable as `edi_wald(se = "class_default")`.
  - (b) Keep the own SE as the default for hurdle Poisson, ZIP and robust regression (`se_type_default` =
    `robust_se_current`, which `edi_unified_wald_auto_se()` resolves to `"class_default"`); HC1 / CR1 per call.
  - (c) (a) for hurdle Poisson / ZIP (their own SE is the HC0 of the same scores), (b) for robust regression (its own
    SE is a different estimator).
- **Recommendation (Claude):** (a): one rule per tier, as tier 2 did, and the small-sample factor HC1 adds is what the
  ruling asked for over HC0.
- **Raised:** 2026-12-16 by Claude (plan TODO-5 agent).

<a id="DECISION-v1.1.0-TODO-294am"></a>
### DECISION-v1.1.0-TODO-294am: Random-effect cluster sandwich: when is the variance-component row dropped?

- **TODO:** [v1.1.0-TODO-294](release_v1_1_0.md): **HC0-HC5 sandwich SEs for every applicable class**, plan
  `new_feature_plans/v1_1_0/hc_sandwich_standard_errors_all_classes.md` TODO-22 (per-cluster scores of the
  random-effect fits; used by TODO-11).
- **Raised:** 2026-12-16 by Claude (plan TODO-22 agent).
- **Context:** the plan says to drop the variance component's score row and column "when sigma-hat is at the
  boundary", so the sandwich becomes CR0 / CR1 on the fixed-effects fit, but no threshold was set. The kernels
  disagree on where their boundary is: the GH GLMMs carry a soft penalty beyond |log sigma| = 5 (their
  `variance_boundary_hit` flag uses 5); the ordinal GLMM, clogit + GLMM and Weibull frailty clamp at
  `max_abs_log_sigma` (8) with no penalty; the LMM has neither; the Clayton fit clamps log theta at 6 and leaves the
  lower end open (fits reach log theta -12). Near sigma = 0 the log-sigma score and information tend to 0, so the
  full information is close to singular well before any clamp.
- **Built (option (a)):** every `*_cluster_sandwich_parts_cpp()` export (`glmm_cluster_sandwich_parts.h`) drops the
  last parameter (log sigma, log sigma_u, log sigma_b, log theta) when |log sigma| >= 5 (Clayton: log theta <= -5 or
  >= 6), reported as `sigma_fixed = TRUE`, `sigma_fixed_reason = "boundary"`; otherwise, if the full information is
  not positive definite, it drops the row too (`"information_not_positive_definite"`), as the KK hurdle class's
  `kk_glmm_cluster_sandwich_parts_cpp()` already does.
- **Options:**
  - (a) As built: one threshold, |log sigma| >= 5 (sigma <= 0.0067 or >= 148 on the log-sigma scale), plus the
    not-positive-definite fallback. Consistent across families and with the GH kernels' existing flag.
  - (b) Drop only when the full information is not positive definite. Keeps the row on fits at sigma ~ 1e-3 whose
    information is barely positive definite, where the log-sigma score row is ~0 and adds noise to the bread.
  - (c) Use each kernel's own boundary signal (the penalty flag, the clamp, or the DECISION-v1.1.0-TODO-324c
    boundary certification's `at_bound`). Follows the fit exactly, but the kernels' rules differ, so the same data
    could keep the row under one family and drop it under another.
- **Recommendation (Claude):** (a).

<a id="DECISION-v1.1.0-TODO-294ak"></a>
### DECISION-v1.1.0-TODO-294ak: KK conditional-Poisson and KK hurdle-Poisson: does the tier-4 default flip (CR1 + t(G - 1)) replace their max(model SE, pair-jackknife CR3) floor?

- **TODO:** [v1.1.0-TODO-294](release_v1_1_0.md): **HC0-HC5 sandwich SEs for every applicable class**, plan
  `new_feature_plans/v1_1_0/hc_sandwich_standard_errors_all_classes.md` TODO-6 (tier 4) and TODO-10 (the default rollout).
- **Context:** `InferenceCountKKCondPoissonOneLik` and `InferenceCountKKHurdlePoissonOneLik` report max(model SE, the
  one-step delete-one-pair jackknife SE) (`.inflate_kk_onelik_standard_error_with_jackknife()`, the CR3-type floor of
  DECISION-v1.2.0-TODO-269b). Plan TODO-6 gives them CR0 / CR1 (no hat matrix). TODO-10's rollout rule (DECISION-v1.1.0-TODO-294,
  tier 4 without H_gg blocks: CR1 with t(G - 1)) switches their `edi_wald()` default to CR1 in the change that ships the
  type, which drops the floor: on the 60-unit smoke fixture CR1 was 0.251 vs the class's 0.250 (conditional Poisson) and
  0.337 vs 0.333 (hurdle), i.e. about the same size, with the t(G - 1) reference instead of the normal.
- **Options:**
  - (a) As built (step B of TODO-6): the default is CR1 + t(G - 1) on KK designs; the floor stays reachable as
    `edi_wald(se = "class_default")`.
  - (b) Keep their own SE (the floor) as the default (cr_type_default NA); CR0 / CR1 per call only.
- **Recommendation (Claude):** (a): it is the rule TODO-10 applies to every tier-4 class; the size evidence that led to
  the floor (269b) was for the normal reference, and t(G - 1) is the small-G correction the ruling chose instead.
- **Raised:** 2026-12-16 by Claude (plan TODO-6 agent).

<a id="DECISION-v1.1.0-TODO-294aj"></a>
### DECISION-v1.1.0-TODO-294aj: KK robust regression's bootstrap-weighted refit: keep its OLS HC2 replicate SE, or use the M-estimator variance?

- **TODO:** [v1.1.0-TODO-294](release_v1_1_0.md), plan TODO-6 (TODO-19's note left the weighted path to TODO-6).
- **Context:** `InferenceContinKKRobustRegrOneLik$fit_weighted_combined()` (the Bayesian / nonparametric bootstrap
  replicate refit) computes the replicate's SE with `ols_hc2_post_fit_cpp()` on the sqrt-weight-scaled stacked rows,
  while the class's own (unweighted) SE is the M-estimator variance of the C++ robust fit (its `ssq_b_j`). Only the
  studentized resampling types read the replicate SE. Plan TODO-6 is `edi_wald(se = )` only; the `se =` argument of the
  resampling specs (which would pick the replicate's sandwich type) is plan TODO-7's, so TODO-6 left the path as it is.
- **Options:**
  - (a) As built: leave it; TODO-7 decides the per-replicate sandwich of the resampling specs.
  - (b) Switch the replicate SE to the weighted fit's M-estimator variance (`fit_cpp$ssq_b_j`), so the class's own
    studentized replicates use the same SE as its own Wald (changes the class-default studentized bootstrap numbers).
- **Recommendation (Claude):** (b), in TODO-7's change: the replicate's SE should be the same estimator as the observed
  one for a studentized pivot.
- **Raised:** 2026-12-16 by Claude (plan TODO-6 agent).

<a id="DECISION-v1.1.0-TODO-294ai"></a>
### DECISION-v1.1.0-TODO-294ai: Tier-4 cluster classes: CR types only (built), or also `se = "classical"`?

- **TODO:** [v1.1.0-TODO-294](release_v1_1_0.md), plan TODO-6.
- **Context:** tiers 1-2 offer `"classical"` (the model-based SE) next to the HC / CR types. The tier-4 classes
  (registry `sandwich_fit = "cluster"`) are built with the CR types only: their `sandwich_parts` bread is an inverse
  information for most fits (GEE naive, Poisson / logistic working fits, conditional likelihoods, Weibull, Cox), but not
  for the M-estimator (robust regression's bread is not a variance), and for the G-computation classes the model-based
  delta method would need its own rule (DECISION-v1.1.0-TODO-294k's analogue).
- **Options:**
  - (a) As built: CR types only; the model-based SE is reachable where the class reports it as its own SE
    (`"class_default"`, e.g. the stratified Cox and the conditional logits).
  - (b) Offer `"classical"` = gᵀ bread g on every tier-4 class whose bread is an inverse information (a parts flag), with
    the normal reference.
- **Recommendation (Claude):** (a) for v1.1.0: no consumer needs it and it adds per-class semantics to check.
- **Raised:** 2026-12-16 by Claude (plan TODO-6 agent).

<a id="DECISION-v1.1.0-TODO-294ah"></a>
### DECISION-v1.1.0-TODO-294ah: Tier-4 fits on differenced or per-unit rows: count G over the units in the likelihood (built), or over every KK unit?

- **TODO:** [v1.1.0-TODO-294](release_v1_1_0.md), plan TODO-6.
- **Context:** five tier-4 classes fit rows that are not the design's subjects: the KK conditional logit (one difference
  row per discordant pair plus reservoir rows), the KK conditional adjacent-category logit (discordant pair x cut rows),
  the KK conditional Poisson (one binomial row per pair with n_k > 0 plus reservoir rows), the KK hurdle Poisson (pairs with
  positive matched counts plus reservoir rows) and the KK robust regression (pair differences plus reservoir rows). Pairs
  that carry no information (concordant, n_k = 0, no positive count) have a zero score. As built, the clusters are the
  units that enter the likelihood, so CR1's G / (G - 1) (n - 1) / (n - k), the t(G - 1) reference and the
  Bell-McCaffrey df count only those (what `clubSandwich` / `sandwich::vcovCL` give on a `glm()` of the same rows); n
  in CR1 is then the number of those units. The classes' own pair-jackknife / CR3 floor
  (DECISION-v1.2.0-TODO-269b) counts every KK unit, zero-information pairs included. CR0a is the same either way.
- **Options:**
  - (a) As built: G = units in the likelihood.
  - (b) G = every KK unit (pairs + reservoir subjects), zero rows for the others (larger G, smaller CR1 factor, more df).
- **Recommendation (Claude):** (a): it matches the reference packages on the fitted rows and does not let
  uninformative pairs shrink the small-sample corrections.
- **Raised:** 2026-12-16 by Claude (plan TODO-6 agent).

<a id="DECISION-v1.1.0-TODO-294af"></a>
### DECISION-v1.1.0-TODO-294af: ZINB HC0 / HC1 on a separated zero part or a singular information: no sandwich, or a ridge-limit / pseudo-inverse one?

- **TODO:** [v1.1.0-TODO-294](release_v1_1_0.md): **HC0-HC5 sandwich SEs for every applicable class**, plan
  `new_feature_plans/v1_1_0/hc_sandwich_standard_errors_all_classes.md`, TODO-17 (tier-3 C++ scores and bread, done
  2026-12-16) feeding TODO-5 (HC0 / HC1 for `InferenceCountZeroInflatedNegBin`).
- **Context:** `fast_zinb_cpp()$sandwich_parts` returns per-unit scores and the bread (the block of `vcov` over the
  parameters it covers) whenever `vcov` is the inverse observed information, including the Poisson boundary (reduced
  ZIP fit: scores of the ZIP limit, log theta dropped) and the zero-inflation boundary (zero part dropped). In two
  cases `vcov` is not that inverse, and the parts are returned as `available = FALSE` with a `reason`:
  - the zero part on a separation ridge (DECISION-v1.1.0-TODO-326b): `vcov` holds only the count block of the
    ridge-limit covariance; an M-estimator sandwich there would need the scores of the limit likelihood l* in
    (beta, alpha, log theta), alpha the zero-part directions still identified (the embedding
    `fast_zinb_ridge_limit_cpp()` already uses for the score / LR tests);
  - a singular information (`covariance_type = "pseudo_inverse_identified_coordinates"`).
- **Options:**
  - (a) As built: no sandwich in these two cases; TODO-5 falls back to the model-based SE for that fit and records
    the reason (never silently).
  - (b) Ridge case: build the sandwich from the ridge-limit fit's per-unit scores and information (new C++ in
    `fast_zinb.cpp`, per-unit version of the l* score), mapped to the count block; singular case stays as (a).
  - (c) Pseudo-inverse sandwich bread B⁺ (S'S) B⁺ on the identified coordinates in both cases.
- **Evidence:** the ordinary, weighted and boundary paths are tested in
  `tests/testthat/test-likelihood-fits-sandwich-parts-scores-and-bread.R` (scores = numDeriv per-unit gradients,
  bread = `vcov` and the inverse numDeriv Hessian). No measurement yet of how often the ridge case occurs in the
  calibration cells for `~1` / `~.`.
- **Recommendation (Claude):** (a) for v1.1.0; revisit (b) if the calibration campaign shows ridge fits are common
  in the cells where the robust SE is the default.
- **Raised:** 2026-12-16 by Claude (v1.1.0-TODO-294 plan TODO-17 agent).
- **Evidence 2026-12-23 (Claude, [v1.1.0-TODO-338](release_v1_1_0.md#todo-338)):** the missing sandwich is common at small n.
  The robust score p-value equals the model-based one in 33% and 41% of replicates in two `~1` cells and 53% for `~.` at
  n = 50, and in 11-25% at n = 200. This counts ridge and singular cases together. At n = 50 the size on those fits is 0.13-0.21, so
  they are what keeps ZINB's robust tests from passing the gate. This now favours (b) over (a). The owner's ruling on
  DECISION-v1.1.0-TODO-338 (2026-12-23) waits for this one.

<a id="DECISION-v1.1.0-TODO-294ae"></a>
### DECISION-v1.1.0-TODO-294ae: Studentized bootstrap-randomization with a named sandwich `se` whose observed SE is NA: return NA (built) or fall back to the percentile test as the class's own SE does?

- **TODO:** [v1.1.0-TODO-294](release_v1_1_0.md): **HC0-HC5 sandwich SEs for every applicable class**, plan
  `../new_feature_plans/v1_1_0/hc_sandwich_standard_errors_all_classes.md` TODO-7 (the `se =` argument of the
  studentized resampling specs).
- **Context:** `compute_pval(procedure = edi_rand_bootstrap(type = "studentized"))` has always fallen back to the
  percentile p-value when the observed SE is missing or not positive (`inference_all_abstract_rand_bootstrap.R`, "SE
  unavailable: fall through to percentile"), silently. With a named sandwich type (`se = "HC3"` etc.) the observed SE
  can be NA (a leverage-one unit for HC2-HC5, a response constant within each arm), and falling back would answer a
  different question than the one asked. The interval (`compute_ci`) already returns NA in that case for every `se`.
- **Options:**
  - (a) As built: a named sandwich type returns NA with the classed NA warning (reason
    `rand_bootstrap_studentized_se_unavailable`); `se = "class_default"` keeps the 1.0.x fallback, so old numbers are
    unchanged.
  - (b) (a), and also make `se = "class_default"` return NA instead of falling back (behaviour change for the class's own
    SE; the p-value and the interval would then agree).
  - (c) Fall back to the percentile p-value for every `se` (consistent with 1.0.x, but a named SE type would be
    silently replaced).
- **Recommendation (agent, 2026-12-16):** (a) now; (b) is the cleaner rule ("If the user wants X, give X or NA", as
  DECISION-v1.0.7-TODO-234 ruled for the Wald SE), but it changes released numbers, so it is the owner's call.
- **Raised:** 2026-12-16 by the agent implementing plan TODO-7.

<a id="DECISION-v1.1.0-TODO-290j"></a>
### DECISION-v1.1.0-TODO-290j: `InferenceAdvisor`: selection settings inside `advisor_rule()` or as top-level constructor arguments?

- **TODO:** [v1.1.0-TODO-290](release_v1_1_0.md): **`InferenceAdvisor`.** Plan:
  `../new_feature_plans/v1_1_0/inference_advisor.md` (§2 constructor).
- **Context:** `alpha`, `candidates`, `size_target`, `size_power`, `coverage_target`, `ranking`, `summary_map`,
  `auc_levels`, `fallback` and `Nrep_power` decide the recommendation; the rest of the constructor says what data and
  design to use.
- **Options:**
  - (a) a separate `advisor_rule()` object (hashed into the provenance record as one unit; reusable across runs and
    printable on its own);
  - (b) all top-level arguments of `InferenceAdvisor$new()` (one call, no helper; the provenance hashes the arguments).
- **Recommendation (agent):** (a): it keeps the constructor short and makes "which rule chose this" one object in the
  output.
- **Raised:** 2026-12-01 by Claude while writing the canonical constructor.

<a id="DECISION-v1.1.0-TODO-290i"></a>
### DECISION-v1.1.0-TODO-290i: `InferenceAdvisor`: how many replicates for the power and coverage runs?

- **TODO:** [v1.1.0-TODO-290](release_v1_1_0.md): **`InferenceAdvisor`.** Plan:
  `../new_feature_plans/v1_1_0/inference_advisor.md` (§2 constructor).
- **Context:** size redraws are derived from the 0.07 / 80% target (DECISION-v1.1.0-TODO-290d), and the coverage gate
  uses the mirror target (coverage 0.93), so the coverage runs need about the same counts (~2,000 at K_ci = 30).
  Power has no gate; its precision only matters for ranking: the standard error of a power estimate is at most
  0.5 / sqrt(N) (0.016 at N = 1,000).
- **Options:**
  - (a) one count for power and coverage, derived from the coverage target (~2,000 at K_ci = 30);
  - (b) derive coverage as in (a), and a smaller fixed default for power-only cells (e.g. 1,000), user-settable;
  - (c) a single user-set `Nrep_power` with a warning when it cannot resolve the coverage target.
- **Recommendation (agent):** (a): the coverage runs and the power runs are the same simulated datasets (coverage reuses
  the power runs), so deriving one count from the coverage target costs nothing extra and gives power a standard error
  of about 0.011.
- **Raised:** 2026-12-01 by Claude while writing the canonical constructor.

<a id="DECISION-v1.1.0-TODO-290h"></a>
### DECISION-v1.1.0-TODO-290h: `InferenceAdvisor`: in what form does the user give the target effect(s)?

- **TODO:** [v1.1.0-TODO-290](release_v1_1_0.md): **`InferenceAdvisor`.** Plan:
  `../new_feature_plans/v1_1_0/inference_advisor.md` (§2 constructor).
- **Context:** power and coverage are computed at target effects; each class has its own parameter `delta_c`, converted
  from the generator's `betaT` by the potential-outcome-table fit (plan §5), and cross-class comparison uses a common
  marginal axis.
- **Options:**
  - (a) marginal axis only: risk difference (incidence), mean difference (continuous, count, proportion), RMST or
    median difference (survival), a common shift on the latent scale (ordinal);
  - (b) (a), or alternatively a class-scale value tied to one class (e.g. `effects = list(class = "InferenceIncidLogit",
    value = log(1.5))`), converted to the marginal axis and then to every other class's `delta_c`;
  - (c) the generator's `betaT` directly (simplest to implement, least interpretable).
- **Recommendation (agent):** (b): practitioners plan in either "10-point risk difference" or "odds ratio 1.5", and the
  conversion already exists for both directions.
- **Raised:** 2026-12-01 by Claude while writing the canonical constructor.

<a id="DECISION-v1.1.0-TODO-288d"></a>
### DECISION-v1.1.0-TODO-288d: Calibration stress campaign after the fallback removal: tier the replicates now, or finish v1.1.0-TODO-304 first?

- **TODO:** [v1.1.0-TODO-288](release_v1_1_0.md) (Calibration stress study). Follows
  [DECISION-v1.1.0-TODO-288c](COMPLETED_DECISIONS.md#DECISION-v1.1.0-TODO-288c) (d): cut the cost, re-measure, then tier.
- **Raised** 2026-12-06 by Claude, from the re-measure.
- **Context:** the geepack / glmmTMB fallbacks are removed (DECISION-v1.1.0-TODO-302 / -304, uncommitted source). The
  pilot cells they can change (10 KK GEE / GLMM classes on `DesignFixedBinaryMatch` and `DesignSeqOneByOneKK14`, 140
  units, 3 reps, same seeds) were rerun on 2026-12-06 against the edited source (`stress_step1_measure.R --edi-source
  R/EDI --only-classes ...`; output `$TMPDIR/stress_nofallback`).
- **Evidence:**
  - Those cells: 5,021 to 3,376 s per replicate (-33%). Timeouts 18 to 1. `InferenceCountPoissonKKGEE` 1,539 to 185
    s (14 timeouts to 0), `InferenceContinKKGLMM` 319 to 57, `InferenceIncidKKGEE` 109 to 3. `InferenceOrdinalKKGEE`
    (~1,850 s, 1 timeout: base BinaryMatch n10 rep2) and `InferenceCountKKGLMM` (~525 s) are unchanged: their rand
    cost is in the C++ refits, not a fallback.
  - Whole pilot, campaign class set (four hurdle / zero-inflated classes out, six suspend artifacts out, timeouts at 300
    s): 19,082 to 17,437 s per replicate (-9%). Scaled as in DECISION-v1.1.0-TODO-288c (450,000 core-hours for 26,200
    s): ~330,000 to ~300,000 core-hours at 10,000 reps. (The 16,000 s / 275,000 figure noted on 2026-12-06 used a
    different trim; this one is recomputed from the rows.)
  - Where the rest goes: `rand` 79%. By class: `InferenceSurvivalGLMMWeibullFrailtyLoggammaOneLik` 13%,
    `InferenceOrdinalKKGEE` 11%, ordinal KK CLMM family (logit / cloglog / cauchit / probit) 24%,
    `InferenceOrdinalStereotypeLogitRegr` 4%, `InferenceCountKKGLMM` 3%, `InferenceOrdinalKKGLMM` 3%. About half the
    remaining cost is the slow per-draw refits v1.1.0-TODO-304 still covers (Weibull frailty, ordinal KK).
  - Side effect on yield: `InferenceIncidKKGEE` NA estimates 10% to 30% of Wald rows; 27 of the 33 newly NA had a
    geepack estimate of |beta| > 30 (separation, now named), 4 had ~0 on degenerate data, 2 had |beta| 7-8.
- **Options:**
  - (a) Tier now with DECISION-v1.1.0-TODO-288c's (c): every cell at 1,000 reps, escalate to 10,000 only when the
    1,000-rep interval touches or excludes 0.05. Roughly 30,000 core-hours plus escalations (~60,000 if a tenth of
    cells escalate). Fix v1.1.0-TODO-304 in parallel; it lowers the bill whenever it lands.
  - (b) Tier now with 288c's (b): 10,000 reps on finite-sample cells, 1,000 on asymptotic ones. Saves little, since
    rand is 79% of the time: ~245,000 core-hours.
  - (c) Finish v1.1.0-TODO-304 first (bounded, warm-started per-draw refits for Weibull frailty and the ordinal KK
    classes), re-measure, then choose between (a) and (b). Up to roughly half of the remaining cost; delays the campaign.
  - (d) Shrink the grid (designs or scenarios) instead, per 288c's revisit-if.
- **Recommendation (Claude):** (a). Even after v1.1.0-TODO-304 the flat 10,000-rep campaign stays above ~150,000
  core-hours; only the sequential rule brings it into budget, and it does not need to wait for the speedups.

<a id="DECISION-v1.1.0-TODO-287"></a>
### DECISION-v1.1.0-TODO-287: Auto-merge routes: count all of `R/EDI/` and `python/` as package code, and send every `python/` change to the owner?

- **TODO:** [v1.1.0-TODO-287](release_v1_1_0.md): **Auto-merge rule by what the PR touches**
- **Context:** The TODO lists package code as `R/EDI/R/`, `src/`, `tests/`, `DESCRIPTION`, `NAMESPACE` and `man/`.
  Read literally, a PR that changes only `R/EDI/configure`, `src/Makevars` (inside `src/`, so covered), `inst/`,
  `vignettes/` or `python/src/` would count as "package code byte-identical" and merge with no CI.
  `scripts/agent_merge_route.py` (2026-12-18) uses the wider set instead: everything under `R/EDI/` and `python/`.
  The exact-match harness runs the R package only, so a `python/` change has no bit-for-bit check.
- **Options:**
  - (a) As built: all of `R/EDI/` and `python/` is package code; `R/EDI/` changes beyond help text go to the
    exact-match check; any `python/` change (even a README there) goes to the owner. Safest; Python PRs from agents
    always wait for the owner.
  - (b) The TODO's literal list. `configure`, `inst/`, `vignettes/` and `python/` changes could merge with no CI.
  - (c) As (a), but run the Python tests (`python/tests`) as the check for `python/` changes and auto-merge when they
    pass. Needs a Python leg in the gate, and tests are a weaker bar than bit-identical outputs.
- **Evidence:** `scripts/test_agent_merge_route.py` (30 tests): `R/EDI/inst/CITATION` → exact-match; `python/src` →
  owner; a README typo at the repo root → no-ci.
- **Recommendation (Claude):** (a); revisit (c) if agents start opening Python PRs often.
- **Raised:** 2026-12-18 by Claude, while building v1.1.0-TODO-287.

<a id="DECISION-v1.1.0-TODO-286"></a>
### DECISION-v1.1.0-TODO-286: CODEOWNERS: also protect the owner's rulings and the audits' rules and allowlists; merge identity = Actions approves, a no-admin bot token merges?

- **TODO:** [v1.1.0-TODO-286](release_v1_1_0.md): **Agents must not be able to change what checks them: CODEOWNERS plus branch protection**
- **Context:** `.github/CODEOWNERS` (2026-12-18) protects the TODO's list (tests, fixtures, the harness and its
  datasets, `.github/`, `scripts/`, `CLAUDE.md` and `AGENTS.md` at any depth, `.claude/`, `R/EDI/DESCRIPTION`)
  plus five paths the TODO does not name, because each one decides what a check reports:
  `metadata/future_release_plans/COMPLETED_DECISIONS.md` (the owner's rulings),
  `metadata/audits/DISMISSED_DECISIONS.md` (an id listed there disappears from the audits),
  `metadata/audits/class_architecture_rules.json` (the class-architecture audit's rules),
  `metadata/audits/research_triage.csv` (the owner's triage of research findings),
  `metadata/audits/*allowlist*`, `R/benchmark/benchmark_regression_allowlist.csv` and
  `python/benchmarks/baselines.py`. `PENDING_DECISIONS.md` and the release files stay unprotected, so an agent PR
  that only adds a pending decision or a TODO note merges without CI.
  For the merge itself: branch protection wants one approving review, and the author (an agent identity) cannot
  approve its own PR. `agent-auto-merge.yml` approves as `github-actions[bot]` (the repo already allows Actions to
  approve PRs) and merges with `EDI_AUTOMERGE_TOKEN`, a token of a bot identity with no admin rights. A merge with
  `GITHUB_TOKEN` would not start main's push workflows.
- **Options:**
  - (a) As built: the wider list; Actions approves, the bot token merges.
  - (b) Only the TODO's list; the rulings and audit rules stay editable by agent PRs that auto-merge.
  - (c) As (a), but use a repository ruleset with the bot App on the bypass list instead of the Actions approval.
    No approval needed, but the bot then bypasses every other rule in that ruleset too.
- **Recommendation (Claude):** (a).
- **Raised:** 2026-12-18 by Claude, while building v1.1.0-TODO-286.

<a id="DECISION-v1.1.0-TODO-284"></a>
### DECISION-v1.1.0-TODO-284: Exact-match gate: confirm what counts as an output (warnings included), the resampling sizes, and that a timeout or a moved main never auto-merges

- **TODO:** [v1.1.0-TODO-284](release_v1_1_0.md): **Auto-merge an agent's PR only when every output matches to the bit**
- **Context:** `R/dev_tests/exact_match/` (2026-12-18) records, for 23 committed datasets (19 inference
  datasets over the six response types, each with an ordinary sibling, plus 4 covariate sets for design draws), every
  exported concrete Inference class on every dataset of a response type it supports, and all 24 designs: 468 units,
  11,558 outputs at 1 and 2 threads (one more thread count, the runner's 4, in CI). Choices made while building it:
  1. An output is the whole returned object (value, attributes, diagnostics, draws) plus the warnings it raised;
     errors count as outputs (class and message). Messages are ignored. So a PR that only rewords a warning or an
     error message is not an exact match and goes to the owner.
  2. Default-procedure estimate, SE, p-value and CI at seeds 1 and 2; a randomization p-value (r = 19) and a
     percentile bootstrap CI (B = 19) at seed 1 only; neither for the classes in `EDI_COMPREHENSIVE_SLOW_PATHS$rand`
     / `$bootstrap`. Keeps a full run near 6 minutes on 2 cores locally.
  3. A call that runs past 300 s is a timeout and never a match, even on both sides.
  4. A PR is compared with the base its gate run saw. If main's `R/EDI/` or `python/` changed since, the auto-merge
     waits until the branch is updated and the gate reruns.
  5. A unit whose output differs is rerun on the base; if the base does not reproduce itself, the report says so,
     but it is still not an exact match.
  6. The thread-count part does not depend on v1.1.0-TODO-48: the gate compares base and PR at the same thread
     count, so it needs each build to be deterministic, not thread-count invariant.
- **Options:**
  - (a) As built.
  - (b) Compare values only, not warnings: rewording a warning could auto-merge.
  - (c) Larger resampling sizes (r, B = 99) or all seeds: the run takes several times longer. That catches more
    draw-order changes, though r = 19 already changes on any change to a draw.
- **Evidence:** a one-ulp change to the OLS kernel's coefficients (`fast_ols_cpp`, `fast_ols_with_var_cpp`,
  patched in the namespace) made 42 outputs differ: needs-owner-review, exit 1, hard-case datasets listed first.
  Two full runs of the installed EDI (1.0.6) compared: all 11,558 outputs bit-identical, so the base reproduces
  itself at 1 and 2 threads.
  `test_compare_exact_match_outputs.R` checks each verdict rule.
- **Recommendation (Claude):** (a).
- **Raised:** 2026-12-18 by Claude, while building v1.1.0-TODO-284.

<a id="DECISION-v1.1.0-TODO-282"></a>
### DECISION-v1.1.0-TODO-282: Pre-triage drafts: Sonnet via the Messages API, 150 items a run, one pinned issue, off until `EDI_PRETRIAGE=on`; days to ruling as the proxy for owner time?

- **TODO:** [v1.1.0-TODO-282](release_v1_1_0.md): **Pre-triage the owner's queue: draft each pending decision from the
  owner's past rulings, so the owner confirms instead of reading cold.**
- **Context:** `.github/scripts/pretriage.py` and `.github/workflows/pretriage.yml` (2026-12-22). The queue is every
  open audit decision and mechanical finding, every open docs-scenario finding, every `PENDING_DECISIONS.md` section
  and every calibration TODO still under a "(review)" heading: 2,501 items today, 1,943 of them mechanical findings
  of two audits (allowlist-hygiene 1,433, results-freshness 510). The past rulings are the 487 completed decisions,
  the dismissed ids, the audit ids cited by release TODOs, `research_triage.csv` and `calibration_study_accepted.csv`:
  2,269 in all. For each item the 6 most similar rulings (TF-IDF) go to the model with it. Choices made:
  1. Sonnet through the Messages API (as plan-consistency does), 6 items a call, not Claude Code: no repository
     reading, so drafts follow the rulings, not a fresh investigation.
  2. At most 150 items a run: pending decisions and calibration drafts first, then audit decisions, docs-scenario
     findings and mechanical findings, round-robin over the audits so the two big audits do not crowd out the
     rest. An item is redrafted only when its text changes or its draft is 60 days old.
  3. Output: one pinned issue (label `pretriage`), edited in place, like the open-decisions issue. Each draft is
     logged on the audit-notes branch (`pretriage/drafts.jsonl`) so it can be scored once you rule.
  4. Measured: a draft counts as accepted unchanged when your ruling is its option (the same option letter for a
     pending decision; filed / dismissed / fixed for an audit item; kept / accepted / dropped for a calibration
     draft). Your time per item cannot be observed; the proxy is the median days from an item's first appearance
     to your ruling, for drafted items against items ruled before the first draft (1.3 days today, audit items).
  5. The weekly schedule spends tokens, so it runs only while the repository variable `EDI_PRETRIAGE` is `on`;
     `workflow_dispatch` always runs.
- **Options:**
  - (a) As built.
  - (b) Opus instead of Sonnet: better drafts on the design questions, about twice the cost.
  - (c) Leave mechanical findings out of the queue: most are fixed by the next run anyway, and drafting them adds
    little.
  - (d) Write the drafts into the files themselves (a "Draft (Claude)" line in each pending section) instead of an
    issue: closer to where you rule, but every run then edits `PENDING_DECISIONS.md`.
- **Evidence:** dry run (`--no-api`) on 2026-12-22: queue, retrieval and report built; the first batch's prompt
  carries each item's own options and its 6 nearest rulings. No model call was made (no key locally).
  `test_pretriage.py`: 11 tests.
- **Recommendation (Claude):** (a), with (c) worth considering once the first drafts are scored.
- **Raised:** 2026-12-22 by Claude, while building v1.1.0-TODO-282.

<a id="DECISION-v1.1.0-TODO-279"></a>
### DECISION-v1.1.0-TODO-279: Prompt review: acceptance rule (never trade a dismissed finding for an accepted one), hold-out one batch in three, prompt only, frozen inputs on the public notes branch, off until `EDI_PROMPT_REVIEW=on`?

- **TODO:** [v1.1.0-TODO-279](release_v1_1_0.md): **A review agent that proposes prompt changes to the audits,
  accepted only when they agree better with the owner's past rulings.**
- **Context:** `.github/workflows/prompt-review.yml` and `.github/scripts/audit_prompt_review.py` (2026-12-22).
  Choices made:
  1. Frozen inputs: the finish stage of every Claude audit now copies the run's batches, settled decisions and
     mechanical findings to `<audit>/eval/<run>/` on the audit-notes branch (the last 20 runs, at most 3 MB a
     run). The work artifact is gone after 30 days and rulings take longer. That branch is public: the inputs
     are text from the public repo. The privacy audit is never frozen (its inputs can hold the words its scrub
     removes), and neither is plan-consistency (Messages API stages, not one prompt).
  2. Each agent transcript is now uploaded as a 30-day artifact (not for privacy), for the proposing agent.
  3. Hold-out: items are the frozen batches holding a ruled finding; one in three (by a hash of run and batch,
     so the split never changes) is held out and never shown to the proposing agent. A review needs at least 4
     ruled findings held out and 3 to show; at most 6 held-out batches are rerun, each with both prompts.
  4. Scoring: a ruled finding counts as raised when an output finding names the same unit (and kind, when both
     have one). The new prompt is accepted only if it keeps at least as many accepted findings and raises at
     most as many dismissed ones, strictly better on one, with every batch run on both sides. It never trades
     a dismissed finding for an accepted one.
  5. The proposal may change the prompt only, never the schema, so both sides answer the same schema.
  6. Accepted: one PR (label `audit-prompt-review`, branch `prompt-review/<audit>`) with both scores and the
     rerun's cost; you merge or close it. Not accepted: the scores go to the run summary only.
  7. The automatic trigger (after each Claude audit run) spends tokens, so it runs only while the repository
     variable `EDI_PROMPT_REVIEW` is `on`; `workflow_dispatch` always runs.
- **Options:**
  - (a) As built.
  - (b) Allow a trade (e.g. accept when accepted kept minus dismissed raised improves): finds more improvements,
    but can raise noise you already dismissed.
  - (c) Keep the frozen inputs out of the public branch (a private store, or 90-day artifacts only): needs a store
    the workflows can reach, or limits the eval set to the last 90 days.
- **Evidence:** no review can run yet: nothing is frozen until the first Claude audit run with this change, and
  the eval set grows as you rule on those runs' findings. `test_audit_prompt_review.py`: 10 tests (freeze and
  prune, the split, scoring, the verdict, the score command).
- **Recommendation (Claude):** (a).
- **Raised:** 2026-12-22 by Claude, while building v1.1.0-TODO-279.

<a id="DECISION-v1.1.0-TODO-278"></a>
### DECISION-v1.1.0-TODO-278: Audit scores: what counts as accepted (a finding that just stops being found does not), which runs are scored, and Claude Code's list-price cost as the dollar figure?

- **TODO:** [v1.1.0-TODO-278](release_v1_1_0.md): **Score every audit: accepted findings, cost per accepted finding,
  time to merge.**
- **Context:** `.github/scripts/audit_scores.py`, run monthly (first Monday) by `.github/workflows/audit-scores.yml`
  (an audit on the audit.yml framework, module `audits/scores.py`), writes
  `metadata/audits/audit_scores.csv` (one row per run) and `audit_scores.md` in one PR. Choices made:
  1. **Accepted:** applied by a merged audit PR and still on main; an id cited by a release TODO or
     `COMPLETED_DECISIONS.md`; research triaged adopt or investigate. **Dismissed:** rejected in its PR, listed
     in `DISMISSED_DECISIONS.md`, triaged reject. **Deferred:** research triaged defer. **Resolved:** a finding a
     later run no longer finds with no ruling naming it, counted apart and **not** as accepted (code changed, or
     the agent reworded it); this is most mechanical findings.
  2. A finding counts for the run that first raised it. Decisions come from replaying each audit's
     `decisions_open.json` / `mechanical_open.json` history on audit-notes (one commit per run).
  3. Scored: every `audit-*.yml` except `audit-status.yml` (the status table raises nothing), plus
     `algorithm-audit-drift.yml` as `algorithm-research`.
  4. Cost: Claude Code's `total_cost_usd` from each agent job's log (list prices, also on the subscription token);
     plan-consistency's own "cost about $X"; docs-scenarios from its transcript artifact (30 days), and from now
     on from a log line added to that workflow. GitHub keeps logs 90 days, so the CSV keeps every cost it has read.
  5. Time to ruling: per run, the median days from a finding's first appearance to its ruling. Time to merge: the
     run's audit PR, from opening to merge.
  6. The report ranks audits with a model cost by accepted findings per dollar, and lists the mechanical-only
     audits apart, by accepted findings.
- **Options:**
  - (a) As built.
  - (b) Count "resolved" as accepted: mechanical audits then score far higher, though no one ruled on most of it.
  - (c) Score the prompt-review and pre-triage workflows too (their cost belongs to improving the audits).
- **Evidence:** first real run, 2026-12-22 (read-only GitHub API, 4.5 min with the cache): 365 runs of 28 audits since 2026-09-22, every one with a row; $920 of model cost read from the logs, 10 runs with an agent job whose cost was not found (expired or a job stopped early). Top by accepted findings per dollar: dead-code (14.5), code-duplication (7.3; its 142 accepted are the 142 ids cited by release TODOs), source-comment-rot (2.8); algorithm-research costs most ($381, 0.22 per dollar). Five Claude audits have no accepted finding in the window (class-architecture, news-version, privacy, readme-drift, reference-check). Under option (b), results-freshness alone would gain 1,871 "accepted" findings nobody ruled on. `test_audit_scores.py`: 12 tests.
- **Recommendation (Claude):** (a).
- **Raised:** 2026-12-22 by Claude, while building v1.1.0-TODO-278.

<a id="DECISION-v1.1.0-TODO-272b"></a>
### DECISION-v1.1.0-TODO-272b: Class-architecture audit: keep the provisional thresholds, or retune before the first scheduled run?

- **TODO:** [v1.1.0-TODO-272](release_v1_1_0.md): **Weekly class-architecture audit: inheritance, components, mixins
  and overrides.** Plan: `../new_feature_plans/v1_1_0/class_architecture_audit.md` ("As built").
- **Context:** the plan's Phase 0 said the owner picks the thresholds before the Claude stage is wired. The audit was
  implemented in one go on 2026-11-26 with provisional thresholds in
  `metadata/audits/class_architecture_rules.json`, so the first scheduled run (Saturday 07:07 UTC) sends
  every candidate they produce to Sonnet, at most 64 a run.
- **Evidence (2026-11-26, agent; installed EDI 1.0.5, 167 classes):** 75 candidates: 33 pull-up (same body of >= 6
  lines on >= 2 classes under an intermediate ancestor, or >= 3 under the root), 12 no-op `initialize` overrides, 9
  defeat-parent (>= 90% of >= 3 direct children override), 7 redundant-override, 7 large-class (> 40 own methods; >
  150 for a root), 3 component-set (>= 4 classes, >= 2 components), 2 thin-abstract, 1 deep-chain (> 5 levels), 1
  stop-override, 0 mined-pair (>= 5 classes, >= 90%). The backlog clears in two weekly runs. Five mechanical
  mixin-contract findings are not affected by thresholds.
- **Update 2026-11-26 (agent, owner-requested local run):** after the run, three check filters were added (spliced
  pull-ups, abstract `stop()` stubs, documented `initialize`): 75 -> 27 candidates; see the plan's "As built". The
  numeric thresholds below are unchanged.
- **Options:** (a) keep the provisional thresholds; review the verdict mix at Phase 4 (after four runs) and retune
  then. (b) retune now: e.g. `pull_up_min_lines` 6 -> 10 (33 -> 24 pull-ups, measured), drop `noop-override` for
  `initialize` (12 candidates, often kept for roxygen signatures), `large_class_own_methods` 40 -> 60 (7 -> 2
  large classes, measured). (c) run the first
  scheduled pass with `scope: none` (detection only, no Claude) and decide from the issue it posts.
- **Recommendation (agent):** (a). The cost is bounded (8 Sonnet batches and 1 Opus batch a run), the backlog clears
  in two runs, and an `intentional` verdict is recorded once and never asked again.
- **Raised:** 2026-11-26, by the agent that implemented the audit, at the owner's request.

<a id="DECISION-v1.1.0-TODO-271d"></a>
### DECISION-v1.1.0-TODO-271d: Real-data null exactness check: does a conservative randomization test (size below the binomial band) pass?

- **TODO:** [v1.1.0-TODO-271](release_v1_1_0.md): **Type I error on real outcomes by re-randomization: a real-data null
  wave, run first in every monthly calibration campaign.** Step 2 was approved by the owner on 2026-12-06 and built that day
  (`R/dev_tests/calibration/README_real_null.md`). The agent adopted step 1's recommendations and records each one
  here to confirm.
- **Context:** a randomization test (`rand`, `rand_score`) whose draws come from the same design as the wave's w is exact
  by construction, so the TODO makes its cells a built-in harness check: "one outside [the band] is a harness bug, not a
  finding". Step 1 found one cell below the band: `strep_tb` `InferenceAllSimpleWilcox` rejected 0 of 200 (two-sided
  binomial p = 7e-5). The likely cause is heavy ties in a 6-level ordinal outcome at n = 107: a discrete randomization
  distribution counted with >= ties. This is unverified.
- **As built:** `CAL_REAL_NULL_EXACT_RULE` in `R/dev_tests/calibration/calibration_study_plan_common.R`. Each
  randomization cell of a complete unit gets two one-sided exact binomial tests of its size against 0.05, at 0.01 / (cells
  checked). The verdict is the `exact_check` column of `summary/real_null_summary.csv`. An anticonservative cell always
  fails (`fail_exact`, counted in `gate_failures.txt`).
- **Options:**
  - (a) `"anticonservative"` (as built): a conservative cell is reported (`conservative`) and passes. Discreteness is a
    known property of exact tests, not an error, and the test still controls size. A harness bug that makes a test
    conservative goes unflagged.
  - (b) `"two_sided"`: a conservative cell also fails. That catches every departure, but `strep_tb` Wilcox would fail
    every campaign until someone writes an accepted row or changes the tie handling.
- **Recommendation (agent):** (a). The check exists to catch a broken redraw, which inflates size; a too-conservative
  test is a power question, and the size table reports it anyway.
- **Raised:** 2026-12-06, by the agent implementing v1.1.0-TODO-271 step 2.

<a id="DECISION-v1.1.0-TODO-271c"></a>
### DECISION-v1.1.0-TODO-271c: Real-data null wave: 500 screening replicates per (outcome, class), gated like the simulated cells?

- **TODO:** [v1.1.0-TODO-271](release_v1_1_0.md): **Type I error on real outcomes by re-randomization: a real-data null
  wave, run first in every monthly calibration campaign.** Step 2 was approved by the owner on 2026-12-06 and built that day
  (`R/dev_tests/calibration/README_real_null.md`). The agent adopted step 1's recommendations and records each one
  here to confirm.
- **Context:** step 1 used 200 redraws per unit. At 200 the Monte Carlo SD of a size of 0.05 is 0.015, enough to tell
  0.05 from 0.10 but not to gate like the simulated cells, which use 1,000 null replicates and 5,000 for confirmation.
- **As built:** `CAL_REAL_NULL_REPS` = 500 (`calibration_study_plan_common.R`), the planner's `--real-null-reps` default.
  Real-data cells are in the same Benjamini-Hochberg screen and confirmation as every other test (confirmation 5,000
  replicates, or 1,000 for the slow classes).
- **Evidence (2026-12-06, agent smoke run, one core, installed EDI 1.0.5):** with `rand` for every class, which step 1
  did not time, a replicate costs far more than step 1's analytic-only 46 s over all six datasets. `lalonde.exp`, 4 model
  classes: 45 s per replicate, 80% of it `rand` (Lin 17 s, QuantileRegr 10 s). `hnp::cbb`, 8 count model classes: 363 s
  per replicate (HurdleNegBin 137 s, ZeroInflatedNegBin 104 s). At 500 replicates `hnp::cbb` alone is about 50 core-hours,
  and the whole wave is probably 100-250 core-hours, about 1-2% of a campaign's ~11,000.
- **Update 2026-12-06 (agent, re-timed on the owner's 19:03 build with the score randomization statistic for the count
  classes; v1.1.0-TODO-271 has the per-class table):** `hnp::cbb` (11 classes, one core, median of 4 replicates) costs
  71.5 s per replicate as the wave runs today (refit `rand`; the smoke's 363 s did not reproduce on this build) and
  14.4 s with `rand_score` for the 8 count classes. At 500 replicates that is about 9.9 core-hours now and 2.0 with
  `rand_score`, against the 50 assumed above. The other five units were not re-timed. `hnp::cbb` was the most
  expensive unit and drove the 100-250 estimate, so the wave is probably well under that, at either setting.
  Wiring `rand_score` into the wave is plan TODO-10 (gated on v1.1.0-TODO-299 Phase 3).
- **Options:**
  - (a) 500 (as built): MC SD 0.0097 at 0.05, so the screen catches a size of about 0.08.
  - (b) 1,000, as for the simulated null: twice the cost, catches about 0.07.
  - (c) 200, as in step 1: the cheapest, but the screen catches only about 0.10.
- **Recommendation (agent):** (a), step 1's recommendation. Revisit after the first campaign, whose statistics give each
  real-data unit's measured cost.
- **Raised:** 2026-12-06, by the agent implementing v1.1.0-TODO-271 step 2.

<a id="DECISION-v1.1.0-TODO-271b"></a>
### DECISION-v1.1.0-TODO-271b: Real-data null wave: leave out outcomes with fewer than 30 complete cases?

- **TODO:** [v1.1.0-TODO-271](release_v1_1_0.md): **Type I error on real outcomes by re-randomization: a real-data null
  wave, run first in every monthly calibration campaign.** Step 2 was approved by the owner on 2026-12-06 and built that day
  (`R/dev_tests/calibration/README_real_null.md`). The agent adopted step 1's recommendations and records each one
  here to confirm.
- **Context:** in step 1, `polyps` (count, n = 22, very overdispersed) produced most of the 33 cells above size 0.10
  (e.g. `InferenceCountHurdlePoisson` Wald 0.94, NegBin 0.27-0.38). At that n almost every asymptotic test is expected to
  fail, which says little beyond what the n = 50 simulated cells already say.
- **As built:** `CAL_REAL_NULL_MIN_N` = 30 (`calibration_study_plan_common.R`). The roster builder leaves out a unit with
  fewer complete cases, with a message. Verified: a `polyps` row is dropped ("n = 22 < 30").
- **Options:**
  - (a) 30 (as built).
  - (b) 50, the simulated study's smallest n. `PowderyMildew` (n = 60) still passes; nothing in the current list
    changes.
  - (c) No guard: keep `polyps`. Its failures would need accepted rows citing v1.1.0-TODO-293 (HurdlePoisson at very
    small n) and similar TODOs.
- **Recommendation (agent):** (a), step 1's recommendation.
- **Raised:** 2026-12-06, by the agent implementing v1.1.0-TODO-271 step 2.

<a id="DECISION-v1.1.0-TODO-271a"></a>
### DECISION-v1.1.0-TODO-271a: Real-data null wave: which trials and outcomes (step 1's six, `hnp::cbb` replacing `polyps`)?

- **TODO:** [v1.1.0-TODO-271](release_v1_1_0.md): **Type I error on real outcomes by re-randomization: a real-data null
  wave, run first in every monthly calibration campaign.** Step 2 was approved by the owner on 2026-12-06 and built that day
  (`R/dev_tests/calibration/README_real_null.md`). The agent adopted step 1's recommendations and records each one
  here to confirm.
- **Context:** the TODO asks for CRAN-hosted catalog rows with Redistribution `yes` covering all six response types.
  Step 1 measured six (`Sleuth2::case1301` was skipped because its treatment cell names two columns, so `PowderyMildew`
  stood in for proportion). Its count dataset `polyps` (n = 22) falls under the 30-subject guard
  (DECISION-v1.1.0-TODO-271b).
- **As built:** `R/dev_tests/calibration/calibration_real_null_units.csv`, one row per (trial, outcome), with one
  outcome per trial:

  | unit | response | n | redraw design | classes |
  |---|---|---|---|---|
  | `lalonde.exp` `re78` | continuous | 445 | Bernoulli 0.42 | 7 |
  | `indo_rct` `outcome` | incidence | 602 | Bernoulli | 14 |
  | `hnp::cbb` `count` | count | 192 | Bernoulli | 11 |
  | `PowderyMildew` `sev` | proportion | 60 | Bernoulli | 8 |
  | `cgd` `tstop/status` | survival | 128 | blocking on `center` | 9 |
  | `strep_tb` `rad_num` | ordinal | 107 | Bernoulli | 14 |

  That is 63 (outcome, class) units and 639 size / coverage tests added to a campaign's plan.
- **The substitute for `polyps`:** of the catalog's count outcomes that resolve to a two-arm comparison with n >= 30
  (scan of 2026-12-06), `hnp::cbb` (coffee-berry-borer counts, a documented completely randomized trial, n = 192 after
  dropping the third trap arm, mean 41, variance 4,585, 6% zeros) is the closest to `polyps`'s heavy overdispersion.
  Others: `laryngoscope` `failures` (n = 99, 90% zeros, 16 covariates), `rqlm::mch` (n = 500, underdispersed), `bladder1`
  `recur` (n = 213, but a cluster design), `lmPerm::Federer276` (n = 48), `cofad` (n = 40, no covariates).
- **Options:**
  - (a) The six above (as built).
  - (b) Add a second count outcome (`laryngoscope` `failures`, excess zeros) and the trials' other catalogued outcomes
    (e.g. `strep_tb` `improved`, incidence). That adds units at about the same cost per redraw as their trial.
  - (c) Another substitute for `polyps`.
- **Recommendation (agent):** (a) for the first campaign, then widen it in a later one once the wave's cost is measured.
- **Raised:** 2026-12-06, by the agent implementing v1.1.0-TODO-271 step 2.

<a id="DECISION-v1.1.0-TODO-264"></a>
### DECISION-v1.1.0-TODO-264: `InferenceOrdinalKKCLMM` n = 1000 null bias re-measured at -0.05..-0.01 SD on complete replicates: tick on this targeted evidence, or wait for the next campaign?

- **TODO:** [v1.1.0-TODO-264](release_v1_1_0.md): **`InferenceOrdinalKKCLMM`: null bias 0.217 SD at n = 1000 on KK14
  (reported, not gated).**
- **Context:** the campaign's 0.217 came from units it abandoned after shard timeouts, so it rested on the replicates
  that happened to finish. The Done-when asks for a re-measure on complete replicates and an explanation, fix or
  documentation. Null bias is reported, never gated, and no accepted row cites this TODO.
- **Evidence (2026-12-02, agent):** `run_calibration_study.R`, Wald only, working tree, fresh reps 8001:9000, all 1,000
  finished on SeqOneByOneKK14 and on SeqOneByOneKK21stepwise. Bias / SD: KK14 -0.036 (`~.`) / -0.050 (`~1`),
  KK21stepwise -0.013 / -0.018 (MC SE about 0.032); `InferenceOrdinalPropOddsRegr` on the same data sets -0.036 /
  -0.049 / -0.014 / -0.025. Wald size 0.045-0.052, coverage 0.948-0.955. Table in the TODO's 2026-12-02 status.
- **Options:**
  - (a) Tick v1.1.0-TODO-264 now: the bias was an artefact of the incomplete units, and the estimator matches the
    non-mixed control. The next campaign's `null-bias.md` still reports the cells; a real bias would reappear there.
  - (b) Keep it open until the next campaign's `null-bias.md` shows these units complete and under 0.1 SD (what the
    2026-11-23 status planned). Costs only an open TODO.
- **Recommendation (agent):** (a). The Done-when is met by complete-replicate evidence with a same-data control, and
  null bias is not gated, so nothing is hidden by closing it. Same question as DECISION-v1.0.7-TODO-21 for other TODOs.
- **Raised:** 2026-12-02, by the agent working v1.1.0-TODO-264.

<a id="DECISION-v1.1.0-TODO-263"></a>
### DECISION-v1.1.0-TODO-263: `InferenceSurvivalRestrictedMeanDiff`: the default horizon (smaller arm's largest time) is null-biased under unequal allocation; document only, or change the default horizon rule?

- **TODO:** [v1.1.0-TODO-263](release_v1_1_0.md): **Null bias above 0.1 SD at n = 1000 in 17 class x procedure groups
  (reported, not gated).**
- **Context:** with no user `tau`, the class integrates both KM curves to tau = the smaller of the two arms' largest
  observed times (`rmst_default_horizon()`, `R/EDI/R/inference_survival_rmst.R` ~L365). At prob_T = 0.2 that is almost
  always the treated arm's own maximum, so the horizon depends on the treated arm's data.
- **Evidence (2026-12-01, agent):**
  - Campaign `2026-11-15-e36c7710` (wave 61): null bias / SD for this class at prob_T 0.2 averages 0.31 / 0.20 / 0.145
    at n = 50 / 200 / 1000 over 24 design cells each (mean z 10.9 / 6.3 / 4.6). It is -0.01 to 0.00 at prob_T 0.5 on
    42 cells.
  - Fresh simulation on the study's DGP, Bernoulli@0.2, installed EDI. The default tau gives 0.221 SD at n = 200
    (1,500 reps, z 8.6) and 0.171 at n = 1000 (600 reps). With tau fixed inside both arms' support, the bias is 0.023
    (tau = 1.5, n = 200, z 0.9) and 0.011 (tau = 2, n = 1000). At prob_T 0.5 the default tau gives 0.019.
  - So the estimator is unbiased at any fixed horizon. The bias comes from choosing the horizon from the data.
  - A fixed tau = 3 at n = 200 still showed 0.124. That is a selection artefact: the class refuses a tau beyond the
    smaller arm's maximum, so 9% of reps were dropped.
  - The same bias is what keeps v1.0.7-TODO-215's prob_T 0.2 non-null coverage at 0.91-0.93 after its truth fix.
- **Options:**
  - (a) Document only: add a sentence to the class's roxygen (and the "Small samples" note) that the default horizon
    biases the estimate toward the smaller arm when allocation is unequal, and recommend a prespecified `tau`. The
    calibration study keeps reporting it as null bias (never gated) and its accepted rows cite this TODO.
  - (b) Change the default horizon to one that does not hinge on one arm's last observation, e.g. the smaller arm's
    largest event time, or a pooled-sample quantile of follow-up. This is a release-rule default change (NEWS; every
    default-tau estimate moves). It needs its own size and coverage check, and v1.0.7-TODO-215's horizon truths must be
    regenerated under the new rule.
  - (c) Keep the default but warn when the arms are unequal and no `tau` was given.
- **Recommendation (agent):** (a) now, which matches the class docs' existing advice to prespecify `tau`. Consider
  (b) in v1.1.0 only with a literature check of standard default horizons (Tian et al.; the `survRM2` default is also
  the smaller arm's largest time).
- **Raised:** 2026-12-01, by the v1.1.0-TODO-263 agent (calibration batch).
- **Update 2026-12-22 (Claude, [v1.1.0-TODO-340](release_v1_1_0.md#todo-340)):** in campaign `2026-12-16-07f89a8a` the null bias is
  gated and fails on six designs, and the randomization test runs above 0.05 (mean 0.068 at n = 50, prob_T 0.2). The
  likely reason is that the horizon comes from the observed assignment. Option (a) would leave both in place; a rule
  under (b) that ignores the assignment (a pooled-sample one) could fix both.
- **Evidence 2026-12-23 (Claude), rules compared on the same data** (iBCRD, null about 3,700-3,900 replicates with Wald on
  the first 2,000; power 925-1,080 replicates; randomization size is in [v1.1.0-TODO-340](release_v1_1_0.md#todo-340)):

  | Cell | Horizon | Bias / SD | Wald size | Randomization power | Wald power |
  |---|---|---|---|---|---|
  | n = 50, prob_T 0.2 | default | 0.310 | 0.057 | 0.532 (oversized) | 0.552 |
  | | pooled 80% | 0.046 | 0.074 | 0.443 | 0.589 |
  | | pooled 90% | 0.138 | 0.065 | 0.496 | 0.597 |
  | n = 200, prob_T 0.2 | default | 0.195 | 0.047 | 0.480 | 0.432 |
  | | pooled 80% | 0.009 | 0.068 | 0.465 | 0.496 |
  | | pooled 90% | 0.005 | 0.065 | 0.497 | 0.521 |

  A pooled horizon makes the randomization test exact and nearly removes the bias at n = 200. The cost is a more liberal
  Wald test (0.065 against the study's 0.0625 level at n = 200). n = 1000 was not run.
- **Recommendation (Claude, 2026-12-23):** (b) with the pooled 90th percentile of the observed times, cut to the smaller arm
  maximum within each draw. It has the better power of the two pooled rules and no visible bias at n = 200.

<a id="DECISION-v1.1.0-TODO-262"></a>
### DECISION-v1.1.0-TODO-262: `InferenceSurvivalKKStratCoxPHOneLik` gradient test 0.12 at n = 50 `~.` (confirmed, not a bug): accept as small-sample with an accepted row, or document / restrict the test?

- **TODO:** [v1.1.0-TODO-262](release_v1_1_0.md): **`InferenceSurvivalKKStratCoxPHOneLik`: gradient test oversized at
  n = 50 on KK21stepwise.**
- **Context:** the campaign flagged SeqOneByOneKK21stepwise `~.` n = 50 gradient at 0.146 (cap 0.10). With `~.` the
  combined partial likelihood has 6 coefficients, about 34 events and about 20 two-subject pair strata. The TODO's
  Done-when: fixed, or accepted as small-sample with rows citing it.
- **Evidence (2026-12-02, agent):** fresh-seed confirmation, 5,000 replicates: gradient 0.122 (MC SE 0.005), LR 0.102,
  score 0.087, Wald 0.039, rand 0.048 (1,000); `~1` all 0.041-0.057. The analyzer fails the gradient cell (0.1195 on
  its 2,000 replicates, p = 0.0025) and passes the rest. An independent `survival::coxph` computation on 300 replicates
  reproduces the class's LR p-values (max |diff| 2.4e-7) and gradient p-values (4e-5), so the statistic is computed
  correctly. Gradient > LR > score > Wald holds on every KK design at n = 50 in the campaign (0.116-0.146), and all
  are nominal at n = 200 and 1000.
- **Options:**
  - (a) Accept as small-sample: add accepted rows (survival, SeqOneByOneKK21stepwise, StratCoxPHOneLik, gradient, `~.`,
    n = 50, null, size) citing v1.1.0-TODO-262, level = the worse of screening and confirmation + 3 SE (0.146 + 3 x
    about 0.016, so about 0.19, or 0.14 from this confirmation alone), and tick the TODO. The other KK designs' n = 50
    gradient cells (0.116-0.126) sit just under the cap and may need rows too if a later campaign flags them.
  - (b) Document: say in the class's small-sample note that at n = 50 with several covariates the gradient and LR tests
    run above level (0.12 / 0.10 at alpha 0.05) and recommend the Wald, score or randomization test; combine with (a).
  - (c) Restrict: refuse the gradient (and LR) test, or fall back to a parametric-bootstrap reference, below an
    events-per-parameter threshold. A default change that needs its own calibration and touches every partial-likelihood
    class, not just this one.
  - (d) Leave the cell failing until a small-sample correction exists (none is planned for Cox gradient tests).
- **Recommendation (agent):** (a) + (b): it is the documented behaviour of the gradient statistic with few events per
  parameter, the class computes it correctly, and the Wald / score / randomization tests are nominal on the same cell.
- **Raised:** 2026-12-02, by the agent working v1.1.0-TODO-262.

<a id="DECISION-v1.1.0-TODO-218"></a>
### DECISION-v1.1.0-TODO-218: Should the stratified delete-1 jackknife replace leave-one-stratum-out for every `"block"` unit?

- **TODO:** [v1.1.0-TODO-218](release_v1_1_0.md): **`InferenceCountPoisson` `~1`: every model-based test oversized
  on the blocking designs** (fix accepted by the owner 2026-11-19).
- **Context:** the fix uses the stratified delete-1 jackknife only below 5 blocks. With 5 or more large strata,
  leave-one-stratum-out still treats fixed strata as sampled units.
- **Question:** should the stratified delete-1 jackknife replace it for every `"block"` unit, not only below 5 blocks?
- **Raised:** 2026-11-19, by the investigating agent.

<a id="DECISION-v1.1.0-TODO-200b"></a>
### DECISION-v1.1.0-TODO-200b: Keep the Newton polish after the native L-BFGS logistic fit, and where should it live?

- **TODO:** [v1.1.0-TODO-200](release_v1_1_0.md): **Clogit reservoir logit: native kernel instead of glm.fit**
- **Context:** L-BFGS in `fast_logistic_regression_cpp` stops about 1e-5 short of the maximum, so results depend on
  the warm start. That broke `test-rand-warm-start-anchoring-nonconcave.R` (randomization draws vs fresh fits differed
  by 3e-5) and the reference tests at 1e-6. `polish_clogit_reservoir_logit()` in
  `inference_incidence_KK_cond_logit_glmm_abstract.R` adds up to 5 Newton steps, each kept only while it lowers the
  negative log-likelihood. With it, results match the old glm.fit to 1e-9. `InferenceIncidKKCondLogitOneLik` and the
  ordinal KK conditional-logit driver have the same ~1e-5 warm-start dependence.
- **Options:**
  - (a) Keep the R polish in the GLMM abstract only (as built).
  - (b) Move the polish into the C++ logistic kernel (an option, or the default after L-BFGS), so every caller gets
    warm-start-independent results.
  - (c) Tighten the L-BFGS tolerance instead of polishing.
  - (d) Drop the polish and loosen the affected tests.
- **Recommendation (Claude):** (b): numerical machinery belongs in C++, and the other callers have the same
  problem.
- **Raised:** 2026-12-14 by Claude (the v1.1.0-TODO-200 agent's report).

<a id="DECISION-v1.1.0-TODO-200a"></a>
### DECISION-v1.1.0-TODO-200a: Which reservoir rule is right for the two KK conditional-logit OneLik classes?

- **TODO:** [v1.1.0-TODO-200](release_v1_1_0.md): **Clogit reservoir logit: native kernel instead of glm.fit**
- **Context:** `InferenceIncidKKCondLogitGLMMOneLik` and `InferenceIncidKKCondLogitOneLik` maximise the same stacked
  likelihood (discordant-pair conditional logit plus reservoir logistic), and agree to about 1e-5 on ordinary data.
  Seeded KK14 runs at n = 30 found four edge-case differences:
  1. Reservoir with only one arm but varying y: the GLMM class keeps it, CondLogit drops it (seed 97: -0.118 vs
     0.884).
  2. Reservoir with constant y: the GLMM class drops it, which is correct because the MLE doesn't exist. CondLogit
     keeps it, and its intercept drifts to about +-20 to 128.
  3. When a fit fails its checks: CondLogit drops covariates and refits, with a warning; the GLMM class reports
     nonestimable.
  4. Guards: CondLogit has no cap on non-treatment coefficients (it reported -95) and no SE cap; the GLMM class has
     coefficient cap 50 and SE cap 1.25.
  So only the solver is shared; each class assembles its own data.
- **Options:**
  - (a) Align CondLogit to the GLMM class's rules (drop a constant-y reservoir, keep a one-arm reservoir, add the
    coefficient and SE caps). Keep CondLogit's covariate-dropping walk or switch it to nonestimable (sub-choice).
  - (b) Align the GLMM class to CondLogit.
  - (c) Keep both and document the differences.
- **Recommendation (Claude):** (a). CondLogit keeps a reservoir whose MLE doesn't exist, which is a bug; aligned, the
  two classes could share one fitting pipeline.
- **Raised:** 2026-12-14 by Claude (the v1.1.0-TODO-200 agent's report).

<a id="DECISION-v1.1.0-TODO-3d"></a>
### DECISION-v1.1.0-TODO-3d: Remaining direct `stats::optim()` calls: classify their stops, and should an iteration-cap or degenerate-simplex stop make the fit nonestimable?

- **TODO:** [v1.1.0-TODO-3](release_v1_1_0.md): **Diagnostics chain (`optimizer_diagnostics_report.md -> TODO-3`, the `SolverDiagnostics` component)**
- **Context:** Plan step (2) of `optimizer_diagnostics_report.md -> TODO-3` routes the direct `stats::optim()`
  calls through `edi_classify_optim_result()` (codes 0 / 1 / 10 / 51 / 52). After the 2026-12-14 ports, these remain:
  - `dep_cens_unbounded_likelihood_reason()`: BFGS on a feasibility problem for `InferenceSurvivalDepCensTransformRegr`;
    not the estimate.
  - `.fit_clayton_weibull_aft()`: BFGS, then Nelder-Mead, as fallbacks when no C++ start converges for
    `InferenceSurvivalGLMMWeibullFrailtyLoggammaOneLik`.
  - The Bayesian-bootstrap weighted fit of `InferenceCountKKCondPoissonOneLik`: BFGS (see also
    DECISION-v1.1.0-TODO-320).
  - `.fit_dep_cens_transform_model()` (`helper_survival_fits.R`): no callers, dead code.
  The KK hurdle-Poisson BFGS fit is gone (v1.1.0-TODO-318).
- **Options:**
  - (a) Classify and record every stop; make an iteration-cap (code 1) or degenerate-simplex (code 10) stop
    nonestimable only when that fit is the one reported.
  - (b) Classify and record only; never change estimability.
  - (c) Port the remaining calls to C++ first (Loggamma fallback, KKCondPoisson weighted fit), delete the dead
    helper, and classify the C++ results instead.
- **Recommendation (Claude):** (c) for the two live estimation paths, plus deleting the dead helper. Then nothing is
  left to route, apart from the feasibility check, which needs no verdict.
- **Raised:** 2026-12-13 by Claude (plan step 2; owner question noted then, restated 2026-12-14).

<a id="DECISION-v1.1.0-TODO-1"></a>
### DECISION-v1.1.0-TODO-1: The v1.1.0 Phase 0 decision batch (ten cascading plan decisions)

- **TODO:** [v1.1.0-TODO-1](release_v1_1_0.md): **Phase 0 decision batch** (ask the user, no code; one sitting).
- **Context:** this is `_master.md` Phase 0 verbatim, minus `marginal_estimand_report.md → TODO-1` (moved to v1.0.0
  and decided yes there, 2026-08-18), plus `expanded_estimate_report.md → TODO-1` (moved back the same day). Take them
  in this order, because the decisions cascade:
  1. `expanded_estimate_report.md → TODO-1` (`estimate_type` design; blocks the API shape of steps 3 and 5 below);
     split out 2026-12-02 as [DECISION-v1.1.0-TODO-5a](COMPLETED_DECISIONS.md#DECISION-v1.1.0-TODO-5a) (ruled 2026-12-02: (b), stateless dispatcher), with its follow-ups 5b and 5c;
  2. `firth_penalties_report.md → TODO-1` + `l1_l2_penalties_all_likelihood_paths_report.md → TODO-1` (joint
     penalized-fitting inference semantics);
  3. `median_bias_correction_likelihood_paths_report.md → TODO-1` (after Firth);
  4. `bias_correction_cox_snell.md → TODO-1` + `cordeiro_mccullagh_bias_correction_report.md → TODO-1` (one project);
  5. `modified_profile_likelihood_report.md → TODO-1`;
  6. `likrat_correction_bartlett.md → TODO-1` (incl. ordering vs. score / gradient corrections);
  7. `bootstrap_calibrated_lr_report.md → TODO-2` (Difficult tier yes/no);
  8. the response-type decisions in one pass: `nominal_… → TODO-1`, `rank_choice_… → TODO-1`,
     `semi_continuous_… → TODO-1`, `multivariate_… → TODO-1`, `compositional_… → TODO-1`,
     `longitudinal_repeated_measures_… → TODO-1`;
  9. `gpu_optimizations.md → TODO-1` and `→ TODO-7` (backend / build story);
  9b. `quantum_upgrade.md → TODO-1` (added 2026-08-23: vignette+hook only / nothing / full A1+A3; taken right after
      step 9 so it reuses the backend / dispatch answer; a "yes" of either kind also commits to its hardware-detection
      + classical-fallback spec, §I.7 there);
  10. `interval_censored_survival_response_type_report.md → TODO-1` (second-wave semiparametric yes/no).
- **Also joins this sitting:** the decision batches the v1.1.0 file defers to Phase 0 (v1.1.0-TODO-20, -21; the
  v1.3.0 many-by-many TODO-1), [DECISION-v1.4.0-TODO-1](COMPLETED_DECISIONS.md#DECISION-v1.4.0-TODO-1) (ruled
  2026-11-27: go on all five) and [DECISION-v2.0.0-TODO-1](release_v2_0_0.md) (split and ruled 2026-11-27 as
  DECISION-v2.0.0-TODO-1a..1h; its GPU / quantum / NPU gates moved to v4.0.0 as DECISION-v4.0.0-TODO-5a..5c).
- **Already ruled elsewhere (2026-11-27):** step 9b (`quantum_upgrade.md → TODO-1`) is now
  [DECISION-v4.0.0-TODO-5b](#DECISION-v4.0.0-TODO-5b) (pending, v4.0.0); step 10 (the interval-censored second wave)
  was ruled "go" in [DECISION-v1.4.0-TODO-1](COMPLETED_DECISIONS.md#DECISION-v1.4.0-TODO-1).
- **Update 2026-12-06 (Claude):** step 1 was ruled (a′) stateful, not "(b), stateless" as above (DECISION-v1.1.0-TODO-5a
  revised 2026-12-03, then 5h). The owner moved the correction plans to v1.4.0 the same day, so their go / no-go
  questions left this batch: Firth (step 2's first half) is [DECISION-v1.4.0-TODO-14a](#DECISION-v1.4.0-TODO-14a),
  step 4 is [DECISION-v1.4.0-TODO-14b](#DECISION-v1.4.0-TODO-14b), step 6 is
  [DECISION-v1.4.0-TODO-14c](#DECISION-v1.4.0-TODO-14c). Step 8 (response types) and step 10 are ruled; steps 9 / 9b are
  DECISION-v4.0.0-TODO-5a / 5b. Still here: steps 2 (L1/L2 half), 3, 5, 7, all v1.4.0 plans.
- **Raised:** release file scoping, 2026-08-18.

## v1.0.7

<a id="DECISION-v1.0.7-TODO-281c"></a>
### DECISION-v1.0.7-TODO-281c: Hurdle NegBin with the accurate kernels: how should refits start from a Poisson-limit fit whose log(theta) is above 20?

- **TODO:** [v1.0.7-TODO-281](release_v1_0_7.md#todo-281): **The negative-binomial likelihood kernels lose precision
  near the Poisson limit, as the density kernel did.**
- **Context:** DECISION-v1.0.7-TODO-281a chose option (a). Its text did not disclose this consequence, so the patch is
  not applied. The accurate kernels stop at log(theta) of 20.5 to 22.8 on hurdle limit fits (today 14.0 to 17.3), but
  `validate_start_vector()` in `fast_hurdle_negbin.cpp` refuses a start above 20. `get_likelihood_test_spec()` in
  `inference_count_hurdle.R` refits from the stored fit, the call errors, and the likelihood tests become NA.
- **Evidence (agent, 2026-12-23, kernel swap, 24 simulated datasets with Poisson counts, `~.`):** 16 fits are at the
  limit. Their LR p-value is NA in 0 of 16 today and 16 of 16 under (a); the start error occurs in exactly those 16. In a
  shorter run, score, LR and gradient were NA together in 9 of 11 datasets (0 of 10 today), and the parametric
  bootstrap had no usable replicates in 6 of 6 datasets (18 or 19 of 19 today). `InferenceCountNegBin` is unaffected.
- **Options (none implemented or tested):**
  - (a) Raise the start limit in the hurdle kernel, high enough for every limit fit (log theta up to 38 was seen with
    the prototype, both kernels together). One constant; it accepts starts that are refused today.
  - (b) Cap or drop such starts in the R class, at each call site: full refit, null refits, bootstrap refits.
  - (c) For the hurdle kernel only, refit with log(theta) held at 14, as `finish_at_safe_poisson_limit()` already does
    in some cases. Reported theta is then reproducible, but this is the approach rejected in 281a (its option (b)).
- **Recommendation (agent and Claude):** (a), with the class-level hurdle check rerun before the patch is applied.
- **Raised:** 2026-12-23, by the agent preparing 281a. Draft patch and scripts are in the owner's local clone, in
  `refs/prototypes/negbin-large-theta-option-a` (do not apply as is).

<a id="DECISION-v1.0.7-TODO-281b"></a>
### DECISION-v1.0.7-TODO-281b: Remove the unused kernel `neg_loglik_nb_cpp()` (`log_lik_nb.cpp`), or keep and fix it?

- **TODO:** [v1.0.7-TODO-281](release_v1_0_7.md#todo-281): **The negative-binomial likelihood kernels lose precision
  near the Poisson limit, as the density kernel did.**
- **Context:** its only R mention outside tests is a commented-out line in `helper_glm_fit.R` (~L1634). No C++ or
  Python code calls it, and it is not in `NAMESPACE`. Two bulk tests call it (`test-model-kernel-contracts.R`,
  `test-negative-binomial-empty-and-dispersion-reference.R`).
- **Options:**
  - (a) Remove the file, its `RcppExports` entries, the `unity_06.cpp` line, the two tests' uses and its rows in the
    coverage registries. Consequence: no user-visible change; needs a rebuild.
  - (b) Keep it and give it the large-size form too. Consequence: a kernel maintained only for its tests.
- **Recommendation (agent):** (a).
- **Raised:** 2026-12-23, by the agent working v1.0.7-TODO-281.

<a id="DECISION-v1.0.7-TODO-273b"></a>
### DECISION-v1.0.7-TODO-273b: The shared `weighted_crossprod()` body changes NaN sign bits in native builds: accept it, or go back to an inline body?

- **TODO:** [v1.0.7-TODO-273](release_v1_0_7.md#todo-273): **Guard the two workspace copies of shared cross-product
  helpers against silent drift.**
- **Context:** option (b) of [DECISION-v1.0.7-TODO-273](COMPLETED_DECISIONS.md#DECISION-v1.0.7-TODO-273) is committed
  (b7b23eaf). The ruling's revisit-if was "a full-fit check of another `weighted_crossprod()` caller differs
  bit-for-bit". No full fit differed. The robust fits (6,300 fixtures) and four other callers (Poisson IRLS, logistic,
  log/identity binomial, OLS HC2 sandwich; 3,008 fixtures) were identical with both flag sets. At the helper level,
  `-O2` was identical on 33,277 comparisons. With native flags, 15 of 33,277 differed. All 15 had NaN/Inf weights and
  `middleRows` / `middleCols` inputs, where the columns start at different alignments. Only NaN entries differed: the
  sign bit (`7ff8…` against `fff8…`), and with R `NA` weights, `NA` in one version and a plain NaN in the other. Finite
  entries were identical, and a contiguous unaligned `Map` showed no difference. GCC orders the vectorized dot
  product's operands differently in the two inlining contexts, which matters only when NaNs meet.
- **Options:**
  - (a) Accept it and keep option (b) as committed. Record that "bit-identical" holds for finite results, and for NaN
    results only up to sign and payload. Consequence: no code change. A caller that passes NaN or `NA` weights with a
    block X, natively built, may return NaN where it returned `NA` (`is.na()` is TRUE for both; `is.nan()` differs).
    No checked full fit reaches this: robust and the GLM kernels refuse or never form NaN weights. Callers that pass
    `middleRows` blocks (`fast_clogit_plus_glmm.cpp`, `fast_logistic_glmm.cpp`) were not checked.
  - (b) Restore the inline column-major body in `weighted_crossprod()` and keep `weighted_crossprod_colmajor_into()`
    only for the robust loop, guarded against the inline body by `cpp_tests/crossprod_copies/`. Consequence: every
    other caller's code is as before, and a second body returns, under the guard (the shape of the rejected option (a)
    of DECISION-v1.0.7-TODO-273).
  - (c) Revert to option (a) of DECISION-v1.0.7-TODO-273 (robust copy back in `irls_crossprod_workspace.h`).
    Consequence: as (b), and it reverses the owner's ruling.
- **Evidence (agent, 2026-12-15):** counts, fixtures, callers not checked and timing are in the TODO. Robust `"M"` was
  12-17% faster at 40×2 and 7-10% at 1,000×5 (mostly v1.0.7-TODO-268). Poisson 200×5 was within noise (+0.41%,
  −0.05%), against an old-against-old control of +2.51% and +1.88%. `test_crossprod_copies` passed 2 of 2 tests. Its
  inputs do not hit the native NaN case, so the guard does not catch this difference.
- **Reachability (2026-12-16, Claude, by reading the callers):** only two callers pass row blocks:
  `fast_logistic_glmm.cpp` ~L322 and `fast_clogit_plus_glmm.cpp` ~L402 (`middleRows`). The others pass whole matrices,
  `Map`s or contiguous `Ref`s, which showed no difference. At both block callers the weights are formed in C++ as
  mu(1 - mu) from a plogis of eta, so they lie in [0, 0.25]. They are NaN only if eta is, and eta cannot carry R's `NA`:
  every `missingness_method` (`"impute"`, `"drop_column"`, `"error"`) keeps `NA` out of X. An `Inf` covariate can still
  reach X until v1.0.7-TODO-83 lands (ruled 2026-12-16: refuse at entry, [DECISION-v1.0.6-TODO-317](COMPLETED_DECISIONS.md#DECISION-v1.0.6-TODO-317)). It makes freshly computed NaNs, which carry no
  `NA` payload, so only the sign bit could differ. R cannot see the sign bit (`is.na()`, `is.nan()` and `identical()`
  ignore it), and that Hessian is NaN in both versions anyway. So no reachable path turns `NA` into `NaN`. That matters
  because `unified_api_family_wald_asymp.R` ~L244 does tell an `NA` SE from a NaN one.
- **Recommendation (agent):** (a). The difference is only the sign or payload of a NaN, in native builds, with
  non-finite weights. No fitted value, SE or finite entry changed in any check.
- **Raised:** 2026-12-15, by the agent verifying the DECISION-v1.0.7-TODO-273 (b) implementation.

<a id="DECISION-v1.0.7-TODO-219"></a>
### DECISION-v1.0.7-TODO-219: Calibration study: should low-yield cells (results finite in under half the replicates) fail the gate, and at what floor?

- **TODO:** [v1.0.7-TODO-219](release_v1_0_7.md#todo-219): **The calibration gate does not track yield: cells whose p-value
  or CI is NA in every replicate are silently untested, and the roster plans procedures some classes never support.**
- **Context:** the gate tests a cell only on its finite results (at least 30), so a cell whose p-values or CIs are mostly NA
  drops out unseen. v1.0.7-TODO-219 (2026-12-02, agent, uncommitted) stopped planning the tasks classes declare never
  estimable and added a low-yield report: a cell with at least 30 replicates whose finite p-value share, or (null cells of a
  procedure with a CI) finite CI share, is below 0.5 is listed in `low_yield_summary.csv`, the summary's "Low yield"
  section and the README's `low-yield.md`. It is reported only; `analyze_calibration_study.R --gate-yield` also counts
  these cells in `gate_failures.txt` (the number the workflow's Gate verdict fails on), and `--min-yield` sets the floor.
  The workflow passes neither flag today.
- **Options:**
  (a) Report only (current default). The campaign's verdict is unchanged; low yield is visible on its own README page and
  in the summary line, but a class that silently stops producing results does not turn the campaign red.
  (b) Gate at 0.5: add `--gate-yield` to the workflow's analyze step. A low-yield cell fails like a size / coverage
  failure. Needs a way to exempt the by-design low-yield cells first (a yield exemption list, not built yet, or roster
  skips), or the campaign is red for known reasons: e.g. KMDiff's small-arm Wald and LogBinomial's boundary NAs.
  (c) Gate with a lower floor (e.g. 0.2, `--min-yield 0.2 --gate-yield`), so only near-total loss fails, and report the
  0.2-0.5 band.
  (d) Gate only cells that fall from adequate yield in the previous campaign (a regression check). Needs a comparison
  against the previous campaign's statistics; not built.
- **Evidence:** re-analysis of campaign 2026-11-15-e36c7710 with the new code: 1,499 low-yield cells at floor 0.5, of which
  1,254 belong to tasks the new roster no longer plans. The remaining 245 would fail under (b): LogBinomial Wald `~.` 101
  (NA at boundary MLEs by design, v1.0.7-TODO-7), BetaRegr rand `~1` 62 (fixed since that campaign's pin), KMDiff Wald 44
  (small treated arm, by design since v1.0.6-TODO-225), KKCondAdjCat 26 (bug, v1.0.7-TODO-220), CMH Wald 6 (design no
  longer planned), KKCondLogitGLMMOneLik 6 (v1.0.7-TODO-21). Size / coverage gate unchanged (177 failing cells before and
  after, same accepted file).
- **Local validation (2026-12-12).** Replayed wave 63 of `2026-11-15-e36c7710` (results commit `d31748b2`) using
  `analyze_calibration_study.R --final --min-yield 0.8`, the archived `stats/`, `plan.csv` and
  `summary/convergence_summary.csv`, and the checkout's accepted ledger. The comparison uses the screening yield shares
  from the null and power summaries and counts cells already failing size or coverage only once. The 3,807 archived
  cells matching today's procedure exclusions are treatment-only stereotype (1,467), dependent-censoring transform
  randomization (558), and fractional-logit score, LR or gradient (1,782).

  | Yield floor | Archived cells below floor | After those procedure exclusions | Extra gate failures on the unfiltered archive |
  |---|---:|---:|---:|
  | 10% | 4,152 | 345 | 4,147 |
  | 20% | 4,208 | 401 | 4,203 |
  | 50% | 4,540 | 733 | 4,533 |
  | 80% | 4,709 | 902 | 4,700 |

  The report-only replay had 822 failing cells. Rerunning with `--min-yield 0.2 --gate-yield` produced 5,025,
  matching the 4,203 additional cells in the table. Even at 10%, 100 archived Kaplan–Meier median-difference
  Wald cells fall below the floor. At 20%, all 148 flagged cells for that procedure have nominal n = 50.
  These counts describe the archived fits and roster. The focused synthetic and roster tests passed locally.
- **Recommendation (agent).** Use the 50% report-only default for the next campaign. Review that campaign's report
  for unexpected low yield and quantify the cells with documented data-dependent behavior before adopting a gate.
- **Raised:** 2026-12-02, by the agent implementing v1.0.7-TODO-219.

<a id="DECISION-v1.0.7-TODO-262a"></a>
### DECISION-v1.0.7-TODO-262a: Close five compiled-code TODOs whose audit ids cannot clear, and dismiss those ids?

- **Question:** for each row below, close the TODO and dismiss its audit id (A), or keep the TODO open (B)? One answer can
  cover all five rows, or name the rows that differ.

| TODO | Audit id | Function | Targeted cost, before and now | Why the audit still lists it (2026-12-22) |
|---|---|---|---|---|
| [v1.0.7-TODO-262](release_v1_0_7.md#todo-262) | `compiled-code-d7104560b` | `fast_probit_regression_internal` | 6 allocations per IRLS iteration; now none found | `malloc` x3, inlining x30 |
| [v1.0.7-TODO-266](release_v1_0_7.md#todo-266) | `compiled-code-da38c7650` | `FixedOrdinalRegression::operator()` | 2 `exp` per logit cutpoint; now 1 | vectorization x7, inlining x1 |
| [v1.0.7-TODO-269](release_v1_0_7.md#todo-269) | `compiled-code-dbe5ec6b8` | `FixedOrdinalRegression::hessian` | 3 `exp` per logit cutpoint; now 1 (3 allocations per call kept by design) | `operator new` x3, vectorization x30, inlining x2 |
| [v1.0.7-TODO-274](release_v1_0_7.md#todo-274) | `compiled-code-d0387a1c6` | `fast_logistic_regression_impl`, `run_irls` lambda | 5 allocations per IRLS iteration; now none found | `malloc` x6, vectorization x30, inlining x15 |
| [v1.0.7-TODO-275](release_v1_0_7.md#todo-275) | `compiled-code-df303568a` | `edi_fast_s::i_step` | LDLT storage allocated on every I-step; now none | vectorization x5, inlining x2 |

- **Why it needs a ruling:** the changes are merged, and each TODO waits for the next compiled-code run to stop reporting
  its id. Runs 50483937951 (2026-12-19) and 51098138414 (2026-12-22) contain all five changes, and the second lists all
  five ids. An id belongs to the function, not to the cost, and stays open while any detector other than libm fires. The
  vectorization and inlining remarks therefore keep it open whatever happens to the targeted cost.
- **A. Close and dismiss.** Tick the TODO and add its id to `metadata/audits/DISMISSED_DECISIONS.md` with the evidence
  below. The id then stays hidden for that function, including for a later real regression.
- **B. Keep open.** The id stays off the open-decisions issue because an open TODO cites it, but no source change planned
  here clears it.
- **Recommendation (agent):** A for all five.
- **Separate follow-up, not needed for this ruling:** the detector counts an allocation as "in a loop" when it lies between
  a backward jump and its target, even if it cannot repeat. Counting only calls on a control-flow cycle would remove such
  false reports for every function, but it would not clear any of these five ids.
- **Related id without a TODO:** `compiled-code-d0a2f4b8c` (`cdf_pdf_fpdf`, the link helper the ordinal Hessian calls;
  first seen 2026-12-19: `exp` x5, vectorization x3, inlining x3). Dismiss it, or open a TODO? In portable builds its
  probit branch computes the same `exp` twice; reusing it was bit-identical on 1.2 million points (except the sign of a
  NaN) but has not been timed or tested in full fits.
- **Earlier rulings that point to A:** [DECISION-v1.0.7-TODO-269](COMPLETED_DECISIONS.md#DECISION-v1.0.7-TODO-269) says to dismiss a repeat report of the three pre-loop allocations, and
  [DECISION-v1.0.7-TODO-268](COMPLETED_DECISIONS.md#DECISION-v1.0.7-TODO-268) says to dismiss a repeat report that comes only from the detector's backward-jump ranges.
  [DECISION-v1.0.7-TODO-262](COMPLETED_DECISIONS.md#DECISION-v1.0.7-TODO-262) says to close v1.0.7-TODO-262 on its native timing once integrated. [DECISION-v1.0.7-TODO-275](COMPLETED_DECISIONS.md#DECISION-v1.0.7-TODO-275) keeps the LDLT reuse, and its TODO
  says to dismiss a repeat report of same-size resize `malloc` sites only. None of them covers the vectorization and
  inlining remarks, so no id was dismissed.

Evidence per id (agent, 2026-12-23). "Installed build" is the owner's native unity build; the audit's own library was not
inspected.

- **`compiled-code-d7104560b` (probit):** `malloc` and `operator new` calls made from EDI.so in the installed build stay
  flat from 1 to 6 iterations at 200x5 and 1,000x5 (50 each) and do not rise at 400x12 (50, then 37). The calls the
  detector counts (1 there, 5 in a local `-O2 -g` build) cannot repeat: they are setup or result code.
- **`compiled-code-da38c7650` (ordinal objective):** `exp` calls per logit cutpoint, counted at run time, went from 2 to 1
  at `-O2`; the installed build makes 1. The audit counts `exp` call sites, x10 before and after, so it cannot see this.
  Probit was not fused (about 1.3 calls per cutpoint), because sharing its exponent would change results.
- **`compiled-code-dbe5ec6b8` (ordinal Hessian):** `exp` calls per logit cutpoint went from 3 to 1 at `-O2`. The three
  `operator new` sites each run once per call, before the observation loop (installed build, n = 5,000); reusing those
  vectors was measured slower and dropped.
- **`compiled-code-d0387a1c6` (logistic):** `malloc` calls in the installed build are the same at caps of 1 to 8
  iterations (61 cold, 92 with the smart cold start). With up to 27 step halvings they do not grow, apart from one step of
  8 that matches the once-per-pass Newton check. The audit's count went from 5 to 6 across the change.
- **`compiled-code-df303568a` (fast-S I-step):** in the installed build `i_step` made no allocation in 50 calls, and the
  search makes 11.0 to 11.3 per start at p = 5 (19.0 before, as recorded in the TODO). The audit's own `malloc` count for
  it went from 1 to none.

- **Raised:** 2026-12-23, by the agent working v1.0.7-TODO-262; extended the same day for v1.0.7-TODO-266,
  v1.0.7-TODO-269, v1.0.7-TODO-274 and v1.0.7-TODO-275.

<a id="DECISION-v1.0.7-TODO-253"></a>
### DECISION-v1.0.7-TODO-253: Scope of the native QR tolerance change

The common R path now checks rank on a centred and scaled copy. The native inference selector
still uses the machine-precision cutoff plus an R prune to enforce the inference tolerance.
The two design-side selectors use their own tolerances and selection orders. Modifying them could
change designs and regenerated randomization assignments on near-collinear inputs.

- **A. Change the inference selector first.** Add an explicit relative residual tolerance,
  preserving the required/design order, then remove the R prune after validating old and new
  rank-deficient fixtures. Keep the design-side rank policies for independent benchmarking.
- **B. Standardize the design-side selectors at the same time.** Baseline the affected design and
  permutation matrices and confirm which changed assignments are intended.

Recommendation: A. The inference and design-side changes have different compatibility consequences.

**Update 2026-12-23 (agent).** The inference part, common to both options, is written: the kernel takes `tol` and the
R prune is gone (needs the owner's rebuild). What is left to rule on is whether the design-side selectors should adopt
the shared rule (B) or keep theirs (A).

**Evidence 2026-12-23 (agent).** Share of random matrices (500 per row, n 10 to 100, 2 to 6 covariates plus any added
columns) on which the shared rule (unit-norm copy, tol 1e-7, design order, no intercept) selects different columns from
`find_independent_cols()` (KK14 / KK21 / Atkinson subject data, 1e-12) and `find_independent_cols_int()` (Atkinson
draws, Eigen default). "Count" is the share where the number of columns differs too.

| Covariates | `find_independent_cols` differs (count) | `find_independent_cols_int` differs (count) |
|---|---|---|
| independent, unit scale, scales 1e-3 to 1e3, or offset 1e5 | 0% | 0% |
| independent, scales 1e-8 to 1e8 | 26.2% (26.2%) | 3.2% (3.2%) |
| independent, one column in units of 1e-13 | 100% (100%) | 0% |
| independent, offset 1e8 on two columns | 100% (100%) | 100% (100%) |
| exact duplicate, or full dummy set | 0% | 0% |
| exact linear combination | 82.4% (0%) | 81.0% (0%) |
| near-collinear, relative noise 1e-13 | 49.2% (0%) | 100% (100%) |
| near-collinear, 1e-12 | 57.2% (13.2%) | 100% (100%) |
| near-collinear, 1e-11 to 1e-8 | 100% (100%) | 100% (100%) |
| near-collinear, 1e-7 | 63.4% (63.4%) | 63.4% (63.4%) |
| near-collinear, 1e-6 to 1e-3 | 0% | 0% |

- On the exact linear combinations the number of columns is the same and only the choice differs (design order against
  largest pivot). On the 1e8 offset the shared rule without an intercept is the one that drops independent columns;
  with an implicit intercept (centred copy) it agrees with both selectors there (0%), but it then drops one column of
  every full dummy set, which both selectors keep (100% differ).
- The two selectors also disagree with each other: 100% at 1e-13, 86.8% at 1e-12, 100% on the 1e-13-units column.
- Not measured: how many assignments would change, or how often real designs have such covariates. Only the unscaled
  selector input was simulated; `find_independent_cols()` also runs on standardized columns.

<a id="DECISION-v1.0.7-TODO-244"></a>
### DECISION-v1.0.7-TODO-244: Standard errors for KK mixed models

The native count GLMM uses the larger finite model and pair-clustered CR3 SE for Wald inference.
The delete-unit jackknife is still separately selectable. Ordinal uses model information and exposes
a separate jackknife Wald procedure. Its native path can discard the estimate when the variance is
unavailable.

On eight n = 50 null fixtures per outcome, jackknife SE was larger for 3 count and 7 ordinal fits.
The largest increases were 20.2% and 14.0%, respectively. These are SE comparisons; size and
coverage need their own study. Applying the rule to ordinal Wald also adds one refit per pair.

- **A. Keep the current defaults.** Continue documenting each Wald target, including the
  separate ordinal jackknife.
- **B. Add a delete-unit jackknife floor to ordinal Wald.** A valid point estimate plus either positive
  finite model or jackknife SE suffices.
  If neither SE is usable, retain a valid point estimate and report Wald as unavailable.
  A failed or separated point fit would still be refused.

Recommendation: A for v1.0.7. In the local n = 50 study (400 trials per design), the ordinal
floor reduced null rejection from 18/400 to 8/400 in the fully paired design and from 27/399 to
10/399 on KK14. Ordinal Wald availability was identical under both rules. The study observed no case
where a usable jackknife SE could rescue a missing model SE. See the [simulation results](release_v1_0_7.md#todo-244).

<a id="DECISION-v1.0.7-TODO-184"></a>
### DECISION-v1.0.7-TODO-184: Bootstrap p-values and `InferenceContinLin` with too many parameters per unit: refuse (NA with a warning) or only warn?

- **TODO:** [v1.0.7-TODO-184](release_v1_0_7.md): **Anti-conservative tests: type-I error above 0.10 at alpha = 0.05 in 61
  class x method cells.**
- **Context:** three procedures reject far too often when covariates are many for the sample, and none of it is a coding
  error: the randomization bootstrap on matched designs, the m-out-of-n bootstrap, and `InferenceContinLin`'s Bayesian
  bootstrap and classical SE. Sizes reach 0.4-0.9 at a nominal 0.05. The randomization test holds its level on the same data.
- **Evidence:** in the TODO (status 2026-12-23).
- **Options:**
  - (a) Refuse, with a warning band below the limit: NA with a classed warning that points to `edi_randomization()`.
    - Randomization bootstrap: above a covariates-per-unit limit (starting point 0.2, warning from 0.1).
    - m-out-of-n: when most resamples cannot identify all the model's coefficients (a rank check, no threshold to tune).
    - `ContinLin`: the Bayesian bootstrap is NA where the default Wald already is, and above a parameters-per-subject limit;
      the default Wald gets a warning; an explicitly requested classical SE only warns.
    Some p-values users get today become NA (NEWS entry).
  - (b) Warn only. No result is lost, but p-values that are wrong 40-90% of the time are still returned.
  - (c) Document only.
- **Recommendation (Claude):** (a). The limits are starting points and must be set from a calibration grid first.
- **Raised:** 2026-12-23 by Claude (v1.0.7-TODO-184).

<a id="DECISION-v1.0.7-TODO-164"></a>
### DECISION-v1.0.7-TODO-164: Source tarball at 4.88 MB (CRAN limit 5 MB) and macOS tests at 38 min: what leaves the shipped tests?

- **TODO:** [v1.0.7-TODO-164](release_v1_0_7.md#todo-164): **R CMD check time and package size budgets.**
- **Context:** the budget job of R-CMD-check run 49926957723 (07f89a8a, 2026-12-16) measured the source tarball at
  4.88 MB on macOS (4.87 MB ubuntu-devel), against a CRAN hard limit of 5 MB and an 8-week median of 3.02 MB. macOS
  `tests_s` was 38.0 min (median 15.0), `examples_s` 306 s (median 55) and `check_s` 95.5 min (median 48.3).
  Estimated from the tracked files with `.Rbuildignore` applied (per-file zlib, about 1.25x the real tarball), growth
  since late November (b5a75770): `tests/testthat` +0.58, `R/` +0.50, `src/` +0.37, `inst/extdata` +0.36 (the
  v1.0.7-TODO-16 table), `man/` +0.16. `tests/testthat` went from 413 to 587 files, mostly the robust-SE work: golden
  fixtures `glm_sandwich_parts_golden.R` (30 kB compressed), `robust_se_df_goldens_*.R` (6 files, 95 kB) and
  `unified_api_class_support_frozen.R` (22 kB).
- **Already done (agent, 2026-12-18):** `calibration_measured` is now shipped as `.csv.xz` (xz -9e). Same CSV text,
  231 kB instead of 358 kB, so the tarball shrinks by about 0.13 MB, to roughly 4.75 MB. That is still within 0.25 MB
  of the limit.
- **Options:**
  - (a) Move the robust-SE golden / parity suites (`test-robust-se-df-parity-*`, `test-glm-fitters-sandwich-parts.R`,
    their `helper-*` and `fixtures/`) to `R/dev_tests/testthat_bulk/` (not shipped; still run in the bulk CI
    shards). Saves roughly 0.2-0.3 MB and part of the test time. The shipped suite keeps a smaller smoke check of each
    tier.
  - (b) Option (a) plus a per-file test-time cap for the shipped suite (e.g. move any file over 30 s on the macOS leg
    to the bulk suite). This also addresses `tests_s` and `check_s`.
  - (c) Accept the new baselines and record the reason. The tarball stays near the limit, and the next large feature
    could push it over.
- **Recommendation (agent):** (b). The size and time growth share a cause, and the bulk suite already exists for
  exactly this purpose.
- **Raised:** 2026-12-18 by Claude, from the budget job of run 49926957723.

<a id="DECISION-v1.0.7-TODO-148c"></a>
### DECISION-v1.0.7-TODO-148c: Confirm the two test expectations changed with the ordinal L-BFGS tolerance

- **TODO:** [v1.0.7-TODO-148](release_v1_0_7.md#todo-148): **Cumulative-link R6 classes stop short of the MLE, and the PPO
  breakdown benchmark refits and overwrites the cache.**
- **Context:** `ordinal_fit_scaled()` now runs L-BFGS at `tol = 1e-14` (DECISION-v1.0.7-TODO-148a), and two existing
  tests failed; the agent changed them:
  (1) `testthat_bulk/test-ordinal-classes-treatment-estimates-match-polr-and-share-a-sign-convention-reference.R` compared
  the classes (default formula, which keeps covariate `x`) with `MASS::polr(y ~ w)`; it now uses `polr(y ~ w + x)`.
  (2) `testthat_bulk/test-ordinal-adjcat-contratio-uncentred-covariates-reference.R` "well-scaled data are passed through
  bit-identically" now compares with the kernel called at the ordinal tolerance (`ORDINAL_LBFGS_TOL`,
  `ORDINAL_LBFGS_MAXIT`) instead of its default one. (A third change, to the continuation-ratio multistart mock, was
  needed only for the Newton polish and was reverted with it.)
- **Options:** (a) keep both changes; (b) revert some and change the code instead (e.g. exempt pass-through fits from
  the tight tolerance, which keeps (2) as it was but leaves those fits short of the MLE).
- **Evidence:** (1) on the test's fixture the MLE of the model the class fits is `clm(y ~ w + x)` = 0.8265462;
  `polr(y ~ w)` is 0.8315814; the old EDI value 0.8266124 was within the test's 5e-3 tolerance of the wrong reference
  by chance. (2) test mechanics, not results. Both pass with the changes.
- **Recommendation (agent):** (a).
- **Raised:** 2026-12-07, by the agent implementing v1.0.7-TODO-148.

<a id="DECISION-v1.0.7-TODO-102"></a>
### DECISION-v1.0.7-TODO-102: HC2-HC5 with a unit at leverage 1: NA for the whole Wald result (today), a zero contribution from that unit, or HC1?

- **TODO:** [v1.0.7-TODO-102](release_v1_0_7.md#todo-102): **Real-data crash corpus.**
- **Context:** the robust-SE default (DECISION-v1.1.0-TODO-294) made HC2 the Wald SE of the linear and GLM classes.
  The plan (`hc_sandwich_standard_errors_all_classes.md`, "Leverage of 1") says HC2-HC5 return NA with reason
  `"leverage_one"` when any unit has h_ii = 1, and `robust_sandwich_engine.cpp` does that. On real trials this is
  common: a factor level or missingness indicator held by one subject gives that subject leverage 1. Reviewing CI
  run 49926957500 (07f89a8a) against the 1.0.5-based baseline, 90 calls (asymptotic p-value and CI) that used to
  return a value now return NA for `leverage_one`. Affected: `InferenceContinOLS` (28), `InferenceContinLin` (26),
  `InferenceIncidRiskDiff` (8), `InferenceIncidLogRegr` (6), and the G-computation, Poisson-family, probit and
  negative-binomial classes (2-4 each). Trials: all 8 outcomes of `STAR`, three outcomes of `laryngoscope`,
  `mosaicData::HELPrct`, `hamlet::orxwide`, `opt`, `indo_rct`, `strep_tb`, `tanf` and 4 more (23 outcomes of 12 trials).
- **Options:**
  - (a) Keep NA (the plan's rule, today's behavior). The user must pick `se_type = "HC1"` or `"classical"`, or drop
    the covariate. Consequence: OLS and Lin Wald results stay NA on Project STAR and the other trials above.
  - (b) A unit at leverage 1 contributes zero to the meat. Its OLS residual is exactly 0, so HC0 and HC1 already give
    it zero contribution; HC2-HC5 have 0/0 there. This is the unit-level version of the CR2 / CR3 rule ruled in
    [DECISION-v1.1.0-TODO-294c](COMPLETED_DECISIONS.md#DECISION-v1.1.0-TODO-294c) (an all-zero I - H_gg block
    contributes zero, as in `clubSandwich`), and `leverage_one_units` is still reported. Consequence: the 90 calls get
    values again. The SE ignores the unidentified unit, which only informs its own dummy.
  - (c) Fall back to HC1 for the whole SE with a classed warning naming the units. Consequence: values return, but
    the SE type depends on the data.
- **Evidence:** status transitions from the refreshed baseline (`R/dev_tests/ci/real_data_crash_corpus_baseline.csv`)
  against HEAD's. The engine (`edi_sandwich::compute_robust_sandwich`) sets the whole meat to NaN when
  `leverage_one_units` is non-empty and no `one_minus_h_floor` is given.
- **Recommendation (agent):** (b). It matches the owner's cluster-level ruling 294c and the exact residual at h = 1,
  and gives values where HC0 / HC1 already do. If chosen, the plan's "Leverage of 1" paragraph, the engine and the
  classed-reason tests change together, and NEWS says the 90 real-data calls return values.
- **Raised:** 2026-12-18 by Claude, from the v1.0.7-TODO-102 review of the first runs on `main`.

<a id="DECISION-v1.0.7-TODO-55"></a>
### DECISION-v1.0.7-TODO-55: `betareg` calls: how to start, and what the fallbacks return

- **TODO:** [v1.0.7-TODO-55](release_v1_0_7.md#todo-55): **Every `betareg` call in EDI fails, so the beta fits silently
  fall back to OLS on logit(y).**
- **Context:** the TODO offered "drop `start`, or pass a complete start". The agent dropped `start` at all three
  call sites (`betareg` then uses its own default start). It also found that the two `helper_glm_fit.R` fallbacks
  returned `b = coef(fit)`, which includes `(phi)`, so `b` had one entry more than `ncol(X)`; `b` is now the mean
  coefficients only (`phi` was already returned separately). The existing test
  `test-fast-beta-regression-cpp-fallback-chain-reference.R` was changed to expect that.
- **Options:** (a) keep as built; (b) pass a complete start (mean coefficients from the logit-OLS fit, then `phi`) so
  the EDI start value `start_phi` still has an effect in the fallback; (c) keep `(phi)` in `b` as before (the old
  test asserted it, but the path never ran, because every call failed).
- **Evidence:** on betareg 3.2.6 a bare `start = list(phi = 10)` stops with "initial value in 'vmmin' is not finite";
  without `start` the fits match a direct `betareg` call (new test, 10 pass). `DESCRIPTION` requires betareg >= 3.2-6.
  The `start_phi` argument of `fast_beta_regression()` / `fast_beta_regression_with_var()` now reaches the C++ fit only,
  not the fallback.
- **Recommendation (agent):** (a).
- **Raised:** 2026-12-07, by the agent fixing v1.0.7-TODO-55.

<a id="DECISION-v1.0.7-TODO-41"></a>
### DECISION-v1.0.7-TODO-41: Option matrix: three strong-effect cells fail for fixture reasons, not wrong output: change the fixture, skip the check on separated fits, or accept?

- **TODO:** [v1.0.7-TODO-41](release_v1_0_7.md#todo-41): **Option-matrix (data-shape) tests.** Its last step before the
  nightly matrix step can gate is triaging four `strong_effect_detected` cells (a finite p-value not below 0.05 on the
  "strong" fixture).
- **Context (triage 2026-12-07, current tree, `load_all(compile = FALSE)`):** one cell is a defect, filed as
  v1.0.7-TODO-258 and listed as a known issue (`InferenceCountKKCondPoissonOneLik`, KK21, randomization: diverged
  draw fits). The other three give a correct answer for their data:
  (1) `InferenceIncidLogRegr`, `fixed_blocking` incidence, default (Wald) p = 0.998: the fixture is quasi-completely
  separated (20 of 40 fitted probabilities 0 or 1, estimate 30.7; the class warns that Wald is not meaningful).
  Randomization p = 0.002 and bootstrap p = 0.004 on the same data. Hauck-Donner.
  (2) `InferenceOrdinalPropOddsRegr`, `fixed_blocked_cluster` ordinal, randomization p = 0.31 (r = 101) / 0.19
  (r = 999): the observed fit is separated (estimate 34.5), so the statistic diverges.
  (3) `InferenceContinLin`, `fixed_cluster` continuous, randomization p = 0.078 / 0.056: the estimate is right (3.01,
  true 3), but the design has only 10 clusters (5 treated, 252 assignments, smallest p about 0.01) and the exact
  cluster test is underpowered.
- **Options:** (a) change the fixture: a "strong" effect that does not separate (e.g. incidence 0.8 / 0.2 instead of
  0.9 / 0.1, ordinal shift 2 instead of 3) and more clusters for the cluster designs (e.g. 16); results of every
  strong cell move; (b) skip `strong_effect_detected` when the fit warned about separation (cells 1-2), and allowlist
  cell 3 as a power limit; (c) accept all three with known-issue rows (each needs an open TODO under the
  calibration-acceptance rule, so a new "accepted limitation" TODO or this decision); (d) a mix, e.g. (a) for the
  separation cells and (c) for the cluster cell.
- **Evidence:** the per-cell numbers above; `run_public_argument_data_shape_matrix.R` reruns of the four cells (all
  reproduce); KK21 cell draws in v1.0.7-TODO-258.
- **Recommendation (agent):** (a): the check exists to catch real power loss, which these cells do not show; a
  fixture that separates or has 10 clusters makes the check fail for the wrong reason.
- **Raised:** 2026-12-07, by the agent triaging v1.0.7-TODO-41.

<a id="DECISION-v1.0.7-TODO-40b"></a>
### DECISION-v1.0.7-TODO-40b: Which Python result keys should be standardized?

- **TODO:** [v1.0.7-TODO-40](release_v1_0_7.md#todo-40).
- **Context:** `b` and `coefficients` can name the same coefficient vector. `XtWX`, `fisher_information` and
  `vcov` can describe different quantities. In particular OLS returns the raw crossproduct and a separate residual-
  variance estimate, while Cox returns a covariance matrix and can also return information.
- **Options:** (a) Adopt `coefficients` and `covariance` where those quantities are present. Use `information` only for
  genuine information matrices and retain a distinct `design_crossproduct` for an unscaled normal-equation matrix.
  Preserve component-specific vectors and other diagnostics. (b) Standardize coefficient naming only and continue
  to document each kernel's matrix keys.
- **Recommendation:** (a), with per-kernel mapping tests that assert numeric identity and keep coefficient dimensions,
  information and covariance distinct. Legacy key access lasts through the transition release.
- **Raised:** 2026-12-03, during the Python public API inventory.

<a id="DECISION-v1.0.7-TODO-40a"></a>
### DECISION-v1.0.7-TODO-40a: How should Python callers opt into zero-based indices?

- **TODO:** [v1.0.7-TODO-40](release_v1_0_7.md#todo-40).
- **Evidence:** 40 of the 64 public stub functions have a positional index currently interpreted as one-based.
  This includes 39 signatures with `fixed_idx`, four with `j`, and one with `j_treat`, with overlap. Five GLMM
  functions already take zero-based `j_T`. The Clayton kernel also takes zero-based `pair_idx` and `singleton_rows`.
  An input such as `fixed_idx=[1]` is valid in both bases and names different parameters, so callers must identify
  the base explicitly during the transition.
- **Options:** (a) Add one keyword-only opt-in to the new schema on affected public functions, keep legacy calls valid
  with deprecation warnings for one release, and switch the default at the next minor release. (b) Expose the new
  conventions through a separately named Python namespace and deprecate calls through the legacy namespace before
  replacing it at the minor release.
- **Recommendation:** (a), with the conversion at Python's public binding boundary before validation and variance
  post-processing. Leave existing zero-based arguments in their current units. Keep legacy positional index meanings
  during the warning release. Confirm the minor version before switching defaults.
- **Raised:** 2026-12-03, during the Python public API inventory.



## v1.0.6

<a id="DECISION-v1.0.6-TODO-409a"></a>
### DECISION-v1.0.6-TODO-409a: Calibration planner: keep halving a dead unit's shards below 4 replicates, or rely on the 180-minute timeout alone?

- **TODO:** [v1.0.6-TODO-227](release_v1_0_6.md#todo-227): **Calibration planner: shards of slow units time out and the units get abandoned.**
- **Context:** owner decision 2026-11-22 took both fixes: halve a unit's shard after each timeout (down to 1 replicate)
  and give units that lost a shard a 180-minute job timeout (75 otherwise). A shard runs its replicates in parallel on 4
  cores and the first round is never cut by the 25-minute deadline, so a shard of 4 or fewer replicates lasts about as
  long as its slowest replicate (4-replicate `InferenceOrdinalKKCLMM` n = 1000 shards took up to ~66 min).
- **Options:** (a) keep the halving as built: going from 4 to 2 replicates only lowers the odds of drawing a slow
  replicate, and roughly doubles the number of jobs and their setup time; (b) stop halving at 4 replicates (one round on
  4 cores) and rely on the 180-minute timeout; (c) drop the halving entirely, timeout only.
- **Evidence:** dry run of the planner on the campaign 2026-11-15-e36c7710 files: 3 abandoned units return with 2-3
  replicates per shard (262 extra shards, all theirs); every other shard unchanged.
- **Recommendation (coordinator):** (b): the timeout does the work, and fewer jobs keep the waves faster.
- **Raised:** 2026-11-23, by the planner agent working on v1.0.6-TODO-227.

<a id="DECISION-v1.0.6-TODO-409b"></a>
### DECISION-v1.0.6-TODO-409b: Calibration planner: after three dead 1-replicate shards, abandon the whole unit or only those replicates?

- **TODO:** [v1.0.6-TODO-227](release_v1_0_6.md#todo-227): **Calibration planner: shards of slow units time out and the units get abandoned.**
- **Context:** under the new rule only dead 1-replicate shards count toward `--max-dead 3`. Three of them still abandon
  the whole unit, even if hundreds of its other 1-replicate shards finish.
- **Options:** (a) keep it: three single replicates that cannot finish in 180 minutes mean the unit is not
  calibratable at this cost; (b) abandon only the replicates that died (the cell is reported with fewer replicates,
  and its gate uses the replicates it has).
- **Evidence:** none yet; no unit has reached 1-replicate shards. (b) risks a biased replicate set if the slow fits
  are systematically different (compare v1.1.0-TODO-264, a bias measured on an abandoned unit's finished replicates).
- **Recommendation (coordinator):** (a) for now; revisit if a unit actually reaches it.
- **Raised:** 2026-11-23, by the planner agent working on v1.0.6-TODO-227.

<a id="DECISION-v1.0.6-TODO-403"></a>
### DECISION-v1.0.6-TODO-403: Objects saved under another EDI version keep their old method code: document only, warn on load, or rebind methods?

- **TODO:** [v1.0.7-TODO-100](release_v1_0_7.md#todo-100): **A saved design or inference object carries its own method code.**
- **Context:** R6 objects serialize their method closures. A design saved with `saveRDS()` under EDI 1.0.4 and
  restored under a later EDI runs the 1.0.4 methods, while new objects run the new ones; nothing tells the user.
  Saved designs already carry a version stamp (`get_edi_version_created()`), and `check_version_compat` exists.
- **Options:** (a) document it in `?Design` and the reproducibility vignette (saved objects reproduce the version
  that saved them; refit with a new object to use the new code); (b) (a) plus a warning on first use when the stamp
  differs from the installed version; (c) rebind methods to the installed class on load (objects then follow the new
  code, which breaks exact reproduction of the old allocations), with (a).
- **Evidence:** reported by the save-load docs-scenario agent as something it could not determine from the docs.
- **Raised:** 2026-11-22, coordinator, from the audit free-text sweep.

<a id="DECISION-v1.0.6-TODO-402"></a>
### DECISION-v1.0.6-TODO-402: How should audit-written bug tests skipped without a TODO be surfaced?

- **TODO:** [v1.0.7-TODO-99](release_v1_0_7.md#todo-99): **Audit-written bug tests that are skipped without a TODO never
  reach any issue.**
- **Context:** numerical-robustness merges bug tests behind `skip("open a release TODO for this")`; test-suite-health
  sees them as `unconditional-skip` in `mechanical.json`, but `audit_decisions.py` and issue #56 never list them, so
  17 sat untracked (now v1.0.7-TODO-87 / v1.0.7-TODO-88 / v1.0.7-TODO-89 / v1.0.7-TODO-90 / v1.0.6-TODO-197 / v1.0.7-TODO-91 / v1.0.7-TODO-92 / v1.0.7-TODO-93 / v1.0.6-TODO-198 / v1.0.6-TODO-199 / v1.0.6-TODO-200 / v1.0.6-TODO-201 / v1.0.7-TODO-94 / v1.0.7-TODO-95 / v1.0.7-TODO-96 / v1.0.7-TODO-97 / v1.0.7-TODO-98).
- **Options:** (a) have `audit_decisions.py` read test-suite-health's `unconditional-skip` findings as open mechanical
  findings, cleared when the skip names a release TODO; (b) a pre-push / CI gate that fails on any
  `skip("open a release TODO for this")`; (c) have the numerical-robustness audit file the TODO itself in its PR
  instead of the placeholder skip; (d) leave as is and rely on periodic sweeps.
- **Raised:** 2026-11-22, coordinator, from the audit free-text sweep.

<a id="DECISION-v1.0.6-TODO-367"></a>
### DECISION-v1.0.6-TODO-367: `InferencePropQuantileRegr` on exact 0/1: Smithson-Verkuilen squeeze, or warn / error (results change)?

- **TODO:** [v1.0.7-TODO-151](release_v1_0_7.md#todo-151): **Exact 0s and 1s in proportion outcomes: Beta's silent squeeze,
  QuantileRegr's eps clamp, and the cookbook's open-interval claim.**
- **Context:** `InferencePropQuantileRegr` clamps to `.Machine$double.eps` before the logit
  (`inference_continuous_quantile_regr.R:139`, `helper_math.R:26`), giving a "log-odds shift" of about +/-34 with
  p ~ 1e-117 at low / high tau, no warning. Same clamp in the rand kernel's `zero_one_logit_clamp`. Precedent:
  v1.0.6-TODO-24.
- **Options (results change; owner OK and NEWS needed):** (a) apply the Smithson-Verkuilen squeeze, as
  `sanitize_beta_response()` does for Beta; (b) warn on exact 0/1; (c) error on exact 0/1.
- **Raised:** 2026-11-21, docs-scenarios run 44883784401 (ds-proportion-44883784401-f2).

<a id="DECISION-v1.0.6-TODO-342"></a>
### DECISION-v1.0.6-TODO-342: `InferenceSuite`: down-weight or exclude rows that raised a separation / boundary warning?

- **TODO:** [v1.0.7-TODO-134](release_v1_0_7.md#todo-134): **The suite drops a valid exact p-value and CI when only the
  estimate is non-estimable, and keeps separated fits at full weight.**
- **Context:** on the incidence F9 repro, GComp RR (p = 0, CI 2.7e-10 to 7.6e-10) with its own separation warning
  stays `ok` at full weight in Combined Evidence (`inference_suite.R:1759-1771`).
- **Options:** (a) down-weight rows that raised a separation / boundary warning; (b) exclude them from the
  combination. The other half of the fix (keep the p / CI cells a class still returns when only the estimate stage is
  non-estimable) needs no decision.
- **Raised:** 2026-11-21, docs-scenarios run 44883784401 (ds-incidence-44883784401-f9).

<a id="DECISION-v1.0.6-TODO-340"></a>
### DECISION-v1.0.6-TODO-340: Retag the GLM / count-part coefficients `log_rate_ratio_conditional`?

- **TODO:** [v1.0.7-TODO-132](release_v1_0_7.md#todo-132): **Count estimand tags and the QuasiPoisson/RobustPoisson
  randomization-CI scale.**
- **Context:** `EDI_INFERENCE_ESTIMAND_TAGS` (`inference_class_registry.R:1621-1634`) tags Poisson, Quasi, Robust,
  NegBin, ZIP and HurdlePoisson `log_rate_ratio_marginal` but HurdleNegBin and ZINB `log_rate_ratio_conditional`,
  while every object reports `get_estimand() == "conditional"`; Combined Evidence groups by these tags.
- **Options:** (a) retag GLM / count-part coefficients `log_rate_ratio_conditional`, keeping `marginal` for true
  marginal estimands (e.g. PoissonKKGEE); (b) keep the current tags. The rest of the fix (treat Quasi / Robust as
  model-scale, drop the internal path from the message) needs no decision.
- **Raised:** 2026-11-21, docs-scenarios run 44883784401 (ds-inference-suite-44883784401-f2, -f8).

<a id="DECISION-v1.0.6-TODO-305"></a>
### DECISION-v1.0.6-TODO-305: Confirm that a one-level factor next to a two-level one (`list(dose = 1, arm = 2)`) now errors

- **TODO:** [v1.0.6-TODO-190](release_v1_0_6.md#todo-190) (ticked): **`DesignFixedFactorial` accepts a non-integer number of
  levels.**
- **Context:** the fix requires every factor to be a whole number >= 2. A single-level factor next to a two-level one
  was accepted before and pinned as accepted by
  `test-factorial-design-two-arm-mapping-balance-and-factor-validation-reference.R`; per the entry's "1 errors" it now
  errors, and that assertion was changed to expect the error.
- **Options:** (a) confirm (one-level factors error); (b) allow one-level factors again.
- **Raised:** 2026-11-21, by the agent that fixed the TODO (judgment call beyond the finding).

<a id="DECISION-v1.0.6-TODO-290"></a>
### DECISION-v1.0.6-TODO-290: Confirm KK `lambda` and `t_0_pct` allowed in the closed [0, 1]

- **TODO:** [v1.0.6-TODO-177](release_v1_0_6.md#todo-177) (ticked): **KK14/KK21 constructors accept `lambda` and `t_0_pct`
  outside [0, 1].**
- **Context:** the entry asked for 0 < lambda < 1; the fix keeps the endpoints legal: `lambda = 0` (never match) is
  used by `test-kk14-design-matching-threshold-early-phase-and-pair-invariants-reference.R`, and `lambda = 1` runs
  (matches whenever the reservoir is non-empty, 15 pairs of 30).
- **Options:** (a) confirm the closed [0, 1]; (b) tighten to (0, 1) and change the test.
- **Raised:** 2026-11-21, by the agent that fixed the TODO (judgment call against the entry's text).

<a id="DECISION-v1.0.6-TODO-238a"></a>
### DECISION-v1.0.6-TODO-238a: KK ordinal no-pair rule: decide from the observed design for every refit, or per redraw?

- **TODO:** [v1.0.6-TODO-238](release_v1_0_6.md#todo-238) (ticked): **Ordinal KK random-effects Bayesian bootstrap CI
  excludes the point estimate in the `~1` / `~1` KK21stepwise cell.**
- **Context:** implementing [DECISION-v1.0.6-TODO-238](COMPLETED_DECISIONS.md#DECISION-v1.0.6-TODO-238) (b), the
  `InferenceOrdinalKKCLMM*` and `InferenceOrdinalKKGLMM` classes decide "no matched pairs" once, at construction,
  from the observed design (`kk_ordinal_design_has_no_pairs()`, `R/EDI/R/helper_ordinal_mixed_fit.R`). That choice
  then applies to every refit of the object: randomization redraws, bootstrap and jackknife samples, and null fits.
  A redraw that happens to form pairs (or lose them) does not switch models.
- **Options:**
  - (a) keep it: one model per object, fixed by the observed design. Every resampled statistic is the same
    statistic as the observed one, which is what a randomization or bootstrap reference distribution needs.
  - (b) decide per refit: each redraw uses the sigma_b = 0 fit only if it has no pairs. The statistic would change
    definition across draws, mixing two models in one reference distribution.
- **Recommendation (coordinator):** (a).
- **Raised:** 2026-12-15, by the agent that implemented DECISION-v1.0.6-TODO-238 (b) (judgment call not in the ruling).

<a id="DECISION-v1.0.6-TODO-158"></a>
### DECISION-v1.0.6-TODO-158: Confirm the perfect-predictor detection's three judgment calls

- **TODO:** [v1.0.6-TODO-108](release_v1_0_6.md#todo-108) (ticked): **Detect perfect predictors in the inference covariates,
  drop them and warn.**
- **Judgment calls made by the implementing agent, for the owner to confirm or change:**
  1. ties drop the union (e.g. `y = 3z + 0.4 x1 + 1.5 w` drops z and x1), vs a deterministic single pick;
  2. the lazy re-run tracks the object's own `y`, not the design;
  3. covariate-ignoring classes skip the check (no warning there).
- **Context:** factor-dummy leaks in the component-formula filter are untested (kept in the TODO).
- **Raised:** 2026-11-18, by the implementing agent.

<a id="DECISION-v1.0.6-TODO-106"></a>
### DECISION-v1.0.6-TODO-106: Add `# checkmate-loose` opt-outs and put the explicit-defaults check in the pre-push hook?

- **TODO:** [v1.0.6-TODO-60](release_v1_0_6.md#todo-60) (ticked): **Audit every other checkmate assertion in `R/EDI/R/`.**
- **Context:** the static check `R/dev_tests/check_checkmate_explicit_defaults.R` flags 16 sites today, all
  loose but fine. It would need `# checkmate-loose: <why>` opt-outs at those sites before it can join the pre-push
  hook.
- **Options:** (a) add the opt-outs and gate pre-push on the check; (b) keep it a manual check.
- **Raised:** 2026-11-18, by the implementing agent.

<a id="DECISION-v1.0.6-TODO-74"></a>
### DECISION-v1.0.6-TODO-74: Jackknife on `DesignFixedBlockedCluster`: implement a stratified delete-one-cluster jackknife, fix the advice, or both?

- **TODO:** [v1.0.7-TODO-37](release_v1_0_7.md#todo-37): **The jackknife silently returns `c(NA, NA)` on
  `DesignFixedBlockedCluster`.**
- **Context:** on a blocking design `jackknife_block_size_gt_one_unsupported()` (`inference_all_abstract_non_param_boot.R`
  ~L1332) refuses every unit except block / permuted_block / observation_within_block / pair / matched_set, so
  `unit = "cluster"` (and `"auto"`) is refused before any layout is built. Needs a new statistical method.
- **Options:**
  - (a) implement a stratified delete-one-cluster jackknife (clusters as deletion units, blocks as strata, the existing
    `jackknife_stratified_layout()` machinery): the natural estimator, but needs a validity check and calibration;
  - (b) keep the refusal and change the advice: the cluster-independence warning on a blocked-cluster design should
    name `unit = "block"` only when there are enough blocks, and otherwise a cluster bootstrap / CR2 SE, never the
    model-based SE;
  - (c) both.
- **State 2026-12-23 (agent):** the message part of (b) is done (commit `444db56f`, in the installed build of
  2026-12-22). What is left to rule on is (a), and whether the advice should keep naming `unit = "block"` (see the
  z-reference numbers below). The refusal is now at `inference_all_abstract_non_param_boot.R` ~L392.
- **Evidence (2026-12-23, agent; scratch simulation, not package code).** OLS of y on treatment and block, clusters
  randomized 1:1 within fixed blocks, normal errors, ICC 0.2, 20 subjects per cluster unless stated, 10,000 replicates
  per row. "Stratified" deletes one cluster at a time and uses the package's own `edi_jackknife_bias_variance()` with
  blocks as strata and t with sum_h (n_h - 1) df (the rule of DECISION-v1.0.6-TODO-231d). "Block" is today's
  `unit = "block"`; its z interval is what the package reports, the t (blocks - 1) interval is for comparison.
  Refits matched `lm` to 1e-15 and the block SE matched the installed package. SE columns are mean SE / true SD.
  Monte Carlo SE: coverage 0.002 to 0.003, true SD 0.7%.

  | Setting | Blocks | Clusters per block | Stratified SE | Stratified coverage | Block SE | Block z coverage (current) | Block t coverage |
  |---|---|---|---|---|---|---|---|
  | equal sizes | 4 | 2 | 0 | none | 0.92 | refused | 0.951 |
  | equal sizes | 6 | 2 | 0 | none | 0.95 | 0.898 | 0.951 |
  | equal sizes | 12 | 2 | 0 | none | 0.97 | 0.923 | 0.949 |
  | equal sizes | 4 | 4 | 1.07 | 0.956 | 0.91 | refused | 0.947 |
  | equal sizes | 6 | 4 | 1.10 | 0.965 | 0.97 | 0.898 | 0.955 |
  | equal sizes | 12 | 4 | 1.08 | 0.963 | 0.98 | 0.924 | 0.952 |
  | equal sizes | 4 | 8 | 1.05 | 0.961 | 0.92 | refused | 0.949 |
  | equal sizes | 6 | 8 | 1.05 | 0.958 | 0.95 | 0.888 | 0.949 |
  | equal sizes | 12 | 8 | 1.05 | 0.962 | 0.97 | 0.923 | 0.950 |
  | cluster sizes 5 to 36 | 4 | 4 | 1.05 | 0.899 | 0.91 | refused | 0.942 |
  | cluster sizes 5 to 36 | 6 | 4 | 1.05 | 0.908 | 0.94 | 0.877 | 0.940 |
  | cluster sizes 5 to 36 | 12 | 4 | 1.08 | 0.926 | 0.99 | 0.920 | 0.946 |
  | cluster sizes 5 to 36 | 6 | 8 | 1.08 | 0.956 | 0.96 | 0.896 | 0.954 |
  | effect differs by block (SD 0.5) | 6 | 4 | 1.08 | 0.963 | 1.56 | 0.985 | 0.996 |
  | effect differs by block (SD 0.5) | 12 | 4 | 1.08 | 0.965 | 1.48 | 0.989 | 0.996 |
  | effect differs by block (SD 0.5) | 6 | 8 | 1.06 | 0.964 | 2.02 | 0.999 | 1.000 |

  What it shows:
  - (a) works with four blocks, where `"block"` is refused, and is slightly conservative with equal cluster sizes.
  - (a) needs a guard for blocks with one treated and one control cluster: both deletions remove the block's whole
    contribution, so the two replicates are equal and the SE is exactly 0.
  - (a) undercovers (0.90 to 0.93) with 4 clusters per block of very unequal size, so its df rule would need work there.
  - With 6 to 12 blocks and a constant effect, the `"block"` interval the warnings now recommend covers 0.88 to 0.92,
    because it uses a normal reference; t (blocks - 1) gives 0.94 to 0.96. If the effect differs between the fixed
    blocks it is too wide instead.
  - Not covered: other estimators, non-normal outcomes, unequal allocation, varying numbers of clusters per block.
- **Agent's note (2026-11-21):** (b) is a small message change; (a) is the real fix.
- **Raised:** 2026-11-17 (cluster-and-factorial article agent); investigated 2026-11-21 (agent).

<a id="DECISION-v1.0.6-TODO-43"></a>
### DECISION-v1.0.6-TODO-43: Delete the exported dead kernel `compute_coxph_rand_bootstrap_cpp`, or deprecate it first?

- **TODO:** [v1.0.7-TODO-34](release_v1_0_7.md#todo-34): **Remove three dead C++ code paths.**
- **Context:** `compute_coxph_rand_bootstrap_cpp` (`src/fast_coxph_regression.cpp` ~L1135) has no caller in R or C++;
  only a reference test calls it. It is exported (`NAMESPACE` L147) but documented `@keywords internal`.
- **Options:** (a) delete it, its export, Rd page and test case, with a NEWS line (an exported internal kernel is
  removed): the entry's default; (b) deprecate it first, as v1.0.7-TODO-30 does for `robust_negbinreg`.
- **Raised:** 2026-11-17, by the agent that filed the TODO ("if the owner prefers").

