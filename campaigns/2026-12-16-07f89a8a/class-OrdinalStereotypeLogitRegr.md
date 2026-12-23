[← Campaign 2026-12-16-07f89a8a summary](README.md)

# Class OrdinalStereotypeLogitRegr

Part of the [Classes index](classes.md). Response type: ordinal. Status: null effect complete, power effects complete. Verdict: **pass**.

<picture><source media="(prefers-color-scheme: dark)" srcset="figures/class-OrdinalStereotypeLogitRegr-dark.png"><img alt="OrdinalStereotypeLogitRegr convergence of the error with n" src="figures/class-OrdinalStereotypeLogitRegr.png"></picture>

Convergence verdicts (worst over designs, formulas and effects; provisional until the class is complete):

| procedure | metric | verdict |
|---|---|---|
| estimator | bias | faster |
| gradient | coverage | undetermined |
| lik_ratio | coverage | undetermined |
| score | coverage | undetermined |
| wald | coverage | undetermined |
| estimator | mse | faster |
| gradient | se_ratio | undetermined |
| lik_ratio | se_ratio | undetermined |
| score | se_ratio | undetermined |
| wald | se_ratio | undetermined |
| gradient | size | undetermined |
| lik_ratio | size | undetermined |
| rand | size | not applicable |
| score | size | undetermined |
| wald | size | undetermined |

Null effect: 489 cells (0 failing). Size, coverage and bias / SD against the level each is held to.

