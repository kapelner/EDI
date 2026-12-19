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
