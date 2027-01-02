## Covered
- EDI 1.0.7: trimmed-mean difference, R fn vs C++ (lambda, 2/3-arg, line vector, cppFunction object): identical p, draws, CI.
- Statistic with a 4th required argument (accepted, fails on use: F2); C++ `Rcpp::stop()` propagates; C++ syntax error gives "Error 1 occurred building shared library".
- CI r threshold r >= 2/alpha (40 at 0.05, 200 at 0.01) now refused up front; p-value r < 10 refused with a checkmate message (F1).
- `pval_cache_resolution` legal range and effect (F4); `pval_epsilon` 0.05/1e-4/0/2; all six `ci_search_seed` values (no effect on this class).
- Supplied `permutations` in the CI: now inverts the same draws (known f4 appears fixed); validation of rows, 0/1, NA and ncol < r.
- Exact enumeration on DesignFixedBlocking with unequal strata (6/8) and ties: N_W = 1400, p and one-sided p match combn exactly; exact CI runs.
- `alpha` edges 0, 1, 0.999 (F5; 0.999 gives "rejects every delta").
- InferenceCustomAsymp with a Yuen SE/df (Wald matches hand formula to 7 digits); InferenceCustomBoot types (F3), percentile vs `boot::boot` (KS p = 0.82 at B = 2999).
- Missing response refused at the design; estimand strings ("marginal_ratio" refused; "marginal_difference" unknown).

## Not reached
- Randomization CI on InferenceCustomRand/CustomAsymp subclasses at realistic r: about 55 s at r = 40, over 5 min at r = 499 (InferenceRandCustom: 0.14 s). Where does the time go, and is it documented?
- Double-bootstrap / prepivoted / calibrated types on the Boot shell (too slow at B = 49 within the time box).
- Known f6 (floor(r/10) vs "10% of r") at r not a multiple of 10 under 1.0.7.
- Whether `pval_epsilon` (p-scale tolerance) is why the upper bound moved to 2.90 at 0.05; docs give no scale for it.
- Survival/count with a trimmed statistic at nonzero delta under 1.0.7; XPtr statistic under 1.0.7.

## Workarounds
- Wrap long runs as `timeout 280 Rscript x.R > x.out`; piping through grep/tail hides partial output when the job is killed.
- Don't `pkill -f script.R` from a shell whose own command line contains that name (it kills the shell).
- A sign flip of the statistic leaves the two-sided p unchanged, so use a trim-level change to test memo staleness.
- To force k finite draws, use a subject that is treated in the observed allocation (otherwise the observed statistic itself is NA).

## Confusing docs
- `?edi_numerics`: `pval_cache_resolution` has no meaning, unit or sensible range; the validator says [0, Inf], but 0 is refused at use and values >= 0.5 corrupt the CI (F4).
- `?edi_wald` (edi_randomization) `r`: "Legal values: auto, an integer >= 1", versus the class minimum of 10 (F1).
- The extending-edi vignette says InferenceCustomRand gives `compute_pval(edi_randomization())`; it does not mention that the CI also works but is orders of magnitude slower than InferenceRandCustom.
- `procedure_used()` of a result computed with `permutations` prints the whole matrix inline.
