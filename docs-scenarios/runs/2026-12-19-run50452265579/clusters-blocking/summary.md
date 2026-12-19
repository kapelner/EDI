# Summary: clusters-blocking (EDI 1.0.6), 2026-12-19

## What I set out to do
I analyzed a school-randomized reading trial the way it would be written up for a journal. The trial has 24 schools of 12–60 pupils (933 pupils), blocked by district: 6 districts with 3, 3, 4, 4, 5 and 5 schools, so the odd counts force random rounding. The outcome is a test score with a pretest covariate, a school random effect (SD 8) and pupil noise (SD 15), so ICC ≈ 0.2. I ran it with a true effect of 6 and with a null effect. A careful applied statistician would want:
- an assignment that randomizes whole schools within districts;
- a primary covariate-adjusted estimate with a cluster-robust small-sample CI and p-value (CR2 with Satterthwaite df);
- design-based sensitivity analyses: the randomization test and CI, the cluster bootstrap and the cluster/block jackknife;
- cross-checks against standard packages;
- evidence that the procedures hold their size with few clusters per block.

## What I finished
- **Design.** `DesignFixedBlockedCluster` with `n = NULL`, `seed`, unequal school and district sizes, `prob_T = 0.5` and `1/3`. The random rounding is fair: over 4000 redraws, districts of 3 schools treated 1 or 2 schools about half the time each, and every school's treatment probability was 0.32–0.35 under `prob_T = 1/3`. I also used `DesignFixedCluster` (unblocked, `prob_T = 1/3`), 12 districts × 2 schools, and 4 × 4 equal districts. `set_m()` behaves as documented. Cluster-varying and 1/2-coded `w_precomputed` are now refused.
- **Primary analysis (`analysis.R`).** OLS on treatment + district + pretest with CR2 and Bell–McCaffrey df. Effect 6: estimate 6.317, 95% CI [0.684, 11.950], p = 0.0307 on t(13.15). Null: 0.317, [-5.316, 5.950], p = 0.905. Sensitivity: Lin CR2; randomization (r = 1999) CI [0.15, 12.37], p = 0.042; within-district cluster bootstrap (percentile, B = 999) [1.05, 11.98], p = 0.034; leave-one-district-out jackknife with t(5): [0.41, 12.35], p = 0.040. Every CI contains its estimate (the jackknife CI is centred at the bias-corrected estimate, as documented) and every p-value lies in [0, 1]. No NA, NaN or Inf appeared without an explanation.
- **Cross-checks, all exact to 6+ digits:**
  - OLS CR2 SE, df, p and CI vs clubSandwich (`coef_test`/`conf_int`) and estimatr `lm_robust`.
  - Lin vs `estimatr::lm_lin` CR2.
  - CR0/CR0b/CR1/CR3 vs clubSandwich and `sandwich::vcovCL`.
  - df `imbens_kolesar` and `bell_mccaffrey` vs `dfadjust::dfadjustSE`; `clusters` vs t(G - 1) by hand.
  - SimpleAverageDiff CR2 vs clubSandwich on `lm(y ~ w)`.
  - Poisson CR2/CR0/CR1 vs clubSandwich and vcovCL.
  - RobustRegr M-estimate vs `MASS::rlm`, and its CR0 vs a hand-coded Huber cluster sandwich.
  - Cluster jackknife on `DesignFixedCluster` and block jackknife on the blocked design vs hand leave-one-out.
  - Exact randomization p on `DesignFixedCluster` vs hand `combn` enumeration. A full hand enumeration of a 4 × 4 blocked design passed as `permutations` reproduces EDI's p exactly (two-sided = smaller tail doubled, as `?InferenceRand` says).
  - The Bayesian bootstrap `within_blocks` SE vs hand Dirichlet weights per school within district (MC agreement).
- **Simulations under the null:**
  - 1000 reps, 6 unequal districts: CR2 0.045, randomization (r = 199) 0.034, block jackknife 0.100 with its normal reference (0.064 with t(5)), jackknife CI coverage 0.90.
  - 12 districts × 2 schools (200 reps): CR2 0.055, randomization 0.04.
  - Randomization bootstrap (BRT), 150 null reps: size 0.013. With effect 8, power was 0.24 against 0.57 for CR2 and 0.51 for randomization. The BRT is very conservative on this cluster design. `?InferenceRandBootstrap` describes resampling "n subject rows" and says nothing about clusters, while the OLS validity table lists rand_bootstrap's effective n as the number of clusters. I could not tell from the docs which it does. I recorded this as a docs gap in learnings rather than as a finding, because the BRT page openly says its validity is an open question.
- **Also exercised:** bootstrap `resample = within_blocks/resample_blocks`, types percentile/basic/bca/studentized/bootstrap-t/symmetric-percentile-t with `se = CR2/HC2/auto`; subsampling and m-out-of-n with both resample values; one-sided and `delta ≠ 0` randomization and bootstrap p-values; CI inversion (p at each CI end = 0.05); seed reproducibility (`.Random.seed` untouched, same answer under a different global seed); InferenceSuite with Wald, randomization and jackknife-Wald requests; incidence (logit, risk difference) and count outcomes on blocked clusters; NA cluster id, NA district, NA response.

