# Summary: clusters-blocking, EDI 1.0.7, run 2027-01-02

## What I set out to do
A reading-program trial: 24 schools of 12–60 pupils (748 pupils), in 6 districts of 3/3/4/4/5/5 schools, randomized by school within district. The outcome is an end-of-year reading score with a school random effect (sd 5), pupil noise (sd 10) and a pretest covariate; the true effect is 4 points, plus a null version. A careful applied statistician reporting this to a journal wants:
- an adjusted effect estimate with a cluster-robust small-sample CI and p-value (CR2 + Satterthwaite df);
- a design-based randomization test that re-randomizes schools within districts;
- a resampling check at the school level (cluster bootstrap and jackknife);
- evidence that these hold their nominal size with this few, unequal clusters.

Since the last run the code and docs of the jackknife changed. On DesignFixedBlockedCluster there is now a stratified leave-one-school-out jackknife with a t(G − H) reference. That was the main target.

## What I finished (`analysis.R`, plus the `s*.R` scratch scripts)
- **Design:** DesignFixedBlockedCluster with `n = NULL`, unequal districts and schools, `seed`. Redraws are cluster-constant. Per-district counts are floor/ceiling of k/2 with a marginal of 1/2. With `prob_T = 1/3`: counts are floor/ceiling of k/3 with the right frequencies, and the marginal is 1/3.
- **OLS (pretest + district) CR2:** matches clubSandwich exactly (estimate 2.87343, SE 1.86998, df 13.54, p 0.14742, CI [−1.1501, 6.8970]).
- **Lin CR2:** matches `estimatr::lm_lin` exactly (2.90170 / 1.70105 / p 0.11953, df 9.781).
- **Randomization:**
  - p = 0.138 (score statistic) and 0.148 (estimate statistic); a hand test with the design's own draws gives 0.1565, within MC error.
  - The randomization CI [−1.146, 6.674] inverts correctly: p at the upper end = 0.046.
  - One-sided p-values are consistent.
  - The design-seed fallback does not depend on the global seed.
- **Cluster bootstrap:**
  - Within-district SE 1.881 vs a hand bootstrap SD of 1.948 (within MC error). Percentile CI [−0.878, 6.359].
  - `resample_blocks` gives SE 1.42. This is the whole-district bootstrap and is not recommended with 6 districts.
- **Stratified cluster jackknife (new):**
  - SE, `jackknife_bc` estimate, CI and p with t(18) match my hand-coded Wolter JKn with the r_h rescaling to all printed digits.
  - The match holds for OLS, SimpleAverageDiff, logistic (log-OR) and Poisson (log-RR) on the blocked-cluster design.
  - One-sided, delta, alpha and df overrides work. Missing pretest (imputed) works.
  - NA cases behave as documented, each with a warning: a 1T/1C block, df < 4, and `"observation"`.
- **DesignFixedCluster:**
  - The unstratified cluster jackknife matches a hand leave-one-school-out jackknife (SE 1.7908, normal reference, as documented).
  - CR2 matches clubSandwich (1.72445, df 18.9).
- **Null coverage (500 reps each):**
  - 8 districts × 3 schools: jackknife 0.962, CR2 0.960.
  - 3/3/4/4/5/5 districts: jackknife 0.962, CR2 0.952.
  - The new jackknife is well calibrated here, including blocks with a single treated school.
- **lmer random-intercept model**, outside EDI, for context: estimate 2.58, SE 1.91, in line with the design-based results.

**Reported result (effect-4 data set):** OLS adjusted for pretest and district, estimate 2.87 points, 95% CR2 CI [−1.15, 6.90], p = 0.147. The randomization p = 0.138, and the stratified jackknife CI is [−1.52, 7.71]. With 24 schools the trial cannot separate a 4-point effect from 0. That is the honest report, not a software problem.

## New findings (findings.md)
- F1: The BCa bootstrap on blocked-cluster says it cannot use the cluster jackknife, which works on the same object (false message).
- F2: The too-few-df jackknife warning talks about a normal reference on a t-reference procedure, and the reason codes differ between the SE and the CI (false message).
- F4: On DesignFixedCluster the cluster jackknife-Wald uses a normal reference and under-covers: 0.903 at G = 10 (600 reps) and 0.917 at G = 16 (400 reps). With t(G − 1) it covers 0.938 and 0.940, CR2 0.942 and 0.938. The blocked design's version uses t (inconsistency).
- F3: `?Design` says the first redraw under the design seed is the realized allocation. This does not hold on DesignFixedBlockedCluster or DesignFixedBlocking (false docs).

## Known findings re-checked
- `ds-clusters-blocking-44358267779-f3` (warning loop): improved. The cluster warning now points to `edi_jackknife(unit = "cluster")`, which now works on blocked-cluster. When it is NA (a 1T/1C block) it points to `"block"`, and with fewer than 5 blocks it says `"block"` needs 5 blocks and recommends randomization. No loop.
- `ds-clusters-blocking-46127655814-f1` (Bayesian bootstrap pupil weights on DesignFixedCluster): still reproduces. SD 0.729 vs a hand pupil-level Dirichlet SD of 0.747 and a cluster-level SD of 1.58, with no warning.
- `ds-clusters-blocking-46127655814-f2` (impossible `w_precomputed` accepted): still accepted, but inference now warns `edi_treatment_not_identified_warning` (treatment aliased with districtD6).
- `ds-clusters-blocking-50452265579-f1` (`observation_within_block` ignores clusters): still silent (t(882), no warning). `?DesignFixedBlockedCluster` now documents that it ignores the clusters.
- `ds-clusters-blocking-50452265579-f3` (exact enumeration refused on blocked-cluster): still refused, same message.
- `ds-clusters-blocking-50452265579-f4` (`class_default` on OLS): `se = "class_default"` gives 2.225 vs `"classical"` 0.774 on the same fit. It is still not the independence SE the docs describe.
- `ds-clusters-blocking-50452265579-f5` (HC2 accepted silently on a cluster design): still reproduces, t(671.6), no warning.
- `ds-clusters-blocking-50452265579-f6` (NA cluster id): still "missing value where TRUE/FALSE needed".
- `ds-clusters-blocking-50452265579-f8` (block jackknife normal reference): still `reference: normal` with 6 blocks. The unstratified cluster jackknife on DesignFixedCluster also uses a normal reference (documented); see the coverage note below.
- `ds-clusters-blocking-50452265579-f9` (suite reports a class SE for a jackknife request): still reproduces. For InferenceContinQuantileRegr the `jk` request's `se` row shows the CR1 SE 1.633 with status "ok", while its pval/ci rows are "refused / not_offered".
- `ds-clusters-blocking-46127655814-f3` (suite validity columns): changed form. Wald rows now show `n_eff = "n_clusters = 24"` (CR2 is now the default, so that is right). The randomization rows, which re-randomize schools, show `n_eff = "n = 888"` (pupils). The same inconsistency now runs the other way.
- `ds-clusters-blocking-50452265579-f10` (`compute_pval(procedure = edi_jackknife())` message): still reproduces.

## What I could not do / guesses
- I decided that blocks with one lone treated school (1T + kC), which the jackknife does not refuse, are not a finding. The coverage simulation (0.962) shows no harm.
- I did not hand-check the Lin or RobustRegr jackknife (replicate re-centering is not documented in enough detail to reproduce). I only checked that they run.
- The `draw_bootstrap_indices()` method mentioned in the design pages is not in their public method lists, so I checked the cluster bootstrap only through its SE against a hand bootstrap.
- All cross-check packages were installed (clubSandwich, sandwich, estimatr, lme4, dfadjust).