| design | n | formula | procedure | size | coverage | bias / SD | size level | coverage level | verdict |
|---|---|---|---|---|---|---|---|---|---|
| Fixed:Bernoulli | 50 | `~.` | gradient | 0.103 | 0.91 | 0.011 | 0.1 | 0.9 | ok |
| Fixed:Bernoulli | 200 | `~.` | gradient | 0.074 | 0.926 | 0.022 | 0.1 | 0.9 | ok |
| Fixed:Bernoulli | 1000 | `~.` | gradient | 0.052 | 0.948 | -0.054 | 0.0525 | 0.948 | ok |
| Fixed:Bernoulli | 50 | `~.` | lik_ratio | 0.0393 | 0.934 | 0.011 | 0.1 | 0.9 | ok |
| Fixed:Bernoulli | 200 | `~.` | lik_ratio | 0.05 | 0.949 | 0.022 | 0.1 | 0.9 | ok |
| Fixed:Bernoulli | 1000 | `~.` | lik_ratio | 0.049 | 0.951 | -0.054 | 0.0525 | 0.948 | ok |
| Fixed:Bernoulli | 50 | `~.` | rand | 0.046 |  | 0.011 | 0.05 | 0.95 | ok |
| Fixed:Bernoulli | 200 | `~.` | rand | 0.059 |  | 0.022 | 0.05 | 0.95 | ok |
| Fixed:Bernoulli | 1000 | `~.` | rand | 0.047 |  | -0.054 | 0.05 | 0.95 | ok |
| Fixed:Bernoulli | 50 | `~.` | score | 0.0373 | 0.945 | 0.011 | 0.1 | 0.9 | ok |
| Fixed:Bernoulli | 200 | `~.` | score | 0.051 | 0.948 | 0.022 | 0.1 | 0.9 | ok |
| Fixed:Bernoulli | 1000 | `~.` | score | 0.048 | 0.952 | -0.054 | 0.0525 | 0.948 | ok |
| Fixed:Bernoulli | 50 | `~.` | wald | 0.043 | 0.957 | 0.011 | 0.1 | 0.9 | ok |
| Fixed:Bernoulli | 200 | `~.` | wald | 0.053 | 0.947 | 0.022 | 0.1 | 0.9 | ok |
| Fixed:Bernoulli | 1000 | `~.` | wald | 0.049 | 0.951 | -0.054 | 0.0525 | 0.948 | ok |
| Fixed:Bernoulli@0.2 | 50 | `~.` | gradient | 0.115 | 0.93 | 0.031 | 0.1 | 0.9 | ok |
| Fixed:Bernoulli@0.2 | 200 | `~.` | gradient | 0.066 | 0.934 | 0.038 | 0.1 | 0.9 | ok |
| Fixed:Bernoulli@0.2 | 1000 | `~.` | gradient | 0.055 | 0.945 | 0.018 | 0.0625 | 0.938 | ok |
| Fixed:Bernoulli@0.2 | 50 | `~.` | lik_ratio | 0.0396 | 0.95 | 0.031 | 0.1 | 0.9 | ok |
| Fixed:Bernoulli@0.2 | 200 | `~.` | lik_ratio | 0.046 | 0.952 | 0.038 | 0.1 | 0.9 | ok |
| Fixed:Bernoulli@0.2 | 1000 | `~.` | lik_ratio | 0.052 | 0.948 | 0.018 | 0.0625 | 0.938 | ok |
| Fixed:Bernoulli@0.2 | 50 | `~.` | rand | 0.042 |  | 0.031 | 0.05 | 0.95 | ok |
| Fixed:Bernoulli@0.2 | 200 | `~.` | rand | 0.05 |  | 0.038 | 0.05 | 0.95 | ok |
| Fixed:Bernoulli@0.2 | 1000 | `~.` | rand | 0.05 |  | 0.018 | 0.05 | 0.95 | ok |
| Fixed:Bernoulli@0.2 | 50 | `~.` | score | 0.0233 | 0.952 | 0.031 | 0.1 | 0.9 | ok |
| Fixed:Bernoulli@0.2 | 200 | `~.` | score | 0.047 | 0.953 | 0.038 | 0.1 | 0.9 | ok |
| Fixed:Bernoulli@0.2 | 1000 | `~.` | score | 0.052 | 0.948 | 0.018 | 0.0625 | 0.938 | ok |
| Fixed:Bernoulli@0.2 | 50 | `~.` | wald | 0.0394 | 0.961 | 0.031 | 0.1 | 0.9 | ok |
| Fixed:Bernoulli@0.2 | 200 | `~.` | wald | 0.051 | 0.949 | 0.038 | 0.1 | 0.9 | ok |
| Fixed:Bernoulli@0.2 | 1000 | `~.` | wald | 0.053 | 0.947 | 0.018 | 0.0625 | 0.938 | ok |
| Fixed:BinaryMatch | 50 | `~.` | gradient | 0.111 | 0.895 | 0.0018 | 0.1 | 0.9 | ok |
| Fixed:BinaryMatch | 200 | `~.` | gradient | 0.061 | 0.939 | 0.036 | 0.1 | 0.9 | ok |
| Fixed:BinaryMatch | 1000 | `~.` | gradient | 0.064 | 0.936 | 0.0074 | 0.0525 | 0.948 | ok |
| Fixed:BinaryMatch | 50 | `~.` | lik_ratio | 0.0465 | 0.913 | 0.0018 | 0.1 | 0.9 | ok |
| Fixed:BinaryMatch | 200 | `~.` | lik_ratio | 0.049 | 0.951 | 0.036 | 0.1 | 0.9 | ok |
| Fixed:BinaryMatch | 1000 | `~.` | lik_ratio | 0.062 | 0.938 | 0.0074 | 0.0525 | 0.948 | ok |
| Fixed:BinaryMatch | 50 | `~.` | rand | 0.063 |  | 0.0018 | 0.05 | 0.95 | ok |
| Fixed:BinaryMatch | 200 | `~.` | rand | 0.057 |  | 0.036 | 0.05 | 0.95 | ok |
| Fixed:BinaryMatch | 1000 | `~.` | rand | 0.059 |  | 0.0074 | 0.05 | 0.95 | ok |
| Fixed:BinaryMatch | 50 | `~.` | score | 0.0404 | 0.928 | 0.0018 | 0.1 | 0.9 | ok |
| Fixed:BinaryMatch | 200 | `~.` | score | 0.052 | 0.948 | 0.036 | 0.1 | 0.9 | ok |
| Fixed:BinaryMatch | 1000 | `~.` | score | 0.062 | 0.938 | 0.0074 | 0.0525 | 0.948 | ok |
| Fixed:BinaryMatch | 50 | `~.` | wald | 0.04 | 0.96 | 0.0018 | 0.1 | 0.9 | ok |
| Fixed:BinaryMatch | 200 | `~.` | wald | 0.052 | 0.948 | 0.036 | 0.1 | 0.9 | ok |
| Fixed:BinaryMatch | 1000 | `~.` | wald | 0.06 | 0.94 | 0.0074 | 0.0525 | 0.948 | ok |
| Fixed:Blocking | 50 | `~.` | gradient | 0.0926 | 0.912 | 0.0013 | 0.1 | 0.9 | ok |
| Fixed:Blocking | 200 | `~.` | gradient | 0.051 | 0.949 | 0.0033 | 0.1 | 0.9 | ok |
| Fixed:Blocking | 1000 | `~.` | gradient | 0.045 | 0.955 | -0.033 | 0.0525 | 0.948 | ok |
| Fixed:Blocking | 50 | `~.` | lik_ratio | 0.0262 | 0.935 | 0.0013 | 0.1 | 0.9 | ok |
| Fixed:Blocking | 200 | `~.` | lik_ratio | 0.038 | 0.962 | 0.0033 | 0.1 | 0.9 | ok |
| Fixed:Blocking | 1000 | `~.` | lik_ratio | 0.042 | 0.958 | -0.033 | 0.0525 | 0.948 | ok |
| Fixed:Blocking | 50 | `~.` | rand | 0.04 |  | 0.0013 | 0.05 | 0.95 | ok |
| Fixed:Blocking | 200 | `~.` | rand | 0.044 |  | 0.0033 | 0.05 | 0.95 | ok |
| Fixed:Blocking | 1000 | `~.` | rand | 0.042 |  | -0.033 | 0.05 | 0.95 | ok |
| Fixed:Blocking | 50 | `~.` | score | 0.0272 | 0.943 | 0.0013 | 0.1 | 0.9 | ok |
| Fixed:Blocking | 200 | `~.` | score | 0.04 | 0.96 | 0.0033 | 0.1 | 0.9 | ok |
| Fixed:Blocking | 1000 | `~.` | score | 0.043 | 0.957 | -0.033 | 0.0525 | 0.948 | ok |
| Fixed:Blocking | 50 | `~.` | wald | 0.034 | 0.966 | 0.0013 | 0.1 | 0.9 | ok |
| Fixed:Blocking | 200 | `~.` | wald | 0.04 | 0.96 | 0.0033 | 0.1 | 0.9 | ok |
| Fixed:Blocking | 1000 | `~.` | wald | 0.043 | 0.957 | -0.033 | 0.0525 | 0.948 | ok |
| Fixed:Blocking@0.2 | 50 | `~.` | gradient | 0.0968 | 0.925 | 0.021 | 0.1 | 0.9 | ok |
| Fixed:Blocking@0.2 | 200 | `~.` | gradient | 0.056 | 0.944 | -0.054 | 0.1 | 0.9 | ok |
| Fixed:Blocking@0.2 | 1000 | `~.` | gradient | 0.064 | 0.936 | 0.0091 | 0.0625 | 0.938 | ok |
| Fixed:Blocking@0.2 | 50 | `~.` | lik_ratio | 0.0292 | 0.943 | 0.021 | 0.1 | 0.9 | ok |
| Fixed:Blocking@0.2 | 200 | `~.` | lik_ratio | 0.038 | 0.962 | -0.054 | 0.1 | 0.9 | ok |
| Fixed:Blocking@0.2 | 1000 | `~.` | lik_ratio | 0.058 | 0.942 | 0.0091 | 0.0625 | 0.938 | ok |
| Fixed:Blocking@0.2 | 50 | `~.` | rand | 0.048 |  | 0.021 | 0.05 | 0.95 | ok |
| Fixed:Blocking@0.2 | 200 | `~.` | rand | 0.047 |  | -0.054 | 0.05 | 0.95 | ok |
| Fixed:Blocking@0.2 | 1000 | `~.` | rand | 0.057 |  | 0.0091 | 0.05 | 0.95 | ok |
| Fixed:Blocking@0.2 | 50 | `~.` | score | 0.0212 | 0.946 | 0.021 | 0.1 | 0.9 | ok |
| Fixed:Blocking@0.2 | 200 | `~.` | score | 0.038 | 0.962 | -0.054 | 0.1 | 0.9 | ok |
| Fixed:Blocking@0.2 | 1000 | `~.` | score | 0.058 | 0.942 | 0.0091 | 0.0625 | 0.938 | ok |
| Fixed:Blocking@0.2 | 50 | `~.` | wald | 0.0411 | 0.959 | 0.021 | 0.1 | 0.9 | ok |
| Fixed:Blocking@0.2 | 200 | `~.` | wald | 0.044 | 0.956 | -0.054 | 0.1 | 0.9 | ok |
| Fixed:Blocking@0.2 | 1000 | `~.` | wald | 0.057 | 0.943 | 0.0091 | 0.0625 | 0.938 | ok |
| Fixed:Greedy | 50 | `~.` | gradient | 0.104 | 0.903 | 0.02 | 0.1 | 0.9 | ok |
| Fixed:Greedy | 200 | `~.` | gradient | 0.067 | 0.933 | -0.044 | 0.1 | 0.9 | ok |
| Fixed:Greedy | 1000 | `~.` | gradient | 0.056 | 0.944 | -0.024 | 0.0525 | 0.948 | ok |
| Fixed:Greedy | 50 | `~.` | lik_ratio | 0.0443 | 0.922 | 0.02 | 0.1 | 0.9 | ok |
| Fixed:Greedy | 200 | `~.` | lik_ratio | 0.046 | 0.954 | -0.044 | 0.1 | 0.9 | ok |
| Fixed:Greedy | 1000 | `~.` | lik_ratio | 0.053 | 0.947 | -0.024 | 0.0525 | 0.948 | ok |
| Fixed:Greedy | 50 | `~.` | rand | 0.054 |  | 0.02 | 0.05 | 0.95 | ok |
| Fixed:Greedy | 200 | `~.` | rand | 0.051 |  | -0.044 | 0.05 | 0.95 | ok |
| Fixed:Greedy | 1000 | `~.` | rand | 0.06 |  | -0.024 | 0.05 | 0.95 | ok |
| Fixed:Greedy | 50 | `~.` | score | 0.0403 | 0.932 | 0.02 | 0.1 | 0.9 | ok |
| Fixed:Greedy | 200 | `~.` | score | 0.046 | 0.954 | -0.044 | 0.1 | 0.9 | ok |
| Fixed:Greedy | 1000 | `~.` | score | 0.053 | 0.947 | -0.024 | 0.0525 | 0.948 | ok |
| Fixed:Greedy | 50 | `~.` | wald | 0.046 | 0.954 | 0.02 | 0.1 | 0.9 | ok |
| Fixed:Greedy | 200 | `~.` | wald | 0.047 | 0.953 | -0.044 | 0.1 | 0.9 | ok |
| Fixed:Greedy | 1000 | `~.` | wald | 0.051 | 0.949 | -0.024 | 0.0525 | 0.948 | ok |
| Fixed:Greedy@0.2 | 50 | `~.` | gradient | 0.101 | 0.922 | 0.047 | 0.1 | 0.9 | ok |
| Fixed:Greedy@0.2 | 200 | `~.` | gradient | 0.059 | 0.941 | 0.025 | 0.1 | 0.9 | ok |
| Fixed:Greedy@0.2 | 1000 | `~.` | gradient | 0.05 | 0.95 | -0.017 | 0.0625 | 0.938 | ok |
| Fixed:Greedy@0.2 | 50 | `~.` | lik_ratio | 0.0283 | 0.942 | 0.047 | 0.1 | 0.9 | ok |
| Fixed:Greedy@0.2 | 200 | `~.` | lik_ratio | 0.041 | 0.959 | 0.025 | 0.1 | 0.9 | ok |
| Fixed:Greedy@0.2 | 1000 | `~.` | lik_ratio | 0.047 | 0.953 | -0.017 | 0.0625 | 0.938 | ok |
| Fixed:Greedy@0.2 | 50 | `~.` | rand | 0.049 |  | 0.047 | 0.05 | 0.95 | ok |
| Fixed:Greedy@0.2 | 200 | `~.` | rand | 0.043 |  | 0.025 | 0.05 | 0.95 | ok |
| Fixed:Greedy@0.2 | 1000 | `~.` | rand | 0.049 |  | -0.017 | 0.05 | 0.95 | ok |
| Fixed:Greedy@0.2 | 50 | `~.` | score | 0.0212 | 0.944 | 0.047 | 0.1 | 0.9 | ok |
| Fixed:Greedy@0.2 | 200 | `~.` | score | 0.04 | 0.96 | 0.025 | 0.1 | 0.9 | ok |
| Fixed:Greedy@0.2 | 1000 | `~.` | score | 0.047 | 0.953 | -0.017 | 0.0625 | 0.938 | ok |
| Fixed:Greedy@0.2 | 50 | `~.` | wald | 0.0401 | 0.96 | 0.047 | 0.1 | 0.9 | ok |
| Fixed:Greedy@0.2 | 200 | `~.` | wald | 0.043 | 0.957 | 0.025 | 0.1 | 0.9 | ok |
| Fixed:Greedy@0.2 | 1000 | `~.` | wald | 0.048 | 0.952 | -0.017 | 0.0625 | 0.938 | ok |
| Fixed:GreedyDOptimal | 50 | `~.` | gradient | 0.104 | 0.903 | 0.02 | 0.1 | 0.9 | ok |
| Fixed:GreedyDOptimal | 200 | `~.` | gradient | 0.067 | 0.933 | -0.043 | 0.1 | 0.9 | ok |
| Fixed:GreedyDOptimal | 1000 | `~.` | gradient | 0.053 | 0.947 | -0.021 | 0.0525 | 0.948 | ok |
| Fixed:GreedyDOptimal | 50 | `~.` | lik_ratio | 0.0443 | 0.922 | 0.02 | 0.1 | 0.9 | ok |
| Fixed:GreedyDOptimal | 200 | `~.` | lik_ratio | 0.046 | 0.954 | -0.043 | 0.1 | 0.9 | ok |
| Fixed:GreedyDOptimal | 1000 | `~.` | lik_ratio | 0.049 | 0.951 | -0.021 | 0.0525 | 0.948 | ok |
| Fixed:GreedyDOptimal | 50 | `~.` | rand | 0.054 |  | 0.02 | 0.05 | 0.95 | ok |
| Fixed:GreedyDOptimal | 200 | `~.` | rand | 0.051 |  | -0.043 | 0.05 | 0.95 | ok |
| Fixed:GreedyDOptimal | 1000 | `~.` | rand | 0.051 |  | -0.021 | 0.05 | 0.95 | ok |
| Fixed:GreedyDOptimal | 50 | `~.` | score | 0.0403 | 0.932 | 0.02 | 0.1 | 0.9 | ok |
| Fixed:GreedyDOptimal | 200 | `~.` | score | 0.046 | 0.954 | -0.043 | 0.1 | 0.9 | ok |
| Fixed:GreedyDOptimal | 1000 | `~.` | score | 0.05 | 0.95 | -0.021 | 0.0525 | 0.948 | ok |
| Fixed:GreedyDOptimal | 50 | `~.` | wald | 0.046 | 0.954 | 0.02 | 0.1 | 0.9 | ok |
| Fixed:GreedyDOptimal | 200 | `~.` | wald | 0.047 | 0.953 | -0.043 | 0.1 | 0.9 | ok |
| Fixed:GreedyDOptimal | 1000 | `~.` | wald | 0.049 | 0.951 | -0.021 | 0.0525 | 0.948 | ok |
| Fixed:GreedyDOptimal@0.2 | 50 | `~.` | gradient | 0.101 | 0.922 | 0.047 | 0.1 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 200 | `~.` | gradient | 0.059 | 0.941 | 0.025 | 0.1 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 1000 | `~.` | gradient | 0.05 | 0.95 | -0.0092 | 0.0625 | 0.938 | ok |
| Fixed:GreedyDOptimal@0.2 | 50 | `~.` | lik_ratio | 0.0283 | 0.942 | 0.047 | 0.1 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 200 | `~.` | lik_ratio | 0.041 | 0.959 | 0.025 | 0.1 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 1000 | `~.` | lik_ratio | 0.045 | 0.955 | -0.0092 | 0.0625 | 0.938 | ok |
| Fixed:GreedyDOptimal@0.2 | 50 | `~.` | rand | 0.049 |  | 0.047 | 0.05 | 0.95 | ok |
| Fixed:GreedyDOptimal@0.2 | 200 | `~.` | rand | 0.043 |  | 0.025 | 0.05 | 0.95 | ok |
| Fixed:GreedyDOptimal@0.2 | 1000 | `~.` | rand | 0.04 |  | -0.0092 | 0.05 | 0.95 | ok |
| Fixed:GreedyDOptimal@0.2 | 50 | `~.` | score | 0.0212 | 0.944 | 0.047 | 0.1 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 200 | `~.` | score | 0.04 | 0.96 | 0.025 | 0.1 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 1000 | `~.` | score | 0.044 | 0.956 | -0.0092 | 0.0625 | 0.938 | ok |
| Fixed:GreedyDOptimal@0.2 | 50 | `~.` | wald | 0.0401 | 0.96 | 0.047 | 0.1 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 200 | `~.` | wald | 0.043 | 0.957 | 0.025 | 0.1 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 1000 | `~.` | wald | 0.045 | 0.955 | -0.0092 | 0.0625 | 0.938 | ok |
| Fixed:iBCRD | 50 | `~.` | gradient | 0.0939 | 0.909 | 0.022 | 0.1 | 0.9 | ok |
| Fixed:iBCRD | 200 | `~.` | gradient | 0.049 | 0.951 | 0.0048 | 0.1 | 0.9 | ok |
| Fixed:iBCRD | 1000 | `~.` | gradient | 0.062 | 0.938 | 0.023 | 0.0525 | 0.948 | ok |
| Fixed:iBCRD | 50 | `~.` | lik_ratio | 0.0424 | 0.923 | 0.022 | 0.1 | 0.9 | ok |
| Fixed:iBCRD | 200 | `~.` | lik_ratio | 0.036 | 0.964 | 0.0048 | 0.1 | 0.9 | ok |
| Fixed:iBCRD | 1000 | `~.` | lik_ratio | 0.061 | 0.939 | 0.023 | 0.0525 | 0.948 | ok |
| Fixed:iBCRD | 50 | `~.` | rand | 0.049 |  | 0.022 | 0.05 | 0.95 | ok |
| Fixed:iBCRD | 200 | `~.` | rand | 0.037 |  | 0.0048 | 0.05 | 0.95 | ok |
| Fixed:iBCRD | 1000 | `~.` | rand | 0.06 |  | 0.023 | 0.05 | 0.95 | ok |
| Fixed:iBCRD | 50 | `~.` | score | 0.0384 | 0.935 | 0.022 | 0.1 | 0.9 | ok |
| Fixed:iBCRD | 200 | `~.` | score | 0.035 | 0.965 | 0.0048 | 0.1 | 0.9 | ok |
| Fixed:iBCRD | 1000 | `~.` | score | 0.061 | 0.939 | 0.023 | 0.0525 | 0.948 | ok |
| Fixed:iBCRD | 50 | `~.` | wald | 0.047 | 0.953 | 0.022 | 0.1 | 0.9 | ok |
| Fixed:iBCRD | 200 | `~.` | wald | 0.035 | 0.965 | 0.0048 | 0.1 | 0.9 | ok |
| Fixed:iBCRD | 1000 | `~.` | wald | 0.059 | 0.941 | 0.023 | 0.0525 | 0.948 | ok |
| Fixed:iBCRD@0.2 | 50 | `~.` | gradient | 0.102 | 0.929 | 0.095 | 0.1 | 0.9 | ok |
| Fixed:iBCRD@0.2 | 200 | `~.` | gradient | 0.0681 | 0.932 | -0.015 | 0.1 | 0.9 | ok |
| Fixed:iBCRD@0.2 | 1000 | `~.` | gradient | 0.055 | 0.945 | -0.028 | 0.0625 | 0.938 | ok |
| Fixed:iBCRD@0.2 | 50 | `~.` | lik_ratio | 0.0344 | 0.946 | 0.095 | 0.1 | 0.9 | ok |
| Fixed:iBCRD@0.2 | 200 | `~.` | lik_ratio | 0.037 | 0.963 | -0.015 | 0.1 | 0.9 | ok |
| Fixed:iBCRD@0.2 | 1000 | `~.` | lik_ratio | 0.05 | 0.95 | -0.028 | 0.0625 | 0.938 | ok |
| Fixed:iBCRD@0.2 | 50 | `~.` | rand | 0.046 |  | 0.095 | 0.05 | 0.95 | ok |
| Fixed:iBCRD@0.2 | 200 | `~.` | rand | 0.047 |  | -0.015 | 0.05 | 0.95 | ok |
| Fixed:iBCRD@0.2 | 1000 | `~.` | rand | 0.05 |  | -0.028 | 0.05 | 0.95 | ok |
| Fixed:iBCRD@0.2 | 50 | `~.` | score | 0.0263 | 0.945 | 0.095 | 0.1 | 0.9 | ok |
| Fixed:iBCRD@0.2 | 200 | `~.` | score | 0.04 | 0.96 | -0.015 | 0.1 | 0.9 | ok |
| Fixed:iBCRD@0.2 | 1000 | `~.` | score | 0.05 | 0.95 | -0.028 | 0.0625 | 0.938 | ok |
| Fixed:iBCRD@0.2 | 50 | `~.` | wald | 0.0492 | 0.951 | 0.095 | 0.1 | 0.9 | ok |
| Fixed:iBCRD@0.2 | 200 | `~.` | wald | 0.05 | 0.95 | -0.015 | 0.1 | 0.9 | ok |
| Fixed:iBCRD@0.2 | 1000 | `~.` | wald | 0.05 | 0.95 | -0.028 | 0.0625 | 0.938 | ok |
| Fixed:MatchingGreedyPairSwitching | 50 | `~.` | gradient | 0.112 | 0.892 | 0.036 | 0.1 | 0.9 | ok |
| Fixed:MatchingGreedyPairSwitching | 200 | `~.` | gradient | 0.067 | 0.933 | 0.036 | 0.1 | 0.9 | ok |
| Fixed:MatchingGreedyPairSwitching | 1000 | `~.` | gradient | 0.051 | 0.949 | -0.041 | 0.0525 | 0.948 | ok |
| Fixed:MatchingGreedyPairSwitching | 50 | `~.` | lik_ratio | 0.0482 | 0.908 | 0.036 | 0.1 | 0.9 | ok |
| Fixed:MatchingGreedyPairSwitching | 200 | `~.` | lik_ratio | 0.05 | 0.95 | 0.036 | 0.1 | 0.9 | ok |
| Fixed:MatchingGreedyPairSwitching | 1000 | `~.` | lik_ratio | 0.048 | 0.952 | -0.041 | 0.0525 | 0.948 | ok |
| Fixed:MatchingGreedyPairSwitching | 50 | `~.` | rand | 0.066 |  | 0.036 | 0.05 | 0.95 | ok |
| Fixed:MatchingGreedyPairSwitching | 200 | `~.` | rand | 0.052 |  | 0.036 | 0.05 | 0.95 | ok |
| Fixed:MatchingGreedyPairSwitching | 1000 | `~.` | rand | 0.048 |  | -0.041 | 0.05 | 0.95 | ok |
| Fixed:MatchingGreedyPairSwitching | 50 | `~.` | score | 0.0422 | 0.934 | 0.036 | 0.1 | 0.9 | ok |
| Fixed:MatchingGreedyPairSwitching | 200 | `~.` | score | 0.05 | 0.95 | 0.036 | 0.1 | 0.9 | ok |
| Fixed:MatchingGreedyPairSwitching | 1000 | `~.` | score | 0.048 | 0.952 | -0.041 | 0.0525 | 0.948 | ok |
| Fixed:MatchingGreedyPairSwitching | 50 | `~.` | wald | 0.043 | 0.957 | 0.036 | 0.1 | 0.9 | ok |
| Fixed:MatchingGreedyPairSwitching | 200 | `~.` | wald | 0.049 | 0.951 | 0.036 | 0.1 | 0.9 | ok |
| Fixed:MatchingGreedyPairSwitching | 1000 | `~.` | wald | 0.047 | 0.953 | -0.041 | 0.0525 | 0.948 | ok |
| Fixed:Optimal | 50 | `~.` | gradient | 0.0903 | 0.916 | -0.045 | 0.1 | 0.9 | ok |
| Fixed:Optimal | 200 | `~.` | gradient | 0.072 | 0.928 | -0.016 | 0.1 | 0.9 | ok |
| Fixed:Optimal | 1000 | `~.` | gradient | 0.037 | 0.963 | -0.00086 | 0.0525 | 0.948 | ok |
| Fixed:Optimal | 50 | `~.` | lik_ratio | 0.0351 | 0.939 | -0.045 | 0.1 | 0.9 | ok |
| Fixed:Optimal | 200 | `~.` | lik_ratio | 0.049 | 0.951 | -0.016 | 0.1 | 0.9 | ok |
| Fixed:Optimal | 1000 | `~.` | lik_ratio | 0.035 | 0.965 | -0.00086 | 0.0525 | 0.948 | ok |
| Fixed:Optimal | 50 | `~.` | score | 0.0281 | 0.945 | -0.045 | 0.1 | 0.9 | ok |
| Fixed:Optimal | 200 | `~.` | score | 0.048 | 0.952 | -0.016 | 0.1 | 0.9 | ok |
| Fixed:Optimal | 1000 | `~.` | score | 0.035 | 0.965 | -0.00086 | 0.0525 | 0.948 | ok |
| Fixed:Optimal | 50 | `~.` | wald | 0.042 | 0.958 | -0.045 | 0.1 | 0.9 | ok |
| Fixed:Optimal | 200 | `~.` | wald | 0.049 | 0.951 | -0.016 | 0.1 | 0.9 | ok |
| Fixed:Optimal | 1000 | `~.` | wald | 0.034 | 0.966 | -0.00086 | 0.0525 | 0.948 | ok |
| Fixed:Optimal@0.2 | 50 | `~.` | gradient | 0.105 | 0.928 | 0.093 | 0.1 | 0.9 | ok |
| Fixed:Optimal@0.2 | 200 | `~.` | gradient | 0.0661 | 0.934 | 0.047 | 0.1 | 0.9 | ok |
| Fixed:Optimal@0.2 | 1000 | `~.` | gradient | 0.046 | 0.954 | 0.023 | 0.0625 | 0.938 | ok |
| Fixed:Optimal@0.2 | 50 | `~.` | lik_ratio | 0.0332 | 0.947 | 0.093 | 0.1 | 0.9 | ok |
| Fixed:Optimal@0.2 | 200 | `~.` | lik_ratio | 0.045 | 0.957 | 0.047 | 0.1 | 0.9 | ok |
| Fixed:Optimal@0.2 | 1000 | `~.` | lik_ratio | 0.043 | 0.957 | 0.023 | 0.0625 | 0.938 | ok |
| Fixed:Optimal@0.2 | 50 | `~.` | score | 0.0312 | 0.948 | 0.093 | 0.1 | 0.9 | ok |
| Fixed:Optimal@0.2 | 200 | `~.` | score | 0.041 | 0.959 | 0.047 | 0.1 | 0.9 | ok |
| Fixed:Optimal@0.2 | 1000 | `~.` | score | 0.043 | 0.957 | 0.023 | 0.0625 | 0.938 | ok |
| Fixed:Optimal@0.2 | 50 | `~.` | wald | 0.0492 | 0.951 | 0.093 | 0.1 | 0.9 | ok |
| Fixed:Optimal@0.2 | 200 | `~.` | wald | 0.05 | 0.95 | 0.047 | 0.1 | 0.9 | ok |
| Fixed:Optimal@0.2 | 1000 | `~.` | wald | 0.042 | 0.958 | 0.023 | 0.0625 | 0.938 | ok |
| Fixed:OptimalBlocks | 50 | `~.` | gradient | 0.101 | 0.902 | -0.0089 | 0.1 | 0.9 | ok |
| Fixed:OptimalBlocks | 200 | `~.` | gradient | 0.048 | 0.952 | -0.033 | 0.1 | 0.9 | ok |
| Fixed:OptimalBlocks | 1000 | `~.` | gradient | 0.05 | 0.95 | -0.022 | 0.0525 | 0.948 | ok |
| Fixed:OptimalBlocks | 50 | `~.` | lik_ratio | 0.0432 | 0.927 | -0.0089 | 0.1 | 0.9 | ok |
| Fixed:OptimalBlocks | 200 | `~.` | lik_ratio | 0.039 | 0.961 | -0.033 | 0.1 | 0.9 | ok |
| Fixed:OptimalBlocks | 1000 | `~.` | lik_ratio | 0.048 | 0.952 | -0.022 | 0.0525 | 0.948 | ok |
| Fixed:OptimalBlocks | 50 | `~.` | rand | 0.05 |  | -0.0089 | 0.05 | 0.95 | ok |
| Fixed:OptimalBlocks | 200 | `~.` | rand | 0.042 |  | -0.033 | 0.05 | 0.95 | ok |
| Fixed:OptimalBlocks | 1000 | `~.` | rand | 0.047 |  | -0.022 | 0.05 | 0.95 | ok |
| Fixed:OptimalBlocks | 50 | `~.` | score | 0.0432 | 0.939 | -0.0089 | 0.1 | 0.9 | ok |
| Fixed:OptimalBlocks | 200 | `~.` | score | 0.041 | 0.96 | -0.033 | 0.1 | 0.9 | ok |
| Fixed:OptimalBlocks | 1000 | `~.` | score | 0.048 | 0.952 | -0.022 | 0.0525 | 0.948 | ok |
| Fixed:OptimalBlocks | 50 | `~.` | wald | 0.047 | 0.953 | -0.0089 | 0.1 | 0.9 | ok |
| Fixed:OptimalBlocks | 200 | `~.` | wald | 0.041 | 0.959 | -0.033 | 0.1 | 0.9 | ok |
| Fixed:OptimalBlocks | 1000 | `~.` | wald | 0.05 | 0.95 | -0.022 | 0.0525 | 0.948 | ok |
| Fixed:OptimalBlocks@0.2 | 50 | `~.` | gradient | 0.106 | 0.928 | 0.075 | 0.1 | 0.9 | ok |
| Fixed:OptimalBlocks@0.2 | 200 | `~.` | gradient | 0.06 | 0.94 | 0.014 | 0.1 | 0.9 | ok |
| Fixed:OptimalBlocks@0.2 | 1000 | `~.` | gradient | 0.047 | 0.953 | -0.068 | 0.0625 | 0.938 | ok |
| Fixed:OptimalBlocks@0.2 | 50 | `~.` | lik_ratio | 0.0272 | 0.954 | 0.075 | 0.1 | 0.9 | ok |
| Fixed:OptimalBlocks@0.2 | 200 | `~.` | lik_ratio | 0.046 | 0.953 | 0.014 | 0.1 | 0.9 | ok |
| Fixed:OptimalBlocks@0.2 | 1000 | `~.` | lik_ratio | 0.047 | 0.953 | -0.068 | 0.0625 | 0.938 | ok |
| Fixed:OptimalBlocks@0.2 | 50 | `~.` | rand | 0.042 |  | 0.075 | 0.05 | 0.95 | ok |
| Fixed:OptimalBlocks@0.2 | 200 | `~.` | rand | 0.05 |  | 0.014 | 0.05 | 0.95 | ok |
| Fixed:OptimalBlocks@0.2 | 1000 | `~.` | rand | 0.045 |  | -0.068 | 0.05 | 0.95 | ok |
| Fixed:OptimalBlocks@0.2 | 50 | `~.` | score | 0.0252 | 0.956 | 0.075 | 0.1 | 0.9 | ok |
| Fixed:OptimalBlocks@0.2 | 200 | `~.` | score | 0.044 | 0.956 | 0.014 | 0.1 | 0.9 | ok |
| Fixed:OptimalBlocks@0.2 | 1000 | `~.` | score | 0.047 | 0.953 | -0.068 | 0.0625 | 0.938 | ok |
| Fixed:OptimalBlocks@0.2 | 50 | `~.` | wald | 0.0431 | 0.957 | 0.075 | 0.1 | 0.9 | ok |
| Fixed:OptimalBlocks@0.2 | 200 | `~.` | wald | 0.046 | 0.954 | 0.014 | 0.1 | 0.9 | ok |
| Fixed:OptimalBlocks@0.2 | 1000 | `~.` | wald | 0.044 | 0.956 | -0.068 | 0.0625 | 0.938 | ok |
| Fixed:Rerandomization | 50 | `~.` | gradient | 0.0964 | 0.908 | -0.0092 | 0.1 | 0.9 | ok |
| Fixed:Rerandomization | 200 | `~.` | gradient | 0.074 | 0.926 | 0.015 | 0.1 | 0.9 | ok |
| Fixed:Rerandomization | 1000 | `~.` | gradient | 0.049 | 0.951 | 0.0031 | 0.0525 | 0.948 | ok |
| Fixed:Rerandomization | 50 | `~.` | lik_ratio | 0.0402 | 0.922 | -0.0092 | 0.1 | 0.9 | ok |
| Fixed:Rerandomization | 200 | `~.` | lik_ratio | 0.055 | 0.945 | 0.015 | 0.1 | 0.9 | ok |
| Fixed:Rerandomization | 1000 | `~.` | lik_ratio | 0.047 | 0.953 | 0.0031 | 0.0525 | 0.948 | ok |
| Fixed:Rerandomization | 50 | `~.` | rand | 0.054 |  | -0.0092 | 0.05 | 0.95 | ok |
| Fixed:Rerandomization | 200 | `~.` | rand | 0.058 |  | 0.015 | 0.05 | 0.95 | ok |
| Fixed:Rerandomization | 1000 | `~.` | rand | 0.047 |  | 0.0031 | 0.05 | 0.95 | ok |
| Fixed:Rerandomization | 50 | `~.` | score | 0.0412 | 0.939 | -0.0092 | 0.1 | 0.9 | ok |
| Fixed:Rerandomization | 200 | `~.` | score | 0.053 | 0.947 | 0.015 | 0.1 | 0.9 | ok |
| Fixed:Rerandomization | 1000 | `~.` | score | 0.047 | 0.953 | 0.0031 | 0.0525 | 0.948 | ok |
| Fixed:Rerandomization | 50 | `~.` | wald | 0.045 | 0.955 | -0.0092 | 0.1 | 0.9 | ok |
| Fixed:Rerandomization | 200 | `~.` | wald | 0.057 | 0.943 | 0.015 | 0.1 | 0.9 | ok |
| Fixed:Rerandomization | 1000 | `~.` | wald | 0.046 | 0.954 | 0.0031 | 0.0525 | 0.948 | ok |
| Fixed:Rerandomization@0.2 | 50 | `~.` | gradient | 0.108 | 0.92 | 0.011 | 0.1 | 0.9 | ok |
| Fixed:Rerandomization@0.2 | 200 | `~.` | gradient | 0.057 | 0.943 | 0.000057 | 0.1 | 0.9 | ok |
| Fixed:Rerandomization@0.2 | 1000 | `~.` | gradient | 0.054 | 0.946 | -0.02 | 0.0625 | 0.938 | ok |
| Fixed:Rerandomization@0.2 | 50 | `~.` | lik_ratio | 0.0294 | 0.938 | 0.011 | 0.1 | 0.9 | ok |
| Fixed:Rerandomization@0.2 | 200 | `~.` | lik_ratio | 0.032 | 0.967 | 0.000057 | 0.1 | 0.9 | ok |
| Fixed:Rerandomization@0.2 | 1000 | `~.` | lik_ratio | 0.051 | 0.949 | -0.02 | 0.0625 | 0.938 | ok |
| Fixed:Rerandomization@0.2 | 50 | `~.` | rand | 0.046 |  | 0.011 | 0.05 | 0.95 | ok |
| Fixed:Rerandomization@0.2 | 200 | `~.` | rand | 0.043 |  | 0.000057 | 0.05 | 0.95 | ok |
| Fixed:Rerandomization@0.2 | 1000 | `~.` | rand | 0.055 |  | -0.02 | 0.05 | 0.95 | ok |
| Fixed:Rerandomization@0.2 | 50 | `~.` | score | 0.0294 | 0.938 | 0.011 | 0.1 | 0.9 | ok |
| Fixed:Rerandomization@0.2 | 200 | `~.` | score | 0.032 | 0.968 | 0.000057 | 0.1 | 0.9 | ok |
| Fixed:Rerandomization@0.2 | 1000 | `~.` | score | 0.051 | 0.949 | -0.02 | 0.0625 | 0.938 | ok |
| Fixed:Rerandomization@0.2 | 50 | `~.` | wald | 0.0483 | 0.952 | 0.011 | 0.1 | 0.9 | ok |
| Fixed:Rerandomization@0.2 | 200 | `~.` | wald | 0.042 | 0.958 | 0.000057 | 0.1 | 0.9 | ok |
| Fixed:Rerandomization@0.2 | 1000 | `~.` | wald | 0.053 | 0.947 | -0.02 | 0.0625 | 0.938 | ok |
| SeqOneByOne:Atkinson | 50 | `~.` | gradient | 0.0946 | 0.911 | -0.027 | 0.1 | 0.9 | ok |
| SeqOneByOne:Atkinson | 200 | `~.` | gradient | 0.053 | 0.947 | -0.082 | 0.1 | 0.9 | ok |
| SeqOneByOne:Atkinson | 1000 | `~.` | gradient | 0.049 | 0.951 | -0.013 | 0.0525 | 0.948 | ok |
| SeqOneByOne:Atkinson | 50 | `~.` | lik_ratio | 0.0392 | 0.935 | -0.027 | 0.1 | 0.9 | ok |
| SeqOneByOne:Atkinson | 200 | `~.` | lik_ratio | 0.029 | 0.971 | -0.082 | 0.1 | 0.9 | ok |
| SeqOneByOne:Atkinson | 1000 | `~.` | lik_ratio | 0.044 | 0.956 | -0.013 | 0.0525 | 0.948 | ok |
| SeqOneByOne:Atkinson | 50 | `~.` | rand | 0.047 |  | -0.027 | 0.05 | 0.95 | ok |
| SeqOneByOne:Atkinson | 200 | `~.` | rand | 0.038 |  | -0.082 | 0.05 | 0.95 | ok |
| SeqOneByOne:Atkinson | 1000 | `~.` | rand | 0.045 |  | -0.013 | 0.05 | 0.95 | ok |
| SeqOneByOne:Atkinson | 50 | `~.` | score | 0.0402 | 0.946 | -0.027 | 0.1 | 0.9 | ok |
| SeqOneByOne:Atkinson | 200 | `~.` | score | 0.029 | 0.97 | -0.082 | 0.1 | 0.9 | ok |
| SeqOneByOne:Atkinson | 1000 | `~.` | score | 0.045 | 0.955 | -0.013 | 0.0525 | 0.948 | ok |
| SeqOneByOne:Atkinson | 50 | `~.` | wald | 0.048 | 0.952 | -0.027 | 0.1 | 0.9 | ok |
| SeqOneByOne:Atkinson | 200 | `~.` | wald | 0.036 | 0.964 | -0.082 | 0.1 | 0.9 | ok |
| SeqOneByOne:Atkinson | 1000 | `~.` | wald | 0.045 | 0.955 | -0.013 | 0.0525 | 0.948 | ok |
| SeqOneByOne:Bernoulli | 50 | `~.` | gradient | 0.0957 | 0.911 | 0.03 | 0.1 | 0.9 | ok |
| SeqOneByOne:Bernoulli | 200 | `~.` | gradient | 0.061 | 0.939 | 0.023 | 0.1 | 0.9 | ok |
| SeqOneByOne:Bernoulli | 1000 | `~.` | gradient | 0.055 | 0.945 | 0.031 | 0.0525 | 0.948 | ok |
| SeqOneByOne:Bernoulli | 50 | `~.` | lik_ratio | 0.0292 | 0.929 | 0.03 | 0.1 | 0.9 | ok |
| SeqOneByOne:Bernoulli | 200 | `~.` | lik_ratio | 0.04 | 0.96 | 0.023 | 0.1 | 0.9 | ok |
| SeqOneByOne:Bernoulli | 1000 | `~.` | lik_ratio | 0.052 | 0.948 | 0.031 | 0.0525 | 0.948 | ok |
| SeqOneByOne:Bernoulli | 50 | `~.` | rand | 0.046 |  | 0.03 | 0.05 | 0.95 | ok |
| SeqOneByOne:Bernoulli | 200 | `~.` | rand | 0.047 |  | 0.023 | 0.05 | 0.95 | ok |
| SeqOneByOne:Bernoulli | 1000 | `~.` | rand | 0.052 |  | 0.031 | 0.05 | 0.95 | ok |
| SeqOneByOne:Bernoulli | 50 | `~.` | score | 0.0232 | 0.94 | 0.03 | 0.1 | 0.9 | ok |
| SeqOneByOne:Bernoulli | 200 | `~.` | score | 0.04 | 0.96 | 0.023 | 0.1 | 0.9 | ok |
| SeqOneByOne:Bernoulli | 1000 | `~.` | score | 0.051 | 0.949 | 0.031 | 0.0525 | 0.948 | ok |
| SeqOneByOne:Bernoulli | 50 | `~.` | wald | 0.04 | 0.96 | 0.03 | 0.1 | 0.9 | ok |
| SeqOneByOne:Bernoulli | 200 | `~.` | wald | 0.041 | 0.959 | 0.023 | 0.1 | 0.9 | ok |
| SeqOneByOne:Bernoulli | 1000 | `~.` | wald | 0.051 | 0.949 | 0.031 | 0.0525 | 0.948 | ok |
| SeqOneByOne:Bernoulli@0.2 | 50 | `~.` | gradient | 0.12 | 0.913 | 0.039 | 0.1 | 0.9 | ok |
| SeqOneByOne:Bernoulli@0.2 | 200 | `~.` | gradient | 0.069 | 0.931 | 0.036 | 0.1 | 0.9 | ok |
| SeqOneByOne:Bernoulli@0.2 | 1000 | `~.` | gradient | 0.049 | 0.951 | 0.016 | 0.0625 | 0.938 | ok |
| SeqOneByOne:Bernoulli@0.2 | 50 | `~.` | lik_ratio | 0.0408 | 0.938 | 0.039 | 0.1 | 0.9 | ok |
| SeqOneByOne:Bernoulli@0.2 | 200 | `~.` | lik_ratio | 0.046 | 0.954 | 0.036 | 0.1 | 0.9 | ok |
| SeqOneByOne:Bernoulli@0.2 | 1000 | `~.` | lik_ratio | 0.042 | 0.958 | 0.016 | 0.0625 | 0.938 | ok |
| SeqOneByOne:Bernoulli@0.2 | 50 | `~.` | rand | 0.056 |  | 0.039 | 0.05 | 0.95 | ok |
| SeqOneByOne:Bernoulli@0.2 | 200 | `~.` | rand | 0.054 |  | 0.036 | 0.05 | 0.95 | ok |
| SeqOneByOne:Bernoulli@0.2 | 1000 | `~.` | rand | 0.04 |  | 0.016 | 0.05 | 0.95 | ok |
| SeqOneByOne:Bernoulli@0.2 | 50 | `~.` | score | 0.0378 | 0.94 | 0.039 | 0.1 | 0.9 | ok |
| SeqOneByOne:Bernoulli@0.2 | 200 | `~.` | score | 0.043 | 0.957 | 0.036 | 0.1 | 0.9 | ok |
| SeqOneByOne:Bernoulli@0.2 | 1000 | `~.` | score | 0.042 | 0.958 | 0.016 | 0.0625 | 0.938 | ok |
| SeqOneByOne:Bernoulli@0.2 | 50 | `~.` | wald | 0.0598 | 0.94 | 0.039 | 0.1 | 0.9 | ok |
| SeqOneByOne:Bernoulli@0.2 | 200 | `~.` | wald | 0.045 | 0.955 | 0.036 | 0.1 | 0.9 | ok |
| SeqOneByOne:Bernoulli@0.2 | 1000 | `~.` | wald | 0.042 | 0.958 | 0.016 | 0.0625 | 0.938 | ok |
| SeqOneByOne:Efron | 50 | `~.` | gradient | 0.115 | 0.893 | 0.014 | 0.1 | 0.9 | ok |
| SeqOneByOne:Efron | 200 | `~.` | gradient | 0.056 | 0.944 | -0.017 | 0.1 | 0.9 | ok |
| SeqOneByOne:Efron | 1000 | `~.` | gradient | 0.054 | 0.946 | -0.043 | 0.0525 | 0.948 | ok |
| SeqOneByOne:Efron | 50 | `~.` | lik_ratio | 0.0353 | 0.911 | 0.014 | 0.1 | 0.9 | ok |
| SeqOneByOne:Efron | 200 | `~.` | lik_ratio | 0.036 | 0.964 | -0.017 | 0.1 | 0.9 | ok |
| SeqOneByOne:Efron | 1000 | `~.` | lik_ratio | 0.052 | 0.948 | -0.043 | 0.0525 | 0.948 | ok |
| SeqOneByOne:Efron | 50 | `~.` | rand | 0.055 |  | 0.014 | 0.05 | 0.95 | ok |
| SeqOneByOne:Efron | 200 | `~.` | rand | 0.045 |  | -0.017 | 0.05 | 0.95 | ok |
| SeqOneByOne:Efron | 1000 | `~.` | rand | 0.052 |  | -0.043 | 0.05 | 0.95 | ok |
| SeqOneByOne:Efron | 50 | `~.` | score | 0.0373 | 0.919 | 0.014 | 0.1 | 0.9 | ok |
| SeqOneByOne:Efron | 200 | `~.` | score | 0.035 | 0.965 | -0.017 | 0.1 | 0.9 | ok |
| SeqOneByOne:Efron | 1000 | `~.` | score | 0.052 | 0.948 | -0.043 | 0.0525 | 0.948 | ok |
| SeqOneByOne:Efron | 50 | `~.` | wald | 0.0551 | 0.945 | 0.014 | 0.1 | 0.9 | ok |
| SeqOneByOne:Efron | 200 | `~.` | wald | 0.041 | 0.959 | -0.017 | 0.1 | 0.9 | ok |
| SeqOneByOne:Efron | 1000 | `~.` | wald | 0.052 | 0.948 | -0.043 | 0.0525 | 0.948 | ok |
| SeqOneByOne:iBCRD | 50 | `~.` | gradient | 0.0905 | 0.911 | 0.015 | 0.1 | 0.9 | ok |
| SeqOneByOne:iBCRD | 200 | `~.` | gradient | 0.067 | 0.933 | -0.0062 | 0.1 | 0.9 | ok |
| SeqOneByOne:iBCRD | 1000 | `~.` | gradient | 0.055 | 0.945 | -0.033 | 0.0525 | 0.948 | ok |
| SeqOneByOne:iBCRD | 50 | `~.` | lik_ratio | 0.0281 | 0.937 | 0.015 | 0.1 | 0.9 | ok |
| SeqOneByOne:iBCRD | 200 | `~.` | lik_ratio | 0.048 | 0.952 | -0.0062 | 0.1 | 0.9 | ok |
| SeqOneByOne:iBCRD | 1000 | `~.` | lik_ratio | 0.052 | 0.948 | -0.033 | 0.0525 | 0.948 | ok |
| SeqOneByOne:iBCRD | 50 | `~.` | rand | 0.044 |  | 0.015 | 0.05 | 0.95 | ok |
| SeqOneByOne:iBCRD | 200 | `~.` | rand | 0.054 |  | -0.0062 | 0.05 | 0.95 | ok |
| SeqOneByOne:iBCRD | 1000 | `~.` | rand | 0.052 |  | -0.033 | 0.05 | 0.95 | ok |
| SeqOneByOne:iBCRD | 50 | `~.` | score | 0.0261 | 0.95 | 0.015 | 0.1 | 0.9 | ok |
| SeqOneByOne:iBCRD | 200 | `~.` | score | 0.052 | 0.948 | -0.0062 | 0.1 | 0.9 | ok |
| SeqOneByOne:iBCRD | 1000 | `~.` | score | 0.052 | 0.948 | -0.033 | 0.0525 | 0.948 | ok |
| SeqOneByOne:iBCRD | 50 | `~.` | wald | 0.033 | 0.967 | 0.015 | 0.1 | 0.9 | ok |
| SeqOneByOne:iBCRD | 200 | `~.` | wald | 0.06 | 0.94 | -0.0062 | 0.1 | 0.9 | ok |
| SeqOneByOne:iBCRD | 1000 | `~.` | wald | 0.052 | 0.948 | -0.033 | 0.0525 | 0.948 | ok |
| SeqOneByOne:iBCRD@0.2 | 50 | `~.` | gradient | 0.117 | 0.915 | -0.0073 | 0.1 | 0.9 | ok |
| SeqOneByOne:iBCRD@0.2 | 200 | `~.` | gradient | 0.06 | 0.94 | 0.026 | 0.1 | 0.9 | ok |
| SeqOneByOne:iBCRD@0.2 | 1000 | `~.` | gradient | 0.048 | 0.952 | 0.015 | 0.0625 | 0.938 | ok |
| SeqOneByOne:iBCRD@0.2 | 50 | `~.` | lik_ratio | 0.0467 | 0.932 | -0.0073 | 0.1 | 0.9 | ok |
| SeqOneByOne:iBCRD@0.2 | 200 | `~.` | lik_ratio | 0.044 | 0.956 | 0.026 | 0.1 | 0.9 | ok |
| SeqOneByOne:iBCRD@0.2 | 1000 | `~.` | lik_ratio | 0.044 | 0.956 | 0.015 | 0.0625 | 0.938 | ok |
| SeqOneByOne:iBCRD@0.2 | 50 | `~.` | rand | 0.067 |  | -0.0073 | 0.05 | 0.95 | ok |
| SeqOneByOne:iBCRD@0.2 | 200 | `~.` | rand | 0.048 |  | 0.026 | 0.05 | 0.95 | ok |
| SeqOneByOne:iBCRD@0.2 | 1000 | `~.` | rand | 0.037 |  | 0.015 | 0.05 | 0.95 | ok |
| SeqOneByOne:iBCRD@0.2 | 50 | `~.` | score | 0.0375 | 0.933 | -0.0073 | 0.1 | 0.9 | ok |
| SeqOneByOne:iBCRD@0.2 | 200 | `~.` | score | 0.041 | 0.959 | 0.026 | 0.1 | 0.9 | ok |
| SeqOneByOne:iBCRD@0.2 | 1000 | `~.` | score | 0.044 | 0.956 | 0.015 | 0.0625 | 0.938 | ok |
| SeqOneByOne:iBCRD@0.2 | 50 | `~.` | wald | 0.0614 | 0.939 | -0.0073 | 0.1 | 0.9 | ok |
| SeqOneByOne:iBCRD@0.2 | 200 | `~.` | wald | 0.042 | 0.958 | 0.026 | 0.1 | 0.9 | ok |
| SeqOneByOne:iBCRD@0.2 | 1000 | `~.` | wald | 0.044 | 0.956 | 0.015 | 0.0625 | 0.938 | ok |
| SeqOneByOne:KK14 | 50 | `~.` | gradient | 0.125 | 0.88 | -0.033 | 0.1 | 0.9 | ok |
| SeqOneByOne:KK14 | 200 | `~.` | gradient | 0.055 | 0.945 | 0.018 | 0.1 | 0.9 | ok |
| SeqOneByOne:KK14 | 1000 | `~.` | gradient | 0.055 | 0.945 | 0.013 | 0.0525 | 0.948 | ok |
| SeqOneByOne:KK14 | 50 | `~.` | lik_ratio | 0.0454 | 0.907 | -0.033 | 0.1 | 0.9 | ok |
| SeqOneByOne:KK14 | 200 | `~.` | lik_ratio | 0.039 | 0.961 | 0.018 | 0.1 | 0.9 | ok |
| SeqOneByOne:KK14 | 1000 | `~.` | lik_ratio | 0.05 | 0.95 | 0.013 | 0.0525 | 0.948 | ok |
| SeqOneByOne:KK14 | 50 | `~.` | rand | 0.063 |  | -0.033 | 0.05 | 0.95 | ok |
| SeqOneByOne:KK14 | 200 | `~.` | rand | 0.042 |  | 0.018 | 0.05 | 0.95 | ok |
| SeqOneByOne:KK14 | 1000 | `~.` | rand | 0.052 |  | 0.013 | 0.05 | 0.95 | ok |
| SeqOneByOne:KK14 | 50 | `~.` | score | 0.0363 | 0.926 | -0.033 | 0.1 | 0.9 | ok |
| SeqOneByOne:KK14 | 200 | `~.` | score | 0.04 | 0.96 | 0.018 | 0.1 | 0.9 | ok |
| SeqOneByOne:KK14 | 1000 | `~.` | score | 0.049 | 0.951 | 0.013 | 0.0525 | 0.948 | ok |
| SeqOneByOne:KK14 | 50 | `~.` | wald | 0.048 | 0.952 | -0.033 | 0.1 | 0.9 | ok |
| SeqOneByOne:KK14 | 200 | `~.` | wald | 0.038 | 0.962 | 0.018 | 0.1 | 0.9 | ok |
| SeqOneByOne:KK14 | 1000 | `~.` | wald | 0.049 | 0.951 | 0.013 | 0.0525 | 0.948 | ok |
| SeqOneByOne:KK21 | 50 | `~.` | gradient | 0.0874 | 0.918 | -0.015 | 0.1 | 0.9 | ok |
| SeqOneByOne:KK21 | 200 | `~.` | gradient | 0.0501 | 0.95 | 0.013 | 0.1 | 0.9 | ok |
| SeqOneByOne:KK21 | 1000 | `~.` | gradient | 0.053 | 0.947 | 0.034 | 0.0525 | 0.948 | ok |
| SeqOneByOne:KK21 | 50 | `~.` | lik_ratio | 0.0281 | 0.935 | -0.015 | 0.1 | 0.9 | ok |
| SeqOneByOne:KK21 | 200 | `~.` | lik_ratio | 0.034 | 0.966 | 0.013 | 0.1 | 0.9 | ok |
| SeqOneByOne:KK21 | 1000 | `~.` | lik_ratio | 0.045 | 0.955 | 0.034 | 0.0525 | 0.948 | ok |
| SeqOneByOne:KK21 | 50 | `~.` | rand | 0.045 |  | -0.015 | 0.05 | 0.95 | ok |
| SeqOneByOne:KK21 | 200 | `~.` | rand | 0.042 |  | 0.013 | 0.05 | 0.95 | ok |
| SeqOneByOne:KK21 | 1000 | `~.` | rand | 0.043 |  | 0.034 | 0.05 | 0.95 | ok |
| SeqOneByOne:KK21 | 50 | `~.` | score | 0.0281 | 0.948 | -0.015 | 0.1 | 0.9 | ok |
| SeqOneByOne:KK21 | 200 | `~.` | score | 0.04 | 0.96 | 0.013 | 0.1 | 0.9 | ok |
| SeqOneByOne:KK21 | 1000 | `~.` | score | 0.046 | 0.954 | 0.034 | 0.0525 | 0.948 | ok |
| SeqOneByOne:KK21 | 50 | `~.` | wald | 0.035 | 0.965 | -0.015 | 0.1 | 0.9 | ok |
| SeqOneByOne:KK21 | 200 | `~.` | wald | 0.04 | 0.96 | 0.013 | 0.1 | 0.9 | ok |
| SeqOneByOne:KK21 | 1000 | `~.` | wald | 0.042 | 0.958 | 0.034 | 0.0525 | 0.948 | ok |
| SeqOneByOne:KK21stepwise | 50 | `~.` | gradient | 0.0968 | 0.913 | -0.046 | 0.1 | 0.9 | ok |
| SeqOneByOne:KK21stepwise | 200 | `~.` | gradient | 0.048 | 0.952 | 0.036 | 0.1 | 0.9 | ok |
| SeqOneByOne:KK21stepwise | 1000 | `~.` | gradient | 0.052 | 0.948 | 0.058 | 0.0525 | 0.948 | ok |
| SeqOneByOne:KK21stepwise | 50 | `~.` | lik_ratio | 0.0333 | 0.934 | -0.046 | 0.1 | 0.9 | ok |
| SeqOneByOne:KK21stepwise | 200 | `~.` | lik_ratio | 0.035 | 0.965 | 0.036 | 0.1 | 0.9 | ok |
| SeqOneByOne:KK21stepwise | 1000 | `~.` | lik_ratio | 0.044 | 0.956 | 0.058 | 0.0525 | 0.948 | ok |
| SeqOneByOne:KK21stepwise | 50 | `~.` | rand | 0.048 |  | -0.046 | 0.05 | 0.95 | ok |
| SeqOneByOne:KK21stepwise | 200 | `~.` | rand | 0.034 |  | 0.036 | 0.05 | 0.95 | ok |
| SeqOneByOne:KK21stepwise | 1000 | `~.` | rand | 0.041 |  | 0.058 | 0.05 | 0.95 | ok |
| SeqOneByOne:KK21stepwise | 50 | `~.` | score | 0.0302 | 0.941 | -0.046 | 0.1 | 0.9 | ok |
| SeqOneByOne:KK21stepwise | 200 | `~.` | score | 0.034 | 0.966 | 0.036 | 0.1 | 0.9 | ok |
| SeqOneByOne:KK21stepwise | 1000 | `~.` | score | 0.044 | 0.956 | 0.058 | 0.0525 | 0.948 | ok |
| SeqOneByOne:KK21stepwise | 50 | `~.` | wald | 0.035 | 0.965 | -0.046 | 0.1 | 0.9 | ok |
| SeqOneByOne:KK21stepwise | 200 | `~.` | wald | 0.033 | 0.967 | 0.036 | 0.1 | 0.9 | ok |
| SeqOneByOne:KK21stepwise | 1000 | `~.` | wald | 0.045 | 0.955 | 0.058 | 0.0525 | 0.948 | ok |
| SeqOneByOne:PocockSimon | 50 | `~.` | gradient | 0.108 | 0.899 | -0.0081 | 0.1 | 0.9 | ok |
| SeqOneByOne:PocockSimon | 200 | `~.` | gradient | 0.063 | 0.937 | -0.0069 | 0.1 | 0.9 | ok |
| SeqOneByOne:PocockSimon | 1000 | `~.` | gradient | 0.061 | 0.939 | 0.042 | 0.0525 | 0.948 | ok |
| SeqOneByOne:PocockSimon | 50 | `~.` | lik_ratio | 0.0424 | 0.926 | -0.0081 | 0.1 | 0.9 | ok |
| SeqOneByOne:PocockSimon | 200 | `~.` | lik_ratio | 0.044 | 0.956 | -0.0069 | 0.1 | 0.9 | ok |
| SeqOneByOne:PocockSimon | 1000 | `~.` | lik_ratio | 0.055 | 0.945 | 0.042 | 0.0525 | 0.948 | ok |
| SeqOneByOne:PocockSimon | 50 | `~.` | rand | 0.054 |  | -0.0081 | 0.05 | 0.95 | ok |
| SeqOneByOne:PocockSimon | 200 | `~.` | rand | 0.058 |  | -0.0069 | 0.05 | 0.95 | ok |
| SeqOneByOne:PocockSimon | 1000 | `~.` | rand | 0.052 |  | 0.042 | 0.05 | 0.95 | ok |
| SeqOneByOne:PocockSimon | 50 | `~.` | score | 0.0373 | 0.944 | -0.0081 | 0.1 | 0.9 | ok |
| SeqOneByOne:PocockSimon | 200 | `~.` | score | 0.045 | 0.955 | -0.0069 | 0.1 | 0.9 | ok |
| SeqOneByOne:PocockSimon | 1000 | `~.` | score | 0.056 | 0.944 | 0.042 | 0.0525 | 0.948 | ok |
| SeqOneByOne:PocockSimon | 50 | `~.` | wald | 0.051 | 0.949 | -0.0081 | 0.1 | 0.9 | ok |
| SeqOneByOne:PocockSimon | 200 | `~.` | wald | 0.046 | 0.954 | -0.0069 | 0.1 | 0.9 | ok |
| SeqOneByOne:PocockSimon | 1000 | `~.` | wald | 0.057 | 0.943 | 0.042 | 0.0525 | 0.948 | ok |
| SeqOneByOne:RandomBlockSize | 50 | `~.` | gradient | 0.107 | 0.898 | 0.036 | 0.1 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize | 200 | `~.` | gradient | 0.072 | 0.928 | 0.041 | 0.1 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize | 1000 | `~.` | gradient | 0.059 | 0.941 | 0.0046 | 0.0525 | 0.948 | ok |
| SeqOneByOne:RandomBlockSize | 50 | `~.` | lik_ratio | 0.0401 | 0.915 | 0.036 | 0.1 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize | 200 | `~.` | lik_ratio | 0.049 | 0.951 | 0.041 | 0.1 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize | 1000 | `~.` | lik_ratio | 0.056 | 0.944 | 0.0046 | 0.0525 | 0.948 | ok |
| SeqOneByOne:RandomBlockSize | 50 | `~.` | rand | 0.056 |  | 0.036 | 0.05 | 0.95 | ok |
| SeqOneByOne:RandomBlockSize | 200 | `~.` | rand | 0.046 |  | 0.041 | 0.05 | 0.95 | ok |
| SeqOneByOne:RandomBlockSize | 1000 | `~.` | rand | 0.056 |  | 0.0046 | 0.05 | 0.95 | ok |
| SeqOneByOne:RandomBlockSize | 50 | `~.` | score | 0.0391 | 0.932 | 0.036 | 0.1 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize | 200 | `~.` | score | 0.046 | 0.954 | 0.041 | 0.1 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize | 1000 | `~.` | score | 0.056 | 0.944 | 0.0046 | 0.0525 | 0.948 | ok |
| SeqOneByOne:RandomBlockSize | 50 | `~.` | wald | 0.048 | 0.952 | 0.036 | 0.1 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize | 200 | `~.` | wald | 0.044 | 0.956 | 0.041 | 0.1 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize | 1000 | `~.` | wald | 0.055 | 0.945 | 0.0046 | 0.0525 | 0.948 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | `~.` | gradient | 0.103 | 0.931 | 0.049 | 0.1 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | `~.` | gradient | 0.07 | 0.93 | 0.0035 | 0.1 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 1000 | `~.` | gradient | 0.066 | 0.934 | -0.016 | 0.0625 | 0.938 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | `~.` | lik_ratio | 0.0374 | 0.946 | 0.049 | 0.1 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | `~.` | lik_ratio | 0.052 | 0.948 | 0.0035 | 0.1 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 1000 | `~.` | lik_ratio | 0.064 | 0.936 | -0.016 | 0.0625 | 0.938 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | `~.` | rand | 0.049 |  | 0.049 | 0.05 | 0.95 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | `~.` | rand | 0.054 |  | 0.0035 | 0.05 | 0.95 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 1000 | `~.` | rand | 0.058 |  | -0.016 | 0.05 | 0.95 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | `~.` | score | 0.0334 | 0.948 | 0.049 | 0.1 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | `~.` | score | 0.052 | 0.948 | 0.0035 | 0.1 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 1000 | `~.` | score | 0.065 | 0.935 | -0.016 | 0.0625 | 0.938 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | `~.` | wald | 0.0442 | 0.956 | 0.049 | 0.1 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | `~.` | wald | 0.057 | 0.943 | 0.0035 | 0.1 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 1000 | `~.` | wald | 0.063 | 0.937 | -0.016 | 0.0625 | 0.938 | ok |
| SeqOneByOne:SPBR | 50 | `~.` | gradient | 0.0965 | 0.908 | -0.042 | 0.1 | 0.9 | ok |
| SeqOneByOne:SPBR | 200 | `~.` | gradient | 0.06 | 0.94 | 0.022 | 0.1 | 0.9 | ok |
| SeqOneByOne:SPBR | 1000 | `~.` | gradient | 0.053 | 0.947 | 0.026 | 0.0525 | 0.948 | ok |
| SeqOneByOne:SPBR | 50 | `~.` | lik_ratio | 0.0302 | 0.93 | -0.042 | 0.1 | 0.9 | ok |
| SeqOneByOne:SPBR | 200 | `~.` | lik_ratio | 0.04 | 0.96 | 0.022 | 0.1 | 0.9 | ok |
| SeqOneByOne:SPBR | 1000 | `~.` | lik_ratio | 0.047 | 0.953 | 0.026 | 0.0525 | 0.948 | ok |
| SeqOneByOne:SPBR | 50 | `~.` | rand | 0.046 |  | -0.042 | 0.05 | 0.95 | ok |
| SeqOneByOne:SPBR | 200 | `~.` | rand | 0.049 |  | 0.022 | 0.05 | 0.95 | ok |
| SeqOneByOne:SPBR | 1000 | `~.` | rand | 0.041 |  | 0.026 | 0.05 | 0.95 | ok |
| SeqOneByOne:SPBR | 50 | `~.` | score | 0.0291 | 0.947 | -0.042 | 0.1 | 0.9 | ok |
| SeqOneByOne:SPBR | 200 | `~.` | score | 0.042 | 0.958 | 0.022 | 0.1 | 0.9 | ok |
| SeqOneByOne:SPBR | 1000 | `~.` | score | 0.048 | 0.952 | 0.026 | 0.0525 | 0.948 | ok |
| SeqOneByOne:SPBR | 50 | `~.` | wald | 0.047 | 0.953 | -0.042 | 0.1 | 0.9 | ok |
| SeqOneByOne:SPBR | 200 | `~.` | wald | 0.045 | 0.955 | 0.022 | 0.1 | 0.9 | ok |
| SeqOneByOne:SPBR | 1000 | `~.` | wald | 0.046 | 0.954 | 0.026 | 0.0525 | 0.948 | ok |
| SeqOneByOne:SPBR@0.2 | 50 | `~.` | gradient | 0.107 | 0.919 | 0.02 | 0.1 | 0.9 | ok |
| SeqOneByOne:SPBR@0.2 | 200 | `~.` | gradient | 0.068 | 0.932 | 0.042 | 0.1 | 0.9 | ok |
| SeqOneByOne:SPBR@0.2 | 1000 | `~.` | gradient | 0.05 | 0.95 | 0.04 | 0.0625 | 0.938 | ok |
| SeqOneByOne:SPBR@0.2 | 50 | `~.` | lik_ratio | 0.0395 | 0.934 | 0.02 | 0.1 | 0.9 | ok |
| SeqOneByOne:SPBR@0.2 | 200 | `~.` | lik_ratio | 0.045 | 0.953 | 0.042 | 0.1 | 0.9 | ok |
| SeqOneByOne:SPBR@0.2 | 1000 | `~.` | lik_ratio | 0.049 | 0.951 | 0.04 | 0.0625 | 0.938 | ok |
| SeqOneByOne:SPBR@0.2 | 50 | `~.` | rand | 0.057 |  | 0.02 | 0.05 | 0.95 | ok |
| SeqOneByOne:SPBR@0.2 | 200 | `~.` | rand | 0.055 |  | 0.042 | 0.05 | 0.95 | ok |
| SeqOneByOne:SPBR@0.2 | 1000 | `~.` | rand | 0.051 |  | 0.04 | 0.05 | 0.95 | ok |
| SeqOneByOne:SPBR@0.2 | 50 | `~.` | score | 0.0324 | 0.934 | 0.02 | 0.1 | 0.9 | ok |
| SeqOneByOne:SPBR@0.2 | 200 | `~.` | score | 0.047 | 0.952 | 0.042 | 0.1 | 0.9 | ok |
| SeqOneByOne:SPBR@0.2 | 1000 | `~.` | score | 0.049 | 0.951 | 0.04 | 0.0625 | 0.938 | ok |
| SeqOneByOne:SPBR@0.2 | 50 | `~.` | wald | 0.0483 | 0.952 | 0.02 | 0.1 | 0.9 | ok |
| SeqOneByOne:SPBR@0.2 | 200 | `~.` | wald | 0.05 | 0.95 | 0.042 | 0.1 | 0.9 | ok |
| SeqOneByOne:SPBR@0.2 | 1000 | `~.` | wald | 0.048 | 0.952 | 0.04 | 0.0625 | 0.938 | ok |
| SeqOneByOne:Urn | 50 | `~.` | gradient | 0.106 | 0.9 | 0.055 | 0.1 | 0.9 | ok |
| SeqOneByOne:Urn | 200 | `~.` | gradient | 0.066 | 0.934 | -0.047 | 0.1 | 0.9 | ok |
| SeqOneByOne:Urn | 1000 | `~.` | gradient | 0.049 | 0.951 | -0.07 | 0.0525 | 0.948 | ok |
| SeqOneByOne:Urn | 50 | `~.` | lik_ratio | 0.0371 | 0.927 | 0.055 | 0.1 | 0.9 | ok |
| SeqOneByOne:Urn | 200 | `~.` | lik_ratio | 0.047 | 0.953 | -0.047 | 0.1 | 0.9 | ok |
| SeqOneByOne:Urn | 1000 | `~.` | lik_ratio | 0.048 | 0.952 | -0.07 | 0.0525 | 0.948 | ok |
| SeqOneByOne:Urn | 50 | `~.` | rand | 0.053 |  | 0.055 | 0.05 | 0.95 | ok |
| SeqOneByOne:Urn | 200 | `~.` | rand | 0.053 |  | -0.047 | 0.05 | 0.95 | ok |
| SeqOneByOne:Urn | 1000 | `~.` | rand | 0.042 |  | -0.07 | 0.05 | 0.95 | ok |
| SeqOneByOne:Urn | 50 | `~.` | score | 0.0321 | 0.94 | 0.055 | 0.1 | 0.9 | ok |
| SeqOneByOne:Urn | 200 | `~.` | score | 0.046 | 0.954 | -0.047 | 0.1 | 0.9 | ok |
| SeqOneByOne:Urn | 1000 | `~.` | score | 0.047 | 0.953 | -0.07 | 0.0525 | 0.948 | ok |
| SeqOneByOne:Urn | 50 | `~.` | wald | 0.042 | 0.958 | 0.055 | 0.1 | 0.9 | ok |
| SeqOneByOne:Urn | 200 | `~.` | wald | 0.047 | 0.953 | -0.047 | 0.1 | 0.9 | ok |
| SeqOneByOne:Urn | 1000 | `~.` | wald | 0.048 | 0.952 | -0.07 | 0.0525 | 0.948 | ok |

