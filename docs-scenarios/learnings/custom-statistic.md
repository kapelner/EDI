# Learnings: custom-statistic

Appended by each weekly docs-only scenario run.

## Run 2026-11-18 (run 44358267779, 4ce2b712, ok)

## Covered
- InferenceRandCustom with R fn and C++ source (2/3-arg, lambda helper, Rcpp::cppFunction object); R vs C++ identical.
- Return-value contract: vector (first element kept), NULL/numeric(0)/NA (warning + NA), character/logical/list (silently coerced), error inside the stat (whole p-value errors), warning inside the stat (propagates).
- r: 1..9 (silent NA), 10, 0/negative/non-integer (rejected); NA-draw threshold max(10, r/10); floor 2/B.
- delta, alternative (incl. partial match "g"), na.rm, transform_responses (none/log/logit/bogus), permutations (list(w_mat=)), set_seed, num_cores 1 vs 2.
- CI: alpha values, pval_epsilon, ci_search_control mc_enable/bogus key, conservative bounds, sign/scale invariance.
- Response types incidence/count/proportion/survival with the custom stat; DesignFixedBlocking with unequal strata + ties.
- InferenceCustomRand/Asymp/Boot subclasses via getFromNamespace (extending-edi vignette).

## Not reached
- CI "errors if every delta rejected" path; KK/matched-pair/cluster/rerandomization designs with a trimmed-mean stat.
- type/args_for_type on custom incidence; zero_one_logit_clamp; debug=TRUE output when draws run in parallel.
- Why the lower CI bound was identical at r=1000 and r=2000 (0.6483714): check with other seeds.
- F10 follow-up: does InferenceRandCustom with a C++ stat or with closures over big objects behave the same across cores?

