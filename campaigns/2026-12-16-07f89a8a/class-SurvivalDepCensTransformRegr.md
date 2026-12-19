[← Campaign 2026-12-16-07f89a8a summary](README.md)

# Class SurvivalDepCensTransformRegr

Part of the [Classes index](classes.md). Response type: survival. Status: null effect in progress, power effects not started. Verdict: **pass so far**.

<picture><source media="(prefers-color-scheme: dark)" srcset="figures/class-SurvivalDepCensTransformRegr-dark.png"><img alt="SurvivalDepCensTransformRegr convergence of the error with n" src="figures/class-SurvivalDepCensTransformRegr.png"></picture>

Convergence verdicts (worst over designs, formulas and effects; provisional until the class is complete):

| procedure | metric | verdict |
|---|---|---|
| estimator | bias | undetermined |
| gradient | coverage | slower |
| lik_ratio | coverage | slower |
| score | coverage | slower |
| wald | coverage | slower |
| estimator | mse | faster |
| gradient | se_ratio | slower |
| lik_ratio | se_ratio | slower |
| score | se_ratio | slower |
| wald | se_ratio | slower |
| gradient | size | slower |
| lik_ratio | size | slower |
| score | size | slower |
| wald | size | slower |

Null effect: 296 cells (0 failing). Size, coverage and bias / SD against the level each is held to.

