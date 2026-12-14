# Completed owner decisions

Every owner ruling on a choice recorded in the release TODOs, in one place: the question, the options that were on
the table, the ruling (option, date, who), why, the options rejected and when to revisit. Same id scheme as
[PENDING_DECISIONS.md](PENDING_DECISIONS.md): `DECISION-v<version>-TODO-<n>`, with `...-TODO-<n>a` / `b` when one TODO
holds several rulings. The TODO entry keeps one line in place of the ruling:

`  - Decided <date> (<who>): <option in a few words>; see [DECISION-v1.0.6-TODO-82](COMPLETED_DECISIONS.md#DECISION-v1.0.6-TODO-82).`

When a pending decision is ruled on, its section moves here from `PENDING_DECISIONS.md` with Ruling / Why / date
added. Before reopening or re-arguing a choice, check this file. Order: releases newest first, and within a release,
TODO numbers highest first (table and sections alike). Rule: see "Owner decisions: `PENDING_DECISIONS.md`,
`COMPLETED_DECISIONS.md` and `DISMISSED_DECISIONS.md`" in the repo's `CLAUDE.md`.

Last updated 2026-12-15.

## Summary

| Decision | TODO | Ruling in one line | Date |
|---|---|---|---|
| [DECISION-v4.0.0-TODO-3](#DECISION-v4.0.0-TODO-3) | [v4.0.0-TODO-3](release_v4_0_0.md) | go: schedule parametric joint multivariate models (plan TODO-5) for v4.0.0, after Levels 1-2 ship | 2026-11-26 |
| [DECISION-v3.0.0-TODO-16](#DECISION-v3.0.0-TODO-16) | [v3.0.0-TODO-16](release_v3_0_0.md) | continuous treatments: yes, parametric-only first; second wave = design-known dose-density weighting (estimated GPS only for observational designs) | 2026-11-26 |
| [DECISION-v3.0.0-TODO-11](#DECISION-v3.0.0-TODO-11) | [v3.0.0-TODO-11](release_v3_0_0.md) | inference plots: prioritized subset first (proving batch, then count / ordinal / beta, survival after the KM-plot plan, the rest last); no IVWC plots; refresh the roster | 2026-11-26 |
| [DECISION-v3.0.0-TODO-7](#DECISION-v3.0.0-TODO-7) | [v3.0.0-TODO-7](release_v3_0_0.md) | `theme_edi()` / `edi_palette()` pulled forward to v1.3.0 (v1.3.0-TODO-8) with the `InferenceSuite` retrofit, `theme_minimal()` base, Okabe-Ito palette and a no-hard-coded-colors check | 2026-11-26 |
| [DECISION-v3.0.0-TODO-1](#DECISION-v3.0.0-TODO-1) | [v3.0.0-TODO-1](release_v3_0_0.md) | Bayesian: yes; Stan-free Laplace phase 0 inside EDI first, then the Stan phases in a companion package on `rstan` + `rstantools` (precompiled, all-CRAN); `cmdstanr` in Suggests only as fallback | 2026-11-27 |
| [DECISION-v2.0.0-TODO-6h](#DECISION-v2.0.0-TODO-6h) | [v2.0.0-TODO-6h](release_v2_0_0.md) | `ModelSelection` Phase B (response-type coverage) moved to v1.4.0 (v1.4.0-TODO-21), after Phase A | 2026-11-27 |
| [DECISION-v2.0.0-TODO-6f](#DECISION-v2.0.0-TODO-6f) | [v2.0.0-TODO-6f](release_v2_0_0.md) | e-value safe testing shelved (no mid-stream candidate addition in EDI) | 2026-09-09 |
| [DECISION-v2.0.0-TODO-6g](#DECISION-v2.0.0-TODO-6g) | [v2.0.0-TODO-6g](release_v2_0_0.md) | ModelDiagnostics contract and pilot ship in 1.x (in-sample checks need no fold substrate) | 2026-09-05 |
| [DECISION-v2.0.0-TODO-6i](#DECISION-v2.0.0-TODO-6i) | [v2.0.0-TODO-6i](release_v2_0_0.md) | ModelDiagnostics pilot cut to the Incidence GLM family; the other eight families move to v2.0.0 | 2026-10-22 |
| [DECISION-v2.0.0-TODO-1h](#DECISION-v2.0.0-TODO-1h) | [v2.0.0-TODO-1](release_v2_0_0.md) | No: nominal is not implemented as a response type; do its TODO-1b instead (a one-vs-rest recode vignette section); amended 2026-11-27: a true multinomial (nominal) response type goes to v4.0.0 (v4.0.0-TODO-6) | 2026-11-27 |
| [DECISION-v2.0.0-TODO-1g](#DECISION-v2.0.0-TODO-1g) | [v2.0.0-TODO-1](release_v2_0_0.md) | Defer until the multivariate, longitudinal and censored-ordinal response types ship | 2026-11-27 |
| [DECISION-v2.0.0-TODO-1f](#DECISION-v2.0.0-TODO-1f) | [v2.0.0-TODO-1](release_v2_0_0.md) | Defer until the multivariate, longitudinal and censored-ordinal response types ship; the log-ratio-transform route is the starting point if pursued | 2026-11-27 |
| [DECISION-v2.0.0-TODO-1e](#DECISION-v2.0.0-TODO-1e) | [v2.0.0-TODO-1](release_v2_0_0.md) | First wave = DBCD / ERADE (plan TODO-2) and Thompson / exploration sampling with burn-in and caps (TODO-3); replay may see responses (the contract change); after sequential inference | 2026-11-27 |
| [DECISION-v2.0.0-TODO-1d](#DECISION-v2.0.0-TODO-1d) | [v2.0.0-TODO-1](release_v2_0_0.md) | Go, with the plan's recommended answers: closed-interval bounds on level codes (as `rms::Ocens`); its canonical-form rules; native kernels with `rms::orm` / `tram::Polr` as test oracles only; first wave Tier 1 plus TODO-12 and TODO-17; refuse the parametric bootstrap under censoring | 2026-11-27 |
| [DECISION-v2.0.0-TODO-1c](#DECISION-v2.0.0-TODO-1c) | [v2.0.0-TODO-1](release_v2_0_0.md) | Go on the multi-arm track (`multi_arm_designs.md → TODO-1b, 1c, 2..5`); the K-arm KK matching question stays a research item, settled by simulating both K-way non-bipartite and recursive pairwise matching before its implementation | 2026-11-27 |
| [DECISION-v2.0.0-TODO-1b](#DECISION-v2.0.0-TODO-1b) | [v2.0.0-TODO-1](release_v2_0_0.md) | Go: implement the longitudinal / repeated-measures response type (substrate for cluster-robust GLMM / GEE and the multi-period designs) | 2026-11-27 |
| [DECISION-v2.0.0-TODO-1a](#DECISION-v2.0.0-TODO-1a) | [v2.0.0-TODO-1](release_v2_0_0.md) | Go: implement the multivariate response type (one `Design`, several named responses), Stages 0-3, then multivariate Levels 1-2 | 2026-11-27 |
| [DECISION-v1.4.0-TODO-1](#DECISION-v1.4.0-TODO-1) | [v1.4.0-TODO-1](release_v1_4_0.md) | go on all five: competing risks, cure fraction, interval-censored second wave, semi-continuous first wave, Weibull frailty beyond pairs via a BinaryMatch opt-in | 2026-11-27 |
| [DECISION-v1.3.0-TODO-5i](#DECISION-v1.3.0-TODO-5i) | [v1.3.0-TODO-5](release_v1_3_0.md) | computability data come from the actual randomization run (NA count from its cached redraws; determinism re-evaluates 5 of its assignments); no screening redraws | 2026-11-29 |
| [DECISION-v1.3.0-TODO-5h](#DECISION-v1.3.0-TODO-5h) | [v1.3.0-TODO-5](release_v1_3_0.md) | small n: effect ≥ 2 × `min_effect` but not significant is an "underpowered" warning, never a failure; `variance_component` becomes a magnitude check warning at the zero boundary; `dependence_sensitivity` measured in SE units | 2026-11-29 |
| [DECISION-v1.3.0-TODO-5g](#DECISION-v1.3.0-TODO-5g) | [v1.3.0-TODO-5](release_v1_3_0.md) | no Python port of `ModelDiagnostics`; per-replicate check cost is budgeted in the selection sibling | 2026-11-29 |
| [DECISION-v1.3.0-TODO-5f](#DECISION-v1.3.0-TODO-5f) | [v1.3.0-TODO-5](release_v1_3_0.md) | a check that errors: computability check counts as a failure (gates all); assumption check gates nothing, leaves the Holm family, shown as "could not run" | 2026-11-29 |
| [DECISION-v1.3.0-TODO-5d](#DECISION-v1.3.0-TODO-5d) | [v1.3.0-TODO-5](release_v1_3_0.md) | output groups: bootstrap and Bartlett outputs gated with the asymptotic ones (model-based), exact tests with randomization (design-based) | 2026-11-29 |
| [DECISION-v1.3.0-TODO-5c](#DECISION-v1.3.0-TODO-5c) | [v1.3.0-TODO-5](release_v1_3_0.md) | practical significance: a p-value check fails only when its effect statistic also reaches its declared `min_effect` | 2026-11-29 |
| [DECISION-v1.3.0-TODO-5b](#DECISION-v1.3.0-TODO-5b) | [v1.3.0-TODO-5](release_v1_3_0.md) | multiple testing: Holm-adjust the p-value checks within each (class × formula cell), compare each adjusted p with the check's own cutoffs; magnitude checks unadjusted | 2026-11-29 |
| [DECISION-v1.3.0-TODO-5a](#DECISION-v1.3.0-TODO-5a) | [v1.3.0-TODO-5](release_v1_3_0.md) | thresholds overridden only on the diagnostics run (`ModelDiagnostics$new(..., thresholds =)`, check-wide plus per-class keys); no global option; defaults in plan §2A (p-value checks 0.10 / 0.05) | 2026-11-27 |
| [DECISION-v1.3.0-TODO-5](#DECISION-v1.3.0-TODO-5) | [v1.3.0-TODO-5](release_v1_3_0.md) | hybrid registry (shared check lists, per-class field, resolved per class); typed result row; Incidence GLM pilot approved; SolverDiagnostics' ok/warning/failure/NA scale; every threshold user-settable | 2026-11-27 |
| [DECISION-v1.2.0-TODO-288b](#DECISION-v1.2.0-TODO-288b) | [v1.2.0-TODO-288](release_v1_2_0.md) | export `edi_missranger()` / `edi_missranger_predict()` as a documented public imputer; the vignette uses it | 2026-12-14 |
| [DECISION-v1.2.0-TODO-288a](#DECISION-v1.2.0-TODO-288a) | [v1.2.0-TODO-288](release_v1_2_0.md) | native forest imputation: no missForest fallback; seeded missing-covariate designs move; seed-0 error and thread-exception rethrow accepted | 2026-12-14 |
| [DECISION-v1.2.0-TODO-284a](#DECISION-v1.2.0-TODO-284a) | [v1.2.0-TODO-284](release_v1_2_0.md) | keep user-pluggable Gurobi / CPLEX for the exact MILPs, via a solver callback with no added dependencies | 2026-12-14 |
| [DECISION-v1.2.0-TODO-282f](#DECISION-v1.2.0-TODO-282f) | [v1.2.0-TODO-282](release_v1_2_0.md) | accept | 2026-12-14 |
| [DECISION-v1.2.0-TODO-282e](#DECISION-v1.2.0-TODO-282e) | [v1.2.0-TODO-282](release_v1_2_0.md) | fix | 2026-12-14 |
| [DECISION-v1.2.0-TODO-282d](#DECISION-v1.2.0-TODO-282d) | [v1.2.0-TODO-282](release_v1_2_0.md) | enable for KMDiff and RMST | 2026-12-14 |
| [DECISION-v1.2.0-TODO-282c](#DECISION-v1.2.0-TODO-282c) | [v1.2.0-TODO-282](release_v1_2_0.md) | native Turnbull NPMLE: fast EMICM is the default; the interval-reproducing EM is kept for golden tests only | 2026-12-14 |
| [DECISION-v1.2.0-TODO-282b](#DECISION-v1.2.0-TODO-282b) | [v1.2.0-TODO-282](release_v1_2_0.md) | unseeded CoxPH objects draw one base seed from R's RNG at construction for the native ic_sp bootstrap | 2026-12-14 |
| [DECISION-v1.2.0-TODO-282a](#DECISION-v1.2.0-TODO-282a) | [v1.2.0-TODO-282](release_v1_2_0.md) | native ic_sp bootstrap: EDI per-replicate seeding for users; R-stream mode kept only for golden tests | 2026-12-14 |
| [DECISION-v1.2.0-TODO-269b](#DECISION-v1.2.0-TODO-269b) | [v1.2.0-TODO-269](release_v1_2_0.md) | (b) CR3-type one-step delete-one-pair jackknife, sigma-fixed fallback | 2026-12-03 |
| [DECISION-v1.2.0-TODO-269a](#DECISION-v1.2.0-TODO-269a) | [v1.2.0-TODO-269](release_v1_2_0.md) | replace the delete-one jackknife SE floor of the KK count GLMM / hurdle classes with a pair-clustered sandwich (C++, no refits); variant open as -269b | 2026-12-02 |
| [DECISION-v1.2.0-TODO-258](#DECISION-v1.2.0-TODO-258) | [v1.2.0-TODO-258](release_v1_2_0.md) | one rerandomization kernel, documented default change, bundled with the RNG streams change | 2026-11-20 |
| [DECISION-v1.2.0-TODO-263](#DECISION-v1.2.0-TODO-263) | [v1.2.0-TODO-263](release_v1_2_0.md) | (a) drop the replayed draw: a seeded design's replay of the realized allocation is skipped, a full enumeration's copy removed | 2026-11-23 |
| [DECISION-v1.2.0-TODO-207](#DECISION-v1.2.0-TODO-207) | [v1.2.0-TODO-207](release_v1_2_0.md) | randomization p-values: (b+1)/(B+1) per tail, two-sided doubled and capped at 1 | 2026-11-23 |
| [DECISION-v1.2.0-TODO-36](#DECISION-v1.2.0-TODO-36) | [v1.2.0-TODO-36](release_v1_2_0.md) | calibration campaigns on free GitHub-hosted runners only | undated |
| [DECISION-v1.2.0-TODO-31](#DECISION-v1.2.0-TODO-31) | [v1.2.0-TODO-31](release_v1_2_0.md) | D1 (b): also accept Eigen-typed source strings (additive); Eigen-only deferred to v2.0.0-TODO-7b | 2026-10-13 |
| [DECISION-v1.1.0-TODO-321h](#DECISION-v1.1.0-TODO-321h) | [v1.1.0-TODO-321](release_v1_1_0.md) | references pinned to removed packages' weighted values: re-pin to native, keep a separate package golden at a realistic tolerance | 2026-12-15 |
| [DECISION-v1.1.0-TODO-321g](#DECISION-v1.1.0-TODO-321g) | [v1.1.0-TODO-321](release_v1_1_0.md) | tighten the weighted beta kernel's convergence test for every caller, and delete PropBetaRegr's logit-OLS fallback | 2026-12-15 |
| [DECISION-v1.1.0-TODO-321f](#DECISION-v1.1.0-TODO-321f) | [v1.1.0-TODO-321](release_v1_1_0.md) | ZINB kernel: don't accept the ZIP-limit solution without also fitting from a full-ZINB start and keeping the higher likelihood | 2026-12-15 |
| [DECISION-v1.1.0-TODO-321e](#DECISION-v1.1.0-TODO-321e) | [v1.1.0-TODO-321](release_v1_1_0.md) | `InferenceCountHurdleNegBin`: the unweighted fit also rejects unconverged kernel fits (NA with a reason), as the weighted refit does | 2026-12-15 |
| [DECISION-v1.1.0-TODO-321d](#DECISION-v1.1.0-TODO-321d) | [v1.1.0-TODO-321](release_v1_1_0.md) | keep the fixed-variance (sigma^2 = 0) boundary refit for the KK hurdle-Poisson IVWC fit, weighted and unweighted | 2026-12-15 |
| [DECISION-v1.1.0-TODO-321c](#DECISION-v1.1.0-TODO-321c) | [v1.1.0-TODO-321](release_v1_1_0.md) | GLMM case weights multiply each cluster's integrated log-likelihood (outside the integral), in every mixed-model kernel | 2026-12-15 |
| [DECISION-v1.1.0-TODO-321b](#DECISION-v1.1.0-TODO-321b) | [v1.1.0-TODO-321](release_v1_1_0.md) | StratCox: no unstratified fallback; nonestimable when the stratified fits fail | 2026-12-14 |
| [DECISION-v1.1.0-TODO-321](#DECISION-v1.1.0-TODO-321) | [v1.1.0-TODO-321](release_v1_1_0.md) | remove `use_rcpp` and the R engines from every class, no deprecation; packages stay in Suggests only for golden tests | 2026-12-14 |
| [DECISION-v1.1.0-TODO-320](#DECISION-v1.1.0-TODO-320) | [v1.1.0-TODO-320](release_v1_1_0.md) | (a) each class refits its own model under weights with its own native kernel (AdjCat, stereotype, KK conditional adjacent-category) | 2026-12-15 |
| [DECISION-v1.1.0-TODO-316a](#DECISION-v1.1.0-TODO-316a) | [v1.1.0-TODO-316](release_v1_1_0.md) | add descriptive own-SE names; keep the generic request permanently as `se = "native"` (`"class_default"` a deprecated alias) | 2026-12-12 |
| [DECISION-v1.1.0-TODO-314](#DECISION-v1.1.0-TODO-314) | [v1.1.0-TODO-314](release_v1_1_0.md) | compute the Poisson-family marginal-mean-difference sandwich with a new C++ gradient kernel | 2026-12-12 |
| [DECISION-v1.1.0-TODO-313b](#DECISION-v1.1.0-TODO-313b) | [v1.1.0-TODO-313](release_v1_1_0.md) | (a) `edi_wald(information = "fisher")` gives the Fisher-at-MLE Wald SE / CI / p-value as an opt-in; observed stays the default; amends 215a | 2026-12-12 |
| [DECISION-v1.1.0-TODO-313a](#DECISION-v1.1.0-TODO-313a) | [v1.1.0-TODO-313](release_v1_1_0.md) | (a) offer both "fisher" and "observed" on the seven equal-by-theory classes; no combined value; results / get_summary() say the two are equal by theory | 2026-12-12 |
| [DECISION-v1.1.0-TODO-311h](#DECISION-v1.1.0-TODO-311h) | [v1.1.0-TODO-311](release_v1_1_0.md) | (a) fix `pval_invert_ci_cpp()` NA handling in C++: no bracket-end endpoints, only true roots (else NA with a reason) | 2026-12-12 |
| [DECISION-v1.1.0-TODO-311g](#DECISION-v1.1.0-TODO-311g) | [v1.1.0-TODO-311](release_v1_1_0.md) | (a) log- and identity-binomial class Wald SE uses the observed information (C++); "fisher" gives the expected | 2026-12-12 |
| [DECISION-v1.1.0-TODO-311f](#DECISION-v1.1.0-TODO-311f) | [v1.1.0-TODO-311](release_v1_1_0.md) | (a) `se = "classical"` stays `summary(glm())`'s expected SE on probit, log-binomial and identity-binomial | 2026-12-12 |
| [DECISION-v1.1.0-TODO-311e](#DECISION-v1.1.0-TODO-311e) | [v1.1.0-TODO-311](release_v1_1_0.md) | (a) probit reported Wald SE becomes the observed-information SE (C++), matching the Wald CI / p-value | 2026-12-12 |
| [DECISION-v1.1.0-TODO-311d](#DECISION-v1.1.0-TODO-311d) | [v1.1.0-TODO-311](release_v1_1_0.md) | (a) the probit spec's observed-information hook returns the true observed Hessian (with y); Wald SE and `information = "observed"` move slightly; default score test unchanged | 2026-12-11 |
| [DECISION-v1.1.0-TODO-311c](#DECISION-v1.1.0-TODO-311c) | [v1.1.0-TODO-311](release_v1_1_0.md) | (c) Weibull AFT family: document the score test's small-sample over-rejection now and point to LR; derive the expected information later (v1.4.0-TODO-23) | 2026-12-11 |
| [DECISION-v1.1.0-TODO-311b](#DECISION-v1.1.0-TODO-311b) | [v1.1.0-TODO-311](release_v1_1_0.md) | (a) log- and identity-binomial score test on the closed-form expected information X'WX on interior fits; KKT information kept at boundary fits; Wald SE unchanged | 2026-12-11 |
| [DECISION-v1.1.0-TODO-311a](#DECISION-v1.1.0-TODO-311a) | [v1.1.0-TODO-311](release_v1_1_0.md) | (a) hurdle NB score test on the truncated-NB expected information exported from C++ (`"fisher"` offered and made adaptive/auto); Wald SE unchanged | 2026-12-11 |
| [DECISION-v1.1.0-TODO-307](#DECISION-v1.1.0-TODO-307) | [v1.1.0-TODO-307](release_v1_1_0.md) | (a) KMDiff native p-value: fix the doc only (anchored at 95%, not the CI inverse at other levels) | 2026-12-11 |
| [DECISION-v1.1.0-TODO-306](#DECISION-v1.1.0-TODO-306) | [v1.1.0-TODO-306](release_v1_1_0.md) | (a) beta-regression score test uses the expected (Fisher) information; Wald SE unchanged; ZOIB checked | 2026-12-11 |
| [DECISION-v1.1.0-TODO-304](#DECISION-v1.1.0-TODO-304) | [v1.1.0-TODO-304](release_v1_1_0.md) | Remove the R fallbacks: C++ failure returns NA; glmmTMB / geepack never tried (observed fit and draws) | 2026-12-06 |
| [DECISION-v1.1.0-TODO-302b](#DECISION-v1.1.0-TODO-302b) | [v1.1.0-TODO-302](release_v1_1_0.md) | (c): keep geepack / glmmTMB in Suggests for the sole-engine paths (weighted refits, `use_rcpp = FALSE`) and the reference tests | 2026-12-06 |
| [DECISION-v1.1.0-TODO-302](#DECISION-v1.1.0-TODO-302) | [v1.1.0-TODO-302](release_v1_1_0.md) | Remove the R fallbacks: C++ failure returns NA; glmmTMB / geepack never tried (observed fit and draws) | 2026-12-06 |
| [DECISION-v1.1.0-TODO-300w](#DECISION-v1.1.0-TODO-300w) | [v1.1.0-TODO-300](release_v1_1_0.md) | (c) score statistic is the default randomization statistic everywhere it runs (refit fallback), now; revisit after the TODO-10 power study | 2026-12-11 |
| [DECISION-v1.1.0-TODO-300v](#DECISION-v1.1.0-TODO-300v) | [v1.1.0-TODO-300](release_v1_1_0.md) | (a) score CI conventions for survival / proportion / count as built, except the three hurdle classes refuse the score CI | 2026-12-07 |
| [DECISION-v1.1.0-TODO-300u](#DECISION-v1.1.0-TODO-300u) | [v1.1.0-TODO-300](release_v1_1_0.md) | (a) KK GLMM / GEE score null fits as built (w-free starts polished in C++, soft log-sigma penalty, alpha re-estimated at the null, Clayton boundary as its limit, hurdle / proportion row layouts) | 2026-12-07 |
| [DECISION-v1.1.0-TODO-300t](#DECISION-v1.1.0-TODO-300t) | [v1.1.0-TODO-300](release_v1_1_0.md) | (a) InferenceOrdinalKKGEE refuses the score statistic until a C++ ordinal local-odds-ratio GEE core exists | 2026-12-07 |
| [DECISION-v1.1.0-TODO-300s](#DECISION-v1.1.0-TODO-300s) | [v1.1.0-TODO-300](release_v1_1_0.md) | (a) proportion score as built: ZOIB marginal direction with the full 2 x 2 zero/one information, exact 0/1 handled as each class's model does, null fits polished in C++ | 2026-12-07 |
| [DECISION-v1.1.0-TODO-300r](#DECISION-v1.1.0-TODO-300r) | [v1.1.0-TODO-300](release_v1_1_0.md) | (a) survival score null fits as built (stratified Cox on every unit and stratum, 300q polish, 300o zeroing, interval-censored Cox refuses) | 2026-12-07 |
| [DECISION-v1.1.0-TODO-300q](#DECISION-v1.1.0-TODO-300q) | [v1.1.0-TODO-300](release_v1_1_0.md) | (a) ordinal score null fits as built: C++ damped-Newton polish (converged at max |score| <= 1e-10 n, used at <= 1e-6 n or all separated, p = 1), C++ partial-PO null fit, KK conditional adjacent-category reservoir scores 0 | 2026-12-06 |
| [DECISION-v1.1.0-TODO-300p](#DECISION-v1.1.0-TODO-300p) | [v1.1.0-TODO-300](release_v1_1_0.md) | (a) stereotype switches to the max-over-phi statistic when there are no covariates, the null fit is not stationary, the phi information is not positive definite, or any interior phi SE exceeds 0.5 | 2026-12-06 |
| [DECISION-v1.1.0-TODO-300o](#DECISION-v1.1.0-TODO-300o) | [v1.1.0-TODO-300](release_v1_1_0.md) | (a) accept separated / boundary incidence null fits; zero scores below 1e-6 (all separated: p = 1); one-sided scores at a log / identity bound | 2026-12-06 |
| [DECISION-v1.1.0-TODO-300n](#DECISION-v1.1.0-TODO-300n) | [v1.1.0-TODO-300](release_v1_1_0.md) | (b) hurdle Poisson / ZIP marginal estimands score along the information-weighted direction | 2026-12-06 |
| [DECISION-v1.1.0-TODO-300m](#DECISION-v1.1.0-TODO-300m) | [v1.1.0-TODO-300](release_v1_1_0.md) | (a) score CI conventions as built: all r draws per delta (an exception to DECISION-v1.1.0-TODO-268 for the score CI), exact closed-form ties, hull, +-Inf / radius ends, NA on failure | 2026-12-06 |
| [DECISION-v1.1.0-TODO-300l](#DECISION-v1.1.0-TODO-300l) | [v1.1.0-TODO-300](release_v1_1_0.md) | (a) retag InferenceCountHurdlePoisson and InferenceCountZeroInflatedPoisson `log_rate_ratio_conditional`; fix the stale registry comment | 2026-12-06 |
| [DECISION-v1.1.0-TODO-300k](#DECISION-v1.1.0-TODO-300k) | [v1.1.0-TODO-300](release_v1_1_0.md) | (a) KK null layout from the design's pair/reservoir structure, not the observed reservoir arm counts | 2026-12-06 |
| [DECISION-v1.1.0-TODO-300j](#DECISION-v1.1.0-TODO-300j) | [v1.1.0-TODO-300](release_v1_1_0.md) | (a) robust score scale is the null fit's MAD, from the C++ IRLS for both backends | 2026-12-06 |
| [DECISION-v1.1.0-TODO-300i](#DECISION-v1.1.0-TODO-300i) | [v1.1.0-TODO-300](release_v1_1_0.md) | (a) KK quantile class refuses the score statistic with pairs at tau != 0.5 | 2026-12-06 |
| [DECISION-v1.1.0-TODO-300h](#DECISION-v1.1.0-TODO-300h) | [v1.1.0-TODO-300](release_v1_1_0.md) | (a) quantreg null fit (an accepted exception to the C++ rule: one fit per p-value, scores in C++); minimum-norm rank scores for tied units on the fit | 2026-12-06 |
| [DECISION-v1.1.0-TODO-300g](#DECISION-v1.1.0-TODO-300g) | [v1.1.0-TODO-300](release_v1_1_0.md) | Stereotype logit offers the score: phi from the treatment-free null fit; with no covariates, max standardized score over phi | 2026-12-06 |
| [DECISION-v1.1.0-TODO-300f](#DECISION-v1.1.0-TODO-300f) | [v1.1.0-TODO-300](release_v1_1_0.md) | (b) score rand CI (plan TODO-13) for continuous plus the four Weibull AFT classes via the log-time shift; amended: plus the proportion classes via the logit shift (delta and mapped mean-difference CI) and the count classes via the rounded log shift (approximate) | 2026-12-06 |
| [DECISION-v1.1.0-TODO-300e](#DECISION-v1.1.0-TODO-300e) | [v1.1.0-TODO-300](release_v1_1_0.md) | (a) refuse the score statistic on KK21 and KK21stepwise replay (KK21 replays reproduce the observed pairs in only 15-55% of draws) | 2026-12-06 |
| [DECISION-v1.1.0-TODO-300d](#DECISION-v1.1.0-TODO-300d) | [v1.1.0-TODO-300](release_v1_1_0.md) | (a) the 18 model-free / rank classes refuse the score statistic (`rand_score_statistic_not_offered`) | 2026-12-06 |
| [DECISION-v1.1.0-TODO-300c](#DECISION-v1.1.0-TODO-300c) | [v1.1.0-TODO-300](release_v1_1_0.md) | (a) do nothing: no `type` on the old method; the verb refuses, Phase 4 removes the old method | 2026-12-06 |
| [DECISION-v1.1.0-TODO-300b](#DECISION-v1.1.0-TODO-300b) | [v1.1.0-TODO-300](release_v1_1_0.md) | (b) no R fallback for the KK CLMM per-unit scores; C++ only, lands with the owner's build before the push | 2026-12-06 |
| [DECISION-v1.1.0-TODO-300a](#DECISION-v1.1.0-TODO-300a) | [v1.1.0-TODO-300](release_v1_1_0.md) | (a) keep both reason-name sets: KK CLMM keeps its `kk_clmm_*` names, other classes use the generic `rand_score_*` names | 2026-12-06 |
| [DECISION-v1.1.0-TODO-299ap](#DECISION-v1.1.0-TODO-299ap) | [v1.1.0-TODO-299](release_v1_1_0.md) | studentized wins over score as the default randomization statistic on the weak-null classes once it exists (289b over 300w there); score stays the default elsewhere | 2026-12-13 |
| [DECISION-v1.1.0-TODO-299an](#DECISION-v1.1.0-TODO-299an) | [v1.1.0-TODO-299](release_v1_1_0.md) | (a): close the Python mirror (unified API plan TODO-11) as not applicable until Python has inference objects | 2026-12-12 |
| [DECISION-v1.1.0-TODO-299ao](#DECISION-v1.1.0-TODO-299ao) | [v1.1.0-TODO-299](release_v1_1_0.md) | (a) calibration `rand_score` uses its own draws (299ag seed rule); runner comment and test updated | 2026-12-12 |
| [DECISION-v1.1.0-TODO-299am](#DECISION-v1.1.0-TODO-299am) | [v1.1.0-TODO-299](release_v1_1_0.md) | (d) architecture fix: new `asymptotic_inference` capability for `edi_asymp()`; `wald` means a Wald SE exists; Newcombe `supports("wald")` FALSE, jackknife-Wald kept | 2026-12-11 |
| [DECISION-v1.1.0-TODO-299aj](#DECISION-v1.1.0-TODO-299aj) | [v1.1.0-TODO-299](release_v1_1_0.md) | Superseded by revised 299ah: `InferenceRandCustom` follows its response type's shift; no new argument | 2026-12-07 |
| [DECISION-v1.1.0-TODO-299al](#DECISION-v1.1.0-TODO-299al) | [v1.1.0-TODO-299](release_v1_1_0.md) | `edi_wald()` on `InferenceIncidNewcombeRiskDiff` is refused (validator), naming `edi_asymp(test = "native")` | 2026-12-07 |
| [DECISION-v1.1.0-TODO-299ak](#DECISION-v1.1.0-TODO-299ak) | [v1.1.0-TODO-299](release_v1_1_0.md) | Superseded by revised 299ah: the logit shift keeps the scale mismatch, so the rand-CI refusal stays as 1.0.x | 2026-12-07 |
| [DECISION-v1.1.0-TODO-299ai](#DECISION-v1.1.0-TODO-299ai) | [v1.1.0-TODO-299](release_v1_1_0.md) | (b) add `inf$get_supported_values(family, arg, verb)`, a registry-driven accessor (ancestor + live overlay + object predicates); the eight defunct getters name it | 2026-12-07 |
| [DECISION-v1.1.0-TODO-299ah](#DECISION-v1.1.0-TODO-299ah) | [v1.1.0-TODO-299](release_v1_1_0.md) | Revised: shift by response type as 1.0.x (log for count / survival, logit for proportion, additive continuous); incidence and ordinal refuse delta ≠ 0 and rand intervals | 2026-12-07 |
| [DECISION-v1.1.0-TODO-299ag](#DECISION-v1.1.0-TODO-299ag) | [v1.1.0-TODO-299](release_v1_1_0.md) | (a) `seed = "auto"`: Inference seed, else design seed, else one session draw per object, for every resampling family | 2026-12-06 |
| [DECISION-v1.1.0-TODO-299af](#DECISION-v1.1.0-TODO-299af) | [v1.1.0-TODO-299](release_v1_1_0.md) | (a) once-per-object warnings fire once per resampling verb call (isolated work object, memo replay); Wald / asymp still once per object | 2026-12-06 |
| [DECISION-v1.1.0-TODO-299ae](#DECISION-v1.1.0-TODO-299ae) | [v1.1.0-TODO-299](release_v1_1_0.md) | Parametric-bootstrap runs always seeded under the verbs; no seedless form; the seedless test is deleted in Phase 4 | 2026-12-06 |
| [DECISION-v1.1.0-TODO-299ad](#DECISION-v1.1.0-TODO-299ad) | [v1.1.0-TODO-299](release_v1_1_0.md) | Unregistered subclasses use the nearest registered ancestor's entry with a live capability overlay; param-bootstrap run diagnostics on results; list-valued m / b dropped (two-step call); jackknife_bc refusal carries the class reason | 2026-12-06 |
| [DECISION-v1.1.0-TODO-299ac](#DECISION-v1.1.0-TODO-299ac) | [v1.1.0-TODO-299](release_v1_1_0.md) | Restore all: KK multinomial bootstrap on fixed designs (live value checks), PropGCompMeanDiff sandwich Wald, AllKKWilcoxIVWC jackknife-replicate test leg (jackknife inference stays refused, as in 1.0.x) | 2026-12-06 |
| [DECISION-v1.1.0-TODO-299ab](#DECISION-v1.1.0-TODO-299ab) | [v1.1.0-TODO-299](release_v1_1_0.md) | Confirmed all 11 Suite / SimulationFramework long-format choices as built (refused rows, CIs on by default, lazy draws dropped from stored results, ...) | 2026-12-06 |
| [DECISION-v1.1.0-TODO-299aa](#DECISION-v1.1.0-TODO-299aa) | [v1.1.0-TODO-299](release_v1_1_0.md) | Suite / Sim long format: estimate_type / estimand value vectors, per-request `quantities`, one seed per request, subsampling / m-out-of-n kept out (too slow) | 2026-12-06 |
| [DECISION-v1.1.0-TODO-299y](#DECISION-v1.1.0-TODO-299y) | [v1.1.0-TODO-299](release_v1_1_0.md) | Breaking change: Suite / SimulationFramework results in long format, one row per call, named requests replace labels; wide view as accessor (choices 3-6 split to 299aa) | 2026-12-06 |
| [DECISION-v1.1.0-TODO-299z](#DECISION-v1.1.0-TODO-299z) | [v1.1.0-TODO-299](release_v1_1_0.md) | Estimand as a spec `edi_estimand(name, ...)` now, strings as shorthand; target-selecting parameters in the spec, model-defining ones on the object | 2026-12-06 |
| [DECISION-v1.1.0-TODO-299u](#DECISION-v1.1.0-TODO-299u) | [v1.1.0-TODO-299](release_v1_1_0.md) | (a) refuse one-sided p-values on InferenceCountPoisson in v1.1.0; (c) as v1.2.0-TODO-278 | 2026-12-06 |
| [DECISION-v1.1.0-TODO-299w](#DECISION-v1.1.0-TODO-299w) | [v1.1.0-TODO-299](release_v1_1_0.md) | (a) rebuild the argument-combination harness from the registry schema; registry is the one source of truth for every consumer | 2026-12-06 |
| [DECISION-v1.1.0-TODO-299v](#DECISION-v1.1.0-TODO-299v) | [v1.1.0-TODO-299](release_v1_1_0.md) | (a) keep refusing `resample` on PropGCompMeanDiff; (b) as v1.2.0-TODO-279 | 2026-12-06 |
| [DECISION-v1.1.0-TODO-299r](#DECISION-v1.1.0-TODO-299r) | [v1.1.0-TODO-299](release_v1_1_0.md) | (a) randomization CI fallback interval at level 1 - alpha (bug fix, NEWS) | 2026-12-06 |
| [DECISION-v1.1.0-TODO-299t](#DECISION-v1.1.0-TODO-299t) | [v1.1.0-TODO-299](release_v1_1_0.md) | (c) remove `shift`; derived from the estimand's scale, same transform as 1.0.x | 2026-12-06 |
| [DECISION-v1.1.0-TODO-299x](#DECISION-v1.1.0-TODO-299x) | [v1.1.0-TODO-299](release_v1_1_0.md) | (d) refuse: no default procedure for RMST / KM difference on interval-censored data; the error names edi_bootstrap() | 2026-12-06 |
| [DECISION-v1.1.0-TODO-299s](#DECISION-v1.1.0-TODO-299s) | [v1.1.0-TODO-299](release_v1_1_0.md) | (a) accept 53 draws cases as golden exceptions (draws actually used) | 2026-12-06 |
| [DECISION-v1.1.0-TODO-299q](#DECISION-v1.1.0-TODO-299q) | [v1.1.0-TODO-299](release_v1_1_0.md) | (a) add exact type `"Jonckheere_Terpstra"` | 2026-12-04 |
| [DECISION-v1.1.0-TODO-299p](#DECISION-v1.1.0-TODO-299p) | [v1.1.0-TODO-299](release_v1_1_0.md) | (a) refuse one-sided Zhang with Stouffer | 2026-12-04 |
| [DECISION-v1.1.0-TODO-299o](#DECISION-v1.1.0-TODO-299o) | [v1.1.0-TODO-299](release_v1_1_0.md) | (a) `edi_randomization(on_search_failure = )`, default `"fallback"`; `procedure_used()` names the fallback | 2026-12-04 |
| [DECISION-v1.1.0-TODO-299n](#DECISION-v1.1.0-TODO-299n) | [v1.1.0-TODO-299](release_v1_1_0.md) | (a) flag the GCompRiskDiff case nondeterministic and open v1.1.0-TODO-301 (warm-start dependence of draws) | 2026-12-04 |
| [DECISION-v1.1.0-TODO-299m](#DECISION-v1.1.0-TODO-299m) | [v1.1.0-TODO-299](release_v1_1_0.md) | (c) accessors `procedure_used()`, `resampled_draws()`, `test_statistic()`, `estimated_bias()` | 2026-12-04 |
| [DECISION-v1.1.0-TODO-299l](#DECISION-v1.1.0-TODO-299l) | [v1.1.0-TODO-299](release_v1_1_0.md) | (c) `delta` is a real-line shift with null 0; the registry refuses a nonzero `delta` on ratio estimands | 2026-12-04 |
| [DECISION-v1.1.0-TODO-299k](#DECISION-v1.1.0-TODO-299k) | [v1.1.0-TODO-299](release_v1_1_0.md) | (a) every unmapped old argument gets a home (`resample`, spec arguments, `edi_numerics()`); `rand_bootstrap_draws` dropped | 2026-12-04 |
| [DECISION-v1.1.0-TODO-299j](#DECISION-v1.1.0-TODO-299j) | [v1.1.0-TODO-299](release_v1_1_0.md) | (a) adopt the extra spec vocabulary Phase 1 added, as named | 2026-12-04 |
| [DECISION-v1.1.0-TODO-299i](#DECISION-v1.1.0-TODO-299i) | [v1.1.0-TODO-299](release_v1_1_0.md) | (a) keep the verbs' behaviour where the gate exposed old-method bugs (NEWS behaviour changes) | 2026-12-04 |
| [DECISION-v1.1.0-TODO-299h](#DECISION-v1.1.0-TODO-299h) | [v1.1.0-TODO-299](release_v1_1_0.md) | (a) `edi_result` is a classed numeric with attributes | 2026-12-04 |
| [DECISION-v1.1.0-TODO-299g](#DECISION-v1.1.0-TODO-299g) | [v1.1.0-TODO-299](release_v1_1_0.md) | (a) Raise `B` / `r` defaults (999 / 1999 by tail count) and enumerate exactly at most 10,000 assignments | 2026-12-04 |
| [DECISION-v1.1.0-TODO-299f](#DECISION-v1.1.0-TODO-299f) | [v1.1.0-TODO-299](release_v1_1_0.md) | (a) Likelihood classes default to Wald with the TODO-294 HC SE | 2026-12-04 |
| [DECISION-v1.1.0-TODO-299e](#DECISION-v1.1.0-TODO-299e) | [v1.1.0-TODO-299](release_v1_1_0.md) | (a) Bootstrap `type = "auto"` keeps each class's 1.0.x default | 2026-12-04 |
| [DECISION-v1.1.0-TODO-299d](#DECISION-v1.1.0-TODO-299d) | [v1.1.0-TODO-299](release_v1_1_0.md) | `edi_asymp(test = "auto")` resolves to `"lik_ratio"`, else `"score"`; Bartlett variants opt-in | 2026-12-04 |
| [DECISION-v1.1.0-TODO-299c](#DECISION-v1.1.0-TODO-299c) | [v1.1.0-TODO-299](release_v1_1_0.md) | `estimate_type = "auto"` always resolves to `"raw"`; Firth opt-in only | 2026-12-04 |
| [DECISION-v1.1.0-TODO-299b](#DECISION-v1.1.0-TODO-299b) | [v1.1.0-TODO-299](release_v1_1_0.md) | Remove the old per-procedure methods and stored switches in v1.1.0, no deprecation period (defunct stubs naming the replacement) | 2026-12-04 |
| [DECISION-v1.1.0-TODO-299a](#DECISION-v1.1.0-TODO-299a) | [v1.1.0-TODO-299](release_v1_1_0.md) | One-sided p-values: `alternative` on every family with a signed statistic (Wald, score, LR / gradient signed roots, bootstraps, subsampling, randomization, exact, model-free tests); refused for Bartlett variants and symmetric types | 2026-12-04 |
| [DECISION-v1.1.0-TODO-298b](#DECISION-v1.1.0-TODO-298b) | [v1.1.0-TODO-298](release_v1_1_0.md) | (c) each beta_j row of `get_summary()` uses its coefficient's own Bell-McCaffrey / Imbens-Kolesar df | 2026-12-12 |
| [DECISION-v1.1.0-TODO-295](#DECISION-v1.1.0-TODO-295) | [v1.1.0-TODO-295](release_v1_1_0.md#todo-295) | (a) keep the pooled SE (inherent, documented); rows reworded, TODO ticked; exception to the TODO-294 tier-1 HC2 default | 2026-12-04 |
| [DECISION-v1.1.0-TODO-294x](#DECISION-v1.1.0-TODO-294x) | [v1.1.0-TODO-294](release_v1_1_0.md) | (c) InferenceSuite: key of resolved se / df under the table, and the se row follows the request's se | 2026-12-12 |
| [DECISION-v1.1.0-TODO-294w](#DECISION-v1.1.0-TODO-294w) | [v1.1.0-TODO-294](release_v1_1_0.md) | (b) the class's own Wald records its reference df so its CI prints it | 2026-12-12 |
| [DECISION-v1.1.0-TODO-294v](#DECISION-v1.1.0-TODO-294v) | [v1.1.0-TODO-294](release_v1_1_0.md) | (a) robust-SE vocabulary R-only in v1.1.0; Python parity (test 6) not applicable | 2026-12-12 |
| [DECISION-v1.1.0-TODO-294u](#DECISION-v1.1.0-TODO-294u) | [v1.1.0-TODO-294](release_v1_1_0.md) | (d) every row of the no-argument `get_summary()` table uses the default Wald sandwich (HC2 / CR2) | 2026-12-12 |
| [DECISION-v1.1.0-TODO-294t](#DECISION-v1.1.0-TODO-294t) | [v1.1.0-TODO-294](release_v1_1_0.md) | (c) `InferenceAllSimpleAverageDiff`: own Welch interval on unit designs, CR2 + Bell-McCaffrey on cluster / pair designs | 2026-12-12 |
| [DECISION-v1.1.0-TODO-294s](#DECISION-v1.1.0-TODO-294s) | [v1.1.0-TODO-294](release_v1_1_0.md) | (b) withhold the Wald fallback for every likelihood CI on log-binomial at a boundary MLE | 2026-12-11 |
| [DECISION-v1.1.0-TODO-294r](#DECISION-v1.1.0-TODO-294r) | [v1.1.0-TODO-294](release_v1_1_0.md) | (a) skip model-based fallbacks when φ̂ is missing (stale builds) | 2026-12-11 |
| [DECISION-v1.1.0-TODO-294q](#DECISION-v1.1.0-TODO-294q) | [v1.1.0-TODO-294](release_v1_1_0.md) | (a) identity-binomial boundary NA on both estimands | 2026-12-11 |
| [DECISION-v1.1.0-TODO-294p](#DECISION-v1.1.0-TODO-294p) | [v1.1.0-TODO-294](release_v1_1_0.md) | (b) identity-binomial: treatment-only fits exempt from the boundary NA for every SE type, as for the own Wald | 2026-12-11 |
| [DECISION-v1.1.0-TODO-294o](#DECISION-v1.1.0-TODO-294o) | [v1.1.0-TODO-294](release_v1_1_0.md) | (b) jackknife SE with an explicit df on the two risk-ratio classes: log scale, as their own jackknife-Wald | 2026-12-06 |
| [DECISION-v1.1.0-TODO-294n](#DECISION-v1.1.0-TODO-294n) | [v1.1.0-TODO-294](release_v1_1_0.md) | (a) NegBin HC1 k follows `nuisance`: p when θ held fixed (`sandwich` parity), p + 1 when estimated | 2026-12-06 |
| [DECISION-v1.1.0-TODO-294m](#DECISION-v1.1.0-TODO-294m) | [v1.1.0-TODO-294](release_v1_1_0.md) | (a) `edi_wald(nuisance = )` hidden from the printed spec at its default `"held_fixed"`, accepted on every class | 2026-12-06 |
| [DECISION-v1.1.0-TODO-294l](#DECISION-v1.1.0-TODO-294l) | [v1.1.0-TODO-294](release_v1_1_0.md) | (b) boundary MLE: every sandwich / classical `se` NA on both log- and identity-binomial | 2026-12-06 |
| [DECISION-v1.1.0-TODO-294k](#DECISION-v1.1.0-TODO-294k) | [v1.1.0-TODO-294](release_v1_1_0.md) | (b) `se = "classical"` on PropGCompMeanDiff is scaled by the Pearson dispersion (computed in C++) | 2026-12-06 |
| [DECISION-v1.1.0-TODO-294j](#DECISION-v1.1.0-TODO-294j) | [v1.1.0-TODO-294](release_v1_1_0.md) | (c) explicit df with the class's own SE: log-scale interval on the two risk-ratio classes; plain Wald accepted on Wilcox / Poisson / Poisson KK GEE | 2026-12-06 |
| [DECISION-v1.1.0-TODO-294i](#DECISION-v1.1.0-TODO-294i) | [v1.1.0-TODO-294](release_v1_1_0.md) | (a) jackknife with an explicit df keeps its bias-corrected centre; only the quantile changes | 2026-12-06 |
| [DECISION-v1.1.0-TODO-294h](#DECISION-v1.1.0-TODO-294h) | [v1.1.0-TODO-294](release_v1_1_0.md) | (a) the seven hard-wired-HC classes accept only `"class_default"` until their tier ships; no `se = "HC0"` alias | 2026-12-06 |
| [DECISION-v1.1.0-TODO-294g](#DECISION-v1.1.0-TODO-294g) | [v1.1.0-TODO-294](release_v1_1_0.md) | Follow the plan: a numeric / normal df is accepted with any `se`, incl. `"class_default"` and the jackknife (plain Wald with the class's own SE) | 2026-12-06 |
| [DECISION-v1.1.0-TODO-294f](#DECISION-v1.1.0-TODO-294f) | [v1.1.0-TODO-294](release_v1_1_0.md) | NegBin: both; default θ held fixed (matches `sandwich`), full M-estimator via `edi_wald(nuisance = "estimated")` on HC0 / HC1 | 2026-12-06 |
| [DECISION-v1.1.0-TODO-294e](#DECISION-v1.1.0-TODO-294e) | [v1.1.0-TODO-294](release_v1_1_0.md) | GLM / NegBin / gcomp fitters always return `sandwich_parts` (no opt-in argument) | 2026-12-06 |
| [DECISION-v1.1.0-TODO-294d](#DECISION-v1.1.0-TODO-294d) | [v1.1.0-TODO-294](release_v1_1_0.md) | Robust by default wherever computable: `edi_wald(se = "auto")` robust (294), `edi_asymp(variance = "auto")` robust where supported and calibrated at small n, else model; opt-out per call | 2026-12-04 |
| [DECISION-v1.1.0-TODO-294c](#DECISION-v1.1.0-TODO-294c) | [v1.1.0-TODO-294](release_v1_1_0.md) | CR2 / CR3 all-zero I − H_gg block: (a) zero contribution (clubSandwich, current EDI), count in `zero_block_clusters`, printed by `summary()` | 2026-12-03 |
| [DECISION-v1.1.0-TODO-294b](#DECISION-v1.1.0-TODO-294b) | [v1.1.0-TODO-294](release_v1_1_0.md) | CR2 df: both, `df_type = "bell_mccaffrey"` (working-independence BM, default) and `"imbens_kolesar"` (Imbens–Kolesár, `dfadjust` default) | 2026-12-03 |
| [DECISION-v1.1.0-TODO-294a](#DECISION-v1.1.0-TODO-294a) | [v1.1.0-TODO-294](release_v1_1_0.md) | GLM CR2: both, `"CR2a"` (whitened) and `"CR2b"` (clubSandwich variance-weighted); `"CR2"` = alias of CR2b | 2026-12-03 |
| [DECISION-v1.1.0-TODO-294](#DECISION-v1.1.0-TODO-294) | [v1.1.0-TODO-294](release_v1_1_0.md) | (b) switch the Wald default in v1.1.0: HC2 + Bell–McCaffrey df (linear), HC2 (GLM), HC1 (likelihood), CR2 + BM df / else CR1 with t(G − 1) (clusters); own robust SEs kept; HC3/HC4/CR3/classical documented as choices | 2026-12-02 |
| [DECISION-v1.1.0-TODO-292](#DECISION-v1.1.0-TODO-292) | [v1.1.0-TODO-292](release_v1_1_0.md) | (a) percent names from `alpha` on every CI, success and failure, via `edi_ci_names()`; 4 significant digits, upper = 100 minus lower | 2026-12-02 |
| [DECISION-v1.1.0-TODO-290g](#DECISION-v1.1.0-TODO-290g) | [v1.1.0-TODO-290](release_v1_1_0.md) | `InferenceAdvisor` accepts only designs passed through the convenience function `design_strip_w()` (deep clone, w = NA, w-derived state cleared, returned object inert and read-only); X / y args only when the design lacks them | 2026-12-01 |
| [DECISION-v1.1.0-TODO-290f](#DECISION-v1.1.0-TODO-290f) | [v1.1.0-TODO-290](release_v1_1_0.md) | `InferenceAdvisor`: all classes compete by default (`cross_estimand = TRUE`); ICH E9(R1) users set `cross_estimand = FALSE` + an estimand, validated with checkmate against the design's applicable classes | 2026-12-01 |
| [DECISION-v1.1.0-TODO-290e](#DECISION-v1.1.0-TODO-290e) | [v1.1.0-TODO-290](release_v1_1_0.md) | `InferenceAdvisor`: gate the recommended CI on coverage >= nominal within Bonferroni tolerance; tests keep only the size gate | 2026-12-01 |
| [DECISION-v1.1.0-TODO-290d](#DECISION-v1.1.0-TODO-290d) | [v1.1.0-TODO-290](release_v1_1_0.md) | `InferenceAdvisor`: checks must catch true size 0.07 (coverage 0.93) with 80% power under Bonferroni; redraws derived (~2,000 at K = 30) | 2026-12-01 |
| [DECISION-v1.1.0-TODO-290c](#DECISION-v1.1.0-TODO-290c) | [v1.1.0-TODO-290](release_v1_1_0.md) | `InferenceAdvisor` default ranking: highest worst-case power among size-passing procedures; shortest CI width breaks ties | 2026-12-01 |
| [DECISION-v1.1.0-TODO-290b](#DECISION-v1.1.0-TODO-290b) | [v1.1.0-TODO-290](release_v1_1_0.md) | `InferenceAdvisor`: no rule locking; never pass `w`, after run makes the choice, provenance hashes only; docs say run it before anyone sees `w`-dependent results (ICH E9 blind review) | 2026-12-01 |
| [DECISION-v1.1.0-TODO-290a](#DECISION-v1.1.0-TODO-290a) | [v1.1.0-TODO-290](release_v1_1_0.md) | `InferenceAdvisor` size pass: measured size <= alpha within Bonferroni tolerance (exact binomial, corrected over procedures) | 2026-12-01 |
| [DECISION-v1.1.0-TODO-289b](#DECISION-v1.1.0-TODO-289b) | [v1.1.0-TODO-289](release_v1_1_0.md) | (a) studentized default also for the 26 conditional-coefficient classes, once each has a sandwich SE (KK: once its design clears §2b) | 2026-12-01 |
| [DECISION-v1.1.0-TODO-289](#DECISION-v1.1.0-TODO-289) | [v1.1.0-TODO-289](release_v1_1_0.md) | (b) studentized randomization statistic is the default in v1.1.0 for in-scope classes; others keep the estimate | 2026-12-01 |
| [DECISION-v1.1.0-TODO-288c](#DECISION-v1.1.0-TODO-288c) | [v1.1.0-TODO-288](release_v1_1_0.md) | (d): cut the cost first (profile the two costliest classes, land v1.1.0-TODO-302 / 304), re-measure, then tier | 2026-12-06 |
| [DECISION-v1.1.0-TODO-288b](#DECISION-v1.1.0-TODO-288b) | [v1.1.0-TODO-288](release_v1_1_0.md) | (a): `exact` failures count as bugs only on the design(s) the test is tied to; reported elsewhere | 2026-12-01 |
| [DECISION-v1.1.0-TODO-288a](#DECISION-v1.1.0-TODO-288a) | [v1.1.0-TODO-288](release_v1_1_0.md) | (a) refined: keep `hetero_arm` as a report-only weak-null cell on studentized-default classes, plain statistic alongside | 2026-12-02 |
| [DECISION-v1.1.0-TODO-275](#DECISION-v1.1.0-TODO-275) | [v1.1.0-TODO-275](release_v1_1_0.md) | C++ safety lint Phase 2: (b) text name resolution in pre-push | 2026-11-29 |
| [DECISION-v1.1.0-TODO-273b](#DECISION-v1.1.0-TODO-273b) | [v1.1.0-TODO-273](release_v1_1_0.md) | (d) weekly cascade over clusters not in the content-hash cache, no cap; amended 2026-11-29: Haiku and Sonnet both screen | 2026-11-29 |
| [DECISION-v1.1.0-TODO-273a](#DECISION-v1.1.0-TODO-273a) | [v1.1.0-TODO-273](release_v1_1_0.md) | (b) issue plus one PR applying the mechanical decision-file fixes; contradictions stay in the issue | 2026-11-29 |
| [DECISION-v1.1.0-TODO-272h](#DECISION-v1.1.0-TODO-272h) | [v1.1.0-TODO-272](release_v1_1_0.md) | (a) every exported class documents its own `$new()`, incl. args from components/abstract parents | 2026-11-29 |
| [DECISION-v1.1.0-TODO-272g](#DECISION-v1.1.0-TODO-272g) | [v1.1.0-TODO-272](release_v1_1_0.md) | (a) keep help-page links to Inference's abstract placeholder methods | 2026-11-29 |
| [DECISION-v1.1.0-TODO-272f](#DECISION-v1.1.0-TODO-272f) | [v1.1.0-TODO-272](release_v1_1_0.md) | (a) make the `*_generic` aliases and assert guards private; only the CMH pair stays allowlisted | 2026-11-29 |
| [DECISION-v1.1.0-TODO-272e](#DECISION-v1.1.0-TODO-272e) | [v1.1.0-TODO-272](release_v1_1_0.md) | (e) closed: v1.1.0-TODO-299 Phase 4 deletes the 9 wrappers, nothing moves to the Ext lists | 2026-12-06 |
| [DECISION-v1.1.0-TODO-272d](#DECISION-v1.1.0-TODO-272d) | [v1.1.0-TODO-272](release_v1_1_0.md) | (b′) a missing / zero / non-finite SE gives an NA `edi_result` with `nonestimable_reason`, never an error, in every family | 2026-12-06 |
| [DECISION-v1.1.0-TODO-272c](#DECISION-v1.1.0-TODO-272c) | [v1.1.0-TODO-272](release_v1_1_0.md) | handed to v1.1.0-TODO-299: the unified API rewires the Beta / ZOIB randomization p-value; no pin change now | 2026-12-03 |
| [DECISION-v1.1.0-TODO-272](#DECISION-v1.1.0-TODO-272) | [v1.1.0-TODO-272](release_v1_1_0.md) | (b) paired-override rules run in pre-push too (and in the weekly audit) | 2026-11-26 |
| [DECISION-v1.1.0-TODO-269](#DECISION-v1.1.0-TODO-269) | [v1.1.0-TODO-269](release_v1_1_0.md) | (d) cap slow-list classes only (300 s / 300 replicates), on now | 2026-11-24 |
| [DECISION-v1.1.0-TODO-268](#DECISION-v1.1.0-TODO-268) | [v1.1.0-TODO-268](release_v1_1_0.md) | (b) sequential-MC early stop on by default for every class's randomization p-value (r >= 200), every statistic | 2026-12-03 |
| [DECISION-v1.1.0-TODO-267b](#DECISION-v1.1.0-TODO-267b) | [v1.1.0-TODO-267](release_v1_1_0.md) | (a) + (d): no randomization CI for the KK CLMM classes; their randomization p-value refuses `delta != 0` | 2026-11-24 |
| [DECISION-v1.1.0-TODO-267](#DECISION-v1.1.0-TODO-267) | [v1.1.0-TODO-267](release_v1_1_0.md) | (a) opt-in score-at-the-null statistic via `compute_rand_two_sided_pval(type = "score")` on the KK CLMM classes; default unchanged | 2026-11-24 |
| [DECISION-v1.1.0-TODO-266](#DECISION-v1.1.0-TODO-266) | [v1.1.0-TODO-266](release_v1_1_0.md) | (a) ruled out: CLMM redraws keep their own-data start; the observed-fit warm start reaches the same maxima but is 3-25% slower | 2026-11-24 |
| [DECISION-v1.1.0-TODO-265a](#DECISION-v1.1.0-TODO-265a) | [v1.1.0-TODO-265](release_v1_1_0.md) | (b) single-start Newton retry except at a far-from-stationary boundary, then (d) the kernel KKT polish | 2026-11-23 |
| [DECISION-v1.1.0-TODO-265b](#DECISION-v1.1.0-TODO-265b) | [v1.1.0-TODO-265](release_v1_1_0.md) | (a) accept: degenerate n = 50 redraws that used to be `NA` now return values; some n = 50 rand p-values move (up to 0.039) | 2026-11-24 |
| [DECISION-v1.1.0-TODO-218a](#DECISION-v1.1.0-TODO-218a) | [v1.1.0-TODO-218](release_v1_1_0.md) | CountPoisson blocking-design fix accepted (stratified within-block jackknife fallback) | 2026-11-19 |
| [DECISION-v1.1.0-TODO-217](#DECISION-v1.1.0-TODO-217) | [v1.1.0-TODO-217](release_v1_1_0.md) | ZINB n = 50 oversize ruled inherent (small-sample degeneracy) | 2026-11-19 |
| [DECISION-v1.1.0-TODO-216](#DECISION-v1.1.0-TODO-216) | [v1.1.0-TODO-216](release_v1_1_0.md) | ZIP `~1` oversize ruled inherent (misspecification), documented | 2026-11-19 |
| [DECISION-v1.1.0-TODO-215](#DECISION-v1.1.0-TODO-215) | [v1.1.0-TODO-215](release_v1_1_0.md) | ExtendedRobins rows stay for now, citing this TODO; owner revisits later | 2026-11-17 |
| [DECISION-v1.1.0-TODO-200c](#DECISION-v1.1.0-TODO-200c) | [v1.1.0-TODO-200](release_v1_1_0.md) | legacy IVWC KK conditional-logit class also moves off glm.fit to the native logistic kernel | 2026-12-14 |
| [DECISION-v1.1.0-TODO-194a](#DECISION-v1.1.0-TODO-194a) | [v1.1.0-TODO-194](release_v1_1_0.md) | path-audit gate: complete cloud campaign or local regeneration, whichever first | 2026-11-13 |
| [DECISION-v1.1.0-TODO-194b](#DECISION-v1.1.0-TODO-194b) | [v1.1.0-TODO-194](release_v1_1_0.md) | cloud comprehensive study runs 50 reps | 2026-11-13 |
| [DECISION-v1.1.0-TODO-184](#DECISION-v1.1.0-TODO-184) | [v1.1.0-TODO-184](release_v1_1_0.md) | frailty `~1` score rows: inherent misspecification, rows stay | 2026-11-12 |
| [DECISION-v1.1.0-TODO-174b](#DECISION-v1.1.0-TODO-174b) | [v1.1.0-TODO-174](release_v1_1_0.md) | (a) ZIP robust likelihood tests by default (via DECISION-v1.1.0-TODO-294d), after its n = 50 check | 2026-12-04 |
| [DECISION-v1.1.0-TODO-174](#DECISION-v1.1.0-TODO-174) | [v1.1.0-TODO-174](release_v1_1_0.md) | (a) robust score / LR / gradient are HurdlePoisson's default; ZIP decided separately (DECISION-v1.1.0-TODO-174b) | 2026-11-26 |
| [DECISION-v1.1.0-TODO-163](#DECISION-v1.1.0-TODO-163) | [v1.1.0-TODO-163](release_v1_1_0.md) | 1.0.5: keep grading KK StratCox `~.` against the harness truth; known limitation in NEWS | 2026-10-31 |
| [DECISION-v1.1.0-TODO-158](#DECISION-v1.1.0-TODO-158) | [v1.1.0-TODO-158](release_v1_1_0.md) | observational classes get the `Fixed` prefix; old names deprecated for one release | 2026-10-25 |
| [DECISION-v1.1.0-TODO-61](#DECISION-v1.1.0-TODO-61) | [v1.1.0-TODO-61](release_v1_1_0.md) | Cox ties: Efron default, Breslow available | 2026-10-19 |
| [DECISION-v1.1.0-TODO-48](#DECISION-v1.1.0-TODO-48) | [v1.1.0-TODO-48](release_v1_1_0.md) | portable build by default everywhere; `EDI_PORTABLE=0` opt-in | 2026-10-14 |
| [DECISION-v1.1.0-TODO-17w](#DECISION-v1.1.0-TODO-17w) | [v1.1.0-TODO-17w](release_v1_1_0.md) | after the CI root search, re-check each final bound with one cold-start refit (fixes warm-start-fooled bounds such as ZINB) | 2026-12-14 |
| [DECISION-v1.1.0-TODO-15c](#DECISION-v1.1.0-TODO-15c) | [v1.1.0-TODO-15c](release_v1_1_0.md) | full hard `dead` -> `uncensored` rename, no compat alias | 2026-08-19 |
| [DECISION-v1.1.0-TODO-5i](#DECISION-v1.1.0-TODO-5i) | [v1.1.0-TODO-5](release_v1_1_0.md) | (c) per-call `fit` argument on every verb taking a spec (`edi_ml()` default, `edi_firth()`, later median-BR / ridge / L1); not an estimate_type | 2026-12-06 |
| [DECISION-v1.1.0-TODO-5h](#DECISION-v1.1.0-TODO-5h) | [v1.1.0-TODO-5](release_v1_1_0.md), [v1.1.0-TODO-299](release_v1_1_0.md) | (d) unified four-verb API (`compute_estimate` / `compute_se` / `compute_pval` / `compute_ci`) with procedure specs, smart defaults and registry-driven checks; revises 5a / 5b | 2026-12-04 |
| [DECISION-v1.1.0-TODO-5g](#DECISION-v1.1.0-TODO-5g) | [v1.1.0-TODO-5](release_v1_1_0.md) | (a) Keep refusing procedures that do not read the estimate type yet; extend one at a time | 2026-12-04 |
| [DECISION-v1.1.0-TODO-5f](#DECISION-v1.1.0-TODO-5f) | [v1.1.0-TODO-5](release_v1_1_0.md) | (a) Refuse Wald under a non-raw type until the type declares `supplies_se` | 2026-12-04 |
| [DECISION-v1.1.0-TODO-5e](#DECISION-v1.1.0-TODO-5e) | [v1.1.0-TODO-5](release_v1_1_0.md) | (a) Refuse jackknife_bc / param_bootstrap on bootstrap and randomization paths (nested resampling) | 2026-12-04 |
| [DECISION-v1.1.0-TODO-5d](#DECISION-v1.1.0-TODO-5d) | [v1.1.0-TODO-5](release_v1_1_0.md) | (a) Keep `jackknife_always_nonestimable` on the six always-NA classes | 2026-12-04 |
| [DECISION-v1.1.0-TODO-5c](#DECISION-v1.1.0-TODO-5c) | [v1.1.0-TODO-5](release_v1_1_0.md) | Closed by 5h (d): the named param-bootstrap / jackknife methods are removed; tuning moves into specs | 2026-12-04 |
| [DECISION-v1.1.0-TODO-5b](#DECISION-v1.1.0-TODO-5b) | [v1.1.0-TODO-5](release_v1_1_0.md) | (b) `compute_estimate()` follows the current `estimate_type` (constructor or setter) | 2026-12-03 |
| [DECISION-v1.1.0-TODO-5a](#DECISION-v1.1.0-TODO-5a) | [v1.1.0-TODO-5](release_v1_1_0.md) | revised 2026-12-03 to (a′): stateful `set_estimate_type()` / `get_estimate_type()` read by the resampling hooks, plus an optional `estimate_type` constructor argument on the `Inference` root (was (b) stateless dispatcher, 2026-12-02) | 2026-12-03 |
| [DECISION-v1.1.0-TODO-3c](#DECISION-v1.1.0-TODO-3c) | [v1.1.0-TODO-3](release_v1_1_0.md) | first `SolverDiagnostics` adopters: KK cond-adj-cat logit, KK cond-logit OneLik and stereotype logit | 2026-12-13 |
| [DECISION-v1.1.0-TODO-3b](#DECISION-v1.1.0-TODO-3b) | [v1.1.0-TODO-3](release_v1_1_0.md) | `get_last_fit_diagnostics()` public now, on the classes that compose `SolverDiagnostics` | 2026-12-13 |
| [DECISION-v1.1.0-TODO-3a](#DECISION-v1.1.0-TODO-3a) | [v1.1.0-TODO-3](release_v1_1_0.md) | non-estimable reasons are `<family prefix>_<code>`, codes from one fixed list | 2026-12-13 |
| [DECISION-v1.1.0-TODO-1a](#DECISION-v1.1.0-TODO-1a) | [v1.1.0-TODO-1](release_v1_1_0.md) | Cox-family randomization CI: refuse, like the stratified class | 2026-09-06 |
| [DECISION-v1.0.7-TODO-261](#DECISION-v1.0.7-TODO-261) | [v1.0.7-TODO-261](release_v1_0_7.md#todo-261) | document the lattice effect and retain the existing Wald defaults | 2026-12-12 |
| [DECISION-v1.0.7-TODO-259](#DECISION-v1.0.7-TODO-259) | [v1.0.7-TODO-259](release_v1_0_7.md#todo-259) | keep campaign triage and drop per-cell issue automation | 2026-12-12 |
| [DECISION-v1.0.7-TODO-229](#DECISION-v1.0.7-TODO-229) | [v1.0.7-TODO-229](release_v1_0_7.md#todo-229) | ungate KK21 replay for every class at delta = 0 (observed pairs; replay pairings ignored); delta != 0 and the score CI refuse there; KK21stepwise still refuses | 2026-12-10 |
| [DECISION-v1.0.7-TODO-226](#DECISION-v1.0.7-TODO-226) | [v1.0.7-TODO-226](release_v1_0_7.md#todo-226) | (b): exact per-delta replay as an opt-in, `condition_on_ws_for_rand_tests = FALSE`, now also on KK21; conditional default `TRUE` kept, not deleted | 2026-12-03 |
| [DECISION-v1.0.7-TODO-213](#DECISION-v1.0.7-TODO-213) | [v1.1.0-TODO-277](release_v1_1_0.md#todo-277) | every recommendation (one `covariate_drop` control argument, `"diagnostic"` order, defaults may change results); all of M1-M7 in v1.1.0 | 2026-11-29 |
| [DECISION-v1.0.7-TODO-254](#DECISION-v1.0.7-TODO-254) | [v1.0.7-TODO-254](release_v1_0_7.md#todo-254) | (a) design order at every column-reduction site, plus a once-per-object warning when the treatment is not identified from the covariates | 2026-11-29 |
| [DECISION-v1.0.7-TODO-252](#DECISION-v1.0.7-TODO-252) | [v1.0.7-TODO-252](release_v1_0_7.md#todo-252) | (b): refuse DepCensTransform up front, with a named reason, when the likelihood provably has no maximum | 2026-11-30 |
| [DECISION-v1.0.7-TODO-242](#DECISION-v1.0.7-TODO-242) | [v1.0.7-TODO-242](release_v1_0_7.md#todo-242) | new bootstrap flag `reimpute_missing_vals_each_resample`, default FALSE (resamples keep the original imputation) | 2026-11-26 |
| [DECISION-v1.0.7-TODO-242b](#DECISION-v1.0.7-TODO-242b) | [v1.0.7-TODO-242](release_v1_0_7.md#todo-242) | (a): the BCa jackknife re-imputes each leave-out under `reimpute_missing_vals_each_resample = TRUE` (current behaviour) | 2026-11-29 |
| [DECISION-v1.0.7-TODO-240b](#DECISION-v1.0.7-TODO-240b) | [v1.0.7-TODO-240](release_v1_0_7.md#todo-240) | (c): on the icenReg path a diverged nuisance coefficient keeps the treatment estimate with the warning; the SE is NA | 2026-11-30 |
| [DECISION-v1.0.7-TODO-240](#DECISION-v1.0.7-TODO-240) | [v1.0.7-TODO-240](release_v1_0_7.md#todo-240) | (b) plus a warning: only the treatment coefficient decides estimability; a diverged nuisance coefficient gets the estimate, a generalized-inverse Wald SE (NA if unstable) and `edi_coxph_nuisance_diverged_warning` | 2026-11-29 |
| [DECISION-v1.0.7-TODO-237](#DECISION-v1.0.7-TODO-237) | [v1.0.7-TODO-237](release_v1_0_7.md#todo-237) | incremental imputation is the sequential designs' default; `sequential_imputation` / `imputation_refit_proportion` (0.25) constructor arguments | 2026-11-27 |
| [DECISION-v1.0.7-TODO-234](#DECISION-v1.0.7-TODO-234) | [v1.0.7-TODO-234](release_v1_0_7.md#todo-234) | (a): once per call everywhere; every public call that returns a procedure NA warns, no per-object "already warned" flag; resampling inner loops stay silent | 2026-11-29 |
| [DECISION-v1.0.7-TODO-236](#DECISION-v1.0.7-TODO-236) | [v1.0.7-TODO-236](release_v1_0_7.md#todo-236) | (b): real-data crash corpus per-case limit 120 s; `--n-max` stays 2,000 | 2026-11-29 |
| [DECISION-v1.0.7-TODO-235b](#DECISION-v1.0.7-TODO-235b) | [v1.0.7-TODO-235](release_v1_0_7.md#todo-235) | (c): the RobustPoisson hardened point refit rejects a fit whose smallest fitted mean is below 1e-8 times the mean count, not one with a coefficient beyond |15| | 2026-11-30 |
| [DECISION-v1.0.7-TODO-235](#DECISION-v1.0.7-TODO-235) | [v1.0.7-TODO-235](release_v1_0_7.md#todo-235) | (b) ending in (c): a non-converged `InferenceCountRobustPoisson` point fit is refit through the bootstrap refit's hardened column drop, down to treatment-only; every public call warns which covariates were dropped | 2026-11-29 |
| [DECISION-v1.0.7-TODO-180](#DECISION-v1.0.7-TODO-180) | [v1.0.7-TODO-180](release_v1_0_7.md#todo-180) | (a) accept: the small-arm quantile Wald cells get accepted rows citing their TODO (also covers v1.0.7-TODO-163); quantreg "nid" SE unchanged | 2026-11-27 |
| [DECISION-v1.0.7-TODO-177](#DECISION-v1.0.7-TODO-177) | [v1.0.7-TODO-177](release_v1_0_7.md#todo-177) | preserve larger groups and qualify an adaptive quadrature path before enabling it | 2026-12-11 |
| [DECISION-v1.0.7-TODO-169](#DECISION-v1.0.7-TODO-169) | [v1.0.7-TODO-169](release_v1_0_7.md#todo-169) | (a): the calibration study gives `InferenceOrdinalCauchitRegr` (and, extended the same day, `InferenceOrdinalKKCLMMCauchit`) latent-Cauchy data (`CAL_DGP_BY_CLASS`); no package change | 2026-11-27 |
| [DECISION-v1.0.7-TODO-159](#DECISION-v1.0.7-TODO-159) | [v1.0.7-TODO-159](release_v1_0_7.md#todo-159) | accept the confirmed treatment-only Weibull exceptions until robust defaults pass | 2026-12-11 |
| [DECISION-v1.0.7-TODO-156](#DECISION-v1.0.7-TODO-156) | [v1.0.7-TODO-156](release_v1_0_7.md#todo-156) | (a): keep the jackknife dropped from the six quantile classes | 2026-12-03 |
| [DECISION-v1.0.7-TODO-148d](#DECISION-v1.0.7-TODO-148d) | [v1.0.7-TODO-148](release_v1_0_7.md#todo-148) | (a) accept; the AdjCat golden moves to a noisy fixture with a finite MLE | 2026-12-07 |
| [DECISION-v1.0.7-TODO-148b](#DECISION-v1.0.7-TODO-148b) | [v1.0.7-TODO-148](release_v1_0_7.md#todo-148) | (a): the ordinal classes honour `set_optimization_alg()` (pass-through under TODO-148) | 2026-12-07 |
| [DECISION-v1.0.7-TODO-148a](#DECISION-v1.0.7-TODO-148a) | [v1.0.7-TODO-148](release_v1_0_7.md#todo-148) | (e): L-BFGS at tol 1e-14 / maxit 5000, no Newton polish; `*_with_var_cpp` kernels gain `maxit` / `tol` | 2026-12-07 |
| [DECISION-v1.0.7-TODO-145](#DECISION-v1.0.7-TODO-145) | [v1.0.7-TODO-145](release_v1_0_7.md#todo-145) | (b): new constructor argument `max_abs_reasonable_treatment_coef` (default 10) in the KK cond-logit OneLik and KK GLMM classes | 2026-11-29 |
| [DECISION-v1.0.7-TODO-137](#DECISION-v1.0.7-TODO-137) | [v1.0.7-TODO-137](release_v1_0_7.md#todo-137) | (b): negate HurdlePoisson's printed `hurdle:` rows so both hurdle classes print P(Y > 0) as documented | 2026-11-29 |
| [DECISION-v1.0.7-TODO-133](#DECISION-v1.0.7-TODO-133) | [v1.0.7-TODO-133](release_v1_0_7.md#todo-133) | (a): keep the 1e-300 lower p-value floor in the Combined Evidence Cauchy combination; upper cap stays 1 - 1e-4 | 2026-11-29 |
| [DECISION-v1.0.7-TODO-102](#DECISION-v1.0.7-TODO-102) | [v1.0.7-TODO-102](release_v1_0_7.md#todo-102) | trials above 5,000 rows subsampled to 2,000; control vs first other arm; percentile bootstrap; explained NAs are nonestimable | 2026-11-26 |
| [DECISION-v1.0.7-TODO-64b](#DECISION-v1.0.7-TODO-64b) | [v1.1.0-TODO-303](release_v1_1_0.md#todo-303) | MOVER combination with 95%-interval weights and an inverted p-value; DECISION-v1.0.7-TODO-22 does not wait | 2026-12-12 |
| [DECISION-v1.0.7-TODO-64](#DECISION-v1.0.7-TODO-64) | [v1.1.0-TODO-303](release_v1_1_0.md#todo-303) | (a): implement real Newcombe (Wilson-score) intervals and keep the class name, in v1.1.0; combination method still open | 2026-12-04 |
| [DECISION-v1.0.7-TODO-52](#DECISION-v1.0.7-TODO-52) | [v1.0.7-TODO-52](release_v1_0_7.md#todo-52) | (b): drop linearly dependent columns silently, and say so in the docs | 2026-12-04 |
| [DECISION-v1.0.7-TODO-32](#DECISION-v1.0.7-TODO-32) | [v1.0.7-TODO-32](release_v1_0_7.md#todo-32) | (b) weight the integrated likelihood of each pair in the long-term Bayesian bootstrap | 2026-12-11 |
| [DECISION-v1.0.7-TODO-23](#DECISION-v1.0.7-TODO-23) | [v1.0.7-TODO-23](release_v1_0_7.md#todo-23) | (a): the calibration study gives `InferenceIncidLogBinomial` log-link incidence data (`CAL_DGP_BY_CLASS`, dgp `incidence_log`); no package change | 2026-11-27 |
| [DECISION-v1.0.7-TODO-23b](#DECISION-v1.0.7-TODO-23b) | [v1.0.7-TODO-23](release_v1_0_7.md#todo-23) | (a): keep the 0.9 probability cap in the log-link data at n = 50 power50 / power80 | 2026-11-28 |
| [DECISION-v1.0.7-TODO-22](#DECISION-v1.0.7-TODO-22) | [v1.0.7-TODO-22](release_v1_0_7.md#todo-22) | (e) accept the measured n = 50 KK risk-difference Wald exceptions | 2026-12-11 |
| [DECISION-v1.0.7-TODO-21](#DECISION-v1.0.7-TODO-21) | [v1.0.7-TODO-21](release_v1_0_7.md#todo-21) | (b) remove four calibration exceptions now and await campaign confirmation for TODOs 21, 23, 169 and 220 | 2026-12-11 |
| [DECISION-v1.0.7-TODO-16](#DECISION-v1.0.7-TODO-16) | [v1.0.7-TODO-16](release_v1_0_7.md#todo-16) | match by subject count and show the campaign sample size and formula category | 2026-12-11 |
| [DECISION-v1.0.7-TODO-13](#DECISION-v1.0.7-TODO-13) | [v1.0.7-TODO-13](release_v1_0_7.md#todo-13) | (a) accept the measured ZIP/ZINB boundary exceptions and defer calibration improvements to v1.1.0 | 2026-12-11 |
| [DECISION-v1.0.7-TODO-12](#DECISION-v1.0.7-TODO-12) | [v1.0.7-TODO-12](release_v1_0_7.md#todo-12) | (b): the required C++ check replays the committed fuzz inputs only; the random 60 s search moves to its own job, never required | 2026-12-06 |
| [DECISION-v1.0.7-TODO-7b](#DECISION-v1.0.7-TODO-7b) | [v1.0.7-TODO-7](release_v1_0_7.md#todo-7) | (b) identity-binomial own Wald NA at a boundary MLE; covered by DECISION-v1.1.0-TODO-294l | 2026-12-06 |
| [DECISION-v1.0.7-TODO-7a](#DECISION-v1.0.7-TODO-7a) | [v1.0.7-TODO-7](release_v1_0_7.md#todo-7) | (b) log-binomial LR interval NA (not a warned Wald fallback) when inversion fails at a boundary MLE | 2026-12-06 |
| [DECISION-v1.0.6-TODO-429](#DECISION-v1.0.6-TODO-429) | [v1.0.7-TODO-179](release_v1_0_7.md#todo-179) | StereotypeLogit asymp_ci / asymp_pval become known failures of the worker-count sweep (reported, not asserted); cause still open | 2026-11-25 |
| [DECISION-v1.0.6-TODO-427](#DECISION-v1.0.6-TODO-427) | [v1.0.6-TODO-234](release_v1_0_6.md#todo-234) | accept both benchmark slowdowns (OrderedProbit fit, OLS rand p-value) and allowlist the rows | 2026-11-24 |
| [DECISION-v1.0.6-TODO-410](#DECISION-v1.0.6-TODO-410) | [v1.0.6-TODO-228](release_v1_0_6.md#todo-228) | keep the L-BFGS Newton finish everywhere, accept the 1.3x-3x cost, allowlist the slowed benchmark rows (confirmed after a same-day revision was withdrawn) | 2026-11-23 |
| [DECISION-v1.0.6-TODO-409c](#DECISION-v1.0.6-TODO-409c) | [v1.0.6-TODO-227](release_v1_0_6.md#todo-227) | calibration campaigns gate x.y.0 releases only; the unfinished campaign does not gate 1.0.5 | 2026-11-23 |
| [DECISION-v1.0.6-TODO-380a](#DECISION-v1.0.6-TODO-380a) | [v1.0.6-TODO-225](release_v1_0_6.md#todo-225) | new testing type `lik_ratio_bartlett_approx_design_conservative` | 2026-11-21 |
| [DECISION-v1.0.6-TODO-380b](#DECISION-v1.0.6-TODO-380b) | [v1.0.6-TODO-225](release_v1_0_6.md#todo-225) | `InferenceCountPoisson` gets the same split (default Bartlett result changes) | 2026-11-21 |
| [DECISION-v1.0.6-TODO-380d](#DECISION-v1.0.6-TODO-380d) | [v1.0.6-TODO-225](release_v1_0_6.md#todo-225) | rank tests drop the bootstrap fallback (NA + reason); Poisson best-available Bartlett pair stays model-only | 2026-11-23 |
| [DECISION-v1.0.6-TODO-380c](#DECISION-v1.0.6-TODO-380c) | [v1.0.6-TODO-225](release_v1_0_6.md#todo-225) | the testing type you ask for is the test you get (no silent Wald -> bootstrap fallback) | 2026-11-21 |
| [DECISION-v1.0.6-TODO-373](#DECISION-v1.0.6-TODO-373) | [v1.0.7-TODO-157](release_v1_0_7.md#todo-157) | (a) drop the KK GEE mixin's stale incidence refusal; `InferenceIncidKKGEE` uses the base draw-based randomization p-value | 2026-12-03 |
| [DECISION-v1.0.6-TODO-371](#DECISION-v1.0.6-TODO-371) | [v1.0.7-TODO-155](release_v1_0_7.md#todo-155) | Scale the `InferencePropGCompMeanDiff` model-based fallback by the Pearson dispersion; covered by DECISION-v1.1.0-TODO-294k | 2026-12-06 |
| [DECISION-v1.0.6-TODO-352](#DECISION-v1.0.6-TODO-352) | [v1.0.6-TODO-220](release_v1_0_6.md#todo-220) | set the version to 1.0.5 (next release to ship) | 2026-11-21 |
| [DECISION-v1.0.6-TODO-327](#DECISION-v1.0.6-TODO-327) | [v1.0.6-TODO-208](release_v1_0_6.md#todo-208) | Bartlett LR stays model-only; design-conservative variant becomes its own option (v1.0.6-TODO-225) | 2026-11-21 |
| [DECISION-v1.0.6-TODO-326](#DECISION-v1.0.6-TODO-326) | [v1.0.6-TODO-176](release_v1_0_6.md#todo-176) | DepCens Bayesian bootstrap unsupported (warn, NA) | 2026-11-21 |
| [DECISION-v1.0.6-TODO-308](#DECISION-v1.0.6-TODO-308) | [v1.0.7-TODO-78](release_v1_0_7.md#todo-78) | (a) reject exact survival event time zero at Design response entry | 2026-12-11 |
| [DECISION-v1.0.6-TODO-304](#DECISION-v1.0.6-TODO-304) | [v1.0.7-TODO-77](release_v1_0_7.md#todo-77) | refuse two-block BCa and offer the separately requested percentile bootstrap | 2026-12-11 |
| [DECISION-v1.0.6-TODO-303](#DECISION-v1.0.6-TODO-303) | [v1.0.7-TODO-76](release_v1_0_7.md#todo-76) | (a) allow the plain incidence randomization test at delta = 0 on every design; nonzero delta refused | 2026-12-03 |
| [DECISION-v1.0.6-TODO-298](#DECISION-v1.0.6-TODO-298) | [v1.0.6-TODO-185](release_v1_0_6.md#todo-185) | (a) n = NULL takes n from nrow(X_all); a disagreeing n keeps the error; assigning before subjects with n unknown errors | 2026-11-23 |
| [DECISION-v1.0.6-TODO-294](#DECISION-v1.0.6-TODO-294) | [v1.0.6-TODO-181](release_v1_0_6.md#todo-181) | best-of-k reference draws (realized allocations unchanged) | 2026-11-23 |
| [DECISION-v1.0.6-TODO-285](#DECISION-v1.0.6-TODO-285) | [v1.0.6-TODO-206](release_v1_0_6.md#todo-206) | 1.2-1.3x is close enough; no further speedups; allowlist row stays until the v1.0.6 release | 2026-11-21 |
| [DECISION-v1.0.6-TODO-270](#DECISION-v1.0.6-TODO-270) | [v1.0.7-TODO-122](release_v1_0_7.md#todo-122) | retain the five-block threshold with a narrow SPBR exception and targeted grid | 2026-12-11 |
| [DECISION-v1.0.6-TODO-270a](#DECISION-v1.0.6-TODO-270a) | [v1.0.7-TODO-122](release_v1_0_7.md#todo-122) | few permuted blocks per stratum: auto unit switches to observation_within_block | 2026-11-20 |
| [DECISION-v1.0.6-TODO-235](#DECISION-v1.0.6-TODO-235) | [v1.0.6-TODO-169](release_v1_0_6.md#todo-169) | refuse the surrogate Bayesian bootstrap of the loggamma Weibull frailty IVWC class | 2026-11-19 |
| [DECISION-v1.0.6-TODO-234](#DECISION-v1.0.6-TODO-234) | [v1.0.6-TODO-168](release_v1_0_6.md#todo-168) | align both treated-count roundings (changes realized allocations at ties / n = 3 mod 4) | 2026-11-19 |
| [DECISION-v1.0.6-TODO-233](#DECISION-v1.0.6-TODO-233) | [v1.0.6-TODO-167](release_v1_0_6.md#todo-167) | report the convex hull of the accepted set | 2026-11-20 |
| [DECISION-v1.0.6-TODO-232](#DECISION-v1.0.6-TODO-232) | [v1.0.6-TODO-166](release_v1_0_6.md#todo-166) | document now, no more start candidates; ridge detector in v1.1.0-TODO-258 | 2026-11-19 |
| [DECISION-v1.0.6-TODO-231a](#DECISION-v1.0.6-TODO-231a) | [v1.0.6-TODO-165](release_v1_0_6.md#todo-165) | stratified jackknife variance: keep the rescaled replicates | 2026-11-20 |
| [DECISION-v1.0.6-TODO-231b](#DECISION-v1.0.6-TODO-231b) | [v1.0.6-TODO-165](release_v1_0_6.md#todo-165) | keep the stratified jackknife bias formula, documented | 2026-11-20 |
| [DECISION-v1.0.6-TODO-231c](#DECISION-v1.0.6-TODO-231c) | [v1.0.6-TODO-165](release_v1_0_6.md#todo-165) | ObservationalDesignBlocks with < 5 blocks: delete one observation within a block | 2026-11-20 |
| [DECISION-v1.0.6-TODO-231d](#DECISION-v1.0.6-TODO-231d) | [v1.0.6-TODO-165](release_v1_0_6.md#todo-165) | stratified jackknife-Wald uses t with df = sum_h(n_h - 1) | 2026-11-20 |
| [DECISION-v1.0.6-TODO-230a](#DECISION-v1.0.6-TODO-230a) | [v1.0.6-TODO-164](release_v1_0_6.md#todo-164) | g-comp RR subsampling cap default 0.8 (was 0.95) | 2026-11-20 |
| [DECISION-v1.0.6-TODO-230b](#DECISION-v1.0.6-TODO-230b) | [v1.0.6-TODO-164](release_v1_0_6.md#todo-164) | symmetric centered p-value for every ratio pivot | 2026-11-20 |
| [DECISION-v1.0.6-TODO-230c](#DECISION-v1.0.6-TODO-230c) | [v1.0.6-TODO-164](release_v1_0_6.md#todo-164) | user-settable generic cap: yes, later (v1.0.6-TODO-204) | 2026-11-20 |
| [DECISION-v1.0.6-TODO-222](#DECISION-v1.0.6-TODO-222) | [v1.0.6-TODO-163](release_v1_0_6.md#todo-163) | the R guard is the fix; the C++ root fix is optional later | 2026-11-19 |
| [DECISION-v1.0.6-TODO-220](#DECISION-v1.0.6-TODO-220) | [v1.0.6-TODO-161](release_v1_0_6.md#todo-161) | keep glm's expected-information Wald SE for probit / identity / log binomial (documented exception) | 2026-11-19 |
| [DECISION-v1.0.6-TODO-218a](#DECISION-v1.0.6-TODO-218a) | [v1.0.6-TODO-159](release_v1_0_6.md#todo-159) | softer "no evidence of zero inflation" message instead of the warning | 2026-11-19 |
| [DECISION-v1.0.6-TODO-218b](#DECISION-v1.0.6-TODO-218b) | [v1.0.6-TODO-159](release_v1_0_6.md#todo-159) | 5% cutoff for the no-inflation message confirmed | 2026-11-19 |
| [DECISION-v1.0.6-TODO-215a](#DECISION-v1.0.6-TODO-215a) | [v1.0.6-TODO-156](release_v1_0_6.md#todo-156) | Wald uses observed information by default (Fisher at the MLE on request since DECISION-v1.1.0-TODO-313b); "fisher" stays the score-test default | 2026-11-19 |
| [DECISION-v1.0.6-TODO-215b](#DECISION-v1.0.6-TODO-215b) | [v1.0.6-TODO-156](release_v1_0_6.md#todo-156) | partial PO on VGAM: publish the observed SE at the VGAM MLE | 2026-11-20 |
| [DECISION-v1.0.6-TODO-213](#DECISION-v1.0.6-TODO-213) | [v1.0.6-TODO-154](release_v1_0_6.md#todo-154) | pass the realized treated count to the kernel; only redraws change | 2026-11-19 |
| [DECISION-v1.0.6-TODO-212](#DECISION-v1.0.6-TODO-212) | [v1.0.6-TODO-153](release_v1_0_6.md#todo-153) | bump `EDI_TUNING_SCHEMA_VERSION` 1 -> 2; users re-tune once | 2026-11-19 |
| [DECISION-v1.0.6-TODO-211](#DECISION-v1.0.6-TODO-211) | [v1.0.6-TODO-152](release_v1_0_6.md#todo-152) | delete the orphan scripts `heavy_paths.R` / `heavy_only.R` | 2026-11-19 |
| [DECISION-v1.0.6-TODO-210a](#DECISION-v1.0.6-TODO-210a) | [v1.0.6-TODO-151](release_v1_0_6.md#todo-151) | record the three LR-bootstrap CI reasons in `procedure_failure_reason` | 2026-11-19 |
| [DECISION-v1.0.6-TODO-210b](#DECISION-v1.0.6-TODO-210b) | [v1.0.6-TODO-151](release_v1_0_6.md#todo-151) | error up front when B < 2/alpha - 1 (breaking) | 2026-11-19 |
| [DECISION-v1.0.6-TODO-209](#DECISION-v1.0.6-TODO-209) | [v1.0.6-TODO-150](release_v1_0_6.md#todo-150) | leave the default tolerance | 2026-11-19 |
| [DECISION-v1.0.6-TODO-208a](#DECISION-v1.0.6-TODO-208a) | [v1.0.6-TODO-149](release_v1_0_6.md#todo-149) | guard via v1.0.6-TODO-6 candidate 1; BRT reusable worker added to its scope | 2026-11-19 |
| [DECISION-v1.0.6-TODO-208b](#DECISION-v1.0.6-TODO-208b) | [v1.0.6-TODO-149](release_v1_0_6.md#todo-149) | clear "estimand not supported" error now; `InferenceCountNegBin` added to v1.4.0-TODO-17 | 2026-11-19 |
| [DECISION-v1.0.6-TODO-206](#DECISION-v1.0.6-TODO-206) | [v1.0.6-TODO-147](release_v1_0_6.md#todo-147) | document that the estimate need not lie in the exact CI; regenerate the matching-design rows | 2026-11-19 |
| [DECISION-v1.0.6-TODO-204](#DECISION-v1.0.6-TODO-204) | [v1.0.6-TODO-145](release_v1_0_6.md#todo-145) | add a little noise to both tuning fixtures | 2026-11-19 |
| [DECISION-v1.0.6-TODO-203](#DECISION-v1.0.6-TODO-203) | [v1.0.6-TODO-144](release_v1_0_6.md#todo-144) | probit on a one-level response returns NA; the old zeros were a bug | 2026-11-20 |
| [DECISION-v1.0.6-TODO-201](#DECISION-v1.0.6-TODO-201) | [v1.0.6-TODO-142](release_v1_0_6.md#todo-142) | add `supports_fisher_information()` to PropOdds; check cauchit / cloglog; verify the information per link | 2026-11-19 |
| [DECISION-v1.0.6-TODO-197](#DECISION-v1.0.6-TODO-197) | [v1.0.7-TODO-55](release_v1_0_7.md#todo-55) | delete the unused ZOIB wrapper `.fit_zero_one_inflated_beta` (done, with its dead helpers and tests) | 2026-12-14 |
| [DECISION-v1.0.6-TODO-195](#DECISION-v1.0.6-TODO-195) | [v1.0.6-TODO-140](release_v1_0_6.md#todo-140) | item (2): drop aliased count-part covariates on the positive rows, as `glm` does | 2026-11-19 |
| [DECISION-v1.0.6-TODO-191](#DECISION-v1.0.6-TODO-191) | [v1.0.6-TODO-137](release_v1_0_6.md#todo-137) | drop degenerate subsamples, NA above a 5% cap (later 0.8 under v1.0.6-TODO-164); Firth deferred | 2026-11-19 |
| [DECISION-v1.0.6-TODO-187](#DECISION-v1.0.6-TODO-187) | [v1.0.6-TODO-133](release_v1_0_6.md#todo-133) | disallow `n = NULL` for `DesignSeqOneByOneiBCRD` (breaking) | 2026-11-19 |
| [DECISION-v1.0.6-TODO-177](#DECISION-v1.0.6-TODO-177) | [v1.0.6-TODO-123](release_v1_0_6.md#todo-123) | sequential designs seed each assignment from (seed, subject index); session RNG untouched | 2026-11-18 |
| [DECISION-v1.0.6-TODO-175](#DECISION-v1.0.6-TODO-175) | [v1.0.6-TODO-121](release_v1_0_6.md#todo-121) | keep the log-scale width cap of 5 for theta-free RR intervals | 2026-11-19 |
| [DECISION-v1.0.6-TODO-168](#DECISION-v1.0.6-TODO-168) | [v1.0.6-TODO-116](release_v1_0_6.md#todo-116) | both: add a symmetric studentized log-RR interval and document the undercoverage | 2026-11-19 |
| [DECISION-v1.0.6-TODO-160](#DECISION-v1.0.6-TODO-160) | [v1.0.6-TODO-109](release_v1_0_6.md#todo-109) | both: +/-10 link-scale bound always; check RR on log(RR) | 2026-11-18 |
| [DECISION-v1.0.6-TODO-158a](#DECISION-v1.0.6-TODO-158a) | [v1.0.6-TODO-108](release_v1_0_6.md#todo-108) | perfect predictors: detect in the constructor, drop the columns with a warning | 2026-11-18 |
| [DECISION-v1.0.6-TODO-156](#DECISION-v1.0.6-TODO-156) | [v1.0.6-TODO-107](release_v1_0_6.md#todo-107) | keep the generic reason; no class-specific risk-diff reason | 2026-11-18 |
| [DECISION-v1.0.6-TODO-152](#DECISION-v1.0.6-TODO-152) | [v1.0.6-TODO-103](release_v1_0_6.md#todo-103) | (c) both: LBFGS candidate from pscl's start and zero-part separation detection | 2026-11-19 |
| [DECISION-v1.0.6-TODO-149](#DECISION-v1.0.6-TODO-149) | [v1.0.6-TODO-100](release_v1_0_6.md#todo-100) | keep `InferenceOrdinalGCompMeanDiff$get_standard_error()` private | 2026-11-18 |
| [DECISION-v1.0.6-TODO-147](#DECISION-v1.0.6-TODO-147) | [v1.0.6-TODO-99](release_v1_0_6.md#todo-99) | Zhang estimate uses all subjects, as documented | 2026-11-18 |
| [DECISION-v1.0.6-TODO-143](#DECISION-v1.0.6-TODO-143) | [v1.0.6-TODO-95](release_v1_0_6.md#todo-95) | allow the plain rand test/CI at nonzero delta under general censoring | 2026-11-18 |
| [DECISION-v1.0.6-TODO-138](#DECISION-v1.0.6-TODO-138) | [v1.0.6-TODO-92](release_v1_0_6.md#todo-92) | warn when a hardened refit drops a covariate, in every such class | 2026-11-18 |
| [DECISION-v1.0.6-TODO-135](#DECISION-v1.0.6-TODO-135) | [v1.0.6-TODO-89](release_v1_0_6.md#todo-89) | BCa also blocked below 5 deletion units | 2026-11-18 |
| [DECISION-v1.0.6-TODO-133](#DECISION-v1.0.6-TODO-133) | [v1.0.6-TODO-87](release_v1_0_6.md#todo-87) | an empty reservoir arm warns too | 2026-11-18 |
| [DECISION-v1.0.6-TODO-132](#DECISION-v1.0.6-TODO-132) | [v1.0.6-TODO-86](release_v1_0_6.md#todo-86) | option 1: `estimate_only` computes the same IVW combination | 2026-11-19 |
| [DECISION-v1.0.6-TODO-115](#DECISION-v1.0.6-TODO-115) | [v1.0.6-TODO-69](release_v1_0_6.md#todo-69) | fix the RMST horizon across randomization draws | 2026-11-18 |
| [DECISION-v1.0.6-TODO-101](#DECISION-v1.0.6-TODO-101) | [v1.0.6-TODO-59](release_v1_0_6.md#todo-59) | no new Python dependency; private numpy-only checks | 2026-11-18 |
| [DECISION-v1.0.6-TODO-99a](#DECISION-v1.0.6-TODO-99a) | [v1.0.6-TODO-57](release_v1_0_6.md#todo-57) | ~12 min strict article render accepted; no CI-size switch | 2026-11-18 |
| [DECISION-v1.0.6-TODO-99b](#DECISION-v1.0.6-TODO-99b) | [v1.0.6-TODO-57](release_v1_0_6.md#todo-57) | per-chunk opt-out for the deliberate warning chunk | 2026-11-18 |
| [DECISION-v1.0.6-TODO-98a](#DECISION-v1.0.6-TODO-98a) | [v1.0.6-TODO-56](release_v1_0_6.md#todo-56) | weekly CI job over every feature area | 2026-11-18 |
| [DECISION-v1.0.6-TODO-98b](#DECISION-v1.0.6-TODO-98b) | [v1.0.6-TODO-56](release_v1_0_6.md#todo-56) | weekly; Opus 5.5 effort high; $30 per-area cap; re-run unchanged areas every 42 days | 2026-11-18 |
| [DECISION-v1.0.6-TODO-95](#DECISION-v1.0.6-TODO-95) | [v1.0.6-TODO-54](release_v1_0_6.md#todo-54) | (b) unwarned declared non-estimable = silent NA; enforced after warning-capture regeneration, report-only until then | 2026-12-15 |
| [DECISION-v1.0.6-TODO-87](#DECISION-v1.0.6-TODO-87) | [v1.0.6-TODO-48](release_v1_0_6.md#todo-48) | keep the removal of the always-NaN keys | 2026-11-19 |
| [DECISION-v1.0.6-TODO-82](#DECISION-v1.0.6-TODO-82) | [v1.0.6-TODO-43](release_v1_0_6.md#todo-43) | keep `na.rm`, documented as "drop non-finite draws" | 2026-11-18 |
| [DECISION-v1.0.6-TODO-76](#DECISION-v1.0.6-TODO-76) | [v1.0.6-TODO-38](release_v1_0_6.md#todo-38) | KK with `n = NULL` matches once the model matrix exists; `n` not required | 2026-11-18 |
| [DECISION-v1.0.6-TODO-67](#DECISION-v1.0.6-TODO-67) | [v1.0.6-TODO-31](release_v1_0_6.md#todo-31) | (c) leave the results-freshness findings listed; the full 1.0.5 regeneration clears them | 2026-11-23 |
| [DECISION-v1.0.6-TODO-61](#DECISION-v1.0.6-TODO-61) | [v1.0.6-TODO-25](release_v1_0_6.md#todo-25) | randomization replicates never chain warm starts, for any class | 2026-11-19 |
| [DECISION-v1.0.6-TODO-60](#DECISION-v1.0.6-TODO-60) | [v1.0.6-TODO-24](release_v1_0_6.md#todo-24) | milder clamp (y(n-1)+0.5)/n in both KK21 proportion speedups | 2026-11-19 |
| [DECISION-v1.0.6-TODO-48](#DECISION-v1.0.6-TODO-48) | [v1.0.6-TODO-13](release_v1_0_6.md#todo-13) | (a) n_gh = 60 for KK CLMM (EDI's 20-node rule was off the MLE at sigma ~2-2.6) | 2026-11-24 |
| [DECISION-v1.0.6-TODO-17](#DECISION-v1.0.6-TODO-17) | [v1.0.7-TODO-14](release_v1_0_7.md#todo-14) | simulate a conservative two-look rule before activating it | 2026-12-11 |
| [DECISION-v1.0.6-TODO-12](#DECISION-v1.0.6-TODO-12) | [v1.0.6-TODO-2](release_v1_0_6.md#todo-2) | minimum 95% valid replicates, user-settable | 2026-11-19 |
| [DECISION-v1.0.6-TODO-4a](#DECISION-v1.0.6-TODO-4a) | [v1.0.6-TODO-1](release_v1_0_6.md#todo-1) | trailing partial permuted block merged into the previous block | 2026-11-19 |
| [DECISION-v1.0.6-TODO-4b](#DECISION-v1.0.6-TODO-4b) | [v1.0.6-TODO-1](release_v1_0_6.md#todo-1) | FixedBlocking: stratified JKn delete-one within strata (Wolter) | 2026-11-19 |
| [DECISION-v1.0.5-TODO-207](#DECISION-v1.0.5-TODO-207) | [v1.0.5-TODO-207](release_v1_0_5.md) | option 2: A/B with a host-tuned Python build; explained rows allowlisted, the rest in v1.0.7-TODO-188 | 2026-12-06 |
| [DECISION-v1.0.5-TODO-206](#DECISION-v1.0.5-TODO-206) | [v1.0.5-TODO-206](release_v1_0_5.md) | option 1: allowlist slow-path, warned and harness-refusal rows; v1.0.7-TODO-189-206 for silent NAs and unexplained removals | 2026-12-06 |
| [DECISION-v1.0.5-TODO-205](#DECISION-v1.0.5-TODO-205) | [v1.0.5-TODO-205](release_v1_0_5.md) | option 2: write the baseline from the release results, plus v1.0.7-TODO-187 for the 99 cells with type-I error 0.07-0.10 | 2026-12-06 |
| [DECISION-v1.0.5-TODO-204](#DECISION-v1.0.5-TODO-204) | [v1.0.5-TODO-204](release_v1_0_5.md) | option 1: keep skip-after-K = 3 timeouts, counted across the wave, no row for skipped calls | 2026-12-07 |
| [DECISION-v1.0.5-TODO-192](#DECISION-v1.0.5-TODO-192) | [v1.0.5-TODO-192](release_v1_0_5.md) | analysis scripts from `main` (TODO-200); acceptance list from the pinned commit (2026-11-17) | 2026-11-10 |
| [DECISION-v1.0.5-TODO-174](#DECISION-v1.0.5-TODO-174) | [v1.0.5-TODO-174](release_v1_0_5.md) | (c) leave the shared code alone; unapproved jump guard (67347569) reverted in 42361aa5 | 2026-11-23 |
| [DECISION-v1.0.5-TODO-189](#DECISION-v1.0.5-TODO-189) | [v1.0.5-TODO-189](release_v1_0_5.md) | accept the score oversize as a documented finite-sample property; bootstrap score p in v1.1.0-TODO-166 | 2026-11-09 |
| [DECISION-v1.0.5-TODO-185](#DECISION-v1.0.5-TODO-185) | [v1.0.5-TODO-185](release_v1_0_5.md) | leave the ZIP/ZINB partial-collapse ridge case; pseudo-inverse score test deferred to v1.1.0-TODO-3a | 2026-11-06 |
| [DECISION-v1.0.5-TODO-184a](#DECISION-v1.0.5-TODO-184a) | [v1.0.5-TODO-184](release_v1_0_5.md) | coverage graded at the null only (beta_T = 0.5 rows: coverage_truth NA) | 2026-11-11 |
| [DECISION-v1.0.5-TODO-184b](#DECISION-v1.0.5-TODO-184b) | [v1.0.5-TODO-184](release_v1_0_5.md) | verify the prob_T 0.2 cells from the survival G4 regeneration's rows, not a separate run | 2026-11-12 |
| [DECISION-v1.0.5-TODO-184c](#DECISION-v1.0.5-TODO-184c) | [v1.0.5-TODO-184](release_v1_0_5.md) | no randomization bootstrap where the bootstrap is illegal (sequential designs except Bernoulli) | 2026-11-14 |
| [DECISION-v1.0.5-TODO-183](#DECISION-v1.0.5-TODO-183) | [v1.0.5-TODO-183](release_v1_0_5.md) | even-only designs take no prob_T argument until upgraded | 2026-11-03 |
| [DECISION-v1.0.5-TODO-179](#DECISION-v1.0.5-TODO-179) | [v1.0.5-TODO-179](release_v1_0_5.md) | LogBinomial Wald NA at a boundary MLE; frailty cells accepted as documented | 2026-11-09 |
| [DECISION-v1.0.5-TODO-176](#DECISION-v1.0.5-TODO-176) | [v1.0.5-TODO-176](release_v1_0_5.md) | option (ii): treatment-only Stereotype fit at the loading boundary is non-estimable; A + B otherwise | 2026-10-31 |
| [DECISION-v1.0.5-TODO-171](#DECISION-v1.0.5-TODO-171) | [v1.0.5-TODO-171](release_v1_0_5.md) | drop the max(model, Wald) clamp in InferenceCountKKGLMM | 2026-10-28 |
| [DECISION-v1.0.5-TODO-168](#DECISION-v1.0.5-TODO-168) | [v1.0.5-TODO-168](release_v1_0_5.md) | document the ExtendedRobins small-block limitation, no code change | 2026-10-28 |
| [DECISION-v1.0.5-TODO-165](#DECISION-v1.0.5-TODO-165) | [v1.0.5-TODO-165](release_v1_0_5.md) | percentile default for KMDiff and QuantileRegr classes; mid-rank z0 for every class | 2026-10-27 |
| [DECISION-v1.0.5-TODO-163](#DECISION-v1.0.5-TODO-163) | [v1.0.5-TODO-163](release_v1_0_5.md) | keep the independent-arms RMST SE in 1.0.x, documented; design-aware variance in v1.1.0 | 2026-10-27 |
| [DECISION-v1.0.5-TODO-162](#DECISION-v1.0.5-TODO-162) | [v1.0.5-TODO-162](release_v1_0_5.md) | defer to v1.1.0 with fix (b), the SPBR permuted block as the jackknife unit | 2026-10-27 |
| [DECISION-v1.0.5-TODO-161](#DECISION-v1.0.5-TODO-161) | [v1.0.5-TODO-161](release_v1_0_5.md) | accept the RMST BCa NA rows in the audit baseline | 2026-10-27 |
| [DECISION-v1.0.5-TODO-131a](#DECISION-v1.0.5-TODO-131a) | [v1.0.5-TODO-131](release_v1_0_5.md) | re-solve the optimal blocks on each resampled dataset (overrides the reuse default) | 2026-10-23 |
| [DECISION-v1.0.5-TODO-131b](#DECISION-v1.0.5-TODO-131b) | [v1.0.5-TODO-131](release_v1_0_5.md) | keep re-solving for every method incl. ompr, document the cost | 2026-10-23 |
| [DECISION-v1.0.5-TODO-129a](#DECISION-v1.0.5-TODO-129a) | [v1.0.5-TODO-129](release_v1_0_5.md) | accept the seeded KK bootstrap draw change | 2026-10-22 |
| [DECISION-v1.0.5-TODO-129b](#DECISION-v1.0.5-TODO-129b) | [v1.0.5-TODO-129](release_v1_0_5.md) | jitter seeded from the object seed; KKRankRegrIVWC deterministic in 1.0.5 (overrides default) | 2026-10-23 |
| [DECISION-v1.0.5-TODO-128](#DECISION-v1.0.5-TODO-128) | [v1.0.5-TODO-128](release_v1_0_5.md) | apply patch 14 at G1 with a KKT convergence gate | 2026-10-22 |
| [DECISION-v1.0.5-TODO-126a](#DECISION-v1.0.5-TODO-126a) | [v1.0.5-TODO-126](release_v1_0_5.md) | MC coverage truth requests a cheap inference type instead of rand_pval, now | 2026-10-22 |
| [DECISION-v1.0.5-TODO-126b](#DECISION-v1.0.5-TODO-126b) | [v1.0.5-TODO-126](release_v1_0_5.md) | defer the native Clayton maxit / fallback-start fix to v1.1.0-TODO-70 | 2026-10-22 |
| [DECISION-v1.0.5-TODO-124a](#DECISION-v1.0.5-TODO-124a) | [v1.0.5-TODO-124](release_v1_0_5.md) | raise r to >= 19 in a few representative migration goldens | 2026-10-22 |
| [DECISION-v1.0.5-TODO-124b](#DECISION-v1.0.5-TODO-124b) | [v1.0.5-TODO-124](release_v1_0_5.md) | investigate the bootstrap-CI-NA finding in 1.0.5 (TODO-129) | 2026-10-22 |
| [DECISION-v1.0.5-TODO-123](#DECISION-v1.0.5-TODO-123) | [v1.0.5-TODO-123](release_v1_0_5.md) | apply patch 08; the BRT Cox literal maxit 20 stays | 2026-10-22 |
| [DECISION-v1.0.5-TODO-120](#DECISION-v1.0.5-TODO-120) | [v1.0.5-TODO-120](release_v1_0_5.md) | accept the dep-cens bootstrap default B 1000 -> 501 | 2026-10-22 |
| [DECISION-v1.0.5-TODO-119a](#DECISION-v1.0.5-TODO-119a) | [v1.0.5-TODO-119](release_v1_0_5.md) | refuse rand CIs on exact 0/1 proportions under a logit shift | 2026-10-22 |
| [DECISION-v1.0.5-TODO-119b](#DECISION-v1.0.5-TODO-119b) | [v1.0.5-TODO-119](release_v1_0_5.md) | keep refusing scale-mismatched rand CIs; inversion is v1.1.0-TODO-65 | 2026-10-22 |
| [DECISION-v1.0.5-TODO-119c](#DECISION-v1.0.5-TODO-119c) | [v1.0.5-TODO-119](release_v1_0_5.md) | rand-CI Monte Carlo SE docs only; attribute is v1.1.0-TODO-66 | 2026-10-22 |
| [DECISION-v1.0.5-TODO-118](#DECISION-v1.0.5-TODO-118) | [v1.0.5-TODO-118](release_v1_0_5.md) | delete the unused generate_permutations_blocking_cpp kernel (patch 13 withdrawn) | 2026-10-22 |
| [DECISION-v1.0.5-TODO-116a](#DECISION-v1.0.5-TODO-116a) | [v1.0.5-TODO-116](release_v1_0_5.md) | defer NegBin jackknife and NB eps_g tightening to v1.1.0-TODO-67; apply patch 04 (later reversed) | 2026-10-22 |
| [DECISION-v1.0.5-TODO-116b](#DECISION-v1.0.5-TODO-116b) | [v1.0.5-TODO-116](release_v1_0_5.md) | path audit counts ok rows with non-finite results as non-estimable | 2026-10-23 |
| [DECISION-v1.0.5-TODO-116c](#DECISION-v1.0.5-TODO-116c) | [v1.0.5-TODO-116](release_v1_0_5.md) | withdraw patch 04; NegBin C++ eps_g default stays 1e-6 | 2026-11-04 |
| [DECISION-v1.0.5-TODO-115](#DECISION-v1.0.5-TODO-115) | [v1.0.5-TODO-115](release_v1_0_5.md) | keep max(model p, Wald) for Hurdle/CondPoisson/CountKKGLMM, no warning (also TODO-121) | 2026-10-22 |
| [DECISION-v1.0.5-TODO-114](#DECISION-v1.0.5-TODO-114) | [v1.0.5-TODO-114](release_v1_0_5.md) | defer full fast-C++ get_summary() tables to v1.1.0-TODO-56 | 2026-10-22 |
| [DECISION-v1.0.5-TODO-112](#DECISION-v1.0.5-TODO-112) | [v1.0.5-TODO-112](release_v1_0_5.md) | accept the seeded rand p/CI default change | 2026-10-22 |
| [DECISION-v1.0.5-TODO-111](#DECISION-v1.0.5-TODO-111) | [v1.0.5-TODO-111](release_v1_0_5.md) | the representative-subset smoke test closes the coverage item | 2026-10-22 |
| [DECISION-v1.0.5-TODO-109](#DECISION-v1.0.5-TODO-109) | [v1.0.5-TODO-109](release_v1_0_5.md) | accept the all-censored RMST arm = horizon default change | 2026-10-22 |
| [DECISION-v1.0.5-TODO-105](#DECISION-v1.0.5-TODO-105) | [v1.0.5-TODO-105](release_v1_0_5.md) | defer the add_block_fixed_effects opt-in to v1.1.0-TODO-64 | 2026-10-22 |
| [DECISION-v1.0.5-TODO-103](#DECISION-v1.0.5-TODO-103) | [v1.0.5-TODO-103](release_v1_0_5.md) | close with per-class CR2 in v1.1.0-TODO-55; accept the Satterthwaite df default change | 2026-10-22 |
| [DECISION-v1.0.5-TODO-101](#DECISION-v1.0.5-TODO-101) | [v1.0.5-TODO-101](release_v1_0_5.md) | document the BCa small-B guard (no fallback, guard unchanged) | 2026-10-22 |
| [DECISION-v1.0.5-TODO-97a](#DECISION-v1.0.5-TODO-97a) | [v1.0.5-TODO-97](release_v1_0_5.md) | Option A, one neutral ResamplingCore component; NonparametricBootstrap helper bodies win | 2026-10-22 |
| [DECISION-v1.0.5-TODO-97b](#DECISION-v1.0.5-TODO-97b) | [v1.0.5-TODO-97](release_v1_0_5.md) | (b) drop the load_resampling_draw_into_worker() dispatcher | 2026-10-22 |
| [DECISION-v1.0.5-TODO-97c](#DECISION-v1.0.5-TODO-97c) | [v1.0.5-TODO-97](release_v1_0_5.md) | (a) move the create_bootstrap_worker_state() NULL default into ResamplingCore | 2026-10-22 |
| [DECISION-v1.0.5-TODO-97d](#DECISION-v1.0.5-TODO-97d) | [v1.0.5-TODO-97](release_v1_0_5.md) | do the ResamplingCore refactor now, in 1.0.5 | 2026-10-22 |
| [DECISION-v1.0.5-TODO-67a](#DECISION-v1.0.5-TODO-67a) | [v1.0.5-TODO-67](release_v1_0_5.md) | approve the replacement protocol (mASMD primary, ~200 paired cases, matched-fraction guard) | 2026-10-22 |
| [DECISION-v1.0.5-TODO-67b](#DECISION-v1.0.5-TODO-67b) | [v1.0.5-TODO-67](release_v1_0_5.md) | confirm the R6 pass rules as proposed (margin 0.01, fraction guard 0.02) | 2026-10-23 |
| [DECISION-v1.0.5-TODO-62](#DECISION-v1.0.5-TODO-62) | [v1.0.5-TODO-62](release_v1_0_5.md) | (b) <= 0.01 log-bound tolerance; speed target deferred to v1.1.0-TODO-68; regenerate both reports | 2026-10-22 |
| [DECISION-v1.0.5-TODO-61](#DECISION-v1.0.5-TODO-61) | [v1.0.5-TODO-61](release_v1_0_5.md) | confirmed: match_objective = "distance" stays the default | 2026-10-22 |
| [DECISION-v1.0.5-TODO-60](#DECISION-v1.0.5-TODO-60) | [v1.0.5-TODO-60](release_v1_0_5.md) | accept the Pocock-Simon stream change with missing covariates as intended | 2026-11-10 |
| [DECISION-v1.0.5-TODO-59](#DECISION-v1.0.5-TODO-59) | [v1.0.5-TODO-59](release_v1_0_5.md) | G2 quiet-host cutoff: 1-min load average < 1.0, nothing else running | 2026-10-22 |
| [DECISION-v1.0.5-TODO-58a](#DECISION-v1.0.5-TODO-58a) | [v1.0.5-TODO-58](release_v1_0_5.md) | (a) restate the >= 1x target as workload-specific; speed acceptance to v1.1.0-TODO-68 | 2026-10-22 |
| [DECISION-v1.0.5-TODO-58b](#DECISION-v1.0.5-TODO-58b) | [v1.0.5-TODO-58](release_v1_0_5.md) | accept the Cox parity drift under the D2 rule; G3 met | 2026-11-10 |
| [DECISION-v1.0.5-TODO-57](#DECISION-v1.0.5-TODO-57) | [v1.0.5-TODO-57](release_v1_0_5.md) | (b) ship the R slices; native and fork/mirai work to v1.1.0-TODO-63 | 2026-10-22 |
| [DECISION-v1.0.5-TODO-56](#DECISION-v1.0.5-TODO-56) | [v1.0.5-TODO-56](release_v1_0_5.md) | confirm the 16 target IDs and argv as listed | 2026-10-22 |
| [DECISION-v1.0.5-TODO-55](#DECISION-v1.0.5-TODO-55) | [v1.0.5-TODO-55](release_v1_0_5.md) | noisy marginal coverage truth | 2026-10-21 |
| [DECISION-v1.0.5-TODO-53](#DECISION-v1.0.5-TODO-53) | [v1.0.5-TODO-53](release_v1_0_5.md) | accept the approximate condition_on_ws_for_rand_tests = TRUE default | 2026-10-20 |
| [DECISION-v1.0.5-TODO-52](#DECISION-v1.0.5-TODO-52) | [v1.0.5-TODO-52](release_v1_0_5.md) | (a) close the investigation; the G4 audit decides | 2026-10-22 |
| [DECISION-v1.0.5-TODO-33](#DECISION-v1.0.5-TODO-33) | [v1.0.5-TODO-33](release_v1_0_5.md) | (a) accept the synthetic trigger/replay evidence and close | 2026-10-22 |
| [DECISION-v1.0.5-TODO-31a](#DECISION-v1.0.5-TODO-31a) | [v1.0.5-TODO-31](release_v1_0_5.md) | 20-node acceptance = agreement with the 320-node optimum (0.75 SE / 0.10); revisit after TODO-153 | 2026-10-21 |
| [DECISION-v1.0.5-TODO-31b](#DECISION-v1.0.5-TODO-31b) | [v1.0.5-TODO-31](release_v1_0_5.md) | (i) accept the diagnosis, (ii)(a) runtime-probed link mapping, (iii)(a) R-only convergence fix | 2026-10-22 |
| [DECISION-v1.0.5-TODO-23a](#DECISION-v1.0.5-TODO-23a) | [v1.0.5-TODO-23](release_v1_0_5.md) | all-attempts coverage, <= 5% invalid per family, >= 457 attempts | 2026-10-21 |
| [DECISION-v1.0.5-TODO-23b](#DECISION-v1.0.5-TODO-23b) | [v1.0.5-TODO-23](release_v1_0_5.md) | calibrate after G1; all 18 CI operations; waive the targeted-compile criterion | 2026-10-22 |
| [DECISION-v1.0.5-TODO-18a](#DECISION-v1.0.5-TODO-18a) | [v1.0.5-TODO-18](release_v1_0_5.md) | (a) calibrate only the 9 named cells; drop plan TODO-3 | 2026-10-22 |
| [DECISION-v1.0.5-TODO-18b](#DECISION-v1.0.5-TODO-18b) | [v1.0.5-TODO-18](release_v1_0_5.md) | (b) re-solve DesignFixedOptimalBlocks on each resample; keep re-solving for ompr too | 2026-10-23 |
| [DECISION-v1.0.5-TODO-18c](#DECISION-v1.0.5-TODO-18c) | [v1.0.5-TODO-18](release_v1_0_5.md) | TODO-18 acceptance is simultaneous, Holm across 18 tests | 2026-10-28 |
| [DECISION-v1.0.5-TODO-18d](#DECISION-v1.0.5-TODO-18d) | [v1.0.5-TODO-18](release_v1_0_5.md) | option A, accept C2 and N5 as a documented limitation; fix to v1.0.7-TODO-15 | 2026-11-12 |
| [DECISION-v1.0.5-TODO-17](#DECISION-v1.0.5-TODO-17) | [v1.0.5-TODO-17](release_v1_0_5.md) | defer the Wilcoxon-specific remedy (to v1.5.0-TODO-1) | 2026-10-21 |
| [DECISION-v1.0.5-TODO-16](#DECISION-v1.0.5-TODO-16) | [v1.0.5-TODO-16](release_v1_0_5.md) | Clopper-Pearson 95% per method and stratum, 500 outer datasets, finite-p denominator | 2026-10-22 |
| [DECISION-v1.0.5-TODO-14](#DECISION-v1.0.5-TODO-14) | [v1.0.5-TODO-14](release_v1_0_5.md) | (a) predeclared expected skip for FixedBinaryMatch ~1 x pte_example; run authorized | 2026-10-22 |
| [DECISION-v1.0.5-TODO-12](#DECISION-v1.0.5-TODO-12) | [v1.0.5-TODO-12](release_v1_0_5.md) | approve the 720-evaluation bit-for-bit sweep after G1 | 2026-10-22 |
| [DECISION-v1.0.5-TODO-10a](#DECISION-v1.0.5-TODO-10a) | [v1.0.5-TODO-10](release_v1_0_5.md) | cap matched-Cox covariates; Firth to v1.1.0-TODO-69; document ionosphere limitation | 2026-10-22 |
| [DECISION-v1.0.5-TODO-10b](#DECISION-v1.0.5-TODO-10b) | [v1.0.5-TODO-10](release_v1_0_5.md) | keep the first-K = 6 cap rule; accept the R7 convergence thresholds | 2026-10-23 |
| [DECISION-v1.0.5-TODO-8](#DECISION-v1.0.5-TODO-8) | [v1.0.5-TODO-8](release_v1_0_5.md) | (a) fresh provenance-pinned 400-seed null rerun on the G1 build | 2026-10-22 |
| [DECISION-v1.0.5-TODO-6](#DECISION-v1.0.5-TODO-6) | [v1.0.5-TODO-6](release_v1_0_5.md) | (a) close on the existing evidence | 2026-10-22 |
| [DECISION-v1.0.5-TODO-5](#DECISION-v1.0.5-TODO-5) | [v1.0.5-TODO-5](release_v1_0_5.md) | option 1, refuse the Cox-family randomization CI | 2026-09-06 |
| [DECISION-v1.0.5-TODO-4a](#DECISION-v1.0.5-TODO-4a) | [v1.0.5-TODO-4](release_v1_0_5.md) | apply patch 07 only with B07/B07b after the guard-test review | 2026-10-22 |
| [DECISION-v1.0.5-TODO-4b](#DECISION-v1.0.5-TODO-4b) | [v1.0.5-TODO-4](release_v1_0_5.md) | close the before/after sub-item on existing captures plus G1 guard tests | 2026-10-23 |
| [DECISION-v1.0.5-TODO-3a](#DECISION-v1.0.5-TODO-3a) | [v1.0.5-TODO-3](release_v1_0_5.md) | (a) delete the unused exports (shim kept) | 2026-10-22 |
| [DECISION-v1.0.5-TODO-3b](#DECISION-v1.0.5-TODO-3b) | [v1.0.5-TODO-3](release_v1_0_5.md) | defer the Lin kernel to v1.1.0-TODO-57 | 2026-10-22 |
| [DECISION-v1.0.5-TODO-3c](#DECISION-v1.0.5-TODO-3c) | [v1.0.5-TODO-3](release_v1_0_5.md) | delete the bisection_ci_parallel_cpp shim too | 2026-10-28 |
| [DECISION-v1.0.5-TODO-2a](#DECISION-v1.0.5-TODO-2a) | [v1.0.5-TODO-2](release_v1_0_5.md) | (a) accept and restate the speedups as workload-specific | 2026-10-22 |
| [DECISION-v1.0.5-TODO-2b](#DECISION-v1.0.5-TODO-2b) | [v1.0.5-TODO-2](release_v1_0_5.md) | (b) defer direct order-statistic inversion to v1.1.0-TODO-62 | 2026-10-22 |
| [DECISION-v1.0.5-TODO-1a](#DECISION-v1.0.5-TODO-1a) | [v1.0.5-TODO-1](release_v1_0_5.md) | (a) optimize the retry chain | 2026-10-22 |
| [DECISION-v1.0.5-TODO-1b](#DECISION-v1.0.5-TODO-1b) | [v1.0.5-TODO-1](release_v1_0_5.md) | remove the ZOIB jackknife tuning exclusion now | 2026-10-22 |
| [DECISION-v1.0.5-TODO-1c](#DECISION-v1.0.5-TODO-1c) | [v1.0.5-TODO-1](release_v1_0_5.md) | waive reusable_bootstrap.md TODO-2/TODO-3 for v1.0.5 | 2026-11-10 |
| [DECISION-v1.0.5-TODO-1d](#DECISION-v1.0.5-TODO-1d) | [v1.0.5-TODO-1](release_v1_0_5.md) | "completed, default kept" meets plan TODO-6; TODO-1 closed | 2026-11-10 |

## v4.0.0

<a id="DECISION-v4.0.0-TODO-3"></a>
### DECISION-v4.0.0-TODO-3: Go or no-go on parametric joint multivariate models?

- **TODO:** [v4.0.0-TODO-3](release_v4_0_0.md): **Parametric joint multivariate models**
  (`multivariate_response_modeling.md → TODO-5`).
- **Question:** schedule Level 3 of the multivariate plan (fully parametric joint models: SUR / MANOVA, copulas for
  mixed response types, multivariate GLMM with shared latent effects, joint longitudinal-survival models, on new C++
  likelihood cores), or drop it and stop at Levels 1-2 (marginal models + joint sandwich covariance, and joint
  randomization inference, both v2.0.0)?
- **Ruling:** go: schedule `multivariate_response_modeling.md → TODO-5` for v4.0.0. 2026-11-26, owner. The plan's
  ordering still holds: it starts after Levels 1-2 (TODO-2..4, v2.0.0) and the one-`Design` named-response
  architecture have shipped, and should sit on the shared C++ backend (v4.0.0-TODO-1) if that lands first.
- **Why:** No reason recorded.
- **Rejected:** no-go (multivariate support stops at marginal models plus sandwich / randomization joint inference);
  deferring the decision to the start of v4.0.0 planning (the agent's suggestion).
- **Revisit if:** Levels 1-2 show the parametric models add little (e.g. SUR's gain is only efficiency with unequal
  regressors), or the shared C++ backend is dropped.
- **Raised:** in the release file's original scoping (no date recorded); ruled 2026-11-26.

## v3.0.0

<a id="DECISION-v3.0.0-TODO-16"></a>
### DECISION-v3.0.0-TODO-16: Continuous treatments: pursue at all, and with which first-landing scope?

- **TODO:** [v3.0.0-TODO-16](release_v3_0_0.md): `continuous_treatments.md → TODO-1`.
- **Question:** (1) support a real-valued treatment `w` (dose-response) at all; (2) first landing parametric-only,
  or parametric plus generalized propensity score (GPS) adjustment together?
- **Ruling:** (1) yes; (2) parametric-only first. The plan's second wave changes from an estimated GPS (Hirano &
  Imbens 2004) to weighting by the design's own known dose density, for covariate-adaptive continuous designs; an
  estimated GPS is kept only for observational designs. Prove the parametric estimand on 2-3 families (OLS,
  Poisson, incidence GLM) and gate the extension to the other regression classes on the known-ADRF coverage
  simulation (plan TODO-7). 2026-11-26, owner (option (a) of the agent's suggestion).
- **Why:** No reason recorded beyond the suggestion the owner accepted: the gap is real (two literature audits hit
  it with no home for it), randomized doses with randomization inference that redraws from the design are exact
  and build on EDI's strengths, and in a randomized design the dose distribution is known (in the MVP design it
  does not depend on X), so an estimated GPS adds variance and a second model without improving validity.
- **Rejected:** parametric + GPS together; not pursuing it; deferring the decision.
- **Revisit if:** observational continuous-dose designs become a priority (then the estimated GPS / doubly robust
  waves come back), or the parametric first landing fails its coverage simulation.
- **Raised:** 2026-09-11 (release file); ruled 2026-11-26.

<a id="DECISION-v3.0.0-TODO-11"></a>
### DECISION-v3.0.0-TODO-11: Inference plots: all 19 families / 102 classes, or a prioritized subset first?

- **TODO:** [v3.0.0-TODO-11](release_v3_0_0.md): `inference_plots.md → TODO-1`.
- **Question:** build the per-family result plots (what a paper would show for each model) for all 19 families at
  once, or a prioritized subset first?
- **Ruling:** (b) a prioritized subset first, in this order: (1) the proving batch of the plan's TODO-2: OLS / robust
  regression, the incidence GLMs, and one exact / closed-form family; (2) the most-used families: count GLMs
  (Poisson, NegBin, zero-inflated and hurdle, with the component breakdown), the ordinal cumulative-link models and
  proportion beta regression; (3) survival, only after `survival_curve_visualization.md` lands (plan TODO-3);
  (4) quantile regression, GEE, GLMM and the rank / distribution-free families last. Two trims: no result plots for
  the legacy IVWC classes (superseded by OneLik and kept out of public examples), and refresh the class roster
  against the registry before building (the plan's "102 concrete classes" is from 2026-09; 88 public inference
  classes is the current count). 2026-11-26, owner (the agent's suggestion).
- **Why:** No reason recorded beyond the suggestion the owner accepted: the plan itself says to prove the pattern
  on a few families before scaling, most classes share a family template, and the survival plots are gated anyway.
- **Rejected:** all 19 families at once; deferring the decision.
- **Revisit if:** the proving batch shows a family template does not carry over, or users ask for a later family
  sooner.
- **Raised:** 2026-09-11 (release file); ruled 2026-11-26.

<a id="DECISION-v3.0.0-TODO-7"></a>
### DECISION-v3.0.0-TODO-7: When does the shared visualization theme ship: v3.0.0, or before the v2.0.0 diagnostics plots?

- **TODO:** [v3.0.0-TODO-7](release_v3_0_0.md): **Decide `edi_visualization_theme.md`'s scheduling**.
- **Question:** ship `theme_edi()` / `edi_palette()` as an ordinary v3.0.0 item, or pull it forward so the plotting
  systems are built on it instead of retrofitted later?
- **Ruling:** (b), pulled forward to **v1.3.0** ([v1.3.0-TODO-8](release_v1_3_0.md)), before or with the
  `ModelDiagnostics` pilot, together with: the retrofit of the existing `InferenceSuite` plots (the CI forest plot and
  box plot in `inference_suite.R`, which hard-code `scale_color_manual()` and `theme_minimal()`); the plan's TODO-1
  details settled as `theme_minimal()` as the base (what `InferenceSuite` already uses, so nothing changes
  visually) and a colorblind-safe arm / flag palette (Okabe-Ito); and a test or lint that fails when a plotting
  function hard-codes colors instead of using `edi_palette()`. The plan moved to `new_feature_plans/v1_3_0/`.
  2026-11-26, owner (the agent's suggestion).
- **Why:** No reason recorded beyond the suggestion the owner accepted: the theme is a foundation the plotting
  systems should be built on; plotting already exists (`InferenceSuite`) and the `ModelDiagnostics` pilot moved up
  to v1.3.0 (DECISION-v2.0.0-TODO-6i), so a v3.0.0 theme would mean a growing retrofit; the item itself is small.
- **Rejected:** (a) ship it in v3.0.0; pulling it forward only to just before the v2.0.0 plots; deferring.
- **Revisit if:** v1.3.0's scope has to shrink (the theme can then ship in the first release that adds a plot).
- **Raised:** 2026-09-10 (release file: "Not decided here"); ruled 2026-11-26.

<a id="DECISION-v3.0.0-TODO-1"></a>
### DECISION-v3.0.0-TODO-1: Post-2.0.0 decision batch: pursue Bayesian-Stan, and on which backend and approach?

- **TODO:** [v3.0.0-TODO-1](release_v3_0_0.md): **Decision batch** (`bayesian_stan_primary_analysis_report.md →
  TODO-1`; finite mixture regression's gate was already decided by design on 2026-09-10).
- **Question:** add a parametric Bayesian primary analysis (priors, model-based posterior probabilities, Bayes
  factors, hierarchical borrowing) at all; and if so on which Stan backend, with which model-authoring approach and
  response-type order?
- **Ruling:** yes, as an optional, clearly secondary family, in two steps. 2026-11-27, owner.
  1. **Phase 0, inside EDI, no Stan:** priors on EDI's existing likelihoods (it already has C++ log-likelihoods,
     gradients and Hessians for every likelihood class): posterior mode (penalized fit) plus a Laplace
     approximation, or importance sampling from it, giving credible intervals and P(effect > 0) / P(effect > MCID)
     with no new dependency and no CRAN risk. Prove it on one or two families (continuous, incidence) first.
  2. **Stan phases (the plan's Phases 1-5) in a separate companion package** (working name `EDIbayes`) that
     hard-depends on `rstan` / `StanHeaders` through the `rstantools` skeleton, so its `.stan` models are compiled
     when the package is built and CRAN's Windows / macOS binaries ship them precompiled (users need no toolchain or
     CmdStan). Every dependency stays on CRAN, and EDI's own build, check time and CRAN status are untouched.
     Fallback, only if a second package is unwanted: `cmdstanr` in EDI's `Suggests` with `Additional_repositories:
     https://stan-dev.r-universe.dev` and conditional use (CRAN allows non-CRAN packages only in Suggests /
     Enhances, and never tests those paths).
  - Model authoring: the plan's hand-written `.stan` library, one file per response type and canonical likelihood
    (no brms-style code generation, no brms adapter). Entry order: continuous and incidence first, then count,
    proportion, ordinal and survival. Hierarchical borrowing (Phase 4) keeps its own decision gate.
- **Why:** owner's questions in the discussion: "isn't it safer to use rstan?" and "cran expects us to use cran
  packages, no?" CRAN requires strong dependencies (Depends / Imports / LinkingTo) to come from CRAN or Bioconductor,
  and `cmdstanr` is distributed from r-universe; `rstan` with `rstantools` is CRAN-native and ships precompiled
  models, but its heavy Stan compiles belong outside EDI's own build. The Stan-free phase 0 covers most of the
  regulatory use (a declared model, a prior, a posterior probability) at no dependency cost.
- **Rejected:** Stan via `cmdstanr` in EDI's `Suggests` as the primary route (second-class on CRAN, users must
  install a toolchain and CmdStan); `rstan` inside EDI (heavy compiles in EDI's build and check); programmatic
  `.stan` generation or a `brms` adapter (plan §3); not pursuing it; deferring the batch.
- **Revisit if:** `cmdstanr` reaches CRAN with precompiled-model support (re-check at implementation time), or the
  Laplace phase 0 proves inaccurate for the posteriors that matter (strongly non-normal, small n).
- **Raised:** release file scoping, 2026-09-10; ruled 2026-11-27.

## v2.0.0

<a id="DECISION-v2.0.0-TODO-6h"></a>
### DECISION-v2.0.0-TODO-6h: `ModelSelection` remaining response types: keep a 2.0.0 slot, or move to v1.4.0?

- **TODO:** [v2.0.0-TODO-6h](release_v2_0_0.md): **`ModelSelection` Phase B — response-type coverage only**
  (`model_selection_framework.md → TODO-9`), now [v1.4.0-TODO-21](release_v1_4_0.md).
- **Question:** the only work left in Phase B is wiring `ModelSelection` and the selection-inclusive randomization
  test to count, proportion, survival and ordinal outcomes (Phase A and every design family are v1.1.0-TODO-17y).
  Keep it as a v2.0.0 item, or move it to v1.4.0's response-and-data-extensions release?
- **Ruling:** (b) move it to v1.4.0 (`release_v1_4_0.md → TODO-21`). 2026-11-27, owner. Gated on Phase A
  (v1.1.0-TODO-17y) shipping first.
- **Why:** No reason recorded. (Agent's reasoning offered: the 2.0.0 slot came only from a supposed dependency on
  sample splitting's fold substrate that the plan's 2026-09-06 correction showed it never had; what is left is
  mechanical wiring to existing criteria and scoring rules, which fits v1.4.0's theme.)
- **Rejected:** (a) keep it in v2.0.0. The agent's extra ordering note (build the survival part with or after
  v1.4.0's `dead` -> `uncensored` / `event_type` survival changes) was not adopted as part of the ruling; the TODO
  records it as a suggestion.
- **Revisit if:** Phase A slips past v1.4.0.
- **Raised:** 2026-09-06 (open question in both release files); ruled 2026-11-27.

<a id="DECISION-v2.0.0-TODO-6f"></a>
### DECISION-v2.0.0-TODO-6f: Pursue the e-value / safe-testing plan (`e_value_safe_testing.md`)?

- **TODO:** [v2.0.0-TODO-6f](release_v2_0_0.md): **SHELVED**
- **Question:** The plan's TODO-1: pursue e-value safe testing at all?
- **Options on the table:** (a) pursue it; (b) no (shelve, keep the plan doc as a record).
- **Ruling:** (b) "no": shelved; nothing remains here, the plan doc is kept as a record, not an active item, 2026-09-09, owner (user decision)
- **Why:** Its sole justification was surviving adaptive mid-stream inclusion of more candidate models, but `applicable_design_classes` is discovered structurally and fit once; EDI's workflow never adds candidates mid-stream and none is planned. Without that use case the plan's own Stage 1 is conceded to be a valid but strictly less powerful alternative to CCT, for no benefit.
- **Rejected:** (a) pursuing it.

<a id="DECISION-v2.0.0-TODO-6g"></a>
### DECISION-v2.0.0-TODO-6g: Do `ModelDiagnostics`' checks need the v2.0.0 fold / split substrate, or can they ship in 1.x?

- **TODO:** [v2.0.0-TODO-6g](release_v2_0_0.md): **MOVED to v1.1.0 → `TODO-17z`**
- **Question:** The model-selection plan's TODO-1(e): `ModelDiagnostics` was scheduled with the v2.0.0 fold / split substrate.
- **Options on the table:** (a) keep it in v2.0.0 with the substrate; (b) move the declaration contract and pilot batteries to 1.x.
- **Ruling:** (b) moved to v1.1.0 `TODO-17z` (later v1.3.0-TODO-5); amended 2026-09-10 (user decision): no longer "nothing remains here", since v2.0.0-TODO-6i promotes the per-class rollout ledger to scoped v2.0.0 work, 2026-09-05, owner (user decision)
- **Why:** `ModelDiagnostics`' checks are in-sample and need no fold/split substrate, so the declaration contract and pilot batteries ship in 1.x.
- **Rejected:** (a) waiting for the v2.0.0 substrate.

<a id="DECISION-v2.0.0-TODO-6i"></a>
### DECISION-v2.0.0-TODO-6i: `ModelDiagnostics` pilot: nine families in v1.3.0, or Incidence GLM only?

- **TODO:** [v2.0.0-TODO-6i](release_v2_0_0.md): **`ModelDiagnostics` full-roster rollout + visualization**
- **Question:** The v1.3.0 contract item was to ship nine pilot battery families; cutting the pilot moves the other eight families (Cox, Poisson / quasi / robust, NB / ZINB / hurdle, ordinal, OLS / robust, Beta / ZOIB / fractional logit, GEE, GLMM) here.
- **Options on the table:** (a) the nine-family pilot in v1.3.0; (b) cut the pilot to the Incidence GLM family (logit / probit / log / identity / modified-Poisson links), moving the rest to v2.0.0.
- **Ruling:** (b) the pilot was cut to the Incidence GLM family (v1.3.0); this v2.0.0 item owns the other eight pilot families, each with its own known-violation recovery test, 2026-10-22, owner (user decision)
- **Why:** No reason recorded.
- **Rejected:** (a) the nine-family pilot.

<a id="DECISION-v2.0.0-TODO-1h"></a>
### DECISION-v2.0.0-TODO-1h: Nominal responses: implement at all?

- **TODO:** [v2.0.0-TODO-1](release_v2_0_0.md) (the 2.0.0 decision batch, split 2026-11-27); plan gate `nominal_response_type_report.md → TODO-1` ([plan](../new_feature_plans/v1_4_0/nominal_response_type_report.md)).
- **Context:** The report's recorded recommendation is "no": the evidence that nominal outcomes are common in randomized experiments was much weaker than first asserted (feasibility moderate-to-hard). v2.0.0-TODO-4: nominal goes ahead only if this overturns that. If "no", its TODO-1b writes a one-vs-rest recode vignette section instead.
- **Ruling:** no: nominal is not implemented as a response type; do its TODO-1b instead (a one-vs-rest recode vignette section). 2026-11-27, owner (the agent's recommendation, accepted for all eight v2.0.0 gates at once).
- **Why:** No reason recorded beyond the recommendation the owner accepted.
- **Options that were on the table:** (a) no, and do TODO-1b (one-vs-rest recode vignette); (b) go.
- **Amended:** Amended 2026-11-27 (owner): "Add true multinomial response to v4.0.0." A real `nominal` response type (unordered, K >= 3 categories) with a multinomial model is scheduled for v4.0.0 (`release_v4_0_0.md → TODO-6`); the "no" above stands for v2.0.0, and the one-vs-rest recode vignette (TODO-1b) stays as the interim guidance.
- **Raised:** release file scoping, 2026-08-27 (as part of DECISION-v2.0.0-TODO-1); split out and ruled 2026-11-27.

<a id="DECISION-v2.0.0-TODO-1g"></a>
### DECISION-v2.0.0-TODO-1g: Rank / choice responses: implement at all?

- **TODO:** [v2.0.0-TODO-1](release_v2_0_0.md) (the 2.0.0 decision batch, split 2026-11-27); plan gate `rank_choice_response_type_report.md → TODO-1` ([plan](../new_feature_plans/v2_0_0/rank_choice_response_type_report.md)).
- **Context:** A niche response shape; the plan lists a recommended first-wave set if pursued.
- **Ruling:** defer until the multivariate, longitudinal and censored-ordinal response types ship. 2026-11-27, owner (the agent's recommendation, accepted for all eight v2.0.0 gates at once).
- **Why:** No reason recorded beyond the recommendation the owner accepted.
- **Options that were on the table:** (a) go now; (b) defer until the multivariate, longitudinal and censored-ordinal types ship; (c) no-go.
- **Raised:** release file scoping, 2026-08-27 (as part of DECISION-v2.0.0-TODO-1); split out and ruled 2026-11-27.

<a id="DECISION-v2.0.0-TODO-1f"></a>
### DECISION-v2.0.0-TODO-1f: Compositional responses: implement at all?

- **TODO:** [v2.0.0-TODO-1](release_v2_0_0.md) (the 2.0.0 decision batch, split 2026-11-27); plan gate `compositional_response_type_report.md → TODO-1` ([plan](../new_feature_plans/v2_0_0/compositional_response_type_report.md)).
- **Context:** A niche response shape; the plan recommends the log-ratio-transform route first if pursued.
- **Ruling:** defer until the multivariate, longitudinal and censored-ordinal response types ship; the log-ratio-transform route is the starting point if pursued. 2026-11-27, owner (the agent's recommendation, accepted for all eight v2.0.0 gates at once).
- **Why:** No reason recorded beyond the recommendation the owner accepted.
- **Options that were on the table:** (a) go now; (b) defer until the multivariate, longitudinal and censored-ordinal types ship; (c) no-go.
- **Raised:** release file scoping, 2026-08-27 (as part of DECISION-v2.0.0-TODO-1); split out and ruled 2026-11-27.

<a id="DECISION-v2.0.0-TODO-1e"></a>
### DECISION-v2.0.0-TODO-1e: Response-adaptive randomization: which rules in the first wave, and may replay see responses?

- **TODO:** [v2.0.0-TODO-1](release_v2_0_0.md) (the 2.0.0 decision batch, split 2026-11-27); plan gate `response_adaptive_randomization.md → TODO-1` ([plan](../new_feature_plans/v2_0_0/response_adaptive_randomization.md)).
- **Context:** Already decided 2026-09-16 (user): pursue, including the K-arm generalization (TODO-7..10). Still open from its TODO-1: the first-wave rules and the replay contract change (replay seeing responses, needed for any response-adaptive rule). Runs after sequential inference (v2.0.0-TODO-5).
- **Ruling:** first wave = DBCD / ERADE (plan TODO-2) and Thompson / exploration sampling with burn-in and caps (TODO-3); replay may see responses (the contract change); after sequential inference. 2026-11-27, owner (the agent's recommendation, accepted for all eight v2.0.0 gates at once).
- **Why:** No reason recorded beyond the recommendation the owner accepted.
- **Options that were on the table:** (a) first wave = the plan's TODO-2 (DBCD / ERADE) and TODO-3 (Thompson / exploration sampling with burn-in and caps), and allow replay to see responses; (b) a different first wave; (c) defer.
- **Raised:** release file scoping, 2026-08-27 (as part of DECISION-v2.0.0-TODO-1); split out and ruled 2026-11-27.

<a id="DECISION-v2.0.0-TODO-1d"></a>
### DECISION-v2.0.0-TODO-1d: Censored ordinal responses: go/no-go, bounds convention, native kernels vs delegation, first wave?

- **TODO:** [v2.0.0-TODO-1](release_v2_0_0.md) (the 2.0.0 decision batch, split 2026-11-27); plan gate `censored_ordinal_response_models.md → TODO-1 (a)-(f)` ([plan](../new_feature_plans/v2_0_0/censored_ordinal_response_models.md)).
- **Context:** v2.0.0-TODO-6m. The plan recommends: closed-interval bounds on level codes (matching `rms::Ocens`); canonical-form rules as in its "Proposed Semantics"; native kernels with `rms::orm` / `tram::Polr` as test oracles only; first wave Tier 1 plus TODO-12 and TODO-17; refuse the parametric bootstrap under censoring. Depends on v1.4.0's censoring track and the multivariate Stage 0 storage refactor.
- **Ruling:** go, with the plan's recommended answers: closed-interval bounds on level codes (as `rms::Ocens`); its canonical-form rules; native kernels with `rms::orm` / `tram::Polr` as test oracles only; first wave Tier 1 plus TODO-12 and TODO-17; refuse the parametric bootstrap under censoring. 2026-11-27, owner (the agent's recommendation, accepted for all eight v2.0.0 gates at once).
- **Why:** No reason recorded beyond the recommendation the owner accepted.
- **Options that were on the table:** (a) go with the plan's recommended answers; (b) go with different answers to (b)-(f); (c) no-go; (d) defer.
- **Raised:** release file scoping, 2026-08-27 (as part of DECISION-v2.0.0-TODO-1); split out and ruled 2026-11-27.

<a id="DECISION-v2.0.0-TODO-1c"></a>
### DECISION-v2.0.0-TODO-1c: Multi-arm (K-arm) designs: go on the track, and how to treat the K-arm KK matching research question?

- **TODO:** [v2.0.0-TODO-1](release_v2_0_0.md) (the 2.0.0 decision batch, split 2026-11-27); plan gate `multi_arm_designs.md → TODO-1b / TODO-1c (and its "primary open research question")` ([plan](../new_feature_plans/v1_1_0/multi_arm_designs.md)).
- **Context:** v2.0.0-TODO-3 runs `multi_arm_designs.md → TODO-1b, 1c, 2, 3, 4, 5`. The plan names one primary open research question: how KK matching generalizes to K arms (K-way non-bipartite matching vs recursive pairwise matching, which only balances the two arms a pair is split across); it says to prototype both by simulation first. RAR's K-arm part (v2.0.0-TODO-2c) also depends on this track.
- **Ruling:** go on the multi-arm track (`multi_arm_designs.md → TODO-1b, 1c, 2..5`); the K-arm KK matching question stays a research item, settled by simulating both K-way non-bipartite and recursive pairwise matching before its implementation. 2026-11-27, owner (the agent's recommendation, accepted for all eight v2.0.0 gates at once).
- **Why:** No reason recorded beyond the recommendation the owner accepted.
- **Options that were on the table:** (a) go on the track and keep the K-arm KK question as a research item resolved by simulation before its implementation; (b) go but drop K-arm KK; (c) no-go; (d) defer.
- **Raised:** release file scoping, 2026-08-27 (as part of DECISION-v2.0.0-TODO-1); split out and ruled 2026-11-27.

<a id="DECISION-v2.0.0-TODO-1b"></a>
### DECISION-v2.0.0-TODO-1b: Longitudinal / repeated-measures response type: implement at all?

- **TODO:** [v2.0.0-TODO-1](release_v2_0_0.md) (the 2.0.0 decision batch, split 2026-11-27); plan gate `longitudinal_repeated_measures_response_type_report.md → TODO-1` ([plan](../new_feature_plans/v2_0_0/longitudinal_repeated_measures_response_type_report.md)).
- **Context:** v2.0.0-TODO-4 orders it first because it is the substrate for cluster-robust GLMM / GEE (v2.0.0-TODO-2a) and the multi-period design tier.
- **Ruling:** go: implement the longitudinal / repeated-measures response type (substrate for cluster-robust GLMM / GEE and the multi-period designs). 2026-11-27, owner (the agent's recommendation, accepted for all eight v2.0.0 gates at once).
- **Why:** No reason recorded beyond the recommendation the owner accepted.
- **Options that were on the table:** (a) go; (b) no-go; (c) defer.
- **Raised:** release file scoping, 2026-08-27 (as part of DECISION-v2.0.0-TODO-1); split out and ruled 2026-11-27.

<a id="DECISION-v2.0.0-TODO-1a"></a>
### DECISION-v2.0.0-TODO-1a: Multivariate response type (one `Design`, several named responses): confirm the go-ahead?

- **TODO:** [v2.0.0-TODO-1](release_v2_0_0.md) (the 2.0.0 decision batch, split 2026-11-27); plan gate `multivariate_response_type_report.md → TODO-1` ([plan](../new_feature_plans/v2_0_0/multivariate_response_type_report.md)).
- **Context:** The owner flagged it important (2026-09-20) and chose the one-`Design` architecture, but never explicitly authorized implementation. Stages 0-3 here, then `multivariate_response_modeling.md` Levels 1-2 (v2.0.0-TODO-4).
- **Ruling:** go: implement the multivariate response type (one `Design`, several named responses), Stages 0-3, then multivariate Levels 1-2. 2026-11-27, owner (the agent's recommendation, accepted for all eight v2.0.0 gates at once).
- **Why:** No reason recorded beyond the recommendation the owner accepted.
- **Options that were on the table:** (a) go; (b) no-go; (c) defer.
- **Raised:** release file scoping, 2026-08-27 (as part of DECISION-v2.0.0-TODO-1); split out and ruled 2026-11-27.

## v1.4.0

<a id="DECISION-v1.4.0-TODO-1"></a>
### DECISION-v1.4.0-TODO-1: The v1.4.0 Phase 0 decisions for the gated survival / censoring items

- **TODO:** [v1.4.0-TODO-1](release_v1_4_0.md): **Phase 0 decisions** for this release's gated items.
- **Questions:** `competing_risks_response.md → TODO-1`, `cure_fraction_survival_inference.md → TODO-1`, the
  interval-censored second wave (`interval_censored_survival_response_type_report.md → TODO-1`; gates
  v1.4.0-TODO-6), `semi_continuous_response_type_report.md → TODO-1` (gates the semi-continuous half of
  v1.4.0-TODO-8), and `full_glmm_for_weibull_frailty.md`'s TODO-0 Design question.
- **Ruling:** go on all five. 2026-11-27, owner ("rule all 5 as go").
  1. **Competing risks:** pursue Waves 0-2, Wave 3 via `cmprsk` delegation (`cmprsk` in `Suggests`; it is on CRAN),
     Wave 4 optional; v1 scope exact / right-censored only; the plan's `event_type` storage shape and `cause =` as
     an inference-class argument; Wave 0 spliced with the `dead` -> `uncensored` rename (v1.4.0-TODO-2).
  2. **Cure fraction:** pursue, after competing risks; default estimand `"latency"`; wave 1 by `flexsurvcure`
     delegation (`Suggests`), the native kernel later; the promotion-time variant deferred to a later wave.
  3. **Interval-censored second wave:** pursue (v1.4.0-TODO-6): the semiparametric NPMLE / Turnbull path,
     `InferenceSurvivalStratCoxPHRegr`'s icenReg strata delegation, and the engines listed as blocked in
     `interval_censored_survival_response.md`'s Tier 2 / 3 sections. (The agent had suggested deferring this one;
     the owner chose go.) Coordinate with the 2026-11-19 research-triage suggestion to compute Turnbull statistics
     with icenReg's EMICM instead of `interval::icfit()`.
  4. **Semi-continuous outcomes:** implement the first wave, `InferenceContinHurdleLogNormal` and
     `InferenceContinHurdleGamma` on the zero-augmented hurdle base, after the censoring track (v1.4.0-TODO-8);
     `InferenceContinTobit` stays a second-wave project sharing the censoring plumbing.
  5. **Weibull frailty beyond pairs:** the plan's recommended route: generalize both frailty families to arbitrary
     strata size and make them reachable through an opt-in on `DesignFixedBinaryMatch` that relaxes its
     `pair_sizes != 2L` guard (the plan's TODO-8); a new k-way matching Design class stays out of scope.
- **Why:** No reason recorded beyond the plans' own recommendations (for 1, 2, 4 and 5, which the agent also
  recommended).
- **Rejected:** deferring the interval-censored second wave (agent's suggestion); for the frailty question,
  landing only the inference-class change without any Design opt-in.
- **Raised:** release file scoping (no date recorded); ruled 2026-11-27.

## v1.3.0

<a id="DECISION-v1.3.0-TODO-5i"></a>
### DECISION-v1.3.0-TODO-5i: `ModelDiagnostics`: where do the computability checks get their redraws?

- **TODO:** [v1.3.0-TODO-5](release_v1_3_0.md) (`model_diagnostics_framework.md` §2, §2B).
- **Context:** `statistic_computable` and `statistic_deterministic` describe the randomization redraws, not the
  observed fit. Claude proposed reusing a cached run when one exists and otherwise screening with its own redraws
  (100, then 300 after working out that 100 clean redraws only bound the NA rate below 3%).
- **Ruling (2026-11-29, owner):** the NA rate is taken from the actual randomization run, never from a screen. Before
  that run exists the row is `not_applicable`. The only extra evaluations are the determinism check's: the observed
  data and k = 5 of the run's own assignment vectors, compared with the values the run cached.
- **Why:** owner: "the NA rate will be taken from the actual run. So this is not the reason we need redraws".
- **Rejected:** a screening batch of 100 or 300 redraws when no run is cached.
- **Raised:** 2026-11-28, Claude's plan review; ruled 2026-11-29.

<a id="DECISION-v1.3.0-TODO-5h"></a>
### DECISION-v1.3.0-TODO-5h: `ModelDiagnostics`: small-n behaviour of the effect-size rule, and two catalogue rows

- **TODO:** [v1.3.0-TODO-5](release_v1_3_0.md) (`model_diagnostics_framework.md` §2A, §2B).
- **Context:** raised in [DECISION-v1.3.0-TODO-5e](PENDING_DECISIONS.md#DECISION-v1.3.0-TODO-5e) while writing up
  [DECISION-v1.3.0-TODO-5c](#DECISION-v1.3.0-TODO-5c): at small n a large departure is not significant; the
  `variance_component` p-value check pointed the wrong way; `dependence_sensitivity`'s relative change grew with the
  treatment coefficient, against plan §5 rule 1.
- **Ruling (2026-11-29, owner), Claude's recommendations:**
  - Small n, option (a): an effect at least twice `min_effect` (ratio scales: `min_effect` squared) with a
    non-significant adjusted p-value is a `warning`, "underpowered: large departure, not significant"; never a failure.
  - `variance_component` is a magnitude check on the estimated variance that warns when it sits at the zero boundary
    (`c(warning = 0, failure = NA)` on all 12 GLMM / frailty rows); never fails.
  - `dependence_sensitivity` is `max |Δβ̂| / SE` over the dependence range, `c(warning = 0.5, failure = 1)` (was a
    relative change, `c(0.10, 0.25)`).
- **Why:** No reason recorded (owner chose the recommendations).
- **Rejected:** small n (b) report the effect only, (c) a per-check minimum n reporting `not_applicable`; keeping
  `variance_component` as a p-value check; the relative-change statistic.
- **Raised:** 2026-11-29, Claude; ruled the same day.

<a id="DECISION-v1.3.0-TODO-5g"></a>
### DECISION-v1.3.0-TODO-5g: `ModelDiagnostics`: Python port, and who budgets the per-replicate check cost?

- **TODO:** [v1.3.0-TODO-5](release_v1_3_0.md) (`model_diagnostics_framework.md` §4).
- **Context:** the plan said nothing about the Python package, nor about the cost of re-running checks on every
  randomization replicate for the selection sibling (gap raised by Claude's plan review, 2026-11-28).
- **Ruling (2026-11-29, owner):** no Python port. (Claude's note, not part of the ruling: the Python package has no
  `InferenceSuite` either; the per-replicate cost arises only in the sibling's selection-inclusive test, so it is
  budgeted in `model_selection_framework.md`.)
- **Why:** No reason recorded.
- **Rejected:** a Python port in v1.3.0 or with the v2.0.0 rollout.
- **Raised:** 2026-11-28, Claude's plan review; ruled 2026-11-29.

<a id="DECISION-v1.3.0-TODO-5f"></a>
### DECISION-v1.3.0-TODO-5f: `ModelDiagnostics`: what does a check that errors gate?

- **TODO:** [v1.3.0-TODO-5](release_v1_3_0.md) (`model_diagnostics_framework.md` §2, "What a check gates").
- **Context:** a check that errors gets `status = "error"` and severity NA; nothing said whether it gates (gap raised
  by Claude's plan review, 2026-11-28).
- **Ruling (2026-11-29, owner):** a computability check that errors counts as a `failure` and gates every output; an
  assumption check that errors gates nothing, is left out of its cell's Holm family, and the report shows it as
  "check could not run". The row keeps the condition's message and class.
- **Why:** No reason recorded (owner chose the recommended option). If the package cannot tell whether the
  statistic is computable, it cannot vouch for the randomization test.
- **Rejected:** treating every erroring check as a failure; treating every erroring check as gating nothing.
- **Raised:** 2026-11-28, Claude's plan review; ruled 2026-11-29.

<a id="DECISION-v1.3.0-TODO-5d"></a>
### DECISION-v1.3.0-TODO-5d: `ModelDiagnostics`: which outputs do assumption checks gate besides asymptotic and randomization ones?

- **TODO:** [v1.3.0-TODO-5](release_v1_3_0.md) (`model_diagnostics_framework.md` §2, "What a check gates").
- **Context:** the 2026-11-27 gating rule named only asymptotic and randomization outputs; bootstrap p-values and
  CIs, Bartlett-corrected LR and exact tests had no group (gap raised by Claude's plan review, 2026-11-28).
- **Ruling (2026-11-29, owner):** two groups. **Model-based**: Wald / score / LR / gradient and their CIs,
  Bartlett-corrected LR, every bootstrap p-value and CI (nonparametric, parametric, BCa, m-out-of-n, subsampling,
  jackknife); assumption checks gate these. **Design-based and exact**: randomization p-values and CIs, exact
  conditional tests (Fisher, exact binomial, Zhang) and their CIs; assumption checks only warn on these.
  Computability checks gate both groups. A test requires every public p-value / CI method to map to a group.
- **Why:** No reason recorded (owner chose the recommended option). A bootstrap resamples the fitted model's
  estimator, so misspecification moves its target or its spread; exact tests draw validity from conditioning.
- **Rejected:** a third group for bootstrap outputs with warning-only gating.
- **Raised:** 2026-11-28, Claude's plan review; ruled 2026-11-29.

<a id="DECISION-v1.3.0-TODO-5c"></a>
### DECISION-v1.3.0-TODO-5c: `ModelDiagnostics`: should a p-value check also need a practically significant effect before it can fail?

- **TODO:** [v1.3.0-TODO-5](release_v1_3_0.md) (`model_diagnostics_framework.md` §2, §2B).
- **Context:** goodness-of-fit tests (Hosmer–Lemeshow, Brant, Schoenfeld) reject trivial departures at n in the
  thousands and have almost no power at n = 30 (gap raised by Claude's plan review, 2026-11-28).
- **Ruling (2026-11-29, owner):** yes. Every p-value check declares an effect statistic and a default `min_effect`;
  it reaches `warning` / `failure` only when its Holm-adjusted p-value is below the cutoff **and** its effect is at
  least `min_effect`. A significant but negligible departure is `ok`, labelled as such in the report. The effect
  statistic must be invariant to the treatment coefficient (plan §5 rule 1). `min_effect` is overridable in the
  `thresholds` value form (`c(failure = 0.01, min_effect = 0.10)`; `0` turns the condition off). The result row gains
  `effect` and `min_effect`. The effect statistics, default values and the small-n behaviour are proposed in plan
  §2B and pending as [DECISION-v1.3.0-TODO-5e](PENDING_DECISIONS.md#DECISION-v1.3.0-TODO-5e).
- **Why:** owner: "let's add effect size requirement (practical significance)".
- **Rejected:** p-value only, with the large-n problem documented.
- **Raised:** 2026-11-28, Claude's plan review; ruled 2026-11-29.

<a id="DECISION-v1.3.0-TODO-5b"></a>
### DECISION-v1.3.0-TODO-5b: `ModelDiagnostics`: how are a cell's several p-value checks corrected for multiple testing?

- **TODO:** [v1.3.0-TODO-5](release_v1_3_0.md): **`ModelDiagnostics` — contract** (`model_diagnostics_framework.md →
  TODO-2`, §2).
- **Context:** each class runs two to four p-value checks in every formula cell, each failing at 0.05; on clean data a
  class with three checks over four cells fails something far more often than 5%, needlessly disqualifying its
  asymptotic outputs (gap raised by Claude reviewing the plan, 2026-11-28).
- **Ruling (2026-11-29, owner):** Holm. The family is one (class × formula cell): the p-value checks that ran (`ok` /
  `flagged`; `error`, `not_applicable` and `not_implemented` excluded). Holm-adjusted p-values are compared with each
  check's own `warning` / `failure` cutoffs (warning-only checks included); with the defaults this is exact Holm at
  0.05 / 0.10. Magnitude checks are not adjusted. The result row carries `p_value` and `p_value_adjusted`; the report
  shows both.
- **Why:** No reason recorded (owner chose the recommended option).
- **Rejected:** no adjustment (stated in the report); gating only the pre-specified formula cell with the rest shown
  as information; a family spanning the class or the whole run.
- **Raised:** 2026-11-28, Claude's plan review; ruled 2026-11-29.

<a id="DECISION-v1.3.0-TODO-5a"></a>
### DECISION-v1.3.0-TODO-5a: `ModelDiagnostics`: where does a user override a check's threshold (diagnostics constructor, inference-class constructor, or a global option)?

- **TODO:** [v1.3.0-TODO-5](release_v1_3_0.md): **`ModelDiagnostics` — contract** (`model_diagnostics_framework.md →
  TODO-1, 2`, §2).
- **Context:** [DECISION-v1.3.0-TODO-5](#DECISION-v1.3.0-TODO-5) makes every check's threshold user-settable; the owner
  asked where the override goes.
- **Ruling (2026-11-27, owner):** an argument of the diagnostics run only,
  `ModelDiagnostics$new(des_obj, thresholds = list(<check_id> = <value>))`, also on the selection sibling's constructor
  and any per-object entry point (e.g. `inf$compute_assumption_checks(thresholds = ...)`). **No global `options()`
  setting.** Checks not named keep their declared default. Two-level list: a top-level check id applies to every class
  that declares it; a top-level class key, the class name without `Inference`
  (`IncidLogBinomial = list(link_boundary = 0.995)`), holds that class's exceptions and wins over the check-wide
  value. Check ids are lower snake_case and class keys start upper-case, so keys never collide. Unknown check ids
  (a typo such as `calibraton`), class keys naming no class in the run, and checks a named class does not declare all
  error rather than fall back to the default; the report prints each overridden cell with its source. Value form: a single number sets the `failure` cutoff
  (`warning` keeps its default); a named vector sets either or both, `calibration = c(warning = 0.10, failure = 0.01)`;
  the names must be exactly `warning` / `failure` (amended 2026-11-29 by
  [DECISION-v1.3.0-TODO-5c](#DECISION-v1.3.0-TODO-5c): `min_effect` is also accepted for p-value checks), and a `warning` cutoff more severe than `failure` (in the check's
  declared direction) errors. Every class has a key in the declared defaults (all 103, owner 2026-11-27; this superseded a
  same-day "missing key = no checks" rule), and the completeness test requires one for every class. **Default values (owner, 2026-11-27):**
  the table in `model_diagnostics_framework.md` §2A, for all 103 classes; every p-value check defaults to
  `warning = 0.10, failure = 0.05`; `failure = NA` means warning only (never disqualifies), used where the class's SEs
  already cover the violation. `InferenceRandCustom` gets two computability checks that gate every output
  (`statistic_computable`: no NA redraws; `statistic_deterministic`: same value on repeat calls).
- **Amended 2026-11-29 (owner):** the whole §2A table ships in v1.3.0; checks not implemented yet (everything
  outside the six Incidence classes) return `status = "not_implemented"` (severity NA, gates nothing) until the
  v2.0.0 rollout, so the completeness test holds from v1.3.0 unchanged. Rejected: scoping the test to classes with
  an implemented battery until v2.0.0.
- **Why:** No reason recorded for dropping the option (the owner first asked for a construction-time session default,
  then ruled it out). The argument keeps the object the record: values are pre-specified, shown in the report, and
  travel to parallel workers and randomization replicates.
- **Rejected:** an argument on each inference-class constructor (~140 constructors that do not run diagnostics); a
  global option, either read at check time or read once at construction as a session default.
- **Raised:** 2026-11-27, owner question while ruling DECISION-v1.3.0-TODO-5; ruled the same day.

<a id="DECISION-v1.3.0-TODO-5"></a>
### DECISION-v1.3.0-TODO-5: `ModelDiagnostics` contract decision gate (registry shape, result contract, severities, pilot families)

- **TODO:** [v1.3.0-TODO-5](release_v1_3_0.md): **`ModelDiagnostics` — contract** (`model_diagnostics_framework.md →
  TODO-1, 2, 4, 5, 6`).
- **Ruling (2026-11-27, owner):**
  - **(a) Registry shape and result contract: hybrid, as suggested.** Shared check lists are defined once as constants;
    each class's `assumption_checks` field names a list and may add or remove checks; the registry resolves this into
    one table per class when it is built (the `EDI_INFERENCE_LIKELIHOOD_PROPERTIES` pattern, so its completeness test
    carries over). A check returns one typed row: `check_id`, `class`, `formula_cell`, `status` (`ok` / `flagged` /
    `not_applicable` / `error`), `statistic`, `p_value`, `threshold` (the declared constant, or the user's value),
    `severity`, an optional `plot`, and a fixed label key; no free text. `error` is how one failing check is isolated
    without aborting the panel.
  - **(b) Pilot: approved** as the Incidence GLM family only (v1.3.0-TODO-6): `InferenceIncidLogRegr`,
    `InferenceIncidProbitRegr`, `InferenceIncidLogBinomial`, `InferenceIncidModifiedPoisson`,
    `InferenceIncidKKModifiedPoisson`, `InferenceIncidBinomialIdentityRiskDiff`; checks: separation (surfacing
    `EDI_SEPARATION_THRESHOLD` / `is_separated_coefficient_magnitude()`), calibration, link linearity, and the boundary
    check for the log and identity links.
  - **(c) Severity: SolverDiagnostics' scale** (`"ok" | "warning" | "failure" | NA`, `public_diagnostics_api_spec.md`),
    so both kinds of row share one report table. `failure` = the threshold was crossed (the selection sibling
    disqualifies on it; `likelihood_tier = "none"` classes never reach it); `warning` is shown but does not disqualify;
    `ok` rows collapse by default; `NA` = not applicable or errored. `failure` rows are highlighted and route to the
    plan §5 honest exits, never to the switched-to model's naive p-value. **Amendment (owner):** the user can set the
    threshold of each check if desired; the declared constant is only the default. Where the override is passed is
    [DECISION-v1.3.0-TODO-5a](#DECISION-v1.3.0-TODO-5a).
  - (d) blinding: moot since 2026-09-06; (e) release placement: decided 2026-09-05.
  - **Amendment (owner, 2026-11-27): what a check gates.** A misspecified model keeps a randomization test of the
    sharp null valid (it only costs power), so assumption checks gate the asymptotic outputs only (Wald / score / LR /
    gradient p-values and CIs) and are a `warning` on the randomization outputs; computability checks (`separation`,
    SolverDiagnostics' convergence / multiple-optima rows) gate everything. This replaces the 2026-09-02 rule
    "`likelihood_tier = "none"` classes never disqualify": tier-"none" classes now get §2A rows, with real failure
    cutoffs for pooled-variance equality, smallest expected cell, number at risk, differential censoring, quantile
    ties, the g-comp wrappers' outcome-model checks, IVWC component heterogeneity (every IVWC class) and skewness
    against n, and warning-only rows for Wilcoxon shape, CMH odds-ratio homogeneity, log-rank PH, exact-test zero
    cells, and rank-test ties and sparse categories (`model_diagnostics_framework.md` §2, §2A, §3C).
- **Why:** No reason recorded (the owner took the suggestions for (a) and (c), adding user-settable thresholds).
- **Rejected:** per-class-only and per-component-only declaration; a four-level scale with a separate "advisory"
  level; fixed, non-overridable thresholds.
- **Raised:** 2026-10-20 (moved to v1.3.0 by user decision); ruled 2026-11-27.

## v1.2.0

<a id="DECISION-v1.2.0-TODO-288b"></a>
### DECISION-v1.2.0-TODO-288b: Missing-covariates vignette: how to show imputing with the outcome (`impute_with_y`) now that missRanger is gone?

- **TODO:** [v1.2.0-TODO-288](release_v1_2_0.md): **Native random-forest covariate imputation**
- **Context:** `vignettes/articles/missing-covariates.Rmd` runs a 200-trial simulation comparing four analyses: complete
  data, the design's own `"impute"`, `"drop_column"`, and `impute_with_y`, which imputes the covariates with the outcome
  y included as a predictor. The last arm is the instructive one, showing what happens when the outcome leaks into the
  imputation. The design cannot do it, because it imputes before y exists. That arm used `missRanger()` directly; after
  the port it calls the internal `EDI:::edi_missranger(..., base_seed = 1L)`. Calling an internal function with `:::`
  in a vignette is poor form for a CRAN package. The other three vignettes (`running-a-sequential-trial`,
  `analyzing-an-existing-experiment`, `case-study`) only mention the algorithm in prose and need nothing.
- **Options on the table:**
  - (a) Export `edi_missranger()` (and `edi_missranger_predict()`) as a documented public imputation utility; the
    vignette calls `edi_missranger()`.
  - (b) Keep it internal, and give the vignette a small documented public wrapper, e.g. `impute_covariates(X, extra =
    y)`, exposing only what the vignette needs.
  - (c) Drop the `impute_with_y` arm from the simulation and explain the outcome-leakage point in prose.
  - (d) Keep `missRanger` in Suggests just for this vignette arm. This breaks the rule that Suggests is for golden
    tests only.
- **Ruling:** (a) export `edi_missranger()` and `edi_missranger_predict()` as a documented public imputer. The test-only
  R-compatible seeding mode stays internal. 2026-12-14, owner.
- **Why:** it is already written, tested, thread-safe and seedable, and is useful to users analysing existing data
  (Claude's recommendation, accepted).
- **Rejected:** (b) a narrower wrapper, (c) dropping the `impute_with_y` arm, (d) keeping missRanger in Suggests.
- **Raised:** 2026-12-14, by Claude (ranger / missRanger port).

<a id="DECISION-v1.2.0-TODO-288a"></a>
### DECISION-v1.2.0-TODO-288a: Native forest imputation: fallback, seeded results, and the pruned core's behaviour changes

- **TODO:** [v1.2.0-TODO-288](release_v1_2_0.md): **Native random-forest covariate imputation**
- **Questions:**
  1. Keep a fallback to missForest when imputation fails?
  2. Accept that seeded designs with missing covariates get different imputations (and therefore assignments) under
     EDI-native seeding?
  3. Accept the pruned ranger core's changes: seed 0 is an error (upstream silently uses `std::random_device`), and an
     exception in a worker thread is rethrown after the join instead of terminating R. Neither has a user-interrupt check
     while trees grow.
- **Ruling:** (1) drop the missForest fallback, so imputation errors propagate with `.Random.seed` restored; (2) accept;
  (3) accept. 2026-12-14, owner ("drop the missForest fallback; accept that seeded designs with missing covariates move; accept
  the seed-0 and thread-error changes").
- **Why:** the owner's words; no silent fallback to another engine.
- **Consequence:** comprehensive-test / package-test CSV rows built on datasets with missing covariates drift and must be
  regenerated.
- **Raised:** 2026-12-14, by Claude (ranger / missRanger port).

<a id="DECISION-v1.2.0-TODO-284a"></a>
### DECISION-v1.2.0-TODO-284a: After moving the exact MILPs to vendored HiGHS, can users still plug in Gurobi / CPLEX?

- **TODO:** [v1.2.0-TODO-284](release_v1_2_0.md): **Exact integer programming on vendored HiGHS**
- **Question:** today `roi_solver` lets users route `DesignFixedOptimal` / `DesignFixedOptimalBlocks` MILPs to
  commercial solvers through ROI (`ROI` + `ROI.plugin.gurobi` / `.cplex` in Suggests). With HiGHS vendored, keep that
  ability or drop it?
- **Options on the table:** (a) keep it via ROI in Suggests; (b) keep it via a solver-neutral callback (EDI builds the
  problem as plain matrices; the user supplies a function that calls their solver), so EDI ships no extra
  dependency (Claude's recommendation); (c) drop commercial solvers.
- **Ruling:** keep user-pluggable Gurobi / CPLEX, 2026-12-14, owner ("allow users to plug in Gurobi or CPLEX if they wish"),
  without adding dependencies: option (b), with `roi_solver` kept for one release as a deprecated alias.
- **Why:** owner's words above; no added dependencies.
- **Rejected:** (c) dropping commercial solvers; (a) keeping ROI and its plugins in Suggests.
- **Raised:** 2026-12-14, by Claude (v1.2.0-TODO-284).

<a id="DECISION-v1.2.0-TODO-282f"></a>
### DECISION-v1.2.0-TODO-282f: Accept the tie tolerance on the native exact interval-censored score test?

- **TODO:** [v1.2.0-TODO-282](release_v1_2_0.md): **Native interval-censored survival**
- **Question:** the 2026-12-14 port treats permutation sums within 1e-11 x the total absolute score as ties, where `perm` uses a 12-significant-digit test that flipped on BLAS-level noise in one golden case (0.9627 vs 0.9654).
- **Options on the table:** (a) accept the tolerance; (b) reproduce perm's 12-digit rule exactly.
- **Ruling:** (a) accept. 2026-12-14, owner ("accept tie tolerance").
- **Why:** the owner's words.
- **Rejected:** (b).
- **Raised:** 2026-12-14, by Claude (interval port).

<a id="DECISION-v1.2.0-TODO-282e"></a>
### DECISION-v1.2.0-TODO-282e: Fix the n <= 20 exact-path error of interval-censored LogRank / GehanWilcox?

- **TODO:** [v1.2.0-TODO-282](release_v1_2_0.md): **Native interval-censored survival**
- **Question:** with left- or interval-censored data and n <= 20, `compute_estimate()` errors ("missing value where TRUE/FALSE needed") because the exact `ictest` path reports no statistic; this predates the port.
- **Options on the table:** (a) fix: estimate as usual, NA standard error with the standard reason, and keep the exact permutation p-value; (b) refuse the case.
- **Ruling:** (a) fix. 2026-12-14, owner ("fix the n <= 20 exact-path bug").
- **Why:** the owner's words.
- **Rejected:** (b).
- **Raised:** 2026-12-14, by Claude (interval port).

<a id="DECISION-v1.2.0-TODO-282d"></a>
### DECISION-v1.2.0-TODO-282d: Enable the Bayesian bootstrap for interval-censored KMDiff and RMST?

- **TODO:** [v1.2.0-TODO-282](release_v1_2_0.md): **Native interval-censored survival**
- **Question:** these classes refused the Bayesian bootstrap under interval censoring because `interval::icfit` takes no weights. The native Turnbull NPMLE supports case weights (unit weights reproduce the unweighted fit, zero weights equal dropping the row).
- **Options on the table:** (a) enable it for KMDiff and RMST; LogRank / GehanWilcox keep refusing until a weighted score test exists; (b) keep the refusals.
- **Ruling:** (a) enable for KMDiff and RMST. 2026-12-14, owner ("enable the Bayesian bootstrap for interval-censored KMDiff and RMST").
- **Why:** the owner's words.
- **Rejected:** (b).
- **Raised:** 2026-12-14, by Claude (interval port).

<a id="DECISION-v1.2.0-TODO-282c"></a>
### DECISION-v1.2.0-TODO-282c: Native Turnbull NPMLE engine: exact `interval` reproduction or a fast EMICM?

- **TODO:** [v1.2.0-TODO-282](release_v1_2_0.md): **Native interval-censored survival**
- **Question:** the 2026-12-14 port reproduces `interval::icfit` / `ictest` exactly by mirroring its EM. That is slow on
  current-status data, where it runs to 10,000 iterations: 8.6 s at n = 1,000 and 200 s at n = 5,000. A faster EMICM
  converges to the true NPMLE, but differs from `interval` by up to its 1e-6 tolerance.
- **Options on the table:** (a) keep exact `interval` reproduction; (b) EMICM as the default, with the
  `interval`-reproducing EM kept only for golden tests (Claude's recommendation); (c) EMICM only.
- **Ruling:** (b). 2026-12-14, owner ("make EMICM the default, keeping interval reproduction for golden tests only").
- **Why:** the owner's words.
- **Rejected:** (a) and (c).
- **Consequence:** interval-censored NPMLE masses, medians / RMST and score-test p-values move by up to `interval`'s
  own tolerance.
- **Raised:** 2026-12-14, by Claude (interval port).

<a id="DECISION-v1.2.0-TODO-282b"></a>
### DECISION-v1.2.0-TODO-282b: Where does an unseeded object's native ic_sp bootstrap get its base seed?

- **TODO:** [v1.2.0-TODO-282](release_v1_2_0.md): **Native interval-censored survival**
- **Question:** under DECISION-v1.2.0-TODO-282a the native bootstrap never reads R's random stream. For objects with
  no `set_seed()` and no design seed, the port used a fixed default base seed (20141119). That is reproducible, but
  `set.seed()` no longer changes their SE.
- **Options on the table:** (a) the fixed default seed; (b) draw one base seed from R's RNG once, at construction,
  and keep it on the object.
- **Ruling:** (b). 2026-12-14, owner ("draw one from R once at construction").
- **Why:** the owner's words; `set.seed()` before construction should make results reproducible, as elsewhere in R.
- **Rejected:** (a) the fixed default.
- **Consequence:** an unseeded object consumes one draw from R's stream when constructed. Each bootstrap still
  never reads R's stream, and seeded objects are unchanged.
- **Raised:** 2026-12-14, by Claude (icenReg port).

<a id="DECISION-v1.2.0-TODO-282a"></a>
### DECISION-v1.2.0-TODO-282a: How should the native port of icenReg's ic_sp bootstrap draw its resamples?

- **TODO:** [v1.2.0-TODO-282](release_v1_2_0.md): **Native interval-censored survival**
- **Question:** `icenReg::ic_sp`'s bootstrap covariance resamples from R's global random stream. In the native
  port: keep R's stream (bit-identical to icenReg), or use EDI-native per-replicate seeding (thread-count invariant,
  `.Random.seed` untouched, works the same in Python)?
- **Options on the table:** (a) R's stream, inside EDI's save/restore; (b) EDI-native seeding from (EDI seed,
  replicate index) (Claude's recommendation); (c) both.
- **Ruling:** both. (b) is what users get; (a) is retained only for golden tests, as an internal `rng = "r_compat"`
  argument. 2026-12-14, owner ("implement both and make (b) what the user gets in EDI. Retain (a) only for golden tests").
- **Why:** the owner's words.
- **Rejected:** (a) alone as the user default.
- **Consequence:** seeded interval-censored CoxPH objects get different (Monte Carlo-equivalent) bootstrap SEs than
  the old icenReg path. As built (2026-12-14): base seed `seq_design_draw_seed(effective_draw_seed(),
  "coxph_ic_sp_bootstrap")`, SplitMix64 per replicate, OpenMP-parallel with identical results on any thread count.
- **Raised:** 2026-12-14, by Claude (icenReg port).

<a id="DECISION-v1.2.0-TODO-269b"></a>
### DECISION-v1.2.0-TODO-269b: Which pair-clustered sandwich replaces the jackknife SE floor of the KK count GLMM / hurdle classes?

- **TODO:** [v1.2.0-TODO-269](release_v1_2_0.md) step 1a; the ruling to replace the jackknife is
  [DECISION-v1.2.0-TODO-269a](COMPLETED_DECISIONS.md#DECISION-v1.2.0-TODO-269a).
- **Context:** the Wald SE stays max(model SE, robust SE); the robust SE moves from a refitted delete-one jackknife
  (unit = pair, "auto") to an analytic pair-clustered sandwich computed in C++ from per-pair score vectors s_g and
  per-pair Hessian blocks H_g of the marginal (quadrature) log-likelihood at the MLE. All variants below need the same
  C++ kernel; they differ only in the finite-sample adjustment, so they move the SE by a few percent at n = 50 and
  almost nothing at n = 1000.
- **Options:**
  - (a) CR1: H^-1 (sum_g s_g s_g') H^-1 times G / (G - 1). Simplest; smaller than the jackknife in small samples, so
    the Wald SE would shrink slightly where the floor binds.
  - (b) CR3-type: the delete-one-pair jackknife variance with each leave-one-pair estimate replaced by its one-step
    linearization, theta_(-g) = theta_hat + (H - H_g)^-1 s_g. Closest to the current jackknife (exact for linear
    models), so the smallest change in reported SEs.
  - (c) CR0 (no adjustment). Smallest SE of the three.
- **Classes:** `InferenceCountKKGLMM`, `InferenceCountKKHurdlePoissonOneLik`, `InferenceCountKKCondPoissonOneLik`. The
  jackknife unit ("auto") is the matched set: one unit per KK pair plus one per reservoir subject.
- **Evidence (2026-12-03, agent prototype, calibration DGP, formula `~ .`, ~20 reps per cell; n = 1000 only 1 rep, KK21
  null, because the installed EDI went missing mid-run during an install):** SE as a ratio to today's jackknife SE,
  median per cell:

  | class | n | CR0 | CR1 | CR3-type |
  |---|---|---|---|---|
  | KK GLMM | 50 | 0.88-0.89 | 0.89-0.91 | 0.99-1.00 |
  | KK GLMM | 200 | 0.98 | 0.98 | 1.00 |
  | KK hurdle OneLik | 50 | 0.82-0.87 | 0.83-0.88 | 0.99 |
  | KK hurdle OneLik | 200 | 0.97 | 0.97 | 1.00 |
  | KK cond-Poisson OneLik | 50 | 0.77-0.81 | 0.78-0.82 | 0.99-1.00 |
  | KK cond-Poisson OneLik | 200 | 0.94 | 0.95 | 1.00 |
  | all three | 1000 (1 rep) | 0.97-1.00 | 0.97-1.00 | 1.00 |

  Over all 979 fits CR3-type / jackknife has median 0.996, 1st-99th percentile 0.945-1.036. Null Wald coverage at
  n = 50 (KK21, ~200 reps, MCSE ~0.012), Wald SE = max(model, robust): KK GLMM jackknife 0.980 / CR3 0.980 / CR1 0.970
  / model only 0.965; hurdle 0.970 / 0.970 / 0.950 / 0.945; cond-Poisson 0.970 / 0.970 / 0.960 / 0.955. Time per object:
  kernel 0.5-17 ms vs jackknife 2.6 s / 13 s / 217 s for the GLMM at n = 50 / 200 / 1000. Per-unit score and Hessian
  sums match the classes' totals to 3e-14.
- **Edge case any option must handle:** with sigma at its lower barrier the full or a leave-one-out information can be
  not positive definite (18 of 301 hurdle fits for the full information; 69 fits for some leave-one-out block), and
  the full-parameter one-step can then blow up; holding log sigma fixed in those fits gives CR3-type / jackknife 0.99
  median (0.90-1.02).
- **Recommendation (Claude, after the comparison):** (b) CR3-type with the sigma-fixed fallback: it keeps today's SE
  and coverage, so the change is speed only. (a) CR1 / (c) CR0 are 10-20% smaller at n = 50 and bind the floor about
  half as often, a change of method; they agree with (b) within ~0.5% at n = 1000.
- **Consequences:** whichever is chosen changes the Wald SE of these three classes at tolerance level or a few percent
  (NEWS entry; calibration baselines for their Wald rows shift). Score, LR, gradient and randomization are unchanged.
- **Raised:** 2026-12-02 by Claude, while implementing DECISION-v1.2.0-TODO-269a.
- **Ruling:** (b) CR3-type with the sigma-fixed fallback, 2026-12-03, owner (took Claude's recommendation). The
  robust SE is the delete-one-pair jackknife variance with each leave-one-set estimate replaced by its one-step
  linearization theta_hat + (H - H_g)^-1 s_g; when the full or a leave-one-out information is not positive definite
  (sigma at its barrier), log sigma is held fixed. Wald SE stays max(model SE, robust SE).
- **Why:** No reason recorded. (The recommendation's reason: it keeps today's SEs and coverage, so the change is
  speed only.)
- **Rejected:** (a) CR1; (c) CR0 (10-20% smaller than the jackknife at n = 50, a change of method).
- **Revisit if:** the n = 1000 runs (1 rep in the evidence) or the next calibration campaign show CR3-type departing
  from the jackknife, or the sigma-fixed fallback fires often enough to move coverage.

<a id="DECISION-v1.2.0-TODO-269a"></a>
### DECISION-v1.2.0-TODO-269a: Keep the delete-one jackknife that floors the Wald SE of the KK count GLMM / hurdle classes, or replace it?

- **TODO:** [v1.2.0-TODO-269](release_v1_2_0.md): **Cut the per-fit cost of the native KK GLMM / CLMM fits** (step 1a).
- **Context:** `InferenceCountKKGLMM`, `InferenceCountKKHurdlePoissonOneLik` and `InferenceCountKKCondPoissonOneLik`
  (corrected 2026-12-03; first written as the hurdle IVWC class) set the Wald SE to
  max(model SE, delete-one jackknife SE) (`.inflate_kk_onelik_standard_error_with_jackknife`,
  `R/EDI/R/inference_count_KK_cond_poisson.R` L1; callers `inference_count_KK_combined.R` ~L317,
  `inference_count_KK_cond_poisson.R` ~L1413 in `shared_combined_hurdle()`, ~L2333 in `shared_combined_cpoisson()`). The floor guards against a model SE that is too small when the
  random-intercept Poisson model is misspecified (class docs: jackknife 9-26% above the model SE on n = 60 KK14 fits);
  no decision recorded it (it predates the repo history). The jackknife runs inside every `compute_estimate()`: 107
  refits at n = 200, 505 at n = 1000, each with the variance multistart; 52% of a calibration replicate at n = 200 and
  98-99% of the Wald task at n = 1000 (step 1 profile, 2026-12-02). Score, LR, gradient and randomization do not use it.
- **Options:** (a) keep it as is; (b) keep it but compute it lazily, only when a Wald SE is read; (c) replace it with a
  pair-clustered sandwich (CR-type) from per-pair score contributions and the Hessian, no refits, in C++; keep the
  max(model, robust) floor; (d) drop the floor.
- **Ruling:** (b) and (c), owner, 2026-12-02 ("do both"). (b) was then found to need every one of the 181 direct
  readers of `cached_values$s_beta_hat_T` (87 files) to trigger the jackknife first, else a missed reader silently gets
  the smaller model SE; with (c) the floor costs one score/Hessian pass, so (b) adds nothing. (b) is held until the
  owner confirms dropping it (see v1.2.0-TODO-269 step 1a).
- **Why:** owner: speed; "why do we need this crazy refitting?"
- **Rejected:** (a) keep as is; (d) drop the floor (not raised by the owner).
- **Revisit if:** the chosen sandwich variant (DECISION-v1.2.0-TODO-269b) undercovers against the jackknife version in
  calibration.

<a id="DECISION-v1.2.0-TODO-258"></a>
### DECISION-v1.2.0-TODO-258: Route every rerandomization path through `rerandomization_search_cpp`: documented default change or opt-in?

- **TODO:** [v1.2.0-TODO-258](release_v1_2_0.md): **Route every rerandomization path through `rerandomization_search_cpp`.**
- **Question:** Generalizing the kernel to any n_T and deleting both R paths changes seeded assignments for odd n or prob_T != 0.5 (their distribution does not change).
- **Options on the table:** (a) one kernel, shipped as a documented default change; (b) opt-in.
- **Ruling:** (a) one kernel, a documented default change, not opt-in. NEWS ("Changes that alter results"): "For odd n or prob_T != 0.5, `DesignFixedRerandomization`'s seeded rerandomized assignments differ from v1.1; their distribution is unchanged." Regenerate every fixture and cross-platform digest pinned to those draws in the same PR; ship it in the same release as the non-R RNG streams change (`performance_profiling_and_upgrades.md` TODO-149, in v1.2.0-TODO-11), 2026-11-20, owner
- **Why:** So seeded streams change once in the 1.x line (the reason for bundling with the RNG streams change); no other reason recorded.
- **Rejected:** (b) opt-in.

<a id="DECISION-v1.2.0-TODO-263"></a>
### DECISION-v1.2.0-TODO-263: The observed allocation as a reference draw: drop the replay, reseed, or document?

- **TODO:** [v1.2.0-TODO-263](release_v1_2_0.md): **The observed allocation can already be one of the randomization
  reference draws, so the (b+1)/(B+1) rule counts it twice.**
- **Context:** since [DECISION-v1.2.0-TODO-207](#DECISION-v1.2.0-TODO-207) every randomization p-value adds the
  observed statistic as one draw. A fixed design with a `seed` and no inference seed replayed the realized allocation
  as reference draw 1 (iBCRD, Bernoulli, cluster, binary-match, greedy, greedy D-optimal, greedy pair-switching), and a
  user-supplied full enumeration contains it, so the observed statistic was counted twice: valid but conservative
  (smallest two-sided p 4/(B+1); at r = 201, size 0% at alpha = 0.01 and 4.17% at 0.05).
- **Options on the table:** (a) skip the replayed draw / remove the enumeration's copy; (b) derive the draw seed from
  the design seed so draw 1 is no longer the replay; (c) keep the draws and document the conservativeness.
- **Ruling:** (a) drop the replayed draw; owner 2026-11-23. Implemented on branch `rand-pvalue-plus-one` (commit
  264b95ec): when the draw seed equals the design seed, the first draw of that stream is consumed if it is identical to
  the realized assignment vector (decided from the seed and the design's generator, cached per seed and w; later
  chance matches are kept); a supplied full enumeration (`permutations$enumeration = TRUE`, or recognised as the whole
  complete-randomization support) has exactly one copy of the realized allocation removed, giving b/N.
- **Why:** No reason recorded.
- **Rejected:** (b) derive the draw seed from the design seed; (c) document the conservativeness.
- **Evidence after the change:** seeded designs with no inference seed, InferenceAllSimpleAverageDiff, n = 20, r = 201, 5,000 datasets each, rejection rate at alpha = 0.01 / 0.05: iBCRD 0.0098 / 0.0500, Bernoulli 0.0092 / 0.0524 (before: iBCRD 0.0000 / 0.0417 on 3,000). Full enumeration (iBCRD n = 10, N = 252, 5,000 datasets): one copy dropped 0.0048 / 0.0448 (exact b/N; min p 2/252 = 0.0079), not dropped (enumeration = FALSE) 0.0000 / 0.0350 (min p 0.0158).

<a id="DECISION-v1.2.0-TODO-207"></a>
### DECISION-v1.2.0-TODO-207: Randomization p-value rule: (b+1)/(r+1) or b/r with a floor?

- **TODO:** [v1.2.0-TODO-207](release_v1_2_0.md): **Randomization p-value rule: (b+1)/(r+1) vs b/r with floor (owner
  policy decision).**
- **Question:** `rand_pval_from_tail_counts()` returned 2 * min(n_ge, n_le) / r with a floor of 2 / r (1 / r one-sided)
  and no +1; switch every Monte Carlo randomization p-value to the exact rule that counts the observed statistic as
  one draw?
- **Options on the table:** (a) switch to (1 + b) / (1 + B) per tail (b = finite reference draws at least as extreme in
  that tail, B = finite draws), two-sided min(1, 2 * (1 + min(b_ge, b_le)) / (1 + B)), and (1 + #{|T_m| >= |T_obs|}) /
  (1 + B) for p-values from an absolute statistic; (b) keep b / r with the floor and document why.
- **Evidence:** exact null size under exchangeable ranks (no ties), 20,000-dataset simulation agreeing: two-sided at
  alpha = 0.05, old 5.88% / 5.94% / 5.18% vs new 3.92% / 4.95% / 4.78% at r = 101 / 201 / 501; alpha = 0.01, old 0% /
  1.98% / 1.20% vs new 0% / 0.99% / 0.80%. Real `InferenceAllSimpleAverageDiff` calls (iBCRD, n = 20, unseeded design,
  5,000 / 5,000 / 3,000 datasets) at alpha = 0.05: old 5.88% / 5.96% / 5.07%, new 3.96% / 4.82% / 4.50%. Full table in
  the TODO's done note.
- **Ruling:** (a) switch to (b+1)/(B+1) per tail, two-sided doubled and capped at 1; also the |T| form, (1 + b) /
  (1 + B), wherever a two-sided p comes from an absolute statistic. Owner, 2026-11-23, before the 1.0.5 freeze; landed
  on branch `rand-pvalue-plus-one`.
- **Why:** exact Monte Carlo p-value (Phipson & Smyth 2010); b/r is anti-conservative by about 1/r; the full 1.0.5
  regeneration absorbs the change.
- **Rejected:** (b) keep b/r with the floor.
- **Follow-up:** when the observed allocation is already one of the reference draws (a seeded design with no inference
  seed replays it as draw 1; a user-supplied full enumeration contains it), the +1 counts it twice and the test is
  conservative; see [DECISION-v1.2.0-TODO-263](#DECISION-v1.2.0-TODO-263).

<a id="DECISION-v1.2.0-TODO-36"></a>
### DECISION-v1.2.0-TODO-36: Calibration-campaign runners: free GitHub-hosted only, or self-hosted / paid runners?

- **TODO:** [v1.2.0-TODO-36](release_v1_2_0.md): **Published monthly calibration study: size,**
- **Question:** Which runners the monthly calibration campaign may use.
- **Options on the table:** (a) free GitHub-hosted runners only; (b) self-hosted or paid runners.
- **Ruling:** (a) free GitHub-hosted runners only (no self-hosted or paid runners), undated, owner
- **Why:** No reason recorded.
- **Rejected:** (b) self-hosted or paid runners.

<a id="DECISION-v1.2.0-TODO-31"></a>
### DECISION-v1.2.0-TODO-31: Custom C++ randomization statistic source strings: how do they reach the batched C++ loop (D1)?

- **TODO:** [v1.2.0-TODO-31](release_v1_2_0.md): **Batched C++ loop for the custom randomization statistic**
- **Question:** The documented source-string signature is Rcpp-typed; the pointer convention in `user_compiled_fns.h` is Eigen-typed. Plan `custom_rand_stat_batched_cpp_loop.md` Decision D1.
- **Options on the table:** (a) a generated adapter that wraps `y`/`w` into Rcpp vectors per call (keeps the speedup for legacy sources, but puts two R-vector allocations and R-API calls inside the loop); (b) accept Eigen-typed source strings as well (they and XPtrs get the C++ loop; Rcpp-typed sources unchanged, additive); (c) make the Eigen convention the only source-string signature (a documented-signature break).
- **Ruling:** (b) source strings may now also use the Eigen-typed `user_compiled_fns.h` signature; those sources, and XPtrs, get the C++ loop; existing Rcpp-typed sources are unchanged, 2026-10-13, owner (user decision)
- **Why:** The change is additive: every existing Rcpp-typed source behaves exactly as before.
- **Rejected:** (a) the per-call adapter; (c) Eigen-only, deferred to `release_v2_0_0.md → TODO-7b` (a 1.x warning on Rcpp-typed sources pointing at the Eigen form is the deprecation path).

## v1.1.0

<a id="DECISION-v1.1.0-TODO-321h"></a>
### DECISION-v1.1.0-TODO-321h: reference tests pinned to glmmTMB / `clmm` weighted values: re-pin or loosen?

- **TODO:** [v1.1.0-TODO-321](release_v1_1_0.md): **Remove the silent R / external-package fallbacks**
- **Context:** After glmmTMB / `clmm` were removed from the weighted refits (2026-12-15), four bulk reference tests
  still pin values those packages computed, at about 1e-3 (hurdle-Poisson IVWC weighted bootstrap) and about 1e-6
  (three ordinal weighted references). Native and package results differ by about 1e-5 to 1e-2: quadrature and
  optimizer differences, and since DECISION-v1.1.0-TODO-321c a different weighting convention.
- **Options on the table:** (a) re-pin to the native values and keep a separate golden against the package at a
  realistic tolerance; (b) loosen the existing tolerances.
- **Ruling:** (a), 2026-12-15, owner. Where the weighting convention now differs (non-uniform weights), the package
  comparison uses uniform weights or integer-weight replication.
- **Why:** No reason recorded.
- **Rejected:** (b).

<a id="DECISION-v1.1.0-TODO-321g"></a>
### DECISION-v1.1.0-TODO-321g: weighted beta kernel's loose `converged` flag, and PropBetaRegr's logit-OLS fallback

- **TODO:** [v1.1.0-TODO-321](release_v1_1_0.md): **Remove the silent R / external-package fallbacks**
- **Context:**
  - `fast_beta_regression_weighted_cpp` reports `converged` with gradient norms of 0.007-0.1, up to about 3e-3 from
    the MLE. The ZOIB weighted refit works around it with a Newton polish (within 7.5e-8 of `betareg`), but
    `InferencePropBetaRegr`'s weighted path still uses the loose flag.
  - That path also falls back to a weighted least-squares fit of logit(y), a different model.
- **Options on the table:** (a) tighten the kernel's convergence test, so every caller benefits, and delete the
  logit-OLS fallback (failure gives NA with a reason); (b) polish only in the callers; (c) leave both.
- **Ruling:** (a), both parts, 2026-12-15, owner.
- **Why:** No reason recorded.
- **Rejected:** (b), (c).

<a id="DECISION-v1.1.0-TODO-321f"></a>
### DECISION-v1.1.0-TODO-321f: ZINB kernel: fix the ZIP-limit acceptance that can stop at a worse optimum?

- **TODO:** [v1.1.0-TODO-321](release_v1_1_0.md): **Remove the silent R / external-package fallbacks**
- **Context:** In the glmmTMB-removal stress (2026-12-15, 180 weighted draws), the ZINB kernel's rule that accepts
  the ZIP-limit solution (zero-inflation part -> 0) picked an optimum 0.14 log-likelihood units below the best one
  on 1 draw. The kernel can return a non-global optimum without saying so.
- **Options on the table:** (a) also fit from a full-ZINB start and keep the higher likelihood (small extra cost);
  (b) leave it.
- **Ruling:** (a), 2026-12-15, owner.
- **Why:** No reason recorded.
- **Rejected:** (b).

<a id="DECISION-v1.1.0-TODO-321e"></a>
### DECISION-v1.1.0-TODO-321e: `InferenceCountHurdleNegBin`: should the unweighted fit reject unconverged kernel fits, as the new weighted refit does?

- **TODO:** [v1.1.0-TODO-321](release_v1_1_0.md): **Remove the silent R / external-package fallbacks**
- **Context:** When glmmTMB was removed (2026-12-15), the new native weighted refit started rejecting unconverged
  `fast_hurdle_negbin_cpp` fits (NA with `hurdle_negbin_weighted_fit_failed`). The unweighted point-estimate fit
  still accepts unconverged kernel fits, so the two paths apply different rules.
- **Options on the table:** (a) the unweighted fit rejects unconverged fits too; (b) leave the unweighted fit as it
  is.
- **Ruling:** (a), 2026-12-15, owner.
- **Why:** No reason recorded. (Claude's reasoning: an unconverged fit is not the MLE, and the point estimate and its
  bootstrap should follow one rule.)
- **Rejected:** (b).
- **Consequence:** some datasets whose unweighted fit did not converge now report NA with a reason instead of an
  unconverged estimate. Count how many on the test fixtures and the calibration grid.

<a id="DECISION-v1.1.0-TODO-321d"></a>
### DECISION-v1.1.0-TODO-321d: KK hurdle-Poisson IVWC: keep the fixed-variance boundary refit when the pair variance goes to zero?

- **TODO:** [v1.1.0-TODO-321](release_v1_1_0.md): **Remove the silent R / external-package fallbacks**
- **Context:**
  - The KK hurdle-Poisson IVWC class used glmmTMB for every weighted refit. With glmmTMB removed (2026-12-15), the
    native GLMM fit was NA on about 14% of Bayesian-bootstrap draws, all with the pair variance at the boundary
    (sigma^2 -> 0).
  - The agent added a refit with sigma^2 fixed at 0, which is the hurdle-Poisson model without a pair effect. In
    diagnostics it recovered 24 of 24 such draws.
  - The refit also applies to the unweighted point estimate, so some datasets that gave NA now give a finite estimate.
- **Options on the table:** (a) keep the boundary refit, weighted and unweighted; (b) weighted refits only; (c) remove
  it and report nonestimable at the boundary.
- **Ruling:** (a), 2026-12-15, owner.
- **Why:** "since sigma^2 = 0 is a valid estimate" (owner). The fixed-variance fit is the maximum-likelihood estimate
  on the boundary of the same model, not a different model, so it is not a fallback in the DECISION-v1.1.0-TODO-321
  sense.
- **Rejected:** (b) weighted only; (c) nonestimable at the boundary.
- **Follow-up:** rerun the full hurdle-Poisson IVWC stress (Bayesian-bootstrap NA rate, estimate agreement) with
  the refit in place once the owner's rebuild loads.

<a id="DECISION-v1.1.0-TODO-321c"></a>
### DECISION-v1.1.0-TODO-321c: GLMM case weights: inside or outside the random-effect integral?

- **TODO:** [v1.1.0-TODO-321](release_v1_1_0.md): **Remove the silent R / external-package fallbacks**
- **Context:** Removing the glmmTMB / `ordinal::clmm` weighted-refit fallbacks (2026-12-15) gave the native GLMM kernels
  case weights, in two incompatible ways:
  - **Outside the integral:** each cluster's integrated log-likelihood is multiplied by its weight,
    `w_g * log ∫ Π_i f(y_gi | u) φ(u) du`. Integer weights equal replicating clusters. The new hurdle-Poisson GLMM
    weights (`fast_hurdle_poisson_glmm_cpp`, `row_weights`) do this.
  - **Inside the integral:** each row's density is raised to its weight before integrating,
    `log ∫ Π_i f(y_gi | u)^{w_gi} φ(u) du`. This is what glmmTMB and `clmm` do. The native Poisson GLMM and the
    ordinal CLMM / GLMM kernels did this, to match those packages.
- **Options on the table:** (a) outside the integral everywhere; (b) inside the integral everywhere (package
  convention); (c) leave the kernels inconsistent.
- **Ruling:** (a), 2026-12-15, owner: outside the integral, in every mixed-model kernel that takes case weights.
- **Why:** No reason recorded. (Claude's reasoning: a bootstrap weight means "this cluster appears w times", which is
  replication of the cluster's integrated likelihood, not a power of each row's density.)
- **Rejected:** (b) the glmmTMB / `clmm` convention; (c) leaving them inconsistent.
- **Consequence:** weighted golden tests against glmmTMB / `clmm` no longer apply under non-uniform weights. They are
  replaced by integer-weight-equals-cluster-replication tests; unweighted goldens stay.

<a id="DECISION-v1.1.0-TODO-321b"></a>
### DECISION-v1.1.0-TODO-321b: `InferenceSurvivalStratCoxPHRegr`: keep the C++ fallback from the stratified to an unstratified Cox model (a different model), or report nonestimable?

- **TODO:** [v1.1.0-TODO-321](release_v1_1_0.md): **Remove the silent R / external-package fallbacks**
- **Context:** after the 2026-12-14 removal of the `coxph.fit` rungs, StratCox's fit ladder is entirely C++: prebuilt
  stratified, then per-call stratified, then **unstratified**, then treatment-only. The unstratified rung is not a
  smaller design of the same model; it drops the strata, so the hazard-ratio estimate changes meaning: one common
  baseline instead of one per stratum. In the stress run all 59 former fallback cases were reproduced by the C++
  rungs. How often the unstratified rung is the one that succeeds was not separately counted.
- **Options on the table:**
  - (a) Keep the unstratified rung (as built): an estimate in more cases, but sometimes of a different model, with a
    warning.
  - (b) Remove it: if no stratified fit works, report nonestimable with a reason (consistent with "no fallback to a
    different model", as for KKCondPoissonOneLik).
  - (c) Keep it but record it in the result (`fitted_model` / reason field) so users and diagnostics see which model
    ran.
- **Ruling:** (b) report nonestimable if the stratified fits fail; no fallback to the unstratified model.
  2026-12-14, owner ("report nonestimable if it falls back").
- **Why:** owner's words; consistent with removing silent switches to a different model.
- **Rejected:** (a) keep the unstratified rung; (c) keep it and label the result.
- **Raised:** 2026-12-14 by Claude (v1.1.0-TODO-321 agent's report).

<a id="DECISION-v1.1.0-TODO-321"></a>
### DECISION-v1.1.0-TODO-321: `use_rcpp = FALSE` R-package paths: keep them as explicit reference engines, or remove them like the silent fallbacks?

- **TODO:** [v1.1.0-TODO-321](release_v1_1_0.md): **Remove the silent R / external-package fallbacks**
- **Context:** v1.1.0-TODO-321 removes the fallbacks that run silently when a native fit fails. A separate group is
  the `use_rcpp = FALSE` paths, which the user chooses explicitly:
  - glmmTMB for the KK GLMM and zero-augmented count classes;
  - `MASS::rlm` for the robust regressions;
  - geepack for the KK GEE classes;
  - `ordinal::clmm` / `clm` for the ordinal KK CLMM classes and KKGLMM;
  - `survival::coxph` / `survreg` for the Cox and Weibull classes;
  - glmmTMB for `InferenceContinKKGLMM`.
  They are not silent, but:
  - they can compute a different estimator under the same label (robust "MM" before v1.1.0-TODO-317; glmmTMB's
    Laplace vs EDI's Gauss-Hermite quadrature);
  - most likelihood tests and the score randomization statistic are unavailable on them;
  - they keep R packages in Suggests;
  - several are untested beyond smoke tests.
  On some classes `use_rcpp` already does nothing (`InferenceCountKKHurdlePoissonOneLik`, DECISION-v1.1.0-TODO-318c).
- **Options on the table:**
  - (a) Keep them as explicit reference engines: document per class that they are for cross-checking, may differ
    numerically, and support only Wald; add a parity test per class against the native fit.
  - (b) Remove `use_rcpp` everywhere (deprecate for one release, then delete); the comparisons live in the test suite
    and the benchmark reports, not in the user API.
  - (c) Keep it only where the R package fits exactly the same model (e.g. `survival::coxph` with Breslow ties,
    `MASS::rlm` now that "MM" agrees), and remove it where it is a different model or approximation (glmmTMB Laplace,
    `ordinal::clmm`).
- **Ruling:** (b), stricter: remove `use_rcpp` from every class, with no deprecation period, and remove the R-package
  engines. The packages stay in Suggests only where a golden test compares EDI against them. 2026-12-14, owner ("Remove
  use_rcpp everywhere. Don't deprecate. Remove dependencies. Keep dependencies in suggests only for golden test
  evaluation").
- **Why:** the owner's words; part of removing R dependencies.
- **Rejected:** (a) keep all as reference engines; (c) keep the same-model engines; a one-release deprecation.
- **Consequence:** a breaking API change. Passing `use_rcpp` now errors as an unused argument. NEWS must say so.
- **Raised:** 2026-12-14 by Claude (owner question on fallbacks).

<a id="DECISION-v1.1.0-TODO-320"></a>
### DECISION-v1.1.0-TODO-320: Bayesian-bootstrap weighted refits that fit a different model or engine from the point estimate: fix, document, or refuse?

- **TODO:** [v1.1.0-TODO-320](release_v1_1_0.md): **Bayesian-bootstrap weighted refits should refit the class's own model**
- **Context:** From the 2026-12-14 optimizer audit (`../audits/inference_optimizer_audit.md`, findings 6 and 8):
  - `InferenceOrdinalAdjCatLogitRegr`, `InferenceOrdinalStereotypeLogitRegr` and
    `InferenceOrdinalKKCondAdjCatLogitRegr` refit a proportional-odds `MASS::polr` surrogate on each weighted draw
    (`weighted_ordinal_bootstrap_surrogate_fit`, `globals.R`), not their own model. Cauchit, cloglog and probit use
    polr with the matching link; that one is the same model, and v1.1.0-TODO-202 already plans to move it to native
    kernels.
  - The four zero-augmented count classes and `InferenceCountHurdleNegBin` use glmmTMB for the weighted refit even
    with `use_rcpp = TRUE`.
  - `InferenceCountKKCondPoissonOneLik` uses `stats::optim` BFGS for it.
- **Options on the table:**
  - (a) Give each class a weighted refit of its own model with its own native kernel (extend v1.1.0-TODO-202 to
    adjacent-category, stereotype and KK conditional adjacent-category; add weights to the zero-augmented and
    KKCondPoisson kernels).
  - (b) Keep the surrogates, and document per class that the Bayesian bootstrap resamples a working model.
  - (c) Refuse the Bayesian bootstrap on the three surrogate classes until (a) is done.
- **Recommendation (Claude):** (a), with (b) as the interim documentation. A bootstrap of a different estimator does
  not estimate this estimator's sampling distribution.
- **Raised:** 2026-12-14 by Claude (optimizer audit).
- **Ruling:** (a), 2026-12-15, owner: each class refits its own model under weights with its own native kernel. Add
  a weights argument to `fast_adjacent_category_logit_cpp` and `fast_stereotype_logit_cpp`; the KK class reuses the
  adjacent-category kernel on its expanded data.
- **Why:** No reason recorded. (Claude's recommendation: a bootstrap of a different estimator does not estimate this
  estimator's sampling distribution.)
- **Rejected:** (b) document the working model; (c) refuse the Bayesian bootstrap on the three classes.

<a id="DECISION-v1.1.0-TODO-316a"></a>
### DECISION-v1.1.0-TODO-316a: Descriptive names for each class's own SE: deprecate the generic `se = "class_default"`, or keep a generic request alongside the names?

- **TODO:** [v1.1.0-TODO-316](release_v1_1_0.md): **Name each class's own SE after its estimator.**
- **Context:** naming each own-SE estimator (`"welch"`, `"nid"`, ...) makes requests specific, but a specific name
  is refused on classes without that estimator, so code that runs across classes (`InferenceSuite`, loops, the
  studentized resampling specs) needs one name meaning "this class's own SE". The argument default stays
  `se = "auto"` everywhere; only what it resolves to differs per class, recorded in the result.
- **Options:** (a) add the names and deprecate `"class_default"`; (b) add the names and keep a generic request
  permanently.
- **Recommendation (Claude):** (b), optionally renamed `"own"`.
- **Raised:** 2026-12-12 by Claude in conversation with the owner.
- **Ruling:** (b), 2026-12-12, owner: "add the names, but keep \"class_default\" permanently as the portable request,
  renamed to \"default\"". `se = "default"` is the permanent generic request; `"class_default"` becomes its deprecated
  alias for one release; results print the specific estimator name.
- **Why:** the owner accepted the recommendation (a portable request is needed for code that runs across classes).
- **Rejected:** (a) deprecate the generic request; the name `"own"`.
- **Amended 2026-12-12 (owner):** "use \"model_based\" instead of \"default\"": the permanent generic request is
  `se = "model_based"`; `"class_default"` is its deprecated alias. (Claude noted that on some classes the own SE is
  itself robust or not model-based, e.g. HC2 on `InferenceContinLin`, HC0 on `InferenceIncidRiskDiff`, the Neyman
  SE, the pair jackknife, and that `"classical"` is documented as "the model-based SE".)
- **Amended again 2026-12-12 (owner):** "use \"native\"": the permanent generic request is `se = "native"`;
  `"class_default"` is its deprecated alias. `"model_based"` was dropped because on some classes the own SE is robust
  or design-based, and `"classical"` is already documented as the model-based SE.
- **Revisit if:** none recorded.

<a id="DECISION-v1.1.0-TODO-314"></a>
### DECISION-v1.1.0-TODO-314: Poisson-family `"marginal_mean_diff"`: keep refusing an explicit sandwich `se`, or compute the delta-method sandwich of the g-computation mean difference?

- **TODO:** [v1.1.0-TODO-314](release_v1_1_0.md) (bug fix; follow-up to v1.1.0-TODO-294,
  `hc_sandwich_standard_errors_all_classes.md`).
- **Raised:** 2026-12-12 by Claude (fixing v1.1.0-TODO-314).
- **Context:** an explicit `edi_wald(se = "classical" / HC* / CR*)` under `estimand = "marginal_mean_diff"` returned the
  sandwich of the log-rate coefficient next to the g-computation mean-difference estimate (e.g. estimate 1.730, HC2
  interval [0.362, 1.307]). The fix (2026-12-12) computes the marginal sandwich where the pieces exist in C++
  (`InferenceIncidLogRegr`: `gcomp_logistic_post_fit_cpp()`'s `grad_rd` / `grad_log_rr` into `hc_meat_cpp()`, the
  G-computation classes' path), keeps the coefficient's sandwich where the estimand equals the coefficient
  (Poisson / quasi-Poisson `"marginal_ratio"`, identity-binomial `"marginal_mean_diff"`), and refuses the sandwich types
  for Poisson / quasi-Poisson `"marginal_mean_diff"` (`edi_unsupported_procedure`, reason
  `wald_se_not_supported_for_estimand`, naming `"class_default"` and the jackknife). Table:
  `EDI_UNIFIED_WALD_SANDWICH_ESTIMANDS` (`R/EDI/R/unified_api_family_wald_asymp.R`). For the log link the gradient of
  mean(exp(X1 b)) - mean(exp(X0 b)) is colMeans(mu1 X1) - colMeans(mu0 X0); no C++ function returns it today (the
  class's own marginal SE uses an R numerical gradient, `marginal_estimand_delta_se()`), and computing it in R would
  break the rule that the variance machinery stays in C++.
- **Options:**
  - (a) Keep the refusal (implemented). `se = "auto"` and `"class_default"` (the delta method on the model
    covariance; quasi-Poisson dispersion-scaled) and the jackknife remain; no robust SE for this estimand.
  - (b) Add a small C++ export (e.g. `poisson_marginal_mean_diff_gradient_cpp(X, b, j_treat)`, the analytic gradient)
    and a `wald_glm_marginal_parts()` hook on the two classes, then mark the cell `"delta"` in
    `EDI_UNIFIED_WALD_SANDWICH_ESTIMANDS`. Every HC / CR type then works for this estimand, checked against
    `sandwich::vcovHC` / `vcovCL` with the analytic gradient (the logistic test in
    `test-robust-se-sandwich-marginal-estimand-consistency.R` is the template). Needs one targeted `.cpp` compile;
    an agent could not verify it on the current unity build without a relink.
  - (c) As (b), and also move the classes' own marginal SE (`class_default`) from the R numerical gradient to the
    same C++ gradient (changes its digits slightly, ~1e-9).
- **Recommendation (Claude):** (b): small, and it removes the only remaining hole in the sandwich x estimand grid.
- **Ruling:** compute it, 2026-12-12, owner: "add the kernel". A small C++ kernel returns, from a fitted log-link
  count model, the per-unit predicted means under w = 1 and w = 0, the g-computation mean difference and its gradient
  in the coefficients; the gradient goes to `hc_meat_cpp()` (delta method), as the logistic marginal sandwich does.
  `InferenceCountPoisson` and `InferenceCountQuasiPoisson` then accept the sandwich `se` types for
  `"marginal_mean_diff"` (the refusal is removed); `se = "auto"` is unchanged.
- **Why:** the owner accepted Claude's recommendation (small, follows the logistic pattern, and closes the gap where
  robust SEs work for logistic marginal effects but not count ones; reusable by other log-link count classes).
- **Rejected:** keep the refusal.
- **Revisit if:** none recorded.

<a id="DECISION-v1.1.0-TODO-313b"></a>
### DECISION-v1.1.0-TODO-313b: `edi_wald(information = )`: a hidden no-op where accepted and refused elsewhere; honour it as an opt-in Fisher Wald SE, refuse it, or keep the status quo?

- **TODO:** [v1.1.0-TODO-313](release_v1_1_0.md): **Information-matrix policy and provenance in the registry; code
  queries it, no hardcoded choices.**
- **Raised:** 2026-12-12 by Claude (the agent implementing v1.1.0-TODO-313), at the owner's request (the
  coordinator's note: "find out what `edi_wald(information = "fisher")` actually returns today").
- **Context:** [DECISION-v1.0.6-TODO-215a](COMPLETED_DECISIONS.md#DECISION-v1.0.6-TODO-215a) says the Wald SE,
  p-value and CI always use the observed information, and `compute_standard_error_from_information_matrix()` forces
  it (now through `EDI_INFORMATION_POLICY$wald_se`). But `edi_wald()` still takes `information = "auto" / "fisher" /
  "observed"`, and an explicit value switches the call to the 1.0.x `testing_type = "wald"` path
  (`unified_api_family_wald_asymp.R`, `call_state`). Measured 2026-12-12 on the n = 48 golden fixtures:
  - Before the concurrent change of 2026-12-12 that makes an explicit information keep the class SE
    (`unified_api_family_wald_asymp.R` ~L1082, "an explicit information matrix belongs to the class's own SE"), an
    explicit `"fisher"` or `"observed"` with `se = "auto"` was refused on every class whose "auto" SE is a sandwich
    (the tier-1 / tier-2 classes: `InferenceContinOLS`, `InferenceContinLin`, `InferenceCountPoisson`,
    `InferenceCountNegBin`, `InferenceIncidLogRegr`, `InferenceIncidProbitRegr`, `InferenceIncidLogBinomial`,
    `InferenceIncidBinomialIdentityRiskDiff`, ...): "auto" resolved to HC2 and `wald_information_not_applicable` fired.
    Since that change it is accepted there and the SE is the class SE.
  - On a class that does not offer `"fisher"` (28 of the 40 likelihood classes when measured; 21 since DECISION-v1.1.0-TODO-313a), `information = "fisher"` is refused
    with `wald_information_not_supported`.
  - Where it is accepted, it changes nothing. `compute_se()` returns the class SE for every value (beta 0.1042009 for
    auto / fisher / observed, although the SE from the Fisher information is 0.1043224; cloglog 0.3999835 vs
    0.3960804 from the Fisher information; hurdle NB 0.218935 either way; Poisson 0.1935829; logistic 0.6330493); the
    CI and p-value go through the observed information and equal the `"observed"` ones to all digits (Poisson,
    logistic, log- and identity-binomial, beta, hurdle NB, cloglog). Probit agreed too once
    [DECISION-v1.1.0-TODO-311e](COMPLETED_DECISIONS.md#DECISION-v1.1.0-TODO-311e) put its class SE on the observed
    information (0.3837783 for every value); before 311e, `information = "fisher"` gave the observed-information CI
    (-0.5073, 1.0006) and "auto" the class-SE CI (-0.5056, 0.9988).
  So `information = "fisher"` on `edi_wald()` is either refused or silently returns the observed-information result
  (a hidden no-op), against what its name says.
- **Options:**
  - (a) Honour it as an explicit opt-in: `information = "fisher"` gives the Wald SE, CI and p-value from the expected
    information at the MLE (`compute_se()` too), "auto" / "observed" stay observed. Amends 215a ("always observed"
    becomes "observed by default"); accepted with the class SE only (sandwich SEs keep refusing it). Registry:
    `EDI_INFORMATION_POLICY$wald_*$user_choice = TRUE` with `matrix = "observed"` as the default.
  - (b) Refuse it on `edi_wald()`: the argument resolves to "not_applicable" there and an explicit `"fisher"` or
    `"observed"` is refused with a reason citing 215a (or: accept `"observed"`, the only true value, and refuse
    `"fisher"`). Callers passing it today get an error instead of a no-op.
  - (c) Status quo, documented (the `@param information` text now says the Wald SE never leaves the observed
    information).
- **Recommendation (Claude):** (b) in its "accept observed, refuse fisher" form: it keeps 215a, removes the hidden
  no-op, and breaks nobody who asks for what they get. The registry then states it
  (`EDI_INFORMATION_POLICY$wald_*$user_choice = FALSE`, as now).
- **Ruling:** (a), 2026-12-12, owner: honour `edi_wald(information = )` as an explicit user choice. "auto" and "observed" (the default) use the observed information at the MLE, unchanged; `information = "fisher"` gives the Wald SE, CI and p-value (and `compute_se()`) from the expected information at the MLE, I(theta-hat), on classes whose provenance offers it; on equal-by-theory classes both give the same number and the result says so (313a note); refused on classes with no expected information and with sandwich SEs (the choice applies to the class's own SE). Registry: `EDI_INFORMATION_POLICY` Wald rows become `user_choice = TRUE`, default `"observed"`. Amends [DECISION-v1.0.6-TODO-215a](#DECISION-v1.0.6-TODO-215a): "always observed" becomes "observed by default, Fisher at the MLE on request".
- **Why:** owner: "Isn't this the case where we want the user to choose what they wish?" (where Fisher and observed differ, e.g. beta, cloglog, the choice is meaningful).
- **Rejected:** (b) refuse `"fisher"` (keep 215a's "always"); (c) status quo, documented (the argument would silently return observed on classes where Fisher differs); (d) refuse only where the two differ.


<a id="DECISION-v1.1.0-TODO-313a"></a>
### DECISION-v1.1.0-TODO-313a: Seven classes whose Fisher matrix equals the observed information everywhere do not offer `information = "fisher"` (Poisson and logistic, built the same way, do): offer it, withdraw it from Poisson / logistic, or keep the exception list?

- **TODO:** [v1.1.0-TODO-313](release_v1_1_0.md).
- **Raised:** 2026-12-12 by Claude (the agent implementing v1.1.0-TODO-313).
- **Context:** v1.1.0-TODO-313 derives "fisher is offered" from the provenance: a class offers it when its Fisher hook
  is the expected information, or equals it everywhere by theory. `InferenceCountPoisson` and `InferenceIncidLogRegr`
  (canonical links, Fisher hook = observed hook = X'WX without y) offer it. Seven classes with the same structure do
  not: `InferenceContinOLS`, `InferenceContinLin`, `InferenceContinKKOLSOneLik` (X'X / sigma^2 with sigma^2 plugged
  in), `InferenceIncidKKCondLogitOneLik`, `InferenceIncidKKCondLogitGLMMIVWC`, `InferenceIncidKKCondLogitGLMMOneLik`
  (canonical logit) and `InferenceOrdinalAdjCatLogitRegr` (canonical multinomial). The label test
  (`test-information-provenance-labels.R`) confirms their Fisher hooks equal the numerical observed information at
  both the MLE and a null fit (relative error < 1e-10). To keep results and the class-support table unchanged, the
  registry carries them as `fisher_offer_withheld` with a pointer here.
- **Options:**
  - (a) Offer `"fisher"` on the seven: drop the withheld entries. No number changes (same matrix); "auto" then
    reports `information_source_used = "fisher"` instead of "observed", `information = "fisher"` is accepted instead
    of refused, and the frozen class-support fixture is refreshed for the seven `information` fields.
  - (b) The other way: stop offering `"fisher"` on Poisson and logistic (label their hooks observed-only). No number
    changes; `information = "fisher"` on those two becomes an error (breaking).
  - (c) Keep the withheld list as an explicit, documented exception.
- **Recommendation (Claude):** (a): it is the rule the owner asked for (offer "fisher" exactly when the matrix is the
  expected information), with no numerical change.
- **Ruling:** (a), 2026-12-12, owner: offer both `"fisher"` and `"observed"` on the seven classes (drop the `fisher_offer_withheld` entries); no new value such as `"fisher_and_observed"`, and neither value is refused. Results and `get_summary()` (and the resolved spec) say when the two matrices are equal by theory for the class, so a user can see the choice did not matter.
- **Why:** owner asked whether to offer two equal options, refuse one, or add a combined value; accepted Claude's reasoning: refusing either refuses a request that is exactly met, breaks code that loops over classes, and is inconsistent with Poisson / logistic; the equality belongs in what the result reports, not in the argument vocabulary.
- **Rejected:** (b) withdraw `"fisher"` from Poisson / logistic; (c) keep the withheld list; a combined `"fisher_and_observed"` value with both `"fisher"` and `"observed"` refused (owner's suggestion, discussed).


<a id="DECISION-v1.1.0-TODO-311h"></a>
### DECISION-v1.1.0-TODO-311h: log- / identity-binomial likelihood CIs return a non-root endpoint when the search meets a failed null refit; fix the inversion now, or accept?

- **TODO:** [v1.1.0-TODO-311](release_v1_1_0.md) (found while implementing
  [DECISION-v1.1.0-TODO-311g](COMPLETED_DECISIONS.md#DECISION-v1.1.0-TODO-311g)).
- **Raised:** 2026-12-12 by Claude (the agent implementing 311g).
- **Context:** `edi_invert_test_pval_confidence_interval()` (`inference_ext_ci_inversion.R`) seeds
  `pval_invert_ci_cpp()` with the class's Wald interval and SE. 311g changed that SE (observed information), so the
  search visits different deltas. On the n = 48 golden incidence fixture, `InferenceIncidBinomialIdentityRiskDiff`'s
  score CI upper search evaluates delta = 0.508539, where the null refit fails (p = NA, fresh object too:
  "the null-restricted refit at delta = 0.508539 failed"), and `pval_invert_ci_cpp()` then returns its bracket end
  0.6440351 as the endpoint, although p(0.644) = 5e-7; the true root is 0.3797984 (p 0.04999979; the old SE's seeds
  never visited 0.5085). The score CI with `information = "auto"` / `"observed"` and the Bartlett-approx CI give
  0.6440351. `InferenceIncidLogBinomial`'s score / gradient / Bartlett CIs on the same fixture end at 1.100625 (was
  1.144048 before 311g): both are non-roots (p = 0.0010 and 0.0006), so that class already returned a non-root
  there before 311g, likely the exp(X b) <= 1 feasibility edge of the search.
  Golden (A/B in one process, old vs new class SE): 16 verb cases end at those values; 311g added no
  `accepted_golden_exceptions.csv` rows for them. Seven of their legacy ids already have 311b rows, so the gate still
  accepts those: e55df4061b2ee148, 6d5756aaf799643b, 0aa81765d31c70cf, f22a216ff1b994be, f83ac60e789ae3fc,
  2f7d4c51f546523a, d5b8c906fa3acb64. The rest fail the gate: 31ed7a371c753f4e, be60548d56e69b02 (identity);
  bb4fe81f2fbf7833, d5922964e731d033, 076dd26c38eed70b, c26e8888aeabd451, 45ddb9d9086685a6, f5c04276f1e4fe60,
  ac0430bfa5dab89a, 6a7beb13c072877e, 474e1bbe146318fe, fb6bf78f9babc324 (log).
- **Options:**
  - (a) Fix the inversion: when a delta in the bracket gives NA, `pval_invert_ci_cpp()` shrinks toward the estimate
    (or bisects the finite side) instead of returning the bracket end, and an endpoint whose p is not within the
    tolerance of alpha is returned NA with a reason; investigate the identity null-refit failure at 0.5085 and the
    log-binomial feasibility edge. C++ change; result-moving wherever a non-root endpoint is returned today.
  - (b) Accept the current values as golden exceptions (they are wrong endpoints) and file the fix for later.
- **Recommendation (Claude):** (a); a CI endpoint with p = 5e-7 is a wrong answer, and the same defect already
  affects the log-binomial class without 311g.
- **Ruling:** (a), 2026-12-12, owner: fix the CI inversion's NA handling in C++ (`pval_invert_ci_cpp()`): an NA p-value inside the bracket must not end the search at the bracket end; the search keeps looking for a true root, and an endpoint is returned only where the p-value crosses alpha (otherwise NA with a reason).
- **Why:** No reason recorded (owner: "fix the CI inversion's NA handling in C++").
- **Rejected:** (b) accept the wrong endpoints as golden exceptions.


- **Addendum (2026-12-13, owner):** the crossing check uses a tight tolerance for deterministic p-values and the loose one (p within alpha/2 of alpha) only for Monte Carlo p-values (approximate and Monte Carlo Bartlett, any resampled p-value), because the loose band was chosen for the Monte Carlo jitter of the approximate-Bartlett p-value.
<a id="DECISION-v1.1.0-TODO-311g"></a>
### DECISION-v1.1.0-TODO-311g: `InferenceIncidLogBinomial` and `InferenceIncidBinomialIdentityRiskDiff`: the class Wald SE is the IRLS expected information; make it the observed information, as 311e did for probit?

- **TODO:** [v1.1.0-TODO-311](release_v1_1_0.md). Follows [DECISION-v1.1.0-TODO-311e](#DECISION-v1.1.0-TODO-311e) and [DECISION-v1.1.0-TODO-313b](#DECISION-v1.1.0-TODO-313b).
- **Raised:** 2026-12-12 by Claude (the agent implementing 313b found it; a code comment had recorded it as a deliberate "as glm() reports" exception).
- **Context:** after 313b, `edi_wald()` with "auto" / "observed" should use the observed information at the MLE (DECISION-v1.0.6-TODO-215a as amended), but on these two classes the class SE comes from the IRLS expected information: golden fixture 0.26632 vs observed 0.25546 (log-binomial), 0.13369 vs 0.13550 (identity). So "observed" returned the expected SE, and "fisher" the same number.
- **Options:** (a) class Wald SE from the observed information (C++), "fisher" gives the expected; (b) keep the documented exception.
- **Recommendation (Claude):** (a), for consistency with 215a / 311e.
- **Ruling:** (a), 2026-12-12, owner: the class Wald SE (`compute_se(edi_wald())`, Wald CI and p-value under "auto" / "observed") of both classes uses the observed information at the MLE, computed in C++; `information = "fisher"` gives the expected (IRLS) information via 313b; the KKT / boundary rules for these classes are unchanged.
- **Why:** No reason recorded (owner: "yes" to Claude's recommendation).
- **Rejected:** (b) keep the "as glm() reports" exception.

<a id="DECISION-v1.1.0-TODO-311f"></a>
### DECISION-v1.1.0-TODO-311f: `InferenceIncidProbitRegr` `edi_wald(se = "classical")`: keep `summary(glm())`'s expected-information SE, or follow the class SE onto the observed information?

- **TODO:** [v1.1.0-TODO-311](release_v1_1_0.md) (a consequence of the ruling of
  [DECISION-v1.1.0-TODO-311e](COMPLETED_DECISIONS.md#DECISION-v1.1.0-TODO-311e)); touches the `se` vocabulary of
  v1.1.0-TODO-294 (`hc_sandwich_standard_errors_all_classes.md`).
- **Raised:** 2026-12-12 by Claude (diagnosing 15 failures in `test-robust-se-df-parity-glm.R`).
- **Context:** `?edi_wald` defines `"classical"` as `summary(glm())`'s dispersion-scaled inverse information and says
  "pass `se = "classical"` for those numbers". The probit hook `wald_glm_parts()` (`R/EDI/R/inference_incidence_probit.R`
  ~L269) passes `classical_variance = edi_wald_glm_class_variance(private)`, i.e. the class's own SE squared. Since 311e
  (a) (C++ `fast_probit_regression_with_var_cpp()`, uncommitted, live in the owner's 2026-12-12 build) that SE inverts
  the observed information, so probit `"classical"` no longer reproduces `glm()`. 311e's option text did say it
  "moves ... the sandwich 'classical' type", but the docs and `test-robust-se-df-parity-glm.R` still promise glm's.
  On the test fixtures, EDI classical vs `summary(glm(binomial("probit")))` SE: unit 0.344591 vs 0.344499 (+0.03%),
  cluster 0.359300 vs 0.358499 (+0.22%), pair 0.466645 vs 0.460032 (+1.44%); p-values 0.02050 vs 0.02047, 0.1395 vs
  0.1386, 0.01534 vs 0.01393. All 15 failures are these three cells x (SE, statistic, p, CI lower, CI upper); every
  HC / CR cell still matches. The fit's `sandwich_parts$bread` is still the expected information and its treatment
  entry gives glm's SE exactly (0.3444992, 0.3584992, 0.4600319).
- **Options:**
  - (a) `"classical"` stays `summary(glm())` on probit: drop the `classical_variance` argument in probit's
    `wald_glm_parts()` (one line; the engine then uses the bread, the expected information). Goldens and docs
    unchanged. Probit's `"classical"` then differs from its `"class_default"` (observed) by the amounts above, as
    `InferenceIncidModifiedPoisson`'s already does; `test-robust-se-tier2-class-default-unchanged.R` (which now
    compares probit `"classical"` to `"class_default"`) goes back to the golden, and the registry's
    `robust_se_current = "classical"` for probit needs a note (the class SE is model-based on the observed information).
  - (b) `"classical"` follows the class SE (observed information) on probit, as now: regenerate the probit
    `"classical"` rows of `fixtures/robust_se_df_goldens_glm.R` with an observed-information reference (generator
    `R/package_tests/robust_se_df_goldens/generate_robust_se_df_goldens_glm.R`), and say in `?edi_wald` / NEWS that on
    non-canonical links (probit) `"classical"` is the inverse observed information, not `summary(glm())`.
  - (c) Add a separate value (e.g. `"model_observed"`) and keep `"classical"` = glm everywhere (more vocabulary).
- **Recommendation (Claude):** (a). `"classical"` is the package's "reproduce `summary(glm())`" switch; the observed-
  information SE stays available as `"class_default"`, which is what the Wald CI and p-value of the class use.
- **Ruling:** (a), extended by the owner to all three classes: `se = "classical"` stays `summary(glm())`'s expected-information SE on `InferenceIncidProbitRegr`, `InferenceIncidLogBinomial` and `InferenceIncidBinomialIdentityRiskDiff`, independent of the class SE (which is the observed information after DECISION-v1.1.0-TODO-311e / -311g), 2026-12-12, owner.
- **Why:** No reason recorded (owner: keep it as `summary(glm())`'s expected SE, for probit, log-binomial and identity-binomial).
- **Rejected:** (b) "classical" follows the class SE; (c) a separate value such as "model_observed".


<a id="DECISION-v1.1.0-TODO-311e"></a>
### DECISION-v1.1.0-TODO-311e: `InferenceIncidProbitRegr`: after 311d, `compute_se(edi_wald())` and the Wald CI / p-value use different SEs; which should give way?

- **TODO:** [v1.1.0-TODO-311](release_v1_1_0.md) (follow-up to the ruling of
  [DECISION-v1.1.0-TODO-311d](COMPLETED_DECISIONS.md#DECISION-v1.1.0-TODO-311d)).
- **Raised:** 2026-12-11 by Claude (the agent implementing 311a-d).
- **Context:** 311d made the probit spec's `observed_information` hook the true observed Hessian. The Wald CI and
  p-value read that hook (`compute_standard_error_from_information_matrix()`, observed by v1.0.6-TODO-156), so they
  moved. But `compute_se(procedure = edi_wald())` returns the class's own SE (`cached_values$s_beta_hat_T`, from
  `fast_probit_regression_with_var_cpp()`'s `fisher_information`, the expected information X'WX, glm()'s
  convention), which did not move. On the n = 48 golden fixture: `compute_se()` 0.38468; the SE behind the Wald CI
  0.38378 (CI (-0.5073, 1.0006) -> (-0.5056, 0.9988)). Before 311d both were 0.38468. The same split already exists
  in principle wherever a class's own SE is the expected information and its spec has a separate observed hook;
  `tests/testthat/test-robust-se-tier2-class-default-unchanged.R` now sees the probit Wald CI / p move but the SE
  not (its probit CI / p-value rows were exempted with a pointer here).
- **Options:**
  - (a) Make the class SE observed too: `fast_probit_regression_with_var_cpp()` inverts the observed information
    for `ssq_b_2` (C++), so `compute_se()`, the Wald CI and p-value agree on the observed information (the
    v1.0.6-TODO-156 rule). Moves `compute_se()` for probit (~0.2% here) and the sandwich "classical" type.
  - (b) Keep the class SE on the expected information (glm()'s convention, as InferenceIncidLogRegr and the binomial
    classes) and have the probit Wald CI / p-value use it as well (the spec's observed hook then feeds only
    `edi_asymp(test = "score", information = "observed")`); the Wald CI / p-value return to their 1.0.x values.
  - (c) Leave the split and document it.
- **Recommendation (Claude):** (a) if the observed-information Wald rule of v1.0.6-TODO-156 is meant to cover probit;
  otherwise (b). Not (c): the reported SE should be the one behind the interval.
- **Ruling:** (a), 2026-12-12, owner: probit's reported Wald SE (`compute_se(edi_wald())`, the class SE from the fit) becomes the observed-information SE too, computed in C++, so every Wald quantity on probit agrees and follows v1.0.6-TODO-156.
- **Why:** No reason recorded (Claude's and the agent's recommendation).
- **Rejected:** (b) put the Wald CI / p-value back on the expected SE; (c) document the split.
- **Addendum (2026-12-12, owner):** yes to both follow-ups the implementing agent reported: (1) the probit weighted
  refit (`fast_probit_regression_weighted_cpp`, behind the Bayesian / weighted bootstrap and its studentized /
  bootstrap-t SE) uses the weighted observed information (new C++ field, helper shared with the unweighted kernel);
  (2) the Python `edi_kernels.fast_probit_regression` computes `vcov` / `ssq_b_2` from the observed information so it
  matches R again.


<a id="DECISION-v1.1.0-TODO-311d"></a>
### DECISION-v1.1.0-TODO-311d: `InferenceIncidProbitRegr`: its "observed" information is the expected information; make it the true observed Hessian?

- **TODO:** [v1.1.0-TODO-311](release_v1_1_0.md) (audit of every likelihood class's score-test information; follow-up
  to [DECISION-v1.1.0-TODO-306](COMPLETED_DECISIONS.md#DECISION-v1.1.0-TODO-306)). Full table and method:
  `../new_feature_plans/v1_1_0/score_test_information_audit.md`.
- **Raised:** 2026-12-11 by Claude (the TODO-311 audit agent).
- **Context:** the score test is fine: `supports_fisher_information()` is TRUE and the spec's `fisher_information` is
  the expected information X'WX, W = phi^2 / (Phi(1 - Phi)) (`get_probit_regression_hessian_cpp(X, b)`, which takes no
  y). But the spec's `observed_information` hook returns the same matrix (`inference_incidence_probit.R` ~L243), so the
  Wald SE, which v1.0.6-TODO-156 puts on the observed information, uses the expected one, and
  `edi_asymp(test = "score", information = "observed")` silently gives the Fisher result. On the n = 48 golden fixture
  the true observed Hessian (numDeriv) differs from it by 3.9% (score statistic 0.4133 vs 0.4165). Null size (n = 50,
  300 draws): score 0.047, LR 0.050, Wald 0.050; the label, not calibration, is the problem.
- **Options:**
  - (a) Give the hook the true observed information (analytic probit Hessian with y, in C++ or R). Wald SEs and
    `information = "observed"` results move slightly (NEWS, golden refresh); the default score test does not move.
  - (b) Keep the expected matrix and document that probit's "observed" information is the expected information (and
    that its Wald SE is the Fisher-scoring SE, as in `glm()`).
- **Recommendation (Claude):** (a), for consistency with v1.0.6-TODO-156; small result change.
- **Ruling:** (a) Give the hook the true observed information, computed in C++ (owner rule 2026-12-02: numerical machinery in C++)., 2026-12-11, owner.
- **Why:** No reason recorded.
- **Rejected:** (b) keep the expected matrix and document it.

<a id="DECISION-v1.1.0-TODO-311c"></a>
### DECISION-v1.1.0-TODO-311c: Weibull AFT classes: the score test over-rejects on the observed information; derive an expected information, or document and steer to LR?

- **TODO:** [v1.1.0-TODO-311](release_v1_1_0.md) (audit of every likelihood class's score-test information; follow-up
  to [DECISION-v1.1.0-TODO-306](COMPLETED_DECISIONS.md#DECISION-v1.1.0-TODO-306)). Full table and method:
  `../new_feature_plans/v1_1_0/score_test_information_audit.md`.
- **Raised:** 2026-12-11 by Claude (the TODO-311 audit agent).
- **Context:** `InferenceSurvivalWeibullRegr`, `InferenceSurvivalGLMMWeibullFrailtyNormalOneLik` and
  `InferenceSurvivalGLMMWeibullFrailtyLoggammaOneLik` offer only the observed information (Hessian of the censored
  log-likelihood). Null size, n = 50, about 20% censoring, 300 draws (MC SE 0.013): Weibull score 0.127 vs LR 0.080,
  Wald 0.090; normal frailty score 0.083 vs LR 0.053; log-gamma frailty score 0.087 vs LR 0.073. Under right censoring
  the expected information depends on the censoring distribution, so there is no closed form like 306's; the usual
  choice is the expected information given the observed censoring times (Type-I-censoring Fisher information, an
  incomplete-gamma expression per subject) or a parametric-bootstrap calibrated score test.
- **Options:**
  - (a) Derive and export the conditional-on-censoring-time expected information for the Weibull AFT (C++), make it
    the score test's "auto" information and offer `"fisher"`; frailty classes follow if it carries over (it may not:
    the frailty integral makes it harder). Result-moving; needs its own size check.
  - (b) No change to the information; document the small-sample over-rejection of the score test on these classes and
    point to LR (or `lik_ratio_bartlett_approx`).
  - (c) (b) now, (a) as a later TODO.
- **Recommendation (Claude):** (c).
- **Ruling:** (c) Document now (roxygen / NEWS: score test over-rejects at small n on these three classes; use LR or `lik_ratio_bartlett_approx`); derive the conditional-on-censoring expected information later, filed as [v1.4.0-TODO-23](release_v1_4_0.md)., 2026-12-11, owner.
- **Why:** No reason recorded.
- **Rejected:** (a) derive it now; (b) document only, with no later TODO.

<a id="DECISION-v1.1.0-TODO-311b"></a>
### DECISION-v1.1.0-TODO-311b: `InferenceIncidLogBinomial` (and identity-binomial): score test on the closed-form expected (Fisher) information instead of the observed?

- **TODO:** [v1.1.0-TODO-311](release_v1_1_0.md) (audit of every likelihood class's score-test information; follow-up
  to [DECISION-v1.1.0-TODO-306](COMPLETED_DECISIONS.md#DECISION-v1.1.0-TODO-306)). Full table and method:
  `../new_feature_plans/v1_1_0/score_test_information_audit.md`.
- **Raised:** 2026-12-11 by Claude (the TODO-311 audit agent).
- **Context:** both classes offer only the observed information (finite-difference Hessian of the log-likelihood,
  `get_log_binomial_regression_hessian_cpp` / `get_identity_binomial_regression_hessian_cpp`; at a boundary null fit
  the KKT information instead). Neither is mislabelled, so this is not a plain 306 instance, but the expected
  information has a closed form, X'WX with W = (dmu/deta)^2 / (mu(1 - mu)): mu / (1 - mu) for the log link,
  1 / (mu(1 - mu)) for the identity link. Null size (n = 50, 300 draws, same draws for each column):
  log-binomial score 0.084 (interior null fits 0.100) vs closed-form expected 0.035 (interior, 201 of 299), LR 0.043,
  Wald 0.053; identity-binomial score 0.060 (interior 0.068) vs expected 0.045 (222 of 298), LR 0.054.
- **Options:**
  - (a) Add the closed-form expected information in R (from the fit's b; no C++ change), make it the score test's
    "auto" information on interior fits (`supports_fisher_information()` TRUE, `"fisher"` in the registry), keep the
    KKT information at boundary fits, Wald SE untouched. Score p-values / score CIs move (NEWS, golden refresh).
  - (b) (a) for the log link only (where the over-rejection is clear).
  - (c) Keep the observed information; document.
- **Recommendation (Claude):** (a); the boundary rule (what "expected" means at a KKT fit) needs a sentence in the
  ruling.
- **Ruling:** (a) for both links. Closed form X'WX, W = (dmu/deta)^2 / (mu(1 - mu)), computed in C++ (owner rule 2026-12-02: numerical machinery in C++, which supersedes the option's "in R"). Boundary rule (Claude's default, owner to override): at a boundary (KKT) null fit the KKT information stays, as now; the expected information is used on interior fits only., 2026-12-11, owner.
- **Why:** No reason recorded.
- **Rejected:** (b) log link only; (c) keep the observed information.

<a id="DECISION-v1.1.0-TODO-311a"></a>
### DECISION-v1.1.0-TODO-311a: `InferenceCountHurdleNegBin`: score test on the expected information of the truncated-NB count part instead of the observed?

- **TODO:** [v1.1.0-TODO-311](release_v1_1_0.md) (audit of every likelihood class's score-test information; follow-up
  to [DECISION-v1.1.0-TODO-306](COMPLETED_DECISIONS.md#DECISION-v1.1.0-TODO-306)). Full table and method:
  `../new_feature_plans/v1_1_0/score_test_information_audit.md`.
- **Raised:** 2026-12-11 by Claude (the TODO-311 audit agent).
- **Context:** the score test is on the zero-truncated NB count part; "auto" resolves to the observed information
  (C++ `fun.hessian()`, `fast_hurdle_negbin.cpp` ~L744-759, whose `fisher_information` field is the same observed
  matrix: a latent mislabel, unused because the class does not offer `"fisher"`). Null size, n = 50, NB(size 2)
  counts, 300 draws: score **0.135**, LR 0.071, Wald 0.083. On the same draws, the score statistic with the exact
  expected information of the truncated NB (per subject, enumerated over y until the tail is below 1e-10, at the
  null fit) rejects **0.054**. Not a plain 306 instance (no expected information exists in the code yet).
- **Options:**
  - (a) Export the truncated-NB expected information from C++ (a new `expected_information` field, computed by the
    same enumeration or the trigamma-series closed form), have the spec's `fisher_information` return it, offer
    `"fisher"` and make it "auto"; Wald SE unchanged. Result-moving (NEWS, golden refresh); C++ change with a targeted
    compile. `InferenceCountHurdlePoisson` (score size 0.047) needs nothing.
  - (b) Same in R (enumeration from the fit; slower, about n x 30 small Hessian calls).
  - (c) Keep the observed information; document the over-rejection.
- **Recommendation (Claude):** (a), same rule as DECISION-v1.0.6-TODO-215a and 306.
- **Ruling:** (a) Export the zero-truncated NB expected information from C++, have the spec's `fisher_information` return it (fixing the field that held the observed matrix), offer `"fisher"` and make it the default; Wald SE unchanged., 2026-12-11, owner.
- **Why:** No reason recorded.
- **Rejected:** (b) the same in R; (c) keep the observed information and document.

<a id="DECISION-v1.1.0-TODO-307"></a>
### DECISION-v1.1.0-TODO-307: `InferenceSurvivalKMDiff` native test: fix the doc only, or make the native p-value dual to the native CI at every alpha?

- **TODO:** [v1.1.0-TODO-307](release_v1_1_0.md) (KMDiff native p-value dual only at alpha = 0.05).
- **Raised:** 2026-12-07 by Claude (investigation after the Phase 4 independent review).
- **Context:** the native CI is MOVER over each arm's Brookmeyer–Crowley median interval at level 1 − alpha; the native
  p-value is a z test with an SE fixed from the 95% MOVER half-widths. So p at the CI bounds is 0.05 at alpha = 0.05
  but 0.58 / 0.74 at alpha = 0.10 on the survival fixture (~24 per arm). Same code in 1.0.x.
- **Options:**
  - (a) Doc only: state that the p-value is anchored at 95% and is not the inverse of the CI at other levels. No
    result moves.
  - (b) Make it dual: p(delta) = the alpha at which a MOVER bound equals delta (bisection over alpha with
    `km_median_arm_bounds`). p-values move; slower (several survfit calls per p-value); p is a step function of delta
    on sparse tails.
  - (c) Make the CI follow the p-value (fixed 95% SE, per-side z bounds at any alpha): the CI at alpha ≠ 0.05 moves;
    drops Brookmeyer–Crowley's level-specific limits.
- **Recommendation (Claude):** (a) now; (b) only if a calibration check shows the anchored p-value is off at other
  levels in practice.

**Ruling.** (a) doc only, 2026-12-11, owner ("fix the docs only"). No result moves.

**Why:** No reason recorded.

**Rejected:** (b) dual p-value by inverting MOVER over alpha; (c) CI from the fixed 95% SE.

<a id="DECISION-v1.1.0-TODO-306"></a>
### DECISION-v1.1.0-TODO-306: `InferencePropBetaRegr` (and ZOIB) score test: expected (Fisher) information as the default, or keep the observed?

- **TODO:** [v1.1.0-TODO-306](release_v1_1_0.md) (beta-regression score test over-rejects).
- **Raised:** 2026-12-07 by Claude (investigation after the Phase 4 independent review); reopens the choice
  v1.0.7-TODO-59 left as "a later, result-moving change".
- **Context:** the C++ fit returns the observed Hessian as `fisher_information`, so the score test uses observed
  information at the null fit. On the n = 48 fixture S = 69.97 (p 6e-17) vs 18.39 with the expected information
  (p 1.8e-5) and LR 23.45. Null size at 0.05 (n = 48): observed-information score 0.069 (the verb over design draws
  0.087), expected-information score 0.043, LR 0.052, Wald 0.059. DECISION-v1.0.6-TODO-215a made "fisher" the
  score-test default package-wide because it calibrates better; this class never got it. The expected information is
  already computed in C++ (`BetaRegression::expected_hessian()`), used only for convergence.
- **Options:**
  - (a) Export the expected information as a new field (Wald SE / `vcov` unchanged), make it the score test's "auto"
    information, and offer `information = "fisher"` in the registry; same for `InferencePropZeroOneInflatedBetaRegr`
    if it shows the same effect. Score p-values and CIs move (NEWS, golden refresh); C++ change with a targeted compile.
  - (b) Keep the observed information; document the over-rejection.
- **Recommendation (Claude):** (a); it matches DECISION-v1.0.6-TODO-215a and the size evidence.

**Ruling.** (a), 2026-12-11, owner ("use Fisher information for the PropBetaRegr score test"): the score test's "auto"
information is the expected (Fisher) information, exported from the C++ fit as a new field; the Wald SE / `vcov` stay
on the observed information; `information = "fisher"` offered in the registry; `InferencePropZeroOneInflatedBetaRegr`
checked for the same effect and treated the same way if it shows it.

**Why:** No reason recorded beyond accepting the recommendation (matches DECISION-v1.0.6-TODO-215a; size evidence).

**Rejected:** (b) keep the observed information.

<a id="DECISION-v1.1.0-TODO-304"></a>
### DECISION-v1.1.0-TODO-304: KK mixed models: randomization draws fall back to glmmTMB (~1 s each) when the C++ fit fails; keep, or C++-only in draws?

- TODO: [v1.1.0-TODO-304](release_v1_1_0.md) (Randomization test takes minutes per call for KK GLMM and Weibull-frailty
  classes on small matched designs). Same question as
  [DECISION-v1.1.0-TODO-302](#DECISION-v1.1.0-TODO-302) for KK GEE / geepack; one ruling can cover both.
- Raised 2026-12-06 by Claude, from profiling the reproduction.
- Context: `InferenceContinKKGLMM`, hetero_arm / KK14 / n = 10 / rep 2 (seed 929547078), `~.`: the rand p-value
  (r = 501 draws) takes 525 s or more. 98% of the time is `glmmTMB::glmmTMB`, reached from `shared_rcpp()`
  (`R/EDI/R/inference_continuous_KK_glmm.R:383-388`) when `fast_gaussian_lmm_cpp` does not converge, then retried
  over `glmm_predictors_df_candidates()` / `fit_with_hardened_qr_column_dropping()`. The observed data have 1 matched
  pair and 8 reservoir subjects; with 7 fixed effects on 10 observations the C++ fit converges there (32 iterations),
  but each KK14 draw rebuilds the matching, the C++ fit fails on most draws, and glmmTMB runs at ~1 s per draw and
  failed to converge on 116 of 124 fits seen. The other slow classes (Weibull frailty, ordinal KK CLMM family, KK
  GLMM count / ordinal; v1.1.0-TODO-304) are assumed to follow the same path; to confirm per class.
- Options:
  - (a) In resampling refits, use the C++ fit only; a draw whose C++ fit fails is a degenerate draw (NA), handled
    by the existing degenerate-draw machinery. The observed-data fit keeps its glmmTMB fallback. Also: return NA
    with a reason when fewer than a set share of draws is usable, since a p-value from the few draws that fit is
    conditioned on fit success.
  - (b) Keep the fallback in draws but make it one glmmTMB attempt (no candidate loop) and warm-start it from the
    observed fit. Cuts the cost by the loop factor only; still ~1 s per failing draw.
  - (c) Keep as is; the stress campaign excludes these cells (n = 10 matched designs) or gives them few reps.
- Evidence still to collect (cheap): share of draws that reach glmmTMB per class, and how often glmmTMB succeeds where
  the C++ fit failed (if rarely, (a) changes almost no p-value).
- Recommendation (Claude): (a), ruled together with DECISION-v1.1.0-TODO-302 (a) as one policy: "resampling refits are
  C++-only; a failed fit is a degenerate draw". Changes p-values only where draws were rescued by the R fallback.
- **Ruling:** remove the R-package fallbacks, 2026-12-06, owner. Wherever EDI's own C++ fit runs first, a C++
  failure returns NA with a nonestimable reason; geepack / glmmTMB are no longer tried, on the observed data or in
  any resampling draw. Broader than every listed option ((a) kept the fallback for the observed-data fit; (c) of
  DECISION-v1.1.0-TODO-302 is the closest). An exception to the 1.x default rule: results change wherever a
  fallback used to rescue a fit; NEWS says so.
- **Why:** owner: "i think these fallbacks are a terrible idea. geepack and glmmTMB are not stable software".
- **Rejected:** the options as listed (fallback kept for the observed fit, bounded, or forked).
- **Follow-up:** sites where glmmTMB is the only engine (weighted bootstrap for hurdle / zero-augmented / KK
  conditional Poisson; `use_rcpp = FALSE` paths) are not fallbacks; DECISION-v1.1.0-TODO-302b asks what to do with them.

<a id="DECISION-v1.1.0-TODO-302b"></a>
### DECISION-v1.1.0-TODO-302b: glmmTMB / geepack as the only engine: port to C++, refuse, or keep?

- TODO: [v1.1.0-TODO-302](release_v1_1_0.md). Raised 2026-12-06 by Claude, after the ruling removing the fallbacks
  ([DECISION-v1.1.0-TODO-302](COMPLETED_DECISIONS.md#DECISION-v1.1.0-TODO-302)).
- Context: these call sites have no C++ path, so they are not fallbacks and the ruling does not cover them:
  - `InferenceCountHurdleNegBin$compute_estimate_with_bootstrap_weights` (`inference_count_hurdle.R:533`): weighted
    (Bayesian / weighted) bootstrap fits are glmmTMB only.
  - zero-augmented Poisson (`inference_count_zero_augmented_poisson_abstract.R:200`, weighted bootstrap; `:1043`,
    `:1576`, the non-C++ branch).
  - `InferenceCountKKCondPoisson*` weighted fits (`inference_count_KK_cond_poisson.R:677`, glmmTMB when weights are given).
  - KK GEE / KK GLMM paths taken when `use_rcpp = FALSE` (`inference_mixin_kk_gee_shared.R:718`,
    `inference_mixin_kk_glmm_shared.R:280`).
- Options:
  - (a) Port each to C++ (weighted hurdle / zero-augmented / conditional-Poisson likelihoods), then drop glmmTMB and
    geepack from Imports. Most work; removes the dependencies.
  - (b) Refuse those procedures (weighted bootstrap on these classes) with `edi_unsupported_procedure` until ported.
  - (c) Keep glmmTMB / geepack for these sites only; they are not fallbacks.
- Recommendation (Claude): (b) now, (a) as a follow-up TODO; consistent with the ruling, and the stress pilot already
  showed the hurdle class's glmmTMB fits taking up to ~65 min.
- **Ruling:** (c), 2026-12-06, owner. Keep geepack and glmmTMB in Suggests and keep these sites: they are the only
  engine for the weighted (bootstrap) refits of the hurdle, zero-augmented Poisson and KK conditional-Poisson
  classes and for `use_rcpp = FALSE`, and the tests use them as an independent reference
  (`test-glmm-cpp-equivalence.R`, the `validation-evidence` vignette). Only the fallbacks after a C++ failure go
  (DECISION-v1.1.0-TODO-302 / DECISION-v1.1.0-TODO-304).
- **Why:** owner: keep them "as we need" the sole-engine paths and the tests that use them as a reference.
- **Rejected:** (a) port each to C++ and drop the packages; (b) refuse those procedures.
- **Revisit if:** a C++ weighted likelihood lands for one of these classes; that site can then drop glmmTMB.

<a id="DECISION-v1.1.0-TODO-302"></a>
### DECISION-v1.1.0-TODO-302: KK GEE: geepack fallback hangs on near-separated randomization draws; how to stop it reaching geepack?

- TODO: [v1.1.0-TODO-302](release_v1_1_0.md) (KK GEE classes hang on sparse matched data).
- Raised 2026-12-06 by Claude, while fixing the TODO.
- Context: every KK GEE fit tries EDI's C++ GEE first; when it does not converge, `fit_gee_on_data()` /
  `fit_weighted_gee_on_data()` (`R/EDI/R/inference_mixin_kk_gee_shared.R`) fall back to `geepack::geeglm`.
  geepack 1.3.13 can loop forever inside its compiled solver: on the captured data its iterations run away
  (intercept -6.9 at iteration 6, -65.5 at 10) and from about iteration 11 it never returns, with `maxit = 25` too
  (only `maxit <= 10` returns). R cannot interrupt it, so the whole R process hangs.
  - Fixed already (no decision needed): a response with one value (incidence with no events, the stress cell
    rare_events_02 / KK14 / n = 30) now skips geepack and returns NA; those calls used to hang, so no earlier result
    changes. Test: `test-kk-gee-constant-response-skips-geepack.R`.
  - Open: `InferenceCountPoissonKKGEE`, overdispersed / KK14 / n = 30 / rep 2 (seed 390024289), hangs inside a
    randomization draw: under one permuted assignment the control arm has 1 nonzero count of 13 (sum 2) against 52
    in the treated arm; with 5 covariates, the C++ fit stops unconverged at moderate coefficients (intercept -1.06,
    not diverging), then geepack hangs. So "skip when the C++ fit diverged" would not catch it.
- Options:
  - (a) Skip the geepack fallback inside resampling refits (randomization, bootstrap, jackknife draws); a draw whose
    C++ fit fails is a degenerate draw (NA, counted by the existing degenerate-draw machinery). Keep the fallback
    for the fit on the observed data. Changes a p-value only where some draws used to be rescued by geepack.
  - (b) Call geepack with `control = geese.control(maxit = 10)`. Returns on this case, but nothing proves the hang
    cannot start earlier on other data, and it changes any fit that needed 11-25 iterations.
  - (c) Drop the geepack fallback everywhere (C++ only). Simplest and hang-proof; changes every result where the
    C++ fit fails and geepack used to succeed, observed fit included.
  - (d) Keep the fallback, but run it in a forked child with a time limit (as the stress runner does). Hang-proof
    on Linux / macOS; no fork on Windows; adds process overhead to every fallback call.
- Evidence still to collect before ruling (cheap): how often geepack rescues a fit after the C++ fit fails, on the
  observed data and in draws (count over the stress pilot's KK GEE cells); if almost never, (a) or (c) change
  essentially nothing.
- Recommendation (Claude): (a), after measuring the rescue rate. Hangs seen so far are all in draws or on
  degenerate data; (a) bounds every draw, needs no platform-specific code, and leaves the observed-data fit as it is.
  Report the hang upstream to geepack either way.
- **Ruling:** remove the R-package fallbacks, 2026-12-06, owner. Wherever EDI's own C++ fit runs first, a C++
  failure returns NA with a nonestimable reason; geepack / glmmTMB are no longer tried, on the observed data or in
  any resampling draw. Broader than every listed option ((a) kept the fallback for the observed-data fit; (c) of
  DECISION-v1.1.0-TODO-302 is the closest). An exception to the 1.x default rule: results change wherever a
  fallback used to rescue a fit; NEWS says so.
- **Why:** owner: "i think these fallbacks are a terrible idea. geepack and glmmTMB are not stable software".
- **Rejected:** the options as listed (fallback kept for the observed fit, bounded, or forked).
- **Follow-up:** sites where glmmTMB is the only engine (weighted bootstrap for hurdle / zero-augmented / KK
  conditional Poisson; `use_rcpp = FALSE` paths) are not fallbacks; DECISION-v1.1.0-TODO-302b asks what to do with them.

<a id="DECISION-v1.1.0-TODO-300w"></a>
### DECISION-v1.1.0-TODO-300w: Make the score statistic the default randomization statistic: per family after calibration, everywhere now, or never?

- **TODO:** [v1.1.0-TODO-300](release_v1_1_0.md): **`type = "score"` randomization p-values for every inference class.**
  Plan: `../new_feature_plans/v1_1_0/randomization_score_statistic_all_classes.md` TODO-11 (blocked on TODO-10, the
  calibration of `rand_score` for every class, which waits for v1.1.0-TODO-299 Phase 3).
- **Context:** the score statistic (`compute_pval(edi_randomization(statistic = "score"))`) now exists for every family
  except the three AllSimple classes, ordinal KK GEE and KK21stepwise replay, which refuse it. It is opt-in; the default is still the
  refit statistic (refit the model on every redraw).
  [DECISION-v1.1.0-TODO-267](COMPLETED_DECISIONS.md#DECISION-v1.1.0-TODO-267) rejected making it the default for KK
  CLMM, with a revisit rule: consider the default once calibration shows size and power at least as good as the refit
  statistic. Both statistics give exact tests under the sharp null, so the choice is about power, cost and
  per-redraw failures, not validity. Changing the default changes users' p-values, so it needs a NEWS entry. The D2
  numerical-equivalence rule does not cover a different statistic.
- **Evidence so far (no power study except KK CLMM):**
  - Cost: KK CLMM ~600-3,000x faster per p-value (DECISION-v1.1.0-TODO-267). The `hnp::cbb` real-data wave went from
    71.5 s to 14.4 s per replicate once its count classes used the score statistic (v1.1.0-TODO-271, 2026-12-07).
    The randomization p-value is ~77% of calibration CPU.
  - Null size at alpha = 0.05, 2,000 reps: KK OLS 0.051, KK robust 0.049, KK quantile 0.055, log-binomial 0.056,
    modified Poisson 0.059, ZIP marginal 0.055. KK21 replay (300 reps): KK OLS 0.067, OLS 0.053.
  - Power: only KK CLMM measured, 0.43 (score) vs 0.37 (refit) at n = 50, 60 reps. No other family has a power
    comparison. TODO-10 is where it comes from.
  - Coverage gaps: AllSimple, ordinal KK GEE
    ([DECISION-v1.1.0-TODO-300t](COMPLETED_DECISIONS.md#DECISION-v1.1.0-TODO-300t)) and KK21stepwise replay refuse the
    score statistic. KK21 replay supports it only at
    delta = 0 (v1.1.0-TODO-312). The hurdle classes refuse the score CI
    ([DECISION-v1.1.0-TODO-300v](COMPLETED_DECISIONS.md#DECISION-v1.1.0-TODO-300v)).
- **Options:**
  - (a) Never: keep the refit statistic as the default everywhere; score stays opt-in. No result changes. Calibration
    keeps paying for the refit `rand` procedure.
  - (b) Per family, after TODO-10: flip the default only for families where calibration shows score size and power at
    least as good as refit (the DECISION-v1.1.0-TODO-267 rule). Where the score statistic refuses (AllSimple, ordinal
    KK GEE, KK21stepwise replay, KK21 replay at delta != 0), fall back to refit. Flip the p-value and the randomization CI
    together, so p and CI come from the same test. Where the score CI is refused (hurdle), keep both on refit. For
    those families, calibration can then drop the refit `rand` procedure.
  - (c) Everywhere now, before TODO-10, on the exactness argument and the size checks above. This is the fastest CPU
    win, but it changes results without a power comparison, against the revisit rule in DECISION-v1.1.0-TODO-267.
  - (d) Calibration-only: the harness calibrates `rand_score` instead of `rand`, and the user default stays refit.
    This saves campaign CPU, but the default users get would no longer be calibrated.
- **Recommendation (Claude):** (b). It follows the rule already ruled in 267. It keeps the default where the power
  comparison has not been done. The fallback and the paired p-value/CI rule avoid mixed results. (d) leaves the
  shipped default uncalibrated, and (c) skips the power evidence.
- **Raised:** 2026-12-11, Claude, owner request (writing up plan TODO-11).
- **Ruling:** (c) the score statistic is the default randomization statistic everywhere now, owner, 2026-12-11.
  Implementation (Claude, same day): `edi_randomization(statistic = "auto")` resolves per verb and call
  (`edi_unified_auto_randomization_statistic()`, `unified_api_family_randomization.R`): score wherever that verb's score
  path runs, else the class's refit statistic. Refit where the score would refuse: classes without a score hook (the
  AllSimple classes, ordinal KK GEE), `type = "Zhang"`, a non-raw estimate type, delta != 0 or the CI on a hook that
  takes no delta (Cox, incidence, ordinal; incidence and ordinal refuse both anyway), the hurdle CI, marginal estimands
  at delta != 0, a proportion with exact 0 / 1 at delta != 0, the stereotype class one-sided, replay designs other than
  KK21 at delta = 0, and supplied draws carrying pairings. So a class can get the score p-value with the refit interval
  (Cox, hurdle).
- **Why:** owner: "do (c) and we will revisit on the power simulation".
- **Rejected:** (a) never; (b) per family after TODO-10 (Claude's recommendation); (d) calibration-only.
- **Revisit if:** the power study (plan TODO-10, the calibration of `rand_score`) shows the score statistic with less
  power than the refit statistic in a family; then return that family to the refit default ((b) for it).

<a id="DECISION-v1.1.0-TODO-300v"></a>
### DECISION-v1.1.0-TODO-300v: Survival / proportion / count score randomization CI: accept as built (connected component for the two-part count classes, proportion reporting scale, marginal estimands refused at delta != 0, the verb's capability for the score CI, isolated null-fit failures stepped past)?

- **TODO:** [v1.1.0-TODO-300](release_v1_1_0.md): **`type = "score"` randomization p-values for every inference class.**
  Plan: `../new_feature_plans/v1_1_0/randomization_score_statistic_all_classes.md` TODO-13 (survival / proportion / count
  parts of the score CI; scope DECISION-v1.1.0-TODO-300f and its two amendments, conventions -300m).
- **Context:** the 22 classes' score hooks now take `delta` (shared helpers `rand_score_imputed_controls()` /
  `rand_score_at_delta()` in `R/EDI/R/inference_all_abstract_rand.R`: the family helper runs with the object's response,
  and under general censoring its bounds, replaced by the imputed control outcomes y0(delta) for the call), and the
  shared search of `rand_score_confidence_interval()` inverts them. Five calls the ruled decisions did not cover:
  1. **Two-part count classes: connected component, not the hull** (`InferenceCountHurdlePoisson`, `...HurdleNegBin`,
     `...ZeroInflatedPoisson`, `...ZeroInflatedNegBin`, `InferenceCountKKHurdlePoissonOneLik`;
     `EDI_RAND_SCORE_CI_CONNECTED_COMPONENT_CLASSES`). Their estimand is the count part's coefficient (-300f). Far out
     (delta ~ 1.5-2 at moderate means) the rounded shift turns most treated control counts into zeros, which leave the
     count part (hurdle) or are absorbed by the zero part (ZIP / ZINB), so the count-part score stops rejecting and the
     acceptance set has a second, far component. The hull (-300m item 3) then runs to the search radius: in a 3-rep
     pilot the hurdle Poisson's hull hit the radius every time (median width 6.1 against 0.73 for the default
     randomization CI). As built these classes step outward by fixed steps of the SE guess with no look-ahead and
     bisect the first rejection, i.e. the component containing the estimate.
  2. **Proportion reporting scale.** The logit-scale classes (`InferencePropBetaRegr`, `InferencePropFractionalLogit`,
     `InferencePropZeroOneInflatedBetaRegr`, both quantile classes) report the logit-shift interval for delta, the
     scale their default randomization CI reports (-300f: not mapped to the coefficient). `InferencePropGCompMeanDiff`
     (estimand the mean difference) reports [tau(delta_lo), tau(delta_hi)], the delta interval kept as the attribute
     `rand_score_logit_shift_ci`; its search starts from the difference of the arms' mean logits. Alternative: report
     the mean-difference interval for every proportion class (an attribute or a second value for the logit ones).
  3. **Marginal estimands at delta != 0.** The shift null is the count-part / conditional estimand's (-300f); under a
     marginal estimand (hurdle Poisson / ZIP / ZOIB / beta `marginal_mean_diff` or `marginal_ratio`) the hooks refuse
     delta != 0 (`rand_score_shift_requires_conditional_estimand`; the verb already refuses randomization CIs for
     marginal estimands). delta = 0 is unchanged.
  4. **The verb's capability for the score CI.** `compute_ci(edi_randomization(statistic = "score"))` now checks the
     `randomization_test` capability (the score test's) instead of `randomization_ci`, and skips the default CI's
     scale-mismatch refusal, because whether the score CI is offered is decided by the `statistic` value check (the
     class's hook takes delta). Needed for `InferencePropGCompMeanDiff`, which lacks `randomization_ci` (its default
     CI's delta bounds are not on its scale) but whose score CI is mapped to it. A class whose hook has no delta is
     still refused (now by the `statistic` value check rather than the capability check).
  5. **Isolated null-fit failures.** A null fit can fail at one delta (seen for the ZINB at a rounding step of y0: NA
     at 2 of ~120 grid points). The search steps past an NA during expansion and treats it as accepted during bisection,
     so the reported end is always a delta the test rejected (-300m item 5's NA is kept for a search that finds no
     accepted delta at all).
- **Options:**
  - (a) as built (all five).
  - (b) 1.: the hull for the two-part classes too, as -300m: upper ends at the search radius most of the time.
  - (c) 1.: refuse the score CI for the two-part classes (the rounded shift does not suit a count-part estimand).
  - (d) 2.: report the mean-difference interval for every proportion class.
  - (e) 5.: an NA p-value counts as a rejection (shorter intervals when a fit fails inside the acceptance set).
- **Evidence (2026-12-07, `sourceCpp` swap, 2 cores):** new
  `R/package_tests/testthat_bulk/test-randomization-score-statistic-ci-survival-proportion-count.R`: p(delta) equals a
  hand computation on supplied draws for all 22 classes (the hook at delta equals the hook at 0 on a copy holding
  y0), endpoints agree with brute-force grid inversion (two-part classes: the grid's connected run), the g-computation
  interval equals the mapped hand inversion. Coverage, width and timing by simulation: the plan's "Survival / proportion
  / count parts done 2026-12-07" note.
- **Recommendation (Claude):** (a). For 1., the far component is an artifact of zeros leaving the count part, not
  evidence about the count-part rate ratio, and the connected component keeps near-nominal coverage (plan note); (c)
  is the safe alternative if the owner prefers no approximation on top of an approximate null.
- **Ruling:** (a) as built for points 2-5 (proportion reporting scales; marginal estimands refuse delta != 0; the verb's score CI checked against the score test's capability; an isolated failed null fit stepped past) and for the zero-inflated classes' connected component; amended for the hurdle classes: `InferenceCountHurdlePoisson`, `InferenceCountHurdleNegBin` and `InferenceCountKKHurdlePoissonOneLik` refuse the score CI (option (c) for those three only). Reason (Claude's recommendation, adopted): hurdle coverage 0.917 at moderate means (about 2.5 SE below 0.95) and the interval at the search radius in about 260 of 300 zero-heavy runs, while the zero-inflated classes covered 0.96. 2026-12-07, owner (adopting Claude's recommendation).
- **Why:** owner: "do as recommended". No further reason recorded.
- **Rejected:** (b) the hull for the two-part classes; (c) refuse for every two-part class (taken only for the hurdle classes); (d) mean-difference interval for every proportion class; (e) an NA p-value counts as a rejection.
- **Raised:** 2026-12-07 by the plan TODO-13 agent (Claude).

<a id="DECISION-v1.1.0-TODO-300u"></a>
### DECISION-v1.1.0-TODO-300u: KK mixed-model, GEE and compound score statistic null fits: accept as built (C++ null fits from w-free starts, the GLMM engine's soft sigma barrier at the variance boundary, GEE working correlation re-estimated at the null fit, Clayton independence fitted as its limit, hurdle / proportion row layouts from y and the design)?

- **TODO:** [v1.1.0-TODO-300](release_v1_1_0.md): **`type = "score"` randomization p-values for every inference class.**
  Plan: `../new_feature_plans/v1_1_0/randomization_score_statistic_all_classes.md` TODO-9 (KK GLMM / GEE / compound).
- **Context:** the score statistic of the 11 classes of TODO-9 (`src/rand_score_kk_mixed.cpp`:
  `kk_gee_null_unit_scores_cpp()`, `kk_lmm_null_unit_scores_cpp()`, `kk_glmm_null_unit_scores_cpp()`,
  `kk_clayton_null_unit_scores_cpp()`; `InferenceIncidKKCondLogitGLMMOneLik` reuses TODO-4's
  `kk_clogit_null_unit_scores_cpp()`: its likelihood is `InferenceIncidKKCondLogitOneLik`'s). Groups / clusters are
  the design's pairs, each reservoir unit its own (as every class's own fit; DECISION-v1.1.0-TODO-300k). Every choice
  below is w-free, so the test stays exact; they change only power and how closely the null model copies the class's
  own fit. Five calls:
  1. **Null fits and starts.** The cores fit the null model themselves (damped Newton, analytic gradient,
     central-difference Hessian; converged at max |null score| <= 1e-10 n, used at <= 1e-6 n or when every |r_i| <
     1e-6, scores below 1e-6 zeroed: DECISION-v1.1.0-TODO-300q / -300o carried over). Starts: the class's own C++ kernel
     on the null design where it takes a design without w (`fast_gaussian_lmm_cpp`, `gee_pairs_singletons_cpp`), else a
     w-free C++ GLM fit of the same rows (`fast_poisson_regression_cpp`, `fast_logistic_regression_cpp`,
     `fast_weibull_regression_cpp`) with log s = log 0.5, or the core's default (cumulative proportions for the
     ordinal thresholds). Not used: the class kernels with the real w column and beta_T fixed at 0 (their smart cold
     starts read w, so the start, though not the stationary point, would depend on the assignment). Gauss-Hermite node
     counts are the class kernels' (Poisson 60, ordinal / proportion / Weibull frailty 20, hurdle 7). Never glmmTMB /
     geepack / multgee, also when the class's own fit is (`use_rcpp = FALSE`; -300j, -302, -304).
  2. **Random-intercept variance at the boundary.** The GH cores carry the package GLMM engine's soft barrier on
     log s (`_glmm_engine.h`: 10 (|log s| - 5)^2 beyond 5) and a wall at |log s| = 8, so with no pair effect the null
     fit stops at a penalized stationary point near log s = -5 (s ~ 0.007) and the scores are the GLM's to within
     ~s^2. The Gaussian LMM has no barrier (as its kernel): log s_b runs down until the gradient is below 1e-10 n
     (tested: r -> the least-squares residuals / s_e^2). Alternative: fit the boundary exactly (s = 0, GLM scores).
  3. **GEE working correlation.** alpha is re-estimated at every Fisher-scoring step by `fast_gee.cpp`'s moment
     estimator with the null design's parameter count (p_null, not the class model's p_null + 1), so the null GEE is
     a GEE in its own right; the estimating equation is solved to 1e-10 n (the kernel stops at 1e-8 on the norm).
     r_i = d_i [V_g^-1 (y_g - mu_g)]_i. Phi cancels.
  4. **Clayton copula** (`InferenceSurvivalGLMMWeibullFrailtyLoggammaOneLik`): when the free null fit runs to
     log theta < -12 (or is not stationary there), the independence model (theta = 0, the plain Weibull AFT) is fitted
     and used if the one-sided theta score at 0 is not positive (the boundary MLE); the score's log-theta derivative is
     numerically unusable below theta ~ 1e-6 (cancellation in log A / theta^2). Above log theta = 6 the class's kernel
     is flat (clamped); the null fit treats that region as infeasible (a comonotone null fit is then NA).
  5. **Row layouts from y and the design.** `InferencePropKKGLMM`: pairs whose responses are exactly 0 and 1 are
     conditional-logit rows in a fixed orientation (lower-indexed unit first; the pair binomial at beta_T = 0 is the
     same either way), every other unit a logistic GH row (the class's own fit orients by treatment, which reads w).
     `InferenceCountKKHurdlePoissonOneLik`: the zero-truncated GLMM rows are the matched units with y > 0, entered
     when there are more of them than the class's coefficient count (ncol(null design) + 1, its rule, w-free), plus a
     Poisson row per reservoir unit; matched zeros score 0 (the hurdle part is not in the estimand). Covariates
     aliased on those rows are dropped by the w-free rank reduction. The Weibull frailty classes refuse general
     censoring (`rand_score_frailty_requires_right_censoring`; their kernels are right-censored only).
- **Options:**
  - (a) as built (all five).
  - (b) 2.: fit the variance boundary exactly (drop the barrier, refit at s = 0 when log s falls below -5 and use the
    GLM scores there); changes scores by ~s^2 ~ 5e-5 relative at the boundary.
  - (c) 3.: estimate alpha with the class model's parameter count (p_null + 1), matching the class's own alpha formula
    at beta_T = 0.
  - (d) 1.: start from the class kernels with w and beta_T fixed at 0 (as the KK CLMM null fit does today); the
    polished stationary point is the same to 1e-10 n, but the start reads w.
- **Evidence (2026-12-07, C++ via `sourceCpp` swap, 2 cores):** `test-randomization-score-statistic-kk-mixed.R`
  (counts in the plan's TODO-9 note): GEE null fits equal `geepack::geeglm(corstr = "fixed")` at the null alpha to 1e-7
  (Poisson, binomial, quasi-binomial), r equals the R estimating function, sum(w r) equals `gee_pairs_singletons_cpp`'s
  score at beta_T = 0 with the kernel's alpha to 1e-9; LMM = `lme4::lmer(REML = FALSE)` (log-likelihood 1e-7); per-unit
  scores equal numeric derivatives of test-only R GH marginal log-likelihoods (Poisson, ordinal-equivalent, proportion
  clogit + GLMM, hurdle ZTP + Poisson, Weibull frailty) to 1e-6; ordinal scores equal the KK CLMM core
  `fast_ordinal_clmm_unit_scores_cpp()` at the same parameters; sum(w r) equals the kernels' total treatment scores
  (`get_gaussian_lmm_score_cpp`, `get_poisson_glmm_score_cpp`, `get_ordinal_glmm_score_cpp`,
  `get_clogit_plus_glmm_score_cpp`, `get_hurdle_poisson_glmm_score_cpp` + `get_poisson_regression_score_cpp`,
  `get_weibull_frailty_score_cpp`, `get_clayton_weibull_aft_score_cpp`) to 1e-8 (Clayton at the independence limit
  1e-6); group sums equal `kk_glmm_cluster_scores_cpp()`; boundary data sets (no pair effect) accepted for all six
  GLMM classes. Null size, agreement and timing: the plan's TODO-9 note.
- **Recommendation (Claude):** (a). (b) changes nothing that matters (the barrier is the package's own convention for
  these models and the scores are continuous there); (c) is equally valid, but the null GEE is a model of its own and
  its alpha should count its own parameters; (d) is the weaker rule-3 position for no gain.
- **Ruling:** (a) as built, all five. 2026-12-07, owner (adopting Claude's recommendation).
- **Why:** owner: "do as recommended". No further reason recorded.
- **Rejected:** (b) exact variance-boundary refit; (c) alpha with the class model's parameter count; (d) starts from the class kernels with w fixed.
- **Raised:** 2026-12-07 by the plan TODO-9 agent (Claude).

<a id="DECISION-v1.1.0-TODO-300t"></a>
### DECISION-v1.1.0-TODO-300t: `InferenceOrdinalKKGEE`: refuse the score randomization statistic (as built) until a C++ ordinal GEE core exists, or build one now?

- **TODO:** [v1.1.0-TODO-300](release_v1_1_0.md): **`type = "score"` randomization p-values for every inference class.**
  Plan: `../new_feature_plans/v1_1_0/randomization_score_statistic_all_classes.md` TODO-9, rule 5.
- **Context:** `InferenceOrdinalKKGEE` fits a proportional-odds local-odds-ratio GEE through `multgee::ordLORgee`
  (Touloumis 2015). The package has no C++ fit or estimating function for it, and plan rule 5 (owner, 2026-12-02:
  numerical machinery in C++) asks for a C++ core or a refusal; the TODO-2 audit proposed the refusal. A score needs
  the null fit's per-unit estimating-function contributions: for ordLORgee those are D_i' V_i^-1 (Y_i - mu_i) on the
  K - 1 cumulative indicators, with the local odds ratios estimated w-free from the marginalized pairs (multgee's
  "uniform" / "category exchangeability" structures fit an RC-type model by IPF). Built: the class has no
  `rand_score_residuals()` hook, so `compute_pval(edi_randomization(statistic = "score"))` refuses with
  `edi_unsupported_procedure` (reason `randomization_statistic_not_supported`; the old method's `type = "score"`
  refuses with `rand_score_statistic_not_offered`); the roxygen says so. Tested.
- **Options:**
  - (a) as built: refuse until a C++ core exists (a later TODO).
  - (b) build the C++ core now: a cumulative-logit GEE with an exchangeable local-odds-ratio structure (the
    multivariate-logit link, the Fisher-scoring solve and the odds-ratio IPF in C++), checked against
    `multgee::ordLORgee`; about a week, and the class's own fit would still be multgee's (the score's null fit would be
    the only C++ part).
  - (c) a proxy: the score of the independence-working proportional-odds GEE (the proportional-odds likelihood score,
    which `ordinal_null_unit_scores_cpp()` already computes): exact as a randomization test, but it is not this class's
    estimating function, so the class would offer another class's statistic.
- **Evidence:** the class's `compute_estimate()` calls `multgee::ordLORgee` (`R/inference_ordinal_KK_combined.R`); no
  ordinal GEE symbol in `src/`. `InferenceOrdinalKKGLMM` and the four KK CLMM classes offer the score for KK ordinal
  data.
- **Recommendation (Claude):** (a). (b) is not straightforward (the local-odds-ratio estimation is the bulk of
  multgee) and the KK ordinal user already has five classes with a score test; (c) would mislabel the statistic.
- **Ruling:** (a) as built: refuse (no C++ core; multgee fit). 2026-12-07, owner (adopting Claude's recommendation).
- **Why:** owner: "do as recommended". No further reason recorded.
- **Rejected:** (b) build the C++ core now (about a week); (c) proxy: the independence-working proportional-odds score.
- **Raised:** 2026-12-07 by the plan TODO-9 agent (Claude).

<a id="DECISION-v1.1.0-TODO-300s"></a>
### DECISION-v1.1.0-TODO-300s: Proportion score statistic: the zero/one-inflated beta marginal direction (information-weighted, the multinomial part's 2 x 2 information), exact 0 / 1 responses as each class's own model treats them, null fits polished in C++: accept as built?

- **TODO:** [v1.1.0-TODO-300](release_v1_1_0.md): **`type = "score"` randomization p-values for every inference class.**
  Plan: `../new_feature_plans/v1_1_0/randomization_score_statistic_all_classes.md` TODO-7 (proportion), rule 4.
- **Context:** the proportion score statistic (`src/rand_score_proportion.cpp`: `proportion_null_unit_scores_cpp()`,
  `zoib_null_unit_scores_cpp()`; the quantile classes reuse the continuous family's `quantile_null_rank_scores_cpp()` /
  `kk_stacked_null_design_cpp()`). Every choice below is w-free, so the test stays exact; they change only power and how
  closely the statistic orders the redraws like the class's own estimate. Three calls:
  1. **ZOIB marginal direction.** Under `estimand = "marginal_mean_diff"`, `InferencePropZeroOneInflatedBetaRegr`
     reports a g-computation mean difference that moves with three treatment coefficients (beta part beta_T, zero and
     one logits gamma0_T, gamma1_T). Built, as DECISION-v1.1.0-TODO-300n (b) for the hurdle / ZIP classes: r = (a_b /
     I_b) u^b + [u^0 u^1] I_01^-1 (a_0, a_1)', a the estimand's gradient at the null fit, u the parts' per-unit
     eta-derivatives, I each part's w-free per-unit expected information summed over all units. The zero and one
     categories are one multinomial part, so its full 2 x 2 information is used (300n used diagonal weights across the
     ZIP's two separate parts; here the cross term is within one part). An empty category (no exact 0s, or no exact 1s)
     is left out; a part with information at rounding level gets weight 0. The conditional estimand (the default)
     scores the beta part's beta_T only (interior units; boundary units 0, as the likelihood factorizes).
  2. **Exact 0 / 1 responses** (the logit-shift CI's v1.0.5-TODO-119 refusal applies to TODO-13, not here): each class's
     score uses the responses as its own model does, never refusing. `InferencePropBetaRegr` scores the
     Smithson-Verkuilen squeezed response it fits (`sanitize_beta_response()`: when any y is 0 or 1 every y is
     squeezed; w-free); the fractional logit and the g-computation working model fit 0 / 1 as they are; the ZOIB puts
     them in the multinomial part; the quantile classes use their clamped logit(y) (rank scores, so the clamp value
     does not matter beyond the ordering).
  3. **Null fits** (300j / 300q carried over): the class's kernel gives the start (`fast_beta_regression_cpp`,
     `fast_logistic_regression_cpp`), the C++ core polishes by damped Newton to max |null score| <= 1e-10 n, used at
     <= 1e-6 n or when every |r_i| < 1e-6, scores below 1e-6 zeroed (for ZOIB each part's before weighting); beta's phi
     is estimated in the null fit; the ZOIB multinomial null fit is a C++ Newton fit from frequency starts, not the
     class's R softmax fit (`zoib_weighted_inflation_softmax_fit()`; same MLE, checked to 1e-6). A ZOIB data set with no
     interior response has no beta part: NA (null fit unavailable) under both estimands, as the class's own estimate.
     The quantile null fits are quantreg's (DECISION-v1.1.0-TODO-300h); KK QR with pairs at tau != 0.5 refuses (-300i).
- **Options:**
  - (a) as built (all three).
  - (b) ZOIB marginal: diagonal weights (ignore the zero/one cross information), as 300n for ZIP.
  - (c) ZOIB marginal: the raw gradient a (unweighted), or the beta part's score under every estimand.
  - (d) beta class: refuse the score statistic when any y is exactly 0 or 1 (point users to the fractional logit or
    ZOIB, as the class's roxygen already advises), instead of scoring the squeezed response.
- **Evidence (2026-12-07, C++ via `sourceCpp` swap, 2 cores):** `test-randomization-score-statistic-proportion.R`
  149/0/0: beta null fits = `betareg` (log-likelihood 1e-8), fractional logit = `glm.fit(quasibinomial)` (1e-8), ZOIB
  multinomial = the class's softmax fit, ZOIB gradient = numeric gradient of the class's
  `zoib_marginal_mean_diff_functional()` (1e-6), information and weights = R formulas, sum(w r) = the kernels' total
  treatment scores (`get_beta_regression_score_cpp`, `get_zero_one_inflated_beta_score_cpp` with the weights). Direction
  study (scratch, 25 data sets, n = 60, Bernoulli, treatment moving mass from 0 to 1 and shifting the interior mean,
  effect 0 to 0.8, the same 199 draws for every statistic; refit = the class's marginal estimate): cor of p-values with
  the refit statistic's: 2 x 2 block (a) 0.996, diagonal (b) 0.990, raw gradient (c) 0.530, beta part only (c) 0.405;
  rejection at 0.05: 0.20 / 0.20 / 0.16 / 0.16, refit 0.20 (one DGP, 25 sets, not a power study). Null size (300 reps,
  n = 50, 4 zeros and 3 ones, r = 199) under the marginal estimand 0.060 / 0.097 at alpha 0.05 / 0.10; agreement with
  the refit marginal p-value over 25 sets 0.992. Beta class with 31% exact 0 / 1: finite p-values, accepted null fits.
- **Recommendation (Claude):** (a). (b) is nearly as good on this DGP; the block is the exact within-part
  information, so there is no reason to drop the cross term. On (d): the squeeze is what the class estimates, and the
  score test is exact for any w-free response, so refusing would only take the test away.
- **Ruling:** (a) as built, all three. 2026-12-07, owner (adopting Claude's recommendation).
- **Why:** owner: "do as recommended". No further reason recorded.
- **Rejected:** (b) ZOIB diagonal weights; (c) raw gradient or beta-part score; (d) beta class refuses exact 0/1.
- **Raised:** 2026-12-07 by the plan TODO-7 agent (Claude).

<a id="DECISION-v1.1.0-TODO-300r"></a>
### DECISION-v1.1.0-TODO-300r: Survival score statistic null fits: the stratified Cox null on every unit and every covariate stratum, Cox / Weibull null fits polished in C++ with the 300o / 300q tolerances and zeroing, interval-censored Cox refused: accept as built?

- **TODO:** [v1.1.0-TODO-300](release_v1_1_0.md): **`type = "score"` randomization p-values for every inference class.**
  Plan: `../new_feature_plans/v1_1_0/randomization_score_statistic_all_classes.md` TODO-8 (survival).
- **Context:** the survival score statistic (`src/rand_score_survival.cpp`: `cox_null_unit_scores_cpp()`,
  `weibull_null_unit_scores_cpp()`) takes r_i = the Breslow martingale residual of the treatment-free Cox null fit
  (`InferenceSurvivalCoxPHRegr`, `...StratCoxPHRegr`, `...KKLWACoxPHOneLik`, `...KKStratCoxPHOneLik`; every Cox class fits
  Breslow ties, so no Efron variant is needed) or d log L_i / d eta_i at the treatment-free Weibull AFT null fit
  (`InferenceSurvivalWeibullRegr`, `...KKWeibullMarginal`). Every choice below is w-free, so the test stays exact; they
  change only power and how closely the null model copies the class's own fit. Four calls:
  1. **Stratified Cox layout.** `InferenceSurvivalStratCoxPHRegr`'s own fit keeps only strata with both arms and an
     event (`cox_partial_likelihood_informative_rows()`, which reads w) and falls back to an unstratified fit when fewer
     than 4 such rows remain (also w-dependent). Copying that would make r depend on the realized assignment (plan rule
     3). Built: the null fit uses every unit and every covariate stratum (`compute_survival_strata_ids_cpp()` on the
     covariates, as the class), stratified whenever there is more than one stratum. A one-arm stratum adds 0 to the
     observed T (its residuals sum to 0) but not to the redraws'. Same idea as DECISION-v1.1.0-TODO-300k (layout from
     the design / covariate structure). The KK stratified class's strata are the design's pairs plus one reservoir
     stratum, exactly as its own fit.
  2. **Null-fit polish and acceptance** (DECISION-v1.1.0-TODO-300q carried over): the class's C++ kernel gives the
     start (`fast_coxph_regression_cpp` / `fast_stratified_coxph_regression_cpp` / `fast_weibull_regression_cpp` /
     `fast_weibull_regression_general_cpp`; also when a Cox class would fall back to `survival::coxph`), the core polishes
     by damped Newton to max |null score| <= 1e-10 n; the fit is used at <= 1e-6 n, or when every |r_i| < 1e-6 (a
     covariate separates every unit, p = 1); covariates aliased with the strata (constant or collinear within strata)
     are dropped first by a w-free rank-revealing QR; a nuisance coefficient running off to infinity (a covariate level
     with no events) is accepted once stationary to 1e-6 n, its units' residuals tending to 0.
  3. **Zeroing** (DECISION-v1.1.0-TODO-300o carried over): |r_i| < 1e-6 set to 0. For Cox this also zeroes legitimately
     tiny residuals (a censored unit with cumulative hazard below 1e-6), whose effect on T is below 1e-6 per unit.
  4. **Interval-censored Cox refused** (`rand_score_cox_requires_right_censoring`): on left- / interval-censored data
     the class fits through `icenReg::ic_sp()` (semiparametric NPMLE), which has no partial-likelihood score and no C++
     core. The Weibull class's score covers general censoring (interval likelihood, C++).
- **Options:**
  - (a) as built (all four).
  - (b) stratified Cox: copy the class's informative-row choice (w-dependent: approximate, not exact).
  - (c) no zeroing for the survival classes (keep 300o's zeroing only where separation makes it necessary).
  - (d) interval-censored Cox: write a C++ score for the semiparametric (Turnbull-interval) Cox null fit instead of
    refusing (weeks of work; no kernel exists).
- **Evidence (2026-12-06, C++ via `sourceCpp` swap, 2 cores):** `test-randomization-score-statistic-survival.R`: null
  fits and martingale residuals equal `survival::coxph(ties = "breslow")` (with and without strata, pair strata) to
  1e-8; no-covariate scores give `survival::survdiff`'s log-rank and stratified log-rank O - E exactly; on heavily tied
  times the residuals equal Breslow's and differ from Efron's by > 1e-3; Weibull null fits equal `survival::survreg`
  (log-likelihood 1e-8, also `Surv(type = "interval2")`); sum(w r) equals the kernels' total treatment scores to 1e-9.
  Null size and agreement: the plan's TODO-8 note.
- **Recommendation (Claude):** (a).
- **Ruling:** (a) as built, all four. 2026-12-07, owner (adopting Claude's recommendation).
- **Why:** owner: "do as recommended". No further reason recorded.
- **Rejected:** (b) copy the class's informative-row choice; (c) no zeroing; (d) a C++ interval-censored Cox score.
- **Raised:** 2026-12-06 by the plan TODO-8 agent (Claude).

<a id="DECISION-v1.1.0-TODO-300q"></a>
### DECISION-v1.1.0-TODO-300q: Ordinal score statistic null fits: kernel start polished by C++ damped Newton (converged at max |score| <= 1e-10 n, used at <= 1e-6 n or when every unit is separated), C++ partial-PO null fit, KK conditional adjacent-category reservoir scored 0: accept as built?

- **TODO:** [v1.1.0-TODO-300](release_v1_1_0.md): **`type = "score"` randomization p-values for every inference class.**
  Plan: `../new_feature_plans/v1_1_0/randomization_score_statistic_all_classes.md` TODO-6 (ordinal).
- **Context:** the ordinal score statistic is the derivative of each unit's log-likelihood in its linear predictor at
  the treatment-free null fit. The package's ordinal fits stop short of the MLE (cumulative links ~1e-4,
  v1.0.7-TODO-148; the stereotype solver's gradient ~5e-3, learning 2026-11-07), and a fit short of its stationary point
  shifts every r_i. Built (`src/rand_score_ordinal.cpp`): the class's kernel fits the null model on the w-free,
  centred and scaled covariates (stereotype: cold fit, adjacent-category start and the multistart offsets); the C++
  core polishes each start by damped Newton (Levenberg-Marquardt, Armijo backtracking, analytic gradient,
  central-difference Hessian; the lowest polished neg-loglik wins) to max |null score| <= 1e-10 n ("converged");
  the fit is used when max |null score| <= 1e-6 n, the incidence stationarity rule of
  [DECISION-v1.1.0-TODO-300o](COMPLETED_DECISIONS.md#DECISION-v1.1.0-TODO-300o), or when every unit score is below
  1e-6 (all units separated: the null fit runs off to infinity; scores zeroed, p = 1, as 300o); otherwise NA (null fit
  unavailable). Scores below 1e-6 are set to 0 (300o carried over). Three further calls: (1)
  `InferenceOrdinalPartialProportionalOddsRegr` with `nonparallel`: the class fits through VGAM / ordinal; the null fit
  here is a new C++ partial-PO likelihood (threshold-specific coefficients for the nonparallel covariates, started from
  the PO kernel), as DECISION-v1.1.0-TODO-300j ruled for R-engine classes; the audit's "C++ core or refuse" is
  resolved by building the core. (2) `InferenceOrdinalKKCondAdjCatLogitRegr`: only pairs whose units sit in adjacent
  categories enter the class's conditional likelihood; reservoir units are singleton strata in the class's own fit, so
  they score 0 (the class has no reservoir term to score). Its null fit is Newton from 0 in C++ (the logistic rows'
  likelihood is concave), not the class's `clogit_helper()` kernel. (3) The default start when there are no
  covariates is closed form (cumulative: link quantiles of the cumulative proportions, exact).
- **Options:**
  - (a) as built.
  - (b) use the kernels' own stopping points (no polish): the scores then carry the kernels' early stop (stereotype
    5e-3 gradient), and X_null' r is not ~0.
  - (c) refuse (NA) at separated null fits instead of p = 1 (as 300o (b) for incidence).
  - (d) refuse the partial-PO class with non-empty `nonparallel` (no C++ core), as the audit's alternative.
- **Evidence (2026-12-06, C++ via `sourceCpp` swap, 2 cores):** `test-randomization-score-statistic-ordinal.R`: null
  fits equal `ordinal::clm` (gradTol 1e-10) to 1e-5 for all four links and `MASS::polr` to 1e-4; partial-PO null
  log-likelihood equals `clm(nominal = ~ x1)`; adjacent-category / continuation-ratio log-likelihoods equal
  `VGAM::vglm(acat / cratio, parallel = TRUE)` to 1e-6; R numeric gradients at every polished fit below 1e-5; typical
  max |null score| 1e-15..1e-9 after 3-5 Newton steps. KK: 7 of 300 null data sets (n = 50, KK14) had the few
  adjacent-pair rows separated by the covariate differences; before the separation rule those gave NA.
- **Recommendation (Claude):** (a).
- **Ruling:** (a) as built: the kernel's null fit polished by C++ damped Newton (converged at max |null score| <= 1e-10 n; used at <= 1e-6 n, or when every unit is separated, giving p = 1); a C++ partial-PO null fit for non-empty `nonparallel`; KK conditional adjacent-category reservoir units score 0 (singleton strata that contribute nothing to the class's own conditional likelihood). 2026-12-06, owner (adopting Claude's recommendation).
- **Why:** owner: "accept both as built". No further reason recorded.
- **Rejected:** (b) the kernels' own stopping points (no polish); (c) refuse (NA) at separated null fits; (d) refuse partial PO with non-empty `nonparallel`.
- **Raised:** 2026-12-06 by the plan TODO-6 agent (Claude).

<a id="DECISION-v1.1.0-TODO-300p"></a>
### DECISION-v1.1.0-TODO-300p: Stereotype score statistic: "the null fit does not determine phi" = no covariates, null fit not stationary, phi information not positive definite, or an interior phi SE above 0.5 (as built; 0.25 or no SE bound instead?)

- **TODO:** [v1.1.0-TODO-300](release_v1_1_0.md): **`type = "score"` randomization p-values for every inference class.**
  Plan: `../new_feature_plans/v1_1_0/randomization_score_statistic_all_classes.md` TODO-6;
  [DECISION-v1.1.0-TODO-300g](COMPLETED_DECISIONS.md#DECISION-v1.1.0-TODO-300g) asked TODO-6 to define the rule
  concretely and test both branches.
- **Context:** `InferenceOrdinalStereotypeLogitRegr` offers the score (300g). Branch "phi": r_i = phi_{y_i} - sum_k
  phi_k p_ik, phi from the treatment-free null fit. Branch "sup": T(w) = max over phi of the standardized score =
  U(w)' V^+ U(w), U_k(w) = sum_i w_i (1{y_i = k} - p_ik), V = sum_i (diag(p_i) - p_i p_i') (all units, w-free);
  with no covariates exactly the Pearson chi-square of w by y times n_T n_C / n^2 (same p-value when n_T is fixed).
  Built rule (`stereotype_null_rand_scores_cpp()`): "sup" when K >= 3 and (1) no covariates, (2) the polished null fit
  is not stationary (max |score| > 1e-6 n), (3) the observed information of the null fit in (alpha, beta, interior
  phi) (phi free, numeric Hessian) is not positive definite, or (4) an interior phi_k has standard error above 0.5. K =
  2 has no free phi (always "phi", the logistic score). Further calls as built: the sup maximum is over all phi in
  R^K (sign and order free), as the Pearson form; its p-value is the upper tail, so `alternative = "greater"` /
  `"less"` is refused (`rand_score_quadratic_requires_two_sided`); in branch "sup" the p_ik are the null fit's when it
  is stationary, else the marginal proportions; the sequential-MC stop does not apply to it (single-tail p-values
  draw all r, as for every one-sided p-value). Every choice keeps the test exact; only power changes.
- **Options:**
  - (a) as built, SE bound 0.5 (a 95% Wald interval for phi_k wider than twice [0, 1]).
  - (b) SE bound 0.25 (the first draft): most n = 50 data sets go to "sup".
  - (c) no SE bound: "sup" only with no covariates, a non-stationary fit or a non-PD phi information.
  - (d) maximize over ordered phi in [0, 1] only (a constrained sup; no closed form, more code) instead of all phi.
- **Evidence (2026-12-06, scratch simulation, C++ via `sourceCpp` swap, 2 cores):** stereotype DGP, K = 4, phi = (0,
  0.25, 0.6, 1), one covariate with effect b_x, treatment effect 0 or 1, 120 data sets per cell, both statistics on the
  same Bernoulli draws (r = 199), rejection at 0.05 (phi / sup), median max SE(phi), share with SE <= 0.25 / <= 0.5:
  n = 50: b_x 0.5: null 0.053 / 0.044, power 0.17 / 0.18, SE 0.60, 0.02 / 0.31; b_x 1: power 0.16 / 0.14, SE 0.40,
  0.10 / 0.68; b_x 2: power 0.13 / 0.08, SE 0.23, 0.57 / 0.98. n = 150: b_x 0.5: power 0.51 / 0.41, SE 0.41, 0.12 /
  0.69; b_x 1: 0.43 / 0.33; b_x 2: 0.56 / 0.41. By SE band (power, phi / sup): SE <= 0.25 0.45-0.64 / 0.33-0.50
  (n = 150); 0.25-0.5: 0.16-0.46 / 0.08-0.37; above 0.5: 0.14-0.56 / 0.11-0.44. The phi branch was as powerful as or
  more powerful than sup in every band, so the bound mainly decides when the class falls back to the direction-free
  statistic; 0.5 sends only weakly determined fits there. Under the package's ordinal null-size DGP (n = 50, two
  covariates, b_x = 0.8 on x1) 17% of data sets took "sup". Tests (`test-randomization-score-statistic-ordinal.R`):
  phi branch (r against an R formula, the kernel's total treatment score, stationarity), sup branch with no covariates
  (equals the Pearson statistic times n_T n_C / n^2; p-value on complete-randomization draws equals the Pearson
  statistic's), sup forced by the bound (equals U' V^+ U by `MASS::ginv`), a pure-noise covariate falls to "sup", K =
  2 stays "phi", one-sided refusal.
- **Recommendation (Claude):** (a); (c) is defensible on the power evidence, but a fit with SE above 0.5 has phi
  essentially undetermined, which is the case 300g sends to the sup statistic.
- **Ruling:** (a) as built: the "sup" statistic when there are no covariates, the null fit is not stationary (> 1e-6 n), the interior-phi information is not positive definite, or any interior phi has SE > 0.5; otherwise the phi branch. 2026-12-06, owner (adopting Claude's recommendation).
- **Why:** owner: "accept both as built". No further reason recorded.
- **Rejected:** (b) SE bound 0.25; (c) no SE bound; (d) maximize over ordered phi only.
- **Raised:** 2026-12-06 by the plan TODO-6 agent (Claude).

<a id="DECISION-v1.1.0-TODO-300o"></a>
### DECISION-v1.1.0-TODO-300o: Incidence score statistic at degenerate null fits: accept a null fit that the null design separates (scores below 1e-6 set to 0; all separated gives p = 1) and use one-sided scores at a log / identity-link boundary null fit (as built), or refuse (NA) there?

- **TODO:** [v1.1.0-TODO-300](release_v1_1_0.md): **`type = "score"` randomization p-values for every inference class.**
  Plan: `../new_feature_plans/v1_1_0/randomization_score_statistic_all_classes.md` TODO-4 (incidence).
- **Context:** the incidence classes' score statistic (`InferenceIncidLogRegr`, `...ProbitRegr`, `...LogBinomial`,
  `...BinomialIdentityRiskDiff`, `...ModifiedPoisson`, the g-computation classes, `...KKCondLogitOneLik`) takes r_i,
  unit i's derivative of its log-likelihood in its linear predictor, at the null fit (treatment column removed; the
  class's own C++ kernel on [1 | X]). Two degenerate null fits needed a rule; neither involves w, so every choice keeps
  the test exact (a fixed function of w); they differ in what the p-value means.
  1. **Separation by the null design.** When the covariates (not w) separate some units (e.g. a covariate region with
     no events; low prevalence with several covariates), the null MLE has coefficients at infinity: the separated
     units' scores tend to exactly 0 and the rest stay at their MLE. Built: the class's coefficient cap
     (`max_abs_reasonable_coef`, which makes the refit estimate NA) is not applied to the null fit; a null fit is
     accepted when its kernel reports convergence or when it is stationary (|X_null' r| <= 1e-6 n); then scores with
     |r_i| < 1e-6, which a fit stopped at finite coefficients leaves at rounding level (~1e-8), are set to exactly 0
     in C++ (`incidence_null_unit_scores_cpp(zero_tol = 1e-6)`, `kk_clogit_null_unit_scores_cpp()` on the pair /
     reservoir rows). If every unit is separated, T(w) = 0 for every draw and the p-value is 1 (no information). Without
     the zeroing, T ordered the redraws by rounding noise (p-values 0.65-0.71 on a fully separated set).
  2. **Boundary of the mean support (log and identity links).** The constrained log-binomial / identity-binomial null
     fit can put a unit's mean on a bound (mu = 1 for the log link, which only a y = 1 unit can reach; mu = 0 or 1 for
     the identity link). The kernel clamps mu at 1e-8 from the bound, and the score formulas give that unit the
     one-sided derivative from inside the feasible region (log: (y - mu) / (1 - mu) = 1 for y = 1; identity: 1 / mu
     = 1 for y = 1 at mu = 1, -1 / (1 - mu) = -1 for y = 0 at mu = 0). The null fit's own score is then not 0 (KKT,
     not stationarity) and the kernels' numeric total score is -Inf there (a step outward is infeasible), so the
     "sum(w r) equals the kernel's treatment score" check holds only for interior null fits.
  Separation by **w** (the case the score helps most) is not degenerate for the null fit: the null design has no w,
  so the null MLE is interior and the score p-value is finite and small while the refit estimate does not exist.
- **Options:**
  - (a) as built: accept separated / boundary null fits; zero the rounding-level scores; one-sided scores at a bound.
  - (b) refuse (NA with `rand_score_null_fit_unavailable`) whenever the null fit did not converge, is separated or sits
    on a bound: never reports a p-value from a degenerate fit, but the low-prevalence data sets where the score is most
    useful return NA more often (with two or three covariates and five or fewer events, the null design often
    separates some units).
  - (c) (a) without the zeroing: the separated units keep their rounding-level scores; T is then ordered by numerical
    noise on fully separated data (the p-value is meaningless but still exact).
  - (d) (a) with a relative threshold (e.g. 1e-6 times max |r|) instead of the absolute 1e-6: same on the data seen.
- **Evidence (2026-12-06, C++ via `sourceCpp` swap, 2 cores):** `test-randomization-score-statistic-incidence.R`:
  perfect and quasi separation by w (n = 40): every incidence class's score p-value is finite and <= 0.05; the refit
  statistic is NA for probit, log-binomial, both g-computation classes, both KK g-computation classes and the KK
  conditional logit (perfect separation). A null design separated by a covariate (y = 1{x1 > 0}): every logistic /
  probit / g-computation score is exactly 0 and the p-value is 1 (before the zeroing: 0.71 from noise; refit 0.16).
  On interior fits the zeroing changes nothing (the smallest |r| is far above 1e-6). The identity-binomial null fit
  of one simulated data set had boundary units (its sum of scores was -3.9, not 0); the test data set is interior.
  Null size (300 reps, n = 50) is in the plan's TODO-4 note.
- **Recommendation (Claude):** (a). It reports the limit of the score as the null fit approaches its supremum, which
  is the statistic's own definition, and keeps the score available exactly where the refit statistic fails.
- **Ruling:** (a) as built: accept a converged or stationary null fit the null design separates, zero scores with |r_i| < 1e-6 (all units separated gives p = 1), one-sided scores at a log / identity-link boundary null fit. 2026-12-06, owner (adopting Claude's recommendation).
- **Why:** owner: "do recommendations". No further reason recorded.
- **Rejected:** (b) refuse (NA) at degenerate null fits; (c) no zeroing; (d) relative threshold.
- **Raised:** 2026-12-06 by the plan TODO-4 agent (Claude).

<a id="DECISION-v1.1.0-TODO-300n"></a>
### DECISION-v1.1.0-TODO-300n: Score statistic of the hurdle Poisson / ZIP marginal estimands: the score along the estimand's gradient in the two treatment coefficients (as built), or an information-weighted direction?

- **TODO:** [v1.1.0-TODO-300](release_v1_1_0.md); plan
  `../new_feature_plans/v1_1_0/randomization_score_statistic_all_classes.md` TODO-5 (count), rule 4.
- **Context:** under `set_estimand("marginal_mean_diff")` or `"marginal_ratio"`, `InferenceCountHurdlePoisson` and
  `InferenceCountZeroInflatedPoisson` report the g-computation contrast of E[Y] at w = 1 vs 0, which moves with both
  treatment coefficients (count part beta_T, zero part gamma_T). Rule 4 says the score statistic is "the score in the
  direction of the class's reported estimand (the gradient of the estimand in the parameters)". Built
  (`count_null_unit_scores_cpp(direction = "marginal")`, `src/rand_score_count.cpp`): with a = (a_count, a_zero) the
  gradient of the mean difference at the w-free null fit, T(w) = a_count S_count(w) + a_zero S_zero(w), S the two
  treatment scores; the log ratio's gradient is a / mean E[Y], so both estimands give the same test. Any fixed
  direction keeps the test exact (a fixed function of w); only power and agreement with the refit statistic change.
  The refit statistic (the marginal estimate) is to first order a' I^-1 S, so its ordering of the redraws weights the
  two scores by their inverse information, which the raw gradient does not. The conditional estimand (the default) is
  not affected: it scores the count part's beta_T. The null fits use the package's C++ kernels even where the class's
  own fit is glmmTMB (`use_rcpp = FALSE`), as ruled for the robust classes in DECISION-v1.1.0-TODO-300j.
- **Options:**
  - (a) as built: the raw gradient a.
  - (b) information-weighted: T = a_count S_count / I_count + a_zero S_zero / I_zero, with each part's treatment
    information taken w-free (the per-unit null-fit information summed over all units, which is proportional to the
    expected information under any design with a fixed treated fraction); the realized-w information would make the
    direction depend on w (rule 3), so it cannot be used. Closer to the refit statistic; one more C++ quantity.
  - (c) score the count part's beta_T under every estimand (ignore rule 4 for these two classes).
- **Evidence:** scratch run 2026-12-06 (C++ via `sourceCpp` swap, 2 cores): 25 data sets, n = 60, Bernoulli, treatment
  lowering P(Y = 0) and raising the count rate together (effect 0 to 0.4), the same 199 supplied draws for every
  statistic, refit statistic = the class's marginal estimate (`compute_pval(..., estimand = "marginal_mean_diff")`).
  Correlation of p-values with the refit statistic's: hurdle Poisson gradient (a) 0.59, information-weighted (b) 0.997,
  count part only (c) 0.45; ZIP (a) 0.65, (b) 0.94, (c) 0.59. Rejection rate at 0.05 over the 25 sets (a / b / c /
  refit): hurdle 0.20 / 0.12 / 0.08 / 0.12, ZIP 0.20 / 0.16 / 0.16 / 0.08 (one DGP, 25 sets: not a power study). The
  (b) weights were computed in the test script from the null fit's per-unit expected information of each part
  (cross-part information ignored for ZIP); (a) is checked in `test-randomization-score-statistic-count.R` against a
  numeric gradient of the marginal mean contrast. Note: a verb call without `estimand =` uses the conditional
  estimand for both statistics even when the object's stored estimand is marginal (the call's estimate context,
  v1.1.0-TODO-299 TODO-6), so the marginal score is reached by `compute_pval(..., estimand = "marginal_mean_diff")`.
- **Recommendation (Claude):** (b): it is the statistic that orders the redraws like the class's own marginal estimate
  (cor 0.94-0.997 against 0.59-0.65), which is the plan's stated reason for the score's direction; implementing it
  is one more w-free quantity in `count_null_unit_scores_cpp()`. Keep (a) until the ruling; let plan TODO-10's
  calibration compare power if the owner wants evidence beyond this one DGP.
- **Ruling:** (b) information-weighted direction T = a_count S_count / I_count + a_zero S_zero / I_zero, each part's treatment information taken w-free from the null fit, computed in `count_null_unit_scores_cpp()`. 2026-12-06, owner (adopting Claude's recommendation).
- **Why:** owner: "do recommendations". No further reason recorded.
- **Rejected:** (a) the raw estimand gradient (built first; cor 0.59 / 0.65 with the refit statistic); (c) count part only under every estimand.
- **Raised:** 2026-12-06 by the plan TODO-5 agent (Claude).

<a id="DECISION-v1.1.0-TODO-300m"></a>
### DECISION-v1.1.0-TODO-300m: Score randomization CI conventions: all `r` draws at every delta (no sequential-MC stop), exact ties in the least-squares closed form, the hull of a non-connected acceptance set, infinite / radius ends, NA (no Wald fallback) on failure: accept as built?

- **TODO:** [v1.1.0-TODO-300](release_v1_1_0.md): **`type = "score"` randomization p-values for every inference class.**
  Plan: `../new_feature_plans/v1_1_0/randomization_score_statistic_all_classes.md` TODO-13 (score-based randomization
  CI), continuous part.
- **Context:** the score CI (`compute_ci(edi_randomization(statistic = "score"))`, `compute_rand_confidence_interval(type
  = "score")`; shared code `rand_score_confidence_interval()` in `R/EDI/R/inference_all_abstract_rand.R`) inverts the
  score p-value of H_delta: y(1) = y(0) + delta on one set of `r` draws. The least-squares classes (OLS, Lin, KK OLS)
  have r(delta) = r0 - delta M w, so the acceptance set is solved exactly in C++ (`rand_score_linear_ci_cpp()`, a sweep
  of the B crossing points delta_b = c_b / d_b); robust and quantile regression (and KK) search with one null fit per
  delta. Five places where the default CI's conventions do not carry over unchanged:
  1. **Sequential-MC early stop.** The default CI stops drawing early during its bisection (DECISION-v1.1.0-TODO-268
     (b)), because each delta there costs `r` refits. A score delta costs one null fit plus a crossprod over the draws,
     so stopping early saves nothing measurable; as built every delta uses all `r` draws (no MC noise between deltas,
     and the closed form needs the full set anyway).
  2. **Ties in the closed form.** The p-value counts a draw within `EDI_TIE_REL_TOL` (1.5e-8) x scale of the observed
     statistic as a tie in both tails. The closed form counts ties exactly at the crossing points (zero width). The two
     differ only within about 1.5e-8 x scale / |d_b| of an endpoint: the closed-form endpoint can sit that far inside the
     tolerance-based one. Draws constant in delta (|d_b| at rounding level, e.g. a redraw equal to w) use the tolerance.
  3. **Non-connected acceptance set.** p(delta) is a step function and need not be unimodal (d_b can have either sign
     with covariates). The closed form reports the hull [min, max] of the accepted set (n_components is returned by the
     C++; 1 in every test data set). The search expands outward with a two-step look-ahead and so finds the outermost
     crossing it sees, approximately the hull.
  4. **Unbounded ends.** When the test cannot reject far out (e.g. 2 / (r + 1) >= alpha), the closed form returns
     -Inf / Inf (exact). The search returns the search-radius boundary with a message, as the default CI does.
  5. **Search failure.** With `on_search_failure = "fallback"` (the default) the default CI returns the Wald interval;
     the score CI returns NA with a warning instead (`"error"` raises the classed error; `"na"` is NA). Rationale: the
     verb would otherwise report a Wald interval under a score spec. Failure needs no accepted delta near the estimate,
     which did not happen in any simulated data set.
- **Options:**
  - (a) as built (all five above).
  - (b) turn the sequential-MC stop on for the score CI too (item 1): endpoints get MC noise between deltas and the
    closed form would have to be dropped for least squares; no measurable time saved.
  - (c) report the connected component containing the estimate instead of the hull (item 3): shorter in the rare
    non-connected case, but then the interval excludes deltas the test accepts.
  - (d) give the closed form the p-value's tie window (item 2): endpoints move by ~1e-8 x scale; more code, no
    practical difference.
  - (e) Wald fallback on search failure (item 5), with `procedure_used()` naming it as for the default CI.
- **Evidence:** test file `R/package_tests/testthat_bulk/test-randomization-score-statistic-continuous-ci.R`: the closed
  form's endpoints are exact against `compute_score_rand_pval(delta)` at +-1e-6, agree with the search within 0.01,
  and agree with brute-force grid inversion; see the plan's "Continuous part done 2026-12-06" note for coverage and
  width.
- **Recommendation (Claude):** (a).
- **Ruling:** (a) as built, all five items. Item 1 is a recorded exception to DECISION-v1.1.0-TODO-268 (b) (early stop for every statistic): the score CI uses all `r` draws at every delta, because a delta costs one null fit plus a crossprod and the least-squares closed form needs the full draw set; score p-values themselves still follow 268 (b). 2026-12-06, owner (adopting Claude's recommendation).
- **Why:** owner: "do recommendations". No further reason recorded.
- **Rejected:** (b) sequential-MC stop for the score CI; (c) connected component containing the estimate; (d) tie window in the closed form; (e) Wald fallback on search failure.
- **Raised:** 2026-12-06 by the plan TODO-13 agent (Claude).

<a id="DECISION-v1.1.0-TODO-300l"></a>
### DECISION-v1.1.0-TODO-300l: `InferenceCountHurdlePoisson` and `InferenceCountZeroInflatedPoisson` carry the estimand tag `log_rate_ratio_marginal` while their default estimand is the count part's conditional coefficient: retag them `log_rate_ratio_conditional`?

- **TODO:** [v1.1.0-TODO-300](release_v1_1_0.md): **`type = "score"` randomization p-values for every inference class.**
  Plan: `../new_feature_plans/v1_1_0/randomization_score_statistic_all_classes.md` TODO-5 (count); the TODO-2 audit's
  class table flagged it ("check the tag in TODO-5").
- **Context:** `EDI_INFERENCE_ESTIMAND_TAGS` (`R/EDI/R/inference_class_registry.R` ~L2191 and ~L2202) tags both classes
  `log_rate_ratio_marginal`. Their `compute_estimate()` under the default `estimand = "conditional"` returns the count
  submodel's treatment coefficient: for the hurdle, the log rate ratio of the zero-truncated count part (conditional on
  clearing the hurdle); for ZIP, the log rate ratio of the Poisson component (the non-structural-zero subpopulation).
  Neither is the effect on E[Y]; the marginal estimands (`marginal_mean_diff`, `marginal_ratio`) exist only through
  `set_estimand()`, a per-object setting, while the tag is per class. Their siblings with the same conditional
  coefficient, `InferenceCountHurdleNegBin` and `InferenceCountZeroInflatedNegBin`, are tagged
  `log_rate_ratio_conditional`. The comment above the tag list (~L2135) still says zero-inflated / hurdle classes were
  left untagged (NA) on purpose, which no longer matches the list. The tag is read by `infer_inference_estimand_type()`
  (InferenceSuite grouping and plot scale, `inference_suite.R`) and the bootstrap estimand lookup
  (`inference_all_abstract_non_param_boot.R` ~L1694). The score statistic built in plan TODO-5 does not read the tag
  (it scores the object's current estimand), so nothing there depends on this ruling.
- **Options:**
  - (a) retag both `log_rate_ratio_conditional` (matches the default estimand and the NB siblings); InferenceSuite then
    groups them with the conditional count classes. One-line registry change plus the stale comment; any test or golden
    output that lists tags changes.
  - (b) keep `log_rate_ratio_marginal`: the tag stays wrong for the default estimand; suite comparisons put a
    conditional coefficient beside the marginal Poisson / NegBin rate ratios.
  - (c) remove both entries (NA, "no single agreed scalar target"), as the comment intended: the suite then treats them
    as untagged.
  - (d) make the tag follow the object's estimand: `infer_inference_estimand_type()` takes a generator, not an object,
    so this is a larger change to every caller.
- **Evidence:** read from the code 2026-12-06 (class roxygen "Under the default `estimand = "conditional"`, the reported
  treatment effect is the coefficient from the conditional (truncated, Y > 0) count component"; `za_poisson_estimand_estimate()`).
  Not changed here (the task said not to change estimand metadata without a ruling).
- **Recommendation (Claude):** (a), and fix the stale comment.
- **Ruling:** (a) retag both classes `log_rate_ratio_conditional` in `EDI_INFERENCE_ESTIMAND_TAGS` and fix the stale comment above the tag list. 2026-12-06, owner (adopting Claude's recommendation).
- **Why:** owner: "do recommendations". No further reason recorded.
- **Rejected:** (b) keep `log_rate_ratio_marginal`; (c) remove the tags (NA); (d) tag follows the object's estimand.
- **Raised:** 2026-12-06 by the plan TODO-5 agent (Claude).

<a id="DECISION-v1.1.0-TODO-300k"></a>
### DECISION-v1.1.0-TODO-300k: KK one-likelihood score statistic: null fit on the design's fixed pairs-plus-reservoir layout (as built), even where the class's own fit drops a one-armed reservoir?

- **TODO:** [v1.1.0-TODO-300](release_v1_1_0.md): **`type = "score"` randomization p-values for every inference class.**
  Plan: `../new_feature_plans/v1_1_0/randomization_score_statistic_all_classes.md` TODO-3 (continuous).
- **Context:** `InferenceContinKKOLSOneLik`, `...KKRobustRegrOneLik` and `...KKQuantileRegrOneLik` fit one stacked
  model: pair-difference rows `[0 | 1 | x_T - x_C]` and reservoir rows `[1 | w | x]`. Which layout the class fits
  depends on the reservoir's arm counts (`nRT > 0 && nRC > 0`): with a one-armed reservoir it fits the pairs only.
  Those counts change with w, so a null fit that copied the observed layout would make the scores depend on the
  realized assignment (plan rule 3). Built: `kk_stacked_null_design_cpp()` picks the layout from the design's
  structure only: pairs + reservoir (reservoir intercept) whenever both matched and unmatched units exist, pairs only
  (no intercept) when every unit is matched, `[1 | X]` when none is; pair rows in a fixed orientation (lower-indexed
  unit minus the other). A pair id held by other than two units is treated as reservoir.
- **Options:**
  - (a) as built: layout from the design structure; exact on fixed-pair designs; on data whose observed reservoir is
    one-armed the null model has reservoir rows the class's own fit does not use.
  - (b) copy the observed layout: matches the class's fit on every data set, but the scores then depend on w when a
    redraw would change the reservoir's arm counts (not exact; the effect is small and only on one-armed reservoirs).
- **Evidence:** tests (`test-randomization-score-statistic-continuous.R`): with a two-armed reservoir, sum(w r) equals
  the class's own stacked null treatment score (OLS 1e-9, M-robust vs `MASS::rlm` 1e-4, median QR vs `quantreg`'s dual
  1e-8); flipping w within pairs and redrawing the reservoir leaves r unchanged (1e-10).
- **Recommendation (Claude):** (a).
- **Ruling:** (a) as built: layout from the design structure (exact). 2026-12-06, owner (adopting Claude's recommendation).
- **Why:** owner: "do (a)". No further reason recorded.
- **Rejected:** (b) copy the observed layout (w-dependent, not exact).
- **Raised:** 2026-12-06 by the plan TODO-3 agent (Claude).

<a id="DECISION-v1.1.0-TODO-300j"></a>
### DECISION-v1.1.0-TODO-300j: Robust-regression score statistic: scale and estimator of the null fit (MAD of the null fit, the C++ IRLS for both backends; as built)?

- **TODO:** [v1.1.0-TODO-300](release_v1_1_0.md); plan TODO-3 (continuous).
- **Context:** for `InferenceContinRobustRegr` and `InferenceContinKKRobustRegrOneLik` the score of beta_T at the null
  is sum_i w_i psi(e_i / s) / s. Built (`robust_null_unit_scores_cpp()`, `src/fast_robust_regression.cpp`): the null
  fit is the package's C++ IRLS on the design without the treatment column (least-squares start; Huber psi with the
  MAD re-estimated every iteration for `"M"`; bisquare with the MAD of the least-squares start held fixed for `"MM"`,
  exactly the kernel's `"MM"`, which has no S-estimator start); s is that fit's final MAD (floored at 1e-10 on an
  exact fit), r_i = psi(e_i / s). The same C++ fit is used when the class's own fit is `MASS::rlm` (`use_rcpp = FALSE`).
  A null fit that does not converge gives NA (null fit unavailable).
- **Options:**
  - (a) as built.
  - (b) s from the observed (full) fit: depends on w, so the statistic is not a fixed function of w (rule 3); rejected
    on validity grounds unless the owner wants it as an approximation.
  - (c) `MASS::rlm` for the null fit when `use_rcpp = FALSE` (an R / MASS fit; against plan rule 5).
  - (d) a different fixed scale (e.g. the MAD of the least-squares null residuals for `"M"` too, Huber's proposal 2):
    any w-free scale keeps the test exact; only power changes.
- **Evidence:** the C++ null fit matches `MASS::rlm(method = "M", scale.est = "MAD")` to 1e-5 and an R bisquare IRLS
  to 1e-5; X_null' psi = 0 at the fit; numeric derivative of -sum rho((e - w b) / s) at 0 equals sum(w psi) / s (1e-5).
- **Recommendation (Claude):** (a).
- **Ruling:** (a) as built: s = the null fit's MAD, C++ IRLS for both backends. 2026-12-06, owner (adopting Claude's recommendation).
- **Why:** owner: "do (a)". No further reason recorded.
- **Rejected:** (b) scale from the full fit (w-dependent); (c) `MASS::rlm` null fit for `use_rcpp = FALSE`; (d) another fixed scale.
- **Raised:** 2026-12-06 by the plan TODO-3 agent (Claude).

<a id="DECISION-v1.1.0-TODO-300i"></a>
### DECISION-v1.1.0-TODO-300i: `InferenceContinKKQuantileRegrOneLik` with pairs at tau != 0.5: refuse the score statistic (as built), or another null?

- **TODO:** [v1.1.0-TODO-300](release_v1_1_0.md); plan TODO-3 (continuous).
- **Context:** the class's pair rows are treated-minus-control differences d_k = s_k (y_a - y_b), s_k = w_a - w_b.
  Without the treatment column their check loss rho_tau(s_k e_k) is the same for both signs only at tau = 0.5, so for
  tau != 0.5 the null fit (and the scores) would depend on which unit of each pair was treated, i.e. on w (rule 3).
  Built: with pairs and tau != 0.5 the score statistic raises `edi_unsupported_procedure` (reason
  `rand_score_kk_quantile_requires_median`); designs with no pairs, and tau = 0.5, are offered.
- **Options:**
  - (a) as built: refuse.
  - (b) a symmetrized null: pair rows at tau = 0.5 (absolute loss), reservoir rows at tau; w-free and exact, but it
    tests a different model from the class's.
  - (c) the observed orientation (w-dependent): approximate, documented as such.
- **Evidence:** the KK quantile class at tau = 0.3 on a KK14 design refuses through the verb (test).
- **Recommendation (Claude):** (a); the class's pair rows at tau != 0.5 do not estimate a treatment effect at tau
  anyway (the tau-quantile of a symmetric difference is not 0 under the null).
- **Ruling:** (a) as built: refuse (`rand_score_kk_quantile_requires_median`). 2026-12-06, owner (adopting Claude's recommendation).
- **Why:** owner: "do (a)". No further reason recorded.
- **Rejected:** (b) symmetrized null (pairs at tau = 0.5); (c) observed orientation, approximate.
- **Raised:** 2026-12-06 by the plan TODO-3 agent (Claude).

<a id="DECISION-v1.1.0-TODO-300h"></a>
### DECISION-v1.1.0-TODO-300h: Quantile-regression score statistic: quantreg for the null fit, and minimum-norm rank scores for tied units on the fit (as built)?

- **TODO:** [v1.1.0-TODO-300](release_v1_1_0.md); plan TODO-3 (continuous).
- **Context:** `InferenceContinQuantileRegr` and `InferenceContinKKQuantileRegrOneLik` use Koenker's rank-score
  statistic: r_i = a_i - (1 - tau), a the regression rank scores (the dual of the null quantile fit), i.e.
  tau - 1{y_i < q_null(x_i)} off the fit. Two calls:
  (1) the null fit is `quantreg::rq.fit(method = "br")` (Fortran simplex), as the classes' own fits; EDI has no C++
  quantile-regression solver, so plan rule 5 (numerics in C++) holds for the scores (`quantile_null_rank_scores_cpp()`)
  but not for the null fit (the TODO-2 audit's open point).
  (2) the units the fit interpolates (zero residuals): with exactly rank(X) of them the dual is unique (equal to
  quantreg's); with more (tied responses, discrete y, exact fits) it is not. Built: those units' scores are the
  minimum-norm solution of X_B' r_B = -X_N' r_N, clipped to [tau - 1, tau]; tied units on the fit get one common value,
  and a unit on the fit with nothing constraining it scores 0.
- **Options:**
  - (a) as built.
  - (b) quantreg's own dual (`fit$dual - (1 - tau)`): one vertex of the dual set, which depends on the solver's path
    (row order); still w-free and exact.
  - (c) score every unit on the fit 0 (simplest; X_null' r = 0 no longer holds, still exact).
  - (d) write a C++ quantile-regression solver for the null fit (strict rule 5; about a week; one fit per p-value, so
    no speed gain).
- **Evidence:** the C++ scores equal quantreg's dual minus (1 - tau) to 1e-8 at tau = 0.5 and 0.3 on continuous data;
  on rounded (tied) data the basic set exceeds the rank, the scores stay in [tau - 1, tau], X_null' r = 0 to 1e-8 and
  tied units on the fit share one value. Every option is a fixed function of w, so the test stays exact; only power
  differs.
- **Recommendation (Claude):** (a), keeping quantreg for the null fit.
- **Ruling:** (a) as built: `quantreg::rq.fit(method = "br")` for the null fit, an accepted exception to plan rule 5 (one fit per p-value, not per draw; the scores are C++); minimum-norm rank scores clipped to [tau - 1, tau] for units on the fit. 2026-12-06, owner (adopting Claude's recommendation).
- **Why:** owner: "do (a)". No further reason recorded.
- **Rejected:** (b) quantreg's own dual (row-order dependent); (c) score units on the fit 0; (d) a C++ quantile solver.
- **Raised:** 2026-12-06 by the plan TODO-3 agent (Claude).

<a id="DECISION-v1.1.0-TODO-300g"></a>
### DECISION-v1.1.0-TODO-300g: Score randomization for the stereotype logit: refuse, or how to get phi without using w?

- **TODO:** [v1.1.0-TODO-300](release_v1_1_0.md): **`type = "score"` randomization p-values for every inference class.**
  Plan: `../new_feature_plans/v1_1_0/randomization_score_statistic_all_classes.md` TODO-2 audit (class table) and
  TODO-6 (ordinal).
- **Context:** in `InferenceOrdinalStereotypeLogitRegr` the category scores phi multiply the linear predictor, so the
  treatment score at beta_T = 0 is sum_i w_i r_i with r_i a phi-weighted residual, sum_k phi_k (1{y_i = k} - p_ik).
  At beta_T = 0 phi is not identified (the
  registry's `stereotype_np` note: the likelihood is flat in phi there). Taking phi from the full (unrestricted) fit
  makes the scores depend on the realized w, which breaks exactness (plan rule 3).
- **Options:**
  - (a) refuse `type = "score"` for this class (classed `edi_unsupported_procedure`); the refit statistic stays.
  - (b) fix phi at equally spaced scores (phi_k = (k - 1) / (K - 1)): w-free and exact; the statistic is then the
    adjacent-category / linear-by-linear trend score, so it targets a trend alternative, not the stereotype fit's
    direction; document it as such.
  - (c) take phi from a w-free source (for example a fit with the treatment column removed, where phi multiplies the
    covariates only): w-free, but phi is still weakly identified with few or no covariates and undefined with none.
- **Evidence:** the registry flags the point as non-regular (`inference_class_registry.R`, `stereotype_np`); the
  kernel's total score `get_stereotype_logit_score_cpp` (`src/fast_stereotype_logit.cpp:861`) needs phi as input.
  - (d) sup over phi: T(w) = max over phi of the standardized score, which for the treatment-only null reduces to a
    Pearson-type statistic of the 2 x K table of w by y. A fixed function of w given the data, so exact; tests every
    direction at once; one null fit (intercepts and covariates), no phi estimate needed.
- **Correction (Claude, 2026-12-06, after the owner asked "why refuse?"):** the class does have a score. The score for
  beta_T at the null is r_i = phi_{y_i} - sum_k phi_k p_ik, and exactness needs only phi taken from a fit that does not
  use w. The null model (treatment column dropped) still identifies phi through the covariates: the predictor is
  phi_k x'beta, so phi is lost only when there are no covariates, or the covariates carry almost no signal. "Not
  identified at beta_T = 0" holds only in that case, not in general.
- **Ruling:** offer the score statistic. With covariates, (c): phi from the null fit with the treatment column
  dropped, r_i = phi_{y_i} - sum_k phi_k p_ik. With no covariates (or a null fit that does not determine phi), (d):
  the maximum standardized score over phi (about a Pearson chi-square of w by y). Not refused. 2026-12-06, owner
  (adopting Claude's revised recommendation).
- **Why:** owner: "do recommendation".
- **Rejected:** (a) refuse; (b) equally spaced phi as the no-covariate fallback.
- **For plan TODO-6:** define "does not determine phi" concretely (e.g. null-fit convergence and a phi standard error
  bound) and test both branches; (d) is a fixed function of w given the data, so it stays exact.
- **Raised:** 2026-12-06 by the plan TODO-2 audit agent (Claude); corrected by Claude the same day.

<a id="DECISION-v1.1.0-TODO-300f"></a>
### DECISION-v1.1.0-TODO-300f: Score randomization CI (plan TODO-13): continuous only, or also the AFT survival classes?

- **TODO:** [v1.1.0-TODO-300](release_v1_1_0.md): **`type = "score"` randomization p-values for every inference class.**
  Plan: `../new_feature_plans/v1_1_0/randomization_score_statistic_all_classes.md` rule 2 and TODO-13.
- **Context:** rule 2 limits `delta != 0` (and so the TODO-13 score CI) to continuous classes, on the ground that
  nonlinear coefficients have no sharp null. The audit found one more family where the sharp null is exactly the
  estimand: the Weibull AFT classes (`InferenceSurvivalWeibullRegr`, `InferenceSurvivalKKWeibullMarginal`, the normal
  and log-gamma frailty OneLik classes). Their estimand is a log time ratio, and "treated times are control times
  times exp(delta)" is a sharp null on log T that EDI's default randomization CI already inverts
  (`transform_responses = "log"` for survival; censoring times are shifted with the event times, the existing
  assumption). The other transform nulls do not qualify: count log shifts are rounded (approximate), proportion
  logit shifts of y are not the beta / fractional-logit coefficient, and Cox log hazard ratios are on another axis
  (`EDI_LOG_HAZARD_RATIO_INFERENCE_CLASSES`).
- **Options:**
  - (a) continuous only (rule 2 as written);
  - (b) continuous plus the four AFT survival classes: one null fit per delta with the treated times shifted by
    exp(delta), as for continuous; same search code;
  - (c) (b) plus the proportion logit-shift classes, documented as a CI on the logit-shift scale, not the coefficient.
- **Cost:** (b) adds the survival classes to TODO-13's tests (censoring under the shift, general censoring through
  `randomization_null_censoring_bounds()`); the score kernels exist (`get_weibull_regression_score_cpp`,
  `get_weibull_frailty_score_cpp`, `get_clayton_weibull_aft_score_cpp`).
- **Ruling:** (b) TODO-13's score randomization CI covers the continuous classes plus the four Weibull AFT survival
  classes, using the log-time shift (treated times times exp(delta), censoring times shifted with them). 2026-12-06,
  owner.
- **Amended 2026-12-06 (owner: "amend the 300f ruling to include the proportion classes this way"):** also the
  proportion classes, on the logit-shift sharp null logit(y_i(1)) = logit(y_i(0)) + delta. The CI is reported for
  delta and, mapped, for the sample mean difference: under each delta both potential outcomes of every unit are
  imputed, tau(delta) = mean(y(1) - y(0)) is strictly increasing in delta, so [delta_lo, delta_hi] maps to
  [tau(delta_lo), tau(delta_hi)] (valid under a constant logit shift, the same kind of assumption as the additive
  continuous CI). Not mapped to the beta / fractional-logit coefficient (not guaranteed monotone). Classes:
  `InferencePropBetaRegr`, `InferencePropFractionalLogit`, `InferencePropZeroOneInflatedBetaRegr`,
  `InferencePropGCompMeanDiff`, `InferencePropQuantileRegr`, `InferencePropKKQuantileRegrOneLik` (the two quantile
  classes' logit-scale estimand is delta itself). Refused when any y is exactly 0 or 1 (no logit), as the default
  randomization CI already does (v1.0.5-TODO-119). Option (c) was first rejected on Claude's mistaken framing that it
  gave only "a CI on the logit-shift scale, not the coefficient"; the mean-difference mapping corrects that.
- **Amended again 2026-12-06 (owner: "can't we also allow count classes even though they're approximate? Just
  document it as approximate?"):** also the count classes, on the log-scale shift the default randomization CI already
  uses: treated counts y(1) = round(y(0) exp(delta)) (`inference_all_abstract_rand.R` ~L1648). Before rounding the
  multiplicative shift makes the mean ratio exactly exp(delta), so delta is the log rate ratio itself; documented as
  **approximate** because of the rounding and because zero counts never move under a multiplicative shift (with many
  zeros the null is a poor model of a rate change). Classes: `InferenceCountPoisson`, `InferenceCountQuasiPoisson`,
  `InferenceCountRobustPoisson`, `InferenceCountNegBin`, `InferenceCountKKCondPoissonOneLik`,
  `InferenceCountKKGLMM`, `InferenceCountPoissonKKGEE`, and the hurdle / zero-inflated classes on their count-part
  (conditional) estimand.
- **Why:** owner: "include the log-time shift for rand ci's".
- **Rejected:** (a) continuous only; (c) also the proportion logit-shift classes.
- **Raised:** 2026-12-06 by the plan TODO-2 audit agent (Claude).

<a id="DECISION-v1.1.0-TODO-300e"></a>
### DECISION-v1.1.0-TODO-300e: Score randomization on replay designs: refuse for every class, only for pair-reading classes, or recompute per pairing?

- **TODO:** [v1.1.0-TODO-300](release_v1_1_0.md): **`type = "score"` randomization p-values for every inference class.**
  Plan: `../new_feature_plans/v1_1_0/randomization_score_statistic_all_classes.md` rule 3 and TODO-2 audit (design
  table).
- **Context:** `DesignSeqOneByOneKK21` / `KK21stepwise` with `condition_on_ws_for_rand_tests = FALSE` replay the
  design per draw and form new pairs (`m_mat`). The shared guard in `private$compute_score_rand_pval()`
  (`inference_all_abstract_rand.R` ~L1456, v1.1.0-TODO-296) refuses the score statistic there for **every** class,
  before drawing. That is required for classes whose scores read the pairs (KK CLMM / GLMM / GEE / conditional /
  stratified-by-pair / compound, CMH-type block strata), but not for classes whose model ignores the pairs (e.g.
  `InferenceContinOLS`, `InferenceIncidLogRegr`, `InferenceIncidKKGCompRiskDiff`, `InferenceIncidKKModifiedPoisson`,
  `InferenceSurvivalKKLWACoxPHOneLik`, `InferenceSurvivalKKWeibullMarginal`): their r depends on y and X only, so
  T(w) = sum w_i r_i is a fixed function of w and the replay test stays exact. Checked 2026-12-06: the guard refuses on
  both replay designs on all three paths (old method, verb, calibration alias).
- **Options:**
  - (a) keep the blanket refusal (status quo): simplest; replay-design users of pair-free classes lose the score type.
  - (b) a per-class flag (e.g. a private `rand_score_uses_design_pairs`, TRUE by default for KK-design-only classes):
    refuse only when it is TRUE; pair-free classes run on replay designs (and on supplied `m_mat` / `m_vec`, ignoring
    them).
  - (c) (b), and for pair-reading classes refit the null model once per distinct replayed pairing (rule 3's other
    route): exact, but costs up to r null fits per p-value, so most of the speed is lost.
- **Ruling:** (a) keep refusing on both replay designs: `DesignSeqOneByOneKK21` and `DesignSeqOneByOneKK21stepwise`
  with `condition_on_ws_for_rand_tests = FALSE`, for every class; supplied draws carrying their own pairings
  (`m_mat` / `m_vec`) stay refused. 2026-12-06, owner. First ruled "only refuse the KK21stepwise. The KK21 should be
  allowed even though it's approximate. That should be documented"; revised the same day after the evidence below:
  "maybe reject KK21 as well. 15-55% is too low."
- **Why:** owner: "15-55% is too low."
- **Evidence (Claude, 2026-12-06):** KK21 replays reproduced the observed pairing in only 15-55% of 20 draws (3 seeds,
  n = 50, two covariates; KK21stepwise 5-20%). Open question: KK21's roxygen says that under the sharp null of no
  effect its pairs do not depend on w, which would make every replay reproduce the observed pairs; why they differ
  (replay seeds driving other randomness in the matching, or a w-dependence) is not yet explained.
- **Code:** the guard in `private$compute_score_rand_pval()` is unchanged from TODO-1 (refuse when the design replays,
  before any draw). A same-day KK21stepwise-only version was reverted.
- **Rejected:** allowing KK21 replay as approximate; (b) per-class flag; (c) per-pairing null refits.
- **Raised:** 2026-12-06 by the plan TODO-2 audit agent (Claude).

- **Amended 2026-12-10 (owner, [DECISION-v1.0.7-TODO-229](#DECISION-v1.0.7-TODO-229)):** KK21 replay is ungated for every class at delta = 0; KK21stepwise still refuses.

<a id="DECISION-v1.1.0-TODO-300d"></a>
### DECISION-v1.1.0-TODO-300d: Score randomization for the model-free and rank classes: refuse, or offer a canonical score?

- **TODO:** [v1.1.0-TODO-300](release_v1_1_0.md): **`type = "score"` randomization p-values for every inference class.**
  Plan: `../new_feature_plans/v1_1_0/randomization_score_statistic_all_classes.md` TODO-2 audit (class table, "Refuse
  candidates").
- **Context:** 18 of the 84 in-scope classes have no model with a treatment parameter, so "the score at the null fit"
  has no class-specific meaning: `InferenceAllSimpleAverageDiff`, `InferenceAllSimpleMeanDiffPooledVar`,
  `InferenceAllSimpleWilcox`, `InferenceBaiAdjustedTKK14`, `InferenceBaiAdjustedTKK21`, `InferenceIncidWald`,
  `InferenceIncidNewcombeRiskDiff`, `InferenceIncidMiettinenNurminenRiskDiff`, `InferenceIncidCMH`,
  `InferenceIncidExtendedRobins`, `InferenceIncidKKNewcombeRiskDiff`, `InferenceOrdinalRidit`,
  `InferenceOrdinalJonckheereTerpstraTest`, `InferenceOrdinalPairedSignTest`, `InferenceSurvivalLogRank`,
  `InferenceSurvivalGehanWilcox`, `InferenceSurvivalKMDiff`, `InferenceSurvivalRestrictedMeanDiff`. Most already use a
  cheap statistic: a difference in means (equal, up to the factor n_T, to sum w_i (y_i - ybar) when n_T is fixed), a
  rank statistic, or (log-rank, Gehan) a difference of martingale residuals from a w-free pooled fit, which already is
  a score statistic. KM-median and RMST differences have no score; the log-rank score would test a different direction.
  The plan already leaves ridit / JT / sign as they are (TODO-6).
- **Options:**
  - (a) refuse (classed `edi_unsupported_procedure`, reason `rand_score_statistic_not_offered`, the TODO-1 default for
    a class without the hook); calibration keeps `rand` only for them.
  - (b) offer a canonical score so every class answers `statistic = "score"`: centred y for the mean-difference and
    risk-difference classes, the class's own rank / ridit / martingale scores for the rank and log-rank classes, and
    refuse only KM median and RMST. Uniform for calibration (TODO-10), but mostly a second name for the default.
  - (c) (a), but alias the mean-difference classes (where the score equals the default up to n_T) so the verb returns
    the default statistic's p-value with a note.
- **Ruling:** (a) refuse: the 18 classes with no model behind them do not get the score hook and refuse
  `statistic = "score"` with `edi_unsupported_procedure` (reason `rand_score_statistic_not_offered`); calibration keeps
  only the default `rand` statistic for them. 2026-12-06, owner.
- **Why:** owner: "refuse the score test for models that don't have a model".
- **Rejected:** (b) a canonical score for every class; (c) aliasing the mean-difference classes to the default.
- **Raised:** 2026-12-06 by the plan TODO-2 audit agent (Claude).

<a id="DECISION-v1.1.0-TODO-300c"></a>
### DECISION-v1.1.0-TODO-300c: Score randomization: add `type` to the old `compute_rand_two_sided_pval()` on every class now, or per family?

- **TODO:** [v1.1.0-TODO-300](release_v1_1_0.md): **`type = "score"` randomization p-values for every inference class.**
  Plan: `../new_feature_plans/v1_1_0/randomization_score_statistic_all_classes.md` TODO-1 (shared plumbing).
- **Context:** classes that inherit `InferenceRand`'s method (e.g. `InferenceOrdinalPropOddsRegr`) have no `type`
  argument, so `compute_rand_two_sided_pval(type = "score")` gives R's "unused argument" error instead of a classed
  refusal. The verb `compute_pval(edi_randomization(statistic = "score"))` already refuses with
  `edi_unsupported_procedure`. The old method is removed in v1.1.0-TODO-299 Phase 4.
- **Options:**
  - (a) leave it: each family step (plan TODO-3 to TODO-9) adds the argument with its hook; Phase 4 removes the old
    method anyway;
  - (b) add `type` to `InferenceRand`'s method now so every class refuses with the classed condition.
- **Ruling:** (a) do nothing: no `type` argument added to the old method; the verb's `edi_unsupported_procedure`
  refusal is the supported behaviour, and v1.1.0-TODO-299 Phase 4 removes the old method. 2026-12-06, owner.
- **Why:** owner: "do nothing" (the old method goes away in v1.1.0, DECISION-v1.1.0-TODO-299b).
- **Rejected:** (b) add `type` to `InferenceRand`'s method now.
- **Raised:** 2026-12-06 by the TODO-1 agent (Claude).

<a id="DECISION-v1.1.0-TODO-300b"></a>
### DECISION-v1.1.0-TODO-300b: Score randomization: keep the temporary R per-unit CLMM scores until the owner's build lands the C++ export?

- **TODO:** [v1.1.0-TODO-300](release_v1_1_0.md): **`type = "score"` randomization p-values for every inference class.**
  Plan: `../new_feature_plans/v1_1_0/randomization_score_statistic_all_classes.md` TODO-1 (shared plumbing).
- **Context:** the per-unit CLMM scores now have an `EDI_CORE_ONLY` C++ core plus Rcpp export
  (`R/EDI/src/fast_ordinal_clmm.cpp`, `fast_ordinal_clmm_unit_scores_cpp()`), verified via `sourceCpp` (within 7e-15 of
  R; sum equals the kernel's total score within 4.4e-14; 72 p-values identical). It is not in the installed build:
  that needs `Rcpp::compileAttributes()` and the owner's build. Until then `clmm_unit_scores_r()` in
  `inference_ordinal_KK_clmm_abstract.R` computes them in R, which the 2026-12-02 rule (numerics in C++) disallows long-term.
- **Options:**
  - (a) keep the R fallback until the build, then delete it (built this way);
  - (b) no fallback: the CLMM score type fails until the build.
- **Ruling:** (b) no R fallback; the C++ export lands before the push. 2026-12-06, owner.
- **Why:** owner: "don't keep R, we will implement the c++ now before pushing".
- **Done the same day:** `clmm_unit_scores_r()` and `edi_rcpp_export_available()` deleted; `clmm_score_residuals()`
  calls `fast_ordinal_clmm_unit_scores_cpp()` only; `Rcpp::compileAttributes()` run; the C++ check in
  `test-randomization-score-statistic-shared-plumbing.R` compares against a test-only R reference, no skip. Needs the
  owner's build.
- **Rejected:** (a) keep the R fallback until the build.
- **Raised:** 2026-12-06 by the TODO-1 agent (Claude).

<a id="DECISION-v1.1.0-TODO-300a"></a>
### DECISION-v1.1.0-TODO-300a: Score randomization: keep the KK CLMM refusal reason names or move them to the generic names?

- **TODO:** [v1.1.0-TODO-300](release_v1_1_0.md): **`type = "score"` randomization p-values for every inference class.**
  Plan: `../new_feature_plans/v1_1_0/randomization_score_statistic_all_classes.md` TODO-1 (shared plumbing).
- **Context:** the shared `private$compute_score_rand_pval()` uses `rand_score_requires_fixed_pairs` and
  `rand_score_null_fit_unavailable`. The KK CLMM classes override them (`private$rand_score_reasons`) to keep
  `kk_clmm_score_rand_requires_fixed_pairs` and `kk_clmm_score_null_fit_unavailable`, which two existing tests assert.
- **Options:**
  - (a) keep both sets (built this way);
  - (b) move CLMM to the generic names and update the two tests (one name set for every class).
- **Ruling:** (a) keep both sets: the KK CLMM classes keep `kk_clmm_score_rand_requires_fixed_pairs` and
  `kk_clmm_score_null_fit_unavailable` via `private$rand_score_reasons`; every other class uses the generic
  `rand_score_requires_fixed_pairs` / `rand_score_null_fit_unavailable`. 2026-12-06, owner.
- **Why:** owner: "keep both". No further reason recorded.
- **Rejected:** (b) move CLMM to the generic names and update the two tests.
- **Raised:** 2026-12-06 by the TODO-1 agent (Claude).

<a id="DECISION-v1.1.0-TODO-299ap"></a>
### DECISION-v1.1.0-TODO-299ap: Once the studentized statistic exists, which default randomization statistic wins on the weak-null classes: score (300w) or studentized (289b)?

- **TODO:** [v1.1.0-TODO-299](release_v1_1_0.md) Phase 5 (`../new_feature_plans/v1_1_0/unified_procedure_api.md` §14,
  fourth default flip: the studentized statistic default of v1.1.0-TODO-289, plan
  `studentized_randomization_test_weak_null.md` TODO-8).
- **Context:** [DECISION-v1.1.0-TODO-289b](COMPLETED_DECISIONS.md#DECISION-v1.1.0-TODO-289b) (2026-12-01) makes
  `"studentized"` the default for the weak-null ("Yes") classes once it exists;
  [DECISION-v1.1.0-TODO-300w](COMPLETED_DECISIONS.md#DECISION-v1.1.0-TODO-300w) (2026-12-11) made the score
  statistic the default everywhere it runs. A class can have only one default. The studentized statistic is not built
  yet (plan TODO-2 to TODO-7), so nothing changes today.
- **Options:**
  - (a) Studentized wins on the classes 289b names: where it applies, `statistic = "auto"` resolves to
    `"studentized"`; score stays the default everywhere else it runs (300w).
  - (b) Score wins: score stays the default; studentized stays opt-in; Phase 5's fourth flip is dropped.
  - (c) File as pending and decide when the studentized statistic ships.
- **Raised:** 2026-12-13 by Claude, starting Phase 5 (owner request "do phase 5 of the unified api").
- **Ruling:** (a), 2026-12-13, owner (in the session's question: "Studentized wins (289b)").
- **Why:** No reason recorded.
- **Rejected:** (b) score wins; (c) defer.
- **How it is applied:** when v1.1.0-TODO-289 ships the statistic (plan TODO-8),
  `edi_unified_auto_randomization_statistic()` (`unified_api_family_randomization.R`) resolves `"auto"` to
  `"studentized"` on the 289b classes before the score rule of 300w; the score rule keeps every other class.
- **Revisit if:** the 300w power study shows the score statistic with more power than studentized on a weak-null
  class.

<a id="DECISION-v1.1.0-TODO-299an"></a>
### DECISION-v1.1.0-TODO-299an: What does the Python "mirror" of the unified procedure API mean while `edi_kernels` binds kernels only?

- **TODO:** [v1.1.0-TODO-299](release_v1_1_0.md): unified procedure API. Plan:
  `../new_feature_plans/v1_1_0/unified_procedure_api.md` (section 11 "mirror the verbs"; plan TODO-11).
- **Context:** the plan says the Python package mirrors the verbs and specs (`inf.compute_ci(procedure=edi.bootstrap(B=1999))`).
  The only Python package, `edi_kernels` (`python/src/edi_kernels/`: `_checks.py`, `_variance.py`, the C++ `_core`), binds
  numerical kernels and has no inference objects, no designs, no registry and no `compute_*` methods, so there is nothing
  that "mirror the verbs" can attach to. What Phase 3 did touch in Python is the `r_contract` tuples in `_checks.py`
  and `python/tests/test_input_checks.py`, which now name `compute_ci` / `compute_pval` / `edi_randomization` rows.
- **Options:**
  - (a) Close plan TODO-11 as not applicable until Python gains inference objects (a separate, much larger feature, no
    release assigned). Consequence: no Python work in v1.1.0; the `r_contract` link to the R schema is the only coupling.
  - (b) A thin Python mirror of the spec constructors and argument validation only (`edi_kernels.specs`: `wald()`,
    `bootstrap()`, ... generated from the R registry's family schema, the same `unified_api_schema_contracts.csv` that
    already drives `r_contract`), with no inference. Consequence: a small generated module and a drift test, but no
    user-visible capability, since nothing in Python consumes a spec.
  - (c) Build Python inference objects with the four verbs. Consequence: a v2-scale project (designs, fits, resampling
    machinery in Python); not for v1.1.0.
- **Recommendation (agent, 2026-12-12):** (a). (b) adds API surface nobody can call; revisit when (c) is planned.
- **Raised:** 2026-12-12 by an agent verifying the plan checklist; the TODO-11 line stays open with a pointer.

**Ruling.** (a), 2026-12-12, owner ("close as N/A"): plan TODO-11 (Python mirror) is closed as not applicable until Python
gains inference objects (option (c), a separate and much larger feature with no release assigned). No Python work in
v1.1.0; the `r_contract` link to the R schema is the only coupling.

**Why:** No reason recorded beyond accepting the recommendation (`edi_kernels` binds kernels only, so there is nothing for the verbs to attach to).

**Rejected:** (b) a thin generated spec-constructor module (API surface nobody can call); (c) Python inference objects (v2-scale, not for v1.1.0).

**Revisit if:** Python inference objects are planned.

<a id="DECISION-v1.1.0-TODO-299ao"></a>
### DECISION-v1.1.0-TODO-299ao: Calibration `rand_score`: accept that it no longer shares `rand`'s draws, or have the runner give both one seed?

- **TODO:** [v1.1.0-TODO-299](release_v1_1_0.md) (a consequence of the ruling of
  [DECISION-v1.1.0-TODO-299ag](COMPLETED_DECISIONS.md#DECISION-v1.1.0-TODO-299ag) for the calibration-only procedure
  `rand_score` of v1.1.0-TODO-269, `CAL_EXTRA_PVAL_PROCEDURES` in
  `R/package_tests/calibration/calibration_fast_tier_common.R`).
- **Raised:** 2026-12-11 by Claude (full test-suite run); first noted in the plan `unified_procedure_api.md` §14 R7
  entry (2026-12-07) as "rand_score calibration seeds", not resolved since.
- **Context:** the runner comment says `rand_score` uses "the same draws as `rand`: both take the design's cached
  permutations". `cal_run_tasks()` builds a new Inference object per task, and the study's designs carry no seed
  (replicates are seeded with the global `set.seed(cal_study_seed(...))`). Under 299ag (a) `seed = "auto"` is the
  Inference seed, else the design seed, else one session draw per object, so the `rand` and `rand_score` objects of a
  replicate now draw different seeds and different permutations (deterministic per replicate, but not shared).
  `test-calibration-kk-clmm-score-randomization-procedure.R` ("a real replicate runs rand_score with rand's draws")
  fails on it: the design's permutation cache holds 2 entries, not 1, and a fresh object's score p-value (0.0837) is
  not the row's (0.0996). Each procedure's size is still estimated correctly on its own; only the pairing is lost.
- **Options:**
  - (a) Accept independent draws: fix the runner comment, and rewrite the test to check that each row's p-value is
    reproducible (a fresh object under the same global seed gives it) instead of the shared cache. No study change.
  - (b) Restore shared draws: the runner gives every task of a replicate one explicit seed (for example
    `inf_obj$set_seed(<replicate seed>)` in `cal_run_tasks()`, or `edi_randomization(seed = ...)` for `rand` and
    `rand_score`), so the two randomization p-values reuse one permutation set as before 299ag. Changes every seeded
    procedure's stream in the study (new campaigns differ from earlier ones within Monte Carlo error).
- **Recommendation (Claude):** (a) unless the paired comparison of `rand` and `rand_score` on identical draws is used
  in the analysis; then (b), limited to the two randomization tasks.
- **Ruling:** (a): accept independent draws for the calibration `rand_score` procedure (a consequence of the DECISION-v1.1.0-TODO-299ag seed rule); fix the runner comment and rewrite the test to check each procedure on its own, 2026-12-12, owner.
- **Why:** No reason recorded (owner: "accept independent draws for rand_score").
- **Rejected:** (b) restore shared draws with one explicit seed per replicate.


<a id="DECISION-v1.1.0-TODO-299am"></a>
### DECISION-v1.1.0-TODO-299am: `InferenceIncidNewcombeRiskDiff` after DECISION-v1.1.0-TODO-299al: keep the jackknife-Wald and `supports("wald")` TRUE (as built), or refuse every `edi_wald()` and drop the `wald` capability?

- **TODO:** [v1.1.0-TODO-299](release_v1_1_0.md) (unified procedure API). Follows
  [DECISION-v1.1.0-TODO-299al](COMPLETED_DECISIONS.md#DECISION-v1.1.0-TODO-299al).
- **Raised:** 2026-12-07 by Claude (the agent implementing 299al), as two judgment calls made while building it.
- **Context:** 299al: `edi_wald()` on `InferenceIncidNewcombeRiskDiff` is refused by the validator, naming
  `edi_asymp(test = "native")`, and `supports("wald")` and `get_supported_values()` agree. As built, the Wald family's
  `pre_validate` refuses `edi_wald()` with the class's own SE (`se = "auto"` / `"class_default"`, every df, every
  verb) on a class that declares `wald_unavailable = TRUE` (only this class; the field was declared but unread),
  reason `wald_no_standard_error_use_native`. Two things were left as they were:
  1. `edi_wald(se = edi_jackknife())` (the jackknife-Wald) still works: it has a real SE (the jackknife SE, which is
     also what `compute_se()` with `"auto"` returns, `default_se_procedure = "jackknife"`).
     `get_supported_values("wald", "se", <verb>)` is `"jackknife"` for every verb.
  2. `supports("wald")` stays TRUE. The registry capability `wald` ("asymptotic (Wald) inference") is also the
     capability `edi_asymp(test = "native")` and `"log_rank"` validate against (asymp family `capability` hook), so
     removing it would refuse the class's own Newcombe interval, which is its default procedure.
- **Options:**
  - (a) As built: jackknife-Wald kept; `supports("wald")` TRUE, read as "asymptotic inference is offered"; the refusal
    and `get_supported_values("wald", "se")` say which `edi_wald()` calls are offered.
  - (b) Refuse the jackknife-Wald too (any `edi_wald()` on the class). `compute_se(edi_jackknife())` and `"auto"`
    still give the jackknife SE; the jackknife-Wald interval / p-value are gone (1.0.x had
    `compute_jackknife_wald_*()` on this class, so this removes a working 1.0.x procedure).
  - (c) (b) plus `supports("wald")` FALSE: exclude the `wald` capability for the class and give the native / log-rank
    tests their own capability (a registry vocabulary change; capability tables, the frozen class-support fixture
    and Rd capability sections move).
- **Recommendation (Claude):** (a). The ruling's concern was an `edi_wald()` that can never return a value; the
  jackknife-Wald always can.
- **Ruling:** (d), new, 2026-12-11, owner: fix the architecture. Split the registry capability: a new `asymptotic_inference` capability is what `edi_asymp()` (native, log-rank and the likelihood-test front door where it used `wald`) validates against and what `supports("asymptotic_inference")` reports; `wald` keeps only its own meaning (the class has a Wald standard error). `InferenceIncidNewcombeRiskDiff` then declares `asymptotic_inference` but not `wald`, so `supports("wald")` is FALSE; the jackknife-Wald stays (it validates against the `jackknife` capability) unless the owner says otherwise.
- **Why:** owner: "this needs an architecture fix" (the one `wald` entry meant both "has a Wald SE" and "asymptotic inference is offered").
- **Rejected:** (a) as built (one overloaded `wald` capability); (b) refuse the jackknife-Wald; (c) as worded (drop `wald` and refuse the jackknife-Wald).


<a id="DECISION-v1.1.0-TODO-299aj"></a>
### DECISION-v1.1.0-TODO-299aj: `InferenceRandCustom`: declare an estimand scale for a custom statistic, or keep delta ≠ 0 and CIs refused?

- **TODO:** [v1.1.0-TODO-299](release_v1_1_0.md) (unified procedure API, Phase 4).
- **Raised:** 2026-12-07 by the Phase 4 removal agent (Claude), filed by the coordinator.
- **Context:** under DECISION-v1.1.0-TODO-299ah (d) the shift comes from the estimand's scale. `InferenceRandCustom`
  (user-supplied statistic) has no estimand tag, so its scale is "none": nonzero-delta p-values and all its
  randomization CIs are now refused. 1.0.x allowed them (additive for continuous responses, logit / log by response
  type otherwise). The removal step deleted the custom delta-scale CI tests and rewrote others to expect the refusal.
- **Options:**
  - (a) Keep refused: a custom statistic has no known scale.
  - (b) A constructor argument (e.g. `estimand_scale = c("none", "additive", "ratio", "odds")`, default "none")
    declaring the statistic's scale, which drives the shift; the user opts back into delta ≠ 0 and CIs. Model-defining
    state (R5 key).
  - (c) Default to additive on continuous responses (the 1.0.x behaviour there), "none" elsewhere.
- **Recommendation (Claude):** (b); the user knows the statistic's scale, and "none" stays the safe default.

**Ruling.** Closed as superseded by the revised DECISION-v1.1.0-TODO-299ah, 2026-12-07, owner ("close both as
superseded by the revised 299ah"). The shift follows the response type, so `InferenceRandCustom` again gets its
response type's shift; nonzero-delta p-values and its randomization CIs work as in 1.0.x, with no new argument.

**Why:** the premise (no estimand scale means no shift) no longer holds under the revised ruling.

**Rejected:** (a), (b), (c) as moot.

<a id="DECISION-v1.1.0-TODO-299al"></a>
### DECISION-v1.1.0-TODO-299al: `edi_wald()` on `InferenceIncidNewcombeRiskDiff`: refuse, or return NA with "standard error is unavailable"?

- TODO: [v1.1.0-TODO-299](release_v1_1_0.md) (unified procedure API; raised by the v1.1.0-TODO-305 audit and the Phase 4
  R7 gate, which flagged 4 golden cases).
- Raised 2026-12-06 by Claude (v1.1.0-TODO-305 agent), ruled 2026-12-07.

**Context.** The class's interval is Newcombe's hybrid score interval, not estimate ± q · SE, and it has no standard
error. The 1.0.x `compute_asymp_*()` returned the Newcombe interval; an explicit 1.0.x `compute_wald_*()` raised an
unclassed error; under the verbs `edi_wald()` returned NA with "standard error is unavailable" and a warning. The
class's own interval is `edi_asymp(test = "native")`.

**Ruling.** Refuse: `edi_wald()` (CI, p-value, SE) on `InferenceIncidNewcombeRiskDiff` raises `edi_unsupported_procedure`
from the validator, naming `edi_asymp(test = "native")`; `supports("wald")` and `get_supported_values()` agree; the
default procedure is the native test. 2026-12-07, owner ("edi_wald() refuse on Newcombe").

**Why:** No reason recorded beyond the choice.

**Rejected:** NA with a reason (as built in Phase 4).

<a id="DECISION-v1.1.0-TODO-299ak"></a>
### DECISION-v1.1.0-TODO-299ak: Under 299ah (d), lift the TODO-119 randomization-CI refusal for `InferencePropGCompMeanDiff`?

- **TODO:** [v1.1.0-TODO-299](release_v1_1_0.md) (unified procedure API, Phase 4).
- **Raised:** 2026-12-07 by the Phase 4 removal agent (Claude), filed by the coordinator.
- **Context:** `EDI_RAND_CI_SHIFT_SCALE_MISMATCH_CLASSES` (`inference_class_registry.R`, v1.0.5 TODO-119) refuses the
  randomization CI for classes whose estimand is a raw-scale difference, because the generic CI inverted a logit shift
  (proportion) or an additive shift of ordinal levels. Under DECISION-v1.1.0-TODO-299ah (d) a proportion difference
  estimand now shifts additively, so for `InferencePropGCompMeanDiff` the inverted shift is on the estimand's scale.
  The other four entries are ordinal (GCompMeanDiff, Jonckheere–Terpstra, paired sign, Ridit) and stay refused under (d).
- **Options:** (a) lift it for `InferencePropGCompMeanDiff` after a coverage check (additive shifts of 0–1 responses
  can leave [0, 1], which the g-computation fit must tolerate or clamp); (b) keep it refused.
- **Recommendation (Claude):** (a), only if the coverage check passes; else (b).

**Ruling.** (a), 2026-12-07, owner ("lift if check passes"): lift the TODO-119 randomization-CI refusal for
`InferencePropGCompMeanDiff` only if a coverage check of its randomization CI for the mean difference passes; else keep
it refused.

**Why:** No reason recorded.

**Rejected:** (b) keep refused unconditionally.

**Note (coordinator, same day):** under the revised DECISION-v1.1.0-TODO-299ah a proportion response shifts on the logit
scale, so this class's randomization CI would invert a logit shift while its estimate is a raw mean difference; the
check can only pass with an additive shift for this class. Whether to allow that one exception was put back to the owner.

**Superseded 2026-12-07 (owner):** "close both as superseded by the revised 299ah". The conditional ruling above is
withdrawn: proportions shift on the logit scale, so this class's randomization CI stays refused as in 1.0.x
(TODO-119); no coverage check is run and no additive exception is added.

<a id="DECISION-v1.1.0-TODO-299ai"></a>
### DECISION-v1.1.0-TODO-299ai: After the removal of the `get_supported_*` getters, add one public registry accessor, or none (as built)?

- **TODO:** [v1.1.0-TODO-299](release_v1_1_0.md): **One entry point per quantity** (unified procedure API). Plan:
  `../new_feature_plans/v1_1_0/unified_procedure_api.md` §9 and §14, Phase 4 removal step.
- **Context:** The migration map (`R/EDI/inst/extdata/unified_api_migration_map.csv`) lists
  `get_supported_testing_types()`, `get_supported_information_preferences()` and the six
  `get_supported_{bootstrap,bayesian_bootstrap,rand_bootstrap}_{ci,pval}_types()` getters with the note "Phase 4
  decides whether a public registry accessor replaces it". The Phase 4 removal step (2026-12-07) removed them like the
  other old public methods: each is now a defunct stub whose message points at the class registry
  (`EDI_UNIFIED_CLASS_SUPPORT$<class>$<field>`, internal). The verbs check every argument against the registry and
  refuse an unsupported value with a classed error listing the supported values, so a user learns them on a refused
  call; `$supports(<capability>)`, `get_supported_estimate_types()`, `get_supported_estimands()` and
  `get_procedure_validity()` stay public.
- **Options:**
  - (a) No public accessor (as built): the refusal message is the discovery path; nothing new to document.
  - (b) One public accessor reading the registry for any spec argument, e.g. `inf$get_supported_values(family, arg,
    verb)` (`inf$get_supported_values("bootstrap", "type", "ci")`), the same values the validator accepts (live
    capability overlay included); the eight defunct messages would name it.
- **Recommendation (Claude, Phase 4 removal agent):** (b), small and registry-driven (no second list); but (a) is the
  conservative state and is what is built.
- **Raised:** 2026-12-07 by Claude (Phase 4 removal step).

**Ruling.** (b), 2026-12-07, owner ("do (b) Add one function, for example inf$get_supported_values("bootstrap",
"type", "ci")"). One public method on every Inference object, `inf$get_supported_values(family, arg, verb)`, returning
the values the validator accepts for that object: the registry entry, resolved through the nearest registered
ancestor with the live capability overlay for unregistered subclasses (299ad (a)), and the object-dependent predicates
applied (§4c). No second list. The eight defunct `get_supported_*` stubs name it.

**Why:** the registry is internal (`@noRd`, renamed fields), does not cover user subclasses and does not apply
data-dependent predicates; the wrapper gives users a supported way to list argument values before a call
(coordinator explanation accepted by the owner).

**Rejected:** (a) no public accessor (refusal messages as the only discovery path).

<a id="DECISION-v1.1.0-TODO-299ah"></a>
### DECISION-v1.1.0-TODO-299ah: Randomization sharp-null shift where the estimand's scale differs from the 1.0.x response-type transform: keep the 1.0.x transform (as built), switch to the estimand's scale, or refuse delta ≠ 0 and the intervals there?

- **Correction 2026-12-07 (coordinator, after the owner asked):** the "1.0.x transform" above is not 1.0.x. In every
  released 1.0.x (v1.0.2, v1.0.4, `main`) `transform_responses` defaulted to `"none"`, an additive shift for every
  response type; nonzero delta on incidence was refused (v1.0.6-TODO-81/110), and no incidence or ordinal class has a
  randomization CI. The response-type table (`EDI_RAND_AUTO_SHIFT_BY_RESPONSE`: logit for proportion, multiplicative
  for count and survival) was introduced by this refactor (commit 4afef59c). So (d) matches released 1.0.x for count,
  proportion, survival and incidence; it differs only for ordinal delta ≠ 0 p-values (1.0.x shifted the levels
  additively) and the scale-"none" rank cases (1.0.x additive). Golden delta ≠ 0 cases need checking for which rule
  they were captured under.

- **TODO:** [v1.1.0-TODO-299](release_v1_1_0.md): **One entry point per quantity** (unified procedure API). Plan:
  `../new_feature_plans/v1_1_0/unified_procedure_api.md` §14 "Roadmap-audit additions" R2 (Phase 4).
- **Context:** DECISION-v1.1.0-TODO-299t (c) removed `shift` from `edi_randomization()` / `edi_rand_bootstrap()`: the
  sharp-null shift is the resolved estimand's scale (`EDI_ESTIMAND_SCALE_SHIFT` in `R/EDI/R/unified_api_estimand.R`:
  additive for a difference, multiplicative for a ratio, logit for an odds ratio), with the owner's condition that it
  does the same transform as 1.0.x (`edi_rand_auto_shift()`, by response type: logit for proportion, multiplicative for
  count and survival, additive otherwise), and that where the two differ the class keeps its 1.0.x behaviour pending a
  ruling. The estimand's scale comes from the naming table: the class's registry tag for `"conditional"`
  (`EDI_ESTIMAND_TAG_PROPERTIES`), the schema's scale for a marginal estimand; rank and non-logit link effects have
  scale `"none"` (no shift). Over every declared (class, response type, estimand) triple, 74 of 139 agree (68 of the 126
  under the default estimand); the other 65 keep the 1.0.x transform through `EDI_ESTIMAND_SHIFT_KEEPS_1_0_X`, keyed by
  (response type, scale), checked complete and not stale by `test-unified-api-estimand-registry-and-shift-from-estimand.R`.
  At delta = 0 every shift is the identity, so only randomization p-values at delta ≠ 0 and the randomization /
  bootstrap-randomization intervals depend on this; many of those intervals are already refused for these classes (the
  incidence randomization CI, the TODO-119 scale-mismatch exclusions, the log-rank / Gehan–Wilcoxon / KM / RMST class
  overrides, the marginal-estimand rule).
- **The 65 cases** (response type / estimand scale: derived shift vs. the 1.0.x one kept):
  - incidence / odds (logit vs additive): IncidExactBinomial, IncidExactFisher, IncidExactZhang, IncidKKCondLogitGLMMIVWC,
    IncidKKCondLogitGLMMOneLik, IncidKKCondLogitIVWC, IncidKKCondLogitOneLik, IncidKKGEE, IncidLogRegr.
  - incidence / ratio (multiplicative vs additive): IncidGCompRiskRatio, IncidKKGCompRiskRatio, IncidKKModifiedPoisson,
    IncidLogBinomial, IncidModifiedPoisson, IncidLogRegr under `marginal_ratio`.
  - incidence / none (no shift vs additive): IncidProbitRegr.
  - ordinal / odds (logit vs additive): OrdinalAdjCatLogitRegr, OrdinalContRatioRegr, OrdinalKKCLMM,
    OrdinalKKCondAdjCatLogitRegr, OrdinalKKGEE, OrdinalKKGLMM, OrdinalPartialProportionalOddsRegr, OrdinalPropOddsRegr.
  - ordinal / none (no shift vs additive): OrdinalCauchitRegr, OrdinalCloglogRegr, OrdinalJonckheereTerpstraTest,
    OrdinalKKCLMMCauchit, OrdinalKKCLMMCloglog, OrdinalKKCLMMProbit, OrdinalOrderedProbitRegr, OrdinalPairedSignTest,
    OrdinalRidit, OrdinalStereotypeLogitRegr.
  - count / additive (additive vs multiplicative): AllKKMeanDiffIVWC, AllKKWilcoxIVWC, AllSimpleAverageDiff,
    AllSimpleMeanDiffPooledVar, AllSimpleWilcox; CountHurdlePoisson, CountPoisson, CountQuasiPoisson,
    CountZeroInflatedPoisson under `marginal_mean_diff`.
  - proportion / additive (additive vs logit): the five All* classes above, PropGCompMeanDiff, PropKKQuantileRegrIVWC,
    PropKKQuantileRegrOneLik, PropQuantileRegr; PropBetaRegr and PropZeroOneInflatedBetaRegr under `marginal_mean_diff`.
  - survival / additive (additive vs multiplicative): the five All* classes, SurvivalKMDiff, SurvivalRestrictedMeanDiff.
  - survival / none (no shift vs multiplicative): SurvivalGehanWilcox, SurvivalKKRankRegrIVWC, SurvivalLogRank.
  - continuous / none (no shift vs additive): RandCustom (no estimand tag).
- **Options:**
  - (a) Keep the 1.0.x transform for these cases (as built): no result changes; `delta` and any interval there stay on
    the response-type scale, not the estimate's, which is what 299t set out to end.
  - (b) Use the estimand's scale wherever it has one (logit / multiplicative shifts of 0/1 incidence and of ordinal
    levels, additive shifts of counts, proportions and survival times): delta ≠ 0 p-values and the intervals change
    (golden randomization cases at delta ≠ 0 recaptured under this ruling); the logit / multiplicative shift of a 0/1
    response is degenerate (clamped), so those would still need a refusal; scale "none" has no shift at all.
  - (c) Refuse delta ≠ 0 randomization p-values and the randomization / bootstrap-randomization intervals for these cases
    (`edi_unsupported_procedure`, a reason such as `rand_shift_not_on_estimand_scale`); delta = 0 p-values unchanged.
    Removes the delta ≠ 0 p-values 1.0.x offered on these classes (listed in NEWS).
  - (d) Mixed: (b) for count / proportion / survival with an additive (difference) estimand, where the sharp null
    y + δw is the natural one for a mean or median difference (after a calibration check of size and coverage); (c)
    for the incidence and ordinal cases and scale "none".
- **Evidence:** the enumeration in the test above (2026-12-06); the golden corpus has no randomization case with an
  explicit `transform_responses`, and its delta ≠ 0 randomization cases all run the 1.0.x auto transform, which (a)
  keeps.
- **Recommendation (Claude):** (d). It puts delta and the bounds on the estimate's scale where a shift of the response
  means that, and refuses where no shift does, instead of reporting bounds on another scale.
- **Raised:** 2026-12-06 by the Phase 4 R2 / R3 agent (Claude), as DECISION-v1.1.0-TODO-299t (c) asked.

**Second correction 2026-12-07 (coordinator), after the ruling: the first correction was wrong.** In released
1.0.x (`main`, v1.0.4) `transform_responses = "none"` was the default but **resolved by response type**: additive for
continuous, `"logit"` for proportion, `"log"` for count and survival (documented in `compute_rand_two_sided_pval()`'s
`@param transform_responses` on `main`; the v1.0.4 randomization CI picks log / logit for GLM classes; the TODO-119
comment in `inference_class_registry.R` says the same). So the response-type table did ship in 1.0.x, and (d) changes
released results: the removal step found 103 golden values changed (count / proportion / survival difference
estimands, now additive) and 133 new refusals (ordinal, rank, untagged `InferenceRandCustom`), all accepted as
exceptions citing this decision. The ruling stands as given unless the owner revisits it; it is now a deliberate
change from 1.0.x (shift on the estimand's scale), not a restoration.

**Revised ruling 2026-12-07 (owner), after the second correction:** "Count and survival should shift additively
after log transform. Proportion should shift additively after logit transform." The sharp-null shift follows the
response type, as released 1.0.x: count and survival `log(y) + delta` (multiplicative), proportion
`logit(y) + delta`, continuous additive. Coordinator reading of the cases the owner did not name (owner may correct):
incidence refuses delta ≠ 0 and the randomization intervals (as 1.0.x); ordinal refuses them (no transform gives a
meaningful shift of levels); the survival rank classes (log-rank, Gehan–Wilcoxon, KK rank regression) use the log-time
shift like every survival class (AFT-type inversion), so they are not refused; `InferenceRandCustom` follows its
response type. The TODO-119 / R4A scale-mismatch refusals stay where the estimand is not on the shift's scale (e.g. a
raw mean difference of counts or proportions). The (d) text below is superseded for count / proportion / survival
and for the rank classes.

**Ruling.** (d), 2026-12-07, owner ("only this one makes sense"; "yes record (d) as the ruling"), after the correction
above. Randomization sharp-null shift where the estimand's scale differs from the refactor's response-type table:
- count / proportion / survival with an additive (difference) estimand: additive shift y + δw (see the second
  correction: 1.0.x used log / logit here, so this is a change and the plan's calibration check of size and coverage
  applies);
- incidence (odds / ratio / none): refuse delta ≠ 0 p-values and the randomization / bootstrap-randomization
  intervals, as released 1.0.x (v1.0.6-TODO-81/110);
- ordinal (odds / none) and the scale-"none" rank cases (Gehan–Wilcoxon, log-rank, KK rank regression,
  Jonckheere–Terpstra, `InferenceRandCustom` without a tag): refuse delta ≠ 0 p-values and those intervals, reason such
  as `rand_shift_not_on_estimand_scale`. New relative to 1.0.x (which shifted levels / times additively); NEWS lists it.
- delta = 0 p-values unchanged everywhere.

**Why:** owner: (d) is the only option that makes sense; it restores released 1.0.x except where no shift has a
meaning.

**Rejected:** (a) keep the refactor's response-type transform (it was never in a release); (b) estimand scale
everywhere; (c) refuse all 65 cases.

**Consequence.** `EDI_ESTIMAND_SHIFT_KEEPS_1_0_X` is replaced by the ruling; golden randomization cases at delta ≠ 0 on
count / proportion / survival are checked for the rule they were captured under (post-4afef59c capture may hold the
multiplicative / logit shift) and re-referenced under this ruling.

<a id="DECISION-v1.1.0-TODO-299ag"></a>
### DECISION-v1.1.0-TODO-299ag: `seed = "auto"` when the Inference object has no seed: fall back to the design's seed before drawing one from the session RNG?

- TODO: [v1.1.0-TODO-299](release_v1_1_0.md) (unified procedure API; plan `../new_feature_plans/v1_1_0/unified_procedure_api.md` §5 `seed` row).
- Raised 2026-12-06 by Claude (final Phase 3 test-residue pass), ruled the same day; 2 tests in `test-rand-seed-reproducibility.R` stay on
  the old methods meanwhile (`status = suspected_bug` in `R/package_tests/unified_api_migration/residue_reverted_blocks.csv`).

**Context.** Plan §5 resolves `seed = "auto"` to the Inference object's seed (`set_seed()` / constructor), else one
integer drawn from the session RNG once per object and stored (`edi_unified_object_seed()`,
`R/EDI/R/unified_api_registry.R:91`). It never reads the design's seed. 1.0.x randomization followed the design seed
when the Inference object had none ([DECISION-v1.0.5-TODO-112](COMPLETED_DECISIONS.md#DECISION-v1.0.5-TODO-112)), and
consumed no global draw. Under the verbs, two objects on the same design (seed 7) under different global RNG states
give rand p 0.632 vs 0.526 (1.0.x: identical); and `set.seed(123); <rand p-value>; runif(1)` gives 0.409 instead of
0.288, because the auto seed consumed a global draw.

**Options.**
- (a) Fall back to the design's seed: Inference seed, else design seed, else one draw from the session RNG (once per
  object). Restores the v1.0.5-TODO-112 contract for every resampling family, not only randomization, and a
  design-seeded object no longer touches the global stream. Consequence: the auto seed of every object whose design
  has a seed changes, so golden snapshot cases with a design seed need re-checking (values move within Monte Carlo
  error; fresh reference values for those cases).
- (b) Keep the plan's rule (Inference seed, else session draw). Reproducibility then needs `set_seed()` or an explicit
  `seed =`; NEWS states the change from 1.0.x; the 2 tests are rewritten to set the Inference seed or deleted in
  Phase 4.
- (c) As (a) for randomization only (the 1.0.x scope of v1.0.5-TODO-112), plan rule for the other families.
  Consequence: `seed = "auto"` means different things by family, and a bare rand p-value and a bootstrap CI on one
  object no longer share one stream rule.

**Recommendation (Claude):** (a); it keeps the 1.0.x promise that a seeded design reproduces its inference, and
one rule for all families.

**Ruling.** (a): `seed = "auto"` resolves to the Inference object's seed, else the design's seed, else one integer
drawn from the session RNG once per object, for every resampling family. 2026-12-06, owner ("do (a)").

**Why:** No reason recorded beyond accepting the recommendation (restores the v1.0.5-TODO-112 promise; one rule for
all families).

**Rejected:** (b) keep the plan's rule (Inference seed, else session draw); (c) design-seed fallback for
randomization only.

**Consequence.** Golden snapshot cases whose design has a seed get re-checked and re-referenced where their auto
seed changes; plan §5's `seed` row is updated; the two `test-rand-seed-reproducibility.R` blocks move to the verbs.

<a id="DECISION-v1.1.0-TODO-299af"></a>
### DECISION-v1.1.0-TODO-299af: Once-per-object warnings under the verbs: accept once per call for resampling verb calls, or carry the warned-once state back from the work object?

- TODO: [v1.1.0-TODO-299](release_v1_1_0.md) (unified procedure API; plan `../new_feature_plans/v1_1_0/unified_procedure_api.md` §14 Phase 3).
- Raised 2026-12-06 by Claude (final Phase 3 test-residue pass), ruled the same day; 8 blocks in
  `R/package_tests/unified_api_migration/residue_reverted_blocks.csv` wait on it (`status = needs_owner`).

**Context.** Several 1.0.x warnings and messages fire once per object and stay silent in later resampling:
TODO-128 boundary MLE (`edi_binomial_mle_boundary_warning`), TODO-103 cluster independence
(`edi_cluster_independence_warning`), the covariate-dropped warning, `edi_no_zero_inflation_message`,
`edi_rand_bootstrap_high_dimension_warning`. Under the verbs a resampling call (bootstrap, jackknife_bc,
randomization, parametric bootstrap) runs on an isolated work object whose warned-once flags are not carried back,
and a memo hit replays the call's recorded warnings by design; so such a call warns once per call. Wald and
`edi_asymp()` calls on the shared fit still warn once per object. Example (log-binomial boundary fixture): estimate 1,
`edi_wald()` CI 0, then `jackknife_bc`, `edi_bootstrap(seed = 1)` and `edi_randomization()` 1 each (1.0.x: 1, then 0).
Never once per draw.

**Options.**
- (a) Accept once per call for the isolated families: a warning describes the call that produced the result. The 8
  blocks are rewritten to count one warning per resampling call. Consequence: repeated resampling calls on one object
  repeat the warning (suppressible by class, as today).
- (b) Carry the warned-once state from the work object back to the caller (and do not replay these warnings on memo
  hits), restoring 1.0.x once per object. Consequence: verb code tracks per-warning state across the isolation
  boundary; the memo replay needs a per-class exception list.

**Recommendation (Claude):** (a); the verbs already treat warnings as part of a call's result (memo replay, the
KM-median once-per-call fix), and (b) reintroduces object state the isolation was built to remove.

**Ruling.** (a): accept once per call. A resampling verb call (bootstrap, jackknife_bc, randomization, parametric
bootstrap) runs on an isolated work object and warns once per call; memo hits replay the call's warnings; Wald and
`edi_asymp()` calls on the shared fit still warn once per object; never once per draw. 2026-12-06, owner ("do (a)").

**Why:** No reason recorded beyond accepting the recommendation (a warning describes the call that produced the
result; no object state carried across the isolation boundary).

**Rejected:** (b) carry the warned-once state back to the caller's object and exempt these warnings from memo replay.

**Consequence.** The 8 `needs_owner` blocks in `R/package_tests/unified_api_migration/residue_reverted_blocks.csv`
are migrated to count one warning per resampling call; NEWS documents the change.

<a id="DECISION-v1.1.0-TODO-299ae"></a>
### DECISION-v1.1.0-TODO-299ae: Under the verbs every resampling call is seeded; is a seedless (non-deterministic) parametric-bootstrap run still needed?

- TODO: [v1.1.0-TODO-299](release_v1_1_0.md) (unified procedure API; plan `../new_feature_plans/v1_1_0/unified_procedure_api.md` §14 Phase 3).
- Raised 2026-12-06 by Claude (Phase 3 test-residue agent), ruled the same day.

**Context.** In 1.0.x a parametric-bootstrap LR run on an object without a seed drew from the session RNG and kept
the deterministic (reused-worker) mode off. Under the verbs `seed = "auto"` always resolves to a seed, so the run is
always deterministic. One test ("parametric bootstrap LR keeps deterministic mode off when no seed is set") checks
the old behaviour.

**Ruling.** Accept it: parametric-bootstrap runs are always seeded (deterministic) under the verbs; no seedless form
(e.g. `seed = NULL`) is added. The test is deleted in Phase 4. 2026-12-06, owner ("yes: always runs seeded and
deleting the test in Phase 4").

**Why.** No reason recorded.

**Rejected.** An explicit `seed = NULL` to request a seedless run.

<a id="DECISION-v1.1.0-TODO-299ad"></a>
### DECISION-v1.1.0-TODO-299ad: Verb residue: subclass support, run diagnostics on results, list-valued m / b selectors, jackknife_bc refusal class

- TODO: [v1.1.0-TODO-299](release_v1_1_0.md) (unified procedure API; plan `../new_feature_plans/v1_1_0/unified_procedure_api.md` §14 Phase 3).
- Raised 2026-12-06 by Claude (Phase 3 test-residue agent). Remaining old-method test blocks are listed in
  `R/package_tests/unified_api_migration/residue_reverted_blocks.csv` (`status = needs_design`, 55 rows).

**Partly ruled 2026-12-06 (owner): (b) yes and (d) yes ("YES" to each); (c) drop the list form ("do: Drop the list form (the agent's recommendation)"): `edi_subsampling(b = )` / `edi_bootstrap(m = )` take only "auto" (the fixed n^0.7 rule) or a number; the replacement is the two-step call `b = obj$select_optimal_b_subsampling(...)$b_optimal` then `edi_subsampling(b = b)` (same for `select_optimal_m_out_of_n_bootstrap()`); the 14 list-selector test blocks are rewritten that way or deleted in Phase 4. (b), (c), (d) are being implemented.**

**Questions (recommendation, agent):**
- (a) *Subclasses not in the registry* (e.g. test mocks). Built: the subclass takes its ancestor's entry with
  capabilities, testing types and information preferences read live from the object, so a subclass that opts in to
  exact Bartlett runs it and one that opts out is refused. Options: (i) keep; (ii) ancestor's static entry only
  (subclass opt-ins refused); (iii) refuse any class not in the table. Recommendation: (i).
- (b) *Run diagnostics on results.* Parametric-bootstrap LR results carry B, n_success, n_failure, n_extreme and the
  deterministic / reused-worker flags in `attr(, "diagnostics")` (unblocks 22 test blocks)? Recommendation: yes. The
  randomization internals (`t0s_rand` slopes, the debug distribution; 16 blocks) are not exposed; those tests are
  deleted or rewritten in Phase 4.
- (c) *List-valued `m` / `b` selectors* (1.0.x subsampling / m-out-of-n; 14 blocks). Options: a spec value such as
  `m = "select"` with selector arguments; or `"auto"` suffices and those tests are deleted in Phase 4.
  Recommendation: delete.
- (d) *jackknife_bc refusal class.* On a class with a declared jackknife reason, `compute_estimate(estimate_type =
  "jackknife_bc")` raises `edi_unsupported_procedure_error` with that reason, keeping `edi_estimate_type_not_supported`
  as a second condition class (3 blocks)? Recommendation: yes.

**Ruling.** (a) (i), keep the built behaviour: a subclass not in the registry uses its nearest registered ancestor's
entry, with capabilities, testing types and information preferences read live from the object. 2026-12-06, owner
("use its nearest registered parent's entry which is current behavior"). With (b), (c), (d) ruled earlier the same
day, the decision is closed.

**Why.** (a): it is the current behaviour, and the extending-EDI vignette documents it for external subclasses
(`InferenceCustomAsymp` / `Boot` / `Rand` shells are never registered). Others: no reason recorded.

**Rejected.** (a) (ii) ancestor's static entry only; (a) (iii) refuse any class not in the table; (c) a
`m = "select"` / `b = "select"` spec value.

<a id="DECISION-v1.1.0-TODO-299ac"></a>
### DECISION-v1.1.0-TODO-299ac: Verbs refuse three procedures that 1.0.x ran: restore them in the registry, or keep the refusals?

- TODO: [v1.1.0-TODO-299](release_v1_1_0.md) (unified procedure API; plan `../new_feature_plans/v1_1_0/unified_procedure_api.md` §14 Phase 3).
- Raised 2026-12-06 by Claude, ruled the same day (Phase 3 agent C's testthat rewrite: these test blocks were reverted to the old methods
  because the verbs refuse them; listed in `R/package_tests/unified_api_migration/residue_reverted_blocks.csv`).

**What the verbs refuse that the 1.0.x methods ran:**
1. Multinomial-weight bootstrap on the KK classes (KKOLSOneLik, KKMeanDiffIVWC, KKGCompRiskRatio / RiskDiff,
   KKRankRegrIVWC): the registry declares only `weights = "bayesian"`.
2. `edi_wald()` on `InferencePropGCompMeanDiff` (`wald_not_supported`); `compute_asymp_*()` returned values.
3. `edi_jackknife()` on `InferenceAllKKWilcoxIVWC`.

**Options (per item, or all at once):**
- (a) Declare them in the registry, so the verbs run what 1.0.x ran (results equal the 1.0.x methods).
- (b) Keep the refusals, list them in NEWS under removed behaviour, and delete the reverted test blocks in Phase 4.
- (c) Investigate first: whether each refusal was a deliberate registry choice (e.g. a known-bad Wald SE) or a gap.

**Investigation (Claude, 2026-12-06, at the owner's request "investigate why these legal inferences are now rejected").**
1. *KK multinomial bootstrap: a support-table bug.* The nonparametric bootstrap is design-gated: refused on sequential
   designs (DesignSeqOneByOneKK14: "resampling subjects does not reproduce a sequential design"), available on fixed
   matched designs (DesignFixedBinaryMatch, where the live `capabilities()` includes `nonparametric_bootstrap`). The
   generated class-support table (`unified_api_class_support_generated.R`) was harvested only from the golden
   fixtures, which for these five classes are all KK14, so it lists no `nonparametric_bootstrap`, no multinomial
   weights and no bootstrap types. The verb's capability gate reads the live capabilities and passes; the per-argument
   value check (`weights`, `type`) reads the static table and refuses. 1.0.x results are valid on fixed designs.
2. *PropGCompMeanDiff Wald: a capability-derivation artifact.* The class deliberately does not compose the `Wald`
   component (its public `get_standard_error()` would collide with `Wald`'s private one in R6), so "wald" is never
   derived into its capabilities. It hand-implements `compute_asymp_confidence_interval()` / p-value with the HC0
   delta-method sandwich (registry `robust_se_props("delta_HC0", ...)`), which works (e.g. [0.1375, 0.2010] on a
   Bernoulli fixture). Knock-on: its "auto" default procedure became randomization and its default SE the jackknife,
   where 1.0.x users got the sandwich Wald.
3. *AllKKWilcoxIVWC jackknife: a deliberate refusal, not a regression.* Excluded in the registry by the 2026-12-03
   ruling (static refusals are registry errors), reason `kk_wilcox_hl_jackknife_not_supported` (the compound
   Hodges-Lehmann estimator is not smooth enough for a delete-one jackknife); the 1.0.x public jackknife methods
   refuse too. The one test block calls `approximate_jackknife_distribution_beta_hat_T()` only to check the worker
   estimate's scale, not as inference.

**Recommendation (Claude, after investigation):** (a) for items 1 and 2, (b) for item 3. Item 1: value subsets for
design-gated capabilities come from the live object (intersect the static table with live capabilities, and harvest
the table over every design kind a class accepts), pending the declared table of roadmap addition R1. Item 2: declare
"wald" (and `asymp_native`) for the class so `edi_wald()` routes to its sandwich methods, restoring the 1.0.x
defaults. Item 3: keep refused; rewrite the test's jackknife leg against the private worker path or drop it.

**Ruling.** (a) for all three items: restore what 1.0.x ran. 2026-12-06, owner ("299ac: restore all").
1. KK multinomial-weight bootstrap (and its bootstrap types, m-out-of-n and subsampling) runs again on the designs
   whose live capabilities allow it: value checks come from the live object, and the class-support table is
   harvested over every design kind a class accepts.
2. `InferencePropGCompMeanDiff` declares "wald" (and `asymp_native`); `edi_wald()` routes to its HC0 delta-method
   sandwich, and its auto default procedure / SE go back to the 1.0.x sandwich Wald.
3. `InferenceAllKKWilcoxIVWC`: 1.0.x never ran jackknife *inference* on this class (its public jackknife methods
   refused, as the registry still does), so the restore is the test's jackknife-replicate leg, run through the worker
   path as 1.0.x did; the jackknife CI / SE / p-value refusal (`kk_wilcox_hl_jackknife_not_supported`) stays.
   Claude's reading of "restore all" for item 3; revisit if the owner meant enabling jackknife inference.

**Why.** No reason recorded.

**Rejected.** (b) keep the refusals and delete the reverted test blocks; (c) further investigation.

<a id="DECISION-v1.1.0-TODO-299ab"></a>
### DECISION-v1.1.0-TODO-299ab: InferenceSuite / SimulationFramework long format: confirm the choices agent G made where DECISION-v1.1.0-TODO-299y and -299aa were silent

- TODO: [v1.1.0-TODO-299](release_v1_1_0.md) (unified procedure API; plan §14 Phase 3).
- Raised 2026-12-06 by Claude (Phase 3 agent G's report), ruled the same day. All are built as described; each can change without
  touching the others.

**Choices (recommendation, Claude: confirm all as built):**
1. *Explicit requests give refused rows.* With explicit `procedures`, every class gets every request; one it does not
   offer is recorded as `status = "refused"` rows with a reason. The default request set drops kinds a class lacks.
2. *Unnamed specs* are named by their kind (`<kind>_<type>` when the spec fixes a type); duplicate names error.
3. *Extra columns.* The long table adds `cov_model` and `tau` (to tell formula and quantile tasks apart); the wide view
   adds family, status, message, warnings, secs. `size_order` / `rate_basis` are dropped from the table
   (`get_procedure_validity()` still reports them).
4. *SE row* is the Wald SE for every request, not an SE from the request's own procedure (keeps se as in 1.0.x).
5. *Wide `status`:* "timeout" if any call timed out, else the estimate call's status.
6. *Stored results drop lazy draws:* a stored `edi_result` drops its reference to the inference object, so
   `resampled_draws()` is empty for draws that would have been computed on demand (keeps fitted objects out of memory
   and fork transfers).
7. *CIs on by default:* default `quantities` computes CIs (1.0.x defaulted `compute_conf_intervals = FALSE` for speed).
   Vignettes that want the old speed pass `quantities = c("estimate", "se", "pval")`.
8. *Call order:* within a request the CI runs before the p-value, as in 1.0.x (one OrdinalPropOddsRegr score p-value
   moved 0.01928 -> 0.01927 otherwise: fit-history dependence, v1.1.0-TODO-301); rows are stored estimate/se/pval/ci.
9. *Accessor:* `get_results(wide = )` is an R6 method on InferenceSuite (last run); no standalone exported function.
10. *SimulationFramework:* one estimate row per rep x design x class with `request = NA`; refused rows recorded (larger
    files); summary has one row per request with MSE repeated; non-finite estimate / SE / p-value stored as NA with
    status "nonest".
11. *Regime registry keys* stay procedure kinds, now derived from each spec (family plus the arguments that tell kinds
    of one family apart); calibration CSVs work unchanged.

**Ruling.** Confirm all 11 choices as built. 2026-12-06, owner ("299ab: confirm all 11").

**Why.** No reason recorded.

**Rejected.** Changing any of the 11 (each could have changed independently).

<a id="DECISION-v1.1.0-TODO-299aa"></a>
### DECISION-v1.1.0-TODO-299aa: InferenceSuite / SimulationFramework on the long format: estimate_type / estimand as value vectors, quantities per request, shared seed per request, subsampling / m-out-of-n kept out?

- TODO: [v1.1.0-TODO-299](release_v1_1_0.md) (unified procedure API; plan `../new_feature_plans/v1_1_0/unified_procedure_api.md` §14 Phase 3; plan TODO-9).
- Raised 2026-12-06 by Claude (Phase 3 agent A's provisional choices 3-6, split from DECISION-v1.1.0-TODO-299y;
  rewritten the same day to ask only what 299y and v1.0.6-TODO-219 left open). Ruled in parts on 2026-12-06.

**Ruling (owner, 2026-12-06), yes to all four:**
- (a) `estimate_type` / `estimand` take value vectors; each value runs for every class; an unsupported value gives
  `status = "refused"` rows.
- (b) Per-request `quantities` (named list alongside the specs, values estimate / se / pval / ci; default all that
  apply; "estimate" always runs). Replaces the Suite's `compute_conf_intervals` and SimulationFramework's
  `inference_quantities` (both now `edi_defunct_argument`). The long table's column is `quantity`. The argument was
  first proposed as `verbs`; renamed at the owner's request ("verbs" is not the package's user-facing term).
- (c) One seed per request (class, formula, request), shared by its CI, p-value and SE and across estimate_type /
  estimand values; switch `EDI_INFERENCE_SUITE_SEED_PER_REQUEST` in `inference_suite.R`. Resampling numbers differ
  from 1.0.x, where the p-value continued the CI's random stream.
- (d) Subsampling and m-out-of-n stay out of the Suite, refused with a clear error
  (`run_all_inference_normalize_procedures()`), as in 1.0.x.

**Why.** (a), (b): "implement these changes in inferencesuite and simulationframework" after the explanation;
(c): "yes, share seed"; (d): "yes, too slow".

**Rejected.** Agent A's per-class named `estimate_type` vector (the long format makes it unnecessary); quantities
inside the specs (a spec should mean the same everywhere); the 1.0.x continued random stream for the p-value;
subsampling / m-out-of-n in the Suite.

<a id="DECISION-v1.1.0-TODO-299y"></a>
### DECISION-v1.1.0-TODO-299y: InferenceSuite / SimulationFramework API shape on the verbs: confirm the six provisional choices (result columns, sentinel labels, per-class estimate_type, quantities, seeds, refused families)?

- TODO: [v1.1.0-TODO-299](release_v1_1_0.md) (unified procedure API; plan `../new_feature_plans/v1_1_0/unified_procedure_api.md` §11, §14 Phase 3 agent A; plan TODO-9).
- Raised 2026-12-06 by Claude (Phase 3 agent A report). Each choice is built provisionally; numbers of deterministic procedures are unchanged.

**New signatures.** `InferenceSuite$run_all_inference(..., procedures = NULL, ..., estimate_type = "auto", estimand = "auto", ...)`
(`methods =` errors with `edi_defunct_argument` naming the `procedures = list(...)` replacement);
`SimulationFramework$new(..., inference_procedures = NULL, inference_quantities = c("pval", "ci"), ...)`
(`inference_types_and_params =` defunct the same way).

**The six choices (each: as built / alternative / recommendation).**
1. *Suite result columns.* Built: `method` / `type` keep the sentinel label; `ci_method` / `pval_method` renamed
   `ci_procedure` / `pval_procedure` (the resolved spec as text); new `estimate_type` column. Alternative: drop `method`
   (breaks the procedure-regime registry, slow-path rules and display). Recommend: as built.
2. *Sentinel labels as strings.* Built: `procedures` / `inference_procedures` accept labels such as `"wald"`, `"rand"`,
   meaning that sentinel's per-class spec (so `"wald"` runs a class's own asymptotic test where it has one; an explicit
   `edi_wald()` fails on e.g. `InferenceIncidNewcombeRiskDiff`). Alternative: specs only. Recommend: as built.
3. *Per-class `estimate_type` / `estimand`.* Built: one string, or a vector named by class; an unsupported value
   records the refusal in that class's rows. Recommend: as built.
4. *Simulation quantities.* Built: `inference_quantities` applies to every procedure (a Wald p-value + CI plus a
   randomization p-value only needs two runs). Alternative: a per-procedure override. Recommend: as built for v1.1.0;
   add the override only on demand.
5. *Seeds.* Built: the Suite gives each task's resampling its own seed (master + hash), so a resampling CI and
   p-value share draws; the simulation uses each object's seed. Changes resampling numbers only. Recommend: as built.
6. *Subsampling and m-out-of-n* are refused by the Suite (never Suite procedures in 1.0.x). Recommend: as built.

**Side effect worth knowing.** Six `InferenceSurvivalKMDiff` Suite bootstrap rows (studentized, bootstrap-t, BCa)
went from "nonest" to "ok": in 1.0.x an earlier resampling call marked the shared object nonestimable; the verbs run
isolated.

**Recommendation (Claude, agent A):** confirm all six as built.

**Ruling (choices 1 and 2).** 2026-12-06, owner: a breaking change to how InferenceSuite (and SimulationFramework)
store results, replacing both provisional choices. Choices 3-6 moved to DECISION-v1.1.0-TODO-299aa.
- *Requests replace labels.* `procedures` is a named list of specs (`list(wald = edi_wald(), rand =
  edi_randomization(r = 999))`); the names become the `request` column; `procedures = NULL` uses a default named set.
  The sentinel-label vocabulary (`method` / `type`) goes; a bare string may remain only as shorthand for the class's
  default procedure of that kind.
- *Long storage, one row per call* (class x estimand x estimate type x quantity x request), columns: `inference_class`,
  `response_type`, `design_family`, `likelihood_tier`, `estimand`, `estimate_type`, `request`, `quantity` (estimate / se /
  pval / ci; renamed from `verb`, owner 2026-12-06), `procedure` (resolved spec text incl. seed), `family`, `alternative`, `delta`, `alpha`, `value`, `lower`,
  `upper`, `status` (ok / refused / nonest / error / timeout, per call), `reason`, `message`, `warnings`, `secs`,
  `result` (list column of `edi_result`, dropped on CSV / JSON export), and `regime`, `n_eff`, `weight` on estimate rows.
- *Wide view is an accessor*, not storage: `get_results(wide = TRUE)` (one row per class x estimand x estimate type x
  request with estimate, se, pval, pval_status, ci_lower, ci_upper, ci_status) feeds the print table, plots and combined
  evidence.
- *SimulationFramework* uses the same columns plus `rep`, `truth`, `covered`.
- No converter for results saved by earlier EDI versions (owner 2026-12-06: "don't bother with the conversion from
  previous versions. Not many people are using EDI now"); the repo's own stored files keyed on the old labels are
  updated or regenerated as part of the change. Readers (display, plots, combined-evidence weights,
  procedure-regime and slow-path rules, calibration scripts, comprehensive suite registry, bulk Suite tests) move to
  `request` / `family` / `verb`.

**Why.** Owner: "I think we need a breaking change here given the unified API." Each number becomes traceable to the
call that produced it; a refusal is a row, not a hole; new verbs, quantities and estimands add rows, not columns.

**Rejected.** Keeping `method` / `type` as sentinel labels with `ci_procedure` / `pval_procedure` (agent A's
provisional shape); renaming `method` to `requested_procedure` in the wide table; specs-only `procedures` with no
shorthand was not ruled (bare string shorthand stays allowed).

<a id="DECISION-v1.1.0-TODO-299z"></a>
### DECISION-v1.1.0-TODO-299z: How do estimands carry parameters (time point, quantile level, subgroup level, ...)?

- TODO: [v1.1.0-TODO-299](release_v1_1_0.md) (unified procedure API; plan `../new_feature_plans/v1_1_0/unified_procedure_api.md` §14, roadmap-audit addition R2).
- Raised 2026-12-06 by Claude (roadmap audit, question A), ruled the same day.

**Context.** The roadmap adds many estimands that need a parameter to be defined: survival difference at time t,
RMST horizon, quantile treatment effect at level p, subgroup effect at a level, cumulative incidence for cause k, marginal
rate ratio at a reference exposure, effect in a target population. The per-call `estimand` was a bare string from a
literal list.

**Ruling.** Option 4: the per-call `estimand` takes a spec `edi_estimand(name, ...)` on the same schema / validation
machinery as procedure specs; a bare string is shorthand with all arguments "auto"; the resolved estimand spec enters
the memo key and `procedure_used()`. Parameters that select a target from one fit are estimand arguments; parameters
that change the fitted model are constructor arguments in the state key (R5). Phase 4 builds the spec and registers
today's (argument-free) estimands; parameterised estimands come with the plans that need them. 2026-12-06, owner.

**Why.** No reason recorded (owner chose option 4 after examples).

**Rejected.** (1) parameters on the object only (one object per value; no several targets from one fit); (2) encoding
parameters in the string (fragile parsing); (3) a separate `estimand_args` argument (two arguments that must agree);
(5) data-expanded names (discrete levels only); (6) one class per estimand family (class explosion); deferring the
parameterised form to a later release.

<a id="DECISION-v1.1.0-TODO-299u"></a>
### DECISION-v1.1.0-TODO-299u: One-sided p-values on `InferenceCountPoisson` (larger of the model p-value and the design jackknife-Wald p-value): refuse, halve, or combine one-sided tails?

- TODO: [v1.1.0-TODO-299](release_v1_1_0.md) (unified procedure API; plan `../new_feature_plans/v1_1_0/unified_procedure_api.md` §4b).
- Raised 2026-12-04 by Claude (Phase 2 family (a) agent report).

**Context.** `InferenceCountPoisson` reports the larger of its model-based and design-based (jackknife-Wald) p-values. A one-sided version has no single signed statistic. Family (a) refuses it today with `one_sided_not_supported`.

**Options.**
- (a) Refuse (current).
- (b) Halve the combined two-sided p-value using the model estimate's sign: exact when the two estimates agree in sign, slightly anti-conservative when they disagree (only near p ≈ 0.5).
- (c) Take the larger of the two one-sided p-values, each with its own estimate's sign (needs work in the class file).

**Recommendation (Claude, family (a) agent):** (a) for v1.1.0, (c) later.

**Ruling.** (a) refuse one-sided p-values on this class in v1.1.0 (as built); option (c) is scheduled as
v1.2.0-TODO-278. 2026-12-06, owner.

**Why.** No reason recorded (owner chose the recommendation).

**Rejected.** (b) halving the combined two-sided p-value (slightly anti-conservative when the two estimates disagree in
sign). (c) deferred, not rejected: v1.2.0-TODO-278.

<a id="DECISION-v1.1.0-TODO-299w"></a>
### DECISION-v1.1.0-TODO-299w: Public-argument-combination / checkmate-contract harness after the old methods go: rebuild its contracts from the spec schema, or restrict it to non-inference methods?

- TODO: [v1.1.0-TODO-299](release_v1_1_0.md) (unified procedure API; plan `../new_feature_plans/v1_1_0/unified_procedure_api.md` §14 Phase 3 / 4).
- Raised 2026-12-06 by Claude (Phase 3 agent B report).

**Context.** The harness in `R/package_tests/` (`public_argument_contract_registry.R`, `public_argument_combination_fixtures.R`,
`extract_checkmate_argument_contracts.R`, `generate_public_argument_combinations.R`, their smoke tests and CSVs) keys on
public methods and harvests each argument's domain from the method's checkmate asserts. The verbs validate through the
registry (`edi_validate_call()`, `EDI_UNIFIED_FAMILY_SCHEMA`), not checkmate, so once Phase 4 removes the old methods
the harness has almost nothing inference-related to harvest and `validate_registry()` fails (fewer than 5
high-priority methods). Phase 3 left its inventory keys on the old names on purpose; its data-shape cases already use
the verbs.

**Options.**
- (a) Rebuild its argument contracts from `EDI_UNIFIED_FAMILY_SCHEMA`: spec arguments (and verb arguments) become the
  domains, so argument-combination coverage carries over to the new API. More work (a schema-to-contract adapter, new
  fixtures, regenerated CSVs).
- (b) Restrict it to non-inference public methods (designs, etc.) and rely on the comprehensive harness and the
  data-shape matrix for the verbs. Cheaper; loses per-argument combination coverage of the specs.

**Recommendation (Claude, agent B):** (a); the registry schema already has every domain, so the adapter is small
compared with what the old checkmate harvest did.

**Ruling.** (a) rebuild the harness's argument lists from the registry's spec schema (`EDI_UNIFIED_FAMILY_SCHEMA`, verb arguments, class support), generated into the contracts CSV the harness and the Python `r_contract` checks read. Wider instruction: every consumer of argument domains and procedure support (argument-combination harness, checkmate-contract extraction, Python contracts, capability matrix, comprehensive registries) switches to the registry as the one source of truth; no consumer harvests checkmate asserts or old-method formals. 2026-12-06, owner.

**Why.** Owner: "Everything should switch to registry, the one source of truth."

**Rejected.** (b) restricting the harness to non-inference methods.

<a id="DECISION-v1.1.0-TODO-299v"></a>
### DECISION-v1.1.0-TODO-299v: `InferencePropGCompMeanDiff`: add block resampling (`edi_bootstrap(resample = ...)`) to its screened bootstrap sampler, or keep refusing `resample`?

- TODO: [v1.1.0-TODO-299](release_v1_1_0.md) (unified procedure API; plan `../new_feature_plans/v1_1_0/unified_procedure_api.md` §14 Phase 3, family (b) item C).
- Raised 2026-12-06 by Claude (Phase 3 class-override passthrough agent report).

**Context.** Phase 3 threaded `alternative` and `bootstrap_type` (spec `resample`) through the bootstrap overrides of
12 classes. `InferencePropGCompMeanDiff` now takes `alternative`, but its bootstrap uses its own screened sampler,
which resamples subjects only, so `edi_bootstrap(resample = "resample_blocks")` (and the other block schemes) stays
refused with a classed error for this class. Every other class with a bootstrap now supports the `resample` choices
its design allows. The 1.0.x method never supported block resampling either, so nothing regresses.

**Options.**
- (a) Keep refusing `resample` for this class in v1.1.0 (no change; the refusal names the class and the supported value).
- (b) Add block resampling to the screened sampler (new sampler work and its calibration check; a new TODO).

**Recommendation (Claude):** (a) for v1.1.0; open a TODO only if block designs with proportion g-computation come up.

**Ruling.** (a) keep refusing `resample` on `InferencePropGCompMeanDiff` in v1.1.0; (b) scheduled as v1.2.0-TODO-279. 2026-12-06, owner.

**Why.** No reason recorded (owner chose the recommendation).

**Rejected.** (b) deferred, not rejected: v1.2.0-TODO-279.

<a id="DECISION-v1.1.0-TODO-299r"></a>
### DECISION-v1.1.0-TODO-299r: Randomization CI fallback returns a Wald interval at level 1 − 2α: fix the level, or document it?

- TODO: [v1.1.0-TODO-299](release_v1_1_0.md) (unified procedure API; plan `../new_feature_plans/v1_1_0/unified_procedure_api.md` §14 Phase 2).
- Raised 2026-12-04 by Claude (Phase 2 family (c) agent report).

**Context.** Confirmed 1.0.x bug found by family (c): when the randomization CI search fails and `on_search_failure = "fallback"` (the default, DECISION-v1.1.0-TODO-299o), the returned interval is the search's seed interval, computed with `alpha * 2`. A "95%" call therefore returns a 90% Wald interval. The result's diagnostic note now states the true level.

**Options.**
- (a) Compute the fallback interval at `alpha` (values change only where the fallback fires; NEWS entry).
- (b) Keep it and document it.

**Recommendation (Claude, family (c) agent):** (a).

**Ruling.** (a) compute the fallback interval at the requested level 1 - alpha (1.0.x reused the search's seed interval at alpha * 2); NEWS entry. Implemented 2026-12-06 in `inference_all_abstract_rand_ci.R` (`randomization_ci_fallback_at_level()`; the seeds stay at alpha * 2) and the verb's diagnostic note. 2026-12-06, owner.

**Why.** No reason recorded (owner chose the recommendation).

**Rejected.** (b) keep the 1 - 2 alpha level and document it.

<a id="DECISION-v1.1.0-TODO-299t"></a>
### DECISION-v1.1.0-TODO-299t: Randomization CIs: accept only the auto `shift`, or let a CI use another shift?

- TODO: [v1.1.0-TODO-299](release_v1_1_0.md) (unified procedure API; plan `../new_feature_plans/v1_1_0/unified_procedure_api.md` §14 Phase 2).
- Raised 2026-12-04 by Claude (Phase 2 family (c) agent report).

**Context.** Both randomization CI paths fix the shift per response type, so the interval is on the estimand's scale (v1.0.7-TODO-119 estimand-scale checks). A CI under a different shift (e.g. additive on a count response) would report bounds on another scale than `compute_estimate()`. P-values accept every legal shift.

**Options.**
- (a) CIs accept only `shift = "auto"`; other values refused with `edi_unsupported_procedure` (implemented).
- (b) Allow any shift on CIs, with the result stating the scale of its bounds.

**Recommendation (Claude, family (c) agent):** (a).

**Ruling.** (c), a new option raised in discussion: remove `shift` from `edi_randomization()` and `edi_rand_bootstrap()`; the sharp-null shift is taken from the resolved estimand's scale in the estimand registry (R2 of plan §14: additive for differences, multiplicative for ratios, logit for odds ratios), so `delta`, p-values and CI bounds are always on the estimate's scale. Owner condition: it must do the same transform as before, i.e. for every class and its default estimand the derived shift equals the 1.0.x "auto" transform (`edi_rand_auto_shift()` by response type), so every golden randomization value is unchanged; where the two differ (classes refused today for a scale mismatch, e.g. `InferenceSurvivalRestrictedMeanDiff`, `InferenceSurvivalGehanWilcox`) the class keeps its 1.0.x behaviour until a ruling. `rand_shift_domain` moves to the estimand registry; the migration map maps `transform_responses` / `shift` to "removed; set by the estimand". Built in Phase 4 with R2. 2026-12-06, owner.

**Why.** Owner asked why the argument exists if only one shift is valid; then: "remove shift ... and take it from the estimand's scale. Ensure it does the same transform as previously."

**Rejected.** (a) CIs accept only shift = "auto" (keeps a redundant argument); (b) any shift on CIs with the scale stated.

<a id="DECISION-v1.1.0-TODO-299x"></a>
### DECISION-v1.1.0-TODO-299x: RMST / KM difference on interval-censored data (no analytic SE): should "auto" fall back to the bootstrap (as built) or to the jackknife (plan §5 generic rule)?

- TODO: [v1.1.0-TODO-299](release_v1_1_0.md) (unified procedure API; plan `../new_feature_plans/v1_1_0/unified_procedure_api.md` §5, §14 Phase 3).
- Raised 2026-12-06 by Claude (Phase 3 follow-up agent F; coordinator brief asked for the bootstrap).

**Context.** On left- or interval-censored data `InferenceSurvivalRestrictedMeanDiff` and `InferenceSurvivalKMDiff`
have no analytic SE; their 1.0.x `compute_asymp_confidence_interval()` / `compute_asymp_two_sided_pval()` silently
returned the nonparametric bootstrap interval / p-value. Phase 3 made "auto" on these data resolve to `edi_bootstrap()`
(RMST: BCa, KMDiff: percentile, B = 501; `procedure_used()` says bootstrap) for `compute_ci`, `compute_pval` and
`compute_se`, which reproduces the 1.0.x CI and p-value exactly with the same seed; an explicit `edi_wald()` (or
`edi_asymp(test = "native")`) is refused with `edi_unsupported_procedure` naming `edi_bootstrap()` and
`edi_wald(se = edi_jackknife())`. Right-censored data are unchanged. Plan §5 says an SE "auto" without a Wald SE falls
back to `edi_jackknife()`; 1.0.x gave no SE here, so there is no old number to match for `compute_se`.

**Options.**
- (a) Keep the bootstrap for all three verbs on these data (as built): one procedure for se / ci / pval, the class's
  documented variance strategy (interval_censored_survival_response.md TODO-8); CI and p-value match 1.0.x.
- (b) Bootstrap for ci / pval (1.0.x numbers), jackknife for `compute_se` (plan §5 rule). The KMDiff median's jackknife
  SE can be NA.
- (c) Jackknife-Wald for all three: follows §5 literally, but changes the 1.0.x CI and p-value.

**Recommendation (Claude, agent F):** (a).

**Ruling.** (d), a new option raised in discussion: refuse. On left- or interval-censored data
`InferenceSurvivalRestrictedMeanDiff` and `InferenceSurvivalKMDiff` have no default procedure for `compute_se()`,
`compute_ci()` or `compute_pval()`: "auto" and an explicit `edi_wald()` / `edi_asymp(test = "native")` raise
`edi_unsupported_procedure` (reason `no_interval_censoring_not_met`) naming `edi_bootstrap()` (which reproduces the 1.0.x
numbers) and `edi_wald(se = edi_jackknife())`. Right-censored data unchanged. Implemented 2026-12-06
(`EDI_INFERENCE_ANALYTIC_DATA_REQUIREMENTS`, `edi_unified_data_default_procedure()` returns no default unless an entry sets
`auto_falls_back`; test `test-unified-api-analytic-procedures-refused-without-standard-error.R`). NEWS entry with the
Phase 4 migration table. 2026-12-06, owner.

**Why.** Owner: "why can't we just refuse instead of running bootstrap or jackknife?" No class's default procedure is
a bootstrap (94 Wald, 4 native asymptotic, 3 exact, 2 randomization); the default never resamples, and the user
chooses the resampling procedure explicitly.

**Rejected.** (a) bootstrap default (the first Phase 3 build); (b) bootstrap for ci / pval with a jackknife SE; (c)
jackknife-Wald for all three.

<a id="DECISION-v1.1.0-TODO-299s"></a>
### DECISION-v1.1.0-TODO-299s: Accept 53 `approximate_*` draws cases (27 randomization, 26 m-out-of-n / subsampling) as golden exceptions now that results carry the draws actually used?

- TODO: [v1.1.0-TODO-299](release_v1_1_0.md) (unified procedure API; plan `../new_feature_plans/v1_1_0/unified_procedure_api.md` §14 Phase 2).
- Raised 2026-12-04 by Claude (Phase 2 family (c) agent report).

**Context.** Family (c) now returns the draws the p-value actually used (results no longer hold an object reference; ~1.3 KB saved). Every captured draw set reproduces its own p-value exactly (27/27), and every p-value and CI golden case passes. But 27 `approximate_*` draws cases differ from the golden, because the golden drew on a fresh object and these classes' draws depend on fit history (v1.1.0-TODO-301; `lmrob` uses the RNG, others warm starts). Largest: `InferenceContinRobustRegr` 0.07, `InferenceCountNegBin` 0.01; ordinal, Weibull and inflated-beta classes 1e-6 to 6e-3. Seven match a fit-observed-first object exactly. Case list in the family (c) scratchpad (`famc/gate/after/gate_results.csv`).

**Added 2026-12-04 (family (b) report):** 26 more cases of the same kind in `approximate_{m_out_of_n_bootstrap,subsampling}_distribution` on iterative classes: the draws are taken after the p-value method's own fit, whose warm start moves later fits; fitting first on a fresh object reproduces the differences exactly. Sizes: `InferenceOrdinalCauchitRegr` 207% relative, `InferenceOrdinalPropOddsRegr` 21%, `InferenceCountNegBin` 3% (also probit, stratified Cox and similar). Every m-out-of-n and subsampling p-value / CI case passes. Ids: family (b) scratchpad `draws_warmstart_cases.csv`. The sizes make v1.1.0-TODO-301 a real reproducibility bug, not a tolerance issue.

**Options.**
- (a) Accept the 53 as exceptions under DECISION-v1.1.0-TODO-299n / v1.1.0-TODO-301; the draws are the ones used.
- (b) Keep recomputing draws lazily on a fresh object (matches the golden, but are not the draws the p-value used, and results keep an object reference until read).

**Recommendation (Claude, family (c) agent):** (a); v1.1.0-TODO-301 fixes the underlying fit-history dependence.

**Ruling.** (a) accept the 53 cases as golden exceptions; results carry the draws the p-value actually used. 2026-12-06, owner.

**Why.** No reason recorded (owner chose the recommendation).

**Rejected.** (b) recompute draws lazily on a fresh object: matches the golden but returns draws the p-value did not use and keeps an object reference in every result.

**Revisit if** v1.1.0-TODO-301 (fit-history dependence) is fixed: re-capture these 53 cases and drop them from `accepted_golden_exceptions.csv`.

<a id="DECISION-v1.1.0-TODO-299q"></a>
### DECISION-v1.1.0-TODO-299q: Jonckheere-Terpstra exact test: give it an exact type so the verbs can reach it, or let it go when the old methods are removed?

- TODO: [v1.1.0-TODO-299](release_v1_1_0.md) (unified procedure API; plan `../new_feature_plans/v1_1_0/unified_procedure_api.md` §4b, §14 Phase 2).
- Raised 2026-12-04 by Claude (Phase 2 family (d) agent report).

**Context.** `InferenceOrdinalJonckheereTerpstraTest$compute_exact_two_sided_pval_for_treatment_effect()` exists and its C++ already computes exact one-sided `p_lower` / `p_upper`, but the class declares no `exact_test` capability or exact type, so no verb reaches it; under DECISION-v1.1.0-TODO-299b the old method is removed in v1.1.0 and the exact JT test would disappear.

**Options.**
- (a) Add an exact type `"Jonckheere_Terpstra"` (family (d) schema change; coordinator adds the capability and class-support entry), with one-sided support from the existing C++ tails.
- (b) Let it go (NEWS lists it as removed).

**Recommendation (Claude, Phase 2 family (d) agent):** (a).
- **Ruling:** (a), 2026-12-04, owner: "do the recommendations". Add an exact type `"Jonckheere_Terpstra"` for `InferenceOrdinalJonckheereTerpstraTest` (family (d) schema; coordinator adds the `exact_test` capability and class-support entry), with one-sided support from the existing C++ tails `p_lower` / `p_upper`.
- **Why:** Owner accepted the recommendation ("do the recommendations").
- **Rejected:** (b) let it go.
- **Revisit if:** the exact enumeration proves too slow at typical n (then gate it on n like other exact paths).

<a id="DECISION-v1.1.0-TODO-299p"></a>
### DECISION-v1.1.0-TODO-299p: One-sided Zhang exact test with the Stouffer combination: refuse, allow, or use mid-p z-scores?

- TODO: [v1.1.0-TODO-299](release_v1_1_0.md) (unified procedure API; plan `../new_feature_plans/v1_1_0/unified_procedure_api.md` §4b, §14 Phase 2).
- Raised 2026-12-04 by Claude (Phase 2 family (d) agent report).

**Context.** One-sided Zhang combines one-sided component p-values. With `combination = "Stouffer"`, a component whose one-sided p-value is 1 gives z = −Inf and pins the combined p-value at 1 (seen on the KK14 fixture). Fisher and min_p combinations have no such degeneracy and are supported one-sided.

**Options.**
- (a) Refuse one-sided Zhang with Stouffer (`one_sided_not_supported`); currently implemented.
- (b) Allow it: valid at level alpha, but no power whenever any component's one-sided p-value is 1.
- (c) Use mid-p z-scores: no degeneracy, but the level is no longer guaranteed.

**Recommendation (Claude, Phase 2 family (d) agent):** (a).
- **Ruling:** (a), 2026-12-04, owner: "do the recommendations". One-sided Zhang with `combination = "Stouffer"` is refused with `one_sided_not_supported`; Fisher and min_p combinations stay supported one-sided.
- **Why:** Owner accepted the recommendation ("do the recommendations").
- **Rejected:** (b) allow it; (c) mid-p z-scores.
- **Revisit if:** a level-preserving fix for the degenerate component (z = −Inf) is found.

<a id="DECISION-v1.1.0-TODO-299o"></a>
### DECISION-v1.1.0-TODO-299o: Randomization CI search failure (`ci_search_control$fallback`): spec argument, keep the 1.0.x default only, or default to NA?

- TODO: [v1.1.0-TODO-299](release_v1_1_0.md) (unified procedure API; plan `../new_feature_plans/v1_1_0/unified_procedure_api.md` §4a).
- Raised 2026-12-04 by Claude (Phase 2 prep agent report).

**Context.** `ci_search_control$fallback` (`"fallback"` / `"na"` / `"error"`) decides what `compute_rand_confidence_interval()` returns when the randomization CI search cannot bracket the interval. `"fallback"` (the 1.0.x default) returns the Wald / asymptotic interval instead, so the result is a different procedure's answer under the randomization label. DECISION-v1.1.0-TODO-299k put the rest of `ci_search_control` into `edi_numerics()`, but its "revisit if" excludes entries that change which procedure runs; this is one, so it was left out and the verbs currently always use `"fallback"`.

**Options.**
- (a) A spec argument, `edi_randomization(on_search_failure = "fallback" | "na" | "error")`, default `"fallback"` (1.0.x results reproduce). When the fallback fires, the result's `procedure_used()` names the procedure that actually produced it.
- (b) Keep the 1.0.x behaviour with no argument.
- (c) As (a) but default `"na"`: a randomization CI is either a randomization CI or NA (behaviour change, NEWS).

**Recommendation (Claude, Phase 2 prep agent):** (a). Not blocking: the randomization family agent wires today's default meanwhile.
- **Ruling:** (a), 2026-12-04, owner: "do (a) a spec argument edi_randomization(on_search_failure = "fallback" | "na" | "error"), keeping "fallback" as the default and making procedure_used() say a Wald interval was returned". `edi_randomization(on_search_failure = "fallback" | "na" | "error")`, default `"fallback"` (1.0.x results reproduce); when the fallback fires, `procedure_used()` names the Wald / asymptotic procedure that produced the interval. Migration map: `ci_search_control$fallback` → `spec:on_search_failure`.
- **Why:** Owner chose the recommendation.
- **Rejected:** (b) keep 1.0.x with no argument; (c) default `"na"`.
- **Revisit if:** the fallback fires often enough in the calibration study that a randomization-labelled call usually returns a Wald interval (then reconsider default `"na"`).

<a id="DECISION-v1.1.0-TODO-299n"></a>
### DECISION-v1.1.0-TODO-299n: Snapshot hygiene: flag the `GCompRiskDiff` subsampling-sensitivity case nondeterministic, and open a TODO for `approximate_*` draws depending on fit history?

- TODO: [v1.1.0-TODO-299](release_v1_1_0.md) (unified procedure API; plan `../new_feature_plans/v1_1_0/unified_procedure_api.md` §14 Phase 1).
- Raised 2026-12-04 by Claude (Phase 1 foundation agent report).

**Context.** Phase 1's gate found that `InferenceIncidGCompRiskDiff$compute_subsampling_sensitivity(B = 49)` does not reproduce its own golden value on a fresh object (`n_finite` 47 vs 46 in the first grid row); Phase 0's 10% rerun missed it. Separately, `approximate_*_distribution` draws on the same object depend on earlier fits (warm starts), by up to 2.9e-2 relative; the verbs work around it by drawing on a `duplicate()`.

**Options.**
- (a) Mark the case `nondeterministic = TRUE` in the snapshot and open a v1.1.0 TODO for the warm-start dependence of resampling draws (a reproducibility bug: same seed, different draws).
- (b) Mark the case only; treat the warm-start dependence as acceptable.

**Recommendation (Claude, Phase 1 agent):** (a).
- **Ruling:** (a) both, 2026-12-04, owner: "v1.1.0-TODO-299n: both". The `InferenceIncidGCompRiskDiff` `compute_subsampling_sensitivity` case (`fc5d5086f5ee0ce8`) is flagged `nondeterministic = TRUE` in `unified_api_golden.rds` and the CSV index (with a note in `meta$nondeterministic_manual`), and v1.1.0-TODO-301 is opened for the warm-start dependence of resampling draws.
- **Why:** No reason recorded beyond accepting the recommendation.
- **Rejected:** (b) flag the case only and accept the warm-start dependence.
- **Revisit if:** the warm-start dependence turns out to be confined to solver-tolerance differences.

<a id="DECISION-v1.1.0-TODO-299m"></a>
### DECISION-v1.1.0-TODO-299m: Export the result accessors as `spec()` / `draws()` / `statistic()` / `bias()`, or as `edi_spec()` etc.?

- TODO: [v1.1.0-TODO-299](release_v1_1_0.md) (unified procedure API; plan `../new_feature_plans/v1_1_0/unified_procedure_api.md` §14 Phase 1).
- Raised 2026-12-04 by Claude (Phase 1 foundation agent report).

**Context.** Phase 1 exports four S3 generics for `edi_result`. Short names collide with other packages (`readr::spec` exists; `statistic`/`bias` are common), so whichever package is attached last masks the other.

**Options.**
- (a) Keep the short names (plan §6 as written). Consequence: masking warnings on attach; users of readr get `spec()` masked.
- (b) Rename to `edi_spec()`, `edi_draws()`, `edi_statistic()`, `edi_bias()`, matching the `edi_*` spec constructors. Consequence: longer, but no masking; plan §6 and the migration map change wording only.

**Recommendation (Claude):** (b), for consistency with the `edi_*` constructors and no masking.
- **Ruling:** (c), a new option, 2026-12-04, owner: "I don't like edi_spec. Think of a new verb that does not conflict." then "Go with option A". The accessors are `procedure_used()` (the resolved spec), `resampled_draws()`, `test_statistic()` and `estimated_bias()`. None is exported by any of the 798 packages installed on the owner's machine (checked 2026-12-04; `spec` clashes with readr / vroom, `statistic` with coin, `bias` with mlr3measures). CRAN-wide clashes are left to the Phase 4 release checks.
- **Why:** Owner disliked `edi_spec()`; option A names say what is returned and avoid the `get_*` prefix, which in EDI means an R6 method on the inference object.
- **Rejected:** (a) the short names `spec()` / `draws()` / `statistic()` / `bias()` (masking); (b) `edi_spec()` etc. (owner disliked); option B `get_procedure()` / `get_draws()` / `get_statistic()` / `get_bias()` (confusable with R6 getters).
- **Revisit if:** a CRAN package exporting one of these names turns up in the Phase 4 checks.

<a id="DECISION-v1.1.0-TODO-299l"></a>
### DECISION-v1.1.0-TODO-299l: What does the verb-level `delta` mean on ratio estimands, where 0 is not the null?

- TODO: [v1.1.0-TODO-299](release_v1_1_0.md) (unified procedure API; plan `../new_feature_plans/v1_1_0/unified_procedure_api.md` §14 Phase 1).
- Raised 2026-12-04 by Claude (Phase 1 foundation agent report).

**Context.** The verbs default `delta = 0`, but the GComp risk-ratio (and other ratio-scale) classes today default `delta = NULL` to their own null value (1, or 0 on the log scale). A verb default of 0 on a ratio scale would test an impossible null.

**Options.**
- (a) `delta = "auto"` on `compute_pval`, resolved from the class's estimand scale (0 for differences and log-ratios, 1 for ratios reported on the natural scale); recorded on the result like any other auto. Consequence: signature in plan §3 changes from `delta = 0` to `delta = "auto"`.
- (b) Define `delta` always on the scale of `compute_estimate()` with null 0, i.e. ratios tested on the log scale. Consequence: a user giving `delta = 1.2` for a risk ratio must pass `log(1.2)`.

**Recommendation (Claude):** (a).
- **Ruling:** (c), a new option, 2026-12-04, owner: "I think we should disallow in the registry. delta is the shift in the sharp null. It only works on the real number line which is why we use the transformations."
  - `delta` is always an additive shift on the real line, with null 0: a difference, or the transformed scale chosen by `shift` (log ratio, log odds) per DECISION-v1.1.0-TODO-299k. The verb default stays `delta = 0` (plan §3 unchanged).
  - A ratio-scale null (`delta` given on the natural ratio scale, null 1) is not a shift and is not offered: the registry declares, per class and estimand, whether a nonzero `delta` is supported, and the validator refuses one where it is not (`edi_unsupported_procedure`, reason `delta_not_a_real_line_shift`).
  - Affected in 1.0.x: the G-computation incidence classes with `estimand_type = "RR"` (`helper_gcomp.R` `default_null_value()` returns 1; the `delta = NULL` defaults in `inference_incidence_gcomp.R`, `inference_incidence_gcomp_abstract.R`, `inference_incidence_KK_gcomp_abstract.R`). Under the verbs, `delta = 0` means no effect (RR = 1); a nonzero `delta` is refused for the RR estimand. The migration map sends an old `delta = NULL` / `delta = 1` on these classes to `delta = 0`, and any other old ratio-scale `delta` has no replacement (listed in NEWS as a removed capability).
- **Why:** Owner: "delta is the shift in the sharp null. It only works on the real number line which is why we use the transformations."
- **Rejected:** (a) `delta = "auto"` resolved from the estimand scale (would keep ratio-scale nulls); (b) as worded, `delta` silently reinterpreted on the log scale for ratio classes (the ruling refuses instead of reinterpreting).
- **Revisit if:** users need a non-unit ratio null on the RR classes; the route then is a log-scale estimand with `shift = "multiplicative"`, not a ratio-scale `delta`.

<a id="DECISION-v1.1.0-TODO-299k"></a>
### DECISION-v1.1.0-TODO-299k: Old arguments with no spec argument yet: add each to a spec / `edi_control()`, or drop it?

- TODO: [v1.1.0-TODO-299](release_v1_1_0.md) (unified procedure API; plan `../new_feature_plans/v1_1_0/unified_procedure_api.md` §14 Phase 1).
- Raised 2026-12-04 by Claude (Phase 1 foundation agent report).

**Context.** The Phase 1 migration map marks these old-method arguments `unmapped`: `transform_responses`, `args_for_type`, `zero_one_logit_clamp`, `weighting_unit_type`, `subsampling_type`, `root_tolerance` / `max_root_iterations`, `max_expansions`, `rand_bootstrap_draws`; and the setter `set_likelihood_test_variance()` (v1.1.0-TODO-174), currently only part of the memo key. The old methods are removed in v1.1.0 (DECISION-v1.1.0-TODO-299b), so an argument with no new home disappears.

**Options.**
- (a) Give every one a home: procedure-defining ones as spec arguments (`transform_responses`, `args_for_type`, `weighting_unit_type`, `subsampling_type`, `rand_bootstrap_draws`, the likelihood-test variance as `edi_asymp(variance = )`); numerical tuning (`root_tolerance`, `max_root_iterations`, `max_expansions`, `zero_one_logit_clamp`) in `edi_control()`.
- (b) As (a), but drop the numerical-tuning ones (internal constants only).
- (c) Decide per argument.

**Recommendation (Claude):** (a); it keeps every 1.0.x result reachable, which the golden gate relies on.
- **Ruling:** (a) as revised, 2026-12-04, owner: "v1.1.0-TODO-299k: rule as recommended with edi_numerics". Per argument (investigated 2026-12-04 in the coordinator session):
  - **Dropped:** `rand_bootstrap_draws` (internal common-random-numbers plumbing for the CI search; the verbs' memo shares draws keyed on spec and seed).
  - **Become `resample`:** `subsampling_type` → `edi_subsampling(resample = )` (new schema argument) and `weighting_unit_type` → `edi_bootstrap(weights = "bayesian", resample = )`. Both are `bootstrap_type` under another name: same validator `assert_valid_bootstrap_type()`, same values (`within_blocks` / `resample_blocks`), same 4 blocking designs; `resample = "design_default"` reproduces today's `NULL`.
  - **Spec arguments:** `args_for_type` → `edi_exact(combination = "Fisher" | "Stouffer" | "min_p")` (Zhang only); `set_likelihood_test_variance()` → `edi_asymp(variance = "model" | "robust")`; `transform_responses` → `edi_randomization(shift = "auto" | "additive" | "multiplicative" | "logit")` and the same on `edi_rand_bootstrap()`. `shift = "auto"` resolves by response type (today's p-value behaviour); the migration map sends an old `"none"` to `"additive"` on `approximate_randomization_distribution_*` and to `"auto"` on `compute_rand_two_sided_pval`, removing today's two meanings of `"none"`; the domain checks (log needs positive, logit needs [0, 1], Zhang incidence needs additive) become registry predicates. `shift` and the verb `delta` scale must resolve consistently (DECISION-v1.1.0-TODO-299l).
  - **`edi_numerics()`**, passed as `edi_control(numerics = edi_numerics(...))`: `zero_one_logit_clamp`, `root_tolerance`, `max_root_iterations`, `max_expansions` (today duplicated as a top-level argument and a `ci_search_control` entry) and every `ci_search_control` entry (`fallback` and `seed` to be checked for being procedure choices first). Defaults unchanged (1.0.x reproducible under D2), ranges from the schema, entries that change a result in the memo key.
- **Why:** Owner: "rule as recommended with edi_numerics" (asked for a numerical options list for the tuning arguments).
- **Rejected:** (b) drop the numerical-tuning arguments; (c) decide per argument without a common home.
- **Revisit if:** a `ci_search_control` entry turns out to change which procedure runs rather than how it converges (move it to a spec argument).

<a id="DECISION-v1.1.0-TODO-299j"></a>
### DECISION-v1.1.0-TODO-299j: Adopt the spec vocabulary Phase 1 had to add beyond the plan, or rename before Phase 2?

- TODO: [v1.1.0-TODO-299](release_v1_1_0.md) (unified procedure API; plan `../new_feature_plans/v1_1_0/unified_procedure_api.md` §14 Phase 1).
- Raised 2026-12-04 by Claude (Phase 1 foundation agent report).

**Context.** To express every old method, Phase 1 added values the plan does not name:
- `edi_wald(se = "class_default", df = "class_default")`; the v1.1.0-TODO-294 HC names are legal in the schema but no class supports them yet.
- `information = "adaptive"` (today's `"auto"` information preference).
- `edi_asymp(test = "native" / "log_rank" / "lik_ratio_bartlett")`, plus `B` / `seed` on `edi_asymp` for the approximate Bartlett; `test = "auto"` falls back to `"native"`, then `"log_rank"`, when neither LR nor score exists (extends DECISION-v1.1.0-TODO-299d).
- `edi_randomization(type = "standard", statistic = "class_statistic")` (the KK Wilcoxon statistic).
- `resample = "design_default"`.
- `centered` / `basic` types on the m-out-of-n bootstrap and subsampling.
- `pval_epsilon = "auto"` instead of the plan's constant 0.005, because Zhang exact uses 1e-6.
- The plan names both `na_policy` (spec) and `na.rm` (control); Phase 1 accepts only `na_policy = "auto"`.

Renaming after Phase 2 means touching every family's registry fragment and the migration map again.

**Options.**
- (a) Adopt as named; update plan §4/§5 to list them.
- (b) Rename some before Phase 2 (owner to give names).

**Recommendation (Claude, Phase 1 agent):** (a); and settle `na_policy` vs `na.rm` as one argument in `edi_control()`.
- **Ruling:** (a), 2026-12-04, owner: "v1.1.0-TODO-299j: Keep the extra spec values Phase 1 had to add beyond the plan". The values listed above are adopted as named; plan §4 lists them.
- **Why:** No reason recorded beyond the ruling.
- **Rejected:** (b) rename some before Phase 2.
- **Revisit if:** a name proves confusing in the Phase 2 family work or the Rd. Follow-up ruled 2026-12-04 (owner, "merge into one"): `na_policy` (spec) and `na.rm` (control) become one argument in `edi_control()`, keeping the 1.0.x name `na.rm`; the spec-level `na_policy` is removed from `edi_bootstrap()` and the schema.

<a id="DECISION-v1.1.0-TODO-299i"></a>
### DECISION-v1.1.0-TODO-299i: Old-method behaviour the Phase 1 golden gate exposed: accept the verbs' (correct) behaviour, or fix the old methods first?

- TODO: [v1.1.0-TODO-299](release_v1_1_0.md) (unified procedure API; plan `../new_feature_plans/v1_1_0/unified_procedure_api.md` §14 Phase 1).
- Raised 2026-12-04 by Claude (Phase 1 foundation agent report).

**Context.** The Phase 1 gate ran 5,667 golden cases (every class × method); 15 still differ, none from the new dispatch:
1. **`set_testing_type()` is silently ignored (8 cases).** On `InferenceContinOLS`, `InferenceOrdinalKKGLMM`, `InferenceSurvivalDepCensTransformRegr` and `InferenceSurvivalWeibullRegr`, `compute_asymp_*()` under testing type score / gradient / LR / Bartlett returns the Wald value; the named `compute_score_*()` etc. differ. The verb returns the real test. A silent wrong answer in 1.0.x.
2. **`bootstrap_type` ignored on a non-blocking design (2).** `InferenceIncidGCompRiskRatio` m-out-of-n with `"within_blocks"` / `"resample_blocks"` on iBCRD returns a value where other classes refuse (182 refusals in the snapshot); the verb refuses.
3. **Two old methods disagree (1).** `InferenceOrdinalPairedSignTest`: `compute_asymp_two_sided_pval(delta = 0.25)` refuses, `compute_wald_two_sided_pval(delta = 0.25)` returns a value; the verb returns the value.
4. **Class wrapper vs generic (1).** `InferenceSurvivalDepCensTransformRegr$compute_bootstrap_confidence_interval_studentized()` differs from the generic `type = "studentized"`; the verb matches the generic.
5. **Golden not reproducible (1).** See DECISION-v1.1.0-TODO-299n.
6. **Solver tolerance (2).** `InferenceOrdinalStereotypeLogitRegr` asymptotic CI differs 2.7e-6 relative (above `tol_solver` 1e-6, within 10x).

The old methods are removed in v1.1.0 anyway (DECISION-v1.1.0-TODO-299b).

**Options.**
- (a) Accept the verbs' behaviour, list items 1–4 in NEWS as behaviour changes, record them as accepted golden exceptions, and open a v1.0.7 TODO to fix item 1 in the 1.0.x line (silent wrong answer).
- (b) Fix the old methods first, recapture those cases, then proceed.

**Recommendation (Claude, Phase 1 agent):** (a); item 6 accepted as solver tolerance.
- **Ruling:** (a) in part, 2026-12-04, owner: "keep the verbs' correct behavior according to our new plan". The verbs keep their behaviour for items 1–4; those cases are recorded as accepted golden exceptions and listed in NEWS as behaviour changes; item 6 is accepted as solver tolerance; item 5 is handled by DECISION-v1.1.0-TODO-299n.
- **Why:** Owner: "keep the verbs' correct behavior according to our new plan".
- **Rejected:** (b) fix the old methods first and recapture.
- **Revisit if:** No 1.0.x action for the silent `set_testing_type()` wrong answer (item 1): owner 2026-12-04, "skip" (no v1.0.7 fix and no 1.0.x NEWS note; the setter is removed in v1.1.0 per DECISION-v1.1.0-TODO-299b). Revisit if a 1.0.x release after v1.0.7 is planned or a user reports it.

<a id="DECISION-v1.1.0-TODO-299h"></a>
### DECISION-v1.1.0-TODO-299h: `edi_result`: a classed numeric with attributes, or a list with `$value`?

- **TODO:** [v1.1.0-TODO-299](release_v1_1_0.md): **One entry point per quantity** (four verbs with procedure specs and
  smart defaults). Plan: `../new_feature_plans/v1_1_0/unified_procedure_api.md` Q7.
- **Context:** §6. Every verb returns its value plus the resolved spec, seed, estimand, estimate type, and `draws()` / `statistic()` / `bias()`.
- **Options:**
  - (a) classed numeric with attributes: `ci[2] - ci[1]`, `expect_equal()` and arithmetic keep working; attributes can be dropped by some operations.
  - (b) list with `$value`: cleaner, nothing lost silently, but every caller writes `$value`.
- **Recommendation (Claude, 2026-12-04):** (a).
- **Raised:** 2026-12-04, by Claude, in the plan's open questions; filed the same day.
- **Ruling:** (a), 2026-12-04, owner: "do your recommendations" (Claude's recommendation): `edi_result` is a classed numeric with attributes (arithmetic and `expect_equal()` keep working).
- **Why:** No reason recorded beyond accepting the recommendation.
- **Rejected:** (b) a list with `$value`.
- **Revisit if:** an operation that silently drops the attributes causes real confusion in users' code.

<a id="DECISION-v1.1.0-TODO-299g"></a>
### DECISION-v1.1.0-TODO-299g: Raise the `B` / `r` defaults and enumerate the randomization distribution exactly when feasible?

- **TODO:** [v1.1.0-TODO-299](release_v1_1_0.md): **One entry point per quantity** (four verbs with procedure specs and
  smart defaults). Plan: `../new_feature_plans/v1_1_0/unified_procedure_api.md` Q6.
- **Context:** §5 and §9. Today `B = 501` (bootstrap), `r = 501` (randomization), 199 (parametric bootstrap). The draft sizes `B` so each tail of the interval holds at least 25 draws (999 at alpha = 0.05; 1999 for BCa / studentized), uses 999 / 1999 draws for randomization p-values / CIs, and enumerates all assignments when there are at most 10,000.
- **Options:**
  - (a) yes, as drafted: more accurate tails, about 2-4x slower.
  - (b) keep 501 / 501 / 199.
  - (c) (a) for CIs only, keep 501 for p-values.
- **Recommendation (Claude, 2026-12-04):** (a).
- **Raised:** 2026-12-04, by Claude, in the plan's open questions; filed the same day.
- **Ruling:** (a), 2026-12-04, owner: "do your recommendations" (Claude's recommendation): raise the defaults as drafted: `B` sized for 25 draws per tail (999 at alpha = 0.05; 1999 for BCa / studentized), 999 / 1999 randomization draws for p-values / CIs, exact enumeration at most 10,000 assignments; 199 kept for the parametric bootstrap.
- **Why:** No reason recorded beyond accepting the recommendation.
- **Rejected:** (b) keep 501 / 501 / 199; (c) raise for CIs only.
- **Revisit if:** the 2-4x slowdown makes common workflows (Suite, simulations) impractical.

<a id="DECISION-v1.1.0-TODO-299f"></a>
### DECISION-v1.1.0-TODO-299f: `procedure = "auto"` for likelihood classes: keep Wald (1.0.x behaviour), or switch to the likelihood-ratio test?

- **TODO:** [v1.1.0-TODO-299](release_v1_1_0.md): **One entry point per quantity** (four verbs with procedure specs and
  smart defaults). Plan: `../new_feature_plans/v1_1_0/unified_procedure_api.md` Q5.
- **Context:** §5. The default procedure for `compute_pval()` / `compute_ci()` on GLM / Cox / quantile classes. Wald uses the DECISION-v1.1.0-TODO-294 HC default SE; LR is model-based (no robust analogue) and its CI needs a null refit per endpoint search step.
- **Options:**
  - (a) Wald with the HC tier SE (1.0.x behaviour plus TODO-294).
  - (b) LR: often better small-n calibration under a correct model, slower, not robust to misspecification.
- **Recommendation (Claude, 2026-12-04):** (a): robust by default, and consistent with the TODO-294 ruling.
- **Raised:** 2026-12-04, by Claude, in the plan's open questions; filed the same day.
- **Ruling:** (a), 2026-12-04, owner: "do your recommendations" (Claude's recommendation): `procedure = "auto"` for likelihood classes is Wald with the DECISION-v1.1.0-TODO-294 HC tier SE (1.0.x behaviour plus TODO-294).
- **Why:** No reason recorded beyond accepting the recommendation.
- **Rejected:** (b) the likelihood-ratio test by default.
- **Revisit if:** the calibration study shows HC Wald clearly worse than LR on the likelihood classes at the sample sizes users run.

<a id="DECISION-v1.1.0-TODO-299e"></a>
### DECISION-v1.1.0-TODO-299e: `edi_bootstrap(type = "auto")`: keep each class's 1.0.x default, or BCa where the jackknife exists?

- **TODO:** [v1.1.0-TODO-299](release_v1_1_0.md): **One entry point per quantity** (four verbs with procedure specs and
  smart defaults). Plan: `../new_feature_plans/v1_1_0/unified_procedure_api.md` Q4.
- **Context:** §5. Today `type = NULL` resolves per class. BCa is second-order accurate but costs n extra fits for the acceleration and is unavailable where the jackknife is NA (DECISION-v1.1.0-TODO-5d classes).
- **Options:**
  - (a) keep each class's 1.0.x resolution: no result changes.
  - (b) BCa where the jackknife is available, percentile otherwise: better coverage, slower, results change.
- **Recommendation (Claude, 2026-12-04):** (a) for v1.1.0; (b) only with a calibration comparison.
- **Raised:** 2026-12-04, by Claude, in the plan's open questions; filed the same day.
- **Ruling:** (a), 2026-12-04, owner: "do your recommendations" (Claude's recommendation): `edi_bootstrap(type = "auto")` keeps each class's 1.0.x resolution (today's `type = NULL`); no results change.
- **Why:** No reason recorded beyond accepting the recommendation.
- **Rejected:** (b) BCa where the jackknife exists.
- **Revisit if:** a calibration comparison shows BCa clearly better than the 1.0.x defaults.

<a id="DECISION-v1.1.0-TODO-299d"></a>
### DECISION-v1.1.0-TODO-299d: `edi_asymp(test = "auto")`: `"lik_ratio"`, or the Bartlett-approximate LR at small n?

- **TODO:** [v1.1.0-TODO-299](release_v1_1_0.md): **One entry point per quantity** (four verbs with procedure specs and
  smart defaults). Plan: `../new_feature_plans/v1_1_0/unified_procedure_api.md` Q3.
- **Context:** §5. Only used when a user asks for `edi_asymp()` without naming a test. The draft picks `"lik_ratio"` where registered, else `"score"`. The claim that LR is usually better calibrated than score at small n is not yet checked against the calibration study.
- **Options:**
  - (a) `"lik_ratio"` (else score).
  - (b) `"lik_ratio_bartlett_approx"` below an n threshold where supported, else (a): better two-sided size at small n, about 60-90% of a calibration replicate's cost in the tier-1 study (Nov 8 learning).
- **Recommendation (Claude, 2026-12-04):** (a), and check the calibration study before ruling.
- **Raised:** 2026-12-04, by Claude, in the plan's open questions; filed the same day.
- **Ruling:** (a), 2026-12-04, owner: "v1.1.0-TODO-299d rule (a)". `edi_asymp(test = "auto")` resolves to
  `"lik_ratio"` where the class registers it, else `"score"`, else the call is refused. No n threshold; the Bartlett
  variants stay opt-in.
- **Why:** No reason recorded.
- **Rejected:** (b) Bartlett-approximate LR below an n threshold.
- **Watch:** the claim that LR is better calibrated than score at small n was not checked against the calibration
  study before this ruling; the plan's TODO-2 checks it when it builds the resolution rule.
- **Revisit if:** the calibration study shows score (or Bartlett-approximate LR) clearly better calibrated than LR
  on the classes that register both.

<a id="DECISION-v1.1.0-TODO-299c"></a>
### DECISION-v1.1.0-TODO-299c: `estimate_type = "auto"`: always `"raw"`, or `"firth"` when the fit is separated and the class supports Firth?

- **TODO:** [v1.1.0-TODO-299](release_v1_1_0.md): **One entry point per quantity** (four verbs with procedure specs and
  smart defaults). Plan: `../new_feature_plans/v1_1_0/unified_procedure_api.md` Q2.
- **Context:** §5. Every verb takes `estimate_type = "auto"`; the draft resolves it to `"raw"` (today's default). Firth is a v1.1.0 plan (`firth_*`); under separation the raw MLE is infinite and every procedure returns NA.
- **Options:**
  - (a) always `"raw"`: predictable; separated fits stay NA with the existing nonestimable reason.
  - (b) `"firth"` when separation is detected and the class supports Firth: a finite answer by default, but which estimator runs then depends on the data (recorded on the result).
- **Recommendation (Claude, 2026-12-04):** (a) for now; revisit after Firth ships, since (b) depends on it.
- **Raised:** 2026-12-04, by Claude, in the plan's open questions; filed the same day.
- **Ruling:** (a), 2026-12-04, owner: "v1.1.0-TODO-299c rule (a)". `estimate_type = "auto"` always resolves to
  `"raw"`; a separated fit stays NA with its existing nonestimable reason. Firth stays opt-in
  (`estimate_type = "firth"`) once it ships.
- **Why:** No reason recorded (matches the recommendation: predictable, and Firth does not exist yet).
- **Rejected:** (b) automatic Firth under separation.
- **Revisit if:** Firth ships and the calibration study shows separated cells are common enough that NA by default
  costs users real answers.

<a id="DECISION-v1.1.0-TODO-299b"></a>
### DECISION-v1.1.0-TODO-299b: Remove the old procedure methods in v1.1.0, or deprecate in v1.1.0 and remove in v2.0.0?

- **TODO:** [v1.1.0-TODO-299](release_v1_1_0.md): **One entry point per quantity.** Plan:
  `../new_feature_plans/v1_1_0/unified_procedure_api.md` §9.
- **Context:** the draft (moved from v2.0.0 to v1.1.0 the same day at the owner's request) kept the old
  per-procedure methods and the `testing_type` / `information_preference` / `estimate_type` / `estimand` setters as
  deprecation wrappers through 1.x, removing them in v2.0.0 (`release_v2_0_0.md` is where public-contract breaks
  normally land).
- **Options:**
  - (a) remove in v1.1.0, no deprecation period.
  - (b) deprecation wrappers in v1.1.0, removal in v2.0.0.
- **Recommendation:** (b) was the draft's default; none argued.
- **Raised:** 2026-12-04, by the plan draft.
- **Ruling:** (a), 2026-12-04, owner: "we should deprecate immediately, there are not many users of EDI yet. We
  don't need a staggered rollout". The old methods and setters are removed in v1.1.0; each public one leaves a
  defunct stub that errors with `edi_defunct_procedure_method` and names the replacement call; NEWS carries the old →
  new migration table. v2.0.0-TODO-11 (the removal-only item) was deleted.
- **Why:** few users of EDI so far, so a staggered rollout is not worth its cost (owner).
- **Rejected:** (b) deprecation wrappers through 1.x.
- **Exception to:** the v2.0.0 rule that public-contract breaks wait for 2.0.0 (`release_v2_0_0.md` intro); this is
  an owner exception for this API change only.
- **Revisit if:** the user base grows before v1.1.0 ships, or a downstream package depends on the old methods.

<a id="DECISION-v1.1.0-TODO-299a"></a>
### DECISION-v1.1.0-TODO-299a: One-sided p-values: offer `alternative` on every family that can support it, or only where it exists today (randomization)?

- **TODO:** [v1.1.0-TODO-299](release_v1_1_0.md): **One entry point per quantity** (`compute_pval(alternative = )`).
  Plan: `../new_feature_plans/v1_1_0/unified_procedure_api.md` §4b (its Q8).
- **Context:** as of 2026-12-04 only `compute_rand_two_sided_pval(alternative = )` (`inference_all_abstract_rand.R`
  ~L712, tail rule `rand_pval_from_tail_counts()` ~L113) and the class overrides that pass it through are one-sided
  capable; every other family is two-sided only, including Fisher (`fisher.test(alternative = "two.sided")`).
- **Options:**
  - (a) every family that can support it: those with a signed statistic and a justified one-sided reference
    distribution; refuse the rest through the registry.
  - (b) only randomization (today), refusing elsewhere until each is tested.
- **Recommendation:** none recorded (raised as an open question in the plan).
- **Raised:** 2026-12-04 by Claude, in the plan's open questions.
- **Ruling:** (a), 2026-12-04, owner: "do: offer alternative on every family that can support it". Per the plan's
  §4b: Wald (all SE types, jackknife-Wald), score, LR and gradient via signed roots, parametric bootstrap, the
  nonparametric / Bayesian / m-out-of-n bootstraps (percentile, studentized, bootstrap-t, BCa), subsampling,
  randomization, bootstrap-randomization, exact (Fisher, Binomial; Zhang per construction) and the model-free class
  tests. Refused with `one_sided_not_supported`: the Bartlett-corrected LR variants (the correction does not fix the
  signed root's one-sided error; r* is the analogue, new work) and the symmetric types (bootstrap "symmetric",
  symmetric-percentile-t).
- **Why:** "offer alternative on every family that can support it" (owner).
- **Rejected:** (b) randomization only.
- **Revisit if:** r* (modified signed root, v2.0.0-TODO-11) is implemented, which would give the likelihood family a corrected
  one-sided test; or one-sided confidence bounds are requested (not decided here).

<a id="DECISION-v1.1.0-TODO-298b"></a>
### DECISION-v1.1.0-TODO-298b: `get_summary()` beta_j rows under a coefficient-specific df (Bell-McCaffrey, Imbens-Kolesar, clusters): the treatment's df, the normal, or each coefficient's own df?

- **TODO:** [v1.1.0-TODO-298](release_v1_1_0.md): **`get_summary()`: confidence intervals, public coefficient /
  vcov accessors, and a treatment row that follows the stored switches.** Plan:
  `../new_feature_plans/v1_1_0/unified_procedure_api.md` section 7 (TODO-8).
- **Context:** under `edi_wald(se = "HC2")` the default df is the Bell-McCaffrey df of the treatment contrast
  (`hc_meat_cpp(contrast = e_treatment)`); each coefficient has its own. The engine can return the df for another
  contrast, but the cached sandwich fit keeps the treatment's only. Section 7 does not say what reference
  distribution a beta_j row uses.
- **Options:**
  - (a) The treatment row's reference distribution for every row (as built), footnoted ("the reference distribution is
    the treatment's"). Cheap, one table-wide rule; the covariate p-values / CIs are slightly off the exact BM value.
  - (b) The normal for the covariate rows under a coefficient-specific df. Anti-conservative in small samples.
  - (c) Each coefficient's own BM df: one `hc_meat_cpp()` call per coefficient (cheap), a new field on the sandwich
    fit; exact, but the treatment row and the beta_j rows then use different dfs.
- **Recommendation (agent, 2026-12-12):** (c) when the owner wants exact covariate inference (reviewers ask for
  robust covariate tables); (a) otherwise.
- **Raised:** 2026-12-12 by the agent building plan TODO-8; (a) was implemented first.
- **Ruling:** (c), 2026-12-12, owner: each coefficient's own Bell-McCaffrey (and Imbens-Kolesar) df. Implemented the
  same day: the sandwich fits carry `df_for_contrast()` (one `hc_meat_cpp()` call per coefficient, on demand), and
  `edi_summary_beta_rows()` uses it; the treatment row keeps the treatment contrast's df. Test
  `test-unified-api-summary-beta-rows-own-bell-mccaffrey-df.R`.
- **Why:** No reason recorded.
- **Rejected:** (a) the treatment's df for every row; (b) the normal for covariate rows (anti-conservative in small samples).
- **Revisit if:** none recorded.

<a id="DECISION-v1.1.0-TODO-295"></a>
### DECISION-v1.1.0-TODO-295: `InferenceAllSimpleMeanDiffPooledVar` undercoverage now documented as inherent: keep the 2 accepted rows (reworded to cite the documentation) and close the TODO?

- **TODO:** [v1.1.0-TODO-295](release_v1_1_0.md#todo-295): **`InferenceAllSimpleMeanDiffPooledVar` on counts at prob_T
  0.2: the pooled-variance Wald CI undercovers at power80.**
- **Context:** the pooled (equal-variance) SE is the class's definition. At prob_T 0.2 under power80 the small treated
  arm has the larger count variance, so the pooled SE is too small: coverage 0.925 on 5,000 confirmation replicates
  (Fixed:Bernoulli@0.2, n = 200, `~.` and `~1`, which are one cell because the class ignores covariates) against 0.95.
  Two accepted rows (`R/package_tests/calibration/calibration_study_accepted.csv`, level 0.865) cite this TODO with the
  Behrens-Fisher explanation. The TODO's Done-when asks for documentation (or an HC option) and for the rows to be
  pruned or kept citing the documentation. The rule that every accepted row cites an open TODO conflicts with closing
  a TODO whose cells stay failing by design; DECISION-v1.1.0-TODO-216 / -217 (2026-11-19) closed such TODOs as
  "inherent, documented" with their rows kept.
- **Evidence (2026-12-02, agent):** roxygen + Rd now state the direction of the error, that it persists at any n, the
  measured example, and that `InferenceAllSimpleAverageDiff` is the robust counterpart. Checked numerically: the Welch SE
  of `InferenceAllSimpleAverageDiff` equals the HC2 sandwich SE of the OLS of y on (1, w) (0.7899917 both, n = 60
  count data at prob_T 0.2), and this class's SE equals that regression's classical SE (0.5734757). So an HC option
  here (v1.1.0-TODO-294 lists the class in tier 1) only reproduces another class, and does not move the default.
- **Options:**
  - (a) Inherent, documented: keep both rows, reword their reason to cite the documentation (e.g. "v1.1.0-TODO-295
    (inherent, documented in the class roxygen 2026-12-02): pooled SE with unequal arms and arm-dependent variance"),
    and tick v1.1.0-TODO-295, as in DECISION-v1.1.0-TODO-216 / -217. The cell keeps passing the gate at 0.865.
  - (b) Keep the rows as they are and v1.1.0-TODO-295 open as their standing citation (no reword). Nothing changes,
    but an open TODO with no remaining work stays in the release file.
  - (c) Prune the rows: the cell then fails every campaign (coverage 0.925, below its gate level), which reports a
    documented property of the class as a failure.
  - (d) Change the class's default SE to the HC2 / Welch one: it would then be `InferenceAllSimpleAverageDiff` under
    another name (the class exists to offer the pooled t-test), and a default change under the release rule.
- **Recommendation (agent):** (a), matching the precedent of DECISION-v1.1.0-TODO-216 / -217.
- **Raised:** 2026-12-02, by the agent working v1.1.0-TODO-295.
- **Ruling:** (a), 2026-12-04, owner: "do (a), keeping the pooled SE. That's the name of the class! If
  someone uses it without the assumptions being met, it's rtheir fault". Inherent, documented: both accepted rows kept,
  reworded to cite the class documentation; v1.1.0-TODO-295 ticked.
- **Why:** the pooled (equal-variance) SE is what the class is; using it when its assumptions fail is the user's
  choice, and `InferenceAllSimpleAverageDiff` is the documented robust counterpart.
- **Consequence for v1.1.0-TODO-294:** `InferenceAllSimpleMeanDiffPooledVar` is an explicit exception to the tier-1
  default (HC2 + Bell–McCaffrey df) of DECISION-v1.1.0-TODO-294: its registry `se_type_default` stays `"classical"`
  (the pooled SE) with `df_type_default` `"residual"`. The HC / CR values stay available per call
  (`edi_wald(se = "HC2")`), and the docs point to `InferenceAllSimpleAverageDiff` for the Welch / Neyman SE.
- **Rejected:** (b) keep the rows unchanged with the TODO open; (c) prune the rows (the cell would fail every campaign
  for a documented property); (d) switch the default SE to HC2 / Welch (the class would become
  `InferenceAllSimpleAverageDiff` under another name).
- **Revisit if:** the class's purpose changes (e.g. it is merged with `InferenceAllSimpleAverageDiff`).

<a id="DECISION-v1.1.0-TODO-294x"></a>
### DECISION-v1.1.0-TODO-294x: `InferenceSuite` printed table: it names each row's request (`wald`, `hc1`), not the resolved `se` / `df`; keep (resolved spec in `get_results()$procedure` and each row's `result`), or add the resolved `se` / `df` to the printed table?

- **TODO:** [v1.1.0-TODO-294](release_v1_1_0.md): **HC0-HC5 sandwich standard errors for every applicable inference
  class.** Plan: `../new_feature_plans/v1_1_0/hc_sandwich_standard_errors_all_classes.md` TODO-9 ("every result prints
  its resolved `se` / `df`").
- **Context:** the print audit of plan TODO-9 (2026-12-12). `print()` of an `edi_result` and `procedure_used()` show the
  resolved spec (`edi_wald(se = "HC2", df = "bell_mccaffrey", ...)`), and `get_summary(procedure = )` shows it in its
  `procedure` column. `print.EDIInferenceSuiteResults()` (and the live `screen = TRUE` table and the HTML report, which
  share `run_all_inference_build_display_table()` and the fixed column-width caps) shows only the request name and the
  numbers; the resolved spec is in the long results' `procedure` column (`$get_results()`) and in each row's `result`
  (`print(result)` shows it, with the reference df). The suite's `se` row is always `compute_se(procedure = edi_wald())`
  (the default SE), so under a request such as `hc1 = edi_wald(se = "HC1")` the printed `se` column is the HC2 SE (OLS)
  or the classical SE (PooledVar) next to an HC1 p-value and interval (seen on the tier-1 fixture: SE 1.038 HC2 beside
  the HC1 p-value 0.570).
- **Options:**
  - (a) Keep (as built): the printed table stays a numbers table; the docs point to `$get_results()$procedure` /
    `print(row$result)` for the resolved spec.
  - (b) Add a compact `se / df` display column (e.g. `HC2 / t(30.2)`) to the shared display table: changes the printed,
    live and HTML tables and the column-width caps, and the print tests that pin them.
  - (c) Keep the table and append a key under it, one line per (class, request) with its resolved `se` / `df`, as the
    `cov_model` letter key does.
  - Independently of (a)-(c): make the `se` row of a Wald request use that request's `se` (`edi_unified_se_spec_of()` of
    its spec, as `get_summary(procedure = )` does), so the table's SE matches its p-value and interval.
- **Recommendation (agent, 2026-12-12):** (c) plus the `se`-row fix: the resolved choice is visible without widening the
  table, and the SE column agrees with the p-value / CI.
- **Raised:** 2026-12-12 by the agent auditing plan TODO-9's print requirement; nothing changed in the suite.
- **Ruling:** (c) plus the `se`-row fix, 2026-12-12, owner: "do (c) plus the SE-column fix". The `InferenceSuite`
  printed table (and the live and HTML tables sharing its display builder) keeps its columns and gets a key under
  it, one line per (class, request) with the resolved `se` / `df`, as the `cov_model` letter key does; and the `se`
  row of a Wald request uses that request's own `se` (`edi_unified_se_spec_of()` of its spec), so the SE agrees with
  the p-value and interval.
- **Why:** the owner accepted the recommendation (the resolved choice is visible without widening the table; the SE
  column matches the p-value / CI).
- **Rejected:** (a) keep the table as is; (b) a new `se / df` column.
- **Revisit if:** none recorded.

<a id="DECISION-v1.1.0-TODO-294w"></a>
### DECISION-v1.1.0-TODO-294w: The class's own Wald (`se = "class_default"`, or the jackknife SE, with `df = "class_default"`): record the reference df it used so its CI prints `reference: t(<df>)` / `normal`, or leave `df = "class_default"` as the printed resolved value?

- **TODO:** [v1.1.0-TODO-294](release_v1_1_0.md): **HC0-HC5 sandwich standard errors for every applicable inference
  class.** Plan: `../new_feature_plans/v1_1_0/hc_sandwich_standard_errors_all_classes.md` TODO-9.
- **Context:** since 2026-12-12 `format.edi_result()` appends `reference: t(<df>)` (or `normal`) to an `edi_wald()`
  result whose df is a rule, from the df the computation recorded (`attr(, "diagnostics")$df`, else the test
  statistic's df). The sandwich types and an explicit df record it, so `bell_mccaffrey`, `residual` and `clusters`
  print their number. The class's own Wald with `df = "class_default"` records no df: its p-value prints the reference
  from its test statistic (`reference: t(37)` on the OLS fixture), but its interval prints only `df = "class_default"`.
  That is the resolved value (the class's own reference), but the number is not shown. Recording it means adding
  `df_type` / `df` to the diagnostics of the class-default branch of the Wald family's dispatch
  (`unified_api_family_wald_asymp.R`) for every class; for some classes the own interval is not estimate +/- q * SE
  (the design-conservative union of the count likelihood classes, the log-scale risk ratio), so "the df" needs a
  per-class definition there.
- **Options:**
  - (a) Leave it (as built): `df = "class_default"` is printed; the number is on the p-value only.
  - (b) Record the class's reference df (`private$cached_values$df`, Inf where the class uses the normal) in the
    class-default and jackknife-Wald diagnostics, so the interval prints it too; classes whose interval has no single
    t / normal reference record nothing and print as in (a).
- **Recommendation (agent, 2026-12-12):** (b), after plan TODO-10 settles the dispatch: it completes "every result
  prints its resolved df" for the classes that keep their own SE.
- **Raised:** 2026-12-12 by the agent auditing plan TODO-9's print requirement; nothing changed in the dispatch.
- **Ruling:** (b), 2026-12-12, owner: "294w do (b)". The class's own Wald (`se = "class_default"`) and the
  jackknife Wald with `df = "class_default"` record the reference df they used (`df`, Inf for the normal) in their
  diagnostics, so their intervals print `reference: t(<df>)` / `normal` like the p-value; classes whose own interval
  has no single t / normal reference (e.g. the count-likelihood design-conservative union, the log-scale risk ratio)
  record nothing and print as before.
- **Why:** the owner accepted the recommendation (it completes "every result prints its resolved df", plan TODO-9).
- **Rejected:** (a) leave it (number on the p-value only).
- **Revisit if:** none recorded.

<a id="DECISION-v1.1.0-TODO-294v"></a>
### DECISION-v1.1.0-TODO-294v: Python parity of the robust SEs: keep `edi_wald()`'s `se` / `df` R-only (Python keeps its one HC2 kernel, documented), or bind the C++ sandwich engine (HC / CR types, Bell-McCaffrey / Imbens-Kolesar / G - 1 df) as a Python kernel?

- **TODO:** [v1.1.0-TODO-294](release_v1_1_0.md): **HC0-HC5 sandwich standard errors for every applicable inference
  class.** Plan: `../new_feature_plans/v1_1_0/hc_sandwich_standard_errors_all_classes.md` (TODO-9, "Python parity";
  also test 6, TODO-13 and TODO-27).
- **Context:** the plan asks for "Python parity for the classes exposed there" (test 6). Audit 2026-12-12: the Python
  package `edi_kernels` exposes only raw model-fitting kernels (the `_core` functions, wrapped one-to-one in
  `edi_kernels/__init__.py`). It has no inference classes, no `edi_wald()` or other procedure spec, and no `se`,
  `df` or `nuisance` argument anywhere, so no class is "exposed there" and test 6 has nothing to run on. The only
  robust-SE function is `ols_hc2_post_fit` (HC2 on unweighted OLS, coefficient / SE as `z_vals`, no df; 1 - h is
  clamped at machine epsilon, so a leverage-1 unit gets a finite variance where R's `edi_wald(se = "HC2")` gives NA).
  `gee_pairs_singletons` returns the GEE sandwich as its own `vcov`, with no type choice; the other kernels return
  model-based variances. The shared engine (`R/EDI/src/robust_sandwich_engine.{h,cpp}`,
  R's `hc_meat_cpp()`) is not in `python/cmake/edi_core_sources.cmake`; plan TODO-13 defers it "until a Python
  binding for the engine is written". The Python bindings spec
  (`../finished_features/v1_0_0/python_bindings_package_spec.md`) lists `robust_post_fit_speedups.cpp` among the files
  "permanently out of scope" (data / design utility helpers), though `ols_hc2_post_fit` was later bound from it; its
  Non-Goals bar re-deriving numerics in Python. On 2026-12-12 the `ols_hc2_post_fit` docstring (C++ binding and
  `_core.pyi`) and `python/CHANGELOG.md` were updated to place it in R's vocabulary and to say the rest is R-only.
- **Options:**
  - (a) R-only for v1.1.0 (as documented today): the `se` / `df` / `nuisance` vocabulary is an R inference-layer
    feature; Python keeps `ols_hc2_post_fit` and its docstring note; plan test 6 and TODO-9's "Python parity" close
    as not applicable. No build change. Python users who want CR types or the Bell-McCaffrey df use `statsmodels`
    or their own code.
  - (b) Bind the engine in v1.1.0 as one kernel mirroring `hc_meat_cpp()` (scores, residuals, weighted design, bread,
    `type`, cluster ids, contrast, `theta`, `df_type`, `unweighted_ols`): add `robust_sandwich_engine.cpp` to
    `edi_core_sources.cmake`, move `ols_hc2_post_fit_result` onto the engine (TODO-13's "keep the two in step"
    ends), document the HC0-HC5 / HC4m / CR0a-CR3 and df vocabulary in its docstring, and drive a Python parity test
    from R-generated fixtures (test 6). Amends the bindings spec's out-of-scope list; needs a wheel rebuild and a
    real Python version (not `.postN`).
  - (c) Defer (b) to a later release as its own plan item, with (a)'s documentation in v1.1.0.
- **Recommendation (agent, 2026-12-12):** (c): (a)'s docs now, and the engine binding as its own plan once tiers 3-4
  settle the engine's inputs, so the Python signature is bound once. (b) if Python users need cluster-robust SEs in
  v1.1.0.
- **Raised:** 2026-12-12 by the agent on plan TODO-9's Python parity item; only docs changed.
- **Ruling:** (a), 2026-12-12, owner: "do - (a) R-only for v1.1.0. The plan's Python parity test is marked not
  applicable." The `se` / `df` / `nuisance` vocabulary stays an R inference-layer feature in v1.1.0; Python keeps
  `ols_hc2_post_fit` with its 2026-12-12 docstring note; plan test 6 and TODO-9's "Python parity" are not applicable;
  no build change.
- **Why:** No reason recorded. (Context: Python exposes no inference classes, so nothing is "exposed there".)
- **Rejected:** (b) bind the engine in v1.1.0; (c) defer (b) to its own plan (the agent's and Claude's recommendation).
- **Revisit if:** the Python package gains an inference layer.

<a id="DECISION-v1.1.0-TODO-294u"></a>
### DECISION-v1.1.0-TODO-294u: `get_summary()` with no arguments prints the fitted model's own (model-based) table, while the default Wald SE is now HC2 / CR2 on tiers 1-2: keep, or make the summary's treatment row follow the default?

- **TODO:** [v1.1.0-TODO-294](release_v1_1_0.md): **HC0-HC5 sandwich standard errors for every applicable inference
  class.** Plan: `../new_feature_plans/v1_1_0/hc_sandwich_standard_errors_all_classes.md` (TODO-10).
- **Context:** since plan TODO-10 (2026-12-12) `compute_se()`, `compute_ci()` and `compute_pval()` with no procedure
  use `edi_wald()`, which on the 18 tier-1 / tier-2 classes resolves to HC2 (CR2 on cluster / KK-pair designs).
  `get_summary()` called with no arguments does not go through the verbs: it prints the fitted model's own summary
  (`summary(lm())` / `summary(glm())`, or the class's cached table), so on `InferenceContinOLS` it shows the
  classical SE while `compute_se()` returns HC2. v1.0.7-TODO-137 made "the summary's treatment SE is the SE the Wald
  CI uses" a rule for the zero-augmented and KK GLMM classes. `get_summary()` with any argument
  (`edi_unified_summary()`) already uses the verbs and so the new default. TODO-10's text does not mention the summary.
- **Options:**
  - (a) Keep (as built): the no-argument summary is the fitted model's own table; the docs say its SEs are
    model-based and that `get_summary(procedure = edi_wald())` gives the default SE. No other change.
  - (b) Replace the treatment row's SE / statistic / p-value in the no-argument summary with the default Wald values
    (HC2 / CR2), keeping the other rows model-based. Consistent with v1.0.7-TODO-137, but the printed table is then a
    mix of two variance estimates.
  - (c) Make the no-argument summary call `edi_unified_summary()` (every row from the verbs where they exist).
    Changes the printed output of every class, not only tiers 1-2.
- **Recommendation (agent, 2026-12-12):** (b) for consistency with v1.0.7-TODO-137, with a printed line naming the
  SE type of the treatment row; (a) if the owner prefers the `lm` / `glm` table untouched.
- **Raised:** 2026-12-12 by the agent implementing plan TODO-10; nothing changed in `get_summary()`.
- **Ruling:** a new option (d), 2026-12-12, owner: "I think we should go with robust for get_summary." Asked which
  form, the owner chose "All rows robust": the no-argument `get_summary()` table uses, for every coefficient row, the
  same sandwich covariance as the default Wald (`se = "auto"`: HC2 on unit designs, CR2 on cluster / KK-pair designs
  on the tier-1 / tier-2 classes, from `se_type_default` / `cr_type_default`), as Stata's table does after
  `vce(robust)`. One variance estimate per table, and a header line names the SE type and df. Classes whose default is
  still their own SE (tiers 3-4 before they ship, PooledVar) print their table as before.
- **Why:** the owner's words: "This is the default in Stata." (Claude noted that Stata's `regress` defaults to the
  classical SE and applies the robust (HC1) SE to every row only after `vce(robust)`; the stronger reason is that the
  summary should agree with EDI's own default Wald.)
- **Rejected:** (a) keep the model-based table; (b) only the treatment row robust (two variance estimates in one
  table); (c) every row from the verbs via `edi_unified_summary()` (changes every class's output).
- **Revisit if:** none recorded.

<a id="DECISION-v1.1.0-TODO-294t"></a>
### DECISION-v1.1.0-TODO-294t: `InferenceAllSimpleAverageDiff` default: HC2 + Bell-McCaffrey df (as built, the plan's tier-1 rule), or keep its own Welch interval (ruling 294's "unpooled Neyman: keep it")?

- **TODO:** [v1.1.0-TODO-294](release_v1_1_0.md): **HC0-HC5 sandwich standard errors for every applicable inference
  class.** Plan: `../new_feature_plans/v1_1_0/hc_sandwich_standard_errors_all_classes.md` (TODO-10).
- **Context:** DECISION-v1.1.0-TODO-294 says classes "with their own robust SE (... unpooled / stratified Neyman ...)
  keep it", while plan TODO-10 says "HC2 for tiers 1-2" with `InferenceAllSimpleMeanDiffPooledVar` as the one tier-1
  exception, and lists `InferenceAllSimpleAverageDiff` in tier 1. On a unit design the class's own SE is the unpooled
  (Neyman) variance, which equals HC2 exactly, so only the df differs: its own interval uses Welch's df, the ruled
  tier-1 default the Bell-McCaffrey df (a homoskedastic working model). On the tier-1 test fixture (n = 40) the 95% CI
  moves by about 0.07 at each end (p 0.588 to 0.585). On cluster and KK-pair designs the class's own SE ignores the
  clustering and the new default is CR2 + Bell-McCaffrey, which differs much more (pair fixture: SE 0.383 to 0.221;
  cluster fixture: 0.442 to 0.512).
- **Options:**
  - (a) HC2 + Bell-McCaffrey df on unit designs, CR2 + Bell-McCaffrey on cluster / pair designs (as built 2026-12-12,
    following the plan's text and the edi_wald() docs draft). Same SE as before on unit designs; one df rule for every
    tier-1 class; cluster designs get a cluster-robust SE.
  - (b) Keep the class's own Welch interval everywhere (`se_type_default` "unpooled", resolving to
    `"class_default"`): no change for this class; its unit-design df stays Welch's; on cluster designs it keeps an SE
    that ignores clustering.
  - (c) Own Welch interval on unit designs, CR2 + Bell-McCaffrey on cluster / pair designs (the registry supports this:
    `se_type_default` "unpooled", `cr_type_default` "CR2b").
- **Recommendation (agent, 2026-12-12):** (c): the ruling's "keep the Neyman SE" holds where that SE is right (units
  independent), and clustered designs get the ruled tier-4 type. (a) is what is built, pending this ruling.
- **Raised:** 2026-12-12 by the agent implementing plan TODO-10. Built as (a); switching to (b) or (c) is a one-line
  registry change in `EDI_INFERENCE_ROBUST_SE_PROPERTIES` plus its pin in
  `tests/testthat/test-robust-se-default-is-ruled-robust-type.R`.
- **Ruling:** (c), 2026-12-12, owner: "record (c) as my ruling". `InferenceAllSimpleAverageDiff` keeps its own Welch
  interval on unit designs (`se_type_default` "unpooled", resolving to `"class_default"`; the SE is the unpooled
  Neyman variance, equal to HC2) and gets CR2 (`cr_type_default` "CR2b") with the Bell-McCaffrey df on cluster and
  KK-pair designs.
- **Why:** the owner accepted Claude's recommendation: Welch is what practitioners know (R's `t.test()` default) and
  matches HC2 in the SE, so on unit designs only the df differs and by little (fixture CI ends move ~0.07); on
  cluster / pair designs the class's own SE ignores the clustering, so the robust-by-default rule (294d) needs CR2.
- **Rejected:** (a) HC2 + Bell-McCaffrey on unit designs too (one df rule for tier 1, but unfamiliar next to
  `t.test()`); (b) Welch everywhere (a clustering-blind default SE on cluster designs).
- **Revisit if:** none recorded.

<a id="DECISION-v1.1.0-TODO-294s"></a>
### DECISION-v1.1.0-TODO-294s: Log-binomial at a boundary MLE: withhold the Wald fallback for the LR interval only (as built), or for every likelihood CI (score, gradient, Bartlett)?

- **TODO:** [v1.1.0-TODO-294](release_v1_1_0.md): **HC0–HC5 sandwich SEs for every applicable class.** Plan:
  `../new_feature_plans/v1_1_0/hc_sandwich_standard_errors_all_classes.md` TODO-26.
- **Context:** [DECISION-v1.0.7-TODO-7a](COMPLETED_DECISIONS.md#DECISION-v1.0.7-TODO-7a) ruled on the LR interval.
  The new hook `edi_log_binomial_lr_ci_wald_fallback_withheld()` (`inference_ext_ci_inversion.R`
  `finalize_inverted_ci()`) fires for `lik_ratio` only, so score, gradient and Bartlett intervals on a boundary fit can
  still return the warned Wald fallback.
- **Options:** (a) as built, `lik_ratio` only; (b) every inverted likelihood CI label (one-line change in the hook).
- **Recommendation (agent, Claude agrees):** (b): the same reasoning as 7a applies to every label.
- **Raised:** 2026-12-06 by the hc_sandwich_standard_errors_all_classes.md TODO-26 implementation agent (Claude).
- **Ruling:** (b), 2026-12-11, owner: "do: DECISION-v1.1.0-TODO-294s: extend the log-binomial \"no Wald fallback at the boundary\" rule from the LR interval to the score, gradient and Bartlett intervals". The hook `edi_log_binomial_lr_ci_wald_fallback_withheld()` now fires for every inverted likelihood interval (`edi_lik_test_procedure()` labels: score, gradient, lik_ratio, both Bartlett LRs) at a boundary MLE: NA, reason `<test>_ci_inversion_failed_at_boundary_mle` under that test, warning `edi_lik_ci_wald_fallback_withheld` with `testing_type` = the test. Implemented 2026-12-11 (Claude); tests in `test-log-binomial-lr-ci-no-wald-fallback-at-boundary-mle.R`.
- **Why:** the owner accepted the recommendation (the same reasoning as DECISION-v1.0.7-TODO-7a applies to every likelihood label.)
- **Rejected:** (a) `lik_ratio` only.
- **Revisit if:** none recorded.

<a id="DECISION-v1.1.0-TODO-294r"></a>
### DECISION-v1.1.0-TODO-294r: G-computation proportion class with no φ̂ in the post-fit (an older build): skip the model-based fallback entries (as built), or use them unscaled?

- **TODO:** [v1.1.0-TODO-294](release_v1_1_0.md): **HC0–HC5 sandwich SEs for every applicable class.** Plan:
  `../new_feature_plans/v1_1_0/hc_sandwich_standard_errors_all_classes.md` TODO-26.
- **Context:** with a compiled build whose fractional G-computation post-fit lacks `sandwich_parts$dispersion`, the
  model-based entries of `variance_fallback_methods` on `InferencePropGCompMeanDiff` are skipped (as
  `edi_wald(se = "classical")` is NA there) rather than computed with the unscaled Bernoulli information.
- **Options:** (a) as built, skip; (b) fall back to the unscaled covariance with a warning.
- **Recommendation (agent):** (a): never return the SE the ruling called wrong. Only affects stale builds.
- **Raised:** 2026-12-06 by the hc_sandwich_standard_errors_all_classes.md TODO-26 implementation agent (Claude).
- **Ruling:** (a), 2026-12-11, owner: "do recommendations: … DECISION-v1.1.0-TODO-294r: … The agent recommends keeping that". On a build whose fractional G-computation post-fit lacks φ̂, the model-based fallback entries of `InferencePropGCompMeanDiff` are skipped (as built).
- **Why:** the owner accepted the recommendation (never return the SE that DECISION-v1.0.6-TODO-371 called wrong; only stale builds are affected.)
- **Rejected:** (b) unscaled covariance with a warning.
- **Revisit if:** none recorded.

<a id="DECISION-v1.1.0-TODO-294q"></a>
### DECISION-v1.1.0-TODO-294q: Identity-binomial own Wald NA at a boundary MLE: apply it to the marginal estimand too (as built)?

- **TODO:** [v1.1.0-TODO-294](release_v1_1_0.md): **HC0–HC5 sandwich SEs for every applicable class.** Plan:
  `../new_feature_plans/v1_1_0/hc_sandwich_standard_errors_all_classes.md` TODO-26.
- **Context:** [DECISION-v1.0.7-TODO-7b](COMPLETED_DECISIONS.md#DECISION-v1.0.7-TODO-7b) speaks of the adjusted Wald.
  `InferenceIncidBinomialIdentityRiskDiff`'s marginal estimand uses a delta-method SE on the same boundary
  information with an identical estimate, so the agent applied the NA there too.
- **Options:** (a) as built, NA on both estimands; (b) conditional estimand only.
- **Recommendation (agent):** (a).
- **Raised:** 2026-12-06 by the hc_sandwich_standard_errors_all_classes.md TODO-26 implementation agent (Claude).
- **Ruling:** (a), 2026-12-11, owner: "do recommendations: - DECISION-v1.1.0-TODO-294q: … The agent recommends keeping that". The identity-binomial own-Wald NA at a boundary MLE also applies to the marginal estimand (as built).
- **Why:** the owner accepted the recommendation (same boundary information and identical estimate.)
- **Rejected:** (b) conditional estimand only.
- **Revisit if:** none recorded.

<a id="DECISION-v1.1.0-TODO-294p"></a>
### DECISION-v1.1.0-TODO-294p: Unadjusted identity-binomial fit with a 0% / 100% arm: exempt from the boundary NA for the class's own Wald only (as built), for every SE type, or for none?

- **TODO:** [v1.1.0-TODO-294](release_v1_1_0.md): **HC0–HC5 sandwich SEs for every applicable class.** Plan:
  `../new_feature_plans/v1_1_0/hc_sandwich_standard_errors_all_classes.md` TODO-26.
- **Context:** 7b says "adjusted Wald" and leaves the unadjusted exact-zero / exact-one arm rule as is, so the own Wald
  skips the NA rule when the fitted design has only intercept and treatment columns (the 0%-arm case keeps its
  numbers). But [DECISION-v1.1.0-TODO-294l](COMPLETED_DECISIONS.md#DECISION-v1.1.0-TODO-294l)'s `wald_glm_parts()`
  makes every `edi_wald(se = <classical, HC, CR>)` value NA there, so on an unadjusted 0% arm `class_default` gives
  numbers and `"classical"` gives NA.
- **Options:** (a) as built (inconsistent); (b) give the 294l SE types the same unadjusted exemption; (c) drop the
  exemption (NA everywhere at a boundary, including the unadjusted 0% arm).
- **Recommendation (agent):** (b): one rule for every SE.
- **Raised:** 2026-12-06 by the hc_sandwich_standard_errors_all_classes.md TODO-26 implementation agent (Claude).
- **Ruling:** (b), 2026-12-11, owner: "DECISION-v1.1.0-TODO-294p do (b)". `InferenceIncidBinomialIdentityRiskDiff`'s
  `wald_glm_parts()` skips the 294l boundary NA on an intercept + treatment fit, the same exemption as the class's own
  Wald (DECISION-v1.0.7-TODO-7b), so `edi_wald(se = <classical, HC, CR>)` and `se = "class_default"` follow one rule.
  Implemented 2026-12-11 (Claude); test in `test-binomial-identity-own-wald-na-at-boundary-mle.R` (failed 9 before).
- **Why:** the owner accepted the recommendation (one rule for every SE type).
- **Rejected:** (a) as built (inconsistent); (c) drop the exemption everywhere.
- **Revisit if:** none recorded.

<a id="DECISION-v1.1.0-TODO-294o"></a>
### DECISION-v1.1.0-TODO-294o: Jackknife SE with an explicit df on the two risk-ratio classes: plain Wald on the ratio scale (as built), or log scale like their own jackknife-Wald?

- **TODO:** [v1.1.0-TODO-294](release_v1_1_0.md): **HC0–HC5 sandwich SEs for every applicable class.** Plan:
  `../new_feature_plans/v1_1_0/hc_sandwich_standard_errors_all_classes.md` design point 4; follows
  [DECISION-v1.1.0-TODO-294j](COMPLETED_DECISIONS.md#DECISION-v1.1.0-TODO-294j) and
  [DECISION-v1.1.0-TODO-294i](COMPLETED_DECISIONS.md#DECISION-v1.1.0-TODO-294i).
- **Context:** the 294j ruling moved `edi_wald(se = "class_default", df = <explicit>)` on
  `InferenceIncidGCompRiskRatio` and `InferenceIncidKKGCompRiskRatio` to the log scale. It covers the class's own SE
  only. With `se = edi_jackknife()` and an explicit df, these classes still give the plain Wald on the ratio scale
  around the bias-corrected jackknife centre (294i), so the interval can reach below 0, while their own default
  jackknife-Wald is built on the log scale. 294j's "Revisit if" clause names this case (another interval built on a
  transformed scale).
- **Options:**
  - (a) as built 2026-12-06: ratio-scale plain Wald (centre ± q · jackknife SE);
  - (b) log scale, matching the class's own jackknife-Wald: the explicit df changes only the quantile of that
    interval (consistent with 294i: "only the reference distribution changes").
- **Evidence:** reported by the 294j implementation agent, 2026-12-06; not measured.
- **Recommendation (Claude):** (b): it is what 294i and 294j together imply, and a ratio interval should not go
  below 0.
- **Raised:** 2026-12-06 by the DECISION-v1.1.0-TODO-294j implementation agent (Claude).
- **Ruling:** (b), 2026-12-06, owner: "Do (b) log scale". With `se = edi_jackknife()` and an explicit df,
  `InferenceIncidGCompRiskRatio` and `InferenceIncidKKGCompRiskRatio` keep their own log-scale jackknife-Wald; the
  explicit df changes only its quantile.
- **Why:** No reason recorded beyond choosing (b) (Claude's case: it is what 294i and 294j together imply, and a ratio
  interval should not go below 0).
- **Rejected:** (a) ratio-scale plain Wald around the bias-corrected centre.
- **Revisit if:** another class's own jackknife-Wald is built on a transformed scale (it should get the same treatment).


<a id="DECISION-v1.1.0-TODO-294n"></a>
### DECISION-v1.1.0-TODO-294n: `edi_wald(se = "HC1", nuisance = "estimated")` on NegBin: n / (n − k) with k counting log θ (as built), or k = the coefficients only?

- **TODO:** [v1.1.0-TODO-294](release_v1_1_0.md): **HC0–HC5 sandwich SEs for every applicable class.** Plan:
  `../new_feature_plans/v1_1_0/hc_sandwich_standard_errors_all_classes.md` TODO-4; implements
  [DECISION-v1.1.0-TODO-294f](COMPLETED_DECISIONS.md#DECISION-v1.1.0-TODO-294f).
- **Context:** the full M-estimator sandwich in (β, log θ) has k = p + 1 free parameters (p coefficients plus
  log θ). The C++ engine's HC1 factor is n / (n − k) with k = ncol(bread), so as built it counts log θ. The ruling
  did not say which k. With θ held fixed (the default) k = p, as `sandwich::vcovHC(MASS::glm.nb, type = "HC1")`.
- **Options:**
  - (a) as built 2026-12-06: k = p + 1 (every estimated parameter, the usual M-estimator degrees-of-freedom count;
    `HC1 = HC0 × n / (n − p − 1)`);
  - (b) k = p (the number of coefficients, as the θ-held-fixed HC1 and `sandwich` on `glm.nb`), so switching
    `nuisance` changes only the meat, not the small-sample factor.
- **Evidence:** `test-wald-nuisance-estimated-negbin-full-m-estimator.R` checks (a) against the numDeriv reference
  (HC1 / HC0 = sqrt(n / (n − 4)) on the n = 60, p = 3 fixture). No package reference exists for either.
- **Recommendation (agent):** (a): log θ is estimated from the same n units, and the ruling's point of `"estimated"`
  is to count its estimation.
- **Raised:** 2026-12-06 by the DECISION-v1.1.0-TODO-294f / -294k / -294l implementation agent (Claude).
- **Ruling:** (a), 2026-12-06, owner: "Can you do p if held_fixes and do p+1 if not held fixed?" HC1's k follows
  `nuisance`: with θ held fixed (the default) k = p, the coefficients only (the β-block bread `bread_beta`, matching
  `sandwich::vcovHC(MASS::glm.nb, type = "HC1")`); with `nuisance = "estimated"` k = p + 1, counting log θ. This is
  the behaviour as built (k = ncol(bread) in each mode); no code change.
- **Why:** the owner's words above: count θ in the small-sample factor exactly when its estimation is counted.
- **Rejected:** (b) k = p also under `nuisance = "estimated"`.
- **Revisit if:** another class gains a `nuisance = "estimated"` mode (apply the same rule).


<a id="DECISION-v1.1.0-TODO-294m"></a>
### DECISION-v1.1.0-TODO-294m: `edi_wald(nuisance = )` at its default: left out of the printed spec and accepted as `"held_fixed"` on every class (as built), or always shown / resolved to `"not_applicable"` where there is no nuisance parameter?

- **TODO:** [v1.1.0-TODO-294](release_v1_1_0.md): **HC0–HC5 sandwich SEs for every applicable class.** Plan:
  `../new_feature_plans/v1_1_0/hc_sandwich_standard_errors_all_classes.md` TODO-4; implements
  [DECISION-v1.1.0-TODO-294f](COMPLETED_DECISIONS.md#DECISION-v1.1.0-TODO-294f).
- **Context:** `nuisance` is a new schema argument of `edi_wald()` (values `"held_fixed"`, `"estimated"`; default
  `"held_fixed"`, not `"auto"`). Printing it on every resolved spec would change the text of every existing
  `procedure_used()` and of every refusal message that quotes a spec (some are stored in test goldens, e.g.
  `fixtures/robust_se_tier2_class_default_golden.R`). As built: the schema entry has `print_omit = "held_fixed"`, so
  `format.edi_spec()` leaves the argument out while it holds the default (the value stays in the spec, in
  `procedure_used()$args` and in the memo key); `"estimated"` is printed. `"held_fixed"` is accepted on every class,
  including those with no nuisance parameter (OLS, logistic, ...), where it is vacuous; `"estimated"` is offered only
  where the robust-SE registry sets `wald_nuisance_supported` (`InferenceCountNegBin`), read live, so the generated
  class-support table did not change.
- **Options:**
  - (a) as built 2026-12-06;
  - (b) always print `nuisance` (regenerate the stored spec texts; one more argument in every Wald `procedure_used()`);
  - (c) resolve it to `"not_applicable"` on classes without a nuisance parameter (as `information` resolves for the
    sandwich types), shown or omitted as in (a) / (b); an explicit `"held_fixed"` there would then be refused or
    rewritten.
- **Evidence:** golden-gate subset (326 Wald / asymptotic / jackknife cases on 9 classes) and the tier-1 / tier-2
  class-default goldens unchanged under (a).
- **Recommendation (agent):** (a): no spec text changes, and `"held_fixed"` describes every 1.0.x SE truthfully.
- **Raised:** 2026-12-06 by the DECISION-v1.1.0-TODO-294f / -294k / -294l implementation agent (Claude).
- **Ruling:** (a), 2026-12-06, owner: "Do (a)". `nuisance` stays out of the printed spec at its default
  `"held_fixed"` (`print_omit`), is still stored in the spec, `procedure_used()$args` and the memo key, and is accepted
  as `"held_fixed"` on every class; `"estimated"` is printed and offered only where `wald_nuisance_supported` is set.
- **Why:** No reason recorded beyond choosing (a) (Claude's case: no existing spec text or golden changes, and
  `"held_fixed"` truthfully describes every 1.0.x SE).
- **Rejected:** (b) always print `nuisance`; (c) resolve it to `"not_applicable"` on classes without a nuisance
  parameter.
- **Revisit if:** more classes gain a nuisance parameter, so that the hidden default starts to hide a real choice.


<a id="DECISION-v1.1.0-TODO-294l"></a>
### DECISION-v1.1.0-TODO-294l: Constrained-binomial MLE on the boundary: sandwich SE types NA for log-binomial and numbers for identity-binomial (as built), or one rule for both?

- **TODO:** [v1.1.0-TODO-294](release_v1_1_0.md): **HC0–HC5 sandwich SEs for every applicable class.** Plan:
  `../new_feature_plans/v1_1_0/hc_sandwich_standard_errors_all_classes.md` TODO-4 (tier 2).
- **Context:** when some fitted probability sits within 1e-6 of the bound of the parameter space, `InferenceIncidLogBinomial`
  returns NA for its own Wald CI / p-value (v1.0.5 TODO-179, `wald_mle_on_parameter_space_boundary`) but still reports
  its SE; `InferenceIncidBinomialIdentityRiskDiff` only warns (`edi_binomial_mle_boundary_warning`). At such a fit
  V(μ) = μ(1 − μ) is ~1e-8 for the boundary units, so their working weights and leverages are extreme (h_ii near 1).
  On the tier-2 pair fixture both classes are on the boundary (1 and 2 units); there the identity-binomial HC3 SE
  differs from `sandwich::vcovHC` on `glm()` by 100% (glm stops at a slightly different point), so those two cases are
  left out of the parity table.
- **Options:**
  - (a) as built 2026-12-06: follow each class's own Wald: every `edi_wald(se = <"classical", HC, CR>)` value is NA
    with reason `wald_mle_on_parameter_space_boundary` on the log-binomial class (including `"classical"`, whose SE
    the class's own `compute_se()` still reports), and the identity-binomial class returns the engine's numbers with
    the class's boundary warning;
  - (b) NA for every sandwich type on both classes at a boundary MLE;
  - (c) numbers on both (drop the log-binomial rule for the sandwich types only).
- **Recommendation (agent):** (b): the leverage-based types are meaningless at a boundary unit and HC0 relies on an
  interior maximum as much as the model SE does; (a) is the minimal change that keeps each class's own convention.
- **Raised:** 2026-12-06 by the plan TODO-4 agent (Claude).
- **Ruling:** (b), 2026-12-06, owner: "DECISION-v1.1.0-TODO-294l: NA for both". At a boundary MLE every
  `edi_wald(se = <"classical", HC, CR>)` value is NA with reason `wald_mle_on_parameter_space_boundary` on both
  `InferenceIncidLogBinomial` and `InferenceIncidBinomialIdentityRiskDiff`. The classes' own `se = "class_default"`
  behaviour is unchanged (log-binomial's own Wald NA; identity-binomial's own Wald with its warning).
- **Why:** the owner's words: "NA for both". (Agent's case: leverage-based types are meaningless at a boundary unit,
  and HC0 relies on an interior maximum as much as the model SE does.)
- **Rejected:** (a) per-class conventions (log-binomial NA, identity-binomial numbers); (c) numbers on both.
- **Revisit if:** a boundary-aware variance (e.g. constrained-MLE theory) is added for these classes.

<a id="DECISION-v1.1.0-TODO-294k"></a>
### DECISION-v1.1.0-TODO-294k: `edi_wald(se = "classical")` on the G-computation classes: dispersion-1 model covariance (as built), or the Pearson-dispersion-scaled one on the fractional-logit working fit?

- **TODO:** [v1.1.0-TODO-294](release_v1_1_0.md): **HC0–HC5 sandwich SEs for every applicable class.** Plan:
  `../new_feature_plans/v1_1_0/hc_sandwich_standard_errors_all_classes.md` TODO-4 (tier 2, delta method).
- **Context:** the class-support generator lists `"classical"` for every class with a `sandwich_fit`, so the three
  G-computation classes (`InferenceIncidGCompRiskDiff`, `InferenceIncidGCompRiskRatio`, `InferencePropGCompMeanDiff`)
  accept it. As built it is the delta method on the working fit's inverse expected information with dispersion 1
  (`summary(glm)$cov.unscaled`). For the two logistic classes that is `vcov(glm(binomial))`. For
  `InferencePropGCompMeanDiff` the working fit is a fractional logit (quasi-binomial), where the Bernoulli variance
  μ(1 − μ) overstates the variance of a fractional response, so the SE is conservative; it equals the class's own
  `"model_based"` fallback (`variance_fallback_methods`). `InferencePropFractionalLogit`'s own (classical) SE instead
  multiplies by the Pearson dispersion φ̂ (Papke & Wooldridge 1996), computed in R today.
- **Options:**
  - (a) as built: dispersion 1 on every G-computation class (consistent with the class's own model-based fallback);
  - (b) scale by φ̂ on `InferencePropGCompMeanDiff` (consistent with `InferencePropFractionalLogit` and
    `summary(glm(quasibinomial))`); φ̂ should then be computed in C++ (e.g. returned in the post-fit's
    `sandwich_parts`, a `gcomp_speedups.cpp` change and owner rebuild);
  - (c) do not offer `"classical"` on the G-computation classes (the generator rule then needs a per-class flag).
- **Recommendation (agent):** (b), done in C++ with the next `gcomp_speedups.cpp` change; until then (a).
- **Raised:** 2026-12-06 by the plan TODO-4 agent (Claude).
- **Ruling:** (b), 2026-12-06, owner: "DECISION-v1.1.0-TODO-294k: use scaling". `edi_wald(se = "classical")` on
  `InferencePropGCompMeanDiff` scales the working fractional-logit covariance by the Pearson dispersion φ̂ (as
  `InferencePropFractionalLogit` and `summary(glm(quasibinomial))` do), with φ̂ computed in C++ (returned by the
  G-computation post-fit, `gcomp_speedups.cpp`). The two logistic G-computation classes keep dispersion 1.
- **Why:** the owner's words: "use scaling". No further reason recorded.
- **Rejected:** (a) dispersion 1 on every G-computation class; (c) not offering `"classical"` there.
- **Revisit if:** none recorded.

<a id="DECISION-v1.1.0-TODO-294j"></a>
### DECISION-v1.1.0-TODO-294j: Explicit df with the class's own SE where the class's own interval is not estimate ± q · SE: accept the plain Wald (as built), or refuse?

- **TODO:** [v1.1.0-TODO-294](release_v1_1_0.md): **HC0–HC5 sandwich SEs for every applicable class.** Plan:
  `../new_feature_plans/v1_1_0/hc_sandwich_standard_errors_all_classes.md` design point 4 and TODO-2; implements
  [DECISION-v1.1.0-TODO-294g](COMPLETED_DECISIONS.md#DECISION-v1.1.0-TODO-294g), whose "Revisit if" clause refuses
  an explicit df only where the class's SE is not on the estimate's scale.
- **Context:** a 2026-12-06 survey compared, for every class, response type and estimand on the unified-API fixtures,
  the class's own Wald / jackknife-Wald interval with `compute_estimate()` and `compute_se()`. No SE was off the
  estimate's scale, so no class refuses (`EDI_UNIFIED_WALD_OWN_SE_OFF_SCALE` in `unified_api_family_wald_asymp.R` is
  empty). Some classes' own intervals are still not estimate ± q · SE, so an explicit df gives a differently shaped
  interval from theirs:
  `InferenceIncidGCompRiskRatio` and `InferenceIncidKKGCompRiskRatio` (SE is the delta-method SE of the ratio; their
  interval is built on the log scale with SE / estimate and exponentiated); `InferenceAllSimpleWilcox` (Hodges–Lehmann
  shift; its interval is centred off the estimate); `InferenceCountPoisson` (its p-value combines the model test with
  a design-based Wald test, and its interval is not centred at the estimate); `InferenceCountPoissonKKGEE` (interval
  not centred at the estimate). Classes with no finite own SE (`InferenceIncidNewcombeRiskDiff`,
  `InferenceIncidKKCondLogitIVWC`, the hurdle / zero-inflated marginal estimands) give the Wald NA with
  "standard error is unavailable".
- **Options:**
  - (a) as built 2026-12-06: accept; the explicit df gives estimate ± q · SE with the class's on-scale SE (for a
    ratio, a symmetric interval on the ratio scale, which can reach below 0);
  - (b) refuse an explicit df on these classes too, listing them in `EDI_UNIFIED_WALD_OWN_SE_OFF_SCALE` with a reason
    naming the interval's scale (log ratio, Hodges–Lehmann inversion, combined test).
- **Evidence:** survey script output (agent scratchpad, 2026-12-06): every non-jackknife row had half-width / SE equal
  to its normal or t quantile except the five classes above; every jackknife row had half-width = 1.96 · SE (the
  centre is the bias-corrected estimate, see DECISION-v1.1.0-TODO-294i), the risk-ratio classes excepted (log-scale).
  Side finding: `InferenceIncidWald`'s interval half-width is 1.919 · `compute_se()`, so its interval does not use the
  SE `compute_se()` returns (as `InferenceAllSimpleMeanDiffPooledVar` did before plan TODO-2); not changed here.
  Fixed 2026-12-06 by a follow-up agent: `compute_se()` returned the Welch SE cached by the composed
  mean-difference fit; it now returns the unpooled two-proportion SE the interval uses (the same fix also made
  `InferenceIncidCMH` / `InferenceIncidExtendedRobins` `compute_se()` independent of call order).
- **Recommendation (agent):** (a): the ruling says the class's own SE with a plain Wald reference, and every SE is on
  the estimate's scale; the user asked for that interval by naming a df.
- **Raised:** 2026-12-06 by the DECISION-v1.1.0-TODO-294g implementation agent (Claude).
- **Ruling:** (c), 2026-12-06, owner: "do - (c) My recommendation: a mix." (an option proposed by Claude in the
  session, not in the list above). On `InferenceIncidGCompRiskRatio` and `InferenceIncidKKGCompRiskRatio` an
  explicit df builds the interval on the log scale: log RR ± q · SE / RR, exponentiated (the delta-method SE of
  log RR is SE / RR), as the robust HC types already do on these classes; the interval stays above 0. On
  `InferenceAllSimpleWilcox`, `InferenceCountPoisson` and `InferenceCountPoissonKKGEE` the plain Wald estimate ±
  q · SE is accepted as built. Nothing is refused (`EDI_UNIFIED_WALD_OWN_SE_OFF_SCALE` stays empty).
- **Why:** Claude's case, accepted by the owner: a ratio interval should not reach below 0, and the log scale
  matches the tier-2 HC types on the same classes; for the other three the SE is a valid SE of the estimate, and a
  user who names a df asked for a Wald interval.
- **Rejected:** (a) as built for the risk-ratio classes (symmetric ratio-scale interval that can go below 0); (b)
  refuse an explicit df on all five.
- **Revisit if:** another class's own interval turns out to be built on a transformed scale (it should get the same
  treatment), or users want the Hodges–Lehmann or combined-test shape with a named df.


<a id="DECISION-v1.1.0-TODO-294i"></a>
### DECISION-v1.1.0-TODO-294i: Jackknife SE with an explicit df: centre at the jackknife-Wald's bias-corrected estimate (as built), or at `compute_estimate()`?

- **TODO:** [v1.1.0-TODO-294](release_v1_1_0.md): **HC0–HC5 sandwich SEs for every applicable class.** Plan:
  `../new_feature_plans/v1_1_0/hc_sandwich_standard_errors_all_classes.md` design point 4; implements
  [DECISION-v1.1.0-TODO-294g](COMPLETED_DECISIONS.md#DECISION-v1.1.0-TODO-294g).
- **Context:** the jackknife-Wald (`edi_wald(se = edi_jackknife())`) centres its interval and statistic at the
  bias-corrected jackknife estimate, not at `compute_estimate()`. The ruling says an explicit df replaces only the
  reference distribution. Also built the same way: an explicit df with `se = "class_default"` is refused under a
  non-raw `estimate_type` (the plain Wald is built from the raw estimate and its SE), and `df = "normal"` is offered
  with every `se` through the Wald family's `supported_values` hook rather than added to each class's
  `wald_df_types` (the class-support table is unchanged).
- **Options:**
  - (a) as built 2026-12-06: keep the jackknife-Wald's own centre; `edi_wald(se = "jackknife", df = "normal")` equals
    the default jackknife-Wald on the observation unit, and a numeric df only widens or narrows it;
  - (b) centre at `compute_estimate()` with the jackknife SE (the estimate the other SEs use).
- **Recommendation (agent):** (a): only the reference distribution changes, as the ruling says.
- **Raised:** 2026-12-06 by the DECISION-v1.1.0-TODO-294g implementation agent (Claude).
- **Ruling:** (a), 2026-12-06, owner: "DECISION-v1.1.0-TODO-294i: (a)". The jackknife-Wald keeps its bias-corrected
  centre with an explicit df (only the reference distribution changes); the two built-in choices recorded above stand
  (explicit df with the class's own SE refused under a non-raw `estimate_type`; `df = "normal"` offered with every
  `se` through the Wald family's `supported_values` hook).
- **Why:** No reason recorded beyond choosing (a) (the agent's case: only the quantile changes, as DECISION-v1.1.0-TODO-294g says).
- **Rejected:** (b) centre at `compute_estimate()` with the jackknife SE.
- **Revisit if:** users expect the jackknife SE to pair with the uncorrected estimate in `get_summary()` tables.

<a id="DECISION-v1.1.0-TODO-294h"></a>
### DECISION-v1.1.0-TODO-294h: Classes whose hard-wired SE is an HC type: accept `edi_wald(se = "HC0")` as a name for their own SE now, or only when their tier ships?

- **TODO:** [v1.1.0-TODO-294](release_v1_1_0.md): **HC0–HC5 sandwich SEs for every applicable class.** Plan:
  `../new_feature_plans/v1_1_0/hc_sandwich_standard_errors_all_classes.md` design point 1 (class support from the
  registry) and TODO-2.
- **Context:** design point 1 says the class-support generator fills `wald_se_types` from `hc_types_supported` /
  `cr_types_supported`. Seven classes outside tier 1 already record one hard-wired HC type there
  (`InferenceIncidModifiedPoisson`, `InferenceCountRobustPoisson`, `InferenceIncidGCompRiskDiff`,
  `InferenceIncidGCompRiskRatio`, `InferencePropGCompMeanDiff`: HC0 / delta HC0; `InferenceCountHurdlePoisson`,
  `InferenceCountZeroInflatedPoisson`: HC0). Their Wald paths do not read the resolved `se` yet (tiers 2–3,
  TODO-4 / TODO-5), so listing "HC0" would need `se = "HC0"` routed to the class's own SE, with its own df
  (`"class_default"`), until the tier ships.
- **Options:**
  - (a) as built 2026-12-06: the generator lists the HC / CR values (and `"classical"`) only for classes with a
    registry `sandwich_fit` (tier 1 today); the seven keep `wald_se_types = "class_default"` (+ jackknife) until their
    tier TODO wires `se` / `df`, so `se = "HC0"` there is refused with the "tier has not shipped it yet" reason;
  - (b) list the hard-wired type now and route it to the class's own SE, with `df = "auto"` resolving to
    `"class_default"` for that type only (a temporary alias rule in the Wald family, removed per tier).
- **Recommendation (agent):** (a): no temporary alias rule, and no value whose df rules differ from the same value on
  another class; `edi_wald(se = "class_default")` already gives those SEs.
- **Raised:** 2026-12-06 by the plan TODO-2 / TODO-3 agent (Claude).
- **Ruling:** (a), 2026-12-06, owner: "DECISION-v1.1.0-TODO-294h: okay" (accepting the agent's recommendation). The
  seven classes keep `wald_se_types = "class_default"` (+ jackknife) until their tier TODO (plan TODO-4 / TODO-5)
  wires `se` / `df`; `se = "HC0"` there is refused with the "tier has not shipped it yet" reason meanwhile.
- **Why:** No reason recorded beyond accepting the recommendation (no temporary alias rule; no value whose df rules
  differ by class; `edi_wald(se = "class_default")` already gives those SEs).
- **Rejected:** (b) list the hard-wired type now, routed to the class's own SE with a temporary alias rule.
- **Revisit if:** a tier's wiring slips past v1.1.0 while users need the HC0 name on those classes.

<a id="DECISION-v1.1.0-TODO-294g"></a>
### DECISION-v1.1.0-TODO-294g: `edi_wald(se = "class_default")` with an explicit `df`: refuse (as built), or apply the df to the class's own SE?

- **TODO:** [v1.1.0-TODO-294](release_v1_1_0.md): **HC0–HC5 sandwich SEs for every applicable class.** Plan:
  `../new_feature_plans/v1_1_0/hc_sandwich_standard_errors_all_classes.md` design point 4 (pair rule) and TODO-2.
- **Context:** design point 4 says "a numeric df is accepted with any `se`". The class's own SE
  (`se = "class_default"`, and the jackknife-Wald) is computed by the class's 1.0.x Wald method, which also picks its
  reference distribution (t(n − p), Welch, Bell–McCaffrey after CR2 on cluster designs, the normal, or a combined
  test such as Poisson's design-conservative p-value). A different df would need every class's estimate and SE pulled
  apart from its own p-value / CI code, which some classes do not expose (combined tests, own-scale CIs).
- **Options:**
  - (a) as built 2026-12-06: the pair rule refuses any `df` other than `"class_default"` (a rule or a number) with
    `se = "class_default"` or the jackknife, and refuses `df = "class_default"` with a sandwich `se`; a numeric df is
    accepted with every sandwich `se` (`"classical"`, HC, CR). On tier 1 the same numbers are reachable by naming the
    type (`edi_wald(se = "classical", df = 30)` on OLS);
  - (b) accept a numeric (and `"normal"`) df with `se = "class_default"` on classes whose Wald path is
    estimate ± q · SE, refusing it on the rest (needs a per-class registry flag).
- **Recommendation (agent):** (a); after v1.1.0-TODO-294 TODO-10 every class's default `se` names a concrete type, so
  `"class_default"` becomes the 1.0.x-reproduction switch only.
- **Raised:** 2026-12-06 by the plan TODO-2 / TODO-3 agent (Claude).
- **Ruling:** follow the plan, 2026-12-06, owner: "DECISION-v1.1.0-TODO-294g: follow plan". Design point 4 stands:
  a numeric df (including `Inf`, and so `df = "normal"`) is accepted with **any** `se`, including `"class_default"`
  and the jackknife. With an explicit numeric / normal df the class's own SE is used with a plain Wald reference
  distribution (estimate ± q_df · SE on the estimate scale, p from t_df or the normal), replacing the class's own
  reference distribution for that call. `df = "class_default"` stays the class's own reference distribution; the named
  rules (`"bell_mccaffrey"`, `"imbens_kolesar"`, `"clusters"`, `"residual"`) keep their pairings (design point 4).
  Neither listed option exactly: (a) refused this, and (b) would have refused it on classes whose Wald path is not
  estimate ± q · SE.
- **Why:** the owner's words: "follow plan". No further reason recorded.
- **Rejected:** (a) refuse any explicit df with the class's own SE (as built 2026-12-06); (b) accept only on classes
  whose own Wald path is estimate ± q · SE.
- **Revisit if:** a class's own SE is not on the estimate scale (so estimate ± q · SE is meaningless for it); such a
  class then refuses with a reason naming the scale.

<a id="DECISION-v1.1.0-TODO-294f"></a>
### DECISION-v1.1.0-TODO-294f: NegBin robust SE: full M-estimator sandwich in (beta, log theta), or `sandwich`'s theta-held-fixed convention, as the HC default?

- **TODO:** [v1.1.0-TODO-294](release_v1_1_0.md): **HC0–HC5 sandwich SEs for every applicable class.** Plan:
  `../new_feature_plans/v1_1_0/hc_sandwich_standard_errors_all_classes.md` TODO-15 (built 2026-12-06) and TODO-4 (uses it).
- **Context:** the plan contradicts itself. "The estimators → GLMs" says that for NB "θ is held at its estimate (the
  `sandwich` convention)"; TODO-15 says the sandwich is "the full M-estimator one (θ not held fixed)". TODO-15 built
  both: `fast_neg_bin_with_var_cpp()$sandwich_parts` has `scores` / `bread` in (β, log θ) (bread = the inverse
  observed information = `vcov`), and the θ-fixed β-block pieces `Xw`, `resid_whitened`, `bread_beta` (W = μ/(1 + μ/θ)).
  The engine's HC0 on the first equals a numDeriv-derived full M-estimator sandwich; on the second it equals
  `sandwich::sandwich(MASS::glm.nb)` (test-glm-fitters-sandwich-parts.R). On the test's overdispersed data (n = 80) the
  two β blocks differ. HC2–HC5 need leverages, which exist only for the β block, so the full form would apply the
  β-block ω_i to the full score rows (no published reference for that combination).
- **Options:**
  - (a) full M-estimator for HC0 / HC1 (accounts for estimating θ; the right asymptotics); θ-fixed for HC2–HC5;
  - (b) θ-fixed for every type (matches `sandwich::vcovHC(glm.nb)` exactly, so every type has a parity reference;
    ignores θ's estimation, usually a small effect since β and log θ are asymptotically orthogonal under a correct
    mean model);
  - (c) full M-estimator for every type, with β-block ω_i on full score rows (no reference implementation).
- **Recommendation (agent):** (b) for the parity table (test 8) and the default, with (a)'s HC0 offered later if
  calibration shows a gain; both pieces are already returned, so either is a TODO-4 wiring choice only.
- **Raised:** 2026-12-06 by the plan TODO-14/15/16 agent (Claude).
- **Ruling:** both forms, 2026-12-06, owner ("why can't we have option for both and the default will be (b) to match
  sandwich::vcovHC?", then "do 2. A separate spec argument"). Default (b): θ held at its estimate for every HC / CR
  type, matching `sandwich::vcovHC(MASS::glm.nb)`. The full M-estimator in (β, log θ) is offered through a new
  `edi_wald()` spec argument, `nuisance = "held_fixed"` (default) | `"estimated"`, accepted with HC0 / HC1 only and
  refused with HC2–HC5 (and CR types until their leverage question is settled) with a reason naming the missing
  leverages. A class offers `nuisance` only when its registry says so (NegBin first; other classes with a separately
  estimated nuisance parameter can join later). Not a new `se` value: every `se` name keeps one meaning across classes.
- **Why:** the owner's words above: keep `sandwich` parity as the default and the full form as an option.
- **Rejected:** (a) mixed full / θ-fixed by HC type as the default; (c) full form for every type (no reference for
  HC2–HC5); a separate `se` value such as `"HC0_full"`.
- **Revisit if:** a reference for leverage-adjusted full-M-estimator sandwiches appears, or calibration shows the
  θ-fixed default undercovers on overdispersed small-n cells.

<a id="DECISION-v1.1.0-TODO-294e"></a>
### DECISION-v1.1.0-TODO-294e: GLM / NegBin `sandwich_parts`: always returned (as built), or opt-in through a new export argument?

- **TODO:** [v1.1.0-TODO-294](release_v1_1_0.md): **HC0–HC5 sandwich SEs for every applicable class.** Plan:
  `../new_feature_plans/v1_1_0/hc_sandwich_standard_errors_all_classes.md` TODO-14 to TODO-16 (built 2026-12-06).
- **Context:** the plan's "Common C++ contract" says a fit computes `sandwich_parts` only when a robust `se` is in
  force. Doing that needs a new argument on each exported `_with_var` fitter, which changes its Rcpp signature: until
  `Rcpp::compileAttributes()` is rerun, `RcppExports.cpp` declares the old signature and the build fails to link.
  Agents may not run `compileAttributes`, so TODO-14 to TODO-16 append `sandwich_parts` to every successful
  `_with_var` result (and `X_fit` to `fast_ols_with_var_cpp()`) with no signature change. Cost per fit: X, W^½X and
  the n × k score matrix (three n × p copies) plus O(n p²) for X′WX; the fits themselves cost O(n p²) per iteration.
  Existing elements are unchanged (bit-identical, golden test).
- **Options:**
  - (a) keep it always on (simplest; one extra O(n p) allocation set per fit, also inside studentized resampling
    loops that call the `_with_var` fitters);
  - (b) add a trailing `return_sandwich_parts = FALSE` to each export in TODO-4, with a `compileAttributes()` run by
    the owner, and pass it only when a robust `se` is requested.
- **Recommendation (agent):** (a) unless profiling of a resampling loop shows the copies matter; (b) is a mechanical
  follow-up if it does.
- **Raised:** 2026-12-06 by the plan TODO-14/15/16 agent (Claude).
- **Ruling:** always return `sandwich_parts` (the agent's recommendation), 2026-12-06, owner: "DECISION-v1.1.0-TODO-294e: always".
  No opt-in argument; the plan's opt-in wording is superseded.
- **Why:** the owner's words: "always". No further reason recorded (agent's case: no signature change, so no
  RcppExports churn; cost three n × p copies per fit).
- **Rejected:** an opt-in export argument.
- **Revisit if:** profiling shows the copies matter in resampling loops (bootstrap / randomization draws).

<a id="DECISION-v1.1.0-TODO-294d"></a>
### DECISION-v1.1.0-TODO-294d: Robust variance by default everywhere a class can compute it, including the likelihood tests?

- **TODO:** [v1.1.0-TODO-294](release_v1_1_0.md) (HC / CR sandwich SEs; plan `../new_feature_plans/v1_1_0/hc_sandwich_standard_errors_all_classes.md`).
- **Raised and ruled:** 2026-12-04. Raised by the owner while reviewing DECISION-v1.0.7-TODO-159 ("there's always
  covariates (observed or unobserved) for ~1 in general across all inference classes in the package, shouldn't the
  default then be robust se?"); the rule below was Claude's recommendation in reply.
- **Context:** every fitted model omits something, so the model-based variance is almost never exactly right; a
  sandwich variance stays valid for the coefficient's limit whether or not the model is right (Huber–White;
  Freedman 2006). DECISION-v1.1.0-TODO-294 already made a robust SE the default Wald SE wherever a class has a
  sandwich, and DECISION-v1.1.0-TODO-299f made that Wald the default procedure of likelihood classes. The likelihood
  tests (LR / score / gradient) stayed model-based by default, with robust variants decided class by class:
  HurdlePoisson robust by default (DECISION-v1.1.0-TODO-174), ZIP pending (DECISION-v1.1.0-TODO-174b), Weibull
  pending (DECISION-v1.0.7-TODO-159), ZIP `~1` ruled inherent (DECISION-v1.1.0-TODO-216).
- **Ruling:** 2026-12-04, owner: "do the recommendation": one package-wide rule, robust by default wherever the class
  can compute it:
  - `edi_wald(se = "auto")` resolves to the robust tier default (already DECISION-v1.1.0-TODO-294; exception
    `InferenceAllSimpleMeanDiffPooledVar`, DECISION-v1.1.0-TODO-295);
  - `edi_asymp(variance = "auto")` resolves to `"robust"` on every class that supports robust likelihood tests and
    passes a small-n calibration check, else `"model"`;
  - every result records which variance it used (`procedure_used()`);
  - opting out stays possible per call: `edi_wald(se = "classical")`, `edi_asymp(variance = "model")`.
- **Why:** omitted covariates, observed or not, are the normal case, so model-based variance should be a deliberate
  choice, not the default.
- **How it is applied:** per class, as robust likelihood tests become available (they need per-unit scores: today
  HurdlePoisson and ZIP; the HC plan's tier-3 C++ score TODOs supply most others) and pass the calibration check at
  n = 50 (size of the robust score / LR / gradient, each statistic separately; one that fails stays `"model"` for that
  class, recorded in the registry). Plan TODO-25 of the HC plan carries the rollout.
- **Settles:** DECISION-v1.1.0-TODO-174b (ZIP: robust default, after its n = 50 check) and the default question of
  DECISION-v1.0.7-TODO-159 (Weibull family: robust default once its scores exist). Revisits
  DECISION-v1.1.0-TODO-216 (ZIP `~1` inherent): its accepted rows are pruned once ZIP's robust default passes.
- **Rejected:** keeping model-based likelihood tests as the default and deciding robust variants class by class.
- **Revisit if:** the small-n calibration shows robust likelihood tests oversized in a family; that family stays on
  `"model"` with a documented reason.


<a id="DECISION-v1.1.0-TODO-294c"></a>
### DECISION-v1.1.0-TODO-294c: CR2 / CR3 when a cluster's whole I − H_gg block is zero: NA for the whole SE, or a zero contribution from that cluster?

- **TODO:** [v1.1.0-TODO-294](release_v1_1_0.md): **HC0-HC5 sandwich standard errors for every applicable inference
  class.** Plan: `../new_feature_plans/v1_1_0/hc_sandwich_standard_errors_all_classes.md` ("Cluster designs", TODO-13).
- **Context:** a cluster whose I − H_gg is entirely zero (e.g. a singleton with its own dummy) carries no residual
  information. The plan says return NA (`"leverage_one"`). The TODO-13 engine (`R/EDI/src/robust_sandwich_engine.cpp`,
  2026-12-03) implements the plan's rule in `hc_meat_cpp`, but `clubSandwich` and today's
  `cluster_robust_cr2_variance()` give that cluster a zero contribution, and the C++ port of the latter keeps that.
- **Options:**
  - (a) zero contribution (clubSandwich and current EDI): CR2 / CR3 stay defined; a KK reservoir singleton with a
    unit-level dummy can't turn the whole SE into NA. No current number changes.
  - (b) NA for the whole SE (the plan's text): flags a design where some cluster is uninformative, but makes CR2 NA
    in cases where today's code and clubSandwich return a value.
- **Recommendation (agent):** (a): parity with clubSandwich and no behaviour change; report the count in
  `zero_block_clusters` (already returned) and print it in `summary()`.
- **Raised:** 2026-12-03 by Claude, from the TODO-13 engine agent's report.
- **Ruling:** (a) zero contribution, 2026-12-03, owner: "do recommendation". `hc_meat_cpp` gives an all-zero
  block's cluster a zero meat contribution (CR2a, CR2b, CR3), returns their number in `zero_block_clusters`, and
  `summary()` prints it.
- **Why:** the agent's recommendation, accepted: parity with clubSandwich and no change to current numbers.
- **Rejected:** (b) NA for the whole SE.
- **Revisit if:** a design turns up where silently dropping a cluster hides a real problem; then add a warning.

<a id="DECISION-v1.1.0-TODO-294b"></a>
### DECISION-v1.1.0-TODO-294b: Bell–McCaffrey df for CR2: working-independence (BM / clubSandwich Satterthwaite) or Imbens–Kolesár's equicorrelated-model df (`dfadjust`'s default)?

- **TODO:** [v1.1.0-TODO-294](release_v1_1_0.md): **HC0-HC5 sandwich standard errors for every applicable inference
  class.** Plan: `../new_feature_plans/v1_1_0/hc_sandwich_standard_errors_all_classes.md` (design point 4, TODO-8, test 8).
- **Context:** the ruled default (DECISION-v1.1.0-TODO-294) pairs CR2 with "Bell–McCaffrey df". There are two
  versions. Working independence (Bell & McCaffrey 2002; `clubSandwich::coef_test(test = "Satterthwaite")`;
  `dfadjust::dfadjustSE(IK = FALSE)`) is what the plan and the TODO-13 engine compute. Imbens & Kolesár (2016)
  recommend the df under an estimated equicorrelated working model (`dfadjust::dfadjustSE`'s default `IK = TRUE`).
  On the TODO-13 test data with G = 8: 2.390 (independence) vs 2.384 (IK). For HC2 (every unit its own cluster)
  they coincide.
- **Options:**
  - (a) working independence (as implemented): matches clubSandwich and `estimatr`, closed form, no extra
    estimation.
  - (b) IK equicorrelated df as the CR2 default: Imbens–Kolesár's recommendation; needs an estimate of the
    within-cluster correlation; matches `dfadjust`'s default.
  - (c) (a) as default, (b) offered as `df_type = "imbens_kolesar"`.
- **Recommendation (agent):** (c). KK pairs give 2 × 2 blocks where the two differ little; (a) keeps parity with
  clubSandwich / estimatr, and (b) costs one more `df_type` value tested against `dfadjust`.
- **Raised:** 2026-12-03 by Claude, from the TODO-13 engine agent's report.
- **Ruling:** both, 2026-12-03, owner: "can we do both versions of CR2 df call it df_a,b", then the same day "name df_a = df_bell_mccaffrey / df_b = db_imbens_kolesar instead" (read as `df_imbens_kolesar`), then "change keys to df_bell_mccaffrey = bell_mccaffrey / df_imbens_kolesar = imbens_kolesar as we already have df_type = ... so it's already unambigious". `df_type = "bell_mccaffrey"` is the
  working-independence Bell–McCaffrey / Satterthwaite df (clubSandwich `coef_test(test = "Satterthwaite")`,
  `dfadjust::dfadjustSE(IK = FALSE)`) and stays the default for HC2 / CR2 (the agent's recommendation, which the
  owner's message quoted); `df_type = "imbens_kolesar"` is the Imbens–Kolesár equicorrelated-model df (`dfadjustSE`'s default
  `IK = TRUE`), offered as a choice. Both are computed in the C++ engine for CR2a, CR2b and HC2.
- **Why:** the owner wants both available; the default keeps clubSandwich / estimatr parity.
- **Rejected:** (b) IK as the default; the name `"imbens_kolesar"` (the owner chose `bell_mccaffrey` / `imbens_kolesar`).
- **Revisit if:** test 5's small-G runs show `bell_mccaffrey` over-rejecting where `imbens_kolesar` does not.

<a id="DECISION-v1.1.0-TODO-294a"></a>
### DECISION-v1.1.0-TODO-294a: GLM CR2 adjustment: whitened (I − H_gg)^(−½) on W^½-weighted rows, or clubSandwich's variance-weighted form?

- **TODO:** [v1.1.0-TODO-294](release_v1_1_0.md): **HC0-HC5 sandwich standard errors for every applicable inference
  class.** Plan: `../new_feature_plans/v1_1_0/hc_sandwich_standard_errors_all_classes.md` ("Cluster designs", TODO-4, test 8).
- **Context:** for a GLM the plan specifies CR2 as (I − H_gg)^(−½) applied to the W^½-weighted working residuals,
  "matching clubSandwich". The TODO-13 agent found clubSandwich actually uses
  A_g = Θ_g^½ [Θ_g (I − H_gg) Θ_g]^(−½) Θ_g^½ with Θ = V(μ), on raw residuals (confirmed to 3e-13). The two differ
  by 1.6e-3 relative on a logit test set. Both are valid CR2 forms (identical for OLS); GLM CR0 / CR1 / CR3 match
  clubSandwich either way.
- **Options:**
  - (a) clubSandwich's form: test 8's GLM CR2 row has a live reference; the plan's text is corrected.
  - (b) the whitened form: symmetric with the HC2 GLM definition (`sandwich::vcovHC.glm`'s weighted hat), but no
    package reference for test 8's GLM CR2 row (hand-coded golden only).
- **Recommendation (agent):** (a), for an external reference; document that GLM CR2 follows clubSandwich.
- **Raised:** 2026-12-03 by Claude, from the TODO-13 engine agent's report. Needed before plan TODO-4.
- **Ruling:** both, 2026-12-03, owner: "can we do implement both versions of CR2? call it CR2a,b". `"CR2a"` is the
  whitened form ((I − H_gg)^(−½) on W^½-weighted rows and working residuals); `"CR2b"` is clubSandwich's
  variance-weighted form (Θ_g^½[Θ_g(I − H_gg)Θ_g]^(−½)Θ_g^½, Θ = V(μ), raw residuals). `"CR2"` is an alias of
  `"CR2b"`, the default GLM convention (the agent's recommendation, which the owner's message quoted), so test 8's GLM
  CR2 row has an outside reference. For OLS / unit weights all three coincide. CR2a is tested against a hand-coded
  golden.
- **Why:** the owner wants both available.
- **Rejected:** offering only one form.
- **Revisit if:** test 5 shows one variant clearly better sized on GLM cluster designs; then make it the default.

<a id="DECISION-v1.1.0-TODO-294"></a>
### DECISION-v1.1.0-TODO-294: Default `se_type` once HC0-HC5 exist: keep each class's current SE, or switch the Wald SE to HC2 (HC1 where there is no hat matrix)?

- **TODO:** [v1.1.0-TODO-294](release_v1_1_0.md): **HC0-HC5 sandwich standard errors for every applicable inference
  class.** Plan: `../new_feature_plans/v1_1_0/hc_sandwich_standard_errors_all_classes.md`.
- **Context:** most classes report a model-based SE (OLS homoskedastic; GLMs, beta, ordinal by inverse information).
  The plan adds `se_type` with `NULL` = current behaviour. Under DECISION-v1.1.0-TODO-289 / -289b the studentized
  randomization statistic becomes the default only for classes with a robust SE, and the 2026-12-01 simulation
  (studentized plan §2c) showed that a model-based SE does not restore weak-null size (0.11-0.37 at alpha 0.05),
  while HC0 runs slightly over at n_T = 24 (0.09-0.105). The 1.x rule says defaults reproduce the prior release;
  289 already made one exception.
- **Options:**
  - (a) Wald SE default unchanged (`se_type = NULL`); the studentized randomization statistic uses HC2 internally
    (HC1 for tier 3, CR2 / CR1 on clusters) regardless of the Wald `se_type`. Only randomization p-values / CIs change,
    which 289 already ruled.
  - (b) switch the Wald default too, to HC2 (tier 1-2), HC1 (tier 3), CR2 / CR1 (clusters), for every applicable class:
    Wald SEs, CIs and p-values change for most classes in v1.1.0 (a second exception to the 1.x rule). Matches
    `estimatr`'s HC2 default; one SE per class everywhere.
  - (c) as (a) in v1.1.0, then (b) in v2.0.0 (the release for deferred breaking changes).
- **Evidence:** the §2c simulation (above); HC2 equals the Neyman variance for the difference in means and is
  unbiased under homoskedasticity; `InferenceContinLin` already defaults to HC2.
- **Recommendation (agent):** (c). The randomization side gets the robust SE at once (as 289 requires); the much wider
  change to Wald outputs waits for the breaking-change release, with a NEWS deprecation note in v1.1.0.
- **Raised:** 2026-12-01 by Claude while writing the plan.
- **Ruling:** (b), amended to follow the literature in full, 2026-12-02, owner: "implement all recommendations. The
  user will have to read the docs to understand what they're getting." The Wald default changes in v1.1.0 (a second
  exception to the 1.x reproduce-the-prior-release rule, after DECISION-v1.1.0-TODO-289):
  - **Tier 1 (linear, exact hat matrix):** HC2 with the Bell–McCaffrey df (Imbens & Kolesár 2016) as the t
    reference. HC2 equals the Neyman variance in an experiment (Samii & Aronow 2012); `estimatr`'s default.
  - **Tier 2 (GLMs, weighted hat matrix):** HC2 on the weighted hat matrix, normal reference.
  - **Tier 3 (likelihood, no hat matrix):** HC1 (the robust sandwich the FDA 2023 covariate-adjustment guidance asks
    for, with the n/(n − p) small-sample factor), normal reference.
  - **Tier 4 (clusters, KK pairs):** CR2 with Bell–McCaffrey / Satterthwaite df where the class can form the H_gg
    blocks (Bell & McCaffrey 2002; Pustejovsky & Tipton 2018; `estimatr`'s default); otherwise CR1 with a t(G − 1)
    reference, G = number of clusters (Cameron & Miller 2015).
  - **Classes with their own robust SE** (`nid`, unpooled / stratified Neyman, DeLong / Brunner–Munzel, the pair
    jackknife, per-arm KM): keep it.
  - **Not defaults, documented as choices:** HC3 for small-n general regression (MacKinnon & White 1985; Long & Ervin
    2000), HC4 / HC4m / HC5 for high-leverage designs (Cribari-Neto 2004 and later), CR3, and `"classical"` for
    `lm` / `glm` parity.
  - The studentized randomization statistic (v1.1.0-TODO-289) uses the same default.
  - Robust LR / score / gradient tests (Kent 1982; Boos 1992) are not coupled to `se_type` (plan design point 5).
- **Why:** the owner's words above: follow the literature's recommendation and document it so users know what they
  get. The vignette's "Which robust SE?" section carries the recommendation table, and every class's help page states
  its default `se_type` and reference distribution.
- **Rejected:** (a) keep the Wald default and use the robust SE only inside the randomization statistic (two SEs
  per class); (c) defer the Wald switch to v2.0.0 (the agent's recommendation).
- **Consequence:** Wald SEs, CIs and p-values change for most classes in v1.1.0. The golden, Python-parity,
  comprehensive-suite and calibration fixtures that pin defaults are regenerated once (plan TODO-10); fixtures that
  pin `lm` / `glm` parity pass `se_type = "classical"` and stay. NEWS states the change and how to get the old numbers.
- **Revisit if:** the plan's size runs (test 5, studentized plan TODO-7d) show the chosen default oversized in a
  family; then that family's default changes (e.g. HC3), recorded here as an amendment.

<a id="DECISION-v1.1.0-TODO-292"></a>
### DECISION-v1.1.0-TODO-292: Confidence-interval names: keep the alpha-based percent names (`"2.5%"`/`"97.5%"`) everywhere, or switch to `lower`/`upper`?

- **TODO:** [v1.1.0-TODO-292](release_v1_1_0.md): one naming standard for every confidence interval EDI returns, on success and on failure.
- **Raised:** 2026-12-02, agent, after the owner asked to make CI naming standard across the package and whether to use `"2.5%"`/`"97.5%"`.
- **Context:** the CIs are length-2 numeric vectors. The de facto standard is `paste0(c(alpha / 2, 1 - alpha / 2) * 100, "%")`: 92 of 94 surveyed asymptotic CIs and every sampled bootstrap, Bayesian-bootstrap and randomization CI use it, and it is hand-written in 56 places. The exceptions are one unnamed success path (`InferenceAllSimpleWilcox`), one `lower`/`upper` failure path (KM-diff) and 25 unnamed `c(NA, NA)` failure returns.
- **Options:**
  - **(a) Percent names from `alpha` everywhere** (`"2.5%"`, `"97.5%"` at 0.05), through one helper.
    - Fixes only the exceptions, so no current named result changes. It matches `quantile()` and how most of EDI already reads.
    - The names change with `alpha`: `ci["2.5%"]` works only at `alpha = 0.05`, and CIs at different `alpha` don't `rbind` by name.
    - Base `confint()` writes `"2.5 %"` (with a space), so code ported from `confint()` output still needs `ci[1]`/`ci[2]`.
  - **(b) `lower` / `upper` everywhere.**
    - Names don't depend on `alpha`, and work the same for every level and method.
    - Renames the result of about 90 classes. Any user code that indexes by `"2.5%"` breaks, which conflicts with v1.1.0's additive rule and would need a deprecation cycle.
  - **(c) (a) now, plus an `attr(ci, "conf_level")` or a `ci_as_lower_upper()` helper** for code that wants `alpha`-free access. Additive.
- **Recommendation (agent, 2026-12-02):** (a). It changes only the inconsistent paths, so it is additive, and positional access `ci[1]`/`ci[2]` stays the `alpha`-free way. Add (c)'s attribute later only if a user asks for it.
- **Ruling:** (a) with names rounded to 4 significant digits, 2026-12-02, owner: "do (a) percent names everywhere with rounding to 4 digits as recommended".
- **Implementation (agent):** `edi_ci_names(alpha)` in `R/EDI/R/helper_bootstrap_ci.R`. The lower name is `100 * alpha / 2` to 4 significant digits; the upper is 100 minus the lower, so the upper never rounds up to `"100%"` (`alpha = 1e-5` gives `"0.0005%"`/`"99.9995%"`). `edi_na_ci(alpha)` is the all-`NA` interval. Names change only for an `alpha` whose half-tail percent has more than 4 significant digits (`alpha = 0.1 / 3`: `"1.666666666666667%"` becomes `"1.667%"`); every common `alpha` (0.1, 0.05, 0.01, 0.001) keeps its current names.
- **Why:** the de facto standard already (92 of 94 surveyed asymptotic CIs), additive, and names state the level. No reason recorded for the rounding beyond the agent's note that long names such as `"1.66666666666667%"` are unreadable.
- **Rejected:** (b) `lower`/`upper` (renames about 90 classes' results, breaks code that reads `"2.5%"`); (c) the `conf_level` attribute or a `ci_lower_upper()` helper (positional `ci[1]`/`ci[2]` already gives level-free access).
- **Revisit if:** users ask for level-independent names; then add (c)'s helper, which stays additive.

<a id="DECISION-v1.1.0-TODO-290g"></a>
### DECISION-v1.1.0-TODO-290g: `InferenceAdvisor`: what to do with a design that already carries the assignment?

- **TODO:** [v1.1.0-TODO-290](release_v1_1_0.md): **`InferenceAdvisor`.** Plan:
  `../new_feature_plans/v1_1_0/inference_advisor.md` (§2, TODO-1, TODO-1b).
- **Context:** a finished design holds `X`, `y` and `w`, so the separate `X` / `y` arguments are mostly redundant, but
  passing the design passes `w`. The plan first refused assigned designs, forcing users with a finished trial to
  rebuild one. Stripping needs more than resetting `private$w`: unassigned is `rep(NA_real_, n)`, the public
  overwrite method rejects that, and several fields are derived from `w` (KK `m`, KK21 weights, the redraw and
  subject-data caches, component state).
- **Options:**
  - (a) keep refusing assigned designs;
  - (b) accept them and strip `w` inside the constructor;
  - (c) an exported convenience function `design_strip_w()` that returns a stripped deep clone, and the constructor
    accepts only designs that went through it.
- **Ruling:** (c), 2026-12-01, owner: "you can make a convenience method InferenceAdvisor$new(design =
  design_strip_w(design), X = NULL, y = NULL) and only accept designs that went through that method".
- **Implementation in the plan (agent):** `design_strip_w()` deep-clones and calls a private
  `reset_assignment_state()` (per-family overrides) that sets `w` to `NA`, clears `w`-derived state and sets an
  `inert` flag (see the amendment below); the constructor checks the flag and that `w` is all `NA`.
  The audit test: two finished designs differing only in `w` give `identical()` private state after stripping.
- **Why:** the owner's words above; stripping is explicit at the call site, done in one auditable place, and the user's
  own object is not modified.
- **Rejected:** (a), (b).
- **Amended 2026-12-01 (owner):** "design_strip_w should also inactivate the design that is returned. You can no
  longer add subjects, etc. It should be inert read-only object. Throw errors if users try to treat it as a real
  design". Plan: an `inert` flag; a private `assert_not_inert()` guard on every state-changing method (subjects,
  assignments, responses, draws, resampling, imputation); read-only accessors still work; every consumer except
  `InferenceAdvisor$new()` refuses it; `$clone()` stays inert. The advisor never unlocks it: it reads the class and
  constructor arguments via a read-only `get_design_spec()` and `SimulationFramework` builds fresh designs per replicate
  (owner question 2026-12-01 on whitelisting redraws; not needed). Test: every public method outside a read-only allowlist errors on an inert instance of every design
  class.
- **Revisit if:** a design family's `w`-derived state cannot be cleared without breaking redraws; then that family
  rebuilds from its constructor arguments instead of clone-and-reset.

<a id="DECISION-v1.1.0-TODO-290f"></a>
### DECISION-v1.1.0-TODO-290f: `InferenceAdvisor`: limit default candidates to classes targeting the user's stated estimand?

- **TODO:** [v1.1.0-TODO-290](release_v1_1_0.md): **`InferenceAdvisor`.** Plan:
  `../new_feature_plans/v1_1_0/inference_advisor.md` (§2, §11).
- **Context:** ICH E9(R1) §A.5.1: "For a given estimand, an aligned method of analysis, or estimator, should be
  implemented". EDI's classes carry different estimand tags (`EDI_INFERENCE_ESTIMAND_TAGS`: `mean_difference`,
  `log_odds_ratio_conditional`, `log_odds_ratio_marginal`, `log_hazard_ratio`, ...), so picking across all of them
  chooses the estimand from pooled data: valid for Type I error, but not the E9(R1) order.
- **Options:**
  - (a) default = classes in the stated estimand group, cross-estimand opt-in (agent's recommendation);
  - (b) all applicable classes compete by default;
  - (c) the user must name the estimand, no default.
- **Ruling:** (b), 2026-12-01, owner, with: the documentation says a user who wants to follow ICH E9(R1) must set
  `cross_estimand = FALSE` and specify an estimand; `cross_estimand = FALSE` without a valid estimand is an error;
  validity is checked with checkmate against the estimands valid for the design's response type. Implementation in the
  plan: `assertChoice(estimand, <estimand tags of discover_applicable_inference_classes(design)>)`; an `estimand`
  given with `cross_estimand = TRUE` is also an error (agent's addition, so the argument is never silently ignored).
  Owner also asked whether the design object is required: it is (`assertR6(design, "Design")`, no default), as the
  source of redraws, response type and applicable classes.
- **Why:** No reason recorded.
- **Rejected:** (a), (c).
- **Revisit if:** users following E9(R1) miss the switch and report cross-estimand recommendations as protocol
  analyses; then reconsider (a).

<a id="DECISION-v1.1.0-TODO-290e"></a>
### DECISION-v1.1.0-TODO-290e: `InferenceAdvisor`: gate on coverage too?

- **TODO:** [v1.1.0-TODO-290](release_v1_1_0.md): **`InferenceAdvisor`.** Plan:
  `../new_feature_plans/v1_1_0/inference_advisor.md` (§7).
- **Context:** the owner asked why the plan gates on size but not coverage. Coverage entered only the ranking
  tie-break, so a CI with 85% coverage could be recommended. Against a coverage gate: coverage at delta != 0 depends on
  the simulated effect model and each class's truth under it (size at delta = 0 with fixed `y` does not); coverage at
  delta = 0 of a test-inverted CI is already 1 - size; and coverage is not always computed (randomization CIs off by
  default, none for incidence, some procedures have no CI).
- **Options:**
  - (a) no coverage gate; coverage only in the tie-break (the plan as first written);
  - (b) gate every procedure (test and CI) on coverage;
  - (c) gate only the CI half of the recommended pair: coverage >= nominal within Bonferroni tolerance (mirror of the
    size rule), worst case over generators, "not assessed" CIs not recommendable except the exact-by-construction
    additive continuous case; if no CI passes, recommend the test alone (agent's recommendation).
- **Ruling:** (c), 2026-12-01, owner.
- **Why:** No reason recorded. (Agent's argument: the gate then constrains what is reported as an interval without
  letting a possibly wrong effect model veto a test whose validity rests on the model-free size check.)
- **Rejected:** (a) no gate; (b) gating tests on coverage.
- **Revisit if:** the coverage gate rejects nearly every CI on some response type because the generator's truth is
  off, not the CI; then fix the generator or exempt that type, not the rule.

<a id="DECISION-v1.1.0-TODO-290d"></a>
### DECISION-v1.1.0-TODO-290d: `InferenceAdvisor`: which true size must the size check detect, with what power (sets the size redraw count)?

- **TODO:** [v1.1.0-TODO-290](release_v1_1_0.md): **`InferenceAdvisor`.** Plan:
  `../new_feature_plans/v1_1_0/inference_advisor.md` (§7).
- **Context:** the size pass is "size <= alpha within Bonferroni tolerance" (ruled,
  [DECISION-v1.1.0-TODO-290a](COMPLETED_DECISIONS.md#DECISION-v1.1.0-TODO-290a)): a procedure fails only if shown to
  inflate. So the redraw count decides how much inflation can slip through. Redraws needed for 80% power at alpha =
  0.05, Bonferroni over K procedures (exact binomial): true size 0.06 → 6,150-8,200 (K = 10-60); 0.07 → 1,650-2,200;
  0.08 → 800-1,050; 0.10 → 300-450. Size runs are the cheapest part (fixed `y`, no randomization tests, one fit per
  procedure per redraw).
- **Options:**
  - (a) detect 0.07 with 80% power (~2,000 redraws at K = 30);
  - (b) detect 0.06 with 80% power (~7,000-8,000 redraws; small-n fits make this affordable on one machine, larger n
    may not be);
  - (c) detect 0.08 with 80% power (~1,000 redraws);
  - any of these plus group-sequential early stopping per procedure, to cut the cost for clear passes and failures.
- **Ruling:** (a), 2026-12-01, owner. The checks must catch a true size of 0.07 at alpha = 0.05 with 80% power under
  the Bonferroni cutoff; the redraw count is derived from that and K (~2,000 at K = 30). The coverage gate
  ([DECISION-v1.1.0-TODO-290e](#DECISION-v1.1.0-TODO-290e)) uses the mirror target: catch a true coverage of 0.93 at
  nominal 0.95 with 80% power (the same binomial problem, so the same counts, with K_ci in place of K). Group-sequential
  early stopping stays an optional cost saving, not part of the ruling.
- **Why:** No reason recorded. (Agent's argument: 0.07 is the inflation a practitioner would call a real problem at
  alpha = 0.05, and (b)'s cost grows quickly with n and K.)
- **Rejected:** (b) detect 0.06; (c) detect 0.08.
- **Revisit if:** the derived redraw counts make advisor runs too slow at realistic n and K, or the validator cells
  (plan §10) show advise-then-test inflation that a 0.07 target lets through.
- **Raised:** 2026-12-01 by Claude after the owner asked whether the Bonferroni rule needs more replicates.

<a id="DECISION-v1.1.0-TODO-290c"></a>
### DECISION-v1.1.0-TODO-290c: `InferenceAdvisor`: default ranking rule?

- **TODO:** [v1.1.0-TODO-290](release_v1_1_0.md): **`InferenceAdvisor`.** Plan:
  `../new_feature_plans/v1_1_0/inference_advisor.md` (§7, TODO-7). Split out of
  [DECISION-v1.1.0-TODO-290a](#DECISION-v1.1.0-TODO-290a) (size tolerance, also ruled 2026-12-01).
- **Context:** power varies across generators (realistic, covariates-useless floor, the generator × class grid),
  before-mode baselines and AUC levels, so "most powerful" needs an aggregation; the default rule decides what most
  users get.
- **Options:**
  - (d) highest worst-case power across generators / baselines / AUC levels at the target effect;
  - (e) highest average power;
  - (f) shortest median CI width among procedures with coverage >= nominal minus tolerance, power as tie-break.
- **Ruling:** (d) with (f)'s width as the tie-break, 2026-12-01, owner. Among procedures that pass the size check,
  rank by worst-case power at the target effect; ties go to the shortest median CI width among procedures whose
  coverage is >= nominal minus tolerance.
- **Why:** No reason recorded. (Agent's argument when recommending it: worst-case power matches the before-mode
  worst-case size and gives the robust choice the plan argues for.)
- **Rejected:** (e) average power; (f) width as the primary criterion.
- **Revisit if:** worst-case power is driven by one extreme generator or AUC level so often that the advisor keeps
  recommending the same conservative procedure regardless of the data.

<a id="DECISION-v1.1.0-TODO-290b"></a>
### DECISION-v1.1.0-TODO-290b: `InferenceAdvisor`: in after mode (real pooled y), require a rule locked in advance?

- **TODO:** [v1.1.0-TODO-290](release_v1_1_0.md): **`InferenceAdvisor`.** Plan:
  `../new_feature_plans/v1_1_0/inference_advisor.md` (§3, §11, TODO-8).
- **Context:** the first draft had the after run refuse unless a rule hash from a before run matched, to stop
  analysts trying rules on the pooled data until one gave the procedure they wanted. Owner question: if the advisor
  never sees `w`, why lock? Answer: any process that uses only `(X, y)`, however many rules it tries, is constant
  across assignments under the sharp null, so it cannot inflate size. Validity breaks only if someone sees
  `w`-dependent results before choosing, and a lock inside EDI cannot detect that (EDI cannot tell when a rule was
  locked).
- **Options:**
  - (a) refuse without a locked rule;
  - (b) run, warn "rule not locked";
  - (c) (b) by default, (a) with `require_locked_rule = TRUE` (the agent's first recommendation);
  - (d) the after run can only rule procedures out of the before run's choice (agent's second recommendation);
  - (e) no locking at all: never pass `w`, the after run makes the choice, keep hashes as an optional provenance record,
    and document the real condition (run the advisor before anyone sees `w`-dependent results), citing ICH E9.
- **Ruling:** (e), 2026-12-01, owner: "why don't we just never pass w into InferenceAdvisor and not worry about this
  locking thing? Then document that. Use the ICH E9 document links".
- **Why:** the owner's words above; validity comes from never passing `w`, not from a lock.
- **Rejected:** (a), (b), (c), (d).
- **Revisit if:** a regulator or user asks for a verifiable pre-registration (e.g. a signed timestamp); that would be
  an add-on to the provenance record, not a gate.

<a id="DECISION-v1.1.0-TODO-290a"></a>
### DECISION-v1.1.0-TODO-290a: `InferenceAdvisor`: default size tolerance?

- **TODO:** [v1.1.0-TODO-290](release_v1_1_0.md): **`InferenceAdvisor`.** Plan:
  `../new_feature_plans/v1_1_0/inference_advisor.md` (§7, TODO-7). The ranking half of the original question was
  split out as [DECISION-v1.1.0-TODO-290c](#DECISION-v1.1.0-TODO-290c).
- **Context:** size is estimated from `Nrep_W` redraws, so a pass/fail needs a Monte Carlo allowance, and the advisor
  tests many procedures at once.
- **Options:**
  - (a) one-sided exact binomial upper bound (95%) on the estimated size <= alpha (the procedure must show it is
    valid);
  - (b) point estimate <= alpha + a fixed tolerance (e.g. 0.01);
  - (c) (a) with a floor on `Nrep_W` (e.g. 1,000) below which the advisor warns that size cannot be resolved (agent's
    recommendation);
  - (d) size <= alpha within Bonferroni tolerance: the procedure fails only if a one-sided exact binomial test of
    H0: size <= alpha rejects at 0.05 / K, K = the number of procedures whose size is measured (the procedure must be
    shown invalid).
- **Ruling:** (d), 2026-12-01, owner. A procedure passes the size check unless its measured size exceeds alpha with
  one-sided exact binomial p-value < 0.05 / K, K = the number of procedures whose size the run measures (randomization
  tests, exact by construction, are not counted).
- **Why:** No reason recorded.
- **Rejected:** (a) upper bound <= alpha; (b) fixed additive tolerance; (c) the agent's recommendation.
- **Note:** under (d) the burden is on showing inflation, so at few redraws almost everything passes. Follow-up (owner,
  2026-12-01: "then don't we need more replicates?"): the plan now derives the size redraw count from a
  detectable-inflation target; the target and power were ruled in
  [DECISION-v1.1.0-TODO-290d](#DECISION-v1.1.0-TODO-290d).
- **Revisit if:** the validator cells (plan §10) show advise-then-test inflating size because a mildly liberal
  procedure passed under the Bonferroni allowance.

<a id="DECISION-v1.1.0-TODO-289b"></a>
### DECISION-v1.1.0-TODO-289b: Studentized randomization test: also make it the default for the 26 conditional-coefficient classes, whose studentized test controls the distributional null, not the average-effect null?

- **TODO:** [v1.1.0-TODO-289](release_v1_1_0.md): **Studentized randomization test for the weak null.** Plan:
  `../new_feature_plans/v1_1_0/studentized_randomization_test_weak_null.md` §2a group B.
- **Context:** [DECISION-v1.1.0-TODO-289](COMPLETED_DECISIONS.md#DECISION-v1.1.0-TODO-289) made `"studentized"` the
  default for the average-effect classes. Group B (conditional logit, hurdle / zero-inflated, KK GLMMs, the 15 ordinal
  link models) has non-collapsible coefficients. With a sandwich SE its studentized randomization test is still exact
  under the sharp null and is asymptotically valid for the **distributional** null (treatment does not change the
  outcome distribution; Rosenblum & van der Laan 2009), which is weaker than the sharp null but is not "average effect
  0". Several of these classes have no sandwich SE yet.
- **Options:**
  - (a) default `"studentized"` for group B once a class has a sandwich SE (and, for KK classes, its design clears
    plan §2b); the help page names the distributional null.
  - (b) offer `"studentized"` for group B but keep `"estimate"` as the default: the 289 ruling covered average-effect
    nulls only, and the gain here is smaller.
  - (c) do not offer it for group B at all (the earlier draft's "No").
- **Evidence:** none measured yet; plan test 3 run against the distributional null (arm-specific error variance with
  equal outcome distributions is excluded by that null, so the test cell must vary the effect while keeping each
  covariate stratum's outcome distribution equal across arms) would show the size gain.
- **Recommendation (agent):** (a). It is strictly safer than the raw statistic whenever the sharp null is false but
  the distributions are equal, and it costs one sandwich SE per draw; it also keeps one default rule across the package.
- **Raised:** 2026-12-01 by Claude while splitting the plan's "No" group (owner request).
- **Note (2026-12-01, agent, after the plan's §2c checks):** the Context above overstates the benefit. Under the
  distributional null the raw statistic is already valid (w is independent of (x, y)); what the sandwich-studentized
  statistic adds is validity for the projection null (the working model's limiting treatment coefficient is 0 while
  the arms differ, e.g. in spread: ordinal cell raw 0.20 → 0.045). The ruling is unaffected.
- **Ruling:** (a), 2026-12-01, owner. Group B classes default to `"studentized"` once the class has a sandwich SE and,
  for KK classes, once its design clears plan §2b (KK14 expected; KK21 / KK21stepwise open). Until then a class keeps
  `"estimate"`. Help pages name the null the test controls (the projection null; see the Note above).
- **Why:** owner adopted the agent's recommendation: one default rule across the package.
- **Rejected:** (b) offer but keep `"estimate"` as default; (c) do not offer for group B.
- **Revisit if:** plan test 3 against the distributional null shows a group B class oversized at the sample sizes
  the calibration study covers; that class reverts to `"estimate"`.

<a id="DECISION-v1.1.0-TODO-289"></a>
### DECISION-v1.1.0-TODO-289: Studentized randomization test (Wu & Ding 2021): make it the default now, in v2.0.0, or never?

- **TODO:** [v1.1.0-TODO-289](release_v1_1_0.md): **Studentized randomization test for the weak null.** Plan:
  `../new_feature_plans/v1_1_0/studentized_randomization_test_weak_null.md`.
- **Context:** the plan adds `statistic = c("estimate", "studentized")` to the randomization p-value and CI. The
  studentized statistic is exact under the sharp null (like the raw one) and also controls large-sample Type I error
  conservatively under the weak null, so it is the safer choice whenever heterogeneous effects cannot be ruled out.
  The 1.x rule says every default reproduces the prior release, so switching the default changes numbers users get
  today. Costs of studentizing: one SE per draw (O(n) for the mean difference, one robust SE per refit for model
  classes) and, for model classes, the loss of the affine-shift reuse in the CI search. Scope: mean-difference,
  Lin/OLS (HC2), blocked and clustered classes only; nonlinear estimands refuse.
- **Options:**
  - (a) opt-in in v1.1.0, default switched in v2.0.0 (the release for deferred breaking changes), with a NEWS
    deprecation note in v1.1.0 that the default will change for in-scope classes.
  - (b) default `"studentized"` in v1.1.0 for in-scope classes, as a documented exception to the 1.x rule (it changes
    p-values and CIs on existing scripts).
  - (c) never the default: keep `"estimate"`, recommend `"studentized"` in the docs and the inference vignette.
- **Evidence:** none measured yet; the plan's test 3 (weak-null size) and the stress study's weak-null cell
  (v1.1.0-TODO-288) will show the size gap and the run-time cost on EDI's classes.
- **Recommendation (agent):** (a). The guarantee is strictly stronger and the cost is small for the mean difference,
  but a silent change of numbers inside 1.x breaks the reproduce-the-prior-release promise.
- **Raised:** 2026-12-01 by Claude while writing the plan.
- **Ruling:** (b), 2026-12-01, owner. `"studentized"` is the default in v1.1.0 for every in-scope class
  (mean difference, Lin/OLS with HC2, blocked, clustered); out-of-scope classes keep `"estimate"`. A documented
  exception to the 1.x reproduce-the-prior-release rule: randomization p-values and CIs of in-scope classes change.
- **Why:** No reason recorded.
- **Rejected:** (a) opt-in now, default in v2.0.0; (c) never the default.
- **Revisit if:** the weak-null size or run-time evidence (plan tests 3 and 5, the stress study's weak-null cell)
  shows a class where the studentized default is anti-conservative at small n or much slower; then that class
  reverts to `"estimate"`, not the whole rule.

<a id="DECISION-v1.1.0-TODO-288c"></a>
### DECISION-v1.1.0-TODO-288c: Calibration stress campaign: 10,000 reps everywhere is ~450,000 core-hours; how to tier the replicates?

- TODO: [v1.1.0-TODO-288](release_v1_1_0.md) (Calibration stress study: small n, rare events, odd errors and odd
  covariates, under the sharp null). Plan: `../new_feature_plans/v1_1_0/calibration_stress_study.md`.
- Raised 2026-12-04 by Claude, from the Step 1 pilot.
- Context: the plan asks for 10,000 replicates per cell. The Step 1 pilot (546 units: 18 scenarios x response types x
  6 designs plus prob_T 0.1 / 0.2 variants, n = 10 and 30, 3 reps, 2026-12-03/04, `stress_step1_measure.R`) measured
  ~26,200 s per replicate over all units, without the four hurdle / zero-inflated count classes and without killed
  fits. Scaled to 31 designs and n = 10, 15, 20, 30: ~450,000 core-hours at 10,000 reps (~14,000 h on 16 two-core
  runners). Even the plan's 200-rep Step 1 is ~1,450 core-hours on the pilot units (~45 h on 16 two-core runners).
- Evidence (pilot summary): cost shares `InferenceCountKKCondPoissonOneLik` 14%, `InferenceAllSimpleMeanDiffPooledVar`
  14% (unexpected for a pooled-variance mean difference; not yet profiled), ordinal KK CLMM family 22%,
  `InferenceOrdinalOrderedProbitRegr` 7%, `InferenceOrdinalKKGEE` 6%. Excluded: `InferenceCountHurdleNegBin` (up to
  ~3,900 s per replicate at n = 10), `InferenceCountHurdlePoisson`, `InferenceCountZeroInflatedNegBin` /
  `ZeroInflatedPoisson`. Hangs and minute-long rand calls: v1.1.0-TODO-302, v1.1.0-TODO-304. Rand size pooled over
  sharp-null cells 0.040 (26,148 p-values); the 32 flagged cells are all 2/3 rejections, at or below chance.
- Options:
  - (a) 10,000 reps everywhere, as planned: ~450,000 core-hours; not runnable on the current CI budget.
  - (b) Tier by regime: 10,000 reps for the finite-sample cells (rand, rand_score, exact on its own design), where a
    confirmed failure is a bug; 1,000 for the asymptotic cells, which only set documented small-n thresholds and need
    less precision. Cost depends on the share of time in rand vs the asymptotic procedures (to measure per class).
  - (c) As (b), plus a core class set at 10,000 (one or two classes per response type, chosen for users) and every
    other class at 1,000 for rand too, escalating a cell to 10,000 only when its 1,000-rep interval excludes 0.05
    or touches it (sequential: cheap cells stop early).
  - (d) Fix the cost first (profile `InferenceAllSimpleMeanDiffPooledVar` and `InferenceCountKKCondPoissonOneLik`; land
    v1.1.0-TODO-302 / v1.1.0-TODO-304), re-measure, then pick among (a)-(c).
- Recommendation (Claude): (d) then (c). The sequential rule in (c) keeps the plan's power where it matters (a cell
  whose interval nears 0.05 gets 10,000 reps) at a fraction of the cost; (d) is cheap and may remove a third of it.
  Until then, the hanging and slow classes stay out of the campaign.
- **Ruling:** (d), 2026-12-06, owner. Cut the cost first: profile `InferenceAllSimpleMeanDiffPooledVar` and
  `InferenceCountKKCondPoissonOneLik`, land v1.1.0-TODO-302 / v1.1.0-TODO-304, re-measure, then choose the tiering.
- **Why:** No reason recorded.
- **Rejected (for now):** (a), (b), (c); the tiering choice among them comes back as a new decision after the re-measure.
- **Revisit if:** the re-measured cost still rules out every tiering; then the scenario or design grid shrinks instead.

<a id="DECISION-v1.1.0-TODO-288b"></a>
### DECISION-v1.1.0-TODO-288b: Calibration stress study: hold model-based `exact` tests to size <= alpha on every design, or only on the designs their exactness assumes?

- **TODO:** [v1.1.0-TODO-288](release_v1_1_0.md): **Calibration stress study.** Plan:
  `../new_feature_plans/v1_1_0/calibration_stress_study.md`.
- **Context:** the plan gates (as bug TODOs) every `finite_sample` procedure in `EDI_INFERENCE_PROCEDURE_REGIME`, which
  lists both `rand` and `exact`. A randomization test redrawn from the trial's own design is exact under the sharp null
  on every design. A model-based exact test (e.g. a conditional test that assumes complete randomization or fixed
  margins) is exact only under the assignment mechanism it assumes; on covariate-adaptive or sequential designs (KK14,
  KK21, Pocock-Simon, Efron, Atkinson, urn) its size can exceed alpha without any bug.
- **Options:**
  - (a) gate `exact` only on the designs its exactness assumes (complete / Bernoulli randomization, and whatever each
    class documents); report it elsewhere like an asymptotic procedure. Needs a per-class list of covered designs.
  - (b) gate `exact` on every design. Simpler; failures on adaptive designs become TODOs that will mostly close as
    "documented limitation", which costs owner triage time.
  - (c) as (b) for this campaign only, then decide from the results which design/class pairs to exempt.
- **Recommendation (agent):** (a); the list of covered designs is also what the help pages should say.
- **Ruling:** (a), 2026-12-01, owner. An `exact` failure is a bug only on the design(s) the test's exactness is tied to;
  on any other design the `exact` cell is reported like an asymptotic one.
- **Why:** owner: "Of course, it will be only linked to a design." Exactness is a property of the test together with
  its design, so there is nothing to gate elsewhere.
- **Rejected:** (b) gate on every design; (c) gate everywhere for one campaign, then exempt.
- **Revisit if:** a class's documented design list turns out to be missing or wrong; fix the list, not the rule.
- **Raised:** 2026-12-01 by Claude while writing the plan.

<a id="DECISION-v1.1.0-TODO-288a"></a>
### DECISION-v1.1.0-TODO-288a: Calibration stress study: `hetero_arm` (variance differs by arm) breaks the sharp null; keep it as a report-only weak-null cell, or drop it?

- **TODO:** [v1.1.0-TODO-288](release_v1_1_0.md): **Calibration stress study.** Plan:
  `../new_feature_plans/v1_1_0/calibration_stress_study.md`.
- **Context:** the owner's list includes "variance that differs by treatment arm". With different error SDs in the two
  arms, y(1) != y(0) for most subjects, so the sharp null is false even when the means are equal. Randomization tests
  then promise nothing at any n (an unstudentized permutation test can be badly sized under unequal variances and
  unequal arm sizes), and classes whose estimand is not the mean difference (median, quantile, rank-based) have a
  nonzero true effect. Every other stress scenario keeps the sharp null.
- **Options:**
  - (a) keep it, continuous mean-difference classes only, as a weak-null cell (mean difference 0): reported, never a
    bug TODO for any regime. Shows how badly OLS / unstudentized rand tests break under heteroskedasticity at small n,
    which is useful for the docs (and for the HC standard errors plan, `heteroskedasticity_robust_standard_errors.md`).
  - (b) drop it, so the stress study is purely sharp-null as the plan's principle 1 says.
  - (c) replace it with a sharp-null scenario that still has heteroskedasticity: error variance depending on a
    covariate (not on the arm). Keeps the sharp null and tests model-based SEs under heteroskedasticity.
- **Recommendation (agent):** (c), plus (a) if the owner wants the weak-null picture.
- **Ruling:** (a), refined, 2026-12-02, owner. Keep `hetero_arm` as a weak-null cell (average effect 0, arm SDs
  differ, unequal arm sizes, e.g. n_T = 20 / n_C = 80 with SDs 4 and 1 as in v1.1.0-TODO-289's done-when), run only on
  classes whose default randomization statistic is studentized (v1.1.0-TODO-289), each with the plain `"estimate"`
  statistic alongside for contrast. Reported, never a bug TODO for any procedure: under the weak null the studentized
  test is only asymptotically (conservatively) valid. The finding to watch is a studentized test with a robust SE
  still well above alpha at the largest n. Median / quantile / rank estimands are out (their true effect is not 0).
- **Why:** v1.1.0-TODO-289 makes the studentized statistic the default and names this cell as its calibration target;
  it is the only stress cell where the plain and studentized statistics differ (both are exact under the sharp null).
  Owner agreed to the agent's analysis ("yes").
- **Rejected:** (b) drop the cell (would leave v1.1.0-TODO-289 untested); (c) not adopted as a replacement; a
  covariate-dependent-variance sharp-null cell can still be added later, as it tests model-based Wald SEs.
- **Revisit if:** the set of studentized-default classes changes (it grows as robust SEs land, v1.1.0-TODO-294).
- **Raised:** 2026-12-01 by Claude while writing the plan.

<a id="DECISION-v1.1.0-TODO-275"></a>
### DECISION-v1.1.0-TODO-275: C++ safety lint, Phase 2: how should it follow calls out of an OpenMP region?

- **TODO:** [v1.1.0-TODO-275](release_v1_1_0.md): **Pre-push C++ safety lint.** Plan:
  `../new_feature_plans/v1_1_0/cpp_thread_and_memory_safety_lint.md`.
- **Context:** a text scan on 2026-11-29 found no R API calls and no `throw`/`try` written directly inside any of the
  55 OpenMP regions in `R/EDI/src`. The remaining risk is in functions called from a region (model fits, helpers in
  `_helper_functions_core.h`) that reach R's API or throw an exception that escapes the region and calls
  `std::terminate`. Phase 1 (direct rules) does not need this decision.
- **Options:**
  - (a) Clang call graph, CI only: libclang parses every `src/` file (`-fsyntax-only`, no objects or `EDI.so`) and
    follows calls from each region. Most accurate (overloads, templates, inlined helpers); blind to function pointers
    and virtual calls. CPU minutes per run, so weekly and on `src/` changes in CI; agents do not run it locally
    without asking.
  - (b) Text name resolution, pre-push: find the names called in a region, look up their definitions in `src/` by
    name, recurse. Sub-second to seconds, so it blocks at push time. False positives on shared or overloaded names
    (allowlisted with reasons); misses through templates, function pointers and virtual calls.
  - (c) Structural rule: everything called from a region must be defined in an `EDI_CORE_ONLY` file (which
    `check_core_no_rcpp.py` already keeps free of R headers). Simplest and strongest, but the 16 R-only threaded
    files fail it today, so it waits on the refactor v1.1.0-TODO-193 target 1 starts. Covers the R API, not
    exceptions.
- **Evidence:** the 2026-11-29 scan in the plan's "Measured state" section; `check_thread_determinism.py` shows a
  text scan of regions is workable in pre-push.
- **Recommendation (agent, 2026-11-29):** (b) now, in pre-push, so it blocks at push time; add (a) as a weekly CI
  backstop only if (b)'s allowlist grows noisy or a miss is found.
- **Raised:** 2026-11-29, agent, while writing the plan at the owner's request.
- **Ruling:** (b), owner, 2026-11-29: text name resolution in pre-push.
- **Why:** No reason recorded.
- **Rejected:** (a) clang call graph in CI; (c) core-only structural rule.
- **Revisit if:** (b)'s allowlist grows noisy with name-clash entries, or a miss through a template, function
  pointer or virtual call is found; then add (a) as a weekly CI backstop (the agent's original fallback).

<a id="DECISION-v1.1.0-TODO-273b"></a>
### DECISION-v1.1.0-TODO-273b: Plan-consistency audit: weekly with a 1/8 rotation, a monthly full pass, or a weekly Haiku → Sonnet → Opus cascade? Which models?

- **TODO:** [v1.1.0-TODO-273](release_v1_1_0.md): **Weekly plan-consistency audit.** Plan:
  `../new_feature_plans/v1_1_0/plan_consistency_audit.md`.
- **Context:** the corpus is large: about 21,000 lines of release and decision files plus 224 plan files (about
  84,000 lines), with about 300 of those files changed since 2026-11-01. The mechanical stage is free and runs on
  everything every time; only the Claude stage costs money.
- **Options:**
  - (a) Weekly (proposed slot Thursday 10:07 UTC, free in the current schedule): clusters changed since their last
    verdict + a 1/8 rotation of the rest, capped by `max_batches`; Opus for the current and next release, Sonnet
    after. Contradictions are caught within a week of the edit that causes them; the whole corpus is re-read about
    every two months.
  - (b) Monthly full pass (one week-of-month slot): every cluster each time, all Sonnet. Simpler, no verdict cache
    needed, but a contradiction can sit for a month, and each run is much larger.
  - (c) Weekly, all Sonnet: cheaper than (a); weaker on the long, dense clusters of the current release.
  - (d) Weekly, every changed cluster (content-hash cache, no cap): Haiku 5.5 screens, Sonnet 5.5 re-checks Haiku's
    flags, Opus 5.5 rules on what Sonnet confirms (owner question 2026-11-29). Cheapest and covers everything
    changed each week; risk: what Haiku misses never goes up the chain.
- **Cost estimate (agent, 2026-11-29; plan "Models and cost"; guesses until Phase 0 measures a real batch):** 448
  open TODOs, so about 448 clusters, 6 per agent. (a) about $20-35 a week ($85-150 a month) with a 16-batch cap;
  (b) about $75-115 a month; (c) about $15-25 a week ($65-100 a month); (d) about $20-55 for the first run, then about
  $9-29 a week ($40-120 a month). A full pass costs about $90-150. Measured the same day: with content hashes that
  ignore TODO numbers and keep "Standing constraints" out of the clusters, 52% of clusters were unchanged over the
  last week (5% with a naive hash).
- **Recommendation (agent, 2026-11-29):** (d), with the content-hash cache (any option should use it), provided
  Haiku's recall on the Phase 0 hand-labelled clusters is acceptable; otherwise (a).
- **Raised:** 2026-11-29, agent, while writing the plan at the owner's request.
- **Ruling:** (d), owner, 2026-11-29: weekly, every cluster not in the content-hash cache, as a Haiku 5.5 → Sonnet
  5.5 → Opus 5.5 cascade (Haiku screens every changed cluster as a plain Messages API call, Sonnet re-checks Haiku's
  flags, Opus rules on what Sonnet confirms), no batch cap. The content-hash rules in the plan's "Selection" apply.
- **Why:** No reason recorded.
- **Rejected:** (a) weekly, changed + 1/8 rotation, Opus/Sonnet by release; (b) monthly full pass, all Sonnet;
  (c) weekly, all Sonnet.
- **Revisit if:** Haiku's recall on the Phase 0 hand-labelled clusters and planted fixtures is too low (fall back to
  (a)), or the measured weekly cost runs well above the ~$9-29 estimate.
- **Amended 2026-11-29 (owner): both screens.** Every changed unit is screened by Haiku 5.5 **and** Sonnet 5.5,
  independently; the union of their candidates goes to one Sonnet 5.5 verify, then Opus 5.5 rules. Evidence (agent
  trial the same day, Claude Code subagents standing in for the API, 3 batches = 120 units of v1.0.5-v1.2.0): of the
  22 distinct real contradictions the two screens found together, Haiku's screen raised 14 (~64%) and Sonnet's 19
  (~86%); 3 were raised only by Haiku. Estimated extra cost about $6 a week (both screens: about $13 for a full pass,
  $6-7 a typical week, at list prices; still to be measured on a real API run). Plan "As built", "First cascade
  trials".

<a id="DECISION-v1.1.0-TODO-273a"></a>
### DECISION-v1.1.0-TODO-273a: Plan-consistency audit: report in an issue only, or also open a PR applying the mechanical fixes?

- **TODO:** [v1.1.0-TODO-273](release_v1_1_0.md): **Weekly plan-consistency audit.** Plan:
  `../new_feature_plans/v1_1_0/plan_consistency_audit.md`.
- **Context:** most findings are judgment calls (which side of a contradiction is current), so they belong in a
  report. A few mechanical ones have one right fix: a summary-table row missing for a pending section, sections out of
  the ordering rule, a stale anchor after a decision moved from pending to completed.
- **Options:**
  - (a) Issue only (the class-architecture / code-duplication shape). Nothing edits the plans; the owner or an agent
    fixes findings by hand.
  - (b) Issue plus one PR (the `todo-status` shape) that applies only the M1/M2 decision-file fixes. Less hand work,
    but the PR conflicts whenever another session edits the decision files first, which happens often; the next run
    rebuilds it.
  - (c) Issue plus a PR that also marks stale text "superseded" where `current_side` is clear. Most hand work
    saved, highest risk of a wrong edit to planning text.
- **Recommendation (agent, 2026-11-29):** (a) for the first four runs (Phase 4 review), then reconsider (b) with
  the measured M1/M2 counts.
- **Raised:** 2026-11-29, agent, while writing the plan at the owner's request.
- **Ruling:** (b), owner, 2026-11-29: the issue plus one PR that applies the mechanical fixes (the M1/M2
  decision-file fixes: missing summary-table rows, sections out of order, stale anchors after a decision moved).
  Contradictions and every judgment call stay in the issue; the PR never edits planning prose.
- **Why:** No reason recorded.
- **Rejected:** (a) issue only; (c) a PR that also marks stale text "superseded".
- **Revisit if:** the PR conflicts with other sessions' edits to the decision files most weeks, or a mechanical fix
  turns out to need judgment.

<a id="DECISION-v1.1.0-TODO-272h"></a>
### DECISION-v1.1.0-TODO-272h: The component and mixin constructors are now documented: close this decision?

- **TODO:** [v1.1.0-TODO-272](release_v1_1_0.md): **Weekly class-architecture audit.**
- **Context:** `test-rd-component-methods-linked.R` checks that each help-page link points at a section describing
  the function the class actually runs (shared rule in `R/r6_method_link_rules.R`, used by `R/fast_roxygenize.R` and
  the test). On 2026-11-29 27 classes (e.g. InferenceIncidLogRegr, InferenceOrdinalPropOddsRegr,
  InferenceSurvivalKKLWACoxPHIVWC) had `initialize()` allowlisted, because their constructor comes from a component
  or mixin with no roxygen section and the old link to `Inference$initialize` described other arguments. 16
  `is_blocking_design` / `is_matching_design` rows on BlockingStructure / MatchingStructure hosts were in the same state.
- **Done 2026-11-29 (owner's instruction to document the public methods, i.e. option (a)):** the constructors and the
  two design predicates now have help sections (`@R6method DesignFixedBlocking$is_blocking_design` and
  `DesignFixedBinaryMatch$is_matching_design`; the components' `initialize()` blocks), and every class links to the
  section for the code it runs. The allowlist has no `initialize`, `is_blocking_design` or `is_matching_design` row
  left; the test passes.
- **Options:** (a) close this decision as done (move to COMPLETED_DECISIONS.md). (b) keep it open, e.g. to review the
  new constructor help text first.
- **Recommendation (agent):** (a).
- **Raised:** 2026-11-29, by the Rd link-target test agent. Rewritten 2026-11-29 by Claude after the docs were written.
- **Ruling:** (a) document every exported class's constructor on its own help page, including the arguments of a
  constructor written in a component or an abstract parent; no constructor docs for abstract classes themselves
  (users never call their `$new()`). 2026-11-29, owner ("do (a)"; "make sure the abstract initializer params are
  documented in the concrete class below").
- **Why:** No reason recorded beyond the instruction above.
- **Done 2026-11-29 (Claude, on top of the earlier 18):** a check of all 133 exported class pages found 9 still had no
  `$new()` section. Seven got `@R6method <Class>$initialize` blocks (InferenceBaiAdjustedTKK21,
  InferenceIncidGCompRiskRatio, InferenceIncidKKGCompRiskRatio, InferenceOrdinalAdjCatLogitRegr,
  InferenceOrdinalCloglogRegr, InferenceOrdinalContRatioRegr, InferenceOrdinalStereotypeLogitRegr). The two plain
  `R6::R6Class(inherit = <abstract>)` children (InferenceIncidKKModifiedPoisson from InferenceAbstractKKMarginalIncid,
  InferenceIncidKKCondLogitGLMMIVWC from InferenceAbstractKKCondLogitGLMM) got a documented pass-through
  `initialize` with the parent's exact arguments, since `@R6method` cannot attach to an R6-inherited method; this is
  the pattern InferenceIncidKKCondLogitGLMMOneLik already used. The four cumulative-link ordinal pages lost their
  hand-written "Constructor" section, which the generated `$new()` section duplicated, along with its now-false note
  about an inherited `Inference$new()` entry. The same check also found 25 `#'` blocks written on pinned
  (non-function) methods, which roxygen had attached to the next method: on 19 class pages `$new()` (or another
  section) opened with another method's text, sometimes internal developer rationale, and
  InferenceOrdinalPairedSignTest / InferencePropGCompMeanDiff listed arguments their constructor does not take. Those blocks are now plain comments.
  `test-rd-exported-class-constructor-documented.R` guards all three: every exported page has its own `$new()`, its
  Arguments match its usage, and no `#'` block sits on a pinned method.
- **Rejected:** (b) keep the constructors allowlisted, or review the help text before closing.
- **Revisit if:** a new exported class composes its constructor from a component with no `$new()` section (the
  new test fails).

<a id="DECISION-v1.1.0-TODO-272g"></a>
### DECISION-v1.1.0-TODO-272g: Should a class's help page link to `Inference`'s abstract `stop()` contract for a method the class implements?

- **TODO:** [v1.1.0-TODO-272](release_v1_1_0.md): **Weekly class-architecture audit.**
- **Context:** the link-target rule accepts a link when the target's method is an abstract `stop()` contract on an R6
  ancestor ("subclasses override this"). About 140 links use this: `Inference$compute_estimate`,
  `compute_asymp_confidence_interval`, `compute_asymp_two_sided_pval`. Where an exact page exists (e.g.
  InferenceAsympLik for InferenceCountNegBin) the class still links to the contract instead.
- **Options:** (a) keep the exception (current): users reach the contract text; the rule has one more case.
  (b) strict: drop these links; about 140 more methods become unlinked and need allowlist rows or their own docs.
  Either way, preferring an exact page over the contract when one exists could be a follow-up.
- **Recommendation (agent):** (a), with the exact-page preference as a follow-up.
- **Raised:** 2026-11-29, by the Rd link-target test agent.
- **Ruling:** (a) keep the links to `Inference`'s abstract placeholder methods. 2026-11-29, owner.
- **Why:** "keep the ~140 links to Inference's abstract placeholder methods." The owner expected the roxygen patch to keep them,
  which it already does (`r6_abstract_contract()` in `R/r6_method_link_rules.R`), so no code change was needed.
- **Rejected:** (b) strict rule, dropping the ~140 links.
- **Revisit if:** preferring an exact page over the contract (when one exists) is taken up as a follow-up.

<a id="DECISION-v1.1.0-TODO-272f"></a>
### DECISION-v1.1.0-TODO-272f: 24 internal methods are still public with no help page: make them private, or keep them allowlisted?

- **TODO:** [v1.1.0-TODO-272](release_v1_1_0.md): **Weekly class-architecture audit.**
- **Context:** component-spliced methods were missing from their classes' help pages. `R/fast_roxygenize.R` now
  gives each one a section on its host page, or links it to the page that documents the same code, and
  `R/EDI/tests/testthat/test-rd-component-methods-linked.R` fails on any public method with neither. On 2026-11-29
  the 64 allowlisted pairs that are user-facing got roxygen help text (blocking-design accessors such as
  `get_block_ids` and `summarize_blocks`, `get_standard_error`, the ordinal and gcomp methods, the zero-augmented
  count bootstrap and jackknife methods, `compute_rand_two_sided_pval` on the KK GEE classes, and others), and the
  two broken pages (InferenceIncidKKNewcombeRiskDiff, InferenceSurvivalKKWeibullMarginal) were fixed. Two generator
  changes made those sections render: methods of an ancestor without its own page are lifted onto the first
  descendant that has one, and a documented flat list of functions is treated like a component's public list.
- **What is left:** `rd_component_methods_unlinked_allowlist.csv` holds 24 rows, all internal plumbing, none
  user-facing:
  - the 19 `*_generic` aliases (e.g. `compute_asymp_confidence_interval_generic`), pinned so a class override can
    still call the component's version;
  - the guards `assert_blocking_design`, `assert_equal_block_sizes`, `assert_matching_design`;
  - `get_cmh_se_w_mat` / `inject_cmh_se_w_mat` (CMH weight-cache plumbing; read by InferenceIncidCMH through the
    design object and written by the simulation framework, so they would need another access path if made private).
- **Options:**
  - (a) make the 19 aliases and 3 guards private (a public-API change: NEWS entry); the allowlist keeps only the CMH
    pair.
  - (b) document the 24 as internal on their source classes; no API change, the allowlist empties.
  - (c) keep the 24 allowlisted; the test still blocks any new undocumented public method.
- **Also open from the 2026-11-28 update:** the by-name fallback links only when the target has the same code or the
  class's method is a thin wrapper around it (`r6_thin_wrapper_calls()` in `R/fast_roxygenize.R`); the strict rule
  (identical formals and body, or a direct `super$` / `$public_methods$` call) would keep none of those links. Keep
  the wider wrapper rule, or strict?
- **Recommendation (agent):** (a) for the 19 aliases and 3 guards, after confirming no outside callers (none in
  vignettes, inst or python/); keep the wider wrapper rule.
- **Raised:** 2026-11-27, by the help-page agent for v1.1.0-TODO-272. Rewritten 2026-11-29 by Claude after the 64
  public methods were documented.
- **Ruling:** (a), owner, 2026-11-29: make the 19 `*_generic` aliases and the 3 assert guards private, leaving only
  the two CMH methods on the allowlist.
- **Why:** No reason recorded.
- **Rejected:** (b) document the 24 as internal; (c) keep the 24 allowlisted. The separate wrapper-rule question was
  not ruled on; the wider thin-wrapper rule stays as is.
- **Done 2026-11-29 (Claude):** the aliases moved from the Source / class public lists to the private ones (callers now
  use `private$..._generic()`; the incidence g-computation aliases are a new `incidence_gcomp_generic_aliases` list
  shared with `IncidenceKKGComputationSource`), and `provides_public_methods` / `overrides$public` entries moved to
  the private side in `contracts_mixins.R` and the class files. The guards moved to `DESIGN_BLOCKING_STRUCTURE_PRIVATE`
  / `DESIGN_MATCHING_STRUCTURE_PRIVATE`. NEWS entry under Breaking changes. The allowlist now holds only
  `get_cmh_se_w_mat` / `inject_cmh_se_w_mat`. The generated `package_tests/` API CSVs still list the old public names
  until `drift_artifacts.sh regenerate` (run by pre-push) refreshes them.
- **Revisit if:** an outside caller of one of these methods turns up.

<a id="DECISION-v1.1.0-TODO-272e"></a>
### DECISION-v1.1.0-TODO-272e: Move `InferenceNonParamBootstrap`'s 9 public m-out-of-n / subsampling wrappers into the Ext lists, though it reorders the class's help page?

- **TODO:** [v1.1.0-TODO-272](release_v1_1_0.md): **Weekly class-architecture audit.**
- **Context:** the audit's large-class check flagged `InferenceNonParamBootstrap`
  (`R/EDI/R/inference_all_abstract_non_param_boot.R`, about 2,950 lines) and its reviewer proposed moving the m-out-of-n
  and subsampling methods into `InferenceExtMOutOfNBootstrap` / `InferenceExtPRWSubsampling`. The private `*_impl`
  methods already live there; what remains in the class (lines ~186-630) is 9 thin public wrappers
  (`approximate_m_out_of_n_bootstrap_distribution_beta_hat_T`, `compute_m_out_of_n_bootstrap_two_sided_pval`,
  `compute_m_out_of_n_bootstrap_confidence_interval`, `select_optimal_m_out_of_n_bootstrap`,
  `approximate_subsampling_distribution_beta_hat_T`, `compute_subsampling_two_sided_pval`,
  `compute_subsampling_confidence_interval`, `select_optimal_b_subsampling`, `compute_subsampling_sensitivity`), each
  mostly user-facing roxygen. Both Ext lists are spliced into this class only; `InferenceIncidGComp` overrides one wrapper.
- **Why it is not a pure refactor:** roxygen (pinned 8.0.0.9000) drops inline `#'` docs on methods inside an Ext
  list (it attaches them to the list's `@noRd` block; precedent: `InferenceExtQuantileRandCI`'s
  `compute_rand_confidence_interval` is missing from `man/InferenceAbstractQuantileRandCI.Rd`). Keeping the docs
  needs external `@R6method InferenceNonParamBootstrap$<m>` blocks, and `r6_extract_methods` orders methods by
  file and line, so the 9 would move from positions 3-11 to just before `clone()` in
  `man/InferenceNonParamBootstrap.Rd`. Runtime behaviour is unchanged in every option.
- **Options:**
  - (a) leave them; the audit drops the candidate. No change; the class stays large mostly because of documentation.
  - (b) move the bodies and turn their docs into `@R6method` blocks in the Ext files. Same methods, bodies and text;
    the help page's method index and section order change; docs sit apart from bodies; needs a pinned-roxygen
    regen of `man/InferenceNonParamBootstrap.Rd` and a drift check.
  - (c) move bodies with inline docs, as is: since 2026-11-28 `R/fast_roxygenize.R` renders an Ext list's inline
    method docs on its host's page, so the 9 sections survive byte-identical (measured in a throwaway regen). But
    roxygen treats `@details` and `@references` as class-level, so the 8 `@details` paragraphs (55 lines now in the
    class description) and the Bickel 1997 / Bickel-Sakov 2008 / Politis-Romano-Wolf 1999 references would be
    dropped, and `get_supported_bootstrap_{pval,ci}_types` move from index positions 1-2 to 10-11.
  - (d) as (c), but lift those `@details` / `@references` lines into `InferenceNonParamBootstrap`'s class header
    (where they render today), and splice the two Ext lists after the `get_supported_*` accessors. Expected Rd diff:
    none or the two accessors reordered; one file per feature; those paragraphs sit apart from their methods.
    Needs a pinned-roxygen regen and a drift check.
- **Recommendation (agent, updated 2026-11-28):** (d) if one file per feature matters, else (a), which costs nothing.
- **Update 2026-12-04 (Claude, unified API):** DECISION-v1.1.0-TODO-299b removes every public per-procedure method in
  v1.1.0, including 8 of these 9 wrappers (they become `compute_pval()` / `compute_ci()` with `edi_bootstrap(m = )` or
  `edi_subsampling()`, and `resampled_draws()` replaces the two `approximate_*_distribution_*` methods);
  `compute_subsampling_sensitivity()` survives as `get_subsampling_sensitivity()` taking an `edi_subsampling()` spec.
  `select_optimal_m_out_of_n_bootstrap()` / `select_optimal_b_subsampling()` become the `m = "auto"` / `b = "auto"`
  resolution. So the move is moot: (e) close this decision as overtaken by v1.1.0-TODO-299, and let the weekly audit
  re-judge `InferenceNonParamBootstrap`'s size after the unified plan's Phase 4 removal. **Recommendation (Claude,
  2026-12-04):** (e).
- **Raised:** 2026-11-27, by the refactor agent for the audit's large-class verdict on `InferenceNonParamBootstrap`.

**Ruling.** (e): closed as overtaken by v1.1.0-TODO-299; the unified plan's Phase 4 deletes these public wrappers
(DECISION-v1.1.0-TODO-299b), so nothing moves into the Ext lists. The weekly audit re-judges
`InferenceNonParamBootstrap`'s size after Phase 4. 2026-12-06, owner ("close it as phase 4 deletes them").

**Why.** Phase 4 deletes the wrappers.

**Rejected.** (a) leave them, (b) move with `@R6method` blocks, (c) move with inline docs, (d) as (c) with the
details / references lifted into the class header: all moot once the wrappers are gone.

<a id="DECISION-v1.1.0-TODO-272d"></a>
### DECISION-v1.1.0-TODO-272d: Make the InferenceAsymp CI default return NA (instead of erroring) on a missing SE, so 14 duplicate `compute_asymp_confidence_interval` overrides can be deleted?

- **TODO:** [v1.1.0-TODO-272](release_v1_1_0.md): **Weekly class-architecture audit.**
- **Context:** about 14 classes carry a byte-identical `compute_asymp_confidence_interval` (assert alpha,
  `private$shared()`, `private$compute_z_or_t_ci_from_s_and_df(alpha)`), which returns `c(NA, NA)` when the SE is
  missing. It cannot move up: the `InferenceAsymp` default (`compute_wald_confidence_interval_impl`) calls the base
  `get_standard_error()`, which `stop()`s on a missing, zero or non-finite SE (`R/EDI/R/inference_all_abstract_asymp.R`
  ~114-117), and the Wald component is built from `InferenceAsymp`. A behaviour-preserving shared helper for the
  copies is in progress separately (no decision needed for that).
- **Options:** (a) keep the default as it is; the copies stay (as one-line helper calls). (b) change the `InferenceAsymp`
  default to return NA instead of erroring, then delete the 14 overrides: a behaviour change for every Wald class that
  relies on the default today (an error becomes `c(NA, NA)`), NEWS entry needed.
- **Recommendation (agent):** (a) for now; (b) only together with a package-wide review of what a missing SE should
  do (error vs NA), since some callers may rely on the error.
- **Update 2026-12-04 (Claude, unified API):** the 14 public `compute_asymp_confidence_interval` overrides are
  removed with every per-procedure method in the unified plan's Phase 4 (DECISION-v1.1.0-TODO-299b), so the
  duplication goes away whatever is ruled here. What is left is the behaviour question, for the private Wald
  implementation behind `compute_ci(procedure = edi_wald())` and `compute_se()`: on a missing, zero or non-finite SE,
  (a′) raise an error, as the `InferenceAsymp` default does today, or (b′) return an NA `edi_result` whose
  `nonestimable_reason` attribute says why (the unified plan §6 already defines that attribute), as the 14 overrides
  do today. Either way, every family should follow the same rule. **Recommendation (Claude, 2026-12-04):** (b′):
  one consistent NA-with-reason result, which suites and simulations can tabulate without `tryCatch`; NEWS entry for
  the classes that errored before.
- **Raised:** 2026-11-27, by the refactor agent for the audit's asymptotic-CI pull-up candidate.

**Ruling.** (b′): on a missing, zero or non-finite SE, every family's Wald path behind `compute_se()` /
`compute_pval()` / `compute_ci()` returns an NA `edi_result` whose `attr(, "nonestimable_reason")` says why (e.g.
"standard error is zero"), instead of erroring. Same rule for every family; NEWS entry for the classes that errored
in 1.0.x. The 14 duplicate `compute_asymp_confidence_interval` overrides go with the per-procedure methods in Phase 4
(DECISION-v1.1.0-TODO-299b). 2026-12-06, owner ("for 272d, do - (b′) Return an NA result with a reason").

**Why.** No reason recorded (Claude's recommendation: suites and simulations tabulate the NA with its reason without
`tryCatch`, and every class behaves the same).

**Rejected.** (a) / (a′) keep erroring on a missing SE; (b) change only the `InferenceAsymp` default in 1.0.x style.

<a id="DECISION-v1.1.0-TODO-272c"></a>
### DECISION-v1.1.0-TODO-272c: Beta / ZOIB regression: pin `InferenceRandCI`'s randomization p-value (like FractionalLogit) instead of `InferenceRand`'s?

- **TODO:** [v1.1.0-TODO-272](release_v1_1_0.md): **Weekly class-architecture audit.**
- **Context:** `InferencePropBetaRegr` and `InferencePropZeroOneInflatedBetaRegr` pin `InferenceRand`'s
  `compute_rand_two_sided_pval`; `InferencePropFractionalLogit` pins `InferenceRandCI`'s and calls it the default for
  migrated classes. `InferenceRandCI`'s version (`R/EDI/R/inference_all_abstract_rand_ci.R:99`) wraps `InferenceRand`'s
  and adds only incidence-specific steps (Zhang exact-test dispatch through `type` / `args_for_type`, an incidence
  nonzero-delta refusal).
- **Evidence (2026-11-27, agent):** for proportion responses the p-values are identical (Beta seed 1 delta 0:
  0.2549 both; seed 7 delta 0.2: 0.8235 both; ZOIB 0.2549 / 0.6863 both, r = 101). The only difference is the
  signature: with the RandCI pin, passing `type` or `args_for_type` on a proportion response stops with "Randomization
  type dispatch is only supported for incidence outcomes"; with the current pin it stops with R's "unused argument".
- **Options:** (a) keep the current pin (no change); (b) switch Beta/ZOIB to the RandCI pin for consistency with
  FractionalLogit (same p-values, clearer error message, one consistent rule for proportion classes).
- **Recommendation (agent):** (b), low risk; it is now a one-line change since the shared overrides constant
  `prop_beta_family_overrides` exists (Beta/ZOIB shared-constants refactor, 2026-11-27).
- **Raised:** 2026-11-27, by the Beta/ZOIB shared-constants refactor agent.
- **Ruling:** handed to v1.1.0-TODO-299, 2026-12-03, owner: "let v1.1.0-TODO-299 update DECISION-v1.1.0-TODO-272c".
  No separate change to the Beta / ZOIB pins now: the unified API (`unified_procedure_api.md`) replaces
  `compute_rand_two_sided_pval()` on every class, so it decides how these classes' randomization p-value is
  wired, and it must give Beta, ZOIB and FractionalLogit the same behaviour (one rule for proportion classes).
- **Why:** the pins disappear with the old methods (DECISION-v1.1.0-TODO-299b), so changing them now is wasted work.
- **Rejected:** (a) and (b) as standalone changes before v1.1.0-TODO-299.
- **Revisit if:** v1.1.0-TODO-299 slips out of v1.1.0; then take (b).

<a id="DECISION-v1.1.0-TODO-272"></a>
### DECISION-v1.1.0-TODO-272: Run the class-architecture paired-override rules in pre-push too, or only in the weekly audit?

- **TODO:** [v1.1.0-TODO-272](release_v1_1_0.md): **Weekly class-architecture audit: inheritance, components, mixins
  and overrides.** Plan: `../new_feature_plans/v1_1_0/class_architecture_audit.md`.
- **Context:** the paired-override check (a class overrides one method of a coupled pair, such as the randomization
  statistic, and inherits the other, such as `compute_bootstrap_worker_estimate`: the 2026-10-12 KK Wilcox bug) is
  deterministic and needs no Claude. Its rules live in `R/package_metadata/audits/class_architecture_rules.yml`. The
  other checks in the plan are improvement suggestions, not gates, and stay weekly either way.
- **Options:** (a) weekly audit only: a new violation is reported within a week as a decision on the audit issue;
  pre-push unchanged. (b) also a testthat structural test in `R/EDI/tests/testthat` that reads the hand-kept pairs
  from the rules file (not the mined ones, which are statistical) and fails on a violation: caught before the push,
  at the cost of one more pre-push file (it would introspect already-constructed generators, likely a few seconds;
  measure in Phase 0). The hook is meant to stay lean.
- **Recommendation (agent):** (a) until Phase 4's first-month review shows whether the hand-kept pairs ever fire; then
  revisit (b).
- **Raised:** 2026-11-26, by the agent that wrote the plan, at the owner's request.
- **Evidence (2026-11-26, agent):** a prototype over the installed EDI found 167 generators; the check itself takes
  0.013 s per rule, and forcing the lazy-loaded generators about 2.5 s (the test file runs in 3.8 s including R
  startup). The one hand-kept pair flagged 4 classes (`InferenceAbstractKKModifiedPoisson`,
  `InferenceIncidKKModifiedPoisson`, `InferenceIncidGCompAbstract`, `InferenceIncidKKGCompAbstract`); all inherit a
  worker hook that calls `compute_bootstrap_worker_estimate_via_compute_treatment_estimate()`, so none is a bug. The
  rule therefore accepts an inherited coupled method that calls the statistic or a listed delegate helper.
- **Ruling:** (b), owner, 2026-11-26: add the paired-override rules to pre-push. Done:
  `R/EDI/tests/testthat/test-class-architecture-paired-overrides.R` reads the hand-kept pairs from
  `R/EDI/tests/testthat/class_architecture_paired_overrides.csv` (one row, the KK Wilcox pair) and fails on a class
  that redefines the statistic while inheriting a coupled method that does not compute it; a fixture test checks the
  rule flags that shape. Passes on the current tree (0 violations). The weekly audit reads the same CSV.
- **Why:** No reason recorded.
- **Rejected:** (a) weekly audit only.
- **Revisit if:** the test's run time grows past a few seconds, or a rule row turns out to need the mined
  (statistical) pairs rather than hand-kept ones.

<a id="DECISION-v1.1.0-TODO-269"></a>
### DECISION-v1.1.0-TODO-269: Calibration planner: turn the slow-unit replicate cap on (threshold, replicates), and from the running campaign or the next?

- **TODO:** [v1.1.0-TODO-269](release_v1_1_0.md): **Calibration study: run the KK CLMM score-statistic randomization
  test (`rand_score`), and an opt-in replicate cap for slow units.**
- **Context:** the default `rand` p-value of the KK CLMM classes still costs many minutes per replicate at n = 1000
  after the v1.1.0-TODO-265 kernel fix (measured numbers in the TODO's Status). `plan_calibration_study.R` now has
  `--slow-unit-cap-secs S --slow-unit-cap-reps R`: a screening unit whose estimated cost exceeds S single-core seconds
  per replicate runs at most R replicates (confirmations never capped; `plan.csv` `rep_cap`; the campaign README names
  the units). It is wired into `calibration-study.yml` as `SLOW_UNIT_CAP_SECS: '0'` (off). The planner runs from
  `main`, so switching it on applies to the running campaign 2026-11-15-e36c7710 at its next wave, not only to the next.
- **Options:**
  - (a) leave it off (status quo). The running campaign keeps its 500 n = 1000 replicates per KK CLMM unit; the next
    campaign's cost depends on the new kernel.
  - (b) on from now, S = 300, R = 300 (the owner's example). Dry run on e36c7710 (real campaign files): 21 units capped,
    all null at n = 1000: 16 KK CLMM, 4 `InferenceCountKKGLMM` (already 500 done), `InferenceIncidCMH` on
    DesignFixedGreedy (379 s per replicate, already 1,000 done). Skips 2,213 replicates still to run (Probit and Cloglog
    at n = 1000 not started, 200 each; Cauchit 71-200; logit 2-24), roughly 600-1,000 core-hours (~10-16 h of the
    campaign's 64 cores). Those cells get 300 replicates (size MC SD 0.0126 vs 0.0097 at 500); units already past 300
    keep their extra replicates in the statistics.
  - (c) on from the next campaign only: keep `SLOW_UNIT_CAP_SECS` 0 until e36c7710 completes, then set it.
  - (d) on, but only for the CAL_PLAN_SLOW_CLASSES (KK GLMM / KK CLMM), so a generic slow unit such as IncidCMH on
    DesignFixedGreedy keeps its full replicates (a small code change).
- **Recommendation (agent):** (b) or (c) with S = 300, R = 300; (d) if the IncidCMH-type side effect is unwanted. The
  bigger lever for the next campaign is `rand_score` itself (seconds per replicate), if its calibration cells support
  making it the default per DECISION-v1.1.0-TODO-267's revisit condition.
- **Raised:** 2026-11-24, by the v1.1.0-TODO-269 agent (owner request via the coordinator).
- **Ruling:** (d), owner, 2026-11-24: cap only the classes on the planner's slow list (`CAL_PLAN_SLOW_CLASSES`: `InferenceCountKKGLMM` and the four `InferenceOrdinalKKCLMM*` classes), turned on in the workflow (`SLOW_UNIT_CAP_SECS: '300'`, `SLOW_UNIT_CAP_REPS: '300'`). Done 2026-11-24 (coordinator): new planner flag `--slow-unit-cap-scope slow_classes|all` (default `slow_classes`); test `test-calibration-slow-unit-replicate-cap.R` (44 pass). Takes effect on the running campaign from its first wave after a push.
- **Why:** No reason recorded.
- **Rejected:** (a) leave it off; (b) cap every unit over the threshold (it would also cap e.g. `InferenceIncidCMH` on FixedGreedy); (c) next campaign only.
- **Revisit if:** a capped cell's size or power is too uncertain at 300 replicates (Monte Carlo SD 0.0126 at size 0.05).

<a id="DECISION-v1.1.0-TODO-268"></a>
### DECISION-v1.1.0-TODO-268: Turn on the sequential-MC early stop for the standalone randomization p-value (p-values change), and for which classes?

- **TODO:** [v1.1.0-TODO-268](release_v1_1_0.md): **`InferenceOrdinalKKCLMM` randomization test: fewer redraws at
  large n.**
- **Context:** `compute_two_sided_pval_with_sequential_mc()` (`inference_all_abstract_rand.R`) already stops drawing once
  the 99% Clopper-Pearson band of the running p-value excludes the threshold. Only the randomization CI search turns it on
  (`normalize_randomization_ci_search_control()`: batch `max(25, ceil(2 sqrt(r)))` = 45, at least 100 draws, conf 0.99,
  enabled for `r >= 200`). A standalone `compute_rand_two_sided_pval()` leaves `private$randomization_mc_control` NULL
  and always uses all r = 501 redraws; there is no public argument to turn it on. It works for the KK CLMM classes
  unchanged (checked, below).
- **Evidence (2026-11-23, agent):** under the null the rule's behavior does not depend on the statistic (ranks are
  uniform), so it was simulated with iid draws, r = 501, CI-search defaults, threshold 0.05: mean 172 of 501 draws (34%;
  2.9x fewer), size 0.0536 both ways, reject/accept decision differs in 1 of 20,000 replicates; conf 0.999: 182 draws,
  0 of 20,000. Under alternatives with 32 / 51 / 80% power: 51 / 58 / 59% of the draws, 0 of 5,000 decisions differ.
  The returned p-value is the prefix's (SD of the change 0.06 under the null, 0.02-0.04 under alternatives), so every
  p-value away from alpha changes. On the real class (`InferenceOrdinalKKCLMM`, SeqOneByOneKK14, n = 200, 3 null data
  sets): 114 / 98 / 135 s -> 25 / 27 / 37 s; p 0.60 / 0.58 / 0.64 -> 0.71 / 0.44 / 0.53.
- **Options:** (a) keep the default (all r draws); add a public opt-in (e.g. `mc_control =` on
  `compute_rand_two_sided_pval()`, or an `InferenceSuite` setting) and let the calibration harness use it for the slow
  classes; (b) turn it on by default for every class's standalone p-value when r >= 200 (release-rule default change,
  NEWS; every rand p-value away from alpha moves); (c) on by default only for classes whose redraw refits a model (a
  registry flag), so cheap classes keep exact full-r p-values; (d) leave as is.
- **Recommendation (agent):** (a) now, (c) if the owner wants the calibration study to stay on the default path. The
  saving (about 3x at the null, 1.7x under power) is smaller than DECISION-v1.1.0-TODO-267's and stacks with the
  v1.1.0-TODO-265 retry and kernel fix ([DECISION-v1.1.0-TODO-265a](COMPLETED_DECISIONS.md#DECISION-v1.1.0-TODO-265a)).
- **Raised:** 2026-11-23, by the v1.1.0-TODO-265..268 agent.
- **Ruling:** (b), 2026-12-03, owner: "early stop applies to every statistic". The sequential-MC early stop is on by
  default for every class's standalone randomization p-value when r >= 200 (the CI-search settings: batch
  max(25, ceil(2 sqrt(r))), at least 100 draws, 99% Clopper-Pearson band, threshold alpha), whatever the statistic:
  the default refit statistic, the studentized one (v1.1.0-TODO-289) and the score one (v1.1.0-TODO-300). A documented
  exception to the 1.x reproduce-the-prior-release rule: every randomization p-value away from alpha changes (NEWS).
- **Why:** "early stop applies to every statistic" (owner). One stopping rule for every statistic, so the p-value of a
  cheap statistic (score) and of a refit statistic follow the same procedure. Read as option (b) by Claude (the
  owner's words name every statistic, not only the refit ones); correct here if (a) with an opt-in for every
  statistic was meant.
- **Rejected:** (a) opt-in only (the agent's recommendation); (c) on by default only for classes that refit per
  redraw; (d) leave as is.
- **Revisit if:** a class's size or decision agreement measured with the stop on departs from the full-r run (the
  2026-11-23 simulation: size 0.0536 both ways, 1 of 20,000 decisions differ), or a user needs the full-r p-value;
  then add a public switch to turn it off (the spec of v1.1.0-TODO-299 carries it).

<a id="DECISION-v1.1.0-TODO-267b"></a>
### DECISION-v1.1.0-TODO-267b: What randomization CI, if any, should the KK CLMM classes offer, and on which null?

- **TODO:** [v1.1.0-TODO-267](release_v1_1_0.md): **`InferenceOrdinalKKCLMM` randomization test: a statistic that does
  not need a full refit per redraw.**
- **Context:** the owner left open (2026-11-24) whether the new `type = "score"` statistic should also drive a
  randomization CI. What exists today (checked in the code, 2026-11-24):
  1. **No CLMM randomization CI.** `compute_rand_confidence_interval()` stops for all four KK CLMM classes ("not
     implemented for ordinal model-coefficient estimands"; they are in `EDI_ORDINAL_MODEL_COEFFICIENT_INFERENCE_CLASSES`).
  2. **The default p-value at delta != 0 is on the wrong scale.** `shift_randomization_responses()` imposes the ordinal
     sharp null as an additive shift of the treated subjects' integer levels (`y + delta`), and the CLMM refit then
     takes `sort(unique(y))` as its levels: at delta = 0.5 the levels 1..4 become 1, 1.5, 2, ..., 4.5 (8 levels). That
     tests "treated labels moved by delta", not "latent log-odds coefficient = delta", so inverting it would not give a
     CI for the CLMM estimand. It is inconsistent, but nothing calls it at delta != 0 for these classes.
  3. **No sharp null exists for a latent-coefficient hypothesis.** beta_T = delta does not determine a subject's
     ordinal outcome under the other arm, so neither statistic gives an exact randomization CI on the log-odds scale.
- **Options:**
  - (a) keep refusing the randomization CI (status quo). The Wald, bootstrap and jackknife CIs remain.
  - (b) a model-based score CI: at each delta, fit the CLMM once with beta_T fixed at delta (an offset), and compute
    each redraw's score from the redraw's offset (the posterior weights depend on w through delta * w, so it is one
    O(n x 20) pass per redraw, no refit). Cheap, but approximate: a conditional/permutation score test, not an exact
    randomization test.
  - (c) define an ordinal sharp-null scale first (an integer level shift with clamping, or a distributional shift),
    then invert either statistic on it. This is a new estimand, not the CLMM coefficient.
  - (d) also refuse `delta != 0` in the default randomization p-value for these classes (fixes item 2).
- **Cost per interval (estimates):** a refit-statistic randomization CI cost 9-24 full r = 501 p-values on
  `InferenceCountNegBin` (n = 200, 3 data sets, measured). For the default CLMM statistic, after v1.1.0-TODO-265, that is
  155-258 s per p-value at n = 200, so 25 min to 1.7 h per interval, and 560-1,170 s at n = 1000, so 1.5-8 h. For (b):
  per delta one null fit (about 0.1-0.3 s at n = 200, 0.6-1.2 s at n = 1000) plus about 1 ms / 5 ms per redraw, so
  about 0.6 s / 3.5 s per p-value. A search evaluates roughly 20-50 deltas, so about 15-40 s per interval at n = 200
  and 1-3 min at n = 1000.
- **Code state:** the score p-value's private function takes `delta` (it refuses nonzero values today), so a CI search
  can pass `type` through to it once a null is chosen; no CI guard was added.
- **Recommendation (agent):** (a) + (d) now. Take (b) only if an approximate model-based interval is wanted, labeled as
  such.
- **Raised:** 2026-11-24, by the v1.1.0-TODO-265..268 agent (owner request via the coordinator).
- **Ruling:** (a) + (d), owner, 2026-11-24: the KK CLMM classes keep refusing the randomization CI, and their default randomization p-value now also refuses `delta != 0` (done 2026-11-24, coordinator: guard in `InferenceAbstractKKOrdinalCLMM$compute_rand_two_sided_pval()`, test in `test-ordinal-kk-clmm-score-statistic-randomization-pval.R`, roxygen / Rd `delta` doc, NEWS).
- **Why:** No reason recorded.
- **Rejected (for now):** (b) a model-based score CI and (c) an ordinal sharp-null scale; both are recorded as routes in `new_feature_plans/v1_1_0/ordinal_model_coefficient_randomization_confidence_intervals.md` (owner request, 2026-11-24), unscheduled.
- **Revisit if:** v1.1.0-TODO-17j (ordinal model-coefficient randomization CIs) is taken up.

<a id="DECISION-v1.1.0-TODO-267"></a>
### DECISION-v1.1.0-TODO-267: Ship the score-at-the-null-fit randomization statistic for the KK CLMM classes: as an option, as the default, or not?

- **TODO:** [v1.1.0-TODO-267](release_v1_1_0.md): **`InferenceOrdinalKKCLMM` randomization test: a statistic that does
  not need a full refit per redraw.**
- **Context:** the current statistic refits the CLMM on every redraw (0.25 s at n = 200, 1-6 s at n = 1000). A
  randomization test is exact for any statistic, so a cheaper one keeps the size; only power and the p-values change.
  Prototype (scratch, not in the package): fit the null CLMM once (treatment coefficient fixed at 0 with the kernel's
  `fixed_idx`); r_i = posterior mean, over unit i's pair random intercept (the same 20-node Gauss-Hermite rule), of
  d log p(y_i | eta) / d eta; statistic T(w) = sum_i w_i r_i, the score for beta_T. Each redraw is one dot product
  (`crossprod(w_mat, r)`). Checked: kernel neg-loglik = R neg-loglik at the null fit (237.509), numeric derivative =
  analytic score (-2.059287).
- **Evidence (2026-11-23, agent):** cost of one p-value with r = 501: 0.05 s at n = 50 vs 31 s now (~600x); 0.17 s vs
  ~120 s at n = 200; 0.55-0.87 s vs ~2,000-2,900 s at n = 1000. Null size at alpha = 0.05 (calibration DGP, null):
  SeqOneByOneKK14 n = 50 0.050 (300 reps), n = 200 0.037 (300), n = 1000 0.070 (400; MC SD 0.011);
  FixedBinaryMatch n = 200 0.067 (300), n = 1000 0.065 (200); Cauchit KK14 n = 200 0.037 (300). On three n = 1000 data
  sets where the score test rejected, the current statistic also rejected or nearly (p = 0.059 / 0.020 / 0.020), so the
  n = 1000 excess is shared, not the score's. Agreement with the current statistic on the same data (KK14, n = 50, 40
  null reps): cor(p) = 0.997, max |dp| = 0.06; on one n = 200 data set the two p-values were identical (0.583). Power
  at the power50 effect (KK14, n = 50, 60 reps, same data): 0.43 (score) vs 0.37 (current).
- **Options:** (a) add it as an opt-in statistic (e.g. `rand_statistic = "score"`) for the four KK CLMM links, default
  unchanged; (b) make it the default randomization statistic for these classes (results change; NEWS; release rule);
  (c) also use it for the randomization CI (each bisection step becomes cheap; the CI then inverts a score test, not the
  estimate's test, and the delta-shift needs the null fit refit at each delta); (d) do not ship.
- **Recommendation (agent):** (a), then (b) if a full calibration run shows no power loss. It is the only option that
  makes the n = 1000 p-value cost seconds instead of minutes.
- **Raised:** 2026-11-23, by the v1.1.0-TODO-265..268 agent.
- **Ruling:** (a) ship as an opt-in statistic, default unchanged, owner, 2026-11-24. Interface (coordinator, owner agreed): the existing `type` argument of `compute_rand_two_sided_pval()`, `type = "score"`, as `type = "Zhang"` is for the incidence classes; offered on the four KK CLMM link classes only.
- **Why:** No reason recorded.
- **Rejected:** (b) make it the default (revisit after a full calibration run shows no power loss); (d) do not ship. (c), using it for the randomization CI, was not ruled on (the owner asked about it on 2026-11-24; see the TODO).
- **Revisit if:** a calibration run of `type = "score"` shows size and power at least as good as the refit statistic, then consider (b).

<a id="DECISION-v1.1.0-TODO-266"></a>
### DECISION-v1.1.0-TODO-266: Confirm ruling out the observed-fit warm start for CLMM randomization redraws (same optimum, slower)

- **TODO:** [v1.1.0-TODO-266](release_v1_1_0.md): **`InferenceOrdinalKKCLMM` randomization test: start each redraw's
  refit from the observed-data fit.**
- **Context:** each redraw already starts from its own data, not cold: `shared_rcpp()` starts from the fixed-effects
  cumulative-link MLE on the redraw's assignment (`clmm_warm_start()`, ~2 ms), and the kernel adds log-sigma starts
  -1, 0, 1, -8. Nothing chains (v1.0.6-TODO-25 holds).
- **Evidence (2026-11-23, agent):** observed-fit start vs current start, same redraws, max log-likelihood compared:
  default DGP (sigma at the lower boundary) KK14 / FixedBinaryMatch n = 200, 100 redraws each: |d nll| <= 9.4e-11,
  none worse or better by 1e-6, time 38.2 vs 29.7 s and 25.0 vs 20.7 s; n = 1000, 20 each: |d nll| <= 2.0e-10, 24.2 vs
  23.4 s and 28.0 vs 27.3 s; Cauchit KK14 n = 200, 100: |d nll| <= 9.1e-11, 35.4 vs 29.5 s. Interior sigma (model
  `~ x1`, log sigma median -0.67, 25% at the boundary) KK14 n = 200, 100: |d nll| <= 5.5e-11, 11.2 vs 9.1 s; n = 1000,
  20: |d nll| <= 4.7e-11, 7.0 vs 5.9 s. No ZIP-style trap, but no speed-up either: the redraw's own fixed-effects MLE is a
  closer start than the observed fit, and the share of redraws needing the Newton retry barely moves (n = 1000: 8 vs
  8 of 20 on KK14, 8 vs 11 on FixedBinaryMatch).
- **Options:** (a) rule it out (no code change); (b) adopt it anyway (no benefit seen).
- **Recommendation (agent):** (a).
- **Raised:** 2026-11-23, by the v1.1.0-TODO-265..268 agent.
- **Ruling:** (a) ruled out, owner, 2026-11-24.
- **Why:** No reason recorded.
- **Rejected:** (b) adopting the observed-fit warm start (same maxima, 3-25% slower).
- **Revisit if:** a later kernel change makes redraw fits sensitive to their start.

<a id="DECISION-v1.1.0-TODO-265a"></a>
### DECISION-v1.1.0-TODO-265a: CLMM Newton retry: drop its four extra log-sigma starts (2.5x-5x faster at n = 1000), make it conditional, or do the plan TODO-5 KKT port?

- **TODO:** [v1.1.0-TODO-265](release_v1_1_0.md): **`InferenceOrdinalKKCLMM` randomization test: find why its cost
  grows faster than n.**
- **Context:** the super-linear growth is `clmm_accept_fit()`'s Newton retry (DECISION-v1.0.5-TODO-31b (iii)(a)). The
  L-BFGS fit's gradient norm is a sum over n; at n = 1000 it exceeds the absolute 1e-4 acceptance in 35-65% of
  redraws (n = 200, logit: 0 of 261; Cauchit: 4 of 100), and each retry calls `fast_ordinal_clmm_cpp(optimization_alg = "newton_raphson")`, which
  reruns the kernel's full multistart: Newton from the L-BFGS point plus log sigma = -1, 0, 1, -8, each with numerical
  Hessians. The retry is 6-9 s against 1.0-1.4 s for the L-BFGS fit: 70-73% of all redraw time at n = 1000. Its
  tolerance is not the cost (retry at eps_g 1e-12 / 1e-10 / 1e-8 / 1e-6: median 8.3 / 8.5 / 8.0 / 7.1 s).
- **Evidence (2026-11-23, agent; scratch copy of `fast_ordinal_clmm.cpp` via `sourceCpp`, no relink):** Newton retry
  single start (from the L-BFGS point) vs the 5 starts, on every retry seen: default DGP n = 1000 KK14 12 retries /
  FixedBinaryMatch 9: 101.6 -> 6.8 s and 60.3 -> 2.9 s, |d b_T| <= 2.2e-11, |d nll| <= 1.4e-12, all with gradient
  <= 4.3e-6; interior sigma (`~ x1`) n = 1000 2 retries: |d b_T| <= 2.0e-11. End to end (same seeds, r = 20, both with
  the scratch kernel): n = 1000 KK14 71.3 -> 24.6 s (2.9x), FixedBinaryMatch 61.2 -> 25.0 s (2.45x), Cauchit KK14
  73.3 -> 13.8 s (5.3x); n = 200 1.0x-1.2x; identical p-values and estimates. The 18 related test files pass with it
  (782 expectations) **except one**: `test-ordinal-kk-clmm-stationary-fit-kkt.R:73`. There the L-BFGS is loosened to
  eps_g = 1e-2 and stops at the sigma -> 0 boundary (log sigma -5, gradient 5e-3); single-start Newton stays on that
  flat boundary and passes the 1e-4 gradient test (1.4e-5) with nll 78.07708, while one of the extra starts reaches the
  interior MLE (log sigma -1.27, nll 78.07100, b_T 0.3562 vs 0.3479). So the extra starts are a real guard when the
  L-BFGS winner is a poor boundary point; at the shipped eps_g = 1e-12 no such case was seen.
- **Options:** (a) the kernel runs the extra log-sigma starts only for L-BFGS (one condition in
  `run_fast_ordinal_clmm`; patch below), and the test's loosened case is changed to expect the boundary point or is
  dropped; (b) R-side conditional: keep the 5-start retry when the L-BFGS winner is at the boundary with a large
  gradient (e.g. log sigma <= -4.5 and gradient > 1e-3, which covers the test case), single start otherwise (needs a
  kernel flag, so an `RcppExports` change); (c) make the acceptance scale-aware (e.g. the kernel's own Newton-decrement
  verdict, which these L-BFGS fits already pass), so the retry rarely fires; b_T moves by <= 1.1e-6 (L-BFGS vs
  Newton point) and some draws now NA would get a value; (d) no change here; do
  `bug_fix_plans/v1_0_5/clmm_sigma_collapse_false_convergence.md` TODO-5 (port the sibling's polish + projected-gradient
  KKT test into the kernel), which removes the R retry altogether; (e) leave as is.
- **Recommendation (agent):** (b) for v1.1.0, and (d) as the lasting fix.
- **Ruling:** (b) as the interim retry fix, then (d); 2026-11-23, owner (via the coordinator). Implemented the same day:
  `fast_ordinal_clmm_cpp(variance_multistart =)` (new kernel argument, `RcppExports` edited by hand; the owner must
  rebuild), the retry keeps the multistart only for a boundary fit (log sigma <= -4.5) with gradient norm > 1e-3, and
  the kernel's polish + projected-gradient KKT test (plan TODO-5). See v1.1.0-TODO-265's status notes for the
  measurements.
- **Why:** No reason recorded beyond the recommendation.
- **Rejected:** (a) unconditional single-start retry (breaks the boundary guard); (c) scale-aware acceptance; (e) no
  change.
- **Raised:** 2026-11-23, by the v1.1.0-TODO-265..268 agent.


<a id="DECISION-v1.1.0-TODO-265b"></a>
### DECISION-v1.1.0-TODO-265b: Accept that degenerate n = 50 CLMM redraws that used to be `NA` now return values (some rand p-values move)?

- **TODO:** [v1.1.0-TODO-265](release_v1_1_0.md): **`InferenceOrdinalKKCLMM` randomization test: find why its cost
  grows faster than n.**
- **Context:** the kernel KKT polish (DECISION-v1.1.0-TODO-265a (d)) was required to keep results within the D2
  numerical-equivalence rule. On 1,600 before/after fits it does for estimates, SEs and Wald p-values (<= 1.6e-5), and
  randomization p-values are identical at n = 200 and 1000. At n = 50 they are not: 5 of 80 logit/Cauchit
  randomization p-values (r = 101) changed, by up to 0.039.
- **The cases** (calibration DGP, null, n = 50; scratch `nacount.R` / `equiv.R`): 14 of 16,160 redraws went from `NA`
  to a value, never the reverse: Cauchit KK14 `~ .` rep 5 (6 redraws), rep 7 (2), rep 14 (3); Cauchit FixedBinaryMatch
  `~ .` rep 6 (1), rep 19 (1); logit KK14 `~ .` rep 7 (1). Before, the kernel stopped with gradient norm 0.09-0.9 and
  the Newton retry failed (`kk_clmm_rcpp_not_stationary`); now the polish reaches a stationary point with a lower nll
  (e.g. 54.139 -> 54.091), at log sigma 3.6-4.8 (sigma 35-120) and treatment -61 to +24: degenerate near-separated
  fits. Plus one tie flip (Cauchit FixedBinaryMatch `~ 1` rep 1: redraws within ~1e-6 of the observed statistic), and
  one `~ 1` logit KK14 rep 16 redraw that moved 0.034 at the same nll (a flat ridge at log sigma ~4; both versions
  needed the retry).
- **Options:** (a) accept: these redraws now have a well-defined (if extreme) maximum-likelihood value, and the
  randomization distribution keeps them, as it keeps every other finite redraw (NEWS says so); (b) treat a fit at an
  implausible sigma (e.g. log sigma > 3) or |treatment| above a cap as nonestimable, restoring the old `NA`s (a new
  rule; would also hit observed fits); (c) revert the KKT polish and keep only the retry fix (b) (1.9x-4.7x at
  n = 1000 instead of 2.5x-4.3x plus the faster single fits; results bit-identical in the checks).
- **Recommendation (agent):** (a). The `NA` was an optimizer failure, not a modeling rule; with it the p-value
  silently dropped those redraws.
- **Raised:** 2026-11-24, by the v1.1.0-TODO-265..268 agent.
- **Ruling:** (a) accept, owner, 2026-11-24.
- **Why:** No reason recorded.
- **Rejected:** (b) a nonestimability rule for implausible sigma / treatment (a new rule that would also hit observed fits); (c) reverting the kernel KKT polish.
- **Revisit if:** the degenerate large-sigma redraws are shown to distort size or power of the randomization test at small n.

<a id="DECISION-v1.1.0-TODO-218a"></a>
### DECISION-v1.1.0-TODO-218a: `InferenceCountPoisson` `~1` oversized on blocking designs: accept the stratified within-block jackknife fix?

- **TODO:** [v1.1.0-TODO-218](release_v1_1_0.md): **`InferenceCountPoisson` `~1`: every model-based test oversized on the blocking designs (FixedBlocking, SeqOneByOneSPBR, SeqOneByOneRandomBlockSize); cause unknown.**
- **Question:** The agent found a code bug: every model-based test of this class reports max(model p, jackknife p), and the leave-one-stratum jackknife with few strata is anti-conservative; the fix uses the stratified delete-1 jackknife. Done when the cells pass or the behaviour is documented with an owner ruling.
- **Options on the table:** (a) accept the fix (a code bug, not an inherent property); (b) rule it inherent and keep the accepted rows.
- **Ruling:** (a) fix accepted; reworked the same day to reuse the shared estimator instead of a private copy, 2026-11-19, owner
- **Why:** No reason recorded.
- **Rejected:** (b) ruling it inherent.

<a id="DECISION-v1.1.0-TODO-217"></a>
### DECISION-v1.1.0-TODO-217: `InferenceCountZeroInflatedNegBin` likelihood tests oversized at n = 50: a code bug or inherent?

- **TODO:** [v1.1.0-TODO-217](release_v1_1_0.md): **`InferenceCountZeroInflatedNegBin`: Wald / score / LR / gradient oversized at n = 50.**
- **Question:** Part (a): 215 flags at n = 50 on all 19 designs (size and 1 - coverage 0.134-0.230); none at n = 200 or 1000 except one `~1` score cell. Done when the cells pass, or the owner rules it inherent and the rows stay with a reason.
- **Options on the table:** (a) fix (document a minimum n and recommend the Wald with a bootstrap at small n, or a boundary-aware reference distribution); (b) rule it inherent and keep the accepted rows.
- **Ruling:** (b) inherent (small-sample degeneracy at n = 50, not a code bug); the accepted rows (reason starting `v1.1.0-TODO-217`) stay with that reason; documented in the class roxygen and Rd ("Many covariates in small samples": adjust for fewer covariates or prefer the LR test at small n), 2026-11-19, owner
- **Why:** Small-sample degeneracy at n = 50, not a code bug.
- **Rejected:** (a) a code fix.

<a id="DECISION-v1.1.0-TODO-216"></a>
### DECISION-v1.1.0-TODO-216: `InferenceCountZeroInflatedPoisson` `~1` likelihood tests anti-conservative at every n: code bug or inherent?

- **TODO:** [v1.1.0-TODO-216](release_v1_1_0.md): **`InferenceCountZeroInflatedPoisson`: model-based likelihood tests anti-conservative when covariates are omitted (`~1`), at every n.**
- **Question:** Score / gradient / LR with `~1` have size and 1 - coverage 0.134-0.173 at n = 50, 200 and 1000 (98 flags), the same pattern as TODO-174 (Hurdle Poisson); the agent found inherent misspecification, not a code bug.
- **Options on the table:** (a) robust (sandwich-information) score / LR variants shared with TODO-174; (b) document it in the class roxygen and point to ZeroInflatedNegBin or the sandwich Wald, ruling it inherent.
- **Ruling:** (b) inherent (model misspecification), done; the accepted rows (reason starting `v1.1.0-TODO-216`) stay; documented in the class roxygen and Rd ("Omitted covariates": prefer the sandwich Wald, adjust for covariates, or use ZeroInflatedNegBin), mirroring HurdlePoisson, 2026-11-19, owner
- **Why:** Model misspecification (omitted covariates), not a code bug.
- **Rejected:** (a) as a requirement here: the robust variants are optional and go with v1.1.0-TODO-174, which has the same cause.
- **Revisited 2026-12-04 (owner):** [DECISION-v1.1.0-TODO-294d](#DECISION-v1.1.0-TODO-294d) and
  [DECISION-v1.1.0-TODO-174b](#DECISION-v1.1.0-TODO-174b) make ZIP's likelihood tests robust by default; this ruling's
  accepted rows are pruned once that default passes its n = 50 check and the next campaign confirms the `~1` cells.

<a id="DECISION-v1.1.0-TODO-215"></a>
### DECISION-v1.1.0-TODO-215: ExtendedRobins matched-design anti-conservatism: keep the accepted calibration rows (citing this TODO) for now?

- **TODO:** [v1.1.0-TODO-215](release_v1_1_0.md): **`InferenceIncidExtendedRobins`: owner revisit of the matched-design anti-conservatism (size about 0.15 at every n).**
- **Question:** The allowlist-hygiene audit (PR #19, 2026-11-17) removed the 24 `calibration_study_accepted.csv` rows citing the closed v1.0.5-TODO-168, so later campaigns would flag these cells again.
- **Options on the table:** (a) keep the rows, citing this TODO; (b) let the cells flag again.
- **Ruling:** (a) the rows stay for now and cite this TODO; the owner will look into the behaviour later, 2026-11-17, owner
- **Why:** No reason recorded (interim ruling pending the owner's revisit).
- **Rejected:** (b) letting the cells flag.
- **Revisit if:** the owner looks into the behaviour (this TODO).

<a id="DECISION-v1.1.0-TODO-200c"></a>
### DECISION-v1.1.0-TODO-200c: Should the legacy IVWC KK conditional-logit class also move off glm.fit?

- **TODO:** [v1.1.0-TODO-200](release_v1_1_0.md): **Clogit reservoir logit: native kernel instead of glm.fit**
- **Question:** The OneLik class had moved to the native logistic kernel; the legacy
  `InferenceIncidKKCondLogitGLMMIVWC` shared the same glm.fit path and had been left on it to keep its numbers fixed.
- **Options on the table:** (a) move IVWC to the native kernel too; (b) leave the legacy class on glm.fit (Claude's
  recommendation, since IVWC is legacy).
- **Ruling:** (a), 2026-12-14, owner ("IVWC should move off glm.fit").
- **Why:** No reason recorded beyond the instruction.
- **Rejected:** (b) leaving it on glm.fit.
- **Consequence:** glm.fit and the per-class solver switch are deleted from
  `inference_incidence_KK_cond_logit_glmm_abstract.R`. IVWC results move by at most 3.4e-7 (estimate) and 1e-8
  (p-value) on 32 fixtures, with the same nonestimable fixtures; the 32 related test files pass (the 3 errors also
  occur on the old path).
- **Raised:** 2026-12-14, by Claude (v1.1.0-TODO-200 agent's report).

<a id="DECISION-v1.1.0-TODO-194a"></a>
### DECISION-v1.1.0-TODO-194a: Cloud comprehensive study: what gates the path audits at a release?

- **TODO:** [v1.1.0-TODO-194](release_v1_1_0.md): **Run `comprehensive_tests.R` in the cloud after each calibration campaign.**
- **Question:** Which regeneration satisfies the path-audit release gate.
- **Options on the table:** Not recorded beyond the ruling.
- **Ruling:** a complete cloud campaign or a complete local regeneration at the release commit, whichever finishes first, 2026-11-13, owner
- **Why:** No reason recorded.

<a id="DECISION-v1.1.0-TODO-194b"></a>
### DECISION-v1.1.0-TODO-194b: Cloud comprehensive study: how many reps?

- **TODO:** [v1.1.0-TODO-194](release_v1_1_0.md): **Run `comprehensive_tests.R` in the cloud after each calibration campaign.**
- **Question:** Replicate count of the cloud comprehensive campaign.
- **Options on the table:** Not recorded beyond the ruling.
- **Ruling:** 50 reps, 2026-11-13, owner
- **Why:** So coverage can still be assessed from the comprehensive results.

<a id="DECISION-v1.1.0-TODO-184"></a>
### DECISION-v1.1.0-TODO-184: Weibull log-gamma frailty OneLik `~1` score rows: harness misspecification (inherent) or a defect?

- **TODO:** [v1.1.0-TODO-184](release_v1_1_0.md): **`InferenceSurvivalGLMMWeibullFrailtyLoggammaOneLik`: Weibull frailty (log-gamma) OneLik: Wald oversized at n = 50.**
- **Question:** An earlier 2026-11-07 investigation called `~.` n = 50 small-sample and `~1` honest harness misspecification (BinaryMatch pairs on covariates `~1` omits); the `~1` part needed an owner ruling.
- **Options on the table:** (a) inherent misspecification, rows stay; (b) a defect to fix.
- **Ruling:** (a) the 4 `~1` rows (n = 50 / 200) are inherent misspecification, not a defect; they stay, and their reason says so, 2026-11-12, owner
- **Why:** No reason recorded beyond the investigation (BinaryMatch pairs on covariates that `~1` omits).
- **Rejected:** (b) treating them as a defect.

<a id="DECISION-v1.1.0-TODO-174b"></a>
### DECISION-v1.1.0-TODO-174b: `InferenceCountZeroInflatedPoisson` `~1`: make the robust score / LR / gradient its default too?

- **TODO:** [v1.1.0-TODO-174](release_v1_1_0.md) (the robust tests), reopening
  [DECISION-v1.1.0-TODO-216](COMPLETED_DECISIONS.md#DECISION-v1.1.0-TODO-216) (ZIP `~1` ruled inherent, documented).
- **Context:** split off on 2026-11-26 when the owner made robust HurdlePoisson's default
  ([DECISION-v1.1.0-TODO-174](COMPLETED_DECISIONS.md#DECISION-v1.1.0-TODO-174)) and asked to decide ZIP separately.
  ZIP has the same cause (omitted covariates overdisperse the count part) and the same opt-in
  (`set_likelihood_test_variance("robust")`); its default is still `"model"`. 434 confirmed failing campaign tests
  (score / LR / gradient, `~1`, all n) carry accepted rows citing v1.1.0-TODO-216.
  On 2026-12-01 the triage of the finished campaign added 465 more rows citing v1.1.0-TODO-216 for the same `~1`
  tests at the power effects (coverage of the true estimand 0.75-0.85, n = 50 and 200); option (a) prunes them too.
- **Evidence (2026-11-25, v1.1.0-TODO-174 agent):** ZIP on its own DGP, `~1`: model 0.150-0.168, robust 0.042-0.048
  (n = 200, 1000); `~.` n >= 200: robust 0.038-0.050; robust CI coverage 0.95-0.98. Caveat: ZIP at n = 50 `~.` gives
  NA robust p-values in about 40% of reps (the known degenerate small-sample cell, model size 0.13 there).
- **Options:**
  - (a) Make `"robust"` ZIP's default (override the private field in `inference_count_zero_inflated.R`, NEWS
    entry). Every ZIP score / LR / gradient result changes; DECISION-v1.1.0-TODO-216's rows are pruned after the next
    campaign; the n = 50 `~.` NA share needs a look first (fall back to model-based, or warn).
  - (b) Keep `"model"` the default with the documented opt-in; DECISION-v1.1.0-TODO-216 stands.
- **Recommendation (agent, 2026-11-25):** (a), for consistency with HurdlePoisson, after checking the n = 50 `~.` NAs.
- **Update 2026-12-04 (Claude, unified API):** `set_likelihood_test_variance()` is removed in v1.1.0; the opt-in is
  now per call, `edi_asymp(variance = "model" | "robust")` (DECISION-v1.1.0-TODO-299k). The question becomes what
  `edi_asymp(variance = "auto")` resolves to on ZIP: (a) `"robust"` (as on HurdlePoisson), recorded in the class's
  registry `"auto"` rule; (b) `"model"`. The options, evidence and recommendation above are otherwise unchanged; under
  (a) a user still gets the old numbers with `edi_asymp(variance = "model")`.
- **Raised:** 2026-11-26, split from DECISION-v1.1.0-TODO-174 at the owner's request.
- **Ruling:** (a), 2026-12-04, owner, through the package-wide rule of
  [DECISION-v1.1.0-TODO-294d](#DECISION-v1.1.0-TODO-294d) ("do the recommendation": robust by default wherever the
  class can compute it). ZIP's `edi_asymp(variance = "auto")` resolves to `"robust"` once its n = 50 check passes
  (the `~.` NA share: fall back to model-based with a recorded reason, or warn); `edi_asymp(variance = "model")` gives
  the old numbers.
- **Why:** omitted covariates, observed or not, are the normal case; consistent with HurdlePoisson
  (DECISION-v1.1.0-TODO-174).
- **Rejected:** (b) keep `"model"` the default.
- **Revisit if:** the n = 50 check shows the robust tests oversized or mostly NA on ZIP.


<a id="DECISION-v1.1.0-TODO-174"></a>
### DECISION-v1.1.0-TODO-174: HurdlePoisson `~1`: make the robust score / LR / gradient the default, keep them opt-in, or rule it inherent?

- **TODO:** [v1.1.0-TODO-174](release_v1_1_0.md): **`InferenceCountHurdlePoisson`: Hurdle Poisson: model-based
  likelihood tests anti-conservative when covariates are omitted.**
- **Question:** the robust (sandwich) score / LR / gradient tests exist as an opt-in; make them HurdlePoisson's
  default, keep them opt-in, or rule `~1` inherent?
- **Context:** with `~1` the omitted covariates overdisperse the zero-truncated Poisson count part, so the
  model-based information is about half the sandwich one and score / LR / gradient have size about 0.17 at every n
  (500 confirmed failing tests in campaign 2026-11-15-e36c7710). The sibling ZIP case was ruled inherent
  ([DECISION-v1.1.0-TODO-216](COMPLETED_DECISIONS.md#DECISION-v1.1.0-TODO-216)) with robust variants left optional
  for this TODO. They now exist as an opt-in, `set_likelihood_test_variance("robust")` on `InferenceAsympLik`,
  supported by HurdlePoisson and ZIP only; the default stays `"model"`, so no result has changed.
- **Evidence (2026-11-25, agent; full table in the TODO):** DesignFixedBernoulli, campaign DGP, 500-1000 reps per
  cell. `~1`: model 0.152-0.176, robust 0.044-0.060 at n = 50, 200, 1000 and prob_T 0.5 / 0.2. `~.`: model
  0.045-0.062, robust 0.048-0.060. The robust p-value matches an independent base-R computation to 1e-5. ZIP on its
  own DGP: `~1` 0.150-0.168 -> 0.042-0.048, `~.` (n >= 200) 0.038-0.050. Robust CIs (test inversion) cover
  0.93-0.98. Caveat: at n = 50 the robust LR / gradient statistics are bounded and their CIs fall back to Wald (with
  a warning) in 30-39% of HurdlePoisson `~1` reps (11-14% `~.`; the robust score CI in 0.5-1.5%); none at n >= 200. Not
  run: the balancing / matched designs (expect them conservative there, like the sandwich Wald), and HurdleNegBin /
  ZINB (no score-contribution formula; they model the overdispersion anyway).
- **Ruling:** (a) for HurdlePoisson: `"robust"` is its default (private field `likelihood_test_variance =
  "robust"` in `inference_count_hurdle.R`, NEWS "Changes that alter results"), 2026-11-26, owner. ZIP is decided
  separately: [DECISION-v1.1.0-TODO-174b](#DECISION-v1.1.0-TODO-174b). The 500 accepted
  campaign rows (reason `v1.1 TODO-174`) are pruned after the next campaign shows the `~1` cells pass.
- **Why:** No reason recorded beyond the agent's recommendation the owner accepted: the model-based tests are wrong
  whenever a prognostic covariate is omitted, the robust ones cost almost nothing when the model is right, and the
  class's Wald test already uses the sandwich.
- **Rejected:** (b) keep opt-in (results stay wrong by default under `~1`); (c) rule inherent and revert.
- **Revisit if:** the next campaign shows the robust tests conservative or under-powered on the covariate-balancing
  or matched designs, or the n = 50 Wald fallbacks of the robust LR / gradient intervals become a problem.
- **Options that were on the table:**
  - (a) Make `"robust"` the default for HurdlePoisson (and, separately, ZIP). The `~1` calibration cells pass and
    their accepted rows (reason `v1.1 TODO-174`, and `v1.1.0-TODO-216` for ZIP) can be pruned after a re-run; every
    score / LR / gradient p-value and CI of these classes changes (NEWS entry), slightly with `~.`, by a factor
    about 2 in the statistic with `~1`; the tests lose a little power when the model is right (ratio near 1 at
    n >= 200; at n = 50 `~.` the HC1 factor makes them a bit more conservative), each test costs one extra n x p
    crossproduct, and at n = 50 many robust LR / gradient CIs would be Wald fallbacks (the score CI almost never). ZIP's default would reopen the DECISION-v1.1.0-TODO-216 ruling.
  - (b) Keep `"model"` the default and document the opt-in (done in the class roxygen). Results unchanged; the
    accepted rows stay with a reason saying robust variants are available and the model-based failure is inherent
    misspecification. The calibration harness could also run the robust variants as extra procedures.
  - (c) Rule it inherent and remove the opt-in (revert the code). Not recommended: it works and is cheap.
- **Raised:** 2026-11-25, by the v1.1.0-TODO-174 agent; ruled 2026-11-26.

<a id="DECISION-v1.1.0-TODO-163"></a>
### DECISION-v1.1.0-TODO-163: KK StratCox `~.` small-sample attenuation in v1.0.5: keep grading against the harness truth, or exclude the arm?

- **TODO:** [v1.1.0-TODO-163](release_v1_1_0.md): **`InferenceSurvivalKKStratCoxPHOneLik` on `~.`: small-sample attenuation, anti-conservative tests, and an unvalidated coverage truth.**
- **Question:** The harness truth matches pairs on the full X and caps only the Cox formula; R7 capped X before matching, so it validated a different estimand. What to do with the `~.` arm for 1.0.5?
- **Options on the table:** (a) keep grading it against the harness truth and document a known limitation; (b) exclude the arm via `COVERAGE_TRUTH_UNAVAILABLE_REAL_COVARIATES`.
- **Ruling:** (a) the `~.` arm stays graded against the harness truth and is documented as a known limitation in NEWS; the arm-level exclusion exists but is empty, 2026-10-31, owner
- **Why:** No reason recorded. Expect low-coverage audit findings for this arm until this TODO lands.
- **Rejected:** (b) excluding the arm.

<a id="DECISION-v1.1.0-TODO-158"></a>
### DECISION-v1.1.0-TODO-158: Observational designs: rename the three fixed classes with a `Fixed` prefix?

- **TODO:** [v1.1.0-TODO-158](release_v1_1_0.md): **Split `ObservationalDesign` into `FixedObservationalDesign` and `SeqOneByOneObservationalDesign`.**
- **Question:** Splitting the observational family into fixed and sequential halves: what happens to the three existing classes' names?
- **Options on the table:** (a) all three get the `Fixed` prefix and stay fixed designs (old names as deprecated aliases); (b) keep the current names.
- **Ruling:** (a) `ObservationalDesign` -> `FixedObservationalDesign`, `ObservationalDesignBlocks` -> `FixedObservationalDesignBlocks`, `ObservationalDesignMatching` -> `FixedObservationalDesignMatching`; each old name stays a deprecated alias for one release (warn once, same class object), 2026-10-25, owner
- **Why:** No reason recorded.
- **Rejected:** (b) keeping the unprefixed names.

<a id="DECISION-v1.1.0-TODO-61"></a>
### DECISION-v1.1.0-TODO-61: Cox ties: make Efron the default, with `ties = "breslow"` available?

- **TODO:** [v1.1.0-TODO-61](release_v1_1_0.md): **Cox `ties`: Efron becomes the default, `ties = "breslow"` exposed**
- **Question:** The Cox kernel is Breslow-only today.
- **Options on the table:** (a) Efron default, Breslow available; (b) keep Breslow.
- **Ruling:** (a) Efron is the default and `ties = "breslow"` stays available (not yet implemented), 2026-10-19, owner
- **Why:** Matches `survival::coxph`; more accurate under heavy ties; few users yet, so the default change is cheap now.
- **Rejected:** (b) Breslow default.

<a id="DECISION-v1.1.0-TODO-48"></a>
### DECISION-v1.1.0-TODO-48: Cross-platform reproducibility D1: portable build by default, or tuned by default?

- **TODO:** [v1.1.0-TODO-48](release_v1_1_0.md): **Cross-platform reproducibility guarantee**
- **Question:** Plan `cross_platform_reproducibility.md` Decision D1: which build every install gets by default.
- **Options on the table:** (a) portable by default everywhere (GitHub source, CRAN, r-universe, CI), tuned build opt-in via `EDI_PORTABLE=0`; (b) a tuned / native build by default.
- **Ruling:** (a) portable build by default for every install, with `EDI_PORTABLE=0` as the opt-in tuned build (implemented in the source tree), 2026-10-14, owner
- **Why:** No reason recorded in the release file; see the plan's D1 section (the float "tolerance" level still covers opt-in native builds, which CI's `native` leg measures).
- **Rejected:** (b) tuned by default.

<a id="DECISION-v1.1.0-TODO-17w"></a>
### DECISION-v1.1.0-TODO-17w: How to guard the Brent CI inverter against warm-start-fooled bounds?

- **TODO:** [v1.1.0-TODO-17w](release_v1_1_0.md): **Brent's method for the score / gradient / Bartlett-LR CI inverters**
- **Question:** Brent's larger, non-local steps can feed a bad warm start to the null refit on fragile likelihoods.
  On the ZINB gradient-CI fixture (`test-asymp-ci-and-pval-defined-for-every-supported-testing-type.R`) Brent returned
  -0.7173, where a fresh refit gives p = 0.040. The true root, which bisection found, is -0.6967.
- **Options on the table:** (a) accept it, since bisection is not immune either; (b) keep bisection for the
  zero-inflated / hurdle classes; (c) re-check each final bound with one cold-start refit (about one extra refit per
  bound) (the implementing agent's and Claude's recommendation).
- **Ruling:** (c). 2026-12-14, owner ("Re-check the final bound with one cold-start refit").
- **Why:** the owner's words; cheapest general fix.
- **Rejected:** (a), (b).
- **Raised:** 2026-12-14, by the v1.1.0-TODO-17w agent.

<a id="DECISION-v1.1.0-TODO-15c"></a>
### DECISION-v1.1.0-TODO-15c: `dead` -> `uncensored` rename: R layer only, or R, C++ and Python, with or without a compat alias?

- **TODO:** [v1.1.0-TODO-15c](release_v1_1_0.md): **`dead` → `uncensored` rename**
- **Question:** Scoping of renaming the survival event / censoring indicator `dead` to `uncensored` (~576 R occurrences, `src/*.cpp`/`*.h`, Python binding).
- **Options on the table:** (a) R layer only; (b) full rename in R, C++ and the Python binding; with or without a `spec$dead` backward-compat alias.
- **Ruling:** (b) full rename: R, C++ and Python binding identifiers / args / columns all renamed; no `spec$dead` backward-compat alias (a hard break). The item later moved to `release_v1_4_0.md → TODO-2`; the decision is unchanged, only its release slot, 2026-08-19, owner (user decision)
- **Why:** The package is still pre-1.0.0-frozen public API territory for this field.
- **Rejected:** (a) R-layer-only; a compat alias.

<a id="DECISION-v1.1.0-TODO-5i"></a>
### DECISION-v1.1.0-TODO-5i: Under the unified API, where does Firth live: an `estimate_type` value, a model specification chosen at construction, or a new per-call fitting argument?

- **TODO:** [v1.1.0-TODO-5](release_v1_1_0.md) (corrections track; `../new_feature_plans/v1_1_0/expanded_estimate_report.md`
  TODO-5, done 2026-12-02: "keep Firth off the `estimate_type` axis"), and `../new_feature_plans/v1_4_0/firth_penalties_report.md`
  (the Firth implementation, `release_v1_1_0.md` TODO-5 step 4).
- **Context:** `expanded_estimate_report.md` TODO-5 kept Firth off the `estimate_type` axis because Firth changes the
  estimating equation (score + penalty = 0), so a stored, per-mode-cached switch on a live object would never refit
  and could return a wrong answer silently; `compute_typed_estimate("firth")` errors today, pinned by a test. The
  unified API (DECISION-v1.1.0-TODO-5h (d), `unified_procedure_api.md` §3) lists a later `"firth"` estimate type, and
  DECISION-v1.1.0-TODO-299c made `estimate_type = "auto"` always `"raw"` with Firth opt-in. The original objection
  was about stored state, which the unified API removes: `estimate_type` is now per call and the memo key includes
  it, so a Firth refit would be cached under its own key. A second problem remains: Firth also changes the
  likelihood tests (penalized LR and profile-penalized CIs, Heinze & Schemper 2002), while the unified plan says the
  likelihood tests ignore `estimate_type` (the 5a rule).
- **Options:**
  - (a) `estimate_type = "firth"`, per call. The verbs already carry the argument; the Firth refit is memoized. The
    5a rule gets an exception: `edi_asymp()` reads `estimate_type` when it is `"firth"` and runs the penalized tests,
    and `edi_wald()` uses the penalized fit's information. Reverses `expanded_estimate_report.md` TODO-5 (its test
    pin changes). Mixing calls is easy (a raw Wald CI next to a Firth LR CI on the same object).
  - (b) A model specification chosen at construction (e.g. `penalty = "firth"` on the likelihood classes that
    compose a Firth component), like the formula or the class: the whole object is a Firth fit and every procedure
    reads the penalized likelihood. Keeps TODO-5 as done. Needs a ruling that a construction-time model choice is not
    a "stored setting" in the sense of DECISION-v1.1.0-TODO-299b (it fixes the model, not the procedure). Comparing
    Firth with the raw fit takes two objects.
  - (c) A fourth per-call axis on every verb (e.g. `fit = "ml" | "firth"`), read by every family (Wald, likelihood
    tests, bootstrap and randomization statistics). Keeps TODO-5 and stays per call, but widens the verb signature
    and the memo key, and the registry needs per-family support for the new axis.
- **Recommendation (Claude, 2026-12-04):** (b). Firth is a different model fit, not a correction of the ML estimate,
  so it belongs with the model choice; it keeps every procedure consistent with one likelihood, needs no exception
  to the 5a rule, and leaves the verb signature alone. If (b), `unified_procedure_api.md` §3 drops `"firth"` from the
  `estimate_type` list.
- **Update 2026-12-06 (owner):** a fourth route Claude raised in chat, separate Firth classes (e.g.
  `InferencePropFirthLogRegr`, one per GLM family composing Firth), is ruled out: "too unwieldy, rule it out".
  Still to choose among (a), (b), (c).
- **Update 2026-12-06 (Claude, at the owner's question "do we have other plans for other types of fit besides
  Firth? then a fit argument dimension is warranted"):** the plans hold two more alternative fits of the same kind
  (a different estimating equation on the same likelihood): median bias reduction (adjusted score, Kenne Pagui et al.
  2017; `../new_feature_plans/v1_4_0/median_bias_correction_likelihood_paths_report.md`) and L1 / L2 / elastic-net
  penalties with tuning parameters and a penalty mask (`../new_feature_plans/v1_4_0/l1_l2_penalties_all_likelihood_paths_report.md`).
  A Bayesian fit (`../new_feature_plans/v3_0_0/bayesian_stan_primary_analysis_report.md`, priors on `$new()`) is
  further off and has its own procedures (credible intervals, Bayes factors). Not fits: Cox-Snell /
  Cordeiro-McCullagh (post-hoc corrections of the ML estimate, i.e. `estimate_type` values), modified profile
  likelihood (a test-statistic adjustment, i.e. a likelihood test type). With three penalized / adjusted-score fits
  planned, option (c) would take a spec object rather than a string, like the procedures: `fit = edi_ml()` (default),
  `edi_firth()`, `edi_median_br()`, `edi_ridge(lambda = )`, each declaring per family which procedures it supports
  (e.g. lasso refuses classical Wald / LR inference). **Recommendation (Claude) revised to (c)** with spec objects.
- **Raised:** 2026-12-04, by Claude at the owner's request (conflict flagged by the plan-update agent between
  `expanded_estimate_report.md` TODO-5 and `unified_procedure_api.md` §3).

**Ruling.** (c), with `fit` taking a spec object: every verb gains a per-call `fit` argument, default `edi_ml()`
(plain maximum likelihood); `edi_firth()` is the first alternative, with `edi_median_br()` and `edi_ridge(lambda = )` /
L1 / elastic-net specs to follow from their v1.4.0 plans. The fit enters the memo key; each fit spec declares in the
registry which classes and procedures support it and the rest refuse (e.g. lasso refuses classical Wald / LR). The
likelihood tests read `fit` (penalized LR / profile-penalized CIs under Firth), so the 5a rule (they ignore
`estimate_type`) stands, and `expanded_estimate_report.md` TODO-5 (Firth off the `estimate_type` axis) stays done.
`unified_procedure_api.md` §3 and the §5 defaults table updated. 2026-12-06, owner ("rule 5i as (c), with fit taking
a spec object").

**Why.** Owner: other fits besides Firth are planned, so "a new argument dimension (fit) is warranted" (in answer to
"do we have other future plans to implement other types of fit besides Firth?").

**Rejected.** (a) `estimate_type = "firth"` (needs exceptions to 5a, 5e, 5f); (b) a construction-time model choice
(comparing fits takes two objects); separate Firth classes ("too unwieldy").

<a id="DECISION-v1.1.0-TODO-5h"></a>
### DECISION-v1.1.0-TODO-5h: Public API for default and specific procedures: keep the split, add per-call arguments that default to the stored state, or also deprecate the named methods?

- **TODO:** [v1.1.0-TODO-5](release_v1_1_0.md) (the `estimate_type` switch, [DECISION-v1.1.0-TODO-5a](#DECISION-v1.1.0-TODO-5a)
  (a′)) and [v1.1.0-TODO-298](release_v1_1_0.md) part 2 (`get_summary()`'s treatment row following the switches).
- **Context:** estimation, p-values and CIs each have a default method driven by stored state and a family of
  specific methods. `testing_type` (`set_testing_type()`, values wald, score, gradient, lik_ratio and the Bartlett
  variants) picks what `compute_asymp_two_sided_pval()` / `compute_asymp_confidence_interval()` run; the named methods
  (`compute_score_two_sided_pval()`, `compute_lik_ratio_*`, …) ignore it. `estimate_type` (raw, param_bootstrap,
  jackknife_bc) drives `compute_estimate()` and the bootstrap / randomization statistic; LR / score / gradient stay raw.
  The resampling families take their own per-call `type` arguments (bootstrap CI percentile / basic / studentized / BCa
  / …, randomization NULL or "Zhang", subsampling, jackknife `unit`, …). So a user meets three mechanisms: stored
  switches, per-call `type`, and method names. Packages with many options (emmeans `update()` / `emm_options()` with
  per-call overrides, sandwich `vcovHC(type=)`, boot `boot.ci(type=)`) mostly use stored defaults that any call can
  override by argument.
- **Options:**
  - (a) **Keep the split as is.** Stored switches drive the default methods; named methods are the explicit route.
    `get_summary()` (v1.1.0-TODO-298 part 2) reads the stored switches. No API change.
  - (b) **Emmeans pattern.** Add optional `testing_type`, `estimate_type` (and, where it applies,
    `information_preference`) arguments to `compute_estimate()`, `compute_asymp_two_sided_pval()`,
    `compute_asymp_confidence_interval()` and `get_summary()`, each defaulting to the stored value; a per-call value
    does not change the state. The named methods stay as thin wrappers. Every typed estimate / test cache key already
    carries the type, so caching is unaffected.
  - (c) **(b) plus deprecation** of the named asymptotic methods (score / gradient / LR / Bartlett) over a release,
    leaving one entry point per quantity.
  - (d) **Unified four-verb API** (added 2026-12-04, owner request): `compute_estimate()`, `compute_se()`,
    `compute_pval()`, `compute_ci()` (plus `get_summary()`) take `estimand`, `estimate_type` and a procedure spec object per family
    (`edi_wald()`, `edi_asymp()`, `edi_bootstrap()`, `edi_randomization()`, `edi_exact()`, `edi_jackknife()`, …) as
    arguments; every argument has a deterministic smart default (`"auto"` resolved from class,
    design and data, recorded on the result); caches are keyed on the resolved spec so they cannot change answers; all
    stored switches and per-procedure methods go (removed in v1.1.0 with no deprecation period, v1.1.0-TODO-299, [DECISION-v1.1.0-TODO-299b](#DECISION-v1.1.0-TODO-299b)).
    Revises [DECISION-v1.1.0-TODO-5a](#DECISION-v1.1.0-TODO-5a) (a′) and
    [DECISION-v1.1.0-TODO-5b](#DECISION-v1.1.0-TODO-5b) (b). Full design and its seven open
    questions (now eight): `../new_feature_plans/v1_1_0/unified_procedure_api.md`.
- **Consequences:** (b) touches every class's default-method signatures (the Rd and the contracts lists follow); the
  per-call value must be validated against the same registry lookup the constructor and setters use. (c) breaks user
  code after the deprecation window and shrinks the Rd.
- **Recommendation (Claude, 2026-12-03):** (b); (c) only if the named methods turn out to be little used.
- **Recommendation update (Claude, 2026-12-04):** (d), with spec objects, memoization keyed on the resolved spec and smart defaults stamped on each result. The owner moved the plan to v1.1.0 the same day, with the old methods removed in v1.1.0 (no deprecation period), so (b) is no longer needed as an interim step.
- **Raised:** 2026-12-03, by Claude, in the API-organization discussion with the owner; filed at the owner's request.
- **Ruling:** (d) unified four-verb API, 2026-12-04, owner: "v1.1.0-TODO-5h rule d". Built as v1.1.0-TODO-299 per
  `../new_feature_plans/v1_1_0/unified_procedure_api.md`: `compute_estimate()` / `compute_se()` / `compute_pval()` /
  `compute_ci()` plus `get_summary()`, each taking `estimand`, `estimate_type` and a procedure spec with smart
  `"auto"` defaults recorded on the result; argument checks come only from the registry (§4c); caches keyed on the
  resolved spec; the old per-procedure methods and the `testing_type` / `information_preference` / `estimate_type` /
  `estimand` setters removed in v1.1.0 with defunct stubs
  ([DECISION-v1.1.0-TODO-299b](#DECISION-v1.1.0-TODO-299b)); one-sided p-values per
  [DECISION-v1.1.0-TODO-299a](#DECISION-v1.1.0-TODO-299a).
- **Why:** owner, in the discussion: "use only compute_estimate, compute_se, compute_two_sided_pval, compute_ci ...
  so everything is unambiguous all the time", with smart defaults for every argument; and "We shouldn't wait until
  v2.0.0. It's already unwieldy".
- **Rejected:** (a) keep the split; (b) per-call arguments defaulting to stored state; (c) (b) plus deprecating the
  named asymptotic methods. Also rejected in the discussion: no caching at all (CI-by-inversion and p-value / CI
  agreement need memoization; replaced by caching keyed on the resolved spec) and requiring every argument with no
  defaults (replaced by deterministic smart defaults stamped on each result).
- **Revises:** [DECISION-v1.1.0-TODO-5a](#DECISION-v1.1.0-TODO-5a) (a′) (the stored `estimate_type` switch and its
  constructor argument become a per-call argument) and [DECISION-v1.1.0-TODO-5b](#DECISION-v1.1.0-TODO-5b) (b)
  (`compute_estimate()` takes `estimate_type` per call); closes
  [DECISION-v1.1.0-TODO-5c](#DECISION-v1.1.0-TODO-5c).
- **Still open under it:** DECISION-v1.1.0-TODO-299c to -299h (the plan's smart-default and result-type questions)
  and DECISION-v1.1.0-TODO-5d to -5g (estimate-type behaviour per procedure), in `PENDING_DECISIONS.md`.
- **Revisit if:** the registry-driven validation (§4c) cannot express a class's argument rules without per-class code.

<a id="DECISION-v1.1.0-TODO-5g"></a>
### DECISION-v1.1.0-TODO-5g: Under a non-raw `estimate_type`, keep refusing the procedures that do not read the type yet, or extend each?

- **TODO:** [v1.1.0-TODO-5](release_v1_1_0.md) (`expanded_estimate_report.md` TODO-2), the stateful switch of
  [DECISION-v1.1.0-TODO-5a](#DECISION-v1.1.0-TODO-5a) (a′) with `compute_estimate()` following it
  ([DECISION-v1.1.0-TODO-5b](#DECISION-v1.1.0-TODO-5b) (b)).
- **Context:** as built 2026-12-03, a non-raw type is honoured by `compute_estimate()`, the generic nonparametric
  bootstrap (`"percentile"` / `"basic"` CIs, `"percentile"` / `"symmetric"` p-values) and the generic randomization
  p-value and CI; the likelihood-ratio / score / gradient tests are independent of it (owner ruling); Wald is refused
  (DECISION-v1.1.0-TODO-5f). Every other public procedure starts with `edi_estimate_type_gate(..., "other", ...)` and
  refuses with `edi_estimate_type_procedure_unsupported`: the Bayesian, m-out-of-n, studentized / bootstrap-t / BCa /
  calibrated / smoothed bootstraps, subsampling, the bootstrap randomization test, the jackknife SE and jackknife-Wald,
  exact tests, the parametric-bootstrap CI / p-value, and every class's own override of `compute_bootstrap_*` /
  `compute_rand_*` (92 gate lines in 94 files). Each of these computes its statistic its own way (replicate SEs, a
  jackknife of the raw estimate for the BCa acceleration, weighted refits, closed-form kernels), so running it under a
  corrected type would silently resample the raw estimate.
- **Options:**
  - (a) **Keep refusing (as built)** until a type that does not resample exists (`"cox_snell"`,
    `bias_correction_cox_snell.md`); then extend procedures one at a time, each with a test that its statistic is the
    typed estimate.
  - (b) **Extend now** to the procedures whose statistic is only the replicate estimate (m-out-of-n, subsampling,
    Bayesian bootstrap), through the same worker hook the plain bootstrap uses; keep refusing the SE- and
    jackknife-based ones.
  - (c) **Fall back to raw with a warning** instead of refusing.
- **Evidence (2026-12-03, Claude):** today's only supported non-raw types (`"param_bootstrap"`, `"jackknife_bc"`) are
  refused on every resampling path anyway (DECISION-v1.1.0-TODO-5e), so no user-visible procedure is lost now; the
  refusals are pinned with a mocked non-resampling type in
  `test-estimate-type-switch-drives-estimate-and-resampling.R`.
- **Recommendation (Claude, 2026-12-03):** (a); (c) is the silent-raw behaviour the switch exists to prevent.
- **Raised:** 2026-12-03, by Claude (v1.1.0-TODO-5 stateful-switch agent).
- **Ruling:** (a), 2026-12-04, owner: "do your recommendations" (Claude's recommendation): keep refusing the procedures that do not read the estimate type yet; extend them one at a time once a non-resampling type (`"cox_snell"`) exists, each with a test that its statistic is the typed estimate. Under DECISION-v1.1.0-TODO-5h (d) the type is a per-call argument; the refusal is a registry class-support entry (unified_procedure_api.md §4c).
- **Why:** No reason recorded beyond accepting the recommendation.
- **Rejected:** (b) extend now; (c) fall back to raw with a warning.
- **Revisit if:** a non-resampling estimate type ships (then extend per procedure).

<a id="DECISION-v1.1.0-TODO-5f"></a>
### DECISION-v1.1.0-TODO-5f: Wald under a non-raw `estimate_type`: refuse, allow with the raw SE and a warning, or allow with a resampling SE?

- **TODO:** [v1.1.0-TODO-5](release_v1_1_0.md), the switch of
  [DECISION-v1.1.0-TODO-5a](#DECISION-v1.1.0-TODO-5a) (a′).
- **Context:** Wald centres on the estimate; no estimate type supplies its own standard error yet (the vocabulary's
  `supplies_se` is FALSE for `"param_bootstrap"` and `"jackknife_bc"`). As built 2026-12-03, every Wald entry point
  (`compute_asymp_*()` under `testing_type = "wald"` or on classes without a testing type, and `compute_wald_*()`;
  190 gate lines) refuses with `edi_estimate_type_wald_unsupported`. The non-Wald testing types (score, gradient, LR,
  every Bartlett variant) are independent of the estimate type by owner ruling (2026-12-03 addendum to 5a) and are
  not affected. `run_all_inference()` rows under a non-raw type show the corrected estimate with `se = NA` and the
  Wald CI / p-value as refused, with the reason in `message`.
- **Options:**
  - (a) **Refuse (as built)** until a type supplies its own SE (Cox-Snell has an analytic one: the same Fisher
    information; `bias_correction_cox_snell.md`).
  - (b) **Allow, centred on the corrected estimate with the raw model SE**, warning that the SE is the uncorrected
    fit's. First-order valid for O(1/n) corrections, but the interval is no longer the one the test inverts.
  - (c) **Allow with a resampling SE** (jackknife or bootstrap SE of the corrected estimate): nests resampling, so it
    inherits DECISION-v1.1.0-TODO-5e's cost question.
- **Evidence (2026-12-03, Claude):** `test-estimate-type-switch-drives-estimate-and-resampling.R` pins the refusal
  (mocked type on OLS; `"jackknife_bc"` on logistic regression) and that score / gradient / LR /
  `lik_ratio_bartlett_approx` p-values and CIs are identical to the raw object's.
- **Recommendation (Claude, 2026-12-03):** (a) now; let each new type declare `supplies_se` when it has one.
- **Raised:** 2026-12-03, by Claude (v1.1.0-TODO-5 stateful-switch agent).
- **Ruling:** (a), 2026-12-04, owner: "do your recommendations" (Claude's recommendation): refuse Wald under a non-raw estimate type until the type supplies its own SE; each type declares `supplies_se` in the registry when it has one (Cox–Snell: the same Fisher-information SE).
- **Why:** No reason recorded beyond accepting the recommendation.
- **Rejected:** (b) the raw SE with a warning; (c) a resampling SE.
- **Revisit if:** a type with an analytic SE ships (it declares `supplies_se`).

<a id="DECISION-v1.1.0-TODO-5e"></a>
### DECISION-v1.1.0-TODO-5e: Nested resampling: refuse `"jackknife_bc"` / `"param_bootstrap"` on the bootstrap and randomization paths, warn and allow, or allow under a fit budget?

- **TODO:** [v1.1.0-TODO-5](release_v1_1_0.md), the switch of
  [DECISION-v1.1.0-TODO-5a](#DECISION-v1.1.0-TODO-5a) (a′) ("Watch" note there).
- **Context:** under a non-raw type the bootstrap and randomization replicates use the replicate's estimate for that
  type. For `"jackknife_bc"` that is a full delete-1 jackknife per replicate (about B x n fits: 501 x 200 = 100,200 at
  the defaults), for `"param_bootstrap"` a full parametric bootstrap per replicate (about B x B: 501 x 199 = 99,699).
  As built 2026-12-03 both are refused at the entry of every bootstrap / randomization procedure with
  `edi_estimate_type_nested_resampling` (a subclass of `edi_estimate_type_procedure_unsupported`), from the
  vocabulary's `nests_resampling` flag, so the refusal comes before any work and not as NA per replicate. The only
  type the resampling paths will usefully take is the planned `"cox_snell"`, which does not resample.
- **Options:**
  - (a) **Refuse (as built).**
  - (b) **Warn and allow:** a classed warning naming the fit count, then run.
  - (c) **Allow under a budget:** run when B x (inner fits) is below a threshold (e.g. 20,000 fits, or a per-call
    `max_nested_fits` argument), refuse above it.
- **Evidence (2026-12-03, Claude):** OLS at n = 40 runs one jackknife in ~0.05 s, so (b) at B = 501 is ~25 s there but
  hours for a GLMM or a KK OneLik class at n = 200. Pinned in
  `test-estimate-type-switch-drives-estimate-and-resampling.R` for both types and all five entry points.
- **Recommendation (Claude, 2026-12-03):** (a); revisit if a user needs a double bootstrap of a corrected estimate.
- **Raised:** 2026-12-03, by Claude (v1.1.0-TODO-5 stateful-switch agent).
- **Ruling:** (a), 2026-12-04, owner: "do your recommendations" (Claude's recommendation): refuse `"jackknife_bc"` / `"param_bootstrap"` on the bootstrap and randomization paths (nested resampling).
- **Why:** No reason recorded beyond accepting the recommendation.
- **Rejected:** (b) warn and allow; (c) allow under a fit budget.
- **Revisit if:** a user needs a double bootstrap of a corrected estimate.

<a id="DECISION-v1.1.0-TODO-5d"></a>
### DECISION-v1.1.0-TODO-5d: Mark the always-`NA` jackknife of NegBin / HurdleNegBin / ZIP / ZINB / HurdlePoisson / DepCensTransform as permanently unsupported?

- **TODO:** [v1.1.0-TODO-5](release_v1_1_0.md) step 1 (`expanded_estimate_report.md` TODO-2), first built for the
  stateless dispatcher of [DECISION-v1.1.0-TODO-5a](#DECISION-v1.1.0-TODO-5a), now the stateful
  switch (a′).
- **Update 2026-12-03 (Claude, stateful-switch rework):** the flag now feeds the inference class registry, which the
  owner made the single source of truth for each class's estimate types: `get_inference_class_estimate_types()`
  (`inference_class_registry.R`) derives `"jackknife_bc"` from the `jackknife` capability minus
  `jackknife_always_nonestimable()`, and the constructor's checkmate gate, `set_estimate_type()` and
  `get_supported_estimate_types()` all read that entry. The trade-off changes for (b) and (c): (b)'s second predicate
  would now be a second registry input; (c) would make the six classes list `"jackknife_bc"`, so
  `set_estimate_type("jackknife_bc")` succeeds and `compute_estimate()` then returns `NA` with the unsupported warning
  (no longer an error from a dispatcher call). (a) still needs nothing else.
- **Context:** `get_supported_estimate_types()` must list `"jackknife_bc"` only where the jackknife estimate exists.
  The `jackknife` capability alone over-reports: six classes compose the Jackknife component but override every
  jackknife method with a stub that warns `edi_unsupported_procedure` and returns `NA` for every dataset
  (`InferenceCountNegBin`, `InferenceCountHurdleNegBin`, the zero-augmented Poisson abstract and so
  `InferenceCountHurdlePoisson` / `InferenceCountZeroInflatedPoisson` / `InferenceCountZeroInflatedNegBin`, and
  `InferenceSurvivalDepCensTransformRegr`). The package already has a per-class flag for exactly this,
  `private$jackknife_always_nonestimable()` (default FALSE, TRUE on the two Wilcoxon classes), which
  `run_all_inference()` reads (`inference_class_jackknife_always_nonestimable()`, `inference_suite.R`) to skip
  building a doomed `"jackknife"` task. The step 1 agent set that flag to TRUE on the four hosts above and the
  dispatcher reads it.
- **Side effect:** `run_all_inference()` no longer builds the `"jackknife"` rows of these six classes. Those rows were
  always `NA` with an "unsupported" reason (`test-suite-unsupported-procedure-message.R` pins one such row for NegBin;
  it calls `run_all_inference_one_class(method = "jackknife")` directly and still passes). `comprehensive_tests.R` does
  not use the filter, so its CSVs keep their rows. The jackknife methods themselves are unchanged.
- **Options:**
  - (a) **Keep it (as built):** one flag means "jackknife permanently unsupported" for the suite and the dispatcher
    alike; the suite stops printing always-`NA` rows, as it already does for the Wilcoxon classes.
  - (b) **Revert the flag on these classes and add a second, dispatcher-only predicate**
    (e.g. `private$supports_jackknife_bc_estimate()`, FALSE on the six): the suite keeps its `NA` rows (they show the
    reason), at the cost of two flags that say the same thing.
  - (c) **Revert and let the dispatcher list `"jackknife_bc"` on these classes**, so
    `compute_typed_estimate("jackknife_bc")` returns `NA` with the unsupported warning instead of erroring.
- **Evidence (2026-12-02, Claude):** before/after runs of the jackknife-refusal reference tests for NegBin, ZIP/hurdle
  and DepCens, the Wilcoxon suite-filter tests, the suite contract tests and
  `test-suite-unsupported-procedure-message.R` pass unchanged; `inference_class_jackknife_always_nonestimable()` is
  now TRUE for all six and still FALSE for `InferenceContinOLS`.
- **Recommendation (Claude, 2026-12-02):** (a). It reuses the flag built for this purpose, and the rows dropped from
  the suite never carried a number.
- **Raised:** 2026-12-02, by Claude (v1.1.0-TODO-5 step 1 agent).
- **Ruling:** (a), 2026-12-04, owner: "do your recommendations" (Claude's recommendation): keep `jackknife_always_nonestimable = TRUE` on NegBin / HurdleNegBin / ZIP / ZINB / HurdlePoisson / DepCensTransform: one flag means the jackknife is permanently unsupported, for the suite, the estimate-type registry and (under DECISION-v1.1.0-TODO-5h (d)) the class-support table.
- **Why:** No reason recorded beyond accepting the recommendation.
- **Rejected:** (b) a second, dispatcher-only predicate; (c) list `"jackknife_bc"` on these classes.
- **Revisit if:** the jackknife on any of these classes is fixed to return finite values.

<a id="DECISION-v1.1.0-TODO-5c"></a>
### DECISION-v1.1.0-TODO-5c: Keep the named `compute_param_bootstrap_*` / `compute_jackknife_*` methods once `estimate_type` exists, or deprecate them?

- **TODO:** [v1.1.0-TODO-5](release_v1_1_0.md) step 1 (**Corrections track, core**), i.e.
  `expanded_estimate_report.md` TODO-4 (open question 2). Only matters if
  [DECISION-v1.1.0-TODO-5a](#DECISION-v1.1.0-TODO-5a) is "go" (ruled 2026-12-02: (b), a stateless dispatcher; revised 2026-12-03 to (a′), a stateful switch).
- **Update 2026-12-03 (Claude):** as built under (a′), `set_estimate_type()` takes no tuning arguments, so
  `compute_estimate()` under `"param_bootstrap"` / `"jackknife_bc"` calls the named method with its defaults
  (`B = 199`, `unit = "auto"`); the named methods remain the only way to pass `B` / `unit`, which argues for (a). The
  2026-12-02 `compute_typed_estimate()` was removed (redundant with `compute_estimate()` after 5b (b)).
- **Context:** the classes already expose each corrected estimate as a named public method:
  `compute_param_bootstrap_estimate()` / `_pval()` / `_confidence_interval()` (`inference_all_abstract_param_boot.R`,
  on in every class whose `supports_lik_ratio_param_bootstrap()` is TRUE) and, since the plan was written, `compute_jackknife_estimate(unit)` /
  `compute_jackknife_bias_estimate(unit)` (`inference_all_abstract_jackknife.R`, overridden in 6 more files).
- **Options:**
  - (a) Keep them as the primary, documented API; the switch (or dispatcher) only forwards to them. No user code
    breaks; each method keeps its own per-argument help (`B`, `unit`, `min_number_usable_samples`, ...).
  - (b) Deprecate them in favour of the switch (warning for one release, then removal). One entry point, but the
    tuning arguments must move to the setter or a `...`, the help loses per-argument docs, and `comprehensive_tests.R`,
    the path audits and the contract lists (`contracts_mixins.R`) all need rewiring.
- **Evidence (2026-12-02, Claude):** the jackknife pair takes a `unit` argument and the parametric bootstrap takes
  `B` / `min_number_usable_samples` / `max_attempts_per_replicate`, so a single string switch cannot carry them without
  extra state. The report's own open question 2 argues for named methods (per-argument roxygen).
- **Recommendation (Claude, 2026-12-02):** (a).
- **Raised:** 2026-12-02, by Claude (v1.1.0-TODO-5 step 1 agent).
- **Ruling:** closed by [DECISION-v1.1.0-TODO-5h](#DECISION-v1.1.0-TODO-5h) (d), 2026-12-04 (owner ruled 5h; Claude
  had noted the same day that 5c closes with it, since (d) removes the named methods). The named
  `compute_param_bootstrap_*` / `compute_jackknife_*` methods are removed in v1.1.0
  ([DECISION-v1.1.0-TODO-299b](#DECISION-v1.1.0-TODO-299b)); their tuning arguments (`B`, `unit`,
  `min_number_usable_samples`, `max_attempts_per_replicate`) move into `edi_param_bootstrap()` /
  `edi_jackknife()` specs, which answers the evidence for (a): the spec carries the tuning arguments a string switch
  could not, with per-argument docs on the spec's Rd page.
- **Why:** consequence of 5h (d); no separate reason recorded.
- **Rejected:** (a) keep them as the primary API; (b) as written (deprecation through a release).

<a id="DECISION-v1.1.0-TODO-5b"></a>
### DECISION-v1.1.0-TODO-5b: Should `compute_estimate()` itself follow `estimate_type`, or stay the raw estimate with a separate typed method?

- **TODO:** [v1.1.0-TODO-5](release_v1_1_0.md) step 1, i.e. `expanded_estimate_report.md` TODO-3 (open question 1).
  Only matters if [DECISION-v1.1.0-TODO-5a](COMPLETED_DECISIONS.md#DECISION-v1.1.0-TODO-5a) is "go" (ruled 2026-12-02: (b), a stateless dispatcher).
- **Options:**
  - (a) `compute_estimate()` always returns the raw estimate; the corrected estimate comes from a new method
    (working name `compute_typed_estimate(estimate_type = ...)`, or the named methods of DECISION-v1.1.0-TODO-5c).
    No existing result changes.
  - (b) `compute_estimate()` returns whichever `estimate_type` was set. Every caller's result then depends on earlier
    state, and the Wald / bootstrap / randomization intervals would need to decide whether to centre on it.
- **Evidence (2026-12-02, Claude):** `compute_estimate(` is called at 417 places in 124 files of `R/EDI/R`, including
  `inference_suite.R` and `simulations_framework.R`. The corrected estimates are built *from* it: the jackknife takes
  `theta_hat` from `self$compute_estimate(estimate_only = TRUE)` (`inference_all_abstract_jackknife.R`), so under (b)
  `"jackknife_bc"` would call itself unless every such call is rerouted to a private raw estimate. The report leans
  against (b).
- **Recommendation (Claude, 2026-12-02):** (a).
- **Raised:** 2026-12-02, by Claude (v1.1.0-TODO-5 step 1 agent).
- **Ruling:** (b) `compute_estimate()` returns the estimate for the current `estimate_type`, as set in the constructor
  or later by `set_estimate_type()`. 2026-12-03, owner.
- **Why:** owner: "compute_estimate should use the state of estimate_type as initialized or set later."
- **Rejected:** (a) `compute_estimate()` always raw, with the corrected estimate from a separate typed method
  (Claude's 2026-12-02 recommendation).
- **Consequence:** internal callers that need the raw estimate (the jackknife's theta_hat, the parametric-bootstrap
  correction, anything that builds a corrected estimate from the raw one) must call a private raw-estimate method, or
  `"jackknife_bc"` recurses; with `"raw"` (the default) every result is unchanged.
- **Revised 2026-12-04 (owner):** superseded by [DECISION-v1.1.0-TODO-5h](#DECISION-v1.1.0-TODO-5h) (d): `estimate_type` becomes a per-call argument of the four verbs (default `"auto"`); the stored switch, its setter / getter and the constructor argument are removed in v1.1.0 (v1.1.0-TODO-299).

<a id="DECISION-v1.1.0-TODO-5a"></a>
### DECISION-v1.1.0-TODO-5a: Implement `estimate_type` at all, and as a stateful switch or a stateless dispatcher?

- **TODO:** [v1.1.0-TODO-5](release_v1_1_0.md) step 1 (`expanded_estimate_report.md` TODO-2..5). This is step 1 of
  [DECISION-v1.1.0-TODO-1](PENDING_DECISIONS.md#DECISION-v1.1.0-TODO-1) (`expanded_estimate_report.md` TODO-1, "decide whether to
  implement this at all") split out on its own, so the corrections track can start without the whole Phase 0 sitting.
- **Context:** the plan says not to start TODO-2..5 until its TODO-1 is decided; it is not, so the step 1 agent wrote
  no code. The report proposes an `estimate_type` field copied from `testing_type`: `set_estimate_type()` /
  `get_estimate_type()`, `get_supported_estimate_types()`, an `estimate_type_key()` cache key, values `"raw"`,
  `"param_bootstrap"`, later `"cox_snell"` / `"jackknife_bc"`, Firth excluded (a different fit, not a post-fit
  transform; plan TODO-5). Its point is to fix the API shape before `bias_correction_cox_snell.md` (its TODO-4 waits on
  this) and `cordeiro_mccullagh_bias_correction_report.md` (its TODO-2 proposes `compute_bias_corrected_estimate()`)
  add more methods.
- **Evidence (2026-12-02, Claude):**
  - What the plan feared already happened once: the jackknife bias-corrected estimate shipped as named methods
    (`compute_jackknife_estimate(unit)`, `compute_jackknife_bias_estimate(unit)`), so there are now two such families.
  - Both families take tuning arguments (`B`, ...; `unit`), which a one-string stateful switch does not carry.
  - The `estimand` axis that `marginal_estimand_report.md` TODO-3 landed uses `"conditional"`,
    `"marginal_mean_diff"`, `"marginal_ratio"` (`inference_all_abstract_marginal_estimand.R`); none of the proposed
    `estimate_type` values collide with it.
  - Firth is not implemented anywhere yet (only comments mention it), so excluding it costs nothing now.
- **Options:**
  - (a) **Stateful switch as the report proposes**: setter/getter, supported-values query, cache key; per-type
    arguments stored by the setter (`set_estimate_type("jackknife_bc", unit = "auto")`). Mirrors `testing_type`;
    adds mutable state and a cache-key layer to every corrected-estimate path.
  - (b) **Stateless dispatcher (Claude's variant)**: `get_supported_estimate_types()` (capability-driven: `"raw"`
    always, `"param_bootstrap"` when `supports_param_bootstrap_estimate()`, `"jackknife_bc"` when the jackknife is
    supported, `"cox_snell"` later) plus `compute_typed_estimate(estimate_type = "raw", ...)` that forwards `...` to the
    named method. No object state, no new cache key; gives the Suite, path audits and simulation framework one loop over
    estimate types; new corrections add a named method plus one value.
  - (c) **No `estimate_type`**: each correction keeps adding named methods (`compute_cox_snell_estimate()`,
    `compute_bias_corrected_estimate()`), no introspection. Then `expanded_estimate_report.md` closes as "not pursued"
    and the Cox-Snell / Cordeiro-McCullagh plans pick their own names.
- **Recommendation (Claude, 2026-12-02):** (b). It keeps what the report wanted (one vocabulary, a supported-values
  query, Firth off the axis) without the state and cache-key cost that only pays off when the switch drives
  `compute_estimate()`, which DECISION-v1.1.0-TODO-5b recommends against. If (a) is chosen instead, 5b and 5c still
  apply. Whatever the ruling, the value names (`"raw"`, `"param_bootstrap"`, `"jackknife_bc"`, `"cox_snell"`) also need
  confirming.
- **Raised:** 2026-12-02, by Claude (v1.1.0-TODO-5 step 1 agent).
- **Ruling:** (b) stateless dispatcher: `get_supported_estimate_types()` reports what the class can do (e.g.
  `c("raw", "param_bootstrap", "jackknife_bc")`); `compute_typed_estimate("jackknife_bc", unit = "auto")` forwards to the
  existing named method; no stored state, no new cache key; a new correction adds one named method plus one value.
  2026-12-02, owner.
- **Why:** No reason recorded (owner chose Claude's recommendation).
- **Rejected:** (a) stateful switch mirroring `testing_type`; (c) no `estimate_type` at all.
- **Revised ruling:** 2026-12-03, owner: (a′) a stateful switch, `set_estimate_type()` / `get_estimate_type()`, plus
  `get_supported_estimate_types()`, read by the resampling hooks (bootstrap worker estimate, randomization statistic) so
  bootstrap and randomization intervals can be built on a corrected estimate; the cached results carry the type in
  their key. Also an optional `estimate_type` argument on the `Inference` root constructor, "to emphasize the fact
  that this is a critical decision": the root rejects every illegal value by calling `set_estimate_type()`, and
  daughter classes gate their specific types with checkmate.
- **Addendum 2026-12-03, owner: the registry is the single source of truth** for which estimate types a class
  supports. Each class declares its types in its `define_inference_class()` registry entry; `get_supported_estimate_types()`
  reads the registry; `set_estimate_type()` and each daughter constructor's checkmate gate call the registry rather than a
  hand-written list, so they cannot disagree.
- **Addendum 2026-12-03, owner: the likelihood-ratio, score and gradient tests and their intervals stay raw** under any
  `estimate_type` (they never use the point estimate); they are not refused, and the docs say so.
- **Why revised:** owner: "the bootstrap and randomization intervals cannot make use of the other typed estimates if
  there's no way to change the type in the class." The 2026-12-02 dispatcher (b) passes the type to one method only,
  so the resampling paths always used the raw estimate.
- **Rejected at revision:** (b) the stateless dispatcher as built 2026-12-02; (b′) stateless, with an `estimate_type`
  argument threaded through every bootstrap / randomization interval and p-value method (more invasive: ~16 interval
  definitions plus p-value methods plus the worker and statistic hooks).
- **Watch:** jackknife and parametric-bootstrap types nest resampling (about B×n and B×B fits) on the resampling paths;
  refuse or warn there. `compute_estimate()` follows the switch: [DECISION-v1.1.0-TODO-5b](#DECISION-v1.1.0-TODO-5b) (b), 2026-12-03.
- **Still open:** the value names (`"raw"`, `"param_bootstrap"`, `"jackknife_bc"`, `"cox_snell"`) were used in the
  ruling as given; [DECISION-v1.1.0-TODO-5b](#DECISION-v1.1.0-TODO-5b) and
  [DECISION-v1.1.0-TODO-5c](#DECISION-v1.1.0-TODO-5c) were pending then (both since ruled).
- **Revised 2026-12-04 (owner):** superseded by [DECISION-v1.1.0-TODO-5h](#DECISION-v1.1.0-TODO-5h) (d): `estimate_type` becomes a per-call argument of the four verbs (default `"auto"`); the stored switch, its setter / getter and the constructor argument are removed in v1.1.0 (v1.1.0-TODO-299).

<a id="DECISION-v1.1.0-TODO-3c"></a>
### DECISION-v1.1.0-TODO-3c: Which classes adopt `SolverDiagnostics` first?

- **TODO:** [v1.1.0-TODO-3](release_v1_1_0.md): **Diagnostics chain** (`optimizer_diagnostics_report.md → TODO-3`, the `SolverDiagnostics` component)
- **Question:** Which inference classes compose the new component in its first step.
- **Options on the table:** (a) the two KK conditional-logit classes that already shared the classifier
  (`InferenceOrdinalKKCondAdjCatLogitRegr`, `InferenceIncidKKCondLogitOneLik`), stereotype logit keeping its class-local
  guard for a later phase (Claude's recommendation); (b) those two plus `InferenceOrdinalStereotypeLogitRegr`, moving its
  guard onto the shared classifier now.
- **Ruling:** (b) all three, 2026-12-13, owner.
- **Why:** No reason recorded.
- **Rejected:** (a) leaving stereotype on its class-local guard.
- **Revisit if:** a stereotype result changes because of the move. The move is verdict-for-verdict: the stereotype policy
  is checked against the former guard on perturbed real fits in
  `R/package_tests/testthat_bulk/test-solver-diagnostics-classifier-and-component.R`.
- **Raised:** 2026-12-13, by Claude (v1.1.0-TODO-3 session).

<a id="DECISION-v1.1.0-TODO-3b"></a>
### DECISION-v1.1.0-TODO-3b: Make `get_last_fit_diagnostics()` public now, or keep it private until the public diagnostics API?

- **TODO:** [v1.1.0-TODO-3](release_v1_1_0.md): **Diagnostics chain** (`optimizer_diagnostics_report.md → TODO-3`, the `SolverDiagnostics` component)
- **Question:** Whether the accessor for the recorded fit diagnostics is public in this step.
- **Options on the table:** (a) private cache now, public method with `public_diagnostics_api_spec.md` TODO-11 once every
  class has it (Claude's recommendation); (b) public now, on the classes that compose `SolverDiagnostics`.
- **Ruling:** (b) public now on adopting classes, 2026-12-13, owner.
- **Why:** No reason recorded.
- **Rejected:** (a) private until TODO-11.
- **Consequence:** until the rollout covers every class, the method exists only on adopting classes; closed-form classes
  (OLS, simple mean difference, ...) have no solver to report on.
- **Raised:** 2026-12-13, by Claude (v1.1.0-TODO-3 session).

<a id="DECISION-v1.1.0-TODO-3a"></a>
### DECISION-v1.1.0-TODO-3a: What form do the standardized non-estimable reason strings take?

- **TODO:** [v1.1.0-TODO-3](release_v1_1_0.md): **Diagnostics chain** (`optimizer_diagnostics_report.md → TODO-3`, the `SolverDiagnostics` component)
- **Question:** `optimizer_diagnostics_report.md → TODO-3` asks for standardized reason strings in place of free-form
  per-family ones.
- **Options on the table:** (a) `<family prefix>_<code>`, the code from one fixed list (`EDI_SOLVER_DIAGNOSTIC_CODES` in
  `R/EDI/R/inference_solver_diagnostics.R`), e.g. `kk_clogit_combined_information_ill_conditioned`; existing KK
  conditional-logit strings already had this form (Claude's recommendation); (b) one family-free string per category
  (`solver_near_singular_information`).
- **Ruling:** (a) family prefix plus fixed code, 2026-12-13, owner.
- **Why:** No reason recorded.
- **Rejected:** (b) family-free strings, which would change reasons that tests and result CSVs check.
- **Consequence:** two reasons changed: the ordinal conditional-logit driver now names the code
  (`ordinal_cond_clogit_<code>`, was always `ordinal_cond_clogit_fit_unavailable`), and a rejected stereotype fit is
  `stereotype_logit_<code>` (was the generic `model_fit_unavailable`).
- **Raised:** 2026-12-13, by Claude (v1.1.0-TODO-3 session).

<a id="DECISION-v1.1.0-TODO-1a"></a>
### DECISION-v1.1.0-TODO-1a: Cox-family randomization CI on the wrong scale: refuse it, or fix it?

- **TODO:** [v1.1.0-TODO-1](release_v1_1_0.md): **Phase 0 decision batch (item 12, `randomization_ci_construction_audit.md → TODO-1`)**
- **Question:** The Cox-family randomization CI was on the wrong scale.
- **Options on the table:** (a) refuse it, like the stratified class; (b) build a correctly scaled inversion.
- **Ruling:** (a) refuse, like the stratified class; implemented the same day (see v1.1.0-TODO-17x), 2026-09-06, owner (user decision)
- **Why:** No reason recorded.
- **Rejected:** (b) a corrected inversion. (A second item, the null construction, was withdrawn 2026-09-05: the code already uses impute-then-permute, verified by test.)

## v1.0.7

<a id="DECISION-v1.0.7-TODO-261"></a>
### DECISION-v1.0.7-TODO-261: Lattice effects in the Wald convergence registry

- **Ruling (2026-12-12, resolved under the request to complete TODO-261):** Retain the current Wald orders and document the limits of the smooth-model default.
- **Evidence:** [Brown, Cai and DasGupta (2002), Theorem 2](https://doi.org/10.1214/aos/1015362189) gives an oscillating term of order `n^-1/2` in pointwise coverage for the one-sample binomial Wald interval at a fixed interior parameter. [Brown, Cai and DasGupta (2003)](https://www3.stat.sinica.edu.tw/statistica/j13n1/j13n12/j13n12.html) treat one-sample binomial, Poisson and negative-binomial means. [Decrouez and Hall (2013)](https://arxiv.org/abs/1309.7752) show that the lattice contribution for sums of sample means depends on sample-size ratios and lattice spans.
- **Why:** A response-family label does not identify the lattice structure of an adjusted or studentized treatment contrast. The registry's order drives both calibration tolerances and help text. Apply a separate order only where evidence supports the specific statistic and design.

<a id="DECISION-v1.0.7-TODO-259"></a>
### DECISION-v1.0.7-TODO-259: Automatic calibration failure issues

- **Ruling (2026-12-12, resolved under the request to complete TODO-259):** Drop automatic per-cell issue creation, updates and closure from the plan.
- **Why:** The existing `Gate verdict` and published campaign triage report already surface confirmed failures. The archived `2026-11-15-e36c7710` campaign recorded 2,748 failing cells. One issue per cell would duplicate the report at that scale.

<a id="DECISION-v1.0.7-TODO-229"></a>
### DECISION-v1.0.7-TODO-229: KK21 replay pairs are now explained: revisit DECISION-v1.1.0-TODO-300e (score randomization refused on KK21 replay designs)?

- **TODO:** [v1.0.7-TODO-229](release_v1_0_7.md#todo-229): **KK21 exact-replay draws do not reproduce the observed
  pairs, though at no effect they should.**
- **Context:** [DECISION-v1.1.0-TODO-300e](COMPLETED_DECISIONS.md#DECISION-v1.1.0-TODO-300e) (2026-12-06) refuses the
  score randomization statistic on `DesignSeqOneByOneKK21` and `KK21stepwise` replay designs for every class. It was
  first ruled "allow KK21", then revised to refuse on the evidence that KK21 replays reproduced the observed pairs in
  only 15-55% of draws ("15-55% is too low"), with the cause recorded as not yet explained. v1.0.7-TODO-229 explains
  it: each replay redraws the bootstrapped matching cutoff (`num_boot` random pairs); the pairs never depend on the
  assignment. With the cutoff made deterministic, every replay at delta = 0 reproduced the observed pairs, though its
  assignments differed (20/20 on 3 seeds and both response timings). So for KK21 the low reproduction rate is the
  design's own randomization, not an approximation. KK21stepwise is different: its weights regress on w, so its
  pairs do depend on the assignment.
- **Options:** (a) keep 300e as ruled (refuse on both replay designs); (b) revisit for KK21 only: allow pair-free
  classes (score residuals that read y and X only, e.g. `InferenceContinOLS`) on KK21 replay designs, where
  `T(w) = sum w_i r_i` is a fixed function of w and the replay test is exact; keep refusing pair-reading classes and
  KK21stepwise (300e's option (b), restricted to KK21); (c) revisit with 300e's option (c) for KK21 (refit the null per
  distinct pairing).
- **Evidence:** `testthat_bulk/test-kk21-replay-pairs-depend-only-on-responses-and-cutoff.R` (67 pass); the
  deterministic-cutoff probe above. No code changed for 300e.
- **Recommendation (agent):** (b): the reason for the revision no longer holds for KK21.
- **Ruling:** ungate KK21 fully (beyond option (b)): the score statistic is offered on KK21 replay designs (`condition_on_ws_for_rand_tests = FALSE`) for every class at delta = 0, pair-reading KK classes included; their scores use the observed pairs and the replays' own pairings are ignored. KK21stepwise keeps refusing (its weights regress on w). Because replay draws change with the null delta, the score p-value at delta != 0 and the score CI refuse on KK21 replay (`rand_score_replay_requires_delta_zero`). 2026-12-10, owner.
- **Why:** owner: "i'd say we ungate on KK totally given this evidence". Exactness argument (Claude, checked 2026-12-10): KK21's pairs are a function of the responses, the covariates and the matching cutoff's own random draws; the cutoff (`compute_bootstrapped_weighted_sqd_distances_cpp()`) consumes one `unif_rand()` per call and each reservoir coin (`rbinom(1, 1, p)`) one uniform, and whether a coin is drawn depends only on the cutoff, so the coin values never move the cutoff draws. The observed pairs, and every score built from them, are therefore independent of the realized assignment, and the replay draws come from the design's own assignment distribution: T(w) = sum w_i r_i is exact.
- **Rejected:** (a) keep refusing on both replay designs; (b) pair-free classes only; (c) refit the null per distinct pairing.
- **Amends:** [DECISION-v1.1.0-TODO-300e](#DECISION-v1.1.0-TODO-300e) for KK21.
- **Raised:** 2026-12-07, by the agent working v1.0.7-TODO-229.

<a id="DECISION-v1.0.7-TODO-226"></a>
### DECISION-v1.0.7-TODO-226: Randomization CIs under KK21 / KK21stepwise are approximate at delta != 0 (pairs depend on y): accept and document, build exact per-delta replay, or refuse?

- **TODO:** [v1.0.7-TODO-226](release_v1_0_7.md#todo-226): **Randomization CIs under `DesignSeqOneByOneKK21` (and
  `KK21stepwise`) are approximate: the pairs depend on y, so at delta != 0 they depend on the assignment.**
- **Question:** the test keeps the realized pairs, which is exact only at delta = 0 for KK21 (and not even there for
  KK21stepwise); a CI is exact only if the test at the true tau is. Accept and document, build exact replay, or refuse?
- **Options on the table:** (a) accept and document (agent recommendation; 24-cell coverage 0.955-0.985, no
  undercoverage); (b) exact per-delta replay, each draw replayed on y - delta * w_obs + delta * w_b with its own pairs;
  (c) refuse randomization CIs under KK21 designs.
- **Ruling:** 2026-12-03, owner: (b). Implemented as an opt-in: `condition_on_ws_for_rand_tests = FALSE` (now also an
  argument of `DesignSeqOneByOneKK21`, default `TRUE`) replays each draw under the null being tested, with the same
  seed per draw at every delta; the affine shortcut is off in that mode. The new KK21 argument is user-facing API, an
  owner exception to v1.0.7's entry rule 2.
- **Why:** No reason recorded.
- **Rejected:** (a) document only; (c) refuse.
- **Follow-up ruling:** 2026-12-03, owner: keep the conditional test (`condition_on_ws_for_rand_tests = TRUE`) as the
  default; do not delete it now that exact replay exists. Evidence: on 8,000 pre-specified trials (KK21, n = 100,
  tau = 3 and 10) exact replay covered 0.951 [0.946, 0.956] and the conditional intervals 0.957 and 0.968
  (conservative, never below nominal in any setting studied), while an exact CI costs about 11-20 s against
  0.5-1.3 s. Rejected: deleting the conditional path; making exact replay the default. Why: No reason recorded.
- **Revisit if:** the conditional intervals are found below nominal in some setting, or exact replay gets close to
  the conditional test's run time.

<a id="DECISION-v1.0.7-TODO-213"></a>
### DECISION-v1.0.7-TODO-213: One covariate-drop-on-instability helper: API name and place, default drop order and step, may defaults change results, and which release?

- **TODO:** [v1.1.0-TODO-277](release_v1_1_0.md#todo-277) (filed as v1.0.7-TODO-213, moved by this ruling): **The "fit unstable -> drop covariates and refit" step has
  no single implementation.** Plan:
  [`covariate_drop_on_instability.md`](../new_feature_plans/v1_1_0/covariate_drop_on_instability.md).
- **Context:** exact rank drops are unified (`edi_reduce_preserve_cols()`, DECISION-v1.0.7-TODO-254). Instability drops
  are not: the shared `fit_with_hardened_qr_column_dropping()` (53 sites) gets its trigger from each caller and walks
  columns in reverse design order, one per refit, with no fit budget and no cache; at least six hand-rolled loops use
  other orders (largest |coef| in g-computation, reverse QR pivot in the negbin wrappers, all-at-once treatment-only in
  hurdle / KK marginal, correlation ladders in the KK classes). Nothing is user-settable beyond `harden`, which ~80
  classes do not expose. The bug parts (no-intercept endpoint at 26 sites, the per-draw re-walk of v1.0.7-TODO-200,
  silent exhausted walks) are fixed by steps M1-M2 whatever is chosen here.
- **Evidence at the time (2026-11-29, agent; plan section 2):** synthetic Bernoulli design, n = 600, 30 covariates, outcome
  separated by one covariate. `InferenceIncidLogRegr`: separator first -> 31 fits, 0 covariates kept, estimate 0.550;
  separator last -> 2 fits, 29 kept, 0.792. `InferenceIncidGCompRiskDiff` (largest |coef| first) on the first layout: 2
  fits, 29 kept. Bootstrap: 28.8 fits per draw vs 0.9 on clean data.
- **Choice 1, API name and place.**
  (a) One constructor argument on every inference class, `covariate_drop = edi_covariate_drop_control(drop, order,
  step, max_dropped, max_fits, max_abs_coef, max_abs_se, min_rcond, fallback, cache_in_draws, warn)`, also accepting
  `FALSE`; plus `get_covariate_drop_info()`. Follows how EDI exposes `harden`, `max_abs_reasonable_coef` and (per
  DECISION-v1.0.7-TODO-237) `sequential_imputation`. One edit per initializer (~100 of them).
  (b) Flat constructor arguments (`covariate_drop_order`, `max_covariates_dropped`, ...). Five-plus arguments on ~100
  signatures; each later field is another signature change.
  (c) A package option (`options(EDI.covariate_drop = ...)`). Cheapest, but EDI has no options for model behaviour and
  the TODO-185 ruling moved away from a global option; results would depend on session state.
  (d) Per-method arguments (`compute_estimate(..., covariate_drop =)`). The point fit and the draws must share one
  model, so a per-call setting invites point / draw mismatch. Not recommended.
- **Choice 2, default drop order and step.**
  (a) `order = "diagnostic"`, `step = "implicated"`: drop the covariates whose coefficient diverged (or, for an SE /
  singular-information failure, the largest variance inflation) in one step; reverse design order only when the fit
  gave no coefficients. Column-order invariant; usually 2 fits.
  (b) Keep reverse design order, but bisect (about log2(p) fits; 6 instead of up to 44 on `tanf`). Same model as today
  where the pass / fail pattern is monotone; still order-dependent.
  (c) Keep today's one-at-a-time walk, only add the cache and a fit budget (`max_fits = 10`).
  (d) `"all"`: straight to treatment-only on any failure (the hurdle style). Simple, discards every covariate.
- **Choice 3, may the new defaults change current results?**
  (a) Yes, in one release step (M6) with a NEWS entry, calibration slices for the classes that move and a corpus
  baseline refresh. Affects only fits that drop today.
  (b) No: ship the helper with defaults that reproduce today per class (`reverse_design` / `one` for the shared
  routine, `diagnostic` for g-computation, `all` for hurdle), make (a) opt-in, revisit in v1.1.0.
- **Choice 4, release.** (a) All of M1-M7 in v1.0.7 as an owner exception to the entry rule (as TODO-185 got).
  (b) M1-M2 (bug fixes) in v1.0.7; M3-M7 (refactor, new API, default change) in v1.1.0.
- **Constraints any option keeps:** DECISION-v1.0.7-TODO-235 (RobustPoisson ends at treatment-only, warns every call,
  draws use the point fit's columns) and DECISION-v1.0.7-TODO-240 (CoxPH: only the treatment coefficient decides
  estimability) become settings of the helper, not exceptions to it.
- **Recommendation at the time (agent):** Choice 1 (a); Choice 2 (a), with (b) available as `order = "reverse_design"`; Choice 3
  (a) for the GLM / incidence / count families first, since today's order picks the model by column position; Choice 4
  (b) unless the owner wants the API in 1.0.7.
- **Raised:** 2026-11-29, by the agent auditing the covariate-drop loops (owner request of that day).
- **Ruling:** 2026-11-29, owner: every recommendation for Choices 1-3, but Choice 4 (a variant): all of M1-M7 in
  v1.1.0. Choice 1 (a), one `covariate_drop = edi_covariate_drop_control(...)` constructor argument plus
  `get_covariate_drop_info()`; Choice 2 (a), default `order = "diagnostic"`, `step = "implicated"`, with
  `"reverse_design"` plus bisection available; Choice 3 (a), the defaults may change results (GLM / incidence / count
  families first, with NEWS, calibration slices and a corpus refresh). v1.0.7-TODO-213 and v1.0.7-TODO-200 moved to
  v1.1.0-TODO-277; the plan moved to `new_feature_plans/v1_1_0/`.
- **Why:** owner's words: "so all suggestions. Put all in v1.1.0."
- **Rejected:** Choice 1 (b) flat arguments, (c) a package option, (d) per-method arguments; Choice 2 (b), (c), (d) as
  defaults; Choice 3 (b) reproduce today's defaults; Choice 4 (a) all in v1.0.7 and (b) the M1-M2-in-v1.0.7 split.
- **Consequence for v1.0.7:** it ships today's walk, including the no-intercept endpoint at the 26 `required_cols = 2L`
  sites and the per-draw re-walk; the `tanf` crash-corpus timeouts stay, cited to v1.1.0-TODO-277.

<a id="DECISION-v1.0.7-TODO-254"></a>
### DECISION-v1.0.7-TODO-254: Shared column reduction: which columns to keep when the treatment effect is not identified (design order, residual norm, or refuse)?

- **TODO:** [v1.0.7-TODO-254](release_v1_0_7.md#todo-254): **The sites that call `qr_reduce_preserve_cols_cpp` with only the intercept and treatment required pick the other columns by residual norm, so when a covariate is aliased with the treatment plus other covariates, beta_T depends on that choice.**
- **Question:** after v1.0.7-TODO-251 the migrated sites keep columns in design order (the old `qr()$pivot` choice),
  while the older kernel callers kept the covariates with the largest residual norm. The two agree except when a
  covariate set is aliased with the treatment (xw = w + x1), where beta_T is not identified and each rule reports a
  different number. Which rule, and should the case be flagged?
- **Options on the table:** (a) design order everywhere (route the older callers through `edi_reduce_preserve_cols()`);
  (b) residual norm everywhere (changes the classes migrated under v1.0.7-TODO-251 in this case, e.g. QuasiPoisson
  0.330 to 0.114 on the fixture); (c) detect the case and refuse with a non-estimable reason, or warn and use (a).
  Agent recommendation: (a) plus the warning from (c).
- **Ruling:** 2026-11-29, owner: (a), design order everywhere, plus the warning from (c): a classed
  `edi_treatment_not_identified_warning`, once per object, silent inside resampling; the estimate is still returned.
- **Why:** No reason recorded (agent recommendation accepted).
- **Rejected:** (b) residual norm everywhere; refusing the fit in the non-identified case.

<a id="DECISION-v1.0.7-TODO-252"></a>
### DECISION-v1.0.7-TODO-252: DepCensTransform has no MLE when the censored log-times are fit exactly: rule the NA correct, refuse up front, or fit something else?

- **TODO:** [v1.0.7-TODO-252](release_v1_0_7.md#todo-252): **`InferenceSurvivalDepCensTransformRegr` no longer fits `Sleuth3::ex0431`.**
- **Question:** in ex0431 the 3 censored subjects are all treated and censored at 122, so `[1, w]` fits the censored
  log-times exactly and the likelihood rises without bound as sigma_cens -> 0. The old `ok` came from the clamped
  `fast_log_pnorm()` stopping LBFGS early (removed by v1.0.7-TODO-60). Rule the NA correct (a), refuse up front even
  when a start "converges" (b), return some other estimate (c), or restore the clamp (d)?
- **Ruling:** 2026-11-30, owner: (b), refuse up front.
- **Why:** No reason recorded (agent recommendation accepted: the estimates removed are optimizer stopping points, not MLEs).
- **Rejected:** (a) label the NA only, leaving "converged" estimates on unbounded likelihoods; (c) a sigma floor or an
  independent-censoring fallback (new methodology, different estimand); (d) the old clamp (brings back the
  v1.0.7-TODO-60 gradient defect).
- **Implementation note (agent, 2026-11-30):** the gate is a proof of unboundedness, not the bare exact-fit label the
  options described, so it refuses no design that has an MLE: it requires the exact fit of one status's log-times and
  a coefficient vector that also keeps every other subject's log-time on or below that line (a linear feasibility
  check). It runs on each design the column-drop walk tries, so a covariate design can fall back to a smaller one.
- **Revisit if:** a real dataset is refused whose fit the owner considers meaningful.

<a id="DECISION-v1.0.7-TODO-242b"></a>
### DECISION-v1.0.7-TODO-242b: Should the BCa acceleration's jackknife re-impute when `reimpute_missing_vals_each_resample = TRUE`?

- **TODO:** [v1.0.7-TODO-242](release_v1_0_7.md#todo-242): **Every rank-deficient bootstrap draw re-runs the covariate imputation.**
- **Question:** a bootstrap CI of type `"bca"` runs a jackknife for its acceleration constant. Under
  `reimpute_missing_vals_each_resample = TRUE` that jackknife inherits the setting and re-imputes each leave-out
  (BCa, B = 12, n = 80: 80 imputations); a standalone jackknife always reuses the full-data imputation. Raised as an
  open question in the TODO-190 jackknife check (2026-11-26, agent); not previously filed as a pending decision.
- **Options:** (a) yes, the BCa jackknife follows TRUE (current behaviour); (b) no, the BCa jackknife always reuses the
  full-data imputation.
- **Ruling:** 2026-11-29, owner: (a), yes. No code change: this is the behaviour since 2026-11-26, with the
  jackknife cache keyed `::reimpute` under TRUE so a later default jackknife on the same object is unaffected
  (pinned in `test-resampling-reimpute-flag-brt-subsampling-m-out-of-n.R`).
- **Why:** No reason recorded.
- **Rejected:** (b).

<a id="DECISION-v1.0.7-TODO-242"></a>
### DECISION-v1.0.7-TODO-242: Bootstrap resamples with missing covariates: keep the original imputation, or re-impute each resample?

- **TODO:** [v1.0.7-TODO-242](release_v1_0_7.md#todo-242): **Every rank-deficient bootstrap draw re-runs the random-forest covariate imputation.**
- **Question:** a rank-deficient bootstrap draw re-ran `missRanger` on the resample (~125 s per draw on `opt`), while
  full-rank draws kept the original imputed values. Which is intended?
- **Options on the table:** (a) every resample keeps the original imputation (the cheap fix); (b) re-impute every
  resample on purpose (the bootstrap then carries imputation uncertainty, at the imputation's cost per draw).
- **Ruling:** 2026-11-26, owner: both, as a flag on the base bootstrap function, `reimpute_missing_vals_each_resample`,
  default `FALSE` (= (a)); `TRUE` re-imputes every resample.
- **Why:** No reason recorded.
- **Rejected:** keeping today's mix (re-imputation on rank-deficient draws only).

<a id="DECISION-v1.0.7-TODO-240b"></a>
### DECISION-v1.0.7-TODO-240b: CoxPH on left- / interval-censored data (icenReg path): apply the treatment-only divergence rule there too?

- **TODO:** [v1.0.7-TODO-240](release_v1_0_7.md#todo-240): **`InferenceSurvivalCoxPHRegr` returns NA for the treatment effect when only a nuisance covariate's coefficient diverges.**
- **Question:** [DECISION-v1.0.7-TODO-240](#DECISION-v1.0.7-TODO-240) was implemented for the partial-likelihood path.
  The left- / interval-censored path (`generate_mod_icen()`, `icenReg::ic_sp(model = "ph")`) has no information
  matrix (its SE is icenReg's internal bootstrap), so the generalized-inverse stability check does not carry over.
  Leave it (a), the full treatment-only rule with icenReg's SE (b), or the rule with an NA SE (c)?
- **Ruling:** 2026-11-30, owner: (c), report the treatment estimate with the warning, and make the SE NA.
- **Why:** No reason recorded.
- **Rejected:** (a) leave the path as it was; (b) trust icenReg's bootstrap SE after a nuisance divergence.
- **Implementation note (agent, 2026-11-30):** before this change the path was not quite (a): the extreme check
  already judged only the treatment coefficient, so a finite nuisance coefficient beyond |20| passed silently with
  icenReg's SE, and only a non-finite one voided the fit. Both now follow (c).
- **Revisit if:** [v1.4.0-TODO-6](release_v1_4_0.md)'s sub-item moves this path to the native interval-censored PH
  engine; its information-matrix SE would allow the 188 rule in full.

<a id="DECISION-v1.0.7-TODO-240"></a>
### DECISION-v1.0.7-TODO-240: CoxPH: report the treatment estimate when only a nuisance coefficient diverges?

- **TODO:** [v1.0.7-TODO-240](release_v1_0_7.md#todo-240): **`InferenceSurvivalCoxPHRegr` returns NA for the treatment effect when only a nuisance covariate's coefficient diverges.**
- **Question:** `cox_partial_likelihood_coefficients_extreme()` marked the whole fit non-estimable when any coefficient
  was non-finite or beyond |20|. A covariate whose level has no events (a rare factor level, a missingness indicator)
  has a monotone partial likelihood in its own coefficient, while the treatment coefficient stays well defined. The
  same rule guarded the bootstrap-weighted refit (`coxph_weighted_extreme_coefficients`). Report the treatment
  estimate in that case?
- **Options on the table:** (a) keep NA for any diverged coefficient (with a warning naming the column; the behavior
  at the time); (b) apply the rule to the treatment coefficient only, report the estimate and its Wald SE, and warn
  that a nuisance coefficient diverged (what `survival::coxph` does); (c) drop the diverging covariate(s), refit, and
  report that fit with a warning (the estimate then adjusts for fewer covariates). Agent recommendation: (c), or (b)
  with a check that the treatment variance is finite and stable.
- **Evidence at the time:** the real-data crash corpus, on HEAD 2026-11-26: `cgd` (treatment -1.27 from
  `survival::coxph`; EDI's converged fit has a `hos.cat` level at 32.3), `supraclavicular` (-0.33 and 1.79;
  missingness indicators near -22), `frailtypack::reduce` (0.08; `discharge` -20.4), `udca` `varices.dt` (`stage`
  -23.6). Under (a) all four reported NA.
- **Ruling:** 2026-11-29, owner: (b) plus a warning. Only the treatment coefficient decides estimability
  (`cox_partial_likelihood_coefficients_extreme()` judges the treatment coefficient; the weighted refit already
  judged only the treatment coefficient). When a nuisance coefficient diverges, the treatment estimate is reported and
  each public call on the fit raises one `edi_coxph_nuisance_diverged_warning` naming the column(s) (once per call,
  silent in resampling draws). The Wald SE is the treatment entry of the Moore-Penrose generalized inverse of the
  information matrix (eigen-directions below 1e-9 of the largest eigenvalue dropped), returned only when the
  treatment has no loading on the dropped directions and the value does not move under a 100-fold tighter
  tolerance; otherwise the SE is NA with a reason (`coxph_treatment_variance_*`). On the four corpus cases the SE
  equals `survival::coxph()`'s to about 1e-9 (implemented 2026-11-29, agent).
- **Why:** the owner: "CoxPH: still report the treatment estimate. Maybe we should issue a warning?"
- **Rejected:** (a) NA for any diverged coefficient; (c) drop the diverging covariate(s) and refit.

<a id="DECISION-v1.0.7-TODO-237"></a>
### DECISION-v1.0.7-TODO-237: Sequential designs with missing covariates: make the incremental imputation the default?

- **TODO:** [v1.0.7-TODO-237](release_v1_0_7.md#todo-237): **Sequential designs are ~350x slower when covariates have missing values.**
- **Question:** Atkinson, KK14, KK21 and KK21stepwise re-ran `missRanger` on all t enrolled subjects at every arrival
  once t > p + 2. No bit-identical speedup exists, because the imputation at t depends on all t rows. An opt-in
  incremental mode was built: impute new arrivals from the last full fit's forests and refit on a growth schedule.
- **Options on the table:** (a) keep re-imputing all rows ("full") as the default, incremental opt-in; (b) incremental as
  the default; (c) (b), exposed as design constructor arguments rather than a global option.
- **Ruling:** 2026-11-27, owner: (c). `sequential_imputation = c("incremental", "full")` (default `"incremental"`) and
  `imputation_refit_proportion = 0.25` (refit once t has grown 25% since the last fit; a number > 0) are constructor
  arguments of every `DesignSeqOneByOne*` design; the global `options(EDI.sequential_imputation*)` path is removed.
- **Why:** No reason recorded.
- **Rejected:** "full" as the default; global options.
- **Evidence at the time:** 50 STAR subjects (28% missing): ~60 s full vs ~10 s incremental, 0 of 50 assignments
  changed; `indo_rct` (n = 602, 3.3% missing): 28.2 / 26.6 s vs 8.5 / 9.1 s (Atkinson / KK14), 23 and 38 of 602
  assignments changed.

<a id="DECISION-v1.0.7-TODO-234"></a>
### DECISION-v1.0.7-TODO-234: NA warnings: once per call package-wide, or once per fit outside InferenceSurvivalKMDiff?

- **TODO:** [v1.0.7-TODO-234](release_v1_0_7.md#todo-234): **`InferenceSurvivalKMDiff` returns silent NAs on 29 real survival outcomes.**
- **Question:** the shared helper `edi_wald_unavailable_na()` (`helper_robust_sandwich.R`, flag
  `wald_unavailable_warned`) and several class-specific NA warnings warned once per fit, so a second call on the same
  object returned the same `NA` with no warning; the real-data crash corpus (v1.0.7-TODO-102) counted those as silent
  NAs. The v1.0.7-TODO-234 fix made `InferenceSurvivalKMDiff` warn on every call that returns the NA; every other
  class kept once per fit. Which convention package-wide?
- **Options on the table:** (a) once per call everywhere: drop `wald_unavailable_warned` and the per-object flags of
  the other procedure-NA warnings, so any NA is explained by the call that returns it; scripts that call several
  methods on one object see more warnings. (b) keep once per fit as the convention and revert KMDiff; the corpus then
  reads the recorded `procedure_failure_reason` to tell an explained NA from a silent one. (c) leave it as it was
  (KMDiff per call, the rest per fit). Agent recommendation: (a).
- **Evidence at the time:** all 29 KMDiff outcomes in the corpus's first run were silent only because of warn-once;
  v1.0.7-TODO-235's `InferenceIncidLogBinomial` Wald CI rows (8) and `InferenceSurvivalCoxPHRegr` follow-up calls were
  the same.
- **Ruling:** 2026-11-29, owner: (a), once per call everywhere. Every public call that returns an NA estimate, CI,
  p-value or SE because a procedure is unavailable or failed warns on that call, every time; no per-object
  "already warned" flag. Resampling inner loops (bootstrap, randomization, jackknife, subsampling draws,
  `active_resampling_operation`) stay silent, and one public call does not repeat the same warning when its internals
  hit the NA twice (a call-scoped guard, `edi_na_warning_first_in_call()`). Warn-once flags that are not about an NA
  result (treatment not identified per DECISION-v1.0.7-TODO-254, separation and boundary diagnostics, dropped
  covariates, cluster independence, Wald substitutions, deprecation and informational notices) are unchanged.
- **Why:** No reason recorded (agent recommendation accepted).
- **Rejected:** (b) once per fit package-wide, reverting KMDiff; (c) the mixed state (KMDiff per call, the rest per fit).

<a id="DECISION-v1.0.7-TODO-236"></a>
### DECISION-v1.0.7-TODO-236: Real-data crash corpus: raise the per-case limit from 60 s to 120 s once the imputation warm-up is in?

- **TODO:** [v1.0.7-TODO-236](release_v1_0_7.md#todo-236): **107 real-data cases take over 60 s.**
- **Context:** most small-trial timeouts come from re-running the covariate imputation (once per class in the corpus's
  forked children, and once per rank-deficient bootstrap draw, v1.0.7-TODO-242). With the runner warming the imputation
  in the parent and v1.0.7-TODO-242 fixed, what remains is per-fit cost of a few slow estimators at r = B = 49:
  `InferenceIncidBinomialIdentityRiskDiff` ~88 s and `InferenceIncidLogBinomial` ~52 s at n = 2,000 (JC),
  `InferenceSurvivalDepCensTransformRegr` ~60 s at n = 113, `InferenceOrdinalStereotypeLogitRegr` ~45 s at n = 233,
  all measured alone on one core; a loaded CI runner adds noise, which already pushed 1-5 s cases past 60 s.
- **Options:** (a) keep 60 s: these classes stay `timeout` rows citing v1.0.7-TODO-236 and the gate never sees their
  rand / boot results on the big trials; (b) 120 s: they finish, at a cost of at most ~1 extra CPU-minute per such case
  (a few dozen cases, so ~20-40 CPU-min over the ~166 CPU-min corpus, ~3-6 min wall across the 7 shards); (c) 120 s
  plus a lower `--n-max` (e.g. 1,000) for the trials above 5,000 rows: halves the slow incidence fits again, but the
  ruling of 2026-11-26 set 2,000.
- **Evidence:** v1.0.7-TODO-236's timing note (2026-11-26); the coordinator's re-run of the trials above 5,000 rows at the
  2,000 cap: 19 timeouts, all at n = 2,000).
- **Recommendation at the time (agent):** (b), after the warm-up lands; keep `--n-max 2000`.
- **Raised:** 2026-11-26, by the agent on v1.0.7-TODO-236.
- **Ruling:** 2026-11-29, owner: (b), a 120 s per-case limit; `--n-max` stays 2,000.
- **Why:** No reason recorded. The owner also asked for the timeouts of fast classes (`InferenceContinLin` on STAR,
  `InferenceIncidLogRegr` / `ProbitRegr` / `ModifiedPoisson` / GComp on `tanf`) to be root-caused before the baseline
  is rebased, since a longer limit would hide them.
- **Rejected:** (a) keep 60 s; (c) 120 s plus `--n-max 1000`.

<a id="DECISION-v1.0.7-TODO-180"></a>
### DECISION-v1.0.7-TODO-180: ContinQuantileRegr `~.` Wald undercovers (~0.90) with 40 treated because the quantreg "nid" SE is ~13% small: accept, or change the SE?

- **TODO:** [v1.0.7-TODO-180](release_v1_0_7.md#todo-180): **`InferenceContinQuantileRegr`: Wald CI undercovers the true estimand at power20, n = 200, prob_T 0.2.**
  Also decides [v1.0.7-TODO-163](release_v1_0_7.md#todo-163) (`InferencePropQuantileRegr` Wald size 0.059 at
  FixedBernoulli@0.2, n = 1000, `~.`; same SE helper).
- **Question:** the quantreg Powell "nid" Wald SE (`.extract_se_from_rq_fit()`, shared by both quantile classes) is
  ~13% too small with ~40 treated and covariates (FixediBCRD@0.2 n = 200 `~.`: coverage 0.904 power20 / 0.910 null,
  SD/SE 1.15; prob_T 0.5: 0.950, SD/SE 1.00; `~1`: 0.944). The truth is not the cause (pure shift DGP). The null
  cells pass only at the relaxed n = 200 level; the power cells' largest n is 200, where the rate check holds them to
  0.95.
- **Options on the table:** (a) accept the cells with rows in `calibration_study_accepted.csv` citing the TODO;
  (b) switch the Wald SE to "iid" or Bofinger "nid" (coverage only 0.90 -> 0.92); (c) the "ker" SE (covers at
  prob_T 0.2, conservative everywhere: 0.976 / 0.986); (d) a small-arm SE correction (needs its own study).
- **Ruling:** 2026-11-27, owner: (a), accept the cells. Covers v1.0.7-TODO-163 too. Accepted rows added: the four
  TODO-180 power20 coverage cells (FixediBCRD, FixedGreedy, FixedGreedyDOptimal, SeqOneByOneiBCRD, all @0.2, n = 200,
  `~.`, wald) citing v1.0.7-TODO-180, and the TODO-163 cell (FixedBernoulli@0.2, n = 1000, `~.`, wald, size and
  coverage) citing v1.0.7-TODO-163. `analyze_calibration_study.R` now honours accepted rows on power cells (new
  `effect` column, default "null"). No R/EDI change.
- **Why:** No reason recorded.
- **Rejected:** (b) switching the SE to "iid" or Bofinger "nid"; (c) the "ker" SE; (d) a small-arm SE correction.
- **Revisit if:** a later campaign shows the prob_T 0.2 quantile Wald cells failing their accepted levels, or the SE
  helper is changed for another reason.

<a id="DECISION-v1.0.7-TODO-235b"></a>
### DECISION-v1.0.7-TODO-235b: RobustPoisson hardened point refit: keep rejecting any fit with a coefficient beyond |15|, or detect the zero-cell boundary directly?

- **TODO:** [v1.0.7-TODO-235](release_v1_0_7.md#todo-235): RobustPoisson point fit (ruled in [DECISION-v1.0.7-TODO-235](#DECISION-v1.0.7-TODO-235)).
- **Question:** the hardened point refit rejected a candidate with any coefficient beyond `POISSON_WARM_START_COEF_EDGE`
  = 15, to catch fits that "converge" on the zero-rate boundary (`laryngoscope`: intercept 70, fitted rates ~0). That
  rule depends on the covariates' units. Keep it (a), apply it to the intercept and treatment only (b), check the
  fitted means directly (c), or (c) plus an exact separation test (d)?
- **Ruling:** 2026-11-30, owner: (c), check for near-zero fitted means.
- **Why:** No reason recorded (agent recommendation accepted: same catch on the observed case, no unit dependence).
- **Rejected:** (a) the |15| rule; (b) the rule on intercept and treatment only; (d) an added exact separation test.
- **Scope:** only the hardened point refit. The warm-start guard of v1.0.6-TODO-216 (`edi_poisson_warm_start_on_boundary()`,
  Poisson / QuasiPoisson / RobustPoisson) keeps its |15| rule.

<a id="DECISION-v1.0.7-TODO-235"></a>
### DECISION-v1.0.7-TODO-235: `InferenceCountRobustPoisson`: when the covariate-adjusted fit does not converge, keep the (now explained) NA, or drop covariates as its bootstrap refit already does?

- **TODO:** [v1.0.7-TODO-235](release_v1_0_7.md#todo-235): **Silent NAs on real data, other classes.**
- **Question:** on `laryngoscope` `failures` (n = 99, 19 covariates) the Poisson fit with all covariates does not
  converge (quasi-separation: `glm.fit` reports fitted rates numerically 0, coefficients to -26), and the class had no
  fallback, so the estimate, Wald CI / p-value and bootstrap CI were NA (explained since 2026-11-29 with reason
  `robust_poisson_fit_not_converged`). The class's own weighted (bootstrap) refit already ran
  `fit_with_hardened_qr_column_dropping()`; the main fit did not.
- **Options on the table:** (a) keep the NA with its warning; (b) under `harden`, refit the point fit through the same
  hardened column drop as the weighted refit, with a covariate-dropped warning; (c) only a treatment-only fallback, as
  the hurdle classes do. Agent recommendation: (b).
- **Ruling:** 2026-11-29, owner: (b), ending in (c). When the covariate-adjusted point fit gives no finite treatment
  coefficient, it is refit with `fit_with_hardened_qr_column_dropping()` (required columns intercept and treatment),
  dropping covariates one at a time in that routine's order (last first) until a fit converges with a finite
  treatment coefficient and no coefficient on the separation boundary (`POISSON_WARM_START_COEF_EDGE`); if every
  covariate goes, the treatment-only fit. The kept columns are stored and used by the Wald CI / p-value, the
  randomization statistic, the bootstrap workers and the weighted refit. Each public call raises one
  `edi_covariate_dropped_warning` naming the dropped covariates (reason `full_fit_unusable`, or
  `treatment_only_fallback`), silent inside resampling. If even the treatment-only fit fails the NA keeps its reason
  (implemented 2026-11-29, agent).
- **Why:** the owner: "Drop covariates using the column-drop routine its own bootstrap refit already uses. This will
  eventually result in (c) treatment only."
- **Rejected:** (a) keep the NA.

<a id="DECISION-v1.0.7-TODO-177"></a>
### DECISION-v1.0.7-TODO-177: Larger groups in the mixed-model kernels

The R and Python kernels accept arbitrary group IDs. Comparisons for groups of 3–6 give the expected
likelihood at moderate random-effect SD. With the colon groups of six, 80 fixed nodes understate the
negative log-likelihood by 8.207 at the EDI fit, which makes an inferior parameter vector look better
than the adaptive reference. Poisson also needs substantially more than its default fixed node count
on some ordinary fits. The group layout and accumulation survive row reordering.

- **A. Preserve larger-group support.** Use adaptive quadrature on groups larger than two rows, and
  validate objective, score and Hessian against independent integration. Existing package and direct
  kernel callers retain the same input domain. This changes fit results and needs native verification.
- **B. Restrict the affected kernels to singleton/pair inputs.** Reject unsupported cluster sizes
  explicitly, and update the R and Python contract and existing tests that use larger groups.

Recommendation: A. The reference checks show that the likelihoods are well defined and can be
evaluated for these inputs, which the existing tests exercise. Keep the pair/singleton path and its
existing cost while qualifying the adaptive path.

- **Ruling (2026-12-11, owner):** Preserve the existing singleton and pair path. For supported larger groups, qualify adaptive quadrature where independent integration shows that fixed quadrature is inaccurate. Compare objective, score, Hessian and fitted parameters on the same data before enabling the native change in R or Python.

<a id="DECISION-v1.0.7-TODO-169"></a>
### DECISION-v1.0.7-TODO-169: Cauchit `~.` likelihood tests oversized only because the study feeds it latent-logistic data: give it cauchit data, accept the rows, or add robust tests?

- **TODO:** [v1.0.7-TODO-169](release_v1_0_7.md#todo-169): **`InferenceOrdinalCauchitRegr`: score / LR / gradient oversized, confirmed at n = 50, 200 and 1000.**
- **Question:** the calibration study drew every ordinal response from a latent-logistic model (`cal_gen_y()`:
  `eta + rlogis(n)` cut at -1, 0, 1), so the cauchit model was misspecified; with covariates (`~.`) its model-based
  variance is then too small even under the sharp null (Rosenblum and van der Laan 2009). The class itself is correct
  (matches `ordinal::clm(link = "cauchit")` rejection for rejection).
- **Options on the table:** (a) give the cauchit class latent-Cauchy calibration data through a new `CAL_DGP_BY_CLASS`
  entry (no package change; the study then no longer measures the class under link misspecification); (b) keep the
  logistic data and accept the `~.` rows in `calibration_study_accepted.csv` citing the TODO, with a roxygen note;
  (c) add robust (sandwich) score / LR / gradient tests to the ordinal cumulative-link classes (v1.1.0-TODO-174
  machinery), opt-in, as a v1.1.0 feature.
- **Evidence at the time:** FixediBCRD@0.2 n = 1000 `~.`, 1000 replicates: logistic data Wald / score / LR / gradient
  0.073 / 0.066 / 0.075 / 0.076 (sandwich score 0.049); Cauchy data 0.049 / 0.048 / 0.051 / 0.051. FixedBinaryMatch
  n = 200 `~.`: logistic 0.084 / 0.077 / 0.089 / 0.093, Cauchy 0.042 / 0.044 / 0.048 / 0.050. Robust / model Wald
  chi-square ratio 0.88-0.89 at n = 1000-3000 on logistic data, 1.00 on Cauchy data: a constant variance shortfall,
  not a non-regularity.
- **Ruling:** 2026-11-27, owner: (a). `CAL_DGP_BY_CLASS` maps `InferenceOrdinalCauchitRegr` to a new dgp
  `ordinal_cauchit` (`calibration_fast_tier_common.R`), so the class is calibrated against data from its own model.
  No R/EDI change.
- **Why:** No reason recorded.
- **Rejected:** (b) accept the `~.` rows; (c) robust likelihood tests for the ordinal classes as a v1.1.0 item.
- **Related:** [DECISION-v1.0.7-TODO-23](#DECISION-v1.0.7-TODO-23) (log-binomial class given
  logistic data) is the same pattern; it was still pending at this ruling and was ruled the same way later that day.
- **Extended 2026-11-27 (owner):** the ruling also covers `InferenceOrdinalKKCLMMCauchit`, mapped to the same
  `ordinal_cauchit` dgp in `CAL_DGP_BY_CLASS` (the harness generates no pair or random effect for KK classes, so no
  KK-specific variant is needed).

<a id="DECISION-v1.0.7-TODO-159"></a>
### DECISION-v1.0.7-TODO-159: Weibull `~1` model-based tests oversized from omitted covariates: accept the rows as inherent, or add robust tests?

- **TODO:** [v1.0.7-TODO-159](release_v1_0_7.md#todo-159): **`InferenceSurvivalWeibullRegr`: Wald / LR / gradient oversized at n = 1000 with `~1`, and score oversized at every n.**
- **Context:** unlike v1.0.7-TODO-23 / -169, the study's survival data ARE the class's model (Weibull AFT in the five
  covariates, `cal_gen_y()`), so `CAL_DGP_BY_CLASS` is not the lever: `~.` is nominal. The excess comes from `~1`
  itself: dropping prognostic covariates turns the times into a Weibull mixture (fitted shape 1.12 vs 1.5), and the
  Weibull AFT, not being a canonical GLM, then has a model-based variance for beta_T that is too small even under the
  sharp null with randomized treatment. The class matches `survival::survreg` rejection for rejection. Precedents:
  HurdlePoisson `~1` got robust tests by default ([DECISION-v1.1.0-TODO-174](COMPLETED_DECISIONS.md#DECISION-v1.1.0-TODO-174));
  Weibull-frailty `~1` on matched designs was ruled inherent ([DECISION-v1.1.0-TODO-184](COMPLETED_DECISIONS.md#DECISION-v1.1.0-TODO-184)).
- **Options:**
  (a) Rule the `~1` cells inherent misspecification: the confirmed `~1` rows go into `calibration_study_accepted.csv`
  citing v1.0.7-TODO-159, with a "Covariates omitted" paragraph in the class roxygen. No result changes.
  (b) Add robust likelihood tests to `InferenceSurvivalWeibullRegr` through the v1.1.0-TODO-174 machinery
  (`score_contributions` in `get_likelihood_test_spec()` plus `supports_robust_likelihood_tests()`; the
  right-censored per-subject scores are closed form, interval-censored ones need the general kernel) and a sandwich
  Wald SE. Opt-in leaves the default rows failing (then also (a)); as the default it changes results for every
  Weibull user, `~.` included (robust 0.045-0.068 there, no worse than model-based).
  (c) Both: (a) now, (b) as a v1.1.0 item covering the Weibull family (WeibullRegr and the frailty classes).
- **Evidence (2026-11-27, agent; table in the TODO):** FixedBernoulli n = 1000 `~1`, all four tests 0.088 (campaign
  seeds, 400 reps) / 0.074 (fresh seeds, 500 reps); hand-coded sandwich score 0.065 / 0.056, `survreg(robust = TRUE)`
  Wald 0.060 / 0.050. `~.`: 0.045 / 0.062. Rerandomization@0.2 n = 1000 `~1`: 0.047-0.050 (balance masks it).
- **Recommendation (agent):** (c). The `~1` excess is the model, not the code, and a 0.07-0.09 size is within what
  DECISION-v1.1.0-TODO-184 accepted; robust tests are worth having but are a feature, not a 1.0.7 fix.
- **Raised:** 2026-11-27, by the agent investigating v1.0.7-TODO-159 / -160 / -161.
- **Update 2026-12-04 (owner ruling elsewhere):** the default half is decided by
  [DECISION-v1.1.0-TODO-294d](COMPLETED_DECISIONS.md#DECISION-v1.1.0-TODO-294d): robust by default wherever the
  class can compute it. For the Weibull family that means (1) the default Wald SE becomes the tier-3 robust SE
  (HC1; DECISION-v1.1.0-TODO-294 / -299f, built by the HC plan's TODO-5 and TODO-20), and (2) `edi_asymp(variance =
  "auto")` becomes `"robust"` once the Weibull per-unit scores exist and the robust tests pass the n = 50 check (HC
  plan TODO-25). What is left here is the v1.0.7 interim: accept the confirmed `~1` rows citing v1.0.7-TODO-159
  until the v1.1.0 robust defaults land, then prune them (option (c)'s first half), or leave them failing until then.
  **Recommendation (Claude, 2026-12-04):** accept them as interim, with that pruning condition in the reason text.

- **Ruling (2026-12-11, owner):** Temporarily accept the confirmed treatment-only Weibull rows attributable to omitted-covariate misspecification. Apply the same rule to TODO-160 rows with the same documented cause. Retire the exceptions once the approved v1.1.0 robust defaults pass the corresponding calibration cells.

<a id="DECISION-v1.0.7-TODO-156"></a>
### DECISION-v1.0.7-TODO-156: Quantile classes: confirm dropping the jackknife (agent's call), or keep it with a quantile-specific NA reason?

- **TODO:** [v1.0.7-TODO-156](release_v1_0_7.md#todo-156): **The quantile classes offer a jackknife that is NA on clean data, and the warning blames separation.**
- **Context:** `InferenceContinQuantileRegr`, `InferencePropQuantileRegr` and the four KK quantile classes
  (Contin/Prop x IVWC/OneLik) composed the `Jackknife` component. On clean interior data (n = 60, Bernoulli design,
  seed 1) both non-KK classes return an NA jackknife-Wald CI with reason `jackknife_extreme_summary`, whose text said
  the cause is "typical[ly]" separation. The delete-1 jackknife variance is inconsistent for sample quantiles
  (Efron 1982, ch. 3; Shao & Tu 1995): the leave-one-out quantile takes only a couple of distinct values, so the
  jackknife SE does not converge and the bias-vs-SE guard trips often.
- **Options:**
  (a) **Implemented 2026-11-27 (agent's judgment call):** drop the `Jackknife` component from the six classes (class
  definitions and `inference_class_registry.R`). `compute_jackknife_*` and `approximate_jackknife_distribution_beta_hat_T`
  disappear from these classes, `supports("jackknife")` is FALSE, `InferenceSuite` schedules no jackknife task, and the
  small-sample help table loses its jackknife row on the next roxygen run. BCa bootstrap CIs are unaffected (their
  acceleration jackknife is NonparametricBootstrap's private helper). Breaking for any user who called the quantile
  jackknife, but those calls were unreliable anyway.
  (b) Keep the jackknife and add a quantile-specific NA reason (e.g. `jackknife_nonsmooth_quantile`) with its own
  text, or always report NA like the Wilcoxon classes (`jackknife_always_nonestimable() = TRUE`). No API change, but the
  classes keep advertising a procedure that is not valid for them.
  Either way the generic `jackknife_extreme_summary` text now names separation as one possible cause among others
  (done, applies to every class).
- **Evidence:** repro above; `tests/testthat/test-quantile-classes-offer-no-jackknife.R` (48 expectations, pass).
- **Recommendation (agent):** (a). A procedure that is inconsistent for the estimator should not be offered; the
  delete-d (d ~ sqrt(n)) jackknife would be valid but is a feature, not a 1.0.7 fix, and m-out-of-n / subsampling
  already cover that ground for these classes.
- **Raised:** 2026-11-27, by the agent fixing v1.0.7-TODO-156.
- **Ruling:** 2026-12-03, owner: (a), keep the drop. The `Jackknife` component stays off the six quantile classes
  (`InferenceContinQuantileRegr`, `InferencePropQuantileRegr` and the four KK quantile classes), as implemented 2026-11-27.
- **Why:** the owner accepted the recommendation: a procedure that is inconsistent for the estimator should not be
  offered; a valid delete-d (d ~ sqrt(n)) jackknife is a feature, not a 1.0.7 fix, and m-out-of-n / subsampling already
  cover that ground. Cost accepted: breaks anyone who called the quantile jackknife, whose results were unreliable anyway.
- **Rejected:** (b) keep the jackknife with a quantile-specific NA reason or always-NA.
- **Revisit if:** a delete-d jackknife for quantile classes is added as a feature.

<a id="DECISION-v1.0.7-TODO-148d"></a>
### DECISION-v1.0.7-TODO-148d: Completely separated ordinal fits under the tight L-BFGS tolerance: accept the new covariate drop, or keep the old stopping point?

- **TODO:** [v1.0.7-TODO-148](release_v1_0_7.md#todo-148).
- **Context:** with L-BFGS at `tol = 1e-14` (DECISION-v1.0.7-TODO-148a), a fit with no finite MLE runs further toward
  infinity before it stops. On `tests/testthat/test-ordinal-adj-cat-logit-migration-golden.R`'s fixture (n = 32,
  completely separated: the negative log-likelihood goes to 0) the adjacent-category full fit's treatment estimate
  moves from 125.9 (tol 1e-6, SE about 4,500) to 247.7, its information matrix becomes singular, the SE is `NA`, and
  the class drops covariate `z` with `edi_covariate_dropped_warning` and reports the reduced model. The golden's
  `expect_silent()` fails on that warning; it passed before. No other ordinal test changed (116 files: 19,342 pass,
  8 fail, the other 7 identical on the unchanged tree).
- **Options:** (a) accept: the old result was a meaningless stopping point; let the golden expect the
  covariate-dropped warning on this fixture (or use a non-separated fixture); (b) keep the old behaviour on separated
  data: e.g. fall back to the default tolerance when the tight fit's information is singular, so the fit reports
  what it reported before; (c) detect separation before tightening (the cumulative-link classes already have a
  separation check; the adjacent-category class would need one) and report the fit as non-estimable.
- **Evidence:** fixture probe on the installed `EDI_UNITY=0` build: tol 1e-6 / 1e-10 / 1e-14 give b1 125.9 / 212.0 /
  247.7, NLL 4.9e-6 / 3e-10 / 0, ssq_b_j 2.0e7 / 3.9e11 / `NA`; all report `converged = TRUE` without hitting the cap.
- **Recommendation (agent):** (a) for v1.0.7, with (c) as a follow-up TODO, since no MLE exists and neither stopping
  point is a result.
- **Raised:** 2026-12-07, by the agent implementing DECISION-v1.0.7-TODO-148a.
- **Ruling:** 2026-12-07, owner: (a) accept; then, the same day, change the golden to a dataset that has an MLE.
  The shared `inference_migration_complete_design("ordinal")` outcome is a deterministic cut of the covariates, so
  it is completely separated for every seed. The AdjCat golden now builds its own design (same design class,
  covariates, linear predictor and seed, plus logistic noise in the outcome: finite MLE, estimate 0.91) and keeps
  its plain `expect_silent()`; 31 pass.
- **Why:** owner asked whether the golden's point is "no MLE exists"; it is not (it checks legacy == migrated
  outputs), so the fixture should have an MLE.
- **Rejected:** (b) the old stopping point on separated data; (c) separation detection as part of this fix.
- **Revisit if:** the PO / cloglog / cauchit migration goldens, which use the same separated shared fixture and
  already failed before v1.0.7-TODO-148, are moved to a fixture with an MLE the same way.
- **Follow-up 2026-12-07 (agent, owner request):** done. The fixture is now `inference_migration_ordinal_golden_design()`
  in `tests/testthat/helper-inference-migration-harness.R`, used by all four ordinal migration goldens (PO 32, cauchit
  32, cloglog 32, AdjCat 31 pass); the three that failed before v1.0.7-TODO-148 now pass.

<a id="DECISION-v1.0.7-TODO-148b"></a>
### DECISION-v1.0.7-TODO-148b: Ordinal classes still ignore `set_optimization_alg()`

- **TODO:** [v1.0.7-TODO-148](release_v1_0_7.md#todo-148).
- **Context:** the TODO's fix list includes "forward `optimization_alg`" (PO, cloglog, probit and cauchit call the kernels
  with the L-BFGS default, so `set_optimization_alg("newton_raphson")` does nothing), but its done-when does not. The
  agent ticked the TODO on the done-when (both repros pass) and did not forward the setting.
- **Options:** (a) forward `private$optimization_alg` in v1.0.7, under this TODO (untick it until done); (b) a new
  v1.0.7 or v1.1.0 TODO for it, TODO-148 stays ticked; (c) drop it: with the polish every fit already ends at the MLE,
  so the setting changes only the path, not the result.
- **Evidence:** after the polish, logit, probit and cloglog match `clm` to 1e-8 or better and cauchit to 7.8e-6 on the
  checked fixtures, whatever the setting.
- **Recommendation (agent):** (b), as a small API-consistency item for v1.1.0.
- **Raised:** 2026-12-07, by the agent implementing v1.0.7-TODO-148.
- **Ruling:** 2026-12-07, owner: (a) pass it through, under v1.0.7-TODO-148.
- **Why:** "it is useful for future experiments, and the user expects the option to be there" (owner).
- **Rejected:** (b) a separate TODO; (c) drop it.
- **Revisit if:** Newton-Raphson chosen by a user fails where L-BFGS succeeds (the implementation falls back to
  L-BFGS in that case; a fallback rate that matters would argue for a warning).

<a id="DECISION-v1.0.7-TODO-148a"></a>
### DECISION-v1.0.7-TODO-148a: Ordinal Newton polish acceptance rule

- **TODO:** [v1.0.7-TODO-148](release_v1_0_7.md#todo-148).
- **Context:** `ordinal_fit_newton_polish()` (`R/EDI/R/inference_ordinal_proportional_odds.R`, called from
  `ordinal_fit_scaled()`, so every ordinal fit and null refit that uses it) refits an L-BFGS result with Newton-Raphson
  warm-started at its solution. As built it keeps the Newton fit only when it converges, has finite parameters, does
  not raise the negative log-likelihood, and moves no parameter by more than 1e-2 x (1 + |value|). `estimate_only`
  fits return no log-likelihood, so for them the NLL check is skipped. Fits run with Newton-Raphson already are left
  alone.
- **Options:** (a) keep as built; (b) a different shift cap (the observed L-BFGS gaps are 1e-5 to 1e-3; tighter, e.g.
  1e-3, risks skipping genuine corrections, looser lets quasi-separated fits move); (c) no shift cap, relying on the
  existing separation guards; (d) for `estimate_only` fits, evaluate the NLL with an extra kernel call so they get the
  same check; (e) instead of a polish, tighten the L-BFGS `tol` / `maxit` (the TODO's other option; `tol = 1e-10,
  maxit = 500` still left 1e-6 on one fixture, and it costs every fit).
- **Evidence:** without the shift cap, a quasi-separated golden fixture's polish moved toward infinity. With it, the
  F5 repro matches `clm` (cauchit 2.3e-6, the rest 1e-8 or better) and 116 ordinal test files show no new failures.
  Without the `estimate_only` polish, an `estimate_only` fit and a full fit differed by 1.75e-4
  (`test-prop-odds-weighted-bootstrap-reference.R`). Cost: one extra Newton fit per ordinal fit, not measured; a G2
  timing run of the ordinal benchmark sections would show it.
- **Recommendation (agent):** (a), with a G2 timing check of `models-ordinal` before the release; after measuring,
  revised to (e) (see Evidence added at the ruling).
- **Raised:** 2026-12-07, by the agent implementing v1.0.7-TODO-148.
- **Evidence added at the ruling:** on 20 well-scaled fixtures x 4 links, L-BFGS at `tol = 1e-14`, `maxit = 5000`
  always converged, never hit the cap (at most 20 iterations) and ended within 3.7e-7 of the Newton-Raphson MLE, at
  about 0.30 ms per fit against 0.24 ms at `tol = 1e-6` and 0.45 ms for L-BFGS plus the polish.
- **Ruling:** 2026-12-07, owner: (e) tighten L-BFGS, with no polish, so only the chosen algorithm runs. The cauchit,
  cloglog and probit `*_with_var_cpp` kernels hard-coded `tol = 1e-6` / `maxit = 100`; follow-up ruling the same
  day (owner, option 1 of 2): give them `maxit` and `tol` arguments in C++ (defaults unchanged) rather than an
  R-only two-call workaround.
- **Why:** "doesn't the user expect just one algorithm to run? Can't we go with (e) and tighten even more?"
  (owner).
- **Rejected:** (a) the Newton polish as built; (b) a different shift cap; (c) no shift cap; (d) an NLL check for
  `estimate_only` fits; a named two-stage algorithm (`"lbfgs_newton"`) as the default (owner suggestion, not
  chosen); the R-only two-call workaround for the `*_with_var_cpp` kernels.
- **Revisit if:** an ordinal fit on hard data (quasi-separation, sparse categories) runs to `maxit` and reports
  `converged = FALSE` because of the tight tolerance, or a G2 timing run shows the extra iterations matter.

<a id="DECISION-v1.0.7-TODO-145"></a>
### DECISION-v1.0.7-TODO-145: KK cond-logit GLMM / reservoir-logit: keep the fixed |treatment log OR| > 10 non-estimable cap, or make it an option?

- **TODO:** [v1.0.7-TODO-145](release_v1_0_7.md#todo-145): **Flagged non-estimable fits return NA (or a 0 estimate) with no warning.**
- **Context:** on a KK design with no treated events, `InferenceIncidKKCondLogitGLMMOneLik` reported a diverged
  treatment log odds ratio (about -24.6, and -26.6 on the next call as the warm start drifted) with only the SE
  flagged: its only coefficient check is `max_abs_reasonable_coef` (default 50, a constructor argument) on all
  coefficients. The fix (2026-11-29) adds a private `max_abs_reasonable_treatment_coef = 10` to
  `inference_incidence_KK_cond_logit_glmm_abstract.R` (both the GLMM and the incidence reservoir-logit branches): a
  larger |treatment coefficient| is non-estimable with reason `joint_likelihood_extreme_treatment_coefficient` and one
  warning. 10 is the cap `InferenceIncidKKCondLogitOneLik` already uses (`kk_clogit_combined_extreme_treatment_coefficient`).
  It is not a constructor argument, so a user who raises `max_abs_reasonable_coef` still gets the cap of 10.
- **Options:** (a) keep the fixed cap of 10 (current); (b) use `min(10, max_abs_reasonable_coef)`, or expose the cap
  as a constructor argument; (c) replace the cap with a data check (an arm with no events, or all events, among the
  informative pairs and the reservoir), which has no threshold but misses separation that is not a whole empty arm.
- **Evidence:** repro in `test-nonestimable-estimate-warns-once-with-reason.R`; the existing GLMM and cond-logit tests
  pass unchanged with (a). The cap also applies to `InferencePropKKGLMM` (the GLMM branch), where a log-odds
  treatment effect above 10 is equally implausible.
- **Recommendation (agent):** (a), consistent with the OneLik class.
- **Ruling:** 2026-11-29, owner: (b), as a constructor argument: `max_abs_reasonable_treatment_coef`, default 10,
  with the same name and default in `InferenceIncidKKCondLogitOneLik` (replacing its hard-coded private
  `max_abs_reasonable_coef = 10`) and in the KK GLMM classes (`InferenceAbstractKKCondLogitGLMM`,
  `InferenceIncidKKCondLogitGLMMOneLik`, `InferenceIncidKKCondLogitGLMMIVWC`, `InferencePropKKGLMM`). It is independent
  of `max_abs_reasonable_coef` (no `min()` coupling). Done 2026-11-29.
- **Why:** owner: "why can't we give the user a option"; then "add the option in both places with same default".
- **Rejected:** (a) a fixed, non-configurable cap; (c) a data check in place of the cap.
- **Raised:** 2026-11-29, by the agent fixing v1.0.7-TODO-145.

<a id="DECISION-v1.0.7-TODO-137"></a>
### DECISION-v1.0.7-TODO-137: Hurdle summaries: which sign convention for the `hurdle:` rows (P(Y = 0) as HurdlePoisson prints, or P(Y > 0) as both help pages say)?

- **TODO:** [v1.0.7-TODO-137](release_v1_0_7.md#todo-137): **`get_summary()` SEs disagree with the Wald SE for ZIP, HurdlePoisson and KK GLMM, and are all NA for HurdleNegBin.**
- **Context:** the fix gave `InferenceCountHurdleNegBin` a `get_summary()` table with HurdlePoisson's row labels
  (`conditional:<name>`, `hurdle:<name>`). Both help pages define the hurdle part as
  P(Y > 0) = logit^-1(X^h gamma^h). HurdleNegBin's `hurdle:` rows print that gamma^h
  (its kernel's `hurdle_b`). HurdlePoisson's `hurdle:` rows print the joint kernel's zero-part coefficients, which
  model P(Y = 0) (`zero_augmented_poisson_mean_from_theta()`: `pi = plogis(Xzi %*% b_zi)` is P(Y = 0) for a
  hurdle), i.e. -gamma^h. On the same data the two tables' `hurdle:` rows have equal magnitudes and SEs
  (within 1%) and opposite signs (`hurdle:(Intercept)` -0.442 for HurdlePoisson, +0.442 for HurdleNegBin).
- **Options:** (a) keep both as they are (agent's interim choice): HurdleNegBin matches its own help page,
  HurdlePoisson does not, and the two tables disagree in sign; (b) negate HurdlePoisson's printed `hurdle:` rows so
  both print gamma^h as documented (a printed-output change for HurdlePoisson; its internals and
  `zero_coefficients` stay as they are); (c) negate HurdleNegBin's rows to match HurdlePoisson and change both help
  pages to define the hurdle part as P(Y = 0) (`pscl::hurdle()` reports its zero hurdle as P(Y > 0), `glmmTMB`'s
  `ziformula` with a truncated family as P(Y = 0), so either has precedent).
- **Evidence:** scratch run 2026-11-27 on the zero-augmented data of
  `tests/testthat/test-count-get-summary-treatment-se-matches-wald.R` (n = 120, `~ x1 + x2`, seed 1).
- **Recommendation (agent):** (b): one convention, the documented one, with the smallest change.
- **Ruling:** 2026-11-29, owner: (b), flip the sign: `InferenceCountHurdlePoisson`'s printed `hurdle:` rows are
  negated in `record_zero_augmented_fit_summary()` so they show gamma^h for P(Y > 0), as both help pages say and as
  `InferenceCountHurdleNegBin` and `pscl::hurdle()` print. SEs, internals and `zero_coefficients` are unchanged.
- **Why:** No reason recorded.
- **Rejected:** (a) keep both as they are; (c) switch HurdleNegBin and both help pages to P(Y = 0).
- **Raised:** 2026-11-27, by the agent fixing v1.0.7-TODO-137.

<a id="DECISION-v1.0.7-TODO-133"></a>
### DECISION-v1.0.7-TODO-133: Combined Evidence clipping: keep the new lower floor 1e-300, or restore the 1e-4 floor and only document it?

- **TODO:** [v1.0.7-TODO-133](release_v1_0_7.md#todo-133): **Suite print and Combined Evidence: row-vs-class counts, single-inference groups, the 1e-4 Cauchy floor, mangled numbers.**
- **Context:** `run_all_inference_combine_pvalues()` clipped every p-value to `[1e-4, 1 - 1e-4]` before the Cauchy
  combination, so the combined p could not fall much below 1e-4. On the ordinal F10 table (docs-scenarios run
  44883784401) it returned 1.05e-4, larger than 19 of its 21 inputs. The floor was not in `?InferenceSuite`.
- **Options:** (a) (agent's choice, implemented 2026-11-28) floor 1e-300, which only guards an exact 0; upper cap
  kept at `1 - 1e-4`; the transform is computed as `cospi(p) / sinpi(p)` and the p-value as `atan(1 / T) / pi`, so
  it is accurate for tiny p. The combined p now matches the Liu and Xie (2020) formula to 1e-8 relative error.
  Combined p-values on tables with p < 1e-4 change (they get smaller). (b) restore the 1e-4 floor and only document
  it: no numeric change, but the combined p stays capped near 1e-4 and can exceed most of its inputs. (c) also drop
  the upper cap (clip at `1 - 1e-300`): matches the formula everywhere, but one p-value equal to 1 then adds a term
  near -3e299 that wipes out all the other evidence.
- **Evidence:** test `R/package_tests/testthat_bulk/test-inference-suite-print-row-class-counts-singleton-groups-cauchy-floor-and-intact-numeric-cells.R`
  (21-input table shaped like F10: combined p below 1e-4 and equal to the Liu-Xie formula to 1e-8). Liu and Xie
  (2020, JASA 115(529), 393-402) recommend the `1 / (p * pi)` approximation for tiny p, not a floor.
- **Recommendation (agent):** (a).
- **Ruling:** 2026-11-29, owner: (a), keep the 1e-300 lower floor (implemented 2026-11-28); upper cap stays at `1 - 1e-4`.
- **Why:** No reason recorded.
- **Rejected:** (b) restore the 1e-4 floor and only document it; (c) also drop the upper cap.
- **Raised:** 2026-11-28, by the agent fixing v1.0.7-TODO-133.

<a id="DECISION-v1.0.7-TODO-102"></a>
### DECISION-v1.0.7-TODO-102: Real-data crash corpus: keep the four case-construction choices the first build made?

- **TODO:** [v1.0.7-TODO-102](release_v1_0_7.md#todo-102): **Real-data crash corpus: a push-triggered CI job that runs every applicable inference class on every catalog trial and counts errors, non-convergence and NAs.**
- **Question:** the catalog names the treatment and outcome columns but not how to code a multi-arm trial or how big a
  case may get; the first build (`R/package_tests/real_data_catalog.R`, `real_data_crash_corpus.R`) made four choices
  that shape the baseline.
- **Options on the table:** for each, (a) keep as built or (b) the alternative: (1) subsample trials above 5,000 rows to
  5,000 vs no cap; (2) control vs the first other arm (other arms dropped) vs pooling every non-control arm; (3) the
  percentile bootstrap CI at B = 49 vs the class default (BCa, which refuses at that B); (4) an NA that EDI explains
  with a warning counts as `nonestimable` vs every NA is `na`.
- **Ruling:** 2026-11-26, owner: (1) amended: trials above 5,000 rows are subsampled to 2,000 (per arm, seeded;
  `--subsample-above 5000 --n-max 2000`), trials up to 5,000 rows stay whole; (2), (3) and (4) kept as built.
- **Why:** No reason recorded.
- **Rejected:** no cap; a 5,000-row cap; pooling the non-control arms; the BCa default at crash-test B; counting
  explained NAs as `na`.
- **Evidence at the time:** first full run 2026-11-26: 161 trials, 2,371 cases; 450 explained NAs, 299 silent NAs, 107
  timed-out cases, 0 errors.

<a id="DECISION-v1.0.7-TODO-64b"></a>
### DECISION-v1.0.7-TODO-64b: Real Newcombe intervals for the KK risk difference: which combination method, and does DECISION-v1.0.7-TODO-22 wait for it?

- **TODO:** [v1.1.0-TODO-303](release_v1_1_0.md#todo-303): **The KK "Newcombe" risk-difference class uses Wald variances.**
- **Context:** the TODO was v1.0.7-TODO-64 until 2026-12-04. [DECISION-v1.0.7-TODO-64](COMPLETED_DECISIONS.md#DECISION-v1.0.7-TODO-64) (2026-12-04) ruled to implement
  real Newcombe intervals and keep the name. Plan:
  [`kk_newcombe_risk_diff_intervals.md`](../new_feature_plans/v1_1_0/kk_newcombe_risk_diff_intervals.md). Paired
  Method 10 (pairs) and independent Method 10 (reservoir) each give an asymmetric interval, and there is no standard
  inverse-variance combination of the two.
- **Release:** ruled 2026-12-04 (owner): v1.1.0, recorded with [DECISION-v1.0.7-TODO-64](COMPLETED_DECISIONS.md#DECISION-v1.0.7-TODO-64).
- **Choice 2, combination.** (a) Symmetric variance backed out of each interval's half-width, then today's Wald IVWC
  (simplest; loses the asymmetry). (b) MOVER (Zou and Donner 2008) with weights from those backed-out variances, and
  a p-value from inverting the interval (keeps the asymmetry; closed form; the same device Newcombe's independent
  Method 10 uses). (c) Invert a stratified score test over the two parts (principled, consistent test and CI, but not
  Newcombe and more work). (d) MOVER with weights by part size (no weight noise; less efficient).
- **Choice 3.** Should [DECISION-v1.0.7-TODO-22](#DECISION-v1.0.7-TODO-22) (n = 50 Wald oversize; Agresti-Caffo vs
  accept) wait for this plan's calibration step, which may supersede it? Resolved 2026-12-11: the v1.0.7
  exceptions were accepted now. Choice 2 remains pending.
- **Recommendation (Claude):** Choice 2 (b), with (a) and (d) as
  comparison rows in the calibration step and (c) as the fallback; Choice 3 yes.
- **Raised:** 2026-12-04, by Claude, writing the plan at the owner's request.
- **Ruling:** 2026-12-12, owner: Choice 2 (b), MOVER (Zou and Donner 2008) with weights from the variances backed out of each part's 95% interval and a p-value that inverts the interval, "and ensure it's documented". Choice 3: DECISION-v1.0.7-TODO-22 does **not** wait for this plan's calibration step; it is ruled on its own.
- **Why:** no reason recorded.
- **Rejected:** Choice 2 (a) symmetric variance then Wald IVWC, (c) stratified score-test inversion, (d) MOVER with size weights; Choice 3 "wait for the calibration step".
- **Done 2026-12-12 (Claude):** implemented, see v1.1.0-TODO-303.

<a id="DECISION-v1.0.7-TODO-64"></a>
### DECISION-v1.0.7-TODO-64: KK "Newcombe" risk difference uses Wald variances: implement the Newcombe (Wilson-score) intervals, or rename the class?

- **TODO:** [v1.1.0-TODO-303](release_v1_1_0.md#todo-303): **The KK "Newcombe" risk-difference class uses Wald variances.**
- **Context:** `InferenceIncidKKNewcombeRiskDiff` (exported; component `KKNewcombeRiskDiffIVWC`,
  `R/EDI/R/inference_incidence_KK_newcombe_ivwc_univ.R`) combines a matched-pair risk difference and a reservoir
  risk difference by inverse-variance weighting. Both component variances are Wald (large-sample) variances:
  var_m = (p10 + p01 - (p10 - p01)^2) / n, and var_r = pRT(1 - pRT)/nRT + pRC(1 - pRC)/nRC. The roxygen (since
  21e0679a) says so. The class name promises Newcombe's Wilson-score intervals (paired Method 10 and
  independent Method 10 of Newcombe 1998). The non-KK sibling `InferenceIncidNewcombeRiskDiff` appears in the
  calibration truths; check whether it has the same naming issue before ruling.
- **Options:**
  (a) Implement Newcombe: Wilson-score hybrid intervals for each component (paired Method 10 for the pairs,
  independent Method 10 for the reservoir), then combine. It is not obvious how two Wilson-score intervals should be
  combined by IVW (e.g. back out a variance from each interval's half-width, or combine on a transformed scale).
  That is a methods question and probably a v1.1.0 feature by the entry rule. It changes results, and calibration
  coverage must be rechecked (NEWS).
  (b) Rename to a name that describes the method (e.g. `InferenceIncidKKWaldRiskDiff` /
  `...KKRiskDiffIVWCWald`), keeping `InferenceIncidKKNewcombeRiskDiff` as a deprecated alias for one release. No
  result change. It is a user-facing API change, so by the entry rule it would also have to wait for v1.1.0
  unless the owner makes an exception.
  (c) Keep the name; the docs already state the variances are Wald. Close the TODO as documented.
- **Evidence:** 2026-12-03, agent. Code read only; nothing run.
- **Recommendation (agent):** (c) for v1.0.7, since (a) and (b) both exceed the fixes-only rule, with a v1.1.0 TODO
  for (a) if Newcombe intervals are wanted.
- **Raised:** 2026-12-03, by the agent working v1.0.7-TODO-64.
- **Ruling:** 2026-12-04, owner: (a), implement real Newcombe intervals (Wilson-score hybrid: paired Method 10 for the matched pairs, independent Method 10 for the reservoir) and keep the name `InferenceIncidKKNewcombeRiskDiff`, which then describes the method, as the non-KK `InferenceIncidNewcombeRiskDiff` already does. Not ruled: how the two component intervals are combined (the class combines by inverse-variance weighting; one candidate is a variance backed out of each interval's half-width), to be settled in a short plan before code; and the release. Release ruled later the same day (owner, 2026-12-04): v1.1.0; the TODO moved from v1.0.7-TODO-64 to v1.1.0-TODO-303 and the plan to `new_feature_plans/v1_1_0/`. Until it ships, the docs keep saying the variances are Wald.
- **Why:** no reason recorded. (Claude's note when asked for a new name: with real Newcombe intervals the current name is accurate, so a rename would only break user code.)
- **Rejected:** (b) rename the class (e.g. `InferenceIncidKKWaldRiskDiff`) with a deprecated alias; (c) keep the Wald variances under the Newcombe name.
- **Consequences:** results change; NEWS entry and a calibration coverage recheck when it lands.

<a id="DECISION-v1.0.7-TODO-52"></a>
### DECISION-v1.0.7-TODO-52: Warn whenever the shared design-matrix rank check drops a column, or stay silent as today?

- **TODO:** [v1.0.7-TODO-52](release_v1_0_7.md#todo-52): **The shared design-matrix rank check silently drops an
  innocent column at large covariate offsets.**
- **Context:** the wrong-output half is fixed. `drop_linearly_dependent_cols()` now runs its rank test on a centred,
  unit-norm copy (`edi_rank_test_scaled_copy()`, `R/EDI/R/helper_model_matrix.R`), so the colon repro keeps all 11
  columns at every offset and `InferenceContinOLS` matches `lm` (163.7719). The TODO also asks to "warn whenever a
  column is dropped". `drop_linearly_dependent_cols()` sits under `create_design_matrix()` for every
  regression-type class, and genuinely collinear columns are routine there (factor dummies that alias, a covariate
  duplicated in the formula, a design-formula strata column). Today those drops are silent, except the
  treatment-not-identified case, which already warns (`edi_warn_treatment_not_identified_once()`).
- **Options:**
  (a) Warn once per object with a classed warning (e.g. `edi_design_matrix_column_dropped`, naming the columns)
  whenever any column is dropped. This is the most transparent, but it adds a new warning to many existing fits, and
  tests and user code that expect silence would see it.
  (b) Stay silent for exactly collinear drops, now that the test is scale-invariant (the case that motivated the
  TODO can no longer happen silently, since it no longer happens). Keep only the existing
  treatment-not-identified warning.
  (c) Record the dropped columns on the object (e.g. in `cached_values` / a `dropped_covariates` field shown by
  `summary()`), with no warning.
- **Evidence:** 2026-12-03, agent. With the scale-invariant test, raw / scaled / age x 1000 / age + 3e4 / age + 1e5
  all keep 11/11 columns. Exactly collinear columns (`2 * age + 3`, also with age + 1e5) are still dropped. The
  existing rank-cleanup reference test passes (122) after one assertion changed: an independent 1e-9-magnitude
  column is now kept, as `lm()` keeps it.
- **Recommendation (agent):** (c), or (b) if (c) is out of scope for v1.0.7. A warning on every routine aliasing
  drop is noise, and the dangerous drop (an innocent column lost to scale) is what the fix removed.
- **Raised:** 2026-12-03, by the agent working v1.0.7-TODO-52.
- **Ruling:** 2026-12-04, owner: (b), stay silent: no warning when the rank check drops a linearly dependent column. Added by the owner: the documentation must say that such columns are dropped without warning. Done the same day: a section "Linearly dependent covariate columns are dropped without warning" in the `Inference` base-class help (`inference_all_abstract.R`), a short section in the package help `?EDI` (`EDI.R`), and the internal `create_model_matrix_from_features` doc updated for the scaled rank test. The existing `edi_treatment_not_identified_warning` (treatment in the span of the covariates, DECISION-v1.0.7-TODO-254) is not a column-drop warning and stays.
- **Why:** owner's words: "do not throw a warning for dropping a column" and "it should be indicated in the docs that columns are dropped without warning".
- **Rejected:** (a) a classed warning on every drop; (c) recording the dropped columns on the object (not asked for; could be revisited separately).
- **Applies also to:** the direct callers of `edi_reduce_preserve_cols()` / `qr_reduce_preserve_cols_cpp()` listed under v1.0.7-TODO-253.

<a id="DECISION-v1.0.7-TODO-32"></a>
### DECISION-v1.0.7-TODO-32: How should the KK mixed-model Bayesian bootstrap apply pair weights?

- **TODO:** [v1.0.7-TODO-32](release_v1_0_7.md#todo-32).
- **Context:** Applying the same weight to both observations in a pair inside the random-effect integral generally
  gives a different objective from applying that weight to the pair's integrated log-likelihood.
- **Options:**
  - (a) Keep observation weights inside the integral and document that objective.
  - (b) Weight each pair's integrated log-likelihood. Add group weights to the native GLMM and ordinal GLMM
    objectives, switch the affected callers, and compare interval coverage and refit time with `ordinal::clmm`.
    This can change Bayesian-bootstrap results.
- **Evidence:** In 200 paired ordinal-logit draws at each sample size, 195 fits at n = 50 and 199 at n = 200
  were usable under both objectives. Switching to group weighting changed the treatment coefficient by a median
  absolute 0.179 at n = 50 and 0.056 at n = 200. The investigation measured differences between objectives,
  with interval coverage still to be checked if the backend changes.
- **Ruling (2026-12-11, owner):** (b) is the long-term objective. A matched pair is one Bayesian-bootstrap
  unit. Apply its draw weight to the log of the pair likelihood after integrating its shared random effect.
  Document the current row-weighted CLMM behavior in v1.0.7. Implement and qualify the new objective in
  [v1.1.0 TODO-309](release_v1_1_0.md#todo-309).
- **Why:** Pair-level Bayesian-bootstrap weights represent the contribution of whole matched pairs to the
  empirical distribution. The integrated pair likelihood is that unit’s contribution to the fit.
- **Raised:** 2026-12-03, during the TODO-32 investigation.

<a id="DECISION-v1.0.7-TODO-23"></a>
### DECISION-v1.0.7-TODO-23: Log-binomial `~.` likelihood tests oversized because the study feeds it logistic data: give it log-link data, or accept the rows?

- **TODO:** [v1.0.7-TODO-23](release_v1_0_7.md#todo-23): **`InferenceIncidLogBinomial`: score test oversized at n = 1000.**
- **Question:** the study drew incidence from a logistic model (`cal_gen_y()`, `plogis(-0.5 + eta)`), so the log-link
  `~.` model was misspecified and its MLE sat on the exp(X b) <= 1 boundary in about 99% of n = 1000 fits: a
  non-regular estimator, with score, LR and gradient oversized and worse as n grows. The kernel fits are correct
  (they match a `constrOptim` refit).
- **Options on the table:** (a) a log-link DGP for the log-binomial class via a new `CAL_DGP_BY_CLASS` entry (no package
  change; the study then no longer measures the class under link misspecification); (b) keep the logistic data and
  accept the `~.` score / LR / gradient rows at n = 200 and 1000 with new levels and a roxygen note; (c) a
  boundary-aware or robust test (the sandwich does not help: 0.22-0.25), research for v1.1.0.
- **Evidence at the time:** `~.` score / LR / gradient on logistic data: FixedBernoulli@0.5 n = 1000 0.318 / 0.215 /
  0.192 (200 reps); FixedBlocking@0.2 n = 1000 0.242 / 0.180 / 0.128 (150); FixedBernoulli@0.5 n = 200 0.130 / 0.090 /
  0.061 (300). On log-link data (own seeds, FixedBernoulli@0.5 n = 1000, 200 reps) 0.055 / 0.050 / 0.055, Wald 0.052.
- **Ruling:** 2026-11-27, owner: (a), log-link data. `CAL_DGP_BY_CLASS` maps `InferenceIncidLogBinomial` to a new dgp
  `incidence_log` (`calibration_fast_tier_common.R`). No R/EDI change.
- **Why:** same fix as v1.0.7-TODO-169 ([DECISION-v1.0.7-TODO-169](#DECISION-v1.0.7-TODO-169)). No reason recorded
  beyond that.
- **Rejected:** (b) accept the `~.` rows with new levels; (c) a boundary-aware or robust test.
- **Follow-up:** the cap the implementation needs at n = 50 power50 / power80 is
  [DECISION-v1.0.7-TODO-23b](#DECISION-v1.0.7-TODO-23b) (ruled 2026-11-28: keep the cap).

<a id="DECISION-v1.0.7-TODO-23b"></a>
### DECISION-v1.0.7-TODO-23b: Log-link calibration data at n = 50: keep the 0.9 probability cap in the power50 / power80 cells, or shrink the effects there?

- **TODO:** [v1.0.7-TODO-23](release_v1_0_7.md#todo-23): **`InferenceIncidLogBinomial`: score test oversized at n = 1000.**
- **Context:** implementing [DECISION-v1.0.7-TODO-23](#DECISION-v1.0.7-TODO-23) (log-link data
  for the log-binomial class), the agent chose `incidence_log`: P(y = 1) = min(exp(-1.2 + 0.2 eta), 0.9), with the
  study's incidence effects scaled by 3.114 so the class's power cells sit near 20 / 50 / 80% (log risk ratio
  0.21 / 0.38 / 0.54 at n = 200). The local alternatives at n = 50 need log risk ratios 0.75 (power50) and 1.07
  (power80), which no log-link model with prognostic covariates can carry below probability 1: the cap binds for 12%
  and 66% of treated subjects there (0.25% at n = 50 power20, at most 1.2% at n = 200, never under the null). Those
  two cells are then not log-link data, and their truths reflect the cap (`~.` 0.70 / 0.91 vs log risk ratio 0.75 / 1.07).
- **Options:**
  (a) Keep the cap (as implemented): power near target at every n; the two n = 50 cells measure the class on capped
  data, where the log-link MLE is often at the boundary (as v1.0.7-TODO-7 / v1.1.0-TODO-178 already cover at n = 50).
  (b) Shrink the effect for this dgp at n = 50 only (e.g. a log risk ratio <= 0.4 there): data stay log-link, but the
  class's n = 50 power cells sit well below 50 / 80%.
  (c) Drop the n = 50 power50 / power80 cells for this class (null and power20 kept).
- **Recommendation at the time (agent):** (a); the null cells, which are what v1.0.7-TODO-23 is about, are unaffected.
- **Raised:** 2026-11-27, by the agent implementing DECISION-v1.0.7-TODO-23.
- **Ruling:** 2026-11-28, owner: (a), keep the 0.9 cap as implemented. No change to `incidence_log` or the effects.
- **Why:** No reason recorded.
- **Rejected:** (b) shrink the n = 50 effects for this dgp; (c) drop the n = 50 power50 / power80 cells.
- **Revisit if:** a campaign flags the class's n = 50 power50 / power80 cells for coverage against the capped truths.

<a id="DECISION-v1.0.7-TODO-22"></a>
### DECISION-v1.0.7-TODO-22: KK risk-difference IVWC Wald test oversized at n = 50 (all KK designs): adjust the component variances, or accept the rows?

- **TODO:** [v1.0.7-TODO-22](release_v1_0_7.md#todo-22): **`InferenceIncidKKNewcombeRiskDiff`: Wald size 0.159,
  coverage 0.841 at n = 50 on `DesignSeqOneByOneKK21stepwise`.**
- **Context:** not a bug and not specific to KK21stepwise. At n = 50 every KK design leaves a reservoir of about 10
  subjects (~5 per arm; mean 11.9 on KK14, 9.9 on KK21, 10.2 on KK21stepwise). The reservoir component's plug-in
  binomial variance pT(1-pT)/nRT + pC(1-pC)/nRC is biased low (factor (n-1)/n) and correlated with the estimate, so
  that component alone rejects 16-22% of the time under the null; inverse-variance weighting with the estimated
  variances then hands it extra weight exactly when its variance is underestimated, and V1 V2 / (V1 + V2) ignores the
  weights' noise. The combined SE is about 20% too small (mean SE 0.126 vs SD of the estimate 0.149-0.159). The
  matched component alone is close to nominal (0.055-0.088). KK21 and KK21stepwise are hit slightly harder than KK14
  only because their reservoirs are smaller. The method choice overlaps v1.1.0-TODO-303 (was v1.0.7-TODO-64) (implement real Newcombe
  intervals for the components, or rename the class).
- **Options:**
  (a) Agresti-Caffo-type adjustment in `shared_combined()` / `compute_weighted_estimate_ivwc()`: reservoir
  (y+1)/(n+2) per arm, matched (d+0.5)/(m+1) per discordant cell, Wald variances at the adjusted proportions. Size
  0.040-0.058 at n = 50; changes the point estimate slightly (shrinks toward 0) and every Wald / bootstrap result of
  this class, so NEWS and a recalibration are needed. Coverage under alternatives not yet checked.
  (b) Weights and SE from null-type variances (McNemar (p10 + p01)/m, pooled-p reservoir variance): size
  0.035-0.048, point estimate unchanged when weights are equal, but the CI is then a null-variance Wald interval, less
  natural away from 0.
  (c) Unbiased (n-1) variances only: size 0.083-0.093, still above the 0.10/0.05 band edge on some designs; not
  enough on its own.
  (d) Implement the real Newcombe components (v1.1.0-TODO-303): fixes the name too, but there is no closed-form IVWC
  of two Wilson intervals; needs a design choice (e.g. MOVER-style combination) and its own calibration.
  (e) Accept the n = 50 Wald rows on all three KK designs citing v1.0.7-TODO-22 (KK14 and KK21 rows would need
  adding) and document the small-reservoir behavior in the roxygen.
- **Evidence (2026-11-27, 400 replicates per design, campaign seeds `cal_study_seed("incidence", 50, 1:400)`, null,
  `~1`, `load_all(compile = FALSE)`; scripts in the agent's scratchpad `repro.R`, `alt.R`):** current Wald size KK14
  0.105, KK21 0.1225, KK21stepwise 0.1225 (MCSE ~0.016); reservoir-only 0.163 / 0.223 / 0.183; matched-only 0.088 /
  0.063 / 0.055; option (a) 0.058 / 0.040 / 0.040; (b) 0.048 / 0.035 / 0.038; (c) 0.093 / 0.088 / 0.083. The
  campaign's 0.159 on KK21stepwise is higher than this reproduction's 0.1225 (installed vs checkout EDI, or confirm
  seeds); the campaign not flagging KK21 / KK14 at n = 50 looks like sampling near the cap, not a design difference.
  n = 200 (150 replicates, MCSE ~0.018): current Wald size 0.047 / 0.067 / 0.067 with ~93 pairs and ~14 reservoir
  subjects, so the excess is a small-reservoir, small-n effect that fades once the matched part dominates.
- **Recommendation (agent):** (a), decided together with v1.1.0-TODO-303 (it is a standard small-sample correction,
  keeps the Wald/IVWC structure and moves size into 0.04-0.06); (e) if the owner wants no method change before
  v1.1.0-TODO-303 is settled.
- **Ruling (2026-12-11, owner):** (e). Accept and document the measured n = 50 cells for v1.0.7. Keep the existing KK21stepwise size and coverage levels and add size-only rows for the measured treatment-only KK14 and KK21 cells. The Newcombe interval combination remains a separate v1.1.0 decision.
- **Raised:** 2026-11-27, by the agent investigating v1.0.7-TODO-22.
- **Note 2026-12-12 (Claude):** option (d) is now implemented as v1.1.0-TODO-303 (MOVER of the two Newcombe intervals; awaiting the owner's build). Null size at n = 50 on Claude's own DGP (400 reps, MCSE 0.011): KK14 0.068, KK21 0.083, KK21stepwise 0.070, against 0.130 / 0.138 / 0.118 for the old Wald pooling on the same datasets; n = 200: 0.053 / 0.053 / 0.087 (150 reps). Once it is built, the accepted n = 50 rows of this ruling should be re-measured: their levels may tighten.

<a id="DECISION-v1.0.7-TODO-21"></a>
### DECISION-v1.0.7-TODO-21: Calibration fixes confirmed on fresh seeds by targeted runs (v1.0.7-TODO-21 / 23 / 169 / 220): prune v1.0.7-TODO-21's 4 accepted rows and tick the TODOs now, or wait for the next campaign?

- **TODO:** [v1.0.7-TODO-21](release_v1_0_7.md#todo-21): **`InferenceIncidKKCondLogitGLMMOneLik`: likelihood-ratio and
  score tests oversized at n = 50 on matched designs** (bug fixed 2026-11-27). Also covers
  [v1.0.7-TODO-23](release_v1_0_7.md#todo-23) (log-binomial given log-link data),
  [v1.0.7-TODO-169](release_v1_0_7.md#todo-169) (cauchit classes given latent-Cauchy data) and
  [v1.0.7-TODO-220](release_v1_0_7.md#todo-220) (KKCondAdjCat `~1` fix), each of which points here.
- **Context at the time of the decision:** all four fixes landed after campaign 2026-11-15-e36c7710 and each TODO waits for the next campaign to
  confirm its cells. v1.0.7-TODO-21's "Still open" originally retained its 4 accepted rows (`calibration_study_accepted.csv`,
  LR on FixedBinaryMatch / KK21 / KK21stepwise and score on FixedBinaryMatch, n = 50 `~.`, levels 0.225-0.36) until a
  campaign confirms. No accepted row cites v1.0.7-TODO-23, -169 or -220. Accepted rows that stay hide a regression: a
  0.36 level would let the score test fail at 0.30 unseen.
- **Evidence (2026-12-02, agent):** targeted runs of `run_calibration_study.R` on the working tree
  (`load_all(compile = FALSE)`), null, independent seeds (reps 6001:8000, never drawn by the campaign or the earlier
  checks), 2,000 replicates per cell (500-1,000 for KKCondAdjCat), levels from `analyze_calibration_study.R`. Tables in
  each TODO's 2026-12-02 status.
  - v1.0.7-TODO-21: the 4 accepted cells measure 0.031-0.089 (MCSE <= 0.007) against the 0.10 cap, p >= 0.59; coverage
    0.94-0.98. Not covered: KK21stepwise `~.` gradient 0.114 (p = 0.052).
  - v1.0.7-TODO-23: FixedBlocking@0.2, SeqOneByOneBernoulli, SeqOneByOneiBCRD@0.2 at n = 1000: all four tests 0.047-0.055
    against 0.0525, p >= 0.32. Two of the campaign's four flagged n = 1000 designs, and n = 200, not run.
  - v1.0.7-TODO-169: n = 200 / 1000 cauchit cells (FixediBCRD@0.2, RandomBlockSize@0.2 at n = 1000, FixedBinaryMatch
    at n = 200; KKCLMMCauchit Wald on BinaryMatch n = 200) all pass (worst 0.0675 vs 0.0625, p = 0.19). n = 50
    FixedGreedy@0.2 `~.` LR / gradient 0.113 / 0.117 stay over the cap (p = 0.03 / 0.007): the small-sample case the
    TODO leaves to v1.1.0-TODO-181, with no accepted row yet.
  - v1.0.7-TODO-220: KK21 / BinaryMatch n = 50 and KK21 n = 200: `~1` finite in 82-100% (was 0%), Wald and rand pass
    (n = 50 Wald very conservative, <= 0.009). Side bug opened as v1.0.7-TODO-222.
- **Options:**
  (a) Prune v1.0.7-TODO-21's 4 accepted rows now and tick v1.0.7-TODO-21 / 23 / 169 / 220 on the targeted evidence.
  The next campaign then gates those cells at the schedule's levels; a regression fails visibly. Risk: designs not
  sampled here (e.g. LogBinomial FixedRerandomization@0.2 n = 1000, KKCondAdjCat on KK14) are confirmed only by that
  campaign, after the TODOs are closed.
  (b) Prune the 4 rows now (they can only hide failures; the fixed cells pass with a wide margin), but keep the four
  TODOs open until the next campaign confirms, as their Done-when texts say.
  (c) Change nothing until the next campaign (current plan). The 4 stale rows stay in force for that campaign, so it
  cannot show whether the LR / score cells regressed past 0.10 but below 0.225-0.36.
  Separately, for v1.0.7-TODO-169: add accepted rows for the n = 50 FixedGreedy@0.2 cauchit LR / gradient cells citing
  v1.1.0-TODO-181 (level = observed + 3 SE, about 0.135 / 0.14), or let the campaign flag them first.
- **Recommendation (agent):** (b): drop the 4 rows before the next campaign, keep the TODOs open for its confirmation,
  and let the campaign flag the n = 50 cauchit cells before adding v1.1.0-TODO-181 rows (sampled at one design only).
- **Ruling (2026-12-11, owner):** (b). Remove the four TODO-21 acceptance rows before the next campaign. Keep TODOs 21, 23, 169 and 220 open until that campaign confirms their affected cells.
- **Why:** The four cells pass on independent seeds at the normal cap. Removing the exemptions lets the next campaign detect a regression at that cap.
- **Separate Cauchit ruling (2026-12-11, owner):** Add the two null-size exceptions for the adjusted FixedGreedy cell at n = 50 and prob_T = 0.2. The accepted levels are 0.135 for LR and 0.14 for gradient. Both rows cite v1.1.0-TODO-181.
- **Raised:** 2026-12-02, by the agent running the targeted confirmations.

<a id="DECISION-v1.0.7-TODO-16"></a>
### DECISION-v1.0.7-TODO-16: Measured calibration next to the expected rate: which campaign n and formula a `run_all_inference()` row shows, and the help pages' summary form

- **TODO:** [v1.0.7-TODO-16](release_v1_0_7.md#todo-16): **Ship the measured size / coverage / bias from the latest
  complete campaign inside the package and surface it next to the expected rate.** Item 3 (display) was implemented
  2026-12-06 with the three judgment calls below, which the owner should confirm.
- **Context:** the shipped table (`R/EDI/inst/extdata/calibration_measured.csv.gz`, campaign `2026-11-15-e36c7710`,
  EDI commit e36c7710) has cells at n = 50, 200 and 1000 subjects, formulas `~1` and `~.`, per design key (class name,
  plus `@prob_T=0.2`). `run_all_inference()` now has `measured_*` columns after `n_eff`; each class's "Small-sample
  behaviour" help section has a measured table.
- **Choice 1: which campaign n a `run_all_inference()` row shows.**
  (a) *Implemented:* the largest campaign n at or below the design's number of subjects with a response (the smallest,
  50, when there are fewer). The campaign's n counts subjects, and the design key already carries the allocation and
  matching, so a 300-subject matched design maps to the n = 200 cell.
  (b) The largest campaign n at or below `n_eff` (pairs, smaller arm, events, ...), the rule
  `get_inference_procedure_validity()`'s `closest_n` uses since 2026-12-03. That compares pairs or arm sizes with a
  subject count: a 300-subject design with 150 pairs would map to n = 50.
  Consequence: today the two surfaces can mark different rows for the same object. **Recommendation (agent):** (a),
  and change `closest_n` in `edi_procedure_validity_measured()` to the subject count as well (a one-line change to
  `edi_procedure_validity_build()`, plus its test).
- **Choice 2: formula.** The campaign ran only `~1` and `~.`. *Implemented:* a task formula with no covariates (or a
  class that does not adjust) shows the `~1` cell; any formula with at least one covariate shows the `~.` cell, even a
  subset of the covariates. Alternative: `NA` unless the formula uses every covariate. **Recommendation (agent):** keep;
  `measured_campaign` and the help text say these are campaign cells, not this exact model.
- **Choice 3: help-page form and the print table.** *Implemented:* per procedure, the median and range over the
  campaign's design x formula x response-type cells of the null size and coverage at the smallest and largest campaign
  n (n = 50 and 1000), with campaign id, EDI commit and replicate counts, pointing to
  `get_inference_procedure_validity(design, class)$measured` for per-design cells with exact intervals. 88 Rd files,
  about 13 lines each. Rejected: per-design tables (33 designs x 2 formulas x 3 n per procedure: hundreds of rows per
  page). The printed (screen) table of `run_all_inference()` is unchanged; the measured values are columns of
  `$results` / `$get_results(wide = TRUE)`, as `regime` and `n_eff` are. Alternatives: add n = 200 to the help table; add
  a measured-size column to the printed table.
  **Recommendation (agent):** keep as implemented.
- **Ruling (2026-12-11, owner):** Use subject counts consistently in the suite and lookup, label the selected campaign sample size and formula category (adjusted includes covariate subsets), keep compact help tables and expose per-design rows through the lookup.
- **Raised:** 2026-12-06, by the agent implementing v1.0.7-TODO-16 item 3.

<a id="DECISION-v1.0.7-TODO-13"></a>
### DECISION-v1.0.7-TODO-13: ZIP / ZINB Wald and likelihood tests oversized at n = 50: accept as small-sample boundary behaviour, or refuse the tests on boundary fits?

- **TODO:** [v1.0.7-TODO-13](release_v1_0_7.md#todo-13): **`InferenceCountZeroInflatedNegBin` /
  `InferenceCountZeroInflatedPoisson`: likelihood and Wald tests oversized at n = 50.**
- **Context:** no numerical bug found. The excess sits in the fits whose MLE is on a boundary: the zero-inflation
  part is separated (an arm's fitted zero-inflation probability goes to 0, its coefficient to -Inf; EDI already reports
  the zero-part coefficients as NA with an `edi_zero_part_separation_warning`) or, for ZINB, theta is at its upper cap
  (log theta 9.21, the NB part collapsing to Poisson). On a checked separated ZIP fit EDI matches `pscl::zeroinfl`
  (count treatment -1.1617 vs -1.1613, SE 0.273 vs 0.275). The regularity the Wald / score / LR / gradient tests need
  fails there: the treated arm's zeros are all absorbed by the count part, the estimate is pulled away from 0 and its
  SE is too small. The share of such fits falls fast with n, so the cells pass by n = 200 except for two known effects
  (below). The robust likelihood-test variance does not help (ZIP robust score 0.004 on the same separated fit; ZINB
  has no robust option).
- **Evidence (2026-12-02, current tree, `load_all(compile = FALSE)`, the fast tier's own data and seeds:
  `count_zip` / `count_zinb` DGP, Fixed:Bernoulli, null, 1000 replicates per cell, alpha 0.05, MCSE ~0.007):**
  - Size at n = 50 / 100 / 200, worst of the four tests: ZINB `~.` prob_T 0.5: 0.140 / 0.082 / 0.071; ZINB `~.` 0.2:
    0.115 / 0.088 / 0.075; ZIP `~.` 0.2: 0.125 / 0.084 / 0.058; ZIP `~1` 0.2: 0.111 / 0.080 / 0.058.
  - Share of boundary fits (separated zero part; ZINB also theta at cap) at n = 50 / 100 / 200: ZINB `~.` 0.5: 0.35 +
    0.16 / 0.19 + 0.04 / 0.07 + 0.00; ZIP `~.` 0.2: 0.38 / 0.11 / 0.01.
  - n = 50, rejection rate (Wald / score / LR / gradient) by fit type, e.g. ZINB `~.` prob_T 0.5: interior (49%)
    0.099 / 0.105 / 0.068 / 0.051, theta at cap (16%) 0.136 / 0.136 / 0.130 / 0.142, separated (35%) 0.196 / 0.134 /
    0.213 / 0.091. ZIP `~.` 0.2: interior (62%) 0.096 / 0.046 / 0.039 / 0.036, separated (38%) 0.180 / 0.166 / 0.171 /
    0.174. ZIP `~1` 0.2: interior 0.082 / 0.049 / 0.049 / 0.047, separated (12%) 0.32-0.37.
  - The "suspicious" ZINB Wald `~.` prob_T 0.5 cell is 0.140 now (0.137 in the 2026-11-09 nightly): interior fits
    0.099 (mean SE 0.388 vs SD of the estimate 0.446), boundary fits 0.14-0.20; 0.072 at n = 100, 0.066 at n = 200.
  - Not boundary: (i) ZIP `~1` prob_T 0.5 LR / gradient 0.071 / 0.072 at n = 200 is the known `~1` omitted-covariate
    overdispersion (DECISION-v1.1.0-TODO-216, DECISION-v1.1.0-TODO-174b); (ii) ZINB score runs 0.056-0.075 at
    n = 200 in every cell, also in interior fits (0.071 / 0.072 `~.`), while its Wald / LR / gradient are 0.046-0.066:
    a mild ZINB-score excess worth its own look (information choice for theta), not a boundary effect.
- **Options:**
  - (a) Accept: the `v1.0.7 TODO-13` rows stay, their reason rewritten to "small-sample boundary fits (separated
    zero part / theta at cap), passes by n = 200"; add the "Small samples" roxygen note to both classes; move the item to
    v1.1.0's corrections track (penalized / Firth-type zero part, or bootstrap-calibrated tests), per the TODO's entry
    rule 3. No result changes.
  - (b) Refuse on boundary fits: return NA (with the existing separation warning's reason) for the Wald and
    likelihood tests when the zero part is separated or theta is at its cap, as InferenceIncidLogBinomial's Wald does
    at boundary MLEs (v1.0.7-TODO-7). Removes most of the excess from the gated cells, but at n = 50 30-50% of fits
    would give no test (a low-yield cell under v1.0.7-TODO-219), and it changes results users get today.
  - (c) Fix now: a penalized zero part (e.g. Firth or a weak normal prior on the zero-inflation coefficients) so the MLE
    always exists. A method change with its own calibration; too large for v1.0.7.
- **Recommendation (agent, 2026-12-02):** (a), with (c) as the v1.1.0 item, and a separate small v1.1.0 look at the
  ZINB score excess (evidence (ii)).
- **Ruling (2026-12-11, owner):** (a). Accept the existing n = 50 exceptions for v1.0.7, document
  the boundary behavior, and evaluate penalized fits or bootstrap calibration in [v1.1.0 TODO-308](release_v1_1_0.md#todo-308).
- **Raised:** 2026-12-02, by the agent investigating v1.0.7-TODO-13.

<a id="DECISION-v1.0.7-TODO-12"></a>
### DECISION-v1.0.7-TODO-12: When the C++ suite's CI job becomes a required check, may its fuzz step search for new crashes, or only replay the committed inputs?

- **TODO:** [v1.0.7-TODO-12](release_v1_0_7.md#todo-12), native C++ test suite (plan `native_cpp_test_suite.md` TODO-6:
  promote `.github/workflows/cpp-tests.yml` to a required check after a green streak).
- **Context:** the `sanitize` job ran each libFuzzer harness for 60 s after replaying the committed corpus. The search
  is random (each run tries different inputs), so a required check could fail on a PR that did not cause the bug it
  finds, e.g. a docs-only PR. The replay is deterministic.
- **Options:**
  (a) Keep the 60 s search in the required job.
  (b) Required job replays the committed seeds and past crashes only (each input run once); the search runs in a
  separate `fuzz-search` job that is never required. Nightly's 25 min per harness search is unchanged.
  (c) Search with a fixed `-seed`: repeatable, but tries the same inputs every run and stops finding new ones.
- **Recommendation at the time (agent):** (b).
- **Raised:** 2026-12-06, by the agent, in conversation.
- **Ruling:** 2026-12-06, owner: (b). Done the same day: `sanitize` replays, new `fuzz-search` job searches.
- **Why:** "Let the required check run the replay".
- **Rejected:** (a) random failures block unrelated PRs; (c) a fixed seed stops finding new crashes.
- **Revisit if:** the replay's corpus grows large enough to slow the job noticeably.

<a id="DECISION-v1.0.7-TODO-7b"></a>
### DECISION-v1.0.7-TODO-7b: Should identity-binomial Wald inference return NA at a boundary MLE?

- **TODO:** [v1.0.7-TODO-7](release_v1_0_7.md#todo-7), part (c).
- **Evidence:** In a five-covariate Bernoulli null study, using the existing boundary warning margin
  at either probability endpoint, adjusted Wald rejected in 49/358 boundary fits at n = 50
  (13.7%, exact 95% interval 10.3–17.7%) and 23/321 at n = 200 (7.2%, 4.6–10.6%).
  Interior rates were 3/42 and 2/79. The unadjusted sample had no boundary fits.
- **Options:** (a) Keep the boundary warning and Wald result, documenting the size limitation.
  (b) Withhold the adjusted Wald result at either boundary, with a reason and guidance to try a
  supported alternative. Set the unadjusted exact-zero or exact-one arm rule separately.
- **Raised:** 2026-12-03, after the first focused identity-binomial study for this TODO.
- **Ruling:** (b) return NA, 2026-12-06, owner: "fold in both, record them as covered by your 294k and 294l rulings".
  Covered by [DECISION-v1.1.0-TODO-294l](#DECISION-v1.1.0-TODO-294l) ("NA for both"): at a boundary MLE the class's
  own adjusted Wald on `InferenceIncidBinomialIdentityRiskDiff` (`se = "class_default"`) is also withheld, NA with
  reason `wald_mle_on_parameter_space_boundary` (the same reason and boundary margin as 294l and as
  `InferenceIncidLogBinomial`), with guidance to a supported alternative; the unadjusted exact-zero / exact-one arm
  rule is left as is. NEWS entry. Folded into
  `../new_feature_plans/v1_1_0/hc_sandwich_standard_errors_all_classes.md` as a follow-up of 294l.
- **Why:** the owner's words above; 13.7% size at n = 50 on boundary fits, and one boundary rule for every SE.
- **Rejected:** (a) keep the boundary warning and Wald result.
- **Revisit if:** a boundary-aware interval (e.g. a constrained LR or score interval) is added for this class.

<a id="DECISION-v1.0.7-TODO-7a"></a>
### DECISION-v1.0.7-TODO-7a: May a failed log-binomial LR interval fall back to Wald at a boundary MLE?

- **TODO:** [v1.0.7-TODO-7](release_v1_0_7.md#todo-7), part (b).
- **Context:** The public Wald methods refuse inference at a boundary MLE. LR inversion uses the internal
  Wald interval for its search seeds and can return that same interval with a fallback warning if inversion
  fails. In the null study, this happened in 64/321 boundary fits at n = 50 and 3/270 at n = 200.
- **Options:** (a) Keep the current, warned fallback. (b) Keep Wald seeds for the search, but withhold an LR
  interval that could only be returned as a Wald fallback on a boundary fit.
- **Raised:** 2026-12-03, after confirming both behaviors on the installed build.
- **Ruling:** (b), 2026-12-06, owner: "do (b) withhold ir". On `InferenceIncidLogBinomial` the LR root search keeps its
  Wald seeds, but when inversion fails on a boundary-MLE fit (the same boundary rule and margin as the Wald NA and
  [DECISION-v1.1.0-TODO-294l](#DECISION-v1.1.0-TODO-294l)) the LR interval is NA with a recorded reason instead of the
  warned Wald fallback; the message points to the parametric-bootstrap LR. Interior fits keep the current fallback.
  Done with `../new_feature_plans/v1_1_0/hc_sandwich_standard_errors_all_classes.md` TODO-26.
- **Why:** No reason recorded beyond choosing (b) (Claude's case: no Wald-based number at a boundary MLE, as 294l and
  DECISION-v1.0.7-TODO-7b rule; a refused Wald interval should not return under the LR label).
- **Rejected:** (a) keep the warned Wald fallback at boundary fits.
- **Revisit if:** the boundary failure share stays material after the 2026-12-03 quarter-point search fix (then fix the
  refit, v1.0.7-TODO-165), or a chi-bar-squared / bootstrap LR becomes the boundary default (v1.1.0-TODO-189).

## v1.0.6

<a id="DECISION-v1.0.6-TODO-429"></a>
### DECISION-v1.0.6-TODO-429: Clear the StereotypeLogit last-bit worker-count difference for the v1.0.5 freeze, and how?

- **TODO:** [v1.0.7-TODO-179](release_v1_0_7.md#todo-179): **`InferenceOrdinalStereotypeLogitRegr` `asymp_ci` and `asymp_pval`
  were "equal but not identical" at 2 and 4 cores vs 1 in the exhaustive worker-count sweep.**
- **Context:** the `reproducibility (ubuntu-latest-release)` nightly leg failed on cf2beb67 (run 45494402590) and again on
  28e38d3a (run 45561016892), the last job left before the v1.0.5 freeze. The second run's log, with the sweep's new
  `all.equal(tolerance = 0)` output, shows a mean relative difference of 1.766e-16 (CI) and 1.878e-16 (p-value), the
  same at 2 and 4 cores and on fork and mirai alike; the estimate is identical. The package-wide bit-identical-across-
  cores guarantee is v1.1.0-TODO-48 (open); 1.0.5's thread-count promise covers seeded draws, which this is not.
- **Options:** (a) add the two keys to `worker_invariance_known_failures` (reported, not asserted), TODO-429 stays open;
  (b) compare these two keys with `expect_equal(tolerance = 1e-12)` instead of `identical()`; (c) hold the freeze and
  keep investigating with CI runs (about an hour per hypothesis).
- **Evidence (agent, 2026-11-25):** not reproduced locally (MKL; bit-identical at 1, 2 and 4 cores). The R multistart is
  serial and the C++ kernel has no OpenMP region. OpenBLAS ruled out: on the sweep's exact 8 x 8 information matrix
  (captured by tracing `chol()`), OpenBLAS 0.3.34 Cholesky and inverse are bit-identical at 1, 2 and 4 threads, so the
  last bit moves before that step (the fit's other parameters or the C++ Hessian). The leg passed on a65304eb with the
  same runner setup.
- **Recommendation (agent):** (a).
- **Raised:** 2026-11-25, by the agent fixing nightly run 45561016892.
- **Ruling:** (a) known failure: `InferenceOrdinalStereotypeLogitRegr|ordinal|asymp_ci` and `|asymp_pval` go into
  `worker_invariance_known_failures` in `R/EDI/tests/testthat/helper-worker-count-invariance.R`, citing
  v1.0.7-TODO-179; TODO-429 stays open to find the cause. 2026-11-25, owner.
- **Why:** No reason recorded (the freeze for v1.0.5 was waiting on this job).
- **Rejected:** (b) a tolerance for these two keys; (c) investigate before the freeze.
- **Revisit if:** TODO-429 finds the cause (then remove both keys), or another class or procedure shows a last-bit
  worker-count difference (then look for the shared cause before adding more keys).

<a id="DECISION-v1.0.6-TODO-427"></a>
### DECISION-v1.0.6-TODO-427: Accept the two new nightly benchmark slowdowns (OrderedProbit fit, OLS randomization p-value) and allowlist them, or investigate first?

- **TODO:** [v1.0.6-TODO-234](release_v1_0_6.md#todo-234): **Two new nightly benchmark regressions at 82ef6889.**
- **Context:** nightly run 45393057600 (82ef6889) failed the benchmark regression gate (slower than v1.0.4 in both
  comparisons, flagged as not noisy) on two rows that were not flagged at 38d1b90a (run 45158232611):
  `models-ordinal`: `InferenceOrdinalOrderedProbitRegr` 0.37 ms -> 0.49 ms; `procedures`: "Randomization test p-value:
  OLS covariate-adjusted (r = 1000) [R6 InferenceContinOLS]" 32.2 ms -> 43.9 ms. The 38d1b90a..82ef6889 range has many
  randomization changes (bb0fa2b8 (1 + b) / (1 + B); 264b95ec realized-draw replay skip and enumeration drop, v1.2.0-TODO-263)
  and ordinal CLMM work (cf4b5a29, f27d8c00).
- **Options:** (a) accept the cost: add both rows to `R/benchmark/benchmark_regression_allowlist.csv` citing this TODO,
  as for v1.0.6-TODO-228; (b) investigate first: time both rows at 38d1b90a and 82ef6889 (needs a build of each) and fix
  any avoidable overhead, then allowlist whatever remains; (c) allowlist the sub-millisecond probit row now and
  investigate only the OLS one.
- **Evidence (agent, 2026-11-24, `load_all(compile = FALSE)`, n = 200, r = 1000):** stubbing
  `rand_drop_realized_from_enumeration()` saves ~1 ms of 16.5 ms; the replay skip returns at once for the benchmark's
  unseeded design. More than half the time is `cache_additive_delta_shift_distribution()` (a `qr.resid` per draw, CI
  slopes computed even for a delta = 0 p-value), but that dates from c189e94f (2026-10-10), so it is not the new cost,
  though it is the biggest saving available. Not bisected.
- **Recommendation (agent):** (c): the probit row is 0.12 ms and close to timer noise; for OLS, skipping the delta-shift
  precompute when only a p-value is asked for would likely more than pay back the regression.
- **Raised:** 2026-11-24, by the agent fixing nightly run 45393057600.
- **Ruling:** (a) accept the cost: both rows go into `R/benchmark/benchmark_regression_allowlist.csv` citing
  v1.0.6-TODO-234 (the OLS pattern names only the R6 randomization p-value row, not the OLS fit, CI or kernel rows).
  2026-11-24, owner.
- **Why:** No reason recorded.
- **Rejected:** (b) investigate (bisect) first; (c) allowlist only the probit row and investigate the OLS one (the
  agent's recommendation).
- **Revisit if:** the rows come out at the v1.0.6 release and still fail the canary, or the delta = 0 p-value path
  stops precomputing the CI delta-shift slopes (the largest available saving on the OLS row).

<a id="DECISION-v1.0.6-TODO-410"></a>
### DECISION-v1.0.6-TODO-410: L-BFGS Newton finish: accept the 1.3x-3x cost, or finish only the multistart winner (results move by up to 8e-4)?

- **TODO:** [v1.0.6-TODO-228](release_v1_0_6.md#todo-228): **Likelihood fits through the shared L-BFGS wrapper got 1.3x-3x slower with v1.0.6-TODO-117.**
- **Context:** the v1.0.6-TODO-117 finish (`lbfgs_finish_with_newton_decrement()`) runs after every L-BFGS run whose
  gradient is above 1e-6, which on the benchmark data is every run, including each multistart start. Each finish
  evaluates at least one Hessian, and in the GLMM/CLMM/frailty kernels that Hessian is a central difference of the
  gradient costing about as much as the whole L-BFGS fit. Measured by kernel swap (2026-11-23, numbers in the TODO's
  measurement note): the finish is the whole slowdown, and it is not useless: on the benchmark fixtures it moves 6 of
  20 kernel/section fits toward the reference fitter (largest: ZIP wald 6.5e-3 -> 1.6e-4 vs pscl, clogit+GLMM 0.015),
  and on the colon scaling variants it fixes most of the raw / x1000 / +1e5 failures.
- **Options on the table:** (a) keep the finish everywhere as it is and put the slowed rows into
  `R/benchmark/benchmark_regression_allowlist.csv` citing v1.0.6-TODO-228: no result changes. (b) In the four
  multistart kernels (CLMM, ordinal GLMM, Poisson GLMM, logistic GLMM) run each start without the finish and finish only
  the winner (an L-BFGS restart from the best start, with the finish); allowlist the single-start rows (ZIP, ZINB,
  hurdle NegBin, clogit+GLMM, Weibull frailty, Gaussian LMM), where one Hessian is the floor. Results move by up to
  7.9e-4 in the estimate (SE 8.9e-5, negLL 3e-5) on the benchmark data, inside the rule's own tolerance; on colon CLMM
  x1000 loses a partial improvement that was still wrong (estimate 0 instead of -0.218, truth -0.170). (c) (b) plus
  forward instead of central differences in `numerical_hessian()` during the finish: a further 10-40% on CLMM, frailty
  and ZINB, results move <= 6e-5 on benchmark data. (d) Remove the finish (back to the v1.0.4 verdict): restores speed,
  brings back the TODO-169 failures (wrong estimates reported as converged on raw and rescaled colon covariates).
- **Evidence:** times OFF / ON / (b), ms: CLMM wald 39 / 106 / 52, models 113 / 223 / 128; ordinal GLMM wald 37 / 103 /
  76; Poisson GLMM wald 17 / 21.5 / 16.8; logistic GLMM wald 15 / 20.5 / 17. A cheaper screen that skips the finish
  using LBFGSpp's quasi-Newton inverse Hessian was tried and rejected: it underestimates the Newton decrement by up to
  1e5x on the raw colon designs and keeps the old errors.
- **Recommendation (agent):** (b); (c) only if the remaining CLMM wald row (1.3x after (b)) must pass the canary
  without an allowlist entry.
- **Raised:** 2026-11-23, by the measurement agent working on v1.0.6-TODO-228.
- **Ruling:** (a) keep the finish everywhere and accept the cost; the slowed rows (CLMM, ordinal GLMM, Poisson GLMM,
  logistic GLMM kernel, Gaussian LMM, ZIP, ZINB, hurdle NegBin, conditional-logit + GLMM, Weibull frailty) go into
  `R/benchmark/benchmark_regression_allowlist.csv` citing v1.0.6-TODO-228. 2026-11-23, owner.
- **Why:** No reason recorded.
- **Rejected:** (b) finish only the multistart winner (the agent's recommendation; moves estimates by up to 7.9e-4);
  (c) (b) plus forward-difference Hessians; (d) remove the finish.
- **Revisit if:** the allowlist rows come out at the v1.0.6 release and these fits still fail the 1.25x canary, or a
  kernel gets an analytic Hessian that makes the finish cheap.
- **Note:** the same day a "finish only the multistart winner" instruction was relayed and implemented by kernel swap;
  the owner then confirmed (a) above, so that implementation was reverted to HEAD (2026-11-23). Its numbers are in
  the v1.0.6-TODO-228 entry.


<a id="DECISION-v1.0.6-TODO-409c"></a>
### DECISION-v1.0.6-TODO-409c: Does an unfinished calibration campaign gate a patch release (v1.0.5)?

- **TODO:** [v1.0.6-TODO-227](release_v1_0_6.md#todo-227): **The calibration planner abandoned slow units after shard timeouts instead of shrinking their shards.**
- **Context:** campaign 2026-11-15-e36c7710 is still running (v1.0.6-TODO-227). Its calibration summary carries 95 of
  the 606 results-freshness row groups (DECISION-v1.0.6-TODO-67). The 1.0.5 release cut (2026-11-23) had to say
  whether 1.0.5 waits for the campaign to finish and be analysed.
- **Options on the table:** (a) 1.0.5 waits for the campaign; (b) it does not, and the calibration-summary findings
  stay open at the tag.
- **Ruling:** (b). Calibration campaigns gate minor and major releases (x.y.0: 1.1.0 and later) only, never a patch
  release (x.y.z, z > 0). The unfinished campaign does not gate 1.0.5; its 95 results-freshness groups may stay open at
  the 1.0.5 tag, tracked by v1.0.6-TODO-227 and v1.0.6-TODO-31. 2026-11-23, owner. General rule recorded in
  `release.md` ("Calibration campaigns gate x.y.0 releases only").
- **Why:** owner: "The unfinished calibration campaign should not gate 1.0.5. It should only gate 1.1.0 and further
  x.x.0 releases." Calibration is a minor/major-release gate.
- **Rejected:** (a) hold 1.0.5 for the campaign.
- **Revisit if:** a patch release fixes a calibration failure that only a campaign can confirm.

<a id="DECISION-v1.0.6-TODO-380a"></a>
### DECISION-v1.0.6-TODO-380a: Name of the opt-in design-conservative Bartlett option

- **TODO:** [v1.0.6-TODO-225](release_v1_0_6.md#todo-225): **A separate opt-in design-conservative Bartlett option, and "the testing type you ask for is the test you get".**
- **Question:** Following DECISION-v1.0.6-TODO-327, the design-conservative Bartlett version becomes its own option: a new testing type, or an argument on the Bartlett methods?
- **Options on the table:** (a) a new testing type, e.g. `"lik_ratio_bartlett_approx_design_conservative"` (recommended: works through `set_testing_type()` and `InferenceSuite`); (b) an argument on the Bartlett methods.
- **Ruling:** (a) the new testing type is named `"lik_ratio_bartlett_approx_design_conservative"`, 2026-11-21, owner
- **Why:** No reason recorded (the recommendation was a testing type, so it works through `set_testing_type()` and `InferenceSuite`).
- **Rejected:** (b) an argument on the Bartlett methods.

<a id="DECISION-v1.0.6-TODO-380b"></a>
### DECISION-v1.0.6-TODO-380b: Does `InferenceCountPoisson` get the same model-only / design-conservative Bartlett split?

- **TODO:** [v1.0.6-TODO-225](release_v1_0_6.md#todo-225): **A separate opt-in design-conservative Bartlett option, and "the testing type you ask for is the test you get".**
- **Question:** `InferenceCountPoisson`'s `lik_ratio_bartlett_approx` is already wrapped in its design-conservative rule (`R/EDI/R/inference_count_poisson.R:404`), the opposite of the KK count OneLik classes after DECISION-v1.0.6-TODO-327.
- **Options on the table:** (a) split it the same way (its current Bartlett result becomes the new option, so the default changes and needs a NEWS entry); (b) leave it as is.
- **Ruling:** (a) same split: its `lik_ratio_bartlett_approx` becomes the model-only Bartlett test and its current result moves to `"lik_ratio_bartlett_approx_design_conservative"`; changes the default Bartlett result, NEWS entry required, 2026-11-21, owner
- **Why:** No reason recorded (recommended for one rule across the count classes, in line with "the testing type you ask for is the test you get").
- **Rejected:** (b) leave it as is.

<a id="DECISION-v1.0.6-TODO-380d"></a>
### DECISION-v1.0.6-TODO-380d: Rank tests (log-rank, Gehan-Wilcoxon): keep the bootstrap fallback when the asymptotic p-value is unavailable?

- **TODO:** [v1.0.6-TODO-225](release_v1_0_6.md#todo-225): **A separate opt-in design-conservative Bartlett option, and "the testing type you ask for is the test you get".**
- **Question:** `InferenceSurvivalLogRank`'s p-value falls back to the bootstrap when its variance or the interval-censored p-value is missing (`R/EDI/R/inference_survival_log_rank.R` ~L181-187); `InferenceSurvivalGehanWilcox`'s asymptotic p-value does the same for interval-censored data (~L196). Also: confirm the agent's change making `InferenceCountPoisson`'s best-available `compute_lik_ratio_bartlett_*` pair model-only.
- **Options on the table:** (a) keep both fallbacks and document them; (b) the asymptotic p-value is NA with a reason and a warning, and the bootstrap stays its own method. For the Bartlett pair: keep it model-only, or revert to the design-conservative wrap.
- **Ruling:** (b) for the rank tests, and the best-available Bartlett pair stays model-only, 2026-11-23, owner. Implementation: v1.0.6-TODO-231.
- **Why:** No reason recorded beyond the principle in DECISION-v1.0.6-TODO-380c ("If the user wants wald, we should always give wald").
- **Rejected:** (a) keeping the rank-test fallbacks; reverting the Bartlett pair.

<a id="DECISION-v1.0.6-TODO-380c"></a>
### DECISION-v1.0.6-TODO-380c: May a testing type silently return another procedure (e.g. Wald falling back to a bootstrap interval)?

- **TODO:** [v1.0.6-TODO-225](release_v1_0_6.md#todo-225): **A separate opt-in design-conservative Bartlett option, and "the testing type you ask for is the test you get".**
- **Question:** The KK count OneLik classes (and several count-likelihood / survival classes) fall back to the nonparametric-bootstrap interval when the model-based SE is unavailable under `testing_type = "wald"`.
- **Options on the table:** (a) keep silent fallbacks; (b) a testing type always returns that test: the Wald result, or NA with a recorded `procedure_failure_reason` and a classed warning (v1.0.7-TODO-109 convention), the bootstrap as its own option if still wanted.
- **Ruling:** (b) a testing type must return that test, never another procedure, 2026-11-21, owner
- **Why:** Owner principle: "If the user wants wald, we should always give wald." Changes results where a fallback fired, so it needs a NEWS entry.
- **Rejected:** (a) silent fallbacks.

<a id="DECISION-v1.0.6-TODO-373"></a>
### DECISION-v1.0.6-TODO-373: `InferenceIncidKKGEE`: drop the stale incidence randomization refusal, or stop advertising `rand`?

- **TODO:** [v1.0.7-TODO-157](release_v1_0_7.md#todo-157): **`InferenceIncidKKGEE` can never return a randomization
  p-value.**
- **Context:** the KK GEE mixin's `compute_rand_two_sided_pval` override (`inference_mixin_kk_gee_shared.R` ~L125)
  stops with "not supported for incidence. Use Zhang method." unless the design is a rerandomization design, but the
  class accepts only KK designs, so the call always errors. The base method has allowed draw-based incidence p-values
  since 2026-10-20, so the refusal looks stale.
- **Options:** (a) drop the refusal and use the draw-based path, as the base does; (b) remove `rand` from the class's
  supported procedures and say so in its docs. Test either way.
- **Raised:** 2026-11-21, by the agent that fixed v1.0.6-TODO-209.
- **Ruling:** (a), 2026-12-03, owner: "do (a) to ungate it as well". Drop the KK GEE mixin's stale incidence
  refusal so `InferenceIncidKKGEE` uses the base draw-based incidence randomization p-value (delta = 0; the base
  method's incidence rules, including the nonzero-delta refusal, apply). Test that it returns a finite p-value on
  KK designs.
- **Why:** to ungate the incidence randomization test on this class (owner), as with
  [DECISION-v1.0.6-TODO-303](#DECISION-v1.0.6-TODO-303).
- **Rejected:** (b) remove `rand` from the class's supported procedures.
- **Revisit if:** calibration shows the KK GEE incidence randomization test off-size.

<a id="DECISION-v1.0.6-TODO-371"></a>
### DECISION-v1.0.6-TODO-371: OK to scale the `InferencePropGCompMeanDiff` model-based variance by the Pearson dispersion (results change)?

- **TODO:** [v1.0.7-TODO-155](release_v1_0_7.md#todo-155): **`InferencePropGCompMeanDiff`'s `"model_based"` variance fallback
  uses the unscaled Bernoulli information for a fractional response.**
- **Context:** `resolve_effect_variance()` / `model_based_covariance_matrix()` (`inference_proportion_gcomp.R`
  ~L786-840, docs :92-110) use the binomial Fisher information, which `?InferencePropFractionalLogit` (:12-20) calls
  wrong for a fractional y; on the repro it is 2.5 x the sandwich SE.
- **Proposed fix (needs the owner's OK; results change, NEWS):** scale by the Pearson dispersion and document it;
  `model_based` SE on the repro about 0.0507 (quasi-binomial delta method).
- **Raised:** 2026-11-21, docs-scenarios run 44883784401 (ds-proportion-44883784401-f7).
- **Ruling:** (yes, scale), 2026-12-06, owner: "fold in both, record them as covered by your 294k and 294l rulings".
  Covered by [DECISION-v1.1.0-TODO-294k](#DECISION-v1.1.0-TODO-294k) ("use scaling"): the class's own
  `"model_based"` / `"model_based_fd"` / strong-clip fallback covariances in `InferencePropGCompMeanDiff` are scaled by
  the same Pearson dispersion φ̂ that `edi_wald(se = "classical")` uses (computed in C++ by the G-computation
  post-fit), so the two model-based SEs agree. Clipping and the 0.25 weight cap stay. NEWS entry (results change
  when the fallback reaches a model-based method or a user selects one). Folded into
  `../new_feature_plans/v1_1_0/hc_sandwich_standard_errors_all_classes.md` as a follow-up of 294k.
- **Why:** the owner's words above; the class should not give two different model-based SEs for one quantity.
- **Rejected:** leave unscaled and document as conservative.
- **Revisit if:** none recorded.

<a id="DECISION-v1.0.6-TODO-352"></a>
### DECISION-v1.0.6-TODO-352: Development builds report the last release's version: what version should the development tree carry?

- **TODO:** [v1.0.6-TODO-220](release_v1_0_6.md#todo-220): **Development builds still report version 1.0.4, so saved designs are stamped with a release whose seeding rule differs.**
- **Question:** `R/EDI/DESCRIPTION` said 1.0.4 while NEWS.md has a development section and the docs date the sequential seeding rule to v1.0.6, so a trial file stamped "1.0.4" points to the wrong allocation rule.
- **Options on the table:** (a) a development version above the last release (e.g. 1.0.5.9000), changed only in DESCRIPTION and then `python3 scripts/sync_version.py` (the entry's proposal); (b) set the version to the next release to ship.
- **Ruling:** (b) set the version to 1.0.5, 2026-11-21, owner
- **Why:** 1.0.5 is "the next release to ship; release_v1_0_5.md is closed and soon to be released" (owner).
- **Rejected:** (a) a `.9000` development version.

<a id="DECISION-v1.0.6-TODO-327"></a>
### DECISION-v1.0.6-TODO-327: KK count OneLik: keep `lik_ratio_bartlett_approx` model-only, or make it design-conservative like `lik_ratio`?

- **TODO:** [v1.0.6-TODO-208](release_v1_0_6.md#todo-208): **`set_testing_type("lik_ratio_bartlett_*")` makes `compute_asymp_*()` return NULL on `InferenceContinKKOLSOneLik` and `InferenceCountPoisson`.**
- **Question:** On the KK count OneLik classes `lik_ratio` is design-conservative, but `lik_ratio_bartlett_approx` dispatches to the model-only Bartlett method, giving a narrower CI on the fixture: [-0.262, 0.663] vs [-0.277, 0.695].
- **Options on the table:** (a) keep Bartlett model-only and document it; (b) make it design-conservative, like `InferenceCountPoisson`.
- **Ruling:** (a) `lik_ratio_bartlett_approx` stays the model-only Bartlett-corrected LR test, documented in the class roxygen; a separate opt-in design-conservative Bartlett option is v1.0.6-TODO-225, 2026-11-21, owner
- **Why:** No reason recorded here; see the owner principle in DECISION-v1.0.6-TODO-380c.
- **Rejected:** (b) design-conservative Bartlett by default.

<a id="DECISION-v1.0.6-TODO-326"></a>
### DECISION-v1.0.6-TODO-326: DepCens Bayesian bootstrap resamples a Cox log HR: add weights to the dependent-censoring likelihood, or make the method unsupported?

- **TODO:** [v1.0.6-TODO-176](release_v1_0_6.md#todo-176): **The `InferenceSurvivalDepCensTransformRegr` Bayesian bootstrap resamples a Cox log hazard ratio, not the class's log time ratio.**
- **Question:** `compute_estimate_with_bootstrap_weights()` replaces every weighted draw with a weighted `survival::coxph` surrogate, whose coefficient is a log hazard ratio (about -beta / sigma under a log-normal AFT) that ignores the dependent censoring.
- **Options on the table:** (a) add observation weights to the dependent-censoring likelihood (`DepCensTransformLikelihood`, `fast_dep_cens_transform_optim_cpp`) and refit per draw, warm-started from the full-data params; (b) if that is too slow or too unstable on small samples, make the Bayesian bootstrap unsupported (as the jackknife and randomization methods already are), with the reason in the docs.
- **Ruling:** (b) the Bayesian-bootstrap methods warn `edi_unsupported_procedure` and return NA, 2026-11-21, owner (recorded by the coordinator)
- **Why:** No reason recorded; the owner chose (b) on the code reading, without a numerical reproduction first.
- **Rejected:** (a) a weighted dependent-censoring refit.

<a id="DECISION-v1.0.6-TODO-308"></a>
### DECISION-v1.0.6-TODO-308: Where should exact survival event time zero be rejected?

- **TODO:** [v1.0.7-TODO-78](release_v1_0_7.md#todo-78).
- **Options:** (a) reject zero at Design response entry, or (b) accept it at entry and have parametric survival fits refuse it.
- **Ruling:** 2026-12-11, owner chose (a). Both single and bulk response entry reject an exact zero even with optional assertions off.
- **Why:** A shared entry check gives all survival methods the same input rule and reports invalid data before fitting. If the event had already occurred by the first assessment, the error advises entering a left-censored interval with lower bound zero and the assessment time as the upper bound.
- **Raised:** 2026-11-20, docs-scenario audit (ds-survival-censoring-44358267779-f3).

<a id="DECISION-v1.0.6-TODO-304"></a>
### DECISION-v1.0.6-TODO-304: BCa on 2-block blocking designs: within-block jackknife acceleration, or percentile / BC fallback?

- **TODO:** [v1.0.7-TODO-77](release_v1_0_7.md#todo-77): **On the 2 x 2 main-effect design the default BCa bootstrap CI and
  p-value and every jackknife unit return NA.**
- **Options (part (1) of the fix; both change the default BCa result on blocking designs):** (a) compute the BCa
  acceleration from a leave-one-subject-out jackknife within blocks (the jackknife currently refuses this on blocking
  designs with blocks of size > 1, `jackknife_block_size_gt_one_unsupported()`, the same refusal as v1.0.7-TODO-37);
  (b) fall back to the percentile / BC interval with a warning that says so.
- **Context:** parts (2)-(3) (the messages) depend on the advice chosen for
  [DECISION-v1.0.6-TODO-74](#DECISION-v1.0.6-TODO-74) and [DECISION-v1.0.6-TODO-303](COMPLETED_DECISIONS.md#DECISION-v1.0.6-TODO-303) (which
  procedures run for incidence on these designs), so they are best done together after those rulings.
- **Raised:** 2026-11-20, docs-scenario audit (ds-factorial-44358267779-f3); investigated 2026-11-21 (agent).

- **Ruling (2026-12-11, owner):** Return an unavailable BCa result with a classed warning for a two-block fixed blocking design. Point to the separately selectable percentile bootstrap where supported. Qualify within-block leave-one-subject-out acceleration before offering BCa on this design.

<a id="DECISION-v1.0.6-TODO-303"></a>
### DECISION-v1.0.6-TODO-303: Allow the plain randomization test at delta = 0 for incidence on `DesignFixedFactorial` / `DesignFixedBlocking`?

- **TODO:** [v1.0.7-TODO-76](release_v1_0_7.md#todo-76): **Randomization tests refuse every incidence analysis on
  `DesignFixedFactorial` and `DesignFixedBlocking` although `supports("randomization_test")` is TRUE, and the "Use
  Zhang method" advice then fails.**
- **Options:** (a) allow it (as v1.0.6-TODO-64 did for custom statistics): parts (1)-(3) of the fix reduce to lifting
  `supports_rand_pval_for_incidence()`'s refusal for delta = 0 and keeping it for nonzero delta, and
  `supports("randomization_test")` is already right; (b) keep refusing: (1) makes `supports()` read
  `supports_rand_pval_for_incidence()`, (2)/(3) are message changes (name `InferenceIncidExactFisher` / CMH, mention
  Zhang only on Zhang-eligible designs), and (4) is an article and Rd change.
- **Context:** the two branches touch the same lines, so doing either before the ruling would be wasted work. The
  docs-scenario audit later added `DesignFixediBCRD` to the scope.
- **Raised:** 2026-11-20, docs-scenario audit (ds-factorial-44358267779-f1, -f2); investigated 2026-11-21 (agent).
- **Ruling:** (a), 2026-12-03, owner: "do (a) so we now can ungate more incidence randomization tests"; scope widened
  the same day, owner: "open it on all designs". The plain randomization test runs for incidence at delta = 0 on every
  design that can redraw its assignments (Factorial, Blocking, iBCRD, Efron, urn, cluster and the rest, not only
  Bernoulli, matched and rerandomization), as v1.0.6-TODO-64 did for custom statistics; nonzero delta stays refused
  (no sharp null for a binary outcome shift). `supports_rand_pval_for_incidence()` now returns TRUE, so
  `supports("randomization_test")` and the method agree.
- **Why:** to ungate more incidence randomization tests (owner).
- **Rejected:** (b) keep refusing, with corrected `supports()` and messages.
- **Revisit if:** calibration shows the delta = 0 incidence randomization test off-size on one of these designs.

<a id="DECISION-v1.0.6-TODO-298"></a>
### DECISION-v1.0.6-TODO-298: Fixed designs with the default `n = NULL`: infer `n = nrow(X_all)`, or require `n`?

- **TODO:** [v1.0.6-TODO-185](release_v1_0_6.md#todo-185): **Every fixed design accepts the default `n = NULL`, then
  `add_all_subjects_to_experiment()` errors although `X_all` gives n.**
- **Options:**
  - (a) infer `n = nrow(X_all)` in `add_all_subjects_to_experiment()` when `n` is NULL, set `fixed_sample = TRUE` and
    size `w` / `y` / caches there; each constructor that reads `n` before subjects arrive (Optimal, Rerandomization
    caches, Blocking / Cluster sizing, any `prob_T * n` target) must be checked, so it touches every fixed design;
  - (b) make `n` required in the fixed-design constructors (error at `$new()`, drop `= NULL` from the usage and Rd):
    small and safe, but breaks code that relies on the default reaching a later error;
  - (c) keep `n = NULL` but error at `$new()` with "fixed designs need n (or call ...)": the same as (b) for users.
  - Either way `assign_w_to_all_subjects()` before subjects are added must give a clear error.
- **Recommendation (agent, 2026-11-21):** (a) is what the help suggests a user expects; (b) is the smaller change.
- **Raised:** 2026-11-20, docs-scenario audit (ds-fixed-designs-44358267779-f6, ds-clusters-blocking-44358267779-f5);
  investigated 2026-11-21 (agent).
- **Ruling:** (a), owner 2026-11-23: with `n = NULL`, `add_all_subjects_to_experiment(X_all)` sets
  `n = nrow(X_all)` (and sizes `w` / `y` / `y_L` / `y_R`); when both are given and disagree, keep the error, in the
  owner's wording `"X_all must have exactly n = <n> rows"` (an actual row count may follow); with `n = NULL`, assigning
  (`assign_w_to_all_subjects()`, with or without `w_precomputed`) before the subjects are added errors "pass n to
  $new() or add the subjects first". Covers every fixed design. Implemented 2026-11-24 (see the TODO's done note).
- **Why:** "fixed designs with covariates already carry n in X_all; covariate-free designs (iBCRD, Bernoulli) can
  draw a randomization list from n alone, so n stays optional" (owner, 2026-11-23).
- **Rejected:** (b) require `n` in every fixed-design constructor; (c) keep `n = NULL` but error at `$new()`.

<a id="DECISION-v1.0.6-TODO-294"></a>
### DECISION-v1.0.6-TODO-294: Rerandomization with `prop_acceptable`: fixed cutoff, or best-of-k reference draws?

- **TODO:** [v1.0.6-TODO-181](release_v1_0_6.md#todo-181): **The realized `DesignFixedRerandomization` allocation with
  `prop_acceptable` comes from a different law than its randomization reference, and the randomization test
  over-rejects (7.25% at nominal 5%).**
- **Options (each changes randomization p-values and CIs):**
  - (a) define `prop_acceptable` as a fixed cutoff: the `prop_acceptable` quantile of M(w), estimated once from a
    large base sample (cached, seeded), then used as `obj_val_cutoff` for both the realized and the reference draws.
    Changes realized allocations and needs a cached quantile estimate.
  - (b) make the reference draws exchangeable with the realized one: draw each reference allocation as the best of
    `round(1 / prop_acceptable)` independently. Keeps every realized allocation as it is today and only changes the
    reference, at the same cost as now (501 groups of `round(1 / prop_acceptable)` draws = the 50,100 base draws
    already made, each group keeping its best instead of the best 501 overall).
- **Recommendation (agent, 2026-11-21):** (b) looks like the smaller and safer change: realized allocations and cost
  unchanged. The owner accepted it.
- **Raised:** 2026-11-20, docs-scenario audit (ds-fixed-designs-44358267779-f2); investigated 2026-11-21 (agent).
- **Ruling:** (b), owner 2026-11-23: each reference allocation is the best of `round(1 / prop_acceptable)` independent
  draws, the realized allocation's rule. Implemented 2026-11-23 (R-only; realized allocations bit-identical; KS D
  0.317 -> 0.058 on the audit repro; see the TODO's DONE note).
- **Why:** No reason recorded. (The recommendation the owner accepted: smaller and safer; realized allocations and cost
  unchanged.)
- **Rejected:** (a) a fixed cutoff at a cached, seeded estimate of the `prop_acceptable` quantile of M(w), used as
  `obj_val_cutoff` for both the realized and the reference draws (would have changed realized allocations).

<a id="DECISION-v1.0.6-TODO-285"></a>
### DECISION-v1.0.6-TODO-285: Zhang hull CI at ~1.2-1.3x the pre-hull time: accept, or pursue further speedups?

- **TODO:** [v1.0.6-TODO-206](release_v1_0_6.md#todo-206): **The Zhang exact CI's convex-hull scan costs about 2x the v1.0.4 CI.**
- **Question:** After the C++ kernels the n = 1000 Bernoulli Fisher CI takes 9.6 ms vs 7.95 ms pre-hull (1.21x by medians, 1.26x median per-round ratio; earlier runs 1.19-1.29x), at about the canary's 1.25x but not clearly under it.
- **Options on the table:** (a) accept; (b) skip outcomes far below the mode with a certified error bound and an exact fallback near alpha (not bit-identical, ~2%); (c) a scan restricted to breakpoints when one component is present.
- **Ruling:** (a) 1.2-1.3x the pre-hull CI is close enough; the further options are not pursued. The benchmark allowlist row stays (it sits at about the canary's 1.25x and would fail intermittently); remove it at the v1.0.6 release, when the canary baseline includes the hull, 2026-11-21, owner
- **Why:** "1.2-1.3x the pre-hull CI is close enough" (owner).
- **Rejected:** (b) and (c).

<a id="DECISION-v1.0.6-TODO-270"></a>
### DECISION-v1.0.6-TODO-270: SPBR jackknife-Wald at 0.062: accept, raise the permuted-block threshold, or investigate?

- **TODO:** [v1.0.7-TODO-122](release_v1_0_7.md#todo-122): **Permuted-block jackknife with few units per stratum is
  oversized.**
- **Context:** the implemented rule (switch to `"observation_within_block"` below
  `EDI_JACKKNIFE_MIN_PERMUTED_BLOCKS_PER_STRATUM` = 5) makes the RandomBlockSize cell nominal, but the SPBR cell stays
  at ~0.062 (8-9 blocks per stratum, so the switch never fires there): reps 1001-2000 0.062 [0.048, 0.079]; the
  2000-rep pool ~0.062 [0.052, 0.074]; `observation_within_block` there 0.055 [0.042, 0.071].
- **Options:** (a) accept SPBR at 0.062 (open a TODO per the calibration rule); (b) raise the threshold (e.g. 10
  would switch SPBR here too: `observation_within_block` 0.055); (c) investigate SPBR separately.
- **Raised:** 2026-11-20, by the implementing agent.

- **Ruling (2026-12-11, owner):** Keep five blocks per stratum. Accept the measured automatic Poisson jackknife-Wald size for the treatment-only, n = 200, prob_T = 0.2 SPBR null cell, with an interim size ceiling of 0.08 based on the measured interval. Run a dedicated SPBR grid. This is an exception for the explicit jackknife-Wald procedure and does not change the calibration study’s ordinary Wald threshold.

<a id="DECISION-v1.0.6-TODO-270a"></a>
### DECISION-v1.0.6-TODO-270a: Permuted-block jackknife with few units per stratum: switch to `observation_within_block`, or a t reference?

- **TODO:** [v1.0.7-TODO-122](release_v1_0_7.md#todo-122): **Permuted-block jackknife with few units per stratum is oversized.**
- **Question:** InferenceCountPoisson, RandomBlockSize, prob_T 0.2, n = 200, `~1`: jackknife-Wald size 0.082 [0.066, 0.101] (16-20 deletion units, 3-4 in the smallest stratum), against 0.055 with the "observation_within_block" unit; SPBR about 0.061 pooled over 3000 reps.
- **Options on the table:** (a) in `resolve_jackknife_unit("auto")`, when any stratum has fewer than about 5 permuted-block units, use "observation_within_block" (delete one subject within its stratum, Wolter 2007 Sec. 4.5); shared code, affects every class using the automatic unit; (b) a t reference with (units - strata) df.
- **Ruling:** (a), 2026-11-20, owner
- **Why:** No reason recorded.
- **Rejected:** (b) the t reference with (units - strata) df.

<a id="DECISION-v1.0.6-TODO-235"></a>
### DECISION-v1.0.6-TODO-235: `InferenceSurvivalGLMMWeibullFrailtyLoggammaIVWC`'s surrogate Bayesian bootstrap: refuse it, or build a weighted fit?

- **TODO:** [v1.0.6-TODO-169](release_v1_0_6.md#todo-169): **KK IVWC leftovers after the Bayesian-bootstrap fix.**
- **Question:** Item (1): the class's own Bayesian-bootstrap hook is a marginal-Weibull surrogate, not the IVW estimator (bootstrap mean 0.55 vs estimate 0.63).
- **Options on the table:** (a) refuse it like the Normal IVWC class (v1.0.6-TODO-158); (b) build a weighted fit.
- **Ruling:** (a) refuse it (same mechanism as the Normal IVWC class), 2026-11-19, owner (ruling undated; applied in the agent's 2026-11-19 status)
- **Why:** No reason recorded.
- **Rejected:** (b) a weighted fit.

<a id="DECISION-v1.0.6-TODO-234"></a>
### DECISION-v1.0.6-TODO-234: Treated-count rounding across designs: align `DesignFixediBCRD` and the rerandomization `prop_acceptable` path, or document?

- **TODO:** [v1.0.6-TODO-168](release_v1_0_6.md#todo-168): **Treated-count rounding differs between designs.**
- **Question:** (1) `DesignFixediBCRD` rounds a .5 tie up (n = 21, prob_T = 0.5: 11 treated) while `DesignSeqOneByOneiBCRD` uses R's `round()` (10). (2) `DesignFixedRerandomization` with `prop_acceptable` at prob_T = 0.5 uses `complete_randomization_forced_balanced_cpp` = floor(n/2) (n = 23: 11) while the other paths use `round(n * prob_T)` (12); the null is right but the documented count is wrong. Both fixes change realized allocations.
- **Options on the table:** (1) align (one-line R change in `design_fixed_ibcrd.R`, changes realized fixed allocations at ties) or document the difference; (2) use the forced-balanced kernel only when n is even (changes realized allocations for n = 3 mod 4) or document.
- **Ruling:** "align both", 2026-11-19, owner (ruling undated; recorded in the agent's 2026-11-19 DONE note)
- **Why:** No reason recorded.
- **Rejected:** documenting the differences instead.

<a id="DECISION-v1.0.6-TODO-233"></a>
### DECISION-v1.0.6-TODO-233: Gapped Zhang exact CIs: report the convex hull of the accepted set, or keep the connected piece and document it?

- **TODO:** [v1.0.6-TODO-167](release_v1_0_6.md#todo-167): **Zhang exact CIs can have gaps.**
- **Question:** The combined two-sided exact p-value is not monotone in delta and can jump, so in about 2.5% of ordinary `InferenceIncidExactZhang` CIs on matching designs (8 of 323 checked) the accepted set has gaps, and the bisection returns only the piece around its starting point.
- **Options on the table:** (a) report the convex hull of the accepted set (conservative, standard for exact CIs); (b) keep the connected piece and document it.
- **Ruling:** (a) report the convex hull, 2026-11-20, owner (ruling undated; recorded by the 2026-11-20 DONE note)
- **Why:** No reason recorded by the owner; the option was described as "conservative, standard for exact CIs".
- **Rejected:** (b) the connected piece.

<a id="DECISION-v1.0.6-TODO-232"></a>
### DECISION-v1.0.6-TODO-232: Small ZIP fits stopping unflagged below a ridge: more start candidates, or document now?

- **TODO:** [v1.0.6-TODO-166](release_v1_0_6.md#todo-166): **Small ZIP fits that stop unflagged below the maximum.**
- **Question:** After the sharpened pscl start (x10), 41 of 96 sweep fits still stop unflagged at an interior maximum below a ridge; with continuous covariates in the zero formula the ZIP MLE often does not exist at small n. More candidates (x5 / x10 / x20 together) still leave 35 of 96, at ~3x cost.
- **Options on the table:** (a) add more start candidates (~3x cost); (b) document now, with a ridge detector later.
- **Ruling:** (b) document now, no more start candidates; the ridge detector (an LP over which zeros can be separated from every positive, then compare the Poisson fit on the rest) is filed by the coordinator as v1.1.0-TODO-258, 2026-11-19, owner
- **Why:** No reason recorded (recorded cost of more candidates: ~3x).
- **Rejected:** (a) more start candidates.

<a id="DECISION-v1.0.6-TODO-231a"></a>
### DECISION-v1.0.6-TODO-231a: Stratified jackknife variance: keep the rescaled (reweighting-equivalent) replicates, or the literal (n_h-1)/n_h form?

- **TODO:** [v1.0.6-TODO-165](release_v1_0_6.md#todo-165): **Stratified jackknife follow-ups.**
- **Question:** Item (1): TODO-4 applies Wolter's JKn formulas to reweighting-equivalent replicates theta* = theta-hat + r_h (theta_(h,i) - theta-hat), r_h = n_h(N-1)/(N(n_h-1)), because EDI's replicates are unweighted subset refits and the literal (n_h-1)/n_h weight undercovers on SPBR (0.89-0.93 vs 0.92-0.96). The bias form rested on recollection of Wolter (paywalled); verify against the book.
- **Options on the table:** (a) confirm the rescaled form; (b) switch to the literal form (one-line change in `edi_jackknife_bias_variance()`).
- **Ruling:** (a) variance: rescaled form kept, 2026-11-20, owner via the agent E status note of 2026-11-20 ("kept per the owner decision"; the ruling itself may be earlier)
- **Why:** No reason recorded by the owner; the coverage numbers above (literal form undercovers on SPBR).
- **Rejected:** (b) the literal (n_h-1)/n_h form.

<a id="DECISION-v1.0.6-TODO-231b"></a>
### DECISION-v1.0.6-TODO-231b: Stratified jackknife bias on EDI's unweighted refits: keep, set to 0, or a ratio correction?

- **TODO:** [v1.0.6-TODO-165](release_v1_0_6.md#todo-165): **Stratified jackknife follow-ups.**
- **Question:** The bias sum_h (n_h-1)(theta_bar_h - theta_hat) is the stratified jackknife bias of Jones (1974) / Krewski & Rao (1981) on REWEIGHTED replicates; the r_h rescaling is first order only, so on EDI's refits it equals the ordinary unstratified bias (N-1)(theta_bar - theta_hat), which also counts the between-stratum spread. Sim (g(mean), 40000 reps): true bias 0.0815 / 0.0067 / -0.0004; Jones on reweighted 0.0854 / 0.0061 / -0.0005; EDI 0.108 / 0.036 / -0.0028 (overcorrects by up to ~0.4 SE when strata differ strongly; 0 for a difference in means); literal raw-refit form -0.10 / -0.088 (worse).
- **Options on the table:** (a) keep (documented); (b) set the stratified bias to 0 / report theta_hat; (c) a ratio correction (bias x (N-1)/N sum n_h^2 v_h/(n_h-1) / sum n_h (m_h^2 + v_h); matched Jones in the scalar sim, unproven for regressions).
- **Ruling:** (a) keep the current bias formula, documented in the roxygen (caveat: equals the ordinary (N-1)(theta_bar - theta_hat), can over-correct nonlinear estimators when strata differ), 2026-11-20, owner
- **Why:** No reason recorded.
- **Rejected:** (b) zero bias; (c) the ratio correction.

<a id="DECISION-v1.0.6-TODO-231c"></a>
### DECISION-v1.0.6-TODO-231c: `ObservationalDesignBlocks` with few strata-like blocks: keep leave-one-block-out, or delete within blocks?

- **TODO:** [v1.0.6-TODO-165](release_v1_0_6.md#todo-165): **Stratified jackknife follow-ups.**
- **Question:** Item (5): ObservationalDesignBlocks resolves to "block"; its blocks are user-defined matched sets / strata / clusters, so leave-one-block-out is right for matched sets and clusters but NA with < 5 strata-like blocks (explicit `unit = "observation_within_block"` works). Its bootstrap resamples within blocks (strata reading).
- **Options on the table:** (a) keep; (b) switch to "observation_within_block" when there are < 5 blocks.
- **Ruling:** (b) with fewer than 5 blocks, `"auto"` resolves to "observation_within_block" (delete one observation within a block), 2026-11-20, owner
- **Why:** No reason recorded.
- **Rejected:** (a) keep "block" always.

<a id="DECISION-v1.0.6-TODO-231d"></a>
### DECISION-v1.0.6-TODO-231d: Stratified jackknife-Wald: z or t reference with df = sum_h (n_h - 1)?

- **TODO:** [v1.0.6-TODO-165](release_v1_0_6.md#todo-165): **Stratified jackknife follow-ups.**
- **Question:** Item (6): 400 reps (n = 148, 2 prognostic binary strata, incidence, beta 0): jackknife-Wald z coverage 0.930, with t(sum_h (n_h-1) ~ 31 df) 0.943; mean SE 0.078 = SD 0.078; bias negligible. The shortfall is the z reference at ~31 df plus SE noise (MC SE 0.012).
- **Options on the table:** (a) keep z; (b) t reference with df = sum_h (n_h - 1) for stratified units (changes results).
- **Ruling:** (b) stratified jackknife Wald uses a t reference with df = sum_h(n_h - 1), 2026-11-20, owner
- **Why:** No reason recorded beyond the coverage numbers.
- **Rejected:** (a) z reference.

<a id="DECISION-v1.0.6-TODO-230a"></a>
### DECISION-v1.0.6-TODO-230a: Default `min_fraction_usable_samples` cap for g-comp RR subsampling / m-out-of-n: 0.95 or 0.80?

- **TODO:** [v1.0.6-TODO-164](release_v1_0_6.md#todo-164): **Ratio subsampling follow-ups.**
- **Question:** Item (1): at 0.95, 9% (subsampling) / 29% (m-out-of-n) of null datasets return NA, the size among the rest is 0.016 / 0.000, and 7 / 9 of the 11 datasets where Wald rejects become NA, because degenerate draws pile up where log RR-hat is extreme. At 0.80: 0% NA, size 0.040 / 0.030. (From v1.0.6-TODO-137: 0.90 gives NA 2% / 5%, size 0.031 / 0.011.)
- **Options on the table:** (a) keep 0.95; (b) 0.90; (c) 0.80.
- **Ruling:** (c) default 0.8 (was 0.95) on the public methods and the private RR pivot; still user-settable; the bootstrap / Bayesian-bootstrap `na.rm` 0.95 unchanged, 2026-11-20, owner via the agent's 2026-11-20 note ("Owner decision applied"; ruling date not stated)
- **Why:** No reason recorded beyond the size / NA numbers.
- **Rejected:** (a) 0.95; (b) 0.90.

<a id="DECISION-v1.0.6-TODO-230b"></a>
### DECISION-v1.0.6-TODO-230b: KK g-comp RR subsampling size: symmetric centered p-value for ratio pivots, or document?

- **TODO:** [v1.0.6-TODO-164](release_v1_0_6.md#todo-164): **Ratio subsampling follow-ups.**
- **Question:** Item (3): the KK g-comp RR subsampling / m-out-of-n size stays low (0.015 / 0.010) because the subsample law of log RR* is skewed toward the observed effect, so the equal-tailed p = 2 min(.) doubles the heavy tail. A symmetric p-value (mean(|pivot| >= |t|)) gives 0.045 (subsampling; non-KK 0.055) but m-out-of-n stays 0.015. Changing the p-value type is a methodology change.
- **Options on the table:** (a) symmetric centered p-value for ratio pivots; (b) document.
- **Ruling:** (a) switch to the symmetric centered p-value; applied to all ratio pivots since no class became anti-conservative, 2026-11-20, owner
- **Why:** "consistency across ratio pivots preferred if size holds" (owner).
- **Rejected:** (b) document only.

<a id="DECISION-v1.0.6-TODO-230c"></a>
### DECISION-v1.0.6-TODO-230c: Make the 0.8 usable-draw cap on the generic ratio subsampling / m-out-of-n paths user-settable?

- **TODO:** [v1.0.6-TODO-164](release_v1_0_6.md#todo-164): **Ratio subsampling follow-ups.**
- **Question:** The generic paths' cap is the fixed constant `ratio_resampling_min_fraction_usable = 0.8`; exposing it needs a new argument on the generic public methods in `inference_all_abstract_non_param_boot.R`.
- **Options on the table:** (a) make it user-settable now; (b) later, as a separate TODO; (c) keep it fixed.
- **Ruling:** (b) yes, later: a separate TODO (became v1.0.6-TODO-204, since done), 2026-11-20, owner ("yes, later", per the v1.0.6-TODO-204 header)
- **Why:** No reason recorded.
- **Rejected:** (a) now; (c) keep fixed.

<a id="DECISION-v1.0.6-TODO-222"></a>
### DECISION-v1.0.6-TODO-222: ZINB randomization oversize: take the R guard as the fix, or wait for the C++ root fix?

- **TODO:** [v1.0.6-TODO-163](release_v1_0_6.md#todo-163): **`InferenceCountZeroInflatedNegBin`: the randomization test is oversized because `fast_zinb_cpp()` accepts non-MLE fits on permuted draws.**
- **Question:** Two acceptance shortcuts in `fast_zinb.cpp` accept non-MLE fits. An R guard (`fast_zinb_cpp_guarded()`) refits suspect fits with L-BFGS from a cold and the warm start and keeps the lowest nll (n = 50 `~.` randomization size 0.082 -> 0.045; about half of n = 50 fits trigger 2-3 extra fits); the root fix is C++ and needs a rebuild.
- **Options on the table:** (a) take the R guard as the fix (C++ root fix optional later); (b) fix the C++ acceptance paths first.
- **Ruling:** (a) the R guard is taken as the fix, with a NEWS "Changes that alter results" bullet and a class roxygen / Rd "Fitting" paragraph, 2026-11-19, owner
- **Why:** No reason recorded.
- **Rejected:** (b) waiting for the C++ root fix (kept as optional follow-up: if done, remove the R guard and its "Fitting" caveat).

<a id="DECISION-v1.0.6-TODO-220"></a>
### DECISION-v1.0.6-TODO-220: Probit / identity-binomial / log-binomial Wald SE: switch to observed information or keep glm's expected-information convention?

- **TODO:** [v1.0.6-TODO-161](release_v1_0_6.md#todo-161): **Wald SEs that are not observed information, and SE paths that disagree.**
- **Question:** Item (1): `InferenceIncidProbitRegr` exposes only expected information, and `InferenceIncidBinomialIdentityRiskDiff` / `InferenceIncidLogBinomial` take their public Wald SE from the IRLS expected X'WX (as `glm()` does for non-canonical links; observed SE 0.5% / 7.7% higher on one fixture).
- **Options on the table:** (a) switch them to observed to follow the v1.0.6-TODO-156 rule (probit needs a real observed-Hessian closure); (b) keep glm's convention and leave the documented exception.
- **Ruling:** (b) keep `glm()`'s convention (expected information) for these three classes; the documented exception to the v1.0.6-TODO-156 observed-information rule stays, 2026-11-19, owner
- **Why:** No reason recorded.
- **Rejected:** (a) switching to observed information.

<a id="DECISION-v1.0.6-TODO-218a"></a>
### DECISION-v1.0.6-TODO-218a: ZIP / ZINB zero-part separation warning on data with no excess zeros: keep, silence, or soften?

- **TODO:** [v1.0.6-TODO-159](release_v1_0_6.md#todo-159): **Zero-part separation warning follow-ups.**
- **Question:** Item (1): on ordinary count data with no excess zeros, ZIP's zero part saturates and ZINB falls back to its zero-inflation-off boundary fit, so `edi_zero_part_separation_warning` fires (about 12 existing test files, and calibration runs without inflation).
- **Options on the table:** (a) keep it (it is true: the zero part is not identified); (b) silence it for ZINB boundary fits only; (c) replace it with a softer message such as "no evidence of zero inflation".
- **Ruling:** (c) a softer message (`edi_no_zero_inflation_message`) in the no-inflation case; the warning stays for real separation, 2026-11-19, owner
- **Why:** No reason recorded.
- **Rejected:** (a) keep the warning everywhere; (b) silence it for ZINB boundary fits only.

<a id="DECISION-v1.0.6-TODO-218b"></a>
### DECISION-v1.0.6-TODO-218b: Confirm the 5% cutoff (`ZERO_AUGMENTED_NO_INFLATION_MAX_LOGIT` = qlogis(0.05)) for the no-inflation message

- **TODO:** [v1.0.6-TODO-159](release_v1_0_6.md#todo-159): **Zero-part separation warning follow-ups.**
- **Question:** The implementing agent chose a 5% bound (every zero logit <= qlogis(0.05) ~ -2.94), not "every logit <= -10": on plain Poisson / NB data the MLE usually sends one arm to pi -> 0 and leaves the other at 0.5-4% (e.g. ZINB n = 500: 247 of 500 to 0, 3.7% for the rest).
- **Options on the table:** (a) confirm the 5% cutoff; (b) a stricter rule such as every logit <= -10.
- **Ruling:** (a) the 5% cutoff is confirmed, 2026-11-19, owner
- **Why:** No reason recorded by the owner (the agent's reason is above).
- **Rejected:** (b) "every logit <= -10".

<a id="DECISION-v1.0.6-TODO-215a"></a>
### DECISION-v1.0.6-TODO-215a: Public Wald p-value / CI vs `get_standard_error()` under "fisher": which information source wins?

- **TODO:** [v1.0.6-TODO-156](release_v1_0_6.md#todo-156): **Information-source follow-ups.**
- **Question:** Item (1): for every `StandardModelCache` class the public Wald p-value and CI use the C++ `ssq_b_j` (observed information) whenever it is finite, while `get_standard_error()` follows the information preference; under "fisher" the two disagree (invisible for canonical-link GLMs, visible for the ordinal links after TODO-201). Which wins?
- **Options on the table:** (a) the information preference governs the Wald SE too; (b) the public Wald p-value and CI always use observed information.
- **Ruling:** (b) the public Wald p-value and CI always use observed information, including any fallback when the C++ `ssq_b_j` is not finite; "fisher" stays the score-test default; document that the information preference applies to score tests and score CIs only, 2026-11-19, owner
- **Why:** Observed information is the standard for Wald SEs (Efron & Hinkley 1978) and matches glm / polr / clm; "fisher" stays the score-test default because TODO-201 showed it calibrates better.
- **Rejected:** (a) letting the preference drive the Wald SE.

- **Amended 2026-12-12 (owner) by [DECISION-v1.1.0-TODO-313b](#DECISION-v1.1.0-TODO-313b):** the Wald SE, p-value and CI use the observed information by default; `edi_wald(information = "fisher")` gives them from the expected information at the MLE on request (classes that offer it, class SE only). The score-test default is unchanged.
<a id="DECISION-v1.0.6-TODO-215b"></a>
### DECISION-v1.0.6-TODO-215b: `InferenceOrdinalPartialProportionalOddsRegr` on the VGAM path: which Wald SE source?

- **TODO:** [v1.0.6-TODO-156](release_v1_0_6.md#todo-156): **Information-source follow-ups.**
- **Question:** Item (3): the class's published Wald SE is EXPECTED on the VGAM path (any nonparallel column), against the item-1 rule, while the fast-solver and clm fallback paths are observed. Moving the VGAM path to observed changes the treatment SE by a median 0.4-0.8% (max 1.0%) at n = 60-100, 0.2% (max 0.5%) at n = 300, 0.05% (max 0.2%) at n = 1000; estimates do not change.
- **Options on the table:** (a) publish the observed SE computed at the VGAM MLE (one R pass per fit, matches clm, follows item 1, makes the three backends agree); (b) put clm ahead of VGAM (moves estimates when the optimizers disagree); (c) keep VGAM's expected SE as a documented exception. Tables in the research note (section 7).
- **Ruling:** (a) publish the observed SE at the VGAM MLE, 2026-11-20, owner
- **Why:** No reason recorded by the owner; the agent recommended (a): one R pass per fit, matches clm, follows item 1, makes the three backends agree.
- **Rejected:** (b) clm ahead of VGAM; (c) VGAM's expected SE as a documented exception.

<a id="DECISION-v1.0.6-TODO-213"></a>
### DECISION-v1.0.6-TODO-213: iBCRD tie rounding: change the realized count (R side) or only the redraws (kernel side)?

- **TODO:** [v1.0.6-TODO-154](release_v1_0_6.md#todo-154): **`DesignSeqOneByOneiBCRD`'s realized assignment and its randomization redraws round the treated count differently.**
- **Question:** When `n * prob_T` ends in .5, `assign_wt()` uses R's `round()` (half to even) but the C++ kernel uses `std::round` (half away from zero), so the randomization distribution is wrong for about half of odd n at the default prob_T.
- **Options on the table:** (a) R side uses `floor(x + 0.5)` (changes some realized allocations); (b) `draw_ws_raw` passes `round(n * prob_T) / n` to the kernel (keeps realized allocations, changes only redraws).
- **Ruling:** (b) pass the realized treated count to the kernel, so only the redraws change, 2026-11-19, owner
- **Why:** No reason recorded (recorded consequence: realized allocations are kept).
- **Rejected:** (a) changing the R-side rounding.

<a id="DECISION-v1.0.6-TODO-212"></a>
### DECISION-v1.0.6-TODO-212: Bump `EDI_TUNING_SCHEMA_VERSION` to invalidate tuning policies timed on covariate-dropped fits?

- **TODO:** [v1.0.6-TODO-153](release_v1_0_6.md#todo-153): **Vacuous NA-equals-NA goldens and fixture follow-ups.**
- **Question:** Item (3): saved `tune_EDI_for_this_machine()` policies were timed on covariate-dropped continuous / proportion / survival fits before TODO-204. Invalidate them, or leave them valid?
- **Options on the table:** (a) bump `EDI_TUNING_SCHEMA_VERSION` so saved policies are invalidated; (b) leave them valid.
- **Ruling:** (a) bump `EDI_TUNING_SCHEMA_VERSION` 1 -> 2 (saved v1 policies are ignored; users re-tune once), 2026-11-19, owner (done by the coordinator)
- **Why:** No reason recorded.
- **Rejected:** (b) leaving saved policies valid.

<a id="DECISION-v1.0.6-TODO-211"></a>
### DECISION-v1.0.6-TODO-211: Orphan benchmark scripts that now hit the LR-bootstrap minimum-B error: raise B, pass alpha = 0.2, or delete?

- **TODO:** [v1.0.6-TODO-152](release_v1_0_6.md#todo-152): **Leftovers of the LR-bootstrap minimum-B check.**
- **Question:** Item (1): `R/benchmark/heavy_paths.R` (PB = 10, now hard-errors) and `R/benchmark/heavy_only.R` (PB_H = 5, times the error inside tryCatch) are orphans that nothing references.
- **Options on the table:** (a) raise to B >= 39; (b) pass alpha = 0.2; (c) delete them.
- **Ruling:** (c) delete both scripts, 2026-11-19, owner (done by the coordinator)
- **Why:** Nothing referenced them.
- **Rejected:** (a) raise B; (b) alpha = 0.2.

<a id="DECISION-v1.0.6-TODO-210a"></a>
### DECISION-v1.0.6-TODO-210a: Record the three LR-bootstrap CI NA reasons in `procedure_failure_reason`?

- **TODO:** [v1.0.6-TODO-151](release_v1_0_6.md#todo-151): **LR-bootstrap CI leftovers.**
- **Question:** Item (1): the three new LR-bootstrap CI NA reasons (`lik_ratio_bootstrap_ci_pval_at_estimate_unavailable`, `..._rejects_at_estimate`, `..._bound_not_found`) warn but are not recorded in `procedure_failure_reason`; record them?
- **Options on the table:** (a) record them; (b) leave them as warnings only.
- **Ruling:** (a) record the three reasons in `procedure_failure_reason`, as other procedures do, 2026-11-19, owner
- **Why:** So audits that read the recorded reasons see them (owner).
- **Rejected:** (b) warnings only.

<a id="DECISION-v1.0.6-TODO-210b"></a>
### DECISION-v1.0.6-TODO-210b: LR-bootstrap CI with B < 2/alpha - 1: warn up front or error up front?

- **TODO:** [v1.0.6-TODO-151](release_v1_0_6.md#todo-151): **LR-bootstrap CI leftovers.**
- **Question:** Item (2): the LR-bootstrap CI and p-value don't check `B` up front; with B < 2/alpha - 1 the CI can never be found and this is only reported after the search. Add an up-front warning or error?
- **Options on the table:** (a) an up-front warning; (b) an up-front error.
- **Ruling:** (b) error up front when B < 2/alpha - 1, 2026-11-19, owner
- **Why:** No reason recorded. Recorded consequence: breaking, such calls used to return a warned NA after the search.
- **Rejected:** (a) a warning.

<a id="DECISION-v1.0.6-TODO-209"></a>
### DECISION-v1.0.6-TODO-209: Tighten the identity-binomial default tolerance so exact-tie draws stop depending on warm-start order?

- **TODO:** [v1.0.6-TODO-150](release_v1_0_6.md#todo-150): **Leftovers from the identity-binomial randomization fix.**
- **Question:** Item (3): the identity-binomial MLE near the mu = 0 bound is accurate to ~1e-6 at the default tol, so exact-tie draws depend slightly on warm-start order; tightening tol moves stored estimates by ~1e-6.
- **Options on the table:** (a) tighten the tolerance (moves stored estimates by ~1e-6); (b) leave the default tolerance.
- **Ruling:** (b) leave the default tolerance, 2026-11-19, owner
- **Why:** TODO-205 already removed the 143 stalled tie draws (1 left).
- **Rejected:** (a) tightening the tolerance.
- **Revisit if:** the item (2) kernel fix changes the picture.

<a id="DECISION-v1.0.6-TODO-208a"></a>
### DECISION-v1.0.6-TODO-208a: ZIP BRT worker vs slow-path difference on barely identified inflation: document or guard?

- **TODO:** [v1.0.6-TODO-149](release_v1_0_6.md#todo-149): **Two failing tests and two leftovers.**
- **Question:** Item (3): `InferenceCountZeroInflatedPoisson` BRT worker and slow path differ by ~0.1 / ~0.2 on plain Poisson data where the inflation part is barely identified (the reused worker warm-starts from a saturated zero part). Document or guard?
- **Options on the table:** (a) document; (b) guard (agent's recommendation: guard, under v1.0.6-TODO-6 candidate 1, no warm start from a saturated or ridge zero part).
- **Ruling:** (b) guard: folded into v1.0.6-TODO-6 (fix candidate 1, cold start when the zero part is saturated), with the BRT reusable worker added to its scope, 2026-11-19, owner
- **Why:** No reason recorded beyond the agent's recommendation (guard, not document).
- **Rejected:** (a) document only.

<a id="DECISION-v1.0.6-TODO-208b"></a>
### DECISION-v1.0.6-TODO-208b: NegBin classes without `set_estimand`: a clear "estimand not supported" error now, or wait for v1.4.0-TODO-17?

- **TODO:** [v1.0.6-TODO-149](release_v1_0_6.md#todo-149): **Two failing tests and two leftovers.**
- **Question:** Item (4): `InferenceCountHurdleNegBin` has no `set_estimand` (errors "attempt to apply non-function"); v1.4.0-TODO-17 extends `set_estimand` later. Should the error become a clear "estimand not supported" error sooner?
- **Options on the table:** (a) add a clear error now; (b) leave it until v1.4.0-TODO-17.
- **Ruling:** (a) add a clear "estimand not supported" error to the NegBin classes now, and add plain `InferenceCountNegBin` to v1.4.0-TODO-17, 2026-11-19, owner
- **Why:** No reason recorded.
- **Rejected:** (b) waiting for v1.4.0.

<a id="DECISION-v1.0.6-TODO-206"></a>
### DECISION-v1.0.6-TODO-206: Pooled Zhang estimate outside the exact CI: document it, or change the estimate or the CI?

- **TODO:** [v1.0.6-TODO-147](release_v1_0_6.md#todo-147): **The pooled Zhang estimate can lie outside the exact CI.**
- **Question:** After v1.0.6-TODO-99 the point estimate uses the pooled table while the exact CI inverts the combined matched + reservoir test, so the two are different quantities (in every case checked the estimate was inside, e.g. 2.34 in [0.66, 5.53]). Document that the estimate is not guaranteed to lie in the CI, or change one of them?
- **Options on the table:** (a) document that the estimate is not guaranteed to lie in the CI; (b) change one of the two quantities.
- **Ruling:** (a) document that the estimate is not guaranteed to lie in the exact CI, and regenerate the stored test results holding Zhang estimates on matching designs, 2026-11-19, owner
- **Why:** No reason recorded.
- **Rejected:** (b) changing the estimate or the CI.

<a id="DECISION-v1.0.6-TODO-204"></a>
### DECISION-v1.0.6-TODO-204: Perfect-predictor tuning fixtures: add noise to `inference_migration_complete_design()` / `edi_tuning_synthetic_experiment()`?

- **TODO:** [v1.0.6-TODO-145](release_v1_0_6.md#todo-145): **Unmuffled procedure-NA warnings in two tests, and a fixture that is an exact perfect predictor.**
- **Question:** Item (2): `inference_migration_complete_design()` adds noise collinear with x, so y is exactly linear in w, x, z and every caller with covariates hits `edi_perfect_predictor_warning`; `edi_tuning_synthetic_experiment()` has no noise for proportion / continuous responses. Make the noise non-collinear at the source (may move goldens and the benchmark tuner's inputs)?
- **Options on the table:** (a) add a little (non-collinear) noise to both fixtures, at the cost of moving goldens and the tuner's inputs; (b) leave the fixtures as they are.
- **Ruling:** (a) add a little noise to both fixtures, 2026-11-19, owner
- **Why:** No reason recorded.
- **Rejected:** (b) leaving the noise-free fixtures.

<a id="DECISION-v1.0.6-TODO-203"></a>
### DECISION-v1.0.6-TODO-203: Ordered probit on a one-level response: NA (like cauchit / cloglog), or the old estimate 0?

- **TODO:** [v1.0.6-TODO-144](release_v1_0_6.md#todo-144): **The three fixed-link ordinal kernels (cauchit, cloglog, probit) disagree on edge cases.**
- **Question:** After unifying the kernels, `InferenceOrdinalOrderedProbitRegr` on a one-level response gives NA instead of estimate 0 (a threshold-free fit with `converged = TRUE`), and single-level bootstrap draws are dropped instead of entering as exact zeros, which moves probit bootstrap CIs / p-values on such data. Confirm?
- **Options on the table:** (a) NA, as cauchit / cloglog already did (user-visible change for probit); (b) keep the old zeros.
- **Ruling:** (a) confirmed: probit on a one-level response returns NA, 2026-11-20, owner
- **Why:** "the old zeros were a bug" (owner).
- **Rejected:** (b) the old estimate 0 / zero draws.

<a id="DECISION-v1.0.6-TODO-201"></a>
### DECISION-v1.0.6-TODO-201: Should `InferenceOrdinalPropOddsRegr` support Fisher information like its probit sibling?

- **TODO:** [v1.0.6-TODO-142](release_v1_0_6.md#todo-142): **`InferenceOrdinalPropOddsRegr` lacks `supports_fisher_information()`, unlike its probit sibling.**
- **Question:** Adding `supports_fisher_information()` changes the testing types offered and the information source PropOdds uses (results change), so it was left out of the bit-identical refactor. Should PropOdds support it (and check cauchit / cloglog for the same gap)?
- **Options on the table:** (a) add it (and check cauchit / cloglog); (b) leave PropOdds without it.
- **Ruling:** (a) add `supports_fisher_information()` to PropOdds and check cauchit / cloglog for the same gap; verify the Fisher information is mathematically correct for each link, 2026-11-19, owner
- **Why:** No reason recorded.
- **Rejected:** (b) leaving PropOdds without the flag.

<a id="DECISION-v1.0.6-TODO-197"></a>
### DECISION-v1.0.6-TODO-197: Delete or fix the unused ZOIB wrapper `.fit_zero_one_inflated_beta` (`helper_zoib.R`)?

- **TODO:** [v1.0.7-TODO-55](release_v1_0_7.md#todo-55): **Every `betareg` call in EDI fails, so the beta fits silently fall
  back to OLS on logit(y).**
- **Context:** the 2026-11-17 verdict re-review (`new_feature_plans/v1_0_5/algorithm_choice_audit.md`, section
  "2026-11-17: verdict re-review") put the ZOIB wrapper on hold. Unverified suspicion there: `helper_zoib.R:135,143`
  reads `fit$coefficients`, which `fast_zero_one_inflated_beta_cpp` never returns (it returns `params`), so the wrapper
  would return NULL on real data; it has no callers and the bulk tests mock the kernel.
- **Options on the table:** (a) delete the wrapper; (b) fix it.
- **Ruling:** (a) delete the wrapper. 2026-12-14, owner ("record DECISION-v1.0.6-TODO-197 as option (a), delete").
- **Why:** the wrapper had no production caller: `InferencePropZeroOneInflatedBetaRegr` calls `fast_zero_one_inflated_beta_cpp`
  directly and builds its starts in C++.
- **Rejected:** (b) fix it.
- **Done:** 2026-12-14, in commit a0609284. `.fit_zero_one_inflated_beta`, `.build_zoib_start`, `.neg_loglik_zoib` and
  `.softmax_three_from_logits` were deleted from `helper_zoib.R` (with its `numDeriv::hessian` / `MASS::ginv` vcov
  rungs) together with their five reference test files; `.sanitize_proportion_response` stays.
- **Raised:** 2026-11-17 (verdict re-review); cited as an open owner decision in v1.0.7-TODO-55 (2026-11-19).

<a id="DECISION-v1.0.6-TODO-195"></a>
### DECISION-v1.0.6-TODO-195: Drop aliased count-part covariates on the positive rows, so more small-n zero-augmented fits stay estimable?

- **TODO:** [v1.0.6-TODO-140](release_v1_0_6.md#todo-140): **Leftovers from the zero-augmented identification fix.**
- **Question:** item (2), a change that alters results: drop aliased count-part covariates on the positive rows (as
  `glm` would), so more small-n datasets stay estimable instead of NA?
- **Options on the table:** (a) drop the aliased count-part covariates on the positive rows, as `glm` does; or keep
  returning NA (`zero_augmented_count_treatment_unidentified`) as the v1.0.6-TODO-132 guard does.
- **Ruling:** (a), 2026-11-19, owner. The docs must say it is the same as what `glm` does and link `glm`'s
  documentation.
- **Why:** no reason recorded beyond the item's own: more small-n datasets stay estimable instead of NA, matching
  `glm`.
- **Rejected:** keeping such fits NA.

<a id="DECISION-v1.0.6-TODO-191"></a>
### DECISION-v1.0.6-TODO-191: Risk-ratio subsampling / m-out-of-n p-values that almost never reject: which fix?

- **TODO:** [v1.0.6-TODO-137](release_v1_0_6.md#todo-137): **Risk-ratio subsampling and m-out-of-n p-values almost never
  reject.**
- **Question:** how to fix the near-zero null size of the g-computation RR subsampling and m-out-of-n tests.
- **Options on the table:** larger default b / m for ratio estimands; drop degenerate subsamples; a studentized
  pivot; Firth fits in subsamples. Evidence (null size, 200 datasets, n = 80): dropping degenerate draws gives
  subsampling 0.040 and m-out-of-n 0.035 (threshold-insensitive); Firth in subsamples 0.050 / 0.015; b = n/2 gives
  0.090 (plain, anti-conservative through the (1 - b/n) factor) or 0.020 (with sqrt(b/(1 - b/n))); studentized
  0.08-0.12 (anti-conservative, Hauck-Donner). Agent's recommended fix (owner decision): treat a degenerate subsample
  (an arm with zero or all events, or a non-converged/separated fit) as unusable in `compute_rr_resampling_pivot()`,
  count it, and return NA with a recorded reason when the dropped fraction exceeds a cap (0.05 or 0.10); Firth later;
  do not use a studentized pivot or just raise the default b; document that the ordinary bootstrap is the better
  choice for RR.
- **Ruling:** drop degenerate subsamples (an arm with zero or all events, or a separated / non-converged fit) and
  return NA with a recorded reason when their fraction exceeds 5% (same threshold as v1.0.6-TODO-2), 2026-11-19,
  owner. Firth inside subsamples is deferred: noted as `firth_penalties_report.md TODO-6` (v1.1.0).
- **Why:** No reason recorded beyond the evidence above.
- **Rejected:** a studentized pivot; raising the default b; Firth subsample fits for now.
- **Later:** the owner reopened the TODO the same day ("keep this TODO open"; the code stays as shipped, documented as
  provisional), and the default cap was changed to 0.8 by the owner on 2026-11-20 under v1.0.6-TODO-164 (1).

<a id="DECISION-v1.0.6-TODO-187"></a>
### DECISION-v1.0.6-TODO-187: `DesignSeqOneByOneiBCRD` with `n = NULL`: fix the redraw, or disallow `n = NULL`?

- **TODO:** [v1.0.6-TODO-133](release_v1_0_6.md#todo-133): **`DesignSeqOneByOneiBCRD` with `n = NULL` has the wrong
  randomization distribution.**
- **Question:** with no planned `n` the design falls back to a Bernoulli coin but redraws with forced balance at `t`.
- **Options on the table:** (a) when `private$n` is NULL, redraw with `generate_permutations_bernoulli_cpp(t, r,
  prob_T)` (the entry's "likely fix"); (b) disallow `n = NULL` for this design.
- **Ruling:** (b), 2026-11-19, owner: disallow `n = NULL` for `DesignSeqOneByOneiBCRD` with an assertion in the
  constructor (the design is kept; its Bernoulli fallback and the wrong redraw go away). Breaking.
- **Why:** No reason recorded.
- **Rejected:** (a) the Bernoulli redraw.

<a id="DECISION-v1.0.6-TODO-177"></a>
### DECISION-v1.0.6-TODO-177: Should sequential designs carry their own randomness, seeded per subject?

- **TODO:** [v1.0.6-TODO-123](release_v1_0_6.md#todo-123): **Sequential designs get their own randomness, seeded per
  subject.**
- **Question:** a `DesignSeqOneByOne*` design calls `set.seed(seed)` once at construction and then draws from R's
  global stream, so (a) any RNG use between construction and the assignments changes the allocation, (b) a saved
  trial does not continue exactly after `readRDS()` without the user saving `.Random.seed`, and (c) it resets the
  session's stream. Raised as an open owner question in v1.0.6-TODO-41.
- **Options on the table (v1.0.6-TODO-41):** fix the docs only (say this for sequential designs and show saving
  `.Random.seed`, done there), or make sequential designs carry their own RNG state (a larger change; would make
  save/restore exact without user code).
- **Ruling:** own randomness, 2026-11-18, owner (the TODO was added as an owner decision): when `seed` is given,
  derive each assignment's draw from `(seed, subject index t)` (the seed-per-draw-index rule EDI already uses so
  results don't depend on the thread count), run it with the session's RNG state saved and restored. `seed = NULL`
  keeps using the session's stream.
- **Why:** allocations then depend only on the seed and the subjects' data, a saved trial continues exactly, and the
  session's stream is untouched.
- **Rejected:** documentation-only.

<a id="DECISION-v1.0.6-TODO-175"></a>
### DECISION-v1.0.6-TODO-175: Hold theta-free RR intervals to the log-scale width cap of 5, or the +/-10 bound only?

- **TODO:** [v1.0.6-TODO-121](release_v1_0_6.md#todo-121): **Remaining raw-ratio-scale guards for the g-computation risk
  ratio.**
- **Question:** theta-free RR intervals (subsampling / m-out-of-n) are also held to the log-scale width cap of 5
  (bounds more than ~148x apart are rejected, as for log-OR subsampling).
- **Options on the table:** (a) keep the width cap of 5; (b) the +/-10 bound only.
- **Ruling:** (a), 2026-11-19, owner. No code change.
- **Why:** No reason recorded.
- **Rejected:** (b).

<a id="DECISION-v1.0.6-TODO-168"></a>
### DECISION-v1.0.6-TODO-168: KK g-comp RR studentized Bayesian-bootstrap undercoverage: new interval, documentation, or both?

- **TODO:** [v1.0.6-TODO-116](release_v1_0_6.md#todo-116): **Investigate the low coverage of the
  `InferenceIncidKKGCompRiskRatio` studentized Bayesian-bootstrap interval.**
- **Question:** the raw studentized interval covers about 0.89 at n = 60 (a small-sample property of the Bayesian
  bootstrap-t, not KK-specific, not the truth).
- **Options on the table:** (a) switch to a symmetric studentized interval on log RR (0.93 KK, 0.91 plain) and/or
  (b) document the small-sample undercoverage and point to log Wald / percentile / log basic.
- **Ruling:** both, 2026-11-19, owner: (a) add a symmetric studentized Bayesian-bootstrap interval on log RR for the
  two g-computation risk-ratio classes; (b) document the small-sample undercoverage of the raw-scale studentized
  interval (about 0.89 at n = 60, 0.93 at n = 200) and point to log Wald / percentile / log basic.
- **Why:** No reason recorded. Agent's recommendation was (b), plus (a) if a log-scale studentized RR path is wanted
  for consistency.
- **Rejected:** none.

<a id="DECISION-v1.0.6-TODO-160"></a>
### DECISION-v1.0.6-TODO-160: Tighten the bootstrap extreme-interval check for log-scale and ratio estimands?

- **TODO:** [v1.0.6-TODO-109](release_v1_0_6.md#todo-109): **Gaps left in the bootstrap extreme-interval check.**
- **Question:** (1) for log-scale estimands with a large outcome SD the outcome-SD cap (~100 log units) never binds,
  so degenerate Poisson/NegBin intervals are not caught; tightening it changes intervals accepted today. (2) The raw
  risk ratio of `InferenceIncidGCompRiskRatio` / `InferenceIncidKKGCompRiskRatio` keeps the outcome-SD cap: should a
  ratio scale get its own rule (e.g. apply the check to log RR)?
- **Options on the table:** change (1), change (2), both, or neither.
- **Ruling:** do both, 2026-11-18, owner. (1) For link-scale estimands always apply the +/-10 link-scale bound,
  whatever the outcome SD (newly rejects only intervals with a bound beyond a ratio of e^10). (2) Run the check for
  the g-computation risk-ratio classes on log(RR) with the link-scale rule.
- **Why:** No reason recorded.
- **Rejected:** keeping the outcome-SD cap for these cases.

<a id="DECISION-v1.0.6-TODO-158a"></a>
### DECISION-v1.0.6-TODO-158a: Perfect predictors among the inference covariates: drop them with a warning, or fit as specified?

- **TODO:** [v1.0.6-TODO-108](release_v1_0_6.md#todo-108): **Detect perfect predictors in the inference covariates, drop
  them and warn.**
- **Question:** how to handle covariates that predict the response exactly (leakage).
- **Options on the table:** drop the columns in the constructor with a warning; fit as specified and mark the SE
  nonestimable.
- **Ruling:** 2026-11-18, owner. In the top `Inference` class's constructor, check whether `y ~ w + X` fits with zero
  residual variance; if so, find the smallest set of columns whose removal restores a nonzero residual (it can be a
  combination, e.g. `y = x1 + x2`) and raise one classed warning (e.g. `edi_perfect_predictor_warning`) naming them
  and suggesting leakage. The detection is a cheap least-squares residual check, not a model fit. The constructor
  drops those columns from the covariates the class will use, with the warning, and every later fit (estimate, CIs,
  resampling) uses the reduced set, so the model is fitted once, without them.
- **Why:** with an exact fit the estimate of tau is exact but the SE is 0, so p-values and intervals degenerate;
  randomization keeps the reduced model unbiased.
- **Rejected:** fit as specified and mark the SE nonestimable.
- **Note:** the per-response-type definition (owner, 2026-11-18) stays in the TODO as the specification; the three
  implementation judgment calls are pending as [DECISION-v1.0.6-TODO-158](PENDING_DECISIONS.md#DECISION-v1.0.6-TODO-158).

<a id="DECISION-v1.0.6-TODO-156"></a>
### DECISION-v1.0.6-TODO-156: Should risk-diff's `generate_mod()` set a class-specific nonestimable reason?

- **TODO:** [v1.0.6-TODO-107](release_v1_0_6.md#todo-107): **`inference_incidence_risk_diff.R` (~L217-273) hard-codes the
  nonestimable reason `"model_fit_unavailable"`.**
- **Question:** the fix uses `generate_mod_nonestimable_reason %||% ...`, but no output changes today because
  risk-diff's `generate_mod()` never sets a reason; should it?
- **Options on the table:** add a class-specific reason; keep the generic one.
- **Ruling:** the fix stands (a reason set by `generate_mod()` is used); no class-specific reason is added,
  2026-11-18, owner (TODO closed).
- **Why:** "OLS risk difference fails in essentially one way (treatment not identified), which
  `model_fit_unavailable` already covers."
- **Rejected:** a class-specific reason.

<a id="DECISION-v1.0.6-TODO-152"></a>
### DECISION-v1.0.6-TODO-152: ZIP fits under zero-part separation: LBFGS candidate, separation detection, or both?

- **TODO:** [v1.0.6-TODO-103](release_v1_0_6.md#todo-103): **ZIP fits under separation in the zero-inflation part.** (Split
  out of v1.0.7-TODO-47 item (3), where it was first left for an owner decision: LBFGS candidate from pscl's start,
  separation detection, or leave to v1.1.0's multistart work.)
- **Question:** the zero-part coefficients diverge (supremum at infinity); warm and cold starts stop at different
  points.
- **Options on the table:** (a) an LBFGS candidate from pscl's start, keeping the lower nll (cheap; the
  multi-candidate pattern used elsewhere); (b) detect separation in the zero part and warn / mark the zero-part
  estimate nonestimable; (c) both; (from TODO-142) leave to v1.1.0's multistart work. Constraint: respect the
  2026-11-16 rule that replicates chain warm starts only when `likelihood_concave` is TRUE.
- **Ruling:** (c) both, 2026-11-19, owner: an LBFGS candidate from pscl's start keeping the lower nll, and detect
  separation in the zero part and warn / mark the zero-part estimate nonestimable. Done together with
  v1.0.6-TODO-6 (same flat zero-inflation region); the TODO's header records "owner decision: keep for v1.0.6"
  (2026-11-18).
- **Why:** No reason recorded.
- **Rejected:** (a) or (b) alone; deferring to v1.1.0.

<a id="DECISION-v1.0.6-TODO-149"></a>
### DECISION-v1.0.6-TODO-149: `InferenceOrdinalGCompMeanDiff$get_standard_error()`: keep it private, or drop `Wald`?

- **TODO:** [v1.0.6-TODO-100](release_v1_0_6.md#todo-100): **Remaining G-computation studentized gaps.**
- **Question:** the ordinal class's `get_standard_error()` "error" is not a bug: it is private there (the class
  composes `Wald`).
- **Options on the table:** keep it private (agent's recommendation); drop `Wald` to match the sibling classes.
- **Ruling:** keep `InferenceOrdinalGCompMeanDiff`'s `get_standard_error()` private (it composes `Wald`); no change,
  2026-11-18, owner.
- **Why:** No reason recorded (agent's recommendation).
- **Rejected:** dropping `Wald`.

<a id="DECISION-v1.0.6-TODO-147"></a>
### DECISION-v1.0.6-TODO-147: Should `InferenceIncidExactZhang`'s estimate use all subjects on KK designs, as documented?

- **TODO:** [v1.0.6-TODO-99](release_v1_0_6.md#todo-99): **`InferenceIncidExactZhang`'s point estimate ignores the matched
  pairs on KK designs.**
- **Question:** the code counts the reservoir only (estimate always 0 when every subject is matched), while the docs
  say the pooled 2x2 table across all subjects.
- **Options on the table:** fix the code to match the docs; or change the docs.
- **Ruling:** the estimate must use all subjects, as documented, 2026-11-18, owner.
- **Why:** No reason recorded beyond matching the documentation.
- **Rejected:** documenting the reservoir-only estimate.

<a id="DECISION-v1.0.6-TODO-143"></a>
### DECISION-v1.0.6-TODO-143: Allow the plain randomization test / CI at nonzero delta under general censoring?

- **TODO:** [v1.0.6-TODO-95](release_v1_0_6.md#todo-95): **In the slow randomization-bootstrap path with general censoring
  and `delta != 0`, `y_L`/`y_R` may not be shifted along with `y_sim`.**
- **Question:** the plain rand test / CI refused nonzero delta under general censoring; with the bounds shift now in
  place for the bootstrap randomization test, allow the plain ones too, with the same shift?
- **Options on the table:** allow with the same bounds shift; keep refusing.
- **Ruling:** allow, 2026-11-18, owner ("Follow-up 2026-11-18 (owner decision, agent)").
- **Why:** No reason recorded.
- **Rejected:** keeping the refusal.

<a id="DECISION-v1.0.6-TODO-138"></a>
### DECISION-v1.0.6-TODO-138: When separation forces a hardened refit that drops a covariate, warn?

- **TODO:** [v1.0.6-TODO-92](release_v1_0_6.md#todo-92): **When separation forces a hardened refit,
  `InferenceIncidProbitRegr` silently drops the separated covariate; it must warn.**
- **Question:** the hardened QR step drops the covariate and reports the reduced fit with no message.
- **Options on the table:** warn; stay silent.
- **Ruling:** warn, naming the dropped column(s) and why, 2026-11-18, owner. Check every class sharing that
  harden-and-refit step (logit, g-computation, other GLM families) and warn there too; once per object, never inside
  resampling.
- **Why:** No reason recorded.
- **Rejected:** silent drops.

<a id="DECISION-v1.0.6-TODO-135"></a>
### DECISION-v1.0.6-TODO-135: Gate BCa below 5 deletion units too, like the jackknife?

- **TODO:** [v1.0.6-TODO-89](release_v1_0_6.md#todo-89): **A jackknife with very few deletion units returns a finite but
  meaningless SE with no warning.**
- **Question:** the jackknife summary is NA below `EDI_JACKKNIFE_MIN_DELETION_UNITS = 5`; BCa was deliberately not
  gated (it uses replicates directly; with 2 units the acceleration is 0, so bias-corrected percentile), "owner to
  confirm".
- **Options on the table:** leave BCa ungated; gate it too.
- **Ruling:** BCa is also blocked below 5 units, 2026-11-18, owner.
- **Why:** No reason recorded.
- **Rejected:** leaving BCa ungated.

<a id="DECISION-v1.0.6-TODO-133"></a>
### DECISION-v1.0.6-TODO-133: Warn when an empty reservoir arm drops the KK Strat Cox IVWC reservoir half?

- **TODO:** [v1.0.6-TODO-87](release_v1_0_6.md#todo-87): **`InferenceSurvivalKKStratCoxPHIVWC`'s reservoir treatment-only
  fallback is never checked.**
- **Question:** an empty arm dropped the reservoir silently (routine for small KK reservoirs, same as the sibling IVWC
  classes); to warn, change `nRT > 0L && nRC > 0L` to `nRT + nRC > 0L`.
- **Options on the table:** silent (as the siblings); warn.
- **Ruling:** an empty reservoir arm warns too, 2026-11-18, owner.
- **Why:** No reason recorded.
- **Rejected:** silent drop.

<a id="DECISION-v1.0.6-TODO-132"></a>
### DECISION-v1.0.6-TODO-132: KK Strat Cox IVWC `estimate_only = TRUE` is a different estimator: which way to align?

- **TODO:** [v1.0.6-TODO-86](release_v1_0_6.md#todo-86): **`InferenceSurvivalKKStratCoxPHIVWC`'s `estimate_only = TRUE` is a
  different estimator.**
- **Question:** `estimate_only` weights the halves by sample size, the full call by inverse variance; resampling
  replicates use `estimate_only`.
- **Options on the table:**
  1. `estimate_only = TRUE` computes the same inverse-variance-weighted (IVW) combination as the full call
     (coordinator's recommendation). Bootstrap, jackknife and reusable-worker replicates then estimate the reported
     quantity, and the call-order dependence goes away. Cost: each replicate also computes both halves' variances, so
     resampling is slower for this class. Point estimates unchanged; bootstrap/jackknife results change.
  2. Report the sample-size-weighted estimator everywhere (make the full call match `estimate_only`). Keeps
     resampling fast, but changes the reported point estimate and uses a less efficient combination.
  3. Keep both and document the mismatch. No code change; the resampling intervals stay for a different estimator
     than the one reported, so this only labels the problem.
  Options 1 and 2 are "Changes that alter results" NEWS entries. Whichever is chosen, check the other KK IVWC classes
  for the same split (the 2026-11-07 Stereotype bug was the same kind).
- **Ruling:** option 1, 2026-11-19, owner; check the other KK IVWC classes for the same split. (First deferred by the
  owner on 2026-11-18: "leave for later".)
- **Why:** No reason recorded (coordinator's recommendation).
- **Rejected:** options 2 and 3.

<a id="DECISION-v1.0.6-TODO-115"></a>
### DECISION-v1.0.6-TODO-115: RMST randomization test: fix the horizon across draws, or require a prespecified `tau`?

- **TODO:** [v1.0.6-TODO-69](release_v1_0_6.md#todo-69): **RMST on interval-censored `DesignFixedBlockedCluster` data with a
  strong effect: randomization p-value >= 0.05 and asymptotic CI NA.**
- **Question:** the default tau is recomputed in every randomization draw (observed 39, null draws 162-180), so the
  test has power below alpha at large effects (0.027 vs 0.927 with a prespecified tau = 30; null 0.047 both).
- **Options on the table:** fix the horizon across draws (pooled or observed tau held fixed); or document that `tau`
  must be prespecified for randomization tests.
- **Ruling:** fix the horizon across draws, 2026-11-18, owner.
- **Why:** No reason recorded beyond the power evidence.
- **Rejected:** documentation-only.

<a id="DECISION-v1.0.6-TODO-101"></a>
### DECISION-v1.0.6-TODO-101: Python input validation: adopt a dependency, or hand-written checks?

- **TODO:** [v1.0.6-TODO-59](release_v1_0_6.md#todo-59): **Input-validation gate for the Python kernels.**
- **Question:** how to validate inputs before the pybind11 kernels.
- **Options on the table:** a third-party validator (`beartype`, `typeguard`, `jaxtyping`, `pydantic`,
  `icontract` / `deal`); or a private numpy-only module.
- **Ruling:** no new dependency, 2026-11-18, owner (the plan that follows in the TODO: a private
  `edi_kernels/_checks.py` with checkmate-named helpers).
- **Why:** Python has no checkmate equivalent for numpy values: `beartype`, `typeguard` and `jaxtyping` check types
  and shapes, not finite or 0/1 values; `pydantic` is heavy and awkward with arrays; `icontract` / `deal` still need
  every check written by hand.
- **Rejected:** every third-party validator.

<a id="DECISION-v1.0.6-TODO-99a"></a>
### DECISION-v1.0.6-TODO-99a: Strict article render over the ~10 min target: accept, or add a CI-size switch?

- **TODO:** [v1.0.6-TODO-57](release_v1_0_6.md#todo-57): **Articles as a CI gate.**
- **Question:** the full strict render takes 12 m 20 s on 2 workers because three articles take 4-7 min each
  (`matching-on-the-fly` 398 s, `planning-a-study` 305 s, `learn-statistics-through-edi` 240 s).
- **Options on the table:** accept the runtime; a CI-size switch for their simulations; run them on push to main only.
- **Ruling:** the ~12 min runtime is acceptable; no CI-size switch, 2026-11-18, owner.
- **Why:** No reason recorded.
- **Rejected:** a CI-size switch; push-to-main only.

<a id="DECISION-v1.0.6-TODO-99b"></a>
### DECISION-v1.0.6-TODO-99b: The article chunk that shows a warning on purpose: hide it, or opt it out of the gate?

- **TODO:** [v1.0.6-TODO-57](release_v1_0_6.md#todo-57): **Articles as a CI gate.**
- **Question:** `cluster-and-factorial-experiments.Rmd` chunk `cluster-warning` fails the gate because it shows EDI's
  cluster-SE warning on purpose.
- **Options on the table:** `warning = FALSE` and show the text another way; or a per-chunk opt-out in the gate.
- **Ruling:** per-chunk opt-out, 2026-11-18, owner.
- **Why:** No reason recorded.
- **Rejected:** `warning = FALSE`.

<a id="DECISION-v1.0.6-TODO-98a"></a>
### DECISION-v1.0.6-TODO-98a: What triggers the docs-only scenario agents?

- **TODO:** [v1.0.6-TODO-56](release_v1_0_6.md#todo-56): **Scenario tests written from the docs alone, per feature area.**
- **Question:** the trigger for a docs-only agent run when a feature area lands or changes.
- **Options on the table:** a release-gate checklist item; a step in the new-feature plan template.
- **Ruling:** neither: run every feature area as a weekly CI job (the `ANTHROPIC_API_KEY` secret is set, as for the
  other Claude CI jobs), 2026-11-18, owner. An area is skipped when nothing relevant to it changed since its last run,
  and the job keeps a durable store of what earlier runs learned (findings, workarounds, already-filed TODOs) that
  each run reads first and updates.
- **Why:** No reason recorded.
- **Rejected:** the release-gate item and the plan-template step.

<a id="DECISION-v1.0.6-TODO-98b"></a>
### DECISION-v1.0.6-TODO-98b: Docs-scenario job settings: caps, effort and re-runs of unchanged areas

- **TODO:** [v1.0.6-TODO-56](release_v1_0_6.md#todo-56): **Scenario tests written from the docs alone, per feature area.**
- **Question:** the 8-area / $15 caps, the effort level, and a periodic re-run of unchanged areas (agent's estimate:
  $5-12 per area, ~4 h for an 8-area run).
- **Options on the table:** as built (8 areas per run, $15 cap, no re-run of unchanged areas), or other values.
- **Ruling:** 2026-11-18, owner: weekly; Claude Opus 5.5 at effort `high`; $30 per-area cap; unchanged areas re-run
  every 42 days.
- **Why:** No reason recorded.
- **Rejected:** the $15 cap; no re-runs of unchanged areas.

<a id="DECISION-v1.0.6-TODO-95"></a>
### DECISION-v1.0.6-TODO-95: Should declared non-estimable results without a warning remain report-only?

- **TODO:** [v1.0.6-TODO-54](release_v1_0_6.md#todo-54) tracks the comprehensive NA audit.
- **Context.** The comprehensive gate reports explicit non-estimability separately from silent NAs. The public argument gate already counts a saved reason without a warning as silent. The current comprehensive digest records 199,045 declared rows.
- **Options.** (a) Keep the current report-only category for explicit comprehensive non-estimability. (b) Require a user-visible warning or a valid open TODO for these rows as well. Under (b), rerun the warning-capture suite to distinguish valid documented refusals from silent failures before gating on the refreshed digest.
- **Evidence.** The synthetic NA gate test passes under the current policy. The historical digest also has 591,100 rows with unknown warning status, which need independent regeneration.
- **Ruling:** (b) as the policy, enforced only after regeneration; until then (a)'s report-only behaviour stays,
  2026-12-15, owner. A declared non-estimable comprehensive row with no user-visible warning will count as a silent
  NA unless it cites a valid open release-prefixed TODO, matching the public argument gate. The comprehensive gate
  switches from report-only to failing once the comprehensive study has regenerated those rows with warning capture
  (`safe_call`'s `warnings=` field), so the 591,100 rows of unknown warning status are resolved first.
- **Why:** closes the disagreement between the comprehensive and public argument gates without blocking v1.0.6 on a
  regeneration that has not happened (owner, adopting the agent's recommendation).
- **Rejected:** (a) as the permanent policy; (b) enforced immediately on the current digest.
- **Revisit if:** the regenerated digest shows a large share of documented refusals that cannot reasonably warn.

<a id="DECISION-v1.0.6-TODO-87"></a>
### DECISION-v1.0.6-TODO-87: Keep the removal of the always-NaN keys from the Python kernel outputs?

- **TODO:** [v1.0.6-TODO-48](release_v1_0_6.md#todo-48): **Variance outputs are missing from the Python kernels.**
- **Question:** the fix removed always-NaN keys the C++ never set (logged under Changed in `python/CHANGELOG.md`: may
  break code that checks they exist).
- **Options on the table:** (a) keep the removal; restoring the keys is the implied alternative (not recorded).
- **Ruling:** (a) keep the removal (already logged under Changed in `python/CHANGELOG.md`), 2026-11-19, owner. No
  further change.
- **Why:** No reason recorded.
- **Rejected:** restoring the keys.

<a id="DECISION-v1.0.6-TODO-82"></a>
### DECISION-v1.0.6-TODO-82: `na.rm` in `compute_rand_two_sided_pval()`: remove it, or keep it as "drop non-finite draws"?

- **TODO:** [v1.0.6-TODO-43](release_v1_0_6.md#todo-43): **`na.rm` in `compute_rand_two_sided_pval()` does nothing, and the
  finite-draw minimum is misdocumented.**
- **Question:** the argument is asserted but never used; non-finite draws are always dropped.
- **Options on the table:** honour `na.rm = FALSE` literally (return NA if any draw is non-finite); remove the
  argument; keep it as "drop non-finite draws" and fix the docs. Honouring `na.rm = FALSE` literally would break
  every rand CI, because the CI search (`inference_all_abstract_rand_ci.R` ~L454) passes `na.rm = FALSE` and some
  draws fail.
- **Ruling:** keep `na.rm`, documented as "drop non-finite draws", 2026-11-18, owner.
- **Why:** honouring it literally would break every rand CI (above).
- **Rejected:** removing the argument; honouring `na.rm = FALSE` literally.

<a id="DECISION-v1.0.6-TODO-76"></a>
### DECISION-v1.0.6-TODO-76: KK designs with `n = NULL`: what does the burn-in mean, or require `n`?

- **TODO:** [v1.0.6-TODO-38](release_v1_0_6.md#todo-38): **KK14, KK21 and KK21stepwise crash on the first assignment when
  `n = NULL`.**
- **Question:** what burn-in means without `n`.
- **Options on the table:** an absolute `t_0`; burn-in until the covariate model matrix exists (as implemented); or
  require `n` for KK designs and error clearly at construction.
- **Ruling:** KK designs with `n = NULL` start matching once the covariate model matrix exists (no requirement for
  `n`), 2026-11-18, owner.
- **Why:** No reason recorded.
- **Rejected:** requiring `n`; an absolute `t_0`.

<a id="DECISION-v1.0.6-TODO-67"></a>
### DECISION-v1.0.6-TODO-67: 606 open results-freshness findings: stable unit-keyed ids then cite, one audit-wide citation, or leave listed until the regeneration?

- **TODO:** [v1.0.6-TODO-31](release_v1_0_6.md#todo-31): **Regenerate the stale result rows.**
- **Context:** the weekly results-freshness audit (run 45033002717 at `9186e6a5`, 2026-11-22; issue #23) reports 606
  row groups generated before their class's code last changed: `comprehensive_tests_mse.csv` 103,
  `comprehensive_tests_size.csv` 103, `comprehensive_tests_coverage.csv` 102,
  `comprehensive_coverage_attempt_summary.csv` 102, `comprehensive_tests_power.csv` 101, and the calibration summary
  of campaign 2026-11-15-e36c7710 (`calibration-results` branch) 95. They are real (the rows predate the code), and
  v1.0.6-TODO-31 already plans the regeneration, but the open-decisions list (issue #56) counts them as uncovered:
  a finding leaves the list only when a run stops reporting it, an open release TODO cites its exact
  `results-freshness-m<hex>` id, or DISMISSED_DECISIONS.md lists it. The id is a hash of the unit
  (`<file>::<class>::<family>`) and a key built from the finding text with digits masked
  (`mech_key()` in `.github/scripts/audit_common.py`); that text names the short hashes of the commits that changed
  the class, so the id changes each time the class changes again, and a citation goes stale silently.
- **Options:**
  - (a) Key results-freshness findings on the unit alone (pass a fixed `key`, e.g. `stale-class`, from
    `.github/scripts/audits/results_freshness.py`, which `track_mechanical()` already supports), then cite the 606
    ids once in v1.0.6-TODO-31. Ids stay stable until the rows are regenerated; one long citation list in the TODO.
  - (b) Let `audit_decisions.py` (and `cited_decisions()`) accept an audit-wide citation, e.g. an open TODO containing
    `results-freshness-m*`, so every open finding of that audit counts as covered. Short, but it would also hide new
    stale groups that appear later, until the TODO is ticked.
  - (c) Change nothing: leave the 606 listed until the next comprehensive and calibration regeneration clears them,
    and treat results-freshness as known in the triage sweeps.
- **Evidence:** counts above from `results-freshness/mechanical_open.json` on `audit-notes` (2026-11-22); every
  finding gives the regenerate command for its class. The calibration campaign is still running (v1.0.6-TODO-227),
  so its 95 groups clear only after it finishes.
- **Raised:** 2026-11-23, by the audit triage sweep (coordinator, owner request).
- **Ruling:** (c) leave the findings listed; the full 1.0.5 comprehensive regeneration clears them. 2026-11-23, owner
  (with the 1.0.5 release-cut ruling: v1.0.5 regenerates every comprehensive row at the release commit; see
  `release_v1_0_5.md`, "Release cut (owner ruling 2026-11-23)").
- **Why:** No reason recorded. A full regeneration rewrites every row group the audit lists for the four
  `comprehensive_tests_*.csv` tables and `comprehensive_coverage_attempt_summary.csv`, so citing ids that would vanish
  with it is moot. The 95 calibration-summary groups stay open at the 1.0.5 tag: calibration does not gate a patch
  release ([DECISION-v1.0.6-TODO-409c](#DECISION-v1.0.6-TODO-409c)); they clear when campaign 2026-11-15-e36c7710 (or
  a later one) finishes and is analysed (v1.0.6-TODO-227).
- **Rejected:** (a) unit-keyed stable ids and one citation list in v1.0.6-TODO-31; (b) an audit-wide
  `results-freshness-m*` citation.
- **Revisit if:** stale groups persist after the 1.0.5 regeneration's rows are committed and the weekly audit has run
  on that commit, or the full regeneration is dropped for slices.

<a id="DECISION-v1.0.6-TODO-61"></a>
### DECISION-v1.0.6-TODO-61: Should randomization replicates chain warm starts?

- **TODO:** [v1.0.6-TODO-25](release_v1_0_6.md#todo-25): **Randomization distribution of warm-started fits depends on the
  core count.**
- **Question:** the reused-worker randomization path chained warm starts within each core's chunk, so results
  depended on the core count.
- **Options on the table:** start every permutation's fit from the full-data MLE; or fix chunk boundaries
  independently of cores (keeping the chaining).
- **Ruling:** accepted the fix, 2026-11-19, owner: randomization replicates never chain warm starts, for any class;
  every permutation starts from the full-data fit. Supersedes the 2026-11-16 ruling that concave classes chain.
- **Why:** No reason recorded; the fix showed no measurable slowdown (Poisson, NegBin, PropOdds) and made 1-core vs
  2-core bit-identical.
- **Rejected:** chaining with core-independent chunks; the 2026-11-16 concave-classes-chain rule.

<a id="DECISION-v1.0.6-TODO-60"></a>
### DECISION-v1.0.6-TODO-60: KK21 proportion speedup: which clamp for 0/1 responses?

- **TODO:** [v1.0.6-TODO-24](release_v1_0_6.md#todo-24): **KK21 proportion speedup loses all weights when a response is 0 or
  1.**
- **Question (open design question, both KK21 classes):** the eps clamp makes a 0/1 response a +/-36 logit outlier for
  the OLS t-statistics.
- **Options on the table:** (a) the eps clamp (as fixed first); (b) a milder clamp such as (y(n-1)+0.5)/n, which
  would keep more signal.
- **Ruling:** (b), 2026-11-19, owner: use the milder clamp (y(n-1)+0.5)/n in both KK21 proportion speedups; document
  it as the standard choice in the literature (Smithson & Verkuilen 2006) and add it to REFERENCES.md.
- **Why:** it keeps more signal; it is the standard choice in the literature (Smithson & Verkuilen 2006).
- **Rejected:** (a) the eps clamp.

<a id="DECISION-v1.0.6-TODO-48"></a>
### DECISION-v1.0.6-TODO-48: KK CLMM quadrature: raise the fixed Gauss-Hermite rule from 20 to 60 nodes, wait for adaptive quadrature, or keep 20?

- **TODO:** [v1.0.6-TODO-13](release_v1_0_6.md#todo-13): **KK ordinal CLMM cloglog link disagrees with `ordinal::clmm`.**
- **Context (2026-11-24, agent):** EDI is the side that is off. On the two disagreeing cells (cloglog, n = 60,
  sigma_b = 1.2, seeds 2 and 3 of `test-ordinal-kk-clmm-matches-clmm-all-links-reference.R`) both fits are stationary
  for their own objective (EDI gradient norm 7e-6 / 2e-6, clmm max gradient 1e-6 / 2e-6), but EDI maximizes the
  marginal likelihood approximated by a fixed 20-node non-adaptive Gauss-Hermite rule, which is inaccurate at the
  fitted sigma of 2.1-2.6. Under the marginal likelihood computed by `integrate()` (rel.tol 1e-12) clmm's parameters
  are better in both cells: nll 72.0694 vs EDI 72.1193 (seed 2) and 61.7877 vs 61.8786 (seed 3). EDI's 20-node nll at
  its own optimum is 71.9978 / 61.8898. Passing `n_gh = 60L` to `fast_ordinal_clmm_cpp()` moves EDI onto clmm's
  optimum: treatment 0.8146 -> 0.7752 (clmm 0.7755), 0.2590 -> 0.2799 (clmm 0.2797), at about twice the fit time
  (0.04 -> 0.09 s). The kernel already takes `n_gh`; the R class never passes it, and `clmm_score_residuals()`
  hard-codes `n_gh = 20L` (`inference_ordinal_KK_clmm_abstract.R` ~L247).
- **Options:**
  - (a) pass `n_gh = 60L` from every KK CLMM fit call and the score-residual helper (R-only, no rebuild), as the
    owner ruled for the Poisson GLMM on 2026-10-24 (20 -> 60); changes every KK CLMM result slightly (at small
    sigma by ~1e-6 or less), roughly doubles fit time, breaks `test-ordinal-kk-clmm-migration-golden.R` (re-pin) and
    lets the cloglog sigma_b = 1.2 tolerance go back from 5e-2 to about 3e-3;
  - (b) wait for adaptive quadrature (v1.2.0-TODO-153, C++ in `fast_ordinal_clmm.cpp`), keep 5e-2 meanwhile;
  - (c) keep 20 nodes and document the bias at large sigma.
- **Recommendation (agent, 2026-11-24):** (a): it is R-only, follows the Poisson GLMM precedent, and fixes the
  measured gap; (b) is the eventual fix.
- **Raised:** 2026-11-24, by the agent that investigated v1.0.6-TODO-13 (owner request "which side is wrong").
- **Ruling:** (a), owner 2026-11-24: n_gh = 60 for KK CLMM. Implemented 2026-11-24 (R-only): `KK_CLMM_N_GH = 60L`
  is passed by every KK CLMM `fast_ordinal_clmm_cpp()` call (observed fit, randomization / bootstrap refits via
  `compute_ri_estimate_rcpp()`, the Newton retry and SE refit that copy those arguments, and the score-test null fit)
  and used by `clmm_score_residuals()`; see the TODO's done note.
- **Why:** "EDI's 20-node quadrature is off the MLE at sigma ~2-2.6; 60 nodes land on clmm's optimum; same as the
  Poisson GLMM ruling of 2026-10-24" (owner, 2026-11-24).
- **Rejected:** (c) keep 20 nodes. (b), adaptive quadrature (v1.2.0-TODO-153), stays the eventual fix.

<a id="DECISION-v1.0.6-TODO-17"></a>
### DECISION-v1.0.6-TODO-17: Calibration early stopping of clearly passing null units: settle the five design questions

- **TODO:** [v1.0.7-TODO-14](release_v1_0_7.md#todo-14): **Stop clearly passing null cells early in calibration campaigns.**
- **Context:** two looks per null unit (e.g. at 500 and 1000 replicates); a unit stops at the first look if every test
  in it is clearly inside its bound. Rough saving 30-50% of null work. These questions are to be settled before any
  code.
- **Questions:**
  1. Stopping only for "clearly passing" is non-binding futility stopping: it cannot add false flags, but it lowers the
     power to flag a mildly miscalibrated cell (for example a true size of 0.06). Choose the first-look margin from the
     power that must be kept, and check it by simulation of the planner with known true sizes.
  2. Multiple testing: the campaign runs Benjamini-Hochberg over every test in the plan with unrun tests as p = 1, so
     interim flags are never withdrawn. Define the p-value of a stopped unit (its first-look p-value is valid under
     non-binding futility) and show that this keeps `m_total` and the monotonicity argument intact.
  3. Precision and the convergence analysis: stopped units have wider intervals; the |error| vs n_eff slopes and the
     per-class pages must weight by replicates actually run, and the README must say which units stopped.
  4. Estimates after a sequential stop are slightly biased; say whether the published size / coverage use them as
     they are.
  5. Confirmation replicates (5,000 at 0.01 / m_total) are unchanged.
- **Evidence (2026-12-01, agent):** from campaign `2026-11-15-e36c7710`'s screening stats (`stats/tests.csv.gz` on `origin/calibration-results`, wave 61). Null cells account for 77% of the screening fit time (11,127 core-hours in all). Of 6,631 null units (class x design x prob_T x n) with at least 900 replicates in, every test in the unit ends with size <= 0.06 and coverage >= 0.94 in 61% of them (59% of null fit time), <= 0.065 / >= 0.935 in 72% (71%), and <= 0.07 / >= 0.93 in 78% (80%). These are 1000-replicate figures, so the share that would pass a first look at 500 is lower. Stopping that share at 500 would save at most about half their cost, roughly 20-30% of screening time, not the 30-50% guessed above. The power simulation in question 1 still has to be done.
- **Ruling (2026-12-11, owner):** Simulate before activation. A stopped test contributes a screening p-value of 1
  to the full planned BH family. Keep independent confirmation and its cutoff unchanged. Select a first-look
  margin from a detection-power target. Publish actual replicate counts and identify stopped estimates.
- **Prototype:** The 500/1,000-look synthetic study selected a 0.005 margin under a 99% detection-retention
  target for scenarios with at least 80% fixed-design power. See the calibration-gates plan for results
  and limitations. The live workflow remains on fixed screening.
- **Raised:** 2026-11-11, owner (the entry is an owner exception to the v1.0.6 entry rule).

<a id="DECISION-v1.0.6-TODO-12"></a>
### DECISION-v1.0.6-TODO-12: Bootstrap p-values with `na.rm = TRUE`: minimum valid-replicate fraction, and user-settable?

- **TODO:** [v1.0.6-TODO-2](release_v1_0_6.md#todo-2): **Fractional-validity guard for bootstrap p-values with `na.rm`.**
- **Question:** decide the threshold and whether it is user-settable.
- **Options on the table:** a threshold value; fixed or user-settable.
- **Ruling:** default minimum 95% valid replicates, user-settable, 2026-11-19, owner.
- **Why:** it mirrors the 5% invalid-interval cap for CIs.
- **Rejected:** a fixed (non-settable) threshold.

<a id="DECISION-v1.0.6-TODO-4a"></a>
### DECISION-v1.0.6-TODO-4a: SPBR jackknife: is a trailing partial permuted block its own unit or merged into the previous one?

- **TODO:** [v1.0.6-TODO-1](release_v1_0_6.md#todo-1): **Block jackknife on SPBR / FixedBlocking leaves out whole strata.**
- **Question:** with the permuted block as the jackknife unit on `DesignSeqOneByOneSPBR` (fix (b), owner-chosen at
  v1.0.5-TODO-162), what to do with partial trailing blocks.
- **Options on the table:** its own unit; merge into the previous block.
- **Ruling:** merged into the previous block (not its own unit), 2026-11-19, owner.
- **Why:** No reason recorded.
- **Rejected:** its own unit.

<a id="DECISION-v1.0.6-TODO-4b"></a>
### DECISION-v1.0.6-TODO-4b: FixedBlocking jackknife: delete-one within strata, or the t(G - 1) / minimum-group rule?

- **TODO:** [v1.0.6-TODO-1](release_v1_0_6.md#todo-1): **Block jackknife on SPBR / FixedBlocking leaves out whole strata.**
- **Question:** FixedBlocking has no permuted blocks.
- **Options on the table:** (a) delete-one within strata; the t(G - 1) / minimum-group rule from the rejected fix (a)
  of v1.0.5-TODO-162.
- **Ruling:** (a) delete-one within strata, the stratified JKn jackknife (Wolter, Introduction to Variance
  Estimation): each subject is a unit, each stratum's contribution weighted by (n_h - 1)/n_h; document it and add
  Wolter to REFERENCES.md, 2026-11-19, owner.
- **Why:** No reason recorded.
- **Rejected:** the t(G - 1) / minimum-group rule.
- **Note:** the implementation deviated from the literal (n_h - 1)/n_h weighting (reweighting-equivalent replicates,
  "owner to confirm" in the TODO); the variance form was kept by the owner under v1.0.6-TODO-165 (1), 2026-11-20.

## v1.0.5

<a id="DECISION-v1.0.5-TODO-207"></a>
### DECISION-v1.0.5-TODO-207: Step 5 benchmarks: R 35 and Python 31 regressions, mostly explained by v1.0.6 correctness work and the portable Python build: accept, confirm first, or fix?

- **TODO:** [v1.0.5-TODO-207](release_v1_0_5.md): **G2 benchmarks: R 35 and Python 31 regressions against the 2026-11-09 reports.**
- **Raised:** 2026-12-06, agent, in release-cut step 5.
- **Context:** step 5 passes when `compare_benchmark_runs.R --normalize-host` finds no unexplained regression (time
  ratio at least 1.25x and at least 0.05 ms slower after host normalization). The baseline reports are from
  2026-11-09, v1.0.4-era code; the R one was generated on a different host.
- **Evidence:** R (quiet host, factor 1.23): `InferenceOrdinalCLMM` 3.4-4.0x, `InferenceIncidKKCondLogitGLMMOneLik`
  3.0x, `InferenceOrdinalGLMM` 1.8-2.5x, other GLMM paths about 1.5-1.9x; the KK CLMM fit was reworked since
  (f27d8c00, cf4b5a29, 502a3c86). Python (rerun on a quiet host, factor 1.10, same 31 rows as the first run):
  `InferenceIncidBinomialIdentityRiskDiff` 36x (0.05 -> 1.97 ms), `CountZeroInflatedNegBin` 5.3x, `CountNegBin` 3.7x,
  most GLMs 1.3-3x. The Python build went portable in 2bbe6aa5 (v1.0.6-TODO-284; the baseline was `-march=native`) and
  the identity-link binomial solver gained observed-Newton, KKT-confirmation and feasible-start work (v1.0.6-TODO-267,
  -221, -275, -142). None of this is confirmed by an A/B timing yet.
- **Options:**
  1. Accept as explained: add the 66 rows to the compare's explained list citing the commits, and regenerate the
     baseline reports from this run. Consequence: step 5 passes now; a real slowdown in the CLMM path, if any, ships.
  2. Confirm first: time a host-tuned Python build (`EDI_PY_PORTABLE=OFF`, the same CMake build the benchmark already
     does, into `/tmp`) against the portable one, and time the CLMM and identity-binomial kernels on fixed data at
     edd40b27 and f4eb9cd2 (R needs a targeted compile of the touched `.cpp` files at edd40b27, owner's call). Then
     option 1 for what is explained and a TODO for the rest. Consequence: about 1-2 h, and builds the owner must allow.
  3. Fix the CLMM and identity-binomial slowdowns before release. Consequence: code change on frozen main, so a
     re-freeze and a new regeneration.
- **Recommendation (agent):** option 2 for the Python host-tuned build (cheap, no R build), then option 1, with a
  v1.0.7 TODO to profile the KK CLMM path.
- **Ruling:** option 2, 2026-12-06, owner: time a host-tuned Python build against the portable one, then mark the
  explained rows as explained and file a TODO for the rest.
- **Why:** No reason recorded.
- **Rejected:** option 1 (accept all without an A/B); option 3 (fix before release: re-freeze and regeneration).
- **Revisit if:** a regenerated portable baseline still shows the identity-link binomial or NegBin rows slower.
- **Applied (agent, 2026-12-07):** host-tuned build (`EDI_PY_PORTABLE=OFF`, `/tmp/edi_py_build_native`, copy of the
  release tree in `$W/native_tree`), benchmark on a quiet host. Portable vs host-tuned on one host: 19 rows 1.3-3.9x
  slower, so the portable build explains most of the Python regressions; host-tuned vs the 2026-11-09 baseline still
  18 rows (identity-link RD 41x, log-binomial 2x, NegBin 4x, ZINB / hurdle covered by v1.0.6-TODO-410). The compares
  had also been run without `benchmark_regression_allowlist.csv`, which already holds the owner-accepted KK CLMM / GLMM
  / ZIP / ZINB / hurdle / OrderedProbit / ExactZhang rows (v1.0.6-TODO-285, -410, -427); with it, R 8 and Python 25
  rows were left. Four rows added to that file: portable build (v1.0.6-TODO-284), identity / log-binomial solver
  (v1.0.6-TODO-267/-221/-275/-142), and two citing [v1.0.7-TODO-188](release_v1_0_7.md#todo-188) for the unbisected
  rest. Both compares now print `RESULT: PASS` (R 35 explained, Python 31). The requested KK CLMM profiling TODO was
  not filed: v1.0.6-TODO-410 already covers those rows (owner accepted 2026-11-23).

<a id="DECISION-v1.0.5-TODO-206"></a>
### DECISION-v1.0.5-TODO-206: Step 4 path-audit compare still fails on the baseline's own cells (1,892 worsenings, 51 silent NAs): allowlist and file TODOs, fix first, or accept?

- **TODO:** [v1.0.5-TODO-206](release_v1_0_5.md): **Path-audit compare fails: about 1,890 unallowlisted worsenings, which restricting to the baseline's cells does not remove.**
- **Raised:** 2026-12-06, agent, in release-cut step 4. Option 1 of the first version of this decision (restrict the
  compare to the cells both runs cover) was chosen by the owner the same day and run; it did not clear step 4, so the
  decision is reopened with the new evidence.
- **Context:** step 4 passes when the compare exits 0 and every worse cell matches
  `path_audits_regression_allowlist.csv`.
- **Evidence:** the filter kept 19.53 of 19.68 million rows and the compare still reports 1,892 unallowlisted
  worsenings. The 542 default rows are bucketed in
  [`v1_0_5_release_cut_path_audit_worsenings.csv`](../audits/v1_0_5_release_cut_path_audit_worsenings.csv): 94 methods
  not run because they are on the harness's slow-path lists (the baseline had forced-run rows); 378 NAs that carry a
  classed warning added by v1.0.6 work (BCa boundary, procedure NA, unsupported); 51 silent NAs (`warnings=none`) that
  look like regressions, worst `OrdinalStereotypeLogitRegr [design_formula=~1]` estimate NA on every row and
  `PropKKGLMM (model_formula=~.)` NA on 66% of diamonds and ionosphere rows; 11 removed rows with no explanation
  (`IncidKKModifiedPoisson` LR / score / gradient, `SurvivalKMDiff` / `SurvivalRestrictedMeanDiff` randomization CIs);
  8 harness refusals and anomaly filters.
- **Options:**
  1. Allowlist the slow-path, warned and harness-refusal rows (one allowlist row per bucket and class, citing the
     commits), file v1.0.7 TODOs for the 51 silent NAs (one per class; StereotypeLogit `~1` and PropKKGLMM `~.` as
     serious) and the 11 unexplained removals, then rerun the compare. Consequence: step 4 passes; the two clear bugs
     ship in 1.0.5 with their rows marked in the path audits.
  2. As 1, but fix `OrdinalStereotypeLogitRegr [design_formula=~1]` and `PropKKGLMM (model_formula=~.)` before
     release. Consequence: code change on frozen main, re-freeze, rebuild, and a new regeneration of at least those
     classes (the runbook regenerates everything).
  3. Accept the new path audits as the 1.0.5 baseline (commit them with step 3e) and file one v1.0.7 TODO to work
     through the CSV. Consequence: step 4 passes by ruling; the bucketing is kept but no per-class TODOs now.
- **Recommendation (agent):** option 1. Option 2 costs a full regeneration for two classes.
- **Ruling:** option 1, 2026-12-06, owner: allowlist the slow-path, warned and harness-refusal rows and file v1.0.7
  TODOs for the silent NAs and the unexplained removals.
- **Why:** No reason recorded. (Agent's recommendation: option 2 costs a full regeneration for two classes.)
- **Rejected:** option 2 (fix StereotypeLogit `~1` and PropKKGLMM `~.` before release); option 3 (accept the new
  path audits without per-class TODOs).
- **Revisit if:** a v1.0.7 bisect shows a silent NA came from a change that also touches results that are not NA.
- **Applied (agent, 2026-12-07):** every worsening of the filtered compare got a disposition (`d` column of
  [`v1_0_5_release_cut_path_audit_worsenings.csv`](../audits/v1_0_5_release_cut_path_audit_worsenings.csv), cells
  mapped to methods through `path_audits_source.R`'s column spec, messages from the unfiltered release rows):
  warned NA 1,363, warned unsupported 117, slow path not run 101, harness refusal 53, silent NA 238 (17 classes),
  unexplained 20 (5 classes). 133 rows added to `path_audits_regression_allowlist.csv`, one per disposition and class
  with the exact columns, plus one for `IncidKKCondLogitGLMMOneLik` on the designs only the unfiltered compare sees.
  Filed [v1.0.7-TODO-189](release_v1_0_7.md#todo-189) (`OrdinalStereotypeLogitRegr`, serious),
  [TODO-190](release_v1_0_7.md#todo-190) (`PropKKGLMM`, serious), TODO-191-205 (the other 15 silent-NA classes) and
  [TODO-206](release_v1_0_7.md#todo-206) (unexplained removals). Step 4 compare, unfiltered and filtered:
  `RESULT: PASS`.

<a id="DECISION-v1.0.5-TODO-205"></a>
### DECISION-v1.0.5-TODO-205: Write the comprehensive audit baseline from the 50-rep release results (1,534 new findings, 324 of them filed as v1.0.7 TODOs; 747 resolved pruned)?

- **TODO:** [v1.0.5-TODO-205](release_v1_0_5.md): **Results audit of the 50-rep regeneration: 1,534 new findings, 747 resolved.**
- **Raised:** 2026-12-06, agent, in release-cut step 3d (owner chose "triage + TODOs" the same day).
- **Context:** step 3d passes when the audit exits 0 or every new finding has a TODO. `audit_comprehensive_results.R
  --force` on the release results (f4eb9cd2, EDI.so 520e7745, 50 reps, every class to rep 50) reports 3,842 findings:
  1,534 not in the accepted baseline, and 747 baseline findings that no longer occur. Each cell now has 1,500-3,650
  rows, so FDR-controlled tests flag small deviations that 5-10 reps could not; 160a0dcc changed every randomization
  p-value and CI. `--write-baseline` needs the owner's approval (runbook step 3d). The list, with the TODO or this
  decision against each finding: `R/package_metadata/audits/v1_0_5_release_cut_audit_new_findings.csv`.
- **Evidence:**
  - Serious (324), filed: v1.0.7-TODO-182 (custom-statistic randomization CI coverage 0.000 on count / proportion,
    13), v1.0.7-TODO-183 (ordinal KK CLMM: 29 "object '.staticInstance' not found" errors, 30 CIs down to 0.000),
    v1.0.7-TODO-184 (type-I error above 0.10, 61, up to 0.453), v1.0.7-TODO-185 (coverage below 0.90, 146),
    v1.0.7-TODO-186 (bias 35, degenerate CIs 10).
  - Moderate (1,210), only under this decision: 849 `pval_miscalibration` with type-I error at most 0.10 (median
    0.045; 101 below 0.03, conservative), 248 `low_coverage` at 0.90 or above (93 of them over-cover, at 0.959 or above),
    113 `low_power`.
  - Resolved (747): 395 `low_coverage`, 190 `pval_miscalibration`, 156 `low_power`, 6 `degenerate_ci`.
- **Options:**
  1. Write the baseline from the release results (`EDI_COMPREHENSIVE_RESULTS_DIR=$W/results ... --write-baseline`,
     then copy it into `R/package_tests/` with step 3e). All 3,842 become accepted; the 324 serious ones stay open
     through their v1.0.7 TODOs. Consequence: step 3d passes and later audits flag only changes from the release
     state; the moderate findings get no further tracking.
  2. As 1, but also file TODOs for the moderate `pval_miscalibration` cells with type-I error from 0.07 to 0.10 (99
     cells). Consequence: more v1.0.7 work tracked; the release is not held up.
  3. Do not write a baseline for 1.0.5; tag with step 3d failing on the 1,210 moderate findings. Consequence: every
     later audit run keeps reporting them; the runbook gate stays unmet.
- **Recommendation (agent):** option 1. The moderate findings are within what 50 reps of finite-sample methods
  produce, and the serious ones are tracked.
- **Ruling:** option 2, 2026-12-06, owner: write the baseline from the release results (all 3,842 findings accepted,
  the 747 resolved ones pruned), and also file the 99 moderate `pval_miscalibration` cells with type-I error above
  0.07 and at most 0.10 as [v1.0.7-TODO-187](release_v1_0_7.md#todo-187).
- **Why:** No reason recorded.
- **Rejected:** option 1 (baseline only, no TODO for the 0.07-0.10 cells); option 3 (no baseline, step 3d left failing).
- **Revisit if:** a later regeneration at 50 reps shows any of the accepted moderate findings growing past the serious
  thresholds (type-I error above 0.10, coverage below 0.90).
- **Applied (agent, 2026-12-06):** the baseline written by `--write-baseline` on the release rows (release clone's
  `audit_comprehensive_results.R`, `EDI_COMPREHENSIVE_RESULTS_DIR` on the six release CSVs) installed in `$W/results/`
  and the clone's `R/package_tests/`; it lands on `main` with the step 3e commit. Finding-to-TODO list updated:
  [`v1_0_5_release_cut_audit_new_findings.csv`](../audits/v1_0_5_release_cut_audit_new_findings.csv) (1,111 rows now
  under this decision only).

<a id="DECISION-v1.0.5-TODO-204"></a>
### DECISION-v1.0.5-TODO-204: Regeneration: skip a class/method/dataset/design after K = 3 timeouts, counted across the wave, with no row for skipped calls?

- **TODO:** [v1.0.5-TODO-204](release_v1_0_5.md): **Comprehensive regeneration: harness fixes before the re-freeze.**
- **Context:** release-cut wave 1 at 912c61aa hit the 120 s per-call limit about 6,600 times in 12 h. The hits sit in a
  few class x method x dataset x design combinations that time out on nearly every rep (InferenceIncidLogRegr
  `compute_lik_ratio_bootstrap_confidence_interval` on cancer / FixediBCRD: 308 hits; lik-ratio bootstrap and
  Bartlett CIs for InferenceOrdinalStereotypeLogitRegr on diamonds and InferenceCountNegBin on abalone; Bayesian
  bootstrap CIs for InferenceIncidBinomialIdentityRiskDiff on cancer / SPBR). Each hit costs up to 135 s plus a worker
  restart; ordinal calls ran 21x and count calls 5x the planner's estimates, putting wave 1 at 1-2.5 weeks. On
  2026-11-25 the owner chose to skip a combination once it has timed out K times rather than add classes to
  `is_skipped_inference_label()` (which would drop every method of a class on every dataset).
- **What was implemented (agent, 2026-11-25, for the owner to confirm):**
  - K = 3 (`run_comprehensive_shard.R --skip-after-timeouts 3`; `COMPREHENSIVE_SKIP_REPEAT_AFTER_TIMEOUT=K`;
    0 turns it off, 1 is the old skip-after-one behavior).
  - The combination key is dataset, response type, design, inference label (class plus its model formula) and
    method; each timeout counts once per full result key (rep, beta_T, prob_T).
  - Counts are shared by every call of a wave (`<wave dir>/timeout_counts/`), so the one-rep shard calls of a slow
    combination stop paying it too. Which later reps get skipped then depends on the order the parallel calls run
    in; the rows that do run are unchanged (fork=FALSE restores the RNG state around every call). Counts reset at
    each wave.
  - A skipped call writes no result row; the attempt manifest records it as `skipped_confirmed_timeout`. Those
    combinations therefore have fewer than 50 reps in the results tables (they had timeout rows, with no estimate,
    for those reps before).
- **Options:**
  1. Keep it as implemented. Consequence: wave 1 should come close to the planner's estimate; the step 3d audit
     must report skipped reps per combination so the tables don't silently show fewer than 50 reps.
  2. As implemented, but write a timeout-like row for each skipped call ("Skipped after K timeouts"). Consequence:
     every combination keeps 50 rows; the attempt-manifest and provenance checks must accept a row for a skipped
     attempt (they do not today), so more harness change before the re-freeze.
  3. Change K (larger K keeps more reps of methods that time out only sometimes, at more cost).
  4. Count per call instead of per wave (deterministic, but the one-rep calls never reach K, so InferenceIncidLogRegr
     on cancer keeps paying every timeout).
- **Evidence:** a harness run on cancer / Bernoulli / InferenceIncidLogRegr, Bayesian bootstrap family, 4 reps, 1 s
  limit, K = 2 (2026-11-25): 201 calls, 41 timeouts and 140 skips; 20 combinations stopped at exactly 2 timeouts and 1
  timed out once, with no duplicate keys in the count files.
- **Recommendation (agent):** option 1.
- **Raised:** 2026-11-25, agent (Claude), at the owner's request.
- **Ruling:** option 1, 2026-12-07, owner: keep it as implemented (K = 3, counted across the wave, no row for a
  skipped call).
- **Why:** No reason recorded.
- **Rejected:** option 2 (a timeout-like row per skipped call); option 3 (a different K); option 4 (count per call).
- **Revisit if:** a later regeneration needs every combination at a fixed rep count, or the skipped reps hide a method
  that times out only on some reps.
- **Applied:** the release regeneration at f4eb9cd2 already ran this way (waves 1-2, 2026-11-25 to 2026-12-05); the
  step 3c / 3d checks accounted for the skipped reps.

<a id="DECISION-v1.0.5-TODO-192"></a>
### DECISION-v1.0.5-TODO-192: Calibration publish job: run the gate scripts from the campaign's pinned commit or from `main`?

- **TODO:** [v1.0.5-TODO-192](release_v1_0_5.md) (ticked): **One registry that says, per inference procedure, whether
  it is asymptotic or finite-sample valid.** Section 4 of the plan was left unimplemented.
- **Context:** plan `new_feature_plans/v1_0_5/inference_procedure_regime_registry.md`, section 4 ("Open decision for
  the owner (do not implement without asking)"). The publish job checks out the campaign's pinned commit
  (`calibration-study.yml`, `ref: needs.plan.outputs.sha`), so gate changes reach only campaigns started after they
  land; the campaign running when this was written (`2026-11-09-8c32d060`) kept the strict gate.
- **Options:** (a) keep the pinned commit (reproducibility argues for it); (b) run the analysis scripts from `main`.
- **Agent's note (2026-11-21):** the campaign it was raised for has ended, so the question may now only matter for
  future gate changes during a running campaign.
- **Raised:** 2026-11-10, in the plan.
- **Ruling:** (b), the analysis scripts run from `main`, with one exception: the acceptance list comes from the
  campaign's pinned commit. 2026-11-10, owner: the owner's own v1.0.5-TODO-200 (added 2026-11-10, owner; "the publish
  job runs the analysis scripts from `main` and records both commits"; its entry: "Owner approved all points
  2026-11-10"). Implemented in 168c2e92 (2026-11-10) as the separate `analyze` job of `calibration-study.yml`: on HEAD
  the analysis scripts and registry come from the run's own commit (`ref: ${{ github.sha }}`, `main` at dispatch, so a
  campaign is gated by the rules current at completion; both commits recorded as `SHA=` / `ANALYSIS_SHA=` in
  `campaign.env`), while the merge and the roster use the pinned commit (`needs.plan.outputs.sha`). Exception (owner,
  2026-11-17, workflow comment above `analyze` and learning l-991a46f4): `calibration_study_accepted.csv` is read from
  the campaign's pinned commit, so rows added on `main` apply from the next campaign. The pending entry was written
  from the plan's section 4, which predates TODO-200; it was closed 2026-11-23 (coordinator, owner request to fix
  stale entries).
- **Why:** gate changes should apply to the campaign being analysed (v1.0.5-TODO-200); for the acceptance list
  (2026-11-17), a row added mid-campaign re-levelled its cell at the next wave and withdrew flags the BH screen
  promised never to withdraw (campaign 2026-11-15-e36c7710: 120 flags at wave 5 -> 0 at wave 6 after c28bbb34).
- **Rejected:** (a) keep the pinned commit for the whole analysis.

<a id="DECISION-v1.0.5-TODO-174"></a>
### DECISION-v1.0.5-TODO-174: Apply the prototyped jump guard to the shared C++ `pval_invert_ci_cpp`?

- **TODO:** [v1.0.5-TODO-174](release_v1_0_5.md): **`pval_invert_ci_cpp` returns its Wald seed as a CI endpoint when
  the bisection never moves.**
- **Context:** `pval_invert_ci_cpp` is shared CI-inversion code: every score / Bartlett /
  `invert_test_pval_confidence_interval` CI goes through it. The Stereotype symptom is gone after v1.0.5-TODO-175
  (2026-11-07): CI ends equal to the Wald end bit-for-bit 2/300 -> 0/300 on null reps 1-25.
- **Options:**
  - (a) jump guard: if the bisection collapses onto the initial outer point and |p(a) - p(b0)| > 1e-3, restart the
    outward search from b0, NA after 3 restarts (-> `finalize_inverted_ci`'s Wald fallback with warning). Prototype
    `/tmp/claude-1000/t174/todo174_jump_guard.diff`, verified with `Rcpp::sourceCpp` on the extracted function: a
    smooth p with an isolated dip at the seed gives lower -0.2390 before, -0.7609 after (the true root); identical on
    smooth p. Over 1,576 CI rows (2026-10-28) only the 2 Stereotype rows change. Not run through the full CI suite.
    Cost: up to 60 extra p evaluations per restart. Default-output change: NEWS, canonical CSVs (G4), equivalence note.
  - (b) on an NA midpoint, halve back toward a (up to 20 times) instead of stopping: not prototyped; narrows every CI
    that now ends on an NA midpoint, and must not treat an NA cliff edge (p ~0.35 right before the NA) as a root.
  - (c) leave the shared code as is.
- **Raised:** 2026-10-28, owner; "open: owner decision on applying (a) to the shared C++" since 2026-11-07.
- **Ruling:** (c) leave the shared code alone; owner 2026-11-23. The jump guard an agent applied in 67347569 without
  recorded approval is reverted in 42361aa5.
- **Why:** Owner chose not to change the shared CI-inversion code; the Stereotype symptom is fixed by v1.0.5-TODO-175.
  Owner: "the calibration CI campaign will find if there's still issues and we'll deal with them in a later version."
- **Rejected:** (a) jump guard (reverted in 42361aa5); (b) NA-midpoint halving (not prototyped).
- **Revisit if:** a calibration campaign flags CI endpoints equal to the Wald seed, or inverted-CI miscoverage.

<a id="DECISION-v1.0.5-TODO-189"></a>
### DECISION-v1.0.5-TODO-189: Frailty Weibull score test runs ~1.5 points high under a correct model: fix in 1.0.5 or accept as documented?

- **TODO:** [v1.0.5-TODO-189](release_v1_0_5.md): **`InferenceSurvivalGLMMWeibullFrailtyLoggammaOneLik` (Clayton / loggamma-frailty Weibull) score test runs about 1.5 points high even when the model is correct.**
- **Question:** the score size is 0.063 / 0.061 / 0.067 over three correctly specified cells (pooled 191/3000 = 0.064, about [0.055, 0.073]) while Wald 0.049 and LR 0.045 on the same data. Fix or accept?
- **Options on the table:** not fixable in 1.0.5 without changing what the test is (every valid score-test variant uses the null-restricted nuisance estimates). Options for later: (a) a parametric-bootstrap-calibrated score p-value (the class already has `simulate_under_lik_null` for the LR bootstrap); (b) recommend Wald / LR for this class in the Rd. The default testing type is Wald, so default output is unaffected.
- **Ruling:** accept as documented (the agent's suggestion): a finite-sample property of the score test, not a bug; documented in the class roxygen ("Score test at small n"); the bootstrap-calibrated score p-value is v1.1.0-TODO-166. 2026-11-09, owner (accepted the agent's recommendation).
- **Why:** a finite-sample property of the score test, not a bug; default output (Wald) is unaffected. The calibration accepted-row reason for the score cells can cite this entry.
- **Rejected:** a 1.0.5 code change.
- **Revisit if:** v1.1.0-TODO-166 (bootstrap-calibrated score p-value) lands.

<a id="DECISION-v1.0.5-TODO-185"></a>
### DECISION-v1.0.5-TODO-185: ZIP/ZINB partial-collapse ridge case: fix the score test in 1.0.5 or leave it?

- **TODO:** [v1.0.5-TODO-185](release_v1_0_5.md): **`InferenceCountZeroInflatedNegBin` / `InferenceCountZeroInflatedPoisson` score CIs are not inverted from their tests at `prob_T = 0.2`.**
- **Question:** after fixing the boundary case (true pi = 0: zero-inflated calibration data plus the no-zeros error and resampling fallback), should the partial-collapse case (data have zeros but the zi part still sits on a ridge) also be fixed now?
- **Options on the table:** (a) an eigen-truncated pseudo-inverse of `I_nn` in the score test (gives stable answers, ZINB 0.0504/0.0504); (b) leave it.
- **Ruling:** (b) not done; the eigen-truncated pseudo-inverse score test is deferred to `release_v1_1_0.md` TODO-3a, after the diagnostics-return feature. Date not recorded exactly (within the 2026-11-04..06 resolution), owner.
- **Why:** owner: "rare, numerical error acceptable".
- **Rejected:** the pseudo-inverse score test in 1.0.5.

<a id="DECISION-v1.0.5-TODO-184a"></a>
### DECISION-v1.0.5-TODO-184a: Where is coverage graded in the comprehensive survival rows: at every beta_T or at the null only?

- **TODO:** [v1.0.5-TODO-184](release_v1_0_5.md): **`prob_T = 0.2` cells in the comprehensive and calibration tests**
- **Question:** coverage truths are computed at prob_T 0.5; for estimands that cannot be averaged across subgroups (e.g. a marginal Cox hazard ratio) the target can depend on the allocation ratio, so low coverage at 0.2 may be a truth artefact.
- **Options on the table:** grade coverage at every beta_T; grade it at the null only.
- **Ruling:** coverage is graded at the null only; beta_T = 0.5 rows carry `coverage_truth = NA`. 2026-11-11, owner.
- **Why:** No reason recorded beyond the "Known risk" above (at beta_T = 0 the coverage truth no longer depends on allocation, d05eee79).
- **Rejected:** grading coverage at beta_T = 0.5.

<a id="DECISION-v1.0.5-TODO-184b"></a>
### DECISION-v1.0.5-TODO-184b: Verify the comprehensive prob_T = 0.2 cells from a separate run or from the survival G4 regeneration's rows?

- **TODO:** [v1.0.5-TODO-184](release_v1_0_5.md): **`prob_T = 0.2` cells in the comprehensive and calibration tests**
- **Question:** how to verify the comprehensive 0.2 cells.
- **Options on the table:** a separate verification run; the survival G4 regeneration's own rows.
- **Ruling:** verify from the survival G4 regeneration's own rows (batch-1 rerun `~/edi_regen/regen_survival_b1r_20261111/`, then batches 2-3), not from a separate run. 2026-11-12, owner.
- **Why:** the batch-1 rows already cover Bernoulli, FixediBCRD, FixedBlocking and SPBR at 0.2 for CoxPHRegr, StratCoxPHRegr, LogRank, GehanWilcox and AllSimple*; the aborted 2026-11-11 batch-1 run (`regen_survival_b1_20261111/`) showed exactly 2x rows on those designs, no duplicate ids. At beta_T = 0 the coverage truth no longer depends on allocation (d05eee79), so the "Known risk" is moot there.
- **Rejected:** a separate verification run.

<a id="DECISION-v1.0.5-TODO-184c"></a>
### DECISION-v1.0.5-TODO-184c: Should the randomization bootstrap (BRT) run on sequential designs other than Bernoulli?

- **TODO:** [v1.0.5-TODO-184](release_v1_0_5.md): **`prob_T = 0.2` cells in the comprehensive and calibration tests**
- **Question:** keep BRT on `DesignSeqOneByOne*` designs (the 2026-09-11 `1b2f1c74` choice) or exclude it where the bootstrap itself is not allowed.
- **Options on the table:** keep BRT there; exclude `randomization_bootstrap(_ci)` on `DesignSeqOneByOne` except Bernoulli.
- **Ruling:** "BRT cannot run on designs where bootstrap is illegal"; `inference_class_registry.R` excludes `randomization_bootstrap(_ci)` on `DesignSeqOneByOne` except Bernoulli (reverses `1b2f1c74`). 2026-11-14, owner.
- **Why:** owner: "BRT cannot run on designs where bootstrap is illegal"; the bootstrap is unproven on KK designs.
- **Rejected:** keeping BRT on KK / other sequential designs (the 2026-09-11 choice).

<a id="DECISION-v1.0.5-TODO-183"></a>
### DECISION-v1.0.5-TODO-183: Should designs that cannot honour unequal allocation still take a `prob_T` argument?

- **TODO:** [v1.0.5-TODO-183](release_v1_0_5.md): **`supports_unequal_allocation` registry capability.**
- **Question:** what to do with `prob_T` on even-only designs (Efron, Atkinson, PocockSimon, KK14, KK21, KK21stepwise, BinaryMatch, PairSwitching).
- **Options on the table:** keep the argument (flagged by the registry capability); remove it.
- **Ruling:** remove `prob_T` from those constructors until the design is upgraded; they pass 0.5 to the base class and `get_prob_T()` returns 0.5; the registry entry stays FALSE as a backstop for subclasses. 2026-11-03, owner.
- **Why:** owner: "a design that cannot honour unequal allocation should not take `prob_T` at all, until it is upgraded".
- **Rejected:** keeping `prob_T` on even-only designs.
- **Revisit if:** a design is upgraded to honour unequal allocation.

<a id="DECISION-v1.0.5-TODO-179"></a>
### DECISION-v1.0.5-TODO-179: LogBinomial Wald and frailty `~1` cells oversized at n = 200: accept as honest, or change the LogBinomial Wald at the boundary?

- **TODO:** [v1.0.5-TODO-179](release_v1_0_5.md): **two anti-conservative cells that persist at n = 200, so not small-sample.**
- **Question:** both cells were investigated as honest properties (LogBinomial: MLE on the exp(Xb) = 1 boundary in ~1/3 of reps, Wald size 0.17 there, 0.050 interior, `glm(binomial(log))` identical; frailty `~1`: harness misspecification, BinaryMatch pairs on covariates that `~1` omits, Clayton-copula SE 12% too small, nominal when correctly specified).
- **Options on the table (agent recommendation 2026-11-07):** (1) reword the LogBinomial wald accepted rows as honest; (2) reword the frailty score / wald `~1` rows as honest harness misspecification; (3) optional, for v1.1: make Wald NA at the boundary (with LR suggested) for LogBinomial / RiskDiff, and check the Clayton score information. A principled boundary fix (Wald NA when `n_active_bounds > 0` / any eta >= -1e-6, or fall back to LR) gives size 0.050 on interior reps with ~67% yield, but changes default output.
- **Ruling:** LogBinomial half: make Wald NA at a boundary MLE now (option (3) brought into 1.0.5; R only), with `fit_null`'s strictly feasible last-resort start; the frailty half accepted as documented, rows reworded. 2026-11-09, owner.
- **Why:** No reason recorded beyond the investigation. Effect measured: LogBinomial Wald size over finite reps 0.041 (n = 50) / 0.047 (n = 200), coverage 0.959 / 0.953, Wald NA in 68% / 66% of reps; LR CIs falling back to Wald 526 -> 75 of 1000 at n = 50.
- **Rejected:** accepting the LogBinomial Wald cell as is; `InferenceIncidBinomialIdentityRiskDiff` was not changed (needs its own decision) and LR oversize at boundary MLEs went to v1.1.0-TODO-189.

<a id="DECISION-v1.0.5-TODO-176"></a>
### DECISION-v1.0.5-TODO-176: Stereotype logit `~1`: accept boundary treatment-only fits, or report them non-estimable?

- **TODO:** [v1.0.5-TODO-176](release_v1_0_5.md): **`InferenceOrdinalStereotypeLogitRegr` drops the covariates in most fits.**
- **Question:** with the recommended fix A + B (adjacent-category two-stage start; reduced-information usability check at the loading boundary), what to do for `~1`.
- **Options on the table:** (i) accept boundary fits too (A + B as prototyped); (ii) report non-estimable when the treatment-only fit is at the boundary. Either is a default-output change (most adjusted estimates / SEs; ~half the NAs become estimates; `full_neg_loglik` drops, so LR / score / gradient p move, coordinate with TODO-175); re-measure the class docs' "10-12% covariate drop / 30-38% non-estimable"; ~25% more multistart time (estimated, not measured). B alone must not ship (accepts the spurious cold points). Prototype reps 1-40, before -> A -> A+B: `~.` NA 19 -> 2 -> 0; `~1` NA 22 -> 22 -> 0; 400-rep `~1` Wald 9.3%, sd 0.475 vs SE 0.361.
- **Ruling:** option (ii): a treatment-only fit (`~1`, or every covariate dropped) whose loadings are at the boundary is non-estimable, reason `stereotype_treatment_only_fit_at_loading_boundary`; A + B otherwise as prototyped. 2026-10-31, owner.
- **Why:** No reason recorded. (The prototype's `~1` A+B fits were oversized: 9.3% Wald size, sd 0.475 vs SE 0.361; the 2x4 table is nearly saturated, boundary MLE in 335/400.)
- **Rejected:** (i) accepting boundary `~1` fits.

<a id="DECISION-v1.0.5-TODO-171"></a>
### DECISION-v1.0.5-TODO-171: `InferenceCountKKGLMM`: keep the max(model, Wald) clamp on LR / score / gradient, or drop it?

- **TODO:** [v1.0.5-TODO-171](release_v1_0_5.md): **`InferenceCountKKGLMM` LR p-value equals its Wald p-value exactly on every replicate.**
- **Question:** LR equals Wald by design: the LR is computed and then clamped to `max(p_LR, p_wald)` (`.conservative_kk_onelik_*`). Drop the clamp to match the sibling classes?
- **Options on the table:** keep the clamp (documented); drop it to match siblings `InferenceContinKKGLMM` / `InferenceIncidKKCondLogitGLMM*` (default-output change: LR / score / gradient p-values and CIs get smaller / narrower).
- **Ruling:** drop the max(model, Wald) rule to match the sibling KK GLMM classes; the jackknife-inflated Wald SE is unchanged. 2026-10-28, owner.
- **Why:** consistency with the sibling KK GLMM classes, which have no clamp.
- **Rejected:** keeping the clamp.

<a id="DECISION-v1.0.5-TODO-168"></a>
### DECISION-v1.0.5-TODO-168: `InferenceIncidExtendedRobins` undercovers on matched pairs: change the SE or document?

- **TODO:** [v1.0.5-TODO-168](release_v1_0_5.md): **`InferenceIncidExtendedRobins` wald undercovers on matched pairs.**
- **Question:** null size 0.183 on BinaryMatch n = 200 (paired z 0.07); the agent proposed SE = sqrt(var(d_b) / B) (~+37% SE on pairs; changes wald SE/CI/p on every blocking design).
- **Options on the table:** (a) change the SE (documented default change, regenerate goldens); (b) document the limitation, no code change.
- **Ruling:** (b) document the limitation, no code change. 2026-10-28, owner. Accepted rows relabelled 2026-11-12 to "v1.0.5 TODO-168 (owner ruling 2026-10-28: published estimator, inherent at small blocks)".
- **Why:** checked against the paper (Azriel, Krieger, Kapelner, arXiv:2607.05768, Sec. 2.3.2): the kernel faithfully implements Eq. 12 + Eq. 13; it is the published estimator used outside its range ("conservative only for large samples, i.e. nB sufficiently large"; the paper's simulations find Robins "wildly missized", anti-conservative at nB = 2). The agent's "should divide by n/2" reading is wrong.
- **Rejected:** (a) the var(d_b)/B SE.

<a id="DECISION-v1.0.5-TODO-165"></a>
### DECISION-v1.0.5-TODO-165: KMDiff BCa NA at large B: change the default bootstrap type, fix z0 ties, or accept?

- **TODO:** [v1.0.5-TODO-165](release_v1_0_5.md): **KMDiff BCa bootstrap CIs NA even at large B.**
- **Question:** whether the BCa z0 should handle ties (e.g. mid-rank `mean(boot < est) + 0.5*mean(boot == est)`), whether BCa is a sensible default for a step-function estimand, or accept.
- **Options on the table:** (1) default bootstrap type -> percentile for KMDiff (the original recommendation; changes 1.0.x default output); the same override for the Contin/Prop (KK) QuantileRegr classes (no ties but |z0| ~0.15); (2) mid-rank z0 for every class (fixes AllSimpleWilcox count/ordinal ties but changes BCa for every class with ties; does not help KMDiff); (3) accept.
- **Ruling:** "owner approved all three": percentile default for `InferenceSurvivalKMDiff` and the 6 QuantileRegr classes in `get_bootstrap_dispatch_policy()`, and mid-rank z0 for every class. 2026-10-27, owner.
- **Why:** No reason recorded beyond the evidence: KMDiff BCa NA at B = 151 / 1001 0.543 / 0.015 vs percentile 0 NA with coverage 0.960; BCa without guard 0.954; AllSimpleWilcox count/ordinal 79% / 95% of bootstrap values tied with the estimate.
- **Rejected:** accepting the NA rate.
- Note: the entry says "all three" without listing a third item; the two named changes are (1) the percentile overrides (KMDiff and QuantileRegr) and (2) mid-rank z0.

<a id="DECISION-v1.0.5-TODO-163"></a>
### DECISION-v1.0.5-TODO-163: RMST Wald SE ignores the design: make it design-aware in 1.0.x or keep the independent-arms SE?

- **TODO:** [v1.0.5-TODO-163](release_v1_0_5.md): **RMST Wald/asymptotic CIs slightly too wide; some bootstrap p-values miscalibrated.**
- **Question:** `compute_s_beta_hat_T` uses a per-arm Greenwood-type variance summed across independent arms, ignoring pairing / blocking / balance (SD/RMS SE 0.72 FixedBinaryMatch ... 0.98 iBCRD).
- **Options on the table:** keep the unadjusted SE and document it, accepting the findings in the audit baseline (agent recommendation, except the KK21stepwise Bayesian-bootstrap item, later shown not to be a bug); design-aware variances now.
- **Ruling:** keep the unadjusted (independent-arms) SE in 1.0.x; document that it is conservative under every design other than Bernoulli / BCRD / iBCRD; design-aware variances moved to v1.1.0 (RMST design-aware variance TODO, v1.1.0-TODO-161); accept the findings in the audit baseline. 2026-10-27, owner.
- **Why:** conservative under restricted designs is expected; precedent: the baseline accepts over-coverage for InferenceAllSimpleAverageDiff and KMDiff p-value miscalibration.
- **Rejected:** design-aware variances in 1.0.x.

<a id="DECISION-v1.0.5-TODO-162"></a>
### DECISION-v1.0.5-TODO-162: RMST (suite-wide) jackknife-Wald undercoverage on blocked designs: fix shape and timing?

- **TODO:** [v1.0.5-TODO-162](release_v1_0_5.md): **RMST jackknife-Wald undercovers on blocked designs at beta 0.**
- **Question:** the "block" unit on blocking designs is the stratum (G = 2-4), with z instead of t(G-1): coverage SPBR 0.838, FixedBlocking 0.860 suite-wide. Agent recommendation: fix, do not baseline; owner to choose fix shape and minimum group count.
- **Options on the table:** (a) `df = G - 1` for block/cluster units and refuse when G < 3 (threshold: owner); (b) use the SPBR permuted block (~37 units) as the jackknife unit (changes `get_block_ids()` semantics). Either requires regenerating the SPBR/FixedBlocking jackknife rows and the baseline (G4).
- **Ruling:** deferred to v1.1.0 with fix (b), the SPBR permuted block as the jackknife unit (`release_v1_1_0.md` TODO-162, later v1.0.6-TODO-1); fix (a) not applied; 1.0.5 ships the current behavior, listed under NEWS Known limitations, with the SPBR/FixedBlocking jackknife-Wald rows accepted in the baseline citing this TODO. 2026-10-27, owner.
- **Why:** No reason recorded.
- **Rejected:** fix (a) (t(G-1) df, minimum 3 groups); fixing in 1.0.5.

<a id="DECISION-v1.0.5-TODO-161"></a>
### DECISION-v1.0.5-TODO-161: RMST BCa NA on 13-24% of rows at B = 151: accept, raise the harness B, or change the default type?

- **TODO:** [v1.0.5-TODO-161](release_v1_0_5.md): **RMST BCa bootstrap CIs return NA on 13-24% of rows at B = 151.**
- **Question:** whether the NA rate is just the TODO-101 guard (|z0| noise at B = 151) or RMST-specific.
- **Options on the table:** accept in the audit baseline; raise the harness B for BCa calls (to 501: +~11.6 h, +50% for this class); change the class's default type.
- **Ruling:** accept in the audit baseline (the three keys' `detail` carries the pooled R4B numbers 0.735 / 0.735 / 0.750; 23% / 23% / 21% NA). 2026-10-27, owner.
- **Why:** the investigation found the generic TODO-101 guard, no RMST bug: pure noise around z0 = 0 gives 19.2% NA at B = 151, 0% at B = 501 / 1001; finite rows cover 0.94-0.96. Same mechanism as TODO-129, where the guard and the BCa default were kept.
- **Rejected:** raising the harness B; changing the default type.

<a id="DECISION-v1.0.5-TODO-131a"></a>
### DECISION-v1.0.5-TODO-131a: On a bootstrap-randomization replay, keep `DesignFixedOptimalBlocks`' observed blocks or re-solve on the resample?

- **TODO:** [v1.0.5-TODO-131](release_v1_0_5.md): **Bootstrap-randomization replay drew assignments from the original sample's cached design structure.**
- **Question (G6 #51):** (a) keep the observed blocks (each resampled unit keeps the block id it carried) and redraw within them; (b) re-solve the optimal blocking on the resample. (b) changes the design being replayed and costs a solve per draw.
- **Ruling:** (b) re-solve optimal blocks on each resampled dataset (same solver and settings on the resampled covariates, solve under the replay draw's seed, a failed solve makes that draw NA); overrides the same-day coordinator default (a). 2026-10-23, owner via G6 #51.
- **Why:** No reason recorded. Measured: carried blocks unbalanced 2-5 of 5 per draw before, 0 after; re-solve cost +6 ms (n = 40 K-way), +27-33 ms (greedy, n = 40-200), +1.7 s (n = 12) and +79 s (n = 16) for exact `ompr`.
- **Rejected:** (a) reuse the observed blocks (the coordinator's default).

<a id="DECISION-v1.0.5-TODO-131b"></a>
### DECISION-v1.0.5-TODO-131b: Re-solve cost with `ompr`: keep re-solving for every method, or restrict it?

- **TODO:** [v1.0.5-TODO-131](release_v1_0_5.md): **Bootstrap-randomization replay drew assignments from the original sample's cached design structure.**
- **Question:** the exact `ompr` method costs ~1.7 s per replay draw at n = 12 and ~79 s at n = 16.
- **Options on the table:** G6 #51 follow-up options; (c) keep re-solving everywhere and document the cost.
- **Ruling:** (c): keep re-solving on every replay draw for ALL methods (incl. `ompr`) and document the cost (roxygen "Cost of randomization-bootstrap replay" paragraph recommending `"K-way"`/`"greedy"` or a small B with `ompr`; NEWS replay bullet). No code change. 2026-10-23, owner via G6 #51.
- **Why:** No reason recorded.
- **Rejected:** the other follow-up options (not recorded in the entry).

<a id="DECISION-v1.0.5-TODO-129a"></a>
### DECISION-v1.0.5-TODO-129a: The KK pass-through bootstrap now honours `set_seed()`: accept the seeded-draw change or revert?

- **TODO:** [v1.0.5-TODO-129](release_v1_0_5.md): **Bootstrap CIs come back NA for some seeds on `DesignFixedBinaryMatch` n = 60**
- **Question (G6 #49):** that changes seeded KK bootstrap draws once; unseeded calls are unchanged. Accept (with a NEWS line), or revert and file for v1.1.0?
- **Ruling:** accept; also covers the three further offenders found by the seed sweep (`InferencePropGCompMeanDiff` bootstrap, the calibrated / double / prepivoted bootstrap CIs, the quantile IVWC randomization CI); one NEWS line covers all. 2026-10-22, owner via G6 #49 (G6 #29 / TODO-112 accept-all precedent).
- **Why:** before the fix, a seeded KK bootstrap depended on the caller's global RNG state and advanced it; precedent of the accept-all ruling for documented seeded-draw default changes.
- **Rejected:** revert and defer to v1.1.0.

<a id="DECISION-v1.0.5-TODO-129b"></a>
### DECISION-v1.0.5-TODO-129b: Should estimator-internal randomness honour `set_seed()` and leave the caller's RNG alone?

- **TODO:** [v1.0.5-TODO-129](release_v1_0_5.md): **Bootstrap CIs come back NA for some seeds on `DesignFixedBinaryMatch` n = 60**
- **Question (G6 #50):** two cases: (a) `robust_survreg_with_surv_object()`'s survreg restart jitter (GLMM Weibull frailty OneLik classes, KK21 survival designs); (b) `InferenceSurvivalKKRankRegrIVWC`'s `aftgee::aftsrr(se = "ISMB")` multiplier bootstrap (legacy IVWC, never published).
- **Options on the table:** coordinator default 2026-10-22: (a) jitter from a fixed internal seed with the caller's `.Random.seed` saved and restored; (b) defer to v1.1.0-TODO-72.
- **Ruling:** owner override: (a) jitter seeded from the object seed (`jitter_seed` argument; NULL keeps the fixed constant 20261022 for unseeded fits); (b) `InferenceSurvivalKKRankRegrIVWC` made deterministic in 1.0.5 (v1.1.0-TODO-72 moved back). 2026-10-23, owner via G6 #50.
- **Why:** No reason recorded.
- **Rejected:** the coordinator default (fixed internal seed; defer (b)).

<a id="DECISION-v1.0.5-TODO-128"></a>
### DECISION-v1.0.5-TODO-128: Apply C++ patch 14 (log-/identity-binomial active-set step)?

- **TODO:** [v1.0.5-TODO-128](release_v1_0_5.md): **The covariate-adjusted `InferenceIncidLogBinomial` jackknife depends on the call history.**
- **Question (G6 #46):** patch 14 (active-set projection of the IRLS step plus a convergence test on the undamped increment) moves boundary full-data estimates toward the MLE, and some hard boundary fits / refits would report non-convergence (NA).
- **Options on the table:** apply at G1; do not apply.
- **Ruling:** apply at G1, with a KKT convergence gate folded in (converged only if the projected gradient is small and every held bound has a correct-sign multiplier; interior fits bit-identical) and an R-only boundary-MLE warning in 1.0.5. The user applies and builds it. 2026-10-22, owner via G6 #46.
- **Why:** No reason recorded beyond the evidence (on 28 synthetic boundary sets the unpatched kernel claims convergence on all 28).
- **Rejected:** leaving the boundary stall.

<a id="DECISION-v1.0.5-TODO-126a"></a>
### DECISION-v1.0.5-TODO-126a: Should the harness MC coverage truth stop requesting `rand_pval`?

- **TODO:** [v1.0.5-TODO-126](release_v1_0_5.md): **Generic Bartlett p-value stall for `InferenceSurvivalGLMMWeibullFrailtyLoggammaOneLik` with formula `~.`.**
- **Question (G6 #47):** `comprehensive_tests.R`'s MC coverage truth requests `rand_pval` (r = 201; ~20 min on the `~.` diamonds case) although it uses only `res$estimate`. Request a cheap inference type (e.g. `asymp_pval`) after verifying the estimate is identical, or leave it to v1.1.0 TODO-59? Recommend do now.
- **Ruling:** do now (harness only, agent work; verify identical truths on the TODO-127 classes plus the TODO-126 case). 2026-10-22, owner via G6 #47.
- **Why:** the recommendation: the truth does not depend on the type; asymp is 5-60x faster.
- **Rejected:** deferring to v1.1.0 TODO-59.

<a id="DECISION-v1.0.5-TODO-126b"></a>
### DECISION-v1.0.5-TODO-126b: Native Clayton Weibull LBFGS hits its iteration cap at n = 3000: raise `maxit` / seed the fallback now?

- **TODO:** [v1.0.5-TODO-126](release_v1_0_5.md): **Generic Bartlett p-value stall for `InferenceSurvivalGLMMWeibullFrailtyLoggammaOneLik` with formula `~.`.**
- **Question (G6 #48):** the LBFGS hits its 2000-iteration cap at n = 3000 with ~25 covariates and falls to R BFGS (~6 s per draw). Raise `maxit` or seed the R fallback with the capped iterate? Both change estimates at the tolerance level and need G1. Recommend defer.
- **Ruling:** defer to v1.1.0, `release_v1_1_0.md → TODO-70`. 2026-10-22, owner via G6 #48.
- **Why:** both options change estimates at the tolerance level and need a build (G1).
- **Rejected:** raising `maxit` or seeding the fallback in 1.0.5.

<a id="DECISION-v1.0.5-TODO-124a"></a>
### DECISION-v1.0.5-TODO-124a: Raise `r` in the migration goldens so the rand columns are not NA vs NA?

- **TODO:** [v1.0.5-TODO-124](release_v1_0_5.md): **"Randomization p-value NA vs NA" in the four KK continuous goldens (OLS/robust IVWC and OneLik) -- mostly a fixture quirk, one real IVWC bug.**
- **Question (G6 #13):** raise `r` from 9 to >= 19 (the finite-draw floor is 10) in a few representative migration goldens. Recommend yes, a few representatives.
- **Ruling:** yes, a few representative goldens (agent test work; the box stays checked because it is a follow-up, not a reopening). 2026-10-22, owner via G6 #13.
- **Why:** so the rand columns are not NA vs NA.
- **Rejected:** leaving `r = 9`; raising it in every golden.

<a id="DECISION-v1.0.5-TODO-124b"></a>
### DECISION-v1.0.5-TODO-124b: The unowned bootstrap-CI-NA finding: investigate in 1.0.5 or file for v1.1.0?

- **TODO:** [v1.0.5-TODO-124](release_v1_0_5.md): **"Randomization p-value NA vs NA" in the four KK continuous goldens (OLS/robust IVWC and OneLik) -- mostly a fixture quirk, one real IVWC bug.**
- **Question (G6 #44):** bootstrap CIs came back NA for several seeds on `DesignFixedBinaryMatch` n = 60 for the OneLik classes, robust IVWC and `InferenceContinOLS` ("generic, seed-dependent, not investigated"). (a) Open a 1.0.5 TODO and investigate; (b) file for v1.1.0. Recommend (a).
- **Ruling:** (a); opened as TODO-129. 2026-10-22, owner via G6 #44.
- **Why:** cheap, and it may be a real bootstrap bug (the recommendation).
- **Rejected:** (b) filing for v1.1.0.

<a id="DECISION-v1.0.5-TODO-123"></a>
### DECISION-v1.0.5-TODO-123: Apply patch 08 (Cox descent guard, `maxit` 20 -> 100), and the BRT Cox kernel's literal 20 too?

- **TODO:** [v1.0.5-TODO-123](release_v1_0_5.md): **`optimize_likelihood_newton` reports false non-convergence at the optimum**
- **Question (G6 #16):** apply patch 08; change the BRT Cox kernel's literal 20 as well? Recommend apply, leave BRT.
- **Ruling:** apply 08 in G1; the BRT literal 20 stays (apply order: `cpp_patches_v105/README.md → Owner-approved for G1`). 2026-10-22, owner via G6 #16.
- **Why:** changing the BRT literal alters bootstrap NA rates.
- **Rejected:** changing the BRT Cox kernel's `maxit` literal.

<a id="DECISION-v1.0.5-TODO-120"></a>
### DECISION-v1.0.5-TODO-120: Accept the dep-cens bootstrap default B 1000 -> 501?

- **TODO:** [v1.0.5-TODO-120](release_v1_0_5.md): **One default `B` for the dependent-censoring bootstrap.**
- **Question (G6 #29):** accept the documented default change (NEWS entry exists). Recommend accept.
- **Ruling:** accept (with the other two G6 #29 default changes, TODO-109 and TODO-112). 2026-10-22, owner via G6 #29.
- **Why:** the recommendation; NEWS entries exist.
- **Rejected:** keeping B = 1000.

<a id="DECISION-v1.0.5-TODO-119a"></a>
### DECISION-v1.0.5-TODO-119a: Randomization CIs on exact 0/1 proportions under a logit shift: refuse, or invert differently?

- **TODO:** [v1.0.5-TODO-119](release_v1_0_5.md): **Randomization CIs come back on the wrong scale for proportion, count and ordinal responses.**
- **Question (G6 #10, second half):** exact 0/1 are clamped to +-36 on the logit shift, so p(delta) is flat and the search hits the +-12 boundary or excludes the estimate (ZOIB: [0.875, 12.8] vs estimate 0.58; 2 of 3 seeds hit the boundary). Refuse when any exact 0/1 under a logit shift, or invert differently.
- **Ruling:** refuse exact 0/1 proportions (error class `edi_rand_ci_exact_zero_one_refused`, message names score / gradient / Bartlett-LR, asymptotic and bootstrap CIs), incl. `InferencePropKKQuantileRegrIVWC`. 2026-10-22, owner via G6 #10 (second half).
- **Why:** the logit shift cannot move exact 0/1, so the inverted CI is meaningless; interior data is unaffected.
- **Rejected:** a different inversion.

<a id="DECISION-v1.0.5-TODO-119b"></a>
### DECISION-v1.0.5-TODO-119b: Scale-mismatched randomization CIs: invert on the estimand's own scale now, or keep refusing?

- **TODO:** [v1.0.5-TODO-119](release_v1_0_5.md): **Randomization CIs come back on the wrong scale for proportion, count and ordinal responses.**
- **Question (G6 #10, first half):** invert randomization CIs on the estimand's own scale (new v1.1.0 TODO) or keep refusing. Recommend keep refusing now.
- **Ruling:** keep refusing in 1.0.5; estimand-scale inversion is `release_v1_1_0.md → TODO-65`. 2026-10-22, owner via G6 #10 (accept-all batch).
- **Why:** the recommendation.
- **Rejected:** estimand-scale inversion in 1.0.5.
- **Revisit if:** v1.1.0-TODO-65 lands.

<a id="DECISION-v1.0.5-TODO-119c"></a>
### DECISION-v1.0.5-TODO-119c: Monte Carlo SE of the rand CI: a returned attribute or docs only?

- **TODO:** [v1.0.5-TODO-119](release_v1_0_5.md): **Randomization CIs come back on the wrong scale for proportion, count and ordinal responses.**
- **Question (G6 #41):** recommend docs only now, attribute in v1.1.0.
- **Ruling:** docs only now (the sentence is in; G8); the attribute is `release_v1_1_0.md → TODO-66`. 2026-10-22, owner via G6 #41.
- **Why:** the recommendation.
- **Rejected:** the returned attribute in 1.0.5.

<a id="DECISION-v1.0.5-TODO-118"></a>
### DECISION-v1.0.5-TODO-118: The `std::round` issue in `generate_permutations_blocking_cpp`: patch it or delete the unused kernel?

- **TODO:** [v1.0.5-TODO-118](release_v1_0_5.md): **Null assignment draws for blocked (and similar) designs are generated one draw at a time in R, so adding cores does not help.**
- **Question:** the `std::round` item was first written as C++ patch 13.
- **Options on the table:** apply patch 13; delete the kernel.
- **Ruling:** delete the unused kernel `generate_permutations_blocking_cpp` and `generate_permutations_blocking_internal` (from `generate_permutations.cpp`, `RcppExports.cpp`, `RcppExports.R`, the Rd, the two bare-kernel tests and the profiler entries); patch 13 withdrawn. 2026-10-22, owner.
- **Why:** no R code calls the kernel.
- **Rejected:** patch 13.

<a id="DECISION-v1.0.5-TODO-116a"></a>
### DECISION-v1.0.5-TODO-116a: NegBin follow-ups: jackknife with convergence checks, NB `eps_g` tightening, patch 04 now?

- **TODO:** [v1.0.5-TODO-116](release_v1_0_5.md): **Stubs for unsupported procedures return NA silently and also clear a valid cached SE; separately, the NegBin fit stops short of the MLE.**
- **Question (G6 #40):** (a) enable the NegBin jackknife with per-replicate convergence checks? (b) tighten hurdle/ZAP/`helper_glm_fit` NB `eps_g` like NegBin? Recommend defer both to v1.1.0 (default changes, unvalidated). (c) Apply patch 04 (NegBin `eps_g` default 1e-10, a default change)? Recommend apply with its listed tests in G1.
- **Ruling:** (a)(b) deferred to `release_v1_1_0.md → TODO-67`; (c) apply patch 04 with its listed tests in G1. 2026-10-22, owner via G6 #40. (c) was later reversed: see [DECISION-v1.0.5-TODO-116c](#DECISION-v1.0.5-TODO-116c).
- **Why:** (a)(b) are default changes and unvalidated.
- **Rejected:** (a)(b) in 1.0.5.

<a id="DECISION-v1.0.5-TODO-116b"></a>
### DECISION-v1.0.5-TODO-116b: Path audit: how to count a failed procedure that returns NA without flagging the object?

- **TODO:** [v1.0.5-TODO-116](release_v1_0_5.md): **Stubs for unsupported procedures return NA silently and also clear a valid cached SE; separately, the NegBin fit stops short of the MLE.**
- **Question:** after this TODO a failed procedure returns NA without flagging the object; the harness records that as `status=ok`, so the path audit counted it as estimable.
- **Options on the table:** leave the counting; count a `status=ok` row with a missing or non-finite `result_1`/`result_2` as non-estimable.
- **Ruling:** fix the counting before G4: `classify_nonestimability_rows()` (`path_audits_source.R`) counts such rows as non-estimable; refusals and skips stay in `n`; outputs stamped `PATH_AUDIT_COUNTING_RULE = "2026-10-23"` with an allowlist `counting_rule_change` row. 2026-10-23, owner.
- **Why:** otherwise the path audit counts failed procedures as estimable.
- **Rejected:** keeping the old counting.

<a id="DECISION-v1.0.5-TODO-116c"></a>
### DECISION-v1.0.5-TODO-116c: Keep or withdraw patch 04 (NegBin `eps_g` default 1e-10)?

- **TODO:** [v1.0.5-TODO-116](release_v1_0_5.md): **Stubs for unsupported procedures return NA silently and also clear a valid cached SE; separately, the NegBin fit stops short of the MLE.**
- **Question:** G6 #40 (c) had approved patch 04; the five NegBin tests passed with it in a /tmp build.
- **Ruling:** patch 04 WITHDRAWN (patch files 04 + 04b deleted; `cpp_patches_v105/README.md` note 04); the C++ default stays 1e-6 and the tight tolerance is opt-in per call via `negbin_fit_with_eps_fallback()` (`inference_count_negbin.R:575-583`). 2026-11-04, owner (reverses G6 #40 (c)).
- **Why:** committed `src/fast_negbin_regression.cpp:403-411` (436ca96b, 2026-10-25) measured a 1e-10 `eps_g` default converging 7/40 at n = 20 (15/40 n = 100, 22/40 n = 300) versus 40/40 at 1e-6; the five NegBin tests do not exercise the C++ default, so their passing says nothing about patch 04; patches 04 and 04b were not in the tree.
- **Rejected:** the 1e-10 C++ default.

<a id="DECISION-v1.0.5-TODO-115"></a>
### DECISION-v1.0.5-TODO-115: Hurdle / CondPoisson / CountKKGLMM `max(model p, Wald)` rule: keep or return the model p, and warn?

- **TODO:** [v1.0.5-TODO-115](release_v1_0_5.md): **`InferenceIncidKKCondLogitOneLik` returns NA score and LR tests and CIs, with no warning, when `beta_T` is the only free parameter.** Also governs [v1.0.5-TODO-121](release_v1_0_5.md) (**Silent Wald fallback: score and LR p-values are numerically identical to Wald.**).
- **Question (G6 #11, TODO-115/121):** (a) keep (documented "never anti-conservative"); (b) return the model p. And should a conservative-max Wald return warn? Recommend keep, no warning when a model value was computed.
- **Ruling:** (a) keep the max rule; no warning when a model value was computed (today's behaviour, no code change); the classed warning stays only for the model-unavailable fallback. 2026-10-22, owner via G6 #11.
- **Why:** the recommendation ("never anti-conservative").
- **Rejected:** (b) return the model p; warning on every conservative-max return.
- **Note:** for `InferenceCountKKGLMM` the rule was later dropped ([DECISION-v1.0.5-TODO-171](#DECISION-v1.0.5-TODO-171), 2026-10-28).

<a id="DECISION-v1.0.5-TODO-114"></a>
### DECISION-v1.0.5-TODO-114: Full `get_summary()` coefficient tables for the fast-C++ paths: now or later?

- **TODO:** [v1.0.5-TODO-114](release_v1_0_5.md): **`get_summary()` is broken for most classes.**
- **Question (G6 #9, TODO-114 / v1.1.0 TODO-56):** full coefficient tables for fast-C++ paths with unnamed `b`. Recommend defer.
- **Ruling:** deferred (`release_v1_1_0.md → TODO-56`). 2026-10-22, owner via G6 #9 (recorded in the G6 list only).
- **Why:** the recommendation; the base-class fix already returns and prints a table.
- **Rejected:** full tables in 1.0.5.

<a id="DECISION-v1.0.5-TODO-112"></a>
### DECISION-v1.0.5-TODO-112: Accept the seeded rand p / CI default change (reproducible but different)?

- **TODO:** [v1.0.5-TODO-112](release_v1_0_5.md): **Randomization p-values and CIs ignore both the design seed and `Inference$set_seed()`, and the design-level permutation cache ignores the seed.**
- **Question (G6 #29):** accept the documented default change (NEWS entry exists). Recommend accept.
- **Ruling:** accept (with TODO-109 and TODO-120). 2026-10-22, owner via G6 #29.
- **Why:** the recommendation; NEWS entries exist.
- **Rejected:** keeping the unseeded draws.

<a id="DECISION-v1.0.5-TODO-111"></a>
### DECISION-v1.0.5-TODO-111: Does the representative-subset zero-covariate smoke test close the coverage item?

- **TODO:** [v1.0.5-TODO-111](release_v1_0_5.md): **The KK and frailty survival classes crash when the covariate frame has zero columns.**
- **Question (G6 #34):** accept the representative-subset smoke test (KK/frailty classes x match/KK14, 214 expectations pass) as closing the coverage item, or require every procedure x every matching design? Recommend accept.
- **Ruling:** accept; the smoke test closes the coverage item. 2026-10-22, owner via G6 #34.
- **Why:** the recommendation.
- **Rejected:** every procedure x every matching design.

<a id="DECISION-v1.0.5-TODO-109"></a>
### DECISION-v1.0.5-TODO-109: Accept the all-censored RMST arm = horizon default change (was NA)?

- **TODO:** [v1.0.5-TODO-109](release_v1_0_5.md): **The Turnbull (interval-censored) RMST/median path silently drops exact events, and still uses a separate τ per arm.**
- **Question (G6 #29):** accept the documented default change (NEWS entry exists). Recommend accept.
- **Ruling:** accept (with TODO-112 and TODO-120). 2026-10-22, owner via G6 #29.
- **Why:** the recommendation; NEWS entries exist.
- **Rejected:** keeping NA for an all-censored arm.

<a id="DECISION-v1.0.5-TODO-105"></a>
### DECISION-v1.0.5-TODO-105: Build the `add_block_fixed_effects` opt-in now, or document and defer?

- **TODO:** [v1.0.5-TODO-105](release_v1_0_5.md): **Regression inference on blocking designs adds no block fixed effects, and this is not documented.**
- **Question (G6 #7):** build `add_block_fixed_effects` (default FALSE) now or document only and defer. Recommend defer (docs shipped). It would touch the same 37 classes (plus KK/IVWC/OneLik variants if wanted).
- **Ruling:** defer; filed as `release_v1_1_0.md → TODO-64`; TODO-105 box checked. 2026-10-22, owner via G6 #7.
- **Why:** the recommendation; the docs already shipped.
- **Rejected:** building the opt-in in 1.0.5.

<a id="DECISION-v1.0.5-TODO-103"></a>
### DECISION-v1.0.5-TODO-103: Close the cluster-SE TODO with per-class CR2 tracked in v1.1.0, and accept the Satterthwaite df default change?

- **TODO:** [v1.0.5-TODO-103](release_v1_0_5.md): **Asymptotic SEs ignore clustering on cluster designs.**
- **Question (G6 #8):** close the box with per-class CR2 tracked in v1.1.0 TODO-55; accept the default change to non-integer Satterthwaite df on cluster designs. Recommend yes to both.
- **Ruling:** yes to both: box closed, per-class CR2 tracked as `release_v1_1_0.md → TODO-55`; the documented non-integer Satterthwaite df default change on cluster designs accepted (NEWS line present). 2026-10-22, owner via G6 #8.
- **Why:** the recommendation.
- **Rejected:** keeping the box open for per-class CR2.

<a id="DECISION-v1.0.5-TODO-101"></a>
### DECISION-v1.0.5-TODO-101: BCa small-B policy: document, fall back to percentile, or relax the guard?

- **TODO:** [v1.0.5-TODO-101](release_v1_0_5.md): **Bootstrap CIs silently return `c(NA, NA)` whenever they are wider than 5 outcome units.**
- **Question (G6 #12, from the maintainer brief):** (a) document; (b) percentile fallback; (c) relax the guard (the 5% invalid-interval cap was confirmed 2026-10-21). Recommend (a).
- **Ruling:** (a) document (agent doc work; guard unchanged, no fallback): the "Minimum B for BCa" section of `InferenceNonParamBootstrap` says the guard is deliberate, the interval is `c(NA, NA)` with the warning when it trips, and an NA counts as invalid under the 5% cap. 2026-10-22, owner via G6 #12.
- **Why:** the recommendation.
- **Rejected:** (b) percentile fallback; (c) relaxing the guard.

<a id="DECISION-v1.0.5-TODO-97a"></a>
### DECISION-v1.0.5-TODO-97a: Which component boundary for the shared resampling helpers, and which duplicated helper bodies win?

- **TODO:** [v1.0.5-TODO-97](release_v1_0_5.md): **Inference component dependencies declare packaging, not use.**
- **Question:** the component-boundary option for the cross-called resampling helpers (G6 #18), and decision 1:
  which body wins for the duplicated helpers.
- **Options on the table:** (a) one neutral resampling-support component holding the shared cache/worker and
  cross-cycle helpers (simple dependency DAG, but risks an overly broad mixed-responsibility component); (b) separate
  cache/worker and jackknife-bootstrap support components (narrower, but the extracted methods must have no back-calls
  or state ownership tied to their current providers); (c) keep the existing component names and choose one-way
  ownership for the cross-called helpers (minimal new registry surface, may couple unrelated capabilities). The
  TODO-1 fixture compares each class's effective component list and method-owner bindings, so a helper component changes
  the golden; the owner had to specify grouping/ownership and how the golden is preserved (never weakened or
  regenerated implicitly).
- **Ruling:** Option A, one neutral `ResamplingCore` component, confirmed; decision 1: the `NonparametricBootstrap`
  bodies of `resolve_jackknife_unit`, `jackknife_block_size_gt_one_unsupported` and
  `mark_jackknife_nonestimable_if_block_unsupported` win and the `Jackknife` copies are removed. 2026-10-22, owner via
  G6 #18 ("PARTLY DECIDED 2026-10-22").
- **Why:** every class with `Jackknife` also has `NonparametricBootstrap`; the only body difference was that the
  surviving copy of `jackknife_block_size_gt_one_unsupported` re-raises EDI control conditions (interrupts, timeouts)
  from `get_block_ids()` and swallows only other errors. Removing the copies removes the remaining
  `Jackknife`↔`NonparametricBootstrap` duplicate edges.
- **Rejected:** (b) separate support components; (c) keep names with one-way ownership.

<a id="DECISION-v1.0.5-TODO-97b"></a>
### DECISION-v1.0.5-TODO-97b: Keep or drop the `load_resampling_draw_into_worker()` loader dispatcher?

- **TODO:** [v1.0.5-TODO-97](release_v1_0_5.md): **Inference component dependencies declare packaging, not use.**
- **Question:** G6 #18 decision 2, the loader-injection signature.
- **Options on the table:** (a) keep the dispatcher (it dispatched via `private[[contract$loader]]`, invisible to the
  call-graph checker); (b) drop it and have each call site call its own loader.
- **Ruling:** (b), drop the dispatcher. 2026-10-22, owner via G6 #18.
- **Why:** the dispatch was invisible to the call-graph checker. No further reason recorded.
- **Rejected:** (a).

<a id="DECISION-v1.0.5-TODO-97c"></a>
### DECISION-v1.0.5-TODO-97c: Where does the `create_bootstrap_worker_state()` `NULL` default live?

- **TODO:** [v1.0.5-TODO-97](release_v1_0_5.md): **Inference component dependencies declare packaging, not use.**
- **Question:** G6 #18 decision 3, the hook-default move.
- **Options on the table:** (a) move the `NULL` default from `NonparametricBootstrap` into `ResamplingCore` when that
  component is created (plan TODO-3); (b) leave it in `NonparametricBootstrap`.
- **Ruling:** (a). 2026-10-22, owner via G6 #18. Condition: the overrides (`Wald`, the cached-likelihood base and about
  10 leaf classes) must still win; verify merge order through the method-owner golden, do not assume it.
- **Why:** No reason recorded.
- **Rejected:** (b).

<a id="DECISION-v1.0.5-TODO-97d"></a>
### DECISION-v1.0.5-TODO-97d: When to do the `ResamplingCore` refactor?

- **TODO:** [v1.0.5-TODO-97](release_v1_0_5.md): **Inference component dependencies declare packaging, not use.**
- **Question:** the timing of the `ResamplingCore` refactor itself.
- **Options on the table:** (a) last in 1.0.5 after G4/G5 (recommended); (b) defer to v1.1.0; (c) do it now.
- **Ruling:** (c), do it now, in 1.0.5 ("owner: do it now"; owner instruction). 2026-10-22, owner. G6 #18 then fully
  decided.
- **Why:** No reason recorded.
- **Rejected:** (a) last in 1.0.5, (b) defer to v1.1.0.

<a id="DECISION-v1.0.5-TODO-67a"></a>
### DECISION-v1.0.5-TODO-67a: Recover the KK21 speedup fixture and metric, or approve a replacement protocol?

- **TODO:** [v1.0.5-TODO-67](release_v1_0_5.md): **KK21 Weibull AFT fits converge to the wrong point**
- **Question:** G6 #24: recover the historical fixture/generator, seed, options and metric, or approve a replacement
  (choose its paired-case count/seed schedule, approve/replace mASMD as primary outcome and its numeric acceptance
  rule, decide whether matched fraction/pair count is a required guard and its denominator, and the handling of failed
  or nonestimable paired cases).
- **Options on the table:** (a) recover the historical inputs (a bounded lookup on 2026-10-21 found them not
  recoverable); (b) approve the replacement protocol.
- **Ruling:** (b), approve the replacement: mASMD is the primary outcome, ~200 paired fixed-seed cases, a
  matched-fraction guard, nonestimable cases stay in the denominator. The numeric margin is a runbook proposal the
  owner confirms before the run (G4-C runbook R6). 2026-10-22, owner via G6 #24.
- **Why:** the original seeds/options/metric were not recoverable from the repo, history or scratch.
- **Rejected:** (a).

<a id="DECISION-v1.0.5-TODO-67b"></a>
### DECISION-v1.0.5-TODO-67b: Confirm the R6 matching-quality pass rules?

- **TODO:** [v1.0.5-TODO-67](release_v1_0_5.md): **KK21 Weibull AFT fits converge to the wrong point**
- **Question:** closing audit 2026-10-23 ("NEEDS-DECISION (owner), confirmation only"): G6 #24 approved the protocol
  but left the numeric margin for the owner to confirm before the run. Confirm the proposed pass rules, or name others.
- **Options on the table:** (a) confirm as proposed: the upper 95% bound of the mean paired mASMD delta <= 0.01
  (`--margin 0.01`); the corrected mean matched fraction >= the old mean - 0.02 (`--fraction-guard 0.02`); the
  corrected arm has no more nonestimable cases than the old arm; (b) name other rules. No agent work was left; after the
  answer it is gated: G1 (formal re-run of the native sub-gate test), R6, and regeneration of the affected benchmark
  rows.
- **Ruling:** (a), confirmed as proposed; now owner-approved (runbook R6, G6 #24). 2026-10-23, owner via closing-audit
  decision 3. #24 fully decided.
- **Why:** No reason recorded.
- **Rejected:** (b).

<a id="DECISION-v1.0.5-TODO-62"></a>
### DECISION-v1.0.5-TODO-62: Zhang exact-CI endpoint metric and tolerance, the Fisher/EDI speed target, and which report copy is canonical?

- **TODO:** [v1.0.5-TODO-62](release_v1_0_5.md): **Benchmark harness: R6 construction inside the timed region misreads
  sub-10 ms rows**
- **Question:** G6 #21: the Zhang exact-CI endpoint error metric and numeric tolerance. G6 #39: (i) the owner-approved
  procedure-speed target (Fisher/EDI >= 1) measured 0.149-0.208x in every run: restate/defer or optimize the Zhang CI?
  (ii) the two Markdown report copies disagree (BinaryMatch row, Oct 14 sections, OLS-kernel text): which is canonical?
- **Options on the table:** #21: (b) <= 0.01 max abs log-bound difference, which admits both observed cases (0.0044 and
  0.0064), or another metric/bound; #39 (i) restate/defer vs optimize; (ii) regenerate both copies from the harness in
  the G2 run vs pick one copy.
- **Ruling:** #21 (b) <= 0.01 max abs log-bound difference; #39 (i) restate/defer (`release_v1_1_0.md → TODO-68`);
  (ii) regenerate both Markdown copies from the harness in the G2 run. 2026-10-22, owner via G6 #21 and #39 (the
  accept-all batch: each recommendation).
- **Why:** the recommendation's reason: <= 0.01 admits both observed cases 0.0044 and 0.0064. No further reason
  recorded.
- **Rejected:** optimizing the Zhang CI for 1.0.5; picking one report copy by hand.

<a id="DECISION-v1.0.5-TODO-61"></a>
### DECISION-v1.0.5-TODO-61: Confirm the shipped `match_objective = "distance"` default?

- **TODO:** [v1.0.5-TODO-61](release_v1_0_5.md): **Binary matching hands `nonbimatch` squared distances with a
  `double.xmax` diagonal**
- **Question:** G6 #42: explicitly confirm the shipped default `match_objective = "distance"` (unsquared; changes ~22%
  of matched pairs vs 1.0.x), which was accepted only implicitly.
- **Options on the table:** confirm, or restore the squared objective as the default.
- **Ruling:** confirmed: `match_objective = "distance"` stays the shipped default. 2026-10-22, owner via G6 #42.
- **Why:** No reason recorded (the recommendation was "confirm").
- **Rejected:** a squared-distance default.

<a id="DECISION-v1.0.5-TODO-60"></a>
### DECISION-v1.0.5-TODO-60: Accept the changed fixed-seed Pocock-Simon sequence with missing covariates, or restore 1.0.2's stream?

- **TODO:** [v1.0.5-TODO-60](release_v1_0_5.md): **Pocock–Simon: O(t) work per arrival (O(n²) per trial)**
- **Question:** the G3 parity check fails one must-match case, `SeqPocockSimon_late_level_and_NA:assign` (8 of 24
  entries differ). Root cause: in 1.0.2 every arrival rebuilt the model matrix, and with a missing covariate that runs
  `missRanger` imputation, which draws from R's RNG; 1.0.5 defers the rebuild (`pocock_simon_per_arrival_rebuild.md`
  TODO-3), so the RNG stream differs. Fixtures without missing covariates match exactly.
- **Options on the table:** (a) accept as an intended change: mark the case EXPECTED-DIFFER in the parity script and add
  a NEWS note that fixed-seed Pocock-Simon sequences change when covariates have missing values; (b) restore 1.0.2's
  stream.
- **Ruling:** (a), accept as an intended change. 2026-11-10, owner.
- **Why:** No reason recorded.
- **Rejected:** (b).

<a id="DECISION-v1.0.5-TODO-59"></a>
### DECISION-v1.0.5-TODO-59: What numeric quiet-host cutoff does G2 use?

- **TODO:** [v1.0.5-TODO-59](release_v1_0_5.md): **Design construction overhead: `packageVersion()` disk read and
  eager covariate ingestion**
- **Question:** G6 #43 (optional): the numeric quiet-host cutoff for G2 ("the maintainer must choose a numeric cutoff
  only if one is required").
- **Options on the table:** the recommended 1-minute load average < 1.0 with nothing else running, or another cutoff /
  none.
- **Ruling:** 1-minute load average < 1.0 with nothing else running. 2026-10-22, owner via G6 #43.
- **Why:** No reason recorded.

<a id="DECISION-v1.0.5-TODO-58a"></a>
### DECISION-v1.0.5-TODO-58a: Keep the >= 1x-vs-`boot` bootstrap speed target, or restate it?

- **TODO:** [v1.0.5-TODO-58](release_v1_0_5.md): **Nonparametric bootstrap worker: per-draw data.frame subsetting,
  model-matrix rebuild and R-level rank check**
- **Question:** G6 #38: the >= 1x-vs-`boot` target is almost certainly unmet (full-size diagnostic OLS 0.137x,
  logistic 1.030x, Cox 0.392x; "no safe R-only optimization").
- **Options on the table:** (a) restate the target as workload-specific, move speed acceptance to v1.1.0 and close on G3
  parity; (b) keep >= 1x and authorize more optimization (overlaps TODO-57 plan TODO-7). Recommended (a).
- **Ruling:** (a): the target is restated as workload-specific; speed acceptance moves to `release_v1_1_0.md → TODO-68`;
  the TODO closes on G3 parity (plus the G2 original-B run recorded with provenance). 2026-10-22, owner via G6 #38.
- **Why:** No reason recorded beyond the measured shortfall.
- **Rejected:** (b).

<a id="DECISION-v1.0.5-TODO-58b"></a>
### DECISION-v1.0.5-TODO-58b: Accept the Cox bootstrap parity drift under the D2 rule, or require 1e-10?

- **TODO:** [v1.0.5-TODO-58](release_v1_0_5.md): **Nonparametric bootstrap worker: per-draw data.frame subsetting,
  model-matrix rebuild and R-level rank check**
- **Question:** G3 parity, 2026-11-10: OLS and logistic pass; Cox fails the 1e-10 tolerance: 108 of 500 draws differ by
  > 1e-10, max 2.1e-8 (relative 4.5e-8), median 1.3e-11, distribution SD changes by 8e-11. This is fit-convergence-level
  drift (1.0.5 changed the Cox Newton path, e.g. patch 08), not a behavior change.
- **Options on the table:** (a) accept under the D2 numerical-equivalence rule (a Cox coefficient tolerance of ~1e-7);
  (b) require 1e-10.
- **Ruling:** (a), accept the Cox drift under the D2 numerical-equivalence rule (max 2.1e-8, relative 4.5e-8); G3 for
  TODO-58 is met. 2026-11-10, owner.
- **Why:** the drift is fit-convergence-level, not a behavior change (agent's reading); no owner reason recorded.
- **Rejected:** (b).

<a id="DECISION-v1.0.5-TODO-57"></a>
### DECISION-v1.0.5-TODO-57: Keep all Bayesian-bootstrap performance work in 1.0.5, or ship the R slices and move the rest?

- **TODO:** [v1.0.5-TODO-57](release_v1_0_5.md): **Bayesian bootstrap performance: parallel scaling and native weighted
  refits**
- **Question:** G6 #37.
- **Options on the table:** (a) keep all of it in 1.0.5 (R slices plan TODO-1/2/3/7, TODO-11 item 7 audit, native
  weighted Cox/Weibull refits, fork/mirai validation runs); (b) ship the R slices already done and move plan
  TODO-2/3/5/6 (native)/7/8/9 to v1.1.0. Recommended (b): large, needs a build and owner-authorized fork runs.
- **Ruling:** (b). Plan TODO-2/3/5/6 (native weighted Cox/Weibull)/7/8/9 and the TODO-11 item 7 audit moved to
  `release_v1_1_0.md → TODO-63`. Plan TODO-1 (the harness) was not named and stays with TODO-57; only its
  owner-authorized baseline run is left (G2). 2026-10-22, owner via G6 #37.
- **Why:** the recommendation's reason: the work is large and needs a build and owner-authorized fork runs.
- **Rejected:** (a).

<a id="DECISION-v1.0.5-TODO-56"></a>
### DECISION-v1.0.5-TODO-56: Confirm the exact 16 target IDs and argv for the one safe regeneration slice?

- **TODO:** [v1.0.5-TODO-56](release_v1_0_5.md): **`InferenceIncidModifiedPoisson`'s non-robust SE was severely
  over-conservative**
- **Question:** G6 #5: confirm the exact 16 target IDs and argv for the one safe slice (preserve the 152-row partial run;
  do not merge or restart the broad run).
- **Options on the table:** confirm as listed in the entry (recommended), or change the target list.
- **Ruling:** confirmed as listed; G7 may run that slice with a receipt; the 152-row partial run stays untouched.
  2026-10-22, owner via G6 #5.
- **Why:** No reason recorded.

<a id="DECISION-v1.0.5-TODO-55"></a>
### DECISION-v1.0.5-TODO-55: Which estimand does the proportion mean-diff coverage truth use, zero-noise conditional or noisy marginal?

- **TODO:** [v1.0.5-TODO-55](release_v1_0_5.md): **Proportion mean-diff closed-form coverage truth is stale relative
  to the 2026-09-15 DGP fix**
- **Question:** the DGP adds `N(0, 0.1)` noise inside the logit transform, while the corrected closed form omits that
  noise and is the zero-noise conditional contrast; its exact noisy marginal-mean contrast may differ. A maintainer had
  to confirm which estimand the coverage truth uses.
- **Options on the table:** (a) the zero-noise closed form (conditional contrast); (b) the noisy marginal contrast
  `E[p_t(eps)] - E[p_c(eps)]`.
- **Ruling:** (b), noisy marginal truth. 2026-10-21, owner.
- **Why:** the DGP adds the `N(0, SD_NOISE)` logit noise in both arms and the estimator is a difference of observed
  proportion means, so coverage truth is the noisy marginal contrast. (It differs from the zero-noise closed form by at
  most ~3e-4 at `SD_NOISE = 0.1`.)
- **Rejected:** (a).

<a id="DECISION-v1.0.5-TODO-53"></a>
### DECISION-v1.0.5-TODO-53: Accept the approximate `condition_on_ws_for_rand_tests = TRUE` default for KK21stepwise randomization p-values?

- **TODO:** [v1.0.5-TODO-53](release_v1_0_5.md): **Randomization p-values are conservative at the null under
  `DesignSeqOneByOneKK21stepwise` (incidence)**
- **Question:** the remaining release blocker was the owner's decision on the approximate default (redraw approximation)
  versus exact replay (`FALSE`).
- **Options on the table:** (a) keep the approximate default `TRUE`; (b) switch to exact replay.
- **Ruling:** (a), approximate default accepted. 2026-10-20, owner.
- **Why (evidence recorded with the ruling):** paired null simulation, recompiled install (EDI 1.0.3 string):
  `DesignSeqOneByOneKK21stepwise`, incidence, n = 148, one covariate, outcome depends on the covariate with no treatment
  effect, r = 151, 200 experiments, same data/observed design/draw seed in both arms, mean-difference statistic computed
  directly from `draw_ws_according_to_design()` draws (inclusive tails). `TRUE` (default): reject@0.05 0.030, @0.10
  0.085, mean p 0.550, median 0.579. `FALSE` (exact replay): 0.030, 0.090, 0.542, 0.556. Mid-p is near uniform in both
  (KS p = 0.17/0.25). Paired p-values correlate 0.986 (mean diff -0.008, SD 0.048); mean SD of the reference draws
  0.0797 vs 0.0792 (ratio 0.999); ties about 4% of each reference distribution. The residual inclusive-tail conservatism
  is the documented discreteness effect, not the redraw approximation. Caveat (verified 2026-10-20 on the same 200
  experiments): the original 60-null result (median p 0.71) came from the Zhang exact combined test, not these draws: the
  public-API p-value had reject@0.05 0.010, @0.10 0.020, mean 0.723, median 0.816 (correlation with the draw-based
  p-values 0.70), versus 0.030/0.085/0.550/0.579 for the draws. Before TODO-99, `compute_rand_two_sided_pval()` returned
  it for matched/Bernoulli incidence designs (`should_use_zhang_incidence_randomization()`), so
  `condition_on_ws_for_rand_tests` could not affect that p-value [(audit 2026-11-04): the Zhang dispatch was removed
  2026-10-20, `inference_all_abstract_rand.R:330-334`; Zhang is now explicit only (`type = "Zhang"`), so the default
  draw-based p-value is affected by `condition_on_ws_for_rand_tests`]. Single configuration only (one covariate, one
  statistic, incidence); the 95% interval on a 0.05 rejection rate at 200 reps is about +/-0.03.
- **Rejected:** (b).

<a id="DECISION-v1.0.5-TODO-52"></a>
### DECISION-v1.0.5-TODO-52: Recover the orphan low-coverage findings' provenance, run a replacement study, or close?

- **TODO:** [v1.0.5-TODO-52](release_v1_0_5.md): **six audited findings show real but heterogeneous historical flags
  (`pval_miscalibration`, `low_coverage`, or `biased_estimate`)**
- **Question:** G6 #25: provenance recovery or approval of a replacement targeted study.
- **Options on the table:** (a) close the investigation and let the G4 audit decide; (b) recover the historical cells'
  inputs; (c) approve a replacement targeted study / calibration criterion.
- **Ruling:** (a), close; the post-G4 audit of the regenerated CSVs re-checks coverage, p-value calibration and bias for
  these classes under current code, and any class still flagged gets its own focused TODO. The two unchecked sub-items
  (historical-cell recovery / replacement study; owner-approved calibration criterion for the pilots) are superseded and
  not required for 1.0.5. 2026-10-22, owner via G6 #25.
- **Why:** the flagged historical cells cannot be replayed, and no common mechanism was found.
- **Rejected:** (b), (c).

<a id="DECISION-v1.0.5-TODO-33"></a>
### DECISION-v1.0.5-TODO-33: Accept the synthetic trigger/replay evidence, or run a real-data search and coverage study?

- **TODO:** [v1.0.5-TODO-33](release_v1_0_5.md): **Randomization-CI high-precision refinement ignores `lower`**
- **Question:** G6 #23.
- **Options on the table:** (a) accept the synthetic trigger/replay evidence and close; (b) approve a larger real-data
  trigger search and coverage study on an idle host.
- **Ruling:** (a), accept and close. 2026-10-22, owner via G6 #23.
- **Why:** the fix (the direction branch in `high_precision_confirm_and_refine_ci_bound()`) is exercised in both
  directions by the forced-trigger public-API regression and the analytic crossing fixture (30 assertions), plus the
  shared-cache contract test (37); the 500-replication OLS coverage check (92.2% at nominal 90%) and roughly 255
  real-data CI calls on `mtcars`, `airquality` and `trees` showed no errors. The natural trigger is rare and a search
  would rerun the same code.
- **Rejected:** (b), the real-data trigger search and the larger idle-host coverage study.

<a id="DECISION-v1.0.5-TODO-31a"></a>
### DECISION-v1.0.5-TODO-31a: What is the 1.0.5 acceptance criterion for the shipped 20-node GLMM quadrature?

- **TODO:** [v1.0.5-TODO-31](release_v1_0_5.md): **Random-effect variance collapse in GLMM/CLMM fits**
- **Question:** the 1e-4 exact-NLL rule at 20 fixed nodes measures quadrature error, not optimizer quality, so it cannot
  gate the shipped setting.
- **Options on the table:** the "cheap option for 1.0.5" (option (1)): accept the 20-node setting by agreement with the
  320-node optimum at the measured level and document the limitation; or a tight tolerance / adaptive quadrature now.
- **Ruling:** the cheap option (1): the 20-node (shipped) acceptance is agreement with the 320-node optimum, not the
  1e-4 exact-NLL rule, which stays as the optimizer-correctness gate at 320 nodes. Numeric bound confirmed:
  |coefficient diff| <= 0.75 SE and |log sigma diff| <= 0.10 on the ten fixtures (seeds 41001:41010), plus documentation
  of the limitation. 2026-10-21, owner ("do (1) and revisit after todo153").
- **Why:** measured baseline 2026-10-21 (installed EDI 1.0.3, Poisson GLMM, seeds 41001:41010): 20-node vs 320-node
  optimum max |intercept diff| 0.67 SE, max |slope diff| 0.62 SE, max |log sigma diff| 0.084; 40 nodes is no better; a
  tight tolerance therefore cannot gate the shipped setting. Real accuracy is deferred to adaptive quadrature.
- **Revisit if:** after `performance_profiling_and_upgrades.md → TODO-153` (adaptive quadrature, v1.2.0) lands.

<a id="DECISION-v1.0.5-TODO-31b"></a>
### DECISION-v1.0.5-TODO-31b: Cloglog CLMM residual: accept the diagnosis, how to map the link name, and the 1.0.5 scope for the false `converged = TRUE`?

- **TODO:** [v1.0.5-TODO-31](release_v1_0_5.md): **Random-effect variance collapse in GLMM/CLMM fits**
- **Question:** G6 #45 (plan `../bug_fix_plans/v1_0_5/clmm_sigma_collapse_false_convergence.md`).
- **Options on the table:** (i) accept that the golden cloglog `log_sigma = -5` is the correct MLE and that
  `ordinal::clmm`'s cloglog/loglog link names are swapped (closing the residual as a reference error), and file an
  upstream report? (ii) EDI's own `ordinal::clmm` cloglog calls (BB weighted refit, `use_rcpp = FALSE`): (a)
  runtime-probed name mapping (R-only); (b) hard-code `"loglog"`; (c) refuse cloglog there until a native weighted
  kernel exists. (iii) 1.0.5 scope for the false `converged = TRUE`: (a) R-only `clmm_eps_g = 1e-12` plus gradient
  acceptance <= 1e-4 with one Newton retry (~3x CLMM fit cost; estimates move up to ~6e-3, median ~2e-4; G4 rows for all
  four KKCLMM classes); (b) (a) plus porting `fast_ordinal_glmm.cpp`'s polish/projected-gradient (KKT) convergence into
  `fast_ordinal_clmm.cpp` in G1; (c) defer to v1.1.0 and document. Recommended yes/yes, (a), (a).
- **Ruling:** (i) accept the diagnosis; the cloglog residual is a reference error; the upstream report is drafted at
  `../bug_fix_plans/v1_0_5/upstream_ordinal_clmm_link_swap_report.md` and the owner sends it. (ii)(a) runtime-probed
  link-name mapping. (iii)(a) R-only plan TODO-3 + TODO-4, accepting the fit cost; C++ TODO-5 is not in 1.0.5 scope
  (v1.1.0, or G1 only if that build happens anyway). 2026-10-22, owner via G6 #45.
- **Why:** No reason recorded beyond the recommendation.
- **Rejected:** (ii)(b), (ii)(c); (iii)(b) unless the G1 build happens anyway, (iii)(c).

<a id="DECISION-v1.0.5-TODO-23a"></a>
### DECISION-v1.0.5-TODO-23a: What are the RMST coverage-calibration acceptance criteria?

- **TODO:** [v1.0.5-TODO-23](release_v1_0_5.md): **`InferenceSurvivalRestrictedMeanDiff` computes RMST to a different
  truncation horizon τ per treatment arm**
- **Question:** the acceptance criteria for the TODO-5 coverage calibration: denominator, invalid-interval cap,
  replicates.
- **Ruling (2026-10-21, owner):**
  - **Denominator:** accept on the **all-attempts** denominator. Every attempted replicate counts; an invalid,
    non-finite or missing interval counts as noncoverage (the BCa diagnostic is 33/35 = 94% finite-only but 33/120 =
    27.5% all-attempts, the gap being almost entirely invalid intervals). The generic `SimulationFrameworkReport`
    finite-only rate (invalid excluded) is not acceptance evidence for this item.
  - **Invalid fraction:** report the invalid count per method family and cap it separately: a family fails if more than
    5% of attempts yield an invalid interval (5% cap confirmed by the owner 2026-10-21: "keep 5%, conventional and
    strict").
  - **Precision / replicates:** target a 95% binomial half-width of about 2 points at coverage 0.95, i.e. at least 457
    attempted replicates per method family (120 replicates gives only about +/-4 points). A family passes when its exact
    binomial interval for all-attempts coverage contains 0.95.
- **Why:** for the cap, the owner's words: "conventional and strict". The finite-only rate hides invalid intervals.
- **Rejected:** the finite-only denominator; a looser invalid cap.

<a id="DECISION-v1.0.5-TODO-23b"></a>
### DECISION-v1.0.5-TODO-23b: Go-ahead for the RMST calibration, its target operations, and the targeted-compile criterion?

- **TODO:** [v1.0.5-TODO-23](release_v1_0_5.md): **`InferenceSurvivalRestrictedMeanDiff` computes RMST to a different
  truncation horizon τ per treatment arm**
- **Question:** G6 #22: go-ahead for the coverage-calibration simulation (criteria already set). G6 #36: (i) is the
  affected-method target the audit's 16 low-coverage operations or all 18 source/raw candidate CI operations, and which
  run/grid/attempt statuses define the anti-join? (ii) waive linked-plan TODO-3's targeted-compile criterion in favour of
  CI run 38808821543 plus the G1 build?
- **Options on the table:** #22 go / no-go; #36 (i) 16 operations, or all 18 reconciled against a fresh current-source
  run (recommended), not the merged historical union; (ii) waive (recommended) or keep.
- **Ruling:** go ahead after G1 (at least 457 attempts per family, all-attempts coverage, at most 5% invalid); (i) all 18
  source/raw CI operations, reconciled against a fresh current-source run; (ii) waived. Procedure: G4-C runbook R4.
  2026-10-22, owner via G6 #22 and #36.
- **Why:** No reason recorded beyond the recommendations.
- **Rejected:** the 16-operation target; the merged historical union; keeping the targeted-compile criterion.

<a id="DECISION-v1.0.5-TODO-18a"></a>
### DECISION-v1.0.5-TODO-18a: Calibrate the 9 named smoothed-bootstrap cells or all 16 supported cells, and drop the historical reproduction?

- **TODO:** [v1.0.5-TODO-18](release_v1_0_5.md): **`smoothed` randomization-bootstrap p-value adds unclamped continuous
  noise to binary/ordinal responses**
- **Question:** G6 #35.
- **Options on the table:** (a) only the 9 cells the plan names; (b) all 16 source-supported cells (4,500 vs 8,000
  estimable outer cases at B = 101); and drop plan TODO-3 (historical reproduction; inputs are gone)? Recommended (a) and
  drop.
- **Ruling:** (a) the 9 named cells; plan TODO-3 dropped. Acceptance follows the #20 rule (Clopper-Pearson 95% per
  variant x cell, at least 500 finite p-values, B = 101, paired percentile/smoothed); procedure G4-C runbook R3; the plan
  TODO-1/2 investigation comes first. 2026-10-22, owner via G6 #35 (with #20).
- **Why:** the historical inputs are gone. No further reason recorded.
- **Rejected:** (b).

<a id="DECISION-v1.0.5-TODO-18b"></a>
### DECISION-v1.0.5-TODO-18b: On a bootstrap-randomization replay, does `DesignFixedOptimalBlocks` reuse its blocks or re-solve them?

- **TODO:** [v1.0.5-TODO-18](release_v1_0_5.md): **`smoothed` randomization-bootstrap p-value adds unclamped continuous
  noise to binary/ordinal responses** (G6 #51, shared with TODO-131)
- **Question:** `DesignFixedOptimalBlocks` replays with its cached `private$block_ids`, which index the ORIGINAL rows, on
  an iid resample (no `m_vec_b`); the redrawn `w` is balanced within stale position-blocks. Should replay re-solve the
  blocks or reuse them?
- **Options on the table:** (a) keep the observed blocks (each resampled unit keeps the block id it carried) and redraw
  within them; (b) re-solve the optimal blocking on the resample; (b) changes the design being replayed and costs a solve
  per draw.
- **Ruling:** (b), re-solve the optimal blocks on each resampled dataset; overrides the same-day coordinator default
  (a) ("DECIDED-by-default 2026-10-23 ... reuse, do not re-solve", struck out). Done in TODO-131: same solver and
  settings on the resampled covariates, solve under the replay draw's seed, a failed solve makes that draw `NA`.
  2026-10-23, owner via G6 #51. Follow-up owner choice the same day (ompr cost): (c) keep re-solving everywhere,
  documented (re-solve for every method incl. `ompr`, ~1.7 s/draw at n = 12 and ~79 s/draw at n = 16; documented in the
  `DesignFixedOptimalBlocks` @details and the NEWS replay bullet; no code change).
- **Why:** No reason recorded.
- **Rejected:** (a) reuse.

<a id="DECISION-v1.0.5-TODO-18c"></a>
### DECISION-v1.0.5-TODO-18c: Is the TODO-18 acceptance rule per cell or simultaneous?

- **TODO:** [v1.0.5-TODO-18](release_v1_0_5.md): **`smoothed` randomization-bootstrap p-value adds unclamped continuous
  noise to binary/ordinal responses**
- **Question:** the #20 rule read per cell with no multiplicity correction; amend it for TODO-18?
- **Ruling:** amended: the TODO-18 acceptance rule is simultaneous, Holm across the 18 cell x variant tests (see runbook
  R3), replacing the per-cell no-multiplicity reading of #20 for this TODO only; TODO-16 (R1) keeps #20 as decided.
  2026-10-28, owner.
- **Why:** No reason recorded.
- **Rejected:** the per-cell no-multiplicity reading for TODO-18.

<a id="DECISION-v1.0.5-TODO-18d"></a>
### DECISION-v1.0.5-TODO-18d: R3 cells C2 and N5 fail for both bootstrap variants: accept as a limitation, or fix in 1.0.5?

- **TODO:** [v1.0.5-TODO-18](release_v1_0_5.md): **`smoothed` randomization-bootstrap p-value adds unclamped continuous
  noise to binary/ordinal responses**
- **Question:** R3 ran: N3/N6/N7 pass, N4 passes on its 2,000-rep rerun, N5 fails marginally, C2 fails at 13.4-14.2% (a
  high p/n limitation). Open: the owner decision on C2/N5.
- **Options on the table:** option A, accept C2 and N5 as a documented limitation (move the fix on); others not recorded.
- **Ruling:** option A: C2 and N5 are accepted as a documented limitation; the fix moves to `release_v1_0_7.md` TODO-15.
  2026-11-12, owner.
- **Why:** TODO-18's question (does smoothing break calibration?) is answered no: in every cell smoothed and percentile
  reject at the same rate. C2/N5 fail equally for both variants, from the unstudentized bootstrap at high p / n
  (diamonds `~.`, 24 columns at n = 148).

<a id="DECISION-v1.0.5-TODO-17"></a>
### DECISION-v1.0.5-TODO-17: Fix the Wilcoxon resampling p-value collapse in 1.0.5, or defer the Wilcoxon-specific remedy?

- **TODO:** [v1.0.5-TODO-17](release_v1_0_5.md): **`InferenceAllSimpleWilcox` resampling-family p-values collapse to
  exactly 1**
- **Question:** a maintainer decision on the Wilcoxon-specific remedy or an explicit deferral. If proceeding: require
  nondegenerate-estimand parity, conditional size calibration for HL-zero ties, and a permanent tied p-value/CI
  regression before post-fix comprehensive regeneration; no generic mid-p change.
- **Options on the table:** (a) proceed with a Wilcoxon-specific remedy in 1.0.5 under those conditions; (b) defer.
- **Ruling:** (b), defer the Wilcoxon-specific remedy. Keep the deterministic inclusive-tail method and document the
  conservatism (roxygen on `InferenceAllSimpleWilcox`); no generic mid-p change. TODO-3..7 of the linked plan stay open
  until a candidate passes the conditional-size gate. The item is closed for 1.0.5 as deferred
  (`release_v1_5_0.md → TODO-1`; wording corrected 2026-10-22, it previously said "stays unchecked"); the resampling CI
  undercoverage (~48-57%) from the same mechanism is also deferred and documented, not fixed. 2026-10-21, owner (the
  TODO header also records "CLOSED 2026-10-21 by owner decision: deferred").
- **Why:** No reason recorded.
- **Rejected:** (a); any generic mid-p change.

<a id="DECISION-v1.0.5-TODO-16"></a>
### DECISION-v1.0.5-TODO-16: What is the Type-I acceptance rule for the ordinal / smoothed-bootstrap calibrations?

- **TODO:** [v1.0.5-TODO-16](release_v1_0_5.md): **Ordinal cumulative-link parametric-bootstrap inference — two distinct
  bugs found investigating `InferenceOrdinalCloglogRegr`'s 60% Type-I error**
- **Question:** G6 #20 (TODO-16/18): the acceptance rule and denominator (cells, DGP, per-cell vs simultaneous,
  confidence level, >= 500 estimable cases per stratum). The entry listed the owner choices: approve the true-null
  DGP/dataset and whether `~1` and `~.` are separate strata; select outer replicate target, inner LR-bootstrap B,
  interval confidence level, treatment of failures in any acceptance denominator, and per-method/cell interval vs a
  simultaneous/multiplicity-adjusted criterion.
- **Ruling:** a Clopper-Pearson 95% interval per method and stratum; 500 outer datasets per stratum; a finite-p
  denominator with attempted/nonestimable counts shown; `~1` and `~.` are separate strata. Procedure for the Cloglog
  direct-LR / LR-bootstrap / Bartlett null: G4-C runbook R1. 2026-10-22, owner via G6 #20. (For TODO-18 only, amended
  2026-10-28 to a simultaneous Holm rule: DECISION-v1.0.5-TODO-18c.)
- **Why:** No reason recorded. (Planning half-widths at p = 0.05: about 1.9 points at 500 outer datasets, 1.35 at
  1,000, 0.96 at 2,000.)
- **Rejected:** a simultaneous / multiplicity-adjusted criterion (for TODO-16).

<a id="DECISION-v1.0.5-TODO-14"></a>
### DECISION-v1.0.5-TODO-14: How does the 8,640-key gate treat the FixedBinaryMatch `~1` x `pte_example` keys that cannot run?

- **TODO:** [v1.0.5-TODO-14](release_v1_0_5.md): **`InferenceSurvivalGLMMWeibullFrailtyLoggammaIVWC` randomization
  distribution all-NA in production**
- **Question:** G6 #33: the 8,640-key gate rejects any skip "unless independently approved before the run", but the
  FixedBinaryMatch `~1` setup cannot run on `pte_example` (no pair ids). Also authorize the multi-hour (~3.5-4.1 h) run.
- **Options on the table:** (a) approve those keys as a predeclared expected skip with counts in the manifest; (b) shrink
  the manifest; (c) supply a pairing source. Recommended (a).
- **Ruling:** (a), predeclared expected skip with counts in the manifest; the multi-hour run is authorized (G4-C runbook
  R5). 2026-10-22, owner via G6 #33.
- **Why:** No reason recorded.
- **Rejected:** (b), (c).

<a id="DECISION-v1.0.5-TODO-12"></a>
### DECISION-v1.0.5-TODO-12: Approve the release-wide reused-worker bit-for-bit sweep?

- **TODO:** [v1.0.5-TODO-12](release_v1_0_5.md): **Latent `cached_mod` reset gap, same bug shape as TODO-9**
- **Question:** G6 #28 (first half): approve the release-wide bit-for-bit sweep (`scripts/reused_worker_bitforbit_sweep.R`,
  720 evaluations). (The second half, a `.postN` Python release for patch 06 under TODO-108/106, belongs to those TODOs.)
- **Ruling:** approved, to run after G1. 2026-10-22, owner via G6 #28. (Push/tag of the Python release still needs its own
  go-ahead.)
- **Why:** No reason recorded.

<a id="DECISION-v1.0.5-TODO-10a"></a>
### DECISION-v1.0.5-TODO-10a: Matched-Cox MC truth: covariate cap or Firth, target population, and the ionosphere disposition?

- **TODO:** [v1.0.5-TODO-10](release_v1_0_5.md): **MC coverage-truth uses the wrong covariate set**
- **Question:** G6 #19: the matched-Cox MC-truth target population (finite empirical rows vs specified
  superpopulation), covariate cap or Firth, and the PropBeta/FractionalLogit `ionosphere` disposition (plan TODO-11).
- **Ruling:** in 1.0.5, cap the covariates of `InferenceSurvivalKKStratCoxPHOneLik` and
  `InferenceSurvivalKKLWACoxPHOneLik` (plan range 5-8, harness rows and MC truth alike), with a capped-truth convergence
  check before they leave `COVERAGE_TRUTH_UNAVAILABLE` (G4-C runbook R7). Firth for matched Cox:
  `release_v1_1_0.md → TODO-69`. Document the ionosphere PropBeta/FractionalLogit high-p/n under-coverage as a
  limitation, with no SE correction. The recommendation named no target population; under the cap the truth keeps the
  harness's finite empirical rows (agent's reading). 2026-10-22, owner via G6 #19 (final-audit recommendation).
- **Why:** No reason recorded.
- **Rejected:** Firth for 1.0.5; an SE correction for the ionosphere classes.

<a id="DECISION-v1.0.5-TODO-10b"></a>
### DECISION-v1.0.5-TODO-10b: Keep the first-K = 6 cap rule, and accept the R7 convergence thresholds?

- **TODO:** [v1.0.5-TODO-10](release_v1_0_5.md): **MC coverage-truth uses the wrong covariate set**
- **Question:** closing audit 2026-10-23 ("NEEDS-DECISION (owner)", no agent work left; both answers needed before R7
  runs): (1) keep the cap rule "the first K = 6 columns of the dataset's X, in dataset column order" for 1.0.5? (2) accept
  R7's agent-proposed convergence thresholds?
- **Options on the table:** (1) keep (coordinator recommends keep), or a principled selection such as the top-K by
  variance or by marginal association, which changes the harness and the truth cache key; (2) accept: at mc_n = 12000,
  every pairwise difference <= 2 combined MC SEs, and every 6000 -> 12000 move < 1 SE; or set others.
- **Ruling:** (1) KEEP the first-K = 6 cap rule for 1.0.5 (no principled selection; harness and truth cache key
  unchanged); (2) ACCEPT the R7 thresholds (all estimates within 2 combined MC SEs across both schemes and seeds at
  mc_n = 12000; every 6000 -> 12000 move < 1 MC SE), now owner-approved (runbook R7, G6 #19). 2026-10-23, owner via
  closing-audit decision 2. #19 fully decided.
- **Why:** No reason recorded beyond the coordinator's recommendation.
- **Rejected:** a principled top-K selection.

<a id="DECISION-v1.0.5-TODO-8"></a>
### DECISION-v1.0.5-TODO-8: The stereotype-logit 400-seed null calibration cannot be replayed: rerun, or close on the old numbers?

- **TODO:** [v1.0.5-TODO-8](release_v1_0_5.md): **Stereotype-logit multimodal likelihood**
- **Question:** G6 #32: the plan TODO-4 calibration cannot be replayed (386/400 historical vs 224/400 current denominator
  unreconciled).
- **Options on the table:** (a) approve a fresh provenance-pinned rerun (n = 100 and n = 50, per-seed status/error
  stage/elapsed) on the G1 build under the #20 rule; (b) close on the 2026-10-14 numbers. Recommended (a), folded into
  #20.
- **Ruling:** (a), a fresh provenance-pinned 400-seed null rerun (n = 100 K = 5, n = 50 K = 3) on the G1 build under the
  #20 Clopper-Pearson rule (G4-C runbook R2). 2026-10-22, owner via G6 #32 (with #20).
- **Why:** the historical denominator is unreconciled. No further reason recorded.
- **Rejected:** (b).

<a id="DECISION-v1.0.5-TODO-6"></a>
### DECISION-v1.0.5-TODO-6: Approve a replacement replay protocol for the Clayton/loggamma optimizer fix, or close on existing evidence?

- **TODO:** [v1.0.5-TODO-6](release_v1_0_5.md): **`InferenceSurvivalGLMMWeibullFrailtyLoggammaOneLik` optimizer
  stability**
- **Question:** G6 #6: approve a replacement protocol and numeric runtime/estimate/SE/Bartlett criteria (the original
  inputs are gone), or close.
- **Options on the table:** (a) close on the existing evidence; (b) approve a replacement protocol with explicit
  criteria for both formulas.
- **Ruling:** (a), close on the existing evidence; the replay/criteria gate is dropped; the separate `~.` stall (>5:24 in
  the generic Bartlett p-value path) moves to TODO-126. 2026-10-22, owner via G6 #6.
- **Why:** the historical inputs can never be replayed. Evidence accepted: the root cause (no dependence-parameter cap;
  gradient inconsistent with the clipped objective) is fixed in `fast_survival_models_optim.cpp`; the golden censored
  outputs and native boundary fit in `test-clayton-logtheta-optimizer-bound.R` pass (22 expectations) on the user-rebuilt
  package; the filtered `~1` probe took 0.36-0.38 s per approximate Bartlett p-value versus the historical 159.7-178.7 s.
- **Rejected:** (b).

<a id="DECISION-v1.0.5-TODO-5"></a>
### DECISION-v1.0.5-TODO-5: Cox-family randomization CI on the wrong scale: refuse, or fix the scale?

- **TODO:** [v1.0.5-TODO-5](release_v1_0_5.md): **Randomization CI construction audit**
- **Question:** §A: the Cox-family classes run the generic randomization-CI driver, which shifts responses on the
  log-time (AFT) scale but seeds, brackets and reports on the log-hazard-ratio scale (on a Weibull DGP with true log HR
  −1.6 the Cox rand CI came back [−1.702, −1.264] with the lower bound equal to the estimate).
  (`randomization_ci_construction_audit.md → TODO-1`, listed as v1.1.0 Phase 0 item 12.)
- **Options on the table:** option 1, refuse (like the stratified class); others in the plan.
- **Ruling:** option 1, refuse: the six log-HR classes are listed in `EDI_LOG_HAZARD_RATIO_INFERENCE_CLASSES`, excluded
  from the `randomization_ci` capability and refused with an explanation on a direct call; randomization p-value and
  randomization-bootstrap CI untouched. 2026-09-06, owner (recorded as "user decision"), implemented the same day.
- **Why:** No reason recorded.

<a id="DECISION-v1.0.5-TODO-4a"></a>
### DECISION-v1.0.5-TODO-4a: Apply C++ patch 07 (ZINB pseudo-inverse)?

- **TODO:** [v1.0.5-TODO-4](release_v1_0_5.md): **Guard the unguarded information-matrix inverses**
- **Question:** G6 #26: patch 07 (ZINB pseudo-inverse; the 1e-6 null-loading threshold is a judgment call and vcov goes
  all-NaN -> partly finite): apply?
- **Options on the table:** apply only with the B07/B07b companions and a review of the TODO-4 guard tests (recommended);
  apply alone; do not apply.
- **Ruling:** apply 07 only together with B07/B07b, and only after a review of the TODO-4 guard tests. Apply order:
  `../bug_fix_plans/v1_0_5/cpp_patches_v105/README.md → Owner-approved for G1`, step 1. 2026-10-22, owner via G6 #26.
- **Why:** No reason recorded.

<a id="DECISION-v1.0.5-TODO-4b"></a>
### DECISION-v1.0.5-TODO-4b: Close the guard before/after sub-item on existing captures, or require the exhaustive matrix?

- **TODO:** [v1.0.5-TODO-4](release_v1_0_5.md): **Guard the unguarded information-matrix inverses**
- **Question:** closing audit 2026-10-23 ("NEEDS-DECISION (owner)") on the sub-item "Run linked-plan TODO-3's
  before/after comparison ...". The linked plan's TODO-1..6 boxes are all checked; its notes record paired
  pre-guard/current captures for Beta (synthetic and readingskills), NegBin (quine and canonical GLM), hurdle
  (salamanders and a synthetic GLMM), and the ZAP/ZINB Bartlett replays, each saying "the remaining paired matrix is
  open". No tracked runner exists (the drivers are only in volatile `/tmp/edi-todo4-*.R`); the "before" side needs a
  pre-guard DLL, i.e. building an older checkout, which is the user's job, never an agent's.
- **Options on the table:** (a) close on the existing paired captures plus the G1 step-1/step-8 guard tests
  (recommended); (b) require the exhaustive matrix: an agent promotes the `/tmp` drivers into
  `R/package_tests/calibration/` and the user builds a pre-guard reference library. Either way, patches 01 + 07 (with
  B07/B07b) still close at G1.
- **Ruling:** (a), close on the existing paired pre-guard/current captures (Beta, NegBin, hurdle, ZAP/ZINB Bartlett
  replays) plus the G1 guard tests (runbook step 2 (a) and (f)); no exhaustive before/after matrix; the drivers are not
  promoted and no pre-guard library is built. 2026-10-23, owner via closing-audit decision 4.
- **Why:** No reason recorded beyond the recommendation.
- **Rejected:** (b).

<a id="DECISION-v1.0.5-TODO-3a"></a>
### DECISION-v1.0.5-TODO-3a: Delete the eight unused native exports, or keep them for 1.0.5?

- **TODO:** [v1.0.5-TODO-3](release_v1_0_5.md): **Wire the unused OLS randomization-distribution kernel; triage dead
  kernels**
- **Question:** G6 #3 (TODO-3a): eight unused exports (`compute_wilcox_distr_parallel_cpp`,
  `compute_wilcox_distr_from_list_parallel_cpp`, `base_bootstrap_loop_cpp`, `matching_bootstrap_loop_cpp`,
  `fill_i_b_with_matches_loop_cpp`, `bisection_ci_parallel_cpp`, `bisection_ci_single_bound_cpp`,
  `bisection_ci_loop_cpp`).
- **Options on the table:** (a) delete (touches Rcpp registration, unity grouping, Rd, tests); (b) keep for 1.0.5 and file
  a v1.1.0 TODO. Recommended (b).
- **Ruling:** (a), delete: seven kernels deleted, `bisection_ci_parallel_cpp` kept as a compatibility shim (itself
  deleted 2026-10-28, DECISION-v1.0.5-TODO-3c). 2026-10-22, owner via G6 #3 (against the recommendation).
- **Why:** No reason recorded.
- **Rejected:** (b).

<a id="DECISION-v1.0.5-TODO-3b"></a>
### DECISION-v1.0.5-TODO-3b: Build the Lin randomization kernel now, or defer?

- **TODO:** [v1.0.5-TODO-3](release_v1_0_5.md): **Wire the unused OLS randomization-distribution kernel; triage dead
  kernels**
- **Question:** G6 #4 (TODO-3b / TODO-6 stretch).
- **Options on the table:** build now; defer (recommended).
- **Ruling:** deferred to v1.1.0 (`release_v1_1_0.md → TODO-57`); closed for 1.0.5. 2026-10-22, owner via G6 #4.
- **Why:** No reason recorded.
- **Rejected:** building it in 1.0.5.

<a id="DECISION-v1.0.5-TODO-3c"></a>
### DECISION-v1.0.5-TODO-3c: Delete the kept `bisection_ci_parallel_cpp` compatibility shim too?

- **TODO:** [v1.0.5-TODO-3](release_v1_0_5.md): **Wire the unused OLS randomization-distribution kernel; triage dead
  kernels**
- **Question:** after G6 #3, `bisection_ci_parallel_cpp` was kept as a shim; delete it?
- **Ruling:** delete the kept shim. 2026-10-28, owner.
- **Why:** re-checked dead in production: no R caller outside the generated `RcppExports.R`, no `NAMESPACE` export, no
  Python binding, and `edi::bisection_ci_search` was reachable only through it (the live randomization CI search is the R
  code). Consequence recorded: the tail/discontinuity/validation assertions that pinned that search are gone, so nothing
  in the suite now pins a C++ bisection.
- **Rejected:** keeping the shim.

<a id="DECISION-v1.0.5-TODO-2a"></a>
### DECISION-v1.0.5-TODO-2a: Accept the measured affine-reuse speedups, or keep the 20-30x target?

- **TODO:** [v1.0.5-TODO-2](release_v1_0_5.md): **Randomization CI affine-shift reuse**
- **Question:** G6 #2: measured affine-reuse speedups are 1.1-2.1x (1.05-2.14x OLS, 1.13-1.59x average difference) vs
  the projected 20-30x.
- **Options on the table:** (a) accept and restate as workload-specific; (b) keep 20-30x and authorize more optimization
  (then a G2 re-time). Recommended (a).
- **Ruling:** (a), accept and restate; TODO-2 closed. 2026-10-22, owner via G6 #2.
- **Why:** the 20–30× figure was a projection of avoided distribution work, not a runtime ratio; the measured
  end-to-end speedups (1.1–1.6× average difference, 1.05–2.14× OLS) are accepted as workload-specific. The plan's TODO-8
  was always out of TODO-2's scope (DECISION-v1.0.5-TODO-2b).
- **Rejected:** (b).

<a id="DECISION-v1.0.5-TODO-2b"></a>
### DECISION-v1.0.5-TODO-2b: Adopt, defer or drop direct order-statistic inversion (affine-shift plan TODO-8)?

- **TODO:** [v1.0.5-TODO-2](release_v1_0_5.md): **Randomization CI affine-shift reuse**
- **Question:** G6 #31: plan `randomization_ci_affine_shift_reuse.md` TODO-8 (direct order-statistic inversion,
  "decision-gated, optional"); the owner asked about it but had not decided.
- **Options on the table:** (a) adopt in 1.0.5; (b) defer to v1.1.0; (c) drop. It buys exactness, not wall time, and
  moves CI endpoints (a default change). Recommended (b).
- **Ruling:** (b), defer: `release_v1_1_0.md → TODO-62`. 2026-10-22, owner via G6 #31.
- **Why:** it buys exactness, not wall time, and moves CI endpoints (the recommendation's reason).
- **Rejected:** (a), (c).

<a id="DECISION-v1.0.5-TODO-1a"></a>
### DECISION-v1.0.5-TODO-1a: The reusable ZOIB jackknife is slower: optimize the retry chain, or accept the unmet target?

- **TODO:** [v1.0.5-TODO-1](release_v1_0_5.md): **Reusable-bootstrap-worker support for
  `InferencePropZeroOneInflatedBetaRegr`**
- **Question:** G6 #1: the reusable ZOIB jackknife is slower on the diagnosed fixture.
- **Options on the table:** (a) optimize the retry chain, then re-time; (b) accept the unmet target, document, keep the
  legacy route for tuning. Recommended (b).
- **Ruling:** (a); implemented the same day (native calls 68 -> 60 = legacy). 2026-10-22, owner via G6 #1 (against the
  recommendation).
- **Why:** No reason recorded.
- **Rejected:** (b).

<a id="DECISION-v1.0.5-TODO-1b"></a>
### DECISION-v1.0.5-TODO-1b: Remove the ZOIB `jackknife` tuning exclusion now, or wait for a non-NA fixture?

- **TODO:** [v1.0.5-TODO-1](release_v1_0_5.md): **Reusable-bootstrap-worker support for
  `InferencePropZeroOneInflatedBetaRegr`**
- **Question:** G6 #30: remove the ZOIB `jackknife` entry from `EDI_TUNING_WARM_START_OPERATION_EXCLUSIONS`
  (`local_machine_tuning_axes.R` ~L261, a one-line R edit, plan TODO-5) now, or keep it until a non-NA exact tuning
  fixture exists?
- **Options on the table:** (a) remove now (recommended); (b) keep until a non-NA exact tuning fixture exists.
- **Ruling:** (a), remove now (agent, one R line); the plan TODO-6 tuning run is G2. 2026-10-22, owner via G6 #30.
- **Why:** call counts now equal legacy and the NA of the exact tuning fixture is the documented contract on both routes.
- **Rejected:** (b).

<a id="DECISION-v1.0.5-TODO-1c"></a>
### DECISION-v1.0.5-TODO-1c: Finish `reusable_bootstrap.md` TODO-2 and TODO-3, or waive them for v1.0.5?

- **TODO:** [v1.0.5-TODO-1](release_v1_0_5.md): **Reusable-bootstrap-worker support for
  `InferencePropZeroOneInflatedBetaRegr`**
- **Question:** the linked plan still had TODO-2 (frozen-colnames invariant; open because it is not universal across
  formulas and designs) and TODO-3 (target "low hundreds of ms for 50 folds", last measured 5.84 s) open: finish them or
  record an owner waiver.
- **Ruling:** waive TODO-2 and TODO-3 for v1.0.5. The TODO-3 speed target ("low hundreds of ms" for 50 folds; now 5.84 s
  vs 7.85 s legacy) moves to `release_v1_1_0.md` TODO-191. 2026-11-10, owner.
- **Why:** for TODO-2, "the invariant holds on every tested fixture; no proof for every formula and design needed".
- **Rejected:** finishing them in v1.0.5.

<a id="DECISION-v1.0.5-TODO-1d"></a>
### DECISION-v1.0.5-TODO-1d: Does "completed, default kept" meet plan TODO-6's "a real (not excluded) policy diff"?

- **TODO:** [v1.0.5-TODO-1](release_v1_0_5.md): **Reusable-bootstrap-worker support for
  `InferencePropZeroOneInflatedBetaRegr`**
- **Question:** the G2 tuning run (2026-11-10) completed the ZOIB jackknife axis (not excluded) but kept the shipped
  default, i.e. no policy diff, and per-cell pace was not recorded; plan TODO-6 asks for "a real (not excluded) policy
  diff". Accept "completed, default kept" as meeting it, and move a realistic proportion fixture (noise, plus 0/1 mass for
  ZOIB) on?
- **Options on the table:** (a) accept TODO-6 as met (axis completes, decisive verdict) and move the fixture; (b) not.
- **Ruling:** (a): "completed, default kept" meets plan TODO-6 (ticked in `reusable_bootstrap.md`); TODO-1 CLOSED. The
  realistic proportion fixture moves to `release_v1_0_7.md` TODO-9 (first filed as `release_v1_1_0.md` TODO-192).
  2026-11-10, owner.
- **Why:** the direct A/B (2026-11-10, 5 interleaved reps, quiet host) showed the shipped warm-start setting wins
  decisively: median time ON vs OFF n = 50 5.12 vs 5.17 s (tie), n = 200 0.76 vs 10.6 s, n = 1000 13.0 vs 248 s, so "no
  diff" is a decisive verdict, not a skipped cell. Caveat recorded: the tuning fixture is noiseless for proportion
  responses, so the 14-19x ratios are likely inflated and the zero/one submodel is never exercised; this applies to every
  proportion class the tuner times.
- **Rejected:** (b).

## Owner rulings outside TODOs

Rulings recorded as sections of the repo's `CLAUDE.md` (pointers only; the text lives there):

- 2026-08-17 (owner): never run a full `R CMD INSTALL` / package rebuild of EDI without being asked in that turn
  (`CLAUDE.md`, "NEVER run a full `R CMD INSTALL` / package rebuild on EDI").
- 2026-11-07 (owner): the benchmark utility wrapper compile (`Rcpp::sourceCpp("benchmark/fast_math_utils_bench.cpp")`)
  is whitelisted (same section, "Whitelisted (owner, 2026-11-07)").
- 2026-11-10 (owner): the native C++ test suite in `cpp_tests/` may be built by agents within limits (same section,
  "Whitelisted (owner, 2026-11-10)").
- Agents compile with `EDI_UNITY=0`; the owner's default build is unity (`CLAUDE.md`, "Agents compile with
  `EDI_UNITY=0`; the user's default build is unity").
- 2026-10-25 (owner): `.trail/` is never committed in this public repo (`CLAUDE.md`, "Trail learnings stay local").
- 2026-11-07 (owner): test file names never carry a TODO number (`CLAUDE.md`, "Test file names never carry a TODO
  number").
- TODOs are always cited with their release, `v1.0.6-TODO-6` (`CLAUDE.md`, "Always cite a TODO with its release").
- 2026-11-19 (owner): ignore the four stuck "queued" Actions runs of 2026-11-11 (`CLAUDE.md`, "Ignore the four stuck
  "queued" Actions runs from 2026-11-11").
- 2026-11-19 (owner): one source of truth for the version, `R/EDI/DESCRIPTION` + `scripts/sync_version.py`
  (`CLAUDE.md`, "One source of truth for the version").
- 2026-11-21 (owner): owner decisions live in `PENDING_DECISIONS.md` / `COMPLETED_DECISIONS.md` (`CLAUDE.md`, "Owner
  decisions: `PENDING_DECISIONS.md`, `COMPLETED_DECISIONS.md` and `DISMISSED_DECISIONS.md`").
- 2026-11-22 (owner): dismissed audit ids (`rd-d<hex>` / `rd-m<hex>`) go in
  `R/package_metadata/audits/DISMISSED_DECISIONS.md`, named in the same `CLAUDE.md` section ("Dismissed").
