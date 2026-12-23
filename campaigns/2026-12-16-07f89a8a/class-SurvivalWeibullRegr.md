[← Campaign 2026-12-16-07f89a8a summary](README.md)

# Class SurvivalWeibullRegr

Part of the [Classes index](classes.md). Response type: survival. Status: null effect complete, power effects complete. Verdict: **fail** (8 flagged test(s): 4 failing, 0 pending, 4 cleared).

<picture><source media="(prefers-color-scheme: dark)" srcset="figures/class-SurvivalWeibullRegr-dark.png"><img alt="SurvivalWeibullRegr convergence of the error with n" src="figures/class-SurvivalWeibullRegr.png"></picture>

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
| Fixed:Bernoulli | 50 | `~.` | gradient | 0.066 | 0.934 | 0.00074 | 0.1 | 0.9 | ok |
| Fixed:Bernoulli | 200 | `~.` | gradient | 0.055 | 0.945 | 0.025 | 0.0625 | 0.938 | ok |
| Fixed:Bernoulli | 1000 | `~.` | gradient | 0.049 | 0.951 | -0.0079 | 0.0525 | 0.948 | ok |
| Fixed:Bernoulli | 50 | `~.` | lik_ratio | 0.034 | 0.926 | 0.00074 | 0.1 | 0.9 | ok |
| Fixed:Bernoulli | 200 | `~.` | lik_ratio | 0.056 | 0.944 | 0.025 | 0.0625 | 0.938 | ok |
| Fixed:Bernoulli | 1000 | `~.` | lik_ratio | 0.05 | 0.95 | -0.0079 | 0.0525 | 0.948 | ok |
| Fixed:Bernoulli | 50 | `~.` | rand | 0.05 |  | 0.00074 | 0.05 | 0.95 | ok |
| Fixed:Bernoulli | 200 | `~.` | rand | 0.043 |  | 0.025 | 0.05 | 0.95 | ok |
| Fixed:Bernoulli | 1000 | `~.` | rand | 0.046 |  | -0.0079 | 0.05 | 0.95 | ok |
| Fixed:Bernoulli | 50 | `~.` | score | 0.06 | 0.94 | 0.00074 | 0.1 | 0.9 | ok |
| Fixed:Bernoulli | 200 | `~.` | score | 0.065 | 0.935 | 0.025 | 0.0625 | 0.938 | ok |
| Fixed:Bernoulli | 1000 | `~.` | score | 0.052 | 0.948 | -0.0079 | 0.0525 | 0.948 | ok |
| Fixed:Bernoulli | 50 | `~.` | wald | 0.075 | 0.925 | 0.00074 | 0.1 | 0.9 | ok |
| Fixed:Bernoulli | 200 | `~.` | wald | 0.06 | 0.94 | 0.025 | 0.0625 | 0.938 | ok |
| Fixed:Bernoulli | 1000 | `~.` | wald | 0.051 | 0.949 | -0.0079 | 0.0525 | 0.948 | ok |
| Fixed:Bernoulli | 50 | `~1` | gradient | 0.054 | 0.946 | 0.0084 | 0.1 | 0.9 | ok |
| Fixed:Bernoulli | 200 | `~1` | gradient | 0.07 | 0.93 | 0.0089 | 0.0625 | 0.938 | ok |
| Fixed:Bernoulli | 1000 | `~1` | gradient | 0.081 | 0.919 | 0.017 | 0.05 | 0.95 | ok |
| Fixed:Bernoulli | 50 | `~1` | lik_ratio | 0.037 | 0.943 | 0.0084 | 0.1 | 0.9 | ok |
| Fixed:Bernoulli | 200 | `~1` | lik_ratio | 0.055 | 0.945 | 0.0089 | 0.0625 | 0.938 | ok |
| Fixed:Bernoulli | 1000 | `~1` | lik_ratio | 0.059 | 0.941 | 0.017 | 0.0525 | 0.948 | ok |
| Fixed:Bernoulli | 50 | `~1` | rand | 0.035 |  | 0.0084 | 0.05 | 0.95 | ok |
| Fixed:Bernoulli | 200 | `~1` | rand | 0.042 |  | 0.0089 | 0.05 | 0.95 | ok |
| Fixed:Bernoulli | 1000 | `~1` | rand | 0.057 |  | 0.017 | 0.05 | 0.95 | ok |
| Fixed:Bernoulli | 50 | `~1` | score | 0.071 | 0.929 | 0.0084 | 0.1 | 0.9 | ok |
| Fixed:Bernoulli | 200 | `~1` | score | 0.062 | 0.938 | 0.0089 | 0.0625 | 0.938 | ok |
| Fixed:Bernoulli | 1000 | `~1` | score | 0.061 | 0.939 | 0.017 | 0.0525 | 0.948 | ok |
| Fixed:Bernoulli | 50 | `~1` | wald | 0.054 | 0.946 | 0.0084 | 0.1 | 0.9 | ok |
| Fixed:Bernoulli | 200 | `~1` | wald | 0.048 | 0.952 | 0.0089 | 0.0625 | 0.938 | ok |
| Fixed:Bernoulli | 1000 | `~1` | wald | 0.056 | 0.944 | 0.017 | 0.0525 | 0.948 | ok |
| Fixed:Bernoulli@0.2 | 50 | `~.` | gradient | 0.0641 | 0.936 | -0.059 | 0.1 | 0.9 | ok |
| Fixed:Bernoulli@0.2 | 200 | `~.` | gradient | 0.042 | 0.958 | -0.072 | 0.0625 | 0.938 | ok |
| Fixed:Bernoulli@0.2 | 1000 | `~.` | gradient | 0.044 | 0.956 | 0.0077 | 0.0525 | 0.948 | ok |
| Fixed:Bernoulli@0.2 | 50 | `~.` | lik_ratio | 0.02 | 0.92 | -0.059 | 0.1 | 0.9 | ok |
| Fixed:Bernoulli@0.2 | 200 | `~.` | lik_ratio | 0.036 | 0.964 | -0.072 | 0.0625 | 0.938 | ok |
| Fixed:Bernoulli@0.2 | 1000 | `~.` | lik_ratio | 0.041 | 0.959 | 0.0077 | 0.0525 | 0.948 | ok |
| Fixed:Bernoulli@0.2 | 50 | `~.` | rand | 0.043 |  | -0.059 | 0.05 | 0.95 | ok |
| Fixed:Bernoulli@0.2 | 200 | `~.` | rand | 0.037 |  | -0.072 | 0.05 | 0.95 | ok |
| Fixed:Bernoulli@0.2 | 1000 | `~.` | rand | 0.044 |  | 0.0077 | 0.05 | 0.95 | ok |
| Fixed:Bernoulli@0.2 | 50 | `~.` | score | 0.053 | 0.947 | -0.059 | 0.1 | 0.9 | ok |
| Fixed:Bernoulli@0.2 | 200 | `~.` | score | 0.048 | 0.952 | -0.072 | 0.0625 | 0.938 | ok |
| Fixed:Bernoulli@0.2 | 1000 | `~.` | score | 0.044 | 0.956 | 0.0077 | 0.0525 | 0.948 | ok |
| Fixed:Bernoulli@0.2 | 50 | `~.` | wald | 0.0781 | 0.922 | -0.059 | 0.1 | 0.9 | ok |
| Fixed:Bernoulli@0.2 | 200 | `~.` | wald | 0.046 | 0.954 | -0.072 | 0.0625 | 0.938 | ok |
| Fixed:Bernoulli@0.2 | 1000 | `~.` | wald | 0.044 | 0.956 | 0.0077 | 0.0525 | 0.948 | ok |
| Fixed:Bernoulli@0.2 | 50 | `~1` | gradient | 0.0661 | 0.934 | -0.06 | 0.1 | 0.9 | ok |
| Fixed:Bernoulli@0.2 | 200 | `~1` | gradient | 0.049 | 0.951 | -0.058 | 0.0625 | 0.938 | ok |
| Fixed:Bernoulli@0.2 | 1000 | `~1` | gradient | 0.072 | 0.928 | 0.026 | 0.0525 | 0.948 | ok |
| Fixed:Bernoulli@0.2 | 50 | `~1` | lik_ratio | 0.018 | 0.922 | -0.06 | 0.1 | 0.9 | ok |
| Fixed:Bernoulli@0.2 | 200 | `~1` | lik_ratio | 0.04 | 0.96 | -0.058 | 0.0625 | 0.938 | ok |
| Fixed:Bernoulli@0.2 | 1000 | `~1` | lik_ratio | 0.056 | 0.944 | 0.026 | 0.0525 | 0.948 | ok |
| Fixed:Bernoulli@0.2 | 50 | `~1` | rand | 0.043 |  | -0.06 | 0.05 | 0.95 | ok |
| Fixed:Bernoulli@0.2 | 200 | `~1` | rand | 0.032 |  | -0.058 | 0.05 | 0.95 | ok |
| Fixed:Bernoulli@0.2 | 1000 | `~1` | rand | 0.05 |  | 0.026 | 0.05 | 0.95 | ok |
| Fixed:Bernoulli@0.2 | 50 | `~1` | score | 0.063 | 0.931 | -0.06 | 0.1 | 0.9 | ok |
| Fixed:Bernoulli@0.2 | 200 | `~1` | score | 0.046 | 0.954 | -0.058 | 0.0625 | 0.938 | ok |
| Fixed:Bernoulli@0.2 | 1000 | `~1` | score | 0.056 | 0.944 | 0.026 | 0.0525 | 0.948 | ok |
| Fixed:Bernoulli@0.2 | 50 | `~1` | wald | 0.0921 | 0.908 | -0.06 | 0.1 | 0.9 | ok |
| Fixed:Bernoulli@0.2 | 200 | `~1` | wald | 0.043 | 0.957 | -0.058 | 0.0625 | 0.938 | ok |
| Fixed:Bernoulli@0.2 | 1000 | `~1` | wald | 0.058 | 0.942 | 0.026 | 0.0525 | 0.948 | ok |
| Fixed:BinaryMatch | 50 | `~.` | gradient | 0.066 | 0.934 | -0.039 | 0.1 | 0.9 | ok |
| Fixed:BinaryMatch | 200 | `~.` | gradient | 0.058 | 0.942 | -0.012 | 0.0625 | 0.938 | ok |
| Fixed:BinaryMatch | 1000 | `~.` | gradient | 0.039 | 0.961 | 0.052 | 0.0525 | 0.948 | ok |
| Fixed:BinaryMatch | 50 | `~.` | lik_ratio | 0.029 | 0.93 | -0.039 | 0.1 | 0.9 | ok |
| Fixed:BinaryMatch | 200 | `~.` | lik_ratio | 0.066 | 0.934 | -0.012 | 0.0625 | 0.938 | ok |
| Fixed:BinaryMatch | 1000 | `~.` | lik_ratio | 0.039 | 0.961 | 0.052 | 0.0525 | 0.948 | ok |
| Fixed:BinaryMatch | 50 | `~.` | rand | 0.046 |  | -0.039 | 0.05 | 0.95 | ok |
| Fixed:BinaryMatch | 200 | `~.` | rand | 0.051 |  | -0.012 | 0.05 | 0.95 | ok |
| Fixed:BinaryMatch | 1000 | `~.` | rand | 0.034 |  | 0.052 | 0.05 | 0.95 | ok |
| Fixed:BinaryMatch | 50 | `~.` | score | 0.063 | 0.937 | -0.039 | 0.1 | 0.9 | ok |
| Fixed:BinaryMatch | 200 | `~.` | score | 0.072 | 0.928 | -0.012 | 0.0625 | 0.938 | ok |
| Fixed:BinaryMatch | 1000 | `~.` | score | 0.04 | 0.96 | 0.052 | 0.0525 | 0.948 | ok |
| Fixed:BinaryMatch | 50 | `~.` | wald | 0.052 | 0.948 | -0.039 | 0.1 | 0.9 | ok |
| Fixed:BinaryMatch | 200 | `~.` | wald | 0.06 | 0.94 | -0.012 | 0.0625 | 0.938 | ok |
| Fixed:BinaryMatch | 1000 | `~.` | wald | 0.038 | 0.962 | 0.052 | 0.0525 | 0.948 | ok |
| Fixed:BinaryMatch | 50 | `~1` | gradient | 0.031 | 0.969 | -0.032 | 0.1 | 0.9 | ok |
| Fixed:BinaryMatch | 200 | `~1` | gradient | 0.034 | 0.966 | 0.014 | 0.0625 | 0.938 | ok |
| Fixed:BinaryMatch | 1000 | `~1` | gradient | 0.017 | 0.983 | 0.066 | 0.0525 | 0.948 | ok |
| Fixed:BinaryMatch | 50 | `~1` | lik_ratio | 0.027 | 0.962 | -0.032 | 0.1 | 0.9 | ok |
| Fixed:BinaryMatch | 200 | `~1` | lik_ratio | 0.028 | 0.972 | 0.014 | 0.0625 | 0.938 | ok |
| Fixed:BinaryMatch | 1000 | `~1` | lik_ratio | 0.009 | 0.991 | 0.066 | 0.0525 | 0.948 | ok |
| Fixed:BinaryMatch | 50 | `~1` | rand | 0.036 |  | -0.032 | 0.05 | 0.95 | ok |
| Fixed:BinaryMatch | 200 | `~1` | rand | 0.048 |  | 0.014 | 0.05 | 0.95 | ok |
| Fixed:BinaryMatch | 1000 | `~1` | rand | 0.028 |  | 0.066 | 0.05 | 0.95 | ok |
| Fixed:BinaryMatch | 50 | `~1` | score | 0.043 | 0.957 | -0.032 | 0.1 | 0.9 | ok |
| Fixed:BinaryMatch | 200 | `~1` | score | 0.03 | 0.97 | 0.014 | 0.0625 | 0.938 | ok |
| Fixed:BinaryMatch | 1000 | `~1` | score | 0.01 | 0.99 | 0.066 | 0.0525 | 0.948 | ok |
| Fixed:BinaryMatch | 50 | `~1` | wald | 0.045 | 0.955 | -0.032 | 0.1 | 0.9 | ok |
| Fixed:BinaryMatch | 200 | `~1` | wald | 0.051 | 0.949 | 0.014 | 0.0625 | 0.938 | ok |
| Fixed:BinaryMatch | 1000 | `~1` | wald | 0.034 | 0.966 | 0.066 | 0.0525 | 0.948 | ok |
| Fixed:Blocking | 50 | `~.` | gradient | 0.062 | 0.938 | -0.0083 | 0.1 | 0.9 | ok |
| Fixed:Blocking | 200 | `~.` | gradient | 0.055 | 0.945 | 0.053 | 0.0625 | 0.938 | ok |
| Fixed:Blocking | 1000 | `~.` | gradient | 0.061 | 0.939 | 0.041 | 0.0525 | 0.948 | ok |
| Fixed:Blocking | 50 | `~.` | lik_ratio | 0.023 | 0.942 | -0.0083 | 0.1 | 0.9 | ok |
| Fixed:Blocking | 200 | `~.` | lik_ratio | 0.05 | 0.95 | 0.053 | 0.0625 | 0.938 | ok |
| Fixed:Blocking | 1000 | `~.` | lik_ratio | 0.062 | 0.938 | 0.041 | 0.0525 | 0.948 | ok |
| Fixed:Blocking | 50 | `~.` | rand | 0.037 |  | -0.0083 | 0.05 | 0.95 | ok |
| Fixed:Blocking | 200 | `~.` | rand | 0.038 |  | 0.053 | 0.05 | 0.95 | ok |
| Fixed:Blocking | 1000 | `~.` | rand | 0.048 |  | 0.041 | 0.05 | 0.95 | ok |
| Fixed:Blocking | 50 | `~.` | score | 0.05 | 0.949 | -0.0083 | 0.1 | 0.9 | ok |
| Fixed:Blocking | 200 | `~.` | score | 0.058 | 0.942 | 0.053 | 0.0625 | 0.938 | ok |
| Fixed:Blocking | 1000 | `~.` | score | 0.063 | 0.937 | 0.041 | 0.0525 | 0.948 | ok |
| Fixed:Blocking | 50 | `~.` | wald | 0.068 | 0.932 | -0.0083 | 0.1 | 0.9 | ok |
| Fixed:Blocking | 200 | `~.` | wald | 0.057 | 0.943 | 0.053 | 0.0625 | 0.938 | ok |
| Fixed:Blocking | 1000 | `~.` | wald | 0.061 | 0.939 | 0.041 | 0.0525 | 0.948 | ok |
| Fixed:Blocking | 50 | `~1` | gradient | 0.06 | 0.94 | 0.015 | 0.1 | 0.9 | ok |
| Fixed:Blocking | 200 | `~1` | gradient | 0.041 | 0.959 | 0.071 | 0.0625 | 0.938 | ok |
| Fixed:Blocking | 1000 | `~1` | gradient | 0.073 | 0.927 | 0.021 | 0.0525 | 0.948 | ok |
| Fixed:Blocking | 50 | `~1` | lik_ratio | 0.04 | 0.937 | 0.015 | 0.1 | 0.9 | ok |
| Fixed:Blocking | 200 | `~1` | lik_ratio | 0.035 | 0.965 | 0.071 | 0.0625 | 0.938 | ok |
| Fixed:Blocking | 1000 | `~1` | lik_ratio | 0.058 | 0.942 | 0.021 | 0.0525 | 0.948 | ok |
| Fixed:Blocking | 50 | `~1` | rand | 0.042 |  | 0.015 | 0.05 | 0.95 | ok |
| Fixed:Blocking | 200 | `~1` | rand | 0.03 |  | 0.071 | 0.05 | 0.95 | ok |
| Fixed:Blocking | 1000 | `~1` | rand | 0.059 |  | 0.021 | 0.05 | 0.95 | ok |
| Fixed:Blocking | 50 | `~1` | score | 0.078 | 0.922 | 0.015 | 0.1 | 0.9 | ok |
| Fixed:Blocking | 200 | `~1` | score | 0.041 | 0.959 | 0.071 | 0.0625 | 0.938 | ok |
| Fixed:Blocking | 1000 | `~1` | score | 0.059 | 0.941 | 0.021 | 0.0525 | 0.948 | ok |
| Fixed:Blocking | 50 | `~1` | wald | 0.058 | 0.942 | 0.015 | 0.1 | 0.9 | ok |
| Fixed:Blocking | 200 | `~1` | wald | 0.032 | 0.968 | 0.071 | 0.0625 | 0.938 | ok |
| Fixed:Blocking | 1000 | `~1` | wald | 0.055 | 0.945 | 0.021 | 0.0525 | 0.948 | ok |
| Fixed:Blocking@0.2 | 50 | `~.` | gradient | 0.087 | 0.913 | -0.027 | 0.1 | 0.9 | ok |
| Fixed:Blocking@0.2 | 200 | `~.` | gradient | 0.05 | 0.95 | 0.0015 | 0.0625 | 0.938 | ok |
| Fixed:Blocking@0.2 | 1000 | `~.` | gradient | 0.048 | 0.952 | 0.043 | 0.0525 | 0.948 | ok |
| Fixed:Blocking@0.2 | 50 | `~.` | lik_ratio | 0.032 | 0.893 | -0.027 | 0.1 | 0.9 | ok |
| Fixed:Blocking@0.2 | 200 | `~.` | lik_ratio | 0.047 | 0.953 | 0.0015 | 0.0625 | 0.938 | ok |
| Fixed:Blocking@0.2 | 1000 | `~.` | lik_ratio | 0.045 | 0.955 | 0.043 | 0.0525 | 0.948 | ok |
| Fixed:Blocking@0.2 | 50 | `~.` | rand | 0.055 |  | -0.027 | 0.05 | 0.95 | ok |
| Fixed:Blocking@0.2 | 200 | `~.` | rand | 0.04 |  | 0.0015 | 0.05 | 0.95 | ok |
| Fixed:Blocking@0.2 | 1000 | `~.` | rand | 0.044 |  | 0.043 | 0.05 | 0.95 | ok |
| Fixed:Blocking@0.2 | 50 | `~.` | score | 0.076 | 0.925 | -0.027 | 0.1 | 0.9 | ok |
| Fixed:Blocking@0.2 | 200 | `~.` | score | 0.053 | 0.947 | 0.0015 | 0.0625 | 0.938 | ok |
| Fixed:Blocking@0.2 | 1000 | `~.` | score | 0.05 | 0.95 | 0.043 | 0.0525 | 0.948 | ok |
| Fixed:Blocking@0.2 | 50 | `~.` | wald | 0.114 | 0.886 | -0.027 | 0.1 | 0.9 | ok |
| Fixed:Blocking@0.2 | 200 | `~.` | wald | 0.059 | 0.941 | 0.0015 | 0.0625 | 0.938 | ok |
| Fixed:Blocking@0.2 | 1000 | `~.` | wald | 0.048 | 0.952 | 0.043 | 0.0525 | 0.948 | ok |
| Fixed:Blocking@0.2 | 50 | `~1` | gradient | 0.066 | 0.934 | -0.017 | 0.1 | 0.9 | ok |
| Fixed:Blocking@0.2 | 200 | `~1` | gradient | 0.068 | 0.932 | -0.00097 | 0.0625 | 0.938 | ok |
| Fixed:Blocking@0.2 | 1000 | `~1` | gradient | 0.061 | 0.939 | 0.0021 | 0.05 | 0.95 | ok |
| Fixed:Blocking@0.2 | 50 | `~1` | lik_ratio | 0.032 | 0.906 | -0.017 | 0.1 | 0.9 | ok |
| Fixed:Blocking@0.2 | 200 | `~1` | lik_ratio | 0.047 | 0.953 | -0.00097 | 0.0625 | 0.938 | ok |
| Fixed:Blocking@0.2 | 1000 | `~1` | lik_ratio | 0.046 | 0.954 | 0.0021 | 0.0525 | 0.948 | ok |
| Fixed:Blocking@0.2 | 50 | `~1` | rand | 0.057 |  | -0.017 | 0.05 | 0.95 | ok |
| Fixed:Blocking@0.2 | 200 | `~1` | rand | 0.043 |  | -0.00097 | 0.05 | 0.95 | ok |
| Fixed:Blocking@0.2 | 1000 | `~1` | rand | 0.045 |  | 0.0021 | 0.05 | 0.95 | ok |
| Fixed:Blocking@0.2 | 50 | `~1` | score | 0.08 | 0.918 | -0.017 | 0.1 | 0.9 | ok |
| Fixed:Blocking@0.2 | 200 | `~1` | score | 0.054 | 0.946 | -0.00097 | 0.0625 | 0.938 | ok |
| Fixed:Blocking@0.2 | 1000 | `~1` | score | 0.047 | 0.953 | 0.0021 | 0.0525 | 0.948 | ok |
| Fixed:Blocking@0.2 | 50 | `~1` | wald | 0.105 | 0.895 | -0.017 | 0.1 | 0.9 | ok |
| Fixed:Blocking@0.2 | 200 | `~1` | wald | 0.058 | 0.942 | -0.00097 | 0.0625 | 0.938 | ok |
| Fixed:Blocking@0.2 | 1000 | `~1` | wald | 0.045 | 0.955 | 0.0021 | 0.0525 | 0.948 | ok |
| Fixed:Greedy | 50 | `~.` | gradient | 0.069 | 0.931 | -0.0014 | 0.1 | 0.9 | ok |
| Fixed:Greedy | 200 | `~.` | gradient | 0.065 | 0.935 | -0.011 | 0.0625 | 0.938 | ok |
| Fixed:Greedy | 1000 | `~.` | gradient | 0.065 | 0.935 | -0.057 | 0.05 | 0.95 | ok |
| Fixed:Greedy | 50 | `~.` | lik_ratio | 0.03 | 0.93 | -0.0014 | 0.1 | 0.9 | ok |
| Fixed:Greedy | 200 | `~.` | lik_ratio | 0.067 | 0.933 | -0.011 | 0.0625 | 0.938 | ok |
| Fixed:Greedy | 1000 | `~.` | lik_ratio | 0.065 | 0.935 | -0.057 | 0.0525 | 0.95 | ok |
| Fixed:Greedy | 50 | `~.` | rand | 0.042 |  | -0.0014 | 0.05 | 0.95 | ok |
| Fixed:Greedy | 200 | `~.` | rand | 0.064 |  | -0.011 | 0.05 | 0.95 | ok |
| Fixed:Greedy | 1000 | `~.` | rand | 0.064 |  | -0.057 | 0.05 | 0.95 | ok |
| Fixed:Greedy | 50 | `~.` | score | 0.076 | 0.924 | -0.0014 | 0.1 | 0.9 | ok |
| Fixed:Greedy | 200 | `~.` | score | 0.075 | 0.925 | -0.011 | 0.0625 | 0.938 | ok |
| Fixed:Greedy | 1000 | `~.` | score | 0.067 | 0.933 | -0.057 | 0.05 | 0.95 | ok |
| Fixed:Greedy | 50 | `~.` | wald | 0.074 | 0.926 | -0.0014 | 0.1 | 0.9 | ok |
| Fixed:Greedy | 200 | `~.` | wald | 0.074 | 0.926 | -0.011 | 0.0625 | 0.938 | ok |
| Fixed:Greedy | 1000 | `~.` | wald | 0.065 | 0.935 | -0.057 | 0.05 | 0.95 | ok |
| Fixed:Greedy | 50 | `~1` | gradient | 0.038 | 0.962 | 0.03 | 0.1 | 0.9 | ok |
| Fixed:Greedy | 200 | `~1` | gradient | 0.043 | 0.957 | -0.0039 | 0.0625 | 0.938 | ok |
| Fixed:Greedy | 1000 | `~1` | gradient | 0.033 | 0.967 | -0.073 | 0.0525 | 0.948 | ok |
| Fixed:Greedy | 50 | `~1` | lik_ratio | 0.02 | 0.962 | 0.03 | 0.1 | 0.9 | ok |
| Fixed:Greedy | 200 | `~1` | lik_ratio | 0.027 | 0.973 | -0.0039 | 0.0625 | 0.938 | ok |
| Fixed:Greedy | 1000 | `~1` | lik_ratio | 0.021 | 0.979 | -0.073 | 0.0525 | 0.948 | ok |
| Fixed:Greedy | 50 | `~1` | rand | 0.049 |  | 0.03 | 0.05 | 0.95 | ok |
| Fixed:Greedy | 200 | `~1` | rand | 0.06 |  | -0.0039 | 0.05 | 0.95 | ok |
| Fixed:Greedy | 1000 | `~1` | rand | 0.048 |  | -0.073 | 0.05 | 0.95 | ok |
| Fixed:Greedy | 50 | `~1` | score | 0.048 | 0.952 | 0.03 | 0.1 | 0.9 | ok |
| Fixed:Greedy | 200 | `~1` | score | 0.035 | 0.965 | -0.0039 | 0.0625 | 0.938 | ok |
| Fixed:Greedy | 1000 | `~1` | score | 0.022 | 0.978 | -0.073 | 0.0525 | 0.948 | ok |
| Fixed:Greedy | 50 | `~1` | wald | 0.039 | 0.961 | 0.03 | 0.1 | 0.9 | ok |
| Fixed:Greedy | 200 | `~1` | wald | 0.026 | 0.974 | -0.0039 | 0.0625 | 0.938 | ok |
| Fixed:Greedy | 1000 | `~1` | wald | 0.021 | 0.979 | -0.073 | 0.0525 | 0.948 | ok |
| Fixed:Greedy@0.2 | 50 | `~.` | gradient | 0.069 | 0.931 | -0.02 | 0.1 | 0.9 | ok |
| Fixed:Greedy@0.2 | 200 | `~.` | gradient | 0.067 | 0.933 | -0.055 | 0.0625 | 0.938 | ok |
| Fixed:Greedy@0.2 | 1000 | `~.` | gradient | 0.064 | 0.936 | -0.03 | 0.05 | 0.95 | ok |
| Fixed:Greedy@0.2 | 50 | `~.` | lik_ratio | 0.026 | 0.92 | -0.02 | 0.1 | 0.9 | ok |
| Fixed:Greedy@0.2 | 200 | `~.` | lik_ratio | 0.068 | 0.932 | -0.055 | 0.0625 | 0.938 | ok |
| Fixed:Greedy@0.2 | 1000 | `~.` | lik_ratio | 0.069 | 0.931 | -0.03 | 0.0525 | 0.95 | ok |
| Fixed:Greedy@0.2 | 50 | `~.` | rand | 0.045 |  | -0.02 | 0.05 | 0.95 | ok |
| Fixed:Greedy@0.2 | 200 | `~.` | rand | 0.057 |  | -0.055 | 0.05 | 0.95 | ok |
| Fixed:Greedy@0.2 | 1000 | `~.` | rand | 0.06 |  | -0.03 | 0.05 | 0.95 | ok |
| Fixed:Greedy@0.2 | 50 | `~.` | score | 0.053 | 0.949 | -0.02 | 0.1 | 0.9 | ok |
| Fixed:Greedy@0.2 | 200 | `~.` | score | 0.08 | 0.92 | -0.055 | 0.0625 | 0.938 | ok |
| Fixed:Greedy@0.2 | 1000 | `~.` | score | 0.07 | 0.93 | -0.03 | 0.05 | 0.95 | ok |
| Fixed:Greedy@0.2 | 50 | `~.` | wald | 0.087 | 0.913 | -0.02 | 0.1 | 0.9 | ok |
| Fixed:Greedy@0.2 | 200 | `~.` | wald | 0.081 | 0.919 | -0.055 | 0.0625 | 0.938 | ok |
| Fixed:Greedy@0.2 | 1000 | `~.` | wald | 0.07 | 0.93 | -0.03 | 0.05 | 0.95 | ok |
| Fixed:Greedy@0.2 | 50 | `~1` | gradient | 0.036 | 0.964 | -0.032 | 0.1 | 0.9 | ok |
| Fixed:Greedy@0.2 | 200 | `~1` | gradient | 0.039 | 0.961 | -0.026 | 0.0625 | 0.938 | ok |
| Fixed:Greedy@0.2 | 1000 | `~1` | gradient | 0.04 | 0.96 | -0.048 | 0.0525 | 0.948 | ok |
| Fixed:Greedy@0.2 | 50 | `~1` | lik_ratio | 0.005 | 0.948 | -0.032 | 0.1 | 0.9 | ok |
| Fixed:Greedy@0.2 | 200 | `~1` | lik_ratio | 0.024 | 0.976 | -0.026 | 0.0625 | 0.938 | ok |
| Fixed:Greedy@0.2 | 1000 | `~1` | lik_ratio | 0.027 | 0.973 | -0.048 | 0.0525 | 0.948 | ok |
| Fixed:Greedy@0.2 | 50 | `~1` | rand | 0.048 |  | -0.032 | 0.05 | 0.95 | ok |
| Fixed:Greedy@0.2 | 200 | `~1` | rand | 0.061 |  | -0.026 | 0.05 | 0.95 | ok |
| Fixed:Greedy@0.2 | 1000 | `~1` | rand | 0.055 |  | -0.048 | 0.05 | 0.95 | ok |
| Fixed:Greedy@0.2 | 50 | `~1` | score | 0.041 | 0.959 | -0.032 | 0.1 | 0.9 | ok |
| Fixed:Greedy@0.2 | 200 | `~1` | score | 0.032 | 0.968 | -0.026 | 0.0625 | 0.938 | ok |
| Fixed:Greedy@0.2 | 1000 | `~1` | score | 0.028 | 0.972 | -0.048 | 0.0525 | 0.948 | ok |
| Fixed:Greedy@0.2 | 50 | `~1` | wald | 0.056 | 0.944 | -0.032 | 0.1 | 0.9 | ok |
| Fixed:Greedy@0.2 | 200 | `~1` | wald | 0.031 | 0.969 | -0.026 | 0.0625 | 0.938 | ok |
| Fixed:Greedy@0.2 | 1000 | `~1` | wald | 0.027 | 0.973 | -0.048 | 0.0525 | 0.948 | ok |
| Fixed:GreedyDOptimal | 50 | `~.` | gradient | 0.069 | 0.931 | -0.0014 | 0.1 | 0.9 | ok |
| Fixed:GreedyDOptimal | 200 | `~.` | gradient | 0.065 | 0.935 | -0.011 | 0.0625 | 0.938 | ok |
| Fixed:GreedyDOptimal | 1000 | `~.` | gradient | 0.069 | 0.931 | -0.064 | 0.05 | 0.95 | ok |
| Fixed:GreedyDOptimal | 50 | `~.` | lik_ratio | 0.03 | 0.93 | -0.0014 | 0.1 | 0.9 | ok |
| Fixed:GreedyDOptimal | 200 | `~.` | lik_ratio | 0.067 | 0.933 | -0.011 | 0.0625 | 0.938 | ok |
| Fixed:GreedyDOptimal | 1000 | `~.` | lik_ratio | 0.065 | 0.935 | -0.064 | 0.0525 | 0.95 | ok |
| Fixed:GreedyDOptimal | 50 | `~.` | rand | 0.042 |  | -0.0014 | 0.05 | 0.95 | ok |
| Fixed:GreedyDOptimal | 200 | `~.` | rand | 0.064 |  | -0.011 | 0.05 | 0.95 | ok |
| Fixed:GreedyDOptimal | 1000 | `~.` | rand | 0.056 |  | -0.064 | 0.05 | 0.95 | ok |
| Fixed:GreedyDOptimal | 50 | `~.` | score | 0.076 | 0.924 | -0.0014 | 0.1 | 0.9 | ok |
| Fixed:GreedyDOptimal | 200 | `~.` | score | 0.074 | 0.926 | -0.011 | 0.0625 | 0.938 | ok |
| Fixed:GreedyDOptimal | 1000 | `~.` | score | 0.067 | 0.933 | -0.064 | 0.05 | 0.95 | ok |
| Fixed:GreedyDOptimal | 50 | `~.` | wald | 0.074 | 0.926 | -0.0014 | 0.1 | 0.9 | ok |
| Fixed:GreedyDOptimal | 200 | `~.` | wald | 0.073 | 0.927 | -0.011 | 0.0625 | 0.938 | ok |
| Fixed:GreedyDOptimal | 1000 | `~.` | wald | 0.067 | 0.933 | -0.064 | 0.05 | 0.95 | ok |
| Fixed:GreedyDOptimal | 50 | `~1` | gradient | 0.038 | 0.962 | 0.03 | 0.1 | 0.9 | ok |
| Fixed:GreedyDOptimal | 200 | `~1` | gradient | 0.043 | 0.957 | -0.0045 | 0.0625 | 0.938 | ok |
| Fixed:GreedyDOptimal | 1000 | `~1` | gradient | 0.031 | 0.969 | -0.081 | 0.0525 | 0.948 | ok |
| Fixed:GreedyDOptimal | 50 | `~1` | lik_ratio | 0.02 | 0.962 | 0.03 | 0.1 | 0.9 | ok |
| Fixed:GreedyDOptimal | 200 | `~1` | lik_ratio | 0.028 | 0.972 | -0.0045 | 0.0625 | 0.938 | ok |
| Fixed:GreedyDOptimal | 1000 | `~1` | lik_ratio | 0.023 | 0.977 | -0.081 | 0.0525 | 0.948 | ok |
| Fixed:GreedyDOptimal | 50 | `~1` | rand | 0.049 |  | 0.03 | 0.05 | 0.95 | ok |
| Fixed:GreedyDOptimal | 200 | `~1` | rand | 0.059 |  | -0.0045 | 0.05 | 0.95 | ok |
| Fixed:GreedyDOptimal | 1000 | `~1` | rand | 0.048 |  | -0.081 | 0.05 | 0.95 | ok |
| Fixed:GreedyDOptimal | 50 | `~1` | score | 0.048 | 0.952 | 0.03 | 0.1 | 0.9 | ok |
| Fixed:GreedyDOptimal | 200 | `~1` | score | 0.036 | 0.964 | -0.0045 | 0.0625 | 0.938 | ok |
| Fixed:GreedyDOptimal | 1000 | `~1` | score | 0.024 | 0.976 | -0.081 | 0.0525 | 0.948 | ok |
| Fixed:GreedyDOptimal | 50 | `~1` | wald | 0.039 | 0.961 | 0.03 | 0.1 | 0.9 | ok |
| Fixed:GreedyDOptimal | 200 | `~1` | wald | 0.027 | 0.973 | -0.0045 | 0.0625 | 0.938 | ok |
| Fixed:GreedyDOptimal | 1000 | `~1` | wald | 0.023 | 0.977 | -0.081 | 0.0525 | 0.948 | ok |
| Fixed:GreedyDOptimal@0.2 | 50 | `~.` | gradient | 0.069 | 0.931 | -0.02 | 0.1 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 200 | `~.` | gradient | 0.067 | 0.933 | -0.054 | 0.0625 | 0.938 | ok |
| Fixed:GreedyDOptimal@0.2 | 1000 | `~.` | gradient | 0.063 | 0.937 | -0.029 | 0.05 | 0.95 | ok |
| Fixed:GreedyDOptimal@0.2 | 50 | `~.` | lik_ratio | 0.026 | 0.92 | -0.02 | 0.1 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 200 | `~.` | lik_ratio | 0.068 | 0.932 | -0.054 | 0.0625 | 0.938 | ok |
| Fixed:GreedyDOptimal@0.2 | 1000 | `~.` | lik_ratio | 0.058 | 0.942 | -0.029 | 0.0525 | 0.948 | ok |
| Fixed:GreedyDOptimal@0.2 | 50 | `~.` | rand | 0.045 |  | -0.02 | 0.05 | 0.95 | ok |
| Fixed:GreedyDOptimal@0.2 | 200 | `~.` | rand | 0.057 |  | -0.054 | 0.05 | 0.95 | ok |
| Fixed:GreedyDOptimal@0.2 | 1000 | `~.` | rand | 0.056 |  | -0.029 | 0.05 | 0.95 | ok |
| Fixed:GreedyDOptimal@0.2 | 50 | `~.` | score | 0.053 | 0.949 | -0.02 | 0.1 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 200 | `~.` | score | 0.08 | 0.92 | -0.054 | 0.0625 | 0.938 | ok |
| Fixed:GreedyDOptimal@0.2 | 1000 | `~.` | score | 0.063 | 0.937 | -0.029 | 0.0525 | 0.948 | ok |
| Fixed:GreedyDOptimal@0.2 | 50 | `~.` | wald | 0.087 | 0.913 | -0.02 | 0.1 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 200 | `~.` | wald | 0.081 | 0.919 | -0.054 | 0.0625 | 0.938 | ok |
| Fixed:GreedyDOptimal@0.2 | 1000 | `~.` | wald | 0.062 | 0.938 | -0.029 | 0.05 | 0.95 | ok |
| Fixed:GreedyDOptimal@0.2 | 50 | `~1` | gradient | 0.036 | 0.964 | -0.032 | 0.1 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 200 | `~1` | gradient | 0.039 | 0.961 | -0.025 | 0.0625 | 0.938 | ok |
| Fixed:GreedyDOptimal@0.2 | 1000 | `~1` | gradient | 0.043 | 0.957 | -0.052 | 0.0525 | 0.948 | ok |
| Fixed:GreedyDOptimal@0.2 | 50 | `~1` | lik_ratio | 0.005 | 0.948 | -0.032 | 0.1 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 200 | `~1` | lik_ratio | 0.024 | 0.976 | -0.025 | 0.0625 | 0.938 | ok |
| Fixed:GreedyDOptimal@0.2 | 1000 | `~1` | lik_ratio | 0.025 | 0.975 | -0.052 | 0.0525 | 0.948 | ok |
| Fixed:GreedyDOptimal@0.2 | 50 | `~1` | rand | 0.048 |  | -0.032 | 0.05 | 0.95 | ok |
| Fixed:GreedyDOptimal@0.2 | 200 | `~1` | rand | 0.061 |  | -0.025 | 0.05 | 0.95 | ok |
| Fixed:GreedyDOptimal@0.2 | 1000 | `~1` | rand | 0.053 |  | -0.052 | 0.05 | 0.95 | ok |
| Fixed:GreedyDOptimal@0.2 | 50 | `~1` | score | 0.041 | 0.959 | -0.032 | 0.1 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 200 | `~1` | score | 0.032 | 0.968 | -0.025 | 0.0625 | 0.938 | ok |
| Fixed:GreedyDOptimal@0.2 | 1000 | `~1` | score | 0.027 | 0.973 | -0.052 | 0.0525 | 0.948 | ok |
| Fixed:GreedyDOptimal@0.2 | 50 | `~1` | wald | 0.056 | 0.944 | -0.032 | 0.1 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 200 | `~1` | wald | 0.031 | 0.969 | -0.025 | 0.0625 | 0.938 | ok |
| Fixed:GreedyDOptimal@0.2 | 1000 | `~1` | wald | 0.025 | 0.975 | -0.052 | 0.0525 | 0.948 | ok |
| Fixed:iBCRD | 50 | `~.` | gradient | 0.067 | 0.933 | -0.0061 | 0.1 | 0.9 | ok |
| Fixed:iBCRD | 200 | `~.` | gradient | 0.055 | 0.945 | 0.04 | 0.0625 | 0.938 | ok |
| Fixed:iBCRD | 1000 | `~.` | gradient | 0.056 | 0.944 | -0.0069 | 0.0525 | 0.948 | ok |
| Fixed:iBCRD | 50 | `~.` | lik_ratio | 0.031 | 0.936 | -0.0061 | 0.1 | 0.9 | ok |
| Fixed:iBCRD | 200 | `~.` | lik_ratio | 0.06 | 0.94 | 0.04 | 0.0625 | 0.938 | ok |
| Fixed:iBCRD | 1000 | `~.` | lik_ratio | 0.058 | 0.942 | -0.0069 | 0.0525 | 0.948 | ok |
| Fixed:iBCRD | 50 | `~.` | rand | 0.041 |  | -0.0061 | 0.05 | 0.95 | ok |
| Fixed:iBCRD | 200 | `~.` | rand | 0.058 |  | 0.04 | 0.05 | 0.95 | ok |
| Fixed:iBCRD | 1000 | `~.` | rand | 0.055 |  | -0.0069 | 0.05 | 0.95 | ok |
| Fixed:iBCRD | 50 | `~.` | score | 0.067 | 0.933 | -0.0061 | 0.1 | 0.9 | ok |
| Fixed:iBCRD | 200 | `~.` | score | 0.067 | 0.933 | 0.04 | 0.0625 | 0.938 | ok |
| Fixed:iBCRD | 1000 | `~.` | score | 0.058 | 0.942 | -0.0069 | 0.0525 | 0.948 | ok |
| Fixed:iBCRD | 50 | `~.` | wald | 0.072 | 0.928 | -0.0061 | 0.1 | 0.9 | ok |
| Fixed:iBCRD | 200 | `~.` | wald | 0.068 | 0.932 | 0.04 | 0.0625 | 0.938 | ok |
| Fixed:iBCRD | 1000 | `~.` | wald | 0.058 | 0.942 | -0.0069 | 0.0525 | 0.948 | ok |
| Fixed:iBCRD | 50 | `~1` | gradient | 0.085 | 0.915 | -0.028 | 0.1 | 0.9 | ok |
| Fixed:iBCRD | 200 | `~1` | gradient | 0.069 | 0.931 | 0.044 | 0.0625 | 0.938 | ok |
| Fixed:iBCRD | 1000 | `~1` | gradient | 0.079 | 0.921 | -0.0059 | 0.05 | 0.95 | ok |
| Fixed:iBCRD | 50 | `~1` | lik_ratio | 0.063 | 0.914 | -0.028 | 0.1 | 0.9 | ok |
| Fixed:iBCRD | 200 | `~1` | lik_ratio | 0.059 | 0.941 | 0.044 | 0.0625 | 0.938 | ok |
| Fixed:iBCRD | 1000 | `~1` | lik_ratio | 0.062 | 0.938 | -0.0059 | 0.0525 | 0.948 | ok |
| Fixed:iBCRD | 50 | `~1` | rand | 0.062 |  | -0.028 | 0.05 | 0.95 | ok |
| Fixed:iBCRD | 200 | `~1` | rand | 0.055 |  | 0.044 | 0.05 | 0.95 | ok |
| Fixed:iBCRD | 1000 | `~1` | rand | 0.058 |  | -0.0059 | 0.05 | 0.95 | ok |
| Fixed:iBCRD | 50 | `~1` | score | 0.103 | 0.897 | -0.028 | 0.1 | 0.9 | ok |
| Fixed:iBCRD | 200 | `~1` | score | 0.068 | 0.932 | 0.044 | 0.0625 | 0.938 | ok |
| Fixed:iBCRD | 1000 | `~1` | score | 0.063 | 0.937 | -0.0059 | 0.0525 | 0.948 | ok |
| Fixed:iBCRD | 50 | `~1` | wald | 0.084 | 0.916 | -0.028 | 0.1 | 0.9 | ok |
| Fixed:iBCRD | 200 | `~1` | wald | 0.059 | 0.941 | 0.044 | 0.0625 | 0.938 | ok |
| Fixed:iBCRD | 1000 | `~1` | wald | 0.063 | 0.937 | -0.0059 | 0.0525 | 0.948 | ok |
| Fixed:iBCRD@0.2 | 50 | `~.` | gradient | 0.056 | 0.944 | -0.06 | 0.1 | 0.9 | ok |
| Fixed:iBCRD@0.2 | 200 | `~.` | gradient | 0.045 | 0.955 | -0.017 | 0.0625 | 0.938 | ok |
| Fixed:iBCRD@0.2 | 1000 | `~.` | gradient | 0.05 | 0.95 | 0.0057 | 0.0525 | 0.948 | ok |
| Fixed:iBCRD@0.2 | 50 | `~.` | lik_ratio | 0.029 | 0.927 | -0.06 | 0.1 | 0.9 | ok |
| Fixed:iBCRD@0.2 | 200 | `~.` | lik_ratio | 0.052 | 0.948 | -0.017 | 0.0625 | 0.938 | ok |
| Fixed:iBCRD@0.2 | 1000 | `~.` | lik_ratio | 0.048 | 0.952 | 0.0057 | 0.0525 | 0.948 | ok |
| Fixed:iBCRD@0.2 | 50 | `~.` | rand | 0.038 |  | -0.06 | 0.05 | 0.95 | ok |
| Fixed:iBCRD@0.2 | 200 | `~.` | rand | 0.042 |  | -0.017 | 0.05 | 0.95 | ok |
| Fixed:iBCRD@0.2 | 1000 | `~.` | rand | 0.043 |  | 0.0057 | 0.05 | 0.95 | ok |
| Fixed:iBCRD@0.2 | 50 | `~.` | score | 0.05 | 0.951 | -0.06 | 0.1 | 0.9 | ok |
| Fixed:iBCRD@0.2 | 200 | `~.` | score | 0.059 | 0.941 | -0.017 | 0.0625 | 0.938 | ok |
| Fixed:iBCRD@0.2 | 1000 | `~.` | score | 0.047 | 0.953 | 0.0057 | 0.0525 | 0.948 | ok |
| Fixed:iBCRD@0.2 | 50 | `~.` | wald | 0.087 | 0.913 | -0.06 | 0.1 | 0.9 | ok |
| Fixed:iBCRD@0.2 | 200 | `~.` | wald | 0.061 | 0.939 | -0.017 | 0.0625 | 0.938 | ok |
| Fixed:iBCRD@0.2 | 1000 | `~.` | wald | 0.05 | 0.95 | 0.0057 | 0.0525 | 0.948 | ok |
| Fixed:iBCRD@0.2 | 50 | `~1` | gradient | 0.065 | 0.935 | -0.1 | 0.1 | 0.9 | ok |
| Fixed:iBCRD@0.2 | 200 | `~1` | gradient | 0.062 | 0.938 | -0.019 | 0.0625 | 0.938 | ok |
| Fixed:iBCRD@0.2 | 1000 | `~1` | gradient | 0.07 | 0.93 | 0.0078 | 0.05 | 0.95 | ok |
| Fixed:iBCRD@0.2 | 50 | `~1` | lik_ratio | 0.018 | 0.904 | -0.1 | 0.1 | 0.9 | ok |
| Fixed:iBCRD@0.2 | 200 | `~1` | lik_ratio | 0.047 | 0.953 | -0.019 | 0.0625 | 0.938 | ok |
| Fixed:iBCRD@0.2 | 1000 | `~1` | lik_ratio | 0.043 | 0.957 | 0.0078 | 0.0525 | 0.948 | ok |
| Fixed:iBCRD@0.2 | 50 | `~1` | rand | 0.047 |  | -0.1 | 0.05 | 0.95 | ok |
| Fixed:iBCRD@0.2 | 200 | `~1` | rand | 0.044 |  | -0.019 | 0.05 | 0.95 | ok |
| Fixed:iBCRD@0.2 | 1000 | `~1` | rand | 0.036 |  | 0.0078 | 0.05 | 0.95 | ok |
| Fixed:iBCRD@0.2 | 50 | `~1` | score | 0.078 | 0.921 | -0.1 | 0.1 | 0.9 | ok |
| Fixed:iBCRD@0.2 | 200 | `~1` | score | 0.052 | 0.948 | -0.019 | 0.0625 | 0.938 | ok |
| Fixed:iBCRD@0.2 | 1000 | `~1` | score | 0.046 | 0.954 | 0.0078 | 0.0525 | 0.948 | ok |
| Fixed:iBCRD@0.2 | 50 | `~1` | wald | 0.096 | 0.904 | -0.1 | 0.1 | 0.9 | ok |
| Fixed:iBCRD@0.2 | 200 | `~1` | wald | 0.055 | 0.945 | -0.019 | 0.0625 | 0.938 | ok |
| Fixed:iBCRD@0.2 | 1000 | `~1` | wald | 0.044 | 0.956 | 0.0078 | 0.0525 | 0.948 | ok |
| Fixed:MatchingGreedyPairSwitching | 50 | `~.` | gradient | 0.062 | 0.938 | -0.031 | 0.1 | 0.9 | ok |
| Fixed:MatchingGreedyPairSwitching | 200 | `~.` | gradient | 0.055 | 0.945 | 0.028 | 0.0625 | 0.938 | ok |
| Fixed:MatchingGreedyPairSwitching | 1000 | `~.` | gradient | 0.045 | 0.955 | 0.0092 | 0.0525 | 0.948 | ok |
| Fixed:MatchingGreedyPairSwitching | 50 | `~.` | lik_ratio | 0.034 | 0.938 | -0.031 | 0.1 | 0.9 | ok |
| Fixed:MatchingGreedyPairSwitching | 200 | `~.` | lik_ratio | 0.054 | 0.946 | 0.028 | 0.0625 | 0.938 | ok |
| Fixed:MatchingGreedyPairSwitching | 1000 | `~.` | lik_ratio | 0.046 | 0.954 | 0.0092 | 0.0525 | 0.948 | ok |
| Fixed:MatchingGreedyPairSwitching | 50 | `~.` | rand | 0.036 |  | -0.031 | 0.05 | 0.95 | ok |
| Fixed:MatchingGreedyPairSwitching | 200 | `~.` | rand | 0.046 |  | 0.028 | 0.05 | 0.95 | ok |
| Fixed:MatchingGreedyPairSwitching | 1000 | `~.` | rand | 0.043 |  | 0.0092 | 0.05 | 0.95 | ok |
| Fixed:MatchingGreedyPairSwitching | 50 | `~.` | score | 0.065 | 0.935 | -0.031 | 0.1 | 0.9 | ok |
| Fixed:MatchingGreedyPairSwitching | 200 | `~.` | score | 0.06 | 0.94 | 0.028 | 0.0625 | 0.938 | ok |
| Fixed:MatchingGreedyPairSwitching | 1000 | `~.` | score | 0.048 | 0.952 | 0.0092 | 0.0525 | 0.948 | ok |
| Fixed:MatchingGreedyPairSwitching | 50 | `~.` | wald | 0.068 | 0.932 | -0.031 | 0.1 | 0.9 | ok |
| Fixed:MatchingGreedyPairSwitching | 200 | `~.` | wald | 0.058 | 0.942 | 0.028 | 0.0625 | 0.938 | ok |
| Fixed:MatchingGreedyPairSwitching | 1000 | `~.` | wald | 0.048 | 0.952 | 0.0092 | 0.0525 | 0.948 | ok |
| Fixed:MatchingGreedyPairSwitching | 50 | `~1` | gradient | 0.029 | 0.971 | -0.039 | 0.1 | 0.9 | ok |
| Fixed:MatchingGreedyPairSwitching | 200 | `~1` | gradient | 0.028 | 0.972 | 0.02 | 0.0625 | 0.938 | ok |
| Fixed:MatchingGreedyPairSwitching | 1000 | `~1` | gradient | 0.024 | 0.976 | 0.026 | 0.0525 | 0.948 | ok |
| Fixed:MatchingGreedyPairSwitching | 50 | `~1` | lik_ratio | 0.018 | 0.973 | -0.039 | 0.1 | 0.9 | ok |
| Fixed:MatchingGreedyPairSwitching | 200 | `~1` | lik_ratio | 0.017 | 0.983 | 0.02 | 0.0625 | 0.938 | ok |
| Fixed:MatchingGreedyPairSwitching | 1000 | `~1` | lik_ratio | 0.019 | 0.981 | 0.026 | 0.0525 | 0.948 | ok |
| Fixed:MatchingGreedyPairSwitching | 50 | `~1` | rand | 0.039 |  | -0.039 | 0.05 | 0.95 | ok |
| Fixed:MatchingGreedyPairSwitching | 200 | `~1` | rand | 0.049 |  | 0.02 | 0.05 | 0.95 | ok |
| Fixed:MatchingGreedyPairSwitching | 1000 | `~1` | rand | 0.041 |  | 0.026 | 0.05 | 0.95 | ok |
| Fixed:MatchingGreedyPairSwitching | 50 | `~1` | score | 0.037 | 0.963 | -0.039 | 0.1 | 0.9 | ok |
| Fixed:MatchingGreedyPairSwitching | 200 | `~1` | score | 0.024 | 0.976 | 0.02 | 0.0625 | 0.938 | ok |
| Fixed:MatchingGreedyPairSwitching | 1000 | `~1` | score | 0.02 | 0.98 | 0.026 | 0.0525 | 0.948 | ok |
| Fixed:MatchingGreedyPairSwitching | 50 | `~1` | wald | 0.032 | 0.968 | -0.039 | 0.1 | 0.9 | ok |
| Fixed:MatchingGreedyPairSwitching | 200 | `~1` | wald | 0.014 | 0.986 | 0.02 | 0.0625 | 0.938 | ok |
| Fixed:MatchingGreedyPairSwitching | 1000 | `~1` | wald | 0.021 | 0.979 | 0.026 | 0.0525 | 0.948 | ok |
| Fixed:Optimal | 50 | `~.` | gradient | 0.074 | 0.926 | -0.025 | 0.1 | 0.9 | ok |
| Fixed:Optimal | 200 | `~.` | gradient | 0.048 | 0.952 | -0.059 | 0.0625 | 0.938 | ok |
| Fixed:Optimal | 1000 | `~.` | gradient | 0.052 | 0.948 | 0.0081 | 0.0525 | 0.948 | ok |
| Fixed:Optimal | 50 | `~.` | lik_ratio | 0.038 | 0.932 | -0.025 | 0.1 | 0.9 | ok |
| Fixed:Optimal | 200 | `~.` | lik_ratio | 0.05 | 0.95 | -0.059 | 0.0625 | 0.938 | ok |
| Fixed:Optimal | 1000 | `~.` | lik_ratio | 0.053 | 0.947 | 0.0081 | 0.0525 | 0.948 | ok |
| Fixed:Optimal | 50 | `~.` | score | 0.07 | 0.93 | -0.025 | 0.1 | 0.9 | ok |
| Fixed:Optimal | 200 | `~.` | score | 0.056 | 0.944 | -0.059 | 0.0625 | 0.938 | ok |
| Fixed:Optimal | 1000 | `~.` | score | 0.053 | 0.947 | 0.0081 | 0.0525 | 0.948 | ok |
| Fixed:Optimal | 50 | `~.` | wald | 0.072 | 0.928 | -0.025 | 0.1 | 0.9 | ok |
| Fixed:Optimal | 200 | `~.` | wald | 0.056 | 0.944 | -0.059 | 0.0625 | 0.938 | ok |
| Fixed:Optimal | 1000 | `~.` | wald | 0.051 | 0.949 | 0.0081 | 0.0525 | 0.948 | ok |
| Fixed:Optimal | 50 | `~1` | gradient | 0.036 | 0.964 | -0.009 | 0.1 | 0.9 | ok |
| Fixed:Optimal | 200 | `~1` | gradient | 0.021 | 0.979 | -0.047 | 0.0625 | 0.938 | ok |
| Fixed:Optimal | 1000 | `~1` | gradient | 0.022 | 0.978 | 0.019 | 0.0525 | 0.948 | ok |
| Fixed:Optimal | 50 | `~1` | lik_ratio | 0.027 | 0.965 | -0.009 | 0.1 | 0.9 | ok |
| Fixed:Optimal | 200 | `~1` | lik_ratio | 0.012 | 0.988 | -0.047 | 0.0625 | 0.938 | ok |
| Fixed:Optimal | 1000 | `~1` | lik_ratio | 0.016 | 0.984 | 0.019 | 0.0525 | 0.948 | ok |
| Fixed:Optimal | 50 | `~1` | score | 0.046 | 0.954 | -0.009 | 0.1 | 0.9 | ok |
| Fixed:Optimal | 200 | `~1` | score | 0.017 | 0.983 | -0.047 | 0.0625 | 0.938 | ok |
| Fixed:Optimal | 1000 | `~1` | score | 0.016 | 0.984 | 0.019 | 0.0525 | 0.948 | ok |
| Fixed:Optimal | 50 | `~1` | wald | 0.032 | 0.968 | -0.009 | 0.1 | 0.9 | ok |
| Fixed:Optimal | 200 | `~1` | wald | 0.012 | 0.988 | -0.047 | 0.0625 | 0.938 | ok |
| Fixed:Optimal | 1000 | `~1` | wald | 0.016 | 0.984 | 0.019 | 0.0525 | 0.948 | ok |
| Fixed:Optimal@0.2 | 50 | `~.` | gradient | 0.089 | 0.911 | -0.069 | 0.1 | 0.9 | ok |
| Fixed:Optimal@0.2 | 200 | `~.` | gradient | 0.059 | 0.941 | -0.081 | 0.0625 | 0.938 | ok |
| Fixed:Optimal@0.2 | 1000 | `~.` | gradient | 0.067 | 0.933 | -0.03 | 0.0525 | 0.948 | ok |
| Fixed:Optimal@0.2 | 50 | `~.` | lik_ratio | 0.027 | 0.89 | -0.069 | 0.1 | 0.9 | ok |
| Fixed:Optimal@0.2 | 200 | `~.` | lik_ratio | 0.056 | 0.944 | -0.081 | 0.0625 | 0.938 | ok |
| Fixed:Optimal@0.2 | 1000 | `~.` | lik_ratio | 0.068 | 0.932 | -0.03 | 0.0525 | 0.948 | ok |
| Fixed:Optimal@0.2 | 50 | `~.` | score | 0.08 | 0.923 | -0.069 | 0.1 | 0.9 | ok |
| Fixed:Optimal@0.2 | 200 | `~.` | score | 0.069 | 0.931 | -0.081 | 0.0625 | 0.938 | ok |
| Fixed:Optimal@0.2 | 1000 | `~.` | score | 0.07 | 0.93 | -0.03 | 0.05 | 0.95 | ok |
| Fixed:Optimal@0.2 | 50 | `~.` | wald | 0.118 | 0.882 | -0.069 | 0.1 | 0.9 | ok |
| Fixed:Optimal@0.2 | 200 | `~.` | wald | 0.072 | 0.928 | -0.081 | 0.0625 | 0.938 | ok |
| Fixed:Optimal@0.2 | 1000 | `~.` | wald | 0.069 | 0.931 | -0.03 | 0.0525 | 0.948 | ok |
| Fixed:Optimal@0.2 | 50 | `~1` | gradient | 0.031 | 0.969 | -0.1 | 0.1 | 0.9 | ok |
| Fixed:Optimal@0.2 | 200 | `~1` | gradient | 0.025 | 0.975 | -0.092 | 0.0625 | 0.938 | ok |
| Fixed:Optimal@0.2 | 1000 | `~1` | gradient | 0.036 | 0.964 | -0.048 | 0.0525 | 0.948 | ok |
| Fixed:Optimal@0.2 | 50 | `~1` | lik_ratio | 0.01 | 0.952 | -0.1 | 0.1 | 0.9 | ok |
| Fixed:Optimal@0.2 | 200 | `~1` | lik_ratio | 0.024 | 0.976 | -0.092 | 0.0625 | 0.938 | ok |
| Fixed:Optimal@0.2 | 1000 | `~1` | lik_ratio | 0.023 | 0.977 | -0.048 | 0.0525 | 0.948 | ok |
| Fixed:Optimal@0.2 | 50 | `~1` | score | 0.05 | 0.95 | -0.1 | 0.1 | 0.9 | ok |
| Fixed:Optimal@0.2 | 200 | `~1` | score | 0.037 | 0.963 | -0.092 | 0.0625 | 0.938 | ok |
| Fixed:Optimal@0.2 | 1000 | `~1` | score | 0.025 | 0.975 | -0.048 | 0.0525 | 0.948 | ok |
| Fixed:Optimal@0.2 | 50 | `~1` | wald | 0.059 | 0.941 | -0.1 | 0.1 | 0.9 | ok |
| Fixed:Optimal@0.2 | 200 | `~1` | wald | 0.028 | 0.972 | -0.092 | 0.0625 | 0.938 | ok |
| Fixed:Optimal@0.2 | 1000 | `~1` | wald | 0.024 | 0.976 | -0.048 | 0.0525 | 0.948 | ok |
| Fixed:OptimalBlocks | 50 | `~.` | gradient | 0.062 | 0.938 | 0.027 | 0.1 | 0.9 | ok |
| Fixed:OptimalBlocks | 200 | `~.` | gradient | 0.044 | 0.956 | 0.038 | 0.0625 | 0.938 | ok |
| Fixed:OptimalBlocks | 1000 | `~.` | gradient | 0.051 | 0.949 | -0.027 | 0.0525 | 0.948 | ok |
| Fixed:OptimalBlocks | 50 | `~.` | lik_ratio | 0.025 | 0.938 | 0.027 | 0.1 | 0.9 | ok |
| Fixed:OptimalBlocks | 200 | `~.` | lik_ratio | 0.045 | 0.955 | 0.038 | 0.0625 | 0.938 | ok |
| Fixed:OptimalBlocks | 1000 | `~.` | lik_ratio | 0.05 | 0.95 | -0.027 | 0.0525 | 0.948 | ok |
| Fixed:OptimalBlocks | 50 | `~.` | rand | 0.038 |  | 0.027 | 0.05 | 0.95 | ok |
| Fixed:OptimalBlocks | 200 | `~.` | rand | 0.032 |  | 0.038 | 0.05 | 0.95 | ok |
| Fixed:OptimalBlocks | 1000 | `~.` | rand | 0.05 |  | -0.027 | 0.05 | 0.95 | ok |
| Fixed:OptimalBlocks | 50 | `~.` | score | 0.06 | 0.94 | 0.027 | 0.1 | 0.9 | ok |
| Fixed:OptimalBlocks | 200 | `~.` | score | 0.048 | 0.952 | 0.038 | 0.0625 | 0.938 | ok |
| Fixed:OptimalBlocks | 1000 | `~.` | score | 0.052 | 0.948 | -0.027 | 0.0525 | 0.948 | ok |
| Fixed:OptimalBlocks | 50 | `~.` | wald | 0.066 | 0.934 | 0.027 | 0.1 | 0.9 | ok |
| Fixed:OptimalBlocks | 200 | `~.` | wald | 0.05 | 0.95 | 0.038 | 0.0625 | 0.938 | ok |
| Fixed:OptimalBlocks | 1000 | `~.` | wald | 0.05 | 0.95 | -0.027 | 0.0525 | 0.948 | ok |
| Fixed:OptimalBlocks | 50 | `~1` | gradient | 0.056 | 0.944 | 0.0091 | 0.1 | 0.9 | ok |
| Fixed:OptimalBlocks | 200 | `~1` | gradient | 0.043 | 0.957 | 0.052 | 0.0625 | 0.938 | ok |
| Fixed:OptimalBlocks | 1000 | `~1` | gradient | 0.044 | 0.956 | -0.0005 | 0.0525 | 0.948 | ok |
| Fixed:OptimalBlocks | 50 | `~1` | lik_ratio | 0.043 | 0.939 | 0.0091 | 0.1 | 0.9 | ok |
| Fixed:OptimalBlocks | 200 | `~1` | lik_ratio | 0.033 | 0.967 | 0.052 | 0.0625 | 0.938 | ok |
| Fixed:OptimalBlocks | 1000 | `~1` | lik_ratio | 0.031 | 0.969 | -0.0005 | 0.0525 | 0.948 | ok |
| Fixed:OptimalBlocks | 50 | `~1` | rand | 0.055 |  | 0.0091 | 0.05 | 0.95 | ok |
| Fixed:OptimalBlocks | 200 | `~1` | rand | 0.038 |  | 0.052 | 0.05 | 0.95 | ok |
| Fixed:OptimalBlocks | 1000 | `~1` | rand | 0.047 |  | -0.0005 | 0.05 | 0.95 | ok |
| Fixed:OptimalBlocks | 50 | `~1` | score | 0.069 | 0.931 | 0.0091 | 0.1 | 0.9 | ok |
| Fixed:OptimalBlocks | 200 | `~1` | score | 0.038 | 0.962 | 0.052 | 0.0625 | 0.938 | ok |
| Fixed:OptimalBlocks | 1000 | `~1` | score | 0.032 | 0.968 | -0.0005 | 0.0525 | 0.948 | ok |
| Fixed:OptimalBlocks | 50 | `~1` | wald | 0.05 | 0.95 | 0.0091 | 0.1 | 0.9 | ok |
| Fixed:OptimalBlocks | 200 | `~1` | wald | 0.035 | 0.965 | 0.052 | 0.0625 | 0.938 | ok |
| Fixed:OptimalBlocks | 1000 | `~1` | wald | 0.029 | 0.971 | -0.0005 | 0.0525 | 0.948 | ok |
| Fixed:OptimalBlocks@0.2 | 50 | `~.` | gradient | 0.0741 | 0.926 | -0.056 | 0.1 | 0.9 | ok |
| Fixed:OptimalBlocks@0.2 | 200 | `~.` | gradient | 0.055 | 0.945 | 0.0023 | 0.0625 | 0.938 | ok |
| Fixed:OptimalBlocks@0.2 | 1000 | `~.` | gradient | 0.052 | 0.948 | -0.043 | 0.0525 | 0.948 | ok |
| Fixed:OptimalBlocks@0.2 | 50 | `~.` | lik_ratio | 0.019 | 0.913 | -0.056 | 0.1 | 0.9 | ok |
| Fixed:OptimalBlocks@0.2 | 200 | `~.` | lik_ratio | 0.057 | 0.943 | 0.0023 | 0.0625 | 0.938 | ok |
| Fixed:OptimalBlocks@0.2 | 1000 | `~.` | lik_ratio | 0.053 | 0.947 | -0.043 | 0.0525 | 0.948 | ok |
| Fixed:OptimalBlocks@0.2 | 50 | `~.` | rand | 0.045 |  | -0.056 | 0.05 | 0.95 | ok |
| Fixed:OptimalBlocks@0.2 | 200 | `~.` | rand | 0.042 |  | 0.0023 | 0.05 | 0.95 | ok |
| Fixed:OptimalBlocks@0.2 | 1000 | `~.` | rand | 0.045 |  | -0.043 | 0.05 | 0.95 | ok |
| Fixed:OptimalBlocks@0.2 | 50 | `~.` | score | 0.061 | 0.94 | -0.056 | 0.1 | 0.9 | ok |
| Fixed:OptimalBlocks@0.2 | 200 | `~.` | score | 0.064 | 0.936 | 0.0023 | 0.0625 | 0.938 | ok |
| Fixed:OptimalBlocks@0.2 | 1000 | `~.` | score | 0.055 | 0.945 | -0.043 | 0.0525 | 0.948 | ok |
| Fixed:OptimalBlocks@0.2 | 50 | `~.` | wald | 0.102 | 0.898 | -0.056 | 0.1 | 0.9 | ok |
| Fixed:OptimalBlocks@0.2 | 200 | `~.` | wald | 0.061 | 0.939 | 0.0023 | 0.0625 | 0.938 | ok |
| Fixed:OptimalBlocks@0.2 | 1000 | `~.` | wald | 0.055 | 0.945 | -0.043 | 0.0525 | 0.948 | ok |
| Fixed:OptimalBlocks@0.2 | 50 | `~1` | gradient | 0.0501 | 0.95 | -0.061 | 0.1 | 0.9 | ok |
| Fixed:OptimalBlocks@0.2 | 200 | `~1` | gradient | 0.05 | 0.95 | -0.034 | 0.0625 | 0.938 | ok |
| Fixed:OptimalBlocks@0.2 | 1000 | `~1` | gradient | 0.042 | 0.958 | -0.03 | 0.0525 | 0.948 | ok |
| Fixed:OptimalBlocks@0.2 | 50 | `~1` | lik_ratio | 0.012 | 0.935 | -0.061 | 0.1 | 0.9 | ok |
| Fixed:OptimalBlocks@0.2 | 200 | `~1` | lik_ratio | 0.035 | 0.965 | -0.034 | 0.0625 | 0.938 | ok |
| Fixed:OptimalBlocks@0.2 | 1000 | `~1` | lik_ratio | 0.032 | 0.968 | -0.03 | 0.0525 | 0.948 | ok |
| Fixed:OptimalBlocks@0.2 | 50 | `~1` | rand | 0.055 |  | -0.061 | 0.05 | 0.95 | ok |
| Fixed:OptimalBlocks@0.2 | 200 | `~1` | rand | 0.051 |  | -0.034 | 0.05 | 0.95 | ok |
| Fixed:OptimalBlocks@0.2 | 1000 | `~1` | rand | 0.053 |  | -0.03 | 0.05 | 0.95 | ok |
| Fixed:OptimalBlocks@0.2 | 50 | `~1` | score | 0.061 | 0.939 | -0.061 | 0.1 | 0.9 | ok |
| Fixed:OptimalBlocks@0.2 | 200 | `~1` | score | 0.042 | 0.958 | -0.034 | 0.0625 | 0.938 | ok |
| Fixed:OptimalBlocks@0.2 | 1000 | `~1` | score | 0.035 | 0.965 | -0.03 | 0.0525 | 0.948 | ok |
| Fixed:OptimalBlocks@0.2 | 50 | `~1` | wald | 0.0671 | 0.933 | -0.061 | 0.1 | 0.9 | ok |
| Fixed:OptimalBlocks@0.2 | 200 | `~1` | wald | 0.038 | 0.962 | -0.034 | 0.0625 | 0.938 | ok |
| Fixed:OptimalBlocks@0.2 | 1000 | `~1` | wald | 0.031 | 0.969 | -0.03 | 0.0525 | 0.948 | ok |
| Fixed:Rerandomization | 50 | `~.` | gradient | 0.083 | 0.917 | -0.026 | 0.1 | 0.9 | ok |
| Fixed:Rerandomization | 200 | `~.` | gradient | 0.056 | 0.944 | -0.034 | 0.0625 | 0.938 | ok |
| Fixed:Rerandomization | 1000 | `~.` | gradient | 0.05 | 0.95 | -0.012 | 0.0525 | 0.948 | ok |
| Fixed:Rerandomization | 50 | `~.` | lik_ratio | 0.038 | 0.913 | -0.026 | 0.1 | 0.9 | ok |
| Fixed:Rerandomization | 200 | `~.` | lik_ratio | 0.056 | 0.944 | -0.034 | 0.0625 | 0.938 | ok |
| Fixed:Rerandomization | 1000 | `~.` | lik_ratio | 0.049 | 0.951 | -0.012 | 0.0525 | 0.948 | ok |
| Fixed:Rerandomization | 50 | `~.` | rand | 0.054 |  | -0.026 | 0.05 | 0.95 | ok |
| Fixed:Rerandomization | 200 | `~.` | rand | 0.053 |  | -0.034 | 0.05 | 0.95 | ok |
| Fixed:Rerandomization | 1000 | `~.` | rand | 0.044 |  | -0.012 | 0.05 | 0.95 | ok |
| Fixed:Rerandomization | 50 | `~.` | score | 0.074 | 0.926 | -0.026 | 0.1 | 0.9 | ok |
| Fixed:Rerandomization | 200 | `~.` | score | 0.062 | 0.938 | -0.034 | 0.0625 | 0.938 | ok |
| Fixed:Rerandomization | 1000 | `~.` | score | 0.05 | 0.95 | -0.012 | 0.0525 | 0.948 | ok |
| Fixed:Rerandomization | 50 | `~.` | wald | 0.088 | 0.912 | -0.026 | 0.1 | 0.9 | ok |
| Fixed:Rerandomization | 200 | `~.` | wald | 0.061 | 0.939 | -0.034 | 0.0625 | 0.938 | ok |
| Fixed:Rerandomization | 1000 | `~.` | wald | 0.049 | 0.951 | -0.012 | 0.0525 | 0.948 | ok |
| Fixed:Rerandomization | 50 | `~1` | gradient | 0.045 | 0.955 | -0.022 | 0.1 | 0.9 | ok |
| Fixed:Rerandomization | 200 | `~1` | gradient | 0.047 | 0.953 | -0.042 | 0.0625 | 0.938 | ok |
| Fixed:Rerandomization | 1000 | `~1` | gradient | 0.044 | 0.956 | -0.0092 | 0.0525 | 0.948 | ok |
| Fixed:Rerandomization | 50 | `~1` | lik_ratio | 0.037 | 0.955 | -0.022 | 0.1 | 0.9 | ok |
| Fixed:Rerandomization | 200 | `~1` | lik_ratio | 0.038 | 0.962 | -0.042 | 0.0625 | 0.938 | ok |
| Fixed:Rerandomization | 1000 | `~1` | lik_ratio | 0.032 | 0.968 | -0.0092 | 0.0525 | 0.948 | ok |
| Fixed:Rerandomization | 50 | `~1` | rand | 0.062 |  | -0.022 | 0.05 | 0.95 | ok |
| Fixed:Rerandomization | 200 | `~1` | rand | 0.055 |  | -0.042 | 0.05 | 0.95 | ok |
| Fixed:Rerandomization | 1000 | `~1` | rand | 0.053 |  | -0.0092 | 0.05 | 0.95 | ok |
| Fixed:Rerandomization | 50 | `~1` | score | 0.057 | 0.943 | -0.022 | 0.1 | 0.9 | ok |
| Fixed:Rerandomization | 200 | `~1` | score | 0.041 | 0.959 | -0.042 | 0.0625 | 0.938 | ok |
| Fixed:Rerandomization | 1000 | `~1` | score | 0.032 | 0.968 | -0.0092 | 0.0525 | 0.948 | ok |
| Fixed:Rerandomization | 50 | `~1` | wald | 0.047 | 0.953 | -0.022 | 0.1 | 0.9 | ok |
| Fixed:Rerandomization | 200 | `~1` | wald | 0.036 | 0.964 | -0.042 | 0.0625 | 0.938 | ok |
| Fixed:Rerandomization | 1000 | `~1` | wald | 0.033 | 0.967 | -0.0092 | 0.0525 | 0.948 | ok |
| Fixed:Rerandomization@0.2 | 50 | `~.` | gradient | 0.072 | 0.928 | -0.064 | 0.1 | 0.9 | ok |
| Fixed:Rerandomization@0.2 | 200 | `~.` | gradient | 0.063 | 0.937 | -0.018 | 0.0625 | 0.938 | ok |
| Fixed:Rerandomization@0.2 | 1000 | `~.` | gradient | 0.047 | 0.953 | -0.032 | 0.0525 | 0.948 | ok |
| Fixed:Rerandomization@0.2 | 50 | `~.` | lik_ratio | 0.019 | 0.914 | -0.064 | 0.1 | 0.9 | ok |
| Fixed:Rerandomization@0.2 | 200 | `~.` | lik_ratio | 0.06 | 0.94 | -0.018 | 0.0625 | 0.938 | ok |
| Fixed:Rerandomization@0.2 | 1000 | `~.` | lik_ratio | 0.054 | 0.946 | -0.032 | 0.0525 | 0.948 | ok |
| Fixed:Rerandomization@0.2 | 50 | `~.` | rand | 0.046 |  | -0.064 | 0.05 | 0.95 | ok |
| Fixed:Rerandomization@0.2 | 200 | `~.` | rand | 0.056 |  | -0.018 | 0.05 | 0.95 | ok |
| Fixed:Rerandomization@0.2 | 1000 | `~.` | rand | 0.044 |  | -0.032 | 0.05 | 0.95 | ok |
| Fixed:Rerandomization@0.2 | 50 | `~.` | score | 0.059 | 0.943 | -0.064 | 0.1 | 0.9 | ok |
| Fixed:Rerandomization@0.2 | 200 | `~.` | score | 0.067 | 0.933 | -0.018 | 0.0625 | 0.938 | ok |
| Fixed:Rerandomization@0.2 | 1000 | `~.` | score | 0.056 | 0.944 | -0.032 | 0.0525 | 0.948 | ok |
| Fixed:Rerandomization@0.2 | 50 | `~.` | wald | 0.098 | 0.902 | -0.064 | 0.1 | 0.9 | ok |
| Fixed:Rerandomization@0.2 | 200 | `~.` | wald | 0.067 | 0.933 | -0.018 | 0.0625 | 0.938 | ok |
| Fixed:Rerandomization@0.2 | 1000 | `~.` | wald | 0.054 | 0.946 | -0.032 | 0.0525 | 0.948 | ok |
| Fixed:Rerandomization@0.2 | 50 | `~1` | gradient | 0.043 | 0.957 | -0.065 | 0.1 | 0.9 | ok |
| Fixed:Rerandomization@0.2 | 200 | `~1` | gradient | 0.045 | 0.955 | 0.016 | 0.0625 | 0.938 | ok |
| Fixed:Rerandomization@0.2 | 1000 | `~1` | gradient | 0.036 | 0.964 | -0.075 | 0.0525 | 0.948 | ok |
| Fixed:Rerandomization@0.2 | 50 | `~1` | lik_ratio | 0.012 | 0.952 | -0.065 | 0.1 | 0.9 | ok |
| Fixed:Rerandomization@0.2 | 200 | `~1` | lik_ratio | 0.035 | 0.965 | 0.016 | 0.0625 | 0.938 | ok |
| Fixed:Rerandomization@0.2 | 1000 | `~1` | lik_ratio | 0.028 | 0.972 | -0.075 | 0.0525 | 0.948 | ok |
| Fixed:Rerandomization@0.2 | 50 | `~1` | rand | 0.051 |  | -0.065 | 0.05 | 0.95 | ok |
| Fixed:Rerandomization@0.2 | 200 | `~1` | rand | 0.058 |  | 0.016 | 0.05 | 0.95 | ok |
| Fixed:Rerandomization@0.2 | 1000 | `~1` | rand | 0.05 |  | -0.075 | 0.05 | 0.95 | ok |
| Fixed:Rerandomization@0.2 | 50 | `~1` | score | 0.044 | 0.955 | -0.065 | 0.1 | 0.9 | ok |
| Fixed:Rerandomization@0.2 | 200 | `~1` | score | 0.04 | 0.96 | 0.016 | 0.0625 | 0.938 | ok |
| Fixed:Rerandomization@0.2 | 1000 | `~1` | score | 0.03 | 0.97 | -0.075 | 0.0525 | 0.948 | ok |
| Fixed:Rerandomization@0.2 | 50 | `~1` | wald | 0.062 | 0.938 | -0.065 | 0.1 | 0.9 | ok |
| Fixed:Rerandomization@0.2 | 200 | `~1` | wald | 0.041 | 0.959 | 0.016 | 0.0625 | 0.938 | ok |
| Fixed:Rerandomization@0.2 | 1000 | `~1` | wald | 0.028 | 0.972 | -0.075 | 0.0525 | 0.948 | ok |
| SeqOneByOne:Atkinson | 50 | `~.` | gradient | 0.064 | 0.936 | -0.031 | 0.1 | 0.9 | ok |
| SeqOneByOne:Atkinson | 200 | `~.` | gradient | 0.064 | 0.936 | 0.043 | 0.0625 | 0.938 | ok |
| SeqOneByOne:Atkinson | 1000 | `~.` | gradient | 0.061 | 0.939 | -0.0069 | 0.05 | 0.95 | ok |
| SeqOneByOne:Atkinson | 50 | `~.` | lik_ratio | 0.025 | 0.938 | -0.031 | 0.1 | 0.9 | ok |
| SeqOneByOne:Atkinson | 200 | `~.` | lik_ratio | 0.065 | 0.935 | 0.043 | 0.0625 | 0.938 | ok |
| SeqOneByOne:Atkinson | 1000 | `~.` | lik_ratio | 0.062 | 0.938 | -0.0069 | 0.0525 | 0.948 | ok |
| SeqOneByOne:Atkinson | 50 | `~.` | rand | 0.05 |  | -0.031 | 0.05 | 0.95 | ok |
| SeqOneByOne:Atkinson | 200 | `~.` | rand | 0.058 |  | 0.043 | 0.05 | 0.95 | ok |
| SeqOneByOne:Atkinson | 1000 | `~.` | rand | 0.056 |  | -0.0069 | 0.05 | 0.95 | ok |
| SeqOneByOne:Atkinson | 50 | `~.` | score | 0.068 | 0.932 | -0.031 | 0.1 | 0.9 | ok |
| SeqOneByOne:Atkinson | 200 | `~.` | score | 0.069 | 0.931 | 0.043 | 0.0625 | 0.938 | ok |
| SeqOneByOne:Atkinson | 1000 | `~.` | score | 0.062 | 0.938 | -0.0069 | 0.05 | 0.95 | ok |
| SeqOneByOne:Atkinson | 50 | `~.` | wald | 0.07 | 0.93 | -0.031 | 0.1 | 0.9 | ok |
| SeqOneByOne:Atkinson | 200 | `~.` | wald | 0.07 | 0.93 | 0.043 | 0.0625 | 0.938 | ok |
| SeqOneByOne:Atkinson | 1000 | `~.` | wald | 0.062 | 0.938 | -0.0069 | 0.05 | 0.95 | ok |
| SeqOneByOne:Atkinson | 50 | `~1` | gradient | 0.033 | 0.967 | -0.035 | 0.1 | 0.9 | ok |
| SeqOneByOne:Atkinson | 200 | `~1` | gradient | 0.042 | 0.958 | -0.0075 | 0.0625 | 0.938 | ok |
| SeqOneByOne:Atkinson | 1000 | `~1` | gradient | 0.044 | 0.956 | 0.014 | 0.0525 | 0.948 | ok |
| SeqOneByOne:Atkinson | 50 | `~1` | lik_ratio | 0.021 | 0.962 | -0.035 | 0.1 | 0.9 | ok |
| SeqOneByOne:Atkinson | 200 | `~1` | lik_ratio | 0.036 | 0.964 | -0.0075 | 0.0625 | 0.938 | ok |
| SeqOneByOne:Atkinson | 1000 | `~1` | lik_ratio | 0.034 | 0.966 | 0.014 | 0.0525 | 0.948 | ok |
| SeqOneByOne:Atkinson | 50 | `~1` | rand | 0.051 |  | -0.035 | 0.05 | 0.95 | ok |
| SeqOneByOne:Atkinson | 200 | `~1` | rand | 0.057 |  | -0.0075 | 0.05 | 0.95 | ok |
| SeqOneByOne:Atkinson | 1000 | `~1` | rand | 0.055 |  | 0.014 | 0.05 | 0.95 | ok |
| SeqOneByOne:Atkinson | 50 | `~1` | score | 0.046 | 0.954 | -0.035 | 0.1 | 0.9 | ok |
| SeqOneByOne:Atkinson | 200 | `~1` | score | 0.04 | 0.96 | -0.0075 | 0.0625 | 0.938 | ok |
| SeqOneByOne:Atkinson | 1000 | `~1` | score | 0.036 | 0.964 | 0.014 | 0.0525 | 0.948 | ok |
| SeqOneByOne:Atkinson | 50 | `~1` | wald | 0.035 | 0.965 | -0.035 | 0.1 | 0.9 | ok |
| SeqOneByOne:Atkinson | 200 | `~1` | wald | 0.033 | 0.967 | -0.0075 | 0.0625 | 0.938 | ok |
| SeqOneByOne:Atkinson | 1000 | `~1` | wald | 0.034 | 0.966 | 0.014 | 0.0525 | 0.948 | ok |
| SeqOneByOne:Bernoulli | 50 | `~.` | gradient | 0.073 | 0.927 | 0.024 | 0.1 | 0.9 | ok |
| SeqOneByOne:Bernoulli | 200 | `~.` | gradient | 0.049 | 0.951 | 0.012 | 0.0625 | 0.938 | ok |
| SeqOneByOne:Bernoulli | 1000 | `~.` | gradient | 0.041 | 0.959 | -0.04 | 0.0525 | 0.948 | ok |
| SeqOneByOne:Bernoulli | 50 | `~.` | lik_ratio | 0.036 | 0.931 | 0.024 | 0.1 | 0.9 | ok |
| SeqOneByOne:Bernoulli | 200 | `~.` | lik_ratio | 0.048 | 0.952 | 0.012 | 0.0625 | 0.938 | ok |
| SeqOneByOne:Bernoulli | 1000 | `~.` | lik_ratio | 0.043 | 0.957 | -0.04 | 0.0525 | 0.948 | ok |
| SeqOneByOne:Bernoulli | 50 | `~.` | rand | 0.051 |  | 0.024 | 0.05 | 0.95 | ok |
| SeqOneByOne:Bernoulli | 200 | `~.` | rand | 0.047 |  | 0.012 | 0.05 | 0.95 | ok |
| SeqOneByOne:Bernoulli | 1000 | `~.` | rand | 0.039 |  | -0.04 | 0.05 | 0.95 | ok |
| SeqOneByOne:Bernoulli | 50 | `~.` | score | 0.073 | 0.927 | 0.024 | 0.1 | 0.9 | ok |
| SeqOneByOne:Bernoulli | 200 | `~.` | score | 0.056 | 0.944 | 0.012 | 0.0625 | 0.938 | ok |
| SeqOneByOne:Bernoulli | 1000 | `~.` | score | 0.044 | 0.956 | -0.04 | 0.0525 | 0.948 | ok |
| SeqOneByOne:Bernoulli | 50 | `~.` | wald | 0.078 | 0.922 | 0.024 | 0.1 | 0.9 | ok |
| SeqOneByOne:Bernoulli | 200 | `~.` | wald | 0.055 | 0.945 | 0.012 | 0.0625 | 0.938 | ok |
| SeqOneByOne:Bernoulli | 1000 | `~.` | wald | 0.041 | 0.959 | -0.04 | 0.0525 | 0.948 | ok |
| SeqOneByOne:Bernoulli | 50 | `~1` | gradient | 0.071 | 0.929 | 0.019 | 0.1 | 0.9 | ok |
| SeqOneByOne:Bernoulli | 200 | `~1` | gradient | 0.061 | 0.939 | 0.0086 | 0.0625 | 0.938 | ok |
| SeqOneByOne:Bernoulli | 1000 | `~1` | gradient | 0.07 | 0.93 | -0.044 | 0.05 | 0.95 | ok |
| SeqOneByOne:Bernoulli | 50 | `~1` | lik_ratio | 0.051 | 0.929 | 0.019 | 0.1 | 0.9 | ok |
| SeqOneByOne:Bernoulli | 200 | `~1` | lik_ratio | 0.041 | 0.959 | 0.0086 | 0.0625 | 0.938 | ok |
| SeqOneByOne:Bernoulli | 1000 | `~1` | lik_ratio | 0.053 | 0.947 | -0.044 | 0.0525 | 0.948 | ok |
| SeqOneByOne:Bernoulli | 50 | `~1` | rand | 0.048 |  | 0.019 | 0.05 | 0.95 | ok |
| SeqOneByOne:Bernoulli | 200 | `~1` | rand | 0.032 |  | 0.0086 | 0.05 | 0.95 | ok |
| SeqOneByOne:Bernoulli | 1000 | `~1` | rand | 0.041 |  | -0.044 | 0.05 | 0.95 | ok |
| SeqOneByOne:Bernoulli | 50 | `~1` | score | 0.084 | 0.916 | 0.019 | 0.1 | 0.9 | ok |
| SeqOneByOne:Bernoulli | 200 | `~1` | score | 0.045 | 0.955 | 0.0086 | 0.0625 | 0.938 | ok |
| SeqOneByOne:Bernoulli | 1000 | `~1` | score | 0.054 | 0.946 | -0.044 | 0.0525 | 0.948 | ok |
| SeqOneByOne:Bernoulli | 50 | `~1` | wald | 0.066 | 0.934 | 0.019 | 0.1 | 0.9 | ok |
| SeqOneByOne:Bernoulli | 200 | `~1` | wald | 0.039 | 0.961 | 0.0086 | 0.0625 | 0.938 | ok |
| SeqOneByOne:Bernoulli | 1000 | `~1` | wald | 0.052 | 0.948 | -0.044 | 0.0525 | 0.948 | ok |
| SeqOneByOne:Bernoulli@0.2 | 50 | `~.` | gradient | 0.0731 | 0.927 | -0.029 | 0.1 | 0.9 | ok |
| SeqOneByOne:Bernoulli@0.2 | 200 | `~.` | gradient | 0.051 | 0.949 | -0.0032 | 0.0625 | 0.938 | ok |
| SeqOneByOne:Bernoulli@0.2 | 1000 | `~.` | gradient | 0.03 | 0.97 | 0.011 | 0.0525 | 0.948 | ok |
| SeqOneByOne:Bernoulli@0.2 | 50 | `~.` | lik_ratio | 0.023 | 0.906 | -0.029 | 0.1 | 0.9 | ok |
| SeqOneByOne:Bernoulli@0.2 | 200 | `~.` | lik_ratio | 0.055 | 0.945 | -0.0032 | 0.0625 | 0.938 | ok |
| SeqOneByOne:Bernoulli@0.2 | 1000 | `~.` | lik_ratio | 0.032 | 0.968 | 0.011 | 0.0525 | 0.948 | ok |
| SeqOneByOne:Bernoulli@0.2 | 50 | `~.` | rand | 0.049 |  | -0.029 | 0.05 | 0.95 | ok |
| SeqOneByOne:Bernoulli@0.2 | 200 | `~.` | rand | 0.045 |  | -0.0032 | 0.05 | 0.95 | ok |
| SeqOneByOne:Bernoulli@0.2 | 1000 | `~.` | rand | 0.033 |  | 0.011 | 0.05 | 0.95 | ok |
| SeqOneByOne:Bernoulli@0.2 | 50 | `~.` | score | 0.059 | 0.936 | -0.029 | 0.1 | 0.9 | ok |
| SeqOneByOne:Bernoulli@0.2 | 200 | `~.` | score | 0.065 | 0.935 | -0.0032 | 0.0625 | 0.938 | ok |
| SeqOneByOne:Bernoulli@0.2 | 1000 | `~.` | score | 0.034 | 0.966 | 0.011 | 0.0525 | 0.948 | ok |
| SeqOneByOne:Bernoulli@0.2 | 50 | `~.` | wald | 0.0981 | 0.902 | -0.029 | 0.1 | 0.9 | ok |
| SeqOneByOne:Bernoulli@0.2 | 200 | `~.` | wald | 0.066 | 0.934 | -0.0032 | 0.0625 | 0.938 | ok |
| SeqOneByOne:Bernoulli@0.2 | 1000 | `~.` | wald | 0.035 | 0.965 | 0.011 | 0.0525 | 0.948 | ok |
| SeqOneByOne:Bernoulli@0.2 | 50 | `~1` | gradient | 0.0571 | 0.943 | -0.047 | 0.1 | 0.9 | ok |
| SeqOneByOne:Bernoulli@0.2 | 200 | `~1` | gradient | 0.075 | 0.925 | -0.055 | 0.0625 | 0.938 | ok |
| SeqOneByOne:Bernoulli@0.2 | 1000 | `~1` | gradient | 0.061 | 0.939 | -0.015 | 0.0525 | 0.948 | ok |
| SeqOneByOne:Bernoulli@0.2 | 50 | `~1` | lik_ratio | 0.015 | 0.922 | -0.047 | 0.1 | 0.9 | ok |
| SeqOneByOne:Bernoulli@0.2 | 200 | `~1` | lik_ratio | 0.06 | 0.94 | -0.055 | 0.0625 | 0.938 | ok |
| SeqOneByOne:Bernoulli@0.2 | 1000 | `~1` | lik_ratio | 0.037 | 0.963 | -0.015 | 0.0525 | 0.948 | ok |
| SeqOneByOne:Bernoulli@0.2 | 50 | `~1` | rand | 0.037 |  | -0.047 | 0.05 | 0.95 | ok |
| SeqOneByOne:Bernoulli@0.2 | 200 | `~1` | rand | 0.051 |  | -0.055 | 0.05 | 0.95 | ok |
| SeqOneByOne:Bernoulli@0.2 | 1000 | `~1` | rand | 0.031 |  | -0.015 | 0.05 | 0.95 | ok |
| SeqOneByOne:Bernoulli@0.2 | 50 | `~1` | score | 0.066 | 0.928 | -0.047 | 0.1 | 0.9 | ok |
| SeqOneByOne:Bernoulli@0.2 | 200 | `~1` | score | 0.069 | 0.931 | -0.055 | 0.0625 | 0.938 | ok |
| SeqOneByOne:Bernoulli@0.2 | 1000 | `~1` | score | 0.037 | 0.963 | -0.015 | 0.0525 | 0.948 | ok |
| SeqOneByOne:Bernoulli@0.2 | 50 | `~1` | wald | 0.0941 | 0.906 | -0.047 | 0.1 | 0.9 | ok |
| SeqOneByOne:Bernoulli@0.2 | 200 | `~1` | wald | 0.071 | 0.929 | -0.055 | 0.0625 | 0.938 | ok |
| SeqOneByOne:Bernoulli@0.2 | 1000 | `~1` | wald | 0.038 | 0.962 | -0.015 | 0.0525 | 0.948 | ok |
| SeqOneByOne:Efron | 50 | `~.` | gradient | 0.069 | 0.931 | 0.039 | 0.1 | 0.9 | ok |
| SeqOneByOne:Efron | 200 | `~.` | gradient | 0.068 | 0.932 | -0.018 | 0.0625 | 0.938 | ok |
| SeqOneByOne:Efron | 1000 | `~.` | gradient | 0.049 | 0.951 | 0.025 | 0.0525 | 0.948 | ok |
| SeqOneByOne:Efron | 50 | `~.` | lik_ratio | 0.029 | 0.925 | 0.039 | 0.1 | 0.9 | ok |
| SeqOneByOne:Efron | 200 | `~.` | lik_ratio | 0.07 | 0.93 | -0.018 | 0.0625 | 0.938 | ok |
| SeqOneByOne:Efron | 1000 | `~.` | lik_ratio | 0.049 | 0.951 | 0.025 | 0.0525 | 0.948 | ok |
| SeqOneByOne:Efron | 50 | `~.` | rand | 0.044 |  | 0.039 | 0.05 | 0.95 | ok |
| SeqOneByOne:Efron | 200 | `~.` | rand | 0.062 |  | -0.018 | 0.05 | 0.95 | ok |
| SeqOneByOne:Efron | 1000 | `~.` | rand | 0.046 |  | 0.025 | 0.05 | 0.95 | ok |
| SeqOneByOne:Efron | 50 | `~.` | score | 0.064 | 0.936 | 0.039 | 0.1 | 0.9 | ok |
| SeqOneByOne:Efron | 200 | `~.` | score | 0.078 | 0.922 | -0.018 | 0.0625 | 0.938 | ok |
| SeqOneByOne:Efron | 1000 | `~.` | score | 0.051 | 0.949 | 0.025 | 0.05 | 0.95 | ok |
| SeqOneByOne:Efron | 50 | `~.` | wald | 0.081 | 0.919 | 0.039 | 0.1 | 0.9 | ok |
| SeqOneByOne:Efron | 200 | `~.` | wald | 0.076 | 0.924 | -0.018 | 0.0625 | 0.938 | ok |
| SeqOneByOne:Efron | 1000 | `~.` | wald | 0.05 | 0.95 | 0.025 | 0.0525 | 0.948 | ok |
| SeqOneByOne:Efron | 50 | `~1` | gradient | 0.079 | 0.921 | 0.021 | 0.1 | 0.9 | ok |
| SeqOneByOne:Efron | 200 | `~1` | gradient | 0.072 | 0.928 | -0.051 | 0.0625 | 0.938 | ok |
| SeqOneByOne:Efron | 1000 | `~1` | gradient | 0.072 | 0.928 | -0.019 | 0.05 | 0.95 | ok |
| SeqOneByOne:Efron | 50 | `~1` | lik_ratio | 0.055 | 0.922 | 0.021 | 0.1 | 0.9 | ok |
| SeqOneByOne:Efron | 200 | `~1` | lik_ratio | 0.056 | 0.944 | -0.051 | 0.0625 | 0.938 | ok |
| SeqOneByOne:Efron | 1000 | `~1` | lik_ratio | 0.058 | 0.942 | -0.019 | 0.0525 | 0.948 | ok |
| SeqOneByOne:Efron | 50 | `~1` | rand | 0.055 |  | 0.021 | 0.05 | 0.95 | ok |
| SeqOneByOne:Efron | 200 | `~1` | rand | 0.048 |  | -0.051 | 0.05 | 0.95 | ok |
| SeqOneByOne:Efron | 1000 | `~1` | rand | 0.053 |  | -0.019 | 0.05 | 0.95 | ok |
| SeqOneByOne:Efron | 50 | `~1` | score | 0.095 | 0.905 | 0.021 | 0.1 | 0.9 | ok |
| SeqOneByOne:Efron | 200 | `~1` | score | 0.065 | 0.935 | -0.051 | 0.0625 | 0.938 | ok |
| SeqOneByOne:Efron | 1000 | `~1` | score | 0.059 | 0.941 | -0.019 | 0.0525 | 0.948 | ok |
| SeqOneByOne:Efron | 50 | `~1` | wald | 0.07 | 0.93 | 0.021 | 0.1 | 0.9 | ok |
| SeqOneByOne:Efron | 200 | `~1` | wald | 0.055 | 0.945 | -0.051 | 0.0625 | 0.938 | ok |
| SeqOneByOne:Efron | 1000 | `~1` | wald | 0.06 | 0.94 | -0.019 | 0.0525 | 0.948 | ok |
| SeqOneByOne:iBCRD | 50 | `~.` | gradient | 0.057 | 0.943 | 0.013 | 0.1 | 0.9 | ok |
| SeqOneByOne:iBCRD | 200 | `~.` | gradient | 0.056 | 0.944 | -0.0089 | 0.0625 | 0.938 | ok |
| SeqOneByOne:iBCRD | 1000 | `~.` | gradient | 0.055 | 0.945 | 0.024 | 0.0525 | 0.948 | ok |
| SeqOneByOne:iBCRD | 50 | `~.` | lik_ratio | 0.021 | 0.945 | 0.013 | 0.1 | 0.9 | ok |
| SeqOneByOne:iBCRD | 200 | `~.` | lik_ratio | 0.061 | 0.939 | -0.0089 | 0.0625 | 0.938 | ok |
| SeqOneByOne:iBCRD | 1000 | `~.` | lik_ratio | 0.054 | 0.946 | 0.024 | 0.0525 | 0.948 | ok |
| SeqOneByOne:iBCRD | 50 | `~.` | rand | 0.044 |  | 0.013 | 0.05 | 0.95 | ok |
| SeqOneByOne:iBCRD | 200 | `~.` | rand | 0.05 |  | -0.0089 | 0.05 | 0.95 | ok |
| SeqOneByOne:iBCRD | 1000 | `~.` | rand | 0.052 |  | 0.024 | 0.05 | 0.95 | ok |
| SeqOneByOne:iBCRD | 50 | `~.` | score | 0.054 | 0.946 | 0.013 | 0.1 | 0.9 | ok |
| SeqOneByOne:iBCRD | 200 | `~.` | score | 0.069 | 0.931 | -0.0089 | 0.0625 | 0.938 | ok |
| SeqOneByOne:iBCRD | 1000 | `~.` | score | 0.057 | 0.943 | 0.024 | 0.0525 | 0.948 | ok |
| SeqOneByOne:iBCRD | 50 | `~.` | wald | 0.067 | 0.933 | 0.013 | 0.1 | 0.9 | ok |
| SeqOneByOne:iBCRD | 200 | `~.` | wald | 0.066 | 0.934 | -0.0089 | 0.0625 | 0.938 | ok |
| SeqOneByOne:iBCRD | 1000 | `~.` | wald | 0.056 | 0.944 | 0.024 | 0.0525 | 0.948 | ok |
| SeqOneByOne:iBCRD | 50 | `~1` | gradient | 0.069 | 0.931 | -0.0052 | 0.1 | 0.9 | ok |
| SeqOneByOne:iBCRD | 200 | `~1` | gradient | 0.077 | 0.923 | -0.027 | 0.0625 | 0.938 | ok |
| SeqOneByOne:iBCRD | 1000 | `~1` | gradient | 0.071 | 0.929 | 0.031 | 0.05 | 0.95 | ok |
| SeqOneByOne:iBCRD | 50 | `~1` | lik_ratio | 0.046 | 0.925 | -0.0052 | 0.1 | 0.9 | ok |
| SeqOneByOne:iBCRD | 200 | `~1` | lik_ratio | 0.064 | 0.936 | -0.027 | 0.0625 | 0.938 | ok |
| SeqOneByOne:iBCRD | 1000 | `~1` | lik_ratio | 0.053 | 0.947 | 0.031 | 0.0525 | 0.948 | ok |
| SeqOneByOne:iBCRD | 50 | `~1` | rand | 0.045 |  | -0.0052 | 0.05 | 0.95 | ok |
| SeqOneByOne:iBCRD | 200 | `~1` | rand | 0.052 |  | -0.027 | 0.05 | 0.95 | ok |
| SeqOneByOne:iBCRD | 1000 | `~1` | rand | 0.049 |  | 0.031 | 0.05 | 0.95 | ok |
| SeqOneByOne:iBCRD | 50 | `~1` | score | 0.093 | 0.907 | -0.0052 | 0.1 | 0.9 | ok |
| SeqOneByOne:iBCRD | 200 | `~1` | score | 0.07 | 0.93 | -0.027 | 0.0625 | 0.938 | ok |
| SeqOneByOne:iBCRD | 1000 | `~1` | score | 0.056 | 0.944 | 0.031 | 0.0525 | 0.948 | ok |
| SeqOneByOne:iBCRD | 50 | `~1` | wald | 0.074 | 0.926 | -0.0052 | 0.1 | 0.9 | ok |
| SeqOneByOne:iBCRD | 200 | `~1` | wald | 0.064 | 0.936 | -0.027 | 0.0625 | 0.938 | ok |
| SeqOneByOne:iBCRD | 1000 | `~1` | wald | 0.051 | 0.949 | 0.031 | 0.0525 | 0.948 | ok |
| SeqOneByOne:iBCRD@0.2 | 50 | `~.` | gradient | 0.076 | 0.924 | -0.03 | 0.1 | 0.9 | ok |
| SeqOneByOne:iBCRD@0.2 | 200 | `~.` | gradient | 0.061 | 0.939 | -0.0042 | 0.0625 | 0.938 | ok |
| SeqOneByOne:iBCRD@0.2 | 1000 | `~.` | gradient | 0.038 | 0.962 | -0.0018 | 0.0525 | 0.948 | ok |
| SeqOneByOne:iBCRD@0.2 | 50 | `~.` | lik_ratio | 0.019 | 0.908 | -0.03 | 0.1 | 0.9 | ok |
| SeqOneByOne:iBCRD@0.2 | 200 | `~.` | lik_ratio | 0.064 | 0.936 | -0.0042 | 0.0625 | 0.938 | ok |
| SeqOneByOne:iBCRD@0.2 | 1000 | `~.` | lik_ratio | 0.041 | 0.959 | -0.0018 | 0.0525 | 0.948 | ok |
| SeqOneByOne:iBCRD@0.2 | 50 | `~.` | rand | 0.047 |  | -0.03 | 0.05 | 0.95 | ok |
| SeqOneByOne:iBCRD@0.2 | 200 | `~.` | rand | 0.055 |  | -0.0042 | 0.05 | 0.95 | ok |
| SeqOneByOne:iBCRD@0.2 | 1000 | `~.` | rand | 0.041 |  | -0.0018 | 0.05 | 0.95 | ok |
| SeqOneByOne:iBCRD@0.2 | 50 | `~.` | score | 0.056 | 0.946 | -0.03 | 0.1 | 0.9 | ok |
| SeqOneByOne:iBCRD@0.2 | 200 | `~.` | score | 0.071 | 0.929 | -0.0042 | 0.0625 | 0.938 | ok |
| SeqOneByOne:iBCRD@0.2 | 1000 | `~.` | score | 0.042 | 0.958 | -0.0018 | 0.0525 | 0.948 | ok |
| SeqOneByOne:iBCRD@0.2 | 50 | `~.` | wald | 0.095 | 0.905 | -0.03 | 0.1 | 0.9 | ok |
| SeqOneByOne:iBCRD@0.2 | 200 | `~.` | wald | 0.078 | 0.922 | -0.0042 | 0.0625 | 0.938 | ok |
| SeqOneByOne:iBCRD@0.2 | 1000 | `~.` | wald | 0.041 | 0.959 | -0.0018 | 0.0525 | 0.948 | ok |
| SeqOneByOne:iBCRD@0.2 | 50 | `~1` | gradient | 0.066 | 0.934 | -0.026 | 0.1 | 0.9 | ok |
| SeqOneByOne:iBCRD@0.2 | 200 | `~1` | gradient | 0.073 | 0.927 | -0.044 | 0.0625 | 0.938 | ok |
| SeqOneByOne:iBCRD@0.2 | 1000 | `~1` | gradient | 0.067 | 0.933 | -0.017 | 0.05 | 0.95 | ok |
| SeqOneByOne:iBCRD@0.2 | 50 | `~1` | lik_ratio | 0.027 | 0.919 | -0.026 | 0.1 | 0.9 | ok |
| SeqOneByOne:iBCRD@0.2 | 200 | `~1` | lik_ratio | 0.056 | 0.944 | -0.044 | 0.0625 | 0.938 | ok |
| SeqOneByOne:iBCRD@0.2 | 1000 | `~1` | lik_ratio | 0.042 | 0.958 | -0.017 | 0.0525 | 0.948 | ok |
| SeqOneByOne:iBCRD@0.2 | 50 | `~1` | rand | 0.047 |  | -0.026 | 0.05 | 0.95 | ok |
| SeqOneByOne:iBCRD@0.2 | 200 | `~1` | rand | 0.047 |  | -0.044 | 0.05 | 0.95 | ok |
| SeqOneByOne:iBCRD@0.2 | 1000 | `~1` | rand | 0.039 |  | -0.017 | 0.05 | 0.95 | ok |
| SeqOneByOne:iBCRD@0.2 | 50 | `~1` | score | 0.081 | 0.921 | -0.026 | 0.1 | 0.9 | ok |
| SeqOneByOne:iBCRD@0.2 | 200 | `~1` | score | 0.067 | 0.933 | -0.044 | 0.0625 | 0.938 | ok |
| SeqOneByOne:iBCRD@0.2 | 1000 | `~1` | score | 0.044 | 0.956 | -0.017 | 0.0525 | 0.948 | ok |
| SeqOneByOne:iBCRD@0.2 | 50 | `~1` | wald | 0.093 | 0.907 | -0.026 | 0.1 | 0.9 | ok |
| SeqOneByOne:iBCRD@0.2 | 200 | `~1` | wald | 0.063 | 0.937 | -0.044 | 0.0625 | 0.938 | ok |
| SeqOneByOne:iBCRD@0.2 | 1000 | `~1` | wald | 0.044 | 0.956 | -0.017 | 0.0525 | 0.948 | ok |
| SeqOneByOne:KK14 | 50 | `~.` | gradient | 0.084 | 0.916 | -0.019 | 0.1 | 0.9 | ok |
| SeqOneByOne:KK14 | 200 | `~.` | gradient | 0.056 | 0.944 | 0.0014 | 0.0625 | 0.938 | ok |
| SeqOneByOne:KK14 | 1000 | `~.` | gradient | 0.057 | 0.943 | -0.0047 | 0.0525 | 0.948 | ok |
| SeqOneByOne:KK14 | 50 | `~.` | lik_ratio | 0.036 | 0.918 | -0.019 | 0.1 | 0.9 | ok |
| SeqOneByOne:KK14 | 200 | `~.` | lik_ratio | 0.052 | 0.948 | 0.0014 | 0.0625 | 0.938 | ok |
| SeqOneByOne:KK14 | 1000 | `~.` | lik_ratio | 0.058 | 0.942 | -0.0047 | 0.0525 | 0.948 | ok |
| SeqOneByOne:KK14 | 50 | `~.` | rand | 0.055 |  | -0.019 | 0.05 | 0.95 | ok |
| SeqOneByOne:KK14 | 200 | `~.` | rand | 0.049 |  | 0.0014 | 0.05 | 0.95 | ok |
| SeqOneByOne:KK14 | 1000 | `~.` | rand | 0.052 |  | -0.0047 | 0.05 | 0.95 | ok |
| SeqOneByOne:KK14 | 50 | `~.` | score | 0.078 | 0.922 | -0.019 | 0.1 | 0.9 | ok |
| SeqOneByOne:KK14 | 200 | `~.` | score | 0.06 | 0.94 | 0.0014 | 0.0625 | 0.938 | ok |
| SeqOneByOne:KK14 | 1000 | `~.` | score | 0.059 | 0.941 | -0.0047 | 0.0525 | 0.948 | ok |
| SeqOneByOne:KK14 | 50 | `~.` | wald | 0.074 | 0.926 | -0.019 | 0.1 | 0.9 | ok |
| SeqOneByOne:KK14 | 200 | `~.` | wald | 0.052 | 0.948 | 0.0014 | 0.0625 | 0.938 | ok |
| SeqOneByOne:KK14 | 1000 | `~.` | wald | 0.055 | 0.945 | -0.0047 | 0.0525 | 0.948 | ok |
| SeqOneByOne:KK14 | 50 | `~1` | gradient | 0.053 | 0.947 | -0.021 | 0.1 | 0.9 | ok |
| SeqOneByOne:KK14 | 200 | `~1` | gradient | 0.041 | 0.959 | 0.024 | 0.0625 | 0.938 | ok |
| SeqOneByOne:KK14 | 1000 | `~1` | gradient | 0.036 | 0.964 | -0.02 | 0.0525 | 0.948 | ok |
| SeqOneByOne:KK14 | 50 | `~1` | lik_ratio | 0.037 | 0.944 | -0.021 | 0.1 | 0.9 | ok |
| SeqOneByOne:KK14 | 200 | `~1` | lik_ratio | 0.03 | 0.97 | 0.024 | 0.0625 | 0.938 | ok |
| SeqOneByOne:KK14 | 1000 | `~1` | lik_ratio | 0.026 | 0.974 | -0.02 | 0.0525 | 0.948 | ok |
| SeqOneByOne:KK14 | 50 | `~1` | rand | 0.051 |  | -0.021 | 0.05 | 0.95 | ok |
| SeqOneByOne:KK14 | 200 | `~1` | rand | 0.037 |  | 0.024 | 0.05 | 0.95 | ok |
| SeqOneByOne:KK14 | 1000 | `~1` | rand | 0.043 |  | -0.02 | 0.05 | 0.95 | ok |
| SeqOneByOne:KK14 | 50 | `~1` | score | 0.067 | 0.933 | -0.021 | 0.1 | 0.9 | ok |
| SeqOneByOne:KK14 | 200 | `~1` | score | 0.037 | 0.963 | 0.024 | 0.0625 | 0.938 | ok |
| SeqOneByOne:KK14 | 1000 | `~1` | score | 0.027 | 0.973 | -0.02 | 0.0525 | 0.948 | ok |
| SeqOneByOne:KK14 | 50 | `~1` | wald | 0.058 | 0.942 | -0.021 | 0.1 | 0.9 | ok |
| SeqOneByOne:KK14 | 200 | `~1` | wald | 0.047 | 0.953 | 0.024 | 0.0625 | 0.938 | ok |
| SeqOneByOne:KK14 | 1000 | `~1` | wald | 0.051 | 0.949 | -0.02 | 0.0525 | 0.948 | ok |
| SeqOneByOne:KK21 | 50 | `~.` | gradient | 0.073 | 0.927 | -0.053 | 0.1 | 0.9 | ok |
| SeqOneByOne:KK21 | 200 | `~.` | gradient | 0.065 | 0.935 | 0.036 | 0.0625 | 0.938 | ok |
| SeqOneByOne:KK21 | 1000 | `~.` | gradient | 0.055 | 0.945 | 0.002 | 0.0525 | 0.948 | ok |
| SeqOneByOne:KK21 | 50 | `~.` | lik_ratio | 0.041 | 0.921 | -0.053 | 0.1 | 0.9 | ok |
| SeqOneByOne:KK21 | 200 | `~.` | lik_ratio | 0.063 | 0.937 | 0.036 | 0.0625 | 0.938 | ok |
| SeqOneByOne:KK21 | 1000 | `~.` | lik_ratio | 0.053 | 0.947 | 0.002 | 0.0525 | 0.948 | ok |
| SeqOneByOne:KK21 | 50 | `~.` | rand | 0.048 |  | -0.053 | 0.05 | 0.95 | ok |
| SeqOneByOne:KK21 | 200 | `~.` | rand | 0.058 |  | 0.036 | 0.05 | 0.95 | ok |
| SeqOneByOne:KK21 | 1000 | `~.` | rand | 0.046 |  | 0.002 | 0.05 | 0.95 | ok |
| SeqOneByOne:KK21 | 50 | `~.` | score | 0.072 | 0.928 | -0.053 | 0.1 | 0.9 | ok |
| SeqOneByOne:KK21 | 200 | `~.` | score | 0.07 | 0.93 | 0.036 | 0.0625 | 0.938 | ok |
| SeqOneByOne:KK21 | 1000 | `~.` | score | 0.055 | 0.945 | 0.002 | 0.0525 | 0.948 | ok |
| SeqOneByOne:KK21 | 50 | `~.` | wald | 0.06 | 0.94 | -0.053 | 0.1 | 0.9 | ok |
| SeqOneByOne:KK21 | 200 | `~.` | wald | 0.064 | 0.936 | 0.036 | 0.0625 | 0.938 | ok |
| SeqOneByOne:KK21 | 1000 | `~.` | wald | 0.052 | 0.948 | 0.002 | 0.0525 | 0.948 | ok |
| SeqOneByOne:KK21 | 50 | `~1` | gradient | 0.049 | 0.951 | -0.021 | 0.1 | 0.9 | ok |
| SeqOneByOne:KK21 | 200 | `~1` | gradient | 0.038 | 0.962 | 0.033 | 0.0625 | 0.938 | ok |
| SeqOneByOne:KK21 | 1000 | `~1` | gradient | 0.032 | 0.968 | 0.0038 | 0.0525 | 0.948 | ok |
| SeqOneByOne:KK21 | 50 | `~1` | lik_ratio | 0.032 | 0.948 | -0.021 | 0.1 | 0.9 | ok |
| SeqOneByOne:KK21 | 200 | `~1` | lik_ratio | 0.025 | 0.975 | 0.033 | 0.0625 | 0.938 | ok |
| SeqOneByOne:KK21 | 1000 | `~1` | lik_ratio | 0.023 | 0.977 | 0.0038 | 0.0525 | 0.948 | ok |
| SeqOneByOne:KK21 | 50 | `~1` | rand | 0.041 |  | -0.021 | 0.05 | 0.95 | ok |
| SeqOneByOne:KK21 | 200 | `~1` | rand | 0.045 |  | 0.033 | 0.05 | 0.95 | ok |
| SeqOneByOne:KK21 | 1000 | `~1` | rand | 0.047 |  | 0.0038 | 0.05 | 0.95 | ok |
| SeqOneByOne:KK21 | 50 | `~1` | score | 0.06 | 0.94 | -0.021 | 0.1 | 0.9 | ok |
| SeqOneByOne:KK21 | 200 | `~1` | score | 0.029 | 0.971 | 0.033 | 0.0625 | 0.938 | ok |
| SeqOneByOne:KK21 | 1000 | `~1` | score | 0.023 | 0.977 | 0.0038 | 0.0525 | 0.948 | ok |
| SeqOneByOne:KK21 | 50 | `~1` | wald | 0.06 | 0.94 | -0.021 | 0.1 | 0.9 | ok |
| SeqOneByOne:KK21 | 200 | `~1` | wald | 0.046 | 0.954 | 0.033 | 0.0625 | 0.938 | ok |
| SeqOneByOne:KK21 | 1000 | `~1` | wald | 0.051 | 0.949 | 0.0038 | 0.0525 | 0.948 | ok |
| SeqOneByOne:KK21stepwise | 50 | `~.` | gradient | 0.058 | 0.942 | -0.029 | 0.1 | 0.9 | ok |
| SeqOneByOne:KK21stepwise | 200 | `~.` | gradient | 0.045 | 0.955 | 0.045 | 0.0625 | 0.938 | ok |
| SeqOneByOne:KK21stepwise | 1000 | `~.` | gradient | 0.046 | 0.954 | 0.014 | 0.0525 | 0.948 | ok |
| SeqOneByOne:KK21stepwise | 50 | `~.` | lik_ratio | 0.031 | 0.939 | -0.029 | 0.1 | 0.9 | ok |
| SeqOneByOne:KK21stepwise | 200 | `~.` | lik_ratio | 0.051 | 0.949 | 0.045 | 0.0625 | 0.938 | ok |
| SeqOneByOne:KK21stepwise | 1000 | `~.` | lik_ratio | 0.049 | 0.951 | 0.014 | 0.0525 | 0.948 | ok |
| SeqOneByOne:KK21stepwise | 50 | `~.` | rand | 0.039 |  | -0.029 | 0.05 | 0.95 | ok |
| SeqOneByOne:KK21stepwise | 200 | `~.` | rand | 0.041 |  | 0.045 | 0.05 | 0.95 | ok |
| SeqOneByOne:KK21stepwise | 1000 | `~.` | rand | 0.043 |  | 0.014 | 0.05 | 0.95 | ok |
| SeqOneByOne:KK21stepwise | 50 | `~.` | score | 0.055 | 0.945 | -0.029 | 0.1 | 0.9 | ok |
| SeqOneByOne:KK21stepwise | 200 | `~.` | score | 0.06 | 0.94 | 0.045 | 0.0625 | 0.938 | ok |
| SeqOneByOne:KK21stepwise | 1000 | `~.` | score | 0.051 | 0.949 | 0.014 | 0.0525 | 0.948 | ok |
| SeqOneByOne:KK21stepwise | 50 | `~.` | wald | 0.057 | 0.943 | -0.029 | 0.1 | 0.9 | ok |
| SeqOneByOne:KK21stepwise | 200 | `~.` | wald | 0.053 | 0.947 | 0.045 | 0.0625 | 0.938 | ok |
| SeqOneByOne:KK21stepwise | 1000 | `~.` | wald | 0.047 | 0.953 | 0.014 | 0.0525 | 0.948 | ok |
| SeqOneByOne:KK21stepwise | 50 | `~1` | gradient | 0.054 | 0.946 | 0.0022 | 0.1 | 0.9 | ok |
| SeqOneByOne:KK21stepwise | 200 | `~1` | gradient | 0.05 | 0.95 | 0.05 | 0.0625 | 0.938 | ok |
| SeqOneByOne:KK21stepwise | 1000 | `~1` | gradient | 0.033 | 0.967 | 0.019 | 0.0525 | 0.948 | ok |
| SeqOneByOne:KK21stepwise | 50 | `~1` | lik_ratio | 0.034 | 0.948 | 0.0022 | 0.1 | 0.9 | ok |
| SeqOneByOne:KK21stepwise | 200 | `~1` | lik_ratio | 0.028 | 0.972 | 0.05 | 0.0625 | 0.938 | ok |
| SeqOneByOne:KK21stepwise | 1000 | `~1` | lik_ratio | 0.021 | 0.979 | 0.019 | 0.0525 | 0.948 | ok |
| SeqOneByOne:KK21stepwise | 50 | `~1` | rand | 0.052 |  | 0.0022 | 0.05 | 0.95 | ok |
| SeqOneByOne:KK21stepwise | 200 | `~1` | rand | 0.05 |  | 0.05 | 0.05 | 0.95 | ok |
| SeqOneByOne:KK21stepwise | 1000 | `~1` | rand | 0.046 |  | 0.019 | 0.05 | 0.95 | ok |
| SeqOneByOne:KK21stepwise | 50 | `~1` | score | 0.063 | 0.937 | 0.0022 | 0.1 | 0.9 | ok |
| SeqOneByOne:KK21stepwise | 200 | `~1` | score | 0.037 | 0.963 | 0.05 | 0.0625 | 0.938 | ok |
| SeqOneByOne:KK21stepwise | 1000 | `~1` | score | 0.022 | 0.978 | 0.019 | 0.0525 | 0.948 | ok |
| SeqOneByOne:KK21stepwise | 50 | `~1` | wald | 0.062 | 0.938 | 0.0022 | 0.1 | 0.9 | ok |
| SeqOneByOne:KK21stepwise | 200 | `~1` | wald | 0.06 | 0.94 | 0.05 | 0.0625 | 0.938 | ok |
| SeqOneByOne:KK21stepwise | 1000 | `~1` | wald | 0.043 | 0.957 | 0.019 | 0.0525 | 0.948 | ok |
| SeqOneByOne:PocockSimon | 50 | `~.` | gradient | 0.086 | 0.914 | 0.0098 | 0.1 | 0.9 | ok |
| SeqOneByOne:PocockSimon | 200 | `~.` | gradient | 0.048 | 0.952 | -0.031 | 0.0625 | 0.938 | ok |
| SeqOneByOne:PocockSimon | 1000 | `~.` | gradient | 0.049 | 0.951 | 0.011 | 0.0525 | 0.948 | ok |
| SeqOneByOne:PocockSimon | 50 | `~.` | lik_ratio | 0.035 | 0.92 | 0.0098 | 0.1 | 0.9 | ok |
| SeqOneByOne:PocockSimon | 200 | `~.` | lik_ratio | 0.05 | 0.95 | -0.031 | 0.0625 | 0.938 | ok |
| SeqOneByOne:PocockSimon | 1000 | `~.` | lik_ratio | 0.05 | 0.95 | 0.011 | 0.0525 | 0.948 | ok |
| SeqOneByOne:PocockSimon | 50 | `~.` | rand | 0.044 |  | 0.0098 | 0.05 | 0.95 | ok |
| SeqOneByOne:PocockSimon | 200 | `~.` | rand | 0.039 |  | -0.031 | 0.05 | 0.95 | ok |
| SeqOneByOne:PocockSimon | 1000 | `~.` | rand | 0.043 |  | 0.011 | 0.05 | 0.95 | ok |
| SeqOneByOne:PocockSimon | 50 | `~.` | score | 0.075 | 0.925 | 0.0098 | 0.1 | 0.9 | ok |
| SeqOneByOne:PocockSimon | 200 | `~.` | score | 0.054 | 0.946 | -0.031 | 0.0625 | 0.938 | ok |
| SeqOneByOne:PocockSimon | 1000 | `~.` | score | 0.05 | 0.95 | 0.011 | 0.0525 | 0.948 | ok |
| SeqOneByOne:PocockSimon | 50 | `~.` | wald | 0.092 | 0.908 | 0.0098 | 0.1 | 0.9 | ok |
| SeqOneByOne:PocockSimon | 200 | `~.` | wald | 0.054 | 0.946 | -0.031 | 0.0625 | 0.938 | ok |
| SeqOneByOne:PocockSimon | 1000 | `~.` | wald | 0.049 | 0.951 | 0.011 | 0.0525 | 0.948 | ok |
| SeqOneByOne:PocockSimon | 50 | `~1` | gradient | 0.054 | 0.946 | -0.0022 | 0.1 | 0.9 | ok |
| SeqOneByOne:PocockSimon | 200 | `~1` | gradient | 0.073 | 0.927 | -0.05 | 0.0625 | 0.938 | ok |
| SeqOneByOne:PocockSimon | 1000 | `~1` | gradient | 0.07 | 0.93 | -0.006 | 0.05 | 0.95 | ok |
| SeqOneByOne:PocockSimon | 50 | `~1` | lik_ratio | 0.042 | 0.941 | -0.0022 | 0.1 | 0.9 | ok |
| SeqOneByOne:PocockSimon | 200 | `~1` | lik_ratio | 0.058 | 0.942 | -0.05 | 0.0625 | 0.938 | ok |
| SeqOneByOne:PocockSimon | 1000 | `~1` | lik_ratio | 0.048 | 0.952 | -0.006 | 0.0525 | 0.948 | ok |
| SeqOneByOne:PocockSimon | 50 | `~1` | rand | 0.041 |  | -0.0022 | 0.05 | 0.95 | ok |
| SeqOneByOne:PocockSimon | 200 | `~1` | rand | 0.053 |  | -0.05 | 0.05 | 0.95 | ok |
| SeqOneByOne:PocockSimon | 1000 | `~1` | rand | 0.046 |  | -0.006 | 0.05 | 0.95 | ok |
| SeqOneByOne:PocockSimon | 50 | `~1` | score | 0.069 | 0.931 | -0.0022 | 0.1 | 0.9 | ok |
| SeqOneByOne:PocockSimon | 200 | `~1` | score | 0.064 | 0.936 | -0.05 | 0.0625 | 0.938 | ok |
| SeqOneByOne:PocockSimon | 1000 | `~1` | score | 0.05 | 0.95 | -0.006 | 0.0525 | 0.948 | ok |
| SeqOneByOne:PocockSimon | 50 | `~1` | wald | 0.052 | 0.948 | -0.0022 | 0.1 | 0.9 | ok |
| SeqOneByOne:PocockSimon | 200 | `~1` | wald | 0.052 | 0.948 | -0.05 | 0.0625 | 0.938 | ok |
| SeqOneByOne:PocockSimon | 1000 | `~1` | wald | 0.046 | 0.954 | -0.006 | 0.0525 | 0.948 | ok |
| SeqOneByOne:RandomBlockSize | 50 | `~.` | gradient | 0.087 | 0.913 | 0.021 | 0.1 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize | 200 | `~.` | gradient | 0.044 | 0.956 | -0.0033 | 0.0625 | 0.938 | ok |
| SeqOneByOne:RandomBlockSize | 1000 | `~.` | gradient | 0.046 | 0.954 | 0.0011 | 0.0525 | 0.948 | ok |
| SeqOneByOne:RandomBlockSize | 50 | `~.` | lik_ratio | 0.03 | 0.913 | 0.021 | 0.1 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize | 200 | `~.` | lik_ratio | 0.044 | 0.956 | -0.0033 | 0.0625 | 0.938 | ok |
| SeqOneByOne:RandomBlockSize | 1000 | `~.` | lik_ratio | 0.046 | 0.954 | 0.0011 | 0.0525 | 0.948 | ok |
| SeqOneByOne:RandomBlockSize | 50 | `~.` | rand | 0.065 |  | 0.021 | 0.05 | 0.95 | ok |
| SeqOneByOne:RandomBlockSize | 200 | `~.` | rand | 0.045 |  | -0.0033 | 0.05 | 0.95 | ok |
| SeqOneByOne:RandomBlockSize | 1000 | `~.` | rand | 0.049 |  | 0.0011 | 0.05 | 0.95 | ok |
| SeqOneByOne:RandomBlockSize | 50 | `~.` | score | 0.075 | 0.925 | 0.021 | 0.1 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize | 200 | `~.` | score | 0.052 | 0.948 | -0.0033 | 0.0625 | 0.938 | ok |
| SeqOneByOne:RandomBlockSize | 1000 | `~.` | score | 0.047 | 0.953 | 0.0011 | 0.0525 | 0.948 | ok |
| SeqOneByOne:RandomBlockSize | 50 | `~.` | wald | 0.096 | 0.904 | 0.021 | 0.1 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize | 200 | `~.` | wald | 0.054 | 0.946 | -0.0033 | 0.0625 | 0.938 | ok |
| SeqOneByOne:RandomBlockSize | 1000 | `~.` | wald | 0.048 | 0.952 | 0.0011 | 0.0525 | 0.948 | ok |
| SeqOneByOne:RandomBlockSize | 50 | `~1` | gradient | 0.066 | 0.934 | -0.016 | 0.1 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize | 200 | `~1` | gradient | 0.067 | 0.933 | -0.0075 | 0.0625 | 0.938 | ok |
| SeqOneByOne:RandomBlockSize | 1000 | `~1` | gradient | 0.077 | 0.923 | -0.017 | 0.05 | 0.95 | ok |
| SeqOneByOne:RandomBlockSize | 50 | `~1` | lik_ratio | 0.046 | 0.932 | -0.016 | 0.1 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize | 200 | `~1` | lik_ratio | 0.053 | 0.947 | -0.0075 | 0.0625 | 0.938 | ok |
| SeqOneByOne:RandomBlockSize | 1000 | `~1` | lik_ratio | 0.053 | 0.947 | -0.017 | 0.0525 | 0.948 | ok |
| SeqOneByOne:RandomBlockSize | 50 | `~1` | rand | 0.057 |  | -0.016 | 0.05 | 0.95 | ok |
| SeqOneByOne:RandomBlockSize | 200 | `~1` | rand | 0.053 |  | -0.0075 | 0.05 | 0.95 | ok |
| SeqOneByOne:RandomBlockSize | 1000 | `~1` | rand | 0.049 |  | -0.017 | 0.05 | 0.95 | ok |
| SeqOneByOne:RandomBlockSize | 50 | `~1` | score | 0.081 | 0.919 | -0.016 | 0.1 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize | 200 | `~1` | score | 0.06 | 0.94 | -0.0075 | 0.0625 | 0.938 | ok |
| SeqOneByOne:RandomBlockSize | 1000 | `~1` | score | 0.056 | 0.944 | -0.017 | 0.0525 | 0.948 | ok |
| SeqOneByOne:RandomBlockSize | 50 | `~1` | wald | 0.066 | 0.934 | -0.016 | 0.1 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize | 200 | `~1` | wald | 0.053 | 0.947 | -0.0075 | 0.0625 | 0.938 | ok |
| SeqOneByOne:RandomBlockSize | 1000 | `~1` | wald | 0.053 | 0.947 | -0.017 | 0.0525 | 0.948 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | `~.` | gradient | 0.077 | 0.923 | -0.054 | 0.1 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | `~.` | gradient | 0.055 | 0.945 | -0.012 | 0.0625 | 0.938 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 1000 | `~.` | gradient | 0.048 | 0.952 | -0.033 | 0.0525 | 0.948 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | `~.` | lik_ratio | 0.024 | 0.898 | -0.054 | 0.1 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | `~.` | lik_ratio | 0.054 | 0.946 | -0.012 | 0.0625 | 0.938 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 1000 | `~.` | lik_ratio | 0.052 | 0.948 | -0.033 | 0.0525 | 0.948 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | `~.` | rand | 0.05 |  | -0.054 | 0.05 | 0.95 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | `~.` | rand | 0.05 |  | -0.012 | 0.05 | 0.95 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 1000 | `~.` | rand | 0.041 |  | -0.033 | 0.05 | 0.95 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | `~.` | score | 0.067 | 0.929 | -0.054 | 0.1 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | `~.` | score | 0.057 | 0.943 | -0.012 | 0.0625 | 0.938 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 1000 | `~.` | score | 0.053 | 0.947 | -0.033 | 0.0525 | 0.948 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | `~.` | wald | 0.107 | 0.893 | -0.054 | 0.1 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | `~.` | wald | 0.064 | 0.936 | -0.012 | 0.0625 | 0.938 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 1000 | `~.` | wald | 0.054 | 0.946 | -0.033 | 0.0525 | 0.948 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | `~1` | gradient | 0.066 | 0.934 | -0.037 | 0.1 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | `~1` | gradient | 0.074 | 0.926 | 0.027 | 0.0625 | 0.938 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 1000 | `~1` | gradient | 0.073 | 0.927 | -0.024 | 0.05 | 0.95 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | `~1` | lik_ratio | 0.031 | 0.913 | -0.037 | 0.1 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | `~1` | lik_ratio | 0.05 | 0.95 | 0.027 | 0.0625 | 0.938 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 1000 | `~1` | lik_ratio | 0.05 | 0.95 | -0.024 | 0.0525 | 0.948 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | `~1` | rand | 0.052 |  | -0.037 | 0.05 | 0.95 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | `~1` | rand | 0.047 |  | 0.027 | 0.05 | 0.95 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 1000 | `~1` | rand | 0.06 |  | -0.024 | 0.05 | 0.95 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | `~1` | score | 0.08 | 0.92 | -0.037 | 0.1 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | `~1` | score | 0.062 | 0.938 | 0.027 | 0.0625 | 0.938 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 1000 | `~1` | score | 0.05 | 0.95 | -0.024 | 0.0525 | 0.948 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | `~1` | wald | 0.094 | 0.906 | -0.037 | 0.1 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | `~1` | wald | 0.064 | 0.936 | 0.027 | 0.0625 | 0.938 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 1000 | `~1` | wald | 0.051 | 0.949 | -0.024 | 0.0525 | 0.948 | ok |
| SeqOneByOne:SPBR | 50 | `~.` | gradient | 0.083 | 0.917 | 0.017 | 0.1 | 0.9 | ok |
| SeqOneByOne:SPBR | 200 | `~.` | gradient | 0.057 | 0.943 | 0.032 | 0.0625 | 0.938 | ok |
| SeqOneByOne:SPBR | 1000 | `~.` | gradient | 0.056 | 0.944 | 0.029 | 0.0525 | 0.948 | ok |
| SeqOneByOne:SPBR | 50 | `~.` | lik_ratio | 0.04 | 0.913 | 0.017 | 0.1 | 0.9 | ok |
| SeqOneByOne:SPBR | 200 | `~.` | lik_ratio | 0.058 | 0.942 | 0.032 | 0.0625 | 0.938 | ok |
| SeqOneByOne:SPBR | 1000 | `~.` | lik_ratio | 0.057 | 0.943 | 0.029 | 0.0525 | 0.948 | ok |
| SeqOneByOne:SPBR | 50 | `~.` | rand | 0.069 |  | 0.017 | 0.05 | 0.95 | ok |
| SeqOneByOne:SPBR | 200 | `~.` | rand | 0.044 |  | 0.032 | 0.05 | 0.95 | ok |
| SeqOneByOne:SPBR | 1000 | `~.` | rand | 0.054 |  | 0.029 | 0.05 | 0.95 | ok |
| SeqOneByOne:SPBR | 50 | `~.` | score | 0.083 | 0.917 | 0.017 | 0.1 | 0.9 | ok |
| SeqOneByOne:SPBR | 200 | `~.` | score | 0.063 | 0.937 | 0.032 | 0.0625 | 0.938 | ok |
| SeqOneByOne:SPBR | 1000 | `~.` | score | 0.058 | 0.942 | 0.029 | 0.0525 | 0.948 | ok |
| SeqOneByOne:SPBR | 50 | `~.` | wald | 0.092 | 0.908 | 0.017 | 0.1 | 0.9 | ok |
| SeqOneByOne:SPBR | 200 | `~.` | wald | 0.062 | 0.938 | 0.032 | 0.0625 | 0.938 | ok |
| SeqOneByOne:SPBR | 1000 | `~.` | wald | 0.057 | 0.943 | 0.029 | 0.0525 | 0.948 | ok |
| SeqOneByOne:SPBR | 50 | `~1` | gradient | 0.065 | 0.935 | 0.0092 | 0.1 | 0.9 | ok |
| SeqOneByOne:SPBR | 200 | `~1` | gradient | 0.058 | 0.942 | 0.023 | 0.0625 | 0.938 | ok |
| SeqOneByOne:SPBR | 1000 | `~1` | gradient | 0.061 | 0.939 | 0.031 | 0.0525 | 0.948 | ok |
| SeqOneByOne:SPBR | 50 | `~1` | lik_ratio | 0.05 | 0.926 | 0.0092 | 0.1 | 0.9 | ok |
| SeqOneByOne:SPBR | 200 | `~1` | lik_ratio | 0.046 | 0.954 | 0.023 | 0.0625 | 0.938 | ok |
| SeqOneByOne:SPBR | 1000 | `~1` | lik_ratio | 0.041 | 0.959 | 0.031 | 0.0525 | 0.948 | ok |
| SeqOneByOne:SPBR | 50 | `~1` | rand | 0.054 |  | 0.0092 | 0.05 | 0.95 | ok |
| SeqOneByOne:SPBR | 200 | `~1` | rand | 0.045 |  | 0.023 | 0.05 | 0.95 | ok |
| SeqOneByOne:SPBR | 1000 | `~1` | rand | 0.047 |  | 0.031 | 0.05 | 0.95 | ok |
| SeqOneByOne:SPBR | 50 | `~1` | score | 0.082 | 0.918 | 0.0092 | 0.1 | 0.9 | ok |
| SeqOneByOne:SPBR | 200 | `~1` | score | 0.055 | 0.945 | 0.023 | 0.0625 | 0.938 | ok |
| SeqOneByOne:SPBR | 1000 | `~1` | score | 0.042 | 0.958 | 0.031 | 0.0525 | 0.948 | ok |
| SeqOneByOne:SPBR | 50 | `~1` | wald | 0.064 | 0.936 | 0.0092 | 0.1 | 0.9 | ok |
| SeqOneByOne:SPBR | 200 | `~1` | wald | 0.045 | 0.955 | 0.023 | 0.0625 | 0.938 | ok |
| SeqOneByOne:SPBR | 1000 | `~1` | wald | 0.042 | 0.958 | 0.031 | 0.0525 | 0.948 | ok |
| SeqOneByOne:SPBR@0.2 | 50 | `~.` | gradient | 0.072 | 0.928 | -0.037 | 0.1 | 0.9 | ok |
| SeqOneByOne:SPBR@0.2 | 200 | `~.` | gradient | 0.049 | 0.951 | -0.045 | 0.0625 | 0.938 | ok |
| SeqOneByOne:SPBR@0.2 | 1000 | `~.` | gradient | 0.043 | 0.957 | 0.0065 | 0.0525 | 0.948 | ok |
| SeqOneByOne:SPBR@0.2 | 50 | `~.` | lik_ratio | 0.021 | 0.912 | -0.037 | 0.1 | 0.9 | ok |
| SeqOneByOne:SPBR@0.2 | 200 | `~.` | lik_ratio | 0.054 | 0.946 | -0.045 | 0.0625 | 0.938 | ok |
| SeqOneByOne:SPBR@0.2 | 1000 | `~.` | lik_ratio | 0.046 | 0.954 | 0.0065 | 0.0525 | 0.948 | ok |
| SeqOneByOne:SPBR@0.2 | 50 | `~.` | rand | 0.052 |  | -0.037 | 0.05 | 0.95 | ok |
| SeqOneByOne:SPBR@0.2 | 200 | `~.` | rand | 0.046 |  | -0.045 | 0.05 | 0.95 | ok |
| SeqOneByOne:SPBR@0.2 | 1000 | `~.` | rand | 0.042 |  | 0.0065 | 0.05 | 0.95 | ok |
| SeqOneByOne:SPBR@0.2 | 50 | `~.` | score | 0.065 | 0.934 | -0.037 | 0.1 | 0.9 | ok |
| SeqOneByOne:SPBR@0.2 | 200 | `~.` | score | 0.057 | 0.943 | -0.045 | 0.0625 | 0.938 | ok |
| SeqOneByOne:SPBR@0.2 | 1000 | `~.` | score | 0.044 | 0.956 | 0.0065 | 0.0525 | 0.948 | ok |
| SeqOneByOne:SPBR@0.2 | 50 | `~.` | wald | 0.096 | 0.904 | -0.037 | 0.1 | 0.9 | ok |
| SeqOneByOne:SPBR@0.2 | 200 | `~.` | wald | 0.063 | 0.937 | -0.045 | 0.0625 | 0.938 | ok |
| SeqOneByOne:SPBR@0.2 | 1000 | `~.` | wald | 0.046 | 0.954 | 0.0065 | 0.0525 | 0.948 | ok |
| SeqOneByOne:SPBR@0.2 | 50 | `~1` | gradient | 0.058 | 0.942 | -0.046 | 0.1 | 0.9 | ok |
| SeqOneByOne:SPBR@0.2 | 200 | `~1` | gradient | 0.078 | 0.922 | -0.03 | 0.0625 | 0.938 | ok |
| SeqOneByOne:SPBR@0.2 | 1000 | `~1` | gradient | 0.059 | 0.941 | -0.009 | 0.0525 | 0.948 | ok |
| SeqOneByOne:SPBR@0.2 | 50 | `~1` | lik_ratio | 0.019 | 0.929 | -0.046 | 0.1 | 0.9 | ok |
| SeqOneByOne:SPBR@0.2 | 200 | `~1` | lik_ratio | 0.054 | 0.946 | -0.03 | 0.0625 | 0.938 | ok |
| SeqOneByOne:SPBR@0.2 | 1000 | `~1` | lik_ratio | 0.042 | 0.958 | -0.009 | 0.0525 | 0.948 | ok |
| SeqOneByOne:SPBR@0.2 | 50 | `~1` | rand | 0.041 |  | -0.046 | 0.05 | 0.95 | ok |
| SeqOneByOne:SPBR@0.2 | 200 | `~1` | rand | 0.057 |  | -0.03 | 0.05 | 0.95 | ok |
| SeqOneByOne:SPBR@0.2 | 1000 | `~1` | rand | 0.039 |  | -0.009 | 0.05 | 0.95 | ok |
| SeqOneByOne:SPBR@0.2 | 50 | `~1` | score | 0.064 | 0.936 | -0.046 | 0.1 | 0.9 | ok |
| SeqOneByOne:SPBR@0.2 | 200 | `~1` | score | 0.061 | 0.939 | -0.03 | 0.0625 | 0.938 | ok |
| SeqOneByOne:SPBR@0.2 | 1000 | `~1` | score | 0.044 | 0.956 | -0.009 | 0.0525 | 0.948 | ok |
| SeqOneByOne:SPBR@0.2 | 50 | `~1` | wald | 0.074 | 0.926 | -0.046 | 0.1 | 0.9 | ok |
| SeqOneByOne:SPBR@0.2 | 200 | `~1` | wald | 0.065 | 0.935 | -0.03 | 0.0625 | 0.938 | ok |
| SeqOneByOne:SPBR@0.2 | 1000 | `~1` | wald | 0.045 | 0.955 | -0.009 | 0.0525 | 0.948 | ok |
| SeqOneByOne:Urn | 50 | `~.` | gradient | 0.079 | 0.921 | 0.01 | 0.1 | 0.9 | ok |
| SeqOneByOne:Urn | 200 | `~.` | gradient | 0.06 | 0.94 | 0.027 | 0.0625 | 0.938 | ok |
| SeqOneByOne:Urn | 1000 | `~.` | gradient | 0.047 | 0.953 | 0.04 | 0.0525 | 0.948 | ok |
| SeqOneByOne:Urn | 50 | `~.` | lik_ratio | 0.032 | 0.917 | 0.01 | 0.1 | 0.9 | ok |
| SeqOneByOne:Urn | 200 | `~.` | lik_ratio | 0.065 | 0.935 | 0.027 | 0.0625 | 0.938 | ok |
| SeqOneByOne:Urn | 1000 | `~.` | lik_ratio | 0.049 | 0.951 | 0.04 | 0.0525 | 0.948 | ok |
| SeqOneByOne:Urn | 50 | `~.` | rand | 0.054 |  | 0.01 | 0.05 | 0.95 | ok |
| SeqOneByOne:Urn | 200 | `~.` | rand | 0.052 |  | 0.027 | 0.05 | 0.95 | ok |
| SeqOneByOne:Urn | 1000 | `~.` | rand | 0.041 |  | 0.04 | 0.05 | 0.95 | ok |
| SeqOneByOne:Urn | 50 | `~.` | score | 0.076 | 0.924 | 0.01 | 0.1 | 0.9 | ok |
| SeqOneByOne:Urn | 200 | `~.` | score | 0.072 | 0.928 | 0.027 | 0.0625 | 0.938 | ok |
| SeqOneByOne:Urn | 1000 | `~.` | score | 0.051 | 0.949 | 0.04 | 0.0525 | 0.948 | ok |
| SeqOneByOne:Urn | 50 | `~.` | wald | 0.09 | 0.91 | 0.01 | 0.1 | 0.9 | ok |
| SeqOneByOne:Urn | 200 | `~.` | wald | 0.073 | 0.927 | 0.027 | 0.0625 | 0.938 | ok |
| SeqOneByOne:Urn | 1000 | `~.` | wald | 0.049 | 0.951 | 0.04 | 0.0525 | 0.948 | ok |
| SeqOneByOne:Urn | 50 | `~1` | gradient | 0.076 | 0.924 | -0.023 | 0.1 | 0.9 | ok |
| SeqOneByOne:Urn | 200 | `~1` | gradient | 0.07 | 0.93 | -0.011 | 0.0625 | 0.938 | ok |
| SeqOneByOne:Urn | 1000 | `~1` | gradient | 0.065 | 0.935 | 0.035 | 0.05 | 0.95 | ok |
| SeqOneByOne:Urn | 50 | `~1` | lik_ratio | 0.052 | 0.925 | -0.023 | 0.1 | 0.9 | ok |
| SeqOneByOne:Urn | 200 | `~1` | lik_ratio | 0.056 | 0.944 | -0.011 | 0.0625 | 0.938 | ok |
| SeqOneByOne:Urn | 1000 | `~1` | lik_ratio | 0.045 | 0.955 | 0.035 | 0.0525 | 0.948 | ok |
| SeqOneByOne:Urn | 50 | `~1` | rand | 0.046 |  | -0.023 | 0.05 | 0.95 | ok |
| SeqOneByOne:Urn | 200 | `~1` | rand | 0.046 |  | -0.011 | 0.05 | 0.95 | ok |
| SeqOneByOne:Urn | 1000 | `~1` | rand | 0.037 |  | 0.035 | 0.05 | 0.95 | ok |
| SeqOneByOne:Urn | 50 | `~1` | score | 0.086 | 0.914 | -0.023 | 0.1 | 0.9 | ok |
| SeqOneByOne:Urn | 200 | `~1` | score | 0.062 | 0.938 | -0.011 | 0.0625 | 0.938 | ok |
| SeqOneByOne:Urn | 1000 | `~1` | score | 0.046 | 0.954 | 0.035 | 0.0525 | 0.948 | ok |
| SeqOneByOne:Urn | 50 | `~1` | wald | 0.068 | 0.932 | -0.023 | 0.1 | 0.9 | ok |
| SeqOneByOne:Urn | 200 | `~1` | wald | 0.052 | 0.948 | -0.011 | 0.0625 | 0.938 | ok |
| SeqOneByOne:Urn | 1000 | `~1` | wald | 0.041 | 0.959 | 0.035 | 0.0525 | 0.948 | ok |

Power effects: 1956 cells (4 failing coverage).

| design | n | effect | formula | procedure | power | coverage of the true estimand | coverage level | verdict |
|---|---|---|---|---|---|---|---|---|
| Fixed:Bernoulli | 50 | power20 | `~.` | gradient | 0.216 | 0.924 | 0.9 | ok |
| Fixed:Bernoulli | 200 | power20 | `~.` | gradient | 0.236 | 0.938 | 0.938 | ok |
| Fixed:Bernoulli | 50 | power50 | `~.` | gradient | 0.488 | 0.928 | 0.9 | ok |
| Fixed:Bernoulli | 200 | power50 | `~.` | gradient | 0.51 | 0.938 | 0.938 | ok |
| Fixed:Bernoulli | 50 | power80 | `~.` | gradient | 0.728 | 0.932 | 0.9 | ok |
| Fixed:Bernoulli | 200 | power80 | `~.` | gradient | 0.81 | 0.938 | 0.938 | ok |
| Fixed:Bernoulli | 50 | power20 | `~.` | lik_ratio | 0.112 | 0.918 | 0.9 | ok |
| Fixed:Bernoulli | 200 | power20 | `~.` | lik_ratio | 0.236 | 0.936 | 0.938 | ok |
| Fixed:Bernoulli | 50 | power50 | `~.` | lik_ratio | 0.238 | 0.93 | 0.9 | ok |
| Fixed:Bernoulli | 200 | power50 | `~.` | lik_ratio | 0.518 | 0.936 | 0.938 | ok |
| Fixed:Bernoulli | 50 | power80 | `~.` | lik_ratio | 0.358 | 0.928 | 0.9 | ok |
| Fixed:Bernoulli | 200 | power80 | `~.` | lik_ratio | 0.808 | 0.932 | 0.938 | ok |
| Fixed:Bernoulli | 50 | power20 | `~.` | rand | 0.17 |  | 0.95 | ok |
| Fixed:Bernoulli | 200 | power20 | `~.` | rand | 0.212 |  | 0.95 | ok |
| Fixed:Bernoulli | 50 | power50 | `~.` | rand | 0.386 |  | 0.95 | ok |
| Fixed:Bernoulli | 200 | power50 | `~.` | rand | 0.482 |  | 0.95 | ok |
| Fixed:Bernoulli | 50 | power80 | `~.` | rand | 0.646 |  | 0.95 | ok |
| Fixed:Bernoulli | 200 | power80 | `~.` | rand | 0.788 |  | 0.95 | ok |
| Fixed:Bernoulli | 50 | power20 | `~.` | score | 0.196 | 0.936 | 0.9 | ok |
| Fixed:Bernoulli | 200 | power20 | `~.` | score | 0.25 | 0.93 | 0.938 | ok |
| Fixed:Bernoulli | 50 | power50 | `~.` | score | 0.43 | 0.938 | 0.9 | ok |
| Fixed:Bernoulli | 200 | power50 | `~.` | score | 0.548 | 0.93 | 0.938 | ok |
| Fixed:Bernoulli | 50 | power80 | `~.` | score | 0.722 | 0.948 | 0.9 | ok |
| Fixed:Bernoulli | 200 | power80 | `~.` | score | 0.822 | 0.926 | 0.938 | ok |
| Fixed:Bernoulli | 50 | power20 | `~.` | wald | 0.226 | 0.926 | 0.9 | ok |
| Fixed:Bernoulli | 200 | power20 | `~.` | wald | 0.254 | 0.934 | 0.938 | ok |
| Fixed:Bernoulli | 50 | power50 | `~.` | wald | 0.476 | 0.928 | 0.9 | ok |
| Fixed:Bernoulli | 200 | power50 | `~.` | wald | 0.532 | 0.932 | 0.938 | ok |
| Fixed:Bernoulli | 50 | power80 | `~.` | wald | 0.726 | 0.932 | 0.9 | ok |
| Fixed:Bernoulli | 200 | power80 | `~.` | wald | 0.814 | 0.934 | 0.938 | ok |
| Fixed:Bernoulli | 50 | power20 | `~1` | gradient | 0.168 | 0.938 | 0.9 | ok |
| Fixed:Bernoulli | 200 | power20 | `~1` | gradient | 0.146 | 0.92 | 0.938 | ok |
| Fixed:Bernoulli | 50 | power50 | `~1` | gradient | 0.308 | 0.938 | 0.9 | ok |
| Fixed:Bernoulli | 200 | power50 | `~1` | gradient | 0.338 | 0.934 | 0.938 | ok |
| Fixed:Bernoulli | 50 | power80 | `~1` | gradient | 0.534 | 0.94 | 0.9 | ok |
| Fixed:Bernoulli | 200 | power80 | `~1` | gradient | 0.558 | 0.924 | 0.938 | ok |
| Fixed:Bernoulli | 50 | power20 | `~1` | lik_ratio | 0.118 | 0.926 | 0.9 | ok |
| Fixed:Bernoulli | 200 | power20 | `~1` | lik_ratio | 0.11 | 0.944 | 0.938 | ok |
| Fixed:Bernoulli | 50 | power50 | `~1` | lik_ratio | 0.22 | 0.936 | 0.9 | ok |
| Fixed:Bernoulli | 200 | power50 | `~1` | lik_ratio | 0.288 | 0.95 | 0.938 | ok |
| Fixed:Bernoulli | 50 | power80 | `~1` | lik_ratio | 0.36 | 0.934 | 0.9 | ok |
| Fixed:Bernoulli | 200 | power80 | `~1` | lik_ratio | 0.506 | 0.944 | 0.938 | ok |
| Fixed:Bernoulli | 50 | power20 | `~1` | rand | 0.126 |  | 0.95 | ok |
| Fixed:Bernoulli | 200 | power20 | `~1` | rand | 0.122 |  | 0.95 | ok |
| Fixed:Bernoulli | 50 | power50 | `~1` | rand | 0.276 |  | 0.95 | ok |
| Fixed:Bernoulli | 200 | power50 | `~1` | rand | 0.272 |  | 0.95 | ok |
| Fixed:Bernoulli | 50 | power80 | `~1` | rand | 0.472 |  | 0.95 | ok |
| Fixed:Bernoulli | 200 | power80 | `~1` | rand | 0.486 |  | 0.95 | ok |
| Fixed:Bernoulli | 50 | power20 | `~1` | score | 0.174 | 0.928 | 0.9 | ok |
| Fixed:Bernoulli | 200 | power20 | `~1` | score | 0.12 | 0.932 | 0.938 | ok |
| Fixed:Bernoulli | 50 | power50 | `~1` | score | 0.324 | 0.924 | 0.9 | ok |
| Fixed:Bernoulli | 200 | power50 | `~1` | score | 0.314 | 0.938 | 0.938 | ok |
| Fixed:Bernoulli | 50 | power80 | `~1` | score | 0.54 | 0.936 | 0.9 | ok |
| Fixed:Bernoulli | 200 | power80 | `~1` | score | 0.52 | 0.936 | 0.938 | ok |
| Fixed:Bernoulli | 50 | power20 | `~1` | wald | 0.154 | 0.94 | 0.9 | ok |
| Fixed:Bernoulli | 200 | power20 | `~1` | wald | 0.122 | 0.948 | 0.938 | ok |
| Fixed:Bernoulli | 50 | power50 | `~1` | wald | 0.294 | 0.936 | 0.9 | ok |
| Fixed:Bernoulli | 200 | power50 | `~1` | wald | 0.296 | 0.946 | 0.938 | ok |
| Fixed:Bernoulli | 50 | power80 | `~1` | wald | 0.49 | 0.946 | 0.9 | ok |
| Fixed:Bernoulli | 200 | power80 | `~1` | wald | 0.506 | 0.938 | 0.938 | ok |
| Fixed:Bernoulli@0.2 | 50 | power20 | `~.` | gradient | 0.208 | 0.932 | 0.9 | ok |
| Fixed:Bernoulli@0.2 | 200 | power20 | `~.` | gradient | 0.15 | 0.956 | 0.938 | ok |
| Fixed:Bernoulli@0.2 | 50 | power50 | `~.` | gradient | 0.381 | 0.942 | 0.9 | ok |
| Fixed:Bernoulli@0.2 | 200 | power50 | `~.` | gradient | 0.396 | 0.964 | 0.938 | ok |
| Fixed:Bernoulli@0.2 | 50 | power80 | `~.` | gradient | 0.588 | 0.946 | 0.9 | ok |
| Fixed:Bernoulli@0.2 | 200 | power80 | `~.` | gradient | 0.614 | 0.958 | 0.938 | ok |
| Fixed:Bernoulli@0.2 | 50 | power20 | `~.` | lik_ratio | 0.114 | 0.924 | 0.9 | ok |
| Fixed:Bernoulli@0.2 | 200 | power20 | `~.` | lik_ratio | 0.134 | 0.958 | 0.938 | ok |
| Fixed:Bernoulli@0.2 | 50 | power50 | `~.` | lik_ratio | 0.258 | 0.936 | 0.9 | ok |
| Fixed:Bernoulli@0.2 | 200 | power50 | `~.` | lik_ratio | 0.352 | 0.964 | 0.938 | ok |
| Fixed:Bernoulli@0.2 | 50 | power80 | `~.` | lik_ratio | 0.394 | 0.934 | 0.9 | ok |
| Fixed:Bernoulli@0.2 | 200 | power80 | `~.` | lik_ratio | 0.59 | 0.958 | 0.938 | ok |
| Fixed:Bernoulli@0.2 | 50 | power20 | `~.` | rand | 0.16 |  | 0.95 | ok |
| Fixed:Bernoulli@0.2 | 200 | power20 | `~.` | rand | 0.132 |  | 0.95 | ok |
| Fixed:Bernoulli@0.2 | 50 | power50 | `~.` | rand | 0.308 |  | 0.95 | ok |
| Fixed:Bernoulli@0.2 | 200 | power50 | `~.` | rand | 0.362 |  | 0.95 | ok |
| Fixed:Bernoulli@0.2 | 50 | power80 | `~.` | rand | 0.498 |  | 0.95 | ok |
| Fixed:Bernoulli@0.2 | 200 | power80 | `~.` | rand | 0.578 |  | 0.95 | ok |
| Fixed:Bernoulli@0.2 | 50 | power20 | `~.` | score | 0.16 | 0.954 | 0.9 | ok |
| Fixed:Bernoulli@0.2 | 200 | power20 | `~.` | score | 0.128 | 0.952 | 0.938 | ok |
| Fixed:Bernoulli@0.2 | 50 | power50 | `~.` | score | 0.306 | 0.96 | 0.9 | ok |
| Fixed:Bernoulli@0.2 | 200 | power50 | `~.` | score | 0.336 | 0.948 | 0.938 | ok |
| Fixed:Bernoulli@0.2 | 50 | power80 | `~.` | score | 0.508 | 0.962 | 0.9 | ok |
| Fixed:Bernoulli@0.2 | 200 | power80 | `~.` | score | 0.586 | 0.94 | 0.938 | ok |
| Fixed:Bernoulli@0.2 | 50 | power20 | `~.` | wald | 0.164 | 0.926 | 0.9 | ok |
| Fixed:Bernoulli@0.2 | 200 | power20 | `~.` | wald | 0.148 | 0.944 | 0.938 | ok |
| Fixed:Bernoulli@0.2 | 50 | power50 | `~.` | wald | 0.327 | 0.926 | 0.9 | ok |
| Fixed:Bernoulli@0.2 | 200 | power50 | `~.` | wald | 0.374 | 0.946 | 0.938 | ok |
| Fixed:Bernoulli@0.2 | 50 | power80 | `~.` | wald | 0.547 | 0.909 | 0.9 | ok |
| Fixed:Bernoulli@0.2 | 200 | power80 | `~.` | wald | 0.61 | 0.94 | 0.938 | ok |
| Fixed:Bernoulli@0.2 | 50 | power20 | `~1` | gradient | 0.142 | 0.92 | 0.9 | ok |
| Fixed:Bernoulli@0.2 | 200 | power20 | `~1` | gradient | 0.128 | 0.95 | 0.938 | ok |
| Fixed:Bernoulli@0.2 | 50 | power50 | `~1` | gradient | 0.253 | 0.932 | 0.9 | ok |
| Fixed:Bernoulli@0.2 | 200 | power50 | `~1` | gradient | 0.252 | 0.956 | 0.938 | ok |
| Fixed:Bernoulli@0.2 | 50 | power80 | `~1` | gradient | 0.41 | 0.938 | 0.9 | ok |
| Fixed:Bernoulli@0.2 | 200 | power80 | `~1` | gradient | 0.406 | 0.956 | 0.938 | ok |
| Fixed:Bernoulli@0.2 | 50 | power20 | `~1` | lik_ratio | 0.066 | 0.916 | 0.9 | ok |
| Fixed:Bernoulli@0.2 | 200 | power20 | `~1` | lik_ratio | 0.078 | 0.966 | 0.938 | ok |
| Fixed:Bernoulli@0.2 | 50 | power50 | `~1` | lik_ratio | 0.128 | 0.922 | 0.9 | ok |
| Fixed:Bernoulli@0.2 | 200 | power50 | `~1` | lik_ratio | 0.168 | 0.968 | 0.938 | ok |
| Fixed:Bernoulli@0.2 | 50 | power80 | `~1` | lik_ratio | 0.234 | 0.932 | 0.9 | ok |
| Fixed:Bernoulli@0.2 | 200 | power80 | `~1` | lik_ratio | 0.318 | 0.966 | 0.938 | ok |
| Fixed:Bernoulli@0.2 | 50 | power20 | `~1` | rand | 0.1 |  | 0.95 | ok |
| Fixed:Bernoulli@0.2 | 200 | power20 | `~1` | rand | 0.08 |  | 0.95 | ok |
| Fixed:Bernoulli@0.2 | 50 | power50 | `~1` | rand | 0.194 |  | 0.95 | ok |
| Fixed:Bernoulli@0.2 | 200 | power50 | `~1` | rand | 0.194 |  | 0.95 | ok |
| Fixed:Bernoulli@0.2 | 50 | power80 | `~1` | rand | 0.35 |  | 0.95 | ok |
| Fixed:Bernoulli@0.2 | 200 | power80 | `~1` | rand | 0.334 |  | 0.95 | ok |
| Fixed:Bernoulli@0.2 | 50 | power20 | `~1` | score | 0.09 | 0.932 | 0.9 | ok |
| Fixed:Bernoulli@0.2 | 200 | power20 | `~1` | score | 0.074 | 0.96 | 0.938 | ok |
| Fixed:Bernoulli@0.2 | 50 | power50 | `~1` | score | 0.162 | 0.946 | 0.9 | ok |
| Fixed:Bernoulli@0.2 | 200 | power50 | `~1` | score | 0.158 | 0.964 | 0.938 | ok |
| Fixed:Bernoulli@0.2 | 50 | power80 | `~1` | score | 0.306 | 0.952 | 0.9 | ok |
| Fixed:Bernoulli@0.2 | 200 | power80 | `~1` | score | 0.302 | 0.964 | 0.938 | ok |
| Fixed:Bernoulli@0.2 | 50 | power20 | `~1` | wald | 0.11 | 0.9 | 0.9 | ok |
| Fixed:Bernoulli@0.2 | 200 | power20 | `~1` | wald | 0.088 | 0.958 | 0.938 | ok |
| Fixed:Bernoulli@0.2 | 50 | power50 | `~1` | wald | 0.184 | 0.908 | 0.9 | ok |
| Fixed:Bernoulli@0.2 | 200 | power50 | `~1` | wald | 0.19 | 0.964 | 0.938 | ok |
| Fixed:Bernoulli@0.2 | 50 | power80 | `~1` | wald | 0.338 | 0.913 | 0.9 | ok |
| Fixed:Bernoulli@0.2 | 200 | power80 | `~1` | wald | 0.346 | 0.96 | 0.938 | ok |
| Fixed:BinaryMatch | 50 | power20 | `~.` | gradient | 0.226 | 0.926 | 0.9 | ok |
| Fixed:BinaryMatch | 200 | power20 | `~.` | gradient | 0.222 | 0.938 | 0.938 | ok |
| Fixed:BinaryMatch | 50 | power50 | `~.` | gradient | 0.5 | 0.914 | 0.9 | ok |
| Fixed:BinaryMatch | 200 | power50 | `~.` | gradient | 0.494 | 0.946 | 0.938 | ok |
| Fixed:BinaryMatch | 50 | power80 | `~.` | gradient | 0.766 | 0.928 | 0.9 | ok |
| Fixed:BinaryMatch | 200 | power80 | `~.` | gradient | 0.796 | 0.94 | 0.938 | ok |
| Fixed:BinaryMatch | 50 | power20 | `~.` | lik_ratio | 0.124 | 0.916 | 0.9 | ok |
| Fixed:BinaryMatch | 200 | power20 | `~.` | lik_ratio | 0.218 | 0.934 | 0.938 | ok |
| Fixed:BinaryMatch | 50 | power50 | `~.` | lik_ratio | 0.264 | 0.922 | 0.9 | ok |
| Fixed:BinaryMatch | 200 | power50 | `~.` | lik_ratio | 0.496 | 0.946 | 0.938 | ok |
| Fixed:BinaryMatch | 50 | power80 | `~.` | lik_ratio | 0.366 | 0.904 | 0.9 | ok |
| Fixed:BinaryMatch | 200 | power80 | `~.` | lik_ratio | 0.792 | 0.936 | 0.938 | ok |
| Fixed:BinaryMatch | 50 | power20 | `~.` | rand | 0.158 |  | 0.95 | ok |
| Fixed:BinaryMatch | 200 | power20 | `~.` | rand | 0.204 |  | 0.95 | ok |
| Fixed:BinaryMatch | 50 | power50 | `~.` | rand | 0.388 |  | 0.95 | ok |
| Fixed:BinaryMatch | 200 | power50 | `~.` | rand | 0.472 |  | 0.95 | ok |
| Fixed:BinaryMatch | 50 | power80 | `~.` | rand | 0.65 |  | 0.95 | ok |
| Fixed:BinaryMatch | 200 | power80 | `~.` | rand | 0.756 |  | 0.95 | ok |
| Fixed:BinaryMatch | 50 | power20 | `~.` | score | 0.222 | 0.918 | 0.9 | ok |
| Fixed:BinaryMatch | 200 | power20 | `~.` | score | 0.23 | 0.928 | 0.938 | ok |
| Fixed:BinaryMatch | 50 | power50 | `~.` | score | 0.46 | 0.92 | 0.9 | ok |
| Fixed:BinaryMatch | 200 | power50 | `~.` | score | 0.522 | 0.94 | 0.938 | ok |
| Fixed:BinaryMatch | 50 | power80 | `~.` | score | 0.73 | 0.93 | 0.9 | ok |
| Fixed:BinaryMatch | 200 | power80 | `~.` | score | 0.808 | 0.928 | 0.938 | ok |
| Fixed:BinaryMatch | 50 | power20 | `~.` | wald | 0.182 | 0.95 | 0.9 | ok |
| Fixed:BinaryMatch | 200 | power20 | `~.` | wald | 0.222 | 0.94 | 0.938 | ok |
| Fixed:BinaryMatch | 50 | power50 | `~.` | wald | 0.402 | 0.942 | 0.9 | ok |
| Fixed:BinaryMatch | 200 | power50 | `~.` | wald | 0.484 | 0.948 | 0.938 | ok |
| Fixed:BinaryMatch | 50 | power80 | `~.` | wald | 0.666 | 0.938 | 0.9 | ok |
| Fixed:BinaryMatch | 200 | power80 | `~.` | wald | 0.788 | 0.938 | 0.938 | ok |
| Fixed:BinaryMatch | 50 | power20 | `~1` | gradient | 0.114 | 0.958 | 0.9 | ok |
| Fixed:BinaryMatch | 200 | power20 | `~1` | gradient | 0.112 | 0.952 | 0.938 | ok |
| Fixed:BinaryMatch | 50 | power50 | `~1` | gradient | 0.284 | 0.96 | 0.9 | ok |
| Fixed:BinaryMatch | 200 | power50 | `~1` | gradient | 0.316 | 0.958 | 0.938 | ok |
| Fixed:BinaryMatch | 50 | power80 | `~1` | gradient | 0.52 | 0.96 | 0.9 | ok |
| Fixed:BinaryMatch | 200 | power80 | `~1` | gradient | 0.532 | 0.96 | 0.938 | ok |
| Fixed:BinaryMatch | 50 | power20 | `~1` | lik_ratio | 0.07 | 0.954 | 0.9 | ok |
| Fixed:BinaryMatch | 200 | power20 | `~1` | lik_ratio | 0.09 | 0.968 | 0.938 | ok |
| Fixed:BinaryMatch | 50 | power50 | `~1` | lik_ratio | 0.152 | 0.952 | 0.9 | ok |
| Fixed:BinaryMatch | 200 | power50 | `~1` | lik_ratio | 0.256 | 0.974 | 0.938 | ok |
| Fixed:BinaryMatch | 50 | power80 | `~1` | lik_ratio | 0.34 | 0.958 | 0.9 | ok |
| Fixed:BinaryMatch | 200 | power80 | `~1` | lik_ratio | 0.478 | 0.97 | 0.938 | ok |
| Fixed:BinaryMatch | 50 | power20 | `~1` | rand | 0.116 |  | 0.95 | ok |
| Fixed:BinaryMatch | 200 | power20 | `~1` | rand | 0.156 |  | 0.95 | ok |
| Fixed:BinaryMatch | 50 | power50 | `~1` | rand | 0.31 |  | 0.95 | ok |
| Fixed:BinaryMatch | 200 | power50 | `~1` | rand | 0.342 |  | 0.95 | ok |
| Fixed:BinaryMatch | 50 | power80 | `~1` | rand | 0.542 |  | 0.95 | ok |
| Fixed:BinaryMatch | 200 | power80 | `~1` | rand | 0.596 |  | 0.95 | ok |
| Fixed:BinaryMatch | 50 | power20 | `~1` | score | 0.12 | 0.954 | 0.9 | ok |
| Fixed:BinaryMatch | 200 | power20 | `~1` | score | 0.096 | 0.964 | 0.938 | ok |
| Fixed:BinaryMatch | 50 | power50 | `~1` | score | 0.298 | 0.954 | 0.9 | ok |
| Fixed:BinaryMatch | 200 | power50 | `~1` | score | 0.276 | 0.964 | 0.938 | ok |
| Fixed:BinaryMatch | 50 | power80 | `~1` | score | 0.51 | 0.954 | 0.9 | ok |
| Fixed:BinaryMatch | 200 | power80 | `~1` | score | 0.502 | 0.966 | 0.938 | ok |
| Fixed:BinaryMatch | 50 | power20 | `~1` | wald | 0.13 | 0.954 | 0.9 | ok |
| Fixed:BinaryMatch | 200 | power20 | `~1` | wald | 0.162 | 0.946 | 0.938 | ok |
| Fixed:BinaryMatch | 50 | power50 | `~1` | wald | 0.328 | 0.946 | 0.9 | ok |
| Fixed:BinaryMatch | 200 | power50 | `~1` | wald | 0.358 | 0.95 | 0.938 | ok |
| Fixed:BinaryMatch | 50 | power80 | `~1` | wald | 0.546 | 0.952 | 0.9 | ok |
| Fixed:BinaryMatch | 200 | power80 | `~1` | wald | 0.604 | 0.95 | 0.938 | ok |
| Fixed:Blocking | 50 | power20 | `~.` | gradient | 0.204 | 0.932 | 0.9 | ok |
| Fixed:Blocking | 200 | power20 | `~.` | gradient | 0.226 | 0.954 | 0.938 | ok |
| Fixed:Blocking | 50 | power50 | `~.` | gradient | 0.492 | 0.928 | 0.9 | ok |
| Fixed:Blocking | 200 | power50 | `~.` | gradient | 0.556 | 0.948 | 0.938 | ok |
| Fixed:Blocking | 50 | power80 | `~.` | gradient | 0.734 | 0.93 | 0.9 | ok |
| Fixed:Blocking | 200 | power80 | `~.` | gradient | 0.826 | 0.954 | 0.938 | ok |
| Fixed:Blocking | 50 | power20 | `~.` | lik_ratio | 0.102 | 0.924 | 0.9 | ok |
| Fixed:Blocking | 200 | power20 | `~.` | lik_ratio | 0.244 | 0.952 | 0.938 | ok |
| Fixed:Blocking | 50 | power50 | `~.` | lik_ratio | 0.244 | 0.928 | 0.9 | ok |
| Fixed:Blocking | 200 | power50 | `~.` | lik_ratio | 0.552 | 0.95 | 0.938 | ok |
| Fixed:Blocking | 50 | power80 | `~.` | lik_ratio | 0.366 | 0.914 | 0.9 | ok |
| Fixed:Blocking | 200 | power80 | `~.` | lik_ratio | 0.82 | 0.946 | 0.938 | ok |
| Fixed:Blocking | 50 | power20 | `~.` | rand | 0.152 |  | 0.95 | ok |
| Fixed:Blocking | 200 | power20 | `~.` | rand | 0.206 |  | 0.95 | ok |
| Fixed:Blocking | 50 | power50 | `~.` | rand | 0.392 |  | 0.95 | ok |
| Fixed:Blocking | 200 | power50 | `~.` | rand | 0.524 |  | 0.95 | ok |
| Fixed:Blocking | 50 | power80 | `~.` | rand | 0.676 |  | 0.95 | ok |
| Fixed:Blocking | 200 | power80 | `~.` | rand | 0.802 |  | 0.95 | ok |
| Fixed:Blocking | 50 | power20 | `~.` | score | 0.19 | 0.938 | 0.9 | ok |
| Fixed:Blocking | 200 | power20 | `~.` | score | 0.264 | 0.948 | 0.938 | ok |
| Fixed:Blocking | 50 | power50 | `~.` | score | 0.454 | 0.938 | 0.9 | ok |
| Fixed:Blocking | 200 | power50 | `~.` | score | 0.576 | 0.942 | 0.938 | ok |
| Fixed:Blocking | 50 | power80 | `~.` | score | 0.706 | 0.944 | 0.9 | ok |
| Fixed:Blocking | 200 | power80 | `~.` | score | 0.832 | 0.94 | 0.938 | ok |
| Fixed:Blocking | 50 | power20 | `~.` | wald | 0.202 | 0.934 | 0.9 | ok |
| Fixed:Blocking | 200 | power20 | `~.` | wald | 0.252 | 0.956 | 0.938 | ok |
| Fixed:Blocking | 50 | power50 | `~.` | wald | 0.488 | 0.934 | 0.9 | ok |
| Fixed:Blocking | 200 | power50 | `~.` | wald | 0.564 | 0.944 | 0.938 | ok |
| Fixed:Blocking | 50 | power80 | `~.` | wald | 0.728 | 0.936 | 0.9 | ok |
| Fixed:Blocking | 200 | power80 | `~.` | wald | 0.834 | 0.944 | 0.938 | ok |
| Fixed:Blocking | 50 | power20 | `~1` | gradient | 0.13 | 0.934 | 0.9 | ok |
| Fixed:Blocking | 200 | power20 | `~1` | gradient | 0.158 | 0.956 | 0.938 | ok |
| Fixed:Blocking | 50 | power50 | `~1` | gradient | 0.292 | 0.944 | 0.9 | ok |
| Fixed:Blocking | 200 | power50 | `~1` | gradient | 0.342 | 0.96 | 0.938 | ok |
| Fixed:Blocking | 50 | power80 | `~1` | gradient | 0.532 | 0.944 | 0.9 | ok |
| Fixed:Blocking | 200 | power80 | `~1` | gradient | 0.576 | 0.958 | 0.938 | ok |
| Fixed:Blocking | 50 | power20 | `~1` | lik_ratio | 0.088 | 0.936 | 0.9 | ok |
| Fixed:Blocking | 200 | power20 | `~1` | lik_ratio | 0.13 | 0.968 | 0.938 | ok |
| Fixed:Blocking | 50 | power50 | `~1` | lik_ratio | 0.212 | 0.936 | 0.9 | ok |
| Fixed:Blocking | 200 | power50 | `~1` | lik_ratio | 0.298 | 0.972 | 0.938 | ok |
| Fixed:Blocking | 50 | power80 | `~1` | lik_ratio | 0.366 | 0.944 | 0.9 | ok |
| Fixed:Blocking | 200 | power80 | `~1` | lik_ratio | 0.538 | 0.97 | 0.938 | ok |
| Fixed:Blocking | 50 | power20 | `~1` | rand | 0.112 |  | 0.95 | ok |
| Fixed:Blocking | 200 | power20 | `~1` | rand | 0.126 |  | 0.95 | ok |
| Fixed:Blocking | 50 | power50 | `~1` | rand | 0.25 |  | 0.95 | ok |
| Fixed:Blocking | 200 | power50 | `~1` | rand | 0.288 |  | 0.95 | ok |
| Fixed:Blocking | 50 | power80 | `~1` | rand | 0.488 |  | 0.95 | ok |
| Fixed:Blocking | 200 | power80 | `~1` | rand | 0.532 |  | 0.95 | ok |
| Fixed:Blocking | 50 | power20 | `~1` | score | 0.144 | 0.916 | 0.9 | ok |
| Fixed:Blocking | 200 | power20 | `~1` | score | 0.15 | 0.966 | 0.938 | ok |
| Fixed:Blocking | 50 | power50 | `~1` | score | 0.33 | 0.93 | 0.9 | ok |
| Fixed:Blocking | 200 | power50 | `~1` | score | 0.318 | 0.968 | 0.938 | ok |
| Fixed:Blocking | 50 | power80 | `~1` | score | 0.534 | 0.932 | 0.9 | ok |
| Fixed:Blocking | 200 | power80 | `~1` | score | 0.548 | 0.964 | 0.938 | ok |
| Fixed:Blocking | 50 | power20 | `~1` | wald | 0.128 | 0.942 | 0.9 | ok |
| Fixed:Blocking | 200 | power20 | `~1` | wald | 0.124 | 0.97 | 0.938 | ok |
| Fixed:Blocking | 50 | power50 | `~1` | wald | 0.272 | 0.95 | 0.9 | ok |
| Fixed:Blocking | 200 | power50 | `~1` | wald | 0.304 | 0.972 | 0.938 | ok |
| Fixed:Blocking | 50 | power80 | `~1` | wald | 0.498 | 0.954 | 0.9 | ok |
| Fixed:Blocking | 200 | power80 | `~1` | wald | 0.544 | 0.968 | 0.938 | ok |
| Fixed:Blocking@0.2 | 50 | power20 | `~.` | gradient | 0.208 | 0.91 | 0.9 | ok |
| Fixed:Blocking@0.2 | 200 | power20 | `~.` | gradient | 0.176 | 0.95 | 0.938 | ok |
| Fixed:Blocking@0.2 | 50 | power50 | `~.` | gradient | 0.414 | 0.918 | 0.9 | ok |
| Fixed:Blocking@0.2 | 200 | power50 | `~.` | gradient | 0.402 | 0.946 | 0.938 | ok |
| Fixed:Blocking@0.2 | 50 | power80 | `~.` | gradient | 0.612 | 0.918 | 0.9 | ok |
| Fixed:Blocking@0.2 | 200 | power80 | `~.` | gradient | 0.676 | 0.95 | 0.938 | ok |
| Fixed:Blocking@0.2 | 50 | power20 | `~.` | lik_ratio | 0.124 | 0.898 | 0.9 | ok |
| Fixed:Blocking@0.2 | 200 | power20 | `~.` | lik_ratio | 0.154 | 0.948 | 0.938 | ok |
| Fixed:Blocking@0.2 | 50 | power50 | `~.` | lik_ratio | 0.252 | 0.908 | 0.9 | ok |
| Fixed:Blocking@0.2 | 200 | power50 | `~.` | lik_ratio | 0.368 | 0.954 | 0.938 | ok |
| Fixed:Blocking@0.2 | 50 | power80 | `~.` | lik_ratio | 0.37 | 0.916 | 0.9 | ok |
| Fixed:Blocking@0.2 | 200 | power80 | `~.` | lik_ratio | 0.62 | 0.952 | 0.938 | ok |
| Fixed:Blocking@0.2 | 50 | power20 | `~.` | rand | 0.174 |  | 0.95 | ok |
| Fixed:Blocking@0.2 | 200 | power20 | `~.` | rand | 0.172 |  | 0.95 | ok |
| Fixed:Blocking@0.2 | 50 | power50 | `~.` | rand | 0.332 |  | 0.95 | ok |
| Fixed:Blocking@0.2 | 200 | power50 | `~.` | rand | 0.378 |  | 0.95 | ok |
| Fixed:Blocking@0.2 | 50 | power80 | `~.` | rand | 0.506 |  | 0.95 | ok |
| Fixed:Blocking@0.2 | 200 | power80 | `~.` | rand | 0.642 |  | 0.95 | ok |
| Fixed:Blocking@0.2 | 50 | power20 | `~.` | score | 0.168 | 0.922 | 0.9 | ok |
| Fixed:Blocking@0.2 | 200 | power20 | `~.` | score | 0.156 | 0.948 | 0.938 | ok |
| Fixed:Blocking@0.2 | 50 | power50 | `~.` | score | 0.324 | 0.94 | 0.9 | ok |
| Fixed:Blocking@0.2 | 200 | power50 | `~.` | score | 0.358 | 0.946 | 0.938 | ok |
| Fixed:Blocking@0.2 | 50 | power80 | `~.` | score | 0.514 | 0.942 | 0.9 | ok |
| Fixed:Blocking@0.2 | 200 | power80 | `~.` | score | 0.614 | 0.94 | 0.938 | ok |
| Fixed:Blocking@0.2 | 50 | power20 | `~.` | wald | 0.2 | 0.888 | 0.9 | ok |
| Fixed:Blocking@0.2 | 200 | power20 | `~.` | wald | 0.178 | 0.936 | 0.938 | ok |
| Fixed:Blocking@0.2 | 50 | power50 | `~.` | wald | 0.368 | 0.912 | 0.9 | ok |
| Fixed:Blocking@0.2 | 200 | power50 | `~.` | wald | 0.39 | 0.938 | 0.938 | ok |
| Fixed:Blocking@0.2 | 50 | power80 | `~.` | wald | 0.556 | 0.916 | 0.9 | ok |
| Fixed:Blocking@0.2 | 200 | power80 | `~.` | wald | 0.644 | 0.934 | 0.938 | ok |
| Fixed:Blocking@0.2 | 50 | power20 | `~1` | gradient | 0.154 | 0.918 | 0.9 | ok |
| Fixed:Blocking@0.2 | 200 | power20 | `~1` | gradient | 0.138 | 0.932 | 0.938 | ok |
| Fixed:Blocking@0.2 | 50 | power50 | `~1` | gradient | 0.27 | 0.93 | 0.9 | ok |
| Fixed:Blocking@0.2 | 200 | power50 | `~1` | gradient | 0.282 | 0.934 | 0.938 | ok |
| Fixed:Blocking@0.2 | 50 | power80 | `~1` | gradient | 0.406 | 0.918 | 0.9 | ok |
| Fixed:Blocking@0.2 | 200 | power80 | `~1` | gradient | 0.468 | 0.932 | 0.938 | ok |
| Fixed:Blocking@0.2 | 50 | power20 | `~1` | lik_ratio | 0.08 | 0.9 | 0.9 | ok |
| Fixed:Blocking@0.2 | 200 | power20 | `~1` | lik_ratio | 0.08 | 0.944 | 0.938 | ok |
| Fixed:Blocking@0.2 | 50 | power50 | `~1` | lik_ratio | 0.158 | 0.912 | 0.9 | ok |
| Fixed:Blocking@0.2 | 200 | power50 | `~1` | lik_ratio | 0.178 | 0.94 | 0.938 | ok |
| Fixed:Blocking@0.2 | 50 | power80 | `~1` | lik_ratio | 0.254 | 0.928 | 0.9 | ok |
| Fixed:Blocking@0.2 | 200 | power80 | `~1` | lik_ratio | 0.35 | 0.952 | 0.938 | ok |
| Fixed:Blocking@0.2 | 50 | power20 | `~1` | rand | 0.122 |  | 0.95 | ok |
| Fixed:Blocking@0.2 | 200 | power20 | `~1` | rand | 0.106 |  | 0.95 | ok |
| Fixed:Blocking@0.2 | 50 | power50 | `~1` | rand | 0.214 |  | 0.95 | ok |
| Fixed:Blocking@0.2 | 200 | power50 | `~1` | rand | 0.22 |  | 0.95 | ok |
| Fixed:Blocking@0.2 | 50 | power80 | `~1` | rand | 0.348 |  | 0.95 | ok |
| Fixed:Blocking@0.2 | 200 | power80 | `~1` | rand | 0.376 |  | 0.95 | ok |
| Fixed:Blocking@0.2 | 50 | power20 | `~1` | score | 0.108 | 0.916 | 0.9 | ok |
| Fixed:Blocking@0.2 | 200 | power20 | `~1` | score | 0.076 | 0.938 | 0.938 | ok |
| Fixed:Blocking@0.2 | 50 | power50 | `~1` | score | 0.2 | 0.932 | 0.9 | ok |
| Fixed:Blocking@0.2 | 200 | power50 | `~1` | score | 0.17 | 0.936 | 0.938 | ok |
| Fixed:Blocking@0.2 | 50 | power80 | `~1` | score | 0.3 | 0.934 | 0.9 | ok |
| Fixed:Blocking@0.2 | 200 | power80 | `~1` | score | 0.334 | 0.94 | 0.938 | ok |
| Fixed:Blocking@0.2 | 50 | power20 | `~1` | wald | 0.132 | 0.888 | 0.9 | ok |
| Fixed:Blocking@0.2 | 200 | power20 | `~1` | wald | 0.086 | 0.934 | 0.938 | ok |
| Fixed:Blocking@0.2 | 50 | power50 | `~1` | wald | 0.216 | 0.904 | 0.9 | ok |
| Fixed:Blocking@0.2 | 200 | power50 | `~1` | wald | 0.204 | 0.934 | 0.938 | ok |
| Fixed:Blocking@0.2 | 50 | power80 | `~1` | wald | 0.312 | 0.922 | 0.9 | ok |
| Fixed:Blocking@0.2 | 200 | power80 | `~1` | wald | 0.358 | 0.942 | 0.938 | ok |
| Fixed:Greedy | 50 | power20 | `~.` | gradient | 0.226 | 0.926 | 0.9 | ok |
| Fixed:Greedy | 200 | power20 | `~.` | gradient | 0.216 | 0.926 | 0.938 | ok |
| Fixed:Greedy | 50 | power50 | `~.` | gradient | 0.508 | 0.922 | 0.9 | ok |
| Fixed:Greedy | 200 | power50 | `~.` | gradient | 0.49 | 0.932 | 0.938 | ok |
| Fixed:Greedy | 50 | power80 | `~.` | gradient | 0.772 | 0.924 | 0.9 | ok |
| Fixed:Greedy | 200 | power80 | `~.` | gradient | 0.772 | 0.926 | 0.938 | ok |
| Fixed:Greedy | 50 | power20 | `~.` | lik_ratio | 0.114 | 0.914 | 0.9 | ok |
| Fixed:Greedy | 200 | power20 | `~.` | lik_ratio | 0.224 | 0.932 | 0.938 | ok |
| Fixed:Greedy | 50 | power50 | `~.` | lik_ratio | 0.276 | 0.902 | 0.9 | ok |
| Fixed:Greedy | 200 | power50 | `~.` | lik_ratio | 0.49 | 0.932 | 0.938 | ok |
| Fixed:Greedy | 50 | power80 | `~.` | lik_ratio | 0.374 | 0.902 | 0.9 | ok |
| Fixed:Greedy | 200 | power80 | `~.` | lik_ratio | 0.77 | 0.93 | 0.938 | ok |
| Fixed:Greedy | 50 | power20 | `~.` | rand | 0.174 |  | 0.95 | ok |
| Fixed:Greedy | 200 | power20 | `~.` | rand | 0.2 |  | 0.95 | ok |
| Fixed:Greedy | 50 | power50 | `~.` | rand | 0.424 |  | 0.95 | ok |
| Fixed:Greedy | 200 | power50 | `~.` | rand | 0.46 |  | 0.95 | ok |
| Fixed:Greedy | 50 | power80 | `~.` | rand | 0.692 |  | 0.95 | ok |
| Fixed:Greedy | 200 | power80 | `~.` | rand | 0.748 |  | 0.95 | ok |
| Fixed:Greedy | 50 | power20 | `~.` | score | 0.204 | 0.928 | 0.9 | ok |
| Fixed:Greedy | 200 | power20 | `~.` | score | 0.232 | 0.918 | 0.95 | ok |
| Fixed:Greedy | 50 | power50 | `~.` | score | 0.47 | 0.932 | 0.9 | ok |
| Fixed:Greedy | 200 | power50 | `~.` | score | 0.508 | 0.924 | 0.938 | ok |
| Fixed:Greedy | 50 | power80 | `~.` | score | 0.726 | 0.932 | 0.9 | ok |
| Fixed:Greedy | 200 | power80 | `~.` | score | 0.788 | 0.918 | 0.938 | ok |
| Fixed:Greedy | 50 | power20 | `~.` | wald | 0.228 | 0.922 | 0.9 | ok |
| Fixed:Greedy | 200 | power20 | `~.` | wald | 0.218 | 0.916 | 0.95 | ok |
| Fixed:Greedy | 50 | power50 | `~.` | wald | 0.498 | 0.922 | 0.9 | ok |
| Fixed:Greedy | 200 | power50 | `~.` | wald | 0.506 | 0.924 | 0.938 | ok |
| Fixed:Greedy | 50 | power80 | `~.` | wald | 0.766 | 0.918 | 0.9 | ok |
| Fixed:Greedy | 200 | power80 | `~.` | wald | 0.78 | 0.92 | 0.938 | ok |
| Fixed:Greedy | 50 | power20 | `~1` | gradient | 0.096 | 0.966 | 0.9 | ok |
| Fixed:Greedy | 200 | power20 | `~1` | gradient | 0.1 | 0.95 | 0.938 | ok |
| Fixed:Greedy | 50 | power50 | `~1` | gradient | 0.266 | 0.96 | 0.9 | ok |
| Fixed:Greedy | 200 | power50 | `~1` | gradient | 0.264 | 0.952 | 0.938 | ok |
| Fixed:Greedy | 50 | power80 | `~1` | gradient | 0.524 | 0.962 | 0.9 | ok |
| Fixed:Greedy | 200 | power80 | `~1` | gradient | 0.534 | 0.956 | 0.938 | ok |
| Fixed:Greedy | 50 | power20 | `~1` | lik_ratio | 0.08 | 0.962 | 0.9 | ok |
| Fixed:Greedy | 200 | power20 | `~1` | lik_ratio | 0.086 | 0.96 | 0.938 | ok |
| Fixed:Greedy | 50 | power50 | `~1` | lik_ratio | 0.202 | 0.964 | 0.9 | ok |
| Fixed:Greedy | 200 | power50 | `~1` | lik_ratio | 0.21 | 0.966 | 0.938 | ok |
| Fixed:Greedy | 50 | power80 | `~1` | lik_ratio | 0.334 | 0.958 | 0.9 | ok |
| Fixed:Greedy | 200 | power80 | `~1` | lik_ratio | 0.476 | 0.962 | 0.938 | ok |
| Fixed:Greedy | 50 | power20 | `~1` | rand | 0.148 |  | 0.95 | ok |
| Fixed:Greedy | 200 | power20 | `~1` | rand | 0.126 |  | 0.95 | ok |
| Fixed:Greedy | 50 | power50 | `~1` | rand | 0.354 |  | 0.95 | ok |
| Fixed:Greedy | 200 | power50 | `~1` | rand | 0.32 |  | 0.95 | ok |
| Fixed:Greedy | 50 | power80 | `~1` | rand | 0.59 |  | 0.95 | ok |
| Fixed:Greedy | 200 | power80 | `~1` | rand | 0.608 |  | 0.95 | ok |
| Fixed:Greedy | 50 | power20 | `~1` | score | 0.13 | 0.954 | 0.9 | ok |
| Fixed:Greedy | 200 | power20 | `~1` | score | 0.09 | 0.95 | 0.938 | ok |
| Fixed:Greedy | 50 | power50 | `~1` | score | 0.29 | 0.956 | 0.9 | ok |
| Fixed:Greedy | 200 | power50 | `~1` | score | 0.23 | 0.958 | 0.938 | ok |
| Fixed:Greedy | 50 | power80 | `~1` | score | 0.51 | 0.962 | 0.9 | ok |
| Fixed:Greedy | 200 | power80 | `~1` | score | 0.498 | 0.96 | 0.938 | ok |
| Fixed:Greedy | 50 | power20 | `~1` | wald | 0.102 | 0.958 | 0.9 | ok |
| Fixed:Greedy | 200 | power20 | `~1` | wald | 0.086 | 0.96 | 0.938 | ok |
| Fixed:Greedy | 50 | power50 | `~1` | wald | 0.25 | 0.964 | 0.9 | ok |
| Fixed:Greedy | 200 | power50 | `~1` | wald | 0.214 | 0.964 | 0.938 | ok |
| Fixed:Greedy | 50 | power80 | `~1` | wald | 0.49 | 0.964 | 0.9 | ok |
| Fixed:Greedy | 200 | power80 | `~1` | wald | 0.48 | 0.966 | 0.938 | ok |
| Fixed:Greedy@0.2 | 50 | power20 | `~.` | gradient | 0.216 | 0.932 | 0.9 | ok |
| Fixed:Greedy@0.2 | 200 | power20 | `~.` | gradient | 0.178 | 0.922 | 0.938 | ok |
| Fixed:Greedy@0.2 | 50 | power50 | `~.` | gradient | 0.416 | 0.93 | 0.9 | ok |
| Fixed:Greedy@0.2 | 200 | power50 | `~.` | gradient | 0.384 | 0.924 | 0.938 | ok |
| Fixed:Greedy@0.2 | 50 | power80 | `~.` | gradient | 0.639 | 0.918 | 0.9 | ok |
| Fixed:Greedy@0.2 | 200 | power80 | `~.` | gradient | 0.612 | 0.914 | 0.95 | ok |
| Fixed:Greedy@0.2 | 50 | power20 | `~.` | lik_ratio | 0.104 | 0.922 | 0.9 | ok |
| Fixed:Greedy@0.2 | 200 | power20 | `~.` | lik_ratio | 0.162 | 0.916 | 0.95 | ok |
| Fixed:Greedy@0.2 | 50 | power50 | `~.` | lik_ratio | 0.252 | 0.92 | 0.9 | ok |
| Fixed:Greedy@0.2 | 200 | power50 | `~.` | lik_ratio | 0.344 | 0.922 | 0.938 | ok |
| Fixed:Greedy@0.2 | 50 | power80 | `~.` | lik_ratio | 0.454 | 0.914 | 0.9 | ok |
| Fixed:Greedy@0.2 | 200 | power80 | `~.` | lik_ratio | 0.578 | 0.908 | 0.95 | ok |
| Fixed:Greedy@0.2 | 50 | power20 | `~.` | rand | 0.142 |  | 0.95 | ok |
| Fixed:Greedy@0.2 | 200 | power20 | `~.` | rand | 0.158 |  | 0.95 | ok |
| Fixed:Greedy@0.2 | 50 | power50 | `~.` | rand | 0.334 |  | 0.95 | ok |
| Fixed:Greedy@0.2 | 200 | power50 | `~.` | rand | 0.362 |  | 0.95 | ok |
| Fixed:Greedy@0.2 | 50 | power80 | `~.` | rand | 0.552 |  | 0.95 | ok |
| Fixed:Greedy@0.2 | 200 | power80 | `~.` | rand | 0.578 |  | 0.95 | ok |
| Fixed:Greedy@0.2 | 50 | power20 | `~.` | score | 0.142 | 0.95 | 0.9 | ok |
| Fixed:Greedy@0.2 | 200 | power20 | `~.` | score | 0.162 | 0.9 | 0.938 | ok |
| Fixed:Greedy@0.2 | 50 | power50 | `~.` | score | 0.328 | 0.946 | 0.9 | ok |
| Fixed:Greedy@0.2 | 200 | power50 | `~.` | score | 0.34 | 0.91 | 0.938 | ok |
| Fixed:Greedy@0.2 | 50 | power80 | `~.` | score | 0.56 | 0.958 | 0.9 | ok |
| Fixed:Greedy@0.2 | 200 | power80 | `~.` | score | 0.57 | 0.902 | 0.938 | ok |
| Fixed:Greedy@0.2 | 50 | power20 | `~.` | wald | 0.178 | 0.922 | 0.9 | ok |
| Fixed:Greedy@0.2 | 200 | power20 | `~.` | wald | 0.178 | 0.896 | 0.95 | **FAIL** |
| Fixed:Greedy@0.2 | 50 | power50 | `~.` | wald | 0.392 | 0.928 | 0.9 | ok |
| Fixed:Greedy@0.2 | 200 | power50 | `~.` | wald | 0.37 | 0.906 | 0.95 | ok |
| Fixed:Greedy@0.2 | 50 | power80 | `~.` | wald | 0.567 | 0.928 | 0.9 | ok |
| Fixed:Greedy@0.2 | 200 | power80 | `~.` | wald | 0.598 | 0.9 | 0.95 | **FAIL** |
| Fixed:Greedy@0.2 | 50 | power20 | `~1` | gradient | 0.094 | 0.954 | 0.9 | ok |
| Fixed:Greedy@0.2 | 200 | power20 | `~1` | gradient | 0.12 | 0.96 | 0.938 | ok |
| Fixed:Greedy@0.2 | 50 | power50 | `~1` | gradient | 0.228 | 0.962 | 0.9 | ok |
| Fixed:Greedy@0.2 | 200 | power50 | `~1` | gradient | 0.222 | 0.958 | 0.938 | ok |
| Fixed:Greedy@0.2 | 50 | power80 | `~1` | gradient | 0.389 | 0.96 | 0.9 | ok |
| Fixed:Greedy@0.2 | 200 | power80 | `~1` | gradient | 0.386 | 0.96 | 0.938 | ok |
| Fixed:Greedy@0.2 | 50 | power20 | `~1` | lik_ratio | 0.038 | 0.944 | 0.9 | ok |
| Fixed:Greedy@0.2 | 200 | power20 | `~1` | lik_ratio | 0.056 | 0.968 | 0.938 | ok |
| Fixed:Greedy@0.2 | 50 | power50 | `~1` | lik_ratio | 0.11 | 0.958 | 0.9 | ok |
| Fixed:Greedy@0.2 | 200 | power50 | `~1` | lik_ratio | 0.154 | 0.966 | 0.938 | ok |
| Fixed:Greedy@0.2 | 50 | power80 | `~1` | lik_ratio | 0.224 | 0.96 | 0.9 | ok |
| Fixed:Greedy@0.2 | 200 | power80 | `~1` | lik_ratio | 0.28 | 0.974 | 0.938 | ok |
| Fixed:Greedy@0.2 | 50 | power20 | `~1` | rand | 0.122 |  | 0.95 | ok |
| Fixed:Greedy@0.2 | 200 | power20 | `~1` | rand | 0.152 |  | 0.95 | ok |
| Fixed:Greedy@0.2 | 50 | power50 | `~1` | rand | 0.254 |  | 0.95 | ok |
| Fixed:Greedy@0.2 | 200 | power50 | `~1` | rand | 0.252 |  | 0.95 | ok |
| Fixed:Greedy@0.2 | 50 | power80 | `~1` | rand | 0.43 |  | 0.95 | ok |
| Fixed:Greedy@0.2 | 200 | power80 | `~1` | rand | 0.418 |  | 0.95 | ok |
| Fixed:Greedy@0.2 | 50 | power20 | `~1` | score | 0.056 | 0.964 | 0.9 | ok |
| Fixed:Greedy@0.2 | 200 | power20 | `~1` | score | 0.056 | 0.958 | 0.938 | ok |
| Fixed:Greedy@0.2 | 50 | power50 | `~1` | score | 0.136 | 0.974 | 0.9 | ok |
| Fixed:Greedy@0.2 | 200 | power50 | `~1` | score | 0.146 | 0.958 | 0.938 | ok |
| Fixed:Greedy@0.2 | 50 | power80 | `~1` | score | 0.27 | 0.974 | 0.9 | ok |
| Fixed:Greedy@0.2 | 200 | power80 | `~1` | score | 0.272 | 0.966 | 0.938 | ok |
| Fixed:Greedy@0.2 | 50 | power20 | `~1` | wald | 0.074 | 0.936 | 0.9 | ok |
| Fixed:Greedy@0.2 | 200 | power20 | `~1` | wald | 0.062 | 0.956 | 0.938 | ok |
| Fixed:Greedy@0.2 | 50 | power50 | `~1` | wald | 0.176 | 0.946 | 0.9 | ok |
| Fixed:Greedy@0.2 | 200 | power50 | `~1` | wald | 0.16 | 0.96 | 0.938 | ok |
| Fixed:Greedy@0.2 | 50 | power80 | `~1` | wald | 0.313 | 0.952 | 0.9 | ok |
| Fixed:Greedy@0.2 | 200 | power80 | `~1` | wald | 0.316 | 0.962 | 0.938 | ok |
| Fixed:GreedyDOptimal | 50 | power20 | `~.` | gradient | 0.226 | 0.926 | 0.9 | ok |
| Fixed:GreedyDOptimal | 200 | power20 | `~.` | gradient | 0.216 | 0.926 | 0.938 | ok |
| Fixed:GreedyDOptimal | 50 | power50 | `~.` | gradient | 0.508 | 0.922 | 0.9 | ok |
| Fixed:GreedyDOptimal | 200 | power50 | `~.` | gradient | 0.49 | 0.934 | 0.938 | ok |
| Fixed:GreedyDOptimal | 50 | power80 | `~.` | gradient | 0.772 | 0.924 | 0.9 | ok |
| Fixed:GreedyDOptimal | 200 | power80 | `~.` | gradient | 0.77 | 0.926 | 0.938 | ok |
| Fixed:GreedyDOptimal | 50 | power20 | `~.` | lik_ratio | 0.114 | 0.914 | 0.9 | ok |
| Fixed:GreedyDOptimal | 200 | power20 | `~.` | lik_ratio | 0.224 | 0.932 | 0.938 | ok |
| Fixed:GreedyDOptimal | 50 | power50 | `~.` | lik_ratio | 0.276 | 0.902 | 0.9 | ok |
| Fixed:GreedyDOptimal | 200 | power50 | `~.` | lik_ratio | 0.49 | 0.934 | 0.938 | ok |
| Fixed:GreedyDOptimal | 50 | power80 | `~.` | lik_ratio | 0.374 | 0.902 | 0.9 | ok |
| Fixed:GreedyDOptimal | 200 | power80 | `~.` | lik_ratio | 0.768 | 0.93 | 0.938 | ok |
| Fixed:GreedyDOptimal | 50 | power20 | `~.` | rand | 0.174 |  | 0.95 | ok |
| Fixed:GreedyDOptimal | 200 | power20 | `~.` | rand | 0.202 |  | 0.95 | ok |
| Fixed:GreedyDOptimal | 50 | power50 | `~.` | rand | 0.424 |  | 0.95 | ok |
| Fixed:GreedyDOptimal | 200 | power50 | `~.` | rand | 0.46 |  | 0.95 | ok |
| Fixed:GreedyDOptimal | 50 | power80 | `~.` | rand | 0.692 |  | 0.95 | ok |
| Fixed:GreedyDOptimal | 200 | power80 | `~.` | rand | 0.748 |  | 0.95 | ok |
| Fixed:GreedyDOptimal | 50 | power20 | `~.` | score | 0.204 | 0.928 | 0.9 | ok |
| Fixed:GreedyDOptimal | 200 | power20 | `~.` | score | 0.232 | 0.92 | 0.95 | ok |
| Fixed:GreedyDOptimal | 50 | power50 | `~.` | score | 0.47 | 0.932 | 0.9 | ok |
| Fixed:GreedyDOptimal | 200 | power50 | `~.` | score | 0.508 | 0.926 | 0.938 | ok |
| Fixed:GreedyDOptimal | 50 | power80 | `~.` | score | 0.726 | 0.932 | 0.9 | ok |
| Fixed:GreedyDOptimal | 200 | power80 | `~.` | score | 0.786 | 0.92 | 0.938 | ok |
| Fixed:GreedyDOptimal | 50 | power20 | `~.` | wald | 0.228 | 0.922 | 0.9 | ok |
| Fixed:GreedyDOptimal | 200 | power20 | `~.` | wald | 0.22 | 0.918 | 0.95 | ok |
| Fixed:GreedyDOptimal | 50 | power50 | `~.` | wald | 0.498 | 0.922 | 0.9 | ok |
| Fixed:GreedyDOptimal | 200 | power50 | `~.` | wald | 0.506 | 0.926 | 0.938 | ok |
| Fixed:GreedyDOptimal | 50 | power80 | `~.` | wald | 0.766 | 0.918 | 0.9 | ok |
| Fixed:GreedyDOptimal | 200 | power80 | `~.` | wald | 0.778 | 0.922 | 0.938 | ok |
| Fixed:GreedyDOptimal | 50 | power20 | `~1` | gradient | 0.096 | 0.966 | 0.9 | ok |
| Fixed:GreedyDOptimal | 200 | power20 | `~1` | gradient | 0.1 | 0.95 | 0.938 | ok |
| Fixed:GreedyDOptimal | 50 | power50 | `~1` | gradient | 0.266 | 0.96 | 0.9 | ok |
| Fixed:GreedyDOptimal | 200 | power50 | `~1` | gradient | 0.264 | 0.952 | 0.938 | ok |
| Fixed:GreedyDOptimal | 50 | power80 | `~1` | gradient | 0.524 | 0.962 | 0.9 | ok |
| Fixed:GreedyDOptimal | 200 | power80 | `~1` | gradient | 0.532 | 0.956 | 0.938 | ok |
| Fixed:GreedyDOptimal | 50 | power20 | `~1` | lik_ratio | 0.08 | 0.962 | 0.9 | ok |
| Fixed:GreedyDOptimal | 200 | power20 | `~1` | lik_ratio | 0.086 | 0.96 | 0.938 | ok |
| Fixed:GreedyDOptimal | 50 | power50 | `~1` | lik_ratio | 0.202 | 0.964 | 0.9 | ok |
| Fixed:GreedyDOptimal | 200 | power50 | `~1` | lik_ratio | 0.21 | 0.966 | 0.938 | ok |
| Fixed:GreedyDOptimal | 50 | power80 | `~1` | lik_ratio | 0.334 | 0.958 | 0.9 | ok |
| Fixed:GreedyDOptimal | 200 | power80 | `~1` | lik_ratio | 0.476 | 0.962 | 0.938 | ok |
| Fixed:GreedyDOptimal | 50 | power20 | `~1` | rand | 0.148 |  | 0.95 | ok |
| Fixed:GreedyDOptimal | 200 | power20 | `~1` | rand | 0.126 |  | 0.95 | ok |
| Fixed:GreedyDOptimal | 50 | power50 | `~1` | rand | 0.354 |  | 0.95 | ok |
| Fixed:GreedyDOptimal | 200 | power50 | `~1` | rand | 0.32 |  | 0.95 | ok |
| Fixed:GreedyDOptimal | 50 | power80 | `~1` | rand | 0.59 |  | 0.95 | ok |
| Fixed:GreedyDOptimal | 200 | power80 | `~1` | rand | 0.604 |  | 0.95 | ok |
| Fixed:GreedyDOptimal | 50 | power20 | `~1` | score | 0.13 | 0.954 | 0.9 | ok |
| Fixed:GreedyDOptimal | 200 | power20 | `~1` | score | 0.09 | 0.95 | 0.938 | ok |
| Fixed:GreedyDOptimal | 50 | power50 | `~1` | score | 0.29 | 0.956 | 0.9 | ok |
| Fixed:GreedyDOptimal | 200 | power50 | `~1` | score | 0.23 | 0.958 | 0.938 | ok |
| Fixed:GreedyDOptimal | 50 | power80 | `~1` | score | 0.51 | 0.962 | 0.9 | ok |
| Fixed:GreedyDOptimal | 200 | power80 | `~1` | score | 0.498 | 0.96 | 0.938 | ok |
| Fixed:GreedyDOptimal | 50 | power20 | `~1` | wald | 0.102 | 0.958 | 0.9 | ok |
| Fixed:GreedyDOptimal | 200 | power20 | `~1` | wald | 0.086 | 0.96 | 0.938 | ok |
| Fixed:GreedyDOptimal | 50 | power50 | `~1` | wald | 0.25 | 0.964 | 0.9 | ok |
| Fixed:GreedyDOptimal | 200 | power50 | `~1` | wald | 0.214 | 0.964 | 0.938 | ok |
| Fixed:GreedyDOptimal | 50 | power80 | `~1` | wald | 0.49 | 0.964 | 0.9 | ok |
| Fixed:GreedyDOptimal | 200 | power80 | `~1` | wald | 0.48 | 0.966 | 0.938 | ok |
| Fixed:GreedyDOptimal@0.2 | 50 | power20 | `~.` | gradient | 0.216 | 0.932 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 200 | power20 | `~.` | gradient | 0.18 | 0.922 | 0.938 | ok |
| Fixed:GreedyDOptimal@0.2 | 50 | power50 | `~.` | gradient | 0.416 | 0.93 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 200 | power50 | `~.` | gradient | 0.382 | 0.924 | 0.938 | ok |
| Fixed:GreedyDOptimal@0.2 | 50 | power80 | `~.` | gradient | 0.639 | 0.918 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 200 | power80 | `~.` | gradient | 0.612 | 0.914 | 0.95 | ok |
| Fixed:GreedyDOptimal@0.2 | 50 | power20 | `~.` | lik_ratio | 0.104 | 0.922 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 200 | power20 | `~.` | lik_ratio | 0.162 | 0.916 | 0.95 | ok |
| Fixed:GreedyDOptimal@0.2 | 50 | power50 | `~.` | lik_ratio | 0.252 | 0.92 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 200 | power50 | `~.` | lik_ratio | 0.342 | 0.922 | 0.938 | ok |
| Fixed:GreedyDOptimal@0.2 | 50 | power80 | `~.` | lik_ratio | 0.454 | 0.914 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 200 | power80 | `~.` | lik_ratio | 0.578 | 0.908 | 0.95 | ok |
| Fixed:GreedyDOptimal@0.2 | 50 | power20 | `~.` | rand | 0.142 |  | 0.95 | ok |
| Fixed:GreedyDOptimal@0.2 | 200 | power20 | `~.` | rand | 0.16 |  | 0.95 | ok |
| Fixed:GreedyDOptimal@0.2 | 50 | power50 | `~.` | rand | 0.334 |  | 0.95 | ok |
| Fixed:GreedyDOptimal@0.2 | 200 | power50 | `~.` | rand | 0.362 |  | 0.95 | ok |
| Fixed:GreedyDOptimal@0.2 | 50 | power80 | `~.` | rand | 0.552 |  | 0.95 | ok |
| Fixed:GreedyDOptimal@0.2 | 200 | power80 | `~.` | rand | 0.576 |  | 0.95 | ok |
| Fixed:GreedyDOptimal@0.2 | 50 | power20 | `~.` | score | 0.142 | 0.95 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 200 | power20 | `~.` | score | 0.162 | 0.9 | 0.938 | ok |
| Fixed:GreedyDOptimal@0.2 | 50 | power50 | `~.` | score | 0.328 | 0.946 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 200 | power50 | `~.` | score | 0.338 | 0.91 | 0.938 | ok |
| Fixed:GreedyDOptimal@0.2 | 50 | power80 | `~.` | score | 0.56 | 0.958 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 200 | power80 | `~.` | score | 0.57 | 0.902 | 0.938 | ok |
| Fixed:GreedyDOptimal@0.2 | 50 | power20 | `~.` | wald | 0.178 | 0.922 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 200 | power20 | `~.` | wald | 0.178 | 0.896 | 0.95 | **FAIL** |
| Fixed:GreedyDOptimal@0.2 | 50 | power50 | `~.` | wald | 0.392 | 0.928 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 200 | power50 | `~.` | wald | 0.368 | 0.906 | 0.95 | ok |
| Fixed:GreedyDOptimal@0.2 | 50 | power80 | `~.` | wald | 0.567 | 0.928 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 200 | power80 | `~.` | wald | 0.598 | 0.9 | 0.95 | **FAIL** |
| Fixed:GreedyDOptimal@0.2 | 50 | power20 | `~1` | gradient | 0.094 | 0.954 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 200 | power20 | `~1` | gradient | 0.12 | 0.96 | 0.938 | ok |
| Fixed:GreedyDOptimal@0.2 | 50 | power50 | `~1` | gradient | 0.228 | 0.962 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 200 | power50 | `~1` | gradient | 0.222 | 0.958 | 0.938 | ok |
| Fixed:GreedyDOptimal@0.2 | 50 | power80 | `~1` | gradient | 0.389 | 0.96 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 200 | power80 | `~1` | gradient | 0.384 | 0.96 | 0.938 | ok |
| Fixed:GreedyDOptimal@0.2 | 50 | power20 | `~1` | lik_ratio | 0.038 | 0.944 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 200 | power20 | `~1` | lik_ratio | 0.056 | 0.968 | 0.938 | ok |
| Fixed:GreedyDOptimal@0.2 | 50 | power50 | `~1` | lik_ratio | 0.11 | 0.958 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 200 | power50 | `~1` | lik_ratio | 0.154 | 0.966 | 0.938 | ok |
| Fixed:GreedyDOptimal@0.2 | 50 | power80 | `~1` | lik_ratio | 0.224 | 0.96 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 200 | power80 | `~1` | lik_ratio | 0.278 | 0.974 | 0.938 | ok |
| Fixed:GreedyDOptimal@0.2 | 50 | power20 | `~1` | rand | 0.122 |  | 0.95 | ok |
| Fixed:GreedyDOptimal@0.2 | 200 | power20 | `~1` | rand | 0.15 |  | 0.95 | ok |
| Fixed:GreedyDOptimal@0.2 | 50 | power50 | `~1` | rand | 0.254 |  | 0.95 | ok |
| Fixed:GreedyDOptimal@0.2 | 200 | power50 | `~1` | rand | 0.25 |  | 0.95 | ok |
| Fixed:GreedyDOptimal@0.2 | 50 | power80 | `~1` | rand | 0.43 |  | 0.95 | ok |
| Fixed:GreedyDOptimal@0.2 | 200 | power80 | `~1` | rand | 0.418 |  | 0.95 | ok |
| Fixed:GreedyDOptimal@0.2 | 50 | power20 | `~1` | score | 0.056 | 0.964 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 200 | power20 | `~1` | score | 0.056 | 0.958 | 0.938 | ok |
| Fixed:GreedyDOptimal@0.2 | 50 | power50 | `~1` | score | 0.136 | 0.974 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 200 | power50 | `~1` | score | 0.146 | 0.958 | 0.938 | ok |
| Fixed:GreedyDOptimal@0.2 | 50 | power80 | `~1` | score | 0.27 | 0.974 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 200 | power80 | `~1` | score | 0.27 | 0.966 | 0.938 | ok |
| Fixed:GreedyDOptimal@0.2 | 50 | power20 | `~1` | wald | 0.074 | 0.936 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 200 | power20 | `~1` | wald | 0.062 | 0.956 | 0.938 | ok |
| Fixed:GreedyDOptimal@0.2 | 50 | power50 | `~1` | wald | 0.176 | 0.946 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 200 | power50 | `~1` | wald | 0.16 | 0.96 | 0.938 | ok |
| Fixed:GreedyDOptimal@0.2 | 50 | power80 | `~1` | wald | 0.313 | 0.952 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 200 | power80 | `~1` | wald | 0.314 | 0.962 | 0.938 | ok |
| Fixed:iBCRD | 50 | power20 | `~.` | gradient | 0.18 | 0.938 | 0.9 | ok |
| Fixed:iBCRD | 200 | power20 | `~.` | gradient | 0.232 | 0.944 | 0.938 | ok |
| Fixed:iBCRD | 50 | power50 | `~.` | gradient | 0.49 | 0.932 | 0.9 | ok |
| Fixed:iBCRD | 200 | power50 | `~.` | gradient | 0.548 | 0.946 | 0.938 | ok |
| Fixed:iBCRD | 50 | power80 | `~.` | gradient | 0.752 | 0.94 | 0.9 | ok |
| Fixed:iBCRD | 200 | power80 | `~.` | gradient | 0.824 | 0.95 | 0.938 | ok |
| Fixed:iBCRD | 50 | power20 | `~.` | lik_ratio | 0.072 | 0.936 | 0.9 | ok |
| Fixed:iBCRD | 200 | power20 | `~.` | lik_ratio | 0.236 | 0.938 | 0.938 | ok |
| Fixed:iBCRD | 50 | power50 | `~.` | lik_ratio | 0.208 | 0.93 | 0.9 | ok |
| Fixed:iBCRD | 200 | power50 | `~.` | lik_ratio | 0.542 | 0.944 | 0.938 | ok |
| Fixed:iBCRD | 50 | power80 | `~.` | lik_ratio | 0.37 | 0.926 | 0.9 | ok |
| Fixed:iBCRD | 200 | power80 | `~.` | lik_ratio | 0.826 | 0.952 | 0.938 | ok |
| Fixed:iBCRD | 50 | power20 | `~.` | rand | 0.144 |  | 0.95 | ok |
| Fixed:iBCRD | 200 | power20 | `~.` | rand | 0.208 |  | 0.95 | ok |
| Fixed:iBCRD | 50 | power50 | `~.` | rand | 0.38 |  | 0.95 | ok |
| Fixed:iBCRD | 200 | power50 | `~.` | rand | 0.512 |  | 0.95 | ok |
| Fixed:iBCRD | 50 | power80 | `~.` | rand | 0.65 |  | 0.95 | ok |
| Fixed:iBCRD | 200 | power80 | `~.` | rand | 0.79 |  | 0.95 | ok |
| Fixed:iBCRD | 50 | power20 | `~.` | score | 0.162 | 0.942 | 0.9 | ok |
| Fixed:iBCRD | 200 | power20 | `~.` | score | 0.248 | 0.932 | 0.938 | ok |
| Fixed:iBCRD | 50 | power50 | `~.` | score | 0.432 | 0.944 | 0.9 | ok |
| Fixed:iBCRD | 200 | power50 | `~.` | score | 0.554 | 0.942 | 0.938 | ok |
| Fixed:iBCRD | 50 | power80 | `~.` | score | 0.708 | 0.944 | 0.9 | ok |
| Fixed:iBCRD | 200 | power80 | `~.` | score | 0.836 | 0.944 | 0.938 | ok |
| Fixed:iBCRD | 50 | power20 | `~.` | wald | 0.188 | 0.942 | 0.9 | ok |
| Fixed:iBCRD | 200 | power20 | `~.` | wald | 0.242 | 0.932 | 0.938 | ok |
| Fixed:iBCRD | 50 | power50 | `~.` | wald | 0.482 | 0.936 | 0.9 | ok |
| Fixed:iBCRD | 200 | power50 | `~.` | wald | 0.564 | 0.938 | 0.938 | ok |
| Fixed:iBCRD | 50 | power80 | `~.` | wald | 0.726 | 0.942 | 0.9 | ok |
| Fixed:iBCRD | 200 | power80 | `~.` | wald | 0.832 | 0.948 | 0.938 | ok |
| Fixed:iBCRD | 50 | power20 | `~1` | gradient | 0.152 | 0.93 | 0.9 | ok |
| Fixed:iBCRD | 200 | power20 | `~1` | gradient | 0.188 | 0.918 | 0.95 | ok |
| Fixed:iBCRD | 50 | power50 | `~1` | gradient | 0.288 | 0.924 | 0.9 | ok |
| Fixed:iBCRD | 200 | power50 | `~1` | gradient | 0.372 | 0.918 | 0.95 | ok |
| Fixed:iBCRD | 50 | power80 | `~1` | gradient | 0.522 | 0.934 | 0.9 | ok |
| Fixed:iBCRD | 200 | power80 | `~1` | gradient | 0.566 | 0.922 | 0.938 | ok |
| Fixed:iBCRD | 50 | power20 | `~1` | lik_ratio | 0.102 | 0.924 | 0.9 | ok |
| Fixed:iBCRD | 200 | power20 | `~1` | lik_ratio | 0.158 | 0.93 | 0.938 | ok |
| Fixed:iBCRD | 50 | power50 | `~1` | lik_ratio | 0.19 | 0.918 | 0.9 | ok |
| Fixed:iBCRD | 200 | power50 | `~1` | lik_ratio | 0.328 | 0.936 | 0.938 | ok |
| Fixed:iBCRD | 50 | power80 | `~1` | lik_ratio | 0.332 | 0.922 | 0.9 | ok |
| Fixed:iBCRD | 200 | power80 | `~1` | lik_ratio | 0.534 | 0.934 | 0.938 | ok |
| Fixed:iBCRD | 50 | power20 | `~1` | rand | 0.12 |  | 0.95 | ok |
| Fixed:iBCRD | 200 | power20 | `~1` | rand | 0.158 |  | 0.95 | ok |
| Fixed:iBCRD | 50 | power50 | `~1` | rand | 0.242 |  | 0.95 | ok |
| Fixed:iBCRD | 200 | power50 | `~1` | rand | 0.298 |  | 0.95 | ok |
| Fixed:iBCRD | 50 | power80 | `~1` | rand | 0.442 |  | 0.95 | ok |
| Fixed:iBCRD | 200 | power80 | `~1` | rand | 0.514 |  | 0.95 | ok |
| Fixed:iBCRD | 50 | power20 | `~1` | score | 0.18 | 0.914 | 0.9 | ok |
| Fixed:iBCRD | 200 | power20 | `~1` | score | 0.174 | 0.926 | 0.938 | ok |
| Fixed:iBCRD | 50 | power50 | `~1` | score | 0.294 | 0.91 | 0.9 | ok |
| Fixed:iBCRD | 200 | power50 | `~1` | score | 0.346 | 0.93 | 0.938 | ok |
| Fixed:iBCRD | 50 | power80 | `~1` | score | 0.512 | 0.92 | 0.9 | ok |
| Fixed:iBCRD | 200 | power80 | `~1` | score | 0.544 | 0.926 | 0.938 | ok |
| Fixed:iBCRD | 50 | power20 | `~1` | wald | 0.146 | 0.926 | 0.9 | ok |
| Fixed:iBCRD | 200 | power20 | `~1` | wald | 0.162 | 0.932 | 0.938 | ok |
| Fixed:iBCRD | 50 | power50 | `~1` | wald | 0.276 | 0.922 | 0.9 | ok |
| Fixed:iBCRD | 200 | power50 | `~1` | wald | 0.33 | 0.934 | 0.938 | ok |
| Fixed:iBCRD | 50 | power80 | `~1` | wald | 0.478 | 0.932 | 0.9 | ok |
| Fixed:iBCRD | 200 | power80 | `~1` | wald | 0.542 | 0.932 | 0.938 | ok |
| Fixed:iBCRD@0.2 | 50 | power20 | `~.` | gradient | 0.172 | 0.95 | 0.9 | ok |
| Fixed:iBCRD@0.2 | 200 | power20 | `~.` | gradient | 0.176 | 0.962 | 0.938 | ok |
| Fixed:iBCRD@0.2 | 50 | power50 | `~.` | gradient | 0.356 | 0.942 | 0.9 | ok |
| Fixed:iBCRD@0.2 | 200 | power50 | `~.` | gradient | 0.396 | 0.958 | 0.938 | ok |
| Fixed:iBCRD@0.2 | 50 | power80 | `~.` | gradient | 0.586 | 0.942 | 0.9 | ok |
| Fixed:iBCRD@0.2 | 200 | power80 | `~.` | gradient | 0.676 | 0.96 | 0.938 | ok |
| Fixed:iBCRD@0.2 | 50 | power20 | `~.` | lik_ratio | 0.098 | 0.924 | 0.9 | ok |
| Fixed:iBCRD@0.2 | 200 | power20 | `~.` | lik_ratio | 0.152 | 0.956 | 0.938 | ok |
| Fixed:iBCRD@0.2 | 50 | power50 | `~.` | lik_ratio | 0.206 | 0.936 | 0.9 | ok |
| Fixed:iBCRD@0.2 | 200 | power50 | `~.` | lik_ratio | 0.372 | 0.958 | 0.938 | ok |
| Fixed:iBCRD@0.2 | 50 | power80 | `~.` | lik_ratio | 0.35 | 0.944 | 0.9 | ok |
| Fixed:iBCRD@0.2 | 200 | power80 | `~.` | lik_ratio | 0.636 | 0.966 | 0.938 | ok |
| Fixed:iBCRD@0.2 | 50 | power20 | `~.` | rand | 0.134 |  | 0.95 | ok |
| Fixed:iBCRD@0.2 | 200 | power20 | `~.` | rand | 0.158 |  | 0.95 | ok |
| Fixed:iBCRD@0.2 | 50 | power50 | `~.` | rand | 0.25 |  | 0.95 | ok |
| Fixed:iBCRD@0.2 | 200 | power50 | `~.` | rand | 0.366 |  | 0.95 | ok |
| Fixed:iBCRD@0.2 | 50 | power80 | `~.` | rand | 0.458 |  | 0.95 | ok |
| Fixed:iBCRD@0.2 | 200 | power80 | `~.` | rand | 0.642 |  | 0.95 | ok |
| Fixed:iBCRD@0.2 | 50 | power20 | `~.` | score | 0.124 | 0.958 | 0.9 | ok |
| Fixed:iBCRD@0.2 | 200 | power20 | `~.` | score | 0.15 | 0.948 | 0.938 | ok |
| Fixed:iBCRD@0.2 | 50 | power50 | `~.` | score | 0.28 | 0.954 | 0.9 | ok |
| Fixed:iBCRD@0.2 | 200 | power50 | `~.` | score | 0.358 | 0.952 | 0.938 | ok |
| Fixed:iBCRD@0.2 | 50 | power80 | `~.` | score | 0.49 | 0.96 | 0.9 | ok |
| Fixed:iBCRD@0.2 | 200 | power80 | `~.` | score | 0.632 | 0.956 | 0.938 | ok |
| Fixed:iBCRD@0.2 | 50 | power20 | `~.` | wald | 0.146 | 0.92 | 0.9 | ok |
| Fixed:iBCRD@0.2 | 200 | power20 | `~.` | wald | 0.168 | 0.942 | 0.938 | ok |
| Fixed:iBCRD@0.2 | 50 | power50 | `~.` | wald | 0.308 | 0.93 | 0.9 | ok |
| Fixed:iBCRD@0.2 | 200 | power50 | `~.` | wald | 0.382 | 0.942 | 0.938 | ok |
| Fixed:iBCRD@0.2 | 50 | power80 | `~.` | wald | 0.512 | 0.93 | 0.9 | ok |
| Fixed:iBCRD@0.2 | 200 | power80 | `~.` | wald | 0.646 | 0.954 | 0.938 | ok |
| Fixed:iBCRD@0.2 | 50 | power20 | `~1` | gradient | 0.146 | 0.928 | 0.9 | ok |
| Fixed:iBCRD@0.2 | 200 | power20 | `~1` | gradient | 0.158 | 0.94 | 0.938 | ok |
| Fixed:iBCRD@0.2 | 50 | power50 | `~1` | gradient | 0.238 | 0.922 | 0.9 | ok |
| Fixed:iBCRD@0.2 | 200 | power50 | `~1` | gradient | 0.252 | 0.938 | 0.938 | ok |
| Fixed:iBCRD@0.2 | 50 | power80 | `~1` | gradient | 0.392 | 0.918 | 0.9 | ok |
| Fixed:iBCRD@0.2 | 200 | power80 | `~1` | gradient | 0.436 | 0.944 | 0.938 | ok |
| Fixed:iBCRD@0.2 | 50 | power20 | `~1` | lik_ratio | 0.068 | 0.896 | 0.9 | ok |
| Fixed:iBCRD@0.2 | 200 | power20 | `~1` | lik_ratio | 0.078 | 0.95 | 0.938 | ok |
| Fixed:iBCRD@0.2 | 50 | power50 | `~1` | lik_ratio | 0.12 | 0.9 | 0.9 | ok |
| Fixed:iBCRD@0.2 | 200 | power50 | `~1` | lik_ratio | 0.188 | 0.95 | 0.938 | ok |
| Fixed:iBCRD@0.2 | 50 | power80 | `~1` | lik_ratio | 0.226 | 0.914 | 0.9 | ok |
| Fixed:iBCRD@0.2 | 200 | power80 | `~1` | lik_ratio | 0.35 | 0.95 | 0.938 | ok |
| Fixed:iBCRD@0.2 | 50 | power20 | `~1` | rand | 0.102 |  | 0.95 | ok |
| Fixed:iBCRD@0.2 | 200 | power20 | `~1` | rand | 0.104 |  | 0.95 | ok |
| Fixed:iBCRD@0.2 | 50 | power50 | `~1` | rand | 0.196 |  | 0.95 | ok |
| Fixed:iBCRD@0.2 | 200 | power50 | `~1` | rand | 0.198 |  | 0.95 | ok |
| Fixed:iBCRD@0.2 | 50 | power80 | `~1` | rand | 0.304 |  | 0.95 | ok |
| Fixed:iBCRD@0.2 | 200 | power80 | `~1` | rand | 0.348 |  | 0.95 | ok |
| Fixed:iBCRD@0.2 | 50 | power20 | `~1` | score | 0.1 | 0.92 | 0.9 | ok |
| Fixed:iBCRD@0.2 | 200 | power20 | `~1` | score | 0.078 | 0.934 | 0.938 | ok |
| Fixed:iBCRD@0.2 | 50 | power50 | `~1` | score | 0.156 | 0.932 | 0.9 | ok |
| Fixed:iBCRD@0.2 | 200 | power50 | `~1` | score | 0.182 | 0.948 | 0.938 | ok |
| Fixed:iBCRD@0.2 | 50 | power80 | `~1` | score | 0.266 | 0.942 | 0.9 | ok |
| Fixed:iBCRD@0.2 | 200 | power80 | `~1` | score | 0.33 | 0.94 | 0.938 | ok |
| Fixed:iBCRD@0.2 | 50 | power20 | `~1` | wald | 0.112 | 0.886 | 0.9 | ok |
| Fixed:iBCRD@0.2 | 200 | power20 | `~1` | wald | 0.088 | 0.936 | 0.938 | ok |
| Fixed:iBCRD@0.2 | 50 | power50 | `~1` | wald | 0.196 | 0.886 | 0.9 | ok |
| Fixed:iBCRD@0.2 | 200 | power50 | `~1` | wald | 0.204 | 0.944 | 0.938 | ok |
| Fixed:iBCRD@0.2 | 50 | power80 | `~1` | wald | 0.324 | 0.908 | 0.9 | ok |
| Fixed:iBCRD@0.2 | 200 | power80 | `~1` | wald | 0.37 | 0.944 | 0.938 | ok |
| Fixed:MatchingGreedyPairSwitching | 50 | power20 | `~.` | gradient | 0.204 | 0.934 | 0.9 | ok |
| Fixed:MatchingGreedyPairSwitching | 200 | power20 | `~.` | gradient | 0.21 | 0.944 | 0.938 | ok |
| Fixed:MatchingGreedyPairSwitching | 50 | power50 | `~.` | gradient | 0.504 | 0.942 | 0.9 | ok |
| Fixed:MatchingGreedyPairSwitching | 200 | power50 | `~.` | gradient | 0.528 | 0.944 | 0.938 | ok |
| Fixed:MatchingGreedyPairSwitching | 50 | power80 | `~.` | gradient | 0.776 | 0.926 | 0.9 | ok |
| Fixed:MatchingGreedyPairSwitching | 200 | power80 | `~.` | gradient | 0.816 | 0.942 | 0.938 | ok |
| Fixed:MatchingGreedyPairSwitching | 50 | power20 | `~.` | lik_ratio | 0.104 | 0.936 | 0.9 | ok |
| Fixed:MatchingGreedyPairSwitching | 200 | power20 | `~.` | lik_ratio | 0.21 | 0.95 | 0.938 | ok |
| Fixed:MatchingGreedyPairSwitching | 50 | power50 | `~.` | lik_ratio | 0.282 | 0.926 | 0.9 | ok |
| Fixed:MatchingGreedyPairSwitching | 200 | power50 | `~.` | lik_ratio | 0.534 | 0.946 | 0.938 | ok |
| Fixed:MatchingGreedyPairSwitching | 50 | power80 | `~.` | lik_ratio | 0.43 | 0.916 | 0.9 | ok |
| Fixed:MatchingGreedyPairSwitching | 200 | power80 | `~.` | lik_ratio | 0.808 | 0.94 | 0.938 | ok |
| Fixed:MatchingGreedyPairSwitching | 50 | power20 | `~.` | rand | 0.138 |  | 0.95 | ok |
| Fixed:MatchingGreedyPairSwitching | 200 | power20 | `~.` | rand | 0.196 |  | 0.95 | ok |
| Fixed:MatchingGreedyPairSwitching | 50 | power50 | `~.` | rand | 0.406 |  | 0.95 | ok |
| Fixed:MatchingGreedyPairSwitching | 200 | power50 | `~.` | rand | 0.49 |  | 0.95 | ok |
| Fixed:MatchingGreedyPairSwitching | 50 | power80 | `~.` | rand | 0.656 |  | 0.95 | ok |
| Fixed:MatchingGreedyPairSwitching | 200 | power80 | `~.` | rand | 0.76 |  | 0.95 | ok |
| Fixed:MatchingGreedyPairSwitching | 50 | power20 | `~.` | score | 0.198 | 0.942 | 0.9 | ok |
| Fixed:MatchingGreedyPairSwitching | 200 | power20 | `~.` | score | 0.228 | 0.936 | 0.938 | ok |
| Fixed:MatchingGreedyPairSwitching | 50 | power50 | `~.` | score | 0.48 | 0.942 | 0.9 | ok |
| Fixed:MatchingGreedyPairSwitching | 200 | power50 | `~.` | score | 0.548 | 0.93 | 0.938 | ok |
| Fixed:MatchingGreedyPairSwitching | 50 | power80 | `~.` | score | 0.742 | 0.922 | 0.9 | ok |
| Fixed:MatchingGreedyPairSwitching | 200 | power80 | `~.` | score | 0.824 | 0.936 | 0.938 | ok |
| Fixed:MatchingGreedyPairSwitching | 50 | power20 | `~.` | wald | 0.2 | 0.936 | 0.9 | ok |
| Fixed:MatchingGreedyPairSwitching | 200 | power20 | `~.` | wald | 0.222 | 0.94 | 0.938 | ok |
| Fixed:MatchingGreedyPairSwitching | 50 | power50 | `~.` | wald | 0.49 | 0.932 | 0.9 | ok |
| Fixed:MatchingGreedyPairSwitching | 200 | power50 | `~.` | wald | 0.536 | 0.942 | 0.938 | ok |
| Fixed:MatchingGreedyPairSwitching | 50 | power80 | `~.` | wald | 0.756 | 0.928 | 0.9 | ok |
| Fixed:MatchingGreedyPairSwitching | 200 | power80 | `~.` | wald | 0.818 | 0.938 | 0.938 | ok |
| Fixed:MatchingGreedyPairSwitching | 50 | power20 | `~1` | gradient | 0.094 | 0.976 | 0.9 | ok |
| Fixed:MatchingGreedyPairSwitching | 200 | power20 | `~1` | gradient | 0.112 | 0.974 | 0.938 | ok |
| Fixed:MatchingGreedyPairSwitching | 50 | power50 | `~1` | gradient | 0.276 | 0.97 | 0.9 | ok |
| Fixed:MatchingGreedyPairSwitching | 200 | power50 | `~1` | gradient | 0.284 | 0.97 | 0.938 | ok |
| Fixed:MatchingGreedyPairSwitching | 50 | power80 | `~1` | gradient | 0.53 | 0.964 | 0.9 | ok |
| Fixed:MatchingGreedyPairSwitching | 200 | power80 | `~1` | gradient | 0.532 | 0.972 | 0.938 | ok |
| Fixed:MatchingGreedyPairSwitching | 50 | power20 | `~1` | lik_ratio | 0.072 | 0.972 | 0.9 | ok |
| Fixed:MatchingGreedyPairSwitching | 200 | power20 | `~1` | lik_ratio | 0.086 | 0.982 | 0.938 | ok |
| Fixed:MatchingGreedyPairSwitching | 50 | power50 | `~1` | lik_ratio | 0.194 | 0.968 | 0.9 | ok |
| Fixed:MatchingGreedyPairSwitching | 200 | power50 | `~1` | lik_ratio | 0.232 | 0.978 | 0.938 | ok |
| Fixed:MatchingGreedyPairSwitching | 50 | power80 | `~1` | lik_ratio | 0.37 | 0.968 | 0.9 | ok |
| Fixed:MatchingGreedyPairSwitching | 200 | power80 | `~1` | lik_ratio | 0.472 | 0.982 | 0.938 | ok |
| Fixed:MatchingGreedyPairSwitching | 50 | power20 | `~1` | rand | 0.128 |  | 0.95 | ok |
| Fixed:MatchingGreedyPairSwitching | 200 | power20 | `~1` | rand | 0.136 |  | 0.95 | ok |
| Fixed:MatchingGreedyPairSwitching | 50 | power50 | `~1` | rand | 0.334 |  | 0.95 | ok |
| Fixed:MatchingGreedyPairSwitching | 200 | power50 | `~1` | rand | 0.34 |  | 0.95 | ok |
| Fixed:MatchingGreedyPairSwitching | 50 | power80 | `~1` | rand | 0.562 |  | 0.95 | ok |
| Fixed:MatchingGreedyPairSwitching | 200 | power80 | `~1` | rand | 0.616 |  | 0.95 | ok |
| Fixed:MatchingGreedyPairSwitching | 50 | power20 | `~1` | score | 0.122 | 0.966 | 0.9 | ok |
| Fixed:MatchingGreedyPairSwitching | 200 | power20 | `~1` | score | 0.096 | 0.976 | 0.938 | ok |
| Fixed:MatchingGreedyPairSwitching | 50 | power50 | `~1` | score | 0.294 | 0.954 | 0.9 | ok |
| Fixed:MatchingGreedyPairSwitching | 200 | power50 | `~1` | score | 0.25 | 0.978 | 0.938 | ok |
| Fixed:MatchingGreedyPairSwitching | 50 | power80 | `~1` | score | 0.524 | 0.96 | 0.9 | ok |
| Fixed:MatchingGreedyPairSwitching | 200 | power80 | `~1` | score | 0.506 | 0.978 | 0.938 | ok |
| Fixed:MatchingGreedyPairSwitching | 50 | power20 | `~1` | wald | 0.082 | 0.976 | 0.9 | ok |
| Fixed:MatchingGreedyPairSwitching | 200 | power20 | `~1` | wald | 0.084 | 0.986 | 0.938 | ok |
| Fixed:MatchingGreedyPairSwitching | 50 | power50 | `~1` | wald | 0.258 | 0.964 | 0.9 | ok |
| Fixed:MatchingGreedyPairSwitching | 200 | power50 | `~1` | wald | 0.236 | 0.982 | 0.938 | ok |
| Fixed:MatchingGreedyPairSwitching | 50 | power80 | `~1` | wald | 0.5 | 0.964 | 0.9 | ok |
| Fixed:MatchingGreedyPairSwitching | 200 | power80 | `~1` | wald | 0.484 | 0.982 | 0.938 | ok |
| Fixed:Optimal | 50 | power20 | `~.` | gradient | 0.22 | 0.942 | 0.9 | ok |
| Fixed:Optimal | 200 | power20 | `~.` | gradient | 0.226 | 0.956 | 0.938 | ok |
| Fixed:Optimal | 50 | power50 | `~.` | gradient | 0.492 | 0.946 | 0.9 | ok |
| Fixed:Optimal | 200 | power50 | `~.` | gradient | 0.506 | 0.956 | 0.938 | ok |
| Fixed:Optimal | 50 | power80 | `~.` | gradient | 0.768 | 0.934 | 0.9 | ok |
| Fixed:Optimal | 200 | power80 | `~.` | gradient | 0.79 | 0.944 | 0.938 | ok |
| Fixed:Optimal | 50 | power20 | `~.` | lik_ratio | 0.116 | 0.948 | 0.9 | ok |
| Fixed:Optimal | 200 | power20 | `~.` | lik_ratio | 0.236 | 0.956 | 0.938 | ok |
| Fixed:Optimal | 50 | power50 | `~.` | lik_ratio | 0.266 | 0.942 | 0.9 | ok |
| Fixed:Optimal | 200 | power50 | `~.` | lik_ratio | 0.502 | 0.954 | 0.938 | ok |
| Fixed:Optimal | 50 | power80 | `~.` | lik_ratio | 0.372 | 0.922 | 0.9 | ok |
| Fixed:Optimal | 200 | power80 | `~.` | lik_ratio | 0.79 | 0.944 | 0.938 | ok |
| Fixed:Optimal | 50 | power20 | `~.` | score | 0.234 | 0.95 | 0.9 | ok |
| Fixed:Optimal | 200 | power20 | `~.` | score | 0.248 | 0.942 | 0.938 | ok |
| Fixed:Optimal | 50 | power50 | `~.` | score | 0.466 | 0.946 | 0.9 | ok |
| Fixed:Optimal | 200 | power50 | `~.` | score | 0.532 | 0.942 | 0.938 | ok |
| Fixed:Optimal | 50 | power80 | `~.` | score | 0.722 | 0.93 | 0.9 | ok |
| Fixed:Optimal | 200 | power80 | `~.` | score | 0.806 | 0.938 | 0.938 | ok |
| Fixed:Optimal | 50 | power20 | `~.` | wald | 0.226 | 0.938 | 0.9 | ok |
| Fixed:Optimal | 200 | power20 | `~.` | wald | 0.244 | 0.946 | 0.938 | ok |
| Fixed:Optimal | 50 | power50 | `~.` | wald | 0.496 | 0.944 | 0.9 | ok |
| Fixed:Optimal | 200 | power50 | `~.` | wald | 0.524 | 0.94 | 0.938 | ok |
| Fixed:Optimal | 50 | power80 | `~.` | wald | 0.74 | 0.94 | 0.9 | ok |
| Fixed:Optimal | 200 | power80 | `~.` | wald | 0.804 | 0.934 | 0.938 | ok |
| Fixed:Optimal | 50 | power20 | `~1` | gradient | 0.116 | 0.97 | 0.9 | ok |
| Fixed:Optimal | 200 | power20 | `~1` | gradient | 0.122 | 0.97 | 0.938 | ok |
| Fixed:Optimal | 50 | power50 | `~1` | gradient | 0.27 | 0.976 | 0.9 | ok |
| Fixed:Optimal | 200 | power50 | `~1` | gradient | 0.28 | 0.966 | 0.938 | ok |
| Fixed:Optimal | 50 | power80 | `~1` | gradient | 0.508 | 0.964 | 0.9 | ok |
| Fixed:Optimal | 200 | power80 | `~1` | gradient | 0.522 | 0.972 | 0.938 | ok |
| Fixed:Optimal | 50 | power20 | `~1` | lik_ratio | 0.086 | 0.964 | 0.9 | ok |
| Fixed:Optimal | 200 | power20 | `~1` | lik_ratio | 0.102 | 0.974 | 0.938 | ok |
| Fixed:Optimal | 50 | power50 | `~1` | lik_ratio | 0.18 | 0.964 | 0.9 | ok |
| Fixed:Optimal | 200 | power50 | `~1` | lik_ratio | 0.246 | 0.976 | 0.938 | ok |
| Fixed:Optimal | 50 | power80 | `~1` | lik_ratio | 0.344 | 0.956 | 0.9 | ok |
| Fixed:Optimal | 200 | power80 | `~1` | lik_ratio | 0.476 | 0.976 | 0.938 | ok |
| Fixed:Optimal | 50 | power20 | `~1` | score | 0.132 | 0.962 | 0.9 | ok |
| Fixed:Optimal | 200 | power20 | `~1` | score | 0.112 | 0.972 | 0.938 | ok |
| Fixed:Optimal | 50 | power50 | `~1` | score | 0.278 | 0.956 | 0.9 | ok |
| Fixed:Optimal | 200 | power50 | `~1` | score | 0.262 | 0.97 | 0.938 | ok |
| Fixed:Optimal | 50 | power80 | `~1` | score | 0.508 | 0.952 | 0.9 | ok |
| Fixed:Optimal | 200 | power80 | `~1` | score | 0.496 | 0.97 | 0.938 | ok |
| Fixed:Optimal | 50 | power20 | `~1` | wald | 0.1 | 0.972 | 0.9 | ok |
| Fixed:Optimal | 200 | power20 | `~1` | wald | 0.1 | 0.974 | 0.938 | ok |
| Fixed:Optimal | 50 | power50 | `~1` | wald | 0.26 | 0.968 | 0.9 | ok |
| Fixed:Optimal | 200 | power50 | `~1` | wald | 0.252 | 0.978 | 0.938 | ok |
| Fixed:Optimal | 50 | power80 | `~1` | wald | 0.47 | 0.962 | 0.9 | ok |
| Fixed:Optimal | 200 | power80 | `~1` | wald | 0.488 | 0.972 | 0.938 | ok |
| Fixed:Optimal@0.2 | 50 | power20 | `~.` | gradient | 0.236 | 0.912 | 0.9 | ok |
| Fixed:Optimal@0.2 | 200 | power20 | `~.` | gradient | 0.13 | 0.936 | 0.938 | ok |
| Fixed:Optimal@0.2 | 50 | power50 | `~.` | gradient | 0.428 | 0.906 | 0.9 | ok |
| Fixed:Optimal@0.2 | 200 | power50 | `~.` | gradient | 0.34 | 0.93 | 0.938 | ok |
| Fixed:Optimal@0.2 | 50 | power80 | `~.` | gradient | 0.646 | 0.904 | 0.9 | ok |
| Fixed:Optimal@0.2 | 200 | power80 | `~.` | gradient | 0.636 | 0.934 | 0.938 | ok |
| Fixed:Optimal@0.2 | 50 | power20 | `~.` | lik_ratio | 0.152 | 0.878 | 0.9 | ok |
| Fixed:Optimal@0.2 | 200 | power20 | `~.` | lik_ratio | 0.118 | 0.928 | 0.938 | ok |
| Fixed:Optimal@0.2 | 50 | power50 | `~.` | lik_ratio | 0.28 | 0.89 | 0.9 | ok |
| Fixed:Optimal@0.2 | 200 | power50 | `~.` | lik_ratio | 0.306 | 0.938 | 0.938 | ok |
| Fixed:Optimal@0.2 | 50 | power80 | `~.` | lik_ratio | 0.434 | 0.9 | 0.9 | ok |
| Fixed:Optimal@0.2 | 200 | power80 | `~.` | lik_ratio | 0.576 | 0.928 | 0.938 | ok |
| Fixed:Optimal@0.2 | 50 | power20 | `~.` | score | 0.188 | 0.922 | 0.9 | ok |
| Fixed:Optimal@0.2 | 200 | power20 | `~.` | score | 0.12 | 0.92 | 0.95 | ok |
| Fixed:Optimal@0.2 | 50 | power50 | `~.` | score | 0.346 | 0.926 | 0.9 | ok |
| Fixed:Optimal@0.2 | 200 | power50 | `~.` | score | 0.3 | 0.924 | 0.938 | ok |
| Fixed:Optimal@0.2 | 50 | power80 | `~.` | score | 0.552 | 0.944 | 0.9 | ok |
| Fixed:Optimal@0.2 | 200 | power80 | `~.` | score | 0.562 | 0.918 | 0.938 | ok |
| Fixed:Optimal@0.2 | 50 | power20 | `~.` | wald | 0.206 | 0.886 | 0.9 | ok |
| Fixed:Optimal@0.2 | 200 | power20 | `~.` | wald | 0.128 | 0.918 | 0.938 | ok |
| Fixed:Optimal@0.2 | 50 | power50 | `~.` | wald | 0.38 | 0.888 | 0.9 | ok |
| Fixed:Optimal@0.2 | 200 | power50 | `~.` | wald | 0.324 | 0.92 | 0.938 | ok |
| Fixed:Optimal@0.2 | 50 | power80 | `~.` | wald | 0.556 | 0.882 | 0.9 | ok |
| Fixed:Optimal@0.2 | 200 | power80 | `~.` | wald | 0.594 | 0.918 | 0.938 | ok |
| Fixed:Optimal@0.2 | 50 | power20 | `~1` | gradient | 0.104 | 0.954 | 0.9 | ok |
| Fixed:Optimal@0.2 | 200 | power20 | `~1` | gradient | 0.056 | 0.978 | 0.938 | ok |
| Fixed:Optimal@0.2 | 50 | power50 | `~1` | gradient | 0.216 | 0.952 | 0.9 | ok |
| Fixed:Optimal@0.2 | 200 | power50 | `~1` | gradient | 0.168 | 0.982 | 0.938 | ok |
| Fixed:Optimal@0.2 | 50 | power80 | `~1` | gradient | 0.412 | 0.952 | 0.9 | ok |
| Fixed:Optimal@0.2 | 200 | power80 | `~1` | gradient | 0.34 | 0.982 | 0.938 | ok |
| Fixed:Optimal@0.2 | 50 | power20 | `~1` | lik_ratio | 0.044 | 0.944 | 0.9 | ok |
| Fixed:Optimal@0.2 | 200 | power20 | `~1` | lik_ratio | 0.032 | 0.978 | 0.938 | ok |
| Fixed:Optimal@0.2 | 50 | power50 | `~1` | lik_ratio | 0.11 | 0.946 | 0.9 | ok |
| Fixed:Optimal@0.2 | 200 | power50 | `~1` | lik_ratio | 0.094 | 0.988 | 0.938 | ok |
| Fixed:Optimal@0.2 | 50 | power80 | `~1` | lik_ratio | 0.23 | 0.952 | 0.9 | ok |
| Fixed:Optimal@0.2 | 200 | power80 | `~1` | lik_ratio | 0.244 | 0.988 | 0.938 | ok |
| Fixed:Optimal@0.2 | 50 | power20 | `~1` | score | 0.064 | 0.958 | 0.9 | ok |
| Fixed:Optimal@0.2 | 200 | power20 | `~1` | score | 0.028 | 0.972 | 0.938 | ok |
| Fixed:Optimal@0.2 | 50 | power50 | `~1` | score | 0.134 | 0.952 | 0.9 | ok |
| Fixed:Optimal@0.2 | 200 | power50 | `~1` | score | 0.094 | 0.982 | 0.938 | ok |
| Fixed:Optimal@0.2 | 50 | power80 | `~1` | score | 0.276 | 0.962 | 0.9 | ok |
| Fixed:Optimal@0.2 | 200 | power80 | `~1` | score | 0.234 | 0.98 | 0.938 | ok |
| Fixed:Optimal@0.2 | 50 | power20 | `~1` | wald | 0.078 | 0.942 | 0.9 | ok |
| Fixed:Optimal@0.2 | 200 | power20 | `~1` | wald | 0.042 | 0.974 | 0.938 | ok |
| Fixed:Optimal@0.2 | 50 | power50 | `~1` | wald | 0.162 | 0.936 | 0.9 | ok |
| Fixed:Optimal@0.2 | 200 | power50 | `~1` | wald | 0.112 | 0.982 | 0.938 | ok |
| Fixed:Optimal@0.2 | 50 | power80 | `~1` | wald | 0.298 | 0.948 | 0.9 | ok |
| Fixed:Optimal@0.2 | 200 | power80 | `~1` | wald | 0.27 | 0.984 | 0.938 | ok |
| Fixed:OptimalBlocks | 50 | power20 | `~.` | gradient | 0.22 | 0.946 | 0.9 | ok |
| Fixed:OptimalBlocks | 200 | power20 | `~.` | gradient | 0.238 | 0.958 | 0.938 | ok |
| Fixed:OptimalBlocks | 50 | power50 | `~.` | gradient | 0.484 | 0.936 | 0.9 | ok |
| Fixed:OptimalBlocks | 200 | power50 | `~.` | gradient | 0.56 | 0.956 | 0.938 | ok |
| Fixed:OptimalBlocks | 50 | power80 | `~.` | gradient | 0.728 | 0.932 | 0.9 | ok |
| Fixed:OptimalBlocks | 200 | power80 | `~.` | gradient | 0.86 | 0.966 | 0.938 | ok |
| Fixed:OptimalBlocks | 50 | power20 | `~.` | lik_ratio | 0.116 | 0.936 | 0.9 | ok |
| Fixed:OptimalBlocks | 200 | power20 | `~.` | lik_ratio | 0.25 | 0.956 | 0.938 | ok |
| Fixed:OptimalBlocks | 50 | power50 | `~.` | lik_ratio | 0.24 | 0.932 | 0.9 | ok |
| Fixed:OptimalBlocks | 200 | power50 | `~.` | lik_ratio | 0.548 | 0.958 | 0.938 | ok |
| Fixed:OptimalBlocks | 50 | power80 | `~.` | lik_ratio | 0.33 | 0.932 | 0.9 | ok |
| Fixed:OptimalBlocks | 200 | power80 | `~.` | lik_ratio | 0.85 | 0.964 | 0.938 | ok |
| Fixed:OptimalBlocks | 50 | power20 | `~.` | rand | 0.156 |  | 0.95 | ok |
| Fixed:OptimalBlocks | 200 | power20 | `~.` | rand | 0.22 |  | 0.95 | ok |
| Fixed:OptimalBlocks | 50 | power50 | `~.` | rand | 0.42 |  | 0.95 | ok |
| Fixed:OptimalBlocks | 200 | power50 | `~.` | rand | 0.524 |  | 0.95 | ok |
| Fixed:OptimalBlocks | 50 | power80 | `~.` | rand | 0.648 |  | 0.95 | ok |
| Fixed:OptimalBlocks | 200 | power80 | `~.` | rand | 0.814 |  | 0.95 | ok |
| Fixed:OptimalBlocks | 50 | power20 | `~.` | score | 0.202 | 0.948 | 0.9 | ok |
| Fixed:OptimalBlocks | 200 | power20 | `~.` | score | 0.272 | 0.948 | 0.938 | ok |
| Fixed:OptimalBlocks | 50 | power50 | `~.` | score | 0.442 | 0.952 | 0.9 | ok |
| Fixed:OptimalBlocks | 200 | power50 | `~.` | score | 0.564 | 0.95 | 0.938 | ok |
| Fixed:OptimalBlocks | 50 | power80 | `~.` | score | 0.684 | 0.944 | 0.9 | ok |
| Fixed:OptimalBlocks | 200 | power80 | `~.` | score | 0.864 | 0.962 | 0.938 | ok |
| Fixed:OptimalBlocks | 50 | power20 | `~.` | wald | 0.224 | 0.944 | 0.9 | ok |
| Fixed:OptimalBlocks | 200 | power20 | `~.` | wald | 0.264 | 0.954 | 0.938 | ok |
| Fixed:OptimalBlocks | 50 | power50 | `~.` | wald | 0.486 | 0.932 | 0.9 | ok |
| Fixed:OptimalBlocks | 200 | power50 | `~.` | wald | 0.564 | 0.952 | 0.938 | ok |
| Fixed:OptimalBlocks | 50 | power80 | `~.` | wald | 0.708 | 0.932 | 0.9 | ok |
| Fixed:OptimalBlocks | 200 | power80 | `~.` | wald | 0.858 | 0.958 | 0.938 | ok |
| Fixed:OptimalBlocks | 50 | power20 | `~1` | gradient | 0.124 | 0.946 | 0.9 | ok |
| Fixed:OptimalBlocks | 200 | power20 | `~1` | gradient | 0.154 | 0.964 | 0.938 | ok |
| Fixed:OptimalBlocks | 50 | power50 | `~1` | gradient | 0.28 | 0.95 | 0.9 | ok |
| Fixed:OptimalBlocks | 200 | power50 | `~1` | gradient | 0.326 | 0.958 | 0.938 | ok |
| Fixed:OptimalBlocks | 50 | power80 | `~1` | gradient | 0.52 | 0.952 | 0.9 | ok |
| Fixed:OptimalBlocks | 200 | power80 | `~1` | gradient | 0.584 | 0.966 | 0.938 | ok |
| Fixed:OptimalBlocks | 50 | power20 | `~1` | lik_ratio | 0.1 | 0.942 | 0.9 | ok |
| Fixed:OptimalBlocks | 200 | power20 | `~1` | lik_ratio | 0.126 | 0.97 | 0.938 | ok |
| Fixed:OptimalBlocks | 50 | power50 | `~1` | lik_ratio | 0.206 | 0.942 | 0.9 | ok |
| Fixed:OptimalBlocks | 200 | power50 | `~1` | lik_ratio | 0.282 | 0.972 | 0.938 | ok |
| Fixed:OptimalBlocks | 50 | power80 | `~1` | lik_ratio | 0.35 | 0.946 | 0.9 | ok |
| Fixed:OptimalBlocks | 200 | power80 | `~1` | lik_ratio | 0.516 | 0.972 | 0.938 | ok |
| Fixed:OptimalBlocks | 50 | power20 | `~1` | rand | 0.132 |  | 0.95 | ok |
| Fixed:OptimalBlocks | 200 | power20 | `~1` | rand | 0.15 |  | 0.95 | ok |
| Fixed:OptimalBlocks | 50 | power50 | `~1` | rand | 0.296 |  | 0.95 | ok |
| Fixed:OptimalBlocks | 200 | power50 | `~1` | rand | 0.326 |  | 0.95 | ok |
| Fixed:OptimalBlocks | 50 | power80 | `~1` | rand | 0.502 |  | 0.95 | ok |
| Fixed:OptimalBlocks | 200 | power80 | `~1` | rand | 0.574 |  | 0.95 | ok |
| Fixed:OptimalBlocks | 50 | power20 | `~1` | score | 0.146 | 0.93 | 0.9 | ok |
| Fixed:OptimalBlocks | 200 | power20 | `~1` | score | 0.142 | 0.968 | 0.938 | ok |
| Fixed:OptimalBlocks | 50 | power50 | `~1` | score | 0.308 | 0.938 | 0.9 | ok |
| Fixed:OptimalBlocks | 200 | power50 | `~1` | score | 0.302 | 0.968 | 0.938 | ok |
| Fixed:OptimalBlocks | 50 | power80 | `~1` | score | 0.52 | 0.944 | 0.9 | ok |
| Fixed:OptimalBlocks | 200 | power80 | `~1` | score | 0.54 | 0.97 | 0.938 | ok |
| Fixed:OptimalBlocks | 50 | power20 | `~1` | wald | 0.118 | 0.948 | 0.9 | ok |
| Fixed:OptimalBlocks | 200 | power20 | `~1` | wald | 0.128 | 0.97 | 0.938 | ok |
| Fixed:OptimalBlocks | 50 | power50 | `~1` | wald | 0.294 | 0.954 | 0.9 | ok |
| Fixed:OptimalBlocks | 200 | power50 | `~1` | wald | 0.284 | 0.972 | 0.938 | ok |
| Fixed:OptimalBlocks | 50 | power80 | `~1` | wald | 0.496 | 0.954 | 0.9 | ok |
| Fixed:OptimalBlocks | 200 | power80 | `~1` | wald | 0.518 | 0.972 | 0.938 | ok |
| Fixed:OptimalBlocks@0.2 | 50 | power20 | `~.` | gradient | 0.156 | 0.928 | 0.9 | ok |
| Fixed:OptimalBlocks@0.2 | 200 | power20 | `~.` | gradient | 0.198 | 0.95 | 0.938 | ok |
| Fixed:OptimalBlocks@0.2 | 50 | power50 | `~.` | gradient | 0.374 | 0.934 | 0.9 | ok |
| Fixed:OptimalBlocks@0.2 | 200 | power50 | `~.` | gradient | 0.448 | 0.944 | 0.938 | ok |
| Fixed:OptimalBlocks@0.2 | 50 | power80 | `~.` | gradient | 0.592 | 0.932 | 0.9 | ok |
| Fixed:OptimalBlocks@0.2 | 200 | power80 | `~.` | gradient | 0.688 | 0.948 | 0.938 | ok |
| Fixed:OptimalBlocks@0.2 | 50 | power20 | `~.` | lik_ratio | 0.086 | 0.896 | 0.9 | ok |
| Fixed:OptimalBlocks@0.2 | 200 | power20 | `~.` | lik_ratio | 0.17 | 0.952 | 0.938 | ok |
| Fixed:OptimalBlocks@0.2 | 50 | power50 | `~.` | lik_ratio | 0.208 | 0.898 | 0.9 | ok |
| Fixed:OptimalBlocks@0.2 | 200 | power50 | `~.` | lik_ratio | 0.41 | 0.956 | 0.938 | ok |
| Fixed:OptimalBlocks@0.2 | 50 | power80 | `~.` | lik_ratio | 0.366 | 0.904 | 0.9 | ok |
| Fixed:OptimalBlocks@0.2 | 200 | power80 | `~.` | lik_ratio | 0.646 | 0.95 | 0.938 | ok |
| Fixed:OptimalBlocks@0.2 | 50 | power20 | `~.` | rand | 0.132 |  | 0.95 | ok |
| Fixed:OptimalBlocks@0.2 | 200 | power20 | `~.` | rand | 0.176 |  | 0.95 | ok |
| Fixed:OptimalBlocks@0.2 | 50 | power50 | `~.` | rand | 0.288 |  | 0.95 | ok |
| Fixed:OptimalBlocks@0.2 | 200 | power50 | `~.` | rand | 0.412 |  | 0.95 | ok |
| Fixed:OptimalBlocks@0.2 | 50 | power80 | `~.` | rand | 0.48 |  | 0.95 | ok |
| Fixed:OptimalBlocks@0.2 | 200 | power80 | `~.` | rand | 0.652 |  | 0.95 | ok |
| Fixed:OptimalBlocks@0.2 | 50 | power20 | `~.` | score | 0.126 | 0.946 | 0.9 | ok |
| Fixed:OptimalBlocks@0.2 | 200 | power20 | `~.` | score | 0.168 | 0.946 | 0.938 | ok |
| Fixed:OptimalBlocks@0.2 | 50 | power50 | `~.` | score | 0.294 | 0.948 | 0.9 | ok |
| Fixed:OptimalBlocks@0.2 | 200 | power50 | `~.` | score | 0.408 | 0.94 | 0.938 | ok |
| Fixed:OptimalBlocks@0.2 | 50 | power80 | `~.` | score | 0.522 | 0.952 | 0.9 | ok |
| Fixed:OptimalBlocks@0.2 | 200 | power80 | `~.` | score | 0.64 | 0.942 | 0.938 | ok |
| Fixed:OptimalBlocks@0.2 | 50 | power20 | `~.` | wald | 0.162 | 0.884 | 0.9 | ok |
| Fixed:OptimalBlocks@0.2 | 200 | power20 | `~.` | wald | 0.194 | 0.938 | 0.938 | ok |
| Fixed:OptimalBlocks@0.2 | 50 | power50 | `~.` | wald | 0.332 | 0.886 | 0.9 | ok |
| Fixed:OptimalBlocks@0.2 | 200 | power50 | `~.` | wald | 0.442 | 0.938 | 0.938 | ok |
| Fixed:OptimalBlocks@0.2 | 50 | power80 | `~.` | wald | 0.532 | 0.902 | 0.9 | ok |
| Fixed:OptimalBlocks@0.2 | 200 | power80 | `~.` | wald | 0.666 | 0.936 | 0.938 | ok |
| Fixed:OptimalBlocks@0.2 | 50 | power20 | `~1` | gradient | 0.11 | 0.958 | 0.9 | ok |
| Fixed:OptimalBlocks@0.2 | 200 | power20 | `~1` | gradient | 0.124 | 0.948 | 0.938 | ok |
| Fixed:OptimalBlocks@0.2 | 50 | power50 | `~1` | gradient | 0.23 | 0.958 | 0.9 | ok |
| Fixed:OptimalBlocks@0.2 | 200 | power50 | `~1` | gradient | 0.246 | 0.952 | 0.938 | ok |
| Fixed:OptimalBlocks@0.2 | 50 | power80 | `~1` | gradient | 0.398 | 0.948 | 0.9 | ok |
| Fixed:OptimalBlocks@0.2 | 200 | power80 | `~1` | gradient | 0.426 | 0.952 | 0.938 | ok |
| Fixed:OptimalBlocks@0.2 | 50 | power20 | `~1` | lik_ratio | 0.034 | 0.944 | 0.9 | ok |
| Fixed:OptimalBlocks@0.2 | 200 | power20 | `~1` | lik_ratio | 0.072 | 0.956 | 0.938 | ok |
| Fixed:OptimalBlocks@0.2 | 50 | power50 | `~1` | lik_ratio | 0.11 | 0.942 | 0.9 | ok |
| Fixed:OptimalBlocks@0.2 | 200 | power50 | `~1` | lik_ratio | 0.168 | 0.97 | 0.938 | ok |
| Fixed:OptimalBlocks@0.2 | 50 | power80 | `~1` | lik_ratio | 0.246 | 0.934 | 0.9 | ok |
| Fixed:OptimalBlocks@0.2 | 200 | power80 | `~1` | lik_ratio | 0.324 | 0.966 | 0.938 | ok |
| Fixed:OptimalBlocks@0.2 | 50 | power20 | `~1` | rand | 0.098 |  | 0.95 | ok |
| Fixed:OptimalBlocks@0.2 | 200 | power20 | `~1` | rand | 0.118 |  | 0.95 | ok |
| Fixed:OptimalBlocks@0.2 | 50 | power50 | `~1` | rand | 0.216 |  | 0.95 | ok |
| Fixed:OptimalBlocks@0.2 | 200 | power50 | `~1` | rand | 0.23 |  | 0.95 | ok |
| Fixed:OptimalBlocks@0.2 | 50 | power80 | `~1` | rand | 0.374 |  | 0.95 | ok |
| Fixed:OptimalBlocks@0.2 | 200 | power80 | `~1` | rand | 0.412 |  | 0.95 | ok |
| Fixed:OptimalBlocks@0.2 | 50 | power20 | `~1` | score | 0.058 | 0.956 | 0.9 | ok |
| Fixed:OptimalBlocks@0.2 | 200 | power20 | `~1` | score | 0.072 | 0.958 | 0.938 | ok |
| Fixed:OptimalBlocks@0.2 | 50 | power50 | `~1` | score | 0.152 | 0.96 | 0.9 | ok |
| Fixed:OptimalBlocks@0.2 | 200 | power50 | `~1` | score | 0.158 | 0.966 | 0.938 | ok |
| Fixed:OptimalBlocks@0.2 | 50 | power80 | `~1` | score | 0.296 | 0.962 | 0.9 | ok |
| Fixed:OptimalBlocks@0.2 | 200 | power80 | `~1` | score | 0.316 | 0.96 | 0.938 | ok |
| Fixed:OptimalBlocks@0.2 | 50 | power20 | `~1` | wald | 0.072 | 0.932 | 0.9 | ok |
| Fixed:OptimalBlocks@0.2 | 200 | power20 | `~1` | wald | 0.08 | 0.954 | 0.938 | ok |
| Fixed:OptimalBlocks@0.2 | 50 | power50 | `~1` | wald | 0.186 | 0.928 | 0.9 | ok |
| Fixed:OptimalBlocks@0.2 | 200 | power50 | `~1` | wald | 0.188 | 0.964 | 0.938 | ok |
| Fixed:OptimalBlocks@0.2 | 50 | power80 | `~1` | wald | 0.332 | 0.93 | 0.9 | ok |
| Fixed:OptimalBlocks@0.2 | 200 | power80 | `~1` | wald | 0.348 | 0.96 | 0.938 | ok |
| Fixed:Rerandomization | 50 | power20 | `~.` | gradient | 0.228 | 0.912 | 0.9 | ok |
| Fixed:Rerandomization | 200 | power20 | `~.` | gradient | 0.218 | 0.946 | 0.938 | ok |
| Fixed:Rerandomization | 50 | power50 | `~.` | gradient | 0.49 | 0.918 | 0.9 | ok |
| Fixed:Rerandomization | 200 | power50 | `~.` | gradient | 0.536 | 0.946 | 0.938 | ok |
| Fixed:Rerandomization | 50 | power80 | `~.` | gradient | 0.716 | 0.928 | 0.9 | ok |
| Fixed:Rerandomization | 200 | power80 | `~.` | gradient | 0.818 | 0.944 | 0.938 | ok |
| Fixed:Rerandomization | 50 | power20 | `~.` | lik_ratio | 0.118 | 0.91 | 0.9 | ok |
| Fixed:Rerandomization | 200 | power20 | `~.` | lik_ratio | 0.224 | 0.94 | 0.938 | ok |
| Fixed:Rerandomization | 50 | power50 | `~.` | lik_ratio | 0.236 | 0.904 | 0.9 | ok |
| Fixed:Rerandomization | 200 | power50 | `~.` | lik_ratio | 0.54 | 0.944 | 0.938 | ok |
| Fixed:Rerandomization | 50 | power80 | `~.` | lik_ratio | 0.368 | 0.9 | 0.9 | ok |
| Fixed:Rerandomization | 200 | power80 | `~.` | lik_ratio | 0.822 | 0.936 | 0.938 | ok |
| Fixed:Rerandomization | 50 | power20 | `~.` | rand | 0.174 |  | 0.95 | ok |
| Fixed:Rerandomization | 200 | power20 | `~.` | rand | 0.194 |  | 0.95 | ok |
| Fixed:Rerandomization | 50 | power50 | `~.` | rand | 0.398 |  | 0.95 | ok |
| Fixed:Rerandomization | 200 | power50 | `~.` | rand | 0.508 |  | 0.95 | ok |
| Fixed:Rerandomization | 50 | power80 | `~.` | rand | 0.642 |  | 0.95 | ok |
| Fixed:Rerandomization | 200 | power80 | `~.` | rand | 0.786 |  | 0.95 | ok |
| Fixed:Rerandomization | 50 | power20 | `~.` | score | 0.216 | 0.912 | 0.9 | ok |
| Fixed:Rerandomization | 200 | power20 | `~.` | score | 0.238 | 0.934 | 0.938 | ok |
| Fixed:Rerandomization | 50 | power50 | `~.` | score | 0.462 | 0.92 | 0.9 | ok |
| Fixed:Rerandomization | 200 | power50 | `~.` | score | 0.554 | 0.94 | 0.938 | ok |
| Fixed:Rerandomization | 50 | power80 | `~.` | score | 0.68 | 0.938 | 0.9 | ok |
| Fixed:Rerandomization | 200 | power80 | `~.` | score | 0.838 | 0.934 | 0.938 | ok |
| Fixed:Rerandomization | 50 | power20 | `~.` | wald | 0.244 | 0.906 | 0.9 | ok |
| Fixed:Rerandomization | 200 | power20 | `~.` | wald | 0.232 | 0.938 | 0.938 | ok |
| Fixed:Rerandomization | 50 | power50 | `~.` | wald | 0.478 | 0.908 | 0.9 | ok |
| Fixed:Rerandomization | 200 | power50 | `~.` | wald | 0.552 | 0.94 | 0.938 | ok |
| Fixed:Rerandomization | 50 | power80 | `~.` | wald | 0.712 | 0.92 | 0.9 | ok |
| Fixed:Rerandomization | 200 | power80 | `~.` | wald | 0.832 | 0.938 | 0.938 | ok |
| Fixed:Rerandomization | 50 | power20 | `~1` | gradient | 0.12 | 0.948 | 0.9 | ok |
| Fixed:Rerandomization | 200 | power20 | `~1` | gradient | 0.124 | 0.948 | 0.938 | ok |
| Fixed:Rerandomization | 50 | power50 | `~1` | gradient | 0.284 | 0.956 | 0.9 | ok |
| Fixed:Rerandomization | 200 | power50 | `~1` | gradient | 0.28 | 0.954 | 0.938 | ok |
| Fixed:Rerandomization | 50 | power80 | `~1` | gradient | 0.482 | 0.962 | 0.9 | ok |
| Fixed:Rerandomization | 200 | power80 | `~1` | gradient | 0.53 | 0.958 | 0.938 | ok |
| Fixed:Rerandomization | 50 | power20 | `~1` | lik_ratio | 0.08 | 0.946 | 0.9 | ok |
| Fixed:Rerandomization | 200 | power20 | `~1` | lik_ratio | 0.102 | 0.964 | 0.938 | ok |
| Fixed:Rerandomization | 50 | power50 | `~1` | lik_ratio | 0.194 | 0.956 | 0.9 | ok |
| Fixed:Rerandomization | 200 | power50 | `~1` | lik_ratio | 0.26 | 0.96 | 0.938 | ok |
| Fixed:Rerandomization | 50 | power80 | `~1` | lik_ratio | 0.334 | 0.946 | 0.9 | ok |
| Fixed:Rerandomization | 200 | power80 | `~1` | lik_ratio | 0.45 | 0.96 | 0.938 | ok |
| Fixed:Rerandomization | 50 | power20 | `~1` | rand | 0.126 |  | 0.95 | ok |
| Fixed:Rerandomization | 200 | power20 | `~1` | rand | 0.136 |  | 0.95 | ok |
| Fixed:Rerandomization | 50 | power50 | `~1` | rand | 0.296 |  | 0.95 | ok |
| Fixed:Rerandomization | 200 | power50 | `~1` | rand | 0.314 |  | 0.95 | ok |
| Fixed:Rerandomization | 50 | power80 | `~1` | rand | 0.494 |  | 0.95 | ok |
| Fixed:Rerandomization | 200 | power80 | `~1` | rand | 0.55 |  | 0.95 | ok |
| Fixed:Rerandomization | 50 | power20 | `~1` | score | 0.124 | 0.938 | 0.9 | ok |
| Fixed:Rerandomization | 200 | power20 | `~1` | score | 0.108 | 0.962 | 0.938 | ok |
| Fixed:Rerandomization | 50 | power50 | `~1` | score | 0.298 | 0.952 | 0.9 | ok |
| Fixed:Rerandomization | 200 | power50 | `~1` | score | 0.276 | 0.96 | 0.938 | ok |
| Fixed:Rerandomization | 50 | power80 | `~1` | score | 0.49 | 0.95 | 0.9 | ok |
| Fixed:Rerandomization | 200 | power80 | `~1` | score | 0.482 | 0.96 | 0.938 | ok |
| Fixed:Rerandomization | 50 | power20 | `~1` | wald | 0.11 | 0.954 | 0.9 | ok |
| Fixed:Rerandomization | 200 | power20 | `~1` | wald | 0.106 | 0.966 | 0.938 | ok |
| Fixed:Rerandomization | 50 | power50 | `~1` | wald | 0.27 | 0.956 | 0.9 | ok |
| Fixed:Rerandomization | 200 | power50 | `~1` | wald | 0.254 | 0.962 | 0.938 | ok |
| Fixed:Rerandomization | 50 | power80 | `~1` | wald | 0.46 | 0.954 | 0.9 | ok |
| Fixed:Rerandomization | 200 | power80 | `~1` | wald | 0.466 | 0.96 | 0.938 | ok |
| Fixed:Rerandomization@0.2 | 50 | power20 | `~.` | gradient | 0.186 | 0.938 | 0.9 | ok |
| Fixed:Rerandomization@0.2 | 200 | power20 | `~.` | gradient | 0.166 | 0.956 | 0.938 | ok |
| Fixed:Rerandomization@0.2 | 50 | power50 | `~.` | gradient | 0.404 | 0.936 | 0.9 | ok |
| Fixed:Rerandomization@0.2 | 200 | power50 | `~.` | gradient | 0.392 | 0.954 | 0.938 | ok |
| Fixed:Rerandomization@0.2 | 50 | power80 | `~.` | gradient | 0.641 | 0.928 | 0.9 | ok |
| Fixed:Rerandomization@0.2 | 200 | power80 | `~.` | gradient | 0.644 | 0.948 | 0.938 | ok |
| Fixed:Rerandomization@0.2 | 50 | power20 | `~.` | lik_ratio | 0.102 | 0.912 | 0.9 | ok |
| Fixed:Rerandomization@0.2 | 200 | power20 | `~.` | lik_ratio | 0.152 | 0.954 | 0.938 | ok |
| Fixed:Rerandomization@0.2 | 50 | power50 | `~.` | lik_ratio | 0.242 | 0.92 | 0.9 | ok |
| Fixed:Rerandomization@0.2 | 200 | power50 | `~.` | lik_ratio | 0.33 | 0.956 | 0.938 | ok |
| Fixed:Rerandomization@0.2 | 50 | power80 | `~.` | lik_ratio | 0.408 | 0.924 | 0.9 | ok |
| Fixed:Rerandomization@0.2 | 200 | power80 | `~.` | lik_ratio | 0.6 | 0.96 | 0.938 | ok |
| Fixed:Rerandomization@0.2 | 50 | power20 | `~.` | rand | 0.118 |  | 0.95 | ok |
| Fixed:Rerandomization@0.2 | 200 | power20 | `~.` | rand | 0.148 |  | 0.95 | ok |
| Fixed:Rerandomization@0.2 | 50 | power50 | `~.` | rand | 0.284 |  | 0.95 | ok |
| Fixed:Rerandomization@0.2 | 200 | power50 | `~.` | rand | 0.356 |  | 0.95 | ok |
| Fixed:Rerandomization@0.2 | 50 | power80 | `~.` | rand | 0.536 |  | 0.95 | ok |
| Fixed:Rerandomization@0.2 | 200 | power80 | `~.` | rand | 0.6 |  | 0.95 | ok |
| Fixed:Rerandomization@0.2 | 50 | power20 | `~.` | score | 0.144 | 0.944 | 0.9 | ok |
| Fixed:Rerandomization@0.2 | 200 | power20 | `~.` | score | 0.148 | 0.948 | 0.938 | ok |
| Fixed:Rerandomization@0.2 | 50 | power50 | `~.` | score | 0.312 | 0.948 | 0.9 | ok |
| Fixed:Rerandomization@0.2 | 200 | power50 | `~.` | score | 0.326 | 0.948 | 0.938 | ok |
| Fixed:Rerandomization@0.2 | 50 | power80 | `~.` | score | 0.52 | 0.954 | 0.9 | ok |
| Fixed:Rerandomization@0.2 | 200 | power80 | `~.` | score | 0.594 | 0.948 | 0.938 | ok |
| Fixed:Rerandomization@0.2 | 50 | power20 | `~.` | wald | 0.158 | 0.912 | 0.9 | ok |
| Fixed:Rerandomization@0.2 | 200 | power20 | `~.` | wald | 0.162 | 0.948 | 0.938 | ok |
| Fixed:Rerandomization@0.2 | 50 | power50 | `~.` | wald | 0.33 | 0.908 | 0.9 | ok |
| Fixed:Rerandomization@0.2 | 200 | power50 | `~.` | wald | 0.368 | 0.95 | 0.938 | ok |
| Fixed:Rerandomization@0.2 | 50 | power80 | `~.` | wald | 0.553 | 0.918 | 0.9 | ok |
| Fixed:Rerandomization@0.2 | 200 | power80 | `~.` | wald | 0.628 | 0.948 | 0.938 | ok |
| Fixed:Rerandomization@0.2 | 50 | power20 | `~1` | gradient | 0.108 | 0.958 | 0.9 | ok |
| Fixed:Rerandomization@0.2 | 200 | power20 | `~1` | gradient | 0.118 | 0.948 | 0.938 | ok |
| Fixed:Rerandomization@0.2 | 50 | power50 | `~1` | gradient | 0.228 | 0.96 | 0.9 | ok |
| Fixed:Rerandomization@0.2 | 200 | power50 | `~1` | gradient | 0.238 | 0.952 | 0.938 | ok |
| Fixed:Rerandomization@0.2 | 50 | power80 | `~1` | gradient | 0.417 | 0.964 | 0.9 | ok |
| Fixed:Rerandomization@0.2 | 200 | power80 | `~1` | gradient | 0.426 | 0.95 | 0.938 | ok |
| Fixed:Rerandomization@0.2 | 50 | power20 | `~1` | lik_ratio | 0.05 | 0.954 | 0.9 | ok |
| Fixed:Rerandomization@0.2 | 200 | power20 | `~1` | lik_ratio | 0.072 | 0.966 | 0.938 | ok |
| Fixed:Rerandomization@0.2 | 50 | power50 | `~1` | lik_ratio | 0.11 | 0.962 | 0.9 | ok |
| Fixed:Rerandomization@0.2 | 200 | power50 | `~1` | lik_ratio | 0.142 | 0.966 | 0.938 | ok |
| Fixed:Rerandomization@0.2 | 50 | power80 | `~1` | lik_ratio | 0.238 | 0.972 | 0.9 | ok |
| Fixed:Rerandomization@0.2 | 200 | power80 | `~1` | lik_ratio | 0.308 | 0.966 | 0.938 | ok |
| Fixed:Rerandomization@0.2 | 50 | power20 | `~1` | rand | 0.12 |  | 0.95 | ok |
| Fixed:Rerandomization@0.2 | 200 | power20 | `~1` | rand | 0.118 |  | 0.95 | ok |
| Fixed:Rerandomization@0.2 | 50 | power50 | `~1` | rand | 0.218 |  | 0.95 | ok |
| Fixed:Rerandomization@0.2 | 200 | power50 | `~1` | rand | 0.232 |  | 0.95 | ok |
| Fixed:Rerandomization@0.2 | 50 | power80 | `~1` | rand | 0.408 |  | 0.95 | ok |
| Fixed:Rerandomization@0.2 | 200 | power80 | `~1` | rand | 0.422 |  | 0.95 | ok |
| Fixed:Rerandomization@0.2 | 50 | power20 | `~1` | score | 0.068 | 0.966 | 0.9 | ok |
| Fixed:Rerandomization@0.2 | 200 | power20 | `~1` | score | 0.072 | 0.964 | 0.938 | ok |
| Fixed:Rerandomization@0.2 | 50 | power50 | `~1` | score | 0.134 | 0.97 | 0.9 | ok |
| Fixed:Rerandomization@0.2 | 200 | power50 | `~1` | score | 0.136 | 0.962 | 0.938 | ok |
| Fixed:Rerandomization@0.2 | 50 | power80 | `~1` | score | 0.272 | 0.982 | 0.9 | ok |
| Fixed:Rerandomization@0.2 | 200 | power80 | `~1` | score | 0.308 | 0.96 | 0.938 | ok |
| Fixed:Rerandomization@0.2 | 50 | power20 | `~1` | wald | 0.076 | 0.942 | 0.9 | ok |
| Fixed:Rerandomization@0.2 | 200 | power20 | `~1` | wald | 0.082 | 0.962 | 0.938 | ok |
| Fixed:Rerandomization@0.2 | 50 | power50 | `~1` | wald | 0.172 | 0.948 | 0.9 | ok |
| Fixed:Rerandomization@0.2 | 200 | power50 | `~1` | wald | 0.164 | 0.954 | 0.938 | ok |
| Fixed:Rerandomization@0.2 | 50 | power80 | `~1` | wald | 0.313 | 0.946 | 0.9 | ok |
| Fixed:Rerandomization@0.2 | 200 | power80 | `~1` | wald | 0.338 | 0.956 | 0.938 | ok |
| SeqOneByOne:Atkinson | 50 | power20 | `~.` | gradient | 0.222 | 0.932 | 0.9 | ok |
| SeqOneByOne:Atkinson | 200 | power20 | `~.` | gradient | 0.232 | 0.954 | 0.938 | ok |
| SeqOneByOne:Atkinson | 50 | power50 | `~.` | gradient | 0.472 | 0.932 | 0.9 | ok |
| SeqOneByOne:Atkinson | 200 | power50 | `~.` | gradient | 0.562 | 0.954 | 0.938 | ok |
| SeqOneByOne:Atkinson | 50 | power80 | `~.` | gradient | 0.738 | 0.932 | 0.9 | ok |
| SeqOneByOne:Atkinson | 200 | power80 | `~.` | gradient | 0.844 | 0.962 | 0.938 | ok |
| SeqOneByOne:Atkinson | 50 | power20 | `~.` | lik_ratio | 0.102 | 0.932 | 0.9 | ok |
| SeqOneByOne:Atkinson | 200 | power20 | `~.` | lik_ratio | 0.236 | 0.944 | 0.938 | ok |
| SeqOneByOne:Atkinson | 50 | power50 | `~.` | lik_ratio | 0.24 | 0.922 | 0.9 | ok |
| SeqOneByOne:Atkinson | 200 | power50 | `~.` | lik_ratio | 0.562 | 0.954 | 0.938 | ok |
| SeqOneByOne:Atkinson | 50 | power80 | `~.` | lik_ratio | 0.364 | 0.92 | 0.9 | ok |
| SeqOneByOne:Atkinson | 200 | power80 | `~.` | lik_ratio | 0.842 | 0.964 | 0.938 | ok |
| SeqOneByOne:Atkinson | 50 | power20 | `~.` | rand | 0.17 |  | 0.95 | ok |
| SeqOneByOne:Atkinson | 200 | power20 | `~.` | rand | 0.196 |  | 0.95 | ok |
| SeqOneByOne:Atkinson | 50 | power50 | `~.` | rand | 0.41 |  | 0.95 | ok |
| SeqOneByOne:Atkinson | 200 | power50 | `~.` | rand | 0.524 |  | 0.95 | ok |
| SeqOneByOne:Atkinson | 50 | power80 | `~.` | rand | 0.644 |  | 0.95 | ok |
| SeqOneByOne:Atkinson | 200 | power80 | `~.` | rand | 0.818 |  | 0.95 | ok |
| SeqOneByOne:Atkinson | 50 | power20 | `~.` | score | 0.2 | 0.932 | 0.9 | ok |
| SeqOneByOne:Atkinson | 200 | power20 | `~.` | score | 0.248 | 0.938 | 0.938 | ok |
| SeqOneByOne:Atkinson | 50 | power50 | `~.` | score | 0.462 | 0.94 | 0.9 | ok |
| SeqOneByOne:Atkinson | 200 | power50 | `~.` | score | 0.58 | 0.944 | 0.938 | ok |
| SeqOneByOne:Atkinson | 50 | power80 | `~.` | score | 0.678 | 0.94 | 0.9 | ok |
| SeqOneByOne:Atkinson | 200 | power80 | `~.` | score | 0.862 | 0.956 | 0.938 | ok |
| SeqOneByOne:Atkinson | 50 | power20 | `~.` | wald | 0.23 | 0.928 | 0.9 | ok |
| SeqOneByOne:Atkinson | 200 | power20 | `~.` | wald | 0.236 | 0.944 | 0.938 | ok |
| SeqOneByOne:Atkinson | 50 | power50 | `~.` | wald | 0.478 | 0.92 | 0.9 | ok |
| SeqOneByOne:Atkinson | 200 | power50 | `~.` | wald | 0.57 | 0.942 | 0.938 | ok |
| SeqOneByOne:Atkinson | 50 | power80 | `~.` | wald | 0.726 | 0.922 | 0.9 | ok |
| SeqOneByOne:Atkinson | 200 | power80 | `~.` | wald | 0.85 | 0.956 | 0.938 | ok |
| SeqOneByOne:Atkinson | 50 | power20 | `~1` | gradient | 0.084 | 0.966 | 0.9 | ok |
| SeqOneByOne:Atkinson | 200 | power20 | `~1` | gradient | 0.132 | 0.964 | 0.938 | ok |
| SeqOneByOne:Atkinson | 50 | power50 | `~1` | gradient | 0.262 | 0.96 | 0.9 | ok |
| SeqOneByOne:Atkinson | 200 | power50 | `~1` | gradient | 0.292 | 0.96 | 0.938 | ok |
| SeqOneByOne:Atkinson | 50 | power80 | `~1` | gradient | 0.496 | 0.966 | 0.9 | ok |
| SeqOneByOne:Atkinson | 200 | power80 | `~1` | gradient | 0.558 | 0.962 | 0.938 | ok |
| SeqOneByOne:Atkinson | 50 | power20 | `~1` | lik_ratio | 0.054 | 0.958 | 0.9 | ok |
| SeqOneByOne:Atkinson | 200 | power20 | `~1` | lik_ratio | 0.106 | 0.972 | 0.938 | ok |
| SeqOneByOne:Atkinson | 50 | power50 | `~1` | lik_ratio | 0.168 | 0.958 | 0.9 | ok |
| SeqOneByOne:Atkinson | 200 | power50 | `~1` | lik_ratio | 0.262 | 0.968 | 0.938 | ok |
| SeqOneByOne:Atkinson | 50 | power80 | `~1` | lik_ratio | 0.336 | 0.966 | 0.9 | ok |
| SeqOneByOne:Atkinson | 200 | power80 | `~1` | lik_ratio | 0.504 | 0.974 | 0.938 | ok |
| SeqOneByOne:Atkinson | 50 | power20 | `~1` | rand | 0.122 |  | 0.95 | ok |
| SeqOneByOne:Atkinson | 200 | power20 | `~1` | rand | 0.146 |  | 0.95 | ok |
| SeqOneByOne:Atkinson | 50 | power50 | `~1` | rand | 0.278 |  | 0.95 | ok |
| SeqOneByOne:Atkinson | 200 | power50 | `~1` | rand | 0.32 |  | 0.95 | ok |
| SeqOneByOne:Atkinson | 50 | power80 | `~1` | rand | 0.53 |  | 0.95 | ok |
| SeqOneByOne:Atkinson | 200 | power80 | `~1` | rand | 0.584 |  | 0.95 | ok |
| SeqOneByOne:Atkinson | 50 | power20 | `~1` | score | 0.084 | 0.948 | 0.9 | ok |
| SeqOneByOne:Atkinson | 200 | power20 | `~1` | score | 0.132 | 0.97 | 0.938 | ok |
| SeqOneByOne:Atkinson | 50 | power50 | `~1` | score | 0.266 | 0.96 | 0.9 | ok |
| SeqOneByOne:Atkinson | 200 | power50 | `~1` | score | 0.278 | 0.964 | 0.938 | ok |
| SeqOneByOne:Atkinson | 50 | power80 | `~1` | score | 0.498 | 0.968 | 0.9 | ok |
| SeqOneByOne:Atkinson | 200 | power80 | `~1` | score | 0.53 | 0.97 | 0.938 | ok |
| SeqOneByOne:Atkinson | 50 | power20 | `~1` | wald | 0.068 | 0.956 | 0.9 | ok |
| SeqOneByOne:Atkinson | 200 | power20 | `~1` | wald | 0.112 | 0.97 | 0.938 | ok |
| SeqOneByOne:Atkinson | 50 | power50 | `~1` | wald | 0.244 | 0.96 | 0.9 | ok |
| SeqOneByOne:Atkinson | 200 | power50 | `~1` | wald | 0.27 | 0.974 | 0.938 | ok |
| SeqOneByOne:Atkinson | 50 | power80 | `~1` | wald | 0.462 | 0.97 | 0.9 | ok |
| SeqOneByOne:Atkinson | 200 | power80 | `~1` | wald | 0.516 | 0.972 | 0.938 | ok |
| SeqOneByOne:Bernoulli | 50 | power20 | `~.` | gradient | 0.246 | 0.92 | 0.9 | ok |
| SeqOneByOne:Bernoulli | 200 | power20 | `~.` | gradient | 0.204 | 0.956 | 0.938 | ok |
| SeqOneByOne:Bernoulli | 50 | power50 | `~.` | gradient | 0.51 | 0.926 | 0.9 | ok |
| SeqOneByOne:Bernoulli | 200 | power50 | `~.` | gradient | 0.52 | 0.958 | 0.938 | ok |
| SeqOneByOne:Bernoulli | 50 | power80 | `~.` | gradient | 0.746 | 0.922 | 0.9 | ok |
| SeqOneByOne:Bernoulli | 200 | power80 | `~.` | gradient | 0.81 | 0.948 | 0.938 | ok |
| SeqOneByOne:Bernoulli | 50 | power20 | `~.` | lik_ratio | 0.122 | 0.924 | 0.9 | ok |
| SeqOneByOne:Bernoulli | 200 | power20 | `~.` | lik_ratio | 0.202 | 0.954 | 0.938 | ok |
| SeqOneByOne:Bernoulli | 50 | power50 | `~.` | lik_ratio | 0.258 | 0.922 | 0.9 | ok |
| SeqOneByOne:Bernoulli | 200 | power50 | `~.` | lik_ratio | 0.53 | 0.954 | 0.938 | ok |
| SeqOneByOne:Bernoulli | 50 | power80 | `~.` | lik_ratio | 0.386 | 0.916 | 0.9 | ok |
| SeqOneByOne:Bernoulli | 200 | power80 | `~.` | lik_ratio | 0.81 | 0.948 | 0.938 | ok |
| SeqOneByOne:Bernoulli | 50 | power20 | `~.` | rand | 0.202 |  | 0.95 | ok |
| SeqOneByOne:Bernoulli | 200 | power20 | `~.` | rand | 0.174 |  | 0.95 | ok |
| SeqOneByOne:Bernoulli | 50 | power50 | `~.` | rand | 0.414 |  | 0.95 | ok |
| SeqOneByOne:Bernoulli | 200 | power50 | `~.` | rand | 0.49 |  | 0.95 | ok |
| SeqOneByOne:Bernoulli | 50 | power80 | `~.` | rand | 0.658 |  | 0.95 | ok |
| SeqOneByOne:Bernoulli | 200 | power80 | `~.` | rand | 0.792 |  | 0.95 | ok |
| SeqOneByOne:Bernoulli | 50 | power20 | `~.` | score | 0.228 | 0.93 | 0.9 | ok |
| SeqOneByOne:Bernoulli | 200 | power20 | `~.` | score | 0.222 | 0.944 | 0.938 | ok |
| SeqOneByOne:Bernoulli | 50 | power50 | `~.` | score | 0.468 | 0.926 | 0.9 | ok |
| SeqOneByOne:Bernoulli | 200 | power50 | `~.` | score | 0.55 | 0.95 | 0.938 | ok |
| SeqOneByOne:Bernoulli | 50 | power80 | `~.` | score | 0.704 | 0.938 | 0.9 | ok |
| SeqOneByOne:Bernoulli | 200 | power80 | `~.` | score | 0.822 | 0.944 | 0.938 | ok |
| SeqOneByOne:Bernoulli | 50 | power20 | `~.` | wald | 0.238 | 0.906 | 0.9 | ok |
| SeqOneByOne:Bernoulli | 200 | power20 | `~.` | wald | 0.218 | 0.946 | 0.938 | ok |
| SeqOneByOne:Bernoulli | 50 | power50 | `~.` | wald | 0.49 | 0.918 | 0.9 | ok |
| SeqOneByOne:Bernoulli | 200 | power50 | `~.` | wald | 0.54 | 0.952 | 0.938 | ok |
| SeqOneByOne:Bernoulli | 50 | power80 | `~.` | wald | 0.726 | 0.93 | 0.9 | ok |
| SeqOneByOne:Bernoulli | 200 | power80 | `~.` | wald | 0.816 | 0.944 | 0.938 | ok |
| SeqOneByOne:Bernoulli | 50 | power20 | `~1` | gradient | 0.168 | 0.92 | 0.9 | ok |
| SeqOneByOne:Bernoulli | 200 | power20 | `~1` | gradient | 0.164 | 0.946 | 0.938 | ok |
| SeqOneByOne:Bernoulli | 50 | power50 | `~1` | gradient | 0.352 | 0.932 | 0.9 | ok |
| SeqOneByOne:Bernoulli | 200 | power50 | `~1` | gradient | 0.33 | 0.93 | 0.938 | ok |
| SeqOneByOne:Bernoulli | 50 | power80 | `~1` | gradient | 0.552 | 0.946 | 0.9 | ok |
| SeqOneByOne:Bernoulli | 200 | power80 | `~1` | gradient | 0.548 | 0.932 | 0.938 | ok |
| SeqOneByOne:Bernoulli | 50 | power20 | `~1` | lik_ratio | 0.112 | 0.918 | 0.9 | ok |
| SeqOneByOne:Bernoulli | 200 | power20 | `~1` | lik_ratio | 0.144 | 0.956 | 0.938 | ok |
| SeqOneByOne:Bernoulli | 50 | power50 | `~1` | lik_ratio | 0.242 | 0.918 | 0.9 | ok |
| SeqOneByOne:Bernoulli | 200 | power50 | `~1` | lik_ratio | 0.294 | 0.946 | 0.938 | ok |
| SeqOneByOne:Bernoulli | 50 | power80 | `~1` | lik_ratio | 0.39 | 0.936 | 0.9 | ok |
| SeqOneByOne:Bernoulli | 200 | power80 | `~1` | lik_ratio | 0.5 | 0.952 | 0.938 | ok |
| SeqOneByOne:Bernoulli | 50 | power20 | `~1` | rand | 0.136 |  | 0.95 | ok |
| SeqOneByOne:Bernoulli | 200 | power20 | `~1` | rand | 0.13 |  | 0.95 | ok |
| SeqOneByOne:Bernoulli | 50 | power50 | `~1` | rand | 0.28 |  | 0.95 | ok |
| SeqOneByOne:Bernoulli | 200 | power50 | `~1` | rand | 0.268 |  | 0.95 | ok |
| SeqOneByOne:Bernoulli | 50 | power80 | `~1` | rand | 0.492 |  | 0.95 | ok |
| SeqOneByOne:Bernoulli | 200 | power80 | `~1` | rand | 0.484 |  | 0.95 | ok |
| SeqOneByOne:Bernoulli | 50 | power20 | `~1` | score | 0.176 | 0.92 | 0.9 | ok |
| SeqOneByOne:Bernoulli | 200 | power20 | `~1` | score | 0.152 | 0.954 | 0.938 | ok |
| SeqOneByOne:Bernoulli | 50 | power50 | `~1` | score | 0.37 | 0.926 | 0.9 | ok |
| SeqOneByOne:Bernoulli | 200 | power50 | `~1` | score | 0.312 | 0.944 | 0.938 | ok |
| SeqOneByOne:Bernoulli | 50 | power80 | `~1` | score | 0.548 | 0.928 | 0.9 | ok |
| SeqOneByOne:Bernoulli | 200 | power80 | `~1` | score | 0.518 | 0.948 | 0.938 | ok |
| SeqOneByOne:Bernoulli | 50 | power20 | `~1` | wald | 0.162 | 0.926 | 0.9 | ok |
| SeqOneByOne:Bernoulli | 200 | power20 | `~1` | wald | 0.138 | 0.958 | 0.938 | ok |
| SeqOneByOne:Bernoulli | 50 | power50 | `~1` | wald | 0.318 | 0.93 | 0.9 | ok |
| SeqOneByOne:Bernoulli | 200 | power50 | `~1` | wald | 0.294 | 0.948 | 0.938 | ok |
| SeqOneByOne:Bernoulli | 50 | power80 | `~1` | wald | 0.54 | 0.932 | 0.9 | ok |
| SeqOneByOne:Bernoulli | 200 | power80 | `~1` | wald | 0.506 | 0.95 | 0.938 | ok |
| SeqOneByOne:Bernoulli@0.2 | 50 | power20 | `~.` | gradient | 0.196 | 0.926 | 0.9 | ok |
| SeqOneByOne:Bernoulli@0.2 | 200 | power20 | `~.` | gradient | 0.172 | 0.944 | 0.938 | ok |
| SeqOneByOne:Bernoulli@0.2 | 50 | power50 | `~.` | gradient | 0.41 | 0.928 | 0.9 | ok |
| SeqOneByOne:Bernoulli@0.2 | 200 | power50 | `~.` | gradient | 0.398 | 0.942 | 0.938 | ok |
| SeqOneByOne:Bernoulli@0.2 | 50 | power80 | `~.` | gradient | 0.604 | 0.922 | 0.9 | ok |
| SeqOneByOne:Bernoulli@0.2 | 200 | power80 | `~.` | gradient | 0.65 | 0.946 | 0.938 | ok |
| SeqOneByOne:Bernoulli@0.2 | 50 | power20 | `~.` | lik_ratio | 0.12 | 0.906 | 0.9 | ok |
| SeqOneByOne:Bernoulli@0.2 | 200 | power20 | `~.` | lik_ratio | 0.162 | 0.938 | 0.938 | ok |
| SeqOneByOne:Bernoulli@0.2 | 50 | power50 | `~.` | lik_ratio | 0.228 | 0.92 | 0.9 | ok |
| SeqOneByOne:Bernoulli@0.2 | 200 | power50 | `~.` | lik_ratio | 0.36 | 0.952 | 0.938 | ok |
| SeqOneByOne:Bernoulli@0.2 | 50 | power80 | `~.` | lik_ratio | 0.398 | 0.934 | 0.9 | ok |
| SeqOneByOne:Bernoulli@0.2 | 200 | power80 | `~.` | lik_ratio | 0.596 | 0.944 | 0.938 | ok |
| SeqOneByOne:Bernoulli@0.2 | 50 | power20 | `~.` | rand | 0.158 |  | 0.95 | ok |
| SeqOneByOne:Bernoulli@0.2 | 200 | power20 | `~.` | rand | 0.162 |  | 0.95 | ok |
| SeqOneByOne:Bernoulli@0.2 | 50 | power50 | `~.` | rand | 0.304 |  | 0.95 | ok |
| SeqOneByOne:Bernoulli@0.2 | 200 | power50 | `~.` | rand | 0.34 |  | 0.95 | ok |
| SeqOneByOne:Bernoulli@0.2 | 50 | power80 | `~.` | rand | 0.488 |  | 0.95 | ok |
| SeqOneByOne:Bernoulli@0.2 | 200 | power80 | `~.` | rand | 0.61 |  | 0.95 | ok |
| SeqOneByOne:Bernoulli@0.2 | 50 | power20 | `~.` | score | 0.15 | 0.95 | 0.9 | ok |
| SeqOneByOne:Bernoulli@0.2 | 200 | power20 | `~.` | score | 0.16 | 0.93 | 0.938 | ok |
| SeqOneByOne:Bernoulli@0.2 | 50 | power50 | `~.` | score | 0.324 | 0.95 | 0.9 | ok |
| SeqOneByOne:Bernoulli@0.2 | 200 | power50 | `~.` | score | 0.346 | 0.938 | 0.938 | ok |
| SeqOneByOne:Bernoulli@0.2 | 50 | power80 | `~.` | score | 0.512 | 0.952 | 0.9 | ok |
| SeqOneByOne:Bernoulli@0.2 | 200 | power80 | `~.` | score | 0.594 | 0.936 | 0.938 | ok |
| SeqOneByOne:Bernoulli@0.2 | 50 | power20 | `~.` | wald | 0.18 | 0.91 | 0.9 | ok |
| SeqOneByOne:Bernoulli@0.2 | 200 | power20 | `~.` | wald | 0.18 | 0.928 | 0.938 | ok |
| SeqOneByOne:Bernoulli@0.2 | 50 | power50 | `~.` | wald | 0.346 | 0.924 | 0.9 | ok |
| SeqOneByOne:Bernoulli@0.2 | 200 | power50 | `~.` | wald | 0.376 | 0.932 | 0.938 | ok |
| SeqOneByOne:Bernoulli@0.2 | 50 | power80 | `~.` | wald | 0.524 | 0.936 | 0.9 | ok |
| SeqOneByOne:Bernoulli@0.2 | 200 | power80 | `~.` | wald | 0.622 | 0.932 | 0.938 | ok |
| SeqOneByOne:Bernoulli@0.2 | 50 | power20 | `~1` | gradient | 0.122 | 0.938 | 0.9 | ok |
| SeqOneByOne:Bernoulli@0.2 | 200 | power20 | `~1` | gradient | 0.12 | 0.934 | 0.938 | ok |
| SeqOneByOne:Bernoulli@0.2 | 50 | power50 | `~1` | gradient | 0.246 | 0.938 | 0.9 | ok |
| SeqOneByOne:Bernoulli@0.2 | 200 | power50 | `~1` | gradient | 0.238 | 0.934 | 0.938 | ok |
| SeqOneByOne:Bernoulli@0.2 | 50 | power80 | `~1` | gradient | 0.39 | 0.932 | 0.9 | ok |
| SeqOneByOne:Bernoulli@0.2 | 200 | power80 | `~1` | gradient | 0.394 | 0.928 | 0.938 | ok |
| SeqOneByOne:Bernoulli@0.2 | 50 | power20 | `~1` | lik_ratio | 0.054 | 0.928 | 0.9 | ok |
| SeqOneByOne:Bernoulli@0.2 | 200 | power20 | `~1` | lik_ratio | 0.086 | 0.948 | 0.938 | ok |
| SeqOneByOne:Bernoulli@0.2 | 50 | power50 | `~1` | lik_ratio | 0.108 | 0.92 | 0.9 | ok |
| SeqOneByOne:Bernoulli@0.2 | 200 | power50 | `~1` | lik_ratio | 0.162 | 0.96 | 0.938 | ok |
| SeqOneByOne:Bernoulli@0.2 | 50 | power80 | `~1` | lik_ratio | 0.224 | 0.936 | 0.9 | ok |
| SeqOneByOne:Bernoulli@0.2 | 200 | power80 | `~1` | lik_ratio | 0.32 | 0.946 | 0.938 | ok |
| SeqOneByOne:Bernoulli@0.2 | 50 | power20 | `~1` | rand | 0.078 |  | 0.95 | ok |
| SeqOneByOne:Bernoulli@0.2 | 200 | power20 | `~1` | rand | 0.082 |  | 0.95 | ok |
| SeqOneByOne:Bernoulli@0.2 | 50 | power50 | `~1` | rand | 0.172 |  | 0.95 | ok |
| SeqOneByOne:Bernoulli@0.2 | 200 | power50 | `~1` | rand | 0.18 |  | 0.95 | ok |
| SeqOneByOne:Bernoulli@0.2 | 50 | power80 | `~1` | rand | 0.304 |  | 0.95 | ok |
| SeqOneByOne:Bernoulli@0.2 | 200 | power80 | `~1` | rand | 0.32 |  | 0.95 | ok |
| SeqOneByOne:Bernoulli@0.2 | 50 | power20 | `~1` | score | 0.08 | 0.95 | 0.9 | ok |
| SeqOneByOne:Bernoulli@0.2 | 200 | power20 | `~1` | score | 0.084 | 0.94 | 0.938 | ok |
| SeqOneByOne:Bernoulli@0.2 | 50 | power50 | `~1` | score | 0.14 | 0.942 | 0.9 | ok |
| SeqOneByOne:Bernoulli@0.2 | 200 | power50 | `~1` | score | 0.156 | 0.948 | 0.938 | ok |
| SeqOneByOne:Bernoulli@0.2 | 50 | power80 | `~1` | score | 0.266 | 0.954 | 0.9 | ok |
| SeqOneByOne:Bernoulli@0.2 | 200 | power80 | `~1` | score | 0.3 | 0.94 | 0.938 | ok |
| SeqOneByOne:Bernoulli@0.2 | 50 | power20 | `~1` | wald | 0.108 | 0.906 | 0.9 | ok |
| SeqOneByOne:Bernoulli@0.2 | 200 | power20 | `~1` | wald | 0.09 | 0.94 | 0.938 | ok |
| SeqOneByOne:Bernoulli@0.2 | 50 | power50 | `~1` | wald | 0.176 | 0.914 | 0.9 | ok |
| SeqOneByOne:Bernoulli@0.2 | 200 | power50 | `~1` | wald | 0.186 | 0.946 | 0.938 | ok |
| SeqOneByOne:Bernoulli@0.2 | 50 | power80 | `~1` | wald | 0.297 | 0.918 | 0.9 | ok |
| SeqOneByOne:Bernoulli@0.2 | 200 | power80 | `~1` | wald | 0.346 | 0.934 | 0.938 | ok |
| SeqOneByOne:Efron | 50 | power20 | `~.` | gradient | 0.25 | 0.926 | 0.9 | ok |
| SeqOneByOne:Efron | 200 | power20 | `~.` | gradient | 0.204 | 0.93 | 0.938 | ok |
| SeqOneByOne:Efron | 50 | power50 | `~.` | gradient | 0.514 | 0.916 | 0.9 | ok |
| SeqOneByOne:Efron | 200 | power50 | `~.` | gradient | 0.486 | 0.932 | 0.938 | ok |
| SeqOneByOne:Efron | 50 | power80 | `~.` | gradient | 0.714 | 0.91 | 0.9 | ok |
| SeqOneByOne:Efron | 200 | power80 | `~.` | gradient | 0.812 | 0.934 | 0.938 | ok |
| SeqOneByOne:Efron | 50 | power20 | `~.` | lik_ratio | 0.11 | 0.912 | 0.9 | ok |
| SeqOneByOne:Efron | 200 | power20 | `~.` | lik_ratio | 0.206 | 0.938 | 0.938 | ok |
| SeqOneByOne:Efron | 50 | power50 | `~.` | lik_ratio | 0.232 | 0.906 | 0.9 | ok |
| SeqOneByOne:Efron | 200 | power50 | `~.` | lik_ratio | 0.474 | 0.934 | 0.938 | ok |
| SeqOneByOne:Efron | 50 | power80 | `~.` | lik_ratio | 0.348 | 0.9 | 0.9 | ok |
| SeqOneByOne:Efron | 200 | power80 | `~.` | lik_ratio | 0.8 | 0.94 | 0.938 | ok |
| SeqOneByOne:Efron | 50 | power20 | `~.` | rand | 0.178 |  | 0.95 | ok |
| SeqOneByOne:Efron | 200 | power20 | `~.` | rand | 0.188 |  | 0.95 | ok |
| SeqOneByOne:Efron | 50 | power50 | `~.` | rand | 0.402 |  | 0.95 | ok |
| SeqOneByOne:Efron | 200 | power50 | `~.` | rand | 0.456 |  | 0.95 | ok |
| SeqOneByOne:Efron | 50 | power80 | `~.` | rand | 0.646 |  | 0.95 | ok |
| SeqOneByOne:Efron | 200 | power80 | `~.` | rand | 0.774 |  | 0.95 | ok |
| SeqOneByOne:Efron | 50 | power20 | `~.` | score | 0.25 | 0.93 | 0.9 | ok |
| SeqOneByOne:Efron | 200 | power20 | `~.` | score | 0.22 | 0.934 | 0.938 | ok |
| SeqOneByOne:Efron | 50 | power50 | `~.` | score | 0.476 | 0.924 | 0.9 | ok |
| SeqOneByOne:Efron | 200 | power50 | `~.` | score | 0.506 | 0.926 | 0.938 | ok |
| SeqOneByOne:Efron | 50 | power80 | `~.` | score | 0.684 | 0.924 | 0.9 | ok |
| SeqOneByOne:Efron | 200 | power80 | `~.` | score | 0.814 | 0.932 | 0.938 | ok |
| SeqOneByOne:Efron | 50 | power20 | `~.` | wald | 0.252 | 0.914 | 0.9 | ok |
| SeqOneByOne:Efron | 200 | power20 | `~.` | wald | 0.22 | 0.93 | 0.938 | ok |
| SeqOneByOne:Efron | 50 | power50 | `~.` | wald | 0.516 | 0.902 | 0.9 | ok |
| SeqOneByOne:Efron | 200 | power50 | `~.` | wald | 0.492 | 0.926 | 0.938 | ok |
| SeqOneByOne:Efron | 50 | power80 | `~.` | wald | 0.7 | 0.912 | 0.9 | ok |
| SeqOneByOne:Efron | 200 | power80 | `~.` | wald | 0.818 | 0.932 | 0.938 | ok |
| SeqOneByOne:Efron | 50 | power20 | `~1` | gradient | 0.174 | 0.916 | 0.9 | ok |
| SeqOneByOne:Efron | 200 | power20 | `~1` | gradient | 0.142 | 0.932 | 0.938 | ok |
| SeqOneByOne:Efron | 50 | power50 | `~1` | gradient | 0.334 | 0.916 | 0.9 | ok |
| SeqOneByOne:Efron | 200 | power50 | `~1` | gradient | 0.322 | 0.944 | 0.938 | ok |
| SeqOneByOne:Efron | 50 | power80 | `~1` | gradient | 0.534 | 0.922 | 0.9 | ok |
| SeqOneByOne:Efron | 200 | power80 | `~1` | gradient | 0.518 | 0.94 | 0.938 | ok |
| SeqOneByOne:Efron | 50 | power20 | `~1` | lik_ratio | 0.132 | 0.906 | 0.9 | ok |
| SeqOneByOne:Efron | 200 | power20 | `~1` | lik_ratio | 0.102 | 0.944 | 0.938 | ok |
| SeqOneByOne:Efron | 50 | power50 | `~1` | lik_ratio | 0.236 | 0.918 | 0.9 | ok |
| SeqOneByOne:Efron | 200 | power50 | `~1` | lik_ratio | 0.266 | 0.952 | 0.938 | ok |
| SeqOneByOne:Efron | 50 | power80 | `~1` | lik_ratio | 0.346 | 0.914 | 0.9 | ok |
| SeqOneByOne:Efron | 200 | power80 | `~1` | lik_ratio | 0.466 | 0.952 | 0.938 | ok |
| SeqOneByOne:Efron | 50 | power20 | `~1` | rand | 0.142 |  | 0.95 | ok |
| SeqOneByOne:Efron | 200 | power20 | `~1` | rand | 0.102 |  | 0.95 | ok |
| SeqOneByOne:Efron | 50 | power50 | `~1` | rand | 0.276 |  | 0.95 | ok |
| SeqOneByOne:Efron | 200 | power50 | `~1` | rand | 0.24 |  | 0.95 | ok |
| SeqOneByOne:Efron | 50 | power80 | `~1` | rand | 0.46 |  | 0.95 | ok |
| SeqOneByOne:Efron | 200 | power80 | `~1` | rand | 0.46 |  | 0.95 | ok |
| SeqOneByOne:Efron | 50 | power20 | `~1` | score | 0.192 | 0.9 | 0.9 | ok |
| SeqOneByOne:Efron | 200 | power20 | `~1` | score | 0.122 | 0.934 | 0.938 | ok |
| SeqOneByOne:Efron | 50 | power50 | `~1` | score | 0.32 | 0.912 | 0.9 | ok |
| SeqOneByOne:Efron | 200 | power50 | `~1` | score | 0.288 | 0.944 | 0.938 | ok |
| SeqOneByOne:Efron | 50 | power80 | `~1` | score | 0.542 | 0.912 | 0.9 | ok |
| SeqOneByOne:Efron | 200 | power80 | `~1` | score | 0.478 | 0.944 | 0.938 | ok |
| SeqOneByOne:Efron | 50 | power20 | `~1` | wald | 0.176 | 0.92 | 0.9 | ok |
| SeqOneByOne:Efron | 200 | power20 | `~1` | wald | 0.118 | 0.944 | 0.938 | ok |
| SeqOneByOne:Efron | 50 | power50 | `~1` | wald | 0.298 | 0.926 | 0.9 | ok |
| SeqOneByOne:Efron | 200 | power50 | `~1` | wald | 0.27 | 0.954 | 0.938 | ok |
| SeqOneByOne:Efron | 50 | power80 | `~1` | wald | 0.516 | 0.93 | 0.9 | ok |
| SeqOneByOne:Efron | 200 | power80 | `~1` | wald | 0.48 | 0.946 | 0.938 | ok |
| SeqOneByOne:iBCRD | 50 | power20 | `~.` | gradient | 0.218 | 0.952 | 0.9 | ok |
| SeqOneByOne:iBCRD | 200 | power20 | `~.` | gradient | 0.214 | 0.948 | 0.938 | ok |
| SeqOneByOne:iBCRD | 50 | power50 | `~.` | gradient | 0.434 | 0.942 | 0.9 | ok |
| SeqOneByOne:iBCRD | 200 | power50 | `~.` | gradient | 0.532 | 0.954 | 0.938 | ok |
| SeqOneByOne:iBCRD | 50 | power80 | `~.` | gradient | 0.72 | 0.934 | 0.9 | ok |
| SeqOneByOne:iBCRD | 200 | power80 | `~.` | gradient | 0.81 | 0.95 | 0.938 | ok |
| SeqOneByOne:iBCRD | 50 | power20 | `~.` | lik_ratio | 0.1 | 0.932 | 0.9 | ok |
| SeqOneByOne:iBCRD | 200 | power20 | `~.` | lik_ratio | 0.206 | 0.94 | 0.938 | ok |
| SeqOneByOne:iBCRD | 50 | power50 | `~.` | lik_ratio | 0.244 | 0.924 | 0.9 | ok |
| SeqOneByOne:iBCRD | 200 | power50 | `~.` | lik_ratio | 0.524 | 0.95 | 0.938 | ok |
| SeqOneByOne:iBCRD | 50 | power80 | `~.` | lik_ratio | 0.372 | 0.934 | 0.9 | ok |
| SeqOneByOne:iBCRD | 200 | power80 | `~.` | lik_ratio | 0.806 | 0.942 | 0.938 | ok |
| SeqOneByOne:iBCRD | 50 | power20 | `~.` | rand | 0.16 |  | 0.95 | ok |
| SeqOneByOne:iBCRD | 200 | power20 | `~.` | rand | 0.192 |  | 0.95 | ok |
| SeqOneByOne:iBCRD | 50 | power50 | `~.` | rand | 0.382 |  | 0.95 | ok |
| SeqOneByOne:iBCRD | 200 | power50 | `~.` | rand | 0.482 |  | 0.95 | ok |
| SeqOneByOne:iBCRD | 50 | power80 | `~.` | rand | 0.608 |  | 0.95 | ok |
| SeqOneByOne:iBCRD | 200 | power80 | `~.` | rand | 0.776 |  | 0.95 | ok |
| SeqOneByOne:iBCRD | 50 | power20 | `~.` | score | 0.208 | 0.95 | 0.9 | ok |
| SeqOneByOne:iBCRD | 200 | power20 | `~.` | score | 0.22 | 0.932 | 0.938 | ok |
| SeqOneByOne:iBCRD | 50 | power50 | `~.` | score | 0.426 | 0.952 | 0.9 | ok |
| SeqOneByOne:iBCRD | 200 | power50 | `~.` | score | 0.546 | 0.938 | 0.938 | ok |
| SeqOneByOne:iBCRD | 50 | power80 | `~.` | score | 0.662 | 0.95 | 0.9 | ok |
| SeqOneByOne:iBCRD | 200 | power80 | `~.` | score | 0.818 | 0.94 | 0.938 | ok |
| SeqOneByOne:iBCRD | 50 | power20 | `~.` | wald | 0.214 | 0.936 | 0.9 | ok |
| SeqOneByOne:iBCRD | 200 | power20 | `~.` | wald | 0.222 | 0.936 | 0.938 | ok |
| SeqOneByOne:iBCRD | 50 | power50 | `~.` | wald | 0.442 | 0.936 | 0.9 | ok |
| SeqOneByOne:iBCRD | 200 | power50 | `~.` | wald | 0.54 | 0.942 | 0.938 | ok |
| SeqOneByOne:iBCRD | 50 | power80 | `~.` | wald | 0.694 | 0.936 | 0.9 | ok |
| SeqOneByOne:iBCRD | 200 | power80 | `~.` | wald | 0.808 | 0.94 | 0.938 | ok |
| SeqOneByOne:iBCRD | 50 | power20 | `~1` | gradient | 0.14 | 0.916 | 0.9 | ok |
| SeqOneByOne:iBCRD | 200 | power20 | `~1` | gradient | 0.16 | 0.922 | 0.938 | ok |
| SeqOneByOne:iBCRD | 50 | power50 | `~1` | gradient | 0.304 | 0.93 | 0.9 | ok |
| SeqOneByOne:iBCRD | 200 | power50 | `~1` | gradient | 0.326 | 0.928 | 0.938 | ok |
| SeqOneByOne:iBCRD | 50 | power80 | `~1` | gradient | 0.492 | 0.936 | 0.9 | ok |
| SeqOneByOne:iBCRD | 200 | power80 | `~1` | gradient | 0.522 | 0.928 | 0.938 | ok |
| SeqOneByOne:iBCRD | 50 | power20 | `~1` | lik_ratio | 0.108 | 0.916 | 0.9 | ok |
| SeqOneByOne:iBCRD | 200 | power20 | `~1` | lik_ratio | 0.124 | 0.936 | 0.938 | ok |
| SeqOneByOne:iBCRD | 50 | power50 | `~1` | lik_ratio | 0.216 | 0.926 | 0.9 | ok |
| SeqOneByOne:iBCRD | 200 | power50 | `~1` | lik_ratio | 0.282 | 0.944 | 0.938 | ok |
| SeqOneByOne:iBCRD | 50 | power80 | `~1` | lik_ratio | 0.344 | 0.924 | 0.9 | ok |
| SeqOneByOne:iBCRD | 200 | power80 | `~1` | lik_ratio | 0.464 | 0.938 | 0.938 | ok |
| SeqOneByOne:iBCRD | 50 | power20 | `~1` | rand | 0.116 |  | 0.95 | ok |
| SeqOneByOne:iBCRD | 200 | power20 | `~1` | rand | 0.124 |  | 0.95 | ok |
| SeqOneByOne:iBCRD | 50 | power50 | `~1` | rand | 0.26 |  | 0.95 | ok |
| SeqOneByOne:iBCRD | 200 | power50 | `~1` | rand | 0.274 |  | 0.95 | ok |
| SeqOneByOne:iBCRD | 50 | power80 | `~1` | rand | 0.434 |  | 0.95 | ok |
| SeqOneByOne:iBCRD | 200 | power80 | `~1` | rand | 0.446 |  | 0.95 | ok |
| SeqOneByOne:iBCRD | 50 | power20 | `~1` | score | 0.174 | 0.91 | 0.9 | ok |
| SeqOneByOne:iBCRD | 200 | power20 | `~1` | score | 0.14 | 0.932 | 0.938 | ok |
| SeqOneByOne:iBCRD | 50 | power50 | `~1` | score | 0.304 | 0.912 | 0.9 | ok |
| SeqOneByOne:iBCRD | 200 | power50 | `~1` | score | 0.302 | 0.934 | 0.938 | ok |
| SeqOneByOne:iBCRD | 50 | power80 | `~1` | score | 0.518 | 0.918 | 0.9 | ok |
| SeqOneByOne:iBCRD | 200 | power80 | `~1` | score | 0.482 | 0.936 | 0.938 | ok |
| SeqOneByOne:iBCRD | 50 | power20 | `~1` | wald | 0.136 | 0.918 | 0.9 | ok |
| SeqOneByOne:iBCRD | 200 | power20 | `~1` | wald | 0.122 | 0.944 | 0.938 | ok |
| SeqOneByOne:iBCRD | 50 | power50 | `~1` | wald | 0.28 | 0.93 | 0.9 | ok |
| SeqOneByOne:iBCRD | 200 | power50 | `~1` | wald | 0.288 | 0.95 | 0.938 | ok |
| SeqOneByOne:iBCRD | 50 | power80 | `~1` | wald | 0.47 | 0.94 | 0.9 | ok |
| SeqOneByOne:iBCRD | 200 | power80 | `~1` | wald | 0.472 | 0.938 | 0.938 | ok |
| SeqOneByOne:iBCRD@0.2 | 50 | power20 | `~.` | gradient | 0.194 | 0.906 | 0.9 | ok |
| SeqOneByOne:iBCRD@0.2 | 200 | power20 | `~.` | gradient | 0.174 | 0.938 | 0.938 | ok |
| SeqOneByOne:iBCRD@0.2 | 50 | power50 | `~.` | gradient | 0.407 | 0.916 | 0.9 | ok |
| SeqOneByOne:iBCRD@0.2 | 200 | power50 | `~.` | gradient | 0.374 | 0.928 | 0.938 | ok |
| SeqOneByOne:iBCRD@0.2 | 50 | power80 | `~.` | gradient | 0.599 | 0.928 | 0.9 | ok |
| SeqOneByOne:iBCRD@0.2 | 200 | power80 | `~.` | gradient | 0.662 | 0.936 | 0.938 | ok |
| SeqOneByOne:iBCRD@0.2 | 50 | power20 | `~.` | lik_ratio | 0.118 | 0.898 | 0.9 | ok |
| SeqOneByOne:iBCRD@0.2 | 200 | power20 | `~.` | lik_ratio | 0.154 | 0.946 | 0.938 | ok |
| SeqOneByOne:iBCRD@0.2 | 50 | power50 | `~.` | lik_ratio | 0.26 | 0.912 | 0.9 | ok |
| SeqOneByOne:iBCRD@0.2 | 200 | power50 | `~.` | lik_ratio | 0.32 | 0.934 | 0.938 | ok |
| SeqOneByOne:iBCRD@0.2 | 50 | power80 | `~.` | lik_ratio | 0.392 | 0.914 | 0.9 | ok |
| SeqOneByOne:iBCRD@0.2 | 200 | power80 | `~.` | lik_ratio | 0.604 | 0.942 | 0.938 | ok |
| SeqOneByOne:iBCRD@0.2 | 50 | power20 | `~.` | rand | 0.154 |  | 0.95 | ok |
| SeqOneByOne:iBCRD@0.2 | 200 | power20 | `~.` | rand | 0.152 |  | 0.95 | ok |
| SeqOneByOne:iBCRD@0.2 | 50 | power50 | `~.` | rand | 0.32 |  | 0.95 | ok |
| SeqOneByOne:iBCRD@0.2 | 200 | power50 | `~.` | rand | 0.332 |  | 0.95 | ok |
| SeqOneByOne:iBCRD@0.2 | 50 | power80 | `~.` | rand | 0.502 |  | 0.95 | ok |
| SeqOneByOne:iBCRD@0.2 | 200 | power80 | `~.` | rand | 0.62 |  | 0.95 | ok |
| SeqOneByOne:iBCRD@0.2 | 50 | power20 | `~.` | score | 0.16 | 0.938 | 0.9 | ok |
| SeqOneByOne:iBCRD@0.2 | 200 | power20 | `~.` | score | 0.15 | 0.932 | 0.938 | ok |
| SeqOneByOne:iBCRD@0.2 | 50 | power50 | `~.` | score | 0.342 | 0.944 | 0.9 | ok |
| SeqOneByOne:iBCRD@0.2 | 200 | power50 | `~.` | score | 0.31 | 0.928 | 0.938 | ok |
| SeqOneByOne:iBCRD@0.2 | 50 | power80 | `~.` | score | 0.518 | 0.952 | 0.9 | ok |
| SeqOneByOne:iBCRD@0.2 | 200 | power80 | `~.` | score | 0.594 | 0.932 | 0.938 | ok |
| SeqOneByOne:iBCRD@0.2 | 50 | power20 | `~.` | wald | 0.184 | 0.904 | 0.9 | ok |
| SeqOneByOne:iBCRD@0.2 | 200 | power20 | `~.` | wald | 0.166 | 0.936 | 0.938 | ok |
| SeqOneByOne:iBCRD@0.2 | 50 | power50 | `~.` | wald | 0.357 | 0.924 | 0.9 | ok |
| SeqOneByOne:iBCRD@0.2 | 200 | power50 | `~.` | wald | 0.35 | 0.926 | 0.938 | ok |
| SeqOneByOne:iBCRD@0.2 | 50 | power80 | `~.` | wald | 0.531 | 0.926 | 0.9 | ok |
| SeqOneByOne:iBCRD@0.2 | 200 | power80 | `~.` | wald | 0.634 | 0.926 | 0.938 | ok |
| SeqOneByOne:iBCRD@0.2 | 50 | power20 | `~1` | gradient | 0.142 | 0.946 | 0.9 | ok |
| SeqOneByOne:iBCRD@0.2 | 200 | power20 | `~1` | gradient | 0.124 | 0.94 | 0.938 | ok |
| SeqOneByOne:iBCRD@0.2 | 50 | power50 | `~1` | gradient | 0.246 | 0.938 | 0.9 | ok |
| SeqOneByOne:iBCRD@0.2 | 200 | power50 | `~1` | gradient | 0.252 | 0.94 | 0.938 | ok |
| SeqOneByOne:iBCRD@0.2 | 50 | power80 | `~1` | gradient | 0.413 | 0.942 | 0.9 | ok |
| SeqOneByOne:iBCRD@0.2 | 200 | power80 | `~1` | gradient | 0.4 | 0.94 | 0.938 | ok |
| SeqOneByOne:iBCRD@0.2 | 50 | power20 | `~1` | lik_ratio | 0.062 | 0.936 | 0.9 | ok |
| SeqOneByOne:iBCRD@0.2 | 200 | power20 | `~1` | lik_ratio | 0.08 | 0.95 | 0.938 | ok |
| SeqOneByOne:iBCRD@0.2 | 50 | power50 | `~1` | lik_ratio | 0.13 | 0.932 | 0.9 | ok |
| SeqOneByOne:iBCRD@0.2 | 200 | power50 | `~1` | lik_ratio | 0.178 | 0.956 | 0.938 | ok |
| SeqOneByOne:iBCRD@0.2 | 50 | power80 | `~1` | lik_ratio | 0.248 | 0.942 | 0.9 | ok |
| SeqOneByOne:iBCRD@0.2 | 200 | power80 | `~1` | lik_ratio | 0.31 | 0.946 | 0.938 | ok |
| SeqOneByOne:iBCRD@0.2 | 50 | power20 | `~1` | rand | 0.102 |  | 0.95 | ok |
| SeqOneByOne:iBCRD@0.2 | 200 | power20 | `~1` | rand | 0.086 |  | 0.95 | ok |
| SeqOneByOne:iBCRD@0.2 | 50 | power50 | `~1` | rand | 0.184 |  | 0.95 | ok |
| SeqOneByOne:iBCRD@0.2 | 200 | power50 | `~1` | rand | 0.198 |  | 0.95 | ok |
| SeqOneByOne:iBCRD@0.2 | 50 | power80 | `~1` | rand | 0.318 |  | 0.95 | ok |
| SeqOneByOne:iBCRD@0.2 | 200 | power80 | `~1` | rand | 0.326 |  | 0.95 | ok |
| SeqOneByOne:iBCRD@0.2 | 50 | power20 | `~1` | score | 0.074 | 0.94 | 0.9 | ok |
| SeqOneByOne:iBCRD@0.2 | 200 | power20 | `~1` | score | 0.072 | 0.948 | 0.938 | ok |
| SeqOneByOne:iBCRD@0.2 | 50 | power50 | `~1` | score | 0.17 | 0.946 | 0.9 | ok |
| SeqOneByOne:iBCRD@0.2 | 200 | power50 | `~1` | score | 0.166 | 0.952 | 0.938 | ok |
| SeqOneByOne:iBCRD@0.2 | 50 | power80 | `~1` | score | 0.278 | 0.956 | 0.9 | ok |
| SeqOneByOne:iBCRD@0.2 | 200 | power80 | `~1` | score | 0.3 | 0.944 | 0.938 | ok |
| SeqOneByOne:iBCRD@0.2 | 50 | power20 | `~1` | wald | 0.11 | 0.92 | 0.9 | ok |
| SeqOneByOne:iBCRD@0.2 | 200 | power20 | `~1` | wald | 0.094 | 0.946 | 0.938 | ok |
| SeqOneByOne:iBCRD@0.2 | 50 | power50 | `~1` | wald | 0.178 | 0.924 | 0.9 | ok |
| SeqOneByOne:iBCRD@0.2 | 200 | power50 | `~1` | wald | 0.196 | 0.952 | 0.938 | ok |
| SeqOneByOne:iBCRD@0.2 | 50 | power80 | `~1` | wald | 0.321 | 0.922 | 0.9 | ok |
| SeqOneByOne:iBCRD@0.2 | 200 | power80 | `~1` | wald | 0.344 | 0.94 | 0.938 | ok |
| SeqOneByOne:KK14 | 50 | power20 | `~.` | gradient | 0.224 | 0.926 | 0.9 | ok |
| SeqOneByOne:KK14 | 200 | power20 | `~.` | gradient | 0.228 | 0.954 | 0.938 | ok |
| SeqOneByOne:KK14 | 50 | power50 | `~.` | gradient | 0.472 | 0.932 | 0.9 | ok |
| SeqOneByOne:KK14 | 200 | power50 | `~.` | gradient | 0.518 | 0.96 | 0.938 | ok |
| SeqOneByOne:KK14 | 50 | power80 | `~.` | gradient | 0.76 | 0.938 | 0.9 | ok |
| SeqOneByOne:KK14 | 200 | power80 | `~.` | gradient | 0.81 | 0.956 | 0.938 | ok |
| SeqOneByOne:KK14 | 50 | power20 | `~.` | lik_ratio | 0.106 | 0.918 | 0.9 | ok |
| SeqOneByOne:KK14 | 200 | power20 | `~.` | lik_ratio | 0.232 | 0.952 | 0.938 | ok |
| SeqOneByOne:KK14 | 50 | power50 | `~.` | lik_ratio | 0.258 | 0.91 | 0.9 | ok |
| SeqOneByOne:KK14 | 200 | power50 | `~.` | lik_ratio | 0.526 | 0.958 | 0.938 | ok |
| SeqOneByOne:KK14 | 50 | power80 | `~.` | lik_ratio | 0.39 | 0.922 | 0.9 | ok |
| SeqOneByOne:KK14 | 200 | power80 | `~.` | lik_ratio | 0.804 | 0.954 | 0.938 | ok |
| SeqOneByOne:KK14 | 50 | power20 | `~.` | rand | 0.172 |  | 0.95 | ok |
| SeqOneByOne:KK14 | 200 | power20 | `~.` | rand | 0.202 |  | 0.95 | ok |
| SeqOneByOne:KK14 | 50 | power50 | `~.` | rand | 0.384 |  | 0.95 | ok |
| SeqOneByOne:KK14 | 200 | power50 | `~.` | rand | 0.51 |  | 0.95 | ok |
| SeqOneByOne:KK14 | 50 | power80 | `~.` | rand | 0.662 |  | 0.95 | ok |
| SeqOneByOne:KK14 | 200 | power80 | `~.` | rand | 0.798 |  | 0.95 | ok |
| SeqOneByOne:KK14 | 50 | power20 | `~.` | score | 0.208 | 0.936 | 0.9 | ok |
| SeqOneByOne:KK14 | 200 | power20 | `~.` | score | 0.24 | 0.946 | 0.938 | ok |
| SeqOneByOne:KK14 | 50 | power50 | `~.` | score | 0.46 | 0.938 | 0.9 | ok |
| SeqOneByOne:KK14 | 200 | power50 | `~.` | score | 0.554 | 0.946 | 0.938 | ok |
| SeqOneByOne:KK14 | 50 | power80 | `~.` | score | 0.718 | 0.93 | 0.9 | ok |
| SeqOneByOne:KK14 | 200 | power80 | `~.` | score | 0.818 | 0.944 | 0.938 | ok |
| SeqOneByOne:KK14 | 50 | power20 | `~.` | wald | 0.182 | 0.928 | 0.9 | ok |
| SeqOneByOne:KK14 | 200 | power20 | `~.` | wald | 0.234 | 0.954 | 0.938 | ok |
| SeqOneByOne:KK14 | 50 | power50 | `~.` | wald | 0.43 | 0.942 | 0.9 | ok |
| SeqOneByOne:KK14 | 200 | power50 | `~.` | wald | 0.522 | 0.956 | 0.938 | ok |
| SeqOneByOne:KK14 | 50 | power80 | `~.` | wald | 0.686 | 0.932 | 0.9 | ok |
| SeqOneByOne:KK14 | 200 | power80 | `~.` | wald | 0.804 | 0.958 | 0.938 | ok |
| SeqOneByOne:KK14 | 50 | power20 | `~1` | gradient | 0.108 | 0.96 | 0.9 | ok |
| SeqOneByOne:KK14 | 200 | power20 | `~1` | gradient | 0.148 | 0.966 | 0.938 | ok |
| SeqOneByOne:KK14 | 50 | power50 | `~1` | gradient | 0.302 | 0.966 | 0.9 | ok |
| SeqOneByOne:KK14 | 200 | power50 | `~1` | gradient | 0.33 | 0.972 | 0.938 | ok |
| SeqOneByOne:KK14 | 50 | power80 | `~1` | gradient | 0.542 | 0.956 | 0.9 | ok |
| SeqOneByOne:KK14 | 200 | power80 | `~1` | gradient | 0.588 | 0.966 | 0.938 | ok |
| SeqOneByOne:KK14 | 50 | power20 | `~1` | lik_ratio | 0.062 | 0.958 | 0.9 | ok |
| SeqOneByOne:KK14 | 200 | power20 | `~1` | lik_ratio | 0.112 | 0.976 | 0.938 | ok |
| SeqOneByOne:KK14 | 50 | power50 | `~1` | lik_ratio | 0.196 | 0.958 | 0.9 | ok |
| SeqOneByOne:KK14 | 200 | power50 | `~1` | lik_ratio | 0.284 | 0.982 | 0.938 | ok |
| SeqOneByOne:KK14 | 50 | power80 | `~1` | lik_ratio | 0.382 | 0.954 | 0.9 | ok |
| SeqOneByOne:KK14 | 200 | power80 | `~1` | lik_ratio | 0.532 | 0.978 | 0.938 | ok |
| SeqOneByOne:KK14 | 50 | power20 | `~1` | rand | 0.12 |  | 0.95 | ok |
| SeqOneByOne:KK14 | 200 | power20 | `~1` | rand | 0.154 |  | 0.95 | ok |
| SeqOneByOne:KK14 | 50 | power50 | `~1` | rand | 0.284 |  | 0.95 | ok |
| SeqOneByOne:KK14 | 200 | power50 | `~1` | rand | 0.33 |  | 0.95 | ok |
| SeqOneByOne:KK14 | 50 | power80 | `~1` | rand | 0.514 |  | 0.95 | ok |
| SeqOneByOne:KK14 | 200 | power80 | `~1` | rand | 0.588 |  | 0.95 | ok |
| SeqOneByOne:KK14 | 50 | power20 | `~1` | score | 0.12 | 0.946 | 0.9 | ok |
| SeqOneByOne:KK14 | 200 | power20 | `~1` | score | 0.124 | 0.976 | 0.938 | ok |
| SeqOneByOne:KK14 | 50 | power50 | `~1` | score | 0.316 | 0.958 | 0.9 | ok |
| SeqOneByOne:KK14 | 200 | power50 | `~1` | score | 0.294 | 0.974 | 0.938 | ok |
| SeqOneByOne:KK14 | 50 | power80 | `~1` | score | 0.548 | 0.956 | 0.9 | ok |
| SeqOneByOne:KK14 | 200 | power80 | `~1` | score | 0.554 | 0.974 | 0.938 | ok |
| SeqOneByOne:KK14 | 50 | power20 | `~1` | wald | 0.128 | 0.95 | 0.9 | ok |
| SeqOneByOne:KK14 | 200 | power20 | `~1` | wald | 0.164 | 0.956 | 0.938 | ok |
| SeqOneByOne:KK14 | 50 | power50 | `~1` | wald | 0.316 | 0.96 | 0.9 | ok |
| SeqOneByOne:KK14 | 200 | power50 | `~1` | wald | 0.346 | 0.96 | 0.938 | ok |
| SeqOneByOne:KK14 | 50 | power80 | `~1` | wald | 0.534 | 0.958 | 0.9 | ok |
| SeqOneByOne:KK14 | 200 | power80 | `~1` | wald | 0.59 | 0.958 | 0.938 | ok |
| SeqOneByOne:KK21 | 50 | power20 | `~.` | gradient | 0.218 | 0.936 | 0.9 | ok |
| SeqOneByOne:KK21 | 200 | power20 | `~.` | gradient | 0.198 | 0.95 | 0.938 | ok |
| SeqOneByOne:KK21 | 50 | power50 | `~.` | gradient | 0.5 | 0.914 | 0.9 | ok |
| SeqOneByOne:KK21 | 200 | power50 | `~.` | gradient | 0.516 | 0.944 | 0.938 | ok |
| SeqOneByOne:KK21 | 50 | power80 | `~.` | gradient | 0.764 | 0.922 | 0.9 | ok |
| SeqOneByOne:KK21 | 200 | power80 | `~.` | gradient | 0.816 | 0.962 | 0.938 | ok |
| SeqOneByOne:KK21 | 50 | power20 | `~.` | lik_ratio | 0.118 | 0.926 | 0.9 | ok |
| SeqOneByOne:KK21 | 200 | power20 | `~.` | lik_ratio | 0.212 | 0.946 | 0.938 | ok |
| SeqOneByOne:KK21 | 50 | power50 | `~.` | lik_ratio | 0.252 | 0.91 | 0.9 | ok |
| SeqOneByOne:KK21 | 200 | power50 | `~.` | lik_ratio | 0.522 | 0.938 | 0.938 | ok |
| SeqOneByOne:KK21 | 50 | power80 | `~.` | lik_ratio | 0.372 | 0.914 | 0.9 | ok |
| SeqOneByOne:KK21 | 200 | power80 | `~.` | lik_ratio | 0.812 | 0.96 | 0.938 | ok |
| SeqOneByOne:KK21 | 50 | power20 | `~.` | rand | 0.166 |  | 0.95 | ok |
| SeqOneByOne:KK21 | 200 | power20 | `~.` | rand | 0.19 |  | 0.95 | ok |
| SeqOneByOne:KK21 | 50 | power50 | `~.` | rand | 0.378 |  | 0.95 | ok |
| SeqOneByOne:KK21 | 200 | power50 | `~.` | rand | 0.488 |  | 0.95 | ok |
| SeqOneByOne:KK21 | 50 | power80 | `~.` | rand | 0.636 |  | 0.95 | ok |
| SeqOneByOne:KK21 | 200 | power80 | `~.` | rand | 0.78 |  | 0.95 | ok |
| SeqOneByOne:KK21 | 50 | power20 | `~.` | score | 0.208 | 0.946 | 0.9 | ok |
| SeqOneByOne:KK21 | 200 | power20 | `~.` | score | 0.222 | 0.942 | 0.938 | ok |
| SeqOneByOne:KK21 | 50 | power50 | `~.` | score | 0.458 | 0.918 | 0.9 | ok |
| SeqOneByOne:KK21 | 200 | power50 | `~.` | score | 0.54 | 0.936 | 0.938 | ok |
| SeqOneByOne:KK21 | 50 | power80 | `~.` | score | 0.698 | 0.928 | 0.9 | ok |
| SeqOneByOne:KK21 | 200 | power80 | `~.` | score | 0.834 | 0.952 | 0.938 | ok |
| SeqOneByOne:KK21 | 50 | power20 | `~.` | wald | 0.178 | 0.94 | 0.9 | ok |
| SeqOneByOne:KK21 | 200 | power20 | `~.` | wald | 0.224 | 0.95 | 0.938 | ok |
| SeqOneByOne:KK21 | 50 | power50 | `~.` | wald | 0.43 | 0.938 | 0.9 | ok |
| SeqOneByOne:KK21 | 200 | power50 | `~.` | wald | 0.518 | 0.936 | 0.938 | ok |
| SeqOneByOne:KK21 | 50 | power80 | `~.` | wald | 0.69 | 0.94 | 0.9 | ok |
| SeqOneByOne:KK21 | 200 | power80 | `~.` | wald | 0.816 | 0.954 | 0.938 | ok |
| SeqOneByOne:KK21 | 50 | power20 | `~1` | gradient | 0.128 | 0.948 | 0.9 | ok |
| SeqOneByOne:KK21 | 200 | power20 | `~1` | gradient | 0.134 | 0.976 | 0.938 | ok |
| SeqOneByOne:KK21 | 50 | power50 | `~1` | gradient | 0.304 | 0.954 | 0.9 | ok |
| SeqOneByOne:KK21 | 200 | power50 | `~1` | gradient | 0.29 | 0.966 | 0.938 | ok |
| SeqOneByOne:KK21 | 50 | power80 | `~1` | gradient | 0.522 | 0.944 | 0.9 | ok |
| SeqOneByOne:KK21 | 200 | power80 | `~1` | gradient | 0.546 | 0.964 | 0.938 | ok |
| SeqOneByOne:KK21 | 50 | power20 | `~1` | lik_ratio | 0.1 | 0.95 | 0.9 | ok |
| SeqOneByOne:KK21 | 200 | power20 | `~1` | lik_ratio | 0.106 | 0.986 | 0.938 | ok |
| SeqOneByOne:KK21 | 50 | power50 | `~1` | lik_ratio | 0.196 | 0.94 | 0.9 | ok |
| SeqOneByOne:KK21 | 200 | power50 | `~1` | lik_ratio | 0.24 | 0.972 | 0.938 | ok |
| SeqOneByOne:KK21 | 50 | power80 | `~1` | lik_ratio | 0.338 | 0.93 | 0.9 | ok |
| SeqOneByOne:KK21 | 200 | power80 | `~1` | lik_ratio | 0.484 | 0.974 | 0.938 | ok |
| SeqOneByOne:KK21 | 50 | power20 | `~1` | rand | 0.15 |  | 0.95 | ok |
| SeqOneByOne:KK21 | 200 | power20 | `~1` | rand | 0.148 |  | 0.95 | ok |
| SeqOneByOne:KK21 | 50 | power50 | `~1` | rand | 0.286 |  | 0.95 | ok |
| SeqOneByOne:KK21 | 200 | power50 | `~1` | rand | 0.3 |  | 0.95 | ok |
| SeqOneByOne:KK21 | 50 | power80 | `~1` | rand | 0.498 |  | 0.95 | ok |
| SeqOneByOne:KK21 | 200 | power80 | `~1` | rand | 0.564 |  | 0.95 | ok |
| SeqOneByOne:KK21 | 50 | power20 | `~1` | score | 0.15 | 0.946 | 0.9 | ok |
| SeqOneByOne:KK21 | 200 | power20 | `~1` | score | 0.116 | 0.982 | 0.938 | ok |
| SeqOneByOne:KK21 | 50 | power50 | `~1` | score | 0.304 | 0.944 | 0.9 | ok |
| SeqOneByOne:KK21 | 200 | power50 | `~1` | score | 0.258 | 0.966 | 0.938 | ok |
| SeqOneByOne:KK21 | 50 | power80 | `~1` | score | 0.532 | 0.946 | 0.9 | ok |
| SeqOneByOne:KK21 | 200 | power80 | `~1` | score | 0.504 | 0.97 | 0.938 | ok |
| SeqOneByOne:KK21 | 50 | power20 | `~1` | wald | 0.154 | 0.946 | 0.9 | ok |
| SeqOneByOne:KK21 | 200 | power20 | `~1` | wald | 0.154 | 0.966 | 0.938 | ok |
| SeqOneByOne:KK21 | 50 | power50 | `~1` | wald | 0.28 | 0.946 | 0.9 | ok |
| SeqOneByOne:KK21 | 200 | power50 | `~1` | wald | 0.318 | 0.948 | 0.938 | ok |
| SeqOneByOne:KK21 | 50 | power80 | `~1` | wald | 0.508 | 0.932 | 0.9 | ok |
| SeqOneByOne:KK21 | 200 | power80 | `~1` | wald | 0.582 | 0.946 | 0.938 | ok |
| SeqOneByOne:KK21stepwise | 50 | power20 | `~.` | gradient | 0.228 | 0.928 | 0.9 | ok |
| SeqOneByOne:KK21stepwise | 200 | power20 | `~.` | gradient | 0.21 | 0.944 | 0.938 | ok |
| SeqOneByOne:KK21stepwise | 50 | power50 | `~.` | gradient | 0.502 | 0.936 | 0.9 | ok |
| SeqOneByOne:KK21stepwise | 200 | power50 | `~.` | gradient | 0.518 | 0.962 | 0.938 | ok |
| SeqOneByOne:KK21stepwise | 50 | power80 | `~.` | gradient | 0.746 | 0.928 | 0.9 | ok |
| SeqOneByOne:KK21stepwise | 200 | power80 | `~.` | gradient | 0.794 | 0.944 | 0.938 | ok |
| SeqOneByOne:KK21stepwise | 50 | power20 | `~.` | lik_ratio | 0.122 | 0.918 | 0.9 | ok |
| SeqOneByOne:KK21stepwise | 200 | power20 | `~.` | lik_ratio | 0.208 | 0.936 | 0.938 | ok |
| SeqOneByOne:KK21stepwise | 50 | power50 | `~.` | lik_ratio | 0.244 | 0.924 | 0.9 | ok |
| SeqOneByOne:KK21stepwise | 200 | power50 | `~.` | lik_ratio | 0.516 | 0.964 | 0.938 | ok |
| SeqOneByOne:KK21stepwise | 50 | power80 | `~.` | lik_ratio | 0.394 | 0.912 | 0.9 | ok |
| SeqOneByOne:KK21stepwise | 200 | power80 | `~.` | lik_ratio | 0.796 | 0.942 | 0.938 | ok |
| SeqOneByOne:KK21stepwise | 50 | power20 | `~.` | rand | 0.182 |  | 0.95 | ok |
| SeqOneByOne:KK21stepwise | 200 | power20 | `~.` | rand | 0.198 |  | 0.95 | ok |
| SeqOneByOne:KK21stepwise | 50 | power50 | `~.` | rand | 0.404 |  | 0.95 | ok |
| SeqOneByOne:KK21stepwise | 200 | power50 | `~.` | rand | 0.476 |  | 0.95 | ok |
| SeqOneByOne:KK21stepwise | 50 | power80 | `~.` | rand | 0.644 |  | 0.95 | ok |
| SeqOneByOne:KK21stepwise | 200 | power80 | `~.` | rand | 0.794 |  | 0.95 | ok |
| SeqOneByOne:KK21stepwise | 50 | power20 | `~.` | score | 0.22 | 0.936 | 0.9 | ok |
| SeqOneByOne:KK21stepwise | 200 | power20 | `~.` | score | 0.228 | 0.932 | 0.938 | ok |
| SeqOneByOne:KK21stepwise | 50 | power50 | `~.` | score | 0.468 | 0.94 | 0.9 | ok |
| SeqOneByOne:KK21stepwise | 200 | power50 | `~.` | score | 0.534 | 0.946 | 0.938 | ok |
| SeqOneByOne:KK21stepwise | 50 | power80 | `~.` | score | 0.718 | 0.932 | 0.9 | ok |
| SeqOneByOne:KK21stepwise | 200 | power80 | `~.` | score | 0.808 | 0.932 | 0.938 | ok |
| SeqOneByOne:KK21stepwise | 50 | power20 | `~.` | wald | 0.212 | 0.936 | 0.9 | ok |
| SeqOneByOne:KK21stepwise | 200 | power20 | `~.` | wald | 0.212 | 0.942 | 0.938 | ok |
| SeqOneByOne:KK21stepwise | 50 | power50 | `~.` | wald | 0.444 | 0.944 | 0.9 | ok |
| SeqOneByOne:KK21stepwise | 200 | power50 | `~.` | wald | 0.51 | 0.954 | 0.938 | ok |
| SeqOneByOne:KK21stepwise | 50 | power80 | `~.` | wald | 0.684 | 0.936 | 0.9 | ok |
| SeqOneByOne:KK21stepwise | 200 | power80 | `~.` | wald | 0.808 | 0.94 | 0.938 | ok |
| SeqOneByOne:KK21stepwise | 50 | power20 | `~1` | gradient | 0.128 | 0.96 | 0.9 | ok |
| SeqOneByOne:KK21stepwise | 200 | power20 | `~1` | gradient | 0.124 | 0.966 | 0.938 | ok |
| SeqOneByOne:KK21stepwise | 50 | power50 | `~1` | gradient | 0.298 | 0.958 | 0.9 | ok |
| SeqOneByOne:KK21stepwise | 200 | power50 | `~1` | gradient | 0.34 | 0.958 | 0.938 | ok |
| SeqOneByOne:KK21stepwise | 50 | power80 | `~1` | gradient | 0.524 | 0.958 | 0.9 | ok |
| SeqOneByOne:KK21stepwise | 200 | power80 | `~1` | gradient | 0.574 | 0.946 | 0.938 | ok |
| SeqOneByOne:KK21stepwise | 50 | power20 | `~1` | lik_ratio | 0.076 | 0.962 | 0.9 | ok |
| SeqOneByOne:KK21stepwise | 200 | power20 | `~1` | lik_ratio | 0.09 | 0.972 | 0.938 | ok |
| SeqOneByOne:KK21stepwise | 50 | power50 | `~1` | lik_ratio | 0.21 | 0.946 | 0.9 | ok |
| SeqOneByOne:KK21stepwise | 200 | power50 | `~1` | lik_ratio | 0.29 | 0.972 | 0.938 | ok |
| SeqOneByOne:KK21stepwise | 50 | power80 | `~1` | lik_ratio | 0.356 | 0.942 | 0.9 | ok |
| SeqOneByOne:KK21stepwise | 200 | power80 | `~1` | lik_ratio | 0.514 | 0.964 | 0.938 | ok |
| SeqOneByOne:KK21stepwise | 50 | power20 | `~1` | rand | 0.126 |  | 0.95 | ok |
| SeqOneByOne:KK21stepwise | 200 | power20 | `~1` | rand | 0.12 |  | 0.95 | ok |
| SeqOneByOne:KK21stepwise | 50 | power50 | `~1` | rand | 0.294 |  | 0.95 | ok |
| SeqOneByOne:KK21stepwise | 200 | power50 | `~1` | rand | 0.348 |  | 0.95 | ok |
| SeqOneByOne:KK21stepwise | 50 | power80 | `~1` | rand | 0.516 |  | 0.95 | ok |
| SeqOneByOne:KK21stepwise | 200 | power80 | `~1` | rand | 0.576 |  | 0.95 | ok |
| SeqOneByOne:KK21stepwise | 50 | power20 | `~1` | score | 0.142 | 0.946 | 0.9 | ok |
| SeqOneByOne:KK21stepwise | 200 | power20 | `~1` | score | 0.102 | 0.97 | 0.938 | ok |
| SeqOneByOne:KK21stepwise | 50 | power50 | `~1` | score | 0.304 | 0.948 | 0.9 | ok |
| SeqOneByOne:KK21stepwise | 200 | power50 | `~1` | score | 0.322 | 0.966 | 0.938 | ok |
| SeqOneByOne:KK21stepwise | 50 | power80 | `~1` | score | 0.536 | 0.948 | 0.9 | ok |
| SeqOneByOne:KK21stepwise | 200 | power80 | `~1` | score | 0.532 | 0.958 | 0.938 | ok |
| SeqOneByOne:KK21stepwise | 50 | power20 | `~1` | wald | 0.144 | 0.952 | 0.9 | ok |
| SeqOneByOne:KK21stepwise | 200 | power20 | `~1` | wald | 0.144 | 0.96 | 0.938 | ok |
| SeqOneByOne:KK21stepwise | 50 | power50 | `~1` | wald | 0.312 | 0.946 | 0.9 | ok |
| SeqOneByOne:KK21stepwise | 200 | power50 | `~1` | wald | 0.368 | 0.938 | 0.938 | ok |
| SeqOneByOne:KK21stepwise | 50 | power80 | `~1` | wald | 0.522 | 0.938 | 0.9 | ok |
| SeqOneByOne:KK21stepwise | 200 | power80 | `~1` | wald | 0.588 | 0.946 | 0.938 | ok |
| SeqOneByOne:PocockSimon | 50 | power20 | `~.` | gradient | 0.228 | 0.906 | 0.9 | ok |
| SeqOneByOne:PocockSimon | 200 | power20 | `~.` | gradient | 0.176 | 0.948 | 0.938 | ok |
| SeqOneByOne:PocockSimon | 50 | power50 | `~.` | gradient | 0.498 | 0.898 | 0.9 | ok |
| SeqOneByOne:PocockSimon | 200 | power50 | `~.` | gradient | 0.502 | 0.946 | 0.938 | ok |
| SeqOneByOne:PocockSimon | 50 | power80 | `~.` | gradient | 0.702 | 0.916 | 0.9 | ok |
| SeqOneByOne:PocockSimon | 200 | power80 | `~.` | gradient | 0.824 | 0.952 | 0.938 | ok |
| SeqOneByOne:PocockSimon | 50 | power20 | `~.` | lik_ratio | 0.128 | 0.906 | 0.9 | ok |
| SeqOneByOne:PocockSimon | 200 | power20 | `~.` | lik_ratio | 0.178 | 0.952 | 0.938 | ok |
| SeqOneByOne:PocockSimon | 50 | power50 | `~.` | lik_ratio | 0.232 | 0.896 | 0.9 | ok |
| SeqOneByOne:PocockSimon | 200 | power50 | `~.` | lik_ratio | 0.508 | 0.948 | 0.938 | ok |
| SeqOneByOne:PocockSimon | 50 | power80 | `~.` | lik_ratio | 0.334 | 0.9 | 0.9 | ok |
| SeqOneByOne:PocockSimon | 200 | power80 | `~.` | lik_ratio | 0.814 | 0.952 | 0.938 | ok |
| SeqOneByOne:PocockSimon | 50 | power20 | `~.` | rand | 0.172 |  | 0.95 | ok |
| SeqOneByOne:PocockSimon | 200 | power20 | `~.` | rand | 0.158 |  | 0.95 | ok |
| SeqOneByOne:PocockSimon | 50 | power50 | `~.` | rand | 0.41 |  | 0.95 | ok |
| SeqOneByOne:PocockSimon | 200 | power50 | `~.` | rand | 0.468 |  | 0.95 | ok |
| SeqOneByOne:PocockSimon | 50 | power80 | `~.` | rand | 0.632 |  | 0.95 | ok |
| SeqOneByOne:PocockSimon | 200 | power80 | `~.` | rand | 0.794 |  | 0.95 | ok |
| SeqOneByOne:PocockSimon | 50 | power20 | `~.` | score | 0.21 | 0.914 | 0.9 | ok |
| SeqOneByOne:PocockSimon | 200 | power20 | `~.` | score | 0.194 | 0.944 | 0.938 | ok |
| SeqOneByOne:PocockSimon | 50 | power50 | `~.` | score | 0.466 | 0.906 | 0.9 | ok |
| SeqOneByOne:PocockSimon | 200 | power50 | `~.` | score | 0.53 | 0.942 | 0.938 | ok |
| SeqOneByOne:PocockSimon | 50 | power80 | `~.` | score | 0.686 | 0.926 | 0.9 | ok |
| SeqOneByOne:PocockSimon | 200 | power80 | `~.` | score | 0.826 | 0.944 | 0.938 | ok |
| SeqOneByOne:PocockSimon | 50 | power20 | `~.` | wald | 0.224 | 0.896 | 0.9 | ok |
| SeqOneByOne:PocockSimon | 200 | power20 | `~.` | wald | 0.182 | 0.95 | 0.938 | ok |
| SeqOneByOne:PocockSimon | 50 | power50 | `~.` | wald | 0.476 | 0.892 | 0.9 | ok |
| SeqOneByOne:PocockSimon | 200 | power50 | `~.` | wald | 0.518 | 0.948 | 0.938 | ok |
| SeqOneByOne:PocockSimon | 50 | power80 | `~.` | wald | 0.672 | 0.922 | 0.9 | ok |
| SeqOneByOne:PocockSimon | 200 | power80 | `~.` | wald | 0.83 | 0.95 | 0.938 | ok |
| SeqOneByOne:PocockSimon | 50 | power20 | `~1` | gradient | 0.148 | 0.938 | 0.9 | ok |
| SeqOneByOne:PocockSimon | 200 | power20 | `~1` | gradient | 0.126 | 0.946 | 0.938 | ok |
| SeqOneByOne:PocockSimon | 50 | power50 | `~1` | gradient | 0.3 | 0.944 | 0.9 | ok |
| SeqOneByOne:PocockSimon | 200 | power50 | `~1` | gradient | 0.296 | 0.96 | 0.938 | ok |
| SeqOneByOne:PocockSimon | 50 | power80 | `~1` | gradient | 0.492 | 0.948 | 0.9 | ok |
| SeqOneByOne:PocockSimon | 200 | power80 | `~1` | gradient | 0.55 | 0.958 | 0.938 | ok |
| SeqOneByOne:PocockSimon | 50 | power20 | `~1` | lik_ratio | 0.094 | 0.94 | 0.9 | ok |
| SeqOneByOne:PocockSimon | 200 | power20 | `~1` | lik_ratio | 0.1 | 0.96 | 0.938 | ok |
| SeqOneByOne:PocockSimon | 50 | power50 | `~1` | lik_ratio | 0.208 | 0.934 | 0.9 | ok |
| SeqOneByOne:PocockSimon | 200 | power50 | `~1` | lik_ratio | 0.244 | 0.972 | 0.938 | ok |
| SeqOneByOne:PocockSimon | 50 | power80 | `~1` | lik_ratio | 0.336 | 0.936 | 0.9 | ok |
| SeqOneByOne:PocockSimon | 200 | power80 | `~1` | lik_ratio | 0.498 | 0.964 | 0.938 | ok |
| SeqOneByOne:PocockSimon | 50 | power20 | `~1` | rand | 0.114 |  | 0.95 | ok |
| SeqOneByOne:PocockSimon | 200 | power20 | `~1` | rand | 0.094 |  | 0.95 | ok |
| SeqOneByOne:PocockSimon | 50 | power50 | `~1` | rand | 0.262 |  | 0.95 | ok |
| SeqOneByOne:PocockSimon | 200 | power50 | `~1` | rand | 0.244 |  | 0.95 | ok |
| SeqOneByOne:PocockSimon | 50 | power80 | `~1` | rand | 0.438 |  | 0.95 | ok |
| SeqOneByOne:PocockSimon | 200 | power80 | `~1` | rand | 0.488 |  | 0.95 | ok |
| SeqOneByOne:PocockSimon | 50 | power20 | `~1` | score | 0.164 | 0.922 | 0.9 | ok |
| SeqOneByOne:PocockSimon | 200 | power20 | `~1` | score | 0.108 | 0.954 | 0.938 | ok |
| SeqOneByOne:PocockSimon | 50 | power50 | `~1` | score | 0.324 | 0.926 | 0.9 | ok |
| SeqOneByOne:PocockSimon | 200 | power50 | `~1` | score | 0.268 | 0.96 | 0.938 | ok |
| SeqOneByOne:PocockSimon | 50 | power80 | `~1` | score | 0.504 | 0.938 | 0.9 | ok |
| SeqOneByOne:PocockSimon | 200 | power80 | `~1` | score | 0.514 | 0.958 | 0.938 | ok |
| SeqOneByOne:PocockSimon | 50 | power20 | `~1` | wald | 0.132 | 0.952 | 0.9 | ok |
| SeqOneByOne:PocockSimon | 200 | power20 | `~1` | wald | 0.098 | 0.958 | 0.938 | ok |
| SeqOneByOne:PocockSimon | 50 | power50 | `~1` | wald | 0.298 | 0.946 | 0.9 | ok |
| SeqOneByOne:PocockSimon | 200 | power50 | `~1` | wald | 0.252 | 0.968 | 0.938 | ok |
| SeqOneByOne:PocockSimon | 50 | power80 | `~1` | wald | 0.472 | 0.952 | 0.9 | ok |
| SeqOneByOne:PocockSimon | 200 | power80 | `~1` | wald | 0.504 | 0.966 | 0.938 | ok |
| SeqOneByOne:RandomBlockSize | 50 | power20 | `~.` | gradient | 0.218 | 0.916 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize | 200 | power20 | `~.` | gradient | 0.206 | 0.95 | 0.938 | ok |
| SeqOneByOne:RandomBlockSize | 50 | power50 | `~.` | gradient | 0.512 | 0.912 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize | 200 | power50 | `~.` | gradient | 0.506 | 0.95 | 0.938 | ok |
| SeqOneByOne:RandomBlockSize | 50 | power80 | `~.` | gradient | 0.758 | 0.904 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize | 200 | power80 | `~.` | gradient | 0.796 | 0.94 | 0.938 | ok |
| SeqOneByOne:RandomBlockSize | 50 | power20 | `~.` | lik_ratio | 0.126 | 0.912 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize | 200 | power20 | `~.` | lik_ratio | 0.21 | 0.946 | 0.938 | ok |
| SeqOneByOne:RandomBlockSize | 50 | power50 | `~.` | lik_ratio | 0.234 | 0.91 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize | 200 | power50 | `~.` | lik_ratio | 0.506 | 0.94 | 0.938 | ok |
| SeqOneByOne:RandomBlockSize | 50 | power80 | `~.` | lik_ratio | 0.342 | 0.886 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize | 200 | power80 | `~.` | lik_ratio | 0.788 | 0.942 | 0.938 | ok |
| SeqOneByOne:RandomBlockSize | 50 | power20 | `~.` | rand | 0.172 |  | 0.95 | ok |
| SeqOneByOne:RandomBlockSize | 200 | power20 | `~.` | rand | 0.196 |  | 0.95 | ok |
| SeqOneByOne:RandomBlockSize | 50 | power50 | `~.` | rand | 0.428 |  | 0.95 | ok |
| SeqOneByOne:RandomBlockSize | 200 | power50 | `~.` | rand | 0.472 |  | 0.95 | ok |
| SeqOneByOne:RandomBlockSize | 50 | power80 | `~.` | rand | 0.684 |  | 0.95 | ok |
| SeqOneByOne:RandomBlockSize | 200 | power80 | `~.` | rand | 0.772 |  | 0.95 | ok |
| SeqOneByOne:RandomBlockSize | 50 | power20 | `~.` | score | 0.202 | 0.922 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize | 200 | power20 | `~.` | score | 0.222 | 0.936 | 0.938 | ok |
| SeqOneByOne:RandomBlockSize | 50 | power50 | `~.` | score | 0.462 | 0.926 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize | 200 | power50 | `~.` | score | 0.524 | 0.936 | 0.938 | ok |
| SeqOneByOne:RandomBlockSize | 50 | power80 | `~.` | score | 0.72 | 0.912 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize | 200 | power80 | `~.` | score | 0.808 | 0.928 | 0.938 | ok |
| SeqOneByOne:RandomBlockSize | 50 | power20 | `~.` | wald | 0.216 | 0.9 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize | 200 | power20 | `~.` | wald | 0.216 | 0.942 | 0.938 | ok |
| SeqOneByOne:RandomBlockSize | 50 | power50 | `~.` | wald | 0.504 | 0.914 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize | 200 | power50 | `~.` | wald | 0.512 | 0.936 | 0.938 | ok |
| SeqOneByOne:RandomBlockSize | 50 | power80 | `~.` | wald | 0.764 | 0.898 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize | 200 | power80 | `~.` | wald | 0.808 | 0.934 | 0.938 | ok |
| SeqOneByOne:RandomBlockSize | 50 | power20 | `~1` | gradient | 0.15 | 0.928 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize | 200 | power20 | `~1` | gradient | 0.144 | 0.934 | 0.938 | ok |
| SeqOneByOne:RandomBlockSize | 50 | power50 | `~1` | gradient | 0.326 | 0.912 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize | 200 | power50 | `~1` | gradient | 0.31 | 0.932 | 0.938 | ok |
| SeqOneByOne:RandomBlockSize | 50 | power80 | `~1` | gradient | 0.532 | 0.906 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize | 200 | power80 | `~1` | gradient | 0.518 | 0.926 | 0.938 | ok |
| SeqOneByOne:RandomBlockSize | 50 | power20 | `~1` | lik_ratio | 0.126 | 0.922 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize | 200 | power20 | `~1` | lik_ratio | 0.124 | 0.95 | 0.938 | ok |
| SeqOneByOne:RandomBlockSize | 50 | power50 | `~1` | lik_ratio | 0.224 | 0.906 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize | 200 | power50 | `~1` | lik_ratio | 0.258 | 0.948 | 0.938 | ok |
| SeqOneByOne:RandomBlockSize | 50 | power80 | `~1` | lik_ratio | 0.368 | 0.892 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize | 200 | power80 | `~1` | lik_ratio | 0.478 | 0.938 | 0.938 | ok |
| SeqOneByOne:RandomBlockSize | 50 | power20 | `~1` | rand | 0.128 |  | 0.95 | ok |
| SeqOneByOne:RandomBlockSize | 200 | power20 | `~1` | rand | 0.118 |  | 0.95 | ok |
| SeqOneByOne:RandomBlockSize | 50 | power50 | `~1` | rand | 0.296 |  | 0.95 | ok |
| SeqOneByOne:RandomBlockSize | 200 | power50 | `~1` | rand | 0.262 |  | 0.95 | ok |
| SeqOneByOne:RandomBlockSize | 50 | power80 | `~1` | rand | 0.482 |  | 0.95 | ok |
| SeqOneByOne:RandomBlockSize | 200 | power80 | `~1` | rand | 0.476 |  | 0.95 | ok |
| SeqOneByOne:RandomBlockSize | 50 | power20 | `~1` | score | 0.174 | 0.908 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize | 200 | power20 | `~1` | score | 0.13 | 0.938 | 0.938 | ok |
| SeqOneByOne:RandomBlockSize | 50 | power50 | `~1` | score | 0.342 | 0.916 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize | 200 | power50 | `~1` | score | 0.282 | 0.944 | 0.938 | ok |
| SeqOneByOne:RandomBlockSize | 50 | power80 | `~1` | score | 0.534 | 0.888 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize | 200 | power80 | `~1` | score | 0.49 | 0.928 | 0.938 | ok |
| SeqOneByOne:RandomBlockSize | 50 | power20 | `~1` | wald | 0.146 | 0.934 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize | 200 | power20 | `~1` | wald | 0.118 | 0.95 | 0.938 | ok |
| SeqOneByOne:RandomBlockSize | 50 | power50 | `~1` | wald | 0.296 | 0.924 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize | 200 | power50 | `~1` | wald | 0.258 | 0.946 | 0.938 | ok |
| SeqOneByOne:RandomBlockSize | 50 | power80 | `~1` | wald | 0.504 | 0.908 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize | 200 | power80 | `~1` | wald | 0.484 | 0.938 | 0.938 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | power20 | `~.` | gradient | 0.184 | 0.916 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | power20 | `~.` | gradient | 0.166 | 0.944 | 0.938 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | power50 | `~.` | gradient | 0.388 | 0.93 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | power50 | `~.` | gradient | 0.412 | 0.94 | 0.938 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | power80 | `~.` | gradient | 0.606 | 0.938 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | power80 | `~.` | gradient | 0.664 | 0.938 | 0.938 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | power20 | `~.` | lik_ratio | 0.098 | 0.896 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | power20 | `~.` | lik_ratio | 0.138 | 0.948 | 0.938 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | power50 | `~.` | lik_ratio | 0.216 | 0.91 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | power50 | `~.` | lik_ratio | 0.368 | 0.944 | 0.938 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | power80 | `~.` | lik_ratio | 0.394 | 0.912 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | power80 | `~.` | lik_ratio | 0.628 | 0.942 | 0.938 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | power20 | `~.` | rand | 0.126 |  | 0.95 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | power20 | `~.` | rand | 0.146 |  | 0.95 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | power50 | `~.` | rand | 0.298 |  | 0.95 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | power50 | `~.` | rand | 0.364 |  | 0.95 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | power80 | `~.` | rand | 0.476 |  | 0.95 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | power80 | `~.` | rand | 0.612 |  | 0.95 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | power20 | `~.` | score | 0.14 | 0.932 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | power20 | `~.` | score | 0.132 | 0.938 | 0.938 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | power50 | `~.` | score | 0.292 | 0.934 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | power50 | `~.` | score | 0.36 | 0.938 | 0.938 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | power80 | `~.` | score | 0.518 | 0.934 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | power80 | `~.` | score | 0.614 | 0.936 | 0.938 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | power20 | `~.` | wald | 0.166 | 0.896 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | power20 | `~.` | wald | 0.152 | 0.932 | 0.938 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | power50 | `~.` | wald | 0.326 | 0.912 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | power50 | `~.` | wald | 0.384 | 0.936 | 0.938 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | power80 | `~.` | wald | 0.508 | 0.904 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | power80 | `~.` | wald | 0.64 | 0.926 | 0.938 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | power20 | `~1` | gradient | 0.13 | 0.938 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | power20 | `~1` | gradient | 0.168 | 0.94 | 0.938 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | power50 | `~1` | gradient | 0.26 | 0.944 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | power50 | `~1` | gradient | 0.282 | 0.932 | 0.938 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | power80 | `~1` | gradient | 0.434 | 0.932 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | power80 | `~1` | gradient | 0.426 | 0.934 | 0.938 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | power20 | `~1` | lik_ratio | 0.052 | 0.92 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | power20 | `~1` | lik_ratio | 0.098 | 0.962 | 0.938 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | power50 | `~1` | lik_ratio | 0.124 | 0.942 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | power50 | `~1` | lik_ratio | 0.186 | 0.952 | 0.938 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | power80 | `~1` | lik_ratio | 0.254 | 0.938 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | power80 | `~1` | lik_ratio | 0.324 | 0.952 | 0.938 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | power20 | `~1` | rand | 0.096 |  | 0.95 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | power20 | `~1` | rand | 0.12 |  | 0.95 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | power50 | `~1` | rand | 0.198 |  | 0.95 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | power50 | `~1` | rand | 0.22 |  | 0.95 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | power80 | `~1` | rand | 0.358 |  | 0.95 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | power80 | `~1` | rand | 0.37 |  | 0.95 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | power20 | `~1` | score | 0.074 | 0.94 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | power20 | `~1` | score | 0.092 | 0.96 | 0.938 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | power50 | `~1` | score | 0.166 | 0.948 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | power50 | `~1` | score | 0.186 | 0.948 | 0.938 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | power80 | `~1` | score | 0.306 | 0.948 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | power80 | `~1` | score | 0.306 | 0.948 | 0.938 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | power20 | `~1` | wald | 0.108 | 0.914 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | power20 | `~1` | wald | 0.096 | 0.95 | 0.938 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | power50 | `~1` | wald | 0.202 | 0.928 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | power50 | `~1` | wald | 0.204 | 0.946 | 0.938 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | power80 | `~1` | wald | 0.342 | 0.92 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | power80 | `~1` | wald | 0.344 | 0.942 | 0.938 | ok |
| SeqOneByOne:SPBR | 50 | power20 | `~.` | gradient | 0.242 | 0.922 | 0.9 | ok |
| SeqOneByOne:SPBR | 200 | power20 | `~.` | gradient | 0.226 | 0.932 | 0.938 | ok |
| SeqOneByOne:SPBR | 50 | power50 | `~.` | gradient | 0.484 | 0.922 | 0.9 | ok |
| SeqOneByOne:SPBR | 200 | power50 | `~.` | gradient | 0.516 | 0.934 | 0.938 | ok |
| SeqOneByOne:SPBR | 50 | power80 | `~.` | gradient | 0.73 | 0.926 | 0.9 | ok |
| SeqOneByOne:SPBR | 200 | power80 | `~.` | gradient | 0.806 | 0.938 | 0.938 | ok |
| SeqOneByOne:SPBR | 50 | power20 | `~.` | lik_ratio | 0.104 | 0.908 | 0.9 | ok |
| SeqOneByOne:SPBR | 200 | power20 | `~.` | lik_ratio | 0.228 | 0.932 | 0.938 | ok |
| SeqOneByOne:SPBR | 50 | power50 | `~.` | lik_ratio | 0.232 | 0.92 | 0.9 | ok |
| SeqOneByOne:SPBR | 200 | power50 | `~.` | lik_ratio | 0.526 | 0.93 | 0.938 | ok |
| SeqOneByOne:SPBR | 50 | power80 | `~.` | lik_ratio | 0.372 | 0.916 | 0.9 | ok |
| SeqOneByOne:SPBR | 200 | power80 | `~.` | lik_ratio | 0.812 | 0.94 | 0.938 | ok |
| SeqOneByOne:SPBR | 50 | power20 | `~.` | rand | 0.182 |  | 0.95 | ok |
| SeqOneByOne:SPBR | 200 | power20 | `~.` | rand | 0.22 |  | 0.95 | ok |
| SeqOneByOne:SPBR | 50 | power50 | `~.` | rand | 0.398 |  | 0.95 | ok |
| SeqOneByOne:SPBR | 200 | power50 | `~.` | rand | 0.49 |  | 0.95 | ok |
| SeqOneByOne:SPBR | 50 | power80 | `~.` | rand | 0.652 |  | 0.95 | ok |
| SeqOneByOne:SPBR | 200 | power80 | `~.` | rand | 0.778 |  | 0.95 | ok |
| SeqOneByOne:SPBR | 50 | power20 | `~.` | score | 0.212 | 0.928 | 0.9 | ok |
| SeqOneByOne:SPBR | 200 | power20 | `~.` | score | 0.236 | 0.926 | 0.938 | ok |
| SeqOneByOne:SPBR | 50 | power50 | `~.` | score | 0.45 | 0.922 | 0.9 | ok |
| SeqOneByOne:SPBR | 200 | power50 | `~.` | score | 0.554 | 0.924 | 0.938 | ok |
| SeqOneByOne:SPBR | 50 | power80 | `~.` | score | 0.694 | 0.934 | 0.9 | ok |
| SeqOneByOne:SPBR | 200 | power80 | `~.` | score | 0.832 | 0.928 | 0.938 | ok |
| SeqOneByOne:SPBR | 50 | power20 | `~.` | wald | 0.246 | 0.906 | 0.9 | ok |
| SeqOneByOne:SPBR | 200 | power20 | `~.` | wald | 0.232 | 0.926 | 0.938 | ok |
| SeqOneByOne:SPBR | 50 | power50 | `~.` | wald | 0.468 | 0.918 | 0.9 | ok |
| SeqOneByOne:SPBR | 200 | power50 | `~.` | wald | 0.544 | 0.928 | 0.938 | ok |
| SeqOneByOne:SPBR | 50 | power80 | `~.` | wald | 0.71 | 0.924 | 0.9 | ok |
| SeqOneByOne:SPBR | 200 | power80 | `~.` | wald | 0.824 | 0.928 | 0.938 | ok |
| SeqOneByOne:SPBR | 50 | power20 | `~1` | gradient | 0.134 | 0.93 | 0.9 | ok |
| SeqOneByOne:SPBR | 200 | power20 | `~1` | gradient | 0.144 | 0.932 | 0.938 | ok |
| SeqOneByOne:SPBR | 50 | power50 | `~1` | gradient | 0.306 | 0.932 | 0.9 | ok |
| SeqOneByOne:SPBR | 200 | power50 | `~1` | gradient | 0.338 | 0.936 | 0.938 | ok |
| SeqOneByOne:SPBR | 50 | power80 | `~1` | gradient | 0.524 | 0.934 | 0.9 | ok |
| SeqOneByOne:SPBR | 200 | power80 | `~1` | gradient | 0.558 | 0.942 | 0.938 | ok |
| SeqOneByOne:SPBR | 50 | power20 | `~1` | lik_ratio | 0.082 | 0.922 | 0.9 | ok |
| SeqOneByOne:SPBR | 200 | power20 | `~1` | lik_ratio | 0.108 | 0.944 | 0.938 | ok |
| SeqOneByOne:SPBR | 50 | power50 | `~1` | lik_ratio | 0.194 | 0.934 | 0.9 | ok |
| SeqOneByOne:SPBR | 200 | power50 | `~1` | lik_ratio | 0.296 | 0.954 | 0.938 | ok |
| SeqOneByOne:SPBR | 50 | power80 | `~1` | lik_ratio | 0.352 | 0.936 | 0.9 | ok |
| SeqOneByOne:SPBR | 200 | power80 | `~1` | lik_ratio | 0.506 | 0.952 | 0.938 | ok |
| SeqOneByOne:SPBR | 50 | power20 | `~1` | rand | 0.118 |  | 0.95 | ok |
| SeqOneByOne:SPBR | 200 | power20 | `~1` | rand | 0.11 |  | 0.95 | ok |
| SeqOneByOne:SPBR | 50 | power50 | `~1` | rand | 0.248 |  | 0.95 | ok |
| SeqOneByOne:SPBR | 200 | power50 | `~1` | rand | 0.284 |  | 0.95 | ok |
| SeqOneByOne:SPBR | 50 | power80 | `~1` | rand | 0.462 |  | 0.95 | ok |
| SeqOneByOne:SPBR | 200 | power80 | `~1` | rand | 0.492 |  | 0.95 | ok |
| SeqOneByOne:SPBR | 50 | power20 | `~1` | score | 0.148 | 0.914 | 0.9 | ok |
| SeqOneByOne:SPBR | 200 | power20 | `~1` | score | 0.116 | 0.938 | 0.938 | ok |
| SeqOneByOne:SPBR | 50 | power50 | `~1` | score | 0.316 | 0.932 | 0.9 | ok |
| SeqOneByOne:SPBR | 200 | power50 | `~1` | score | 0.31 | 0.946 | 0.938 | ok |
| SeqOneByOne:SPBR | 50 | power80 | `~1` | score | 0.528 | 0.932 | 0.9 | ok |
| SeqOneByOne:SPBR | 200 | power80 | `~1` | score | 0.516 | 0.948 | 0.938 | ok |
| SeqOneByOne:SPBR | 50 | power20 | `~1` | wald | 0.13 | 0.924 | 0.9 | ok |
| SeqOneByOne:SPBR | 200 | power20 | `~1` | wald | 0.112 | 0.944 | 0.938 | ok |
| SeqOneByOne:SPBR | 50 | power50 | `~1` | wald | 0.286 | 0.936 | 0.9 | ok |
| SeqOneByOne:SPBR | 200 | power50 | `~1` | wald | 0.3 | 0.948 | 0.938 | ok |
| SeqOneByOne:SPBR | 50 | power80 | `~1` | wald | 0.492 | 0.934 | 0.9 | ok |
| SeqOneByOne:SPBR | 200 | power80 | `~1` | wald | 0.516 | 0.95 | 0.938 | ok |
| SeqOneByOne:SPBR@0.2 | 50 | power20 | `~.` | gradient | 0.2 | 0.934 | 0.9 | ok |
| SeqOneByOne:SPBR@0.2 | 200 | power20 | `~.` | gradient | 0.162 | 0.95 | 0.938 | ok |
| SeqOneByOne:SPBR@0.2 | 50 | power50 | `~.` | gradient | 0.396 | 0.946 | 0.9 | ok |
| SeqOneByOne:SPBR@0.2 | 200 | power50 | `~.` | gradient | 0.37 | 0.942 | 0.938 | ok |
| SeqOneByOne:SPBR@0.2 | 50 | power80 | `~.` | gradient | 0.624 | 0.922 | 0.9 | ok |
| SeqOneByOne:SPBR@0.2 | 200 | power80 | `~.` | gradient | 0.642 | 0.944 | 0.938 | ok |
| SeqOneByOne:SPBR@0.2 | 50 | power20 | `~.` | lik_ratio | 0.116 | 0.91 | 0.9 | ok |
| SeqOneByOne:SPBR@0.2 | 200 | power20 | `~.` | lik_ratio | 0.14 | 0.95 | 0.938 | ok |
| SeqOneByOne:SPBR@0.2 | 50 | power50 | `~.` | lik_ratio | 0.234 | 0.914 | 0.9 | ok |
| SeqOneByOne:SPBR@0.2 | 200 | power50 | `~.` | lik_ratio | 0.332 | 0.95 | 0.938 | ok |
| SeqOneByOne:SPBR@0.2 | 50 | power80 | `~.` | lik_ratio | 0.41 | 0.928 | 0.9 | ok |
| SeqOneByOne:SPBR@0.2 | 200 | power80 | `~.` | lik_ratio | 0.596 | 0.94 | 0.938 | ok |
| SeqOneByOne:SPBR@0.2 | 50 | power20 | `~.` | rand | 0.142 |  | 0.95 | ok |
| SeqOneByOne:SPBR@0.2 | 200 | power20 | `~.` | rand | 0.146 |  | 0.95 | ok |
| SeqOneByOne:SPBR@0.2 | 50 | power50 | `~.` | rand | 0.326 |  | 0.95 | ok |
| SeqOneByOne:SPBR@0.2 | 200 | power50 | `~.` | rand | 0.354 |  | 0.95 | ok |
| SeqOneByOne:SPBR@0.2 | 50 | power80 | `~.` | rand | 0.506 |  | 0.95 | ok |
| SeqOneByOne:SPBR@0.2 | 200 | power80 | `~.` | rand | 0.614 |  | 0.95 | ok |
| SeqOneByOne:SPBR@0.2 | 50 | power20 | `~.` | score | 0.142 | 0.938 | 0.9 | ok |
| SeqOneByOne:SPBR@0.2 | 200 | power20 | `~.` | score | 0.14 | 0.938 | 0.938 | ok |
| SeqOneByOne:SPBR@0.2 | 50 | power50 | `~.` | score | 0.3 | 0.942 | 0.9 | ok |
| SeqOneByOne:SPBR@0.2 | 200 | power50 | `~.` | score | 0.332 | 0.934 | 0.938 | ok |
| SeqOneByOne:SPBR@0.2 | 50 | power80 | `~.` | score | 0.528 | 0.958 | 0.9 | ok |
| SeqOneByOne:SPBR@0.2 | 200 | power80 | `~.` | score | 0.586 | 0.932 | 0.938 | ok |
| SeqOneByOne:SPBR@0.2 | 50 | power20 | `~.` | wald | 0.172 | 0.912 | 0.9 | ok |
| SeqOneByOne:SPBR@0.2 | 200 | power20 | `~.` | wald | 0.16 | 0.936 | 0.938 | ok |
| SeqOneByOne:SPBR@0.2 | 50 | power50 | `~.` | wald | 0.35 | 0.914 | 0.9 | ok |
| SeqOneByOne:SPBR@0.2 | 200 | power50 | `~.` | wald | 0.368 | 0.932 | 0.938 | ok |
| SeqOneByOne:SPBR@0.2 | 50 | power80 | `~.` | wald | 0.558 | 0.914 | 0.9 | ok |
| SeqOneByOne:SPBR@0.2 | 200 | power80 | `~.` | wald | 0.618 | 0.932 | 0.938 | ok |
| SeqOneByOne:SPBR@0.2 | 50 | power20 | `~1` | gradient | 0.128 | 0.92 | 0.9 | ok |
| SeqOneByOne:SPBR@0.2 | 200 | power20 | `~1` | gradient | 0.12 | 0.94 | 0.938 | ok |
| SeqOneByOne:SPBR@0.2 | 50 | power50 | `~1` | gradient | 0.246 | 0.922 | 0.9 | ok |
| SeqOneByOne:SPBR@0.2 | 200 | power50 | `~1` | gradient | 0.24 | 0.948 | 0.938 | ok |
| SeqOneByOne:SPBR@0.2 | 50 | power80 | `~1` | gradient | 0.422 | 0.928 | 0.9 | ok |
| SeqOneByOne:SPBR@0.2 | 200 | power80 | `~1` | gradient | 0.4 | 0.948 | 0.938 | ok |
| SeqOneByOne:SPBR@0.2 | 50 | power20 | `~1` | lik_ratio | 0.072 | 0.916 | 0.9 | ok |
| SeqOneByOne:SPBR@0.2 | 200 | power20 | `~1` | lik_ratio | 0.066 | 0.948 | 0.938 | ok |
| SeqOneByOne:SPBR@0.2 | 50 | power50 | `~1` | lik_ratio | 0.138 | 0.932 | 0.9 | ok |
| SeqOneByOne:SPBR@0.2 | 200 | power50 | `~1` | lik_ratio | 0.142 | 0.964 | 0.938 | ok |
| SeqOneByOne:SPBR@0.2 | 50 | power80 | `~1` | lik_ratio | 0.236 | 0.946 | 0.9 | ok |
| SeqOneByOne:SPBR@0.2 | 200 | power80 | `~1` | lik_ratio | 0.314 | 0.956 | 0.938 | ok |
| SeqOneByOne:SPBR@0.2 | 50 | power20 | `~1` | rand | 0.104 |  | 0.95 | ok |
| SeqOneByOne:SPBR@0.2 | 200 | power20 | `~1` | rand | 0.084 |  | 0.95 | ok |
| SeqOneByOne:SPBR@0.2 | 50 | power50 | `~1` | rand | 0.206 |  | 0.95 | ok |
| SeqOneByOne:SPBR@0.2 | 200 | power50 | `~1` | rand | 0.182 |  | 0.95 | ok |
| SeqOneByOne:SPBR@0.2 | 50 | power80 | `~1` | rand | 0.328 |  | 0.95 | ok |
| SeqOneByOne:SPBR@0.2 | 200 | power80 | `~1` | rand | 0.348 |  | 0.95 | ok |
| SeqOneByOne:SPBR@0.2 | 50 | power20 | `~1` | score | 0.1 | 0.928 | 0.9 | ok |
| SeqOneByOne:SPBR@0.2 | 200 | power20 | `~1` | score | 0.06 | 0.942 | 0.938 | ok |
| SeqOneByOne:SPBR@0.2 | 50 | power50 | `~1` | score | 0.172 | 0.938 | 0.9 | ok |
| SeqOneByOne:SPBR@0.2 | 200 | power50 | `~1` | score | 0.14 | 0.95 | 0.938 | ok |
| SeqOneByOne:SPBR@0.2 | 50 | power80 | `~1` | score | 0.304 | 0.954 | 0.9 | ok |
| SeqOneByOne:SPBR@0.2 | 200 | power80 | `~1` | score | 0.298 | 0.934 | 0.938 | ok |
| SeqOneByOne:SPBR@0.2 | 50 | power20 | `~1` | wald | 0.112 | 0.922 | 0.9 | ok |
| SeqOneByOne:SPBR@0.2 | 200 | power20 | `~1` | wald | 0.078 | 0.936 | 0.938 | ok |
| SeqOneByOne:SPBR@0.2 | 50 | power50 | `~1` | wald | 0.194 | 0.918 | 0.9 | ok |
| SeqOneByOne:SPBR@0.2 | 200 | power50 | `~1` | wald | 0.18 | 0.946 | 0.938 | ok |
| SeqOneByOne:SPBR@0.2 | 50 | power80 | `~1` | wald | 0.326 | 0.922 | 0.9 | ok |
| SeqOneByOne:SPBR@0.2 | 200 | power80 | `~1` | wald | 0.316 | 0.934 | 0.938 | ok |
| SeqOneByOne:Urn | 50 | power20 | `~.` | gradient | 0.234 | 0.914 | 0.9 | ok |
| SeqOneByOne:Urn | 200 | power20 | `~.` | gradient | 0.204 | 0.934 | 0.938 | ok |
| SeqOneByOne:Urn | 50 | power50 | `~.` | gradient | 0.48 | 0.918 | 0.9 | ok |
| SeqOneByOne:Urn | 200 | power50 | `~.` | gradient | 0.508 | 0.934 | 0.938 | ok |
| SeqOneByOne:Urn | 50 | power80 | `~.` | gradient | 0.744 | 0.926 | 0.9 | ok |
| SeqOneByOne:Urn | 200 | power80 | `~.` | gradient | 0.802 | 0.94 | 0.938 | ok |
| SeqOneByOne:Urn | 50 | power20 | `~.` | lik_ratio | 0.126 | 0.91 | 0.9 | ok |
| SeqOneByOne:Urn | 200 | power20 | `~.` | lik_ratio | 0.204 | 0.928 | 0.938 | ok |
| SeqOneByOne:Urn | 50 | power50 | `~.` | lik_ratio | 0.246 | 0.904 | 0.9 | ok |
| SeqOneByOne:Urn | 200 | power50 | `~.` | lik_ratio | 0.52 | 0.926 | 0.938 | ok |
| SeqOneByOne:Urn | 50 | power80 | `~.` | lik_ratio | 0.354 | 0.904 | 0.9 | ok |
| SeqOneByOne:Urn | 200 | power80 | `~.` | lik_ratio | 0.802 | 0.938 | 0.938 | ok |
| SeqOneByOne:Urn | 50 | power20 | `~.` | rand | 0.184 |  | 0.95 | ok |
| SeqOneByOne:Urn | 200 | power20 | `~.` | rand | 0.198 |  | 0.95 | ok |
| SeqOneByOne:Urn | 50 | power50 | `~.` | rand | 0.396 |  | 0.95 | ok |
| SeqOneByOne:Urn | 200 | power50 | `~.` | rand | 0.494 |  | 0.95 | ok |
| SeqOneByOne:Urn | 50 | power80 | `~.` | rand | 0.628 |  | 0.95 | ok |
| SeqOneByOne:Urn | 200 | power80 | `~.` | rand | 0.774 |  | 0.95 | ok |
| SeqOneByOne:Urn | 50 | power20 | `~.` | score | 0.23 | 0.922 | 0.9 | ok |
| SeqOneByOne:Urn | 200 | power20 | `~.` | score | 0.224 | 0.92 | 0.95 | ok |
| SeqOneByOne:Urn | 50 | power50 | `~.` | score | 0.45 | 0.928 | 0.9 | ok |
| SeqOneByOne:Urn | 200 | power50 | `~.` | score | 0.538 | 0.918 | 0.95 | ok |
| SeqOneByOne:Urn | 50 | power80 | `~.` | score | 0.704 | 0.922 | 0.9 | ok |
| SeqOneByOne:Urn | 200 | power80 | `~.` | score | 0.818 | 0.934 | 0.938 | ok |
| SeqOneByOne:Urn | 50 | power20 | `~.` | wald | 0.256 | 0.912 | 0.9 | ok |
| SeqOneByOne:Urn | 200 | power20 | `~.` | wald | 0.224 | 0.922 | 0.938 | ok |
| SeqOneByOne:Urn | 50 | power50 | `~.` | wald | 0.452 | 0.914 | 0.9 | ok |
| SeqOneByOne:Urn | 200 | power50 | `~.` | wald | 0.532 | 0.922 | 0.938 | ok |
| SeqOneByOne:Urn | 50 | power80 | `~.` | wald | 0.728 | 0.902 | 0.9 | ok |
| SeqOneByOne:Urn | 200 | power80 | `~.` | wald | 0.818 | 0.936 | 0.938 | ok |
| SeqOneByOne:Urn | 50 | power20 | `~1` | gradient | 0.15 | 0.928 | 0.9 | ok |
| SeqOneByOne:Urn | 200 | power20 | `~1` | gradient | 0.134 | 0.924 | 0.938 | ok |
| SeqOneByOne:Urn | 50 | power50 | `~1` | gradient | 0.304 | 0.926 | 0.9 | ok |
| SeqOneByOne:Urn | 200 | power50 | `~1` | gradient | 0.282 | 0.926 | 0.938 | ok |
| SeqOneByOne:Urn | 50 | power80 | `~1` | gradient | 0.522 | 0.92 | 0.9 | ok |
| SeqOneByOne:Urn | 200 | power80 | `~1` | gradient | 0.518 | 0.936 | 0.938 | ok |
| SeqOneByOne:Urn | 50 | power20 | `~1` | lik_ratio | 0.112 | 0.914 | 0.9 | ok |
| SeqOneByOne:Urn | 200 | power20 | `~1` | lik_ratio | 0.12 | 0.948 | 0.938 | ok |
| SeqOneByOne:Urn | 50 | power50 | `~1` | lik_ratio | 0.216 | 0.912 | 0.9 | ok |
| SeqOneByOne:Urn | 200 | power50 | `~1` | lik_ratio | 0.244 | 0.95 | 0.938 | ok |
| SeqOneByOne:Urn | 50 | power80 | `~1` | lik_ratio | 0.362 | 0.914 | 0.9 | ok |
| SeqOneByOne:Urn | 200 | power80 | `~1` | lik_ratio | 0.472 | 0.94 | 0.938 | ok |
| SeqOneByOne:Urn | 50 | power20 | `~1` | rand | 0.116 |  | 0.95 | ok |
| SeqOneByOne:Urn | 200 | power20 | `~1` | rand | 0.112 |  | 0.95 | ok |
| SeqOneByOne:Urn | 50 | power50 | `~1` | rand | 0.248 |  | 0.95 | ok |
| SeqOneByOne:Urn | 200 | power50 | `~1` | rand | 0.24 |  | 0.95 | ok |
| SeqOneByOne:Urn | 50 | power80 | `~1` | rand | 0.444 |  | 0.95 | ok |
| SeqOneByOne:Urn | 200 | power80 | `~1` | rand | 0.448 |  | 0.95 | ok |
| SeqOneByOne:Urn | 50 | power20 | `~1` | score | 0.17 | 0.9 | 0.9 | ok |
| SeqOneByOne:Urn | 200 | power20 | `~1` | score | 0.13 | 0.938 | 0.938 | ok |
| SeqOneByOne:Urn | 50 | power50 | `~1` | score | 0.318 | 0.916 | 0.9 | ok |
| SeqOneByOne:Urn | 200 | power50 | `~1` | score | 0.262 | 0.94 | 0.938 | ok |
| SeqOneByOne:Urn | 50 | power80 | `~1` | score | 0.522 | 0.914 | 0.9 | ok |
| SeqOneByOne:Urn | 200 | power80 | `~1` | score | 0.484 | 0.94 | 0.938 | ok |
| SeqOneByOne:Urn | 50 | power20 | `~1` | wald | 0.15 | 0.914 | 0.9 | ok |
| SeqOneByOne:Urn | 200 | power20 | `~1` | wald | 0.12 | 0.948 | 0.938 | ok |
| SeqOneByOne:Urn | 50 | power50 | `~1` | wald | 0.292 | 0.926 | 0.9 | ok |
| SeqOneByOne:Urn | 200 | power50 | `~1` | wald | 0.248 | 0.954 | 0.938 | ok |
| SeqOneByOne:Urn | 50 | power80 | `~1` | wald | 0.496 | 0.934 | 0.9 | ok |
| SeqOneByOne:Urn | 200 | power80 | `~1` | wald | 0.484 | 0.944 | 0.938 | ok |

Fit warnings: 5 cell(s) where a model-changing warning occurs in more than the summary's share of rows (see [Fit warnings](warnings.md)).

| design | n | effect | formula | procedure | model-changing (rows / replicates) |
|---|---|---|---|---|---|
| real:cgd:DesignFixedBlocking | 128 | real_null | `~.` | gradient | covariate_dropped (500/500) |
| real:cgd:DesignFixedBlocking | 128 | real_null | `~.` | lik_ratio | covariate_dropped (500/500) |
| real:cgd:DesignFixedBlocking | 128 | real_null | `~.` | rand_score | covariate_dropped (500/500) |
| real:cgd:DesignFixedBlocking | 128 | real_null | `~.` | score | covariate_dropped (500/500) |
| real:cgd:DesignFixedBlocking | 128 | real_null | `~.` | wald | covariate_dropped (500/500) |

[← Campaign 2026-12-16-07f89a8a summary](README.md)
