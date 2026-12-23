[← Campaign 2026-12-16-07f89a8a summary](README.md)

# Low-yield cells

### Low yield (reported, not gated)

1684 cell(s) with at least 30 replicates have a finite p-value, or (null cells of a procedure with a CI) a finite CI, in fewer than 0.5 of their replicates (`low_yield_summary.csv`). The size / coverage tests use only the finite results, so these cells are mostly untested: a class that stops producing results shows up here.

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
| incidence | Fixed:Bernoulli | IncidBinomialIdentityRiskDiff | wald | ~. | 50 | null | 1000 | 0.24 | 0.24 | p-value and CI |
| incidence | Fixed:Bernoulli@0.2 | IncidBinomialIdentityRiskDiff | wald | ~. | 50 | null | 1000 | 0.22 | 0.22 | p-value and CI |
| incidence | Fixed:BinaryMatch | IncidBinomialIdentityRiskDiff | wald | ~. | 50 | null | 1000 | 0.23 | 0.23 | p-value and CI |
| incidence | Fixed:Blocking | IncidBinomialIdentityRiskDiff | wald | ~. | 50 | null | 1000 | 0.23 | 0.23 | p-value and CI |
| incidence | Fixed:Blocking@0.2 | IncidBinomialIdentityRiskDiff | wald | ~. | 50 | null | 1000 | 0.22 | 0.22 | p-value and CI |
| incidence | Fixed:Greedy | IncidBinomialIdentityRiskDiff | wald | ~. | 50 | null | 1000 | 0.23 | 0.23 | p-value and CI |
| incidence | Fixed:Greedy@0.2 | IncidBinomialIdentityRiskDiff | wald | ~. | 50 | null | 1000 | 0.24 | 0.24 | p-value and CI |
| incidence | Fixed:GreedyDOptimal | IncidBinomialIdentityRiskDiff | wald | ~. | 50 | null | 1000 | 0.23 | 0.23 | p-value and CI |
| incidence | Fixed:GreedyDOptimal@0.2 | IncidBinomialIdentityRiskDiff | wald | ~. | 50 | null | 1000 | 0.24 | 0.24 | p-value and CI |
| incidence | Fixed:iBCRD | IncidBinomialIdentityRiskDiff | wald | ~. | 50 | null | 1000 | 0.23 | 0.23 | p-value and CI |
| incidence | Fixed:iBCRD@0.2 | IncidBinomialIdentityRiskDiff | wald | ~. | 50 | null | 1000 | 0.23 | 0.23 | p-value and CI |
| incidence | Fixed:Optimal | IncidBinomialIdentityRiskDiff | wald | ~. | 50 | null | 1000 | 0.23 | 0.23 | p-value and CI |
| incidence | Fixed:Optimal@0.2 | IncidBinomialIdentityRiskDiff | wald | ~. | 50 | null | 1000 | 0.24 | 0.24 | p-value and CI |
| incidence | Fixed:OptimalBlocks | IncidBinomialIdentityRiskDiff | wald | ~. | 50 | null | 1000 | 0.24 | 0.24 | p-value and CI |
| incidence | Fixed:OptimalBlocks@0.2 | IncidBinomialIdentityRiskDiff | wald | ~. | 50 | null | 1000 | 0.22 | 0.22 | p-value and CI |
| incidence | Fixed:Rerandomization | IncidBinomialIdentityRiskDiff | wald | ~. | 50 | null | 1000 | 0.23 | 0.23 | p-value and CI |
| incidence | Fixed:Rerandomization@0.2 | IncidBinomialIdentityRiskDiff | wald | ~. | 50 | null | 1000 | 0.23 | 0.23 | p-value and CI |
| incidence | SeqOneByOne:Atkinson | IncidBinomialIdentityRiskDiff | wald | ~. | 50 | null | 1000 | 0.22 | 0.22 | p-value and CI |
| incidence | SeqOneByOne:Bernoulli | IncidBinomialIdentityRiskDiff | wald | ~. | 50 | null | 1000 | 0.24 | 0.24 | p-value and CI |
| incidence | SeqOneByOne:Bernoulli@0.2 | IncidBinomialIdentityRiskDiff | wald | ~. | 50 | null | 1000 | 0.21 | 0.21 | p-value and CI |
| incidence | SeqOneByOne:Efron | IncidBinomialIdentityRiskDiff | wald | ~. | 50 | null | 1000 | 0.25 | 0.25 | p-value and CI |
| incidence | SeqOneByOne:iBCRD | IncidBinomialIdentityRiskDiff | wald | ~. | 50 | null | 1000 | 0.23 | 0.23 | p-value and CI |
| incidence | SeqOneByOne:iBCRD@0.2 | IncidBinomialIdentityRiskDiff | wald | ~. | 50 | null | 1000 | 0.22 | 0.22 | p-value and CI |
| incidence | SeqOneByOne:KK14 | IncidBinomialIdentityRiskDiff | wald | ~. | 50 | null | 1000 | 0.24 | 0.24 | p-value and CI |
| incidence | SeqOneByOne:KK21 | IncidBinomialIdentityRiskDiff | wald | ~. | 50 | null | 1000 | 0.23 | 0.23 | p-value and CI |
| incidence | SeqOneByOne:KK21stepwise | IncidBinomialIdentityRiskDiff | wald | ~. | 50 | null | 1000 | 0.25 | 0.25 | p-value and CI |
| incidence | SeqOneByOne:PocockSimon | IncidBinomialIdentityRiskDiff | wald | ~. | 50 | null | 1000 | 0.24 | 0.24 | p-value and CI |
| incidence | SeqOneByOne:RandomBlockSize | IncidBinomialIdentityRiskDiff | wald | ~. | 50 | null | 1000 | 0.24 | 0.24 | p-value and CI |
| incidence | SeqOneByOne:RandomBlockSize@0.2 | IncidBinomialIdentityRiskDiff | wald | ~. | 50 | null | 1000 | 0.22 | 0.22 | p-value and CI |
| incidence | SeqOneByOne:SPBR | IncidBinomialIdentityRiskDiff | wald | ~. | 50 | null | 1000 | 0.23 | 0.23 | p-value and CI |
| incidence | SeqOneByOne:SPBR@0.2 | IncidBinomialIdentityRiskDiff | wald | ~. | 50 | null | 1000 | 0.21 | 0.21 | p-value and CI |
| incidence | SeqOneByOne:Urn | IncidBinomialIdentityRiskDiff | wald | ~. | 50 | null | 1000 | 0.24 | 0.24 | p-value and CI |
| incidence | Fixed:MatchingGreedyPairSwitching | IncidBinomialIdentityRiskDiff | wald | ~. | 52 | null | 1000 | 0.28 | 0.28 | p-value and CI |
| incidence | Fixed:Bernoulli | IncidBinomialIdentityRiskDiff | wald | ~. | 50 | power20 | 500 | 0.33 |  | p-value |
| incidence | Fixed:Bernoulli@0.2 | IncidBinomialIdentityRiskDiff | wald | ~. | 50 | power20 | 500 | 0.28 |  | p-value |
| incidence | Fixed:BinaryMatch | IncidBinomialIdentityRiskDiff | wald | ~. | 50 | power20 | 500 | 0.33 |  | p-value |
| incidence | Fixed:Blocking | IncidBinomialIdentityRiskDiff | wald | ~. | 50 | power20 | 500 | 0.35 |  | p-value |
| incidence | Fixed:Blocking@0.2 | IncidBinomialIdentityRiskDiff | wald | ~. | 50 | power20 | 500 | 0.3 |  | p-value |
| incidence | Fixed:Greedy | IncidBinomialIdentityRiskDiff | wald | ~. | 50 | power20 | 500 | 0.37 |  | p-value |
| incidence | Fixed:Greedy@0.2 | IncidBinomialIdentityRiskDiff | wald | ~. | 50 | power20 | 500 | 0.33 |  | p-value |
| incidence | Fixed:GreedyDOptimal | IncidBinomialIdentityRiskDiff | wald | ~. | 50 | power20 | 500 | 0.37 |  | p-value |
| incidence | Fixed:GreedyDOptimal@0.2 | IncidBinomialIdentityRiskDiff | wald | ~. | 50 | power20 | 500 | 0.33 |  | p-value |
| incidence | Fixed:iBCRD | IncidBinomialIdentityRiskDiff | wald | ~. | 50 | power20 | 500 | 0.36 |  | p-value |
| incidence | Fixed:iBCRD@0.2 | IncidBinomialIdentityRiskDiff | wald | ~. | 50 | power20 | 500 | 0.28 |  | p-value |
| incidence | Fixed:Optimal | IncidBinomialIdentityRiskDiff | wald | ~. | 50 | power20 | 500 | 0.34 |  | p-value |
| incidence | Fixed:Optimal@0.2 | IncidBinomialIdentityRiskDiff | wald | ~. | 50 | power20 | 500 | 0.32 |  | p-value |
| incidence | Fixed:OptimalBlocks | IncidBinomialIdentityRiskDiff | wald | ~. | 50 | power20 | 500 | 0.33 |  | p-value |
| incidence | Fixed:OptimalBlocks@0.2 | IncidBinomialIdentityRiskDiff | wald | ~. | 50 | power20 | 500 | 0.27 |  | p-value |
| incidence | Fixed:Rerandomization | IncidBinomialIdentityRiskDiff | wald | ~. | 50 | power20 | 500 | 0.34 |  | p-value |
| incidence | Fixed:Rerandomization@0.2 | IncidBinomialIdentityRiskDiff | wald | ~. | 50 | power20 | 500 | 0.3 |  | p-value |
| incidence | SeqOneByOne:Atkinson | IncidBinomialIdentityRiskDiff | wald | ~. | 50 | power20 | 500 | 0.34 |  | p-value |
| incidence | SeqOneByOne:Bernoulli | IncidBinomialIdentityRiskDiff | wald | ~. | 50 | power20 | 500 | 0.34 |  | p-value |
| incidence | SeqOneByOne:Bernoulli@0.2 | IncidBinomialIdentityRiskDiff | wald | ~. | 50 | power20 | 500 | 0.28 |  | p-value |
| incidence | SeqOneByOne:Efron | IncidBinomialIdentityRiskDiff | wald | ~. | 50 | power20 | 500 | 0.34 |  | p-value |
| incidence | SeqOneByOne:iBCRD | IncidBinomialIdentityRiskDiff | wald | ~. | 50 | power20 | 500 | 0.33 |  | p-value |
| incidence | SeqOneByOne:iBCRD@0.2 | IncidBinomialIdentityRiskDiff | wald | ~. | 50 | power20 | 500 | 0.27 |  | p-value |
| incidence | SeqOneByOne:KK14 | IncidBinomialIdentityRiskDiff | wald | ~. | 50 | power20 | 500 | 0.32 |  | p-value |
| incidence | SeqOneByOne:KK21 | IncidBinomialIdentityRiskDiff | wald | ~. | 50 | power20 | 500 | 0.32 |  | p-value |
| incidence | SeqOneByOne:KK21stepwise | IncidBinomialIdentityRiskDiff | wald | ~. | 50 | power20 | 500 | 0.32 |  | p-value |
| incidence | SeqOneByOne:PocockSimon | IncidBinomialIdentityRiskDiff | wald | ~. | 50 | power20 | 500 | 0.36 |  | p-value |
| incidence | SeqOneByOne:RandomBlockSize | IncidBinomialIdentityRiskDiff | wald | ~. | 50 | power20 | 500 | 0.33 |  | p-value |
| incidence | SeqOneByOne:RandomBlockSize@0.2 | IncidBinomialIdentityRiskDiff | wald | ~. | 50 | power20 | 500 | 0.31 |  | p-value |
| incidence | SeqOneByOne:SPBR | IncidBinomialIdentityRiskDiff | wald | ~. | 50 | power20 | 500 | 0.31 |  | p-value |
| incidence | SeqOneByOne:SPBR@0.2 | IncidBinomialIdentityRiskDiff | wald | ~. | 50 | power20 | 500 | 0.32 |  | p-value |
| incidence | SeqOneByOne:Urn | IncidBinomialIdentityRiskDiff | wald | ~. | 50 | power20 | 500 | 0.34 |  | p-value |
| incidence | Fixed:MatchingGreedyPairSwitching | IncidBinomialIdentityRiskDiff | wald | ~. | 52 | power20 | 500 | 0.38 |  | p-value |
| incidence | Fixed:Bernoulli | IncidBinomialIdentityRiskDiff | wald | ~. | 50 | power50 | 500 | 0.34 |  | p-value |
| incidence | Fixed:Bernoulli@0.2 | IncidBinomialIdentityRiskDiff | wald | ~. | 50 | power50 | 500 | 0.27 |  | p-value |
| incidence | Fixed:BinaryMatch | IncidBinomialIdentityRiskDiff | wald | ~. | 50 | power50 | 500 | 0.33 |  | p-value |
| incidence | Fixed:Blocking | IncidBinomialIdentityRiskDiff | wald | ~. | 50 | power50 | 500 | 0.28 |  | p-value |
| incidence | Fixed:Blocking@0.2 | IncidBinomialIdentityRiskDiff | wald | ~. | 50 | power50 | 500 | 0.27 |  | p-value |
| incidence | Fixed:Greedy | IncidBinomialIdentityRiskDiff | wald | ~. | 50 | power50 | 500 | 0.34 |  | p-value |
| incidence | Fixed:Greedy@0.2 | IncidBinomialIdentityRiskDiff | wald | ~. | 50 | power50 | 500 | 0.3 |  | p-value |
| incidence | Fixed:GreedyDOptimal | IncidBinomialIdentityRiskDiff | wald | ~. | 50 | power50 | 500 | 0.34 |  | p-value |
| incidence | Fixed:GreedyDOptimal@0.2 | IncidBinomialIdentityRiskDiff | wald | ~. | 50 | power50 | 500 | 0.3 |  | p-value |
| incidence | Fixed:iBCRD | IncidBinomialIdentityRiskDiff | wald | ~. | 50 | power50 | 500 | 0.3 |  | p-value |
| incidence | Fixed:iBCRD@0.2 | IncidBinomialIdentityRiskDiff | wald | ~. | 50 | power50 | 500 | 0.29 |  | p-value |
| incidence | Fixed:Optimal | IncidBinomialIdentityRiskDiff | wald | ~. | 50 | power50 | 500 | 0.34 |  | p-value |
| incidence | Fixed:Optimal@0.2 | IncidBinomialIdentityRiskDiff | wald | ~. | 50 | power50 | 500 | 0.28 |  | p-value |
| incidence | Fixed:OptimalBlocks | IncidBinomialIdentityRiskDiff | wald | ~. | 50 | power50 | 500 | 0.31 |  | p-value |
| incidence | Fixed:OptimalBlocks@0.2 | IncidBinomialIdentityRiskDiff | wald | ~. | 50 | power50 | 500 | 0.27 |  | p-value |
| incidence | Fixed:Rerandomization | IncidBinomialIdentityRiskDiff | wald | ~. | 50 | power50 | 500 | 0.3 |  | p-value |
| incidence | Fixed:Rerandomization@0.2 | IncidBinomialIdentityRiskDiff | wald | ~. | 50 | power50 | 500 | 0.3 |  | p-value |
| incidence | SeqOneByOne:Atkinson | IncidBinomialIdentityRiskDiff | wald | ~. | 50 | power50 | 500 | 0.33 |  | p-value |
| incidence | SeqOneByOne:Bernoulli | IncidBinomialIdentityRiskDiff | wald | ~. | 50 | power50 | 500 | 0.32 |  | p-value |
| incidence | SeqOneByOne:Bernoulli@0.2 | IncidBinomialIdentityRiskDiff | wald | ~. | 50 | power50 | 500 | 0.27 |  | p-value |
| incidence | SeqOneByOne:Efron | IncidBinomialIdentityRiskDiff | wald | ~. | 50 | power50 | 500 | 0.34 |  | p-value |
| incidence | SeqOneByOne:iBCRD | IncidBinomialIdentityRiskDiff | wald | ~. | 50 | power50 | 500 | 0.37 |  | p-value |
| incidence | SeqOneByOne:iBCRD@0.2 | IncidBinomialIdentityRiskDiff | wald | ~. | 50 | power50 | 500 | 0.28 |  | p-value |
| incidence | SeqOneByOne:KK14 | IncidBinomialIdentityRiskDiff | wald | ~. | 50 | power50 | 500 | 0.35 |  | p-value |
| incidence | SeqOneByOne:KK21 | IncidBinomialIdentityRiskDiff | wald | ~. | 50 | power50 | 500 | 0.35 |  | p-value |
| incidence | SeqOneByOne:KK21stepwise | IncidBinomialIdentityRiskDiff | wald | ~. | 50 | power50 | 500 | 0.38 |  | p-value |
| incidence | SeqOneByOne:PocockSimon | IncidBinomialIdentityRiskDiff | wald | ~. | 50 | power50 | 500 | 0.33 |  | p-value |
| incidence | SeqOneByOne:RandomBlockSize | IncidBinomialIdentityRiskDiff | wald | ~. | 50 | power50 | 500 | 0.28 |  | p-value |
| incidence | SeqOneByOne:RandomBlockSize@0.2 | IncidBinomialIdentityRiskDiff | wald | ~. | 50 | power50 | 500 | 0.27 |  | p-value |
| incidence | SeqOneByOne:SPBR | IncidBinomialIdentityRiskDiff | wald | ~. | 50 | power50 | 500 | 0.3 |  | p-value |
| incidence | SeqOneByOne:SPBR@0.2 | IncidBinomialIdentityRiskDiff | wald | ~. | 50 | power50 | 500 | 0.28 |  | p-value |
| incidence | SeqOneByOne:Urn | IncidBinomialIdentityRiskDiff | wald | ~. | 50 | power50 | 500 | 0.33 |  | p-value |
| incidence | Fixed:MatchingGreedyPairSwitching | IncidBinomialIdentityRiskDiff | wald | ~. | 52 | power50 | 500 | 0.35 |  | p-value |
| incidence | Fixed:Bernoulli | IncidBinomialIdentityRiskDiff | wald | ~. | 50 | power80 | 500 | 0.25 |  | p-value |
| incidence | Fixed:Bernoulli@0.2 | IncidBinomialIdentityRiskDiff | wald | ~. | 50 | power80 | 500 | 0.24 |  | p-value |
| incidence | Fixed:BinaryMatch | IncidBinomialIdentityRiskDiff | wald | ~. | 50 | power80 | 500 | 0.25 |  | p-value |
| incidence | Fixed:Blocking | IncidBinomialIdentityRiskDiff | wald | ~. | 50 | power80 | 500 | 0.24 |  | p-value |
| incidence | Fixed:Blocking@0.2 | IncidBinomialIdentityRiskDiff | wald | ~. | 50 | power80 | 500 | 0.23 |  | p-value |
| incidence | Fixed:Greedy | IncidBinomialIdentityRiskDiff | wald | ~. | 50 | power80 | 500 | 0.25 |  | p-value |
| incidence | Fixed:Greedy@0.2 | IncidBinomialIdentityRiskDiff | wald | ~. | 50 | power80 | 500 | 0.24 |  | p-value |
| incidence | Fixed:GreedyDOptimal | IncidBinomialIdentityRiskDiff | wald | ~. | 50 | power80 | 500 | 0.25 |  | p-value |
| incidence | Fixed:GreedyDOptimal@0.2 | IncidBinomialIdentityRiskDiff | wald | ~. | 50 | power80 | 500 | 0.24 |  | p-value |
| incidence | Fixed:iBCRD | IncidBinomialIdentityRiskDiff | wald | ~. | 50 | power80 | 500 | 0.25 |  | p-value |
| incidence | Fixed:iBCRD@0.2 | IncidBinomialIdentityRiskDiff | wald | ~. | 50 | power80 | 500 | 0.21 |  | p-value |
| incidence | Fixed:Optimal | IncidBinomialIdentityRiskDiff | wald | ~. | 50 | power80 | 500 | 0.25 |  | p-value |
| incidence | Fixed:Optimal@0.2 | IncidBinomialIdentityRiskDiff | wald | ~. | 50 | power80 | 500 | 0.23 |  | p-value |
| incidence | Fixed:OptimalBlocks | IncidBinomialIdentityRiskDiff | wald | ~. | 50 | power80 | 500 | 0.22 |  | p-value |
| incidence | Fixed:OptimalBlocks@0.2 | IncidBinomialIdentityRiskDiff | wald | ~. | 50 | power80 | 500 | 0.23 |  | p-value |
| incidence | Fixed:Rerandomization | IncidBinomialIdentityRiskDiff | wald | ~. | 50 | power80 | 500 | 0.24 |  | p-value |
| incidence | Fixed:Rerandomization@0.2 | IncidBinomialIdentityRiskDiff | wald | ~. | 50 | power80 | 500 | 0.22 |  | p-value |
| incidence | SeqOneByOne:Atkinson | IncidBinomialIdentityRiskDiff | wald | ~. | 50 | power80 | 500 | 0.25 |  | p-value |
| incidence | SeqOneByOne:Bernoulli | IncidBinomialIdentityRiskDiff | wald | ~. | 50 | power80 | 500 | 0.22 |  | p-value |
| incidence | SeqOneByOne:Bernoulli@0.2 | IncidBinomialIdentityRiskDiff | wald | ~. | 50 | power80 | 500 | 0.21 |  | p-value |
| incidence | SeqOneByOne:Efron | IncidBinomialIdentityRiskDiff | wald | ~. | 50 | power80 | 500 | 0.26 |  | p-value |
| incidence | SeqOneByOne:iBCRD | IncidBinomialIdentityRiskDiff | wald | ~. | 50 | power80 | 500 | 0.24 |  | p-value |
| incidence | SeqOneByOne:iBCRD@0.2 | IncidBinomialIdentityRiskDiff | wald | ~. | 50 | power80 | 500 | 0.22 |  | p-value |
| incidence | SeqOneByOne:KK14 | IncidBinomialIdentityRiskDiff | wald | ~. | 50 | power80 | 500 | 0.27 |  | p-value |
| incidence | SeqOneByOne:KK21 | IncidBinomialIdentityRiskDiff | wald | ~. | 50 | power80 | 500 | 0.23 |  | p-value |
| incidence | SeqOneByOne:KK21stepwise | IncidBinomialIdentityRiskDiff | wald | ~. | 50 | power80 | 500 | 0.26 |  | p-value |
| incidence | SeqOneByOne:PocockSimon | IncidBinomialIdentityRiskDiff | wald | ~. | 50 | power80 | 500 | 0.22 |  | p-value |
| incidence | SeqOneByOne:RandomBlockSize | IncidBinomialIdentityRiskDiff | wald | ~. | 50 | power80 | 500 | 0.21 |  | p-value |
| incidence | SeqOneByOne:RandomBlockSize@0.2 | IncidBinomialIdentityRiskDiff | wald | ~. | 50 | power80 | 500 | 0.23 |  | p-value |
| incidence | SeqOneByOne:SPBR | IncidBinomialIdentityRiskDiff | wald | ~. | 50 | power80 | 500 | 0.24 |  | p-value |
| incidence | SeqOneByOne:SPBR@0.2 | IncidBinomialIdentityRiskDiff | wald | ~. | 50 | power80 | 500 | 0.23 |  | p-value |
| incidence | SeqOneByOne:Urn | IncidBinomialIdentityRiskDiff | wald | ~. | 50 | power80 | 500 | 0.24 |  | p-value |
| incidence | Fixed:MatchingGreedyPairSwitching | IncidBinomialIdentityRiskDiff | wald | ~. | 52 | power80 | 500 | 0.24 |  | p-value |
| incidence | real:indo_rct:DesignFixedBernoulli | IncidGCompRiskDiff | wald | ~. | 602 | real_null | 500 | 0 | 0 | p-value and CI |
| incidence | real:indo_rct:DesignFixedBernoulli | IncidGCompRiskRatio | wald | ~. | 602 | real_null | 500 | 0 | 0 | p-value and CI |
| incidence | Fixed:BinaryMatch | IncidKKCondLogitGLMMOneLik | gradient | ~. | 50 | null | 1000 | 0.55 | 0.47 | CI |
| incidence | Fixed:BinaryMatch | IncidKKCondLogitGLMMOneLik | gradient | ~. | 50 | power20 | 500 | 0.48 |  | p-value |
| incidence | Fixed:BinaryMatch | IncidKKCondLogitGLMMOneLik | gradient | ~. | 50 | power50 | 500 | 0.41 |  | p-value |
| incidence | Fixed:BinaryMatch | IncidKKCondLogitGLMMOneLik | gradient | ~. | 50 | power80 | 500 | 0.32 |  | p-value |
| incidence | SeqOneByOne:KK14 | IncidKKCondLogitGLMMOneLik | gradient | ~. | 50 | power80 | 500 | 0.49 |  | p-value |
| incidence | SeqOneByOne:KK21 | IncidKKCondLogitGLMMOneLik | gradient | ~. | 50 | power80 | 500 | 0.4 |  | p-value |
| incidence | SeqOneByOne:KK21stepwise | IncidKKCondLogitGLMMOneLik | gradient | ~. | 50 | power80 | 500 | 0.44 |  | p-value |
| incidence | Fixed:BinaryMatch | IncidKKCondLogitGLMMOneLik | lik_ratio | ~. | 50 | power20 | 500 | 0.48 |  | p-value |
| incidence | Fixed:BinaryMatch | IncidKKCondLogitGLMMOneLik | lik_ratio | ~. | 50 | power50 | 500 | 0.41 |  | p-value |
| incidence | Fixed:BinaryMatch | IncidKKCondLogitGLMMOneLik | lik_ratio | ~. | 50 | power80 | 500 | 0.32 |  | p-value |
| incidence | SeqOneByOne:KK14 | IncidKKCondLogitGLMMOneLik | lik_ratio | ~. | 50 | power80 | 500 | 0.49 |  | p-value |
| incidence | SeqOneByOne:KK21 | IncidKKCondLogitGLMMOneLik | lik_ratio | ~. | 50 | power80 | 500 | 0.4 |  | p-value |
| incidence | SeqOneByOne:KK21stepwise | IncidKKCondLogitGLMMOneLik | lik_ratio | ~. | 50 | power80 | 500 | 0.44 |  | p-value |
| incidence | Fixed:BinaryMatch | IncidKKCondLogitGLMMOneLik | score | ~. | 50 | power20 | 500 | 0.48 |  | p-value |
| incidence | Fixed:BinaryMatch | IncidKKCondLogitGLMMOneLik | score | ~. | 50 | power50 | 500 | 0.41 |  | p-value |
| incidence | Fixed:BinaryMatch | IncidKKCondLogitGLMMOneLik | score | ~. | 50 | power80 | 500 | 0.32 |  | p-value |
| incidence | SeqOneByOne:KK14 | IncidKKCondLogitGLMMOneLik | score | ~. | 50 | power80 | 500 | 0.49 |  | p-value |
| incidence | SeqOneByOne:KK21 | IncidKKCondLogitGLMMOneLik | score | ~. | 50 | power80 | 500 | 0.4 |  | p-value |
| incidence | SeqOneByOne:KK21stepwise | IncidKKCondLogitGLMMOneLik | score | ~. | 50 | power80 | 500 | 0.44 |  | p-value |
| incidence | Fixed:BinaryMatch | IncidKKCondLogitGLMMOneLik | wald | ~. | 50 | null | 1000 | 0.38 | 0.38 | p-value and CI |
| incidence | SeqOneByOne:KK21 | IncidKKCondLogitGLMMOneLik | wald | ~. | 50 | null | 1000 | 0.47 | 0.47 | p-value and CI |
| incidence | SeqOneByOne:KK21stepwise | IncidKKCondLogitGLMMOneLik | wald | ~. | 50 | null | 1000 | 0.48 | 0.48 | p-value and CI |
| incidence | Fixed:BinaryMatch | IncidKKCondLogitGLMMOneLik | wald | ~. | 50 | power20 | 500 | 0.34 |  | p-value |
| incidence | SeqOneByOne:KK21 | IncidKKCondLogitGLMMOneLik | wald | ~. | 50 | power20 | 500 | 0.43 |  | p-value |
| incidence | SeqOneByOne:KK21stepwise | IncidKKCondLogitGLMMOneLik | wald | ~. | 50 | power20 | 500 | 0.42 |  | p-value |
| incidence | Fixed:BinaryMatch | IncidKKCondLogitGLMMOneLik | wald | ~. | 50 | power50 | 500 | 0.24 |  | p-value |
| incidence | SeqOneByOne:KK14 | IncidKKCondLogitGLMMOneLik | wald | ~. | 50 | power50 | 500 | 0.41 |  | p-value |
| incidence | SeqOneByOne:KK21 | IncidKKCondLogitGLMMOneLik | wald | ~. | 50 | power50 | 500 | 0.31 |  | p-value |
| incidence | SeqOneByOne:KK21stepwise | IncidKKCondLogitGLMMOneLik | wald | ~. | 50 | power50 | 500 | 0.3 |  | p-value |
| incidence | Fixed:BinaryMatch | IncidKKCondLogitGLMMOneLik | wald | ~. | 50 | power80 | 500 | 0.14 |  | p-value |
| incidence | SeqOneByOne:KK14 | IncidKKCondLogitGLMMOneLik | wald | ~. | 50 | power80 | 500 | 0.26 |  | p-value |
| incidence | SeqOneByOne:KK21 | IncidKKCondLogitGLMMOneLik | wald | ~. | 50 | power80 | 500 | 0.21 |  | p-value |
| incidence | SeqOneByOne:KK21stepwise | IncidKKCondLogitGLMMOneLik | wald | ~. | 50 | power80 | 500 | 0.21 |  | p-value |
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
| incidence | Fixed:Bernoulli | IncidLogBinomial | wald | ~. | 50 | power20 | 500 | 0.2 |  | p-value |
| incidence | Fixed:Bernoulli@0.2 | IncidLogBinomial | wald | ~. | 50 | power20 | 500 | 0.21 |  | p-value |
| incidence | Fixed:BinaryMatch | IncidLogBinomial | wald | ~. | 50 | power20 | 500 | 0.15 |  | p-value |
| incidence | Fixed:Blocking | IncidLogBinomial | wald | ~. | 50 | power20 | 500 | 0.18 |  | p-value |
| incidence | Fixed:Blocking@0.2 | IncidLogBinomial | wald | ~. | 50 | power20 | 500 | 0.23 |  | p-value |
| incidence | Fixed:Greedy | IncidLogBinomial | wald | ~. | 50 | power20 | 500 | 0.22 |  | p-value |
| incidence | Fixed:Greedy@0.2 | IncidLogBinomial | wald | ~. | 50 | power20 | 500 | 0.21 |  | p-value |
| incidence | Fixed:GreedyDOptimal | IncidLogBinomial | wald | ~. | 50 | power20 | 500 | 0.22 |  | p-value |
| incidence | Fixed:GreedyDOptimal@0.2 | IncidLogBinomial | wald | ~. | 50 | power20 | 500 | 0.21 |  | p-value |
| incidence | Fixed:iBCRD | IncidLogBinomial | wald | ~. | 50 | power20 | 500 | 0.18 |  | p-value |
| incidence | Fixed:iBCRD@0.2 | IncidLogBinomial | wald | ~. | 50 | power20 | 500 | 0.26 |  | p-value |
| incidence | Fixed:Optimal | IncidLogBinomial | wald | ~. | 50 | power20 | 500 | 0.19 |  | p-value |
| incidence | Fixed:Optimal@0.2 | IncidLogBinomial | wald | ~. | 50 | power20 | 500 | 0.22 |  | p-value |
| incidence | Fixed:OptimalBlocks | IncidLogBinomial | wald | ~. | 50 | power20 | 500 | 0.16 |  | p-value |
| incidence | Fixed:OptimalBlocks@0.2 | IncidLogBinomial | wald | ~. | 50 | power20 | 500 | 0.19 |  | p-value |
| incidence | Fixed:Rerandomization | IncidLogBinomial | wald | ~. | 50 | power20 | 500 | 0.17 |  | p-value |
| incidence | Fixed:Rerandomization@0.2 | IncidLogBinomial | wald | ~. | 50 | power20 | 500 | 0.24 |  | p-value |
| incidence | SeqOneByOne:Atkinson | IncidLogBinomial | wald | ~. | 50 | power20 | 500 | 0.21 |  | p-value |
| incidence | SeqOneByOne:Bernoulli | IncidLogBinomial | wald | ~. | 50 | power20 | 500 | 0.18 |  | p-value |
| incidence | SeqOneByOne:Bernoulli@0.2 | IncidLogBinomial | wald | ~. | 50 | power20 | 500 | 0.24 |  | p-value |
| incidence | SeqOneByOne:Efron | IncidLogBinomial | wald | ~. | 50 | power20 | 500 | 0.23 |  | p-value |
| incidence | SeqOneByOne:iBCRD | IncidLogBinomial | wald | ~. | 50 | power20 | 500 | 0.22 |  | p-value |
| incidence | SeqOneByOne:iBCRD@0.2 | IncidLogBinomial | wald | ~. | 50 | power20 | 500 | 0.22 |  | p-value |
| incidence | SeqOneByOne:KK14 | IncidLogBinomial | wald | ~. | 50 | power20 | 500 | 0.17 |  | p-value |
| incidence | SeqOneByOne:KK21 | IncidLogBinomial | wald | ~. | 50 | power20 | 500 | 0.18 |  | p-value |
| incidence | SeqOneByOne:KK21stepwise | IncidLogBinomial | wald | ~. | 50 | power20 | 500 | 0.19 |  | p-value |
| incidence | SeqOneByOne:PocockSimon | IncidLogBinomial | wald | ~. | 50 | power20 | 500 | 0.18 |  | p-value |
| incidence | SeqOneByOne:RandomBlockSize | IncidLogBinomial | wald | ~. | 50 | power20 | 500 | 0.2 |  | p-value |
| incidence | SeqOneByOne:RandomBlockSize@0.2 | IncidLogBinomial | wald | ~. | 50 | power20 | 500 | 0.23 |  | p-value |
| incidence | SeqOneByOne:SPBR | IncidLogBinomial | wald | ~. | 50 | power20 | 500 | 0.19 |  | p-value |
| incidence | SeqOneByOne:SPBR@0.2 | IncidLogBinomial | wald | ~. | 50 | power20 | 500 | 0.24 |  | p-value |
| incidence | SeqOneByOne:Urn | IncidLogBinomial | wald | ~. | 50 | power20 | 500 | 0.19 |  | p-value |
| incidence | Fixed:MatchingGreedyPairSwitching | IncidLogBinomial | wald | ~. | 52 | power20 | 500 | 0.17 |  | p-value |
| incidence | Fixed:Bernoulli | IncidLogBinomial | wald | ~. | 50 | power50 | 500 | 0.026 |  | p-value |
| incidence | Fixed:Bernoulli@0.2 | IncidLogBinomial | wald | ~. | 50 | power50 | 500 | 0.068 |  | p-value |
| incidence | Fixed:BinaryMatch | IncidLogBinomial | wald | ~. | 50 | power50 | 500 | 0.024 |  | p-value |
| incidence | Fixed:Blocking | IncidLogBinomial | wald | ~. | 50 | power50 | 500 | 0.018 |  | p-value |
| incidence | Fixed:Blocking@0.2 | IncidLogBinomial | wald | ~. | 50 | power50 | 500 | 0.062 |  | p-value |
| incidence | Fixed:Greedy | IncidLogBinomial | wald | ~. | 50 | power50 | 500 | 0.032 |  | p-value |
| incidence | Fixed:Greedy@0.2 | IncidLogBinomial | wald | ~. | 50 | power50 | 500 | 0.052 |  | p-value |
| incidence | Fixed:GreedyDOptimal | IncidLogBinomial | wald | ~. | 50 | power50 | 500 | 0.032 |  | p-value |
| incidence | Fixed:GreedyDOptimal@0.2 | IncidLogBinomial | wald | ~. | 50 | power50 | 500 | 0.052 |  | p-value |
| incidence | Fixed:iBCRD | IncidLogBinomial | wald | ~. | 50 | power50 | 500 | 0.03 |  | p-value |
| incidence | Fixed:iBCRD@0.2 | IncidLogBinomial | wald | ~. | 50 | power50 | 500 | 0.068 |  | p-value |
| incidence | Fixed:Optimal | IncidLogBinomial | wald | ~. | 50 | power50 | 500 | 0.028 |  | p-value |
| incidence | Fixed:Optimal@0.2 | IncidLogBinomial | wald | ~. | 50 | power50 | 500 | 0.066 |  | p-value |
| incidence | Fixed:OptimalBlocks | IncidLogBinomial | wald | ~. | 50 | power50 | 500 | 0.03 |  | p-value |
| incidence | Fixed:OptimalBlocks@0.2 | IncidLogBinomial | wald | ~. | 50 | power50 | 500 | 0.05 |  | p-value |
| incidence | Fixed:Rerandomization | IncidLogBinomial | wald | ~. | 50 | power50 | 500 | 0.03 |  | p-value |
| incidence | Fixed:Rerandomization@0.2 | IncidLogBinomial | wald | ~. | 50 | power50 | 500 | 0.072 |  | p-value |
| incidence | SeqOneByOne:Atkinson | IncidLogBinomial | wald | ~. | 50 | power50 | 500 | 0.03 |  | p-value |
| incidence | SeqOneByOne:Bernoulli | IncidLogBinomial | wald | ~. | 50 | power50 | 500 | 0.034 |  | p-value |
| incidence | SeqOneByOne:Bernoulli@0.2 | IncidLogBinomial | wald | ~. | 50 | power50 | 500 | 0.076 |  | p-value |
| incidence | SeqOneByOne:Efron | IncidLogBinomial | wald | ~. | 50 | power50 | 500 | 0.02 |  | p-value |
| incidence | SeqOneByOne:iBCRD | IncidLogBinomial | wald | ~. | 50 | power50 | 500 | 0.04 |  | p-value |
| incidence | SeqOneByOne:iBCRD@0.2 | IncidLogBinomial | wald | ~. | 50 | power50 | 500 | 0.076 |  | p-value |
| incidence | SeqOneByOne:KK14 | IncidLogBinomial | wald | ~. | 50 | power50 | 500 | 0.03 |  | p-value |
| incidence | SeqOneByOne:KK21 | IncidLogBinomial | wald | ~. | 50 | power50 | 500 | 0.032 |  | p-value |
| incidence | SeqOneByOne:KK21stepwise | IncidLogBinomial | wald | ~. | 50 | power50 | 500 | 0.022 |  | p-value |
| incidence | SeqOneByOne:PocockSimon | IncidLogBinomial | wald | ~. | 50 | power50 | 500 | 0.022 |  | p-value |
| incidence | SeqOneByOne:RandomBlockSize | IncidLogBinomial | wald | ~. | 50 | power50 | 500 | 0.022 |  | p-value |
| incidence | SeqOneByOne:RandomBlockSize@0.2 | IncidLogBinomial | wald | ~. | 50 | power50 | 500 | 0.072 |  | p-value |
| incidence | SeqOneByOne:SPBR | IncidLogBinomial | wald | ~. | 50 | power50 | 500 | 0.024 |  | p-value |
| incidence | SeqOneByOne:SPBR@0.2 | IncidLogBinomial | wald | ~. | 50 | power50 | 500 | 0.054 |  | p-value |
| incidence | SeqOneByOne:Urn | IncidLogBinomial | wald | ~. | 50 | power50 | 500 | 0.034 |  | p-value |
| incidence | Fixed:MatchingGreedyPairSwitching | IncidLogBinomial | wald | ~. | 52 | power50 | 500 | 0.038 |  | p-value |
| incidence | Fixed:Bernoulli | IncidLogBinomial | wald | ~. | 50 | power80 | 500 | 0.006 |  | p-value |
| incidence | Fixed:Bernoulli@0.2 | IncidLogBinomial | wald | ~. | 50 | power80 | 500 | 0.014 |  | p-value |
| incidence | Fixed:BinaryMatch | IncidLogBinomial | wald | ~. | 50 | power80 | 500 | 0.002 |  | p-value |
| incidence | Fixed:Blocking | IncidLogBinomial | wald | ~. | 50 | power80 | 500 | 0 |  | p-value |
| incidence | Fixed:Blocking@0.2 | IncidLogBinomial | wald | ~. | 50 | power80 | 500 | 0.016 |  | p-value |
| incidence | Fixed:Greedy | IncidLogBinomial | wald | ~. | 50 | power80 | 500 | 0.004 |  | p-value |
| incidence | Fixed:Greedy@0.2 | IncidLogBinomial | wald | ~. | 50 | power80 | 500 | 0.006 |  | p-value |
| incidence | Fixed:GreedyDOptimal | IncidLogBinomial | wald | ~. | 50 | power80 | 500 | 0.004 |  | p-value |
| incidence | Fixed:GreedyDOptimal@0.2 | IncidLogBinomial | wald | ~. | 50 | power80 | 500 | 0.006 |  | p-value |
| incidence | Fixed:iBCRD | IncidLogBinomial | wald | ~. | 50 | power80 | 500 | 0.002 |  | p-value |
| incidence | Fixed:iBCRD@0.2 | IncidLogBinomial | wald | ~. | 50 | power80 | 500 | 0.012 |  | p-value |
| incidence | Fixed:Optimal | IncidLogBinomial | wald | ~. | 50 | power80 | 500 | 0.002 |  | p-value |
| incidence | Fixed:Optimal@0.2 | IncidLogBinomial | wald | ~. | 50 | power80 | 500 | 0.014 |  | p-value |
| incidence | Fixed:OptimalBlocks | IncidLogBinomial | wald | ~. | 50 | power80 | 500 | 0.002 |  | p-value |
| incidence | Fixed:OptimalBlocks@0.2 | IncidLogBinomial | wald | ~. | 50 | power80 | 500 | 0.01 |  | p-value |
| incidence | Fixed:Rerandomization | IncidLogBinomial | wald | ~. | 50 | power80 | 500 | 0.002 |  | p-value |
| incidence | Fixed:Rerandomization@0.2 | IncidLogBinomial | wald | ~. | 50 | power80 | 500 | 0.008 |  | p-value |
| incidence | SeqOneByOne:Atkinson | IncidLogBinomial | wald | ~. | 50 | power80 | 500 | 0 |  | p-value |
| incidence | SeqOneByOne:Bernoulli | IncidLogBinomial | wald | ~. | 50 | power80 | 500 | 0.004 |  | p-value |
| incidence | SeqOneByOne:Bernoulli@0.2 | IncidLogBinomial | wald | ~. | 50 | power80 | 500 | 0.032 |  | p-value |
| incidence | SeqOneByOne:Efron | IncidLogBinomial | wald | ~. | 50 | power80 | 500 | 0.006 |  | p-value |
(300 shown of 1684; all in `low_yield_summary.csv`.)

Table: [`summary/low_yield_summary.csv`](summary/low_yield_summary.csv).

[← Campaign 2026-12-16-07f89a8a summary](README.md)
