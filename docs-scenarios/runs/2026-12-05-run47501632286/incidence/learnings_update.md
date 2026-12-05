## Covered
- iBCRD with unequal arms (`prob_T = 0.6`, 90/60), rare events and a zero cell: every RD/OR/RR class, cross-checked against DescTools, lm+HC0, glm, fisher.test and the deviance LRT.
- `set_testing_type("lik_ratio")` on LogRegr, BinomialIdentity, LogBinomial and ModPoisson on zero-cell data, following the separation-warning advice. GComp has no `set_testing_type`.
- `compute_lik_ratio_bootstrap_two_sided_pval` / `_confidence_interval` (LogRegr `model_formula = ~ 1`) on rare and zero-cell data.
- DesignFixedBlocking with `strata_cols = "site"`:
  - equal 3x50 blocks with an integer site and one all-zero block: CMH matches the documented formula, stratified ExactFisher = `mantelhaen.test(exact = TRUE)`;
  - unequal 40/50/60 blocks with a factor site and `equal_block_sizes = FALSE`: CMH and ExtendedRobins refuse at `$new()`.
- DesignSeqOneByOneKK14 (67 pairs + 16 reservoir): Zhang with all three `combination_method`s reproduced by hand at many `delta`s; ExactBinomial (central p at `delta = -1`); matched ExactFisher; all of these also with a zero cell.
- Bernoulli: Zhang CI vs `exact2x2(tsmethod = "minlike")`. EDI's bound is the exact p = 0.05 point; exact2x2's is slightly conservative.
- Bayesian bootstrap (types percentile/basic/wald/bca), m-out-of-n, subsampling, jackknife, and nonparam bootstrap percentile on a 1-event arm.
- Missing covariate (imputation adds an `age_is_missing` column; LogRegr = glm on `get_X_imp()`); `model_formula = ~ 1` and `~ age`.

## Not reached
- ExtendedRobins SE verification: the formula is only "Azriel et al. 2026 Eq. 12-13", which is not in the help page.
- InferenceSuite on DesignFixedBlocking / KK14, and on unequal blocks where CMH/ER refuse.
- `DesignSeqOneByOneSPBR` / `RandomBlockSize` with ExactFisher; KK21 / Efron / Atkinson designs with Zhang.
- `weighting_unit_type` for the Bayesian bootstrap on blocked/matched designs; `bootstrap_type = "resample_blocks"`.
- Whether the Zhang CI ever comes back empty (`exact_ci_empty_acceptance_set`): this needs pairs and a reservoir that point in opposite directions.

## Workarounds
- KK structure: `des$get_block_ids()` gives the pair id, with 0 for reservoir subjects (undocumented getter). `des$get_matching_cluster_ids()` gives singletons unique ids.
- Signatures of inherited resampling methods show as `...` in `formals()`. Render `InferenceNonParamBootstrap`, `InferenceBayesianBootstrap`, `InferenceParamBootstrap` and `InferenceJackknife` with Rd2txt to see the real arguments.
- To get blocks as dummies in the regression classes, pass the site as a factor/character column (an integer code enters linearly; see F3).
- The "percentile" Bayesian-bootstrap p-value equals `2*min(mean(d - mean(d) >= est), mean(d - mean(d) <= est))`.

## Confusing docs
- `?InferenceIncidExtendedRobins` `compute_asymp_confidence_interval()`: the text under a CI method describes the randomization *p-value* contract, plus internal history ("pre-migration old-ladder behavior", "golden test", "stale copy of the old InferenceRand pin").
- `?InferenceIncidCMH`: `compute_asymp_confidence_interval()` opens with "Two-sided randomization p-value ..." before describing the Wald CI. The SE formula says n_B is "the (common) block size", which is right because unequal blocks are refused, but this is stated only on `?DesignFixedBlocking`.
- `?InferenceParamBootstrap`: the LR-bootstrap CI is "seeded with the Wald interval". On separated data that seed is about ±20 000, which explains F7's +514 bound.
- `?DesignFixedBlocking`: the "Before EDI 1.0.6" and "since EDI 1.0.6" notes appear in the installed 1.0.5.
