## Covered
- New tie rules in KK14/KK21 matching (changed Rd): equal grid distances go to the earliest reservoir subject in both arrival orders; relative differences of 2e-10 count as a tie, 2e-6 do not. This holds on the KK14 rule and on the KK21 weighted path.
- `get_matching_cluster_ids()` with the default and with a custom `m_vec` (bad inputs accepted, F2). `get_matching_cluster_ids()` used as clubSandwich CR2 clusters reproduces `InferenceContinOLS` and `InferenceAllSimpleAverageDiff` on KK designs exactly.
- `add_one_subject()` + `assign_wt()` as a two-step alternative: broken (F3).
- n = NULL: matching starts at t = p + 3; `lambda = 0` gives no pairs; the reservoir coin is fair over 150 seeds; a character covariate gives same-sex pairs; redraws keep the pairs; Efron p = 1 redraws keep imbalance <= 1.
- Pair-preserving interim via `DesignFixedBinaryMatch(m = )` on the complete pairs only (no reservoir); KKOLSOneLik and IVWC both run on it.
- Randomization CI/p duality for KKOLSOneLik on KK14 (p = 0.05 at both endpoints); the auto statistic for the CI resolves to "score".
- Bai TKK14 vs TKK21 resolved: they are identical by construction in practice (F4).

## Not reached
- The cutoff-tie rule ("a smallest distance within tolerance of the cutoff counts as no match"); it needs an exact T^2 = cutoff case.
- `InferenceAllKKMeanDiffIVWC` on only a few pairs uses a z interval (5 pairs: half-width 1.78 against 2.53 for the t interval); check whether any KK class uses t/df for small numbers of pairs.
- InferenceSuite on an n = NULL KK14 design; survival/incidence outcomes under n = NULL KK21; `get_summary()` per-coefficient df.

## Workarounds
- n = NULL `get_y()` is shorter than t (F1): `y = d$get_y(); length(y) = d$get_t()` before indexing by subject.
- Interim for KK keeping pairs: `DesignFixedBinaryMatch$new(n = , m = )` with the complete pairs renumbered 1..k, then `add_all_subjects_to_experiment()`, `assign_w_to_all_subjects(w_precomputed = )` and `add_all_subject_responses()`. This drops the reservoir.

## Confusing docs
- `?DesignSeqOneByOne` `add_one_subject()`: "enrolling the subject and drawing its assignment". It draws none, and the page does not say how `add_one_subject()` and `assign_wt()` relate (F3).
- `?InferenceBaiAdjustedTKK14` promises a "full formula, pair-distance definition" that is not on the page. It also calls the KK14 distance "plain squared Euclidean", while the design uses the Mahalanobis distance.
- `?InferenceBaiAdjustedTKK14` Description says the IVW combination happens "when ... `convex_flag = TRUE`", but the default is `convex_flag = FALSE` (pairs only). That default is easy to miss.
