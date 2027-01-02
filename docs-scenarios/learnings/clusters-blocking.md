# Learnings: clusters-blocking

Appended by each weekly docs-only scenario run.

## Run 2026-11-18 (run 44358267779, 4ce2b712, ok)

## Covered
- DesignFixedCluster: unequal cluster sizes, prob_T = 1/3, numeric cluster IDs, NA cluster ID, wrong cluster_col, n = NULL (fails, F5), w_precomputed coded 1/2 (F4) and varying within clusters (F6), 3 clusters.
- DesignFixedBlockedCluster: unequal schools per district with equal pupil totals (works), unequal pupil totals (errors, F1), integer strata codes, continuous strata col (quantile bins → unequal blocks error), cluster spanning blocks (clear error), set_m() (does not help).
- InferenceContinOLS and InferenceContinLin CR2 Wald CI/p vs estimatr lm_robust/lm_lin CR2: exact match, including Satterthwaite df.
- Randomization p and CI, cluster bootstrap with every CI and p type, approximate_bootstrap_distribution_beta_hat_T with bootstrap_type NULL/within_blocks/resample_blocks, jackknife with unit auto/cluster/block/observation (cluster jackknife matches a hand-coded leave-one-school-out SE on DesignFixedCluster).
- edi_cluster_independence_warning on SimpleAverageDiff and on the OLS likelihood family; edi_cluster_col_in_model_formula_warning.

## Not reached
- Coverage simulation for blocked-cluster CR2 and randomization CI with unequal cluster sizes and few clusters per block (e.g. 2 per block).
- m-out-of-n and subsampling at the cluster level (n_units = clusters?), select_optimal_m_out_of_n_bootstrap, Bayesian bootstrap on cluster designs.
- Non-continuous outcomes on cluster designs (incidence, count, survival) and their independence warnings.
- InferenceSuite on a cluster design; DesignFixedCustom as a route to blocked-cluster randomization with unequal blocks.
- Whether compute_rand_* caches across different `r` or `delta` the way the bootstrap caches across bootstrap_type (F2).

## Workarounds
- Unequal blocks in a blocked-cluster trial: randomize within blocks in base R and declare DesignFixedCluster + w_precomputed (the re-randomization then ignores the blocks), or build data with equal pupils per block.
- Use a new inference object for each bootstrap_type and for the reported bootstrap CI (F2).
- Help text was read with tools::Rd2txt on the installed Rd database (help pages only).

## Confusing docs
- ?DesignFixedBlockedCluster: no mention of the equal-block-size requirement or that the jackknife is NA; the error message points to DesignFixedBlocking arguments.
- ?InferenceJackknife: the legal `unit` values ("auto", "cluster", "block", "observation") are not listed; "For blocking designs, this uses leave-one-block-out", but on DesignFixedBlockedCluster "auto" resolves to "cluster" (then NA).
- ?DesignFixedBlocking says "Changed in 1.0.5" while the installed package reports 1.0.4.
- compute_bootstrap_confidence_interval/pval have no bootstrap_type argument, so "resample_blocks" only reaches them through the cache (F2).
- ?InferenceContinOLS Description says SEs are "closed-form OLS variance under homoskedastic errors"; the CR2 switch on cluster designs is only in the design pages and the article.

## Run 2026-11-28 (run 46127655814, 4adb1f1d, ok)

## Covered
- DesignFixedBlockedCluster with unequal block sizes (now works), odd cluster counts per block (random rounding checked over 2000 redraws), `seed` reproducibility, `n = NULL`.
- CR2 OLS/Lin with district fixed effects vs estimatr and clubSandwich: exact. Randomization p vs a hand-coded test from `draw_ws_according_to_design()`: agree within MC error.
- m-out-of-n and subsampling on cluster designs: n_units = clusters, default m = b = floor(G^0.7), valid range max(5, p_eff + 2) to floor(G/2), enforced with a clear error.
- Bayesian bootstrap weighting_unit_type NULL / within_blocks / resample_blocks on the blocked-cluster design (cluster weights, correct) and on DesignFixedCluster (pupil weights, F1).
- Randomization bootstrap (BRT) p and CI on both cluster designs: run, about 40 s for a CI at B = 200.
- InferenceSuite on DesignFixedCluster: results_table columns regime / n_eff / size_order (F3), combined evidence.
- Incidence outcome on cluster designs: Wald warns, bootstrap works, randomization test errors (F4/F5); also errors on plain DesignFixedBlocking.
- w_precomputed that is cluster-constant but impossible under the blocked design (F2).

## Not reached
- Coverage simulation of the Bayesian bootstrap on DesignFixedCluster (expected well under 95%) and of the CR2 / randomization CI with 2 clusters per block.
- Count and survival outcomes on cluster designs; InferenceIncidCMH and InferenceIncidExtendedRobins on DesignFixedBlockedCluster.
- select_optimal_m_out_of_n_bootstrap / select_optimal_b_subsampling on clusters; subsampling_type = "resample_blocks".
- Whether `calibrated` and `prepivoted` bootstrap CIs are meant to be identical (they were at B = 25).
- Randomization CI with `delta` / `alternative` on cluster designs; prob_T != 0.5 on the blocked-cluster design.

## Workarounds
- For a binary outcome on a cluster design, a randomization test has to be hand-coded from `des$draw_ws_according_to_design()` (F4).
- On DesignFixedCluster use the cluster bootstrap or jackknife, not the Bayesian bootstrap (F1).
- Double-bootstrap CI types (prepivoted / calibrated / double-bootstrap) cost about B^2 fits: B = 25 already takes about 80 s on this 690-row design, so keep B tiny or skip them.

