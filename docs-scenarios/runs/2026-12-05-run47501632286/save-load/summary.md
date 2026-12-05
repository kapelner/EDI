# Summary: save-load (2026-12-05, EDI 1.0.5)

## What I set out to do
A careful applied statistician running a sequential trial across machines wants three things. First, the allocation after a save and restore must be the allocation the protocol's seed defines, whatever machine or session resumes it. Second, the trial file must refuse bad data instead of absorbing it silently. Third, the final analysis on the restored object must match a standard reference. Scenario: `DesignSeqOneByOneAtkinson` (continuous, n = 50, seed 7041, covariates age / female / bmi simulated with base R, seed 20261205). Enroll 30 subjects in one `Rscript`, save with the article's temp-file-plus-rename pattern and `saveRDS(version = 2)`, then continue to 50 in a second fresh `Rscript` with a different global RNG state, add responses (strong effect 1.5, and a null effect), and analyze in a third session.

## What I finished
- **Main trial** (`analysis.R data|A|B|U|final`): the resumed allocation is identical to an uninterrupted in-memory run that makes `runif()` calls between assignments (0 of 50 differ). `check_experiment_completed()` is TRUE.
  - Strong effect: `InferenceContinOLS` estimate 2.169035, 95% CI [1.045049, 3.293022], p = 0.000331. This equals `lm(y ~ w + age + female + bmi)` to all 6 printed digits.
  - `InferenceContinLin`: estimate 2.203462, CI [1.117137, 3.289787]. This equals `lm(y ~ w * centered X)` with `sandwich::vcovHC(type = "HC2")` and t quantiles, to all printed digits.
  - Randomization p (r = 499, `set_seed(1)`) = 0.004.
  - Null effect on the same restored allocation: estimate 0.669 (= lm), CI [-0.455, 1.793], p = 0.237, randomization p = 0.260.
  - The bootstrap CI is refused (known f1; see below).
- **Randomization inference across a save and restore**: the p-value and CI with no inference seed (falls back to the design seed), with `set_seed(1)`, after `clear_randomization_cache()`, and from a saved and restored inference object are all identical across sessions. Different inference seeds give different p-values, and a design seed equal to the inference seed gives the same p-value. The caller's stream is untouched. On an unseeded design the permutation cache travels inside the saved file, as `?Inference$set_seed` says.
- **`InferenceSuite$run_all_inference()`** on the restored design versus the uninterrupted design (`set.seed(1)` before each): all estimates, SEs, p-values and messages are identical. Only `fit_secs` differs.
- **KK21 across a fresh-session restore**, with incidence, count (`count_use_speedup` TRUE/FALSE), proportion with exact 0/1 values (`proportion_use_speedup` TRUE/FALSE), and survival with right censoring and with interval censoring before the save (`survival_use_speedup_for_no_censoring` TRUE/FALSE): `get_w()`, `get_block_ids()` and `get_iteration_weights()` are identical to the uninterrupted run in all 7 configurations.
- **Fixed designs** (`DesignFixediBCRD`, `DesignFixedBernoulli`, `DesignFixedGreedy`) saved after `assign_w_to_all_subjects()` and restored before responses in a fresh session: `w` is kept, a repeated `assign_w_to_all_subjects()` gives the same `w`, and OLS equals `lm`. The documented "first redraw equals the realized allocation" holds (`draw_ws_according_to_design(3)[,1] == w`).
- **Covariate-layout drift after a restore**: reordered columns are matched by name (fine), integer to 2.5 is refused clearly, logical to numeric is converted, a factor arriving as character is converted, and a new factor level is accepted. Renamed, extra or missing columns are silently absorbed (**F1**).
- **Seed validation**: fractional, negative, too-large, character, NA and length-2 seeds are all refused with clear checkmate messages. `7041` and `7041L` give the same allocation.
- **`missingness_method` with an NA covariate after a restore**: `"impute"` adds `x2_is_missing`, `"drop_column"` drops `x2` for every subject, and `"error"` refuses the subject and leaves `t` unchanged.
- **RNG kind on the resuming machine** (**F3**). **Inference constructor `seed`** (**F2**). **`DesignFixedOptimal` with a custom objective across a reload** (**F4**).

## New findings (details in findings.md)
- F1: renamed, extra or missing covariate columns are silently added as new covariates, which changes later allocations and the estimate.
- F2: the `seed` argument of the inference constructor is documented but rejected by every concrete class.
- F3: a resumed seeded design depends on the session's `RNGkind()`, so its allocation changes silently under L'Ecuyer-CMRG.
- F4: a `DesignFixedOptimal` custom objective from a source string does not recompile after reload, and both forms give a bare "external pointer is not valid".

## What I could not do, and why
- The major-version mismatch warning, and self-initialisation of `edi_version_created` on objects saved before that field existed. Both need an object stamped by another EDI version, and changing the stamp needs private access, which the rules forbid.
- Whether `pocock_simon_redraw_w_cpp` really errors under a non-Mersenne-Twister `RNGkind()`, as the reproducibility vignette says. A PocockSimon randomization p-value under L'Ecuyer-CMRG returned 0.58 with no error, but the docs do not say whether that function is on this code path, so I did not report it.
- A bootstrap CI for the main (Atkinson) analysis: refused, see known f1.

## Places I had to guess
- That a resuming machine with a non-default `RNGkind()` is in scope for the "continues exactly, with no user code" promise (F3). I decided yes, because nothing in `?Design` or the article qualifies it.
- That `?Inference`'s `seed` argument is meant to be usable on concrete classes, since the vignette also says "or constructor `seed`" (F2).
- Comparing EDI's randomization p-value to custom permutations from `draw_ws_according_to_design(r + 1)[, -1]` gave a match for iBCRD and Greedy but not for Bernoulli (0.01 vs 0.04). The docs do not promise that construction, so I did not report it.

## Known findings re-checked
- `ds-save-load-44883784401-f1` (filed): still reproduces. The bootstrap CI fails with "This method is not supported for DesignSeqOneByOne designs." on Atkinson, Efron, iBCRD, Urn, SPBR and KK14, and works only on Bernoulli. `capabilities()` correctly leaves out `nonparametric_bootstrap` for those designs.
- `ds-save-load-44883784401-f2` (closed): fixed. `clone(deep = TRUE)` of SPBR, PocockSimon and RandomBlockSize no longer shares state: the original and the clone both match the uninterrupted run.
- `ds-save-load-44883784401-f3` (closed): fixed. After a restore, a text value of a numeric covariate is converted (the column stays numeric and the allocation is unchanged). `"1.7a"` is refused with an error naming the column, and `t` is unchanged. Final estimate and CI are finite.
- `ds-save-load-44883784401-f4` (dismissed): not re-argued. The package now reports 1.0.5, and the docs' wording is "first release after 1.0.4".
- `ds-save-load-44883784401-f5` (closed): fixed. Subject n + 1 is refused ("DesignSeqOneByOneBernoulli: all n = 4 subjects have already been added; subject 5 cannot be enrolled."), in memory and after a restore.

## Cross-check packages
`stats::lm` and `sandwich` were available and used. `survival`/`MASS` were not needed this run, because survival and count were tested for allocation identity only.
