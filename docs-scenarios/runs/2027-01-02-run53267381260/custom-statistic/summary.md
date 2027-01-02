# Summary: custom-statistic (EDI 1.0.7, 2027-01-02)

## Goal
A careful applied statistician wants a design-based randomization test and CI for the 20%-trimmed-mean difference on a heavy-tailed outcome (t2 errors, n = 50, Bernoulli design, 26/24 split, true shift 1). They want the statistic called exactly as documented, the p-value to follow the documented Phipson-Smyth rule, the CI to invert that test, draws reproducible from a seed whatever the core count, and clear refusals for too few draws. They also want an agreement check against independent computations (own draws, full enumeration, a Yuen t interval, the `boot` package).

## What I finished (`analysis.R` runs end to end in about 55 s)
- `InferenceRandCustom` with the R statistic and with C++ source (lambda helper, 2- and 3-argument forms, a character vector of lines, and an `Rcpp::cppFunction` object). Estimates, p-values, draws and CIs are identical between R and C++.
- Estimate 1.3139; two-sided p = 0.010 (default r = 999); 95% CI [0.417, 2.166] (default r = 1999); 90% CI [0.555, 2.069]. The CI contains the estimate. With a strong effect (+4) the p-value hits the documented floor 2/(r+1) = 0.001 and the CI [4.33, 6.14] contains the estimate 5.31.
- The p-value equals the documented formula recomputed from `resampled_draws()`. Supplied `permutations`: EDI's p at delta 0, 0.5 and 1.5 equals my own Monte Carlo p on the same draws exactly. The CI from supplied draws equals my grid inversion of the same draws to the grid step (0.002 to 0.004). EDI counts p = alpha as not rejected, which matches its own "r >= 2/alpha" rule.
- Exact enumeration on `DesignFixedBlocking` with unequal strata (6 and 8) and tied responses: N_W = 1400 and the p-values (two-sided 0.5143, greater 0.2571, less 0.7521) match a `combn` enumeration exactly. Also an exact CI, and auto-exact on a fair Bernoulli design with n = 8 (255 draws, 253 finite).
- One-sided p-values at delta -0.5, 0 and 0.5: twice the smaller one-sided p equals the two-sided p, and g + l = 1 + 1/(B+1).
- Call contract: positional call, `y`/`w` are double, `dead` is integer 1s, called 1 + r times (51 for r = 50); the CI made 1101 calls at r = 50. `function(y, w, ...)` works; `function(y, w)` is refused; a fourth required argument is accepted (F2). Length-0 and length-2 returns are errors; NA/Inf/NaN on the observed data gives a warning and NA; an error inside the C++ statistic propagates.
- Minimum draws: the p-value needs r >= 10 (refusal message: F1). The CI needs r >= 2/alpha (r >= 40 at alpha 0.05, r >= 200 at alpha 0.01), with an explicit `edi_invalid_argument` message. The finite-draw floor max(10, floor(r/10)) holds exactly at r = 200 (19 gives NA with a clear warning, 20 gives a p-value).
- Reproducibility: `set_seed(42)` equals `edi_randomization(seed = 42)`; a fresh object with the same seed gets the same draws; `.Random.seed` is untouched; `num_cores` 1 vs 2 give identical p, draws and CI. Draws for r = 40 are a prefix of those for r = 100, which explains identical CIs across r (checked, not a bug).
- `permutations` validation: too few columns, wrong rows, 1/2 coding and NA are all refused with clear messages; `r` is inferred from ncol.
- `edi_numerics`: max_expansions, max_radius_se_mult, mc_enable, high_precision_confirm and all six `ci_search_seed` values leave the CI unchanged on this class. `pval_cache_resolution` breaks it (F4). `pval_epsilon` of 0.05, 1e-4, 0 and 2 behave as the p-scale tolerance suggests.
- Custom shells (`getFromNamespace`, as in the changed `extending-edi` vignette):
  - `InferenceCustomAsymp` with a Yuen trimmed-mean SE and Welch-type df: the EDI Wald CI and p equal my hand computation to 7 digits.
  - `InferenceCustomRand` subclass: the p-value and draws equal `InferenceRandCustom`'s.
  - `InferenceCustomBoot`: percentile, basic and bca work; the studentized types return NA with a clear warning (no SE); wald/symmetric/centered are listed but refused (F3).
  - Cross-check vs `boot::boot` at B = 2999: draw distributions agree (KS p = 0.82); percentile CI [0.207, 2.143] vs boot [0.255, 2.114].