## Confusing docs
- ?InferenceBayesianBootstrap: says NULL means "the usual subject-level Bayesian bootstrap" for non-blocking designs without saying whether DesignFixedCluster counts as one; `compute_estimate_with_bootstrap_weights` implies cluster weights.
- ?InferenceJackknife cites "since EDI 1.0.6" and "v1.0.6-TODO-..." behaviour while the installed version is 1.0.5.
- `InferenceSuite$run_all_inference()` requires screen or html to be TRUE, so there is no silent mode; html = TRUE "auto-opens" a report.
- The cluster warning on DesignFixedBlockedCluster recommends `unit = "cluster"` for the jackknife, which this design does not support (still the known f3 loop).

## Run 2026-12-19 (run 50452265579, e2de5c19, ok)

## Covered
- EDI 1.0.6 unified verbs (`compute_*(procedure = edi_*())`) on DesignFixedBlockedCluster with 24 schools of 12–60 pupils in 6 districts of 3/3/4/4/5/5 schools (odd counts → random rounding), plus 12 districts × 2 schools, plus DesignFixedCluster with prob_T = 1/3.
- Jackknife units on blocked-cluster: auto/cluster/observation → NA with a clear warning pointing to "block". "block" with 6 districts works and matches hand leave-one-district-out exactly. "observation_within_block" gives a non-cluster SE silently (F1). Block jackknife-Wald size with 6 blocks is 0.10–0.125 (F8).
- Wald SE vocabulary on cluster designs vs clubSandwich/sandwich/dfadjust: CR0/CR0a/CR0b/CR1/CR2/CR2a/CR2b/CR3 and df bell_mccaffrey/clusters/imbens_kolesar/normal/residual all exact. HC4 is refused. HC0–HC3/classical are accepted silently (F5). `class_default` on OLS = CR2 (F4).
- Poisson count outcome on a blocked-cluster design: CR2/CR0/CR1 match clubSandwich/vcovCL exactly. LR test → NA with an explicit reason (`count_likelihood_asymp_block_size_gt_one_not_supported`).
- RobustRegr (`method = "M"`) and QuantileRegr default to CR1 + t(G - 1) on cluster designs (F7). The rlm M estimate and the cluster sandwich match a hand-coded Huber sandwich.
- Randomization: CI inversion (p at the CI ends = 0.05), one-sided p's, delta ≠ 0, alpha 0.10/0.01, seed reproducibility (.Random.seed untouched, same result under a different global seed). Exact enumeration on DesignFixedCluster matches hand `combn` enumeration. Refused on blocked-cluster even with fixed counts (F3).
- Bootstrap resample = within_blocks / resample_blocks, types percentile/basic/bca (NA with a clear warning)/studentized with se = CR2/HC2/auto, symmetric-percentile-t. Subsampling and m-out-of-n with both resample values. The Bayesian bootstrap within_blocks matches hand Dirichlet weights per school within district (SE 1.91 vs 1.85).
- `set_m()` relabel accepted, other partitions refused (as documented). NA cluster id / NA district messages (F6). Missing response refused with a clear message.
- InferenceSuite with procedures = list(wald, randomization, jackknife-Wald) on a blocked-cluster design (F9, F10).
- Null-size simulation (1000 reps, 6 unequal districts): CR2 0.045, randomization (r = 199) 0.034, block jackknife 0.10 (normal) / 0.064 (t5). 12×2 design (200 reps): CR2 0.055, randomization 0.04.

## Not reached
- DesignFixedCustom as a route to blocked-cluster randomization; InferenceIncidCMH / ExtendedRobins on blocked-cluster.
- Survival and ordinal outcomes on cluster designs.
- Coverage of the cluster bootstrap percentile CI with 2 clusters per block (each within-block resample has a 50% chance of a degenerate block).
- Whether the randomization bootstrap (BRT) resamples clusters or pupils on cluster designs (?InferenceRandBootstrap describes subject rows only; see summary).
- prepivoted/calibrated/double-bootstrap at realistic B on cluster designs (too slow here).

## Workarounds
- Jackknife-Wald with few blocks: pass `df = G_blocks - 1` explicitly inside `edi_wald(se = edi_jackknife(unit = "block"), df = )`.
- Naive (independence) OLS SE on a cluster design: `se = "classical"`, not `"class_default"` (F4).
- The jackknife p-value/CI must be spelled `edi_wald(se = edi_jackknife())`. `edi_jackknife()` alone works only for `compute_se()` (F10).
- Subclass constructors (e.g. InferenceContinOLS$new) have no `seed` argument even though ?Inference's `new()` does. Use `$set_seed()`.
- Rendering help with `tools::Rd2txt(tools::Rd_db("EDI")[[...]])` is still the fastest way to read the pages.

## Confusing docs
- ?DesignFixedCluster / cluster article / ?edi_wald disagree with the class pages on which classes are cluster-robust by default (F7), and on what `class_default` means for OLS (F4). ?InferenceContinOLS contradicts itself ("model-based SE" vs "CR2 only on cluster designs").
- ?edi_wald `enumeration`: "blocks or clusters with a fixed number treated" does not say blocked-cluster designs are excluded (F3).
- ?InferenceJackknife: the stratified units switched to t references because of under-coverage, but the unstratified "block" unit keeps the normal reference even at 5 df (F8).
- ?InferenceRandBootstrap says nothing about cluster designs (it describes resampling n subject rows), while the ?InferenceContinOLS validity table says rand_bootstrap's effective n is the number of clusters.

## Run 2027-01-02 (run 53267381260, 43174cd4, ok)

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
