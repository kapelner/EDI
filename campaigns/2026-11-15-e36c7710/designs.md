[← Campaign 2026-11-15-e36c7710 summary](README.md)

# Design comparison and power

### Power (reported, not gated)

79380 power cells; see [`summary/power_summary.csv`](summary/power_summary.csv), [`summary/design_comparison.csv`](summary/design_comparison.csv) (paired tests between designs, when the campaign is complete) and the power figures.

69828 paired / unpaired power comparison(s) against the Bernoulli baseline; 21720 with q < 0.05. Table: [`summary/design_comparison.csv`](summary/design_comparison.csv).

The 25 most significant:

| response | n | effect | class | procedure | formula | design | power (design) | power (Bernoulli) | q |
|---|---|---|---|---|---|---|---|---|---|
| count | 200 | power80 | AllSimpleWilcox | rand | ~. | Fixed:Greedy | 0.584 | 0.010 | 1.7e-76 |
| count | 200 | power80 | AllSimpleWilcox | rand | ~. | Fixed:GreedyDOptimal | 0.584 | 0.010 | 1.7e-76 |
| count | 200 | power80 | AllSimpleWilcox | rand | ~1 | Fixed:Greedy | 0.584 | 0.010 | 1.7e-76 |
| count | 200 | power80 | AllSimpleWilcox | rand | ~1 | Fixed:GreedyDOptimal | 0.584 | 0.010 | 1.7e-76 |
| incidence | 50 | power80 | IncidCMH | wald | ~1 | Fixed:Greedy | 0.714 | 0.144 | 3.9e-76 |
| incidence | 50 | power80 | IncidCMH | wald | ~1 | Fixed:GreedyDOptimal | 0.714 | 0.144 | 3.9e-76 |
| incidence | 50 | power80 | IncidProbitRegr | lik_ratio | ~. | SeqOneByOne:Urn | 0.072 | 0.714 | 3.9e-76 |
| incidence | 50 | power80 | IncidGCompRiskDiff | wald | ~1 | SeqOneByOne:Urn | 0.064 | 0.674 | 6e-76 |
| incidence | 50 | power80 | IncidRiskDiff | wald | ~1 | SeqOneByOne:Urn | 0.064 | 0.674 | 6e-76 |
| incidence | 50 | power80 | IncidWald | wald | ~. | SeqOneByOne:Urn | 0.064 | 0.674 | 6e-76 |
| incidence | 50 | power80 | IncidWald | wald | ~1 | SeqOneByOne:Urn | 0.064 | 0.674 | 6e-76 |
| incidence | 50 | power80 | IncidLogBinomial | gradient | ~1 | SeqOneByOne:Urn | 0.050 | 0.659 | 1.1e-75 |
| incidence | 50 | power80 | IncidLogRegr | score | ~1 | SeqOneByOne:Urn | 0.050 | 0.656 | 1.5e-75 |
| incidence | 50 | power80 | IncidLogRegr | wald | ~. | SeqOneByOne:Urn | 0.046 | 0.652 | 1.5e-75 |
| incidence | 50 | power80 | IncidMiettinenNurminenRiskDiff | wald | ~. | SeqOneByOne:Urn | 0.046 | 0.652 | 1.5e-75 |
| incidence | 50 | power80 | IncidMiettinenNurminenRiskDiff | wald | ~1 | SeqOneByOne:Urn | 0.046 | 0.652 | 1.5e-75 |
| incidence | 50 | power80 | IncidProbitRegr | score | ~1 | SeqOneByOne:Urn | 0.050 | 0.656 | 1.5e-75 |
| incidence | 50 | power80 | IncidNewcombeRiskDiff | wald | ~. | SeqOneByOne:Urn | 0.050 | 0.654 | 2.5e-75 |
| incidence | 50 | power80 | IncidNewcombeRiskDiff | wald | ~1 | SeqOneByOne:Urn | 0.050 | 0.654 | 2.5e-75 |
| incidence | 50 | power80 | IncidCMH | wald | ~. | Fixed:Greedy | 0.710 | 0.142 | 3.8e-75 |
| incidence | 50 | power80 | IncidCMH | wald | ~. | Fixed:GreedyDOptimal | 0.710 | 0.142 | 3.8e-75 |
| incidence | 50 | power80 | IncidLogBinomial | score | ~1 | SeqOneByOne:Urn | 0.080 | 0.695 | 3.8e-75 |
| incidence | 50 | power80 | IncidLogRegr | gradient | ~1 | SeqOneByOne:Urn | 0.056 | 0.664 | 3.8e-75 |
| incidence | 50 | power80 | IncidLogRegr | lik_ratio | ~1 | SeqOneByOne:Urn | 0.056 | 0.664 | 3.8e-75 |
| incidence | 50 | power80 | IncidProbitRegr | gradient | ~1 | SeqOneByOne:Urn | 0.056 | 0.664 | 3.8e-75 |

[← Campaign 2026-11-15-e36c7710 summary](README.md)
