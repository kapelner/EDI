[← Campaign 2026-11-15-e36c7710 summary](README.md)

# Class AllSimpleWilcox

Part of the [Classes index](classes.md). Response type: ordinal. Status: null effect complete, power effects complete. Verdict: **fail** (332 flagged test(s): 332 failing, 0 pending, 0 cleared).

<picture><source media="(prefers-color-scheme: dark)" srcset="figures/class-AllSimpleWilcox-dark.png"><img alt="AllSimpleWilcox convergence of the error with n" src="figures/class-AllSimpleWilcox.png"></picture>

Convergence verdicts (worst over designs, formulas and effects; provisional until the class is complete):

| procedure | metric | verdict |
|---|---|---|
| estimator (bias) | bias | faster |
| wald | coverage | slower |
| rand | size | not applicable |
| wald | size | slower |

Null effect: 384 cells (0 failing). Size, coverage and bias / SD against the level each is held to.

| design | n | formula | procedure | size | coverage | bias / SD | size level | coverage level | verdict |
|---|---|---|---|---|---|---|---|---|---|
| Fixed:Bernoulli | 50 | `~.` | rand | 0.015 |  | -0.032 | 0.05 | 0.95 | ok |
| Fixed:Bernoulli | 200 | `~.` | rand | 0.001 |  | 0.032 | 0.05 | 0.95 | ok |
| Fixed:Bernoulli | 1000 | `~.` | rand | 0 |  |  | 0.05 | 0.95 | ok |
| Fixed:Bernoulli | 50 | `~.` | wald | 0.042 | 0.964 | -0.032 | 0.1 | 0.9 | ok |
| Fixed:Bernoulli | 200 | `~.` | wald | 0.049 | 0.957 | 0.032 | 0.0625 | 0.938 | ok |
| Fixed:Bernoulli | 1000 | `~.` | wald | 0.054 | 0.952 |  | 0.0525 | 0.948 | ok |
| Fixed:Bernoulli | 50 | `~1` | rand | 0.015 |  | -0.032 | 0.05 | 0.95 | ok |
| Fixed:Bernoulli | 200 | `~1` | rand | 0.001 |  | 0.032 | 0.05 | 0.95 | ok |
| Fixed:Bernoulli | 1000 | `~1` | rand | 0 |  |  | 0.05 | 0.95 | ok |
| Fixed:Bernoulli | 50 | `~1` | wald | 0.042 | 0.964 | -0.032 | 0.1 | 0.9 | ok |
| Fixed:Bernoulli | 200 | `~1` | wald | 0.049 | 0.957 | 0.032 | 0.0625 | 0.938 | ok |
| Fixed:Bernoulli | 1000 | `~1` | wald | 0.054 | 0.952 |  | 0.0525 | 0.948 | ok |
| Fixed:Bernoulli@0.2 | 50 | `~.` | rand | 0.005 |  | -0.067 | 0.05 | 0.95 | ok |
| Fixed:Bernoulli@0.2 | 200 | `~.` | rand | 0.007 |  | -0.036 | 0.05 | 0.95 | ok |
| Fixed:Bernoulli@0.2 | 1000 | `~.` | rand | 0 |  |  | 0.05 | 0.95 | ok |
| Fixed:Bernoulli@0.2 | 50 | `~.` | wald | 0.044 | 0.966 | -0.067 | 0.1 | 0.9 | ok |
| Fixed:Bernoulli@0.2 | 200 | `~.` | wald | 0.056 | 0.954 | -0.036 | 0.1 | 0.9 | ok |
| Fixed:Bernoulli@0.2 | 1000 | `~.` | wald | 0.049 | 0.957 |  | 0.0625 | 0.938 | ok |
| Fixed:Bernoulli@0.2 | 50 | `~1` | rand | 0.005 |  | -0.067 | 0.05 | 0.95 | ok |
| Fixed:Bernoulli@0.2 | 200 | `~1` | rand | 0.007 |  | -0.036 | 0.05 | 0.95 | ok |
| Fixed:Bernoulli@0.2 | 1000 | `~1` | rand | 0 |  |  | 0.05 | 0.95 | ok |
| Fixed:Bernoulli@0.2 | 50 | `~1` | wald | 0.044 | 0.966 | -0.067 | 0.1 | 0.9 | ok |
| Fixed:Bernoulli@0.2 | 200 | `~1` | wald | 0.056 | 0.954 | -0.036 | 0.1 | 0.9 | ok |
| Fixed:Bernoulli@0.2 | 1000 | `~1` | wald | 0.049 | 0.957 |  | 0.0625 | 0.938 | ok |
| Fixed:BinaryMatch | 50 | `~.` | rand | 0.016 |  | -0.028 | 0.05 | 0.95 | ok |
| Fixed:BinaryMatch | 200 | `~.` | rand | 0 |  |  | 0.05 | 0.95 | ok |
| Fixed:BinaryMatch | 1000 | `~.` | rand | 0 |  |  | 0.05 | 0.95 | ok |
| Fixed:BinaryMatch | 50 | `~.` | wald | 0.037 | 0.966 | -0.028 | 0.1 | 0.9 | ok |
| Fixed:BinaryMatch | 200 | `~.` | wald | 0.035 | 0.971 |  | 0.0625 | 0.938 | ok |
| Fixed:BinaryMatch | 1000 | `~.` | wald | 0.032 | 0.974 |  | 0.0525 | 0.948 | ok |
| Fixed:BinaryMatch | 50 | `~1` | rand | 0.016 |  | -0.028 | 0.05 | 0.95 | ok |
| Fixed:BinaryMatch | 200 | `~1` | rand | 0 |  |  | 0.05 | 0.95 | ok |
| Fixed:BinaryMatch | 1000 | `~1` | rand | 0 |  |  | 0.05 | 0.95 | ok |
| Fixed:BinaryMatch | 50 | `~1` | wald | 0.037 | 0.966 | -0.028 | 0.1 | 0.9 | ok |
| Fixed:BinaryMatch | 200 | `~1` | wald | 0.035 | 0.971 |  | 0.0625 | 0.938 | ok |
| Fixed:BinaryMatch | 1000 | `~1` | wald | 0.032 | 0.974 |  | 0.0525 | 0.948 | ok |
| Fixed:Blocking | 50 | `~.` | rand | 0.01 |  | 0.018 | 0.05 | 0.95 | ok |
| Fixed:Blocking | 200 | `~.` | rand | 0.001 |  | -0.032 | 0.05 | 0.95 | ok |
| Fixed:Blocking | 1000 | `~.` | rand | 0 |  |  | 0.05 | 0.95 | ok |
| Fixed:Blocking | 50 | `~.` | wald | 0.052 | 0.956 | 0.018 | 0.1 | 0.9 | ok |
| Fixed:Blocking | 200 | `~.` | wald | 0.044 | 0.962 | -0.032 | 0.0625 | 0.938 | ok |
| Fixed:Blocking | 1000 | `~.` | wald | 0.037 | 0.97 |  | 0.0525 | 0.948 | ok |
| Fixed:Blocking | 50 | `~1` | rand | 0.01 |  | 0.018 | 0.05 | 0.95 | ok |
| Fixed:Blocking | 200 | `~1` | rand | 0.001 |  | -0.032 | 0.05 | 0.95 | ok |
| Fixed:Blocking | 1000 | `~1` | rand | 0 |  |  | 0.05 | 0.95 | ok |
| Fixed:Blocking | 50 | `~1` | wald | 0.052 | 0.956 | 0.018 | 0.1 | 0.9 | ok |
| Fixed:Blocking | 200 | `~1` | wald | 0.044 | 0.962 | -0.032 | 0.0625 | 0.938 | ok |
| Fixed:Blocking | 1000 | `~1` | wald | 0.037 | 0.97 |  | 0.0525 | 0.948 | ok |
| Fixed:Blocking@0.2 | 50 | `~.` | rand | 0.006 |  | -0.096 | 0.05 | 0.95 | ok |
| Fixed:Blocking@0.2 | 200 | `~.` | rand | 0.008 |  | -0.09 | 0.05 | 0.95 | ok |
| Fixed:Blocking@0.2 | 1000 | `~.` | rand | 0 |  |  | 0.05 | 0.95 | ok |
| Fixed:Blocking@0.2 | 50 | `~.` | wald | 0.041 | 0.964 | -0.096 | 0.1 | 0.9 | ok |
| Fixed:Blocking@0.2 | 200 | `~.` | wald | 0.046 | 0.959 | -0.09 | 0.1 | 0.9 | ok |
| Fixed:Blocking@0.2 | 1000 | `~.` | wald | 0.05 | 0.954 |  | 0.0625 | 0.938 | ok |
| Fixed:Blocking@0.2 | 50 | `~1` | rand | 0.006 |  | -0.096 | 0.05 | 0.95 | ok |
| Fixed:Blocking@0.2 | 200 | `~1` | rand | 0.008 |  | -0.09 | 0.05 | 0.95 | ok |
| Fixed:Blocking@0.2 | 1000 | `~1` | rand | 0 |  |  | 0.05 | 0.95 | ok |
| Fixed:Blocking@0.2 | 50 | `~1` | wald | 0.041 | 0.964 | -0.096 | 0.1 | 0.9 | ok |
| Fixed:Blocking@0.2 | 200 | `~1` | wald | 0.046 | 0.959 | -0.09 | 0.1 | 0.9 | ok |
| Fixed:Blocking@0.2 | 1000 | `~1` | wald | 0.05 | 0.954 |  | 0.0625 | 0.938 | ok |
| Fixed:Greedy | 50 | `~.` | rand | 0.019 |  | 0.041 | 0.05 | 0.95 | ok |
| Fixed:Greedy | 200 | `~.` | rand | 0 |  |  | 0.05 | 0.95 | ok |
| Fixed:Greedy | 1000 | `~.` | rand | 0 |  |  | 0.05 | 0.95 | ok |
| Fixed:Greedy | 50 | `~.` | wald | 0.033 | 0.976 | 0.041 | 0.1 | 0.9 | ok |
| Fixed:Greedy | 200 | `~.` | wald | 0.029 | 0.978 |  | 0.0625 | 0.938 | ok |
| Fixed:Greedy | 1000 | `~.` | wald | 0.032 | 0.97 |  | 0.0525 | 0.948 | ok |
| Fixed:Greedy | 50 | `~1` | rand | 0.019 |  | 0.041 | 0.05 | 0.95 | ok |
| Fixed:Greedy | 200 | `~1` | rand | 0 |  |  | 0.05 | 0.95 | ok |
| Fixed:Greedy | 1000 | `~1` | rand | 0 |  |  | 0.05 | 0.95 | ok |
| Fixed:Greedy | 50 | `~1` | wald | 0.033 | 0.976 | 0.041 | 0.1 | 0.9 | ok |
| Fixed:Greedy | 200 | `~1` | wald | 0.029 | 0.978 |  | 0.0625 | 0.938 | ok |
| Fixed:Greedy | 1000 | `~1` | wald | 0.032 | 0.97 |  | 0.0525 | 0.948 | ok |
| Fixed:Greedy@0.2 | 50 | `~.` | rand | 0.003 |  | -0.064 | 0.05 | 0.95 | ok |
| Fixed:Greedy@0.2 | 200 | `~.` | rand | 0.002 |  | -0.045 | 0.05 | 0.95 | ok |
| Fixed:Greedy@0.2 | 1000 | `~.` | rand | 0 |  |  | 0.05 | 0.95 | ok |
| Fixed:Greedy@0.2 | 50 | `~.` | wald | 0.018 | 0.982 | -0.064 | 0.1 | 0.9 | ok |
| Fixed:Greedy@0.2 | 200 | `~.` | wald | 0.028 | 0.974 | -0.045 | 0.1 | 0.9 | ok |
| Fixed:Greedy@0.2 | 1000 | `~.` | wald | 0.02 | 0.981 |  | 0.0625 | 0.938 | ok |
| Fixed:Greedy@0.2 | 50 | `~1` | rand | 0.003 |  | -0.064 | 0.05 | 0.95 | ok |
| Fixed:Greedy@0.2 | 200 | `~1` | rand | 0.002 |  | -0.045 | 0.05 | 0.95 | ok |
| Fixed:Greedy@0.2 | 1000 | `~1` | rand | 0 |  |  | 0.05 | 0.95 | ok |
| Fixed:Greedy@0.2 | 50 | `~1` | wald | 0.018 | 0.982 | -0.064 | 0.1 | 0.9 | ok |
| Fixed:Greedy@0.2 | 200 | `~1` | wald | 0.028 | 0.974 | -0.045 | 0.1 | 0.9 | ok |
| Fixed:Greedy@0.2 | 1000 | `~1` | wald | 0.02 | 0.981 |  | 0.0625 | 0.938 | ok |
| Fixed:GreedyDOptimal | 50 | `~.` | rand | 0.019 |  | 0.041 | 0.05 | 0.95 | ok |
| Fixed:GreedyDOptimal | 200 | `~.` | rand | 0 |  |  | 0.05 | 0.95 | ok |
| Fixed:GreedyDOptimal | 1000 | `~.` | rand | 0 |  |  | 0.05 | 0.95 | ok |
| Fixed:GreedyDOptimal | 50 | `~.` | wald | 0.033 | 0.976 | 0.041 | 0.1 | 0.9 | ok |
| Fixed:GreedyDOptimal | 200 | `~.` | wald | 0.029 | 0.978 |  | 0.0625 | 0.938 | ok |
| Fixed:GreedyDOptimal | 1000 | `~.` | wald | 0.032 | 0.97 |  | 0.0525 | 0.948 | ok |
| Fixed:GreedyDOptimal | 50 | `~1` | rand | 0.019 |  | 0.041 | 0.05 | 0.95 | ok |
| Fixed:GreedyDOptimal | 200 | `~1` | rand | 0 |  |  | 0.05 | 0.95 | ok |
| Fixed:GreedyDOptimal | 1000 | `~1` | rand | 0 |  |  | 0.05 | 0.95 | ok |
| Fixed:GreedyDOptimal | 50 | `~1` | wald | 0.033 | 0.976 | 0.041 | 0.1 | 0.9 | ok |
| Fixed:GreedyDOptimal | 200 | `~1` | wald | 0.029 | 0.978 |  | 0.0625 | 0.938 | ok |
| Fixed:GreedyDOptimal | 1000 | `~1` | wald | 0.032 | 0.97 |  | 0.0525 | 0.948 | ok |
| Fixed:GreedyDOptimal@0.2 | 50 | `~.` | rand | 0.003 |  | -0.064 | 0.05 | 0.95 | ok |
| Fixed:GreedyDOptimal@0.2 | 200 | `~.` | rand | 0.002 |  | -0.045 | 0.05 | 0.95 | ok |
| Fixed:GreedyDOptimal@0.2 | 1000 | `~.` | rand | 0 |  |  | 0.05 | 0.95 | ok |
| Fixed:GreedyDOptimal@0.2 | 50 | `~.` | wald | 0.018 | 0.982 | -0.064 | 0.1 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 200 | `~.` | wald | 0.028 | 0.974 | -0.045 | 0.1 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 1000 | `~.` | wald | 0.02 | 0.981 |  | 0.0625 | 0.938 | ok |
| Fixed:GreedyDOptimal@0.2 | 50 | `~1` | rand | 0.003 |  | -0.064 | 0.05 | 0.95 | ok |
| Fixed:GreedyDOptimal@0.2 | 200 | `~1` | rand | 0.002 |  | -0.045 | 0.05 | 0.95 | ok |
| Fixed:GreedyDOptimal@0.2 | 1000 | `~1` | rand | 0 |  |  | 0.05 | 0.95 | ok |
| Fixed:GreedyDOptimal@0.2 | 50 | `~1` | wald | 0.018 | 0.982 | -0.064 | 0.1 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 200 | `~1` | wald | 0.028 | 0.974 | -0.045 | 0.1 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 1000 | `~1` | wald | 0.02 | 0.981 |  | 0.0625 | 0.938 | ok |
| Fixed:iBCRD | 50 | `~.` | rand | 0.005 |  | 0.035 | 0.05 | 0.95 | ok |
| Fixed:iBCRD | 200 | `~.` | rand | 0.001 |  | -0.032 | 0.05 | 0.95 | ok |
| Fixed:iBCRD | 1000 | `~.` | rand | 0 |  |  | 0.05 | 0.95 | ok |
| Fixed:iBCRD | 50 | `~.` | wald | 0.041 | 0.967 | 0.035 | 0.1 | 0.9 | ok |
| Fixed:iBCRD | 200 | `~.` | wald | 0.041 | 0.967 | -0.032 | 0.0625 | 0.938 | ok |
| Fixed:iBCRD | 1000 | `~.` | wald | 0.047 | 0.965 |  | 0.0525 | 0.948 | ok |
| Fixed:iBCRD | 50 | `~1` | rand | 0.005 |  | 0.035 | 0.05 | 0.95 | ok |
| Fixed:iBCRD | 200 | `~1` | rand | 0.001 |  | -0.032 | 0.05 | 0.95 | ok |
| Fixed:iBCRD | 1000 | `~1` | rand | 0 |  |  | 0.05 | 0.95 | ok |
| Fixed:iBCRD | 50 | `~1` | wald | 0.041 | 0.967 | 0.035 | 0.1 | 0.9 | ok |
| Fixed:iBCRD | 200 | `~1` | wald | 0.041 | 0.967 | -0.032 | 0.0625 | 0.938 | ok |
| Fixed:iBCRD | 1000 | `~1` | wald | 0.047 | 0.965 |  | 0.0525 | 0.948 | ok |
| Fixed:iBCRD@0.2 | 50 | `~.` | rand | 0.004 |  | -0.067 | 0.05 | 0.95 | ok |
| Fixed:iBCRD@0.2 | 200 | `~.` | rand | 0.002 |  | -0.045 | 0.05 | 0.95 | ok |
| Fixed:iBCRD@0.2 | 1000 | `~.` | rand | 0 |  |  | 0.05 | 0.95 | ok |
| Fixed:iBCRD@0.2 | 50 | `~.` | wald | 0.038 | 0.965 | -0.067 | 0.1 | 0.9 | ok |
| Fixed:iBCRD@0.2 | 200 | `~.` | wald | 0.038 | 0.963 | -0.045 | 0.1 | 0.9 | ok |
| Fixed:iBCRD@0.2 | 1000 | `~.` | wald | 0.05 | 0.953 |  | 0.0625 | 0.938 | ok |
| Fixed:iBCRD@0.2 | 50 | `~1` | rand | 0.004 |  | -0.067 | 0.05 | 0.95 | ok |
| Fixed:iBCRD@0.2 | 200 | `~1` | rand | 0.002 |  | -0.045 | 0.05 | 0.95 | ok |
| Fixed:iBCRD@0.2 | 1000 | `~1` | rand | 0 |  |  | 0.05 | 0.95 | ok |
| Fixed:iBCRD@0.2 | 50 | `~1` | wald | 0.038 | 0.965 | -0.067 | 0.1 | 0.9 | ok |
| Fixed:iBCRD@0.2 | 200 | `~1` | wald | 0.038 | 0.963 | -0.045 | 0.1 | 0.9 | ok |
| Fixed:iBCRD@0.2 | 1000 | `~1` | wald | 0.05 | 0.953 |  | 0.0625 | 0.938 | ok |
| Fixed:MatchingGreedyPairSwitching | 50 | `~.` | rand | 0.016 |  | 0.036 | 0.05 | 0.95 | ok |
| Fixed:MatchingGreedyPairSwitching | 200 | `~.` | rand | 0 |  |  | 0.05 | 0.95 | ok |
| Fixed:MatchingGreedyPairSwitching | 1000 | `~.` | rand | 0 |  |  | 0.05 | 0.95 | ok |
| Fixed:MatchingGreedyPairSwitching | 50 | `~.` | wald | 0.027 | 0.978 | 0.036 | 0.1 | 0.9 | ok |
| Fixed:MatchingGreedyPairSwitching | 200 | `~.` | wald | 0.032 | 0.972 |  | 0.0625 | 0.938 | ok |
| Fixed:MatchingGreedyPairSwitching | 1000 | `~.` | wald | 0.033 | 0.971 |  | 0.0525 | 0.948 | ok |
| Fixed:MatchingGreedyPairSwitching | 50 | `~1` | rand | 0.016 |  | 0.036 | 0.05 | 0.95 | ok |
| Fixed:MatchingGreedyPairSwitching | 200 | `~1` | rand | 0 |  |  | 0.05 | 0.95 | ok |
| Fixed:MatchingGreedyPairSwitching | 1000 | `~1` | rand | 0 |  |  | 0.05 | 0.95 | ok |
| Fixed:MatchingGreedyPairSwitching | 50 | `~1` | wald | 0.027 | 0.978 | 0.036 | 0.1 | 0.9 | ok |
| Fixed:MatchingGreedyPairSwitching | 200 | `~1` | wald | 0.032 | 0.972 |  | 0.0625 | 0.938 | ok |
| Fixed:MatchingGreedyPairSwitching | 1000 | `~1` | wald | 0.033 | 0.971 |  | 0.0525 | 0.948 | ok |
| Fixed:Optimal | 50 | `~.` | wald | 0.022 | 0.982 | -0.064 | 0.1 | 0.9 | ok |
| Fixed:Optimal | 200 | `~.` | wald | 0.033 | 0.97 |  | 0.0625 | 0.938 | ok |
| Fixed:Optimal | 1000 | `~.` | wald | 0.031 | 0.973 |  | 0.0525 | 0.948 | ok |
| Fixed:Optimal | 50 | `~1` | wald | 0.022 | 0.982 | -0.064 | 0.1 | 0.9 | ok |
| Fixed:Optimal | 200 | `~1` | wald | 0.033 | 0.97 |  | 0.0625 | 0.938 | ok |
| Fixed:Optimal | 1000 | `~1` | wald | 0.031 | 0.973 |  | 0.0525 | 0.948 | ok |
| Fixed:Optimal@0.2 | 50 | `~.` | wald | 0.031 | 0.972 | -0.051 | 0.1 | 0.9 | ok |
| Fixed:Optimal@0.2 | 200 | `~.` | wald | 0.027 | 0.979 |  | 0.1 | 0.9 | ok |
| Fixed:Optimal@0.2 | 1000 | `~.` | wald | 0.021 | 0.981 |  | 0.0625 | 0.938 | ok |
| Fixed:Optimal@0.2 | 50 | `~1` | wald | 0.031 | 0.972 | -0.051 | 0.1 | 0.9 | ok |
| Fixed:Optimal@0.2 | 200 | `~1` | wald | 0.027 | 0.979 |  | 0.1 | 0.9 | ok |
| Fixed:Optimal@0.2 | 1000 | `~1` | wald | 0.021 | 0.981 |  | 0.0625 | 0.938 | ok |
| Fixed:OptimalBlocks | 50 | `~.` | rand | 0.014 |  | 0.034 | 0.05 | 0.95 | ok |
| Fixed:OptimalBlocks | 200 | `~.` | rand | 0.001 |  | -0.032 | 0.05 | 0.95 | ok |
| Fixed:OptimalBlocks | 1000 | `~.` | rand | 0 |  |  | 0.05 | 0.95 | ok |
| Fixed:OptimalBlocks | 50 | `~.` | wald | 0.048 | 0.961 | 0.034 | 0.1 | 0.9 | ok |
| Fixed:OptimalBlocks | 200 | `~.` | wald | 0.033 | 0.971 | -0.032 | 0.0625 | 0.938 | ok |
| Fixed:OptimalBlocks | 1000 | `~.` | wald | 0.036 | 0.97 |  | 0.0525 | 0.948 | ok |
| Fixed:OptimalBlocks | 50 | `~1` | rand | 0.014 |  | 0.034 | 0.05 | 0.95 | ok |
| Fixed:OptimalBlocks | 200 | `~1` | rand | 0.001 |  | -0.032 | 0.05 | 0.95 | ok |
| Fixed:OptimalBlocks | 1000 | `~1` | rand | 0 |  |  | 0.05 | 0.95 | ok |
| Fixed:OptimalBlocks | 50 | `~1` | wald | 0.048 | 0.961 | 0.034 | 0.1 | 0.9 | ok |
| Fixed:OptimalBlocks | 200 | `~1` | wald | 0.033 | 0.971 | -0.032 | 0.0625 | 0.938 | ok |
| Fixed:OptimalBlocks | 1000 | `~1` | wald | 0.036 | 0.97 |  | 0.0525 | 0.948 | ok |
| Fixed:OptimalBlocks@0.2 | 50 | `~.` | rand | 0.008 |  | -0.087 | 0.05 | 0.95 | ok |
| Fixed:OptimalBlocks@0.2 | 200 | `~.` | rand | 0.003 |  | -0.055 | 0.05 | 0.95 | ok |
| Fixed:OptimalBlocks@0.2 | 1000 | `~.` | rand | 0 |  |  | 0.05 | 0.95 | ok |
| Fixed:OptimalBlocks@0.2 | 50 | `~.` | wald | 0.051 | 0.951 | -0.087 | 0.1 | 0.9 | ok |
| Fixed:OptimalBlocks@0.2 | 200 | `~.` | wald | 0.029 | 0.975 | -0.055 | 0.1 | 0.9 | ok |
| Fixed:OptimalBlocks@0.2 | 1000 | `~.` | wald | 0.026 | 0.977 |  | 0.0625 | 0.938 | ok |
| Fixed:OptimalBlocks@0.2 | 50 | `~1` | rand | 0.008 |  | -0.087 | 0.05 | 0.95 | ok |
| Fixed:OptimalBlocks@0.2 | 200 | `~1` | rand | 0.003 |  | -0.055 | 0.05 | 0.95 | ok |
| Fixed:OptimalBlocks@0.2 | 1000 | `~1` | rand | 0 |  |  | 0.05 | 0.95 | ok |
| Fixed:OptimalBlocks@0.2 | 50 | `~1` | wald | 0.051 | 0.951 | -0.087 | 0.1 | 0.9 | ok |
| Fixed:OptimalBlocks@0.2 | 200 | `~1` | wald | 0.029 | 0.975 | -0.055 | 0.1 | 0.9 | ok |
| Fixed:OptimalBlocks@0.2 | 1000 | `~1` | wald | 0.026 | 0.977 |  | 0.0625 | 0.938 | ok |
| Fixed:Rerandomization | 50 | `~.` | rand | 0.006 |  | 0.0073 | 0.05 | 0.95 | ok |
| Fixed:Rerandomization | 200 | `~.` | rand | 0 |  |  | 0.05 | 0.95 | ok |
| Fixed:Rerandomization | 1000 | `~.` | rand | 0 |  |  | 0.05 | 0.95 | ok |
| Fixed:Rerandomization | 50 | `~.` | wald | 0.039 | 0.966 | 0.0073 | 0.1 | 0.9 | ok |
| Fixed:Rerandomization | 200 | `~.` | wald | 0.057 | 0.95 |  | 0.0625 | 0.938 | ok |
| Fixed:Rerandomization | 1000 | `~.` | wald | 0.056 | 0.949 |  | 0.0525 | 0.948 | ok |
| Fixed:Rerandomization | 50 | `~1` | rand | 0.006 |  | 0.0073 | 0.05 | 0.95 | ok |
| Fixed:Rerandomization | 200 | `~1` | rand | 0 |  |  | 0.05 | 0.95 | ok |
| Fixed:Rerandomization | 1000 | `~1` | rand | 0 |  |  | 0.05 | 0.95 | ok |
| Fixed:Rerandomization | 50 | `~1` | wald | 0.039 | 0.966 | 0.0073 | 0.1 | 0.9 | ok |
| Fixed:Rerandomization | 200 | `~1` | wald | 0.057 | 0.95 |  | 0.0625 | 0.938 | ok |
| Fixed:Rerandomization | 1000 | `~1` | wald | 0.056 | 0.949 |  | 0.0525 | 0.948 | ok |
| Fixed:Rerandomization@0.2 | 50 | `~.` | rand | 0.007 |  | -0.066 | 0.05 | 0.95 | ok |
| Fixed:Rerandomization@0.2 | 200 | `~.` | rand | 0.007 |  | -0.036 | 0.05 | 0.95 | ok |
| Fixed:Rerandomization@0.2 | 1000 | `~.` | rand | 0 |  |  | 0.05 | 0.95 | ok |
| Fixed:Rerandomization@0.2 | 50 | `~.` | wald | 0.05 | 0.954 | -0.066 | 0.1 | 0.9 | ok |
| Fixed:Rerandomization@0.2 | 200 | `~.` | wald | 0.041 | 0.962 | -0.036 | 0.1 | 0.9 | ok |
| Fixed:Rerandomization@0.2 | 1000 | `~.` | wald | 0.044 | 0.964 |  | 0.0625 | 0.938 | ok |
| Fixed:Rerandomization@0.2 | 50 | `~1` | rand | 0.007 |  | -0.066 | 0.05 | 0.95 | ok |
| Fixed:Rerandomization@0.2 | 200 | `~1` | rand | 0.007 |  | -0.036 | 0.05 | 0.95 | ok |
| Fixed:Rerandomization@0.2 | 1000 | `~1` | rand | 0 |  |  | 0.05 | 0.95 | ok |
| Fixed:Rerandomization@0.2 | 50 | `~1` | wald | 0.05 | 0.954 | -0.066 | 0.1 | 0.9 | ok |
| Fixed:Rerandomization@0.2 | 200 | `~1` | wald | 0.041 | 0.962 | -0.036 | 0.1 | 0.9 | ok |
| Fixed:Rerandomization@0.2 | 1000 | `~1` | wald | 0.044 | 0.964 |  | 0.0625 | 0.938 | ok |
| SeqOneByOne:Atkinson | 50 | `~.` | rand | 0.01 |  | 0.011 | 0.05 | 0.95 | ok |
| SeqOneByOne:Atkinson | 200 | `~.` | rand | 0 |  |  | 0.05 | 0.95 | ok |
| SeqOneByOne:Atkinson | 1000 | `~.` | rand | 0 |  |  | 0.05 | 0.95 | ok |
| SeqOneByOne:Atkinson | 50 | `~.` | wald | 0.026 | 0.979 | 0.011 | 0.1 | 0.9 | ok |
| SeqOneByOne:Atkinson | 200 | `~.` | wald | 0.02 | 0.988 |  | 0.0625 | 0.938 | ok |
| SeqOneByOne:Atkinson | 1000 | `~.` | wald | 0.024 | 0.983 |  | 0.0525 | 0.948 | ok |
| SeqOneByOne:Atkinson | 50 | `~1` | rand | 0.01 |  | 0.011 | 0.05 | 0.95 | ok |
| SeqOneByOne:Atkinson | 200 | `~1` | rand | 0 |  |  | 0.05 | 0.95 | ok |
| SeqOneByOne:Atkinson | 1000 | `~1` | rand | 0 |  |  | 0.05 | 0.95 | ok |
| SeqOneByOne:Atkinson | 50 | `~1` | wald | 0.026 | 0.979 | 0.011 | 0.1 | 0.9 | ok |
| SeqOneByOne:Atkinson | 200 | `~1` | wald | 0.02 | 0.988 |  | 0.0625 | 0.938 | ok |
| SeqOneByOne:Atkinson | 1000 | `~1` | wald | 0.024 | 0.983 |  | 0.0525 | 0.948 | ok |
| SeqOneByOne:Bernoulli | 50 | `~.` | rand | 0.011 |  | 0 | 0.05 | 0.95 | ok |
| SeqOneByOne:Bernoulli | 200 | `~.` | rand | 0 |  |  | 0.05 | 0.95 | ok |
| SeqOneByOne:Bernoulli | 1000 | `~.` | rand | 0 |  |  | 0.05 | 0.95 | ok |
| SeqOneByOne:Bernoulli | 50 | `~.` | wald | 0.049 | 0.958 | 0 | 0.1 | 0.9 | ok |
| SeqOneByOne:Bernoulli | 200 | `~.` | wald | 0.049 | 0.962 |  | 0.0625 | 0.938 | ok |
| SeqOneByOne:Bernoulli | 1000 | `~.` | wald | 0.055 | 0.959 |  | 0.0525 | 0.948 | ok |
| SeqOneByOne:Bernoulli | 50 | `~1` | rand | 0.011 |  | 0 | 0.05 | 0.95 | ok |
| SeqOneByOne:Bernoulli | 200 | `~1` | rand | 0 |  |  | 0.05 | 0.95 | ok |
| SeqOneByOne:Bernoulli | 1000 | `~1` | rand | 0 |  |  | 0.05 | 0.95 | ok |
| SeqOneByOne:Bernoulli | 50 | `~1` | wald | 0.049 | 0.958 | 0 | 0.1 | 0.9 | ok |
| SeqOneByOne:Bernoulli | 200 | `~1` | wald | 0.049 | 0.962 |  | 0.0625 | 0.938 | ok |
| SeqOneByOne:Bernoulli | 1000 | `~1` | wald | 0.055 | 0.959 |  | 0.0525 | 0.948 | ok |
| SeqOneByOne:Bernoulli@0.2 | 50 | `~.` | rand | 0.008 |  | -0.091 | 0.05 | 0.95 | ok |
| SeqOneByOne:Bernoulli@0.2 | 200 | `~.` | rand | 0.007 |  | -0.06 | 0.05 | 0.95 | ok |
| SeqOneByOne:Bernoulli@0.2 | 1000 | `~.` | rand | 0 |  |  | 0.05 | 0.95 | ok |
| SeqOneByOne:Bernoulli@0.2 | 50 | `~.` | wald | 0.048 | 0.959 | -0.091 | 0.1 | 0.9 | ok |
| SeqOneByOne:Bernoulli@0.2 | 200 | `~.` | wald | 0.054 | 0.957 | -0.06 | 0.1 | 0.9 | ok |
| SeqOneByOne:Bernoulli@0.2 | 1000 | `~.` | wald | 0.044 | 0.958 |  | 0.0625 | 0.938 | ok |
| SeqOneByOne:Bernoulli@0.2 | 50 | `~1` | rand | 0.008 |  | -0.091 | 0.05 | 0.95 | ok |
| SeqOneByOne:Bernoulli@0.2 | 200 | `~1` | rand | 0.007 |  | -0.06 | 0.05 | 0.95 | ok |
| SeqOneByOne:Bernoulli@0.2 | 1000 | `~1` | rand | 0 |  |  | 0.05 | 0.95 | ok |
| SeqOneByOne:Bernoulli@0.2 | 50 | `~1` | wald | 0.048 | 0.959 | -0.091 | 0.1 | 0.9 | ok |
| SeqOneByOne:Bernoulli@0.2 | 200 | `~1` | wald | 0.054 | 0.957 | -0.06 | 0.1 | 0.9 | ok |
| SeqOneByOne:Bernoulli@0.2 | 1000 | `~1` | wald | 0.044 | 0.958 |  | 0.0625 | 0.938 | ok |
| SeqOneByOne:Efron | 50 | `~.` | rand | 0.008 |  | 0.036 | 0.05 | 0.95 | ok |
| SeqOneByOne:Efron | 200 | `~.` | rand | 0 |  |  | 0.05 | 0.95 | ok |
| SeqOneByOne:Efron | 1000 | `~.` | rand | 0 |  |  | 0.05 | 0.95 | ok |
| SeqOneByOne:Efron | 50 | `~.` | wald | 0.048 | 0.959 | 0.036 | 0.1 | 0.9 | ok |
| SeqOneByOne:Efron | 200 | `~.` | wald | 0.047 | 0.961 |  | 0.0625 | 0.938 | ok |
| SeqOneByOne:Efron | 1000 | `~.` | wald | 0.043 | 0.968 |  | 0.0525 | 0.948 | ok |
| SeqOneByOne:Efron | 50 | `~1` | rand | 0.008 |  | 0.036 | 0.05 | 0.95 | ok |
| SeqOneByOne:Efron | 200 | `~1` | rand | 0 |  |  | 0.05 | 0.95 | ok |
| SeqOneByOne:Efron | 1000 | `~1` | rand | 0 |  |  | 0.05 | 0.95 | ok |
| SeqOneByOne:Efron | 50 | `~1` | wald | 0.048 | 0.959 | 0.036 | 0.1 | 0.9 | ok |
| SeqOneByOne:Efron | 200 | `~1` | wald | 0.047 | 0.961 |  | 0.0625 | 0.938 | ok |
| SeqOneByOne:Efron | 1000 | `~1` | wald | 0.043 | 0.968 |  | 0.0525 | 0.948 | ok |
| SeqOneByOne:iBCRD | 50 | `~.` | rand | 0.006 |  | 0.014 | 0.05 | 0.95 | ok |
| SeqOneByOne:iBCRD | 200 | `~.` | rand | 0.002 |  | 0 | 0.05 | 0.95 | ok |
| SeqOneByOne:iBCRD | 1000 | `~.` | rand | 0 |  |  | 0.05 | 0.95 | ok |
| SeqOneByOne:iBCRD | 50 | `~.` | wald | 0.047 | 0.959 | 0.014 | 0.1 | 0.9 | ok |
| SeqOneByOne:iBCRD | 200 | `~.` | wald | 0.049 | 0.956 | 0 | 0.0625 | 0.938 | ok |
| SeqOneByOne:iBCRD | 1000 | `~.` | wald | 0.052 | 0.961 |  | 0.0525 | 0.948 | ok |
| SeqOneByOne:iBCRD | 50 | `~1` | rand | 0.006 |  | 0.014 | 0.05 | 0.95 | ok |
| SeqOneByOne:iBCRD | 200 | `~1` | rand | 0.002 |  | 0 | 0.05 | 0.95 | ok |
| SeqOneByOne:iBCRD | 1000 | `~1` | rand | 0 |  |  | 0.05 | 0.95 | ok |
| SeqOneByOne:iBCRD | 50 | `~1` | wald | 0.047 | 0.959 | 0.014 | 0.1 | 0.9 | ok |
| SeqOneByOne:iBCRD | 200 | `~1` | wald | 0.049 | 0.956 | 0 | 0.0625 | 0.938 | ok |
| SeqOneByOne:iBCRD | 1000 | `~1` | wald | 0.052 | 0.961 |  | 0.0525 | 0.948 | ok |
| SeqOneByOne:iBCRD@0.2 | 50 | `~.` | rand | 0.007 |  | -0.11 | 0.05 | 0.95 | ok |
| SeqOneByOne:iBCRD@0.2 | 200 | `~.` | rand | 0.008 |  | -0.045 | 0.05 | 0.95 | ok |
| SeqOneByOne:iBCRD@0.2 | 1000 | `~.` | rand | 0 |  |  | 0.05 | 0.95 | ok |
| SeqOneByOne:iBCRD@0.2 | 50 | `~.` | wald | 0.07 | 0.936 | -0.11 | 0.1 | 0.9 | ok |
| SeqOneByOne:iBCRD@0.2 | 200 | `~.` | wald | 0.043 | 0.962 | -0.045 | 0.1 | 0.9 | ok |
| SeqOneByOne:iBCRD@0.2 | 1000 | `~.` | wald | 0.047 | 0.956 |  | 0.0625 | 0.938 | ok |
| SeqOneByOne:iBCRD@0.2 | 50 | `~1` | rand | 0.007 |  | -0.11 | 0.05 | 0.95 | ok |
| SeqOneByOne:iBCRD@0.2 | 200 | `~1` | rand | 0.008 |  | -0.045 | 0.05 | 0.95 | ok |
| SeqOneByOne:iBCRD@0.2 | 1000 | `~1` | rand | 0 |  |  | 0.05 | 0.95 | ok |
| SeqOneByOne:iBCRD@0.2 | 50 | `~1` | wald | 0.07 | 0.936 | -0.11 | 0.1 | 0.9 | ok |
| SeqOneByOne:iBCRD@0.2 | 200 | `~1` | wald | 0.043 | 0.962 | -0.045 | 0.1 | 0.9 | ok |
| SeqOneByOne:iBCRD@0.2 | 1000 | `~1` | wald | 0.047 | 0.956 |  | 0.0625 | 0.938 | ok |
| SeqOneByOne:KK14 | 50 | `~.` | rand | 0.014 |  | -0.04 | 0.05 | 0.95 | ok |
| SeqOneByOne:KK14 | 200 | `~.` | rand | 0.001 |  | 0.032 | 0.05 | 0.95 | ok |
| SeqOneByOne:KK14 | 1000 | `~.` | rand | 0 |  |  | 0.05 | 0.95 | ok |
| SeqOneByOne:KK14 | 50 | `~.` | wald | 0.034 | 0.972 | -0.04 | 0.1 | 0.9 | ok |
| SeqOneByOne:KK14 | 200 | `~.` | wald | 0.034 | 0.972 | 0.032 | 0.0625 | 0.938 | ok |
| SeqOneByOne:KK14 | 1000 | `~.` | wald | 0.028 | 0.976 |  | 0.0525 | 0.948 | ok |
| SeqOneByOne:KK14 | 50 | `~1` | rand | 0.014 |  | -0.04 | 0.05 | 0.95 | ok |
| SeqOneByOne:KK14 | 200 | `~1` | rand | 0.001 |  | 0.032 | 0.05 | 0.95 | ok |
| SeqOneByOne:KK14 | 1000 | `~1` | rand | 0 |  |  | 0.05 | 0.95 | ok |
| SeqOneByOne:KK14 | 50 | `~1` | wald | 0.034 | 0.972 | -0.04 | 0.1 | 0.9 | ok |
| SeqOneByOne:KK14 | 200 | `~1` | wald | 0.034 | 0.972 | 0.032 | 0.0625 | 0.938 | ok |
| SeqOneByOne:KK14 | 1000 | `~1` | wald | 0.028 | 0.976 |  | 0.0525 | 0.948 | ok |
| SeqOneByOne:KK21 | 50 | `~.` | rand | 0.012 |  | -0.017 | 0.05 | 0.95 | ok |
| SeqOneByOne:KK21 | 200 | `~.` | rand | 0 |  |  | 0.05 | 0.95 | ok |
| SeqOneByOne:KK21 | 1000 | `~.` | rand | 0 |  |  | 0.05 | 0.95 | ok |
| SeqOneByOne:KK21 | 50 | `~.` | wald | 0.021 | 0.985 | -0.017 | 0.1 | 0.9 | ok |
| SeqOneByOne:KK21 | 200 | `~.` | wald | 0.034 | 0.969 |  | 0.0625 | 0.938 | ok |
| SeqOneByOne:KK21 | 1000 | `~.` | wald | 0.031 | 0.976 |  | 0.0525 | 0.948 | ok |
| SeqOneByOne:KK21 | 50 | `~1` | rand | 0.012 |  | -0.017 | 0.05 | 0.95 | ok |
| SeqOneByOne:KK21 | 200 | `~1` | rand | 0 |  |  | 0.05 | 0.95 | ok |
| SeqOneByOne:KK21 | 1000 | `~1` | rand | 0 |  |  | 0.05 | 0.95 | ok |
| SeqOneByOne:KK21 | 50 | `~1` | wald | 0.021 | 0.985 | -0.017 | 0.1 | 0.9 | ok |
| SeqOneByOne:KK21 | 200 | `~1` | wald | 0.034 | 0.969 |  | 0.0625 | 0.938 | ok |
| SeqOneByOne:KK21 | 1000 | `~1` | wald | 0.031 | 0.976 |  | 0.0525 | 0.948 | ok |
| SeqOneByOne:KK21stepwise | 50 | `~.` | rand | 0.012 |  | -0.028 | 0.05 | 0.95 | ok |
| SeqOneByOne:KK21stepwise | 200 | `~.` | rand | 0 |  |  | 0.05 | 0.95 | ok |
| SeqOneByOne:KK21stepwise | 1000 | `~.` | rand | 0 |  |  | 0.05 | 0.95 | ok |
| SeqOneByOne:KK21stepwise | 50 | `~.` | wald | 0.035 | 0.969 | -0.028 | 0.1 | 0.9 | ok |
| SeqOneByOne:KK21stepwise | 200 | `~.` | wald | 0.018 | 0.987 |  | 0.0625 | 0.938 | ok |
| SeqOneByOne:KK21stepwise | 1000 | `~.` | wald | 0.028 | 0.976 |  | 0.0525 | 0.948 | ok |
| SeqOneByOne:KK21stepwise | 50 | `~1` | rand | 0.012 |  | -0.028 | 0.05 | 0.95 | ok |
| SeqOneByOne:KK21stepwise | 200 | `~1` | rand | 0 |  |  | 0.05 | 0.95 | ok |
| SeqOneByOne:KK21stepwise | 1000 | `~1` | rand | 0 |  |  | 0.05 | 0.95 | ok |
| SeqOneByOne:KK21stepwise | 50 | `~1` | wald | 0.035 | 0.969 | -0.028 | 0.1 | 0.9 | ok |
| SeqOneByOne:KK21stepwise | 200 | `~1` | wald | 0.018 | 0.987 |  | 0.0625 | 0.938 | ok |
| SeqOneByOne:KK21stepwise | 1000 | `~1` | wald | 0.028 | 0.976 |  | 0.0525 | 0.948 | ok |
| SeqOneByOne:PocockSimon | 50 | `~.` | rand | 0.011 |  | 0.0052 | 0.05 | 0.95 | ok |
| SeqOneByOne:PocockSimon | 200 | `~.` | rand | 0 |  |  | 0.05 | 0.95 | ok |
| SeqOneByOne:PocockSimon | 1000 | `~.` | rand | 0 |  |  | 0.05 | 0.95 | ok |
| SeqOneByOne:PocockSimon | 50 | `~.` | wald | 0.046 | 0.963 | 0.0052 | 0.1 | 0.9 | ok |
| SeqOneByOne:PocockSimon | 200 | `~.` | wald | 0.053 | 0.95 |  | 0.0625 | 0.938 | ok |
| SeqOneByOne:PocockSimon | 1000 | `~.` | wald | 0.047 | 0.962 |  | 0.0525 | 0.948 | ok |
| SeqOneByOne:PocockSimon | 50 | `~1` | rand | 0.011 |  | 0.0052 | 0.05 | 0.95 | ok |
| SeqOneByOne:PocockSimon | 200 | `~1` | rand | 0 |  |  | 0.05 | 0.95 | ok |
| SeqOneByOne:PocockSimon | 1000 | `~1` | rand | 0 |  |  | 0.05 | 0.95 | ok |
| SeqOneByOne:PocockSimon | 50 | `~1` | wald | 0.046 | 0.963 | 0.0052 | 0.1 | 0.9 | ok |
| SeqOneByOne:PocockSimon | 200 | `~1` | wald | 0.053 | 0.95 |  | 0.0625 | 0.938 | ok |
| SeqOneByOne:PocockSimon | 1000 | `~1` | wald | 0.047 | 0.962 |  | 0.0525 | 0.948 | ok |
| SeqOneByOne:RandomBlockSize | 50 | `~.` | rand | 0.006 |  | 0.024 | 0.05 | 0.95 | ok |
| SeqOneByOne:RandomBlockSize | 200 | `~.` | rand | 0.001 |  | 0.032 | 0.05 | 0.95 | ok |
| SeqOneByOne:RandomBlockSize | 1000 | `~.` | rand | 0 |  |  | 0.05 | 0.95 | ok |
| SeqOneByOne:RandomBlockSize | 50 | `~.` | wald | 0.051 | 0.957 | 0.024 | 0.1 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize | 200 | `~.` | wald | 0.047 | 0.958 | 0.032 | 0.0625 | 0.938 | ok |
| SeqOneByOne:RandomBlockSize | 1000 | `~.` | wald | 0.046 | 0.958 |  | 0.0525 | 0.948 | ok |
| SeqOneByOne:RandomBlockSize | 50 | `~1` | rand | 0.006 |  | 0.024 | 0.05 | 0.95 | ok |
| SeqOneByOne:RandomBlockSize | 200 | `~1` | rand | 0.001 |  | 0.032 | 0.05 | 0.95 | ok |
| SeqOneByOne:RandomBlockSize | 1000 | `~1` | rand | 0 |  |  | 0.05 | 0.95 | ok |
| SeqOneByOne:RandomBlockSize | 50 | `~1` | wald | 0.051 | 0.957 | 0.024 | 0.1 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize | 200 | `~1` | wald | 0.047 | 0.958 | 0.032 | 0.0625 | 0.938 | ok |
| SeqOneByOne:RandomBlockSize | 1000 | `~1` | wald | 0.046 | 0.958 |  | 0.0525 | 0.948 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | `~.` | rand | 0.008 |  | -0.09 | 0.05 | 0.95 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | `~.` | rand | 0.003 |  | -0.055 | 0.05 | 0.95 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 1000 | `~.` | rand | 0 |  |  | 0.05 | 0.95 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | `~.` | wald | 0.038 | 0.966 | -0.09 | 0.1 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | `~.` | wald | 0.055 | 0.95 | -0.055 | 0.1 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 1000 | `~.` | wald | 0.058 | 0.95 |  | 0.0625 | 0.938 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | `~1` | rand | 0.008 |  | -0.09 | 0.05 | 0.95 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | `~1` | rand | 0.003 |  | -0.055 | 0.05 | 0.95 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 1000 | `~1` | rand | 0 |  |  | 0.05 | 0.95 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | `~1` | wald | 0.038 | 0.966 | -0.09 | 0.1 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | `~1` | wald | 0.055 | 0.95 | -0.055 | 0.1 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 1000 | `~1` | wald | 0.058 | 0.95 |  | 0.0625 | 0.938 | ok |
| SeqOneByOne:SPBR | 50 | `~.` | rand | 0.016 |  | -0.047 | 0.05 | 0.95 | ok |
| SeqOneByOne:SPBR | 200 | `~.` | rand | 0.003 |  | 0.055 | 0.05 | 0.95 | ok |
| SeqOneByOne:SPBR | 1000 | `~.` | rand | 0 |  |  | 0.05 | 0.95 | ok |
| SeqOneByOne:SPBR | 50 | `~.` | wald | 0.042 | 0.967 | -0.047 | 0.1 | 0.9 | ok |
| SeqOneByOne:SPBR | 200 | `~.` | wald | 0.031 | 0.974 | 0.055 | 0.0625 | 0.938 | ok |
| SeqOneByOne:SPBR | 1000 | `~.` | wald | 0.031 | 0.974 |  | 0.0525 | 0.948 | ok |
| SeqOneByOne:SPBR | 50 | `~1` | rand | 0.016 |  | -0.047 | 0.05 | 0.95 | ok |
| SeqOneByOne:SPBR | 200 | `~1` | rand | 0.003 |  | 0.055 | 0.05 | 0.95 | ok |
| SeqOneByOne:SPBR | 1000 | `~1` | rand | 0 |  |  | 0.05 | 0.95 | ok |
| SeqOneByOne:SPBR | 50 | `~1` | wald | 0.042 | 0.967 | -0.047 | 0.1 | 0.9 | ok |
| SeqOneByOne:SPBR | 200 | `~1` | wald | 0.031 | 0.974 | 0.055 | 0.0625 | 0.938 | ok |
| SeqOneByOne:SPBR | 1000 | `~1` | wald | 0.031 | 0.974 |  | 0.0525 | 0.948 | ok |
| SeqOneByOne:SPBR@0.2 | 50 | `~.` | rand | 0.003 |  | -0.14 | 0.05 | 0.95 | ok |
| SeqOneByOne:SPBR@0.2 | 200 | `~.` | rand | 0.009 |  | -0.074 | 0.05 | 0.95 | ok |
| SeqOneByOne:SPBR@0.2 | 1000 | `~.` | rand | 0 |  |  | 0.05 | 0.95 | ok |
| SeqOneByOne:SPBR@0.2 | 50 | `~.` | wald | 0.042 | 0.962 | -0.14 | 0.1 | 0.9 | ok |
| SeqOneByOne:SPBR@0.2 | 200 | `~.` | wald | 0.05 | 0.956 | -0.074 | 0.1 | 0.9 | ok |
| SeqOneByOne:SPBR@0.2 | 1000 | `~.` | wald | 0.046 | 0.961 |  | 0.0625 | 0.938 | ok |
| SeqOneByOne:SPBR@0.2 | 50 | `~1` | rand | 0.003 |  | -0.14 | 0.05 | 0.95 | ok |
| SeqOneByOne:SPBR@0.2 | 200 | `~1` | rand | 0.009 |  | -0.074 | 0.05 | 0.95 | ok |
| SeqOneByOne:SPBR@0.2 | 1000 | `~1` | rand | 0 |  |  | 0.05 | 0.95 | ok |
| SeqOneByOne:SPBR@0.2 | 50 | `~1` | wald | 0.042 | 0.962 | -0.14 | 0.1 | 0.9 | ok |
| SeqOneByOne:SPBR@0.2 | 200 | `~1` | wald | 0.05 | 0.956 | -0.074 | 0.1 | 0.9 | ok |
| SeqOneByOne:SPBR@0.2 | 1000 | `~1` | wald | 0.046 | 0.961 |  | 0.0625 | 0.938 | ok |
| SeqOneByOne:Urn | 50 | `~.` | rand | 0.008 |  | 0.07 | 0.05 | 0.95 | ok |
| SeqOneByOne:Urn | 200 | `~.` | rand | 0 |  |  | 0.05 | 0.95 | ok |
| SeqOneByOne:Urn | 1000 | `~.` | rand | 0 |  |  | 0.05 | 0.95 | ok |
| SeqOneByOne:Urn | 50 | `~.` | wald | 0.057 | 0.952 | 0.07 | 0.1 | 0.9 | ok |
| SeqOneByOne:Urn | 200 | `~.` | wald | 0.056 | 0.956 |  | 0.0625 | 0.938 | ok |
| SeqOneByOne:Urn | 1000 | `~.` | wald | 0.049 | 0.958 |  | 0.0525 | 0.948 | ok |
| SeqOneByOne:Urn | 50 | `~1` | rand | 0.008 |  | 0.07 | 0.05 | 0.95 | ok |
| SeqOneByOne:Urn | 200 | `~1` | rand | 0 |  |  | 0.05 | 0.95 | ok |
| SeqOneByOne:Urn | 1000 | `~1` | rand | 0 |  |  | 0.05 | 0.95 | ok |
| SeqOneByOne:Urn | 50 | `~1` | wald | 0.057 | 0.952 | 0.07 | 0.1 | 0.9 | ok |
| SeqOneByOne:Urn | 200 | `~1` | wald | 0.056 | 0.956 |  | 0.0625 | 0.938 | ok |
| SeqOneByOne:Urn | 1000 | `~1` | wald | 0.049 | 0.958 |  | 0.0525 | 0.948 | ok |

