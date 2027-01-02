## Covered
- New unified verbs on all five non-KK classes: `compute_se/ci/pval(procedure = edi_wald(se = ...))`, with `procedure_used()` / `attr(x, "spec")$args$se` to see what `"auto"` resolved to. The defaults are FL HC2, Beta HC1, ZOIB HC1, Quantile class_default (nid), and GComp HC2 for the SE but `edi_asymp(native)` (HC0) for the CI/p.
- FL: all HC types vs `sandwich::vcovHC`, and CR0/CR1/CR2/CR3 + Bell-McCaffrey df vs `vcovCL` / `clubSandwich` on `DesignFixedCluster` (18 unequal clusters, with 0/1). All match to 6+ digits.
- Beta HC0/HC1 = full (beta, log phi) M-estimator sandwich with the observed-information bread; the HC1 factor is n/(n-5) (F1). Beta classical = observed information (differs from `betareg`'s default expected-information SE in the 3rd digit).
- ZOIB HC0 = full sandwich of the interior-only beta fit; its HC1 counts all 13 parameters.
- GComp: HC0–HC3/classical vs a hand delta method; `variance_fallback_methods` = `character(0)` / `"model_based"` / `"robust"` combined with explicit `se`.
- `edi_asymp(test = score/lik_ratio/gradient/lik_ratio_bartlett, variance = auto/model/robust)` on beta. `auto` is robust for score/LR and model for gradient; robust gradient and robust Bartlett are refused clearly.
- Score randomization (`statistic = "score"`) p at delta = 0 with 0/1, and score/estimate randomization CIs on interior-only data, on all classes.
- One-sided Wald p-values (they sum to 1). GComp's default refuses one-sided, but `procedure = edi_wald()` works.
- Small n = 24 (strong effect, zeros only), a null effect with n = 120, and a cluster design.

## Not reached
- Whether `DesignFixedCluster` accepts singleton clusters, and if so the quantile CR0 = `summary.rq(se = "ker")` claim in `?edi_wald` (`quantile_kernel`).
- `quantile_kernel = "uniform"` / `quantile_bandwidth = "bofinger"` against a hand Parente–Santos Silva sandwich.
- A hand check of the robust (Boos) score and Kent-rescaled LR p-values of beta (EDI: 0.7093 / 0.7099 on the main data).
- `edi_randomization(enumeration = "exact")` at small n, `permutations =`, and `on_search_failure = "na"/"error"`.
- `information = "fisher"` vs `"observed"` on beta and ZOIB, and `df = <number>` with class_default.
- `InferenceSuite` with the new API, and the KK classes under the new verbs.

## Workarounds
- The old `compute_asymp_*` / `compute_bootstrap_*` method names are gone from the help pages. Use `compute_ci(procedure = edi_bootstrap(B = , type = ))`, `edi_randomization(r = , statistic = )`, `edi_asymp(test = , variance = )` and `edi_param_bootstrap(B = )`.
- The GComp default CI/p is not Wald HC2. Pass `procedure = edi_wald()` to get CIs consistent with `compute_se()` (and cluster-robust on cluster designs).
- Don't use GComp `get_summary()` for the treatment row (F2). Use the verbs.

## Confusing docs
- `?InferencePropFractionalLogit` Description still says SEs are "model-based (non-robust/non-sandwich)", but `se = "auto"` is HC2 (its Wald section says so). The two sections read as contradictory.
- `?edi_wald` `se = "auto"` says classes not in its list (e.g. beta, ZOIB) resolve to `"class_default"`, while `?InferencePropBetaRegr` / ZOIB say `"auto"` is HC1. The code follows the class pages.
- `?edi_wald` `type = "auto"` is "the class's 1.0.x default", which is not spelled out anywhere (BCa for beta, percentile for FL).
- The randomization refusal at delta ≠ 0 talks about confidence intervals and suggests `edi_asymp(test = "score")` even on classes that have no likelihood tests (FL, GComp, quantile).
- The printed GComp results say "estimand: conditional" although the quantity is a marginal mean difference.