## Workarounds
- C++ helpers: put them as lambdas inside the single function (named helpers and // [[Rcpp::export]] break it).
- permutations must be list(w_mat = n x r 0/1 matrix).
- Custom shells: write the statistic inline in fit(), or set_num_cores(1), else silent NA with 2 cores.
- Never print an inference object (R6 print dumps all privates, very long).

## Confusing docs
- InferenceCustomRand help: transform_responses text says 'the default "log"' while Usage shows "none" (InferenceRandCI help explains "none" resolves to "log" for survival).
- InferenceRand help mentions "Before EDI 1.0.5" behaviour while the installed version is 1.0.4.
- Article says delta/CI are for continuous only; the code refuses some types (incidence, count/prop CI) but not others (survival, count/prop delta).

## Run 2026-11-28 (run 46127655814, 4adb1f1d, ok)

## Covered
- Trimmed-mean difference as R fn and C++ (lambda helper): estimate/p/CI identical, 1 vs 2 cores identical.
- Full enumeration via `permutations = list(w_mat=, enumeration=TRUE/FALSE/absent)`, shuffled columns, missing realized column; coin exact `oneway_test` matches the EDI enumeration to 6 digits.
- Seeded design (`seed=` on the design): realized allocation never among the draws; statistic called exactly 1 + r times.
- CI vs manual grid inversion (4000 own draws): agrees within the grid step; shift equivariance; r threshold 2/(r+1) < alpha at alpha 0.05 (39/40) and 0.01 (199/200).
- max(10, floor(r/10)) boundary at r = 50/200/205/209/210.
- `ci_search_control`: pval_cache_enable, max_expansions (0 rejected), max_radius_*_mult (forces a conservative bound), high_precision_confirm, mc_batch_size/mc_min_draws, seed (strategy strings), fallback ("fallback"/"na"/"error").
- The "every delta rejected" CI error path (sd-ratio statistic); `debug = TRUE` list structure.
- DesignFixedBlocking with unequal strata (needs `equal_block_sizes = FALSE`) and ties; DesignSeqOneByOneKK14 with the trimmed statistic.
- `InferenceCustomBoot` subclass with a trimmed-mean bootstrap CI.

## Not reached
- `permutations$m_mat`; DesignFixedRerandomization/BinaryMatch with the trimmed statistic; interval-censored survival with a custom statistic.
- Whether the per-object p-value cache (F1) is also stale after a design change (e.g. sequential design adding responses between calls).
- Why the conservative-bound message reports a different p at the same delta across identically seeded calls.
- Zhang on a matching design with InferenceRandCustom (F4 used Bernoulli).

## Workarounds
- Build a new InferenceRandCustom object whenever the statistic (or anything it reads) changes; `clear_randomization_cache()` does not reset the cached p-value (F1).
- To force exactly k finite draws, supply `permutations` and make the statistic NA unless w[1] == 1, then swap entries per column.
- In R wrappers that record calls, `force()` the p-value before inspecting the recorded list (lazy evaluation otherwise shows 0 calls).

## Confusing docs
- `?InferenceRandCI` ("keeps only the p-value at delta = 0") vs `?InferenceRandCustom` ("at delta = 0 or at a chosen delta") for count/proportion.
- `?InferenceRand`: `approximate_randomization_distribution_beta_hat_T()` treats "none" as additive for every type, unlike the p-value method; the article implies they share draws.
- `ci_search_control` lists `seed`/`fallback` without values; `high_precision_confirm` is described in prose but missing from the "Supported entries" list.
- DesignFixediBCRD help mentions "Before v1.0.6" behaviour while the installed version is 1.0.5.

## Run 2026-12-19 (run 50452265579, e2de5c19, ok)

## Covered
- EDI 1.0.6 unified API: `compute_pval/compute_ci(delta, alternative, procedure = edi_randomization(r, seed, permutations, enumeration, max_N_W_exact_enumeration, on_search_failure), control = edi_control(...))`; `procedure_used()`, `resampled_draws()`, `attr(, "diagnostics")`, `attr(, "control")`.
- Statistic contract in 1.0.6: length != 1 is now an error (on the observed data and on the draws); positional call; `w` is double, `dead` integer 1s; called 1 + r times; a warning inside the statistic is re-raised once per draw.
- `enumeration = "exact"` / auto-exact on iBCRD (N_W = 252), fair Bernoulli n = 8 (degenerate draws dropped, so N_W becomes the finite count), BinaryMatch n = 16 (exact) and n = 34/36 (refused, F7). Exact p and CI match `combn` and `coin::oneway_test` exactly.
- RcppXPtrUtils XPtr statistic: only `double f(const Eigen::VectorXd&, const Eigen::VectorXd&[, const Eigen::VectorXd&])` works (F2).
- `permutations` as a plain n x r matrix, logical, `list(w_mat=)`; with `r` smaller than ncol only the first r columns are used. The CI ignores the matrix (F4).
- `on_search_failure` (F5), `edi_control` floors (F1), `edi_numerics()` max_expansions / max_radius_* / ci_search_seed / pval_cache_resolution / high_precision_confirm.
- Seeds: spec seed vs `set_seed()`, `.Random.seed` untouched, shared session seed across objects on an unseeded design, r = 200 draws are a prefix of r = 400, 1 vs 2 cores identical.
- Rerandomization and BinaryMatch designs with the trimmed statistic; count delta shift rule = round(round(y e^-d w) e^d w').

## Not reached
- `pval_cache_resolution`: 0.5 narrowed the CI by about 20% ([0.248, 1.251] vs [0.202, 1.373]); find its legal range and whether moderate values (0.01) also move the CI.
- Explicit `r` combined with `permutations`: `r` truncates silently. Is that documented anywhere?
- `InferenceCustomRand/Boot/Asymp` subclasses under the 1.0.6 unified verbs (`fit()` contract, `compute_ci(procedure = edi_bootstrap())`).
- Blocking / cluster designs with exact enumeration and the trimmed statistic; `DesignFixedBlocking` exact N_W counting.
- Whether the CI also ignores `permutations` on other designs (F4 used Bernoulli only).
- The Zhang path (known f4) under 1.0.6.

## Workarounds
- Get the XPtr signature from the error message: `const Eigen::VectorXd&` for both y and w, with `depends = "RcppEigen"`.
- For a CI from your own draws, invert `compute_pval(delta = d, procedure = edi_randomization(permutations = P))` on a grid by hand (F4).
- A multiplicative null on a continuous outcome: log the outcome yourself (F6); `estimand = "marginal_ratio"` is refused for this class.
- The memoized results are keyed on the call, not on the statistic's closure: call `$clear_cache()` after changing anything the statistic reads.
- To record the draws, wrap the statistic and `force()` the p-value; with `seed` set, call 1 is the observed allocation and calls 2..r+1 are the draws.

## Confusing docs
- `?InferenceRandCustom` and the article still describe `transform_responses` (removed in 1.0.6, F6).
- `?InferenceRandCustom` says the C++ statistic uses "the same convention as `DesignFixedOptimal`'s `custom_objective`", but that convention is (Eigen::MatrixXd X, Eigen::VectorXd w).
- `?edi_randomization` `enumeration`: "matched pairs" can be listed, yet the BinaryMatch refusal says "DesignFixedBinaryMatch is not one" when the real reason is N_W > 100,000 (F7).
- `?edi_randomization` says `on_search_failure = "fallback"` returns "the Wald or asymptotic interval the search was seeded with", but `InferenceRandCustom` has no Wald interval; what it falls back to is not stated.
- The `edi_randomization()` spec error for `r = 0` says "Legal values: auto, an integer >= 1", while `InferenceRandCustom` refuses `r` < 10 with a different checkmate message.
- `?edi_numerics` lumps most entries together as "the other 1.0.x `ci_search_control` entries" with no meanings or ranges.
