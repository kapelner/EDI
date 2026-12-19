[← Campaign 2026-12-16-07f89a8a summary](README.md)

# Low-yield cells

### Low yield (reported, not gated)

268 cell(s) with at least 30 replicates have a finite p-value, or (null cells of a procedure with a CI) a finite CI, in fewer than 0.5 of their replicates (`low_yield_summary.csv`). The size / coverage tests use only the finite results, so these cells are mostly untested: a class that stops producing results shows up here.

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
| incidence | real:indo_rct:DesignFixedBernoulli | IncidGCompRiskDiff | wald | ~. | 602 | real_null | 500 | 0 | 0 | p-value and CI |
| incidence | real:indo_rct:DesignFixedBernoulli | IncidGCompRiskRatio | wald | ~. | 602 | real_null | 500 | 0 | 0 | p-value and CI |
| incidence | Fixed:BinaryMatch | IncidKKCondLogitGLMMOneLik | gradient | ~. | 50 | null | 1000 | 0.55 | 0.47 | CI |
| incidence | Fixed:BinaryMatch | IncidKKCondLogitGLMMOneLik | wald | ~. | 50 | null | 1000 | 0.38 | 0.38 | p-value and CI |
| incidence | SeqOneByOne:KK21 | IncidKKCondLogitGLMMOneLik | wald | ~. | 50 | null | 1000 | 0.47 | 0.47 | p-value and CI |
| incidence | SeqOneByOne:KK21stepwise | IncidKKCondLogitGLMMOneLik | wald | ~. | 50 | null | 1000 | 0.48 | 0.48 | p-value and CI |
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
| count | Fixed:Greedy | CountHurdleNegBin | gradient | ~. | 200 | null | 1000 | 0.49 | 0.5 | p-value and CI |
| count | Fixed:Greedy@0.2 | CountHurdleNegBin | gradient | ~. | 200 | null | 1000 | 0.49 | 0.5 | p-value and CI |
| count | Fixed:GreedyDOptimal@0.2 | CountHurdleNegBin | gradient | ~. | 200 | null | 1000 | 0.49 | 0.5 | p-value and CI |
| count | Fixed:GreedyDOptimal | CountHurdleNegBin | gradient | ~. | 200 | null | 1000 | 0.49 | 0.5 | p-value and CI |
| count | Fixed:Optimal@0.2 | CountHurdleNegBin | gradient | ~. | 200 | null | 1000 | 0.49 | 0.5 | p-value |
| count | SeqOneByOne:Bernoulli | CountHurdleNegBin | gradient | ~. | 200 | null | 1000 | 0.49 | 0.5 | p-value |
| count | SeqOneByOne:iBCRD | CountHurdleNegBin | gradient | ~. | 200 | null | 1000 | 0.49 | 0.51 | p-value |
| count | SeqOneByOne:SPBR | CountHurdleNegBin | gradient | ~. | 200 | null | 1000 | 0.49 | 0.5 | p-value |
| count | Fixed:Bernoulli | CountHurdleNegBin | lik_ratio | ~. | 50 | null | 1000 | 0.53 | 0.5 | CI |
| count | Fixed:Greedy | CountHurdleNegBin | lik_ratio | ~. | 50 | null | 1000 | 0.52 | 0.49 | CI |
| count | Fixed:GreedyDOptimal | CountHurdleNegBin | lik_ratio | ~. | 50 | null | 1000 | 0.52 | 0.49 | CI |
| count | Fixed:Optimal@0.2 | CountHurdleNegBin | lik_ratio | ~. | 50 | null | 1000 | 0.53 | 0.49 | CI |
| count | Fixed:Rerandomization@0.2 | CountHurdleNegBin | lik_ratio | ~. | 50 | null | 1000 | 0.5 | 0.47 | CI |
| count | SeqOneByOne:iBCRD | CountHurdleNegBin | lik_ratio | ~. | 50 | null | 1000 | 0.5 | 0.48 | CI |
| count | SeqOneByOne:Urn | CountHurdleNegBin | lik_ratio | ~. | 50 | null | 1000 | 0.52 | 0.5 | CI |
| count | Fixed:MatchingGreedyPairSwitching | CountHurdleNegBin | lik_ratio | ~. | 52 | null | 1000 | 0.51 | 0.48 | CI |
| count | Fixed:Bernoulli | CountHurdleNegBin | lik_ratio | ~. | 200 | null | 1000 | 0.51 | 0.48 | CI |
| count | Fixed:Bernoulli@0.2 | CountHurdleNegBin | lik_ratio | ~. | 200 | null | 1000 | 0.5 | 0.48 | CI |
| count | Fixed:BinaryMatch | CountHurdleNegBin | lik_ratio | ~. | 200 | null | 1000 | 0.52 | 0.5 | CI |
| count | Fixed:Blocking | CountHurdleNegBin | lik_ratio | ~. | 200 | null | 1000 | 0.52 | 0.5 | CI |
| count | Fixed:Greedy | CountHurdleNegBin | lik_ratio | ~. | 200 | null | 1000 | 0.49 | 0.47 | p-value and CI |
| count | Fixed:Greedy@0.2 | CountHurdleNegBin | lik_ratio | ~. | 200 | null | 1000 | 0.49 | 0.47 | p-value and CI |
| count | Fixed:GreedyDOptimal@0.2 | CountHurdleNegBin | lik_ratio | ~. | 200 | null | 1000 | 0.49 | 0.47 | p-value and CI |
| count | Fixed:GreedyDOptimal | CountHurdleNegBin | lik_ratio | ~. | 200 | null | 1000 | 0.49 | 0.47 | p-value and CI |
| count | Fixed:iBCRD | CountHurdleNegBin | lik_ratio | ~. | 200 | null | 1000 | 0.52 | 0.5 | CI |
| count | Fixed:MatchingGreedyPairSwitching | CountHurdleNegBin | lik_ratio | ~. | 200 | null | 1000 | 0.5 | 0.48 | CI |
| count | Fixed:Optimal@0.2 | CountHurdleNegBin | lik_ratio | ~. | 200 | null | 1000 | 0.49 | 0.48 | p-value and CI |
| count | Fixed:OptimalBlocks | CountHurdleNegBin | lik_ratio | ~. | 200 | null | 1000 | 0.51 | 0.48 | CI |
| count | Fixed:OptimalBlocks@0.2 | CountHurdleNegBin | lik_ratio | ~. | 200 | null | 1000 | 0.52 | 0.49 | CI |
| count | Fixed:Rerandomization | CountHurdleNegBin | lik_ratio | ~. | 200 | null | 1000 | 0.53 | 0.5 | CI |
| count | Fixed:Rerandomization@0.2 | CountHurdleNegBin | lik_ratio | ~. | 200 | null | 1000 | 0.52 | 0.49 | CI |
| count | SeqOneByOne:Atkinson | CountHurdleNegBin | lik_ratio | ~. | 200 | null | 1000 | 0.51 | 0.5 | CI |
| count | SeqOneByOne:Bernoulli | CountHurdleNegBin | lik_ratio | ~. | 200 | null | 1000 | 0.49 | 0.47 | p-value and CI |
| count | SeqOneByOne:Bernoulli@0.2 | CountHurdleNegBin | lik_ratio | ~. | 200 | null | 1000 | 0.5 | 0.48 | CI |
| count | SeqOneByOne:Efron | CountHurdleNegBin | lik_ratio | ~. | 200 | null | 1000 | 0.51 | 0.49 | CI |
| count | SeqOneByOne:iBCRD | CountHurdleNegBin | lik_ratio | ~. | 200 | null | 1000 | 0.49 | 0.48 | p-value and CI |
| count | SeqOneByOne:iBCRD@0.2 | CountHurdleNegBin | lik_ratio | ~. | 200 | null | 1000 | 0.52 | 0.49 | CI |
| count | SeqOneByOne:KK14 | CountHurdleNegBin | lik_ratio | ~. | 200 | null | 1000 | 0.52 | 0.5 | CI |
| count | SeqOneByOne:KK21 | CountHurdleNegBin | lik_ratio | ~. | 200 | null | 1000 | 0.5 | 0.48 | CI |
| count | SeqOneByOne:KK21stepwise | CountHurdleNegBin | lik_ratio | ~. | 200 | null | 1000 | 0.51 | 0.49 | CI |
| count | SeqOneByOne:PocockSimon | CountHurdleNegBin | lik_ratio | ~. | 200 | null | 1000 | 0.5 | 0.49 | CI |
| count | SeqOneByOne:RandomBlockSize | CountHurdleNegBin | lik_ratio | ~. | 200 | null | 1000 | 0.5 | 0.48 | CI |
| count | SeqOneByOne:RandomBlockSize@0.2 | CountHurdleNegBin | lik_ratio | ~. | 200 | null | 1000 | 0.52 | 0.49 | CI |
| count | SeqOneByOne:SPBR@0.2 | CountHurdleNegBin | lik_ratio | ~. | 200 | null | 1000 | 0.51 | 0.49 | CI |
| count | SeqOneByOne:SPBR | CountHurdleNegBin | lik_ratio | ~. | 200 | null | 1000 | 0.49 | 0.48 | p-value and CI |
| count | SeqOneByOne:Urn | CountHurdleNegBin | lik_ratio | ~. | 200 | null | 1000 | 0.51 | 0.49 | CI |
| count | SeqOneByOne:Atkinson | CountHurdleNegBin | lik_ratio | ~. | 1000 | null | 1000 | 0.52 | 0.49 | CI |
| count | SeqOneByOne:Bernoulli@0.2 | CountHurdleNegBin | lik_ratio | ~. | 1000 | null | 1000 | 0.51 | 0.5 | CI |
| count | SeqOneByOne:iBCRD@0.2 | CountHurdleNegBin | lik_ratio | ~. | 1000 | null | 1000 | 0.51 | 0.5 | CI |
| count | SeqOneByOne:PocockSimon | CountHurdleNegBin | lik_ratio | ~. | 1000 | null | 1000 | 0.51 | 0.5 | CI |
| count | Fixed:Bernoulli | CountHurdleNegBin | score | ~. | 50 | null | 1000 | 0.51 | 0.5 | CI |
| count | Fixed:Bernoulli@0.2 | CountHurdleNegBin | score | ~. | 50 | null | 1000 | 0.5 | 0.5 | p-value |
| count | Fixed:Greedy | CountHurdleNegBin | score | ~. | 50 | null | 1000 | 0.49 | 0.49 | p-value and CI |
| count | Fixed:GreedyDOptimal | CountHurdleNegBin | score | ~. | 50 | null | 1000 | 0.49 | 0.49 | p-value and CI |
| count | Fixed:iBCRD@0.2 | CountHurdleNegBin | score | ~. | 50 | null | 1000 | 0.5 | 0.51 | p-value |
| count | Fixed:Optimal@0.2 | CountHurdleNegBin | score | ~. | 50 | null | 1000 | 0.49 | 0.49 | p-value and CI |
| count | Fixed:Rerandomization@0.2 | CountHurdleNegBin | score | ~. | 50 | null | 1000 | 0.47 | 0.47 | p-value and CI |
| count | SeqOneByOne:iBCRD | CountHurdleNegBin | score | ~. | 50 | null | 1000 | 0.48 | 0.48 | p-value and CI |
| count | SeqOneByOne:SPBR@0.2 | CountHurdleNegBin | score | ~. | 50 | null | 1000 | 0.48 | 0.5 | p-value |
| count | SeqOneByOne:Urn | CountHurdleNegBin | score | ~. | 50 | null | 1000 | 0.5 | 0.5 | CI |
| count | Fixed:MatchingGreedyPairSwitching | CountHurdleNegBin | score | ~. | 52 | null | 1000 | 0.48 | 0.48 | p-value and CI |
| count | Fixed:Bernoulli | CountHurdleNegBin | score | ~. | 200 | null | 1000 | 0.47 | 0.48 | p-value and CI |
| count | Fixed:Bernoulli@0.2 | CountHurdleNegBin | score | ~. | 200 | null | 1000 | 0.47 | 0.48 | p-value and CI |
| count | Fixed:BinaryMatch | CountHurdleNegBin | score | ~. | 200 | null | 1000 | 0.49 | 0.5 | p-value and CI |
| count | Fixed:Blocking | CountHurdleNegBin | score | ~. | 200 | null | 1000 | 0.49 | 0.5 | p-value and CI |
| count | Fixed:Blocking@0.2 | CountHurdleNegBin | score | ~. | 200 | null | 1000 | 0.49 | 0.5 | p-value |
| count | Fixed:Greedy | CountHurdleNegBin | score | ~. | 200 | null | 1000 | 0.47 | 0.47 | p-value and CI |
| count | Fixed:Greedy@0.2 | CountHurdleNegBin | score | ~. | 200 | null | 1000 | 0.45 | 0.47 | p-value and CI |
| count | Fixed:GreedyDOptimal@0.2 | CountHurdleNegBin | score | ~. | 200 | null | 1000 | 0.45 | 0.47 | p-value and CI |
| count | Fixed:GreedyDOptimal | CountHurdleNegBin | score | ~. | 200 | null | 1000 | 0.47 | 0.47 | p-value and CI |
| count | Fixed:iBCRD | CountHurdleNegBin | score | ~. | 200 | null | 1000 | 0.49 | 0.5 | p-value and CI |
| count | Fixed:iBCRD@0.2 | CountHurdleNegBin | score | ~. | 200 | null | 1000 | 0.49 | 0.5 | p-value |
| count | Fixed:MatchingGreedyPairSwitching | CountHurdleNegBin | score | ~. | 200 | null | 1000 | 0.47 | 0.48 | p-value and CI |
| count | Fixed:Optimal@0.2 | CountHurdleNegBin | score | ~. | 200 | null | 1000 | 0.46 | 0.48 | p-value and CI |
| count | Fixed:Optimal | CountHurdleNegBin | score | ~. | 200 | null | 1000 | 0.5 | 0.5 | p-value |
| count | Fixed:OptimalBlocks | CountHurdleNegBin | score | ~. | 200 | null | 1000 | 0.48 | 0.48 | p-value and CI |
| count | Fixed:OptimalBlocks@0.2 | CountHurdleNegBin | score | ~. | 200 | null | 1000 | 0.48 | 0.49 | p-value and CI |
| count | Fixed:Rerandomization | CountHurdleNegBin | score | ~. | 200 | null | 1000 | 0.5 | 0.5 | p-value and CI |
| count | Fixed:Rerandomization@0.2 | CountHurdleNegBin | score | ~. | 200 | null | 1000 | 0.46 | 0.49 | p-value and CI |
| count | SeqOneByOne:Atkinson | CountHurdleNegBin | score | ~. | 200 | null | 1000 | 0.48 | 0.5 | p-value and CI |
| count | SeqOneByOne:Bernoulli | CountHurdleNegBin | score | ~. | 200 | null | 1000 | 0.47 | 0.47 | p-value and CI |
| count | SeqOneByOne:Bernoulli@0.2 | CountHurdleNegBin | score | ~. | 200 | null | 1000 | 0.47 | 0.48 | p-value and CI |
| count | SeqOneByOne:Efron | CountHurdleNegBin | score | ~. | 200 | null | 1000 | 0.48 | 0.49 | p-value and CI |
| count | SeqOneByOne:iBCRD | CountHurdleNegBin | score | ~. | 200 | null | 1000 | 0.47 | 0.48 | p-value and CI |
| count | SeqOneByOne:iBCRD@0.2 | CountHurdleNegBin | score | ~. | 200 | null | 1000 | 0.49 | 0.49 | p-value and CI |
| count | SeqOneByOne:KK14 | CountHurdleNegBin | score | ~. | 200 | null | 1000 | 0.49 | 0.5 | p-value and CI |
| count | SeqOneByOne:KK21 | CountHurdleNegBin | score | ~. | 200 | null | 1000 | 0.48 | 0.48 | p-value and CI |
| count | SeqOneByOne:KK21stepwise | CountHurdleNegBin | score | ~. | 200 | null | 1000 | 0.47 | 0.49 | p-value and CI |
| count | SeqOneByOne:PocockSimon | CountHurdleNegBin | score | ~. | 200 | null | 1000 | 0.48 | 0.49 | p-value and CI |
| count | SeqOneByOne:RandomBlockSize | CountHurdleNegBin | score | ~. | 200 | null | 1000 | 0.48 | 0.48 | p-value and CI |
| count | SeqOneByOne:RandomBlockSize@0.2 | CountHurdleNegBin | score | ~. | 200 | null | 1000 | 0.48 | 0.49 | p-value and CI |
| count | SeqOneByOne:SPBR@0.2 | CountHurdleNegBin | score | ~. | 200 | null | 1000 | 0.47 | 0.49 | p-value and CI |
| count | SeqOneByOne:SPBR | CountHurdleNegBin | score | ~. | 200 | null | 1000 | 0.46 | 0.48 | p-value and CI |
| count | SeqOneByOne:Urn | CountHurdleNegBin | score | ~. | 200 | null | 1000 | 0.49 | 0.49 | p-value and CI |
| count | Fixed:Blocking | CountHurdleNegBin | score | ~. | 1000 | null | 1000 | 0.5 | 0.51 | p-value |
| count | Fixed:Blocking@0.2 | CountHurdleNegBin | score | ~. | 1000 | null | 1000 | 0.49 | 0.5 | p-value |
| count | Fixed:Optimal | CountHurdleNegBin | score | ~. | 1000 | null | 1000 | 0.5 | 0.51 | p-value |
| count | Fixed:Optimal@0.2 | CountHurdleNegBin | score | ~. | 1000 | null | 1000 | 0.5 | 0.5 | p-value |
| count | Fixed:OptimalBlocks | CountHurdleNegBin | score | ~. | 1000 | null | 1000 | 0.49 | 0.51 | p-value |
| count | Fixed:OptimalBlocks@0.2 | CountHurdleNegBin | score | ~. | 1000 | null | 1000 | 0.49 | 0.51 | p-value |
| count | SeqOneByOne:Atkinson | CountHurdleNegBin | score | ~. | 1000 | null | 1000 | 0.5 | 0.49 | CI |
| count | SeqOneByOne:Bernoulli@0.2 | CountHurdleNegBin | score | ~. | 1000 | null | 1000 | 0.48 | 0.5 | p-value and CI |
| count | SeqOneByOne:iBCRD@0.2 | CountHurdleNegBin | score | ~. | 1000 | null | 1000 | 0.5 | 0.5 | p-value and CI |
| count | SeqOneByOne:PocockSimon | CountHurdleNegBin | score | ~. | 1000 | null | 1000 | 0.48 | 0.5 | p-value and CI |
| count | SeqOneByOne:RandomBlockSize@0.2 | CountHurdleNegBin | score | ~. | 1000 | null | 1000 | 0.49 | 0.5 | p-value |
| count | Fixed:Greedy | CountHurdleNegBin | wald | ~. | 200 | null | 1000 | 0.5 | 0.5 | p-value and CI |
| count | Fixed:Greedy@0.2 | CountHurdleNegBin | wald | ~. | 200 | null | 1000 | 0.5 | 0.5 | p-value and CI |
| count | Fixed:GreedyDOptimal@0.2 | CountHurdleNegBin | wald | ~. | 200 | null | 1000 | 0.5 | 0.5 | p-value and CI |
| count | Fixed:GreedyDOptimal | CountHurdleNegBin | wald | ~. | 200 | null | 1000 | 0.5 | 0.5 | p-value and CI |
| count | Fixed:BinaryMatch | CountKKCondPoissonOneLik | wald | ~. | 50 | null | 1000 | 0 | 0 | p-value and CI |
| count | Fixed:BinaryMatch | CountKKCondPoissonOneLik | wald | ~. | 200 | null | 1000 | 0 | 0 | p-value and CI |
| count | Fixed:BinaryMatch | CountKKCondPoissonOneLik | wald | ~. | 1000 | null | 1000 | 0 | 0 | p-value and CI |
| count | Fixed:BinaryMatch | CountKKCondPoissonOneLik | wald | ~1 | 50 | null | 1000 | 0 | 0 | p-value and CI |
| count | Fixed:BinaryMatch | CountKKCondPoissonOneLik | wald | ~1 | 200 | null | 1000 | 0 | 0 | p-value and CI |
| count | Fixed:BinaryMatch | CountKKCondPoissonOneLik | wald | ~1 | 1000 | null | 1000 | 0 | 0 | p-value and CI |
| survival | real:cgd:DesignFixedBlocking | SurvivalCoxPHRegr | lik_ratio | ~. | 128 | real_null | 500 | 1 | 0 | CI |
| survival | real:cgd:DesignFixedBlocking | SurvivalCoxPHRegr | score | ~. | 128 | real_null | 500 | 1 | 0 | CI |
| survival | real:cgd:DesignFixedBlocking | SurvivalDepCensTransformRegr | gradient | ~1 | 128 | real_null | 500 | 0.47 | 0.47 | p-value and CI |
| survival | real:cgd:DesignFixedBlocking | SurvivalDepCensTransformRegr | lik_ratio | ~1 | 128 | real_null | 500 | 0.46 | 0.47 | p-value and CI |
| survival | real:cgd:DesignFixedBlocking | SurvivalDepCensTransformRegr | score | ~1 | 128 | real_null | 500 | 0.47 | 0.47 | p-value and CI |
| survival | real:cgd:DesignFixedBlocking | SurvivalDepCensTransformRegr | wald | ~. | 128 | real_null | 500 | 0 | 0 | p-value and CI |
| survival | Fixed:Bernoulli | SurvivalDepCensTransformRegr | wald | ~. | 50 | null | 1000 | 0.33 | 0.33 | p-value and CI |
| survival | Fixed:Bernoulli@0.2 | SurvivalDepCensTransformRegr | wald | ~. | 50 | null | 1000 | 0.38 | 0.38 | p-value and CI |
| survival | Fixed:BinaryMatch | SurvivalDepCensTransformRegr | wald | ~. | 50 | null | 1000 | 0.34 | 0.34 | p-value and CI |
| survival | Fixed:Blocking | SurvivalDepCensTransformRegr | wald | ~. | 50 | null | 1000 | 0.35 | 0.35 | p-value and CI |
| survival | Fixed:Blocking@0.2 | SurvivalDepCensTransformRegr | wald | ~. | 50 | null | 1000 | 0.34 | 0.34 | p-value and CI |
| survival | Fixed:Greedy | SurvivalDepCensTransformRegr | wald | ~. | 50 | null | 1000 | 0.34 | 0.34 | p-value and CI |
| survival | Fixed:GreedyDOptimal | SurvivalDepCensTransformRegr | wald | ~. | 50 | null | 1000 | 0.34 | 0.34 | p-value and CI |
| survival | Fixed:GreedyDOptimal@0.2 | SurvivalDepCensTransformRegr | wald | ~. | 50 | null | 1000 | 0.36 | 0.36 | p-value and CI |
| survival | Fixed:iBCRD | SurvivalDepCensTransformRegr | wald | ~. | 50 | null | 1000 | 0.34 | 0.34 | p-value and CI |
| survival | Fixed:iBCRD@0.2 | SurvivalDepCensTransformRegr | wald | ~. | 50 | null | 1000 | 0.36 | 0.36 | p-value and CI |
| survival | Fixed:Optimal | SurvivalDepCensTransformRegr | wald | ~. | 50 | null | 1000 | 0.34 | 0.34 | p-value and CI |
| survival | Fixed:OptimalBlocks@0.2 | SurvivalDepCensTransformRegr | wald | ~. | 50 | null | 1000 | 0.36 | 0.36 | p-value and CI |
| survival | Fixed:Rerandomization | SurvivalDepCensTransformRegr | wald | ~. | 50 | null | 1000 | 0.35 | 0.35 | p-value and CI |
| survival | Fixed:Rerandomization@0.2 | SurvivalDepCensTransformRegr | wald | ~. | 50 | null | 1000 | 0.33 | 0.33 | p-value and CI |
| survival | SeqOneByOne:Bernoulli@0.2 | SurvivalDepCensTransformRegr | wald | ~. | 50 | null | 1000 | 0.4 | 0.4 | p-value and CI |
| survival | SeqOneByOne:SPBR@0.2 | SurvivalDepCensTransformRegr | wald | ~. | 50 | null | 1000 | 0.38 | 0.38 | p-value and CI |
| survival | Fixed:MatchingGreedyPairSwitching | SurvivalDepCensTransformRegr | wald | ~. | 52 | null | 1000 | 0.34 | 0.34 | p-value and CI |
| survival | real:cgd:DesignFixedBlocking | SurvivalDepCensTransformRegr | wald | ~1 | 128 | real_null | 500 | 0.022 | 0.022 | p-value and CI |
| survival | real:cgd:DesignFixedBlocking | SurvivalKMDiff | rand | ~. | 128 | real_null | 500 | 0.008 |  | p-value |
| survival | real:cgd:DesignFixedBlocking | SurvivalKMDiff | rand | ~1 | 128 | real_null | 500 | 0.008 |  | p-value |
| survival | real:cgd:DesignFixedBlocking | SurvivalKMDiff | wald | ~. | 128 | real_null | 500 | 0 | 0 | p-value and CI |
| survival | Fixed:Blocking | SurvivalKMDiff | wald | ~. | 50 | null | 1000 | 0.23 | 0.23 | p-value and CI |
| survival | Fixed:Optimal@0.2 | SurvivalKMDiff | wald | ~. | 50 | null | 1000 | 0 | 0 | p-value and CI |
| survival | Fixed:OptimalBlocks | SurvivalKMDiff | wald | ~. | 50 | null | 1000 | 0.23 | 0.23 | p-value and CI |
| survival | SeqOneByOne:Efron | SurvivalKMDiff | wald | ~. | 50 | null | 1000 | 0.24 | 0.24 | p-value and CI |
| survival | SeqOneByOne:iBCRD | SurvivalKMDiff | wald | ~. | 50 | null | 1000 | 0.24 | 0.24 | p-value and CI |
| survival | SeqOneByOne:iBCRD@0.2 | SurvivalKMDiff | wald | ~. | 50 | null | 1000 | 0 | 0 | p-value and CI |
| survival | SeqOneByOne:KK14 | SurvivalKMDiff | wald | ~. | 50 | null | 1000 | 0.22 | 0.22 | p-value and CI |
| survival | SeqOneByOne:KK21 | SurvivalKMDiff | wald | ~. | 50 | null | 1000 | 0.22 | 0.22 | p-value and CI |
| survival | SeqOneByOne:KK21stepwise | SurvivalKMDiff | wald | ~. | 50 | null | 1000 | 0.22 | 0.22 | p-value and CI |
| survival | SeqOneByOne:PocockSimon | SurvivalKMDiff | wald | ~. | 50 | null | 1000 | 0.24 | 0.24 | p-value and CI |
| survival | SeqOneByOne:RandomBlockSize | SurvivalKMDiff | wald | ~. | 50 | null | 1000 | 0.22 | 0.22 | p-value and CI |
| survival | SeqOneByOne:RandomBlockSize@0.2 | SurvivalKMDiff | wald | ~. | 50 | null | 1000 | 0 | 0 | p-value and CI |
| survival | SeqOneByOne:SPBR | SurvivalKMDiff | wald | ~. | 50 | null | 1000 | 0.23 | 0.23 | p-value and CI |
| survival | SeqOneByOne:Urn | SurvivalKMDiff | wald | ~. | 50 | null | 1000 | 0.22 | 0.22 | p-value and CI |
| survival | Fixed:MatchingGreedyPairSwitching | SurvivalKMDiff | wald | ~. | 52 | null | 1000 | 0.26 | 0.26 | p-value and CI |
| survival | real:cgd:DesignFixedBlocking | SurvivalKMDiff | wald | ~1 | 128 | real_null | 500 | 0 | 0 | p-value and CI |
| survival | Fixed:Blocking | SurvivalKMDiff | wald | ~1 | 50 | null | 1000 | 0.23 | 0.23 | p-value and CI |
| survival | Fixed:Optimal@0.2 | SurvivalKMDiff | wald | ~1 | 50 | null | 1000 | 0 | 0 | p-value and CI |
| survival | Fixed:OptimalBlocks | SurvivalKMDiff | wald | ~1 | 50 | null | 1000 | 0.23 | 0.23 | p-value and CI |
| survival | SeqOneByOne:Efron | SurvivalKMDiff | wald | ~1 | 50 | null | 1000 | 0.24 | 0.24 | p-value and CI |
| survival | SeqOneByOne:iBCRD | SurvivalKMDiff | wald | ~1 | 50 | null | 1000 | 0.24 | 0.24 | p-value and CI |
| survival | SeqOneByOne:iBCRD@0.2 | SurvivalKMDiff | wald | ~1 | 50 | null | 1000 | 0 | 0 | p-value and CI |
| survival | SeqOneByOne:KK14 | SurvivalKMDiff | wald | ~1 | 50 | null | 1000 | 0.22 | 0.22 | p-value and CI |
| survival | SeqOneByOne:KK21 | SurvivalKMDiff | wald | ~1 | 50 | null | 1000 | 0.22 | 0.22 | p-value and CI |
| survival | SeqOneByOne:KK21stepwise | SurvivalKMDiff | wald | ~1 | 50 | null | 1000 | 0.22 | 0.22 | p-value and CI |
| survival | SeqOneByOne:PocockSimon | SurvivalKMDiff | wald | ~1 | 50 | null | 1000 | 0.24 | 0.24 | p-value and CI |
| survival | SeqOneByOne:RandomBlockSize | SurvivalKMDiff | wald | ~1 | 50 | null | 1000 | 0.22 | 0.22 | p-value and CI |
| survival | SeqOneByOne:RandomBlockSize@0.2 | SurvivalKMDiff | wald | ~1 | 50 | null | 1000 | 0 | 0 | p-value and CI |
| survival | SeqOneByOne:SPBR | SurvivalKMDiff | wald | ~1 | 50 | null | 1000 | 0.23 | 0.23 | p-value and CI |
| survival | SeqOneByOne:Urn | SurvivalKMDiff | wald | ~1 | 50 | null | 1000 | 0.22 | 0.22 | p-value and CI |
| survival | Fixed:MatchingGreedyPairSwitching | SurvivalKMDiff | wald | ~1 | 52 | null | 1000 | 0.26 | 0.26 | p-value and CI |
| ordinal | real:strep_tb:DesignFixedBernoulli | OrdinalJonckheereTerpstraTest | exact | ~. | 107 | real_null | 500 | 0 | 0 | p-value and CI |
| ordinal | real:strep_tb:DesignFixedBernoulli | OrdinalJonckheereTerpstraTest | exact | ~1 | 107 | real_null | 500 | 0 | 0 | p-value and CI |
| ordinal | real:strep_tb:DesignFixedBernoulli | OrdinalOrderedProbitRegr | lik_ratio | ~. | 107 | real_null | 500 | 1 | 0 | CI |
| ordinal | real:strep_tb:DesignFixedBernoulli | OrdinalOrderedProbitRegr | wald | ~. | 107 | real_null | 500 | 0 | 0 | p-value and CI |
| ordinal | real:strep_tb:DesignFixedBernoulli | OrdinalPropOddsRegr | lik_ratio | ~. | 107 | real_null | 500 | 1 | 0 | CI |
| ordinal | real:strep_tb:DesignFixedBernoulli | OrdinalPropOddsRegr | wald | ~. | 107 | real_null | 500 | 0 | 0 | p-value and CI |

Table: [`summary/low_yield_summary.csv`](summary/low_yield_summary.csv).

[← Campaign 2026-12-16-07f89a8a summary](README.md)