Power effects: 768 cells (332 failing coverage).

| design | n | effect | formula | procedure | power | coverage of the true estimand | coverage level | verdict |
|---|---|---|---|---|---|---|---|---|
| Fixed:Bernoulli | 50 | power20 | `~.` | rand | 0.038 |  | 0.95 | ok |
| Fixed:Bernoulli | 200 | power20 | `~.` | rand | 0.006 |  | 0.95 | ok |
| Fixed:Bernoulli | 50 | power50 | `~.` | rand | 0.148 |  | 0.95 | ok |
| Fixed:Bernoulli | 200 | power50 | `~.` | rand | 0.024 |  | 0.95 | ok |
| Fixed:Bernoulli | 50 | power80 | `~.` | rand | 0.32 |  | 0.95 | ok |
| Fixed:Bernoulli | 200 | power80 | `~.` | rand | 0.074 |  | 0.95 | ok |
| Fixed:Bernoulli | 50 | power20 | `~.` | wald | 0.142 | 0.874 | 0.9 | ok |
| Fixed:Bernoulli | 200 | power20 | `~.` | wald | 0.164 | 0.86 | 0.95 | **FAIL** |
| Fixed:Bernoulli | 50 | power50 | `~.` | wald | 0.338 | 0.702 | 0.9 | **FAIL** |
| Fixed:Bernoulli | 200 | power50 | `~.` | wald | 0.436 | 0.6 | 0.95 | **FAIL** |
| Fixed:Bernoulli | 50 | power80 | `~.` | wald | 0.592 | 0.468 | 0.9 | **FAIL** |
| Fixed:Bernoulli | 200 | power80 | `~.` | wald | 0.682 | 0.348 | 0.95 | **FAIL** |
| Fixed:Bernoulli | 50 | power20 | `~1` | rand | 0.038 |  | 0.95 | ok |
| Fixed:Bernoulli | 200 | power20 | `~1` | rand | 0.006 |  | 0.95 | ok |
| Fixed:Bernoulli | 50 | power50 | `~1` | rand | 0.148 |  | 0.95 | ok |
| Fixed:Bernoulli | 200 | power50 | `~1` | rand | 0.024 |  | 0.95 | ok |
| Fixed:Bernoulli | 50 | power80 | `~1` | rand | 0.32 |  | 0.95 | ok |
| Fixed:Bernoulli | 200 | power80 | `~1` | rand | 0.074 |  | 0.95 | ok |
| Fixed:Bernoulli | 50 | power20 | `~1` | wald | 0.142 | 0.874 | 0.9 | ok |
| Fixed:Bernoulli | 200 | power20 | `~1` | wald | 0.164 | 0.86 | 0.95 | **FAIL** |
| Fixed:Bernoulli | 50 | power50 | `~1` | wald | 0.338 | 0.702 | 0.9 | **FAIL** |
| Fixed:Bernoulli | 200 | power50 | `~1` | wald | 0.436 | 0.6 | 0.95 | **FAIL** |
| Fixed:Bernoulli | 50 | power80 | `~1` | wald | 0.592 | 0.468 | 0.9 | **FAIL** |
| Fixed:Bernoulli | 200 | power80 | `~1` | wald | 0.682 | 0.348 | 0.95 | **FAIL** |
| Fixed:Bernoulli@0.2 | 50 | power20 | `~.` | rand | 0.02 |  | 0.95 | ok |
| Fixed:Bernoulli@0.2 | 200 | power20 | `~.` | rand | 0.004 |  | 0.95 | ok |
| Fixed:Bernoulli@0.2 | 50 | power50 | `~.` | rand | 0.042 |  | 0.95 | ok |
| Fixed:Bernoulli@0.2 | 200 | power50 | `~.` | rand | 0.026 |  | 0.95 | ok |
| Fixed:Bernoulli@0.2 | 50 | power80 | `~.` | rand | 0.1 |  | 0.95 | ok |
| Fixed:Bernoulli@0.2 | 200 | power80 | `~.` | rand | 0.066 |  | 0.95 | ok |
| Fixed:Bernoulli@0.2 | 50 | power20 | `~.` | wald | 0.116 | 0.898 | 0.9 | ok |
| Fixed:Bernoulli@0.2 | 200 | power20 | `~.` | wald | 0.116 | 0.892 | 0.95 | **FAIL** |
| Fixed:Bernoulli@0.2 | 50 | power50 | `~.` | wald | 0.23 | 0.81 | 0.9 | **FAIL** |
| Fixed:Bernoulli@0.2 | 200 | power50 | `~.` | wald | 0.254 | 0.774 | 0.95 | **FAIL** |
| Fixed:Bernoulli@0.2 | 50 | power80 | `~.` | wald | 0.406 | 0.666 | 0.9 | **FAIL** |
| Fixed:Bernoulli@0.2 | 200 | power80 | `~.` | wald | 0.438 | 0.584 | 0.95 | **FAIL** |
| Fixed:Bernoulli@0.2 | 50 | power20 | `~1` | rand | 0.02 |  | 0.95 | ok |
| Fixed:Bernoulli@0.2 | 200 | power20 | `~1` | rand | 0.004 |  | 0.95 | ok |
| Fixed:Bernoulli@0.2 | 50 | power50 | `~1` | rand | 0.042 |  | 0.95 | ok |
| Fixed:Bernoulli@0.2 | 200 | power50 | `~1` | rand | 0.026 |  | 0.95 | ok |
| Fixed:Bernoulli@0.2 | 50 | power80 | `~1` | rand | 0.1 |  | 0.95 | ok |
| Fixed:Bernoulli@0.2 | 200 | power80 | `~1` | rand | 0.066 |  | 0.95 | ok |
| Fixed:Bernoulli@0.2 | 50 | power20 | `~1` | wald | 0.116 | 0.898 | 0.9 | ok |
| Fixed:Bernoulli@0.2 | 200 | power20 | `~1` | wald | 0.116 | 0.892 | 0.95 | **FAIL** |
| Fixed:Bernoulli@0.2 | 50 | power50 | `~1` | wald | 0.23 | 0.81 | 0.9 | **FAIL** |
| Fixed:Bernoulli@0.2 | 200 | power50 | `~1` | wald | 0.254 | 0.774 | 0.95 | **FAIL** |
| Fixed:Bernoulli@0.2 | 50 | power80 | `~1` | wald | 0.406 | 0.666 | 0.9 | **FAIL** |
| Fixed:Bernoulli@0.2 | 200 | power80 | `~1` | wald | 0.438 | 0.584 | 0.95 | **FAIL** |
| Fixed:BinaryMatch | 50 | power20 | `~.` | rand | 0.064 |  | 0.95 | ok |
| Fixed:BinaryMatch | 200 | power20 | `~.` | rand | 0 |  | 0.95 | ok |
| Fixed:BinaryMatch | 50 | power50 | `~.` | rand | 0.176 |  | 0.95 | ok |
| Fixed:BinaryMatch | 200 | power50 | `~.` | rand | 0.016 |  | 0.95 | ok |
| Fixed:BinaryMatch | 50 | power80 | `~.` | rand | 0.312 |  | 0.95 | ok |
| Fixed:BinaryMatch | 200 | power80 | `~.` | rand | 0.064 |  | 0.95 | ok |
| Fixed:BinaryMatch | 50 | power20 | `~.` | wald | 0.14 | 0.88 | 0.9 | ok |
| Fixed:BinaryMatch | 200 | power20 | `~.` | wald | 0.134 | 0.89 | 0.95 | **FAIL** |
| Fixed:BinaryMatch | 50 | power50 | `~.` | wald | 0.386 | 0.67 | 0.9 | **FAIL** |
| Fixed:BinaryMatch | 200 | power50 | `~.` | wald | 0.386 | 0.64 | 0.95 | **FAIL** |
| Fixed:BinaryMatch | 50 | power80 | `~.` | wald | 0.626 | 0.432 | 0.9 | **FAIL** |
| Fixed:BinaryMatch | 200 | power80 | `~.` | wald | 0.68 | 0.362 | 0.95 | **FAIL** |
| Fixed:BinaryMatch | 50 | power20 | `~1` | rand | 0.064 |  | 0.95 | ok |
| Fixed:BinaryMatch | 200 | power20 | `~1` | rand | 0 |  | 0.95 | ok |
| Fixed:BinaryMatch | 50 | power50 | `~1` | rand | 0.176 |  | 0.95 | ok |
| Fixed:BinaryMatch | 200 | power50 | `~1` | rand | 0.016 |  | 0.95 | ok |
| Fixed:BinaryMatch | 50 | power80 | `~1` | rand | 0.312 |  | 0.95 | ok |
| Fixed:BinaryMatch | 200 | power80 | `~1` | rand | 0.064 |  | 0.95 | ok |
| Fixed:BinaryMatch | 50 | power20 | `~1` | wald | 0.14 | 0.88 | 0.9 | ok |
| Fixed:BinaryMatch | 200 | power20 | `~1` | wald | 0.134 | 0.89 | 0.95 | **FAIL** |
| Fixed:BinaryMatch | 50 | power50 | `~1` | wald | 0.386 | 0.67 | 0.9 | **FAIL** |
| Fixed:BinaryMatch | 200 | power50 | `~1` | wald | 0.386 | 0.64 | 0.95 | **FAIL** |
| Fixed:BinaryMatch | 50 | power80 | `~1` | wald | 0.626 | 0.432 | 0.9 | **FAIL** |
| Fixed:BinaryMatch | 200 | power80 | `~1` | wald | 0.68 | 0.362 | 0.95 | **FAIL** |
| Fixed:Blocking | 50 | power20 | `~.` | rand | 0.052 |  | 0.95 | ok |
| Fixed:Blocking | 200 | power20 | `~.` | rand | 0.004 |  | 0.95 | ok |
| Fixed:Blocking | 50 | power50 | `~.` | rand | 0.17 |  | 0.95 | ok |
| Fixed:Blocking | 200 | power50 | `~.` | rand | 0.016 |  | 0.95 | ok |
| Fixed:Blocking | 50 | power80 | `~.` | rand | 0.356 |  | 0.95 | ok |
| Fixed:Blocking | 200 | power80 | `~.` | rand | 0.046 |  | 0.95 | ok |
| Fixed:Blocking | 50 | power20 | `~.` | wald | 0.132 | 0.892 | 0.9 | ok |
| Fixed:Blocking | 200 | power20 | `~.` | wald | 0.144 | 0.874 | 0.95 | **FAIL** |
| Fixed:Blocking | 50 | power50 | `~.` | wald | 0.35 | 0.7 | 0.9 | **FAIL** |
| Fixed:Blocking | 200 | power50 | `~.` | wald | 0.392 | 0.638 | 0.95 | **FAIL** |
| Fixed:Blocking | 50 | power80 | `~.` | wald | 0.618 | 0.444 | 0.9 | **FAIL** |
| Fixed:Blocking | 200 | power80 | `~.` | wald | 0.664 | 0.382 | 0.95 | **FAIL** |
| Fixed:Blocking | 50 | power20 | `~1` | rand | 0.052 |  | 0.95 | ok |
| Fixed:Blocking | 200 | power20 | `~1` | rand | 0.004 |  | 0.95 | ok |
| Fixed:Blocking | 50 | power50 | `~1` | rand | 0.17 |  | 0.95 | ok |
| Fixed:Blocking | 200 | power50 | `~1` | rand | 0.016 |  | 0.95 | ok |
| Fixed:Blocking | 50 | power80 | `~1` | rand | 0.356 |  | 0.95 | ok |
| Fixed:Blocking | 200 | power80 | `~1` | rand | 0.046 |  | 0.95 | ok |
| Fixed:Blocking | 50 | power20 | `~1` | wald | 0.132 | 0.892 | 0.9 | ok |
| Fixed:Blocking | 200 | power20 | `~1` | wald | 0.144 | 0.874 | 0.95 | **FAIL** |
| Fixed:Blocking | 50 | power50 | `~1` | wald | 0.35 | 0.7 | 0.9 | **FAIL** |
| Fixed:Blocking | 200 | power50 | `~1` | wald | 0.392 | 0.638 | 0.95 | **FAIL** |
| Fixed:Blocking | 50 | power80 | `~1` | wald | 0.618 | 0.444 | 0.9 | **FAIL** |
| Fixed:Blocking | 200 | power80 | `~1` | wald | 0.664 | 0.382 | 0.95 | **FAIL** |
| Fixed:Blocking@0.2 | 50 | power20 | `~.` | rand | 0.008 |  | 0.95 | ok |
| Fixed:Blocking@0.2 | 200 | power20 | `~.` | rand | 0.006 |  | 0.95 | ok |
| Fixed:Blocking@0.2 | 50 | power50 | `~.` | rand | 0.04 |  | 0.95 | ok |
| Fixed:Blocking@0.2 | 200 | power50 | `~.` | rand | 0.018 |  | 0.95 | ok |
| Fixed:Blocking@0.2 | 50 | power80 | `~.` | rand | 0.098 |  | 0.95 | ok |
| Fixed:Blocking@0.2 | 200 | power80 | `~.` | rand | 0.064 |  | 0.95 | ok |
| Fixed:Blocking@0.2 | 50 | power20 | `~.` | wald | 0.09 | 0.916 | 0.9 | ok |
| Fixed:Blocking@0.2 | 200 | power20 | `~.` | wald | 0.098 | 0.91 | 0.95 | **FAIL** |
| Fixed:Blocking@0.2 | 50 | power50 | `~.` | wald | 0.208 | 0.816 | 0.9 | **FAIL** |
| Fixed:Blocking@0.2 | 200 | power50 | `~.` | wald | 0.246 | 0.768 | 0.95 | **FAIL** |
| Fixed:Blocking@0.2 | 50 | power80 | `~.` | wald | 0.374 | 0.666 | 0.9 | **FAIL** |
| Fixed:Blocking@0.2 | 200 | power80 | `~.` | wald | 0.466 | 0.564 | 0.95 | **FAIL** |
| Fixed:Blocking@0.2 | 50 | power20 | `~1` | rand | 0.008 |  | 0.95 | ok |
| Fixed:Blocking@0.2 | 200 | power20 | `~1` | rand | 0.006 |  | 0.95 | ok |
| Fixed:Blocking@0.2 | 50 | power50 | `~1` | rand | 0.04 |  | 0.95 | ok |
| Fixed:Blocking@0.2 | 200 | power50 | `~1` | rand | 0.018 |  | 0.95 | ok |
| Fixed:Blocking@0.2 | 50 | power80 | `~1` | rand | 0.098 |  | 0.95 | ok |
| Fixed:Blocking@0.2 | 200 | power80 | `~1` | rand | 0.064 |  | 0.95 | ok |
| Fixed:Blocking@0.2 | 50 | power20 | `~1` | wald | 0.09 | 0.916 | 0.9 | ok |
| Fixed:Blocking@0.2 | 200 | power20 | `~1` | wald | 0.098 | 0.91 | 0.95 | **FAIL** |
| Fixed:Blocking@0.2 | 50 | power50 | `~1` | wald | 0.208 | 0.816 | 0.9 | **FAIL** |
| Fixed:Blocking@0.2 | 200 | power50 | `~1` | wald | 0.246 | 0.768 | 0.95 | **FAIL** |
| Fixed:Blocking@0.2 | 50 | power80 | `~1` | wald | 0.374 | 0.666 | 0.9 | **FAIL** |
| Fixed:Blocking@0.2 | 200 | power80 | `~1` | wald | 0.466 | 0.564 | 0.95 | **FAIL** |
| Fixed:Greedy | 50 | power20 | `~.` | rand | 0.066 |  | 0.95 | ok |
| Fixed:Greedy | 200 | power20 | `~.` | rand | 0 |  | 0.95 | ok |
| Fixed:Greedy | 50 | power50 | `~.` | rand | 0.216 |  | 0.95 | ok |
| Fixed:Greedy | 200 | power50 | `~.` | rand | 0.01 |  | 0.95 | ok |
| Fixed:Greedy | 50 | power80 | `~.` | rand | 0.39 |  | 0.95 | ok |
| Fixed:Greedy | 200 | power80 | `~.` | rand | 0.026 |  | 0.95 | ok |
| Fixed:Greedy | 50 | power20 | `~.` | wald | 0.136 | 0.89 | 0.9 | ok |
| Fixed:Greedy | 200 | power20 | `~.` | wald | 0.106 | 0.91 | 0.95 | **FAIL** |
| Fixed:Greedy | 50 | power50 | `~.` | wald | 0.348 | 0.688 | 0.9 | **FAIL** |
| Fixed:Greedy | 200 | power50 | `~.` | wald | 0.356 | 0.674 | 0.95 | **FAIL** |
| Fixed:Greedy | 50 | power80 | `~.` | wald | 0.608 | 0.45 | 0.9 | **FAIL** |
| Fixed:Greedy | 200 | power80 | `~.` | wald | 0.642 | 0.402 | 0.95 | **FAIL** |
| Fixed:Greedy | 50 | power20 | `~1` | rand | 0.066 |  | 0.95 | ok |
| Fixed:Greedy | 200 | power20 | `~1` | rand | 0 |  | 0.95 | ok |
| Fixed:Greedy | 50 | power50 | `~1` | rand | 0.216 |  | 0.95 | ok |
| Fixed:Greedy | 200 | power50 | `~1` | rand | 0.01 |  | 0.95 | ok |
| Fixed:Greedy | 50 | power80 | `~1` | rand | 0.39 |  | 0.95 | ok |
| Fixed:Greedy | 200 | power80 | `~1` | rand | 0.026 |  | 0.95 | ok |
| Fixed:Greedy | 50 | power20 | `~1` | wald | 0.136 | 0.89 | 0.9 | ok |
| Fixed:Greedy | 200 | power20 | `~1` | wald | 0.106 | 0.91 | 0.95 | **FAIL** |
| Fixed:Greedy | 50 | power50 | `~1` | wald | 0.348 | 0.688 | 0.9 | **FAIL** |
| Fixed:Greedy | 200 | power50 | `~1` | wald | 0.356 | 0.674 | 0.95 | **FAIL** |
| Fixed:Greedy | 50 | power80 | `~1` | wald | 0.608 | 0.45 | 0.9 | **FAIL** |
| Fixed:Greedy | 200 | power80 | `~1` | wald | 0.642 | 0.402 | 0.95 | **FAIL** |
| Fixed:Greedy@0.2 | 50 | power20 | `~.` | rand | 0.026 |  | 0.95 | ok |
| Fixed:Greedy@0.2 | 200 | power20 | `~.` | rand | 0.002 |  | 0.95 | ok |
| Fixed:Greedy@0.2 | 50 | power50 | `~.` | rand | 0.072 |  | 0.95 | ok |
| Fixed:Greedy@0.2 | 200 | power50 | `~.` | rand | 0.02 |  | 0.95 | ok |
| Fixed:Greedy@0.2 | 50 | power80 | `~.` | rand | 0.154 |  | 0.95 | ok |
| Fixed:Greedy@0.2 | 200 | power80 | `~.` | rand | 0.06 |  | 0.95 | ok |
| Fixed:Greedy@0.2 | 50 | power20 | `~.` | wald | 0.074 | 0.94 | 0.9 | ok |
| Fixed:Greedy@0.2 | 200 | power20 | `~.` | wald | 0.092 | 0.914 | 0.9 | ok |
| Fixed:Greedy@0.2 | 50 | power50 | `~.` | wald | 0.196 | 0.826 | 0.9 | **FAIL** |
| Fixed:Greedy@0.2 | 200 | power50 | `~.` | wald | 0.228 | 0.792 | 0.95 | **FAIL** |
| Fixed:Greedy@0.2 | 50 | power80 | `~.` | wald | 0.376 | 0.666 | 0.9 | **FAIL** |
| Fixed:Greedy@0.2 | 200 | power80 | `~.` | wald | 0.47 | 0.558 | 0.95 | **FAIL** |
| Fixed:Greedy@0.2 | 50 | power20 | `~1` | rand | 0.026 |  | 0.95 | ok |
| Fixed:Greedy@0.2 | 200 | power20 | `~1` | rand | 0.002 |  | 0.95 | ok |
| Fixed:Greedy@0.2 | 50 | power50 | `~1` | rand | 0.072 |  | 0.95 | ok |
| Fixed:Greedy@0.2 | 200 | power50 | `~1` | rand | 0.02 |  | 0.95 | ok |
| Fixed:Greedy@0.2 | 50 | power80 | `~1` | rand | 0.154 |  | 0.95 | ok |
| Fixed:Greedy@0.2 | 200 | power80 | `~1` | rand | 0.06 |  | 0.95 | ok |
| Fixed:Greedy@0.2 | 50 | power20 | `~1` | wald | 0.074 | 0.94 | 0.9 | ok |
| Fixed:Greedy@0.2 | 200 | power20 | `~1` | wald | 0.092 | 0.914 | 0.9 | ok |
| Fixed:Greedy@0.2 | 50 | power50 | `~1` | wald | 0.196 | 0.826 | 0.9 | **FAIL** |
| Fixed:Greedy@0.2 | 200 | power50 | `~1` | wald | 0.228 | 0.792 | 0.95 | **FAIL** |
| Fixed:Greedy@0.2 | 50 | power80 | `~1` | wald | 0.376 | 0.666 | 0.9 | **FAIL** |
| Fixed:Greedy@0.2 | 200 | power80 | `~1` | wald | 0.47 | 0.558 | 0.95 | **FAIL** |
| Fixed:GreedyDOptimal | 50 | power20 | `~.` | rand | 0.066 |  | 0.95 | ok |
| Fixed:GreedyDOptimal | 200 | power20 | `~.` | rand | 0 |  | 0.95 | ok |
| Fixed:GreedyDOptimal | 50 | power50 | `~.` | rand | 0.216 |  | 0.95 | ok |
| Fixed:GreedyDOptimal | 200 | power50 | `~.` | rand | 0.01 |  | 0.95 | ok |
| Fixed:GreedyDOptimal | 50 | power80 | `~.` | rand | 0.39 |  | 0.95 | ok |
| Fixed:GreedyDOptimal | 200 | power80 | `~.` | rand | 0.026 |  | 0.95 | ok |
| Fixed:GreedyDOptimal | 50 | power20 | `~.` | wald | 0.136 | 0.89 | 0.9 | ok |
| Fixed:GreedyDOptimal | 200 | power20 | `~.` | wald | 0.106 | 0.91 | 0.95 | **FAIL** |
| Fixed:GreedyDOptimal | 50 | power50 | `~.` | wald | 0.348 | 0.688 | 0.9 | **FAIL** |
| Fixed:GreedyDOptimal | 200 | power50 | `~.` | wald | 0.356 | 0.674 | 0.95 | **FAIL** |
| Fixed:GreedyDOptimal | 50 | power80 | `~.` | wald | 0.608 | 0.45 | 0.9 | **FAIL** |
| Fixed:GreedyDOptimal | 200 | power80 | `~.` | wald | 0.642 | 0.402 | 0.95 | **FAIL** |
| Fixed:GreedyDOptimal | 50 | power20 | `~1` | rand | 0.066 |  | 0.95 | ok |
| Fixed:GreedyDOptimal | 200 | power20 | `~1` | rand | 0 |  | 0.95 | ok |
| Fixed:GreedyDOptimal | 50 | power50 | `~1` | rand | 0.216 |  | 0.95 | ok |
| Fixed:GreedyDOptimal | 200 | power50 | `~1` | rand | 0.01 |  | 0.95 | ok |
| Fixed:GreedyDOptimal | 50 | power80 | `~1` | rand | 0.39 |  | 0.95 | ok |
| Fixed:GreedyDOptimal | 200 | power80 | `~1` | rand | 0.026 |  | 0.95 | ok |
| Fixed:GreedyDOptimal | 50 | power20 | `~1` | wald | 0.136 | 0.89 | 0.9 | ok |
| Fixed:GreedyDOptimal | 200 | power20 | `~1` | wald | 0.106 | 0.91 | 0.95 | **FAIL** |
| Fixed:GreedyDOptimal | 50 | power50 | `~1` | wald | 0.348 | 0.688 | 0.9 | **FAIL** |
| Fixed:GreedyDOptimal | 200 | power50 | `~1` | wald | 0.356 | 0.674 | 0.95 | **FAIL** |
| Fixed:GreedyDOptimal | 50 | power80 | `~1` | wald | 0.608 | 0.45 | 0.9 | **FAIL** |
| Fixed:GreedyDOptimal | 200 | power80 | `~1` | wald | 0.642 | 0.402 | 0.95 | **FAIL** |
| Fixed:GreedyDOptimal@0.2 | 50 | power20 | `~.` | rand | 0.026 |  | 0.95 | ok |
| Fixed:GreedyDOptimal@0.2 | 200 | power20 | `~.` | rand | 0.002 |  | 0.95 | ok |
| Fixed:GreedyDOptimal@0.2 | 50 | power50 | `~.` | rand | 0.072 |  | 0.95 | ok |
| Fixed:GreedyDOptimal@0.2 | 200 | power50 | `~.` | rand | 0.02 |  | 0.95 | ok |
| Fixed:GreedyDOptimal@0.2 | 50 | power80 | `~.` | rand | 0.154 |  | 0.95 | ok |
| Fixed:GreedyDOptimal@0.2 | 200 | power80 | `~.` | rand | 0.06 |  | 0.95 | ok |
| Fixed:GreedyDOptimal@0.2 | 50 | power20 | `~.` | wald | 0.074 | 0.94 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 200 | power20 | `~.` | wald | 0.092 | 0.914 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 50 | power50 | `~.` | wald | 0.196 | 0.826 | 0.9 | **FAIL** |
| Fixed:GreedyDOptimal@0.2 | 200 | power50 | `~.` | wald | 0.228 | 0.792 | 0.95 | **FAIL** |
| Fixed:GreedyDOptimal@0.2 | 50 | power80 | `~.` | wald | 0.376 | 0.666 | 0.9 | **FAIL** |
| Fixed:GreedyDOptimal@0.2 | 200 | power80 | `~.` | wald | 0.47 | 0.558 | 0.95 | **FAIL** |
| Fixed:GreedyDOptimal@0.2 | 50 | power20 | `~1` | rand | 0.026 |  | 0.95 | ok |
| Fixed:GreedyDOptimal@0.2 | 200 | power20 | `~1` | rand | 0.002 |  | 0.95 | ok |
| Fixed:GreedyDOptimal@0.2 | 50 | power50 | `~1` | rand | 0.072 |  | 0.95 | ok |
| Fixed:GreedyDOptimal@0.2 | 200 | power50 | `~1` | rand | 0.02 |  | 0.95 | ok |
| Fixed:GreedyDOptimal@0.2 | 50 | power80 | `~1` | rand | 0.154 |  | 0.95 | ok |
| Fixed:GreedyDOptimal@0.2 | 200 | power80 | `~1` | rand | 0.06 |  | 0.95 | ok |
| Fixed:GreedyDOptimal@0.2 | 50 | power20 | `~1` | wald | 0.074 | 0.94 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 200 | power20 | `~1` | wald | 0.092 | 0.914 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 50 | power50 | `~1` | wald | 0.196 | 0.826 | 0.9 | **FAIL** |
| Fixed:GreedyDOptimal@0.2 | 200 | power50 | `~1` | wald | 0.228 | 0.792 | 0.95 | **FAIL** |
| Fixed:GreedyDOptimal@0.2 | 50 | power80 | `~1` | wald | 0.376 | 0.666 | 0.9 | **FAIL** |
| Fixed:GreedyDOptimal@0.2 | 200 | power80 | `~1` | wald | 0.47 | 0.558 | 0.95 | **FAIL** |
| Fixed:iBCRD | 50 | power20 | `~.` | rand | 0.056 |  | 0.95 | ok |
| Fixed:iBCRD | 200 | power20 | `~.` | rand | 0.004 |  | 0.95 | ok |
| Fixed:iBCRD | 50 | power50 | `~.` | rand | 0.17 |  | 0.95 | ok |
| Fixed:iBCRD | 200 | power50 | `~.` | rand | 0.016 |  | 0.95 | ok |
| Fixed:iBCRD | 50 | power80 | `~.` | rand | 0.332 |  | 0.95 | ok |
| Fixed:iBCRD | 200 | power80 | `~.` | rand | 0.064 |  | 0.95 | ok |
| Fixed:iBCRD | 50 | power20 | `~.` | wald | 0.164 | 0.852 | 0.9 | **FAIL** |
| Fixed:iBCRD | 200 | power20 | `~.` | wald | 0.144 | 0.878 | 0.95 | **FAIL** |
| Fixed:iBCRD | 50 | power50 | `~.` | wald | 0.358 | 0.684 | 0.9 | **FAIL** |
| Fixed:iBCRD | 200 | power50 | `~.` | wald | 0.416 | 0.634 | 0.95 | **FAIL** |
| Fixed:iBCRD | 50 | power80 | `~.` | wald | 0.616 | 0.452 | 0.9 | **FAIL** |
| Fixed:iBCRD | 200 | power80 | `~.` | wald | 0.68 | 0.358 | 0.95 | **FAIL** |
| Fixed:iBCRD | 50 | power20 | `~1` | rand | 0.056 |  | 0.95 | ok |
| Fixed:iBCRD | 200 | power20 | `~1` | rand | 0.004 |  | 0.95 | ok |
| Fixed:iBCRD | 50 | power50 | `~1` | rand | 0.17 |  | 0.95 | ok |
| Fixed:iBCRD | 200 | power50 | `~1` | rand | 0.016 |  | 0.95 | ok |
| Fixed:iBCRD | 50 | power80 | `~1` | rand | 0.332 |  | 0.95 | ok |
| Fixed:iBCRD | 200 | power80 | `~1` | rand | 0.064 |  | 0.95 | ok |
| Fixed:iBCRD | 50 | power20 | `~1` | wald | 0.164 | 0.852 | 0.9 | **FAIL** |
| Fixed:iBCRD | 200 | power20 | `~1` | wald | 0.144 | 0.878 | 0.95 | **FAIL** |
| Fixed:iBCRD | 50 | power50 | `~1` | wald | 0.358 | 0.684 | 0.9 | **FAIL** |
| Fixed:iBCRD | 200 | power50 | `~1` | wald | 0.416 | 0.634 | 0.95 | **FAIL** |
| Fixed:iBCRD | 50 | power80 | `~1` | wald | 0.616 | 0.452 | 0.9 | **FAIL** |
| Fixed:iBCRD | 200 | power80 | `~1` | wald | 0.68 | 0.358 | 0.95 | **FAIL** |
| Fixed:iBCRD@0.2 | 50 | power20 | `~.` | rand | 0.022 |  | 0.95 | ok |
| Fixed:iBCRD@0.2 | 200 | power20 | `~.` | rand | 0 |  | 0.95 | ok |
| Fixed:iBCRD@0.2 | 50 | power50 | `~.` | rand | 0.052 |  | 0.95 | ok |
| Fixed:iBCRD@0.2 | 200 | power50 | `~.` | rand | 0.02 |  | 0.95 | ok |
| Fixed:iBCRD@0.2 | 50 | power80 | `~.` | rand | 0.122 |  | 0.95 | ok |
| Fixed:iBCRD@0.2 | 200 | power80 | `~.` | rand | 0.062 |  | 0.95 | ok |
| Fixed:iBCRD@0.2 | 50 | power20 | `~.` | wald | 0.098 | 0.924 | 0.9 | ok |
| Fixed:iBCRD@0.2 | 200 | power20 | `~.` | wald | 0.122 | 0.89 | 0.95 | **FAIL** |
| Fixed:iBCRD@0.2 | 50 | power50 | `~.` | wald | 0.206 | 0.822 | 0.9 | **FAIL** |
| Fixed:iBCRD@0.2 | 200 | power50 | `~.` | wald | 0.258 | 0.754 | 0.95 | **FAIL** |
| Fixed:iBCRD@0.2 | 50 | power80 | `~.` | wald | 0.4 | 0.656 | 0.9 | **FAIL** |
| Fixed:iBCRD@0.2 | 200 | power80 | `~.` | wald | 0.438 | 0.58 | 0.95 | **FAIL** |
| Fixed:iBCRD@0.2 | 50 | power20 | `~1` | rand | 0.022 |  | 0.95 | ok |
| Fixed:iBCRD@0.2 | 200 | power20 | `~1` | rand | 0 |  | 0.95 | ok |
| Fixed:iBCRD@0.2 | 50 | power50 | `~1` | rand | 0.052 |  | 0.95 | ok |
| Fixed:iBCRD@0.2 | 200 | power50 | `~1` | rand | 0.02 |  | 0.95 | ok |
| Fixed:iBCRD@0.2 | 50 | power80 | `~1` | rand | 0.122 |  | 0.95 | ok |
| Fixed:iBCRD@0.2 | 200 | power80 | `~1` | rand | 0.062 |  | 0.95 | ok |
| Fixed:iBCRD@0.2 | 50 | power20 | `~1` | wald | 0.098 | 0.924 | 0.9 | ok |
| Fixed:iBCRD@0.2 | 200 | power20 | `~1` | wald | 0.122 | 0.89 | 0.95 | **FAIL** |
| Fixed:iBCRD@0.2 | 50 | power50 | `~1` | wald | 0.206 | 0.822 | 0.9 | **FAIL** |
| Fixed:iBCRD@0.2 | 200 | power50 | `~1` | wald | 0.258 | 0.754 | 0.95 | **FAIL** |
| Fixed:iBCRD@0.2 | 50 | power80 | `~1` | wald | 0.4 | 0.656 | 0.9 | **FAIL** |
| Fixed:iBCRD@0.2 | 200 | power80 | `~1` | wald | 0.438 | 0.58 | 0.95 | **FAIL** |
| Fixed:MatchingGreedyPairSwitching | 50 | power20 | `~.` | rand | 0.064 |  | 0.95 | ok |
| Fixed:MatchingGreedyPairSwitching | 200 | power20 | `~.` | rand | 0.004 |  | 0.95 | ok |
| Fixed:MatchingGreedyPairSwitching | 50 | power50 | `~.` | rand | 0.172 |  | 0.95 | ok |
| Fixed:MatchingGreedyPairSwitching | 200 | power50 | `~.` | rand | 0.014 |  | 0.95 | ok |
| Fixed:MatchingGreedyPairSwitching | 50 | power80 | `~.` | rand | 0.344 |  | 0.95 | ok |
| Fixed:MatchingGreedyPairSwitching | 200 | power80 | `~.` | rand | 0.04 |  | 0.95 | ok |
| Fixed:MatchingGreedyPairSwitching | 50 | power20 | `~.` | wald | 0.164 | 0.864 | 0.9 | ok |
| Fixed:MatchingGreedyPairSwitching | 200 | power20 | `~.` | wald | 0.13 | 0.894 | 0.95 | **FAIL** |
| Fixed:MatchingGreedyPairSwitching | 50 | power50 | `~.` | wald | 0.366 | 0.684 | 0.9 | **FAIL** |
| Fixed:MatchingGreedyPairSwitching | 200 | power50 | `~.` | wald | 0.388 | 0.646 | 0.95 | **FAIL** |
| Fixed:MatchingGreedyPairSwitching | 50 | power80 | `~.` | wald | 0.626 | 0.442 | 0.9 | **FAIL** |
| Fixed:MatchingGreedyPairSwitching | 200 | power80 | `~.` | wald | 0.698 | 0.35 | 0.95 | **FAIL** |
| Fixed:MatchingGreedyPairSwitching | 50 | power20 | `~1` | rand | 0.064 |  | 0.95 | ok |
| Fixed:MatchingGreedyPairSwitching | 200 | power20 | `~1` | rand | 0.004 |  | 0.95 | ok |
| Fixed:MatchingGreedyPairSwitching | 50 | power50 | `~1` | rand | 0.172 |  | 0.95 | ok |
| Fixed:MatchingGreedyPairSwitching | 200 | power50 | `~1` | rand | 0.014 |  | 0.95 | ok |
| Fixed:MatchingGreedyPairSwitching | 50 | power80 | `~1` | rand | 0.344 |  | 0.95 | ok |
| Fixed:MatchingGreedyPairSwitching | 200 | power80 | `~1` | rand | 0.04 |  | 0.95 | ok |
| Fixed:MatchingGreedyPairSwitching | 50 | power20 | `~1` | wald | 0.164 | 0.864 | 0.9 | ok |
| Fixed:MatchingGreedyPairSwitching | 200 | power20 | `~1` | wald | 0.13 | 0.894 | 0.95 | **FAIL** |
| Fixed:MatchingGreedyPairSwitching | 50 | power50 | `~1` | wald | 0.366 | 0.684 | 0.9 | **FAIL** |
| Fixed:MatchingGreedyPairSwitching | 200 | power50 | `~1` | wald | 0.388 | 0.646 | 0.95 | **FAIL** |
| Fixed:MatchingGreedyPairSwitching | 50 | power80 | `~1` | wald | 0.626 | 0.442 | 0.9 | **FAIL** |
| Fixed:MatchingGreedyPairSwitching | 200 | power80 | `~1` | wald | 0.698 | 0.35 | 0.95 | **FAIL** |
| Fixed:Optimal | 50 | power20 | `~.` | wald | 0.124 | 0.906 | 0.9 | ok |
| Fixed:Optimal | 200 | power20 | `~.` | wald | 0.11 | 0.904 | 0.95 | **FAIL** |
| Fixed:Optimal | 50 | power50 | `~.` | wald | 0.318 | 0.72 | 0.9 | **FAIL** |
| Fixed:Optimal | 200 | power50 | `~.` | wald | 0.382 | 0.646 | 0.95 | **FAIL** |
| Fixed:Optimal | 50 | power80 | `~.` | wald | 0.608 | 0.472 | 0.9 | **FAIL** |
| Fixed:Optimal | 200 | power80 | `~.` | wald | 0.668 | 0.372 | 0.95 | **FAIL** |
| Fixed:Optimal | 50 | power20 | `~1` | wald | 0.124 | 0.906 | 0.9 | ok |
| Fixed:Optimal | 200 | power20 | `~1` | wald | 0.11 | 0.904 | 0.95 | **FAIL** |
| Fixed:Optimal | 50 | power50 | `~1` | wald | 0.318 | 0.72 | 0.9 | **FAIL** |
| Fixed:Optimal | 200 | power50 | `~1` | wald | 0.382 | 0.646 | 0.95 | **FAIL** |
| Fixed:Optimal | 50 | power80 | `~1` | wald | 0.608 | 0.472 | 0.9 | **FAIL** |
| Fixed:Optimal | 200 | power80 | `~1` | wald | 0.668 | 0.372 | 0.95 | **FAIL** |
| Fixed:Optimal@0.2 | 50 | power20 | `~.` | wald | 0.088 | 0.926 | 0.9 | ok |
| Fixed:Optimal@0.2 | 200 | power20 | `~.` | wald | 0.112 | 0.894 | 0.95 | **FAIL** |
| Fixed:Optimal@0.2 | 50 | power50 | `~.` | wald | 0.218 | 0.81 | 0.9 | **FAIL** |
| Fixed:Optimal@0.2 | 200 | power50 | `~.` | wald | 0.278 | 0.738 | 0.95 | **FAIL** |
| Fixed:Optimal@0.2 | 50 | power80 | `~.` | wald | 0.384 | 0.672 | 0.9 | **FAIL** |
| Fixed:Optimal@0.2 | 200 | power80 | `~.` | wald | 0.492 | 0.532 | 0.95 | **FAIL** |
| Fixed:Optimal@0.2 | 50 | power20 | `~1` | wald | 0.088 | 0.926 | 0.9 | ok |
| Fixed:Optimal@0.2 | 200 | power20 | `~1` | wald | 0.112 | 0.894 | 0.95 | **FAIL** |
| Fixed:Optimal@0.2 | 50 | power50 | `~1` | wald | 0.218 | 0.81 | 0.9 | **FAIL** |
| Fixed:Optimal@0.2 | 200 | power50 | `~1` | wald | 0.278 | 0.738 | 0.95 | **FAIL** |
| Fixed:Optimal@0.2 | 50 | power80 | `~1` | wald | 0.384 | 0.672 | 0.9 | **FAIL** |
| Fixed:Optimal@0.2 | 200 | power80 | `~1` | wald | 0.492 | 0.532 | 0.95 | **FAIL** |
| Fixed:OptimalBlocks | 50 | power20 | `~.` | rand | 0.072 |  | 0.95 | ok |
| Fixed:OptimalBlocks | 200 | power20 | `~.` | rand | 0.002 |  | 0.95 | ok |
| Fixed:OptimalBlocks | 50 | power50 | `~.` | rand | 0.2 |  | 0.95 | ok |
| Fixed:OptimalBlocks | 200 | power50 | `~.` | rand | 0.018 |  | 0.95 | ok |
| Fixed:OptimalBlocks | 50 | power80 | `~.` | rand | 0.424 |  | 0.95 | ok |
| Fixed:OptimalBlocks | 200 | power80 | `~.` | rand | 0.056 |  | 0.95 | ok |
| Fixed:OptimalBlocks | 50 | power20 | `~.` | wald | 0.156 | 0.864 | 0.9 | ok |
| Fixed:OptimalBlocks | 200 | power20 | `~.` | wald | 0.164 | 0.872 | 0.95 | **FAIL** |
| Fixed:OptimalBlocks | 50 | power50 | `~.` | wald | 0.384 | 0.662 | 0.9 | **FAIL** |
| Fixed:OptimalBlocks | 200 | power50 | `~.` | wald | 0.412 | 0.636 | 0.95 | **FAIL** |
| Fixed:OptimalBlocks | 50 | power80 | `~.` | wald | 0.638 | 0.43 | 0.9 | **FAIL** |
| Fixed:OptimalBlocks | 200 | power80 | `~.` | wald | 0.694 | 0.332 | 0.95 | **FAIL** |
| Fixed:OptimalBlocks | 50 | power20 | `~1` | rand | 0.072 |  | 0.95 | ok |
| Fixed:OptimalBlocks | 200 | power20 | `~1` | rand | 0.002 |  | 0.95 | ok |
| Fixed:OptimalBlocks | 50 | power50 | `~1` | rand | 0.2 |  | 0.95 | ok |
| Fixed:OptimalBlocks | 200 | power50 | `~1` | rand | 0.018 |  | 0.95 | ok |
| Fixed:OptimalBlocks | 50 | power80 | `~1` | rand | 0.424 |  | 0.95 | ok |
| Fixed:OptimalBlocks | 200 | power80 | `~1` | rand | 0.056 |  | 0.95 | ok |
| Fixed:OptimalBlocks | 50 | power20 | `~1` | wald | 0.156 | 0.864 | 0.9 | ok |
| Fixed:OptimalBlocks | 200 | power20 | `~1` | wald | 0.164 | 0.872 | 0.95 | **FAIL** |
| Fixed:OptimalBlocks | 50 | power50 | `~1` | wald | 0.384 | 0.662 | 0.9 | **FAIL** |
| Fixed:OptimalBlocks | 200 | power50 | `~1` | wald | 0.412 | 0.636 | 0.95 | **FAIL** |
| Fixed:OptimalBlocks | 50 | power80 | `~1` | wald | 0.638 | 0.43 | 0.9 | **FAIL** |
| Fixed:OptimalBlocks | 200 | power80 | `~1` | wald | 0.694 | 0.332 | 0.95 | **FAIL** |
| Fixed:OptimalBlocks@0.2 | 50 | power20 | `~.` | rand | 0.026 |  | 0.95 | ok |
| Fixed:OptimalBlocks@0.2 | 200 | power20 | `~.` | rand | 0.006 |  | 0.95 | ok |
| Fixed:OptimalBlocks@0.2 | 50 | power50 | `~.` | rand | 0.07 |  | 0.95 | ok |
| Fixed:OptimalBlocks@0.2 | 200 | power50 | `~.` | rand | 0.03 |  | 0.95 | ok |
| Fixed:OptimalBlocks@0.2 | 50 | power80 | `~.` | rand | 0.136 |  | 0.95 | ok |
| Fixed:OptimalBlocks@0.2 | 200 | power80 | `~.` | rand | 0.068 |  | 0.95 | ok |
| Fixed:OptimalBlocks@0.2 | 50 | power20 | `~.` | wald | 0.1 | 0.914 | 0.9 | ok |
| Fixed:OptimalBlocks@0.2 | 200 | power20 | `~.` | wald | 0.11 | 0.906 | 0.95 | **FAIL** |
| Fixed:OptimalBlocks@0.2 | 50 | power50 | `~.` | wald | 0.222 | 0.806 | 0.9 | **FAIL** |
| Fixed:OptimalBlocks@0.2 | 200 | power50 | `~.` | wald | 0.228 | 0.774 | 0.95 | **FAIL** |
| Fixed:OptimalBlocks@0.2 | 50 | power80 | `~.` | wald | 0.39 | 0.646 | 0.9 | **FAIL** |
| Fixed:OptimalBlocks@0.2 | 200 | power80 | `~.` | wald | 0.444 | 0.582 | 0.95 | **FAIL** |
| Fixed:OptimalBlocks@0.2 | 50 | power20 | `~1` | rand | 0.026 |  | 0.95 | ok |
| Fixed:OptimalBlocks@0.2 | 200 | power20 | `~1` | rand | 0.006 |  | 0.95 | ok |
| Fixed:OptimalBlocks@0.2 | 50 | power50 | `~1` | rand | 0.07 |  | 0.95 | ok |
| Fixed:OptimalBlocks@0.2 | 200 | power50 | `~1` | rand | 0.03 |  | 0.95 | ok |
| Fixed:OptimalBlocks@0.2 | 50 | power80 | `~1` | rand | 0.136 |  | 0.95 | ok |
| Fixed:OptimalBlocks@0.2 | 200 | power80 | `~1` | rand | 0.068 |  | 0.95 | ok |
| Fixed:OptimalBlocks@0.2 | 50 | power20 | `~1` | wald | 0.1 | 0.914 | 0.9 | ok |
| Fixed:OptimalBlocks@0.2 | 200 | power20 | `~1` | wald | 0.11 | 0.906 | 0.95 | **FAIL** |
| Fixed:OptimalBlocks@0.2 | 50 | power50 | `~1` | wald | 0.222 | 0.806 | 0.9 | **FAIL** |
| Fixed:OptimalBlocks@0.2 | 200 | power50 | `~1` | wald | 0.228 | 0.774 | 0.95 | **FAIL** |
| Fixed:OptimalBlocks@0.2 | 50 | power80 | `~1` | wald | 0.39 | 0.646 | 0.9 | **FAIL** |
| Fixed:OptimalBlocks@0.2 | 200 | power80 | `~1` | wald | 0.444 | 0.582 | 0.95 | **FAIL** |
| Fixed:Rerandomization | 50 | power20 | `~.` | rand | 0.052 |  | 0.95 | ok |
| Fixed:Rerandomization | 200 | power20 | `~.` | rand | 0.002 |  | 0.95 | ok |
| Fixed:Rerandomization | 50 | power50 | `~.` | rand | 0.174 |  | 0.95 | ok |
| Fixed:Rerandomization | 200 | power50 | `~.` | rand | 0.01 |  | 0.95 | ok |
| Fixed:Rerandomization | 50 | power80 | `~.` | rand | 0.338 |  | 0.95 | ok |
| Fixed:Rerandomization | 200 | power80 | `~.` | rand | 0.048 |  | 0.95 | ok |
| Fixed:Rerandomization | 50 | power20 | `~.` | wald | 0.164 | 0.858 | 0.9 | ok |
| Fixed:Rerandomization | 200 | power20 | `~.` | wald | 0.14 | 0.88 | 0.95 | **FAIL** |
| Fixed:Rerandomization | 50 | power50 | `~.` | wald | 0.36 | 0.69 | 0.9 | **FAIL** |
| Fixed:Rerandomization | 200 | power50 | `~.` | wald | 0.352 | 0.684 | 0.95 | **FAIL** |
| Fixed:Rerandomization | 50 | power80 | `~.` | wald | 0.612 | 0.458 | 0.9 | **FAIL** |
| Fixed:Rerandomization | 200 | power80 | `~.` | wald | 0.634 | 0.418 | 0.95 | **FAIL** |
| Fixed:Rerandomization | 50 | power20 | `~1` | rand | 0.052 |  | 0.95 | ok |
| Fixed:Rerandomization | 200 | power20 | `~1` | rand | 0.002 |  | 0.95 | ok |
| Fixed:Rerandomization | 50 | power50 | `~1` | rand | 0.174 |  | 0.95 | ok |
| Fixed:Rerandomization | 200 | power50 | `~1` | rand | 0.01 |  | 0.95 | ok |
| Fixed:Rerandomization | 50 | power80 | `~1` | rand | 0.338 |  | 0.95 | ok |
| Fixed:Rerandomization | 200 | power80 | `~1` | rand | 0.048 |  | 0.95 | ok |
| Fixed:Rerandomization | 50 | power20 | `~1` | wald | 0.164 | 0.858 | 0.9 | ok |
| Fixed:Rerandomization | 200 | power20 | `~1` | wald | 0.14 | 0.88 | 0.95 | **FAIL** |
| Fixed:Rerandomization | 50 | power50 | `~1` | wald | 0.36 | 0.69 | 0.9 | **FAIL** |
| Fixed:Rerandomization | 200 | power50 | `~1` | wald | 0.352 | 0.684 | 0.95 | **FAIL** |
| Fixed:Rerandomization | 50 | power80 | `~1` | wald | 0.612 | 0.458 | 0.9 | **FAIL** |
| Fixed:Rerandomization | 200 | power80 | `~1` | wald | 0.634 | 0.418 | 0.95 | **FAIL** |
| Fixed:Rerandomization@0.2 | 50 | power20 | `~.` | rand | 0.02 |  | 0.95 | ok |
| Fixed:Rerandomization@0.2 | 200 | power20 | `~.` | rand | 0.018 |  | 0.95 | ok |
| Fixed:Rerandomization@0.2 | 50 | power50 | `~.` | rand | 0.056 |  | 0.95 | ok |
| Fixed:Rerandomization@0.2 | 200 | power50 | `~.` | rand | 0.036 |  | 0.95 | ok |
| Fixed:Rerandomization@0.2 | 50 | power80 | `~.` | rand | 0.13 |  | 0.95 | ok |
| Fixed:Rerandomization@0.2 | 200 | power80 | `~.` | rand | 0.076 |  | 0.95 | ok |
| Fixed:Rerandomization@0.2 | 50 | power20 | `~.` | wald | 0.106 | 0.914 | 0.9 | ok |
| Fixed:Rerandomization@0.2 | 200 | power20 | `~.` | wald | 0.094 | 0.914 | 0.95 | **FAIL** |
| Fixed:Rerandomization@0.2 | 50 | power50 | `~.` | wald | 0.214 | 0.82 | 0.9 | **FAIL** |
| Fixed:Rerandomization@0.2 | 200 | power50 | `~.` | wald | 0.276 | 0.746 | 0.95 | **FAIL** |
| Fixed:Rerandomization@0.2 | 50 | power80 | `~.` | wald | 0.408 | 0.658 | 0.9 | **FAIL** |
| Fixed:Rerandomization@0.2 | 200 | power80 | `~.` | wald | 0.52 | 0.516 | 0.95 | **FAIL** |
| Fixed:Rerandomization@0.2 | 50 | power20 | `~1` | rand | 0.02 |  | 0.95 | ok |
| Fixed:Rerandomization@0.2 | 200 | power20 | `~1` | rand | 0.018 |  | 0.95 | ok |
| Fixed:Rerandomization@0.2 | 50 | power50 | `~1` | rand | 0.056 |  | 0.95 | ok |
| Fixed:Rerandomization@0.2 | 200 | power50 | `~1` | rand | 0.036 |  | 0.95 | ok |
| Fixed:Rerandomization@0.2 | 50 | power80 | `~1` | rand | 0.13 |  | 0.95 | ok |
| Fixed:Rerandomization@0.2 | 200 | power80 | `~1` | rand | 0.076 |  | 0.95 | ok |
| Fixed:Rerandomization@0.2 | 50 | power20 | `~1` | wald | 0.106 | 0.914 | 0.9 | ok |
| Fixed:Rerandomization@0.2 | 200 | power20 | `~1` | wald | 0.094 | 0.914 | 0.95 | **FAIL** |
| Fixed:Rerandomization@0.2 | 50 | power50 | `~1` | wald | 0.214 | 0.82 | 0.9 | **FAIL** |
| Fixed:Rerandomization@0.2 | 200 | power50 | `~1` | wald | 0.276 | 0.746 | 0.95 | **FAIL** |
| Fixed:Rerandomization@0.2 | 50 | power80 | `~1` | wald | 0.408 | 0.658 | 0.9 | **FAIL** |
| Fixed:Rerandomization@0.2 | 200 | power80 | `~1` | wald | 0.52 | 0.516 | 0.95 | **FAIL** |
| SeqOneByOne:Atkinson | 50 | power20 | `~.` | rand | 0.078 |  | 0.95 | ok |
| SeqOneByOne:Atkinson | 200 | power20 | `~.` | rand | 0 |  | 0.95 | ok |
| SeqOneByOne:Atkinson | 50 | power50 | `~.` | rand | 0.208 |  | 0.95 | ok |
| SeqOneByOne:Atkinson | 200 | power50 | `~.` | rand | 0.02 |  | 0.95 | ok |
| SeqOneByOne:Atkinson | 50 | power80 | `~.` | rand | 0.39 |  | 0.95 | ok |
| SeqOneByOne:Atkinson | 200 | power80 | `~.` | rand | 0.036 |  | 0.95 | ok |
| SeqOneByOne:Atkinson | 50 | power20 | `~.` | wald | 0.144 | 0.878 | 0.9 | ok |
| SeqOneByOne:Atkinson | 200 | power20 | `~.` | wald | 0.14 | 0.872 | 0.95 | **FAIL** |
| SeqOneByOne:Atkinson | 50 | power50 | `~.` | wald | 0.362 | 0.7 | 0.9 | **FAIL** |
| SeqOneByOne:Atkinson | 200 | power50 | `~.` | wald | 0.344 | 0.7 | 0.95 | **FAIL** |
| SeqOneByOne:Atkinson | 50 | power80 | `~.` | wald | 0.612 | 0.446 | 0.9 | **FAIL** |
| SeqOneByOne:Atkinson | 200 | power80 | `~.` | wald | 0.64 | 0.4 | 0.95 | **FAIL** |
| SeqOneByOne:Atkinson | 50 | power20 | `~1` | rand | 0.078 |  | 0.95 | ok |
| SeqOneByOne:Atkinson | 200 | power20 | `~1` | rand | 0 |  | 0.95 | ok |
| SeqOneByOne:Atkinson | 50 | power50 | `~1` | rand | 0.208 |  | 0.95 | ok |
| SeqOneByOne:Atkinson | 200 | power50 | `~1` | rand | 0.02 |  | 0.95 | ok |
| SeqOneByOne:Atkinson | 50 | power80 | `~1` | rand | 0.39 |  | 0.95 | ok |
| SeqOneByOne:Atkinson | 200 | power80 | `~1` | rand | 0.036 |  | 0.95 | ok |
| SeqOneByOne:Atkinson | 50 | power20 | `~1` | wald | 0.144 | 0.878 | 0.9 | ok |
| SeqOneByOne:Atkinson | 200 | power20 | `~1` | wald | 0.14 | 0.872 | 0.95 | **FAIL** |
| SeqOneByOne:Atkinson | 50 | power50 | `~1` | wald | 0.362 | 0.7 | 0.9 | **FAIL** |
| SeqOneByOne:Atkinson | 200 | power50 | `~1` | wald | 0.344 | 0.7 | 0.95 | **FAIL** |
| SeqOneByOne:Atkinson | 50 | power80 | `~1` | wald | 0.612 | 0.446 | 0.9 | **FAIL** |
| SeqOneByOne:Atkinson | 200 | power80 | `~1` | wald | 0.64 | 0.4 | 0.95 | **FAIL** |
| SeqOneByOne:Bernoulli | 50 | power20 | `~.` | rand | 0.052 |  | 0.95 | ok |
| SeqOneByOne:Bernoulli | 200 | power20 | `~.` | rand | 0.006 |  | 0.95 | ok |
| SeqOneByOne:Bernoulli | 50 | power50 | `~.` | rand | 0.158 |  | 0.95 | ok |
| SeqOneByOne:Bernoulli | 200 | power50 | `~.` | rand | 0.026 |  | 0.95 | ok |
| SeqOneByOne:Bernoulli | 50 | power80 | `~.` | rand | 0.324 |  | 0.95 | ok |
| SeqOneByOne:Bernoulli | 200 | power80 | `~.` | rand | 0.09 |  | 0.95 | ok |
| SeqOneByOne:Bernoulli | 50 | power20 | `~.` | wald | 0.164 | 0.864 | 0.9 | ok |
| SeqOneByOne:Bernoulli | 200 | power20 | `~.` | wald | 0.18 | 0.838 | 0.95 | **FAIL** |
| SeqOneByOne:Bernoulli | 50 | power50 | `~.` | wald | 0.348 | 0.69 | 0.9 | **FAIL** |
| SeqOneByOne:Bernoulli | 200 | power50 | `~.` | wald | 0.402 | 0.628 | 0.95 | **FAIL** |
| SeqOneByOne:Bernoulli | 50 | power80 | `~.` | wald | 0.606 | 0.448 | 0.9 | **FAIL** |
| SeqOneByOne:Bernoulli | 200 | power80 | `~.` | wald | 0.664 | 0.382 | 0.95 | **FAIL** |
| SeqOneByOne:Bernoulli | 50 | power20 | `~1` | rand | 0.052 |  | 0.95 | ok |
| SeqOneByOne:Bernoulli | 200 | power20 | `~1` | rand | 0.006 |  | 0.95 | ok |
| SeqOneByOne:Bernoulli | 50 | power50 | `~1` | rand | 0.158 |  | 0.95 | ok |
| SeqOneByOne:Bernoulli | 200 | power50 | `~1` | rand | 0.026 |  | 0.95 | ok |
| SeqOneByOne:Bernoulli | 50 | power80 | `~1` | rand | 0.324 |  | 0.95 | ok |
| SeqOneByOne:Bernoulli | 200 | power80 | `~1` | rand | 0.09 |  | 0.95 | ok |
| SeqOneByOne:Bernoulli | 50 | power20 | `~1` | wald | 0.164 | 0.864 | 0.9 | ok |
| SeqOneByOne:Bernoulli | 200 | power20 | `~1` | wald | 0.18 | 0.838 | 0.95 | **FAIL** |
| SeqOneByOne:Bernoulli | 50 | power50 | `~1` | wald | 0.348 | 0.69 | 0.9 | **FAIL** |
| SeqOneByOne:Bernoulli | 200 | power50 | `~1` | wald | 0.402 | 0.628 | 0.95 | **FAIL** |
| SeqOneByOne:Bernoulli | 50 | power80 | `~1` | wald | 0.606 | 0.448 | 0.9 | **FAIL** |
| SeqOneByOne:Bernoulli | 200 | power80 | `~1` | wald | 0.664 | 0.382 | 0.95 | **FAIL** |
| SeqOneByOne:Bernoulli@0.2 | 50 | power20 | `~.` | rand | 0.016 |  | 0.95 | ok |
| SeqOneByOne:Bernoulli@0.2 | 200 | power20 | `~.` | rand | 0.012 |  | 0.95 | ok |
| SeqOneByOne:Bernoulli@0.2 | 50 | power50 | `~.` | rand | 0.062 |  | 0.95 | ok |
| SeqOneByOne:Bernoulli@0.2 | 200 | power50 | `~.` | rand | 0.042 |  | 0.95 | ok |
| SeqOneByOne:Bernoulli@0.2 | 50 | power80 | `~.` | rand | 0.1 |  | 0.95 | ok |
| SeqOneByOne:Bernoulli@0.2 | 200 | power80 | `~.` | rand | 0.082 |  | 0.95 | ok |
| SeqOneByOne:Bernoulli@0.2 | 50 | power20 | `~.` | wald | 0.104 | 0.912 | 0.9 | ok |
| SeqOneByOne:Bernoulli@0.2 | 200 | power20 | `~.` | wald | 0.142 | 0.874 | 0.95 | **FAIL** |
| SeqOneByOne:Bernoulli@0.2 | 50 | power50 | `~.` | wald | 0.232 | 0.8 | 0.9 | **FAIL** |
| SeqOneByOne:Bernoulli@0.2 | 200 | power50 | `~.` | wald | 0.29 | 0.73 | 0.95 | **FAIL** |
| SeqOneByOne:Bernoulli@0.2 | 50 | power80 | `~.` | wald | 0.408 | 0.67 | 0.9 | **FAIL** |
| SeqOneByOne:Bernoulli@0.2 | 200 | power80 | `~.` | wald | 0.502 | 0.524 | 0.95 | **FAIL** |
| SeqOneByOne:Bernoulli@0.2 | 50 | power20 | `~1` | rand | 0.016 |  | 0.95 | ok |
| SeqOneByOne:Bernoulli@0.2 | 200 | power20 | `~1` | rand | 0.012 |  | 0.95 | ok |
| SeqOneByOne:Bernoulli@0.2 | 50 | power50 | `~1` | rand | 0.062 |  | 0.95 | ok |
| SeqOneByOne:Bernoulli@0.2 | 200 | power50 | `~1` | rand | 0.042 |  | 0.95 | ok |
| SeqOneByOne:Bernoulli@0.2 | 50 | power80 | `~1` | rand | 0.1 |  | 0.95 | ok |
| SeqOneByOne:Bernoulli@0.2 | 200 | power80 | `~1` | rand | 0.082 |  | 0.95 | ok |
| SeqOneByOne:Bernoulli@0.2 | 50 | power20 | `~1` | wald | 0.104 | 0.912 | 0.9 | ok |
| SeqOneByOne:Bernoulli@0.2 | 200 | power20 | `~1` | wald | 0.142 | 0.874 | 0.95 | **FAIL** |
| SeqOneByOne:Bernoulli@0.2 | 50 | power50 | `~1` | wald | 0.232 | 0.8 | 0.9 | **FAIL** |
| SeqOneByOne:Bernoulli@0.2 | 200 | power50 | `~1` | wald | 0.29 | 0.73 | 0.95 | **FAIL** |
| SeqOneByOne:Bernoulli@0.2 | 50 | power80 | `~1` | wald | 0.408 | 0.67 | 0.9 | **FAIL** |
| SeqOneByOne:Bernoulli@0.2 | 200 | power80 | `~1` | wald | 0.502 | 0.524 | 0.95 | **FAIL** |
| SeqOneByOne:Efron | 50 | power20 | `~.` | rand | 0.064 |  | 0.95 | ok |
| SeqOneByOne:Efron | 200 | power20 | `~.` | rand | 0.002 |  | 0.95 | ok |
| SeqOneByOne:Efron | 50 | power50 | `~.` | rand | 0.18 |  | 0.95 | ok |
| SeqOneByOne:Efron | 200 | power50 | `~.` | rand | 0.02 |  | 0.95 | ok |
| SeqOneByOne:Efron | 50 | power80 | `~.` | rand | 0.332 |  | 0.95 | ok |
| SeqOneByOne:Efron | 200 | power80 | `~.` | rand | 0.076 |  | 0.95 | ok |
| SeqOneByOne:Efron | 50 | power20 | `~.` | wald | 0.148 | 0.874 | 0.9 | ok |
| SeqOneByOne:Efron | 200 | power20 | `~.` | wald | 0.16 | 0.856 | 0.95 | **FAIL** |
| SeqOneByOne:Efron | 50 | power50 | `~.` | wald | 0.354 | 0.684 | 0.9 | **FAIL** |
| SeqOneByOne:Efron | 200 | power50 | `~.` | wald | 0.39 | 0.64 | 0.95 | **FAIL** |
| SeqOneByOne:Efron | 50 | power80 | `~.` | wald | 0.632 | 0.444 | 0.9 | **FAIL** |
| SeqOneByOne:Efron | 200 | power80 | `~.` | wald | 0.678 | 0.37 | 0.95 | **FAIL** |
| SeqOneByOne:Efron | 50 | power20 | `~1` | rand | 0.064 |  | 0.95 | ok |
| SeqOneByOne:Efron | 200 | power20 | `~1` | rand | 0.002 |  | 0.95 | ok |
| SeqOneByOne:Efron | 50 | power50 | `~1` | rand | 0.18 |  | 0.95 | ok |
| SeqOneByOne:Efron | 200 | power50 | `~1` | rand | 0.02 |  | 0.95 | ok |
| SeqOneByOne:Efron | 50 | power80 | `~1` | rand | 0.332 |  | 0.95 | ok |
| SeqOneByOne:Efron | 200 | power80 | `~1` | rand | 0.076 |  | 0.95 | ok |
| SeqOneByOne:Efron | 50 | power20 | `~1` | wald | 0.148 | 0.874 | 0.9 | ok |
| SeqOneByOne:Efron | 200 | power20 | `~1` | wald | 0.16 | 0.856 | 0.95 | **FAIL** |
| SeqOneByOne:Efron | 50 | power50 | `~1` | wald | 0.354 | 0.684 | 0.9 | **FAIL** |
| SeqOneByOne:Efron | 200 | power50 | `~1` | wald | 0.39 | 0.64 | 0.95 | **FAIL** |
| SeqOneByOne:Efron | 50 | power80 | `~1` | wald | 0.632 | 0.444 | 0.9 | **FAIL** |
| SeqOneByOne:Efron | 200 | power80 | `~1` | wald | 0.678 | 0.37 | 0.95 | **FAIL** |
| SeqOneByOne:iBCRD | 50 | power20 | `~.` | rand | 0.05 |  | 0.95 | ok |
| SeqOneByOne:iBCRD | 200 | power20 | `~.` | rand | 0.01 |  | 0.95 | ok |
| SeqOneByOne:iBCRD | 50 | power50 | `~.` | rand | 0.202 |  | 0.95 | ok |
| SeqOneByOne:iBCRD | 200 | power50 | `~.` | rand | 0.032 |  | 0.95 | ok |
| SeqOneByOne:iBCRD | 50 | power80 | `~.` | rand | 0.402 |  | 0.95 | ok |
| SeqOneByOne:iBCRD | 200 | power80 | `~.` | rand | 0.072 |  | 0.95 | ok |
| SeqOneByOne:iBCRD | 50 | power20 | `~.` | wald | 0.166 | 0.852 | 0.9 | **FAIL** |
| SeqOneByOne:iBCRD | 200 | power20 | `~.` | wald | 0.156 | 0.86 | 0.95 | **FAIL** |
| SeqOneByOne:iBCRD | 50 | power50 | `~.` | wald | 0.374 | 0.668 | 0.9 | **FAIL** |
| SeqOneByOne:iBCRD | 200 | power50 | `~.` | wald | 0.382 | 0.654 | 0.95 | **FAIL** |
| SeqOneByOne:iBCRD | 50 | power80 | `~.` | wald | 0.642 | 0.44 | 0.9 | **FAIL** |
| SeqOneByOne:iBCRD | 200 | power80 | `~.` | wald | 0.658 | 0.39 | 0.95 | **FAIL** |
| SeqOneByOne:iBCRD | 50 | power20 | `~1` | rand | 0.05 |  | 0.95 | ok |
| SeqOneByOne:iBCRD | 200 | power20 | `~1` | rand | 0.01 |  | 0.95 | ok |
| SeqOneByOne:iBCRD | 50 | power50 | `~1` | rand | 0.202 |  | 0.95 | ok |
| SeqOneByOne:iBCRD | 200 | power50 | `~1` | rand | 0.032 |  | 0.95 | ok |
| SeqOneByOne:iBCRD | 50 | power80 | `~1` | rand | 0.402 |  | 0.95 | ok |
| SeqOneByOne:iBCRD | 200 | power80 | `~1` | rand | 0.072 |  | 0.95 | ok |
| SeqOneByOne:iBCRD | 50 | power20 | `~1` | wald | 0.166 | 0.852 | 0.9 | **FAIL** |
| SeqOneByOne:iBCRD | 200 | power20 | `~1` | wald | 0.156 | 0.86 | 0.95 | **FAIL** |
| SeqOneByOne:iBCRD | 50 | power50 | `~1` | wald | 0.374 | 0.668 | 0.9 | **FAIL** |
| SeqOneByOne:iBCRD | 200 | power50 | `~1` | wald | 0.382 | 0.654 | 0.95 | **FAIL** |
| SeqOneByOne:iBCRD | 50 | power80 | `~1` | wald | 0.642 | 0.44 | 0.9 | **FAIL** |
| SeqOneByOne:iBCRD | 200 | power80 | `~1` | wald | 0.658 | 0.39 | 0.95 | **FAIL** |
| SeqOneByOne:iBCRD@0.2 | 50 | power20 | `~.` | rand | 0.024 |  | 0.95 | ok |
| SeqOneByOne:iBCRD@0.2 | 200 | power20 | `~.` | rand | 0.008 |  | 0.95 | ok |
| SeqOneByOne:iBCRD@0.2 | 50 | power50 | `~.` | rand | 0.058 |  | 0.95 | ok |
| SeqOneByOne:iBCRD@0.2 | 200 | power50 | `~.` | rand | 0.024 |  | 0.95 | ok |
| SeqOneByOne:iBCRD@0.2 | 50 | power80 | `~.` | rand | 0.106 |  | 0.95 | ok |
| SeqOneByOne:iBCRD@0.2 | 200 | power80 | `~.` | rand | 0.074 |  | 0.95 | ok |
| SeqOneByOne:iBCRD@0.2 | 50 | power20 | `~.` | wald | 0.124 | 0.896 | 0.9 | ok |
| SeqOneByOne:iBCRD@0.2 | 200 | power20 | `~.` | wald | 0.144 | 0.866 | 0.95 | **FAIL** |
| SeqOneByOne:iBCRD@0.2 | 50 | power50 | `~.` | wald | 0.222 | 0.804 | 0.9 | **FAIL** |
| SeqOneByOne:iBCRD@0.2 | 200 | power50 | `~.` | wald | 0.302 | 0.72 | 0.95 | **FAIL** |
| SeqOneByOne:iBCRD@0.2 | 50 | power80 | `~.` | wald | 0.394 | 0.666 | 0.9 | **FAIL** |
| SeqOneByOne:iBCRD@0.2 | 200 | power80 | `~.` | wald | 0.494 | 0.52 | 0.95 | **FAIL** |
| SeqOneByOne:iBCRD@0.2 | 50 | power20 | `~1` | rand | 0.024 |  | 0.95 | ok |
| SeqOneByOne:iBCRD@0.2 | 200 | power20 | `~1` | rand | 0.008 |  | 0.95 | ok |
| SeqOneByOne:iBCRD@0.2 | 50 | power50 | `~1` | rand | 0.058 |  | 0.95 | ok |
| SeqOneByOne:iBCRD@0.2 | 200 | power50 | `~1` | rand | 0.024 |  | 0.95 | ok |
| SeqOneByOne:iBCRD@0.2 | 50 | power80 | `~1` | rand | 0.106 |  | 0.95 | ok |
| SeqOneByOne:iBCRD@0.2 | 200 | power80 | `~1` | rand | 0.074 |  | 0.95 | ok |
| SeqOneByOne:iBCRD@0.2 | 50 | power20 | `~1` | wald | 0.124 | 0.896 | 0.9 | ok |
| SeqOneByOne:iBCRD@0.2 | 200 | power20 | `~1` | wald | 0.144 | 0.866 | 0.95 | **FAIL** |
| SeqOneByOne:iBCRD@0.2 | 50 | power50 | `~1` | wald | 0.222 | 0.804 | 0.9 | **FAIL** |
| SeqOneByOne:iBCRD@0.2 | 200 | power50 | `~1` | wald | 0.302 | 0.72 | 0.95 | **FAIL** |
| SeqOneByOne:iBCRD@0.2 | 50 | power80 | `~1` | wald | 0.394 | 0.666 | 0.9 | **FAIL** |
| SeqOneByOne:iBCRD@0.2 | 200 | power80 | `~1` | wald | 0.494 | 0.52 | 0.95 | **FAIL** |
| SeqOneByOne:KK14 | 50 | power20 | `~.` | rand | 0.04 |  | 0.95 | ok |
| SeqOneByOne:KK14 | 200 | power20 | `~.` | rand | 0 |  | 0.95 | ok |
| SeqOneByOne:KK14 | 50 | power50 | `~.` | rand | 0.138 |  | 0.95 | ok |
| SeqOneByOne:KK14 | 200 | power50 | `~.` | rand | 0.012 |  | 0.95 | ok |
| SeqOneByOne:KK14 | 50 | power80 | `~.` | rand | 0.328 |  | 0.95 | ok |
| SeqOneByOne:KK14 | 200 | power80 | `~.` | rand | 0.054 |  | 0.95 | ok |
| SeqOneByOne:KK14 | 50 | power20 | `~.` | wald | 0.122 | 0.902 | 0.9 | ok |
| SeqOneByOne:KK14 | 200 | power20 | `~.` | wald | 0.164 | 0.852 | 0.95 | **FAIL** |
| SeqOneByOne:KK14 | 50 | power50 | `~.` | wald | 0.338 | 0.716 | 0.9 | **FAIL** |
| SeqOneByOne:KK14 | 200 | power50 | `~.` | wald | 0.378 | 0.66 | 0.95 | **FAIL** |
| SeqOneByOne:KK14 | 50 | power80 | `~.` | wald | 0.61 | 0.46 | 0.9 | **FAIL** |
| SeqOneByOne:KK14 | 200 | power80 | `~.` | wald | 0.68 | 0.368 | 0.95 | **FAIL** |
| SeqOneByOne:KK14 | 50 | power20 | `~1` | rand | 0.04 |  | 0.95 | ok |
| SeqOneByOne:KK14 | 200 | power20 | `~1` | rand | 0 |  | 0.95 | ok |
| SeqOneByOne:KK14 | 50 | power50 | `~1` | rand | 0.138 |  | 0.95 | ok |
| SeqOneByOne:KK14 | 200 | power50 | `~1` | rand | 0.012 |  | 0.95 | ok |
| SeqOneByOne:KK14 | 50 | power80 | `~1` | rand | 0.328 |  | 0.95 | ok |
| SeqOneByOne:KK14 | 200 | power80 | `~1` | rand | 0.054 |  | 0.95 | ok |
| SeqOneByOne:KK14 | 50 | power20 | `~1` | wald | 0.122 | 0.902 | 0.9 | ok |
| SeqOneByOne:KK14 | 200 | power20 | `~1` | wald | 0.164 | 0.852 | 0.95 | **FAIL** |
| SeqOneByOne:KK14 | 50 | power50 | `~1` | wald | 0.338 | 0.716 | 0.9 | **FAIL** |
| SeqOneByOne:KK14 | 200 | power50 | `~1` | wald | 0.378 | 0.66 | 0.95 | **FAIL** |
| SeqOneByOne:KK14 | 50 | power80 | `~1` | wald | 0.61 | 0.46 | 0.9 | **FAIL** |
| SeqOneByOne:KK14 | 200 | power80 | `~1` | wald | 0.68 | 0.368 | 0.95 | **FAIL** |
| SeqOneByOne:KK21 | 50 | power20 | `~.` | rand | 0.044 |  | 0.95 | ok |
| SeqOneByOne:KK21 | 200 | power20 | `~.` | rand | 0.004 |  | 0.95 | ok |
| SeqOneByOne:KK21 | 50 | power50 | `~.` | rand | 0.152 |  | 0.95 | ok |
| SeqOneByOne:KK21 | 200 | power50 | `~.` | rand | 0.014 |  | 0.95 | ok |
| SeqOneByOne:KK21 | 50 | power80 | `~.` | rand | 0.288 |  | 0.95 | ok |
| SeqOneByOne:KK21 | 200 | power80 | `~.` | rand | 0.064 |  | 0.95 | ok |
| SeqOneByOne:KK21 | 50 | power20 | `~.` | wald | 0.118 | 0.894 | 0.9 | ok |
| SeqOneByOne:KK21 | 200 | power20 | `~.` | wald | 0.146 | 0.87 | 0.95 | **FAIL** |
| SeqOneByOne:KK21 | 50 | power50 | `~.` | wald | 0.334 | 0.734 | 0.9 | **FAIL** |
| SeqOneByOne:KK21 | 200 | power50 | `~.` | wald | 0.384 | 0.646 | 0.95 | **FAIL** |
| SeqOneByOne:KK21 | 50 | power80 | `~.` | wald | 0.6 | 0.472 | 0.9 | **FAIL** |
| SeqOneByOne:KK21 | 200 | power80 | `~.` | wald | 0.692 | 0.346 | 0.95 | **FAIL** |
| SeqOneByOne:KK21 | 50 | power20 | `~1` | rand | 0.044 |  | 0.95 | ok |
| SeqOneByOne:KK21 | 200 | power20 | `~1` | rand | 0.004 |  | 0.95 | ok |
| SeqOneByOne:KK21 | 50 | power50 | `~1` | rand | 0.152 |  | 0.95 | ok |
| SeqOneByOne:KK21 | 200 | power50 | `~1` | rand | 0.014 |  | 0.95 | ok |
| SeqOneByOne:KK21 | 50 | power80 | `~1` | rand | 0.288 |  | 0.95 | ok |
| SeqOneByOne:KK21 | 200 | power80 | `~1` | rand | 0.064 |  | 0.95 | ok |
| SeqOneByOne:KK21 | 50 | power20 | `~1` | wald | 0.118 | 0.894 | 0.9 | ok |
| SeqOneByOne:KK21 | 200 | power20 | `~1` | wald | 0.146 | 0.87 | 0.95 | **FAIL** |
| SeqOneByOne:KK21 | 50 | power50 | `~1` | wald | 0.334 | 0.734 | 0.9 | **FAIL** |
| SeqOneByOne:KK21 | 200 | power50 | `~1` | wald | 0.384 | 0.646 | 0.95 | **FAIL** |
| SeqOneByOne:KK21 | 50 | power80 | `~1` | wald | 0.6 | 0.472 | 0.9 | **FAIL** |
| SeqOneByOne:KK21 | 200 | power80 | `~1` | wald | 0.692 | 0.346 | 0.95 | **FAIL** |
| SeqOneByOne:KK21stepwise | 50 | power20 | `~.` | rand | 0.036 |  | 0.95 | ok |
| SeqOneByOne:KK21stepwise | 200 | power20 | `~.` | rand | 0.004 |  | 0.95 | ok |
| SeqOneByOne:KK21stepwise | 50 | power50 | `~.` | rand | 0.13 |  | 0.95 | ok |
| SeqOneByOne:KK21stepwise | 200 | power50 | `~.` | rand | 0.018 |  | 0.95 | ok |
| SeqOneByOne:KK21stepwise | 50 | power80 | `~.` | rand | 0.302 |  | 0.95 | ok |
| SeqOneByOne:KK21stepwise | 200 | power80 | `~.` | rand | 0.062 |  | 0.95 | ok |
| SeqOneByOne:KK21stepwise | 50 | power20 | `~.` | wald | 0.106 | 0.91 | 0.9 | ok |
| SeqOneByOne:KK21stepwise | 200 | power20 | `~.` | wald | 0.142 | 0.868 | 0.95 | **FAIL** |
| SeqOneByOne:KK21stepwise | 50 | power50 | `~.` | wald | 0.308 | 0.75 | 0.9 | **FAIL** |
| SeqOneByOne:KK21stepwise | 200 | power50 | `~.` | wald | 0.39 | 0.642 | 0.95 | **FAIL** |
| SeqOneByOne:KK21stepwise | 50 | power80 | `~.` | wald | 0.588 | 0.47 | 0.9 | **FAIL** |
| SeqOneByOne:KK21stepwise | 200 | power80 | `~.` | wald | 0.678 | 0.368 | 0.95 | **FAIL** |
| SeqOneByOne:KK21stepwise | 50 | power20 | `~1` | rand | 0.036 |  | 0.95 | ok |
| SeqOneByOne:KK21stepwise | 200 | power20 | `~1` | rand | 0.004 |  | 0.95 | ok |
| SeqOneByOne:KK21stepwise | 50 | power50 | `~1` | rand | 0.13 |  | 0.95 | ok |
| SeqOneByOne:KK21stepwise | 200 | power50 | `~1` | rand | 0.018 |  | 0.95 | ok |
| SeqOneByOne:KK21stepwise | 50 | power80 | `~1` | rand | 0.302 |  | 0.95 | ok |
| SeqOneByOne:KK21stepwise | 200 | power80 | `~1` | rand | 0.062 |  | 0.95 | ok |
| SeqOneByOne:KK21stepwise | 50 | power20 | `~1` | wald | 0.106 | 0.91 | 0.9 | ok |
| SeqOneByOne:KK21stepwise | 200 | power20 | `~1` | wald | 0.142 | 0.868 | 0.95 | **FAIL** |
| SeqOneByOne:KK21stepwise | 50 | power50 | `~1` | wald | 0.308 | 0.75 | 0.9 | **FAIL** |
| SeqOneByOne:KK21stepwise | 200 | power50 | `~1` | wald | 0.39 | 0.642 | 0.95 | **FAIL** |
| SeqOneByOne:KK21stepwise | 50 | power80 | `~1` | wald | 0.588 | 0.47 | 0.9 | **FAIL** |
| SeqOneByOne:KK21stepwise | 200 | power80 | `~1` | wald | 0.678 | 0.368 | 0.95 | **FAIL** |
| SeqOneByOne:PocockSimon | 50 | power20 | `~.` | rand | 0.064 |  | 0.95 | ok |
| SeqOneByOne:PocockSimon | 200 | power20 | `~.` | rand | 0.002 |  | 0.95 | ok |
| SeqOneByOne:PocockSimon | 50 | power50 | `~.` | rand | 0.172 |  | 0.95 | ok |
| SeqOneByOne:PocockSimon | 200 | power50 | `~.` | rand | 0.034 |  | 0.95 | ok |
| SeqOneByOne:PocockSimon | 50 | power80 | `~.` | rand | 0.338 |  | 0.95 | ok |
| SeqOneByOne:PocockSimon | 200 | power80 | `~.` | rand | 0.076 |  | 0.95 | ok |
| SeqOneByOne:PocockSimon | 50 | power20 | `~.` | wald | 0.172 | 0.858 | 0.9 | ok |
| SeqOneByOne:PocockSimon | 200 | power20 | `~.` | wald | 0.17 | 0.848 | 0.95 | **FAIL** |
| SeqOneByOne:PocockSimon | 50 | power50 | `~.` | wald | 0.376 | 0.68 | 0.9 | **FAIL** |
| SeqOneByOne:PocockSimon | 200 | power50 | `~.` | wald | 0.392 | 0.642 | 0.95 | **FAIL** |
| SeqOneByOne:PocockSimon | 50 | power80 | `~.` | wald | 0.62 | 0.442 | 0.9 | **FAIL** |
| SeqOneByOne:PocockSimon | 200 | power80 | `~.` | wald | 0.656 | 0.386 | 0.95 | **FAIL** |
| SeqOneByOne:PocockSimon | 50 | power20 | `~1` | rand | 0.064 |  | 0.95 | ok |
| SeqOneByOne:PocockSimon | 200 | power20 | `~1` | rand | 0.002 |  | 0.95 | ok |
| SeqOneByOne:PocockSimon | 50 | power50 | `~1` | rand | 0.172 |  | 0.95 | ok |
| SeqOneByOne:PocockSimon | 200 | power50 | `~1` | rand | 0.034 |  | 0.95 | ok |
| SeqOneByOne:PocockSimon | 50 | power80 | `~1` | rand | 0.338 |  | 0.95 | ok |
| SeqOneByOne:PocockSimon | 200 | power80 | `~1` | rand | 0.076 |  | 0.95 | ok |
| SeqOneByOne:PocockSimon | 50 | power20 | `~1` | wald | 0.172 | 0.858 | 0.9 | ok |
| SeqOneByOne:PocockSimon | 200 | power20 | `~1` | wald | 0.17 | 0.848 | 0.95 | **FAIL** |
| SeqOneByOne:PocockSimon | 50 | power50 | `~1` | wald | 0.376 | 0.68 | 0.9 | **FAIL** |
| SeqOneByOne:PocockSimon | 200 | power50 | `~1` | wald | 0.392 | 0.642 | 0.95 | **FAIL** |
| SeqOneByOne:PocockSimon | 50 | power80 | `~1` | wald | 0.62 | 0.442 | 0.9 | **FAIL** |
| SeqOneByOne:PocockSimon | 200 | power80 | `~1` | wald | 0.656 | 0.386 | 0.95 | **FAIL** |
| SeqOneByOne:RandomBlockSize | 50 | power20 | `~.` | rand | 0.046 |  | 0.95 | ok |
| SeqOneByOne:RandomBlockSize | 200 | power20 | `~.` | rand | 0.01 |  | 0.95 | ok |
| SeqOneByOne:RandomBlockSize | 50 | power50 | `~.` | rand | 0.184 |  | 0.95 | ok |
| SeqOneByOne:RandomBlockSize | 200 | power50 | `~.` | rand | 0.032 |  | 0.95 | ok |
| SeqOneByOne:RandomBlockSize | 50 | power80 | `~.` | rand | 0.374 |  | 0.95 | ok |
| SeqOneByOne:RandomBlockSize | 200 | power80 | `~.` | rand | 0.08 |  | 0.95 | ok |
| SeqOneByOne:RandomBlockSize | 50 | power20 | `~.` | wald | 0.164 | 0.87 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize | 200 | power20 | `~.` | wald | 0.172 | 0.85 | 0.95 | **FAIL** |
| SeqOneByOne:RandomBlockSize | 50 | power50 | `~.` | wald | 0.39 | 0.662 | 0.9 | **FAIL** |
| SeqOneByOne:RandomBlockSize | 200 | power50 | `~.` | wald | 0.418 | 0.628 | 0.95 | **FAIL** |
| SeqOneByOne:RandomBlockSize | 50 | power80 | `~.` | wald | 0.656 | 0.414 | 0.9 | **FAIL** |
| SeqOneByOne:RandomBlockSize | 200 | power80 | `~.` | wald | 0.678 | 0.358 | 0.95 | **FAIL** |
| SeqOneByOne:RandomBlockSize | 50 | power20 | `~1` | rand | 0.046 |  | 0.95 | ok |
| SeqOneByOne:RandomBlockSize | 200 | power20 | `~1` | rand | 0.01 |  | 0.95 | ok |
| SeqOneByOne:RandomBlockSize | 50 | power50 | `~1` | rand | 0.184 |  | 0.95 | ok |
| SeqOneByOne:RandomBlockSize | 200 | power50 | `~1` | rand | 0.032 |  | 0.95 | ok |
| SeqOneByOne:RandomBlockSize | 50 | power80 | `~1` | rand | 0.374 |  | 0.95 | ok |
| SeqOneByOne:RandomBlockSize | 200 | power80 | `~1` | rand | 0.08 |  | 0.95 | ok |
| SeqOneByOne:RandomBlockSize | 50 | power20 | `~1` | wald | 0.164 | 0.87 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize | 200 | power20 | `~1` | wald | 0.172 | 0.85 | 0.95 | **FAIL** |
| SeqOneByOne:RandomBlockSize | 50 | power50 | `~1` | wald | 0.39 | 0.662 | 0.9 | **FAIL** |
| SeqOneByOne:RandomBlockSize | 200 | power50 | `~1` | wald | 0.418 | 0.628 | 0.95 | **FAIL** |
| SeqOneByOne:RandomBlockSize | 50 | power80 | `~1` | wald | 0.656 | 0.414 | 0.9 | **FAIL** |
| SeqOneByOne:RandomBlockSize | 200 | power80 | `~1` | wald | 0.678 | 0.358 | 0.95 | **FAIL** |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | power20 | `~.` | rand | 0.012 |  | 0.95 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | power20 | `~.` | rand | 0.006 |  | 0.95 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | power50 | `~.` | rand | 0.046 |  | 0.95 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | power50 | `~.` | rand | 0.02 |  | 0.95 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | power80 | `~.` | rand | 0.098 |  | 0.95 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | power80 | `~.` | rand | 0.074 |  | 0.95 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | power20 | `~.` | wald | 0.098 | 0.918 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | power20 | `~.` | wald | 0.094 | 0.916 | 0.95 | **FAIL** |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | power50 | `~.` | wald | 0.212 | 0.816 | 0.9 | **FAIL** |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | power50 | `~.` | wald | 0.264 | 0.75 | 0.95 | **FAIL** |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | power80 | `~.` | wald | 0.396 | 0.656 | 0.9 | **FAIL** |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | power80 | `~.` | wald | 0.46 | 0.568 | 0.95 | **FAIL** |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | power20 | `~1` | rand | 0.012 |  | 0.95 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | power20 | `~1` | rand | 0.006 |  | 0.95 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | power50 | `~1` | rand | 0.046 |  | 0.95 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | power50 | `~1` | rand | 0.02 |  | 0.95 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | power80 | `~1` | rand | 0.098 |  | 0.95 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | power80 | `~1` | rand | 0.074 |  | 0.95 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | power20 | `~1` | wald | 0.098 | 0.918 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | power20 | `~1` | wald | 0.094 | 0.916 | 0.95 | **FAIL** |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | power50 | `~1` | wald | 0.212 | 0.816 | 0.9 | **FAIL** |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | power50 | `~1` | wald | 0.264 | 0.75 | 0.95 | **FAIL** |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | power80 | `~1` | wald | 0.396 | 0.656 | 0.9 | **FAIL** |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | power80 | `~1` | wald | 0.46 | 0.568 | 0.95 | **FAIL** |
| SeqOneByOne:SPBR | 50 | power20 | `~.` | rand | 0.048 |  | 0.95 | ok |
| SeqOneByOne:SPBR | 200 | power20 | `~.` | rand | 0.002 |  | 0.95 | ok |
| SeqOneByOne:SPBR | 50 | power50 | `~.` | rand | 0.158 |  | 0.95 | ok |
| SeqOneByOne:SPBR | 200 | power50 | `~.` | rand | 0.014 |  | 0.95 | ok |
| SeqOneByOne:SPBR | 50 | power80 | `~.` | rand | 0.314 |  | 0.95 | ok |
| SeqOneByOne:SPBR | 200 | power80 | `~.` | rand | 0.062 |  | 0.95 | ok |
| SeqOneByOne:SPBR | 50 | power20 | `~.` | wald | 0.138 | 0.89 | 0.9 | ok |
| SeqOneByOne:SPBR | 200 | power20 | `~.` | wald | 0.146 | 0.866 | 0.95 | **FAIL** |
| SeqOneByOne:SPBR | 50 | power50 | `~.` | wald | 0.366 | 0.696 | 0.9 | **FAIL** |
| SeqOneByOne:SPBR | 200 | power50 | `~.` | wald | 0.406 | 0.634 | 0.95 | **FAIL** |
| SeqOneByOne:SPBR | 50 | power80 | `~.` | wald | 0.606 | 0.462 | 0.9 | **FAIL** |
| SeqOneByOne:SPBR | 200 | power80 | `~.` | wald | 0.684 | 0.348 | 0.95 | **FAIL** |
| SeqOneByOne:SPBR | 50 | power20 | `~1` | rand | 0.048 |  | 0.95 | ok |
| SeqOneByOne:SPBR | 200 | power20 | `~1` | rand | 0.002 |  | 0.95 | ok |
| SeqOneByOne:SPBR | 50 | power50 | `~1` | rand | 0.158 |  | 0.95 | ok |
| SeqOneByOne:SPBR | 200 | power50 | `~1` | rand | 0.014 |  | 0.95 | ok |
| SeqOneByOne:SPBR | 50 | power80 | `~1` | rand | 0.314 |  | 0.95 | ok |
| SeqOneByOne:SPBR | 200 | power80 | `~1` | rand | 0.062 |  | 0.95 | ok |
| SeqOneByOne:SPBR | 50 | power20 | `~1` | wald | 0.138 | 0.89 | 0.9 | ok |
| SeqOneByOne:SPBR | 200 | power20 | `~1` | wald | 0.146 | 0.866 | 0.95 | **FAIL** |
| SeqOneByOne:SPBR | 50 | power50 | `~1` | wald | 0.366 | 0.696 | 0.9 | **FAIL** |
| SeqOneByOne:SPBR | 200 | power50 | `~1` | wald | 0.406 | 0.634 | 0.95 | **FAIL** |
| SeqOneByOne:SPBR | 50 | power80 | `~1` | wald | 0.606 | 0.462 | 0.9 | **FAIL** |
| SeqOneByOne:SPBR | 200 | power80 | `~1` | wald | 0.684 | 0.348 | 0.95 | **FAIL** |
| SeqOneByOne:SPBR@0.2 | 50 | power20 | `~.` | rand | 0.028 |  | 0.95 | ok |
| SeqOneByOne:SPBR@0.2 | 200 | power20 | `~.` | rand | 0.014 |  | 0.95 | ok |
| SeqOneByOne:SPBR@0.2 | 50 | power50 | `~.` | rand | 0.066 |  | 0.95 | ok |
| SeqOneByOne:SPBR@0.2 | 200 | power50 | `~.` | rand | 0.036 |  | 0.95 | ok |
| SeqOneByOne:SPBR@0.2 | 50 | power80 | `~.` | rand | 0.118 |  | 0.95 | ok |
| SeqOneByOne:SPBR@0.2 | 200 | power80 | `~.` | rand | 0.086 |  | 0.95 | ok |
| SeqOneByOne:SPBR@0.2 | 50 | power20 | `~.` | wald | 0.094 | 0.92 | 0.9 | ok |
| SeqOneByOne:SPBR@0.2 | 200 | power20 | `~.` | wald | 0.134 | 0.882 | 0.95 | **FAIL** |
| SeqOneByOne:SPBR@0.2 | 50 | power50 | `~.` | wald | 0.212 | 0.822 | 0.9 | **FAIL** |
| SeqOneByOne:SPBR@0.2 | 200 | power50 | `~.` | wald | 0.296 | 0.724 | 0.95 | **FAIL** |
| SeqOneByOne:SPBR@0.2 | 50 | power80 | `~.` | wald | 0.374 | 0.678 | 0.9 | **FAIL** |
| SeqOneByOne:SPBR@0.2 | 200 | power80 | `~.` | wald | 0.502 | 0.536 | 0.95 | **FAIL** |
| SeqOneByOne:SPBR@0.2 | 50 | power20 | `~1` | rand | 0.028 |  | 0.95 | ok |
| SeqOneByOne:SPBR@0.2 | 200 | power20 | `~1` | rand | 0.014 |  | 0.95 | ok |
| SeqOneByOne:SPBR@0.2 | 50 | power50 | `~1` | rand | 0.066 |  | 0.95 | ok |
| SeqOneByOne:SPBR@0.2 | 200 | power50 | `~1` | rand | 0.036 |  | 0.95 | ok |
| SeqOneByOne:SPBR@0.2 | 50 | power80 | `~1` | rand | 0.118 |  | 0.95 | ok |
| SeqOneByOne:SPBR@0.2 | 200 | power80 | `~1` | rand | 0.086 |  | 0.95 | ok |
| SeqOneByOne:SPBR@0.2 | 50 | power20 | `~1` | wald | 0.094 | 0.92 | 0.9 | ok |
| SeqOneByOne:SPBR@0.2 | 200 | power20 | `~1` | wald | 0.134 | 0.882 | 0.95 | **FAIL** |
| SeqOneByOne:SPBR@0.2 | 50 | power50 | `~1` | wald | 0.212 | 0.822 | 0.9 | **FAIL** |
| SeqOneByOne:SPBR@0.2 | 200 | power50 | `~1` | wald | 0.296 | 0.724 | 0.95 | **FAIL** |
| SeqOneByOne:SPBR@0.2 | 50 | power80 | `~1` | wald | 0.374 | 0.678 | 0.9 | **FAIL** |
| SeqOneByOne:SPBR@0.2 | 200 | power80 | `~1` | wald | 0.502 | 0.536 | 0.95 | **FAIL** |
| SeqOneByOne:Urn | 50 | power20 | `~.` | rand | 0.052 |  | 0.95 | ok |
| SeqOneByOne:Urn | 200 | power20 | `~.` | rand | 0.008 |  | 0.95 | ok |
| SeqOneByOne:Urn | 50 | power50 | `~.` | rand | 0.15 |  | 0.95 | ok |
| SeqOneByOne:Urn | 200 | power50 | `~.` | rand | 0.022 |  | 0.95 | ok |
| SeqOneByOne:Urn | 50 | power80 | `~.` | rand | 0.356 |  | 0.95 | ok |
| SeqOneByOne:Urn | 200 | power80 | `~.` | rand | 0.078 |  | 0.95 | ok |
| SeqOneByOne:Urn | 50 | power20 | `~.` | wald | 0.166 | 0.85 | 0.9 | **FAIL** |
| SeqOneByOne:Urn | 200 | power20 | `~.` | wald | 0.15 | 0.87 | 0.95 | **FAIL** |
| SeqOneByOne:Urn | 50 | power50 | `~.` | wald | 0.364 | 0.696 | 0.9 | **FAIL** |
| SeqOneByOne:Urn | 200 | power50 | `~.` | wald | 0.372 | 0.666 | 0.95 | **FAIL** |
| SeqOneByOne:Urn | 50 | power80 | `~.` | wald | 0.622 | 0.436 | 0.9 | **FAIL** |
| SeqOneByOne:Urn | 200 | power80 | `~.` | wald | 0.646 | 0.4 | 0.95 | **FAIL** |
| SeqOneByOne:Urn | 50 | power20 | `~1` | rand | 0.052 |  | 0.95 | ok |
| SeqOneByOne:Urn | 200 | power20 | `~1` | rand | 0.008 |  | 0.95 | ok |
| SeqOneByOne:Urn | 50 | power50 | `~1` | rand | 0.15 |  | 0.95 | ok |
| SeqOneByOne:Urn | 200 | power50 | `~1` | rand | 0.022 |  | 0.95 | ok |
| SeqOneByOne:Urn | 50 | power80 | `~1` | rand | 0.356 |  | 0.95 | ok |
| SeqOneByOne:Urn | 200 | power80 | `~1` | rand | 0.078 |  | 0.95 | ok |
| SeqOneByOne:Urn | 50 | power20 | `~1` | wald | 0.166 | 0.85 | 0.9 | **FAIL** |
| SeqOneByOne:Urn | 200 | power20 | `~1` | wald | 0.15 | 0.87 | 0.95 | **FAIL** |
| SeqOneByOne:Urn | 50 | power50 | `~1` | wald | 0.364 | 0.696 | 0.9 | **FAIL** |
| SeqOneByOne:Urn | 200 | power50 | `~1` | wald | 0.372 | 0.666 | 0.95 | **FAIL** |
| SeqOneByOne:Urn | 50 | power80 | `~1` | wald | 0.622 | 0.436 | 0.9 | **FAIL** |
| SeqOneByOne:Urn | 200 | power80 | `~1` | wald | 0.646 | 0.4 | 0.95 | **FAIL** |

[← Campaign 2026-11-15-e36c7710 summary](README.md)
