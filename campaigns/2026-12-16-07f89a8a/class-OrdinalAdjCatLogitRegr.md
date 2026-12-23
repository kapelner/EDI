[← Campaign 2026-12-16-07f89a8a summary](README.md)

# Class OrdinalAdjCatLogitRegr

Part of the [Classes index](classes.md). Response type: ordinal. Status: null effect complete, power effects complete. Verdict: **pass**.

<picture><source media="(prefers-color-scheme: dark)" srcset="figures/class-OrdinalAdjCatLogitRegr-dark.png"><img alt="OrdinalAdjCatLogitRegr convergence of the error with n" src="figures/class-OrdinalAdjCatLogitRegr.png"></picture>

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
| rand | size | not applicable |
| score | size | slower |
| wald | size | slower |

Null effect: 978 cells (0 failing). Size, coverage and bias / SD against the level each is held to.

| design | n | formula | procedure | size | coverage | bias / SD | size level | coverage level | verdict |
|---|---|---|---|---|---|---|---|---|---|
| Fixed:Bernoulli | 50 | `~.` | gradient | 0.079 | 0.921 | -0.014 | 0.1 | 0.9 | ok |
| Fixed:Bernoulli | 200 | `~.` | gradient | 0.067 | 0.933 | 0.023 | 0.0625 | 0.938 | ok |
| Fixed:Bernoulli | 1000 | `~.` | gradient | 0.048 | 0.952 | -0.045 | 0.0525 | 0.948 | ok |
| Fixed:Bernoulli | 50 | `~.` | lik_ratio | 0.047 | 0.941 | -0.014 | 0.1 | 0.9 | ok |
| Fixed:Bernoulli | 200 | `~.` | lik_ratio | 0.058 | 0.942 | 0.023 | 0.0625 | 0.938 | ok |
| Fixed:Bernoulli | 1000 | `~.` | lik_ratio | 0.048 | 0.952 | -0.045 | 0.0525 | 0.948 | ok |
| Fixed:Bernoulli | 50 | `~.` | rand | 0.047 |  | -0.014 | 0.05 | 0.95 | ok |
| Fixed:Bernoulli | 200 | `~.` | rand | 0.055 |  | 0.023 | 0.05 | 0.95 | ok |
| Fixed:Bernoulli | 1000 | `~.` | rand | 0.05 |  | -0.045 | 0.05 | 0.95 | ok |
| Fixed:Bernoulli | 50 | `~.` | score | 0.038 | 0.962 | -0.014 | 0.1 | 0.9 | ok |
| Fixed:Bernoulli | 200 | `~.` | score | 0.057 | 0.943 | 0.023 | 0.0625 | 0.938 | ok |
| Fixed:Bernoulli | 1000 | `~.` | score | 0.048 | 0.952 | -0.045 | 0.0525 | 0.948 | ok |
| Fixed:Bernoulli | 50 | `~.` | wald | 0.038 | 0.962 | -0.014 | 0.1 | 0.9 | ok |
| Fixed:Bernoulli | 200 | `~.` | wald | 0.055 | 0.945 | 0.023 | 0.0625 | 0.938 | ok |
| Fixed:Bernoulli | 1000 | `~.` | wald | 0.047 | 0.953 | -0.045 | 0.0525 | 0.948 | ok |
| Fixed:Bernoulli | 50 | `~1` | gradient | 0.057 | 0.943 | -0.016 | 0.1 | 0.9 | ok |
| Fixed:Bernoulli | 200 | `~1` | gradient | 0.05 | 0.95 | 0.031 | 0.0625 | 0.938 | ok |
| Fixed:Bernoulli | 1000 | `~1` | gradient | 0.05 | 0.95 | -0.056 | 0.0525 | 0.948 | ok |
| Fixed:Bernoulli | 50 | `~1` | lik_ratio | 0.045 | 0.958 | -0.016 | 0.1 | 0.9 | ok |
| Fixed:Bernoulli | 200 | `~1` | lik_ratio | 0.049 | 0.951 | 0.031 | 0.0625 | 0.938 | ok |
| Fixed:Bernoulli | 1000 | `~1` | lik_ratio | 0.049 | 0.951 | -0.056 | 0.0525 | 0.948 | ok |
| Fixed:Bernoulli | 50 | `~1` | rand | 0.046 |  | -0.016 | 0.05 | 0.95 | ok |
| Fixed:Bernoulli | 200 | `~1` | rand | 0.052 |  | 0.031 | 0.05 | 0.95 | ok |
| Fixed:Bernoulli | 1000 | `~1` | rand | 0.042 |  | -0.056 | 0.05 | 0.95 | ok |
| Fixed:Bernoulli | 50 | `~1` | score | 0.044 | 0.956 | -0.016 | 0.1 | 0.9 | ok |
| Fixed:Bernoulli | 200 | `~1` | score | 0.049 | 0.951 | 0.031 | 0.0625 | 0.938 | ok |
| Fixed:Bernoulli | 1000 | `~1` | score | 0.049 | 0.951 | -0.056 | 0.0525 | 0.948 | ok |
| Fixed:Bernoulli | 50 | `~1` | wald | 0.037 | 0.963 | -0.016 | 0.1 | 0.9 | ok |
| Fixed:Bernoulli | 200 | `~1` | wald | 0.048 | 0.952 | 0.031 | 0.0625 | 0.938 | ok |
| Fixed:Bernoulli | 1000 | `~1` | wald | 0.048 | 0.952 | -0.056 | 0.0525 | 0.948 | ok |
| Fixed:Bernoulli@0.2 | 50 | `~.` | gradient | 0.093 | 0.908 | -0.011 | 0.1 | 0.9 | ok |
| Fixed:Bernoulli@0.2 | 200 | `~.` | gradient | 0.058 | 0.942 | 0.042 | 0.1 | 0.9 | ok |
| Fixed:Bernoulli@0.2 | 1000 | `~.` | gradient | 0.056 | 0.944 | 0.025 | 0.0625 | 0.938 | ok |
| Fixed:Bernoulli@0.2 | 50 | `~.` | lik_ratio | 0.047 | 0.947 | -0.011 | 0.1 | 0.9 | ok |
| Fixed:Bernoulli@0.2 | 200 | `~.` | lik_ratio | 0.056 | 0.944 | 0.042 | 0.1 | 0.9 | ok |
| Fixed:Bernoulli@0.2 | 1000 | `~.` | lik_ratio | 0.05 | 0.95 | 0.025 | 0.0625 | 0.938 | ok |
| Fixed:Bernoulli@0.2 | 50 | `~.` | rand | 0.046 |  | -0.011 | 0.05 | 0.95 | ok |
| Fixed:Bernoulli@0.2 | 200 | `~.` | rand | 0.051 |  | 0.042 | 0.05 | 0.95 | ok |
| Fixed:Bernoulli@0.2 | 1000 | `~.` | rand | 0.051 |  | 0.025 | 0.05 | 0.95 | ok |
| Fixed:Bernoulli@0.2 | 50 | `~.` | score | 0.039 | 0.96 | -0.011 | 0.1 | 0.9 | ok |
| Fixed:Bernoulli@0.2 | 200 | `~.` | score | 0.053 | 0.947 | 0.042 | 0.1 | 0.9 | ok |
| Fixed:Bernoulli@0.2 | 1000 | `~.` | score | 0.05 | 0.95 | 0.025 | 0.0625 | 0.938 | ok |
| Fixed:Bernoulli@0.2 | 50 | `~.` | wald | 0.051 | 0.949 | -0.011 | 0.1 | 0.9 | ok |
| Fixed:Bernoulli@0.2 | 200 | `~.` | wald | 0.057 | 0.943 | 0.042 | 0.1 | 0.9 | ok |
| Fixed:Bernoulli@0.2 | 1000 | `~.` | wald | 0.049 | 0.951 | 0.025 | 0.0625 | 0.938 | ok |
| Fixed:Bernoulli@0.2 | 50 | `~1` | gradient | 0.071 | 0.93 | -0.0096 | 0.1 | 0.9 | ok |
| Fixed:Bernoulli@0.2 | 200 | `~1` | gradient | 0.053 | 0.947 | 0.033 | 0.1 | 0.9 | ok |
| Fixed:Bernoulli@0.2 | 1000 | `~1` | gradient | 0.049 | 0.951 | 0.033 | 0.0625 | 0.938 | ok |
| Fixed:Bernoulli@0.2 | 50 | `~1` | lik_ratio | 0.043 | 0.97 | -0.0096 | 0.1 | 0.9 | ok |
| Fixed:Bernoulli@0.2 | 200 | `~1` | lik_ratio | 0.051 | 0.949 | 0.033 | 0.1 | 0.9 | ok |
| Fixed:Bernoulli@0.2 | 1000 | `~1` | lik_ratio | 0.047 | 0.953 | 0.033 | 0.0625 | 0.938 | ok |
| Fixed:Bernoulli@0.2 | 50 | `~1` | rand | 0.043 |  | -0.0096 | 0.05 | 0.95 | ok |
| Fixed:Bernoulli@0.2 | 200 | `~1` | rand | 0.046 |  | 0.033 | 0.05 | 0.95 | ok |
| Fixed:Bernoulli@0.2 | 1000 | `~1` | rand | 0.047 |  | 0.033 | 0.05 | 0.95 | ok |
| Fixed:Bernoulli@0.2 | 50 | `~1` | score | 0.033 | 0.976 | -0.0096 | 0.1 | 0.9 | ok |
| Fixed:Bernoulli@0.2 | 200 | `~1` | score | 0.048 | 0.952 | 0.033 | 0.1 | 0.9 | ok |
| Fixed:Bernoulli@0.2 | 1000 | `~1` | score | 0.047 | 0.953 | 0.033 | 0.0625 | 0.938 | ok |
| Fixed:Bernoulli@0.2 | 50 | `~1` | wald | 0.036 | 0.964 | -0.0096 | 0.1 | 0.9 | ok |
| Fixed:Bernoulli@0.2 | 200 | `~1` | wald | 0.05 | 0.95 | 0.033 | 0.1 | 0.9 | ok |
| Fixed:Bernoulli@0.2 | 1000 | `~1` | wald | 0.044 | 0.956 | 0.033 | 0.0625 | 0.938 | ok |
| Fixed:BinaryMatch | 50 | `~.` | gradient | 0.099 | 0.901 | 0.013 | 0.1 | 0.9 | ok |
| Fixed:BinaryMatch | 200 | `~.` | gradient | 0.054 | 0.946 | 0.032 | 0.0625 | 0.938 | ok |
| Fixed:BinaryMatch | 1000 | `~.` | gradient | 0.065 | 0.935 | 0.0034 | 0.0525 | 0.948 | ok |
| Fixed:BinaryMatch | 50 | `~.` | lik_ratio | 0.056 | 0.936 | 0.013 | 0.1 | 0.9 | ok |
| Fixed:BinaryMatch | 200 | `~.` | lik_ratio | 0.046 | 0.954 | 0.032 | 0.0625 | 0.938 | ok |
| Fixed:BinaryMatch | 1000 | `~.` | lik_ratio | 0.064 | 0.936 | 0.0034 | 0.0525 | 0.948 | ok |
| Fixed:BinaryMatch | 50 | `~.` | rand | 0.059 |  | 0.013 | 0.05 | 0.95 | ok |
| Fixed:BinaryMatch | 200 | `~.` | rand | 0.055 |  | 0.032 | 0.05 | 0.95 | ok |
| Fixed:BinaryMatch | 1000 | `~.` | rand | 0.059 |  | 0.0034 | 0.05 | 0.95 | ok |
| Fixed:BinaryMatch | 50 | `~.` | score | 0.052 | 0.948 | 0.013 | 0.1 | 0.9 | ok |
| Fixed:BinaryMatch | 200 | `~.` | score | 0.045 | 0.955 | 0.032 | 0.0625 | 0.938 | ok |
| Fixed:BinaryMatch | 1000 | `~.` | score | 0.064 | 0.936 | 0.0034 | 0.0525 | 0.948 | ok |
| Fixed:BinaryMatch | 50 | `~.` | wald | 0.028 | 0.972 | 0.013 | 0.1 | 0.9 | ok |
| Fixed:BinaryMatch | 200 | `~.` | wald | 0.044 | 0.956 | 0.032 | 0.0625 | 0.938 | ok |
| Fixed:BinaryMatch | 1000 | `~.` | wald | 0.06 | 0.94 | 0.0034 | 0.0525 | 0.948 | ok |
| Fixed:BinaryMatch | 50 | `~1` | gradient | 0.047 | 0.953 | -0.0037 | 0.1 | 0.9 | ok |
| Fixed:BinaryMatch | 200 | `~1` | gradient | 0.034 | 0.966 | 0.028 | 0.0625 | 0.938 | ok |
| Fixed:BinaryMatch | 1000 | `~1` | gradient | 0.034 | 0.966 | -0.0011 | 0.0525 | 0.948 | ok |
| Fixed:BinaryMatch | 50 | `~1` | lik_ratio | 0.035 | 0.965 | -0.0037 | 0.1 | 0.9 | ok |
| Fixed:BinaryMatch | 200 | `~1` | lik_ratio | 0.031 | 0.969 | 0.028 | 0.0625 | 0.938 | ok |
| Fixed:BinaryMatch | 1000 | `~1` | lik_ratio | 0.034 | 0.966 | -0.0011 | 0.0525 | 0.948 | ok |
| Fixed:BinaryMatch | 50 | `~1` | rand | 0.042 |  | -0.0037 | 0.05 | 0.95 | ok |
| Fixed:BinaryMatch | 200 | `~1` | rand | 0.049 |  | 0.028 | 0.05 | 0.95 | ok |
| Fixed:BinaryMatch | 1000 | `~1` | rand | 0.056 |  | -0.0011 | 0.05 | 0.95 | ok |
| Fixed:BinaryMatch | 50 | `~1` | score | 0.029 | 0.971 | -0.0037 | 0.1 | 0.9 | ok |
| Fixed:BinaryMatch | 200 | `~1` | score | 0.031 | 0.969 | 0.028 | 0.0625 | 0.938 | ok |
| Fixed:BinaryMatch | 1000 | `~1` | score | 0.034 | 0.966 | -0.0011 | 0.0525 | 0.948 | ok |
| Fixed:BinaryMatch | 50 | `~1` | wald | 0.038 | 0.962 | -0.0037 | 0.1 | 0.9 | ok |
| Fixed:BinaryMatch | 200 | `~1` | wald | 0.046 | 0.954 | 0.028 | 0.0625 | 0.938 | ok |
| Fixed:BinaryMatch | 1000 | `~1` | wald | 0.065 | 0.935 | -0.0011 | 0.0525 | 0.948 | ok |
| Fixed:Blocking | 50 | `~.` | gradient | 0.077 | 0.923 | -0.02 | 0.1 | 0.9 | ok |
| Fixed:Blocking | 200 | `~.` | gradient | 0.059 | 0.941 | 0.0017 | 0.0625 | 0.938 | ok |
| Fixed:Blocking | 1000 | `~.` | gradient | 0.042 | 0.958 | -0.03 | 0.0525 | 0.948 | ok |
| Fixed:Blocking | 50 | `~.` | lik_ratio | 0.044 | 0.946 | -0.02 | 0.1 | 0.9 | ok |
| Fixed:Blocking | 200 | `~.` | lik_ratio | 0.051 | 0.949 | 0.0017 | 0.0625 | 0.938 | ok |
| Fixed:Blocking | 1000 | `~.` | lik_ratio | 0.039 | 0.961 | -0.03 | 0.0525 | 0.948 | ok |
| Fixed:Blocking | 50 | `~.` | rand | 0.046 |  | -0.02 | 0.05 | 0.95 | ok |
| Fixed:Blocking | 200 | `~.` | rand | 0.05 |  | 0.0017 | 0.05 | 0.95 | ok |
| Fixed:Blocking | 1000 | `~.` | rand | 0.038 |  | -0.03 | 0.05 | 0.95 | ok |
| Fixed:Blocking | 50 | `~.` | score | 0.039 | 0.961 | -0.02 | 0.1 | 0.9 | ok |
| Fixed:Blocking | 200 | `~.` | score | 0.049 | 0.951 | 0.0017 | 0.0625 | 0.938 | ok |
| Fixed:Blocking | 1000 | `~.` | score | 0.039 | 0.961 | -0.03 | 0.0525 | 0.948 | ok |
| Fixed:Blocking | 50 | `~.` | wald | 0.033 | 0.967 | -0.02 | 0.1 | 0.9 | ok |
| Fixed:Blocking | 200 | `~.` | wald | 0.048 | 0.952 | 0.0017 | 0.0625 | 0.938 | ok |
| Fixed:Blocking | 1000 | `~.` | wald | 0.039 | 0.961 | -0.03 | 0.0525 | 0.948 | ok |
| Fixed:Blocking | 50 | `~1` | gradient | 0.056 | 0.944 | -0.011 | 0.1 | 0.9 | ok |
| Fixed:Blocking | 200 | `~1` | gradient | 0.044 | 0.956 | 0.015 | 0.0625 | 0.938 | ok |
| Fixed:Blocking | 1000 | `~1` | gradient | 0.038 | 0.962 | -0.045 | 0.0525 | 0.948 | ok |
| Fixed:Blocking | 50 | `~1` | lik_ratio | 0.041 | 0.959 | -0.011 | 0.1 | 0.9 | ok |
| Fixed:Blocking | 200 | `~1` | lik_ratio | 0.042 | 0.958 | 0.015 | 0.0625 | 0.938 | ok |
| Fixed:Blocking | 1000 | `~1` | lik_ratio | 0.037 | 0.963 | -0.045 | 0.0525 | 0.948 | ok |
| Fixed:Blocking | 50 | `~1` | rand | 0.045 |  | -0.011 | 0.05 | 0.95 | ok |
| Fixed:Blocking | 200 | `~1` | rand | 0.039 |  | 0.015 | 0.05 | 0.95 | ok |
| Fixed:Blocking | 1000 | `~1` | rand | 0.043 |  | -0.045 | 0.05 | 0.95 | ok |
| Fixed:Blocking | 50 | `~1` | score | 0.04 | 0.96 | -0.011 | 0.1 | 0.9 | ok |
| Fixed:Blocking | 200 | `~1` | score | 0.04 | 0.96 | 0.015 | 0.0625 | 0.938 | ok |
| Fixed:Blocking | 1000 | `~1` | score | 0.037 | 0.963 | -0.045 | 0.0525 | 0.948 | ok |
| Fixed:Blocking | 50 | `~1` | wald | 0.037 | 0.963 | -0.011 | 0.1 | 0.9 | ok |
| Fixed:Blocking | 200 | `~1` | wald | 0.04 | 0.96 | 0.015 | 0.0625 | 0.938 | ok |
| Fixed:Blocking | 1000 | `~1` | wald | 0.036 | 0.964 | -0.045 | 0.0525 | 0.948 | ok |
| Fixed:Blocking@0.2 | 50 | `~.` | gradient | 0.073 | 0.927 | 0.012 | 0.1 | 0.9 | ok |
| Fixed:Blocking@0.2 | 200 | `~.` | gradient | 0.056 | 0.944 | -0.049 | 0.1 | 0.9 | ok |
| Fixed:Blocking@0.2 | 1000 | `~.` | gradient | 0.059 | 0.941 | 0.0096 | 0.0625 | 0.938 | ok |
| Fixed:Blocking@0.2 | 50 | `~.` | lik_ratio | 0.046 | 0.953 | 0.012 | 0.1 | 0.9 | ok |
| Fixed:Blocking@0.2 | 200 | `~.` | lik_ratio | 0.048 | 0.952 | -0.049 | 0.1 | 0.9 | ok |
| Fixed:Blocking@0.2 | 1000 | `~.` | lik_ratio | 0.057 | 0.943 | 0.0096 | 0.0625 | 0.938 | ok |
| Fixed:Blocking@0.2 | 50 | `~.` | rand | 0.04 |  | 0.012 | 0.05 | 0.95 | ok |
| Fixed:Blocking@0.2 | 200 | `~.` | rand | 0.049 |  | -0.049 | 0.05 | 0.95 | ok |
| Fixed:Blocking@0.2 | 1000 | `~.` | rand | 0.053 |  | 0.0096 | 0.05 | 0.95 | ok |
| Fixed:Blocking@0.2 | 50 | `~.` | score | 0.041 | 0.959 | 0.012 | 0.1 | 0.9 | ok |
| Fixed:Blocking@0.2 | 200 | `~.` | score | 0.048 | 0.952 | -0.049 | 0.1 | 0.9 | ok |
| Fixed:Blocking@0.2 | 1000 | `~.` | score | 0.055 | 0.945 | 0.0096 | 0.0625 | 0.938 | ok |
| Fixed:Blocking@0.2 | 50 | `~.` | wald | 0.045 | 0.955 | 0.012 | 0.1 | 0.9 | ok |
| Fixed:Blocking@0.2 | 200 | `~.` | wald | 0.048 | 0.952 | -0.049 | 0.1 | 0.9 | ok |
| Fixed:Blocking@0.2 | 1000 | `~.` | wald | 0.055 | 0.945 | 0.0096 | 0.0625 | 0.938 | ok |
| Fixed:Blocking@0.2 | 50 | `~1` | gradient | 0.053 | 0.947 | 0.035 | 0.1 | 0.9 | ok |
| Fixed:Blocking@0.2 | 200 | `~1` | gradient | 0.053 | 0.947 | -0.035 | 0.1 | 0.9 | ok |
| Fixed:Blocking@0.2 | 1000 | `~1` | gradient | 0.051 | 0.949 | -0.014 | 0.0625 | 0.938 | ok |
| Fixed:Blocking@0.2 | 50 | `~1` | lik_ratio | 0.04 | 0.966 | 0.035 | 0.1 | 0.9 | ok |
| Fixed:Blocking@0.2 | 200 | `~1` | lik_ratio | 0.051 | 0.949 | -0.035 | 0.1 | 0.9 | ok |
| Fixed:Blocking@0.2 | 1000 | `~1` | lik_ratio | 0.053 | 0.947 | -0.014 | 0.0625 | 0.938 | ok |
| Fixed:Blocking@0.2 | 50 | `~1` | rand | 0.041 |  | 0.035 | 0.05 | 0.95 | ok |
| Fixed:Blocking@0.2 | 200 | `~1` | rand | 0.051 |  | -0.035 | 0.05 | 0.95 | ok |
| Fixed:Blocking@0.2 | 1000 | `~1` | rand | 0.052 |  | -0.014 | 0.05 | 0.95 | ok |
| Fixed:Blocking@0.2 | 50 | `~1` | score | 0.035 | 0.97 | 0.035 | 0.1 | 0.9 | ok |
| Fixed:Blocking@0.2 | 200 | `~1` | score | 0.049 | 0.951 | -0.035 | 0.1 | 0.9 | ok |
| Fixed:Blocking@0.2 | 1000 | `~1` | score | 0.051 | 0.949 | -0.014 | 0.0625 | 0.938 | ok |
| Fixed:Blocking@0.2 | 50 | `~1` | wald | 0.035 | 0.965 | 0.035 | 0.1 | 0.9 | ok |
| Fixed:Blocking@0.2 | 200 | `~1` | wald | 0.048 | 0.952 | -0.035 | 0.1 | 0.9 | ok |
| Fixed:Blocking@0.2 | 1000 | `~1` | wald | 0.051 | 0.949 | -0.014 | 0.0625 | 0.938 | ok |
| Fixed:Greedy | 50 | `~.` | gradient | 0.069 | 0.931 | 0.0077 | 0.1 | 0.9 | ok |
| Fixed:Greedy | 200 | `~.` | gradient | 0.057 | 0.943 | -0.048 | 0.0625 | 0.938 | ok |
| Fixed:Greedy | 1000 | `~.` | gradient | 0.055 | 0.945 | -0.02 | 0.0525 | 0.948 | ok |
| Fixed:Greedy | 50 | `~.` | lik_ratio | 0.045 | 0.948 | 0.0077 | 0.1 | 0.9 | ok |
| Fixed:Greedy | 200 | `~.` | lik_ratio | 0.05 | 0.95 | -0.048 | 0.0625 | 0.938 | ok |
| Fixed:Greedy | 1000 | `~.` | lik_ratio | 0.055 | 0.945 | -0.02 | 0.0525 | 0.948 | ok |
| Fixed:Greedy | 50 | `~.` | rand | 0.046 |  | 0.0077 | 0.05 | 0.95 | ok |
| Fixed:Greedy | 200 | `~.` | rand | 0.047 |  | -0.048 | 0.05 | 0.95 | ok |
| Fixed:Greedy | 1000 | `~.` | rand | 0.056 |  | -0.02 | 0.05 | 0.95 | ok |
| Fixed:Greedy | 50 | `~.` | score | 0.044 | 0.955 | 0.0077 | 0.1 | 0.9 | ok |
| Fixed:Greedy | 200 | `~.` | score | 0.05 | 0.95 | -0.048 | 0.0625 | 0.938 | ok |
| Fixed:Greedy | 1000 | `~.` | score | 0.055 | 0.945 | -0.02 | 0.0525 | 0.948 | ok |
| Fixed:Greedy | 50 | `~.` | wald | 0.04 | 0.96 | 0.0077 | 0.1 | 0.9 | ok |
| Fixed:Greedy | 200 | `~.` | wald | 0.049 | 0.951 | -0.048 | 0.0625 | 0.938 | ok |
| Fixed:Greedy | 1000 | `~.` | wald | 0.055 | 0.945 | -0.02 | 0.0525 | 0.948 | ok |
| Fixed:Greedy | 50 | `~1` | gradient | 0.036 | 0.964 | 0.0053 | 0.1 | 0.9 | ok |
| Fixed:Greedy | 200 | `~1` | gradient | 0.029 | 0.971 | -0.048 | 0.0625 | 0.938 | ok |
| Fixed:Greedy | 1000 | `~1` | gradient | 0.033 | 0.967 | -0.022 | 0.0525 | 0.948 | ok |
| Fixed:Greedy | 50 | `~1` | lik_ratio | 0.028 | 0.974 | 0.0053 | 0.1 | 0.9 | ok |
| Fixed:Greedy | 200 | `~1` | lik_ratio | 0.026 | 0.974 | -0.048 | 0.0625 | 0.938 | ok |
| Fixed:Greedy | 1000 | `~1` | lik_ratio | 0.033 | 0.967 | -0.022 | 0.0525 | 0.948 | ok |
| Fixed:Greedy | 50 | `~1` | rand | 0.032 |  | 0.0053 | 0.05 | 0.95 | ok |
| Fixed:Greedy | 200 | `~1` | rand | 0.036 |  | -0.048 | 0.05 | 0.95 | ok |
| Fixed:Greedy | 1000 | `~1` | rand | 0.052 |  | -0.022 | 0.05 | 0.95 | ok |
| Fixed:Greedy | 50 | `~1` | score | 0.025 | 0.975 | 0.0053 | 0.1 | 0.9 | ok |
| Fixed:Greedy | 200 | `~1` | score | 0.026 | 0.974 | -0.048 | 0.0625 | 0.938 | ok |
| Fixed:Greedy | 1000 | `~1` | score | 0.033 | 0.967 | -0.022 | 0.0525 | 0.948 | ok |
| Fixed:Greedy | 50 | `~1` | wald | 0.021 | 0.979 | 0.0053 | 0.1 | 0.9 | ok |
| Fixed:Greedy | 200 | `~1` | wald | 0.026 | 0.974 | -0.048 | 0.0625 | 0.938 | ok |
| Fixed:Greedy | 1000 | `~1` | wald | 0.032 | 0.968 | -0.022 | 0.0525 | 0.948 | ok |
| Fixed:Greedy@0.2 | 50 | `~.` | gradient | 0.076 | 0.924 | 0.022 | 0.1 | 0.9 | ok |
| Fixed:Greedy@0.2 | 200 | `~.` | gradient | 0.048 | 0.952 | 0.025 | 0.1 | 0.9 | ok |
| Fixed:Greedy@0.2 | 1000 | `~.` | gradient | 0.052 | 0.948 | -0.018 | 0.0625 | 0.938 | ok |
| Fixed:Greedy@0.2 | 50 | `~.` | lik_ratio | 0.043 | 0.952 | 0.022 | 0.1 | 0.9 | ok |
| Fixed:Greedy@0.2 | 200 | `~.` | lik_ratio | 0.046 | 0.954 | 0.025 | 0.1 | 0.9 | ok |
| Fixed:Greedy@0.2 | 1000 | `~.` | lik_ratio | 0.05 | 0.95 | -0.018 | 0.0625 | 0.938 | ok |
| Fixed:Greedy@0.2 | 50 | `~.` | rand | 0.047 |  | 0.022 | 0.05 | 0.95 | ok |
| Fixed:Greedy@0.2 | 200 | `~.` | rand | 0.044 |  | 0.025 | 0.05 | 0.95 | ok |
| Fixed:Greedy@0.2 | 1000 | `~.` | rand | 0.047 |  | -0.018 | 0.05 | 0.95 | ok |
| Fixed:Greedy@0.2 | 50 | `~.` | score | 0.035 | 0.965 | 0.022 | 0.1 | 0.9 | ok |
| Fixed:Greedy@0.2 | 200 | `~.` | score | 0.045 | 0.955 | 0.025 | 0.1 | 0.9 | ok |
| Fixed:Greedy@0.2 | 1000 | `~.` | score | 0.051 | 0.949 | -0.018 | 0.0625 | 0.938 | ok |
| Fixed:Greedy@0.2 | 50 | `~.` | wald | 0.041 | 0.959 | 0.022 | 0.1 | 0.9 | ok |
| Fixed:Greedy@0.2 | 200 | `~.` | wald | 0.042 | 0.958 | 0.025 | 0.1 | 0.9 | ok |
| Fixed:Greedy@0.2 | 1000 | `~.` | wald | 0.049 | 0.951 | -0.018 | 0.0625 | 0.938 | ok |
| Fixed:Greedy@0.2 | 50 | `~1` | gradient | 0.035 | 0.965 | 0.038 | 0.1 | 0.9 | ok |
| Fixed:Greedy@0.2 | 200 | `~1` | gradient | 0.032 | 0.968 | 0.022 | 0.1 | 0.9 | ok |
| Fixed:Greedy@0.2 | 1000 | `~1` | gradient | 0.027 | 0.973 | -0.021 | 0.0625 | 0.938 | ok |
| Fixed:Greedy@0.2 | 50 | `~1` | lik_ratio | 0.023 | 0.985 | 0.038 | 0.1 | 0.9 | ok |
| Fixed:Greedy@0.2 | 200 | `~1` | lik_ratio | 0.026 | 0.974 | 0.022 | 0.1 | 0.9 | ok |
| Fixed:Greedy@0.2 | 1000 | `~1` | lik_ratio | 0.028 | 0.972 | -0.021 | 0.0625 | 0.938 | ok |
| Fixed:Greedy@0.2 | 50 | `~1` | rand | 0.028 |  | 0.038 | 0.05 | 0.95 | ok |
| Fixed:Greedy@0.2 | 200 | `~1` | rand | 0.04 |  | 0.022 | 0.05 | 0.95 | ok |
| Fixed:Greedy@0.2 | 1000 | `~1` | rand | 0.045 |  | -0.021 | 0.05 | 0.95 | ok |
| Fixed:Greedy@0.2 | 50 | `~1` | score | 0.018 | 0.988 | 0.038 | 0.1 | 0.9 | ok |
| Fixed:Greedy@0.2 | 200 | `~1` | score | 0.026 | 0.974 | 0.022 | 0.1 | 0.9 | ok |
| Fixed:Greedy@0.2 | 1000 | `~1` | score | 0.027 | 0.973 | -0.021 | 0.0625 | 0.938 | ok |
| Fixed:Greedy@0.2 | 50 | `~1` | wald | 0.017 | 0.983 | 0.038 | 0.1 | 0.9 | ok |
| Fixed:Greedy@0.2 | 200 | `~1` | wald | 0.025 | 0.975 | 0.022 | 0.1 | 0.9 | ok |
| Fixed:Greedy@0.2 | 1000 | `~1` | wald | 0.021 | 0.979 | -0.021 | 0.0625 | 0.938 | ok |
| Fixed:GreedyDOptimal | 50 | `~.` | gradient | 0.069 | 0.931 | 0.0077 | 0.1 | 0.9 | ok |
| Fixed:GreedyDOptimal | 200 | `~.` | gradient | 0.056 | 0.944 | -0.048 | 0.0625 | 0.938 | ok |
| Fixed:GreedyDOptimal | 1000 | `~.` | gradient | 0.048 | 0.952 | -0.018 | 0.0525 | 0.948 | ok |
| Fixed:GreedyDOptimal | 50 | `~.` | lik_ratio | 0.045 | 0.948 | 0.0077 | 0.1 | 0.9 | ok |
| Fixed:GreedyDOptimal | 200 | `~.` | lik_ratio | 0.05 | 0.95 | -0.048 | 0.0625 | 0.938 | ok |
| Fixed:GreedyDOptimal | 1000 | `~.` | lik_ratio | 0.047 | 0.953 | -0.018 | 0.0525 | 0.948 | ok |
| Fixed:GreedyDOptimal | 50 | `~.` | rand | 0.046 |  | 0.0077 | 0.05 | 0.95 | ok |
| Fixed:GreedyDOptimal | 200 | `~.` | rand | 0.046 |  | -0.048 | 0.05 | 0.95 | ok |
| Fixed:GreedyDOptimal | 1000 | `~.` | rand | 0.051 |  | -0.018 | 0.05 | 0.95 | ok |
| Fixed:GreedyDOptimal | 50 | `~.` | score | 0.044 | 0.955 | 0.0077 | 0.1 | 0.9 | ok |
| Fixed:GreedyDOptimal | 200 | `~.` | score | 0.05 | 0.95 | -0.048 | 0.0625 | 0.938 | ok |
| Fixed:GreedyDOptimal | 1000 | `~.` | score | 0.047 | 0.953 | -0.018 | 0.0525 | 0.948 | ok |
| Fixed:GreedyDOptimal | 50 | `~.` | wald | 0.04 | 0.96 | 0.0077 | 0.1 | 0.9 | ok |
| Fixed:GreedyDOptimal | 200 | `~.` | wald | 0.049 | 0.951 | -0.048 | 0.0625 | 0.938 | ok |
| Fixed:GreedyDOptimal | 1000 | `~.` | wald | 0.047 | 0.953 | -0.018 | 0.0525 | 0.948 | ok |
| Fixed:GreedyDOptimal | 50 | `~1` | gradient | 0.036 | 0.964 | 0.0053 | 0.1 | 0.9 | ok |
| Fixed:GreedyDOptimal | 200 | `~1` | gradient | 0.029 | 0.971 | -0.047 | 0.0625 | 0.938 | ok |
| Fixed:GreedyDOptimal | 1000 | `~1` | gradient | 0.032 | 0.968 | -0.019 | 0.0525 | 0.948 | ok |
| Fixed:GreedyDOptimal | 50 | `~1` | lik_ratio | 0.028 | 0.974 | 0.0053 | 0.1 | 0.9 | ok |
| Fixed:GreedyDOptimal | 200 | `~1` | lik_ratio | 0.026 | 0.974 | -0.047 | 0.0625 | 0.938 | ok |
| Fixed:GreedyDOptimal | 1000 | `~1` | lik_ratio | 0.032 | 0.968 | -0.019 | 0.0525 | 0.948 | ok |
| Fixed:GreedyDOptimal | 50 | `~1` | rand | 0.032 |  | 0.0053 | 0.05 | 0.95 | ok |
| Fixed:GreedyDOptimal | 200 | `~1` | rand | 0.036 |  | -0.047 | 0.05 | 0.95 | ok |
| Fixed:GreedyDOptimal | 1000 | `~1` | rand | 0.048 |  | -0.019 | 0.05 | 0.95 | ok |
| Fixed:GreedyDOptimal | 50 | `~1` | score | 0.025 | 0.975 | 0.0053 | 0.1 | 0.9 | ok |
| Fixed:GreedyDOptimal | 200 | `~1` | score | 0.026 | 0.974 | -0.047 | 0.0625 | 0.938 | ok |
| Fixed:GreedyDOptimal | 1000 | `~1` | score | 0.032 | 0.968 | -0.019 | 0.0525 | 0.948 | ok |
| Fixed:GreedyDOptimal | 50 | `~1` | wald | 0.021 | 0.979 | 0.0053 | 0.1 | 0.9 | ok |
| Fixed:GreedyDOptimal | 200 | `~1` | wald | 0.026 | 0.974 | -0.047 | 0.0625 | 0.938 | ok |
| Fixed:GreedyDOptimal | 1000 | `~1` | wald | 0.031 | 0.969 | -0.019 | 0.0525 | 0.948 | ok |
| Fixed:GreedyDOptimal@0.2 | 50 | `~.` | gradient | 0.076 | 0.924 | 0.022 | 0.1 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 200 | `~.` | gradient | 0.048 | 0.952 | 0.025 | 0.1 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 1000 | `~.` | gradient | 0.051 | 0.949 | -0.0088 | 0.0625 | 0.938 | ok |
| Fixed:GreedyDOptimal@0.2 | 50 | `~.` | lik_ratio | 0.043 | 0.952 | 0.022 | 0.1 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 200 | `~.` | lik_ratio | 0.046 | 0.954 | 0.025 | 0.1 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 1000 | `~.` | lik_ratio | 0.048 | 0.952 | -0.0088 | 0.0625 | 0.938 | ok |
| Fixed:GreedyDOptimal@0.2 | 50 | `~.` | rand | 0.047 |  | 0.022 | 0.05 | 0.95 | ok |
| Fixed:GreedyDOptimal@0.2 | 200 | `~.` | rand | 0.044 |  | 0.025 | 0.05 | 0.95 | ok |
| Fixed:GreedyDOptimal@0.2 | 1000 | `~.` | rand | 0.038 |  | -0.0088 | 0.05 | 0.95 | ok |
| Fixed:GreedyDOptimal@0.2 | 50 | `~.` | score | 0.035 | 0.965 | 0.022 | 0.1 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 200 | `~.` | score | 0.045 | 0.955 | 0.025 | 0.1 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 1000 | `~.` | score | 0.048 | 0.952 | -0.0088 | 0.0625 | 0.938 | ok |
| Fixed:GreedyDOptimal@0.2 | 50 | `~.` | wald | 0.041 | 0.959 | 0.022 | 0.1 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 200 | `~.` | wald | 0.042 | 0.958 | 0.025 | 0.1 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 1000 | `~.` | wald | 0.044 | 0.956 | -0.0088 | 0.0625 | 0.938 | ok |
| Fixed:GreedyDOptimal@0.2 | 50 | `~1` | gradient | 0.035 | 0.965 | 0.038 | 0.1 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 200 | `~1` | gradient | 0.032 | 0.968 | 0.023 | 0.1 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 1000 | `~1` | gradient | 0.022 | 0.978 | -0.013 | 0.0625 | 0.938 | ok |
| Fixed:GreedyDOptimal@0.2 | 50 | `~1` | lik_ratio | 0.023 | 0.985 | 0.038 | 0.1 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 200 | `~1` | lik_ratio | 0.026 | 0.974 | 0.023 | 0.1 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 1000 | `~1` | lik_ratio | 0.023 | 0.977 | -0.013 | 0.0625 | 0.938 | ok |
| Fixed:GreedyDOptimal@0.2 | 50 | `~1` | rand | 0.028 |  | 0.038 | 0.05 | 0.95 | ok |
| Fixed:GreedyDOptimal@0.2 | 200 | `~1` | rand | 0.04 |  | 0.023 | 0.05 | 0.95 | ok |
| Fixed:GreedyDOptimal@0.2 | 1000 | `~1` | rand | 0.04 |  | -0.013 | 0.05 | 0.95 | ok |
| Fixed:GreedyDOptimal@0.2 | 50 | `~1` | score | 0.018 | 0.988 | 0.038 | 0.1 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 200 | `~1` | score | 0.026 | 0.974 | 0.023 | 0.1 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 1000 | `~1` | score | 0.023 | 0.977 | -0.013 | 0.0625 | 0.938 | ok |
| Fixed:GreedyDOptimal@0.2 | 50 | `~1` | wald | 0.017 | 0.983 | 0.038 | 0.1 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 200 | `~1` | wald | 0.025 | 0.975 | 0.023 | 0.1 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 1000 | `~1` | wald | 0.02 | 0.98 | -0.013 | 0.0625 | 0.938 | ok |
| Fixed:iBCRD | 50 | `~.` | gradient | 0.071 | 0.929 | 0.011 | 0.1 | 0.9 | ok |
| Fixed:iBCRD | 200 | `~.` | gradient | 0.047 | 0.953 | -0.0023 | 0.0625 | 0.938 | ok |
| Fixed:iBCRD | 1000 | `~.` | gradient | 0.062 | 0.938 | 0.022 | 0.0525 | 0.948 | ok |
| Fixed:iBCRD | 50 | `~.` | lik_ratio | 0.037 | 0.957 | 0.011 | 0.1 | 0.9 | ok |
| Fixed:iBCRD | 200 | `~.` | lik_ratio | 0.041 | 0.959 | -0.0023 | 0.0625 | 0.938 | ok |
| Fixed:iBCRD | 1000 | `~.` | lik_ratio | 0.06 | 0.94 | 0.022 | 0.0525 | 0.948 | ok |
| Fixed:iBCRD | 50 | `~.` | rand | 0.04 |  | 0.011 | 0.05 | 0.95 | ok |
| Fixed:iBCRD | 200 | `~.` | rand | 0.038 |  | -0.0023 | 0.05 | 0.95 | ok |
| Fixed:iBCRD | 1000 | `~.` | rand | 0.057 |  | 0.022 | 0.05 | 0.95 | ok |
| Fixed:iBCRD | 50 | `~.` | score | 0.035 | 0.965 | 0.011 | 0.1 | 0.9 | ok |
| Fixed:iBCRD | 200 | `~.` | score | 0.04 | 0.96 | -0.0023 | 0.0625 | 0.938 | ok |
| Fixed:iBCRD | 1000 | `~.` | score | 0.06 | 0.94 | 0.022 | 0.0525 | 0.948 | ok |
| Fixed:iBCRD | 50 | `~.` | wald | 0.033 | 0.967 | 0.011 | 0.1 | 0.9 | ok |
| Fixed:iBCRD | 200 | `~.` | wald | 0.035 | 0.965 | -0.0023 | 0.0625 | 0.938 | ok |
| Fixed:iBCRD | 1000 | `~.` | wald | 0.061 | 0.939 | 0.022 | 0.0525 | 0.948 | ok |
| Fixed:iBCRD | 50 | `~1` | gradient | 0.046 | 0.954 | 0.028 | 0.1 | 0.9 | ok |
| Fixed:iBCRD | 200 | `~1` | gradient | 0.041 | 0.959 | -0.014 | 0.0625 | 0.938 | ok |
| Fixed:iBCRD | 1000 | `~1` | gradient | 0.052 | 0.948 | 0.0028 | 0.0525 | 0.948 | ok |
| Fixed:iBCRD | 50 | `~1` | lik_ratio | 0.041 | 0.959 | 0.028 | 0.1 | 0.9 | ok |
| Fixed:iBCRD | 200 | `~1` | lik_ratio | 0.036 | 0.964 | -0.014 | 0.0625 | 0.938 | ok |
| Fixed:iBCRD | 1000 | `~1` | lik_ratio | 0.048 | 0.952 | 0.0028 | 0.0525 | 0.948 | ok |
| Fixed:iBCRD | 50 | `~1` | rand | 0.031 |  | 0.028 | 0.05 | 0.95 | ok |
| Fixed:iBCRD | 200 | `~1` | rand | 0.035 |  | -0.014 | 0.05 | 0.95 | ok |
| Fixed:iBCRD | 1000 | `~1` | rand | 0.041 |  | 0.0028 | 0.05 | 0.95 | ok |
| Fixed:iBCRD | 50 | `~1` | score | 0.039 | 0.961 | 0.028 | 0.1 | 0.9 | ok |
| Fixed:iBCRD | 200 | `~1` | score | 0.036 | 0.964 | -0.014 | 0.0625 | 0.938 | ok |
| Fixed:iBCRD | 1000 | `~1` | score | 0.048 | 0.952 | 0.0028 | 0.0525 | 0.948 | ok |
| Fixed:iBCRD | 50 | `~1` | wald | 0.029 | 0.971 | 0.028 | 0.1 | 0.9 | ok |
| Fixed:iBCRD | 200 | `~1` | wald | 0.036 | 0.964 | -0.014 | 0.0625 | 0.938 | ok |
| Fixed:iBCRD | 1000 | `~1` | wald | 0.047 | 0.953 | 0.0028 | 0.0525 | 0.948 | ok |
| Fixed:iBCRD@0.2 | 50 | `~.` | gradient | 0.071 | 0.93 | 0.057 | 0.1 | 0.9 | ok |
| Fixed:iBCRD@0.2 | 200 | `~.` | gradient | 0.059 | 0.941 | -0.0015 | 0.1 | 0.9 | ok |
| Fixed:iBCRD@0.2 | 1000 | `~.` | gradient | 0.055 | 0.945 | -0.021 | 0.0625 | 0.938 | ok |
| Fixed:iBCRD@0.2 | 50 | `~.` | lik_ratio | 0.043 | 0.956 | 0.057 | 0.1 | 0.9 | ok |
| Fixed:iBCRD@0.2 | 200 | `~.` | lik_ratio | 0.049 | 0.951 | -0.0015 | 0.1 | 0.9 | ok |
| Fixed:iBCRD@0.2 | 1000 | `~.` | lik_ratio | 0.053 | 0.947 | -0.021 | 0.0625 | 0.938 | ok |
| Fixed:iBCRD@0.2 | 50 | `~.` | rand | 0.041 |  | 0.057 | 0.05 | 0.95 | ok |
| Fixed:iBCRD@0.2 | 200 | `~.` | rand | 0.052 |  | -0.0015 | 0.05 | 0.95 | ok |
| Fixed:iBCRD@0.2 | 1000 | `~.` | rand | 0.055 |  | -0.021 | 0.05 | 0.95 | ok |
| Fixed:iBCRD@0.2 | 50 | `~.` | score | 0.038 | 0.961 | 0.057 | 0.1 | 0.9 | ok |
| Fixed:iBCRD@0.2 | 200 | `~.` | score | 0.046 | 0.954 | -0.0015 | 0.1 | 0.9 | ok |
| Fixed:iBCRD@0.2 | 1000 | `~.` | score | 0.052 | 0.948 | -0.021 | 0.0625 | 0.938 | ok |
| Fixed:iBCRD@0.2 | 50 | `~.` | wald | 0.047 | 0.953 | 0.057 | 0.1 | 0.9 | ok |
| Fixed:iBCRD@0.2 | 200 | `~.` | wald | 0.049 | 0.951 | -0.0015 | 0.1 | 0.9 | ok |
| Fixed:iBCRD@0.2 | 1000 | `~.` | wald | 0.054 | 0.946 | -0.021 | 0.0625 | 0.938 | ok |
| Fixed:iBCRD@0.2 | 50 | `~1` | gradient | 0.054 | 0.947 | 0.054 | 0.1 | 0.9 | ok |
| Fixed:iBCRD@0.2 | 200 | `~1` | gradient | 0.044 | 0.956 | 0.0047 | 0.1 | 0.9 | ok |
| Fixed:iBCRD@0.2 | 1000 | `~1` | gradient | 0.054 | 0.946 | -0.028 | 0.0625 | 0.938 | ok |
| Fixed:iBCRD@0.2 | 50 | `~1` | lik_ratio | 0.046 | 0.974 | 0.054 | 0.1 | 0.9 | ok |
| Fixed:iBCRD@0.2 | 200 | `~1` | lik_ratio | 0.042 | 0.958 | 0.0047 | 0.1 | 0.9 | ok |
| Fixed:iBCRD@0.2 | 1000 | `~1` | lik_ratio | 0.052 | 0.948 | -0.028 | 0.0625 | 0.938 | ok |
| Fixed:iBCRD@0.2 | 50 | `~1` | rand | 0.023 |  | 0.054 | 0.05 | 0.95 | ok |
| Fixed:iBCRD@0.2 | 200 | `~1` | rand | 0.032 |  | 0.0047 | 0.05 | 0.95 | ok |
| Fixed:iBCRD@0.2 | 1000 | `~1` | rand | 0.045 |  | -0.028 | 0.05 | 0.95 | ok |
| Fixed:iBCRD@0.2 | 50 | `~1` | score | 0.036 | 0.972 | 0.054 | 0.1 | 0.9 | ok |
| Fixed:iBCRD@0.2 | 200 | `~1` | score | 0.04 | 0.96 | 0.0047 | 0.1 | 0.9 | ok |
| Fixed:iBCRD@0.2 | 1000 | `~1` | score | 0.051 | 0.949 | -0.028 | 0.0625 | 0.938 | ok |
| Fixed:iBCRD@0.2 | 50 | `~1` | wald | 0.038 | 0.962 | 0.054 | 0.1 | 0.9 | ok |
| Fixed:iBCRD@0.2 | 200 | `~1` | wald | 0.038 | 0.962 | 0.0047 | 0.1 | 0.9 | ok |
| Fixed:iBCRD@0.2 | 1000 | `~1` | wald | 0.054 | 0.946 | -0.028 | 0.0625 | 0.938 | ok |
| Fixed:MatchingGreedyPairSwitching | 50 | `~.` | gradient | 0.077 | 0.923 | 0.031 | 0.1 | 0.9 | ok |
| Fixed:MatchingGreedyPairSwitching | 200 | `~.` | gradient | 0.053 | 0.947 | 0.027 | 0.0625 | 0.938 | ok |
| Fixed:MatchingGreedyPairSwitching | 1000 | `~.` | gradient | 0.052 | 0.948 | -0.04 | 0.0525 | 0.948 | ok |
| Fixed:MatchingGreedyPairSwitching | 50 | `~.` | lik_ratio | 0.05 | 0.942 | 0.031 | 0.1 | 0.9 | ok |
| Fixed:MatchingGreedyPairSwitching | 200 | `~.` | lik_ratio | 0.048 | 0.952 | 0.027 | 0.0625 | 0.938 | ok |
| Fixed:MatchingGreedyPairSwitching | 1000 | `~.` | lik_ratio | 0.05 | 0.95 | -0.04 | 0.0525 | 0.948 | ok |
| Fixed:MatchingGreedyPairSwitching | 50 | `~.` | rand | 0.059 |  | 0.031 | 0.05 | 0.95 | ok |
| Fixed:MatchingGreedyPairSwitching | 200 | `~.` | rand | 0.049 |  | 0.027 | 0.05 | 0.95 | ok |
| Fixed:MatchingGreedyPairSwitching | 1000 | `~.` | rand | 0.049 |  | -0.04 | 0.05 | 0.95 | ok |
| Fixed:MatchingGreedyPairSwitching | 50 | `~.` | score | 0.047 | 0.953 | 0.031 | 0.1 | 0.9 | ok |
| Fixed:MatchingGreedyPairSwitching | 200 | `~.` | score | 0.046 | 0.954 | 0.027 | 0.0625 | 0.938 | ok |
| Fixed:MatchingGreedyPairSwitching | 1000 | `~.` | score | 0.048 | 0.952 | -0.04 | 0.0525 | 0.948 | ok |
| Fixed:MatchingGreedyPairSwitching | 50 | `~.` | wald | 0.034 | 0.966 | 0.031 | 0.1 | 0.9 | ok |
| Fixed:MatchingGreedyPairSwitching | 200 | `~.` | wald | 0.046 | 0.954 | 0.027 | 0.0625 | 0.938 | ok |
| Fixed:MatchingGreedyPairSwitching | 1000 | `~.` | wald | 0.047 | 0.953 | -0.04 | 0.0525 | 0.948 | ok |
| Fixed:MatchingGreedyPairSwitching | 50 | `~1` | gradient | 0.034 | 0.966 | 0.023 | 0.1 | 0.9 | ok |
| Fixed:MatchingGreedyPairSwitching | 200 | `~1` | gradient | 0.032 | 0.968 | 0.031 | 0.0625 | 0.938 | ok |
| Fixed:MatchingGreedyPairSwitching | 1000 | `~1` | gradient | 0.028 | 0.972 | -0.041 | 0.0525 | 0.948 | ok |
| Fixed:MatchingGreedyPairSwitching | 50 | `~1` | lik_ratio | 0.021 | 0.979 | 0.023 | 0.1 | 0.9 | ok |
| Fixed:MatchingGreedyPairSwitching | 200 | `~1` | lik_ratio | 0.029 | 0.971 | 0.031 | 0.0625 | 0.938 | ok |
| Fixed:MatchingGreedyPairSwitching | 1000 | `~1` | lik_ratio | 0.027 | 0.973 | -0.041 | 0.0525 | 0.948 | ok |
| Fixed:MatchingGreedyPairSwitching | 50 | `~1` | rand | 0.035 |  | 0.023 | 0.05 | 0.95 | ok |
| Fixed:MatchingGreedyPairSwitching | 200 | `~1` | rand | 0.044 |  | 0.031 | 0.05 | 0.95 | ok |
| Fixed:MatchingGreedyPairSwitching | 1000 | `~1` | rand | 0.045 |  | -0.041 | 0.05 | 0.95 | ok |
| Fixed:MatchingGreedyPairSwitching | 50 | `~1` | score | 0.021 | 0.979 | 0.023 | 0.1 | 0.9 | ok |
| Fixed:MatchingGreedyPairSwitching | 200 | `~1` | score | 0.029 | 0.971 | 0.031 | 0.0625 | 0.938 | ok |
| Fixed:MatchingGreedyPairSwitching | 1000 | `~1` | score | 0.027 | 0.973 | -0.041 | 0.0525 | 0.948 | ok |
| Fixed:MatchingGreedyPairSwitching | 50 | `~1` | wald | 0.019 | 0.981 | 0.023 | 0.1 | 0.9 | ok |
| Fixed:MatchingGreedyPairSwitching | 200 | `~1` | wald | 0.028 | 0.972 | 0.031 | 0.0625 | 0.938 | ok |
| Fixed:MatchingGreedyPairSwitching | 1000 | `~1` | wald | 0.026 | 0.974 | -0.041 | 0.0525 | 0.948 | ok |
| Fixed:Optimal | 50 | `~.` | gradient | 0.068 | 0.932 | -0.033 | 0.1 | 0.9 | ok |
| Fixed:Optimal | 200 | `~.` | gradient | 0.06 | 0.94 | -0.012 | 0.0625 | 0.938 | ok |
| Fixed:Optimal | 1000 | `~.` | gradient | 0.041 | 0.959 | 0.0026 | 0.0525 | 0.948 | ok |
| Fixed:Optimal | 50 | `~.` | lik_ratio | 0.039 | 0.95 | -0.033 | 0.1 | 0.9 | ok |
| Fixed:Optimal | 200 | `~.` | lik_ratio | 0.052 | 0.948 | -0.012 | 0.0625 | 0.938 | ok |
| Fixed:Optimal | 1000 | `~.` | lik_ratio | 0.039 | 0.961 | 0.0026 | 0.0525 | 0.948 | ok |
| Fixed:Optimal | 50 | `~.` | score | 0.034 | 0.966 | -0.033 | 0.1 | 0.9 | ok |
| Fixed:Optimal | 200 | `~.` | score | 0.051 | 0.949 | -0.012 | 0.0625 | 0.938 | ok |
| Fixed:Optimal | 1000 | `~.` | score | 0.039 | 0.961 | 0.0026 | 0.0525 | 0.948 | ok |
| Fixed:Optimal | 50 | `~.` | wald | 0.031 | 0.969 | -0.033 | 0.1 | 0.9 | ok |
| Fixed:Optimal | 200 | `~.` | wald | 0.049 | 0.951 | -0.012 | 0.0625 | 0.938 | ok |
| Fixed:Optimal | 1000 | `~.` | wald | 0.039 | 0.961 | 0.0026 | 0.0525 | 0.948 | ok |
| Fixed:Optimal | 50 | `~1` | gradient | 0.023 | 0.977 | -0.03 | 0.1 | 0.9 | ok |
| Fixed:Optimal | 200 | `~1` | gradient | 0.036 | 0.964 | -0.014 | 0.0625 | 0.938 | ok |
| Fixed:Optimal | 1000 | `~1` | gradient | 0.027 | 0.973 | -0.0028 | 0.0525 | 0.948 | ok |
| Fixed:Optimal | 50 | `~1` | lik_ratio | 0.02 | 0.98 | -0.03 | 0.1 | 0.9 | ok |
| Fixed:Optimal | 200 | `~1` | lik_ratio | 0.031 | 0.969 | -0.014 | 0.0625 | 0.938 | ok |
| Fixed:Optimal | 1000 | `~1` | lik_ratio | 0.026 | 0.974 | -0.0028 | 0.0525 | 0.948 | ok |
| Fixed:Optimal | 50 | `~1` | score | 0.019 | 0.981 | -0.03 | 0.1 | 0.9 | ok |
| Fixed:Optimal | 200 | `~1` | score | 0.031 | 0.969 | -0.014 | 0.0625 | 0.938 | ok |
| Fixed:Optimal | 1000 | `~1` | score | 0.026 | 0.974 | -0.0028 | 0.0525 | 0.948 | ok |
| Fixed:Optimal | 50 | `~1` | wald | 0.013 | 0.987 | -0.03 | 0.1 | 0.9 | ok |
| Fixed:Optimal | 200 | `~1` | wald | 0.03 | 0.97 | -0.014 | 0.0625 | 0.938 | ok |
| Fixed:Optimal | 1000 | `~1` | wald | 0.026 | 0.974 | -0.0028 | 0.0525 | 0.948 | ok |
| Fixed:Optimal@0.2 | 50 | `~.` | gradient | 0.078 | 0.922 | 0.084 | 0.1 | 0.9 | ok |
| Fixed:Optimal@0.2 | 200 | `~.` | gradient | 0.055 | 0.945 | 0.044 | 0.1 | 0.9 | ok |
| Fixed:Optimal@0.2 | 1000 | `~.` | gradient | 0.047 | 0.953 | 0.018 | 0.0625 | 0.938 | ok |
| Fixed:Optimal@0.2 | 50 | `~.` | lik_ratio | 0.047 | 0.942 | 0.084 | 0.1 | 0.9 | ok |
| Fixed:Optimal@0.2 | 200 | `~.` | lik_ratio | 0.048 | 0.952 | 0.044 | 0.1 | 0.9 | ok |
| Fixed:Optimal@0.2 | 1000 | `~.` | lik_ratio | 0.046 | 0.954 | 0.018 | 0.0625 | 0.938 | ok |
| Fixed:Optimal@0.2 | 50 | `~.` | score | 0.041 | 0.956 | 0.084 | 0.1 | 0.9 | ok |
| Fixed:Optimal@0.2 | 200 | `~.` | score | 0.048 | 0.952 | 0.044 | 0.1 | 0.9 | ok |
| Fixed:Optimal@0.2 | 1000 | `~.` | score | 0.046 | 0.954 | 0.018 | 0.0625 | 0.938 | ok |
| Fixed:Optimal@0.2 | 50 | `~.` | wald | 0.054 | 0.946 | 0.084 | 0.1 | 0.9 | ok |
| Fixed:Optimal@0.2 | 200 | `~.` | wald | 0.045 | 0.955 | 0.044 | 0.1 | 0.9 | ok |
| Fixed:Optimal@0.2 | 1000 | `~.` | wald | 0.046 | 0.954 | 0.018 | 0.0625 | 0.938 | ok |
| Fixed:Optimal@0.2 | 50 | `~1` | gradient | 0.037 | 0.963 | 0.11 | 0.1 | 0.9 | ok |
| Fixed:Optimal@0.2 | 200 | `~1` | gradient | 0.029 | 0.971 | 0.058 | 0.1 | 0.9 | ok |
| Fixed:Optimal@0.2 | 1000 | `~1` | gradient | 0.023 | 0.977 | 0.022 | 0.0625 | 0.938 | ok |
| Fixed:Optimal@0.2 | 50 | `~1` | lik_ratio | 0.035 | 0.975 | 0.11 | 0.1 | 0.9 | ok |
| Fixed:Optimal@0.2 | 200 | `~1` | lik_ratio | 0.026 | 0.974 | 0.058 | 0.1 | 0.9 | ok |
| Fixed:Optimal@0.2 | 1000 | `~1` | lik_ratio | 0.024 | 0.976 | 0.022 | 0.0625 | 0.938 | ok |
| Fixed:Optimal@0.2 | 50 | `~1` | score | 0.032 | 0.976 | 0.11 | 0.1 | 0.9 | ok |
| Fixed:Optimal@0.2 | 200 | `~1` | score | 0.025 | 0.975 | 0.058 | 0.1 | 0.9 | ok |
| Fixed:Optimal@0.2 | 1000 | `~1` | score | 0.024 | 0.976 | 0.022 | 0.0625 | 0.938 | ok |
| Fixed:Optimal@0.2 | 50 | `~1` | wald | 0.031 | 0.969 | 0.11 | 0.1 | 0.9 | ok |
| Fixed:Optimal@0.2 | 200 | `~1` | wald | 0.027 | 0.973 | 0.058 | 0.1 | 0.9 | ok |
| Fixed:Optimal@0.2 | 1000 | `~1` | wald | 0.024 | 0.976 | 0.022 | 0.0625 | 0.938 | ok |
| Fixed:OptimalBlocks | 50 | `~.` | gradient | 0.074 | 0.926 | -0.028 | 0.1 | 0.9 | ok |
| Fixed:OptimalBlocks | 200 | `~.` | gradient | 0.049 | 0.951 | -0.025 | 0.0625 | 0.938 | ok |
| Fixed:OptimalBlocks | 1000 | `~.` | gradient | 0.048 | 0.952 | -0.018 | 0.0525 | 0.948 | ok |
| Fixed:OptimalBlocks | 50 | `~.` | lik_ratio | 0.042 | 0.948 | -0.028 | 0.1 | 0.9 | ok |
| Fixed:OptimalBlocks | 200 | `~.` | lik_ratio | 0.043 | 0.957 | -0.025 | 0.0625 | 0.938 | ok |
| Fixed:OptimalBlocks | 1000 | `~.` | lik_ratio | 0.046 | 0.954 | -0.018 | 0.0525 | 0.948 | ok |
| Fixed:OptimalBlocks | 50 | `~.` | rand | 0.045 |  | -0.028 | 0.05 | 0.95 | ok |
| Fixed:OptimalBlocks | 200 | `~.` | rand | 0.045 |  | -0.025 | 0.05 | 0.95 | ok |
| Fixed:OptimalBlocks | 1000 | `~.` | rand | 0.048 |  | -0.018 | 0.05 | 0.95 | ok |
| Fixed:OptimalBlocks | 50 | `~.` | score | 0.038 | 0.962 | -0.028 | 0.1 | 0.9 | ok |
| Fixed:OptimalBlocks | 200 | `~.` | score | 0.043 | 0.957 | -0.025 | 0.0625 | 0.938 | ok |
| Fixed:OptimalBlocks | 1000 | `~.` | score | 0.046 | 0.954 | -0.018 | 0.0525 | 0.948 | ok |
| Fixed:OptimalBlocks | 50 | `~.` | wald | 0.036 | 0.964 | -0.028 | 0.1 | 0.9 | ok |
| Fixed:OptimalBlocks | 200 | `~.` | wald | 0.041 | 0.959 | -0.025 | 0.0625 | 0.938 | ok |
| Fixed:OptimalBlocks | 1000 | `~.` | wald | 0.047 | 0.953 | -0.018 | 0.0525 | 0.948 | ok |
| Fixed:OptimalBlocks | 50 | `~1` | gradient | 0.043 | 0.957 | -0.0051 | 0.1 | 0.9 | ok |
| Fixed:OptimalBlocks | 200 | `~1` | gradient | 0.039 | 0.961 | -0.018 | 0.0625 | 0.938 | ok |
| Fixed:OptimalBlocks | 1000 | `~1` | gradient | 0.031 | 0.969 | -0.01 | 0.0525 | 0.948 | ok |
| Fixed:OptimalBlocks | 50 | `~1` | lik_ratio | 0.03 | 0.97 | -0.0051 | 0.1 | 0.9 | ok |
| Fixed:OptimalBlocks | 200 | `~1` | lik_ratio | 0.035 | 0.965 | -0.018 | 0.0625 | 0.938 | ok |
| Fixed:OptimalBlocks | 1000 | `~1` | lik_ratio | 0.031 | 0.969 | -0.01 | 0.0525 | 0.948 | ok |
| Fixed:OptimalBlocks | 50 | `~1` | rand | 0.034 |  | -0.0051 | 0.05 | 0.95 | ok |
| Fixed:OptimalBlocks | 200 | `~1` | rand | 0.037 |  | -0.018 | 0.05 | 0.95 | ok |
| Fixed:OptimalBlocks | 1000 | `~1` | rand | 0.043 |  | -0.01 | 0.05 | 0.95 | ok |
| Fixed:OptimalBlocks | 50 | `~1` | score | 0.026 | 0.974 | -0.0051 | 0.1 | 0.9 | ok |
| Fixed:OptimalBlocks | 200 | `~1` | score | 0.035 | 0.965 | -0.018 | 0.0625 | 0.938 | ok |
| Fixed:OptimalBlocks | 1000 | `~1` | score | 0.031 | 0.969 | -0.01 | 0.0525 | 0.948 | ok |
| Fixed:OptimalBlocks | 50 | `~1` | wald | 0.023 | 0.977 | -0.0051 | 0.1 | 0.9 | ok |
| Fixed:OptimalBlocks | 200 | `~1` | wald | 0.034 | 0.966 | -0.018 | 0.0625 | 0.938 | ok |
| Fixed:OptimalBlocks | 1000 | `~1` | wald | 0.031 | 0.969 | -0.01 | 0.0525 | 0.948 | ok |
| Fixed:OptimalBlocks@0.2 | 50 | `~.` | gradient | 0.066 | 0.934 | 0.074 | 0.1 | 0.9 | ok |
| Fixed:OptimalBlocks@0.2 | 200 | `~.` | gradient | 0.057 | 0.943 | 0.013 | 0.1 | 0.9 | ok |
| Fixed:OptimalBlocks@0.2 | 1000 | `~.` | gradient | 0.05 | 0.95 | -0.059 | 0.0625 | 0.938 | ok |
| Fixed:OptimalBlocks@0.2 | 50 | `~.` | lik_ratio | 0.031 | 0.967 | 0.074 | 0.1 | 0.9 | ok |
| Fixed:OptimalBlocks@0.2 | 200 | `~.` | lik_ratio | 0.054 | 0.946 | 0.013 | 0.1 | 0.9 | ok |
| Fixed:OptimalBlocks@0.2 | 1000 | `~.` | lik_ratio | 0.051 | 0.949 | -0.059 | 0.0625 | 0.938 | ok |
| Fixed:OptimalBlocks@0.2 | 50 | `~.` | rand | 0.031 |  | 0.074 | 0.05 | 0.95 | ok |
| Fixed:OptimalBlocks@0.2 | 200 | `~.` | rand | 0.051 |  | 0.013 | 0.05 | 0.95 | ok |
| Fixed:OptimalBlocks@0.2 | 1000 | `~.` | rand | 0.047 |  | -0.059 | 0.05 | 0.95 | ok |
| Fixed:OptimalBlocks@0.2 | 50 | `~.` | score | 0.025 | 0.976 | 0.074 | 0.1 | 0.9 | ok |
| Fixed:OptimalBlocks@0.2 | 200 | `~.` | score | 0.051 | 0.949 | 0.013 | 0.1 | 0.9 | ok |
| Fixed:OptimalBlocks@0.2 | 1000 | `~.` | score | 0.048 | 0.952 | -0.059 | 0.0625 | 0.938 | ok |
| Fixed:OptimalBlocks@0.2 | 50 | `~.` | wald | 0.035 | 0.965 | 0.074 | 0.1 | 0.9 | ok |
| Fixed:OptimalBlocks@0.2 | 200 | `~.` | wald | 0.05 | 0.95 | 0.013 | 0.1 | 0.9 | ok |
| Fixed:OptimalBlocks@0.2 | 1000 | `~.` | wald | 0.048 | 0.952 | -0.059 | 0.0625 | 0.938 | ok |
| Fixed:OptimalBlocks@0.2 | 50 | `~1` | gradient | 0.051 | 0.949 | 0.11 | 0.1 | 0.9 | ok |
| Fixed:OptimalBlocks@0.2 | 200 | `~1` | gradient | 0.032 | 0.968 | 0.011 | 0.1 | 0.9 | ok |
| Fixed:OptimalBlocks@0.2 | 1000 | `~1` | gradient | 0.034 | 0.966 | -0.051 | 0.0625 | 0.938 | ok |
| Fixed:OptimalBlocks@0.2 | 50 | `~1` | lik_ratio | 0.041 | 0.982 | 0.11 | 0.1 | 0.9 | ok |
| Fixed:OptimalBlocks@0.2 | 200 | `~1` | lik_ratio | 0.032 | 0.968 | 0.011 | 0.1 | 0.9 | ok |
| Fixed:OptimalBlocks@0.2 | 1000 | `~1` | lik_ratio | 0.035 | 0.965 | -0.051 | 0.0625 | 0.938 | ok |
| Fixed:OptimalBlocks@0.2 | 50 | `~1` | rand | 0.026 |  | 0.11 | 0.05 | 0.95 | ok |
| Fixed:OptimalBlocks@0.2 | 200 | `~1` | rand | 0.037 |  | 0.011 | 0.05 | 0.95 | ok |
| Fixed:OptimalBlocks@0.2 | 1000 | `~1` | rand | 0.039 |  | -0.051 | 0.05 | 0.95 | ok |
| Fixed:OptimalBlocks@0.2 | 50 | `~1` | score | 0.035 | 0.984 | 0.11 | 0.1 | 0.9 | ok |
| Fixed:OptimalBlocks@0.2 | 200 | `~1` | score | 0.033 | 0.967 | 0.011 | 0.1 | 0.9 | ok |
| Fixed:OptimalBlocks@0.2 | 1000 | `~1` | score | 0.035 | 0.965 | -0.051 | 0.0625 | 0.938 | ok |
| Fixed:OptimalBlocks@0.2 | 50 | `~1` | wald | 0.027 | 0.973 | 0.11 | 0.1 | 0.9 | ok |
| Fixed:OptimalBlocks@0.2 | 200 | `~1` | wald | 0.031 | 0.969 | 0.011 | 0.1 | 0.9 | ok |
| Fixed:OptimalBlocks@0.2 | 1000 | `~1` | wald | 0.035 | 0.965 | -0.051 | 0.0625 | 0.938 | ok |
| Fixed:Rerandomization | 50 | `~.` | gradient | 0.075 | 0.925 | -0.0092 | 0.1 | 0.9 | ok |
| Fixed:Rerandomization | 200 | `~.` | gradient | 0.07 | 0.93 | 0.012 | 0.0625 | 0.938 | ok |
| Fixed:Rerandomization | 1000 | `~.` | gradient | 0.052 | 0.948 | 0.0043 | 0.0525 | 0.948 | ok |
| Fixed:Rerandomization | 50 | `~.` | lik_ratio | 0.047 | 0.945 | -0.0092 | 0.1 | 0.9 | ok |
| Fixed:Rerandomization | 200 | `~.` | lik_ratio | 0.059 | 0.941 | 0.012 | 0.0625 | 0.938 | ok |
| Fixed:Rerandomization | 1000 | `~.` | lik_ratio | 0.049 | 0.951 | 0.0043 | 0.0525 | 0.948 | ok |
| Fixed:Rerandomization | 50 | `~.` | rand | 0.051 |  | -0.0092 | 0.05 | 0.95 | ok |
| Fixed:Rerandomization | 200 | `~.` | rand | 0.058 |  | 0.012 | 0.05 | 0.95 | ok |
| Fixed:Rerandomization | 1000 | `~.` | rand | 0.044 |  | 0.0043 | 0.05 | 0.95 | ok |
| Fixed:Rerandomization | 50 | `~.` | score | 0.04 | 0.96 | -0.0092 | 0.1 | 0.9 | ok |
| Fixed:Rerandomization | 200 | `~.` | score | 0.059 | 0.941 | 0.012 | 0.0625 | 0.938 | ok |
| Fixed:Rerandomization | 1000 | `~.` | score | 0.049 | 0.951 | 0.0043 | 0.0525 | 0.948 | ok |
| Fixed:Rerandomization | 50 | `~.` | wald | 0.029 | 0.971 | -0.0092 | 0.1 | 0.9 | ok |
| Fixed:Rerandomization | 200 | `~.` | wald | 0.059 | 0.941 | 0.012 | 0.0625 | 0.938 | ok |
| Fixed:Rerandomization | 1000 | `~.` | wald | 0.048 | 0.952 | 0.0043 | 0.0525 | 0.948 | ok |
| Fixed:Rerandomization | 50 | `~1` | gradient | 0.039 | 0.961 | -0.011 | 0.1 | 0.9 | ok |
| Fixed:Rerandomization | 200 | `~1` | gradient | 0.039 | 0.961 | -0.00092 | 0.0625 | 0.938 | ok |
| Fixed:Rerandomization | 1000 | `~1` | gradient | 0.035 | 0.965 | -0.0045 | 0.0525 | 0.948 | ok |
| Fixed:Rerandomization | 50 | `~1` | lik_ratio | 0.028 | 0.971 | -0.011 | 0.1 | 0.9 | ok |
| Fixed:Rerandomization | 200 | `~1` | lik_ratio | 0.037 | 0.963 | -0.00092 | 0.0625 | 0.938 | ok |
| Fixed:Rerandomization | 1000 | `~1` | lik_ratio | 0.034 | 0.966 | -0.0045 | 0.0525 | 0.948 | ok |
| Fixed:Rerandomization | 50 | `~1` | rand | 0.035 |  | -0.011 | 0.05 | 0.95 | ok |
| Fixed:Rerandomization | 200 | `~1` | rand | 0.052 |  | -0.00092 | 0.05 | 0.95 | ok |
| Fixed:Rerandomization | 1000 | `~1` | rand | 0.042 |  | -0.0045 | 0.05 | 0.95 | ok |
| Fixed:Rerandomization | 50 | `~1` | score | 0.027 | 0.973 | -0.011 | 0.1 | 0.9 | ok |
| Fixed:Rerandomization | 200 | `~1` | score | 0.037 | 0.963 | -0.00092 | 0.0625 | 0.938 | ok |
| Fixed:Rerandomization | 1000 | `~1` | score | 0.034 | 0.966 | -0.0045 | 0.0525 | 0.948 | ok |
| Fixed:Rerandomization | 50 | `~1` | wald | 0.02 | 0.98 | -0.011 | 0.1 | 0.9 | ok |
| Fixed:Rerandomization | 200 | `~1` | wald | 0.036 | 0.964 | -0.00092 | 0.0625 | 0.938 | ok |
| Fixed:Rerandomization | 1000 | `~1` | wald | 0.034 | 0.966 | -0.0045 | 0.0525 | 0.948 | ok |
| Fixed:Rerandomization@0.2 | 50 | `~.` | gradient | 0.08 | 0.92 | 0.0037 | 0.1 | 0.9 | ok |
| Fixed:Rerandomization@0.2 | 200 | `~.` | gradient | 0.055 | 0.945 | 0.0033 | 0.1 | 0.9 | ok |
| Fixed:Rerandomization@0.2 | 1000 | `~.` | gradient | 0.058 | 0.942 | -0.019 | 0.0625 | 0.938 | ok |
| Fixed:Rerandomization@0.2 | 50 | `~.` | lik_ratio | 0.039 | 0.949 | 0.0037 | 0.1 | 0.9 | ok |
| Fixed:Rerandomization@0.2 | 200 | `~.` | lik_ratio | 0.045 | 0.955 | 0.0033 | 0.1 | 0.9 | ok |
| Fixed:Rerandomization@0.2 | 1000 | `~.` | lik_ratio | 0.057 | 0.943 | -0.019 | 0.0625 | 0.938 | ok |
| Fixed:Rerandomization@0.2 | 50 | `~.` | rand | 0.046 |  | 0.0037 | 0.05 | 0.95 | ok |
| Fixed:Rerandomization@0.2 | 200 | `~.` | rand | 0.049 |  | 0.0033 | 0.05 | 0.95 | ok |
| Fixed:Rerandomization@0.2 | 1000 | `~.` | rand | 0.061 |  | -0.019 | 0.05 | 0.95 | ok |
| Fixed:Rerandomization@0.2 | 50 | `~.` | score | 0.033 | 0.968 | 0.0037 | 0.1 | 0.9 | ok |
| Fixed:Rerandomization@0.2 | 200 | `~.` | score | 0.042 | 0.958 | 0.0033 | 0.1 | 0.9 | ok |
| Fixed:Rerandomization@0.2 | 1000 | `~.` | score | 0.057 | 0.943 | -0.019 | 0.0625 | 0.938 | ok |
| Fixed:Rerandomization@0.2 | 50 | `~.` | wald | 0.042 | 0.958 | 0.0037 | 0.1 | 0.9 | ok |
| Fixed:Rerandomization@0.2 | 200 | `~.` | wald | 0.044 | 0.956 | 0.0033 | 0.1 | 0.9 | ok |
| Fixed:Rerandomization@0.2 | 1000 | `~.` | wald | 0.057 | 0.943 | -0.019 | 0.0625 | 0.938 | ok |
| Fixed:Rerandomization@0.2 | 50 | `~1` | gradient | 0.04 | 0.96 | 0.039 | 0.1 | 0.9 | ok |
| Fixed:Rerandomization@0.2 | 200 | `~1` | gradient | 0.033 | 0.967 | 0.012 | 0.1 | 0.9 | ok |
| Fixed:Rerandomization@0.2 | 1000 | `~1` | gradient | 0.038 | 0.962 | -0.017 | 0.0625 | 0.938 | ok |
| Fixed:Rerandomization@0.2 | 50 | `~1` | lik_ratio | 0.029 | 0.979 | 0.039 | 0.1 | 0.9 | ok |
| Fixed:Rerandomization@0.2 | 200 | `~1` | lik_ratio | 0.029 | 0.971 | 0.012 | 0.1 | 0.9 | ok |
| Fixed:Rerandomization@0.2 | 1000 | `~1` | lik_ratio | 0.037 | 0.963 | -0.017 | 0.0625 | 0.938 | ok |
| Fixed:Rerandomization@0.2 | 50 | `~1` | rand | 0.027 |  | 0.039 | 0.05 | 0.95 | ok |
| Fixed:Rerandomization@0.2 | 200 | `~1` | rand | 0.04 |  | 0.012 | 0.05 | 0.95 | ok |
| Fixed:Rerandomization@0.2 | 1000 | `~1` | rand | 0.044 |  | -0.017 | 0.05 | 0.95 | ok |
| Fixed:Rerandomization@0.2 | 50 | `~1` | score | 0.024 | 0.984 | 0.039 | 0.1 | 0.9 | ok |
| Fixed:Rerandomization@0.2 | 200 | `~1` | score | 0.027 | 0.973 | 0.012 | 0.1 | 0.9 | ok |
| Fixed:Rerandomization@0.2 | 1000 | `~1` | score | 0.038 | 0.962 | -0.017 | 0.0625 | 0.938 | ok |
| Fixed:Rerandomization@0.2 | 50 | `~1` | wald | 0.024 | 0.976 | 0.039 | 0.1 | 0.9 | ok |
| Fixed:Rerandomization@0.2 | 200 | `~1` | wald | 0.028 | 0.972 | 0.012 | 0.1 | 0.9 | ok |
| Fixed:Rerandomization@0.2 | 1000 | `~1` | wald | 0.039 | 0.961 | -0.017 | 0.0625 | 0.938 | ok |
| SeqOneByOne:Atkinson | 50 | `~.` | gradient | 0.067 | 0.933 | -0.013 | 0.1 | 0.9 | ok |
| SeqOneByOne:Atkinson | 200 | `~.` | gradient | 0.045 | 0.955 | -0.075 | 0.0625 | 0.938 | ok |
| SeqOneByOne:Atkinson | 1000 | `~.` | gradient | 0.042 | 0.958 | -0.016 | 0.0525 | 0.948 | ok |
| SeqOneByOne:Atkinson | 50 | `~.` | lik_ratio | 0.037 | 0.956 | -0.013 | 0.1 | 0.9 | ok |
| SeqOneByOne:Atkinson | 200 | `~.` | lik_ratio | 0.036 | 0.964 | -0.075 | 0.0625 | 0.938 | ok |
| SeqOneByOne:Atkinson | 1000 | `~.` | lik_ratio | 0.042 | 0.958 | -0.016 | 0.0525 | 0.948 | ok |
| SeqOneByOne:Atkinson | 50 | `~.` | rand | 0.04 |  | -0.013 | 0.05 | 0.95 | ok |
| SeqOneByOne:Atkinson | 200 | `~.` | rand | 0.032 |  | -0.075 | 0.05 | 0.95 | ok |
| SeqOneByOne:Atkinson | 1000 | `~.` | rand | 0.042 |  | -0.016 | 0.05 | 0.95 | ok |
| SeqOneByOne:Atkinson | 50 | `~.` | score | 0.032 | 0.968 | -0.013 | 0.1 | 0.9 | ok |
| SeqOneByOne:Atkinson | 200 | `~.` | score | 0.036 | 0.964 | -0.075 | 0.0625 | 0.938 | ok |
| SeqOneByOne:Atkinson | 1000 | `~.` | score | 0.042 | 0.958 | -0.016 | 0.0525 | 0.948 | ok |
| SeqOneByOne:Atkinson | 50 | `~.` | wald | 0.026 | 0.974 | -0.013 | 0.1 | 0.9 | ok |
| SeqOneByOne:Atkinson | 200 | `~.` | wald | 0.036 | 0.964 | -0.075 | 0.0625 | 0.938 | ok |
| SeqOneByOne:Atkinson | 1000 | `~.` | wald | 0.04 | 0.96 | -0.016 | 0.0525 | 0.948 | ok |
| SeqOneByOne:Atkinson | 50 | `~1` | gradient | 0.028 | 0.972 | -0.011 | 0.1 | 0.9 | ok |
| SeqOneByOne:Atkinson | 200 | `~1` | gradient | 0.021 | 0.979 | -0.075 | 0.0625 | 0.938 | ok |
| SeqOneByOne:Atkinson | 1000 | `~1` | gradient | 0.023 | 0.977 | -0.011 | 0.0525 | 0.948 | ok |
| SeqOneByOne:Atkinson | 50 | `~1` | lik_ratio | 0.023 | 0.978 | -0.011 | 0.1 | 0.9 | ok |
| SeqOneByOne:Atkinson | 200 | `~1` | lik_ratio | 0.018 | 0.982 | -0.075 | 0.0625 | 0.938 | ok |
| SeqOneByOne:Atkinson | 1000 | `~1` | lik_ratio | 0.023 | 0.977 | -0.011 | 0.0525 | 0.948 | ok |
| SeqOneByOne:Atkinson | 50 | `~1` | rand | 0.037 |  | -0.011 | 0.05 | 0.95 | ok |
| SeqOneByOne:Atkinson | 200 | `~1` | rand | 0.03 |  | -0.075 | 0.05 | 0.95 | ok |
| SeqOneByOne:Atkinson | 1000 | `~1` | rand | 0.038 |  | -0.011 | 0.05 | 0.95 | ok |
| SeqOneByOne:Atkinson | 50 | `~1` | score | 0.02 | 0.98 | -0.011 | 0.1 | 0.9 | ok |
| SeqOneByOne:Atkinson | 200 | `~1` | score | 0.018 | 0.982 | -0.075 | 0.0625 | 0.938 | ok |
| SeqOneByOne:Atkinson | 1000 | `~1` | score | 0.023 | 0.977 | -0.011 | 0.0525 | 0.948 | ok |
| SeqOneByOne:Atkinson | 50 | `~1` | wald | 0.015 | 0.985 | -0.011 | 0.1 | 0.9 | ok |
| SeqOneByOne:Atkinson | 200 | `~1` | wald | 0.017 | 0.983 | -0.075 | 0.0625 | 0.938 | ok |
| SeqOneByOne:Atkinson | 1000 | `~1` | wald | 0.023 | 0.977 | -0.011 | 0.0525 | 0.948 | ok |
| SeqOneByOne:Bernoulli | 50 | `~.` | gradient | 0.074 | 0.926 | 0.032 | 0.1 | 0.9 | ok |
| SeqOneByOne:Bernoulli | 200 | `~.` | gradient | 0.047 | 0.953 | 0.027 | 0.0625 | 0.938 | ok |
| SeqOneByOne:Bernoulli | 1000 | `~.` | gradient | 0.058 | 0.942 | 0.03 | 0.0525 | 0.948 | ok |
| SeqOneByOne:Bernoulli | 50 | `~.` | lik_ratio | 0.04 | 0.95 | 0.032 | 0.1 | 0.9 | ok |
| SeqOneByOne:Bernoulli | 200 | `~.` | lik_ratio | 0.042 | 0.958 | 0.027 | 0.0625 | 0.938 | ok |
| SeqOneByOne:Bernoulli | 1000 | `~.` | lik_ratio | 0.055 | 0.945 | 0.03 | 0.0525 | 0.948 | ok |
| SeqOneByOne:Bernoulli | 50 | `~.` | rand | 0.038 |  | 0.032 | 0.05 | 0.95 | ok |
| SeqOneByOne:Bernoulli | 200 | `~.` | rand | 0.043 |  | 0.027 | 0.05 | 0.95 | ok |
| SeqOneByOne:Bernoulli | 1000 | `~.` | rand | 0.052 |  | 0.03 | 0.05 | 0.95 | ok |
| SeqOneByOne:Bernoulli | 50 | `~.` | score | 0.037 | 0.963 | 0.032 | 0.1 | 0.9 | ok |
| SeqOneByOne:Bernoulli | 200 | `~.` | score | 0.042 | 0.958 | 0.027 | 0.0625 | 0.938 | ok |
| SeqOneByOne:Bernoulli | 1000 | `~.` | score | 0.055 | 0.945 | 0.03 | 0.0525 | 0.948 | ok |
| SeqOneByOne:Bernoulli | 50 | `~.` | wald | 0.032 | 0.968 | 0.032 | 0.1 | 0.9 | ok |
| SeqOneByOne:Bernoulli | 200 | `~.` | wald | 0.039 | 0.961 | 0.027 | 0.0625 | 0.938 | ok |
| SeqOneByOne:Bernoulli | 1000 | `~.` | wald | 0.055 | 0.945 | 0.03 | 0.0525 | 0.948 | ok |
| SeqOneByOne:Bernoulli | 50 | `~1` | gradient | 0.056 | 0.944 | -0.013 | 0.1 | 0.9 | ok |
| SeqOneByOne:Bernoulli | 200 | `~1` | gradient | 0.047 | 0.953 | 0.02 | 0.0625 | 0.938 | ok |
| SeqOneByOne:Bernoulli | 1000 | `~1` | gradient | 0.055 | 0.945 | 0.044 | 0.0525 | 0.948 | ok |
| SeqOneByOne:Bernoulli | 50 | `~1` | lik_ratio | 0.042 | 0.958 | -0.013 | 0.1 | 0.9 | ok |
| SeqOneByOne:Bernoulli | 200 | `~1` | lik_ratio | 0.047 | 0.953 | 0.02 | 0.0625 | 0.938 | ok |
| SeqOneByOne:Bernoulli | 1000 | `~1` | lik_ratio | 0.054 | 0.946 | 0.044 | 0.0525 | 0.948 | ok |
| SeqOneByOne:Bernoulli | 50 | `~1` | rand | 0.045 |  | -0.013 | 0.05 | 0.95 | ok |
| SeqOneByOne:Bernoulli | 200 | `~1` | rand | 0.041 |  | 0.02 | 0.05 | 0.95 | ok |
| SeqOneByOne:Bernoulli | 1000 | `~1` | rand | 0.053 |  | 0.044 | 0.05 | 0.95 | ok |
| SeqOneByOne:Bernoulli | 50 | `~1` | score | 0.038 | 0.962 | -0.013 | 0.1 | 0.9 | ok |
| SeqOneByOne:Bernoulli | 200 | `~1` | score | 0.046 | 0.954 | 0.02 | 0.0625 | 0.938 | ok |
| SeqOneByOne:Bernoulli | 1000 | `~1` | score | 0.054 | 0.946 | 0.044 | 0.0525 | 0.948 | ok |
| SeqOneByOne:Bernoulli | 50 | `~1` | wald | 0.036 | 0.964 | -0.013 | 0.1 | 0.9 | ok |
| SeqOneByOne:Bernoulli | 200 | `~1` | wald | 0.045 | 0.955 | 0.02 | 0.0625 | 0.938 | ok |
| SeqOneByOne:Bernoulli | 1000 | `~1` | wald | 0.053 | 0.947 | 0.044 | 0.0525 | 0.948 | ok |
| SeqOneByOne:Bernoulli@0.2 | 50 | `~.` | gradient | 0.081 | 0.919 | 0.063 | 0.1 | 0.9 | ok |
| SeqOneByOne:Bernoulli@0.2 | 200 | `~.` | gradient | 0.058 | 0.942 | 0.06 | 0.1 | 0.9 | ok |
| SeqOneByOne:Bernoulli@0.2 | 1000 | `~.` | gradient | 0.043 | 0.957 | 0.017 | 0.0625 | 0.938 | ok |
| SeqOneByOne:Bernoulli@0.2 | 50 | `~.` | lik_ratio | 0.055 | 0.941 | 0.063 | 0.1 | 0.9 | ok |
| SeqOneByOne:Bernoulli@0.2 | 200 | `~.` | lik_ratio | 0.046 | 0.954 | 0.06 | 0.1 | 0.9 | ok |
| SeqOneByOne:Bernoulli@0.2 | 1000 | `~.` | lik_ratio | 0.042 | 0.958 | 0.017 | 0.0625 | 0.938 | ok |
| SeqOneByOne:Bernoulli@0.2 | 50 | `~.` | rand | 0.057 |  | 0.063 | 0.05 | 0.95 | ok |
| SeqOneByOne:Bernoulli@0.2 | 200 | `~.` | rand | 0.046 |  | 0.06 | 0.05 | 0.95 | ok |
| SeqOneByOne:Bernoulli@0.2 | 1000 | `~.` | rand | 0.043 |  | 0.017 | 0.05 | 0.95 | ok |
| SeqOneByOne:Bernoulli@0.2 | 50 | `~.` | score | 0.046 | 0.947 | 0.063 | 0.1 | 0.9 | ok |
| SeqOneByOne:Bernoulli@0.2 | 200 | `~.` | score | 0.046 | 0.954 | 0.06 | 0.1 | 0.9 | ok |
| SeqOneByOne:Bernoulli@0.2 | 1000 | `~.` | score | 0.043 | 0.957 | 0.017 | 0.0625 | 0.938 | ok |
| SeqOneByOne:Bernoulli@0.2 | 50 | `~.` | wald | 0.063 | 0.937 | 0.063 | 0.1 | 0.9 | ok |
| SeqOneByOne:Bernoulli@0.2 | 200 | `~.` | wald | 0.044 | 0.956 | 0.06 | 0.1 | 0.9 | ok |
| SeqOneByOne:Bernoulli@0.2 | 1000 | `~.` | wald | 0.045 | 0.955 | 0.017 | 0.0625 | 0.938 | ok |
| SeqOneByOne:Bernoulli@0.2 | 50 | `~1` | gradient | 0.062 | 0.938 | 0.056 | 0.1 | 0.9 | ok |
| SeqOneByOne:Bernoulli@0.2 | 200 | `~1` | gradient | 0.054 | 0.946 | 0.053 | 0.1 | 0.9 | ok |
| SeqOneByOne:Bernoulli@0.2 | 1000 | `~1` | gradient | 0.046 | 0.954 | 0.037 | 0.0625 | 0.938 | ok |
| SeqOneByOne:Bernoulli@0.2 | 50 | `~1` | lik_ratio | 0.053 | 0.965 | 0.056 | 0.1 | 0.9 | ok |
| SeqOneByOne:Bernoulli@0.2 | 200 | `~1` | lik_ratio | 0.051 | 0.949 | 0.053 | 0.1 | 0.9 | ok |
| SeqOneByOne:Bernoulli@0.2 | 1000 | `~1` | lik_ratio | 0.045 | 0.955 | 0.037 | 0.0625 | 0.938 | ok |
| SeqOneByOne:Bernoulli@0.2 | 50 | `~1` | rand | 0.045 |  | 0.056 | 0.05 | 0.95 | ok |
| SeqOneByOne:Bernoulli@0.2 | 200 | `~1` | rand | 0.05 |  | 0.053 | 0.05 | 0.95 | ok |
| SeqOneByOne:Bernoulli@0.2 | 1000 | `~1` | rand | 0.049 |  | 0.037 | 0.05 | 0.95 | ok |
| SeqOneByOne:Bernoulli@0.2 | 50 | `~1` | score | 0.044 | 0.964 | 0.056 | 0.1 | 0.9 | ok |
| SeqOneByOne:Bernoulli@0.2 | 200 | `~1` | score | 0.048 | 0.952 | 0.053 | 0.1 | 0.9 | ok |
| SeqOneByOne:Bernoulli@0.2 | 1000 | `~1` | score | 0.045 | 0.955 | 0.037 | 0.0625 | 0.938 | ok |
| SeqOneByOne:Bernoulli@0.2 | 50 | `~1` | wald | 0.051 | 0.949 | 0.056 | 0.1 | 0.9 | ok |
| SeqOneByOne:Bernoulli@0.2 | 200 | `~1` | wald | 0.044 | 0.956 | 0.053 | 0.1 | 0.9 | ok |
| SeqOneByOne:Bernoulli@0.2 | 1000 | `~1` | wald | 0.046 | 0.954 | 0.037 | 0.0625 | 0.938 | ok |
| SeqOneByOne:Efron | 50 | `~.` | gradient | 0.085 | 0.915 | 0.058 | 0.1 | 0.9 | ok |
| SeqOneByOne:Efron | 200 | `~.` | gradient | 0.05 | 0.95 | -0.012 | 0.0625 | 0.938 | ok |
| SeqOneByOne:Efron | 1000 | `~.` | gradient | 0.048 | 0.952 | -0.043 | 0.0525 | 0.948 | ok |
| SeqOneByOne:Efron | 50 | `~.` | lik_ratio | 0.052 | 0.936 | 0.058 | 0.1 | 0.9 | ok |
| SeqOneByOne:Efron | 200 | `~.` | lik_ratio | 0.043 | 0.957 | -0.012 | 0.0625 | 0.938 | ok |
| SeqOneByOne:Efron | 1000 | `~.` | lik_ratio | 0.047 | 0.953 | -0.043 | 0.0525 | 0.948 | ok |
| SeqOneByOne:Efron | 50 | `~.` | rand | 0.054 |  | 0.058 | 0.05 | 0.95 | ok |
| SeqOneByOne:Efron | 200 | `~.` | rand | 0.04 |  | -0.012 | 0.05 | 0.95 | ok |
| SeqOneByOne:Efron | 1000 | `~.` | rand | 0.048 |  | -0.043 | 0.05 | 0.95 | ok |
| SeqOneByOne:Efron | 50 | `~.` | score | 0.047 | 0.953 | 0.058 | 0.1 | 0.9 | ok |
| SeqOneByOne:Efron | 200 | `~.` | score | 0.042 | 0.958 | -0.012 | 0.0625 | 0.938 | ok |
| SeqOneByOne:Efron | 1000 | `~.` | score | 0.047 | 0.953 | -0.043 | 0.0525 | 0.948 | ok |
| SeqOneByOne:Efron | 50 | `~.` | wald | 0.039 | 0.961 | 0.058 | 0.1 | 0.9 | ok |
| SeqOneByOne:Efron | 200 | `~.` | wald | 0.04 | 0.96 | -0.012 | 0.0625 | 0.938 | ok |
| SeqOneByOne:Efron | 1000 | `~.` | wald | 0.046 | 0.954 | -0.043 | 0.0525 | 0.948 | ok |
| SeqOneByOne:Efron | 50 | `~1` | gradient | 0.055 | 0.945 | 0.034 | 0.1 | 0.9 | ok |
| SeqOneByOne:Efron | 200 | `~1` | gradient | 0.051 | 0.949 | 0.0039 | 0.0625 | 0.938 | ok |
| SeqOneByOne:Efron | 1000 | `~1` | gradient | 0.041 | 0.959 | -0.031 | 0.0525 | 0.948 | ok |
| SeqOneByOne:Efron | 50 | `~1` | lik_ratio | 0.043 | 0.956 | 0.034 | 0.1 | 0.9 | ok |
| SeqOneByOne:Efron | 200 | `~1` | lik_ratio | 0.049 | 0.951 | 0.0039 | 0.0625 | 0.938 | ok |
| SeqOneByOne:Efron | 1000 | `~1` | lik_ratio | 0.041 | 0.959 | -0.031 | 0.0525 | 0.948 | ok |
| SeqOneByOne:Efron | 50 | `~1` | rand | 0.041 |  | 0.034 | 0.05 | 0.95 | ok |
| SeqOneByOne:Efron | 200 | `~1` | rand | 0.046 |  | 0.0039 | 0.05 | 0.95 | ok |
| SeqOneByOne:Efron | 1000 | `~1` | rand | 0.037 |  | -0.031 | 0.05 | 0.95 | ok |
| SeqOneByOne:Efron | 50 | `~1` | score | 0.043 | 0.957 | 0.034 | 0.1 | 0.9 | ok |
| SeqOneByOne:Efron | 200 | `~1` | score | 0.049 | 0.951 | 0.0039 | 0.0625 | 0.938 | ok |
| SeqOneByOne:Efron | 1000 | `~1` | score | 0.041 | 0.959 | -0.031 | 0.0525 | 0.948 | ok |
| SeqOneByOne:Efron | 50 | `~1` | wald | 0.036 | 0.964 | 0.034 | 0.1 | 0.9 | ok |
| SeqOneByOne:Efron | 200 | `~1` | wald | 0.045 | 0.955 | 0.0039 | 0.0625 | 0.938 | ok |
| SeqOneByOne:Efron | 1000 | `~1` | wald | 0.041 | 0.959 | -0.031 | 0.0525 | 0.948 | ok |
| SeqOneByOne:iBCRD | 50 | `~.` | gradient | 0.072 | 0.928 | 0.042 | 0.1 | 0.9 | ok |
| SeqOneByOne:iBCRD | 200 | `~.` | gradient | 0.055 | 0.945 | -0.0054 | 0.0625 | 0.938 | ok |
| SeqOneByOne:iBCRD | 1000 | `~.` | gradient | 0.053 | 0.947 | -0.037 | 0.0525 | 0.948 | ok |
| SeqOneByOne:iBCRD | 50 | `~.` | lik_ratio | 0.043 | 0.951 | 0.042 | 0.1 | 0.9 | ok |
| SeqOneByOne:iBCRD | 200 | `~.` | lik_ratio | 0.052 | 0.948 | -0.0054 | 0.0625 | 0.938 | ok |
| SeqOneByOne:iBCRD | 1000 | `~.` | lik_ratio | 0.051 | 0.949 | -0.037 | 0.0525 | 0.948 | ok |
| SeqOneByOne:iBCRD | 50 | `~.` | rand | 0.04 |  | 0.042 | 0.05 | 0.95 | ok |
| SeqOneByOne:iBCRD | 200 | `~.` | rand | 0.049 |  | -0.0054 | 0.05 | 0.95 | ok |
| SeqOneByOne:iBCRD | 1000 | `~.` | rand | 0.049 |  | -0.037 | 0.05 | 0.95 | ok |
| SeqOneByOne:iBCRD | 50 | `~.` | score | 0.036 | 0.964 | 0.042 | 0.1 | 0.9 | ok |
| SeqOneByOne:iBCRD | 200 | `~.` | score | 0.052 | 0.948 | -0.0054 | 0.0625 | 0.938 | ok |
| SeqOneByOne:iBCRD | 1000 | `~.` | score | 0.051 | 0.949 | -0.037 | 0.0525 | 0.948 | ok |
| SeqOneByOne:iBCRD | 50 | `~.` | wald | 0.034 | 0.966 | 0.042 | 0.1 | 0.9 | ok |
| SeqOneByOne:iBCRD | 200 | `~.` | wald | 0.052 | 0.948 | -0.0054 | 0.0625 | 0.938 | ok |
| SeqOneByOne:iBCRD | 1000 | `~.` | wald | 0.051 | 0.949 | -0.037 | 0.0525 | 0.948 | ok |
| SeqOneByOne:iBCRD | 50 | `~1` | gradient | 0.05 | 0.95 | 0.024 | 0.1 | 0.9 | ok |
| SeqOneByOne:iBCRD | 200 | `~1` | gradient | 0.053 | 0.947 | 0.011 | 0.0625 | 0.938 | ok |
| SeqOneByOne:iBCRD | 1000 | `~1` | gradient | 0.047 | 0.953 | -0.041 | 0.0525 | 0.948 | ok |
| SeqOneByOne:iBCRD | 50 | `~1` | lik_ratio | 0.039 | 0.961 | 0.024 | 0.1 | 0.9 | ok |
| SeqOneByOne:iBCRD | 200 | `~1` | lik_ratio | 0.047 | 0.953 | 0.011 | 0.0625 | 0.938 | ok |
| SeqOneByOne:iBCRD | 1000 | `~1` | lik_ratio | 0.046 | 0.954 | -0.041 | 0.0525 | 0.948 | ok |
| SeqOneByOne:iBCRD | 50 | `~1` | rand | 0.033 |  | 0.024 | 0.05 | 0.95 | ok |
| SeqOneByOne:iBCRD | 200 | `~1` | rand | 0.038 |  | 0.011 | 0.05 | 0.95 | ok |
| SeqOneByOne:iBCRD | 1000 | `~1` | rand | 0.041 |  | -0.041 | 0.05 | 0.95 | ok |
| SeqOneByOne:iBCRD | 50 | `~1` | score | 0.037 | 0.963 | 0.024 | 0.1 | 0.9 | ok |
| SeqOneByOne:iBCRD | 200 | `~1` | score | 0.047 | 0.953 | 0.011 | 0.0625 | 0.938 | ok |
| SeqOneByOne:iBCRD | 1000 | `~1` | score | 0.046 | 0.954 | -0.041 | 0.0525 | 0.948 | ok |
| SeqOneByOne:iBCRD | 50 | `~1` | wald | 0.031 | 0.969 | 0.024 | 0.1 | 0.9 | ok |
| SeqOneByOne:iBCRD | 200 | `~1` | wald | 0.046 | 0.954 | 0.011 | 0.0625 | 0.938 | ok |
| SeqOneByOne:iBCRD | 1000 | `~1` | wald | 0.045 | 0.955 | -0.041 | 0.0525 | 0.948 | ok |
| SeqOneByOne:iBCRD@0.2 | 50 | `~.` | gradient | 0.106 | 0.894 | 0.022 | 0.1 | 0.9 | ok |
| SeqOneByOne:iBCRD@0.2 | 200 | `~.` | gradient | 0.058 | 0.942 | 0.044 | 0.1 | 0.9 | ok |
| SeqOneByOne:iBCRD@0.2 | 1000 | `~.` | gradient | 0.043 | 0.957 | 0.017 | 0.0625 | 0.938 | ok |
| SeqOneByOne:iBCRD@0.2 | 50 | `~.` | lik_ratio | 0.072 | 0.926 | 0.022 | 0.1 | 0.9 | ok |
| SeqOneByOne:iBCRD@0.2 | 200 | `~.` | lik_ratio | 0.049 | 0.951 | 0.044 | 0.1 | 0.9 | ok |
| SeqOneByOne:iBCRD@0.2 | 1000 | `~.` | lik_ratio | 0.047 | 0.953 | 0.017 | 0.0625 | 0.938 | ok |
| SeqOneByOne:iBCRD@0.2 | 50 | `~.` | rand | 0.073 |  | 0.022 | 0.05 | 0.95 | ok |
| SeqOneByOne:iBCRD@0.2 | 200 | `~.` | rand | 0.051 |  | 0.044 | 0.05 | 0.95 | ok |
| SeqOneByOne:iBCRD@0.2 | 1000 | `~.` | rand | 0.037 |  | 0.017 | 0.05 | 0.95 | ok |
| SeqOneByOne:iBCRD@0.2 | 50 | `~.` | score | 0.062 | 0.939 | 0.022 | 0.1 | 0.9 | ok |
| SeqOneByOne:iBCRD@0.2 | 200 | `~.` | score | 0.046 | 0.954 | 0.044 | 0.1 | 0.9 | ok |
| SeqOneByOne:iBCRD@0.2 | 1000 | `~.` | score | 0.046 | 0.954 | 0.017 | 0.0625 | 0.938 | ok |
| SeqOneByOne:iBCRD@0.2 | 50 | `~.` | wald | 0.069 | 0.931 | 0.022 | 0.1 | 0.9 | ok |
| SeqOneByOne:iBCRD@0.2 | 200 | `~.` | wald | 0.048 | 0.952 | 0.044 | 0.1 | 0.9 | ok |
| SeqOneByOne:iBCRD@0.2 | 1000 | `~.` | wald | 0.044 | 0.956 | 0.017 | 0.0625 | 0.938 | ok |
| SeqOneByOne:iBCRD@0.2 | 50 | `~1` | gradient | 0.08 | 0.92 | 0.03 | 0.1 | 0.9 | ok |
| SeqOneByOne:iBCRD@0.2 | 200 | `~1` | gradient | 0.046 | 0.954 | 0.046 | 0.1 | 0.9 | ok |
| SeqOneByOne:iBCRD@0.2 | 1000 | `~1` | gradient | 0.049 | 0.951 | 0.038 | 0.0625 | 0.938 | ok |
| SeqOneByOne:iBCRD@0.2 | 50 | `~1` | lik_ratio | 0.062 | 0.949 | 0.03 | 0.1 | 0.9 | ok |
| SeqOneByOne:iBCRD@0.2 | 200 | `~1` | lik_ratio | 0.045 | 0.955 | 0.046 | 0.1 | 0.9 | ok |
| SeqOneByOne:iBCRD@0.2 | 1000 | `~1` | lik_ratio | 0.05 | 0.95 | 0.038 | 0.0625 | 0.938 | ok |
| SeqOneByOne:iBCRD@0.2 | 50 | `~1` | rand | 0.043 |  | 0.03 | 0.05 | 0.95 | ok |
| SeqOneByOne:iBCRD@0.2 | 200 | `~1` | rand | 0.037 |  | 0.046 | 0.05 | 0.95 | ok |
| SeqOneByOne:iBCRD@0.2 | 1000 | `~1` | rand | 0.048 |  | 0.038 | 0.05 | 0.95 | ok |
| SeqOneByOne:iBCRD@0.2 | 50 | `~1` | score | 0.058 | 0.954 | 0.03 | 0.1 | 0.9 | ok |
| SeqOneByOne:iBCRD@0.2 | 200 | `~1` | score | 0.044 | 0.956 | 0.046 | 0.1 | 0.9 | ok |
| SeqOneByOne:iBCRD@0.2 | 1000 | `~1` | score | 0.049 | 0.951 | 0.038 | 0.0625 | 0.938 | ok |
| SeqOneByOne:iBCRD@0.2 | 50 | `~1` | wald | 0.06 | 0.94 | 0.03 | 0.1 | 0.9 | ok |
| SeqOneByOne:iBCRD@0.2 | 200 | `~1` | wald | 0.043 | 0.957 | 0.046 | 0.1 | 0.9 | ok |
| SeqOneByOne:iBCRD@0.2 | 1000 | `~1` | wald | 0.048 | 0.952 | 0.038 | 0.0625 | 0.938 | ok |
| SeqOneByOne:KK14 | 50 | `~.` | gradient | 0.08 | 0.92 | -0.036 | 0.1 | 0.9 | ok |
| SeqOneByOne:KK14 | 200 | `~.` | gradient | 0.05 | 0.95 | 0.026 | 0.0625 | 0.938 | ok |
| SeqOneByOne:KK14 | 1000 | `~.` | gradient | 0.058 | 0.942 | 0.0092 | 0.0525 | 0.948 | ok |
| SeqOneByOne:KK14 | 50 | `~.` | lik_ratio | 0.04 | 0.947 | -0.036 | 0.1 | 0.9 | ok |
| SeqOneByOne:KK14 | 200 | `~.` | lik_ratio | 0.043 | 0.957 | 0.026 | 0.0625 | 0.938 | ok |
| SeqOneByOne:KK14 | 1000 | `~.` | lik_ratio | 0.057 | 0.943 | 0.0092 | 0.0525 | 0.948 | ok |
| SeqOneByOne:KK14 | 50 | `~.` | rand | 0.051 |  | -0.036 | 0.05 | 0.95 | ok |
| SeqOneByOne:KK14 | 200 | `~.` | rand | 0.041 |  | 0.026 | 0.05 | 0.95 | ok |
| SeqOneByOne:KK14 | 1000 | `~.` | rand | 0.052 |  | 0.0092 | 0.05 | 0.95 | ok |
| SeqOneByOne:KK14 | 50 | `~.` | score | 0.037 | 0.963 | -0.036 | 0.1 | 0.9 | ok |
| SeqOneByOne:KK14 | 200 | `~.` | score | 0.042 | 0.958 | 0.026 | 0.0625 | 0.938 | ok |
| SeqOneByOne:KK14 | 1000 | `~.` | score | 0.057 | 0.943 | 0.0092 | 0.0525 | 0.948 | ok |
| SeqOneByOne:KK14 | 50 | `~.` | wald | 0.028 | 0.972 | -0.036 | 0.1 | 0.9 | ok |
| SeqOneByOne:KK14 | 200 | `~.` | wald | 0.039 | 0.961 | 0.026 | 0.0625 | 0.938 | ok |
| SeqOneByOne:KK14 | 1000 | `~.` | wald | 0.056 | 0.944 | 0.0092 | 0.0525 | 0.948 | ok |
| SeqOneByOne:KK14 | 50 | `~1` | gradient | 0.048 | 0.952 | -0.043 | 0.1 | 0.9 | ok |
| SeqOneByOne:KK14 | 200 | `~1` | gradient | 0.031 | 0.969 | 0.028 | 0.0625 | 0.938 | ok |
| SeqOneByOne:KK14 | 1000 | `~1` | gradient | 0.036 | 0.964 | 0.0073 | 0.0525 | 0.948 | ok |
| SeqOneByOne:KK14 | 50 | `~1` | lik_ratio | 0.039 | 0.961 | -0.043 | 0.1 | 0.9 | ok |
| SeqOneByOne:KK14 | 200 | `~1` | lik_ratio | 0.029 | 0.971 | 0.028 | 0.0625 | 0.938 | ok |
| SeqOneByOne:KK14 | 1000 | `~1` | lik_ratio | 0.036 | 0.964 | 0.0073 | 0.0525 | 0.948 | ok |
| SeqOneByOne:KK14 | 50 | `~1` | rand | 0.049 |  | -0.043 | 0.05 | 0.95 | ok |
| SeqOneByOne:KK14 | 200 | `~1` | rand | 0.044 |  | 0.028 | 0.05 | 0.95 | ok |
| SeqOneByOne:KK14 | 1000 | `~1` | rand | 0.051 |  | 0.0073 | 0.05 | 0.95 | ok |
| SeqOneByOne:KK14 | 50 | `~1` | score | 0.037 | 0.963 | -0.043 | 0.1 | 0.9 | ok |
| SeqOneByOne:KK14 | 200 | `~1` | score | 0.029 | 0.971 | 0.028 | 0.0625 | 0.938 | ok |
| SeqOneByOne:KK14 | 1000 | `~1` | score | 0.036 | 0.964 | 0.0073 | 0.0525 | 0.948 | ok |
| SeqOneByOne:KK14 | 50 | `~1` | wald | 0.036 | 0.964 | -0.043 | 0.1 | 0.9 | ok |
| SeqOneByOne:KK14 | 200 | `~1` | wald | 0.044 | 0.956 | 0.028 | 0.0625 | 0.938 | ok |
| SeqOneByOne:KK14 | 1000 | `~1` | wald | 0.055 | 0.945 | 0.0073 | 0.0525 | 0.948 | ok |
| SeqOneByOne:KK21 | 50 | `~.` | gradient | 0.058 | 0.942 | -0.0066 | 0.1 | 0.9 | ok |
| SeqOneByOne:KK21 | 200 | `~.` | gradient | 0.052 | 0.948 | 0.021 | 0.0625 | 0.938 | ok |
| SeqOneByOne:KK21 | 1000 | `~.` | gradient | 0.05 | 0.95 | 0.029 | 0.0525 | 0.948 | ok |
| SeqOneByOne:KK21 | 50 | `~.` | lik_ratio | 0.029 | 0.962 | -0.0066 | 0.1 | 0.9 | ok |
| SeqOneByOne:KK21 | 200 | `~.` | lik_ratio | 0.044 | 0.956 | 0.021 | 0.0625 | 0.938 | ok |
| SeqOneByOne:KK21 | 1000 | `~.` | lik_ratio | 0.047 | 0.953 | 0.029 | 0.0525 | 0.948 | ok |
| SeqOneByOne:KK21 | 50 | `~.` | rand | 0.032 |  | -0.0066 | 0.05 | 0.95 | ok |
| SeqOneByOne:KK21 | 200 | `~.` | rand | 0.044 |  | 0.021 | 0.05 | 0.95 | ok |
| SeqOneByOne:KK21 | 1000 | `~.` | rand | 0.04 |  | 0.029 | 0.05 | 0.95 | ok |
| SeqOneByOne:KK21 | 50 | `~.` | score | 0.028 | 0.972 | -0.0066 | 0.1 | 0.9 | ok |
| SeqOneByOne:KK21 | 200 | `~.` | score | 0.044 | 0.956 | 0.021 | 0.0625 | 0.938 | ok |
| SeqOneByOne:KK21 | 1000 | `~.` | score | 0.045 | 0.955 | 0.029 | 0.0525 | 0.948 | ok |
| SeqOneByOne:KK21 | 50 | `~.` | wald | 0.018 | 0.982 | -0.0066 | 0.1 | 0.9 | ok |
| SeqOneByOne:KK21 | 200 | `~.` | wald | 0.041 | 0.959 | 0.021 | 0.0625 | 0.938 | ok |
| SeqOneByOne:KK21 | 1000 | `~.` | wald | 0.043 | 0.957 | 0.029 | 0.0525 | 0.948 | ok |
| SeqOneByOne:KK21 | 50 | `~1` | gradient | 0.025 | 0.975 | -0.029 | 0.1 | 0.9 | ok |
| SeqOneByOne:KK21 | 200 | `~1` | gradient | 0.036 | 0.964 | 0.012 | 0.0625 | 0.938 | ok |
| SeqOneByOne:KK21 | 1000 | `~1` | gradient | 0.029 | 0.971 | 0.032 | 0.0525 | 0.948 | ok |
| SeqOneByOne:KK21 | 50 | `~1` | lik_ratio | 0.018 | 0.982 | -0.029 | 0.1 | 0.9 | ok |
| SeqOneByOne:KK21 | 200 | `~1` | lik_ratio | 0.035 | 0.965 | 0.012 | 0.0625 | 0.938 | ok |
| SeqOneByOne:KK21 | 1000 | `~1` | lik_ratio | 0.029 | 0.971 | 0.032 | 0.0525 | 0.948 | ok |
| SeqOneByOne:KK21 | 50 | `~1` | rand | 0.033 |  | -0.029 | 0.05 | 0.95 | ok |
| SeqOneByOne:KK21 | 200 | `~1` | rand | 0.043 |  | 0.012 | 0.05 | 0.95 | ok |
| SeqOneByOne:KK21 | 1000 | `~1` | rand | 0.041 |  | 0.032 | 0.05 | 0.95 | ok |
| SeqOneByOne:KK21 | 50 | `~1` | score | 0.016 | 0.984 | -0.029 | 0.1 | 0.9 | ok |
| SeqOneByOne:KK21 | 200 | `~1` | score | 0.035 | 0.965 | 0.012 | 0.0625 | 0.938 | ok |
| SeqOneByOne:KK21 | 1000 | `~1` | score | 0.029 | 0.971 | 0.032 | 0.0525 | 0.948 | ok |
| SeqOneByOne:KK21 | 50 | `~1` | wald | 0.024 | 0.976 | -0.029 | 0.1 | 0.9 | ok |
| SeqOneByOne:KK21 | 200 | `~1` | wald | 0.044 | 0.956 | 0.012 | 0.0625 | 0.938 | ok |
| SeqOneByOne:KK21 | 1000 | `~1` | wald | 0.048 | 0.952 | 0.032 | 0.0525 | 0.948 | ok |
| SeqOneByOne:KK21stepwise | 50 | `~.` | gradient | 0.061 | 0.939 | -0.053 | 0.1 | 0.9 | ok |
| SeqOneByOne:KK21stepwise | 200 | `~.` | gradient | 0.043 | 0.957 | 0.051 | 0.0625 | 0.938 | ok |
| SeqOneByOne:KK21stepwise | 1000 | `~.` | gradient | 0.049 | 0.951 | 0.058 | 0.0525 | 0.948 | ok |
| SeqOneByOne:KK21stepwise | 50 | `~.` | lik_ratio | 0.034 | 0.957 | -0.053 | 0.1 | 0.9 | ok |
| SeqOneByOne:KK21stepwise | 200 | `~.` | lik_ratio | 0.037 | 0.963 | 0.051 | 0.0625 | 0.938 | ok |
| SeqOneByOne:KK21stepwise | 1000 | `~.` | lik_ratio | 0.049 | 0.951 | 0.058 | 0.0525 | 0.948 | ok |
| SeqOneByOne:KK21stepwise | 50 | `~.` | rand | 0.042 |  | -0.053 | 0.05 | 0.95 | ok |
| SeqOneByOne:KK21stepwise | 200 | `~.` | rand | 0.039 |  | 0.051 | 0.05 | 0.95 | ok |
| SeqOneByOne:KK21stepwise | 1000 | `~.` | rand | 0.047 |  | 0.058 | 0.05 | 0.95 | ok |
| SeqOneByOne:KK21stepwise | 50 | `~.` | score | 0.031 | 0.969 | -0.053 | 0.1 | 0.9 | ok |
| SeqOneByOne:KK21stepwise | 200 | `~.` | score | 0.037 | 0.963 | 0.051 | 0.0625 | 0.938 | ok |
| SeqOneByOne:KK21stepwise | 1000 | `~.` | score | 0.049 | 0.951 | 0.058 | 0.0525 | 0.948 | ok |
| SeqOneByOne:KK21stepwise | 50 | `~.` | wald | 0.021 | 0.979 | -0.053 | 0.1 | 0.9 | ok |
| SeqOneByOne:KK21stepwise | 200 | `~.` | wald | 0.033 | 0.967 | 0.051 | 0.0625 | 0.938 | ok |
| SeqOneByOne:KK21stepwise | 1000 | `~.` | wald | 0.047 | 0.953 | 0.058 | 0.0525 | 0.948 | ok |
| SeqOneByOne:KK21stepwise | 50 | `~1` | gradient | 0.047 | 0.953 | -0.051 | 0.1 | 0.9 | ok |
| SeqOneByOne:KK21stepwise | 200 | `~1` | gradient | 0.022 | 0.978 | 0.029 | 0.0625 | 0.938 | ok |
| SeqOneByOne:KK21stepwise | 1000 | `~1` | gradient | 0.03 | 0.97 | 0.065 | 0.0525 | 0.948 | ok |
| SeqOneByOne:KK21stepwise | 50 | `~1` | lik_ratio | 0.035 | 0.963 | -0.051 | 0.1 | 0.9 | ok |
| SeqOneByOne:KK21stepwise | 200 | `~1` | lik_ratio | 0.02 | 0.98 | 0.029 | 0.0625 | 0.938 | ok |
| SeqOneByOne:KK21stepwise | 1000 | `~1` | lik_ratio | 0.029 | 0.971 | 0.065 | 0.0525 | 0.948 | ok |
| SeqOneByOne:KK21stepwise | 50 | `~1` | rand | 0.05 |  | -0.051 | 0.05 | 0.95 | ok |
| SeqOneByOne:KK21stepwise | 200 | `~1` | rand | 0.043 |  | 0.029 | 0.05 | 0.95 | ok |
| SeqOneByOne:KK21stepwise | 1000 | `~1` | rand | 0.051 |  | 0.065 | 0.05 | 0.95 | ok |
| SeqOneByOne:KK21stepwise | 50 | `~1` | score | 0.035 | 0.965 | -0.051 | 0.1 | 0.9 | ok |
| SeqOneByOne:KK21stepwise | 200 | `~1` | score | 0.019 | 0.981 | 0.029 | 0.0625 | 0.938 | ok |
| SeqOneByOne:KK21stepwise | 1000 | `~1` | score | 0.029 | 0.971 | 0.065 | 0.0525 | 0.948 | ok |
| SeqOneByOne:KK21stepwise | 50 | `~1` | wald | 0.033 | 0.967 | -0.051 | 0.1 | 0.9 | ok |
| SeqOneByOne:KK21stepwise | 200 | `~1` | wald | 0.035 | 0.965 | 0.029 | 0.0625 | 0.938 | ok |
| SeqOneByOne:KK21stepwise | 1000 | `~1` | wald | 0.05 | 0.95 | 0.065 | 0.0525 | 0.948 | ok |
| SeqOneByOne:PocockSimon | 50 | `~.` | gradient | 0.08 | 0.92 | -0.0057 | 0.1 | 0.9 | ok |
| SeqOneByOne:PocockSimon | 200 | `~.` | gradient | 0.061 | 0.939 | -0.014 | 0.0625 | 0.938 | ok |
| SeqOneByOne:PocockSimon | 1000 | `~.` | gradient | 0.061 | 0.939 | 0.042 | 0.0525 | 0.948 | ok |
| SeqOneByOne:PocockSimon | 50 | `~.` | lik_ratio | 0.05 | 0.944 | -0.0057 | 0.1 | 0.9 | ok |
| SeqOneByOne:PocockSimon | 200 | `~.` | lik_ratio | 0.052 | 0.948 | -0.014 | 0.0625 | 0.938 | ok |
| SeqOneByOne:PocockSimon | 1000 | `~.` | lik_ratio | 0.058 | 0.942 | 0.042 | 0.0525 | 0.948 | ok |
| SeqOneByOne:PocockSimon | 50 | `~.` | rand | 0.05 |  | -0.0057 | 0.05 | 0.95 | ok |
| SeqOneByOne:PocockSimon | 200 | `~.` | rand | 0.052 |  | -0.014 | 0.05 | 0.95 | ok |
| SeqOneByOne:PocockSimon | 1000 | `~.` | rand | 0.052 |  | 0.042 | 0.05 | 0.95 | ok |
| SeqOneByOne:PocockSimon | 50 | `~.` | score | 0.048 | 0.952 | -0.0057 | 0.1 | 0.9 | ok |
| SeqOneByOne:PocockSimon | 200 | `~.` | score | 0.05 | 0.95 | -0.014 | 0.0625 | 0.938 | ok |
| SeqOneByOne:PocockSimon | 1000 | `~.` | score | 0.058 | 0.942 | 0.042 | 0.0525 | 0.948 | ok |
| SeqOneByOne:PocockSimon | 50 | `~.` | wald | 0.04 | 0.96 | -0.0057 | 0.1 | 0.9 | ok |
| SeqOneByOne:PocockSimon | 200 | `~.` | wald | 0.049 | 0.951 | -0.014 | 0.0625 | 0.938 | ok |
| SeqOneByOne:PocockSimon | 1000 | `~.` | wald | 0.058 | 0.942 | 0.042 | 0.0525 | 0.948 | ok |
| SeqOneByOne:PocockSimon | 50 | `~1` | gradient | 0.055 | 0.945 | -0.015 | 0.1 | 0.9 | ok |
| SeqOneByOne:PocockSimon | 200 | `~1` | gradient | 0.056 | 0.944 | -0.041 | 0.0625 | 0.938 | ok |
| SeqOneByOne:PocockSimon | 1000 | `~1` | gradient | 0.043 | 0.957 | 0.028 | 0.0525 | 0.948 | ok |
| SeqOneByOne:PocockSimon | 50 | `~1` | lik_ratio | 0.042 | 0.958 | -0.015 | 0.1 | 0.9 | ok |
| SeqOneByOne:PocockSimon | 200 | `~1` | lik_ratio | 0.054 | 0.946 | -0.041 | 0.0625 | 0.938 | ok |
| SeqOneByOne:PocockSimon | 1000 | `~1` | lik_ratio | 0.043 | 0.957 | 0.028 | 0.0525 | 0.948 | ok |
| SeqOneByOne:PocockSimon | 50 | `~1` | rand | 0.045 |  | -0.015 | 0.05 | 0.95 | ok |
| SeqOneByOne:PocockSimon | 200 | `~1` | rand | 0.048 |  | -0.041 | 0.05 | 0.95 | ok |
| SeqOneByOne:PocockSimon | 1000 | `~1` | rand | 0.044 |  | 0.028 | 0.05 | 0.95 | ok |
| SeqOneByOne:PocockSimon | 50 | `~1` | score | 0.039 | 0.961 | -0.015 | 0.1 | 0.9 | ok |
| SeqOneByOne:PocockSimon | 200 | `~1` | score | 0.054 | 0.946 | -0.041 | 0.0625 | 0.938 | ok |
| SeqOneByOne:PocockSimon | 1000 | `~1` | score | 0.042 | 0.958 | 0.028 | 0.0525 | 0.948 | ok |
| SeqOneByOne:PocockSimon | 50 | `~1` | wald | 0.032 | 0.968 | -0.015 | 0.1 | 0.9 | ok |
| SeqOneByOne:PocockSimon | 200 | `~1` | wald | 0.053 | 0.947 | -0.041 | 0.0625 | 0.938 | ok |
| SeqOneByOne:PocockSimon | 1000 | `~1` | wald | 0.042 | 0.958 | 0.028 | 0.0525 | 0.948 | ok |
| SeqOneByOne:RandomBlockSize | 50 | `~.` | gradient | 0.08 | 0.92 | 0.031 | 0.1 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize | 200 | `~.` | gradient | 0.07 | 0.93 | 0.039 | 0.0625 | 0.938 | ok |
| SeqOneByOne:RandomBlockSize | 1000 | `~.` | gradient | 0.059 | 0.941 | 0.0033 | 0.0525 | 0.948 | ok |
| SeqOneByOne:RandomBlockSize | 50 | `~.` | lik_ratio | 0.046 | 0.939 | 0.031 | 0.1 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize | 200 | `~.` | lik_ratio | 0.064 | 0.936 | 0.039 | 0.0625 | 0.938 | ok |
| SeqOneByOne:RandomBlockSize | 1000 | `~.` | lik_ratio | 0.059 | 0.941 | 0.0033 | 0.0525 | 0.948 | ok |
| SeqOneByOne:RandomBlockSize | 50 | `~.` | rand | 0.052 |  | 0.031 | 0.05 | 0.95 | ok |
| SeqOneByOne:RandomBlockSize | 200 | `~.` | rand | 0.058 |  | 0.039 | 0.05 | 0.95 | ok |
| SeqOneByOne:RandomBlockSize | 1000 | `~.` | rand | 0.052 |  | 0.0033 | 0.05 | 0.95 | ok |
| SeqOneByOne:RandomBlockSize | 50 | `~.` | score | 0.041 | 0.959 | 0.031 | 0.1 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize | 200 | `~.` | score | 0.063 | 0.937 | 0.039 | 0.0625 | 0.938 | ok |
| SeqOneByOne:RandomBlockSize | 1000 | `~.` | score | 0.059 | 0.941 | 0.0033 | 0.0525 | 0.948 | ok |
| SeqOneByOne:RandomBlockSize | 50 | `~.` | wald | 0.04 | 0.96 | 0.031 | 0.1 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize | 200 | `~.` | wald | 0.059 | 0.941 | 0.039 | 0.0625 | 0.938 | ok |
| SeqOneByOne:RandomBlockSize | 1000 | `~.` | wald | 0.059 | 0.941 | 0.0033 | 0.0525 | 0.948 | ok |
| SeqOneByOne:RandomBlockSize | 50 | `~1` | gradient | 0.068 | 0.932 | 0.011 | 0.1 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize | 200 | `~1` | gradient | 0.053 | 0.947 | 0.032 | 0.0625 | 0.938 | ok |
| SeqOneByOne:RandomBlockSize | 1000 | `~1` | gradient | 0.046 | 0.954 | -0.014 | 0.0525 | 0.948 | ok |
| SeqOneByOne:RandomBlockSize | 50 | `~1` | lik_ratio | 0.052 | 0.948 | 0.011 | 0.1 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize | 200 | `~1` | lik_ratio | 0.052 | 0.948 | 0.032 | 0.0625 | 0.938 | ok |
| SeqOneByOne:RandomBlockSize | 1000 | `~1` | lik_ratio | 0.045 | 0.955 | -0.014 | 0.0525 | 0.948 | ok |
| SeqOneByOne:RandomBlockSize | 50 | `~1` | rand | 0.051 |  | 0.011 | 0.05 | 0.95 | ok |
| SeqOneByOne:RandomBlockSize | 200 | `~1` | rand | 0.052 |  | 0.032 | 0.05 | 0.95 | ok |
| SeqOneByOne:RandomBlockSize | 1000 | `~1` | rand | 0.046 |  | -0.014 | 0.05 | 0.95 | ok |
| SeqOneByOne:RandomBlockSize | 50 | `~1` | score | 0.05 | 0.95 | 0.011 | 0.1 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize | 200 | `~1` | score | 0.051 | 0.949 | 0.032 | 0.0625 | 0.938 | ok |
| SeqOneByOne:RandomBlockSize | 1000 | `~1` | score | 0.045 | 0.955 | -0.014 | 0.0525 | 0.948 | ok |
| SeqOneByOne:RandomBlockSize | 50 | `~1` | wald | 0.045 | 0.955 | 0.011 | 0.1 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize | 200 | `~1` | wald | 0.05 | 0.95 | 0.032 | 0.0625 | 0.938 | ok |
| SeqOneByOne:RandomBlockSize | 1000 | `~1` | wald | 0.044 | 0.956 | -0.014 | 0.0525 | 0.948 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | `~.` | gradient | 0.072 | 0.928 | 0.057 | 0.1 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | `~.` | gradient | 0.055 | 0.945 | 0.0003 | 0.1 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 1000 | `~.` | gradient | 0.062 | 0.938 | -0.015 | 0.0625 | 0.938 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | `~.` | lik_ratio | 0.044 | 0.96 | 0.057 | 0.1 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | `~.` | lik_ratio | 0.049 | 0.951 | 0.0003 | 0.1 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 1000 | `~.` | lik_ratio | 0.063 | 0.937 | -0.015 | 0.0625 | 0.938 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | `~.` | rand | 0.041 |  | 0.057 | 0.05 | 0.95 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | `~.` | rand | 0.05 |  | 0.0003 | 0.05 | 0.95 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 1000 | `~.` | rand | 0.057 |  | -0.015 | 0.05 | 0.95 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | `~.` | score | 0.033 | 0.965 | 0.057 | 0.1 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | `~.` | score | 0.047 | 0.953 | 0.0003 | 0.1 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 1000 | `~.` | score | 0.062 | 0.938 | -0.015 | 0.0625 | 0.938 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | `~.` | wald | 0.043 | 0.957 | 0.057 | 0.1 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | `~.` | wald | 0.047 | 0.953 | 0.0003 | 0.1 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 1000 | `~.` | wald | 0.061 | 0.939 | -0.015 | 0.0625 | 0.938 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | `~1` | gradient | 0.061 | 0.939 | 0.055 | 0.1 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | `~1` | gradient | 0.053 | 0.947 | -0.011 | 0.1 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 1000 | `~1` | gradient | 0.057 | 0.943 | -0.011 | 0.0625 | 0.938 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | `~1` | lik_ratio | 0.044 | 0.971 | 0.055 | 0.1 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | `~1` | lik_ratio | 0.052 | 0.948 | -0.011 | 0.1 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 1000 | `~1` | lik_ratio | 0.059 | 0.941 | -0.011 | 0.0625 | 0.938 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | `~1` | rand | 0.038 |  | 0.055 | 0.05 | 0.95 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | `~1` | rand | 0.046 |  | -0.011 | 0.05 | 0.95 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 1000 | `~1` | rand | 0.057 |  | -0.011 | 0.05 | 0.95 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | `~1` | score | 0.036 | 0.976 | 0.055 | 0.1 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | `~1` | score | 0.048 | 0.952 | -0.011 | 0.1 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 1000 | `~1` | score | 0.059 | 0.941 | -0.011 | 0.0625 | 0.938 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | `~1` | wald | 0.036 | 0.964 | 0.055 | 0.1 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | `~1` | wald | 0.045 | 0.955 | -0.011 | 0.1 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 1000 | `~1` | wald | 0.054 | 0.946 | -0.011 | 0.0625 | 0.938 | ok |
| SeqOneByOne:SPBR | 50 | `~.` | gradient | 0.067 | 0.933 | -0.035 | 0.1 | 0.9 | ok |
| SeqOneByOne:SPBR | 200 | `~.` | gradient | 0.05 | 0.95 | 0.012 | 0.0625 | 0.938 | ok |
| SeqOneByOne:SPBR | 1000 | `~.` | gradient | 0.051 | 0.949 | 0.015 | 0.0525 | 0.948 | ok |
| SeqOneByOne:SPBR | 50 | `~.` | lik_ratio | 0.041 | 0.95 | -0.035 | 0.1 | 0.9 | ok |
| SeqOneByOne:SPBR | 200 | `~.` | lik_ratio | 0.046 | 0.954 | 0.012 | 0.0625 | 0.938 | ok |
| SeqOneByOne:SPBR | 1000 | `~.` | lik_ratio | 0.047 | 0.953 | 0.015 | 0.0525 | 0.948 | ok |
| SeqOneByOne:SPBR | 50 | `~.` | rand | 0.047 |  | -0.035 | 0.05 | 0.95 | ok |
| SeqOneByOne:SPBR | 200 | `~.` | rand | 0.045 |  | 0.012 | 0.05 | 0.95 | ok |
| SeqOneByOne:SPBR | 1000 | `~.` | rand | 0.047 |  | 0.015 | 0.05 | 0.95 | ok |
| SeqOneByOne:SPBR | 50 | `~.` | score | 0.038 | 0.962 | -0.035 | 0.1 | 0.9 | ok |
| SeqOneByOne:SPBR | 200 | `~.` | score | 0.045 | 0.955 | 0.012 | 0.0625 | 0.938 | ok |
| SeqOneByOne:SPBR | 1000 | `~.` | score | 0.047 | 0.953 | 0.015 | 0.0525 | 0.948 | ok |
| SeqOneByOne:SPBR | 50 | `~.` | wald | 0.036 | 0.964 | -0.035 | 0.1 | 0.9 | ok |
| SeqOneByOne:SPBR | 200 | `~.` | wald | 0.046 | 0.954 | 0.012 | 0.0625 | 0.938 | ok |
| SeqOneByOne:SPBR | 1000 | `~.` | wald | 0.046 | 0.954 | 0.015 | 0.0525 | 0.948 | ok |
| SeqOneByOne:SPBR | 50 | `~1` | gradient | 0.054 | 0.946 | -0.065 | 0.1 | 0.9 | ok |
| SeqOneByOne:SPBR | 200 | `~1` | gradient | 0.039 | 0.961 | 0.018 | 0.0625 | 0.938 | ok |
| SeqOneByOne:SPBR | 1000 | `~1` | gradient | 0.036 | 0.964 | 0.0046 | 0.0525 | 0.948 | ok |
| SeqOneByOne:SPBR | 50 | `~1` | lik_ratio | 0.037 | 0.962 | -0.065 | 0.1 | 0.9 | ok |
| SeqOneByOne:SPBR | 200 | `~1` | lik_ratio | 0.033 | 0.967 | 0.018 | 0.0625 | 0.938 | ok |
| SeqOneByOne:SPBR | 1000 | `~1` | lik_ratio | 0.035 | 0.965 | 0.0046 | 0.0525 | 0.948 | ok |
| SeqOneByOne:SPBR | 50 | `~1` | rand | 0.04 |  | -0.065 | 0.05 | 0.95 | ok |
| SeqOneByOne:SPBR | 200 | `~1` | rand | 0.034 |  | 0.018 | 0.05 | 0.95 | ok |
| SeqOneByOne:SPBR | 1000 | `~1` | rand | 0.038 |  | 0.0046 | 0.05 | 0.95 | ok |
| SeqOneByOne:SPBR | 50 | `~1` | score | 0.035 | 0.965 | -0.065 | 0.1 | 0.9 | ok |
| SeqOneByOne:SPBR | 200 | `~1` | score | 0.033 | 0.967 | 0.018 | 0.0625 | 0.938 | ok |
| SeqOneByOne:SPBR | 1000 | `~1` | score | 0.035 | 0.965 | 0.0046 | 0.0525 | 0.948 | ok |
| SeqOneByOne:SPBR | 50 | `~1` | wald | 0.028 | 0.972 | -0.065 | 0.1 | 0.9 | ok |
| SeqOneByOne:SPBR | 200 | `~1` | wald | 0.033 | 0.967 | 0.018 | 0.0625 | 0.938 | ok |
| SeqOneByOne:SPBR | 1000 | `~1` | wald | 0.034 | 0.966 | 0.0046 | 0.0525 | 0.948 | ok |
| SeqOneByOne:SPBR@0.2 | 50 | `~.` | gradient | 0.078 | 0.922 | 0.036 | 0.1 | 0.9 | ok |
| SeqOneByOne:SPBR@0.2 | 200 | `~.` | gradient | 0.064 | 0.936 | 0.044 | 0.1 | 0.9 | ok |
| SeqOneByOne:SPBR@0.2 | 1000 | `~.` | gradient | 0.053 | 0.947 | 0.034 | 0.0625 | 0.938 | ok |
| SeqOneByOne:SPBR@0.2 | 50 | `~.` | lik_ratio | 0.051 | 0.95 | 0.036 | 0.1 | 0.9 | ok |
| SeqOneByOne:SPBR@0.2 | 200 | `~.` | lik_ratio | 0.06 | 0.94 | 0.044 | 0.1 | 0.9 | ok |
| SeqOneByOne:SPBR@0.2 | 1000 | `~.` | lik_ratio | 0.051 | 0.949 | 0.034 | 0.0625 | 0.938 | ok |
| SeqOneByOne:SPBR@0.2 | 50 | `~.` | rand | 0.054 |  | 0.036 | 0.05 | 0.95 | ok |
| SeqOneByOne:SPBR@0.2 | 200 | `~.` | rand | 0.061 |  | 0.044 | 0.05 | 0.95 | ok |
| SeqOneByOne:SPBR@0.2 | 1000 | `~.` | rand | 0.05 |  | 0.034 | 0.05 | 0.95 | ok |
| SeqOneByOne:SPBR@0.2 | 50 | `~.` | score | 0.038 | 0.959 | 0.036 | 0.1 | 0.9 | ok |
| SeqOneByOne:SPBR@0.2 | 200 | `~.` | score | 0.058 | 0.942 | 0.044 | 0.1 | 0.9 | ok |
| SeqOneByOne:SPBR@0.2 | 1000 | `~.` | score | 0.052 | 0.948 | 0.034 | 0.0625 | 0.938 | ok |
| SeqOneByOne:SPBR@0.2 | 50 | `~.` | wald | 0.049 | 0.951 | 0.036 | 0.1 | 0.9 | ok |
| SeqOneByOne:SPBR@0.2 | 200 | `~.` | wald | 0.059 | 0.941 | 0.044 | 0.1 | 0.9 | ok |
| SeqOneByOne:SPBR@0.2 | 1000 | `~.` | wald | 0.052 | 0.948 | 0.034 | 0.0625 | 0.938 | ok |
| SeqOneByOne:SPBR@0.2 | 50 | `~1` | gradient | 0.055 | 0.945 | 0.037 | 0.1 | 0.9 | ok |
| SeqOneByOne:SPBR@0.2 | 200 | `~1` | gradient | 0.053 | 0.947 | 0.026 | 0.1 | 0.9 | ok |
| SeqOneByOne:SPBR@0.2 | 1000 | `~1` | gradient | 0.052 | 0.948 | 0.05 | 0.0625 | 0.938 | ok |
| SeqOneByOne:SPBR@0.2 | 50 | `~1` | lik_ratio | 0.043 | 0.974 | 0.037 | 0.1 | 0.9 | ok |
| SeqOneByOne:SPBR@0.2 | 200 | `~1` | lik_ratio | 0.045 | 0.955 | 0.026 | 0.1 | 0.9 | ok |
| SeqOneByOne:SPBR@0.2 | 1000 | `~1` | lik_ratio | 0.049 | 0.951 | 0.05 | 0.0625 | 0.938 | ok |
| SeqOneByOne:SPBR@0.2 | 50 | `~1` | rand | 0.042 |  | 0.037 | 0.05 | 0.95 | ok |
| SeqOneByOne:SPBR@0.2 | 200 | `~1` | rand | 0.044 |  | 0.026 | 0.05 | 0.95 | ok |
| SeqOneByOne:SPBR@0.2 | 1000 | `~1` | rand | 0.052 |  | 0.05 | 0.05 | 0.95 | ok |
| SeqOneByOne:SPBR@0.2 | 50 | `~1` | score | 0.035 | 0.978 | 0.037 | 0.1 | 0.9 | ok |
| SeqOneByOne:SPBR@0.2 | 200 | `~1` | score | 0.045 | 0.955 | 0.026 | 0.1 | 0.9 | ok |
| SeqOneByOne:SPBR@0.2 | 1000 | `~1` | score | 0.05 | 0.95 | 0.05 | 0.0625 | 0.938 | ok |
| SeqOneByOne:SPBR@0.2 | 50 | `~1` | wald | 0.038 | 0.962 | 0.037 | 0.1 | 0.9 | ok |
| SeqOneByOne:SPBR@0.2 | 200 | `~1` | wald | 0.048 | 0.952 | 0.026 | 0.1 | 0.9 | ok |
| SeqOneByOne:SPBR@0.2 | 1000 | `~1` | wald | 0.05 | 0.95 | 0.05 | 0.0625 | 0.938 | ok |
| SeqOneByOne:Urn | 50 | `~.` | gradient | 0.085 | 0.915 | 0.07 | 0.1 | 0.9 | ok |
| SeqOneByOne:Urn | 200 | `~.` | gradient | 0.065 | 0.935 | -0.05 | 0.0625 | 0.938 | ok |
| SeqOneByOne:Urn | 1000 | `~.` | gradient | 0.051 | 0.949 | -0.078 | 0.0525 | 0.948 | ok |
| SeqOneByOne:Urn | 50 | `~.` | lik_ratio | 0.044 | 0.941 | 0.07 | 0.1 | 0.9 | ok |
| SeqOneByOne:Urn | 200 | `~.` | lik_ratio | 0.057 | 0.943 | -0.05 | 0.0625 | 0.938 | ok |
| SeqOneByOne:Urn | 1000 | `~.` | lik_ratio | 0.047 | 0.953 | -0.078 | 0.0525 | 0.948 | ok |
| SeqOneByOne:Urn | 50 | `~.` | rand | 0.054 |  | 0.07 | 0.05 | 0.95 | ok |
| SeqOneByOne:Urn | 200 | `~.` | rand | 0.057 |  | -0.05 | 0.05 | 0.95 | ok |
| SeqOneByOne:Urn | 1000 | `~.` | rand | 0.046 |  | -0.078 | 0.05 | 0.95 | ok |
| SeqOneByOne:Urn | 50 | `~.` | score | 0.041 | 0.959 | 0.07 | 0.1 | 0.9 | ok |
| SeqOneByOne:Urn | 200 | `~.` | score | 0.055 | 0.945 | -0.05 | 0.0625 | 0.938 | ok |
| SeqOneByOne:Urn | 1000 | `~.` | score | 0.047 | 0.953 | -0.078 | 0.0525 | 0.948 | ok |
| SeqOneByOne:Urn | 50 | `~.` | wald | 0.032 | 0.968 | 0.07 | 0.1 | 0.9 | ok |
| SeqOneByOne:Urn | 200 | `~.` | wald | 0.055 | 0.945 | -0.05 | 0.0625 | 0.938 | ok |
| SeqOneByOne:Urn | 1000 | `~.` | wald | 0.047 | 0.953 | -0.078 | 0.0525 | 0.948 | ok |
| SeqOneByOne:Urn | 50 | `~1` | gradient | 0.064 | 0.936 | 0.048 | 0.1 | 0.9 | ok |
| SeqOneByOne:Urn | 200 | `~1` | gradient | 0.051 | 0.949 | -0.04 | 0.0625 | 0.938 | ok |
| SeqOneByOne:Urn | 1000 | `~1` | gradient | 0.05 | 0.95 | -0.084 | 0.0525 | 0.948 | ok |
| SeqOneByOne:Urn | 50 | `~1` | lik_ratio | 0.05 | 0.951 | 0.048 | 0.1 | 0.9 | ok |
| SeqOneByOne:Urn | 200 | `~1` | lik_ratio | 0.049 | 0.951 | -0.04 | 0.0625 | 0.938 | ok |
| SeqOneByOne:Urn | 1000 | `~1` | lik_ratio | 0.05 | 0.95 | -0.084 | 0.0525 | 0.948 | ok |
| SeqOneByOne:Urn | 50 | `~1` | rand | 0.054 |  | 0.048 | 0.05 | 0.95 | ok |
| SeqOneByOne:Urn | 200 | `~1` | rand | 0.048 |  | -0.04 | 0.05 | 0.95 | ok |
| SeqOneByOne:Urn | 1000 | `~1` | rand | 0.049 |  | -0.084 | 0.05 | 0.95 | ok |
| SeqOneByOne:Urn | 50 | `~1` | score | 0.048 | 0.952 | 0.048 | 0.1 | 0.9 | ok |
| SeqOneByOne:Urn | 200 | `~1` | score | 0.049 | 0.951 | -0.04 | 0.0625 | 0.938 | ok |
| SeqOneByOne:Urn | 1000 | `~1` | score | 0.05 | 0.95 | -0.084 | 0.0525 | 0.948 | ok |
| SeqOneByOne:Urn | 50 | `~1` | wald | 0.04 | 0.96 | 0.048 | 0.1 | 0.9 | ok |
| SeqOneByOne:Urn | 200 | `~1` | wald | 0.049 | 0.951 | -0.04 | 0.0625 | 0.938 | ok |
| SeqOneByOne:Urn | 1000 | `~1` | wald | 0.05 | 0.95 | -0.084 | 0.0525 | 0.948 | ok |

Power effects: 1956 cells (0 failing coverage).

| design | n | effect | formula | procedure | power | coverage of the true estimand | coverage level | verdict |
|---|---|---|---|---|---|---|---|---|
| Fixed:Bernoulli | 50 | power20 | `~.` | gradient | 0.21 | 0.912 | 0.9 | ok |
| Fixed:Bernoulli | 200 | power20 | `~.` | gradient | 0.206 | 0.946 | 0.938 | ok |
| Fixed:Bernoulli | 50 | power50 | `~.` | gradient | 0.512 | 0.904 | 0.9 | ok |
| Fixed:Bernoulli | 200 | power50 | `~.` | gradient | 0.508 | 0.946 | 0.938 | ok |
| Fixed:Bernoulli | 50 | power80 | `~.` | gradient | 0.73 | 0.896 | 0.9 | ok |
| Fixed:Bernoulli | 200 | power80 | `~.` | gradient | 0.788 | 0.938 | 0.938 | ok |
| Fixed:Bernoulli | 50 | power20 | `~.` | lik_ratio | 0.148 | 0.934 | 0.9 | ok |
| Fixed:Bernoulli | 200 | power20 | `~.` | lik_ratio | 0.192 | 0.948 | 0.938 | ok |
| Fixed:Bernoulli | 50 | power50 | `~.` | lik_ratio | 0.372 | 0.942 | 0.9 | ok |
| Fixed:Bernoulli | 200 | power50 | `~.` | lik_ratio | 0.49 | 0.95 | 0.938 | ok |
| Fixed:Bernoulli | 50 | power80 | `~.` | lik_ratio | 0.644 | 0.946 | 0.9 | ok |
| Fixed:Bernoulli | 200 | power80 | `~.` | lik_ratio | 0.768 | 0.942 | 0.938 | ok |
| Fixed:Bernoulli | 50 | power20 | `~.` | rand | 0.158 |  | 0.95 | ok |
| Fixed:Bernoulli | 200 | power20 | `~.` | rand | 0.188 |  | 0.95 | ok |
| Fixed:Bernoulli | 50 | power50 | `~.` | rand | 0.388 |  | 0.95 | ok |
| Fixed:Bernoulli | 200 | power50 | `~.` | rand | 0.49 |  | 0.95 | ok |
| Fixed:Bernoulli | 50 | power80 | `~.` | rand | 0.656 |  | 0.95 | ok |
| Fixed:Bernoulli | 200 | power80 | `~.` | rand | 0.748 |  | 0.95 | ok |
| Fixed:Bernoulli | 50 | power20 | `~.` | score | 0.138 | 0.94 | 0.9 | ok |
| Fixed:Bernoulli | 200 | power20 | `~.` | score | 0.188 | 0.948 | 0.938 | ok |
| Fixed:Bernoulli | 50 | power50 | `~.` | score | 0.35 | 0.93 | 0.9 | ok |
| Fixed:Bernoulli | 200 | power50 | `~.` | score | 0.488 | 0.948 | 0.938 | ok |
| Fixed:Bernoulli | 50 | power80 | `~.` | score | 0.62 | 0.922 | 0.9 | ok |
| Fixed:Bernoulli | 200 | power80 | `~.` | score | 0.768 | 0.942 | 0.938 | ok |
| Fixed:Bernoulli | 50 | power20 | `~.` | wald | 0.116 | 0.956 | 0.9 | ok |
| Fixed:Bernoulli | 200 | power20 | `~.` | wald | 0.172 | 0.952 | 0.938 | ok |
| Fixed:Bernoulli | 50 | power50 | `~.` | wald | 0.316 | 0.958 | 0.9 | ok |
| Fixed:Bernoulli | 200 | power50 | `~.` | wald | 0.486 | 0.944 | 0.938 | ok |
| Fixed:Bernoulli | 50 | power80 | `~.` | wald | 0.554 | 0.962 | 0.9 | ok |
| Fixed:Bernoulli | 200 | power80 | `~.` | wald | 0.758 | 0.95 | 0.938 | ok |
| Fixed:Bernoulli | 50 | power20 | `~1` | gradient | 0.152 | 0.936 | 0.9 | ok |
| Fixed:Bernoulli | 200 | power20 | `~1` | gradient | 0.164 | 0.958 | 0.938 | ok |
| Fixed:Bernoulli | 50 | power50 | `~1` | gradient | 0.354 | 0.946 | 0.9 | ok |
| Fixed:Bernoulli | 200 | power50 | `~1` | gradient | 0.432 | 0.96 | 0.938 | ok |
| Fixed:Bernoulli | 50 | power80 | `~1` | gradient | 0.624 | 0.942 | 0.9 | ok |
| Fixed:Bernoulli | 200 | power80 | `~1` | gradient | 0.694 | 0.954 | 0.938 | ok |
| Fixed:Bernoulli | 50 | power20 | `~1` | lik_ratio | 0.138 | 0.968 | 0.9 | ok |
| Fixed:Bernoulli | 200 | power20 | `~1` | lik_ratio | 0.16 | 0.96 | 0.938 | ok |
| Fixed:Bernoulli | 50 | power50 | `~1` | lik_ratio | 0.326 | 0.976 | 0.9 | ok |
| Fixed:Bernoulli | 200 | power50 | `~1` | lik_ratio | 0.42 | 0.962 | 0.938 | ok |
| Fixed:Bernoulli | 50 | power80 | `~1` | lik_ratio | 0.572 | 0.966 | 0.9 | ok |
| Fixed:Bernoulli | 200 | power80 | `~1` | lik_ratio | 0.674 | 0.958 | 0.938 | ok |
| Fixed:Bernoulli | 50 | power20 | `~1` | rand | 0.14 |  | 0.95 | ok |
| Fixed:Bernoulli | 200 | power20 | `~1` | rand | 0.15 |  | 0.95 | ok |
| Fixed:Bernoulli | 50 | power50 | `~1` | rand | 0.318 |  | 0.95 | ok |
| Fixed:Bernoulli | 200 | power50 | `~1` | rand | 0.414 |  | 0.95 | ok |
| Fixed:Bernoulli | 50 | power80 | `~1` | rand | 0.574 |  | 0.95 | ok |
| Fixed:Bernoulli | 200 | power80 | `~1` | rand | 0.666 |  | 0.95 | ok |
| Fixed:Bernoulli | 50 | power20 | `~1` | score | 0.132 | 0.96 | 0.9 | ok |
| Fixed:Bernoulli | 200 | power20 | `~1` | score | 0.16 | 0.96 | 0.938 | ok |
| Fixed:Bernoulli | 50 | power50 | `~1` | score | 0.316 | 0.962 | 0.9 | ok |
| Fixed:Bernoulli | 200 | power50 | `~1` | score | 0.418 | 0.962 | 0.938 | ok |
| Fixed:Bernoulli | 50 | power80 | `~1` | score | 0.554 | 0.968 | 0.9 | ok |
| Fixed:Bernoulli | 200 | power80 | `~1` | score | 0.674 | 0.96 | 0.938 | ok |
| Fixed:Bernoulli | 50 | power20 | `~1` | wald | 0.13 | 0.96 | 0.9 | ok |
| Fixed:Bernoulli | 200 | power20 | `~1` | wald | 0.158 | 0.964 | 0.938 | ok |
| Fixed:Bernoulli | 50 | power50 | `~1` | wald | 0.282 | 0.96 | 0.9 | ok |
| Fixed:Bernoulli | 200 | power50 | `~1` | wald | 0.406 | 0.964 | 0.938 | ok |
| Fixed:Bernoulli | 50 | power80 | `~1` | wald | 0.482 | 0.964 | 0.9 | ok |
| Fixed:Bernoulli | 200 | power80 | `~1` | wald | 0.666 | 0.956 | 0.938 | ok |
| Fixed:Bernoulli@0.2 | 50 | power20 | `~.` | gradient | 0.178 | 0.91 | 0.9 | ok |
| Fixed:Bernoulli@0.2 | 200 | power20 | `~.` | gradient | 0.134 | 0.95 | 0.9 | ok |
| Fixed:Bernoulli@0.2 | 50 | power50 | `~.` | gradient | 0.37 | 0.916 | 0.9 | ok |
| Fixed:Bernoulli@0.2 | 200 | power50 | `~.` | gradient | 0.334 | 0.948 | 0.9 | ok |
| Fixed:Bernoulli@0.2 | 50 | power80 | `~.` | gradient | 0.584 | 0.907 | 0.9 | ok |
| Fixed:Bernoulli@0.2 | 200 | power80 | `~.` | gradient | 0.57 | 0.932 | 0.9 | ok |
| Fixed:Bernoulli@0.2 | 50 | power20 | `~.` | lik_ratio | 0.122 | 0.948 | 0.9 | ok |
| Fixed:Bernoulli@0.2 | 200 | power20 | `~.` | lik_ratio | 0.138 | 0.954 | 0.9 | ok |
| Fixed:Bernoulli@0.2 | 50 | power50 | `~.` | lik_ratio | 0.282 | 0.957 | 0.9 | ok |
| Fixed:Bernoulli@0.2 | 200 | power50 | `~.` | lik_ratio | 0.33 | 0.952 | 0.9 | ok |
| Fixed:Bernoulli@0.2 | 50 | power80 | `~.` | lik_ratio | 0.486 | 0.966 | 0.9 | ok |
| Fixed:Bernoulli@0.2 | 200 | power80 | `~.` | lik_ratio | 0.544 | 0.942 | 0.9 | ok |
| Fixed:Bernoulli@0.2 | 50 | power20 | `~.` | rand | 0.114 |  | 0.95 | ok |
| Fixed:Bernoulli@0.2 | 200 | power20 | `~.` | rand | 0.124 |  | 0.95 | ok |
| Fixed:Bernoulli@0.2 | 50 | power50 | `~.` | rand | 0.252 |  | 0.95 | ok |
| Fixed:Bernoulli@0.2 | 200 | power50 | `~.` | rand | 0.282 |  | 0.95 | ok |
| Fixed:Bernoulli@0.2 | 50 | power80 | `~.` | rand | 0.41 |  | 0.95 | ok |
| Fixed:Bernoulli@0.2 | 200 | power80 | `~.` | rand | 0.506 |  | 0.95 | ok |
| Fixed:Bernoulli@0.2 | 50 | power20 | `~.` | score | 0.104 | 0.966 | 0.9 | ok |
| Fixed:Bernoulli@0.2 | 200 | power20 | `~.` | score | 0.128 | 0.96 | 0.9 | ok |
| Fixed:Bernoulli@0.2 | 50 | power50 | `~.` | score | 0.23 | 0.965 | 0.9 | ok |
| Fixed:Bernoulli@0.2 | 200 | power50 | `~.` | score | 0.314 | 0.952 | 0.9 | ok |
| Fixed:Bernoulli@0.2 | 50 | power80 | `~.` | score | 0.418 | 0.97 | 0.9 | ok |
| Fixed:Bernoulli@0.2 | 200 | power80 | `~.` | score | 0.532 | 0.946 | 0.9 | ok |
| Fixed:Bernoulli@0.2 | 50 | power20 | `~.` | wald | 0.11 | 0.95 | 0.9 | ok |
| Fixed:Bernoulli@0.2 | 200 | power20 | `~.` | wald | 0.12 | 0.956 | 0.9 | ok |
| Fixed:Bernoulli@0.2 | 50 | power50 | `~.` | wald | 0.23 | 0.928 | 0.9 | ok |
| Fixed:Bernoulli@0.2 | 200 | power50 | `~.` | wald | 0.288 | 0.952 | 0.9 | ok |
| Fixed:Bernoulli@0.2 | 50 | power80 | `~.` | wald | 0.386 | 0.906 | 0.9 | ok |
| Fixed:Bernoulli@0.2 | 200 | power80 | `~.` | wald | 0.492 | 0.952 | 0.9 | ok |
| Fixed:Bernoulli@0.2 | 50 | power20 | `~1` | gradient | 0.156 | 0.924 | 0.9 | ok |
| Fixed:Bernoulli@0.2 | 200 | power20 | `~1` | gradient | 0.116 | 0.964 | 0.9 | ok |
| Fixed:Bernoulli@0.2 | 50 | power50 | `~1` | gradient | 0.312 | 0.929 | 0.9 | ok |
| Fixed:Bernoulli@0.2 | 200 | power50 | `~1` | gradient | 0.27 | 0.95 | 0.9 | ok |
| Fixed:Bernoulli@0.2 | 50 | power80 | `~1` | gradient | 0.494 | 0.939 | 0.9 | ok |
| Fixed:Bernoulli@0.2 | 200 | power80 | `~1` | gradient | 0.47 | 0.942 | 0.9 | ok |
| Fixed:Bernoulli@0.2 | 50 | power20 | `~1` | lik_ratio | 0.15 | 0.972 | 0.9 | ok |
| Fixed:Bernoulli@0.2 | 200 | power20 | `~1` | lik_ratio | 0.12 | 0.966 | 0.9 | ok |
| Fixed:Bernoulli@0.2 | 50 | power50 | `~1` | lik_ratio | 0.306 | 0.961 | 0.9 | ok |
| Fixed:Bernoulli@0.2 | 200 | power50 | `~1` | lik_ratio | 0.272 | 0.968 | 0.9 | ok |
| Fixed:Bernoulli@0.2 | 50 | power80 | `~1` | lik_ratio | 0.484 | 0.964 | 0.9 | ok |
| Fixed:Bernoulli@0.2 | 200 | power80 | `~1` | lik_ratio | 0.48 | 0.96 | 0.9 | ok |
| Fixed:Bernoulli@0.2 | 50 | power20 | `~1` | rand | 0.108 |  | 0.95 | ok |
| Fixed:Bernoulli@0.2 | 200 | power20 | `~1` | rand | 0.11 |  | 0.95 | ok |
| Fixed:Bernoulli@0.2 | 50 | power50 | `~1` | rand | 0.22 |  | 0.95 | ok |
| Fixed:Bernoulli@0.2 | 200 | power50 | `~1` | rand | 0.244 |  | 0.95 | ok |
| Fixed:Bernoulli@0.2 | 50 | power80 | `~1` | rand | 0.4 |  | 0.95 | ok |
| Fixed:Bernoulli@0.2 | 200 | power80 | `~1` | rand | 0.42 |  | 0.95 | ok |
| Fixed:Bernoulli@0.2 | 50 | power20 | `~1` | score | 0.12 | 0.978 | 0.9 | ok |
| Fixed:Bernoulli@0.2 | 200 | power20 | `~1` | score | 0.118 | 0.97 | 0.9 | ok |
| Fixed:Bernoulli@0.2 | 50 | power50 | `~1` | score | 0.274 | 0.984 | 0.9 | ok |
| Fixed:Bernoulli@0.2 | 200 | power50 | `~1` | score | 0.262 | 0.96 | 0.9 | ok |
| Fixed:Bernoulli@0.2 | 50 | power80 | `~1` | score | 0.446 | 0.987 | 0.9 | ok |
| Fixed:Bernoulli@0.2 | 200 | power80 | `~1` | score | 0.464 | 0.954 | 0.9 | ok |
| Fixed:Bernoulli@0.2 | 50 | power20 | `~1` | wald | 0.096 | 0.944 | 0.9 | ok |
| Fixed:Bernoulli@0.2 | 200 | power20 | `~1` | wald | 0.098 | 0.972 | 0.9 | ok |
| Fixed:Bernoulli@0.2 | 50 | power50 | `~1` | wald | 0.21 | 0.938 | 0.9 | ok |
| Fixed:Bernoulli@0.2 | 200 | power50 | `~1` | wald | 0.222 | 0.956 | 0.9 | ok |
| Fixed:Bernoulli@0.2 | 50 | power80 | `~1` | wald | 0.322 | 0.916 | 0.9 | ok |
| Fixed:Bernoulli@0.2 | 200 | power80 | `~1` | wald | 0.414 | 0.95 | 0.9 | ok |
| Fixed:BinaryMatch | 50 | power20 | `~.` | gradient | 0.266 | 0.92 | 0.9 | ok |
| Fixed:BinaryMatch | 200 | power20 | `~.` | gradient | 0.214 | 0.924 | 0.938 | ok |
| Fixed:BinaryMatch | 50 | power50 | `~.` | gradient | 0.56 | 0.898 | 0.9 | ok |
| Fixed:BinaryMatch | 200 | power50 | `~.` | gradient | 0.498 | 0.918 | 0.938 | ok |
| Fixed:BinaryMatch | 50 | power80 | `~.` | gradient | 0.758 | 0.88 | 0.9 | ok |
| Fixed:BinaryMatch | 200 | power80 | `~.` | gradient | 0.786 | 0.92 | 0.938 | ok |
| Fixed:BinaryMatch | 50 | power20 | `~.` | lik_ratio | 0.192 | 0.948 | 0.9 | ok |
| Fixed:BinaryMatch | 200 | power20 | `~.` | lik_ratio | 0.194 | 0.934 | 0.938 | ok |
| Fixed:BinaryMatch | 50 | power50 | `~.` | lik_ratio | 0.46 | 0.94 | 0.9 | ok |
| Fixed:BinaryMatch | 200 | power50 | `~.` | lik_ratio | 0.472 | 0.928 | 0.938 | ok |
| Fixed:BinaryMatch | 50 | power80 | `~.` | lik_ratio | 0.68 | 0.924 | 0.9 | ok |
| Fixed:BinaryMatch | 200 | power80 | `~.` | lik_ratio | 0.768 | 0.932 | 0.938 | ok |
| Fixed:BinaryMatch | 50 | power20 | `~.` | rand | 0.174 |  | 0.95 | ok |
| Fixed:BinaryMatch | 200 | power20 | `~.` | rand | 0.194 |  | 0.95 | ok |
| Fixed:BinaryMatch | 50 | power50 | `~.` | rand | 0.442 |  | 0.95 | ok |
| Fixed:BinaryMatch | 200 | power50 | `~.` | rand | 0.444 |  | 0.95 | ok |
| Fixed:BinaryMatch | 50 | power80 | `~.` | rand | 0.664 |  | 0.95 | ok |
| Fixed:BinaryMatch | 200 | power80 | `~.` | rand | 0.756 |  | 0.95 | ok |
| Fixed:BinaryMatch | 50 | power20 | `~.` | score | 0.182 | 0.952 | 0.9 | ok |
| Fixed:BinaryMatch | 200 | power20 | `~.` | score | 0.192 | 0.936 | 0.938 | ok |
| Fixed:BinaryMatch | 50 | power50 | `~.` | score | 0.434 | 0.926 | 0.9 | ok |
| Fixed:BinaryMatch | 200 | power50 | `~.` | score | 0.472 | 0.926 | 0.938 | ok |
| Fixed:BinaryMatch | 50 | power80 | `~.` | score | 0.67 | 0.902 | 0.9 | ok |
| Fixed:BinaryMatch | 200 | power80 | `~.` | score | 0.768 | 0.93 | 0.938 | ok |
| Fixed:BinaryMatch | 50 | power20 | `~.` | wald | 0.092 | 0.968 | 0.9 | ok |
| Fixed:BinaryMatch | 200 | power20 | `~.` | wald | 0.168 | 0.946 | 0.938 | ok |
| Fixed:BinaryMatch | 50 | power50 | `~.` | wald | 0.276 | 0.958 | 0.9 | ok |
| Fixed:BinaryMatch | 200 | power50 | `~.` | wald | 0.426 | 0.934 | 0.938 | ok |
| Fixed:BinaryMatch | 50 | power80 | `~.` | wald | 0.5 | 0.96 | 0.9 | ok |
| Fixed:BinaryMatch | 200 | power80 | `~.` | wald | 0.748 | 0.94 | 0.938 | ok |
| Fixed:BinaryMatch | 50 | power20 | `~1` | gradient | 0.17 | 0.956 | 0.9 | ok |
| Fixed:BinaryMatch | 200 | power20 | `~1` | gradient | 0.138 | 0.95 | 0.938 | ok |
| Fixed:BinaryMatch | 50 | power50 | `~1` | gradient | 0.412 | 0.952 | 0.9 | ok |
| Fixed:BinaryMatch | 200 | power50 | `~1` | gradient | 0.398 | 0.952 | 0.938 | ok |
| Fixed:BinaryMatch | 50 | power80 | `~1` | gradient | 0.662 | 0.934 | 0.9 | ok |
| Fixed:BinaryMatch | 200 | power80 | `~1` | gradient | 0.676 | 0.95 | 0.938 | ok |
| Fixed:BinaryMatch | 50 | power20 | `~1` | lik_ratio | 0.13 | 0.976 | 0.9 | ok |
| Fixed:BinaryMatch | 200 | power20 | `~1` | lik_ratio | 0.134 | 0.956 | 0.938 | ok |
| Fixed:BinaryMatch | 50 | power50 | `~1` | lik_ratio | 0.356 | 0.982 | 0.9 | ok |
| Fixed:BinaryMatch | 200 | power50 | `~1` | lik_ratio | 0.39 | 0.954 | 0.938 | ok |
| Fixed:BinaryMatch | 50 | power80 | `~1` | lik_ratio | 0.614 | 0.978 | 0.9 | ok |
| Fixed:BinaryMatch | 200 | power80 | `~1` | lik_ratio | 0.66 | 0.952 | 0.938 | ok |
| Fixed:BinaryMatch | 50 | power20 | `~1` | rand | 0.138 |  | 0.95 | ok |
| Fixed:BinaryMatch | 200 | power20 | `~1` | rand | 0.164 |  | 0.95 | ok |
| Fixed:BinaryMatch | 50 | power50 | `~1` | rand | 0.352 |  | 0.95 | ok |
| Fixed:BinaryMatch | 200 | power50 | `~1` | rand | 0.418 |  | 0.95 | ok |
| Fixed:BinaryMatch | 50 | power80 | `~1` | rand | 0.612 |  | 0.95 | ok |
| Fixed:BinaryMatch | 200 | power80 | `~1` | rand | 0.694 |  | 0.95 | ok |
| Fixed:BinaryMatch | 50 | power20 | `~1` | score | 0.118 | 0.962 | 0.9 | ok |
| Fixed:BinaryMatch | 200 | power20 | `~1` | score | 0.132 | 0.956 | 0.938 | ok |
| Fixed:BinaryMatch | 50 | power50 | `~1` | score | 0.34 | 0.964 | 0.9 | ok |
| Fixed:BinaryMatch | 200 | power50 | `~1` | score | 0.388 | 0.958 | 0.938 | ok |
| Fixed:BinaryMatch | 50 | power80 | `~1` | score | 0.602 | 0.97 | 0.9 | ok |
| Fixed:BinaryMatch | 200 | power80 | `~1` | score | 0.654 | 0.956 | 0.938 | ok |
| Fixed:BinaryMatch | 50 | power20 | `~1` | wald | 0.134 | 0.962 | 0.9 | ok |
| Fixed:BinaryMatch | 200 | power20 | `~1` | wald | 0.172 | 0.934 | 0.938 | ok |
| Fixed:BinaryMatch | 50 | power50 | `~1` | wald | 0.336 | 0.96 | 0.9 | ok |
| Fixed:BinaryMatch | 200 | power50 | `~1` | wald | 0.438 | 0.93 | 0.938 | ok |
| Fixed:BinaryMatch | 50 | power80 | `~1` | wald | 0.56 | 0.952 | 0.9 | ok |
| Fixed:BinaryMatch | 200 | power80 | `~1` | wald | 0.732 | 0.938 | 0.938 | ok |
| Fixed:Blocking | 50 | power20 | `~.` | gradient | 0.212 | 0.926 | 0.9 | ok |
| Fixed:Blocking | 200 | power20 | `~.` | gradient | 0.192 | 0.944 | 0.938 | ok |
| Fixed:Blocking | 50 | power50 | `~.` | gradient | 0.492 | 0.92 | 0.9 | ok |
| Fixed:Blocking | 200 | power50 | `~.` | gradient | 0.48 | 0.942 | 0.938 | ok |
| Fixed:Blocking | 50 | power80 | `~.` | gradient | 0.746 | 0.898 | 0.9 | ok |
| Fixed:Blocking | 200 | power80 | `~.` | gradient | 0.76 | 0.946 | 0.938 | ok |
| Fixed:Blocking | 50 | power20 | `~.` | lik_ratio | 0.14 | 0.952 | 0.9 | ok |
| Fixed:Blocking | 200 | power20 | `~.` | lik_ratio | 0.174 | 0.956 | 0.938 | ok |
| Fixed:Blocking | 50 | power50 | `~.` | lik_ratio | 0.388 | 0.954 | 0.9 | ok |
| Fixed:Blocking | 200 | power50 | `~.` | lik_ratio | 0.454 | 0.948 | 0.938 | ok |
| Fixed:Blocking | 50 | power80 | `~.` | lik_ratio | 0.646 | 0.954 | 0.9 | ok |
| Fixed:Blocking | 200 | power80 | `~.` | lik_ratio | 0.742 | 0.952 | 0.938 | ok |
| Fixed:Blocking | 50 | power20 | `~.` | rand | 0.156 |  | 0.95 | ok |
| Fixed:Blocking | 200 | power20 | `~.` | rand | 0.164 |  | 0.95 | ok |
| Fixed:Blocking | 50 | power50 | `~.` | rand | 0.406 |  | 0.95 | ok |
| Fixed:Blocking | 200 | power50 | `~.` | rand | 0.44 |  | 0.95 | ok |
| Fixed:Blocking | 50 | power80 | `~.` | rand | 0.652 |  | 0.95 | ok |
| Fixed:Blocking | 200 | power80 | `~.` | rand | 0.726 |  | 0.95 | ok |
| Fixed:Blocking | 50 | power20 | `~.` | score | 0.13 | 0.95 | 0.9 | ok |
| Fixed:Blocking | 200 | power20 | `~.` | score | 0.174 | 0.958 | 0.938 | ok |
| Fixed:Blocking | 50 | power50 | `~.` | score | 0.372 | 0.936 | 0.9 | ok |
| Fixed:Blocking | 200 | power50 | `~.` | score | 0.446 | 0.95 | 0.938 | ok |
| Fixed:Blocking | 50 | power80 | `~.` | score | 0.622 | 0.922 | 0.9 | ok |
| Fixed:Blocking | 200 | power80 | `~.` | score | 0.738 | 0.956 | 0.938 | ok |
| Fixed:Blocking | 50 | power20 | `~.` | wald | 0.12 | 0.97 | 0.9 | ok |
| Fixed:Blocking | 200 | power20 | `~.` | wald | 0.17 | 0.964 | 0.938 | ok |
| Fixed:Blocking | 50 | power50 | `~.` | wald | 0.314 | 0.968 | 0.9 | ok |
| Fixed:Blocking | 200 | power50 | `~.` | wald | 0.442 | 0.954 | 0.938 | ok |
| Fixed:Blocking | 50 | power80 | `~.` | wald | 0.548 | 0.958 | 0.9 | ok |
| Fixed:Blocking | 200 | power80 | `~.` | wald | 0.726 | 0.962 | 0.938 | ok |
| Fixed:Blocking | 50 | power20 | `~1` | gradient | 0.142 | 0.946 | 0.9 | ok |
| Fixed:Blocking | 200 | power20 | `~1` | gradient | 0.148 | 0.956 | 0.938 | ok |
| Fixed:Blocking | 50 | power50 | `~1` | gradient | 0.372 | 0.94 | 0.9 | ok |
| Fixed:Blocking | 200 | power50 | `~1` | gradient | 0.394 | 0.952 | 0.938 | ok |
| Fixed:Blocking | 50 | power80 | `~1` | gradient | 0.622 | 0.934 | 0.9 | ok |
| Fixed:Blocking | 200 | power80 | `~1` | gradient | 0.68 | 0.954 | 0.938 | ok |
| Fixed:Blocking | 50 | power20 | `~1` | lik_ratio | 0.122 | 0.964 | 0.9 | ok |
| Fixed:Blocking | 200 | power20 | `~1` | lik_ratio | 0.14 | 0.96 | 0.938 | ok |
| Fixed:Blocking | 50 | power50 | `~1` | lik_ratio | 0.328 | 0.968 | 0.9 | ok |
| Fixed:Blocking | 200 | power50 | `~1` | lik_ratio | 0.384 | 0.96 | 0.938 | ok |
| Fixed:Blocking | 50 | power80 | `~1` | lik_ratio | 0.574 | 0.97 | 0.9 | ok |
| Fixed:Blocking | 200 | power80 | `~1` | lik_ratio | 0.658 | 0.954 | 0.938 | ok |
| Fixed:Blocking | 50 | power20 | `~1` | rand | 0.116 |  | 0.95 | ok |
| Fixed:Blocking | 200 | power20 | `~1` | rand | 0.14 |  | 0.95 | ok |
| Fixed:Blocking | 50 | power50 | `~1` | rand | 0.312 |  | 0.95 | ok |
| Fixed:Blocking | 200 | power50 | `~1` | rand | 0.378 |  | 0.95 | ok |
| Fixed:Blocking | 50 | power80 | `~1` | rand | 0.566 |  | 0.95 | ok |
| Fixed:Blocking | 200 | power80 | `~1` | rand | 0.648 |  | 0.95 | ok |
| Fixed:Blocking | 50 | power20 | `~1` | score | 0.118 | 0.958 | 0.9 | ok |
| Fixed:Blocking | 200 | power20 | `~1` | score | 0.14 | 0.962 | 0.938 | ok |
| Fixed:Blocking | 50 | power50 | `~1` | score | 0.32 | 0.956 | 0.9 | ok |
| Fixed:Blocking | 200 | power50 | `~1` | score | 0.382 | 0.962 | 0.938 | ok |
| Fixed:Blocking | 50 | power80 | `~1` | score | 0.56 | 0.958 | 0.9 | ok |
| Fixed:Blocking | 200 | power80 | `~1` | score | 0.656 | 0.956 | 0.938 | ok |
| Fixed:Blocking | 50 | power20 | `~1` | wald | 0.106 | 0.962 | 0.9 | ok |
| Fixed:Blocking | 200 | power20 | `~1` | wald | 0.134 | 0.96 | 0.938 | ok |
| Fixed:Blocking | 50 | power50 | `~1` | wald | 0.284 | 0.964 | 0.9 | ok |
| Fixed:Blocking | 200 | power50 | `~1` | wald | 0.378 | 0.958 | 0.938 | ok |
| Fixed:Blocking | 50 | power80 | `~1` | wald | 0.492 | 0.96 | 0.9 | ok |
| Fixed:Blocking | 200 | power80 | `~1` | wald | 0.648 | 0.962 | 0.938 | ok |
| Fixed:Blocking@0.2 | 50 | power20 | `~.` | gradient | 0.2 | 0.91 | 0.9 | ok |
| Fixed:Blocking@0.2 | 200 | power20 | `~.` | gradient | 0.134 | 0.952 | 0.9 | ok |
| Fixed:Blocking@0.2 | 50 | power50 | `~.` | gradient | 0.336 | 0.903 | 0.9 | ok |
| Fixed:Blocking@0.2 | 200 | power50 | `~.` | gradient | 0.356 | 0.958 | 0.9 | ok |
| Fixed:Blocking@0.2 | 50 | power80 | `~.` | gradient | 0.53 | 0.894 | 0.9 | ok |
| Fixed:Blocking@0.2 | 200 | power80 | `~.` | gradient | 0.584 | 0.954 | 0.9 | ok |
| Fixed:Blocking@0.2 | 50 | power20 | `~.` | lik_ratio | 0.156 | 0.95 | 0.9 | ok |
| Fixed:Blocking@0.2 | 200 | power20 | `~.` | lik_ratio | 0.13 | 0.962 | 0.9 | ok |
| Fixed:Blocking@0.2 | 50 | power50 | `~.` | lik_ratio | 0.286 | 0.952 | 0.9 | ok |
| Fixed:Blocking@0.2 | 200 | power50 | `~.` | lik_ratio | 0.352 | 0.964 | 0.9 | ok |
| Fixed:Blocking@0.2 | 50 | power80 | `~.` | lik_ratio | 0.458 | 0.972 | 0.9 | ok |
| Fixed:Blocking@0.2 | 200 | power80 | `~.` | lik_ratio | 0.59 | 0.962 | 0.9 | ok |
| Fixed:Blocking@0.2 | 50 | power20 | `~.` | rand | 0.128 |  | 0.95 | ok |
| Fixed:Blocking@0.2 | 200 | power20 | `~.` | rand | 0.116 |  | 0.95 | ok |
| Fixed:Blocking@0.2 | 50 | power50 | `~.` | rand | 0.242 |  | 0.95 | ok |
| Fixed:Blocking@0.2 | 200 | power50 | `~.` | rand | 0.306 |  | 0.95 | ok |
| Fixed:Blocking@0.2 | 50 | power80 | `~.` | rand | 0.412 |  | 0.95 | ok |
| Fixed:Blocking@0.2 | 200 | power80 | `~.` | rand | 0.548 |  | 0.95 | ok |
| Fixed:Blocking@0.2 | 50 | power20 | `~.` | score | 0.128 | 0.952 | 0.9 | ok |
| Fixed:Blocking@0.2 | 200 | power20 | `~.` | score | 0.124 | 0.96 | 0.9 | ok |
| Fixed:Blocking@0.2 | 50 | power50 | `~.` | score | 0.25 | 0.95 | 0.9 | ok |
| Fixed:Blocking@0.2 | 200 | power50 | `~.` | score | 0.33 | 0.97 | 0.9 | ok |
| Fixed:Blocking@0.2 | 50 | power80 | `~.` | score | 0.408 | 0.974 | 0.9 | ok |
| Fixed:Blocking@0.2 | 200 | power80 | `~.` | score | 0.578 | 0.966 | 0.9 | ok |
| Fixed:Blocking@0.2 | 50 | power20 | `~.` | wald | 0.114 | 0.95 | 0.9 | ok |
| Fixed:Blocking@0.2 | 200 | power20 | `~.` | wald | 0.114 | 0.964 | 0.9 | ok |
| Fixed:Blocking@0.2 | 50 | power50 | `~.` | wald | 0.226 | 0.94 | 0.9 | ok |
| Fixed:Blocking@0.2 | 200 | power50 | `~.` | wald | 0.298 | 0.966 | 0.9 | ok |
| Fixed:Blocking@0.2 | 50 | power80 | `~.` | wald | 0.362 | 0.932 | 0.9 | ok |
| Fixed:Blocking@0.2 | 200 | power80 | `~.` | wald | 0.536 | 0.966 | 0.9 | ok |
| Fixed:Blocking@0.2 | 50 | power20 | `~1` | gradient | 0.14 | 0.942 | 0.9 | ok |
| Fixed:Blocking@0.2 | 200 | power20 | `~1` | gradient | 0.104 | 0.954 | 0.9 | ok |
| Fixed:Blocking@0.2 | 50 | power50 | `~1` | gradient | 0.296 | 0.942 | 0.9 | ok |
| Fixed:Blocking@0.2 | 200 | power50 | `~1` | gradient | 0.278 | 0.956 | 0.9 | ok |
| Fixed:Blocking@0.2 | 50 | power80 | `~1` | gradient | 0.466 | 0.931 | 0.9 | ok |
| Fixed:Blocking@0.2 | 200 | power80 | `~1` | gradient | 0.498 | 0.958 | 0.9 | ok |
| Fixed:Blocking@0.2 | 50 | power20 | `~1` | lik_ratio | 0.136 | 0.966 | 0.9 | ok |
| Fixed:Blocking@0.2 | 200 | power20 | `~1` | lik_ratio | 0.108 | 0.95 | 0.9 | ok |
| Fixed:Blocking@0.2 | 50 | power50 | `~1` | lik_ratio | 0.29 | 0.976 | 0.9 | ok |
| Fixed:Blocking@0.2 | 200 | power50 | `~1` | lik_ratio | 0.284 | 0.964 | 0.9 | ok |
| Fixed:Blocking@0.2 | 50 | power80 | `~1` | lik_ratio | 0.452 | 0.976 | 0.9 | ok |
| Fixed:Blocking@0.2 | 200 | power80 | `~1` | lik_ratio | 0.514 | 0.968 | 0.9 | ok |
| Fixed:Blocking@0.2 | 50 | power20 | `~1` | rand | 0.092 |  | 0.95 | ok |
| Fixed:Blocking@0.2 | 200 | power20 | `~1` | rand | 0.096 |  | 0.95 | ok |
| Fixed:Blocking@0.2 | 50 | power50 | `~1` | rand | 0.186 |  | 0.95 | ok |
| Fixed:Blocking@0.2 | 200 | power50 | `~1` | rand | 0.262 |  | 0.95 | ok |
| Fixed:Blocking@0.2 | 50 | power80 | `~1` | rand | 0.356 |  | 0.95 | ok |
| Fixed:Blocking@0.2 | 200 | power80 | `~1` | rand | 0.444 |  | 0.95 | ok |
| Fixed:Blocking@0.2 | 50 | power20 | `~1` | score | 0.114 | 0.986 | 0.9 | ok |
| Fixed:Blocking@0.2 | 200 | power20 | `~1` | score | 0.096 | 0.952 | 0.9 | ok |
| Fixed:Blocking@0.2 | 50 | power50 | `~1` | score | 0.252 | 0.992 | 0.9 | ok |
| Fixed:Blocking@0.2 | 200 | power50 | `~1` | score | 0.266 | 0.96 | 0.9 | ok |
| Fixed:Blocking@0.2 | 50 | power80 | `~1` | score | 0.414 | 0.992 | 0.9 | ok |
| Fixed:Blocking@0.2 | 200 | power80 | `~1` | score | 0.478 | 0.958 | 0.9 | ok |
| Fixed:Blocking@0.2 | 50 | power20 | `~1` | wald | 0.086 | 0.962 | 0.9 | ok |
| Fixed:Blocking@0.2 | 200 | power20 | `~1` | wald | 0.08 | 0.96 | 0.9 | ok |
| Fixed:Blocking@0.2 | 50 | power50 | `~1` | wald | 0.16 | 0.954 | 0.9 | ok |
| Fixed:Blocking@0.2 | 200 | power50 | `~1` | wald | 0.238 | 0.966 | 0.9 | ok |
| Fixed:Blocking@0.2 | 50 | power80 | `~1` | wald | 0.284 | 0.962 | 0.9 | ok |
| Fixed:Blocking@0.2 | 200 | power80 | `~1` | wald | 0.43 | 0.97 | 0.9 | ok |
| Fixed:Greedy | 50 | power20 | `~.` | gradient | 0.25 | 0.912 | 0.9 | ok |
| Fixed:Greedy | 200 | power20 | `~.` | gradient | 0.188 | 0.948 | 0.938 | ok |
| Fixed:Greedy | 50 | power50 | `~.` | gradient | 0.53 | 0.902 | 0.9 | ok |
| Fixed:Greedy | 200 | power50 | `~.` | gradient | 0.476 | 0.948 | 0.938 | ok |
| Fixed:Greedy | 50 | power80 | `~.` | gradient | 0.768 | 0.892 | 0.9 | ok |
| Fixed:Greedy | 200 | power80 | `~.` | gradient | 0.746 | 0.944 | 0.938 | ok |
| Fixed:Greedy | 50 | power20 | `~.` | lik_ratio | 0.18 | 0.944 | 0.9 | ok |
| Fixed:Greedy | 200 | power20 | `~.` | lik_ratio | 0.172 | 0.962 | 0.938 | ok |
| Fixed:Greedy | 50 | power50 | `~.` | lik_ratio | 0.422 | 0.942 | 0.9 | ok |
| Fixed:Greedy | 200 | power50 | `~.` | lik_ratio | 0.452 | 0.96 | 0.938 | ok |
| Fixed:Greedy | 50 | power80 | `~.` | lik_ratio | 0.694 | 0.93 | 0.9 | ok |
| Fixed:Greedy | 200 | power80 | `~.` | lik_ratio | 0.732 | 0.96 | 0.938 | ok |
| Fixed:Greedy | 50 | power20 | `~.` | rand | 0.192 |  | 0.95 | ok |
| Fixed:Greedy | 200 | power20 | `~.` | rand | 0.158 |  | 0.95 | ok |
| Fixed:Greedy | 50 | power50 | `~.` | rand | 0.42 |  | 0.95 | ok |
| Fixed:Greedy | 200 | power50 | `~.` | rand | 0.442 |  | 0.95 | ok |
| Fixed:Greedy | 50 | power80 | `~.` | rand | 0.674 |  | 0.95 | ok |
| Fixed:Greedy | 200 | power80 | `~.` | rand | 0.73 |  | 0.95 | ok |
| Fixed:Greedy | 50 | power20 | `~.` | score | 0.168 | 0.948 | 0.9 | ok |
| Fixed:Greedy | 200 | power20 | `~.` | score | 0.168 | 0.958 | 0.938 | ok |
| Fixed:Greedy | 50 | power50 | `~.` | score | 0.404 | 0.93 | 0.9 | ok |
| Fixed:Greedy | 200 | power50 | `~.` | score | 0.448 | 0.962 | 0.938 | ok |
| Fixed:Greedy | 50 | power80 | `~.` | score | 0.66 | 0.904 | 0.9 | ok |
| Fixed:Greedy | 200 | power80 | `~.` | score | 0.726 | 0.958 | 0.938 | ok |
| Fixed:Greedy | 50 | power20 | `~.` | wald | 0.134 | 0.96 | 0.9 | ok |
| Fixed:Greedy | 200 | power20 | `~.` | wald | 0.156 | 0.958 | 0.938 | ok |
| Fixed:Greedy | 50 | power50 | `~.` | wald | 0.348 | 0.956 | 0.9 | ok |
| Fixed:Greedy | 200 | power50 | `~.` | wald | 0.442 | 0.956 | 0.938 | ok |
| Fixed:Greedy | 50 | power80 | `~.` | wald | 0.592 | 0.946 | 0.9 | ok |
| Fixed:Greedy | 200 | power80 | `~.` | wald | 0.72 | 0.946 | 0.938 | ok |
| Fixed:Greedy | 50 | power20 | `~1` | gradient | 0.144 | 0.966 | 0.9 | ok |
| Fixed:Greedy | 200 | power20 | `~1` | gradient | 0.106 | 0.978 | 0.938 | ok |
| Fixed:Greedy | 50 | power50 | `~1` | gradient | 0.386 | 0.964 | 0.9 | ok |
| Fixed:Greedy | 200 | power50 | `~1` | gradient | 0.366 | 0.97 | 0.938 | ok |
| Fixed:Greedy | 50 | power80 | `~1` | gradient | 0.648 | 0.948 | 0.9 | ok |
| Fixed:Greedy | 200 | power80 | `~1` | gradient | 0.662 | 0.97 | 0.938 | ok |
| Fixed:Greedy | 50 | power20 | `~1` | lik_ratio | 0.12 | 0.98 | 0.9 | ok |
| Fixed:Greedy | 200 | power20 | `~1` | lik_ratio | 0.102 | 0.982 | 0.938 | ok |
| Fixed:Greedy | 50 | power50 | `~1` | lik_ratio | 0.342 | 0.982 | 0.9 | ok |
| Fixed:Greedy | 200 | power50 | `~1` | lik_ratio | 0.35 | 0.978 | 0.938 | ok |
| Fixed:Greedy | 50 | power80 | `~1` | lik_ratio | 0.604 | 0.972 | 0.9 | ok |
| Fixed:Greedy | 200 | power80 | `~1` | lik_ratio | 0.648 | 0.98 | 0.938 | ok |
| Fixed:Greedy | 50 | power20 | `~1` | rand | 0.154 |  | 0.95 | ok |
| Fixed:Greedy | 200 | power20 | `~1` | rand | 0.138 |  | 0.95 | ok |
| Fixed:Greedy | 50 | power50 | `~1` | rand | 0.374 |  | 0.95 | ok |
| Fixed:Greedy | 200 | power50 | `~1` | rand | 0.4 |  | 0.95 | ok |
| Fixed:Greedy | 50 | power80 | `~1` | rand | 0.616 |  | 0.95 | ok |
| Fixed:Greedy | 200 | power80 | `~1` | rand | 0.7 |  | 0.95 | ok |
| Fixed:Greedy | 50 | power20 | `~1` | score | 0.118 | 0.974 | 0.9 | ok |
| Fixed:Greedy | 200 | power20 | `~1` | score | 0.102 | 0.982 | 0.938 | ok |
| Fixed:Greedy | 50 | power50 | `~1` | score | 0.326 | 0.974 | 0.9 | ok |
| Fixed:Greedy | 200 | power50 | `~1` | score | 0.346 | 0.976 | 0.938 | ok |
| Fixed:Greedy | 50 | power80 | `~1` | score | 0.588 | 0.974 | 0.9 | ok |
| Fixed:Greedy | 200 | power80 | `~1` | score | 0.646 | 0.978 | 0.938 | ok |
| Fixed:Greedy | 50 | power20 | `~1` | wald | 0.098 | 0.984 | 0.9 | ok |
| Fixed:Greedy | 200 | power20 | `~1` | wald | 0.1 | 0.978 | 0.938 | ok |
| Fixed:Greedy | 50 | power50 | `~1` | wald | 0.282 | 0.976 | 0.9 | ok |
| Fixed:Greedy | 200 | power50 | `~1` | wald | 0.338 | 0.972 | 0.938 | ok |
| Fixed:Greedy | 50 | power80 | `~1` | wald | 0.534 | 0.966 | 0.9 | ok |
| Fixed:Greedy | 200 | power80 | `~1` | wald | 0.63 | 0.972 | 0.938 | ok |
| Fixed:Greedy@0.2 | 50 | power20 | `~.` | gradient | 0.182 | 0.92 | 0.9 | ok |
| Fixed:Greedy@0.2 | 200 | power20 | `~.` | gradient | 0.17 | 0.942 | 0.9 | ok |
| Fixed:Greedy@0.2 | 50 | power50 | `~.` | gradient | 0.396 | 0.906 | 0.9 | ok |
| Fixed:Greedy@0.2 | 200 | power50 | `~.` | gradient | 0.34 | 0.944 | 0.9 | ok |
| Fixed:Greedy@0.2 | 50 | power80 | `~.` | gradient | 0.608 | 0.883 | 0.9 | ok |
| Fixed:Greedy@0.2 | 200 | power80 | `~.` | gradient | 0.604 | 0.93 | 0.9 | ok |
| Fixed:Greedy@0.2 | 50 | power20 | `~.` | lik_ratio | 0.138 | 0.958 | 0.9 | ok |
| Fixed:Greedy@0.2 | 200 | power20 | `~.` | lik_ratio | 0.176 | 0.952 | 0.9 | ok |
| Fixed:Greedy@0.2 | 50 | power50 | `~.` | lik_ratio | 0.312 | 0.95 | 0.9 | ok |
| Fixed:Greedy@0.2 | 200 | power50 | `~.` | lik_ratio | 0.33 | 0.946 | 0.9 | ok |
| Fixed:Greedy@0.2 | 50 | power80 | `~.` | lik_ratio | 0.522 | 0.958 | 0.9 | ok |
| Fixed:Greedy@0.2 | 200 | power80 | `~.` | lik_ratio | 0.586 | 0.946 | 0.9 | ok |
| Fixed:Greedy@0.2 | 50 | power20 | `~.` | rand | 0.11 |  | 0.95 | ok |
| Fixed:Greedy@0.2 | 200 | power20 | `~.` | rand | 0.148 |  | 0.95 | ok |
| Fixed:Greedy@0.2 | 50 | power50 | `~.` | rand | 0.266 |  | 0.95 | ok |
| Fixed:Greedy@0.2 | 200 | power50 | `~.` | rand | 0.298 |  | 0.95 | ok |
| Fixed:Greedy@0.2 | 50 | power80 | `~.` | rand | 0.484 |  | 0.95 | ok |
| Fixed:Greedy@0.2 | 200 | power80 | `~.` | rand | 0.554 |  | 0.95 | ok |
| Fixed:Greedy@0.2 | 50 | power20 | `~.` | score | 0.12 | 0.96 | 0.9 | ok |
| Fixed:Greedy@0.2 | 200 | power20 | `~.` | score | 0.166 | 0.95 | 0.9 | ok |
| Fixed:Greedy@0.2 | 50 | power50 | `~.` | score | 0.27 | 0.972 | 0.9 | ok |
| Fixed:Greedy@0.2 | 200 | power50 | `~.` | score | 0.322 | 0.952 | 0.9 | ok |
| Fixed:Greedy@0.2 | 50 | power80 | `~.` | score | 0.456 | 0.966 | 0.9 | ok |
| Fixed:Greedy@0.2 | 200 | power80 | `~.` | score | 0.576 | 0.948 | 0.9 | ok |
| Fixed:Greedy@0.2 | 50 | power20 | `~.` | wald | 0.116 | 0.952 | 0.9 | ok |
| Fixed:Greedy@0.2 | 200 | power20 | `~.` | wald | 0.148 | 0.95 | 0.9 | ok |
| Fixed:Greedy@0.2 | 50 | power50 | `~.` | wald | 0.25 | 0.948 | 0.9 | ok |
| Fixed:Greedy@0.2 | 200 | power50 | `~.` | wald | 0.3 | 0.942 | 0.9 | ok |
| Fixed:Greedy@0.2 | 50 | power80 | `~.` | wald | 0.392 | 0.94 | 0.9 | ok |
| Fixed:Greedy@0.2 | 200 | power80 | `~.` | wald | 0.544 | 0.95 | 0.9 | ok |
| Fixed:Greedy@0.2 | 50 | power20 | `~1` | gradient | 0.112 | 0.97 | 0.9 | ok |
| Fixed:Greedy@0.2 | 200 | power20 | `~1` | gradient | 0.102 | 0.968 | 0.9 | ok |
| Fixed:Greedy@0.2 | 50 | power50 | `~1` | gradient | 0.27 | 0.95 | 0.9 | ok |
| Fixed:Greedy@0.2 | 200 | power50 | `~1` | gradient | 0.25 | 0.962 | 0.9 | ok |
| Fixed:Greedy@0.2 | 50 | power80 | `~1` | gradient | 0.468 | 0.943 | 0.9 | ok |
| Fixed:Greedy@0.2 | 200 | power80 | `~1` | gradient | 0.494 | 0.962 | 0.9 | ok |
| Fixed:Greedy@0.2 | 50 | power20 | `~1` | lik_ratio | 0.118 | 0.984 | 0.9 | ok |
| Fixed:Greedy@0.2 | 200 | power20 | `~1` | lik_ratio | 0.108 | 0.966 | 0.9 | ok |
| Fixed:Greedy@0.2 | 50 | power50 | `~1` | lik_ratio | 0.256 | 0.98 | 0.9 | ok |
| Fixed:Greedy@0.2 | 200 | power50 | `~1` | lik_ratio | 0.254 | 0.964 | 0.9 | ok |
| Fixed:Greedy@0.2 | 50 | power80 | `~1` | lik_ratio | 0.454 | 0.976 | 0.9 | ok |
| Fixed:Greedy@0.2 | 200 | power80 | `~1` | lik_ratio | 0.508 | 0.972 | 0.9 | ok |
| Fixed:Greedy@0.2 | 50 | power20 | `~1` | rand | 0.09 |  | 0.95 | ok |
| Fixed:Greedy@0.2 | 200 | power20 | `~1` | rand | 0.122 |  | 0.95 | ok |
| Fixed:Greedy@0.2 | 50 | power50 | `~1` | rand | 0.218 |  | 0.95 | ok |
| Fixed:Greedy@0.2 | 200 | power50 | `~1` | rand | 0.268 |  | 0.95 | ok |
| Fixed:Greedy@0.2 | 50 | power80 | `~1` | rand | 0.394 |  | 0.95 | ok |
| Fixed:Greedy@0.2 | 200 | power80 | `~1` | rand | 0.516 |  | 0.95 | ok |
| Fixed:Greedy@0.2 | 50 | power20 | `~1` | score | 0.098 | 0.99 | 0.9 | ok |
| Fixed:Greedy@0.2 | 200 | power20 | `~1` | score | 0.094 | 0.968 | 0.9 | ok |
| Fixed:Greedy@0.2 | 50 | power50 | `~1` | score | 0.23 | 0.998 | 0.9 | ok |
| Fixed:Greedy@0.2 | 200 | power50 | `~1` | score | 0.238 | 0.962 | 0.9 | ok |
| Fixed:Greedy@0.2 | 50 | power80 | `~1` | score | 0.418 | 0.986 | 0.9 | ok |
| Fixed:Greedy@0.2 | 200 | power80 | `~1` | score | 0.486 | 0.964 | 0.9 | ok |
| Fixed:Greedy@0.2 | 50 | power20 | `~1` | wald | 0.062 | 0.986 | 0.9 | ok |
| Fixed:Greedy@0.2 | 200 | power20 | `~1` | wald | 0.078 | 0.974 | 0.9 | ok |
| Fixed:Greedy@0.2 | 50 | power50 | `~1` | wald | 0.148 | 0.98 | 0.9 | ok |
| Fixed:Greedy@0.2 | 200 | power50 | `~1` | wald | 0.204 | 0.966 | 0.9 | ok |
| Fixed:Greedy@0.2 | 50 | power80 | `~1` | wald | 0.266 | 0.972 | 0.9 | ok |
| Fixed:Greedy@0.2 | 200 | power80 | `~1` | wald | 0.434 | 0.976 | 0.9 | ok |
| Fixed:GreedyDOptimal | 50 | power20 | `~.` | gradient | 0.25 | 0.912 | 0.9 | ok |
| Fixed:GreedyDOptimal | 200 | power20 | `~.` | gradient | 0.188 | 0.948 | 0.938 | ok |
| Fixed:GreedyDOptimal | 50 | power50 | `~.` | gradient | 0.53 | 0.902 | 0.9 | ok |
| Fixed:GreedyDOptimal | 200 | power50 | `~.` | gradient | 0.474 | 0.948 | 0.938 | ok |
| Fixed:GreedyDOptimal | 50 | power80 | `~.` | gradient | 0.768 | 0.892 | 0.9 | ok |
| Fixed:GreedyDOptimal | 200 | power80 | `~.` | gradient | 0.746 | 0.94 | 0.938 | ok |
| Fixed:GreedyDOptimal | 50 | power20 | `~.` | lik_ratio | 0.18 | 0.944 | 0.9 | ok |
| Fixed:GreedyDOptimal | 200 | power20 | `~.` | lik_ratio | 0.172 | 0.962 | 0.938 | ok |
| Fixed:GreedyDOptimal | 50 | power50 | `~.` | lik_ratio | 0.422 | 0.942 | 0.9 | ok |
| Fixed:GreedyDOptimal | 200 | power50 | `~.` | lik_ratio | 0.45 | 0.958 | 0.938 | ok |
| Fixed:GreedyDOptimal | 50 | power80 | `~.` | lik_ratio | 0.694 | 0.93 | 0.9 | ok |
| Fixed:GreedyDOptimal | 200 | power80 | `~.` | lik_ratio | 0.732 | 0.958 | 0.938 | ok |
| Fixed:GreedyDOptimal | 50 | power20 | `~.` | rand | 0.192 |  | 0.95 | ok |
| Fixed:GreedyDOptimal | 200 | power20 | `~.` | rand | 0.16 |  | 0.95 | ok |
| Fixed:GreedyDOptimal | 50 | power50 | `~.` | rand | 0.42 |  | 0.95 | ok |
| Fixed:GreedyDOptimal | 200 | power50 | `~.` | rand | 0.442 |  | 0.95 | ok |
| Fixed:GreedyDOptimal | 50 | power80 | `~.` | rand | 0.674 |  | 0.95 | ok |
| Fixed:GreedyDOptimal | 200 | power80 | `~.` | rand | 0.73 |  | 0.95 | ok |
| Fixed:GreedyDOptimal | 50 | power20 | `~.` | score | 0.168 | 0.948 | 0.9 | ok |
| Fixed:GreedyDOptimal | 200 | power20 | `~.` | score | 0.168 | 0.958 | 0.938 | ok |
| Fixed:GreedyDOptimal | 50 | power50 | `~.` | score | 0.404 | 0.93 | 0.9 | ok |
| Fixed:GreedyDOptimal | 200 | power50 | `~.` | score | 0.446 | 0.96 | 0.938 | ok |
| Fixed:GreedyDOptimal | 50 | power80 | `~.` | score | 0.66 | 0.904 | 0.9 | ok |
| Fixed:GreedyDOptimal | 200 | power80 | `~.` | score | 0.726 | 0.954 | 0.938 | ok |
| Fixed:GreedyDOptimal | 50 | power20 | `~.` | wald | 0.134 | 0.96 | 0.9 | ok |
| Fixed:GreedyDOptimal | 200 | power20 | `~.` | wald | 0.156 | 0.958 | 0.938 | ok |
| Fixed:GreedyDOptimal | 50 | power50 | `~.` | wald | 0.348 | 0.956 | 0.9 | ok |
| Fixed:GreedyDOptimal | 200 | power50 | `~.` | wald | 0.44 | 0.954 | 0.938 | ok |
| Fixed:GreedyDOptimal | 50 | power80 | `~.` | wald | 0.592 | 0.946 | 0.9 | ok |
| Fixed:GreedyDOptimal | 200 | power80 | `~.` | wald | 0.72 | 0.942 | 0.938 | ok |
| Fixed:GreedyDOptimal | 50 | power20 | `~1` | gradient | 0.144 | 0.966 | 0.9 | ok |
| Fixed:GreedyDOptimal | 200 | power20 | `~1` | gradient | 0.108 | 0.978 | 0.938 | ok |
| Fixed:GreedyDOptimal | 50 | power50 | `~1` | gradient | 0.386 | 0.964 | 0.9 | ok |
| Fixed:GreedyDOptimal | 200 | power50 | `~1` | gradient | 0.364 | 0.968 | 0.938 | ok |
| Fixed:GreedyDOptimal | 50 | power80 | `~1` | gradient | 0.648 | 0.948 | 0.9 | ok |
| Fixed:GreedyDOptimal | 200 | power80 | `~1` | gradient | 0.662 | 0.97 | 0.938 | ok |
| Fixed:GreedyDOptimal | 50 | power20 | `~1` | lik_ratio | 0.12 | 0.98 | 0.9 | ok |
| Fixed:GreedyDOptimal | 200 | power20 | `~1` | lik_ratio | 0.104 | 0.982 | 0.938 | ok |
| Fixed:GreedyDOptimal | 50 | power50 | `~1` | lik_ratio | 0.342 | 0.982 | 0.9 | ok |
| Fixed:GreedyDOptimal | 200 | power50 | `~1` | lik_ratio | 0.348 | 0.978 | 0.938 | ok |
| Fixed:GreedyDOptimal | 50 | power80 | `~1` | lik_ratio | 0.604 | 0.972 | 0.9 | ok |
| Fixed:GreedyDOptimal | 200 | power80 | `~1` | lik_ratio | 0.646 | 0.98 | 0.938 | ok |
| Fixed:GreedyDOptimal | 50 | power20 | `~1` | rand | 0.154 |  | 0.95 | ok |
| Fixed:GreedyDOptimal | 200 | power20 | `~1` | rand | 0.138 |  | 0.95 | ok |
| Fixed:GreedyDOptimal | 50 | power50 | `~1` | rand | 0.374 |  | 0.95 | ok |
| Fixed:GreedyDOptimal | 200 | power50 | `~1` | rand | 0.396 |  | 0.95 | ok |
| Fixed:GreedyDOptimal | 50 | power80 | `~1` | rand | 0.616 |  | 0.95 | ok |
| Fixed:GreedyDOptimal | 200 | power80 | `~1` | rand | 0.702 |  | 0.95 | ok |
| Fixed:GreedyDOptimal | 50 | power20 | `~1` | score | 0.118 | 0.974 | 0.9 | ok |
| Fixed:GreedyDOptimal | 200 | power20 | `~1` | score | 0.104 | 0.982 | 0.938 | ok |
| Fixed:GreedyDOptimal | 50 | power50 | `~1` | score | 0.326 | 0.974 | 0.9 | ok |
| Fixed:GreedyDOptimal | 200 | power50 | `~1` | score | 0.344 | 0.976 | 0.938 | ok |
| Fixed:GreedyDOptimal | 50 | power80 | `~1` | score | 0.588 | 0.974 | 0.9 | ok |
| Fixed:GreedyDOptimal | 200 | power80 | `~1` | score | 0.644 | 0.978 | 0.938 | ok |
| Fixed:GreedyDOptimal | 50 | power20 | `~1` | wald | 0.098 | 0.984 | 0.9 | ok |
| Fixed:GreedyDOptimal | 200 | power20 | `~1` | wald | 0.102 | 0.978 | 0.938 | ok |
| Fixed:GreedyDOptimal | 50 | power50 | `~1` | wald | 0.282 | 0.976 | 0.9 | ok |
| Fixed:GreedyDOptimal | 200 | power50 | `~1` | wald | 0.338 | 0.972 | 0.938 | ok |
| Fixed:GreedyDOptimal | 50 | power80 | `~1` | wald | 0.534 | 0.966 | 0.9 | ok |
| Fixed:GreedyDOptimal | 200 | power80 | `~1` | wald | 0.628 | 0.972 | 0.938 | ok |
| Fixed:GreedyDOptimal@0.2 | 50 | power20 | `~.` | gradient | 0.182 | 0.92 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 200 | power20 | `~.` | gradient | 0.17 | 0.942 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 50 | power50 | `~.` | gradient | 0.396 | 0.906 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 200 | power50 | `~.` | gradient | 0.34 | 0.944 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 50 | power80 | `~.` | gradient | 0.608 | 0.883 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 200 | power80 | `~.` | gradient | 0.6 | 0.93 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 50 | power20 | `~.` | lik_ratio | 0.138 | 0.958 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 200 | power20 | `~.` | lik_ratio | 0.176 | 0.952 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 50 | power50 | `~.` | lik_ratio | 0.312 | 0.95 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 200 | power50 | `~.` | lik_ratio | 0.33 | 0.946 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 50 | power80 | `~.` | lik_ratio | 0.522 | 0.958 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 200 | power80 | `~.` | lik_ratio | 0.582 | 0.946 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 50 | power20 | `~.` | rand | 0.11 |  | 0.95 | ok |
| Fixed:GreedyDOptimal@0.2 | 200 | power20 | `~.` | rand | 0.146 |  | 0.95 | ok |
| Fixed:GreedyDOptimal@0.2 | 50 | power50 | `~.` | rand | 0.266 |  | 0.95 | ok |
| Fixed:GreedyDOptimal@0.2 | 200 | power50 | `~.` | rand | 0.298 |  | 0.95 | ok |
| Fixed:GreedyDOptimal@0.2 | 50 | power80 | `~.` | rand | 0.484 |  | 0.95 | ok |
| Fixed:GreedyDOptimal@0.2 | 200 | power80 | `~.` | rand | 0.55 |  | 0.95 | ok |
| Fixed:GreedyDOptimal@0.2 | 50 | power20 | `~.` | score | 0.12 | 0.96 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 200 | power20 | `~.` | score | 0.166 | 0.95 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 50 | power50 | `~.` | score | 0.27 | 0.972 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 200 | power50 | `~.` | score | 0.322 | 0.952 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 50 | power80 | `~.` | score | 0.456 | 0.966 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 200 | power80 | `~.` | score | 0.572 | 0.948 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 50 | power20 | `~.` | wald | 0.116 | 0.952 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 200 | power20 | `~.` | wald | 0.148 | 0.95 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 50 | power50 | `~.` | wald | 0.25 | 0.948 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 200 | power50 | `~.` | wald | 0.302 | 0.942 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 50 | power80 | `~.` | wald | 0.392 | 0.94 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 200 | power80 | `~.` | wald | 0.54 | 0.95 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 50 | power20 | `~1` | gradient | 0.112 | 0.97 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 200 | power20 | `~1` | gradient | 0.102 | 0.968 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 50 | power50 | `~1` | gradient | 0.27 | 0.95 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 200 | power50 | `~1` | gradient | 0.25 | 0.962 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 50 | power80 | `~1` | gradient | 0.468 | 0.943 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 200 | power80 | `~1` | gradient | 0.49 | 0.962 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 50 | power20 | `~1` | lik_ratio | 0.118 | 0.984 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 200 | power20 | `~1` | lik_ratio | 0.108 | 0.966 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 50 | power50 | `~1` | lik_ratio | 0.256 | 0.98 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 200 | power50 | `~1` | lik_ratio | 0.254 | 0.964 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 50 | power80 | `~1` | lik_ratio | 0.454 | 0.976 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 200 | power80 | `~1` | lik_ratio | 0.504 | 0.972 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 50 | power20 | `~1` | rand | 0.09 |  | 0.95 | ok |
| Fixed:GreedyDOptimal@0.2 | 200 | power20 | `~1` | rand | 0.122 |  | 0.95 | ok |
| Fixed:GreedyDOptimal@0.2 | 50 | power50 | `~1` | rand | 0.218 |  | 0.95 | ok |
| Fixed:GreedyDOptimal@0.2 | 200 | power50 | `~1` | rand | 0.268 |  | 0.95 | ok |
| Fixed:GreedyDOptimal@0.2 | 50 | power80 | `~1` | rand | 0.394 |  | 0.95 | ok |
| Fixed:GreedyDOptimal@0.2 | 200 | power80 | `~1` | rand | 0.512 |  | 0.95 | ok |
| Fixed:GreedyDOptimal@0.2 | 50 | power20 | `~1` | score | 0.098 | 0.99 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 200 | power20 | `~1` | score | 0.094 | 0.968 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 50 | power50 | `~1` | score | 0.23 | 0.998 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 200 | power50 | `~1` | score | 0.238 | 0.962 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 50 | power80 | `~1` | score | 0.418 | 0.986 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 200 | power80 | `~1` | score | 0.482 | 0.964 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 50 | power20 | `~1` | wald | 0.062 | 0.986 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 200 | power20 | `~1` | wald | 0.078 | 0.974 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 50 | power50 | `~1` | wald | 0.148 | 0.98 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 200 | power50 | `~1` | wald | 0.206 | 0.966 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 50 | power80 | `~1` | wald | 0.266 | 0.972 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 200 | power80 | `~1` | wald | 0.432 | 0.976 | 0.9 | ok |
| Fixed:iBCRD | 50 | power20 | `~.` | gradient | 0.222 | 0.92 | 0.9 | ok |
| Fixed:iBCRD | 200 | power20 | `~.` | gradient | 0.208 | 0.96 | 0.938 | ok |
| Fixed:iBCRD | 50 | power50 | `~.` | gradient | 0.466 | 0.918 | 0.9 | ok |
| Fixed:iBCRD | 200 | power50 | `~.` | gradient | 0.494 | 0.958 | 0.938 | ok |
| Fixed:iBCRD | 50 | power80 | `~.` | gradient | 0.716 | 0.888 | 0.9 | ok |
| Fixed:iBCRD | 200 | power80 | `~.` | gradient | 0.764 | 0.952 | 0.938 | ok |
| Fixed:iBCRD | 50 | power20 | `~.` | lik_ratio | 0.15 | 0.946 | 0.9 | ok |
| Fixed:iBCRD | 200 | power20 | `~.` | lik_ratio | 0.194 | 0.964 | 0.938 | ok |
| Fixed:iBCRD | 50 | power50 | `~.` | lik_ratio | 0.384 | 0.952 | 0.9 | ok |
| Fixed:iBCRD | 200 | power50 | `~.` | lik_ratio | 0.476 | 0.966 | 0.938 | ok |
| Fixed:iBCRD | 50 | power80 | `~.` | lik_ratio | 0.614 | 0.944 | 0.9 | ok |
| Fixed:iBCRD | 200 | power80 | `~.` | lik_ratio | 0.738 | 0.962 | 0.938 | ok |
| Fixed:iBCRD | 50 | power20 | `~.` | rand | 0.144 |  | 0.95 | ok |
| Fixed:iBCRD | 200 | power20 | `~.` | rand | 0.174 |  | 0.95 | ok |
| Fixed:iBCRD | 50 | power50 | `~.` | rand | 0.364 |  | 0.95 | ok |
| Fixed:iBCRD | 200 | power50 | `~.` | rand | 0.474 |  | 0.95 | ok |
| Fixed:iBCRD | 50 | power80 | `~.` | rand | 0.62 |  | 0.95 | ok |
| Fixed:iBCRD | 200 | power80 | `~.` | rand | 0.744 |  | 0.95 | ok |
| Fixed:iBCRD | 50 | power20 | `~.` | score | 0.144 | 0.952 | 0.9 | ok |
| Fixed:iBCRD | 200 | power20 | `~.` | score | 0.19 | 0.966 | 0.938 | ok |
| Fixed:iBCRD | 50 | power50 | `~.` | score | 0.362 | 0.946 | 0.9 | ok |
| Fixed:iBCRD | 200 | power50 | `~.` | score | 0.474 | 0.968 | 0.938 | ok |
| Fixed:iBCRD | 50 | power80 | `~.` | score | 0.588 | 0.926 | 0.9 | ok |
| Fixed:iBCRD | 200 | power80 | `~.` | score | 0.736 | 0.964 | 0.938 | ok |
| Fixed:iBCRD | 50 | power20 | `~.` | wald | 0.124 | 0.966 | 0.9 | ok |
| Fixed:iBCRD | 200 | power20 | `~.` | wald | 0.182 | 0.97 | 0.938 | ok |
| Fixed:iBCRD | 50 | power50 | `~.` | wald | 0.324 | 0.966 | 0.9 | ok |
| Fixed:iBCRD | 200 | power50 | `~.` | wald | 0.468 | 0.968 | 0.938 | ok |
| Fixed:iBCRD | 50 | power80 | `~.` | wald | 0.512 | 0.964 | 0.9 | ok |
| Fixed:iBCRD | 200 | power80 | `~.` | wald | 0.732 | 0.966 | 0.938 | ok |
| Fixed:iBCRD | 50 | power20 | `~1` | gradient | 0.18 | 0.944 | 0.9 | ok |
| Fixed:iBCRD | 200 | power20 | `~1` | gradient | 0.144 | 0.966 | 0.938 | ok |
| Fixed:iBCRD | 50 | power50 | `~1` | gradient | 0.386 | 0.956 | 0.9 | ok |
| Fixed:iBCRD | 200 | power50 | `~1` | gradient | 0.416 | 0.962 | 0.938 | ok |
| Fixed:iBCRD | 50 | power80 | `~1` | gradient | 0.644 | 0.946 | 0.9 | ok |
| Fixed:iBCRD | 200 | power80 | `~1` | gradient | 0.676 | 0.958 | 0.938 | ok |
| Fixed:iBCRD | 50 | power20 | `~1` | lik_ratio | 0.14 | 0.974 | 0.9 | ok |
| Fixed:iBCRD | 200 | power20 | `~1` | lik_ratio | 0.138 | 0.972 | 0.938 | ok |
| Fixed:iBCRD | 50 | power50 | `~1` | lik_ratio | 0.344 | 0.97 | 0.9 | ok |
| Fixed:iBCRD | 200 | power50 | `~1` | lik_ratio | 0.4 | 0.964 | 0.938 | ok |
| Fixed:iBCRD | 50 | power80 | `~1` | lik_ratio | 0.598 | 0.974 | 0.9 | ok |
| Fixed:iBCRD | 200 | power80 | `~1` | lik_ratio | 0.672 | 0.962 | 0.938 | ok |
| Fixed:iBCRD | 50 | power20 | `~1` | rand | 0.116 |  | 0.95 | ok |
| Fixed:iBCRD | 200 | power20 | `~1` | rand | 0.116 |  | 0.95 | ok |
| Fixed:iBCRD | 50 | power50 | `~1` | rand | 0.306 |  | 0.95 | ok |
| Fixed:iBCRD | 200 | power50 | `~1` | rand | 0.362 |  | 0.95 | ok |
| Fixed:iBCRD | 50 | power80 | `~1` | rand | 0.536 |  | 0.95 | ok |
| Fixed:iBCRD | 200 | power80 | `~1` | rand | 0.638 |  | 0.95 | ok |
| Fixed:iBCRD | 50 | power20 | `~1` | score | 0.136 | 0.956 | 0.9 | ok |
| Fixed:iBCRD | 200 | power20 | `~1` | score | 0.136 | 0.97 | 0.938 | ok |
| Fixed:iBCRD | 50 | power50 | `~1` | score | 0.336 | 0.962 | 0.9 | ok |
| Fixed:iBCRD | 200 | power50 | `~1` | score | 0.398 | 0.966 | 0.938 | ok |
| Fixed:iBCRD | 50 | power80 | `~1` | score | 0.57 | 0.968 | 0.9 | ok |
| Fixed:iBCRD | 200 | power80 | `~1` | score | 0.67 | 0.962 | 0.938 | ok |
| Fixed:iBCRD | 50 | power20 | `~1` | wald | 0.112 | 0.97 | 0.9 | ok |
| Fixed:iBCRD | 200 | power20 | `~1` | wald | 0.134 | 0.966 | 0.938 | ok |
| Fixed:iBCRD | 50 | power50 | `~1` | wald | 0.3 | 0.966 | 0.9 | ok |
| Fixed:iBCRD | 200 | power50 | `~1` | wald | 0.388 | 0.966 | 0.938 | ok |
| Fixed:iBCRD | 50 | power80 | `~1` | wald | 0.506 | 0.968 | 0.9 | ok |
| Fixed:iBCRD | 200 | power80 | `~1` | wald | 0.656 | 0.964 | 0.938 | ok |
| Fixed:iBCRD@0.2 | 50 | power20 | `~.` | gradient | 0.182 | 0.908 | 0.9 | ok |
| Fixed:iBCRD@0.2 | 200 | power20 | `~.` | gradient | 0.148 | 0.936 | 0.9 | ok |
| Fixed:iBCRD@0.2 | 50 | power50 | `~.` | gradient | 0.356 | 0.918 | 0.9 | ok |
| Fixed:iBCRD@0.2 | 200 | power50 | `~.` | gradient | 0.36 | 0.924 | 0.9 | ok |
| Fixed:iBCRD@0.2 | 50 | power80 | `~.` | gradient | 0.552 | 0.894 | 0.9 | ok |
| Fixed:iBCRD@0.2 | 200 | power80 | `~.` | gradient | 0.598 | 0.93 | 0.9 | ok |
| Fixed:iBCRD@0.2 | 50 | power20 | `~.` | lik_ratio | 0.144 | 0.96 | 0.9 | ok |
| Fixed:iBCRD@0.2 | 200 | power20 | `~.` | lik_ratio | 0.144 | 0.942 | 0.9 | ok |
| Fixed:iBCRD@0.2 | 50 | power50 | `~.` | lik_ratio | 0.28 | 0.964 | 0.9 | ok |
| Fixed:iBCRD@0.2 | 200 | power50 | `~.` | lik_ratio | 0.36 | 0.948 | 0.9 | ok |
| Fixed:iBCRD@0.2 | 50 | power80 | `~.` | lik_ratio | 0.486 | 0.959 | 0.9 | ok |
| Fixed:iBCRD@0.2 | 200 | power80 | `~.` | lik_ratio | 0.592 | 0.938 | 0.9 | ok |
| Fixed:iBCRD@0.2 | 50 | power20 | `~.` | rand | 0.114 |  | 0.95 | ok |
| Fixed:iBCRD@0.2 | 200 | power20 | `~.` | rand | 0.122 |  | 0.95 | ok |
| Fixed:iBCRD@0.2 | 50 | power50 | `~.` | rand | 0.254 |  | 0.95 | ok |
| Fixed:iBCRD@0.2 | 200 | power50 | `~.` | rand | 0.308 |  | 0.95 | ok |
| Fixed:iBCRD@0.2 | 50 | power80 | `~.` | rand | 0.41 |  | 0.95 | ok |
| Fixed:iBCRD@0.2 | 200 | power80 | `~.` | rand | 0.568 |  | 0.95 | ok |
| Fixed:iBCRD@0.2 | 50 | power20 | `~.` | score | 0.118 | 0.97 | 0.9 | ok |
| Fixed:iBCRD@0.2 | 200 | power20 | `~.` | score | 0.134 | 0.94 | 0.9 | ok |
| Fixed:iBCRD@0.2 | 50 | power50 | `~.` | score | 0.24 | 0.974 | 0.9 | ok |
| Fixed:iBCRD@0.2 | 200 | power50 | `~.` | score | 0.34 | 0.95 | 0.9 | ok |
| Fixed:iBCRD@0.2 | 50 | power80 | `~.` | score | 0.424 | 0.954 | 0.9 | ok |
| Fixed:iBCRD@0.2 | 200 | power80 | `~.` | score | 0.578 | 0.942 | 0.9 | ok |
| Fixed:iBCRD@0.2 | 50 | power20 | `~.` | wald | 0.11 | 0.952 | 0.9 | ok |
| Fixed:iBCRD@0.2 | 200 | power20 | `~.` | wald | 0.13 | 0.946 | 0.9 | ok |
| Fixed:iBCRD@0.2 | 50 | power50 | `~.` | wald | 0.208 | 0.948 | 0.9 | ok |
| Fixed:iBCRD@0.2 | 200 | power50 | `~.` | wald | 0.312 | 0.942 | 0.9 | ok |
| Fixed:iBCRD@0.2 | 50 | power80 | `~.` | wald | 0.366 | 0.92 | 0.9 | ok |
| Fixed:iBCRD@0.2 | 200 | power80 | `~.` | wald | 0.544 | 0.946 | 0.9 | ok |
| Fixed:iBCRD@0.2 | 50 | power20 | `~1` | gradient | 0.144 | 0.942 | 0.9 | ok |
| Fixed:iBCRD@0.2 | 200 | power20 | `~1` | gradient | 0.138 | 0.952 | 0.9 | ok |
| Fixed:iBCRD@0.2 | 50 | power50 | `~1` | gradient | 0.298 | 0.944 | 0.9 | ok |
| Fixed:iBCRD@0.2 | 200 | power50 | `~1` | gradient | 0.27 | 0.938 | 0.9 | ok |
| Fixed:iBCRD@0.2 | 50 | power80 | `~1` | gradient | 0.482 | 0.944 | 0.9 | ok |
| Fixed:iBCRD@0.2 | 200 | power80 | `~1` | gradient | 0.466 | 0.95 | 0.9 | ok |
| Fixed:iBCRD@0.2 | 50 | power20 | `~1` | lik_ratio | 0.154 | 0.98 | 0.9 | ok |
| Fixed:iBCRD@0.2 | 200 | power20 | `~1` | lik_ratio | 0.14 | 0.954 | 0.9 | ok |
| Fixed:iBCRD@0.2 | 50 | power50 | `~1` | lik_ratio | 0.278 | 0.98 | 0.9 | ok |
| Fixed:iBCRD@0.2 | 200 | power50 | `~1` | lik_ratio | 0.282 | 0.948 | 0.9 | ok |
| Fixed:iBCRD@0.2 | 50 | power80 | `~1` | lik_ratio | 0.472 | 0.973 | 0.9 | ok |
| Fixed:iBCRD@0.2 | 200 | power80 | `~1` | lik_ratio | 0.472 | 0.956 | 0.9 | ok |
| Fixed:iBCRD@0.2 | 50 | power20 | `~1` | rand | 0.074 |  | 0.95 | ok |
| Fixed:iBCRD@0.2 | 200 | power20 | `~1` | rand | 0.098 |  | 0.95 | ok |
| Fixed:iBCRD@0.2 | 50 | power50 | `~1` | rand | 0.18 |  | 0.95 | ok |
| Fixed:iBCRD@0.2 | 200 | power50 | `~1` | rand | 0.228 |  | 0.95 | ok |
| Fixed:iBCRD@0.2 | 50 | power80 | `~1` | rand | 0.342 |  | 0.95 | ok |
| Fixed:iBCRD@0.2 | 200 | power80 | `~1` | rand | 0.4 |  | 0.95 | ok |
| Fixed:iBCRD@0.2 | 50 | power20 | `~1` | score | 0.122 | 0.99 | 0.9 | ok |
| Fixed:iBCRD@0.2 | 200 | power20 | `~1` | score | 0.126 | 0.958 | 0.9 | ok |
| Fixed:iBCRD@0.2 | 50 | power50 | `~1` | score | 0.238 | 0.996 | 0.9 | ok |
| Fixed:iBCRD@0.2 | 200 | power50 | `~1` | score | 0.266 | 0.95 | 0.9 | ok |
| Fixed:iBCRD@0.2 | 50 | power80 | `~1` | score | 0.428 | 0.986 | 0.9 | ok |
| Fixed:iBCRD@0.2 | 200 | power80 | `~1` | score | 0.46 | 0.948 | 0.9 | ok |
| Fixed:iBCRD@0.2 | 50 | power20 | `~1` | wald | 0.078 | 0.964 | 0.9 | ok |
| Fixed:iBCRD@0.2 | 200 | power20 | `~1` | wald | 0.106 | 0.96 | 0.9 | ok |
| Fixed:iBCRD@0.2 | 50 | power50 | `~1` | wald | 0.172 | 0.964 | 0.9 | ok |
| Fixed:iBCRD@0.2 | 200 | power50 | `~1` | wald | 0.234 | 0.952 | 0.9 | ok |
| Fixed:iBCRD@0.2 | 50 | power80 | `~1` | wald | 0.292 | 0.944 | 0.9 | ok |
| Fixed:iBCRD@0.2 | 200 | power80 | `~1` | wald | 0.4 | 0.952 | 0.9 | ok |
| Fixed:MatchingGreedyPairSwitching | 50 | power20 | `~.` | gradient | 0.266 | 0.92 | 0.9 | ok |
| Fixed:MatchingGreedyPairSwitching | 200 | power20 | `~.` | gradient | 0.2 | 0.94 | 0.938 | ok |
| Fixed:MatchingGreedyPairSwitching | 50 | power50 | `~.` | gradient | 0.514 | 0.886 | 0.9 | ok |
| Fixed:MatchingGreedyPairSwitching | 200 | power50 | `~.` | gradient | 0.494 | 0.944 | 0.938 | ok |
| Fixed:MatchingGreedyPairSwitching | 50 | power80 | `~.` | gradient | 0.768 | 0.88 | 0.9 | ok |
| Fixed:MatchingGreedyPairSwitching | 200 | power80 | `~.` | gradient | 0.79 | 0.944 | 0.938 | ok |
| Fixed:MatchingGreedyPairSwitching | 50 | power20 | `~.` | lik_ratio | 0.214 | 0.944 | 0.9 | ok |
| Fixed:MatchingGreedyPairSwitching | 200 | power20 | `~.` | lik_ratio | 0.186 | 0.946 | 0.938 | ok |
| Fixed:MatchingGreedyPairSwitching | 50 | power50 | `~.` | lik_ratio | 0.432 | 0.93 | 0.9 | ok |
| Fixed:MatchingGreedyPairSwitching | 200 | power50 | `~.` | lik_ratio | 0.466 | 0.954 | 0.938 | ok |
| Fixed:MatchingGreedyPairSwitching | 50 | power80 | `~.` | lik_ratio | 0.702 | 0.924 | 0.9 | ok |
| Fixed:MatchingGreedyPairSwitching | 200 | power80 | `~.` | lik_ratio | 0.77 | 0.954 | 0.938 | ok |
| Fixed:MatchingGreedyPairSwitching | 50 | power20 | `~.` | rand | 0.212 |  | 0.95 | ok |
| Fixed:MatchingGreedyPairSwitching | 200 | power20 | `~.` | rand | 0.194 |  | 0.95 | ok |
| Fixed:MatchingGreedyPairSwitching | 50 | power50 | `~.` | rand | 0.408 |  | 0.95 | ok |
| Fixed:MatchingGreedyPairSwitching | 200 | power50 | `~.` | rand | 0.446 |  | 0.95 | ok |
| Fixed:MatchingGreedyPairSwitching | 50 | power80 | `~.` | rand | 0.658 |  | 0.95 | ok |
| Fixed:MatchingGreedyPairSwitching | 200 | power80 | `~.` | rand | 0.758 |  | 0.95 | ok |
| Fixed:MatchingGreedyPairSwitching | 50 | power20 | `~.` | score | 0.204 | 0.944 | 0.9 | ok |
| Fixed:MatchingGreedyPairSwitching | 200 | power20 | `~.` | score | 0.186 | 0.95 | 0.938 | ok |
| Fixed:MatchingGreedyPairSwitching | 50 | power50 | `~.` | score | 0.408 | 0.904 | 0.9 | ok |
| Fixed:MatchingGreedyPairSwitching | 200 | power50 | `~.` | score | 0.466 | 0.954 | 0.938 | ok |
| Fixed:MatchingGreedyPairSwitching | 50 | power80 | `~.` | score | 0.682 | 0.892 | 0.9 | ok |
| Fixed:MatchingGreedyPairSwitching | 200 | power80 | `~.` | score | 0.768 | 0.952 | 0.938 | ok |
| Fixed:MatchingGreedyPairSwitching | 50 | power20 | `~.` | wald | 0.176 | 0.954 | 0.9 | ok |
| Fixed:MatchingGreedyPairSwitching | 200 | power20 | `~.` | wald | 0.184 | 0.95 | 0.938 | ok |
| Fixed:MatchingGreedyPairSwitching | 50 | power50 | `~.` | wald | 0.378 | 0.944 | 0.9 | ok |
| Fixed:MatchingGreedyPairSwitching | 200 | power50 | `~.` | wald | 0.452 | 0.952 | 0.938 | ok |
| Fixed:MatchingGreedyPairSwitching | 50 | power80 | `~.` | wald | 0.602 | 0.942 | 0.9 | ok |
| Fixed:MatchingGreedyPairSwitching | 200 | power80 | `~.` | wald | 0.766 | 0.95 | 0.938 | ok |
| Fixed:MatchingGreedyPairSwitching | 50 | power20 | `~1` | gradient | 0.182 | 0.958 | 0.9 | ok |
| Fixed:MatchingGreedyPairSwitching | 200 | power20 | `~1` | gradient | 0.134 | 0.966 | 0.938 | ok |
| Fixed:MatchingGreedyPairSwitching | 50 | power50 | `~1` | gradient | 0.376 | 0.954 | 0.9 | ok |
| Fixed:MatchingGreedyPairSwitching | 200 | power50 | `~1` | gradient | 0.38 | 0.966 | 0.938 | ok |
| Fixed:MatchingGreedyPairSwitching | 50 | power80 | `~1` | gradient | 0.666 | 0.95 | 0.9 | ok |
| Fixed:MatchingGreedyPairSwitching | 200 | power80 | `~1` | gradient | 0.694 | 0.964 | 0.938 | ok |
| Fixed:MatchingGreedyPairSwitching | 50 | power20 | `~1` | lik_ratio | 0.164 | 0.97 | 0.9 | ok |
| Fixed:MatchingGreedyPairSwitching | 200 | power20 | `~1` | lik_ratio | 0.128 | 0.972 | 0.938 | ok |
| Fixed:MatchingGreedyPairSwitching | 50 | power50 | `~1` | lik_ratio | 0.348 | 0.972 | 0.9 | ok |
| Fixed:MatchingGreedyPairSwitching | 200 | power50 | `~1` | lik_ratio | 0.366 | 0.968 | 0.938 | ok |
| Fixed:MatchingGreedyPairSwitching | 50 | power80 | `~1` | lik_ratio | 0.622 | 0.978 | 0.9 | ok |
| Fixed:MatchingGreedyPairSwitching | 200 | power80 | `~1` | lik_ratio | 0.678 | 0.964 | 0.938 | ok |
| Fixed:MatchingGreedyPairSwitching | 50 | power20 | `~1` | rand | 0.18 |  | 0.95 | ok |
| Fixed:MatchingGreedyPairSwitching | 200 | power20 | `~1` | rand | 0.166 |  | 0.95 | ok |
| Fixed:MatchingGreedyPairSwitching | 50 | power50 | `~1` | rand | 0.362 |  | 0.95 | ok |
| Fixed:MatchingGreedyPairSwitching | 200 | power50 | `~1` | rand | 0.416 |  | 0.95 | ok |
| Fixed:MatchingGreedyPairSwitching | 50 | power80 | `~1` | rand | 0.61 |  | 0.95 | ok |
| Fixed:MatchingGreedyPairSwitching | 200 | power80 | `~1` | rand | 0.734 |  | 0.95 | ok |
| Fixed:MatchingGreedyPairSwitching | 50 | power20 | `~1` | score | 0.156 | 0.964 | 0.9 | ok |
| Fixed:MatchingGreedyPairSwitching | 200 | power20 | `~1` | score | 0.124 | 0.972 | 0.938 | ok |
| Fixed:MatchingGreedyPairSwitching | 50 | power50 | `~1` | score | 0.34 | 0.958 | 0.9 | ok |
| Fixed:MatchingGreedyPairSwitching | 200 | power50 | `~1` | score | 0.364 | 0.968 | 0.938 | ok |
| Fixed:MatchingGreedyPairSwitching | 50 | power80 | `~1` | score | 0.61 | 0.958 | 0.9 | ok |
| Fixed:MatchingGreedyPairSwitching | 200 | power80 | `~1` | score | 0.676 | 0.964 | 0.938 | ok |
| Fixed:MatchingGreedyPairSwitching | 50 | power20 | `~1` | wald | 0.128 | 0.97 | 0.9 | ok |
| Fixed:MatchingGreedyPairSwitching | 200 | power20 | `~1` | wald | 0.122 | 0.968 | 0.938 | ok |
| Fixed:MatchingGreedyPairSwitching | 50 | power50 | `~1` | wald | 0.314 | 0.974 | 0.9 | ok |
| Fixed:MatchingGreedyPairSwitching | 200 | power50 | `~1` | wald | 0.364 | 0.968 | 0.938 | ok |
| Fixed:MatchingGreedyPairSwitching | 50 | power80 | `~1` | wald | 0.56 | 0.98 | 0.9 | ok |
| Fixed:MatchingGreedyPairSwitching | 200 | power80 | `~1` | wald | 0.672 | 0.964 | 0.938 | ok |
| Fixed:Optimal | 50 | power20 | `~.` | gradient | 0.226 | 0.924 | 0.9 | ok |
| Fixed:Optimal | 200 | power20 | `~.` | gradient | 0.202 | 0.946 | 0.938 | ok |
| Fixed:Optimal | 50 | power50 | `~.` | gradient | 0.504 | 0.904 | 0.9 | ok |
| Fixed:Optimal | 200 | power50 | `~.` | gradient | 0.502 | 0.944 | 0.938 | ok |
| Fixed:Optimal | 50 | power80 | `~.` | gradient | 0.756 | 0.898 | 0.9 | ok |
| Fixed:Optimal | 200 | power80 | `~.` | gradient | 0.756 | 0.946 | 0.938 | ok |
| Fixed:Optimal | 50 | power20 | `~.` | lik_ratio | 0.154 | 0.954 | 0.9 | ok |
| Fixed:Optimal | 200 | power20 | `~.` | lik_ratio | 0.182 | 0.956 | 0.938 | ok |
| Fixed:Optimal | 50 | power50 | `~.` | lik_ratio | 0.404 | 0.942 | 0.9 | ok |
| Fixed:Optimal | 200 | power50 | `~.` | lik_ratio | 0.472 | 0.95 | 0.938 | ok |
| Fixed:Optimal | 50 | power80 | `~.` | lik_ratio | 0.688 | 0.946 | 0.9 | ok |
| Fixed:Optimal | 200 | power80 | `~.` | lik_ratio | 0.742 | 0.95 | 0.938 | ok |
| Fixed:Optimal | 50 | power20 | `~.` | score | 0.15 | 0.956 | 0.9 | ok |
| Fixed:Optimal | 200 | power20 | `~.` | score | 0.18 | 0.956 | 0.938 | ok |
| Fixed:Optimal | 50 | power50 | `~.` | score | 0.378 | 0.918 | 0.9 | ok |
| Fixed:Optimal | 200 | power50 | `~.` | score | 0.47 | 0.952 | 0.938 | ok |
| Fixed:Optimal | 50 | power80 | `~.` | score | 0.672 | 0.914 | 0.9 | ok |
| Fixed:Optimal | 200 | power80 | `~.` | score | 0.732 | 0.954 | 0.938 | ok |
| Fixed:Optimal | 50 | power20 | `~.` | wald | 0.122 | 0.964 | 0.9 | ok |
| Fixed:Optimal | 200 | power20 | `~.` | wald | 0.172 | 0.954 | 0.938 | ok |
| Fixed:Optimal | 50 | power50 | `~.` | wald | 0.342 | 0.952 | 0.9 | ok |
| Fixed:Optimal | 200 | power50 | `~.` | wald | 0.462 | 0.954 | 0.938 | ok |
| Fixed:Optimal | 50 | power80 | `~.` | wald | 0.574 | 0.952 | 0.9 | ok |
| Fixed:Optimal | 200 | power80 | `~.` | wald | 0.724 | 0.964 | 0.938 | ok |
| Fixed:Optimal | 50 | power20 | `~1` | gradient | 0.136 | 0.97 | 0.9 | ok |
| Fixed:Optimal | 200 | power20 | `~1` | gradient | 0.126 | 0.966 | 0.938 | ok |
| Fixed:Optimal | 50 | power50 | `~1` | gradient | 0.354 | 0.962 | 0.9 | ok |
| Fixed:Optimal | 200 | power50 | `~1` | gradient | 0.396 | 0.962 | 0.938 | ok |
| Fixed:Optimal | 50 | power80 | `~1` | gradient | 0.63 | 0.952 | 0.9 | ok |
| Fixed:Optimal | 200 | power80 | `~1` | gradient | 0.67 | 0.962 | 0.938 | ok |
| Fixed:Optimal | 50 | power20 | `~1` | lik_ratio | 0.106 | 0.98 | 0.9 | ok |
| Fixed:Optimal | 200 | power20 | `~1` | lik_ratio | 0.12 | 0.968 | 0.938 | ok |
| Fixed:Optimal | 50 | power50 | `~1` | lik_ratio | 0.3 | 0.984 | 0.9 | ok |
| Fixed:Optimal | 200 | power50 | `~1` | lik_ratio | 0.388 | 0.966 | 0.938 | ok |
| Fixed:Optimal | 50 | power80 | `~1` | lik_ratio | 0.576 | 0.978 | 0.9 | ok |
| Fixed:Optimal | 200 | power80 | `~1` | lik_ratio | 0.656 | 0.966 | 0.938 | ok |
| Fixed:Optimal | 50 | power20 | `~1` | score | 0.102 | 0.976 | 0.9 | ok |
| Fixed:Optimal | 200 | power20 | `~1` | score | 0.116 | 0.968 | 0.938 | ok |
| Fixed:Optimal | 50 | power50 | `~1` | score | 0.29 | 0.968 | 0.9 | ok |
| Fixed:Optimal | 200 | power50 | `~1` | score | 0.382 | 0.966 | 0.938 | ok |
| Fixed:Optimal | 50 | power80 | `~1` | score | 0.556 | 0.968 | 0.9 | ok |
| Fixed:Optimal | 200 | power80 | `~1` | score | 0.656 | 0.968 | 0.938 | ok |
| Fixed:Optimal | 50 | power20 | `~1` | wald | 0.096 | 0.982 | 0.9 | ok |
| Fixed:Optimal | 200 | power20 | `~1` | wald | 0.112 | 0.968 | 0.938 | ok |
| Fixed:Optimal | 50 | power50 | `~1` | wald | 0.258 | 0.978 | 0.9 | ok |
| Fixed:Optimal | 200 | power50 | `~1` | wald | 0.374 | 0.964 | 0.938 | ok |
| Fixed:Optimal | 50 | power80 | `~1` | wald | 0.48 | 0.976 | 0.9 | ok |
| Fixed:Optimal | 200 | power80 | `~1` | wald | 0.638 | 0.968 | 0.938 | ok |
| Fixed:Optimal@0.2 | 50 | power20 | `~.` | gradient | 0.196 | 0.902 | 0.9 | ok |
| Fixed:Optimal@0.2 | 200 | power20 | `~.` | gradient | 0.186 | 0.922 | 0.9 | ok |
| Fixed:Optimal@0.2 | 50 | power50 | `~.` | gradient | 0.39 | 0.885 | 0.9 | ok |
| Fixed:Optimal@0.2 | 200 | power50 | `~.` | gradient | 0.342 | 0.932 | 0.9 | ok |
| Fixed:Optimal@0.2 | 50 | power80 | `~.` | gradient | 0.6 | 0.889 | 0.9 | ok |
| Fixed:Optimal@0.2 | 200 | power80 | `~.` | gradient | 0.624 | 0.918 | 0.9 | ok |
| Fixed:Optimal@0.2 | 50 | power20 | `~.` | lik_ratio | 0.156 | 0.95 | 0.9 | ok |
| Fixed:Optimal@0.2 | 200 | power20 | `~.` | lik_ratio | 0.186 | 0.92 | 0.9 | ok |
| Fixed:Optimal@0.2 | 50 | power50 | `~.` | lik_ratio | 0.324 | 0.954 | 0.9 | ok |
| Fixed:Optimal@0.2 | 200 | power50 | `~.` | lik_ratio | 0.352 | 0.932 | 0.9 | ok |
| Fixed:Optimal@0.2 | 50 | power80 | `~.` | lik_ratio | 0.544 | 0.959 | 0.9 | ok |
| Fixed:Optimal@0.2 | 200 | power80 | `~.` | lik_ratio | 0.61 | 0.918 | 0.9 | ok |
| Fixed:Optimal@0.2 | 50 | power20 | `~.` | score | 0.132 | 0.964 | 0.9 | ok |
| Fixed:Optimal@0.2 | 200 | power20 | `~.` | score | 0.18 | 0.932 | 0.9 | ok |
| Fixed:Optimal@0.2 | 50 | power50 | `~.` | score | 0.28 | 0.964 | 0.9 | ok |
| Fixed:Optimal@0.2 | 200 | power50 | `~.` | score | 0.338 | 0.942 | 0.9 | ok |
| Fixed:Optimal@0.2 | 50 | power80 | `~.` | score | 0.476 | 0.969 | 0.9 | ok |
| Fixed:Optimal@0.2 | 200 | power80 | `~.` | score | 0.6 | 0.93 | 0.9 | ok |
| Fixed:Optimal@0.2 | 50 | power20 | `~.` | wald | 0.134 | 0.924 | 0.9 | ok |
| Fixed:Optimal@0.2 | 200 | power20 | `~.` | wald | 0.166 | 0.932 | 0.9 | ok |
| Fixed:Optimal@0.2 | 50 | power50 | `~.` | wald | 0.256 | 0.938 | 0.9 | ok |
| Fixed:Optimal@0.2 | 200 | power50 | `~.` | wald | 0.304 | 0.948 | 0.9 | ok |
| Fixed:Optimal@0.2 | 50 | power80 | `~.` | wald | 0.416 | 0.916 | 0.9 | ok |
| Fixed:Optimal@0.2 | 200 | power80 | `~.` | wald | 0.56 | 0.94 | 0.9 | ok |
| Fixed:Optimal@0.2 | 50 | power20 | `~1` | gradient | 0.132 | 0.948 | 0.9 | ok |
| Fixed:Optimal@0.2 | 200 | power20 | `~1` | gradient | 0.13 | 0.958 | 0.9 | ok |
| Fixed:Optimal@0.2 | 50 | power50 | `~1` | gradient | 0.276 | 0.931 | 0.9 | ok |
| Fixed:Optimal@0.2 | 200 | power50 | `~1` | gradient | 0.292 | 0.962 | 0.9 | ok |
| Fixed:Optimal@0.2 | 50 | power80 | `~1` | gradient | 0.488 | 0.93 | 0.9 | ok |
| Fixed:Optimal@0.2 | 200 | power80 | `~1` | gradient | 0.516 | 0.954 | 0.9 | ok |
| Fixed:Optimal@0.2 | 50 | power20 | `~1` | lik_ratio | 0.128 | 0.98 | 0.9 | ok |
| Fixed:Optimal@0.2 | 200 | power20 | `~1` | lik_ratio | 0.142 | 0.954 | 0.9 | ok |
| Fixed:Optimal@0.2 | 50 | power50 | `~1` | lik_ratio | 0.278 | 0.978 | 0.9 | ok |
| Fixed:Optimal@0.2 | 200 | power50 | `~1` | lik_ratio | 0.294 | 0.968 | 0.9 | ok |
| Fixed:Optimal@0.2 | 50 | power80 | `~1` | lik_ratio | 0.49 | 0.969 | 0.9 | ok |
| Fixed:Optimal@0.2 | 200 | power80 | `~1` | lik_ratio | 0.524 | 0.972 | 0.9 | ok |
| Fixed:Optimal@0.2 | 50 | power20 | `~1` | score | 0.104 | 0.99 | 0.9 | ok |
| Fixed:Optimal@0.2 | 200 | power20 | `~1` | score | 0.136 | 0.96 | 0.9 | ok |
| Fixed:Optimal@0.2 | 50 | power50 | `~1` | score | 0.246 | 0.996 | 0.9 | ok |
| Fixed:Optimal@0.2 | 200 | power50 | `~1` | score | 0.28 | 0.97 | 0.9 | ok |
| Fixed:Optimal@0.2 | 50 | power80 | `~1` | score | 0.434 | 0.994 | 0.9 | ok |
| Fixed:Optimal@0.2 | 200 | power80 | `~1` | score | 0.498 | 0.96 | 0.9 | ok |
| Fixed:Optimal@0.2 | 50 | power20 | `~1` | wald | 0.086 | 0.954 | 0.9 | ok |
| Fixed:Optimal@0.2 | 200 | power20 | `~1` | wald | 0.118 | 0.968 | 0.9 | ok |
| Fixed:Optimal@0.2 | 50 | power50 | `~1` | wald | 0.168 | 0.962 | 0.9 | ok |
| Fixed:Optimal@0.2 | 200 | power50 | `~1` | wald | 0.252 | 0.966 | 0.9 | ok |
| Fixed:Optimal@0.2 | 50 | power80 | `~1` | wald | 0.288 | 0.942 | 0.9 | ok |
| Fixed:Optimal@0.2 | 200 | power80 | `~1` | wald | 0.436 | 0.972 | 0.9 | ok |
| Fixed:OptimalBlocks | 50 | power20 | `~.` | gradient | 0.248 | 0.91 | 0.9 | ok |
| Fixed:OptimalBlocks | 200 | power20 | `~.` | gradient | 0.206 | 0.94 | 0.938 | ok |
| Fixed:OptimalBlocks | 50 | power50 | `~.` | gradient | 0.496 | 0.89 | 0.9 | ok |
| Fixed:OptimalBlocks | 200 | power50 | `~.` | gradient | 0.476 | 0.94 | 0.938 | ok |
| Fixed:OptimalBlocks | 50 | power80 | `~.` | gradient | 0.716 | 0.862 | 0.9 | ok |
| Fixed:OptimalBlocks | 200 | power80 | `~.` | gradient | 0.756 | 0.922 | 0.938 | ok |
| Fixed:OptimalBlocks | 50 | power20 | `~.` | lik_ratio | 0.172 | 0.946 | 0.9 | ok |
| Fixed:OptimalBlocks | 200 | power20 | `~.` | lik_ratio | 0.188 | 0.948 | 0.938 | ok |
| Fixed:OptimalBlocks | 50 | power50 | `~.` | lik_ratio | 0.406 | 0.932 | 0.9 | ok |
| Fixed:OptimalBlocks | 200 | power50 | `~.` | lik_ratio | 0.456 | 0.942 | 0.938 | ok |
| Fixed:OptimalBlocks | 50 | power80 | `~.` | lik_ratio | 0.644 | 0.924 | 0.9 | ok |
| Fixed:OptimalBlocks | 200 | power80 | `~.` | lik_ratio | 0.726 | 0.938 | 0.938 | ok |
| Fixed:OptimalBlocks | 50 | power20 | `~.` | rand | 0.182 |  | 0.95 | ok |
| Fixed:OptimalBlocks | 200 | power20 | `~.` | rand | 0.186 |  | 0.95 | ok |
| Fixed:OptimalBlocks | 50 | power50 | `~.` | rand | 0.412 |  | 0.95 | ok |
| Fixed:OptimalBlocks | 200 | power50 | `~.` | rand | 0.452 |  | 0.95 | ok |
| Fixed:OptimalBlocks | 50 | power80 | `~.` | rand | 0.632 |  | 0.95 | ok |
| Fixed:OptimalBlocks | 200 | power80 | `~.` | rand | 0.712 |  | 0.95 | ok |
| Fixed:OptimalBlocks | 50 | power20 | `~.` | score | 0.156 | 0.944 | 0.9 | ok |
| Fixed:OptimalBlocks | 200 | power20 | `~.` | score | 0.186 | 0.946 | 0.938 | ok |
| Fixed:OptimalBlocks | 50 | power50 | `~.` | score | 0.396 | 0.92 | 0.9 | ok |
| Fixed:OptimalBlocks | 200 | power50 | `~.` | score | 0.45 | 0.946 | 0.938 | ok |
| Fixed:OptimalBlocks | 50 | power80 | `~.` | score | 0.626 | 0.894 | 0.9 | ok |
| Fixed:OptimalBlocks | 200 | power80 | `~.` | score | 0.726 | 0.934 | 0.938 | ok |
| Fixed:OptimalBlocks | 50 | power20 | `~.` | wald | 0.152 | 0.954 | 0.9 | ok |
| Fixed:OptimalBlocks | 200 | power20 | `~.` | wald | 0.178 | 0.948 | 0.938 | ok |
| Fixed:OptimalBlocks | 50 | power50 | `~.` | wald | 0.346 | 0.95 | 0.9 | ok |
| Fixed:OptimalBlocks | 200 | power50 | `~.` | wald | 0.434 | 0.948 | 0.938 | ok |
| Fixed:OptimalBlocks | 50 | power80 | `~.` | wald | 0.564 | 0.94 | 0.9 | ok |
| Fixed:OptimalBlocks | 200 | power80 | `~.` | wald | 0.718 | 0.942 | 0.938 | ok |
| Fixed:OptimalBlocks | 50 | power20 | `~1` | gradient | 0.172 | 0.956 | 0.9 | ok |
| Fixed:OptimalBlocks | 200 | power20 | `~1` | gradient | 0.162 | 0.968 | 0.938 | ok |
| Fixed:OptimalBlocks | 50 | power50 | `~1` | gradient | 0.41 | 0.942 | 0.9 | ok |
| Fixed:OptimalBlocks | 200 | power50 | `~1` | gradient | 0.37 | 0.962 | 0.938 | ok |
| Fixed:OptimalBlocks | 50 | power80 | `~1` | gradient | 0.65 | 0.93 | 0.9 | ok |
| Fixed:OptimalBlocks | 200 | power80 | `~1` | gradient | 0.652 | 0.954 | 0.938 | ok |
| Fixed:OptimalBlocks | 50 | power20 | `~1` | lik_ratio | 0.146 | 0.97 | 0.9 | ok |
| Fixed:OptimalBlocks | 200 | power20 | `~1` | lik_ratio | 0.158 | 0.97 | 0.938 | ok |
| Fixed:OptimalBlocks | 50 | power50 | `~1` | lik_ratio | 0.362 | 0.972 | 0.9 | ok |
| Fixed:OptimalBlocks | 200 | power50 | `~1` | lik_ratio | 0.364 | 0.964 | 0.938 | ok |
| Fixed:OptimalBlocks | 50 | power80 | `~1` | lik_ratio | 0.592 | 0.968 | 0.9 | ok |
| Fixed:OptimalBlocks | 200 | power80 | `~1` | lik_ratio | 0.642 | 0.958 | 0.938 | ok |
| Fixed:OptimalBlocks | 50 | power20 | `~1` | rand | 0.148 |  | 0.95 | ok |
| Fixed:OptimalBlocks | 200 | power20 | `~1` | rand | 0.164 |  | 0.95 | ok |
| Fixed:OptimalBlocks | 50 | power50 | `~1` | rand | 0.346 |  | 0.95 | ok |
| Fixed:OptimalBlocks | 200 | power50 | `~1` | rand | 0.388 |  | 0.95 | ok |
| Fixed:OptimalBlocks | 50 | power80 | `~1` | rand | 0.57 |  | 0.95 | ok |
| Fixed:OptimalBlocks | 200 | power80 | `~1` | rand | 0.65 |  | 0.95 | ok |
| Fixed:OptimalBlocks | 50 | power20 | `~1` | score | 0.142 | 0.962 | 0.9 | ok |
| Fixed:OptimalBlocks | 200 | power20 | `~1` | score | 0.156 | 0.97 | 0.938 | ok |
| Fixed:OptimalBlocks | 50 | power50 | `~1` | score | 0.354 | 0.958 | 0.9 | ok |
| Fixed:OptimalBlocks | 200 | power50 | `~1` | score | 0.36 | 0.966 | 0.938 | ok |
| Fixed:OptimalBlocks | 50 | power80 | `~1` | score | 0.578 | 0.962 | 0.9 | ok |
| Fixed:OptimalBlocks | 200 | power80 | `~1` | score | 0.638 | 0.96 | 0.938 | ok |
| Fixed:OptimalBlocks | 50 | power20 | `~1` | wald | 0.124 | 0.974 | 0.9 | ok |
| Fixed:OptimalBlocks | 200 | power20 | `~1` | wald | 0.154 | 0.968 | 0.938 | ok |
| Fixed:OptimalBlocks | 50 | power50 | `~1` | wald | 0.312 | 0.962 | 0.9 | ok |
| Fixed:OptimalBlocks | 200 | power50 | `~1` | wald | 0.354 | 0.97 | 0.938 | ok |
| Fixed:OptimalBlocks | 50 | power80 | `~1` | wald | 0.52 | 0.956 | 0.9 | ok |
| Fixed:OptimalBlocks | 200 | power80 | `~1` | wald | 0.624 | 0.964 | 0.938 | ok |
| Fixed:OptimalBlocks@0.2 | 50 | power20 | `~.` | gradient | 0.204 | 0.93 | 0.9 | ok |
| Fixed:OptimalBlocks@0.2 | 200 | power20 | `~.` | gradient | 0.14 | 0.946 | 0.9 | ok |
| Fixed:OptimalBlocks@0.2 | 50 | power50 | `~.` | gradient | 0.4 | 0.91 | 0.9 | ok |
| Fixed:OptimalBlocks@0.2 | 200 | power50 | `~.` | gradient | 0.36 | 0.94 | 0.9 | ok |
| Fixed:OptimalBlocks@0.2 | 50 | power80 | `~.` | gradient | 0.6 | 0.909 | 0.9 | ok |
| Fixed:OptimalBlocks@0.2 | 200 | power80 | `~.` | gradient | 0.576 | 0.94 | 0.9 | ok |
| Fixed:OptimalBlocks@0.2 | 50 | power20 | `~.` | lik_ratio | 0.15 | 0.964 | 0.9 | ok |
| Fixed:OptimalBlocks@0.2 | 200 | power20 | `~.` | lik_ratio | 0.14 | 0.946 | 0.9 | ok |
| Fixed:OptimalBlocks@0.2 | 50 | power50 | `~.` | lik_ratio | 0.308 | 0.962 | 0.9 | ok |
| Fixed:OptimalBlocks@0.2 | 200 | power50 | `~.` | lik_ratio | 0.358 | 0.946 | 0.9 | ok |
| Fixed:OptimalBlocks@0.2 | 50 | power80 | `~.` | lik_ratio | 0.492 | 0.971 | 0.9 | ok |
| Fixed:OptimalBlocks@0.2 | 200 | power80 | `~.` | lik_ratio | 0.552 | 0.942 | 0.9 | ok |
| Fixed:OptimalBlocks@0.2 | 50 | power20 | `~.` | rand | 0.11 |  | 0.95 | ok |
| Fixed:OptimalBlocks@0.2 | 200 | power20 | `~.` | rand | 0.132 |  | 0.95 | ok |
| Fixed:OptimalBlocks@0.2 | 50 | power50 | `~.` | rand | 0.264 |  | 0.95 | ok |
| Fixed:OptimalBlocks@0.2 | 200 | power50 | `~.` | rand | 0.334 |  | 0.95 | ok |
| Fixed:OptimalBlocks@0.2 | 50 | power80 | `~.` | rand | 0.44 |  | 0.95 | ok |
| Fixed:OptimalBlocks@0.2 | 200 | power80 | `~.` | rand | 0.54 |  | 0.95 | ok |
| Fixed:OptimalBlocks@0.2 | 50 | power20 | `~.` | score | 0.112 | 0.976 | 0.9 | ok |
| Fixed:OptimalBlocks@0.2 | 200 | power20 | `~.` | score | 0.134 | 0.948 | 0.9 | ok |
| Fixed:OptimalBlocks@0.2 | 50 | power50 | `~.` | score | 0.258 | 0.976 | 0.9 | ok |
| Fixed:OptimalBlocks@0.2 | 200 | power50 | `~.` | score | 0.342 | 0.942 | 0.9 | ok |
| Fixed:OptimalBlocks@0.2 | 50 | power80 | `~.` | score | 0.422 | 0.977 | 0.9 | ok |
| Fixed:OptimalBlocks@0.2 | 200 | power80 | `~.` | score | 0.544 | 0.942 | 0.9 | ok |
| Fixed:OptimalBlocks@0.2 | 50 | power20 | `~.` | wald | 0.104 | 0.968 | 0.9 | ok |
| Fixed:OptimalBlocks@0.2 | 200 | power20 | `~.` | wald | 0.12 | 0.952 | 0.9 | ok |
| Fixed:OptimalBlocks@0.2 | 50 | power50 | `~.` | wald | 0.238 | 0.966 | 0.9 | ok |
| Fixed:OptimalBlocks@0.2 | 200 | power50 | `~.` | wald | 0.304 | 0.938 | 0.9 | ok |
| Fixed:OptimalBlocks@0.2 | 50 | power80 | `~.` | wald | 0.372 | 0.934 | 0.9 | ok |
| Fixed:OptimalBlocks@0.2 | 200 | power80 | `~.` | wald | 0.528 | 0.948 | 0.9 | ok |
| Fixed:OptimalBlocks@0.2 | 50 | power20 | `~1` | gradient | 0.138 | 0.944 | 0.9 | ok |
| Fixed:OptimalBlocks@0.2 | 200 | power20 | `~1` | gradient | 0.108 | 0.966 | 0.9 | ok |
| Fixed:OptimalBlocks@0.2 | 50 | power50 | `~1` | gradient | 0.316 | 0.928 | 0.9 | ok |
| Fixed:OptimalBlocks@0.2 | 200 | power50 | `~1` | gradient | 0.288 | 0.964 | 0.9 | ok |
| Fixed:OptimalBlocks@0.2 | 50 | power80 | `~1` | gradient | 0.514 | 0.951 | 0.9 | ok |
| Fixed:OptimalBlocks@0.2 | 200 | power80 | `~1` | gradient | 0.508 | 0.968 | 0.9 | ok |
| Fixed:OptimalBlocks@0.2 | 50 | power20 | `~1` | lik_ratio | 0.138 | 0.982 | 0.9 | ok |
| Fixed:OptimalBlocks@0.2 | 200 | power20 | `~1` | lik_ratio | 0.116 | 0.968 | 0.9 | ok |
| Fixed:OptimalBlocks@0.2 | 50 | power50 | `~1` | lik_ratio | 0.31 | 0.976 | 0.9 | ok |
| Fixed:OptimalBlocks@0.2 | 200 | power50 | `~1` | lik_ratio | 0.288 | 0.972 | 0.9 | ok |
| Fixed:OptimalBlocks@0.2 | 50 | power80 | `~1` | lik_ratio | 0.522 | 0.979 | 0.9 | ok |
| Fixed:OptimalBlocks@0.2 | 200 | power80 | `~1` | lik_ratio | 0.522 | 0.972 | 0.9 | ok |
| Fixed:OptimalBlocks@0.2 | 50 | power20 | `~1` | rand | 0.09 |  | 0.95 | ok |
| Fixed:OptimalBlocks@0.2 | 200 | power20 | `~1` | rand | 0.104 |  | 0.95 | ok |
| Fixed:OptimalBlocks@0.2 | 50 | power50 | `~1` | rand | 0.218 |  | 0.95 | ok |
| Fixed:OptimalBlocks@0.2 | 200 | power50 | `~1` | rand | 0.27 |  | 0.95 | ok |
| Fixed:OptimalBlocks@0.2 | 50 | power80 | `~1` | rand | 0.376 |  | 0.95 | ok |
| Fixed:OptimalBlocks@0.2 | 200 | power80 | `~1` | rand | 0.472 |  | 0.95 | ok |
| Fixed:OptimalBlocks@0.2 | 50 | power20 | `~1` | score | 0.112 | 0.998 | 0.9 | ok |
| Fixed:OptimalBlocks@0.2 | 200 | power20 | `~1` | score | 0.11 | 0.97 | 0.9 | ok |
| Fixed:OptimalBlocks@0.2 | 50 | power50 | `~1` | score | 0.26 | 0.998 | 0.9 | ok |
| Fixed:OptimalBlocks@0.2 | 200 | power50 | `~1` | score | 0.274 | 0.964 | 0.9 | ok |
| Fixed:OptimalBlocks@0.2 | 50 | power80 | `~1` | score | 0.46 | 0.998 | 0.9 | ok |
| Fixed:OptimalBlocks@0.2 | 200 | power80 | `~1` | score | 0.498 | 0.968 | 0.9 | ok |
| Fixed:OptimalBlocks@0.2 | 50 | power20 | `~1` | wald | 0.072 | 0.976 | 0.9 | ok |
| Fixed:OptimalBlocks@0.2 | 200 | power20 | `~1` | wald | 0.086 | 0.976 | 0.9 | ok |
| Fixed:OptimalBlocks@0.2 | 50 | power50 | `~1` | wald | 0.18 | 0.972 | 0.9 | ok |
| Fixed:OptimalBlocks@0.2 | 200 | power50 | `~1` | wald | 0.232 | 0.972 | 0.9 | ok |
| Fixed:OptimalBlocks@0.2 | 50 | power80 | `~1` | wald | 0.3 | 0.956 | 0.9 | ok |
| Fixed:OptimalBlocks@0.2 | 200 | power80 | `~1` | wald | 0.446 | 0.982 | 0.9 | ok |
| Fixed:Rerandomization | 50 | power20 | `~.` | gradient | 0.248 | 0.916 | 0.9 | ok |
| Fixed:Rerandomization | 200 | power20 | `~.` | gradient | 0.224 | 0.942 | 0.938 | ok |
| Fixed:Rerandomization | 50 | power50 | `~.` | gradient | 0.502 | 0.912 | 0.9 | ok |
| Fixed:Rerandomization | 200 | power50 | `~.` | gradient | 0.498 | 0.944 | 0.938 | ok |
| Fixed:Rerandomization | 50 | power80 | `~.` | gradient | 0.746 | 0.884 | 0.9 | ok |
| Fixed:Rerandomization | 200 | power80 | `~.` | gradient | 0.786 | 0.938 | 0.938 | ok |
| Fixed:Rerandomization | 50 | power20 | `~.` | lik_ratio | 0.158 | 0.952 | 0.9 | ok |
| Fixed:Rerandomization | 200 | power20 | `~.` | lik_ratio | 0.206 | 0.948 | 0.938 | ok |
| Fixed:Rerandomization | 50 | power50 | `~.` | lik_ratio | 0.4 | 0.94 | 0.9 | ok |
| Fixed:Rerandomization | 200 | power50 | `~.` | lik_ratio | 0.468 | 0.944 | 0.938 | ok |
| Fixed:Rerandomization | 50 | power80 | `~.` | lik_ratio | 0.646 | 0.948 | 0.9 | ok |
| Fixed:Rerandomization | 200 | power80 | `~.` | lik_ratio | 0.778 | 0.942 | 0.938 | ok |
| Fixed:Rerandomization | 50 | power20 | `~.` | rand | 0.158 |  | 0.95 | ok |
| Fixed:Rerandomization | 200 | power20 | `~.` | rand | 0.194 |  | 0.95 | ok |
| Fixed:Rerandomization | 50 | power50 | `~.` | rand | 0.404 |  | 0.95 | ok |
| Fixed:Rerandomization | 200 | power50 | `~.` | rand | 0.454 |  | 0.95 | ok |
| Fixed:Rerandomization | 50 | power80 | `~.` | rand | 0.642 |  | 0.95 | ok |
| Fixed:Rerandomization | 200 | power80 | `~.` | rand | 0.768 |  | 0.95 | ok |
| Fixed:Rerandomization | 50 | power20 | `~.` | score | 0.152 | 0.95 | 0.9 | ok |
| Fixed:Rerandomization | 200 | power20 | `~.` | score | 0.194 | 0.946 | 0.938 | ok |
| Fixed:Rerandomization | 50 | power50 | `~.` | score | 0.39 | 0.934 | 0.9 | ok |
| Fixed:Rerandomization | 200 | power50 | `~.` | score | 0.462 | 0.948 | 0.938 | ok |
| Fixed:Rerandomization | 50 | power80 | `~.` | score | 0.628 | 0.908 | 0.9 | ok |
| Fixed:Rerandomization | 200 | power80 | `~.` | score | 0.776 | 0.948 | 0.938 | ok |
| Fixed:Rerandomization | 50 | power20 | `~.` | wald | 0.136 | 0.964 | 0.9 | ok |
| Fixed:Rerandomization | 200 | power20 | `~.` | wald | 0.188 | 0.95 | 0.938 | ok |
| Fixed:Rerandomization | 50 | power50 | `~.` | wald | 0.35 | 0.964 | 0.9 | ok |
| Fixed:Rerandomization | 200 | power50 | `~.` | wald | 0.448 | 0.948 | 0.938 | ok |
| Fixed:Rerandomization | 50 | power80 | `~.` | wald | 0.556 | 0.95 | 0.9 | ok |
| Fixed:Rerandomization | 200 | power80 | `~.` | wald | 0.768 | 0.954 | 0.938 | ok |
| Fixed:Rerandomization | 50 | power20 | `~1` | gradient | 0.146 | 0.954 | 0.9 | ok |
| Fixed:Rerandomization | 200 | power20 | `~1` | gradient | 0.146 | 0.966 | 0.938 | ok |
| Fixed:Rerandomization | 50 | power50 | `~1` | gradient | 0.362 | 0.948 | 0.9 | ok |
| Fixed:Rerandomization | 200 | power50 | `~1` | gradient | 0.396 | 0.964 | 0.938 | ok |
| Fixed:Rerandomization | 50 | power80 | `~1` | gradient | 0.634 | 0.948 | 0.9 | ok |
| Fixed:Rerandomization | 200 | power80 | `~1` | gradient | 0.692 | 0.964 | 0.938 | ok |
| Fixed:Rerandomization | 50 | power20 | `~1` | lik_ratio | 0.118 | 0.974 | 0.9 | ok |
| Fixed:Rerandomization | 200 | power20 | `~1` | lik_ratio | 0.138 | 0.972 | 0.938 | ok |
| Fixed:Rerandomization | 50 | power50 | `~1` | lik_ratio | 0.332 | 0.976 | 0.9 | ok |
| Fixed:Rerandomization | 200 | power50 | `~1` | lik_ratio | 0.388 | 0.968 | 0.938 | ok |
| Fixed:Rerandomization | 50 | power80 | `~1` | lik_ratio | 0.584 | 0.974 | 0.9 | ok |
| Fixed:Rerandomization | 200 | power80 | `~1` | lik_ratio | 0.684 | 0.972 | 0.938 | ok |
| Fixed:Rerandomization | 50 | power20 | `~1` | rand | 0.136 |  | 0.95 | ok |
| Fixed:Rerandomization | 200 | power20 | `~1` | rand | 0.16 |  | 0.95 | ok |
| Fixed:Rerandomization | 50 | power50 | `~1` | rand | 0.322 |  | 0.95 | ok |
| Fixed:Rerandomization | 200 | power50 | `~1` | rand | 0.426 |  | 0.95 | ok |
| Fixed:Rerandomization | 50 | power80 | `~1` | rand | 0.592 |  | 0.95 | ok |
| Fixed:Rerandomization | 200 | power80 | `~1` | rand | 0.702 |  | 0.95 | ok |
| Fixed:Rerandomization | 50 | power20 | `~1` | score | 0.114 | 0.972 | 0.9 | ok |
| Fixed:Rerandomization | 200 | power20 | `~1` | score | 0.138 | 0.972 | 0.938 | ok |
| Fixed:Rerandomization | 50 | power50 | `~1` | score | 0.314 | 0.968 | 0.9 | ok |
| Fixed:Rerandomization | 200 | power50 | `~1` | score | 0.384 | 0.97 | 0.938 | ok |
| Fixed:Rerandomization | 50 | power80 | `~1` | score | 0.574 | 0.97 | 0.9 | ok |
| Fixed:Rerandomization | 200 | power80 | `~1` | score | 0.682 | 0.972 | 0.938 | ok |
| Fixed:Rerandomization | 50 | power20 | `~1` | wald | 0.1 | 0.968 | 0.9 | ok |
| Fixed:Rerandomization | 200 | power20 | `~1` | wald | 0.138 | 0.966 | 0.938 | ok |
| Fixed:Rerandomization | 50 | power50 | `~1` | wald | 0.282 | 0.966 | 0.9 | ok |
| Fixed:Rerandomization | 200 | power50 | `~1` | wald | 0.376 | 0.97 | 0.938 | ok |
| Fixed:Rerandomization | 50 | power80 | `~1` | wald | 0.52 | 0.96 | 0.9 | ok |
| Fixed:Rerandomization | 200 | power80 | `~1` | wald | 0.672 | 0.97 | 0.938 | ok |
| Fixed:Rerandomization@0.2 | 50 | power20 | `~.` | gradient | 0.188 | 0.93 | 0.9 | ok |
| Fixed:Rerandomization@0.2 | 200 | power20 | `~.` | gradient | 0.148 | 0.938 | 0.9 | ok |
| Fixed:Rerandomization@0.2 | 50 | power50 | `~.` | gradient | 0.384 | 0.916 | 0.9 | ok |
| Fixed:Rerandomization@0.2 | 200 | power50 | `~.` | gradient | 0.328 | 0.926 | 0.9 | ok |
| Fixed:Rerandomization@0.2 | 50 | power80 | `~.` | gradient | 0.596 | 0.903 | 0.9 | ok |
| Fixed:Rerandomization@0.2 | 200 | power80 | `~.` | gradient | 0.542 | 0.916 | 0.9 | ok |
| Fixed:Rerandomization@0.2 | 50 | power20 | `~.` | lik_ratio | 0.138 | 0.968 | 0.9 | ok |
| Fixed:Rerandomization@0.2 | 200 | power20 | `~.` | lik_ratio | 0.146 | 0.946 | 0.9 | ok |
| Fixed:Rerandomization@0.2 | 50 | power50 | `~.` | lik_ratio | 0.324 | 0.952 | 0.9 | ok |
| Fixed:Rerandomization@0.2 | 200 | power50 | `~.` | lik_ratio | 0.318 | 0.942 | 0.9 | ok |
| Fixed:Rerandomization@0.2 | 50 | power80 | `~.` | lik_ratio | 0.544 | 0.976 | 0.9 | ok |
| Fixed:Rerandomization@0.2 | 200 | power80 | `~.` | lik_ratio | 0.538 | 0.93 | 0.9 | ok |
| Fixed:Rerandomization@0.2 | 50 | power20 | `~.` | rand | 0.112 |  | 0.95 | ok |
| Fixed:Rerandomization@0.2 | 200 | power20 | `~.` | rand | 0.128 |  | 0.95 | ok |
| Fixed:Rerandomization@0.2 | 50 | power50 | `~.` | rand | 0.28 |  | 0.95 | ok |
| Fixed:Rerandomization@0.2 | 200 | power50 | `~.` | rand | 0.3 |  | 0.95 | ok |
| Fixed:Rerandomization@0.2 | 50 | power80 | `~.` | rand | 0.486 |  | 0.95 | ok |
| Fixed:Rerandomization@0.2 | 200 | power80 | `~.` | rand | 0.508 |  | 0.95 | ok |
| Fixed:Rerandomization@0.2 | 50 | power20 | `~.` | score | 0.118 | 0.972 | 0.9 | ok |
| Fixed:Rerandomization@0.2 | 200 | power20 | `~.` | score | 0.14 | 0.952 | 0.9 | ok |
| Fixed:Rerandomization@0.2 | 50 | power50 | `~.` | score | 0.27 | 0.964 | 0.9 | ok |
| Fixed:Rerandomization@0.2 | 200 | power50 | `~.` | score | 0.304 | 0.946 | 0.9 | ok |
| Fixed:Rerandomization@0.2 | 50 | power80 | `~.` | score | 0.476 | 0.978 | 0.9 | ok |
| Fixed:Rerandomization@0.2 | 200 | power80 | `~.` | score | 0.528 | 0.924 | 0.9 | ok |
| Fixed:Rerandomization@0.2 | 50 | power20 | `~.` | wald | 0.1 | 0.96 | 0.9 | ok |
| Fixed:Rerandomization@0.2 | 200 | power20 | `~.` | wald | 0.136 | 0.944 | 0.9 | ok |
| Fixed:Rerandomization@0.2 | 50 | power50 | `~.` | wald | 0.234 | 0.95 | 0.9 | ok |
| Fixed:Rerandomization@0.2 | 200 | power50 | `~.` | wald | 0.284 | 0.94 | 0.9 | ok |
| Fixed:Rerandomization@0.2 | 50 | power80 | `~.` | wald | 0.37 | 0.938 | 0.9 | ok |
| Fixed:Rerandomization@0.2 | 200 | power80 | `~.` | wald | 0.504 | 0.938 | 0.9 | ok |
| Fixed:Rerandomization@0.2 | 50 | power20 | `~1` | gradient | 0.122 | 0.966 | 0.9 | ok |
| Fixed:Rerandomization@0.2 | 200 | power20 | `~1` | gradient | 0.106 | 0.968 | 0.9 | ok |
| Fixed:Rerandomization@0.2 | 50 | power50 | `~1` | gradient | 0.3 | 0.966 | 0.9 | ok |
| Fixed:Rerandomization@0.2 | 200 | power50 | `~1` | gradient | 0.258 | 0.952 | 0.9 | ok |
| Fixed:Rerandomization@0.2 | 50 | power80 | `~1` | gradient | 0.51 | 0.947 | 0.9 | ok |
| Fixed:Rerandomization@0.2 | 200 | power80 | `~1` | gradient | 0.448 | 0.948 | 0.9 | ok |
| Fixed:Rerandomization@0.2 | 50 | power20 | `~1` | lik_ratio | 0.118 | 0.988 | 0.9 | ok |
| Fixed:Rerandomization@0.2 | 200 | power20 | `~1` | lik_ratio | 0.112 | 0.964 | 0.9 | ok |
| Fixed:Rerandomization@0.2 | 50 | power50 | `~1` | lik_ratio | 0.282 | 0.984 | 0.9 | ok |
| Fixed:Rerandomization@0.2 | 200 | power50 | `~1` | lik_ratio | 0.274 | 0.958 | 0.9 | ok |
| Fixed:Rerandomization@0.2 | 50 | power80 | `~1` | lik_ratio | 0.496 | 0.986 | 0.9 | ok |
| Fixed:Rerandomization@0.2 | 200 | power80 | `~1` | lik_ratio | 0.458 | 0.966 | 0.9 | ok |
| Fixed:Rerandomization@0.2 | 50 | power20 | `~1` | rand | 0.08 |  | 0.95 | ok |
| Fixed:Rerandomization@0.2 | 200 | power20 | `~1` | rand | 0.104 |  | 0.95 | ok |
| Fixed:Rerandomization@0.2 | 50 | power50 | `~1` | rand | 0.198 |  | 0.95 | ok |
| Fixed:Rerandomization@0.2 | 200 | power50 | `~1` | rand | 0.256 |  | 0.95 | ok |
| Fixed:Rerandomization@0.2 | 50 | power80 | `~1` | rand | 0.388 |  | 0.95 | ok |
| Fixed:Rerandomization@0.2 | 200 | power80 | `~1` | rand | 0.448 |  | 0.95 | ok |
| Fixed:Rerandomization@0.2 | 50 | power20 | `~1` | score | 0.088 | 0.998 | 0.9 | ok |
| Fixed:Rerandomization@0.2 | 200 | power20 | `~1` | score | 0.1 | 0.976 | 0.9 | ok |
| Fixed:Rerandomization@0.2 | 50 | power50 | `~1` | score | 0.258 | 1 | 0.9 | ok |
| Fixed:Rerandomization@0.2 | 200 | power50 | `~1` | score | 0.258 | 0.958 | 0.9 | ok |
| Fixed:Rerandomization@0.2 | 50 | power80 | `~1` | score | 0.446 | 0.996 | 0.9 | ok |
| Fixed:Rerandomization@0.2 | 200 | power80 | `~1` | score | 0.446 | 0.946 | 0.9 | ok |
| Fixed:Rerandomization@0.2 | 50 | power20 | `~1` | wald | 0.048 | 0.982 | 0.9 | ok |
| Fixed:Rerandomization@0.2 | 200 | power20 | `~1` | wald | 0.08 | 0.976 | 0.9 | ok |
| Fixed:Rerandomization@0.2 | 50 | power50 | `~1` | wald | 0.134 | 0.974 | 0.9 | ok |
| Fixed:Rerandomization@0.2 | 200 | power50 | `~1` | wald | 0.214 | 0.96 | 0.9 | ok |
| Fixed:Rerandomization@0.2 | 50 | power80 | `~1` | wald | 0.25 | 0.968 | 0.9 | ok |
| Fixed:Rerandomization@0.2 | 200 | power80 | `~1` | wald | 0.408 | 0.966 | 0.9 | ok |
| SeqOneByOne:Atkinson | 50 | power20 | `~.` | gradient | 0.242 | 0.902 | 0.9 | ok |
| SeqOneByOne:Atkinson | 200 | power20 | `~.` | gradient | 0.19 | 0.948 | 0.938 | ok |
| SeqOneByOne:Atkinson | 50 | power50 | `~.` | gradient | 0.52 | 0.9 | 0.9 | ok |
| SeqOneByOne:Atkinson | 200 | power50 | `~.` | gradient | 0.434 | 0.956 | 0.938 | ok |
| SeqOneByOne:Atkinson | 50 | power80 | `~.` | gradient | 0.764 | 0.88 | 0.9 | ok |
| SeqOneByOne:Atkinson | 200 | power80 | `~.` | gradient | 0.726 | 0.958 | 0.938 | ok |
| SeqOneByOne:Atkinson | 50 | power20 | `~.` | lik_ratio | 0.188 | 0.936 | 0.9 | ok |
| SeqOneByOne:Atkinson | 200 | power20 | `~.` | lik_ratio | 0.184 | 0.954 | 0.938 | ok |
| SeqOneByOne:Atkinson | 50 | power50 | `~.` | lik_ratio | 0.394 | 0.942 | 0.9 | ok |
| SeqOneByOne:Atkinson | 200 | power50 | `~.` | lik_ratio | 0.412 | 0.96 | 0.938 | ok |
| SeqOneByOne:Atkinson | 50 | power80 | `~.` | lik_ratio | 0.664 | 0.934 | 0.9 | ok |
| SeqOneByOne:Atkinson | 200 | power80 | `~.` | lik_ratio | 0.702 | 0.962 | 0.938 | ok |
| SeqOneByOne:Atkinson | 50 | power20 | `~.` | rand | 0.18 |  | 0.95 | ok |
| SeqOneByOne:Atkinson | 200 | power20 | `~.` | rand | 0.178 |  | 0.95 | ok |
| SeqOneByOne:Atkinson | 50 | power50 | `~.` | rand | 0.392 |  | 0.95 | ok |
| SeqOneByOne:Atkinson | 200 | power50 | `~.` | rand | 0.392 |  | 0.95 | ok |
| SeqOneByOne:Atkinson | 50 | power80 | `~.` | rand | 0.676 |  | 0.95 | ok |
| SeqOneByOne:Atkinson | 200 | power80 | `~.` | rand | 0.706 |  | 0.95 | ok |
| SeqOneByOne:Atkinson | 50 | power20 | `~.` | score | 0.172 | 0.95 | 0.9 | ok |
| SeqOneByOne:Atkinson | 200 | power20 | `~.` | score | 0.184 | 0.954 | 0.938 | ok |
| SeqOneByOne:Atkinson | 50 | power50 | `~.` | score | 0.386 | 0.93 | 0.9 | ok |
| SeqOneByOne:Atkinson | 200 | power50 | `~.` | score | 0.412 | 0.96 | 0.938 | ok |
| SeqOneByOne:Atkinson | 50 | power80 | `~.` | score | 0.636 | 0.9 | 0.9 | ok |
| SeqOneByOne:Atkinson | 200 | power80 | `~.` | score | 0.702 | 0.966 | 0.938 | ok |
| SeqOneByOne:Atkinson | 50 | power20 | `~.` | wald | 0.162 | 0.966 | 0.9 | ok |
| SeqOneByOne:Atkinson | 200 | power20 | `~.` | wald | 0.182 | 0.958 | 0.938 | ok |
| SeqOneByOne:Atkinson | 50 | power50 | `~.` | wald | 0.352 | 0.962 | 0.9 | ok |
| SeqOneByOne:Atkinson | 200 | power50 | `~.` | wald | 0.4 | 0.966 | 0.938 | ok |
| SeqOneByOne:Atkinson | 50 | power80 | `~.` | wald | 0.576 | 0.952 | 0.9 | ok |
| SeqOneByOne:Atkinson | 200 | power80 | `~.` | wald | 0.696 | 0.968 | 0.938 | ok |
| SeqOneByOne:Atkinson | 50 | power20 | `~1` | gradient | 0.16 | 0.966 | 0.9 | ok |
| SeqOneByOne:Atkinson | 200 | power20 | `~1` | gradient | 0.146 | 0.974 | 0.938 | ok |
| SeqOneByOne:Atkinson | 50 | power50 | `~1` | gradient | 0.386 | 0.96 | 0.9 | ok |
| SeqOneByOne:Atkinson | 200 | power50 | `~1` | gradient | 0.348 | 0.972 | 0.938 | ok |
| SeqOneByOne:Atkinson | 50 | power80 | `~1` | gradient | 0.648 | 0.952 | 0.9 | ok |
| SeqOneByOne:Atkinson | 200 | power80 | `~1` | gradient | 0.636 | 0.972 | 0.938 | ok |
| SeqOneByOne:Atkinson | 50 | power20 | `~1` | lik_ratio | 0.144 | 0.974 | 0.9 | ok |
| SeqOneByOne:Atkinson | 200 | power20 | `~1` | lik_ratio | 0.142 | 0.976 | 0.938 | ok |
| SeqOneByOne:Atkinson | 50 | power50 | `~1` | lik_ratio | 0.344 | 0.978 | 0.9 | ok |
| SeqOneByOne:Atkinson | 200 | power50 | `~1` | lik_ratio | 0.34 | 0.972 | 0.938 | ok |
| SeqOneByOne:Atkinson | 50 | power80 | `~1` | lik_ratio | 0.592 | 0.98 | 0.9 | ok |
| SeqOneByOne:Atkinson | 200 | power80 | `~1` | lik_ratio | 0.624 | 0.978 | 0.938 | ok |
| SeqOneByOne:Atkinson | 50 | power20 | `~1` | rand | 0.162 |  | 0.95 | ok |
| SeqOneByOne:Atkinson | 200 | power20 | `~1` | rand | 0.17 |  | 0.95 | ok |
| SeqOneByOne:Atkinson | 50 | power50 | `~1` | rand | 0.366 |  | 0.95 | ok |
| SeqOneByOne:Atkinson | 200 | power50 | `~1` | rand | 0.406 |  | 0.95 | ok |
| SeqOneByOne:Atkinson | 50 | power80 | `~1` | rand | 0.638 |  | 0.95 | ok |
| SeqOneByOne:Atkinson | 200 | power80 | `~1` | rand | 0.676 |  | 0.95 | ok |
| SeqOneByOne:Atkinson | 50 | power20 | `~1` | score | 0.134 | 0.976 | 0.9 | ok |
| SeqOneByOne:Atkinson | 200 | power20 | `~1` | score | 0.142 | 0.976 | 0.938 | ok |
| SeqOneByOne:Atkinson | 50 | power50 | `~1` | score | 0.326 | 0.976 | 0.9 | ok |
| SeqOneByOne:Atkinson | 200 | power50 | `~1` | score | 0.338 | 0.972 | 0.938 | ok |
| SeqOneByOne:Atkinson | 50 | power80 | `~1` | score | 0.578 | 0.968 | 0.9 | ok |
| SeqOneByOne:Atkinson | 200 | power80 | `~1` | score | 0.624 | 0.982 | 0.938 | ok |
| SeqOneByOne:Atkinson | 50 | power20 | `~1` | wald | 0.12 | 0.984 | 0.9 | ok |
| SeqOneByOne:Atkinson | 200 | power20 | `~1` | wald | 0.144 | 0.974 | 0.938 | ok |
| SeqOneByOne:Atkinson | 50 | power50 | `~1` | wald | 0.292 | 0.974 | 0.9 | ok |
| SeqOneByOne:Atkinson | 200 | power50 | `~1` | wald | 0.336 | 0.978 | 0.938 | ok |
| SeqOneByOne:Atkinson | 50 | power80 | `~1` | wald | 0.512 | 0.966 | 0.9 | ok |
| SeqOneByOne:Atkinson | 200 | power80 | `~1` | wald | 0.614 | 0.976 | 0.938 | ok |
| SeqOneByOne:Bernoulli | 50 | power20 | `~.` | gradient | 0.252 | 0.906 | 0.9 | ok |
| SeqOneByOne:Bernoulli | 200 | power20 | `~.` | gradient | 0.192 | 0.944 | 0.938 | ok |
| SeqOneByOne:Bernoulli | 50 | power50 | `~.` | gradient | 0.494 | 0.868 | 0.9 | ok |
| SeqOneByOne:Bernoulli | 200 | power50 | `~.` | gradient | 0.488 | 0.944 | 0.938 | ok |
| SeqOneByOne:Bernoulli | 50 | power80 | `~.` | gradient | 0.734 | 0.856 | 0.9 | ok |
| SeqOneByOne:Bernoulli | 200 | power80 | `~.` | gradient | 0.782 | 0.942 | 0.938 | ok |
| SeqOneByOne:Bernoulli | 50 | power20 | `~.` | lik_ratio | 0.168 | 0.942 | 0.9 | ok |
| SeqOneByOne:Bernoulli | 200 | power20 | `~.` | lik_ratio | 0.186 | 0.954 | 0.938 | ok |
| SeqOneByOne:Bernoulli | 50 | power50 | `~.` | lik_ratio | 0.392 | 0.922 | 0.9 | ok |
| SeqOneByOne:Bernoulli | 200 | power50 | `~.` | lik_ratio | 0.472 | 0.956 | 0.938 | ok |
| SeqOneByOne:Bernoulli | 50 | power80 | `~.` | lik_ratio | 0.614 | 0.92 | 0.9 | ok |
| SeqOneByOne:Bernoulli | 200 | power80 | `~.` | lik_ratio | 0.768 | 0.946 | 0.938 | ok |
| SeqOneByOne:Bernoulli | 50 | power20 | `~.` | rand | 0.176 |  | 0.95 | ok |
| SeqOneByOne:Bernoulli | 200 | power20 | `~.` | rand | 0.172 |  | 0.95 | ok |
| SeqOneByOne:Bernoulli | 50 | power50 | `~.` | rand | 0.404 |  | 0.95 | ok |
| SeqOneByOne:Bernoulli | 200 | power50 | `~.` | rand | 0.448 |  | 0.95 | ok |
| SeqOneByOne:Bernoulli | 50 | power80 | `~.` | rand | 0.642 |  | 0.95 | ok |
| SeqOneByOne:Bernoulli | 200 | power80 | `~.` | rand | 0.736 |  | 0.95 | ok |
| SeqOneByOne:Bernoulli | 50 | power20 | `~.` | score | 0.16 | 0.948 | 0.9 | ok |
| SeqOneByOne:Bernoulli | 200 | power20 | `~.` | score | 0.18 | 0.96 | 0.938 | ok |
| SeqOneByOne:Bernoulli | 50 | power50 | `~.` | score | 0.37 | 0.912 | 0.9 | ok |
| SeqOneByOne:Bernoulli | 200 | power50 | `~.` | score | 0.464 | 0.956 | 0.938 | ok |
| SeqOneByOne:Bernoulli | 50 | power80 | `~.` | score | 0.606 | 0.898 | 0.9 | ok |
| SeqOneByOne:Bernoulli | 200 | power80 | `~.` | score | 0.76 | 0.95 | 0.938 | ok |
| SeqOneByOne:Bernoulli | 50 | power20 | `~.` | wald | 0.138 | 0.958 | 0.9 | ok |
| SeqOneByOne:Bernoulli | 200 | power20 | `~.` | wald | 0.18 | 0.958 | 0.938 | ok |
| SeqOneByOne:Bernoulli | 50 | power50 | `~.` | wald | 0.346 | 0.938 | 0.9 | ok |
| SeqOneByOne:Bernoulli | 200 | power50 | `~.` | wald | 0.452 | 0.958 | 0.938 | ok |
| SeqOneByOne:Bernoulli | 50 | power80 | `~.` | wald | 0.544 | 0.942 | 0.9 | ok |
| SeqOneByOne:Bernoulli | 200 | power80 | `~.` | wald | 0.742 | 0.958 | 0.938 | ok |
| SeqOneByOne:Bernoulli | 50 | power20 | `~1` | gradient | 0.192 | 0.932 | 0.9 | ok |
| SeqOneByOne:Bernoulli | 200 | power20 | `~1` | gradient | 0.188 | 0.94 | 0.938 | ok |
| SeqOneByOne:Bernoulli | 50 | power50 | `~1` | gradient | 0.4 | 0.932 | 0.9 | ok |
| SeqOneByOne:Bernoulli | 200 | power50 | `~1` | gradient | 0.396 | 0.94 | 0.938 | ok |
| SeqOneByOne:Bernoulli | 50 | power80 | `~1` | gradient | 0.656 | 0.924 | 0.9 | ok |
| SeqOneByOne:Bernoulli | 200 | power80 | `~1` | gradient | 0.656 | 0.94 | 0.938 | ok |
| SeqOneByOne:Bernoulli | 50 | power20 | `~1` | lik_ratio | 0.166 | 0.95 | 0.9 | ok |
| SeqOneByOne:Bernoulli | 200 | power20 | `~1` | lik_ratio | 0.18 | 0.942 | 0.938 | ok |
| SeqOneByOne:Bernoulli | 50 | power50 | `~1` | lik_ratio | 0.344 | 0.964 | 0.9 | ok |
| SeqOneByOne:Bernoulli | 200 | power50 | `~1` | lik_ratio | 0.39 | 0.944 | 0.938 | ok |
| SeqOneByOne:Bernoulli | 50 | power80 | `~1` | lik_ratio | 0.594 | 0.964 | 0.9 | ok |
| SeqOneByOne:Bernoulli | 200 | power80 | `~1` | lik_ratio | 0.65 | 0.94 | 0.938 | ok |
| SeqOneByOne:Bernoulli | 50 | power20 | `~1` | rand | 0.166 |  | 0.95 | ok |
| SeqOneByOne:Bernoulli | 200 | power20 | `~1` | rand | 0.158 |  | 0.95 | ok |
| SeqOneByOne:Bernoulli | 50 | power50 | `~1` | rand | 0.336 |  | 0.95 | ok |
| SeqOneByOne:Bernoulli | 200 | power50 | `~1` | rand | 0.382 |  | 0.95 | ok |
| SeqOneByOne:Bernoulli | 50 | power80 | `~1` | rand | 0.592 |  | 0.95 | ok |
| SeqOneByOne:Bernoulli | 200 | power80 | `~1` | rand | 0.628 |  | 0.95 | ok |
| SeqOneByOne:Bernoulli | 50 | power20 | `~1` | score | 0.156 | 0.948 | 0.9 | ok |
| SeqOneByOne:Bernoulli | 200 | power20 | `~1` | score | 0.178 | 0.942 | 0.938 | ok |
| SeqOneByOne:Bernoulli | 50 | power50 | `~1` | score | 0.33 | 0.96 | 0.9 | ok |
| SeqOneByOne:Bernoulli | 200 | power50 | `~1` | score | 0.386 | 0.942 | 0.938 | ok |
| SeqOneByOne:Bernoulli | 50 | power80 | `~1` | score | 0.572 | 0.944 | 0.9 | ok |
| SeqOneByOne:Bernoulli | 200 | power80 | `~1` | score | 0.646 | 0.946 | 0.938 | ok |
| SeqOneByOne:Bernoulli | 50 | power20 | `~1` | wald | 0.14 | 0.958 | 0.9 | ok |
| SeqOneByOne:Bernoulli | 200 | power20 | `~1` | wald | 0.172 | 0.946 | 0.938 | ok |
| SeqOneByOne:Bernoulli | 50 | power50 | `~1` | wald | 0.294 | 0.954 | 0.9 | ok |
| SeqOneByOne:Bernoulli | 200 | power50 | `~1` | wald | 0.38 | 0.942 | 0.938 | ok |
| SeqOneByOne:Bernoulli | 50 | power80 | `~1` | wald | 0.526 | 0.952 | 0.9 | ok |
| SeqOneByOne:Bernoulli | 200 | power80 | `~1` | wald | 0.64 | 0.944 | 0.938 | ok |
| SeqOneByOne:Bernoulli@0.2 | 50 | power20 | `~.` | gradient | 0.182 | 0.891 | 0.9 | ok |
| SeqOneByOne:Bernoulli@0.2 | 200 | power20 | `~.` | gradient | 0.16 | 0.946 | 0.9 | ok |
| SeqOneByOne:Bernoulli@0.2 | 50 | power50 | `~.` | gradient | 0.368 | 0.898 | 0.9 | ok |
| SeqOneByOne:Bernoulli@0.2 | 200 | power50 | `~.` | gradient | 0.368 | 0.952 | 0.9 | ok |
| SeqOneByOne:Bernoulli@0.2 | 50 | power80 | `~.` | gradient | 0.572 | 0.911 | 0.9 | ok |
| SeqOneByOne:Bernoulli@0.2 | 200 | power80 | `~.` | gradient | 0.638 | 0.948 | 0.9 | ok |
| SeqOneByOne:Bernoulli@0.2 | 50 | power20 | `~.` | lik_ratio | 0.138 | 0.94 | 0.9 | ok |
| SeqOneByOne:Bernoulli@0.2 | 200 | power20 | `~.` | lik_ratio | 0.148 | 0.95 | 0.9 | ok |
| SeqOneByOne:Bernoulli@0.2 | 50 | power50 | `~.` | lik_ratio | 0.292 | 0.953 | 0.9 | ok |
| SeqOneByOne:Bernoulli@0.2 | 200 | power50 | `~.` | lik_ratio | 0.354 | 0.954 | 0.9 | ok |
| SeqOneByOne:Bernoulli@0.2 | 50 | power80 | `~.` | lik_ratio | 0.492 | 0.949 | 0.9 | ok |
| SeqOneByOne:Bernoulli@0.2 | 200 | power80 | `~.` | lik_ratio | 0.62 | 0.956 | 0.9 | ok |
| SeqOneByOne:Bernoulli@0.2 | 50 | power20 | `~.` | rand | 0.126 |  | 0.95 | ok |
| SeqOneByOne:Bernoulli@0.2 | 200 | power20 | `~.` | rand | 0.138 |  | 0.95 | ok |
| SeqOneByOne:Bernoulli@0.2 | 50 | power50 | `~.` | rand | 0.26 |  | 0.95 | ok |
| SeqOneByOne:Bernoulli@0.2 | 200 | power50 | `~.` | rand | 0.308 |  | 0.95 | ok |
| SeqOneByOne:Bernoulli@0.2 | 50 | power80 | `~.` | rand | 0.4 |  | 0.95 | ok |
| SeqOneByOne:Bernoulli@0.2 | 200 | power80 | `~.` | rand | 0.582 |  | 0.95 | ok |
| SeqOneByOne:Bernoulli@0.2 | 50 | power20 | `~.` | score | 0.116 | 0.95 | 0.9 | ok |
| SeqOneByOne:Bernoulli@0.2 | 200 | power20 | `~.` | score | 0.14 | 0.952 | 0.9 | ok |
| SeqOneByOne:Bernoulli@0.2 | 50 | power50 | `~.` | score | 0.242 | 0.957 | 0.9 | ok |
| SeqOneByOne:Bernoulli@0.2 | 200 | power50 | `~.` | score | 0.332 | 0.956 | 0.9 | ok |
| SeqOneByOne:Bernoulli@0.2 | 50 | power80 | `~.` | score | 0.414 | 0.962 | 0.9 | ok |
| SeqOneByOne:Bernoulli@0.2 | 200 | power80 | `~.` | score | 0.612 | 0.954 | 0.9 | ok |
| SeqOneByOne:Bernoulli@0.2 | 50 | power20 | `~.` | wald | 0.124 | 0.916 | 0.9 | ok |
| SeqOneByOne:Bernoulli@0.2 | 200 | power20 | `~.` | wald | 0.138 | 0.956 | 0.9 | ok |
| SeqOneByOne:Bernoulli@0.2 | 50 | power50 | `~.` | wald | 0.234 | 0.928 | 0.9 | ok |
| SeqOneByOne:Bernoulli@0.2 | 200 | power50 | `~.` | wald | 0.312 | 0.956 | 0.9 | ok |
| SeqOneByOne:Bernoulli@0.2 | 50 | power80 | `~.` | wald | 0.354 | 0.89 | 0.9 | ok |
| SeqOneByOne:Bernoulli@0.2 | 200 | power80 | `~.` | wald | 0.564 | 0.958 | 0.9 | ok |
| SeqOneByOne:Bernoulli@0.2 | 50 | power20 | `~1` | gradient | 0.146 | 0.944 | 0.9 | ok |
| SeqOneByOne:Bernoulli@0.2 | 200 | power20 | `~1` | gradient | 0.14 | 0.954 | 0.9 | ok |
| SeqOneByOne:Bernoulli@0.2 | 50 | power50 | `~1` | gradient | 0.324 | 0.924 | 0.9 | ok |
| SeqOneByOne:Bernoulli@0.2 | 200 | power50 | `~1` | gradient | 0.304 | 0.946 | 0.9 | ok |
| SeqOneByOne:Bernoulli@0.2 | 50 | power80 | `~1` | gradient | 0.49 | 0.945 | 0.9 | ok |
| SeqOneByOne:Bernoulli@0.2 | 200 | power80 | `~1` | gradient | 0.512 | 0.944 | 0.9 | ok |
| SeqOneByOne:Bernoulli@0.2 | 50 | power20 | `~1` | lik_ratio | 0.154 | 0.976 | 0.9 | ok |
| SeqOneByOne:Bernoulli@0.2 | 200 | power20 | `~1` | lik_ratio | 0.148 | 0.956 | 0.9 | ok |
| SeqOneByOne:Bernoulli@0.2 | 50 | power50 | `~1` | lik_ratio | 0.328 | 0.969 | 0.9 | ok |
| SeqOneByOne:Bernoulli@0.2 | 200 | power50 | `~1` | lik_ratio | 0.306 | 0.96 | 0.9 | ok |
| SeqOneByOne:Bernoulli@0.2 | 50 | power80 | `~1` | lik_ratio | 0.492 | 0.97 | 0.9 | ok |
| SeqOneByOne:Bernoulli@0.2 | 200 | power80 | `~1` | lik_ratio | 0.52 | 0.956 | 0.9 | ok |
| SeqOneByOne:Bernoulli@0.2 | 50 | power20 | `~1` | rand | 0.116 |  | 0.95 | ok |
| SeqOneByOne:Bernoulli@0.2 | 200 | power20 | `~1` | rand | 0.12 |  | 0.95 | ok |
| SeqOneByOne:Bernoulli@0.2 | 50 | power50 | `~1` | rand | 0.232 |  | 0.95 | ok |
| SeqOneByOne:Bernoulli@0.2 | 200 | power50 | `~1` | rand | 0.274 |  | 0.95 | ok |
| SeqOneByOne:Bernoulli@0.2 | 50 | power80 | `~1` | rand | 0.376 |  | 0.95 | ok |
| SeqOneByOne:Bernoulli@0.2 | 200 | power80 | `~1` | rand | 0.466 |  | 0.95 | ok |
| SeqOneByOne:Bernoulli@0.2 | 50 | power20 | `~1` | score | 0.12 | 0.984 | 0.9 | ok |
| SeqOneByOne:Bernoulli@0.2 | 200 | power20 | `~1` | score | 0.138 | 0.958 | 0.9 | ok |
| SeqOneByOne:Bernoulli@0.2 | 50 | power50 | `~1` | score | 0.284 | 0.988 | 0.9 | ok |
| SeqOneByOne:Bernoulli@0.2 | 200 | power50 | `~1` | score | 0.294 | 0.956 | 0.9 | ok |
| SeqOneByOne:Bernoulli@0.2 | 50 | power80 | `~1` | score | 0.45 | 0.989 | 0.9 | ok |
| SeqOneByOne:Bernoulli@0.2 | 200 | power80 | `~1` | score | 0.502 | 0.95 | 0.9 | ok |
| SeqOneByOne:Bernoulli@0.2 | 50 | power20 | `~1` | wald | 0.08 | 0.944 | 0.9 | ok |
| SeqOneByOne:Bernoulli@0.2 | 200 | power20 | `~1` | wald | 0.118 | 0.962 | 0.9 | ok |
| SeqOneByOne:Bernoulli@0.2 | 50 | power50 | `~1` | wald | 0.172 | 0.94 | 0.9 | ok |
| SeqOneByOne:Bernoulli@0.2 | 200 | power50 | `~1` | wald | 0.258 | 0.952 | 0.9 | ok |
| SeqOneByOne:Bernoulli@0.2 | 50 | power80 | `~1` | wald | 0.286 | 0.914 | 0.9 | ok |
| SeqOneByOne:Bernoulli@0.2 | 200 | power80 | `~1` | wald | 0.448 | 0.962 | 0.9 | ok |
| SeqOneByOne:Efron | 50 | power20 | `~.` | gradient | 0.242 | 0.902 | 0.9 | ok |
| SeqOneByOne:Efron | 200 | power20 | `~.` | gradient | 0.194 | 0.946 | 0.938 | ok |
| SeqOneByOne:Efron | 50 | power50 | `~.` | gradient | 0.496 | 0.888 | 0.9 | ok |
| SeqOneByOne:Efron | 200 | power50 | `~.` | gradient | 0.488 | 0.95 | 0.938 | ok |
| SeqOneByOne:Efron | 50 | power80 | `~.` | gradient | 0.726 | 0.892 | 0.9 | ok |
| SeqOneByOne:Efron | 200 | power80 | `~.` | gradient | 0.756 | 0.948 | 0.938 | ok |
| SeqOneByOne:Efron | 50 | power20 | `~.` | lik_ratio | 0.182 | 0.928 | 0.9 | ok |
| SeqOneByOne:Efron | 200 | power20 | `~.` | lik_ratio | 0.168 | 0.95 | 0.938 | ok |
| SeqOneByOne:Efron | 50 | power50 | `~.` | lik_ratio | 0.408 | 0.918 | 0.9 | ok |
| SeqOneByOne:Efron | 200 | power50 | `~.` | lik_ratio | 0.468 | 0.954 | 0.938 | ok |
| SeqOneByOne:Efron | 50 | power80 | `~.` | lik_ratio | 0.632 | 0.92 | 0.9 | ok |
| SeqOneByOne:Efron | 200 | power80 | `~.` | lik_ratio | 0.74 | 0.95 | 0.938 | ok |
| SeqOneByOne:Efron | 50 | power20 | `~.` | rand | 0.19 |  | 0.95 | ok |
| SeqOneByOne:Efron | 200 | power20 | `~.` | rand | 0.176 |  | 0.95 | ok |
| SeqOneByOne:Efron | 50 | power50 | `~.` | rand | 0.4 |  | 0.95 | ok |
| SeqOneByOne:Efron | 200 | power50 | `~.` | rand | 0.454 |  | 0.95 | ok |
| SeqOneByOne:Efron | 50 | power80 | `~.` | rand | 0.64 |  | 0.95 | ok |
| SeqOneByOne:Efron | 200 | power80 | `~.` | rand | 0.73 |  | 0.95 | ok |
| SeqOneByOne:Efron | 50 | power20 | `~.` | score | 0.164 | 0.942 | 0.9 | ok |
| SeqOneByOne:Efron | 200 | power20 | `~.` | score | 0.166 | 0.95 | 0.938 | ok |
| SeqOneByOne:Efron | 50 | power50 | `~.` | score | 0.388 | 0.918 | 0.9 | ok |
| SeqOneByOne:Efron | 200 | power50 | `~.` | score | 0.464 | 0.958 | 0.938 | ok |
| SeqOneByOne:Efron | 50 | power80 | `~.` | score | 0.614 | 0.908 | 0.9 | ok |
| SeqOneByOne:Efron | 200 | power80 | `~.` | score | 0.732 | 0.95 | 0.938 | ok |
| SeqOneByOne:Efron | 50 | power20 | `~.` | wald | 0.142 | 0.952 | 0.9 | ok |
| SeqOneByOne:Efron | 200 | power20 | `~.` | wald | 0.16 | 0.952 | 0.938 | ok |
| SeqOneByOne:Efron | 50 | power50 | `~.` | wald | 0.338 | 0.938 | 0.9 | ok |
| SeqOneByOne:Efron | 200 | power50 | `~.` | wald | 0.454 | 0.956 | 0.938 | ok |
| SeqOneByOne:Efron | 50 | power80 | `~.` | wald | 0.552 | 0.94 | 0.9 | ok |
| SeqOneByOne:Efron | 200 | power80 | `~.` | wald | 0.724 | 0.958 | 0.938 | ok |
| SeqOneByOne:Efron | 50 | power20 | `~1` | gradient | 0.168 | 0.952 | 0.9 | ok |
| SeqOneByOne:Efron | 200 | power20 | `~1` | gradient | 0.168 | 0.948 | 0.938 | ok |
| SeqOneByOne:Efron | 50 | power50 | `~1` | gradient | 0.368 | 0.942 | 0.9 | ok |
| SeqOneByOne:Efron | 200 | power50 | `~1` | gradient | 0.394 | 0.95 | 0.938 | ok |
| SeqOneByOne:Efron | 50 | power80 | `~1` | gradient | 0.652 | 0.94 | 0.9 | ok |
| SeqOneByOne:Efron | 200 | power80 | `~1` | gradient | 0.668 | 0.944 | 0.938 | ok |
| SeqOneByOne:Efron | 50 | power20 | `~1` | lik_ratio | 0.14 | 0.958 | 0.9 | ok |
| SeqOneByOne:Efron | 200 | power20 | `~1` | lik_ratio | 0.168 | 0.946 | 0.938 | ok |
| SeqOneByOne:Efron | 50 | power50 | `~1` | lik_ratio | 0.34 | 0.976 | 0.9 | ok |
| SeqOneByOne:Efron | 200 | power50 | `~1` | lik_ratio | 0.384 | 0.952 | 0.938 | ok |
| SeqOneByOne:Efron | 50 | power80 | `~1` | lik_ratio | 0.604 | 0.978 | 0.9 | ok |
| SeqOneByOne:Efron | 200 | power80 | `~1` | lik_ratio | 0.658 | 0.954 | 0.938 | ok |
| SeqOneByOne:Efron | 50 | power20 | `~1` | rand | 0.14 |  | 0.95 | ok |
| SeqOneByOne:Efron | 200 | power20 | `~1` | rand | 0.152 |  | 0.95 | ok |
| SeqOneByOne:Efron | 50 | power50 | `~1` | rand | 0.336 |  | 0.95 | ok |
| SeqOneByOne:Efron | 200 | power50 | `~1` | rand | 0.37 |  | 0.95 | ok |
| SeqOneByOne:Efron | 50 | power80 | `~1` | rand | 0.566 |  | 0.95 | ok |
| SeqOneByOne:Efron | 200 | power80 | `~1` | rand | 0.65 |  | 0.95 | ok |
| SeqOneByOne:Efron | 50 | power20 | `~1` | score | 0.136 | 0.958 | 0.9 | ok |
| SeqOneByOne:Efron | 200 | power20 | `~1` | score | 0.166 | 0.952 | 0.938 | ok |
| SeqOneByOne:Efron | 50 | power50 | `~1` | score | 0.334 | 0.964 | 0.9 | ok |
| SeqOneByOne:Efron | 200 | power50 | `~1` | score | 0.382 | 0.954 | 0.938 | ok |
| SeqOneByOne:Efron | 50 | power80 | `~1` | score | 0.594 | 0.966 | 0.9 | ok |
| SeqOneByOne:Efron | 200 | power80 | `~1` | score | 0.658 | 0.95 | 0.938 | ok |
| SeqOneByOne:Efron | 50 | power20 | `~1` | wald | 0.124 | 0.964 | 0.9 | ok |
| SeqOneByOne:Efron | 200 | power20 | `~1` | wald | 0.164 | 0.956 | 0.938 | ok |
| SeqOneByOne:Efron | 50 | power50 | `~1` | wald | 0.306 | 0.962 | 0.9 | ok |
| SeqOneByOne:Efron | 200 | power50 | `~1` | wald | 0.376 | 0.954 | 0.938 | ok |
| SeqOneByOne:Efron | 50 | power80 | `~1` | wald | 0.528 | 0.962 | 0.9 | ok |
| SeqOneByOne:Efron | 200 | power80 | `~1` | wald | 0.658 | 0.952 | 0.938 | ok |
| SeqOneByOne:iBCRD | 50 | power20 | `~.` | gradient | 0.276 | 0.924 | 0.9 | ok |
| SeqOneByOne:iBCRD | 200 | power20 | `~.` | gradient | 0.176 | 0.948 | 0.938 | ok |
| SeqOneByOne:iBCRD | 50 | power50 | `~.` | gradient | 0.506 | 0.898 | 0.9 | ok |
| SeqOneByOne:iBCRD | 200 | power50 | `~.` | gradient | 0.472 | 0.946 | 0.938 | ok |
| SeqOneByOne:iBCRD | 50 | power80 | `~.` | gradient | 0.736 | 0.88 | 0.9 | ok |
| SeqOneByOne:iBCRD | 200 | power80 | `~.` | gradient | 0.758 | 0.936 | 0.938 | ok |
| SeqOneByOne:iBCRD | 50 | power20 | `~.` | lik_ratio | 0.204 | 0.948 | 0.9 | ok |
| SeqOneByOne:iBCRD | 200 | power20 | `~.` | lik_ratio | 0.162 | 0.948 | 0.938 | ok |
| SeqOneByOne:iBCRD | 50 | power50 | `~.` | lik_ratio | 0.42 | 0.932 | 0.9 | ok |
| SeqOneByOne:iBCRD | 200 | power50 | `~.` | lik_ratio | 0.444 | 0.95 | 0.938 | ok |
| SeqOneByOne:iBCRD | 50 | power80 | `~.` | lik_ratio | 0.624 | 0.94 | 0.9 | ok |
| SeqOneByOne:iBCRD | 200 | power80 | `~.` | lik_ratio | 0.744 | 0.94 | 0.938 | ok |
| SeqOneByOne:iBCRD | 50 | power20 | `~.` | rand | 0.202 |  | 0.95 | ok |
| SeqOneByOne:iBCRD | 200 | power20 | `~.` | rand | 0.168 |  | 0.95 | ok |
| SeqOneByOne:iBCRD | 50 | power50 | `~.` | rand | 0.426 |  | 0.95 | ok |
| SeqOneByOne:iBCRD | 200 | power50 | `~.` | rand | 0.424 |  | 0.95 | ok |
| SeqOneByOne:iBCRD | 50 | power80 | `~.` | rand | 0.654 |  | 0.95 | ok |
| SeqOneByOne:iBCRD | 200 | power80 | `~.` | rand | 0.75 |  | 0.95 | ok |
| SeqOneByOne:iBCRD | 50 | power20 | `~.` | score | 0.186 | 0.952 | 0.9 | ok |
| SeqOneByOne:iBCRD | 200 | power20 | `~.` | score | 0.16 | 0.95 | 0.938 | ok |
| SeqOneByOne:iBCRD | 50 | power50 | `~.` | score | 0.404 | 0.918 | 0.9 | ok |
| SeqOneByOne:iBCRD | 200 | power50 | `~.` | score | 0.442 | 0.95 | 0.938 | ok |
| SeqOneByOne:iBCRD | 50 | power80 | `~.` | score | 0.61 | 0.898 | 0.9 | ok |
| SeqOneByOne:iBCRD | 200 | power80 | `~.` | score | 0.738 | 0.942 | 0.938 | ok |
| SeqOneByOne:iBCRD | 50 | power20 | `~.` | wald | 0.164 | 0.962 | 0.9 | ok |
| SeqOneByOne:iBCRD | 200 | power20 | `~.` | wald | 0.162 | 0.95 | 0.938 | ok |
| SeqOneByOne:iBCRD | 50 | power50 | `~.` | wald | 0.356 | 0.954 | 0.9 | ok |
| SeqOneByOne:iBCRD | 200 | power50 | `~.` | wald | 0.438 | 0.948 | 0.938 | ok |
| SeqOneByOne:iBCRD | 50 | power80 | `~.` | wald | 0.56 | 0.946 | 0.9 | ok |
| SeqOneByOne:iBCRD | 200 | power80 | `~.` | wald | 0.73 | 0.946 | 0.938 | ok |
| SeqOneByOne:iBCRD | 50 | power20 | `~1` | gradient | 0.188 | 0.95 | 0.9 | ok |
| SeqOneByOne:iBCRD | 200 | power20 | `~1` | gradient | 0.158 | 0.944 | 0.938 | ok |
| SeqOneByOne:iBCRD | 50 | power50 | `~1` | gradient | 0.4 | 0.954 | 0.9 | ok |
| SeqOneByOne:iBCRD | 200 | power50 | `~1` | gradient | 0.388 | 0.946 | 0.938 | ok |
| SeqOneByOne:iBCRD | 50 | power80 | `~1` | gradient | 0.662 | 0.938 | 0.9 | ok |
| SeqOneByOne:iBCRD | 200 | power80 | `~1` | gradient | 0.658 | 0.936 | 0.938 | ok |
| SeqOneByOne:iBCRD | 50 | power20 | `~1` | lik_ratio | 0.15 | 0.96 | 0.9 | ok |
| SeqOneByOne:iBCRD | 200 | power20 | `~1` | lik_ratio | 0.154 | 0.946 | 0.938 | ok |
| SeqOneByOne:iBCRD | 50 | power50 | `~1` | lik_ratio | 0.368 | 0.968 | 0.9 | ok |
| SeqOneByOne:iBCRD | 200 | power50 | `~1` | lik_ratio | 0.37 | 0.95 | 0.938 | ok |
| SeqOneByOne:iBCRD | 50 | power80 | `~1` | lik_ratio | 0.62 | 0.978 | 0.9 | ok |
| SeqOneByOne:iBCRD | 200 | power80 | `~1` | lik_ratio | 0.648 | 0.938 | 0.938 | ok |
| SeqOneByOne:iBCRD | 50 | power20 | `~1` | rand | 0.132 |  | 0.95 | ok |
| SeqOneByOne:iBCRD | 200 | power20 | `~1` | rand | 0.132 |  | 0.95 | ok |
| SeqOneByOne:iBCRD | 50 | power50 | `~1` | rand | 0.336 |  | 0.95 | ok |
| SeqOneByOne:iBCRD | 200 | power50 | `~1` | rand | 0.332 |  | 0.95 | ok |
| SeqOneByOne:iBCRD | 50 | power80 | `~1` | rand | 0.578 |  | 0.95 | ok |
| SeqOneByOne:iBCRD | 200 | power80 | `~1` | rand | 0.614 |  | 0.95 | ok |
| SeqOneByOne:iBCRD | 50 | power20 | `~1` | score | 0.144 | 0.956 | 0.9 | ok |
| SeqOneByOne:iBCRD | 200 | power20 | `~1` | score | 0.152 | 0.948 | 0.938 | ok |
| SeqOneByOne:iBCRD | 50 | power50 | `~1` | score | 0.362 | 0.952 | 0.9 | ok |
| SeqOneByOne:iBCRD | 200 | power50 | `~1` | score | 0.364 | 0.95 | 0.938 | ok |
| SeqOneByOne:iBCRD | 50 | power80 | `~1` | score | 0.61 | 0.968 | 0.9 | ok |
| SeqOneByOne:iBCRD | 200 | power80 | `~1` | score | 0.648 | 0.942 | 0.938 | ok |
| SeqOneByOne:iBCRD | 50 | power20 | `~1` | wald | 0.136 | 0.97 | 0.9 | ok |
| SeqOneByOne:iBCRD | 200 | power20 | `~1` | wald | 0.152 | 0.954 | 0.938 | ok |
| SeqOneByOne:iBCRD | 50 | power50 | `~1` | wald | 0.328 | 0.974 | 0.9 | ok |
| SeqOneByOne:iBCRD | 200 | power50 | `~1` | wald | 0.358 | 0.952 | 0.938 | ok |
| SeqOneByOne:iBCRD | 50 | power80 | `~1` | wald | 0.548 | 0.968 | 0.9 | ok |
| SeqOneByOne:iBCRD | 200 | power80 | `~1` | wald | 0.64 | 0.944 | 0.938 | ok |
| SeqOneByOne:iBCRD@0.2 | 50 | power20 | `~.` | gradient | 0.184 | 0.892 | 0.9 | ok |
| SeqOneByOne:iBCRD@0.2 | 200 | power20 | `~.` | gradient | 0.178 | 0.936 | 0.9 | ok |
| SeqOneByOne:iBCRD@0.2 | 50 | power50 | `~.` | gradient | 0.336 | 0.885 | 0.9 | ok |
| SeqOneByOne:iBCRD@0.2 | 200 | power50 | `~.` | gradient | 0.386 | 0.94 | 0.9 | ok |
| SeqOneByOne:iBCRD@0.2 | 50 | power80 | `~.` | gradient | 0.538 | 0.896 | 0.9 | ok |
| SeqOneByOne:iBCRD@0.2 | 200 | power80 | `~.` | gradient | 0.616 | 0.948 | 0.9 | ok |
| SeqOneByOne:iBCRD@0.2 | 50 | power20 | `~.` | lik_ratio | 0.148 | 0.932 | 0.9 | ok |
| SeqOneByOne:iBCRD@0.2 | 200 | power20 | `~.` | lik_ratio | 0.18 | 0.948 | 0.9 | ok |
| SeqOneByOne:iBCRD@0.2 | 50 | power50 | `~.` | lik_ratio | 0.288 | 0.939 | 0.9 | ok |
| SeqOneByOne:iBCRD@0.2 | 200 | power50 | `~.` | lik_ratio | 0.386 | 0.94 | 0.9 | ok |
| SeqOneByOne:iBCRD@0.2 | 50 | power80 | `~.` | lik_ratio | 0.45 | 0.954 | 0.9 | ok |
| SeqOneByOne:iBCRD@0.2 | 200 | power80 | `~.` | lik_ratio | 0.604 | 0.954 | 0.9 | ok |
| SeqOneByOne:iBCRD@0.2 | 50 | power20 | `~.` | rand | 0.118 |  | 0.95 | ok |
| SeqOneByOne:iBCRD@0.2 | 200 | power20 | `~.` | rand | 0.152 |  | 0.95 | ok |
| SeqOneByOne:iBCRD@0.2 | 50 | power50 | `~.` | rand | 0.242 |  | 0.95 | ok |
| SeqOneByOne:iBCRD@0.2 | 200 | power50 | `~.` | rand | 0.35 |  | 0.95 | ok |
| SeqOneByOne:iBCRD@0.2 | 50 | power80 | `~.` | rand | 0.398 |  | 0.95 | ok |
| SeqOneByOne:iBCRD@0.2 | 200 | power80 | `~.` | rand | 0.58 |  | 0.95 | ok |
| SeqOneByOne:iBCRD@0.2 | 50 | power20 | `~.` | score | 0.13 | 0.952 | 0.9 | ok |
| SeqOneByOne:iBCRD@0.2 | 200 | power20 | `~.` | score | 0.16 | 0.948 | 0.9 | ok |
| SeqOneByOne:iBCRD@0.2 | 50 | power50 | `~.` | score | 0.238 | 0.947 | 0.9 | ok |
| SeqOneByOne:iBCRD@0.2 | 200 | power50 | `~.` | score | 0.37 | 0.948 | 0.9 | ok |
| SeqOneByOne:iBCRD@0.2 | 50 | power80 | `~.` | score | 0.396 | 0.967 | 0.9 | ok |
| SeqOneByOne:iBCRD@0.2 | 200 | power80 | `~.` | score | 0.598 | 0.956 | 0.9 | ok |
| SeqOneByOne:iBCRD@0.2 | 50 | power20 | `~.` | wald | 0.126 | 0.916 | 0.9 | ok |
| SeqOneByOne:iBCRD@0.2 | 200 | power20 | `~.` | wald | 0.146 | 0.954 | 0.9 | ok |
| SeqOneByOne:iBCRD@0.2 | 50 | power50 | `~.` | wald | 0.21 | 0.926 | 0.9 | ok |
| SeqOneByOne:iBCRD@0.2 | 200 | power50 | `~.` | wald | 0.348 | 0.958 | 0.9 | ok |
| SeqOneByOne:iBCRD@0.2 | 50 | power80 | `~.` | wald | 0.332 | 0.904 | 0.9 | ok |
| SeqOneByOne:iBCRD@0.2 | 200 | power80 | `~.` | wald | 0.562 | 0.954 | 0.9 | ok |
| SeqOneByOne:iBCRD@0.2 | 50 | power20 | `~1` | gradient | 0.158 | 0.928 | 0.9 | ok |
| SeqOneByOne:iBCRD@0.2 | 200 | power20 | `~1` | gradient | 0.156 | 0.95 | 0.9 | ok |
| SeqOneByOne:iBCRD@0.2 | 50 | power50 | `~1` | gradient | 0.294 | 0.915 | 0.9 | ok |
| SeqOneByOne:iBCRD@0.2 | 200 | power50 | `~1` | gradient | 0.318 | 0.958 | 0.9 | ok |
| SeqOneByOne:iBCRD@0.2 | 50 | power80 | `~1` | gradient | 0.504 | 0.936 | 0.9 | ok |
| SeqOneByOne:iBCRD@0.2 | 200 | power80 | `~1` | gradient | 0.514 | 0.95 | 0.9 | ok |
| SeqOneByOne:iBCRD@0.2 | 50 | power20 | `~1` | lik_ratio | 0.164 | 0.964 | 0.9 | ok |
| SeqOneByOne:iBCRD@0.2 | 200 | power20 | `~1` | lik_ratio | 0.164 | 0.944 | 0.9 | ok |
| SeqOneByOne:iBCRD@0.2 | 50 | power50 | `~1` | lik_ratio | 0.294 | 0.964 | 0.9 | ok |
| SeqOneByOne:iBCRD@0.2 | 200 | power50 | `~1` | lik_ratio | 0.322 | 0.956 | 0.9 | ok |
| SeqOneByOne:iBCRD@0.2 | 50 | power80 | `~1` | lik_ratio | 0.49 | 0.967 | 0.9 | ok |
| SeqOneByOne:iBCRD@0.2 | 200 | power80 | `~1` | lik_ratio | 0.528 | 0.964 | 0.9 | ok |
| SeqOneByOne:iBCRD@0.2 | 50 | power20 | `~1` | rand | 0.102 |  | 0.95 | ok |
| SeqOneByOne:iBCRD@0.2 | 200 | power20 | `~1` | rand | 0.122 |  | 0.95 | ok |
| SeqOneByOne:iBCRD@0.2 | 50 | power50 | `~1` | rand | 0.194 |  | 0.95 | ok |
| SeqOneByOne:iBCRD@0.2 | 200 | power50 | `~1` | rand | 0.266 |  | 0.95 | ok |
| SeqOneByOne:iBCRD@0.2 | 50 | power80 | `~1` | rand | 0.33 |  | 0.95 | ok |
| SeqOneByOne:iBCRD@0.2 | 200 | power80 | `~1` | rand | 0.474 |  | 0.95 | ok |
| SeqOneByOne:iBCRD@0.2 | 50 | power20 | `~1` | score | 0.15 | 0.982 | 0.9 | ok |
| SeqOneByOne:iBCRD@0.2 | 200 | power20 | `~1` | score | 0.158 | 0.952 | 0.9 | ok |
| SeqOneByOne:iBCRD@0.2 | 50 | power50 | `~1` | score | 0.26 | 0.986 | 0.9 | ok |
| SeqOneByOne:iBCRD@0.2 | 200 | power50 | `~1` | score | 0.308 | 0.96 | 0.9 | ok |
| SeqOneByOne:iBCRD@0.2 | 50 | power80 | `~1` | score | 0.442 | 0.983 | 0.9 | ok |
| SeqOneByOne:iBCRD@0.2 | 200 | power80 | `~1` | score | 0.51 | 0.958 | 0.9 | ok |
| SeqOneByOne:iBCRD@0.2 | 50 | power20 | `~1` | wald | 0.11 | 0.946 | 0.9 | ok |
| SeqOneByOne:iBCRD@0.2 | 200 | power20 | `~1` | wald | 0.124 | 0.966 | 0.9 | ok |
| SeqOneByOne:iBCRD@0.2 | 50 | power50 | `~1` | wald | 0.164 | 0.946 | 0.9 | ok |
| SeqOneByOne:iBCRD@0.2 | 200 | power50 | `~1` | wald | 0.26 | 0.964 | 0.9 | ok |
| SeqOneByOne:iBCRD@0.2 | 50 | power80 | `~1` | wald | 0.284 | 0.93 | 0.9 | ok |
| SeqOneByOne:iBCRD@0.2 | 200 | power80 | `~1` | wald | 0.466 | 0.97 | 0.9 | ok |
| SeqOneByOne:KK14 | 50 | power20 | `~.` | gradient | 0.218 | 0.922 | 0.9 | ok |
| SeqOneByOne:KK14 | 200 | power20 | `~.` | gradient | 0.198 | 0.964 | 0.938 | ok |
| SeqOneByOne:KK14 | 50 | power50 | `~.` | gradient | 0.466 | 0.906 | 0.9 | ok |
| SeqOneByOne:KK14 | 200 | power50 | `~.` | gradient | 0.518 | 0.964 | 0.938 | ok |
| SeqOneByOne:KK14 | 50 | power80 | `~.` | gradient | 0.74 | 0.894 | 0.9 | ok |
| SeqOneByOne:KK14 | 200 | power80 | `~.` | gradient | 0.782 | 0.964 | 0.938 | ok |
| SeqOneByOne:KK14 | 50 | power20 | `~.` | lik_ratio | 0.154 | 0.954 | 0.9 | ok |
| SeqOneByOne:KK14 | 200 | power20 | `~.` | lik_ratio | 0.19 | 0.972 | 0.938 | ok |
| SeqOneByOne:KK14 | 50 | power50 | `~.` | lik_ratio | 0.364 | 0.958 | 0.9 | ok |
| SeqOneByOne:KK14 | 200 | power50 | `~.` | lik_ratio | 0.498 | 0.972 | 0.938 | ok |
| SeqOneByOne:KK14 | 50 | power80 | `~.` | lik_ratio | 0.65 | 0.94 | 0.9 | ok |
| SeqOneByOne:KK14 | 200 | power80 | `~.` | lik_ratio | 0.774 | 0.954 | 0.938 | ok |
| SeqOneByOne:KK14 | 50 | power20 | `~.` | rand | 0.15 |  | 0.95 | ok |
| SeqOneByOne:KK14 | 200 | power20 | `~.` | rand | 0.198 |  | 0.95 | ok |
| SeqOneByOne:KK14 | 50 | power50 | `~.` | rand | 0.356 |  | 0.95 | ok |
| SeqOneByOne:KK14 | 200 | power50 | `~.` | rand | 0.48 |  | 0.95 | ok |
| SeqOneByOne:KK14 | 50 | power80 | `~.` | rand | 0.634 |  | 0.95 | ok |
| SeqOneByOne:KK14 | 200 | power80 | `~.` | rand | 0.752 |  | 0.95 | ok |
| SeqOneByOne:KK14 | 50 | power20 | `~.` | score | 0.146 | 0.96 | 0.9 | ok |
| SeqOneByOne:KK14 | 200 | power20 | `~.` | score | 0.188 | 0.972 | 0.938 | ok |
| SeqOneByOne:KK14 | 50 | power50 | `~.` | score | 0.338 | 0.94 | 0.9 | ok |
| SeqOneByOne:KK14 | 200 | power50 | `~.` | score | 0.494 | 0.972 | 0.938 | ok |
| SeqOneByOne:KK14 | 50 | power80 | `~.` | score | 0.622 | 0.92 | 0.9 | ok |
| SeqOneByOne:KK14 | 200 | power80 | `~.` | score | 0.772 | 0.96 | 0.938 | ok |
| SeqOneByOne:KK14 | 50 | power20 | `~.` | wald | 0.094 | 0.978 | 0.9 | ok |
| SeqOneByOne:KK14 | 200 | power20 | `~.` | wald | 0.182 | 0.976 | 0.938 | ok |
| SeqOneByOne:KK14 | 50 | power50 | `~.` | wald | 0.258 | 0.968 | 0.9 | ok |
| SeqOneByOne:KK14 | 200 | power50 | `~.` | wald | 0.462 | 0.978 | 0.938 | ok |
| SeqOneByOne:KK14 | 50 | power80 | `~.` | wald | 0.472 | 0.958 | 0.9 | ok |
| SeqOneByOne:KK14 | 200 | power80 | `~.` | wald | 0.738 | 0.968 | 0.938 | ok |
| SeqOneByOne:KK14 | 50 | power20 | `~1` | gradient | 0.156 | 0.964 | 0.9 | ok |
| SeqOneByOne:KK14 | 200 | power20 | `~1` | gradient | 0.152 | 0.976 | 0.938 | ok |
| SeqOneByOne:KK14 | 50 | power50 | `~1` | gradient | 0.356 | 0.958 | 0.9 | ok |
| SeqOneByOne:KK14 | 200 | power50 | `~1` | gradient | 0.412 | 0.978 | 0.938 | ok |
| SeqOneByOne:KK14 | 50 | power80 | `~1` | gradient | 0.616 | 0.94 | 0.9 | ok |
| SeqOneByOne:KK14 | 200 | power80 | `~1` | gradient | 0.694 | 0.966 | 0.938 | ok |
| SeqOneByOne:KK14 | 50 | power20 | `~1` | lik_ratio | 0.142 | 0.98 | 0.9 | ok |
| SeqOneByOne:KK14 | 200 | power20 | `~1` | lik_ratio | 0.146 | 0.976 | 0.938 | ok |
| SeqOneByOne:KK14 | 50 | power50 | `~1` | lik_ratio | 0.312 | 0.986 | 0.9 | ok |
| SeqOneByOne:KK14 | 200 | power50 | `~1` | lik_ratio | 0.402 | 0.98 | 0.938 | ok |
| SeqOneByOne:KK14 | 50 | power80 | `~1` | lik_ratio | 0.568 | 0.972 | 0.9 | ok |
| SeqOneByOne:KK14 | 200 | power80 | `~1` | lik_ratio | 0.684 | 0.978 | 0.938 | ok |
| SeqOneByOne:KK14 | 50 | power20 | `~1` | rand | 0.168 |  | 0.95 | ok |
| SeqOneByOne:KK14 | 200 | power20 | `~1` | rand | 0.17 |  | 0.95 | ok |
| SeqOneByOne:KK14 | 50 | power50 | `~1` | rand | 0.338 |  | 0.95 | ok |
| SeqOneByOne:KK14 | 200 | power50 | `~1` | rand | 0.43 |  | 0.95 | ok |
| SeqOneByOne:KK14 | 50 | power80 | `~1` | rand | 0.588 |  | 0.95 | ok |
| SeqOneByOne:KK14 | 200 | power80 | `~1` | rand | 0.71 |  | 0.95 | ok |
| SeqOneByOne:KK14 | 50 | power20 | `~1` | score | 0.138 | 0.976 | 0.9 | ok |
| SeqOneByOne:KK14 | 200 | power20 | `~1` | score | 0.146 | 0.976 | 0.938 | ok |
| SeqOneByOne:KK14 | 50 | power50 | `~1` | score | 0.302 | 0.968 | 0.9 | ok |
| SeqOneByOne:KK14 | 200 | power50 | `~1` | score | 0.4 | 0.982 | 0.938 | ok |
| SeqOneByOne:KK14 | 50 | power80 | `~1` | score | 0.564 | 0.97 | 0.9 | ok |
| SeqOneByOne:KK14 | 200 | power80 | `~1` | score | 0.68 | 0.976 | 0.938 | ok |
| SeqOneByOne:KK14 | 50 | power20 | `~1` | wald | 0.136 | 0.98 | 0.9 | ok |
| SeqOneByOne:KK14 | 200 | power20 | `~1` | wald | 0.184 | 0.96 | 0.938 | ok |
| SeqOneByOne:KK14 | 50 | power50 | `~1` | wald | 0.268 | 0.974 | 0.9 | ok |
| SeqOneByOne:KK14 | 200 | power50 | `~1` | wald | 0.444 | 0.972 | 0.938 | ok |
| SeqOneByOne:KK14 | 50 | power80 | `~1` | wald | 0.492 | 0.964 | 0.9 | ok |
| SeqOneByOne:KK14 | 200 | power80 | `~1` | wald | 0.712 | 0.966 | 0.938 | ok |
| SeqOneByOne:KK21 | 50 | power20 | `~.` | gradient | 0.204 | 0.928 | 0.9 | ok |
| SeqOneByOne:KK21 | 200 | power20 | `~.` | gradient | 0.212 | 0.924 | 0.938 | ok |
| SeqOneByOne:KK21 | 50 | power50 | `~.` | gradient | 0.46 | 0.918 | 0.9 | ok |
| SeqOneByOne:KK21 | 200 | power50 | `~.` | gradient | 0.494 | 0.944 | 0.938 | ok |
| SeqOneByOne:KK21 | 50 | power80 | `~.` | gradient | 0.736 | 0.898 | 0.9 | ok |
| SeqOneByOne:KK21 | 200 | power80 | `~.` | gradient | 0.79 | 0.942 | 0.938 | ok |
| SeqOneByOne:KK21 | 50 | power20 | `~.` | lik_ratio | 0.152 | 0.952 | 0.9 | ok |
| SeqOneByOne:KK21 | 200 | power20 | `~.` | lik_ratio | 0.19 | 0.932 | 0.938 | ok |
| SeqOneByOne:KK21 | 50 | power50 | `~.` | lik_ratio | 0.366 | 0.948 | 0.9 | ok |
| SeqOneByOne:KK21 | 200 | power50 | `~.` | lik_ratio | 0.462 | 0.948 | 0.938 | ok |
| SeqOneByOne:KK21 | 50 | power80 | `~.` | lik_ratio | 0.658 | 0.936 | 0.9 | ok |
| SeqOneByOne:KK21 | 200 | power80 | `~.` | lik_ratio | 0.78 | 0.942 | 0.938 | ok |
| SeqOneByOne:KK21 | 50 | power20 | `~.` | rand | 0.146 |  | 0.95 | ok |
| SeqOneByOne:KK21 | 200 | power20 | `~.` | rand | 0.19 |  | 0.95 | ok |
| SeqOneByOne:KK21 | 50 | power50 | `~.` | rand | 0.354 |  | 0.95 | ok |
| SeqOneByOne:KK21 | 200 | power50 | `~.` | rand | 0.472 |  | 0.95 | ok |
| SeqOneByOne:KK21 | 50 | power80 | `~.` | rand | 0.656 |  | 0.95 | ok |
| SeqOneByOne:KK21 | 200 | power80 | `~.` | rand | 0.762 |  | 0.95 | ok |
| SeqOneByOne:KK21 | 50 | power20 | `~.` | score | 0.146 | 0.958 | 0.9 | ok |
| SeqOneByOne:KK21 | 200 | power20 | `~.` | score | 0.19 | 0.936 | 0.938 | ok |
| SeqOneByOne:KK21 | 50 | power50 | `~.` | score | 0.354 | 0.946 | 0.9 | ok |
| SeqOneByOne:KK21 | 200 | power50 | `~.` | score | 0.462 | 0.948 | 0.938 | ok |
| SeqOneByOne:KK21 | 50 | power80 | `~.` | score | 0.638 | 0.93 | 0.9 | ok |
| SeqOneByOne:KK21 | 200 | power80 | `~.` | score | 0.778 | 0.942 | 0.938 | ok |
| SeqOneByOne:KK21 | 50 | power20 | `~.` | wald | 0.092 | 0.978 | 0.9 | ok |
| SeqOneByOne:KK21 | 200 | power20 | `~.` | wald | 0.176 | 0.946 | 0.938 | ok |
| SeqOneByOne:KK21 | 50 | power50 | `~.` | wald | 0.236 | 0.972 | 0.9 | ok |
| SeqOneByOne:KK21 | 200 | power50 | `~.` | wald | 0.444 | 0.958 | 0.938 | ok |
| SeqOneByOne:KK21 | 50 | power80 | `~.` | wald | 0.49 | 0.958 | 0.9 | ok |
| SeqOneByOne:KK21 | 200 | power80 | `~.` | wald | 0.748 | 0.954 | 0.938 | ok |
| SeqOneByOne:KK21 | 50 | power20 | `~1` | gradient | 0.144 | 0.958 | 0.9 | ok |
| SeqOneByOne:KK21 | 200 | power20 | `~1` | gradient | 0.138 | 0.96 | 0.938 | ok |
| SeqOneByOne:KK21 | 50 | power50 | `~1` | gradient | 0.366 | 0.942 | 0.9 | ok |
| SeqOneByOne:KK21 | 200 | power50 | `~1` | gradient | 0.392 | 0.964 | 0.938 | ok |
| SeqOneByOne:KK21 | 50 | power80 | `~1` | gradient | 0.638 | 0.952 | 0.9 | ok |
| SeqOneByOne:KK21 | 200 | power80 | `~1` | gradient | 0.688 | 0.958 | 0.938 | ok |
| SeqOneByOne:KK21 | 50 | power20 | `~1` | lik_ratio | 0.116 | 0.976 | 0.9 | ok |
| SeqOneByOne:KK21 | 200 | power20 | `~1` | lik_ratio | 0.136 | 0.96 | 0.938 | ok |
| SeqOneByOne:KK21 | 50 | power50 | `~1` | lik_ratio | 0.31 | 0.972 | 0.9 | ok |
| SeqOneByOne:KK21 | 200 | power50 | `~1` | lik_ratio | 0.38 | 0.966 | 0.938 | ok |
| SeqOneByOne:KK21 | 50 | power80 | `~1` | lik_ratio | 0.574 | 0.968 | 0.9 | ok |
| SeqOneByOne:KK21 | 200 | power80 | `~1` | lik_ratio | 0.68 | 0.958 | 0.938 | ok |
| SeqOneByOne:KK21 | 50 | power20 | `~1` | rand | 0.132 |  | 0.95 | ok |
| SeqOneByOne:KK21 | 200 | power20 | `~1` | rand | 0.168 |  | 0.95 | ok |
| SeqOneByOne:KK21 | 50 | power50 | `~1` | rand | 0.33 |  | 0.95 | ok |
| SeqOneByOne:KK21 | 200 | power50 | `~1` | rand | 0.436 |  | 0.95 | ok |
| SeqOneByOne:KK21 | 50 | power80 | `~1` | rand | 0.592 |  | 0.95 | ok |
| SeqOneByOne:KK21 | 200 | power80 | `~1` | rand | 0.722 |  | 0.95 | ok |
| SeqOneByOne:KK21 | 50 | power20 | `~1` | score | 0.106 | 0.97 | 0.9 | ok |
| SeqOneByOne:KK21 | 200 | power20 | `~1` | score | 0.136 | 0.96 | 0.938 | ok |
| SeqOneByOne:KK21 | 50 | power50 | `~1` | score | 0.302 | 0.97 | 0.9 | ok |
| SeqOneByOne:KK21 | 200 | power50 | `~1` | score | 0.376 | 0.968 | 0.938 | ok |
| SeqOneByOne:KK21 | 50 | power80 | `~1` | score | 0.564 | 0.978 | 0.9 | ok |
| SeqOneByOne:KK21 | 200 | power80 | `~1` | score | 0.68 | 0.96 | 0.938 | ok |
| SeqOneByOne:KK21 | 50 | power20 | `~1` | wald | 0.11 | 0.974 | 0.9 | ok |
| SeqOneByOne:KK21 | 200 | power20 | `~1` | wald | 0.176 | 0.95 | 0.938 | ok |
| SeqOneByOne:KK21 | 50 | power50 | `~1` | wald | 0.268 | 0.958 | 0.9 | ok |
| SeqOneByOne:KK21 | 200 | power50 | `~1` | wald | 0.434 | 0.954 | 0.938 | ok |
| SeqOneByOne:KK21 | 50 | power80 | `~1` | wald | 0.49 | 0.96 | 0.9 | ok |
| SeqOneByOne:KK21 | 200 | power80 | `~1` | wald | 0.714 | 0.948 | 0.938 | ok |
| SeqOneByOne:KK21stepwise | 50 | power20 | `~.` | gradient | 0.178 | 0.948 | 0.9 | ok |
| SeqOneByOne:KK21stepwise | 200 | power20 | `~.` | gradient | 0.21 | 0.948 | 0.938 | ok |
| SeqOneByOne:KK21stepwise | 50 | power50 | `~.` | gradient | 0.484 | 0.914 | 0.9 | ok |
| SeqOneByOne:KK21stepwise | 200 | power50 | `~.` | gradient | 0.482 | 0.932 | 0.938 | ok |
| SeqOneByOne:KK21stepwise | 50 | power80 | `~.` | gradient | 0.718 | 0.878 | 0.9 | ok |
| SeqOneByOne:KK21stepwise | 200 | power80 | `~.` | gradient | 0.77 | 0.942 | 0.938 | ok |
| SeqOneByOne:KK21stepwise | 50 | power20 | `~.` | lik_ratio | 0.13 | 0.962 | 0.9 | ok |
| SeqOneByOne:KK21stepwise | 200 | power20 | `~.` | lik_ratio | 0.202 | 0.952 | 0.938 | ok |
| SeqOneByOne:KK21stepwise | 50 | power50 | `~.` | lik_ratio | 0.378 | 0.946 | 0.9 | ok |
| SeqOneByOne:KK21stepwise | 200 | power50 | `~.` | lik_ratio | 0.448 | 0.936 | 0.938 | ok |
| SeqOneByOne:KK21stepwise | 50 | power80 | `~.` | lik_ratio | 0.646 | 0.932 | 0.9 | ok |
| SeqOneByOne:KK21stepwise | 200 | power80 | `~.` | lik_ratio | 0.756 | 0.954 | 0.938 | ok |
| SeqOneByOne:KK21stepwise | 50 | power20 | `~.` | rand | 0.116 |  | 0.95 | ok |
| SeqOneByOne:KK21stepwise | 200 | power20 | `~.` | rand | 0.194 |  | 0.95 | ok |
| SeqOneByOne:KK21stepwise | 50 | power50 | `~.` | rand | 0.366 |  | 0.95 | ok |
| SeqOneByOne:KK21stepwise | 200 | power50 | `~.` | rand | 0.432 |  | 0.95 | ok |
| SeqOneByOne:KK21stepwise | 50 | power80 | `~.` | rand | 0.63 |  | 0.95 | ok |
| SeqOneByOne:KK21stepwise | 200 | power80 | `~.` | rand | 0.744 |  | 0.95 | ok |
| SeqOneByOne:KK21stepwise | 50 | power20 | `~.` | score | 0.122 | 0.974 | 0.9 | ok |
| SeqOneByOne:KK21stepwise | 200 | power20 | `~.` | score | 0.2 | 0.954 | 0.938 | ok |
| SeqOneByOne:KK21stepwise | 50 | power50 | `~.` | score | 0.354 | 0.938 | 0.9 | ok |
| SeqOneByOne:KK21stepwise | 200 | power50 | `~.` | score | 0.448 | 0.936 | 0.938 | ok |
| SeqOneByOne:KK21stepwise | 50 | power80 | `~.` | score | 0.624 | 0.904 | 0.9 | ok |
| SeqOneByOne:KK21stepwise | 200 | power80 | `~.` | score | 0.756 | 0.956 | 0.938 | ok |
| SeqOneByOne:KK21stepwise | 50 | power20 | `~.` | wald | 0.074 | 0.982 | 0.9 | ok |
| SeqOneByOne:KK21stepwise | 200 | power20 | `~.` | wald | 0.198 | 0.962 | 0.938 | ok |
| SeqOneByOne:KK21stepwise | 50 | power50 | `~.` | wald | 0.226 | 0.972 | 0.9 | ok |
| SeqOneByOne:KK21stepwise | 200 | power50 | `~.` | wald | 0.432 | 0.952 | 0.938 | ok |
| SeqOneByOne:KK21stepwise | 50 | power80 | `~.` | wald | 0.458 | 0.962 | 0.9 | ok |
| SeqOneByOne:KK21stepwise | 200 | power80 | `~.` | wald | 0.71 | 0.954 | 0.938 | ok |
| SeqOneByOne:KK21stepwise | 50 | power20 | `~1` | gradient | 0.12 | 0.972 | 0.9 | ok |
| SeqOneByOne:KK21stepwise | 200 | power20 | `~1` | gradient | 0.148 | 0.964 | 0.938 | ok |
| SeqOneByOne:KK21stepwise | 50 | power50 | `~1` | gradient | 0.328 | 0.944 | 0.9 | ok |
| SeqOneByOne:KK21stepwise | 200 | power50 | `~1` | gradient | 0.388 | 0.962 | 0.938 | ok |
| SeqOneByOne:KK21stepwise | 50 | power80 | `~1` | gradient | 0.616 | 0.932 | 0.9 | ok |
| SeqOneByOne:KK21stepwise | 200 | power80 | `~1` | gradient | 0.662 | 0.972 | 0.938 | ok |
| SeqOneByOne:KK21stepwise | 50 | power20 | `~1` | lik_ratio | 0.098 | 0.98 | 0.9 | ok |
| SeqOneByOne:KK21stepwise | 200 | power20 | `~1` | lik_ratio | 0.144 | 0.964 | 0.938 | ok |
| SeqOneByOne:KK21stepwise | 50 | power50 | `~1` | lik_ratio | 0.286 | 0.96 | 0.9 | ok |
| SeqOneByOne:KK21stepwise | 200 | power50 | `~1` | lik_ratio | 0.378 | 0.964 | 0.938 | ok |
| SeqOneByOne:KK21stepwise | 50 | power80 | `~1` | lik_ratio | 0.566 | 0.962 | 0.9 | ok |
| SeqOneByOne:KK21stepwise | 200 | power80 | `~1` | lik_ratio | 0.65 | 0.968 | 0.938 | ok |
| SeqOneByOne:KK21stepwise | 50 | power20 | `~1` | rand | 0.112 |  | 0.95 | ok |
| SeqOneByOne:KK21stepwise | 200 | power20 | `~1` | rand | 0.174 |  | 0.95 | ok |
| SeqOneByOne:KK21stepwise | 50 | power50 | `~1` | rand | 0.308 |  | 0.95 | ok |
| SeqOneByOne:KK21stepwise | 200 | power50 | `~1` | rand | 0.43 |  | 0.95 | ok |
| SeqOneByOne:KK21stepwise | 50 | power80 | `~1` | rand | 0.596 |  | 0.95 | ok |
| SeqOneByOne:KK21stepwise | 200 | power80 | `~1` | rand | 0.676 |  | 0.95 | ok |
| SeqOneByOne:KK21stepwise | 50 | power20 | `~1` | score | 0.094 | 0.98 | 0.9 | ok |
| SeqOneByOne:KK21stepwise | 200 | power20 | `~1` | score | 0.14 | 0.964 | 0.938 | ok |
| SeqOneByOne:KK21stepwise | 50 | power50 | `~1` | score | 0.276 | 0.956 | 0.9 | ok |
| SeqOneByOne:KK21stepwise | 200 | power50 | `~1` | score | 0.376 | 0.964 | 0.938 | ok |
| SeqOneByOne:KK21stepwise | 50 | power80 | `~1` | score | 0.55 | 0.956 | 0.9 | ok |
| SeqOneByOne:KK21stepwise | 200 | power80 | `~1` | score | 0.648 | 0.97 | 0.938 | ok |
| SeqOneByOne:KK21stepwise | 50 | power20 | `~1` | wald | 0.076 | 0.974 | 0.9 | ok |
| SeqOneByOne:KK21stepwise | 200 | power20 | `~1` | wald | 0.17 | 0.958 | 0.938 | ok |
| SeqOneByOne:KK21stepwise | 50 | power50 | `~1` | wald | 0.248 | 0.956 | 0.9 | ok |
| SeqOneByOne:KK21stepwise | 200 | power50 | `~1` | wald | 0.428 | 0.95 | 0.938 | ok |
| SeqOneByOne:KK21stepwise | 50 | power80 | `~1` | wald | 0.484 | 0.94 | 0.9 | ok |
| SeqOneByOne:KK21stepwise | 200 | power80 | `~1` | wald | 0.682 | 0.952 | 0.938 | ok |
| SeqOneByOne:PocockSimon | 50 | power20 | `~.` | gradient | 0.238 | 0.918 | 0.9 | ok |
| SeqOneByOne:PocockSimon | 200 | power20 | `~.` | gradient | 0.23 | 0.936 | 0.938 | ok |
| SeqOneByOne:PocockSimon | 50 | power50 | `~.` | gradient | 0.514 | 0.908 | 0.9 | ok |
| SeqOneByOne:PocockSimon | 200 | power50 | `~.` | gradient | 0.484 | 0.932 | 0.938 | ok |
| SeqOneByOne:PocockSimon | 50 | power80 | `~.` | gradient | 0.746 | 0.888 | 0.9 | ok |
| SeqOneByOne:PocockSimon | 200 | power80 | `~.` | gradient | 0.778 | 0.934 | 0.938 | ok |
| SeqOneByOne:PocockSimon | 50 | power20 | `~.` | lik_ratio | 0.172 | 0.948 | 0.9 | ok |
| SeqOneByOne:PocockSimon | 200 | power20 | `~.` | lik_ratio | 0.208 | 0.944 | 0.938 | ok |
| SeqOneByOne:PocockSimon | 50 | power50 | `~.` | lik_ratio | 0.412 | 0.936 | 0.9 | ok |
| SeqOneByOne:PocockSimon | 200 | power50 | `~.` | lik_ratio | 0.466 | 0.946 | 0.938 | ok |
| SeqOneByOne:PocockSimon | 50 | power80 | `~.` | lik_ratio | 0.67 | 0.932 | 0.9 | ok |
| SeqOneByOne:PocockSimon | 200 | power80 | `~.` | lik_ratio | 0.752 | 0.94 | 0.938 | ok |
| SeqOneByOne:PocockSimon | 50 | power20 | `~.` | rand | 0.17 |  | 0.95 | ok |
| SeqOneByOne:PocockSimon | 200 | power20 | `~.` | rand | 0.198 |  | 0.95 | ok |
| SeqOneByOne:PocockSimon | 50 | power50 | `~.` | rand | 0.42 |  | 0.95 | ok |
| SeqOneByOne:PocockSimon | 200 | power50 | `~.` | rand | 0.458 |  | 0.95 | ok |
| SeqOneByOne:PocockSimon | 50 | power80 | `~.` | rand | 0.654 |  | 0.95 | ok |
| SeqOneByOne:PocockSimon | 200 | power80 | `~.` | rand | 0.74 |  | 0.95 | ok |
| SeqOneByOne:PocockSimon | 50 | power20 | `~.` | score | 0.148 | 0.958 | 0.9 | ok |
| SeqOneByOne:PocockSimon | 200 | power20 | `~.` | score | 0.204 | 0.944 | 0.938 | ok |
| SeqOneByOne:PocockSimon | 50 | power50 | `~.` | score | 0.396 | 0.926 | 0.9 | ok |
| SeqOneByOne:PocockSimon | 200 | power50 | `~.` | score | 0.464 | 0.948 | 0.938 | ok |
| SeqOneByOne:PocockSimon | 50 | power80 | `~.` | score | 0.654 | 0.904 | 0.9 | ok |
| SeqOneByOne:PocockSimon | 200 | power80 | `~.` | score | 0.748 | 0.944 | 0.938 | ok |
| SeqOneByOne:PocockSimon | 50 | power20 | `~.` | wald | 0.136 | 0.964 | 0.9 | ok |
| SeqOneByOne:PocockSimon | 200 | power20 | `~.` | wald | 0.198 | 0.948 | 0.938 | ok |
| SeqOneByOne:PocockSimon | 50 | power50 | `~.` | wald | 0.34 | 0.954 | 0.9 | ok |
| SeqOneByOne:PocockSimon | 200 | power50 | `~.` | wald | 0.454 | 0.942 | 0.938 | ok |
| SeqOneByOne:PocockSimon | 50 | power80 | `~.` | wald | 0.568 | 0.952 | 0.9 | ok |
| SeqOneByOne:PocockSimon | 200 | power80 | `~.` | wald | 0.738 | 0.942 | 0.938 | ok |
| SeqOneByOne:PocockSimon | 50 | power20 | `~1` | gradient | 0.188 | 0.942 | 0.9 | ok |
| SeqOneByOne:PocockSimon | 200 | power20 | `~1` | gradient | 0.172 | 0.936 | 0.938 | ok |
| SeqOneByOne:PocockSimon | 50 | power50 | `~1` | gradient | 0.42 | 0.94 | 0.9 | ok |
| SeqOneByOne:PocockSimon | 200 | power50 | `~1` | gradient | 0.398 | 0.934 | 0.938 | ok |
| SeqOneByOne:PocockSimon | 50 | power80 | `~1` | gradient | 0.654 | 0.93 | 0.9 | ok |
| SeqOneByOne:PocockSimon | 200 | power80 | `~1` | gradient | 0.662 | 0.934 | 0.938 | ok |
| SeqOneByOne:PocockSimon | 50 | power20 | `~1` | lik_ratio | 0.164 | 0.96 | 0.9 | ok |
| SeqOneByOne:PocockSimon | 200 | power20 | `~1` | lik_ratio | 0.164 | 0.94 | 0.938 | ok |
| SeqOneByOne:PocockSimon | 50 | power50 | `~1` | lik_ratio | 0.36 | 0.966 | 0.9 | ok |
| SeqOneByOne:PocockSimon | 200 | power50 | `~1` | lik_ratio | 0.392 | 0.94 | 0.938 | ok |
| SeqOneByOne:PocockSimon | 50 | power80 | `~1` | lik_ratio | 0.596 | 0.96 | 0.9 | ok |
| SeqOneByOne:PocockSimon | 200 | power80 | `~1` | lik_ratio | 0.654 | 0.938 | 0.938 | ok |
| SeqOneByOne:PocockSimon | 50 | power20 | `~1` | rand | 0.16 |  | 0.95 | ok |
| SeqOneByOne:PocockSimon | 200 | power20 | `~1` | rand | 0.164 |  | 0.95 | ok |
| SeqOneByOne:PocockSimon | 50 | power50 | `~1` | rand | 0.344 |  | 0.95 | ok |
| SeqOneByOne:PocockSimon | 200 | power50 | `~1` | rand | 0.384 |  | 0.95 | ok |
| SeqOneByOne:PocockSimon | 50 | power80 | `~1` | rand | 0.582 |  | 0.95 | ok |
| SeqOneByOne:PocockSimon | 200 | power80 | `~1` | rand | 0.646 |  | 0.95 | ok |
| SeqOneByOne:PocockSimon | 50 | power20 | `~1` | score | 0.158 | 0.952 | 0.9 | ok |
| SeqOneByOne:PocockSimon | 200 | power20 | `~1` | score | 0.16 | 0.94 | 0.938 | ok |
| SeqOneByOne:PocockSimon | 50 | power50 | `~1` | score | 0.348 | 0.956 | 0.9 | ok |
| SeqOneByOne:PocockSimon | 200 | power50 | `~1` | score | 0.392 | 0.942 | 0.938 | ok |
| SeqOneByOne:PocockSimon | 50 | power80 | `~1` | score | 0.586 | 0.962 | 0.9 | ok |
| SeqOneByOne:PocockSimon | 200 | power80 | `~1` | score | 0.654 | 0.942 | 0.938 | ok |
| SeqOneByOne:PocockSimon | 50 | power20 | `~1` | wald | 0.142 | 0.966 | 0.9 | ok |
| SeqOneByOne:PocockSimon | 200 | power20 | `~1` | wald | 0.158 | 0.938 | 0.938 | ok |
| SeqOneByOne:PocockSimon | 50 | power50 | `~1` | wald | 0.316 | 0.956 | 0.9 | ok |
| SeqOneByOne:PocockSimon | 200 | power50 | `~1` | wald | 0.388 | 0.934 | 0.938 | ok |
| SeqOneByOne:PocockSimon | 50 | power80 | `~1` | wald | 0.54 | 0.956 | 0.9 | ok |
| SeqOneByOne:PocockSimon | 200 | power80 | `~1` | wald | 0.64 | 0.942 | 0.938 | ok |
| SeqOneByOne:RandomBlockSize | 50 | power20 | `~.` | gradient | 0.25 | 0.918 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize | 200 | power20 | `~.` | gradient | 0.24 | 0.926 | 0.938 | ok |
| SeqOneByOne:RandomBlockSize | 50 | power50 | `~.` | gradient | 0.544 | 0.894 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize | 200 | power50 | `~.` | gradient | 0.516 | 0.938 | 0.938 | ok |
| SeqOneByOne:RandomBlockSize | 50 | power80 | `~.` | gradient | 0.758 | 0.904 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize | 200 | power80 | `~.` | gradient | 0.792 | 0.932 | 0.938 | ok |
| SeqOneByOne:RandomBlockSize | 50 | power20 | `~.` | lik_ratio | 0.184 | 0.942 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize | 200 | power20 | `~.` | lik_ratio | 0.216 | 0.936 | 0.938 | ok |
| SeqOneByOne:RandomBlockSize | 50 | power50 | `~.` | lik_ratio | 0.444 | 0.946 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize | 200 | power50 | `~.` | lik_ratio | 0.486 | 0.948 | 0.938 | ok |
| SeqOneByOne:RandomBlockSize | 50 | power80 | `~.` | lik_ratio | 0.682 | 0.938 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize | 200 | power80 | `~.` | lik_ratio | 0.776 | 0.938 | 0.938 | ok |
| SeqOneByOne:RandomBlockSize | 50 | power20 | `~.` | rand | 0.168 |  | 0.95 | ok |
| SeqOneByOne:RandomBlockSize | 200 | power20 | `~.` | rand | 0.206 |  | 0.95 | ok |
| SeqOneByOne:RandomBlockSize | 50 | power50 | `~.` | rand | 0.46 |  | 0.95 | ok |
| SeqOneByOne:RandomBlockSize | 200 | power50 | `~.` | rand | 0.486 |  | 0.95 | ok |
| SeqOneByOne:RandomBlockSize | 50 | power80 | `~.` | rand | 0.676 |  | 0.95 | ok |
| SeqOneByOne:RandomBlockSize | 200 | power80 | `~.` | rand | 0.77 |  | 0.95 | ok |
| SeqOneByOne:RandomBlockSize | 50 | power20 | `~.` | score | 0.178 | 0.94 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize | 200 | power20 | `~.` | score | 0.208 | 0.94 | 0.938 | ok |
| SeqOneByOne:RandomBlockSize | 50 | power50 | `~.` | score | 0.424 | 0.926 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize | 200 | power50 | `~.` | score | 0.474 | 0.95 | 0.938 | ok |
| SeqOneByOne:RandomBlockSize | 50 | power80 | `~.` | score | 0.656 | 0.918 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize | 200 | power80 | `~.` | score | 0.774 | 0.936 | 0.938 | ok |
| SeqOneByOne:RandomBlockSize | 50 | power20 | `~.` | wald | 0.152 | 0.962 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize | 200 | power20 | `~.` | wald | 0.212 | 0.938 | 0.938 | ok |
| SeqOneByOne:RandomBlockSize | 50 | power50 | `~.` | wald | 0.392 | 0.948 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize | 200 | power50 | `~.` | wald | 0.47 | 0.948 | 0.938 | ok |
| SeqOneByOne:RandomBlockSize | 50 | power80 | `~.` | wald | 0.598 | 0.956 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize | 200 | power80 | `~.` | wald | 0.768 | 0.944 | 0.938 | ok |
| SeqOneByOne:RandomBlockSize | 50 | power20 | `~1` | gradient | 0.178 | 0.938 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize | 200 | power20 | `~1` | gradient | 0.17 | 0.942 | 0.938 | ok |
| SeqOneByOne:RandomBlockSize | 50 | power50 | `~1` | gradient | 0.404 | 0.942 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize | 200 | power50 | `~1` | gradient | 0.41 | 0.942 | 0.938 | ok |
| SeqOneByOne:RandomBlockSize | 50 | power80 | `~1` | gradient | 0.696 | 0.948 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize | 200 | power80 | `~1` | gradient | 0.678 | 0.948 | 0.938 | ok |
| SeqOneByOne:RandomBlockSize | 50 | power20 | `~1` | lik_ratio | 0.146 | 0.956 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize | 200 | power20 | `~1` | lik_ratio | 0.166 | 0.95 | 0.938 | ok |
| SeqOneByOne:RandomBlockSize | 50 | power50 | `~1` | lik_ratio | 0.366 | 0.968 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize | 200 | power50 | `~1` | lik_ratio | 0.402 | 0.946 | 0.938 | ok |
| SeqOneByOne:RandomBlockSize | 50 | power80 | `~1` | lik_ratio | 0.636 | 0.978 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize | 200 | power80 | `~1` | lik_ratio | 0.668 | 0.95 | 0.938 | ok |
| SeqOneByOne:RandomBlockSize | 50 | power20 | `~1` | rand | 0.152 |  | 0.95 | ok |
| SeqOneByOne:RandomBlockSize | 200 | power20 | `~1` | rand | 0.16 |  | 0.95 | ok |
| SeqOneByOne:RandomBlockSize | 50 | power50 | `~1` | rand | 0.362 |  | 0.95 | ok |
| SeqOneByOne:RandomBlockSize | 200 | power50 | `~1` | rand | 0.398 |  | 0.95 | ok |
| SeqOneByOne:RandomBlockSize | 50 | power80 | `~1` | rand | 0.638 |  | 0.95 | ok |
| SeqOneByOne:RandomBlockSize | 200 | power80 | `~1` | rand | 0.664 |  | 0.95 | ok |
| SeqOneByOne:RandomBlockSize | 50 | power20 | `~1` | score | 0.136 | 0.948 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize | 200 | power20 | `~1` | score | 0.166 | 0.95 | 0.938 | ok |
| SeqOneByOne:RandomBlockSize | 50 | power50 | `~1` | score | 0.358 | 0.952 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize | 200 | power50 | `~1` | score | 0.398 | 0.948 | 0.938 | ok |
| SeqOneByOne:RandomBlockSize | 50 | power80 | `~1` | score | 0.622 | 0.962 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize | 200 | power80 | `~1` | score | 0.666 | 0.95 | 0.938 | ok |
| SeqOneByOne:RandomBlockSize | 50 | power20 | `~1` | wald | 0.116 | 0.96 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize | 200 | power20 | `~1` | wald | 0.164 | 0.95 | 0.938 | ok |
| SeqOneByOne:RandomBlockSize | 50 | power50 | `~1` | wald | 0.31 | 0.972 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize | 200 | power50 | `~1` | wald | 0.39 | 0.95 | 0.938 | ok |
| SeqOneByOne:RandomBlockSize | 50 | power80 | `~1` | wald | 0.562 | 0.968 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize | 200 | power80 | `~1` | wald | 0.662 | 0.948 | 0.938 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | power20 | `~.` | gradient | 0.174 | 0.914 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | power20 | `~.` | gradient | 0.158 | 0.946 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | power50 | `~.` | gradient | 0.38 | 0.895 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | power50 | `~.` | gradient | 0.37 | 0.934 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | power80 | `~.` | gradient | 0.594 | 0.9 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | power80 | `~.` | gradient | 0.602 | 0.93 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | power20 | `~.` | lik_ratio | 0.13 | 0.958 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | power20 | `~.` | lik_ratio | 0.146 | 0.942 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | power50 | `~.` | lik_ratio | 0.302 | 0.962 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | power50 | `~.` | lik_ratio | 0.36 | 0.946 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | power80 | `~.` | lik_ratio | 0.498 | 0.973 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | power80 | `~.` | lik_ratio | 0.59 | 0.934 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | power20 | `~.` | rand | 0.108 |  | 0.95 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | power20 | `~.` | rand | 0.138 |  | 0.95 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | power50 | `~.` | rand | 0.254 |  | 0.95 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | power50 | `~.` | rand | 0.32 |  | 0.95 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | power80 | `~.` | rand | 0.432 |  | 0.95 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | power80 | `~.` | rand | 0.554 |  | 0.95 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | power20 | `~.` | score | 0.1 | 0.974 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | power20 | `~.` | score | 0.14 | 0.95 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | power50 | `~.` | score | 0.238 | 0.964 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | power50 | `~.` | score | 0.346 | 0.952 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | power80 | `~.` | score | 0.442 | 0.981 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | power80 | `~.` | score | 0.584 | 0.936 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | power20 | `~.` | wald | 0.102 | 0.94 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | power20 | `~.` | wald | 0.134 | 0.95 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | power50 | `~.` | wald | 0.24 | 0.93 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | power50 | `~.` | wald | 0.322 | 0.948 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | power80 | `~.` | wald | 0.414 | 0.92 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | power80 | `~.` | wald | 0.548 | 0.954 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | power20 | `~1` | gradient | 0.138 | 0.932 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | power20 | `~1` | gradient | 0.1 | 0.958 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | power50 | `~1` | gradient | 0.272 | 0.929 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | power50 | `~1` | gradient | 0.272 | 0.96 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | power80 | `~1` | gradient | 0.482 | 0.932 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | power80 | `~1` | gradient | 0.502 | 0.952 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | power20 | `~1` | lik_ratio | 0.14 | 0.97 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | power20 | `~1` | lik_ratio | 0.106 | 0.958 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | power50 | `~1` | lik_ratio | 0.28 | 0.968 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | power50 | `~1` | lik_ratio | 0.276 | 0.96 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | power80 | `~1` | lik_ratio | 0.47 | 0.965 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | power80 | `~1` | lik_ratio | 0.514 | 0.952 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | power20 | `~1` | rand | 0.088 |  | 0.95 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | power20 | `~1` | rand | 0.088 |  | 0.95 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | power50 | `~1` | rand | 0.214 |  | 0.95 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | power50 | `~1` | rand | 0.244 |  | 0.95 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | power80 | `~1` | rand | 0.372 |  | 0.95 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | power80 | `~1` | rand | 0.464 |  | 0.95 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | power20 | `~1` | score | 0.116 | 0.986 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | power20 | `~1` | score | 0.1 | 0.962 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | power50 | `~1` | score | 0.256 | 0.99 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | power50 | `~1` | score | 0.266 | 0.962 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | power80 | `~1` | score | 0.438 | 0.99 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | power80 | `~1` | score | 0.498 | 0.954 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | power20 | `~1` | wald | 0.09 | 0.954 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | power20 | `~1` | wald | 0.082 | 0.96 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | power50 | `~1` | wald | 0.172 | 0.944 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | power50 | `~1` | wald | 0.228 | 0.97 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | power80 | `~1` | wald | 0.294 | 0.932 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | power80 | `~1` | wald | 0.448 | 0.966 | 0.9 | ok |
| SeqOneByOne:SPBR | 50 | power20 | `~.` | gradient | 0.222 | 0.916 | 0.9 | ok |
| SeqOneByOne:SPBR | 200 | power20 | `~.` | gradient | 0.212 | 0.954 | 0.938 | ok |
| SeqOneByOne:SPBR | 50 | power50 | `~.` | gradient | 0.452 | 0.902 | 0.9 | ok |
| SeqOneByOne:SPBR | 200 | power50 | `~.` | gradient | 0.502 | 0.946 | 0.938 | ok |
| SeqOneByOne:SPBR | 50 | power80 | `~.` | gradient | 0.73 | 0.88 | 0.9 | ok |
| SeqOneByOne:SPBR | 200 | power80 | `~.` | gradient | 0.772 | 0.95 | 0.938 | ok |
| SeqOneByOne:SPBR | 50 | power20 | `~.` | lik_ratio | 0.154 | 0.948 | 0.9 | ok |
| SeqOneByOne:SPBR | 200 | power20 | `~.` | lik_ratio | 0.194 | 0.962 | 0.938 | ok |
| SeqOneByOne:SPBR | 50 | power50 | `~.` | lik_ratio | 0.37 | 0.932 | 0.9 | ok |
| SeqOneByOne:SPBR | 200 | power50 | `~.` | lik_ratio | 0.492 | 0.954 | 0.938 | ok |
| SeqOneByOne:SPBR | 50 | power80 | `~.` | lik_ratio | 0.638 | 0.922 | 0.9 | ok |
| SeqOneByOne:SPBR | 200 | power80 | `~.` | lik_ratio | 0.758 | 0.952 | 0.938 | ok |
| SeqOneByOne:SPBR | 50 | power20 | `~.` | rand | 0.156 |  | 0.95 | ok |
| SeqOneByOne:SPBR | 200 | power20 | `~.` | rand | 0.178 |  | 0.95 | ok |
| SeqOneByOne:SPBR | 50 | power50 | `~.` | rand | 0.38 |  | 0.95 | ok |
| SeqOneByOne:SPBR | 200 | power50 | `~.` | rand | 0.472 |  | 0.95 | ok |
| SeqOneByOne:SPBR | 50 | power80 | `~.` | rand | 0.638 |  | 0.95 | ok |
| SeqOneByOne:SPBR | 200 | power80 | `~.` | rand | 0.744 |  | 0.95 | ok |
| SeqOneByOne:SPBR | 50 | power20 | `~.` | score | 0.138 | 0.94 | 0.9 | ok |
| SeqOneByOne:SPBR | 200 | power20 | `~.` | score | 0.186 | 0.964 | 0.938 | ok |
| SeqOneByOne:SPBR | 50 | power50 | `~.` | score | 0.354 | 0.928 | 0.9 | ok |
| SeqOneByOne:SPBR | 200 | power50 | `~.` | score | 0.488 | 0.96 | 0.938 | ok |
| SeqOneByOne:SPBR | 50 | power80 | `~.` | score | 0.616 | 0.906 | 0.9 | ok |
| SeqOneByOne:SPBR | 200 | power80 | `~.` | score | 0.756 | 0.952 | 0.938 | ok |
| SeqOneByOne:SPBR | 50 | power20 | `~.` | wald | 0.14 | 0.962 | 0.9 | ok |
| SeqOneByOne:SPBR | 200 | power20 | `~.` | wald | 0.184 | 0.958 | 0.938 | ok |
| SeqOneByOne:SPBR | 50 | power50 | `~.` | wald | 0.316 | 0.954 | 0.9 | ok |
| SeqOneByOne:SPBR | 200 | power50 | `~.` | wald | 0.48 | 0.958 | 0.938 | ok |
| SeqOneByOne:SPBR | 50 | power80 | `~.` | wald | 0.56 | 0.938 | 0.9 | ok |
| SeqOneByOne:SPBR | 200 | power80 | `~.` | wald | 0.746 | 0.958 | 0.938 | ok |
| SeqOneByOne:SPBR | 50 | power20 | `~1` | gradient | 0.15 | 0.944 | 0.9 | ok |
| SeqOneByOne:SPBR | 200 | power20 | `~1` | gradient | 0.146 | 0.958 | 0.938 | ok |
| SeqOneByOne:SPBR | 50 | power50 | `~1` | gradient | 0.38 | 0.938 | 0.9 | ok |
| SeqOneByOne:SPBR | 200 | power50 | `~1` | gradient | 0.402 | 0.962 | 0.938 | ok |
| SeqOneByOne:SPBR | 50 | power80 | `~1` | gradient | 0.612 | 0.934 | 0.9 | ok |
| SeqOneByOne:SPBR | 200 | power80 | `~1` | gradient | 0.678 | 0.958 | 0.938 | ok |
| SeqOneByOne:SPBR | 50 | power20 | `~1` | lik_ratio | 0.122 | 0.966 | 0.9 | ok |
| SeqOneByOne:SPBR | 200 | power20 | `~1` | lik_ratio | 0.138 | 0.958 | 0.938 | ok |
| SeqOneByOne:SPBR | 50 | power50 | `~1` | lik_ratio | 0.346 | 0.976 | 0.9 | ok |
| SeqOneByOne:SPBR | 200 | power50 | `~1` | lik_ratio | 0.386 | 0.96 | 0.938 | ok |
| SeqOneByOne:SPBR | 50 | power80 | `~1` | lik_ratio | 0.574 | 0.972 | 0.9 | ok |
| SeqOneByOne:SPBR | 200 | power80 | `~1` | lik_ratio | 0.666 | 0.966 | 0.938 | ok |
| SeqOneByOne:SPBR | 50 | power20 | `~1` | rand | 0.12 |  | 0.95 | ok |
| SeqOneByOne:SPBR | 200 | power20 | `~1` | rand | 0.144 |  | 0.95 | ok |
| SeqOneByOne:SPBR | 50 | power50 | `~1` | rand | 0.336 |  | 0.95 | ok |
| SeqOneByOne:SPBR | 200 | power50 | `~1` | rand | 0.38 |  | 0.95 | ok |
| SeqOneByOne:SPBR | 50 | power80 | `~1` | rand | 0.564 |  | 0.95 | ok |
| SeqOneByOne:SPBR | 200 | power80 | `~1` | rand | 0.67 |  | 0.95 | ok |
| SeqOneByOne:SPBR | 50 | power20 | `~1` | score | 0.114 | 0.954 | 0.9 | ok |
| SeqOneByOne:SPBR | 200 | power20 | `~1` | score | 0.138 | 0.96 | 0.938 | ok |
| SeqOneByOne:SPBR | 50 | power50 | `~1` | score | 0.338 | 0.956 | 0.9 | ok |
| SeqOneByOne:SPBR | 200 | power50 | `~1` | score | 0.384 | 0.962 | 0.938 | ok |
| SeqOneByOne:SPBR | 50 | power80 | `~1` | score | 0.56 | 0.964 | 0.9 | ok |
| SeqOneByOne:SPBR | 200 | power80 | `~1` | score | 0.664 | 0.964 | 0.938 | ok |
| SeqOneByOne:SPBR | 50 | power20 | `~1` | wald | 0.094 | 0.972 | 0.9 | ok |
| SeqOneByOne:SPBR | 200 | power20 | `~1` | wald | 0.134 | 0.964 | 0.938 | ok |
| SeqOneByOne:SPBR | 50 | power50 | `~1` | wald | 0.288 | 0.96 | 0.9 | ok |
| SeqOneByOne:SPBR | 200 | power50 | `~1` | wald | 0.382 | 0.964 | 0.938 | ok |
| SeqOneByOne:SPBR | 50 | power80 | `~1` | wald | 0.488 | 0.956 | 0.9 | ok |
| SeqOneByOne:SPBR | 200 | power80 | `~1` | wald | 0.658 | 0.968 | 0.938 | ok |
| SeqOneByOne:SPBR@0.2 | 50 | power20 | `~.` | gradient | 0.172 | 0.924 | 0.9 | ok |
| SeqOneByOne:SPBR@0.2 | 200 | power20 | `~.` | gradient | 0.186 | 0.922 | 0.9 | ok |
| SeqOneByOne:SPBR@0.2 | 50 | power50 | `~.` | gradient | 0.372 | 0.929 | 0.9 | ok |
| SeqOneByOne:SPBR@0.2 | 200 | power50 | `~.` | gradient | 0.358 | 0.918 | 0.95 | ok |
| SeqOneByOne:SPBR@0.2 | 50 | power80 | `~.` | gradient | 0.614 | 0.922 | 0.9 | ok |
| SeqOneByOne:SPBR@0.2 | 200 | power80 | `~.` | gradient | 0.606 | 0.918 | 0.95 | ok |
| SeqOneByOne:SPBR@0.2 | 50 | power20 | `~.` | lik_ratio | 0.124 | 0.964 | 0.9 | ok |
| SeqOneByOne:SPBR@0.2 | 200 | power20 | `~.` | lik_ratio | 0.172 | 0.93 | 0.9 | ok |
| SeqOneByOne:SPBR@0.2 | 50 | power50 | `~.` | lik_ratio | 0.294 | 0.957 | 0.9 | ok |
| SeqOneByOne:SPBR@0.2 | 200 | power50 | `~.` | lik_ratio | 0.364 | 0.936 | 0.9 | ok |
| SeqOneByOne:SPBR@0.2 | 50 | power80 | `~.` | lik_ratio | 0.522 | 0.965 | 0.9 | ok |
| SeqOneByOne:SPBR@0.2 | 200 | power80 | `~.` | lik_ratio | 0.59 | 0.934 | 0.9 | ok |
| SeqOneByOne:SPBR@0.2 | 50 | power20 | `~.` | rand | 0.098 |  | 0.95 | ok |
| SeqOneByOne:SPBR@0.2 | 200 | power20 | `~.` | rand | 0.168 |  | 0.95 | ok |
| SeqOneByOne:SPBR@0.2 | 50 | power50 | `~.` | rand | 0.242 |  | 0.95 | ok |
| SeqOneByOne:SPBR@0.2 | 200 | power50 | `~.` | rand | 0.332 |  | 0.95 | ok |
| SeqOneByOne:SPBR@0.2 | 50 | power80 | `~.` | rand | 0.444 |  | 0.95 | ok |
| SeqOneByOne:SPBR@0.2 | 200 | power80 | `~.` | rand | 0.558 |  | 0.95 | ok |
| SeqOneByOne:SPBR@0.2 | 50 | power20 | `~.` | score | 0.1 | 0.978 | 0.9 | ok |
| SeqOneByOne:SPBR@0.2 | 200 | power20 | `~.` | score | 0.17 | 0.932 | 0.9 | ok |
| SeqOneByOne:SPBR@0.2 | 50 | power50 | `~.` | score | 0.234 | 0.98 | 0.9 | ok |
| SeqOneByOne:SPBR@0.2 | 200 | power50 | `~.` | score | 0.354 | 0.94 | 0.9 | ok |
| SeqOneByOne:SPBR@0.2 | 50 | power80 | `~.` | score | 0.474 | 0.977 | 0.9 | ok |
| SeqOneByOne:SPBR@0.2 | 200 | power80 | `~.` | score | 0.576 | 0.93 | 0.9 | ok |
| SeqOneByOne:SPBR@0.2 | 50 | power20 | `~.` | wald | 0.096 | 0.952 | 0.9 | ok |
| SeqOneByOne:SPBR@0.2 | 200 | power20 | `~.` | wald | 0.16 | 0.936 | 0.9 | ok |
| SeqOneByOne:SPBR@0.2 | 50 | power50 | `~.` | wald | 0.206 | 0.94 | 0.9 | ok |
| SeqOneByOne:SPBR@0.2 | 200 | power50 | `~.` | wald | 0.32 | 0.938 | 0.9 | ok |
| SeqOneByOne:SPBR@0.2 | 50 | power80 | `~.` | wald | 0.374 | 0.932 | 0.9 | ok |
| SeqOneByOne:SPBR@0.2 | 200 | power80 | `~.` | wald | 0.524 | 0.944 | 0.9 | ok |
| SeqOneByOne:SPBR@0.2 | 50 | power20 | `~1` | gradient | 0.132 | 0.934 | 0.9 | ok |
| SeqOneByOne:SPBR@0.2 | 200 | power20 | `~1` | gradient | 0.138 | 0.94 | 0.9 | ok |
| SeqOneByOne:SPBR@0.2 | 50 | power50 | `~1` | gradient | 0.286 | 0.931 | 0.9 | ok |
| SeqOneByOne:SPBR@0.2 | 200 | power50 | `~1` | gradient | 0.318 | 0.95 | 0.9 | ok |
| SeqOneByOne:SPBR@0.2 | 50 | power80 | `~1` | gradient | 0.486 | 0.934 | 0.9 | ok |
| SeqOneByOne:SPBR@0.2 | 200 | power80 | `~1` | gradient | 0.528 | 0.946 | 0.9 | ok |
| SeqOneByOne:SPBR@0.2 | 50 | power20 | `~1` | lik_ratio | 0.134 | 0.972 | 0.9 | ok |
| SeqOneByOne:SPBR@0.2 | 200 | power20 | `~1` | lik_ratio | 0.146 | 0.942 | 0.9 | ok |
| SeqOneByOne:SPBR@0.2 | 50 | power50 | `~1` | lik_ratio | 0.274 | 0.97 | 0.9 | ok |
| SeqOneByOne:SPBR@0.2 | 200 | power50 | `~1` | lik_ratio | 0.34 | 0.956 | 0.9 | ok |
| SeqOneByOne:SPBR@0.2 | 50 | power80 | `~1` | lik_ratio | 0.482 | 0.955 | 0.9 | ok |
| SeqOneByOne:SPBR@0.2 | 200 | power80 | `~1` | lik_ratio | 0.536 | 0.962 | 0.9 | ok |
| SeqOneByOne:SPBR@0.2 | 50 | power20 | `~1` | rand | 0.092 |  | 0.95 | ok |
| SeqOneByOne:SPBR@0.2 | 200 | power20 | `~1` | rand | 0.12 |  | 0.95 | ok |
| SeqOneByOne:SPBR@0.2 | 50 | power50 | `~1` | rand | 0.19 |  | 0.95 | ok |
| SeqOneByOne:SPBR@0.2 | 200 | power50 | `~1` | rand | 0.294 |  | 0.95 | ok |
| SeqOneByOne:SPBR@0.2 | 50 | power80 | `~1` | rand | 0.38 |  | 0.95 | ok |
| SeqOneByOne:SPBR@0.2 | 200 | power80 | `~1` | rand | 0.484 |  | 0.95 | ok |
| SeqOneByOne:SPBR@0.2 | 50 | power20 | `~1` | score | 0.122 | 0.99 | 0.9 | ok |
| SeqOneByOne:SPBR@0.2 | 200 | power20 | `~1` | score | 0.134 | 0.95 | 0.9 | ok |
| SeqOneByOne:SPBR@0.2 | 50 | power50 | `~1` | score | 0.248 | 0.992 | 0.9 | ok |
| SeqOneByOne:SPBR@0.2 | 200 | power50 | `~1` | score | 0.316 | 0.958 | 0.9 | ok |
| SeqOneByOne:SPBR@0.2 | 50 | power80 | `~1` | score | 0.428 | 0.981 | 0.9 | ok |
| SeqOneByOne:SPBR@0.2 | 200 | power80 | `~1` | score | 0.516 | 0.952 | 0.9 | ok |
| SeqOneByOne:SPBR@0.2 | 50 | power20 | `~1` | wald | 0.08 | 0.962 | 0.9 | ok |
| SeqOneByOne:SPBR@0.2 | 200 | power20 | `~1` | wald | 0.106 | 0.952 | 0.9 | ok |
| SeqOneByOne:SPBR@0.2 | 50 | power50 | `~1` | wald | 0.166 | 0.946 | 0.9 | ok |
| SeqOneByOne:SPBR@0.2 | 200 | power50 | `~1` | wald | 0.26 | 0.948 | 0.9 | ok |
| SeqOneByOne:SPBR@0.2 | 50 | power80 | `~1` | wald | 0.26 | 0.932 | 0.9 | ok |
| SeqOneByOne:SPBR@0.2 | 200 | power80 | `~1` | wald | 0.454 | 0.958 | 0.9 | ok |
| SeqOneByOne:Urn | 50 | power20 | `~.` | gradient | 0.246 | 0.91 | 0.9 | ok |
| SeqOneByOne:Urn | 200 | power20 | `~.` | gradient | 0.16 | 0.958 | 0.938 | ok |
| SeqOneByOne:Urn | 50 | power50 | `~.` | gradient | 0.462 | 0.884 | 0.9 | ok |
| SeqOneByOne:Urn | 200 | power50 | `~.` | gradient | 0.458 | 0.958 | 0.938 | ok |
| SeqOneByOne:Urn | 50 | power80 | `~.` | gradient | 0.74 | 0.876 | 0.9 | ok |
| SeqOneByOne:Urn | 200 | power80 | `~.` | gradient | 0.758 | 0.954 | 0.938 | ok |
| SeqOneByOne:Urn | 50 | power20 | `~.` | lik_ratio | 0.2 | 0.93 | 0.9 | ok |
| SeqOneByOne:Urn | 200 | power20 | `~.` | lik_ratio | 0.148 | 0.962 | 0.938 | ok |
| SeqOneByOne:Urn | 50 | power50 | `~.` | lik_ratio | 0.384 | 0.916 | 0.9 | ok |
| SeqOneByOne:Urn | 200 | power50 | `~.` | lik_ratio | 0.426 | 0.966 | 0.938 | ok |
| SeqOneByOne:Urn | 50 | power80 | `~.` | lik_ratio | 0.644 | 0.918 | 0.9 | ok |
| SeqOneByOne:Urn | 200 | power80 | `~.` | lik_ratio | 0.74 | 0.952 | 0.938 | ok |
| SeqOneByOne:Urn | 50 | power20 | `~.` | rand | 0.194 |  | 0.95 | ok |
| SeqOneByOne:Urn | 200 | power20 | `~.` | rand | 0.144 |  | 0.95 | ok |
| SeqOneByOne:Urn | 50 | power50 | `~.` | rand | 0.384 |  | 0.95 | ok |
| SeqOneByOne:Urn | 200 | power50 | `~.` | rand | 0.418 |  | 0.95 | ok |
| SeqOneByOne:Urn | 50 | power80 | `~.` | rand | 0.65 |  | 0.95 | ok |
| SeqOneByOne:Urn | 200 | power80 | `~.` | rand | 0.736 |  | 0.95 | ok |
| SeqOneByOne:Urn | 50 | power20 | `~.` | score | 0.182 | 0.93 | 0.9 | ok |
| SeqOneByOne:Urn | 200 | power20 | `~.` | score | 0.146 | 0.962 | 0.938 | ok |
| SeqOneByOne:Urn | 50 | power50 | `~.` | score | 0.364 | 0.904 | 0.9 | ok |
| SeqOneByOne:Urn | 200 | power50 | `~.` | score | 0.422 | 0.964 | 0.938 | ok |
| SeqOneByOne:Urn | 50 | power80 | `~.` | score | 0.62 | 0.888 | 0.9 | ok |
| SeqOneByOne:Urn | 200 | power80 | `~.` | score | 0.736 | 0.962 | 0.938 | ok |
| SeqOneByOne:Urn | 50 | power20 | `~.` | wald | 0.17 | 0.956 | 0.9 | ok |
| SeqOneByOne:Urn | 200 | power20 | `~.` | wald | 0.138 | 0.966 | 0.938 | ok |
| SeqOneByOne:Urn | 50 | power50 | `~.` | wald | 0.322 | 0.93 | 0.9 | ok |
| SeqOneByOne:Urn | 200 | power50 | `~.` | wald | 0.41 | 0.964 | 0.938 | ok |
| SeqOneByOne:Urn | 50 | power80 | `~.` | wald | 0.542 | 0.936 | 0.9 | ok |
| SeqOneByOne:Urn | 200 | power80 | `~.` | wald | 0.728 | 0.966 | 0.938 | ok |
| SeqOneByOne:Urn | 50 | power20 | `~1` | gradient | 0.19 | 0.934 | 0.9 | ok |
| SeqOneByOne:Urn | 200 | power20 | `~1` | gradient | 0.152 | 0.96 | 0.938 | ok |
| SeqOneByOne:Urn | 50 | power50 | `~1` | gradient | 0.382 | 0.934 | 0.9 | ok |
| SeqOneByOne:Urn | 200 | power50 | `~1` | gradient | 0.372 | 0.96 | 0.938 | ok |
| SeqOneByOne:Urn | 50 | power80 | `~1` | gradient | 0.648 | 0.928 | 0.9 | ok |
| SeqOneByOne:Urn | 200 | power80 | `~1` | gradient | 0.64 | 0.952 | 0.938 | ok |
| SeqOneByOne:Urn | 50 | power20 | `~1` | lik_ratio | 0.16 | 0.952 | 0.9 | ok |
| SeqOneByOne:Urn | 200 | power20 | `~1` | lik_ratio | 0.144 | 0.96 | 0.938 | ok |
| SeqOneByOne:Urn | 50 | power50 | `~1` | lik_ratio | 0.344 | 0.956 | 0.9 | ok |
| SeqOneByOne:Urn | 200 | power50 | `~1` | lik_ratio | 0.362 | 0.958 | 0.938 | ok |
| SeqOneByOne:Urn | 50 | power80 | `~1` | lik_ratio | 0.588 | 0.964 | 0.9 | ok |
| SeqOneByOne:Urn | 200 | power80 | `~1` | lik_ratio | 0.63 | 0.956 | 0.938 | ok |
| SeqOneByOne:Urn | 50 | power20 | `~1` | rand | 0.16 |  | 0.95 | ok |
| SeqOneByOne:Urn | 200 | power20 | `~1` | rand | 0.134 |  | 0.95 | ok |
| SeqOneByOne:Urn | 50 | power50 | `~1` | rand | 0.34 |  | 0.95 | ok |
| SeqOneByOne:Urn | 200 | power50 | `~1` | rand | 0.338 |  | 0.95 | ok |
| SeqOneByOne:Urn | 50 | power80 | `~1` | rand | 0.598 |  | 0.95 | ok |
| SeqOneByOne:Urn | 200 | power80 | `~1` | rand | 0.612 |  | 0.95 | ok |
| SeqOneByOne:Urn | 50 | power20 | `~1` | score | 0.154 | 0.942 | 0.9 | ok |
| SeqOneByOne:Urn | 200 | power20 | `~1` | score | 0.142 | 0.964 | 0.938 | ok |
| SeqOneByOne:Urn | 50 | power50 | `~1` | score | 0.334 | 0.948 | 0.9 | ok |
| SeqOneByOne:Urn | 200 | power50 | `~1` | score | 0.358 | 0.964 | 0.938 | ok |
| SeqOneByOne:Urn | 50 | power80 | `~1` | score | 0.572 | 0.958 | 0.9 | ok |
| SeqOneByOne:Urn | 200 | power80 | `~1` | score | 0.628 | 0.956 | 0.938 | ok |
| SeqOneByOne:Urn | 50 | power20 | `~1` | wald | 0.148 | 0.952 | 0.9 | ok |
| SeqOneByOne:Urn | 200 | power20 | `~1` | wald | 0.14 | 0.962 | 0.938 | ok |
| SeqOneByOne:Urn | 50 | power50 | `~1` | wald | 0.304 | 0.952 | 0.9 | ok |
| SeqOneByOne:Urn | 200 | power50 | `~1` | wald | 0.348 | 0.966 | 0.938 | ok |
| SeqOneByOne:Urn | 50 | power80 | `~1` | wald | 0.52 | 0.962 | 0.9 | ok |
| SeqOneByOne:Urn | 200 | power80 | `~1` | wald | 0.624 | 0.96 | 0.938 | ok |

[← Campaign 2026-12-16-07f89a8a summary](README.md)
