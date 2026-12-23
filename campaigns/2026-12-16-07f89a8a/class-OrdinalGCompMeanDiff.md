[← Campaign 2026-12-16-07f89a8a summary](README.md)

# Class OrdinalGCompMeanDiff

Part of the [Classes index](classes.md). Response type: ordinal. Status: null effect complete, power effects complete. Verdict: **pass**.

<picture><source media="(prefers-color-scheme: dark)" srcset="figures/class-OrdinalGCompMeanDiff-dark.png"><img alt="OrdinalGCompMeanDiff convergence of the error with n" src="figures/class-OrdinalGCompMeanDiff.png"></picture>

Convergence verdicts (worst over designs, formulas and effects; provisional until the class is complete):

| procedure | metric | verdict |
|---|---|---|
| estimator | bias | faster |
| wald | coverage | slower |
| estimator | mse | slower |
| wald | se_ratio | slower |
| rand | size | not applicable |
| wald | size | slower |

Null effect: 384 cells (0 failing). Size, coverage and bias / SD against the level each is held to.

| design | n | formula | procedure | size | coverage | bias / SD | size level | coverage level | verdict |
|---|---|---|---|---|---|---|---|---|---|
| Fixed:Bernoulli | 50 | `~.` | rand | 0.046 |  | -0.0077 | 0.05 | 0.95 | ok |
| Fixed:Bernoulli | 200 | `~.` | rand | 0.049 |  | 0.015 | 0.05 | 0.95 | ok |
| Fixed:Bernoulli | 1000 | `~.` | rand | 0.046 |  | -0.036 | 0.05 | 0.95 | ok |
| Fixed:Bernoulli | 50 | `~.` | wald | 0.045 | 0.955 | -0.0077 | 0.1 | 0.9 | ok |
| Fixed:Bernoulli | 200 | `~.` | wald | 0.054 | 0.946 | 0.015 | 0.0625 | 0.938 | ok |
| Fixed:Bernoulli | 1000 | `~.` | wald | 0.05 | 0.95 | -0.036 | 0.0525 | 0.948 | ok |
| Fixed:Bernoulli | 50 | `~1` | rand | 0.038 |  | -0.016 | 0.05 | 0.95 | ok |
| Fixed:Bernoulli | 200 | `~1` | rand | 0.049 |  | 0.033 | 0.05 | 0.95 | ok |
| Fixed:Bernoulli | 1000 | `~1` | rand | 0.049 |  | -0.061 | 0.05 | 0.95 | ok |
| Fixed:Bernoulli | 50 | `~1` | wald | 0.044 | 0.956 | -0.016 | 0.1 | 0.9 | ok |
| Fixed:Bernoulli | 200 | `~1` | wald | 0.05 | 0.95 | 0.033 | 0.0625 | 0.938 | ok |
| Fixed:Bernoulli | 1000 | `~1` | wald | 0.054 | 0.946 | -0.061 | 0.0525 | 0.948 | ok |
| Fixed:Bernoulli@0.2 | 50 | `~.` | rand | 0.039 |  | -0.013 | 0.05 | 0.95 | ok |
| Fixed:Bernoulli@0.2 | 200 | `~.` | rand | 0.046 |  | 0.018 | 0.05 | 0.95 | ok |
| Fixed:Bernoulli@0.2 | 1000 | `~.` | rand | 0.048 |  | 0.019 | 0.05 | 0.95 | ok |
| Fixed:Bernoulli@0.2 | 50 | `~.` | wald | 0.077 | 0.923 | -0.013 | 0.1 | 0.9 | ok |
| Fixed:Bernoulli@0.2 | 200 | `~.` | wald | 0.048 | 0.952 | 0.018 | 0.1 | 0.9 | ok |
| Fixed:Bernoulli@0.2 | 1000 | `~.` | wald | 0.053 | 0.947 | 0.019 | 0.0625 | 0.938 | ok |
| Fixed:Bernoulli@0.2 | 50 | `~1` | rand | 0.04 |  | -0.018 | 0.05 | 0.95 | ok |
| Fixed:Bernoulli@0.2 | 200 | `~1` | rand | 0.056 |  | 0.0096 | 0.05 | 0.95 | ok |
| Fixed:Bernoulli@0.2 | 1000 | `~1` | rand | 0.05 |  | 0.018 | 0.05 | 0.95 | ok |
| Fixed:Bernoulli@0.2 | 50 | `~1` | wald | 0.081 | 0.919 | -0.018 | 0.1 | 0.9 | ok |
| Fixed:Bernoulli@0.2 | 200 | `~1` | wald | 0.063 | 0.937 | 0.0096 | 0.1 | 0.9 | ok |
| Fixed:Bernoulli@0.2 | 1000 | `~1` | wald | 0.054 | 0.946 | 0.018 | 0.0625 | 0.938 | ok |
| Fixed:BinaryMatch | 50 | `~.` | rand | 0.068 |  | 0.0048 | 0.05 | 0.95 | ok |
| Fixed:BinaryMatch | 200 | `~.` | rand | 0.05 |  | 0.032 | 0.05 | 0.95 | ok |
| Fixed:BinaryMatch | 1000 | `~.` | rand | 0.06 |  | 0.0057 | 0.05 | 0.95 | ok |
| Fixed:BinaryMatch | 50 | `~.` | wald | 0.04 | 0.96 | 0.0048 | 0.1 | 0.9 | ok |
| Fixed:BinaryMatch | 200 | `~.` | wald | 0.048 | 0.952 | 0.032 | 0.0625 | 0.938 | ok |
| Fixed:BinaryMatch | 1000 | `~.` | wald | 0.059 | 0.941 | 0.0057 | 0.0525 | 0.948 | ok |
| Fixed:BinaryMatch | 50 | `~1` | rand | 0.061 |  | -0.0015 | 0.05 | 0.95 | ok |
| Fixed:BinaryMatch | 200 | `~1` | rand | 0.053 |  | 0.027 | 0.05 | 0.95 | ok |
| Fixed:BinaryMatch | 1000 | `~1` | rand | 0.062 |  | 0.00062 | 0.05 | 0.95 | ok |
| Fixed:BinaryMatch | 50 | `~1` | wald | 0.058 | 0.942 | -0.0015 | 0.1 | 0.9 | ok |
| Fixed:BinaryMatch | 200 | `~1` | wald | 0.048 | 0.952 | 0.027 | 0.0625 | 0.938 | ok |
| Fixed:BinaryMatch | 1000 | `~1` | wald | 0.064 | 0.936 | 0.00062 | 0.0525 | 0.948 | ok |
| Fixed:Blocking | 50 | `~.` | rand | 0.054 |  | -0.016 | 0.05 | 0.95 | ok |
| Fixed:Blocking | 200 | `~.` | rand | 0.053 |  | -0.0013 | 0.05 | 0.95 | ok |
| Fixed:Blocking | 1000 | `~.` | rand | 0.047 |  | -0.037 | 0.05 | 0.95 | ok |
| Fixed:Blocking | 50 | `~.` | wald | 0.049 | 0.951 | -0.016 | 0.1 | 0.9 | ok |
| Fixed:Blocking | 200 | `~.` | wald | 0.051 | 0.949 | -0.0013 | 0.0625 | 0.938 | ok |
| Fixed:Blocking | 1000 | `~.` | wald | 0.052 | 0.948 | -0.037 | 0.0525 | 0.948 | ok |
| Fixed:Blocking | 50 | `~1` | rand | 0.05 |  | -0.014 | 0.05 | 0.95 | ok |
| Fixed:Blocking | 200 | `~1` | rand | 0.047 |  | 0.016 | 0.05 | 0.95 | ok |
| Fixed:Blocking | 1000 | `~1` | rand | 0.037 |  | -0.046 | 0.05 | 0.95 | ok |
| Fixed:Blocking | 50 | `~1` | wald | 0.057 | 0.943 | -0.014 | 0.1 | 0.9 | ok |
| Fixed:Blocking | 200 | `~1` | wald | 0.043 | 0.957 | 0.016 | 0.0625 | 0.938 | ok |
| Fixed:Blocking | 1000 | `~1` | wald | 0.037 | 0.963 | -0.046 | 0.0525 | 0.948 | ok |
| Fixed:Blocking@0.2 | 50 | `~.` | rand | 0.041 |  | -0.028 | 0.05 | 0.95 | ok |
| Fixed:Blocking@0.2 | 200 | `~.` | rand | 0.051 |  | -0.072 | 0.05 | 0.95 | ok |
| Fixed:Blocking@0.2 | 1000 | `~.` | rand | 0.052 |  | 0.0044 | 0.05 | 0.95 | ok |
| Fixed:Blocking@0.2 | 50 | `~.` | wald | 0.072 | 0.928 | -0.028 | 0.1 | 0.9 | ok |
| Fixed:Blocking@0.2 | 200 | `~.` | wald | 0.054 | 0.946 | -0.072 | 0.1 | 0.9 | ok |
| Fixed:Blocking@0.2 | 1000 | `~.` | wald | 0.059 | 0.941 | 0.0044 | 0.0625 | 0.938 | ok |
| Fixed:Blocking@0.2 | 50 | `~1` | rand | 0.041 |  | -0.022 | 0.05 | 0.95 | ok |
| Fixed:Blocking@0.2 | 200 | `~1` | rand | 0.051 |  | -0.068 | 0.05 | 0.95 | ok |
| Fixed:Blocking@0.2 | 1000 | `~1` | rand | 0.053 |  | -0.023 | 0.05 | 0.95 | ok |
| Fixed:Blocking@0.2 | 50 | `~1` | wald | 0.059 | 0.941 | -0.022 | 0.1 | 0.9 | ok |
| Fixed:Blocking@0.2 | 200 | `~1` | wald | 0.051 | 0.949 | -0.068 | 0.1 | 0.9 | ok |
| Fixed:Blocking@0.2 | 1000 | `~1` | wald | 0.049 | 0.951 | -0.023 | 0.0625 | 0.938 | ok |
| Fixed:Greedy | 50 | `~.` | rand | 0.048 |  | -0.0032 | 0.05 | 0.95 | ok |
| Fixed:Greedy | 200 | `~.` | rand | 0.045 |  | -0.036 | 0.05 | 0.95 | ok |
| Fixed:Greedy | 1000 | `~.` | rand | 0.055 |  | -0.018 | 0.05 | 0.95 | ok |
| Fixed:Greedy | 50 | `~.` | wald | 0.043 | 0.957 | -0.0032 | 0.1 | 0.9 | ok |
| Fixed:Greedy | 200 | `~.` | wald | 0.049 | 0.951 | -0.036 | 0.0625 | 0.938 | ok |
| Fixed:Greedy | 1000 | `~.` | wald | 0.054 | 0.946 | -0.018 | 0.0525 | 0.948 | ok |
| Fixed:Greedy | 50 | `~1` | rand | 0.052 |  | -0.000031 | 0.05 | 0.95 | ok |
| Fixed:Greedy | 200 | `~1` | rand | 0.049 |  | -0.048 | 0.05 | 0.95 | ok |
| Fixed:Greedy | 1000 | `~1` | rand | 0.05 |  | -0.029 | 0.05 | 0.95 | ok |
| Fixed:Greedy | 50 | `~1` | wald | 0.034 | 0.966 | -0.000031 | 0.1 | 0.9 | ok |
| Fixed:Greedy | 200 | `~1` | wald | 0.029 | 0.971 | -0.048 | 0.0625 | 0.938 | ok |
| Fixed:Greedy | 1000 | `~1` | wald | 0.029 | 0.971 | -0.029 | 0.0525 | 0.948 | ok |
| Fixed:Greedy@0.2 | 50 | `~.` | rand | 0.041 |  | -0.011 | 0.05 | 0.95 | ok |
| Fixed:Greedy@0.2 | 200 | `~.` | rand | 0.049 |  | 0.0051 | 0.05 | 0.95 | ok |
| Fixed:Greedy@0.2 | 1000 | `~.` | rand | 0.05 |  | -0.022 | 0.05 | 0.95 | ok |
| Fixed:Greedy@0.2 | 50 | `~.` | wald | 0.061 | 0.939 | -0.011 | 0.1 | 0.9 | ok |
| Fixed:Greedy@0.2 | 200 | `~.` | wald | 0.053 | 0.947 | 0.0051 | 0.1 | 0.9 | ok |
| Fixed:Greedy@0.2 | 1000 | `~.` | wald | 0.054 | 0.946 | -0.022 | 0.0625 | 0.938 | ok |
| Fixed:Greedy@0.2 | 50 | `~1` | rand | 0.036 |  | -0.017 | 0.05 | 0.95 | ok |
| Fixed:Greedy@0.2 | 200 | `~1` | rand | 0.044 |  | -0.00041 | 0.05 | 0.95 | ok |
| Fixed:Greedy@0.2 | 1000 | `~1` | rand | 0.044 |  | -0.029 | 0.05 | 0.95 | ok |
| Fixed:Greedy@0.2 | 50 | `~1` | wald | 0.038 | 0.962 | -0.017 | 0.1 | 0.9 | ok |
| Fixed:Greedy@0.2 | 200 | `~1` | wald | 0.03 | 0.97 | -0.00041 | 0.1 | 0.9 | ok |
| Fixed:Greedy@0.2 | 1000 | `~1` | wald | 0.026 | 0.974 | -0.029 | 0.0625 | 0.938 | ok |
| Fixed:GreedyDOptimal | 50 | `~.` | rand | 0.048 |  | -0.0032 | 0.05 | 0.95 | ok |
| Fixed:GreedyDOptimal | 200 | `~.` | rand | 0.045 |  | -0.036 | 0.05 | 0.95 | ok |
| Fixed:GreedyDOptimal | 1000 | `~.` | rand | 0.052 |  | -0.015 | 0.05 | 0.95 | ok |
| Fixed:GreedyDOptimal | 50 | `~.` | wald | 0.043 | 0.957 | -0.0032 | 0.1 | 0.9 | ok |
| Fixed:GreedyDOptimal | 200 | `~.` | wald | 0.049 | 0.951 | -0.036 | 0.0625 | 0.938 | ok |
| Fixed:GreedyDOptimal | 1000 | `~.` | wald | 0.053 | 0.947 | -0.015 | 0.0525 | 0.948 | ok |
| Fixed:GreedyDOptimal | 50 | `~1` | rand | 0.052 |  | -0.000031 | 0.05 | 0.95 | ok |
| Fixed:GreedyDOptimal | 200 | `~1` | rand | 0.049 |  | -0.047 | 0.05 | 0.95 | ok |
| Fixed:GreedyDOptimal | 1000 | `~1` | rand | 0.052 |  | -0.027 | 0.05 | 0.95 | ok |
| Fixed:GreedyDOptimal | 50 | `~1` | wald | 0.034 | 0.966 | -0.000031 | 0.1 | 0.9 | ok |
| Fixed:GreedyDOptimal | 200 | `~1` | wald | 0.029 | 0.971 | -0.047 | 0.0625 | 0.938 | ok |
| Fixed:GreedyDOptimal | 1000 | `~1` | wald | 0.032 | 0.968 | -0.027 | 0.0525 | 0.948 | ok |
| Fixed:GreedyDOptimal@0.2 | 50 | `~.` | rand | 0.041 |  | -0.011 | 0.05 | 0.95 | ok |
| Fixed:GreedyDOptimal@0.2 | 200 | `~.` | rand | 0.049 |  | 0.0053 | 0.05 | 0.95 | ok |
| Fixed:GreedyDOptimal@0.2 | 1000 | `~.` | rand | 0.043 |  | -0.012 | 0.05 | 0.95 | ok |
| Fixed:GreedyDOptimal@0.2 | 50 | `~.` | wald | 0.061 | 0.939 | -0.011 | 0.1 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 200 | `~.` | wald | 0.053 | 0.947 | 0.0053 | 0.1 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 1000 | `~.` | wald | 0.05 | 0.95 | -0.012 | 0.0625 | 0.938 | ok |
| Fixed:GreedyDOptimal@0.2 | 50 | `~1` | rand | 0.036 |  | -0.017 | 0.05 | 0.95 | ok |
| Fixed:GreedyDOptimal@0.2 | 200 | `~1` | rand | 0.044 |  | -0.00027 | 0.05 | 0.95 | ok |
| Fixed:GreedyDOptimal@0.2 | 1000 | `~1` | rand | 0.04 |  | -0.02 | 0.05 | 0.95 | ok |
| Fixed:GreedyDOptimal@0.2 | 50 | `~1` | wald | 0.038 | 0.962 | -0.017 | 0.1 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 200 | `~1` | wald | 0.03 | 0.97 | -0.00027 | 0.1 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 1000 | `~1` | wald | 0.021 | 0.979 | -0.02 | 0.0625 | 0.938 | ok |
| Fixed:iBCRD | 50 | `~.` | rand | 0.038 |  | 0.028 | 0.05 | 0.95 | ok |
| Fixed:iBCRD | 200 | `~.` | rand | 0.044 |  | -0.008 | 0.05 | 0.95 | ok |
| Fixed:iBCRD | 1000 | `~.` | rand | 0.06 |  | 0.017 | 0.05 | 0.95 | ok |
| Fixed:iBCRD | 50 | `~.` | wald | 0.04 | 0.96 | 0.028 | 0.1 | 0.9 | ok |
| Fixed:iBCRD | 200 | `~.` | wald | 0.044 | 0.956 | -0.008 | 0.0625 | 0.938 | ok |
| Fixed:iBCRD | 1000 | `~.` | wald | 0.059 | 0.941 | 0.017 | 0.0525 | 0.948 | ok |
| Fixed:iBCRD | 50 | `~1` | rand | 0.04 |  | 0.039 | 0.05 | 0.95 | ok |
| Fixed:iBCRD | 200 | `~1` | rand | 0.039 |  | -0.012 | 0.05 | 0.95 | ok |
| Fixed:iBCRD | 1000 | `~1` | rand | 0.051 |  | 0.0013 | 0.05 | 0.95 | ok |
| Fixed:iBCRD | 50 | `~1` | wald | 0.043 | 0.957 | 0.039 | 0.1 | 0.9 | ok |
| Fixed:iBCRD | 200 | `~1` | wald | 0.041 | 0.959 | -0.012 | 0.0625 | 0.938 | ok |
| Fixed:iBCRD | 1000 | `~1` | wald | 0.047 | 0.953 | 0.0013 | 0.0525 | 0.948 | ok |
| Fixed:iBCRD@0.2 | 50 | `~.` | rand | 0.042 |  | 0.036 | 0.05 | 0.95 | ok |
| Fixed:iBCRD@0.2 | 200 | `~.` | rand | 0.045 |  | -0.029 | 0.05 | 0.95 | ok |
| Fixed:iBCRD@0.2 | 1000 | `~.` | rand | 0.059 |  | -0.031 | 0.05 | 0.95 | ok |
| Fixed:iBCRD@0.2 | 50 | `~.` | wald | 0.061 | 0.939 | 0.036 | 0.1 | 0.9 | ok |
| Fixed:iBCRD@0.2 | 200 | `~.` | wald | 0.052 | 0.948 | -0.029 | 0.1 | 0.9 | ok |
| Fixed:iBCRD@0.2 | 1000 | `~.` | wald | 0.057 | 0.943 | -0.031 | 0.0625 | 0.938 | ok |
| Fixed:iBCRD@0.2 | 50 | `~1` | rand | 0.033 |  | 0.022 | 0.05 | 0.95 | ok |
| Fixed:iBCRD@0.2 | 200 | `~1` | rand | 0.04 |  | -0.025 | 0.05 | 0.95 | ok |
| Fixed:iBCRD@0.2 | 1000 | `~1` | rand | 0.049 |  | -0.043 | 0.05 | 0.95 | ok |
| Fixed:iBCRD@0.2 | 50 | `~1` | wald | 0.063 | 0.937 | 0.022 | 0.1 | 0.9 | ok |
| Fixed:iBCRD@0.2 | 200 | `~1` | wald | 0.043 | 0.957 | -0.025 | 0.1 | 0.9 | ok |
| Fixed:iBCRD@0.2 | 1000 | `~1` | wald | 0.053 | 0.947 | -0.043 | 0.0625 | 0.938 | ok |
| Fixed:MatchingGreedyPairSwitching | 50 | `~.` | rand | 0.055 |  | 0.026 | 0.05 | 0.95 | ok |
| Fixed:MatchingGreedyPairSwitching | 200 | `~.` | rand | 0.045 |  | 0.027 | 0.05 | 0.95 | ok |
| Fixed:MatchingGreedyPairSwitching | 1000 | `~.` | rand | 0.05 |  | -0.047 | 0.05 | 0.95 | ok |
| Fixed:MatchingGreedyPairSwitching | 50 | `~.` | wald | 0.048 | 0.952 | 0.026 | 0.1 | 0.9 | ok |
| Fixed:MatchingGreedyPairSwitching | 200 | `~.` | wald | 0.05 | 0.95 | 0.027 | 0.0625 | 0.938 | ok |
| Fixed:MatchingGreedyPairSwitching | 1000 | `~.` | wald | 0.053 | 0.947 | -0.047 | 0.0525 | 0.948 | ok |
| Fixed:MatchingGreedyPairSwitching | 50 | `~1` | rand | 0.05 |  | 0.023 | 0.05 | 0.95 | ok |
| Fixed:MatchingGreedyPairSwitching | 200 | `~1` | rand | 0.048 |  | 0.032 | 0.05 | 0.95 | ok |
| Fixed:MatchingGreedyPairSwitching | 1000 | `~1` | rand | 0.05 |  | -0.039 | 0.05 | 0.95 | ok |
| Fixed:MatchingGreedyPairSwitching | 50 | `~1` | wald | 0.029 | 0.971 | 0.023 | 0.1 | 0.9 | ok |
| Fixed:MatchingGreedyPairSwitching | 200 | `~1` | wald | 0.032 | 0.968 | 0.032 | 0.0625 | 0.938 | ok |
| Fixed:MatchingGreedyPairSwitching | 1000 | `~1` | wald | 0.025 | 0.975 | -0.039 | 0.0525 | 0.948 | ok |
| Fixed:Optimal | 50 | `~.` | wald | 0.04 | 0.96 | -0.02 | 0.1 | 0.9 | ok |
| Fixed:Optimal | 200 | `~.` | wald | 0.046 | 0.954 | -0.014 | 0.0625 | 0.938 | ok |
| Fixed:Optimal | 1000 | `~.` | wald | 0.039 | 0.961 | -0.0047 | 0.0525 | 0.948 | ok |
| Fixed:Optimal | 50 | `~1` | wald | 0.021 | 0.979 | -0.029 | 0.1 | 0.9 | ok |
| Fixed:Optimal | 200 | `~1` | wald | 0.033 | 0.967 | -0.016 | 0.0625 | 0.938 | ok |
| Fixed:Optimal | 1000 | `~1` | wald | 0.022 | 0.978 | -0.0049 | 0.0525 | 0.948 | ok |
| Fixed:Optimal@0.2 | 50 | `~.` | wald | 0.06 | 0.94 | 0.03 | 0.1 | 0.9 | ok |
| Fixed:Optimal@0.2 | 200 | `~.` | wald | 0.049 | 0.951 | 0.028 | 0.1 | 0.9 | ok |
| Fixed:Optimal@0.2 | 1000 | `~.` | wald | 0.048 | 0.952 | 0.0095 | 0.0625 | 0.938 | ok |
| Fixed:Optimal@0.2 | 50 | `~1` | wald | 0.043 | 0.957 | 0.037 | 0.1 | 0.9 | ok |
| Fixed:Optimal@0.2 | 200 | `~1` | wald | 0.03 | 0.97 | 0.04 | 0.1 | 0.9 | ok |
| Fixed:Optimal@0.2 | 1000 | `~1` | wald | 0.024 | 0.976 | 0.0096 | 0.0625 | 0.938 | ok |
| Fixed:OptimalBlocks | 50 | `~.` | rand | 0.045 |  | -0.032 | 0.05 | 0.95 | ok |
| Fixed:OptimalBlocks | 200 | `~.` | rand | 0.046 |  | -0.027 | 0.05 | 0.95 | ok |
| Fixed:OptimalBlocks | 1000 | `~.` | rand | 0.049 |  | -0.025 | 0.05 | 0.95 | ok |
| Fixed:OptimalBlocks | 50 | `~.` | wald | 0.041 | 0.959 | -0.032 | 0.1 | 0.9 | ok |
| Fixed:OptimalBlocks | 200 | `~.` | wald | 0.048 | 0.952 | -0.027 | 0.0625 | 0.938 | ok |
| Fixed:OptimalBlocks | 1000 | `~.` | wald | 0.052 | 0.948 | -0.025 | 0.0525 | 0.948 | ok |
| Fixed:OptimalBlocks | 50 | `~1` | rand | 0.039 |  | -0.019 | 0.05 | 0.95 | ok |
| Fixed:OptimalBlocks | 200 | `~1` | rand | 0.044 |  | -0.022 | 0.05 | 0.95 | ok |
| Fixed:OptimalBlocks | 1000 | `~1` | rand | 0.048 |  | -0.011 | 0.05 | 0.95 | ok |
| Fixed:OptimalBlocks | 50 | `~1` | wald | 0.035 | 0.965 | -0.019 | 0.1 | 0.9 | ok |
| Fixed:OptimalBlocks | 200 | `~1` | wald | 0.037 | 0.963 | -0.022 | 0.0625 | 0.938 | ok |
| Fixed:OptimalBlocks | 1000 | `~1` | wald | 0.03 | 0.97 | -0.011 | 0.0525 | 0.948 | ok |
| Fixed:OptimalBlocks@0.2 | 50 | `~.` | rand | 0.026 |  | 0.039 | 0.05 | 0.95 | ok |
| Fixed:OptimalBlocks@0.2 | 200 | `~.` | rand | 0.047 |  | -0.0039 | 0.05 | 0.95 | ok |
| Fixed:OptimalBlocks@0.2 | 1000 | `~.` | rand | 0.048 |  | -0.075 | 0.05 | 0.95 | ok |
| Fixed:OptimalBlocks@0.2 | 50 | `~.` | wald | 0.043 | 0.957 | 0.039 | 0.1 | 0.9 | ok |
| Fixed:OptimalBlocks@0.2 | 200 | `~.` | wald | 0.052 | 0.948 | -0.0039 | 0.1 | 0.9 | ok |
| Fixed:OptimalBlocks@0.2 | 1000 | `~.` | wald | 0.052 | 0.948 | -0.075 | 0.0625 | 0.938 | ok |
| Fixed:OptimalBlocks@0.2 | 50 | `~1` | rand | 0.039 |  | 0.034 | 0.05 | 0.95 | ok |
| Fixed:OptimalBlocks@0.2 | 200 | `~1` | rand | 0.04 |  | -0.017 | 0.05 | 0.95 | ok |
| Fixed:OptimalBlocks@0.2 | 1000 | `~1` | rand | 0.042 |  | -0.066 | 0.05 | 0.95 | ok |
| Fixed:OptimalBlocks@0.2 | 50 | `~1` | wald | 0.053 | 0.947 | 0.034 | 0.1 | 0.9 | ok |
| Fixed:OptimalBlocks@0.2 | 200 | `~1` | wald | 0.037 | 0.963 | -0.017 | 0.1 | 0.9 | ok |
| Fixed:OptimalBlocks@0.2 | 1000 | `~1` | wald | 0.035 | 0.965 | -0.066 | 0.0625 | 0.938 | ok |
| Fixed:Rerandomization | 50 | `~.` | rand | 0.051 |  | 0.0085 | 0.05 | 0.95 | ok |
| Fixed:Rerandomization | 200 | `~.` | rand | 0.059 |  | 0.013 | 0.05 | 0.95 | ok |
| Fixed:Rerandomization | 1000 | `~.` | rand | 0.04 |  | 0.0074 | 0.05 | 0.95 | ok |
| Fixed:Rerandomization | 50 | `~.` | wald | 0.049 | 0.951 | 0.0085 | 0.1 | 0.9 | ok |
| Fixed:Rerandomization | 200 | `~.` | wald | 0.055 | 0.945 | 0.013 | 0.0625 | 0.938 | ok |
| Fixed:Rerandomization | 1000 | `~.` | wald | 0.046 | 0.954 | 0.0074 | 0.0525 | 0.948 | ok |
| Fixed:Rerandomization | 50 | `~1` | rand | 0.05 |  | -0.0091 | 0.05 | 0.95 | ok |
| Fixed:Rerandomization | 200 | `~1` | rand | 0.059 |  | -0.0047 | 0.05 | 0.95 | ok |
| Fixed:Rerandomization | 1000 | `~1` | rand | 0.046 |  | -0.0029 | 0.05 | 0.95 | ok |
| Fixed:Rerandomization | 50 | `~1` | wald | 0.032 | 0.968 | -0.0091 | 0.1 | 0.9 | ok |
| Fixed:Rerandomization | 200 | `~1` | wald | 0.038 | 0.962 | -0.0047 | 0.0625 | 0.938 | ok |
| Fixed:Rerandomization | 1000 | `~1` | wald | 0.04 | 0.96 | -0.0029 | 0.0525 | 0.948 | ok |
| Fixed:Rerandomization@0.2 | 50 | `~.` | rand | 0.047 |  | -0.011 | 0.05 | 0.95 | ok |
| Fixed:Rerandomization@0.2 | 200 | `~.` | rand | 0.044 |  | -0.029 | 0.05 | 0.95 | ok |
| Fixed:Rerandomization@0.2 | 1000 | `~.` | rand | 0.05 |  | -0.018 | 0.05 | 0.95 | ok |
| Fixed:Rerandomization@0.2 | 50 | `~.` | wald | 0.06 | 0.94 | -0.011 | 0.1 | 0.9 | ok |
| Fixed:Rerandomization@0.2 | 200 | `~.` | wald | 0.048 | 0.952 | -0.029 | 0.1 | 0.9 | ok |
| Fixed:Rerandomization@0.2 | 1000 | `~.` | wald | 0.052 | 0.948 | -0.018 | 0.0625 | 0.938 | ok |
| Fixed:Rerandomization@0.2 | 50 | `~1` | rand | 0.034 |  | -0.013 | 0.05 | 0.95 | ok |
| Fixed:Rerandomization@0.2 | 200 | `~1` | rand | 0.047 |  | -0.015 | 0.05 | 0.95 | ok |
| Fixed:Rerandomization@0.2 | 1000 | `~1` | rand | 0.052 |  | -0.025 | 0.05 | 0.95 | ok |
| Fixed:Rerandomization@0.2 | 50 | `~1` | wald | 0.049 | 0.951 | -0.013 | 0.1 | 0.9 | ok |
| Fixed:Rerandomization@0.2 | 200 | `~1` | wald | 0.034 | 0.966 | -0.015 | 0.1 | 0.9 | ok |
| Fixed:Rerandomization@0.2 | 1000 | `~1` | wald | 0.041 | 0.959 | -0.025 | 0.0625 | 0.938 | ok |
| SeqOneByOne:Atkinson | 50 | `~.` | rand | 0.037 |  | -0.02 | 0.05 | 0.95 | ok |
| SeqOneByOne:Atkinson | 200 | `~.` | rand | 0.036 |  | -0.072 | 0.05 | 0.95 | ok |
| SeqOneByOne:Atkinson | 1000 | `~.` | rand | 0.047 |  | -0.014 | 0.05 | 0.95 | ok |
| SeqOneByOne:Atkinson | 50 | `~.` | wald | 0.036 | 0.964 | -0.02 | 0.1 | 0.9 | ok |
| SeqOneByOne:Atkinson | 200 | `~.` | wald | 0.037 | 0.963 | -0.072 | 0.0625 | 0.938 | ok |
| SeqOneByOne:Atkinson | 1000 | `~.` | wald | 0.041 | 0.959 | -0.014 | 0.0525 | 0.948 | ok |
| SeqOneByOne:Atkinson | 50 | `~1` | rand | 0.039 |  | -0.013 | 0.05 | 0.95 | ok |
| SeqOneByOne:Atkinson | 200 | `~1` | rand | 0.037 |  | -0.079 | 0.05 | 0.95 | ok |
| SeqOneByOne:Atkinson | 1000 | `~1` | rand | 0.041 |  | -0.0098 | 0.05 | 0.95 | ok |
| SeqOneByOne:Atkinson | 50 | `~1` | wald | 0.027 | 0.973 | -0.013 | 0.1 | 0.9 | ok |
| SeqOneByOne:Atkinson | 200 | `~1` | wald | 0.019 | 0.981 | -0.079 | 0.0625 | 0.938 | ok |
| SeqOneByOne:Atkinson | 1000 | `~1` | wald | 0.024 | 0.976 | -0.0098 | 0.0525 | 0.948 | ok |
| SeqOneByOne:Bernoulli | 50 | `~.` | rand | 0.037 |  | 0.029 | 0.05 | 0.95 | ok |
| SeqOneByOne:Bernoulli | 200 | `~.` | rand | 0.036 |  | 0.024 | 0.05 | 0.95 | ok |
| SeqOneByOne:Bernoulli | 1000 | `~.` | rand | 0.051 |  | 0.032 | 0.05 | 0.95 | ok |
| SeqOneByOne:Bernoulli | 50 | `~.` | wald | 0.041 | 0.959 | 0.029 | 0.1 | 0.9 | ok |
| SeqOneByOne:Bernoulli | 200 | `~.` | wald | 0.038 | 0.962 | 0.024 | 0.0625 | 0.938 | ok |
| SeqOneByOne:Bernoulli | 1000 | `~.` | wald | 0.051 | 0.949 | 0.032 | 0.0525 | 0.948 | ok |
| SeqOneByOne:Bernoulli | 50 | `~1` | rand | 0.05 |  | -0.015 | 0.05 | 0.95 | ok |
| SeqOneByOne:Bernoulli | 200 | `~1` | rand | 0.042 |  | 0.018 | 0.05 | 0.95 | ok |
| SeqOneByOne:Bernoulli | 1000 | `~1` | rand | 0.049 |  | 0.043 | 0.05 | 0.95 | ok |
| SeqOneByOne:Bernoulli | 50 | `~1` | wald | 0.052 | 0.948 | -0.015 | 0.1 | 0.9 | ok |
| SeqOneByOne:Bernoulli | 200 | `~1` | wald | 0.049 | 0.951 | 0.018 | 0.0625 | 0.938 | ok |
| SeqOneByOne:Bernoulli | 1000 | `~1` | wald | 0.055 | 0.945 | 0.043 | 0.0525 | 0.948 | ok |
| SeqOneByOne:Bernoulli@0.2 | 50 | `~.` | rand | 0.057 |  | 0.026 | 0.05 | 0.95 | ok |
| SeqOneByOne:Bernoulli@0.2 | 200 | `~.` | rand | 0.041 |  | 0.036 | 0.05 | 0.95 | ok |
| SeqOneByOne:Bernoulli@0.2 | 1000 | `~.` | rand | 0.044 |  | 0.007 | 0.05 | 0.95 | ok |
| SeqOneByOne:Bernoulli@0.2 | 50 | `~.` | wald | 0.08 | 0.92 | 0.026 | 0.1 | 0.9 | ok |
| SeqOneByOne:Bernoulli@0.2 | 200 | `~.` | wald | 0.046 | 0.954 | 0.036 | 0.1 | 0.9 | ok |
| SeqOneByOne:Bernoulli@0.2 | 1000 | `~.` | wald | 0.044 | 0.956 | 0.007 | 0.0625 | 0.938 | ok |
| SeqOneByOne:Bernoulli@0.2 | 50 | `~1` | rand | 0.046 |  | -0.0035 | 0.05 | 0.95 | ok |
| SeqOneByOne:Bernoulli@0.2 | 200 | `~1` | rand | 0.048 |  | 0.02 | 0.05 | 0.95 | ok |
| SeqOneByOne:Bernoulli@0.2 | 1000 | `~1` | rand | 0.045 |  | 0.018 | 0.05 | 0.95 | ok |
| SeqOneByOne:Bernoulli@0.2 | 50 | `~1` | wald | 0.083 | 0.917 | -0.0035 | 0.1 | 0.9 | ok |
| SeqOneByOne:Bernoulli@0.2 | 200 | `~1` | wald | 0.06 | 0.94 | 0.02 | 0.1 | 0.9 | ok |
| SeqOneByOne:Bernoulli@0.2 | 1000 | `~1` | wald | 0.047 | 0.953 | 0.018 | 0.0625 | 0.938 | ok |
| SeqOneByOne:Efron | 50 | `~.` | rand | 0.05 |  | 0.055 | 0.05 | 0.95 | ok |
| SeqOneByOne:Efron | 200 | `~.` | rand | 0.04 |  | -0.014 | 0.05 | 0.95 | ok |
| SeqOneByOne:Efron | 1000 | `~.` | rand | 0.049 |  | -0.038 | 0.05 | 0.95 | ok |
| SeqOneByOne:Efron | 50 | `~.` | wald | 0.059 | 0.941 | 0.055 | 0.1 | 0.9 | ok |
| SeqOneByOne:Efron | 200 | `~.` | wald | 0.039 | 0.961 | -0.014 | 0.0625 | 0.938 | ok |
| SeqOneByOne:Efron | 1000 | `~.` | wald | 0.051 | 0.949 | -0.038 | 0.0525 | 0.948 | ok |
| SeqOneByOne:Efron | 50 | `~1` | rand | 0.046 |  | 0.028 | 0.05 | 0.95 | ok |
| SeqOneByOne:Efron | 200 | `~1` | rand | 0.047 |  | 0.0032 | 0.05 | 0.95 | ok |
| SeqOneByOne:Efron | 1000 | `~1` | rand | 0.039 |  | -0.03 | 0.05 | 0.95 | ok |
| SeqOneByOne:Efron | 50 | `~1` | wald | 0.048 | 0.952 | 0.028 | 0.1 | 0.9 | ok |
| SeqOneByOne:Efron | 200 | `~1` | wald | 0.047 | 0.953 | 0.0032 | 0.0625 | 0.938 | ok |
| SeqOneByOne:Efron | 1000 | `~1` | wald | 0.043 | 0.957 | -0.03 | 0.0525 | 0.948 | ok |
| SeqOneByOne:iBCRD | 50 | `~.` | rand | 0.045 |  | 0.04 | 0.05 | 0.95 | ok |
| SeqOneByOne:iBCRD | 200 | `~.` | rand | 0.045 |  | -0.01 | 0.05 | 0.95 | ok |
| SeqOneByOne:iBCRD | 1000 | `~.` | rand | 0.048 |  | -0.033 | 0.05 | 0.95 | ok |
| SeqOneByOne:iBCRD | 50 | `~.` | wald | 0.046 | 0.954 | 0.04 | 0.1 | 0.9 | ok |
| SeqOneByOne:iBCRD | 200 | `~.` | wald | 0.046 | 0.954 | -0.01 | 0.0625 | 0.938 | ok |
| SeqOneByOne:iBCRD | 1000 | `~.` | wald | 0.049 | 0.951 | -0.033 | 0.0525 | 0.948 | ok |
| SeqOneByOne:iBCRD | 50 | `~1` | rand | 0.043 |  | 0.02 | 0.05 | 0.95 | ok |
| SeqOneByOne:iBCRD | 200 | `~1` | rand | 0.048 |  | 0.012 | 0.05 | 0.95 | ok |
| SeqOneByOne:iBCRD | 1000 | `~1` | rand | 0.048 |  | -0.036 | 0.05 | 0.95 | ok |
| SeqOneByOne:iBCRD | 50 | `~1` | wald | 0.048 | 0.952 | 0.02 | 0.1 | 0.9 | ok |
| SeqOneByOne:iBCRD | 200 | `~1` | wald | 0.05 | 0.95 | 0.012 | 0.0625 | 0.938 | ok |
| SeqOneByOne:iBCRD | 1000 | `~1` | wald | 0.051 | 0.949 | -0.036 | 0.0525 | 0.948 | ok |
| SeqOneByOne:iBCRD@0.2 | 50 | `~.` | rand | 0.066 |  | -0.011 | 0.05 | 0.95 | ok |
| SeqOneByOne:iBCRD@0.2 | 200 | `~.` | rand | 0.048 |  | 0.018 | 0.05 | 0.95 | ok |
| SeqOneByOne:iBCRD@0.2 | 1000 | `~.` | rand | 0.037 |  | 0.0069 | 0.05 | 0.95 | ok |
| SeqOneByOne:iBCRD@0.2 | 50 | `~.` | wald | 0.098 | 0.902 | -0.011 | 0.1 | 0.9 | ok |
| SeqOneByOne:iBCRD@0.2 | 200 | `~.` | wald | 0.054 | 0.946 | 0.018 | 0.1 | 0.9 | ok |
| SeqOneByOne:iBCRD@0.2 | 1000 | `~.` | wald | 0.05 | 0.95 | 0.0069 | 0.0625 | 0.938 | ok |
| SeqOneByOne:iBCRD@0.2 | 50 | `~1` | rand | 0.061 |  | -0.028 | 0.05 | 0.95 | ok |
| SeqOneByOne:iBCRD@0.2 | 200 | `~1` | rand | 0.04 |  | 0.013 | 0.05 | 0.95 | ok |
| SeqOneByOne:iBCRD@0.2 | 1000 | `~1` | rand | 0.052 |  | 0.017 | 0.05 | 0.95 | ok |
| SeqOneByOne:iBCRD@0.2 | 50 | `~1` | wald | 0.09 | 0.91 | -0.028 | 0.1 | 0.9 | ok |
| SeqOneByOne:iBCRD@0.2 | 200 | `~1` | wald | 0.049 | 0.951 | 0.013 | 0.1 | 0.9 | ok |
| SeqOneByOne:iBCRD@0.2 | 1000 | `~1` | wald | 0.051 | 0.949 | 0.017 | 0.0625 | 0.938 | ok |
| SeqOneByOne:KK14 | 50 | `~.` | rand | 0.05 |  | -0.025 | 0.05 | 0.95 | ok |
| SeqOneByOne:KK14 | 200 | `~.` | rand | 0.041 |  | 0.022 | 0.05 | 0.95 | ok |
| SeqOneByOne:KK14 | 1000 | `~.` | rand | 0.048 |  | 0.011 | 0.05 | 0.95 | ok |
| SeqOneByOne:KK14 | 50 | `~.` | wald | 0.036 | 0.964 | -0.025 | 0.1 | 0.9 | ok |
| SeqOneByOne:KK14 | 200 | `~.` | wald | 0.039 | 0.961 | 0.022 | 0.0625 | 0.938 | ok |
| SeqOneByOne:KK14 | 1000 | `~.` | wald | 0.05 | 0.95 | 0.011 | 0.0525 | 0.948 | ok |
| SeqOneByOne:KK14 | 50 | `~1` | rand | 0.051 |  | -0.038 | 0.05 | 0.95 | ok |
| SeqOneByOne:KK14 | 200 | `~1` | rand | 0.046 |  | 0.027 | 0.05 | 0.95 | ok |
| SeqOneByOne:KK14 | 1000 | `~1` | rand | 0.054 |  | 0.0081 | 0.05 | 0.95 | ok |
| SeqOneByOne:KK14 | 50 | `~1` | wald | 0.048 | 0.952 | -0.038 | 0.1 | 0.9 | ok |
| SeqOneByOne:KK14 | 200 | `~1` | wald | 0.049 | 0.951 | 0.027 | 0.0625 | 0.938 | ok |
| SeqOneByOne:KK14 | 1000 | `~1` | wald | 0.056 | 0.944 | 0.0081 | 0.0525 | 0.948 | ok |
| SeqOneByOne:KK21 | 50 | `~.` | rand | 0.036 |  | -0.016 | 0.05 | 0.95 | ok |
| SeqOneByOne:KK21 | 200 | `~.` | rand | 0.044 |  | 0.012 | 0.05 | 0.95 | ok |
| SeqOneByOne:KK21 | 1000 | `~.` | rand | 0.046 |  | 0.033 | 0.05 | 0.95 | ok |
| SeqOneByOne:KK21 | 50 | `~.` | wald | 0.029 | 0.971 | -0.016 | 0.1 | 0.9 | ok |
| SeqOneByOne:KK21 | 200 | `~.` | wald | 0.041 | 0.959 | 0.012 | 0.0625 | 0.938 | ok |
| SeqOneByOne:KK21 | 1000 | `~.` | wald | 0.046 | 0.954 | 0.033 | 0.0525 | 0.948 | ok |
| SeqOneByOne:KK21 | 50 | `~1` | rand | 0.042 |  | -0.034 | 0.05 | 0.95 | ok |
| SeqOneByOne:KK21 | 200 | `~1` | rand | 0.048 |  | 0.0079 | 0.05 | 0.95 | ok |
| SeqOneByOne:KK21 | 1000 | `~1` | rand | 0.043 |  | 0.035 | 0.05 | 0.95 | ok |
| SeqOneByOne:KK21 | 50 | `~1` | wald | 0.033 | 0.967 | -0.034 | 0.1 | 0.9 | ok |
| SeqOneByOne:KK21 | 200 | `~1` | wald | 0.046 | 0.954 | 0.0079 | 0.0625 | 0.938 | ok |
| SeqOneByOne:KK21 | 1000 | `~1` | wald | 0.047 | 0.953 | 0.035 | 0.0525 | 0.948 | ok |
| SeqOneByOne:KK21stepwise | 50 | `~.` | rand | 0.04 |  | -0.044 | 0.05 | 0.95 | ok |
| SeqOneByOne:KK21stepwise | 200 | `~.` | rand | 0.032 |  | 0.05 | 0.05 | 0.95 | ok |
| SeqOneByOne:KK21stepwise | 1000 | `~.` | rand | 0.049 |  | 0.064 | 0.05 | 0.95 | ok |
| SeqOneByOne:KK21stepwise | 50 | `~.` | wald | 0.022 | 0.978 | -0.044 | 0.1 | 0.9 | ok |
| SeqOneByOne:KK21stepwise | 200 | `~.` | wald | 0.027 | 0.973 | 0.05 | 0.0625 | 0.938 | ok |
| SeqOneByOne:KK21stepwise | 1000 | `~.` | wald | 0.048 | 0.952 | 0.064 | 0.0525 | 0.948 | ok |
| SeqOneByOne:KK21stepwise | 50 | `~1` | rand | 0.047 |  | -0.047 | 0.05 | 0.95 | ok |
| SeqOneByOne:KK21stepwise | 200 | `~1` | rand | 0.038 |  | 0.027 | 0.05 | 0.95 | ok |
| SeqOneByOne:KK21stepwise | 1000 | `~1` | rand | 0.047 |  | 0.068 | 0.05 | 0.95 | ok |
| SeqOneByOne:KK21stepwise | 50 | `~1` | wald | 0.043 | 0.957 | -0.047 | 0.1 | 0.9 | ok |
| SeqOneByOne:KK21stepwise | 200 | `~1` | wald | 0.034 | 0.966 | 0.027 | 0.0625 | 0.938 | ok |
| SeqOneByOne:KK21stepwise | 1000 | `~1` | wald | 0.045 | 0.955 | 0.068 | 0.0525 | 0.948 | ok |
| SeqOneByOne:PocockSimon | 50 | `~.` | rand | 0.053 |  | -0.0062 | 0.05 | 0.95 | ok |
| SeqOneByOne:PocockSimon | 200 | `~.` | rand | 0.06 |  | 0.0024 | 0.05 | 0.95 | ok |
| SeqOneByOne:PocockSimon | 1000 | `~.` | rand | 0.055 |  | 0.034 | 0.05 | 0.95 | ok |
| SeqOneByOne:PocockSimon | 50 | `~.` | wald | 0.048 | 0.952 | -0.0062 | 0.1 | 0.9 | ok |
| SeqOneByOne:PocockSimon | 200 | `~.` | wald | 0.059 | 0.941 | 0.0024 | 0.0625 | 0.938 | ok |
| SeqOneByOne:PocockSimon | 1000 | `~.` | wald | 0.054 | 0.946 | 0.034 | 0.0525 | 0.948 | ok |
| SeqOneByOne:PocockSimon | 50 | `~1` | rand | 0.049 |  | -0.011 | 0.05 | 0.95 | ok |
| SeqOneByOne:PocockSimon | 200 | `~1` | rand | 0.053 |  | -0.031 | 0.05 | 0.95 | ok |
| SeqOneByOne:PocockSimon | 1000 | `~1` | rand | 0.044 |  | 0.025 | 0.05 | 0.95 | ok |
| SeqOneByOne:PocockSimon | 50 | `~1` | wald | 0.048 | 0.952 | -0.011 | 0.1 | 0.9 | ok |
| SeqOneByOne:PocockSimon | 200 | `~1` | wald | 0.055 | 0.945 | -0.031 | 0.0625 | 0.938 | ok |
| SeqOneByOne:PocockSimon | 1000 | `~1` | wald | 0.047 | 0.953 | 0.025 | 0.0525 | 0.948 | ok |
| SeqOneByOne:RandomBlockSize | 50 | `~.` | rand | 0.054 |  | 0.028 | 0.05 | 0.95 | ok |
| SeqOneByOne:RandomBlockSize | 200 | `~.` | rand | 0.056 |  | 0.045 | 0.05 | 0.95 | ok |
| SeqOneByOne:RandomBlockSize | 1000 | `~.` | rand | 0.056 |  | 0.012 | 0.05 | 0.95 | ok |
| SeqOneByOne:RandomBlockSize | 50 | `~.` | wald | 0.051 | 0.949 | 0.028 | 0.1 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize | 200 | `~.` | wald | 0.06 | 0.94 | 0.045 | 0.0625 | 0.938 | ok |
| SeqOneByOne:RandomBlockSize | 1000 | `~.` | wald | 0.06 | 0.94 | 0.012 | 0.0525 | 0.948 | ok |
| SeqOneByOne:RandomBlockSize | 50 | `~1` | rand | 0.056 |  | 0.014 | 0.05 | 0.95 | ok |
| SeqOneByOne:RandomBlockSize | 200 | `~1` | rand | 0.047 |  | 0.035 | 0.05 | 0.95 | ok |
| SeqOneByOne:RandomBlockSize | 1000 | `~1` | rand | 0.045 |  | -0.013 | 0.05 | 0.95 | ok |
| SeqOneByOne:RandomBlockSize | 50 | `~1` | wald | 0.054 | 0.946 | 0.014 | 0.1 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize | 200 | `~1` | wald | 0.046 | 0.954 | 0.035 | 0.0625 | 0.938 | ok |
| SeqOneByOne:RandomBlockSize | 1000 | `~1` | wald | 0.046 | 0.954 | -0.013 | 0.0525 | 0.948 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | `~.` | rand | 0.039 |  | 0.019 | 0.05 | 0.95 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | `~.` | rand | 0.053 |  | -0.016 | 0.05 | 0.95 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 1000 | `~.` | rand | 0.058 |  | -0.029 | 0.05 | 0.95 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | `~.` | wald | 0.055 | 0.945 | 0.019 | 0.1 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | `~.` | wald | 0.058 | 0.942 | -0.016 | 0.1 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 1000 | `~.` | wald | 0.063 | 0.937 | -0.029 | 0.0625 | 0.938 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | `~1` | rand | 0.043 |  | -0.0078 | 0.05 | 0.95 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | `~1` | rand | 0.052 |  | -0.033 | 0.05 | 0.95 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 1000 | `~1` | rand | 0.059 |  | -0.028 | 0.05 | 0.95 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | `~1` | wald | 0.066 | 0.934 | -0.0078 | 0.1 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | `~1` | wald | 0.06 | 0.94 | -0.033 | 0.1 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 1000 | `~1` | wald | 0.058 | 0.942 | -0.028 | 0.0625 | 0.938 | ok |
| SeqOneByOne:SPBR | 50 | `~.` | rand | 0.039 |  | -0.042 | 0.05 | 0.95 | ok |
| SeqOneByOne:SPBR | 200 | `~.` | rand | 0.039 |  | 0.014 | 0.05 | 0.95 | ok |
| SeqOneByOne:SPBR | 1000 | `~.` | rand | 0.044 |  | 0.028 | 0.05 | 0.95 | ok |
| SeqOneByOne:SPBR | 50 | `~.` | wald | 0.039 | 0.961 | -0.042 | 0.1 | 0.9 | ok |
| SeqOneByOne:SPBR | 200 | `~.` | wald | 0.039 | 0.961 | 0.014 | 0.0625 | 0.938 | ok |
| SeqOneByOne:SPBR | 1000 | `~.` | wald | 0.049 | 0.951 | 0.028 | 0.0525 | 0.948 | ok |
| SeqOneByOne:SPBR | 50 | `~1` | rand | 0.05 |  | -0.07 | 0.05 | 0.95 | ok |
| SeqOneByOne:SPBR | 200 | `~1` | rand | 0.035 |  | 0.024 | 0.05 | 0.95 | ok |
| SeqOneByOne:SPBR | 1000 | `~1` | rand | 0.037 |  | 0.011 | 0.05 | 0.95 | ok |
| SeqOneByOne:SPBR | 50 | `~1` | wald | 0.042 | 0.958 | -0.07 | 0.1 | 0.9 | ok |
| SeqOneByOne:SPBR | 200 | `~1` | wald | 0.031 | 0.969 | 0.024 | 0.0625 | 0.938 | ok |
| SeqOneByOne:SPBR | 1000 | `~1` | wald | 0.031 | 0.969 | 0.011 | 0.0525 | 0.948 | ok |
| SeqOneByOne:SPBR@0.2 | 50 | `~.` | rand | 0.052 |  | -0.013 | 0.05 | 0.95 | ok |
| SeqOneByOne:SPBR@0.2 | 200 | `~.` | rand | 0.051 |  | 0.025 | 0.05 | 0.95 | ok |
| SeqOneByOne:SPBR@0.2 | 1000 | `~.` | rand | 0.05 |  | 0.033 | 0.05 | 0.95 | ok |
| SeqOneByOne:SPBR@0.2 | 50 | `~.` | wald | 0.064 | 0.936 | -0.013 | 0.1 | 0.9 | ok |
| SeqOneByOne:SPBR@0.2 | 200 | `~.` | wald | 0.06 | 0.94 | 0.025 | 0.1 | 0.9 | ok |
| SeqOneByOne:SPBR@0.2 | 1000 | `~.` | wald | 0.052 | 0.948 | 0.033 | 0.0625 | 0.938 | ok |
| SeqOneByOne:SPBR@0.2 | 50 | `~1` | rand | 0.045 |  | -0.032 | 0.05 | 0.95 | ok |
| SeqOneByOne:SPBR@0.2 | 200 | `~1` | rand | 0.045 |  | 0.0036 | 0.05 | 0.95 | ok |
| SeqOneByOne:SPBR@0.2 | 1000 | `~1` | rand | 0.054 |  | 0.043 | 0.05 | 0.95 | ok |
| SeqOneByOne:SPBR@0.2 | 50 | `~1` | wald | 0.064 | 0.936 | -0.032 | 0.1 | 0.9 | ok |
| SeqOneByOne:SPBR@0.2 | 200 | `~1` | wald | 0.049 | 0.951 | 0.0036 | 0.1 | 0.9 | ok |
| SeqOneByOne:SPBR@0.2 | 1000 | `~1` | wald | 0.044 | 0.956 | 0.043 | 0.0625 | 0.938 | ok |
| SeqOneByOne:Urn | 50 | `~.` | rand | 0.049 |  | 0.06 | 0.05 | 0.95 | ok |
| SeqOneByOne:Urn | 200 | `~.` | rand | 0.057 |  | -0.054 | 0.05 | 0.95 | ok |
| SeqOneByOne:Urn | 1000 | `~.` | rand | 0.04 |  | -0.074 | 0.05 | 0.95 | ok |
| SeqOneByOne:Urn | 50 | `~.` | wald | 0.05 | 0.95 | 0.06 | 0.1 | 0.9 | ok |
| SeqOneByOne:Urn | 200 | `~.` | wald | 0.055 | 0.945 | -0.054 | 0.0625 | 0.938 | ok |
| SeqOneByOne:Urn | 1000 | `~.` | wald | 0.043 | 0.957 | -0.074 | 0.0525 | 0.948 | ok |
| SeqOneByOne:Urn | 50 | `~1` | rand | 0.053 |  | 0.047 | 0.05 | 0.95 | ok |
| SeqOneByOne:Urn | 200 | `~1` | rand | 0.052 |  | -0.042 | 0.05 | 0.95 | ok |
| SeqOneByOne:Urn | 1000 | `~1` | rand | 0.051 |  | -0.077 | 0.05 | 0.95 | ok |
| SeqOneByOne:Urn | 50 | `~1` | wald | 0.057 | 0.943 | 0.047 | 0.1 | 0.9 | ok |
| SeqOneByOne:Urn | 200 | `~1` | wald | 0.056 | 0.944 | -0.042 | 0.0625 | 0.938 | ok |
| SeqOneByOne:Urn | 1000 | `~1` | wald | 0.049 | 0.951 | -0.077 | 0.0525 | 0.948 | ok |

