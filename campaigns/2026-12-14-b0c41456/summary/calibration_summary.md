## EDI calibration study, campaign 2026-12-14-b0c41456

Progress: 2239133 of 13301500 replicates (16%) after wave 4; 2207 of 19935 cells complete, 0 abandoned.

9640 null cells and 0 power cells have results; 18000 of the plan's 125518 tests (null size and coverage, coverage of the true estimand at the power effects) have a p-value from a completed cell. Two-stage gate: Benjamini-Hochberg q < 0.05 over all 125518 tests of the plan on the screening replicates (a test enters with its p-value when its cell's screening replicates are all in and counts as p = 1 until then, so a flag is never withdrawn; only "not flagged" is provisional) flags **187** test(s); each flagged test is re-run on fresh replicates and fails only if those alone reject at 0.01 / 125518, fixed in advance, so a confirmed failure is final when it is made.

Confirmation so far: 16 confirmed failing, 171 pending, 0 could not be confirmed (counted as failing), 0 cleared. Failing null cells so far (provisional): **87**.

Levels (TODO-200): finite-sample procedures 0.05 / 0.95; asymptotic ones 0.05 + c n_eff^-a up to a cap of 0.1 reached at n_eff = 50 (a = the registry's expected order; rule `rate` below the cap, `cap` at it); unknown order: the cap below the campaign's largest n; a `slower` convergence verdict is held to the nominal level at the cell's largest n (`rate check`). Null cells by rule (size): accepted 29, cap 2192, finite 1601, mismatch 476, rate 3437, rate_check 17, unknown 1888.

234 design-mismatch null cell(s) are conservative (expected: model SE ignores the design); reported, never failed.

Real-data null (v1.1.0-TODO-271): 369 cell(s) on 6 real outcome(s), 7 failing (provisional until the campaign completes); randomization-test exactness: 93 checked, 0 anticonservative, 2 conservative. See the Real-data null page.

Low-yield cells (finite p-values, or finite CIs, in fewer than 0.5 of the replicates; at least 30 replicates): **164** (reported, not gated).

| response | design | class | procedure | formula | n | n_eff | order (basis) | size | coverage | finite | accepted | note |
|---|---|---|---|---|---|---|---|---|---|---|---|---|
| continuous | SeqOneByOne:KK14 | ContinKKGLMM | wald | ~. | 50 | 25 (proxy) | unknown | 0.143 **FAIL** (level 0.1, unknown) | 0.857 **FAIL** (level 0.9, unknown) | 998/1000 |  | rate unknown: open a TODO to establish it |
| continuous | SeqOneByOne:KK21 | ContinKKGLMM | wald | ~. | 50 | 25 (proxy) | unknown | 0.142 **FAIL** (level 0.1, unknown) | 0.858 **FAIL** (level 0.9, unknown) | 999/1000 |  | rate unknown: open a TODO to establish it |
| continuous | SeqOneByOne:KK21stepwise | ContinKKGLMM | wald | ~. | 50 | 25 (proxy) | unknown | 0.17 **FAIL** (level 0.1, unknown) | 0.833 **FAIL** (level 0.9, unknown) | 998/1000 |  | rate unknown: open a TODO to establish it |
| incidence | Fixed:Bernoulli | IncidBinomialIdentityRiskDiff | gradient | ~. | 1000 | 1000 (proxy) | unknown | 0.0912 **FAIL** (level 0.0525, unknown) | 0.91 **FAIL** (level 0.948, unknown) | 999/1000 |  | rate unknown: open a TODO to establish it |
| incidence | Fixed:Bernoulli@0.2 | IncidBinomialIdentityRiskDiff | gradient | ~. | 1000 | 1000 (proxy) | unknown | 0.0952 **FAIL** (level 0.0525, unknown) | 0.905 **FAIL** (level 0.948, unknown) | 999/1000 |  | rate unknown: open a TODO to establish it |
| incidence | Fixed:Blocking | IncidBinomialIdentityRiskDiff | gradient | ~. | 1000 | 1000 (proxy) | unknown | 0.0953 **FAIL** (level 0.0525, unknown) | 0.905 **FAIL** (level 0.948, unknown) | 997/1000 |  | rate unknown: open a TODO to establish it |
| incidence | Fixed:Blocking@0.2 | IncidBinomialIdentityRiskDiff | gradient | ~. | 1000 | 1000 (proxy) | unknown | 0.1 **FAIL** (level 0.0525, unknown) | 0.898 **FAIL** (level 0.948, unknown) | 999/1000 |  | rate unknown: open a TODO to establish it |
| incidence | Fixed:Greedy | IncidBinomialIdentityRiskDiff | gradient | ~. | 1000 | 1000 (proxy) | unknown | 0.118 **FAIL** (level 0.0525, unknown) | 0.882 **FAIL** (level 0.948, unknown) | 998/1000 |  | rate unknown: open a TODO to establish it |
| incidence | Fixed:Greedy@0.2 | IncidBinomialIdentityRiskDiff | gradient | ~. | 1000 | 1000 (proxy) | unknown | 0.0982 **FAIL** (level 0.0525, unknown) | 0.902 **FAIL** (level 0.948, unknown) | 998/1000 |  | rate unknown: open a TODO to establish it |
| incidence | Fixed:GreedyDOptimal | IncidBinomialIdentityRiskDiff | gradient | ~. | 1000 | 1000 (proxy) | unknown | 0.119 **FAIL** (level 0.0525, unknown) | 0.882 **FAIL** (level 0.948, unknown) | 999/1000 |  | rate unknown: open a TODO to establish it |
| incidence | Fixed:GreedyDOptimal@0.2 | IncidBinomialIdentityRiskDiff | gradient | ~. | 1000 | 1000 (proxy) | unknown | 0.0993 **FAIL** (level 0.0525, unknown) | 0.901 **FAIL** (level 0.948, unknown) | 997/1000 |  | rate unknown: open a TODO to establish it |
| incidence | Fixed:iBCRD | IncidBinomialIdentityRiskDiff | gradient | ~. | 1000 | 1000 (proxy) | unknown | 0.106 **FAIL** (level 0.0525, unknown) | 0.894 **FAIL** (level 0.948, unknown) | 1000/1000 |  | rate unknown: open a TODO to establish it |
| incidence | Fixed:iBCRD@0.2 | IncidBinomialIdentityRiskDiff | gradient | ~. | 1000 | 1000 (proxy) | unknown | 0.0953 **FAIL** (level 0.0525, unknown) | 0.905 **FAIL** (level 0.948, unknown) | 1000/1000 |  | rate unknown: open a TODO to establish it |
| incidence | Fixed:MatchingGreedyPairSwitching | IncidBinomialIdentityRiskDiff | gradient | ~. | 1000 | 1000 (proxy) | unknown | 0.0922 **FAIL** (level 0.0525, unknown) | 0.908 **FAIL** (level 0.948, unknown) | 1000/1000 |  | rate unknown: open a TODO to establish it |
| incidence | Fixed:Optimal | IncidBinomialIdentityRiskDiff | gradient | ~. | 1000 | 1000 (proxy) | unknown | 0.0982 **FAIL** (level 0.0525, unknown) | 0.902 **FAIL** (level 0.948, unknown) | 999/1000 |  | rate unknown: open a TODO to establish it |
| incidence | Fixed:OptimalBlocks | IncidBinomialIdentityRiskDiff | gradient | ~. | 1000 | 1000 (proxy) | unknown | 0.0992 **FAIL** (level 0.0525, unknown) | 0.901 **FAIL** (level 0.948, unknown) | 998/1000 |  | rate unknown: open a TODO to establish it |
| incidence | Fixed:Rerandomization | IncidBinomialIdentityRiskDiff | gradient | ~. | 1000 | 1000 (proxy) | unknown | 0.0964 **FAIL** (level 0.0525, unknown) | 0.902 **FAIL** (level 0.948, unknown) | 997/1000 |  | rate unknown: open a TODO to establish it |
| incidence | Fixed:Rerandomization@0.2 | IncidBinomialIdentityRiskDiff | gradient | ~. | 1000 | 1000 (proxy) | unknown | 0.0921 **FAIL** (level 0.0525, unknown) | 0.908 **FAIL** (level 0.948, unknown) | 999/1000 |  | rate unknown: open a TODO to establish it |
| incidence | SeqOneByOne:Atkinson | IncidBinomialIdentityRiskDiff | gradient | ~. | 1000 | 1000 (proxy) | unknown | 0.0962 **FAIL** (level 0.0525, unknown) | 0.903 **FAIL** (level 0.948, unknown) | 998/1000 |  | rate unknown: open a TODO to establish it |
| incidence | SeqOneByOne:Efron | IncidBinomialIdentityRiskDiff | gradient | ~. | 1000 | 1000 (proxy) | unknown | 0.0993 **FAIL** (level 0.0525, unknown) | 0.901 **FAIL** (level 0.948, unknown) | 999/1000 |  | rate unknown: open a TODO to establish it |
| incidence | SeqOneByOne:KK14 | IncidBinomialIdentityRiskDiff | gradient | ~. | 1000 | 1000 (proxy) | unknown | 0.0973 **FAIL** (level 0.0525, unknown) | 0.903 **FAIL** (level 0.948, unknown) | 997/1000 |  | rate unknown: open a TODO to establish it |
| incidence | SeqOneByOne:KK21 | IncidBinomialIdentityRiskDiff | gradient | ~. | 1000 | 1000 (proxy) | unknown | 0.0973 **FAIL** (level 0.0525, unknown) | 0.903 **FAIL** (level 0.948, unknown) | 1000/1000 |  | rate unknown: open a TODO to establish it |
| incidence | SeqOneByOne:KK21stepwise | IncidBinomialIdentityRiskDiff | gradient | ~. | 1000 | 1000 (proxy) | unknown | 0.0952 **FAIL** (level 0.0525, unknown) | 0.905 **FAIL** (level 0.948, unknown) | 999/1000 |  | rate unknown: open a TODO to establish it |
| incidence | SeqOneByOne:PocockSimon | IncidBinomialIdentityRiskDiff | gradient | ~. | 1000 | 1000 (proxy) | unknown | 0.109 **FAIL** (level 0.0525, unknown) | 0.891 **FAIL** (level 0.948, unknown) | 997/1000 |  | rate unknown: open a TODO to establish it |
| incidence | SeqOneByOne:RandomBlockSize@0.2 | IncidBinomialIdentityRiskDiff | gradient | ~. | 1000 | 1000 (proxy) | unknown | 0.0881 **FAIL** (level 0.0525, unknown) | 0.912 **FAIL** (level 0.948, unknown) | 1000/1000 |  | rate unknown: open a TODO to establish it |
| incidence | SeqOneByOne:SPBR | IncidBinomialIdentityRiskDiff | gradient | ~. | 1000 | 1000 (proxy) | unknown | 0.106 **FAIL** (level 0.0525, unknown) | 0.894 **FAIL** (level 0.948, unknown) | 998/1000 |  | rate unknown: open a TODO to establish it |
| incidence | SeqOneByOne:SPBR@0.2 | IncidBinomialIdentityRiskDiff | gradient | ~. | 1000 | 1000 (proxy) | unknown | 0.0942 **FAIL** (level 0.0525, unknown) | 0.906 **FAIL** (level 0.948, unknown) | 1000/1000 |  | rate unknown: open a TODO to establish it |
| incidence | SeqOneByOne:Urn | IncidBinomialIdentityRiskDiff | gradient | ~. | 1000 | 1000 (proxy) | unknown | 0.0872 **FAIL** (level 0.0525, unknown) | 0.913 **FAIL** (level 0.948, unknown) | 1000/1000 |  | rate unknown: open a TODO to establish it |
| incidence | Fixed:Bernoulli | IncidBinomialIdentityRiskDiff | lik_ratio | ~. | 1000 | 1000 (proxy) | unknown | 0.109 **FAIL** (level 0.0525, unknown) | 0.891 **FAIL** (level 0.948, unknown) | 1000/1000 |  | rate unknown: open a TODO to establish it |
| incidence | Fixed:Bernoulli@0.2 | IncidBinomialIdentityRiskDiff | lik_ratio | ~. | 1000 | 1000 (proxy) | unknown | 0.106 **FAIL** (level 0.0525, unknown) | 0.894 **FAIL** (level 0.948, unknown) | 1000/1000 |  | rate unknown: open a TODO to establish it |
| incidence | Fixed:BinaryMatch | IncidBinomialIdentityRiskDiff | lik_ratio | ~. | 1000 | 1000 (proxy) | unknown | 0.104 **FAIL** (level 0.0525, unknown) | 0.896 **FAIL** (level 0.948, unknown) | 1000/1000 |  | rate unknown: open a TODO to establish it |
| incidence | Fixed:Blocking | IncidBinomialIdentityRiskDiff | lik_ratio | ~. | 1000 | 1000 (proxy) | unknown | 0.111 **FAIL** (level 0.0525, unknown) | 0.889 **FAIL** (level 0.948, unknown) | 1000/1000 |  | rate unknown: open a TODO to establish it |
| incidence | Fixed:Blocking@0.2 | IncidBinomialIdentityRiskDiff | lik_ratio | ~. | 1000 | 1000 (proxy) | unknown | 0.114 **FAIL** (level 0.0525, unknown) | 0.885 **FAIL** (level 0.948, unknown) | 1000/1000 |  | rate unknown: open a TODO to establish it |
| incidence | Fixed:Greedy | IncidBinomialIdentityRiskDiff | lik_ratio | ~. | 1000 | 1000 (proxy) | unknown | 0.13 **FAIL** (level 0.0525, unknown) | 0.87 **FAIL** (level 0.948, unknown) | 1000/1000 |  | rate unknown: open a TODO to establish it |
| incidence | Fixed:Greedy@0.2 | IncidBinomialIdentityRiskDiff | lik_ratio | ~. | 1000 | 1000 (proxy) | unknown | 0.107 **FAIL** (level 0.0525, unknown) | 0.893 **FAIL** (level 0.948, unknown) | 1000/1000 |  | rate unknown: open a TODO to establish it |
| incidence | Fixed:GreedyDOptimal | IncidBinomialIdentityRiskDiff | lik_ratio | ~. | 1000 | 1000 (proxy) | unknown | 0.133 **FAIL** (level 0.0525, unknown) | 0.867 **FAIL** (level 0.948, unknown) | 1000/1000 |  | rate unknown: open a TODO to establish it |
| incidence | Fixed:GreedyDOptimal@0.2 | IncidBinomialIdentityRiskDiff | lik_ratio | ~. | 1000 | 1000 (proxy) | unknown | 0.111 **FAIL** (level 0.0525, unknown) | 0.889 **FAIL** (level 0.948, unknown) | 1000/1000 |  | rate unknown: open a TODO to establish it |
| incidence | Fixed:iBCRD | IncidBinomialIdentityRiskDiff | lik_ratio | ~. | 1000 | 1000 (proxy) | unknown | 0.115 **FAIL** (level 0.0525, unknown) | 0.885 **FAIL** (level 0.948, unknown) | 1000/1000 |  | rate unknown: open a TODO to establish it |
| incidence | Fixed:iBCRD@0.2 | IncidBinomialIdentityRiskDiff | lik_ratio | ~. | 1000 | 1000 (proxy) | unknown | 0.101 **FAIL** (level 0.0525, unknown) | 0.899 **FAIL** (level 0.948, unknown) | 1000/1000 |  | rate unknown: open a TODO to establish it |
| incidence | Fixed:MatchingGreedyPairSwitching | IncidBinomialIdentityRiskDiff | lik_ratio | ~. | 1000 | 1000 (proxy) | unknown | 0.102 **FAIL** (level 0.0525, unknown) | 0.898 **FAIL** (level 0.948, unknown) | 1000/1000 |  | rate unknown: open a TODO to establish it |
| incidence | Fixed:Optimal | IncidBinomialIdentityRiskDiff | lik_ratio | ~. | 1000 | 1000 (proxy) | unknown | 0.109 **FAIL** (level 0.0525, unknown) | 0.891 **FAIL** (level 0.948, unknown) | 1000/1000 |  | rate unknown: open a TODO to establish it |
| incidence | Fixed:Optimal@0.2 | IncidBinomialIdentityRiskDiff | lik_ratio | ~. | 1000 | 1000 (proxy) | unknown | 0.0841 **FAIL** (level 0.0525, unknown) | 0.916 **FAIL** (level 0.948, unknown) | 1000/1000 |  | rate unknown: open a TODO to establish it |
| incidence | Fixed:OptimalBlocks | IncidBinomialIdentityRiskDiff | lik_ratio | ~. | 1000 | 1000 (proxy) | unknown | 0.111 **FAIL** (level 0.0525, unknown) | 0.889 **FAIL** (level 0.948, unknown) | 1000/1000 |  | rate unknown: open a TODO to establish it |
| incidence | Fixed:OptimalBlocks@0.2 | IncidBinomialIdentityRiskDiff | lik_ratio | ~. | 1000 | 1000 (proxy) | unknown | 0.0891 **FAIL** (level 0.0525, unknown) | 0.911 **FAIL** (level 0.948, unknown) | 1000/1000 |  | rate unknown: open a TODO to establish it |
| incidence | Fixed:Rerandomization | IncidBinomialIdentityRiskDiff | lik_ratio | ~. | 1000 | 1000 (proxy) | unknown | 0.105 **FAIL** (level 0.0525, unknown) | 0.895 **FAIL** (level 0.948, unknown) | 1000/1000 |  | rate unknown: open a TODO to establish it |
| incidence | Fixed:Rerandomization@0.2 | IncidBinomialIdentityRiskDiff | lik_ratio | ~. | 1000 | 1000 (proxy) | unknown | 0.1 **FAIL** (level 0.0525, unknown) | 0.9 **FAIL** (level 0.948, unknown) | 1000/1000 |  | rate unknown: open a TODO to establish it |
| incidence | SeqOneByOne:Atkinson | IncidBinomialIdentityRiskDiff | lik_ratio | ~. | 1000 | 1000 (proxy) | unknown | 0.109 **FAIL** (level 0.0525, unknown) | 0.891 **FAIL** (level 0.948, unknown) | 1000/1000 |  | rate unknown: open a TODO to establish it |
| incidence | SeqOneByOne:Efron | IncidBinomialIdentityRiskDiff | lik_ratio | ~. | 1000 | 1000 (proxy) | unknown | 0.112 **FAIL** (level 0.0525, unknown) | 0.888 **FAIL** (level 0.948, unknown) | 1000/1000 |  | rate unknown: open a TODO to establish it |
| incidence | SeqOneByOne:iBCRD@0.2 | IncidBinomialIdentityRiskDiff | lik_ratio | ~. | 1000 | 1000 (proxy) | unknown | 0.085 **FAIL** (level 0.0525, unknown) | 0.915 **FAIL** (level 0.948, unknown) | 1000/1000 |  | rate unknown: open a TODO to establish it |
| incidence | SeqOneByOne:KK14 | IncidBinomialIdentityRiskDiff | lik_ratio | ~. | 1000 | 1000 (proxy) | unknown | 0.116 **FAIL** (level 0.0525, unknown) | 0.884 **FAIL** (level 0.948, unknown) | 1000/1000 |  | rate unknown: open a TODO to establish it |
| incidence | SeqOneByOne:KK21 | IncidBinomialIdentityRiskDiff | lik_ratio | ~. | 1000 | 1000 (proxy) | unknown | 0.109 **FAIL** (level 0.0525, unknown) | 0.891 **FAIL** (level 0.948, unknown) | 1000/1000 |  | rate unknown: open a TODO to establish it |
| incidence | SeqOneByOne:KK21stepwise | IncidBinomialIdentityRiskDiff | lik_ratio | ~. | 1000 | 1000 (proxy) | unknown | 0.111 **FAIL** (level 0.0525, unknown) | 0.889 **FAIL** (level 0.948, unknown) | 1000/1000 |  | rate unknown: open a TODO to establish it |
| incidence | SeqOneByOne:PocockSimon | IncidBinomialIdentityRiskDiff | lik_ratio | ~. | 1000 | 1000 (proxy) | unknown | 0.117 **FAIL** (level 0.0525, unknown) | 0.883 **FAIL** (level 0.948, unknown) | 1000/1000 |  | rate unknown: open a TODO to establish it |
| incidence | SeqOneByOne:RandomBlockSize@0.2 | IncidBinomialIdentityRiskDiff | lik_ratio | ~. | 1000 | 1000 (proxy) | unknown | 0.0941 **FAIL** (level 0.0525, unknown) | 0.906 **FAIL** (level 0.948, unknown) | 1000/1000 |  | rate unknown: open a TODO to establish it |
| incidence | SeqOneByOne:SPBR | IncidBinomialIdentityRiskDiff | lik_ratio | ~. | 1000 | 1000 (proxy) | unknown | 0.113 **FAIL** (level 0.0525, unknown) | 0.887 **FAIL** (level 0.948, unknown) | 1000/1000 |  | rate unknown: open a TODO to establish it |
| incidence | SeqOneByOne:SPBR@0.2 | IncidBinomialIdentityRiskDiff | lik_ratio | ~. | 1000 | 1000 (proxy) | unknown | 0.102 **FAIL** (level 0.0525, unknown) | 0.898 **FAIL** (level 0.948, unknown) | 1000/1000 |  | rate unknown: open a TODO to establish it |
| incidence | SeqOneByOne:Urn | IncidBinomialIdentityRiskDiff | lik_ratio | ~. | 1000 | 1000 (proxy) | unknown | 0.0951 **FAIL** (level 0.0525, unknown) | 0.905 **FAIL** (level 0.948, unknown) | 1000/1000 |  | rate unknown: open a TODO to establish it |
| incidence | Fixed:Bernoulli | IncidBinomialIdentityRiskDiff | score | ~. | 1000 | 1000 (proxy) | unknown | 0.133 **FAIL** (level 0.0525, unknown) | 0.865 **FAIL** (level 0.948, unknown) | 999/1000 |  | rate unknown: open a TODO to establish it |
| incidence | Fixed:Bernoulli@0.2 | IncidBinomialIdentityRiskDiff | score | ~. | 1000 | 1000 (proxy) | unknown | 0.138 **FAIL** (level 0.0525, unknown) | 0.855 **FAIL** (level 0.948, unknown) | 999/1000 |  | rate unknown: open a TODO to establish it |
| incidence | Fixed:BinaryMatch | IncidBinomialIdentityRiskDiff | score | ~. | 1000 | 1000 (proxy) | unknown | 0.13 **FAIL** (level 0.0525, unknown) | 0.857 **FAIL** (level 0.948, unknown) | 999/1000 |  | rate unknown: open a TODO to establish it |
| incidence | Fixed:Blocking | IncidBinomialIdentityRiskDiff | score | ~. | 1000 | 1000 (proxy) | unknown | 0.137 **FAIL** (level 0.0525, unknown) | 0.856 **FAIL** (level 0.948, unknown) | 998/1000 |  | rate unknown: open a TODO to establish it |
| incidence | Fixed:Blocking@0.2 | IncidBinomialIdentityRiskDiff | score | ~. | 1000 | 1000 (proxy) | unknown | 0.134 **FAIL** (level 0.0525, unknown) | 0.858 **FAIL** (level 0.948, unknown) | 999/1000 |  | rate unknown: open a TODO to establish it |
| incidence | Fixed:Greedy | IncidBinomialIdentityRiskDiff | score | ~. | 1000 | 1000 (proxy) | unknown | 0.155 **FAIL** (level 0.0525, unknown) | 0.833 **FAIL** (level 0.948, unknown) | 999/1000 |  | rate unknown: open a TODO to establish it |
| incidence | Fixed:Greedy@0.2 | IncidBinomialIdentityRiskDiff | score | ~. | 1000 | 1000 (proxy) | unknown | 0.131 **FAIL** (level 0.0525, unknown) | 0.848 **FAIL** (level 0.948, unknown) | 999/1000 |  | rate unknown: open a TODO to establish it |
| incidence | Fixed:GreedyDOptimal | IncidBinomialIdentityRiskDiff | score | ~. | 1000 | 1000 (proxy) | unknown | 0.152 **FAIL** (level 0.0525, unknown) | 0.839 **FAIL** (level 0.948, unknown) | 999/1000 |  | rate unknown: open a TODO to establish it |
| incidence | Fixed:GreedyDOptimal@0.2 | IncidBinomialIdentityRiskDiff | score | ~. | 1000 | 1000 (proxy) | unknown | 0.135 **FAIL** (level 0.0525, unknown) | 0.848 **FAIL** (level 0.948, unknown) | 999/1000 |  | rate unknown: open a TODO to establish it |
| incidence | Fixed:iBCRD | IncidBinomialIdentityRiskDiff | score | ~. | 1000 | 1000 (proxy) | unknown | 0.14 **FAIL** (level 0.0525, unknown) | 0.854 **FAIL** (level 0.948, unknown) | 1000/1000 |  | rate unknown: open a TODO to establish it |
| incidence | Fixed:iBCRD@0.2 | IncidBinomialIdentityRiskDiff | score | ~. | 1000 | 1000 (proxy) | unknown | 0.12 **FAIL** (level 0.0525, unknown) | 0.876 **FAIL** (level 0.948, unknown) | 1000/1000 |  | rate unknown: open a TODO to establish it |
| incidence | Fixed:MatchingGreedyPairSwitching | IncidBinomialIdentityRiskDiff | score | ~. | 1000 | 1000 (proxy) | unknown | 0.123 **FAIL** (level 0.0525, unknown) | 0.86 **FAIL** (level 0.948, unknown) | 1000/1000 |  | rate unknown: open a TODO to establish it |
| incidence | Fixed:Optimal | IncidBinomialIdentityRiskDiff | score | ~. | 1000 | 1000 (proxy) | unknown | 0.14 **FAIL** (level 0.0525, unknown) | 0.844 **FAIL** (level 0.948, unknown) | 999/1000 |  | rate unknown: open a TODO to establish it |
| incidence | Fixed:Optimal@0.2 | IncidBinomialIdentityRiskDiff | score | ~. | 1000 | 1000 (proxy) | unknown | 0.104 **FAIL** (level 0.0525, unknown) | 0.886 **FAIL** (level 0.948, unknown) | 999/1000 |  | rate unknown: open a TODO to establish it |
| incidence | Fixed:OptimalBlocks | IncidBinomialIdentityRiskDiff | score | ~. | 1000 | 1000 (proxy) | unknown | 0.132 **FAIL** (level 0.0525, unknown) | 0.857 **FAIL** (level 0.948, unknown) | 998/1000 |  | rate unknown: open a TODO to establish it |
| incidence | Fixed:OptimalBlocks@0.2 | IncidBinomialIdentityRiskDiff | score | ~. | 1000 | 1000 (proxy) | unknown | 0.104 **FAIL** (level 0.0525, unknown) | 0.885 **FAIL** (level 0.948, unknown) | 998/1000 |  | rate unknown: open a TODO to establish it |
| incidence | Fixed:Rerandomization | IncidBinomialIdentityRiskDiff | score | ~. | 1000 | 1000 (proxy) | unknown | 0.127 **FAIL** (level 0.0525, unknown) | 0.858 **FAIL** (level 0.948, unknown) | 997/1000 |  | rate unknown: open a TODO to establish it |
| incidence | Fixed:Rerandomization@0.2 | IncidBinomialIdentityRiskDiff | score | ~. | 1000 | 1000 (proxy) | unknown | 0.121 **FAIL** (level 0.0525, unknown) | 0.875 **FAIL** (level 0.948, unknown) | 999/1000 |  | rate unknown: open a TODO to establish it |
| incidence | SeqOneByOne:Atkinson | IncidBinomialIdentityRiskDiff | score | ~. | 1000 | 1000 (proxy) | unknown | 0.136 **FAIL** (level 0.0525, unknown) | 0.845 **FAIL** (level 0.948, unknown) | 998/1000 |  | rate unknown: open a TODO to establish it |
| incidence | SeqOneByOne:Efron | IncidBinomialIdentityRiskDiff | score | ~. | 1000 | 1000 (proxy) | unknown | 0.138 **FAIL** (level 0.0525, unknown) | 0.857 **FAIL** (level 0.948, unknown) | 999/1000 |  | rate unknown: open a TODO to establish it |
| incidence | SeqOneByOne:iBCRD@0.2 | IncidBinomialIdentityRiskDiff | score | ~. | 1000 | 1000 (proxy) | unknown | 0.103 **FAIL** (level 0.0525, unknown) | 0.887 **FAIL** (level 0.948, unknown) | 998/1000 |  | rate unknown: open a TODO to establish it |
| incidence | SeqOneByOne:KK14 | IncidBinomialIdentityRiskDiff | score | ~. | 1000 | 1000 (proxy) | unknown | 0.139 **FAIL** (level 0.0525, unknown) | 0.85 **FAIL** (level 0.948, unknown) | 999/1000 |  | rate unknown: open a TODO to establish it |
| incidence | SeqOneByOne:KK21 | IncidBinomialIdentityRiskDiff | score | ~. | 1000 | 1000 (proxy) | unknown | 0.134 **FAIL** (level 0.0525, unknown) | 0.842 **FAIL** (level 0.948, unknown) | 1000/1000 |  | rate unknown: open a TODO to establish it |
| incidence | SeqOneByOne:KK21stepwise | IncidBinomialIdentityRiskDiff | score | ~. | 1000 | 1000 (proxy) | unknown | 0.138 **FAIL** (level 0.0525, unknown) | 0.852 **FAIL** (level 0.948, unknown) | 999/1000 |  | rate unknown: open a TODO to establish it |
| incidence | SeqOneByOne:PocockSimon | IncidBinomialIdentityRiskDiff | score | ~. | 1000 | 1000 (proxy) | unknown | 0.151 **FAIL** (level 0.0525, unknown) | 0.836 **FAIL** (level 0.948, unknown) | 997/1000 |  | rate unknown: open a TODO to establish it |
| incidence | SeqOneByOne:RandomBlockSize@0.2 | IncidBinomialIdentityRiskDiff | score | ~. | 1000 | 1000 (proxy) | unknown | 0.115 **FAIL** (level 0.0525, unknown) | 0.865 **FAIL** (level 0.948, unknown) | 1000/1000 |  | rate unknown: open a TODO to establish it |
| incidence | SeqOneByOne:SPBR | IncidBinomialIdentityRiskDiff | score | ~. | 1000 | 1000 (proxy) | unknown | 0.145 **FAIL** (level 0.0525, unknown) | 0.842 **FAIL** (level 0.948, unknown) | 999/1000 |  | rate unknown: open a TODO to establish it |
| incidence | SeqOneByOne:SPBR@0.2 | IncidBinomialIdentityRiskDiff | score | ~. | 1000 | 1000 (proxy) | unknown | 0.123 **FAIL** (level 0.0525, unknown) | 0.871 **FAIL** (level 0.948, unknown) | 1000/1000 |  | rate unknown: open a TODO to establish it |
| incidence | SeqOneByOne:Urn | IncidBinomialIdentityRiskDiff | score | ~. | 1000 | 1000 (proxy) | unknown | 0.115 **FAIL** (level 0.0525, unknown) | 0.875 **FAIL** (level 0.948, unknown) | 1000/1000 |  | rate unknown: open a TODO to establish it |
| incidence | SeqOneByOne:KK14 | IncidKKCondLogitOneLik | gradient | ~. | 50 | 25 (proxy) | 1 (assumed_default) | 0.142 **FAIL** (level 0.1, cap) | 0.914 (level 0.9, cap) | 983/1000 |  |  |

### Real-data null (re-randomization)

Real covariates and outcomes from CRAN-hosted trials; the assignment is redrawn from the design named in the unit's label, independently of them, so the treatment has no effect on anyone and every test of a zero effect should reject at its nominal rate. Same levels and two-stage gate as the simulated null; the randomization tests (redrawn from the same design) must also sit in the binomial band around 0.05 (two one-sided exact tests at 0.01 / 93; only the anticonservative side fails, a conservative cell is reported). All cells: `real_null_summary.csv`.

| dataset | response | redraw design | n | classes | cells | replicates | median size | size > 0.10 | failing |
|---|---|---|---|---|---|---|---|---|---|
| lalonde_exp | continuous | Fixed:Bernoulli | 445 | 7 | 40 | 500 | 0.06 | 0 | 0 |
| indo_rct | incidence | Fixed:Bernoulli | 602 | 14 | 52 | 500 | 0.056 | 0 | 0 |
| hnp_cbb | count | Fixed:Bernoulli | 192 | 11 | 80 | 500 | 0.06 | 18 | 7 |
| PowderyMildew | proportion | Fixed:Bernoulli | 60 | 8 | 44 | 500 | 0.05 | 0 | 0 |
| cgd | survival | Fixed:Blocking | 128 | 9 | 58 | 500 | 0.036 | 0 | 0 |
| strep_tb | ordinal | Fixed:Bernoulli | 107 | 14 | 95 | 500 | 0.058 | 4 | 0 |

Failing real-data cells so far (provisional): **7**.

| dataset | response | class | procedure | formula | n | size | coverage | exactness | finite | accepted | note |
|---|---|---|---|---|---|---|---|---|---|---|---|
| hnp_cbb | count | CountNegBin | score | ~. | 192 | 0.11 **FAIL** (level 0.063, rate) | 0.89 **FAIL** (level 0.937, rate) |  | 500/500 |  |  |
| hnp_cbb | count | CountZeroInflatedPoisson | gradient | ~. | 192 | 0.836 **FAIL** (level 0.1, unknown) | 0.164 **FAIL** (level 0.9, unknown) |  | 500/500 |  | rate unknown: open a TODO to establish it |
| hnp_cbb | count | CountZeroInflatedPoisson | gradient | ~1 | 192 | 0.872 **FAIL** (level 0.1, unknown) | 0.128 **FAIL** (level 0.9, unknown) |  | 500/500 |  | rate unknown: open a TODO to establish it |
| hnp_cbb | count | CountZeroInflatedPoisson | lik_ratio | ~. | 192 | 0.836 **FAIL** (level 0.1, unknown) | 0.164 **FAIL** (level 0.9, unknown) |  | 500/500 |  | rate unknown: open a TODO to establish it |
| hnp_cbb | count | CountZeroInflatedPoisson | lik_ratio | ~1 | 192 | 0.872 **FAIL** (level 0.1, unknown) | 0.128 **FAIL** (level 0.9, unknown) |  | 500/500 |  | rate unknown: open a TODO to establish it |
| hnp_cbb | count | CountZeroInflatedPoisson | score | ~. | 192 | 0.836 **FAIL** (level 0.1, unknown) | 0.164 **FAIL** (level 0.9, unknown) |  | 500/500 |  | rate unknown: open a TODO to establish it |
| hnp_cbb | count | CountZeroInflatedPoisson | score | ~1 | 192 | 0.872 **FAIL** (level 0.1, unknown) | 0.128 **FAIL** (level 0.9, unknown) |  | 500/500 |  | rate unknown: open a TODO to establish it |

Exactness check (randomization tests):

| dataset | class | procedure | formula | size | rejections | verdict |
|---|---|---|---|---|---|---|
| lalonde_exp | AllSimpleAverageDiff | rand | ~. | 0.056 | 28/500 | in band |
| lalonde_exp | AllSimpleAverageDiff | rand | ~1 | 0.06 | 30/500 | in band |
| lalonde_exp | AllSimpleMeanDiffPooledVar | rand | ~. | 0.056 | 28/500 | in band |
| lalonde_exp | AllSimpleMeanDiffPooledVar | rand | ~1 | 0.06 | 30/500 | in band |
| lalonde_exp | AllSimpleWilcox | rand | ~. | 0.07 | 35/500 | in band |
| lalonde_exp | AllSimpleWilcox | rand | ~1 | 0.064 | 32/500 | in band |
| lalonde_exp | ContinLin | rand_score | ~. | 0.056 | 28/500 | in band |
| lalonde_exp | ContinLin | rand_score | ~1 | 0.058 | 29/500 | in band |
| lalonde_exp | ContinOLS | rand_score | ~. | 0.056 | 28/500 | in band |
| lalonde_exp | ContinOLS | rand_score | ~1 | 0.058 | 29/500 | in band |
| lalonde_exp | ContinQuantileRegr | rand_score | ~. | 0.052 | 26/500 | in band |
| lalonde_exp | ContinQuantileRegr | rand_score | ~1 | 0.064 | 32/500 | in band |
| lalonde_exp | ContinRobustRegr | rand_score | ~. | 0.05 | 25/500 | in band |
| lalonde_exp | ContinRobustRegr | rand_score | ~1 | 0.062 | 31/500 | in band |
| hnp_cbb | AllSimpleAverageDiff | rand | ~. | 0.042 | 21/500 | in band |
| hnp_cbb | AllSimpleAverageDiff | rand | ~1 | 0.036 | 18/500 | in band |
| hnp_cbb | AllSimpleMeanDiffPooledVar | rand | ~. | 0.042 | 21/500 | in band |
| hnp_cbb | AllSimpleMeanDiffPooledVar | rand | ~1 | 0.036 | 18/500 | in band |
| hnp_cbb | AllSimpleWilcox | rand | ~. | 0.024 | 12/500 | in band |
| hnp_cbb | AllSimpleWilcox | rand | ~1 | 0.026 | 13/500 | in band |
| hnp_cbb | CountHurdleNegBin | rand_score | ~. | 0.046 | 23/500 | in band |
| hnp_cbb | CountHurdleNegBin | rand_score | ~1 | 0.044 | 22/500 | in band |
| hnp_cbb | CountHurdlePoisson | rand_score | ~. | 0.05 | 25/500 | in band |
| hnp_cbb | CountHurdlePoisson | rand_score | ~1 | 0.044 | 22/500 | in band |
| hnp_cbb | CountNegBin | rand_score | ~. | 0.04 | 20/500 | in band |
| hnp_cbb | CountNegBin | rand_score | ~1 | 0.038 | 19/500 | in band |
| hnp_cbb | CountPoisson | rand_score | ~. | 0.048 | 24/500 | in band |
| hnp_cbb | CountPoisson | rand_score | ~1 | 0.038 | 19/500 | in band |
| hnp_cbb | CountQuasiPoisson | rand_score | ~. | 0.048 | 24/500 | in band |
| hnp_cbb | CountQuasiPoisson | rand_score | ~1 | 0.038 | 19/500 | in band |
| hnp_cbb | CountRobustPoisson | rand_score | ~. | 0.048 | 24/500 | in band |
| hnp_cbb | CountRobustPoisson | rand_score | ~1 | 0.038 | 19/500 | in band |
| hnp_cbb | CountZeroInflatedNegBin | rand_score | ~. | 0.038 | 19/500 | in band |
| hnp_cbb | CountZeroInflatedNegBin | rand_score | ~1 | 0.038 | 19/500 | in band |
| hnp_cbb | CountZeroInflatedPoisson | rand_score | ~. | 0.05 | 25/500 | in band |
| hnp_cbb | CountZeroInflatedPoisson | rand_score | ~1 | 0.044 | 22/500 | in band |
| PowderyMildew | AllSimpleAverageDiff | rand | ~. | 0.048 | 24/500 | in band |
| PowderyMildew | AllSimpleAverageDiff | rand | ~1 | 0.05 | 25/500 | in band |
| PowderyMildew | AllSimpleMeanDiffPooledVar | rand | ~. | 0.048 | 24/500 | in band |
| PowderyMildew | AllSimpleMeanDiffPooledVar | rand | ~1 | 0.05 | 25/500 | in band |
| PowderyMildew | AllSimpleWilcox | rand | ~. | 0.05 | 25/500 | in band |
| PowderyMildew | AllSimpleWilcox | rand | ~1 | 0.054 | 27/500 | in band |
| PowderyMildew | PropBetaRegr | rand_score | ~. | 0.046 | 23/500 | in band |
| PowderyMildew | PropBetaRegr | rand_score | ~1 | 0.052 | 26/500 | in band |
| PowderyMildew | PropFractionalLogit | rand_score | ~. | 0.046 | 23/500 | in band |
| PowderyMildew | PropFractionalLogit | rand_score | ~1 | 0.052 | 26/500 | in band |
| PowderyMildew | PropGCompMeanDiff | rand_score | ~. | 0.046 | 23/500 | in band |
| PowderyMildew | PropGCompMeanDiff | rand_score | ~1 | 0.052 | 26/500 | in band |
| PowderyMildew | PropQuantileRegr | rand_score | ~. | 0.028 | 14/500 | in band |
| PowderyMildew | PropQuantileRegr | rand_score | ~1 | 0.036 | 18/500 | in band |
| PowderyMildew | PropZeroOneInflatedBetaRegr | rand_score | ~. | 0.046 | 23/500 | in band |
| PowderyMildew | PropZeroOneInflatedBetaRegr | rand_score | ~1 | 0.052 | 26/500 | in band |
| cgd | AllSimpleAverageDiff | rand | ~. | 0.026 | 13/500 | in band |
| cgd | AllSimpleAverageDiff | rand | ~1 | 0.022 | 11/500 | in band |
| cgd | SurvivalCoxPHRegr | rand_score | ~. | 0.038 | 19/500 | in band |
| cgd | SurvivalCoxPHRegr | rand_score | ~1 | 0.036 | 18/500 | in band |
| cgd | SurvivalGehanWilcox | rand | ~. | 0.034 | 17/500 | in band |
| cgd | SurvivalGehanWilcox | rand | ~1 | 0.034 | 17/500 | in band |
| cgd | SurvivalLogRank | rand | ~. | 0.032 | 16/500 | in band |
| cgd | SurvivalLogRank | rand | ~1 | 0.036 | 18/500 | in band |
| cgd | SurvivalRestrictedMeanDiff | rand | ~. | 0.038 | 19/500 | in band |
| cgd | SurvivalRestrictedMeanDiff | rand | ~1 | 0.038 | 19/500 | in band |
| cgd | SurvivalStratCoxPHRegr | rand_score | ~. | 0.04 | 20/500 | in band |
| cgd | SurvivalStratCoxPHRegr | rand_score | ~1 | 0.036 | 18/500 | in band |
| cgd | SurvivalWeibullRegr | rand_score | ~. | 0.034 | 17/500 | in band |
| cgd | SurvivalWeibullRegr | rand_score | ~1 | 0.032 | 16/500 | in band |
| strep_tb | AllSimpleAverageDiff | rand | ~. | 0.05 | 25/500 | in band |
| strep_tb | AllSimpleAverageDiff | rand | ~1 | 0.054 | 27/500 | in band |
| strep_tb | AllSimpleMeanDiffPooledVar | rand | ~. | 0.05 | 25/500 | in band |
| strep_tb | AllSimpleMeanDiffPooledVar | rand | ~1 | 0.054 | 27/500 | in band |
| strep_tb | AllSimpleWilcox | rand | ~. | 0 | 0/500 | conservative |
| strep_tb | AllSimpleWilcox | rand | ~1 | 0 | 0/500 | conservative |
| strep_tb | OrdinalAdjCatLogitRegr | rand_score | ~. | 0.058 | 29/500 | in band |
| strep_tb | OrdinalAdjCatLogitRegr | rand_score | ~1 | 0.05 | 25/500 | in band |
| strep_tb | OrdinalCauchitRegr | rand_score | ~. | 0.05 | 25/500 | in band |
| strep_tb | OrdinalCauchitRegr | rand_score | ~1 | 0.056 | 28/500 | in band |
| strep_tb | OrdinalCloglogRegr | rand_score | ~. | 0.054 | 27/500 | in band |
| strep_tb | OrdinalCloglogRegr | rand_score | ~1 | 0.05 | 25/500 | in band |
| strep_tb | OrdinalContRatioRegr | rand_score | ~. | 0.06 | 30/500 | in band |
| strep_tb | OrdinalContRatioRegr | rand_score | ~1 | 0.052 | 26/500 | in band |
| strep_tb | OrdinalGCompMeanDiff | rand_score | ~. | 0.052 | 26/500 | in band |
| strep_tb | OrdinalGCompMeanDiff | rand_score | ~1 | 0.05 | 25/500 | in band |
| strep_tb | OrdinalJonckheereTerpstraTest | rand | ~. | 0.056 | 28/500 | in band |
| strep_tb | OrdinalJonckheereTerpstraTest | rand | ~1 | 0.048 | 24/500 | in band |
| strep_tb | OrdinalOrderedProbitRegr | rand_score | ~. | 0.052 | 26/500 | in band |
| strep_tb | OrdinalOrderedProbitRegr | rand_score | ~1 | 0.048 | 24/500 | in band |
| strep_tb | OrdinalPartialProportionalOddsRegr | rand_score | ~. | 0.052 | 26/500 | in band |
| strep_tb | OrdinalPartialProportionalOddsRegr | rand_score | ~1 | 0.05 | 25/500 | in band |
| strep_tb | OrdinalPropOddsRegr | rand_score | ~. | 0.052 | 26/500 | in band |
| strep_tb | OrdinalPropOddsRegr | rand_score | ~1 | 0.05 | 25/500 | in band |
| strep_tb | OrdinalRidit | rand | ~. | 0.056 | 28/500 | in band |
| strep_tb | OrdinalRidit | rand | ~1 | 0.048 | 24/500 | in band |
| strep_tb | OrdinalStereotypeLogitRegr | rand_score | ~. | 0.054 | 27/500 | in band |

### Low yield (reported, not gated)

164 cell(s) with at least 30 replicates have a finite p-value, or (null cells of a procedure with a CI) a finite CI, in fewer than 0.5 of their replicates (`low_yield_summary.csv`). The size / coverage tests use only the finite results, so these cells are mostly untested: a class that stops producing results shows up here.

| response | design | class | procedure | formula | n | effect | replicates | finite p | finite CI | low |
|---|---|---|---|---|---|---|---|---|---|---|
| continuous | real:lalonde_exp:DesignFixedBernoulli | ContinLin | gradient | ~. | 445 | real_null | 500 | 1 | 0 | CI |
| continuous | real:lalonde_exp:DesignFixedBernoulli | ContinLin | gradient | ~1 | 445 | real_null | 500 | 1 | 0 | CI |
| continuous | real:lalonde_exp:DesignFixedBernoulli | ContinLin | lik_ratio | ~. | 445 | real_null | 500 | 1 | 0 | CI |
| continuous | real:lalonde_exp:DesignFixedBernoulli | ContinLin | lik_ratio | ~1 | 445 | real_null | 500 | 1 | 0 | CI |
| continuous | real:lalonde_exp:DesignFixedBernoulli | ContinLin | score | ~. | 445 | real_null | 500 | 1 | 0 | CI |
| continuous | real:lalonde_exp:DesignFixedBernoulli | ContinLin | score | ~1 | 445 | real_null | 500 | 1 | 0 | CI |
| continuous | real:lalonde_exp:DesignFixedBernoulli | ContinOLS | gradient | ~. | 445 | real_null | 500 | 1 | 0 | CI |
| continuous | real:lalonde_exp:DesignFixedBernoulli | ContinOLS | gradient | ~1 | 445 | real_null | 500 | 1 | 0 | CI |
| continuous | real:lalonde_exp:DesignFixedBernoulli | ContinOLS | lik_ratio | ~. | 445 | real_null | 500 | 1 | 0 | CI |
| continuous | real:lalonde_exp:DesignFixedBernoulli | ContinOLS | lik_ratio | ~1 | 445 | real_null | 500 | 1 | 0 | CI |
| continuous | real:lalonde_exp:DesignFixedBernoulli | ContinOLS | score | ~. | 445 | real_null | 500 | 1 | 0 | CI |
| continuous | real:lalonde_exp:DesignFixedBernoulli | ContinOLS | score | ~1 | 445 | real_null | 500 | 1 | 0 | CI |
| incidence | real:indo_rct:DesignFixedBernoulli | IncidBinomialIdentityRiskDiff | wald | ~. | 602 | real_null | 500 | 0 | 0 | p-value and CI |
| incidence | Fixed:Bernoulli | IncidBinomialIdentityRiskDiff | wald | ~. | 50 | null | 1000 | 0.083 | 0.083 | p-value and CI |
| incidence | Fixed:Bernoulli@0.2 | IncidBinomialIdentityRiskDiff | wald | ~. | 50 | null | 1000 | 0.079 | 0.079 | p-value and CI |
| incidence | Fixed:BinaryMatch | IncidBinomialIdentityRiskDiff | wald | ~. | 50 | null | 1000 | 0.082 | 0.082 | p-value and CI |
| incidence | Fixed:Blocking | IncidBinomialIdentityRiskDiff | wald | ~. | 50 | null | 1000 | 0.08 | 0.08 | p-value and CI |
| incidence | Fixed:Blocking@0.2 | IncidBinomialIdentityRiskDiff | wald | ~. | 50 | null | 1000 | 0.083 | 0.083 | p-value and CI |
| incidence | Fixed:Greedy | IncidBinomialIdentityRiskDiff | wald | ~. | 50 | null | 1000 | 0.083 | 0.083 | p-value and CI |
| incidence | Fixed:Greedy@0.2 | IncidBinomialIdentityRiskDiff | wald | ~. | 50 | null | 1000 | 0.076 | 0.076 | p-value and CI |
| incidence | Fixed:GreedyDOptimal | IncidBinomialIdentityRiskDiff | wald | ~. | 50 | null | 1000 | 0.083 | 0.083 | p-value and CI |
| incidence | Fixed:GreedyDOptimal@0.2 | IncidBinomialIdentityRiskDiff | wald | ~. | 50 | null | 1000 | 0.076 | 0.076 | p-value and CI |
| incidence | Fixed:iBCRD | IncidBinomialIdentityRiskDiff | wald | ~. | 50 | null | 1000 | 0.083 | 0.083 | p-value and CI |
| incidence | Fixed:iBCRD@0.2 | IncidBinomialIdentityRiskDiff | wald | ~. | 50 | null | 1000 | 0.069 | 0.069 | p-value and CI |
| incidence | Fixed:Optimal | IncidBinomialIdentityRiskDiff | wald | ~. | 50 | null | 1000 | 0.081 | 0.081 | p-value and CI |
| incidence | Fixed:Optimal@0.2 | IncidBinomialIdentityRiskDiff | wald | ~. | 50 | null | 1000 | 0.075 | 0.075 | p-value and CI |
| incidence | Fixed:OptimalBlocks | IncidBinomialIdentityRiskDiff | wald | ~. | 50 | null | 1000 | 0.08 | 0.08 | p-value and CI |
| incidence | Fixed:OptimalBlocks@0.2 | IncidBinomialIdentityRiskDiff | wald | ~. | 50 | null | 1000 | 0.084 | 0.084 | p-value and CI |
| incidence | Fixed:Rerandomization | IncidBinomialIdentityRiskDiff | wald | ~. | 50 | null | 1000 | 0.085 | 0.085 | p-value and CI |
| incidence | Fixed:Rerandomization@0.2 | IncidBinomialIdentityRiskDiff | wald | ~. | 50 | null | 1000 | 0.076 | 0.076 | p-value and CI |
| incidence | SeqOneByOne:Atkinson | IncidBinomialIdentityRiskDiff | wald | ~. | 50 | null | 1000 | 0.082 | 0.082 | p-value and CI |
| incidence | SeqOneByOne:Bernoulli | IncidBinomialIdentityRiskDiff | wald | ~. | 50 | null | 1000 | 0.091 | 0.091 | p-value and CI |
| incidence | SeqOneByOne:Bernoulli@0.2 | IncidBinomialIdentityRiskDiff | wald | ~. | 50 | null | 1000 | 0.079 | 0.079 | p-value and CI |
| incidence | SeqOneByOne:Efron | IncidBinomialIdentityRiskDiff | wald | ~. | 50 | null | 1000 | 0.083 | 0.083 | p-value and CI |
| incidence | SeqOneByOne:iBCRD | IncidBinomialIdentityRiskDiff | wald | ~. | 50 | null | 1000 | 0.094 | 0.094 | p-value and CI |
| incidence | SeqOneByOne:iBCRD@0.2 | IncidBinomialIdentityRiskDiff | wald | ~. | 50 | null | 1000 | 0.078 | 0.078 | p-value and CI |
| incidence | SeqOneByOne:KK14 | IncidBinomialIdentityRiskDiff | wald | ~. | 50 | null | 1000 | 0.085 | 0.085 | p-value and CI |
| incidence | SeqOneByOne:KK21 | IncidBinomialIdentityRiskDiff | wald | ~. | 50 | null | 1000 | 0.083 | 0.083 | p-value and CI |
| incidence | SeqOneByOne:KK21stepwise | IncidBinomialIdentityRiskDiff | wald | ~. | 50 | null | 1000 | 0.073 | 0.073 | p-value and CI |
| incidence | SeqOneByOne:PocockSimon | IncidBinomialIdentityRiskDiff | wald | ~. | 50 | null | 1000 | 0.077 | 0.077 | p-value and CI |
| incidence | SeqOneByOne:RandomBlockSize | IncidBinomialIdentityRiskDiff | wald | ~. | 50 | null | 1000 | 0.082 | 0.082 | p-value and CI |
| incidence | SeqOneByOne:RandomBlockSize@0.2 | IncidBinomialIdentityRiskDiff | wald | ~. | 50 | null | 1000 | 0.074 | 0.074 | p-value and CI |
| incidence | SeqOneByOne:SPBR | IncidBinomialIdentityRiskDiff | wald | ~. | 50 | null | 1000 | 0.076 | 0.076 | p-value and CI |
| incidence | SeqOneByOne:SPBR@0.2 | IncidBinomialIdentityRiskDiff | wald | ~. | 50 | null | 1000 | 0.081 | 0.081 | p-value and CI |
| incidence | SeqOneByOne:Urn | IncidBinomialIdentityRiskDiff | wald | ~. | 50 | null | 1000 | 0.083 | 0.083 | p-value and CI |
| incidence | Fixed:MatchingGreedyPairSwitching | IncidBinomialIdentityRiskDiff | wald | ~. | 52 | null | 1000 | 0.081 | 0.081 | p-value and CI |
| incidence | Fixed:Bernoulli | IncidBinomialIdentityRiskDiff | wald | ~. | 200 | null | 1000 | 0.079 | 0.079 | p-value and CI |
| incidence | Fixed:Bernoulli@0.2 | IncidBinomialIdentityRiskDiff | wald | ~. | 200 | null | 1000 | 0.068 | 0.068 | p-value and CI |
| incidence | Fixed:BinaryMatch | IncidBinomialIdentityRiskDiff | wald | ~. | 200 | null | 1000 | 0.076 | 0.076 | p-value and CI |
| incidence | Fixed:Blocking | IncidBinomialIdentityRiskDiff | wald | ~. | 200 | null | 1000 | 0.074 | 0.074 | p-value and CI |
| incidence | Fixed:Blocking@0.2 | IncidBinomialIdentityRiskDiff | wald | ~. | 200 | null | 1000 | 0.068 | 0.068 | p-value and CI |
| incidence | Fixed:Greedy | IncidBinomialIdentityRiskDiff | wald | ~. | 200 | null | 1000 | 0.077 | 0.077 | p-value and CI |
| incidence | Fixed:Greedy@0.2 | IncidBinomialIdentityRiskDiff | wald | ~. | 200 | null | 1000 | 0.066 | 0.066 | p-value and CI |
| incidence | Fixed:GreedyDOptimal | IncidBinomialIdentityRiskDiff | wald | ~. | 200 | null | 1000 | 0.077 | 0.077 | p-value and CI |
| incidence | Fixed:GreedyDOptimal@0.2 | IncidBinomialIdentityRiskDiff | wald | ~. | 200 | null | 1000 | 0.066 | 0.066 | p-value and CI |
| incidence | Fixed:iBCRD | IncidBinomialIdentityRiskDiff | wald | ~. | 200 | null | 1000 | 0.072 | 0.072 | p-value and CI |
| incidence | Fixed:iBCRD@0.2 | IncidBinomialIdentityRiskDiff | wald | ~. | 200 | null | 1000 | 0.066 | 0.066 | p-value and CI |
| incidence | Fixed:MatchingGreedyPairSwitching | IncidBinomialIdentityRiskDiff | wald | ~. | 200 | null | 1000 | 0.061 | 0.061 | p-value and CI |
| incidence | Fixed:Optimal | IncidBinomialIdentityRiskDiff | wald | ~. | 200 | null | 1000 | 0.064 | 0.064 | p-value and CI |
| incidence | Fixed:Optimal@0.2 | IncidBinomialIdentityRiskDiff | wald | ~. | 200 | null | 1000 | 0.068 | 0.068 | p-value and CI |
| incidence | Fixed:OptimalBlocks | IncidBinomialIdentityRiskDiff | wald | ~. | 200 | null | 1000 | 0.067 | 0.067 | p-value and CI |
| incidence | Fixed:OptimalBlocks@0.2 | IncidBinomialIdentityRiskDiff | wald | ~. | 200 | null | 1000 | 0.064 | 0.064 | p-value and CI |
| incidence | Fixed:Rerandomization | IncidBinomialIdentityRiskDiff | wald | ~. | 200 | null | 1000 | 0.072 | 0.072 | p-value and CI |
| incidence | Fixed:Rerandomization@0.2 | IncidBinomialIdentityRiskDiff | wald | ~. | 200 | null | 1000 | 0.078 | 0.078 | p-value and CI |
| incidence | SeqOneByOne:Atkinson | IncidBinomialIdentityRiskDiff | wald | ~. | 200 | null | 1000 | 0.077 | 0.077 | p-value and CI |
| incidence | SeqOneByOne:Bernoulli | IncidBinomialIdentityRiskDiff | wald | ~. | 200 | null | 1000 | 0.071 | 0.071 | p-value and CI |
| incidence | SeqOneByOne:Bernoulli@0.2 | IncidBinomialIdentityRiskDiff | wald | ~. | 200 | null | 1000 | 0.073 | 0.073 | p-value and CI |
| incidence | SeqOneByOne:Efron | IncidBinomialIdentityRiskDiff | wald | ~. | 200 | null | 1000 | 0.072 | 0.072 | p-value and CI |
| incidence | SeqOneByOne:iBCRD | IncidBinomialIdentityRiskDiff | wald | ~. | 200 | null | 1000 | 0.076 | 0.076 | p-value and CI |
| incidence | SeqOneByOne:iBCRD@0.2 | IncidBinomialIdentityRiskDiff | wald | ~. | 200 | null | 1000 | 0.075 | 0.075 | p-value and CI |
| incidence | SeqOneByOne:KK14 | IncidBinomialIdentityRiskDiff | wald | ~. | 200 | null | 1000 | 0.074 | 0.074 | p-value and CI |
| incidence | SeqOneByOne:KK21 | IncidBinomialIdentityRiskDiff | wald | ~. | 200 | null | 1000 | 0.069 | 0.069 | p-value and CI |
| incidence | SeqOneByOne:KK21stepwise | IncidBinomialIdentityRiskDiff | wald | ~. | 200 | null | 1000 | 0.065 | 0.065 | p-value and CI |
| incidence | SeqOneByOne:PocockSimon | IncidBinomialIdentityRiskDiff | wald | ~. | 200 | null | 1000 | 0.072 | 0.072 | p-value and CI |
| incidence | SeqOneByOne:RandomBlockSize | IncidBinomialIdentityRiskDiff | wald | ~. | 200 | null | 1000 | 0.07 | 0.07 | p-value and CI |
| incidence | SeqOneByOne:RandomBlockSize@0.2 | IncidBinomialIdentityRiskDiff | wald | ~. | 200 | null | 1000 | 0.084 | 0.084 | p-value and CI |
| incidence | SeqOneByOne:SPBR | IncidBinomialIdentityRiskDiff | wald | ~. | 200 | null | 1000 | 0.07 | 0.07 | p-value and CI |
| incidence | SeqOneByOne:SPBR@0.2 | IncidBinomialIdentityRiskDiff | wald | ~. | 200 | null | 1000 | 0.066 | 0.066 | p-value and CI |
| incidence | SeqOneByOne:Urn | IncidBinomialIdentityRiskDiff | wald | ~. | 200 | null | 1000 | 0.073 | 0.073 | p-value and CI |
| incidence | Fixed:Bernoulli | IncidBinomialIdentityRiskDiff | wald | ~. | 1000 | null | 1000 | 0.013 | 0.013 | p-value and CI |
| incidence | Fixed:Bernoulli@0.2 | IncidBinomialIdentityRiskDiff | wald | ~. | 1000 | null | 1000 | 0.013 | 0.013 | p-value and CI |
| incidence | Fixed:BinaryMatch | IncidBinomialIdentityRiskDiff | wald | ~. | 1000 | null | 1000 | 0.011 | 0.011 | p-value and CI |
| incidence | Fixed:Blocking | IncidBinomialIdentityRiskDiff | wald | ~. | 1000 | null | 1000 | 0.012 | 0.012 | p-value and CI |
| incidence | Fixed:Blocking@0.2 | IncidBinomialIdentityRiskDiff | wald | ~. | 1000 | null | 1000 | 0.015 | 0.015 | p-value and CI |
| incidence | Fixed:Greedy | IncidBinomialIdentityRiskDiff | wald | ~. | 1000 | null | 1000 | 0.011 | 0.011 | p-value and CI |
| incidence | Fixed:Greedy@0.2 | IncidBinomialIdentityRiskDiff | wald | ~. | 1000 | null | 1000 | 0.011 | 0.011 | p-value and CI |
| incidence | Fixed:GreedyDOptimal | IncidBinomialIdentityRiskDiff | wald | ~. | 1000 | null | 1000 | 0.011 | 0.011 | p-value and CI |
| incidence | Fixed:GreedyDOptimal@0.2 | IncidBinomialIdentityRiskDiff | wald | ~. | 1000 | null | 1000 | 0.011 | 0.011 | p-value and CI |
| incidence | Fixed:iBCRD | IncidBinomialIdentityRiskDiff | wald | ~. | 1000 | null | 1000 | 0.014 | 0.014 | p-value and CI |
| incidence | Fixed:iBCRD@0.2 | IncidBinomialIdentityRiskDiff | wald | ~. | 1000 | null | 1000 | 0.012 | 0.012 | p-value and CI |
| incidence | Fixed:MatchingGreedyPairSwitching | IncidBinomialIdentityRiskDiff | wald | ~. | 1000 | null | 1000 | 0.013 | 0.013 | p-value and CI |
| incidence | Fixed:Optimal | IncidBinomialIdentityRiskDiff | wald | ~. | 1000 | null | 1000 | 0.011 | 0.011 | p-value and CI |
| incidence | Fixed:Optimal@0.2 | IncidBinomialIdentityRiskDiff | wald | ~. | 1000 | null | 1000 | 0.017 | 0.017 | p-value and CI |
| incidence | Fixed:OptimalBlocks | IncidBinomialIdentityRiskDiff | wald | ~. | 1000 | null | 1000 | 0.014 | 0.014 | p-value and CI |
| incidence | Fixed:OptimalBlocks@0.2 | IncidBinomialIdentityRiskDiff | wald | ~. | 1000 | null | 1000 | 0.012 | 0.012 | p-value and CI |
| incidence | Fixed:Rerandomization | IncidBinomialIdentityRiskDiff | wald | ~. | 1000 | null | 1000 | 0.01 | 0.01 | p-value and CI |
| incidence | Fixed:Rerandomization@0.2 | IncidBinomialIdentityRiskDiff | wald | ~. | 1000 | null | 1000 | 0.013 | 0.013 | p-value and CI |
| incidence | SeqOneByOne:Atkinson | IncidBinomialIdentityRiskDiff | wald | ~. | 1000 | null | 1000 | 0.011 | 0.011 | p-value and CI |
| incidence | SeqOneByOne:Bernoulli | IncidBinomialIdentityRiskDiff | wald | ~. | 1000 | null | 974 | 0.012 | 0.012 | p-value and CI |
| incidence | SeqOneByOne:Bernoulli@0.2 | IncidBinomialIdentityRiskDiff | wald | ~. | 1000 | null | 960 | 0.011 | 0.011 | p-value and CI |
| incidence | SeqOneByOne:Efron | IncidBinomialIdentityRiskDiff | wald | ~. | 1000 | null | 1000 | 0.013 | 0.013 | p-value and CI |
| incidence | SeqOneByOne:iBCRD | IncidBinomialIdentityRiskDiff | wald | ~. | 1000 | null | 824 | 0.011 | 0.011 | p-value and CI |
| incidence | SeqOneByOne:iBCRD@0.2 | IncidBinomialIdentityRiskDiff | wald | ~. | 1000 | null | 1000 | 0.01 | 0.01 | p-value and CI |
| incidence | SeqOneByOne:KK14 | IncidBinomialIdentityRiskDiff | wald | ~. | 1000 | null | 1000 | 0.013 | 0.013 | p-value and CI |
| incidence | SeqOneByOne:KK21 | IncidBinomialIdentityRiskDiff | wald | ~. | 1000 | null | 1000 | 0.011 | 0.011 | p-value and CI |
| incidence | SeqOneByOne:KK21stepwise | IncidBinomialIdentityRiskDiff | wald | ~. | 1000 | null | 1000 | 0.014 | 0.014 | p-value and CI |
| incidence | SeqOneByOne:PocockSimon | IncidBinomialIdentityRiskDiff | wald | ~. | 1000 | null | 1000 | 0.014 | 0.014 | p-value and CI |
| incidence | SeqOneByOne:RandomBlockSize@0.2 | IncidBinomialIdentityRiskDiff | wald | ~. | 1000 | null | 1000 | 0.01 | 0.01 | p-value and CI |
| incidence | SeqOneByOne:SPBR | IncidBinomialIdentityRiskDiff | wald | ~. | 1000 | null | 1000 | 0.011 | 0.011 | p-value and CI |
| incidence | SeqOneByOne:SPBR@0.2 | IncidBinomialIdentityRiskDiff | wald | ~. | 1000 | null | 1000 | 0.012 | 0.012 | p-value and CI |
| incidence | SeqOneByOne:Urn | IncidBinomialIdentityRiskDiff | wald | ~. | 1000 | null | 1000 | 0.013 | 0.013 | p-value and CI |
| incidence | real:indo_rct:DesignFixedBernoulli | IncidGCompRiskDiff | wald | ~. | 602 | real_null | 500 | 0 | 0 | p-value and CI |
| incidence | real:indo_rct:DesignFixedBernoulli | IncidGCompRiskRatio | wald | ~. | 602 | real_null | 500 | 0 | 0 | p-value and CI |
| incidence | Fixed:BinaryMatch | IncidKKCondLogitGLMMOneLik | wald | ~. | 50 | null | 1000 | 0.42 | 0.42 | p-value and CI |
| incidence | Fixed:Bernoulli | IncidLogBinomial | wald | ~. | 50 | null | 1000 | 0.37 | 0.37 | p-value and CI |
| incidence | Fixed:Bernoulli@0.2 | IncidLogBinomial | wald | ~. | 50 | null | 1000 | 0.35 | 0.35 | p-value and CI |
| incidence | Fixed:BinaryMatch | IncidLogBinomial | wald | ~. | 50 | null | 1000 | 0.36 | 0.36 | p-value and CI |
| incidence | Fixed:Blocking | IncidLogBinomial | wald | ~. | 50 | null | 1000 | 0.38 | 0.38 | p-value and CI |
| incidence | Fixed:Blocking@0.2 | IncidLogBinomial | wald | ~. | 50 | null | 1000 | 0.36 | 0.36 | p-value and CI |
| incidence | Fixed:Greedy | IncidLogBinomial | wald | ~. | 50 | null | 1000 | 0.38 | 0.38 | p-value and CI |
| incidence | Fixed:Greedy@0.2 | IncidLogBinomial | wald | ~. | 50 | null | 1000 | 0.34 | 0.34 | p-value and CI |
| incidence | Fixed:GreedyDOptimal | IncidLogBinomial | wald | ~. | 50 | null | 1000 | 0.38 | 0.38 | p-value and CI |
| incidence | Fixed:GreedyDOptimal@0.2 | IncidLogBinomial | wald | ~. | 50 | null | 1000 | 0.34 | 0.34 | p-value and CI |
| incidence | Fixed:iBCRD | IncidLogBinomial | wald | ~. | 50 | null | 1000 | 0.38 | 0.38 | p-value and CI |
| incidence | Fixed:iBCRD@0.2 | IncidLogBinomial | wald | ~. | 50 | null | 1000 | 0.34 | 0.34 | p-value and CI |
| incidence | Fixed:Optimal | IncidLogBinomial | wald | ~. | 50 | null | 1000 | 0.37 | 0.37 | p-value and CI |
| incidence | Fixed:Optimal@0.2 | IncidLogBinomial | wald | ~. | 50 | null | 1000 | 0.36 | 0.36 | p-value and CI |
| incidence | Fixed:OptimalBlocks | IncidLogBinomial | wald | ~. | 50 | null | 1000 | 0.37 | 0.37 | p-value and CI |
| incidence | Fixed:OptimalBlocks@0.2 | IncidLogBinomial | wald | ~. | 50 | null | 1000 | 0.35 | 0.35 | p-value and CI |
| incidence | Fixed:Rerandomization | IncidLogBinomial | wald | ~. | 50 | null | 1000 | 0.38 | 0.38 | p-value and CI |
| incidence | Fixed:Rerandomization@0.2 | IncidLogBinomial | wald | ~. | 50 | null | 1000 | 0.35 | 0.35 | p-value and CI |
| incidence | SeqOneByOne:Atkinson | IncidLogBinomial | wald | ~. | 50 | null | 1000 | 0.37 | 0.37 | p-value and CI |
| incidence | SeqOneByOne:Bernoulli | IncidLogBinomial | wald | ~. | 50 | null | 1000 | 0.37 | 0.37 | p-value and CI |
| incidence | SeqOneByOne:Bernoulli@0.2 | IncidLogBinomial | wald | ~. | 50 | null | 1000 | 0.34 | 0.34 | p-value and CI |
| incidence | SeqOneByOne:Efron | IncidLogBinomial | wald | ~. | 50 | null | 1000 | 0.36 | 0.36 | p-value and CI |
| incidence | SeqOneByOne:iBCRD | IncidLogBinomial | wald | ~. | 50 | null | 1000 | 0.37 | 0.37 | p-value and CI |
| incidence | SeqOneByOne:iBCRD@0.2 | IncidLogBinomial | wald | ~. | 50 | null | 1000 | 0.34 | 0.34 | p-value and CI |
| incidence | SeqOneByOne:KK14 | IncidLogBinomial | wald | ~. | 50 | null | 1000 | 0.37 | 0.37 | p-value and CI |
| incidence | SeqOneByOne:KK21 | IncidLogBinomial | wald | ~. | 50 | null | 1000 | 0.36 | 0.36 | p-value and CI |
| incidence | SeqOneByOne:KK21stepwise | IncidLogBinomial | wald | ~. | 50 | null | 1000 | 0.38 | 0.38 | p-value and CI |
| incidence | SeqOneByOne:PocockSimon | IncidLogBinomial | wald | ~. | 50 | null | 1000 | 0.36 | 0.36 | p-value and CI |
| incidence | SeqOneByOne:RandomBlockSize | IncidLogBinomial | wald | ~. | 50 | null | 1000 | 0.39 | 0.39 | p-value and CI |
| incidence | SeqOneByOne:RandomBlockSize@0.2 | IncidLogBinomial | wald | ~. | 50 | null | 1000 | 0.34 | 0.34 | p-value and CI |
| incidence | SeqOneByOne:SPBR | IncidLogBinomial | wald | ~. | 50 | null | 1000 | 0.37 | 0.37 | p-value and CI |
| incidence | SeqOneByOne:SPBR@0.2 | IncidLogBinomial | wald | ~. | 50 | null | 1000 | 0.37 | 0.37 | p-value and CI |
| incidence | SeqOneByOne:Urn | IncidLogBinomial | wald | ~. | 50 | null | 1000 | 0.37 | 0.37 | p-value and CI |
| incidence | Fixed:MatchingGreedyPairSwitching | IncidLogBinomial | wald | ~. | 52 | null | 1000 | 0.41 | 0.41 | p-value and CI |
| incidence | real:indo_rct:DesignFixedBernoulli | IncidLogRegr | wald | ~. | 602 | real_null | 500 | 0 | 0 | p-value and CI |
| incidence | real:indo_rct:DesignFixedBernoulli | IncidModifiedPoisson | wald | ~. | 602 | real_null | 500 | 0 | 0 | p-value and CI |
| incidence | real:indo_rct:DesignFixedBernoulli | IncidProbitRegr | wald | ~. | 602 | real_null | 500 | 0 | 0 | p-value and CI |
| incidence | real:indo_rct:DesignFixedBernoulli | IncidRiskDiff | wald | ~. | 602 | real_null | 500 | 0 | 0 | p-value and CI |
| survival | real:cgd:DesignFixedBlocking | SurvivalKMDiff | rand | ~. | 128 | real_null | 500 | 0.004 |  | p-value |
| survival | real:cgd:DesignFixedBlocking | SurvivalKMDiff | rand | ~1 | 128 | real_null | 500 | 0.004 |  | p-value |
| survival | real:cgd:DesignFixedBlocking | SurvivalKMDiff | wald | ~. | 128 | real_null | 500 | 0 | 0 | p-value and CI |
| survival | real:cgd:DesignFixedBlocking | SurvivalKMDiff | wald | ~1 | 128 | real_null | 500 | 0 | 0 | p-value and CI |
| ordinal | real:strep_tb:DesignFixedBernoulli | OrdinalCloglogRegr | lik_ratio | ~. | 107 | real_null | 500 | 1 | 0 | CI |
| ordinal | real:strep_tb:DesignFixedBernoulli | OrdinalCloglogRegr | wald | ~. | 107 | real_null | 500 | 0 | 0 | p-value and CI |
| ordinal | real:strep_tb:DesignFixedBernoulli | OrdinalContRatioRegr | lik_ratio | ~. | 107 | real_null | 500 | 0.17 | 1 | p-value |
| ordinal | real:strep_tb:DesignFixedBernoulli | OrdinalJonckheereTerpstraTest | exact | ~. | 107 | real_null | 500 | 0 | 0 | p-value and CI |
| ordinal | real:strep_tb:DesignFixedBernoulli | OrdinalJonckheereTerpstraTest | exact | ~1 | 107 | real_null | 500 | 0 | 0 | p-value and CI |
| ordinal | real:strep_tb:DesignFixedBernoulli | OrdinalOrderedProbitRegr | lik_ratio | ~. | 107 | real_null | 500 | 1 | 0 | CI |
| ordinal | real:strep_tb:DesignFixedBernoulli | OrdinalOrderedProbitRegr | wald | ~. | 107 | real_null | 500 | 0 | 0 | p-value and CI |
| ordinal | real:strep_tb:DesignFixedBernoulli | OrdinalPropOddsRegr | lik_ratio | ~. | 107 | real_null | 500 | 1 | 0 | CI |
| ordinal | real:strep_tb:DesignFixedBernoulli | OrdinalPropOddsRegr | wald | ~. | 107 | real_null | 500 | 0 | 0 | p-value and CI |

### Null bias (reported, not gated)

4384 estimand cells; flagged (z-test at 0.01 / 4384 and |bias| / SD > 0.1): **20**.

`bias_sd_large_n` (|bias| / SD > 0.1 at the campaign's largest n, 1000): **2** of 1414 cell(s) there; reported, not part of the gate.

| response | design | class | formula | n | null bias | bias / SD |
|---|---|---|---|---|---|---|
| continuous | SeqOneByOne:Efron | ContinQuantileRegr | ~. | 1000 | 0.00829 | 0.1 |
| continuous | SeqOneByOne:Efron | ContinRobustRegr | ~. | 1000 | 0.0067 | 0.1 |

| response | design | class | formula | n | null value | null bias | bias / SD | share below null | non-finite |
|---|---|---|---|---|---|---|---|---|---|
| continuous | Fixed:Optimal@0.2 | ContinQuantileRegr | ~1 | 50 | 0 | 0.0991 | 0.25 | 0.33 | 0.0% |
| continuous | Fixed:Rerandomization@0.2 | ContinQuantileRegr | ~1 | 50 | 0 | 0.0822 | 0.19 | 0.35 | 0.0% |
| incidence | SeqOneByOne:Bernoulli | IncidGCompRiskRatio | ~1 | 50 | 1 | 0.0584 | 0.19 | 0.49 | 0.0% |
| continuous | SeqOneByOne:iBCRD@0.2 | ContinQuantileRegr | ~1 | 50 | 0 | 0.087 | 0.18 | 0.32 | 0.0% |
| incidence | SeqOneByOne:Efron | IncidGCompRiskRatio | ~1 | 50 | 1 | 0.0603 | 0.18 | 0.5 | 0.0% |
| incidence | SeqOneByOne:PocockSimon | IncidGCompRiskRatio | ~1 | 50 | 1 | 0.056 | 0.18 | 0.48 | 0.0% |
| incidence | Fixed:Rerandomization | IncidGCompRiskRatio | ~. | 50 | 1 | 0.0551 | 0.17 | 0.48 | 0.0% |
| incidence | SeqOneByOne:PocockSimon | IncidGCompRiskRatio | ~. | 50 | 1 | 0.0517 | 0.17 | 0.48 | 0.0% |
| continuous | Fixed:GreedyDOptimal@0.2 | ContinQuantileRegr | ~1 | 50 | 0 | 0.0676 | 0.17 | 0.36 | 0.0% |
| continuous | Fixed:Greedy@0.2 | ContinQuantileRegr | ~1 | 50 | 0 | 0.0676 | 0.17 | 0.36 | 0.0% |
| continuous | Fixed:OptimalBlocks@0.2 | ContinQuantileRegr | ~1 | 50 | 0 | 0.0755 | 0.17 | 0.34 | 0.0% |
| incidence | SeqOneByOne:iBCRD | IncidGCompRiskRatio | ~1 | 50 | 1 | 0.0528 | 0.17 | 0.49 | 0.0% |
| incidence | SeqOneByOne:Efron | IncidGCompRiskRatio | ~. | 50 | 1 | 0.0499 | 0.16 | 0.49 | 0.0% |
| incidence | Fixed:Rerandomization | IncidGCompRiskRatio | ~1 | 50 | 1 | 0.0509 | 0.16 | 0.5 | 0.0% |
| incidence | SeqOneByOne:Urn | IncidGCompRiskRatio | ~1 | 50 | 1 | 0.0502 | 0.16 | 0.48 | 0.0% |
| incidence | SeqOneByOne:KK21 | IncidGCompRiskRatio | ~1 | 50 | 1 | 0.0476 | 0.16 | 0.49 | 0.0% |
| incidence | SeqOneByOne:KK21 | IncidKKGCompRiskRatio | ~1 | 50 | 1 | 0.0476 | 0.16 | 0.49 | 0.0% |
| incidence | Fixed:Rerandomization@0.2 | IncidLogBinomial | ~1 | 50 | 0 | -0.0857 | -0.15 | 0.51 | 1.9% |
| incidence | Fixed:Rerandomization@0.2 | IncidModifiedPoisson | ~1 | 50 | 0 | -0.0555 | -0.15 | 0.53 | 0.0% |
| incidence | Fixed:Blocking | IncidGCompRiskRatio | ~. | 50 | 1 | 0.0461 | 0.15 | 0.49 | 0.0% |

### Fit warnings (reported, not gated)

Not recorded: these statistics come from shards that predate the warning columns (v1.1.0-TODO-327).