## New findings (details in findings.md)
F1 silent non-cluster `observation_within_block` jackknife; F2 spurious cluster warning on the randomization CI; F3 exact enumeration refused on blocked-cluster; F4 `class_default` is CR2 on OLS, contrary to the docs; F5 HC0–HC3/classical silent on cluster designs; F6 unhelpful NA-cluster/NA-strata messages; F7 RobustRegr/QuantileRegr are cluster-robust by default, contrary to the overview docs; F8 block jackknife-Wald with a normal reference at 5 df rejects at 10–12.5%; F9 InferenceSuite substitutes the CR1 SE for a refused jackknife; F10 misleading message for `edi_jackknife()` in `compute_pval`/`compute_ci`; F11 cluster-breaking `permutations` accepted.

## What I could not do, and why
- Double-bootstrap CI types on the blocked-cluster design. A first run at B = 39 was stopped at its 10-minute limit. At B = 19, `prepivoted` and `calibrated` each took about 4.5 minutes and gave the identical interval [0.899, 11.167]. `double-bootstrap` did not finish before my 580 s timeout, so it is untested.
- `DesignFixedCustom` is documented as "intentionally not exported", so I did not use it as a route to blocked-cluster randomization.
- `InferenceIncidCMH`/`InferenceIncidExtendedRobins` refuse this design because it has unequal pupils per district (documented in ?DesignFixedBlocking), so I did not test them further.
- lmerTest is not installed. A mixed-model comparison was not needed, since EDI has no cluster random-effect analysis (the article says so).

## Places I had to guess
- I took the article's sentence "A Wald, score, likelihood-ratio or parametric-bootstrap result that treats subjects as independent says so with a warning" as a general contract. It is the basis of F1 and F5.
- I read "blocks or clusters with a fixed number treated" in `?edi_wald` as covering a blocked-cluster design whose blocks all have an even number of clusters (F3).
- I used a significance level of 0.05 and r/B of about 1000–2000 for reported numbers. I used r = 199 in the simulations for speed.
- `InferenceContinOLS$new()` has no `seed` argument even though `?Inference`'s `new()` lists one. I used `$set_seed()` and did not report this, because the subclass page shows its own signature.

## Known findings re-checked
- `ds-clusters-blocking-44358267779-f1` (closed): unequal block sizes now work on DesignFixedBlockedCluster; not reproduced.
- `ds-clusters-blocking-44358267779-f3` (filed): behaves differently. On a blocked-cluster design the jackknife NA warning now says `use unit = "block"`, which works with at least 5 districts (6 here: SE matches hand). But SimpleAverageDiff's `edi_cluster_independence_warning` on DesignFixedBlockedCluster still recommends `edi_jackknife(unit = "cluster")`, which returns NA there. The circle is broken only when there are 5 or more blocks, and the block test is then over-sized (F8).
- `ds-clusters-blocking-44358267779-f4` (closed): 1/2-coded `w_precomputed` is now refused ("must contain only 0 (control) and 1 (treatment)"); not reproduced.
- `ds-clusters-blocking-44358267779-f5` (closed): `n = NULL` works on both designs; not reproduced.
- `ds-clusters-blocking-44358267779-f6` (closed): within-school varying `w_precomputed` is now refused with a clear message; not reproduced.
- `ds-clusters-blocking-44358267779-f7` (closed): not reproduced for `prepivoted` and `calibrated`. At B = 19 both return the finite interval [0.899, 11.167], identical to each other. `double-bootstrap` timed out, so it is not re-checked. `bca` on the blocked-cluster design returns NA with a clear reason (`jackknife_block_size_gt_one_not_supported`) and advice to use percentile.
- `ds-clusters-blocking-46127655814-f1` (open): still reproduces. On DesignFixedCluster the Bayesian bootstrap SE is 1.18 against 3.86 for the cluster bootstrap (CR2 3.4), p = 0.002, no warning. On the blocked-cluster design, `within_blocks` weights are per school (it matches a hand Dirichlet-per-school SE).
- `ds-clusters-blocking-46127655814-f2` (open): still reproduces. A cluster-constant `w_precomputed` that treats only districts D5 and D6 is accepted silently on DesignFixedBlockedCluster.
- `ds-clusters-blocking-46127655814-f3` (open): still reproduces in a new form. InferenceSuite reports `n_eff = "n_clusters = 24"`, regime asymptotic, for the leave-one-district-out jackknife-Wald, which has only 6 deletion units.
- `ds-clusters-blocking-46127655814-f4` (open): behaves differently. The randomization p for an incidence outcome on DesignFixedBlockedCluster now runs (InferenceIncidLogRegr, score statistic, p = 0.01 vs CR2 0.0088 and a hand estimate-statistic test 0.0065).
- `ds-clusters-blocking-46127655814-f5` (open): behaves differently. `type = "Zhang"` is now refused with a clear registry message ("the class registry lists "standard""; reason `zhang_incidence_randomization_not_met`), not the false "only supported for incidence" message.