Power effects: 978 cells (0 failing coverage).

| design | n | effect | formula | procedure | power | coverage of the true estimand | coverage level | verdict |
|---|---|---|---|---|---|---|---|---|
| Fixed:Bernoulli | 50 | power20 | `~.` | gradient | 0.237 | 0.922 | 0.9 | ok |
| Fixed:Bernoulli | 200 | power20 | `~.` | gradient | 0.218 | 0.94 | 0.9 | ok |
| Fixed:Bernoulli | 50 | power50 | `~.` | gradient | 0.5 | 0.917 | 0.9 | ok |
| Fixed:Bernoulli | 200 | power50 | `~.` | gradient | 0.509 | 0.93 | 0.9 | ok |
| Fixed:Bernoulli | 50 | power80 | `~.` | gradient | 0.722 | 0.95 | 0.9 | ok |
| Fixed:Bernoulli | 200 | power80 | `~.` | gradient | 0.792 | 0.932 | 0.9 | ok |
| Fixed:Bernoulli | 50 | power20 | `~.` | lik_ratio | 0.108 | 0.936 | 0.9 | ok |
| Fixed:Bernoulli | 200 | power20 | `~.` | lik_ratio | 0.162 | 0.954 | 0.9 | ok |
| Fixed:Bernoulli | 50 | power50 | `~.` | lik_ratio | 0.259 | 0.939 | 0.9 | ok |
| Fixed:Bernoulli | 200 | power50 | `~.` | lik_ratio | 0.447 | 0.948 | 0.9 | ok |
| Fixed:Bernoulli | 50 | power80 | `~.` | lik_ratio | 0.456 | 0.96 | 0.9 | ok |
| Fixed:Bernoulli | 200 | power80 | `~.` | lik_ratio | 0.715 | 0.95 | 0.9 | ok |
| Fixed:Bernoulli | 50 | power20 | `~.` | rand | 0.124 |  | 0.95 | ok |
| Fixed:Bernoulli | 200 | power20 | `~.` | rand | 0.192 |  | 0.95 | ok |
| Fixed:Bernoulli | 50 | power50 | `~.` | rand | 0.302 |  | 0.95 | ok |
| Fixed:Bernoulli | 200 | power50 | `~.` | rand | 0.466 |  | 0.95 | ok |
| Fixed:Bernoulli | 50 | power80 | `~.` | rand | 0.526 |  | 0.95 | ok |
| Fixed:Bernoulli | 200 | power80 | `~.` | rand | 0.75 |  | 0.95 | ok |
| Fixed:Bernoulli | 50 | power20 | `~.` | score | 0.0892 | 0.942 | 0.9 | ok |
| Fixed:Bernoulli | 200 | power20 | `~.` | score | 0.166 | 0.95 | 0.9 | ok |
| Fixed:Bernoulli | 50 | power50 | `~.` | score | 0.253 | 0.941 | 0.9 | ok |
| Fixed:Bernoulli | 200 | power50 | `~.` | score | 0.443 | 0.956 | 0.9 | ok |
| Fixed:Bernoulli | 50 | power80 | `~.` | score | 0.434 | 0.962 | 0.9 | ok |
| Fixed:Bernoulli | 200 | power80 | `~.` | score | 0.729 | 0.95 | 0.9 | ok |
| Fixed:Bernoulli | 50 | power20 | `~.` | wald | 0.0964 | 0.952 | 0.9 | ok |
| Fixed:Bernoulli | 200 | power20 | `~.` | wald | 0.16 | 0.958 | 0.9 | ok |
| Fixed:Bernoulli | 50 | power50 | `~.` | wald | 0.249 | 0.956 | 0.9 | ok |
| Fixed:Bernoulli | 200 | power50 | `~.` | wald | 0.448 | 0.954 | 0.9 | ok |
| Fixed:Bernoulli | 50 | power80 | `~.` | wald | 0.423 | 0.959 | 0.9 | ok |
| Fixed:Bernoulli | 200 | power80 | `~.` | wald | 0.728 | 0.954 | 0.9 | ok |
| Fixed:Bernoulli@0.2 | 50 | power20 | `~.` | gradient | 0.186 | 0.933 | 0.9 | ok |
| Fixed:Bernoulli@0.2 | 200 | power20 | `~.` | gradient | 0.142 | 0.944 | 0.9 | ok |
| Fixed:Bernoulli@0.2 | 50 | power50 | `~.` | gradient | 0.362 | 0.961 | 0.9 | ok |
| Fixed:Bernoulli@0.2 | 200 | power50 | `~.` | gradient | 0.358 | 0.938 | 0.9 | ok |
| Fixed:Bernoulli@0.2 | 50 | power80 | `~.` | gradient | 0.55 | 0.96 | 0.9 | ok |
| Fixed:Bernoulli@0.2 | 200 | power80 | `~.` | gradient | 0.578 | 0.926 | 0.9 | ok |
| Fixed:Bernoulli@0.2 | 50 | power20 | `~.` | lik_ratio | 0.0847 | 0.955 | 0.9 | ok |
| Fixed:Bernoulli@0.2 | 200 | power20 | `~.` | lik_ratio | 0.118 | 0.972 | 0.9 | ok |
| Fixed:Bernoulli@0.2 | 50 | power50 | `~.` | lik_ratio | 0.157 | 0.965 | 0.9 | ok |
| Fixed:Bernoulli@0.2 | 200 | power50 | `~.` | lik_ratio | 0.304 | 0.958 | 0.9 | ok |
| Fixed:Bernoulli@0.2 | 50 | power80 | `~.` | lik_ratio | 0.266 | 0.954 | 0.9 | ok |
| Fixed:Bernoulli@0.2 | 200 | power80 | `~.` | lik_ratio | 0.51 | 0.956 | 0.9 | ok |
| Fixed:Bernoulli@0.2 | 50 | power20 | `~.` | rand | 0.09 |  | 0.95 | ok |
| Fixed:Bernoulli@0.2 | 200 | power20 | `~.` | rand | 0.128 |  | 0.95 | ok |
| Fixed:Bernoulli@0.2 | 50 | power50 | `~.` | rand | 0.212 |  | 0.95 | ok |
| Fixed:Bernoulli@0.2 | 200 | power50 | `~.` | rand | 0.3 |  | 0.95 | ok |
| Fixed:Bernoulli@0.2 | 50 | power80 | `~.` | rand | 0.31 |  | 0.95 | ok |
| Fixed:Bernoulli@0.2 | 200 | power80 | `~.` | rand | 0.508 |  | 0.95 | ok |
| Fixed:Bernoulli@0.2 | 50 | power20 | `~.` | score | 0.0558 | 0.958 | 0.9 | ok |
| Fixed:Bernoulli@0.2 | 200 | power20 | `~.` | score | 0.118 | 0.968 | 0.9 | ok |
| Fixed:Bernoulli@0.2 | 50 | power50 | `~.` | score | 0.121 | 0.975 | 0.9 | ok |
| Fixed:Bernoulli@0.2 | 200 | power50 | `~.` | score | 0.292 | 0.958 | 0.9 | ok |
| Fixed:Bernoulli@0.2 | 50 | power80 | `~.` | score | 0.235 | 0.96 | 0.9 | ok |
| Fixed:Bernoulli@0.2 | 200 | power80 | `~.` | score | 0.514 | 0.954 | 0.9 | ok |
| Fixed:Bernoulli@0.2 | 50 | power20 | `~.` | wald | 0.0779 | 0.963 | 0.9 | ok |
| Fixed:Bernoulli@0.2 | 200 | power20 | `~.` | wald | 0.12 | 0.958 | 0.9 | ok |
| Fixed:Bernoulli@0.2 | 50 | power50 | `~.` | wald | 0.148 | 0.962 | 0.9 | ok |
| Fixed:Bernoulli@0.2 | 200 | power50 | `~.` | wald | 0.268 | 0.952 | 0.9 | ok |
| Fixed:Bernoulli@0.2 | 50 | power80 | `~.` | wald | 0.231 | 0.954 | 0.9 | ok |
| Fixed:Bernoulli@0.2 | 200 | power80 | `~.` | wald | 0.508 | 0.948 | 0.9 | ok |
| Fixed:BinaryMatch | 50 | power20 | `~.` | gradient | 0.276 | 0.903 | 0.9 | ok |
| Fixed:BinaryMatch | 200 | power20 | `~.` | gradient | 0.212 | 0.912 | 0.9 | ok |
| Fixed:BinaryMatch | 50 | power50 | `~.` | gradient | 0.554 | 0.909 | 0.9 | ok |
| Fixed:BinaryMatch | 200 | power50 | `~.` | gradient | 0.5 | 0.924 | 0.9 | ok |
| Fixed:BinaryMatch | 50 | power80 | `~.` | gradient | 0.755 | 0.957 | 0.9 | ok |
| Fixed:BinaryMatch | 200 | power80 | `~.` | gradient | 0.782 | 0.908 | 0.9 | ok |
| Fixed:BinaryMatch | 50 | power20 | `~.` | lik_ratio | 0.117 | 0.937 | 0.9 | ok |
| Fixed:BinaryMatch | 200 | power20 | `~.` | lik_ratio | 0.172 | 0.934 | 0.9 | ok |
| Fixed:BinaryMatch | 50 | power50 | `~.` | lik_ratio | 0.266 | 0.945 | 0.9 | ok |
| Fixed:BinaryMatch | 200 | power50 | `~.` | lik_ratio | 0.434 | 0.942 | 0.9 | ok |
| Fixed:BinaryMatch | 50 | power80 | `~.` | lik_ratio | 0.515 | 0.957 | 0.9 | ok |
| Fixed:BinaryMatch | 200 | power80 | `~.` | lik_ratio | 0.726 | 0.928 | 0.9 | ok |
| Fixed:BinaryMatch | 50 | power20 | `~.` | rand | 0.156 |  | 0.95 | ok |
| Fixed:BinaryMatch | 200 | power20 | `~.` | rand | 0.182 |  | 0.95 | ok |
| Fixed:BinaryMatch | 50 | power50 | `~.` | rand | 0.344 |  | 0.95 | ok |
| Fixed:BinaryMatch | 200 | power50 | `~.` | rand | 0.462 |  | 0.95 | ok |
| Fixed:BinaryMatch | 50 | power80 | `~.` | rand | 0.578 |  | 0.95 | ok |
| Fixed:BinaryMatch | 200 | power80 | `~.` | rand | 0.744 |  | 0.95 | ok |
| Fixed:BinaryMatch | 50 | power20 | `~.` | score | 0.111 | 0.949 | 0.9 | ok |
| Fixed:BinaryMatch | 200 | power20 | `~.` | score | 0.176 | 0.932 | 0.9 | ok |
| Fixed:BinaryMatch | 50 | power50 | `~.` | score | 0.264 | 0.951 | 0.9 | ok |
| Fixed:BinaryMatch | 200 | power50 | `~.` | score | 0.45 | 0.938 | 0.9 | ok |
| Fixed:BinaryMatch | 50 | power80 | `~.` | score | 0.511 | 0.962 | 0.9 | ok |
| Fixed:BinaryMatch | 200 | power80 | `~.` | score | 0.736 | 0.928 | 0.9 | ok |
| Fixed:BinaryMatch | 50 | power20 | `~.` | wald | 0.088 | 0.968 | 0.9 | ok |
| Fixed:BinaryMatch | 200 | power20 | `~.` | wald | 0.168 | 0.942 | 0.9 | ok |
| Fixed:BinaryMatch | 50 | power50 | `~.` | wald | 0.247 | 0.962 | 0.9 | ok |
| Fixed:BinaryMatch | 200 | power50 | `~.` | wald | 0.422 | 0.942 | 0.9 | ok |
| Fixed:BinaryMatch | 50 | power80 | `~.` | wald | 0.397 | 0.974 | 0.9 | ok |
| Fixed:BinaryMatch | 200 | power80 | `~.` | wald | 0.702 | 0.938 | 0.9 | ok |
| Fixed:Blocking | 50 | power20 | `~.` | gradient | 0.252 | 0.914 | 0.9 | ok |
| Fixed:Blocking | 200 | power20 | `~.` | gradient | 0.206 | 0.94 | 0.9 | ok |
| Fixed:Blocking | 50 | power50 | `~.` | gradient | 0.501 | 0.93 | 0.9 | ok |
| Fixed:Blocking | 200 | power50 | `~.` | gradient | 0.488 | 0.938 | 0.9 | ok |
| Fixed:Blocking | 50 | power80 | `~.` | gradient | 0.739 | 0.97 | 0.9 | ok |
| Fixed:Blocking | 200 | power80 | `~.` | gradient | 0.756 | 0.936 | 0.9 | ok |
| Fixed:Blocking | 50 | power20 | `~.` | lik_ratio | 0.103 | 0.941 | 0.9 | ok |
| Fixed:Blocking | 200 | power20 | `~.` | lik_ratio | 0.16 | 0.964 | 0.9 | ok |
| Fixed:Blocking | 50 | power50 | `~.` | lik_ratio | 0.262 | 0.957 | 0.9 | ok |
| Fixed:Blocking | 200 | power50 | `~.` | lik_ratio | 0.42 | 0.954 | 0.9 | ok |
| Fixed:Blocking | 50 | power80 | `~.` | lik_ratio | 0.475 | 0.97 | 0.9 | ok |
| Fixed:Blocking | 200 | power80 | `~.` | lik_ratio | 0.698 | 0.952 | 0.9 | ok |
| Fixed:Blocking | 50 | power20 | `~.` | rand | 0.136 |  | 0.95 | ok |
| Fixed:Blocking | 200 | power20 | `~.` | rand | 0.176 |  | 0.95 | ok |
| Fixed:Blocking | 50 | power50 | `~.` | rand | 0.304 |  | 0.95 | ok |
| Fixed:Blocking | 200 | power50 | `~.` | rand | 0.444 |  | 0.95 | ok |
| Fixed:Blocking | 50 | power80 | `~.` | rand | 0.542 |  | 0.95 | ok |
| Fixed:Blocking | 200 | power80 | `~.` | rand | 0.714 |  | 0.95 | ok |
| Fixed:Blocking | 50 | power20 | `~.` | score | 0.0907 | 0.953 | 0.9 | ok |
| Fixed:Blocking | 200 | power20 | `~.` | score | 0.162 | 0.962 | 0.9 | ok |
| Fixed:Blocking | 50 | power50 | `~.` | score | 0.223 | 0.962 | 0.9 | ok |
| Fixed:Blocking | 200 | power50 | `~.` | score | 0.416 | 0.952 | 0.9 | ok |
| Fixed:Blocking | 50 | power80 | `~.` | score | 0.473 | 0.97 | 0.9 | ok |
| Fixed:Blocking | 200 | power80 | `~.` | score | 0.706 | 0.958 | 0.9 | ok |
| Fixed:Blocking | 50 | power20 | `~.` | wald | 0.122 | 0.96 | 0.9 | ok |
| Fixed:Blocking | 200 | power20 | `~.` | wald | 0.164 | 0.962 | 0.9 | ok |
| Fixed:Blocking | 50 | power50 | `~.` | wald | 0.258 | 0.95 | 0.9 | ok |
| Fixed:Blocking | 200 | power50 | `~.` | wald | 0.412 | 0.96 | 0.9 | ok |
| Fixed:Blocking | 50 | power80 | `~.` | wald | 0.409 | 0.968 | 0.9 | ok |
| Fixed:Blocking | 200 | power80 | `~.` | wald | 0.71 | 0.958 | 0.9 | ok |
| Fixed:Blocking@0.2 | 50 | power20 | `~.` | gradient | 0.225 | 0.928 | 0.9 | ok |
| Fixed:Blocking@0.2 | 200 | power20 | `~.` | gradient | 0.14 | 0.952 | 0.9 | ok |
| Fixed:Blocking@0.2 | 50 | power50 | `~.` | gradient | 0.363 | 0.95 | 0.9 | ok |
| Fixed:Blocking@0.2 | 200 | power50 | `~.` | gradient | 0.338 | 0.956 | 0.9 | ok |
| Fixed:Blocking@0.2 | 50 | power80 | `~.` | gradient | 0.524 | 0.966 | 0.9 | ok |
| Fixed:Blocking@0.2 | 200 | power80 | `~.` | gradient | 0.585 | 0.952 | 0.9 | ok |
| Fixed:Blocking@0.2 | 50 | power20 | `~.` | lik_ratio | 0.0982 | 0.941 | 0.9 | ok |
| Fixed:Blocking@0.2 | 200 | power20 | `~.` | lik_ratio | 0.116 | 0.97 | 0.9 | ok |
| Fixed:Blocking@0.2 | 50 | power50 | `~.` | lik_ratio | 0.188 | 0.953 | 0.9 | ok |
| Fixed:Blocking@0.2 | 200 | power50 | `~.` | lik_ratio | 0.292 | 0.976 | 0.9 | ok |
| Fixed:Blocking@0.2 | 50 | power80 | `~.` | lik_ratio | 0.296 | 0.963 | 0.9 | ok |
| Fixed:Blocking@0.2 | 200 | power80 | `~.` | lik_ratio | 0.513 | 0.972 | 0.9 | ok |
| Fixed:Blocking@0.2 | 50 | power20 | `~.` | rand | 0.116 |  | 0.95 | ok |
| Fixed:Blocking@0.2 | 200 | power20 | `~.` | rand | 0.114 |  | 0.95 | ok |
| Fixed:Blocking@0.2 | 50 | power50 | `~.` | rand | 0.204 |  | 0.95 | ok |
| Fixed:Blocking@0.2 | 200 | power50 | `~.` | rand | 0.3 |  | 0.95 | ok |
| Fixed:Blocking@0.2 | 50 | power80 | `~.` | rand | 0.308 |  | 0.95 | ok |
| Fixed:Blocking@0.2 | 200 | power80 | `~.` | rand | 0.528 |  | 0.95 | ok |
| Fixed:Blocking@0.2 | 50 | power20 | `~.` | score | 0.0818 | 0.944 | 0.9 | ok |
| Fixed:Blocking@0.2 | 200 | power20 | `~.` | score | 0.114 | 0.968 | 0.9 | ok |
| Fixed:Blocking@0.2 | 50 | power50 | `~.` | score | 0.144 | 0.953 | 0.9 | ok |
| Fixed:Blocking@0.2 | 200 | power50 | `~.` | score | 0.294 | 0.974 | 0.9 | ok |
| Fixed:Blocking@0.2 | 50 | power80 | `~.` | score | 0.24 | 0.963 | 0.9 | ok |
| Fixed:Blocking@0.2 | 200 | power80 | `~.` | score | 0.513 | 0.968 | 0.9 | ok |
| Fixed:Blocking@0.2 | 50 | power20 | `~.` | wald | 0.0813 | 0.949 | 0.9 | ok |
| Fixed:Blocking@0.2 | 200 | power20 | `~.` | wald | 0.106 | 0.97 | 0.9 | ok |
| Fixed:Blocking@0.2 | 50 | power50 | `~.` | wald | 0.139 | 0.944 | 0.9 | ok |
| Fixed:Blocking@0.2 | 200 | power50 | `~.` | wald | 0.268 | 0.972 | 0.9 | ok |
| Fixed:Blocking@0.2 | 50 | power80 | `~.` | wald | 0.197 | 0.961 | 0.9 | ok |
| Fixed:Blocking@0.2 | 200 | power80 | `~.` | wald | 0.502 | 0.964 | 0.9 | ok |
| Fixed:Greedy | 50 | power20 | `~.` | gradient | 0.264 | 0.905 | 0.9 | ok |
| Fixed:Greedy | 200 | power20 | `~.` | gradient | 0.194 | 0.944 | 0.9 | ok |
| Fixed:Greedy | 50 | power50 | `~.` | gradient | 0.532 | 0.922 | 0.9 | ok |
| Fixed:Greedy | 200 | power50 | `~.` | gradient | 0.472 | 0.942 | 0.9 | ok |
| Fixed:Greedy | 50 | power80 | `~.` | gradient | 0.749 | 0.938 | 0.9 | ok |
| Fixed:Greedy | 200 | power80 | `~.` | gradient | 0.746 | 0.936 | 0.9 | ok |
| Fixed:Greedy | 50 | power20 | `~.` | lik_ratio | 0.123 | 0.928 | 0.9 | ok |
| Fixed:Greedy | 200 | power20 | `~.` | lik_ratio | 0.148 | 0.964 | 0.9 | ok |
| Fixed:Greedy | 50 | power50 | `~.` | lik_ratio | 0.262 | 0.947 | 0.9 | ok |
| Fixed:Greedy | 200 | power50 | `~.` | lik_ratio | 0.398 | 0.958 | 0.9 | ok |
| Fixed:Greedy | 50 | power80 | `~.` | lik_ratio | 0.453 | 0.959 | 0.9 | ok |
| Fixed:Greedy | 200 | power80 | `~.` | lik_ratio | 0.668 | 0.952 | 0.9 | ok |
| Fixed:Greedy | 50 | power20 | `~.` | rand | 0.156 |  | 0.95 | ok |
| Fixed:Greedy | 200 | power20 | `~.` | rand | 0.154 |  | 0.95 | ok |
| Fixed:Greedy | 50 | power50 | `~.` | rand | 0.338 |  | 0.95 | ok |
| Fixed:Greedy | 200 | power50 | `~.` | rand | 0.424 |  | 0.95 | ok |
| Fixed:Greedy | 50 | power80 | `~.` | rand | 0.546 |  | 0.95 | ok |
| Fixed:Greedy | 200 | power80 | `~.` | rand | 0.704 |  | 0.95 | ok |
| Fixed:Greedy | 50 | power20 | `~.` | score | 0.123 | 0.942 | 0.9 | ok |
| Fixed:Greedy | 200 | power20 | `~.` | score | 0.15 | 0.964 | 0.9 | ok |
| Fixed:Greedy | 50 | power50 | `~.` | score | 0.26 | 0.953 | 0.9 | ok |
| Fixed:Greedy | 200 | power50 | `~.` | score | 0.41 | 0.96 | 0.9 | ok |
| Fixed:Greedy | 50 | power80 | `~.` | score | 0.457 | 0.962 | 0.9 | ok |
| Fixed:Greedy | 200 | power80 | `~.` | score | 0.688 | 0.95 | 0.9 | ok |
| Fixed:Greedy | 50 | power20 | `~.` | wald | 0.122 | 0.944 | 0.9 | ok |
| Fixed:Greedy | 200 | power20 | `~.` | wald | 0.14 | 0.956 | 0.9 | ok |
| Fixed:Greedy | 50 | power50 | `~.` | wald | 0.299 | 0.966 | 0.9 | ok |
| Fixed:Greedy | 200 | power50 | `~.` | wald | 0.402 | 0.954 | 0.9 | ok |
| Fixed:Greedy | 50 | power80 | `~.` | wald | 0.452 | 0.945 | 0.9 | ok |
| Fixed:Greedy | 200 | power80 | `~.` | wald | 0.684 | 0.954 | 0.9 | ok |
| Fixed:Greedy@0.2 | 50 | power20 | `~.` | gradient | 0.211 | 0.939 | 0.9 | ok |
| Fixed:Greedy@0.2 | 200 | power20 | `~.` | gradient | 0.178 | 0.932 | 0.9 | ok |
| Fixed:Greedy@0.2 | 50 | power50 | `~.` | gradient | 0.401 | 0.943 | 0.9 | ok |
| Fixed:Greedy@0.2 | 200 | power50 | `~.` | gradient | 0.34 | 0.932 | 0.9 | ok |
| Fixed:Greedy@0.2 | 50 | power80 | `~.` | gradient | 0.591 | 0.971 | 0.9 | ok |
| Fixed:Greedy@0.2 | 200 | power80 | `~.` | gradient | 0.608 | 0.926 | 0.9 | ok |
| Fixed:Greedy@0.2 | 50 | power20 | `~.` | lik_ratio | 0.0771 | 0.935 | 0.9 | ok |
| Fixed:Greedy@0.2 | 200 | power20 | `~.` | lik_ratio | 0.156 | 0.944 | 0.9 | ok |
| Fixed:Greedy@0.2 | 50 | power50 | `~.` | lik_ratio | 0.198 | 0.939 | 0.9 | ok |
| Fixed:Greedy@0.2 | 200 | power50 | `~.` | lik_ratio | 0.298 | 0.952 | 0.9 | ok |
| Fixed:Greedy@0.2 | 50 | power80 | `~.` | lik_ratio | 0.333 | 0.949 | 0.9 | ok |
| Fixed:Greedy@0.2 | 200 | power80 | `~.` | lik_ratio | 0.536 | 0.95 | 0.9 | ok |
| Fixed:Greedy@0.2 | 50 | power20 | `~.` | rand | 0.088 |  | 0.95 | ok |
| Fixed:Greedy@0.2 | 200 | power20 | `~.` | rand | 0.144 |  | 0.95 | ok |
| Fixed:Greedy@0.2 | 50 | power50 | `~.` | rand | 0.196 |  | 0.95 | ok |
| Fixed:Greedy@0.2 | 200 | power50 | `~.` | rand | 0.292 |  | 0.95 | ok |
| Fixed:Greedy@0.2 | 50 | power80 | `~.` | rand | 0.38 |  | 0.95 | ok |
| Fixed:Greedy@0.2 | 200 | power80 | `~.` | rand | 0.548 |  | 0.95 | ok |
| Fixed:Greedy@0.2 | 50 | power20 | `~.` | score | 0.0669 | 0.937 | 0.9 | ok |
| Fixed:Greedy@0.2 | 200 | power20 | `~.` | score | 0.15 | 0.948 | 0.9 | ok |
| Fixed:Greedy@0.2 | 50 | power50 | `~.` | score | 0.153 | 0.941 | 0.9 | ok |
| Fixed:Greedy@0.2 | 200 | power50 | `~.` | score | 0.292 | 0.946 | 0.9 | ok |
| Fixed:Greedy@0.2 | 50 | power80 | `~.` | score | 0.285 | 0.949 | 0.9 | ok |
| Fixed:Greedy@0.2 | 200 | power80 | `~.` | score | 0.528 | 0.94 | 0.9 | ok |
| Fixed:Greedy@0.2 | 50 | power20 | `~.` | wald | 0.0865 | 0.952 | 0.9 | ok |
| Fixed:Greedy@0.2 | 200 | power20 | `~.` | wald | 0.152 | 0.942 | 0.9 | ok |
| Fixed:Greedy@0.2 | 50 | power50 | `~.` | wald | 0.156 | 0.943 | 0.9 | ok |
| Fixed:Greedy@0.2 | 200 | power50 | `~.` | wald | 0.274 | 0.952 | 0.9 | ok |
| Fixed:Greedy@0.2 | 50 | power80 | `~.` | wald | 0.256 | 0.956 | 0.9 | ok |
| Fixed:Greedy@0.2 | 200 | power80 | `~.` | wald | 0.506 | 0.946 | 0.9 | ok |
| Fixed:GreedyDOptimal | 50 | power20 | `~.` | gradient | 0.264 | 0.905 | 0.9 | ok |
| Fixed:GreedyDOptimal | 200 | power20 | `~.` | gradient | 0.194 | 0.942 | 0.9 | ok |
| Fixed:GreedyDOptimal | 50 | power50 | `~.` | gradient | 0.532 | 0.922 | 0.9 | ok |
| Fixed:GreedyDOptimal | 200 | power50 | `~.` | gradient | 0.47 | 0.94 | 0.9 | ok |
| Fixed:GreedyDOptimal | 50 | power80 | `~.` | gradient | 0.749 | 0.938 | 0.9 | ok |
| Fixed:GreedyDOptimal | 200 | power80 | `~.` | gradient | 0.746 | 0.932 | 0.9 | ok |
| Fixed:GreedyDOptimal | 50 | power20 | `~.` | lik_ratio | 0.123 | 0.928 | 0.9 | ok |
| Fixed:GreedyDOptimal | 200 | power20 | `~.` | lik_ratio | 0.148 | 0.964 | 0.9 | ok |
| Fixed:GreedyDOptimal | 50 | power50 | `~.` | lik_ratio | 0.262 | 0.947 | 0.9 | ok |
| Fixed:GreedyDOptimal | 200 | power50 | `~.` | lik_ratio | 0.396 | 0.958 | 0.9 | ok |
| Fixed:GreedyDOptimal | 50 | power80 | `~.` | lik_ratio | 0.453 | 0.959 | 0.9 | ok |
| Fixed:GreedyDOptimal | 200 | power80 | `~.` | lik_ratio | 0.668 | 0.952 | 0.9 | ok |
| Fixed:GreedyDOptimal | 50 | power20 | `~.` | rand | 0.156 |  | 0.95 | ok |
| Fixed:GreedyDOptimal | 200 | power20 | `~.` | rand | 0.15 |  | 0.95 | ok |
| Fixed:GreedyDOptimal | 50 | power50 | `~.` | rand | 0.338 |  | 0.95 | ok |
| Fixed:GreedyDOptimal | 200 | power50 | `~.` | rand | 0.422 |  | 0.95 | ok |
| Fixed:GreedyDOptimal | 50 | power80 | `~.` | rand | 0.546 |  | 0.95 | ok |
| Fixed:GreedyDOptimal | 200 | power80 | `~.` | rand | 0.704 |  | 0.95 | ok |
| Fixed:GreedyDOptimal | 50 | power20 | `~.` | score | 0.123 | 0.942 | 0.9 | ok |
| Fixed:GreedyDOptimal | 200 | power20 | `~.` | score | 0.15 | 0.964 | 0.9 | ok |
| Fixed:GreedyDOptimal | 50 | power50 | `~.` | score | 0.26 | 0.953 | 0.9 | ok |
| Fixed:GreedyDOptimal | 200 | power50 | `~.` | score | 0.406 | 0.96 | 0.9 | ok |
| Fixed:GreedyDOptimal | 50 | power80 | `~.` | score | 0.457 | 0.962 | 0.9 | ok |
| Fixed:GreedyDOptimal | 200 | power80 | `~.` | score | 0.688 | 0.95 | 0.9 | ok |
| Fixed:GreedyDOptimal | 50 | power20 | `~.` | wald | 0.122 | 0.944 | 0.9 | ok |
| Fixed:GreedyDOptimal | 200 | power20 | `~.` | wald | 0.14 | 0.956 | 0.9 | ok |
| Fixed:GreedyDOptimal | 50 | power50 | `~.` | wald | 0.299 | 0.966 | 0.9 | ok |
| Fixed:GreedyDOptimal | 200 | power50 | `~.` | wald | 0.398 | 0.952 | 0.9 | ok |
| Fixed:GreedyDOptimal | 50 | power80 | `~.` | wald | 0.452 | 0.945 | 0.9 | ok |
| Fixed:GreedyDOptimal | 200 | power80 | `~.` | wald | 0.682 | 0.952 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 50 | power20 | `~.` | gradient | 0.211 | 0.939 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 200 | power20 | `~.` | gradient | 0.178 | 0.932 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 50 | power50 | `~.` | gradient | 0.401 | 0.943 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 200 | power50 | `~.` | gradient | 0.34 | 0.932 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 50 | power80 | `~.` | gradient | 0.591 | 0.971 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 200 | power80 | `~.` | gradient | 0.604 | 0.926 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 50 | power20 | `~.` | lik_ratio | 0.0771 | 0.935 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 200 | power20 | `~.` | lik_ratio | 0.156 | 0.944 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 50 | power50 | `~.` | lik_ratio | 0.198 | 0.939 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 200 | power50 | `~.` | lik_ratio | 0.298 | 0.952 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 50 | power80 | `~.` | lik_ratio | 0.333 | 0.949 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 200 | power80 | `~.` | lik_ratio | 0.532 | 0.95 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 50 | power20 | `~.` | rand | 0.088 |  | 0.95 | ok |
| Fixed:GreedyDOptimal@0.2 | 200 | power20 | `~.` | rand | 0.144 |  | 0.95 | ok |
| Fixed:GreedyDOptimal@0.2 | 50 | power50 | `~.` | rand | 0.196 |  | 0.95 | ok |
| Fixed:GreedyDOptimal@0.2 | 200 | power50 | `~.` | rand | 0.288 |  | 0.95 | ok |
| Fixed:GreedyDOptimal@0.2 | 50 | power80 | `~.` | rand | 0.38 |  | 0.95 | ok |
| Fixed:GreedyDOptimal@0.2 | 200 | power80 | `~.` | rand | 0.542 |  | 0.95 | ok |
| Fixed:GreedyDOptimal@0.2 | 50 | power20 | `~.` | score | 0.0669 | 0.937 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 200 | power20 | `~.` | score | 0.15 | 0.948 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 50 | power50 | `~.` | score | 0.153 | 0.941 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 200 | power50 | `~.` | score | 0.292 | 0.946 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 50 | power80 | `~.` | score | 0.285 | 0.949 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 200 | power80 | `~.` | score | 0.524 | 0.94 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 50 | power20 | `~.` | wald | 0.0865 | 0.952 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 200 | power20 | `~.` | wald | 0.152 | 0.942 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 50 | power50 | `~.` | wald | 0.156 | 0.943 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 200 | power50 | `~.` | wald | 0.274 | 0.952 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 50 | power80 | `~.` | wald | 0.256 | 0.956 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 200 | power80 | `~.` | wald | 0.504 | 0.946 | 0.9 | ok |
| Fixed:iBCRD | 50 | power20 | `~.` | gradient | 0.247 | 0.904 | 0.9 | ok |
| Fixed:iBCRD | 200 | power20 | `~.` | gradient | 0.218 | 0.956 | 0.9 | ok |
| Fixed:iBCRD | 50 | power50 | `~.` | gradient | 0.49 | 0.94 | 0.9 | ok |
| Fixed:iBCRD | 200 | power50 | `~.` | gradient | 0.498 | 0.942 | 0.9 | ok |
| Fixed:iBCRD | 50 | power80 | `~.` | gradient | 0.735 | 0.963 | 0.9 | ok |
| Fixed:iBCRD | 200 | power80 | `~.` | gradient | 0.768 | 0.934 | 0.9 | ok |
| Fixed:iBCRD | 50 | power20 | `~.` | lik_ratio | 0.131 | 0.93 | 0.9 | ok |
| Fixed:iBCRD | 200 | power20 | `~.` | lik_ratio | 0.17 | 0.964 | 0.9 | ok |
| Fixed:iBCRD | 50 | power50 | `~.` | lik_ratio | 0.274 | 0.953 | 0.9 | ok |
| Fixed:iBCRD | 200 | power50 | `~.` | lik_ratio | 0.44 | 0.958 | 0.9 | ok |
| Fixed:iBCRD | 50 | power80 | `~.` | lik_ratio | 0.448 | 0.967 | 0.9 | ok |
| Fixed:iBCRD | 200 | power80 | `~.` | lik_ratio | 0.692 | 0.944 | 0.9 | ok |
| Fixed:iBCRD | 50 | power20 | `~.` | rand | 0.13 |  | 0.95 | ok |
| Fixed:iBCRD | 200 | power20 | `~.` | rand | 0.166 |  | 0.95 | ok |
| Fixed:iBCRD | 50 | power50 | `~.` | rand | 0.316 |  | 0.95 | ok |
| Fixed:iBCRD | 200 | power50 | `~.` | rand | 0.478 |  | 0.95 | ok |
| Fixed:iBCRD | 50 | power80 | `~.` | rand | 0.514 |  | 0.95 | ok |
| Fixed:iBCRD | 200 | power80 | `~.` | rand | 0.72 |  | 0.95 | ok |
| Fixed:iBCRD | 50 | power20 | `~.` | score | 0.118 | 0.936 | 0.9 | ok |
| Fixed:iBCRD | 200 | power20 | `~.` | score | 0.168 | 0.964 | 0.9 | ok |
| Fixed:iBCRD | 50 | power50 | `~.` | score | 0.268 | 0.959 | 0.9 | ok |
| Fixed:iBCRD | 200 | power50 | `~.` | score | 0.444 | 0.966 | 0.9 | ok |
| Fixed:iBCRD | 50 | power80 | `~.` | score | 0.444 | 0.97 | 0.9 | ok |
| Fixed:iBCRD | 200 | power80 | `~.` | score | 0.708 | 0.944 | 0.9 | ok |
| Fixed:iBCRD | 50 | power20 | `~.` | wald | 0.136 | 0.938 | 0.9 | ok |
| Fixed:iBCRD | 200 | power20 | `~.` | wald | 0.166 | 0.968 | 0.9 | ok |
| Fixed:iBCRD | 50 | power50 | `~.` | wald | 0.253 | 0.952 | 0.9 | ok |
| Fixed:iBCRD | 200 | power50 | `~.` | wald | 0.46 | 0.962 | 0.9 | ok |
| Fixed:iBCRD | 50 | power80 | `~.` | wald | 0.424 | 0.945 | 0.9 | ok |
| Fixed:iBCRD | 200 | power80 | `~.` | wald | 0.706 | 0.958 | 0.9 | ok |
| Fixed:iBCRD@0.2 | 50 | power20 | `~.` | gradient | 0.198 | 0.939 | 0.9 | ok |
| Fixed:iBCRD@0.2 | 200 | power20 | `~.` | gradient | 0.158 | 0.926 | 0.9 | ok |
| Fixed:iBCRD@0.2 | 50 | power50 | `~.` | gradient | 0.373 | 0.962 | 0.9 | ok |
| Fixed:iBCRD@0.2 | 200 | power50 | `~.` | gradient | 0.356 | 0.928 | 0.9 | ok |
| Fixed:iBCRD@0.2 | 50 | power80 | `~.` | gradient | 0.543 | 0.978 | 0.9 | ok |
| Fixed:iBCRD@0.2 | 200 | power80 | `~.` | gradient | 0.606 | 0.932 | 0.9 | ok |
| Fixed:iBCRD@0.2 | 50 | power20 | `~.` | lik_ratio | 0.0957 | 0.957 | 0.9 | ok |
| Fixed:iBCRD@0.2 | 200 | power20 | `~.` | lik_ratio | 0.13 | 0.958 | 0.9 | ok |
| Fixed:iBCRD@0.2 | 50 | power50 | `~.` | lik_ratio | 0.184 | 0.962 | 0.9 | ok |
| Fixed:iBCRD@0.2 | 200 | power50 | `~.` | lik_ratio | 0.308 | 0.958 | 0.9 | ok |
| Fixed:iBCRD@0.2 | 50 | power80 | `~.` | lik_ratio | 0.297 | 0.962 | 0.9 | ok |
| Fixed:iBCRD@0.2 | 200 | power80 | `~.` | lik_ratio | 0.534 | 0.972 | 0.9 | ok |
| Fixed:iBCRD@0.2 | 50 | power20 | `~.` | rand | 0.108 |  | 0.95 | ok |
| Fixed:iBCRD@0.2 | 200 | power20 | `~.` | rand | 0.116 |  | 0.95 | ok |
| Fixed:iBCRD@0.2 | 50 | power50 | `~.` | rand | 0.214 |  | 0.95 | ok |
| Fixed:iBCRD@0.2 | 200 | power50 | `~.` | rand | 0.302 |  | 0.95 | ok |
| Fixed:iBCRD@0.2 | 50 | power80 | `~.` | rand | 0.326 |  | 0.95 | ok |
| Fixed:iBCRD@0.2 | 200 | power80 | `~.` | rand | 0.536 |  | 0.95 | ok |
| Fixed:iBCRD@0.2 | 50 | power20 | `~.` | score | 0.0774 | 0.957 | 0.9 | ok |
| Fixed:iBCRD@0.2 | 200 | power20 | `~.` | score | 0.128 | 0.954 | 0.9 | ok |
| Fixed:iBCRD@0.2 | 50 | power50 | `~.` | score | 0.152 | 0.962 | 0.9 | ok |
| Fixed:iBCRD@0.2 | 200 | power50 | `~.` | score | 0.302 | 0.958 | 0.9 | ok |
| Fixed:iBCRD@0.2 | 50 | power80 | `~.` | score | 0.263 | 0.962 | 0.9 | ok |
| Fixed:iBCRD@0.2 | 200 | power80 | `~.` | score | 0.53 | 0.964 | 0.9 | ok |
| Fixed:iBCRD@0.2 | 50 | power20 | `~.` | wald | 0.0772 | 0.965 | 0.9 | ok |
| Fixed:iBCRD@0.2 | 200 | power20 | `~.` | wald | 0.112 | 0.944 | 0.9 | ok |
| Fixed:iBCRD@0.2 | 50 | power50 | `~.` | wald | 0.156 | 0.973 | 0.9 | ok |
| Fixed:iBCRD@0.2 | 200 | power50 | `~.` | wald | 0.296 | 0.942 | 0.9 | ok |
| Fixed:iBCRD@0.2 | 50 | power80 | `~.` | wald | 0.229 | 0.968 | 0.9 | ok |
| Fixed:iBCRD@0.2 | 200 | power80 | `~.` | wald | 0.504 | 0.952 | 0.9 | ok |
| Fixed:MatchingGreedyPairSwitching | 50 | power20 | `~.` | gradient | 0.277 | 0.907 | 0.9 | ok |
| Fixed:MatchingGreedyPairSwitching | 200 | power20 | `~.` | gradient | 0.202 | 0.932 | 0.9 | ok |
| Fixed:MatchingGreedyPairSwitching | 50 | power50 | `~.` | gradient | 0.522 | 0.911 | 0.9 | ok |
| Fixed:MatchingGreedyPairSwitching | 200 | power50 | `~.` | gradient | 0.502 | 0.932 | 0.9 | ok |
| Fixed:MatchingGreedyPairSwitching | 50 | power80 | `~.` | gradient | 0.747 | 0.947 | 0.9 | ok |
| Fixed:MatchingGreedyPairSwitching | 200 | power80 | `~.` | gradient | 0.818 | 0.924 | 0.9 | ok |
| Fixed:MatchingGreedyPairSwitching | 50 | power20 | `~.` | lik_ratio | 0.15 | 0.925 | 0.9 | ok |
| Fixed:MatchingGreedyPairSwitching | 200 | power20 | `~.` | lik_ratio | 0.174 | 0.948 | 0.9 | ok |
| Fixed:MatchingGreedyPairSwitching | 50 | power50 | `~.` | lik_ratio | 0.294 | 0.953 | 0.9 | ok |
| Fixed:MatchingGreedyPairSwitching | 200 | power50 | `~.` | lik_ratio | 0.432 | 0.95 | 0.9 | ok |
| Fixed:MatchingGreedyPairSwitching | 50 | power80 | `~.` | lik_ratio | 0.496 | 0.965 | 0.9 | ok |
| Fixed:MatchingGreedyPairSwitching | 200 | power80 | `~.` | lik_ratio | 0.736 | 0.934 | 0.9 | ok |
| Fixed:MatchingGreedyPairSwitching | 50 | power20 | `~.` | rand | 0.168 |  | 0.95 | ok |
| Fixed:MatchingGreedyPairSwitching | 200 | power20 | `~.` | rand | 0.186 |  | 0.95 | ok |
| Fixed:MatchingGreedyPairSwitching | 50 | power50 | `~.` | rand | 0.346 |  | 0.95 | ok |
| Fixed:MatchingGreedyPairSwitching | 200 | power50 | `~.` | rand | 0.442 |  | 0.95 | ok |
| Fixed:MatchingGreedyPairSwitching | 50 | power80 | `~.` | rand | 0.572 |  | 0.95 | ok |
| Fixed:MatchingGreedyPairSwitching | 200 | power80 | `~.` | rand | 0.762 |  | 0.95 | ok |
| Fixed:MatchingGreedyPairSwitching | 50 | power20 | `~.` | score | 0.136 | 0.931 | 0.9 | ok |
| Fixed:MatchingGreedyPairSwitching | 200 | power20 | `~.` | score | 0.18 | 0.944 | 0.9 | ok |
| Fixed:MatchingGreedyPairSwitching | 50 | power50 | `~.` | score | 0.291 | 0.955 | 0.9 | ok |
| Fixed:MatchingGreedyPairSwitching | 200 | power50 | `~.` | score | 0.442 | 0.948 | 0.9 | ok |
| Fixed:MatchingGreedyPairSwitching | 50 | power80 | `~.` | score | 0.508 | 0.977 | 0.9 | ok |
| Fixed:MatchingGreedyPairSwitching | 200 | power80 | `~.` | score | 0.756 | 0.934 | 0.9 | ok |
| Fixed:MatchingGreedyPairSwitching | 50 | power20 | `~.` | wald | 0.156 | 0.96 | 0.9 | ok |
| Fixed:MatchingGreedyPairSwitching | 200 | power20 | `~.` | wald | 0.18 | 0.944 | 0.9 | ok |
| Fixed:MatchingGreedyPairSwitching | 50 | power50 | `~.` | wald | 0.295 | 0.958 | 0.9 | ok |
| Fixed:MatchingGreedyPairSwitching | 200 | power50 | `~.` | wald | 0.438 | 0.946 | 0.9 | ok |
| Fixed:MatchingGreedyPairSwitching | 50 | power80 | `~.` | wald | 0.493 | 0.946 | 0.9 | ok |
| Fixed:MatchingGreedyPairSwitching | 200 | power80 | `~.` | wald | 0.742 | 0.948 | 0.9 | ok |
| Fixed:Optimal | 50 | power20 | `~.` | gradient | 0.256 | 0.912 | 0.9 | ok |
| Fixed:Optimal | 200 | power20 | `~.` | gradient | 0.21 | 0.936 | 0.9 | ok |
| Fixed:Optimal | 50 | power50 | `~.` | gradient | 0.508 | 0.932 | 0.9 | ok |
| Fixed:Optimal | 200 | power50 | `~.` | gradient | 0.5 | 0.936 | 0.9 | ok |
| Fixed:Optimal | 50 | power80 | `~.` | gradient | 0.748 | 0.956 | 0.9 | ok |
| Fixed:Optimal | 200 | power80 | `~.` | gradient | 0.754 | 0.918 | 0.9 | ok |
| Fixed:Optimal | 50 | power20 | `~.` | lik_ratio | 0.103 | 0.951 | 0.9 | ok |
| Fixed:Optimal | 200 | power20 | `~.` | lik_ratio | 0.144 | 0.95 | 0.9 | ok |
| Fixed:Optimal | 50 | power50 | `~.` | lik_ratio | 0.25 | 0.964 | 0.9 | ok |
| Fixed:Optimal | 200 | power50 | `~.` | lik_ratio | 0.434 | 0.96 | 0.9 | ok |
| Fixed:Optimal | 50 | power80 | `~.` | lik_ratio | 0.498 | 0.963 | 0.9 | ok |
| Fixed:Optimal | 200 | power80 | `~.` | lik_ratio | 0.666 | 0.946 | 0.9 | ok |
| Fixed:Optimal | 50 | power20 | `~.` | score | 0.113 | 0.963 | 0.9 | ok |
| Fixed:Optimal | 200 | power20 | `~.` | score | 0.146 | 0.952 | 0.9 | ok |
| Fixed:Optimal | 50 | power50 | `~.` | score | 0.242 | 0.966 | 0.9 | ok |
| Fixed:Optimal | 200 | power50 | `~.` | score | 0.444 | 0.958 | 0.9 | ok |
| Fixed:Optimal | 50 | power80 | `~.` | score | 0.483 | 0.963 | 0.9 | ok |
| Fixed:Optimal | 200 | power80 | `~.` | score | 0.678 | 0.954 | 0.9 | ok |
| Fixed:Optimal | 50 | power20 | `~.` | wald | 0.106 | 0.96 | 0.9 | ok |
| Fixed:Optimal | 200 | power20 | `~.` | wald | 0.164 | 0.952 | 0.9 | ok |
| Fixed:Optimal | 50 | power50 | `~.` | wald | 0.259 | 0.974 | 0.9 | ok |
| Fixed:Optimal | 200 | power50 | `~.` | wald | 0.434 | 0.956 | 0.9 | ok |
| Fixed:Optimal | 50 | power80 | `~.` | wald | 0.445 | 0.951 | 0.9 | ok |
| Fixed:Optimal | 200 | power80 | `~.` | wald | 0.69 | 0.95 | 0.9 | ok |
| Fixed:Optimal@0.2 | 50 | power20 | `~.` | gradient | 0.217 | 0.936 | 0.9 | ok |
| Fixed:Optimal@0.2 | 200 | power20 | `~.` | gradient | 0.19 | 0.91 | 0.9 | ok |
| Fixed:Optimal@0.2 | 50 | power50 | `~.` | gradient | 0.38 | 0.953 | 0.9 | ok |
| Fixed:Optimal@0.2 | 200 | power50 | `~.` | gradient | 0.375 | 0.924 | 0.9 | ok |
| Fixed:Optimal@0.2 | 50 | power80 | `~.` | gradient | 0.56 | 0.964 | 0.9 | ok |
| Fixed:Optimal@0.2 | 200 | power80 | `~.` | gradient | 0.609 | 0.9 | 0.9 | ok |
| Fixed:Optimal@0.2 | 50 | power20 | `~.` | lik_ratio | 0.0798 | 0.949 | 0.9 | ok |
| Fixed:Optimal@0.2 | 200 | power20 | `~.` | lik_ratio | 0.164 | 0.934 | 0.9 | ok |
| Fixed:Optimal@0.2 | 50 | power50 | `~.` | lik_ratio | 0.194 | 0.956 | 0.9 | ok |
| Fixed:Optimal@0.2 | 200 | power50 | `~.` | lik_ratio | 0.323 | 0.952 | 0.9 | ok |
| Fixed:Optimal@0.2 | 50 | power80 | `~.` | lik_ratio | 0.312 | 0.951 | 0.9 | ok |
| Fixed:Optimal@0.2 | 200 | power80 | `~.` | lik_ratio | 0.549 | 0.948 | 0.9 | ok |
| Fixed:Optimal@0.2 | 50 | power20 | `~.` | score | 0.0634 | 0.952 | 0.9 | ok |
| Fixed:Optimal@0.2 | 200 | power20 | `~.` | score | 0.156 | 0.932 | 0.9 | ok |
| Fixed:Optimal@0.2 | 50 | power50 | `~.` | score | 0.167 | 0.963 | 0.9 | ok |
| Fixed:Optimal@0.2 | 200 | power50 | `~.` | score | 0.323 | 0.954 | 0.9 | ok |
| Fixed:Optimal@0.2 | 50 | power80 | `~.` | score | 0.298 | 0.953 | 0.9 | ok |
| Fixed:Optimal@0.2 | 200 | power80 | `~.` | score | 0.541 | 0.94 | 0.9 | ok |
| Fixed:Optimal@0.2 | 50 | power20 | `~.` | wald | 0.0733 | 0.959 | 0.9 | ok |
| Fixed:Optimal@0.2 | 200 | power20 | `~.` | wald | 0.152 | 0.934 | 0.9 | ok |
| Fixed:Optimal@0.2 | 50 | power50 | `~.` | wald | 0.147 | 0.952 | 0.9 | ok |
| Fixed:Optimal@0.2 | 200 | power50 | `~.` | wald | 0.318 | 0.948 | 0.9 | ok |
| Fixed:Optimal@0.2 | 50 | power80 | `~.` | wald | 0.22 | 0.961 | 0.9 | ok |
| Fixed:Optimal@0.2 | 200 | power80 | `~.` | wald | 0.528 | 0.94 | 0.9 | ok |
| Fixed:OptimalBlocks | 50 | power20 | `~.` | gradient | 0.263 | 0.908 | 0.9 | ok |
| Fixed:OptimalBlocks | 200 | power20 | `~.` | gradient | 0.202 | 0.938 | 0.9 | ok |
| Fixed:OptimalBlocks | 50 | power50 | `~.` | gradient | 0.511 | 0.921 | 0.9 | ok |
| Fixed:OptimalBlocks | 200 | power50 | `~.` | gradient | 0.476 | 0.934 | 0.9 | ok |
| Fixed:OptimalBlocks | 50 | power80 | `~.` | gradient | 0.706 | 0.947 | 0.9 | ok |
| Fixed:OptimalBlocks | 200 | power80 | `~.` | gradient | 0.75 | 0.92 | 0.9 | ok |
| Fixed:OptimalBlocks | 50 | power20 | `~.` | lik_ratio | 0.123 | 0.932 | 0.9 | ok |
| Fixed:OptimalBlocks | 200 | power20 | `~.` | lik_ratio | 0.164 | 0.954 | 0.9 | ok |
| Fixed:OptimalBlocks | 50 | power50 | `~.` | lik_ratio | 0.276 | 0.938 | 0.9 | ok |
| Fixed:OptimalBlocks | 200 | power50 | `~.` | lik_ratio | 0.404 | 0.956 | 0.9 | ok |
| Fixed:OptimalBlocks | 50 | power80 | `~.` | lik_ratio | 0.427 | 0.954 | 0.9 | ok |
| Fixed:OptimalBlocks | 200 | power80 | `~.` | lik_ratio | 0.664 | 0.926 | 0.9 | ok |
| Fixed:OptimalBlocks | 50 | power20 | `~.` | rand | 0.146 |  | 0.95 | ok |
| Fixed:OptimalBlocks | 200 | power20 | `~.` | rand | 0.184 |  | 0.95 | ok |
| Fixed:OptimalBlocks | 50 | power50 | `~.` | rand | 0.32 |  | 0.95 | ok |
| Fixed:OptimalBlocks | 200 | power50 | `~.` | rand | 0.43 |  | 0.95 | ok |
| Fixed:OptimalBlocks | 50 | power80 | `~.` | rand | 0.522 |  | 0.95 | ok |
| Fixed:OptimalBlocks | 200 | power80 | `~.` | rand | 0.696 |  | 0.95 | ok |
| Fixed:OptimalBlocks | 50 | power20 | `~.` | score | 0.119 | 0.947 | 0.9 | ok |
| Fixed:OptimalBlocks | 200 | power20 | `~.` | score | 0.17 | 0.956 | 0.9 | ok |
| Fixed:OptimalBlocks | 50 | power50 | `~.` | score | 0.272 | 0.949 | 0.9 | ok |
| Fixed:OptimalBlocks | 200 | power50 | `~.` | score | 0.408 | 0.958 | 0.9 | ok |
| Fixed:OptimalBlocks | 50 | power80 | `~.` | score | 0.423 | 0.963 | 0.9 | ok |
| Fixed:OptimalBlocks | 200 | power80 | `~.` | score | 0.674 | 0.938 | 0.9 | ok |
| Fixed:OptimalBlocks | 50 | power20 | `~.` | wald | 0.13 | 0.942 | 0.9 | ok |
| Fixed:OptimalBlocks | 200 | power20 | `~.` | wald | 0.172 | 0.956 | 0.9 | ok |
| Fixed:OptimalBlocks | 50 | power50 | `~.` | wald | 0.288 | 0.948 | 0.9 | ok |
| Fixed:OptimalBlocks | 200 | power50 | `~.` | wald | 0.408 | 0.954 | 0.9 | ok |
| Fixed:OptimalBlocks | 50 | power80 | `~.` | wald | 0.449 | 0.955 | 0.9 | ok |
| Fixed:OptimalBlocks | 200 | power80 | `~.` | wald | 0.67 | 0.944 | 0.9 | ok |
| Fixed:OptimalBlocks@0.2 | 50 | power20 | `~.` | gradient | 0.236 | 0.952 | 0.9 | ok |
| Fixed:OptimalBlocks@0.2 | 200 | power20 | `~.` | gradient | 0.156 | 0.942 | 0.9 | ok |
| Fixed:OptimalBlocks@0.2 | 50 | power50 | `~.` | gradient | 0.417 | 0.96 | 0.9 | ok |
| Fixed:OptimalBlocks@0.2 | 200 | power50 | `~.` | gradient | 0.34 | 0.928 | 0.9 | ok |
| Fixed:OptimalBlocks@0.2 | 50 | power80 | `~.` | gradient | 0.595 | 0.976 | 0.9 | ok |
| Fixed:OptimalBlocks@0.2 | 200 | power80 | `~.` | gradient | 0.574 | 0.93 | 0.9 | ok |
| Fixed:OptimalBlocks@0.2 | 50 | power20 | `~.` | lik_ratio | 0.0855 | 0.967 | 0.9 | ok |
| Fixed:OptimalBlocks@0.2 | 200 | power20 | `~.` | lik_ratio | 0.112 | 0.962 | 0.9 | ok |
| Fixed:OptimalBlocks@0.2 | 50 | power50 | `~.` | lik_ratio | 0.185 | 0.955 | 0.9 | ok |
| Fixed:OptimalBlocks@0.2 | 200 | power50 | `~.` | lik_ratio | 0.286 | 0.956 | 0.9 | ok |
| Fixed:OptimalBlocks@0.2 | 50 | power80 | `~.` | lik_ratio | 0.286 | 0.97 | 0.9 | ok |
| Fixed:OptimalBlocks@0.2 | 200 | power80 | `~.` | lik_ratio | 0.506 | 0.96 | 0.9 | ok |
| Fixed:OptimalBlocks@0.2 | 50 | power20 | `~.` | rand | 0.092 |  | 0.95 | ok |
| Fixed:OptimalBlocks@0.2 | 200 | power20 | `~.` | rand | 0.132 |  | 0.95 | ok |
| Fixed:OptimalBlocks@0.2 | 50 | power50 | `~.` | rand | 0.188 |  | 0.95 | ok |
| Fixed:OptimalBlocks@0.2 | 200 | power50 | `~.` | rand | 0.296 |  | 0.95 | ok |
| Fixed:OptimalBlocks@0.2 | 50 | power80 | `~.` | rand | 0.334 |  | 0.95 | ok |
| Fixed:OptimalBlocks@0.2 | 200 | power80 | `~.` | rand | 0.514 |  | 0.95 | ok |
| Fixed:OptimalBlocks@0.2 | 50 | power20 | `~.` | score | 0.0652 | 0.967 | 0.9 | ok |
| Fixed:OptimalBlocks@0.2 | 200 | power20 | `~.` | score | 0.112 | 0.962 | 0.9 | ok |
| Fixed:OptimalBlocks@0.2 | 50 | power50 | `~.` | score | 0.15 | 0.955 | 0.9 | ok |
| Fixed:OptimalBlocks@0.2 | 200 | power50 | `~.` | score | 0.29 | 0.946 | 0.9 | ok |
| Fixed:OptimalBlocks@0.2 | 50 | power80 | `~.` | score | 0.251 | 0.967 | 0.9 | ok |
| Fixed:OptimalBlocks@0.2 | 200 | power80 | `~.` | score | 0.506 | 0.948 | 0.9 | ok |
| Fixed:OptimalBlocks@0.2 | 50 | power20 | `~.` | wald | 0.0692 | 0.971 | 0.9 | ok |
| Fixed:OptimalBlocks@0.2 | 200 | power20 | `~.` | wald | 0.114 | 0.958 | 0.9 | ok |
| Fixed:OptimalBlocks@0.2 | 50 | power50 | `~.` | wald | 0.13 | 0.971 | 0.9 | ok |
| Fixed:OptimalBlocks@0.2 | 200 | power50 | `~.` | wald | 0.276 | 0.946 | 0.9 | ok |
| Fixed:OptimalBlocks@0.2 | 50 | power80 | `~.` | wald | 0.225 | 0.976 | 0.9 | ok |
| Fixed:OptimalBlocks@0.2 | 200 | power80 | `~.` | wald | 0.478 | 0.952 | 0.9 | ok |
| Fixed:Rerandomization | 50 | power20 | `~.` | gradient | 0.278 | 0.904 | 0.9 | ok |
| Fixed:Rerandomization | 200 | power20 | `~.` | gradient | 0.23 | 0.922 | 0.9 | ok |
| Fixed:Rerandomization | 50 | power50 | `~.` | gradient | 0.498 | 0.917 | 0.9 | ok |
| Fixed:Rerandomization | 200 | power50 | `~.` | gradient | 0.498 | 0.928 | 0.9 | ok |
| Fixed:Rerandomization | 50 | power80 | `~.` | gradient | 0.715 | 0.951 | 0.9 | ok |
| Fixed:Rerandomization | 200 | power80 | `~.` | gradient | 0.788 | 0.924 | 0.9 | ok |
| Fixed:Rerandomization | 50 | power20 | `~.` | lik_ratio | 0.125 | 0.939 | 0.9 | ok |
| Fixed:Rerandomization | 200 | power20 | `~.` | lik_ratio | 0.186 | 0.95 | 0.9 | ok |
| Fixed:Rerandomization | 50 | power50 | `~.` | lik_ratio | 0.278 | 0.938 | 0.9 | ok |
| Fixed:Rerandomization | 200 | power50 | `~.` | lik_ratio | 0.422 | 0.956 | 0.9 | ok |
| Fixed:Rerandomization | 50 | power80 | `~.` | lik_ratio | 0.487 | 0.967 | 0.9 | ok |
| Fixed:Rerandomization | 200 | power80 | `~.` | lik_ratio | 0.72 | 0.938 | 0.9 | ok |
| Fixed:Rerandomization | 50 | power20 | `~.` | rand | 0.148 |  | 0.95 | ok |
| Fixed:Rerandomization | 200 | power20 | `~.` | rand | 0.194 |  | 0.95 | ok |
| Fixed:Rerandomization | 50 | power50 | `~.` | rand | 0.346 |  | 0.95 | ok |
| Fixed:Rerandomization | 200 | power50 | `~.` | rand | 0.44 |  | 0.95 | ok |
| Fixed:Rerandomization | 50 | power80 | `~.` | rand | 0.542 |  | 0.95 | ok |
| Fixed:Rerandomization | 200 | power80 | `~.` | rand | 0.75 |  | 0.95 | ok |
| Fixed:Rerandomization | 50 | power20 | `~.` | score | 0.117 | 0.943 | 0.9 | ok |
| Fixed:Rerandomization | 200 | power20 | `~.` | score | 0.194 | 0.948 | 0.9 | ok |
| Fixed:Rerandomization | 50 | power50 | `~.` | score | 0.266 | 0.938 | 0.9 | ok |
| Fixed:Rerandomization | 200 | power50 | `~.` | score | 0.432 | 0.956 | 0.9 | ok |
| Fixed:Rerandomization | 50 | power80 | `~.` | score | 0.491 | 0.972 | 0.9 | ok |
| Fixed:Rerandomization | 200 | power80 | `~.` | score | 0.732 | 0.934 | 0.9 | ok |
| Fixed:Rerandomization | 50 | power20 | `~.` | wald | 0.138 | 0.95 | 0.9 | ok |
| Fixed:Rerandomization | 200 | power20 | `~.` | wald | 0.194 | 0.948 | 0.9 | ok |
| Fixed:Rerandomization | 50 | power50 | `~.` | wald | 0.276 | 0.95 | 0.9 | ok |
| Fixed:Rerandomization | 200 | power50 | `~.` | wald | 0.428 | 0.958 | 0.9 | ok |
| Fixed:Rerandomization | 50 | power80 | `~.` | wald | 0.452 | 0.955 | 0.9 | ok |
| Fixed:Rerandomization | 200 | power80 | `~.` | wald | 0.73 | 0.948 | 0.9 | ok |
| Fixed:Rerandomization@0.2 | 50 | power20 | `~.` | gradient | 0.193 | 0.947 | 0.9 | ok |
| Fixed:Rerandomization@0.2 | 200 | power20 | `~.` | gradient | 0.164 | 0.936 | 0.9 | ok |
| Fixed:Rerandomization@0.2 | 50 | power50 | `~.` | gradient | 0.404 | 0.95 | 0.9 | ok |
| Fixed:Rerandomization@0.2 | 200 | power50 | `~.` | gradient | 0.336 | 0.938 | 0.9 | ok |
| Fixed:Rerandomization@0.2 | 50 | power80 | `~.` | gradient | 0.577 | 0.979 | 0.9 | ok |
| Fixed:Rerandomization@0.2 | 200 | power80 | `~.` | gradient | 0.548 | 0.922 | 0.9 | ok |
| Fixed:Rerandomization@0.2 | 50 | power20 | `~.` | lik_ratio | 0.0872 | 0.954 | 0.9 | ok |
| Fixed:Rerandomization@0.2 | 200 | power20 | `~.` | lik_ratio | 0.126 | 0.958 | 0.9 | ok |
| Fixed:Rerandomization@0.2 | 50 | power50 | `~.` | lik_ratio | 0.199 | 0.943 | 0.9 | ok |
| Fixed:Rerandomization@0.2 | 200 | power50 | `~.` | lik_ratio | 0.278 | 0.96 | 0.9 | ok |
| Fixed:Rerandomization@0.2 | 50 | power80 | `~.` | lik_ratio | 0.299 | 0.966 | 0.9 | ok |
| Fixed:Rerandomization@0.2 | 200 | power80 | `~.` | lik_ratio | 0.484 | 0.95 | 0.9 | ok |
| Fixed:Rerandomization@0.2 | 50 | power20 | `~.` | rand | 0.082 |  | 0.95 | ok |
| Fixed:Rerandomization@0.2 | 200 | power20 | `~.` | rand | 0.134 |  | 0.95 | ok |
| Fixed:Rerandomization@0.2 | 50 | power50 | `~.` | rand | 0.192 |  | 0.95 | ok |
| Fixed:Rerandomization@0.2 | 200 | power50 | `~.` | rand | 0.3 |  | 0.95 | ok |
| Fixed:Rerandomization@0.2 | 50 | power80 | `~.` | rand | 0.33 |  | 0.95 | ok |
| Fixed:Rerandomization@0.2 | 200 | power80 | `~.` | rand | 0.508 |  | 0.95 | ok |
| Fixed:Rerandomization@0.2 | 50 | power20 | `~.` | score | 0.0649 | 0.956 | 0.9 | ok |
| Fixed:Rerandomization@0.2 | 200 | power20 | `~.` | score | 0.12 | 0.962 | 0.9 | ok |
| Fixed:Rerandomization@0.2 | 50 | power50 | `~.` | score | 0.151 | 0.945 | 0.9 | ok |
| Fixed:Rerandomization@0.2 | 200 | power50 | `~.` | score | 0.282 | 0.956 | 0.9 | ok |
| Fixed:Rerandomization@0.2 | 50 | power80 | `~.` | score | 0.256 | 0.966 | 0.9 | ok |
| Fixed:Rerandomization@0.2 | 200 | power80 | `~.` | score | 0.484 | 0.94 | 0.9 | ok |
| Fixed:Rerandomization@0.2 | 50 | power20 | `~.` | wald | 0.0649 | 0.959 | 0.9 | ok |
| Fixed:Rerandomization@0.2 | 200 | power20 | `~.` | wald | 0.12 | 0.954 | 0.9 | ok |
| Fixed:Rerandomization@0.2 | 50 | power50 | `~.` | wald | 0.144 | 0.965 | 0.9 | ok |
| Fixed:Rerandomization@0.2 | 200 | power50 | `~.` | wald | 0.27 | 0.952 | 0.9 | ok |
| Fixed:Rerandomization@0.2 | 50 | power80 | `~.` | wald | 0.22 | 0.968 | 0.9 | ok |
| Fixed:Rerandomization@0.2 | 200 | power80 | `~.` | wald | 0.482 | 0.942 | 0.9 | ok |
| SeqOneByOne:Atkinson | 50 | power20 | `~.` | gradient | 0.273 | 0.907 | 0.9 | ok |
| SeqOneByOne:Atkinson | 200 | power20 | `~.` | gradient | 0.198 | 0.934 | 0.9 | ok |
| SeqOneByOne:Atkinson | 50 | power50 | `~.` | gradient | 0.515 | 0.912 | 0.9 | ok |
| SeqOneByOne:Atkinson | 200 | power50 | `~.` | gradient | 0.442 | 0.938 | 0.9 | ok |
| SeqOneByOne:Atkinson | 50 | power80 | `~.` | gradient | 0.747 | 0.953 | 0.9 | ok |
| SeqOneByOne:Atkinson | 200 | power80 | `~.` | gradient | 0.724 | 0.944 | 0.9 | ok |
| SeqOneByOne:Atkinson | 50 | power20 | `~.` | lik_ratio | 0.115 | 0.923 | 0.9 | ok |
| SeqOneByOne:Atkinson | 200 | power20 | `~.` | lik_ratio | 0.166 | 0.956 | 0.9 | ok |
| SeqOneByOne:Atkinson | 50 | power50 | `~.` | lik_ratio | 0.277 | 0.95 | 0.9 | ok |
| SeqOneByOne:Atkinson | 200 | power50 | `~.` | lik_ratio | 0.368 | 0.96 | 0.9 | ok |
| SeqOneByOne:Atkinson | 50 | power80 | `~.` | lik_ratio | 0.462 | 0.96 | 0.9 | ok |
| SeqOneByOne:Atkinson | 200 | power80 | `~.` | lik_ratio | 0.65 | 0.964 | 0.9 | ok |
| SeqOneByOne:Atkinson | 50 | power20 | `~.` | rand | 0.152 |  | 0.95 | ok |
| SeqOneByOne:Atkinson | 200 | power20 | `~.` | rand | 0.166 |  | 0.95 | ok |
| SeqOneByOne:Atkinson | 50 | power50 | `~.` | rand | 0.312 |  | 0.95 | ok |
| SeqOneByOne:Atkinson | 200 | power50 | `~.` | rand | 0.39 |  | 0.95 | ok |
| SeqOneByOne:Atkinson | 50 | power80 | `~.` | rand | 0.552 |  | 0.95 | ok |
| SeqOneByOne:Atkinson | 200 | power80 | `~.` | rand | 0.688 |  | 0.95 | ok |
| SeqOneByOne:Atkinson | 50 | power20 | `~.` | score | 0.111 | 0.923 | 0.9 | ok |
| SeqOneByOne:Atkinson | 200 | power20 | `~.` | score | 0.166 | 0.958 | 0.9 | ok |
| SeqOneByOne:Atkinson | 50 | power50 | `~.` | score | 0.269 | 0.948 | 0.9 | ok |
| SeqOneByOne:Atkinson | 200 | power50 | `~.` | score | 0.37 | 0.96 | 0.9 | ok |
| SeqOneByOne:Atkinson | 50 | power80 | `~.` | score | 0.47 | 0.962 | 0.9 | ok |
| SeqOneByOne:Atkinson | 200 | power80 | `~.` | score | 0.658 | 0.97 | 0.9 | ok |
| SeqOneByOne:Atkinson | 50 | power20 | `~.` | wald | 0.136 | 0.954 | 0.9 | ok |
| SeqOneByOne:Atkinson | 200 | power20 | `~.` | wald | 0.16 | 0.96 | 0.9 | ok |
| SeqOneByOne:Atkinson | 50 | power50 | `~.` | wald | 0.297 | 0.954 | 0.9 | ok |
| SeqOneByOne:Atkinson | 200 | power50 | `~.` | wald | 0.374 | 0.96 | 0.9 | ok |
| SeqOneByOne:Atkinson | 50 | power80 | `~.` | wald | 0.424 | 0.949 | 0.9 | ok |
| SeqOneByOne:Atkinson | 200 | power80 | `~.` | wald | 0.652 | 0.966 | 0.9 | ok |
| SeqOneByOne:Bernoulli | 50 | power20 | `~.` | gradient | 0.273 | 0.902 | 0.9 | ok |
| SeqOneByOne:Bernoulli | 200 | power20 | `~.` | gradient | 0.224 | 0.934 | 0.9 | ok |
| SeqOneByOne:Bernoulli | 50 | power50 | `~.` | gradient | 0.502 | 0.897 | 0.9 | ok |
| SeqOneByOne:Bernoulli | 200 | power50 | `~.` | gradient | 0.488 | 0.926 | 0.9 | ok |
| SeqOneByOne:Bernoulli | 50 | power80 | `~.` | gradient | 0.709 | 0.943 | 0.9 | ok |
| SeqOneByOne:Bernoulli | 200 | power80 | `~.` | gradient | 0.774 | 0.926 | 0.9 | ok |
| SeqOneByOne:Bernoulli | 50 | power20 | `~.` | lik_ratio | 0.119 | 0.937 | 0.9 | ok |
| SeqOneByOne:Bernoulli | 200 | power20 | `~.` | lik_ratio | 0.166 | 0.96 | 0.9 | ok |
| SeqOneByOne:Bernoulli | 50 | power50 | `~.` | lik_ratio | 0.27 | 0.953 | 0.9 | ok |
| SeqOneByOne:Bernoulli | 200 | power50 | `~.` | lik_ratio | 0.418 | 0.946 | 0.9 | ok |
| SeqOneByOne:Bernoulli | 50 | power80 | `~.` | lik_ratio | 0.465 | 0.958 | 0.9 | ok |
| SeqOneByOne:Bernoulli | 200 | power80 | `~.` | lik_ratio | 0.684 | 0.934 | 0.9 | ok |
| SeqOneByOne:Bernoulli | 50 | power20 | `~.` | rand | 0.16 |  | 0.95 | ok |
| SeqOneByOne:Bernoulli | 200 | power20 | `~.` | rand | 0.174 |  | 0.95 | ok |
| SeqOneByOne:Bernoulli | 50 | power50 | `~.` | rand | 0.308 |  | 0.95 | ok |
| SeqOneByOne:Bernoulli | 200 | power50 | `~.` | rand | 0.442 |  | 0.95 | ok |
| SeqOneByOne:Bernoulli | 50 | power80 | `~.` | rand | 0.536 |  | 0.95 | ok |
| SeqOneByOne:Bernoulli | 200 | power80 | `~.` | rand | 0.712 |  | 0.95 | ok |
| SeqOneByOne:Bernoulli | 50 | power20 | `~.` | score | 0.115 | 0.941 | 0.9 | ok |
| SeqOneByOne:Bernoulli | 200 | power20 | `~.` | score | 0.172 | 0.958 | 0.9 | ok |
| SeqOneByOne:Bernoulli | 50 | power50 | `~.` | score | 0.25 | 0.957 | 0.9 | ok |
| SeqOneByOne:Bernoulli | 200 | power50 | `~.` | score | 0.424 | 0.952 | 0.9 | ok |
| SeqOneByOne:Bernoulli | 50 | power80 | `~.` | score | 0.463 | 0.963 | 0.9 | ok |
| SeqOneByOne:Bernoulli | 200 | power80 | `~.` | score | 0.704 | 0.94 | 0.9 | ok |
| SeqOneByOne:Bernoulli | 50 | power20 | `~.` | wald | 0.148 | 0.946 | 0.9 | ok |
| SeqOneByOne:Bernoulli | 200 | power20 | `~.` | wald | 0.19 | 0.958 | 0.9 | ok |
| SeqOneByOne:Bernoulli | 50 | power50 | `~.` | wald | 0.277 | 0.956 | 0.9 | ok |
| SeqOneByOne:Bernoulli | 200 | power50 | `~.` | wald | 0.434 | 0.952 | 0.9 | ok |
| SeqOneByOne:Bernoulli | 50 | power80 | `~.` | wald | 0.435 | 0.965 | 0.9 | ok |
| SeqOneByOne:Bernoulli | 200 | power80 | `~.` | wald | 0.696 | 0.952 | 0.9 | ok |
| SeqOneByOne:Bernoulli@0.2 | 50 | power20 | `~.` | gradient | 0.216 | 0.932 | 0.9 | ok |
| SeqOneByOne:Bernoulli@0.2 | 200 | power20 | `~.` | gradient | 0.168 | 0.936 | 0.9 | ok |
| SeqOneByOne:Bernoulli@0.2 | 50 | power50 | `~.` | gradient | 0.372 | 0.932 | 0.9 | ok |
| SeqOneByOne:Bernoulli@0.2 | 200 | power50 | `~.` | gradient | 0.372 | 0.948 | 0.9 | ok |
| SeqOneByOne:Bernoulli@0.2 | 50 | power80 | `~.` | gradient | 0.544 | 0.962 | 0.9 | ok |
| SeqOneByOne:Bernoulli@0.2 | 200 | power80 | `~.` | gradient | 0.64 | 0.952 | 0.9 | ok |
| SeqOneByOne:Bernoulli@0.2 | 50 | power20 | `~.` | lik_ratio | 0.0747 | 0.936 | 0.9 | ok |
| SeqOneByOne:Bernoulli@0.2 | 200 | power20 | `~.` | lik_ratio | 0.14 | 0.97 | 0.9 | ok |
| SeqOneByOne:Bernoulli@0.2 | 50 | power50 | `~.` | lik_ratio | 0.157 | 0.942 | 0.9 | ok |
| SeqOneByOne:Bernoulli@0.2 | 200 | power50 | `~.` | lik_ratio | 0.306 | 0.966 | 0.9 | ok |
| SeqOneByOne:Bernoulli@0.2 | 50 | power80 | `~.` | lik_ratio | 0.262 | 0.939 | 0.9 | ok |
| SeqOneByOne:Bernoulli@0.2 | 200 | power80 | `~.` | lik_ratio | 0.576 | 0.968 | 0.9 | ok |
| SeqOneByOne:Bernoulli@0.2 | 50 | power20 | `~.` | rand | 0.098 |  | 0.95 | ok |
| SeqOneByOne:Bernoulli@0.2 | 200 | power20 | `~.` | rand | 0.14 |  | 0.95 | ok |
| SeqOneByOne:Bernoulli@0.2 | 50 | power50 | `~.` | rand | 0.228 |  | 0.95 | ok |
| SeqOneByOne:Bernoulli@0.2 | 200 | power50 | `~.` | rand | 0.308 |  | 0.95 | ok |
| SeqOneByOne:Bernoulli@0.2 | 50 | power80 | `~.` | rand | 0.338 |  | 0.95 | ok |
| SeqOneByOne:Bernoulli@0.2 | 200 | power80 | `~.` | rand | 0.576 |  | 0.95 | ok |
| SeqOneByOne:Bernoulli@0.2 | 50 | power20 | `~.` | score | 0.0705 | 0.938 | 0.9 | ok |
| SeqOneByOne:Bernoulli@0.2 | 200 | power20 | `~.` | score | 0.138 | 0.964 | 0.9 | ok |
| SeqOneByOne:Bernoulli@0.2 | 50 | power50 | `~.` | score | 0.13 | 0.949 | 0.9 | ok |
| SeqOneByOne:Bernoulli@0.2 | 200 | power50 | `~.` | score | 0.302 | 0.968 | 0.9 | ok |
| SeqOneByOne:Bernoulli@0.2 | 50 | power80 | `~.` | score | 0.217 | 0.942 | 0.9 | ok |
| SeqOneByOne:Bernoulli@0.2 | 200 | power80 | `~.` | score | 0.576 | 0.968 | 0.9 | ok |
| SeqOneByOne:Bernoulli@0.2 | 50 | power20 | `~.` | wald | 0.0842 | 0.94 | 0.9 | ok |
| SeqOneByOne:Bernoulli@0.2 | 200 | power20 | `~.` | wald | 0.134 | 0.966 | 0.9 | ok |
| SeqOneByOne:Bernoulli@0.2 | 50 | power50 | `~.` | wald | 0.159 | 0.962 | 0.9 | ok |
| SeqOneByOne:Bernoulli@0.2 | 200 | power50 | `~.` | wald | 0.308 | 0.966 | 0.9 | ok |
| SeqOneByOne:Bernoulli@0.2 | 50 | power80 | `~.` | wald | 0.231 | 0.957 | 0.9 | ok |
| SeqOneByOne:Bernoulli@0.2 | 200 | power80 | `~.` | wald | 0.56 | 0.964 | 0.9 | ok |
| SeqOneByOne:Efron | 50 | power20 | `~.` | gradient | 0.247 | 0.889 | 0.9 | ok |
| SeqOneByOne:Efron | 200 | power20 | `~.` | gradient | 0.194 | 0.938 | 0.9 | ok |
| SeqOneByOne:Efron | 50 | power50 | `~.` | gradient | 0.484 | 0.909 | 0.9 | ok |
| SeqOneByOne:Efron | 200 | power50 | `~.` | gradient | 0.502 | 0.94 | 0.9 | ok |
| SeqOneByOne:Efron | 50 | power80 | `~.` | gradient | 0.702 | 0.95 | 0.9 | ok |
| SeqOneByOne:Efron | 200 | power80 | `~.` | gradient | 0.778 | 0.928 | 0.9 | ok |
| SeqOneByOne:Efron | 50 | power20 | `~.` | lik_ratio | 0.0974 | 0.93 | 0.9 | ok |
| SeqOneByOne:Efron | 200 | power20 | `~.` | lik_ratio | 0.146 | 0.954 | 0.9 | ok |
| SeqOneByOne:Efron | 50 | power50 | `~.` | lik_ratio | 0.248 | 0.939 | 0.9 | ok |
| SeqOneByOne:Efron | 200 | power50 | `~.` | lik_ratio | 0.406 | 0.958 | 0.9 | ok |
| SeqOneByOne:Efron | 50 | power80 | `~.` | lik_ratio | 0.431 | 0.96 | 0.9 | ok |
| SeqOneByOne:Efron | 200 | power80 | `~.` | lik_ratio | 0.696 | 0.944 | 0.9 | ok |
| SeqOneByOne:Efron | 50 | power20 | `~.` | rand | 0.144 |  | 0.95 | ok |
| SeqOneByOne:Efron | 200 | power20 | `~.` | rand | 0.166 |  | 0.95 | ok |
| SeqOneByOne:Efron | 50 | power50 | `~.` | rand | 0.334 |  | 0.95 | ok |
| SeqOneByOne:Efron | 200 | power50 | `~.` | rand | 0.442 |  | 0.95 | ok |
| SeqOneByOne:Efron | 50 | power80 | `~.` | rand | 0.546 |  | 0.95 | ok |
| SeqOneByOne:Efron | 200 | power80 | `~.` | rand | 0.742 |  | 0.95 | ok |
| SeqOneByOne:Efron | 50 | power20 | `~.` | score | 0.103 | 0.936 | 0.9 | ok |
| SeqOneByOne:Efron | 200 | power20 | `~.` | score | 0.142 | 0.956 | 0.9 | ok |
| SeqOneByOne:Efron | 50 | power50 | `~.` | score | 0.238 | 0.945 | 0.9 | ok |
| SeqOneByOne:Efron | 200 | power50 | `~.` | score | 0.404 | 0.956 | 0.9 | ok |
| SeqOneByOne:Efron | 50 | power80 | `~.` | score | 0.417 | 0.967 | 0.9 | ok |
| SeqOneByOne:Efron | 200 | power80 | `~.` | score | 0.72 | 0.95 | 0.9 | ok |
| SeqOneByOne:Efron | 50 | power20 | `~.` | wald | 0.116 | 0.952 | 0.9 | ok |
| SeqOneByOne:Efron | 200 | power20 | `~.` | wald | 0.16 | 0.96 | 0.9 | ok |
| SeqOneByOne:Efron | 50 | power50 | `~.` | wald | 0.269 | 0.944 | 0.9 | ok |
| SeqOneByOne:Efron | 200 | power50 | `~.` | wald | 0.422 | 0.95 | 0.9 | ok |
| SeqOneByOne:Efron | 50 | power80 | `~.` | wald | 0.437 | 0.96 | 0.9 | ok |
| SeqOneByOne:Efron | 200 | power80 | `~.` | wald | 0.712 | 0.954 | 0.9 | ok |
| SeqOneByOne:iBCRD | 50 | power20 | `~.` | gradient | 0.284 | 0.891 | 0.9 | ok |
| SeqOneByOne:iBCRD | 200 | power20 | `~.` | gradient | 0.192 | 0.93 | 0.9 | ok |
| SeqOneByOne:iBCRD | 50 | power50 | `~.` | gradient | 0.51 | 0.925 | 0.9 | ok |
| SeqOneByOne:iBCRD | 200 | power50 | `~.` | gradient | 0.474 | 0.934 | 0.9 | ok |
| SeqOneByOne:iBCRD | 50 | power80 | `~.` | gradient | 0.715 | 0.942 | 0.9 | ok |
| SeqOneByOne:iBCRD | 200 | power80 | `~.` | gradient | 0.786 | 0.926 | 0.9 | ok |
| SeqOneByOne:iBCRD | 50 | power20 | `~.` | lik_ratio | 0.122 | 0.932 | 0.9 | ok |
| SeqOneByOne:iBCRD | 200 | power20 | `~.` | lik_ratio | 0.144 | 0.952 | 0.9 | ok |
| SeqOneByOne:iBCRD | 50 | power50 | `~.` | lik_ratio | 0.289 | 0.947 | 0.9 | ok |
| SeqOneByOne:iBCRD | 200 | power50 | `~.` | lik_ratio | 0.398 | 0.948 | 0.9 | ok |
| SeqOneByOne:iBCRD | 50 | power80 | `~.` | lik_ratio | 0.466 | 0.967 | 0.9 | ok |
| SeqOneByOne:iBCRD | 200 | power80 | `~.` | lik_ratio | 0.7 | 0.94 | 0.9 | ok |
| SeqOneByOne:iBCRD | 50 | power20 | `~.` | rand | 0.138 |  | 0.95 | ok |
| SeqOneByOne:iBCRD | 200 | power20 | `~.` | rand | 0.168 |  | 0.95 | ok |
| SeqOneByOne:iBCRD | 50 | power50 | `~.` | rand | 0.34 |  | 0.95 | ok |
| SeqOneByOne:iBCRD | 200 | power50 | `~.` | rand | 0.41 |  | 0.95 | ok |
| SeqOneByOne:iBCRD | 50 | power80 | `~.` | rand | 0.558 |  | 0.95 | ok |
| SeqOneByOne:iBCRD | 200 | power80 | `~.` | rand | 0.728 |  | 0.95 | ok |
| SeqOneByOne:iBCRD | 50 | power20 | `~.` | score | 0.116 | 0.943 | 0.9 | ok |
| SeqOneByOne:iBCRD | 200 | power20 | `~.` | score | 0.154 | 0.946 | 0.9 | ok |
| SeqOneByOne:iBCRD | 50 | power50 | `~.` | score | 0.265 | 0.949 | 0.9 | ok |
| SeqOneByOne:iBCRD | 200 | power50 | `~.` | score | 0.406 | 0.952 | 0.9 | ok |
| SeqOneByOne:iBCRD | 50 | power80 | `~.` | score | 0.458 | 0.972 | 0.9 | ok |
| SeqOneByOne:iBCRD | 200 | power80 | `~.` | score | 0.708 | 0.942 | 0.9 | ok |
| SeqOneByOne:iBCRD | 50 | power20 | `~.` | wald | 0.14 | 0.962 | 0.9 | ok |
| SeqOneByOne:iBCRD | 200 | power20 | `~.` | wald | 0.158 | 0.942 | 0.9 | ok |
| SeqOneByOne:iBCRD | 50 | power50 | `~.` | wald | 0.276 | 0.962 | 0.9 | ok |
| SeqOneByOne:iBCRD | 200 | power50 | `~.` | wald | 0.41 | 0.956 | 0.9 | ok |
| SeqOneByOne:iBCRD | 50 | power80 | `~.` | wald | 0.479 | 0.945 | 0.9 | ok |
| SeqOneByOne:iBCRD | 200 | power80 | `~.` | wald | 0.702 | 0.946 | 0.9 | ok |
| SeqOneByOne:iBCRD@0.2 | 50 | power20 | `~.` | gradient | 0.201 | 0.936 | 0.9 | ok |
| SeqOneByOne:iBCRD@0.2 | 200 | power20 | `~.` | gradient | 0.184 | 0.93 | 0.9 | ok |
| SeqOneByOne:iBCRD@0.2 | 50 | power50 | `~.` | gradient | 0.331 | 0.944 | 0.9 | ok |
| SeqOneByOne:iBCRD@0.2 | 200 | power50 | `~.` | gradient | 0.38 | 0.934 | 0.9 | ok |
| SeqOneByOne:iBCRD@0.2 | 50 | power80 | `~.` | gradient | 0.51 | 0.967 | 0.9 | ok |
| SeqOneByOne:iBCRD@0.2 | 200 | power80 | `~.` | gradient | 0.622 | 0.942 | 0.9 | ok |
| SeqOneByOne:iBCRD@0.2 | 50 | power20 | `~.` | lik_ratio | 0.104 | 0.943 | 0.9 | ok |
| SeqOneByOne:iBCRD@0.2 | 200 | power20 | `~.` | lik_ratio | 0.15 | 0.954 | 0.9 | ok |
| SeqOneByOne:iBCRD@0.2 | 50 | power50 | `~.` | lik_ratio | 0.182 | 0.942 | 0.9 | ok |
| SeqOneByOne:iBCRD@0.2 | 200 | power50 | `~.` | lik_ratio | 0.338 | 0.966 | 0.9 | ok |
| SeqOneByOne:iBCRD@0.2 | 50 | power80 | `~.` | lik_ratio | 0.266 | 0.955 | 0.9 | ok |
| SeqOneByOne:iBCRD@0.2 | 200 | power80 | `~.` | lik_ratio | 0.578 | 0.964 | 0.9 | ok |
| SeqOneByOne:iBCRD@0.2 | 50 | power20 | `~.` | rand | 0.092 |  | 0.95 | ok |
| SeqOneByOne:iBCRD@0.2 | 200 | power20 | `~.` | rand | 0.164 |  | 0.95 | ok |
| SeqOneByOne:iBCRD@0.2 | 50 | power50 | `~.` | rand | 0.168 |  | 0.95 | ok |
| SeqOneByOne:iBCRD@0.2 | 200 | power50 | `~.` | rand | 0.352 |  | 0.95 | ok |
| SeqOneByOne:iBCRD@0.2 | 50 | power80 | `~.` | rand | 0.298 |  | 0.95 | ok |
| SeqOneByOne:iBCRD@0.2 | 200 | power80 | `~.` | rand | 0.57 |  | 0.95 | ok |
| SeqOneByOne:iBCRD@0.2 | 50 | power20 | `~.` | score | 0.0807 | 0.945 | 0.9 | ok |
| SeqOneByOne:iBCRD@0.2 | 200 | power20 | `~.` | score | 0.15 | 0.96 | 0.9 | ok |
| SeqOneByOne:iBCRD@0.2 | 50 | power50 | `~.` | score | 0.17 | 0.949 | 0.9 | ok |
| SeqOneByOne:iBCRD@0.2 | 200 | power50 | `~.` | score | 0.336 | 0.964 | 0.9 | ok |
| SeqOneByOne:iBCRD@0.2 | 50 | power80 | `~.` | score | 0.244 | 0.964 | 0.9 | ok |
| SeqOneByOne:iBCRD@0.2 | 200 | power80 | `~.` | score | 0.566 | 0.962 | 0.9 | ok |
| SeqOneByOne:iBCRD@0.2 | 50 | power20 | `~.` | wald | 0.0859 | 0.953 | 0.9 | ok |
| SeqOneByOne:iBCRD@0.2 | 200 | power20 | `~.` | wald | 0.15 | 0.96 | 0.9 | ok |
| SeqOneByOne:iBCRD@0.2 | 50 | power50 | `~.` | wald | 0.135 | 0.936 | 0.9 | ok |
| SeqOneByOne:iBCRD@0.2 | 200 | power50 | `~.` | wald | 0.34 | 0.966 | 0.9 | ok |
| SeqOneByOne:iBCRD@0.2 | 50 | power80 | `~.` | wald | 0.213 | 0.95 | 0.9 | ok |
| SeqOneByOne:iBCRD@0.2 | 200 | power80 | `~.` | wald | 0.552 | 0.962 | 0.9 | ok |
| SeqOneByOne:KK14 | 50 | power20 | `~.` | gradient | 0.244 | 0.912 | 0.9 | ok |
| SeqOneByOne:KK14 | 200 | power20 | `~.` | gradient | 0.208 | 0.958 | 0.9 | ok |
| SeqOneByOne:KK14 | 50 | power50 | `~.` | gradient | 0.47 | 0.928 | 0.9 | ok |
| SeqOneByOne:KK14 | 200 | power50 | `~.` | gradient | 0.512 | 0.96 | 0.9 | ok |
| SeqOneByOne:KK14 | 50 | power80 | `~.` | gradient | 0.732 | 0.961 | 0.9 | ok |
| SeqOneByOne:KK14 | 200 | power80 | `~.` | gradient | 0.792 | 0.946 | 0.9 | ok |
| SeqOneByOne:KK14 | 50 | power20 | `~.` | lik_ratio | 0.117 | 0.945 | 0.9 | ok |
| SeqOneByOne:KK14 | 200 | power20 | `~.` | lik_ratio | 0.158 | 0.97 | 0.9 | ok |
| SeqOneByOne:KK14 | 50 | power50 | `~.` | lik_ratio | 0.244 | 0.96 | 0.9 | ok |
| SeqOneByOne:KK14 | 200 | power50 | `~.` | lik_ratio | 0.428 | 0.976 | 0.9 | ok |
| SeqOneByOne:KK14 | 50 | power80 | `~.` | lik_ratio | 0.453 | 0.968 | 0.9 | ok |
| SeqOneByOne:KK14 | 200 | power80 | `~.` | lik_ratio | 0.706 | 0.96 | 0.9 | ok |
| SeqOneByOne:KK14 | 50 | power20 | `~.` | rand | 0.114 |  | 0.95 | ok |
| SeqOneByOne:KK14 | 200 | power20 | `~.` | rand | 0.184 |  | 0.95 | ok |
| SeqOneByOne:KK14 | 50 | power50 | `~.` | rand | 0.296 |  | 0.95 | ok |
| SeqOneByOne:KK14 | 200 | power50 | `~.` | rand | 0.44 |  | 0.95 | ok |
| SeqOneByOne:KK14 | 50 | power80 | `~.` | rand | 0.534 |  | 0.95 | ok |
| SeqOneByOne:KK14 | 200 | power80 | `~.` | rand | 0.73 |  | 0.95 | ok |
| SeqOneByOne:KK14 | 50 | power20 | `~.` | score | 0.105 | 0.957 | 0.9 | ok |
| SeqOneByOne:KK14 | 200 | power20 | `~.` | score | 0.17 | 0.97 | 0.9 | ok |
| SeqOneByOne:KK14 | 50 | power50 | `~.` | score | 0.244 | 0.966 | 0.9 | ok |
| SeqOneByOne:KK14 | 200 | power50 | `~.` | score | 0.44 | 0.972 | 0.9 | ok |
| SeqOneByOne:KK14 | 50 | power80 | `~.` | score | 0.455 | 0.975 | 0.9 | ok |
| SeqOneByOne:KK14 | 200 | power80 | `~.` | score | 0.714 | 0.968 | 0.9 | ok |
| SeqOneByOne:KK14 | 50 | power20 | `~.` | wald | 0.104 | 0.96 | 0.9 | ok |
| SeqOneByOne:KK14 | 200 | power20 | `~.` | wald | 0.162 | 0.968 | 0.9 | ok |
| SeqOneByOne:KK14 | 50 | power50 | `~.` | wald | 0.217 | 0.976 | 0.9 | ok |
| SeqOneByOne:KK14 | 200 | power50 | `~.` | wald | 0.424 | 0.972 | 0.9 | ok |
| SeqOneByOne:KK14 | 50 | power80 | `~.` | wald | 0.365 | 0.97 | 0.9 | ok |
| SeqOneByOne:KK14 | 200 | power80 | `~.` | wald | 0.708 | 0.962 | 0.9 | ok |
| SeqOneByOne:KK21 | 50 | power20 | `~.` | gradient | 0.23 | 0.919 | 0.9 | ok |
| SeqOneByOne:KK21 | 200 | power20 | `~.` | gradient | 0.236 | 0.93 | 0.9 | ok |
| SeqOneByOne:KK21 | 50 | power50 | `~.` | gradient | 0.479 | 0.941 | 0.9 | ok |
| SeqOneByOne:KK21 | 200 | power50 | `~.` | gradient | 0.494 | 0.932 | 0.9 | ok |
| SeqOneByOne:KK21 | 50 | power80 | `~.` | gradient | 0.711 | 0.958 | 0.9 | ok |
| SeqOneByOne:KK21 | 200 | power80 | `~.` | gradient | 0.79 | 0.924 | 0.9 | ok |
| SeqOneByOne:KK21 | 50 | power20 | `~.` | lik_ratio | 0.0788 | 0.931 | 0.9 | ok |
| SeqOneByOne:KK21 | 200 | power20 | `~.` | lik_ratio | 0.18 | 0.96 | 0.9 | ok |
| SeqOneByOne:KK21 | 50 | power50 | `~.` | lik_ratio | 0.268 | 0.948 | 0.9 | ok |
| SeqOneByOne:KK21 | 200 | power50 | `~.` | lik_ratio | 0.42 | 0.956 | 0.9 | ok |
| SeqOneByOne:KK21 | 50 | power80 | `~.` | lik_ratio | 0.445 | 0.958 | 0.9 | ok |
| SeqOneByOne:KK21 | 200 | power80 | `~.` | lik_ratio | 0.722 | 0.942 | 0.9 | ok |
| SeqOneByOne:KK21 | 50 | power20 | `~.` | rand | 0.114 |  | 0.95 | ok |
| SeqOneByOne:KK21 | 200 | power20 | `~.` | rand | 0.202 |  | 0.95 | ok |
| SeqOneByOne:KK21 | 50 | power50 | `~.` | rand | 0.29 |  | 0.95 | ok |
| SeqOneByOne:KK21 | 200 | power50 | `~.` | rand | 0.454 |  | 0.95 | ok |
| SeqOneByOne:KK21 | 50 | power80 | `~.` | rand | 0.528 |  | 0.95 | ok |
| SeqOneByOne:KK21 | 200 | power80 | `~.` | rand | 0.758 |  | 0.95 | ok |
| SeqOneByOne:KK21 | 50 | power20 | `~.` | score | 0.0788 | 0.943 | 0.9 | ok |
| SeqOneByOne:KK21 | 200 | power20 | `~.` | score | 0.188 | 0.958 | 0.9 | ok |
| SeqOneByOne:KK21 | 50 | power50 | `~.` | score | 0.258 | 0.958 | 0.9 | ok |
| SeqOneByOne:KK21 | 200 | power50 | `~.` | score | 0.444 | 0.952 | 0.9 | ok |
| SeqOneByOne:KK21 | 50 | power80 | `~.` | score | 0.426 | 0.96 | 0.9 | ok |
| SeqOneByOne:KK21 | 200 | power80 | `~.` | score | 0.732 | 0.942 | 0.9 | ok |
| SeqOneByOne:KK21 | 50 | power20 | `~.` | wald | 0.0763 | 0.962 | 0.9 | ok |
| SeqOneByOne:KK21 | 200 | power20 | `~.` | wald | 0.184 | 0.956 | 0.9 | ok |
| SeqOneByOne:KK21 | 50 | power50 | `~.` | wald | 0.205 | 0.954 | 0.9 | ok |
| SeqOneByOne:KK21 | 200 | power50 | `~.` | wald | 0.43 | 0.948 | 0.9 | ok |
| SeqOneByOne:KK21 | 50 | power80 | `~.` | wald | 0.391 | 0.974 | 0.9 | ok |
| SeqOneByOne:KK21 | 200 | power80 | `~.` | wald | 0.71 | 0.952 | 0.9 | ok |
| SeqOneByOne:KK21stepwise | 50 | power20 | `~.` | gradient | 0.216 | 0.913 | 0.9 | ok |
| SeqOneByOne:KK21stepwise | 200 | power20 | `~.` | gradient | 0.21 | 0.94 | 0.9 | ok |
| SeqOneByOne:KK21stepwise | 50 | power50 | `~.` | gradient | 0.478 | 0.918 | 0.9 | ok |
| SeqOneByOne:KK21stepwise | 200 | power50 | `~.` | gradient | 0.496 | 0.93 | 0.9 | ok |
| SeqOneByOne:KK21stepwise | 50 | power80 | `~.` | gradient | 0.708 | 0.958 | 0.9 | ok |
| SeqOneByOne:KK21stepwise | 200 | power80 | `~.` | gradient | 0.772 | 0.93 | 0.9 | ok |
| SeqOneByOne:KK21stepwise | 50 | power20 | `~.` | lik_ratio | 0.099 | 0.941 | 0.9 | ok |
| SeqOneByOne:KK21stepwise | 200 | power20 | `~.` | lik_ratio | 0.174 | 0.954 | 0.9 | ok |
| SeqOneByOne:KK21stepwise | 50 | power50 | `~.` | lik_ratio | 0.272 | 0.949 | 0.9 | ok |
| SeqOneByOne:KK21stepwise | 200 | power50 | `~.` | lik_ratio | 0.414 | 0.954 | 0.9 | ok |
| SeqOneByOne:KK21stepwise | 50 | power80 | `~.` | lik_ratio | 0.441 | 0.96 | 0.9 | ok |
| SeqOneByOne:KK21stepwise | 200 | power80 | `~.` | lik_ratio | 0.699 | 0.942 | 0.9 | ok |
| SeqOneByOne:KK21stepwise | 50 | power20 | `~.` | rand | 0.112 |  | 0.95 | ok |
| SeqOneByOne:KK21stepwise | 200 | power20 | `~.` | rand | 0.18 |  | 0.95 | ok |
| SeqOneByOne:KK21stepwise | 50 | power50 | `~.` | rand | 0.274 |  | 0.95 | ok |
| SeqOneByOne:KK21stepwise | 200 | power50 | `~.` | rand | 0.444 |  | 0.95 | ok |
| SeqOneByOne:KK21stepwise | 50 | power80 | `~.` | rand | 0.528 |  | 0.95 | ok |
| SeqOneByOne:KK21stepwise | 200 | power80 | `~.` | rand | 0.716 |  | 0.95 | ok |
| SeqOneByOne:KK21stepwise | 50 | power20 | `~.` | score | 0.099 | 0.943 | 0.9 | ok |
| SeqOneByOne:KK21stepwise | 200 | power20 | `~.` | score | 0.176 | 0.958 | 0.9 | ok |
| SeqOneByOne:KK21stepwise | 50 | power50 | `~.` | score | 0.248 | 0.953 | 0.9 | ok |
| SeqOneByOne:KK21stepwise | 200 | power50 | `~.` | score | 0.416 | 0.954 | 0.9 | ok |
| SeqOneByOne:KK21stepwise | 50 | power80 | `~.` | score | 0.445 | 0.967 | 0.9 | ok |
| SeqOneByOne:KK21stepwise | 200 | power80 | `~.` | score | 0.709 | 0.946 | 0.9 | ok |
| SeqOneByOne:KK21stepwise | 50 | power20 | `~.` | wald | 0.0882 | 0.968 | 0.9 | ok |
| SeqOneByOne:KK21stepwise | 200 | power20 | `~.` | wald | 0.166 | 0.956 | 0.9 | ok |
| SeqOneByOne:KK21stepwise | 50 | power50 | `~.` | wald | 0.194 | 0.968 | 0.9 | ok |
| SeqOneByOne:KK21stepwise | 200 | power50 | `~.` | wald | 0.418 | 0.952 | 0.9 | ok |
| SeqOneByOne:KK21stepwise | 50 | power80 | `~.` | wald | 0.346 | 0.97 | 0.9 | ok |
| SeqOneByOne:KK21stepwise | 200 | power80 | `~.` | wald | 0.686 | 0.956 | 0.9 | ok |
| SeqOneByOne:PocockSimon | 50 | power20 | `~.` | gradient | 0.276 | 0.908 | 0.9 | ok |
| SeqOneByOne:PocockSimon | 200 | power20 | `~.` | gradient | 0.236 | 0.926 | 0.9 | ok |
| SeqOneByOne:PocockSimon | 50 | power50 | `~.` | gradient | 0.522 | 0.925 | 0.9 | ok |
| SeqOneByOne:PocockSimon | 200 | power50 | `~.` | gradient | 0.492 | 0.926 | 0.9 | ok |
| SeqOneByOne:PocockSimon | 50 | power80 | `~.` | gradient | 0.718 | 0.958 | 0.9 | ok |
| SeqOneByOne:PocockSimon | 200 | power80 | `~.` | gradient | 0.782 | 0.922 | 0.9 | ok |
| SeqOneByOne:PocockSimon | 50 | power20 | `~.` | lik_ratio | 0.103 | 0.943 | 0.9 | ok |
| SeqOneByOne:PocockSimon | 200 | power20 | `~.` | lik_ratio | 0.182 | 0.944 | 0.9 | ok |
| SeqOneByOne:PocockSimon | 50 | power50 | `~.` | lik_ratio | 0.286 | 0.956 | 0.9 | ok |
| SeqOneByOne:PocockSimon | 200 | power50 | `~.` | lik_ratio | 0.436 | 0.942 | 0.9 | ok |
| SeqOneByOne:PocockSimon | 50 | power80 | `~.` | lik_ratio | 0.464 | 0.953 | 0.9 | ok |
| SeqOneByOne:PocockSimon | 200 | power80 | `~.` | lik_ratio | 0.712 | 0.938 | 0.9 | ok |
| SeqOneByOne:PocockSimon | 50 | power20 | `~.` | rand | 0.148 |  | 0.95 | ok |
| SeqOneByOne:PocockSimon | 200 | power20 | `~.` | rand | 0.198 |  | 0.95 | ok |
| SeqOneByOne:PocockSimon | 50 | power50 | `~.` | rand | 0.358 |  | 0.95 | ok |
| SeqOneByOne:PocockSimon | 200 | power50 | `~.` | rand | 0.436 |  | 0.95 | ok |
| SeqOneByOne:PocockSimon | 50 | power80 | `~.` | rand | 0.55 |  | 0.95 | ok |
| SeqOneByOne:PocockSimon | 200 | power80 | `~.` | rand | 0.738 |  | 0.95 | ok |
| SeqOneByOne:PocockSimon | 50 | power20 | `~.` | score | 0.107 | 0.951 | 0.9 | ok |
| SeqOneByOne:PocockSimon | 200 | power20 | `~.` | score | 0.184 | 0.942 | 0.9 | ok |
| SeqOneByOne:PocockSimon | 50 | power50 | `~.` | score | 0.258 | 0.958 | 0.9 | ok |
| SeqOneByOne:PocockSimon | 200 | power50 | `~.` | score | 0.442 | 0.946 | 0.9 | ok |
| SeqOneByOne:PocockSimon | 50 | power80 | `~.` | score | 0.456 | 0.958 | 0.9 | ok |
| SeqOneByOne:PocockSimon | 200 | power80 | `~.` | score | 0.72 | 0.946 | 0.9 | ok |
| SeqOneByOne:PocockSimon | 50 | power20 | `~.` | wald | 0.116 | 0.954 | 0.9 | ok |
| SeqOneByOne:PocockSimon | 200 | power20 | `~.` | wald | 0.19 | 0.944 | 0.9 | ok |
| SeqOneByOne:PocockSimon | 50 | power50 | `~.` | wald | 0.269 | 0.954 | 0.9 | ok |
| SeqOneByOne:PocockSimon | 200 | power50 | `~.` | wald | 0.44 | 0.944 | 0.9 | ok |
| SeqOneByOne:PocockSimon | 50 | power80 | `~.` | wald | 0.402 | 0.963 | 0.9 | ok |
| SeqOneByOne:PocockSimon | 200 | power80 | `~.` | wald | 0.724 | 0.952 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize | 50 | power20 | `~.` | gradient | 0.289 | 0.896 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize | 200 | power20 | `~.` | gradient | 0.25 | 0.938 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize | 50 | power50 | `~.` | gradient | 0.563 | 0.897 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize | 200 | power50 | `~.` | gradient | 0.518 | 0.928 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize | 50 | power80 | `~.` | gradient | 0.774 | 0.961 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize | 200 | power80 | `~.` | gradient | 0.81 | 0.92 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize | 50 | power20 | `~.` | lik_ratio | 0.138 | 0.927 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize | 200 | power20 | `~.` | lik_ratio | 0.182 | 0.944 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize | 50 | power50 | `~.` | lik_ratio | 0.267 | 0.943 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize | 200 | power50 | `~.` | lik_ratio | 0.436 | 0.952 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize | 50 | power80 | `~.` | lik_ratio | 0.481 | 0.975 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize | 200 | power80 | `~.` | lik_ratio | 0.742 | 0.934 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize | 50 | power20 | `~.` | rand | 0.14 |  | 0.95 | ok |
| SeqOneByOne:RandomBlockSize | 200 | power20 | `~.` | rand | 0.202 |  | 0.95 | ok |
| SeqOneByOne:RandomBlockSize | 50 | power50 | `~.` | rand | 0.338 |  | 0.95 | ok |
| SeqOneByOne:RandomBlockSize | 200 | power50 | `~.` | rand | 0.476 |  | 0.95 | ok |
| SeqOneByOne:RandomBlockSize | 50 | power80 | `~.` | rand | 0.584 |  | 0.95 | ok |
| SeqOneByOne:RandomBlockSize | 200 | power80 | `~.` | rand | 0.766 |  | 0.95 | ok |
| SeqOneByOne:RandomBlockSize | 50 | power20 | `~.` | score | 0.121 | 0.939 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize | 200 | power20 | `~.` | score | 0.18 | 0.944 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize | 50 | power50 | `~.` | score | 0.273 | 0.952 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize | 200 | power50 | `~.` | score | 0.446 | 0.944 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize | 50 | power80 | `~.` | score | 0.495 | 0.977 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize | 200 | power80 | `~.` | score | 0.744 | 0.942 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize | 50 | power20 | `~.` | wald | 0.154 | 0.964 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize | 200 | power20 | `~.` | wald | 0.188 | 0.944 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize | 50 | power50 | `~.` | wald | 0.329 | 0.962 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize | 200 | power50 | `~.` | wald | 0.442 | 0.95 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize | 50 | power80 | `~.` | wald | 0.469 | 0.96 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize | 200 | power80 | `~.` | wald | 0.744 | 0.948 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | power20 | `~.` | gradient | 0.195 | 0.921 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | power20 | `~.` | gradient | 0.158 | 0.936 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | power50 | `~.` | gradient | 0.376 | 0.932 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | power50 | `~.` | gradient | 0.372 | 0.934 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | power80 | `~.` | gradient | 0.551 | 0.967 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | power80 | `~.` | gradient | 0.624 | 0.92 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | power20 | `~.` | lik_ratio | 0.109 | 0.937 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | power20 | `~.` | lik_ratio | 0.13 | 0.952 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | power50 | `~.` | lik_ratio | 0.187 | 0.928 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | power50 | `~.` | lik_ratio | 0.312 | 0.96 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | power80 | `~.` | lik_ratio | 0.291 | 0.934 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | power80 | `~.` | lik_ratio | 0.552 | 0.952 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | power20 | `~.` | rand | 0.086 |  | 0.95 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | power20 | `~.` | rand | 0.142 |  | 0.95 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | power50 | `~.` | rand | 0.188 |  | 0.95 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | power50 | `~.` | rand | 0.322 |  | 0.95 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | power80 | `~.` | rand | 0.324 |  | 0.95 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | power80 | `~.` | rand | 0.56 |  | 0.95 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | power20 | `~.` | score | 0.0719 | 0.943 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | power20 | `~.` | score | 0.126 | 0.952 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | power50 | `~.` | score | 0.155 | 0.935 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | power50 | `~.` | score | 0.312 | 0.96 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | power80 | `~.` | score | 0.262 | 0.94 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | power80 | `~.` | score | 0.55 | 0.942 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | power20 | `~.` | wald | 0.0738 | 0.949 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | power20 | `~.` | wald | 0.116 | 0.952 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | power50 | `~.` | wald | 0.128 | 0.946 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | power50 | `~.` | wald | 0.316 | 0.958 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | power80 | `~.` | wald | 0.223 | 0.941 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | power80 | `~.` | wald | 0.526 | 0.95 | 0.9 | ok |
| SeqOneByOne:SPBR | 50 | power20 | `~.` | gradient | 0.253 | 0.907 | 0.9 | ok |
| SeqOneByOne:SPBR | 200 | power20 | `~.` | gradient | 0.22 | 0.948 | 0.9 | ok |
| SeqOneByOne:SPBR | 50 | power50 | `~.` | gradient | 0.476 | 0.935 | 0.9 | ok |
| SeqOneByOne:SPBR | 200 | power50 | `~.` | gradient | 0.51 | 0.948 | 0.9 | ok |
| SeqOneByOne:SPBR | 50 | power80 | `~.` | gradient | 0.722 | 0.945 | 0.9 | ok |
| SeqOneByOne:SPBR | 200 | power80 | `~.` | gradient | 0.78 | 0.936 | 0.9 | ok |
| SeqOneByOne:SPBR | 50 | power20 | `~.` | lik_ratio | 0.113 | 0.942 | 0.9 | ok |
| SeqOneByOne:SPBR | 200 | power20 | `~.` | lik_ratio | 0.166 | 0.968 | 0.9 | ok |
| SeqOneByOne:SPBR | 50 | power50 | `~.` | lik_ratio | 0.252 | 0.961 | 0.9 | ok |
| SeqOneByOne:SPBR | 200 | power50 | `~.` | lik_ratio | 0.456 | 0.962 | 0.9 | ok |
| SeqOneByOne:SPBR | 50 | power80 | `~.` | lik_ratio | 0.432 | 0.95 | 0.9 | ok |
| SeqOneByOne:SPBR | 200 | power80 | `~.` | lik_ratio | 0.698 | 0.95 | 0.9 | ok |
| SeqOneByOne:SPBR | 50 | power20 | `~.` | rand | 0.124 |  | 0.95 | ok |
| SeqOneByOne:SPBR | 200 | power20 | `~.` | rand | 0.172 |  | 0.95 | ok |
| SeqOneByOne:SPBR | 50 | power50 | `~.` | rand | 0.314 |  | 0.95 | ok |
| SeqOneByOne:SPBR | 200 | power50 | `~.` | rand | 0.452 |  | 0.95 | ok |
| SeqOneByOne:SPBR | 50 | power80 | `~.` | rand | 0.544 |  | 0.95 | ok |
| SeqOneByOne:SPBR | 200 | power80 | `~.` | rand | 0.714 |  | 0.95 | ok |
| SeqOneByOne:SPBR | 50 | power20 | `~.` | score | 0.101 | 0.944 | 0.9 | ok |
| SeqOneByOne:SPBR | 200 | power20 | `~.` | score | 0.166 | 0.964 | 0.9 | ok |
| SeqOneByOne:SPBR | 50 | power50 | `~.` | score | 0.243 | 0.965 | 0.9 | ok |
| SeqOneByOne:SPBR | 200 | power50 | `~.` | score | 0.452 | 0.964 | 0.9 | ok |
| SeqOneByOne:SPBR | 50 | power80 | `~.` | score | 0.434 | 0.959 | 0.9 | ok |
| SeqOneByOne:SPBR | 200 | power80 | `~.` | score | 0.716 | 0.948 | 0.9 | ok |
| SeqOneByOne:SPBR | 50 | power20 | `~.` | wald | 0.106 | 0.962 | 0.9 | ok |
| SeqOneByOne:SPBR | 200 | power20 | `~.` | wald | 0.168 | 0.962 | 0.9 | ok |
| SeqOneByOne:SPBR | 50 | power50 | `~.` | wald | 0.254 | 0.96 | 0.9 | ok |
| SeqOneByOne:SPBR | 200 | power50 | `~.` | wald | 0.45 | 0.958 | 0.9 | ok |
| SeqOneByOne:SPBR | 50 | power80 | `~.` | wald | 0.405 | 0.939 | 0.9 | ok |
| SeqOneByOne:SPBR | 200 | power80 | `~.` | wald | 0.716 | 0.95 | 0.9 | ok |
| SeqOneByOne:SPBR@0.2 | 50 | power20 | `~.` | gradient | 0.207 | 0.947 | 0.9 | ok |
| SeqOneByOne:SPBR@0.2 | 200 | power20 | `~.` | gradient | 0.188 | 0.92 | 0.9 | ok |
| SeqOneByOne:SPBR@0.2 | 50 | power50 | `~.` | gradient | 0.343 | 0.96 | 0.9 | ok |
| SeqOneByOne:SPBR@0.2 | 200 | power50 | `~.` | gradient | 0.36 | 0.922 | 0.9 | ok |
| SeqOneByOne:SPBR@0.2 | 50 | power80 | `~.` | gradient | 0.562 | 0.971 | 0.9 | ok |
| SeqOneByOne:SPBR@0.2 | 200 | power80 | `~.` | gradient | 0.622 | 0.914 | 0.9 | ok |
| SeqOneByOne:SPBR@0.2 | 50 | power20 | `~.` | lik_ratio | 0.0798 | 0.947 | 0.9 | ok |
| SeqOneByOne:SPBR@0.2 | 200 | power20 | `~.` | lik_ratio | 0.152 | 0.938 | 0.9 | ok |
| SeqOneByOne:SPBR@0.2 | 50 | power50 | `~.` | lik_ratio | 0.159 | 0.955 | 0.9 | ok |
| SeqOneByOne:SPBR@0.2 | 200 | power50 | `~.` | lik_ratio | 0.318 | 0.944 | 0.9 | ok |
| SeqOneByOne:SPBR@0.2 | 50 | power80 | `~.` | lik_ratio | 0.291 | 0.945 | 0.9 | ok |
| SeqOneByOne:SPBR@0.2 | 200 | power80 | `~.` | lik_ratio | 0.554 | 0.938 | 0.9 | ok |
| SeqOneByOne:SPBR@0.2 | 50 | power20 | `~.` | rand | 0.08 |  | 0.95 | ok |
| SeqOneByOne:SPBR@0.2 | 200 | power20 | `~.` | rand | 0.15 |  | 0.95 | ok |
| SeqOneByOne:SPBR@0.2 | 50 | power50 | `~.` | rand | 0.176 |  | 0.95 | ok |
| SeqOneByOne:SPBR@0.2 | 200 | power50 | `~.` | rand | 0.32 |  | 0.95 | ok |
| SeqOneByOne:SPBR@0.2 | 50 | power80 | `~.` | rand | 0.324 |  | 0.95 | ok |
| SeqOneByOne:SPBR@0.2 | 200 | power80 | `~.` | rand | 0.532 |  | 0.95 | ok |
| SeqOneByOne:SPBR@0.2 | 50 | power20 | `~.` | score | 0.0573 | 0.949 | 0.9 | ok |
| SeqOneByOne:SPBR@0.2 | 200 | power20 | `~.` | score | 0.152 | 0.938 | 0.9 | ok |
| SeqOneByOne:SPBR@0.2 | 50 | power50 | `~.` | score | 0.131 | 0.958 | 0.9 | ok |
| SeqOneByOne:SPBR@0.2 | 200 | power50 | `~.` | score | 0.314 | 0.946 | 0.9 | ok |
| SeqOneByOne:SPBR@0.2 | 50 | power80 | `~.` | score | 0.249 | 0.95 | 0.9 | ok |
| SeqOneByOne:SPBR@0.2 | 200 | power80 | `~.` | score | 0.54 | 0.946 | 0.9 | ok |
| SeqOneByOne:SPBR@0.2 | 50 | power20 | `~.` | wald | 0.0752 | 0.941 | 0.9 | ok |
| SeqOneByOne:SPBR@0.2 | 200 | power20 | `~.` | wald | 0.132 | 0.94 | 0.9 | ok |
| SeqOneByOne:SPBR@0.2 | 50 | power50 | `~.` | wald | 0.145 | 0.954 | 0.9 | ok |
| SeqOneByOne:SPBR@0.2 | 200 | power50 | `~.` | wald | 0.302 | 0.932 | 0.9 | ok |
| SeqOneByOne:SPBR@0.2 | 50 | power80 | `~.` | wald | 0.235 | 0.961 | 0.9 | ok |
| SeqOneByOne:SPBR@0.2 | 200 | power80 | `~.` | wald | 0.53 | 0.942 | 0.9 | ok |
| SeqOneByOne:Urn | 50 | power20 | `~.` | gradient | 0.28 | 0.893 | 0.9 | ok |
| SeqOneByOne:Urn | 200 | power20 | `~.` | gradient | 0.182 | 0.936 | 0.9 | ok |
| SeqOneByOne:Urn | 50 | power50 | `~.` | gradient | 0.468 | 0.907 | 0.9 | ok |
| SeqOneByOne:Urn | 200 | power50 | `~.` | gradient | 0.468 | 0.956 | 0.9 | ok |
| SeqOneByOne:Urn | 50 | power80 | `~.` | gradient | 0.722 | 0.946 | 0.9 | ok |
| SeqOneByOne:Urn | 200 | power80 | `~.` | gradient | 0.76 | 0.938 | 0.9 | ok |
| SeqOneByOne:Urn | 50 | power20 | `~.` | lik_ratio | 0.131 | 0.922 | 0.9 | ok |
| SeqOneByOne:Urn | 200 | power20 | `~.` | lik_ratio | 0.136 | 0.966 | 0.9 | ok |
| SeqOneByOne:Urn | 50 | power50 | `~.` | lik_ratio | 0.25 | 0.945 | 0.9 | ok |
| SeqOneByOne:Urn | 200 | power50 | `~.` | lik_ratio | 0.396 | 0.966 | 0.9 | ok |
| SeqOneByOne:Urn | 50 | power80 | `~.` | lik_ratio | 0.438 | 0.974 | 0.9 | ok |
| SeqOneByOne:Urn | 200 | power80 | `~.` | lik_ratio | 0.682 | 0.948 | 0.9 | ok |
| SeqOneByOne:Urn | 50 | power20 | `~.` | rand | 0.138 |  | 0.95 | ok |
| SeqOneByOne:Urn | 200 | power20 | `~.` | rand | 0.148 |  | 0.95 | ok |
| SeqOneByOne:Urn | 50 | power50 | `~.` | rand | 0.312 |  | 0.95 | ok |
| SeqOneByOne:Urn | 200 | power50 | `~.` | rand | 0.426 |  | 0.95 | ok |
| SeqOneByOne:Urn | 50 | power80 | `~.` | rand | 0.546 |  | 0.95 | ok |
| SeqOneByOne:Urn | 200 | power80 | `~.` | rand | 0.712 |  | 0.95 | ok |
| SeqOneByOne:Urn | 50 | power20 | `~.` | score | 0.127 | 0.936 | 0.9 | ok |
| SeqOneByOne:Urn | 200 | power20 | `~.` | score | 0.138 | 0.964 | 0.9 | ok |
| SeqOneByOne:Urn | 50 | power50 | `~.` | score | 0.258 | 0.949 | 0.9 | ok |
| SeqOneByOne:Urn | 200 | power50 | `~.` | score | 0.396 | 0.962 | 0.9 | ok |
| SeqOneByOne:Urn | 50 | power80 | `~.` | score | 0.442 | 0.977 | 0.9 | ok |
| SeqOneByOne:Urn | 200 | power80 | `~.` | score | 0.696 | 0.952 | 0.9 | ok |
| SeqOneByOne:Urn | 50 | power20 | `~.` | wald | 0.136 | 0.946 | 0.9 | ok |
| SeqOneByOne:Urn | 200 | power20 | `~.` | wald | 0.136 | 0.962 | 0.9 | ok |
| SeqOneByOne:Urn | 50 | power50 | `~.` | wald | 0.287 | 0.942 | 0.9 | ok |
| SeqOneByOne:Urn | 200 | power50 | `~.` | wald | 0.402 | 0.964 | 0.9 | ok |
| SeqOneByOne:Urn | 50 | power80 | `~.` | wald | 0.451 | 0.957 | 0.9 | ok |
| SeqOneByOne:Urn | 200 | power80 | `~.` | wald | 0.674 | 0.956 | 0.9 | ok |

