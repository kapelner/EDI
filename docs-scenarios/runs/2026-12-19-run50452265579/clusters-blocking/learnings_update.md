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
