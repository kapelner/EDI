[← Campaign 2026-12-16-07f89a8a summary](README.md)

# Class IncidModifiedPoisson

Part of the [Classes index](classes.md). Response type: incidence. Status: null effect complete, power effects complete. Verdict: **pass**.

<picture><source media="(prefers-color-scheme: dark)" srcset="figures/class-IncidModifiedPoisson-dark.png"><img alt="IncidModifiedPoisson convergence of the error with n" src="figures/class-IncidModifiedPoisson.png"></picture>

Convergence verdicts (worst over designs, formulas and effects; provisional until the class is complete):

| procedure | metric | verdict |
|---|---|---|
| estimator | bias | consistent |
| wald | coverage | slower |
| estimator | mse | slower |
| wald | se_ratio | slower |
| wald | size | slower |

Null effect: 198 cells (0 failing). Size, coverage and bias / SD against the level each is held to.

| design | n | formula | procedure | size | coverage | bias / SD | size level | coverage level | verdict |
|---|---|---|---|---|---|---|---|---|---|
| Fixed:Bernoulli | 50 | `~.` | wald | 0.046 | 0.954 | -0.072 | 0.1 | 0.9 | ok |
| Fixed:Bernoulli | 200 | `~.` | wald | 0.045 | 0.955 | 0.02 | 0.0625 | 0.938 | ok |
| Fixed:Bernoulli | 1000 | `~.` | wald | 0.044 | 0.956 | -0.033 | 0.0525 | 0.948 | ok |
| Fixed:Bernoulli | 50 | `~1` | wald | 0.035 | 0.965 | -0.074 | 0.1 | 0.9 | ok |
| Fixed:Bernoulli | 200 | `~1` | wald | 0.039 | 0.961 | 0.0092 | 0.0625 | 0.938 | ok |
| Fixed:Bernoulli | 1000 | `~1` | wald | 0.041 | 0.959 | -0.0059 | 0.0525 | 0.948 | ok |
| Fixed:Bernoulli@0.2 | 50 | `~.` | wald | 0.0461 | 0.954 | -0.086 | 0.1 | 0.9 | ok |
| Fixed:Bernoulli@0.2 | 200 | `~.` | wald | 0.049 | 0.951 | -0.037 | 0.0625 | 0.938 | ok |
| Fixed:Bernoulli@0.2 | 1000 | `~.` | wald | 0.048 | 0.952 | -0.059 | 0.0525 | 0.948 | ok |
| Fixed:Bernoulli@0.2 | 50 | `~1` | wald | 0.0541 | 0.946 | -0.095 | 0.1 | 0.9 | ok |
| Fixed:Bernoulli@0.2 | 200 | `~1` | wald | 0.039 | 0.961 | -0.027 | 0.0625 | 0.938 | ok |
| Fixed:Bernoulli@0.2 | 1000 | `~1` | wald | 0.049 | 0.951 | -0.038 | 0.0525 | 0.948 | ok |
| Fixed:BinaryMatch | 50 | `~.` | wald | 0.023 | 0.977 | 0.032 | 0.1 | 0.9 | ok |
| Fixed:BinaryMatch | 200 | `~.` | wald | 0.057 | 0.943 | -0.052 | 0.0625 | 0.938 | ok |
| Fixed:BinaryMatch | 1000 | `~.` | wald | 0.055 | 0.945 | 0.0077 | 0.0525 | 0.948 | ok |
| Fixed:BinaryMatch | 50 | `~1` | wald | 0.02 | 0.98 | 0.021 | 0.1 | 0.9 | ok |
| Fixed:BinaryMatch | 200 | `~1` | wald | 0.053 | 0.947 | -0.055 | 0.0625 | 0.938 | ok |
| Fixed:BinaryMatch | 1000 | `~1` | wald | 0.057 | 0.943 | 0.0061 | 0.0525 | 0.948 | ok |
| Fixed:Blocking | 50 | `~.` | wald | 0.042 | 0.958 | 0.0085 | 0.1 | 0.9 | ok |
| Fixed:Blocking | 200 | `~.` | wald | 0.034 | 0.966 | 0.043 | 0.0625 | 0.938 | ok |
| Fixed:Blocking | 1000 | `~.` | wald | 0.055 | 0.945 | 0.02 | 0.0525 | 0.948 | ok |
| Fixed:Blocking | 50 | `~1` | wald | 0.036 | 0.964 | 0.0047 | 0.1 | 0.9 | ok |
| Fixed:Blocking | 200 | `~1` | wald | 0.03 | 0.97 | 0.027 | 0.0625 | 0.938 | ok |
| Fixed:Blocking | 1000 | `~1` | wald | 0.049 | 0.951 | 0.025 | 0.0525 | 0.948 | ok |
| Fixed:Blocking@0.2 | 50 | `~.` | wald | 0.0412 | 0.959 | -0.1 | 0.1 | 0.9 | ok |
| Fixed:Blocking@0.2 | 200 | `~.` | wald | 0.044 | 0.956 | -0.011 | 0.0625 | 0.938 | ok |
| Fixed:Blocking@0.2 | 1000 | `~.` | wald | 0.046 | 0.954 | 0.0095 | 0.0525 | 0.948 | ok |
| Fixed:Blocking@0.2 | 50 | `~1` | wald | 0.0382 | 0.962 | -0.11 | 0.1 | 0.9 | ok |
| Fixed:Blocking@0.2 | 200 | `~1` | wald | 0.047 | 0.953 | -0.043 | 0.0625 | 0.938 | ok |
| Fixed:Blocking@0.2 | 1000 | `~1` | wald | 0.05 | 0.95 | 0.014 | 0.0525 | 0.948 | ok |
| Fixed:Greedy | 50 | `~.` | wald | 0.043 | 0.957 | 0.0043 | 0.1 | 0.9 | ok |
| Fixed:Greedy | 200 | `~.` | wald | 0.054 | 0.946 | 0.037 | 0.0625 | 0.938 | ok |
| Fixed:Greedy | 1000 | `~.` | wald | 0.052 | 0.948 | -0.029 | 0.0525 | 0.948 | ok |
| Fixed:Greedy | 50 | `~1` | wald | 0.025 | 0.975 | 0.0037 | 0.1 | 0.9 | ok |
| Fixed:Greedy | 200 | `~1` | wald | 0.034 | 0.966 | 0.042 | 0.0625 | 0.938 | ok |
| Fixed:Greedy | 1000 | `~1` | wald | 0.035 | 0.965 | -0.024 | 0.0525 | 0.948 | ok |
| Fixed:Greedy@0.2 | 50 | `~.` | wald | 0.049 | 0.951 | -0.071 | 0.1 | 0.9 | ok |
| Fixed:Greedy@0.2 | 200 | `~.` | wald | 0.059 | 0.941 | -0.083 | 0.0625 | 0.938 | ok |
| Fixed:Greedy@0.2 | 1000 | `~.` | wald | 0.044 | 0.956 | -0.068 | 0.0525 | 0.948 | ok |
| Fixed:Greedy@0.2 | 50 | `~1` | wald | 0.042 | 0.958 | -0.07 | 0.1 | 0.9 | ok |
| Fixed:Greedy@0.2 | 200 | `~1` | wald | 0.04 | 0.96 | -0.073 | 0.0625 | 0.938 | ok |
| Fixed:Greedy@0.2 | 1000 | `~1` | wald | 0.026 | 0.974 | -0.054 | 0.0525 | 0.948 | ok |
| Fixed:GreedyDOptimal | 50 | `~.` | wald | 0.043 | 0.957 | 0.0043 | 0.1 | 0.9 | ok |
| Fixed:GreedyDOptimal | 200 | `~.` | wald | 0.054 | 0.946 | 0.036 | 0.0625 | 0.938 | ok |
| Fixed:GreedyDOptimal | 1000 | `~.` | wald | 0.05 | 0.95 | -0.019 | 0.0525 | 0.948 | ok |
| Fixed:GreedyDOptimal | 50 | `~1` | wald | 0.025 | 0.975 | 0.0037 | 0.1 | 0.9 | ok |
| Fixed:GreedyDOptimal | 200 | `~1` | wald | 0.034 | 0.966 | 0.041 | 0.0625 | 0.938 | ok |
| Fixed:GreedyDOptimal | 1000 | `~1` | wald | 0.032 | 0.968 | -0.014 | 0.0525 | 0.948 | ok |
| Fixed:GreedyDOptimal@0.2 | 50 | `~.` | wald | 0.049 | 0.951 | -0.071 | 0.1 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 200 | `~.` | wald | 0.059 | 0.941 | -0.082 | 0.0625 | 0.938 | ok |
| Fixed:GreedyDOptimal@0.2 | 1000 | `~.` | wald | 0.049 | 0.951 | -0.079 | 0.0525 | 0.948 | ok |
| Fixed:GreedyDOptimal@0.2 | 50 | `~1` | wald | 0.042 | 0.958 | -0.07 | 0.1 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 200 | `~1` | wald | 0.04 | 0.96 | -0.072 | 0.0625 | 0.938 | ok |
| Fixed:GreedyDOptimal@0.2 | 1000 | `~1` | wald | 0.025 | 0.975 | -0.065 | 0.0525 | 0.948 | ok |
| Fixed:iBCRD | 50 | `~.` | wald | 0.046 | 0.954 | 0.0052 | 0.1 | 0.9 | ok |
| Fixed:iBCRD | 200 | `~.` | wald | 0.04 | 0.96 | -0.042 | 0.0625 | 0.938 | ok |
| Fixed:iBCRD | 1000 | `~.` | wald | 0.049 | 0.951 | 0.049 | 0.0525 | 0.948 | ok |
| Fixed:iBCRD | 50 | `~1` | wald | 0.039 | 0.961 | -0.00071 | 0.1 | 0.9 | ok |
| Fixed:iBCRD | 200 | `~1` | wald | 0.033 | 0.967 | -0.037 | 0.0625 | 0.938 | ok |
| Fixed:iBCRD | 1000 | `~1` | wald | 0.042 | 0.958 | 0.043 | 0.0525 | 0.948 | ok |
| Fixed:iBCRD@0.2 | 50 | `~.` | wald | 0.036 | 0.964 | -0.092 | 0.1 | 0.9 | ok |
| Fixed:iBCRD@0.2 | 200 | `~.` | wald | 0.053 | 0.947 | -0.033 | 0.0625 | 0.938 | ok |
| Fixed:iBCRD@0.2 | 1000 | `~.` | wald | 0.06 | 0.94 | 0.0029 | 0.0525 | 0.948 | ok |
| Fixed:iBCRD@0.2 | 50 | `~1` | wald | 0.045 | 0.955 | -0.099 | 0.1 | 0.9 | ok |
| Fixed:iBCRD@0.2 | 200 | `~1` | wald | 0.049 | 0.951 | -0.041 | 0.0625 | 0.938 | ok |
| Fixed:iBCRD@0.2 | 1000 | `~1` | wald | 0.059 | 0.941 | -0.0049 | 0.0525 | 0.948 | ok |
| Fixed:MatchingGreedyPairSwitching | 50 | `~.` | wald | 0.028 | 0.972 | 0.019 | 0.1 | 0.9 | ok |
| Fixed:MatchingGreedyPairSwitching | 200 | `~.` | wald | 0.055 | 0.945 | 0.01 | 0.0625 | 0.938 | ok |
| Fixed:MatchingGreedyPairSwitching | 1000 | `~.` | wald | 0.038 | 0.962 | -0.0075 | 0.0525 | 0.948 | ok |
| Fixed:MatchingGreedyPairSwitching | 50 | `~1` | wald | 0.014 | 0.986 | 0.02 | 0.1 | 0.9 | ok |
| Fixed:MatchingGreedyPairSwitching | 200 | `~1` | wald | 0.033 | 0.967 | 0.011 | 0.0625 | 0.938 | ok |
| Fixed:MatchingGreedyPairSwitching | 1000 | `~1` | wald | 0.024 | 0.976 | -0.01 | 0.0525 | 0.948 | ok |
| Fixed:Optimal | 50 | `~.` | wald | 0.052 | 0.948 | -0.042 | 0.1 | 0.9 | ok |
| Fixed:Optimal | 200 | `~.` | wald | 0.051 | 0.949 | -0.026 | 0.0625 | 0.938 | ok |
| Fixed:Optimal | 1000 | `~.` | wald | 0.049 | 0.951 | 0.028 | 0.0525 | 0.948 | ok |
| Fixed:Optimal | 50 | `~1` | wald | 0.028 | 0.972 | -0.022 | 0.1 | 0.9 | ok |
| Fixed:Optimal | 200 | `~1` | wald | 0.025 | 0.975 | -0.035 | 0.0625 | 0.938 | ok |
| Fixed:Optimal | 1000 | `~1` | wald | 0.031 | 0.969 | 0.031 | 0.0525 | 0.948 | ok |
| Fixed:Optimal@0.2 | 50 | `~.` | wald | 0.045 | 0.955 | -0.014 | 0.1 | 0.9 | ok |
| Fixed:Optimal@0.2 | 200 | `~.` | wald | 0.056 | 0.944 | -0.029 | 0.0625 | 0.938 | ok |
| Fixed:Optimal@0.2 | 1000 | `~.` | wald | 0.043 | 0.957 | 0.018 | 0.0525 | 0.948 | ok |
| Fixed:Optimal@0.2 | 50 | `~1` | wald | 0.033 | 0.967 | -0.049 | 0.1 | 0.9 | ok |
| Fixed:Optimal@0.2 | 200 | `~1` | wald | 0.037 | 0.963 | -0.051 | 0.0625 | 0.938 | ok |
| Fixed:Optimal@0.2 | 1000 | `~1` | wald | 0.026 | 0.974 | 0.015 | 0.0525 | 0.948 | ok |
| Fixed:OptimalBlocks | 50 | `~.` | wald | 0.046 | 0.954 | 0.016 | 0.1 | 0.9 | ok |
| Fixed:OptimalBlocks | 200 | `~.` | wald | 0.048 | 0.952 | 0.006 | 0.0625 | 0.938 | ok |
| Fixed:OptimalBlocks | 1000 | `~.` | wald | 0.045 | 0.955 | 0.011 | 0.0525 | 0.948 | ok |
| Fixed:OptimalBlocks | 50 | `~1` | wald | 0.029 | 0.971 | 0.0043 | 0.1 | 0.9 | ok |
| Fixed:OptimalBlocks | 200 | `~1` | wald | 0.034 | 0.966 | 0.013 | 0.0625 | 0.938 | ok |
| Fixed:OptimalBlocks | 1000 | `~1` | wald | 0.035 | 0.965 | 0.0061 | 0.0525 | 0.948 | ok |
| Fixed:OptimalBlocks@0.2 | 50 | `~.` | wald | 0.0471 | 0.953 | -0.078 | 0.1 | 0.9 | ok |
| Fixed:OptimalBlocks@0.2 | 200 | `~.` | wald | 0.045 | 0.955 | -0.02 | 0.0625 | 0.938 | ok |
| Fixed:OptimalBlocks@0.2 | 1000 | `~.` | wald | 0.042 | 0.958 | -0.000074 | 0.0525 | 0.948 | ok |
| Fixed:OptimalBlocks@0.2 | 50 | `~1` | wald | 0.0411 | 0.959 | -0.081 | 0.1 | 0.9 | ok |
| Fixed:OptimalBlocks@0.2 | 200 | `~1` | wald | 0.042 | 0.958 | -0.019 | 0.0625 | 0.938 | ok |
| Fixed:OptimalBlocks@0.2 | 1000 | `~1` | wald | 0.034 | 0.966 | -0.0097 | 0.0525 | 0.948 | ok |
| Fixed:Rerandomization | 50 | `~.` | wald | 0.05 | 0.95 | 0.041 | 0.1 | 0.9 | ok |
| Fixed:Rerandomization | 200 | `~.` | wald | 0.033 | 0.967 | 0.018 | 0.0625 | 0.938 | ok |
| Fixed:Rerandomization | 1000 | `~.` | wald | 0.026 | 0.974 | -0.017 | 0.0525 | 0.948 | ok |
| Fixed:Rerandomization | 50 | `~1` | wald | 0.038 | 0.962 | 0.02 | 0.1 | 0.9 | ok |
| Fixed:Rerandomization | 200 | `~1` | wald | 0.022 | 0.978 | 0.0045 | 0.0625 | 0.938 | ok |
| Fixed:Rerandomization | 1000 | `~1` | wald | 0.025 | 0.975 | -0.011 | 0.0525 | 0.948 | ok |
| Fixed:Rerandomization@0.2 | 50 | `~.` | wald | 0.035 | 0.965 | -0.12 | 0.1 | 0.9 | ok |
| Fixed:Rerandomization@0.2 | 200 | `~.` | wald | 0.037 | 0.963 | -0.0017 | 0.0625 | 0.938 | ok |
| Fixed:Rerandomization@0.2 | 1000 | `~.` | wald | 0.048 | 0.952 | -0.028 | 0.0525 | 0.948 | ok |
| Fixed:Rerandomization@0.2 | 50 | `~1` | wald | 0.037 | 0.963 | -0.15 | 0.1 | 0.9 | ok |
| Fixed:Rerandomization@0.2 | 200 | `~1` | wald | 0.026 | 0.974 | -0.013 | 0.0625 | 0.938 | ok |
| Fixed:Rerandomization@0.2 | 1000 | `~1` | wald | 0.034 | 0.966 | -0.021 | 0.0525 | 0.948 | ok |
| SeqOneByOne:Atkinson | 50 | `~.` | wald | 0.047 | 0.953 | -0.0086 | 0.1 | 0.9 | ok |
| SeqOneByOne:Atkinson | 200 | `~.` | wald | 0.053 | 0.947 | 0.0089 | 0.0625 | 0.938 | ok |
| SeqOneByOne:Atkinson | 1000 | `~.` | wald | 0.046 | 0.954 | 0.042 | 0.0525 | 0.948 | ok |
| SeqOneByOne:Atkinson | 50 | `~1` | wald | 0.019 | 0.981 | -0.03 | 0.1 | 0.9 | ok |
| SeqOneByOne:Atkinson | 200 | `~1` | wald | 0.035 | 0.965 | 0.0077 | 0.0625 | 0.938 | ok |
| SeqOneByOne:Atkinson | 1000 | `~1` | wald | 0.031 | 0.969 | 0.044 | 0.0525 | 0.948 | ok |
| SeqOneByOne:Bernoulli | 50 | `~.` | wald | 0.037 | 0.963 | 0.017 | 0.1 | 0.9 | ok |
| SeqOneByOne:Bernoulli | 200 | `~.` | wald | 0.041 | 0.959 | 0.035 | 0.0625 | 0.938 | ok |
| SeqOneByOne:Bernoulli | 1000 | `~.` | wald | 0.055 | 0.945 | 0.038 | 0.0525 | 0.948 | ok |
| SeqOneByOne:Bernoulli | 50 | `~1` | wald | 0.031 | 0.969 | 0.054 | 0.1 | 0.9 | ok |
| SeqOneByOne:Bernoulli | 200 | `~1` | wald | 0.037 | 0.963 | 0.05 | 0.0625 | 0.938 | ok |
| SeqOneByOne:Bernoulli | 1000 | `~1` | wald | 0.05 | 0.95 | 0.0057 | 0.0525 | 0.948 | ok |
| SeqOneByOne:Bernoulli@0.2 | 50 | `~.` | wald | 0.0431 | 0.957 | -0.083 | 0.1 | 0.9 | ok |
| SeqOneByOne:Bernoulli@0.2 | 200 | `~.` | wald | 0.041 | 0.959 | -0.053 | 0.0625 | 0.938 | ok |
| SeqOneByOne:Bernoulli@0.2 | 1000 | `~.` | wald | 0.044 | 0.956 | -0.01 | 0.0525 | 0.948 | ok |
| SeqOneByOne:Bernoulli@0.2 | 50 | `~1` | wald | 0.0511 | 0.949 | -0.088 | 0.1 | 0.9 | ok |
| SeqOneByOne:Bernoulli@0.2 | 200 | `~1` | wald | 0.05 | 0.95 | -0.051 | 0.0625 | 0.938 | ok |
| SeqOneByOne:Bernoulli@0.2 | 1000 | `~1` | wald | 0.045 | 0.955 | -0.037 | 0.0525 | 0.948 | ok |
| SeqOneByOne:Efron | 50 | `~.` | wald | 0.046 | 0.954 | 0.022 | 0.1 | 0.9 | ok |
| SeqOneByOne:Efron | 200 | `~.` | wald | 0.049 | 0.951 | 0.027 | 0.0625 | 0.938 | ok |
| SeqOneByOne:Efron | 1000 | `~.` | wald | 0.043 | 0.957 | -0.014 | 0.0525 | 0.948 | ok |
| SeqOneByOne:Efron | 50 | `~1` | wald | 0.041 | 0.959 | 0.042 | 0.1 | 0.9 | ok |
| SeqOneByOne:Efron | 200 | `~1` | wald | 0.046 | 0.954 | 0.013 | 0.0625 | 0.938 | ok |
| SeqOneByOne:Efron | 1000 | `~1` | wald | 0.044 | 0.956 | -0.039 | 0.0525 | 0.948 | ok |
| SeqOneByOne:iBCRD | 50 | `~.` | wald | 0.032 | 0.968 | 0.0065 | 0.1 | 0.9 | ok |
| SeqOneByOne:iBCRD | 200 | `~.` | wald | 0.055 | 0.945 | 0.0077 | 0.0625 | 0.938 | ok |
| SeqOneByOne:iBCRD | 1000 | `~.` | wald | 0.053 | 0.947 | 0.0058 | 0.0525 | 0.948 | ok |
| SeqOneByOne:iBCRD | 50 | `~1` | wald | 0.029 | 0.971 | 0.034 | 0.1 | 0.9 | ok |
| SeqOneByOne:iBCRD | 200 | `~1` | wald | 0.054 | 0.946 | 0.0072 | 0.0625 | 0.938 | ok |
| SeqOneByOne:iBCRD | 1000 | `~1` | wald | 0.043 | 0.957 | 0.0054 | 0.0525 | 0.948 | ok |
| SeqOneByOne:iBCRD@0.2 | 50 | `~.` | wald | 0.0411 | 0.959 | -0.075 | 0.1 | 0.9 | ok |
| SeqOneByOne:iBCRD@0.2 | 200 | `~.` | wald | 0.045 | 0.955 | -0.046 | 0.0625 | 0.938 | ok |
| SeqOneByOne:iBCRD@0.2 | 1000 | `~.` | wald | 0.042 | 0.958 | -0.015 | 0.0525 | 0.948 | ok |
| SeqOneByOne:iBCRD@0.2 | 50 | `~1` | wald | 0.0501 | 0.95 | -0.081 | 0.1 | 0.9 | ok |
| SeqOneByOne:iBCRD@0.2 | 200 | `~1` | wald | 0.05 | 0.95 | -0.034 | 0.0625 | 0.938 | ok |
| SeqOneByOne:iBCRD@0.2 | 1000 | `~1` | wald | 0.049 | 0.951 | -0.039 | 0.0525 | 0.948 | ok |
| SeqOneByOne:KK14 | 50 | `~.` | wald | 0.032 | 0.968 | -0.047 | 0.1 | 0.9 | ok |
| SeqOneByOne:KK14 | 200 | `~.` | wald | 0.04 | 0.96 | 0.03 | 0.0625 | 0.938 | ok |
| SeqOneByOne:KK14 | 1000 | `~.` | wald | 0.045 | 0.955 | -0.033 | 0.0525 | 0.948 | ok |
| SeqOneByOne:KK14 | 50 | `~1` | wald | 0.028 | 0.972 | -0.017 | 0.1 | 0.9 | ok |
| SeqOneByOne:KK14 | 200 | `~1` | wald | 0.045 | 0.955 | 0.024 | 0.0625 | 0.938 | ok |
| SeqOneByOne:KK14 | 1000 | `~1` | wald | 0.045 | 0.955 | -0.025 | 0.0525 | 0.948 | ok |
| SeqOneByOne:KK21 | 50 | `~.` | wald | 0.024 | 0.976 | 0.018 | 0.1 | 0.9 | ok |
| SeqOneByOne:KK21 | 200 | `~.` | wald | 0.042 | 0.958 | 0.023 | 0.0625 | 0.938 | ok |
| SeqOneByOne:KK21 | 1000 | `~.` | wald | 0.058 | 0.942 | -0.0043 | 0.0525 | 0.948 | ok |
| SeqOneByOne:KK21 | 50 | `~1` | wald | 0.028 | 0.972 | 0.024 | 0.1 | 0.9 | ok |
| SeqOneByOne:KK21 | 200 | `~1` | wald | 0.04 | 0.96 | 0.017 | 0.0625 | 0.938 | ok |
| SeqOneByOne:KK21 | 1000 | `~1` | wald | 0.056 | 0.944 | 0.0059 | 0.0525 | 0.948 | ok |
| SeqOneByOne:KK21stepwise | 50 | `~.` | wald | 0.034 | 0.966 | -0.06 | 0.1 | 0.9 | ok |
| SeqOneByOne:KK21stepwise | 200 | `~.` | wald | 0.052 | 0.948 | 0.067 | 0.0625 | 0.938 | ok |
| SeqOneByOne:KK21stepwise | 1000 | `~.` | wald | 0.052 | 0.948 | -0.043 | 0.0525 | 0.948 | ok |
| SeqOneByOne:KK21stepwise | 50 | `~1` | wald | 0.044 | 0.956 | -0.036 | 0.1 | 0.9 | ok |
| SeqOneByOne:KK21stepwise | 200 | `~1` | wald | 0.046 | 0.954 | 0.061 | 0.0625 | 0.938 | ok |
| SeqOneByOne:KK21stepwise | 1000 | `~1` | wald | 0.055 | 0.945 | -0.033 | 0.0525 | 0.948 | ok |
| SeqOneByOne:PocockSimon | 50 | `~.` | wald | 0.035 | 0.965 | 0.04 | 0.1 | 0.9 | ok |
| SeqOneByOne:PocockSimon | 200 | `~.` | wald | 0.041 | 0.959 | 0.02 | 0.0625 | 0.938 | ok |
| SeqOneByOne:PocockSimon | 1000 | `~.` | wald | 0.048 | 0.952 | 0.0081 | 0.0525 | 0.948 | ok |
| SeqOneByOne:PocockSimon | 50 | `~1` | wald | 0.039 | 0.961 | 0.039 | 0.1 | 0.9 | ok |
| SeqOneByOne:PocockSimon | 200 | `~1` | wald | 0.044 | 0.956 | 0.01 | 0.0625 | 0.938 | ok |
| SeqOneByOne:PocockSimon | 1000 | `~1` | wald | 0.047 | 0.953 | 0.033 | 0.0525 | 0.948 | ok |
| SeqOneByOne:RandomBlockSize | 50 | `~.` | wald | 0.049 | 0.951 | -0.024 | 0.1 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize | 200 | `~.` | wald | 0.039 | 0.961 | -0.021 | 0.0625 | 0.938 | ok |
| SeqOneByOne:RandomBlockSize | 1000 | `~.` | wald | 0.046 | 0.954 | 0.0048 | 0.0525 | 0.948 | ok |
| SeqOneByOne:RandomBlockSize | 50 | `~1` | wald | 0.026 | 0.974 | -0.033 | 0.1 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize | 200 | `~1` | wald | 0.033 | 0.967 | -0.031 | 0.0625 | 0.938 | ok |
| SeqOneByOne:RandomBlockSize | 1000 | `~1` | wald | 0.045 | 0.955 | -0.00064 | 0.0525 | 0.948 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | `~.` | wald | 0.035 | 0.965 | -0.093 | 0.1 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | `~.` | wald | 0.048 | 0.952 | -0.011 | 0.0625 | 0.938 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 1000 | `~.` | wald | 0.06 | 0.94 | 0.00032 | 0.0525 | 0.948 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | `~1` | wald | 0.036 | 0.964 | -0.1 | 0.1 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | `~1` | wald | 0.043 | 0.957 | -0.0083 | 0.0625 | 0.938 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 1000 | `~1` | wald | 0.05 | 0.95 | -0.0084 | 0.0525 | 0.948 | ok |
| SeqOneByOne:SPBR | 50 | `~.` | wald | 0.047 | 0.953 | -0.034 | 0.1 | 0.9 | ok |
| SeqOneByOne:SPBR | 200 | `~.` | wald | 0.044 | 0.956 | -0.073 | 0.0625 | 0.938 | ok |
| SeqOneByOne:SPBR | 1000 | `~.` | wald | 0.046 | 0.954 | -0.0046 | 0.0525 | 0.948 | ok |
| SeqOneByOne:SPBR | 50 | `~1` | wald | 0.038 | 0.962 | -0.025 | 0.1 | 0.9 | ok |
| SeqOneByOne:SPBR | 200 | `~1` | wald | 0.031 | 0.969 | -0.069 | 0.0625 | 0.938 | ok |
| SeqOneByOne:SPBR | 1000 | `~1` | wald | 0.042 | 0.958 | 0.0042 | 0.0525 | 0.948 | ok |
| SeqOneByOne:SPBR@0.2 | 50 | `~.` | wald | 0.0561 | 0.944 | -0.074 | 0.1 | 0.9 | ok |
| SeqOneByOne:SPBR@0.2 | 200 | `~.` | wald | 0.06 | 0.94 | -0.023 | 0.0625 | 0.938 | ok |
| SeqOneByOne:SPBR@0.2 | 1000 | `~.` | wald | 0.046 | 0.954 | -0.025 | 0.0525 | 0.948 | ok |
| SeqOneByOne:SPBR@0.2 | 50 | `~1` | wald | 0.0531 | 0.947 | -0.075 | 0.1 | 0.9 | ok |
| SeqOneByOne:SPBR@0.2 | 200 | `~1` | wald | 0.05 | 0.95 | -0.0012 | 0.0625 | 0.938 | ok |
| SeqOneByOne:SPBR@0.2 | 1000 | `~1` | wald | 0.049 | 0.951 | -0.015 | 0.0525 | 0.948 | ok |
| SeqOneByOne:Urn | 50 | `~.` | wald | 0.034 | 0.966 | 0.022 | 0.1 | 0.9 | ok |
| SeqOneByOne:Urn | 200 | `~.` | wald | 0.044 | 0.956 | -0.0013 | 0.0625 | 0.938 | ok |
| SeqOneByOne:Urn | 1000 | `~.` | wald | 0.042 | 0.958 | -0.0067 | 0.0525 | 0.948 | ok |
| SeqOneByOne:Urn | 50 | `~1` | wald | 0.037 | 0.963 | 0.02 | 0.1 | 0.9 | ok |
| SeqOneByOne:Urn | 200 | `~1` | wald | 0.041 | 0.959 | -0.013 | 0.0625 | 0.938 | ok |
| SeqOneByOne:Urn | 1000 | `~1` | wald | 0.041 | 0.959 | 0.012 | 0.0525 | 0.948 | ok |

