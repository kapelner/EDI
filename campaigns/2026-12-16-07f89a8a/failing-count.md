[← Campaign 2026-12-16-07f89a8a summary](README.md)

# Failing cells: count

36 failing count cell(s) (provisional: confirmation pending or running).

| response | design | class | procedure | formula | n | n_eff | order (basis) | size | coverage | finite | accepted | note |
|---|---|---|---|---|---|---|---|---|---|---|---|---|
| count | Fixed:Blocking | CountHurdleNegBin | gradient | ~. | 200 | 200 (proxy) | 1 (assumed_default) | 0.115 **FAIL** (level 0.0625, rate) | 0.953 (level 0.938, rate) | 528/1000 |  |  |
| count | Fixed:Blocking@0.2 | CountHurdleNegBin | gradient | ~. | 200 | 200 (proxy) | 1 (assumed_default) | 0.116 **FAIL** (level 0.0625, rate) | 0.941 (level 0.938, rate) | 538/1000 |  |  |
| count | Fixed:OptimalBlocks | CountHurdleNegBin | gradient | ~. | 200 | 200 (proxy) | 1 (assumed_default) | 0.115 **FAIL** (level 0.0625, rate) | 0.963 (level 0.938, rate) | 509/1000 |  |  |
| count | SeqOneByOne:iBCRD | CountHurdleNegBin | gradient | ~. | 200 | 200 (proxy) | 1 (assumed_default) | 0.114 **FAIL** (level 0.0625, rate) | 0.937 (level 0.938, rate) | 509/1000 |  |  |
| count | SeqOneByOne:KK21 | CountHurdleNegBin | gradient | ~. | 200 | 200 (proxy) | 1 (assumed_default) | 0.125 **FAIL** (level 0.0625, rate) | 0.939 (level 0.938, rate) | 509/1000 |  |  |
| count | SeqOneByOne:KK21stepwise | CountHurdleNegBin | gradient | ~. | 200 | 200 (proxy) | 1 (assumed_default) | 0.112 **FAIL** (level 0.0625, rate) | 0.949 (level 0.938, rate) | 514/1000 |  |  |
| count | SeqOneByOne:RandomBlockSize@0.2 | CountHurdleNegBin | gradient | ~. | 200 | 200 (proxy) | 1 (assumed_default) | 0.117 **FAIL** (level 0.0625, rate) | 0.949 (level 0.938, rate) | 530/1000 |  |  |
| count | SeqOneByOne:SPBR | CountHurdleNegBin | gradient | ~. | 200 | 200 (proxy) | 1 (assumed_default) | 0.115 **FAIL** (level 0.0625, rate) | 0.948 (level 0.938, rate) | 504/1000 |  |  |
| count | Fixed:GreedyDOptimal@0.2 | CountHurdleNegBin | gradient | ~. | 1000 | 1000 (proxy) | 1 (assumed_default) | 0.0959 **FAIL** (level 0.05, rate check) | 0.936 (level 0.948, rate) | 534/1000 |  |  |
| count | SeqOneByOne:iBCRD | CountZeroInflatedNegBin | gradient | ~. | 50 | 50 | unknown | 0.134 (level 0.175, accepted) | 0.846 **FAIL** (level 0.9, unknown) | 976/1000 | size | rate unknown: open a TODO to establish it |
| count | SeqOneByOne:KK14 | CountZeroInflatedNegBin | gradient | ~. | 50 | 50 | unknown | 0.127 (level 0.17, accepted) | 0.857 **FAIL** (level 0.9, unknown) | 977/1000 | size | rate unknown: open a TODO to establish it |
| count | SeqOneByOne:SPBR | CountZeroInflatedNegBin | gradient | ~. | 50 | 50 | unknown | 0.116 (level 0.175, accepted) | 0.853 **FAIL** (level 0.9, unknown) | 978/1000 | size | rate unknown: open a TODO to establish it |
| count | Fixed:Bernoulli | CountZeroInflatedNegBin | lik_ratio | ~. | 50 | 50 | unknown | 0.151 (level 0.185, accepted) | 0.847 **FAIL** (level 0.9, unknown) | 986/1000 | size | rate unknown: open a TODO to establish it |
| count | Fixed:Bernoulli@0.2 | CountZeroInflatedNegBin | lik_ratio | ~. | 50 | 10 | unknown | 0.133 (level 0.175, accepted) | 0.857 **FAIL** (level 0.9, unknown) | 982/1000 | size | rate unknown: open a TODO to establish it |
| count | Fixed:BinaryMatch | CountZeroInflatedNegBin | lik_ratio | ~. | 50 | 50 | unknown | 0.167 (level 0.19, accepted) | 0.836 **FAIL** (level 0.9, unknown) | 978/1000 | size | rate unknown: open a TODO to establish it |
| count | Fixed:Blocking | CountZeroInflatedNegBin | lik_ratio | ~. | 50 | 50 | unknown | 0.149 (level 0.18, accepted) | 0.844 **FAIL** (level 0.9, unknown) | 979/1000 | size | rate unknown: open a TODO to establish it |
| count | Fixed:Greedy | CountZeroInflatedNegBin | lik_ratio | ~. | 50 | 50 | unknown | 0.155 (level 0.18, accepted) | 0.842 **FAIL** (level 0.9, unknown) | 980/1000 | size | rate unknown: open a TODO to establish it |
| count | Fixed:GreedyDOptimal | CountZeroInflatedNegBin | lik_ratio | ~. | 50 | 50 | unknown | 0.155 (level 0.18, accepted) | 0.842 **FAIL** (level 0.9, unknown) | 980/1000 | size | rate unknown: open a TODO to establish it |
| count | Fixed:iBCRD | CountZeroInflatedNegBin | lik_ratio | ~. | 50 | 50 | unknown | 0.142 (level 0.18, accepted) | 0.848 **FAIL** (level 0.9, unknown) | 977/1000 | size | rate unknown: open a TODO to establish it |
| count | Fixed:Optimal | CountZeroInflatedNegBin | lik_ratio | ~. | 50 | 50 | unknown | 0.143 (level 0.175, accepted) | 0.844 **FAIL** (level 0.9, unknown) | 986/1000 | size | rate unknown: open a TODO to establish it |
| count | Fixed:Optimal@0.2 | CountZeroInflatedNegBin | lik_ratio | ~. | 50 | 10 | unknown | 0.141 (level 0.19, accepted) | 0.848 **FAIL** (level 0.9, unknown) | 971/1000 | size | rate unknown: open a TODO to establish it |
| count | Fixed:OptimalBlocks@0.2 | CountZeroInflatedNegBin | lik_ratio | ~. | 50 | 10 | unknown | 0.143 **FAIL** (level 0.1, unknown) | 0.864 (level 0.9, unknown) | 982/1000 |  | rate unknown: open a TODO to establish it |
| count | Fixed:OptimalBlocks | CountZeroInflatedNegBin | lik_ratio | ~. | 50 | 50 | unknown | 0.133 (level 0.19, accepted) | 0.851 **FAIL** (level 0.9, unknown) | 984/1000 | size | rate unknown: open a TODO to establish it |
| count | Fixed:Rerandomization | CountZeroInflatedNegBin | lik_ratio | ~. | 50 | 50 | unknown | 0.135 (level 0.19, accepted) | 0.857 **FAIL** (level 0.9, unknown) | 989/1000 | size | rate unknown: open a TODO to establish it |
| count | Fixed:Rerandomization@0.2 | CountZeroInflatedNegBin | lik_ratio | ~. | 50 | 10 | unknown | 0.155 (level 0.16, accepted) | 0.831 **FAIL** (level 0.9, unknown) | 986/1000 | size | rate unknown: open a TODO to establish it |
| count | SeqOneByOne:Atkinson | CountZeroInflatedNegBin | lik_ratio | ~. | 50 | 50 | unknown | 0.15 (level 0.18, accepted) | 0.838 **FAIL** (level 0.9, unknown) | 986/1000 | size | rate unknown: open a TODO to establish it |
| count | SeqOneByOne:Bernoulli@0.2 | CountZeroInflatedNegBin | lik_ratio | ~. | 50 | 10 | unknown | 0.144 (level 0.17, accepted) | 0.852 **FAIL** (level 0.9, unknown) | 980/1000 | size | rate unknown: open a TODO to establish it |
| count | SeqOneByOne:iBCRD | CountZeroInflatedNegBin | lik_ratio | ~. | 50 | 50 | unknown | 0.154 (level 0.175, accepted) | 0.84 **FAIL** (level 0.9, unknown) | 976/1000 | size | rate unknown: open a TODO to establish it |
| count | SeqOneByOne:KK14 | CountZeroInflatedNegBin | lik_ratio | ~. | 50 | 50 | unknown | 0.156 **FAIL** (level 0.1, unknown) | 0.839 **FAIL** (level 0.9, unknown) | 977/1000 |  | rate unknown: open a TODO to establish it |
| count | SeqOneByOne:KK21stepwise | CountZeroInflatedNegBin | lik_ratio | ~. | 50 | 50 | unknown | 0.155 (level 0.195, accepted) | 0.838 **FAIL** (level 0.9, unknown) | 979/1000 | size | rate unknown: open a TODO to establish it |
| count | SeqOneByOne:RandomBlockSize | CountZeroInflatedNegBin | lik_ratio | ~. | 50 | 50 | unknown | 0.156 (level 0.175, accepted) | 0.835 **FAIL** (level 0.9, unknown) | 986/1000 | size | rate unknown: open a TODO to establish it |
| count | SeqOneByOne:Urn | CountZeroInflatedNegBin | lik_ratio | ~. | 50 | 50 | unknown | 0.148 **FAIL** (level 0.1, unknown) | 0.851 **FAIL** (level 0.9, unknown) | 981/1000 |  | rate unknown: open a TODO to establish it |
| count | SeqOneByOne:Bernoulli@0.2 | CountZeroInflatedNegBin | wald | ~1 | 50 | 10 | unknown | 0.146 **FAIL** (level 0.1, unknown) | 0.854 **FAIL** (level 0.9, unknown) | 1000/1000 |  | rate unknown: open a TODO to establish it |
| count | Fixed:OptimalBlocks@0.2 | CountZeroInflatedPoisson | gradient | ~1 | 50 | 10 | unknown | 0.163 **FAIL** (level 0.1, unknown) | 0.838 **FAIL** (level 0.9, unknown) | 1000/1000 |  | rate unknown: open a TODO to establish it |
| count | SeqOneByOne:Atkinson | CountZeroInflatedPoisson | gradient | ~1 | 50 | 50 | unknown | 0.147 **FAIL** (level 0.1, unknown) | 0.853 **FAIL** (level 0.9, unknown) | 1000/1000 |  | rate unknown: open a TODO to establish it |
| count | Fixed:Optimal@0.2 | CountZeroInflatedPoisson | gradient | ~1 | 200 | 40 | unknown | 0.142 **FAIL** (level 0.1, unknown) | 0.858 **FAIL** (level 0.9, unknown) | 1000/1000 |  | rate unknown: open a TODO to establish it |

[← Campaign 2026-12-16-07f89a8a summary](README.md)