| design | n | formula | procedure | size | coverage | bias / SD | size level | coverage level | verdict |
|---|---|---|---|---|---|---|---|---|---|
| Fixed:Bernoulli | 50 | `~.` | gradient | 0.0641 | 0.932 | 0.0074 | 0.1 | 0.9 | ok |
| Fixed:Bernoulli | 200 | `~.` | gradient | 0.057 | 0.943 | -0.018 | 0.0625 | 0.938 | ok |
| Fixed:Bernoulli | 1000 | `~.` | gradient | 0.043 | 0.957 | -0.0037 | 0.0525 | 0.948 | ok |
| Fixed:Bernoulli | 50 | `~.` | lik_ratio | 0.115 | 0.926 | 0.0074 | 0.1 | 0.9 | ok |
| Fixed:Bernoulli | 200 | `~.` | lik_ratio | 0.0592 | 0.942 | -0.018 | 0.0625 | 0.938 | ok |
| Fixed:Bernoulli | 1000 | `~.` | lik_ratio | 0.043 | 0.957 | -0.0037 | 0.0525 | 0.948 | ok |
| Fixed:Bernoulli | 50 | `~.` | score | 0.0962 | 0.901 | 0.0074 | 0.1 | 0.9 | ok |
| Fixed:Bernoulli | 200 | `~.` | score | 0.0611 | 0.938 | -0.018 | 0.0625 | 0.938 | ok |
| Fixed:Bernoulli | 1000 | `~.` | score | 0.044 | 0.956 | -0.0037 | 0.0525 | 0.948 | ok |
| Fixed:Bernoulli | 50 | `~.` | wald | 0.0301 | 0.97 | 0.0074 | 0.1 | 0.9 | ok |
| Fixed:Bernoulli | 200 | `~.` | wald | 0.0451 | 0.955 | -0.018 | 0.0625 | 0.938 | ok |
| Fixed:Bernoulli | 1000 | `~.` | wald | 0.041 | 0.959 | -0.0037 | 0.0525 | 0.948 | ok |
| Fixed:Bernoulli | 50 | `~1` | gradient | 0.0408 | 0.958 | 0.016 | 0.1 | 0.9 | ok |
| Fixed:Bernoulli | 200 | `~1` | gradient | 0.042 | 0.957 | -0.027 | 0.0625 | 0.938 | ok |
| Fixed:Bernoulli | 1000 | `~1` | gradient | 0.057 | 0.943 | -0.018 | 0.0525 | 0.948 | ok |
| Fixed:Bernoulli | 50 | `~1` | lik_ratio | 0.0528 | 0.948 | 0.016 | 0.1 | 0.9 | ok |
| Fixed:Bernoulli | 200 | `~1` | lik_ratio | 0.043 | 0.957 | -0.027 | 0.0625 | 0.938 | ok |
| Fixed:Bernoulli | 1000 | `~1` | lik_ratio | 0.058 | 0.942 | -0.018 | 0.0525 | 0.948 | ok |
| Fixed:Bernoulli | 50 | `~1` | score | 0.0695 | 0.925 | 0.016 | 0.1 | 0.9 | ok |
| Fixed:Bernoulli | 200 | `~1` | score | 0.05 | 0.949 | -0.027 | 0.0625 | 0.938 | ok |
| Fixed:Bernoulli | 1000 | `~1` | score | 0.058 | 0.942 | -0.018 | 0.0525 | 0.948 | ok |
| Fixed:Bernoulli | 50 | `~1` | wald | 0.0262 | 0.974 | 0.016 | 0.1 | 0.9 | ok |
| Fixed:Bernoulli | 200 | `~1` | wald | 0.037 | 0.963 | -0.027 | 0.0625 | 0.938 | ok |
| Fixed:Bernoulli | 1000 | `~1` | wald | 0.057 | 0.943 | -0.018 | 0.0525 | 0.948 | ok |
| Fixed:Bernoulli@0.2 | 50 | `~.` | gradient | 0.0731 | 0.927 | -0.043 | 0.1 | 0.9 | ok |
| Fixed:Bernoulli@0.2 | 200 | `~.` | gradient | 0.051 | 0.949 | -0.059 | 0.0625 | 0.938 | ok |
| Fixed:Bernoulli@0.2 | 1000 | `~.` | gradient | 0.048 | 0.952 | 0.024 | 0.0525 | 0.948 | ok |
| Fixed:Bernoulli@0.2 | 50 | `~.` | lik_ratio | 0.0971 | 0.926 | -0.043 | 0.1 | 0.9 | ok |
| Fixed:Bernoulli@0.2 | 200 | `~.` | lik_ratio | 0.0531 | 0.948 | -0.059 | 0.0625 | 0.938 | ok |
| Fixed:Bernoulli@0.2 | 1000 | `~.` | lik_ratio | 0.048 | 0.952 | 0.024 | 0.0525 | 0.948 | ok |
| Fixed:Bernoulli@0.2 | 50 | `~.` | score | 0.0944 | 0.906 | -0.043 | 0.1 | 0.9 | ok |
| Fixed:Bernoulli@0.2 | 200 | `~.` | score | 0.052 | 0.948 | -0.059 | 0.0625 | 0.938 | ok |
| Fixed:Bernoulli@0.2 | 1000 | `~.` | score | 0.049 | 0.951 | 0.024 | 0.0525 | 0.948 | ok |
| Fixed:Bernoulli@0.2 | 50 | `~.` | wald | 0.0553 | 0.945 | -0.043 | 0.1 | 0.9 | ok |
| Fixed:Bernoulli@0.2 | 200 | `~.` | wald | 0.0428 | 0.957 | -0.059 | 0.0625 | 0.938 | ok |
| Fixed:Bernoulli@0.2 | 1000 | `~.` | wald | 0.05 | 0.95 | 0.024 | 0.0525 | 0.948 | ok |
| Fixed:Bernoulli@0.2 | 50 | `~1` | gradient | 0.04 | 0.96 | 0.0092 | 0.1 | 0.9 | ok |
| Fixed:Bernoulli@0.2 | 200 | `~1` | gradient | 0.039 | 0.961 | -0.045 | 0.0625 | 0.938 | ok |
| Fixed:Bernoulli@0.2 | 1000 | `~1` | gradient | 0.054 | 0.946 | 0.014 | 0.0525 | 0.948 | ok |
| Fixed:Bernoulli@0.2 | 50 | `~1` | lik_ratio | 0.0463 | 0.954 | 0.0092 | 0.1 | 0.9 | ok |
| Fixed:Bernoulli@0.2 | 200 | `~1` | lik_ratio | 0.04 | 0.96 | -0.045 | 0.0625 | 0.938 | ok |
| Fixed:Bernoulli@0.2 | 1000 | `~1` | lik_ratio | 0.054 | 0.946 | 0.014 | 0.0525 | 0.948 | ok |
| Fixed:Bernoulli@0.2 | 50 | `~1` | score | 0.0624 | 0.932 | 0.0092 | 0.1 | 0.9 | ok |
| Fixed:Bernoulli@0.2 | 200 | `~1` | score | 0.043 | 0.957 | -0.045 | 0.0625 | 0.938 | ok |
| Fixed:Bernoulli@0.2 | 1000 | `~1` | score | 0.054 | 0.946 | 0.014 | 0.0525 | 0.948 | ok |
| Fixed:Bernoulli@0.2 | 50 | `~1` | wald | 0.0504 | 0.95 | 0.0092 | 0.1 | 0.9 | ok |
| Fixed:Bernoulli@0.2 | 200 | `~1` | wald | 0.039 | 0.961 | -0.045 | 0.0625 | 0.938 | ok |
| Fixed:Bernoulli@0.2 | 1000 | `~1` | wald | 0.051 | 0.949 | 0.014 | 0.0525 | 0.948 | ok |
| Fixed:BinaryMatch | 50 | `~.` | gradient | 0.0621 | 0.931 | -0.036 | 0.1 | 0.9 | ok |
| Fixed:BinaryMatch | 50 | `~.` | lik_ratio | 0.109 | 0.924 | -0.036 | 0.1 | 0.9 | ok |
| Fixed:BinaryMatch | 50 | `~.` | score | 0.0873 | 0.901 | -0.036 | 0.1 | 0.9 | ok |
| Fixed:BinaryMatch | 50 | `~.` | wald | 0.0148 | 0.985 | -0.036 | 0.1 | 0.9 | ok |
| Fixed:BinaryMatch | 50 | `~1` | gradient | 0.0239 | 0.975 | -0.058 | 0.1 | 0.9 | ok |
| Fixed:BinaryMatch | 50 | `~1` | lik_ratio | 0.0265 | 0.974 | -0.058 | 0.1 | 0.9 | ok |
| Fixed:BinaryMatch | 50 | `~1` | score | 0.0434 | 0.957 | -0.058 | 0.1 | 0.9 | ok |
| Fixed:BinaryMatch | 50 | `~1` | wald | 0.0271 | 0.973 | -0.058 | 0.1 | 0.9 | ok |
| Fixed:Blocking | 50 | `~.` | gradient | 0.0632 | 0.935 | 0.02 | 0.1 | 0.9 | ok |
| Fixed:Blocking | 200 | `~.` | gradient | 0.051 | 0.949 | 0.062 | 0.0625 | 0.938 | ok |
| Fixed:Blocking | 1000 | `~.` | gradient | 0.045 | 0.955 | 0.056 | 0.0525 | 0.948 | ok |
| Fixed:Blocking | 50 | `~.` | lik_ratio | 0.0997 | 0.928 | 0.02 | 0.1 | 0.9 | ok |
| Fixed:Blocking | 200 | `~.` | lik_ratio | 0.0591 | 0.947 | 0.062 | 0.0625 | 0.938 | ok |
| Fixed:Blocking | 1000 | `~.` | lik_ratio | 0.045 | 0.955 | 0.056 | 0.0525 | 0.948 | ok |
| Fixed:Blocking | 50 | `~.` | score | 0.0907 | 0.907 | 0.02 | 0.1 | 0.9 | ok |
| Fixed:Blocking | 200 | `~.` | score | 0.055 | 0.945 | 0.062 | 0.0625 | 0.938 | ok |
| Fixed:Blocking | 1000 | `~.` | score | 0.045 | 0.955 | 0.056 | 0.0525 | 0.948 | ok |
| Fixed:Blocking | 50 | `~.` | wald | 0.0318 | 0.968 | 0.02 | 0.1 | 0.9 | ok |
| Fixed:Blocking | 200 | `~.` | wald | 0.0393 | 0.961 | 0.062 | 0.0625 | 0.938 | ok |
| Fixed:Blocking | 1000 | `~.` | wald | 0.045 | 0.955 | 0.056 | 0.0525 | 0.948 | ok |
| Fixed:Blocking | 50 | `~1` | gradient | 0.0397 | 0.959 | 0.032 | 0.1 | 0.9 | ok |
| Fixed:Blocking | 200 | `~1` | gradient | 0.033 | 0.967 | 0.079 | 0.0625 | 0.938 | ok |
| Fixed:Blocking | 1000 | `~1` | gradient | 0.05 | 0.95 | 0.048 | 0.0525 | 0.948 | ok |
| Fixed:Blocking | 50 | `~1` | lik_ratio | 0.0426 | 0.956 | 0.032 | 0.1 | 0.9 | ok |
| Fixed:Blocking | 200 | `~1` | lik_ratio | 0.035 | 0.965 | 0.079 | 0.0625 | 0.938 | ok |
| Fixed:Blocking | 1000 | `~1` | lik_ratio | 0.05 | 0.95 | 0.048 | 0.0525 | 0.948 | ok |
| Fixed:Blocking | 50 | `~1` | score | 0.064 | 0.936 | 0.032 | 0.1 | 0.9 | ok |
| Fixed:Blocking | 200 | `~1` | score | 0.037 | 0.963 | 0.079 | 0.0625 | 0.938 | ok |
| Fixed:Blocking | 1000 | `~1` | score | 0.051 | 0.949 | 0.048 | 0.0525 | 0.948 | ok |
| Fixed:Blocking | 50 | `~1` | wald | 0.0318 | 0.968 | 0.032 | 0.1 | 0.9 | ok |
| Fixed:Blocking | 200 | `~1` | wald | 0.032 | 0.968 | 0.079 | 0.0625 | 0.938 | ok |
| Fixed:Blocking | 1000 | `~1` | wald | 0.049 | 0.951 | 0.048 | 0.0525 | 0.948 | ok |
| Fixed:Blocking@0.2 | 50 | `~.` | gradient | 0.0791 | 0.915 | -0.033 | 0.1 | 0.9 | ok |
| Fixed:Blocking@0.2 | 200 | `~.` | gradient | 0.06 | 0.94 | 0.035 | 0.0625 | 0.938 | ok |
| Fixed:Blocking@0.2 | 1000 | `~.` | gradient | 0.044 | 0.956 | 0.0052 | 0.0525 | 0.948 | ok |
| Fixed:Blocking@0.2 | 50 | `~.` | lik_ratio | 0.123 | 0.909 | -0.033 | 0.1 | 0.9 | ok |
| Fixed:Blocking@0.2 | 200 | `~.` | lik_ratio | 0.0631 | 0.938 | 0.035 | 0.0625 | 0.938 | ok |
| Fixed:Blocking@0.2 | 1000 | `~.` | lik_ratio | 0.044 | 0.956 | 0.0052 | 0.0525 | 0.948 | ok |
| Fixed:Blocking@0.2 | 50 | `~.` | score | 0.104 | 0.893 | -0.033 | 0.1 | 0.9 | ok |
| Fixed:Blocking@0.2 | 200 | `~.` | score | 0.063 | 0.937 | 0.035 | 0.0625 | 0.938 | ok |
| Fixed:Blocking@0.2 | 1000 | `~.` | score | 0.044 | 0.956 | 0.0052 | 0.0525 | 0.948 | ok |
| Fixed:Blocking@0.2 | 50 | `~.` | wald | 0.0533 | 0.947 | -0.033 | 0.1 | 0.9 | ok |
| Fixed:Blocking@0.2 | 200 | `~.` | wald | 0.0578 | 0.942 | 0.035 | 0.0625 | 0.938 | ok |
| Fixed:Blocking@0.2 | 1000 | `~.` | wald | 0.045 | 0.955 | 0.0052 | 0.0525 | 0.948 | ok |
| Fixed:Blocking@0.2 | 50 | `~1` | gradient | 0.0463 | 0.953 | 0.037 | 0.1 | 0.9 | ok |
| Fixed:Blocking@0.2 | 200 | `~1` | gradient | 0.048 | 0.952 | 0.045 | 0.0625 | 0.938 | ok |
| Fixed:Blocking@0.2 | 1000 | `~1` | gradient | 0.046 | 0.954 | -0.0065 | 0.0525 | 0.948 | ok |
| Fixed:Blocking@0.2 | 50 | `~1` | lik_ratio | 0.0549 | 0.946 | 0.037 | 0.1 | 0.9 | ok |
| Fixed:Blocking@0.2 | 200 | `~1` | lik_ratio | 0.05 | 0.95 | 0.045 | 0.0625 | 0.938 | ok |
| Fixed:Blocking@0.2 | 1000 | `~1` | lik_ratio | 0.046 | 0.954 | -0.0065 | 0.0525 | 0.948 | ok |
| Fixed:Blocking@0.2 | 50 | `~1` | score | 0.0729 | 0.923 | 0.037 | 0.1 | 0.9 | ok |
| Fixed:Blocking@0.2 | 200 | `~1` | score | 0.057 | 0.943 | 0.045 | 0.0625 | 0.938 | ok |
| Fixed:Blocking@0.2 | 1000 | `~1` | score | 0.046 | 0.954 | -0.0065 | 0.0525 | 0.948 | ok |
| Fixed:Blocking@0.2 | 50 | `~1` | wald | 0.0548 | 0.945 | 0.037 | 0.1 | 0.9 | ok |
| Fixed:Blocking@0.2 | 200 | `~1` | wald | 0.055 | 0.945 | 0.045 | 0.0625 | 0.938 | ok |
| Fixed:Blocking@0.2 | 1000 | `~1` | wald | 0.045 | 0.955 | -0.0065 | 0.0525 | 0.948 | ok |
| Fixed:Greedy | 50 | `~.` | gradient | 0.0501 | 0.945 | -0.0028 | 0.1 | 0.9 | ok |
| Fixed:Greedy | 50 | `~.` | lik_ratio | 0.0931 | 0.94 | -0.0028 | 0.1 | 0.9 | ok |
| Fixed:Greedy | 50 | `~.` | score | 0.0793 | 0.917 | -0.0028 | 0.1 | 0.9 | ok |
| Fixed:Greedy | 50 | `~.` | wald | 0.0263 | 0.974 | -0.0028 | 0.1 | 0.9 | ok |
| Fixed:Greedy | 50 | `~1` | gradient | 0.0211 | 0.979 | 0.026 | 0.1 | 0.9 | ok |
| Fixed:Greedy | 50 | `~1` | lik_ratio | 0.0249 | 0.977 | 0.026 | 0.1 | 0.9 | ok |
| Fixed:Greedy | 50 | `~1` | score | 0.0345 | 0.967 | 0.026 | 0.1 | 0.9 | ok |
| Fixed:Greedy | 50 | `~1` | wald | 0.0126 | 0.987 | 0.026 | 0.1 | 0.9 | ok |
| Fixed:GreedyDOptimal | 50 | `~.` | gradient | 0.0501 | 0.945 | -0.0028 | 0.1 | 0.9 | ok |
| Fixed:GreedyDOptimal | 50 | `~.` | lik_ratio | 0.0931 | 0.94 | -0.0028 | 0.1 | 0.9 | ok |
| Fixed:GreedyDOptimal | 50 | `~.` | score | 0.0793 | 0.917 | -0.0028 | 0.1 | 0.9 | ok |
| Fixed:GreedyDOptimal | 50 | `~.` | wald | 0.0263 | 0.974 | -0.0028 | 0.1 | 0.9 | ok |
| Fixed:GreedyDOptimal | 50 | `~1` | gradient | 0.0211 | 0.979 | 0.026 | 0.1 | 0.9 | ok |
| Fixed:GreedyDOptimal | 50 | `~1` | lik_ratio | 0.0249 | 0.977 | 0.026 | 0.1 | 0.9 | ok |
| Fixed:GreedyDOptimal | 50 | `~1` | score | 0.0345 | 0.967 | 0.026 | 0.1 | 0.9 | ok |
| Fixed:GreedyDOptimal | 50 | `~1` | wald | 0.0126 | 0.987 | 0.026 | 0.1 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 50 | `~.` | gradient | 0.066 | 0.929 | -0.031 | 0.1 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 50 | `~.` | lik_ratio | 0.103 | 0.927 | -0.031 | 0.1 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 50 | `~.` | score | 0.0863 | 0.907 | -0.031 | 0.1 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 50 | `~.` | wald | 0.0446 | 0.955 | -0.031 | 0.1 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 50 | `~1` | gradient | 0.0198 | 0.977 | -0.021 | 0.1 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 50 | `~1` | lik_ratio | 0.0235 | 0.976 | -0.021 | 0.1 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 50 | `~1` | score | 0.0331 | 0.965 | -0.021 | 0.1 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 50 | `~1` | wald | 0.0272 | 0.973 | -0.021 | 0.1 | 0.9 | ok |
| Fixed:iBCRD | 50 | `~.` | gradient | 0.0601 | 0.939 | 0.0014 | 0.1 | 0.9 | ok |
| Fixed:iBCRD | 200 | `~.` | gradient | 0.064 | 0.936 | 0.031 | 0.0625 | 0.938 | ok |
| Fixed:iBCRD | 1000 | `~.` | gradient | 0.057 | 0.943 | -0.028 | 0.0525 | 0.948 | ok |
| Fixed:iBCRD | 50 | `~.` | lik_ratio | 0.1 | 0.927 | 0.0014 | 0.1 | 0.9 | ok |
| Fixed:iBCRD | 200 | `~.` | lik_ratio | 0.0682 | 0.935 | 0.031 | 0.0625 | 0.938 | ok |
| Fixed:iBCRD | 1000 | `~.` | lik_ratio | 0.057 | 0.943 | -0.028 | 0.0525 | 0.948 | ok |
| Fixed:iBCRD | 50 | `~.` | score | 0.0891 | 0.91 | 0.0014 | 0.1 | 0.9 | ok |
| Fixed:iBCRD | 200 | `~.` | score | 0.068 | 0.931 | 0.031 | 0.0625 | 0.938 | ok |
| Fixed:iBCRD | 1000 | `~.` | score | 0.057 | 0.943 | -0.028 | 0.0525 | 0.948 | ok |
| Fixed:iBCRD | 50 | `~.` | wald | 0.0294 | 0.971 | 0.0014 | 0.1 | 0.9 | ok |
| Fixed:iBCRD | 200 | `~.` | wald | 0.0521 | 0.948 | 0.031 | 0.0625 | 0.938 | ok |
| Fixed:iBCRD | 1000 | `~.` | wald | 0.057 | 0.943 | -0.028 | 0.0525 | 0.948 | ok |
| Fixed:iBCRD | 50 | `~1` | gradient | 0.0519 | 0.948 | -0.0046 | 0.1 | 0.9 | ok |
| Fixed:iBCRD | 200 | `~1` | gradient | 0.0531 | 0.947 | 0.039 | 0.0625 | 0.938 | ok |
| Fixed:iBCRD | 1000 | `~1` | gradient | 0.055 | 0.945 | -0.028 | 0.0525 | 0.948 | ok |
| Fixed:iBCRD | 50 | `~1` | lik_ratio | 0.0556 | 0.942 | -0.0046 | 0.1 | 0.9 | ok |
| Fixed:iBCRD | 200 | `~1` | lik_ratio | 0.0541 | 0.946 | 0.039 | 0.0625 | 0.938 | ok |
| Fixed:iBCRD | 1000 | `~1` | lik_ratio | 0.056 | 0.944 | -0.028 | 0.0525 | 0.948 | ok |
| Fixed:iBCRD | 50 | `~1` | score | 0.0803 | 0.92 | -0.0046 | 0.1 | 0.9 | ok |
| Fixed:iBCRD | 200 | `~1` | score | 0.0581 | 0.942 | 0.039 | 0.0625 | 0.938 | ok |
| Fixed:iBCRD | 1000 | `~1` | score | 0.057 | 0.943 | -0.028 | 0.0525 | 0.948 | ok |
| Fixed:iBCRD | 50 | `~1` | wald | 0.0489 | 0.951 | -0.0046 | 0.1 | 0.9 | ok |
| Fixed:iBCRD | 200 | `~1` | wald | 0.0501 | 0.95 | 0.039 | 0.0625 | 0.938 | ok |
| Fixed:iBCRD | 1000 | `~1` | wald | 0.055 | 0.945 | -0.028 | 0.0525 | 0.948 | ok |
| Fixed:iBCRD@0.2 | 50 | `~.` | gradient | 0.0511 | 0.939 | -0.041 | 0.1 | 0.9 | ok |
| Fixed:iBCRD@0.2 | 200 | `~.` | gradient | 0.047 | 0.952 | 0.017 | 0.0625 | 0.938 | ok |
| Fixed:iBCRD@0.2 | 1000 | `~.` | gradient | 0.041 | 0.959 | -0.025 | 0.0525 | 0.948 | ok |
| Fixed:iBCRD@0.2 | 50 | `~.` | lik_ratio | 0.0919 | 0.934 | -0.041 | 0.1 | 0.9 | ok |
| Fixed:iBCRD@0.2 | 200 | `~.` | lik_ratio | 0.0513 | 0.952 | 0.017 | 0.0625 | 0.938 | ok |
| Fixed:iBCRD@0.2 | 1000 | `~.` | lik_ratio | 0.041 | 0.959 | -0.025 | 0.0525 | 0.948 | ok |
| Fixed:iBCRD@0.2 | 50 | `~.` | score | 0.0873 | 0.906 | -0.041 | 0.1 | 0.9 | ok |
| Fixed:iBCRD@0.2 | 200 | `~.` | score | 0.05 | 0.949 | 0.017 | 0.0625 | 0.938 | ok |
| Fixed:iBCRD@0.2 | 1000 | `~.` | score | 0.043 | 0.957 | -0.025 | 0.0525 | 0.948 | ok |
| Fixed:iBCRD@0.2 | 50 | `~.` | wald | 0.0363 | 0.964 | -0.041 | 0.1 | 0.9 | ok |
| Fixed:iBCRD@0.2 | 200 | `~.` | wald | 0.0468 | 0.953 | 0.017 | 0.0625 | 0.938 | ok |
| Fixed:iBCRD@0.2 | 1000 | `~.` | wald | 0.036 | 0.964 | -0.025 | 0.0525 | 0.948 | ok |
| Fixed:iBCRD@0.2 | 50 | `~1` | gradient | 0.0516 | 0.946 | -0.078 | 0.1 | 0.9 | ok |
| Fixed:iBCRD@0.2 | 200 | `~1` | gradient | 0.0511 | 0.949 | 0.022 | 0.0625 | 0.938 | ok |
| Fixed:iBCRD@0.2 | 1000 | `~1` | gradient | 0.046 | 0.954 | -0.016 | 0.0525 | 0.948 | ok |
| Fixed:iBCRD@0.2 | 50 | `~1` | lik_ratio | 0.0545 | 0.944 | -0.078 | 0.1 | 0.9 | ok |
| Fixed:iBCRD@0.2 | 200 | `~1` | lik_ratio | 0.0521 | 0.948 | 0.022 | 0.0625 | 0.938 | ok |
| Fixed:iBCRD@0.2 | 1000 | `~1` | lik_ratio | 0.046 | 0.954 | -0.016 | 0.0525 | 0.948 | ok |
| Fixed:iBCRD@0.2 | 50 | `~1` | score | 0.0819 | 0.92 | -0.078 | 0.1 | 0.9 | ok |
| Fixed:iBCRD@0.2 | 200 | `~1` | score | 0.0561 | 0.944 | 0.022 | 0.0625 | 0.938 | ok |
| Fixed:iBCRD@0.2 | 1000 | `~1` | score | 0.047 | 0.953 | -0.016 | 0.0525 | 0.948 | ok |
| Fixed:iBCRD@0.2 | 50 | `~1` | wald | 0.0551 | 0.945 | -0.078 | 0.1 | 0.9 | ok |
| Fixed:iBCRD@0.2 | 200 | `~1` | wald | 0.0571 | 0.943 | 0.022 | 0.0625 | 0.938 | ok |
| Fixed:iBCRD@0.2 | 1000 | `~1` | wald | 0.047 | 0.953 | -0.016 | 0.0525 | 0.948 | ok |
| Fixed:MatchingGreedyPairSwitching | 50 | `~.` | gradient | 0.0621 | 0.931 | -0.034 | 0.1 | 0.9 | ok |
| Fixed:MatchingGreedyPairSwitching | 200 | `~.` | gradient | 0.047 | 0.953 | 0.038 | 0.0625 | 0.938 | ok |
| Fixed:MatchingGreedyPairSwitching | 1000 | `~.` | gradient | 0.057 | 0.943 | 0.0035 | 0.0525 | 0.948 | ok |
| Fixed:MatchingGreedyPairSwitching | 50 | `~.` | lik_ratio | 0.101 | 0.928 | -0.034 | 0.1 | 0.9 | ok |
| Fixed:MatchingGreedyPairSwitching | 200 | `~.` | lik_ratio | 0.0522 | 0.951 | 0.038 | 0.0625 | 0.938 | ok |
| Fixed:MatchingGreedyPairSwitching | 1000 | `~.` | lik_ratio | 0.057 | 0.943 | 0.0035 | 0.0525 | 0.948 | ok |
| Fixed:MatchingGreedyPairSwitching | 50 | `~.` | score | 0.0873 | 0.905 | -0.034 | 0.1 | 0.9 | ok |
| Fixed:MatchingGreedyPairSwitching | 200 | `~.` | score | 0.055 | 0.946 | 0.038 | 0.0625 | 0.938 | ok |
| Fixed:MatchingGreedyPairSwitching | 1000 | `~.` | score | 0.059 | 0.941 | 0.0035 | 0.0525 | 0.948 | ok |
| Fixed:MatchingGreedyPairSwitching | 50 | `~.` | wald | 0.0266 | 0.973 | -0.034 | 0.1 | 0.9 | ok |
| Fixed:MatchingGreedyPairSwitching | 200 | `~.` | wald | 0.0407 | 0.959 | 0.038 | 0.0625 | 0.938 | ok |
| Fixed:MatchingGreedyPairSwitching | 1000 | `~.` | wald | 0.054 | 0.946 | 0.0035 | 0.0525 | 0.948 | ok |
| Fixed:MatchingGreedyPairSwitching | 50 | `~1` | gradient | 0.0169 | 0.98 | -0.021 | 0.1 | 0.9 | ok |
| Fixed:MatchingGreedyPairSwitching | 200 | `~1` | gradient | 0.019 | 0.981 | 0.047 | 0.0625 | 0.938 | ok |
| Fixed:MatchingGreedyPairSwitching | 1000 | `~1` | gradient | 0.023 | 0.977 | 0.021 | 0.0525 | 0.948 | ok |
| Fixed:MatchingGreedyPairSwitching | 50 | `~1` | lik_ratio | 0.025 | 0.974 | -0.021 | 0.1 | 0.9 | ok |
| Fixed:MatchingGreedyPairSwitching | 200 | `~1` | lik_ratio | 0.019 | 0.981 | 0.047 | 0.0625 | 0.938 | ok |
| Fixed:MatchingGreedyPairSwitching | 1000 | `~1` | lik_ratio | 0.023 | 0.977 | 0.021 | 0.0525 | 0.948 | ok |
| Fixed:MatchingGreedyPairSwitching | 50 | `~1` | score | 0.0338 | 0.963 | -0.021 | 0.1 | 0.9 | ok |
| Fixed:MatchingGreedyPairSwitching | 200 | `~1` | score | 0.022 | 0.978 | 0.047 | 0.0625 | 0.938 | ok |
| Fixed:MatchingGreedyPairSwitching | 1000 | `~1` | score | 0.024 | 0.976 | 0.021 | 0.0525 | 0.948 | ok |
| Fixed:MatchingGreedyPairSwitching | 50 | `~1` | wald | 0.0125 | 0.987 | -0.021 | 0.1 | 0.9 | ok |
| Fixed:MatchingGreedyPairSwitching | 200 | `~1` | wald | 0.017 | 0.983 | 0.047 | 0.0625 | 0.938 | ok |
| Fixed:MatchingGreedyPairSwitching | 1000 | `~1` | wald | 0.022 | 0.978 | 0.021 | 0.0525 | 0.948 | ok |
| Fixed:Optimal | 50 | `~.` | gradient | 0.0602 | 0.928 | -0.057 | 0.1 | 0.9 | ok |
| Fixed:Optimal | 200 | `~.` | gradient | 0.05 | 0.95 | -0.02 | 0.0625 | 0.938 | ok |
| Fixed:Optimal | 1000 | `~.` | gradient | 0.045 | 0.955 | 0.023 | 0.0525 | 0.948 | ok |
| Fixed:Optimal | 50 | `~.` | lik_ratio | 0.0966 | 0.924 | -0.057 | 0.1 | 0.9 | ok |
| Fixed:Optimal | 200 | `~.` | lik_ratio | 0.0512 | 0.95 | -0.02 | 0.0625 | 0.938 | ok |
| Fixed:Optimal | 1000 | `~.` | lik_ratio | 0.045 | 0.955 | 0.023 | 0.0525 | 0.948 | ok |
| Fixed:Optimal | 50 | `~.` | score | 0.0884 | 0.9 | -0.057 | 0.1 | 0.9 | ok |
| Fixed:Optimal | 200 | `~.` | score | 0.057 | 0.944 | -0.02 | 0.0625 | 0.938 | ok |
| Fixed:Optimal | 1000 | `~.` | score | 0.046 | 0.954 | 0.023 | 0.0525 | 0.948 | ok |
| Fixed:Optimal | 50 | `~.` | wald | 0.0324 | 0.968 | -0.057 | 0.1 | 0.9 | ok |
| Fixed:Optimal | 200 | `~.` | wald | 0.0423 | 0.958 | -0.02 | 0.0625 | 0.938 | ok |
| Fixed:Optimal | 1000 | `~.` | wald | 0.045 | 0.955 | 0.023 | 0.0525 | 0.948 | ok |
| Fixed:Optimal | 50 | `~1` | gradient | 0.0189 | 0.977 | -0.026 | 0.1 | 0.9 | ok |
| Fixed:Optimal | 200 | `~1` | gradient | 0.021 | 0.979 | -0.029 | 0.0625 | 0.938 | ok |
| Fixed:Optimal | 1000 | `~1` | gradient | 0.018 | 0.982 | 0.018 | 0.0525 | 0.948 | ok |
| Fixed:Optimal | 50 | `~1` | lik_ratio | 0.0293 | 0.972 | -0.026 | 0.1 | 0.9 | ok |
| Fixed:Optimal | 200 | `~1` | lik_ratio | 0.022 | 0.978 | -0.029 | 0.0625 | 0.938 | ok |
| Fixed:Optimal | 1000 | `~1` | lik_ratio | 0.018 | 0.982 | 0.018 | 0.0525 | 0.948 | ok |
| Fixed:Optimal | 50 | `~1` | score | 0.0423 | 0.956 | -0.026 | 0.1 | 0.9 | ok |
| Fixed:Optimal | 200 | `~1` | score | 0.025 | 0.975 | -0.029 | 0.0625 | 0.938 | ok |
| Fixed:Optimal | 1000 | `~1` | score | 0.018 | 0.982 | 0.018 | 0.0525 | 0.948 | ok |
| Fixed:Optimal | 50 | `~1` | wald | 0.0191 | 0.981 | -0.026 | 0.1 | 0.9 | ok |
| Fixed:Optimal | 200 | `~1` | wald | 0.021 | 0.979 | -0.029 | 0.0625 | 0.938 | ok |
| Fixed:Optimal | 1000 | `~1` | wald | 0.017 | 0.983 | 0.018 | 0.0525 | 0.948 | ok |
| Fixed:OptimalBlocks@0.2 | 50 | `~.` | gradient | 0.0661 | 0.929 | -0.03 | 0.1 | 0.9 | ok |
| Fixed:OptimalBlocks@0.2 | 50 | `~.` | lik_ratio | 0.107 | 0.923 | -0.03 | 0.1 | 0.9 | ok |
| Fixed:OptimalBlocks@0.2 | 50 | `~.` | score | 0.0892 | 0.905 | -0.03 | 0.1 | 0.9 | ok |
| Fixed:OptimalBlocks@0.2 | 50 | `~.` | wald | 0.0417 | 0.958 | -0.03 | 0.1 | 0.9 | ok |
| Fixed:OptimalBlocks@0.2 | 50 | `~1` | gradient | 0.0256 | 0.974 | 0.013 | 0.1 | 0.9 | ok |
| Fixed:OptimalBlocks@0.2 | 50 | `~1` | lik_ratio | 0.0304 | 0.97 | 0.013 | 0.1 | 0.9 | ok |
| Fixed:OptimalBlocks@0.2 | 50 | `~1` | score | 0.0547 | 0.948 | 0.013 | 0.1 | 0.9 | ok |
| Fixed:OptimalBlocks@0.2 | 50 | `~1` | wald | 0.0418 | 0.958 | 0.013 | 0.1 | 0.9 | ok |
| Fixed:Rerandomization | 50 | `~.` | gradient | 0.0731 | 0.917 | -0.054 | 0.1 | 0.9 | ok |
| Fixed:Rerandomization | 200 | `~.` | gradient | 0.053 | 0.947 | -0.069 | 0.0625 | 0.938 | ok |
| Fixed:Rerandomization | 1000 | `~.` | gradient | 0.043 | 0.957 | -0.014 | 0.0525 | 0.948 | ok |
| Fixed:Rerandomization | 50 | `~.` | lik_ratio | 0.114 | 0.917 | -0.054 | 0.1 | 0.9 | ok |
| Fixed:Rerandomization | 200 | `~.` | lik_ratio | 0.0563 | 0.945 | -0.069 | 0.0625 | 0.938 | ok |
| Fixed:Rerandomization | 1000 | `~.` | lik_ratio | 0.043 | 0.957 | -0.014 | 0.0525 | 0.948 | ok |
| Fixed:Rerandomization | 50 | `~.` | score | 0.0974 | 0.897 | -0.054 | 0.1 | 0.9 | ok |
| Fixed:Rerandomization | 200 | `~.` | score | 0.061 | 0.939 | -0.069 | 0.0625 | 0.938 | ok |
| Fixed:Rerandomization | 1000 | `~.` | score | 0.045 | 0.955 | -0.014 | 0.0525 | 0.948 | ok |
| Fixed:Rerandomization | 50 | `~.` | wald | 0.0312 | 0.969 | -0.054 | 0.1 | 0.9 | ok |
| Fixed:Rerandomization | 200 | `~.` | wald | 0.0435 | 0.956 | -0.069 | 0.0625 | 0.938 | ok |
| Fixed:Rerandomization | 1000 | `~.` | wald | 0.041 | 0.959 | -0.014 | 0.0525 | 0.948 | ok |
| Fixed:Rerandomization | 50 | `~1` | gradient | 0.0423 | 0.956 | -0.062 | 0.1 | 0.9 | ok |
| Fixed:Rerandomization | 200 | `~1` | gradient | 0.034 | 0.966 | -0.06 | 0.0625 | 0.938 | ok |
| Fixed:Rerandomization | 1000 | `~1` | gradient | 0.03 | 0.97 | 0.0091 | 0.0525 | 0.948 | ok |
| Fixed:Rerandomization | 50 | `~1` | lik_ratio | 0.0474 | 0.952 | -0.062 | 0.1 | 0.9 | ok |
| Fixed:Rerandomization | 200 | `~1` | lik_ratio | 0.035 | 0.965 | -0.06 | 0.0625 | 0.938 | ok |
| Fixed:Rerandomization | 1000 | `~1` | lik_ratio | 0.03 | 0.97 | 0.0091 | 0.0525 | 0.948 | ok |
| Fixed:Rerandomization | 50 | `~1` | score | 0.0569 | 0.939 | -0.062 | 0.1 | 0.9 | ok |
| Fixed:Rerandomization | 200 | `~1` | score | 0.038 | 0.962 | -0.06 | 0.0625 | 0.938 | ok |
| Fixed:Rerandomization | 1000 | `~1` | score | 0.031 | 0.969 | 0.0091 | 0.0525 | 0.948 | ok |
| Fixed:Rerandomization | 50 | `~1` | wald | 0.0253 | 0.975 | -0.062 | 0.1 | 0.9 | ok |
| Fixed:Rerandomization | 200 | `~1` | wald | 0.027 | 0.973 | -0.06 | 0.0625 | 0.938 | ok |
| Fixed:Rerandomization | 1000 | `~1` | wald | 0.03 | 0.97 | 0.0091 | 0.0525 | 0.948 | ok |
| Fixed:Rerandomization@0.2 | 50 | `~.` | gradient | 0.0701 | 0.927 | -0.053 | 0.1 | 0.9 | ok |
| Fixed:Rerandomization@0.2 | 200 | `~.` | gradient | 0.053 | 0.947 | 0.016 | 0.0625 | 0.938 | ok |
| Fixed:Rerandomization@0.2 | 1000 | `~.` | gradient | 0.041 | 0.959 | -0.0051 | 0.0525 | 0.948 | ok |
| Fixed:Rerandomization@0.2 | 50 | `~.` | lik_ratio | 0.114 | 0.921 | -0.053 | 0.1 | 0.9 | ok |
| Fixed:Rerandomization@0.2 | 200 | `~.` | lik_ratio | 0.0551 | 0.947 | 0.016 | 0.0625 | 0.938 | ok |
| Fixed:Rerandomization@0.2 | 1000 | `~.` | lik_ratio | 0.041 | 0.959 | -0.0051 | 0.0525 | 0.948 | ok |
| Fixed:Rerandomization@0.2 | 50 | `~.` | score | 0.0964 | 0.907 | -0.053 | 0.1 | 0.9 | ok |
| Fixed:Rerandomization@0.2 | 200 | `~.` | score | 0.057 | 0.944 | 0.016 | 0.0625 | 0.938 | ok |
| Fixed:Rerandomization@0.2 | 1000 | `~.` | score | 0.042 | 0.958 | -0.0051 | 0.0525 | 0.948 | ok |
| Fixed:Rerandomization@0.2 | 50 | `~.` | wald | 0.0574 | 0.943 | -0.053 | 0.1 | 0.9 | ok |
| Fixed:Rerandomization@0.2 | 200 | `~.` | wald | 0.0505 | 0.95 | 0.016 | 0.0625 | 0.938 | ok |
| Fixed:Rerandomization@0.2 | 1000 | `~.` | wald | 0.038 | 0.962 | -0.0051 | 0.0525 | 0.948 | ok |
| Fixed:Rerandomization@0.2 | 50 | `~1` | gradient | 0.0246 | 0.974 | -0.037 | 0.1 | 0.9 | ok |
| Fixed:Rerandomization@0.2 | 200 | `~1` | gradient | 0.026 | 0.974 | 0.048 | 0.0625 | 0.938 | ok |
| Fixed:Rerandomization@0.2 | 1000 | `~1` | gradient | 0.017 | 0.983 | -0.019 | 0.0525 | 0.948 | ok |
| Fixed:Rerandomization@0.2 | 50 | `~1` | lik_ratio | 0.0305 | 0.97 | -0.037 | 0.1 | 0.9 | ok |
| Fixed:Rerandomization@0.2 | 200 | `~1` | lik_ratio | 0.026 | 0.974 | 0.048 | 0.0625 | 0.938 | ok |
| Fixed:Rerandomization@0.2 | 1000 | `~1` | lik_ratio | 0.017 | 0.983 | -0.019 | 0.0525 | 0.948 | ok |
| Fixed:Rerandomization@0.2 | 50 | `~1` | score | 0.0436 | 0.956 | -0.037 | 0.1 | 0.9 | ok |
| Fixed:Rerandomization@0.2 | 200 | `~1` | score | 0.027 | 0.973 | 0.048 | 0.0625 | 0.938 | ok |
| Fixed:Rerandomization@0.2 | 1000 | `~1` | score | 0.017 | 0.983 | -0.019 | 0.0525 | 0.948 | ok |
| Fixed:Rerandomization@0.2 | 50 | `~1` | wald | 0.0301 | 0.97 | -0.037 | 0.1 | 0.9 | ok |
| Fixed:Rerandomization@0.2 | 200 | `~1` | wald | 0.024 | 0.976 | 0.048 | 0.0625 | 0.938 | ok |
| Fixed:Rerandomization@0.2 | 1000 | `~1` | wald | 0.019 | 0.981 | -0.019 | 0.0525 | 0.948 | ok |
| SeqOneByOne:Bernoulli@0.2 | 50 | `~.` | gradient | 0.0691 | 0.931 | -0.061 | 0.1 | 0.9 | ok |
| SeqOneByOne:Bernoulli@0.2 | 50 | `~.` | lik_ratio | 0.103 | 0.926 | -0.061 | 0.1 | 0.9 | ok |
| SeqOneByOne:Bernoulli@0.2 | 50 | `~.` | score | 0.103 | 0.898 | -0.061 | 0.1 | 0.9 | ok |
| SeqOneByOne:Bernoulli@0.2 | 50 | `~.` | wald | 0.0447 | 0.955 | -0.061 | 0.1 | 0.9 | ok |
| SeqOneByOne:Bernoulli@0.2 | 50 | `~1` | gradient | 0.0321 | 0.966 | 0.028 | 0.1 | 0.9 | ok |
| SeqOneByOne:Bernoulli@0.2 | 50 | `~1` | lik_ratio | 0.0372 | 0.963 | 0.028 | 0.1 | 0.9 | ok |
| SeqOneByOne:Bernoulli@0.2 | 50 | `~1` | score | 0.0567 | 0.941 | 0.028 | 0.1 | 0.9 | ok |
| SeqOneByOne:Bernoulli@0.2 | 50 | `~1` | wald | 0.0483 | 0.952 | 0.028 | 0.1 | 0.9 | ok |
| SeqOneByOne:SPBR@0.2 | 50 | `~.` | gradient | 0.0572 | 0.94 | -0.01 | 0.1 | 0.9 | ok |
| SeqOneByOne:SPBR@0.2 | 50 | `~.` | lik_ratio | 0.104 | 0.933 | -0.01 | 0.1 | 0.9 | ok |
| SeqOneByOne:SPBR@0.2 | 50 | `~.` | score | 0.0895 | 0.911 | -0.01 | 0.1 | 0.9 | ok |
| SeqOneByOne:SPBR@0.2 | 50 | `~.` | wald | 0.0264 | 0.974 | -0.01 | 0.1 | 0.9 | ok |
| SeqOneByOne:SPBR@0.2 | 50 | `~1` | gradient | 0.0436 | 0.954 | -0.0035 | 0.1 | 0.9 | ok |
| SeqOneByOne:SPBR@0.2 | 50 | `~1` | lik_ratio | 0.0498 | 0.95 | -0.0035 | 0.1 | 0.9 | ok |
| SeqOneByOne:SPBR@0.2 | 50 | `~1` | score | 0.0706 | 0.924 | -0.0035 | 0.1 | 0.9 | ok |
| SeqOneByOne:SPBR@0.2 | 50 | `~1` | wald | 0.0481 | 0.952 | -0.0035 | 0.1 | 0.9 | ok |

