[← Campaign 2026-11-15-e36c7710 summary](README.md)

# Class SurvivalRestrictedMeanDiff

Part of the [Classes index](classes.md). Response type: survival. Status: null effect complete, power effects complete. Verdict: **fail** (178 flagged test(s): 176 failing, 0 pending, 2 cleared).

<picture><source media="(prefers-color-scheme: dark)" srcset="figures/class-SurvivalRestrictedMeanDiff-dark.png"><img alt="SurvivalRestrictedMeanDiff convergence of the error with n" src="figures/class-SurvivalRestrictedMeanDiff.png"></picture>

Convergence verdicts (worst over designs, formulas and effects; provisional until the class is complete):

| procedure | metric | verdict |
|---|---|---|
| estimator (bias) | bias | slower |
| wald | coverage | slower |
| rand | size | not applicable |
| wald | size | slower |

Null effect: 384 cells (0 failing). Size, coverage and bias / SD against the level each is held to.

| design | n | formula | procedure | size | coverage | bias / SD | size level | coverage level | verdict |
|---|---|---|---|---|---|---|---|---|---|
| Fixed:Bernoulli | 50 | `~.` | rand | 0.039 |  | -0.0072 | 0.05 | 0.95 | ok |
| Fixed:Bernoulli | 200 | `~.` | rand | 0.052 |  | -0.0076 | 0.05 | 0.95 | ok |
| Fixed:Bernoulli | 1000 | `~.` | rand | 0.061 |  | 0.033 | 0.05 | 0.95 | ok |
| Fixed:Bernoulli | 50 | `~.` | wald | 0.035 | 0.965 | -0.0072 | 0.1 | 0.9 | ok |
| Fixed:Bernoulli | 200 | `~.` | wald | 0.041 | 0.959 | -0.0076 | 0.0625 | 0.938 | ok |
| Fixed:Bernoulli | 1000 | `~.` | wald | 0.05 | 0.95 | 0.033 | 0.0525 | 0.948 | ok |
| Fixed:Bernoulli | 50 | `~1` | rand | 0.039 |  | -0.0072 | 0.05 | 0.95 | ok |
| Fixed:Bernoulli | 200 | `~1` | rand | 0.052 |  | -0.0076 | 0.05 | 0.95 | ok |
| Fixed:Bernoulli | 1000 | `~1` | rand | 0.061 |  | 0.033 | 0.05 | 0.95 | ok |
| Fixed:Bernoulli | 50 | `~1` | wald | 0.035 | 0.965 | -0.0072 | 0.1 | 0.9 | ok |
| Fixed:Bernoulli | 200 | `~1` | wald | 0.041 | 0.959 | -0.0076 | 0.0625 | 0.938 | ok |
| Fixed:Bernoulli | 1000 | `~1` | wald | 0.05 | 0.95 | 0.033 | 0.0525 | 0.948 | ok |
| Fixed:Bernoulli@0.2 | 50 | `~.` | rand | 0.048 |  | 0.31 | 0.05 | 0.95 | ok |
| Fixed:Bernoulli@0.2 | 200 | `~.` | rand | 0.035 |  | 0.17 | 0.05 | 0.95 | ok |
| Fixed:Bernoulli@0.2 | 1000 | `~.` | rand | 0.055 |  | 0.18 | 0.05 | 0.95 | ok |
| Fixed:Bernoulli@0.2 | 50 | `~.` | wald | 0.053 | 0.947 | 0.31 | 0.1 | 0.9 | ok |
| Fixed:Bernoulli@0.2 | 200 | `~.` | wald | 0.027 | 0.973 | 0.17 | 0.1 | 0.9 | ok |
| Fixed:Bernoulli@0.2 | 1000 | `~.` | wald | 0.043 | 0.957 | 0.18 | 0.0625 | 0.938 | ok |
| Fixed:Bernoulli@0.2 | 50 | `~1` | rand | 0.048 |  | 0.31 | 0.05 | 0.95 | ok |
| Fixed:Bernoulli@0.2 | 200 | `~1` | rand | 0.035 |  | 0.17 | 0.05 | 0.95 | ok |
| Fixed:Bernoulli@0.2 | 1000 | `~1` | rand | 0.055 |  | 0.18 | 0.05 | 0.95 | ok |
| Fixed:Bernoulli@0.2 | 50 | `~1` | wald | 0.053 | 0.947 | 0.31 | 0.1 | 0.9 | ok |
| Fixed:Bernoulli@0.2 | 200 | `~1` | wald | 0.027 | 0.973 | 0.17 | 0.1 | 0.9 | ok |
| Fixed:Bernoulli@0.2 | 1000 | `~1` | wald | 0.043 | 0.957 | 0.18 | 0.0625 | 0.938 | ok |
| Fixed:BinaryMatch | 50 | `~.` | rand | 0.042 |  | -0.019 | 0.05 | 0.95 | ok |
| Fixed:BinaryMatch | 200 | `~.` | rand | 0.057 |  | 0.0084 | 0.05 | 0.95 | ok |
| Fixed:BinaryMatch | 1000 | `~.` | rand | 0.032 |  | 0.067 | 0.05 | 0.95 | ok |
| Fixed:BinaryMatch | 50 | `~.` | wald | 0.025 | 0.975 | -0.019 | 0.1 | 0.9 | ok |
| Fixed:BinaryMatch | 200 | `~.` | wald | 0.016 | 0.984 | 0.0084 | 0.0625 | 0.938 | ok |
| Fixed:BinaryMatch | 1000 | `~.` | wald | 0.013 | 0.987 | 0.067 | 0.0525 | 0.948 | ok |
| Fixed:BinaryMatch | 50 | `~1` | rand | 0.042 |  | -0.019 | 0.05 | 0.95 | ok |
| Fixed:BinaryMatch | 200 | `~1` | rand | 0.057 |  | 0.0084 | 0.05 | 0.95 | ok |
| Fixed:BinaryMatch | 1000 | `~1` | rand | 0.032 |  | 0.067 | 0.05 | 0.95 | ok |
| Fixed:BinaryMatch | 50 | `~1` | wald | 0.025 | 0.975 | -0.019 | 0.1 | 0.9 | ok |
| Fixed:BinaryMatch | 200 | `~1` | wald | 0.016 | 0.984 | 0.0084 | 0.0625 | 0.938 | ok |
| Fixed:BinaryMatch | 1000 | `~1` | wald | 0.013 | 0.987 | 0.067 | 0.0525 | 0.948 | ok |
| Fixed:Blocking | 50 | `~.` | rand | 0.056 |  | -0.0024 | 0.05 | 0.95 | ok |
| Fixed:Blocking | 200 | `~.` | rand | 0.035 |  | 0.053 | 0.05 | 0.95 | ok |
| Fixed:Blocking | 1000 | `~.` | rand | 0.061 |  | 0.021 | 0.05 | 0.95 | ok |
| Fixed:Blocking | 50 | `~.` | wald | 0.042 | 0.958 | -0.0024 | 0.1 | 0.9 | ok |
| Fixed:Blocking | 200 | `~.` | wald | 0.025 | 0.975 | 0.053 | 0.0625 | 0.938 | ok |
| Fixed:Blocking | 1000 | `~.` | wald | 0.048 | 0.952 | 0.021 | 0.0525 | 0.948 | ok |
| Fixed:Blocking | 50 | `~1` | rand | 0.056 |  | -0.0024 | 0.05 | 0.95 | ok |
| Fixed:Blocking | 200 | `~1` | rand | 0.035 |  | 0.053 | 0.05 | 0.95 | ok |
| Fixed:Blocking | 1000 | `~1` | rand | 0.061 |  | 0.021 | 0.05 | 0.95 | ok |
| Fixed:Blocking | 50 | `~1` | wald | 0.042 | 0.958 | -0.0024 | 0.1 | 0.9 | ok |
| Fixed:Blocking | 200 | `~1` | wald | 0.025 | 0.975 | 0.053 | 0.0625 | 0.938 | ok |
| Fixed:Blocking | 1000 | `~1` | wald | 0.048 | 0.952 | 0.021 | 0.0525 | 0.948 | ok |
| Fixed:Blocking@0.2 | 50 | `~.` | rand | 0.054 |  | 0.33 | 0.05 | 0.95 | ok |
| Fixed:Blocking@0.2 | 200 | `~.` | rand | 0.05 |  | 0.23 | 0.05 | 0.95 | ok |
| Fixed:Blocking@0.2 | 1000 | `~.` | rand | 0.048 |  | 0.16 | 0.05 | 0.95 | ok |
| Fixed:Blocking@0.2 | 50 | `~.` | wald | 0.052 | 0.948 | 0.33 | 0.1 | 0.9 | ok |
| Fixed:Blocking@0.2 | 200 | `~.` | wald | 0.044 | 0.956 | 0.23 | 0.1 | 0.9 | ok |
| Fixed:Blocking@0.2 | 1000 | `~.` | wald | 0.036 | 0.964 | 0.16 | 0.0625 | 0.938 | ok |
| Fixed:Blocking@0.2 | 50 | `~1` | rand | 0.054 |  | 0.33 | 0.05 | 0.95 | ok |
| Fixed:Blocking@0.2 | 200 | `~1` | rand | 0.05 |  | 0.23 | 0.05 | 0.95 | ok |
| Fixed:Blocking@0.2 | 1000 | `~1` | rand | 0.048 |  | 0.16 | 0.05 | 0.95 | ok |
| Fixed:Blocking@0.2 | 50 | `~1` | wald | 0.052 | 0.948 | 0.33 | 0.1 | 0.9 | ok |
| Fixed:Blocking@0.2 | 200 | `~1` | wald | 0.044 | 0.956 | 0.23 | 0.1 | 0.9 | ok |
| Fixed:Blocking@0.2 | 1000 | `~1` | wald | 0.036 | 0.964 | 0.16 | 0.0625 | 0.938 | ok |
| Fixed:Greedy | 50 | `~.` | rand | 0.045 |  | 0.034 | 0.05 | 0.95 | ok |
| Fixed:Greedy | 200 | `~.` | rand | 0.064 |  | -0.023 | 0.05 | 0.95 | ok |
| Fixed:Greedy | 1000 | `~.` | rand | 0.046 |  | -0.077 | 0.05 | 0.95 | ok |
| Fixed:Greedy | 50 | `~.` | wald | 0.018 | 0.982 | 0.034 | 0.1 | 0.9 | ok |
| Fixed:Greedy | 200 | `~.` | wald | 0.018 | 0.982 | -0.023 | 0.0625 | 0.938 | ok |
| Fixed:Greedy | 1000 | `~.` | wald | 0.017 | 0.983 | -0.077 | 0.0525 | 0.948 | ok |
| Fixed:Greedy | 50 | `~1` | rand | 0.045 |  | 0.034 | 0.05 | 0.95 | ok |
| Fixed:Greedy | 200 | `~1` | rand | 0.064 |  | -0.023 | 0.05 | 0.95 | ok |
| Fixed:Greedy | 1000 | `~1` | rand | 0.046 |  | -0.077 | 0.05 | 0.95 | ok |
| Fixed:Greedy | 50 | `~1` | wald | 0.018 | 0.982 | 0.034 | 0.1 | 0.9 | ok |
| Fixed:Greedy | 200 | `~1` | wald | 0.018 | 0.982 | -0.023 | 0.0625 | 0.938 | ok |
| Fixed:Greedy | 1000 | `~1` | wald | 0.017 | 0.983 | -0.077 | 0.0525 | 0.948 | ok |
| Fixed:Greedy@0.2 | 50 | `~.` | rand | 0.057 |  | 0.3 | 0.05 | 0.95 | ok |
| Fixed:Greedy@0.2 | 200 | `~.` | rand | 0.067 |  | 0.22 | 0.05 | 0.95 | ok |
| Fixed:Greedy@0.2 | 1000 | `~.` | rand | 0.056 |  | 0.12 | 0.05 | 0.95 | ok |
| Fixed:Greedy@0.2 | 50 | `~.` | wald | 0.032 | 0.968 | 0.3 | 0.1 | 0.9 | ok |
| Fixed:Greedy@0.2 | 200 | `~.` | wald | 0.015 | 0.985 | 0.22 | 0.1 | 0.9 | ok |
| Fixed:Greedy@0.2 | 1000 | `~.` | wald | 0.021 | 0.979 | 0.12 | 0.0625 | 0.938 | ok |
| Fixed:Greedy@0.2 | 50 | `~1` | rand | 0.057 |  | 0.3 | 0.05 | 0.95 | ok |
| Fixed:Greedy@0.2 | 200 | `~1` | rand | 0.067 |  | 0.22 | 0.05 | 0.95 | ok |
| Fixed:Greedy@0.2 | 1000 | `~1` | rand | 0.056 |  | 0.12 | 0.05 | 0.95 | ok |
| Fixed:Greedy@0.2 | 50 | `~1` | wald | 0.032 | 0.968 | 0.3 | 0.1 | 0.9 | ok |
| Fixed:Greedy@0.2 | 200 | `~1` | wald | 0.015 | 0.985 | 0.22 | 0.1 | 0.9 | ok |
| Fixed:Greedy@0.2 | 1000 | `~1` | wald | 0.021 | 0.979 | 0.12 | 0.0625 | 0.938 | ok |
| Fixed:GreedyDOptimal | 50 | `~.` | rand | 0.045 |  | 0.034 | 0.05 | 0.95 | ok |
| Fixed:GreedyDOptimal | 200 | `~.` | rand | 0.064 |  | -0.023 | 0.05 | 0.95 | ok |
| Fixed:GreedyDOptimal | 1000 | `~.` | rand | 0.046 |  | -0.077 | 0.05 | 0.95 | ok |
| Fixed:GreedyDOptimal | 50 | `~.` | wald | 0.018 | 0.982 | 0.034 | 0.1 | 0.9 | ok |
| Fixed:GreedyDOptimal | 200 | `~.` | wald | 0.018 | 0.982 | -0.023 | 0.0625 | 0.938 | ok |
| Fixed:GreedyDOptimal | 1000 | `~.` | wald | 0.017 | 0.983 | -0.077 | 0.0525 | 0.948 | ok |
| Fixed:GreedyDOptimal | 50 | `~1` | rand | 0.045 |  | 0.034 | 0.05 | 0.95 | ok |
| Fixed:GreedyDOptimal | 200 | `~1` | rand | 0.064 |  | -0.023 | 0.05 | 0.95 | ok |
| Fixed:GreedyDOptimal | 1000 | `~1` | rand | 0.046 |  | -0.077 | 0.05 | 0.95 | ok |
| Fixed:GreedyDOptimal | 50 | `~1` | wald | 0.018 | 0.982 | 0.034 | 0.1 | 0.9 | ok |
| Fixed:GreedyDOptimal | 200 | `~1` | wald | 0.018 | 0.982 | -0.023 | 0.0625 | 0.938 | ok |
| Fixed:GreedyDOptimal | 1000 | `~1` | wald | 0.017 | 0.983 | -0.077 | 0.0525 | 0.948 | ok |
| Fixed:GreedyDOptimal@0.2 | 50 | `~.` | rand | 0.057 |  | 0.3 | 0.05 | 0.95 | ok |
| Fixed:GreedyDOptimal@0.2 | 200 | `~.` | rand | 0.067 |  | 0.22 | 0.05 | 0.95 | ok |
| Fixed:GreedyDOptimal@0.2 | 1000 | `~.` | rand | 0.056 |  | 0.12 | 0.05 | 0.95 | ok |
| Fixed:GreedyDOptimal@0.2 | 50 | `~.` | wald | 0.032 | 0.968 | 0.3 | 0.1 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 200 | `~.` | wald | 0.015 | 0.985 | 0.22 | 0.1 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 1000 | `~.` | wald | 0.021 | 0.979 | 0.12 | 0.0625 | 0.938 | ok |
| Fixed:GreedyDOptimal@0.2 | 50 | `~1` | rand | 0.057 |  | 0.3 | 0.05 | 0.95 | ok |
| Fixed:GreedyDOptimal@0.2 | 200 | `~1` | rand | 0.067 |  | 0.22 | 0.05 | 0.95 | ok |
| Fixed:GreedyDOptimal@0.2 | 1000 | `~1` | rand | 0.056 |  | 0.12 | 0.05 | 0.95 | ok |
| Fixed:GreedyDOptimal@0.2 | 50 | `~1` | wald | 0.032 | 0.968 | 0.3 | 0.1 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 200 | `~1` | wald | 0.015 | 0.985 | 0.22 | 0.1 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 1000 | `~1` | wald | 0.021 | 0.979 | 0.12 | 0.0625 | 0.938 | ok |
| Fixed:iBCRD | 50 | `~.` | rand | 0.051 |  | -0.037 | 0.05 | 0.95 | ok |
| Fixed:iBCRD | 200 | `~.` | rand | 0.059 |  | 0.037 | 0.05 | 0.95 | ok |
| Fixed:iBCRD | 1000 | `~.` | rand | 0.063 |  | -0.011 | 0.05 | 0.95 | ok |
| Fixed:iBCRD | 50 | `~.` | wald | 0.051 | 0.949 | -0.037 | 0.1 | 0.9 | ok |
| Fixed:iBCRD | 200 | `~.` | wald | 0.047 | 0.953 | 0.037 | 0.0625 | 0.938 | ok |
| Fixed:iBCRD | 1000 | `~.` | wald | 0.054 | 0.946 | -0.011 | 0.0525 | 0.948 | ok |
| Fixed:iBCRD | 50 | `~1` | rand | 0.051 |  | -0.037 | 0.05 | 0.95 | ok |
| Fixed:iBCRD | 200 | `~1` | rand | 0.059 |  | 0.037 | 0.05 | 0.95 | ok |
| Fixed:iBCRD | 1000 | `~1` | rand | 0.063 |  | -0.011 | 0.05 | 0.95 | ok |
| Fixed:iBCRD | 50 | `~1` | wald | 0.051 | 0.949 | -0.037 | 0.1 | 0.9 | ok |
| Fixed:iBCRD | 200 | `~1` | wald | 0.047 | 0.953 | 0.037 | 0.0625 | 0.938 | ok |
| Fixed:iBCRD | 1000 | `~1` | wald | 0.054 | 0.946 | -0.011 | 0.0525 | 0.948 | ok |
| Fixed:iBCRD@0.2 | 50 | `~.` | rand | 0.058 |  | 0.27 | 0.05 | 0.95 | ok |
| Fixed:iBCRD@0.2 | 200 | `~.` | rand | 0.043 |  | 0.19 | 0.05 | 0.95 | ok |
| Fixed:iBCRD@0.2 | 1000 | `~.` | rand | 0.044 |  | 0.14 | 0.05 | 0.95 | ok |
| Fixed:iBCRD@0.2 | 50 | `~.` | wald | 0.057 | 0.943 | 0.27 | 0.1 | 0.9 | ok |
| Fixed:iBCRD@0.2 | 200 | `~.` | wald | 0.037 | 0.963 | 0.19 | 0.1 | 0.9 | ok |
| Fixed:iBCRD@0.2 | 1000 | `~.` | wald | 0.038 | 0.962 | 0.14 | 0.0625 | 0.938 | ok |
| Fixed:iBCRD@0.2 | 50 | `~1` | rand | 0.058 |  | 0.27 | 0.05 | 0.95 | ok |
| Fixed:iBCRD@0.2 | 200 | `~1` | rand | 0.043 |  | 0.19 | 0.05 | 0.95 | ok |
| Fixed:iBCRD@0.2 | 1000 | `~1` | rand | 0.044 |  | 0.14 | 0.05 | 0.95 | ok |
| Fixed:iBCRD@0.2 | 50 | `~1` | wald | 0.057 | 0.943 | 0.27 | 0.1 | 0.9 | ok |
| Fixed:iBCRD@0.2 | 200 | `~1` | wald | 0.037 | 0.963 | 0.19 | 0.1 | 0.9 | ok |
| Fixed:iBCRD@0.2 | 1000 | `~1` | wald | 0.038 | 0.962 | 0.14 | 0.0625 | 0.938 | ok |
| Fixed:MatchingGreedyPairSwitching | 50 | `~.` | rand | 0.046 |  | -0.03 | 0.05 | 0.95 | ok |
| Fixed:MatchingGreedyPairSwitching | 200 | `~.` | rand | 0.059 |  | 0.0052 | 0.05 | 0.95 | ok |
| Fixed:MatchingGreedyPairSwitching | 1000 | `~.` | rand | 0.052 |  | 0.03 | 0.05 | 0.95 | ok |
| Fixed:MatchingGreedyPairSwitching | 50 | `~.` | wald | 0.015 | 0.985 | -0.03 | 0.1 | 0.9 | ok |
| Fixed:MatchingGreedyPairSwitching | 200 | `~.` | wald | 0.013 | 0.987 | 0.0052 | 0.0625 | 0.938 | ok |
| Fixed:MatchingGreedyPairSwitching | 1000 | `~.` | wald | 0.02 | 0.98 | 0.03 | 0.0525 | 0.948 | ok |
| Fixed:MatchingGreedyPairSwitching | 50 | `~1` | rand | 0.046 |  | -0.03 | 0.05 | 0.95 | ok |
| Fixed:MatchingGreedyPairSwitching | 200 | `~1` | rand | 0.059 |  | 0.0052 | 0.05 | 0.95 | ok |
| Fixed:MatchingGreedyPairSwitching | 1000 | `~1` | rand | 0.052 |  | 0.03 | 0.05 | 0.95 | ok |
| Fixed:MatchingGreedyPairSwitching | 50 | `~1` | wald | 0.015 | 0.985 | -0.03 | 0.1 | 0.9 | ok |
| Fixed:MatchingGreedyPairSwitching | 200 | `~1` | wald | 0.013 | 0.987 | 0.0052 | 0.0625 | 0.938 | ok |
| Fixed:MatchingGreedyPairSwitching | 1000 | `~1` | wald | 0.02 | 0.98 | 0.03 | 0.0525 | 0.948 | ok |
| Fixed:Optimal | 50 | `~.` | wald | 0.016 | 0.984 | -0.015 | 0.1 | 0.9 | ok |
| Fixed:Optimal | 200 | `~.` | wald | 0.004 | 0.996 | -0.049 | 0.0625 | 0.938 | ok |
| Fixed:Optimal | 1000 | `~.` | wald | 0.017 | 0.983 | -0.011 | 0.0525 | 0.948 | ok |
| Fixed:Optimal | 50 | `~1` | wald | 0.016 | 0.984 | -0.015 | 0.1 | 0.9 | ok |
| Fixed:Optimal | 200 | `~1` | wald | 0.004 | 0.996 | -0.049 | 0.0625 | 0.938 | ok |
| Fixed:Optimal | 1000 | `~1` | wald | 0.017 | 0.983 | -0.011 | 0.0525 | 0.948 | ok |
| Fixed:Optimal@0.2 | 50 | `~.` | wald | 0.024 | 0.976 | 0.3 | 0.1 | 0.9 | ok |
| Fixed:Optimal@0.2 | 200 | `~.` | wald | 0.022 | 0.978 | 0.15 | 0.1 | 0.9 | ok |
| Fixed:Optimal@0.2 | 1000 | `~.` | wald | 0.021 | 0.979 | 0.15 | 0.0625 | 0.938 | ok |
| Fixed:Optimal@0.2 | 50 | `~1` | wald | 0.024 | 0.976 | 0.3 | 0.1 | 0.9 | ok |
| Fixed:Optimal@0.2 | 200 | `~1` | wald | 0.022 | 0.978 | 0.15 | 0.1 | 0.9 | ok |
| Fixed:Optimal@0.2 | 1000 | `~1` | wald | 0.021 | 0.979 | 0.15 | 0.0625 | 0.938 | ok |
| Fixed:OptimalBlocks | 50 | `~.` | rand | 0.059 |  | -0.0088 | 0.05 | 0.95 | ok |
| Fixed:OptimalBlocks | 200 | `~.` | rand | 0.043 |  | -0.022 | 0.05 | 0.95 | ok |
| Fixed:OptimalBlocks | 1000 | `~.` | rand | 0.041 |  | -0.068 | 0.05 | 0.95 | ok |
| Fixed:OptimalBlocks | 50 | `~.` | wald | 0.047 | 0.953 | -0.0088 | 0.1 | 0.9 | ok |
| Fixed:OptimalBlocks | 200 | `~.` | wald | 0.025 | 0.975 | -0.022 | 0.0625 | 0.938 | ok |
| Fixed:OptimalBlocks | 1000 | `~.` | wald | 0.027 | 0.973 | -0.068 | 0.0525 | 0.948 | ok |
| Fixed:OptimalBlocks | 50 | `~1` | rand | 0.059 |  | -0.0088 | 0.05 | 0.95 | ok |
| Fixed:OptimalBlocks | 200 | `~1` | rand | 0.043 |  | -0.022 | 0.05 | 0.95 | ok |
| Fixed:OptimalBlocks | 1000 | `~1` | rand | 0.041 |  | -0.068 | 0.05 | 0.95 | ok |
| Fixed:OptimalBlocks | 50 | `~1` | wald | 0.047 | 0.953 | -0.0088 | 0.1 | 0.9 | ok |
| Fixed:OptimalBlocks | 200 | `~1` | wald | 0.025 | 0.975 | -0.022 | 0.0625 | 0.938 | ok |
| Fixed:OptimalBlocks | 1000 | `~1` | wald | 0.027 | 0.973 | -0.068 | 0.0525 | 0.948 | ok |
| Fixed:OptimalBlocks@0.2 | 50 | `~.` | rand | 0.052 |  | 0.32 | 0.05 | 0.95 | ok |
| Fixed:OptimalBlocks@0.2 | 200 | `~.` | rand | 0.04 |  | 0.19 | 0.05 | 0.95 | ok |
| Fixed:OptimalBlocks@0.2 | 1000 | `~.` | rand | 0.05 |  | 0.15 | 0.05 | 0.95 | ok |
| Fixed:OptimalBlocks@0.2 | 50 | `~.` | wald | 0.037 | 0.963 | 0.32 | 0.1 | 0.9 | ok |
| Fixed:OptimalBlocks@0.2 | 200 | `~.` | wald | 0.025 | 0.975 | 0.19 | 0.1 | 0.9 | ok |
| Fixed:OptimalBlocks@0.2 | 1000 | `~.` | wald | 0.025 | 0.975 | 0.15 | 0.0625 | 0.938 | ok |
| Fixed:OptimalBlocks@0.2 | 50 | `~1` | rand | 0.052 |  | 0.32 | 0.05 | 0.95 | ok |
| Fixed:OptimalBlocks@0.2 | 200 | `~1` | rand | 0.04 |  | 0.19 | 0.05 | 0.95 | ok |
| Fixed:OptimalBlocks@0.2 | 1000 | `~1` | rand | 0.05 |  | 0.15 | 0.05 | 0.95 | ok |
| Fixed:OptimalBlocks@0.2 | 50 | `~1` | wald | 0.037 | 0.963 | 0.32 | 0.1 | 0.9 | ok |
| Fixed:OptimalBlocks@0.2 | 200 | `~1` | wald | 0.025 | 0.975 | 0.19 | 0.1 | 0.9 | ok |
| Fixed:OptimalBlocks@0.2 | 1000 | `~1` | wald | 0.025 | 0.975 | 0.15 | 0.0625 | 0.938 | ok |
| Fixed:Rerandomization | 50 | `~.` | rand | 0.047 |  | 0.024 | 0.05 | 0.95 | ok |
| Fixed:Rerandomization | 200 | `~.` | rand | 0.055 |  | -0.016 | 0.05 | 0.95 | ok |
| Fixed:Rerandomization | 1000 | `~.` | rand | 0.049 |  | -0.068 | 0.05 | 0.95 | ok |
| Fixed:Rerandomization | 50 | `~.` | wald | 0.051 | 0.949 | 0.024 | 0.1 | 0.9 | ok |
| Fixed:Rerandomization | 200 | `~.` | wald | 0.043 | 0.957 | -0.016 | 0.0625 | 0.938 | ok |
| Fixed:Rerandomization | 1000 | `~.` | wald | 0.041 | 0.959 | -0.068 | 0.0525 | 0.948 | ok |
| Fixed:Rerandomization | 50 | `~1` | rand | 0.047 |  | 0.024 | 0.05 | 0.95 | ok |
| Fixed:Rerandomization | 200 | `~1` | rand | 0.055 |  | -0.016 | 0.05 | 0.95 | ok |
| Fixed:Rerandomization | 1000 | `~1` | rand | 0.049 |  | -0.068 | 0.05 | 0.95 | ok |
| Fixed:Rerandomization | 50 | `~1` | wald | 0.051 | 0.949 | 0.024 | 0.1 | 0.9 | ok |
| Fixed:Rerandomization | 200 | `~1` | wald | 0.043 | 0.957 | -0.016 | 0.0625 | 0.938 | ok |
| Fixed:Rerandomization | 1000 | `~1` | wald | 0.041 | 0.959 | -0.068 | 0.0525 | 0.948 | ok |
| Fixed:Rerandomization@0.2 | 50 | `~.` | rand | 0.073 |  | 0.29 | 0.05 | 0.95 | ok |
| Fixed:Rerandomization@0.2 | 200 | `~.` | rand | 0.05 |  | 0.22 | 0.05 | 0.95 | ok |
| Fixed:Rerandomization@0.2 | 1000 | `~.` | rand | 0.056 |  | 0.17 | 0.05 | 0.95 | ok |
| Fixed:Rerandomization@0.2 | 50 | `~.` | wald | 0.072 | 0.928 | 0.29 | 0.1 | 0.9 | ok |
| Fixed:Rerandomization@0.2 | 200 | `~.` | wald | 0.047 | 0.953 | 0.22 | 0.1 | 0.9 | ok |
| Fixed:Rerandomization@0.2 | 1000 | `~.` | wald | 0.045 | 0.955 | 0.17 | 0.0625 | 0.938 | ok |
| Fixed:Rerandomization@0.2 | 50 | `~1` | rand | 0.073 |  | 0.29 | 0.05 | 0.95 | ok |
| Fixed:Rerandomization@0.2 | 200 | `~1` | rand | 0.05 |  | 0.22 | 0.05 | 0.95 | ok |
| Fixed:Rerandomization@0.2 | 1000 | `~1` | rand | 0.056 |  | 0.17 | 0.05 | 0.95 | ok |
| Fixed:Rerandomization@0.2 | 50 | `~1` | wald | 0.072 | 0.928 | 0.29 | 0.1 | 0.9 | ok |
| Fixed:Rerandomization@0.2 | 200 | `~1` | wald | 0.047 | 0.953 | 0.22 | 0.1 | 0.9 | ok |
| Fixed:Rerandomization@0.2 | 1000 | `~1` | wald | 0.045 | 0.955 | 0.17 | 0.0625 | 0.938 | ok |
| SeqOneByOne:Atkinson | 50 | `~.` | rand | 0.058 |  | -0.041 | 0.05 | 0.95 | ok |
| SeqOneByOne:Atkinson | 200 | `~.` | rand | 0.059 |  | -0.011 | 0.05 | 0.95 | ok |
| SeqOneByOne:Atkinson | 1000 | `~.` | rand | 0.053 |  | 0.0018 | 0.05 | 0.95 | ok |
| SeqOneByOne:Atkinson | 50 | `~.` | wald | 0.029 | 0.971 | -0.041 | 0.1 | 0.9 | ok |
| SeqOneByOne:Atkinson | 200 | `~.` | wald | 0.031 | 0.969 | -0.011 | 0.0625 | 0.938 | ok |
| SeqOneByOne:Atkinson | 1000 | `~.` | wald | 0.027 | 0.973 | 0.0018 | 0.0525 | 0.948 | ok |
| SeqOneByOne:Atkinson | 50 | `~1` | rand | 0.058 |  | -0.041 | 0.05 | 0.95 | ok |
| SeqOneByOne:Atkinson | 200 | `~1` | rand | 0.059 |  | -0.011 | 0.05 | 0.95 | ok |
| SeqOneByOne:Atkinson | 1000 | `~1` | rand | 0.053 |  | 0.0018 | 0.05 | 0.95 | ok |
| SeqOneByOne:Atkinson | 50 | `~1` | wald | 0.029 | 0.971 | -0.041 | 0.1 | 0.9 | ok |
| SeqOneByOne:Atkinson | 200 | `~1` | wald | 0.031 | 0.969 | -0.011 | 0.0625 | 0.938 | ok |
| SeqOneByOne:Atkinson | 1000 | `~1` | wald | 0.027 | 0.973 | 0.0018 | 0.0525 | 0.948 | ok |
| SeqOneByOne:Bernoulli | 50 | `~.` | rand | 0.063 |  | 0.0067 | 0.05 | 0.95 | ok |
| SeqOneByOne:Bernoulli | 200 | `~.` | rand | 0.042 |  | -0.0075 | 0.05 | 0.95 | ok |
| SeqOneByOne:Bernoulli | 1000 | `~.` | rand | 0.051 |  | -0.045 | 0.05 | 0.95 | ok |
| SeqOneByOne:Bernoulli | 50 | `~.` | wald | 0.051 | 0.949 | 0.0067 | 0.1 | 0.9 | ok |
| SeqOneByOne:Bernoulli | 200 | `~.` | wald | 0.032 | 0.968 | -0.0075 | 0.0625 | 0.938 | ok |
| SeqOneByOne:Bernoulli | 1000 | `~.` | wald | 0.049 | 0.951 | -0.045 | 0.0525 | 0.948 | ok |
| SeqOneByOne:Bernoulli | 50 | `~1` | rand | 0.063 |  | 0.0067 | 0.05 | 0.95 | ok |
| SeqOneByOne:Bernoulli | 200 | `~1` | rand | 0.042 |  | -0.0075 | 0.05 | 0.95 | ok |
| SeqOneByOne:Bernoulli | 1000 | `~1` | rand | 0.051 |  | -0.045 | 0.05 | 0.95 | ok |
| SeqOneByOne:Bernoulli | 50 | `~1` | wald | 0.051 | 0.949 | 0.0067 | 0.1 | 0.9 | ok |
| SeqOneByOne:Bernoulli | 200 | `~1` | wald | 0.032 | 0.968 | -0.0075 | 0.0625 | 0.938 | ok |
| SeqOneByOne:Bernoulli | 1000 | `~1` | wald | 0.049 | 0.951 | -0.045 | 0.0525 | 0.948 | ok |
| SeqOneByOne:Bernoulli@0.2 | 50 | `~.` | rand | 0.045 |  | 0.34 | 0.05 | 0.95 | ok |
| SeqOneByOne:Bernoulli@0.2 | 200 | `~.` | rand | 0.049 |  | 0.19 | 0.05 | 0.95 | ok |
| SeqOneByOne:Bernoulli@0.2 | 1000 | `~.` | rand | 0.047 |  | 0.14 | 0.05 | 0.95 | ok |
| SeqOneByOne:Bernoulli@0.2 | 50 | `~.` | wald | 0.045 | 0.955 | 0.34 | 0.1 | 0.9 | ok |
| SeqOneByOne:Bernoulli@0.2 | 200 | `~.` | wald | 0.043 | 0.957 | 0.19 | 0.1 | 0.9 | ok |
| SeqOneByOne:Bernoulli@0.2 | 1000 | `~.` | wald | 0.034 | 0.966 | 0.14 | 0.0625 | 0.938 | ok |
| SeqOneByOne:Bernoulli@0.2 | 50 | `~1` | rand | 0.045 |  | 0.34 | 0.05 | 0.95 | ok |
| SeqOneByOne:Bernoulli@0.2 | 200 | `~1` | rand | 0.049 |  | 0.19 | 0.05 | 0.95 | ok |
| SeqOneByOne:Bernoulli@0.2 | 1000 | `~1` | rand | 0.047 |  | 0.14 | 0.05 | 0.95 | ok |
| SeqOneByOne:Bernoulli@0.2 | 50 | `~1` | wald | 0.045 | 0.955 | 0.34 | 0.1 | 0.9 | ok |
| SeqOneByOne:Bernoulli@0.2 | 200 | `~1` | wald | 0.043 | 0.957 | 0.19 | 0.1 | 0.9 | ok |
| SeqOneByOne:Bernoulli@0.2 | 1000 | `~1` | wald | 0.034 | 0.966 | 0.14 | 0.0625 | 0.938 | ok |
| SeqOneByOne:Efron | 50 | `~.` | rand | 0.045 |  | 0.025 | 0.05 | 0.95 | ok |
| SeqOneByOne:Efron | 200 | `~.` | rand | 0.058 |  | -0.045 | 0.05 | 0.95 | ok |
| SeqOneByOne:Efron | 1000 | `~.` | rand | 0.051 |  | -0.0096 | 0.05 | 0.95 | ok |
| SeqOneByOne:Efron | 50 | `~.` | wald | 0.046 | 0.954 | 0.025 | 0.1 | 0.9 | ok |
| SeqOneByOne:Efron | 200 | `~.` | wald | 0.036 | 0.964 | -0.045 | 0.0625 | 0.938 | ok |
| SeqOneByOne:Efron | 1000 | `~.` | wald | 0.048 | 0.952 | -0.0096 | 0.0525 | 0.948 | ok |
| SeqOneByOne:Efron | 50 | `~1` | rand | 0.045 |  | 0.025 | 0.05 | 0.95 | ok |
| SeqOneByOne:Efron | 200 | `~1` | rand | 0.058 |  | -0.045 | 0.05 | 0.95 | ok |
| SeqOneByOne:Efron | 1000 | `~1` | rand | 0.051 |  | -0.0096 | 0.05 | 0.95 | ok |
| SeqOneByOne:Efron | 50 | `~1` | wald | 0.046 | 0.954 | 0.025 | 0.1 | 0.9 | ok |
| SeqOneByOne:Efron | 200 | `~1` | wald | 0.036 | 0.964 | -0.045 | 0.0625 | 0.938 | ok |
| SeqOneByOne:Efron | 1000 | `~1` | wald | 0.048 | 0.952 | -0.0096 | 0.0525 | 0.948 | ok |
| SeqOneByOne:iBCRD | 50 | `~.` | rand | 0.046 |  | -0.02 | 0.05 | 0.95 | ok |
| SeqOneByOne:iBCRD | 200 | `~.` | rand | 0.059 |  | -0.0022 | 0.05 | 0.95 | ok |
| SeqOneByOne:iBCRD | 1000 | `~.` | rand | 0.054 |  | 0.028 | 0.05 | 0.95 | ok |
| SeqOneByOne:iBCRD | 50 | `~.` | wald | 0.035 | 0.965 | -0.02 | 0.1 | 0.9 | ok |
| SeqOneByOne:iBCRD | 200 | `~.` | wald | 0.047 | 0.953 | -0.0022 | 0.0625 | 0.938 | ok |
| SeqOneByOne:iBCRD | 1000 | `~.` | wald | 0.039 | 0.961 | 0.028 | 0.0525 | 0.948 | ok |
| SeqOneByOne:iBCRD | 50 | `~1` | rand | 0.046 |  | -0.02 | 0.05 | 0.95 | ok |
| SeqOneByOne:iBCRD | 200 | `~1` | rand | 0.059 |  | -0.0022 | 0.05 | 0.95 | ok |
| SeqOneByOne:iBCRD | 1000 | `~1` | rand | 0.054 |  | 0.028 | 0.05 | 0.95 | ok |
| SeqOneByOne:iBCRD | 50 | `~1` | wald | 0.035 | 0.965 | -0.02 | 0.1 | 0.9 | ok |
| SeqOneByOne:iBCRD | 200 | `~1` | wald | 0.047 | 0.953 | -0.0022 | 0.0625 | 0.938 | ok |
| SeqOneByOne:iBCRD | 1000 | `~1` | wald | 0.039 | 0.961 | 0.028 | 0.0525 | 0.948 | ok |
| SeqOneByOne:iBCRD@0.2 | 50 | `~.` | rand | 0.051 |  | 0.32 | 0.05 | 0.95 | ok |
| SeqOneByOne:iBCRD@0.2 | 200 | `~.` | rand | 0.044 |  | 0.19 | 0.05 | 0.95 | ok |
| SeqOneByOne:iBCRD@0.2 | 1000 | `~.` | rand | 0.048 |  | 0.14 | 0.05 | 0.95 | ok |
| SeqOneByOne:iBCRD@0.2 | 50 | `~.` | wald | 0.046 | 0.954 | 0.32 | 0.1 | 0.9 | ok |
| SeqOneByOne:iBCRD@0.2 | 200 | `~.` | wald | 0.041 | 0.959 | 0.19 | 0.1 | 0.9 | ok |
| SeqOneByOne:iBCRD@0.2 | 1000 | `~.` | wald | 0.038 | 0.962 | 0.14 | 0.0625 | 0.938 | ok |
| SeqOneByOne:iBCRD@0.2 | 50 | `~1` | rand | 0.051 |  | 0.32 | 0.05 | 0.95 | ok |
| SeqOneByOne:iBCRD@0.2 | 200 | `~1` | rand | 0.044 |  | 0.19 | 0.05 | 0.95 | ok |
| SeqOneByOne:iBCRD@0.2 | 1000 | `~1` | rand | 0.048 |  | 0.14 | 0.05 | 0.95 | ok |
| SeqOneByOne:iBCRD@0.2 | 50 | `~1` | wald | 0.046 | 0.954 | 0.32 | 0.1 | 0.9 | ok |
| SeqOneByOne:iBCRD@0.2 | 200 | `~1` | wald | 0.041 | 0.959 | 0.19 | 0.1 | 0.9 | ok |
| SeqOneByOne:iBCRD@0.2 | 1000 | `~1` | wald | 0.038 | 0.962 | 0.14 | 0.0625 | 0.938 | ok |
| SeqOneByOne:KK14 | 50 | `~.` | rand | 0.054 |  | 0.015 | 0.05 | 0.95 | ok |
| SeqOneByOne:KK14 | 200 | `~.` | rand | 0.048 |  | 0.038 | 0.05 | 0.95 | ok |
| SeqOneByOne:KK14 | 1000 | `~.` | rand | 0.042 |  | 0.01 | 0.05 | 0.95 | ok |
| SeqOneByOne:KK14 | 50 | `~.` | wald | 0.037 | 0.963 | 0.015 | 0.1 | 0.9 | ok |
| SeqOneByOne:KK14 | 200 | `~.` | wald | 0.024 | 0.976 | 0.038 | 0.0625 | 0.938 | ok |
| SeqOneByOne:KK14 | 1000 | `~.` | wald | 0.013 | 0.987 | 0.01 | 0.0525 | 0.948 | ok |
| SeqOneByOne:KK14 | 50 | `~1` | rand | 0.054 |  | 0.015 | 0.05 | 0.95 | ok |
| SeqOneByOne:KK14 | 200 | `~1` | rand | 0.048 |  | 0.038 | 0.05 | 0.95 | ok |
| SeqOneByOne:KK14 | 1000 | `~1` | rand | 0.042 |  | 0.01 | 0.05 | 0.95 | ok |
| SeqOneByOne:KK14 | 50 | `~1` | wald | 0.037 | 0.963 | 0.015 | 0.1 | 0.9 | ok |
| SeqOneByOne:KK14 | 200 | `~1` | wald | 0.024 | 0.976 | 0.038 | 0.0625 | 0.938 | ok |
| SeqOneByOne:KK14 | 1000 | `~1` | wald | 0.013 | 0.987 | 0.01 | 0.0525 | 0.948 | ok |
| SeqOneByOne:KK21 | 50 | `~.` | rand | 0.052 |  | -0.043 | 0.05 | 0.95 | ok |
| SeqOneByOne:KK21 | 200 | `~.` | rand | 0.052 |  | 0.011 | 0.05 | 0.95 | ok |
| SeqOneByOne:KK21 | 1000 | `~.` | rand | 0.05 |  | 0.008 | 0.05 | 0.95 | ok |
| SeqOneByOne:KK21 | 50 | `~.` | wald | 0.031 | 0.969 | -0.043 | 0.1 | 0.9 | ok |
| SeqOneByOne:KK21 | 200 | `~.` | wald | 0.017 | 0.983 | 0.011 | 0.0625 | 0.938 | ok |
| SeqOneByOne:KK21 | 1000 | `~.` | wald | 0.023 | 0.977 | 0.008 | 0.0525 | 0.948 | ok |
| SeqOneByOne:KK21 | 50 | `~1` | rand | 0.052 |  | -0.043 | 0.05 | 0.95 | ok |
| SeqOneByOne:KK21 | 200 | `~1` | rand | 0.052 |  | 0.011 | 0.05 | 0.95 | ok |
| SeqOneByOne:KK21 | 1000 | `~1` | rand | 0.05 |  | 0.008 | 0.05 | 0.95 | ok |
| SeqOneByOne:KK21 | 50 | `~1` | wald | 0.031 | 0.969 | -0.043 | 0.1 | 0.9 | ok |
| SeqOneByOne:KK21 | 200 | `~1` | wald | 0.017 | 0.983 | 0.011 | 0.0625 | 0.938 | ok |
| SeqOneByOne:KK21 | 1000 | `~1` | wald | 0.023 | 0.977 | 0.008 | 0.0525 | 0.948 | ok |
| SeqOneByOne:KK21stepwise | 50 | `~.` | rand | 0.061 |  | -0.036 | 0.05 | 0.95 | ok |
| SeqOneByOne:KK21stepwise | 200 | `~.` | rand | 0.052 |  | 0.036 | 0.05 | 0.95 | ok |
| SeqOneByOne:KK21stepwise | 1000 | `~.` | rand | 0.04 |  | 0.014 | 0.05 | 0.95 | ok |
| SeqOneByOne:KK21stepwise | 50 | `~.` | wald | 0.036 | 0.964 | -0.036 | 0.1 | 0.9 | ok |
| SeqOneByOne:KK21stepwise | 200 | `~.` | wald | 0.022 | 0.978 | 0.036 | 0.0625 | 0.938 | ok |
| SeqOneByOne:KK21stepwise | 1000 | `~.` | wald | 0.02 | 0.98 | 0.014 | 0.0525 | 0.948 | ok |
| SeqOneByOne:KK21stepwise | 50 | `~1` | rand | 0.061 |  | -0.036 | 0.05 | 0.95 | ok |
| SeqOneByOne:KK21stepwise | 200 | `~1` | rand | 0.052 |  | 0.036 | 0.05 | 0.95 | ok |
| SeqOneByOne:KK21stepwise | 1000 | `~1` | rand | 0.04 |  | 0.014 | 0.05 | 0.95 | ok |
| SeqOneByOne:KK21stepwise | 50 | `~1` | wald | 0.036 | 0.964 | -0.036 | 0.1 | 0.9 | ok |
| SeqOneByOne:KK21stepwise | 200 | `~1` | wald | 0.022 | 0.978 | 0.036 | 0.0625 | 0.938 | ok |
| SeqOneByOne:KK21stepwise | 1000 | `~1` | wald | 0.02 | 0.98 | 0.014 | 0.0525 | 0.948 | ok |
| SeqOneByOne:PocockSimon | 50 | `~.` | rand | 0.049 |  | 0.01 | 0.05 | 0.95 | ok |
| SeqOneByOne:PocockSimon | 200 | `~.` | rand | 0.058 |  | -0.056 | 0.05 | 0.95 | ok |
| SeqOneByOne:PocockSimon | 1000 | `~.` | rand | 0.057 |  | 0.0051 | 0.05 | 0.95 | ok |
| SeqOneByOne:PocockSimon | 50 | `~.` | wald | 0.038 | 0.962 | 0.01 | 0.1 | 0.9 | ok |
| SeqOneByOne:PocockSimon | 200 | `~.` | wald | 0.041 | 0.959 | -0.056 | 0.0625 | 0.938 | ok |
| SeqOneByOne:PocockSimon | 1000 | `~.` | wald | 0.047 | 0.953 | 0.0051 | 0.0525 | 0.948 | ok |
| SeqOneByOne:PocockSimon | 50 | `~1` | rand | 0.049 |  | 0.01 | 0.05 | 0.95 | ok |
| SeqOneByOne:PocockSimon | 200 | `~1` | rand | 0.058 |  | -0.056 | 0.05 | 0.95 | ok |
| SeqOneByOne:PocockSimon | 1000 | `~1` | rand | 0.057 |  | 0.0051 | 0.05 | 0.95 | ok |
| SeqOneByOne:PocockSimon | 50 | `~1` | wald | 0.038 | 0.962 | 0.01 | 0.1 | 0.9 | ok |
| SeqOneByOne:PocockSimon | 200 | `~1` | wald | 0.041 | 0.959 | -0.056 | 0.0625 | 0.938 | ok |
| SeqOneByOne:PocockSimon | 1000 | `~1` | wald | 0.047 | 0.953 | 0.0051 | 0.0525 | 0.948 | ok |
| SeqOneByOne:RandomBlockSize | 50 | `~.` | rand | 0.053 |  | -0.038 | 0.05 | 0.95 | ok |
| SeqOneByOne:RandomBlockSize | 200 | `~.` | rand | 0.056 |  | -0.0016 | 0.05 | 0.95 | ok |
| SeqOneByOne:RandomBlockSize | 1000 | `~.` | rand | 0.057 |  | -0.026 | 0.05 | 0.95 | ok |
| SeqOneByOne:RandomBlockSize | 50 | `~.` | wald | 0.05 | 0.95 | -0.038 | 0.1 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize | 200 | `~.` | wald | 0.039 | 0.961 | -0.0016 | 0.0625 | 0.938 | ok |
| SeqOneByOne:RandomBlockSize | 1000 | `~.` | wald | 0.039 | 0.961 | -0.026 | 0.0525 | 0.948 | ok |
| SeqOneByOne:RandomBlockSize | 50 | `~1` | rand | 0.053 |  | -0.038 | 0.05 | 0.95 | ok |
| SeqOneByOne:RandomBlockSize | 200 | `~1` | rand | 0.056 |  | -0.0016 | 0.05 | 0.95 | ok |
| SeqOneByOne:RandomBlockSize | 1000 | `~1` | rand | 0.057 |  | -0.026 | 0.05 | 0.95 | ok |
| SeqOneByOne:RandomBlockSize | 50 | `~1` | wald | 0.05 | 0.95 | -0.038 | 0.1 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize | 200 | `~1` | wald | 0.039 | 0.961 | -0.0016 | 0.0625 | 0.938 | ok |
| SeqOneByOne:RandomBlockSize | 1000 | `~1` | wald | 0.039 | 0.961 | -0.026 | 0.0525 | 0.948 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | `~.` | rand | 0.052 |  | 0.34 | 0.05 | 0.95 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | `~.` | rand | 0.06 |  | 0.25 | 0.05 | 0.95 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 1000 | `~.` | rand | 0.061 |  | 0.12 | 0.05 | 0.95 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | `~.` | wald | 0.05 | 0.95 | 0.34 | 0.1 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | `~.` | wald | 0.033 | 0.967 | 0.25 | 0.1 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 1000 | `~.` | wald | 0.048 | 0.952 | 0.12 | 0.0625 | 0.938 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | `~1` | rand | 0.052 |  | 0.34 | 0.05 | 0.95 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | `~1` | rand | 0.06 |  | 0.25 | 0.05 | 0.95 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 1000 | `~1` | rand | 0.061 |  | 0.12 | 0.05 | 0.95 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | `~1` | wald | 0.05 | 0.95 | 0.34 | 0.1 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | `~1` | wald | 0.033 | 0.967 | 0.25 | 0.1 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 1000 | `~1` | wald | 0.048 | 0.952 | 0.12 | 0.0625 | 0.938 | ok |
| SeqOneByOne:SPBR | 50 | `~.` | rand | 0.055 |  | -0.00032 | 0.05 | 0.95 | ok |
| SeqOneByOne:SPBR | 200 | `~.` | rand | 0.051 |  | -0.00026 | 0.05 | 0.95 | ok |
| SeqOneByOne:SPBR | 1000 | `~.` | rand | 0.054 |  | 0.023 | 0.05 | 0.95 | ok |
| SeqOneByOne:SPBR | 50 | `~.` | wald | 0.051 | 0.949 | -0.00032 | 0.1 | 0.9 | ok |
| SeqOneByOne:SPBR | 200 | `~.` | wald | 0.042 | 0.958 | -0.00026 | 0.0625 | 0.938 | ok |
| SeqOneByOne:SPBR | 1000 | `~.` | wald | 0.037 | 0.963 | 0.023 | 0.0525 | 0.948 | ok |
| SeqOneByOne:SPBR | 50 | `~1` | rand | 0.055 |  | -0.00032 | 0.05 | 0.95 | ok |
| SeqOneByOne:SPBR | 200 | `~1` | rand | 0.051 |  | -0.00026 | 0.05 | 0.95 | ok |
| SeqOneByOne:SPBR | 1000 | `~1` | rand | 0.054 |  | 0.023 | 0.05 | 0.95 | ok |
| SeqOneByOne:SPBR | 50 | `~1` | wald | 0.051 | 0.949 | -0.00032 | 0.1 | 0.9 | ok |
| SeqOneByOne:SPBR | 200 | `~1` | wald | 0.042 | 0.958 | -0.00026 | 0.0625 | 0.938 | ok |
| SeqOneByOne:SPBR | 1000 | `~1` | wald | 0.037 | 0.963 | 0.023 | 0.0525 | 0.948 | ok |
| SeqOneByOne:SPBR@0.2 | 50 | `~.` | rand | 0.056 |  | 0.32 | 0.05 | 0.95 | ok |
| SeqOneByOne:SPBR@0.2 | 200 | `~.` | rand | 0.056 |  | 0.19 | 0.05 | 0.95 | ok |
| SeqOneByOne:SPBR@0.2 | 1000 | `~.` | rand | 0.05 |  | 0.15 | 0.05 | 0.95 | ok |
| SeqOneByOne:SPBR@0.2 | 50 | `~.` | wald | 0.05 | 0.95 | 0.32 | 0.1 | 0.9 | ok |
| SeqOneByOne:SPBR@0.2 | 200 | `~.` | wald | 0.052 | 0.948 | 0.19 | 0.1 | 0.9 | ok |
| SeqOneByOne:SPBR@0.2 | 1000 | `~.` | wald | 0.034 | 0.966 | 0.15 | 0.0625 | 0.938 | ok |
| SeqOneByOne:SPBR@0.2 | 50 | `~1` | rand | 0.056 |  | 0.32 | 0.05 | 0.95 | ok |
| SeqOneByOne:SPBR@0.2 | 200 | `~1` | rand | 0.056 |  | 0.19 | 0.05 | 0.95 | ok |
| SeqOneByOne:SPBR@0.2 | 1000 | `~1` | rand | 0.05 |  | 0.15 | 0.05 | 0.95 | ok |
| SeqOneByOne:SPBR@0.2 | 50 | `~1` | wald | 0.05 | 0.95 | 0.32 | 0.1 | 0.9 | ok |
| SeqOneByOne:SPBR@0.2 | 200 | `~1` | wald | 0.052 | 0.948 | 0.19 | 0.1 | 0.9 | ok |
| SeqOneByOne:SPBR@0.2 | 1000 | `~1` | wald | 0.034 | 0.966 | 0.15 | 0.0625 | 0.938 | ok |
| SeqOneByOne:Urn | 50 | `~.` | rand | 0.059 |  | -0.034 | 0.05 | 0.95 | ok |
| SeqOneByOne:Urn | 200 | `~.` | rand | 0.056 |  | -0.0036 | 0.05 | 0.95 | ok |
| SeqOneByOne:Urn | 1000 | `~.` | rand | 0.048 |  | 0.019 | 0.05 | 0.95 | ok |
| SeqOneByOne:Urn | 50 | `~.` | wald | 0.051 | 0.949 | -0.034 | 0.1 | 0.9 | ok |
| SeqOneByOne:Urn | 200 | `~.` | wald | 0.044 | 0.956 | -0.0036 | 0.0625 | 0.938 | ok |
| SeqOneByOne:Urn | 1000 | `~.` | wald | 0.04 | 0.96 | 0.019 | 0.0525 | 0.948 | ok |
| SeqOneByOne:Urn | 50 | `~1` | rand | 0.059 |  | -0.034 | 0.05 | 0.95 | ok |
| SeqOneByOne:Urn | 200 | `~1` | rand | 0.056 |  | -0.0036 | 0.05 | 0.95 | ok |
| SeqOneByOne:Urn | 1000 | `~1` | rand | 0.048 |  | 0.019 | 0.05 | 0.95 | ok |
| SeqOneByOne:Urn | 50 | `~1` | wald | 0.051 | 0.949 | -0.034 | 0.1 | 0.9 | ok |
| SeqOneByOne:Urn | 200 | `~1` | wald | 0.044 | 0.956 | -0.0036 | 0.0625 | 0.938 | ok |
| SeqOneByOne:Urn | 1000 | `~1` | wald | 0.04 | 0.96 | 0.019 | 0.0525 | 0.948 | ok |