Power effects: 768 cells (0 failing coverage).

| design | n | effect | formula | procedure | power | coverage of the true estimand | coverage level | verdict |
|---|---|---|---|---|---|---|---|---|
| Fixed:Bernoulli | 50 | power20 | `~.` | rand | 0.17 |  | 0.95 | ok |
| Fixed:Bernoulli | 200 | power20 | `~.` | rand | 0.21 |  | 0.95 | ok |
| Fixed:Bernoulli | 50 | power50 | `~.` | rand | 0.41 |  | 0.95 | ok |
| Fixed:Bernoulli | 200 | power50 | `~.` | rand | 0.49 |  | 0.95 | ok |
| Fixed:Bernoulli | 50 | power80 | `~.` | rand | 0.654 |  | 0.95 | ok |
| Fixed:Bernoulli | 200 | power80 | `~.` | rand | 0.758 |  | 0.95 | ok |
| Fixed:Bernoulli | 50 | power20 | `~.` | wald | 0.176 | 0.946 | 0.9 | ok |
| Fixed:Bernoulli | 200 | power20 | `~.` | wald | 0.204 | 0.948 | 0.938 | ok |
| Fixed:Bernoulli | 50 | power50 | `~.` | wald | 0.42 | 0.94 | 0.9 | ok |
| Fixed:Bernoulli | 200 | power50 | `~.` | wald | 0.508 | 0.95 | 0.938 | ok |
| Fixed:Bernoulli | 50 | power80 | `~.` | wald | 0.658 | 0.928 | 0.9 | ok |
| Fixed:Bernoulli | 200 | power80 | `~.` | wald | 0.77 | 0.944 | 0.938 | ok |
| Fixed:Bernoulli | 50 | power20 | `~1` | rand | 0.142 |  | 0.95 | ok |
| Fixed:Bernoulli | 200 | power20 | `~1` | rand | 0.158 |  | 0.95 | ok |
| Fixed:Bernoulli | 50 | power50 | `~1` | rand | 0.332 |  | 0.95 | ok |
| Fixed:Bernoulli | 200 | power50 | `~1` | rand | 0.42 |  | 0.95 | ok |
| Fixed:Bernoulli | 50 | power80 | `~1` | rand | 0.582 |  | 0.95 | ok |
| Fixed:Bernoulli | 200 | power80 | `~1` | rand | 0.666 |  | 0.95 | ok |
| Fixed:Bernoulli | 50 | power20 | `~1` | wald | 0.144 | 0.944 | 0.9 | ok |
| Fixed:Bernoulli | 200 | power20 | `~1` | wald | 0.164 | 0.958 | 0.938 | ok |
| Fixed:Bernoulli | 50 | power50 | `~1` | wald | 0.34 | 0.946 | 0.9 | ok |
| Fixed:Bernoulli | 200 | power50 | `~1` | wald | 0.434 | 0.964 | 0.938 | ok |
| Fixed:Bernoulli | 50 | power80 | `~1` | wald | 0.592 | 0.94 | 0.9 | ok |
| Fixed:Bernoulli | 200 | power80 | `~1` | wald | 0.678 | 0.96 | 0.938 | ok |
| Fixed:Bernoulli@0.2 | 50 | power20 | `~.` | rand | 0.12 |  | 0.95 | ok |
| Fixed:Bernoulli@0.2 | 200 | power20 | `~.` | rand | 0.13 |  | 0.95 | ok |
| Fixed:Bernoulli@0.2 | 50 | power50 | `~.` | rand | 0.26 |  | 0.95 | ok |
| Fixed:Bernoulli@0.2 | 200 | power50 | `~.` | rand | 0.3 |  | 0.95 | ok |
| Fixed:Bernoulli@0.2 | 50 | power80 | `~.` | rand | 0.432 |  | 0.95 | ok |
| Fixed:Bernoulli@0.2 | 200 | power80 | `~.` | rand | 0.522 |  | 0.95 | ok |
| Fixed:Bernoulli@0.2 | 50 | power20 | `~.` | wald | 0.174 | 0.932 | 0.9 | ok |
| Fixed:Bernoulli@0.2 | 200 | power20 | `~.` | wald | 0.146 | 0.958 | 0.9 | ok |
| Fixed:Bernoulli@0.2 | 50 | power50 | `~.` | wald | 0.352 | 0.934 | 0.9 | ok |
| Fixed:Bernoulli@0.2 | 200 | power50 | `~.` | wald | 0.336 | 0.954 | 0.9 | ok |
| Fixed:Bernoulli@0.2 | 50 | power80 | `~.` | wald | 0.554 | 0.912 | 0.9 | ok |
| Fixed:Bernoulli@0.2 | 200 | power80 | `~.` | wald | 0.554 | 0.94 | 0.9 | ok |
| Fixed:Bernoulli@0.2 | 50 | power20 | `~1` | rand | 0.12 |  | 0.95 | ok |
| Fixed:Bernoulli@0.2 | 200 | power20 | `~1` | rand | 0.104 |  | 0.95 | ok |
| Fixed:Bernoulli@0.2 | 50 | power50 | `~1` | rand | 0.23 |  | 0.95 | ok |
| Fixed:Bernoulli@0.2 | 200 | power50 | `~1` | rand | 0.246 |  | 0.95 | ok |
| Fixed:Bernoulli@0.2 | 50 | power80 | `~1` | rand | 0.404 |  | 0.95 | ok |
| Fixed:Bernoulli@0.2 | 200 | power80 | `~1` | rand | 0.426 |  | 0.95 | ok |
| Fixed:Bernoulli@0.2 | 50 | power20 | `~1` | wald | 0.18 | 0.914 | 0.9 | ok |
| Fixed:Bernoulli@0.2 | 200 | power20 | `~1` | wald | 0.13 | 0.95 | 0.9 | ok |
| Fixed:Bernoulli@0.2 | 50 | power50 | `~1` | wald | 0.356 | 0.922 | 0.9 | ok |
| Fixed:Bernoulli@0.2 | 200 | power50 | `~1` | wald | 0.282 | 0.946 | 0.9 | ok |
| Fixed:Bernoulli@0.2 | 50 | power80 | `~1` | wald | 0.542 | 0.908 | 0.9 | ok |
| Fixed:Bernoulli@0.2 | 200 | power80 | `~1` | wald | 0.488 | 0.95 | 0.9 | ok |
| Fixed:BinaryMatch | 50 | power20 | `~.` | rand | 0.188 |  | 0.95 | ok |
| Fixed:BinaryMatch | 200 | power20 | `~.` | rand | 0.202 |  | 0.95 | ok |
| Fixed:BinaryMatch | 50 | power50 | `~.` | rand | 0.458 |  | 0.95 | ok |
| Fixed:BinaryMatch | 200 | power50 | `~.` | rand | 0.47 |  | 0.95 | ok |
| Fixed:BinaryMatch | 50 | power80 | `~.` | rand | 0.678 |  | 0.95 | ok |
| Fixed:BinaryMatch | 200 | power80 | `~.` | rand | 0.766 |  | 0.95 | ok |
| Fixed:BinaryMatch | 50 | power20 | `~.` | wald | 0.146 | 0.962 | 0.9 | ok |
| Fixed:BinaryMatch | 200 | power20 | `~.` | wald | 0.19 | 0.942 | 0.938 | ok |
| Fixed:BinaryMatch | 50 | power50 | `~.` | wald | 0.372 | 0.968 | 0.9 | ok |
| Fixed:BinaryMatch | 200 | power50 | `~.` | wald | 0.478 | 0.94 | 0.938 | ok |
| Fixed:BinaryMatch | 50 | power80 | `~.` | wald | 0.64 | 0.962 | 0.9 | ok |
| Fixed:BinaryMatch | 200 | power80 | `~.` | wald | 0.764 | 0.934 | 0.938 | ok |
| Fixed:BinaryMatch | 50 | power20 | `~1` | rand | 0.17 |  | 0.95 | ok |
| Fixed:BinaryMatch | 200 | power20 | `~1` | rand | 0.194 |  | 0.95 | ok |
| Fixed:BinaryMatch | 50 | power50 | `~1` | rand | 0.396 |  | 0.95 | ok |
| Fixed:BinaryMatch | 200 | power50 | `~1` | rand | 0.448 |  | 0.95 | ok |
| Fixed:BinaryMatch | 50 | power80 | `~1` | rand | 0.65 |  | 0.95 | ok |
| Fixed:BinaryMatch | 200 | power80 | `~1` | rand | 0.734 |  | 0.95 | ok |
| Fixed:BinaryMatch | 50 | power20 | `~1` | wald | 0.168 | 0.948 | 0.9 | ok |
| Fixed:BinaryMatch | 200 | power20 | `~1` | wald | 0.188 | 0.94 | 0.938 | ok |
| Fixed:BinaryMatch | 50 | power50 | `~1` | wald | 0.398 | 0.952 | 0.9 | ok |
| Fixed:BinaryMatch | 200 | power50 | `~1` | wald | 0.468 | 0.936 | 0.938 | ok |
| Fixed:BinaryMatch | 50 | power80 | `~1` | wald | 0.65 | 0.954 | 0.9 | ok |
| Fixed:BinaryMatch | 200 | power80 | `~1` | wald | 0.736 | 0.942 | 0.938 | ok |
| Fixed:Blocking | 50 | power20 | `~.` | rand | 0.156 |  | 0.95 | ok |
| Fixed:Blocking | 200 | power20 | `~.` | rand | 0.176 |  | 0.95 | ok |
| Fixed:Blocking | 50 | power50 | `~.` | rand | 0.438 |  | 0.95 | ok |
| Fixed:Blocking | 200 | power50 | `~.` | rand | 0.456 |  | 0.95 | ok |
| Fixed:Blocking | 50 | power80 | `~.` | rand | 0.676 |  | 0.95 | ok |
| Fixed:Blocking | 200 | power80 | `~.` | rand | 0.746 |  | 0.95 | ok |
| Fixed:Blocking | 50 | power20 | `~.` | wald | 0.16 | 0.954 | 0.9 | ok |
| Fixed:Blocking | 200 | power20 | `~.` | wald | 0.19 | 0.952 | 0.938 | ok |
| Fixed:Blocking | 50 | power50 | `~.` | wald | 0.416 | 0.954 | 0.9 | ok |
| Fixed:Blocking | 200 | power50 | `~.` | wald | 0.458 | 0.946 | 0.938 | ok |
| Fixed:Blocking | 50 | power80 | `~.` | wald | 0.668 | 0.95 | 0.9 | ok |
| Fixed:Blocking | 200 | power80 | `~.` | wald | 0.75 | 0.954 | 0.938 | ok |
| Fixed:Blocking | 50 | power20 | `~1` | rand | 0.142 |  | 0.95 | ok |
| Fixed:Blocking | 200 | power20 | `~1` | rand | 0.148 |  | 0.95 | ok |
| Fixed:Blocking | 50 | power50 | `~1` | rand | 0.338 |  | 0.95 | ok |
| Fixed:Blocking | 200 | power50 | `~1` | rand | 0.386 |  | 0.95 | ok |
| Fixed:Blocking | 50 | power80 | `~1` | rand | 0.614 |  | 0.95 | ok |
| Fixed:Blocking | 200 | power80 | `~1` | rand | 0.666 |  | 0.95 | ok |
| Fixed:Blocking | 50 | power20 | `~1` | wald | 0.126 | 0.948 | 0.9 | ok |
| Fixed:Blocking | 200 | power20 | `~1` | wald | 0.142 | 0.96 | 0.938 | ok |
| Fixed:Blocking | 50 | power50 | `~1` | wald | 0.358 | 0.952 | 0.9 | ok |
| Fixed:Blocking | 200 | power50 | `~1` | wald | 0.39 | 0.96 | 0.938 | ok |
| Fixed:Blocking | 50 | power80 | `~1` | wald | 0.618 | 0.956 | 0.9 | ok |
| Fixed:Blocking | 200 | power80 | `~1` | wald | 0.664 | 0.952 | 0.938 | ok |
| Fixed:Blocking@0.2 | 50 | power20 | `~.` | rand | 0.142 |  | 0.95 | ok |
| Fixed:Blocking@0.2 | 200 | power20 | `~.` | rand | 0.124 |  | 0.95 | ok |
| Fixed:Blocking@0.2 | 50 | power50 | `~.` | rand | 0.258 |  | 0.95 | ok |
| Fixed:Blocking@0.2 | 200 | power50 | `~.` | rand | 0.304 |  | 0.95 | ok |
| Fixed:Blocking@0.2 | 50 | power80 | `~.` | rand | 0.424 |  | 0.95 | ok |
| Fixed:Blocking@0.2 | 200 | power80 | `~.` | rand | 0.56 |  | 0.95 | ok |
| Fixed:Blocking@0.2 | 50 | power20 | `~.` | wald | 0.202 | 0.92 | 0.9 | ok |
| Fixed:Blocking@0.2 | 200 | power20 | `~.` | wald | 0.148 | 0.95 | 0.9 | ok |
| Fixed:Blocking@0.2 | 50 | power50 | `~.` | wald | 0.336 | 0.916 | 0.9 | ok |
| Fixed:Blocking@0.2 | 200 | power50 | `~.` | wald | 0.34 | 0.946 | 0.9 | ok |
| Fixed:Blocking@0.2 | 50 | power80 | `~.` | wald | 0.538 | 0.914 | 0.9 | ok |
| Fixed:Blocking@0.2 | 200 | power80 | `~.` | wald | 0.616 | 0.95 | 0.9 | ok |
| Fixed:Blocking@0.2 | 50 | power20 | `~1` | rand | 0.102 |  | 0.95 | ok |
| Fixed:Blocking@0.2 | 200 | power20 | `~1` | rand | 0.114 |  | 0.95 | ok |
| Fixed:Blocking@0.2 | 50 | power50 | `~1` | rand | 0.222 |  | 0.95 | ok |
| Fixed:Blocking@0.2 | 200 | power50 | `~1` | rand | 0.268 |  | 0.95 | ok |
| Fixed:Blocking@0.2 | 50 | power80 | `~1` | rand | 0.372 |  | 0.95 | ok |
| Fixed:Blocking@0.2 | 200 | power80 | `~1` | rand | 0.468 |  | 0.95 | ok |
| Fixed:Blocking@0.2 | 50 | power20 | `~1` | wald | 0.16 | 0.93 | 0.9 | ok |
| Fixed:Blocking@0.2 | 200 | power20 | `~1` | wald | 0.114 | 0.958 | 0.9 | ok |
| Fixed:Blocking@0.2 | 50 | power50 | `~1` | wald | 0.318 | 0.932 | 0.9 | ok |
| Fixed:Blocking@0.2 | 200 | power50 | `~1` | wald | 0.292 | 0.96 | 0.9 | ok |
| Fixed:Blocking@0.2 | 50 | power80 | `~1` | wald | 0.486 | 0.936 | 0.9 | ok |
| Fixed:Blocking@0.2 | 200 | power80 | `~1` | wald | 0.526 | 0.958 | 0.9 | ok |
| Fixed:Greedy | 50 | power20 | `~.` | rand | 0.19 |  | 0.95 | ok |
| Fixed:Greedy | 200 | power20 | `~.` | rand | 0.18 |  | 0.95 | ok |
| Fixed:Greedy | 50 | power50 | `~.` | rand | 0.444 |  | 0.95 | ok |
| Fixed:Greedy | 200 | power50 | `~.` | rand | 0.458 |  | 0.95 | ok |
| Fixed:Greedy | 50 | power80 | `~.` | rand | 0.682 |  | 0.95 | ok |
| Fixed:Greedy | 200 | power80 | `~.` | rand | 0.728 |  | 0.95 | ok |
| Fixed:Greedy | 50 | power20 | `~.` | wald | 0.166 | 0.942 | 0.9 | ok |
| Fixed:Greedy | 200 | power20 | `~.` | wald | 0.176 | 0.958 | 0.938 | ok |
| Fixed:Greedy | 50 | power50 | `~.` | wald | 0.442 | 0.948 | 0.9 | ok |
| Fixed:Greedy | 200 | power50 | `~.` | wald | 0.46 | 0.96 | 0.938 | ok |
| Fixed:Greedy | 50 | power80 | `~.` | wald | 0.684 | 0.95 | 0.9 | ok |
| Fixed:Greedy | 200 | power80 | `~.` | wald | 0.742 | 0.96 | 0.938 | ok |
| Fixed:Greedy | 50 | power20 | `~1` | rand | 0.182 |  | 0.95 | ok |
| Fixed:Greedy | 200 | power20 | `~1` | rand | 0.148 |  | 0.95 | ok |
| Fixed:Greedy | 50 | power50 | `~1` | rand | 0.422 |  | 0.95 | ok |
| Fixed:Greedy | 200 | power50 | `~1` | rand | 0.424 |  | 0.95 | ok |
| Fixed:Greedy | 50 | power80 | `~1` | rand | 0.666 |  | 0.95 | ok |
| Fixed:Greedy | 200 | power80 | `~1` | rand | 0.72 |  | 0.95 | ok |
| Fixed:Greedy | 50 | power20 | `~1` | wald | 0.134 | 0.968 | 0.9 | ok |
| Fixed:Greedy | 200 | power20 | `~1` | wald | 0.11 | 0.982 | 0.938 | ok |
| Fixed:Greedy | 50 | power50 | `~1` | wald | 0.348 | 0.966 | 0.9 | ok |
| Fixed:Greedy | 200 | power50 | `~1` | wald | 0.356 | 0.978 | 0.938 | ok |
| Fixed:Greedy | 50 | power80 | `~1` | wald | 0.606 | 0.966 | 0.9 | ok |
| Fixed:Greedy | 200 | power80 | `~1` | wald | 0.646 | 0.978 | 0.938 | ok |
| Fixed:Greedy@0.2 | 50 | power20 | `~.` | rand | 0.13 |  | 0.95 | ok |
| Fixed:Greedy@0.2 | 200 | power20 | `~.` | rand | 0.138 |  | 0.95 | ok |
| Fixed:Greedy@0.2 | 50 | power50 | `~.` | rand | 0.298 |  | 0.95 | ok |
| Fixed:Greedy@0.2 | 200 | power50 | `~.` | rand | 0.306 |  | 0.95 | ok |
| Fixed:Greedy@0.2 | 50 | power80 | `~.` | rand | 0.502 |  | 0.95 | ok |
| Fixed:Greedy@0.2 | 200 | power80 | `~.` | rand | 0.566 |  | 0.95 | ok |
| Fixed:Greedy@0.2 | 50 | power20 | `~.` | wald | 0.18 | 0.936 | 0.9 | ok |
| Fixed:Greedy@0.2 | 200 | power20 | `~.` | wald | 0.16 | 0.942 | 0.9 | ok |
| Fixed:Greedy@0.2 | 50 | power50 | `~.` | wald | 0.39 | 0.926 | 0.9 | ok |
| Fixed:Greedy@0.2 | 200 | power50 | `~.` | wald | 0.346 | 0.946 | 0.9 | ok |
| Fixed:Greedy@0.2 | 50 | power80 | `~.` | wald | 0.602 | 0.928 | 0.9 | ok |
| Fixed:Greedy@0.2 | 200 | power80 | `~.` | wald | 0.614 | 0.938 | 0.9 | ok |
| Fixed:Greedy@0.2 | 50 | power20 | `~1` | rand | 0.104 |  | 0.95 | ok |
| Fixed:Greedy@0.2 | 200 | power20 | `~1` | rand | 0.134 |  | 0.95 | ok |
| Fixed:Greedy@0.2 | 50 | power50 | `~1` | rand | 0.262 |  | 0.95 | ok |
| Fixed:Greedy@0.2 | 200 | power50 | `~1` | rand | 0.298 |  | 0.95 | ok |
| Fixed:Greedy@0.2 | 50 | power80 | `~1` | rand | 0.442 |  | 0.95 | ok |
| Fixed:Greedy@0.2 | 200 | power80 | `~1` | rand | 0.554 |  | 0.95 | ok |
| Fixed:Greedy@0.2 | 50 | power20 | `~1` | wald | 0.126 | 0.954 | 0.9 | ok |
| Fixed:Greedy@0.2 | 200 | power20 | `~1` | wald | 0.11 | 0.966 | 0.9 | ok |
| Fixed:Greedy@0.2 | 50 | power50 | `~1` | wald | 0.292 | 0.956 | 0.9 | ok |
| Fixed:Greedy@0.2 | 200 | power50 | `~1` | wald | 0.258 | 0.962 | 0.9 | ok |
| Fixed:Greedy@0.2 | 50 | power80 | `~1` | wald | 0.506 | 0.958 | 0.9 | ok |
| Fixed:Greedy@0.2 | 200 | power80 | `~1` | wald | 0.522 | 0.964 | 0.9 | ok |
| Fixed:GreedyDOptimal | 50 | power20 | `~.` | rand | 0.19 |  | 0.95 | ok |
| Fixed:GreedyDOptimal | 200 | power20 | `~.` | rand | 0.182 |  | 0.95 | ok |
| Fixed:GreedyDOptimal | 50 | power50 | `~.` | rand | 0.444 |  | 0.95 | ok |
| Fixed:GreedyDOptimal | 200 | power50 | `~.` | rand | 0.458 |  | 0.95 | ok |
| Fixed:GreedyDOptimal | 50 | power80 | `~.` | rand | 0.682 |  | 0.95 | ok |
| Fixed:GreedyDOptimal | 200 | power80 | `~.` | rand | 0.728 |  | 0.95 | ok |
| Fixed:GreedyDOptimal | 50 | power20 | `~.` | wald | 0.166 | 0.942 | 0.9 | ok |
| Fixed:GreedyDOptimal | 200 | power20 | `~.` | wald | 0.174 | 0.958 | 0.938 | ok |
| Fixed:GreedyDOptimal | 50 | power50 | `~.` | wald | 0.442 | 0.948 | 0.9 | ok |
| Fixed:GreedyDOptimal | 200 | power50 | `~.` | wald | 0.46 | 0.958 | 0.938 | ok |
| Fixed:GreedyDOptimal | 50 | power80 | `~.` | wald | 0.684 | 0.95 | 0.9 | ok |
| Fixed:GreedyDOptimal | 200 | power80 | `~.` | wald | 0.742 | 0.958 | 0.938 | ok |
| Fixed:GreedyDOptimal | 50 | power20 | `~1` | rand | 0.182 |  | 0.95 | ok |
| Fixed:GreedyDOptimal | 200 | power20 | `~1` | rand | 0.148 |  | 0.95 | ok |
| Fixed:GreedyDOptimal | 50 | power50 | `~1` | rand | 0.422 |  | 0.95 | ok |
| Fixed:GreedyDOptimal | 200 | power50 | `~1` | rand | 0.42 |  | 0.95 | ok |
| Fixed:GreedyDOptimal | 50 | power80 | `~1` | rand | 0.666 |  | 0.95 | ok |
| Fixed:GreedyDOptimal | 200 | power80 | `~1` | rand | 0.72 |  | 0.95 | ok |
| Fixed:GreedyDOptimal | 50 | power20 | `~1` | wald | 0.134 | 0.968 | 0.9 | ok |
| Fixed:GreedyDOptimal | 200 | power20 | `~1` | wald | 0.11 | 0.982 | 0.938 | ok |
| Fixed:GreedyDOptimal | 50 | power50 | `~1` | wald | 0.348 | 0.966 | 0.9 | ok |
| Fixed:GreedyDOptimal | 200 | power50 | `~1` | wald | 0.354 | 0.978 | 0.938 | ok |
| Fixed:GreedyDOptimal | 50 | power80 | `~1` | wald | 0.606 | 0.966 | 0.9 | ok |
| Fixed:GreedyDOptimal | 200 | power80 | `~1` | wald | 0.644 | 0.978 | 0.938 | ok |
| Fixed:GreedyDOptimal@0.2 | 50 | power20 | `~.` | rand | 0.13 |  | 0.95 | ok |
| Fixed:GreedyDOptimal@0.2 | 200 | power20 | `~.` | rand | 0.138 |  | 0.95 | ok |
| Fixed:GreedyDOptimal@0.2 | 50 | power50 | `~.` | rand | 0.298 |  | 0.95 | ok |
| Fixed:GreedyDOptimal@0.2 | 200 | power50 | `~.` | rand | 0.304 |  | 0.95 | ok |
| Fixed:GreedyDOptimal@0.2 | 50 | power80 | `~.` | rand | 0.502 |  | 0.95 | ok |
| Fixed:GreedyDOptimal@0.2 | 200 | power80 | `~.` | rand | 0.564 |  | 0.95 | ok |
| Fixed:GreedyDOptimal@0.2 | 50 | power20 | `~.` | wald | 0.18 | 0.936 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 200 | power20 | `~.` | wald | 0.16 | 0.942 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 50 | power50 | `~.` | wald | 0.39 | 0.926 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 200 | power50 | `~.` | wald | 0.344 | 0.946 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 50 | power80 | `~.` | wald | 0.602 | 0.928 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 200 | power80 | `~.` | wald | 0.612 | 0.938 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 50 | power20 | `~1` | rand | 0.104 |  | 0.95 | ok |
| Fixed:GreedyDOptimal@0.2 | 200 | power20 | `~1` | rand | 0.134 |  | 0.95 | ok |
| Fixed:GreedyDOptimal@0.2 | 50 | power50 | `~1` | rand | 0.262 |  | 0.95 | ok |
| Fixed:GreedyDOptimal@0.2 | 200 | power50 | `~1` | rand | 0.298 |  | 0.95 | ok |
| Fixed:GreedyDOptimal@0.2 | 50 | power80 | `~1` | rand | 0.442 |  | 0.95 | ok |
| Fixed:GreedyDOptimal@0.2 | 200 | power80 | `~1` | rand | 0.55 |  | 0.95 | ok |
| Fixed:GreedyDOptimal@0.2 | 50 | power20 | `~1` | wald | 0.126 | 0.954 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 200 | power20 | `~1` | wald | 0.11 | 0.966 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 50 | power50 | `~1` | wald | 0.292 | 0.956 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 200 | power50 | `~1` | wald | 0.258 | 0.962 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 50 | power80 | `~1` | wald | 0.506 | 0.958 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 200 | power80 | `~1` | wald | 0.518 | 0.964 | 0.9 | ok |
| Fixed:iBCRD | 50 | power20 | `~.` | rand | 0.162 |  | 0.95 | ok |
| Fixed:iBCRD | 200 | power20 | `~.` | rand | 0.202 |  | 0.95 | ok |
| Fixed:iBCRD | 50 | power50 | `~.` | rand | 0.41 |  | 0.95 | ok |
| Fixed:iBCRD | 200 | power50 | `~.` | rand | 0.478 |  | 0.95 | ok |
| Fixed:iBCRD | 50 | power80 | `~.` | rand | 0.652 |  | 0.95 | ok |
| Fixed:iBCRD | 200 | power80 | `~.` | rand | 0.782 |  | 0.95 | ok |
| Fixed:iBCRD | 50 | power20 | `~.` | wald | 0.17 | 0.954 | 0.9 | ok |
| Fixed:iBCRD | 200 | power20 | `~.` | wald | 0.214 | 0.964 | 0.938 | ok |
| Fixed:iBCRD | 50 | power50 | `~.` | wald | 0.406 | 0.964 | 0.9 | ok |
| Fixed:iBCRD | 200 | power50 | `~.` | wald | 0.488 | 0.958 | 0.938 | ok |
| Fixed:iBCRD | 50 | power80 | `~.` | wald | 0.668 | 0.964 | 0.9 | ok |
| Fixed:iBCRD | 200 | power80 | `~.` | wald | 0.772 | 0.966 | 0.938 | ok |
| Fixed:iBCRD | 50 | power20 | `~1` | rand | 0.134 |  | 0.95 | ok |
| Fixed:iBCRD | 200 | power20 | `~1` | rand | 0.134 |  | 0.95 | ok |
| Fixed:iBCRD | 50 | power50 | `~1` | rand | 0.354 |  | 0.95 | ok |
| Fixed:iBCRD | 200 | power50 | `~1` | rand | 0.394 |  | 0.95 | ok |
| Fixed:iBCRD | 50 | power80 | `~1` | rand | 0.592 |  | 0.95 | ok |
| Fixed:iBCRD | 200 | power80 | `~1` | rand | 0.674 |  | 0.95 | ok |
| Fixed:iBCRD | 50 | power20 | `~1` | wald | 0.168 | 0.944 | 0.9 | ok |
| Fixed:iBCRD | 200 | power20 | `~1` | wald | 0.144 | 0.968 | 0.938 | ok |
| Fixed:iBCRD | 50 | power50 | `~1` | wald | 0.364 | 0.966 | 0.9 | ok |
| Fixed:iBCRD | 200 | power50 | `~1` | wald | 0.424 | 0.966 | 0.938 | ok |
| Fixed:iBCRD | 50 | power80 | `~1` | wald | 0.61 | 0.954 | 0.9 | ok |
| Fixed:iBCRD | 200 | power80 | `~1` | wald | 0.682 | 0.964 | 0.938 | ok |
| Fixed:iBCRD@0.2 | 50 | power20 | `~.` | rand | 0.126 |  | 0.95 | ok |
| Fixed:iBCRD@0.2 | 200 | power20 | `~.` | rand | 0.136 |  | 0.95 | ok |
| Fixed:iBCRD@0.2 | 50 | power50 | `~.` | rand | 0.26 |  | 0.95 | ok |
| Fixed:iBCRD@0.2 | 200 | power50 | `~.` | rand | 0.316 |  | 0.95 | ok |
| Fixed:iBCRD@0.2 | 50 | power80 | `~.` | rand | 0.432 |  | 0.95 | ok |
| Fixed:iBCRD@0.2 | 200 | power80 | `~.` | rand | 0.58 |  | 0.95 | ok |
| Fixed:iBCRD@0.2 | 50 | power20 | `~.` | wald | 0.174 | 0.942 | 0.9 | ok |
| Fixed:iBCRD@0.2 | 200 | power20 | `~.` | wald | 0.142 | 0.944 | 0.9 | ok |
| Fixed:iBCRD@0.2 | 50 | power50 | `~.` | wald | 0.336 | 0.936 | 0.9 | ok |
| Fixed:iBCRD@0.2 | 200 | power50 | `~.` | wald | 0.364 | 0.948 | 0.9 | ok |
| Fixed:iBCRD@0.2 | 50 | power80 | `~.` | wald | 0.546 | 0.922 | 0.9 | ok |
| Fixed:iBCRD@0.2 | 200 | power80 | `~.` | wald | 0.618 | 0.948 | 0.9 | ok |
| Fixed:iBCRD@0.2 | 50 | power20 | `~1` | rand | 0.094 |  | 0.95 | ok |
| Fixed:iBCRD@0.2 | 200 | power20 | `~1` | rand | 0.128 |  | 0.95 | ok |
| Fixed:iBCRD@0.2 | 50 | power50 | `~1` | rand | 0.198 |  | 0.95 | ok |
| Fixed:iBCRD@0.2 | 200 | power50 | `~1` | rand | 0.274 |  | 0.95 | ok |
| Fixed:iBCRD@0.2 | 50 | power80 | `~1` | rand | 0.388 |  | 0.95 | ok |
| Fixed:iBCRD@0.2 | 200 | power80 | `~1` | rand | 0.432 |  | 0.95 | ok |
| Fixed:iBCRD@0.2 | 50 | power20 | `~1` | wald | 0.164 | 0.95 | 0.9 | ok |
| Fixed:iBCRD@0.2 | 200 | power20 | `~1` | wald | 0.15 | 0.954 | 0.9 | ok |
| Fixed:iBCRD@0.2 | 50 | power50 | `~1` | wald | 0.334 | 0.946 | 0.9 | ok |
| Fixed:iBCRD@0.2 | 200 | power50 | `~1` | wald | 0.294 | 0.946 | 0.9 | ok |
| Fixed:iBCRD@0.2 | 50 | power80 | `~1` | wald | 0.528 | 0.934 | 0.9 | ok |
| Fixed:iBCRD@0.2 | 200 | power80 | `~1` | wald | 0.49 | 0.956 | 0.9 | ok |
| Fixed:MatchingGreedyPairSwitching | 50 | power20 | `~.` | rand | 0.206 |  | 0.95 | ok |
| Fixed:MatchingGreedyPairSwitching | 200 | power20 | `~.` | rand | 0.184 |  | 0.95 | ok |
| Fixed:MatchingGreedyPairSwitching | 50 | power50 | `~.` | rand | 0.418 |  | 0.95 | ok |
| Fixed:MatchingGreedyPairSwitching | 200 | power50 | `~.` | rand | 0.466 |  | 0.95 | ok |
| Fixed:MatchingGreedyPairSwitching | 50 | power80 | `~.` | rand | 0.682 |  | 0.95 | ok |
| Fixed:MatchingGreedyPairSwitching | 200 | power80 | `~.` | rand | 0.782 |  | 0.95 | ok |
| Fixed:MatchingGreedyPairSwitching | 50 | power20 | `~.` | wald | 0.198 | 0.95 | 0.9 | ok |
| Fixed:MatchingGreedyPairSwitching | 200 | power20 | `~.` | wald | 0.19 | 0.952 | 0.938 | ok |
| Fixed:MatchingGreedyPairSwitching | 50 | power50 | `~.` | wald | 0.434 | 0.942 | 0.9 | ok |
| Fixed:MatchingGreedyPairSwitching | 200 | power50 | `~.` | wald | 0.488 | 0.948 | 0.938 | ok |
| Fixed:MatchingGreedyPairSwitching | 50 | power80 | `~.` | wald | 0.704 | 0.94 | 0.9 | ok |
| Fixed:MatchingGreedyPairSwitching | 200 | power80 | `~.` | wald | 0.788 | 0.956 | 0.938 | ok |
| Fixed:MatchingGreedyPairSwitching | 50 | power20 | `~1` | rand | 0.2 |  | 0.95 | ok |
| Fixed:MatchingGreedyPairSwitching | 200 | power20 | `~1` | rand | 0.2 |  | 0.95 | ok |
| Fixed:MatchingGreedyPairSwitching | 50 | power50 | `~1` | rand | 0.412 |  | 0.95 | ok |
| Fixed:MatchingGreedyPairSwitching | 200 | power50 | `~1` | rand | 0.452 |  | 0.95 | ok |
| Fixed:MatchingGreedyPairSwitching | 50 | power80 | `~1` | rand | 0.644 |  | 0.95 | ok |
| Fixed:MatchingGreedyPairSwitching | 200 | power80 | `~1` | rand | 0.768 |  | 0.95 | ok |
| Fixed:MatchingGreedyPairSwitching | 50 | power20 | `~1` | wald | 0.16 | 0.962 | 0.9 | ok |
| Fixed:MatchingGreedyPairSwitching | 200 | power20 | `~1` | wald | 0.132 | 0.962 | 0.938 | ok |
| Fixed:MatchingGreedyPairSwitching | 50 | power50 | `~1` | wald | 0.362 | 0.964 | 0.9 | ok |
| Fixed:MatchingGreedyPairSwitching | 200 | power50 | `~1` | wald | 0.392 | 0.964 | 0.938 | ok |
| Fixed:MatchingGreedyPairSwitching | 50 | power80 | `~1` | wald | 0.626 | 0.964 | 0.9 | ok |
| Fixed:MatchingGreedyPairSwitching | 200 | power80 | `~1` | wald | 0.698 | 0.97 | 0.938 | ok |
| Fixed:Optimal | 50 | power20 | `~.` | wald | 0.168 | 0.958 | 0.9 | ok |
| Fixed:Optimal | 200 | power20 | `~.` | wald | 0.176 | 0.962 | 0.938 | ok |
| Fixed:Optimal | 50 | power50 | `~.` | wald | 0.396 | 0.96 | 0.9 | ok |
| Fixed:Optimal | 200 | power50 | `~.` | wald | 0.48 | 0.966 | 0.938 | ok |
| Fixed:Optimal | 50 | power80 | `~.` | wald | 0.678 | 0.952 | 0.9 | ok |
| Fixed:Optimal | 200 | power80 | `~.` | wald | 0.756 | 0.958 | 0.938 | ok |
| Fixed:Optimal | 50 | power20 | `~1` | wald | 0.124 | 0.974 | 0.9 | ok |
| Fixed:Optimal | 200 | power20 | `~1` | wald | 0.112 | 0.968 | 0.938 | ok |
| Fixed:Optimal | 50 | power50 | `~1` | wald | 0.324 | 0.974 | 0.9 | ok |
| Fixed:Optimal | 200 | power50 | `~1` | wald | 0.382 | 0.97 | 0.938 | ok |
| Fixed:Optimal | 50 | power80 | `~1` | wald | 0.604 | 0.968 | 0.9 | ok |
| Fixed:Optimal | 200 | power80 | `~1` | wald | 0.668 | 0.966 | 0.938 | ok |
| Fixed:Optimal@0.2 | 50 | power20 | `~.` | wald | 0.188 | 0.92 | 0.9 | ok |
| Fixed:Optimal@0.2 | 200 | power20 | `~.` | wald | 0.172 | 0.932 | 0.9 | ok |
| Fixed:Optimal@0.2 | 50 | power50 | `~.` | wald | 0.356 | 0.908 | 0.9 | ok |
| Fixed:Optimal@0.2 | 200 | power50 | `~.` | wald | 0.368 | 0.942 | 0.9 | ok |
| Fixed:Optimal@0.2 | 50 | power80 | `~.` | wald | 0.594 | 0.916 | 0.9 | ok |
| Fixed:Optimal@0.2 | 200 | power80 | `~.` | wald | 0.634 | 0.926 | 0.9 | ok |
| Fixed:Optimal@0.2 | 50 | power20 | `~1` | wald | 0.144 | 0.942 | 0.9 | ok |
| Fixed:Optimal@0.2 | 200 | power20 | `~1` | wald | 0.138 | 0.958 | 0.9 | ok |
| Fixed:Optimal@0.2 | 50 | power50 | `~1` | wald | 0.31 | 0.948 | 0.9 | ok |
| Fixed:Optimal@0.2 | 200 | power50 | `~1` | wald | 0.308 | 0.964 | 0.9 | ok |
| Fixed:Optimal@0.2 | 50 | power80 | `~1` | wald | 0.552 | 0.938 | 0.9 | ok |
| Fixed:Optimal@0.2 | 200 | power80 | `~1` | wald | 0.55 | 0.954 | 0.9 | ok |
| Fixed:OptimalBlocks | 50 | power20 | `~.` | rand | 0.176 |  | 0.95 | ok |
| Fixed:OptimalBlocks | 200 | power20 | `~.` | rand | 0.194 |  | 0.95 | ok |
| Fixed:OptimalBlocks | 50 | power50 | `~.` | rand | 0.432 |  | 0.95 | ok |
| Fixed:OptimalBlocks | 200 | power50 | `~.` | rand | 0.454 |  | 0.95 | ok |
| Fixed:OptimalBlocks | 50 | power80 | `~.` | rand | 0.654 |  | 0.95 | ok |
| Fixed:OptimalBlocks | 200 | power80 | `~.` | rand | 0.748 |  | 0.95 | ok |
| Fixed:OptimalBlocks | 50 | power20 | `~.` | wald | 0.184 | 0.948 | 0.9 | ok |
| Fixed:OptimalBlocks | 200 | power20 | `~.` | wald | 0.196 | 0.952 | 0.938 | ok |
| Fixed:OptimalBlocks | 50 | power50 | `~.` | wald | 0.434 | 0.942 | 0.9 | ok |
| Fixed:OptimalBlocks | 200 | power50 | `~.` | wald | 0.46 | 0.938 | 0.938 | ok |
| Fixed:OptimalBlocks | 50 | power80 | `~.` | wald | 0.652 | 0.932 | 0.9 | ok |
| Fixed:OptimalBlocks | 200 | power80 | `~.` | wald | 0.746 | 0.948 | 0.938 | ok |
| Fixed:OptimalBlocks | 50 | power20 | `~1` | rand | 0.158 |  | 0.95 | ok |
| Fixed:OptimalBlocks | 200 | power20 | `~1` | rand | 0.18 |  | 0.95 | ok |
| Fixed:OptimalBlocks | 50 | power50 | `~1` | rand | 0.402 |  | 0.95 | ok |
| Fixed:OptimalBlocks | 200 | power50 | `~1` | rand | 0.402 |  | 0.95 | ok |
| Fixed:OptimalBlocks | 50 | power80 | `~1` | rand | 0.618 |  | 0.95 | ok |
| Fixed:OptimalBlocks | 200 | power80 | `~1` | rand | 0.674 |  | 0.95 | ok |
| Fixed:OptimalBlocks | 50 | power20 | `~1` | wald | 0.156 | 0.954 | 0.9 | ok |
| Fixed:OptimalBlocks | 200 | power20 | `~1` | wald | 0.154 | 0.956 | 0.938 | ok |
| Fixed:OptimalBlocks | 50 | power50 | `~1` | wald | 0.386 | 0.962 | 0.9 | ok |
| Fixed:OptimalBlocks | 200 | power50 | `~1` | wald | 0.364 | 0.958 | 0.938 | ok |
| Fixed:OptimalBlocks | 50 | power80 | `~1` | wald | 0.6 | 0.962 | 0.9 | ok |
| Fixed:OptimalBlocks | 200 | power80 | `~1` | wald | 0.648 | 0.964 | 0.938 | ok |
| Fixed:OptimalBlocks@0.2 | 50 | power20 | `~.` | rand | 0.122 |  | 0.95 | ok |
| Fixed:OptimalBlocks@0.2 | 200 | power20 | `~.` | rand | 0.146 |  | 0.95 | ok |
| Fixed:OptimalBlocks@0.2 | 50 | power50 | `~.` | rand | 0.27 |  | 0.95 | ok |
| Fixed:OptimalBlocks@0.2 | 200 | power50 | `~.` | rand | 0.33 |  | 0.95 | ok |
| Fixed:OptimalBlocks@0.2 | 50 | power80 | `~.` | rand | 0.454 |  | 0.95 | ok |
| Fixed:OptimalBlocks@0.2 | 200 | power80 | `~.` | rand | 0.546 |  | 0.95 | ok |
| Fixed:OptimalBlocks@0.2 | 50 | power20 | `~.` | wald | 0.184 | 0.95 | 0.9 | ok |
| Fixed:OptimalBlocks@0.2 | 200 | power20 | `~.` | wald | 0.138 | 0.948 | 0.9 | ok |
| Fixed:OptimalBlocks@0.2 | 50 | power50 | `~.` | wald | 0.37 | 0.946 | 0.9 | ok |
| Fixed:OptimalBlocks@0.2 | 200 | power50 | `~.` | wald | 0.348 | 0.95 | 0.9 | ok |
| Fixed:OptimalBlocks@0.2 | 50 | power80 | `~.` | wald | 0.584 | 0.936 | 0.9 | ok |
| Fixed:OptimalBlocks@0.2 | 200 | power80 | `~.` | wald | 0.58 | 0.946 | 0.9 | ok |
| Fixed:OptimalBlocks@0.2 | 50 | power20 | `~1` | rand | 0.098 |  | 0.95 | ok |
| Fixed:OptimalBlocks@0.2 | 200 | power20 | `~1` | rand | 0.124 |  | 0.95 | ok |
| Fixed:OptimalBlocks@0.2 | 50 | power50 | `~1` | rand | 0.248 |  | 0.95 | ok |
| Fixed:OptimalBlocks@0.2 | 200 | power50 | `~1` | rand | 0.302 |  | 0.95 | ok |
| Fixed:OptimalBlocks@0.2 | 50 | power80 | `~1` | rand | 0.426 |  | 0.95 | ok |
| Fixed:OptimalBlocks@0.2 | 200 | power80 | `~1` | rand | 0.51 |  | 0.95 | ok |
| Fixed:OptimalBlocks@0.2 | 50 | power20 | `~1` | wald | 0.146 | 0.948 | 0.9 | ok |
| Fixed:OptimalBlocks@0.2 | 200 | power20 | `~1` | wald | 0.112 | 0.966 | 0.9 | ok |
| Fixed:OptimalBlocks@0.2 | 50 | power50 | `~1` | wald | 0.348 | 0.952 | 0.9 | ok |
| Fixed:OptimalBlocks@0.2 | 200 | power50 | `~1` | wald | 0.304 | 0.964 | 0.9 | ok |
| Fixed:OptimalBlocks@0.2 | 50 | power80 | `~1` | wald | 0.546 | 0.944 | 0.9 | ok |
| Fixed:OptimalBlocks@0.2 | 200 | power80 | `~1` | wald | 0.522 | 0.964 | 0.9 | ok |
| Fixed:Rerandomization | 50 | power20 | `~.` | rand | 0.18 |  | 0.95 | ok |
| Fixed:Rerandomization | 200 | power20 | `~.` | rand | 0.196 |  | 0.95 | ok |
| Fixed:Rerandomization | 50 | power50 | `~.` | rand | 0.418 |  | 0.95 | ok |
| Fixed:Rerandomization | 200 | power50 | `~.` | rand | 0.472 |  | 0.95 | ok |
| Fixed:Rerandomization | 50 | power80 | `~.` | rand | 0.67 |  | 0.95 | ok |
| Fixed:Rerandomization | 200 | power80 | `~.` | rand | 0.76 |  | 0.95 | ok |
| Fixed:Rerandomization | 50 | power20 | `~.` | wald | 0.17 | 0.954 | 0.9 | ok |
| Fixed:Rerandomization | 200 | power20 | `~.` | wald | 0.206 | 0.942 | 0.938 | ok |
| Fixed:Rerandomization | 50 | power50 | `~.` | wald | 0.426 | 0.956 | 0.9 | ok |
| Fixed:Rerandomization | 200 | power50 | `~.` | wald | 0.472 | 0.942 | 0.938 | ok |
| Fixed:Rerandomization | 50 | power80 | `~.` | wald | 0.666 | 0.958 | 0.9 | ok |
| Fixed:Rerandomization | 200 | power80 | `~.` | wald | 0.768 | 0.952 | 0.938 | ok |
| Fixed:Rerandomization | 50 | power20 | `~1` | rand | 0.162 |  | 0.95 | ok |
| Fixed:Rerandomization | 200 | power20 | `~1` | rand | 0.17 |  | 0.95 | ok |
| Fixed:Rerandomization | 50 | power50 | `~1` | rand | 0.38 |  | 0.95 | ok |
| Fixed:Rerandomization | 200 | power50 | `~1` | rand | 0.432 |  | 0.95 | ok |
| Fixed:Rerandomization | 50 | power80 | `~1` | rand | 0.642 |  | 0.95 | ok |
| Fixed:Rerandomization | 200 | power80 | `~1` | rand | 0.724 |  | 0.95 | ok |
| Fixed:Rerandomization | 50 | power20 | `~1` | wald | 0.138 | 0.96 | 0.9 | ok |
| Fixed:Rerandomization | 200 | power20 | `~1` | wald | 0.142 | 0.966 | 0.938 | ok |
| Fixed:Rerandomization | 50 | power50 | `~1` | wald | 0.346 | 0.962 | 0.9 | ok |
| Fixed:Rerandomization | 200 | power50 | `~1` | wald | 0.382 | 0.964 | 0.938 | ok |
| Fixed:Rerandomization | 50 | power80 | `~1` | wald | 0.602 | 0.962 | 0.9 | ok |
| Fixed:Rerandomization | 200 | power80 | `~1` | wald | 0.7 | 0.968 | 0.938 | ok |
| Fixed:Rerandomization@0.2 | 50 | power20 | `~.` | rand | 0.114 |  | 0.95 | ok |
| Fixed:Rerandomization@0.2 | 200 | power20 | `~.` | rand | 0.132 |  | 0.95 | ok |
| Fixed:Rerandomization@0.2 | 50 | power50 | `~.` | rand | 0.268 |  | 0.95 | ok |
| Fixed:Rerandomization@0.2 | 200 | power50 | `~.` | rand | 0.298 |  | 0.95 | ok |
| Fixed:Rerandomization@0.2 | 50 | power80 | `~.` | rand | 0.494 |  | 0.95 | ok |
| Fixed:Rerandomization@0.2 | 200 | power80 | `~.` | rand | 0.518 |  | 0.95 | ok |
| Fixed:Rerandomization@0.2 | 50 | power20 | `~.` | wald | 0.164 | 0.934 | 0.9 | ok |
| Fixed:Rerandomization@0.2 | 200 | power20 | `~.` | wald | 0.15 | 0.952 | 0.9 | ok |
| Fixed:Rerandomization@0.2 | 50 | power50 | `~.` | wald | 0.378 | 0.946 | 0.9 | ok |
| Fixed:Rerandomization@0.2 | 200 | power50 | `~.` | wald | 0.33 | 0.952 | 0.9 | ok |
| Fixed:Rerandomization@0.2 | 50 | power80 | `~.` | wald | 0.574 | 0.932 | 0.9 | ok |
| Fixed:Rerandomization@0.2 | 200 | power80 | `~.` | wald | 0.542 | 0.934 | 0.9 | ok |
| Fixed:Rerandomization@0.2 | 50 | power20 | `~1` | rand | 0.11 |  | 0.95 | ok |
| Fixed:Rerandomization@0.2 | 200 | power20 | `~1` | rand | 0.12 |  | 0.95 | ok |
| Fixed:Rerandomization@0.2 | 50 | power50 | `~1` | rand | 0.252 |  | 0.95 | ok |
| Fixed:Rerandomization@0.2 | 200 | power50 | `~1` | rand | 0.282 |  | 0.95 | ok |
| Fixed:Rerandomization@0.2 | 50 | power80 | `~1` | rand | 0.434 |  | 0.95 | ok |
| Fixed:Rerandomization@0.2 | 200 | power80 | `~1` | rand | 0.488 |  | 0.95 | ok |
| Fixed:Rerandomization@0.2 | 50 | power20 | `~1` | wald | 0.128 | 0.958 | 0.9 | ok |
| Fixed:Rerandomization@0.2 | 200 | power20 | `~1` | wald | 0.118 | 0.958 | 0.9 | ok |
| Fixed:Rerandomization@0.2 | 50 | power50 | `~1` | wald | 0.33 | 0.962 | 0.9 | ok |
| Fixed:Rerandomization@0.2 | 200 | power50 | `~1` | wald | 0.278 | 0.966 | 0.9 | ok |
| Fixed:Rerandomization@0.2 | 50 | power80 | `~1` | wald | 0.532 | 0.958 | 0.9 | ok |
| Fixed:Rerandomization@0.2 | 200 | power80 | `~1` | wald | 0.478 | 0.958 | 0.9 | ok |
| SeqOneByOne:Atkinson | 50 | power20 | `~.` | rand | 0.196 |  | 0.95 | ok |
| SeqOneByOne:Atkinson | 200 | power20 | `~.` | rand | 0.176 |  | 0.95 | ok |
| SeqOneByOne:Atkinson | 50 | power50 | `~.` | rand | 0.42 |  | 0.95 | ok |
| SeqOneByOne:Atkinson | 200 | power50 | `~.` | rand | 0.42 |  | 0.95 | ok |
| SeqOneByOne:Atkinson | 50 | power80 | `~.` | rand | 0.684 |  | 0.95 | ok |
| SeqOneByOne:Atkinson | 200 | power80 | `~.` | rand | 0.712 |  | 0.95 | ok |
| SeqOneByOne:Atkinson | 50 | power20 | `~.` | wald | 0.174 | 0.95 | 0.9 | ok |
| SeqOneByOne:Atkinson | 200 | power20 | `~.` | wald | 0.18 | 0.954 | 0.938 | ok |
| SeqOneByOne:Atkinson | 50 | power50 | `~.` | wald | 0.4 | 0.94 | 0.9 | ok |
| SeqOneByOne:Atkinson | 200 | power50 | `~.` | wald | 0.434 | 0.96 | 0.938 | ok |
| SeqOneByOne:Atkinson | 50 | power80 | `~.` | wald | 0.702 | 0.932 | 0.9 | ok |
| SeqOneByOne:Atkinson | 200 | power80 | `~.` | wald | 0.724 | 0.964 | 0.938 | ok |
| SeqOneByOne:Atkinson | 50 | power20 | `~1` | rand | 0.178 |  | 0.95 | ok |
| SeqOneByOne:Atkinson | 200 | power20 | `~1` | rand | 0.174 |  | 0.95 | ok |
| SeqOneByOne:Atkinson | 50 | power50 | `~1` | rand | 0.406 |  | 0.95 | ok |
| SeqOneByOne:Atkinson | 200 | power50 | `~1` | rand | 0.408 |  | 0.95 | ok |
| SeqOneByOne:Atkinson | 50 | power80 | `~1` | rand | 0.666 |  | 0.95 | ok |
| SeqOneByOne:Atkinson | 200 | power80 | `~1` | rand | 0.704 |  | 0.95 | ok |
| SeqOneByOne:Atkinson | 50 | power20 | `~1` | wald | 0.146 | 0.976 | 0.9 | ok |
| SeqOneByOne:Atkinson | 200 | power20 | `~1` | wald | 0.138 | 0.976 | 0.938 | ok |
| SeqOneByOne:Atkinson | 50 | power50 | `~1` | wald | 0.366 | 0.964 | 0.9 | ok |
| SeqOneByOne:Atkinson | 200 | power50 | `~1` | wald | 0.344 | 0.974 | 0.938 | ok |
| SeqOneByOne:Atkinson | 50 | power80 | `~1` | wald | 0.606 | 0.958 | 0.9 | ok |
| SeqOneByOne:Atkinson | 200 | power80 | `~1` | wald | 0.636 | 0.972 | 0.938 | ok |
| SeqOneByOne:Bernoulli | 50 | power20 | `~.` | rand | 0.212 |  | 0.95 | ok |
| SeqOneByOne:Bernoulli | 200 | power20 | `~.` | rand | 0.19 |  | 0.95 | ok |
| SeqOneByOne:Bernoulli | 50 | power50 | `~.` | rand | 0.41 |  | 0.95 | ok |
| SeqOneByOne:Bernoulli | 200 | power50 | `~.` | rand | 0.456 |  | 0.95 | ok |
| SeqOneByOne:Bernoulli | 50 | power80 | `~.` | rand | 0.642 |  | 0.95 | ok |
| SeqOneByOne:Bernoulli | 200 | power80 | `~.` | rand | 0.758 |  | 0.95 | ok |
| SeqOneByOne:Bernoulli | 50 | power20 | `~.` | wald | 0.2 | 0.946 | 0.9 | ok |
| SeqOneByOne:Bernoulli | 200 | power20 | `~.` | wald | 0.21 | 0.956 | 0.938 | ok |
| SeqOneByOne:Bernoulli | 50 | power50 | `~.` | wald | 0.402 | 0.932 | 0.9 | ok |
| SeqOneByOne:Bernoulli | 200 | power50 | `~.` | wald | 0.482 | 0.954 | 0.938 | ok |
| SeqOneByOne:Bernoulli | 50 | power80 | `~.` | wald | 0.652 | 0.93 | 0.9 | ok |
| SeqOneByOne:Bernoulli | 200 | power80 | `~.` | wald | 0.768 | 0.954 | 0.938 | ok |
| SeqOneByOne:Bernoulli | 50 | power20 | `~1` | rand | 0.166 |  | 0.95 | ok |
| SeqOneByOne:Bernoulli | 200 | power20 | `~1` | rand | 0.168 |  | 0.95 | ok |
| SeqOneByOne:Bernoulli | 50 | power50 | `~1` | rand | 0.348 |  | 0.95 | ok |
| SeqOneByOne:Bernoulli | 200 | power50 | `~1` | rand | 0.388 |  | 0.95 | ok |
| SeqOneByOne:Bernoulli | 50 | power80 | `~1` | rand | 0.602 |  | 0.95 | ok |
| SeqOneByOne:Bernoulli | 200 | power80 | `~1` | rand | 0.64 |  | 0.95 | ok |
| SeqOneByOne:Bernoulli | 50 | power20 | `~1` | wald | 0.162 | 0.946 | 0.9 | ok |
| SeqOneByOne:Bernoulli | 200 | power20 | `~1` | wald | 0.184 | 0.944 | 0.938 | ok |
| SeqOneByOne:Bernoulli | 50 | power50 | `~1` | wald | 0.346 | 0.954 | 0.9 | ok |
| SeqOneByOne:Bernoulli | 200 | power50 | `~1` | wald | 0.402 | 0.946 | 0.938 | ok |
| SeqOneByOne:Bernoulli | 50 | power80 | `~1` | wald | 0.594 | 0.936 | 0.9 | ok |
| SeqOneByOne:Bernoulli | 200 | power80 | `~1` | wald | 0.662 | 0.944 | 0.938 | ok |
| SeqOneByOne:Bernoulli@0.2 | 50 | power20 | `~.` | rand | 0.132 |  | 0.95 | ok |
| SeqOneByOne:Bernoulli@0.2 | 200 | power20 | `~.` | rand | 0.146 |  | 0.95 | ok |
| SeqOneByOne:Bernoulli@0.2 | 50 | power50 | `~.` | rand | 0.27 |  | 0.95 | ok |
| SeqOneByOne:Bernoulli@0.2 | 200 | power50 | `~.` | rand | 0.324 |  | 0.95 | ok |
| SeqOneByOne:Bernoulli@0.2 | 50 | power80 | `~.` | rand | 0.416 |  | 0.95 | ok |
| SeqOneByOne:Bernoulli@0.2 | 200 | power80 | `~.` | rand | 0.582 |  | 0.95 | ok |
| SeqOneByOne:Bernoulli@0.2 | 50 | power20 | `~.` | wald | 0.19 | 0.91 | 0.9 | ok |
| SeqOneByOne:Bernoulli@0.2 | 200 | power20 | `~.` | wald | 0.178 | 0.956 | 0.9 | ok |
| SeqOneByOne:Bernoulli@0.2 | 50 | power50 | `~.` | wald | 0.356 | 0.902 | 0.9 | ok |
| SeqOneByOne:Bernoulli@0.2 | 200 | power50 | `~.` | wald | 0.384 | 0.952 | 0.9 | ok |
| SeqOneByOne:Bernoulli@0.2 | 50 | power80 | `~.` | wald | 0.558 | 0.886 | 0.9 | ok |
| SeqOneByOne:Bernoulli@0.2 | 200 | power80 | `~.` | wald | 0.628 | 0.952 | 0.9 | ok |
| SeqOneByOne:Bernoulli@0.2 | 50 | power20 | `~1` | rand | 0.106 |  | 0.95 | ok |
| SeqOneByOne:Bernoulli@0.2 | 200 | power20 | `~1` | rand | 0.13 |  | 0.95 | ok |
| SeqOneByOne:Bernoulli@0.2 | 50 | power50 | `~1` | rand | 0.228 |  | 0.95 | ok |
| SeqOneByOne:Bernoulli@0.2 | 200 | power50 | `~1` | rand | 0.282 |  | 0.95 | ok |
| SeqOneByOne:Bernoulli@0.2 | 50 | power80 | `~1` | rand | 0.39 |  | 0.95 | ok |
| SeqOneByOne:Bernoulli@0.2 | 200 | power80 | `~1` | rand | 0.47 |  | 0.95 | ok |
| SeqOneByOne:Bernoulli@0.2 | 50 | power20 | `~1` | wald | 0.154 | 0.92 | 0.9 | ok |
| SeqOneByOne:Bernoulli@0.2 | 200 | power20 | `~1` | wald | 0.152 | 0.946 | 0.9 | ok |
| SeqOneByOne:Bernoulli@0.2 | 50 | power50 | `~1` | wald | 0.35 | 0.91 | 0.9 | ok |
| SeqOneByOne:Bernoulli@0.2 | 200 | power50 | `~1` | wald | 0.33 | 0.938 | 0.9 | ok |
| SeqOneByOne:Bernoulli@0.2 | 50 | power80 | `~1` | wald | 0.532 | 0.916 | 0.9 | ok |
| SeqOneByOne:Bernoulli@0.2 | 200 | power80 | `~1` | wald | 0.528 | 0.94 | 0.9 | ok |
| SeqOneByOne:Efron | 50 | power20 | `~.` | rand | 0.18 |  | 0.95 | ok |
| SeqOneByOne:Efron | 200 | power20 | `~.` | rand | 0.176 |  | 0.95 | ok |
| SeqOneByOne:Efron | 50 | power50 | `~.` | rand | 0.406 |  | 0.95 | ok |
| SeqOneByOne:Efron | 200 | power50 | `~.` | rand | 0.484 |  | 0.95 | ok |
| SeqOneByOne:Efron | 50 | power80 | `~.` | rand | 0.652 |  | 0.95 | ok |
| SeqOneByOne:Efron | 200 | power80 | `~.` | rand | 0.748 |  | 0.95 | ok |
| SeqOneByOne:Efron | 50 | power20 | `~.` | wald | 0.174 | 0.934 | 0.9 | ok |
| SeqOneByOne:Efron | 200 | power20 | `~.` | wald | 0.17 | 0.956 | 0.938 | ok |
| SeqOneByOne:Efron | 50 | power50 | `~.` | wald | 0.42 | 0.932 | 0.9 | ok |
| SeqOneByOne:Efron | 200 | power50 | `~.` | wald | 0.488 | 0.96 | 0.938 | ok |
| SeqOneByOne:Efron | 50 | power80 | `~.` | wald | 0.658 | 0.946 | 0.9 | ok |
| SeqOneByOne:Efron | 200 | power80 | `~.` | wald | 0.764 | 0.958 | 0.938 | ok |
| SeqOneByOne:Efron | 50 | power20 | `~1` | rand | 0.144 |  | 0.95 | ok |
| SeqOneByOne:Efron | 200 | power20 | `~1` | rand | 0.156 |  | 0.95 | ok |
| SeqOneByOne:Efron | 50 | power50 | `~1` | rand | 0.35 |  | 0.95 | ok |
| SeqOneByOne:Efron | 200 | power50 | `~1` | rand | 0.38 |  | 0.95 | ok |
| SeqOneByOne:Efron | 50 | power80 | `~1` | rand | 0.616 |  | 0.95 | ok |
| SeqOneByOne:Efron | 200 | power80 | `~1` | rand | 0.654 |  | 0.95 | ok |
| SeqOneByOne:Efron | 50 | power20 | `~1` | wald | 0.154 | 0.952 | 0.9 | ok |
| SeqOneByOne:Efron | 200 | power20 | `~1` | wald | 0.16 | 0.95 | 0.938 | ok |
| SeqOneByOne:Efron | 50 | power50 | `~1` | wald | 0.356 | 0.956 | 0.9 | ok |
| SeqOneByOne:Efron | 200 | power50 | `~1` | wald | 0.39 | 0.952 | 0.938 | ok |
| SeqOneByOne:Efron | 50 | power80 | `~1` | wald | 0.616 | 0.956 | 0.9 | ok |
| SeqOneByOne:Efron | 200 | power80 | `~1` | wald | 0.672 | 0.946 | 0.938 | ok |
| SeqOneByOne:iBCRD | 50 | power20 | `~.` | rand | 0.2 |  | 0.95 | ok |
| SeqOneByOne:iBCRD | 200 | power20 | `~.` | rand | 0.172 |  | 0.95 | ok |
| SeqOneByOne:iBCRD | 50 | power50 | `~.` | rand | 0.426 |  | 0.95 | ok |
| SeqOneByOne:iBCRD | 200 | power50 | `~.` | rand | 0.454 |  | 0.95 | ok |
| SeqOneByOne:iBCRD | 50 | power80 | `~.` | rand | 0.678 |  | 0.95 | ok |
| SeqOneByOne:iBCRD | 200 | power80 | `~.` | rand | 0.764 |  | 0.95 | ok |
| SeqOneByOne:iBCRD | 50 | power20 | `~.` | wald | 0.2 | 0.964 | 0.9 | ok |
| SeqOneByOne:iBCRD | 200 | power20 | `~.` | wald | 0.17 | 0.95 | 0.938 | ok |
| SeqOneByOne:iBCRD | 50 | power50 | `~.` | wald | 0.424 | 0.956 | 0.9 | ok |
| SeqOneByOne:iBCRD | 200 | power50 | `~.` | wald | 0.468 | 0.944 | 0.938 | ok |
| SeqOneByOne:iBCRD | 50 | power80 | `~.` | wald | 0.656 | 0.958 | 0.9 | ok |
| SeqOneByOne:iBCRD | 200 | power80 | `~.` | wald | 0.77 | 0.948 | 0.938 | ok |
| SeqOneByOne:iBCRD | 50 | power20 | `~1` | rand | 0.16 |  | 0.95 | ok |
| SeqOneByOne:iBCRD | 200 | power20 | `~1` | rand | 0.142 |  | 0.95 | ok |
| SeqOneByOne:iBCRD | 50 | power50 | `~1` | rand | 0.366 |  | 0.95 | ok |
| SeqOneByOne:iBCRD | 200 | power50 | `~1` | rand | 0.366 |  | 0.95 | ok |
| SeqOneByOne:iBCRD | 50 | power80 | `~1` | rand | 0.626 |  | 0.95 | ok |
| SeqOneByOne:iBCRD | 200 | power80 | `~1` | rand | 0.638 |  | 0.95 | ok |
| SeqOneByOne:iBCRD | 50 | power20 | `~1` | wald | 0.166 | 0.96 | 0.9 | ok |
| SeqOneByOne:iBCRD | 200 | power20 | `~1` | wald | 0.158 | 0.948 | 0.938 | ok |
| SeqOneByOne:iBCRD | 50 | power50 | `~1` | wald | 0.37 | 0.96 | 0.9 | ok |
| SeqOneByOne:iBCRD | 200 | power50 | `~1` | wald | 0.38 | 0.956 | 0.938 | ok |
| SeqOneByOne:iBCRD | 50 | power80 | `~1` | wald | 0.634 | 0.952 | 0.9 | ok |
| SeqOneByOne:iBCRD | 200 | power80 | `~1` | wald | 0.656 | 0.95 | 0.938 | ok |
| SeqOneByOne:iBCRD@0.2 | 50 | power20 | `~.` | rand | 0.116 |  | 0.95 | ok |
| SeqOneByOne:iBCRD@0.2 | 200 | power20 | `~.` | rand | 0.164 |  | 0.95 | ok |
| SeqOneByOne:iBCRD@0.2 | 50 | power50 | `~.` | rand | 0.228 |  | 0.95 | ok |
| SeqOneByOne:iBCRD@0.2 | 200 | power50 | `~.` | rand | 0.35 |  | 0.95 | ok |
| SeqOneByOne:iBCRD@0.2 | 50 | power80 | `~.` | rand | 0.416 |  | 0.95 | ok |
| SeqOneByOne:iBCRD@0.2 | 200 | power80 | `~.` | rand | 0.592 |  | 0.95 | ok |
| SeqOneByOne:iBCRD@0.2 | 50 | power20 | `~.` | wald | 0.184 | 0.904 | 0.9 | ok |
| SeqOneByOne:iBCRD@0.2 | 200 | power20 | `~.` | wald | 0.184 | 0.934 | 0.9 | ok |
| SeqOneByOne:iBCRD@0.2 | 50 | power50 | `~.` | wald | 0.35 | 0.892 | 0.9 | ok |
| SeqOneByOne:iBCRD@0.2 | 200 | power50 | `~.` | wald | 0.384 | 0.952 | 0.9 | ok |
| SeqOneByOne:iBCRD@0.2 | 50 | power80 | `~.` | wald | 0.534 | 0.902 | 0.9 | ok |
| SeqOneByOne:iBCRD@0.2 | 200 | power80 | `~.` | wald | 0.63 | 0.948 | 0.9 | ok |
| SeqOneByOne:iBCRD@0.2 | 50 | power20 | `~1` | rand | 0.116 |  | 0.95 | ok |
| SeqOneByOne:iBCRD@0.2 | 200 | power20 | `~1` | rand | 0.136 |  | 0.95 | ok |
| SeqOneByOne:iBCRD@0.2 | 50 | power50 | `~1` | rand | 0.22 |  | 0.95 | ok |
| SeqOneByOne:iBCRD@0.2 | 200 | power50 | `~1` | rand | 0.29 |  | 0.95 | ok |
| SeqOneByOne:iBCRD@0.2 | 50 | power80 | `~1` | rand | 0.37 |  | 0.95 | ok |
| SeqOneByOne:iBCRD@0.2 | 200 | power80 | `~1` | rand | 0.506 |  | 0.95 | ok |
| SeqOneByOne:iBCRD@0.2 | 50 | power20 | `~1` | wald | 0.176 | 0.924 | 0.9 | ok |
| SeqOneByOne:iBCRD@0.2 | 200 | power20 | `~1` | wald | 0.174 | 0.952 | 0.9 | ok |
| SeqOneByOne:iBCRD@0.2 | 50 | power50 | `~1` | wald | 0.322 | 0.906 | 0.9 | ok |
| SeqOneByOne:iBCRD@0.2 | 200 | power50 | `~1` | wald | 0.344 | 0.958 | 0.9 | ok |
| SeqOneByOne:iBCRD@0.2 | 50 | power80 | `~1` | wald | 0.522 | 0.908 | 0.9 | ok |
| SeqOneByOne:iBCRD@0.2 | 200 | power80 | `~1` | wald | 0.536 | 0.952 | 0.9 | ok |
| SeqOneByOne:KK14 | 50 | power20 | `~.` | rand | 0.17 |  | 0.95 | ok |
| SeqOneByOne:KK14 | 200 | power20 | `~.` | rand | 0.184 |  | 0.95 | ok |
| SeqOneByOne:KK14 | 50 | power50 | `~.` | rand | 0.38 |  | 0.95 | ok |
| SeqOneByOne:KK14 | 200 | power50 | `~.` | rand | 0.482 |  | 0.95 | ok |
| SeqOneByOne:KK14 | 50 | power80 | `~.` | rand | 0.648 |  | 0.95 | ok |
| SeqOneByOne:KK14 | 200 | power80 | `~.` | rand | 0.772 |  | 0.95 | ok |
| SeqOneByOne:KK14 | 50 | power20 | `~.` | wald | 0.138 | 0.972 | 0.9 | ok |
| SeqOneByOne:KK14 | 200 | power20 | `~.` | wald | 0.178 | 0.964 | 0.938 | ok |
| SeqOneByOne:KK14 | 50 | power50 | `~.` | wald | 0.326 | 0.974 | 0.9 | ok |
| SeqOneByOne:KK14 | 200 | power50 | `~.` | wald | 0.474 | 0.97 | 0.938 | ok |
| SeqOneByOne:KK14 | 50 | power80 | `~.` | wald | 0.596 | 0.97 | 0.9 | ok |
| SeqOneByOne:KK14 | 200 | power80 | `~.` | wald | 0.772 | 0.966 | 0.938 | ok |
| SeqOneByOne:KK14 | 50 | power20 | `~1` | rand | 0.166 |  | 0.95 | ok |
| SeqOneByOne:KK14 | 200 | power20 | `~1` | rand | 0.18 |  | 0.95 | ok |
| SeqOneByOne:KK14 | 50 | power50 | `~1` | rand | 0.35 |  | 0.95 | ok |
| SeqOneByOne:KK14 | 200 | power50 | `~1` | rand | 0.428 |  | 0.95 | ok |
| SeqOneByOne:KK14 | 50 | power80 | `~1` | rand | 0.612 |  | 0.95 | ok |
| SeqOneByOne:KK14 | 200 | power80 | `~1` | rand | 0.728 |  | 0.95 | ok |
| SeqOneByOne:KK14 | 50 | power20 | `~1` | wald | 0.152 | 0.956 | 0.9 | ok |
| SeqOneByOne:KK14 | 200 | power20 | `~1` | wald | 0.192 | 0.962 | 0.938 | ok |
| SeqOneByOne:KK14 | 50 | power50 | `~1` | wald | 0.324 | 0.954 | 0.9 | ok |
| SeqOneByOne:KK14 | 200 | power50 | `~1` | wald | 0.448 | 0.964 | 0.938 | ok |
| SeqOneByOne:KK14 | 50 | power80 | `~1` | wald | 0.588 | 0.964 | 0.9 | ok |
| SeqOneByOne:KK14 | 200 | power80 | `~1` | wald | 0.74 | 0.964 | 0.938 | ok |
| SeqOneByOne:KK21 | 50 | power20 | `~.` | rand | 0.148 |  | 0.95 | ok |
| SeqOneByOne:KK21 | 200 | power20 | `~.` | rand | 0.2 |  | 0.95 | ok |
| SeqOneByOne:KK21 | 50 | power50 | `~.` | rand | 0.382 |  | 0.95 | ok |
| SeqOneByOne:KK21 | 200 | power50 | `~.` | rand | 0.472 |  | 0.95 | ok |
| SeqOneByOne:KK21 | 50 | power80 | `~.` | rand | 0.662 |  | 0.95 | ok |
| SeqOneByOne:KK21 | 200 | power80 | `~.` | rand | 0.78 |  | 0.95 | ok |
| SeqOneByOne:KK21 | 50 | power20 | `~.` | wald | 0.12 | 0.968 | 0.9 | ok |
| SeqOneByOne:KK21 | 200 | power20 | `~.` | wald | 0.19 | 0.948 | 0.938 | ok |
| SeqOneByOne:KK21 | 50 | power50 | `~.` | wald | 0.326 | 0.97 | 0.9 | ok |
| SeqOneByOne:KK21 | 200 | power50 | `~.` | wald | 0.458 | 0.96 | 0.938 | ok |
| SeqOneByOne:KK21 | 50 | power80 | `~.` | wald | 0.628 | 0.974 | 0.9 | ok |
| SeqOneByOne:KK21 | 200 | power80 | `~.` | wald | 0.774 | 0.952 | 0.938 | ok |
| SeqOneByOne:KK21 | 50 | power20 | `~1` | rand | 0.13 |  | 0.95 | ok |
| SeqOneByOne:KK21 | 200 | power20 | `~1` | rand | 0.18 |  | 0.95 | ok |
| SeqOneByOne:KK21 | 50 | power50 | `~1` | rand | 0.36 |  | 0.95 | ok |
| SeqOneByOne:KK21 | 200 | power50 | `~1` | rand | 0.444 |  | 0.95 | ok |
| SeqOneByOne:KK21 | 50 | power80 | `~1` | rand | 0.608 |  | 0.95 | ok |
| SeqOneByOne:KK21 | 200 | power80 | `~1` | rand | 0.732 |  | 0.95 | ok |
| SeqOneByOne:KK21 | 50 | power20 | `~1` | wald | 0.134 | 0.958 | 0.9 | ok |
| SeqOneByOne:KK21 | 200 | power20 | `~1` | wald | 0.188 | 0.95 | 0.938 | ok |
| SeqOneByOne:KK21 | 50 | power50 | `~1` | wald | 0.342 | 0.962 | 0.9 | ok |
| SeqOneByOne:KK21 | 200 | power50 | `~1` | wald | 0.45 | 0.952 | 0.938 | ok |
| SeqOneByOne:KK21 | 50 | power80 | `~1` | wald | 0.6 | 0.956 | 0.9 | ok |
| SeqOneByOne:KK21 | 200 | power80 | `~1` | wald | 0.736 | 0.954 | 0.938 | ok |
| SeqOneByOne:KK21stepwise | 50 | power20 | `~.` | rand | 0.128 |  | 0.95 | ok |
| SeqOneByOne:KK21stepwise | 200 | power20 | `~.` | rand | 0.186 |  | 0.95 | ok |
| SeqOneByOne:KK21stepwise | 50 | power50 | `~.` | rand | 0.386 |  | 0.95 | ok |
| SeqOneByOne:KK21stepwise | 200 | power50 | `~.` | rand | 0.448 |  | 0.95 | ok |
| SeqOneByOne:KK21stepwise | 50 | power80 | `~.` | rand | 0.638 |  | 0.95 | ok |
| SeqOneByOne:KK21stepwise | 200 | power80 | `~.` | rand | 0.744 |  | 0.95 | ok |
| SeqOneByOne:KK21stepwise | 50 | power20 | `~.` | wald | 0.1 | 0.978 | 0.9 | ok |
| SeqOneByOne:KK21stepwise | 200 | power20 | `~.` | wald | 0.19 | 0.958 | 0.938 | ok |
| SeqOneByOne:KK21stepwise | 50 | power50 | `~.` | wald | 0.332 | 0.97 | 0.9 | ok |
| SeqOneByOne:KK21stepwise | 200 | power50 | `~.` | wald | 0.452 | 0.944 | 0.938 | ok |
| SeqOneByOne:KK21stepwise | 50 | power80 | `~.` | wald | 0.596 | 0.96 | 0.9 | ok |
| SeqOneByOne:KK21stepwise | 200 | power80 | `~.` | wald | 0.752 | 0.96 | 0.938 | ok |
| SeqOneByOne:KK21stepwise | 50 | power20 | `~1` | rand | 0.114 |  | 0.95 | ok |
| SeqOneByOne:KK21stepwise | 200 | power20 | `~1` | rand | 0.166 |  | 0.95 | ok |
| SeqOneByOne:KK21stepwise | 50 | power50 | `~1` | rand | 0.328 |  | 0.95 | ok |
| SeqOneByOne:KK21stepwise | 200 | power50 | `~1` | rand | 0.44 |  | 0.95 | ok |
| SeqOneByOne:KK21stepwise | 50 | power80 | `~1` | rand | 0.604 |  | 0.95 | ok |
| SeqOneByOne:KK21stepwise | 200 | power80 | `~1` | rand | 0.698 |  | 0.95 | ok |
| SeqOneByOne:KK21stepwise | 50 | power20 | `~1` | wald | 0.106 | 0.958 | 0.9 | ok |
| SeqOneByOne:KK21stepwise | 200 | power20 | `~1` | wald | 0.174 | 0.948 | 0.938 | ok |
| SeqOneByOne:KK21stepwise | 50 | power50 | `~1` | wald | 0.314 | 0.944 | 0.9 | ok |
| SeqOneByOne:KK21stepwise | 200 | power50 | `~1` | wald | 0.444 | 0.946 | 0.938 | ok |
| SeqOneByOne:KK21stepwise | 50 | power80 | `~1` | wald | 0.59 | 0.952 | 0.9 | ok |
| SeqOneByOne:KK21stepwise | 200 | power80 | `~1` | wald | 0.706 | 0.95 | 0.938 | ok |
| SeqOneByOne:PocockSimon | 50 | power20 | `~.` | rand | 0.174 |  | 0.95 | ok |
| SeqOneByOne:PocockSimon | 200 | power20 | `~.` | rand | 0.202 |  | 0.95 | ok |
| SeqOneByOne:PocockSimon | 50 | power50 | `~.` | rand | 0.434 |  | 0.95 | ok |
| SeqOneByOne:PocockSimon | 200 | power50 | `~.` | rand | 0.482 |  | 0.95 | ok |
| SeqOneByOne:PocockSimon | 50 | power80 | `~.` | rand | 0.682 |  | 0.95 | ok |
| SeqOneByOne:PocockSimon | 200 | power80 | `~.` | rand | 0.774 |  | 0.95 | ok |
| SeqOneByOne:PocockSimon | 50 | power20 | `~.` | wald | 0.188 | 0.936 | 0.9 | ok |
| SeqOneByOne:PocockSimon | 200 | power20 | `~.` | wald | 0.2 | 0.932 | 0.938 | ok |
| SeqOneByOne:PocockSimon | 50 | power50 | `~.` | wald | 0.422 | 0.938 | 0.9 | ok |
| SeqOneByOne:PocockSimon | 200 | power50 | `~.` | wald | 0.476 | 0.938 | 0.938 | ok |
| SeqOneByOne:PocockSimon | 50 | power80 | `~.` | wald | 0.678 | 0.932 | 0.9 | ok |
| SeqOneByOne:PocockSimon | 200 | power80 | `~.` | wald | 0.772 | 0.934 | 0.938 | ok |
| SeqOneByOne:PocockSimon | 50 | power20 | `~1` | rand | 0.172 |  | 0.95 | ok |
| SeqOneByOne:PocockSimon | 200 | power20 | `~1` | rand | 0.184 |  | 0.95 | ok |
| SeqOneByOne:PocockSimon | 50 | power50 | `~1` | rand | 0.346 |  | 0.95 | ok |
| SeqOneByOne:PocockSimon | 200 | power50 | `~1` | rand | 0.38 |  | 0.95 | ok |
| SeqOneByOne:PocockSimon | 50 | power80 | `~1` | rand | 0.608 |  | 0.95 | ok |
| SeqOneByOne:PocockSimon | 200 | power80 | `~1` | rand | 0.662 |  | 0.95 | ok |
| SeqOneByOne:PocockSimon | 50 | power20 | `~1` | wald | 0.174 | 0.958 | 0.9 | ok |
| SeqOneByOne:PocockSimon | 200 | power20 | `~1` | wald | 0.17 | 0.944 | 0.938 | ok |
| SeqOneByOne:PocockSimon | 50 | power50 | `~1` | wald | 0.368 | 0.958 | 0.9 | ok |
| SeqOneByOne:PocockSimon | 200 | power50 | `~1` | wald | 0.392 | 0.94 | 0.938 | ok |
| SeqOneByOne:PocockSimon | 50 | power80 | `~1` | wald | 0.622 | 0.944 | 0.9 | ok |
| SeqOneByOne:PocockSimon | 200 | power80 | `~1` | wald | 0.658 | 0.942 | 0.938 | ok |
| SeqOneByOne:RandomBlockSize | 50 | power20 | `~.` | rand | 0.178 |  | 0.95 | ok |
| SeqOneByOne:RandomBlockSize | 200 | power20 | `~.` | rand | 0.208 |  | 0.95 | ok |
| SeqOneByOne:RandomBlockSize | 50 | power50 | `~.` | rand | 0.444 |  | 0.95 | ok |
| SeqOneByOne:RandomBlockSize | 200 | power50 | `~.` | rand | 0.496 |  | 0.95 | ok |
| SeqOneByOne:RandomBlockSize | 50 | power80 | `~.` | rand | 0.69 |  | 0.95 | ok |
| SeqOneByOne:RandomBlockSize | 200 | power80 | `~.` | rand | 0.782 |  | 0.95 | ok |
| SeqOneByOne:RandomBlockSize | 50 | power20 | `~.` | wald | 0.206 | 0.948 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize | 200 | power20 | `~.` | wald | 0.206 | 0.942 | 0.938 | ok |
| SeqOneByOne:RandomBlockSize | 50 | power50 | `~.` | wald | 0.45 | 0.946 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize | 200 | power50 | `~.` | wald | 0.502 | 0.944 | 0.938 | ok |
| SeqOneByOne:RandomBlockSize | 50 | power80 | `~.` | wald | 0.688 | 0.952 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize | 200 | power80 | `~.` | wald | 0.792 | 0.938 | 0.938 | ok |
| SeqOneByOne:RandomBlockSize | 50 | power20 | `~1` | rand | 0.166 |  | 0.95 | ok |
| SeqOneByOne:RandomBlockSize | 200 | power20 | `~1` | rand | 0.176 |  | 0.95 | ok |
| SeqOneByOne:RandomBlockSize | 50 | power50 | `~1` | rand | 0.394 |  | 0.95 | ok |
| SeqOneByOne:RandomBlockSize | 200 | power50 | `~1` | rand | 0.412 |  | 0.95 | ok |
| SeqOneByOne:RandomBlockSize | 50 | power80 | `~1` | rand | 0.652 |  | 0.95 | ok |
| SeqOneByOne:RandomBlockSize | 200 | power80 | `~1` | rand | 0.684 |  | 0.95 | ok |
| SeqOneByOne:RandomBlockSize | 50 | power20 | `~1` | wald | 0.172 | 0.942 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize | 200 | power20 | `~1` | wald | 0.168 | 0.954 | 0.938 | ok |
| SeqOneByOne:RandomBlockSize | 50 | power50 | `~1` | wald | 0.386 | 0.956 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize | 200 | power50 | `~1` | wald | 0.422 | 0.95 | 0.938 | ok |
| SeqOneByOne:RandomBlockSize | 50 | power80 | `~1` | wald | 0.636 | 0.952 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize | 200 | power80 | `~1` | wald | 0.678 | 0.95 | 0.938 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | power20 | `~.` | rand | 0.106 |  | 0.95 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | power20 | `~.` | rand | 0.128 |  | 0.95 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | power50 | `~.` | rand | 0.262 |  | 0.95 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | power50 | `~.` | rand | 0.322 |  | 0.95 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | power80 | `~.` | rand | 0.438 |  | 0.95 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | power80 | `~.` | rand | 0.59 |  | 0.95 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | power20 | `~.` | wald | 0.166 | 0.93 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | power20 | `~.` | wald | 0.16 | 0.94 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | power50 | `~.` | wald | 0.348 | 0.924 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | power50 | `~.` | wald | 0.362 | 0.944 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | power80 | `~.` | wald | 0.568 | 0.918 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | power80 | `~.` | wald | 0.624 | 0.934 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | power20 | `~1` | rand | 0.106 |  | 0.95 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | power20 | `~1` | rand | 0.1 |  | 0.95 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | power50 | `~1` | rand | 0.228 |  | 0.95 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | power50 | `~1` | rand | 0.268 |  | 0.95 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | power80 | `~1` | rand | 0.4 |  | 0.95 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | power80 | `~1` | rand | 0.454 |  | 0.95 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | power20 | `~1` | wald | 0.154 | 0.936 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | power20 | `~1` | wald | 0.11 | 0.952 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | power50 | `~1` | wald | 0.302 | 0.926 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | power50 | `~1` | wald | 0.3 | 0.968 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | power80 | `~1` | wald | 0.516 | 0.936 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | power80 | `~1` | wald | 0.518 | 0.952 | 0.9 | ok |
| SeqOneByOne:SPBR | 50 | power20 | `~.` | rand | 0.15 |  | 0.95 | ok |
| SeqOneByOne:SPBR | 200 | power20 | `~.` | rand | 0.198 |  | 0.95 | ok |
| SeqOneByOne:SPBR | 50 | power50 | `~.` | rand | 0.38 |  | 0.95 | ok |
| SeqOneByOne:SPBR | 200 | power50 | `~.` | rand | 0.488 |  | 0.95 | ok |
| SeqOneByOne:SPBR | 50 | power80 | `~.` | rand | 0.654 |  | 0.95 | ok |
| SeqOneByOne:SPBR | 200 | power80 | `~.` | rand | 0.772 |  | 0.95 | ok |
| SeqOneByOne:SPBR | 50 | power20 | `~.` | wald | 0.148 | 0.962 | 0.9 | ok |
| SeqOneByOne:SPBR | 200 | power20 | `~.` | wald | 0.196 | 0.966 | 0.938 | ok |
| SeqOneByOne:SPBR | 50 | power50 | `~.` | wald | 0.38 | 0.952 | 0.9 | ok |
| SeqOneByOne:SPBR | 200 | power50 | `~.` | wald | 0.494 | 0.966 | 0.938 | ok |
| SeqOneByOne:SPBR | 50 | power80 | `~.` | wald | 0.654 | 0.948 | 0.9 | ok |
| SeqOneByOne:SPBR | 200 | power80 | `~.` | wald | 0.776 | 0.968 | 0.938 | ok |
| SeqOneByOne:SPBR | 50 | power20 | `~1` | rand | 0.13 |  | 0.95 | ok |
| SeqOneByOne:SPBR | 200 | power20 | `~1` | rand | 0.152 |  | 0.95 | ok |
| SeqOneByOne:SPBR | 50 | power50 | `~1` | rand | 0.368 |  | 0.95 | ok |
| SeqOneByOne:SPBR | 200 | power50 | `~1` | rand | 0.396 |  | 0.95 | ok |
| SeqOneByOne:SPBR | 50 | power80 | `~1` | rand | 0.602 |  | 0.95 | ok |
| SeqOneByOne:SPBR | 200 | power80 | `~1` | rand | 0.692 |  | 0.95 | ok |
| SeqOneByOne:SPBR | 50 | power20 | `~1` | wald | 0.144 | 0.952 | 0.9 | ok |
| SeqOneByOne:SPBR | 200 | power20 | `~1` | wald | 0.146 | 0.958 | 0.938 | ok |
| SeqOneByOne:SPBR | 50 | power50 | `~1` | wald | 0.362 | 0.95 | 0.9 | ok |
| SeqOneByOne:SPBR | 200 | power50 | `~1` | wald | 0.406 | 0.962 | 0.938 | ok |
| SeqOneByOne:SPBR | 50 | power80 | `~1` | wald | 0.61 | 0.948 | 0.9 | ok |
| SeqOneByOne:SPBR | 200 | power80 | `~1` | wald | 0.686 | 0.964 | 0.938 | ok |
| SeqOneByOne:SPBR@0.2 | 50 | power20 | `~.` | rand | 0.108 |  | 0.95 | ok |
| SeqOneByOne:SPBR@0.2 | 200 | power20 | `~.` | rand | 0.158 |  | 0.95 | ok |
| SeqOneByOne:SPBR@0.2 | 50 | power50 | `~.` | rand | 0.258 |  | 0.95 | ok |
| SeqOneByOne:SPBR@0.2 | 200 | power50 | `~.` | rand | 0.348 |  | 0.95 | ok |
| SeqOneByOne:SPBR@0.2 | 50 | power80 | `~.` | rand | 0.462 |  | 0.95 | ok |
| SeqOneByOne:SPBR@0.2 | 200 | power80 | `~.` | rand | 0.578 |  | 0.95 | ok |
| SeqOneByOne:SPBR@0.2 | 50 | power20 | `~.` | wald | 0.16 | 0.93 | 0.9 | ok |
| SeqOneByOne:SPBR@0.2 | 200 | power20 | `~.` | wald | 0.17 | 0.924 | 0.9 | ok |
| SeqOneByOne:SPBR@0.2 | 50 | power50 | `~.` | wald | 0.336 | 0.948 | 0.9 | ok |
| SeqOneByOne:SPBR@0.2 | 200 | power50 | `~.` | wald | 0.378 | 0.926 | 0.9 | ok |
| SeqOneByOne:SPBR@0.2 | 50 | power80 | `~.` | wald | 0.59 | 0.93 | 0.9 | ok |
| SeqOneByOne:SPBR@0.2 | 200 | power80 | `~.` | wald | 0.632 | 0.924 | 0.9 | ok |
| SeqOneByOne:SPBR@0.2 | 50 | power20 | `~1` | rand | 0.094 |  | 0.95 | ok |
| SeqOneByOne:SPBR@0.2 | 200 | power20 | `~1` | rand | 0.134 |  | 0.95 | ok |
| SeqOneByOne:SPBR@0.2 | 50 | power50 | `~1` | rand | 0.206 |  | 0.95 | ok |
| SeqOneByOne:SPBR@0.2 | 200 | power50 | `~1` | rand | 0.306 |  | 0.95 | ok |
| SeqOneByOne:SPBR@0.2 | 50 | power80 | `~1` | rand | 0.386 |  | 0.95 | ok |
| SeqOneByOne:SPBR@0.2 | 200 | power80 | `~1` | rand | 0.502 |  | 0.95 | ok |
| SeqOneByOne:SPBR@0.2 | 50 | power20 | `~1` | wald | 0.148 | 0.94 | 0.9 | ok |
| SeqOneByOne:SPBR@0.2 | 200 | power20 | `~1` | wald | 0.16 | 0.942 | 0.9 | ok |
| SeqOneByOne:SPBR@0.2 | 50 | power50 | `~1` | wald | 0.324 | 0.936 | 0.9 | ok |
| SeqOneByOne:SPBR@0.2 | 200 | power50 | `~1` | wald | 0.342 | 0.942 | 0.9 | ok |
| SeqOneByOne:SPBR@0.2 | 50 | power80 | `~1` | wald | 0.512 | 0.94 | 0.9 | ok |
| SeqOneByOne:SPBR@0.2 | 200 | power80 | `~1` | wald | 0.55 | 0.938 | 0.9 | ok |
| SeqOneByOne:Urn | 50 | power20 | `~.` | rand | 0.192 |  | 0.95 | ok |
| SeqOneByOne:Urn | 200 | power20 | `~.` | rand | 0.15 |  | 0.95 | ok |
| SeqOneByOne:Urn | 50 | power50 | `~.` | rand | 0.4 |  | 0.95 | ok |
| SeqOneByOne:Urn | 200 | power50 | `~.` | rand | 0.444 |  | 0.95 | ok |
| SeqOneByOne:Urn | 50 | power80 | `~.` | rand | 0.666 |  | 0.95 | ok |
| SeqOneByOne:Urn | 200 | power80 | `~.` | rand | 0.742 |  | 0.95 | ok |
| SeqOneByOne:Urn | 50 | power20 | `~.` | wald | 0.204 | 0.96 | 0.9 | ok |
| SeqOneByOne:Urn | 200 | power20 | `~.` | wald | 0.158 | 0.956 | 0.938 | ok |
| SeqOneByOne:Urn | 50 | power50 | `~.` | wald | 0.41 | 0.948 | 0.9 | ok |
| SeqOneByOne:Urn | 200 | power50 | `~.` | wald | 0.458 | 0.96 | 0.938 | ok |
| SeqOneByOne:Urn | 50 | power80 | `~.` | wald | 0.67 | 0.934 | 0.9 | ok |
| SeqOneByOne:Urn | 200 | power80 | `~.` | wald | 0.754 | 0.956 | 0.938 | ok |
| SeqOneByOne:Urn | 50 | power20 | `~1` | rand | 0.154 |  | 0.95 | ok |
| SeqOneByOne:Urn | 200 | power20 | `~1` | rand | 0.142 |  | 0.95 | ok |
| SeqOneByOne:Urn | 50 | power50 | `~1` | rand | 0.36 |  | 0.95 | ok |
| SeqOneByOne:Urn | 200 | power50 | `~1` | rand | 0.348 |  | 0.95 | ok |
| SeqOneByOne:Urn | 50 | power80 | `~1` | rand | 0.608 |  | 0.95 | ok |
| SeqOneByOne:Urn | 200 | power80 | `~1` | rand | 0.614 |  | 0.95 | ok |
| SeqOneByOne:Urn | 50 | power20 | `~1` | wald | 0.168 | 0.936 | 0.9 | ok |
| SeqOneByOne:Urn | 200 | power20 | `~1` | wald | 0.15 | 0.958 | 0.938 | ok |
| SeqOneByOne:Urn | 50 | power50 | `~1` | wald | 0.364 | 0.95 | 0.9 | ok |
| SeqOneByOne:Urn | 200 | power50 | `~1` | wald | 0.37 | 0.958 | 0.938 | ok |
| SeqOneByOne:Urn | 50 | power80 | `~1` | wald | 0.632 | 0.934 | 0.9 | ok |
| SeqOneByOne:Urn | 200 | power80 | `~1` | wald | 0.646 | 0.956 | 0.938 | ok |

[← Campaign 2026-12-16-07f89a8a summary](README.md)