Fit warnings: 92 cell(s) where a model-changing warning occurs in more than the summary's share of rows (see [Fit warnings](warnings.md)).

| design | n | effect | formula | procedure | model-changing (rows / replicates) |
|---|---|---|---|---|---|
| Fixed:Bernoulli | 50 | null | `~.` | gradient | covariate_dropped (281/1000) |
| Fixed:Bernoulli | 200 | null | `~.` | gradient | covariate_dropped (54/1000) |
| Fixed:Bernoulli | 50 | null | `~.` | lik_ratio | covariate_dropped (281/1000) |
| Fixed:Bernoulli | 200 | null | `~.` | lik_ratio | covariate_dropped (54/1000) |
| Fixed:Bernoulli | 50 | null | `~.` | score | covariate_dropped (281/1000) |
| Fixed:Bernoulli | 200 | null | `~.` | score | covariate_dropped (54/1000) |
| Fixed:Bernoulli | 50 | null | `~.` | wald | covariate_dropped (281/1000) |
| Fixed:Bernoulli | 200 | null | `~.` | wald | covariate_dropped (54/1000) |
| Fixed:Bernoulli@0.2 | 50 | null | `~.` | gradient | covariate_dropped (310/1000) |
| Fixed:Bernoulli@0.2 | 200 | null | `~.` | gradient | covariate_dropped (56/1000) |
| Fixed:Bernoulli@0.2 | 50 | null | `~.` | lik_ratio | covariate_dropped (310/1000) |
| Fixed:Bernoulli@0.2 | 200 | null | `~.` | lik_ratio | covariate_dropped (56/1000) |
| Fixed:Bernoulli@0.2 | 50 | null | `~.` | score | covariate_dropped (310/1000) |
| Fixed:Bernoulli@0.2 | 200 | null | `~.` | score | covariate_dropped (56/1000) |
| Fixed:Bernoulli@0.2 | 50 | null | `~.` | wald | covariate_dropped (310/1000) |
| Fixed:Bernoulli@0.2 | 200 | null | `~.` | wald | covariate_dropped (56/1000) |
| Fixed:BinaryMatch | 50 | null | `~.` | gradient | covariate_dropped (308/1000) |
| Fixed:BinaryMatch | 50 | null | `~.` | lik_ratio | covariate_dropped (308/1000) |
| Fixed:BinaryMatch | 50 | null | `~.` | score | covariate_dropped (308/1000) |
| Fixed:BinaryMatch | 50 | null | `~.` | wald | covariate_dropped (308/1000) |
| Fixed:Blocking | 50 | null | `~.` | gradient | covariate_dropped (316/1000) |
| Fixed:Blocking | 200 | null | `~.` | gradient | covariate_dropped (51/1000) |
| Fixed:Blocking | 50 | null | `~.` | lik_ratio | covariate_dropped (316/1000) |
| Fixed:Blocking | 200 | null | `~.` | lik_ratio | covariate_dropped (51/1000) |
| Fixed:Blocking | 50 | null | `~.` | score | covariate_dropped (316/1000) |
| Fixed:Blocking | 200 | null | `~.` | score | covariate_dropped (51/1000) |
| Fixed:Blocking | 50 | null | `~.` | wald | covariate_dropped (316/1000) |
| Fixed:Blocking | 200 | null | `~.` | wald | covariate_dropped (51/1000) |
| Fixed:Blocking@0.2 | 50 | null | `~.` | gradient | covariate_dropped (295/1000) |
| Fixed:Blocking@0.2 | 200 | null | `~.` | gradient | covariate_dropped (55/1000) |
| Fixed:Blocking@0.2 | 50 | null | `~.` | lik_ratio | covariate_dropped (295/1000) |
| Fixed:Blocking@0.2 | 200 | null | `~.` | lik_ratio | covariate_dropped (55/1000) |
| Fixed:Blocking@0.2 | 50 | null | `~.` | score | covariate_dropped (295/1000) |
| Fixed:Blocking@0.2 | 200 | null | `~.` | score | covariate_dropped (55/1000) |
| Fixed:Blocking@0.2 | 50 | null | `~.` | wald | covariate_dropped (295/1000) |
| Fixed:Blocking@0.2 | 200 | null | `~.` | wald | covariate_dropped (55/1000) |
| Fixed:Greedy | 50 | null | `~.` | gradient | covariate_dropped (271/1000) |
| Fixed:Greedy | 50 | null | `~.` | lik_ratio | covariate_dropped (271/1000) |
| Fixed:Greedy | 50 | null | `~.` | score | covariate_dropped (271/1000) |
| Fixed:Greedy | 50 | null | `~.` | wald | covariate_dropped (271/1000) |
| Fixed:GreedyDOptimal | 50 | null | `~.` | gradient | covariate_dropped (271/1000) |
| Fixed:GreedyDOptimal | 50 | null | `~.` | lik_ratio | covariate_dropped (271/1000) |
| Fixed:GreedyDOptimal | 50 | null | `~.` | score | covariate_dropped (271/1000) |
| Fixed:GreedyDOptimal | 50 | null | `~.` | wald | covariate_dropped (271/1000) |
| Fixed:GreedyDOptimal@0.2 | 50 | null | `~.` | gradient | covariate_dropped (302/1000) |
| Fixed:GreedyDOptimal@0.2 | 50 | null | `~.` | lik_ratio | covariate_dropped (302/1000) |
| Fixed:GreedyDOptimal@0.2 | 50 | null | `~.` | score | covariate_dropped (302/1000) |
| Fixed:GreedyDOptimal@0.2 | 50 | null | `~.` | wald | covariate_dropped (302/1000) |
| Fixed:iBCRD | 50 | null | `~.` | gradient | covariate_dropped (298/1000) |
| Fixed:iBCRD | 50 | null | `~.` | lik_ratio | covariate_dropped (298/1000) |
| Fixed:iBCRD | 50 | null | `~.` | score | covariate_dropped (298/1000) |
| Fixed:iBCRD | 50 | null | `~.` | wald | covariate_dropped (298/1000) |
| Fixed:iBCRD@0.2 | 50 | null | `~.` | gradient | covariate_dropped (306/1000) |
| Fixed:iBCRD@0.2 | 50 | null | `~.` | lik_ratio | covariate_dropped (306/1000) |
| Fixed:iBCRD@0.2 | 50 | null | `~.` | score | covariate_dropped (306/1000) |
| Fixed:iBCRD@0.2 | 50 | null | `~.` | wald | covariate_dropped (306/1000) |
| Fixed:MatchingGreedyPairSwitching | 50 | null | `~.` | gradient | covariate_dropped (274/1000) |
| Fixed:MatchingGreedyPairSwitching | 50 | null | `~.` | lik_ratio | covariate_dropped (274/1000) |
| Fixed:MatchingGreedyPairSwitching | 50 | null | `~.` | score | covariate_dropped (274/1000) |
| Fixed:MatchingGreedyPairSwitching | 50 | null | `~.` | wald | covariate_dropped (274/1000) |
| Fixed:Optimal | 50 | null | `~.` | gradient | covariate_dropped (289/1000) |
| Fixed:Optimal | 50 | null | `~.` | lik_ratio | covariate_dropped (289/1000) |
| Fixed:Optimal | 50 | null | `~.` | score | covariate_dropped (289/1000) |
| Fixed:Optimal | 50 | null | `~.` | wald | covariate_dropped (289/1000) |
| Fixed:OptimalBlocks@0.2 | 50 | null | `~.` | gradient | covariate_dropped (326/1000) |
| Fixed:OptimalBlocks@0.2 | 50 | null | `~.` | lik_ratio | covariate_dropped (326/1000) |
| Fixed:OptimalBlocks@0.2 | 50 | null | `~.` | score | covariate_dropped (326/1000) |
| Fixed:OptimalBlocks@0.2 | 50 | null | `~.` | wald | covariate_dropped (326/1000) |
| Fixed:Rerandomization | 50 | null | `~.` | gradient | covariate_dropped (314/1000) |
| Fixed:Rerandomization | 200 | null | `~.` | gradient | covariate_dropped (51/1000) |
| Fixed:Rerandomization | 50 | null | `~.` | lik_ratio | covariate_dropped (314/1000) |
| Fixed:Rerandomization | 200 | null | `~.` | lik_ratio | covariate_dropped (51/1000) |
| Fixed:Rerandomization | 50 | null | `~.` | score | covariate_dropped (314/1000) |
| Fixed:Rerandomization | 200 | null | `~.` | score | covariate_dropped (51/1000) |
| Fixed:Rerandomization | 50 | null | `~.` | wald | covariate_dropped (314/1000) |
| Fixed:Rerandomization | 200 | null | `~.` | wald | covariate_dropped (51/1000) |
| Fixed:Rerandomization@0.2 | 50 | null | `~.` | gradient | covariate_dropped (293/1000) |
| Fixed:Rerandomization@0.2 | 50 | null | `~.` | lik_ratio | covariate_dropped (293/1000) |
| Fixed:Rerandomization@0.2 | 50 | null | `~.` | score | covariate_dropped (293/1000) |
| Fixed:Rerandomization@0.2 | 50 | null | `~.` | wald | covariate_dropped (293/1000) |
| real:cgd:DesignFixedBlocking | 128 | real_null | `~.` | gradient | covariate_dropped (500/500) |
| real:cgd:DesignFixedBlocking | 128 | real_null | `~.` | lik_ratio | covariate_dropped (500/500) |
| real:cgd:DesignFixedBlocking | 128 | real_null | `~.` | score | covariate_dropped (500/500) |
| real:cgd:DesignFixedBlocking | 128 | real_null | `~.` | wald | covariate_dropped (500/500) |
| SeqOneByOne:Bernoulli@0.2 | 50 | null | `~.` | gradient | covariate_dropped (320/1000) |
| SeqOneByOne:Bernoulli@0.2 | 50 | null | `~.` | lik_ratio | covariate_dropped (320/1000) |
| SeqOneByOne:Bernoulli@0.2 | 50 | null | `~.` | score | covariate_dropped (320/1000) |
| SeqOneByOne:Bernoulli@0.2 | 50 | null | `~.` | wald | covariate_dropped (320/1000) |
| SeqOneByOne:SPBR@0.2 | 50 | null | `~.` | gradient | covariate_dropped (279/1000) |
| SeqOneByOne:SPBR@0.2 | 50 | null | `~.` | lik_ratio | covariate_dropped (279/1000) |
| SeqOneByOne:SPBR@0.2 | 50 | null | `~.` | score | covariate_dropped (279/1000) |
| SeqOneByOne:SPBR@0.2 | 50 | null | `~.` | wald | covariate_dropped (279/1000) |

[← Campaign 2026-12-16-07f89a8a summary](README.md)
