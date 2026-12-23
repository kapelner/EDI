[← Campaign 2026-12-16-07f89a8a summary](README.md)

# Class AllSimpleWilcox

Part of the [Classes index](classes.md). Response type: ordinal. Status: null effect complete, power effects complete. Verdict: **pass**.

<picture><source media="(prefers-color-scheme: dark)" srcset="figures/class-AllSimpleWilcox-dark.png"><img alt="AllSimpleWilcox convergence of the error with n" src="figures/class-AllSimpleWilcox.png"></picture>

Convergence verdicts (worst over designs, formulas and effects; provisional until the class is complete):

| procedure | metric | verdict |
|---|---|---|
| estimator | bias | faster |
| wald | coverage | slower |
| estimator | mse | faster |
| wald | se_ratio | slower |
| rand | size | not applicable |
| wald | size | slower |

Null effect: 384 cells (0 failing). Size, coverage and bias / SD against the level each is held to.

| design | n | formula | procedure | size | coverage | bias / SD | size level | coverage level | verdict |
|---|---|---|---|---|---|---|---|---|---|
| Fixed:Bernoulli | 50 | `~.` | rand | 0.009 |  | -0.032 | 0.05 | 0.95 | ok |
| Fixed:Bernoulli | 200 | `~.` | rand | 0.001 |  | 0.032 | 0.05 | 0.95 | ok |
| Fixed:Bernoulli | 1000 | `~.` | rand | 0 |  |  | 0.05 | 0.95 | ok |
| Fixed:Bernoulli | 50 | `~.` | wald | 0.042 | 0.999 | -0.032 | 0.1 | 0.9 | ok |
| Fixed:Bernoulli | 200 | `~.` | wald | 0.049 | 1 | 0.032 | 0.0625 | 0.938 | ok |
| Fixed:Bernoulli | 1000 | `~.` | wald | 0.054 | 1 |  | 0.0525 | 0.948 | ok |
| Fixed:Bernoulli | 50 | `~1` | rand | 0.009 |  | -0.032 | 0.05 | 0.95 | ok |
| Fixed:Bernoulli | 200 | `~1` | rand | 0.001 |  | 0.032 | 0.05 | 0.95 | ok |
| Fixed:Bernoulli | 1000 | `~1` | rand | 0 |  |  | 0.05 | 0.95 | ok |
| Fixed:Bernoulli | 50 | `~1` | wald | 0.042 | 0.999 | -0.032 | 0.1 | 0.9 | ok |
| Fixed:Bernoulli | 200 | `~1` | wald | 0.049 | 1 | 0.032 | 0.0625 | 0.938 | ok |
| Fixed:Bernoulli | 1000 | `~1` | wald | 0.054 | 1 |  | 0.0525 | 0.948 | ok |
| Fixed:Bernoulli@0.2 | 50 | `~.` | rand | 0.004 |  | -0.067 | 0.05 | 0.95 | ok |
| Fixed:Bernoulli@0.2 | 200 | `~.` | rand | 0.007 |  | -0.036 | 0.05 | 0.95 | ok |
| Fixed:Bernoulli@0.2 | 1000 | `~.` | rand | 0 |  |  | 0.05 | 0.95 | ok |
| Fixed:Bernoulli@0.2 | 50 | `~.` | wald | 0.044 | 0.998 | -0.067 | 0.1 | 0.9 | ok |
| Fixed:Bernoulli@0.2 | 200 | `~.` | wald | 0.056 | 1 | -0.036 | 0.1 | 0.9 | ok |
| Fixed:Bernoulli@0.2 | 1000 | `~.` | wald | 0.049 | 1 |  | 0.0625 | 0.938 | ok |
| Fixed:Bernoulli@0.2 | 50 | `~1` | rand | 0.004 |  | -0.067 | 0.05 | 0.95 | ok |
| Fixed:Bernoulli@0.2 | 200 | `~1` | rand | 0.007 |  | -0.036 | 0.05 | 0.95 | ok |
| Fixed:Bernoulli@0.2 | 1000 | `~1` | rand | 0 |  |  | 0.05 | 0.95 | ok |
| Fixed:Bernoulli@0.2 | 50 | `~1` | wald | 0.044 | 0.998 | -0.067 | 0.1 | 0.9 | ok |
| Fixed:Bernoulli@0.2 | 200 | `~1` | wald | 0.056 | 1 | -0.036 | 0.1 | 0.9 | ok |
| Fixed:Bernoulli@0.2 | 1000 | `~1` | wald | 0.049 | 1 |  | 0.0625 | 0.938 | ok |
| Fixed:BinaryMatch | 50 | `~.` | rand | 0.016 |  | -0.028 | 0.05 | 0.95 | ok |
| Fixed:BinaryMatch | 200 | `~.` | rand | 0 |  |  | 0.05 | 0.95 | ok |
| Fixed:BinaryMatch | 1000 | `~.` | rand | 0 |  |  | 0.05 | 0.95 | ok |
| Fixed:BinaryMatch | 50 | `~.` | wald | 0.037 | 1 | -0.028 | 0.1 | 0.9 | ok |
| Fixed:BinaryMatch | 200 | `~.` | wald | 0.035 | 1 |  | 0.0625 | 0.938 | ok |
| Fixed:BinaryMatch | 1000 | `~.` | wald | 0.032 | 1 |  | 0.0525 | 0.948 | ok |
| Fixed:BinaryMatch | 50 | `~1` | rand | 0.016 |  | -0.028 | 0.05 | 0.95 | ok |
| Fixed:BinaryMatch | 200 | `~1` | rand | 0 |  |  | 0.05 | 0.95 | ok |
| Fixed:BinaryMatch | 1000 | `~1` | rand | 0 |  |  | 0.05 | 0.95 | ok |
| Fixed:BinaryMatch | 50 | `~1` | wald | 0.037 | 1 | -0.028 | 0.1 | 0.9 | ok |
| Fixed:BinaryMatch | 200 | `~1` | wald | 0.035 | 1 |  | 0.0625 | 0.938 | ok |
| Fixed:BinaryMatch | 1000 | `~1` | wald | 0.032 | 1 |  | 0.0525 | 0.948 | ok |
| Fixed:Blocking | 50 | `~.` | rand | 0.006 |  | 0.018 | 0.05 | 0.95 | ok |
| Fixed:Blocking | 200 | `~.` | rand | 0.001 |  | -0.032 | 0.05 | 0.95 | ok |
| Fixed:Blocking | 1000 | `~.` | rand | 0 |  |  | 0.05 | 0.95 | ok |
| Fixed:Blocking | 50 | `~.` | wald | 0.052 | 0.999 | 0.018 | 0.1 | 0.9 | ok |
| Fixed:Blocking | 200 | `~.` | wald | 0.044 | 1 | -0.032 | 0.0625 | 0.938 | ok |
| Fixed:Blocking | 1000 | `~.` | wald | 0.037 | 1 |  | 0.0525 | 0.948 | ok |
| Fixed:Blocking | 50 | `~1` | rand | 0.006 |  | 0.018 | 0.05 | 0.95 | ok |
| Fixed:Blocking | 200 | `~1` | rand | 0.001 |  | -0.032 | 0.05 | 0.95 | ok |
| Fixed:Blocking | 1000 | `~1` | rand | 0 |  |  | 0.05 | 0.95 | ok |
| Fixed:Blocking | 50 | `~1` | wald | 0.052 | 0.999 | 0.018 | 0.1 | 0.9 | ok |
| Fixed:Blocking | 200 | `~1` | wald | 0.044 | 1 | -0.032 | 0.0625 | 0.938 | ok |
| Fixed:Blocking | 1000 | `~1` | wald | 0.037 | 1 |  | 0.0525 | 0.948 | ok |
| Fixed:Blocking@0.2 | 50 | `~.` | rand | 0.005 |  | -0.096 | 0.05 | 0.95 | ok |
| Fixed:Blocking@0.2 | 200 | `~.` | rand | 0.008 |  | -0.09 | 0.05 | 0.95 | ok |
| Fixed:Blocking@0.2 | 1000 | `~.` | rand | 0 |  |  | 0.05 | 0.95 | ok |
| Fixed:Blocking@0.2 | 50 | `~.` | wald | 0.041 | 0.999 | -0.096 | 0.1 | 0.9 | ok |
| Fixed:Blocking@0.2 | 200 | `~.` | wald | 0.046 | 1 | -0.09 | 0.1 | 0.9 | ok |
| Fixed:Blocking@0.2 | 1000 | `~.` | wald | 0.05 | 1 |  | 0.0625 | 0.938 | ok |
| Fixed:Blocking@0.2 | 50 | `~1` | rand | 0.005 |  | -0.096 | 0.05 | 0.95 | ok |
| Fixed:Blocking@0.2 | 200 | `~1` | rand | 0.008 |  | -0.09 | 0.05 | 0.95 | ok |
| Fixed:Blocking@0.2 | 1000 | `~1` | rand | 0 |  |  | 0.05 | 0.95 | ok |
| Fixed:Blocking@0.2 | 50 | `~1` | wald | 0.041 | 0.999 | -0.096 | 0.1 | 0.9 | ok |
| Fixed:Blocking@0.2 | 200 | `~1` | wald | 0.046 | 1 | -0.09 | 0.1 | 0.9 | ok |
| Fixed:Blocking@0.2 | 1000 | `~1` | wald | 0.05 | 1 |  | 0.0625 | 0.938 | ok |
| Fixed:Greedy | 50 | `~.` | rand | 0.017 |  | 0.041 | 0.05 | 0.95 | ok |
| Fixed:Greedy | 200 | `~.` | rand | 0 |  |  | 0.05 | 0.95 | ok |
| Fixed:Greedy | 1000 | `~.` | rand | 0 |  |  | 0.05 | 0.95 | ok |
| Fixed:Greedy | 50 | `~.` | wald | 0.033 | 1 | 0.041 | 0.1 | 0.9 | ok |
| Fixed:Greedy | 200 | `~.` | wald | 0.029 | 1 |  | 0.0625 | 0.938 | ok |
| Fixed:Greedy | 1000 | `~.` | wald | 0.029 | 1 |  | 0.0525 | 0.948 | ok |
| Fixed:Greedy | 50 | `~1` | rand | 0.017 |  | 0.041 | 0.05 | 0.95 | ok |
| Fixed:Greedy | 200 | `~1` | rand | 0 |  |  | 0.05 | 0.95 | ok |
| Fixed:Greedy | 1000 | `~1` | rand | 0 |  |  | 0.05 | 0.95 | ok |
| Fixed:Greedy | 50 | `~1` | wald | 0.033 | 1 | 0.041 | 0.1 | 0.9 | ok |
| Fixed:Greedy | 200 | `~1` | wald | 0.029 | 1 |  | 0.0625 | 0.938 | ok |
| Fixed:Greedy | 1000 | `~1` | wald | 0.029 | 1 |  | 0.0525 | 0.948 | ok |
| Fixed:Greedy@0.2 | 50 | `~.` | rand | 0.004 |  | -0.064 | 0.05 | 0.95 | ok |
| Fixed:Greedy@0.2 | 200 | `~.` | rand | 0.002 |  | -0.045 | 0.05 | 0.95 | ok |
| Fixed:Greedy@0.2 | 1000 | `~.` | rand | 0 |  |  | 0.05 | 0.95 | ok |
| Fixed:Greedy@0.2 | 50 | `~.` | wald | 0.018 | 1 | -0.064 | 0.1 | 0.9 | ok |
| Fixed:Greedy@0.2 | 200 | `~.` | wald | 0.028 | 1 | -0.045 | 0.1 | 0.9 | ok |
| Fixed:Greedy@0.2 | 1000 | `~.` | wald | 0.024 | 1 |  | 0.0625 | 0.938 | ok |
| Fixed:Greedy@0.2 | 50 | `~1` | rand | 0.004 |  | -0.064 | 0.05 | 0.95 | ok |
| Fixed:Greedy@0.2 | 200 | `~1` | rand | 0.002 |  | -0.045 | 0.05 | 0.95 | ok |
| Fixed:Greedy@0.2 | 1000 | `~1` | rand | 0 |  |  | 0.05 | 0.95 | ok |
| Fixed:Greedy@0.2 | 50 | `~1` | wald | 0.018 | 1 | -0.064 | 0.1 | 0.9 | ok |
| Fixed:Greedy@0.2 | 200 | `~1` | wald | 0.028 | 1 | -0.045 | 0.1 | 0.9 | ok |
| Fixed:Greedy@0.2 | 1000 | `~1` | wald | 0.024 | 1 |  | 0.0625 | 0.938 | ok |
| Fixed:GreedyDOptimal | 50 | `~.` | rand | 0.017 |  | 0.041 | 0.05 | 0.95 | ok |
| Fixed:GreedyDOptimal | 200 | `~.` | rand | 0 |  |  | 0.05 | 0.95 | ok |
| Fixed:GreedyDOptimal | 1000 | `~.` | rand | 0 |  |  | 0.05 | 0.95 | ok |
| Fixed:GreedyDOptimal | 50 | `~.` | wald | 0.033 | 1 | 0.041 | 0.1 | 0.9 | ok |
| Fixed:GreedyDOptimal | 200 | `~.` | wald | 0.029 | 1 |  | 0.0625 | 0.938 | ok |
| Fixed:GreedyDOptimal | 1000 | `~.` | wald | 0.032 | 1 |  | 0.0525 | 0.948 | ok |
| Fixed:GreedyDOptimal | 50 | `~1` | rand | 0.017 |  | 0.041 | 0.05 | 0.95 | ok |
| Fixed:GreedyDOptimal | 200 | `~1` | rand | 0 |  |  | 0.05 | 0.95 | ok |
| Fixed:GreedyDOptimal | 1000 | `~1` | rand | 0 |  |  | 0.05 | 0.95 | ok |
| Fixed:GreedyDOptimal | 50 | `~1` | wald | 0.033 | 1 | 0.041 | 0.1 | 0.9 | ok |
| Fixed:GreedyDOptimal | 200 | `~1` | wald | 0.029 | 1 |  | 0.0625 | 0.938 | ok |
| Fixed:GreedyDOptimal | 1000 | `~1` | wald | 0.032 | 1 |  | 0.0525 | 0.948 | ok |
| Fixed:GreedyDOptimal@0.2 | 50 | `~.` | rand | 0.004 |  | -0.064 | 0.05 | 0.95 | ok |
| Fixed:GreedyDOptimal@0.2 | 200 | `~.` | rand | 0.002 |  | -0.045 | 0.05 | 0.95 | ok |
| Fixed:GreedyDOptimal@0.2 | 1000 | `~.` | rand | 0 |  |  | 0.05 | 0.95 | ok |
| Fixed:GreedyDOptimal@0.2 | 50 | `~.` | wald | 0.018 | 1 | -0.064 | 0.1 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 200 | `~.` | wald | 0.028 | 1 | -0.045 | 0.1 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 1000 | `~.` | wald | 0.02 | 1 |  | 0.0625 | 0.938 | ok |
| Fixed:GreedyDOptimal@0.2 | 50 | `~1` | rand | 0.004 |  | -0.064 | 0.05 | 0.95 | ok |
| Fixed:GreedyDOptimal@0.2 | 200 | `~1` | rand | 0.002 |  | -0.045 | 0.05 | 0.95 | ok |
| Fixed:GreedyDOptimal@0.2 | 1000 | `~1` | rand | 0 |  |  | 0.05 | 0.95 | ok |
| Fixed:GreedyDOptimal@0.2 | 50 | `~1` | wald | 0.018 | 1 | -0.064 | 0.1 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 200 | `~1` | wald | 0.028 | 1 | -0.045 | 0.1 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 1000 | `~1` | wald | 0.02 | 1 |  | 0.0625 | 0.938 | ok |
| Fixed:iBCRD | 50 | `~.` | rand | 0.005 |  | 0.035 | 0.05 | 0.95 | ok |
| Fixed:iBCRD | 200 | `~.` | rand | 0.001 |  | -0.032 | 0.05 | 0.95 | ok |
| Fixed:iBCRD | 1000 | `~.` | rand | 0 |  |  | 0.05 | 0.95 | ok |
| Fixed:iBCRD | 50 | `~.` | wald | 0.041 | 0.999 | 0.035 | 0.1 | 0.9 | ok |
| Fixed:iBCRD | 200 | `~.` | wald | 0.041 | 1 | -0.032 | 0.0625 | 0.938 | ok |
| Fixed:iBCRD | 1000 | `~.` | wald | 0.047 | 1 |  | 0.0525 | 0.948 | ok |
| Fixed:iBCRD | 50 | `~1` | rand | 0.005 |  | 0.035 | 0.05 | 0.95 | ok |
| Fixed:iBCRD | 200 | `~1` | rand | 0.001 |  | -0.032 | 0.05 | 0.95 | ok |
| Fixed:iBCRD | 1000 | `~1` | rand | 0 |  |  | 0.05 | 0.95 | ok |
| Fixed:iBCRD | 50 | `~1` | wald | 0.041 | 0.999 | 0.035 | 0.1 | 0.9 | ok |
| Fixed:iBCRD | 200 | `~1` | wald | 0.041 | 1 | -0.032 | 0.0625 | 0.938 | ok |
| Fixed:iBCRD | 1000 | `~1` | wald | 0.047 | 1 |  | 0.0525 | 0.948 | ok |
| Fixed:iBCRD@0.2 | 50 | `~.` | rand | 0.003 |  | -0.067 | 0.05 | 0.95 | ok |
| Fixed:iBCRD@0.2 | 200 | `~.` | rand | 0.002 |  | -0.045 | 0.05 | 0.95 | ok |
| Fixed:iBCRD@0.2 | 1000 | `~.` | rand | 0 |  |  | 0.05 | 0.95 | ok |
| Fixed:iBCRD@0.2 | 50 | `~.` | wald | 0.038 | 0.999 | -0.067 | 0.1 | 0.9 | ok |
| Fixed:iBCRD@0.2 | 200 | `~.` | wald | 0.038 | 1 | -0.045 | 0.1 | 0.9 | ok |
| Fixed:iBCRD@0.2 | 1000 | `~.` | wald | 0.05 | 1 |  | 0.0625 | 0.938 | ok |
| Fixed:iBCRD@0.2 | 50 | `~1` | rand | 0.003 |  | -0.067 | 0.05 | 0.95 | ok |
| Fixed:iBCRD@0.2 | 200 | `~1` | rand | 0.002 |  | -0.045 | 0.05 | 0.95 | ok |
| Fixed:iBCRD@0.2 | 1000 | `~1` | rand | 0 |  |  | 0.05 | 0.95 | ok |
| Fixed:iBCRD@0.2 | 50 | `~1` | wald | 0.038 | 0.999 | -0.067 | 0.1 | 0.9 | ok |
| Fixed:iBCRD@0.2 | 200 | `~1` | wald | 0.038 | 1 | -0.045 | 0.1 | 0.9 | ok |
| Fixed:iBCRD@0.2 | 1000 | `~1` | wald | 0.05 | 1 |  | 0.0625 | 0.938 | ok |
| Fixed:MatchingGreedyPairSwitching | 50 | `~.` | rand | 0.016 |  | 0.036 | 0.05 | 0.95 | ok |
| Fixed:MatchingGreedyPairSwitching | 200 | `~.` | rand | 0 |  |  | 0.05 | 0.95 | ok |
| Fixed:MatchingGreedyPairSwitching | 1000 | `~.` | rand | 0 |  |  | 0.05 | 0.95 | ok |
| Fixed:MatchingGreedyPairSwitching | 50 | `~.` | wald | 0.027 | 1 | 0.036 | 0.1 | 0.9 | ok |
| Fixed:MatchingGreedyPairSwitching | 200 | `~.` | wald | 0.032 | 1 |  | 0.0625 | 0.938 | ok |
| Fixed:MatchingGreedyPairSwitching | 1000 | `~.` | wald | 0.025 | 1 |  | 0.0525 | 0.948 | ok |
| Fixed:MatchingGreedyPairSwitching | 50 | `~1` | rand | 0.016 |  | 0.036 | 0.05 | 0.95 | ok |
| Fixed:MatchingGreedyPairSwitching | 200 | `~1` | rand | 0 |  |  | 0.05 | 0.95 | ok |
| Fixed:MatchingGreedyPairSwitching | 1000 | `~1` | rand | 0 |  |  | 0.05 | 0.95 | ok |
| Fixed:MatchingGreedyPairSwitching | 50 | `~1` | wald | 0.027 | 1 | 0.036 | 0.1 | 0.9 | ok |
| Fixed:MatchingGreedyPairSwitching | 200 | `~1` | wald | 0.032 | 1 |  | 0.0625 | 0.938 | ok |
| Fixed:MatchingGreedyPairSwitching | 1000 | `~1` | wald | 0.025 | 1 |  | 0.0525 | 0.948 | ok |
| Fixed:Optimal | 50 | `~.` | wald | 0.022 | 1 | -0.064 | 0.1 | 0.9 | ok |
| Fixed:Optimal | 200 | `~.` | wald | 0.033 | 1 |  | 0.0625 | 0.938 | ok |
| Fixed:Optimal | 1000 | `~.` | wald | 0.022 | 1 |  | 0.0525 | 0.948 | ok |
| Fixed:Optimal | 50 | `~1` | wald | 0.022 | 1 | -0.064 | 0.1 | 0.9 | ok |
| Fixed:Optimal | 200 | `~1` | wald | 0.033 | 1 |  | 0.0625 | 0.938 | ok |
| Fixed:Optimal | 1000 | `~1` | wald | 0.022 | 1 |  | 0.0525 | 0.948 | ok |
| Fixed:Optimal@0.2 | 50 | `~.` | wald | 0.031 | 1 | -0.051 | 0.1 | 0.9 | ok |
| Fixed:Optimal@0.2 | 200 | `~.` | wald | 0.027 | 1 |  | 0.1 | 0.9 | ok |
| Fixed:Optimal@0.2 | 1000 | `~.` | wald | 0.024 | 1 |  | 0.0625 | 0.938 | ok |
| Fixed:Optimal@0.2 | 50 | `~1` | wald | 0.031 | 1 | -0.051 | 0.1 | 0.9 | ok |
| Fixed:Optimal@0.2 | 200 | `~1` | wald | 0.027 | 1 |  | 0.1 | 0.9 | ok |
| Fixed:Optimal@0.2 | 1000 | `~1` | wald | 0.024 | 1 |  | 0.0625 | 0.938 | ok |
| Fixed:OptimalBlocks | 50 | `~.` | rand | 0.009 |  | -0.04 | 0.05 | 0.95 | ok |
| Fixed:OptimalBlocks | 200 | `~.` | rand | 0.001 |  | -0.032 | 0.05 | 0.95 | ok |
| Fixed:OptimalBlocks | 1000 | `~.` | rand | 0 |  |  | 0.05 | 0.95 | ok |
| Fixed:OptimalBlocks | 50 | `~.` | wald | 0.033 | 1 | -0.04 | 0.1 | 0.9 | ok |
| Fixed:OptimalBlocks | 200 | `~.` | wald | 0.034 | 1 | -0.032 | 0.0625 | 0.938 | ok |
| Fixed:OptimalBlocks | 1000 | `~.` | wald | 0.029 | 1 |  | 0.0525 | 0.948 | ok |
| Fixed:OptimalBlocks | 50 | `~1` | rand | 0.009 |  | -0.04 | 0.05 | 0.95 | ok |
| Fixed:OptimalBlocks | 200 | `~1` | rand | 0.001 |  | -0.032 | 0.05 | 0.95 | ok |
| Fixed:OptimalBlocks | 1000 | `~1` | rand | 0 |  |  | 0.05 | 0.95 | ok |
| Fixed:OptimalBlocks | 50 | `~1` | wald | 0.033 | 1 | -0.04 | 0.1 | 0.9 | ok |
| Fixed:OptimalBlocks | 200 | `~1` | wald | 0.034 | 1 | -0.032 | 0.0625 | 0.938 | ok |
| Fixed:OptimalBlocks | 1000 | `~1` | wald | 0.029 | 1 |  | 0.0525 | 0.948 | ok |
| Fixed:OptimalBlocks@0.2 | 50 | `~.` | rand | 0.005 |  | -0.045 | 0.05 | 0.95 | ok |
| Fixed:OptimalBlocks@0.2 | 200 | `~.` | rand | 0.001 |  | -0.032 | 0.05 | 0.95 | ok |
| Fixed:OptimalBlocks@0.2 | 1000 | `~.` | rand | 0 |  |  | 0.05 | 0.95 | ok |
| Fixed:OptimalBlocks@0.2 | 50 | `~.` | wald | 0.034 | 0.999 | -0.045 | 0.1 | 0.9 | ok |
| Fixed:OptimalBlocks@0.2 | 200 | `~.` | wald | 0.035 | 1 | -0.032 | 0.1 | 0.9 | ok |
| Fixed:OptimalBlocks@0.2 | 1000 | `~.` | wald | 0.036 | 1 |  | 0.0625 | 0.938 | ok |
| Fixed:OptimalBlocks@0.2 | 50 | `~1` | rand | 0.005 |  | -0.045 | 0.05 | 0.95 | ok |
| Fixed:OptimalBlocks@0.2 | 200 | `~1` | rand | 0.001 |  | -0.032 | 0.05 | 0.95 | ok |
| Fixed:OptimalBlocks@0.2 | 1000 | `~1` | rand | 0 |  |  | 0.05 | 0.95 | ok |
| Fixed:OptimalBlocks@0.2 | 50 | `~1` | wald | 0.034 | 0.999 | -0.045 | 0.1 | 0.9 | ok |
| Fixed:OptimalBlocks@0.2 | 200 | `~1` | wald | 0.035 | 1 | -0.032 | 0.1 | 0.9 | ok |
| Fixed:OptimalBlocks@0.2 | 1000 | `~1` | wald | 0.036 | 1 |  | 0.0625 | 0.938 | ok |
| Fixed:Rerandomization | 50 | `~.` | rand | 0.013 |  | 0.0039 | 0.05 | 0.95 | ok |
| Fixed:Rerandomization | 200 | `~.` | rand | 0.001 |  | 0.032 | 0.05 | 0.95 | ok |
| Fixed:Rerandomization | 1000 | `~.` | rand | 0 |  |  | 0.05 | 0.95 | ok |
| Fixed:Rerandomization | 50 | `~.` | wald | 0.03 | 1 | 0.0039 | 0.1 | 0.9 | ok |
| Fixed:Rerandomization | 200 | `~.` | wald | 0.038 | 1 | 0.032 | 0.0625 | 0.938 | ok |
| Fixed:Rerandomization | 1000 | `~.` | wald | 0.04 | 1 |  | 0.0525 | 0.948 | ok |
| Fixed:Rerandomization | 50 | `~1` | rand | 0.013 |  | 0.0039 | 0.05 | 0.95 | ok |
| Fixed:Rerandomization | 200 | `~1` | rand | 0.001 |  | 0.032 | 0.05 | 0.95 | ok |
| Fixed:Rerandomization | 1000 | `~1` | rand | 0 |  |  | 0.05 | 0.95 | ok |
| Fixed:Rerandomization | 50 | `~1` | wald | 0.03 | 1 | 0.0039 | 0.1 | 0.9 | ok |
| Fixed:Rerandomization | 200 | `~1` | wald | 0.038 | 1 | 0.032 | 0.0625 | 0.938 | ok |
| Fixed:Rerandomization | 1000 | `~1` | wald | 0.04 | 1 |  | 0.0525 | 0.948 | ok |
| Fixed:Rerandomization@0.2 | 50 | `~.` | rand | 0.003 |  | -0.093 | 0.05 | 0.95 | ok |
| Fixed:Rerandomization@0.2 | 200 | `~.` | rand | 0 |  |  | 0.05 | 0.95 | ok |
| Fixed:Rerandomization@0.2 | 1000 | `~.` | rand | 0 |  |  | 0.05 | 0.95 | ok |
| Fixed:Rerandomization@0.2 | 50 | `~.` | wald | 0.03 | 0.999 | -0.093 | 0.1 | 0.9 | ok |
| Fixed:Rerandomization@0.2 | 200 | `~.` | wald | 0.029 | 1 |  | 0.1 | 0.9 | ok |
| Fixed:Rerandomization@0.2 | 1000 | `~.` | wald | 0.042 | 1 |  | 0.0625 | 0.938 | ok |
| Fixed:Rerandomization@0.2 | 50 | `~1` | rand | 0.003 |  | -0.093 | 0.05 | 0.95 | ok |
| Fixed:Rerandomization@0.2 | 200 | `~1` | rand | 0 |  |  | 0.05 | 0.95 | ok |
| Fixed:Rerandomization@0.2 | 1000 | `~1` | rand | 0 |  |  | 0.05 | 0.95 | ok |
| Fixed:Rerandomization@0.2 | 50 | `~1` | wald | 0.03 | 0.999 | -0.093 | 0.1 | 0.9 | ok |
| Fixed:Rerandomization@0.2 | 200 | `~1` | wald | 0.029 | 1 |  | 0.1 | 0.9 | ok |
| Fixed:Rerandomization@0.2 | 1000 | `~1` | wald | 0.042 | 1 |  | 0.0625 | 0.938 | ok |
| SeqOneByOne:Atkinson | 50 | `~.` | rand | 0.011 |  | 0.011 | 0.05 | 0.95 | ok |
| SeqOneByOne:Atkinson | 200 | `~.` | rand | 0 |  |  | 0.05 | 0.95 | ok |
| SeqOneByOne:Atkinson | 1000 | `~.` | rand | 0 |  |  | 0.05 | 0.95 | ok |
| SeqOneByOne:Atkinson | 50 | `~.` | wald | 0.026 | 1 | 0.011 | 0.1 | 0.9 | ok |
| SeqOneByOne:Atkinson | 200 | `~.` | wald | 0.02 | 1 |  | 0.0625 | 0.938 | ok |
| SeqOneByOne:Atkinson | 1000 | `~.` | wald | 0.024 | 1 |  | 0.0525 | 0.948 | ok |
| SeqOneByOne:Atkinson | 50 | `~1` | rand | 0.011 |  | 0.011 | 0.05 | 0.95 | ok |
| SeqOneByOne:Atkinson | 200 | `~1` | rand | 0 |  |  | 0.05 | 0.95 | ok |
| SeqOneByOne:Atkinson | 1000 | `~1` | rand | 0 |  |  | 0.05 | 0.95 | ok |
| SeqOneByOne:Atkinson | 50 | `~1` | wald | 0.026 | 1 | 0.011 | 0.1 | 0.9 | ok |
| SeqOneByOne:Atkinson | 200 | `~1` | wald | 0.02 | 1 |  | 0.0625 | 0.938 | ok |
| SeqOneByOne:Atkinson | 1000 | `~1` | wald | 0.024 | 1 |  | 0.0525 | 0.948 | ok |
| SeqOneByOne:Bernoulli | 50 | `~.` | rand | 0.01 |  | 0 | 0.05 | 0.95 | ok |
| SeqOneByOne:Bernoulli | 200 | `~.` | rand | 0 |  |  | 0.05 | 0.95 | ok |
| SeqOneByOne:Bernoulli | 1000 | `~.` | rand | 0 |  |  | 0.05 | 0.95 | ok |
| SeqOneByOne:Bernoulli | 50 | `~.` | wald | 0.049 | 1 | 0 | 0.1 | 0.9 | ok |
| SeqOneByOne:Bernoulli | 200 | `~.` | wald | 0.049 | 1 |  | 0.0625 | 0.938 | ok |
| SeqOneByOne:Bernoulli | 1000 | `~.` | wald | 0.055 | 1 |  | 0.0525 | 0.948 | ok |
| SeqOneByOne:Bernoulli | 50 | `~1` | rand | 0.01 |  | 0 | 0.05 | 0.95 | ok |
| SeqOneByOne:Bernoulli | 200 | `~1` | rand | 0 |  |  | 0.05 | 0.95 | ok |
| SeqOneByOne:Bernoulli | 1000 | `~1` | rand | 0 |  |  | 0.05 | 0.95 | ok |
| SeqOneByOne:Bernoulli | 50 | `~1` | wald | 0.049 | 1 | 0 | 0.1 | 0.9 | ok |
| SeqOneByOne:Bernoulli | 200 | `~1` | wald | 0.049 | 1 |  | 0.0625 | 0.938 | ok |
| SeqOneByOne:Bernoulli | 1000 | `~1` | wald | 0.055 | 1 |  | 0.0525 | 0.948 | ok |
| SeqOneByOne:Bernoulli@0.2 | 50 | `~.` | rand | 0.006 |  | -0.091 | 0.05 | 0.95 | ok |
| SeqOneByOne:Bernoulli@0.2 | 200 | `~.` | rand | 0.007 |  | -0.06 | 0.05 | 0.95 | ok |
| SeqOneByOne:Bernoulli@0.2 | 1000 | `~.` | rand | 0 |  |  | 0.05 | 0.95 | ok |
| SeqOneByOne:Bernoulli@0.2 | 50 | `~.` | wald | 0.048 | 0.999 | -0.091 | 0.1 | 0.9 | ok |
| SeqOneByOne:Bernoulli@0.2 | 200 | `~.` | wald | 0.054 | 1 | -0.06 | 0.1 | 0.9 | ok |
| SeqOneByOne:Bernoulli@0.2 | 1000 | `~.` | wald | 0.044 | 1 |  | 0.0625 | 0.938 | ok |
| SeqOneByOne:Bernoulli@0.2 | 50 | `~1` | rand | 0.006 |  | -0.091 | 0.05 | 0.95 | ok |
| SeqOneByOne:Bernoulli@0.2 | 200 | `~1` | rand | 0.007 |  | -0.06 | 0.05 | 0.95 | ok |
| SeqOneByOne:Bernoulli@0.2 | 1000 | `~1` | rand | 0 |  |  | 0.05 | 0.95 | ok |
| SeqOneByOne:Bernoulli@0.2 | 50 | `~1` | wald | 0.048 | 0.999 | -0.091 | 0.1 | 0.9 | ok |
| SeqOneByOne:Bernoulli@0.2 | 200 | `~1` | wald | 0.054 | 1 | -0.06 | 0.1 | 0.9 | ok |
| SeqOneByOne:Bernoulli@0.2 | 1000 | `~1` | wald | 0.044 | 1 |  | 0.0625 | 0.938 | ok |
| SeqOneByOne:Efron | 50 | `~.` | rand | 0.004 |  | 0.036 | 0.05 | 0.95 | ok |
| SeqOneByOne:Efron | 200 | `~.` | rand | 0 |  |  | 0.05 | 0.95 | ok |
| SeqOneByOne:Efron | 1000 | `~.` | rand | 0 |  |  | 0.05 | 0.95 | ok |
| SeqOneByOne:Efron | 50 | `~.` | wald | 0.048 | 1 | 0.036 | 0.1 | 0.9 | ok |
| SeqOneByOne:Efron | 200 | `~.` | wald | 0.047 | 1 |  | 0.0625 | 0.938 | ok |
| SeqOneByOne:Efron | 1000 | `~.` | wald | 0.043 | 1 |  | 0.0525 | 0.948 | ok |
| SeqOneByOne:Efron | 50 | `~1` | rand | 0.004 |  | 0.036 | 0.05 | 0.95 | ok |
| SeqOneByOne:Efron | 200 | `~1` | rand | 0 |  |  | 0.05 | 0.95 | ok |
| SeqOneByOne:Efron | 1000 | `~1` | rand | 0 |  |  | 0.05 | 0.95 | ok |
| SeqOneByOne:Efron | 50 | `~1` | wald | 0.048 | 1 | 0.036 | 0.1 | 0.9 | ok |
| SeqOneByOne:Efron | 200 | `~1` | wald | 0.047 | 1 |  | 0.0625 | 0.938 | ok |
| SeqOneByOne:Efron | 1000 | `~1` | wald | 0.043 | 1 |  | 0.0525 | 0.948 | ok |
| SeqOneByOne:iBCRD | 50 | `~.` | rand | 0.008 |  | 0.014 | 0.05 | 0.95 | ok |
| SeqOneByOne:iBCRD | 200 | `~.` | rand | 0.002 |  | 0 | 0.05 | 0.95 | ok |
| SeqOneByOne:iBCRD | 1000 | `~.` | rand | 0 |  |  | 0.05 | 0.95 | ok |
| SeqOneByOne:iBCRD | 50 | `~.` | wald | 0.047 | 1 | 0.014 | 0.1 | 0.9 | ok |
| SeqOneByOne:iBCRD | 200 | `~.` | wald | 0.049 | 1 | 0 | 0.0625 | 0.938 | ok |
| SeqOneByOne:iBCRD | 1000 | `~.` | wald | 0.052 | 1 |  | 0.0525 | 0.948 | ok |
| SeqOneByOne:iBCRD | 50 | `~1` | rand | 0.008 |  | 0.014 | 0.05 | 0.95 | ok |
| SeqOneByOne:iBCRD | 200 | `~1` | rand | 0.002 |  | 0 | 0.05 | 0.95 | ok |
| SeqOneByOne:iBCRD | 1000 | `~1` | rand | 0 |  |  | 0.05 | 0.95 | ok |
| SeqOneByOne:iBCRD | 50 | `~1` | wald | 0.047 | 1 | 0.014 | 0.1 | 0.9 | ok |
| SeqOneByOne:iBCRD | 200 | `~1` | wald | 0.049 | 1 | 0 | 0.0625 | 0.938 | ok |
| SeqOneByOne:iBCRD | 1000 | `~1` | wald | 0.052 | 1 |  | 0.0525 | 0.948 | ok |
| SeqOneByOne:iBCRD@0.2 | 50 | `~.` | rand | 0.005 |  | -0.11 | 0.05 | 0.95 | ok |
| SeqOneByOne:iBCRD@0.2 | 200 | `~.` | rand | 0.008 |  | -0.045 | 0.05 | 0.95 | ok |
| SeqOneByOne:iBCRD@0.2 | 1000 | `~.` | rand | 0 |  |  | 0.05 | 0.95 | ok |
| SeqOneByOne:iBCRD@0.2 | 50 | `~.` | wald | 0.07 | 0.999 | -0.11 | 0.1 | 0.9 | ok |
| SeqOneByOne:iBCRD@0.2 | 200 | `~.` | wald | 0.043 | 1 | -0.045 | 0.1 | 0.9 | ok |
| SeqOneByOne:iBCRD@0.2 | 1000 | `~.` | wald | 0.047 | 1 |  | 0.0625 | 0.938 | ok |
| SeqOneByOne:iBCRD@0.2 | 50 | `~1` | rand | 0.005 |  | -0.11 | 0.05 | 0.95 | ok |
| SeqOneByOne:iBCRD@0.2 | 200 | `~1` | rand | 0.008 |  | -0.045 | 0.05 | 0.95 | ok |
| SeqOneByOne:iBCRD@0.2 | 1000 | `~1` | rand | 0 |  |  | 0.05 | 0.95 | ok |
| SeqOneByOne:iBCRD@0.2 | 50 | `~1` | wald | 0.07 | 0.999 | -0.11 | 0.1 | 0.9 | ok |
| SeqOneByOne:iBCRD@0.2 | 200 | `~1` | wald | 0.043 | 1 | -0.045 | 0.1 | 0.9 | ok |
| SeqOneByOne:iBCRD@0.2 | 1000 | `~1` | wald | 0.047 | 1 |  | 0.0625 | 0.938 | ok |
| SeqOneByOne:KK14 | 50 | `~.` | rand | 0.017 |  | -0.044 | 0.05 | 0.95 | ok |
| SeqOneByOne:KK14 | 200 | `~.` | rand | 0.001 |  | -0.032 | 0.05 | 0.95 | ok |
| SeqOneByOne:KK14 | 1000 | `~.` | rand | 0 |  |  | 0.05 | 0.95 | ok |
| SeqOneByOne:KK14 | 50 | `~.` | wald | 0.04 | 1 | -0.044 | 0.1 | 0.9 | ok |
| SeqOneByOne:KK14 | 200 | `~.` | wald | 0.03 | 1 | -0.032 | 0.0625 | 0.938 | ok |
| SeqOneByOne:KK14 | 1000 | `~.` | wald | 0.036 | 1 |  | 0.0525 | 0.948 | ok |
| SeqOneByOne:KK14 | 50 | `~1` | rand | 0.017 |  | -0.044 | 0.05 | 0.95 | ok |
| SeqOneByOne:KK14 | 200 | `~1` | rand | 0.001 |  | -0.032 | 0.05 | 0.95 | ok |
| SeqOneByOne:KK14 | 1000 | `~1` | rand | 0 |  |  | 0.05 | 0.95 | ok |
| SeqOneByOne:KK14 | 50 | `~1` | wald | 0.04 | 1 | -0.044 | 0.1 | 0.9 | ok |
| SeqOneByOne:KK14 | 200 | `~1` | wald | 0.03 | 1 | -0.032 | 0.0625 | 0.938 | ok |
| SeqOneByOne:KK14 | 1000 | `~1` | wald | 0.036 | 1 |  | 0.0525 | 0.948 | ok |
| SeqOneByOne:KK21 | 50 | `~.` | rand | 0.013 |  | -0.017 | 0.05 | 0.95 | ok |
| SeqOneByOne:KK21 | 200 | `~.` | rand | 0 |  |  | 0.05 | 0.95 | ok |
| SeqOneByOne:KK21 | 1000 | `~.` | rand | 0 |  |  | 0.05 | 0.95 | ok |
| SeqOneByOne:KK21 | 50 | `~.` | wald | 0.021 | 1 | -0.017 | 0.1 | 0.9 | ok |
| SeqOneByOne:KK21 | 200 | `~.` | wald | 0.034 | 1 |  | 0.0625 | 0.938 | ok |
| SeqOneByOne:KK21 | 1000 | `~.` | wald | 0.031 | 1 |  | 0.0525 | 0.948 | ok |
| SeqOneByOne:KK21 | 50 | `~1` | rand | 0.013 |  | -0.017 | 0.05 | 0.95 | ok |
| SeqOneByOne:KK21 | 200 | `~1` | rand | 0 |  |  | 0.05 | 0.95 | ok |
| SeqOneByOne:KK21 | 1000 | `~1` | rand | 0 |  |  | 0.05 | 0.95 | ok |
| SeqOneByOne:KK21 | 50 | `~1` | wald | 0.021 | 1 | -0.017 | 0.1 | 0.9 | ok |
| SeqOneByOne:KK21 | 200 | `~1` | wald | 0.034 | 1 |  | 0.0625 | 0.938 | ok |
| SeqOneByOne:KK21 | 1000 | `~1` | wald | 0.031 | 1 |  | 0.0525 | 0.948 | ok |
| SeqOneByOne:KK21stepwise | 50 | `~.` | rand | 0.015 |  | -0.028 | 0.05 | 0.95 | ok |
| SeqOneByOne:KK21stepwise | 200 | `~.` | rand | 0 |  |  | 0.05 | 0.95 | ok |
| SeqOneByOne:KK21stepwise | 1000 | `~.` | rand | 0 |  |  | 0.05 | 0.95 | ok |
| SeqOneByOne:KK21stepwise | 50 | `~.` | wald | 0.035 | 1 | -0.028 | 0.1 | 0.9 | ok |
| SeqOneByOne:KK21stepwise | 200 | `~.` | wald | 0.018 | 1 |  | 0.0625 | 0.938 | ok |
| SeqOneByOne:KK21stepwise | 1000 | `~.` | wald | 0.028 | 1 |  | 0.0525 | 0.948 | ok |
| SeqOneByOne:KK21stepwise | 50 | `~1` | rand | 0.015 |  | -0.028 | 0.05 | 0.95 | ok |
| SeqOneByOne:KK21stepwise | 200 | `~1` | rand | 0 |  |  | 0.05 | 0.95 | ok |
| SeqOneByOne:KK21stepwise | 1000 | `~1` | rand | 0 |  |  | 0.05 | 0.95 | ok |
| SeqOneByOne:KK21stepwise | 50 | `~1` | wald | 0.035 | 1 | -0.028 | 0.1 | 0.9 | ok |
| SeqOneByOne:KK21stepwise | 200 | `~1` | wald | 0.018 | 1 |  | 0.0625 | 0.938 | ok |
| SeqOneByOne:KK21stepwise | 1000 | `~1` | wald | 0.028 | 1 |  | 0.0525 | 0.948 | ok |
| SeqOneByOne:PocockSimon | 50 | `~.` | rand | 0.007 |  | 0.0052 | 0.05 | 0.95 | ok |
| SeqOneByOne:PocockSimon | 200 | `~.` | rand | 0 |  |  | 0.05 | 0.95 | ok |
| SeqOneByOne:PocockSimon | 1000 | `~.` | rand | 0 |  |  | 0.05 | 0.95 | ok |
| SeqOneByOne:PocockSimon | 50 | `~.` | wald | 0.046 | 1 | 0.0052 | 0.1 | 0.9 | ok |
| SeqOneByOne:PocockSimon | 200 | `~.` | wald | 0.053 | 1 |  | 0.0625 | 0.938 | ok |
| SeqOneByOne:PocockSimon | 1000 | `~.` | wald | 0.047 | 1 |  | 0.0525 | 0.948 | ok |
| SeqOneByOne:PocockSimon | 50 | `~1` | rand | 0.007 |  | 0.0052 | 0.05 | 0.95 | ok |
| SeqOneByOne:PocockSimon | 200 | `~1` | rand | 0 |  |  | 0.05 | 0.95 | ok |
| SeqOneByOne:PocockSimon | 1000 | `~1` | rand | 0 |  |  | 0.05 | 0.95 | ok |
| SeqOneByOne:PocockSimon | 50 | `~1` | wald | 0.046 | 1 | 0.0052 | 0.1 | 0.9 | ok |
| SeqOneByOne:PocockSimon | 200 | `~1` | wald | 0.053 | 1 |  | 0.0625 | 0.938 | ok |
| SeqOneByOne:PocockSimon | 1000 | `~1` | wald | 0.047 | 1 |  | 0.0525 | 0.948 | ok |
| SeqOneByOne:RandomBlockSize | 50 | `~.` | rand | 0.013 |  | 0.024 | 0.05 | 0.95 | ok |
| SeqOneByOne:RandomBlockSize | 200 | `~.` | rand | 0.001 |  | 0.032 | 0.05 | 0.95 | ok |
| SeqOneByOne:RandomBlockSize | 1000 | `~.` | rand | 0 |  |  | 0.05 | 0.95 | ok |
| SeqOneByOne:RandomBlockSize | 50 | `~.` | wald | 0.051 | 1 | 0.024 | 0.1 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize | 200 | `~.` | wald | 0.047 | 1 | 0.032 | 0.0625 | 0.938 | ok |
| SeqOneByOne:RandomBlockSize | 1000 | `~.` | wald | 0.046 | 1 |  | 0.0525 | 0.948 | ok |
| SeqOneByOne:RandomBlockSize | 50 | `~1` | rand | 0.013 |  | 0.024 | 0.05 | 0.95 | ok |
| SeqOneByOne:RandomBlockSize | 200 | `~1` | rand | 0.001 |  | 0.032 | 0.05 | 0.95 | ok |
| SeqOneByOne:RandomBlockSize | 1000 | `~1` | rand | 0 |  |  | 0.05 | 0.95 | ok |
| SeqOneByOne:RandomBlockSize | 50 | `~1` | wald | 0.051 | 1 | 0.024 | 0.1 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize | 200 | `~1` | wald | 0.047 | 1 | 0.032 | 0.0625 | 0.938 | ok |
| SeqOneByOne:RandomBlockSize | 1000 | `~1` | wald | 0.046 | 1 |  | 0.0525 | 0.948 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | `~.` | rand | 0.004 |  | -0.09 | 0.05 | 0.95 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | `~.` | rand | 0.003 |  | -0.055 | 0.05 | 0.95 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 1000 | `~.` | rand | 0 |  |  | 0.05 | 0.95 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | `~.` | wald | 0.038 | 0.998 | -0.09 | 0.1 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | `~.` | wald | 0.055 | 1 | -0.055 | 0.1 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 1000 | `~.` | wald | 0.058 | 1 |  | 0.0625 | 0.938 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | `~1` | rand | 0.004 |  | -0.09 | 0.05 | 0.95 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | `~1` | rand | 0.003 |  | -0.055 | 0.05 | 0.95 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 1000 | `~1` | rand | 0 |  |  | 0.05 | 0.95 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | `~1` | wald | 0.038 | 0.998 | -0.09 | 0.1 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | `~1` | wald | 0.055 | 1 | -0.055 | 0.1 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 1000 | `~1` | wald | 0.058 | 1 |  | 0.0625 | 0.938 | ok |
| SeqOneByOne:SPBR | 50 | `~.` | rand | 0.01 |  | -0.047 | 0.05 | 0.95 | ok |
| SeqOneByOne:SPBR | 200 | `~.` | rand | 0.003 |  | 0.055 | 0.05 | 0.95 | ok |
| SeqOneByOne:SPBR | 1000 | `~.` | rand | 0 |  |  | 0.05 | 0.95 | ok |
| SeqOneByOne:SPBR | 50 | `~.` | wald | 0.042 | 1 | -0.047 | 0.1 | 0.9 | ok |
| SeqOneByOne:SPBR | 200 | `~.` | wald | 0.031 | 1 | 0.055 | 0.0625 | 0.938 | ok |
| SeqOneByOne:SPBR | 1000 | `~.` | wald | 0.031 | 1 |  | 0.0525 | 0.948 | ok |
| SeqOneByOne:SPBR | 50 | `~1` | rand | 0.01 |  | -0.047 | 0.05 | 0.95 | ok |
| SeqOneByOne:SPBR | 200 | `~1` | rand | 0.003 |  | 0.055 | 0.05 | 0.95 | ok |
| SeqOneByOne:SPBR | 1000 | `~1` | rand | 0 |  |  | 0.05 | 0.95 | ok |
| SeqOneByOne:SPBR | 50 | `~1` | wald | 0.042 | 1 | -0.047 | 0.1 | 0.9 | ok |
| SeqOneByOne:SPBR | 200 | `~1` | wald | 0.031 | 1 | 0.055 | 0.0625 | 0.938 | ok |
| SeqOneByOne:SPBR | 1000 | `~1` | wald | 0.031 | 1 |  | 0.0525 | 0.948 | ok |
| SeqOneByOne:SPBR@0.2 | 50 | `~.` | rand | 0.003 |  | -0.14 | 0.05 | 0.95 | ok |
| SeqOneByOne:SPBR@0.2 | 200 | `~.` | rand | 0.009 |  | -0.074 | 0.05 | 0.95 | ok |
| SeqOneByOne:SPBR@0.2 | 1000 | `~.` | rand | 0 |  |  | 0.05 | 0.95 | ok |
| SeqOneByOne:SPBR@0.2 | 50 | `~.` | wald | 0.042 | 1 | -0.14 | 0.1 | 0.9 | ok |
| SeqOneByOne:SPBR@0.2 | 200 | `~.` | wald | 0.05 | 0.999 | -0.074 | 0.1 | 0.9 | ok |
| SeqOneByOne:SPBR@0.2 | 1000 | `~.` | wald | 0.046 | 1 |  | 0.0625 | 0.938 | ok |
| SeqOneByOne:SPBR@0.2 | 50 | `~1` | rand | 0.003 |  | -0.14 | 0.05 | 0.95 | ok |
| SeqOneByOne:SPBR@0.2 | 200 | `~1` | rand | 0.009 |  | -0.074 | 0.05 | 0.95 | ok |
| SeqOneByOne:SPBR@0.2 | 1000 | `~1` | rand | 0 |  |  | 0.05 | 0.95 | ok |
| SeqOneByOne:SPBR@0.2 | 50 | `~1` | wald | 0.042 | 1 | -0.14 | 0.1 | 0.9 | ok |
| SeqOneByOne:SPBR@0.2 | 200 | `~1` | wald | 0.05 | 0.999 | -0.074 | 0.1 | 0.9 | ok |
| SeqOneByOne:SPBR@0.2 | 1000 | `~1` | wald | 0.046 | 1 |  | 0.0625 | 0.938 | ok |
| SeqOneByOne:Urn | 50 | `~.` | rand | 0.009 |  | 0.07 | 0.05 | 0.95 | ok |
| SeqOneByOne:Urn | 200 | `~.` | rand | 0 |  |  | 0.05 | 0.95 | ok |
| SeqOneByOne:Urn | 1000 | `~.` | rand | 0 |  |  | 0.05 | 0.95 | ok |
| SeqOneByOne:Urn | 50 | `~.` | wald | 0.057 | 1 | 0.07 | 0.1 | 0.9 | ok |
| SeqOneByOne:Urn | 200 | `~.` | wald | 0.056 | 1 |  | 0.0625 | 0.938 | ok |
| SeqOneByOne:Urn | 1000 | `~.` | wald | 0.049 | 1 |  | 0.0525 | 0.948 | ok |
| SeqOneByOne:Urn | 50 | `~1` | rand | 0.009 |  | 0.07 | 0.05 | 0.95 | ok |
| SeqOneByOne:Urn | 200 | `~1` | rand | 0 |  |  | 0.05 | 0.95 | ok |
| SeqOneByOne:Urn | 1000 | `~1` | rand | 0 |  |  | 0.05 | 0.95 | ok |
| SeqOneByOne:Urn | 50 | `~1` | wald | 0.057 | 1 | 0.07 | 0.1 | 0.9 | ok |
| SeqOneByOne:Urn | 200 | `~1` | wald | 0.056 | 1 |  | 0.0625 | 0.938 | ok |
| SeqOneByOne:Urn | 1000 | `~1` | wald | 0.049 | 1 |  | 0.0525 | 0.948 | ok |