Fit warnings: 371 cell(s) where a model-changing warning occurs in more than the summary's share of rows (see [Fit warnings](warnings.md)).

| design | n | effect | formula | procedure | model-changing (rows / replicates) |
|---|---|---|---|---|---|
| Fixed:Bernoulli | 50 | power50 | `~.` | gradient | covariate_dropped (38/500) |
| Fixed:Bernoulli | 50 | power80 | `~.` | gradient | covariate_dropped (47/500) |
| Fixed:Bernoulli | 50 | power50 | `~.` | lik_ratio | covariate_dropped (38/500) |
| Fixed:Bernoulli | 50 | power80 | `~.` | lik_ratio | covariate_dropped (47/500) |
| Fixed:Bernoulli | 50 | power50 | `~.` | rand | covariate_dropped (38/500) |
| Fixed:Bernoulli | 50 | power80 | `~.` | rand | covariate_dropped (47/500) |
| Fixed:Bernoulli | 50 | power50 | `~.` | score | covariate_dropped (38/500) |
| Fixed:Bernoulli | 50 | power80 | `~.` | score | covariate_dropped (47/500) |
| Fixed:Bernoulli | 50 | power50 | `~.` | wald | covariate_dropped (38/500) |
| Fixed:Bernoulli | 50 | power80 | `~.` | wald | covariate_dropped (47/500) |
| Fixed:Bernoulli@0.2 | 50 | power50 | `~.` | gradient | covariate_dropped (42/500) |
| Fixed:Bernoulli@0.2 | 50 | power80 | `~.` | gradient | covariate_dropped (43/500) |
| Fixed:Bernoulli@0.2 | 50 | power50 | `~.` | lik_ratio | covariate_dropped (42/500) |
| Fixed:Bernoulli@0.2 | 50 | power80 | `~.` | lik_ratio | covariate_dropped (43/500) |
| Fixed:Bernoulli@0.2 | 50 | power50 | `~.` | rand | covariate_dropped (42/500) |
| Fixed:Bernoulli@0.2 | 50 | power80 | `~.` | rand | covariate_dropped (43/500) |
| Fixed:Bernoulli@0.2 | 50 | power50 | `~.` | score | covariate_dropped (42/500) |
| Fixed:Bernoulli@0.2 | 50 | power80 | `~.` | score | covariate_dropped (43/500) |
| Fixed:Bernoulli@0.2 | 50 | power50 | `~.` | wald | covariate_dropped (42/500) |
| Fixed:Bernoulli@0.2 | 50 | power80 | `~.` | wald | covariate_dropped (43/500) |
| Fixed:BinaryMatch | 50 | power50 | `~.` | gradient | covariate_dropped (36/500) |
| Fixed:BinaryMatch | 50 | power80 | `~.` | gradient | covariate_dropped (51/500) |
| Fixed:BinaryMatch | 50 | power50 | `~.` | lik_ratio | covariate_dropped (36/500) |
| Fixed:BinaryMatch | 50 | power80 | `~.` | lik_ratio | covariate_dropped (51/500) |
| Fixed:BinaryMatch | 50 | power50 | `~.` | rand | covariate_dropped (36/500) |
| Fixed:BinaryMatch | 50 | power80 | `~.` | rand | covariate_dropped (51/500) |
| Fixed:BinaryMatch | 50 | power50 | `~.` | score | covariate_dropped (36/500) |
| Fixed:BinaryMatch | 50 | power80 | `~.` | score | covariate_dropped (51/500) |
| Fixed:BinaryMatch | 50 | power50 | `~.` | wald | covariate_dropped (36/500) |
| Fixed:BinaryMatch | 50 | power80 | `~.` | wald | covariate_dropped (51/500) |
| Fixed:Blocking | 50 | power20 | `~.` | gradient | covariate_dropped (32/500) |
| Fixed:Blocking | 50 | power50 | `~.` | gradient | covariate_dropped (27/500) |
| Fixed:Blocking | 50 | power80 | `~.` | gradient | covariate_dropped (46/500) |
| Fixed:Blocking | 50 | power20 | `~.` | lik_ratio | covariate_dropped (32/500) |
| Fixed:Blocking | 50 | power50 | `~.` | lik_ratio | covariate_dropped (27/500) |
| Fixed:Blocking | 50 | power80 | `~.` | lik_ratio | covariate_dropped (46/500) |
| Fixed:Blocking | 50 | power20 | `~.` | rand | covariate_dropped (32/500) |
| Fixed:Blocking | 50 | power50 | `~.` | rand | covariate_dropped (27/500) |
| Fixed:Blocking | 50 | power80 | `~.` | rand | covariate_dropped (46/500) |
| Fixed:Blocking | 50 | power20 | `~.` | score | covariate_dropped (32/500) |
| Fixed:Blocking | 50 | power50 | `~.` | score | covariate_dropped (27/500) |
| Fixed:Blocking | 50 | power80 | `~.` | score | covariate_dropped (46/500) |
| Fixed:Blocking | 50 | power20 | `~.` | wald | covariate_dropped (32/500) |
| Fixed:Blocking | 50 | power50 | `~.` | wald | covariate_dropped (27/500) |
| Fixed:Blocking | 50 | power80 | `~.` | wald | covariate_dropped (46/500) |
| Fixed:Blocking@0.2 | 50 | power50 | `~.` | gradient | covariate_dropped (39/500) |
| Fixed:Blocking@0.2 | 50 | power80 | `~.` | gradient | covariate_dropped (49/500) |
| Fixed:Blocking@0.2 | 50 | power50 | `~.` | lik_ratio | covariate_dropped (39/500) |
| Fixed:Blocking@0.2 | 50 | power80 | `~.` | lik_ratio | covariate_dropped (49/500) |
| Fixed:Blocking@0.2 | 50 | power50 | `~.` | rand | covariate_dropped (39/500) |
| Fixed:Blocking@0.2 | 50 | power80 | `~.` | rand | covariate_dropped (49/500) |
| Fixed:Blocking@0.2 | 50 | power50 | `~.` | score | covariate_dropped (39/500) |
| Fixed:Blocking@0.2 | 50 | power80 | `~.` | score | covariate_dropped (49/500) |
| Fixed:Blocking@0.2 | 50 | power50 | `~.` | wald | covariate_dropped (39/500) |
| Fixed:Blocking@0.2 | 50 | power80 | `~.` | wald | covariate_dropped (49/500) |
| Fixed:Greedy | 50 | power50 | `~.` | gradient | covariate_dropped (40/500) |
| Fixed:Greedy | 50 | power80 | `~.` | gradient | covariate_dropped (43/500) |
| Fixed:Greedy | 50 | power50 | `~.` | lik_ratio | covariate_dropped (40/500) |
| Fixed:Greedy | 50 | power80 | `~.` | lik_ratio | covariate_dropped (43/500) |
| Fixed:Greedy | 50 | power50 | `~.` | rand | covariate_dropped (40/500) |
| Fixed:Greedy | 50 | power80 | `~.` | rand | covariate_dropped (43/500) |
| Fixed:Greedy | 50 | power50 | `~.` | score | covariate_dropped (40/500) |
| Fixed:Greedy | 50 | power80 | `~.` | score | covariate_dropped (43/500) |
| Fixed:Greedy | 50 | power50 | `~.` | wald | covariate_dropped (40/500) |
| Fixed:Greedy | 50 | power80 | `~.` | wald | covariate_dropped (43/500) |
| Fixed:Greedy@0.2 | 50 | power80 | `~.` | gradient | covariate_dropped (36/500) |
| Fixed:Greedy@0.2 | 50 | power80 | `~.` | lik_ratio | covariate_dropped (36/500) |
| Fixed:Greedy@0.2 | 50 | power80 | `~.` | rand | covariate_dropped (36/500) |
| Fixed:Greedy@0.2 | 50 | power80 | `~.` | score | covariate_dropped (36/500) |
| Fixed:Greedy@0.2 | 50 | power80 | `~.` | wald | covariate_dropped (36/500) |
| Fixed:GreedyDOptimal | 50 | power50 | `~.` | gradient | covariate_dropped (40/500) |
| Fixed:GreedyDOptimal | 50 | power80 | `~.` | gradient | covariate_dropped (43/500) |
| Fixed:GreedyDOptimal | 50 | power50 | `~.` | lik_ratio | covariate_dropped (40/500) |
| Fixed:GreedyDOptimal | 50 | power80 | `~.` | lik_ratio | covariate_dropped (43/500) |
| Fixed:GreedyDOptimal | 50 | power50 | `~.` | rand | covariate_dropped (40/500) |
| Fixed:GreedyDOptimal | 50 | power80 | `~.` | rand | covariate_dropped (43/500) |
| Fixed:GreedyDOptimal | 50 | power50 | `~.` | score | covariate_dropped (40/500) |
| Fixed:GreedyDOptimal | 50 | power80 | `~.` | score | covariate_dropped (43/500) |
| Fixed:GreedyDOptimal | 50 | power50 | `~.` | wald | covariate_dropped (40/500) |
| Fixed:GreedyDOptimal | 50 | power80 | `~.` | wald | covariate_dropped (43/500) |
| Fixed:GreedyDOptimal@0.2 | 50 | power80 | `~.` | gradient | covariate_dropped (36/500) |
| Fixed:GreedyDOptimal@0.2 | 50 | power80 | `~.` | lik_ratio | covariate_dropped (36/500) |
| Fixed:GreedyDOptimal@0.2 | 50 | power80 | `~.` | rand | covariate_dropped (36/500) |
| Fixed:GreedyDOptimal@0.2 | 50 | power80 | `~.` | score | covariate_dropped (36/500) |
| Fixed:GreedyDOptimal@0.2 | 50 | power80 | `~.` | wald | covariate_dropped (36/500) |
| Fixed:iBCRD | 50 | power50 | `~.` | gradient | covariate_dropped (28/500) |
| Fixed:iBCRD | 50 | power80 | `~.` | gradient | covariate_dropped (49/500) |
| Fixed:iBCRD | 50 | power50 | `~.` | lik_ratio | covariate_dropped (28/500) |
| Fixed:iBCRD | 50 | power80 | `~.` | lik_ratio | covariate_dropped (49/500) |
| Fixed:iBCRD | 50 | power50 | `~.` | rand | covariate_dropped (28/500) |
| Fixed:iBCRD | 50 | power80 | `~.` | rand | covariate_dropped (49/500) |
| Fixed:iBCRD | 50 | power50 | `~.` | score | covariate_dropped (28/500) |
| Fixed:iBCRD | 50 | power80 | `~.` | score | covariate_dropped (49/500) |
| Fixed:iBCRD | 50 | power50 | `~.` | wald | covariate_dropped (28/500) |
| Fixed:iBCRD | 50 | power80 | `~.` | wald | covariate_dropped (49/500) |
| Fixed:iBCRD@0.2 | 50 | null | `~.` | gradient | covariate_dropped (55/1000) |
| Fixed:iBCRD@0.2 | 50 | power20 | `~.` | gradient | covariate_dropped (30/500) |
| Fixed:iBCRD@0.2 | 50 | power50 | `~.` | gradient | covariate_dropped (37/500) |
| Fixed:iBCRD@0.2 | 50 | power80 | `~.` | gradient | covariate_dropped (47/500) |
| Fixed:iBCRD@0.2 | 50 | null | `~.` | lik_ratio | covariate_dropped (55/1000) |
| Fixed:iBCRD@0.2 | 50 | power20 | `~.` | lik_ratio | covariate_dropped (30/500) |
| Fixed:iBCRD@0.2 | 50 | power50 | `~.` | lik_ratio | covariate_dropped (37/500) |
| Fixed:iBCRD@0.2 | 50 | power80 | `~.` | lik_ratio | covariate_dropped (47/500) |
| Fixed:iBCRD@0.2 | 50 | null | `~.` | rand | covariate_dropped (55/1000) |
| Fixed:iBCRD@0.2 | 50 | power20 | `~.` | rand | covariate_dropped (30/500) |
| Fixed:iBCRD@0.2 | 50 | power50 | `~.` | rand | covariate_dropped (37/500) |
| Fixed:iBCRD@0.2 | 50 | power80 | `~.` | rand | covariate_dropped (47/500) |
| Fixed:iBCRD@0.2 | 50 | null | `~.` | score | covariate_dropped (55/1000) |
| Fixed:iBCRD@0.2 | 50 | power20 | `~.` | score | covariate_dropped (30/500) |
| Fixed:iBCRD@0.2 | 50 | power50 | `~.` | score | covariate_dropped (37/500) |
| Fixed:iBCRD@0.2 | 50 | power80 | `~.` | score | covariate_dropped (47/500) |
| Fixed:iBCRD@0.2 | 50 | null | `~.` | wald | covariate_dropped (55/1000) |
| Fixed:iBCRD@0.2 | 50 | power20 | `~.` | wald | covariate_dropped (30/500) |
| Fixed:iBCRD@0.2 | 50 | power50 | `~.` | wald | covariate_dropped (37/500) |
| Fixed:iBCRD@0.2 | 50 | power80 | `~.` | wald | covariate_dropped (47/500) |
| Fixed:MatchingGreedyPairSwitching | 50 | power50 | `~.` | gradient | covariate_dropped (31/500) |
| Fixed:MatchingGreedyPairSwitching | 50 | power80 | `~.` | gradient | covariate_dropped (40/500) |
| Fixed:MatchingGreedyPairSwitching | 50 | power50 | `~.` | lik_ratio | covariate_dropped (31/500) |
| Fixed:MatchingGreedyPairSwitching | 50 | power80 | `~.` | lik_ratio | covariate_dropped (40/500) |
| Fixed:MatchingGreedyPairSwitching | 50 | power50 | `~.` | rand | covariate_dropped (31/500) |
| Fixed:MatchingGreedyPairSwitching | 50 | power80 | `~.` | rand | covariate_dropped (40/500) |
| Fixed:MatchingGreedyPairSwitching | 50 | power50 | `~.` | score | covariate_dropped (31/500) |
| Fixed:MatchingGreedyPairSwitching | 50 | power80 | `~.` | score | covariate_dropped (40/500) |
| Fixed:MatchingGreedyPairSwitching | 50 | power50 | `~.` | wald | covariate_dropped (31/500) |
| Fixed:MatchingGreedyPairSwitching | 50 | power80 | `~.` | wald | covariate_dropped (40/500) |
| Fixed:Optimal | 50 | power80 | `~.` | gradient | covariate_dropped (33/500) |
| Fixed:Optimal | 50 | power80 | `~.` | lik_ratio | covariate_dropped (33/500) |
| Fixed:Optimal | 50 | power80 | `~.` | score | covariate_dropped (33/500) |
| Fixed:Optimal | 50 | power80 | `~.` | wald | covariate_dropped (33/500) |
| Fixed:Optimal@0.2 | 50 | power20 | `~.` | gradient | covariate_dropped (35/500) |
| Fixed:Optimal@0.2 | 50 | power50 | `~.` | gradient | covariate_dropped (36/500) |
| Fixed:Optimal@0.2 | 50 | power80 | `~.` | gradient | covariate_dropped (41/500) |
| Fixed:Optimal@0.2 | 50 | power20 | `~.` | lik_ratio | covariate_dropped (35/500) |
| Fixed:Optimal@0.2 | 50 | power50 | `~.` | lik_ratio | covariate_dropped (36/500) |
| Fixed:Optimal@0.2 | 50 | power80 | `~.` | lik_ratio | covariate_dropped (41/500) |
| Fixed:Optimal@0.2 | 50 | power20 | `~.` | score | covariate_dropped (35/500) |
| Fixed:Optimal@0.2 | 50 | power50 | `~.` | score | covariate_dropped (36/500) |
| Fixed:Optimal@0.2 | 50 | power80 | `~.` | score | covariate_dropped (41/500) |
| Fixed:Optimal@0.2 | 50 | power20 | `~.` | wald | covariate_dropped (35/500) |
| Fixed:Optimal@0.2 | 50 | power50 | `~.` | wald | covariate_dropped (36/500) |
| Fixed:Optimal@0.2 | 50 | power80 | `~.` | wald | covariate_dropped (41/500) |
| Fixed:OptimalBlocks | 50 | power20 | `~.` | gradient | covariate_dropped (31/500) |
| Fixed:OptimalBlocks | 50 | power50 | `~.` | gradient | covariate_dropped (30/500) |
| Fixed:OptimalBlocks | 50 | power80 | `~.` | gradient | covariate_dropped (48/500) |
| Fixed:OptimalBlocks | 50 | power20 | `~.` | lik_ratio | covariate_dropped (31/500) |
| Fixed:OptimalBlocks | 50 | power50 | `~.` | lik_ratio | covariate_dropped (30/500) |
| Fixed:OptimalBlocks | 50 | power80 | `~.` | lik_ratio | covariate_dropped (48/500) |
| Fixed:OptimalBlocks | 50 | power20 | `~.` | rand | covariate_dropped (31/500) |
| Fixed:OptimalBlocks | 50 | power50 | `~.` | rand | covariate_dropped (30/500) |
| Fixed:OptimalBlocks | 50 | power80 | `~.` | rand | covariate_dropped (48/500) |
| Fixed:OptimalBlocks | 50 | power20 | `~.` | score | covariate_dropped (31/500) |
| Fixed:OptimalBlocks | 50 | power50 | `~.` | score | covariate_dropped (30/500) |
| Fixed:OptimalBlocks | 50 | power80 | `~.` | score | covariate_dropped (48/500) |
| Fixed:OptimalBlocks | 50 | power20 | `~.` | wald | covariate_dropped (31/500) |
| Fixed:OptimalBlocks | 50 | power50 | `~.` | wald | covariate_dropped (30/500) |
| Fixed:OptimalBlocks | 50 | power80 | `~.` | wald | covariate_dropped (48/500) |
| Fixed:OptimalBlocks@0.2 | 50 | power20 | `~.` | gradient | covariate_dropped (27/500) |
| Fixed:OptimalBlocks@0.2 | 50 | power50 | `~.` | gradient | covariate_dropped (30/500) |
| Fixed:OptimalBlocks@0.2 | 50 | power80 | `~.` | gradient | covariate_dropped (45/500) |
| Fixed:OptimalBlocks@0.2 | 50 | power20 | `~.` | lik_ratio | covariate_dropped (27/500) |
| Fixed:OptimalBlocks@0.2 | 50 | power50 | `~.` | lik_ratio | covariate_dropped (30/500) |
| Fixed:OptimalBlocks@0.2 | 50 | power80 | `~.` | lik_ratio | covariate_dropped (45/500) |
| Fixed:OptimalBlocks@0.2 | 50 | power20 | `~.` | rand | covariate_dropped (27/500) |
| Fixed:OptimalBlocks@0.2 | 50 | power50 | `~.` | rand | covariate_dropped (30/500) |
| Fixed:OptimalBlocks@0.2 | 50 | power80 | `~.` | rand | covariate_dropped (45/500) |
| Fixed:OptimalBlocks@0.2 | 50 | power20 | `~.` | score | covariate_dropped (27/500) |
| Fixed:OptimalBlocks@0.2 | 50 | power50 | `~.` | score | covariate_dropped (30/500) |
| Fixed:OptimalBlocks@0.2 | 50 | power80 | `~.` | score | covariate_dropped (45/500) |
| Fixed:OptimalBlocks@0.2 | 50 | power20 | `~.` | wald | covariate_dropped (27/500) |
| Fixed:OptimalBlocks@0.2 | 50 | power50 | `~.` | wald | covariate_dropped (30/500) |
| Fixed:OptimalBlocks@0.2 | 50 | power80 | `~.` | wald | covariate_dropped (45/500) |
| Fixed:Rerandomization | 50 | power50 | `~.` | gradient | covariate_dropped (36/500) |
| Fixed:Rerandomization | 50 | power80 | `~.` | gradient | covariate_dropped (44/500) |
| Fixed:Rerandomization | 50 | power50 | `~.` | lik_ratio | covariate_dropped (36/500) |
| Fixed:Rerandomization | 50 | power80 | `~.` | lik_ratio | covariate_dropped (44/500) |
| Fixed:Rerandomization | 50 | power50 | `~.` | rand | covariate_dropped (36/500) |
| Fixed:Rerandomization | 50 | power80 | `~.` | rand | covariate_dropped (44/500) |
| Fixed:Rerandomization | 50 | power50 | `~.` | score | covariate_dropped (36/500) |
| Fixed:Rerandomization | 50 | power80 | `~.` | score | covariate_dropped (44/500) |
| Fixed:Rerandomization | 50 | power50 | `~.` | wald | covariate_dropped (36/500) |
| Fixed:Rerandomization | 50 | power80 | `~.` | wald | covariate_dropped (44/500) |
| Fixed:Rerandomization@0.2 | 50 | power80 | `~.` | gradient | covariate_dropped (35/500) |
| Fixed:Rerandomization@0.2 | 50 | power80 | `~.` | lik_ratio | covariate_dropped (35/500) |
| Fixed:Rerandomization@0.2 | 50 | power80 | `~.` | rand | covariate_dropped (35/500) |
| Fixed:Rerandomization@0.2 | 50 | power80 | `~.` | score | covariate_dropped (35/500) |
| Fixed:Rerandomization@0.2 | 50 | power80 | `~.` | wald | covariate_dropped (35/500) |
| real:strep_tb:DesignFixedBernoulli | 107 | real_null | `~.` | gradient | covariate_dropped (485/500) |
| real:strep_tb:DesignFixedBernoulli | 107 | real_null | `~.` | lik_ratio | covariate_dropped (485/500) |
| real:strep_tb:DesignFixedBernoulli | 107 | real_null | `~.` | rand_score | covariate_dropped (485/500) |
| real:strep_tb:DesignFixedBernoulli | 107 | real_null | `~.` | score | covariate_dropped (485/500) |
| real:strep_tb:DesignFixedBernoulli | 107 | real_null | `~.` | wald | covariate_dropped (485/500) |
| SeqOneByOne:Atkinson | 50 | power50 | `~.` | gradient | covariate_dropped (33/500) |
| SeqOneByOne:Atkinson | 50 | power80 | `~.` | gradient | covariate_dropped (44/500) |
| SeqOneByOne:Atkinson | 50 | power50 | `~.` | lik_ratio | covariate_dropped (33/500) |
| SeqOneByOne:Atkinson | 50 | power80 | `~.` | lik_ratio | covariate_dropped (44/500) |
| SeqOneByOne:Atkinson | 50 | power50 | `~.` | rand | covariate_dropped (33/500) |
| SeqOneByOne:Atkinson | 50 | power80 | `~.` | rand | covariate_dropped (44/500) |
| SeqOneByOne:Atkinson | 50 | power50 | `~.` | score | covariate_dropped (33/500) |
| SeqOneByOne:Atkinson | 50 | power80 | `~.` | score | covariate_dropped (44/500) |
| SeqOneByOne:Atkinson | 50 | power50 | `~.` | wald | covariate_dropped (33/500) |
| SeqOneByOne:Atkinson | 50 | power80 | `~.` | wald | covariate_dropped (44/500) |
| SeqOneByOne:Bernoulli | 50 | power50 | `~.` | gradient | covariate_dropped (38/500) |
| SeqOneByOne:Bernoulli | 50 | power80 | `~.` | gradient | covariate_dropped (58/500) |
| SeqOneByOne:Bernoulli | 50 | power50 | `~.` | lik_ratio | covariate_dropped (38/500) |
| SeqOneByOne:Bernoulli | 50 | power80 | `~.` | lik_ratio | covariate_dropped (58/500) |
| SeqOneByOne:Bernoulli | 50 | power50 | `~.` | rand | covariate_dropped (38/500) |
| SeqOneByOne:Bernoulli | 50 | power80 | `~.` | rand | covariate_dropped (58/500) |
| SeqOneByOne:Bernoulli | 50 | power50 | `~.` | score | covariate_dropped (38/500) |
| SeqOneByOne:Bernoulli | 50 | power80 | `~.` | score | covariate_dropped (58/500) |
| SeqOneByOne:Bernoulli | 50 | power50 | `~.` | wald | covariate_dropped (38/500) |
| SeqOneByOne:Bernoulli | 50 | power80 | `~.` | wald | covariate_dropped (58/500) |
| SeqOneByOne:Bernoulli@0.2 | 50 | power20 | `~.` | gradient | covariate_dropped (36/500) |
| SeqOneByOne:Bernoulli@0.2 | 50 | power50 | `~.` | gradient | covariate_dropped (34/500) |
| SeqOneByOne:Bernoulli@0.2 | 50 | power80 | `~.` | gradient | covariate_dropped (31/500) |
| SeqOneByOne:Bernoulli@0.2 | 50 | power20 | `~.` | lik_ratio | covariate_dropped (36/500) |
| SeqOneByOne:Bernoulli@0.2 | 50 | power50 | `~.` | lik_ratio | covariate_dropped (34/500) |
| SeqOneByOne:Bernoulli@0.2 | 50 | power80 | `~.` | lik_ratio | covariate_dropped (31/500) |
| SeqOneByOne:Bernoulli@0.2 | 50 | power20 | `~.` | rand | covariate_dropped (36/500) |
| SeqOneByOne:Bernoulli@0.2 | 50 | power50 | `~.` | rand | covariate_dropped (34/500) |
| SeqOneByOne:Bernoulli@0.2 | 50 | power80 | `~.` | rand | covariate_dropped (31/500) |
| SeqOneByOne:Bernoulli@0.2 | 50 | power20 | `~.` | score | covariate_dropped (36/500) |
| SeqOneByOne:Bernoulli@0.2 | 50 | power50 | `~.` | score | covariate_dropped (34/500) |
| SeqOneByOne:Bernoulli@0.2 | 50 | power80 | `~.` | score | covariate_dropped (31/500) |
| SeqOneByOne:Bernoulli@0.2 | 50 | power20 | `~.` | wald | covariate_dropped (36/500) |
| SeqOneByOne:Bernoulli@0.2 | 50 | power50 | `~.` | wald | covariate_dropped (34/500) |
| SeqOneByOne:Bernoulli@0.2 | 50 | power80 | `~.` | wald | covariate_dropped (31/500) |
| SeqOneByOne:Efron | 50 | power20 | `~.` | gradient | covariate_dropped (27/500) |
| SeqOneByOne:Efron | 50 | power50 | `~.` | gradient | covariate_dropped (32/500) |
| SeqOneByOne:Efron | 50 | power80 | `~.` | gradient | covariate_dropped (50/500) |
| SeqOneByOne:Efron | 50 | power20 | `~.` | lik_ratio | covariate_dropped (27/500) |
| SeqOneByOne:Efron | 50 | power50 | `~.` | lik_ratio | covariate_dropped (32/500) |
| SeqOneByOne:Efron | 50 | power80 | `~.` | lik_ratio | covariate_dropped (50/500) |
| SeqOneByOne:Efron | 50 | power20 | `~.` | rand | covariate_dropped (27/500) |
| SeqOneByOne:Efron | 50 | power50 | `~.` | rand | covariate_dropped (32/500) |
| SeqOneByOne:Efron | 50 | power80 | `~.` | rand | covariate_dropped (50/500) |
| SeqOneByOne:Efron | 50 | power20 | `~.` | score | covariate_dropped (27/500) |
| SeqOneByOne:Efron | 50 | power50 | `~.` | score | covariate_dropped (32/500) |
| SeqOneByOne:Efron | 50 | power80 | `~.` | score | covariate_dropped (50/500) |
| SeqOneByOne:Efron | 50 | power20 | `~.` | wald | covariate_dropped (27/500) |
| SeqOneByOne:Efron | 50 | power50 | `~.` | wald | covariate_dropped (32/500) |
| SeqOneByOne:Efron | 50 | power80 | `~.` | wald | covariate_dropped (50/500) |
| SeqOneByOne:iBCRD | 50 | power50 | `~.` | gradient | covariate_dropped (31/500) |
| SeqOneByOne:iBCRD | 50 | power80 | `~.` | gradient | covariate_dropped (54/500) |
| SeqOneByOne:iBCRD | 50 | power50 | `~.` | lik_ratio | covariate_dropped (31/500) |
| SeqOneByOne:iBCRD | 50 | power80 | `~.` | lik_ratio | covariate_dropped (54/500) |
| SeqOneByOne:iBCRD | 50 | power50 | `~.` | rand | covariate_dropped (31/500) |
| SeqOneByOne:iBCRD | 50 | power80 | `~.` | rand | covariate_dropped (54/500) |
| SeqOneByOne:iBCRD | 50 | power50 | `~.` | score | covariate_dropped (31/500) |
| SeqOneByOne:iBCRD | 50 | power80 | `~.` | score | covariate_dropped (54/500) |
| SeqOneByOne:iBCRD | 50 | power50 | `~.` | wald | covariate_dropped (31/500) |
| SeqOneByOne:iBCRD | 50 | power80 | `~.` | wald | covariate_dropped (54/500) |
| SeqOneByOne:iBCRD@0.2 | 50 | power50 | `~.` | gradient | covariate_dropped (28/500) |
| SeqOneByOne:iBCRD@0.2 | 50 | power80 | `~.` | gradient | covariate_dropped (38/500) |
| SeqOneByOne:iBCRD@0.2 | 50 | power50 | `~.` | lik_ratio | covariate_dropped (28/500) |
| SeqOneByOne:iBCRD@0.2 | 50 | power80 | `~.` | lik_ratio | covariate_dropped (38/500) |
| SeqOneByOne:iBCRD@0.2 | 50 | power50 | `~.` | rand | covariate_dropped (28/500) |
| SeqOneByOne:iBCRD@0.2 | 50 | power80 | `~.` | rand | covariate_dropped (38/500) |
| SeqOneByOne:iBCRD@0.2 | 50 | power50 | `~.` | score | covariate_dropped (28/500) |
| SeqOneByOne:iBCRD@0.2 | 50 | power80 | `~.` | score | covariate_dropped (38/500) |
| SeqOneByOne:iBCRD@0.2 | 50 | power50 | `~.` | wald | covariate_dropped (28/500) |
| SeqOneByOne:iBCRD@0.2 | 50 | power80 | `~.` | wald | covariate_dropped (38/500) |
| SeqOneByOne:KK14 | 50 | power80 | `~.` | gradient | covariate_dropped (48/500) |
| SeqOneByOne:KK14 | 50 | power80 | `~.` | lik_ratio | covariate_dropped (48/500) |
| SeqOneByOne:KK14 | 50 | power80 | `~.` | rand | covariate_dropped (48/500) |
| SeqOneByOne:KK14 | 50 | power80 | `~.` | score | covariate_dropped (48/500) |
| SeqOneByOne:KK14 | 50 | power80 | `~.` | wald | covariate_dropped (48/500) |
| SeqOneByOne:KK21 | 50 | power50 | `~.` | gradient | covariate_dropped (29/500) |
| SeqOneByOne:KK21 | 50 | power80 | `~.` | gradient | covariate_dropped (41/500) |
| SeqOneByOne:KK21 | 50 | power50 | `~.` | lik_ratio | covariate_dropped (29/500) |
| SeqOneByOne:KK21 | 50 | power80 | `~.` | lik_ratio | covariate_dropped (41/500) |
| SeqOneByOne:KK21 | 50 | power50 | `~.` | rand | covariate_dropped (29/500) |
| SeqOneByOne:KK21 | 50 | power80 | `~.` | rand | covariate_dropped (41/500) |
| SeqOneByOne:KK21 | 50 | power50 | `~.` | score | covariate_dropped (29/500) |
| SeqOneByOne:KK21 | 50 | power80 | `~.` | score | covariate_dropped (41/500) |
| SeqOneByOne:KK21 | 50 | power50 | `~.` | wald | covariate_dropped (29/500) |
| SeqOneByOne:KK21 | 50 | power80 | `~.` | wald | covariate_dropped (41/500) |
| SeqOneByOne:KK21stepwise | 50 | power50 | `~.` | gradient | covariate_dropped (36/500) |
| SeqOneByOne:KK21stepwise | 50 | power80 | `~.` | gradient | covariate_dropped (46/500) |
| SeqOneByOne:KK21stepwise | 50 | power50 | `~.` | lik_ratio | covariate_dropped (36/500) |
| SeqOneByOne:KK21stepwise | 50 | power80 | `~.` | lik_ratio | covariate_dropped (46/500) |
| SeqOneByOne:KK21stepwise | 50 | power50 | `~.` | rand | covariate_dropped (36/500) |
| SeqOneByOne:KK21stepwise | 50 | power80 | `~.` | rand | covariate_dropped (46/500) |
| SeqOneByOne:KK21stepwise | 50 | power50 | `~.` | score | covariate_dropped (36/500) |
| SeqOneByOne:KK21stepwise | 50 | power80 | `~.` | score | covariate_dropped (46/500) |
| SeqOneByOne:KK21stepwise | 50 | power50 | `~.` | wald | covariate_dropped (36/500) |
| SeqOneByOne:KK21stepwise | 50 | power80 | `~.` | wald | covariate_dropped (46/500) |
| SeqOneByOne:PocockSimon | 50 | power20 | `~.` | gradient | covariate_dropped (30/500) |
| SeqOneByOne:PocockSimon | 50 | power50 | `~.` | gradient | covariate_dropped (34/500) |
| SeqOneByOne:PocockSimon | 50 | power80 | `~.` | gradient | covariate_dropped (55/500) |
| SeqOneByOne:PocockSimon | 50 | power20 | `~.` | lik_ratio | covariate_dropped (30/500) |
| SeqOneByOne:PocockSimon | 50 | power50 | `~.` | lik_ratio | covariate_dropped (34/500) |
| SeqOneByOne:PocockSimon | 50 | power80 | `~.` | lik_ratio | covariate_dropped (55/500) |
| SeqOneByOne:PocockSimon | 50 | power20 | `~.` | rand | covariate_dropped (30/500) |
| SeqOneByOne:PocockSimon | 50 | power50 | `~.` | rand | covariate_dropped (34/500) |
| SeqOneByOne:PocockSimon | 50 | power80 | `~.` | rand | covariate_dropped (55/500) |
| SeqOneByOne:PocockSimon | 50 | power20 | `~.` | score | covariate_dropped (30/500) |
| SeqOneByOne:PocockSimon | 50 | power50 | `~.` | score | covariate_dropped (34/500) |
| SeqOneByOne:PocockSimon | 50 | power80 | `~.` | score | covariate_dropped (55/500) |
| SeqOneByOne:PocockSimon | 50 | power20 | `~.` | wald | covariate_dropped (30/500) |
| SeqOneByOne:PocockSimon | 50 | power50 | `~.` | wald | covariate_dropped (34/500) |
| SeqOneByOne:PocockSimon | 50 | power80 | `~.` | wald | covariate_dropped (55/500) |
| SeqOneByOne:RandomBlockSize | 50 | power20 | `~.` | gradient | covariate_dropped (26/500) |
| SeqOneByOne:RandomBlockSize | 50 | power50 | `~.` | gradient | covariate_dropped (37/500) |
| SeqOneByOne:RandomBlockSize | 50 | power80 | `~.` | gradient | covariate_dropped (45/500) |
| SeqOneByOne:RandomBlockSize | 50 | power20 | `~.` | lik_ratio | covariate_dropped (26/500) |
| SeqOneByOne:RandomBlockSize | 50 | power50 | `~.` | lik_ratio | covariate_dropped (37/500) |
| SeqOneByOne:RandomBlockSize | 50 | power80 | `~.` | lik_ratio | covariate_dropped (45/500) |
| SeqOneByOne:RandomBlockSize | 50 | power20 | `~.` | rand | covariate_dropped (26/500) |
| SeqOneByOne:RandomBlockSize | 50 | power50 | `~.` | rand | covariate_dropped (37/500) |
| SeqOneByOne:RandomBlockSize | 50 | power80 | `~.` | rand | covariate_dropped (45/500) |
| SeqOneByOne:RandomBlockSize | 50 | power20 | `~.` | score | covariate_dropped (26/500) |
| SeqOneByOne:RandomBlockSize | 50 | power50 | `~.` | score | covariate_dropped (37/500) |
| SeqOneByOne:RandomBlockSize | 50 | power80 | `~.` | score | covariate_dropped (45/500) |
| SeqOneByOne:RandomBlockSize | 50 | power20 | `~.` | wald | covariate_dropped (26/500) |
| SeqOneByOne:RandomBlockSize | 50 | power50 | `~.` | wald | covariate_dropped (37/500) |
| SeqOneByOne:RandomBlockSize | 50 | power80 | `~.` | wald | covariate_dropped (45/500) |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | power20 | `~.` | gradient | covariate_dropped (28/500) |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | power50 | `~.` | gradient | covariate_dropped (33/500) |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | power80 | `~.` | gradient | covariate_dropped (43/500) |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | power20 | `~.` | lik_ratio | covariate_dropped (28/500) |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | power50 | `~.` | lik_ratio | covariate_dropped (33/500) |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | power80 | `~.` | lik_ratio | covariate_dropped (43/500) |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | power20 | `~.` | rand | covariate_dropped (28/500) |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | power50 | `~.` | rand | covariate_dropped (33/500) |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | power80 | `~.` | rand | covariate_dropped (43/500) |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | power20 | `~.` | score | covariate_dropped (28/500) |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | power50 | `~.` | score | covariate_dropped (33/500) |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | power80 | `~.` | score | covariate_dropped (43/500) |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | power20 | `~.` | wald | covariate_dropped (28/500) |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | power50 | `~.` | wald | covariate_dropped (33/500) |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | power80 | `~.` | wald | covariate_dropped (43/500) |
| SeqOneByOne:SPBR | 50 | power20 | `~.` | gradient | covariate_dropped (33/500) |
| SeqOneByOne:SPBR | 50 | power50 | `~.` | gradient | covariate_dropped (32/500) |
| SeqOneByOne:SPBR | 50 | power80 | `~.` | gradient | covariate_dropped (59/500) |
| SeqOneByOne:SPBR | 50 | power20 | `~.` | lik_ratio | covariate_dropped (33/500) |
| SeqOneByOne:SPBR | 50 | power50 | `~.` | lik_ratio | covariate_dropped (32/500) |
| SeqOneByOne:SPBR | 50 | power80 | `~.` | lik_ratio | covariate_dropped (59/500) |
| SeqOneByOne:SPBR | 50 | power20 | `~.` | rand | covariate_dropped (33/500) |
| SeqOneByOne:SPBR | 50 | power50 | `~.` | rand | covariate_dropped (32/500) |
| SeqOneByOne:SPBR | 50 | power80 | `~.` | rand | covariate_dropped (59/500) |
| SeqOneByOne:SPBR | 50 | power20 | `~.` | score | covariate_dropped (33/500) |
| SeqOneByOne:SPBR | 50 | power50 | `~.` | score | covariate_dropped (32/500) |
| SeqOneByOne:SPBR | 50 | power80 | `~.` | score | covariate_dropped (59/500) |
| SeqOneByOne:SPBR | 50 | power20 | `~.` | wald | covariate_dropped (33/500) |
| SeqOneByOne:SPBR | 50 | power50 | `~.` | wald | covariate_dropped (32/500) |
| SeqOneByOne:SPBR | 50 | power80 | `~.` | wald | covariate_dropped (59/500) |
| SeqOneByOne:SPBR@0.2 | 50 | power20 | `~.` | gradient | covariate_dropped (30/500) |
| SeqOneByOne:SPBR@0.2 | 50 | power80 | `~.` | gradient | covariate_dropped (32/500) |
| SeqOneByOne:SPBR@0.2 | 50 | power20 | `~.` | lik_ratio | covariate_dropped (30/500) |
| SeqOneByOne:SPBR@0.2 | 50 | power80 | `~.` | lik_ratio | covariate_dropped (32/500) |
| SeqOneByOne:SPBR@0.2 | 50 | power20 | `~.` | rand | covariate_dropped (30/500) |
| SeqOneByOne:SPBR@0.2 | 50 | power80 | `~.` | rand | covariate_dropped (32/500) |
| SeqOneByOne:SPBR@0.2 | 50 | power20 | `~.` | score | covariate_dropped (30/500) |
| SeqOneByOne:SPBR@0.2 | 50 | power80 | `~.` | score | covariate_dropped (32/500) |
| SeqOneByOne:SPBR@0.2 | 50 | power20 | `~.` | wald | covariate_dropped (30/500) |
| SeqOneByOne:SPBR@0.2 | 50 | power80 | `~.` | wald | covariate_dropped (32/500) |
| SeqOneByOne:Urn | 50 | power20 | `~.` | gradient | covariate_dropped (29/500) |
| SeqOneByOne:Urn | 50 | power50 | `~.` | gradient | covariate_dropped (32/500) |
| SeqOneByOne:Urn | 50 | power80 | `~.` | gradient | covariate_dropped (44/500) |
| SeqOneByOne:Urn | 50 | power20 | `~.` | lik_ratio | covariate_dropped (29/500) |
| SeqOneByOne:Urn | 50 | power50 | `~.` | lik_ratio | covariate_dropped (32/500) |
| SeqOneByOne:Urn | 50 | power80 | `~.` | lik_ratio | covariate_dropped (44/500) |
| SeqOneByOne:Urn | 50 | power20 | `~.` | rand | covariate_dropped (29/500) |
| SeqOneByOne:Urn | 50 | power50 | `~.` | rand | covariate_dropped (32/500) |
| SeqOneByOne:Urn | 50 | power80 | `~.` | rand | covariate_dropped (44/500) |
| SeqOneByOne:Urn | 50 | power20 | `~.` | score | covariate_dropped (29/500) |
| SeqOneByOne:Urn | 50 | power50 | `~.` | score | covariate_dropped (32/500) |
| SeqOneByOne:Urn | 50 | power80 | `~.` | score | covariate_dropped (44/500) |
| SeqOneByOne:Urn | 50 | power20 | `~.` | wald | covariate_dropped (29/500) |
| SeqOneByOne:Urn | 50 | power50 | `~.` | wald | covariate_dropped (32/500) |
| SeqOneByOne:Urn | 50 | power80 | `~.` | wald | covariate_dropped (44/500) |

[← Campaign 2026-12-16-07f89a8a summary](README.md)
