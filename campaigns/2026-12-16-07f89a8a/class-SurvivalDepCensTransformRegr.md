[← Campaign 2026-12-16-07f89a8a summary](README.md)

# Class SurvivalDepCensTransformRegr

Part of the [Classes index](classes.md). Response type: survival. Status: null effect complete, power effects complete. Verdict: **pass**.

<picture><source media="(prefers-color-scheme: dark)" srcset="figures/class-SurvivalDepCensTransformRegr-dark.png"><img alt="SurvivalDepCensTransformRegr convergence of the error with n" src="figures/class-SurvivalDepCensTransformRegr.png"></picture>

Convergence verdicts (worst over designs, formulas and effects; provisional until the class is complete):

| procedure | metric | verdict |
|---|---|---|
| estimator | bias | slower |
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

Null effect: 792 cells (0 failing). Size, coverage and bias / SD against the level each is held to.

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
| Fixed:BinaryMatch | 200 | `~.` | gradient | 0.05 | 0.949 | -0.0052 | 0.0625 | 0.938 | ok |
| Fixed:BinaryMatch | 1000 | `~.` | gradient | 0.035 | 0.965 | 0.04 | 0.0525 | 0.948 | ok |
| Fixed:BinaryMatch | 50 | `~.` | lik_ratio | 0.109 | 0.924 | -0.036 | 0.1 | 0.9 | ok |
| Fixed:BinaryMatch | 200 | `~.` | lik_ratio | 0.0502 | 0.949 | -0.0052 | 0.0625 | 0.938 | ok |
| Fixed:BinaryMatch | 1000 | `~.` | lik_ratio | 0.035 | 0.965 | 0.04 | 0.0525 | 0.948 | ok |
| Fixed:BinaryMatch | 50 | `~.` | score | 0.0873 | 0.901 | -0.036 | 0.1 | 0.9 | ok |
| Fixed:BinaryMatch | 200 | `~.` | score | 0.052 | 0.947 | -0.0052 | 0.0625 | 0.938 | ok |
| Fixed:BinaryMatch | 1000 | `~.` | score | 0.035 | 0.965 | 0.04 | 0.0525 | 0.948 | ok |
| Fixed:BinaryMatch | 50 | `~.` | wald | 0.0148 | 0.985 | -0.036 | 0.1 | 0.9 | ok |
| Fixed:BinaryMatch | 200 | `~.` | wald | 0.0449 | 0.955 | -0.0052 | 0.0625 | 0.938 | ok |
| Fixed:BinaryMatch | 1000 | `~.` | wald | 0.035 | 0.965 | 0.04 | 0.0525 | 0.948 | ok |
| Fixed:BinaryMatch | 50 | `~1` | gradient | 0.0239 | 0.975 | -0.058 | 0.1 | 0.9 | ok |
| Fixed:BinaryMatch | 200 | `~1` | gradient | 0.028 | 0.972 | -0.0082 | 0.0625 | 0.938 | ok |
| Fixed:BinaryMatch | 1000 | `~1` | gradient | 0.01 | 0.99 | 0.037 | 0.0525 | 0.948 | ok |
| Fixed:BinaryMatch | 50 | `~1` | lik_ratio | 0.0265 | 0.974 | -0.058 | 0.1 | 0.9 | ok |
| Fixed:BinaryMatch | 200 | `~1` | lik_ratio | 0.028 | 0.972 | -0.0082 | 0.0625 | 0.938 | ok |
| Fixed:BinaryMatch | 1000 | `~1` | lik_ratio | 0.01 | 0.99 | 0.037 | 0.0525 | 0.948 | ok |
| Fixed:BinaryMatch | 50 | `~1` | score | 0.0434 | 0.957 | -0.058 | 0.1 | 0.9 | ok |
| Fixed:BinaryMatch | 200 | `~1` | score | 0.032 | 0.968 | -0.0082 | 0.0625 | 0.938 | ok |
| Fixed:BinaryMatch | 1000 | `~1` | score | 0.011 | 0.989 | 0.037 | 0.0525 | 0.948 | ok |
| Fixed:BinaryMatch | 50 | `~1` | wald | 0.0271 | 0.973 | -0.058 | 0.1 | 0.9 | ok |
| Fixed:BinaryMatch | 200 | `~1` | wald | 0.044 | 0.956 | -0.0082 | 0.0625 | 0.938 | ok |
| Fixed:BinaryMatch | 1000 | `~1` | wald | 0.032 | 0.968 | 0.037 | 0.0525 | 0.948 | ok |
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
| Fixed:Greedy | 200 | `~.` | gradient | 0.057 | 0.943 | -0.0022 | 0.0625 | 0.938 | ok |
| Fixed:Greedy | 1000 | `~.` | gradient | 0.069 | 0.931 | -0.042 | 0.0525 | 0.948 | ok |
| Fixed:Greedy | 50 | `~.` | lik_ratio | 0.0931 | 0.94 | -0.0028 | 0.1 | 0.9 | ok |
| Fixed:Greedy | 200 | `~.` | lik_ratio | 0.0605 | 0.941 | -0.0022 | 0.0625 | 0.938 | ok |
| Fixed:Greedy | 1000 | `~.` | lik_ratio | 0.069 | 0.931 | -0.042 | 0.0525 | 0.948 | ok |
| Fixed:Greedy | 50 | `~.` | score | 0.0793 | 0.917 | -0.0028 | 0.1 | 0.9 | ok |
| Fixed:Greedy | 200 | `~.` | score | 0.063 | 0.937 | -0.0022 | 0.0625 | 0.938 | ok |
| Fixed:Greedy | 1000 | `~.` | score | 0.071 | 0.929 | -0.042 | 0.05 | 0.95 | ok |
| Fixed:Greedy | 50 | `~.` | wald | 0.0263 | 0.974 | -0.0028 | 0.1 | 0.9 | ok |
| Fixed:Greedy | 200 | `~.` | wald | 0.0459 | 0.954 | -0.0022 | 0.0625 | 0.938 | ok |
| Fixed:Greedy | 1000 | `~.` | wald | 0.069 | 0.931 | -0.042 | 0.0525 | 0.948 | ok |
| Fixed:Greedy | 50 | `~1` | gradient | 0.0211 | 0.979 | 0.026 | 0.1 | 0.9 | ok |
| Fixed:Greedy | 200 | `~1` | gradient | 0.028 | 0.972 | 0.00042 | 0.0625 | 0.938 | ok |
| Fixed:Greedy | 1000 | `~1` | gradient | 0.031 | 0.969 | -0.064 | 0.0525 | 0.948 | ok |
| Fixed:Greedy | 50 | `~1` | lik_ratio | 0.0249 | 0.977 | 0.026 | 0.1 | 0.9 | ok |
| Fixed:Greedy | 200 | `~1` | lik_ratio | 0.029 | 0.971 | 0.00042 | 0.0625 | 0.938 | ok |
| Fixed:Greedy | 1000 | `~1` | lik_ratio | 0.031 | 0.969 | -0.064 | 0.0525 | 0.948 | ok |
| Fixed:Greedy | 50 | `~1` | score | 0.0345 | 0.967 | 0.026 | 0.1 | 0.9 | ok |
| Fixed:Greedy | 200 | `~1` | score | 0.032 | 0.968 | 0.00042 | 0.0625 | 0.938 | ok |
| Fixed:Greedy | 1000 | `~1` | score | 0.031 | 0.969 | -0.064 | 0.0525 | 0.948 | ok |
| Fixed:Greedy | 50 | `~1` | wald | 0.0126 | 0.987 | 0.026 | 0.1 | 0.9 | ok |
| Fixed:Greedy | 200 | `~1` | wald | 0.024 | 0.976 | 0.00042 | 0.0625 | 0.938 | ok |
| Fixed:Greedy | 1000 | `~1` | wald | 0.031 | 0.969 | -0.064 | 0.0525 | 0.948 | ok |
| Fixed:Greedy@0.2 | 50 | `~.` | gradient | 0.066 | 0.929 | -0.031 | 0.1 | 0.9 | ok |
| Fixed:Greedy@0.2 | 200 | `~.` | gradient | 0.062 | 0.937 | -0.0069 | 0.0625 | 0.938 | ok |
| Fixed:Greedy@0.2 | 1000 | `~.` | gradient | 0.063 | 0.937 | -0.004 | 0.0525 | 0.948 | ok |
| Fixed:Greedy@0.2 | 50 | `~.` | lik_ratio | 0.103 | 0.927 | -0.031 | 0.1 | 0.9 | ok |
| Fixed:Greedy@0.2 | 200 | `~.` | lik_ratio | 0.0672 | 0.933 | -0.0069 | 0.0625 | 0.938 | ok |
| Fixed:Greedy@0.2 | 1000 | `~.` | lik_ratio | 0.063 | 0.937 | -0.004 | 0.0525 | 0.95 | ok |
| Fixed:Greedy@0.2 | 50 | `~.` | score | 0.0863 | 0.907 | -0.031 | 0.1 | 0.9 | ok |
| Fixed:Greedy@0.2 | 200 | `~.` | score | 0.069 | 0.93 | -0.0069 | 0.0625 | 0.938 | ok |
| Fixed:Greedy@0.2 | 1000 | `~.` | score | 0.064 | 0.936 | -0.004 | 0.05 | 0.948 | ok |
| Fixed:Greedy@0.2 | 50 | `~.` | wald | 0.0446 | 0.955 | -0.031 | 0.1 | 0.9 | ok |
| Fixed:Greedy@0.2 | 200 | `~.` | wald | 0.0589 | 0.941 | -0.0069 | 0.0625 | 0.938 | ok |
| Fixed:Greedy@0.2 | 1000 | `~.` | wald | 0.059 | 0.941 | -0.004 | 0.0525 | 0.948 | ok |
| Fixed:Greedy@0.2 | 50 | `~1` | gradient | 0.0198 | 0.977 | -0.021 | 0.1 | 0.9 | ok |
| Fixed:Greedy@0.2 | 200 | `~1` | gradient | 0.026 | 0.974 | -0.0012 | 0.0625 | 0.938 | ok |
| Fixed:Greedy@0.2 | 1000 | `~1` | gradient | 0.026 | 0.974 | -0.038 | 0.0525 | 0.948 | ok |
| Fixed:Greedy@0.2 | 50 | `~1` | lik_ratio | 0.0235 | 0.976 | -0.021 | 0.1 | 0.9 | ok |
| Fixed:Greedy@0.2 | 200 | `~1` | lik_ratio | 0.027 | 0.973 | -0.0012 | 0.0625 | 0.938 | ok |
| Fixed:Greedy@0.2 | 1000 | `~1` | lik_ratio | 0.026 | 0.974 | -0.038 | 0.0525 | 0.948 | ok |
| Fixed:Greedy@0.2 | 50 | `~1` | score | 0.0331 | 0.965 | -0.021 | 0.1 | 0.9 | ok |
| Fixed:Greedy@0.2 | 200 | `~1` | score | 0.031 | 0.969 | -0.0012 | 0.0625 | 0.938 | ok |
| Fixed:Greedy@0.2 | 1000 | `~1` | score | 0.026 | 0.974 | -0.038 | 0.0525 | 0.948 | ok |
| Fixed:Greedy@0.2 | 50 | `~1` | wald | 0.0272 | 0.973 | -0.021 | 0.1 | 0.9 | ok |
| Fixed:Greedy@0.2 | 200 | `~1` | wald | 0.024 | 0.976 | -0.0012 | 0.0625 | 0.938 | ok |
| Fixed:Greedy@0.2 | 1000 | `~1` | wald | 0.025 | 0.975 | -0.038 | 0.0525 | 0.948 | ok |
| Fixed:GreedyDOptimal | 50 | `~.` | gradient | 0.0501 | 0.945 | -0.0028 | 0.1 | 0.9 | ok |
| Fixed:GreedyDOptimal | 200 | `~.` | gradient | 0.057 | 0.943 | -0.0022 | 0.0625 | 0.938 | ok |
| Fixed:GreedyDOptimal | 1000 | `~.` | gradient | 0.072 | 0.928 | -0.045 | 0.0525 | 0.948 | ok |
| Fixed:GreedyDOptimal | 50 | `~.` | lik_ratio | 0.0931 | 0.94 | -0.0028 | 0.1 | 0.9 | ok |
| Fixed:GreedyDOptimal | 200 | `~.` | lik_ratio | 0.0605 | 0.941 | -0.0022 | 0.0625 | 0.938 | ok |
| Fixed:GreedyDOptimal | 1000 | `~.` | lik_ratio | 0.073 | 0.927 | -0.045 | 0.0525 | 0.948 | ok |
| Fixed:GreedyDOptimal | 50 | `~.` | score | 0.0793 | 0.917 | -0.0028 | 0.1 | 0.9 | ok |
| Fixed:GreedyDOptimal | 200 | `~.` | score | 0.063 | 0.937 | -0.0022 | 0.0625 | 0.938 | ok |
| Fixed:GreedyDOptimal | 1000 | `~.` | score | 0.075 | 0.925 | -0.045 | 0.05 | 0.95 | ok |
| Fixed:GreedyDOptimal | 50 | `~.` | wald | 0.0263 | 0.974 | -0.0028 | 0.1 | 0.9 | ok |
| Fixed:GreedyDOptimal | 200 | `~.` | wald | 0.0459 | 0.954 | -0.0022 | 0.0625 | 0.938 | ok |
| Fixed:GreedyDOptimal | 1000 | `~.` | wald | 0.072 | 0.928 | -0.045 | 0.0525 | 0.948 | ok |
| Fixed:GreedyDOptimal | 50 | `~1` | gradient | 0.0211 | 0.979 | 0.026 | 0.1 | 0.9 | ok |
| Fixed:GreedyDOptimal | 200 | `~1` | gradient | 0.028 | 0.972 | 0.00012 | 0.0625 | 0.938 | ok |
| Fixed:GreedyDOptimal | 1000 | `~1` | gradient | 0.028 | 0.972 | -0.067 | 0.0525 | 0.948 | ok |
| Fixed:GreedyDOptimal | 50 | `~1` | lik_ratio | 0.0249 | 0.977 | 0.026 | 0.1 | 0.9 | ok |
| Fixed:GreedyDOptimal | 200 | `~1` | lik_ratio | 0.029 | 0.971 | 0.00012 | 0.0625 | 0.938 | ok |
| Fixed:GreedyDOptimal | 1000 | `~1` | lik_ratio | 0.028 | 0.972 | -0.067 | 0.0525 | 0.948 | ok |
| Fixed:GreedyDOptimal | 50 | `~1` | score | 0.0345 | 0.967 | 0.026 | 0.1 | 0.9 | ok |
| Fixed:GreedyDOptimal | 200 | `~1` | score | 0.032 | 0.968 | 0.00012 | 0.0625 | 0.938 | ok |
| Fixed:GreedyDOptimal | 1000 | `~1` | score | 0.028 | 0.972 | -0.067 | 0.0525 | 0.948 | ok |
| Fixed:GreedyDOptimal | 50 | `~1` | wald | 0.0126 | 0.987 | 0.026 | 0.1 | 0.9 | ok |
| Fixed:GreedyDOptimal | 200 | `~1` | wald | 0.024 | 0.976 | 0.00012 | 0.0625 | 0.938 | ok |
| Fixed:GreedyDOptimal | 1000 | `~1` | wald | 0.028 | 0.972 | -0.067 | 0.0525 | 0.948 | ok |
| Fixed:GreedyDOptimal@0.2 | 50 | `~.` | gradient | 0.066 | 0.929 | -0.031 | 0.1 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 200 | `~.` | gradient | 0.062 | 0.937 | -0.0061 | 0.0625 | 0.938 | ok |
| Fixed:GreedyDOptimal@0.2 | 1000 | `~.` | gradient | 0.07 | 0.93 | -0.00075 | 0.05 | 0.95 | ok |
| Fixed:GreedyDOptimal@0.2 | 50 | `~.` | lik_ratio | 0.103 | 0.927 | -0.031 | 0.1 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 200 | `~.` | lik_ratio | 0.0672 | 0.933 | -0.0061 | 0.0625 | 0.938 | ok |
| Fixed:GreedyDOptimal@0.2 | 1000 | `~.` | lik_ratio | 0.07 | 0.93 | -0.00075 | 0.0525 | 0.95 | ok |
| Fixed:GreedyDOptimal@0.2 | 50 | `~.` | score | 0.0863 | 0.907 | -0.031 | 0.1 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 200 | `~.` | score | 0.069 | 0.93 | -0.0061 | 0.0625 | 0.938 | ok |
| Fixed:GreedyDOptimal@0.2 | 1000 | `~.` | score | 0.073 | 0.927 | -0.00075 | 0.05 | 0.95 | ok |
| Fixed:GreedyDOptimal@0.2 | 50 | `~.` | wald | 0.0446 | 0.955 | -0.031 | 0.1 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 200 | `~.` | wald | 0.0589 | 0.941 | -0.0061 | 0.0625 | 0.938 | ok |
| Fixed:GreedyDOptimal@0.2 | 1000 | `~.` | wald | 0.069 | 0.931 | -0.00075 | 0.0525 | 0.948 | ok |
| Fixed:GreedyDOptimal@0.2 | 50 | `~1` | gradient | 0.0198 | 0.977 | -0.021 | 0.1 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 200 | `~1` | gradient | 0.026 | 0.974 | -0.000086 | 0.0625 | 0.938 | ok |
| Fixed:GreedyDOptimal@0.2 | 1000 | `~1` | gradient | 0.025 | 0.975 | -0.036 | 0.0525 | 0.948 | ok |
| Fixed:GreedyDOptimal@0.2 | 50 | `~1` | lik_ratio | 0.0235 | 0.976 | -0.021 | 0.1 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 200 | `~1` | lik_ratio | 0.027 | 0.973 | -0.000086 | 0.0625 | 0.938 | ok |
| Fixed:GreedyDOptimal@0.2 | 1000 | `~1` | lik_ratio | 0.025 | 0.975 | -0.036 | 0.0525 | 0.948 | ok |
| Fixed:GreedyDOptimal@0.2 | 50 | `~1` | score | 0.0331 | 0.965 | -0.021 | 0.1 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 200 | `~1` | score | 0.031 | 0.969 | -0.000086 | 0.0625 | 0.938 | ok |
| Fixed:GreedyDOptimal@0.2 | 1000 | `~1` | score | 0.025 | 0.975 | -0.036 | 0.0525 | 0.948 | ok |
| Fixed:GreedyDOptimal@0.2 | 50 | `~1` | wald | 0.0272 | 0.973 | -0.021 | 0.1 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 200 | `~1` | wald | 0.025 | 0.975 | -0.000086 | 0.0625 | 0.938 | ok |
| Fixed:GreedyDOptimal@0.2 | 1000 | `~1` | wald | 0.025 | 0.975 | -0.036 | 0.0525 | 0.948 | ok |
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
| Fixed:Optimal@0.2 | 50 | `~.` | gradient | 0.079 | 0.912 | -0.046 | 0.1 | 0.9 | ok |
| Fixed:Optimal@0.2 | 200 | `~.` | gradient | 0.064 | 0.935 | -0.061 | 0.0625 | 0.938 | ok |
| Fixed:Optimal@0.2 | 1000 | `~.` | gradient | 0.053 | 0.947 | -0.035 | 0.0525 | 0.948 | ok |
| Fixed:Optimal@0.2 | 50 | `~.` | lik_ratio | 0.116 | 0.9 | -0.046 | 0.1 | 0.9 | ok |
| Fixed:Optimal@0.2 | 200 | `~.` | lik_ratio | 0.0632 | 0.935 | -0.061 | 0.0625 | 0.938 | ok |
| Fixed:Optimal@0.2 | 1000 | `~.` | lik_ratio | 0.056 | 0.944 | -0.035 | 0.0525 | 0.948 | ok |
| Fixed:Optimal@0.2 | 50 | `~.` | score | 0.107 | 0.886 | -0.046 | 0.1 | 0.9 | ok |
| Fixed:Optimal@0.2 | 200 | `~.` | score | 0.071 | 0.927 | -0.061 | 0.0625 | 0.938 | ok |
| Fixed:Optimal@0.2 | 1000 | `~.` | score | 0.058 | 0.942 | -0.035 | 0.0525 | 0.948 | ok |
| Fixed:Optimal@0.2 | 50 | `~.` | wald | 0.0622 | 0.938 | -0.046 | 0.1 | 0.9 | ok |
| Fixed:Optimal@0.2 | 200 | `~.` | wald | 0.0561 | 0.944 | -0.061 | 0.0625 | 0.938 | ok |
| Fixed:Optimal@0.2 | 1000 | `~.` | wald | 0.056 | 0.944 | -0.035 | 0.0525 | 0.948 | ok |
| Fixed:Optimal@0.2 | 50 | `~1` | gradient | 0.0256 | 0.973 | -0.03 | 0.1 | 0.9 | ok |
| Fixed:Optimal@0.2 | 200 | `~1` | gradient | 0.027 | 0.973 | -0.031 | 0.0625 | 0.938 | ok |
| Fixed:Optimal@0.2 | 1000 | `~1` | gradient | 0.023 | 0.977 | -0.026 | 0.0525 | 0.948 | ok |
| Fixed:Optimal@0.2 | 50 | `~1` | lik_ratio | 0.0293 | 0.971 | -0.03 | 0.1 | 0.9 | ok |
| Fixed:Optimal@0.2 | 200 | `~1` | lik_ratio | 0.027 | 0.973 | -0.031 | 0.0625 | 0.938 | ok |
| Fixed:Optimal@0.2 | 1000 | `~1` | lik_ratio | 0.023 | 0.977 | -0.026 | 0.0525 | 0.948 | ok |
| Fixed:Optimal@0.2 | 50 | `~1` | score | 0.0513 | 0.95 | -0.03 | 0.1 | 0.9 | ok |
| Fixed:Optimal@0.2 | 200 | `~1` | score | 0.029 | 0.971 | -0.031 | 0.0625 | 0.938 | ok |
| Fixed:Optimal@0.2 | 1000 | `~1` | score | 0.023 | 0.977 | -0.026 | 0.0525 | 0.948 | ok |
| Fixed:Optimal@0.2 | 50 | `~1` | wald | 0.0355 | 0.964 | -0.03 | 0.1 | 0.9 | ok |
| Fixed:Optimal@0.2 | 200 | `~1` | wald | 0.022 | 0.978 | -0.031 | 0.0625 | 0.938 | ok |
| Fixed:Optimal@0.2 | 1000 | `~1` | wald | 0.023 | 0.977 | -0.026 | 0.0525 | 0.948 | ok |
| Fixed:OptimalBlocks | 50 | `~.` | gradient | 0.048 | 0.947 | 0.029 | 0.1 | 0.9 | ok |
| Fixed:OptimalBlocks | 200 | `~.` | gradient | 0.05 | 0.949 | 0.047 | 0.0625 | 0.938 | ok |
| Fixed:OptimalBlocks | 1000 | `~.` | gradient | 0.052 | 0.948 | -0.0067 | 0.0525 | 0.948 | ok |
| Fixed:OptimalBlocks | 50 | `~.` | lik_ratio | 0.0921 | 0.937 | 0.029 | 0.1 | 0.9 | ok |
| Fixed:OptimalBlocks | 200 | `~.` | lik_ratio | 0.0524 | 0.947 | 0.047 | 0.0625 | 0.938 | ok |
| Fixed:OptimalBlocks | 1000 | `~.` | lik_ratio | 0.052 | 0.948 | -0.0067 | 0.0525 | 0.948 | ok |
| Fixed:OptimalBlocks | 50 | `~.` | score | 0.0671 | 0.923 | 0.029 | 0.1 | 0.9 | ok |
| Fixed:OptimalBlocks | 200 | `~.` | score | 0.056 | 0.944 | 0.047 | 0.0625 | 0.938 | ok |
| Fixed:OptimalBlocks | 1000 | `~.` | score | 0.052 | 0.948 | -0.0067 | 0.0525 | 0.948 | ok |
| Fixed:OptimalBlocks | 50 | `~.` | wald | 0.0235 | 0.976 | 0.029 | 0.1 | 0.9 | ok |
| Fixed:OptimalBlocks | 200 | `~.` | wald | 0.0479 | 0.952 | 0.047 | 0.0625 | 0.938 | ok |
| Fixed:OptimalBlocks | 1000 | `~.` | wald | 0.052 | 0.948 | -0.0067 | 0.0525 | 0.948 | ok |
| Fixed:OptimalBlocks | 50 | `~1` | gradient | 0.0411 | 0.958 | 0.0033 | 0.1 | 0.9 | ok |
| Fixed:OptimalBlocks | 200 | `~1` | gradient | 0.032 | 0.968 | 0.051 | 0.0625 | 0.938 | ok |
| Fixed:OptimalBlocks | 1000 | `~1` | gradient | 0.031 | 0.969 | -0.0025 | 0.0525 | 0.948 | ok |
| Fixed:OptimalBlocks | 50 | `~1` | lik_ratio | 0.0429 | 0.956 | 0.0033 | 0.1 | 0.9 | ok |
| Fixed:OptimalBlocks | 200 | `~1` | lik_ratio | 0.033 | 0.967 | 0.051 | 0.0625 | 0.938 | ok |
| Fixed:OptimalBlocks | 1000 | `~1` | lik_ratio | 0.031 | 0.969 | -0.0025 | 0.0525 | 0.948 | ok |
| Fixed:OptimalBlocks | 50 | `~1` | score | 0.0512 | 0.947 | 0.0033 | 0.1 | 0.9 | ok |
| Fixed:OptimalBlocks | 200 | `~1` | score | 0.038 | 0.962 | 0.051 | 0.0625 | 0.938 | ok |
| Fixed:OptimalBlocks | 1000 | `~1` | score | 0.032 | 0.968 | -0.0025 | 0.0525 | 0.948 | ok |
| Fixed:OptimalBlocks | 50 | `~1` | wald | 0.0299 | 0.97 | 0.0033 | 0.1 | 0.9 | ok |
| Fixed:OptimalBlocks | 200 | `~1` | wald | 0.028 | 0.972 | 0.051 | 0.0625 | 0.938 | ok |
| Fixed:OptimalBlocks | 1000 | `~1` | wald | 0.031 | 0.969 | -0.0025 | 0.0525 | 0.948 | ok |
| Fixed:OptimalBlocks@0.2 | 50 | `~.` | gradient | 0.0661 | 0.929 | -0.03 | 0.1 | 0.9 | ok |
| Fixed:OptimalBlocks@0.2 | 200 | `~.` | gradient | 0.059 | 0.941 | 0.0034 | 0.0625 | 0.938 | ok |
| Fixed:OptimalBlocks@0.2 | 1000 | `~.` | gradient | 0.051 | 0.949 | -0.0086 | 0.0525 | 0.948 | ok |
| Fixed:OptimalBlocks@0.2 | 50 | `~.` | lik_ratio | 0.107 | 0.923 | -0.03 | 0.1 | 0.9 | ok |
| Fixed:OptimalBlocks@0.2 | 200 | `~.` | lik_ratio | 0.0603 | 0.941 | 0.0034 | 0.0625 | 0.938 | ok |
| Fixed:OptimalBlocks@0.2 | 1000 | `~.` | lik_ratio | 0.051 | 0.949 | -0.0086 | 0.0525 | 0.948 | ok |
| Fixed:OptimalBlocks@0.2 | 50 | `~.` | score | 0.0892 | 0.905 | -0.03 | 0.1 | 0.9 | ok |
| Fixed:OptimalBlocks@0.2 | 200 | `~.` | score | 0.066 | 0.934 | 0.0034 | 0.0625 | 0.938 | ok |
| Fixed:OptimalBlocks@0.2 | 1000 | `~.` | score | 0.054 | 0.946 | -0.0086 | 0.0525 | 0.948 | ok |
| Fixed:OptimalBlocks@0.2 | 50 | `~.` | wald | 0.0417 | 0.958 | -0.03 | 0.1 | 0.9 | ok |
| Fixed:OptimalBlocks@0.2 | 200 | `~.` | wald | 0.0544 | 0.946 | 0.0034 | 0.0625 | 0.938 | ok |
| Fixed:OptimalBlocks@0.2 | 1000 | `~.` | wald | 0.052 | 0.948 | -0.0086 | 0.0525 | 0.948 | ok |
| Fixed:OptimalBlocks@0.2 | 50 | `~1` | gradient | 0.0256 | 0.974 | 0.013 | 0.1 | 0.9 | ok |
| Fixed:OptimalBlocks@0.2 | 200 | `~1` | gradient | 0.029 | 0.971 | -0.0065 | 0.0625 | 0.938 | ok |
| Fixed:OptimalBlocks@0.2 | 1000 | `~1` | gradient | 0.031 | 0.969 | -0.0057 | 0.0525 | 0.948 | ok |
| Fixed:OptimalBlocks@0.2 | 50 | `~1` | lik_ratio | 0.0304 | 0.97 | 0.013 | 0.1 | 0.9 | ok |
| Fixed:OptimalBlocks@0.2 | 200 | `~1` | lik_ratio | 0.03 | 0.97 | -0.0065 | 0.0625 | 0.938 | ok |
| Fixed:OptimalBlocks@0.2 | 1000 | `~1` | lik_ratio | 0.032 | 0.968 | -0.0057 | 0.0525 | 0.948 | ok |
| Fixed:OptimalBlocks@0.2 | 50 | `~1` | score | 0.0547 | 0.948 | 0.013 | 0.1 | 0.9 | ok |
| Fixed:OptimalBlocks@0.2 | 200 | `~1` | score | 0.035 | 0.965 | -0.0065 | 0.0625 | 0.938 | ok |
| Fixed:OptimalBlocks@0.2 | 1000 | `~1` | score | 0.033 | 0.967 | -0.0057 | 0.0525 | 0.948 | ok |
| Fixed:OptimalBlocks@0.2 | 50 | `~1` | wald | 0.0418 | 0.958 | 0.013 | 0.1 | 0.9 | ok |
| Fixed:OptimalBlocks@0.2 | 200 | `~1` | wald | 0.0341 | 0.966 | -0.0065 | 0.0625 | 0.938 | ok |
| Fixed:OptimalBlocks@0.2 | 1000 | `~1` | wald | 0.032 | 0.968 | -0.0057 | 0.0525 | 0.948 | ok |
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
| SeqOneByOne:Atkinson | 50 | `~.` | gradient | 0.0611 | 0.931 | -0.056 | 0.1 | 0.9 | ok |
| SeqOneByOne:Atkinson | 200 | `~.` | gradient | 0.047 | 0.953 | 0.049 | 0.0625 | 0.938 | ok |
| SeqOneByOne:Atkinson | 1000 | `~.` | gradient | 0.054 | 0.946 | -0.013 | 0.0525 | 0.948 | ok |
| SeqOneByOne:Atkinson | 50 | `~.` | lik_ratio | 0.0981 | 0.927 | -0.056 | 0.1 | 0.9 | ok |
| SeqOneByOne:Atkinson | 200 | `~.` | lik_ratio | 0.0492 | 0.953 | 0.049 | 0.0625 | 0.938 | ok |
| SeqOneByOne:Atkinson | 1000 | `~.` | lik_ratio | 0.054 | 0.946 | -0.013 | 0.0525 | 0.948 | ok |
| SeqOneByOne:Atkinson | 50 | `~.` | score | 0.0895 | 0.906 | -0.056 | 0.1 | 0.9 | ok |
| SeqOneByOne:Atkinson | 200 | `~.` | score | 0.052 | 0.948 | 0.049 | 0.0625 | 0.938 | ok |
| SeqOneByOne:Atkinson | 1000 | `~.` | score | 0.056 | 0.944 | -0.013 | 0.0525 | 0.948 | ok |
| SeqOneByOne:Atkinson | 50 | `~.` | wald | 0.0263 | 0.974 | -0.056 | 0.1 | 0.9 | ok |
| SeqOneByOne:Atkinson | 200 | `~.` | wald | 0.035 | 0.965 | 0.049 | 0.0625 | 0.938 | ok |
| SeqOneByOne:Atkinson | 1000 | `~.` | wald | 0.052 | 0.948 | -0.013 | 0.0525 | 0.948 | ok |
| SeqOneByOne:Atkinson | 50 | `~1` | gradient | 0.0311 | 0.967 | -0.078 | 0.1 | 0.9 | ok |
| SeqOneByOne:Atkinson | 200 | `~1` | gradient | 0.025 | 0.975 | 0.037 | 0.0625 | 0.938 | ok |
| SeqOneByOne:Atkinson | 1000 | `~1` | gradient | 0.026 | 0.974 | 0.0082 | 0.0525 | 0.948 | ok |
| SeqOneByOne:Atkinson | 50 | `~1` | lik_ratio | 0.0359 | 0.966 | -0.078 | 0.1 | 0.9 | ok |
| SeqOneByOne:Atkinson | 200 | `~1` | lik_ratio | 0.025 | 0.975 | 0.037 | 0.0625 | 0.938 | ok |
| SeqOneByOne:Atkinson | 1000 | `~1` | lik_ratio | 0.026 | 0.974 | 0.0082 | 0.0525 | 0.948 | ok |
| SeqOneByOne:Atkinson | 50 | `~1` | score | 0.049 | 0.952 | -0.078 | 0.1 | 0.9 | ok |
| SeqOneByOne:Atkinson | 200 | `~1` | score | 0.026 | 0.974 | 0.037 | 0.0625 | 0.938 | ok |
| SeqOneByOne:Atkinson | 1000 | `~1` | score | 0.028 | 0.972 | 0.0082 | 0.0525 | 0.948 | ok |
| SeqOneByOne:Atkinson | 50 | `~1` | wald | 0.019 | 0.981 | -0.078 | 0.1 | 0.9 | ok |
| SeqOneByOne:Atkinson | 200 | `~1` | wald | 0.023 | 0.977 | 0.037 | 0.0625 | 0.938 | ok |
| SeqOneByOne:Atkinson | 1000 | `~1` | wald | 0.026 | 0.974 | 0.0082 | 0.0525 | 0.948 | ok |
| SeqOneByOne:Bernoulli | 50 | `~.` | gradient | 0.069 | 0.924 | 0.0045 | 0.1 | 0.9 | ok |
| SeqOneByOne:Bernoulli | 200 | `~.` | gradient | 0.05 | 0.95 | 0.025 | 0.0625 | 0.938 | ok |
| SeqOneByOne:Bernoulli | 1000 | `~.` | gradient | 0.046 | 0.954 | -0.036 | 0.0525 | 0.948 | ok |
| SeqOneByOne:Bernoulli | 50 | `~.` | lik_ratio | 0.106 | 0.918 | 0.0045 | 0.1 | 0.9 | ok |
| SeqOneByOne:Bernoulli | 200 | `~.` | lik_ratio | 0.0542 | 0.949 | 0.025 | 0.0625 | 0.938 | ok |
| SeqOneByOne:Bernoulli | 1000 | `~.` | lik_ratio | 0.046 | 0.954 | -0.036 | 0.0525 | 0.948 | ok |
| SeqOneByOne:Bernoulli | 50 | `~.` | score | 0.0922 | 0.898 | 0.0045 | 0.1 | 0.9 | ok |
| SeqOneByOne:Bernoulli | 200 | `~.` | score | 0.053 | 0.947 | 0.025 | 0.0625 | 0.938 | ok |
| SeqOneByOne:Bernoulli | 1000 | `~.` | score | 0.049 | 0.951 | -0.036 | 0.0525 | 0.948 | ok |
| SeqOneByOne:Bernoulli | 50 | `~.` | wald | 0.0381 | 0.962 | 0.0045 | 0.1 | 0.9 | ok |
| SeqOneByOne:Bernoulli | 200 | `~.` | wald | 0.0417 | 0.958 | 0.025 | 0.0625 | 0.938 | ok |
| SeqOneByOne:Bernoulli | 1000 | `~.` | wald | 0.044 | 0.956 | -0.036 | 0.0525 | 0.948 | ok |
| SeqOneByOne:Bernoulli | 50 | `~1` | gradient | 0.0493 | 0.948 | 0.023 | 0.1 | 0.9 | ok |
| SeqOneByOne:Bernoulli | 200 | `~1` | gradient | 0.0501 | 0.95 | 0.028 | 0.0625 | 0.938 | ok |
| SeqOneByOne:Bernoulli | 1000 | `~1` | gradient | 0.051 | 0.949 | -0.039 | 0.0525 | 0.948 | ok |
| SeqOneByOne:Bernoulli | 50 | `~1` | lik_ratio | 0.0568 | 0.941 | 0.023 | 0.1 | 0.9 | ok |
| SeqOneByOne:Bernoulli | 200 | `~1` | lik_ratio | 0.0531 | 0.947 | 0.028 | 0.0625 | 0.938 | ok |
| SeqOneByOne:Bernoulli | 1000 | `~1` | lik_ratio | 0.051 | 0.949 | -0.039 | 0.0525 | 0.948 | ok |
| SeqOneByOne:Bernoulli | 50 | `~1` | score | 0.0697 | 0.927 | 0.023 | 0.1 | 0.9 | ok |
| SeqOneByOne:Bernoulli | 200 | `~1` | score | 0.0571 | 0.943 | 0.028 | 0.0625 | 0.938 | ok |
| SeqOneByOne:Bernoulli | 1000 | `~1` | score | 0.051 | 0.949 | -0.039 | 0.0525 | 0.948 | ok |
| SeqOneByOne:Bernoulli | 50 | `~1` | wald | 0.0416 | 0.958 | 0.023 | 0.1 | 0.9 | ok |
| SeqOneByOne:Bernoulli | 200 | `~1` | wald | 0.0451 | 0.955 | 0.028 | 0.0625 | 0.938 | ok |
| SeqOneByOne:Bernoulli | 1000 | `~1` | wald | 0.051 | 0.949 | -0.039 | 0.0525 | 0.948 | ok |
| SeqOneByOne:Bernoulli@0.2 | 50 | `~.` | gradient | 0.0691 | 0.931 | -0.061 | 0.1 | 0.9 | ok |
| SeqOneByOne:Bernoulli@0.2 | 200 | `~.` | gradient | 0.064 | 0.935 | 0.01 | 0.0625 | 0.938 | ok |
| SeqOneByOne:Bernoulli@0.2 | 1000 | `~.` | gradient | 0.041 | 0.959 | 0.0087 | 0.0525 | 0.948 | ok |
| SeqOneByOne:Bernoulli@0.2 | 50 | `~.` | lik_ratio | 0.103 | 0.926 | -0.061 | 0.1 | 0.9 | ok |
| SeqOneByOne:Bernoulli@0.2 | 200 | `~.` | lik_ratio | 0.0643 | 0.934 | 0.01 | 0.0625 | 0.938 | ok |
| SeqOneByOne:Bernoulli@0.2 | 1000 | `~.` | lik_ratio | 0.041 | 0.959 | 0.0087 | 0.0525 | 0.948 | ok |
| SeqOneByOne:Bernoulli@0.2 | 50 | `~.` | score | 0.103 | 0.898 | -0.061 | 0.1 | 0.9 | ok |
| SeqOneByOne:Bernoulli@0.2 | 200 | `~.` | score | 0.063 | 0.937 | 0.01 | 0.0625 | 0.938 | ok |
| SeqOneByOne:Bernoulli@0.2 | 1000 | `~.` | score | 0.041 | 0.959 | 0.0087 | 0.0525 | 0.948 | ok |
| SeqOneByOne:Bernoulli@0.2 | 50 | `~.` | wald | 0.0447 | 0.955 | -0.061 | 0.1 | 0.9 | ok |
| SeqOneByOne:Bernoulli@0.2 | 200 | `~.` | wald | 0.0614 | 0.939 | 0.01 | 0.0625 | 0.938 | ok |
| SeqOneByOne:Bernoulli@0.2 | 1000 | `~.` | wald | 0.036 | 0.964 | 0.0087 | 0.0525 | 0.948 | ok |
| SeqOneByOne:Bernoulli@0.2 | 50 | `~1` | gradient | 0.0321 | 0.966 | 0.028 | 0.1 | 0.9 | ok |
| SeqOneByOne:Bernoulli@0.2 | 200 | `~1` | gradient | 0.05 | 0.95 | -0.015 | 0.0625 | 0.938 | ok |
| SeqOneByOne:Bernoulli@0.2 | 1000 | `~1` | gradient | 0.049 | 0.951 | 0.016 | 0.0525 | 0.948 | ok |
| SeqOneByOne:Bernoulli@0.2 | 50 | `~1` | lik_ratio | 0.0372 | 0.963 | 0.028 | 0.1 | 0.9 | ok |
| SeqOneByOne:Bernoulli@0.2 | 200 | `~1` | lik_ratio | 0.0551 | 0.945 | -0.015 | 0.0625 | 0.938 | ok |
| SeqOneByOne:Bernoulli@0.2 | 1000 | `~1` | lik_ratio | 0.049 | 0.951 | 0.016 | 0.0525 | 0.948 | ok |
| SeqOneByOne:Bernoulli@0.2 | 50 | `~1` | score | 0.0567 | 0.941 | 0.028 | 0.1 | 0.9 | ok |
| SeqOneByOne:Bernoulli@0.2 | 200 | `~1` | score | 0.064 | 0.936 | -0.015 | 0.0625 | 0.938 | ok |
| SeqOneByOne:Bernoulli@0.2 | 1000 | `~1` | score | 0.049 | 0.951 | 0.016 | 0.0525 | 0.948 | ok |
| SeqOneByOne:Bernoulli@0.2 | 50 | `~1` | wald | 0.0483 | 0.952 | 0.028 | 0.1 | 0.9 | ok |
| SeqOneByOne:Bernoulli@0.2 | 200 | `~1` | wald | 0.053 | 0.947 | -0.015 | 0.0625 | 0.938 | ok |
| SeqOneByOne:Bernoulli@0.2 | 1000 | `~1` | wald | 0.053 | 0.947 | 0.016 | 0.0525 | 0.948 | ok |
| SeqOneByOne:Efron | 50 | `~.` | gradient | 0.0622 | 0.925 | 0.024 | 0.1 | 0.9 | ok |
| SeqOneByOne:Efron | 200 | `~.` | gradient | 0.066 | 0.936 | -0.036 | 0.0625 | 0.938 | ok |
| SeqOneByOne:Efron | 1000 | `~.` | gradient | 0.047 | 0.953 | 0.017 | 0.0525 | 0.948 | ok |
| SeqOneByOne:Efron | 50 | `~.` | lik_ratio | 0.11 | 0.917 | 0.024 | 0.1 | 0.9 | ok |
| SeqOneByOne:Efron | 200 | `~.` | lik_ratio | 0.0681 | 0.935 | -0.036 | 0.0625 | 0.938 | ok |
| SeqOneByOne:Efron | 1000 | `~.` | lik_ratio | 0.047 | 0.953 | 0.017 | 0.0525 | 0.948 | ok |
| SeqOneByOne:Efron | 50 | `~.` | score | 0.0984 | 0.899 | 0.024 | 0.1 | 0.9 | ok |
| SeqOneByOne:Efron | 200 | `~.` | score | 0.074 | 0.927 | -0.036 | 0.0625 | 0.938 | ok |
| SeqOneByOne:Efron | 1000 | `~.` | score | 0.048 | 0.952 | 0.017 | 0.0525 | 0.948 | ok |
| SeqOneByOne:Efron | 50 | `~.` | wald | 0.0305 | 0.97 | 0.024 | 0.1 | 0.9 | ok |
| SeqOneByOne:Efron | 200 | `~.` | wald | 0.0502 | 0.95 | -0.036 | 0.0625 | 0.938 | ok |
| SeqOneByOne:Efron | 1000 | `~.` | wald | 0.047 | 0.953 | 0.017 | 0.0525 | 0.948 | ok |
| SeqOneByOne:Efron | 50 | `~1` | gradient | 0.0586 | 0.943 | -0.00051 | 0.1 | 0.9 | ok |
| SeqOneByOne:Efron | 200 | `~1` | gradient | 0.0551 | 0.945 | -0.068 | 0.0625 | 0.938 | ok |
| SeqOneByOne:Efron | 1000 | `~1` | gradient | 0.04 | 0.96 | -0.02 | 0.0525 | 0.948 | ok |
| SeqOneByOne:Efron | 50 | `~1` | lik_ratio | 0.0575 | 0.941 | -0.00051 | 0.1 | 0.9 | ok |
| SeqOneByOne:Efron | 200 | `~1` | lik_ratio | 0.0571 | 0.943 | -0.068 | 0.0625 | 0.938 | ok |
| SeqOneByOne:Efron | 1000 | `~1` | lik_ratio | 0.04 | 0.96 | -0.02 | 0.0525 | 0.948 | ok |
| SeqOneByOne:Efron | 50 | `~1` | score | 0.086 | 0.916 | -0.00051 | 0.1 | 0.9 | ok |
| SeqOneByOne:Efron | 200 | `~1` | score | 0.0621 | 0.938 | -0.068 | 0.0625 | 0.938 | ok |
| SeqOneByOne:Efron | 1000 | `~1` | score | 0.04 | 0.96 | -0.02 | 0.0525 | 0.948 | ok |
| SeqOneByOne:Efron | 50 | `~1` | wald | 0.0399 | 0.96 | -0.00051 | 0.1 | 0.9 | ok |
| SeqOneByOne:Efron | 200 | `~1` | wald | 0.0531 | 0.947 | -0.068 | 0.0625 | 0.938 | ok |
| SeqOneByOne:Efron | 1000 | `~1` | wald | 0.04 | 0.96 | -0.02 | 0.0525 | 0.948 | ok |
| SeqOneByOne:iBCRD | 50 | `~.` | gradient | 0.056 | 0.939 | -0.00048 | 0.1 | 0.9 | ok |
| SeqOneByOne:iBCRD | 200 | `~.` | gradient | 0.05 | 0.949 | -0.021 | 0.0625 | 0.938 | ok |
| SeqOneByOne:iBCRD | 1000 | `~.` | gradient | 0.058 | 0.942 | 0.018 | 0.0525 | 0.948 | ok |
| SeqOneByOne:iBCRD | 50 | `~.` | lik_ratio | 0.106 | 0.933 | -0.00048 | 0.1 | 0.9 | ok |
| SeqOneByOne:iBCRD | 200 | `~.` | lik_ratio | 0.0532 | 0.946 | -0.021 | 0.0625 | 0.938 | ok |
| SeqOneByOne:iBCRD | 1000 | `~.` | lik_ratio | 0.058 | 0.942 | 0.018 | 0.0525 | 0.948 | ok |
| SeqOneByOne:iBCRD | 50 | `~.` | score | 0.0771 | 0.92 | -0.00048 | 0.1 | 0.9 | ok |
| SeqOneByOne:iBCRD | 200 | `~.` | score | 0.056 | 0.943 | -0.021 | 0.0625 | 0.938 | ok |
| SeqOneByOne:iBCRD | 1000 | `~.` | score | 0.058 | 0.942 | 0.018 | 0.0525 | 0.948 | ok |
| SeqOneByOne:iBCRD | 50 | `~.` | wald | 0.0282 | 0.972 | -0.00048 | 0.1 | 0.9 | ok |
| SeqOneByOne:iBCRD | 200 | `~.` | wald | 0.0383 | 0.962 | -0.021 | 0.0625 | 0.938 | ok |
| SeqOneByOne:iBCRD | 1000 | `~.` | wald | 0.057 | 0.943 | 0.018 | 0.0525 | 0.948 | ok |
| SeqOneByOne:iBCRD | 50 | `~1` | gradient | 0.0433 | 0.957 | -0.02 | 0.1 | 0.9 | ok |
| SeqOneByOne:iBCRD | 200 | `~1` | gradient | 0.0521 | 0.948 | -0.044 | 0.0625 | 0.938 | ok |
| SeqOneByOne:iBCRD | 1000 | `~1` | gradient | 0.056 | 0.944 | 0.017 | 0.0525 | 0.948 | ok |
| SeqOneByOne:iBCRD | 50 | `~1` | lik_ratio | 0.0451 | 0.953 | -0.02 | 0.1 | 0.9 | ok |
| SeqOneByOne:iBCRD | 200 | `~1` | lik_ratio | 0.0521 | 0.948 | -0.044 | 0.0625 | 0.938 | ok |
| SeqOneByOne:iBCRD | 1000 | `~1` | lik_ratio | 0.056 | 0.944 | 0.017 | 0.0525 | 0.948 | ok |
| SeqOneByOne:iBCRD | 50 | `~1` | score | 0.059 | 0.938 | -0.02 | 0.1 | 0.9 | ok |
| SeqOneByOne:iBCRD | 200 | `~1` | score | 0.0611 | 0.939 | -0.044 | 0.0625 | 0.938 | ok |
| SeqOneByOne:iBCRD | 1000 | `~1` | score | 0.056 | 0.944 | 0.017 | 0.0525 | 0.948 | ok |
| SeqOneByOne:iBCRD | 50 | `~1` | wald | 0.0364 | 0.964 | -0.02 | 0.1 | 0.9 | ok |
| SeqOneByOne:iBCRD | 200 | `~1` | wald | 0.0501 | 0.95 | -0.044 | 0.0625 | 0.938 | ok |
| SeqOneByOne:iBCRD | 1000 | `~1` | wald | 0.055 | 0.945 | 0.017 | 0.0525 | 0.948 | ok |
| SeqOneByOne:iBCRD@0.2 | 50 | `~.` | gradient | 0.0641 | 0.936 | -0.026 | 0.1 | 0.9 | ok |
| SeqOneByOne:iBCRD@0.2 | 200 | `~.` | gradient | 0.059 | 0.94 | 0.011 | 0.0625 | 0.938 | ok |
| SeqOneByOne:iBCRD@0.2 | 1000 | `~.` | gradient | 0.048 | 0.952 | -0.003 | 0.0525 | 0.948 | ok |
| SeqOneByOne:iBCRD@0.2 | 50 | `~.` | lik_ratio | 0.0947 | 0.927 | -0.026 | 0.1 | 0.9 | ok |
| SeqOneByOne:iBCRD@0.2 | 200 | `~.` | lik_ratio | 0.0614 | 0.938 | 0.011 | 0.0625 | 0.938 | ok |
| SeqOneByOne:iBCRD@0.2 | 1000 | `~.` | lik_ratio | 0.049 | 0.951 | -0.003 | 0.0525 | 0.948 | ok |
| SeqOneByOne:iBCRD@0.2 | 50 | `~.` | score | 0.0884 | 0.91 | -0.026 | 0.1 | 0.9 | ok |
| SeqOneByOne:iBCRD@0.2 | 200 | `~.` | score | 0.062 | 0.936 | 0.011 | 0.0625 | 0.938 | ok |
| SeqOneByOne:iBCRD@0.2 | 1000 | `~.` | score | 0.052 | 0.948 | -0.003 | 0.0525 | 0.948 | ok |
| SeqOneByOne:iBCRD@0.2 | 50 | `~.` | wald | 0.0295 | 0.971 | -0.026 | 0.1 | 0.9 | ok |
| SeqOneByOne:iBCRD@0.2 | 200 | `~.` | wald | 0.0495 | 0.95 | 0.011 | 0.0625 | 0.938 | ok |
| SeqOneByOne:iBCRD@0.2 | 1000 | `~.` | wald | 0.047 | 0.953 | -0.003 | 0.0525 | 0.948 | ok |
| SeqOneByOne:iBCRD@0.2 | 50 | `~1` | gradient | 0.0519 | 0.947 | 0.01 | 0.1 | 0.9 | ok |
| SeqOneByOne:iBCRD@0.2 | 200 | `~1` | gradient | 0.045 | 0.955 | -0.023 | 0.0625 | 0.938 | ok |
| SeqOneByOne:iBCRD@0.2 | 1000 | `~1` | gradient | 0.048 | 0.952 | 0.0094 | 0.0525 | 0.948 | ok |
| SeqOneByOne:iBCRD@0.2 | 50 | `~1` | lik_ratio | 0.063 | 0.94 | 0.01 | 0.1 | 0.9 | ok |
| SeqOneByOne:iBCRD@0.2 | 200 | `~1` | lik_ratio | 0.046 | 0.954 | -0.023 | 0.0625 | 0.938 | ok |
| SeqOneByOne:iBCRD@0.2 | 1000 | `~1` | lik_ratio | 0.048 | 0.952 | 0.0094 | 0.0525 | 0.948 | ok |
| SeqOneByOne:iBCRD@0.2 | 50 | `~1` | score | 0.0814 | 0.917 | 0.01 | 0.1 | 0.9 | ok |
| SeqOneByOne:iBCRD@0.2 | 200 | `~1` | score | 0.052 | 0.948 | -0.023 | 0.0625 | 0.938 | ok |
| SeqOneByOne:iBCRD@0.2 | 1000 | `~1` | score | 0.05 | 0.95 | 0.0094 | 0.0525 | 0.948 | ok |
| SeqOneByOne:iBCRD@0.2 | 50 | `~1` | wald | 0.0656 | 0.934 | 0.01 | 0.1 | 0.9 | ok |
| SeqOneByOne:iBCRD@0.2 | 200 | `~1` | wald | 0.049 | 0.951 | -0.023 | 0.0625 | 0.938 | ok |
| SeqOneByOne:iBCRD@0.2 | 1000 | `~1` | wald | 0.045 | 0.955 | 0.0094 | 0.0525 | 0.948 | ok |
| SeqOneByOne:KK14 | 50 | `~.` | gradient | 0.0641 | 0.934 | 0.0019 | 0.1 | 0.9 | ok |
| SeqOneByOne:KK14 | 200 | `~.` | gradient | 0.058 | 0.942 | 0.02 | 0.0625 | 0.938 | ok |
| SeqOneByOne:KK14 | 1000 | `~.` | gradient | 0.06 | 0.94 | -0.02 | 0.0525 | 0.948 | ok |
| SeqOneByOne:KK14 | 50 | `~.` | lik_ratio | 0.0991 | 0.922 | 0.0019 | 0.1 | 0.9 | ok |
| SeqOneByOne:KK14 | 200 | `~.` | lik_ratio | 0.0633 | 0.939 | 0.02 | 0.0625 | 0.938 | ok |
| SeqOneByOne:KK14 | 1000 | `~.` | lik_ratio | 0.061 | 0.939 | -0.02 | 0.0525 | 0.948 | ok |
| SeqOneByOne:KK14 | 50 | `~.` | score | 0.0963 | 0.899 | 0.0019 | 0.1 | 0.9 | ok |
| SeqOneByOne:KK14 | 200 | `~.` | score | 0.067 | 0.932 | 0.02 | 0.0625 | 0.938 | ok |
| SeqOneByOne:KK14 | 1000 | `~.` | score | 0.062 | 0.938 | -0.02 | 0.0525 | 0.948 | ok |
| SeqOneByOne:KK14 | 50 | `~.` | wald | 0.017 | 0.983 | 0.0019 | 0.1 | 0.9 | ok |
| SeqOneByOne:KK14 | 200 | `~.` | wald | 0.0391 | 0.961 | 0.02 | 0.0625 | 0.938 | ok |
| SeqOneByOne:KK14 | 1000 | `~.` | wald | 0.059 | 0.941 | -0.02 | 0.0525 | 0.948 | ok |
| SeqOneByOne:KK14 | 50 | `~1` | gradient | 0.0342 | 0.962 | 0.0022 | 0.1 | 0.9 | ok |
| SeqOneByOne:KK14 | 200 | `~1` | gradient | 0.026 | 0.974 | 0.041 | 0.0625 | 0.938 | ok |
| SeqOneByOne:KK14 | 1000 | `~1` | gradient | 0.027 | 0.973 | -0.031 | 0.0525 | 0.948 | ok |
| SeqOneByOne:KK14 | 50 | `~1` | lik_ratio | 0.0361 | 0.961 | 0.0022 | 0.1 | 0.9 | ok |
| SeqOneByOne:KK14 | 200 | `~1` | lik_ratio | 0.026 | 0.974 | 0.041 | 0.0625 | 0.938 | ok |
| SeqOneByOne:KK14 | 1000 | `~1` | lik_ratio | 0.027 | 0.973 | -0.031 | 0.0525 | 0.948 | ok |
| SeqOneByOne:KK14 | 50 | `~1` | score | 0.0509 | 0.946 | 0.0022 | 0.1 | 0.9 | ok |
| SeqOneByOne:KK14 | 200 | `~1` | score | 0.029 | 0.971 | 0.041 | 0.0625 | 0.938 | ok |
| SeqOneByOne:KK14 | 1000 | `~1` | score | 0.028 | 0.972 | -0.031 | 0.0525 | 0.948 | ok |
| SeqOneByOne:KK14 | 50 | `~1` | wald | 0.035 | 0.965 | 0.0022 | 0.1 | 0.9 | ok |
| SeqOneByOne:KK14 | 200 | `~1` | wald | 0.037 | 0.963 | 0.041 | 0.0625 | 0.938 | ok |
| SeqOneByOne:KK14 | 1000 | `~1` | wald | 0.051 | 0.949 | -0.031 | 0.0525 | 0.948 | ok |
| SeqOneByOne:KK21 | 50 | `~.` | gradient | 0.0671 | 0.923 | -0.056 | 0.1 | 0.9 | ok |
| SeqOneByOne:KK21 | 200 | `~.` | gradient | 0.054 | 0.945 | 0.066 | 0.0625 | 0.938 | ok |
| SeqOneByOne:KK21 | 1000 | `~.` | gradient | 0.045 | 0.955 | 0.0059 | 0.0525 | 0.948 | ok |
| SeqOneByOne:KK21 | 50 | `~.` | lik_ratio | 0.116 | 0.914 | -0.056 | 0.1 | 0.9 | ok |
| SeqOneByOne:KK21 | 200 | `~.` | lik_ratio | 0.0592 | 0.942 | 0.066 | 0.0625 | 0.938 | ok |
| SeqOneByOne:KK21 | 1000 | `~.` | lik_ratio | 0.045 | 0.955 | 0.0059 | 0.0525 | 0.948 | ok |
| SeqOneByOne:KK21 | 50 | `~.` | score | 0.0922 | 0.904 | -0.056 | 0.1 | 0.9 | ok |
| SeqOneByOne:KK21 | 200 | `~.` | score | 0.065 | 0.934 | 0.066 | 0.0625 | 0.938 | ok |
| SeqOneByOne:KK21 | 1000 | `~.` | score | 0.045 | 0.955 | 0.0059 | 0.0525 | 0.948 | ok |
| SeqOneByOne:KK21 | 50 | `~.` | wald | 0.0209 | 0.979 | -0.056 | 0.1 | 0.9 | ok |
| SeqOneByOne:KK21 | 200 | `~.` | wald | 0.0454 | 0.955 | 0.066 | 0.0625 | 0.938 | ok |
| SeqOneByOne:KK21 | 1000 | `~.` | wald | 0.044 | 0.956 | 0.0059 | 0.0525 | 0.948 | ok |
| SeqOneByOne:KK21 | 50 | `~1` | gradient | 0.0399 | 0.959 | 0.0074 | 0.1 | 0.9 | ok |
| SeqOneByOne:KK21 | 200 | `~1` | gradient | 0.026 | 0.974 | 0.06 | 0.0625 | 0.938 | ok |
| SeqOneByOne:KK21 | 1000 | `~1` | gradient | 0.026 | 0.974 | 0.0076 | 0.0525 | 0.948 | ok |
| SeqOneByOne:KK21 | 50 | `~1` | lik_ratio | 0.0426 | 0.958 | 0.0074 | 0.1 | 0.9 | ok |
| SeqOneByOne:KK21 | 200 | `~1` | lik_ratio | 0.026 | 0.974 | 0.06 | 0.0625 | 0.938 | ok |
| SeqOneByOne:KK21 | 1000 | `~1` | lik_ratio | 0.026 | 0.974 | 0.0076 | 0.0525 | 0.948 | ok |
| SeqOneByOne:KK21 | 50 | `~1` | score | 0.0554 | 0.939 | 0.0074 | 0.1 | 0.9 | ok |
| SeqOneByOne:KK21 | 200 | `~1` | score | 0.027 | 0.973 | 0.06 | 0.0625 | 0.938 | ok |
| SeqOneByOne:KK21 | 1000 | `~1` | score | 0.027 | 0.973 | 0.0076 | 0.0525 | 0.948 | ok |
| SeqOneByOne:KK21 | 50 | `~1` | wald | 0.0409 | 0.959 | 0.0074 | 0.1 | 0.9 | ok |
| SeqOneByOne:KK21 | 200 | `~1` | wald | 0.039 | 0.961 | 0.06 | 0.0625 | 0.938 | ok |
| SeqOneByOne:KK21 | 1000 | `~1` | wald | 0.044 | 0.956 | 0.0076 | 0.0525 | 0.948 | ok |
| SeqOneByOne:KK21stepwise | 50 | `~.` | gradient | 0.053 | 0.937 | -0.0084 | 0.1 | 0.9 | ok |
| SeqOneByOne:KK21stepwise | 200 | `~.` | gradient | 0.045 | 0.955 | 0.067 | 0.0625 | 0.938 | ok |
| SeqOneByOne:KK21stepwise | 1000 | `~.` | gradient | 0.052 | 0.948 | 0.031 | 0.0525 | 0.948 | ok |
| SeqOneByOne:KK21stepwise | 50 | `~.` | lik_ratio | 0.0985 | 0.932 | -0.0084 | 0.1 | 0.9 | ok |
| SeqOneByOne:KK21stepwise | 200 | `~.` | lik_ratio | 0.048 | 0.955 | 0.067 | 0.0625 | 0.938 | ok |
| SeqOneByOne:KK21stepwise | 1000 | `~.` | lik_ratio | 0.052 | 0.948 | 0.031 | 0.0525 | 0.948 | ok |
| SeqOneByOne:KK21stepwise | 50 | `~.` | score | 0.0851 | 0.908 | -0.0084 | 0.1 | 0.9 | ok |
| SeqOneByOne:KK21stepwise | 200 | `~.` | score | 0.056 | 0.943 | 0.067 | 0.0625 | 0.938 | ok |
| SeqOneByOne:KK21stepwise | 1000 | `~.` | score | 0.052 | 0.948 | 0.031 | 0.0525 | 0.948 | ok |
| SeqOneByOne:KK21stepwise | 50 | `~.` | wald | 0.0139 | 0.986 | -0.0084 | 0.1 | 0.9 | ok |
| SeqOneByOne:KK21stepwise | 200 | `~.` | wald | 0.0332 | 0.967 | 0.067 | 0.0625 | 0.938 | ok |
| SeqOneByOne:KK21stepwise | 1000 | `~.` | wald | 0.045 | 0.955 | 0.031 | 0.0525 | 0.948 | ok |
| SeqOneByOne:KK21stepwise | 50 | `~1` | gradient | 0.0424 | 0.955 | 0.025 | 0.1 | 0.9 | ok |
| SeqOneByOne:KK21stepwise | 200 | `~1` | gradient | 0.026 | 0.974 | 0.076 | 0.0625 | 0.938 | ok |
| SeqOneByOne:KK21stepwise | 1000 | `~1` | gradient | 0.027 | 0.973 | 0.029 | 0.0525 | 0.948 | ok |
| SeqOneByOne:KK21stepwise | 50 | `~1` | lik_ratio | 0.0492 | 0.953 | 0.025 | 0.1 | 0.9 | ok |
| SeqOneByOne:KK21stepwise | 200 | `~1` | lik_ratio | 0.026 | 0.974 | 0.076 | 0.0625 | 0.938 | ok |
| SeqOneByOne:KK21stepwise | 1000 | `~1` | lik_ratio | 0.027 | 0.973 | 0.029 | 0.0525 | 0.948 | ok |
| SeqOneByOne:KK21stepwise | 50 | `~1` | score | 0.0602 | 0.936 | 0.025 | 0.1 | 0.9 | ok |
| SeqOneByOne:KK21stepwise | 200 | `~1` | score | 0.03 | 0.97 | 0.076 | 0.0625 | 0.938 | ok |
| SeqOneByOne:KK21stepwise | 1000 | `~1` | score | 0.027 | 0.973 | 0.029 | 0.0525 | 0.948 | ok |
| SeqOneByOne:KK21stepwise | 50 | `~1` | wald | 0.0406 | 0.959 | 0.025 | 0.1 | 0.9 | ok |
| SeqOneByOne:KK21stepwise | 200 | `~1` | wald | 0.039 | 0.961 | 0.076 | 0.0625 | 0.938 | ok |
| SeqOneByOne:KK21stepwise | 1000 | `~1` | wald | 0.054 | 0.946 | 0.029 | 0.0525 | 0.948 | ok |
| SeqOneByOne:PocockSimon | 50 | `~.` | gradient | 0.0621 | 0.934 | -0.00027 | 0.1 | 0.9 | ok |
| SeqOneByOne:PocockSimon | 200 | `~.` | gradient | 0.048 | 0.952 | -0.048 | 0.0625 | 0.938 | ok |
| SeqOneByOne:PocockSimon | 1000 | `~.` | gradient | 0.044 | 0.956 | -0.012 | 0.0525 | 0.948 | ok |
| SeqOneByOne:PocockSimon | 50 | `~.` | lik_ratio | 0.0957 | 0.935 | -0.00027 | 0.1 | 0.9 | ok |
| SeqOneByOne:PocockSimon | 200 | `~.` | lik_ratio | 0.0502 | 0.95 | -0.048 | 0.0625 | 0.938 | ok |
| SeqOneByOne:PocockSimon | 1000 | `~.` | lik_ratio | 0.044 | 0.956 | -0.012 | 0.0525 | 0.948 | ok |
| SeqOneByOne:PocockSimon | 50 | `~.` | score | 0.0805 | 0.913 | -0.00027 | 0.1 | 0.9 | ok |
| SeqOneByOne:PocockSimon | 200 | `~.` | score | 0.057 | 0.943 | -0.048 | 0.0625 | 0.938 | ok |
| SeqOneByOne:PocockSimon | 1000 | `~.` | score | 0.045 | 0.955 | -0.012 | 0.0525 | 0.948 | ok |
| SeqOneByOne:PocockSimon | 50 | `~.` | wald | 0.0298 | 0.97 | -0.00027 | 0.1 | 0.9 | ok |
| SeqOneByOne:PocockSimon | 200 | `~.` | wald | 0.0411 | 0.959 | -0.048 | 0.0625 | 0.938 | ok |
| SeqOneByOne:PocockSimon | 1000 | `~.` | wald | 0.041 | 0.959 | -0.012 | 0.0525 | 0.948 | ok |
| SeqOneByOne:PocockSimon | 50 | `~1` | gradient | 0.036 | 0.965 | -0.019 | 0.1 | 0.9 | ok |
| SeqOneByOne:PocockSimon | 200 | `~1` | gradient | 0.046 | 0.953 | -0.032 | 0.0625 | 0.938 | ok |
| SeqOneByOne:PocockSimon | 1000 | `~1` | gradient | 0.045 | 0.955 | -0.024 | 0.0525 | 0.948 | ok |
| SeqOneByOne:PocockSimon | 50 | `~1` | lik_ratio | 0.0413 | 0.959 | -0.019 | 0.1 | 0.9 | ok |
| SeqOneByOne:PocockSimon | 200 | `~1` | lik_ratio | 0.049 | 0.951 | -0.032 | 0.0625 | 0.938 | ok |
| SeqOneByOne:PocockSimon | 1000 | `~1` | lik_ratio | 0.046 | 0.954 | -0.024 | 0.0525 | 0.948 | ok |
| SeqOneByOne:PocockSimon | 50 | `~1` | score | 0.0564 | 0.945 | -0.019 | 0.1 | 0.9 | ok |
| SeqOneByOne:PocockSimon | 200 | `~1` | score | 0.054 | 0.945 | -0.032 | 0.0625 | 0.938 | ok |
| SeqOneByOne:PocockSimon | 1000 | `~1` | score | 0.046 | 0.954 | -0.024 | 0.0525 | 0.948 | ok |
| SeqOneByOne:PocockSimon | 50 | `~1` | wald | 0.0316 | 0.968 | -0.019 | 0.1 | 0.9 | ok |
| SeqOneByOne:PocockSimon | 200 | `~1` | wald | 0.042 | 0.958 | -0.032 | 0.0625 | 0.938 | ok |
| SeqOneByOne:PocockSimon | 1000 | `~1` | wald | 0.044 | 0.956 | -0.024 | 0.0525 | 0.948 | ok |
| SeqOneByOne:RandomBlockSize | 50 | `~.` | gradient | 0.066 | 0.927 | 0.0048 | 0.1 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize | 200 | `~.` | gradient | 0.06 | 0.94 | 0.0034 | 0.0625 | 0.938 | ok |
| SeqOneByOne:RandomBlockSize | 1000 | `~.` | gradient | 0.055 | 0.945 | -0.0086 | 0.0525 | 0.948 | ok |
| SeqOneByOne:RandomBlockSize | 50 | `~.` | lik_ratio | 0.0964 | 0.93 | 0.0048 | 0.1 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize | 200 | `~.` | lik_ratio | 0.0612 | 0.939 | 0.0034 | 0.0625 | 0.938 | ok |
| SeqOneByOne:RandomBlockSize | 1000 | `~.` | lik_ratio | 0.057 | 0.943 | -0.0086 | 0.0525 | 0.948 | ok |
| SeqOneByOne:RandomBlockSize | 50 | `~.` | score | 0.0971 | 0.906 | 0.0048 | 0.1 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize | 200 | `~.` | score | 0.069 | 0.931 | 0.0034 | 0.0625 | 0.938 | ok |
| SeqOneByOne:RandomBlockSize | 1000 | `~.` | score | 0.057 | 0.943 | -0.0086 | 0.0525 | 0.948 | ok |
| SeqOneByOne:RandomBlockSize | 50 | `~.` | wald | 0.0292 | 0.971 | 0.0048 | 0.1 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize | 200 | `~.` | wald | 0.0455 | 0.955 | 0.0034 | 0.0625 | 0.938 | ok |
| SeqOneByOne:RandomBlockSize | 1000 | `~.` | wald | 0.057 | 0.943 | -0.0086 | 0.0525 | 0.948 | ok |
| SeqOneByOne:RandomBlockSize | 50 | `~1` | gradient | 0.0523 | 0.945 | 0.014 | 0.1 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize | 200 | `~1` | gradient | 0.054 | 0.946 | 0.0089 | 0.0625 | 0.938 | ok |
| SeqOneByOne:RandomBlockSize | 1000 | `~1` | gradient | 0.051 | 0.949 | -0.015 | 0.0525 | 0.948 | ok |
| SeqOneByOne:RandomBlockSize | 50 | `~1` | lik_ratio | 0.0545 | 0.944 | 0.014 | 0.1 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize | 200 | `~1` | lik_ratio | 0.056 | 0.944 | 0.0089 | 0.0625 | 0.938 | ok |
| SeqOneByOne:RandomBlockSize | 1000 | `~1` | lik_ratio | 0.051 | 0.949 | -0.015 | 0.0525 | 0.948 | ok |
| SeqOneByOne:RandomBlockSize | 50 | `~1` | score | 0.0702 | 0.927 | 0.014 | 0.1 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize | 200 | `~1` | score | 0.058 | 0.942 | 0.0089 | 0.0625 | 0.938 | ok |
| SeqOneByOne:RandomBlockSize | 1000 | `~1` | score | 0.053 | 0.947 | -0.015 | 0.0525 | 0.948 | ok |
| SeqOneByOne:RandomBlockSize | 50 | `~1` | wald | 0.0424 | 0.958 | 0.014 | 0.1 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize | 200 | `~1` | wald | 0.05 | 0.95 | 0.0089 | 0.0625 | 0.938 | ok |
| SeqOneByOne:RandomBlockSize | 1000 | `~1` | wald | 0.05 | 0.95 | -0.015 | 0.0525 | 0.948 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | `~.` | gradient | 0.0662 | 0.933 | -0.056 | 0.1 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | `~.` | gradient | 0.063 | 0.937 | 0.026 | 0.0625 | 0.938 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 1000 | `~.` | gradient | 0.05 | 0.95 | -0.02 | 0.0525 | 0.948 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | `~.` | lik_ratio | 0.104 | 0.926 | -0.056 | 0.1 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | `~.` | lik_ratio | 0.0653 | 0.935 | 0.026 | 0.0625 | 0.938 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 1000 | `~.` | lik_ratio | 0.05 | 0.95 | -0.02 | 0.0525 | 0.948 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | `~.` | score | 0.0925 | 0.908 | -0.056 | 0.1 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | `~.` | score | 0.067 | 0.931 | 0.026 | 0.0625 | 0.938 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 1000 | `~.` | score | 0.05 | 0.95 | -0.02 | 0.0525 | 0.948 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | `~.` | wald | 0.0409 | 0.959 | -0.056 | 0.1 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | `~.` | wald | 0.054 | 0.946 | 0.026 | 0.0625 | 0.938 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 1000 | `~.` | wald | 0.049 | 0.951 | -0.02 | 0.0525 | 0.948 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | `~1` | gradient | 0.0401 | 0.96 | -0.0016 | 0.1 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | `~1` | gradient | 0.049 | 0.951 | 0.043 | 0.0625 | 0.938 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 1000 | `~1` | gradient | 0.056 | 0.944 | -0.0058 | 0.0525 | 0.948 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | `~1` | lik_ratio | 0.0407 | 0.958 | -0.0016 | 0.1 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | `~1` | lik_ratio | 0.0511 | 0.949 | 0.043 | 0.0625 | 0.938 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 1000 | `~1` | lik_ratio | 0.056 | 0.944 | -0.0058 | 0.0525 | 0.948 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | `~1` | score | 0.0647 | 0.939 | -0.0016 | 0.1 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | `~1` | score | 0.0571 | 0.943 | 0.043 | 0.0625 | 0.938 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 1000 | `~1` | score | 0.056 | 0.944 | -0.0058 | 0.0525 | 0.948 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | `~1` | wald | 0.0428 | 0.957 | -0.0016 | 0.1 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | `~1` | wald | 0.0471 | 0.953 | 0.043 | 0.0625 | 0.938 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 1000 | `~1` | wald | 0.054 | 0.946 | -0.0058 | 0.0525 | 0.948 | ok |
| SeqOneByOne:SPBR | 50 | `~.` | gradient | 0.0721 | 0.928 | 0.032 | 0.1 | 0.9 | ok |
| SeqOneByOne:SPBR | 200 | `~.` | gradient | 0.058 | 0.942 | 0.047 | 0.0625 | 0.938 | ok |
| SeqOneByOne:SPBR | 1000 | `~.` | gradient | 0.053 | 0.947 | -0.0054 | 0.0525 | 0.948 | ok |
| SeqOneByOne:SPBR | 50 | `~.` | lik_ratio | 0.111 | 0.921 | 0.032 | 0.1 | 0.9 | ok |
| SeqOneByOne:SPBR | 200 | `~.` | lik_ratio | 0.0614 | 0.941 | 0.047 | 0.0625 | 0.938 | ok |
| SeqOneByOne:SPBR | 1000 | `~.` | lik_ratio | 0.053 | 0.947 | -0.0054 | 0.0525 | 0.948 | ok |
| SeqOneByOne:SPBR | 50 | `~.` | score | 0.0964 | 0.906 | 0.032 | 0.1 | 0.9 | ok |
| SeqOneByOne:SPBR | 200 | `~.` | score | 0.063 | 0.938 | 0.047 | 0.0625 | 0.938 | ok |
| SeqOneByOne:SPBR | 1000 | `~.` | score | 0.053 | 0.947 | -0.0054 | 0.0525 | 0.948 | ok |
| SeqOneByOne:SPBR | 50 | `~.` | wald | 0.0319 | 0.968 | 0.032 | 0.1 | 0.9 | ok |
| SeqOneByOne:SPBR | 200 | `~.` | wald | 0.0457 | 0.954 | 0.047 | 0.0625 | 0.938 | ok |
| SeqOneByOne:SPBR | 1000 | `~.` | wald | 0.052 | 0.948 | -0.0054 | 0.0525 | 0.948 | ok |
| SeqOneByOne:SPBR | 50 | `~1` | gradient | 0.0548 | 0.945 | 0.0059 | 0.1 | 0.9 | ok |
| SeqOneByOne:SPBR | 200 | `~1` | gradient | 0.038 | 0.962 | 0.014 | 0.0625 | 0.938 | ok |
| SeqOneByOne:SPBR | 1000 | `~1` | gradient | 0.043 | 0.957 | -0.0063 | 0.0525 | 0.948 | ok |
| SeqOneByOne:SPBR | 50 | `~1` | lik_ratio | 0.0571 | 0.943 | 0.0059 | 0.1 | 0.9 | ok |
| SeqOneByOne:SPBR | 200 | `~1` | lik_ratio | 0.04 | 0.96 | 0.014 | 0.0625 | 0.938 | ok |
| SeqOneByOne:SPBR | 1000 | `~1` | lik_ratio | 0.043 | 0.957 | -0.0063 | 0.0525 | 0.948 | ok |
| SeqOneByOne:SPBR | 50 | `~1` | score | 0.0794 | 0.919 | 0.0059 | 0.1 | 0.9 | ok |
| SeqOneByOne:SPBR | 200 | `~1` | score | 0.044 | 0.956 | 0.014 | 0.0625 | 0.938 | ok |
| SeqOneByOne:SPBR | 1000 | `~1` | score | 0.044 | 0.956 | -0.0063 | 0.0525 | 0.948 | ok |
| SeqOneByOne:SPBR | 50 | `~1` | wald | 0.0378 | 0.962 | 0.0059 | 0.1 | 0.9 | ok |
| SeqOneByOne:SPBR | 200 | `~1` | wald | 0.033 | 0.967 | 0.014 | 0.0625 | 0.938 | ok |
| SeqOneByOne:SPBR | 1000 | `~1` | wald | 0.043 | 0.957 | -0.0063 | 0.0525 | 0.948 | ok |
| SeqOneByOne:SPBR@0.2 | 50 | `~.` | gradient | 0.0572 | 0.94 | -0.01 | 0.1 | 0.9 | ok |
| SeqOneByOne:SPBR@0.2 | 200 | `~.` | gradient | 0.06 | 0.938 | -0.016 | 0.0625 | 0.938 | ok |
| SeqOneByOne:SPBR@0.2 | 1000 | `~.` | gradient | 0.051 | 0.949 | -0.023 | 0.0525 | 0.948 | ok |
| SeqOneByOne:SPBR@0.2 | 50 | `~.` | lik_ratio | 0.104 | 0.933 | -0.01 | 0.1 | 0.9 | ok |
| SeqOneByOne:SPBR@0.2 | 200 | `~.` | lik_ratio | 0.0634 | 0.936 | -0.016 | 0.0625 | 0.938 | ok |
| SeqOneByOne:SPBR@0.2 | 1000 | `~.` | lik_ratio | 0.051 | 0.949 | -0.023 | 0.0525 | 0.948 | ok |
| SeqOneByOne:SPBR@0.2 | 50 | `~.` | score | 0.0895 | 0.911 | -0.01 | 0.1 | 0.9 | ok |
| SeqOneByOne:SPBR@0.2 | 200 | `~.` | score | 0.065 | 0.933 | -0.016 | 0.0625 | 0.938 | ok |
| SeqOneByOne:SPBR@0.2 | 1000 | `~.` | score | 0.051 | 0.949 | -0.023 | 0.0525 | 0.948 | ok |
| SeqOneByOne:SPBR@0.2 | 50 | `~.` | wald | 0.0264 | 0.974 | -0.01 | 0.1 | 0.9 | ok |
| SeqOneByOne:SPBR@0.2 | 200 | `~.` | wald | 0.0496 | 0.95 | -0.016 | 0.0625 | 0.938 | ok |
| SeqOneByOne:SPBR@0.2 | 1000 | `~.` | wald | 0.054 | 0.946 | -0.023 | 0.0525 | 0.948 | ok |
| SeqOneByOne:SPBR@0.2 | 50 | `~1` | gradient | 0.0436 | 0.954 | -0.0035 | 0.1 | 0.9 | ok |
| SeqOneByOne:SPBR@0.2 | 200 | `~1` | gradient | 0.052 | 0.948 | -0.0093 | 0.0625 | 0.938 | ok |
| SeqOneByOne:SPBR@0.2 | 1000 | `~1` | gradient | 0.042 | 0.958 | -0.016 | 0.0525 | 0.948 | ok |
| SeqOneByOne:SPBR@0.2 | 50 | `~1` | lik_ratio | 0.0498 | 0.95 | -0.0035 | 0.1 | 0.9 | ok |
| SeqOneByOne:SPBR@0.2 | 200 | `~1` | lik_ratio | 0.053 | 0.947 | -0.0093 | 0.0625 | 0.938 | ok |
| SeqOneByOne:SPBR@0.2 | 1000 | `~1` | lik_ratio | 0.042 | 0.958 | -0.016 | 0.0525 | 0.948 | ok |
| SeqOneByOne:SPBR@0.2 | 50 | `~1` | score | 0.0706 | 0.924 | -0.0035 | 0.1 | 0.9 | ok |
| SeqOneByOne:SPBR@0.2 | 200 | `~1` | score | 0.055 | 0.945 | -0.0093 | 0.0625 | 0.938 | ok |
| SeqOneByOne:SPBR@0.2 | 1000 | `~1` | score | 0.042 | 0.958 | -0.016 | 0.0525 | 0.948 | ok |
| SeqOneByOne:SPBR@0.2 | 50 | `~1` | wald | 0.0481 | 0.952 | -0.0035 | 0.1 | 0.9 | ok |
| SeqOneByOne:SPBR@0.2 | 200 | `~1` | wald | 0.052 | 0.948 | -0.0093 | 0.0625 | 0.938 | ok |
| SeqOneByOne:SPBR@0.2 | 1000 | `~1` | wald | 0.037 | 0.963 | -0.016 | 0.0525 | 0.948 | ok |
| SeqOneByOne:Urn | 50 | `~.` | gradient | 0.0792 | 0.919 | 0.00017 | 0.1 | 0.9 | ok |
| SeqOneByOne:Urn | 200 | `~.` | gradient | 0.053 | 0.947 | 0.019 | 0.0625 | 0.938 | ok |
| SeqOneByOne:Urn | 1000 | `~.` | gradient | 0.054 | 0.946 | 0.018 | 0.0525 | 0.948 | ok |
| SeqOneByOne:Urn | 50 | `~.` | lik_ratio | 0.118 | 0.918 | 0.00017 | 0.1 | 0.9 | ok |
| SeqOneByOne:Urn | 200 | `~.` | lik_ratio | 0.0581 | 0.945 | 0.019 | 0.0625 | 0.938 | ok |
| SeqOneByOne:Urn | 1000 | `~.` | lik_ratio | 0.055 | 0.945 | 0.018 | 0.0525 | 0.948 | ok |
| SeqOneByOne:Urn | 50 | `~.` | score | 0.0934 | 0.903 | 0.00017 | 0.1 | 0.9 | ok |
| SeqOneByOne:Urn | 200 | `~.` | score | 0.059 | 0.942 | 0.019 | 0.0625 | 0.938 | ok |
| SeqOneByOne:Urn | 1000 | `~.` | score | 0.056 | 0.944 | 0.018 | 0.0525 | 0.948 | ok |
| SeqOneByOne:Urn | 50 | `~.` | wald | 0.0464 | 0.954 | 0.00017 | 0.1 | 0.9 | ok |
| SeqOneByOne:Urn | 200 | `~.` | wald | 0.0444 | 0.956 | 0.019 | 0.0625 | 0.938 | ok |
| SeqOneByOne:Urn | 1000 | `~.` | wald | 0.052 | 0.948 | 0.018 | 0.0525 | 0.948 | ok |
| SeqOneByOne:Urn | 50 | `~1` | gradient | 0.0558 | 0.941 | -0.033 | 0.1 | 0.9 | ok |
| SeqOneByOne:Urn | 200 | `~1` | gradient | 0.0501 | 0.95 | -0.0089 | 0.0625 | 0.938 | ok |
| SeqOneByOne:Urn | 1000 | `~1` | gradient | 0.048 | 0.952 | 0.021 | 0.0525 | 0.948 | ok |
| SeqOneByOne:Urn | 50 | `~1` | lik_ratio | 0.0666 | 0.935 | -0.033 | 0.1 | 0.9 | ok |
| SeqOneByOne:Urn | 200 | `~1` | lik_ratio | 0.0511 | 0.949 | -0.0089 | 0.0625 | 0.938 | ok |
| SeqOneByOne:Urn | 1000 | `~1` | lik_ratio | 0.048 | 0.952 | 0.021 | 0.0525 | 0.948 | ok |
| SeqOneByOne:Urn | 50 | `~1` | score | 0.0817 | 0.915 | -0.033 | 0.1 | 0.9 | ok |
| SeqOneByOne:Urn | 200 | `~1` | score | 0.0571 | 0.943 | -0.0089 | 0.0625 | 0.938 | ok |
| SeqOneByOne:Urn | 1000 | `~1` | score | 0.049 | 0.951 | 0.021 | 0.0525 | 0.948 | ok |
| SeqOneByOne:Urn | 50 | `~1` | wald | 0.0544 | 0.946 | -0.033 | 0.1 | 0.9 | ok |
| SeqOneByOne:Urn | 200 | `~1` | wald | 0.049 | 0.951 | -0.0089 | 0.0625 | 0.938 | ok |
| SeqOneByOne:Urn | 1000 | `~1` | wald | 0.048 | 0.952 | 0.021 | 0.0525 | 0.948 | ok |

Power effects: 1584 cells (0 failing coverage).

| design | n | effect | formula | procedure | power | coverage of the true estimand | coverage level | verdict |
|---|---|---|---|---|---|---|---|---|
| Fixed:Bernoulli | 50 | power20 | `~.` | gradient | 0.152 | 0.94 | 0.9 | ok |
| Fixed:Bernoulli | 200 | power20 | `~.` | gradient | 0.166 | 0.94 | 0.938 | ok |
| Fixed:Bernoulli | 50 | power50 | `~.` | gradient | 0.314 | 0.906 | 0.9 | ok |
| Fixed:Bernoulli | 200 | power50 | `~.` | gradient | 0.362 | 0.942 | 0.938 | ok |
| Fixed:Bernoulli | 50 | power80 | `~.` | gradient | 0.52 | 0.918 | 0.9 | ok |
| Fixed:Bernoulli | 200 | power80 | `~.` | gradient | 0.614 | 0.938 | 0.938 | ok |
| Fixed:Bernoulli | 50 | power20 | `~.` | lik_ratio | 0.199 | 0.928 | 0.9 | ok |
| Fixed:Bernoulli | 200 | power20 | `~.` | lik_ratio | 0.171 | 0.938 | 0.938 | ok |
| Fixed:Bernoulli | 50 | power50 | `~.` | lik_ratio | 0.36 | 0.908 | 0.9 | ok |
| Fixed:Bernoulli | 200 | power50 | `~.` | lik_ratio | 0.367 | 0.94 | 0.938 | ok |
| Fixed:Bernoulli | 50 | power80 | `~.` | lik_ratio | 0.54 | 0.918 | 0.9 | ok |
| Fixed:Bernoulli | 200 | power80 | `~.` | lik_ratio | 0.616 | 0.94 | 0.938 | ok |
| Fixed:Bernoulli | 50 | power20 | `~.` | score | 0.173 | 0.908 | 0.9 | ok |
| Fixed:Bernoulli | 200 | power20 | `~.` | score | 0.188 | 0.936 | 0.938 | ok |
| Fixed:Bernoulli | 50 | power50 | `~.` | score | 0.365 | 0.878 | 0.9 | ok |
| Fixed:Bernoulli | 200 | power50 | `~.` | score | 0.381 | 0.928 | 0.938 | ok |
| Fixed:Bernoulli | 50 | power80 | `~.` | score | 0.56 | 0.888 | 0.9 | ok |
| Fixed:Bernoulli | 200 | power80 | `~.` | score | 0.636 | 0.934 | 0.938 | ok |
| Fixed:Bernoulli | 50 | power20 | `~.` | wald | 0.115 | 0.973 | 0.9 | ok |
| Fixed:Bernoulli | 200 | power20 | `~.` | wald | 0.163 | 0.955 | 0.938 | ok |
| Fixed:Bernoulli | 50 | power50 | `~.` | wald | 0.228 | 0.978 | 0.9 | ok |
| Fixed:Bernoulli | 200 | power50 | `~.` | wald | 0.351 | 0.953 | 0.938 | ok |
| Fixed:Bernoulli | 50 | power80 | `~.` | wald | 0.346 | 0.928 | 0.9 | ok |
| Fixed:Bernoulli | 200 | power80 | `~.` | wald | 0.596 | 0.947 | 0.938 | ok |
| Fixed:Bernoulli | 50 | power20 | `~1` | gradient | 0.113 | 0.952 | 0.9 | ok |
| Fixed:Bernoulli | 200 | power20 | `~1` | gradient | 0.138 | 0.958 | 0.938 | ok |
| Fixed:Bernoulli | 50 | power50 | `~1` | gradient | 0.23 | 0.958 | 0.9 | ok |
| Fixed:Bernoulli | 200 | power50 | `~1` | gradient | 0.252 | 0.956 | 0.938 | ok |
| Fixed:Bernoulli | 50 | power80 | `~1` | gradient | 0.424 | 0.966 | 0.9 | ok |
| Fixed:Bernoulli | 200 | power80 | `~1` | gradient | 0.432 | 0.968 | 0.938 | ok |
| Fixed:Bernoulli | 50 | power20 | `~1` | lik_ratio | 0.13 | 0.947 | 0.9 | ok |
| Fixed:Bernoulli | 200 | power20 | `~1` | lik_ratio | 0.144 | 0.956 | 0.938 | ok |
| Fixed:Bernoulli | 50 | power50 | `~1` | lik_ratio | 0.237 | 0.961 | 0.9 | ok |
| Fixed:Bernoulli | 200 | power50 | `~1` | lik_ratio | 0.253 | 0.954 | 0.938 | ok |
| Fixed:Bernoulli | 50 | power80 | `~1` | lik_ratio | 0.447 | 0.964 | 0.9 | ok |
| Fixed:Bernoulli | 200 | power80 | `~1` | lik_ratio | 0.437 | 0.966 | 0.938 | ok |
| Fixed:Bernoulli | 50 | power20 | `~1` | score | 0.148 | 0.929 | 0.9 | ok |
| Fixed:Bernoulli | 200 | power20 | `~1` | score | 0.148 | 0.952 | 0.938 | ok |
| Fixed:Bernoulli | 50 | power50 | `~1` | score | 0.266 | 0.933 | 0.9 | ok |
| Fixed:Bernoulli | 200 | power50 | `~1` | score | 0.268 | 0.952 | 0.938 | ok |
| Fixed:Bernoulli | 50 | power80 | `~1` | score | 0.466 | 0.937 | 0.9 | ok |
| Fixed:Bernoulli | 200 | power80 | `~1` | score | 0.456 | 0.956 | 0.938 | ok |
| Fixed:Bernoulli | 50 | power20 | `~1` | wald | 0.105 | 0.974 | 0.9 | ok |
| Fixed:Bernoulli | 200 | power20 | `~1` | wald | 0.134 | 0.96 | 0.938 | ok |
| Fixed:Bernoulli | 50 | power50 | `~1` | wald | 0.218 | 0.974 | 0.9 | ok |
| Fixed:Bernoulli | 200 | power50 | `~1` | wald | 0.251 | 0.96 | 0.938 | ok |
| Fixed:Bernoulli | 50 | power80 | `~1` | wald | 0.399 | 0.967 | 0.9 | ok |
| Fixed:Bernoulli | 200 | power80 | `~1` | wald | 0.43 | 0.972 | 0.938 | ok |
| Fixed:Bernoulli@0.2 | 50 | power20 | `~.` | gradient | 0.131 | 0.92 | 0.9 | ok |
| Fixed:Bernoulli@0.2 | 200 | power20 | `~.` | gradient | 0.128 | 0.948 | 0.938 | ok |
| Fixed:Bernoulli@0.2 | 50 | power50 | `~.` | gradient | 0.255 | 0.924 | 0.9 | ok |
| Fixed:Bernoulli@0.2 | 200 | power50 | `~.` | gradient | 0.278 | 0.946 | 0.938 | ok |
| Fixed:Bernoulli@0.2 | 50 | power80 | `~.` | gradient | 0.38 | 0.934 | 0.9 | ok |
| Fixed:Bernoulli@0.2 | 200 | power80 | `~.` | gradient | 0.46 | 0.942 | 0.938 | ok |
| Fixed:Bernoulli@0.2 | 50 | power20 | `~.` | lik_ratio | 0.159 | 0.916 | 0.9 | ok |
| Fixed:Bernoulli@0.2 | 200 | power20 | `~.` | lik_ratio | 0.132 | 0.946 | 0.938 | ok |
| Fixed:Bernoulli@0.2 | 50 | power50 | `~.` | lik_ratio | 0.282 | 0.915 | 0.9 | ok |
| Fixed:Bernoulli@0.2 | 200 | power50 | `~.` | lik_ratio | 0.286 | 0.944 | 0.938 | ok |
| Fixed:Bernoulli@0.2 | 50 | power80 | `~.` | lik_ratio | 0.382 | 0.928 | 0.9 | ok |
| Fixed:Bernoulli@0.2 | 200 | power80 | `~.` | lik_ratio | 0.464 | 0.944 | 0.938 | ok |
| Fixed:Bernoulli@0.2 | 50 | power20 | `~.` | score | 0.181 | 0.894 | 0.9 | ok |
| Fixed:Bernoulli@0.2 | 200 | power20 | `~.` | score | 0.136 | 0.944 | 0.938 | ok |
| Fixed:Bernoulli@0.2 | 50 | power50 | `~.` | score | 0.29 | 0.899 | 0.9 | ok |
| Fixed:Bernoulli@0.2 | 200 | power50 | `~.` | score | 0.288 | 0.942 | 0.938 | ok |
| Fixed:Bernoulli@0.2 | 50 | power80 | `~.` | score | 0.401 | 0.889 | 0.9 | ok |
| Fixed:Bernoulli@0.2 | 200 | power80 | `~.` | score | 0.474 | 0.936 | 0.938 | ok |
| Fixed:Bernoulli@0.2 | 50 | power20 | `~.` | wald | 0.0604 | 0.967 | 0.9 | ok |
| Fixed:Bernoulli@0.2 | 200 | power20 | `~.` | wald | 0.109 | 0.947 | 0.938 | ok |
| Fixed:Bernoulli@0.2 | 50 | power50 | `~.` | wald | 0.206 | 0.958 | 0.9 | ok |
| Fixed:Bernoulli@0.2 | 200 | power50 | `~.` | wald | 0.262 | 0.953 | 0.938 | ok |
| Fixed:Bernoulli@0.2 | 50 | power80 | `~.` | wald | 0.291 | 0.945 | 0.9 | ok |
| Fixed:Bernoulli@0.2 | 200 | power80 | `~.` | wald | 0.433 | 0.945 | 0.938 | ok |
| Fixed:Bernoulli@0.2 | 50 | power20 | `~1` | gradient | 0.0694 | 0.951 | 0.9 | ok |
| Fixed:Bernoulli@0.2 | 200 | power20 | `~1` | gradient | 0.094 | 0.95 | 0.938 | ok |
| Fixed:Bernoulli@0.2 | 50 | power50 | `~1` | gradient | 0.154 | 0.953 | 0.9 | ok |
| Fixed:Bernoulli@0.2 | 200 | power50 | `~1` | gradient | 0.162 | 0.944 | 0.938 | ok |
| Fixed:Bernoulli@0.2 | 50 | power80 | `~1` | gradient | 0.273 | 0.957 | 0.9 | ok |
| Fixed:Bernoulli@0.2 | 200 | power80 | `~1` | gradient | 0.328 | 0.94 | 0.938 | ok |
| Fixed:Bernoulli@0.2 | 50 | power20 | `~1` | lik_ratio | 0.0794 | 0.949 | 0.9 | ok |
| Fixed:Bernoulli@0.2 | 200 | power20 | `~1` | lik_ratio | 0.0962 | 0.946 | 0.938 | ok |
| Fixed:Bernoulli@0.2 | 50 | power50 | `~1` | lik_ratio | 0.174 | 0.957 | 0.9 | ok |
| Fixed:Bernoulli@0.2 | 200 | power50 | `~1` | lik_ratio | 0.166 | 0.942 | 0.938 | ok |
| Fixed:Bernoulli@0.2 | 50 | power80 | `~1` | lik_ratio | 0.284 | 0.957 | 0.9 | ok |
| Fixed:Bernoulli@0.2 | 200 | power80 | `~1` | lik_ratio | 0.331 | 0.94 | 0.938 | ok |
| Fixed:Bernoulli@0.2 | 50 | power20 | `~1` | score | 0.103 | 0.937 | 0.9 | ok |
| Fixed:Bernoulli@0.2 | 200 | power20 | `~1` | score | 0.1 | 0.938 | 0.938 | ok |
| Fixed:Bernoulli@0.2 | 50 | power50 | `~1` | score | 0.206 | 0.931 | 0.9 | ok |
| Fixed:Bernoulli@0.2 | 200 | power50 | `~1` | score | 0.18 | 0.928 | 0.938 | ok |
| Fixed:Bernoulli@0.2 | 50 | power80 | `~1` | score | 0.316 | 0.938 | 0.9 | ok |
| Fixed:Bernoulli@0.2 | 200 | power80 | `~1` | score | 0.336 | 0.938 | 0.938 | ok |
| Fixed:Bernoulli@0.2 | 50 | power20 | `~1` | wald | 0.0873 | 0.943 | 0.9 | ok |
| Fixed:Bernoulli@0.2 | 200 | power20 | `~1` | wald | 0.088 | 0.954 | 0.938 | ok |
| Fixed:Bernoulli@0.2 | 50 | power50 | `~1` | wald | 0.166 | 0.94 | 0.9 | ok |
| Fixed:Bernoulli@0.2 | 200 | power50 | `~1` | wald | 0.174 | 0.952 | 0.938 | ok |
| Fixed:Bernoulli@0.2 | 50 | power80 | `~1` | wald | 0.302 | 0.95 | 0.9 | ok |
| Fixed:Bernoulli@0.2 | 200 | power80 | `~1` | wald | 0.318 | 0.95 | 0.938 | ok |
| Fixed:BinaryMatch | 50 | power20 | `~.` | gradient | 0.158 | 0.922 | 0.9 | ok |
| Fixed:BinaryMatch | 200 | power20 | `~.` | gradient | 0.146 | 0.942 | 0.938 | ok |
| Fixed:BinaryMatch | 50 | power50 | `~.` | gradient | 0.336 | 0.922 | 0.9 | ok |
| Fixed:BinaryMatch | 200 | power50 | `~.` | gradient | 0.37 | 0.946 | 0.938 | ok |
| Fixed:BinaryMatch | 50 | power80 | `~.` | gradient | 0.551 | 0.916 | 0.9 | ok |
| Fixed:BinaryMatch | 200 | power80 | `~.` | gradient | 0.63 | 0.94 | 0.938 | ok |
| Fixed:BinaryMatch | 50 | power20 | `~.` | lik_ratio | 0.19 | 0.918 | 0.9 | ok |
| Fixed:BinaryMatch | 200 | power20 | `~.` | lik_ratio | 0.152 | 0.938 | 0.938 | ok |
| Fixed:BinaryMatch | 50 | power50 | `~.` | lik_ratio | 0.353 | 0.92 | 0.9 | ok |
| Fixed:BinaryMatch | 200 | power50 | `~.` | lik_ratio | 0.382 | 0.944 | 0.938 | ok |
| Fixed:BinaryMatch | 50 | power80 | `~.` | lik_ratio | 0.539 | 0.908 | 0.9 | ok |
| Fixed:BinaryMatch | 200 | power80 | `~.` | lik_ratio | 0.628 | 0.938 | 0.938 | ok |
| Fixed:BinaryMatch | 50 | power20 | `~.` | score | 0.197 | 0.888 | 0.9 | ok |
| Fixed:BinaryMatch | 200 | power20 | `~.` | score | 0.158 | 0.934 | 0.938 | ok |
| Fixed:BinaryMatch | 50 | power50 | `~.` | score | 0.382 | 0.894 | 0.9 | ok |
| Fixed:BinaryMatch | 200 | power50 | `~.` | score | 0.386 | 0.936 | 0.938 | ok |
| Fixed:BinaryMatch | 50 | power80 | `~.` | score | 0.609 | 0.878 | 0.805 | ok |
| Fixed:BinaryMatch | 200 | power80 | `~.` | score | 0.642 | 0.93 | 0.938 | ok |
| Fixed:BinaryMatch | 50 | power20 | `~.` | wald | 0.0889 | 0.961 | 0.9 | ok |
| Fixed:BinaryMatch | 200 | power20 | `~.` | wald | 0.121 | 0.959 | 0.938 | ok |
| Fixed:BinaryMatch | 50 | power50 | `~.` | wald | 0.215 | 0.956 | 0.9 | ok |
| Fixed:BinaryMatch | 200 | power50 | `~.` | wald | 0.326 | 0.954 | 0.938 | ok |
| Fixed:BinaryMatch | 50 | power80 | `~.` | wald | 0.309 | 0.949 | 0.9 | ok |
| Fixed:BinaryMatch | 200 | power80 | `~.` | wald | 0.574 | 0.955 | 0.938 | ok |
| Fixed:BinaryMatch | 50 | power20 | `~1` | gradient | 0.0568 | 0.97 | 0.9 | ok |
| Fixed:BinaryMatch | 200 | power20 | `~1` | gradient | 0.07 | 0.968 | 0.938 | ok |
| Fixed:BinaryMatch | 50 | power50 | `~1` | gradient | 0.193 | 0.975 | 0.9 | ok |
| Fixed:BinaryMatch | 200 | power50 | `~1` | gradient | 0.216 | 0.974 | 0.938 | ok |
| Fixed:BinaryMatch | 50 | power80 | `~1` | gradient | 0.339 | 0.967 | 0.9 | ok |
| Fixed:BinaryMatch | 200 | power80 | `~1` | gradient | 0.444 | 0.97 | 0.938 | ok |
| Fixed:BinaryMatch | 50 | power20 | `~1` | lik_ratio | 0.0665 | 0.968 | 0.9 | ok |
| Fixed:BinaryMatch | 200 | power20 | `~1` | lik_ratio | 0.07 | 0.968 | 0.938 | ok |
| Fixed:BinaryMatch | 50 | power50 | `~1` | lik_ratio | 0.2 | 0.966 | 0.9 | ok |
| Fixed:BinaryMatch | 200 | power50 | `~1` | lik_ratio | 0.222 | 0.972 | 0.938 | ok |
| Fixed:BinaryMatch | 50 | power80 | `~1` | lik_ratio | 0.353 | 0.96 | 0.9 | ok |
| Fixed:BinaryMatch | 200 | power80 | `~1` | lik_ratio | 0.448 | 0.966 | 0.938 | ok |
| Fixed:BinaryMatch | 50 | power20 | `~1` | score | 0.0774 | 0.955 | 0.9 | ok |
| Fixed:BinaryMatch | 200 | power20 | `~1` | score | 0.078 | 0.966 | 0.938 | ok |
| Fixed:BinaryMatch | 50 | power50 | `~1` | score | 0.22 | 0.952 | 0.9 | ok |
| Fixed:BinaryMatch | 200 | power50 | `~1` | score | 0.24 | 0.97 | 0.938 | ok |
| Fixed:BinaryMatch | 50 | power80 | `~1` | score | 0.425 | 0.944 | 0.9 | ok |
| Fixed:BinaryMatch | 200 | power80 | `~1` | score | 0.466 | 0.962 | 0.938 | ok |
| Fixed:BinaryMatch | 50 | power20 | `~1` | wald | 0.0779 | 0.964 | 0.9 | ok |
| Fixed:BinaryMatch | 200 | power20 | `~1` | wald | 0.122 | 0.954 | 0.938 | ok |
| Fixed:BinaryMatch | 50 | power50 | `~1` | wald | 0.201 | 0.961 | 0.9 | ok |
| Fixed:BinaryMatch | 200 | power50 | `~1` | wald | 0.296 | 0.954 | 0.938 | ok |
| Fixed:BinaryMatch | 50 | power80 | `~1` | wald | 0.35 | 0.959 | 0.9 | ok |
| Fixed:BinaryMatch | 200 | power80 | `~1` | wald | 0.534 | 0.95 | 0.938 | ok |
| Fixed:Blocking | 50 | power20 | `~.` | gradient | 0.146 | 0.936 | 0.9 | ok |
| Fixed:Blocking | 200 | power20 | `~.` | gradient | 0.166 | 0.95 | 0.938 | ok |
| Fixed:Blocking | 50 | power50 | `~.` | gradient | 0.318 | 0.936 | 0.9 | ok |
| Fixed:Blocking | 200 | power50 | `~.` | gradient | 0.398 | 0.95 | 0.938 | ok |
| Fixed:Blocking | 50 | power80 | `~.` | gradient | 0.562 | 0.916 | 0.9 | ok |
| Fixed:Blocking | 200 | power80 | `~.` | gradient | 0.644 | 0.942 | 0.938 | ok |
| Fixed:Blocking | 50 | power20 | `~.` | lik_ratio | 0.197 | 0.93 | 0.9 | ok |
| Fixed:Blocking | 200 | power20 | `~.` | lik_ratio | 0.175 | 0.948 | 0.938 | ok |
| Fixed:Blocking | 50 | power50 | `~.` | lik_ratio | 0.353 | 0.928 | 0.9 | ok |
| Fixed:Blocking | 200 | power50 | `~.` | lik_ratio | 0.403 | 0.948 | 0.938 | ok |
| Fixed:Blocking | 50 | power80 | `~.` | lik_ratio | 0.589 | 0.912 | 0.9 | ok |
| Fixed:Blocking | 200 | power80 | `~.` | lik_ratio | 0.647 | 0.94 | 0.938 | ok |
| Fixed:Blocking | 50 | power20 | `~.` | score | 0.19 | 0.9 | 0.9 | ok |
| Fixed:Blocking | 200 | power20 | `~.` | score | 0.18 | 0.94 | 0.938 | ok |
| Fixed:Blocking | 50 | power50 | `~.` | score | 0.362 | 0.902 | 0.9 | ok |
| Fixed:Blocking | 200 | power50 | `~.` | score | 0.408 | 0.948 | 0.938 | ok |
| Fixed:Blocking | 50 | power80 | `~.` | score | 0.586 | 0.896 | 0.9 | ok |
| Fixed:Blocking | 200 | power80 | `~.` | score | 0.654 | 0.936 | 0.938 | ok |
| Fixed:Blocking | 50 | power20 | `~.` | wald | 0.131 | 0.977 | 0.9 | ok |
| Fixed:Blocking | 200 | power20 | `~.` | wald | 0.14 | 0.959 | 0.938 | ok |
| Fixed:Blocking | 50 | power50 | `~.` | wald | 0.232 | 0.961 | 0.9 | ok |
| Fixed:Blocking | 200 | power50 | `~.` | wald | 0.357 | 0.96 | 0.938 | ok |
| Fixed:Blocking | 50 | power80 | `~.` | wald | 0.374 | 0.954 | 0.9 | ok |
| Fixed:Blocking | 200 | power80 | `~.` | wald | 0.597 | 0.952 | 0.938 | ok |
| Fixed:Blocking | 50 | power20 | `~1` | gradient | 0.103 | 0.955 | 0.9 | ok |
| Fixed:Blocking | 200 | power20 | `~1` | gradient | 0.108 | 0.97 | 0.938 | ok |
| Fixed:Blocking | 50 | power50 | `~1` | gradient | 0.232 | 0.946 | 0.9 | ok |
| Fixed:Blocking | 200 | power50 | `~1` | gradient | 0.27 | 0.974 | 0.938 | ok |
| Fixed:Blocking | 50 | power80 | `~1` | gradient | 0.403 | 0.955 | 0.9 | ok |
| Fixed:Blocking | 200 | power80 | `~1` | gradient | 0.502 | 0.976 | 0.938 | ok |
| Fixed:Blocking | 50 | power20 | `~1` | lik_ratio | 0.11 | 0.942 | 0.9 | ok |
| Fixed:Blocking | 200 | power20 | `~1` | lik_ratio | 0.11 | 0.97 | 0.938 | ok |
| Fixed:Blocking | 50 | power50 | `~1` | lik_ratio | 0.264 | 0.942 | 0.9 | ok |
| Fixed:Blocking | 200 | power50 | `~1` | lik_ratio | 0.279 | 0.972 | 0.938 | ok |
| Fixed:Blocking | 50 | power80 | `~1` | lik_ratio | 0.427 | 0.948 | 0.9 | ok |
| Fixed:Blocking | 200 | power80 | `~1` | lik_ratio | 0.511 | 0.976 | 0.938 | ok |
| Fixed:Blocking | 50 | power20 | `~1` | score | 0.135 | 0.919 | 0.9 | ok |
| Fixed:Blocking | 200 | power20 | `~1` | score | 0.12 | 0.966 | 0.938 | ok |
| Fixed:Blocking | 50 | power50 | `~1` | score | 0.291 | 0.913 | 0.9 | ok |
| Fixed:Blocking | 200 | power50 | `~1` | score | 0.296 | 0.968 | 0.938 | ok |
| Fixed:Blocking | 50 | power80 | `~1` | score | 0.483 | 0.923 | 0.9 | ok |
| Fixed:Blocking | 200 | power80 | `~1` | score | 0.518 | 0.968 | 0.938 | ok |
| Fixed:Blocking | 50 | power20 | `~1` | wald | 0.1 | 0.957 | 0.9 | ok |
| Fixed:Blocking | 200 | power20 | `~1` | wald | 0.1 | 0.972 | 0.938 | ok |
| Fixed:Blocking | 50 | power50 | `~1` | wald | 0.221 | 0.949 | 0.9 | ok |
| Fixed:Blocking | 200 | power50 | `~1` | wald | 0.26 | 0.98 | 0.938 | ok |
| Fixed:Blocking | 50 | power80 | `~1` | wald | 0.385 | 0.952 | 0.9 | ok |
| Fixed:Blocking | 200 | power80 | `~1` | wald | 0.508 | 0.978 | 0.938 | ok |
| Fixed:Blocking@0.2 | 50 | power20 | `~.` | gradient | 0.12 | 0.92 | 0.9 | ok |
| Fixed:Blocking@0.2 | 200 | power20 | `~.` | gradient | 0.136 | 0.93 | 0.938 | ok |
| Fixed:Blocking@0.2 | 50 | power50 | `~.` | gradient | 0.258 | 0.9 | 0.9 | ok |
| Fixed:Blocking@0.2 | 200 | power50 | `~.` | gradient | 0.252 | 0.928 | 0.938 | ok |
| Fixed:Blocking@0.2 | 50 | power80 | `~.` | gradient | 0.401 | 0.9 | 0.9 | ok |
| Fixed:Blocking@0.2 | 200 | power80 | `~.` | gradient | 0.452 | 0.926 | 0.938 | ok |
| Fixed:Blocking@0.2 | 50 | power20 | `~.` | lik_ratio | 0.162 | 0.924 | 0.9 | ok |
| Fixed:Blocking@0.2 | 200 | power20 | `~.` | lik_ratio | 0.141 | 0.93 | 0.938 | ok |
| Fixed:Blocking@0.2 | 50 | power50 | `~.` | lik_ratio | 0.281 | 0.898 | 0.9 | ok |
| Fixed:Blocking@0.2 | 200 | power50 | `~.` | lik_ratio | 0.255 | 0.928 | 0.938 | ok |
| Fixed:Blocking@0.2 | 50 | power80 | `~.` | lik_ratio | 0.409 | 0.904 | 0.9 | ok |
| Fixed:Blocking@0.2 | 200 | power80 | `~.` | lik_ratio | 0.458 | 0.926 | 0.938 | ok |
| Fixed:Blocking@0.2 | 50 | power20 | `~.` | score | 0.147 | 0.884 | 0.9 | ok |
| Fixed:Blocking@0.2 | 200 | power20 | `~.` | score | 0.142 | 0.92 | 0.938 | ok |
| Fixed:Blocking@0.2 | 50 | power50 | `~.` | score | 0.29 | 0.876 | 0.9 | ok |
| Fixed:Blocking@0.2 | 200 | power50 | `~.` | score | 0.269 | 0.922 | 0.938 | ok |
| Fixed:Blocking@0.2 | 50 | power80 | `~.` | score | 0.452 | 0.878 | 0.9 | ok |
| Fixed:Blocking@0.2 | 200 | power80 | `~.` | score | 0.47 | 0.914 | 0.938 | ok |
| Fixed:Blocking@0.2 | 50 | power20 | `~.` | wald | 0.109 | 0.983 | 0.9 | ok |
| Fixed:Blocking@0.2 | 200 | power20 | `~.` | wald | 0.121 | 0.929 | 0.938 | ok |
| Fixed:Blocking@0.2 | 50 | power50 | `~.` | wald | 0.181 | 0.984 | 0.9 | ok |
| Fixed:Blocking@0.2 | 200 | power50 | `~.` | wald | 0.228 | 0.935 | 0.938 | ok |
| Fixed:Blocking@0.2 | 50 | power80 | `~.` | wald | 0.287 | 0.972 | 0.9 | ok |
| Fixed:Blocking@0.2 | 200 | power80 | `~.` | wald | 0.397 | 0.935 | 0.938 | ok |
| Fixed:Blocking@0.2 | 50 | power20 | `~1` | gradient | 0.0953 | 0.942 | 0.9 | ok |
| Fixed:Blocking@0.2 | 200 | power20 | `~1` | gradient | 0.096 | 0.938 | 0.938 | ok |
| Fixed:Blocking@0.2 | 50 | power50 | `~1` | gradient | 0.17 | 0.954 | 0.9 | ok |
| Fixed:Blocking@0.2 | 200 | power50 | `~1` | gradient | 0.186 | 0.938 | 0.938 | ok |
| Fixed:Blocking@0.2 | 50 | power80 | `~1` | gradient | 0.285 | 0.951 | 0.9 | ok |
| Fixed:Blocking@0.2 | 200 | power80 | `~1` | gradient | 0.322 | 0.94 | 0.938 | ok |
| Fixed:Blocking@0.2 | 50 | power20 | `~1` | lik_ratio | 0.0971 | 0.936 | 0.9 | ok |
| Fixed:Blocking@0.2 | 200 | power20 | `~1` | lik_ratio | 0.096 | 0.936 | 0.938 | ok |
| Fixed:Blocking@0.2 | 50 | power50 | `~1` | lik_ratio | 0.176 | 0.951 | 0.9 | ok |
| Fixed:Blocking@0.2 | 200 | power50 | `~1` | lik_ratio | 0.192 | 0.936 | 0.938 | ok |
| Fixed:Blocking@0.2 | 50 | power80 | `~1` | lik_ratio | 0.291 | 0.944 | 0.9 | ok |
| Fixed:Blocking@0.2 | 200 | power80 | `~1` | lik_ratio | 0.322 | 0.94 | 0.938 | ok |
| Fixed:Blocking@0.2 | 50 | power20 | `~1` | score | 0.113 | 0.92 | 0.9 | ok |
| Fixed:Blocking@0.2 | 200 | power20 | `~1` | score | 0.112 | 0.928 | 0.938 | ok |
| Fixed:Blocking@0.2 | 50 | power50 | `~1` | score | 0.207 | 0.925 | 0.9 | ok |
| Fixed:Blocking@0.2 | 200 | power50 | `~1` | score | 0.206 | 0.932 | 0.938 | ok |
| Fixed:Blocking@0.2 | 50 | power80 | `~1` | score | 0.319 | 0.915 | 0.9 | ok |
| Fixed:Blocking@0.2 | 200 | power80 | `~1` | score | 0.34 | 0.936 | 0.938 | ok |
| Fixed:Blocking@0.2 | 50 | power20 | `~1` | wald | 0.106 | 0.94 | 0.9 | ok |
| Fixed:Blocking@0.2 | 200 | power20 | `~1` | wald | 0.094 | 0.934 | 0.938 | ok |
| Fixed:Blocking@0.2 | 50 | power50 | `~1` | wald | 0.182 | 0.949 | 0.9 | ok |
| Fixed:Blocking@0.2 | 200 | power50 | `~1` | wald | 0.186 | 0.932 | 0.938 | ok |
| Fixed:Blocking@0.2 | 50 | power80 | `~1` | wald | 0.277 | 0.941 | 0.9 | ok |
| Fixed:Blocking@0.2 | 200 | power80 | `~1` | wald | 0.316 | 0.936 | 0.938 | ok |
| Fixed:Greedy | 50 | power20 | `~.` | gradient | 0.158 | 0.94 | 0.9 | ok |
| Fixed:Greedy | 200 | power20 | `~.` | gradient | 0.138 | 0.934 | 0.938 | ok |
| Fixed:Greedy | 50 | power50 | `~.` | gradient | 0.352 | 0.944 | 0.9 | ok |
| Fixed:Greedy | 200 | power50 | `~.` | gradient | 0.356 | 0.948 | 0.938 | ok |
| Fixed:Greedy | 50 | power80 | `~.` | gradient | 0.584 | 0.922 | 0.9 | ok |
| Fixed:Greedy | 200 | power80 | `~.` | gradient | 0.58 | 0.928 | 0.938 | ok |
| Fixed:Greedy | 50 | power20 | `~.` | lik_ratio | 0.195 | 0.938 | 0.9 | ok |
| Fixed:Greedy | 200 | power20 | `~.` | lik_ratio | 0.137 | 0.934 | 0.938 | ok |
| Fixed:Greedy | 50 | power50 | `~.` | lik_ratio | 0.381 | 0.926 | 0.9 | ok |
| Fixed:Greedy | 200 | power50 | `~.` | lik_ratio | 0.36 | 0.938 | 0.938 | ok |
| Fixed:Greedy | 50 | power80 | `~.` | lik_ratio | 0.579 | 0.922 | 0.9 | ok |
| Fixed:Greedy | 200 | power80 | `~.` | lik_ratio | 0.592 | 0.926 | 0.938 | ok |
| Fixed:Greedy | 50 | power20 | `~.` | score | 0.194 | 0.912 | 0.9 | ok |
| Fixed:Greedy | 200 | power20 | `~.` | score | 0.154 | 0.92 | 0.938 | ok |
| Fixed:Greedy | 50 | power50 | `~.` | score | 0.406 | 0.91 | 0.9 | ok |
| Fixed:Greedy | 200 | power50 | `~.` | score | 0.378 | 0.93 | 0.938 | ok |
| Fixed:Greedy | 50 | power80 | `~.` | score | 0.608 | 0.886 | 0.9 | ok |
| Fixed:Greedy | 200 | power80 | `~.` | score | 0.609 | 0.914 | 0.938 | ok |
| Fixed:Greedy | 50 | power20 | `~.` | wald | 0.0882 | 0.965 | 0.9 | ok |
| Fixed:Greedy | 200 | power20 | `~.` | wald | 0.129 | 0.944 | 0.938 | ok |
| Fixed:Greedy | 50 | power50 | `~.` | wald | 0.232 | 0.967 | 0.9 | ok |
| Fixed:Greedy | 200 | power50 | `~.` | wald | 0.331 | 0.951 | 0.938 | ok |
| Fixed:Greedy | 50 | power80 | `~.` | wald | 0.479 | 0.927 | 0.9 | ok |
| Fixed:Greedy | 200 | power80 | `~.` | wald | 0.561 | 0.94 | 0.938 | ok |
| Fixed:Greedy | 50 | power20 | `~1` | gradient | 0.0636 | 0.968 | 0.9 | ok |
| Fixed:Greedy | 200 | power20 | `~1` | gradient | 0.076 | 0.97 | 0.938 | ok |
| Fixed:Greedy | 50 | power50 | `~1` | gradient | 0.17 | 0.977 | 0.9 | ok |
| Fixed:Greedy | 200 | power50 | `~1` | gradient | 0.21 | 0.97 | 0.938 | ok |
| Fixed:Greedy | 50 | power80 | `~1` | gradient | 0.385 | 0.973 | 0.9 | ok |
| Fixed:Greedy | 200 | power80 | `~1` | gradient | 0.424 | 0.968 | 0.938 | ok |
| Fixed:Greedy | 50 | power20 | `~1` | lik_ratio | 0.0629 | 0.97 | 0.9 | ok |
| Fixed:Greedy | 200 | power20 | `~1` | lik_ratio | 0.082 | 0.97 | 0.938 | ok |
| Fixed:Greedy | 50 | power50 | `~1` | lik_ratio | 0.174 | 0.98 | 0.9 | ok |
| Fixed:Greedy | 200 | power50 | `~1` | lik_ratio | 0.216 | 0.966 | 0.938 | ok |
| Fixed:Greedy | 50 | power80 | `~1` | lik_ratio | 0.381 | 0.973 | 0.9 | ok |
| Fixed:Greedy | 200 | power80 | `~1` | lik_ratio | 0.43 | 0.968 | 0.938 | ok |
| Fixed:Greedy | 50 | power20 | `~1` | score | 0.1 | 0.964 | 0.9 | ok |
| Fixed:Greedy | 200 | power20 | `~1` | score | 0.09 | 0.968 | 0.938 | ok |
| Fixed:Greedy | 50 | power50 | `~1` | score | 0.207 | 0.966 | 0.9 | ok |
| Fixed:Greedy | 200 | power50 | `~1` | score | 0.234 | 0.966 | 0.938 | ok |
| Fixed:Greedy | 50 | power80 | `~1` | score | 0.412 | 0.968 | 0.9 | ok |
| Fixed:Greedy | 200 | power80 | `~1` | score | 0.444 | 0.962 | 0.938 | ok |
| Fixed:Greedy | 50 | power20 | `~1` | wald | 0.0434 | 0.982 | 0.9 | ok |
| Fixed:Greedy | 200 | power20 | `~1` | wald | 0.076 | 0.97 | 0.938 | ok |
| Fixed:Greedy | 50 | power50 | `~1` | wald | 0.149 | 0.987 | 0.9 | ok |
| Fixed:Greedy | 200 | power50 | `~1` | wald | 0.208 | 0.972 | 0.938 | ok |
| Fixed:Greedy | 50 | power80 | `~1` | wald | 0.35 | 0.985 | 0.9 | ok |
| Fixed:Greedy | 200 | power80 | `~1` | wald | 0.406 | 0.972 | 0.938 | ok |
| Fixed:Greedy@0.2 | 50 | power20 | `~.` | gradient | 0.114 | 0.914 | 0.9 | ok |
| Fixed:Greedy@0.2 | 200 | power20 | `~.` | gradient | 0.12 | 0.936 | 0.938 | ok |
| Fixed:Greedy@0.2 | 50 | power50 | `~.` | gradient | 0.226 | 0.908 | 0.9 | ok |
| Fixed:Greedy@0.2 | 200 | power50 | `~.` | gradient | 0.262 | 0.934 | 0.938 | ok |
| Fixed:Greedy@0.2 | 50 | power80 | `~.` | gradient | 0.417 | 0.9 | 0.9 | ok |
| Fixed:Greedy@0.2 | 200 | power80 | `~.` | gradient | 0.444 | 0.93 | 0.938 | ok |
| Fixed:Greedy@0.2 | 50 | power20 | `~.` | lik_ratio | 0.159 | 0.906 | 0.9 | ok |
| Fixed:Greedy@0.2 | 200 | power20 | `~.` | lik_ratio | 0.122 | 0.934 | 0.938 | ok |
| Fixed:Greedy@0.2 | 50 | power50 | `~.` | lik_ratio | 0.262 | 0.912 | 0.9 | ok |
| Fixed:Greedy@0.2 | 200 | power50 | `~.` | lik_ratio | 0.266 | 0.938 | 0.938 | ok |
| Fixed:Greedy@0.2 | 50 | power80 | `~.` | lik_ratio | 0.427 | 0.896 | 0.9 | ok |
| Fixed:Greedy@0.2 | 200 | power80 | `~.` | lik_ratio | 0.447 | 0.93 | 0.938 | ok |
| Fixed:Greedy@0.2 | 50 | power20 | `~.` | score | 0.156 | 0.876 | 0.9 | ok |
| Fixed:Greedy@0.2 | 200 | power20 | `~.` | score | 0.126 | 0.924 | 0.938 | ok |
| Fixed:Greedy@0.2 | 50 | power50 | `~.` | score | 0.265 | 0.878 | 0.9 | ok |
| Fixed:Greedy@0.2 | 200 | power50 | `~.` | score | 0.268 | 0.932 | 0.938 | ok |
| Fixed:Greedy@0.2 | 50 | power80 | `~.` | score | 0.438 | 0.863 | 0.9 | ok |
| Fixed:Greedy@0.2 | 200 | power80 | `~.` | score | 0.46 | 0.924 | 0.938 | ok |
| Fixed:Greedy@0.2 | 50 | power20 | `~.` | wald | 0.0732 | 0.963 | 0.9 | ok |
| Fixed:Greedy@0.2 | 200 | power20 | `~.` | wald | 0.115 | 0.932 | 0.938 | ok |
| Fixed:Greedy@0.2 | 50 | power50 | `~.` | wald | 0.192 | 0.944 | 0.9 | ok |
| Fixed:Greedy@0.2 | 200 | power50 | `~.` | wald | 0.24 | 0.934 | 0.938 | ok |
| Fixed:Greedy@0.2 | 50 | power80 | `~.` | wald | 0.302 | 0.937 | 0.9 | ok |
| Fixed:Greedy@0.2 | 200 | power80 | `~.` | wald | 0.426 | 0.938 | 0.938 | ok |
| Fixed:Greedy@0.2 | 50 | power20 | `~1` | gradient | 0.0488 | 0.971 | 0.9 | ok |
| Fixed:Greedy@0.2 | 200 | power20 | `~1` | gradient | 0.054 | 0.974 | 0.938 | ok |
| Fixed:Greedy@0.2 | 50 | power50 | `~1` | gradient | 0.13 | 0.969 | 0.9 | ok |
| Fixed:Greedy@0.2 | 200 | power50 | `~1` | gradient | 0.142 | 0.97 | 0.938 | ok |
| Fixed:Greedy@0.2 | 50 | power80 | `~1` | gradient | 0.241 | 0.957 | 0.9 | ok |
| Fixed:Greedy@0.2 | 200 | power80 | `~1` | gradient | 0.296 | 0.97 | 0.938 | ok |
| Fixed:Greedy@0.2 | 50 | power20 | `~1` | lik_ratio | 0.0608 | 0.973 | 0.9 | ok |
| Fixed:Greedy@0.2 | 200 | power20 | `~1` | lik_ratio | 0.054 | 0.972 | 0.938 | ok |
| Fixed:Greedy@0.2 | 50 | power50 | `~1` | lik_ratio | 0.138 | 0.969 | 0.9 | ok |
| Fixed:Greedy@0.2 | 200 | power50 | `~1` | lik_ratio | 0.148 | 0.97 | 0.938 | ok |
| Fixed:Greedy@0.2 | 50 | power80 | `~1` | lik_ratio | 0.251 | 0.959 | 0.9 | ok |
| Fixed:Greedy@0.2 | 200 | power80 | `~1` | lik_ratio | 0.298 | 0.97 | 0.938 | ok |
| Fixed:Greedy@0.2 | 50 | power20 | `~1` | score | 0.0776 | 0.96 | 0.9 | ok |
| Fixed:Greedy@0.2 | 200 | power20 | `~1` | score | 0.068 | 0.968 | 0.938 | ok |
| Fixed:Greedy@0.2 | 50 | power50 | `~1` | score | 0.16 | 0.942 | 0.9 | ok |
| Fixed:Greedy@0.2 | 200 | power50 | `~1` | score | 0.154 | 0.968 | 0.938 | ok |
| Fixed:Greedy@0.2 | 50 | power80 | `~1` | score | 0.3 | 0.943 | 0.9 | ok |
| Fixed:Greedy@0.2 | 200 | power80 | `~1` | score | 0.308 | 0.968 | 0.938 | ok |
| Fixed:Greedy@0.2 | 50 | power20 | `~1` | wald | 0.0602 | 0.982 | 0.9 | ok |
| Fixed:Greedy@0.2 | 200 | power20 | `~1` | wald | 0.056 | 0.978 | 0.938 | ok |
| Fixed:Greedy@0.2 | 50 | power50 | `~1` | wald | 0.132 | 0.977 | 0.9 | ok |
| Fixed:Greedy@0.2 | 200 | power50 | `~1` | wald | 0.136 | 0.972 | 0.938 | ok |
| Fixed:Greedy@0.2 | 50 | power80 | `~1` | wald | 0.254 | 0.969 | 0.9 | ok |
| Fixed:Greedy@0.2 | 200 | power80 | `~1` | wald | 0.29 | 0.974 | 0.938 | ok |
| Fixed:GreedyDOptimal | 50 | power20 | `~.` | gradient | 0.158 | 0.94 | 0.9 | ok |
| Fixed:GreedyDOptimal | 200 | power20 | `~.` | gradient | 0.14 | 0.934 | 0.938 | ok |
| Fixed:GreedyDOptimal | 50 | power50 | `~.` | gradient | 0.352 | 0.944 | 0.9 | ok |
| Fixed:GreedyDOptimal | 200 | power50 | `~.` | gradient | 0.356 | 0.948 | 0.938 | ok |
| Fixed:GreedyDOptimal | 50 | power80 | `~.` | gradient | 0.584 | 0.922 | 0.9 | ok |
| Fixed:GreedyDOptimal | 200 | power80 | `~.` | gradient | 0.58 | 0.928 | 0.938 | ok |
| Fixed:GreedyDOptimal | 50 | power20 | `~.` | lik_ratio | 0.195 | 0.938 | 0.9 | ok |
| Fixed:GreedyDOptimal | 200 | power20 | `~.` | lik_ratio | 0.137 | 0.934 | 0.938 | ok |
| Fixed:GreedyDOptimal | 50 | power50 | `~.` | lik_ratio | 0.381 | 0.926 | 0.9 | ok |
| Fixed:GreedyDOptimal | 200 | power50 | `~.` | lik_ratio | 0.36 | 0.938 | 0.938 | ok |
| Fixed:GreedyDOptimal | 50 | power80 | `~.` | lik_ratio | 0.579 | 0.922 | 0.9 | ok |
| Fixed:GreedyDOptimal | 200 | power80 | `~.` | lik_ratio | 0.592 | 0.926 | 0.938 | ok |
| Fixed:GreedyDOptimal | 50 | power20 | `~.` | score | 0.194 | 0.912 | 0.9 | ok |
| Fixed:GreedyDOptimal | 200 | power20 | `~.` | score | 0.154 | 0.92 | 0.938 | ok |
| Fixed:GreedyDOptimal | 50 | power50 | `~.` | score | 0.406 | 0.91 | 0.9 | ok |
| Fixed:GreedyDOptimal | 200 | power50 | `~.` | score | 0.378 | 0.93 | 0.938 | ok |
| Fixed:GreedyDOptimal | 50 | power80 | `~.` | score | 0.608 | 0.886 | 0.9 | ok |
| Fixed:GreedyDOptimal | 200 | power80 | `~.` | score | 0.609 | 0.914 | 0.938 | ok |
| Fixed:GreedyDOptimal | 50 | power20 | `~.` | wald | 0.0882 | 0.965 | 0.9 | ok |
| Fixed:GreedyDOptimal | 200 | power20 | `~.` | wald | 0.131 | 0.944 | 0.938 | ok |
| Fixed:GreedyDOptimal | 50 | power50 | `~.` | wald | 0.232 | 0.967 | 0.9 | ok |
| Fixed:GreedyDOptimal | 200 | power50 | `~.` | wald | 0.33 | 0.951 | 0.938 | ok |
| Fixed:GreedyDOptimal | 50 | power80 | `~.` | wald | 0.479 | 0.927 | 0.9 | ok |
| Fixed:GreedyDOptimal | 200 | power80 | `~.` | wald | 0.562 | 0.94 | 0.938 | ok |
| Fixed:GreedyDOptimal | 50 | power20 | `~1` | gradient | 0.0636 | 0.968 | 0.9 | ok |
| Fixed:GreedyDOptimal | 200 | power20 | `~1` | gradient | 0.074 | 0.97 | 0.938 | ok |
| Fixed:GreedyDOptimal | 50 | power50 | `~1` | gradient | 0.17 | 0.977 | 0.9 | ok |
| Fixed:GreedyDOptimal | 200 | power50 | `~1` | gradient | 0.21 | 0.97 | 0.938 | ok |
| Fixed:GreedyDOptimal | 50 | power80 | `~1` | gradient | 0.385 | 0.973 | 0.9 | ok |
| Fixed:GreedyDOptimal | 200 | power80 | `~1` | gradient | 0.422 | 0.968 | 0.938 | ok |
| Fixed:GreedyDOptimal | 50 | power20 | `~1` | lik_ratio | 0.0629 | 0.97 | 0.9 | ok |
| Fixed:GreedyDOptimal | 200 | power20 | `~1` | lik_ratio | 0.08 | 0.97 | 0.938 | ok |
| Fixed:GreedyDOptimal | 50 | power50 | `~1` | lik_ratio | 0.174 | 0.98 | 0.9 | ok |
| Fixed:GreedyDOptimal | 200 | power50 | `~1` | lik_ratio | 0.216 | 0.966 | 0.938 | ok |
| Fixed:GreedyDOptimal | 50 | power80 | `~1` | lik_ratio | 0.381 | 0.973 | 0.9 | ok |
| Fixed:GreedyDOptimal | 200 | power80 | `~1` | lik_ratio | 0.428 | 0.968 | 0.938 | ok |
| Fixed:GreedyDOptimal | 50 | power20 | `~1` | score | 0.1 | 0.964 | 0.9 | ok |
| Fixed:GreedyDOptimal | 200 | power20 | `~1` | score | 0.09 | 0.968 | 0.938 | ok |
| Fixed:GreedyDOptimal | 50 | power50 | `~1` | score | 0.207 | 0.966 | 0.9 | ok |
| Fixed:GreedyDOptimal | 200 | power50 | `~1` | score | 0.234 | 0.966 | 0.938 | ok |
| Fixed:GreedyDOptimal | 50 | power80 | `~1` | score | 0.412 | 0.968 | 0.9 | ok |
| Fixed:GreedyDOptimal | 200 | power80 | `~1` | score | 0.442 | 0.962 | 0.938 | ok |
| Fixed:GreedyDOptimal | 50 | power20 | `~1` | wald | 0.0434 | 0.982 | 0.9 | ok |
| Fixed:GreedyDOptimal | 200 | power20 | `~1` | wald | 0.074 | 0.97 | 0.938 | ok |
| Fixed:GreedyDOptimal | 50 | power50 | `~1` | wald | 0.149 | 0.987 | 0.9 | ok |
| Fixed:GreedyDOptimal | 200 | power50 | `~1` | wald | 0.208 | 0.972 | 0.938 | ok |
| Fixed:GreedyDOptimal | 50 | power80 | `~1` | wald | 0.35 | 0.985 | 0.9 | ok |
| Fixed:GreedyDOptimal | 200 | power80 | `~1` | wald | 0.404 | 0.972 | 0.938 | ok |
| Fixed:GreedyDOptimal@0.2 | 50 | power20 | `~.` | gradient | 0.114 | 0.914 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 200 | power20 | `~.` | gradient | 0.12 | 0.936 | 0.938 | ok |
| Fixed:GreedyDOptimal@0.2 | 50 | power50 | `~.` | gradient | 0.226 | 0.908 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 200 | power50 | `~.` | gradient | 0.262 | 0.936 | 0.938 | ok |
| Fixed:GreedyDOptimal@0.2 | 50 | power80 | `~.` | gradient | 0.417 | 0.9 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 200 | power80 | `~.` | gradient | 0.444 | 0.932 | 0.938 | ok |
| Fixed:GreedyDOptimal@0.2 | 50 | power20 | `~.` | lik_ratio | 0.159 | 0.906 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 200 | power20 | `~.` | lik_ratio | 0.122 | 0.934 | 0.938 | ok |
| Fixed:GreedyDOptimal@0.2 | 50 | power50 | `~.` | lik_ratio | 0.262 | 0.912 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 200 | power50 | `~.` | lik_ratio | 0.266 | 0.938 | 0.938 | ok |
| Fixed:GreedyDOptimal@0.2 | 50 | power80 | `~.` | lik_ratio | 0.427 | 0.896 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 200 | power80 | `~.` | lik_ratio | 0.447 | 0.932 | 0.938 | ok |
| Fixed:GreedyDOptimal@0.2 | 50 | power20 | `~.` | score | 0.156 | 0.876 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 200 | power20 | `~.` | score | 0.126 | 0.924 | 0.938 | ok |
| Fixed:GreedyDOptimal@0.2 | 50 | power50 | `~.` | score | 0.265 | 0.878 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 200 | power50 | `~.` | score | 0.268 | 0.934 | 0.938 | ok |
| Fixed:GreedyDOptimal@0.2 | 50 | power80 | `~.` | score | 0.438 | 0.863 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 200 | power80 | `~.` | score | 0.46 | 0.926 | 0.938 | ok |
| Fixed:GreedyDOptimal@0.2 | 50 | power20 | `~.` | wald | 0.0732 | 0.963 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 200 | power20 | `~.` | wald | 0.115 | 0.932 | 0.938 | ok |
| Fixed:GreedyDOptimal@0.2 | 50 | power50 | `~.` | wald | 0.192 | 0.944 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 200 | power50 | `~.` | wald | 0.24 | 0.934 | 0.938 | ok |
| Fixed:GreedyDOptimal@0.2 | 50 | power80 | `~.` | wald | 0.302 | 0.937 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 200 | power80 | `~.` | wald | 0.426 | 0.938 | 0.938 | ok |
| Fixed:GreedyDOptimal@0.2 | 50 | power20 | `~1` | gradient | 0.0488 | 0.971 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 200 | power20 | `~1` | gradient | 0.054 | 0.974 | 0.938 | ok |
| Fixed:GreedyDOptimal@0.2 | 50 | power50 | `~1` | gradient | 0.13 | 0.969 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 200 | power50 | `~1` | gradient | 0.142 | 0.97 | 0.938 | ok |
| Fixed:GreedyDOptimal@0.2 | 50 | power80 | `~1` | gradient | 0.241 | 0.957 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 200 | power80 | `~1` | gradient | 0.294 | 0.97 | 0.938 | ok |
| Fixed:GreedyDOptimal@0.2 | 50 | power20 | `~1` | lik_ratio | 0.0608 | 0.973 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 200 | power20 | `~1` | lik_ratio | 0.054 | 0.972 | 0.938 | ok |
| Fixed:GreedyDOptimal@0.2 | 50 | power50 | `~1` | lik_ratio | 0.138 | 0.969 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 200 | power50 | `~1` | lik_ratio | 0.148 | 0.97 | 0.938 | ok |
| Fixed:GreedyDOptimal@0.2 | 50 | power80 | `~1` | lik_ratio | 0.251 | 0.959 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 200 | power80 | `~1` | lik_ratio | 0.296 | 0.97 | 0.938 | ok |
| Fixed:GreedyDOptimal@0.2 | 50 | power20 | `~1` | score | 0.0776 | 0.96 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 200 | power20 | `~1` | score | 0.068 | 0.968 | 0.938 | ok |
| Fixed:GreedyDOptimal@0.2 | 50 | power50 | `~1` | score | 0.16 | 0.942 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 200 | power50 | `~1` | score | 0.154 | 0.968 | 0.938 | ok |
| Fixed:GreedyDOptimal@0.2 | 50 | power80 | `~1` | score | 0.3 | 0.943 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 200 | power80 | `~1` | score | 0.306 | 0.968 | 0.938 | ok |
| Fixed:GreedyDOptimal@0.2 | 50 | power20 | `~1` | wald | 0.0602 | 0.982 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 200 | power20 | `~1` | wald | 0.056 | 0.978 | 0.938 | ok |
| Fixed:GreedyDOptimal@0.2 | 50 | power50 | `~1` | wald | 0.132 | 0.977 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 200 | power50 | `~1` | wald | 0.136 | 0.97 | 0.938 | ok |
| Fixed:GreedyDOptimal@0.2 | 50 | power80 | `~1` | wald | 0.254 | 0.969 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 200 | power80 | `~1` | wald | 0.288 | 0.972 | 0.938 | ok |
| Fixed:iBCRD | 50 | power20 | `~.` | gradient | 0.112 | 0.934 | 0.9 | ok |
| Fixed:iBCRD | 200 | power20 | `~.` | gradient | 0.138 | 0.936 | 0.938 | ok |
| Fixed:iBCRD | 50 | power50 | `~.` | gradient | 0.305 | 0.938 | 0.9 | ok |
| Fixed:iBCRD | 200 | power50 | `~.` | gradient | 0.368 | 0.94 | 0.938 | ok |
| Fixed:iBCRD | 50 | power80 | `~.` | gradient | 0.564 | 0.918 | 0.9 | ok |
| Fixed:iBCRD | 200 | power80 | `~.` | gradient | 0.628 | 0.944 | 0.938 | ok |
| Fixed:iBCRD | 50 | power20 | `~.` | lik_ratio | 0.145 | 0.934 | 0.9 | ok |
| Fixed:iBCRD | 200 | power20 | `~.` | lik_ratio | 0.138 | 0.936 | 0.938 | ok |
| Fixed:iBCRD | 50 | power50 | `~.` | lik_ratio | 0.337 | 0.936 | 0.9 | ok |
| Fixed:iBCRD | 200 | power50 | `~.` | lik_ratio | 0.37 | 0.94 | 0.938 | ok |
| Fixed:iBCRD | 50 | power80 | `~.` | lik_ratio | 0.574 | 0.906 | 0.9 | ok |
| Fixed:iBCRD | 200 | power80 | `~.` | lik_ratio | 0.63 | 0.94 | 0.938 | ok |
| Fixed:iBCRD | 50 | power20 | `~.` | score | 0.154 | 0.914 | 0.9 | ok |
| Fixed:iBCRD | 200 | power20 | `~.` | score | 0.14 | 0.93 | 0.938 | ok |
| Fixed:iBCRD | 50 | power50 | `~.` | score | 0.363 | 0.91 | 0.9 | ok |
| Fixed:iBCRD | 200 | power50 | `~.` | score | 0.386 | 0.936 | 0.938 | ok |
| Fixed:iBCRD | 50 | power80 | `~.` | score | 0.585 | 0.88 | 0.9 | ok |
| Fixed:iBCRD | 200 | power80 | `~.` | score | 0.648 | 0.938 | 0.938 | ok |
| Fixed:iBCRD | 50 | power20 | `~.` | wald | 0.0847 | 0.983 | 0.9 | ok |
| Fixed:iBCRD | 200 | power20 | `~.` | wald | 0.113 | 0.952 | 0.938 | ok |
| Fixed:iBCRD | 50 | power50 | `~.` | wald | 0.239 | 0.961 | 0.9 | ok |
| Fixed:iBCRD | 200 | power50 | `~.` | wald | 0.336 | 0.949 | 0.938 | ok |
| Fixed:iBCRD | 50 | power80 | `~.` | wald | 0.326 | 0.914 | 0.9 | ok |
| Fixed:iBCRD | 200 | power80 | `~.` | wald | 0.593 | 0.947 | 0.938 | ok |
| Fixed:iBCRD | 50 | power20 | `~1` | gradient | 0.0899 | 0.951 | 0.9 | ok |
| Fixed:iBCRD | 200 | power20 | `~1` | gradient | 0.124 | 0.944 | 0.938 | ok |
| Fixed:iBCRD | 50 | power50 | `~1` | gradient | 0.237 | 0.955 | 0.9 | ok |
| Fixed:iBCRD | 200 | power50 | `~1` | gradient | 0.282 | 0.952 | 0.938 | ok |
| Fixed:iBCRD | 50 | power80 | `~1` | gradient | 0.396 | 0.957 | 0.9 | ok |
| Fixed:iBCRD | 200 | power80 | `~1` | gradient | 0.466 | 0.944 | 0.938 | ok |
| Fixed:iBCRD | 50 | power20 | `~1` | lik_ratio | 0.109 | 0.946 | 0.9 | ok |
| Fixed:iBCRD | 200 | power20 | `~1` | lik_ratio | 0.128 | 0.944 | 0.938 | ok |
| Fixed:iBCRD | 50 | power50 | `~1` | lik_ratio | 0.25 | 0.955 | 0.9 | ok |
| Fixed:iBCRD | 200 | power50 | `~1` | lik_ratio | 0.288 | 0.946 | 0.938 | ok |
| Fixed:iBCRD | 50 | power80 | `~1` | lik_ratio | 0.393 | 0.957 | 0.9 | ok |
| Fixed:iBCRD | 200 | power80 | `~1` | lik_ratio | 0.471 | 0.944 | 0.938 | ok |
| Fixed:iBCRD | 50 | power20 | `~1` | score | 0.155 | 0.926 | 0.9 | ok |
| Fixed:iBCRD | 200 | power20 | `~1` | score | 0.14 | 0.938 | 0.938 | ok |
| Fixed:iBCRD | 50 | power50 | `~1` | score | 0.271 | 0.93 | 0.9 | ok |
| Fixed:iBCRD | 200 | power50 | `~1` | score | 0.298 | 0.94 | 0.938 | ok |
| Fixed:iBCRD | 50 | power80 | `~1` | score | 0.436 | 0.921 | 0.9 | ok |
| Fixed:iBCRD | 200 | power80 | `~1` | score | 0.482 | 0.94 | 0.938 | ok |
| Fixed:iBCRD | 50 | power20 | `~1` | wald | 0.0793 | 0.954 | 0.9 | ok |
| Fixed:iBCRD | 200 | power20 | `~1` | wald | 0.118 | 0.948 | 0.938 | ok |
| Fixed:iBCRD | 50 | power50 | `~1` | wald | 0.224 | 0.964 | 0.9 | ok |
| Fixed:iBCRD | 200 | power50 | `~1` | wald | 0.276 | 0.952 | 0.938 | ok |
| Fixed:iBCRD | 50 | power80 | `~1` | wald | 0.37 | 0.959 | 0.9 | ok |
| Fixed:iBCRD | 200 | power80 | `~1` | wald | 0.46 | 0.95 | 0.938 | ok |
| Fixed:iBCRD@0.2 | 50 | power20 | `~.` | gradient | 0.106 | 0.94 | 0.9 | ok |
| Fixed:iBCRD@0.2 | 200 | power20 | `~.` | gradient | 0.13 | 0.948 | 0.938 | ok |
| Fixed:iBCRD@0.2 | 50 | power50 | `~.` | gradient | 0.206 | 0.922 | 0.9 | ok |
| Fixed:iBCRD@0.2 | 200 | power50 | `~.` | gradient | 0.274 | 0.946 | 0.938 | ok |
| Fixed:iBCRD@0.2 | 50 | power80 | `~.` | gradient | 0.355 | 0.914 | 0.9 | ok |
| Fixed:iBCRD@0.2 | 200 | power80 | `~.` | gradient | 0.478 | 0.95 | 0.938 | ok |
| Fixed:iBCRD@0.2 | 50 | power20 | `~.` | lik_ratio | 0.138 | 0.934 | 0.9 | ok |
| Fixed:iBCRD@0.2 | 200 | power20 | `~.` | lik_ratio | 0.131 | 0.944 | 0.938 | ok |
| Fixed:iBCRD@0.2 | 50 | power50 | `~.` | lik_ratio | 0.224 | 0.922 | 0.9 | ok |
| Fixed:iBCRD@0.2 | 200 | power50 | `~.` | lik_ratio | 0.278 | 0.946 | 0.938 | ok |
| Fixed:iBCRD@0.2 | 50 | power80 | `~.` | lik_ratio | 0.375 | 0.914 | 0.9 | ok |
| Fixed:iBCRD@0.2 | 200 | power80 | `~.` | lik_ratio | 0.479 | 0.946 | 0.938 | ok |
| Fixed:iBCRD@0.2 | 50 | power20 | `~.` | score | 0.151 | 0.91 | 0.9 | ok |
| Fixed:iBCRD@0.2 | 200 | power20 | `~.` | score | 0.132 | 0.942 | 0.938 | ok |
| Fixed:iBCRD@0.2 | 50 | power50 | `~.` | score | 0.238 | 0.886 | 0.9 | ok |
| Fixed:iBCRD@0.2 | 200 | power50 | `~.` | score | 0.29 | 0.938 | 0.938 | ok |
| Fixed:iBCRD@0.2 | 50 | power80 | `~.` | score | 0.405 | 0.896 | 0.9 | ok |
| Fixed:iBCRD@0.2 | 200 | power80 | `~.` | score | 0.494 | 0.94 | 0.938 | ok |
| Fixed:iBCRD@0.2 | 50 | power20 | `~.` | wald | 0.0838 | 0.988 | 0.9 | ok |
| Fixed:iBCRD@0.2 | 200 | power20 | `~.` | wald | 0.132 | 0.959 | 0.938 | ok |
| Fixed:iBCRD@0.2 | 50 | power50 | `~.` | wald | 0.183 | 0.976 | 0.9 | ok |
| Fixed:iBCRD@0.2 | 200 | power50 | `~.` | wald | 0.267 | 0.952 | 0.938 | ok |
| Fixed:iBCRD@0.2 | 50 | power80 | `~.` | wald | 0.307 | 0.994 | 0.9 | ok |
| Fixed:iBCRD@0.2 | 200 | power80 | `~.` | wald | 0.456 | 0.958 | 0.938 | ok |
| Fixed:iBCRD@0.2 | 50 | power20 | `~1` | gradient | 0.0647 | 0.942 | 0.9 | ok |
| Fixed:iBCRD@0.2 | 200 | power20 | `~1` | gradient | 0.126 | 0.95 | 0.938 | ok |
| Fixed:iBCRD@0.2 | 50 | power50 | `~1` | gradient | 0.138 | 0.942 | 0.9 | ok |
| Fixed:iBCRD@0.2 | 200 | power50 | `~1` | gradient | 0.192 | 0.954 | 0.938 | ok |
| Fixed:iBCRD@0.2 | 50 | power80 | `~1` | gradient | 0.238 | 0.928 | 0.9 | ok |
| Fixed:iBCRD@0.2 | 200 | power80 | `~1` | gradient | 0.344 | 0.958 | 0.938 | ok |
| Fixed:iBCRD@0.2 | 50 | power20 | `~1` | lik_ratio | 0.0769 | 0.935 | 0.9 | ok |
| Fixed:iBCRD@0.2 | 200 | power20 | `~1` | lik_ratio | 0.126 | 0.95 | 0.938 | ok |
| Fixed:iBCRD@0.2 | 50 | power50 | `~1` | lik_ratio | 0.146 | 0.931 | 0.9 | ok |
| Fixed:iBCRD@0.2 | 200 | power50 | `~1` | lik_ratio | 0.192 | 0.952 | 0.938 | ok |
| Fixed:iBCRD@0.2 | 50 | power80 | `~1` | lik_ratio | 0.242 | 0.926 | 0.9 | ok |
| Fixed:iBCRD@0.2 | 200 | power80 | `~1` | lik_ratio | 0.345 | 0.956 | 0.938 | ok |
| Fixed:iBCRD@0.2 | 50 | power20 | `~1` | score | 0.094 | 0.913 | 0.9 | ok |
| Fixed:iBCRD@0.2 | 200 | power20 | `~1` | score | 0.134 | 0.948 | 0.938 | ok |
| Fixed:iBCRD@0.2 | 50 | power50 | `~1` | score | 0.171 | 0.909 | 0.9 | ok |
| Fixed:iBCRD@0.2 | 200 | power50 | `~1` | score | 0.202 | 0.95 | 0.938 | ok |
| Fixed:iBCRD@0.2 | 50 | power80 | `~1` | score | 0.271 | 0.885 | 0.9 | ok |
| Fixed:iBCRD@0.2 | 200 | power80 | `~1` | score | 0.354 | 0.944 | 0.938 | ok |
| Fixed:iBCRD@0.2 | 50 | power20 | `~1` | wald | 0.0879 | 0.922 | 0.9 | ok |
| Fixed:iBCRD@0.2 | 200 | power20 | `~1` | wald | 0.108 | 0.946 | 0.938 | ok |
| Fixed:iBCRD@0.2 | 50 | power50 | `~1` | wald | 0.17 | 0.932 | 0.9 | ok |
| Fixed:iBCRD@0.2 | 200 | power50 | `~1` | wald | 0.208 | 0.95 | 0.938 | ok |
| Fixed:iBCRD@0.2 | 50 | power80 | `~1` | wald | 0.259 | 0.919 | 0.9 | ok |
| Fixed:iBCRD@0.2 | 200 | power80 | `~1` | wald | 0.34 | 0.954 | 0.938 | ok |
| Fixed:MatchingGreedyPairSwitching | 50 | power20 | `~.` | gradient | 0.136 | 0.928 | 0.9 | ok |
| Fixed:MatchingGreedyPairSwitching | 200 | power20 | `~.` | gradient | 0.158 | 0.956 | 0.938 | ok |
| Fixed:MatchingGreedyPairSwitching | 50 | power50 | `~.` | gradient | 0.361 | 0.936 | 0.9 | ok |
| Fixed:MatchingGreedyPairSwitching | 200 | power50 | `~.` | gradient | 0.38 | 0.956 | 0.938 | ok |
| Fixed:MatchingGreedyPairSwitching | 50 | power80 | `~.` | gradient | 0.555 | 0.912 | 0.9 | ok |
| Fixed:MatchingGreedyPairSwitching | 200 | power80 | `~.` | gradient | 0.614 | 0.956 | 0.938 | ok |
| Fixed:MatchingGreedyPairSwitching | 50 | power20 | `~.` | lik_ratio | 0.173 | 0.924 | 0.9 | ok |
| Fixed:MatchingGreedyPairSwitching | 200 | power20 | `~.` | lik_ratio | 0.156 | 0.954 | 0.938 | ok |
| Fixed:MatchingGreedyPairSwitching | 50 | power50 | `~.` | lik_ratio | 0.368 | 0.932 | 0.9 | ok |
| Fixed:MatchingGreedyPairSwitching | 200 | power50 | `~.` | lik_ratio | 0.39 | 0.952 | 0.938 | ok |
| Fixed:MatchingGreedyPairSwitching | 50 | power80 | `~.` | lik_ratio | 0.54 | 0.898 | 0.9 | ok |
| Fixed:MatchingGreedyPairSwitching | 200 | power80 | `~.` | lik_ratio | 0.618 | 0.956 | 0.938 | ok |
| Fixed:MatchingGreedyPairSwitching | 50 | power20 | `~.` | score | 0.193 | 0.902 | 0.9 | ok |
| Fixed:MatchingGreedyPairSwitching | 200 | power20 | `~.` | score | 0.166 | 0.95 | 0.938 | ok |
| Fixed:MatchingGreedyPairSwitching | 50 | power50 | `~.` | score | 0.392 | 0.89 | 0.9 | ok |
| Fixed:MatchingGreedyPairSwitching | 200 | power50 | `~.` | score | 0.4 | 0.946 | 0.938 | ok |
| Fixed:MatchingGreedyPairSwitching | 50 | power80 | `~.` | score | 0.565 | 0.866 | 0.9 | ok |
| Fixed:MatchingGreedyPairSwitching | 200 | power80 | `~.` | score | 0.632 | 0.954 | 0.938 | ok |
| Fixed:MatchingGreedyPairSwitching | 50 | power20 | `~.` | wald | 0.106 | 0.968 | 0.9 | ok |
| Fixed:MatchingGreedyPairSwitching | 200 | power20 | `~.` | wald | 0.13 | 0.962 | 0.938 | ok |
| Fixed:MatchingGreedyPairSwitching | 50 | power50 | `~.` | wald | 0.276 | 0.958 | 0.9 | ok |
| Fixed:MatchingGreedyPairSwitching | 200 | power50 | `~.` | wald | 0.35 | 0.97 | 0.938 | ok |
| Fixed:MatchingGreedyPairSwitching | 50 | power80 | `~.` | wald | 0.408 | 0.93 | 0.9 | ok |
| Fixed:MatchingGreedyPairSwitching | 200 | power80 | `~.` | wald | 0.58 | 0.968 | 0.938 | ok |
| Fixed:MatchingGreedyPairSwitching | 50 | power20 | `~1` | gradient | 0.0576 | 0.976 | 0.9 | ok |
| Fixed:MatchingGreedyPairSwitching | 200 | power20 | `~1` | gradient | 0.078 | 0.978 | 0.938 | ok |
| Fixed:MatchingGreedyPairSwitching | 50 | power50 | `~1` | gradient | 0.194 | 0.972 | 0.9 | ok |
| Fixed:MatchingGreedyPairSwitching | 200 | power50 | `~1` | gradient | 0.214 | 0.978 | 0.938 | ok |
| Fixed:MatchingGreedyPairSwitching | 50 | power80 | `~1` | gradient | 0.384 | 0.972 | 0.9 | ok |
| Fixed:MatchingGreedyPairSwitching | 200 | power80 | `~1` | gradient | 0.432 | 0.98 | 0.938 | ok |
| Fixed:MatchingGreedyPairSwitching | 50 | power20 | `~1` | lik_ratio | 0.0761 | 0.971 | 0.9 | ok |
| Fixed:MatchingGreedyPairSwitching | 200 | power20 | `~1` | lik_ratio | 0.08 | 0.978 | 0.938 | ok |
| Fixed:MatchingGreedyPairSwitching | 50 | power50 | `~1` | lik_ratio | 0.217 | 0.972 | 0.9 | ok |
| Fixed:MatchingGreedyPairSwitching | 200 | power50 | `~1` | lik_ratio | 0.216 | 0.978 | 0.938 | ok |
| Fixed:MatchingGreedyPairSwitching | 50 | power80 | `~1` | lik_ratio | 0.398 | 0.972 | 0.9 | ok |
| Fixed:MatchingGreedyPairSwitching | 200 | power80 | `~1` | lik_ratio | 0.438 | 0.98 | 0.938 | ok |
| Fixed:MatchingGreedyPairSwitching | 50 | power20 | `~1` | score | 0.1 | 0.951 | 0.9 | ok |
| Fixed:MatchingGreedyPairSwitching | 200 | power20 | `~1` | score | 0.088 | 0.976 | 0.938 | ok |
| Fixed:MatchingGreedyPairSwitching | 50 | power50 | `~1` | score | 0.242 | 0.956 | 0.9 | ok |
| Fixed:MatchingGreedyPairSwitching | 200 | power50 | `~1` | score | 0.234 | 0.972 | 0.938 | ok |
| Fixed:MatchingGreedyPairSwitching | 50 | power80 | `~1` | score | 0.427 | 0.957 | 0.9 | ok |
| Fixed:MatchingGreedyPairSwitching | 200 | power80 | `~1` | score | 0.466 | 0.976 | 0.938 | ok |
| Fixed:MatchingGreedyPairSwitching | 50 | power20 | `~1` | wald | 0.0495 | 0.988 | 0.9 | ok |
| Fixed:MatchingGreedyPairSwitching | 200 | power20 | `~1` | wald | 0.076 | 0.982 | 0.938 | ok |
| Fixed:MatchingGreedyPairSwitching | 50 | power50 | `~1` | wald | 0.182 | 0.978 | 0.9 | ok |
| Fixed:MatchingGreedyPairSwitching | 200 | power50 | `~1` | wald | 0.208 | 0.98 | 0.938 | ok |
| Fixed:MatchingGreedyPairSwitching | 50 | power80 | `~1` | wald | 0.363 | 0.979 | 0.9 | ok |
| Fixed:MatchingGreedyPairSwitching | 200 | power80 | `~1` | wald | 0.434 | 0.98 | 0.938 | ok |
| Fixed:Optimal | 50 | power20 | `~.` | gradient | 0.154 | 0.928 | 0.9 | ok |
| Fixed:Optimal | 200 | power20 | `~.` | gradient | 0.154 | 0.956 | 0.938 | ok |
| Fixed:Optimal | 50 | power50 | `~.` | gradient | 0.342 | 0.926 | 0.9 | ok |
| Fixed:Optimal | 200 | power50 | `~.` | gradient | 0.38 | 0.946 | 0.938 | ok |
| Fixed:Optimal | 50 | power80 | `~.` | gradient | 0.549 | 0.926 | 0.9 | ok |
| Fixed:Optimal | 200 | power80 | `~.` | gradient | 0.62 | 0.946 | 0.938 | ok |
| Fixed:Optimal | 50 | power20 | `~.` | lik_ratio | 0.198 | 0.922 | 0.9 | ok |
| Fixed:Optimal | 200 | power20 | `~.` | lik_ratio | 0.158 | 0.958 | 0.938 | ok |
| Fixed:Optimal | 50 | power50 | `~.` | lik_ratio | 0.371 | 0.918 | 0.9 | ok |
| Fixed:Optimal | 200 | power50 | `~.` | lik_ratio | 0.38 | 0.944 | 0.938 | ok |
| Fixed:Optimal | 50 | power80 | `~.` | lik_ratio | 0.558 | 0.932 | 0.9 | ok |
| Fixed:Optimal | 200 | power80 | `~.` | lik_ratio | 0.627 | 0.944 | 0.938 | ok |
| Fixed:Optimal | 50 | power20 | `~.` | score | 0.189 | 0.902 | 0.9 | ok |
| Fixed:Optimal | 200 | power20 | `~.` | score | 0.176 | 0.95 | 0.938 | ok |
| Fixed:Optimal | 50 | power50 | `~.` | score | 0.376 | 0.898 | 0.9 | ok |
| Fixed:Optimal | 200 | power50 | `~.` | score | 0.41 | 0.94 | 0.938 | ok |
| Fixed:Optimal | 50 | power80 | `~.` | score | 0.606 | 0.894 | 0.9 | ok |
| Fixed:Optimal | 200 | power80 | `~.` | score | 0.636 | 0.934 | 0.938 | ok |
| Fixed:Optimal | 50 | power20 | `~.` | wald | 0.0958 | 0.964 | 0.9 | ok |
| Fixed:Optimal | 200 | power20 | `~.` | wald | 0.139 | 0.957 | 0.938 | ok |
| Fixed:Optimal | 50 | power50 | `~.` | wald | 0.25 | 0.967 | 0.9 | ok |
| Fixed:Optimal | 200 | power50 | `~.` | wald | 0.355 | 0.957 | 0.938 | ok |
| Fixed:Optimal | 50 | power80 | `~.` | wald | 0.381 | 0.958 | 0.9 | ok |
| Fixed:Optimal | 200 | power80 | `~.` | wald | 0.596 | 0.951 | 0.938 | ok |
| Fixed:Optimal | 50 | power20 | `~1` | gradient | 0.0694 | 0.971 | 0.9 | ok |
| Fixed:Optimal | 200 | power20 | `~1` | gradient | 0.072 | 0.978 | 0.938 | ok |
| Fixed:Optimal | 50 | power50 | `~1` | gradient | 0.175 | 0.975 | 0.9 | ok |
| Fixed:Optimal | 200 | power50 | `~1` | gradient | 0.244 | 0.98 | 0.938 | ok |
| Fixed:Optimal | 50 | power80 | `~1` | gradient | 0.372 | 0.972 | 0.9 | ok |
| Fixed:Optimal | 200 | power80 | `~1` | gradient | 0.436 | 0.978 | 0.938 | ok |
| Fixed:Optimal | 50 | power20 | `~1` | lik_ratio | 0.0767 | 0.971 | 0.9 | ok |
| Fixed:Optimal | 200 | power20 | `~1` | lik_ratio | 0.074 | 0.978 | 0.938 | ok |
| Fixed:Optimal | 50 | power50 | `~1` | lik_ratio | 0.212 | 0.971 | 0.9 | ok |
| Fixed:Optimal | 200 | power50 | `~1` | lik_ratio | 0.246 | 0.98 | 0.938 | ok |
| Fixed:Optimal | 50 | power80 | `~1` | lik_ratio | 0.386 | 0.97 | 0.9 | ok |
| Fixed:Optimal | 200 | power80 | `~1` | lik_ratio | 0.442 | 0.976 | 0.938 | ok |
| Fixed:Optimal | 50 | power20 | `~1` | score | 0.108 | 0.951 | 0.9 | ok |
| Fixed:Optimal | 200 | power20 | `~1` | score | 0.09 | 0.976 | 0.938 | ok |
| Fixed:Optimal | 50 | power50 | `~1` | score | 0.238 | 0.957 | 0.9 | ok |
| Fixed:Optimal | 200 | power50 | `~1` | score | 0.258 | 0.976 | 0.938 | ok |
| Fixed:Optimal | 50 | power80 | `~1` | score | 0.427 | 0.94 | 0.9 | ok |
| Fixed:Optimal | 200 | power80 | `~1` | score | 0.466 | 0.974 | 0.938 | ok |
| Fixed:Optimal | 50 | power20 | `~1` | wald | 0.0536 | 0.977 | 0.9 | ok |
| Fixed:Optimal | 200 | power20 | `~1` | wald | 0.066 | 0.98 | 0.938 | ok |
| Fixed:Optimal | 50 | power50 | `~1` | wald | 0.171 | 0.982 | 0.9 | ok |
| Fixed:Optimal | 200 | power50 | `~1` | wald | 0.236 | 0.98 | 0.938 | ok |
| Fixed:Optimal | 50 | power80 | `~1` | wald | 0.337 | 0.984 | 0.9 | ok |
| Fixed:Optimal | 200 | power80 | `~1` | wald | 0.428 | 0.978 | 0.938 | ok |
| Fixed:Optimal@0.2 | 50 | power20 | `~.` | gradient | 0.14 | 0.926 | 0.9 | ok |
| Fixed:Optimal@0.2 | 200 | power20 | `~.` | gradient | 0.106 | 0.932 | 0.938 | ok |
| Fixed:Optimal@0.2 | 50 | power50 | `~.` | gradient | 0.272 | 0.908 | 0.9 | ok |
| Fixed:Optimal@0.2 | 200 | power50 | `~.` | gradient | 0.242 | 0.932 | 0.938 | ok |
| Fixed:Optimal@0.2 | 50 | power80 | `~.` | gradient | 0.426 | 0.902 | 0.9 | ok |
| Fixed:Optimal@0.2 | 200 | power80 | `~.` | gradient | 0.426 | 0.938 | 0.938 | ok |
| Fixed:Optimal@0.2 | 50 | power20 | `~.` | lik_ratio | 0.181 | 0.924 | 0.9 | ok |
| Fixed:Optimal@0.2 | 200 | power20 | `~.` | lik_ratio | 0.108 | 0.934 | 0.938 | ok |
| Fixed:Optimal@0.2 | 50 | power50 | `~.` | lik_ratio | 0.31 | 0.906 | 0.9 | ok |
| Fixed:Optimal@0.2 | 200 | power50 | `~.` | lik_ratio | 0.245 | 0.934 | 0.938 | ok |
| Fixed:Optimal@0.2 | 50 | power80 | `~.` | lik_ratio | 0.437 | 0.904 | 0.9 | ok |
| Fixed:Optimal@0.2 | 200 | power80 | `~.` | lik_ratio | 0.43 | 0.936 | 0.938 | ok |
| Fixed:Optimal@0.2 | 50 | power20 | `~.` | score | 0.183 | 0.882 | 0.9 | ok |
| Fixed:Optimal@0.2 | 200 | power20 | `~.` | score | 0.11 | 0.926 | 0.938 | ok |
| Fixed:Optimal@0.2 | 50 | power50 | `~.` | score | 0.29 | 0.87 | 0.9 | ok |
| Fixed:Optimal@0.2 | 200 | power50 | `~.` | score | 0.248 | 0.924 | 0.938 | ok |
| Fixed:Optimal@0.2 | 50 | power80 | `~.` | score | 0.433 | 0.872 | 0.8 | ok |
| Fixed:Optimal@0.2 | 200 | power80 | `~.` | score | 0.443 | 0.928 | 0.938 | ok |
| Fixed:Optimal@0.2 | 50 | power20 | `~.` | wald | 0.119 | 0.949 | 0.9 | ok |
| Fixed:Optimal@0.2 | 200 | power20 | `~.` | wald | 0.104 | 0.936 | 0.938 | ok |
| Fixed:Optimal@0.2 | 50 | power50 | `~.` | wald | 0.228 | 0.922 | 0.9 | ok |
| Fixed:Optimal@0.2 | 200 | power50 | `~.` | wald | 0.223 | 0.938 | 0.938 | ok |
| Fixed:Optimal@0.2 | 50 | power80 | `~.` | wald | 0.308 | 0.934 | 0.9 | ok |
| Fixed:Optimal@0.2 | 200 | power80 | `~.` | wald | 0.409 | 0.944 | 0.938 | ok |
| Fixed:Optimal@0.2 | 50 | power20 | `~1` | gradient | 0.0643 | 0.956 | 0.9 | ok |
| Fixed:Optimal@0.2 | 200 | power20 | `~1` | gradient | 0.04 | 0.966 | 0.938 | ok |
| Fixed:Optimal@0.2 | 50 | power50 | `~1` | gradient | 0.145 | 0.969 | 0.9 | ok |
| Fixed:Optimal@0.2 | 200 | power50 | `~1` | gradient | 0.124 | 0.966 | 0.938 | ok |
| Fixed:Optimal@0.2 | 50 | power80 | `~1` | gradient | 0.261 | 0.962 | 0.9 | ok |
| Fixed:Optimal@0.2 | 200 | power80 | `~1` | gradient | 0.268 | 0.966 | 0.938 | ok |
| Fixed:Optimal@0.2 | 50 | power20 | `~1` | lik_ratio | 0.0721 | 0.953 | 0.9 | ok |
| Fixed:Optimal@0.2 | 200 | power20 | `~1` | lik_ratio | 0.042 | 0.966 | 0.938 | ok |
| Fixed:Optimal@0.2 | 50 | power50 | `~1` | lik_ratio | 0.139 | 0.964 | 0.9 | ok |
| Fixed:Optimal@0.2 | 200 | power50 | `~1` | lik_ratio | 0.13 | 0.966 | 0.938 | ok |
| Fixed:Optimal@0.2 | 50 | power80 | `~1` | lik_ratio | 0.283 | 0.96 | 0.9 | ok |
| Fixed:Optimal@0.2 | 200 | power80 | `~1` | lik_ratio | 0.272 | 0.964 | 0.938 | ok |
| Fixed:Optimal@0.2 | 50 | power20 | `~1` | score | 0.0911 | 0.936 | 0.9 | ok |
| Fixed:Optimal@0.2 | 200 | power20 | `~1` | score | 0.046 | 0.964 | 0.938 | ok |
| Fixed:Optimal@0.2 | 50 | power50 | `~1` | score | 0.181 | 0.942 | 0.9 | ok |
| Fixed:Optimal@0.2 | 200 | power50 | `~1` | score | 0.142 | 0.962 | 0.938 | ok |
| Fixed:Optimal@0.2 | 50 | power80 | `~1` | score | 0.304 | 0.94 | 0.9 | ok |
| Fixed:Optimal@0.2 | 200 | power80 | `~1` | score | 0.276 | 0.962 | 0.938 | ok |
| Fixed:Optimal@0.2 | 50 | power20 | `~1` | wald | 0.0807 | 0.956 | 0.9 | ok |
| Fixed:Optimal@0.2 | 200 | power20 | `~1` | wald | 0.05 | 0.972 | 0.938 | ok |
| Fixed:Optimal@0.2 | 50 | power50 | `~1` | wald | 0.129 | 0.958 | 0.9 | ok |
| Fixed:Optimal@0.2 | 200 | power50 | `~1` | wald | 0.14 | 0.974 | 0.938 | ok |
| Fixed:Optimal@0.2 | 50 | power80 | `~1` | wald | 0.247 | 0.946 | 0.9 | ok |
| Fixed:Optimal@0.2 | 200 | power80 | `~1` | wald | 0.26 | 0.974 | 0.938 | ok |
| Fixed:OptimalBlocks | 50 | power20 | `~.` | gradient | 0.134 | 0.932 | 0.9 | ok |
| Fixed:OptimalBlocks | 200 | power20 | `~.` | gradient | 0.162 | 0.952 | 0.938 | ok |
| Fixed:OptimalBlocks | 50 | power50 | `~.` | gradient | 0.303 | 0.934 | 0.9 | ok |
| Fixed:OptimalBlocks | 200 | power50 | `~.` | gradient | 0.4 | 0.954 | 0.938 | ok |
| Fixed:OptimalBlocks | 50 | power80 | `~.` | gradient | 0.52 | 0.918 | 0.9 | ok |
| Fixed:OptimalBlocks | 200 | power80 | `~.` | gradient | 0.668 | 0.944 | 0.938 | ok |
| Fixed:OptimalBlocks | 50 | power20 | `~.` | lik_ratio | 0.176 | 0.93 | 0.9 | ok |
| Fixed:OptimalBlocks | 200 | power20 | `~.` | lik_ratio | 0.164 | 0.954 | 0.938 | ok |
| Fixed:OptimalBlocks | 50 | power50 | `~.` | lik_ratio | 0.316 | 0.936 | 0.9 | ok |
| Fixed:OptimalBlocks | 200 | power50 | `~.` | lik_ratio | 0.407 | 0.95 | 0.938 | ok |
| Fixed:OptimalBlocks | 50 | power80 | `~.` | lik_ratio | 0.521 | 0.914 | 0.9 | ok |
| Fixed:OptimalBlocks | 200 | power80 | `~.` | lik_ratio | 0.676 | 0.946 | 0.938 | ok |
| Fixed:OptimalBlocks | 50 | power20 | `~.` | score | 0.204 | 0.918 | 0.9 | ok |
| Fixed:OptimalBlocks | 200 | power20 | `~.` | score | 0.186 | 0.952 | 0.938 | ok |
| Fixed:OptimalBlocks | 50 | power50 | `~.` | score | 0.365 | 0.912 | 0.9 | ok |
| Fixed:OptimalBlocks | 200 | power50 | `~.` | score | 0.423 | 0.942 | 0.938 | ok |
| Fixed:OptimalBlocks | 50 | power80 | `~.` | score | 0.574 | 0.894 | 0.9 | ok |
| Fixed:OptimalBlocks | 200 | power80 | `~.` | score | 0.695 | 0.94 | 0.938 | ok |
| Fixed:OptimalBlocks | 50 | power20 | `~.` | wald | 0.069 | 0.966 | 0.9 | ok |
| Fixed:OptimalBlocks | 200 | power20 | `~.` | wald | 0.146 | 0.961 | 0.938 | ok |
| Fixed:OptimalBlocks | 50 | power50 | `~.` | wald | 0.201 | 0.978 | 0.9 | ok |
| Fixed:OptimalBlocks | 200 | power50 | `~.` | wald | 0.38 | 0.968 | 0.938 | ok |
| Fixed:OptimalBlocks | 50 | power80 | `~.` | wald | 0.309 | 0.969 | 0.9 | ok |
| Fixed:OptimalBlocks | 200 | power80 | `~.` | wald | 0.638 | 0.959 | 0.938 | ok |
| Fixed:OptimalBlocks | 50 | power20 | `~1` | gradient | 0.0721 | 0.962 | 0.9 | ok |
| Fixed:OptimalBlocks | 200 | power20 | `~1` | gradient | 0.102 | 0.972 | 0.938 | ok |
| Fixed:OptimalBlocks | 50 | power50 | `~1` | gradient | 0.192 | 0.96 | 0.9 | ok |
| Fixed:OptimalBlocks | 200 | power50 | `~1` | gradient | 0.26 | 0.964 | 0.938 | ok |
| Fixed:OptimalBlocks | 50 | power80 | `~1` | gradient | 0.387 | 0.961 | 0.9 | ok |
| Fixed:OptimalBlocks | 200 | power80 | `~1` | gradient | 0.498 | 0.97 | 0.938 | ok |
| Fixed:OptimalBlocks | 50 | power20 | `~1` | lik_ratio | 0.0892 | 0.959 | 0.9 | ok |
| Fixed:OptimalBlocks | 200 | power20 | `~1` | lik_ratio | 0.104 | 0.972 | 0.938 | ok |
| Fixed:OptimalBlocks | 50 | power50 | `~1` | lik_ratio | 0.211 | 0.955 | 0.9 | ok |
| Fixed:OptimalBlocks | 200 | power50 | `~1` | lik_ratio | 0.264 | 0.964 | 0.938 | ok |
| Fixed:OptimalBlocks | 50 | power80 | `~1` | lik_ratio | 0.405 | 0.957 | 0.9 | ok |
| Fixed:OptimalBlocks | 200 | power80 | `~1` | lik_ratio | 0.499 | 0.966 | 0.938 | ok |
| Fixed:OptimalBlocks | 50 | power20 | `~1` | score | 0.108 | 0.948 | 0.9 | ok |
| Fixed:OptimalBlocks | 200 | power20 | `~1` | score | 0.112 | 0.97 | 0.938 | ok |
| Fixed:OptimalBlocks | 50 | power50 | `~1` | score | 0.237 | 0.94 | 0.9 | ok |
| Fixed:OptimalBlocks | 200 | power50 | `~1` | score | 0.28 | 0.96 | 0.938 | ok |
| Fixed:OptimalBlocks | 50 | power80 | `~1` | score | 0.425 | 0.931 | 0.9 | ok |
| Fixed:OptimalBlocks | 200 | power80 | `~1` | score | 0.526 | 0.962 | 0.938 | ok |
| Fixed:OptimalBlocks | 50 | power20 | `~1` | wald | 0.0835 | 0.97 | 0.9 | ok |
| Fixed:OptimalBlocks | 200 | power20 | `~1` | wald | 0.098 | 0.972 | 0.938 | ok |
| Fixed:OptimalBlocks | 50 | power50 | `~1` | wald | 0.176 | 0.979 | 0.9 | ok |
| Fixed:OptimalBlocks | 200 | power50 | `~1` | wald | 0.248 | 0.97 | 0.938 | ok |
| Fixed:OptimalBlocks | 50 | power80 | `~1` | wald | 0.338 | 0.977 | 0.9 | ok |
| Fixed:OptimalBlocks | 200 | power80 | `~1` | wald | 0.488 | 0.976 | 0.938 | ok |
| Fixed:OptimalBlocks@0.2 | 50 | power20 | `~.` | gradient | 0.088 | 0.922 | 0.9 | ok |
| Fixed:OptimalBlocks@0.2 | 200 | power20 | `~.` | gradient | 0.14 | 0.938 | 0.938 | ok |
| Fixed:OptimalBlocks@0.2 | 50 | power50 | `~.` | gradient | 0.206 | 0.922 | 0.9 | ok |
| Fixed:OptimalBlocks@0.2 | 200 | power50 | `~.` | gradient | 0.294 | 0.934 | 0.938 | ok |
| Fixed:OptimalBlocks@0.2 | 50 | power80 | `~.` | gradient | 0.358 | 0.906 | 0.9 | ok |
| Fixed:OptimalBlocks@0.2 | 200 | power80 | `~.` | gradient | 0.46 | 0.944 | 0.938 | ok |
| Fixed:OptimalBlocks@0.2 | 50 | power20 | `~.` | lik_ratio | 0.126 | 0.922 | 0.9 | ok |
| Fixed:OptimalBlocks@0.2 | 200 | power20 | `~.` | lik_ratio | 0.145 | 0.938 | 0.938 | ok |
| Fixed:OptimalBlocks@0.2 | 50 | power50 | `~.` | lik_ratio | 0.247 | 0.914 | 0.9 | ok |
| Fixed:OptimalBlocks@0.2 | 200 | power50 | `~.` | lik_ratio | 0.292 | 0.932 | 0.938 | ok |
| Fixed:OptimalBlocks@0.2 | 50 | power80 | `~.` | lik_ratio | 0.39 | 0.9 | 0.9 | ok |
| Fixed:OptimalBlocks@0.2 | 200 | power80 | `~.` | lik_ratio | 0.459 | 0.944 | 0.938 | ok |
| Fixed:OptimalBlocks@0.2 | 50 | power20 | `~.` | score | 0.117 | 0.896 | 0.9 | ok |
| Fixed:OptimalBlocks@0.2 | 200 | power20 | `~.` | score | 0.152 | 0.938 | 0.938 | ok |
| Fixed:OptimalBlocks@0.2 | 50 | power50 | `~.` | score | 0.262 | 0.88 | 0.9 | ok |
| Fixed:OptimalBlocks@0.2 | 200 | power50 | `~.` | score | 0.3 | 0.932 | 0.938 | ok |
| Fixed:OptimalBlocks@0.2 | 50 | power80 | `~.` | score | 0.421 | 0.868 | 0.795 | ok |
| Fixed:OptimalBlocks@0.2 | 200 | power80 | `~.` | score | 0.476 | 0.936 | 0.938 | ok |
| Fixed:OptimalBlocks@0.2 | 50 | power20 | `~.` | wald | 0.0652 | 0.973 | 0.9 | ok |
| Fixed:OptimalBlocks@0.2 | 200 | power20 | `~.` | wald | 0.13 | 0.947 | 0.938 | ok |
| Fixed:OptimalBlocks@0.2 | 50 | power50 | `~.` | wald | 0.182 | 0.966 | 0.9 | ok |
| Fixed:OptimalBlocks@0.2 | 200 | power50 | `~.` | wald | 0.277 | 0.948 | 0.938 | ok |
| Fixed:OptimalBlocks@0.2 | 50 | power80 | `~.` | wald | 0.313 | 0.927 | 0.9 | ok |
| Fixed:OptimalBlocks@0.2 | 200 | power80 | `~.` | wald | 0.435 | 0.949 | 0.938 | ok |
| Fixed:OptimalBlocks@0.2 | 50 | power20 | `~1` | gradient | 0.0593 | 0.956 | 0.9 | ok |
| Fixed:OptimalBlocks@0.2 | 200 | power20 | `~1` | gradient | 0.0721 | 0.97 | 0.938 | ok |
| Fixed:OptimalBlocks@0.2 | 50 | power50 | `~1` | gradient | 0.128 | 0.954 | 0.9 | ok |
| Fixed:OptimalBlocks@0.2 | 200 | power50 | `~1` | gradient | 0.182 | 0.976 | 0.938 | ok |
| Fixed:OptimalBlocks@0.2 | 50 | power80 | `~1` | gradient | 0.267 | 0.951 | 0.9 | ok |
| Fixed:OptimalBlocks@0.2 | 200 | power80 | `~1` | gradient | 0.317 | 0.968 | 0.938 | ok |
| Fixed:OptimalBlocks@0.2 | 50 | power20 | `~1` | lik_ratio | 0.0737 | 0.949 | 0.9 | ok |
| Fixed:OptimalBlocks@0.2 | 200 | power20 | `~1` | lik_ratio | 0.0741 | 0.97 | 0.938 | ok |
| Fixed:OptimalBlocks@0.2 | 50 | power50 | `~1` | lik_ratio | 0.155 | 0.945 | 0.9 | ok |
| Fixed:OptimalBlocks@0.2 | 200 | power50 | `~1` | lik_ratio | 0.186 | 0.974 | 0.938 | ok |
| Fixed:OptimalBlocks@0.2 | 50 | power80 | `~1` | lik_ratio | 0.274 | 0.951 | 0.9 | ok |
| Fixed:OptimalBlocks@0.2 | 200 | power80 | `~1` | lik_ratio | 0.321 | 0.968 | 0.938 | ok |
| Fixed:OptimalBlocks@0.2 | 50 | power20 | `~1` | score | 0.0835 | 0.934 | 0.9 | ok |
| Fixed:OptimalBlocks@0.2 | 200 | power20 | `~1` | score | 0.0822 | 0.97 | 0.938 | ok |
| Fixed:OptimalBlocks@0.2 | 50 | power50 | `~1` | score | 0.179 | 0.932 | 0.9 | ok |
| Fixed:OptimalBlocks@0.2 | 200 | power50 | `~1` | score | 0.202 | 0.966 | 0.938 | ok |
| Fixed:OptimalBlocks@0.2 | 50 | power80 | `~1` | score | 0.32 | 0.922 | 0.9 | ok |
| Fixed:OptimalBlocks@0.2 | 200 | power80 | `~1` | score | 0.337 | 0.966 | 0.938 | ok |
| Fixed:OptimalBlocks@0.2 | 50 | power20 | `~1` | wald | 0.0603 | 0.95 | 0.9 | ok |
| Fixed:OptimalBlocks@0.2 | 200 | power20 | `~1` | wald | 0.0763 | 0.976 | 0.938 | ok |
| Fixed:OptimalBlocks@0.2 | 50 | power50 | `~1` | wald | 0.14 | 0.945 | 0.9 | ok |
| Fixed:OptimalBlocks@0.2 | 200 | power50 | `~1` | wald | 0.192 | 0.972 | 0.938 | ok |
| Fixed:OptimalBlocks@0.2 | 50 | power80 | `~1` | wald | 0.246 | 0.934 | 0.9 | ok |
| Fixed:OptimalBlocks@0.2 | 200 | power80 | `~1` | wald | 0.311 | 0.972 | 0.938 | ok |
| Fixed:Rerandomization | 50 | power20 | `~.` | gradient | 0.143 | 0.924 | 0.9 | ok |
| Fixed:Rerandomization | 200 | power20 | `~.` | gradient | 0.146 | 0.946 | 0.938 | ok |
| Fixed:Rerandomization | 50 | power50 | `~.` | gradient | 0.339 | 0.914 | 0.9 | ok |
| Fixed:Rerandomization | 200 | power50 | `~.` | gradient | 0.344 | 0.95 | 0.938 | ok |
| Fixed:Rerandomization | 50 | power80 | `~.` | gradient | 0.523 | 0.922 | 0.9 | ok |
| Fixed:Rerandomization | 200 | power80 | `~.` | gradient | 0.63 | 0.942 | 0.938 | ok |
| Fixed:Rerandomization | 50 | power20 | `~.` | lik_ratio | 0.16 | 0.91 | 0.9 | ok |
| Fixed:Rerandomization | 200 | power20 | `~.` | lik_ratio | 0.149 | 0.944 | 0.938 | ok |
| Fixed:Rerandomization | 50 | power50 | `~.` | lik_ratio | 0.364 | 0.91 | 0.9 | ok |
| Fixed:Rerandomization | 200 | power50 | `~.` | lik_ratio | 0.347 | 0.95 | 0.938 | ok |
| Fixed:Rerandomization | 50 | power80 | `~.` | lik_ratio | 0.527 | 0.907 | 0.9 | ok |
| Fixed:Rerandomization | 200 | power80 | `~.` | lik_ratio | 0.633 | 0.938 | 0.938 | ok |
| Fixed:Rerandomization | 50 | power20 | `~.` | score | 0.171 | 0.9 | 0.9 | ok |
| Fixed:Rerandomization | 200 | power20 | `~.` | score | 0.156 | 0.938 | 0.938 | ok |
| Fixed:Rerandomization | 50 | power50 | `~.` | score | 0.386 | 0.886 | 0.9 | ok |
| Fixed:Rerandomization | 200 | power50 | `~.` | score | 0.361 | 0.936 | 0.938 | ok |
| Fixed:Rerandomization | 50 | power80 | `~.` | score | 0.562 | 0.881 | 0.9 | ok |
| Fixed:Rerandomization | 200 | power80 | `~.` | score | 0.644 | 0.934 | 0.938 | ok |
| Fixed:Rerandomization | 50 | power20 | `~.` | wald | 0.0604 | 0.962 | 0.9 | ok |
| Fixed:Rerandomization | 200 | power20 | `~.` | wald | 0.132 | 0.952 | 0.938 | ok |
| Fixed:Rerandomization | 50 | power50 | `~.` | wald | 0.217 | 0.973 | 0.9 | ok |
| Fixed:Rerandomization | 200 | power50 | `~.` | wald | 0.308 | 0.959 | 0.938 | ok |
| Fixed:Rerandomization | 50 | power80 | `~.` | wald | 0.436 | 0.947 | 0.9 | ok |
| Fixed:Rerandomization | 200 | power80 | `~.` | wald | 0.582 | 0.946 | 0.938 | ok |
| Fixed:Rerandomization | 50 | power20 | `~1` | gradient | 0.0713 | 0.96 | 0.9 | ok |
| Fixed:Rerandomization | 200 | power20 | `~1` | gradient | 0.1 | 0.972 | 0.938 | ok |
| Fixed:Rerandomization | 50 | power50 | `~1` | gradient | 0.182 | 0.969 | 0.9 | ok |
| Fixed:Rerandomization | 200 | power50 | `~1` | gradient | 0.238 | 0.972 | 0.938 | ok |
| Fixed:Rerandomization | 50 | power80 | `~1` | gradient | 0.354 | 0.953 | 0.9 | ok |
| Fixed:Rerandomization | 200 | power80 | `~1` | gradient | 0.428 | 0.972 | 0.938 | ok |
| Fixed:Rerandomization | 50 | power20 | `~1` | lik_ratio | 0.0799 | 0.962 | 0.9 | ok |
| Fixed:Rerandomization | 200 | power20 | `~1` | lik_ratio | 0.104 | 0.972 | 0.938 | ok |
| Fixed:Rerandomization | 50 | power50 | `~1` | lik_ratio | 0.187 | 0.96 | 0.9 | ok |
| Fixed:Rerandomization | 200 | power50 | `~1` | lik_ratio | 0.244 | 0.972 | 0.938 | ok |
| Fixed:Rerandomization | 50 | power80 | `~1` | lik_ratio | 0.364 | 0.951 | 0.9 | ok |
| Fixed:Rerandomization | 200 | power80 | `~1` | lik_ratio | 0.436 | 0.97 | 0.938 | ok |
| Fixed:Rerandomization | 50 | power20 | `~1` | score | 0.1 | 0.94 | 0.9 | ok |
| Fixed:Rerandomization | 200 | power20 | `~1` | score | 0.112 | 0.972 | 0.938 | ok |
| Fixed:Rerandomization | 50 | power50 | `~1` | score | 0.212 | 0.944 | 0.9 | ok |
| Fixed:Rerandomization | 200 | power50 | `~1` | score | 0.254 | 0.968 | 0.938 | ok |
| Fixed:Rerandomization | 50 | power80 | `~1` | score | 0.434 | 0.931 | 0.9 | ok |
| Fixed:Rerandomization | 200 | power80 | `~1` | score | 0.456 | 0.968 | 0.938 | ok |
| Fixed:Rerandomization | 50 | power20 | `~1` | wald | 0.0673 | 0.98 | 0.9 | ok |
| Fixed:Rerandomization | 200 | power20 | `~1` | wald | 0.092 | 0.976 | 0.938 | ok |
| Fixed:Rerandomization | 50 | power50 | `~1` | wald | 0.166 | 0.98 | 0.9 | ok |
| Fixed:Rerandomization | 200 | power50 | `~1` | wald | 0.224 | 0.974 | 0.938 | ok |
| Fixed:Rerandomization | 50 | power80 | `~1` | wald | 0.324 | 0.967 | 0.9 | ok |
| Fixed:Rerandomization | 200 | power80 | `~1` | wald | 0.42 | 0.974 | 0.938 | ok |
| Fixed:Rerandomization@0.2 | 50 | power20 | `~.` | gradient | 0.122 | 0.908 | 0.9 | ok |
| Fixed:Rerandomization@0.2 | 200 | power20 | `~.` | gradient | 0.122 | 0.96 | 0.938 | ok |
| Fixed:Rerandomization@0.2 | 50 | power50 | `~.` | gradient | 0.232 | 0.916 | 0.9 | ok |
| Fixed:Rerandomization@0.2 | 200 | power50 | `~.` | gradient | 0.252 | 0.952 | 0.938 | ok |
| Fixed:Rerandomization@0.2 | 50 | power80 | `~.` | gradient | 0.384 | 0.915 | 0.9 | ok |
| Fixed:Rerandomization@0.2 | 200 | power80 | `~.` | gradient | 0.452 | 0.942 | 0.938 | ok |
| Fixed:Rerandomization@0.2 | 50 | power20 | `~.` | lik_ratio | 0.172 | 0.912 | 0.9 | ok |
| Fixed:Rerandomization@0.2 | 200 | power20 | `~.` | lik_ratio | 0.122 | 0.96 | 0.938 | ok |
| Fixed:Rerandomization@0.2 | 50 | power50 | `~.` | lik_ratio | 0.278 | 0.918 | 0.9 | ok |
| Fixed:Rerandomization@0.2 | 200 | power50 | `~.` | lik_ratio | 0.26 | 0.946 | 0.938 | ok |
| Fixed:Rerandomization@0.2 | 50 | power80 | `~.` | lik_ratio | 0.394 | 0.903 | 0.9 | ok |
| Fixed:Rerandomization@0.2 | 200 | power80 | `~.` | lik_ratio | 0.452 | 0.94 | 0.938 | ok |
| Fixed:Rerandomization@0.2 | 50 | power20 | `~.` | score | 0.157 | 0.89 | 0.9 | ok |
| Fixed:Rerandomization@0.2 | 200 | power20 | `~.` | score | 0.118 | 0.956 | 0.938 | ok |
| Fixed:Rerandomization@0.2 | 50 | power50 | `~.` | score | 0.259 | 0.9 | 0.9 | ok |
| Fixed:Rerandomization@0.2 | 200 | power50 | `~.` | score | 0.272 | 0.936 | 0.938 | ok |
| Fixed:Rerandomization@0.2 | 50 | power80 | `~.` | score | 0.409 | 0.877 | 0.9 | ok |
| Fixed:Rerandomization@0.2 | 200 | power80 | `~.` | score | 0.468 | 0.936 | 0.938 | ok |
| Fixed:Rerandomization@0.2 | 50 | power20 | `~.` | wald | 0.134 | 0.936 | 0.9 | ok |
| Fixed:Rerandomization@0.2 | 200 | power20 | `~.` | wald | 0.128 | 0.965 | 0.938 | ok |
| Fixed:Rerandomization@0.2 | 50 | power50 | `~.` | wald | 0.19 | 0.952 | 0.9 | ok |
| Fixed:Rerandomization@0.2 | 200 | power50 | `~.` | wald | 0.241 | 0.955 | 0.938 | ok |
| Fixed:Rerandomization@0.2 | 50 | power80 | `~.` | wald | 0.328 | 0.914 | 0.9 | ok |
| Fixed:Rerandomization@0.2 | 200 | power80 | `~.` | wald | 0.42 | 0.963 | 0.938 | ok |
| Fixed:Rerandomization@0.2 | 50 | power20 | `~1` | gradient | 0.0452 | 0.973 | 0.9 | ok |
| Fixed:Rerandomization@0.2 | 200 | power20 | `~1` | gradient | 0.0601 | 0.978 | 0.938 | ok |
| Fixed:Rerandomization@0.2 | 50 | power50 | `~1` | gradient | 0.121 | 0.964 | 0.9 | ok |
| Fixed:Rerandomization@0.2 | 200 | power50 | `~1` | gradient | 0.16 | 0.976 | 0.938 | ok |
| Fixed:Rerandomization@0.2 | 50 | power80 | `~1` | gradient | 0.248 | 0.964 | 0.9 | ok |
| Fixed:Rerandomization@0.2 | 200 | power80 | `~1` | gradient | 0.32 | 0.972 | 0.938 | ok |
| Fixed:Rerandomization@0.2 | 50 | power20 | `~1` | lik_ratio | 0.0667 | 0.971 | 0.9 | ok |
| Fixed:Rerandomization@0.2 | 200 | power20 | `~1` | lik_ratio | 0.0622 | 0.976 | 0.938 | ok |
| Fixed:Rerandomization@0.2 | 50 | power50 | `~1` | lik_ratio | 0.12 | 0.96 | 0.9 | ok |
| Fixed:Rerandomization@0.2 | 200 | power50 | `~1` | lik_ratio | 0.164 | 0.976 | 0.938 | ok |
| Fixed:Rerandomization@0.2 | 50 | power80 | `~1` | lik_ratio | 0.269 | 0.962 | 0.9 | ok |
| Fixed:Rerandomization@0.2 | 200 | power80 | `~1` | lik_ratio | 0.32 | 0.972 | 0.938 | ok |
| Fixed:Rerandomization@0.2 | 50 | power20 | `~1` | score | 0.0701 | 0.95 | 0.9 | ok |
| Fixed:Rerandomization@0.2 | 200 | power20 | `~1` | score | 0.0721 | 0.976 | 0.938 | ok |
| Fixed:Rerandomization@0.2 | 50 | power50 | `~1` | score | 0.162 | 0.948 | 0.9 | ok |
| Fixed:Rerandomization@0.2 | 200 | power50 | `~1` | score | 0.178 | 0.97 | 0.938 | ok |
| Fixed:Rerandomization@0.2 | 50 | power80 | `~1` | score | 0.311 | 0.952 | 0.9 | ok |
| Fixed:Rerandomization@0.2 | 200 | power80 | `~1` | score | 0.336 | 0.97 | 0.938 | ok |
| Fixed:Rerandomization@0.2 | 50 | power20 | `~1` | wald | 0.0561 | 0.98 | 0.9 | ok |
| Fixed:Rerandomization@0.2 | 200 | power20 | `~1` | wald | 0.0701 | 0.974 | 0.938 | ok |
| Fixed:Rerandomization@0.2 | 50 | power50 | `~1` | wald | 0.153 | 0.962 | 0.9 | ok |
| Fixed:Rerandomization@0.2 | 200 | power50 | `~1` | wald | 0.154 | 0.98 | 0.938 | ok |
| Fixed:Rerandomization@0.2 | 50 | power80 | `~1` | wald | 0.276 | 0.946 | 0.9 | ok |
| Fixed:Rerandomization@0.2 | 200 | power80 | `~1` | wald | 0.308 | 0.974 | 0.938 | ok |
| SeqOneByOne:Atkinson | 50 | power20 | `~.` | gradient | 0.16 | 0.938 | 0.9 | ok |
| SeqOneByOne:Atkinson | 200 | power20 | `~.` | gradient | 0.184 | 0.954 | 0.938 | ok |
| SeqOneByOne:Atkinson | 50 | power50 | `~.` | gradient | 0.322 | 0.936 | 0.9 | ok |
| SeqOneByOne:Atkinson | 200 | power50 | `~.` | gradient | 0.414 | 0.958 | 0.938 | ok |
| SeqOneByOne:Atkinson | 50 | power80 | `~.` | gradient | 0.526 | 0.92 | 0.9 | ok |
| SeqOneByOne:Atkinson | 200 | power80 | `~.` | gradient | 0.666 | 0.952 | 0.938 | ok |
| SeqOneByOne:Atkinson | 50 | power20 | `~.` | lik_ratio | 0.207 | 0.94 | 0.9 | ok |
| SeqOneByOne:Atkinson | 200 | power20 | `~.` | lik_ratio | 0.183 | 0.95 | 0.938 | ok |
| SeqOneByOne:Atkinson | 50 | power50 | `~.` | lik_ratio | 0.341 | 0.93 | 0.9 | ok |
| SeqOneByOne:Atkinson | 200 | power50 | `~.` | lik_ratio | 0.421 | 0.954 | 0.938 | ok |
| SeqOneByOne:Atkinson | 50 | power80 | `~.` | lik_ratio | 0.528 | 0.926 | 0.9 | ok |
| SeqOneByOne:Atkinson | 200 | power80 | `~.` | lik_ratio | 0.67 | 0.948 | 0.938 | ok |
| SeqOneByOne:Atkinson | 50 | power20 | `~.` | score | 0.204 | 0.912 | 0.9 | ok |
| SeqOneByOne:Atkinson | 200 | power20 | `~.` | score | 0.192 | 0.944 | 0.938 | ok |
| SeqOneByOne:Atkinson | 50 | power50 | `~.` | score | 0.357 | 0.908 | 0.9 | ok |
| SeqOneByOne:Atkinson | 200 | power50 | `~.` | score | 0.425 | 0.946 | 0.938 | ok |
| SeqOneByOne:Atkinson | 50 | power80 | `~.` | score | 0.569 | 0.88 | 0.9 | ok |
| SeqOneByOne:Atkinson | 200 | power80 | `~.` | score | 0.668 | 0.948 | 0.938 | ok |
| SeqOneByOne:Atkinson | 50 | power20 | `~.` | wald | 0.115 | 0.967 | 0.9 | ok |
| SeqOneByOne:Atkinson | 200 | power20 | `~.` | wald | 0.142 | 0.974 | 0.938 | ok |
| SeqOneByOne:Atkinson | 50 | power50 | `~.` | wald | 0.236 | 0.948 | 0.9 | ok |
| SeqOneByOne:Atkinson | 200 | power50 | `~.` | wald | 0.397 | 0.976 | 0.938 | ok |
| SeqOneByOne:Atkinson | 50 | power80 | `~.` | wald | 0.393 | 0.949 | 0.9 | ok |
| SeqOneByOne:Atkinson | 200 | power80 | `~.` | wald | 0.638 | 0.963 | 0.938 | ok |
| SeqOneByOne:Atkinson | 50 | power20 | `~1` | gradient | 0.0692 | 0.962 | 0.9 | ok |
| SeqOneByOne:Atkinson | 200 | power20 | `~1` | gradient | 0.096 | 0.976 | 0.938 | ok |
| SeqOneByOne:Atkinson | 50 | power50 | `~1` | gradient | 0.164 | 0.961 | 0.9 | ok |
| SeqOneByOne:Atkinson | 200 | power50 | `~1` | gradient | 0.257 | 0.972 | 0.938 | ok |
| SeqOneByOne:Atkinson | 50 | power80 | `~1` | gradient | 0.381 | 0.965 | 0.9 | ok |
| SeqOneByOne:Atkinson | 200 | power80 | `~1` | gradient | 0.487 | 0.98 | 0.938 | ok |
| SeqOneByOne:Atkinson | 50 | power20 | `~1` | lik_ratio | 0.0767 | 0.958 | 0.9 | ok |
| SeqOneByOne:Atkinson | 200 | power20 | `~1` | lik_ratio | 0.098 | 0.976 | 0.938 | ok |
| SeqOneByOne:Atkinson | 50 | power50 | `~1` | lik_ratio | 0.175 | 0.959 | 0.9 | ok |
| SeqOneByOne:Atkinson | 200 | power50 | `~1` | lik_ratio | 0.259 | 0.972 | 0.938 | ok |
| SeqOneByOne:Atkinson | 50 | power80 | `~1` | lik_ratio | 0.386 | 0.968 | 0.9 | ok |
| SeqOneByOne:Atkinson | 200 | power80 | `~1` | lik_ratio | 0.491 | 0.98 | 0.938 | ok |
| SeqOneByOne:Atkinson | 50 | power20 | `~1` | score | 0.101 | 0.949 | 0.9 | ok |
| SeqOneByOne:Atkinson | 200 | power20 | `~1` | score | 0.104 | 0.976 | 0.938 | ok |
| SeqOneByOne:Atkinson | 50 | power50 | `~1` | score | 0.212 | 0.936 | 0.9 | ok |
| SeqOneByOne:Atkinson | 200 | power50 | `~1` | score | 0.281 | 0.972 | 0.938 | ok |
| SeqOneByOne:Atkinson | 50 | power80 | `~1` | score | 0.407 | 0.947 | 0.9 | ok |
| SeqOneByOne:Atkinson | 200 | power80 | `~1` | score | 0.507 | 0.974 | 0.938 | ok |
| SeqOneByOne:Atkinson | 50 | power20 | `~1` | wald | 0.0615 | 0.979 | 0.9 | ok |
| SeqOneByOne:Atkinson | 200 | power20 | `~1` | wald | 0.09 | 0.978 | 0.938 | ok |
| SeqOneByOne:Atkinson | 50 | power50 | `~1` | wald | 0.161 | 0.974 | 0.9 | ok |
| SeqOneByOne:Atkinson | 200 | power50 | `~1` | wald | 0.248 | 0.978 | 0.938 | ok |
| SeqOneByOne:Atkinson | 50 | power80 | `~1` | wald | 0.324 | 0.971 | 0.9 | ok |
| SeqOneByOne:Atkinson | 200 | power80 | `~1` | wald | 0.479 | 0.982 | 0.938 | ok |
| SeqOneByOne:Bernoulli | 50 | power20 | `~.` | gradient | 0.173 | 0.928 | 0.9 | ok |
| SeqOneByOne:Bernoulli | 200 | power20 | `~.` | gradient | 0.16 | 0.958 | 0.938 | ok |
| SeqOneByOne:Bernoulli | 50 | power50 | `~.` | gradient | 0.338 | 0.954 | 0.9 | ok |
| SeqOneByOne:Bernoulli | 200 | power50 | `~.` | gradient | 0.37 | 0.956 | 0.938 | ok |
| SeqOneByOne:Bernoulli | 50 | power80 | `~.` | gradient | 0.53 | 0.936 | 0.9 | ok |
| SeqOneByOne:Bernoulli | 200 | power80 | `~.` | gradient | 0.632 | 0.942 | 0.938 | ok |
| SeqOneByOne:Bernoulli | 50 | power20 | `~.` | lik_ratio | 0.209 | 0.926 | 0.9 | ok |
| SeqOneByOne:Bernoulli | 200 | power20 | `~.` | lik_ratio | 0.165 | 0.952 | 0.938 | ok |
| SeqOneByOne:Bernoulli | 50 | power50 | `~.` | lik_ratio | 0.367 | 0.934 | 0.9 | ok |
| SeqOneByOne:Bernoulli | 200 | power50 | `~.` | lik_ratio | 0.371 | 0.952 | 0.938 | ok |
| SeqOneByOne:Bernoulli | 50 | power80 | `~.` | lik_ratio | 0.547 | 0.928 | 0.9 | ok |
| SeqOneByOne:Bernoulli | 200 | power80 | `~.` | lik_ratio | 0.634 | 0.942 | 0.938 | ok |
| SeqOneByOne:Bernoulli | 50 | power20 | `~.` | score | 0.204 | 0.908 | 0.9 | ok |
| SeqOneByOne:Bernoulli | 200 | power20 | `~.` | score | 0.168 | 0.946 | 0.938 | ok |
| SeqOneByOne:Bernoulli | 50 | power50 | `~.` | score | 0.371 | 0.912 | 0.9 | ok |
| SeqOneByOne:Bernoulli | 200 | power50 | `~.` | score | 0.382 | 0.946 | 0.938 | ok |
| SeqOneByOne:Bernoulli | 50 | power80 | `~.` | score | 0.55 | 0.876 | 0.9 | ok |
| SeqOneByOne:Bernoulli | 200 | power80 | `~.` | score | 0.654 | 0.942 | 0.938 | ok |
| SeqOneByOne:Bernoulli | 50 | power20 | `~.` | wald | 0.1 | 0.976 | 0.9 | ok |
| SeqOneByOne:Bernoulli | 200 | power20 | `~.` | wald | 0.154 | 0.96 | 0.938 | ok |
| SeqOneByOne:Bernoulli | 50 | power50 | `~.` | wald | 0.196 | 0.969 | 0.9 | ok |
| SeqOneByOne:Bernoulli | 200 | power50 | `~.` | wald | 0.337 | 0.966 | 0.938 | ok |
| SeqOneByOne:Bernoulli | 50 | power80 | `~.` | wald | 0.354 | 0.95 | 0.9 | ok |
| SeqOneByOne:Bernoulli | 200 | power80 | `~.` | wald | 0.606 | 0.953 | 0.938 | ok |
| SeqOneByOne:Bernoulli | 50 | power20 | `~1` | gradient | 0.113 | 0.949 | 0.9 | ok |
| SeqOneByOne:Bernoulli | 200 | power20 | `~1` | gradient | 0.132 | 0.942 | 0.938 | ok |
| SeqOneByOne:Bernoulli | 50 | power50 | `~1` | gradient | 0.221 | 0.941 | 0.9 | ok |
| SeqOneByOne:Bernoulli | 200 | power50 | `~1` | gradient | 0.266 | 0.94 | 0.938 | ok |
| SeqOneByOne:Bernoulli | 50 | power80 | `~1` | gradient | 0.371 | 0.954 | 0.9 | ok |
| SeqOneByOne:Bernoulli | 200 | power80 | `~1` | gradient | 0.446 | 0.952 | 0.938 | ok |
| SeqOneByOne:Bernoulli | 50 | power20 | `~1` | lik_ratio | 0.124 | 0.944 | 0.9 | ok |
| SeqOneByOne:Bernoulli | 200 | power20 | `~1` | lik_ratio | 0.134 | 0.938 | 0.938 | ok |
| SeqOneByOne:Bernoulli | 50 | power50 | `~1` | lik_ratio | 0.236 | 0.941 | 0.9 | ok |
| SeqOneByOne:Bernoulli | 200 | power50 | `~1` | lik_ratio | 0.274 | 0.94 | 0.938 | ok |
| SeqOneByOne:Bernoulli | 50 | power80 | `~1` | lik_ratio | 0.393 | 0.947 | 0.9 | ok |
| SeqOneByOne:Bernoulli | 200 | power80 | `~1` | lik_ratio | 0.455 | 0.95 | 0.938 | ok |
| SeqOneByOne:Bernoulli | 50 | power20 | `~1` | score | 0.16 | 0.929 | 0.9 | ok |
| SeqOneByOne:Bernoulli | 200 | power20 | `~1` | score | 0.144 | 0.934 | 0.938 | ok |
| SeqOneByOne:Bernoulli | 50 | power50 | `~1` | score | 0.266 | 0.926 | 0.9 | ok |
| SeqOneByOne:Bernoulli | 200 | power50 | `~1` | score | 0.288 | 0.932 | 0.938 | ok |
| SeqOneByOne:Bernoulli | 50 | power80 | `~1` | score | 0.417 | 0.911 | 0.9 | ok |
| SeqOneByOne:Bernoulli | 200 | power80 | `~1` | score | 0.477 | 0.946 | 0.938 | ok |
| SeqOneByOne:Bernoulli | 50 | power20 | `~1` | wald | 0.0891 | 0.963 | 0.9 | ok |
| SeqOneByOne:Bernoulli | 200 | power20 | `~1` | wald | 0.126 | 0.952 | 0.938 | ok |
| SeqOneByOne:Bernoulli | 50 | power50 | `~1` | wald | 0.213 | 0.955 | 0.9 | ok |
| SeqOneByOne:Bernoulli | 200 | power50 | `~1` | wald | 0.266 | 0.944 | 0.938 | ok |
| SeqOneByOne:Bernoulli | 50 | power80 | `~1` | wald | 0.347 | 0.965 | 0.9 | ok |
| SeqOneByOne:Bernoulli | 200 | power80 | `~1` | wald | 0.44 | 0.956 | 0.938 | ok |
| SeqOneByOne:Bernoulli@0.2 | 50 | power20 | `~.` | gradient | 0.108 | 0.938 | 0.9 | ok |
| SeqOneByOne:Bernoulli@0.2 | 200 | power20 | `~.` | gradient | 0.126 | 0.928 | 0.938 | ok |
| SeqOneByOne:Bernoulli@0.2 | 50 | power50 | `~.` | gradient | 0.212 | 0.924 | 0.9 | ok |
| SeqOneByOne:Bernoulli@0.2 | 200 | power50 | `~.` | gradient | 0.244 | 0.924 | 0.938 | ok |
| SeqOneByOne:Bernoulli@0.2 | 50 | power80 | `~.` | gradient | 0.375 | 0.93 | 0.9 | ok |
| SeqOneByOne:Bernoulli@0.2 | 200 | power80 | `~.` | gradient | 0.408 | 0.924 | 0.938 | ok |
| SeqOneByOne:Bernoulli@0.2 | 50 | power20 | `~.` | lik_ratio | 0.141 | 0.93 | 0.9 | ok |
| SeqOneByOne:Bernoulli@0.2 | 200 | power20 | `~.` | lik_ratio | 0.13 | 0.926 | 0.938 | ok |
| SeqOneByOne:Bernoulli@0.2 | 50 | power50 | `~.` | lik_ratio | 0.233 | 0.924 | 0.9 | ok |
| SeqOneByOne:Bernoulli@0.2 | 200 | power50 | `~.` | lik_ratio | 0.244 | 0.926 | 0.938 | ok |
| SeqOneByOne:Bernoulli@0.2 | 50 | power80 | `~.` | lik_ratio | 0.415 | 0.928 | 0.9 | ok |
| SeqOneByOne:Bernoulli@0.2 | 200 | power80 | `~.` | lik_ratio | 0.413 | 0.924 | 0.938 | ok |
| SeqOneByOne:Bernoulli@0.2 | 50 | power20 | `~.` | score | 0.135 | 0.914 | 0.9 | ok |
| SeqOneByOne:Bernoulli@0.2 | 200 | power20 | `~.` | score | 0.14 | 0.924 | 0.938 | ok |
| SeqOneByOne:Bernoulli@0.2 | 50 | power50 | `~.` | score | 0.26 | 0.896 | 0.9 | ok |
| SeqOneByOne:Bernoulli@0.2 | 200 | power50 | `~.` | score | 0.25 | 0.922 | 0.938 | ok |
| SeqOneByOne:Bernoulli@0.2 | 50 | power80 | `~.` | score | 0.403 | 0.905 | 0.9 | ok |
| SeqOneByOne:Bernoulli@0.2 | 200 | power80 | `~.` | score | 0.43 | 0.92 | 0.938 | ok |
| SeqOneByOne:Bernoulli@0.2 | 50 | power20 | `~.` | wald | 0.0833 | 0.964 | 0.9 | ok |
| SeqOneByOne:Bernoulli@0.2 | 200 | power20 | `~.` | wald | 0.136 | 0.929 | 0.938 | ok |
| SeqOneByOne:Bernoulli@0.2 | 50 | power50 | `~.` | wald | 0.173 | 0.944 | 0.9 | ok |
| SeqOneByOne:Bernoulli@0.2 | 200 | power50 | `~.` | wald | 0.227 | 0.935 | 0.938 | ok |
| SeqOneByOne:Bernoulli@0.2 | 50 | power80 | `~.` | wald | 0.234 | 0.918 | 0.9 | ok |
| SeqOneByOne:Bernoulli@0.2 | 200 | power80 | `~.` | wald | 0.394 | 0.946 | 0.938 | ok |
| SeqOneByOne:Bernoulli@0.2 | 50 | power20 | `~1` | gradient | 0.0587 | 0.959 | 0.9 | ok |
| SeqOneByOne:Bernoulli@0.2 | 200 | power20 | `~1` | gradient | 0.1 | 0.95 | 0.938 | ok |
| SeqOneByOne:Bernoulli@0.2 | 50 | power50 | `~1` | gradient | 0.144 | 0.951 | 0.9 | ok |
| SeqOneByOne:Bernoulli@0.2 | 200 | power50 | `~1` | gradient | 0.172 | 0.958 | 0.938 | ok |
| SeqOneByOne:Bernoulli@0.2 | 50 | power80 | `~1` | gradient | 0.264 | 0.956 | 0.9 | ok |
| SeqOneByOne:Bernoulli@0.2 | 200 | power80 | `~1` | gradient | 0.306 | 0.946 | 0.938 | ok |
| SeqOneByOne:Bernoulli@0.2 | 50 | power20 | `~1` | lik_ratio | 0.0665 | 0.948 | 0.9 | ok |
| SeqOneByOne:Bernoulli@0.2 | 200 | power20 | `~1` | lik_ratio | 0.1 | 0.95 | 0.938 | ok |
| SeqOneByOne:Bernoulli@0.2 | 50 | power50 | `~1` | lik_ratio | 0.143 | 0.942 | 0.9 | ok |
| SeqOneByOne:Bernoulli@0.2 | 200 | power50 | `~1` | lik_ratio | 0.178 | 0.954 | 0.938 | ok |
| SeqOneByOne:Bernoulli@0.2 | 50 | power80 | `~1` | lik_ratio | 0.274 | 0.951 | 0.9 | ok |
| SeqOneByOne:Bernoulli@0.2 | 200 | power80 | `~1` | lik_ratio | 0.308 | 0.944 | 0.938 | ok |
| SeqOneByOne:Bernoulli@0.2 | 50 | power20 | `~1` | score | 0.0794 | 0.93 | 0.9 | ok |
| SeqOneByOne:Bernoulli@0.2 | 200 | power20 | `~1` | score | 0.104 | 0.944 | 0.938 | ok |
| SeqOneByOne:Bernoulli@0.2 | 50 | power50 | `~1` | score | 0.167 | 0.918 | 0.9 | ok |
| SeqOneByOne:Bernoulli@0.2 | 200 | power50 | `~1` | score | 0.186 | 0.944 | 0.938 | ok |
| SeqOneByOne:Bernoulli@0.2 | 50 | power80 | `~1` | score | 0.301 | 0.927 | 0.9 | ok |
| SeqOneByOne:Bernoulli@0.2 | 200 | power80 | `~1` | score | 0.318 | 0.942 | 0.938 | ok |
| SeqOneByOne:Bernoulli@0.2 | 50 | power20 | `~1` | wald | 0.0955 | 0.94 | 0.9 | ok |
| SeqOneByOne:Bernoulli@0.2 | 200 | power20 | `~1` | wald | 0.098 | 0.95 | 0.938 | ok |
| SeqOneByOne:Bernoulli@0.2 | 50 | power50 | `~1` | wald | 0.169 | 0.94 | 0.9 | ok |
| SeqOneByOne:Bernoulli@0.2 | 200 | power50 | `~1` | wald | 0.188 | 0.948 | 0.938 | ok |
| SeqOneByOne:Bernoulli@0.2 | 50 | power80 | `~1` | wald | 0.277 | 0.945 | 0.9 | ok |
| SeqOneByOne:Bernoulli@0.2 | 200 | power80 | `~1` | wald | 0.308 | 0.952 | 0.938 | ok |
| SeqOneByOne:Efron | 50 | power20 | `~.` | gradient | 0.168 | 0.906 | 0.9 | ok |
| SeqOneByOne:Efron | 200 | power20 | `~.` | gradient | 0.136 | 0.934 | 0.938 | ok |
| SeqOneByOne:Efron | 50 | power50 | `~.` | gradient | 0.35 | 0.916 | 0.9 | ok |
| SeqOneByOne:Efron | 200 | power50 | `~.` | gradient | 0.344 | 0.938 | 0.938 | ok |
| SeqOneByOne:Efron | 50 | power80 | `~.` | gradient | 0.568 | 0.91 | 0.9 | ok |
| SeqOneByOne:Efron | 200 | power80 | `~.` | gradient | 0.6 | 0.926 | 0.938 | ok |
| SeqOneByOne:Efron | 50 | power20 | `~.` | lik_ratio | 0.212 | 0.908 | 0.9 | ok |
| SeqOneByOne:Efron | 200 | power20 | `~.` | lik_ratio | 0.139 | 0.934 | 0.938 | ok |
| SeqOneByOne:Efron | 50 | power50 | `~.` | lik_ratio | 0.369 | 0.914 | 0.9 | ok |
| SeqOneByOne:Efron | 200 | power50 | `~.` | lik_ratio | 0.345 | 0.938 | 0.938 | ok |
| SeqOneByOne:Efron | 50 | power80 | `~.` | lik_ratio | 0.561 | 0.91 | 0.9 | ok |
| SeqOneByOne:Efron | 200 | power80 | `~.` | lik_ratio | 0.604 | 0.926 | 0.938 | ok |
| SeqOneByOne:Efron | 50 | power20 | `~.` | score | 0.221 | 0.886 | 0.9 | ok |
| SeqOneByOne:Efron | 200 | power20 | `~.` | score | 0.146 | 0.926 | 0.938 | ok |
| SeqOneByOne:Efron | 50 | power50 | `~.` | score | 0.414 | 0.9 | 0.9 | ok |
| SeqOneByOne:Efron | 200 | power50 | `~.` | score | 0.35 | 0.934 | 0.938 | ok |
| SeqOneByOne:Efron | 50 | power80 | `~.` | score | 0.595 | 0.88 | 0.9 | ok |
| SeqOneByOne:Efron | 200 | power80 | `~.` | score | 0.608 | 0.922 | 0.938 | ok |
| SeqOneByOne:Efron | 50 | power20 | `~.` | wald | 0.109 | 0.962 | 0.9 | ok |
| SeqOneByOne:Efron | 200 | power20 | `~.` | wald | 0.127 | 0.951 | 0.938 | ok |
| SeqOneByOne:Efron | 50 | power50 | `~.` | wald | 0.195 | 0.941 | 0.9 | ok |
| SeqOneByOne:Efron | 200 | power50 | `~.` | wald | 0.313 | 0.951 | 0.938 | ok |
| SeqOneByOne:Efron | 50 | power80 | `~.` | wald | 0.388 | 0.957 | 0.9 | ok |
| SeqOneByOne:Efron | 200 | power80 | `~.` | wald | 0.579 | 0.941 | 0.938 | ok |
| SeqOneByOne:Efron | 50 | power20 | `~1` | gradient | 0.117 | 0.929 | 0.9 | ok |
| SeqOneByOne:Efron | 200 | power20 | `~1` | gradient | 0.11 | 0.944 | 0.938 | ok |
| SeqOneByOne:Efron | 50 | power50 | `~1` | gradient | 0.224 | 0.94 | 0.9 | ok |
| SeqOneByOne:Efron | 200 | power50 | `~1` | gradient | 0.24 | 0.952 | 0.938 | ok |
| SeqOneByOne:Efron | 50 | power80 | `~1` | gradient | 0.411 | 0.932 | 0.9 | ok |
| SeqOneByOne:Efron | 200 | power80 | `~1` | gradient | 0.428 | 0.95 | 0.938 | ok |
| SeqOneByOne:Efron | 50 | power20 | `~1` | lik_ratio | 0.132 | 0.929 | 0.9 | ok |
| SeqOneByOne:Efron | 200 | power20 | `~1` | lik_ratio | 0.11 | 0.944 | 0.938 | ok |
| SeqOneByOne:Efron | 50 | power50 | `~1` | lik_ratio | 0.244 | 0.933 | 0.9 | ok |
| SeqOneByOne:Efron | 200 | power50 | `~1` | lik_ratio | 0.244 | 0.95 | 0.938 | ok |
| SeqOneByOne:Efron | 50 | power80 | `~1` | lik_ratio | 0.428 | 0.93 | 0.9 | ok |
| SeqOneByOne:Efron | 200 | power80 | `~1` | lik_ratio | 0.43 | 0.948 | 0.938 | ok |
| SeqOneByOne:Efron | 50 | power20 | `~1` | score | 0.15 | 0.907 | 0.9 | ok |
| SeqOneByOne:Efron | 200 | power20 | `~1` | score | 0.118 | 0.938 | 0.938 | ok |
| SeqOneByOne:Efron | 50 | power50 | `~1` | score | 0.258 | 0.904 | 0.9 | ok |
| SeqOneByOne:Efron | 200 | power50 | `~1` | score | 0.259 | 0.94 | 0.938 | ok |
| SeqOneByOne:Efron | 50 | power80 | `~1` | score | 0.478 | 0.893 | 0.9 | ok |
| SeqOneByOne:Efron | 200 | power80 | `~1` | score | 0.454 | 0.946 | 0.938 | ok |
| SeqOneByOne:Efron | 50 | power20 | `~1` | wald | 0.101 | 0.958 | 0.9 | ok |
| SeqOneByOne:Efron | 200 | power20 | `~1` | wald | 0.11 | 0.95 | 0.938 | ok |
| SeqOneByOne:Efron | 50 | power50 | `~1` | wald | 0.227 | 0.952 | 0.9 | ok |
| SeqOneByOne:Efron | 200 | power50 | `~1` | wald | 0.24 | 0.954 | 0.938 | ok |
| SeqOneByOne:Efron | 50 | power80 | `~1` | wald | 0.372 | 0.952 | 0.9 | ok |
| SeqOneByOne:Efron | 200 | power80 | `~1` | wald | 0.418 | 0.954 | 0.938 | ok |
| SeqOneByOne:iBCRD | 50 | power20 | `~.` | gradient | 0.152 | 0.944 | 0.9 | ok |
| SeqOneByOne:iBCRD | 200 | power20 | `~.` | gradient | 0.142 | 0.948 | 0.938 | ok |
| SeqOneByOne:iBCRD | 50 | power50 | `~.` | gradient | 0.306 | 0.952 | 0.9 | ok |
| SeqOneByOne:iBCRD | 200 | power50 | `~.` | gradient | 0.372 | 0.956 | 0.938 | ok |
| SeqOneByOne:iBCRD | 50 | power80 | `~.` | gradient | 0.493 | 0.934 | 0.9 | ok |
| SeqOneByOne:iBCRD | 200 | power80 | `~.` | gradient | 0.622 | 0.944 | 0.938 | ok |
| SeqOneByOne:iBCRD | 50 | power20 | `~.` | lik_ratio | 0.186 | 0.948 | 0.9 | ok |
| SeqOneByOne:iBCRD | 200 | power20 | `~.` | lik_ratio | 0.145 | 0.946 | 0.938 | ok |
| SeqOneByOne:iBCRD | 50 | power50 | `~.` | lik_ratio | 0.321 | 0.948 | 0.9 | ok |
| SeqOneByOne:iBCRD | 200 | power50 | `~.` | lik_ratio | 0.369 | 0.956 | 0.938 | ok |
| SeqOneByOne:iBCRD | 50 | power80 | `~.` | lik_ratio | 0.503 | 0.92 | 0.9 | ok |
| SeqOneByOne:iBCRD | 200 | power80 | `~.` | lik_ratio | 0.621 | 0.946 | 0.938 | ok |
| SeqOneByOne:iBCRD | 50 | power20 | `~.` | score | 0.195 | 0.91 | 0.9 | ok |
| SeqOneByOne:iBCRD | 200 | power20 | `~.` | score | 0.16 | 0.946 | 0.938 | ok |
| SeqOneByOne:iBCRD | 50 | power50 | `~.` | score | 0.353 | 0.924 | 0.9 | ok |
| SeqOneByOne:iBCRD | 200 | power50 | `~.` | score | 0.382 | 0.952 | 0.938 | ok |
| SeqOneByOne:iBCRD | 50 | power80 | `~.` | score | 0.545 | 0.89 | 0.9 | ok |
| SeqOneByOne:iBCRD | 200 | power80 | `~.` | score | 0.632 | 0.938 | 0.938 | ok |
| SeqOneByOne:iBCRD | 50 | power20 | `~.` | wald | 0.0984 | 0.973 | 0.9 | ok |
| SeqOneByOne:iBCRD | 200 | power20 | `~.` | wald | 0.12 | 0.959 | 0.938 | ok |
| SeqOneByOne:iBCRD | 50 | power50 | `~.` | wald | 0.215 | 0.961 | 0.9 | ok |
| SeqOneByOne:iBCRD | 200 | power50 | `~.` | wald | 0.328 | 0.961 | 0.938 | ok |
| SeqOneByOne:iBCRD | 50 | power80 | `~.` | wald | 0.324 | 0.956 | 0.9 | ok |
| SeqOneByOne:iBCRD | 200 | power80 | `~.` | wald | 0.606 | 0.954 | 0.938 | ok |
| SeqOneByOne:iBCRD | 50 | power20 | `~1` | gradient | 0.0844 | 0.956 | 0.9 | ok |
| SeqOneByOne:iBCRD | 200 | power20 | `~1` | gradient | 0.106 | 0.952 | 0.938 | ok |
| SeqOneByOne:iBCRD | 50 | power50 | `~1` | gradient | 0.205 | 0.95 | 0.9 | ok |
| SeqOneByOne:iBCRD | 200 | power50 | `~1` | gradient | 0.234 | 0.952 | 0.938 | ok |
| SeqOneByOne:iBCRD | 50 | power80 | `~1` | gradient | 0.365 | 0.949 | 0.9 | ok |
| SeqOneByOne:iBCRD | 200 | power80 | `~1` | gradient | 0.423 | 0.958 | 0.938 | ok |
| SeqOneByOne:iBCRD | 50 | power20 | `~1` | lik_ratio | 0.0991 | 0.944 | 0.9 | ok |
| SeqOneByOne:iBCRD | 200 | power20 | `~1` | lik_ratio | 0.11 | 0.948 | 0.938 | ok |
| SeqOneByOne:iBCRD | 50 | power50 | `~1` | lik_ratio | 0.213 | 0.946 | 0.9 | ok |
| SeqOneByOne:iBCRD | 200 | power50 | `~1` | lik_ratio | 0.239 | 0.95 | 0.938 | ok |
| SeqOneByOne:iBCRD | 50 | power80 | `~1` | lik_ratio | 0.382 | 0.949 | 0.9 | ok |
| SeqOneByOne:iBCRD | 200 | power80 | `~1` | lik_ratio | 0.431 | 0.95 | 0.938 | ok |
| SeqOneByOne:iBCRD | 50 | power20 | `~1` | score | 0.136 | 0.933 | 0.9 | ok |
| SeqOneByOne:iBCRD | 200 | power20 | `~1` | score | 0.114 | 0.942 | 0.938 | ok |
| SeqOneByOne:iBCRD | 50 | power50 | `~1` | score | 0.262 | 0.923 | 0.9 | ok |
| SeqOneByOne:iBCRD | 200 | power50 | `~1` | score | 0.251 | 0.944 | 0.938 | ok |
| SeqOneByOne:iBCRD | 50 | power80 | `~1` | score | 0.419 | 0.915 | 0.9 | ok |
| SeqOneByOne:iBCRD | 200 | power80 | `~1` | score | 0.449 | 0.948 | 0.938 | ok |
| SeqOneByOne:iBCRD | 50 | power20 | `~1` | wald | 0.092 | 0.965 | 0.9 | ok |
| SeqOneByOne:iBCRD | 200 | power20 | `~1` | wald | 0.106 | 0.956 | 0.938 | ok |
| SeqOneByOne:iBCRD | 50 | power50 | `~1` | wald | 0.203 | 0.96 | 0.9 | ok |
| SeqOneByOne:iBCRD | 200 | power50 | `~1` | wald | 0.234 | 0.952 | 0.938 | ok |
| SeqOneByOne:iBCRD | 50 | power80 | `~1` | wald | 0.342 | 0.958 | 0.9 | ok |
| SeqOneByOne:iBCRD | 200 | power80 | `~1` | wald | 0.417 | 0.958 | 0.938 | ok |
| SeqOneByOne:iBCRD@0.2 | 50 | power20 | `~.` | gradient | 0.128 | 0.928 | 0.9 | ok |
| SeqOneByOne:iBCRD@0.2 | 200 | power20 | `~.` | gradient | 0.136 | 0.928 | 0.938 | ok |
| SeqOneByOne:iBCRD@0.2 | 50 | power50 | `~.` | gradient | 0.226 | 0.914 | 0.9 | ok |
| SeqOneByOne:iBCRD@0.2 | 200 | power50 | `~.` | gradient | 0.242 | 0.926 | 0.938 | ok |
| SeqOneByOne:iBCRD@0.2 | 50 | power80 | `~.` | gradient | 0.385 | 0.914 | 0.9 | ok |
| SeqOneByOne:iBCRD@0.2 | 200 | power80 | `~.` | gradient | 0.44 | 0.924 | 0.938 | ok |
| SeqOneByOne:iBCRD@0.2 | 50 | power20 | `~.` | lik_ratio | 0.159 | 0.924 | 0.9 | ok |
| SeqOneByOne:iBCRD@0.2 | 200 | power20 | `~.` | lik_ratio | 0.137 | 0.928 | 0.938 | ok |
| SeqOneByOne:iBCRD@0.2 | 50 | power50 | `~.` | lik_ratio | 0.238 | 0.912 | 0.9 | ok |
| SeqOneByOne:iBCRD@0.2 | 200 | power50 | `~.` | lik_ratio | 0.246 | 0.924 | 0.938 | ok |
| SeqOneByOne:iBCRD@0.2 | 50 | power80 | `~.` | lik_ratio | 0.415 | 0.906 | 0.9 | ok |
| SeqOneByOne:iBCRD@0.2 | 200 | power80 | `~.` | lik_ratio | 0.434 | 0.922 | 0.938 | ok |
| SeqOneByOne:iBCRD@0.2 | 50 | power20 | `~.` | score | 0.172 | 0.888 | 0.9 | ok |
| SeqOneByOne:iBCRD@0.2 | 200 | power20 | `~.` | score | 0.138 | 0.924 | 0.938 | ok |
| SeqOneByOne:iBCRD@0.2 | 50 | power50 | `~.` | score | 0.265 | 0.88 | 0.9 | ok |
| SeqOneByOne:iBCRD@0.2 | 200 | power50 | `~.` | score | 0.254 | 0.92 | 0.938 | ok |
| SeqOneByOne:iBCRD@0.2 | 50 | power80 | `~.` | score | 0.434 | 0.865 | 0.805 | ok |
| SeqOneByOne:iBCRD@0.2 | 200 | power80 | `~.` | score | 0.464 | 0.916 | 0.938 | ok |
| SeqOneByOne:iBCRD@0.2 | 50 | power20 | `~.` | wald | 0.145 | 0.928 | 0.9 | ok |
| SeqOneByOne:iBCRD@0.2 | 200 | power20 | `~.` | wald | 0.113 | 0.94 | 0.938 | ok |
| SeqOneByOne:iBCRD@0.2 | 50 | power50 | `~.` | wald | 0.137 | 0.929 | 0.9 | ok |
| SeqOneByOne:iBCRD@0.2 | 200 | power50 | `~.` | wald | 0.228 | 0.94 | 0.938 | ok |
| SeqOneByOne:iBCRD@0.2 | 50 | power80 | `~.` | wald | 0.379 | 0.923 | 0.9 | ok |
| SeqOneByOne:iBCRD@0.2 | 200 | power80 | `~.` | wald | 0.411 | 0.931 | 0.938 | ok |
| SeqOneByOne:iBCRD@0.2 | 50 | power20 | `~1` | gradient | 0.0804 | 0.944 | 0.9 | ok |
| SeqOneByOne:iBCRD@0.2 | 200 | power20 | `~1` | gradient | 0.092 | 0.946 | 0.938 | ok |
| SeqOneByOne:iBCRD@0.2 | 50 | power50 | `~1` | gradient | 0.15 | 0.949 | 0.9 | ok |
| SeqOneByOne:iBCRD@0.2 | 200 | power50 | `~1` | gradient | 0.188 | 0.942 | 0.938 | ok |
| SeqOneByOne:iBCRD@0.2 | 50 | power80 | `~1` | gradient | 0.259 | 0.945 | 0.9 | ok |
| SeqOneByOne:iBCRD@0.2 | 200 | power80 | `~1` | gradient | 0.302 | 0.942 | 0.938 | ok |
| SeqOneByOne:iBCRD@0.2 | 50 | power20 | `~1` | lik_ratio | 0.0943 | 0.933 | 0.9 | ok |
| SeqOneByOne:iBCRD@0.2 | 200 | power20 | `~1` | lik_ratio | 0.092 | 0.944 | 0.938 | ok |
| SeqOneByOne:iBCRD@0.2 | 50 | power50 | `~1` | lik_ratio | 0.154 | 0.938 | 0.9 | ok |
| SeqOneByOne:iBCRD@0.2 | 200 | power50 | `~1` | lik_ratio | 0.188 | 0.942 | 0.938 | ok |
| SeqOneByOne:iBCRD@0.2 | 50 | power80 | `~1` | lik_ratio | 0.261 | 0.931 | 0.9 | ok |
| SeqOneByOne:iBCRD@0.2 | 200 | power80 | `~1` | lik_ratio | 0.304 | 0.942 | 0.938 | ok |
| SeqOneByOne:iBCRD@0.2 | 50 | power20 | `~1` | score | 0.114 | 0.908 | 0.9 | ok |
| SeqOneByOne:iBCRD@0.2 | 200 | power20 | `~1` | score | 0.098 | 0.94 | 0.938 | ok |
| SeqOneByOne:iBCRD@0.2 | 50 | power50 | `~1` | score | 0.183 | 0.905 | 0.9 | ok |
| SeqOneByOne:iBCRD@0.2 | 200 | power50 | `~1` | score | 0.204 | 0.938 | 0.938 | ok |
| SeqOneByOne:iBCRD@0.2 | 50 | power80 | `~1` | score | 0.298 | 0.916 | 0.9 | ok |
| SeqOneByOne:iBCRD@0.2 | 200 | power80 | `~1` | score | 0.318 | 0.938 | 0.938 | ok |
| SeqOneByOne:iBCRD@0.2 | 50 | power20 | `~1` | wald | 0.101 | 0.94 | 0.9 | ok |
| SeqOneByOne:iBCRD@0.2 | 200 | power20 | `~1` | wald | 0.082 | 0.944 | 0.938 | ok |
| SeqOneByOne:iBCRD@0.2 | 50 | power50 | `~1` | wald | 0.164 | 0.938 | 0.9 | ok |
| SeqOneByOne:iBCRD@0.2 | 200 | power50 | `~1` | wald | 0.182 | 0.948 | 0.938 | ok |
| SeqOneByOne:iBCRD@0.2 | 50 | power80 | `~1` | wald | 0.263 | 0.94 | 0.9 | ok |
| SeqOneByOne:iBCRD@0.2 | 200 | power80 | `~1` | wald | 0.296 | 0.942 | 0.938 | ok |
| SeqOneByOne:KK14 | 50 | power20 | `~.` | gradient | 0.156 | 0.926 | 0.9 | ok |
| SeqOneByOne:KK14 | 200 | power20 | `~.` | gradient | 0.164 | 0.94 | 0.938 | ok |
| SeqOneByOne:KK14 | 50 | power50 | `~.` | gradient | 0.322 | 0.918 | 0.9 | ok |
| SeqOneByOne:KK14 | 200 | power50 | `~.` | gradient | 0.392 | 0.94 | 0.938 | ok |
| SeqOneByOne:KK14 | 50 | power80 | `~.` | gradient | 0.525 | 0.924 | 0.9 | ok |
| SeqOneByOne:KK14 | 200 | power80 | `~.` | gradient | 0.66 | 0.932 | 0.938 | ok |
| SeqOneByOne:KK14 | 50 | power20 | `~.` | lik_ratio | 0.197 | 0.922 | 0.9 | ok |
| SeqOneByOne:KK14 | 200 | power20 | `~.` | lik_ratio | 0.167 | 0.94 | 0.938 | ok |
| SeqOneByOne:KK14 | 50 | power50 | `~.` | lik_ratio | 0.348 | 0.908 | 0.9 | ok |
| SeqOneByOne:KK14 | 200 | power50 | `~.` | lik_ratio | 0.386 | 0.94 | 0.938 | ok |
| SeqOneByOne:KK14 | 50 | power80 | `~.` | lik_ratio | 0.545 | 0.91 | 0.9 | ok |
| SeqOneByOne:KK14 | 200 | power80 | `~.` | lik_ratio | 0.66 | 0.93 | 0.938 | ok |
| SeqOneByOne:KK14 | 50 | power20 | `~.` | score | 0.172 | 0.894 | 0.9 | ok |
| SeqOneByOne:KK14 | 200 | power20 | `~.` | score | 0.17 | 0.934 | 0.938 | ok |
| SeqOneByOne:KK14 | 50 | power50 | `~.` | score | 0.352 | 0.886 | 0.79 | ok |
| SeqOneByOne:KK14 | 200 | power50 | `~.` | score | 0.402 | 0.934 | 0.938 | ok |
| SeqOneByOne:KK14 | 50 | power80 | `~.` | score | 0.57 | 0.882 | 0.775 | ok |
| SeqOneByOne:KK14 | 200 | power80 | `~.` | score | 0.668 | 0.918 | 0.938 | ok |
| SeqOneByOne:KK14 | 50 | power20 | `~.` | wald | 0.0914 | 0.971 | 0.9 | ok |
| SeqOneByOne:KK14 | 200 | power20 | `~.` | wald | 0.147 | 0.953 | 0.938 | ok |
| SeqOneByOne:KK14 | 50 | power50 | `~.` | wald | 0.198 | 0.977 | 0.9 | ok |
| SeqOneByOne:KK14 | 200 | power50 | `~.` | wald | 0.342 | 0.956 | 0.938 | ok |
| SeqOneByOne:KK14 | 50 | power80 | `~.` | wald | 0.36 | 0.974 | 0.8 | ok |
| SeqOneByOne:KK14 | 200 | power80 | `~.` | wald | 0.603 | 0.949 | 0.938 | ok |
| SeqOneByOne:KK14 | 50 | power20 | `~1` | gradient | 0.0835 | 0.96 | 0.9 | ok |
| SeqOneByOne:KK14 | 200 | power20 | `~1` | gradient | 0.1 | 0.984 | 0.938 | ok |
| SeqOneByOne:KK14 | 50 | power50 | `~1` | gradient | 0.221 | 0.964 | 0.9 | ok |
| SeqOneByOne:KK14 | 200 | power50 | `~1` | gradient | 0.248 | 0.98 | 0.938 | ok |
| SeqOneByOne:KK14 | 50 | power80 | `~1` | gradient | 0.381 | 0.966 | 0.9 | ok |
| SeqOneByOne:KK14 | 200 | power80 | `~1` | gradient | 0.484 | 0.99 | 0.938 | ok |
| SeqOneByOne:KK14 | 50 | power20 | `~1` | lik_ratio | 0.1 | 0.958 | 0.9 | ok |
| SeqOneByOne:KK14 | 200 | power20 | `~1` | lik_ratio | 0.102 | 0.984 | 0.938 | ok |
| SeqOneByOne:KK14 | 50 | power50 | `~1` | lik_ratio | 0.23 | 0.966 | 0.9 | ok |
| SeqOneByOne:KK14 | 200 | power50 | `~1` | lik_ratio | 0.257 | 0.98 | 0.938 | ok |
| SeqOneByOne:KK14 | 50 | power80 | `~1` | lik_ratio | 0.402 | 0.962 | 0.9 | ok |
| SeqOneByOne:KK14 | 200 | power80 | `~1` | lik_ratio | 0.489 | 0.99 | 0.938 | ok |
| SeqOneByOne:KK14 | 50 | power20 | `~1` | score | 0.115 | 0.943 | 0.9 | ok |
| SeqOneByOne:KK14 | 200 | power20 | `~1` | score | 0.108 | 0.98 | 0.938 | ok |
| SeqOneByOne:KK14 | 50 | power50 | `~1` | score | 0.256 | 0.955 | 0.9 | ok |
| SeqOneByOne:KK14 | 200 | power50 | `~1` | score | 0.275 | 0.978 | 0.938 | ok |
| SeqOneByOne:KK14 | 50 | power80 | `~1` | score | 0.439 | 0.944 | 0.9 | ok |
| SeqOneByOne:KK14 | 200 | power80 | `~1` | score | 0.504 | 0.988 | 0.938 | ok |
| SeqOneByOne:KK14 | 50 | power20 | `~1` | wald | 0.0893 | 0.965 | 0.9 | ok |
| SeqOneByOne:KK14 | 200 | power20 | `~1` | wald | 0.128 | 0.964 | 0.938 | ok |
| SeqOneByOne:KK14 | 50 | power50 | `~1` | wald | 0.209 | 0.972 | 0.9 | ok |
| SeqOneByOne:KK14 | 200 | power50 | `~1` | wald | 0.309 | 0.962 | 0.938 | ok |
| SeqOneByOne:KK14 | 50 | power80 | `~1` | wald | 0.353 | 0.965 | 0.9 | ok |
| SeqOneByOne:KK14 | 200 | power80 | `~1` | wald | 0.536 | 0.962 | 0.938 | ok |
| SeqOneByOne:KK21 | 50 | power20 | `~.` | gradient | 0.17 | 0.926 | 0.9 | ok |
| SeqOneByOne:KK21 | 200 | power20 | `~.` | gradient | 0.148 | 0.96 | 0.938 | ok |
| SeqOneByOne:KK21 | 50 | power50 | `~.` | gradient | 0.343 | 0.912 | 0.9 | ok |
| SeqOneByOne:KK21 | 200 | power50 | `~.` | gradient | 0.386 | 0.944 | 0.938 | ok |
| SeqOneByOne:KK21 | 50 | power80 | `~.` | gradient | 0.524 | 0.908 | 0.9 | ok |
| SeqOneByOne:KK21 | 200 | power80 | `~.` | gradient | 0.602 | 0.96 | 0.938 | ok |
| SeqOneByOne:KK21 | 50 | power20 | `~.` | lik_ratio | 0.206 | 0.918 | 0.9 | ok |
| SeqOneByOne:KK21 | 200 | power20 | `~.` | lik_ratio | 0.154 | 0.96 | 0.938 | ok |
| SeqOneByOne:KK21 | 50 | power50 | `~.` | lik_ratio | 0.363 | 0.906 | 0.9 | ok |
| SeqOneByOne:KK21 | 200 | power50 | `~.` | lik_ratio | 0.386 | 0.944 | 0.938 | ok |
| SeqOneByOne:KK21 | 50 | power80 | `~.` | lik_ratio | 0.543 | 0.894 | 0.9 | ok |
| SeqOneByOne:KK21 | 200 | power80 | `~.` | lik_ratio | 0.612 | 0.954 | 0.938 | ok |
| SeqOneByOne:KK21 | 50 | power20 | `~.` | score | 0.193 | 0.89 | 0.9 | ok |
| SeqOneByOne:KK21 | 200 | power20 | `~.` | score | 0.168 | 0.95 | 0.938 | ok |
| SeqOneByOne:KK21 | 50 | power50 | `~.` | score | 0.363 | 0.872 | 0.9 | ok |
| SeqOneByOne:KK21 | 200 | power50 | `~.` | score | 0.392 | 0.938 | 0.938 | ok |
| SeqOneByOne:KK21 | 50 | power80 | `~.` | score | 0.577 | 0.874 | 0.9 | ok |
| SeqOneByOne:KK21 | 200 | power80 | `~.` | score | 0.634 | 0.952 | 0.938 | ok |
| SeqOneByOne:KK21 | 50 | power20 | `~.` | wald | 0.0904 | 0.96 | 0.9 | ok |
| SeqOneByOne:KK21 | 200 | power20 | `~.` | wald | 0.116 | 0.96 | 0.938 | ok |
| SeqOneByOne:KK21 | 50 | power50 | `~.` | wald | 0.234 | 0.953 | 0.9 | ok |
| SeqOneByOne:KK21 | 200 | power50 | `~.` | wald | 0.331 | 0.952 | 0.938 | ok |
| SeqOneByOne:KK21 | 50 | power80 | `~.` | wald | 0.339 | 0.967 | 0.9 | ok |
| SeqOneByOne:KK21 | 200 | power80 | `~.` | wald | 0.548 | 0.97 | 0.938 | ok |
| SeqOneByOne:KK21 | 50 | power20 | `~1` | gradient | 0.0716 | 0.957 | 0.9 | ok |
| SeqOneByOne:KK21 | 200 | power20 | `~1` | gradient | 0.082 | 0.978 | 0.938 | ok |
| SeqOneByOne:KK21 | 50 | power50 | `~1` | gradient | 0.208 | 0.98 | 0.9 | ok |
| SeqOneByOne:KK21 | 200 | power50 | `~1` | gradient | 0.238 | 0.966 | 0.938 | ok |
| SeqOneByOne:KK21 | 50 | power80 | `~1` | gradient | 0.4 | 0.962 | 0.9 | ok |
| SeqOneByOne:KK21 | 200 | power80 | `~1` | gradient | 0.457 | 0.978 | 0.938 | ok |
| SeqOneByOne:KK21 | 50 | power20 | `~1` | lik_ratio | 0.0907 | 0.957 | 0.9 | ok |
| SeqOneByOne:KK21 | 200 | power20 | `~1` | lik_ratio | 0.0802 | 0.978 | 0.938 | ok |
| SeqOneByOne:KK21 | 50 | power50 | `~1` | lik_ratio | 0.23 | 0.969 | 0.9 | ok |
| SeqOneByOne:KK21 | 200 | power50 | `~1` | lik_ratio | 0.243 | 0.966 | 0.938 | ok |
| SeqOneByOne:KK21 | 50 | power80 | `~1` | lik_ratio | 0.415 | 0.956 | 0.9 | ok |
| SeqOneByOne:KK21 | 200 | power80 | `~1` | lik_ratio | 0.461 | 0.978 | 0.938 | ok |
| SeqOneByOne:KK21 | 50 | power20 | `~1` | score | 0.101 | 0.931 | 0.9 | ok |
| SeqOneByOne:KK21 | 200 | power20 | `~1` | score | 0.086 | 0.978 | 0.938 | ok |
| SeqOneByOne:KK21 | 50 | power50 | `~1` | score | 0.271 | 0.953 | 0.9 | ok |
| SeqOneByOne:KK21 | 200 | power50 | `~1` | score | 0.242 | 0.962 | 0.938 | ok |
| SeqOneByOne:KK21 | 50 | power80 | `~1` | score | 0.473 | 0.923 | 0.9 | ok |
| SeqOneByOne:KK21 | 200 | power80 | `~1` | score | 0.477 | 0.976 | 0.938 | ok |
| SeqOneByOne:KK21 | 50 | power20 | `~1` | wald | 0.0781 | 0.97 | 0.9 | ok |
| SeqOneByOne:KK21 | 200 | power20 | `~1` | wald | 0.116 | 0.97 | 0.938 | ok |
| SeqOneByOne:KK21 | 50 | power50 | `~1` | wald | 0.206 | 0.98 | 0.9 | ok |
| SeqOneByOne:KK21 | 200 | power50 | `~1` | wald | 0.277 | 0.956 | 0.938 | ok |
| SeqOneByOne:KK21 | 50 | power80 | `~1` | wald | 0.409 | 0.953 | 0.9 | ok |
| SeqOneByOne:KK21 | 200 | power80 | `~1` | wald | 0.501 | 0.966 | 0.938 | ok |
| SeqOneByOne:KK21stepwise | 50 | power20 | `~.` | gradient | 0.148 | 0.918 | 0.9 | ok |
| SeqOneByOne:KK21stepwise | 200 | power20 | `~.` | gradient | 0.174 | 0.944 | 0.938 | ok |
| SeqOneByOne:KK21stepwise | 50 | power50 | `~.` | gradient | 0.329 | 0.922 | 0.9 | ok |
| SeqOneByOne:KK21stepwise | 200 | power50 | `~.` | gradient | 0.38 | 0.934 | 0.938 | ok |
| SeqOneByOne:KK21stepwise | 50 | power80 | `~.` | gradient | 0.542 | 0.91 | 0.9 | ok |
| SeqOneByOne:KK21stepwise | 200 | power80 | `~.` | gradient | 0.62 | 0.946 | 0.938 | ok |
| SeqOneByOne:KK21stepwise | 50 | power20 | `~.` | lik_ratio | 0.193 | 0.914 | 0.9 | ok |
| SeqOneByOne:KK21stepwise | 200 | power20 | `~.` | lik_ratio | 0.177 | 0.942 | 0.938 | ok |
| SeqOneByOne:KK21stepwise | 50 | power50 | `~.` | lik_ratio | 0.366 | 0.924 | 0.9 | ok |
| SeqOneByOne:KK21stepwise | 200 | power50 | `~.` | lik_ratio | 0.374 | 0.932 | 0.938 | ok |
| SeqOneByOne:KK21stepwise | 50 | power80 | `~.` | lik_ratio | 0.567 | 0.9 | 0.9 | ok |
| SeqOneByOne:KK21stepwise | 200 | power80 | `~.` | lik_ratio | 0.63 | 0.948 | 0.938 | ok |
| SeqOneByOne:KK21stepwise | 50 | power20 | `~.` | score | 0.189 | 0.892 | 0.9 | ok |
| SeqOneByOne:KK21stepwise | 200 | power20 | `~.` | score | 0.19 | 0.938 | 0.938 | ok |
| SeqOneByOne:KK21stepwise | 50 | power50 | `~.` | score | 0.382 | 0.89 | 0.9 | ok |
| SeqOneByOne:KK21stepwise | 200 | power50 | `~.` | score | 0.39 | 0.93 | 0.938 | ok |
| SeqOneByOne:KK21stepwise | 50 | power80 | `~.` | score | 0.548 | 0.872 | 0.79 | ok |
| SeqOneByOne:KK21stepwise | 200 | power80 | `~.` | score | 0.642 | 0.94 | 0.938 | ok |
| SeqOneByOne:KK21stepwise | 50 | power20 | `~.` | wald | 0.0632 | 0.984 | 0.9 | ok |
| SeqOneByOne:KK21stepwise | 200 | power20 | `~.` | wald | 0.146 | 0.966 | 0.938 | ok |
| SeqOneByOne:KK21stepwise | 50 | power50 | `~.` | wald | 0.197 | 0.978 | 0.9 | ok |
| SeqOneByOne:KK21stepwise | 200 | power50 | `~.` | wald | 0.335 | 0.957 | 0.938 | ok |
| SeqOneByOne:KK21stepwise | 50 | power80 | `~.` | wald | 0.328 | 0.984 | 0.9 | ok |
| SeqOneByOne:KK21stepwise | 200 | power80 | `~.` | wald | 0.564 | 0.959 | 0.938 | ok |
| SeqOneByOne:KK21stepwise | 50 | power20 | `~1` | gradient | 0.0891 | 0.963 | 0.9 | ok |
| SeqOneByOne:KK21stepwise | 200 | power20 | `~1` | gradient | 0.114 | 0.978 | 0.938 | ok |
| SeqOneByOne:KK21stepwise | 50 | power50 | `~1` | gradient | 0.23 | 0.969 | 0.9 | ok |
| SeqOneByOne:KK21stepwise | 200 | power50 | `~1` | gradient | 0.257 | 0.972 | 0.938 | ok |
| SeqOneByOne:KK21stepwise | 50 | power80 | `~1` | gradient | 0.395 | 0.965 | 0.9 | ok |
| SeqOneByOne:KK21stepwise | 200 | power80 | `~1` | gradient | 0.471 | 0.97 | 0.938 | ok |
| SeqOneByOne:KK21stepwise | 50 | power20 | `~1` | lik_ratio | 0.0943 | 0.952 | 0.9 | ok |
| SeqOneByOne:KK21stepwise | 200 | power20 | `~1` | lik_ratio | 0.116 | 0.978 | 0.938 | ok |
| SeqOneByOne:KK21stepwise | 50 | power50 | `~1` | lik_ratio | 0.254 | 0.969 | 0.9 | ok |
| SeqOneByOne:KK21stepwise | 200 | power50 | `~1` | lik_ratio | 0.261 | 0.97 | 0.938 | ok |
| SeqOneByOne:KK21stepwise | 50 | power80 | `~1` | lik_ratio | 0.404 | 0.965 | 0.9 | ok |
| SeqOneByOne:KK21stepwise | 200 | power80 | `~1` | lik_ratio | 0.474 | 0.968 | 0.938 | ok |
| SeqOneByOne:KK21stepwise | 50 | power20 | `~1` | score | 0.122 | 0.939 | 0.9 | ok |
| SeqOneByOne:KK21stepwise | 200 | power20 | `~1` | score | 0.122 | 0.97 | 0.938 | ok |
| SeqOneByOne:KK21stepwise | 50 | power50 | `~1` | score | 0.278 | 0.952 | 0.9 | ok |
| SeqOneByOne:KK21stepwise | 200 | power50 | `~1` | score | 0.277 | 0.964 | 0.938 | ok |
| SeqOneByOne:KK21stepwise | 50 | power80 | `~1` | score | 0.462 | 0.945 | 0.9 | ok |
| SeqOneByOne:KK21stepwise | 200 | power80 | `~1` | score | 0.493 | 0.964 | 0.938 | ok |
| SeqOneByOne:KK21stepwise | 50 | power20 | `~1` | wald | 0.101 | 0.965 | 0.9 | ok |
| SeqOneByOne:KK21stepwise | 200 | power20 | `~1` | wald | 0.144 | 0.966 | 0.938 | ok |
| SeqOneByOne:KK21stepwise | 50 | power50 | `~1` | wald | 0.232 | 0.98 | 0.9 | ok |
| SeqOneByOne:KK21stepwise | 200 | power50 | `~1` | wald | 0.325 | 0.95 | 0.938 | ok |
| SeqOneByOne:KK21stepwise | 50 | power80 | `~1` | wald | 0.4 | 0.963 | 0.9 | ok |
| SeqOneByOne:KK21stepwise | 200 | power80 | `~1` | wald | 0.537 | 0.952 | 0.938 | ok |
| SeqOneByOne:PocockSimon | 50 | power20 | `~.` | gradient | 0.158 | 0.924 | 0.9 | ok |
| SeqOneByOne:PocockSimon | 200 | power20 | `~.` | gradient | 0.128 | 0.952 | 0.938 | ok |
| SeqOneByOne:PocockSimon | 50 | power50 | `~.` | gradient | 0.334 | 0.904 | 0.9 | ok |
| SeqOneByOne:PocockSimon | 200 | power50 | `~.` | gradient | 0.322 | 0.962 | 0.938 | ok |
| SeqOneByOne:PocockSimon | 50 | power80 | `~.` | gradient | 0.544 | 0.928 | 0.9 | ok |
| SeqOneByOne:PocockSimon | 200 | power80 | `~.` | gradient | 0.616 | 0.96 | 0.938 | ok |
| SeqOneByOne:PocockSimon | 50 | power20 | `~.` | lik_ratio | 0.213 | 0.924 | 0.9 | ok |
| SeqOneByOne:PocockSimon | 200 | power20 | `~.` | lik_ratio | 0.129 | 0.948 | 0.938 | ok |
| SeqOneByOne:PocockSimon | 50 | power50 | `~.` | lik_ratio | 0.357 | 0.898 | 0.9 | ok |
| SeqOneByOne:PocockSimon | 200 | power50 | `~.` | lik_ratio | 0.325 | 0.96 | 0.938 | ok |
| SeqOneByOne:PocockSimon | 50 | power80 | `~.` | lik_ratio | 0.554 | 0.914 | 0.9 | ok |
| SeqOneByOne:PocockSimon | 200 | power80 | `~.` | lik_ratio | 0.624 | 0.958 | 0.938 | ok |
| SeqOneByOne:PocockSimon | 50 | power20 | `~.` | score | 0.21 | 0.898 | 0.9 | ok |
| SeqOneByOne:PocockSimon | 200 | power20 | `~.` | score | 0.136 | 0.948 | 0.938 | ok |
| SeqOneByOne:PocockSimon | 50 | power50 | `~.` | score | 0.373 | 0.888 | 0.9 | ok |
| SeqOneByOne:PocockSimon | 200 | power50 | `~.` | score | 0.339 | 0.952 | 0.938 | ok |
| SeqOneByOne:PocockSimon | 50 | power80 | `~.` | score | 0.606 | 0.892 | 0.9 | ok |
| SeqOneByOne:PocockSimon | 200 | power80 | `~.` | score | 0.648 | 0.954 | 0.938 | ok |
| SeqOneByOne:PocockSimon | 50 | power20 | `~.` | wald | 0.0815 | 0.957 | 0.9 | ok |
| SeqOneByOne:PocockSimon | 200 | power20 | `~.` | wald | 0.105 | 0.953 | 0.938 | ok |
| SeqOneByOne:PocockSimon | 50 | power50 | `~.` | wald | 0.22 | 0.93 | 0.9 | ok |
| SeqOneByOne:PocockSimon | 200 | power50 | `~.` | wald | 0.281 | 0.972 | 0.938 | ok |
| SeqOneByOne:PocockSimon | 50 | power80 | `~.` | wald | 0.404 | 0.917 | 0.9 | ok |
| SeqOneByOne:PocockSimon | 200 | power80 | `~.` | wald | 0.571 | 0.965 | 0.938 | ok |
| SeqOneByOne:PocockSimon | 50 | power20 | `~1` | gradient | 0.108 | 0.973 | 0.9 | ok |
| SeqOneByOne:PocockSimon | 200 | power20 | `~1` | gradient | 0.094 | 0.958 | 0.938 | ok |
| SeqOneByOne:PocockSimon | 50 | power50 | `~1` | gradient | 0.229 | 0.976 | 0.9 | ok |
| SeqOneByOne:PocockSimon | 200 | power50 | `~1` | gradient | 0.232 | 0.962 | 0.938 | ok |
| SeqOneByOne:PocockSimon | 50 | power80 | `~1` | gradient | 0.397 | 0.975 | 0.9 | ok |
| SeqOneByOne:PocockSimon | 200 | power80 | `~1` | gradient | 0.432 | 0.964 | 0.938 | ok |
| SeqOneByOne:PocockSimon | 50 | power20 | `~1` | lik_ratio | 0.114 | 0.973 | 0.9 | ok |
| SeqOneByOne:PocockSimon | 200 | power20 | `~1` | lik_ratio | 0.0922 | 0.956 | 0.938 | ok |
| SeqOneByOne:PocockSimon | 50 | power50 | `~1` | lik_ratio | 0.24 | 0.971 | 0.9 | ok |
| SeqOneByOne:PocockSimon | 200 | power50 | `~1` | lik_ratio | 0.236 | 0.962 | 0.938 | ok |
| SeqOneByOne:PocockSimon | 50 | power80 | `~1` | lik_ratio | 0.395 | 0.971 | 0.9 | ok |
| SeqOneByOne:PocockSimon | 200 | power80 | `~1` | lik_ratio | 0.434 | 0.964 | 0.938 | ok |
| SeqOneByOne:PocockSimon | 50 | power20 | `~1` | score | 0.157 | 0.962 | 0.9 | ok |
| SeqOneByOne:PocockSimon | 200 | power20 | `~1` | score | 0.098 | 0.956 | 0.938 | ok |
| SeqOneByOne:PocockSimon | 50 | power50 | `~1` | score | 0.305 | 0.96 | 0.9 | ok |
| SeqOneByOne:PocockSimon | 200 | power50 | `~1` | score | 0.246 | 0.956 | 0.938 | ok |
| SeqOneByOne:PocockSimon | 50 | power80 | `~1` | score | 0.443 | 0.949 | 0.9 | ok |
| SeqOneByOne:PocockSimon | 200 | power80 | `~1` | score | 0.454 | 0.96 | 0.938 | ok |
| SeqOneByOne:PocockSimon | 50 | power20 | `~1` | wald | 0.0907 | 0.977 | 0.9 | ok |
| SeqOneByOne:PocockSimon | 200 | power20 | `~1` | wald | 0.092 | 0.966 | 0.938 | ok |
| SeqOneByOne:PocockSimon | 50 | power50 | `~1` | wald | 0.208 | 0.975 | 0.9 | ok |
| SeqOneByOne:PocockSimon | 200 | power50 | `~1` | wald | 0.226 | 0.972 | 0.938 | ok |
| SeqOneByOne:PocockSimon | 50 | power80 | `~1` | wald | 0.395 | 0.978 | 0.9 | ok |
| SeqOneByOne:PocockSimon | 200 | power80 | `~1` | wald | 0.424 | 0.964 | 0.938 | ok |
| SeqOneByOne:RandomBlockSize | 50 | power20 | `~.` | gradient | 0.166 | 0.94 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize | 200 | power20 | `~.` | gradient | 0.172 | 0.944 | 0.938 | ok |
| SeqOneByOne:RandomBlockSize | 50 | power50 | `~.` | gradient | 0.351 | 0.914 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize | 200 | power50 | `~.` | gradient | 0.372 | 0.94 | 0.938 | ok |
| SeqOneByOne:RandomBlockSize | 50 | power80 | `~.` | gradient | 0.561 | 0.892 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize | 200 | power80 | `~.` | gradient | 0.59 | 0.934 | 0.938 | ok |
| SeqOneByOne:RandomBlockSize | 50 | power20 | `~.` | lik_ratio | 0.182 | 0.926 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize | 200 | power20 | `~.` | lik_ratio | 0.177 | 0.938 | 0.938 | ok |
| SeqOneByOne:RandomBlockSize | 50 | power50 | `~.` | lik_ratio | 0.373 | 0.91 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize | 200 | power50 | `~.` | lik_ratio | 0.374 | 0.94 | 0.938 | ok |
| SeqOneByOne:RandomBlockSize | 50 | power80 | `~.` | lik_ratio | 0.569 | 0.892 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize | 200 | power80 | `~.` | lik_ratio | 0.597 | 0.928 | 0.938 | ok |
| SeqOneByOne:RandomBlockSize | 50 | power20 | `~.` | score | 0.197 | 0.9 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize | 200 | power20 | `~.` | score | 0.184 | 0.932 | 0.938 | ok |
| SeqOneByOne:RandomBlockSize | 50 | power50 | `~.` | score | 0.402 | 0.894 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize | 200 | power50 | `~.` | score | 0.388 | 0.932 | 0.938 | ok |
| SeqOneByOne:RandomBlockSize | 50 | power80 | `~.` | score | 0.571 | 0.866 | 0.795 | ok |
| SeqOneByOne:RandomBlockSize | 200 | power80 | `~.` | score | 0.604 | 0.928 | 0.938 | ok |
| SeqOneByOne:RandomBlockSize | 50 | power20 | `~.` | wald | 0.105 | 0.988 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize | 200 | power20 | `~.` | wald | 0.165 | 0.958 | 0.938 | ok |
| SeqOneByOne:RandomBlockSize | 50 | power50 | `~.` | wald | 0.283 | 0.983 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize | 200 | power50 | `~.` | wald | 0.338 | 0.954 | 0.938 | ok |
| SeqOneByOne:RandomBlockSize | 50 | power80 | `~.` | wald | 0.382 | 0.949 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize | 200 | power80 | `~.` | wald | 0.555 | 0.945 | 0.938 | ok |
| SeqOneByOne:RandomBlockSize | 50 | power20 | `~1` | gradient | 0.109 | 0.958 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize | 200 | power20 | `~1` | gradient | 0.14 | 0.94 | 0.938 | ok |
| SeqOneByOne:RandomBlockSize | 50 | power50 | `~1` | gradient | 0.249 | 0.959 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize | 200 | power50 | `~1` | gradient | 0.269 | 0.944 | 0.938 | ok |
| SeqOneByOne:RandomBlockSize | 50 | power80 | `~1` | gradient | 0.416 | 0.947 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize | 200 | power80 | `~1` | gradient | 0.427 | 0.94 | 0.938 | ok |
| SeqOneByOne:RandomBlockSize | 50 | power20 | `~1` | lik_ratio | 0.12 | 0.956 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize | 200 | power20 | `~1` | lik_ratio | 0.14 | 0.94 | 0.938 | ok |
| SeqOneByOne:RandomBlockSize | 50 | power50 | `~1` | lik_ratio | 0.274 | 0.966 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize | 200 | power50 | `~1` | lik_ratio | 0.271 | 0.944 | 0.938 | ok |
| SeqOneByOne:RandomBlockSize | 50 | power80 | `~1` | lik_ratio | 0.425 | 0.944 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize | 200 | power80 | `~1` | lik_ratio | 0.429 | 0.94 | 0.938 | ok |
| SeqOneByOne:RandomBlockSize | 50 | power20 | `~1` | score | 0.145 | 0.942 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize | 200 | power20 | `~1` | score | 0.146 | 0.938 | 0.938 | ok |
| SeqOneByOne:RandomBlockSize | 50 | power50 | `~1` | score | 0.298 | 0.952 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize | 200 | power50 | `~1` | score | 0.283 | 0.94 | 0.938 | ok |
| SeqOneByOne:RandomBlockSize | 50 | power80 | `~1` | score | 0.444 | 0.924 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize | 200 | power80 | `~1` | score | 0.441 | 0.934 | 0.938 | ok |
| SeqOneByOne:RandomBlockSize | 50 | power20 | `~1` | wald | 0.0902 | 0.975 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize | 200 | power20 | `~1` | wald | 0.132 | 0.942 | 0.938 | ok |
| SeqOneByOne:RandomBlockSize | 50 | power50 | `~1` | wald | 0.22 | 0.972 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize | 200 | power50 | `~1` | wald | 0.259 | 0.95 | 0.938 | ok |
| SeqOneByOne:RandomBlockSize | 50 | power80 | `~1` | wald | 0.358 | 0.966 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize | 200 | power80 | `~1` | wald | 0.423 | 0.944 | 0.938 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | power20 | `~.` | gradient | 0.104 | 0.922 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | power20 | `~.` | gradient | 0.132 | 0.938 | 0.938 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | power50 | `~.` | gradient | 0.208 | 0.934 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | power50 | `~.` | gradient | 0.264 | 0.932 | 0.938 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | power80 | `~.` | gradient | 0.355 | 0.928 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | power80 | `~.` | gradient | 0.446 | 0.936 | 0.938 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | power20 | `~.` | lik_ratio | 0.143 | 0.916 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | power20 | `~.` | lik_ratio | 0.139 | 0.938 | 0.938 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | power50 | `~.` | lik_ratio | 0.232 | 0.932 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | power50 | `~.` | lik_ratio | 0.269 | 0.932 | 0.938 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | power80 | `~.` | lik_ratio | 0.368 | 0.92 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | power80 | `~.` | lik_ratio | 0.459 | 0.932 | 0.938 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | power20 | `~.` | score | 0.143 | 0.896 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | power20 | `~.` | score | 0.134 | 0.938 | 0.938 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | power50 | `~.` | score | 0.249 | 0.896 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | power50 | `~.` | score | 0.274 | 0.93 | 0.938 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | power80 | `~.` | score | 0.391 | 0.89 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | power80 | `~.` | score | 0.458 | 0.93 | 0.938 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | power20 | `~.` | wald | 0.0842 | 0.942 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | power20 | `~.` | wald | 0.121 | 0.955 | 0.938 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | power50 | `~.` | wald | 0.144 | 0.952 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | power50 | `~.` | wald | 0.258 | 0.947 | 0.938 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | power80 | `~.` | wald | 0.321 | 0.947 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | power80 | `~.` | wald | 0.421 | 0.947 | 0.938 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | power20 | `~1` | gradient | 0.0573 | 0.969 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | power20 | `~1` | gradient | 0.092 | 0.94 | 0.938 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | power50 | `~1` | gradient | 0.141 | 0.964 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | power50 | `~1` | gradient | 0.194 | 0.94 | 0.938 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | power80 | `~1` | gradient | 0.252 | 0.979 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | power80 | `~1` | gradient | 0.325 | 0.936 | 0.938 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | power20 | `~1` | lik_ratio | 0.0604 | 0.969 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | power20 | `~1` | lik_ratio | 0.0922 | 0.94 | 0.938 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | power50 | `~1` | lik_ratio | 0.143 | 0.964 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | power50 | `~1` | lik_ratio | 0.196 | 0.936 | 0.938 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | power80 | `~1` | lik_ratio | 0.259 | 0.975 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | power80 | `~1` | lik_ratio | 0.329 | 0.936 | 0.938 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | power20 | `~1` | score | 0.0684 | 0.954 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | power20 | `~1` | score | 0.096 | 0.93 | 0.938 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | power50 | `~1` | score | 0.174 | 0.949 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | power50 | `~1` | score | 0.204 | 0.93 | 0.938 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | power80 | `~1` | score | 0.3 | 0.972 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | power80 | `~1` | score | 0.345 | 0.928 | 0.938 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | power20 | `~1` | wald | 0.0686 | 0.963 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | power20 | `~1` | wald | 0.0982 | 0.95 | 0.938 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | power50 | `~1` | wald | 0.141 | 0.977 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | power50 | `~1` | wald | 0.175 | 0.948 | 0.938 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | power80 | `~1` | wald | 0.272 | 0.972 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | power80 | `~1` | wald | 0.323 | 0.946 | 0.938 | ok |
| SeqOneByOne:SPBR | 50 | power20 | `~.` | gradient | 0.164 | 0.922 | 0.9 | ok |
| SeqOneByOne:SPBR | 200 | power20 | `~.` | gradient | 0.178 | 0.958 | 0.938 | ok |
| SeqOneByOne:SPBR | 50 | power50 | `~.` | gradient | 0.308 | 0.922 | 0.9 | ok |
| SeqOneByOne:SPBR | 200 | power50 | `~.` | gradient | 0.38 | 0.956 | 0.938 | ok |
| SeqOneByOne:SPBR | 50 | power80 | `~.` | gradient | 0.526 | 0.93 | 0.9 | ok |
| SeqOneByOne:SPBR | 200 | power80 | `~.` | gradient | 0.646 | 0.944 | 0.938 | ok |
| SeqOneByOne:SPBR | 50 | power20 | `~.` | lik_ratio | 0.178 | 0.92 | 0.9 | ok |
| SeqOneByOne:SPBR | 200 | power20 | `~.` | lik_ratio | 0.186 | 0.956 | 0.938 | ok |
| SeqOneByOne:SPBR | 50 | power50 | `~.` | lik_ratio | 0.343 | 0.918 | 0.9 | ok |
| SeqOneByOne:SPBR | 200 | power50 | `~.` | lik_ratio | 0.383 | 0.95 | 0.938 | ok |
| SeqOneByOne:SPBR | 50 | power80 | `~.` | lik_ratio | 0.533 | 0.912 | 0.9 | ok |
| SeqOneByOne:SPBR | 200 | power80 | `~.` | lik_ratio | 0.649 | 0.94 | 0.938 | ok |
| SeqOneByOne:SPBR | 50 | power20 | `~.` | score | 0.202 | 0.902 | 0.9 | ok |
| SeqOneByOne:SPBR | 200 | power20 | `~.` | score | 0.192 | 0.948 | 0.938 | ok |
| SeqOneByOne:SPBR | 50 | power50 | `~.` | score | 0.353 | 0.886 | 0.9 | ok |
| SeqOneByOne:SPBR | 200 | power50 | `~.` | score | 0.396 | 0.946 | 0.938 | ok |
| SeqOneByOne:SPBR | 50 | power80 | `~.` | score | 0.564 | 0.88 | 0.9 | ok |
| SeqOneByOne:SPBR | 200 | power80 | `~.` | score | 0.664 | 0.936 | 0.938 | ok |
| SeqOneByOne:SPBR | 50 | power20 | `~.` | wald | 0.0963 | 0.963 | 0.9 | ok |
| SeqOneByOne:SPBR | 200 | power20 | `~.` | wald | 0.158 | 0.955 | 0.938 | ok |
| SeqOneByOne:SPBR | 50 | power50 | `~.` | wald | 0.161 | 0.969 | 0.9 | ok |
| SeqOneByOne:SPBR | 200 | power50 | `~.` | wald | 0.349 | 0.957 | 0.938 | ok |
| SeqOneByOne:SPBR | 50 | power80 | `~.` | wald | 0.359 | 0.938 | 0.9 | ok |
| SeqOneByOne:SPBR | 200 | power80 | `~.` | wald | 0.61 | 0.943 | 0.938 | ok |
| SeqOneByOne:SPBR | 50 | power20 | `~1` | gradient | 0.0911 | 0.942 | 0.9 | ok |
| SeqOneByOne:SPBR | 200 | power20 | `~1` | gradient | 0.104 | 0.97 | 0.938 | ok |
| SeqOneByOne:SPBR | 50 | power50 | `~1` | gradient | 0.203 | 0.938 | 0.9 | ok |
| SeqOneByOne:SPBR | 200 | power50 | `~1` | gradient | 0.254 | 0.966 | 0.938 | ok |
| SeqOneByOne:SPBR | 50 | power80 | `~1` | gradient | 0.385 | 0.945 | 0.9 | ok |
| SeqOneByOne:SPBR | 200 | power80 | `~1` | gradient | 0.462 | 0.97 | 0.938 | ok |
| SeqOneByOne:SPBR | 50 | power20 | `~1` | lik_ratio | 0.102 | 0.938 | 0.9 | ok |
| SeqOneByOne:SPBR | 200 | power20 | `~1` | lik_ratio | 0.106 | 0.97 | 0.938 | ok |
| SeqOneByOne:SPBR | 50 | power50 | `~1` | lik_ratio | 0.213 | 0.932 | 0.9 | ok |
| SeqOneByOne:SPBR | 200 | power50 | `~1` | lik_ratio | 0.255 | 0.968 | 0.938 | ok |
| SeqOneByOne:SPBR | 50 | power80 | `~1` | lik_ratio | 0.398 | 0.94 | 0.9 | ok |
| SeqOneByOne:SPBR | 200 | power80 | `~1` | lik_ratio | 0.465 | 0.966 | 0.938 | ok |
| SeqOneByOne:SPBR | 50 | power20 | `~1` | score | 0.138 | 0.913 | 0.9 | ok |
| SeqOneByOne:SPBR | 200 | power20 | `~1` | score | 0.116 | 0.966 | 0.938 | ok |
| SeqOneByOne:SPBR | 50 | power50 | `~1` | score | 0.251 | 0.905 | 0.9 | ok |
| SeqOneByOne:SPBR | 200 | power50 | `~1` | score | 0.27 | 0.962 | 0.938 | ok |
| SeqOneByOne:SPBR | 50 | power80 | `~1` | score | 0.439 | 0.911 | 0.9 | ok |
| SeqOneByOne:SPBR | 200 | power80 | `~1` | score | 0.478 | 0.96 | 0.938 | ok |
| SeqOneByOne:SPBR | 50 | power20 | `~1` | wald | 0.0891 | 0.965 | 0.9 | ok |
| SeqOneByOne:SPBR | 200 | power20 | `~1` | wald | 0.102 | 0.972 | 0.938 | ok |
| SeqOneByOne:SPBR | 50 | power50 | `~1` | wald | 0.191 | 0.953 | 0.9 | ok |
| SeqOneByOne:SPBR | 200 | power50 | `~1` | wald | 0.244 | 0.97 | 0.938 | ok |
| SeqOneByOne:SPBR | 50 | power80 | `~1` | wald | 0.354 | 0.953 | 0.9 | ok |
| SeqOneByOne:SPBR | 200 | power80 | `~1` | wald | 0.456 | 0.97 | 0.938 | ok |
| SeqOneByOne:SPBR@0.2 | 50 | power20 | `~.` | gradient | 0.098 | 0.926 | 0.9 | ok |
| SeqOneByOne:SPBR@0.2 | 200 | power20 | `~.` | gradient | 0.132 | 0.944 | 0.938 | ok |
| SeqOneByOne:SPBR@0.2 | 50 | power50 | `~.` | gradient | 0.237 | 0.924 | 0.9 | ok |
| SeqOneByOne:SPBR@0.2 | 200 | power50 | `~.` | gradient | 0.244 | 0.94 | 0.938 | ok |
| SeqOneByOne:SPBR@0.2 | 50 | power80 | `~.` | gradient | 0.367 | 0.92 | 0.9 | ok |
| SeqOneByOne:SPBR@0.2 | 200 | power80 | `~.` | gradient | 0.434 | 0.928 | 0.938 | ok |
| SeqOneByOne:SPBR@0.2 | 50 | power20 | `~.` | lik_ratio | 0.151 | 0.918 | 0.9 | ok |
| SeqOneByOne:SPBR@0.2 | 200 | power20 | `~.` | lik_ratio | 0.131 | 0.944 | 0.938 | ok |
| SeqOneByOne:SPBR@0.2 | 50 | power50 | `~.` | lik_ratio | 0.27 | 0.916 | 0.9 | ok |
| SeqOneByOne:SPBR@0.2 | 200 | power50 | `~.` | lik_ratio | 0.245 | 0.938 | 0.938 | ok |
| SeqOneByOne:SPBR@0.2 | 50 | power80 | `~.` | lik_ratio | 0.381 | 0.916 | 0.9 | ok |
| SeqOneByOne:SPBR@0.2 | 200 | power80 | `~.` | lik_ratio | 0.436 | 0.93 | 0.938 | ok |
| SeqOneByOne:SPBR@0.2 | 50 | power20 | `~.` | score | 0.126 | 0.9 | 0.9 | ok |
| SeqOneByOne:SPBR@0.2 | 200 | power20 | `~.` | score | 0.136 | 0.938 | 0.938 | ok |
| SeqOneByOne:SPBR@0.2 | 50 | power50 | `~.` | score | 0.26 | 0.894 | 0.9 | ok |
| SeqOneByOne:SPBR@0.2 | 200 | power50 | `~.` | score | 0.248 | 0.942 | 0.938 | ok |
| SeqOneByOne:SPBR@0.2 | 50 | power80 | `~.` | score | 0.4 | 0.892 | 0.9 | ok |
| SeqOneByOne:SPBR@0.2 | 200 | power80 | `~.` | score | 0.453 | 0.92 | 0.938 | ok |
| SeqOneByOne:SPBR@0.2 | 50 | power20 | `~.` | wald | 0.0604 | 0.973 | 0.9 | ok |
| SeqOneByOne:SPBR@0.2 | 200 | power20 | `~.` | wald | 0.123 | 0.95 | 0.938 | ok |
| SeqOneByOne:SPBR@0.2 | 50 | power50 | `~.` | wald | 0.198 | 0.971 | 0.9 | ok |
| SeqOneByOne:SPBR@0.2 | 200 | power50 | `~.` | wald | 0.217 | 0.948 | 0.938 | ok |
| SeqOneByOne:SPBR@0.2 | 50 | power80 | `~.` | wald | 0.274 | 0.944 | 0.9 | ok |
| SeqOneByOne:SPBR@0.2 | 200 | power80 | `~.` | wald | 0.412 | 0.944 | 0.938 | ok |
| SeqOneByOne:SPBR@0.2 | 50 | power20 | `~1` | gradient | 0.0935 | 0.942 | 0.9 | ok |
| SeqOneByOne:SPBR@0.2 | 200 | power20 | `~1` | gradient | 0.082 | 0.958 | 0.938 | ok |
| SeqOneByOne:SPBR@0.2 | 50 | power50 | `~1` | gradient | 0.159 | 0.939 | 0.9 | ok |
| SeqOneByOne:SPBR@0.2 | 200 | power50 | `~1` | gradient | 0.172 | 0.956 | 0.938 | ok |
| SeqOneByOne:SPBR@0.2 | 50 | power80 | `~1` | gradient | 0.286 | 0.941 | 0.9 | ok |
| SeqOneByOne:SPBR@0.2 | 200 | power80 | `~1` | gradient | 0.288 | 0.958 | 0.938 | ok |
| SeqOneByOne:SPBR@0.2 | 50 | power20 | `~1` | lik_ratio | 0.109 | 0.938 | 0.9 | ok |
| SeqOneByOne:SPBR@0.2 | 200 | power20 | `~1` | lik_ratio | 0.08 | 0.956 | 0.938 | ok |
| SeqOneByOne:SPBR@0.2 | 50 | power50 | `~1` | lik_ratio | 0.152 | 0.941 | 0.9 | ok |
| SeqOneByOne:SPBR@0.2 | 200 | power50 | `~1` | lik_ratio | 0.174 | 0.954 | 0.938 | ok |
| SeqOneByOne:SPBR@0.2 | 50 | power80 | `~1` | lik_ratio | 0.298 | 0.934 | 0.9 | ok |
| SeqOneByOne:SPBR@0.2 | 200 | power80 | `~1` | lik_ratio | 0.288 | 0.956 | 0.938 | ok |
| SeqOneByOne:SPBR@0.2 | 50 | power20 | `~1` | score | 0.121 | 0.92 | 0.9 | ok |
| SeqOneByOne:SPBR@0.2 | 200 | power20 | `~1` | score | 0.086 | 0.954 | 0.938 | ok |
| SeqOneByOne:SPBR@0.2 | 50 | power50 | `~1` | score | 0.2 | 0.912 | 0.9 | ok |
| SeqOneByOne:SPBR@0.2 | 200 | power50 | `~1` | score | 0.184 | 0.954 | 0.938 | ok |
| SeqOneByOne:SPBR@0.2 | 50 | power80 | `~1` | score | 0.322 | 0.915 | 0.9 | ok |
| SeqOneByOne:SPBR@0.2 | 200 | power80 | `~1` | score | 0.302 | 0.948 | 0.938 | ok |
| SeqOneByOne:SPBR@0.2 | 50 | power20 | `~1` | wald | 0.0907 | 0.934 | 0.9 | ok |
| SeqOneByOne:SPBR@0.2 | 200 | power20 | `~1` | wald | 0.084 | 0.954 | 0.938 | ok |
| SeqOneByOne:SPBR@0.2 | 50 | power50 | `~1` | wald | 0.184 | 0.944 | 0.9 | ok |
| SeqOneByOne:SPBR@0.2 | 200 | power50 | `~1` | wald | 0.162 | 0.956 | 0.938 | ok |
| SeqOneByOne:SPBR@0.2 | 50 | power80 | `~1` | wald | 0.293 | 0.942 | 0.9 | ok |
| SeqOneByOne:SPBR@0.2 | 200 | power80 | `~1` | wald | 0.282 | 0.952 | 0.938 | ok |
| SeqOneByOne:Urn | 50 | power20 | `~.` | gradient | 0.182 | 0.934 | 0.9 | ok |
| SeqOneByOne:Urn | 200 | power20 | `~.` | gradient | 0.144 | 0.952 | 0.938 | ok |
| SeqOneByOne:Urn | 50 | power50 | `~.` | gradient | 0.348 | 0.926 | 0.9 | ok |
| SeqOneByOne:Urn | 200 | power50 | `~.` | gradient | 0.372 | 0.952 | 0.938 | ok |
| SeqOneByOne:Urn | 50 | power80 | `~.` | gradient | 0.542 | 0.92 | 0.9 | ok |
| SeqOneByOne:Urn | 200 | power80 | `~.` | gradient | 0.596 | 0.948 | 0.938 | ok |
| SeqOneByOne:Urn | 50 | power20 | `~.` | lik_ratio | 0.223 | 0.932 | 0.9 | ok |
| SeqOneByOne:Urn | 200 | power20 | `~.` | lik_ratio | 0.147 | 0.952 | 0.938 | ok |
| SeqOneByOne:Urn | 50 | power50 | `~.` | lik_ratio | 0.356 | 0.918 | 0.9 | ok |
| SeqOneByOne:Urn | 200 | power50 | `~.` | lik_ratio | 0.387 | 0.952 | 0.938 | ok |
| SeqOneByOne:Urn | 50 | power80 | `~.` | lik_ratio | 0.551 | 0.92 | 0.9 | ok |
| SeqOneByOne:Urn | 200 | power80 | `~.` | lik_ratio | 0.603 | 0.94 | 0.938 | ok |
| SeqOneByOne:Urn | 50 | power20 | `~.` | score | 0.226 | 0.916 | 0.9 | ok |
| SeqOneByOne:Urn | 200 | power20 | `~.` | score | 0.154 | 0.942 | 0.938 | ok |
| SeqOneByOne:Urn | 50 | power50 | `~.` | score | 0.375 | 0.896 | 0.9 | ok |
| SeqOneByOne:Urn | 200 | power50 | `~.` | score | 0.408 | 0.946 | 0.938 | ok |
| SeqOneByOne:Urn | 50 | power80 | `~.` | score | 0.574 | 0.886 | 0.9 | ok |
| SeqOneByOne:Urn | 200 | power80 | `~.` | score | 0.618 | 0.936 | 0.938 | ok |
| SeqOneByOne:Urn | 50 | power20 | `~.` | wald | 0.0955 | 0.961 | 0.9 | ok |
| SeqOneByOne:Urn | 200 | power20 | `~.` | wald | 0.13 | 0.957 | 0.938 | ok |
| SeqOneByOne:Urn | 50 | power50 | `~.` | wald | 0.275 | 0.953 | 0.9 | ok |
| SeqOneByOne:Urn | 200 | power50 | `~.` | wald | 0.357 | 0.962 | 0.938 | ok |
| SeqOneByOne:Urn | 50 | power80 | `~.` | wald | 0.361 | 0.958 | 0.9 | ok |
| SeqOneByOne:Urn | 200 | power80 | `~.` | wald | 0.595 | 0.956 | 0.938 | ok |
| SeqOneByOne:Urn | 50 | power20 | `~1` | gradient | 0.113 | 0.945 | 0.9 | ok |
| SeqOneByOne:Urn | 200 | power20 | `~1` | gradient | 0.112 | 0.956 | 0.938 | ok |
| SeqOneByOne:Urn | 50 | power50 | `~1` | gradient | 0.199 | 0.945 | 0.9 | ok |
| SeqOneByOne:Urn | 200 | power50 | `~1` | gradient | 0.236 | 0.958 | 0.938 | ok |
| SeqOneByOne:Urn | 50 | power80 | `~1` | gradient | 0.381 | 0.935 | 0.9 | ok |
| SeqOneByOne:Urn | 200 | power80 | `~1` | gradient | 0.421 | 0.954 | 0.938 | ok |
| SeqOneByOne:Urn | 50 | power20 | `~1` | lik_ratio | 0.126 | 0.936 | 0.9 | ok |
| SeqOneByOne:Urn | 200 | power20 | `~1` | lik_ratio | 0.112 | 0.956 | 0.938 | ok |
| SeqOneByOne:Urn | 50 | power50 | `~1` | lik_ratio | 0.21 | 0.926 | 0.9 | ok |
| SeqOneByOne:Urn | 200 | power50 | `~1` | lik_ratio | 0.242 | 0.956 | 0.938 | ok |
| SeqOneByOne:Urn | 50 | power80 | `~1` | lik_ratio | 0.391 | 0.924 | 0.9 | ok |
| SeqOneByOne:Urn | 200 | power80 | `~1` | lik_ratio | 0.441 | 0.954 | 0.938 | ok |
| SeqOneByOne:Urn | 50 | power20 | `~1` | score | 0.142 | 0.907 | 0.9 | ok |
| SeqOneByOne:Urn | 200 | power20 | `~1` | score | 0.126 | 0.95 | 0.938 | ok |
| SeqOneByOne:Urn | 50 | power50 | `~1` | score | 0.276 | 0.91 | 0.9 | ok |
| SeqOneByOne:Urn | 200 | power50 | `~1` | score | 0.251 | 0.952 | 0.938 | ok |
| SeqOneByOne:Urn | 50 | power80 | `~1` | score | 0.432 | 0.909 | 0.9 | ok |
| SeqOneByOne:Urn | 200 | power80 | `~1` | score | 0.451 | 0.95 | 0.938 | ok |
| SeqOneByOne:Urn | 50 | power20 | `~1` | wald | 0.102 | 0.955 | 0.9 | ok |
| SeqOneByOne:Urn | 200 | power20 | `~1` | wald | 0.104 | 0.958 | 0.938 | ok |
| SeqOneByOne:Urn | 50 | power50 | `~1` | wald | 0.173 | 0.941 | 0.9 | ok |
| SeqOneByOne:Urn | 200 | power50 | `~1` | wald | 0.234 | 0.958 | 0.938 | ok |
| SeqOneByOne:Urn | 50 | power80 | `~1` | wald | 0.356 | 0.938 | 0.9 | ok |
| SeqOneByOne:Urn | 200 | power80 | `~1` | wald | 0.411 | 0.956 | 0.938 | ok |

Fit warnings: 592 cell(s) where a model-changing warning occurs in more than the summary's share of rows (see [Fit warnings](warnings.md)).

| design | n | effect | formula | procedure | model-changing (rows / replicates) |
|---|---|---|---|---|---|
| Fixed:Bernoulli | 50 | null | `~.` | gradient | covariate_dropped (281/1000) |
| Fixed:Bernoulli | 200 | null | `~.` | gradient | covariate_dropped (54/1000) |
| Fixed:Bernoulli | 50 | power20 | `~.` | gradient | covariate_dropped (145/500) |
| Fixed:Bernoulli | 50 | power50 | `~.` | gradient | covariate_dropped (147/500) |
| Fixed:Bernoulli | 50 | power80 | `~.` | gradient | covariate_dropped (157/500) |
| Fixed:Bernoulli | 50 | null | `~.` | lik_ratio | covariate_dropped (281/1000) |
| Fixed:Bernoulli | 200 | null | `~.` | lik_ratio | covariate_dropped (54/1000) |
| Fixed:Bernoulli | 50 | power20 | `~.` | lik_ratio | covariate_dropped (145/500) |
| Fixed:Bernoulli | 50 | power50 | `~.` | lik_ratio | covariate_dropped (147/500) |
| Fixed:Bernoulli | 50 | power80 | `~.` | lik_ratio | covariate_dropped (157/500) |
| Fixed:Bernoulli | 50 | null | `~.` | score | covariate_dropped (281/1000) |
| Fixed:Bernoulli | 200 | null | `~.` | score | covariate_dropped (54/1000) |
| Fixed:Bernoulli | 50 | power20 | `~.` | score | covariate_dropped (145/500) |
| Fixed:Bernoulli | 50 | power50 | `~.` | score | covariate_dropped (147/500) |
| Fixed:Bernoulli | 50 | power80 | `~.` | score | covariate_dropped (157/500) |
| Fixed:Bernoulli | 50 | null | `~.` | wald | covariate_dropped (281/1000) |
| Fixed:Bernoulli | 200 | null | `~.` | wald | covariate_dropped (54/1000) |
| Fixed:Bernoulli | 50 | power20 | `~.` | wald | covariate_dropped (145/500) |
| Fixed:Bernoulli | 50 | power50 | `~.` | wald | covariate_dropped (147/500) |
| Fixed:Bernoulli | 50 | power80 | `~.` | wald | covariate_dropped (157/500) |
| Fixed:Bernoulli@0.2 | 50 | null | `~.` | gradient | covariate_dropped (310/1000) |
| Fixed:Bernoulli@0.2 | 200 | null | `~.` | gradient | covariate_dropped (56/1000) |
| Fixed:Bernoulli@0.2 | 50 | power20 | `~.` | gradient | covariate_dropped (156/500) |
| Fixed:Bernoulli@0.2 | 50 | power50 | `~.` | gradient | covariate_dropped (145/500) |
| Fixed:Bernoulli@0.2 | 50 | power80 | `~.` | gradient | covariate_dropped (159/500) |
| Fixed:Bernoulli@0.2 | 50 | null | `~.` | lik_ratio | covariate_dropped (310/1000) |
| Fixed:Bernoulli@0.2 | 200 | null | `~.` | lik_ratio | covariate_dropped (56/1000) |
| Fixed:Bernoulli@0.2 | 50 | power20 | `~.` | lik_ratio | covariate_dropped (156/500) |
| Fixed:Bernoulli@0.2 | 50 | power50 | `~.` | lik_ratio | covariate_dropped (145/500) |
| Fixed:Bernoulli@0.2 | 50 | power80 | `~.` | lik_ratio | covariate_dropped (159/500) |
| Fixed:Bernoulli@0.2 | 50 | null | `~.` | score | covariate_dropped (310/1000) |
| Fixed:Bernoulli@0.2 | 200 | null | `~.` | score | covariate_dropped (56/1000) |
| Fixed:Bernoulli@0.2 | 50 | power20 | `~.` | score | covariate_dropped (156/500) |
| Fixed:Bernoulli@0.2 | 50 | power50 | `~.` | score | covariate_dropped (145/500) |
| Fixed:Bernoulli@0.2 | 50 | power80 | `~.` | score | covariate_dropped (159/500) |
| Fixed:Bernoulli@0.2 | 50 | null | `~.` | wald | covariate_dropped (310/1000) |
| Fixed:Bernoulli@0.2 | 200 | null | `~.` | wald | covariate_dropped (56/1000) |
| Fixed:Bernoulli@0.2 | 50 | power20 | `~.` | wald | covariate_dropped (156/500) |
| Fixed:Bernoulli@0.2 | 50 | power50 | `~.` | wald | covariate_dropped (145/500) |
| Fixed:Bernoulli@0.2 | 50 | power80 | `~.` | wald | covariate_dropped (159/500) |
| Fixed:BinaryMatch | 50 | null | `~.` | gradient | covariate_dropped (308/1000) |
| Fixed:BinaryMatch | 50 | power20 | `~.` | gradient | covariate_dropped (160/500) |
| Fixed:BinaryMatch | 50 | power50 | `~.` | gradient | covariate_dropped (141/500) |
| Fixed:BinaryMatch | 50 | power80 | `~.` | gradient | covariate_dropped (153/500) |
| Fixed:BinaryMatch | 50 | null | `~.` | lik_ratio | covariate_dropped (308/1000) |
| Fixed:BinaryMatch | 50 | power20 | `~.` | lik_ratio | covariate_dropped (160/500) |
| Fixed:BinaryMatch | 50 | power50 | `~.` | lik_ratio | covariate_dropped (141/500) |
| Fixed:BinaryMatch | 50 | power80 | `~.` | lik_ratio | covariate_dropped (153/500) |
| Fixed:BinaryMatch | 50 | null | `~.` | score | covariate_dropped (308/1000) |
| Fixed:BinaryMatch | 50 | power20 | `~.` | score | covariate_dropped (160/500) |
| Fixed:BinaryMatch | 50 | power50 | `~.` | score | covariate_dropped (141/500) |
| Fixed:BinaryMatch | 50 | power80 | `~.` | score | covariate_dropped (153/500) |
| Fixed:BinaryMatch | 50 | null | `~.` | wald | covariate_dropped (308/1000) |
| Fixed:BinaryMatch | 50 | power20 | `~.` | wald | covariate_dropped (160/500) |
| Fixed:BinaryMatch | 50 | power50 | `~.` | wald | covariate_dropped (141/500) |
| Fixed:BinaryMatch | 50 | power80 | `~.` | wald | covariate_dropped (153/500) |
| Fixed:Blocking | 50 | null | `~.` | gradient | covariate_dropped (316/1000) |
| Fixed:Blocking | 200 | null | `~.` | gradient | covariate_dropped (51/1000) |
| Fixed:Blocking | 50 | power20 | `~.` | gradient | covariate_dropped (169/500) |
| Fixed:Blocking | 50 | power50 | `~.` | gradient | covariate_dropped (151/500) |
| Fixed:Blocking | 200 | power50 | `~.` | gradient | covariate_dropped (27/500) |
| Fixed:Blocking | 50 | power80 | `~.` | gradient | covariate_dropped (145/500) |
| Fixed:Blocking | 50 | null | `~.` | lik_ratio | covariate_dropped (316/1000) |
| Fixed:Blocking | 200 | null | `~.` | lik_ratio | covariate_dropped (51/1000) |
| Fixed:Blocking | 50 | power20 | `~.` | lik_ratio | covariate_dropped (169/500) |
| Fixed:Blocking | 50 | power50 | `~.` | lik_ratio | covariate_dropped (151/500) |
| Fixed:Blocking | 200 | power50 | `~.` | lik_ratio | covariate_dropped (27/500) |
| Fixed:Blocking | 50 | power80 | `~.` | lik_ratio | covariate_dropped (145/500) |
| Fixed:Blocking | 50 | null | `~.` | score | covariate_dropped (316/1000) |
| Fixed:Blocking | 200 | null | `~.` | score | covariate_dropped (51/1000) |
| Fixed:Blocking | 50 | power20 | `~.` | score | covariate_dropped (169/500) |
| Fixed:Blocking | 50 | power50 | `~.` | score | covariate_dropped (151/500) |
| Fixed:Blocking | 200 | power50 | `~.` | score | covariate_dropped (27/500) |
| Fixed:Blocking | 50 | power80 | `~.` | score | covariate_dropped (145/500) |
| Fixed:Blocking | 50 | null | `~.` | wald | covariate_dropped (316/1000) |
| Fixed:Blocking | 200 | null | `~.` | wald | covariate_dropped (51/1000) |
| Fixed:Blocking | 50 | power20 | `~.` | wald | covariate_dropped (169/500) |
| Fixed:Blocking | 50 | power50 | `~.` | wald | covariate_dropped (151/500) |
| Fixed:Blocking | 200 | power50 | `~.` | wald | covariate_dropped (27/500) |
| Fixed:Blocking | 50 | power80 | `~.` | wald | covariate_dropped (145/500) |
| Fixed:Blocking@0.2 | 50 | null | `~.` | gradient | covariate_dropped (295/1000) |
| Fixed:Blocking@0.2 | 200 | null | `~.` | gradient | covariate_dropped (55/1000) |
| Fixed:Blocking@0.2 | 50 | power20 | `~.` | gradient | covariate_dropped (156/500) |
| Fixed:Blocking@0.2 | 50 | power50 | `~.` | gradient | covariate_dropped (150/500) |
| Fixed:Blocking@0.2 | 50 | power80 | `~.` | gradient | covariate_dropped (141/500) |
| Fixed:Blocking@0.2 | 50 | null | `~.` | lik_ratio | covariate_dropped (295/1000) |
| Fixed:Blocking@0.2 | 200 | null | `~.` | lik_ratio | covariate_dropped (55/1000) |
| Fixed:Blocking@0.2 | 50 | power20 | `~.` | lik_ratio | covariate_dropped (156/500) |
| Fixed:Blocking@0.2 | 50 | power50 | `~.` | lik_ratio | covariate_dropped (150/500) |
| Fixed:Blocking@0.2 | 50 | power80 | `~.` | lik_ratio | covariate_dropped (141/500) |
| Fixed:Blocking@0.2 | 50 | null | `~.` | score | covariate_dropped (295/1000) |
| Fixed:Blocking@0.2 | 200 | null | `~.` | score | covariate_dropped (55/1000) |
| Fixed:Blocking@0.2 | 50 | power20 | `~.` | score | covariate_dropped (156/500) |
| Fixed:Blocking@0.2 | 50 | power50 | `~.` | score | covariate_dropped (150/500) |
| Fixed:Blocking@0.2 | 50 | power80 | `~.` | score | covariate_dropped (141/500) |
| Fixed:Blocking@0.2 | 50 | null | `~.` | wald | covariate_dropped (295/1000) |
| Fixed:Blocking@0.2 | 200 | null | `~.` | wald | covariate_dropped (55/1000) |
| Fixed:Blocking@0.2 | 50 | power20 | `~.` | wald | covariate_dropped (156/500) |
| Fixed:Blocking@0.2 | 50 | power50 | `~.` | wald | covariate_dropped (150/500) |
| Fixed:Blocking@0.2 | 50 | power80 | `~.` | wald | covariate_dropped (141/500) |
| Fixed:Greedy | 50 | null | `~.` | gradient | covariate_dropped (271/1000) |
| Fixed:Greedy | 50 | power20 | `~.` | gradient | covariate_dropped (142/500) |
| Fixed:Greedy | 50 | power50 | `~.` | gradient | covariate_dropped (145/500) |
| Fixed:Greedy | 50 | power80 | `~.` | gradient | covariate_dropped (123/500) |
| Fixed:Greedy | 50 | null | `~.` | lik_ratio | covariate_dropped (271/1000) |
| Fixed:Greedy | 50 | power20 | `~.` | lik_ratio | covariate_dropped (142/500) |
| Fixed:Greedy | 50 | power50 | `~.` | lik_ratio | covariate_dropped (145/500) |
| Fixed:Greedy | 50 | power80 | `~.` | lik_ratio | covariate_dropped (123/500) |
| Fixed:Greedy | 50 | null | `~.` | score | covariate_dropped (271/1000) |
| Fixed:Greedy | 50 | power20 | `~.` | score | covariate_dropped (142/500) |
| Fixed:Greedy | 50 | power50 | `~.` | score | covariate_dropped (145/500) |
| Fixed:Greedy | 50 | power80 | `~.` | score | covariate_dropped (123/500) |
| Fixed:Greedy | 50 | null | `~.` | wald | covariate_dropped (271/1000) |
| Fixed:Greedy | 50 | power20 | `~.` | wald | covariate_dropped (142/500) |
| Fixed:Greedy | 50 | power50 | `~.` | wald | covariate_dropped (145/500) |
| Fixed:Greedy | 50 | power80 | `~.` | wald | covariate_dropped (123/500) |
| Fixed:Greedy@0.2 | 50 | null | `~.` | gradient | covariate_dropped (302/1000) |
| Fixed:Greedy@0.2 | 50 | power20 | `~.` | gradient | covariate_dropped (154/500) |
| Fixed:Greedy@0.2 | 50 | power50 | `~.` | gradient | covariate_dropped (152/500) |
| Fixed:Greedy@0.2 | 50 | power80 | `~.` | gradient | covariate_dropped (136/500) |
| Fixed:Greedy@0.2 | 50 | null | `~.` | lik_ratio | covariate_dropped (302/1000) |
| Fixed:Greedy@0.2 | 50 | power20 | `~.` | lik_ratio | covariate_dropped (154/500) |
| Fixed:Greedy@0.2 | 50 | power50 | `~.` | lik_ratio | covariate_dropped (152/500) |
| Fixed:Greedy@0.2 | 50 | power80 | `~.` | lik_ratio | covariate_dropped (136/500) |
| Fixed:Greedy@0.2 | 50 | null | `~.` | score | covariate_dropped (302/1000) |
| Fixed:Greedy@0.2 | 50 | power20 | `~.` | score | covariate_dropped (154/500) |
| Fixed:Greedy@0.2 | 50 | power50 | `~.` | score | covariate_dropped (152/500) |
| Fixed:Greedy@0.2 | 50 | power80 | `~.` | score | covariate_dropped (136/500) |
| Fixed:Greedy@0.2 | 50 | null | `~.` | wald | covariate_dropped (302/1000) |
| Fixed:Greedy@0.2 | 50 | power20 | `~.` | wald | covariate_dropped (154/500) |
| Fixed:Greedy@0.2 | 50 | power50 | `~.` | wald | covariate_dropped (152/500) |
| Fixed:Greedy@0.2 | 50 | power80 | `~.` | wald | covariate_dropped (136/500) |
| Fixed:GreedyDOptimal | 50 | null | `~.` | gradient | covariate_dropped (271/1000) |
| Fixed:GreedyDOptimal | 50 | power20 | `~.` | gradient | covariate_dropped (142/500) |
| Fixed:GreedyDOptimal | 50 | power50 | `~.` | gradient | covariate_dropped (145/500) |
| Fixed:GreedyDOptimal | 50 | power80 | `~.` | gradient | covariate_dropped (123/500) |
| Fixed:GreedyDOptimal | 50 | null | `~.` | lik_ratio | covariate_dropped (271/1000) |
| Fixed:GreedyDOptimal | 50 | power20 | `~.` | lik_ratio | covariate_dropped (142/500) |
| Fixed:GreedyDOptimal | 50 | power50 | `~.` | lik_ratio | covariate_dropped (145/500) |
| Fixed:GreedyDOptimal | 50 | power80 | `~.` | lik_ratio | covariate_dropped (123/500) |
| Fixed:GreedyDOptimal | 50 | null | `~.` | score | covariate_dropped (271/1000) |
| Fixed:GreedyDOptimal | 50 | power20 | `~.` | score | covariate_dropped (142/500) |
| Fixed:GreedyDOptimal | 50 | power50 | `~.` | score | covariate_dropped (145/500) |
| Fixed:GreedyDOptimal | 50 | power80 | `~.` | score | covariate_dropped (123/500) |
| Fixed:GreedyDOptimal | 50 | null | `~.` | wald | covariate_dropped (271/1000) |
| Fixed:GreedyDOptimal | 50 | power20 | `~.` | wald | covariate_dropped (142/500) |
| Fixed:GreedyDOptimal | 50 | power50 | `~.` | wald | covariate_dropped (145/500) |
| Fixed:GreedyDOptimal | 50 | power80 | `~.` | wald | covariate_dropped (123/500) |
| Fixed:GreedyDOptimal@0.2 | 50 | null | `~.` | gradient | covariate_dropped (302/1000) |
| Fixed:GreedyDOptimal@0.2 | 50 | power20 | `~.` | gradient | covariate_dropped (154/500) |
| Fixed:GreedyDOptimal@0.2 | 50 | power50 | `~.` | gradient | covariate_dropped (152/500) |
| Fixed:GreedyDOptimal@0.2 | 50 | power80 | `~.` | gradient | covariate_dropped (136/500) |
| Fixed:GreedyDOptimal@0.2 | 50 | null | `~.` | lik_ratio | covariate_dropped (302/1000) |
| Fixed:GreedyDOptimal@0.2 | 50 | power20 | `~.` | lik_ratio | covariate_dropped (154/500) |
| Fixed:GreedyDOptimal@0.2 | 50 | power50 | `~.` | lik_ratio | covariate_dropped (152/500) |
| Fixed:GreedyDOptimal@0.2 | 50 | power80 | `~.` | lik_ratio | covariate_dropped (136/500) |
| Fixed:GreedyDOptimal@0.2 | 50 | null | `~.` | score | covariate_dropped (302/1000) |
| Fixed:GreedyDOptimal@0.2 | 50 | power20 | `~.` | score | covariate_dropped (154/500) |
| Fixed:GreedyDOptimal@0.2 | 50 | power50 | `~.` | score | covariate_dropped (152/500) |
| Fixed:GreedyDOptimal@0.2 | 50 | power80 | `~.` | score | covariate_dropped (136/500) |
| Fixed:GreedyDOptimal@0.2 | 50 | null | `~.` | wald | covariate_dropped (302/1000) |
| Fixed:GreedyDOptimal@0.2 | 50 | power20 | `~.` | wald | covariate_dropped (154/500) |
| Fixed:GreedyDOptimal@0.2 | 50 | power50 | `~.` | wald | covariate_dropped (152/500) |
| Fixed:GreedyDOptimal@0.2 | 50 | power80 | `~.` | wald | covariate_dropped (136/500) |
| Fixed:iBCRD | 50 | null | `~.` | gradient | covariate_dropped (298/1000) |
| Fixed:iBCRD | 50 | power20 | `~.` | gradient | covariate_dropped (153/500) |
| Fixed:iBCRD | 50 | power50 | `~.` | gradient | covariate_dropped (146/500) |
| Fixed:iBCRD | 50 | power80 | `~.` | gradient | covariate_dropped (136/500) |
| Fixed:iBCRD | 50 | null | `~.` | lik_ratio | covariate_dropped (298/1000) |
| Fixed:iBCRD | 50 | power20 | `~.` | lik_ratio | covariate_dropped (153/500) |
| Fixed:iBCRD | 50 | power50 | `~.` | lik_ratio | covariate_dropped (146/500) |
| Fixed:iBCRD | 50 | power80 | `~.` | lik_ratio | covariate_dropped (136/500) |
| Fixed:iBCRD | 50 | null | `~.` | score | covariate_dropped (298/1000) |
| Fixed:iBCRD | 50 | power20 | `~.` | score | covariate_dropped (153/500) |
| Fixed:iBCRD | 50 | power50 | `~.` | score | covariate_dropped (146/500) |
| Fixed:iBCRD | 50 | power80 | `~.` | score | covariate_dropped (136/500) |
| Fixed:iBCRD | 50 | null | `~.` | wald | covariate_dropped (298/1000) |
| Fixed:iBCRD | 50 | power20 | `~.` | wald | covariate_dropped (153/500) |
| Fixed:iBCRD | 50 | power50 | `~.` | wald | covariate_dropped (146/500) |
| Fixed:iBCRD | 50 | power80 | `~.` | wald | covariate_dropped (136/500) |
| Fixed:iBCRD@0.2 | 50 | null | `~.` | gradient | covariate_dropped (306/1000) |
| Fixed:iBCRD@0.2 | 50 | power20 | `~.` | gradient | covariate_dropped (162/500) |
| Fixed:iBCRD@0.2 | 200 | power20 | `~.` | gradient | covariate_dropped (27/500) |
| Fixed:iBCRD@0.2 | 50 | power50 | `~.` | gradient | covariate_dropped (144/500) |
| Fixed:iBCRD@0.2 | 50 | power80 | `~.` | gradient | covariate_dropped (152/500) |
| Fixed:iBCRD@0.2 | 50 | null | `~.` | lik_ratio | covariate_dropped (306/1000) |
| Fixed:iBCRD@0.2 | 50 | power20 | `~.` | lik_ratio | covariate_dropped (162/500) |
| Fixed:iBCRD@0.2 | 200 | power20 | `~.` | lik_ratio | covariate_dropped (27/500) |
| Fixed:iBCRD@0.2 | 50 | power50 | `~.` | lik_ratio | covariate_dropped (144/500) |
| Fixed:iBCRD@0.2 | 50 | power80 | `~.` | lik_ratio | covariate_dropped (152/500) |
| Fixed:iBCRD@0.2 | 50 | null | `~.` | score | covariate_dropped (306/1000) |
| Fixed:iBCRD@0.2 | 50 | power20 | `~.` | score | covariate_dropped (162/500) |
| Fixed:iBCRD@0.2 | 200 | power20 | `~.` | score | covariate_dropped (27/500) |
| Fixed:iBCRD@0.2 | 50 | power50 | `~.` | score | covariate_dropped (144/500) |
| Fixed:iBCRD@0.2 | 50 | power80 | `~.` | score | covariate_dropped (152/500) |
| Fixed:iBCRD@0.2 | 50 | null | `~.` | wald | covariate_dropped (306/1000) |
| Fixed:iBCRD@0.2 | 50 | power20 | `~.` | wald | covariate_dropped (162/500) |
| Fixed:iBCRD@0.2 | 200 | power20 | `~.` | wald | covariate_dropped (27/500) |
| Fixed:iBCRD@0.2 | 50 | power50 | `~.` | wald | covariate_dropped (144/500) |
| Fixed:iBCRD@0.2 | 50 | power80 | `~.` | wald | covariate_dropped (152/500) |
| Fixed:MatchingGreedyPairSwitching | 50 | null | `~.` | gradient | covariate_dropped (274/1000) |
| Fixed:MatchingGreedyPairSwitching | 50 | power20 | `~.` | gradient | covariate_dropped (157/500) |
| Fixed:MatchingGreedyPairSwitching | 50 | power50 | `~.` | gradient | covariate_dropped (130/500) |
| Fixed:MatchingGreedyPairSwitching | 50 | power80 | `~.` | gradient | covariate_dropped (136/500) |
| Fixed:MatchingGreedyPairSwitching | 50 | null | `~.` | lik_ratio | covariate_dropped (274/1000) |
| Fixed:MatchingGreedyPairSwitching | 50 | power20 | `~.` | lik_ratio | covariate_dropped (157/500) |
| Fixed:MatchingGreedyPairSwitching | 50 | power50 | `~.` | lik_ratio | covariate_dropped (130/500) |
| Fixed:MatchingGreedyPairSwitching | 50 | power80 | `~.` | lik_ratio | covariate_dropped (136/500) |
| Fixed:MatchingGreedyPairSwitching | 50 | null | `~.` | score | covariate_dropped (274/1000) |
| Fixed:MatchingGreedyPairSwitching | 50 | power20 | `~.` | score | covariate_dropped (157/500) |
| Fixed:MatchingGreedyPairSwitching | 50 | power50 | `~.` | score | covariate_dropped (130/500) |
| Fixed:MatchingGreedyPairSwitching | 50 | power80 | `~.` | score | covariate_dropped (136/500) |
| Fixed:MatchingGreedyPairSwitching | 50 | null | `~.` | wald | covariate_dropped (274/1000) |
| Fixed:MatchingGreedyPairSwitching | 50 | power20 | `~.` | wald | covariate_dropped (157/500) |
| Fixed:MatchingGreedyPairSwitching | 50 | power50 | `~.` | wald | covariate_dropped (130/500) |
| Fixed:MatchingGreedyPairSwitching | 50 | power80 | `~.` | wald | covariate_dropped (136/500) |
| Fixed:Optimal | 50 | null | `~.` | gradient | covariate_dropped (289/1000) |
| Fixed:Optimal | 50 | power20 | `~.` | gradient | covariate_dropped (152/500) |
| Fixed:Optimal | 50 | power50 | `~.` | gradient | covariate_dropped (156/500) |
| Fixed:Optimal | 50 | power80 | `~.` | gradient | covariate_dropped (131/500) |
| Fixed:Optimal | 50 | null | `~.` | lik_ratio | covariate_dropped (289/1000) |
| Fixed:Optimal | 50 | power20 | `~.` | lik_ratio | covariate_dropped (152/500) |
| Fixed:Optimal | 50 | power50 | `~.` | lik_ratio | covariate_dropped (156/500) |
| Fixed:Optimal | 50 | power80 | `~.` | lik_ratio | covariate_dropped (131/500) |
| Fixed:Optimal | 50 | null | `~.` | score | covariate_dropped (289/1000) |
| Fixed:Optimal | 50 | power20 | `~.` | score | covariate_dropped (152/500) |
| Fixed:Optimal | 50 | power50 | `~.` | score | covariate_dropped (156/500) |
| Fixed:Optimal | 50 | power80 | `~.` | score | covariate_dropped (131/500) |
| Fixed:Optimal | 50 | null | `~.` | wald | covariate_dropped (289/1000) |
| Fixed:Optimal | 50 | power20 | `~.` | wald | covariate_dropped (152/500) |
| Fixed:Optimal | 50 | power50 | `~.` | wald | covariate_dropped (156/500) |
| Fixed:Optimal | 50 | power80 | `~.` | wald | covariate_dropped (131/500) |
| Fixed:Optimal@0.2 | 50 | null | `~.` | gradient | covariate_dropped (300/1000) |
| Fixed:Optimal@0.2 | 200 | null | `~.` | gradient | covariate_dropped (54/1000) |
| Fixed:Optimal@0.2 | 50 | power20 | `~.` | gradient | covariate_dropped (148/500) |
| Fixed:Optimal@0.2 | 200 | power20 | `~.` | gradient | covariate_dropped (30/500) |
| Fixed:Optimal@0.2 | 50 | power50 | `~.` | gradient | covariate_dropped (149/500) |
| Fixed:Optimal@0.2 | 50 | power80 | `~.` | gradient | covariate_dropped (135/500) |
| Fixed:Optimal@0.2 | 50 | null | `~.` | lik_ratio | covariate_dropped (300/1000) |
| Fixed:Optimal@0.2 | 200 | null | `~.` | lik_ratio | covariate_dropped (54/1000) |
| Fixed:Optimal@0.2 | 50 | power20 | `~.` | lik_ratio | covariate_dropped (148/500) |
| Fixed:Optimal@0.2 | 200 | power20 | `~.` | lik_ratio | covariate_dropped (30/500) |
| Fixed:Optimal@0.2 | 50 | power50 | `~.` | lik_ratio | covariate_dropped (149/500) |
| Fixed:Optimal@0.2 | 50 | power80 | `~.` | lik_ratio | covariate_dropped (135/500) |
| Fixed:Optimal@0.2 | 50 | null | `~.` | score | covariate_dropped (300/1000) |
| Fixed:Optimal@0.2 | 200 | null | `~.` | score | covariate_dropped (54/1000) |
| Fixed:Optimal@0.2 | 50 | power20 | `~.` | score | covariate_dropped (148/500) |
| Fixed:Optimal@0.2 | 200 | power20 | `~.` | score | covariate_dropped (30/500) |
| Fixed:Optimal@0.2 | 50 | power50 | `~.` | score | covariate_dropped (149/500) |
| Fixed:Optimal@0.2 | 50 | power80 | `~.` | score | covariate_dropped (135/500) |
| Fixed:Optimal@0.2 | 50 | null | `~.` | wald | covariate_dropped (300/1000) |
| Fixed:Optimal@0.2 | 200 | null | `~.` | wald | covariate_dropped (54/1000) |
| Fixed:Optimal@0.2 | 50 | power20 | `~.` | wald | covariate_dropped (148/500) |
| Fixed:Optimal@0.2 | 200 | power20 | `~.` | wald | covariate_dropped (30/500) |
| Fixed:Optimal@0.2 | 50 | power50 | `~.` | wald | covariate_dropped (149/500) |
| Fixed:Optimal@0.2 | 50 | power80 | `~.` | wald | covariate_dropped (135/500) |
| Fixed:OptimalBlocks | 50 | null | `~.` | gradient | covariate_dropped (315/1000) |
| Fixed:OptimalBlocks | 50 | power20 | `~.` | gradient | covariate_dropped (136/500) |
| Fixed:OptimalBlocks | 200 | power20 | `~.` | gradient | covariate_dropped (29/500) |
| Fixed:OptimalBlocks | 50 | power50 | `~.` | gradient | covariate_dropped (138/500) |
| Fixed:OptimalBlocks | 50 | power80 | `~.` | gradient | covariate_dropped (141/500) |
| Fixed:OptimalBlocks | 50 | null | `~.` | lik_ratio | covariate_dropped (315/1000) |
| Fixed:OptimalBlocks | 50 | power20 | `~.` | lik_ratio | covariate_dropped (136/500) |
| Fixed:OptimalBlocks | 200 | power20 | `~.` | lik_ratio | covariate_dropped (29/500) |
| Fixed:OptimalBlocks | 50 | power50 | `~.` | lik_ratio | covariate_dropped (138/500) |
| Fixed:OptimalBlocks | 50 | power80 | `~.` | lik_ratio | covariate_dropped (141/500) |
| Fixed:OptimalBlocks | 50 | null | `~.` | score | covariate_dropped (315/1000) |
| Fixed:OptimalBlocks | 50 | power20 | `~.` | score | covariate_dropped (136/500) |
| Fixed:OptimalBlocks | 200 | power20 | `~.` | score | covariate_dropped (29/500) |
| Fixed:OptimalBlocks | 50 | power50 | `~.` | score | covariate_dropped (138/500) |
| Fixed:OptimalBlocks | 50 | power80 | `~.` | score | covariate_dropped (141/500) |
| Fixed:OptimalBlocks | 50 | null | `~.` | wald | covariate_dropped (315/1000) |
| Fixed:OptimalBlocks | 50 | power20 | `~.` | wald | covariate_dropped (136/500) |
| Fixed:OptimalBlocks | 200 | power20 | `~.` | wald | covariate_dropped (29/500) |
| Fixed:OptimalBlocks | 50 | power50 | `~.` | wald | covariate_dropped (138/500) |
| Fixed:OptimalBlocks | 50 | power80 | `~.` | wald | covariate_dropped (141/500) |
| Fixed:OptimalBlocks@0.2 | 50 | null | `~.` | gradient | covariate_dropped (326/1000) |
| Fixed:OptimalBlocks@0.2 | 200 | null | `~.` | gradient | covariate_dropped (52/1000) |
| Fixed:OptimalBlocks@0.2 | 50 | power20 | `~.` | gradient | covariate_dropped (148/500) |
| Fixed:OptimalBlocks@0.2 | 50 | power50 | `~.` | gradient | covariate_dropped (150/500) |
| Fixed:OptimalBlocks@0.2 | 50 | power80 | `~.` | gradient | covariate_dropped (155/500) |
| Fixed:OptimalBlocks@0.2 | 50 | null | `~.` | lik_ratio | covariate_dropped (326/1000) |
| Fixed:OptimalBlocks@0.2 | 200 | null | `~.` | lik_ratio | covariate_dropped (52/1000) |
| Fixed:OptimalBlocks@0.2 | 50 | power20 | `~.` | lik_ratio | covariate_dropped (148/500) |
| Fixed:OptimalBlocks@0.2 | 50 | power50 | `~.` | lik_ratio | covariate_dropped (150/500) |
| Fixed:OptimalBlocks@0.2 | 50 | power80 | `~.` | lik_ratio | covariate_dropped (155/500) |
| Fixed:OptimalBlocks@0.2 | 50 | null | `~.` | score | covariate_dropped (326/1000) |
| Fixed:OptimalBlocks@0.2 | 200 | null | `~.` | score | covariate_dropped (52/1000) |
| Fixed:OptimalBlocks@0.2 | 50 | power20 | `~.` | score | covariate_dropped (148/500) |
| Fixed:OptimalBlocks@0.2 | 50 | power50 | `~.` | score | covariate_dropped (150/500) |
| Fixed:OptimalBlocks@0.2 | 50 | power80 | `~.` | score | covariate_dropped (155/500) |
| Fixed:OptimalBlocks@0.2 | 50 | null | `~.` | wald | covariate_dropped (326/1000) |
| Fixed:OptimalBlocks@0.2 | 200 | null | `~.` | wald | covariate_dropped (52/1000) |
| Fixed:OptimalBlocks@0.2 | 50 | power20 | `~.` | wald | covariate_dropped (148/500) |
| Fixed:OptimalBlocks@0.2 | 50 | power50 | `~.` | wald | covariate_dropped (150/500) |
| Fixed:OptimalBlocks@0.2 | 50 | power80 | `~.` | wald | covariate_dropped (155/500) |
| Fixed:Rerandomization | 50 | null | `~.` | gradient | covariate_dropped (314/1000) |
| Fixed:Rerandomization | 200 | null | `~.` | gradient | covariate_dropped (51/1000) |
| Fixed:Rerandomization | 50 | power20 | `~.` | gradient | covariate_dropped (171/500) |
| Fixed:Rerandomization | 50 | power50 | `~.` | gradient | covariate_dropped (156/500) |
| Fixed:Rerandomization | 50 | power80 | `~.` | gradient | covariate_dropped (146/500) |
| Fixed:Rerandomization | 50 | null | `~.` | lik_ratio | covariate_dropped (314/1000) |
| Fixed:Rerandomization | 200 | null | `~.` | lik_ratio | covariate_dropped (51/1000) |
| Fixed:Rerandomization | 50 | power20 | `~.` | lik_ratio | covariate_dropped (171/500) |
| Fixed:Rerandomization | 50 | power50 | `~.` | lik_ratio | covariate_dropped (156/500) |
| Fixed:Rerandomization | 50 | power80 | `~.` | lik_ratio | covariate_dropped (146/500) |
| Fixed:Rerandomization | 50 | null | `~.` | score | covariate_dropped (314/1000) |
| Fixed:Rerandomization | 200 | null | `~.` | score | covariate_dropped (51/1000) |
| Fixed:Rerandomization | 50 | power20 | `~.` | score | covariate_dropped (171/500) |
| Fixed:Rerandomization | 50 | power50 | `~.` | score | covariate_dropped (156/500) |
| Fixed:Rerandomization | 50 | power80 | `~.` | score | covariate_dropped (146/500) |
| Fixed:Rerandomization | 50 | null | `~.` | wald | covariate_dropped (314/1000) |
| Fixed:Rerandomization | 200 | null | `~.` | wald | covariate_dropped (51/1000) |
| Fixed:Rerandomization | 50 | power20 | `~.` | wald | covariate_dropped (171/500) |
| Fixed:Rerandomization | 50 | power50 | `~.` | wald | covariate_dropped (156/500) |
| Fixed:Rerandomization | 50 | power80 | `~.` | wald | covariate_dropped (146/500) |
| Fixed:Rerandomization@0.2 | 50 | null | `~.` | gradient | covariate_dropped (293/1000) |
| Fixed:Rerandomization@0.2 | 50 | power20 | `~.` | gradient | covariate_dropped (146/500) |
| Fixed:Rerandomization@0.2 | 50 | power50 | `~.` | gradient | covariate_dropped (143/500) |
| Fixed:Rerandomization@0.2 | 50 | power80 | `~.` | gradient | covariate_dropped (164/500) |
| Fixed:Rerandomization@0.2 | 50 | null | `~.` | lik_ratio | covariate_dropped (293/1000) |
| Fixed:Rerandomization@0.2 | 50 | power20 | `~.` | lik_ratio | covariate_dropped (146/500) |
| Fixed:Rerandomization@0.2 | 50 | power50 | `~.` | lik_ratio | covariate_dropped (143/500) |
| Fixed:Rerandomization@0.2 | 50 | power80 | `~.` | lik_ratio | covariate_dropped (164/500) |
| Fixed:Rerandomization@0.2 | 50 | null | `~.` | score | covariate_dropped (293/1000) |
| Fixed:Rerandomization@0.2 | 50 | power20 | `~.` | score | covariate_dropped (146/500) |
| Fixed:Rerandomization@0.2 | 50 | power50 | `~.` | score | covariate_dropped (143/500) |
| Fixed:Rerandomization@0.2 | 50 | power80 | `~.` | score | covariate_dropped (164/500) |
| Fixed:Rerandomization@0.2 | 50 | null | `~.` | wald | covariate_dropped (293/1000) |
| Fixed:Rerandomization@0.2 | 50 | power20 | `~.` | wald | covariate_dropped (146/500) |
| Fixed:Rerandomization@0.2 | 50 | power50 | `~.` | wald | covariate_dropped (143/500) |
| Fixed:Rerandomization@0.2 | 50 | power80 | `~.` | wald | covariate_dropped (164/500) |
| real:cgd:DesignFixedBlocking | 128 | real_null | `~.` | gradient | covariate_dropped (500/500) |
| real:cgd:DesignFixedBlocking | 128 | real_null | `~.` | lik_ratio | covariate_dropped (500/500) |
| real:cgd:DesignFixedBlocking | 128 | real_null | `~.` | score | covariate_dropped (500/500) |
| real:cgd:DesignFixedBlocking | 128 | real_null | `~.` | wald | covariate_dropped (500/500) |
| SeqOneByOne:Atkinson | 50 | null | `~.` | gradient | covariate_dropped (291/1000) |
| SeqOneByOne:Atkinson | 50 | power20 | `~.` | gradient | covariate_dropped (145/500) |
| SeqOneByOne:Atkinson | 50 | power50 | `~.` | gradient | covariate_dropped (139/500) |
| SeqOneByOne:Atkinson | 200 | power50 | `~.` | gradient | covariate_dropped (26/500) |
| SeqOneByOne:Atkinson | 50 | power80 | `~.` | gradient | covariate_dropped (148/500) |
| SeqOneByOne:Atkinson | 50 | null | `~.` | lik_ratio | covariate_dropped (291/1000) |
| SeqOneByOne:Atkinson | 50 | power20 | `~.` | lik_ratio | covariate_dropped (145/500) |
| SeqOneByOne:Atkinson | 50 | power50 | `~.` | lik_ratio | covariate_dropped (139/500) |
| SeqOneByOne:Atkinson | 200 | power50 | `~.` | lik_ratio | covariate_dropped (26/500) |
| SeqOneByOne:Atkinson | 50 | power80 | `~.` | lik_ratio | covariate_dropped (148/500) |
| SeqOneByOne:Atkinson | 50 | null | `~.` | score | covariate_dropped (291/1000) |
| SeqOneByOne:Atkinson | 50 | power20 | `~.` | score | covariate_dropped (145/500) |
| SeqOneByOne:Atkinson | 50 | power50 | `~.` | score | covariate_dropped (139/500) |
| SeqOneByOne:Atkinson | 200 | power50 | `~.` | score | covariate_dropped (26/500) |
| SeqOneByOne:Atkinson | 50 | power80 | `~.` | score | covariate_dropped (148/500) |
| SeqOneByOne:Atkinson | 50 | null | `~.` | wald | covariate_dropped (291/1000) |
| SeqOneByOne:Atkinson | 50 | power20 | `~.` | wald | covariate_dropped (145/500) |
| SeqOneByOne:Atkinson | 50 | power50 | `~.` | wald | covariate_dropped (139/500) |
| SeqOneByOne:Atkinson | 200 | power50 | `~.` | wald | covariate_dropped (26/500) |
| SeqOneByOne:Atkinson | 50 | power80 | `~.` | wald | covariate_dropped (148/500) |
| SeqOneByOne:Bernoulli | 50 | null | `~.` | gradient | covariate_dropped (305/1000) |
| SeqOneByOne:Bernoulli | 50 | power20 | `~.` | gradient | covariate_dropped (134/500) |
| SeqOneByOne:Bernoulli | 50 | power50 | `~.` | gradient | covariate_dropped (154/500) |
| SeqOneByOne:Bernoulli | 50 | power80 | `~.` | gradient | covariate_dropped (150/500) |
| SeqOneByOne:Bernoulli | 50 | null | `~.` | lik_ratio | covariate_dropped (305/1000) |
| SeqOneByOne:Bernoulli | 50 | power20 | `~.` | lik_ratio | covariate_dropped (134/500) |
| SeqOneByOne:Bernoulli | 50 | power50 | `~.` | lik_ratio | covariate_dropped (154/500) |
| SeqOneByOne:Bernoulli | 50 | power80 | `~.` | lik_ratio | covariate_dropped (150/500) |
| SeqOneByOne:Bernoulli | 50 | null | `~.` | score | covariate_dropped (305/1000) |
| SeqOneByOne:Bernoulli | 50 | power20 | `~.` | score | covariate_dropped (134/500) |
| SeqOneByOne:Bernoulli | 50 | power50 | `~.` | score | covariate_dropped (154/500) |
| SeqOneByOne:Bernoulli | 50 | power80 | `~.` | score | covariate_dropped (150/500) |
| SeqOneByOne:Bernoulli | 50 | null | `~.` | wald | covariate_dropped (305/1000) |
| SeqOneByOne:Bernoulli | 50 | power20 | `~.` | wald | covariate_dropped (134/500) |
| SeqOneByOne:Bernoulli | 50 | power50 | `~.` | wald | covariate_dropped (154/500) |
| SeqOneByOne:Bernoulli | 50 | power80 | `~.` | wald | covariate_dropped (150/500) |
| SeqOneByOne:Bernoulli@0.2 | 50 | null | `~.` | gradient | covariate_dropped (320/1000) |
| SeqOneByOne:Bernoulli@0.2 | 50 | power20 | `~.` | gradient | covariate_dropped (159/500) |
| SeqOneByOne:Bernoulli@0.2 | 50 | power50 | `~.` | gradient | covariate_dropped (152/500) |
| SeqOneByOne:Bernoulli@0.2 | 50 | power80 | `~.` | gradient | covariate_dropped (136/500) |
| SeqOneByOne:Bernoulli@0.2 | 50 | null | `~.` | lik_ratio | covariate_dropped (320/1000) |
| SeqOneByOne:Bernoulli@0.2 | 50 | power20 | `~.` | lik_ratio | covariate_dropped (159/500) |
| SeqOneByOne:Bernoulli@0.2 | 50 | power50 | `~.` | lik_ratio | covariate_dropped (152/500) |
| SeqOneByOne:Bernoulli@0.2 | 50 | power80 | `~.` | lik_ratio | covariate_dropped (136/500) |
| SeqOneByOne:Bernoulli@0.2 | 50 | null | `~.` | score | covariate_dropped (320/1000) |
| SeqOneByOne:Bernoulli@0.2 | 50 | power20 | `~.` | score | covariate_dropped (159/500) |
| SeqOneByOne:Bernoulli@0.2 | 50 | power50 | `~.` | score | covariate_dropped (152/500) |
| SeqOneByOne:Bernoulli@0.2 | 50 | power80 | `~.` | score | covariate_dropped (136/500) |
| SeqOneByOne:Bernoulli@0.2 | 50 | null | `~.` | wald | covariate_dropped (320/1000) |
| SeqOneByOne:Bernoulli@0.2 | 50 | power20 | `~.` | wald | covariate_dropped (159/500) |
| SeqOneByOne:Bernoulli@0.2 | 50 | power50 | `~.` | wald | covariate_dropped (152/500) |
| SeqOneByOne:Bernoulli@0.2 | 50 | power80 | `~.` | wald | covariate_dropped (136/500) |
| SeqOneByOne:Efron | 50 | null | `~.` | gradient | covariate_dropped (278/1000) |
| SeqOneByOne:Efron | 50 | power20 | `~.` | gradient | covariate_dropped (176/500) |
| SeqOneByOne:Efron | 50 | power50 | `~.` | gradient | covariate_dropped (149/500) |
| SeqOneByOne:Efron | 50 | power80 | `~.` | gradient | covariate_dropped (146/500) |
| SeqOneByOne:Efron | 50 | null | `~.` | lik_ratio | covariate_dropped (278/1000) |
| SeqOneByOne:Efron | 50 | power20 | `~.` | lik_ratio | covariate_dropped (176/500) |
| SeqOneByOne:Efron | 50 | power50 | `~.` | lik_ratio | covariate_dropped (149/500) |
| SeqOneByOne:Efron | 50 | power80 | `~.` | lik_ratio | covariate_dropped (146/500) |
| SeqOneByOne:Efron | 50 | null | `~.` | score | covariate_dropped (278/1000) |
| SeqOneByOne:Efron | 50 | power20 | `~.` | score | covariate_dropped (176/500) |
| SeqOneByOne:Efron | 50 | power50 | `~.` | score | covariate_dropped (149/500) |
| SeqOneByOne:Efron | 50 | power80 | `~.` | score | covariate_dropped (146/500) |
| SeqOneByOne:Efron | 50 | null | `~.` | wald | covariate_dropped (278/1000) |
| SeqOneByOne:Efron | 50 | power20 | `~.` | wald | covariate_dropped (176/500) |
| SeqOneByOne:Efron | 50 | power50 | `~.` | wald | covariate_dropped (149/500) |
| SeqOneByOne:Efron | 50 | power80 | `~.` | wald | covariate_dropped (146/500) |
| SeqOneByOne:iBCRD | 50 | null | `~.` | gradient | covariate_dropped (304/1000) |
| SeqOneByOne:iBCRD | 50 | power20 | `~.` | gradient | covariate_dropped (145/500) |
| SeqOneByOne:iBCRD | 50 | power50 | `~.` | gradient | covariate_dropped (142/500) |
| SeqOneByOne:iBCRD | 50 | power80 | `~.` | gradient | covariate_dropped (162/500) |
| SeqOneByOne:iBCRD | 50 | null | `~.` | lik_ratio | covariate_dropped (304/1000) |
| SeqOneByOne:iBCRD | 50 | power20 | `~.` | lik_ratio | covariate_dropped (145/500) |
| SeqOneByOne:iBCRD | 50 | power50 | `~.` | lik_ratio | covariate_dropped (142/500) |
| SeqOneByOne:iBCRD | 50 | power80 | `~.` | lik_ratio | covariate_dropped (162/500) |
| SeqOneByOne:iBCRD | 50 | null | `~.` | score | covariate_dropped (304/1000) |
| SeqOneByOne:iBCRD | 50 | power20 | `~.` | score | covariate_dropped (145/500) |
| SeqOneByOne:iBCRD | 50 | power50 | `~.` | score | covariate_dropped (142/500) |
| SeqOneByOne:iBCRD | 50 | power80 | `~.` | score | covariate_dropped (162/500) |
| SeqOneByOne:iBCRD | 50 | null | `~.` | wald | covariate_dropped (304/1000) |
| SeqOneByOne:iBCRD | 50 | power20 | `~.` | wald | covariate_dropped (145/500) |
| SeqOneByOne:iBCRD | 50 | power50 | `~.` | wald | covariate_dropped (142/500) |
| SeqOneByOne:iBCRD | 50 | power80 | `~.` | wald | covariate_dropped (162/500) |
| SeqOneByOne:iBCRD@0.2 | 50 | null | `~.` | gradient | covariate_dropped (329/1000) |
| SeqOneByOne:iBCRD@0.2 | 50 | power20 | `~.` | gradient | covariate_dropped (139/500) |
| SeqOneByOne:iBCRD@0.2 | 50 | power50 | `~.` | gradient | covariate_dropped (129/500) |
| SeqOneByOne:iBCRD@0.2 | 50 | power80 | `~.` | gradient | covariate_dropped (132/500) |
| SeqOneByOne:iBCRD@0.2 | 50 | null | `~.` | lik_ratio | covariate_dropped (329/1000) |
| SeqOneByOne:iBCRD@0.2 | 50 | power20 | `~.` | lik_ratio | covariate_dropped (139/500) |
| SeqOneByOne:iBCRD@0.2 | 50 | power50 | `~.` | lik_ratio | covariate_dropped (129/500) |
| SeqOneByOne:iBCRD@0.2 | 50 | power80 | `~.` | lik_ratio | covariate_dropped (132/500) |
| SeqOneByOne:iBCRD@0.2 | 50 | null | `~.` | score | covariate_dropped (329/1000) |
| SeqOneByOne:iBCRD@0.2 | 50 | power20 | `~.` | score | covariate_dropped (139/500) |
| SeqOneByOne:iBCRD@0.2 | 50 | power50 | `~.` | score | covariate_dropped (129/500) |
| SeqOneByOne:iBCRD@0.2 | 50 | power80 | `~.` | score | covariate_dropped (132/500) |
| SeqOneByOne:iBCRD@0.2 | 50 | null | `~.` | wald | covariate_dropped (329/1000) |
| SeqOneByOne:iBCRD@0.2 | 50 | power20 | `~.` | wald | covariate_dropped (139/500) |
| SeqOneByOne:iBCRD@0.2 | 50 | power50 | `~.` | wald | covariate_dropped (129/500) |
| SeqOneByOne:iBCRD@0.2 | 50 | power80 | `~.` | wald | covariate_dropped (132/500) |
| SeqOneByOne:KK14 | 50 | null | `~.` | gradient | covariate_dropped (298/1000) |
| SeqOneByOne:KK14 | 50 | power20 | `~.` | gradient | covariate_dropped (146/500) |
| SeqOneByOne:KK14 | 50 | power50 | `~.` | gradient | covariate_dropped (140/500) |
| SeqOneByOne:KK14 | 50 | power80 | `~.` | gradient | covariate_dropped (145/500) |
| SeqOneByOne:KK14 | 50 | null | `~.` | lik_ratio | covariate_dropped (298/1000) |
| SeqOneByOne:KK14 | 50 | power20 | `~.` | lik_ratio | covariate_dropped (146/500) |
| SeqOneByOne:KK14 | 50 | power50 | `~.` | lik_ratio | covariate_dropped (140/500) |
| SeqOneByOne:KK14 | 50 | power80 | `~.` | lik_ratio | covariate_dropped (145/500) |
| SeqOneByOne:KK14 | 50 | null | `~.` | score | covariate_dropped (298/1000) |
| SeqOneByOne:KK14 | 50 | power20 | `~.` | score | covariate_dropped (146/500) |
| SeqOneByOne:KK14 | 50 | power50 | `~.` | score | covariate_dropped (140/500) |
| SeqOneByOne:KK14 | 50 | power80 | `~.` | score | covariate_dropped (145/500) |
| SeqOneByOne:KK14 | 50 | null | `~.` | wald | covariate_dropped (298/1000) |
| SeqOneByOne:KK14 | 50 | power20 | `~.` | wald | covariate_dropped (146/500) |
| SeqOneByOne:KK14 | 50 | power50 | `~.` | wald | covariate_dropped (140/500) |
| SeqOneByOne:KK14 | 50 | power80 | `~.` | wald | covariate_dropped (145/500) |
| SeqOneByOne:KK21 | 50 | null | `~.` | gradient | covariate_dropped (288/1000) |
| SeqOneByOne:KK21 | 50 | power20 | `~.` | gradient | covariate_dropped (145/500) |
| SeqOneByOne:KK21 | 50 | power50 | `~.` | gradient | covariate_dropped (155/500) |
| SeqOneByOne:KK21 | 50 | power80 | `~.` | gradient | covariate_dropped (132/500) |
| SeqOneByOne:KK21 | 50 | null | `~.` | lik_ratio | covariate_dropped (288/1000) |
| SeqOneByOne:KK21 | 50 | power20 | `~.` | lik_ratio | covariate_dropped (145/500) |
| SeqOneByOne:KK21 | 50 | power50 | `~.` | lik_ratio | covariate_dropped (155/500) |
| SeqOneByOne:KK21 | 50 | power80 | `~.` | lik_ratio | covariate_dropped (132/500) |
| SeqOneByOne:KK21 | 50 | null | `~.` | score | covariate_dropped (288/1000) |
| SeqOneByOne:KK21 | 50 | power20 | `~.` | score | covariate_dropped (145/500) |
| SeqOneByOne:KK21 | 50 | power50 | `~.` | score | covariate_dropped (155/500) |
| SeqOneByOne:KK21 | 50 | power80 | `~.` | score | covariate_dropped (132/500) |
| SeqOneByOne:KK21 | 50 | null | `~.` | wald | covariate_dropped (288/1000) |
| SeqOneByOne:KK21 | 50 | power20 | `~.` | wald | covariate_dropped (145/500) |
| SeqOneByOne:KK21 | 50 | power50 | `~.` | wald | covariate_dropped (155/500) |
| SeqOneByOne:KK21 | 50 | power80 | `~.` | wald | covariate_dropped (132/500) |
| SeqOneByOne:KK21stepwise | 50 | null | `~.` | gradient | covariate_dropped (325/1000) |
| SeqOneByOne:KK21stepwise | 50 | power20 | `~.` | gradient | covariate_dropped (159/500) |
| SeqOneByOne:KK21stepwise | 50 | power50 | `~.` | gradient | covariate_dropped (153/500) |
| SeqOneByOne:KK21stepwise | 50 | power80 | `~.` | gradient | covariate_dropped (147/500) |
| SeqOneByOne:KK21stepwise | 50 | null | `~.` | lik_ratio | covariate_dropped (325/1000) |
| SeqOneByOne:KK21stepwise | 50 | power20 | `~.` | lik_ratio | covariate_dropped (159/500) |
| SeqOneByOne:KK21stepwise | 50 | power50 | `~.` | lik_ratio | covariate_dropped (153/500) |
| SeqOneByOne:KK21stepwise | 50 | power80 | `~.` | lik_ratio | covariate_dropped (147/500) |
| SeqOneByOne:KK21stepwise | 50 | null | `~.` | score | covariate_dropped (325/1000) |
| SeqOneByOne:KK21stepwise | 50 | power20 | `~.` | score | covariate_dropped (159/500) |
| SeqOneByOne:KK21stepwise | 50 | power50 | `~.` | score | covariate_dropped (153/500) |
| SeqOneByOne:KK21stepwise | 50 | power80 | `~.` | score | covariate_dropped (147/500) |
| SeqOneByOne:KK21stepwise | 50 | null | `~.` | wald | covariate_dropped (325/1000) |
| SeqOneByOne:KK21stepwise | 50 | power20 | `~.` | wald | covariate_dropped (159/500) |
| SeqOneByOne:KK21stepwise | 50 | power50 | `~.` | wald | covariate_dropped (153/500) |
| SeqOneByOne:KK21stepwise | 50 | power80 | `~.` | wald | covariate_dropped (147/500) |
| SeqOneByOne:PocockSimon | 50 | null | `~.` | gradient | covariate_dropped (300/1000) |
| SeqOneByOne:PocockSimon | 50 | power20 | `~.` | gradient | covariate_dropped (150/500) |
| SeqOneByOne:PocockSimon | 200 | power20 | `~.` | gradient | covariate_dropped (33/500) |
| SeqOneByOne:PocockSimon | 50 | power50 | `~.` | gradient | covariate_dropped (147/500) |
| SeqOneByOne:PocockSimon | 50 | power80 | `~.` | gradient | covariate_dropped (134/500) |
| SeqOneByOne:PocockSimon | 50 | null | `~.` | lik_ratio | covariate_dropped (300/1000) |
| SeqOneByOne:PocockSimon | 50 | power20 | `~.` | lik_ratio | covariate_dropped (150/500) |
| SeqOneByOne:PocockSimon | 200 | power20 | `~.` | lik_ratio | covariate_dropped (33/500) |
| SeqOneByOne:PocockSimon | 50 | power50 | `~.` | lik_ratio | covariate_dropped (147/500) |
| SeqOneByOne:PocockSimon | 50 | power80 | `~.` | lik_ratio | covariate_dropped (134/500) |
| SeqOneByOne:PocockSimon | 50 | null | `~.` | score | covariate_dropped (300/1000) |
| SeqOneByOne:PocockSimon | 50 | power20 | `~.` | score | covariate_dropped (150/500) |
| SeqOneByOne:PocockSimon | 200 | power20 | `~.` | score | covariate_dropped (33/500) |
| SeqOneByOne:PocockSimon | 50 | power50 | `~.` | score | covariate_dropped (147/500) |
| SeqOneByOne:PocockSimon | 50 | power80 | `~.` | score | covariate_dropped (134/500) |
| SeqOneByOne:PocockSimon | 50 | null | `~.` | wald | covariate_dropped (300/1000) |
| SeqOneByOne:PocockSimon | 50 | power20 | `~.` | wald | covariate_dropped (150/500) |
| SeqOneByOne:PocockSimon | 200 | power20 | `~.` | wald | covariate_dropped (33/500) |
| SeqOneByOne:PocockSimon | 50 | power50 | `~.` | wald | covariate_dropped (147/500) |
| SeqOneByOne:PocockSimon | 50 | power80 | `~.` | wald | covariate_dropped (134/500) |
| SeqOneByOne:RandomBlockSize | 50 | null | `~.` | gradient | covariate_dropped (315/1000) |
| SeqOneByOne:RandomBlockSize | 200 | null | `~.` | gradient | covariate_dropped (55/1000) |
| SeqOneByOne:RandomBlockSize | 50 | power20 | `~.` | gradient | covariate_dropped (148/500) |
| SeqOneByOne:RandomBlockSize | 50 | power50 | `~.` | gradient | covariate_dropped (169/500) |
| SeqOneByOne:RandomBlockSize | 50 | power80 | `~.` | gradient | covariate_dropped (148/500) |
| SeqOneByOne:RandomBlockSize | 50 | null | `~.` | lik_ratio | covariate_dropped (315/1000) |
| SeqOneByOne:RandomBlockSize | 200 | null | `~.` | lik_ratio | covariate_dropped (55/1000) |
| SeqOneByOne:RandomBlockSize | 50 | power20 | `~.` | lik_ratio | covariate_dropped (148/500) |
| SeqOneByOne:RandomBlockSize | 50 | power50 | `~.` | lik_ratio | covariate_dropped (169/500) |
| SeqOneByOne:RandomBlockSize | 50 | power80 | `~.` | lik_ratio | covariate_dropped (148/500) |
| SeqOneByOne:RandomBlockSize | 50 | null | `~.` | score | covariate_dropped (315/1000) |
| SeqOneByOne:RandomBlockSize | 200 | null | `~.` | score | covariate_dropped (55/1000) |
| SeqOneByOne:RandomBlockSize | 50 | power20 | `~.` | score | covariate_dropped (148/500) |
| SeqOneByOne:RandomBlockSize | 50 | power50 | `~.` | score | covariate_dropped (169/500) |
| SeqOneByOne:RandomBlockSize | 50 | power80 | `~.` | score | covariate_dropped (148/500) |
| SeqOneByOne:RandomBlockSize | 50 | null | `~.` | wald | covariate_dropped (315/1000) |
| SeqOneByOne:RandomBlockSize | 200 | null | `~.` | wald | covariate_dropped (55/1000) |
| SeqOneByOne:RandomBlockSize | 50 | power20 | `~.` | wald | covariate_dropped (148/500) |
| SeqOneByOne:RandomBlockSize | 50 | power50 | `~.` | wald | covariate_dropped (169/500) |
| SeqOneByOne:RandomBlockSize | 50 | power80 | `~.` | wald | covariate_dropped (148/500) |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | null | `~.` | gradient | covariate_dropped (293/1000) |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | power20 | `~.` | gradient | covariate_dropped (127/500) |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | power50 | `~.` | gradient | covariate_dropped (144/500) |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | power80 | `~.` | gradient | covariate_dropped (138/500) |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | null | `~.` | lik_ratio | covariate_dropped (293/1000) |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | power20 | `~.` | lik_ratio | covariate_dropped (127/500) |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | power50 | `~.` | lik_ratio | covariate_dropped (144/500) |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | power80 | `~.` | lik_ratio | covariate_dropped (138/500) |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | null | `~.` | score | covariate_dropped (293/1000) |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | power20 | `~.` | score | covariate_dropped (127/500) |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | power50 | `~.` | score | covariate_dropped (144/500) |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | power80 | `~.` | score | covariate_dropped (138/500) |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | null | `~.` | wald | covariate_dropped (293/1000) |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | power20 | `~.` | wald | covariate_dropped (127/500) |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | power50 | `~.` | wald | covariate_dropped (144/500) |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | power80 | `~.` | wald | covariate_dropped (138/500) |
| SeqOneByOne:SPBR | 50 | null | `~.` | gradient | covariate_dropped (316/1000) |
| SeqOneByOne:SPBR | 50 | power20 | `~.` | gradient | covariate_dropped (163/500) |
| SeqOneByOne:SPBR | 50 | power50 | `~.` | gradient | covariate_dropped (158/500) |
| SeqOneByOne:SPBR | 50 | power80 | `~.` | gradient | covariate_dropped (141/500) |
| SeqOneByOne:SPBR | 50 | null | `~.` | lik_ratio | covariate_dropped (316/1000) |
| SeqOneByOne:SPBR | 50 | power20 | `~.` | lik_ratio | covariate_dropped (163/500) |
| SeqOneByOne:SPBR | 50 | power50 | `~.` | lik_ratio | covariate_dropped (158/500) |
| SeqOneByOne:SPBR | 50 | power80 | `~.` | lik_ratio | covariate_dropped (141/500) |
| SeqOneByOne:SPBR | 50 | null | `~.` | score | covariate_dropped (316/1000) |
| SeqOneByOne:SPBR | 50 | power20 | `~.` | score | covariate_dropped (163/500) |
| SeqOneByOne:SPBR | 50 | power50 | `~.` | score | covariate_dropped (158/500) |
| SeqOneByOne:SPBR | 50 | power80 | `~.` | score | covariate_dropped (141/500) |
| SeqOneByOne:SPBR | 50 | null | `~.` | wald | covariate_dropped (316/1000) |
| SeqOneByOne:SPBR | 50 | power20 | `~.` | wald | covariate_dropped (163/500) |
| SeqOneByOne:SPBR | 50 | power50 | `~.` | wald | covariate_dropped (158/500) |
| SeqOneByOne:SPBR | 50 | power80 | `~.` | wald | covariate_dropped (141/500) |
| SeqOneByOne:SPBR@0.2 | 50 | null | `~.` | gradient | covariate_dropped (279/1000) |
| SeqOneByOne:SPBR@0.2 | 50 | power20 | `~.` | gradient | covariate_dropped (139/500) |
| SeqOneByOne:SPBR@0.2 | 50 | power50 | `~.` | gradient | covariate_dropped (142/500) |
| SeqOneByOne:SPBR@0.2 | 50 | power80 | `~.` | gradient | covariate_dropped (144/500) |
| SeqOneByOne:SPBR@0.2 | 50 | null | `~.` | lik_ratio | covariate_dropped (279/1000) |
| SeqOneByOne:SPBR@0.2 | 50 | power20 | `~.` | lik_ratio | covariate_dropped (139/500) |
| SeqOneByOne:SPBR@0.2 | 50 | power50 | `~.` | lik_ratio | covariate_dropped (142/500) |
| SeqOneByOne:SPBR@0.2 | 50 | power80 | `~.` | lik_ratio | covariate_dropped (144/500) |
| SeqOneByOne:SPBR@0.2 | 50 | null | `~.` | score | covariate_dropped (279/1000) |
| SeqOneByOne:SPBR@0.2 | 50 | power20 | `~.` | score | covariate_dropped (139/500) |
| SeqOneByOne:SPBR@0.2 | 50 | power50 | `~.` | score | covariate_dropped (142/500) |
| SeqOneByOne:SPBR@0.2 | 50 | power80 | `~.` | score | covariate_dropped (144/500) |
| SeqOneByOne:SPBR@0.2 | 50 | null | `~.` | wald | covariate_dropped (279/1000) |
| SeqOneByOne:SPBR@0.2 | 50 | power20 | `~.` | wald | covariate_dropped (139/500) |
| SeqOneByOne:SPBR@0.2 | 50 | power50 | `~.` | wald | covariate_dropped (142/500) |
| SeqOneByOne:SPBR@0.2 | 50 | power80 | `~.` | wald | covariate_dropped (144/500) |
| SeqOneByOne:Urn | 50 | null | `~.` | gradient | covariate_dropped (308/1000) |
| SeqOneByOne:Urn | 200 | null | `~.` | gradient | covariate_dropped (60/1000) |
| SeqOneByOne:Urn | 50 | power20 | `~.` | gradient | covariate_dropped (156/500) |
| SeqOneByOne:Urn | 50 | power50 | `~.` | gradient | covariate_dropped (148/500) |
| SeqOneByOne:Urn | 50 | power80 | `~.` | gradient | covariate_dropped (135/500) |
| SeqOneByOne:Urn | 50 | null | `~.` | lik_ratio | covariate_dropped (308/1000) |
| SeqOneByOne:Urn | 200 | null | `~.` | lik_ratio | covariate_dropped (60/1000) |
| SeqOneByOne:Urn | 50 | power20 | `~.` | lik_ratio | covariate_dropped (156/500) |
| SeqOneByOne:Urn | 50 | power50 | `~.` | lik_ratio | covariate_dropped (148/500) |
| SeqOneByOne:Urn | 50 | power80 | `~.` | lik_ratio | covariate_dropped (135/500) |
| SeqOneByOne:Urn | 50 | null | `~.` | score | covariate_dropped (308/1000) |
| SeqOneByOne:Urn | 200 | null | `~.` | score | covariate_dropped (60/1000) |
| SeqOneByOne:Urn | 50 | power20 | `~.` | score | covariate_dropped (156/500) |
| SeqOneByOne:Urn | 50 | power50 | `~.` | score | covariate_dropped (148/500) |
| SeqOneByOne:Urn | 50 | power80 | `~.` | score | covariate_dropped (135/500) |
| SeqOneByOne:Urn | 50 | null | `~.` | wald | covariate_dropped (308/1000) |
| SeqOneByOne:Urn | 200 | null | `~.` | wald | covariate_dropped (60/1000) |
| SeqOneByOne:Urn | 50 | power20 | `~.` | wald | covariate_dropped (156/500) |
| SeqOneByOne:Urn | 50 | power50 | `~.` | wald | covariate_dropped (148/500) |
| SeqOneByOne:Urn | 50 | power80 | `~.` | wald | covariate_dropped (135/500) |

[← Campaign 2026-12-16-07f89a8a summary](README.md)
