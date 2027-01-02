## Covered
- EDI 1.0.7 stratified cluster jackknife on DesignFixedBlockedCluster (`unit = "auto"`/`"cluster"`): SE, bias (`estimate_type = "jackknife_bc"`), jackknife-Wald CI/p with t(G - H) all match a hand-coded Wolter JKn with the r_h rescaling, to all printed digits. Checked for OLS with pretest + district, SimpleAverageDiff, logistic (InferenceIncidLogRegr) and Poisson (InferenceCountPoisson). RobustRegr and Lin run. QuantileRegr refuses the jackknife with a clear message.
- InferenceSuite on blocked-cluster with wald / jackknife-Wald / randomization requests for OLS, SimpleAverageDiff and QuantileRegr.
- Jackknife edge cases: 12 × 2 schools (1T/1C blocks → NA, the message points to "block"); districts of 2/4/4/4 schools (a 1T/1C block with only 4 blocks → the message now says "block needs at least 5 blocks", no loop); a 1-school district (it contributes 0 df, runs); df = 3 (NA, F2); 2 blocks of 3 (df 4, runs but CI ±40 when each block has one treated school); one-sided, delta, alpha = 0.1, df = "normal"/numeric overrides; missing pretest (imputed) + jackknife.
- Null coverage (500 reps, 12–60 pupils per school, ICC ≈ 0.2): 8 districts × 3 schools: jackknife 0.962, CR2 0.960. 3/3/4/4/5/5 districts: jackknife 0.962, CR2 0.952 (jackknife about 10% wider).
- prob_T = 1/3 on blocked-cluster: per-district treated counts are floor/ceiling of k/3 with the right frequencies, and the marginal is 1/3 per school.
- Main analysis vs references: OLS CR2 vs clubSandwich (est/SE/df/p/CI exact), Lin vs estimatr::lm_lin CR2 (exact). Randomization p vs hand test on `draw_ws_according_to_design()` with `statistic = "estimate"`: within MC error. Within-district cluster bootstrap SE vs a hand bootstrap: within MC error. lmer random-intercept fit for context.
- Seed behaviour: design-seed fallback for randomization p is independent of the global seed; first redraw vs realized allocation (F3).

## Not reached
- Coverage of the DesignFixedCluster jackknife-Wald at G = 20–30 (F4 covers 10 and 16). Whether `df = G - 1` is what the owner intends.
- Jackknife with the Lin estimator by hand (replicate re-centering of covariates). RobustRegr jackknife vs a hand MASS::rlm refit.
- Whether BCa on DesignFixedCluster (unblocked) works. F1 is for the blocked design only.
- Survival and ordinal outcomes with the stratified cluster jackknife.

## Workarounds
- DesignFixedCluster jackknife-Wald with few schools: pass `df = G - 1` in `edi_wald(se = edi_jackknife(unit = "cluster"), df = )` (F4).
- InferenceSuite `get_results(wide = FALSE)` gives a long table. Select inference_class/request/quantity/value/lower/upper/status/reason/n_eff, because the `procedure` column is very wide.
- `Rd2txt` of every page into a local `helptxt/` folder, then grep. This is the fastest way to find claims.
- `duplicate()` needs all responses recorded; call it after `add_all_subject_responses()`.
- DesignFixedBlocking (not blocked-cluster) still needs `equal_block_sizes = FALSE` for unequal districts.

## Confusing docs
- The cluster article still says the BCa bootstrap is NA on DesignFixedBlockedCluster, while ?InferenceJackknife describes a stratified BCa acceleration for exactly this unit (F1).
- ?InferenceJackknife: the refusal rule (a block with exactly 1 treated + 1 control) does not cover 1T + kC blocks, where deleting the lone treated school also removes the block's contrast. Simulation shows this is fine in coverage, but the stated rationale would apply to it too.
- Jackknife NA reason codes are reused for unrelated causes: `jackknife_block_size_gt_one_not_supported` for "1T/1C block" and for BCa; `jackknife_estimate_unavailable` on the CI versus `jackknife_too_few_deletion_units` on the SE.