Power effects: 396 cells (0 failing coverage).

| design | n | effect | formula | procedure | power | coverage of the true estimand | coverage level | verdict |
|---|---|---|---|---|---|---|---|---|
| Fixed:Bernoulli | 50 | power20 | `~.` | wald | 0.17 | 0.96 | 0.9 | ok |
| Fixed:Bernoulli | 200 | power20 | `~.` | wald | 0.184 | 0.958 | 0.938 | ok |
| Fixed:Bernoulli | 50 | power50 | `~.` | wald | 0.366 | 0.958 | 0.9 | ok |
| Fixed:Bernoulli | 200 | power50 | `~.` | wald | 0.43 | 0.95 | 0.938 | ok |
| Fixed:Bernoulli | 50 | power80 | `~.` | wald | 0.574 | 0.962 | 0.9 | ok |
| Fixed:Bernoulli | 200 | power80 | `~.` | wald | 0.74 | 0.95 | 0.938 | ok |
| Fixed:Bernoulli | 50 | power20 | `~1` | wald | 0.144 | 0.964 | 0.9 | ok |
| Fixed:Bernoulli | 200 | power20 | `~1` | wald | 0.162 | 0.948 | 0.938 | ok |
| Fixed:Bernoulli | 50 | power50 | `~1` | wald | 0.334 | 0.962 | 0.9 | ok |
| Fixed:Bernoulli | 200 | power50 | `~1` | wald | 0.406 | 0.94 | 0.938 | ok |
| Fixed:Bernoulli | 50 | power80 | `~1` | wald | 0.578 | 0.956 | 0.9 | ok |
| Fixed:Bernoulli | 200 | power80 | `~1` | wald | 0.668 | 0.952 | 0.938 | ok |
| Fixed:Bernoulli@0.2 | 50 | power20 | `~.` | wald | 0.16 | 0.978 | 0.9 | ok |
| Fixed:Bernoulli@0.2 | 200 | power20 | `~.` | wald | 0.152 | 0.95 | 0.938 | ok |
| Fixed:Bernoulli@0.2 | 50 | power50 | `~.` | wald | 0.29 | 0.972 | 0.9 | ok |
| Fixed:Bernoulli@0.2 | 200 | power50 | `~.` | wald | 0.346 | 0.952 | 0.938 | ok |
| Fixed:Bernoulli@0.2 | 50 | power80 | `~.` | wald | 0.454 | 0.97 | 0.9 | ok |
| Fixed:Bernoulli@0.2 | 200 | power80 | `~.` | wald | 0.59 | 0.95 | 0.938 | ok |
| Fixed:Bernoulli@0.2 | 50 | power20 | `~1` | wald | 0.164 | 0.948 | 0.9 | ok |
| Fixed:Bernoulli@0.2 | 200 | power20 | `~1` | wald | 0.15 | 0.956 | 0.938 | ok |
| Fixed:Bernoulli@0.2 | 50 | power50 | `~1` | wald | 0.336 | 0.956 | 0.9 | ok |
| Fixed:Bernoulli@0.2 | 200 | power50 | `~1` | wald | 0.314 | 0.964 | 0.938 | ok |
| Fixed:Bernoulli@0.2 | 50 | power80 | `~1` | wald | 0.574 | 0.968 | 0.9 | ok |
| Fixed:Bernoulli@0.2 | 200 | power80 | `~1` | wald | 0.578 | 0.966 | 0.938 | ok |
| Fixed:BinaryMatch | 50 | power20 | `~.` | wald | 0.108 | 0.976 | 0.9 | ok |
| Fixed:BinaryMatch | 200 | power20 | `~.` | wald | 0.158 | 0.952 | 0.938 | ok |
| Fixed:BinaryMatch | 50 | power50 | `~.` | wald | 0.336 | 0.978 | 0.9 | ok |
| Fixed:BinaryMatch | 200 | power50 | `~.` | wald | 0.426 | 0.956 | 0.938 | ok |
| Fixed:BinaryMatch | 50 | power80 | `~.` | wald | 0.582 | 0.982 | 0.9 | ok |
| Fixed:BinaryMatch | 200 | power80 | `~.` | wald | 0.74 | 0.95 | 0.938 | ok |
| Fixed:BinaryMatch | 50 | power20 | `~1` | wald | 0.11 | 0.976 | 0.9 | ok |
| Fixed:BinaryMatch | 200 | power20 | `~1` | wald | 0.162 | 0.954 | 0.938 | ok |
| Fixed:BinaryMatch | 50 | power50 | `~1` | wald | 0.336 | 0.974 | 0.9 | ok |
| Fixed:BinaryMatch | 200 | power50 | `~1` | wald | 0.426 | 0.96 | 0.938 | ok |
| Fixed:BinaryMatch | 50 | power80 | `~1` | wald | 0.584 | 0.978 | 0.9 | ok |
| Fixed:BinaryMatch | 200 | power80 | `~1` | wald | 0.738 | 0.948 | 0.938 | ok |
| Fixed:Blocking | 50 | power20 | `~.` | wald | 0.138 | 0.962 | 0.9 | ok |
| Fixed:Blocking | 200 | power20 | `~.` | wald | 0.18 | 0.96 | 0.938 | ok |
| Fixed:Blocking | 50 | power50 | `~.` | wald | 0.394 | 0.962 | 0.9 | ok |
| Fixed:Blocking | 200 | power50 | `~.` | wald | 0.496 | 0.952 | 0.938 | ok |
| Fixed:Blocking | 50 | power80 | `~.` | wald | 0.654 | 0.95 | 0.9 | ok |
| Fixed:Blocking | 200 | power80 | `~.` | wald | 0.754 | 0.958 | 0.938 | ok |
| Fixed:Blocking | 50 | power20 | `~1` | wald | 0.118 | 0.964 | 0.9 | ok |
| Fixed:Blocking | 200 | power20 | `~1` | wald | 0.164 | 0.952 | 0.938 | ok |
| Fixed:Blocking | 50 | power50 | `~1` | wald | 0.356 | 0.962 | 0.9 | ok |
| Fixed:Blocking | 200 | power50 | `~1` | wald | 0.446 | 0.958 | 0.938 | ok |
| Fixed:Blocking | 50 | power80 | `~1` | wald | 0.612 | 0.952 | 0.9 | ok |
| Fixed:Blocking | 200 | power80 | `~1` | wald | 0.678 | 0.958 | 0.938 | ok |
| Fixed:Blocking@0.2 | 50 | power20 | `~.` | wald | 0.154 | 0.942 | 0.9 | ok |
| Fixed:Blocking@0.2 | 200 | power20 | `~.` | wald | 0.168 | 0.946 | 0.938 | ok |
| Fixed:Blocking@0.2 | 50 | power50 | `~.` | wald | 0.37 | 0.964 | 0.9 | ok |
| Fixed:Blocking@0.2 | 200 | power50 | `~.` | wald | 0.356 | 0.946 | 0.938 | ok |
| Fixed:Blocking@0.2 | 50 | power80 | `~.` | wald | 0.532 | 0.956 | 0.9 | ok |
| Fixed:Blocking@0.2 | 200 | power80 | `~.` | wald | 0.594 | 0.942 | 0.938 | ok |
| Fixed:Blocking@0.2 | 50 | power20 | `~1` | wald | 0.178 | 0.952 | 0.9 | ok |
| Fixed:Blocking@0.2 | 200 | power20 | `~1` | wald | 0.148 | 0.952 | 0.938 | ok |
| Fixed:Blocking@0.2 | 50 | power50 | `~1` | wald | 0.404 | 0.958 | 0.9 | ok |
| Fixed:Blocking@0.2 | 200 | power50 | `~1` | wald | 0.33 | 0.952 | 0.938 | ok |
| Fixed:Blocking@0.2 | 50 | power80 | `~1` | wald | 0.592 | 0.956 | 0.9 | ok |
| Fixed:Blocking@0.2 | 200 | power80 | `~1` | wald | 0.526 | 0.948 | 0.938 | ok |
| Fixed:Greedy | 50 | power20 | `~.` | wald | 0.148 | 0.966 | 0.9 | ok |
| Fixed:Greedy | 200 | power20 | `~.` | wald | 0.194 | 0.944 | 0.938 | ok |
| Fixed:Greedy | 50 | power50 | `~.` | wald | 0.392 | 0.962 | 0.9 | ok |
| Fixed:Greedy | 200 | power50 | `~.` | wald | 0.476 | 0.946 | 0.938 | ok |
| Fixed:Greedy | 50 | power80 | `~.` | wald | 0.668 | 0.96 | 0.9 | ok |
| Fixed:Greedy | 200 | power80 | `~.` | wald | 0.732 | 0.954 | 0.938 | ok |
| Fixed:Greedy | 50 | power20 | `~1` | wald | 0.102 | 0.982 | 0.9 | ok |
| Fixed:Greedy | 200 | power20 | `~1` | wald | 0.154 | 0.962 | 0.938 | ok |
| Fixed:Greedy | 50 | power50 | `~1` | wald | 0.312 | 0.978 | 0.9 | ok |
| Fixed:Greedy | 200 | power50 | `~1` | wald | 0.404 | 0.964 | 0.938 | ok |
| Fixed:Greedy | 50 | power80 | `~1` | wald | 0.596 | 0.97 | 0.9 | ok |
| Fixed:Greedy | 200 | power80 | `~1` | wald | 0.684 | 0.976 | 0.938 | ok |
| Fixed:Greedy@0.2 | 50 | power20 | `~.` | wald | 0.158 | 0.946 | 0.9 | ok |
| Fixed:Greedy@0.2 | 200 | power20 | `~.` | wald | 0.186 | 0.934 | 0.938 | ok |
| Fixed:Greedy@0.2 | 50 | power50 | `~.` | wald | 0.332 | 0.958 | 0.9 | ok |
| Fixed:Greedy@0.2 | 200 | power50 | `~.` | wald | 0.378 | 0.942 | 0.938 | ok |
| Fixed:Greedy@0.2 | 50 | power80 | `~.` | wald | 0.546 | 0.968 | 0.9 | ok |
| Fixed:Greedy@0.2 | 200 | power80 | `~.` | wald | 0.594 | 0.952 | 0.938 | ok |
| Fixed:Greedy@0.2 | 50 | power20 | `~1` | wald | 0.158 | 0.966 | 0.9 | ok |
| Fixed:Greedy@0.2 | 200 | power20 | `~1` | wald | 0.152 | 0.96 | 0.938 | ok |
| Fixed:Greedy@0.2 | 50 | power50 | `~1` | wald | 0.32 | 0.958 | 0.9 | ok |
| Fixed:Greedy@0.2 | 200 | power50 | `~1` | wald | 0.33 | 0.962 | 0.938 | ok |
| Fixed:Greedy@0.2 | 50 | power80 | `~1` | wald | 0.566 | 0.976 | 0.9 | ok |
| Fixed:Greedy@0.2 | 200 | power80 | `~1` | wald | 0.544 | 0.966 | 0.938 | ok |
| Fixed:GreedyDOptimal | 50 | power20 | `~.` | wald | 0.148 | 0.966 | 0.9 | ok |
| Fixed:GreedyDOptimal | 200 | power20 | `~.` | wald | 0.196 | 0.944 | 0.938 | ok |
| Fixed:GreedyDOptimal | 50 | power50 | `~.` | wald | 0.392 | 0.962 | 0.9 | ok |
| Fixed:GreedyDOptimal | 200 | power50 | `~.` | wald | 0.474 | 0.946 | 0.938 | ok |
| Fixed:GreedyDOptimal | 50 | power80 | `~.` | wald | 0.668 | 0.96 | 0.9 | ok |
| Fixed:GreedyDOptimal | 200 | power80 | `~.` | wald | 0.732 | 0.954 | 0.938 | ok |
| Fixed:GreedyDOptimal | 50 | power20 | `~1` | wald | 0.102 | 0.982 | 0.9 | ok |
| Fixed:GreedyDOptimal | 200 | power20 | `~1` | wald | 0.156 | 0.962 | 0.938 | ok |
| Fixed:GreedyDOptimal | 50 | power50 | `~1` | wald | 0.312 | 0.978 | 0.9 | ok |
| Fixed:GreedyDOptimal | 200 | power50 | `~1` | wald | 0.404 | 0.964 | 0.938 | ok |
| Fixed:GreedyDOptimal | 50 | power80 | `~1` | wald | 0.596 | 0.97 | 0.9 | ok |
| Fixed:GreedyDOptimal | 200 | power80 | `~1` | wald | 0.684 | 0.976 | 0.938 | ok |
| Fixed:GreedyDOptimal@0.2 | 50 | power20 | `~.` | wald | 0.158 | 0.946 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 200 | power20 | `~.` | wald | 0.186 | 0.934 | 0.938 | ok |
| Fixed:GreedyDOptimal@0.2 | 50 | power50 | `~.` | wald | 0.332 | 0.958 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 200 | power50 | `~.` | wald | 0.378 | 0.942 | 0.938 | ok |
| Fixed:GreedyDOptimal@0.2 | 50 | power80 | `~.` | wald | 0.546 | 0.968 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 200 | power80 | `~.` | wald | 0.594 | 0.952 | 0.938 | ok |
| Fixed:GreedyDOptimal@0.2 | 50 | power20 | `~1` | wald | 0.158 | 0.966 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 200 | power20 | `~1` | wald | 0.15 | 0.96 | 0.938 | ok |
| Fixed:GreedyDOptimal@0.2 | 50 | power50 | `~1` | wald | 0.32 | 0.958 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 200 | power50 | `~1` | wald | 0.33 | 0.962 | 0.938 | ok |
| Fixed:GreedyDOptimal@0.2 | 50 | power80 | `~1` | wald | 0.566 | 0.976 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 200 | power80 | `~1` | wald | 0.544 | 0.966 | 0.938 | ok |
| Fixed:iBCRD | 50 | power20 | `~.` | wald | 0.13 | 0.96 | 0.9 | ok |
| Fixed:iBCRD | 200 | power20 | `~.` | wald | 0.15 | 0.954 | 0.938 | ok |
| Fixed:iBCRD | 50 | power50 | `~.` | wald | 0.322 | 0.968 | 0.9 | ok |
| Fixed:iBCRD | 200 | power50 | `~.` | wald | 0.46 | 0.966 | 0.938 | ok |
| Fixed:iBCRD | 50 | power80 | `~.` | wald | 0.586 | 0.962 | 0.9 | ok |
| Fixed:iBCRD | 200 | power80 | `~.` | wald | 0.736 | 0.958 | 0.938 | ok |
| Fixed:iBCRD | 50 | power20 | `~1` | wald | 0.116 | 0.95 | 0.9 | ok |
| Fixed:iBCRD | 200 | power20 | `~1` | wald | 0.148 | 0.95 | 0.938 | ok |
| Fixed:iBCRD | 50 | power50 | `~1` | wald | 0.294 | 0.96 | 0.9 | ok |
| Fixed:iBCRD | 200 | power50 | `~1` | wald | 0.39 | 0.954 | 0.938 | ok |
| Fixed:iBCRD | 50 | power80 | `~1` | wald | 0.524 | 0.962 | 0.9 | ok |
| Fixed:iBCRD | 200 | power80 | `~1` | wald | 0.686 | 0.96 | 0.938 | ok |
| Fixed:iBCRD@0.2 | 50 | power20 | `~.` | wald | 0.156 | 0.972 | 0.9 | ok |
| Fixed:iBCRD@0.2 | 200 | power20 | `~.` | wald | 0.178 | 0.948 | 0.938 | ok |
| Fixed:iBCRD@0.2 | 50 | power50 | `~.` | wald | 0.306 | 0.96 | 0.9 | ok |
| Fixed:iBCRD@0.2 | 200 | power50 | `~.` | wald | 0.382 | 0.962 | 0.938 | ok |
| Fixed:iBCRD@0.2 | 50 | power80 | `~.` | wald | 0.49 | 0.968 | 0.9 | ok |
| Fixed:iBCRD@0.2 | 200 | power80 | `~.` | wald | 0.616 | 0.952 | 0.938 | ok |
| Fixed:iBCRD@0.2 | 50 | power20 | `~1` | wald | 0.182 | 0.962 | 0.9 | ok |
| Fixed:iBCRD@0.2 | 200 | power20 | `~1` | wald | 0.17 | 0.944 | 0.938 | ok |
| Fixed:iBCRD@0.2 | 50 | power50 | `~1` | wald | 0.364 | 0.954 | 0.9 | ok |
| Fixed:iBCRD@0.2 | 200 | power50 | `~1` | wald | 0.362 | 0.946 | 0.938 | ok |
| Fixed:iBCRD@0.2 | 50 | power80 | `~1` | wald | 0.554 | 0.964 | 0.9 | ok |
| Fixed:iBCRD@0.2 | 200 | power80 | `~1` | wald | 0.578 | 0.952 | 0.938 | ok |
| Fixed:MatchingGreedyPairSwitching | 50 | power20 | `~.` | wald | 0.188 | 0.962 | 0.9 | ok |
| Fixed:MatchingGreedyPairSwitching | 200 | power20 | `~.` | wald | 0.188 | 0.956 | 0.938 | ok |
| Fixed:MatchingGreedyPairSwitching | 50 | power50 | `~.` | wald | 0.42 | 0.95 | 0.9 | ok |
| Fixed:MatchingGreedyPairSwitching | 200 | power50 | `~.` | wald | 0.456 | 0.946 | 0.938 | ok |
| Fixed:MatchingGreedyPairSwitching | 50 | power80 | `~.` | wald | 0.682 | 0.956 | 0.9 | ok |
| Fixed:MatchingGreedyPairSwitching | 200 | power80 | `~.` | wald | 0.748 | 0.948 | 0.938 | ok |
| Fixed:MatchingGreedyPairSwitching | 50 | power20 | `~1` | wald | 0.14 | 0.978 | 0.9 | ok |
| Fixed:MatchingGreedyPairSwitching | 200 | power20 | `~1` | wald | 0.132 | 0.97 | 0.938 | ok |
| Fixed:MatchingGreedyPairSwitching | 50 | power50 | `~1` | wald | 0.354 | 0.976 | 0.9 | ok |
| Fixed:MatchingGreedyPairSwitching | 200 | power50 | `~1` | wald | 0.386 | 0.966 | 0.938 | ok |
| Fixed:MatchingGreedyPairSwitching | 50 | power80 | `~1` | wald | 0.616 | 0.972 | 0.9 | ok |
| Fixed:MatchingGreedyPairSwitching | 200 | power80 | `~1` | wald | 0.714 | 0.97 | 0.938 | ok |
| Fixed:Optimal | 50 | power20 | `~.` | wald | 0.134 | 0.96 | 0.9 | ok |
| Fixed:Optimal | 200 | power20 | `~.` | wald | 0.164 | 0.94 | 0.938 | ok |
| Fixed:Optimal | 50 | power50 | `~.` | wald | 0.376 | 0.958 | 0.9 | ok |
| Fixed:Optimal | 200 | power50 | `~.` | wald | 0.436 | 0.94 | 0.938 | ok |
| Fixed:Optimal | 50 | power80 | `~.` | wald | 0.64 | 0.962 | 0.9 | ok |
| Fixed:Optimal | 200 | power80 | `~.` | wald | 0.718 | 0.948 | 0.938 | ok |
| Fixed:Optimal | 50 | power20 | `~1` | wald | 0.084 | 0.986 | 0.9 | ok |
| Fixed:Optimal | 200 | power20 | `~1` | wald | 0.116 | 0.966 | 0.938 | ok |
| Fixed:Optimal | 50 | power50 | `~1` | wald | 0.31 | 0.982 | 0.9 | ok |
| Fixed:Optimal | 200 | power50 | `~1` | wald | 0.376 | 0.95 | 0.938 | ok |
| Fixed:Optimal | 50 | power80 | `~1` | wald | 0.582 | 0.968 | 0.9 | ok |
| Fixed:Optimal | 200 | power80 | `~1` | wald | 0.678 | 0.962 | 0.938 | ok |
| Fixed:Optimal@0.2 | 50 | power20 | `~.` | wald | 0.204 | 0.958 | 0.9 | ok |
| Fixed:Optimal@0.2 | 200 | power20 | `~.` | wald | 0.196 | 0.944 | 0.938 | ok |
| Fixed:Optimal@0.2 | 50 | power50 | `~.` | wald | 0.368 | 0.962 | 0.9 | ok |
| Fixed:Optimal@0.2 | 200 | power50 | `~.` | wald | 0.382 | 0.94 | 0.938 | ok |
| Fixed:Optimal@0.2 | 50 | power80 | `~.` | wald | 0.606 | 0.982 | 0.9 | ok |
| Fixed:Optimal@0.2 | 200 | power80 | `~.` | wald | 0.626 | 0.932 | 0.938 | ok |
| Fixed:Optimal@0.2 | 50 | power20 | `~1` | wald | 0.188 | 0.954 | 0.9 | ok |
| Fixed:Optimal@0.2 | 200 | power20 | `~1` | wald | 0.164 | 0.956 | 0.938 | ok |
| Fixed:Optimal@0.2 | 50 | power50 | `~1` | wald | 0.374 | 0.97 | 0.9 | ok |
| Fixed:Optimal@0.2 | 200 | power50 | `~1` | wald | 0.34 | 0.956 | 0.938 | ok |
| Fixed:Optimal@0.2 | 50 | power80 | `~1` | wald | 0.608 | 0.984 | 0.9 | ok |
| Fixed:Optimal@0.2 | 200 | power80 | `~1` | wald | 0.58 | 0.952 | 0.938 | ok |
| Fixed:OptimalBlocks | 50 | power20 | `~.` | wald | 0.154 | 0.954 | 0.9 | ok |
| Fixed:OptimalBlocks | 200 | power20 | `~.` | wald | 0.158 | 0.956 | 0.938 | ok |
| Fixed:OptimalBlocks | 50 | power50 | `~.` | wald | 0.392 | 0.95 | 0.9 | ok |
| Fixed:OptimalBlocks | 200 | power50 | `~.` | wald | 0.446 | 0.934 | 0.938 | ok |
| Fixed:OptimalBlocks | 50 | power80 | `~.` | wald | 0.604 | 0.958 | 0.9 | ok |
| Fixed:OptimalBlocks | 200 | power80 | `~.` | wald | 0.76 | 0.936 | 0.938 | ok |
| Fixed:OptimalBlocks | 50 | power20 | `~1` | wald | 0.118 | 0.984 | 0.9 | ok |
| Fixed:OptimalBlocks | 200 | power20 | `~1` | wald | 0.146 | 0.96 | 0.938 | ok |
| Fixed:OptimalBlocks | 50 | power50 | `~1` | wald | 0.3 | 0.966 | 0.9 | ok |
| Fixed:OptimalBlocks | 200 | power50 | `~1` | wald | 0.398 | 0.95 | 0.938 | ok |
| Fixed:OptimalBlocks | 50 | power80 | `~1` | wald | 0.57 | 0.968 | 0.9 | ok |
| Fixed:OptimalBlocks | 200 | power80 | `~1` | wald | 0.724 | 0.954 | 0.938 | ok |
| Fixed:OptimalBlocks@0.2 | 50 | power20 | `~.` | wald | 0.174 | 0.964 | 0.9 | ok |
| Fixed:OptimalBlocks@0.2 | 200 | power20 | `~.` | wald | 0.156 | 0.972 | 0.938 | ok |
| Fixed:OptimalBlocks@0.2 | 50 | power50 | `~.` | wald | 0.344 | 0.968 | 0.9 | ok |
| Fixed:OptimalBlocks@0.2 | 200 | power50 | `~.` | wald | 0.366 | 0.94 | 0.938 | ok |
| Fixed:OptimalBlocks@0.2 | 50 | power80 | `~.` | wald | 0.556 | 0.964 | 0.9 | ok |
| Fixed:OptimalBlocks@0.2 | 200 | power80 | `~.` | wald | 0.64 | 0.958 | 0.938 | ok |
| Fixed:OptimalBlocks@0.2 | 50 | power20 | `~1` | wald | 0.174 | 0.96 | 0.9 | ok |
| Fixed:OptimalBlocks@0.2 | 200 | power20 | `~1` | wald | 0.148 | 0.98 | 0.938 | ok |
| Fixed:OptimalBlocks@0.2 | 50 | power50 | `~1` | wald | 0.374 | 0.972 | 0.9 | ok |
| Fixed:OptimalBlocks@0.2 | 200 | power50 | `~1` | wald | 0.34 | 0.956 | 0.938 | ok |
| Fixed:OptimalBlocks@0.2 | 50 | power80 | `~1` | wald | 0.582 | 0.976 | 0.9 | ok |
| Fixed:OptimalBlocks@0.2 | 200 | power80 | `~1` | wald | 0.588 | 0.968 | 0.938 | ok |
| Fixed:Rerandomization | 50 | power20 | `~.` | wald | 0.152 | 0.958 | 0.9 | ok |
| Fixed:Rerandomization | 200 | power20 | `~.` | wald | 0.206 | 0.984 | 0.938 | ok |
| Fixed:Rerandomization | 50 | power50 | `~.` | wald | 0.414 | 0.962 | 0.9 | ok |
| Fixed:Rerandomization | 200 | power50 | `~.` | wald | 0.47 | 0.978 | 0.938 | ok |
| Fixed:Rerandomization | 50 | power80 | `~.` | wald | 0.64 | 0.96 | 0.9 | ok |
| Fixed:Rerandomization | 200 | power80 | `~.` | wald | 0.786 | 0.964 | 0.938 | ok |
| Fixed:Rerandomization | 50 | power20 | `~1` | wald | 0.106 | 0.968 | 0.9 | ok |
| Fixed:Rerandomization | 200 | power20 | `~1` | wald | 0.144 | 0.982 | 0.938 | ok |
| Fixed:Rerandomization | 50 | power50 | `~1` | wald | 0.318 | 0.976 | 0.9 | ok |
| Fixed:Rerandomization | 200 | power50 | `~1` | wald | 0.412 | 0.98 | 0.938 | ok |
| Fixed:Rerandomization | 50 | power80 | `~1` | wald | 0.568 | 0.966 | 0.9 | ok |
| Fixed:Rerandomization | 200 | power80 | `~1` | wald | 0.706 | 0.974 | 0.938 | ok |
| Fixed:Rerandomization@0.2 | 50 | power20 | `~.` | wald | 0.142 | 0.96 | 0.9 | ok |
| Fixed:Rerandomization@0.2 | 200 | power20 | `~.` | wald | 0.17 | 0.952 | 0.938 | ok |
| Fixed:Rerandomization@0.2 | 50 | power50 | `~.` | wald | 0.362 | 0.966 | 0.9 | ok |
| Fixed:Rerandomization@0.2 | 200 | power50 | `~.` | wald | 0.346 | 0.94 | 0.938 | ok |
| Fixed:Rerandomization@0.2 | 50 | power80 | `~.` | wald | 0.534 | 0.978 | 0.9 | ok |
| Fixed:Rerandomization@0.2 | 200 | power80 | `~.` | wald | 0.638 | 0.96 | 0.938 | ok |
| Fixed:Rerandomization@0.2 | 50 | power20 | `~1` | wald | 0.168 | 0.97 | 0.9 | ok |
| Fixed:Rerandomization@0.2 | 200 | power20 | `~1` | wald | 0.152 | 0.96 | 0.938 | ok |
| Fixed:Rerandomization@0.2 | 50 | power50 | `~1` | wald | 0.386 | 0.956 | 0.9 | ok |
| Fixed:Rerandomization@0.2 | 200 | power50 | `~1` | wald | 0.342 | 0.942 | 0.938 | ok |
| Fixed:Rerandomization@0.2 | 50 | power80 | `~1` | wald | 0.56 | 0.98 | 0.9 | ok |
| Fixed:Rerandomization@0.2 | 200 | power80 | `~1` | wald | 0.576 | 0.968 | 0.938 | ok |
| SeqOneByOne:Atkinson | 50 | power20 | `~.` | wald | 0.156 | 0.942 | 0.9 | ok |
| SeqOneByOne:Atkinson | 200 | power20 | `~.` | wald | 0.19 | 0.948 | 0.938 | ok |
| SeqOneByOne:Atkinson | 50 | power50 | `~.` | wald | 0.354 | 0.95 | 0.9 | ok |
| SeqOneByOne:Atkinson | 200 | power50 | `~.` | wald | 0.476 | 0.95 | 0.938 | ok |
| SeqOneByOne:Atkinson | 50 | power80 | `~.` | wald | 0.644 | 0.954 | 0.9 | ok |
| SeqOneByOne:Atkinson | 200 | power80 | `~.` | wald | 0.73 | 0.958 | 0.938 | ok |
| SeqOneByOne:Atkinson | 50 | power20 | `~1` | wald | 0.096 | 0.968 | 0.9 | ok |
| SeqOneByOne:Atkinson | 200 | power20 | `~1` | wald | 0.16 | 0.956 | 0.938 | ok |
| SeqOneByOne:Atkinson | 50 | power50 | `~1` | wald | 0.292 | 0.958 | 0.9 | ok |
| SeqOneByOne:Atkinson | 200 | power50 | `~1` | wald | 0.406 | 0.96 | 0.938 | ok |
| SeqOneByOne:Atkinson | 50 | power80 | `~1` | wald | 0.576 | 0.956 | 0.9 | ok |
| SeqOneByOne:Atkinson | 200 | power80 | `~1` | wald | 0.684 | 0.964 | 0.938 | ok |
| SeqOneByOne:Bernoulli | 50 | power20 | `~.` | wald | 0.136 | 0.966 | 0.9 | ok |
| SeqOneByOne:Bernoulli | 200 | power20 | `~.` | wald | 0.196 | 0.95 | 0.938 | ok |
| SeqOneByOne:Bernoulli | 50 | power50 | `~.` | wald | 0.362 | 0.958 | 0.9 | ok |
| SeqOneByOne:Bernoulli | 200 | power50 | `~.` | wald | 0.474 | 0.95 | 0.938 | ok |
| SeqOneByOne:Bernoulli | 50 | power80 | `~.` | wald | 0.594 | 0.956 | 0.9 | ok |
| SeqOneByOne:Bernoulli | 200 | power80 | `~.` | wald | 0.73 | 0.952 | 0.938 | ok |
| SeqOneByOne:Bernoulli | 50 | power20 | `~1` | wald | 0.124 | 0.982 | 0.9 | ok |
| SeqOneByOne:Bernoulli | 200 | power20 | `~1` | wald | 0.162 | 0.956 | 0.938 | ok |
| SeqOneByOne:Bernoulli | 50 | power50 | `~1` | wald | 0.358 | 0.964 | 0.9 | ok |
| SeqOneByOne:Bernoulli | 200 | power50 | `~1` | wald | 0.406 | 0.946 | 0.938 | ok |
| SeqOneByOne:Bernoulli | 50 | power80 | `~1` | wald | 0.59 | 0.964 | 0.9 | ok |
| SeqOneByOne:Bernoulli | 200 | power80 | `~1` | wald | 0.668 | 0.958 | 0.938 | ok |
| SeqOneByOne:Bernoulli@0.2 | 50 | power20 | `~.` | wald | 0.146 | 0.97 | 0.9 | ok |
| SeqOneByOne:Bernoulli@0.2 | 200 | power20 | `~.` | wald | 0.166 | 0.932 | 0.938 | ok |
| SeqOneByOne:Bernoulli@0.2 | 50 | power50 | `~.` | wald | 0.278 | 0.978 | 0.9 | ok |
| SeqOneByOne:Bernoulli@0.2 | 200 | power50 | `~.` | wald | 0.344 | 0.932 | 0.938 | ok |
| SeqOneByOne:Bernoulli@0.2 | 50 | power80 | `~.` | wald | 0.444 | 0.964 | 0.9 | ok |
| SeqOneByOne:Bernoulli@0.2 | 200 | power80 | `~.` | wald | 0.558 | 0.96 | 0.938 | ok |
| SeqOneByOne:Bernoulli@0.2 | 50 | power20 | `~1` | wald | 0.188 | 0.936 | 0.9 | ok |
| SeqOneByOne:Bernoulli@0.2 | 200 | power20 | `~1` | wald | 0.162 | 0.942 | 0.938 | ok |
| SeqOneByOne:Bernoulli@0.2 | 50 | power50 | `~1` | wald | 0.358 | 0.952 | 0.9 | ok |
| SeqOneByOne:Bernoulli@0.2 | 200 | power50 | `~1` | wald | 0.324 | 0.946 | 0.938 | ok |
| SeqOneByOne:Bernoulli@0.2 | 50 | power80 | `~1` | wald | 0.538 | 0.956 | 0.9 | ok |
| SeqOneByOne:Bernoulli@0.2 | 200 | power80 | `~1` | wald | 0.534 | 0.954 | 0.938 | ok |
| SeqOneByOne:Efron | 50 | power20 | `~.` | wald | 0.138 | 0.96 | 0.9 | ok |
| SeqOneByOne:Efron | 200 | power20 | `~.` | wald | 0.198 | 0.954 | 0.938 | ok |
| SeqOneByOne:Efron | 50 | power50 | `~.` | wald | 0.368 | 0.966 | 0.9 | ok |
| SeqOneByOne:Efron | 200 | power50 | `~.` | wald | 0.476 | 0.938 | 0.938 | ok |
| SeqOneByOne:Efron | 50 | power80 | `~.` | wald | 0.592 | 0.962 | 0.9 | ok |
| SeqOneByOne:Efron | 200 | power80 | `~.` | wald | 0.73 | 0.954 | 0.938 | ok |
| SeqOneByOne:Efron | 50 | power20 | `~1` | wald | 0.124 | 0.964 | 0.9 | ok |
| SeqOneByOne:Efron | 200 | power20 | `~1` | wald | 0.156 | 0.946 | 0.938 | ok |
| SeqOneByOne:Efron | 50 | power50 | `~1` | wald | 0.334 | 0.962 | 0.9 | ok |
| SeqOneByOne:Efron | 200 | power50 | `~1` | wald | 0.392 | 0.944 | 0.938 | ok |
| SeqOneByOne:Efron | 50 | power80 | `~1` | wald | 0.566 | 0.95 | 0.9 | ok |
| SeqOneByOne:Efron | 200 | power80 | `~1` | wald | 0.672 | 0.954 | 0.938 | ok |
| SeqOneByOne:iBCRD | 50 | power20 | `~.` | wald | 0.134 | 0.97 | 0.9 | ok |
| SeqOneByOne:iBCRD | 200 | power20 | `~.` | wald | 0.184 | 0.948 | 0.938 | ok |
| SeqOneByOne:iBCRD | 50 | power50 | `~.` | wald | 0.352 | 0.976 | 0.9 | ok |
| SeqOneByOne:iBCRD | 200 | power50 | `~.` | wald | 0.466 | 0.952 | 0.938 | ok |
| SeqOneByOne:iBCRD | 50 | power80 | `~.` | wald | 0.614 | 0.966 | 0.9 | ok |
| SeqOneByOne:iBCRD | 200 | power80 | `~.` | wald | 0.742 | 0.954 | 0.938 | ok |
| SeqOneByOne:iBCRD | 50 | power20 | `~1` | wald | 0.122 | 0.952 | 0.9 | ok |
| SeqOneByOne:iBCRD | 200 | power20 | `~1` | wald | 0.184 | 0.944 | 0.938 | ok |
| SeqOneByOne:iBCRD | 50 | power50 | `~1` | wald | 0.32 | 0.958 | 0.9 | ok |
| SeqOneByOne:iBCRD | 200 | power50 | `~1` | wald | 0.422 | 0.936 | 0.938 | ok |
| SeqOneByOne:iBCRD | 50 | power80 | `~1` | wald | 0.602 | 0.958 | 0.9 | ok |
| SeqOneByOne:iBCRD | 200 | power80 | `~1` | wald | 0.688 | 0.944 | 0.938 | ok |
| SeqOneByOne:iBCRD@0.2 | 50 | power20 | `~.` | wald | 0.14 | 0.97 | 0.9 | ok |
| SeqOneByOne:iBCRD@0.2 | 200 | power20 | `~.` | wald | 0.184 | 0.95 | 0.938 | ok |
| SeqOneByOne:iBCRD@0.2 | 50 | power50 | `~.` | wald | 0.302 | 0.962 | 0.9 | ok |
| SeqOneByOne:iBCRD@0.2 | 200 | power50 | `~.` | wald | 0.354 | 0.93 | 0.938 | ok |
| SeqOneByOne:iBCRD@0.2 | 50 | power80 | `~.` | wald | 0.446 | 0.958 | 0.9 | ok |
| SeqOneByOne:iBCRD@0.2 | 200 | power80 | `~.` | wald | 0.552 | 0.956 | 0.938 | ok |
| SeqOneByOne:iBCRD@0.2 | 50 | power20 | `~1` | wald | 0.168 | 0.944 | 0.9 | ok |
| SeqOneByOne:iBCRD@0.2 | 200 | power20 | `~1` | wald | 0.168 | 0.938 | 0.938 | ok |
| SeqOneByOne:iBCRD@0.2 | 50 | power50 | `~1` | wald | 0.32 | 0.964 | 0.9 | ok |
| SeqOneByOne:iBCRD@0.2 | 200 | power50 | `~1` | wald | 0.354 | 0.948 | 0.938 | ok |
| SeqOneByOne:iBCRD@0.2 | 50 | power80 | `~1` | wald | 0.552 | 0.964 | 0.9 | ok |
| SeqOneByOne:iBCRD@0.2 | 200 | power80 | `~1` | wald | 0.538 | 0.958 | 0.938 | ok |
| SeqOneByOne:KK14 | 50 | power20 | `~.` | wald | 0.106 | 0.976 | 0.9 | ok |
| SeqOneByOne:KK14 | 200 | power20 | `~.` | wald | 0.178 | 0.956 | 0.938 | ok |
| SeqOneByOne:KK14 | 50 | power50 | `~.` | wald | 0.312 | 0.964 | 0.9 | ok |
| SeqOneByOne:KK14 | 200 | power50 | `~.` | wald | 0.478 | 0.958 | 0.938 | ok |
| SeqOneByOne:KK14 | 50 | power80 | `~.` | wald | 0.554 | 0.962 | 0.9 | ok |
| SeqOneByOne:KK14 | 200 | power80 | `~.` | wald | 0.738 | 0.962 | 0.938 | ok |
| SeqOneByOne:KK14 | 50 | power20 | `~1` | wald | 0.132 | 0.962 | 0.9 | ok |
| SeqOneByOne:KK14 | 200 | power20 | `~1` | wald | 0.164 | 0.948 | 0.938 | ok |
| SeqOneByOne:KK14 | 50 | power50 | `~1` | wald | 0.346 | 0.956 | 0.9 | ok |
| SeqOneByOne:KK14 | 200 | power50 | `~1` | wald | 0.466 | 0.95 | 0.938 | ok |
| SeqOneByOne:KK14 | 50 | power80 | `~1` | wald | 0.558 | 0.96 | 0.9 | ok |
| SeqOneByOne:KK14 | 200 | power80 | `~1` | wald | 0.728 | 0.966 | 0.938 | ok |
| SeqOneByOne:KK21 | 50 | power20 | `~.` | wald | 0.12 | 0.962 | 0.9 | ok |
| SeqOneByOne:KK21 | 200 | power20 | `~.` | wald | 0.192 | 0.944 | 0.938 | ok |
| SeqOneByOne:KK21 | 50 | power50 | `~.` | wald | 0.312 | 0.962 | 0.9 | ok |
| SeqOneByOne:KK21 | 200 | power50 | `~.` | wald | 0.458 | 0.942 | 0.938 | ok |
| SeqOneByOne:KK21 | 50 | power80 | `~.` | wald | 0.572 | 0.96 | 0.9 | ok |
| SeqOneByOne:KK21 | 200 | power80 | `~.` | wald | 0.76 | 0.93 | 0.938 | ok |
| SeqOneByOne:KK21 | 50 | power20 | `~1` | wald | 0.104 | 0.964 | 0.9 | ok |
| SeqOneByOne:KK21 | 200 | power20 | `~1` | wald | 0.204 | 0.942 | 0.938 | ok |
| SeqOneByOne:KK21 | 50 | power50 | `~1` | wald | 0.338 | 0.958 | 0.9 | ok |
| SeqOneByOne:KK21 | 200 | power50 | `~1` | wald | 0.446 | 0.938 | 0.938 | ok |
| SeqOneByOne:KK21 | 50 | power80 | `~1` | wald | 0.57 | 0.958 | 0.9 | ok |
| SeqOneByOne:KK21 | 200 | power80 | `~1` | wald | 0.734 | 0.934 | 0.938 | ok |
| SeqOneByOne:KK21stepwise | 50 | power20 | `~.` | wald | 0.106 | 0.968 | 0.9 | ok |
| SeqOneByOne:KK21stepwise | 200 | power20 | `~.` | wald | 0.192 | 0.938 | 0.938 | ok |
| SeqOneByOne:KK21stepwise | 50 | power50 | `~.` | wald | 0.34 | 0.968 | 0.9 | ok |
| SeqOneByOne:KK21stepwise | 200 | power50 | `~.` | wald | 0.446 | 0.946 | 0.938 | ok |
| SeqOneByOne:KK21stepwise | 50 | power80 | `~.` | wald | 0.562 | 0.954 | 0.9 | ok |
| SeqOneByOne:KK21stepwise | 200 | power80 | `~.` | wald | 0.744 | 0.94 | 0.938 | ok |
| SeqOneByOne:KK21stepwise | 50 | power20 | `~1` | wald | 0.124 | 0.966 | 0.9 | ok |
| SeqOneByOne:KK21stepwise | 200 | power20 | `~1` | wald | 0.192 | 0.934 | 0.938 | ok |
| SeqOneByOne:KK21stepwise | 50 | power50 | `~1` | wald | 0.346 | 0.958 | 0.9 | ok |
| SeqOneByOne:KK21stepwise | 200 | power50 | `~1` | wald | 0.454 | 0.93 | 0.938 | ok |
| SeqOneByOne:KK21stepwise | 50 | power80 | `~1` | wald | 0.588 | 0.96 | 0.9 | ok |
| SeqOneByOne:KK21stepwise | 200 | power80 | `~1` | wald | 0.744 | 0.94 | 0.938 | ok |
| SeqOneByOne:PocockSimon | 50 | power20 | `~.` | wald | 0.162 | 0.958 | 0.9 | ok |
| SeqOneByOne:PocockSimon | 200 | power20 | `~.` | wald | 0.2 | 0.946 | 0.938 | ok |
| SeqOneByOne:PocockSimon | 50 | power50 | `~.` | wald | 0.402 | 0.968 | 0.9 | ok |
| SeqOneByOne:PocockSimon | 200 | power50 | `~.` | wald | 0.468 | 0.946 | 0.938 | ok |
| SeqOneByOne:PocockSimon | 50 | power80 | `~.` | wald | 0.644 | 0.97 | 0.9 | ok |
| SeqOneByOne:PocockSimon | 200 | power80 | `~.` | wald | 0.756 | 0.948 | 0.938 | ok |
| SeqOneByOne:PocockSimon | 50 | power20 | `~1` | wald | 0.138 | 0.962 | 0.9 | ok |
| SeqOneByOne:PocockSimon | 200 | power20 | `~1` | wald | 0.164 | 0.95 | 0.938 | ok |
| SeqOneByOne:PocockSimon | 50 | power50 | `~1` | wald | 0.34 | 0.97 | 0.9 | ok |
| SeqOneByOne:PocockSimon | 200 | power50 | `~1` | wald | 0.386 | 0.952 | 0.938 | ok |
| SeqOneByOne:PocockSimon | 50 | power80 | `~1` | wald | 0.604 | 0.962 | 0.9 | ok |
| SeqOneByOne:PocockSimon | 200 | power80 | `~1` | wald | 0.684 | 0.956 | 0.938 | ok |
| SeqOneByOne:RandomBlockSize | 50 | power20 | `~.` | wald | 0.17 | 0.956 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize | 200 | power20 | `~.` | wald | 0.174 | 0.942 | 0.938 | ok |
| SeqOneByOne:RandomBlockSize | 50 | power50 | `~.` | wald | 0.364 | 0.968 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize | 200 | power50 | `~.` | wald | 0.458 | 0.952 | 0.938 | ok |
| SeqOneByOne:RandomBlockSize | 50 | power80 | `~.` | wald | 0.616 | 0.958 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize | 200 | power80 | `~.` | wald | 0.738 | 0.946 | 0.938 | ok |
| SeqOneByOne:RandomBlockSize | 50 | power20 | `~1` | wald | 0.152 | 0.966 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize | 200 | power20 | `~1` | wald | 0.164 | 0.956 | 0.938 | ok |
| SeqOneByOne:RandomBlockSize | 50 | power50 | `~1` | wald | 0.342 | 0.964 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize | 200 | power50 | `~1` | wald | 0.396 | 0.944 | 0.938 | ok |
| SeqOneByOne:RandomBlockSize | 50 | power80 | `~1` | wald | 0.574 | 0.958 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize | 200 | power80 | `~1` | wald | 0.706 | 0.956 | 0.938 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | power20 | `~.` | wald | 0.17 | 0.954 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | power20 | `~.` | wald | 0.156 | 0.97 | 0.938 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | power50 | `~.` | wald | 0.352 | 0.968 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | power50 | `~.` | wald | 0.362 | 0.944 | 0.938 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | power80 | `~.` | wald | 0.52 | 0.966 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | power80 | `~.` | wald | 0.648 | 0.952 | 0.938 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | power20 | `~1` | wald | 0.208 | 0.942 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | power20 | `~1` | wald | 0.15 | 0.97 | 0.938 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | power50 | `~1` | wald | 0.408 | 0.948 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | power50 | `~1` | wald | 0.338 | 0.95 | 0.938 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | power80 | `~1` | wald | 0.57 | 0.974 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | power80 | `~1` | wald | 0.59 | 0.966 | 0.938 | ok |
| SeqOneByOne:SPBR | 50 | power20 | `~.` | wald | 0.148 | 0.96 | 0.9 | ok |
| SeqOneByOne:SPBR | 200 | power20 | `~.` | wald | 0.14 | 0.946 | 0.938 | ok |
| SeqOneByOne:SPBR | 50 | power50 | `~.` | wald | 0.372 | 0.954 | 0.9 | ok |
| SeqOneByOne:SPBR | 200 | power50 | `~.` | wald | 0.43 | 0.944 | 0.938 | ok |
| SeqOneByOne:SPBR | 50 | power80 | `~.` | wald | 0.612 | 0.94 | 0.9 | ok |
| SeqOneByOne:SPBR | 200 | power80 | `~.` | wald | 0.748 | 0.952 | 0.938 | ok |
| SeqOneByOne:SPBR | 50 | power20 | `~1` | wald | 0.13 | 0.966 | 0.9 | ok |
| SeqOneByOne:SPBR | 200 | power20 | `~1` | wald | 0.118 | 0.956 | 0.938 | ok |
| SeqOneByOne:SPBR | 50 | power50 | `~1` | wald | 0.32 | 0.964 | 0.9 | ok |
| SeqOneByOne:SPBR | 200 | power50 | `~1` | wald | 0.39 | 0.958 | 0.938 | ok |
| SeqOneByOne:SPBR | 50 | power80 | `~1` | wald | 0.6 | 0.966 | 0.9 | ok |
| SeqOneByOne:SPBR | 200 | power80 | `~1` | wald | 0.682 | 0.954 | 0.938 | ok |
| SeqOneByOne:SPBR@0.2 | 50 | power20 | `~.` | wald | 0.18 | 0.956 | 0.9 | ok |
| SeqOneByOne:SPBR@0.2 | 200 | power20 | `~.` | wald | 0.164 | 0.962 | 0.938 | ok |
| SeqOneByOne:SPBR@0.2 | 50 | power50 | `~.` | wald | 0.322 | 0.968 | 0.9 | ok |
| SeqOneByOne:SPBR@0.2 | 200 | power50 | `~.` | wald | 0.33 | 0.952 | 0.938 | ok |
| SeqOneByOne:SPBR@0.2 | 50 | power80 | `~.` | wald | 0.522 | 0.966 | 0.9 | ok |
| SeqOneByOne:SPBR@0.2 | 200 | power80 | `~.` | wald | 0.574 | 0.956 | 0.938 | ok |
| SeqOneByOne:SPBR@0.2 | 50 | power20 | `~1` | wald | 0.188 | 0.962 | 0.9 | ok |
| SeqOneByOne:SPBR@0.2 | 200 | power20 | `~1` | wald | 0.182 | 0.96 | 0.938 | ok |
| SeqOneByOne:SPBR@0.2 | 50 | power50 | `~1` | wald | 0.364 | 0.974 | 0.9 | ok |
| SeqOneByOne:SPBR@0.2 | 200 | power50 | `~1` | wald | 0.34 | 0.966 | 0.938 | ok |
| SeqOneByOne:SPBR@0.2 | 50 | power80 | `~1` | wald | 0.574 | 0.972 | 0.9 | ok |
| SeqOneByOne:SPBR@0.2 | 200 | power80 | `~1` | wald | 0.554 | 0.958 | 0.938 | ok |
| SeqOneByOne:Urn | 50 | power20 | `~.` | wald | 0.114 | 0.966 | 0.9 | ok |
| SeqOneByOne:Urn | 200 | power20 | `~.` | wald | 0.194 | 0.956 | 0.938 | ok |
| SeqOneByOne:Urn | 50 | power50 | `~.` | wald | 0.342 | 0.96 | 0.9 | ok |
| SeqOneByOne:Urn | 200 | power50 | `~.` | wald | 0.49 | 0.968 | 0.938 | ok |
| SeqOneByOne:Urn | 50 | power80 | `~.` | wald | 0.62 | 0.964 | 0.9 | ok |
| SeqOneByOne:Urn | 200 | power80 | `~.` | wald | 0.754 | 0.952 | 0.938 | ok |
| SeqOneByOne:Urn | 50 | power20 | `~1` | wald | 0.114 | 0.944 | 0.9 | ok |
| SeqOneByOne:Urn | 200 | power20 | `~1` | wald | 0.176 | 0.948 | 0.938 | ok |
| SeqOneByOne:Urn | 50 | power50 | `~1` | wald | 0.306 | 0.94 | 0.9 | ok |
| SeqOneByOne:Urn | 200 | power50 | `~1` | wald | 0.426 | 0.956 | 0.938 | ok |
| SeqOneByOne:Urn | 50 | power80 | `~1` | wald | 0.588 | 0.954 | 0.9 | ok |
| SeqOneByOne:Urn | 200 | power80 | `~1` | wald | 0.698 | 0.948 | 0.938 | ok |

Fit warnings: 1 cell(s) where a model-changing warning occurs in more than the summary's share of rows (see [Fit warnings](warnings.md)).

| design | n | effect | formula | procedure | model-changing (rows / replicates) |
|---|---|---|---|---|---|
| real:indo_rct:DesignFixedBernoulli | 602 | real_null | `~.` | wald | covariate_dropped (500/500); boundary (500/500) |

[← Campaign 2026-12-16-07f89a8a summary](README.md)