Power effects: 768 cells (176 failing coverage).

| design | n | effect | formula | procedure | power | coverage of the true estimand | coverage level | verdict |
|---|---|---|---|---|---|---|---|---|
| Fixed:Bernoulli | 50 | power20 | `~.` | rand | 0.122 |  | 0.95 | ok |
| Fixed:Bernoulli | 200 | power20 | `~.` | rand | 0.12 |  | 0.95 | ok |
| Fixed:Bernoulli | 50 | power50 | `~.` | rand | 0.234 |  | 0.95 | ok |
| Fixed:Bernoulli | 200 | power50 | `~.` | rand | 0.248 |  | 0.95 | ok |
| Fixed:Bernoulli | 50 | power80 | `~.` | rand | 0.37 |  | 0.95 | ok |
| Fixed:Bernoulli | 200 | power80 | `~.` | rand | 0.44 |  | 0.95 | ok |
| Fixed:Bernoulli | 50 | power20 | `~.` | wald | 0.118 | 0.912 | 0.9 | ok |
| Fixed:Bernoulli | 200 | power20 | `~.` | wald | 0.096 | 0.93 | 0.938 | ok |
| Fixed:Bernoulli | 50 | power50 | `~.` | wald | 0.248 | 0.734 | 0.9 | **FAIL** |
| Fixed:Bernoulli | 200 | power50 | `~.` | wald | 0.236 | 0.926 | 0.938 | ok |
| Fixed:Bernoulli | 50 | power80 | `~.` | wald | 0.452 | 0.526 | 0.9 | **FAIL** |
| Fixed:Bernoulli | 200 | power80 | `~.` | wald | 0.43 | 0.872 | 0.938 | **FAIL** |
| Fixed:Bernoulli | 50 | power20 | `~1` | rand | 0.122 |  | 0.95 | ok |
| Fixed:Bernoulli | 200 | power20 | `~1` | rand | 0.12 |  | 0.95 | ok |
| Fixed:Bernoulli | 50 | power50 | `~1` | rand | 0.234 |  | 0.95 | ok |
| Fixed:Bernoulli | 200 | power50 | `~1` | rand | 0.248 |  | 0.95 | ok |
| Fixed:Bernoulli | 50 | power80 | `~1` | rand | 0.37 |  | 0.95 | ok |
| Fixed:Bernoulli | 200 | power80 | `~1` | rand | 0.44 |  | 0.95 | ok |
| Fixed:Bernoulli | 50 | power20 | `~1` | wald | 0.118 | 0.912 | 0.9 | ok |
| Fixed:Bernoulli | 200 | power20 | `~1` | wald | 0.096 | 0.93 | 0.938 | ok |
| Fixed:Bernoulli | 50 | power50 | `~1` | wald | 0.248 | 0.734 | 0.9 | **FAIL** |
| Fixed:Bernoulli | 200 | power50 | `~1` | wald | 0.236 | 0.926 | 0.938 | ok |
| Fixed:Bernoulli | 50 | power80 | `~1` | wald | 0.452 | 0.526 | 0.9 | **FAIL** |
| Fixed:Bernoulli | 200 | power80 | `~1` | wald | 0.43 | 0.872 | 0.938 | **FAIL** |
| Fixed:Bernoulli@0.2 | 50 | power20 | `~.` | rand | 0.094 |  | 0.95 | ok |
| Fixed:Bernoulli@0.2 | 200 | power20 | `~.` | rand | 0.084 |  | 0.95 | ok |
| Fixed:Bernoulli@0.2 | 50 | power50 | `~.` | rand | 0.15 |  | 0.95 | ok |
| Fixed:Bernoulli@0.2 | 200 | power50 | `~.` | rand | 0.182 |  | 0.95 | ok |
| Fixed:Bernoulli@0.2 | 50 | power80 | `~.` | rand | 0.276 |  | 0.95 | ok |
| Fixed:Bernoulli@0.2 | 200 | power80 | `~.` | rand | 0.286 |  | 0.95 | ok |
| Fixed:Bernoulli@0.2 | 50 | power20 | `~.` | wald | 0.13 | 0.844 | 0.9 | **FAIL** |
| Fixed:Bernoulli@0.2 | 200 | power20 | `~.` | wald | 0.064 | 0.946 | 0.9 | ok |
| Fixed:Bernoulli@0.2 | 50 | power50 | `~.` | wald | 0.226 | 0.756 | 0.9 | **FAIL** |
| Fixed:Bernoulli@0.2 | 200 | power50 | `~.` | wald | 0.146 | 0.94 | 0.9 | ok |
| Fixed:Bernoulli@0.2 | 50 | power80 | `~.` | wald | 0.382 | 0.678 | 0.9 | **FAIL** |
| Fixed:Bernoulli@0.2 | 200 | power80 | `~.` | wald | 0.268 | 0.912 | 0.9 | ok |
| Fixed:Bernoulli@0.2 | 50 | power20 | `~1` | rand | 0.094 |  | 0.95 | ok |
| Fixed:Bernoulli@0.2 | 200 | power20 | `~1` | rand | 0.084 |  | 0.95 | ok |
| Fixed:Bernoulli@0.2 | 50 | power50 | `~1` | rand | 0.15 |  | 0.95 | ok |
| Fixed:Bernoulli@0.2 | 200 | power50 | `~1` | rand | 0.182 |  | 0.95 | ok |
| Fixed:Bernoulli@0.2 | 50 | power80 | `~1` | rand | 0.276 |  | 0.95 | ok |
| Fixed:Bernoulli@0.2 | 200 | power80 | `~1` | rand | 0.286 |  | 0.95 | ok |
| Fixed:Bernoulli@0.2 | 50 | power20 | `~1` | wald | 0.13 | 0.844 | 0.9 | **FAIL** |
| Fixed:Bernoulli@0.2 | 200 | power20 | `~1` | wald | 0.064 | 0.946 | 0.9 | ok |
| Fixed:Bernoulli@0.2 | 50 | power50 | `~1` | wald | 0.226 | 0.756 | 0.9 | **FAIL** |
| Fixed:Bernoulli@0.2 | 200 | power50 | `~1` | wald | 0.146 | 0.94 | 0.9 | ok |
| Fixed:Bernoulli@0.2 | 50 | power80 | `~1` | wald | 0.382 | 0.678 | 0.9 | **FAIL** |
| Fixed:Bernoulli@0.2 | 200 | power80 | `~1` | wald | 0.268 | 0.912 | 0.9 | ok |
| Fixed:BinaryMatch | 50 | power20 | `~.` | rand | 0.116 |  | 0.95 | ok |
| Fixed:BinaryMatch | 200 | power20 | `~.` | rand | 0.138 |  | 0.95 | ok |
| Fixed:BinaryMatch | 50 | power50 | `~.` | rand | 0.254 |  | 0.95 | ok |
| Fixed:BinaryMatch | 200 | power50 | `~.` | rand | 0.318 |  | 0.95 | ok |
| Fixed:BinaryMatch | 50 | power80 | `~.` | rand | 0.432 |  | 0.95 | ok |
| Fixed:BinaryMatch | 200 | power80 | `~.` | rand | 0.528 |  | 0.95 | ok |
| Fixed:BinaryMatch | 50 | power20 | `~.` | wald | 0.068 | 0.934 | 0.9 | ok |
| Fixed:BinaryMatch | 200 | power20 | `~.` | wald | 0.07 | 0.968 | 0.938 | ok |
| Fixed:BinaryMatch | 50 | power50 | `~.` | wald | 0.214 | 0.766 | 0.9 | **FAIL** |
| Fixed:BinaryMatch | 200 | power50 | `~.` | wald | 0.208 | 0.964 | 0.938 | ok |
| Fixed:BinaryMatch | 50 | power80 | `~.` | wald | 0.432 | 0.522 | 0.9 | **FAIL** |
| Fixed:BinaryMatch | 200 | power80 | `~.` | wald | 0.408 | 0.916 | 0.938 | ok |
| Fixed:BinaryMatch | 50 | power20 | `~1` | rand | 0.116 |  | 0.95 | ok |
| Fixed:BinaryMatch | 200 | power20 | `~1` | rand | 0.138 |  | 0.95 | ok |
| Fixed:BinaryMatch | 50 | power50 | `~1` | rand | 0.254 |  | 0.95 | ok |
| Fixed:BinaryMatch | 200 | power50 | `~1` | rand | 0.318 |  | 0.95 | ok |
| Fixed:BinaryMatch | 50 | power80 | `~1` | rand | 0.432 |  | 0.95 | ok |
| Fixed:BinaryMatch | 200 | power80 | `~1` | rand | 0.528 |  | 0.95 | ok |
| Fixed:BinaryMatch | 50 | power20 | `~1` | wald | 0.068 | 0.934 | 0.9 | ok |
| Fixed:BinaryMatch | 200 | power20 | `~1` | wald | 0.07 | 0.968 | 0.938 | ok |
| Fixed:BinaryMatch | 50 | power50 | `~1` | wald | 0.214 | 0.766 | 0.9 | **FAIL** |
| Fixed:BinaryMatch | 200 | power50 | `~1` | wald | 0.208 | 0.964 | 0.938 | ok |
| Fixed:BinaryMatch | 50 | power80 | `~1` | wald | 0.432 | 0.522 | 0.9 | **FAIL** |
| Fixed:BinaryMatch | 200 | power80 | `~1` | wald | 0.408 | 0.916 | 0.938 | ok |
| Fixed:Blocking | 50 | power20 | `~.` | rand | 0.098 |  | 0.95 | ok |
| Fixed:Blocking | 200 | power20 | `~.` | rand | 0.116 |  | 0.95 | ok |
| Fixed:Blocking | 50 | power50 | `~.` | rand | 0.204 |  | 0.95 | ok |
| Fixed:Blocking | 200 | power50 | `~.` | rand | 0.276 |  | 0.95 | ok |
| Fixed:Blocking | 50 | power80 | `~.` | rand | 0.356 |  | 0.95 | ok |
| Fixed:Blocking | 200 | power80 | `~.` | rand | 0.478 |  | 0.95 | ok |
| Fixed:Blocking | 50 | power20 | `~.` | wald | 0.1 | 0.91 | 0.9 | ok |
| Fixed:Blocking | 200 | power20 | `~.` | wald | 0.098 | 0.974 | 0.938 | ok |
| Fixed:Blocking | 50 | power50 | `~.` | wald | 0.236 | 0.728 | 0.9 | **FAIL** |
| Fixed:Blocking | 200 | power50 | `~.` | wald | 0.254 | 0.972 | 0.938 | ok |
| Fixed:Blocking | 50 | power80 | `~.` | wald | 0.454 | 0.488 | 0.9 | **FAIL** |
| Fixed:Blocking | 200 | power80 | `~.` | wald | 0.45 | 0.9 | 0.938 | **FAIL** |
| Fixed:Blocking | 50 | power20 | `~1` | rand | 0.098 |  | 0.95 | ok |
| Fixed:Blocking | 200 | power20 | `~1` | rand | 0.116 |  | 0.95 | ok |
| Fixed:Blocking | 50 | power50 | `~1` | rand | 0.204 |  | 0.95 | ok |
| Fixed:Blocking | 200 | power50 | `~1` | rand | 0.276 |  | 0.95 | ok |
| Fixed:Blocking | 50 | power80 | `~1` | rand | 0.356 |  | 0.95 | ok |
| Fixed:Blocking | 200 | power80 | `~1` | rand | 0.478 |  | 0.95 | ok |
| Fixed:Blocking | 50 | power20 | `~1` | wald | 0.1 | 0.91 | 0.9 | ok |
| Fixed:Blocking | 200 | power20 | `~1` | wald | 0.098 | 0.974 | 0.938 | ok |
| Fixed:Blocking | 50 | power50 | `~1` | wald | 0.236 | 0.728 | 0.9 | **FAIL** |
| Fixed:Blocking | 200 | power50 | `~1` | wald | 0.254 | 0.972 | 0.938 | ok |
| Fixed:Blocking | 50 | power80 | `~1` | wald | 0.454 | 0.488 | 0.9 | **FAIL** |
| Fixed:Blocking | 200 | power80 | `~1` | wald | 0.45 | 0.9 | 0.938 | **FAIL** |
| Fixed:Blocking@0.2 | 50 | power20 | `~.` | rand | 0.114 |  | 0.95 | ok |
| Fixed:Blocking@0.2 | 200 | power20 | `~.` | rand | 0.102 |  | 0.95 | ok |
| Fixed:Blocking@0.2 | 50 | power50 | `~.` | rand | 0.184 |  | 0.95 | ok |
| Fixed:Blocking@0.2 | 200 | power50 | `~.` | rand | 0.204 |  | 0.95 | ok |
| Fixed:Blocking@0.2 | 50 | power80 | `~.` | rand | 0.288 |  | 0.95 | ok |
| Fixed:Blocking@0.2 | 200 | power80 | `~.` | rand | 0.338 |  | 0.95 | ok |
| Fixed:Blocking@0.2 | 50 | power20 | `~.` | wald | 0.126 | 0.842 | 0.9 | **FAIL** |
| Fixed:Blocking@0.2 | 200 | power20 | `~.` | wald | 0.07 | 0.928 | 0.9 | ok |
| Fixed:Blocking@0.2 | 50 | power50 | `~.` | wald | 0.232 | 0.74 | 0.9 | **FAIL** |
| Fixed:Blocking@0.2 | 200 | power50 | `~.` | wald | 0.16 | 0.932 | 0.9 | ok |
| Fixed:Blocking@0.2 | 50 | power80 | `~.` | wald | 0.358 | 0.67 | 0.9 | **FAIL** |
| Fixed:Blocking@0.2 | 200 | power80 | `~.` | wald | 0.32 | 0.908 | 0.9 | ok |
| Fixed:Blocking@0.2 | 50 | power20 | `~1` | rand | 0.114 |  | 0.95 | ok |
| Fixed:Blocking@0.2 | 200 | power20 | `~1` | rand | 0.102 |  | 0.95 | ok |
| Fixed:Blocking@0.2 | 50 | power50 | `~1` | rand | 0.184 |  | 0.95 | ok |
| Fixed:Blocking@0.2 | 200 | power50 | `~1` | rand | 0.204 |  | 0.95 | ok |
| Fixed:Blocking@0.2 | 50 | power80 | `~1` | rand | 0.288 |  | 0.95 | ok |
| Fixed:Blocking@0.2 | 200 | power80 | `~1` | rand | 0.338 |  | 0.95 | ok |
| Fixed:Blocking@0.2 | 50 | power20 | `~1` | wald | 0.126 | 0.842 | 0.9 | **FAIL** |
| Fixed:Blocking@0.2 | 200 | power20 | `~1` | wald | 0.07 | 0.928 | 0.9 | ok |
| Fixed:Blocking@0.2 | 50 | power50 | `~1` | wald | 0.232 | 0.74 | 0.9 | **FAIL** |
| Fixed:Blocking@0.2 | 200 | power50 | `~1` | wald | 0.16 | 0.932 | 0.9 | ok |
| Fixed:Blocking@0.2 | 50 | power80 | `~1` | wald | 0.358 | 0.67 | 0.9 | **FAIL** |
| Fixed:Blocking@0.2 | 200 | power80 | `~1` | wald | 0.32 | 0.908 | 0.9 | ok |
| Fixed:Greedy | 50 | power20 | `~.` | rand | 0.124 |  | 0.95 | ok |
| Fixed:Greedy | 200 | power20 | `~.` | rand | 0.12 |  | 0.95 | ok |
| Fixed:Greedy | 50 | power50 | `~.` | rand | 0.29 |  | 0.95 | ok |
| Fixed:Greedy | 200 | power50 | `~.` | rand | 0.272 |  | 0.95 | ok |
| Fixed:Greedy | 50 | power80 | `~.` | rand | 0.476 |  | 0.95 | ok |
| Fixed:Greedy | 200 | power80 | `~.` | rand | 0.524 |  | 0.95 | ok |
| Fixed:Greedy | 50 | power20 | `~.` | wald | 0.07 | 0.95 | 0.9 | ok |
| Fixed:Greedy | 200 | power20 | `~.` | wald | 0.064 | 0.956 | 0.938 | ok |
| Fixed:Greedy | 50 | power50 | `~.` | wald | 0.224 | 0.78 | 0.9 | **FAIL** |
| Fixed:Greedy | 200 | power50 | `~.` | wald | 0.158 | 0.954 | 0.938 | ok |
| Fixed:Greedy | 50 | power80 | `~.` | wald | 0.452 | 0.526 | 0.9 | **FAIL** |
| Fixed:Greedy | 200 | power80 | `~.` | wald | 0.38 | 0.894 | 0.938 | **FAIL** |
| Fixed:Greedy | 50 | power20 | `~1` | rand | 0.124 |  | 0.95 | ok |
| Fixed:Greedy | 200 | power20 | `~1` | rand | 0.12 |  | 0.95 | ok |
| Fixed:Greedy | 50 | power50 | `~1` | rand | 0.29 |  | 0.95 | ok |
| Fixed:Greedy | 200 | power50 | `~1` | rand | 0.272 |  | 0.95 | ok |
| Fixed:Greedy | 50 | power80 | `~1` | rand | 0.476 |  | 0.95 | ok |
| Fixed:Greedy | 200 | power80 | `~1` | rand | 0.524 |  | 0.95 | ok |
| Fixed:Greedy | 50 | power20 | `~1` | wald | 0.07 | 0.95 | 0.9 | ok |
| Fixed:Greedy | 200 | power20 | `~1` | wald | 0.064 | 0.956 | 0.938 | ok |
| Fixed:Greedy | 50 | power50 | `~1` | wald | 0.224 | 0.78 | 0.9 | **FAIL** |
| Fixed:Greedy | 200 | power50 | `~1` | wald | 0.158 | 0.954 | 0.938 | ok |
| Fixed:Greedy | 50 | power80 | `~1` | wald | 0.452 | 0.526 | 0.9 | **FAIL** |
| Fixed:Greedy | 200 | power80 | `~1` | wald | 0.38 | 0.894 | 0.938 | **FAIL** |
| Fixed:Greedy@0.2 | 50 | power20 | `~.` | rand | 0.116 |  | 0.95 | ok |
| Fixed:Greedy@0.2 | 200 | power20 | `~.` | rand | 0.132 |  | 0.95 | ok |
| Fixed:Greedy@0.2 | 50 | power50 | `~.` | rand | 0.242 |  | 0.95 | ok |
| Fixed:Greedy@0.2 | 200 | power50 | `~.` | rand | 0.222 |  | 0.95 | ok |
| Fixed:Greedy@0.2 | 50 | power80 | `~.` | rand | 0.404 |  | 0.95 | ok |
| Fixed:Greedy@0.2 | 200 | power80 | `~.` | rand | 0.366 |  | 0.95 | ok |
| Fixed:Greedy@0.2 | 50 | power20 | `~.` | wald | 0.1 | 0.9 | 0.9 | ok |
| Fixed:Greedy@0.2 | 200 | power20 | `~.` | wald | 0.042 | 0.938 | 0.9 | ok |
| Fixed:Greedy@0.2 | 50 | power50 | `~.` | wald | 0.204 | 0.808 | 0.9 | **FAIL** |
| Fixed:Greedy@0.2 | 200 | power50 | `~.` | wald | 0.138 | 0.946 | 0.9 | ok |
| Fixed:Greedy@0.2 | 50 | power80 | `~.` | wald | 0.368 | 0.724 | 0.9 | **FAIL** |
| Fixed:Greedy@0.2 | 200 | power80 | `~.` | wald | 0.28 | 0.918 | 0.9 | ok |
| Fixed:Greedy@0.2 | 50 | power20 | `~1` | rand | 0.116 |  | 0.95 | ok |
| Fixed:Greedy@0.2 | 200 | power20 | `~1` | rand | 0.132 |  | 0.95 | ok |
| Fixed:Greedy@0.2 | 50 | power50 | `~1` | rand | 0.242 |  | 0.95 | ok |
| Fixed:Greedy@0.2 | 200 | power50 | `~1` | rand | 0.222 |  | 0.95 | ok |
| Fixed:Greedy@0.2 | 50 | power80 | `~1` | rand | 0.404 |  | 0.95 | ok |
| Fixed:Greedy@0.2 | 200 | power80 | `~1` | rand | 0.366 |  | 0.95 | ok |
| Fixed:Greedy@0.2 | 50 | power20 | `~1` | wald | 0.1 | 0.9 | 0.9 | ok |
| Fixed:Greedy@0.2 | 200 | power20 | `~1` | wald | 0.042 | 0.938 | 0.9 | ok |
| Fixed:Greedy@0.2 | 50 | power50 | `~1` | wald | 0.204 | 0.808 | 0.9 | **FAIL** |
| Fixed:Greedy@0.2 | 200 | power50 | `~1` | wald | 0.138 | 0.946 | 0.9 | ok |
| Fixed:Greedy@0.2 | 50 | power80 | `~1` | wald | 0.368 | 0.724 | 0.9 | **FAIL** |
| Fixed:Greedy@0.2 | 200 | power80 | `~1` | wald | 0.28 | 0.918 | 0.9 | ok |
| Fixed:GreedyDOptimal | 50 | power20 | `~.` | rand | 0.124 |  | 0.95 | ok |
| Fixed:GreedyDOptimal | 200 | power20 | `~.` | rand | 0.12 |  | 0.95 | ok |
| Fixed:GreedyDOptimal | 50 | power50 | `~.` | rand | 0.29 |  | 0.95 | ok |
| Fixed:GreedyDOptimal | 200 | power50 | `~.` | rand | 0.272 |  | 0.95 | ok |
| Fixed:GreedyDOptimal | 50 | power80 | `~.` | rand | 0.476 |  | 0.95 | ok |
| Fixed:GreedyDOptimal | 200 | power80 | `~.` | rand | 0.524 |  | 0.95 | ok |
| Fixed:GreedyDOptimal | 50 | power20 | `~.` | wald | 0.07 | 0.95 | 0.9 | ok |
| Fixed:GreedyDOptimal | 200 | power20 | `~.` | wald | 0.064 | 0.956 | 0.938 | ok |
| Fixed:GreedyDOptimal | 50 | power50 | `~.` | wald | 0.224 | 0.78 | 0.9 | **FAIL** |
| Fixed:GreedyDOptimal | 200 | power50 | `~.` | wald | 0.158 | 0.954 | 0.938 | ok |
| Fixed:GreedyDOptimal | 50 | power80 | `~.` | wald | 0.452 | 0.526 | 0.9 | **FAIL** |
| Fixed:GreedyDOptimal | 200 | power80 | `~.` | wald | 0.38 | 0.894 | 0.938 | **FAIL** |
| Fixed:GreedyDOptimal | 50 | power20 | `~1` | rand | 0.124 |  | 0.95 | ok |
| Fixed:GreedyDOptimal | 200 | power20 | `~1` | rand | 0.12 |  | 0.95 | ok |
| Fixed:GreedyDOptimal | 50 | power50 | `~1` | rand | 0.29 |  | 0.95 | ok |
| Fixed:GreedyDOptimal | 200 | power50 | `~1` | rand | 0.272 |  | 0.95 | ok |
| Fixed:GreedyDOptimal | 50 | power80 | `~1` | rand | 0.476 |  | 0.95 | ok |
| Fixed:GreedyDOptimal | 200 | power80 | `~1` | rand | 0.524 |  | 0.95 | ok |
| Fixed:GreedyDOptimal | 50 | power20 | `~1` | wald | 0.07 | 0.95 | 0.9 | ok |
| Fixed:GreedyDOptimal | 200 | power20 | `~1` | wald | 0.064 | 0.956 | 0.938 | ok |
| Fixed:GreedyDOptimal | 50 | power50 | `~1` | wald | 0.224 | 0.78 | 0.9 | **FAIL** |
| Fixed:GreedyDOptimal | 200 | power50 | `~1` | wald | 0.158 | 0.954 | 0.938 | ok |
| Fixed:GreedyDOptimal | 50 | power80 | `~1` | wald | 0.452 | 0.526 | 0.9 | **FAIL** |
| Fixed:GreedyDOptimal | 200 | power80 | `~1` | wald | 0.38 | 0.894 | 0.938 | **FAIL** |
| Fixed:GreedyDOptimal@0.2 | 50 | power20 | `~.` | rand | 0.116 |  | 0.95 | ok |
| Fixed:GreedyDOptimal@0.2 | 200 | power20 | `~.` | rand | 0.132 |  | 0.95 | ok |
| Fixed:GreedyDOptimal@0.2 | 50 | power50 | `~.` | rand | 0.242 |  | 0.95 | ok |
| Fixed:GreedyDOptimal@0.2 | 200 | power50 | `~.` | rand | 0.222 |  | 0.95 | ok |
| Fixed:GreedyDOptimal@0.2 | 50 | power80 | `~.` | rand | 0.404 |  | 0.95 | ok |
| Fixed:GreedyDOptimal@0.2 | 200 | power80 | `~.` | rand | 0.366 |  | 0.95 | ok |
| Fixed:GreedyDOptimal@0.2 | 50 | power20 | `~.` | wald | 0.1 | 0.9 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 200 | power20 | `~.` | wald | 0.042 | 0.938 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 50 | power50 | `~.` | wald | 0.204 | 0.808 | 0.9 | **FAIL** |
| Fixed:GreedyDOptimal@0.2 | 200 | power50 | `~.` | wald | 0.138 | 0.946 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 50 | power80 | `~.` | wald | 0.368 | 0.724 | 0.9 | **FAIL** |
| Fixed:GreedyDOptimal@0.2 | 200 | power80 | `~.` | wald | 0.28 | 0.918 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 50 | power20 | `~1` | rand | 0.116 |  | 0.95 | ok |
| Fixed:GreedyDOptimal@0.2 | 200 | power20 | `~1` | rand | 0.132 |  | 0.95 | ok |
| Fixed:GreedyDOptimal@0.2 | 50 | power50 | `~1` | rand | 0.242 |  | 0.95 | ok |
| Fixed:GreedyDOptimal@0.2 | 200 | power50 | `~1` | rand | 0.222 |  | 0.95 | ok |
| Fixed:GreedyDOptimal@0.2 | 50 | power80 | `~1` | rand | 0.404 |  | 0.95 | ok |
| Fixed:GreedyDOptimal@0.2 | 200 | power80 | `~1` | rand | 0.366 |  | 0.95 | ok |
| Fixed:GreedyDOptimal@0.2 | 50 | power20 | `~1` | wald | 0.1 | 0.9 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 200 | power20 | `~1` | wald | 0.042 | 0.938 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 50 | power50 | `~1` | wald | 0.204 | 0.808 | 0.9 | **FAIL** |
| Fixed:GreedyDOptimal@0.2 | 200 | power50 | `~1` | wald | 0.138 | 0.946 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 50 | power80 | `~1` | wald | 0.368 | 0.724 | 0.9 | **FAIL** |
| Fixed:GreedyDOptimal@0.2 | 200 | power80 | `~1` | wald | 0.28 | 0.918 | 0.9 | ok |
| Fixed:iBCRD | 50 | power20 | `~.` | rand | 0.104 |  | 0.95 | ok |
| Fixed:iBCRD | 200 | power20 | `~.` | rand | 0.144 |  | 0.95 | ok |
| Fixed:iBCRD | 50 | power50 | `~.` | rand | 0.208 |  | 0.95 | ok |
| Fixed:iBCRD | 200 | power50 | `~.` | rand | 0.29 |  | 0.95 | ok |
| Fixed:iBCRD | 50 | power80 | `~.` | rand | 0.37 |  | 0.95 | ok |
| Fixed:iBCRD | 200 | power80 | `~.` | rand | 0.478 |  | 0.95 | ok |
| Fixed:iBCRD | 50 | power20 | `~.` | wald | 0.106 | 0.894 | 0.9 | ok |
| Fixed:iBCRD | 200 | power20 | `~.` | wald | 0.128 | 0.936 | 0.938 | ok |
| Fixed:iBCRD | 50 | power50 | `~.` | wald | 0.246 | 0.712 | 0.9 | **FAIL** |
| Fixed:iBCRD | 200 | power50 | `~.` | wald | 0.276 | 0.934 | 0.938 | ok |
| Fixed:iBCRD | 50 | power80 | `~.` | wald | 0.438 | 0.468 | 0.9 | **FAIL** |
| Fixed:iBCRD | 200 | power80 | `~.` | wald | 0.472 | 0.884 | 0.938 | **FAIL** |
| Fixed:iBCRD | 50 | power20 | `~1` | rand | 0.104 |  | 0.95 | ok |
| Fixed:iBCRD | 200 | power20 | `~1` | rand | 0.144 |  | 0.95 | ok |
| Fixed:iBCRD | 50 | power50 | `~1` | rand | 0.208 |  | 0.95 | ok |
| Fixed:iBCRD | 200 | power50 | `~1` | rand | 0.29 |  | 0.95 | ok |
| Fixed:iBCRD | 50 | power80 | `~1` | rand | 0.37 |  | 0.95 | ok |
| Fixed:iBCRD | 200 | power80 | `~1` | rand | 0.478 |  | 0.95 | ok |
| Fixed:iBCRD | 50 | power20 | `~1` | wald | 0.106 | 0.894 | 0.9 | ok |
| Fixed:iBCRD | 200 | power20 | `~1` | wald | 0.128 | 0.936 | 0.938 | ok |
| Fixed:iBCRD | 50 | power50 | `~1` | wald | 0.246 | 0.712 | 0.9 | **FAIL** |
| Fixed:iBCRD | 200 | power50 | `~1` | wald | 0.276 | 0.934 | 0.938 | ok |
| Fixed:iBCRD | 50 | power80 | `~1` | wald | 0.438 | 0.468 | 0.9 | **FAIL** |
| Fixed:iBCRD | 200 | power80 | `~1` | wald | 0.472 | 0.884 | 0.938 | **FAIL** |
| Fixed:iBCRD@0.2 | 50 | power20 | `~.` | rand | 0.09 |  | 0.95 | ok |
| Fixed:iBCRD@0.2 | 200 | power20 | `~.` | rand | 0.114 |  | 0.95 | ok |
| Fixed:iBCRD@0.2 | 50 | power50 | `~.` | rand | 0.176 |  | 0.95 | ok |
| Fixed:iBCRD@0.2 | 200 | power50 | `~.` | rand | 0.174 |  | 0.95 | ok |
| Fixed:iBCRD@0.2 | 50 | power80 | `~.` | rand | 0.27 |  | 0.95 | ok |
| Fixed:iBCRD@0.2 | 200 | power80 | `~.` | rand | 0.31 |  | 0.95 | ok |
| Fixed:iBCRD@0.2 | 50 | power20 | `~.` | wald | 0.118 | 0.828 | 0.9 | **FAIL** |
| Fixed:iBCRD@0.2 | 200 | power20 | `~.` | wald | 0.072 | 0.93 | 0.9 | ok |
| Fixed:iBCRD@0.2 | 50 | power50 | `~.` | wald | 0.222 | 0.726 | 0.9 | **FAIL** |
| Fixed:iBCRD@0.2 | 200 | power50 | `~.` | wald | 0.168 | 0.924 | 0.9 | ok |
| Fixed:iBCRD@0.2 | 50 | power80 | `~.` | wald | 0.352 | 0.644 | 0.9 | **FAIL** |
| Fixed:iBCRD@0.2 | 200 | power80 | `~.` | wald | 0.306 | 0.896 | 0.9 | ok |
| Fixed:iBCRD@0.2 | 50 | power20 | `~1` | rand | 0.09 |  | 0.95 | ok |
| Fixed:iBCRD@0.2 | 200 | power20 | `~1` | rand | 0.114 |  | 0.95 | ok |
| Fixed:iBCRD@0.2 | 50 | power50 | `~1` | rand | 0.176 |  | 0.95 | ok |
| Fixed:iBCRD@0.2 | 200 | power50 | `~1` | rand | 0.174 |  | 0.95 | ok |
| Fixed:iBCRD@0.2 | 50 | power80 | `~1` | rand | 0.27 |  | 0.95 | ok |
| Fixed:iBCRD@0.2 | 200 | power80 | `~1` | rand | 0.31 |  | 0.95 | ok |
| Fixed:iBCRD@0.2 | 50 | power20 | `~1` | wald | 0.118 | 0.828 | 0.9 | **FAIL** |
| Fixed:iBCRD@0.2 | 200 | power20 | `~1` | wald | 0.072 | 0.93 | 0.9 | ok |
| Fixed:iBCRD@0.2 | 50 | power50 | `~1` | wald | 0.222 | 0.726 | 0.9 | **FAIL** |
| Fixed:iBCRD@0.2 | 200 | power50 | `~1` | wald | 0.168 | 0.924 | 0.9 | ok |
| Fixed:iBCRD@0.2 | 50 | power80 | `~1` | wald | 0.352 | 0.644 | 0.9 | **FAIL** |
| Fixed:iBCRD@0.2 | 200 | power80 | `~1` | wald | 0.306 | 0.896 | 0.9 | ok |
| Fixed:MatchingGreedyPairSwitching | 50 | power20 | `~.` | rand | 0.108 |  | 0.95 | ok |
| Fixed:MatchingGreedyPairSwitching | 200 | power20 | `~.` | rand | 0.12 |  | 0.95 | ok |
| Fixed:MatchingGreedyPairSwitching | 50 | power50 | `~.` | rand | 0.258 |  | 0.95 | ok |
| Fixed:MatchingGreedyPairSwitching | 200 | power50 | `~.` | rand | 0.302 |  | 0.95 | ok |
| Fixed:MatchingGreedyPairSwitching | 50 | power80 | `~.` | rand | 0.432 |  | 0.95 | ok |
| Fixed:MatchingGreedyPairSwitching | 200 | power80 | `~.` | rand | 0.536 |  | 0.95 | ok |
| Fixed:MatchingGreedyPairSwitching | 50 | power20 | `~.` | wald | 0.048 | 0.936 | 0.9 | ok |
| Fixed:MatchingGreedyPairSwitching | 200 | power20 | `~.` | wald | 0.07 | 0.978 | 0.938 | ok |
| Fixed:MatchingGreedyPairSwitching | 50 | power50 | `~.` | wald | 0.186 | 0.748 | 0.9 | **FAIL** |
| Fixed:MatchingGreedyPairSwitching | 200 | power50 | `~.` | wald | 0.184 | 0.968 | 0.938 | ok |
| Fixed:MatchingGreedyPairSwitching | 50 | power80 | `~.` | wald | 0.45 | 0.504 | 0.9 | **FAIL** |
| Fixed:MatchingGreedyPairSwitching | 200 | power80 | `~.` | wald | 0.396 | 0.912 | 0.938 | ok |
| Fixed:MatchingGreedyPairSwitching | 50 | power20 | `~1` | rand | 0.108 |  | 0.95 | ok |
| Fixed:MatchingGreedyPairSwitching | 200 | power20 | `~1` | rand | 0.12 |  | 0.95 | ok |
| Fixed:MatchingGreedyPairSwitching | 50 | power50 | `~1` | rand | 0.258 |  | 0.95 | ok |
| Fixed:MatchingGreedyPairSwitching | 200 | power50 | `~1` | rand | 0.302 |  | 0.95 | ok |
| Fixed:MatchingGreedyPairSwitching | 50 | power80 | `~1` | rand | 0.432 |  | 0.95 | ok |
| Fixed:MatchingGreedyPairSwitching | 200 | power80 | `~1` | rand | 0.536 |  | 0.95 | ok |
| Fixed:MatchingGreedyPairSwitching | 50 | power20 | `~1` | wald | 0.048 | 0.936 | 0.9 | ok |
| Fixed:MatchingGreedyPairSwitching | 200 | power20 | `~1` | wald | 0.07 | 0.978 | 0.938 | ok |
| Fixed:MatchingGreedyPairSwitching | 50 | power50 | `~1` | wald | 0.186 | 0.748 | 0.9 | **FAIL** |
| Fixed:MatchingGreedyPairSwitching | 200 | power50 | `~1` | wald | 0.184 | 0.968 | 0.938 | ok |
| Fixed:MatchingGreedyPairSwitching | 50 | power80 | `~1` | wald | 0.45 | 0.504 | 0.9 | **FAIL** |
| Fixed:MatchingGreedyPairSwitching | 200 | power80 | `~1` | wald | 0.396 | 0.912 | 0.938 | ok |
| Fixed:Optimal | 50 | power20 | `~.` | wald | 0.066 | 0.92 | 0.9 | ok |
| Fixed:Optimal | 200 | power20 | `~.` | wald | 0.08 | 0.97 | 0.938 | ok |
| Fixed:Optimal | 50 | power50 | `~.` | wald | 0.216 | 0.756 | 0.9 | **FAIL** |
| Fixed:Optimal | 200 | power50 | `~.` | wald | 0.204 | 0.964 | 0.938 | ok |
| Fixed:Optimal | 50 | power80 | `~.` | wald | 0.42 | 0.502 | 0.9 | **FAIL** |
| Fixed:Optimal | 200 | power80 | `~.` | wald | 0.398 | 0.904 | 0.938 | ok |
| Fixed:Optimal | 50 | power20 | `~1` | wald | 0.066 | 0.92 | 0.9 | ok |
| Fixed:Optimal | 200 | power20 | `~1` | wald | 0.08 | 0.97 | 0.938 | ok |
| Fixed:Optimal | 50 | power50 | `~1` | wald | 0.216 | 0.756 | 0.9 | **FAIL** |
| Fixed:Optimal | 200 | power50 | `~1` | wald | 0.204 | 0.964 | 0.938 | ok |
| Fixed:Optimal | 50 | power80 | `~1` | wald | 0.42 | 0.502 | 0.9 | **FAIL** |
| Fixed:Optimal | 200 | power80 | `~1` | wald | 0.398 | 0.904 | 0.938 | ok |
| Fixed:Optimal@0.2 | 50 | power20 | `~.` | wald | 0.086 | 0.89 | 0.9 | ok |
| Fixed:Optimal@0.2 | 200 | power20 | `~.` | wald | 0.038 | 0.954 | 0.9 | ok |
| Fixed:Optimal@0.2 | 50 | power50 | `~.` | wald | 0.178 | 0.788 | 0.9 | **FAIL** |
| Fixed:Optimal@0.2 | 200 | power50 | `~.` | wald | 0.098 | 0.952 | 0.9 | ok |
| Fixed:Optimal@0.2 | 50 | power80 | `~.` | wald | 0.37 | 0.716 | 0.9 | **FAIL** |
| Fixed:Optimal@0.2 | 200 | power80 | `~.` | wald | 0.214 | 0.936 | 0.9 | ok |
| Fixed:Optimal@0.2 | 50 | power20 | `~1` | wald | 0.086 | 0.89 | 0.9 | ok |
| Fixed:Optimal@0.2 | 200 | power20 | `~1` | wald | 0.038 | 0.954 | 0.9 | ok |
| Fixed:Optimal@0.2 | 50 | power50 | `~1` | wald | 0.178 | 0.788 | 0.9 | **FAIL** |
| Fixed:Optimal@0.2 | 200 | power50 | `~1` | wald | 0.098 | 0.952 | 0.9 | ok |
| Fixed:Optimal@0.2 | 50 | power80 | `~1` | wald | 0.37 | 0.716 | 0.9 | **FAIL** |
| Fixed:Optimal@0.2 | 200 | power80 | `~1` | wald | 0.214 | 0.936 | 0.9 | ok |
| Fixed:OptimalBlocks | 50 | power20 | `~.` | rand | 0.12 |  | 0.95 | ok |
| Fixed:OptimalBlocks | 200 | power20 | `~.` | rand | 0.128 |  | 0.95 | ok |
| Fixed:OptimalBlocks | 50 | power50 | `~.` | rand | 0.25 |  | 0.95 | ok |
| Fixed:OptimalBlocks | 200 | power50 | `~.` | rand | 0.272 |  | 0.95 | ok |
| Fixed:OptimalBlocks | 50 | power80 | `~.` | rand | 0.404 |  | 0.95 | ok |
| Fixed:OptimalBlocks | 200 | power80 | `~.` | rand | 0.502 |  | 0.95 | ok |
| Fixed:OptimalBlocks | 50 | power20 | `~.` | wald | 0.114 | 0.914 | 0.9 | ok |
| Fixed:OptimalBlocks | 200 | power20 | `~.` | wald | 0.07 | 0.964 | 0.938 | ok |
| Fixed:OptimalBlocks | 50 | power50 | `~.` | wald | 0.246 | 0.722 | 0.9 | **FAIL** |
| Fixed:OptimalBlocks | 200 | power50 | `~.` | wald | 0.19 | 0.954 | 0.938 | ok |
| Fixed:OptimalBlocks | 50 | power80 | `~.` | wald | 0.444 | 0.496 | 0.9 | **FAIL** |
| Fixed:OptimalBlocks | 200 | power80 | `~.` | wald | 0.402 | 0.926 | 0.938 | ok |
| Fixed:OptimalBlocks | 50 | power20 | `~1` | rand | 0.12 |  | 0.95 | ok |
| Fixed:OptimalBlocks | 200 | power20 | `~1` | rand | 0.128 |  | 0.95 | ok |
| Fixed:OptimalBlocks | 50 | power50 | `~1` | rand | 0.25 |  | 0.95 | ok |
| Fixed:OptimalBlocks | 200 | power50 | `~1` | rand | 0.272 |  | 0.95 | ok |
| Fixed:OptimalBlocks | 50 | power80 | `~1` | rand | 0.404 |  | 0.95 | ok |
| Fixed:OptimalBlocks | 200 | power80 | `~1` | rand | 0.502 |  | 0.95 | ok |
| Fixed:OptimalBlocks | 50 | power20 | `~1` | wald | 0.114 | 0.914 | 0.9 | ok |
| Fixed:OptimalBlocks | 200 | power20 | `~1` | wald | 0.07 | 0.964 | 0.938 | ok |
| Fixed:OptimalBlocks | 50 | power50 | `~1` | wald | 0.246 | 0.722 | 0.9 | **FAIL** |
| Fixed:OptimalBlocks | 200 | power50 | `~1` | wald | 0.19 | 0.954 | 0.938 | ok |
| Fixed:OptimalBlocks | 50 | power80 | `~1` | wald | 0.444 | 0.496 | 0.9 | **FAIL** |
| Fixed:OptimalBlocks | 200 | power80 | `~1` | wald | 0.402 | 0.926 | 0.938 | ok |
| Fixed:OptimalBlocks@0.2 | 50 | power20 | `~.` | rand | 0.098 |  | 0.95 | ok |
| Fixed:OptimalBlocks@0.2 | 200 | power20 | `~.` | rand | 0.092 |  | 0.95 | ok |
| Fixed:OptimalBlocks@0.2 | 50 | power50 | `~.` | rand | 0.172 |  | 0.95 | ok |
| Fixed:OptimalBlocks@0.2 | 200 | power50 | `~.` | rand | 0.202 |  | 0.95 | ok |
| Fixed:OptimalBlocks@0.2 | 50 | power80 | `~.` | rand | 0.316 |  | 0.95 | ok |
| Fixed:OptimalBlocks@0.2 | 200 | power80 | `~.` | rand | 0.352 |  | 0.95 | ok |
| Fixed:OptimalBlocks@0.2 | 50 | power20 | `~.` | wald | 0.132 | 0.852 | 0.9 | **FAIL** |
| Fixed:OptimalBlocks@0.2 | 200 | power20 | `~.` | wald | 0.052 | 0.942 | 0.9 | ok |
| Fixed:OptimalBlocks@0.2 | 50 | power50 | `~.` | wald | 0.204 | 0.752 | 0.9 | **FAIL** |
| Fixed:OptimalBlocks@0.2 | 200 | power50 | `~.` | wald | 0.122 | 0.938 | 0.9 | ok |
| Fixed:OptimalBlocks@0.2 | 50 | power80 | `~.` | wald | 0.352 | 0.672 | 0.9 | **FAIL** |
| Fixed:OptimalBlocks@0.2 | 200 | power80 | `~.` | wald | 0.244 | 0.914 | 0.9 | ok |
| Fixed:OptimalBlocks@0.2 | 50 | power20 | `~1` | rand | 0.098 |  | 0.95 | ok |
| Fixed:OptimalBlocks@0.2 | 200 | power20 | `~1` | rand | 0.092 |  | 0.95 | ok |
| Fixed:OptimalBlocks@0.2 | 50 | power50 | `~1` | rand | 0.172 |  | 0.95 | ok |
| Fixed:OptimalBlocks@0.2 | 200 | power50 | `~1` | rand | 0.202 |  | 0.95 | ok |
| Fixed:OptimalBlocks@0.2 | 50 | power80 | `~1` | rand | 0.316 |  | 0.95 | ok |
| Fixed:OptimalBlocks@0.2 | 200 | power80 | `~1` | rand | 0.352 |  | 0.95 | ok |
| Fixed:OptimalBlocks@0.2 | 50 | power20 | `~1` | wald | 0.132 | 0.852 | 0.9 | **FAIL** |
| Fixed:OptimalBlocks@0.2 | 200 | power20 | `~1` | wald | 0.052 | 0.942 | 0.9 | ok |
| Fixed:OptimalBlocks@0.2 | 50 | power50 | `~1` | wald | 0.204 | 0.752 | 0.9 | **FAIL** |
| Fixed:OptimalBlocks@0.2 | 200 | power50 | `~1` | wald | 0.122 | 0.938 | 0.9 | ok |
| Fixed:OptimalBlocks@0.2 | 50 | power80 | `~1` | wald | 0.352 | 0.672 | 0.9 | **FAIL** |
| Fixed:OptimalBlocks@0.2 | 200 | power80 | `~1` | wald | 0.244 | 0.914 | 0.9 | ok |
| Fixed:Rerandomization | 50 | power20 | `~.` | rand | 0.124 |  | 0.95 | ok |
| Fixed:Rerandomization | 200 | power20 | `~.` | rand | 0.1 |  | 0.95 | ok |
| Fixed:Rerandomization | 50 | power50 | `~.` | rand | 0.26 |  | 0.95 | ok |
| Fixed:Rerandomization | 200 | power50 | `~.` | rand | 0.222 |  | 0.95 | ok |
| Fixed:Rerandomization | 50 | power80 | `~.` | rand | 0.402 |  | 0.95 | ok |
| Fixed:Rerandomization | 200 | power80 | `~.` | rand | 0.428 |  | 0.95 | ok |
| Fixed:Rerandomization | 50 | power20 | `~.` | wald | 0.126 | 0.912 | 0.9 | ok |
| Fixed:Rerandomization | 200 | power20 | `~.` | wald | 0.088 | 0.934 | 0.938 | ok |
| Fixed:Rerandomization | 50 | power50 | `~.` | wald | 0.272 | 0.744 | 0.9 | **FAIL** |
| Fixed:Rerandomization | 200 | power50 | `~.` | wald | 0.212 | 0.928 | 0.938 | ok |
| Fixed:Rerandomization | 50 | power80 | `~.` | wald | 0.464 | 0.52 | 0.9 | **FAIL** |
| Fixed:Rerandomization | 200 | power80 | `~.` | wald | 0.412 | 0.866 | 0.938 | **FAIL** |
| Fixed:Rerandomization | 50 | power20 | `~1` | rand | 0.124 |  | 0.95 | ok |
| Fixed:Rerandomization | 200 | power20 | `~1` | rand | 0.1 |  | 0.95 | ok |
| Fixed:Rerandomization | 50 | power50 | `~1` | rand | 0.26 |  | 0.95 | ok |
| Fixed:Rerandomization | 200 | power50 | `~1` | rand | 0.222 |  | 0.95 | ok |
| Fixed:Rerandomization | 50 | power80 | `~1` | rand | 0.402 |  | 0.95 | ok |
| Fixed:Rerandomization | 200 | power80 | `~1` | rand | 0.428 |  | 0.95 | ok |
| Fixed:Rerandomization | 50 | power20 | `~1` | wald | 0.126 | 0.912 | 0.9 | ok |
| Fixed:Rerandomization | 200 | power20 | `~1` | wald | 0.088 | 0.934 | 0.938 | ok |
| Fixed:Rerandomization | 50 | power50 | `~1` | wald | 0.272 | 0.744 | 0.9 | **FAIL** |
| Fixed:Rerandomization | 200 | power50 | `~1` | wald | 0.212 | 0.928 | 0.938 | ok |
| Fixed:Rerandomization | 50 | power80 | `~1` | wald | 0.464 | 0.52 | 0.9 | **FAIL** |
| Fixed:Rerandomization | 200 | power80 | `~1` | wald | 0.412 | 0.866 | 0.938 | **FAIL** |
| Fixed:Rerandomization@0.2 | 50 | power20 | `~.` | rand | 0.102 |  | 0.95 | ok |
| Fixed:Rerandomization@0.2 | 200 | power20 | `~.` | rand | 0.114 |  | 0.95 | ok |
| Fixed:Rerandomization@0.2 | 50 | power50 | `~.` | rand | 0.196 |  | 0.95 | ok |
| Fixed:Rerandomization@0.2 | 200 | power50 | `~.` | rand | 0.196 |  | 0.95 | ok |
| Fixed:Rerandomization@0.2 | 50 | power80 | `~.` | rand | 0.306 |  | 0.95 | ok |
| Fixed:Rerandomization@0.2 | 200 | power80 | `~.` | rand | 0.328 |  | 0.95 | ok |
| Fixed:Rerandomization@0.2 | 50 | power20 | `~.` | wald | 0.13 | 0.84 | 0.9 | **FAIL** |
| Fixed:Rerandomization@0.2 | 200 | power20 | `~.` | wald | 0.09 | 0.94 | 0.9 | ok |
| Fixed:Rerandomization@0.2 | 50 | power50 | `~.` | wald | 0.24 | 0.748 | 0.9 | **FAIL** |
| Fixed:Rerandomization@0.2 | 200 | power50 | `~.` | wald | 0.17 | 0.93 | 0.9 | ok |
| Fixed:Rerandomization@0.2 | 50 | power80 | `~.` | wald | 0.368 | 0.684 | 0.9 | **FAIL** |
| Fixed:Rerandomization@0.2 | 200 | power80 | `~.` | wald | 0.318 | 0.912 | 0.9 | ok |
| Fixed:Rerandomization@0.2 | 50 | power20 | `~1` | rand | 0.102 |  | 0.95 | ok |
| Fixed:Rerandomization@0.2 | 200 | power20 | `~1` | rand | 0.114 |  | 0.95 | ok |
| Fixed:Rerandomization@0.2 | 50 | power50 | `~1` | rand | 0.196 |  | 0.95 | ok |
| Fixed:Rerandomization@0.2 | 200 | power50 | `~1` | rand | 0.196 |  | 0.95 | ok |
| Fixed:Rerandomization@0.2 | 50 | power80 | `~1` | rand | 0.306 |  | 0.95 | ok |
| Fixed:Rerandomization@0.2 | 200 | power80 | `~1` | rand | 0.328 |  | 0.95 | ok |
| Fixed:Rerandomization@0.2 | 50 | power20 | `~1` | wald | 0.13 | 0.84 | 0.9 | **FAIL** |
| Fixed:Rerandomization@0.2 | 200 | power20 | `~1` | wald | 0.09 | 0.94 | 0.9 | ok |
| Fixed:Rerandomization@0.2 | 50 | power50 | `~1` | wald | 0.24 | 0.748 | 0.9 | **FAIL** |
| Fixed:Rerandomization@0.2 | 200 | power50 | `~1` | wald | 0.17 | 0.93 | 0.9 | ok |
| Fixed:Rerandomization@0.2 | 50 | power80 | `~1` | wald | 0.368 | 0.684 | 0.9 | **FAIL** |
| Fixed:Rerandomization@0.2 | 200 | power80 | `~1` | wald | 0.318 | 0.912 | 0.9 | ok |
| SeqOneByOne:Atkinson | 50 | power20 | `~.` | rand | 0.116 |  | 0.95 | ok |
| SeqOneByOne:Atkinson | 200 | power20 | `~.` | rand | 0.144 |  | 0.95 | ok |
| SeqOneByOne:Atkinson | 50 | power50 | `~.` | rand | 0.258 |  | 0.95 | ok |
| SeqOneByOne:Atkinson | 200 | power50 | `~.` | rand | 0.312 |  | 0.95 | ok |
| SeqOneByOne:Atkinson | 50 | power80 | `~.` | rand | 0.422 |  | 0.95 | ok |
| SeqOneByOne:Atkinson | 200 | power80 | `~.` | rand | 0.526 |  | 0.95 | ok |
| SeqOneByOne:Atkinson | 50 | power20 | `~.` | wald | 0.078 | 0.916 | 0.9 | ok |
| SeqOneByOne:Atkinson | 200 | power20 | `~.` | wald | 0.082 | 0.976 | 0.938 | ok |
| SeqOneByOne:Atkinson | 50 | power50 | `~.` | wald | 0.206 | 0.768 | 0.9 | **FAIL** |
| SeqOneByOne:Atkinson | 200 | power50 | `~.` | wald | 0.202 | 0.974 | 0.938 | ok |
| SeqOneByOne:Atkinson | 50 | power80 | `~.` | wald | 0.416 | 0.508 | 0.9 | **FAIL** |
| SeqOneByOne:Atkinson | 200 | power80 | `~.` | wald | 0.41 | 0.926 | 0.938 | ok |
| SeqOneByOne:Atkinson | 50 | power20 | `~1` | rand | 0.116 |  | 0.95 | ok |
| SeqOneByOne:Atkinson | 200 | power20 | `~1` | rand | 0.144 |  | 0.95 | ok |
| SeqOneByOne:Atkinson | 50 | power50 | `~1` | rand | 0.258 |  | 0.95 | ok |
| SeqOneByOne:Atkinson | 200 | power50 | `~1` | rand | 0.312 |  | 0.95 | ok |
| SeqOneByOne:Atkinson | 50 | power80 | `~1` | rand | 0.422 |  | 0.95 | ok |
| SeqOneByOne:Atkinson | 200 | power80 | `~1` | rand | 0.526 |  | 0.95 | ok |
| SeqOneByOne:Atkinson | 50 | power20 | `~1` | wald | 0.078 | 0.916 | 0.9 | ok |
| SeqOneByOne:Atkinson | 200 | power20 | `~1` | wald | 0.082 | 0.976 | 0.938 | ok |
| SeqOneByOne:Atkinson | 50 | power50 | `~1` | wald | 0.206 | 0.768 | 0.9 | **FAIL** |
| SeqOneByOne:Atkinson | 200 | power50 | `~1` | wald | 0.202 | 0.974 | 0.938 | ok |
| SeqOneByOne:Atkinson | 50 | power80 | `~1` | wald | 0.416 | 0.508 | 0.9 | **FAIL** |
| SeqOneByOne:Atkinson | 200 | power80 | `~1` | wald | 0.41 | 0.926 | 0.938 | ok |
| SeqOneByOne:Bernoulli | 50 | power20 | `~.` | rand | 0.128 |  | 0.95 | ok |
| SeqOneByOne:Bernoulli | 200 | power20 | `~.` | rand | 0.116 |  | 0.95 | ok |
| SeqOneByOne:Bernoulli | 50 | power50 | `~.` | rand | 0.228 |  | 0.95 | ok |
| SeqOneByOne:Bernoulli | 200 | power50 | `~.` | rand | 0.276 |  | 0.95 | ok |
| SeqOneByOne:Bernoulli | 50 | power80 | `~.` | rand | 0.376 |  | 0.95 | ok |
| SeqOneByOne:Bernoulli | 200 | power80 | `~.` | rand | 0.46 |  | 0.95 | ok |
| SeqOneByOne:Bernoulli | 50 | power20 | `~.` | wald | 0.138 | 0.91 | 0.9 | ok |
| SeqOneByOne:Bernoulli | 200 | power20 | `~.` | wald | 0.116 | 0.95 | 0.938 | ok |
| SeqOneByOne:Bernoulli | 50 | power50 | `~.` | wald | 0.28 | 0.76 | 0.9 | **FAIL** |
| SeqOneByOne:Bernoulli | 200 | power50 | `~.` | wald | 0.242 | 0.94 | 0.938 | ok |
| SeqOneByOne:Bernoulli | 50 | power80 | `~.` | wald | 0.47 | 0.504 | 0.9 | **FAIL** |
| SeqOneByOne:Bernoulli | 200 | power80 | `~.` | wald | 0.448 | 0.866 | 0.938 | **FAIL** |
| SeqOneByOne:Bernoulli | 50 | power20 | `~1` | rand | 0.128 |  | 0.95 | ok |
| SeqOneByOne:Bernoulli | 200 | power20 | `~1` | rand | 0.116 |  | 0.95 | ok |
| SeqOneByOne:Bernoulli | 50 | power50 | `~1` | rand | 0.228 |  | 0.95 | ok |
| SeqOneByOne:Bernoulli | 200 | power50 | `~1` | rand | 0.276 |  | 0.95 | ok |
| SeqOneByOne:Bernoulli | 50 | power80 | `~1` | rand | 0.376 |  | 0.95 | ok |
| SeqOneByOne:Bernoulli | 200 | power80 | `~1` | rand | 0.46 |  | 0.95 | ok |
| SeqOneByOne:Bernoulli | 50 | power20 | `~1` | wald | 0.138 | 0.91 | 0.9 | ok |
| SeqOneByOne:Bernoulli | 200 | power20 | `~1` | wald | 0.116 | 0.95 | 0.938 | ok |
| SeqOneByOne:Bernoulli | 50 | power50 | `~1` | wald | 0.28 | 0.76 | 0.9 | **FAIL** |
| SeqOneByOne:Bernoulli | 200 | power50 | `~1` | wald | 0.242 | 0.94 | 0.938 | ok |
| SeqOneByOne:Bernoulli | 50 | power80 | `~1` | wald | 0.47 | 0.504 | 0.9 | **FAIL** |
| SeqOneByOne:Bernoulli | 200 | power80 | `~1` | wald | 0.448 | 0.866 | 0.938 | **FAIL** |
| SeqOneByOne:Bernoulli@0.2 | 50 | power20 | `~.` | rand | 0.074 |  | 0.95 | ok |
| SeqOneByOne:Bernoulli@0.2 | 200 | power20 | `~.` | rand | 0.088 |  | 0.95 | ok |
| SeqOneByOne:Bernoulli@0.2 | 50 | power50 | `~.` | rand | 0.144 |  | 0.95 | ok |
| SeqOneByOne:Bernoulli@0.2 | 200 | power50 | `~.` | rand | 0.158 |  | 0.95 | ok |
| SeqOneByOne:Bernoulli@0.2 | 50 | power80 | `~.` | rand | 0.24 |  | 0.95 | ok |
| SeqOneByOne:Bernoulli@0.2 | 200 | power80 | `~.` | rand | 0.28 |  | 0.95 | ok |
| SeqOneByOne:Bernoulli@0.2 | 50 | power20 | `~.` | wald | 0.118 | 0.838 | 0.9 | **FAIL** |
| SeqOneByOne:Bernoulli@0.2 | 200 | power20 | `~.` | wald | 0.082 | 0.938 | 0.9 | ok |
| SeqOneByOne:Bernoulli@0.2 | 50 | power50 | `~.` | wald | 0.236 | 0.736 | 0.9 | **FAIL** |
| SeqOneByOne:Bernoulli@0.2 | 200 | power50 | `~.` | wald | 0.158 | 0.932 | 0.9 | ok |
| SeqOneByOne:Bernoulli@0.2 | 50 | power80 | `~.` | wald | 0.354 | 0.67 | 0.9 | **FAIL** |
| SeqOneByOne:Bernoulli@0.2 | 200 | power80 | `~.` | wald | 0.264 | 0.896 | 0.9 | ok |
| SeqOneByOne:Bernoulli@0.2 | 50 | power20 | `~1` | rand | 0.074 |  | 0.95 | ok |
| SeqOneByOne:Bernoulli@0.2 | 200 | power20 | `~1` | rand | 0.088 |  | 0.95 | ok |
| SeqOneByOne:Bernoulli@0.2 | 50 | power50 | `~1` | rand | 0.144 |  | 0.95 | ok |
| SeqOneByOne:Bernoulli@0.2 | 200 | power50 | `~1` | rand | 0.158 |  | 0.95 | ok |
| SeqOneByOne:Bernoulli@0.2 | 50 | power80 | `~1` | rand | 0.24 |  | 0.95 | ok |
| SeqOneByOne:Bernoulli@0.2 | 200 | power80 | `~1` | rand | 0.28 |  | 0.95 | ok |
| SeqOneByOne:Bernoulli@0.2 | 50 | power20 | `~1` | wald | 0.118 | 0.838 | 0.9 | **FAIL** |
| SeqOneByOne:Bernoulli@0.2 | 200 | power20 | `~1` | wald | 0.082 | 0.938 | 0.9 | ok |
| SeqOneByOne:Bernoulli@0.2 | 50 | power50 | `~1` | wald | 0.236 | 0.736 | 0.9 | **FAIL** |
| SeqOneByOne:Bernoulli@0.2 | 200 | power50 | `~1` | wald | 0.158 | 0.932 | 0.9 | ok |
| SeqOneByOne:Bernoulli@0.2 | 50 | power80 | `~1` | wald | 0.354 | 0.67 | 0.9 | **FAIL** |
| SeqOneByOne:Bernoulli@0.2 | 200 | power80 | `~1` | wald | 0.264 | 0.896 | 0.9 | ok |
| SeqOneByOne:Efron | 50 | power20 | `~.` | rand | 0.114 |  | 0.95 | ok |
| SeqOneByOne:Efron | 200 | power20 | `~.` | rand | 0.104 |  | 0.95 | ok |
| SeqOneByOne:Efron | 50 | power50 | `~.` | rand | 0.24 |  | 0.95 | ok |
| SeqOneByOne:Efron | 200 | power50 | `~.` | rand | 0.232 |  | 0.95 | ok |
| SeqOneByOne:Efron | 50 | power80 | `~.` | rand | 0.392 |  | 0.95 | ok |
| SeqOneByOne:Efron | 200 | power80 | `~.` | rand | 0.388 |  | 0.95 | ok |
| SeqOneByOne:Efron | 50 | power20 | `~.` | wald | 0.13 | 0.908 | 0.9 | ok |
| SeqOneByOne:Efron | 200 | power20 | `~.` | wald | 0.092 | 0.938 | 0.938 | ok |
| SeqOneByOne:Efron | 50 | power50 | `~.` | wald | 0.266 | 0.742 | 0.9 | **FAIL** |
| SeqOneByOne:Efron | 200 | power50 | `~.` | wald | 0.232 | 0.938 | 0.938 | ok |
| SeqOneByOne:Efron | 50 | power80 | `~.` | wald | 0.462 | 0.526 | 0.9 | **FAIL** |
| SeqOneByOne:Efron | 200 | power80 | `~.` | wald | 0.402 | 0.874 | 0.938 | **FAIL** |
| SeqOneByOne:Efron | 50 | power20 | `~1` | rand | 0.114 |  | 0.95 | ok |
| SeqOneByOne:Efron | 200 | power20 | `~1` | rand | 0.104 |  | 0.95 | ok |
| SeqOneByOne:Efron | 50 | power50 | `~1` | rand | 0.24 |  | 0.95 | ok |
| SeqOneByOne:Efron | 200 | power50 | `~1` | rand | 0.232 |  | 0.95 | ok |
| SeqOneByOne:Efron | 50 | power80 | `~1` | rand | 0.392 |  | 0.95 | ok |
| SeqOneByOne:Efron | 200 | power80 | `~1` | rand | 0.388 |  | 0.95 | ok |
| SeqOneByOne:Efron | 50 | power20 | `~1` | wald | 0.13 | 0.908 | 0.9 | ok |
| SeqOneByOne:Efron | 200 | power20 | `~1` | wald | 0.092 | 0.938 | 0.938 | ok |
| SeqOneByOne:Efron | 50 | power50 | `~1` | wald | 0.266 | 0.742 | 0.9 | **FAIL** |
| SeqOneByOne:Efron | 200 | power50 | `~1` | wald | 0.232 | 0.938 | 0.938 | ok |
| SeqOneByOne:Efron | 50 | power80 | `~1` | wald | 0.462 | 0.526 | 0.9 | **FAIL** |
| SeqOneByOne:Efron | 200 | power80 | `~1` | wald | 0.402 | 0.874 | 0.938 | **FAIL** |
| SeqOneByOne:iBCRD | 50 | power20 | `~.` | rand | 0.1 |  | 0.95 | ok |
| SeqOneByOne:iBCRD | 200 | power20 | `~.` | rand | 0.128 |  | 0.95 | ok |
| SeqOneByOne:iBCRD | 50 | power50 | `~.` | rand | 0.192 |  | 0.95 | ok |
| SeqOneByOne:iBCRD | 200 | power50 | `~.` | rand | 0.274 |  | 0.95 | ok |
| SeqOneByOne:iBCRD | 50 | power80 | `~.` | rand | 0.338 |  | 0.95 | ok |
| SeqOneByOne:iBCRD | 200 | power80 | `~.` | rand | 0.45 |  | 0.95 | ok |
| SeqOneByOne:iBCRD | 50 | power20 | `~.` | wald | 0.104 | 0.912 | 0.9 | ok |
| SeqOneByOne:iBCRD | 200 | power20 | `~.` | wald | 0.112 | 0.948 | 0.938 | ok |
| SeqOneByOne:iBCRD | 50 | power50 | `~.` | wald | 0.226 | 0.732 | 0.9 | **FAIL** |
| SeqOneByOne:iBCRD | 200 | power50 | `~.` | wald | 0.252 | 0.948 | 0.938 | ok |
| SeqOneByOne:iBCRD | 50 | power80 | `~.` | wald | 0.414 | 0.486 | 0.9 | **FAIL** |
| SeqOneByOne:iBCRD | 200 | power80 | `~.` | wald | 0.436 | 0.876 | 0.938 | **FAIL** |
| SeqOneByOne:iBCRD | 50 | power20 | `~1` | rand | 0.1 |  | 0.95 | ok |
| SeqOneByOne:iBCRD | 200 | power20 | `~1` | rand | 0.128 |  | 0.95 | ok |
| SeqOneByOne:iBCRD | 50 | power50 | `~1` | rand | 0.192 |  | 0.95 | ok |
| SeqOneByOne:iBCRD | 200 | power50 | `~1` | rand | 0.274 |  | 0.95 | ok |
| SeqOneByOne:iBCRD | 50 | power80 | `~1` | rand | 0.338 |  | 0.95 | ok |
| SeqOneByOne:iBCRD | 200 | power80 | `~1` | rand | 0.45 |  | 0.95 | ok |
| SeqOneByOne:iBCRD | 50 | power20 | `~1` | wald | 0.104 | 0.912 | 0.9 | ok |
| SeqOneByOne:iBCRD | 200 | power20 | `~1` | wald | 0.112 | 0.948 | 0.938 | ok |
| SeqOneByOne:iBCRD | 50 | power50 | `~1` | wald | 0.226 | 0.732 | 0.9 | **FAIL** |
| SeqOneByOne:iBCRD | 200 | power50 | `~1` | wald | 0.252 | 0.948 | 0.938 | ok |
| SeqOneByOne:iBCRD | 50 | power80 | `~1` | wald | 0.414 | 0.486 | 0.9 | **FAIL** |
| SeqOneByOne:iBCRD | 200 | power80 | `~1` | wald | 0.436 | 0.876 | 0.938 | **FAIL** |
| SeqOneByOne:iBCRD@0.2 | 50 | power20 | `~.` | rand | 0.1 |  | 0.95 | ok |
| SeqOneByOne:iBCRD@0.2 | 200 | power20 | `~.` | rand | 0.082 |  | 0.95 | ok |
| SeqOneByOne:iBCRD@0.2 | 50 | power50 | `~.` | rand | 0.168 |  | 0.95 | ok |
| SeqOneByOne:iBCRD@0.2 | 200 | power50 | `~.` | rand | 0.19 |  | 0.95 | ok |
| SeqOneByOne:iBCRD@0.2 | 50 | power80 | `~.` | rand | 0.296 |  | 0.95 | ok |
| SeqOneByOne:iBCRD@0.2 | 200 | power80 | `~.` | rand | 0.288 |  | 0.95 | ok |
| SeqOneByOne:iBCRD@0.2 | 50 | power20 | `~.` | wald | 0.118 | 0.85 | 0.9 | **FAIL** |
| SeqOneByOne:iBCRD@0.2 | 200 | power20 | `~.` | wald | 0.068 | 0.94 | 0.9 | ok |
| SeqOneByOne:iBCRD@0.2 | 50 | power50 | `~.` | wald | 0.212 | 0.76 | 0.9 | **FAIL** |
| SeqOneByOne:iBCRD@0.2 | 200 | power50 | `~.` | wald | 0.168 | 0.932 | 0.9 | ok |
| SeqOneByOne:iBCRD@0.2 | 50 | power80 | `~.` | wald | 0.362 | 0.67 | 0.9 | **FAIL** |
| SeqOneByOne:iBCRD@0.2 | 200 | power80 | `~.` | wald | 0.282 | 0.9 | 0.9 | ok |
| SeqOneByOne:iBCRD@0.2 | 50 | power20 | `~1` | rand | 0.1 |  | 0.95 | ok |
| SeqOneByOne:iBCRD@0.2 | 200 | power20 | `~1` | rand | 0.082 |  | 0.95 | ok |
| SeqOneByOne:iBCRD@0.2 | 50 | power50 | `~1` | rand | 0.168 |  | 0.95 | ok |
| SeqOneByOne:iBCRD@0.2 | 200 | power50 | `~1` | rand | 0.19 |  | 0.95 | ok |
| SeqOneByOne:iBCRD@0.2 | 50 | power80 | `~1` | rand | 0.296 |  | 0.95 | ok |
| SeqOneByOne:iBCRD@0.2 | 200 | power80 | `~1` | rand | 0.288 |  | 0.95 | ok |
| SeqOneByOne:iBCRD@0.2 | 50 | power20 | `~1` | wald | 0.118 | 0.85 | 0.9 | **FAIL** |
| SeqOneByOne:iBCRD@0.2 | 200 | power20 | `~1` | wald | 0.068 | 0.94 | 0.9 | ok |
| SeqOneByOne:iBCRD@0.2 | 50 | power50 | `~1` | wald | 0.212 | 0.76 | 0.9 | **FAIL** |
| SeqOneByOne:iBCRD@0.2 | 200 | power50 | `~1` | wald | 0.168 | 0.932 | 0.9 | ok |
| SeqOneByOne:iBCRD@0.2 | 50 | power80 | `~1` | wald | 0.362 | 0.67 | 0.9 | **FAIL** |
| SeqOneByOne:iBCRD@0.2 | 200 | power80 | `~1` | wald | 0.282 | 0.9 | 0.9 | ok |
| SeqOneByOne:KK14 | 50 | power20 | `~.` | rand | 0.132 |  | 0.95 | ok |
| SeqOneByOne:KK14 | 200 | power20 | `~.` | rand | 0.142 |  | 0.95 | ok |
| SeqOneByOne:KK14 | 50 | power50 | `~.` | rand | 0.244 |  | 0.95 | ok |
| SeqOneByOne:KK14 | 200 | power50 | `~.` | rand | 0.32 |  | 0.95 | ok |
| SeqOneByOne:KK14 | 50 | power80 | `~.` | rand | 0.418 |  | 0.95 | ok |
| SeqOneByOne:KK14 | 200 | power80 | `~.` | rand | 0.528 |  | 0.95 | ok |
| SeqOneByOne:KK14 | 50 | power20 | `~.` | wald | 0.114 | 0.906 | 0.9 | ok |
| SeqOneByOne:KK14 | 200 | power20 | `~.` | wald | 0.08 | 0.972 | 0.938 | ok |
| SeqOneByOne:KK14 | 50 | power50 | `~.` | wald | 0.256 | 0.748 | 0.9 | **FAIL** |
| SeqOneByOne:KK14 | 200 | power50 | `~.` | wald | 0.254 | 0.962 | 0.938 | ok |
| SeqOneByOne:KK14 | 50 | power80 | `~.` | wald | 0.49 | 0.516 | 0.9 | **FAIL** |
| SeqOneByOne:KK14 | 200 | power80 | `~.` | wald | 0.45 | 0.902 | 0.938 | **FAIL** |
| SeqOneByOne:KK14 | 50 | power20 | `~1` | rand | 0.132 |  | 0.95 | ok |
| SeqOneByOne:KK14 | 200 | power20 | `~1` | rand | 0.142 |  | 0.95 | ok |
| SeqOneByOne:KK14 | 50 | power50 | `~1` | rand | 0.244 |  | 0.95 | ok |
| SeqOneByOne:KK14 | 200 | power50 | `~1` | rand | 0.32 |  | 0.95 | ok |
| SeqOneByOne:KK14 | 50 | power80 | `~1` | rand | 0.418 |  | 0.95 | ok |
| SeqOneByOne:KK14 | 200 | power80 | `~1` | rand | 0.528 |  | 0.95 | ok |
| SeqOneByOne:KK14 | 50 | power20 | `~1` | wald | 0.114 | 0.906 | 0.9 | ok |
| SeqOneByOne:KK14 | 200 | power20 | `~1` | wald | 0.08 | 0.972 | 0.938 | ok |
| SeqOneByOne:KK14 | 50 | power50 | `~1` | wald | 0.256 | 0.748 | 0.9 | **FAIL** |
| SeqOneByOne:KK14 | 200 | power50 | `~1` | wald | 0.254 | 0.962 | 0.938 | ok |
| SeqOneByOne:KK14 | 50 | power80 | `~1` | wald | 0.49 | 0.516 | 0.9 | **FAIL** |
| SeqOneByOne:KK14 | 200 | power80 | `~1` | wald | 0.45 | 0.902 | 0.938 | **FAIL** |
| SeqOneByOne:KK21 | 50 | power20 | `~.` | rand | 0.118 |  | 0.95 | ok |
| SeqOneByOne:KK21 | 200 | power20 | `~.` | rand | 0.134 |  | 0.95 | ok |
| SeqOneByOne:KK21 | 50 | power50 | `~.` | rand | 0.242 |  | 0.95 | ok |
| SeqOneByOne:KK21 | 200 | power50 | `~.` | rand | 0.278 |  | 0.95 | ok |
| SeqOneByOne:KK21 | 50 | power80 | `~.` | rand | 0.424 |  | 0.95 | ok |
| SeqOneByOne:KK21 | 200 | power80 | `~.` | rand | 0.506 |  | 0.95 | ok |
| SeqOneByOne:KK21 | 50 | power20 | `~.` | wald | 0.116 | 0.94 | 0.9 | ok |
| SeqOneByOne:KK21 | 200 | power20 | `~.` | wald | 0.096 | 0.988 | 0.938 | ok |
| SeqOneByOne:KK21 | 50 | power50 | `~.` | wald | 0.228 | 0.764 | 0.9 | **FAIL** |
| SeqOneByOne:KK21 | 200 | power50 | `~.` | wald | 0.192 | 0.966 | 0.938 | ok |
| SeqOneByOne:KK21 | 50 | power80 | `~.` | wald | 0.464 | 0.506 | 0.9 | **FAIL** |
| SeqOneByOne:KK21 | 200 | power80 | `~.` | wald | 0.424 | 0.912 | 0.938 | ok |
| SeqOneByOne:KK21 | 50 | power20 | `~1` | rand | 0.118 |  | 0.95 | ok |
| SeqOneByOne:KK21 | 200 | power20 | `~1` | rand | 0.134 |  | 0.95 | ok |
| SeqOneByOne:KK21 | 50 | power50 | `~1` | rand | 0.242 |  | 0.95 | ok |
| SeqOneByOne:KK21 | 200 | power50 | `~1` | rand | 0.278 |  | 0.95 | ok |
| SeqOneByOne:KK21 | 50 | power80 | `~1` | rand | 0.424 |  | 0.95 | ok |
| SeqOneByOne:KK21 | 200 | power80 | `~1` | rand | 0.506 |  | 0.95 | ok |
| SeqOneByOne:KK21 | 50 | power20 | `~1` | wald | 0.116 | 0.94 | 0.9 | ok |
| SeqOneByOne:KK21 | 200 | power20 | `~1` | wald | 0.096 | 0.988 | 0.938 | ok |
| SeqOneByOne:KK21 | 50 | power50 | `~1` | wald | 0.228 | 0.764 | 0.9 | **FAIL** |
| SeqOneByOne:KK21 | 200 | power50 | `~1` | wald | 0.192 | 0.966 | 0.938 | ok |
| SeqOneByOne:KK21 | 50 | power80 | `~1` | wald | 0.464 | 0.506 | 0.9 | **FAIL** |
| SeqOneByOne:KK21 | 200 | power80 | `~1` | wald | 0.424 | 0.912 | 0.938 | ok |
| SeqOneByOne:KK21stepwise | 50 | power20 | `~.` | rand | 0.128 |  | 0.95 | ok |
| SeqOneByOne:KK21stepwise | 200 | power20 | `~.` | rand | 0.138 |  | 0.95 | ok |
| SeqOneByOne:KK21stepwise | 50 | power50 | `~.` | rand | 0.24 |  | 0.95 | ok |
| SeqOneByOne:KK21stepwise | 200 | power50 | `~.` | rand | 0.302 |  | 0.95 | ok |
| SeqOneByOne:KK21stepwise | 50 | power80 | `~.` | rand | 0.392 |  | 0.95 | ok |
| SeqOneByOne:KK21stepwise | 200 | power80 | `~.` | rand | 0.522 |  | 0.95 | ok |
| SeqOneByOne:KK21stepwise | 50 | power20 | `~.` | wald | 0.114 | 0.934 | 0.9 | ok |
| SeqOneByOne:KK21stepwise | 200 | power20 | `~.` | wald | 0.068 | 0.97 | 0.938 | ok |
| SeqOneByOne:KK21stepwise | 50 | power50 | `~.` | wald | 0.242 | 0.764 | 0.9 | **FAIL** |
| SeqOneByOne:KK21stepwise | 200 | power50 | `~.` | wald | 0.212 | 0.956 | 0.938 | ok |
| SeqOneByOne:KK21stepwise | 50 | power80 | `~.` | wald | 0.43 | 0.526 | 0.9 | **FAIL** |
| SeqOneByOne:KK21stepwise | 200 | power80 | `~.` | wald | 0.436 | 0.91 | 0.938 | ok |
| SeqOneByOne:KK21stepwise | 50 | power20 | `~1` | rand | 0.128 |  | 0.95 | ok |
| SeqOneByOne:KK21stepwise | 200 | power20 | `~1` | rand | 0.138 |  | 0.95 | ok |
| SeqOneByOne:KK21stepwise | 50 | power50 | `~1` | rand | 0.24 |  | 0.95 | ok |
| SeqOneByOne:KK21stepwise | 200 | power50 | `~1` | rand | 0.302 |  | 0.95 | ok |
| SeqOneByOne:KK21stepwise | 50 | power80 | `~1` | rand | 0.392 |  | 0.95 | ok |
| SeqOneByOne:KK21stepwise | 200 | power80 | `~1` | rand | 0.522 |  | 0.95 | ok |
| SeqOneByOne:KK21stepwise | 50 | power20 | `~1` | wald | 0.114 | 0.934 | 0.9 | ok |
| SeqOneByOne:KK21stepwise | 200 | power20 | `~1` | wald | 0.068 | 0.97 | 0.938 | ok |
| SeqOneByOne:KK21stepwise | 50 | power50 | `~1` | wald | 0.242 | 0.764 | 0.9 | **FAIL** |
| SeqOneByOne:KK21stepwise | 200 | power50 | `~1` | wald | 0.212 | 0.956 | 0.938 | ok |
| SeqOneByOne:KK21stepwise | 50 | power80 | `~1` | wald | 0.43 | 0.526 | 0.9 | **FAIL** |
| SeqOneByOne:KK21stepwise | 200 | power80 | `~1` | wald | 0.436 | 0.91 | 0.938 | ok |
| SeqOneByOne:PocockSimon | 50 | power20 | `~.` | rand | 0.132 |  | 0.95 | ok |
| SeqOneByOne:PocockSimon | 200 | power20 | `~.` | rand | 0.11 |  | 0.95 | ok |
| SeqOneByOne:PocockSimon | 50 | power50 | `~.` | rand | 0.24 |  | 0.95 | ok |
| SeqOneByOne:PocockSimon | 200 | power50 | `~.` | rand | 0.23 |  | 0.95 | ok |
| SeqOneByOne:PocockSimon | 50 | power80 | `~.` | rand | 0.366 |  | 0.95 | ok |
| SeqOneByOne:PocockSimon | 200 | power80 | `~.` | rand | 0.456 |  | 0.95 | ok |
| SeqOneByOne:PocockSimon | 50 | power20 | `~.` | wald | 0.116 | 0.908 | 0.9 | ok |
| SeqOneByOne:PocockSimon | 200 | power20 | `~.` | wald | 0.078 | 0.94 | 0.938 | ok |
| SeqOneByOne:PocockSimon | 50 | power50 | `~.` | wald | 0.254 | 0.728 | 0.9 | **FAIL** |
| SeqOneByOne:PocockSimon | 200 | power50 | `~.` | wald | 0.214 | 0.942 | 0.938 | ok |
| SeqOneByOne:PocockSimon | 50 | power80 | `~.` | wald | 0.448 | 0.514 | 0.9 | **FAIL** |
| SeqOneByOne:PocockSimon | 200 | power80 | `~.` | wald | 0.406 | 0.878 | 0.938 | **FAIL** |
| SeqOneByOne:PocockSimon | 50 | power20 | `~1` | rand | 0.132 |  | 0.95 | ok |
| SeqOneByOne:PocockSimon | 200 | power20 | `~1` | rand | 0.11 |  | 0.95 | ok |
| SeqOneByOne:PocockSimon | 50 | power50 | `~1` | rand | 0.24 |  | 0.95 | ok |
| SeqOneByOne:PocockSimon | 200 | power50 | `~1` | rand | 0.23 |  | 0.95 | ok |
| SeqOneByOne:PocockSimon | 50 | power80 | `~1` | rand | 0.366 |  | 0.95 | ok |
| SeqOneByOne:PocockSimon | 200 | power80 | `~1` | rand | 0.456 |  | 0.95 | ok |
| SeqOneByOne:PocockSimon | 50 | power20 | `~1` | wald | 0.116 | 0.908 | 0.9 | ok |
| SeqOneByOne:PocockSimon | 200 | power20 | `~1` | wald | 0.078 | 0.94 | 0.938 | ok |
| SeqOneByOne:PocockSimon | 50 | power50 | `~1` | wald | 0.254 | 0.728 | 0.9 | **FAIL** |
| SeqOneByOne:PocockSimon | 200 | power50 | `~1` | wald | 0.214 | 0.942 | 0.938 | ok |
| SeqOneByOne:PocockSimon | 50 | power80 | `~1` | wald | 0.448 | 0.514 | 0.9 | **FAIL** |
| SeqOneByOne:PocockSimon | 200 | power80 | `~1` | wald | 0.406 | 0.878 | 0.938 | **FAIL** |
| SeqOneByOne:RandomBlockSize | 50 | power20 | `~.` | rand | 0.134 |  | 0.95 | ok |
| SeqOneByOne:RandomBlockSize | 200 | power20 | `~.` | rand | 0.12 |  | 0.95 | ok |
| SeqOneByOne:RandomBlockSize | 50 | power50 | `~.` | rand | 0.232 |  | 0.95 | ok |
| SeqOneByOne:RandomBlockSize | 200 | power50 | `~.` | rand | 0.242 |  | 0.95 | ok |
| SeqOneByOne:RandomBlockSize | 50 | power80 | `~.` | rand | 0.378 |  | 0.95 | ok |
| SeqOneByOne:RandomBlockSize | 200 | power80 | `~.` | rand | 0.444 |  | 0.95 | ok |
| SeqOneByOne:RandomBlockSize | 50 | power20 | `~.` | wald | 0.118 | 0.912 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize | 200 | power20 | `~.` | wald | 0.1 | 0.95 | 0.938 | ok |
| SeqOneByOne:RandomBlockSize | 50 | power50 | `~.` | wald | 0.272 | 0.758 | 0.9 | **FAIL** |
| SeqOneByOne:RandomBlockSize | 200 | power50 | `~.` | wald | 0.214 | 0.944 | 0.938 | ok |
| SeqOneByOne:RandomBlockSize | 50 | power80 | `~.` | wald | 0.448 | 0.492 | 0.9 | **FAIL** |
| SeqOneByOne:RandomBlockSize | 200 | power80 | `~.` | wald | 0.408 | 0.87 | 0.938 | **FAIL** |
| SeqOneByOne:RandomBlockSize | 50 | power20 | `~1` | rand | 0.134 |  | 0.95 | ok |
| SeqOneByOne:RandomBlockSize | 200 | power20 | `~1` | rand | 0.12 |  | 0.95 | ok |
| SeqOneByOne:RandomBlockSize | 50 | power50 | `~1` | rand | 0.232 |  | 0.95 | ok |
| SeqOneByOne:RandomBlockSize | 200 | power50 | `~1` | rand | 0.242 |  | 0.95 | ok |
| SeqOneByOne:RandomBlockSize | 50 | power80 | `~1` | rand | 0.378 |  | 0.95 | ok |
| SeqOneByOne:RandomBlockSize | 200 | power80 | `~1` | rand | 0.444 |  | 0.95 | ok |
| SeqOneByOne:RandomBlockSize | 50 | power20 | `~1` | wald | 0.118 | 0.912 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize | 200 | power20 | `~1` | wald | 0.1 | 0.95 | 0.938 | ok |
| SeqOneByOne:RandomBlockSize | 50 | power50 | `~1` | wald | 0.272 | 0.758 | 0.9 | **FAIL** |
| SeqOneByOne:RandomBlockSize | 200 | power50 | `~1` | wald | 0.214 | 0.944 | 0.938 | ok |
| SeqOneByOne:RandomBlockSize | 50 | power80 | `~1` | wald | 0.448 | 0.492 | 0.9 | **FAIL** |
| SeqOneByOne:RandomBlockSize | 200 | power80 | `~1` | wald | 0.408 | 0.87 | 0.938 | **FAIL** |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | power20 | `~.` | rand | 0.096 |  | 0.95 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | power20 | `~.` | rand | 0.114 |  | 0.95 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | power50 | `~.` | rand | 0.182 |  | 0.95 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | power50 | `~.` | rand | 0.208 |  | 0.95 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | power80 | `~.` | rand | 0.292 |  | 0.95 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | power80 | `~.` | rand | 0.34 |  | 0.95 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | power20 | `~.` | wald | 0.118 | 0.846 | 0.9 | **FAIL** |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | power20 | `~.` | wald | 0.082 | 0.942 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | power50 | `~.` | wald | 0.228 | 0.76 | 0.9 | **FAIL** |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | power50 | `~.` | wald | 0.152 | 0.928 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | power80 | `~.` | wald | 0.382 | 0.694 | 0.9 | **FAIL** |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | power80 | `~.` | wald | 0.312 | 0.906 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | power20 | `~1` | rand | 0.096 |  | 0.95 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | power20 | `~1` | rand | 0.114 |  | 0.95 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | power50 | `~1` | rand | 0.182 |  | 0.95 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | power50 | `~1` | rand | 0.208 |  | 0.95 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | power80 | `~1` | rand | 0.292 |  | 0.95 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | power80 | `~1` | rand | 0.34 |  | 0.95 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | power20 | `~1` | wald | 0.118 | 0.846 | 0.9 | **FAIL** |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | power20 | `~1` | wald | 0.082 | 0.942 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | power50 | `~1` | wald | 0.228 | 0.76 | 0.9 | **FAIL** |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | power50 | `~1` | wald | 0.152 | 0.928 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | power80 | `~1` | wald | 0.382 | 0.694 | 0.9 | **FAIL** |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | power80 | `~1` | wald | 0.312 | 0.906 | 0.9 | ok |
| SeqOneByOne:SPBR | 50 | power20 | `~.` | rand | 0.09 |  | 0.95 | ok |
| SeqOneByOne:SPBR | 200 | power20 | `~.` | rand | 0.094 |  | 0.95 | ok |
| SeqOneByOne:SPBR | 50 | power50 | `~.` | rand | 0.2 |  | 0.95 | ok |
| SeqOneByOne:SPBR | 200 | power50 | `~.` | rand | 0.238 |  | 0.95 | ok |
| SeqOneByOne:SPBR | 50 | power80 | `~.` | rand | 0.33 |  | 0.95 | ok |
| SeqOneByOne:SPBR | 200 | power80 | `~.` | rand | 0.432 |  | 0.95 | ok |
| SeqOneByOne:SPBR | 50 | power20 | `~.` | wald | 0.108 | 0.9 | 0.9 | ok |
| SeqOneByOne:SPBR | 200 | power20 | `~.` | wald | 0.086 | 0.95 | 0.938 | ok |
| SeqOneByOne:SPBR | 50 | power50 | `~.` | wald | 0.252 | 0.732 | 0.9 | **FAIL** |
| SeqOneByOne:SPBR | 200 | power50 | `~.` | wald | 0.224 | 0.946 | 0.938 | ok |
| SeqOneByOne:SPBR | 50 | power80 | `~.` | wald | 0.45 | 0.498 | 0.9 | **FAIL** |
| SeqOneByOne:SPBR | 200 | power80 | `~.` | wald | 0.432 | 0.896 | 0.938 | **FAIL** |
| SeqOneByOne:SPBR | 50 | power20 | `~1` | rand | 0.09 |  | 0.95 | ok |
| SeqOneByOne:SPBR | 200 | power20 | `~1` | rand | 0.094 |  | 0.95 | ok |
| SeqOneByOne:SPBR | 50 | power50 | `~1` | rand | 0.2 |  | 0.95 | ok |
| SeqOneByOne:SPBR | 200 | power50 | `~1` | rand | 0.238 |  | 0.95 | ok |
| SeqOneByOne:SPBR | 50 | power80 | `~1` | rand | 0.33 |  | 0.95 | ok |
| SeqOneByOne:SPBR | 200 | power80 | `~1` | rand | 0.432 |  | 0.95 | ok |
| SeqOneByOne:SPBR | 50 | power20 | `~1` | wald | 0.108 | 0.9 | 0.9 | ok |
| SeqOneByOne:SPBR | 200 | power20 | `~1` | wald | 0.086 | 0.95 | 0.938 | ok |
| SeqOneByOne:SPBR | 50 | power50 | `~1` | wald | 0.252 | 0.732 | 0.9 | **FAIL** |
| SeqOneByOne:SPBR | 200 | power50 | `~1` | wald | 0.224 | 0.946 | 0.938 | ok |
| SeqOneByOne:SPBR | 50 | power80 | `~1` | wald | 0.45 | 0.498 | 0.9 | **FAIL** |
| SeqOneByOne:SPBR | 200 | power80 | `~1` | wald | 0.432 | 0.896 | 0.938 | **FAIL** |
| SeqOneByOne:SPBR@0.2 | 50 | power20 | `~.` | rand | 0.092 |  | 0.95 | ok |
| SeqOneByOne:SPBR@0.2 | 200 | power20 | `~.` | rand | 0.078 |  | 0.95 | ok |
| SeqOneByOne:SPBR@0.2 | 50 | power50 | `~.` | rand | 0.172 |  | 0.95 | ok |
| SeqOneByOne:SPBR@0.2 | 200 | power50 | `~.` | rand | 0.172 |  | 0.95 | ok |
| SeqOneByOne:SPBR@0.2 | 50 | power80 | `~.` | rand | 0.31 |  | 0.95 | ok |
| SeqOneByOne:SPBR@0.2 | 200 | power80 | `~.` | rand | 0.308 |  | 0.95 | ok |
| SeqOneByOne:SPBR@0.2 | 50 | power20 | `~.` | wald | 0.134 | 0.87 | 0.9 | ok |
| SeqOneByOne:SPBR@0.2 | 200 | power20 | `~.` | wald | 0.058 | 0.93 | 0.9 | ok |
| SeqOneByOne:SPBR@0.2 | 50 | power50 | `~.` | wald | 0.23 | 0.762 | 0.9 | **FAIL** |
| SeqOneByOne:SPBR@0.2 | 200 | power50 | `~.` | wald | 0.14 | 0.922 | 0.9 | ok |
| SeqOneByOne:SPBR@0.2 | 50 | power80 | `~.` | wald | 0.382 | 0.666 | 0.9 | **FAIL** |
| SeqOneByOne:SPBR@0.2 | 200 | power80 | `~.` | wald | 0.272 | 0.89 | 0.9 | ok |
| SeqOneByOne:SPBR@0.2 | 50 | power20 | `~1` | rand | 0.092 |  | 0.95 | ok |
| SeqOneByOne:SPBR@0.2 | 200 | power20 | `~1` | rand | 0.078 |  | 0.95 | ok |
| SeqOneByOne:SPBR@0.2 | 50 | power50 | `~1` | rand | 0.172 |  | 0.95 | ok |
| SeqOneByOne:SPBR@0.2 | 200 | power50 | `~1` | rand | 0.172 |  | 0.95 | ok |
| SeqOneByOne:SPBR@0.2 | 50 | power80 | `~1` | rand | 0.31 |  | 0.95 | ok |
| SeqOneByOne:SPBR@0.2 | 200 | power80 | `~1` | rand | 0.308 |  | 0.95 | ok |
| SeqOneByOne:SPBR@0.2 | 50 | power20 | `~1` | wald | 0.134 | 0.87 | 0.9 | ok |
| SeqOneByOne:SPBR@0.2 | 200 | power20 | `~1` | wald | 0.058 | 0.93 | 0.9 | ok |
| SeqOneByOne:SPBR@0.2 | 50 | power50 | `~1` | wald | 0.23 | 0.762 | 0.9 | **FAIL** |
| SeqOneByOne:SPBR@0.2 | 200 | power50 | `~1` | wald | 0.14 | 0.922 | 0.9 | ok |
| SeqOneByOne:SPBR@0.2 | 50 | power80 | `~1` | wald | 0.382 | 0.666 | 0.9 | **FAIL** |
| SeqOneByOne:SPBR@0.2 | 200 | power80 | `~1` | wald | 0.272 | 0.89 | 0.9 | ok |
| SeqOneByOne:Urn | 50 | power20 | `~.` | rand | 0.1 |  | 0.95 | ok |
| SeqOneByOne:Urn | 200 | power20 | `~.` | rand | 0.11 |  | 0.95 | ok |
| SeqOneByOne:Urn | 50 | power50 | `~.` | rand | 0.198 |  | 0.95 | ok |
| SeqOneByOne:Urn | 200 | power50 | `~.` | rand | 0.236 |  | 0.95 | ok |
| SeqOneByOne:Urn | 50 | power80 | `~.` | rand | 0.334 |  | 0.95 | ok |
| SeqOneByOne:Urn | 200 | power80 | `~.` | rand | 0.434 |  | 0.95 | ok |
| SeqOneByOne:Urn | 50 | power20 | `~.` | wald | 0.112 | 0.894 | 0.9 | ok |
| SeqOneByOne:Urn | 200 | power20 | `~.` | wald | 0.092 | 0.946 | 0.938 | ok |
| SeqOneByOne:Urn | 50 | power50 | `~.` | wald | 0.248 | 0.738 | 0.9 | **FAIL** |
| SeqOneByOne:Urn | 200 | power50 | `~.` | wald | 0.224 | 0.934 | 0.938 | ok |
| SeqOneByOne:Urn | 50 | power80 | `~.` | wald | 0.448 | 0.484 | 0.9 | **FAIL** |
| SeqOneByOne:Urn | 200 | power80 | `~.` | wald | 0.416 | 0.884 | 0.938 | **FAIL** |
| SeqOneByOne:Urn | 50 | power20 | `~1` | rand | 0.1 |  | 0.95 | ok |
| SeqOneByOne:Urn | 200 | power20 | `~1` | rand | 0.11 |  | 0.95 | ok |
| SeqOneByOne:Urn | 50 | power50 | `~1` | rand | 0.198 |  | 0.95 | ok |
| SeqOneByOne:Urn | 200 | power50 | `~1` | rand | 0.236 |  | 0.95 | ok |
| SeqOneByOne:Urn | 50 | power80 | `~1` | rand | 0.334 |  | 0.95 | ok |
| SeqOneByOne:Urn | 200 | power80 | `~1` | rand | 0.434 |  | 0.95 | ok |
| SeqOneByOne:Urn | 50 | power20 | `~1` | wald | 0.112 | 0.894 | 0.9 | ok |
| SeqOneByOne:Urn | 200 | power20 | `~1` | wald | 0.092 | 0.946 | 0.938 | ok |
| SeqOneByOne:Urn | 50 | power50 | `~1` | wald | 0.248 | 0.738 | 0.9 | **FAIL** |
| SeqOneByOne:Urn | 200 | power50 | `~1` | wald | 0.224 | 0.934 | 0.938 | ok |
| SeqOneByOne:Urn | 50 | power80 | `~1` | wald | 0.448 | 0.484 | 0.9 | **FAIL** |
| SeqOneByOne:Urn | 200 | power80 | `~1` | wald | 0.416 | 0.884 | 0.938 | **FAIL** |

[← Campaign 2026-11-15-e36c7710 summary](README.md)