- `DescTools::YuenTTest` gives a different SE from my textbook Yuen formula. The cause is that DescTools winsorizes at sample quantiles (control-arm winsorized variance 0.503 vs 0.782), not EDI; EDI reproduces whatever SE/df `fit()` returns.
- A missing response is refused at `add_all_subject_responses()` with a clear message.

## Could not do / limits
- The randomization CI on the `InferenceCustomRand` and `InferenceCustomAsymp` shells is very slow: 53 to 67 s at r = 40 to 100, versus 0.14 s for `InferenceRandCustom`. I measured it at r = 40 only; r = 499 runs past 5 minutes, so the default r = 1999 CI was out of reach. Not logged as a finding: no doc promises a speed for the shells.
- Double-bootstrap and other nested bootstrap types on the Boot shell were too slow to run.
- `XPtr` statistics, survival/count/proportion responses with the trimmed statistic, and KK/cluster designs were not re-tested (covered by earlier runs).
- No `coin`-style reference exists for a trimmed-mean randomization test. I used my own enumeration and Monte Carlo on identical draws instead. `WRS2` is not installed.

## Guesses / decisions logged
- I read "the hypothesis scale" as the shift scale of `delta`. `transform_responses` was removed in 1.0.6 (`?edi_wald` Details), and `estimand` is the only documented switch; `InferenceRandCustom` accepts only `"conditional"`, so the continuous additive scale was the only scale I could test.
- `get_supported_estimands()` erroring on this class is documented ("Does not return on classes without the component"), so it is not a finding.
- The CI bound at a p-value jump is reported at the first rejected delta (p slightly below alpha). I took this as within `pval_epsilon`, not a bug.
- A bootstrap percentile lower bound of -0.003 at B = 499 looked wrong. At B = 2999 the draws matched `boot` (above), so I treated it as Monte Carlo noise.

## Known findings re-checked
- `ds-custom-statistic-44358267779-f3` (closed): r = 1..9 is now refused instead of giving a silent NA. Fixed, but the message is poor (new F1).
- `ds-custom-statistic-44358267779-f8` (closed): C++ source as a character vector of lines now compiles and runs. Fixed.
- `ds-custom-statistic-46127655814-f1` (open): behaves differently. After the statistic's captured state changes, `compute_pval()` still returns the memoized p (0.08 instead of 0.28) while `compute_estimate()` returns the new value. `clear_cache()` now fixes it, and `?Inference` now documents that users must call it.
- `ds-custom-statistic-46127655814-f2` (open): behaves differently. A too-small r for the CI is now refused up front with an explicit `edi_invalid_argument` ("needs r >= 40 ..."); the old "use a bootstrap or asymptotic interval" warning did not appear.
- `ds-custom-statistic-46127655814-f5` (open): still reproduces. A logical return is coerced (estimate 1, p 1); a character return is coerced to a number without a word.
- `ds-custom-statistic-46127655814-f6` (open): the code follows `?InferenceRandCustom`'s max(10, floor(r/10)) (19/200 gives NA, 20/200 gives a p-value); the article still says "fewer than 10% of r". Only tested at r = 200, where the two rules coincide.
- `ds-custom-statistic-50452265579-f1` (open): still reproduces. `min_number_usable_samples = 50` and `min_fraction_usable_samples = 0.5` with 30/200 finite draws still return a p-value (0.0645).
- `ds-custom-statistic-50452265579-f4` (open): appears fixed. The CI with `permutations` now inverts the p-values from those draws: it matches my grid inversion, two different matrices give different CIs, and `resampled_draws()` of the CI equals the statistic on the supplied draws.
- `ds-custom-statistic-50452265579-f5` (open): still reproduces. A location-blind log-sd-ratio statistic returns the same finite interval [-7.51, 6.85] with no warning for `on_search_failure = "fallback"`, `"na"` and `"error"`.
- `ds-custom-statistic-50452265579-f6` (open): still reproduces in the docs. `?InferenceRandCustom` and the article still describe `transform_responses` ("the default `transform_responses = "none"`").