Power effects: 768 cells (0 failing coverage).

| design | n | effect | formula | procedure | power | coverage of the true estimand | coverage level | verdict |
|---|---|---|---|---|---|---|---|---|
| Fixed:Bernoulli | 50 | power20 | `~.` | rand | 0.042 |  |  | reported only |
| Fixed:Bernoulli | 200 | power20 | `~.` | rand | 0.006 |  |  | reported only |
| Fixed:Bernoulli | 50 | power50 | `~.` | rand | 0.136 |  |  | reported only |
| Fixed:Bernoulli | 200 | power50 | `~.` | rand | 0.024 |  |  | reported only |
| Fixed:Bernoulli | 50 | power80 | `~.` | rand | 0.298 |  |  | reported only |
| Fixed:Bernoulli | 200 | power80 | `~.` | rand | 0.074 |  |  | reported only |
| Fixed:Bernoulli | 50 | power20 | `~.` | wald | 0.142 | 0.998 |  | reported only |
| Fixed:Bernoulli | 200 | power20 | `~.` | wald | 0.164 | 1 |  | reported only |
| Fixed:Bernoulli | 50 | power50 | `~.` | wald | 0.338 | 0.99 |  | reported only |
| Fixed:Bernoulli | 200 | power50 | `~.` | wald | 0.436 | 1 |  | reported only |
| Fixed:Bernoulli | 50 | power80 | `~.` | wald | 0.592 | 0.958 |  | reported only |
| Fixed:Bernoulli | 200 | power80 | `~.` | wald | 0.682 | 1 |  | reported only |
| Fixed:Bernoulli | 50 | power20 | `~1` | rand | 0.042 |  |  | reported only |
| Fixed:Bernoulli | 200 | power20 | `~1` | rand | 0.006 |  |  | reported only |
| Fixed:Bernoulli | 50 | power50 | `~1` | rand | 0.136 |  |  | reported only |
| Fixed:Bernoulli | 200 | power50 | `~1` | rand | 0.024 |  |  | reported only |
| Fixed:Bernoulli | 50 | power80 | `~1` | rand | 0.298 |  |  | reported only |
| Fixed:Bernoulli | 200 | power80 | `~1` | rand | 0.074 |  |  | reported only |
| Fixed:Bernoulli | 50 | power20 | `~1` | wald | 0.142 | 0.998 |  | reported only |
| Fixed:Bernoulli | 200 | power20 | `~1` | wald | 0.164 | 1 |  | reported only |
| Fixed:Bernoulli | 50 | power50 | `~1` | wald | 0.338 | 0.99 |  | reported only |
| Fixed:Bernoulli | 200 | power50 | `~1` | wald | 0.436 | 1 |  | reported only |
| Fixed:Bernoulli | 50 | power80 | `~1` | wald | 0.592 | 0.958 |  | reported only |
| Fixed:Bernoulli | 200 | power80 | `~1` | wald | 0.682 | 1 |  | reported only |
| Fixed:Bernoulli@0.2 | 50 | power20 | `~.` | rand | 0.016 |  |  | reported only |
| Fixed:Bernoulli@0.2 | 200 | power20 | `~.` | rand | 0.004 |  |  | reported only |
| Fixed:Bernoulli@0.2 | 50 | power50 | `~.` | rand | 0.036 |  |  | reported only |
| Fixed:Bernoulli@0.2 | 200 | power50 | `~.` | rand | 0.026 |  |  | reported only |
| Fixed:Bernoulli@0.2 | 50 | power80 | `~.` | rand | 0.098 |  |  | reported only |
| Fixed:Bernoulli@0.2 | 200 | power80 | `~.` | rand | 0.066 |  |  | reported only |
| Fixed:Bernoulli@0.2 | 50 | power20 | `~.` | wald | 0.116 | 0.998 |  | reported only |
| Fixed:Bernoulli@0.2 | 200 | power20 | `~.` | wald | 0.116 | 1 |  | reported only |
| Fixed:Bernoulli@0.2 | 50 | power50 | `~.` | wald | 0.23 | 0.992 |  | reported only |
| Fixed:Bernoulli@0.2 | 200 | power50 | `~.` | wald | 0.254 | 1 |  | reported only |
| Fixed:Bernoulli@0.2 | 50 | power80 | `~.` | wald | 0.406 | 0.974 |  | reported only |
| Fixed:Bernoulli@0.2 | 200 | power80 | `~.` | wald | 0.438 | 1 |  | reported only |
| Fixed:Bernoulli@0.2 | 50 | power20 | `~1` | rand | 0.016 |  |  | reported only |
| Fixed:Bernoulli@0.2 | 200 | power20 | `~1` | rand | 0.004 |  |  | reported only |
| Fixed:Bernoulli@0.2 | 50 | power50 | `~1` | rand | 0.036 |  |  | reported only |
| Fixed:Bernoulli@0.2 | 200 | power50 | `~1` | rand | 0.026 |  |  | reported only |
| Fixed:Bernoulli@0.2 | 50 | power80 | `~1` | rand | 0.098 |  |  | reported only |
| Fixed:Bernoulli@0.2 | 200 | power80 | `~1` | rand | 0.066 |  |  | reported only |
| Fixed:Bernoulli@0.2 | 50 | power20 | `~1` | wald | 0.116 | 0.998 |  | reported only |
| Fixed:Bernoulli@0.2 | 200 | power20 | `~1` | wald | 0.116 | 1 |  | reported only |
| Fixed:Bernoulli@0.2 | 50 | power50 | `~1` | wald | 0.23 | 0.992 |  | reported only |
| Fixed:Bernoulli@0.2 | 200 | power50 | `~1` | wald | 0.254 | 1 |  | reported only |
| Fixed:Bernoulli@0.2 | 50 | power80 | `~1` | wald | 0.406 | 0.974 |  | reported only |
| Fixed:Bernoulli@0.2 | 200 | power80 | `~1` | wald | 0.438 | 1 |  | reported only |
| Fixed:BinaryMatch | 50 | power20 | `~.` | rand | 0.06 |  |  | reported only |
| Fixed:BinaryMatch | 200 | power20 | `~.` | rand | 0 |  |  | reported only |
| Fixed:BinaryMatch | 50 | power50 | `~.` | rand | 0.17 |  |  | reported only |
| Fixed:BinaryMatch | 200 | power50 | `~.` | rand | 0.016 |  |  | reported only |
| Fixed:BinaryMatch | 50 | power80 | `~.` | rand | 0.298 |  |  | reported only |
| Fixed:BinaryMatch | 200 | power80 | `~.` | rand | 0.064 |  |  | reported only |
| Fixed:BinaryMatch | 50 | power20 | `~.` | wald | 0.14 | 1 |  | reported only |
| Fixed:BinaryMatch | 200 | power20 | `~.` | wald | 0.134 | 1 |  | reported only |
| Fixed:BinaryMatch | 50 | power50 | `~.` | wald | 0.386 | 0.994 |  | reported only |
| Fixed:BinaryMatch | 200 | power50 | `~.` | wald | 0.386 | 1 |  | reported only |
| Fixed:BinaryMatch | 50 | power80 | `~.` | wald | 0.626 | 0.974 |  | reported only |
| Fixed:BinaryMatch | 200 | power80 | `~.` | wald | 0.68 | 1 |  | reported only |
| Fixed:BinaryMatch | 50 | power20 | `~1` | rand | 0.06 |  |  | reported only |
| Fixed:BinaryMatch | 200 | power20 | `~1` | rand | 0 |  |  | reported only |
| Fixed:BinaryMatch | 50 | power50 | `~1` | rand | 0.17 |  |  | reported only |
| Fixed:BinaryMatch | 200 | power50 | `~1` | rand | 0.016 |  |  | reported only |
| Fixed:BinaryMatch | 50 | power80 | `~1` | rand | 0.298 |  |  | reported only |
| Fixed:BinaryMatch | 200 | power80 | `~1` | rand | 0.064 |  |  | reported only |
| Fixed:BinaryMatch | 50 | power20 | `~1` | wald | 0.14 | 1 |  | reported only |
| Fixed:BinaryMatch | 200 | power20 | `~1` | wald | 0.134 | 1 |  | reported only |
| Fixed:BinaryMatch | 50 | power50 | `~1` | wald | 0.386 | 0.994 |  | reported only |
| Fixed:BinaryMatch | 200 | power50 | `~1` | wald | 0.386 | 1 |  | reported only |
| Fixed:BinaryMatch | 50 | power80 | `~1` | wald | 0.626 | 0.974 |  | reported only |
| Fixed:BinaryMatch | 200 | power80 | `~1` | wald | 0.68 | 1 |  | reported only |
| Fixed:Blocking | 50 | power20 | `~.` | rand | 0.042 |  |  | reported only |
| Fixed:Blocking | 200 | power20 | `~.` | rand | 0.004 |  |  | reported only |
| Fixed:Blocking | 50 | power50 | `~.` | rand | 0.156 |  |  | reported only |
| Fixed:Blocking | 200 | power50 | `~.` | rand | 0.016 |  |  | reported only |
| Fixed:Blocking | 50 | power80 | `~.` | rand | 0.342 |  |  | reported only |
| Fixed:Blocking | 200 | power80 | `~.` | rand | 0.046 |  |  | reported only |
| Fixed:Blocking | 50 | power20 | `~.` | wald | 0.132 | 0.992 |  | reported only |
| Fixed:Blocking | 200 | power20 | `~.` | wald | 0.144 | 1 |  | reported only |
| Fixed:Blocking | 50 | power50 | `~.` | wald | 0.35 | 0.982 |  | reported only |
| Fixed:Blocking | 200 | power50 | `~.` | wald | 0.392 | 1 |  | reported only |
| Fixed:Blocking | 50 | power80 | `~.` | wald | 0.618 | 0.964 |  | reported only |
| Fixed:Blocking | 200 | power80 | `~.` | wald | 0.664 | 1 |  | reported only |
| Fixed:Blocking | 50 | power20 | `~1` | rand | 0.042 |  |  | reported only |
| Fixed:Blocking | 200 | power20 | `~1` | rand | 0.004 |  |  | reported only |
| Fixed:Blocking | 50 | power50 | `~1` | rand | 0.156 |  |  | reported only |
| Fixed:Blocking | 200 | power50 | `~1` | rand | 0.016 |  |  | reported only |
| Fixed:Blocking | 50 | power80 | `~1` | rand | 0.342 |  |  | reported only |
| Fixed:Blocking | 200 | power80 | `~1` | rand | 0.046 |  |  | reported only |
| Fixed:Blocking | 50 | power20 | `~1` | wald | 0.132 | 0.992 |  | reported only |
| Fixed:Blocking | 200 | power20 | `~1` | wald | 0.144 | 1 |  | reported only |
| Fixed:Blocking | 50 | power50 | `~1` | wald | 0.35 | 0.982 |  | reported only |
| Fixed:Blocking | 200 | power50 | `~1` | wald | 0.392 | 1 |  | reported only |
| Fixed:Blocking | 50 | power80 | `~1` | wald | 0.618 | 0.964 |  | reported only |
| Fixed:Blocking | 200 | power80 | `~1` | wald | 0.664 | 1 |  | reported only |
| Fixed:Blocking@0.2 | 50 | power20 | `~.` | rand | 0.008 |  |  | reported only |
| Fixed:Blocking@0.2 | 200 | power20 | `~.` | rand | 0.006 |  |  | reported only |
| Fixed:Blocking@0.2 | 50 | power50 | `~.` | rand | 0.038 |  |  | reported only |
| Fixed:Blocking@0.2 | 200 | power50 | `~.` | rand | 0.018 |  |  | reported only |
| Fixed:Blocking@0.2 | 50 | power80 | `~.` | rand | 0.102 |  |  | reported only |
| Fixed:Blocking@0.2 | 200 | power80 | `~.` | rand | 0.064 |  |  | reported only |
| Fixed:Blocking@0.2 | 50 | power20 | `~.` | wald | 0.09 | 0.998 |  | reported only |
| Fixed:Blocking@0.2 | 200 | power20 | `~.` | wald | 0.098 | 1 |  | reported only |
| Fixed:Blocking@0.2 | 50 | power50 | `~.` | wald | 0.208 | 0.996 |  | reported only |
| Fixed:Blocking@0.2 | 200 | power50 | `~.` | wald | 0.246 | 1 |  | reported only |
| Fixed:Blocking@0.2 | 50 | power80 | `~.` | wald | 0.374 | 0.99 |  | reported only |
| Fixed:Blocking@0.2 | 200 | power80 | `~.` | wald | 0.466 | 1 |  | reported only |
| Fixed:Blocking@0.2 | 50 | power20 | `~1` | rand | 0.008 |  |  | reported only |
| Fixed:Blocking@0.2 | 200 | power20 | `~1` | rand | 0.006 |  |  | reported only |
| Fixed:Blocking@0.2 | 50 | power50 | `~1` | rand | 0.038 |  |  | reported only |
| Fixed:Blocking@0.2 | 200 | power50 | `~1` | rand | 0.018 |  |  | reported only |
| Fixed:Blocking@0.2 | 50 | power80 | `~1` | rand | 0.102 |  |  | reported only |
| Fixed:Blocking@0.2 | 200 | power80 | `~1` | rand | 0.064 |  |  | reported only |
| Fixed:Blocking@0.2 | 50 | power20 | `~1` | wald | 0.09 | 0.998 |  | reported only |
| Fixed:Blocking@0.2 | 200 | power20 | `~1` | wald | 0.098 | 1 |  | reported only |
| Fixed:Blocking@0.2 | 50 | power50 | `~1` | wald | 0.208 | 0.996 |  | reported only |
| Fixed:Blocking@0.2 | 200 | power50 | `~1` | wald | 0.246 | 1 |  | reported only |
| Fixed:Blocking@0.2 | 50 | power80 | `~1` | wald | 0.374 | 0.99 |  | reported only |
| Fixed:Blocking@0.2 | 200 | power80 | `~1` | wald | 0.466 | 1 |  | reported only |
| Fixed:Greedy | 50 | power20 | `~.` | rand | 0.076 |  |  | reported only |
| Fixed:Greedy | 200 | power20 | `~.` | rand | 0 |  |  | reported only |
| Fixed:Greedy | 50 | power50 | `~.` | rand | 0.21 |  |  | reported only |
| Fixed:Greedy | 200 | power50 | `~.` | rand | 0.01 |  |  | reported only |
| Fixed:Greedy | 50 | power80 | `~.` | rand | 0.368 |  |  | reported only |
| Fixed:Greedy | 200 | power80 | `~.` | rand | 0.026 |  |  | reported only |
| Fixed:Greedy | 50 | power20 | `~.` | wald | 0.136 | 0.998 |  | reported only |
| Fixed:Greedy | 200 | power20 | `~.` | wald | 0.106 | 1 |  | reported only |
| Fixed:Greedy | 50 | power50 | `~.` | wald | 0.348 | 0.992 |  | reported only |
| Fixed:Greedy | 200 | power50 | `~.` | wald | 0.358 | 1 |  | reported only |
| Fixed:Greedy | 50 | power80 | `~.` | wald | 0.608 | 0.968 |  | reported only |
| Fixed:Greedy | 200 | power80 | `~.` | wald | 0.644 | 1 |  | reported only |
| Fixed:Greedy | 50 | power20 | `~1` | rand | 0.076 |  |  | reported only |
| Fixed:Greedy | 200 | power20 | `~1` | rand | 0 |  |  | reported only |
| Fixed:Greedy | 50 | power50 | `~1` | rand | 0.21 |  |  | reported only |
| Fixed:Greedy | 200 | power50 | `~1` | rand | 0.01 |  |  | reported only |
| Fixed:Greedy | 50 | power80 | `~1` | rand | 0.368 |  |  | reported only |
| Fixed:Greedy | 200 | power80 | `~1` | rand | 0.026 |  |  | reported only |
| Fixed:Greedy | 50 | power20 | `~1` | wald | 0.136 | 0.998 |  | reported only |
| Fixed:Greedy | 200 | power20 | `~1` | wald | 0.106 | 1 |  | reported only |
| Fixed:Greedy | 50 | power50 | `~1` | wald | 0.348 | 0.992 |  | reported only |
| Fixed:Greedy | 200 | power50 | `~1` | wald | 0.358 | 1 |  | reported only |
| Fixed:Greedy | 50 | power80 | `~1` | wald | 0.608 | 0.968 |  | reported only |
| Fixed:Greedy | 200 | power80 | `~1` | wald | 0.644 | 1 |  | reported only |
| Fixed:Greedy@0.2 | 50 | power20 | `~.` | rand | 0.028 |  |  | reported only |
| Fixed:Greedy@0.2 | 200 | power20 | `~.` | rand | 0.002 |  |  | reported only |
| Fixed:Greedy@0.2 | 50 | power50 | `~.` | rand | 0.068 |  |  | reported only |
| Fixed:Greedy@0.2 | 200 | power50 | `~.` | rand | 0.02 |  |  | reported only |
| Fixed:Greedy@0.2 | 50 | power80 | `~.` | rand | 0.134 |  |  | reported only |
| Fixed:Greedy@0.2 | 200 | power80 | `~.` | rand | 0.06 |  |  | reported only |
| Fixed:Greedy@0.2 | 50 | power20 | `~.` | wald | 0.074 | 1 |  | reported only |
| Fixed:Greedy@0.2 | 200 | power20 | `~.` | wald | 0.092 | 1 |  | reported only |
| Fixed:Greedy@0.2 | 50 | power50 | `~.` | wald | 0.196 | 0.998 |  | reported only |
| Fixed:Greedy@0.2 | 200 | power50 | `~.` | wald | 0.228 | 1 |  | reported only |
| Fixed:Greedy@0.2 | 50 | power80 | `~.` | wald | 0.376 | 0.996 |  | reported only |
| Fixed:Greedy@0.2 | 200 | power80 | `~.` | wald | 0.472 | 1 |  | reported only |
| Fixed:Greedy@0.2 | 50 | power20 | `~1` | rand | 0.028 |  |  | reported only |
| Fixed:Greedy@0.2 | 200 | power20 | `~1` | rand | 0.002 |  |  | reported only |
| Fixed:Greedy@0.2 | 50 | power50 | `~1` | rand | 0.068 |  |  | reported only |
| Fixed:Greedy@0.2 | 200 | power50 | `~1` | rand | 0.02 |  |  | reported only |
| Fixed:Greedy@0.2 | 50 | power80 | `~1` | rand | 0.134 |  |  | reported only |
| Fixed:Greedy@0.2 | 200 | power80 | `~1` | rand | 0.06 |  |  | reported only |
| Fixed:Greedy@0.2 | 50 | power20 | `~1` | wald | 0.074 | 1 |  | reported only |
| Fixed:Greedy@0.2 | 200 | power20 | `~1` | wald | 0.092 | 1 |  | reported only |
| Fixed:Greedy@0.2 | 50 | power50 | `~1` | wald | 0.196 | 0.998 |  | reported only |
| Fixed:Greedy@0.2 | 200 | power50 | `~1` | wald | 0.228 | 1 |  | reported only |
| Fixed:Greedy@0.2 | 50 | power80 | `~1` | wald | 0.376 | 0.996 |  | reported only |
| Fixed:Greedy@0.2 | 200 | power80 | `~1` | wald | 0.472 | 1 |  | reported only |
| Fixed:GreedyDOptimal | 50 | power20 | `~.` | rand | 0.076 |  |  | reported only |
| Fixed:GreedyDOptimal | 200 | power20 | `~.` | rand | 0 |  |  | reported only |
| Fixed:GreedyDOptimal | 50 | power50 | `~.` | rand | 0.21 |  |  | reported only |
| Fixed:GreedyDOptimal | 200 | power50 | `~.` | rand | 0.01 |  |  | reported only |
| Fixed:GreedyDOptimal | 50 | power80 | `~.` | rand | 0.368 |  |  | reported only |
| Fixed:GreedyDOptimal | 200 | power80 | `~.` | rand | 0.026 |  |  | reported only |
| Fixed:GreedyDOptimal | 50 | power20 | `~.` | wald | 0.136 | 0.998 |  | reported only |
| Fixed:GreedyDOptimal | 200 | power20 | `~.` | wald | 0.106 | 1 |  | reported only |
| Fixed:GreedyDOptimal | 50 | power50 | `~.` | wald | 0.348 | 0.992 |  | reported only |
| Fixed:GreedyDOptimal | 200 | power50 | `~.` | wald | 0.356 | 1 |  | reported only |
| Fixed:GreedyDOptimal | 50 | power80 | `~.` | wald | 0.608 | 0.968 |  | reported only |
| Fixed:GreedyDOptimal | 200 | power80 | `~.` | wald | 0.642 | 1 |  | reported only |
| Fixed:GreedyDOptimal | 50 | power20 | `~1` | rand | 0.076 |  |  | reported only |
| Fixed:GreedyDOptimal | 200 | power20 | `~1` | rand | 0 |  |  | reported only |
| Fixed:GreedyDOptimal | 50 | power50 | `~1` | rand | 0.21 |  |  | reported only |
| Fixed:GreedyDOptimal | 200 | power50 | `~1` | rand | 0.01 |  |  | reported only |
| Fixed:GreedyDOptimal | 50 | power80 | `~1` | rand | 0.368 |  |  | reported only |
| Fixed:GreedyDOptimal | 200 | power80 | `~1` | rand | 0.026 |  |  | reported only |
| Fixed:GreedyDOptimal | 50 | power20 | `~1` | wald | 0.136 | 0.998 |  | reported only |
| Fixed:GreedyDOptimal | 200 | power20 | `~1` | wald | 0.106 | 1 |  | reported only |
| Fixed:GreedyDOptimal | 50 | power50 | `~1` | wald | 0.348 | 0.992 |  | reported only |
| Fixed:GreedyDOptimal | 200 | power50 | `~1` | wald | 0.356 | 1 |  | reported only |
| Fixed:GreedyDOptimal | 50 | power80 | `~1` | wald | 0.608 | 0.968 |  | reported only |
| Fixed:GreedyDOptimal | 200 | power80 | `~1` | wald | 0.642 | 1 |  | reported only |
| Fixed:GreedyDOptimal@0.2 | 50 | power20 | `~.` | rand | 0.028 |  |  | reported only |
| Fixed:GreedyDOptimal@0.2 | 200 | power20 | `~.` | rand | 0.002 |  |  | reported only |
| Fixed:GreedyDOptimal@0.2 | 50 | power50 | `~.` | rand | 0.068 |  |  | reported only |
| Fixed:GreedyDOptimal@0.2 | 200 | power50 | `~.` | rand | 0.02 |  |  | reported only |
| Fixed:GreedyDOptimal@0.2 | 50 | power80 | `~.` | rand | 0.134 |  |  | reported only |
| Fixed:GreedyDOptimal@0.2 | 200 | power80 | `~.` | rand | 0.06 |  |  | reported only |
| Fixed:GreedyDOptimal@0.2 | 50 | power20 | `~.` | wald | 0.074 | 1 |  | reported only |
| Fixed:GreedyDOptimal@0.2 | 200 | power20 | `~.` | wald | 0.092 | 1 |  | reported only |
| Fixed:GreedyDOptimal@0.2 | 50 | power50 | `~.` | wald | 0.196 | 0.998 |  | reported only |
| Fixed:GreedyDOptimal@0.2 | 200 | power50 | `~.` | wald | 0.228 | 1 |  | reported only |
| Fixed:GreedyDOptimal@0.2 | 50 | power80 | `~.` | wald | 0.376 | 0.996 |  | reported only |
| Fixed:GreedyDOptimal@0.2 | 200 | power80 | `~.` | wald | 0.47 | 1 |  | reported only |
| Fixed:GreedyDOptimal@0.2 | 50 | power20 | `~1` | rand | 0.028 |  |  | reported only |
| Fixed:GreedyDOptimal@0.2 | 200 | power20 | `~1` | rand | 0.002 |  |  | reported only |
| Fixed:GreedyDOptimal@0.2 | 50 | power50 | `~1` | rand | 0.068 |  |  | reported only |
| Fixed:GreedyDOptimal@0.2 | 200 | power50 | `~1` | rand | 0.02 |  |  | reported only |
| Fixed:GreedyDOptimal@0.2 | 50 | power80 | `~1` | rand | 0.134 |  |  | reported only |
| Fixed:GreedyDOptimal@0.2 | 200 | power80 | `~1` | rand | 0.06 |  |  | reported only |
| Fixed:GreedyDOptimal@0.2 | 50 | power20 | `~1` | wald | 0.074 | 1 |  | reported only |
| Fixed:GreedyDOptimal@0.2 | 200 | power20 | `~1` | wald | 0.092 | 1 |  | reported only |
| Fixed:GreedyDOptimal@0.2 | 50 | power50 | `~1` | wald | 0.196 | 0.998 |  | reported only |
| Fixed:GreedyDOptimal@0.2 | 200 | power50 | `~1` | wald | 0.228 | 1 |  | reported only |
| Fixed:GreedyDOptimal@0.2 | 50 | power80 | `~1` | wald | 0.376 | 0.996 |  | reported only |
| Fixed:GreedyDOptimal@0.2 | 200 | power80 | `~1` | wald | 0.47 | 1 |  | reported only |
| Fixed:iBCRD | 50 | power20 | `~.` | rand | 0.048 |  |  | reported only |
| Fixed:iBCRD | 200 | power20 | `~.` | rand | 0.004 |  |  | reported only |
| Fixed:iBCRD | 50 | power50 | `~.` | rand | 0.142 |  |  | reported only |
| Fixed:iBCRD | 200 | power50 | `~.` | rand | 0.016 |  |  | reported only |
| Fixed:iBCRD | 50 | power80 | `~.` | rand | 0.296 |  |  | reported only |
| Fixed:iBCRD | 200 | power80 | `~.` | rand | 0.064 |  |  | reported only |
| Fixed:iBCRD | 50 | power20 | `~.` | wald | 0.164 | 1 |  | reported only |
| Fixed:iBCRD | 200 | power20 | `~.` | wald | 0.144 | 1 |  | reported only |
| Fixed:iBCRD | 50 | power50 | `~.` | wald | 0.358 | 0.996 |  | reported only |
| Fixed:iBCRD | 200 | power50 | `~.` | wald | 0.416 | 1 |  | reported only |
| Fixed:iBCRD | 50 | power80 | `~.` | wald | 0.616 | 0.964 |  | reported only |
| Fixed:iBCRD | 200 | power80 | `~.` | wald | 0.68 | 1 |  | reported only |
| Fixed:iBCRD | 50 | power20 | `~1` | rand | 0.048 |  |  | reported only |
| Fixed:iBCRD | 200 | power20 | `~1` | rand | 0.004 |  |  | reported only |
| Fixed:iBCRD | 50 | power50 | `~1` | rand | 0.142 |  |  | reported only |
| Fixed:iBCRD | 200 | power50 | `~1` | rand | 0.016 |  |  | reported only |
| Fixed:iBCRD | 50 | power80 | `~1` | rand | 0.296 |  |  | reported only |
| Fixed:iBCRD | 200 | power80 | `~1` | rand | 0.064 |  |  | reported only |
| Fixed:iBCRD | 50 | power20 | `~1` | wald | 0.164 | 1 |  | reported only |
| Fixed:iBCRD | 200 | power20 | `~1` | wald | 0.144 | 1 |  | reported only |
| Fixed:iBCRD | 50 | power50 | `~1` | wald | 0.358 | 0.996 |  | reported only |
| Fixed:iBCRD | 200 | power50 | `~1` | wald | 0.416 | 1 |  | reported only |
| Fixed:iBCRD | 50 | power80 | `~1` | wald | 0.616 | 0.964 |  | reported only |
| Fixed:iBCRD | 200 | power80 | `~1` | wald | 0.68 | 1 |  | reported only |
| Fixed:iBCRD@0.2 | 50 | power20 | `~.` | rand | 0.018 |  |  | reported only |
| Fixed:iBCRD@0.2 | 200 | power20 | `~.` | rand | 0 |  |  | reported only |
| Fixed:iBCRD@0.2 | 50 | power50 | `~.` | rand | 0.056 |  |  | reported only |
| Fixed:iBCRD@0.2 | 200 | power50 | `~.` | rand | 0.02 |  |  | reported only |
| Fixed:iBCRD@0.2 | 50 | power80 | `~.` | rand | 0.106 |  |  | reported only |
| Fixed:iBCRD@0.2 | 200 | power80 | `~.` | rand | 0.062 |  |  | reported only |
| Fixed:iBCRD@0.2 | 50 | power20 | `~.` | wald | 0.098 | 1 |  | reported only |
| Fixed:iBCRD@0.2 | 200 | power20 | `~.` | wald | 0.122 | 1 |  | reported only |
| Fixed:iBCRD@0.2 | 50 | power50 | `~.` | wald | 0.206 | 0.996 |  | reported only |
| Fixed:iBCRD@0.2 | 200 | power50 | `~.` | wald | 0.258 | 1 |  | reported only |
| Fixed:iBCRD@0.2 | 50 | power80 | `~.` | wald | 0.4 | 0.992 |  | reported only |
| Fixed:iBCRD@0.2 | 200 | power80 | `~.` | wald | 0.438 | 1 |  | reported only |
| Fixed:iBCRD@0.2 | 50 | power20 | `~1` | rand | 0.018 |  |  | reported only |
| Fixed:iBCRD@0.2 | 200 | power20 | `~1` | rand | 0 |  |  | reported only |
| Fixed:iBCRD@0.2 | 50 | power50 | `~1` | rand | 0.056 |  |  | reported only |
| Fixed:iBCRD@0.2 | 200 | power50 | `~1` | rand | 0.02 |  |  | reported only |
| Fixed:iBCRD@0.2 | 50 | power80 | `~1` | rand | 0.106 |  |  | reported only |
| Fixed:iBCRD@0.2 | 200 | power80 | `~1` | rand | 0.062 |  |  | reported only |
| Fixed:iBCRD@0.2 | 50 | power20 | `~1` | wald | 0.098 | 1 |  | reported only |
| Fixed:iBCRD@0.2 | 200 | power20 | `~1` | wald | 0.122 | 1 |  | reported only |
| Fixed:iBCRD@0.2 | 50 | power50 | `~1` | wald | 0.206 | 0.996 |  | reported only |
| Fixed:iBCRD@0.2 | 200 | power50 | `~1` | wald | 0.258 | 1 |  | reported only |
| Fixed:iBCRD@0.2 | 50 | power80 | `~1` | wald | 0.4 | 0.992 |  | reported only |
| Fixed:iBCRD@0.2 | 200 | power80 | `~1` | wald | 0.438 | 1 |  | reported only |
| Fixed:MatchingGreedyPairSwitching | 50 | power20 | `~.` | rand | 0.074 |  |  | reported only |
| Fixed:MatchingGreedyPairSwitching | 200 | power20 | `~.` | rand | 0.004 |  |  | reported only |
| Fixed:MatchingGreedyPairSwitching | 50 | power50 | `~.` | rand | 0.168 |  |  | reported only |
| Fixed:MatchingGreedyPairSwitching | 200 | power50 | `~.` | rand | 0.014 |  |  | reported only |
| Fixed:MatchingGreedyPairSwitching | 50 | power80 | `~.` | rand | 0.326 |  |  | reported only |
| Fixed:MatchingGreedyPairSwitching | 200 | power80 | `~.` | rand | 0.04 |  |  | reported only |
| Fixed:MatchingGreedyPairSwitching | 50 | power20 | `~.` | wald | 0.164 | 0.994 |  | reported only |
| Fixed:MatchingGreedyPairSwitching | 200 | power20 | `~.` | wald | 0.13 | 1 |  | reported only |
| Fixed:MatchingGreedyPairSwitching | 50 | power50 | `~.` | wald | 0.366 | 0.982 |  | reported only |
| Fixed:MatchingGreedyPairSwitching | 200 | power50 | `~.` | wald | 0.388 | 1 |  | reported only |
| Fixed:MatchingGreedyPairSwitching | 50 | power80 | `~.` | wald | 0.626 | 0.96 |  | reported only |
| Fixed:MatchingGreedyPairSwitching | 200 | power80 | `~.` | wald | 0.696 | 1 |  | reported only |
| Fixed:MatchingGreedyPairSwitching | 50 | power20 | `~1` | rand | 0.074 |  |  | reported only |
| Fixed:MatchingGreedyPairSwitching | 200 | power20 | `~1` | rand | 0.004 |  |  | reported only |
| Fixed:MatchingGreedyPairSwitching | 50 | power50 | `~1` | rand | 0.168 |  |  | reported only |
| Fixed:MatchingGreedyPairSwitching | 200 | power50 | `~1` | rand | 0.014 |  |  | reported only |
| Fixed:MatchingGreedyPairSwitching | 50 | power80 | `~1` | rand | 0.326 |  |  | reported only |
| Fixed:MatchingGreedyPairSwitching | 200 | power80 | `~1` | rand | 0.04 |  |  | reported only |
| Fixed:MatchingGreedyPairSwitching | 50 | power20 | `~1` | wald | 0.164 | 0.994 |  | reported only |
| Fixed:MatchingGreedyPairSwitching | 200 | power20 | `~1` | wald | 0.13 | 1 |  | reported only |
| Fixed:MatchingGreedyPairSwitching | 50 | power50 | `~1` | wald | 0.366 | 0.982 |  | reported only |
| Fixed:MatchingGreedyPairSwitching | 200 | power50 | `~1` | wald | 0.388 | 1 |  | reported only |
| Fixed:MatchingGreedyPairSwitching | 50 | power80 | `~1` | wald | 0.626 | 0.96 |  | reported only |
| Fixed:MatchingGreedyPairSwitching | 200 | power80 | `~1` | wald | 0.696 | 1 |  | reported only |
| Fixed:Optimal | 50 | power20 | `~.` | wald | 0.124 | 0.998 |  | reported only |
| Fixed:Optimal | 200 | power20 | `~.` | wald | 0.112 | 1 |  | reported only |
| Fixed:Optimal | 50 | power50 | `~.` | wald | 0.318 | 0.996 |  | reported only |
| Fixed:Optimal | 200 | power50 | `~.` | wald | 0.384 | 1 |  | reported only |
| Fixed:Optimal | 50 | power80 | `~.` | wald | 0.608 | 0.97 |  | reported only |
| Fixed:Optimal | 200 | power80 | `~.` | wald | 0.67 | 1 |  | reported only |
| Fixed:Optimal | 50 | power20 | `~1` | wald | 0.124 | 0.998 |  | reported only |
| Fixed:Optimal | 200 | power20 | `~1` | wald | 0.112 | 1 |  | reported only |
| Fixed:Optimal | 50 | power50 | `~1` | wald | 0.318 | 0.996 |  | reported only |
| Fixed:Optimal | 200 | power50 | `~1` | wald | 0.384 | 1 |  | reported only |
| Fixed:Optimal | 50 | power80 | `~1` | wald | 0.608 | 0.97 |  | reported only |
| Fixed:Optimal | 200 | power80 | `~1` | wald | 0.67 | 1 |  | reported only |
| Fixed:Optimal@0.2 | 50 | power20 | `~.` | wald | 0.088 | 0.998 |  | reported only |
| Fixed:Optimal@0.2 | 200 | power20 | `~.` | wald | 0.112 | 1 |  | reported only |
| Fixed:Optimal@0.2 | 50 | power50 | `~.` | wald | 0.218 | 0.998 |  | reported only |
| Fixed:Optimal@0.2 | 200 | power50 | `~.` | wald | 0.278 | 1 |  | reported only |
| Fixed:Optimal@0.2 | 50 | power80 | `~.` | wald | 0.384 | 0.988 |  | reported only |
| Fixed:Optimal@0.2 | 200 | power80 | `~.` | wald | 0.492 | 1 |  | reported only |
| Fixed:Optimal@0.2 | 50 | power20 | `~1` | wald | 0.088 | 0.998 |  | reported only |
| Fixed:Optimal@0.2 | 200 | power20 | `~1` | wald | 0.112 | 1 |  | reported only |
| Fixed:Optimal@0.2 | 50 | power50 | `~1` | wald | 0.218 | 0.998 |  | reported only |
| Fixed:Optimal@0.2 | 200 | power50 | `~1` | wald | 0.278 | 1 |  | reported only |
| Fixed:Optimal@0.2 | 50 | power80 | `~1` | wald | 0.384 | 0.988 |  | reported only |
| Fixed:Optimal@0.2 | 200 | power80 | `~1` | wald | 0.492 | 1 |  | reported only |
| Fixed:OptimalBlocks | 50 | power20 | `~.` | rand | 0.068 |  |  | reported only |
| Fixed:OptimalBlocks | 200 | power20 | `~.` | rand | 0.002 |  |  | reported only |
| Fixed:OptimalBlocks | 50 | power50 | `~.` | rand | 0.168 |  |  | reported only |
| Fixed:OptimalBlocks | 200 | power50 | `~.` | rand | 0.016 |  |  | reported only |
| Fixed:OptimalBlocks | 50 | power80 | `~.` | rand | 0.332 |  |  | reported only |
| Fixed:OptimalBlocks | 200 | power80 | `~.` | rand | 0.072 |  |  | reported only |
| Fixed:OptimalBlocks | 50 | power20 | `~.` | wald | 0.158 | 0.998 |  | reported only |
| Fixed:OptimalBlocks | 200 | power20 | `~.` | wald | 0.154 | 1 |  | reported only |
| Fixed:OptimalBlocks | 50 | power50 | `~.` | wald | 0.382 | 0.994 |  | reported only |
| Fixed:OptimalBlocks | 200 | power50 | `~.` | wald | 0.364 | 1 |  | reported only |
| Fixed:OptimalBlocks | 50 | power80 | `~.` | wald | 0.604 | 0.962 |  | reported only |
| Fixed:OptimalBlocks | 200 | power80 | `~.` | wald | 0.648 | 1 |  | reported only |
| Fixed:OptimalBlocks | 50 | power20 | `~1` | rand | 0.068 |  |  | reported only |
| Fixed:OptimalBlocks | 200 | power20 | `~1` | rand | 0.002 |  |  | reported only |
| Fixed:OptimalBlocks | 50 | power50 | `~1` | rand | 0.168 |  |  | reported only |
| Fixed:OptimalBlocks | 200 | power50 | `~1` | rand | 0.016 |  |  | reported only |
| Fixed:OptimalBlocks | 50 | power80 | `~1` | rand | 0.332 |  |  | reported only |
| Fixed:OptimalBlocks | 200 | power80 | `~1` | rand | 0.072 |  |  | reported only |
| Fixed:OptimalBlocks | 50 | power20 | `~1` | wald | 0.158 | 0.998 |  | reported only |
| Fixed:OptimalBlocks | 200 | power20 | `~1` | wald | 0.154 | 1 |  | reported only |
| Fixed:OptimalBlocks | 50 | power50 | `~1` | wald | 0.382 | 0.994 |  | reported only |
| Fixed:OptimalBlocks | 200 | power50 | `~1` | wald | 0.364 | 1 |  | reported only |
| Fixed:OptimalBlocks | 50 | power80 | `~1` | wald | 0.604 | 0.962 |  | reported only |
| Fixed:OptimalBlocks | 200 | power80 | `~1` | wald | 0.648 | 1 |  | reported only |
| Fixed:OptimalBlocks@0.2 | 50 | power20 | `~.` | rand | 0.022 |  |  | reported only |
| Fixed:OptimalBlocks@0.2 | 200 | power20 | `~.` | rand | 0.004 |  |  | reported only |
| Fixed:OptimalBlocks@0.2 | 50 | power50 | `~.` | rand | 0.076 |  |  | reported only |
| Fixed:OptimalBlocks@0.2 | 200 | power50 | `~.` | rand | 0.018 |  |  | reported only |
| Fixed:OptimalBlocks@0.2 | 50 | power80 | `~.` | rand | 0.114 |  |  | reported only |
| Fixed:OptimalBlocks@0.2 | 200 | power80 | `~.` | rand | 0.068 |  |  | reported only |
| Fixed:OptimalBlocks@0.2 | 50 | power20 | `~.` | wald | 0.092 | 1 |  | reported only |
| Fixed:OptimalBlocks@0.2 | 200 | power20 | `~.` | wald | 0.092 | 1 |  | reported only |
| Fixed:OptimalBlocks@0.2 | 50 | power50 | `~.` | wald | 0.244 | 0.998 |  | reported only |
| Fixed:OptimalBlocks@0.2 | 200 | power50 | `~.` | wald | 0.274 | 1 |  | reported only |
| Fixed:OptimalBlocks@0.2 | 50 | power80 | `~.` | wald | 0.412 | 0.992 |  | reported only |
| Fixed:OptimalBlocks@0.2 | 200 | power80 | `~.` | wald | 0.474 | 1 |  | reported only |
| Fixed:OptimalBlocks@0.2 | 50 | power20 | `~1` | rand | 0.022 |  |  | reported only |
| Fixed:OptimalBlocks@0.2 | 200 | power20 | `~1` | rand | 0.004 |  |  | reported only |
| Fixed:OptimalBlocks@0.2 | 50 | power50 | `~1` | rand | 0.076 |  |  | reported only |
| Fixed:OptimalBlocks@0.2 | 200 | power50 | `~1` | rand | 0.018 |  |  | reported only |
| Fixed:OptimalBlocks@0.2 | 50 | power80 | `~1` | rand | 0.114 |  |  | reported only |
| Fixed:OptimalBlocks@0.2 | 200 | power80 | `~1` | rand | 0.068 |  |  | reported only |
| Fixed:OptimalBlocks@0.2 | 50 | power20 | `~1` | wald | 0.092 | 1 |  | reported only |
| Fixed:OptimalBlocks@0.2 | 200 | power20 | `~1` | wald | 0.092 | 1 |  | reported only |
| Fixed:OptimalBlocks@0.2 | 50 | power50 | `~1` | wald | 0.244 | 0.998 |  | reported only |
| Fixed:OptimalBlocks@0.2 | 200 | power50 | `~1` | wald | 0.274 | 1 |  | reported only |
| Fixed:OptimalBlocks@0.2 | 50 | power80 | `~1` | wald | 0.412 | 0.992 |  | reported only |
| Fixed:OptimalBlocks@0.2 | 200 | power80 | `~1` | wald | 0.474 | 1 |  | reported only |
| Fixed:Rerandomization | 50 | power20 | `~.` | rand | 0.068 |  |  | reported only |
| Fixed:Rerandomization | 200 | power20 | `~.` | rand | 0.002 |  |  | reported only |
| Fixed:Rerandomization | 50 | power50 | `~.` | rand | 0.176 |  |  | reported only |
| Fixed:Rerandomization | 200 | power50 | `~.` | rand | 0.008 |  |  | reported only |
| Fixed:Rerandomization | 50 | power80 | `~.` | rand | 0.372 |  |  | reported only |
| Fixed:Rerandomization | 200 | power80 | `~.` | rand | 0.05 |  |  | reported only |
| Fixed:Rerandomization | 50 | power20 | `~.` | wald | 0.138 | 0.996 |  | reported only |
| Fixed:Rerandomization | 200 | power20 | `~.` | wald | 0.144 | 1 |  | reported only |
| Fixed:Rerandomization | 50 | power50 | `~.` | wald | 0.356 | 0.988 |  | reported only |
| Fixed:Rerandomization | 200 | power50 | `~.` | wald | 0.382 | 1 |  | reported only |
| Fixed:Rerandomization | 50 | power80 | `~.` | wald | 0.614 | 0.966 |  | reported only |
| Fixed:Rerandomization | 200 | power80 | `~.` | wald | 0.7 | 1 |  | reported only |
| Fixed:Rerandomization | 50 | power20 | `~1` | rand | 0.068 |  |  | reported only |
| Fixed:Rerandomization | 200 | power20 | `~1` | rand | 0.002 |  |  | reported only |
| Fixed:Rerandomization | 50 | power50 | `~1` | rand | 0.176 |  |  | reported only |
| Fixed:Rerandomization | 200 | power50 | `~1` | rand | 0.008 |  |  | reported only |
| Fixed:Rerandomization | 50 | power80 | `~1` | rand | 0.372 |  |  | reported only |
| Fixed:Rerandomization | 200 | power80 | `~1` | rand | 0.05 |  |  | reported only |
| Fixed:Rerandomization | 50 | power20 | `~1` | wald | 0.138 | 0.996 |  | reported only |
| Fixed:Rerandomization | 200 | power20 | `~1` | wald | 0.144 | 1 |  | reported only |
| Fixed:Rerandomization | 50 | power50 | `~1` | wald | 0.356 | 0.988 |  | reported only |
| Fixed:Rerandomization | 200 | power50 | `~1` | wald | 0.382 | 1 |  | reported only |
| Fixed:Rerandomization | 50 | power80 | `~1` | wald | 0.614 | 0.966 |  | reported only |
| Fixed:Rerandomization | 200 | power80 | `~1` | wald | 0.7 | 1 |  | reported only |
| Fixed:Rerandomization@0.2 | 50 | power20 | `~.` | rand | 0.01 |  |  | reported only |
| Fixed:Rerandomization@0.2 | 200 | power20 | `~.` | rand | 0.004 |  |  | reported only |
| Fixed:Rerandomization@0.2 | 50 | power50 | `~.` | rand | 0.04 |  |  | reported only |
| Fixed:Rerandomization@0.2 | 200 | power50 | `~.` | rand | 0.012 |  |  | reported only |
| Fixed:Rerandomization@0.2 | 50 | power80 | `~.` | rand | 0.138 |  |  | reported only |
| Fixed:Rerandomization@0.2 | 200 | power80 | `~.` | rand | 0.058 |  |  | reported only |
| Fixed:Rerandomization@0.2 | 50 | power20 | `~.` | wald | 0.09 | 1 |  | reported only |
| Fixed:Rerandomization@0.2 | 200 | power20 | `~.` | wald | 0.098 | 1 |  | reported only |
| Fixed:Rerandomization@0.2 | 50 | power50 | `~.` | wald | 0.206 | 1 |  | reported only |
| Fixed:Rerandomization@0.2 | 200 | power50 | `~.` | wald | 0.25 | 1 |  | reported only |
| Fixed:Rerandomization@0.2 | 50 | power80 | `~.` | wald | 0.386 | 0.992 |  | reported only |
| Fixed:Rerandomization@0.2 | 200 | power80 | `~.` | wald | 0.426 | 1 |  | reported only |
| Fixed:Rerandomization@0.2 | 50 | power20 | `~1` | rand | 0.01 |  |  | reported only |
| Fixed:Rerandomization@0.2 | 200 | power20 | `~1` | rand | 0.004 |  |  | reported only |
| Fixed:Rerandomization@0.2 | 50 | power50 | `~1` | rand | 0.04 |  |  | reported only |
| Fixed:Rerandomization@0.2 | 200 | power50 | `~1` | rand | 0.012 |  |  | reported only |
| Fixed:Rerandomization@0.2 | 50 | power80 | `~1` | rand | 0.138 |  |  | reported only |
| Fixed:Rerandomization@0.2 | 200 | power80 | `~1` | rand | 0.058 |  |  | reported only |
| Fixed:Rerandomization@0.2 | 50 | power20 | `~1` | wald | 0.09 | 1 |  | reported only |
| Fixed:Rerandomization@0.2 | 200 | power20 | `~1` | wald | 0.098 | 1 |  | reported only |
| Fixed:Rerandomization@0.2 | 50 | power50 | `~1` | wald | 0.206 | 1 |  | reported only |
| Fixed:Rerandomization@0.2 | 200 | power50 | `~1` | wald | 0.25 | 1 |  | reported only |
| Fixed:Rerandomization@0.2 | 50 | power80 | `~1` | wald | 0.386 | 0.992 |  | reported only |
| Fixed:Rerandomization@0.2 | 200 | power80 | `~1` | wald | 0.426 | 1 |  | reported only |
| SeqOneByOne:Atkinson | 50 | power20 | `~.` | rand | 0.06 |  |  | reported only |
| SeqOneByOne:Atkinson | 200 | power20 | `~.` | rand | 0 |  |  | reported only |
| SeqOneByOne:Atkinson | 50 | power50 | `~.` | rand | 0.192 |  |  | reported only |
| SeqOneByOne:Atkinson | 200 | power50 | `~.` | rand | 0.02 |  |  | reported only |
| SeqOneByOne:Atkinson | 50 | power80 | `~.` | rand | 0.372 |  |  | reported only |
| SeqOneByOne:Atkinson | 200 | power80 | `~.` | rand | 0.036 |  |  | reported only |
| SeqOneByOne:Atkinson | 50 | power20 | `~.` | wald | 0.144 | 1 |  | reported only |
| SeqOneByOne:Atkinson | 200 | power20 | `~.` | wald | 0.14 | 1 |  | reported only |
| SeqOneByOne:Atkinson | 50 | power50 | `~.` | wald | 0.362 | 0.992 |  | reported only |
| SeqOneByOne:Atkinson | 200 | power50 | `~.` | wald | 0.344 | 1 |  | reported only |
| SeqOneByOne:Atkinson | 50 | power80 | `~.` | wald | 0.612 | 0.976 |  | reported only |
| SeqOneByOne:Atkinson | 200 | power80 | `~.` | wald | 0.64 | 1 |  | reported only |
| SeqOneByOne:Atkinson | 50 | power20 | `~1` | rand | 0.06 |  |  | reported only |
| SeqOneByOne:Atkinson | 200 | power20 | `~1` | rand | 0 |  |  | reported only |
| SeqOneByOne:Atkinson | 50 | power50 | `~1` | rand | 0.192 |  |  | reported only |
| SeqOneByOne:Atkinson | 200 | power50 | `~1` | rand | 0.02 |  |  | reported only |
| SeqOneByOne:Atkinson | 50 | power80 | `~1` | rand | 0.372 |  |  | reported only |
| SeqOneByOne:Atkinson | 200 | power80 | `~1` | rand | 0.036 |  |  | reported only |
| SeqOneByOne:Atkinson | 50 | power20 | `~1` | wald | 0.144 | 1 |  | reported only |
| SeqOneByOne:Atkinson | 200 | power20 | `~1` | wald | 0.14 | 1 |  | reported only |
| SeqOneByOne:Atkinson | 50 | power50 | `~1` | wald | 0.362 | 0.992 |  | reported only |
| SeqOneByOne:Atkinson | 200 | power50 | `~1` | wald | 0.344 | 1 |  | reported only |
| SeqOneByOne:Atkinson | 50 | power80 | `~1` | wald | 0.612 | 0.976 |  | reported only |
| SeqOneByOne:Atkinson | 200 | power80 | `~1` | wald | 0.64 | 1 |  | reported only |
| SeqOneByOne:Bernoulli | 50 | power20 | `~.` | rand | 0.04 |  |  | reported only |
| SeqOneByOne:Bernoulli | 200 | power20 | `~.` | rand | 0.006 |  |  | reported only |
| SeqOneByOne:Bernoulli | 50 | power50 | `~.` | rand | 0.144 |  |  | reported only |
| SeqOneByOne:Bernoulli | 200 | power50 | `~.` | rand | 0.026 |  |  | reported only |
| SeqOneByOne:Bernoulli | 50 | power80 | `~.` | rand | 0.316 |  |  | reported only |
| SeqOneByOne:Bernoulli | 200 | power80 | `~.` | rand | 0.09 |  |  | reported only |
| SeqOneByOne:Bernoulli | 50 | power20 | `~.` | wald | 0.164 | 0.992 |  | reported only |
| SeqOneByOne:Bernoulli | 200 | power20 | `~.` | wald | 0.18 | 1 |  | reported only |
| SeqOneByOne:Bernoulli | 50 | power50 | `~.` | wald | 0.348 | 0.982 |  | reported only |
| SeqOneByOne:Bernoulli | 200 | power50 | `~.` | wald | 0.402 | 1 |  | reported only |
| SeqOneByOne:Bernoulli | 50 | power80 | `~.` | wald | 0.606 | 0.956 |  | reported only |
| SeqOneByOne:Bernoulli | 200 | power80 | `~.` | wald | 0.664 | 1 |  | reported only |
| SeqOneByOne:Bernoulli | 50 | power20 | `~1` | rand | 0.04 |  |  | reported only |
| SeqOneByOne:Bernoulli | 200 | power20 | `~1` | rand | 0.006 |  |  | reported only |
| SeqOneByOne:Bernoulli | 50 | power50 | `~1` | rand | 0.144 |  |  | reported only |
| SeqOneByOne:Bernoulli | 200 | power50 | `~1` | rand | 0.026 |  |  | reported only |
| SeqOneByOne:Bernoulli | 50 | power80 | `~1` | rand | 0.316 |  |  | reported only |
| SeqOneByOne:Bernoulli | 200 | power80 | `~1` | rand | 0.09 |  |  | reported only |
| SeqOneByOne:Bernoulli | 50 | power20 | `~1` | wald | 0.164 | 0.992 |  | reported only |
| SeqOneByOne:Bernoulli | 200 | power20 | `~1` | wald | 0.18 | 1 |  | reported only |
| SeqOneByOne:Bernoulli | 50 | power50 | `~1` | wald | 0.348 | 0.982 |  | reported only |
| SeqOneByOne:Bernoulli | 200 | power50 | `~1` | wald | 0.402 | 1 |  | reported only |
| SeqOneByOne:Bernoulli | 50 | power80 | `~1` | wald | 0.606 | 0.956 |  | reported only |
| SeqOneByOne:Bernoulli | 200 | power80 | `~1` | wald | 0.664 | 1 |  | reported only |
| SeqOneByOne:Bernoulli@0.2 | 50 | power20 | `~.` | rand | 0.016 |  |  | reported only |
| SeqOneByOne:Bernoulli@0.2 | 200 | power20 | `~.` | rand | 0.012 |  |  | reported only |
| SeqOneByOne:Bernoulli@0.2 | 50 | power50 | `~.` | rand | 0.052 |  |  | reported only |
| SeqOneByOne:Bernoulli@0.2 | 200 | power50 | `~.` | rand | 0.042 |  |  | reported only |
| SeqOneByOne:Bernoulli@0.2 | 50 | power80 | `~.` | rand | 0.094 |  |  | reported only |
| SeqOneByOne:Bernoulli@0.2 | 200 | power80 | `~.` | rand | 0.082 |  |  | reported only |
| SeqOneByOne:Bernoulli@0.2 | 50 | power20 | `~.` | wald | 0.104 | 0.998 |  | reported only |
| SeqOneByOne:Bernoulli@0.2 | 200 | power20 | `~.` | wald | 0.142 | 1 |  | reported only |
| SeqOneByOne:Bernoulli@0.2 | 50 | power50 | `~.` | wald | 0.232 | 0.996 |  | reported only |
| SeqOneByOne:Bernoulli@0.2 | 200 | power50 | `~.` | wald | 0.29 | 1 |  | reported only |
| SeqOneByOne:Bernoulli@0.2 | 50 | power80 | `~.` | wald | 0.408 | 0.99 |  | reported only |
| SeqOneByOne:Bernoulli@0.2 | 200 | power80 | `~.` | wald | 0.502 | 1 |  | reported only |
| SeqOneByOne:Bernoulli@0.2 | 50 | power20 | `~1` | rand | 0.016 |  |  | reported only |
| SeqOneByOne:Bernoulli@0.2 | 200 | power20 | `~1` | rand | 0.012 |  |  | reported only |
| SeqOneByOne:Bernoulli@0.2 | 50 | power50 | `~1` | rand | 0.052 |  |  | reported only |
| SeqOneByOne:Bernoulli@0.2 | 200 | power50 | `~1` | rand | 0.042 |  |  | reported only |
| SeqOneByOne:Bernoulli@0.2 | 50 | power80 | `~1` | rand | 0.094 |  |  | reported only |
| SeqOneByOne:Bernoulli@0.2 | 200 | power80 | `~1` | rand | 0.082 |  |  | reported only |
| SeqOneByOne:Bernoulli@0.2 | 50 | power20 | `~1` | wald | 0.104 | 0.998 |  | reported only |
| SeqOneByOne:Bernoulli@0.2 | 200 | power20 | `~1` | wald | 0.142 | 1 |  | reported only |
| SeqOneByOne:Bernoulli@0.2 | 50 | power50 | `~1` | wald | 0.232 | 0.996 |  | reported only |
| SeqOneByOne:Bernoulli@0.2 | 200 | power50 | `~1` | wald | 0.29 | 1 |  | reported only |
| SeqOneByOne:Bernoulli@0.2 | 50 | power80 | `~1` | wald | 0.408 | 0.99 |  | reported only |
| SeqOneByOne:Bernoulli@0.2 | 200 | power80 | `~1` | wald | 0.502 | 1 |  | reported only |
| SeqOneByOne:Efron | 50 | power20 | `~.` | rand | 0.044 |  |  | reported only |
| SeqOneByOne:Efron | 200 | power20 | `~.` | rand | 0.002 |  |  | reported only |
| SeqOneByOne:Efron | 50 | power50 | `~.` | rand | 0.16 |  |  | reported only |
| SeqOneByOne:Efron | 200 | power50 | `~.` | rand | 0.02 |  |  | reported only |
| SeqOneByOne:Efron | 50 | power80 | `~.` | rand | 0.31 |  |  | reported only |
| SeqOneByOne:Efron | 200 | power80 | `~.` | rand | 0.076 |  |  | reported only |
| SeqOneByOne:Efron | 50 | power20 | `~.` | wald | 0.148 | 0.996 |  | reported only |
| SeqOneByOne:Efron | 200 | power20 | `~.` | wald | 0.16 | 1 |  | reported only |
| SeqOneByOne:Efron | 50 | power50 | `~.` | wald | 0.354 | 0.982 |  | reported only |
| SeqOneByOne:Efron | 200 | power50 | `~.` | wald | 0.39 | 1 |  | reported only |
| SeqOneByOne:Efron | 50 | power80 | `~.` | wald | 0.632 | 0.974 |  | reported only |
| SeqOneByOne:Efron | 200 | power80 | `~.` | wald | 0.678 | 1 |  | reported only |
| SeqOneByOne:Efron | 50 | power20 | `~1` | rand | 0.044 |  |  | reported only |
| SeqOneByOne:Efron | 200 | power20 | `~1` | rand | 0.002 |  |  | reported only |
| SeqOneByOne:Efron | 50 | power50 | `~1` | rand | 0.16 |  |  | reported only |
| SeqOneByOne:Efron | 200 | power50 | `~1` | rand | 0.02 |  |  | reported only |
| SeqOneByOne:Efron | 50 | power80 | `~1` | rand | 0.31 |  |  | reported only |
| SeqOneByOne:Efron | 200 | power80 | `~1` | rand | 0.076 |  |  | reported only |
| SeqOneByOne:Efron | 50 | power20 | `~1` | wald | 0.148 | 0.996 |  | reported only |
| SeqOneByOne:Efron | 200 | power20 | `~1` | wald | 0.16 | 1 |  | reported only |
| SeqOneByOne:Efron | 50 | power50 | `~1` | wald | 0.354 | 0.982 |  | reported only |
| SeqOneByOne:Efron | 200 | power50 | `~1` | wald | 0.39 | 1 |  | reported only |
| SeqOneByOne:Efron | 50 | power80 | `~1` | wald | 0.632 | 0.974 |  | reported only |
| SeqOneByOne:Efron | 200 | power80 | `~1` | wald | 0.678 | 1 |  | reported only |
| SeqOneByOne:iBCRD | 50 | power20 | `~.` | rand | 0.04 |  |  | reported only |
| SeqOneByOne:iBCRD | 200 | power20 | `~.` | rand | 0.01 |  |  | reported only |
| SeqOneByOne:iBCRD | 50 | power50 | `~.` | rand | 0.17 |  |  | reported only |
| SeqOneByOne:iBCRD | 200 | power50 | `~.` | rand | 0.032 |  |  | reported only |
| SeqOneByOne:iBCRD | 50 | power80 | `~.` | rand | 0.376 |  |  | reported only |
| SeqOneByOne:iBCRD | 200 | power80 | `~.` | rand | 0.072 |  |  | reported only |
| SeqOneByOne:iBCRD | 50 | power20 | `~.` | wald | 0.166 | 0.994 |  | reported only |
| SeqOneByOne:iBCRD | 200 | power20 | `~.` | wald | 0.156 | 1 |  | reported only |
| SeqOneByOne:iBCRD | 50 | power50 | `~.` | wald | 0.374 | 0.986 |  | reported only |
| SeqOneByOne:iBCRD | 200 | power50 | `~.` | wald | 0.382 | 0.998 |  | reported only |
| SeqOneByOne:iBCRD | 50 | power80 | `~.` | wald | 0.642 | 0.964 |  | reported only |
| SeqOneByOne:iBCRD | 200 | power80 | `~.` | wald | 0.658 | 0.996 |  | reported only |
| SeqOneByOne:iBCRD | 50 | power20 | `~1` | rand | 0.04 |  |  | reported only |
| SeqOneByOne:iBCRD | 200 | power20 | `~1` | rand | 0.01 |  |  | reported only |
| SeqOneByOne:iBCRD | 50 | power50 | `~1` | rand | 0.17 |  |  | reported only |
| SeqOneByOne:iBCRD | 200 | power50 | `~1` | rand | 0.032 |  |  | reported only |
| SeqOneByOne:iBCRD | 50 | power80 | `~1` | rand | 0.376 |  |  | reported only |
| SeqOneByOne:iBCRD | 200 | power80 | `~1` | rand | 0.072 |  |  | reported only |
| SeqOneByOne:iBCRD | 50 | power20 | `~1` | wald | 0.166 | 0.994 |  | reported only |
| SeqOneByOne:iBCRD | 200 | power20 | `~1` | wald | 0.156 | 1 |  | reported only |
| SeqOneByOne:iBCRD | 50 | power50 | `~1` | wald | 0.374 | 0.986 |  | reported only |
| SeqOneByOne:iBCRD | 200 | power50 | `~1` | wald | 0.382 | 0.998 |  | reported only |
| SeqOneByOne:iBCRD | 50 | power80 | `~1` | wald | 0.642 | 0.964 |  | reported only |
| SeqOneByOne:iBCRD | 200 | power80 | `~1` | wald | 0.658 | 0.996 |  | reported only |
| SeqOneByOne:iBCRD@0.2 | 50 | power20 | `~.` | rand | 0.018 |  |  | reported only |
| SeqOneByOne:iBCRD@0.2 | 200 | power20 | `~.` | rand | 0.008 |  |  | reported only |
| SeqOneByOne:iBCRD@0.2 | 50 | power50 | `~.` | rand | 0.05 |  |  | reported only |
| SeqOneByOne:iBCRD@0.2 | 200 | power50 | `~.` | rand | 0.024 |  |  | reported only |
| SeqOneByOne:iBCRD@0.2 | 50 | power80 | `~.` | rand | 0.102 |  |  | reported only |
| SeqOneByOne:iBCRD@0.2 | 200 | power80 | `~.` | rand | 0.074 |  |  | reported only |
| SeqOneByOne:iBCRD@0.2 | 50 | power20 | `~.` | wald | 0.124 | 0.996 |  | reported only |
| SeqOneByOne:iBCRD@0.2 | 200 | power20 | `~.` | wald | 0.144 | 1 |  | reported only |
| SeqOneByOne:iBCRD@0.2 | 50 | power50 | `~.` | wald | 0.222 | 0.994 |  | reported only |
| SeqOneByOne:iBCRD@0.2 | 200 | power50 | `~.` | wald | 0.302 | 1 |  | reported only |
| SeqOneByOne:iBCRD@0.2 | 50 | power80 | `~.` | wald | 0.394 | 0.98 |  | reported only |
| SeqOneByOne:iBCRD@0.2 | 200 | power80 | `~.` | wald | 0.494 | 1 |  | reported only |
| SeqOneByOne:iBCRD@0.2 | 50 | power20 | `~1` | rand | 0.018 |  |  | reported only |
| SeqOneByOne:iBCRD@0.2 | 200 | power20 | `~1` | rand | 0.008 |  |  | reported only |
| SeqOneByOne:iBCRD@0.2 | 50 | power50 | `~1` | rand | 0.05 |  |  | reported only |
| SeqOneByOne:iBCRD@0.2 | 200 | power50 | `~1` | rand | 0.024 |  |  | reported only |
| SeqOneByOne:iBCRD@0.2 | 50 | power80 | `~1` | rand | 0.102 |  |  | reported only |
| SeqOneByOne:iBCRD@0.2 | 200 | power80 | `~1` | rand | 0.074 |  |  | reported only |
| SeqOneByOne:iBCRD@0.2 | 50 | power20 | `~1` | wald | 0.124 | 0.996 |  | reported only |
| SeqOneByOne:iBCRD@0.2 | 200 | power20 | `~1` | wald | 0.144 | 1 |  | reported only |
| SeqOneByOne:iBCRD@0.2 | 50 | power50 | `~1` | wald | 0.222 | 0.994 |  | reported only |
| SeqOneByOne:iBCRD@0.2 | 200 | power50 | `~1` | wald | 0.302 | 1 |  | reported only |
| SeqOneByOne:iBCRD@0.2 | 50 | power80 | `~1` | wald | 0.394 | 0.98 |  | reported only |
| SeqOneByOne:iBCRD@0.2 | 200 | power80 | `~1` | wald | 0.494 | 1 |  | reported only |
| SeqOneByOne:KK14 | 50 | power20 | `~.` | rand | 0.048 |  |  | reported only |
| SeqOneByOne:KK14 | 200 | power20 | `~.` | rand | 0.002 |  |  | reported only |
| SeqOneByOne:KK14 | 50 | power50 | `~.` | rand | 0.13 |  |  | reported only |
| SeqOneByOne:KK14 | 200 | power50 | `~.` | rand | 0.014 |  |  | reported only |
| SeqOneByOne:KK14 | 50 | power80 | `~.` | rand | 0.268 |  |  | reported only |
| SeqOneByOne:KK14 | 200 | power80 | `~.` | rand | 0.044 |  |  | reported only |
| SeqOneByOne:KK14 | 50 | power20 | `~.` | wald | 0.142 | 1 |  | reported only |
| SeqOneByOne:KK14 | 200 | power20 | `~.` | wald | 0.148 | 1 |  | reported only |
| SeqOneByOne:KK14 | 50 | power50 | `~.` | wald | 0.336 | 0.994 |  | reported only |
| SeqOneByOne:KK14 | 200 | power50 | `~.` | wald | 0.382 | 1 |  | reported only |
| SeqOneByOne:KK14 | 50 | power80 | `~.` | wald | 0.602 | 0.972 |  | reported only |
| SeqOneByOne:KK14 | 200 | power80 | `~.` | wald | 0.686 | 1 |  | reported only |
| SeqOneByOne:KK14 | 50 | power20 | `~1` | rand | 0.048 |  |  | reported only |
| SeqOneByOne:KK14 | 200 | power20 | `~1` | rand | 0.002 |  |  | reported only |
| SeqOneByOne:KK14 | 50 | power50 | `~1` | rand | 0.13 |  |  | reported only |
| SeqOneByOne:KK14 | 200 | power50 | `~1` | rand | 0.014 |  |  | reported only |
| SeqOneByOne:KK14 | 50 | power80 | `~1` | rand | 0.268 |  |  | reported only |
| SeqOneByOne:KK14 | 200 | power80 | `~1` | rand | 0.044 |  |  | reported only |
| SeqOneByOne:KK14 | 50 | power20 | `~1` | wald | 0.142 | 1 |  | reported only |
| SeqOneByOne:KK14 | 200 | power20 | `~1` | wald | 0.148 | 1 |  | reported only |
| SeqOneByOne:KK14 | 50 | power50 | `~1` | wald | 0.336 | 0.994 |  | reported only |
| SeqOneByOne:KK14 | 200 | power50 | `~1` | wald | 0.382 | 1 |  | reported only |
| SeqOneByOne:KK14 | 50 | power80 | `~1` | wald | 0.602 | 0.972 |  | reported only |
| SeqOneByOne:KK14 | 200 | power80 | `~1` | wald | 0.686 | 1 |  | reported only |
| SeqOneByOne:KK21 | 50 | power20 | `~.` | rand | 0.05 |  |  | reported only |
| SeqOneByOne:KK21 | 200 | power20 | `~.` | rand | 0.004 |  |  | reported only |
| SeqOneByOne:KK21 | 50 | power50 | `~.` | rand | 0.144 |  |  | reported only |
| SeqOneByOne:KK21 | 200 | power50 | `~.` | rand | 0.014 |  |  | reported only |
| SeqOneByOne:KK21 | 50 | power80 | `~.` | rand | 0.274 |  |  | reported only |
| SeqOneByOne:KK21 | 200 | power80 | `~.` | rand | 0.064 |  |  | reported only |
| SeqOneByOne:KK21 | 50 | power20 | `~.` | wald | 0.118 | 1 |  | reported only |
| SeqOneByOne:KK21 | 200 | power20 | `~.` | wald | 0.146 | 1 |  | reported only |
| SeqOneByOne:KK21 | 50 | power50 | `~.` | wald | 0.334 | 0.99 |  | reported only |
| SeqOneByOne:KK21 | 200 | power50 | `~.` | wald | 0.384 | 1 |  | reported only |
| SeqOneByOne:KK21 | 50 | power80 | `~.` | wald | 0.6 | 0.98 |  | reported only |
| SeqOneByOne:KK21 | 200 | power80 | `~.` | wald | 0.692 | 1 |  | reported only |
| SeqOneByOne:KK21 | 50 | power20 | `~1` | rand | 0.05 |  |  | reported only |
| SeqOneByOne:KK21 | 200 | power20 | `~1` | rand | 0.004 |  |  | reported only |
| SeqOneByOne:KK21 | 50 | power50 | `~1` | rand | 0.144 |  |  | reported only |
| SeqOneByOne:KK21 | 200 | power50 | `~1` | rand | 0.014 |  |  | reported only |
| SeqOneByOne:KK21 | 50 | power80 | `~1` | rand | 0.274 |  |  | reported only |
| SeqOneByOne:KK21 | 200 | power80 | `~1` | rand | 0.064 |  |  | reported only |
| SeqOneByOne:KK21 | 50 | power20 | `~1` | wald | 0.118 | 1 |  | reported only |
| SeqOneByOne:KK21 | 200 | power20 | `~1` | wald | 0.146 | 1 |  | reported only |
| SeqOneByOne:KK21 | 50 | power50 | `~1` | wald | 0.334 | 0.99 |  | reported only |
| SeqOneByOne:KK21 | 200 | power50 | `~1` | wald | 0.384 | 1 |  | reported only |
| SeqOneByOne:KK21 | 50 | power80 | `~1` | wald | 0.6 | 0.98 |  | reported only |
| SeqOneByOne:KK21 | 200 | power80 | `~1` | wald | 0.692 | 1 |  | reported only |
| SeqOneByOne:KK21stepwise | 50 | power20 | `~.` | rand | 0.034 |  |  | reported only |
| SeqOneByOne:KK21stepwise | 200 | power20 | `~.` | rand | 0.004 |  |  | reported only |
| SeqOneByOne:KK21stepwise | 50 | power50 | `~.` | rand | 0.128 |  |  | reported only |
| SeqOneByOne:KK21stepwise | 200 | power50 | `~.` | rand | 0.018 |  |  | reported only |
| SeqOneByOne:KK21stepwise | 50 | power80 | `~.` | rand | 0.274 |  |  | reported only |
| SeqOneByOne:KK21stepwise | 200 | power80 | `~.` | rand | 0.062 |  |  | reported only |
| SeqOneByOne:KK21stepwise | 50 | power20 | `~.` | wald | 0.106 | 1 |  | reported only |
| SeqOneByOne:KK21stepwise | 200 | power20 | `~.` | wald | 0.142 | 1 |  | reported only |
| SeqOneByOne:KK21stepwise | 50 | power50 | `~.` | wald | 0.31 | 0.986 |  | reported only |
| SeqOneByOne:KK21stepwise | 200 | power50 | `~.` | wald | 0.39 | 1 |  | reported only |
| SeqOneByOne:KK21stepwise | 50 | power80 | `~.` | wald | 0.586 | 0.976 |  | reported only |
| SeqOneByOne:KK21stepwise | 200 | power80 | `~.` | wald | 0.678 | 1 |  | reported only |
| SeqOneByOne:KK21stepwise | 50 | power20 | `~1` | rand | 0.034 |  |  | reported only |
| SeqOneByOne:KK21stepwise | 200 | power20 | `~1` | rand | 0.004 |  |  | reported only |
| SeqOneByOne:KK21stepwise | 50 | power50 | `~1` | rand | 0.128 |  |  | reported only |
| SeqOneByOne:KK21stepwise | 200 | power50 | `~1` | rand | 0.018 |  |  | reported only |
| SeqOneByOne:KK21stepwise | 50 | power80 | `~1` | rand | 0.274 |  |  | reported only |
| SeqOneByOne:KK21stepwise | 200 | power80 | `~1` | rand | 0.062 |  |  | reported only |
| SeqOneByOne:KK21stepwise | 50 | power20 | `~1` | wald | 0.106 | 1 |  | reported only |
| SeqOneByOne:KK21stepwise | 200 | power20 | `~1` | wald | 0.142 | 1 |  | reported only |
| SeqOneByOne:KK21stepwise | 50 | power50 | `~1` | wald | 0.31 | 0.986 |  | reported only |
| SeqOneByOne:KK21stepwise | 200 | power50 | `~1` | wald | 0.39 | 1 |  | reported only |
| SeqOneByOne:KK21stepwise | 50 | power80 | `~1` | wald | 0.586 | 0.976 |  | reported only |
| SeqOneByOne:KK21stepwise | 200 | power80 | `~1` | wald | 0.678 | 1 |  | reported only |
| SeqOneByOne:PocockSimon | 50 | power20 | `~.` | rand | 0.06 |  |  | reported only |
| SeqOneByOne:PocockSimon | 200 | power20 | `~.` | rand | 0.002 |  |  | reported only |
| SeqOneByOne:PocockSimon | 50 | power50 | `~.` | rand | 0.146 |  |  | reported only |
| SeqOneByOne:PocockSimon | 200 | power50 | `~.` | rand | 0.034 |  |  | reported only |
| SeqOneByOne:PocockSimon | 50 | power80 | `~.` | rand | 0.328 |  |  | reported only |
| SeqOneByOne:PocockSimon | 200 | power80 | `~.` | rand | 0.076 |  |  | reported only |
| SeqOneByOne:PocockSimon | 50 | power20 | `~.` | wald | 0.172 | 0.996 |  | reported only |
| SeqOneByOne:PocockSimon | 200 | power20 | `~.` | wald | 0.17 | 1 |  | reported only |
| SeqOneByOne:PocockSimon | 50 | power50 | `~.` | wald | 0.376 | 0.98 |  | reported only |
| SeqOneByOne:PocockSimon | 200 | power50 | `~.` | wald | 0.392 | 1 |  | reported only |
| SeqOneByOne:PocockSimon | 50 | power80 | `~.` | wald | 0.62 | 0.962 |  | reported only |
| SeqOneByOne:PocockSimon | 200 | power80 | `~.` | wald | 0.656 | 1 |  | reported only |
| SeqOneByOne:PocockSimon | 50 | power20 | `~1` | rand | 0.06 |  |  | reported only |
| SeqOneByOne:PocockSimon | 200 | power20 | `~1` | rand | 0.002 |  |  | reported only |
| SeqOneByOne:PocockSimon | 50 | power50 | `~1` | rand | 0.146 |  |  | reported only |
| SeqOneByOne:PocockSimon | 200 | power50 | `~1` | rand | 0.034 |  |  | reported only |
| SeqOneByOne:PocockSimon | 50 | power80 | `~1` | rand | 0.328 |  |  | reported only |
| SeqOneByOne:PocockSimon | 200 | power80 | `~1` | rand | 0.076 |  |  | reported only |
| SeqOneByOne:PocockSimon | 50 | power20 | `~1` | wald | 0.172 | 0.996 |  | reported only |
| SeqOneByOne:PocockSimon | 200 | power20 | `~1` | wald | 0.17 | 1 |  | reported only |
| SeqOneByOne:PocockSimon | 50 | power50 | `~1` | wald | 0.376 | 0.98 |  | reported only |
| SeqOneByOne:PocockSimon | 200 | power50 | `~1` | wald | 0.392 | 1 |  | reported only |
| SeqOneByOne:PocockSimon | 50 | power80 | `~1` | wald | 0.62 | 0.962 |  | reported only |
| SeqOneByOne:PocockSimon | 200 | power80 | `~1` | wald | 0.656 | 1 |  | reported only |
| SeqOneByOne:RandomBlockSize | 50 | power20 | `~.` | rand | 0.05 |  |  | reported only |
| SeqOneByOne:RandomBlockSize | 200 | power20 | `~.` | rand | 0.01 |  |  | reported only |
| SeqOneByOne:RandomBlockSize | 50 | power50 | `~.` | rand | 0.166 |  |  | reported only |
| SeqOneByOne:RandomBlockSize | 200 | power50 | `~.` | rand | 0.032 |  |  | reported only |
| SeqOneByOne:RandomBlockSize | 50 | power80 | `~.` | rand | 0.35 |  |  | reported only |
| SeqOneByOne:RandomBlockSize | 200 | power80 | `~.` | rand | 0.08 |  |  | reported only |
| SeqOneByOne:RandomBlockSize | 50 | power20 | `~.` | wald | 0.164 | 1 |  | reported only |
| SeqOneByOne:RandomBlockSize | 200 | power20 | `~.` | wald | 0.172 | 1 |  | reported only |
| SeqOneByOne:RandomBlockSize | 50 | power50 | `~.` | wald | 0.39 | 0.986 |  | reported only |
| SeqOneByOne:RandomBlockSize | 200 | power50 | `~.` | wald | 0.418 | 1 |  | reported only |
| SeqOneByOne:RandomBlockSize | 50 | power80 | `~.` | wald | 0.656 | 0.97 |  | reported only |
| SeqOneByOne:RandomBlockSize | 200 | power80 | `~.` | wald | 0.678 | 0.998 |  | reported only |
| SeqOneByOne:RandomBlockSize | 50 | power20 | `~1` | rand | 0.05 |  |  | reported only |
| SeqOneByOne:RandomBlockSize | 200 | power20 | `~1` | rand | 0.01 |  |  | reported only |
| SeqOneByOne:RandomBlockSize | 50 | power50 | `~1` | rand | 0.166 |  |  | reported only |
| SeqOneByOne:RandomBlockSize | 200 | power50 | `~1` | rand | 0.032 |  |  | reported only |
| SeqOneByOne:RandomBlockSize | 50 | power80 | `~1` | rand | 0.35 |  |  | reported only |
| SeqOneByOne:RandomBlockSize | 200 | power80 | `~1` | rand | 0.08 |  |  | reported only |
| SeqOneByOne:RandomBlockSize | 50 | power20 | `~1` | wald | 0.164 | 1 |  | reported only |
| SeqOneByOne:RandomBlockSize | 200 | power20 | `~1` | wald | 0.172 | 1 |  | reported only |
| SeqOneByOne:RandomBlockSize | 50 | power50 | `~1` | wald | 0.39 | 0.986 |  | reported only |
| SeqOneByOne:RandomBlockSize | 200 | power50 | `~1` | wald | 0.418 | 1 |  | reported only |
| SeqOneByOne:RandomBlockSize | 50 | power80 | `~1` | wald | 0.656 | 0.97 |  | reported only |
| SeqOneByOne:RandomBlockSize | 200 | power80 | `~1` | wald | 0.678 | 0.998 |  | reported only |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | power20 | `~.` | rand | 0.01 |  |  | reported only |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | power20 | `~.` | rand | 0.006 |  |  | reported only |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | power50 | `~.` | rand | 0.038 |  |  | reported only |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | power50 | `~.` | rand | 0.02 |  |  | reported only |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | power80 | `~.` | rand | 0.076 |  |  | reported only |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | power80 | `~.` | rand | 0.074 |  |  | reported only |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | power20 | `~.` | wald | 0.098 | 1 |  | reported only |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | power20 | `~.` | wald | 0.094 | 1 |  | reported only |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | power50 | `~.` | wald | 0.212 | 0.996 |  | reported only |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | power50 | `~.` | wald | 0.264 | 1 |  | reported only |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | power80 | `~.` | wald | 0.396 | 0.99 |  | reported only |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | power80 | `~.` | wald | 0.46 | 1 |  | reported only |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | power20 | `~1` | rand | 0.01 |  |  | reported only |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | power20 | `~1` | rand | 0.006 |  |  | reported only |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | power50 | `~1` | rand | 0.038 |  |  | reported only |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | power50 | `~1` | rand | 0.02 |  |  | reported only |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | power80 | `~1` | rand | 0.076 |  |  | reported only |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | power80 | `~1` | rand | 0.074 |  |  | reported only |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | power20 | `~1` | wald | 0.098 | 1 |  | reported only |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | power20 | `~1` | wald | 0.094 | 1 |  | reported only |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | power50 | `~1` | wald | 0.212 | 0.996 |  | reported only |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | power50 | `~1` | wald | 0.264 | 1 |  | reported only |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | power80 | `~1` | wald | 0.396 | 0.99 |  | reported only |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | power80 | `~1` | wald | 0.46 | 1 |  | reported only |
| SeqOneByOne:SPBR | 50 | power20 | `~.` | rand | 0.054 |  |  | reported only |
| SeqOneByOne:SPBR | 200 | power20 | `~.` | rand | 0.002 |  |  | reported only |
| SeqOneByOne:SPBR | 50 | power50 | `~.` | rand | 0.134 |  |  | reported only |
| SeqOneByOne:SPBR | 200 | power50 | `~.` | rand | 0.014 |  |  | reported only |
| SeqOneByOne:SPBR | 50 | power80 | `~.` | rand | 0.292 |  |  | reported only |
| SeqOneByOne:SPBR | 200 | power80 | `~.` | rand | 0.062 |  |  | reported only |
| SeqOneByOne:SPBR | 50 | power20 | `~.` | wald | 0.138 | 1 |  | reported only |
| SeqOneByOne:SPBR | 200 | power20 | `~.` | wald | 0.146 | 0.998 |  | reported only |
| SeqOneByOne:SPBR | 50 | power50 | `~.` | wald | 0.366 | 0.986 |  | reported only |
| SeqOneByOne:SPBR | 200 | power50 | `~.` | wald | 0.406 | 0.998 |  | reported only |
| SeqOneByOne:SPBR | 50 | power80 | `~.` | wald | 0.606 | 0.956 |  | reported only |
| SeqOneByOne:SPBR | 200 | power80 | `~.` | wald | 0.684 | 0.998 |  | reported only |
| SeqOneByOne:SPBR | 50 | power20 | `~1` | rand | 0.054 |  |  | reported only |
| SeqOneByOne:SPBR | 200 | power20 | `~1` | rand | 0.002 |  |  | reported only |
| SeqOneByOne:SPBR | 50 | power50 | `~1` | rand | 0.134 |  |  | reported only |
| SeqOneByOne:SPBR | 200 | power50 | `~1` | rand | 0.014 |  |  | reported only |
| SeqOneByOne:SPBR | 50 | power80 | `~1` | rand | 0.292 |  |  | reported only |
| SeqOneByOne:SPBR | 200 | power80 | `~1` | rand | 0.062 |  |  | reported only |
| SeqOneByOne:SPBR | 50 | power20 | `~1` | wald | 0.138 | 1 |  | reported only |
| SeqOneByOne:SPBR | 200 | power20 | `~1` | wald | 0.146 | 0.998 |  | reported only |
| SeqOneByOne:SPBR | 50 | power50 | `~1` | wald | 0.366 | 0.986 |  | reported only |
| SeqOneByOne:SPBR | 200 | power50 | `~1` | wald | 0.406 | 0.998 |  | reported only |
| SeqOneByOne:SPBR | 50 | power80 | `~1` | wald | 0.606 | 0.956 |  | reported only |
| SeqOneByOne:SPBR | 200 | power80 | `~1` | wald | 0.684 | 0.998 |  | reported only |
| SeqOneByOne:SPBR@0.2 | 50 | power20 | `~.` | rand | 0.022 |  |  | reported only |
| SeqOneByOne:SPBR@0.2 | 200 | power20 | `~.` | rand | 0.014 |  |  | reported only |
| SeqOneByOne:SPBR@0.2 | 50 | power50 | `~.` | rand | 0.054 |  |  | reported only |
| SeqOneByOne:SPBR@0.2 | 200 | power50 | `~.` | rand | 0.036 |  |  | reported only |
| SeqOneByOne:SPBR@0.2 | 50 | power80 | `~.` | rand | 0.096 |  |  | reported only |
| SeqOneByOne:SPBR@0.2 | 200 | power80 | `~.` | rand | 0.086 |  |  | reported only |
| SeqOneByOne:SPBR@0.2 | 50 | power20 | `~.` | wald | 0.094 | 0.996 |  | reported only |
| SeqOneByOne:SPBR@0.2 | 200 | power20 | `~.` | wald | 0.134 | 1 |  | reported only |
| SeqOneByOne:SPBR@0.2 | 50 | power50 | `~.` | wald | 0.212 | 0.996 |  | reported only |
| SeqOneByOne:SPBR@0.2 | 200 | power50 | `~.` | wald | 0.296 | 1 |  | reported only |
| SeqOneByOne:SPBR@0.2 | 50 | power80 | `~.` | wald | 0.374 | 0.996 |  | reported only |
| SeqOneByOne:SPBR@0.2 | 200 | power80 | `~.` | wald | 0.502 | 0.998 |  | reported only |
| SeqOneByOne:SPBR@0.2 | 50 | power20 | `~1` | rand | 0.022 |  |  | reported only |
| SeqOneByOne:SPBR@0.2 | 200 | power20 | `~1` | rand | 0.014 |  |  | reported only |
| SeqOneByOne:SPBR@0.2 | 50 | power50 | `~1` | rand | 0.054 |  |  | reported only |
| SeqOneByOne:SPBR@0.2 | 200 | power50 | `~1` | rand | 0.036 |  |  | reported only |
| SeqOneByOne:SPBR@0.2 | 50 | power80 | `~1` | rand | 0.096 |  |  | reported only |
| SeqOneByOne:SPBR@0.2 | 200 | power80 | `~1` | rand | 0.086 |  |  | reported only |
| SeqOneByOne:SPBR@0.2 | 50 | power20 | `~1` | wald | 0.094 | 0.996 |  | reported only |
| SeqOneByOne:SPBR@0.2 | 200 | power20 | `~1` | wald | 0.134 | 1 |  | reported only |
| SeqOneByOne:SPBR@0.2 | 50 | power50 | `~1` | wald | 0.212 | 0.996 |  | reported only |
| SeqOneByOne:SPBR@0.2 | 200 | power50 | `~1` | wald | 0.296 | 1 |  | reported only |
| SeqOneByOne:SPBR@0.2 | 50 | power80 | `~1` | wald | 0.374 | 0.996 |  | reported only |
| SeqOneByOne:SPBR@0.2 | 200 | power80 | `~1` | wald | 0.502 | 0.998 |  | reported only |
| SeqOneByOne:Urn | 50 | power20 | `~.` | rand | 0.04 |  |  | reported only |
| SeqOneByOne:Urn | 200 | power20 | `~.` | rand | 0.008 |  |  | reported only |
| SeqOneByOne:Urn | 50 | power50 | `~.` | rand | 0.12 |  |  | reported only |
| SeqOneByOne:Urn | 200 | power50 | `~.` | rand | 0.022 |  |  | reported only |
| SeqOneByOne:Urn | 50 | power80 | `~.` | rand | 0.35 |  |  | reported only |
| SeqOneByOne:Urn | 200 | power80 | `~.` | rand | 0.078 |  |  | reported only |
| SeqOneByOne:Urn | 50 | power20 | `~.` | wald | 0.166 | 0.998 |  | reported only |
| SeqOneByOne:Urn | 200 | power20 | `~.` | wald | 0.15 | 1 |  | reported only |
| SeqOneByOne:Urn | 50 | power50 | `~.` | wald | 0.364 | 0.98 |  | reported only |
| SeqOneByOne:Urn | 200 | power50 | `~.` | wald | 0.372 | 1 |  | reported only |
| SeqOneByOne:Urn | 50 | power80 | `~.` | wald | 0.622 | 0.954 |  | reported only |
| SeqOneByOne:Urn | 200 | power80 | `~.` | wald | 0.646 | 1 |  | reported only |
| SeqOneByOne:Urn | 50 | power20 | `~1` | rand | 0.04 |  |  | reported only |
| SeqOneByOne:Urn | 200 | power20 | `~1` | rand | 0.008 |  |  | reported only |
| SeqOneByOne:Urn | 50 | power50 | `~1` | rand | 0.12 |  |  | reported only |
| SeqOneByOne:Urn | 200 | power50 | `~1` | rand | 0.022 |  |  | reported only |
| SeqOneByOne:Urn | 50 | power80 | `~1` | rand | 0.35 |  |  | reported only |
| SeqOneByOne:Urn | 200 | power80 | `~1` | rand | 0.078 |  |  | reported only |
| SeqOneByOne:Urn | 50 | power20 | `~1` | wald | 0.166 | 0.998 |  | reported only |
| SeqOneByOne:Urn | 200 | power20 | `~1` | wald | 0.15 | 1 |  | reported only |
| SeqOneByOne:Urn | 50 | power50 | `~1` | wald | 0.364 | 0.98 |  | reported only |
| SeqOneByOne:Urn | 200 | power50 | `~1` | wald | 0.372 | 1 |  | reported only |
| SeqOneByOne:Urn | 50 | power80 | `~1` | wald | 0.622 | 0.954 |  | reported only |
| SeqOneByOne:Urn | 200 | power80 | `~1` | wald | 0.646 | 1 |  | reported only |

[← Campaign 2026-12-16-07f89a8a summary](README.md)
