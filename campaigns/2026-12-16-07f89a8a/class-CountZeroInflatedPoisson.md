[← Campaign 2026-12-16-07f89a8a summary](README.md)

# Class CountZeroInflatedPoisson

Part of the [Classes index](classes.md). Response type: count. Status: null effect complete, power effects complete. Verdict: **fail** (11 flagged test(s): 6 failing, 0 pending, 5 cleared).

<picture><source media="(prefers-color-scheme: dark)" srcset="figures/class-CountZeroInflatedPoisson-dark.png"><img alt="CountZeroInflatedPoisson convergence of the error with n" src="figures/class-CountZeroInflatedPoisson.png"></picture>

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

Null effect: 978 cells (1 failing). Size, coverage and bias / SD against the level each is held to.

| design | n | formula | procedure | size | coverage | bias / SD | size level | coverage level | verdict |
|---|---|---|---|---|---|---|---|---|---|
| Fixed:Bernoulli | 50 | `~.` | gradient | 0.134 | 0.865 | 0.00099 | 0.1 | 0.9 | ok |
| Fixed:Bernoulli | 200 | `~.` | gradient | 0.055 | 0.945 | 0.017 | 0.1 | 0.9 | ok |
| Fixed:Bernoulli | 1000 | `~.` | gradient | 0.046 | 0.954 | -0.029 | 0.0525 | 0.948 | ok |
| Fixed:Bernoulli | 50 | `~.` | lik_ratio | 0.0521 | 0.913 | 0.00099 | 0.1 | 0.9 | ok |
| Fixed:Bernoulli | 200 | `~.` | lik_ratio | 0.051 | 0.949 | 0.017 | 0.1 | 0.9 | ok |
| Fixed:Bernoulli | 1000 | `~.` | lik_ratio | 0.048 | 0.952 | -0.029 | 0.0525 | 0.948 | ok |
| Fixed:Bernoulli | 50 | `~.` | rand | 0.0621 |  | 0.00099 | 0.05 | 0.95 | ok |
| Fixed:Bernoulli | 200 | `~.` | rand | 0.049 |  | 0.017 | 0.05 | 0.95 | ok |
| Fixed:Bernoulli | 1000 | `~.` | rand | 0.046 |  | -0.029 | 0.05 | 0.95 | ok |
| Fixed:Bernoulli | 50 | `~.` | score | 0.0641 | 0.934 | 0.00099 | 0.1 | 0.9 | ok |
| Fixed:Bernoulli | 200 | `~.` | score | 0.051 | 0.949 | 0.017 | 0.1 | 0.9 | ok |
| Fixed:Bernoulli | 1000 | `~.` | score | 0.048 | 0.952 | -0.029 | 0.0525 | 0.948 | ok |
| Fixed:Bernoulli | 50 | `~.` | wald | 0.128 | 0.872 | 0.00099 | 0.1 | 0.9 | ok |
| Fixed:Bernoulli | 200 | `~.` | wald | 0.056 | 0.944 | 0.017 | 0.1 | 0.9 | ok |
| Fixed:Bernoulli | 1000 | `~.` | wald | 0.049 | 0.951 | -0.029 | 0.0525 | 0.948 | ok |
| Fixed:Bernoulli | 50 | `~1` | gradient | 0.166 | 0.835 | -0.026 | 0.205 | 0.795 | ok |
| Fixed:Bernoulli | 200 | `~1` | gradient | 0.17 | 0.83 | -0.0066 | 0.21 | 0.79 | ok |
| Fixed:Bernoulli | 1000 | `~1` | gradient | 0.169 | 0.831 | 0.016 | 0.205 | 0.795 | ok |
| Fixed:Bernoulli | 50 | `~1` | lik_ratio | 0.049 | 0.928 | -0.026 | 0.2 | 0.8 | ok |
| Fixed:Bernoulli | 200 | `~1` | lik_ratio | 0.048 | 0.952 | -0.0066 | 0.205 | 0.795 | ok |
| Fixed:Bernoulli | 1000 | `~1` | lik_ratio | 0.047 | 0.953 | 0.016 | 0.205 | 0.795 | ok |
| Fixed:Bernoulli | 50 | `~1` | rand | 0.047 |  | -0.026 | 0.05 | 0.95 | ok |
| Fixed:Bernoulli | 200 | `~1` | rand | 0.049 |  | -0.0066 | 0.05 | 0.95 | ok |
| Fixed:Bernoulli | 1000 | `~1` | rand | 0.047 |  | 0.016 | 0.05 | 0.95 | ok |
| Fixed:Bernoulli | 50 | `~1` | score | 0.042 | 0.945 | -0.026 | 0.195 | 0.805 | ok |
| Fixed:Bernoulli | 200 | `~1` | score | 0.046 | 0.954 | -0.0066 | 0.205 | 0.795 | ok |
| Fixed:Bernoulli | 1000 | `~1` | score | 0.047 | 0.953 | 0.016 | 0.205 | 0.795 | ok |
| Fixed:Bernoulli | 50 | `~1` | wald | 0.068 | 0.932 | -0.026 | 0.1 | 0.9 | ok |
| Fixed:Bernoulli | 200 | `~1` | wald | 0.056 | 0.944 | -0.0066 | 0.1 | 0.9 | ok |
| Fixed:Bernoulli | 1000 | `~1` | wald | 0.049 | 0.951 | 0.016 | 0.0525 | 0.948 | ok |
| Fixed:Bernoulli@0.2 | 50 | `~.` | gradient | 0.109 | 0.89 | 0.021 | 0.1 | 0.9 | ok |
| Fixed:Bernoulli@0.2 | 200 | `~.` | gradient | 0.059 | 0.941 | 0.00067 | 0.1 | 0.9 | ok |
| Fixed:Bernoulli@0.2 | 1000 | `~.` | gradient | 0.04 | 0.96 | -0.051 | 0.0625 | 0.938 | ok |
| Fixed:Bernoulli@0.2 | 50 | `~.` | lik_ratio | 0.0412 | 0.888 | 0.021 | 0.1 | 0.9 | ok |
| Fixed:Bernoulli@0.2 | 200 | `~.` | lik_ratio | 0.045 | 0.955 | 0.00067 | 0.1 | 0.9 | ok |
| Fixed:Bernoulli@0.2 | 1000 | `~.` | lik_ratio | 0.039 | 0.961 | -0.051 | 0.0625 | 0.938 | ok |
| Fixed:Bernoulli@0.2 | 50 | `~.` | rand | 0.0401 |  | 0.021 | 0.05 | 0.95 | ok |
| Fixed:Bernoulli@0.2 | 200 | `~.` | rand | 0.048 |  | 0.00067 | 0.05 | 0.95 | ok |
| Fixed:Bernoulli@0.2 | 1000 | `~.` | rand | 0.039 |  | -0.051 | 0.05 | 0.95 | ok |
| Fixed:Bernoulli@0.2 | 50 | `~.` | score | 0.0392 | 0.912 | 0.021 | 0.1 | 0.9 | ok |
| Fixed:Bernoulli@0.2 | 200 | `~.` | score | 0.044 | 0.956 | 0.00067 | 0.1 | 0.9 | ok |
| Fixed:Bernoulli@0.2 | 1000 | `~.` | score | 0.037 | 0.963 | -0.051 | 0.0625 | 0.938 | ok |
| Fixed:Bernoulli@0.2 | 50 | `~.` | wald | 0.107 | 0.893 | 0.021 | 0.175 | 0.825 | ok |
| Fixed:Bernoulli@0.2 | 200 | `~.` | wald | 0.065 | 0.935 | 0.00067 | 0.1 | 0.9 | ok |
| Fixed:Bernoulli@0.2 | 1000 | `~.` | wald | 0.042 | 0.958 | -0.051 | 0.0625 | 0.938 | ok |
| Fixed:Bernoulli@0.2 | 50 | `~1` | gradient | 0.173 | 0.827 | -0.23 | 0.21 | 0.79 | ok |
| Fixed:Bernoulli@0.2 | 200 | `~1` | gradient | 0.154 | 0.846 | -0.054 | 0.19 | 0.81 | ok |
| Fixed:Bernoulli@0.2 | 1000 | `~1` | gradient | 0.173 | 0.827 | 0.031 | 0.21 | 0.79 | ok |
| Fixed:Bernoulli@0.2 | 50 | `~1` | lik_ratio | 0.0661 | 0.873 | -0.23 | 0.2 | 0.8 | ok |
| Fixed:Bernoulli@0.2 | 200 | `~1` | lik_ratio | 0.058 | 0.947 | -0.054 | 0.19 | 0.81 | ok |
| Fixed:Bernoulli@0.2 | 1000 | `~1` | lik_ratio | 0.053 | 0.947 | 0.031 | 0.21 | 0.79 | ok |
| Fixed:Bernoulli@0.2 | 50 | `~1` | rand | 0.044 |  | -0.23 | 0.05 | 0.95 | ok |
| Fixed:Bernoulli@0.2 | 200 | `~1` | rand | 0.052 |  | -0.054 | 0.05 | 0.95 | ok |
| Fixed:Bernoulli@0.2 | 1000 | `~1` | rand | 0.036 |  | 0.031 | 0.05 | 0.95 | ok |
| Fixed:Bernoulli@0.2 | 50 | `~1` | score | 0.0421 | 0.914 | -0.23 | 0.205 | 0.795 | ok |
| Fixed:Bernoulli@0.2 | 200 | `~1` | score | 0.057 | 0.943 | -0.054 | 0.19 | 0.81 | ok |
| Fixed:Bernoulli@0.2 | 1000 | `~1` | score | 0.053 | 0.947 | 0.031 | 0.205 | 0.795 | ok |
| Fixed:Bernoulli@0.2 | 50 | `~1` | wald | 0.113 | 0.887 | -0.23 | 0.15 | 0.85 | ok |
| Fixed:Bernoulli@0.2 | 200 | `~1` | wald | 0.066 | 0.934 | -0.054 | 0.1 | 0.9 | ok |
| Fixed:Bernoulli@0.2 | 1000 | `~1` | wald | 0.053 | 0.947 | 0.031 | 0.0625 | 0.938 | ok |
| Fixed:BinaryMatch | 50 | `~.` | gradient | 0.113 | 0.886 | 0.00069 | 0.1 | 0.9 | ok |
| Fixed:BinaryMatch | 200 | `~.` | gradient | 0.043 | 0.957 | -0.049 | 0.1 | 0.9 | ok |
| Fixed:BinaryMatch | 1000 | `~.` | gradient | 0.032 | 0.968 | -0.01 | 0.0525 | 0.948 | ok |
| Fixed:BinaryMatch | 50 | `~.` | lik_ratio | 0.0552 | 0.925 | 0.00069 | 0.1 | 0.9 | ok |
| Fixed:BinaryMatch | 200 | `~.` | lik_ratio | 0.041 | 0.959 | -0.049 | 0.1 | 0.9 | ok |
| Fixed:BinaryMatch | 1000 | `~.` | lik_ratio | 0.033 | 0.967 | -0.01 | 0.0525 | 0.948 | ok |
| Fixed:BinaryMatch | 50 | `~.` | rand | 0.0551 |  | 0.00069 | 0.05 | 0.95 | ok |
| Fixed:BinaryMatch | 200 | `~.` | rand | 0.049 |  | -0.049 | 0.05 | 0.95 | ok |
| Fixed:BinaryMatch | 1000 | `~.` | rand | 0.03 |  | -0.01 | 0.05 | 0.95 | ok |
| Fixed:BinaryMatch | 50 | `~.` | score | 0.0592 | 0.937 | 0.00069 | 0.1 | 0.9 | ok |
| Fixed:BinaryMatch | 200 | `~.` | score | 0.04 | 0.96 | -0.049 | 0.1 | 0.9 | ok |
| Fixed:BinaryMatch | 1000 | `~.` | score | 0.033 | 0.967 | -0.01 | 0.0525 | 0.948 | ok |
| Fixed:BinaryMatch | 50 | `~.` | wald | 0.0998 | 0.9 | 0.00069 | 0.1 | 0.9 | ok |
| Fixed:BinaryMatch | 200 | `~.` | wald | 0.042 | 0.958 | -0.049 | 0.1 | 0.9 | ok |
| Fixed:BinaryMatch | 1000 | `~.` | wald | 0.033 | 0.967 | -0.01 | 0.0525 | 0.948 | ok |
| Fixed:BinaryMatch | 50 | `~1` | gradient | 0.123 | 0.877 | 0.003 | 0.1 | 0.9 | ok |
| Fixed:BinaryMatch | 200 | `~1` | gradient | 0.089 | 0.911 | 0.01 | 0.1 | 0.9 | ok |
| Fixed:BinaryMatch | 1000 | `~1` | gradient | 0.091 | 0.909 | -0.0023 | 0.12 | 0.88 | ok |
| Fixed:BinaryMatch | 50 | `~1` | lik_ratio | 0.03 | 0.963 | 0.003 | 0.1 | 0.9 | ok |
| Fixed:BinaryMatch | 200 | `~1` | lik_ratio | 0.02 | 0.98 | 0.01 | 0.1 | 0.9 | ok |
| Fixed:BinaryMatch | 1000 | `~1` | lik_ratio | 0.021 | 0.979 | -0.0023 | 0.12 | 0.88 | ok |
| Fixed:BinaryMatch | 50 | `~1` | rand | 0.043 |  | 0.003 | 0.05 | 0.95 | ok |
| Fixed:BinaryMatch | 200 | `~1` | rand | 0.039 |  | 0.01 | 0.05 | 0.95 | ok |
| Fixed:BinaryMatch | 1000 | `~1` | rand | 0.046 |  | -0.0023 | 0.05 | 0.95 | ok |
| Fixed:BinaryMatch | 50 | `~1` | score | 0.029 | 0.966 | 0.003 | 0.1 | 0.9 | ok |
| Fixed:BinaryMatch | 200 | `~1` | score | 0.02 | 0.98 | 0.01 | 0.1 | 0.9 | ok |
| Fixed:BinaryMatch | 1000 | `~1` | score | 0.021 | 0.979 | -0.0023 | 0.12 | 0.88 | ok |
| Fixed:BinaryMatch | 50 | `~1` | wald | 0.058 | 0.942 | 0.003 | 0.1 | 0.9 | ok |
| Fixed:BinaryMatch | 200 | `~1` | wald | 0.041 | 0.959 | 0.01 | 0.1 | 0.9 | ok |
| Fixed:BinaryMatch | 1000 | `~1` | wald | 0.046 | 0.954 | -0.0023 | 0.0525 | 0.948 | ok |
| Fixed:Blocking | 50 | `~.` | gradient | 0.113 | 0.887 | -0.0063 | 0.1 | 0.9 | ok |
| Fixed:Blocking | 200 | `~.` | gradient | 0.044 | 0.956 | 0.0097 | 0.1 | 0.9 | ok |
| Fixed:Blocking | 1000 | `~.` | gradient | 0.053 | 0.947 | -0.009 | 0.0525 | 0.948 | ok |
| Fixed:Blocking | 50 | `~.` | lik_ratio | 0.043 | 0.935 | -0.0063 | 0.1 | 0.9 | ok |
| Fixed:Blocking | 200 | `~.` | lik_ratio | 0.036 | 0.964 | 0.0097 | 0.1 | 0.9 | ok |
| Fixed:Blocking | 1000 | `~.` | lik_ratio | 0.049 | 0.951 | -0.009 | 0.0525 | 0.948 | ok |
| Fixed:Blocking | 50 | `~.` | rand | 0.0421 |  | -0.0063 | 0.05 | 0.95 | ok |
| Fixed:Blocking | 200 | `~.` | rand | 0.035 |  | 0.0097 | 0.05 | 0.95 | ok |
| Fixed:Blocking | 1000 | `~.` | rand | 0.051 |  | -0.009 | 0.05 | 0.95 | ok |
| Fixed:Blocking | 50 | `~.` | score | 0.0511 | 0.944 | -0.0063 | 0.1 | 0.9 | ok |
| Fixed:Blocking | 200 | `~.` | score | 0.036 | 0.964 | 0.0097 | 0.1 | 0.9 | ok |
| Fixed:Blocking | 1000 | `~.` | score | 0.048 | 0.952 | -0.009 | 0.0525 | 0.948 | ok |
| Fixed:Blocking | 50 | `~.` | wald | 0.101 | 0.899 | -0.0063 | 0.1 | 0.9 | ok |
| Fixed:Blocking | 200 | `~.` | wald | 0.041 | 0.959 | 0.0097 | 0.1 | 0.9 | ok |
| Fixed:Blocking | 1000 | `~.` | wald | 0.052 | 0.948 | -0.009 | 0.0525 | 0.948 | ok |
| Fixed:Blocking | 50 | `~1` | gradient | 0.155 | 0.845 | 0.07 | 0.19 | 0.81 | ok |
| Fixed:Blocking | 200 | `~1` | gradient | 0.14 | 0.86 | -0.0043 | 0.175 | 0.825 | ok |
| Fixed:Blocking | 1000 | `~1` | gradient | 0.154 | 0.846 | -0.043 | 0.19 | 0.81 | ok |
| Fixed:Blocking | 50 | `~1` | lik_ratio | 0.033 | 0.94 | 0.07 | 0.19 | 0.81 | ok |
| Fixed:Blocking | 200 | `~1` | lik_ratio | 0.038 | 0.962 | -0.0043 | 0.175 | 0.825 | ok |
| Fixed:Blocking | 1000 | `~1` | lik_ratio | 0.044 | 0.956 | -0.043 | 0.19 | 0.81 | ok |
| Fixed:Blocking | 50 | `~1` | rand | 0.039 |  | 0.07 | 0.05 | 0.95 | ok |
| Fixed:Blocking | 200 | `~1` | rand | 0.04 |  | -0.0043 | 0.05 | 0.95 | ok |
| Fixed:Blocking | 1000 | `~1` | rand | 0.046 |  | -0.043 | 0.05 | 0.95 | ok |
| Fixed:Blocking | 50 | `~1` | score | 0.03 | 0.956 | 0.07 | 0.185 | 0.815 | ok |
| Fixed:Blocking | 200 | `~1` | score | 0.037 | 0.963 | -0.0043 | 0.17 | 0.83 | ok |
| Fixed:Blocking | 1000 | `~1` | score | 0.044 | 0.956 | -0.043 | 0.19 | 0.81 | ok |
| Fixed:Blocking | 50 | `~1` | wald | 0.058 | 0.942 | 0.07 | 0.1 | 0.9 | ok |
| Fixed:Blocking | 200 | `~1` | wald | 0.045 | 0.955 | -0.0043 | 0.1 | 0.9 | ok |
| Fixed:Blocking | 1000 | `~1` | wald | 0.046 | 0.954 | -0.043 | 0.0525 | 0.948 | ok |
| Fixed:Blocking@0.2 | 50 | `~.` | gradient | 0.114 | 0.884 | 0.031 | 0.1 | 0.9 | ok |
| Fixed:Blocking@0.2 | 200 | `~.` | gradient | 0.068 | 0.932 | -0.035 | 0.1 | 0.9 | ok |
| Fixed:Blocking@0.2 | 1000 | `~.` | gradient | 0.056 | 0.944 | -0.042 | 0.0625 | 0.938 | ok |
| Fixed:Blocking@0.2 | 50 | `~.` | lik_ratio | 0.037 | 0.877 | 0.031 | 0.1 | 0.9 | ok |
| Fixed:Blocking@0.2 | 200 | `~.` | lik_ratio | 0.049 | 0.951 | -0.035 | 0.1 | 0.9 | ok |
| Fixed:Blocking@0.2 | 1000 | `~.` | lik_ratio | 0.057 | 0.943 | -0.042 | 0.0625 | 0.938 | ok |
| Fixed:Blocking@0.2 | 50 | `~.` | rand | 0.0321 |  | 0.031 | 0.05 | 0.95 | ok |
| Fixed:Blocking@0.2 | 200 | `~.` | rand | 0.051 |  | -0.035 | 0.05 | 0.95 | ok |
| Fixed:Blocking@0.2 | 1000 | `~.` | rand | 0.046 |  | -0.042 | 0.05 | 0.95 | ok |
| Fixed:Blocking@0.2 | 50 | `~.` | score | 0.034 | 0.909 | 0.031 | 0.1 | 0.9 | ok |
| Fixed:Blocking@0.2 | 200 | `~.` | score | 0.049 | 0.951 | -0.035 | 0.1 | 0.9 | ok |
| Fixed:Blocking@0.2 | 1000 | `~.` | score | 0.057 | 0.943 | -0.042 | 0.0625 | 0.938 | ok |
| Fixed:Blocking@0.2 | 50 | `~.` | wald | 0.107 | 0.893 | 0.031 | 0.1 | 0.9 | ok |
| Fixed:Blocking@0.2 | 200 | `~.` | wald | 0.069 | 0.931 | -0.035 | 0.1 | 0.9 | ok |
| Fixed:Blocking@0.2 | 1000 | `~.` | wald | 0.05 | 0.95 | -0.042 | 0.0625 | 0.938 | ok |
| Fixed:Blocking@0.2 | 50 | `~1` | gradient | 0.158 | 0.842 | -0.13 | 0.195 | 0.805 | ok |
| Fixed:Blocking@0.2 | 200 | `~1` | gradient | 0.172 | 0.828 | -0.067 | 0.21 | 0.79 | ok |
| Fixed:Blocking@0.2 | 1000 | `~1` | gradient | 0.152 | 0.848 | -0.072 | 0.19 | 0.81 | ok |
| Fixed:Blocking@0.2 | 50 | `~1` | lik_ratio | 0.048 | 0.897 | -0.13 | 0.185 | 0.815 | ok |
| Fixed:Blocking@0.2 | 200 | `~1` | lik_ratio | 0.058 | 0.945 | -0.067 | 0.21 | 0.79 | ok |
| Fixed:Blocking@0.2 | 1000 | `~1` | lik_ratio | 0.045 | 0.955 | -0.072 | 0.19 | 0.81 | ok |
| Fixed:Blocking@0.2 | 50 | `~1` | rand | 0.041 |  | -0.13 | 0.05 | 0.95 | ok |
| Fixed:Blocking@0.2 | 200 | `~1` | rand | 0.057 |  | -0.067 | 0.05 | 0.95 | ok |
| Fixed:Blocking@0.2 | 1000 | `~1` | rand | 0.04 |  | -0.072 | 0.05 | 0.95 | ok |
| Fixed:Blocking@0.2 | 50 | `~1` | score | 0.032 | 0.935 | -0.13 | 0.17 | 0.83 | ok |
| Fixed:Blocking@0.2 | 200 | `~1` | score | 0.053 | 0.947 | -0.067 | 0.205 | 0.795 | ok |
| Fixed:Blocking@0.2 | 1000 | `~1` | score | 0.044 | 0.956 | -0.072 | 0.19 | 0.81 | ok |
| Fixed:Blocking@0.2 | 50 | `~1` | wald | 0.089 | 0.911 | -0.13 | 0.1 | 0.9 | ok |
| Fixed:Blocking@0.2 | 200 | `~1` | wald | 0.073 | 0.927 | -0.067 | 0.1 | 0.9 | ok |
| Fixed:Blocking@0.2 | 1000 | `~1` | wald | 0.044 | 0.956 | -0.072 | 0.0625 | 0.938 | ok |
| Fixed:Greedy | 50 | `~.` | gradient | 0.116 | 0.883 | -0.0037 | 0.1 | 0.9 | ok |
| Fixed:Greedy | 200 | `~.` | gradient | 0.044 | 0.956 | -0.0088 | 0.1 | 0.9 | ok |
| Fixed:Greedy | 1000 | `~.` | gradient | 0.055 | 0.945 | 0.018 | 0.0525 | 0.948 | ok |
| Fixed:Greedy | 50 | `~.` | lik_ratio | 0.0431 | 0.928 | -0.0037 | 0.1 | 0.9 | ok |
| Fixed:Greedy | 200 | `~.` | lik_ratio | 0.04 | 0.96 | -0.0088 | 0.1 | 0.9 | ok |
| Fixed:Greedy | 1000 | `~.` | lik_ratio | 0.058 | 0.942 | 0.018 | 0.0525 | 0.948 | ok |
| Fixed:Greedy | 50 | `~.` | rand | 0.0411 |  | -0.0037 | 0.05 | 0.95 | ok |
| Fixed:Greedy | 200 | `~.` | rand | 0.041 |  | -0.0088 | 0.05 | 0.95 | ok |
| Fixed:Greedy | 1000 | `~.` | rand | 0.057 |  | 0.018 | 0.05 | 0.95 | ok |
| Fixed:Greedy | 50 | `~.` | score | 0.0481 | 0.945 | -0.0037 | 0.1 | 0.9 | ok |
| Fixed:Greedy | 200 | `~.` | score | 0.04 | 0.96 | -0.0088 | 0.1 | 0.9 | ok |
| Fixed:Greedy | 1000 | `~.` | score | 0.058 | 0.942 | 0.018 | 0.0525 | 0.948 | ok |
| Fixed:Greedy | 50 | `~.` | wald | 0.108 | 0.892 | -0.0037 | 0.1 | 0.9 | ok |
| Fixed:Greedy | 200 | `~.` | wald | 0.041 | 0.959 | -0.0088 | 0.1 | 0.9 | ok |
| Fixed:Greedy | 1000 | `~.` | wald | 0.058 | 0.942 | 0.018 | 0.0525 | 0.948 | ok |
| Fixed:Greedy | 50 | `~1` | gradient | 0.122 | 0.878 | -0.011 | 0.1 | 0.9 | ok |
| Fixed:Greedy | 200 | `~1` | gradient | 0.116 | 0.884 | -0.014 | 0.1 | 0.9 | ok |
| Fixed:Greedy | 1000 | `~1` | gradient | 0.107 | 0.893 | 0.013 | 0.145 | 0.855 | ok |
| Fixed:Greedy | 50 | `~1` | lik_ratio | 0.026 | 0.954 | -0.011 | 0.1 | 0.9 | ok |
| Fixed:Greedy | 200 | `~1` | lik_ratio | 0.027 | 0.973 | -0.014 | 0.1 | 0.9 | ok |
| Fixed:Greedy | 1000 | `~1` | lik_ratio | 0.032 | 0.968 | 0.013 | 0.145 | 0.855 | ok |
| Fixed:Greedy | 50 | `~1` | rand | 0.054 |  | -0.011 | 0.05 | 0.95 | ok |
| Fixed:Greedy | 200 | `~1` | rand | 0.041 |  | -0.014 | 0.05 | 0.95 | ok |
| Fixed:Greedy | 1000 | `~1` | rand | 0.05 |  | 0.013 | 0.05 | 0.95 | ok |
| Fixed:Greedy | 50 | `~1` | score | 0.023 | 0.968 | -0.011 | 0.1 | 0.9 | ok |
| Fixed:Greedy | 200 | `~1` | score | 0.027 | 0.973 | -0.014 | 0.1 | 0.9 | ok |
| Fixed:Greedy | 1000 | `~1` | score | 0.032 | 0.968 | 0.013 | 0.14 | 0.86 | ok |
| Fixed:Greedy | 50 | `~1` | wald | 0.043 | 0.957 | -0.011 | 0.1 | 0.9 | ok |
| Fixed:Greedy | 200 | `~1` | wald | 0.03 | 0.97 | -0.014 | 0.1 | 0.9 | ok |
| Fixed:Greedy | 1000 | `~1` | wald | 0.032 | 0.968 | 0.013 | 0.0525 | 0.948 | ok |
| Fixed:Greedy@0.2 | 50 | `~.` | gradient | 0.103 | 0.898 | -0.025 | 0.1 | 0.9 | ok |
| Fixed:Greedy@0.2 | 200 | `~.` | gradient | 0.05 | 0.95 | -0.04 | 0.1 | 0.9 | ok |
| Fixed:Greedy@0.2 | 1000 | `~.` | gradient | 0.055 | 0.945 | -0.00092 | 0.0625 | 0.938 | ok |
| Fixed:Greedy@0.2 | 50 | `~.` | lik_ratio | 0.0351 | 0.884 | -0.025 | 0.1 | 0.9 | ok |
| Fixed:Greedy@0.2 | 200 | `~.` | lik_ratio | 0.043 | 0.957 | -0.04 | 0.1 | 0.9 | ok |
| Fixed:Greedy@0.2 | 1000 | `~.` | lik_ratio | 0.059 | 0.941 | -0.00092 | 0.0625 | 0.938 | ok |
| Fixed:Greedy@0.2 | 50 | `~.` | rand | 0.0461 |  | -0.025 | 0.05 | 0.95 | ok |
| Fixed:Greedy@0.2 | 200 | `~.` | rand | 0.046 |  | -0.04 | 0.05 | 0.95 | ok |
| Fixed:Greedy@0.2 | 1000 | `~.` | rand | 0.059 |  | -0.00092 | 0.05 | 0.95 | ok |
| Fixed:Greedy@0.2 | 50 | `~.` | score | 0.0331 | 0.911 | -0.025 | 0.1 | 0.9 | ok |
| Fixed:Greedy@0.2 | 200 | `~.` | score | 0.044 | 0.956 | -0.04 | 0.1 | 0.9 | ok |
| Fixed:Greedy@0.2 | 1000 | `~.` | score | 0.06 | 0.94 | -0.00092 | 0.0625 | 0.938 | ok |
| Fixed:Greedy@0.2 | 50 | `~.` | wald | 0.102 | 0.898 | -0.025 | 0.1 | 0.9 | ok |
| Fixed:Greedy@0.2 | 200 | `~.` | wald | 0.05 | 0.95 | -0.04 | 0.1 | 0.9 | ok |
| Fixed:Greedy@0.2 | 1000 | `~.` | wald | 0.062 | 0.938 | -0.00092 | 0.0625 | 0.938 | ok |
| Fixed:Greedy@0.2 | 50 | `~1` | gradient | 0.132 | 0.868 | -0.15 | 0.165 | 0.835 | ok |
| Fixed:Greedy@0.2 | 200 | `~1` | gradient | 0.111 | 0.889 | -0.036 | 0.1 | 0.9 | ok |
| Fixed:Greedy@0.2 | 1000 | `~1` | gradient | 0.116 | 0.884 | 0.025 | 0.15 | 0.85 | ok |
| Fixed:Greedy@0.2 | 50 | `~1` | lik_ratio | 0.044 | 0.902 | -0.15 | 0.1 | 0.9 | ok |
| Fixed:Greedy@0.2 | 200 | `~1` | lik_ratio | 0.034 | 0.971 | -0.036 | 0.1 | 0.9 | ok |
| Fixed:Greedy@0.2 | 1000 | `~1` | lik_ratio | 0.027 | 0.973 | 0.025 | 0.15 | 0.85 | ok |
| Fixed:Greedy@0.2 | 50 | `~1` | rand | 0.049 |  | -0.15 | 0.05 | 0.95 | ok |
| Fixed:Greedy@0.2 | 200 | `~1` | rand | 0.038 |  | -0.036 | 0.05 | 0.95 | ok |
| Fixed:Greedy@0.2 | 1000 | `~1` | rand | 0.048 |  | 0.025 | 0.05 | 0.95 | ok |
| Fixed:Greedy@0.2 | 50 | `~1` | score | 0.031 | 0.939 | -0.15 | 0.1 | 0.9 | ok |
| Fixed:Greedy@0.2 | 200 | `~1` | score | 0.033 | 0.967 | -0.036 | 0.1 | 0.9 | ok |
| Fixed:Greedy@0.2 | 1000 | `~1` | score | 0.028 | 0.972 | 0.025 | 0.155 | 0.845 | ok |
| Fixed:Greedy@0.2 | 50 | `~1` | wald | 0.093 | 0.907 | -0.15 | 0.1 | 0.9 | ok |
| Fixed:Greedy@0.2 | 200 | `~1` | wald | 0.027 | 0.973 | -0.036 | 0.1 | 0.9 | ok |
| Fixed:Greedy@0.2 | 1000 | `~1` | wald | 0.029 | 0.971 | 0.025 | 0.0625 | 0.938 | ok |
| Fixed:GreedyDOptimal | 50 | `~.` | gradient | 0.116 | 0.883 | -0.0037 | 0.1 | 0.9 | ok |
| Fixed:GreedyDOptimal | 200 | `~.` | gradient | 0.044 | 0.956 | -0.0093 | 0.1 | 0.9 | ok |
| Fixed:GreedyDOptimal | 1000 | `~.` | gradient | 0.053 | 0.947 | 0.022 | 0.0525 | 0.948 | ok |
| Fixed:GreedyDOptimal | 50 | `~.` | lik_ratio | 0.0431 | 0.928 | -0.0037 | 0.1 | 0.9 | ok |
| Fixed:GreedyDOptimal | 200 | `~.` | lik_ratio | 0.04 | 0.96 | -0.0093 | 0.1 | 0.9 | ok |
| Fixed:GreedyDOptimal | 1000 | `~.` | lik_ratio | 0.058 | 0.942 | 0.022 | 0.0525 | 0.948 | ok |
| Fixed:GreedyDOptimal | 50 | `~.` | rand | 0.0411 |  | -0.0037 | 0.05 | 0.95 | ok |
| Fixed:GreedyDOptimal | 200 | `~.` | rand | 0.041 |  | -0.0093 | 0.05 | 0.95 | ok |
| Fixed:GreedyDOptimal | 1000 | `~.` | rand | 0.053 |  | 0.022 | 0.05 | 0.95 | ok |
| Fixed:GreedyDOptimal | 50 | `~.` | score | 0.0481 | 0.945 | -0.0037 | 0.1 | 0.9 | ok |
| Fixed:GreedyDOptimal | 200 | `~.` | score | 0.04 | 0.96 | -0.0093 | 0.1 | 0.9 | ok |
| Fixed:GreedyDOptimal | 1000 | `~.` | score | 0.058 | 0.942 | 0.022 | 0.0525 | 0.948 | ok |
| Fixed:GreedyDOptimal | 50 | `~.` | wald | 0.108 | 0.892 | -0.0037 | 0.1 | 0.9 | ok |
| Fixed:GreedyDOptimal | 200 | `~.` | wald | 0.041 | 0.959 | -0.0093 | 0.1 | 0.9 | ok |
| Fixed:GreedyDOptimal | 1000 | `~.` | wald | 0.058 | 0.942 | 0.022 | 0.0525 | 0.948 | ok |
| Fixed:GreedyDOptimal | 50 | `~1` | gradient | 0.122 | 0.878 | -0.011 | 0.1 | 0.9 | ok |
| Fixed:GreedyDOptimal | 200 | `~1` | gradient | 0.115 | 0.885 | -0.015 | 0.1 | 0.9 | ok |
| Fixed:GreedyDOptimal | 1000 | `~1` | gradient | 0.111 | 0.889 | 0.015 | 0.145 | 0.855 | ok |
| Fixed:GreedyDOptimal | 50 | `~1` | lik_ratio | 0.026 | 0.954 | -0.011 | 0.1 | 0.9 | ok |
| Fixed:GreedyDOptimal | 200 | `~1` | lik_ratio | 0.027 | 0.973 | -0.015 | 0.1 | 0.9 | ok |
| Fixed:GreedyDOptimal | 1000 | `~1` | lik_ratio | 0.029 | 0.971 | 0.015 | 0.145 | 0.855 | ok |
| Fixed:GreedyDOptimal | 50 | `~1` | rand | 0.054 |  | -0.011 | 0.05 | 0.95 | ok |
| Fixed:GreedyDOptimal | 200 | `~1` | rand | 0.04 |  | -0.015 | 0.05 | 0.95 | ok |
| Fixed:GreedyDOptimal | 1000 | `~1` | rand | 0.045 |  | 0.015 | 0.05 | 0.95 | ok |
| Fixed:GreedyDOptimal | 50 | `~1` | score | 0.023 | 0.968 | -0.011 | 0.1 | 0.9 | ok |
| Fixed:GreedyDOptimal | 200 | `~1` | score | 0.027 | 0.973 | -0.015 | 0.1 | 0.9 | ok |
| Fixed:GreedyDOptimal | 1000 | `~1` | score | 0.029 | 0.971 | 0.015 | 0.14 | 0.86 | ok |
| Fixed:GreedyDOptimal | 50 | `~1` | wald | 0.043 | 0.957 | -0.011 | 0.1 | 0.9 | ok |
| Fixed:GreedyDOptimal | 200 | `~1` | wald | 0.03 | 0.97 | -0.015 | 0.1 | 0.9 | ok |
| Fixed:GreedyDOptimal | 1000 | `~1` | wald | 0.031 | 0.969 | 0.015 | 0.0525 | 0.948 | ok |
| Fixed:GreedyDOptimal@0.2 | 50 | `~.` | gradient | 0.103 | 0.898 | -0.025 | 0.1 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 200 | `~.` | gradient | 0.05 | 0.95 | -0.04 | 0.1 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 1000 | `~.` | gradient | 0.058 | 0.942 | -0.007 | 0.0625 | 0.938 | ok |
| Fixed:GreedyDOptimal@0.2 | 50 | `~.` | lik_ratio | 0.0351 | 0.884 | -0.025 | 0.1 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 200 | `~.` | lik_ratio | 0.043 | 0.957 | -0.04 | 0.1 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 1000 | `~.` | lik_ratio | 0.06 | 0.94 | -0.007 | 0.0625 | 0.938 | ok |
| Fixed:GreedyDOptimal@0.2 | 50 | `~.` | rand | 0.0461 |  | -0.025 | 0.05 | 0.95 | ok |
| Fixed:GreedyDOptimal@0.2 | 200 | `~.` | rand | 0.046 |  | -0.04 | 0.05 | 0.95 | ok |
| Fixed:GreedyDOptimal@0.2 | 1000 | `~.` | rand | 0.063 |  | -0.007 | 0.05 | 0.95 | ok |
| Fixed:GreedyDOptimal@0.2 | 50 | `~.` | score | 0.0331 | 0.911 | -0.025 | 0.1 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 200 | `~.` | score | 0.044 | 0.956 | -0.04 | 0.1 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 1000 | `~.` | score | 0.061 | 0.939 | -0.007 | 0.0625 | 0.938 | ok |
| Fixed:GreedyDOptimal@0.2 | 50 | `~.` | wald | 0.102 | 0.898 | -0.025 | 0.1 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 200 | `~.` | wald | 0.05 | 0.95 | -0.04 | 0.1 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 1000 | `~.` | wald | 0.063 | 0.937 | -0.007 | 0.0625 | 0.938 | ok |
| Fixed:GreedyDOptimal@0.2 | 50 | `~1` | gradient | 0.132 | 0.868 | -0.15 | 0.165 | 0.835 | ok |
| Fixed:GreedyDOptimal@0.2 | 200 | `~1` | gradient | 0.111 | 0.889 | -0.035 | 0.1 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 1000 | `~1` | gradient | 0.116 | 0.884 | 0.019 | 0.15 | 0.85 | ok |
| Fixed:GreedyDOptimal@0.2 | 50 | `~1` | lik_ratio | 0.044 | 0.902 | -0.15 | 0.1 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 200 | `~1` | lik_ratio | 0.033 | 0.972 | -0.035 | 0.1 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 1000 | `~1` | lik_ratio | 0.03 | 0.97 | 0.019 | 0.15 | 0.85 | ok |
| Fixed:GreedyDOptimal@0.2 | 50 | `~1` | rand | 0.05 |  | -0.15 | 0.05 | 0.95 | ok |
| Fixed:GreedyDOptimal@0.2 | 200 | `~1` | rand | 0.038 |  | -0.035 | 0.05 | 0.95 | ok |
| Fixed:GreedyDOptimal@0.2 | 1000 | `~1` | rand | 0.051 |  | 0.019 | 0.05 | 0.95 | ok |
| Fixed:GreedyDOptimal@0.2 | 50 | `~1` | score | 0.031 | 0.939 | -0.15 | 0.1 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 200 | `~1` | score | 0.033 | 0.967 | -0.035 | 0.1 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 1000 | `~1` | score | 0.029 | 0.971 | 0.019 | 0.155 | 0.845 | ok |
| Fixed:GreedyDOptimal@0.2 | 50 | `~1` | wald | 0.093 | 0.907 | -0.15 | 0.1 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 200 | `~1` | wald | 0.027 | 0.973 | -0.035 | 0.1 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 1000 | `~1` | wald | 0.031 | 0.969 | 0.019 | 0.0625 | 0.938 | ok |
| Fixed:iBCRD | 50 | `~.` | gradient | 0.106 | 0.893 | 0.056 | 0.1 | 0.9 | ok |
| Fixed:iBCRD | 200 | `~.` | gradient | 0.046 | 0.954 | 0.0077 | 0.1 | 0.9 | ok |
| Fixed:iBCRD | 1000 | `~.` | gradient | 0.057 | 0.943 | -0.044 | 0.0525 | 0.948 | ok |
| Fixed:iBCRD | 50 | `~.` | lik_ratio | 0.0421 | 0.937 | 0.056 | 0.1 | 0.9 | ok |
| Fixed:iBCRD | 200 | `~.` | lik_ratio | 0.036 | 0.964 | 0.0077 | 0.1 | 0.9 | ok |
| Fixed:iBCRD | 1000 | `~.` | lik_ratio | 0.052 | 0.948 | -0.044 | 0.0525 | 0.948 | ok |
| Fixed:iBCRD | 50 | `~.` | rand | 0.0471 |  | 0.056 | 0.05 | 0.95 | ok |
| Fixed:iBCRD | 200 | `~.` | rand | 0.033 |  | 0.0077 | 0.05 | 0.95 | ok |
| Fixed:iBCRD | 1000 | `~.` | rand | 0.051 |  | -0.044 | 0.05 | 0.95 | ok |
| Fixed:iBCRD | 50 | `~.` | score | 0.0441 | 0.951 | 0.056 | 0.1 | 0.9 | ok |
| Fixed:iBCRD | 200 | `~.` | score | 0.036 | 0.964 | 0.0077 | 0.1 | 0.9 | ok |
| Fixed:iBCRD | 1000 | `~.` | score | 0.052 | 0.948 | -0.044 | 0.0525 | 0.948 | ok |
| Fixed:iBCRD | 50 | `~.` | wald | 0.092 | 0.908 | 0.056 | 0.1 | 0.9 | ok |
| Fixed:iBCRD | 200 | `~.` | wald | 0.039 | 0.961 | 0.0077 | 0.1 | 0.9 | ok |
| Fixed:iBCRD | 1000 | `~.` | wald | 0.053 | 0.947 | -0.044 | 0.0525 | 0.948 | ok |
| Fixed:iBCRD | 50 | `~1` | gradient | 0.169 | 0.831 | 0.091 | 0.205 | 0.795 | ok |
| Fixed:iBCRD | 200 | `~1` | gradient | 0.155 | 0.845 | -0.012 | 0.19 | 0.81 | ok |
| Fixed:iBCRD | 1000 | `~1` | gradient | 0.163 | 0.837 | -0.011 | 0.2 | 0.8 | ok |
| Fixed:iBCRD | 50 | `~1` | lik_ratio | 0.042 | 0.94 | 0.091 | 0.205 | 0.795 | ok |
| Fixed:iBCRD | 200 | `~1` | lik_ratio | 0.048 | 0.952 | -0.012 | 0.19 | 0.81 | ok |
| Fixed:iBCRD | 1000 | `~1` | lik_ratio | 0.043 | 0.957 | -0.011 | 0.2 | 0.8 | ok |
| Fixed:iBCRD | 50 | `~1` | rand | 0.045 |  | 0.091 | 0.05 | 0.95 | ok |
| Fixed:iBCRD | 200 | `~1` | rand | 0.042 |  | -0.012 | 0.05 | 0.95 | ok |
| Fixed:iBCRD | 1000 | `~1` | rand | 0.046 |  | -0.011 | 0.05 | 0.95 | ok |
| Fixed:iBCRD | 50 | `~1` | score | 0.039 | 0.949 | 0.091 | 0.2 | 0.8 | ok |
| Fixed:iBCRD | 200 | `~1` | score | 0.046 | 0.954 | -0.012 | 0.19 | 0.81 | ok |
| Fixed:iBCRD | 1000 | `~1` | score | 0.043 | 0.957 | -0.011 | 0.2 | 0.8 | ok |
| Fixed:iBCRD | 50 | `~1` | wald | 0.062 | 0.938 | 0.091 | 0.1 | 0.9 | ok |
| Fixed:iBCRD | 200 | `~1` | wald | 0.057 | 0.943 | -0.012 | 0.1 | 0.9 | ok |
| Fixed:iBCRD | 1000 | `~1` | wald | 0.043 | 0.957 | -0.011 | 0.0525 | 0.948 | ok |
| Fixed:iBCRD@0.2 | 50 | `~.` | gradient | 0.112 | 0.888 | 0.016 | 0.1 | 0.9 | ok |
| Fixed:iBCRD@0.2 | 200 | `~.` | gradient | 0.063 | 0.937 | -0.046 | 0.1 | 0.9 | ok |
| Fixed:iBCRD@0.2 | 1000 | `~.` | gradient | 0.042 | 0.958 | -0.023 | 0.0625 | 0.938 | ok |
| Fixed:iBCRD@0.2 | 50 | `~.` | lik_ratio | 0.037 | 0.871 | 0.016 | 0.1 | 0.9 | ok |
| Fixed:iBCRD@0.2 | 200 | `~.` | lik_ratio | 0.054 | 0.947 | -0.046 | 0.1 | 0.9 | ok |
| Fixed:iBCRD@0.2 | 1000 | `~.` | lik_ratio | 0.037 | 0.963 | -0.023 | 0.0625 | 0.938 | ok |
| Fixed:iBCRD@0.2 | 50 | `~.` | rand | 0.0451 |  | 0.016 | 0.05 | 0.95 | ok |
| Fixed:iBCRD@0.2 | 200 | `~.` | rand | 0.045 |  | -0.046 | 0.05 | 0.95 | ok |
| Fixed:iBCRD@0.2 | 1000 | `~.` | rand | 0.044 |  | -0.023 | 0.05 | 0.95 | ok |
| Fixed:iBCRD@0.2 | 50 | `~.` | score | 0.038 | 0.893 | 0.016 | 0.1 | 0.9 | ok |
| Fixed:iBCRD@0.2 | 200 | `~.` | score | 0.049 | 0.951 | -0.046 | 0.1 | 0.9 | ok |
| Fixed:iBCRD@0.2 | 1000 | `~.` | score | 0.039 | 0.961 | -0.023 | 0.0625 | 0.938 | ok |
| Fixed:iBCRD@0.2 | 50 | `~.` | wald | 0.113 | 0.887 | 0.016 | 0.1 | 0.9 | ok |
| Fixed:iBCRD@0.2 | 200 | `~.` | wald | 0.07 | 0.93 | -0.046 | 0.1 | 0.9 | ok |
| Fixed:iBCRD@0.2 | 1000 | `~.` | wald | 0.04 | 0.96 | -0.023 | 0.0625 | 0.938 | ok |
| Fixed:iBCRD@0.2 | 50 | `~1` | gradient | 0.149 | 0.851 | -0.093 | 0.185 | 0.815 | ok |
| Fixed:iBCRD@0.2 | 200 | `~1` | gradient | 0.161 | 0.839 | -0.066 | 0.2 | 0.8 | ok |
| Fixed:iBCRD@0.2 | 1000 | `~1` | gradient | 0.176 | 0.824 | 0.024 | 0.215 | 0.785 | ok |
| Fixed:iBCRD@0.2 | 50 | `~1` | lik_ratio | 0.046 | 0.903 | -0.093 | 0.18 | 0.82 | ok |
| Fixed:iBCRD@0.2 | 200 | `~1` | lik_ratio | 0.064 | 0.942 | -0.066 | 0.195 | 0.805 | ok |
| Fixed:iBCRD@0.2 | 1000 | `~1` | lik_ratio | 0.053 | 0.947 | 0.024 | 0.215 | 0.785 | ok |
| Fixed:iBCRD@0.2 | 50 | `~1` | rand | 0.039 |  | -0.093 | 0.05 | 0.95 | ok |
| Fixed:iBCRD@0.2 | 200 | `~1` | rand | 0.044 |  | -0.066 | 0.05 | 0.95 | ok |
| Fixed:iBCRD@0.2 | 1000 | `~1` | rand | 0.049 |  | 0.024 | 0.05 | 0.95 | ok |
| Fixed:iBCRD@0.2 | 50 | `~1` | score | 0.031 | 0.942 | -0.093 | 0.18 | 0.82 | ok |
| Fixed:iBCRD@0.2 | 200 | `~1` | score | 0.06 | 0.94 | -0.066 | 0.19 | 0.81 | ok |
| Fixed:iBCRD@0.2 | 1000 | `~1` | score | 0.053 | 0.947 | 0.024 | 0.215 | 0.785 | ok |
| Fixed:iBCRD@0.2 | 50 | `~1` | wald | 0.084 | 0.916 | -0.093 | 0.1 | 0.9 | ok |
| Fixed:iBCRD@0.2 | 200 | `~1` | wald | 0.062 | 0.938 | -0.066 | 0.1 | 0.9 | ok |
| Fixed:iBCRD@0.2 | 1000 | `~1` | wald | 0.052 | 0.948 | 0.024 | 0.0625 | 0.938 | ok |
| Fixed:MatchingGreedyPairSwitching | 50 | `~.` | gradient | 0.13 | 0.869 | -0.035 | 0.1 | 0.9 | ok |
| Fixed:MatchingGreedyPairSwitching | 200 | `~.` | gradient | 0.045 | 0.955 | -0.0031 | 0.1 | 0.9 | ok |
| Fixed:MatchingGreedyPairSwitching | 1000 | `~.` | gradient | 0.042 | 0.958 | 0.011 | 0.0525 | 0.948 | ok |
| Fixed:MatchingGreedyPairSwitching | 50 | `~.` | lik_ratio | 0.0611 | 0.92 | -0.035 | 0.1 | 0.9 | ok |
| Fixed:MatchingGreedyPairSwitching | 200 | `~.` | lik_ratio | 0.04 | 0.96 | -0.0031 | 0.1 | 0.9 | ok |
| Fixed:MatchingGreedyPairSwitching | 1000 | `~.` | lik_ratio | 0.04 | 0.96 | 0.011 | 0.0525 | 0.948 | ok |
| Fixed:MatchingGreedyPairSwitching | 50 | `~.` | rand | 0.041 |  | -0.035 | 0.05 | 0.95 | ok |
| Fixed:MatchingGreedyPairSwitching | 200 | `~.` | rand | 0.045 |  | -0.0031 | 0.05 | 0.95 | ok |
| Fixed:MatchingGreedyPairSwitching | 1000 | `~.` | rand | 0.04 |  | 0.011 | 0.05 | 0.95 | ok |
| Fixed:MatchingGreedyPairSwitching | 50 | `~.` | score | 0.0651 | 0.933 | -0.035 | 0.1 | 0.9 | ok |
| Fixed:MatchingGreedyPairSwitching | 200 | `~.` | score | 0.039 | 0.961 | -0.0031 | 0.1 | 0.9 | ok |
| Fixed:MatchingGreedyPairSwitching | 1000 | `~.` | score | 0.04 | 0.96 | 0.011 | 0.0525 | 0.948 | ok |
| Fixed:MatchingGreedyPairSwitching | 50 | `~.` | wald | 0.115 | 0.885 | -0.035 | 0.1 | 0.9 | ok |
| Fixed:MatchingGreedyPairSwitching | 200 | `~.` | wald | 0.043 | 0.957 | -0.0031 | 0.1 | 0.9 | ok |
| Fixed:MatchingGreedyPairSwitching | 1000 | `~.` | wald | 0.041 | 0.959 | 0.011 | 0.0525 | 0.948 | ok |
| Fixed:MatchingGreedyPairSwitching | 50 | `~1` | gradient | 0.117 | 0.883 | -0.052 | 0.1 | 0.9 | ok |
| Fixed:MatchingGreedyPairSwitching | 200 | `~1` | gradient | 0.098 | 0.902 | -0.026 | 0.1 | 0.9 | ok |
| Fixed:MatchingGreedyPairSwitching | 1000 | `~1` | gradient | 0.077 | 0.923 | 0.0022 | 0.0525 | 0.948 | ok |
| Fixed:MatchingGreedyPairSwitching | 50 | `~1` | lik_ratio | 0.021 | 0.969 | -0.052 | 0.1 | 0.9 | ok |
| Fixed:MatchingGreedyPairSwitching | 200 | `~1` | lik_ratio | 0.012 | 0.988 | -0.026 | 0.1 | 0.9 | ok |
| Fixed:MatchingGreedyPairSwitching | 1000 | `~1` | lik_ratio | 0.013 | 0.987 | 0.0022 | 0.0525 | 0.948 | ok |
| Fixed:MatchingGreedyPairSwitching | 50 | `~1` | rand | 0.043 |  | -0.052 | 0.05 | 0.95 | ok |
| Fixed:MatchingGreedyPairSwitching | 200 | `~1` | rand | 0.039 |  | -0.026 | 0.05 | 0.95 | ok |
| Fixed:MatchingGreedyPairSwitching | 1000 | `~1` | rand | 0.034 |  | 0.0022 | 0.05 | 0.95 | ok |
| Fixed:MatchingGreedyPairSwitching | 50 | `~1` | score | 0.021 | 0.974 | -0.052 | 0.1 | 0.9 | ok |
| Fixed:MatchingGreedyPairSwitching | 200 | `~1` | score | 0.011 | 0.989 | -0.026 | 0.1 | 0.9 | ok |
| Fixed:MatchingGreedyPairSwitching | 1000 | `~1` | score | 0.013 | 0.987 | 0.0022 | 0.0525 | 0.948 | ok |
| Fixed:MatchingGreedyPairSwitching | 50 | `~1` | wald | 0.039 | 0.961 | -0.052 | 0.1 | 0.9 | ok |
| Fixed:MatchingGreedyPairSwitching | 200 | `~1` | wald | 0.015 | 0.985 | -0.026 | 0.1 | 0.9 | ok |
| Fixed:MatchingGreedyPairSwitching | 1000 | `~1` | wald | 0.013 | 0.987 | 0.0022 | 0.0525 | 0.948 | ok |
| Fixed:Optimal | 50 | `~.` | gradient | 0.122 | 0.88 | 0.038 | 0.1 | 0.9 | ok |
| Fixed:Optimal | 200 | `~.` | gradient | 0.051 | 0.949 | -0.033 | 0.1 | 0.9 | ok |
| Fixed:Optimal | 1000 | `~.` | gradient | 0.055 | 0.945 | 0.0085 | 0.0525 | 0.948 | ok |
| Fixed:Optimal | 50 | `~.` | lik_ratio | 0.0411 | 0.93 | 0.038 | 0.1 | 0.9 | ok |
| Fixed:Optimal | 200 | `~.` | lik_ratio | 0.043 | 0.957 | -0.033 | 0.1 | 0.9 | ok |
| Fixed:Optimal | 1000 | `~.` | lik_ratio | 0.057 | 0.943 | 0.0085 | 0.0525 | 0.948 | ok |
| Fixed:Optimal | 50 | `~.` | score | 0.0491 | 0.946 | 0.038 | 0.1 | 0.9 | ok |
| Fixed:Optimal | 200 | `~.` | score | 0.042 | 0.958 | -0.033 | 0.1 | 0.9 | ok |
| Fixed:Optimal | 1000 | `~.` | score | 0.057 | 0.943 | 0.0085 | 0.0525 | 0.948 | ok |
| Fixed:Optimal | 50 | `~.` | wald | 0.109 | 0.891 | 0.038 | 0.1 | 0.9 | ok |
| Fixed:Optimal | 200 | `~.` | wald | 0.049 | 0.951 | -0.033 | 0.1 | 0.9 | ok |
| Fixed:Optimal | 1000 | `~.` | wald | 0.057 | 0.943 | 0.0085 | 0.0525 | 0.948 | ok |
| Fixed:Optimal | 50 | `~1` | gradient | 0.118 | 0.882 | 0.075 | 0.1 | 0.9 | ok |
| Fixed:Optimal | 200 | `~1` | gradient | 0.135 | 0.865 | -0.018 | 0.1 | 0.9 | ok |
| Fixed:Optimal | 1000 | `~1` | gradient | 0.125 | 0.875 | 0.025 | 0.145 | 0.855 | ok |
| Fixed:Optimal | 50 | `~1` | lik_ratio | 0.017 | 0.967 | 0.075 | 0.1 | 0.9 | ok |
| Fixed:Optimal | 200 | `~1` | lik_ratio | 0.029 | 0.971 | -0.018 | 0.1 | 0.9 | ok |
| Fixed:Optimal | 1000 | `~1` | lik_ratio | 0.036 | 0.964 | 0.025 | 0.145 | 0.855 | ok |
| Fixed:Optimal | 50 | `~1` | score | 0.017 | 0.973 | 0.075 | 0.1 | 0.9 | ok |
| Fixed:Optimal | 200 | `~1` | score | 0.028 | 0.972 | -0.018 | 0.1 | 0.9 | ok |
| Fixed:Optimal | 1000 | `~1` | score | 0.036 | 0.964 | 0.025 | 0.145 | 0.855 | ok |
| Fixed:Optimal | 50 | `~1` | wald | 0.036 | 0.964 | 0.075 | 0.1 | 0.9 | ok |
| Fixed:Optimal | 200 | `~1` | wald | 0.037 | 0.963 | -0.018 | 0.1 | 0.9 | ok |
| Fixed:Optimal | 1000 | `~1` | wald | 0.038 | 0.962 | 0.025 | 0.0525 | 0.948 | ok |
| Fixed:Optimal@0.2 | 50 | `~.` | gradient | 0.119 | 0.881 | 0.019 | 0.1 | 0.9 | ok |
| Fixed:Optimal@0.2 | 200 | `~.` | gradient | 0.071 | 0.929 | -0.04 | 0.1 | 0.9 | ok |
| Fixed:Optimal@0.2 | 1000 | `~.` | gradient | 0.046 | 0.954 | -0.014 | 0.0625 | 0.938 | ok |
| Fixed:Optimal@0.2 | 50 | `~.` | lik_ratio | 0.0462 | 0.866 | 0.019 | 0.1 | 0.9 | ok |
| Fixed:Optimal@0.2 | 200 | `~.` | lik_ratio | 0.057 | 0.943 | -0.04 | 0.1 | 0.9 | ok |
| Fixed:Optimal@0.2 | 1000 | `~.` | lik_ratio | 0.043 | 0.957 | -0.014 | 0.0625 | 0.938 | ok |
| Fixed:Optimal@0.2 | 50 | `~.` | score | 0.0482 | 0.895 | 0.019 | 0.1 | 0.9 | ok |
| Fixed:Optimal@0.2 | 200 | `~.` | score | 0.055 | 0.945 | -0.04 | 0.1 | 0.9 | ok |
| Fixed:Optimal@0.2 | 1000 | `~.` | score | 0.046 | 0.954 | -0.014 | 0.0625 | 0.938 | ok |
| Fixed:Optimal@0.2 | 50 | `~.` | wald | 0.123 | 0.877 | 0.019 | 0.1 | 0.9 | ok |
| Fixed:Optimal@0.2 | 200 | `~.` | wald | 0.073 | 0.927 | -0.04 | 0.1 | 0.9 | ok |
| Fixed:Optimal@0.2 | 1000 | `~.` | wald | 0.046 | 0.954 | -0.014 | 0.0625 | 0.938 | ok |
| Fixed:Optimal@0.2 | 50 | `~1` | gradient | 0.134 | 0.866 | -0.18 | 0.17 | 0.83 | ok |
| Fixed:Optimal@0.2 | 200 | `~1` | gradient | 0.142 | 0.858 | -0.12 | 0.1 | 0.9 | ok |
| Fixed:Optimal@0.2 | 1000 | `~1` | gradient | 0.118 | 0.882 | -0.058 | 0.16 | 0.84 | ok |
| Fixed:Optimal@0.2 | 50 | `~1` | lik_ratio | 0.049 | 0.899 | -0.18 | 0.1 | 0.9 | ok |
| Fixed:Optimal@0.2 | 200 | `~1` | lik_ratio | 0.046 | 0.959 | -0.12 | 0.1 | 0.9 | ok |
| Fixed:Optimal@0.2 | 1000 | `~1` | lik_ratio | 0.041 | 0.959 | -0.058 | 0.16 | 0.84 | ok |
| Fixed:Optimal@0.2 | 50 | `~1` | score | 0.028 | 0.951 | -0.18 | 0.1 | 0.9 | ok |
| Fixed:Optimal@0.2 | 200 | `~1` | score | 0.037 | 0.963 | -0.12 | 0.1 | 0.9 | ok |
| Fixed:Optimal@0.2 | 1000 | `~1` | score | 0.04 | 0.96 | -0.058 | 0.155 | 0.845 | ok |
| Fixed:Optimal@0.2 | 50 | `~1` | wald | 0.088 | 0.912 | -0.18 | 0.1 | 0.9 | ok |
| Fixed:Optimal@0.2 | 200 | `~1` | wald | 0.051 | 0.949 | -0.12 | 0.1 | 0.9 | ok |
| Fixed:Optimal@0.2 | 1000 | `~1` | wald | 0.037 | 0.963 | -0.058 | 0.0625 | 0.938 | ok |
| Fixed:OptimalBlocks | 50 | `~.` | gradient | 0.109 | 0.892 | -0.0095 | 0.1 | 0.9 | ok |
| Fixed:OptimalBlocks | 200 | `~.` | gradient | 0.047 | 0.953 | 0.033 | 0.1 | 0.9 | ok |
| Fixed:OptimalBlocks | 1000 | `~.` | gradient | 0.05 | 0.95 | -0.014 | 0.0525 | 0.948 | ok |
| Fixed:OptimalBlocks | 50 | `~.` | lik_ratio | 0.047 | 0.929 | -0.0095 | 0.1 | 0.9 | ok |
| Fixed:OptimalBlocks | 200 | `~.` | lik_ratio | 0.04 | 0.96 | 0.033 | 0.1 | 0.9 | ok |
| Fixed:OptimalBlocks | 1000 | `~.` | lik_ratio | 0.049 | 0.951 | -0.014 | 0.0525 | 0.948 | ok |
| Fixed:OptimalBlocks | 50 | `~.` | rand | 0.0411 |  | -0.0095 | 0.05 | 0.95 | ok |
| Fixed:OptimalBlocks | 200 | `~.` | rand | 0.04 |  | 0.033 | 0.05 | 0.95 | ok |
| Fixed:OptimalBlocks | 1000 | `~.` | rand | 0.045 |  | -0.014 | 0.05 | 0.95 | ok |
| Fixed:OptimalBlocks | 50 | `~.` | score | 0.051 | 0.946 | -0.0095 | 0.1 | 0.9 | ok |
| Fixed:OptimalBlocks | 200 | `~.` | score | 0.041 | 0.959 | 0.033 | 0.1 | 0.9 | ok |
| Fixed:OptimalBlocks | 1000 | `~.` | score | 0.05 | 0.95 | -0.014 | 0.0525 | 0.948 | ok |
| Fixed:OptimalBlocks | 50 | `~.` | wald | 0.0987 | 0.901 | -0.0095 | 0.1 | 0.9 | ok |
| Fixed:OptimalBlocks | 200 | `~.` | wald | 0.046 | 0.954 | 0.033 | 0.1 | 0.9 | ok |
| Fixed:OptimalBlocks | 1000 | `~.` | wald | 0.051 | 0.949 | -0.014 | 0.0525 | 0.948 | ok |
| Fixed:OptimalBlocks | 50 | `~1` | gradient | 0.139 | 0.861 | -0.02 | 0.21 | 0.79 | ok |
| Fixed:OptimalBlocks | 200 | `~1` | gradient | 0.131 | 0.869 | -0.01 | 0.15 | 0.85 | ok |
| Fixed:OptimalBlocks | 1000 | `~1` | gradient | 0.129 | 0.871 | -0.022 | 0.155 | 0.845 | ok |
| Fixed:OptimalBlocks | 50 | `~1` | lik_ratio | 0.029 | 0.955 | -0.02 | 0.205 | 0.795 | ok |
| Fixed:OptimalBlocks | 200 | `~1` | lik_ratio | 0.036 | 0.964 | -0.01 | 0.15 | 0.85 | ok |
| Fixed:OptimalBlocks | 1000 | `~1` | lik_ratio | 0.034 | 0.966 | -0.022 | 0.155 | 0.845 | ok |
| Fixed:OptimalBlocks | 50 | `~1` | rand | 0.038 |  | -0.02 | 0.05 | 0.95 | ok |
| Fixed:OptimalBlocks | 200 | `~1` | rand | 0.049 |  | -0.01 | 0.05 | 0.95 | ok |
| Fixed:OptimalBlocks | 1000 | `~1` | rand | 0.05 |  | -0.022 | 0.05 | 0.95 | ok |
| Fixed:OptimalBlocks | 50 | `~1` | score | 0.029 | 0.964 | -0.02 | 0.2 | 0.8 | ok |
| Fixed:OptimalBlocks | 200 | `~1` | score | 0.034 | 0.966 | -0.01 | 0.1 | 0.9 | ok |
| Fixed:OptimalBlocks | 1000 | `~1` | score | 0.034 | 0.966 | -0.022 | 0.155 | 0.845 | ok |
| Fixed:OptimalBlocks | 50 | `~1` | wald | 0.051 | 0.949 | -0.02 | 0.1 | 0.9 | ok |
| Fixed:OptimalBlocks | 200 | `~1` | wald | 0.043 | 0.957 | -0.01 | 0.1 | 0.9 | ok |
| Fixed:OptimalBlocks | 1000 | `~1` | wald | 0.033 | 0.967 | -0.022 | 0.0525 | 0.948 | ok |
| Fixed:OptimalBlocks@0.2 | 50 | `~.` | gradient | 0.124 | 0.874 | 0.061 | 0.1 | 0.9 | ok |
| Fixed:OptimalBlocks@0.2 | 200 | `~.` | gradient | 0.056 | 0.944 | -0.004 | 0.1 | 0.9 | ok |
| Fixed:OptimalBlocks@0.2 | 1000 | `~.` | gradient | 0.048 | 0.952 | 0.038 | 0.0625 | 0.938 | ok |
| Fixed:OptimalBlocks@0.2 | 50 | `~.` | lik_ratio | 0.04 | 0.864 | 0.061 | 0.1 | 0.9 | ok |
| Fixed:OptimalBlocks@0.2 | 200 | `~.` | lik_ratio | 0.041 | 0.96 | -0.004 | 0.1 | 0.9 | ok |
| Fixed:OptimalBlocks@0.2 | 1000 | `~.` | lik_ratio | 0.047 | 0.953 | 0.038 | 0.0625 | 0.938 | ok |
| Fixed:OptimalBlocks@0.2 | 50 | `~.` | rand | 0.0581 |  | 0.061 | 0.05 | 0.95 | ok |
| Fixed:OptimalBlocks@0.2 | 200 | `~.` | rand | 0.05 |  | -0.004 | 0.05 | 0.95 | ok |
| Fixed:OptimalBlocks@0.2 | 1000 | `~.` | rand | 0.044 |  | 0.038 | 0.05 | 0.95 | ok |
| Fixed:OptimalBlocks@0.2 | 50 | `~.` | score | 0.037 | 0.897 | 0.061 | 0.1 | 0.9 | ok |
| Fixed:OptimalBlocks@0.2 | 200 | `~.` | score | 0.04 | 0.961 | -0.004 | 0.1 | 0.9 | ok |
| Fixed:OptimalBlocks@0.2 | 1000 | `~.` | score | 0.046 | 0.954 | 0.038 | 0.0625 | 0.938 | ok |
| Fixed:OptimalBlocks@0.2 | 50 | `~.` | wald | 0.121 | 0.879 | 0.061 | 0.1 | 0.9 | ok |
| Fixed:OptimalBlocks@0.2 | 200 | `~.` | wald | 0.057 | 0.943 | -0.004 | 0.1 | 0.9 | ok |
| Fixed:OptimalBlocks@0.2 | 1000 | `~.` | wald | 0.049 | 0.951 | 0.038 | 0.0625 | 0.938 | ok |
| Fixed:OptimalBlocks@0.2 | 50 | `~1` | gradient | 0.163 | 0.838 | -0.095 | 0.1 | 0.9 | **FAIL** |
| Fixed:OptimalBlocks@0.2 | 200 | `~1` | gradient | 0.139 | 0.861 | -0.082 | 0.1 | 0.9 | ok |
| Fixed:OptimalBlocks@0.2 | 1000 | `~1` | gradient | 0.127 | 0.873 | -0.013 | 0.165 | 0.835 | ok |
| Fixed:OptimalBlocks@0.2 | 50 | `~1` | lik_ratio | 0.043 | 0.896 | -0.095 | 0.1 | 0.9 | ok |
| Fixed:OptimalBlocks@0.2 | 200 | `~1` | lik_ratio | 0.048 | 0.956 | -0.082 | 0.1 | 0.9 | ok |
| Fixed:OptimalBlocks@0.2 | 1000 | `~1` | lik_ratio | 0.03 | 0.97 | -0.013 | 0.165 | 0.835 | ok |
| Fixed:OptimalBlocks@0.2 | 50 | `~1` | rand | 0.052 |  | -0.095 | 0.05 | 0.95 | ok |
| Fixed:OptimalBlocks@0.2 | 200 | `~1` | rand | 0.048 |  | -0.082 | 0.05 | 0.95 | ok |
| Fixed:OptimalBlocks@0.2 | 1000 | `~1` | rand | 0.039 |  | -0.013 | 0.05 | 0.95 | ok |
| Fixed:OptimalBlocks@0.2 | 50 | `~1` | score | 0.033 | 0.937 | -0.095 | 0.1 | 0.9 | ok |
| Fixed:OptimalBlocks@0.2 | 200 | `~1` | score | 0.038 | 0.962 | -0.082 | 0.1 | 0.9 | ok |
| Fixed:OptimalBlocks@0.2 | 1000 | `~1` | score | 0.03 | 0.97 | -0.013 | 0.165 | 0.835 | ok |
| Fixed:OptimalBlocks@0.2 | 50 | `~1` | wald | 0.091 | 0.909 | -0.095 | 0.1 | 0.9 | ok |
| Fixed:OptimalBlocks@0.2 | 200 | `~1` | wald | 0.044 | 0.956 | -0.082 | 0.1 | 0.9 | ok |
| Fixed:OptimalBlocks@0.2 | 1000 | `~1` | wald | 0.027 | 0.973 | -0.013 | 0.0625 | 0.938 | ok |
| Fixed:Rerandomization | 50 | `~.` | gradient | 0.128 | 0.872 | -0.021 | 0.1 | 0.9 | ok |
| Fixed:Rerandomization | 200 | `~.` | gradient | 0.059 | 0.941 | 0.016 | 0.1 | 0.9 | ok |
| Fixed:Rerandomization | 1000 | `~.` | gradient | 0.053 | 0.947 | 0.025 | 0.0525 | 0.948 | ok |
| Fixed:Rerandomization | 50 | `~.` | lik_ratio | 0.053 | 0.927 | -0.021 | 0.1 | 0.9 | ok |
| Fixed:Rerandomization | 200 | `~.` | lik_ratio | 0.053 | 0.948 | 0.016 | 0.1 | 0.9 | ok |
| Fixed:Rerandomization | 1000 | `~.` | lik_ratio | 0.053 | 0.947 | 0.025 | 0.0525 | 0.948 | ok |
| Fixed:Rerandomization | 50 | `~.` | rand | 0.0601 |  | -0.021 | 0.05 | 0.95 | ok |
| Fixed:Rerandomization | 200 | `~.` | rand | 0.054 |  | 0.016 | 0.05 | 0.95 | ok |
| Fixed:Rerandomization | 1000 | `~.` | rand | 0.051 |  | 0.025 | 0.05 | 0.95 | ok |
| Fixed:Rerandomization | 50 | `~.` | score | 0.059 | 0.943 | -0.021 | 0.1 | 0.9 | ok |
| Fixed:Rerandomization | 200 | `~.` | score | 0.053 | 0.948 | 0.016 | 0.1 | 0.9 | ok |
| Fixed:Rerandomization | 1000 | `~.` | score | 0.054 | 0.946 | 0.025 | 0.0525 | 0.948 | ok |
| Fixed:Rerandomization | 50 | `~.` | wald | 0.115 | 0.885 | -0.021 | 0.1 | 0.9 | ok |
| Fixed:Rerandomization | 200 | `~.` | wald | 0.058 | 0.942 | 0.016 | 0.1 | 0.9 | ok |
| Fixed:Rerandomization | 1000 | `~.` | wald | 0.055 | 0.945 | 0.025 | 0.0525 | 0.948 | ok |
| Fixed:Rerandomization | 50 | `~1` | gradient | 0.123 | 0.877 | 0.021 | 0.205 | 0.795 | ok |
| Fixed:Rerandomization | 200 | `~1` | gradient | 0.143 | 0.857 | -0.035 | 0.21 | 0.79 | ok |
| Fixed:Rerandomization | 1000 | `~1` | gradient | 0.133 | 0.867 | -0.009 | 0.205 | 0.795 | ok |
| Fixed:Rerandomization | 50 | `~1` | lik_ratio | 0.028 | 0.959 | 0.021 | 0.2 | 0.8 | ok |
| Fixed:Rerandomization | 200 | `~1` | lik_ratio | 0.036 | 0.964 | -0.035 | 0.21 | 0.79 | ok |
| Fixed:Rerandomization | 1000 | `~1` | lik_ratio | 0.039 | 0.961 | -0.009 | 0.205 | 0.795 | ok |
| Fixed:Rerandomization | 50 | `~1` | rand | 0.046 |  | 0.021 | 0.05 | 0.95 | ok |
| Fixed:Rerandomization | 200 | `~1` | rand | 0.051 |  | -0.035 | 0.05 | 0.95 | ok |
| Fixed:Rerandomization | 1000 | `~1` | rand | 0.056 |  | -0.009 | 0.05 | 0.95 | ok |
| Fixed:Rerandomization | 50 | `~1` | score | 0.027 | 0.965 | 0.021 | 0.195 | 0.805 | ok |
| Fixed:Rerandomization | 200 | `~1` | score | 0.035 | 0.965 | -0.035 | 0.21 | 0.79 | ok |
| Fixed:Rerandomization | 1000 | `~1` | score | 0.039 | 0.961 | -0.009 | 0.205 | 0.795 | ok |
| Fixed:Rerandomization | 50 | `~1` | wald | 0.045 | 0.955 | 0.021 | 0.1 | 0.9 | ok |
| Fixed:Rerandomization | 200 | `~1` | wald | 0.043 | 0.957 | -0.035 | 0.1 | 0.9 | ok |
| Fixed:Rerandomization | 1000 | `~1` | wald | 0.04 | 0.96 | -0.009 | 0.0525 | 0.948 | ok |
| Fixed:Rerandomization@0.2 | 50 | `~.` | gradient | 0.116 | 0.885 | -0.038 | 0.1 | 0.9 | ok |
| Fixed:Rerandomization@0.2 | 200 | `~.` | gradient | 0.053 | 0.947 | -0.051 | 0.1 | 0.9 | ok |
| Fixed:Rerandomization@0.2 | 1000 | `~.` | gradient | 0.053 | 0.947 | 0.025 | 0.0625 | 0.938 | ok |
| Fixed:Rerandomization@0.2 | 50 | `~.` | lik_ratio | 0.0491 | 0.876 | -0.038 | 0.1 | 0.9 | ok |
| Fixed:Rerandomization@0.2 | 200 | `~.` | lik_ratio | 0.043 | 0.957 | -0.051 | 0.1 | 0.9 | ok |
| Fixed:Rerandomization@0.2 | 1000 | `~.` | lik_ratio | 0.051 | 0.949 | 0.025 | 0.0625 | 0.938 | ok |
| Fixed:Rerandomization@0.2 | 50 | `~.` | rand | 0.0461 |  | -0.038 | 0.05 | 0.95 | ok |
| Fixed:Rerandomization@0.2 | 200 | `~.` | rand | 0.048 |  | -0.051 | 0.05 | 0.95 | ok |
| Fixed:Rerandomization@0.2 | 1000 | `~.` | rand | 0.056 |  | 0.025 | 0.05 | 0.95 | ok |
| Fixed:Rerandomization@0.2 | 50 | `~.` | score | 0.0421 | 0.904 | -0.038 | 0.1 | 0.9 | ok |
| Fixed:Rerandomization@0.2 | 200 | `~.` | score | 0.045 | 0.955 | -0.051 | 0.1 | 0.9 | ok |
| Fixed:Rerandomization@0.2 | 1000 | `~.` | score | 0.051 | 0.949 | 0.025 | 0.0625 | 0.938 | ok |
| Fixed:Rerandomization@0.2 | 50 | `~.` | wald | 0.115 | 0.885 | -0.038 | 0.1 | 0.9 | ok |
| Fixed:Rerandomization@0.2 | 200 | `~.` | wald | 0.059 | 0.941 | -0.051 | 0.1 | 0.9 | ok |
| Fixed:Rerandomization@0.2 | 1000 | `~.` | wald | 0.054 | 0.946 | 0.025 | 0.0625 | 0.938 | ok |
| Fixed:Rerandomization@0.2 | 50 | `~1` | gradient | 0.137 | 0.863 | -0.18 | 0.2 | 0.8 | ok |
| Fixed:Rerandomization@0.2 | 200 | `~1` | gradient | 0.144 | 0.856 | -0.077 | 0.19 | 0.81 | ok |
| Fixed:Rerandomization@0.2 | 1000 | `~1` | gradient | 0.15 | 0.85 | -0.017 | 0.185 | 0.815 | ok |
| Fixed:Rerandomization@0.2 | 50 | `~1` | lik_ratio | 0.053 | 0.896 | -0.18 | 0.2 | 0.8 | ok |
| Fixed:Rerandomization@0.2 | 200 | `~1` | lik_ratio | 0.037 | 0.968 | -0.077 | 0.18 | 0.82 | ok |
| Fixed:Rerandomization@0.2 | 1000 | `~1` | lik_ratio | 0.037 | 0.963 | -0.017 | 0.19 | 0.81 | ok |
| Fixed:Rerandomization@0.2 | 50 | `~1` | rand | 0.044 |  | -0.18 | 0.05 | 0.95 | ok |
| Fixed:Rerandomization@0.2 | 200 | `~1` | rand | 0.048 |  | -0.077 | 0.05 | 0.95 | ok |
| Fixed:Rerandomization@0.2 | 1000 | `~1` | rand | 0.055 |  | -0.017 | 0.05 | 0.95 | ok |
| Fixed:Rerandomization@0.2 | 50 | `~1` | score | 0.029 | 0.941 | -0.18 | 0.195 | 0.805 | ok |
| Fixed:Rerandomization@0.2 | 200 | `~1` | score | 0.033 | 0.967 | -0.077 | 0.185 | 0.815 | ok |
| Fixed:Rerandomization@0.2 | 1000 | `~1` | score | 0.038 | 0.962 | -0.017 | 0.19 | 0.81 | ok |
| Fixed:Rerandomization@0.2 | 50 | `~1` | wald | 0.09 | 0.91 | -0.18 | 0.1 | 0.9 | ok |
| Fixed:Rerandomization@0.2 | 200 | `~1` | wald | 0.041 | 0.959 | -0.077 | 0.1 | 0.9 | ok |
| Fixed:Rerandomization@0.2 | 1000 | `~1` | wald | 0.038 | 0.962 | -0.017 | 0.0625 | 0.938 | ok |
| SeqOneByOne:Atkinson | 50 | `~.` | gradient | 0.113 | 0.886 | 0.031 | 0.1 | 0.9 | ok |
| SeqOneByOne:Atkinson | 200 | `~.` | gradient | 0.045 | 0.955 | -0.048 | 0.1 | 0.9 | ok |
| SeqOneByOne:Atkinson | 1000 | `~.` | gradient | 0.048 | 0.952 | 0.014 | 0.0525 | 0.948 | ok |
| SeqOneByOne:Atkinson | 50 | `~.` | lik_ratio | 0.04 | 0.934 | 0.031 | 0.1 | 0.9 | ok |
| SeqOneByOne:Atkinson | 200 | `~.` | lik_ratio | 0.041 | 0.959 | -0.048 | 0.1 | 0.9 | ok |
| SeqOneByOne:Atkinson | 1000 | `~.` | lik_ratio | 0.047 | 0.953 | 0.014 | 0.0525 | 0.948 | ok |
| SeqOneByOne:Atkinson | 50 | `~.` | rand | 0.0501 |  | 0.031 | 0.05 | 0.95 | ok |
| SeqOneByOne:Atkinson | 200 | `~.` | rand | 0.052 |  | -0.048 | 0.05 | 0.95 | ok |
| SeqOneByOne:Atkinson | 1000 | `~.` | rand | 0.05 |  | 0.014 | 0.05 | 0.95 | ok |
| SeqOneByOne:Atkinson | 50 | `~.` | score | 0.042 | 0.946 | 0.031 | 0.1 | 0.9 | ok |
| SeqOneByOne:Atkinson | 200 | `~.` | score | 0.04 | 0.96 | -0.048 | 0.1 | 0.9 | ok |
| SeqOneByOne:Atkinson | 1000 | `~.` | score | 0.047 | 0.953 | 0.014 | 0.0525 | 0.948 | ok |
| SeqOneByOne:Atkinson | 50 | `~.` | wald | 0.0965 | 0.903 | 0.031 | 0.1 | 0.9 | ok |
| SeqOneByOne:Atkinson | 200 | `~.` | wald | 0.046 | 0.954 | -0.048 | 0.1 | 0.9 | ok |
| SeqOneByOne:Atkinson | 1000 | `~.` | wald | 0.048 | 0.952 | 0.014 | 0.0525 | 0.948 | ok |
| SeqOneByOne:Atkinson | 50 | `~1` | gradient | 0.147 | 0.853 | 0.036 | 0.1 | 0.9 | ok |
| SeqOneByOne:Atkinson | 200 | `~1` | gradient | 0.103 | 0.897 | -0.03 | 0.1 | 0.9 | ok |
| SeqOneByOne:Atkinson | 1000 | `~1` | gradient | 0.116 | 0.884 | 0.042 | 0.15 | 0.85 | ok |
| SeqOneByOne:Atkinson | 50 | `~1` | lik_ratio | 0.027 | 0.952 | 0.036 | 0.1 | 0.9 | ok |
| SeqOneByOne:Atkinson | 200 | `~1` | lik_ratio | 0.029 | 0.971 | -0.03 | 0.1 | 0.9 | ok |
| SeqOneByOne:Atkinson | 1000 | `~1` | lik_ratio | 0.026 | 0.974 | 0.042 | 0.15 | 0.85 | ok |
| SeqOneByOne:Atkinson | 50 | `~1` | rand | 0.061 |  | 0.036 | 0.05 | 0.95 | ok |
| SeqOneByOne:Atkinson | 200 | `~1` | rand | 0.039 |  | -0.03 | 0.05 | 0.95 | ok |
| SeqOneByOne:Atkinson | 1000 | `~1` | rand | 0.041 |  | 0.042 | 0.05 | 0.95 | ok |
| SeqOneByOne:Atkinson | 50 | `~1` | score | 0.026 | 0.963 | 0.036 | 0.1 | 0.9 | ok |
| SeqOneByOne:Atkinson | 200 | `~1` | score | 0.029 | 0.971 | -0.03 | 0.1 | 0.9 | ok |
| SeqOneByOne:Atkinson | 1000 | `~1` | score | 0.026 | 0.974 | 0.042 | 0.15 | 0.85 | ok |
| SeqOneByOne:Atkinson | 50 | `~1` | wald | 0.055 | 0.945 | 0.036 | 0.1 | 0.9 | ok |
| SeqOneByOne:Atkinson | 200 | `~1` | wald | 0.032 | 0.968 | -0.03 | 0.1 | 0.9 | ok |
| SeqOneByOne:Atkinson | 1000 | `~1` | wald | 0.027 | 0.973 | 0.042 | 0.0525 | 0.948 | ok |
| SeqOneByOne:Bernoulli | 50 | `~.` | gradient | 0.106 | 0.893 | -0.00093 | 0.1 | 0.9 | ok |
| SeqOneByOne:Bernoulli | 200 | `~.` | gradient | 0.052 | 0.948 | 0.093 | 0.1 | 0.9 | ok |
| SeqOneByOne:Bernoulli | 1000 | `~.` | gradient | 0.034 | 0.966 | -0.0038 | 0.0525 | 0.948 | ok |
| SeqOneByOne:Bernoulli | 50 | `~.` | lik_ratio | 0.0452 | 0.931 | -0.00093 | 0.1 | 0.9 | ok |
| SeqOneByOne:Bernoulli | 200 | `~.` | lik_ratio | 0.05 | 0.95 | 0.093 | 0.1 | 0.9 | ok |
| SeqOneByOne:Bernoulli | 1000 | `~.` | lik_ratio | 0.031 | 0.969 | -0.0038 | 0.0525 | 0.948 | ok |
| SeqOneByOne:Bernoulli | 50 | `~.` | rand | 0.0441 |  | -0.00093 | 0.05 | 0.95 | ok |
| SeqOneByOne:Bernoulli | 200 | `~.` | rand | 0.043 |  | 0.093 | 0.05 | 0.95 | ok |
| SeqOneByOne:Bernoulli | 1000 | `~.` | rand | 0.035 |  | -0.0038 | 0.05 | 0.95 | ok |
| SeqOneByOne:Bernoulli | 50 | `~.` | score | 0.0542 | 0.943 | -0.00093 | 0.1 | 0.9 | ok |
| SeqOneByOne:Bernoulli | 200 | `~.` | score | 0.05 | 0.95 | 0.093 | 0.1 | 0.9 | ok |
| SeqOneByOne:Bernoulli | 1000 | `~.` | score | 0.031 | 0.969 | -0.0038 | 0.0525 | 0.948 | ok |
| SeqOneByOne:Bernoulli | 50 | `~.` | wald | 0.106 | 0.894 | -0.00093 | 0.1 | 0.9 | ok |
| SeqOneByOne:Bernoulli | 200 | `~.` | wald | 0.051 | 0.949 | 0.093 | 0.1 | 0.9 | ok |
| SeqOneByOne:Bernoulli | 1000 | `~.` | wald | 0.031 | 0.969 | -0.0038 | 0.0525 | 0.948 | ok |
| SeqOneByOne:Bernoulli | 50 | `~1` | gradient | 0.163 | 0.837 | -0.062 | 0.2 | 0.8 | ok |
| SeqOneByOne:Bernoulli | 200 | `~1` | gradient | 0.153 | 0.847 | 0.044 | 0.19 | 0.81 | ok |
| SeqOneByOne:Bernoulli | 1000 | `~1` | gradient | 0.137 | 0.863 | -0.0023 | 0.18 | 0.82 | ok |
| SeqOneByOne:Bernoulli | 50 | `~1` | lik_ratio | 0.035 | 0.95 | -0.062 | 0.2 | 0.8 | ok |
| SeqOneByOne:Bernoulli | 200 | `~1` | lik_ratio | 0.039 | 0.961 | 0.044 | 0.19 | 0.81 | ok |
| SeqOneByOne:Bernoulli | 1000 | `~1` | lik_ratio | 0.039 | 0.961 | -0.0023 | 0.18 | 0.82 | ok |
| SeqOneByOne:Bernoulli | 50 | `~1` | rand | 0.038 |  | -0.062 | 0.05 | 0.95 | ok |
| SeqOneByOne:Bernoulli | 200 | `~1` | rand | 0.047 |  | 0.044 | 0.05 | 0.95 | ok |
| SeqOneByOne:Bernoulli | 1000 | `~1` | rand | 0.034 |  | -0.0023 | 0.05 | 0.95 | ok |
| SeqOneByOne:Bernoulli | 50 | `~1` | score | 0.031 | 0.956 | -0.062 | 0.19 | 0.81 | ok |
| SeqOneByOne:Bernoulli | 200 | `~1` | score | 0.039 | 0.961 | 0.044 | 0.19 | 0.81 | ok |
| SeqOneByOne:Bernoulli | 1000 | `~1` | score | 0.039 | 0.961 | -0.0023 | 0.18 | 0.82 | ok |
| SeqOneByOne:Bernoulli | 50 | `~1` | wald | 0.064 | 0.936 | -0.062 | 0.1 | 0.9 | ok |
| SeqOneByOne:Bernoulli | 200 | `~1` | wald | 0.051 | 0.949 | 0.044 | 0.1 | 0.9 | ok |
| SeqOneByOne:Bernoulli | 1000 | `~1` | wald | 0.041 | 0.959 | -0.0023 | 0.0525 | 0.948 | ok |
| SeqOneByOne:Bernoulli@0.2 | 50 | `~.` | gradient | 0.085 | 0.914 | 0.008 | 0.1 | 0.9 | ok |
| SeqOneByOne:Bernoulli@0.2 | 200 | `~.` | gradient | 0.05 | 0.95 | -0.0036 | 0.1 | 0.9 | ok |
| SeqOneByOne:Bernoulli@0.2 | 1000 | `~.` | gradient | 0.059 | 0.941 | -0.024 | 0.0625 | 0.938 | ok |
| SeqOneByOne:Bernoulli@0.2 | 50 | `~.` | lik_ratio | 0.037 | 0.902 | 0.008 | 0.1 | 0.9 | ok |
| SeqOneByOne:Bernoulli@0.2 | 200 | `~.` | lik_ratio | 0.046 | 0.954 | -0.0036 | 0.1 | 0.9 | ok |
| SeqOneByOne:Bernoulli@0.2 | 1000 | `~.` | lik_ratio | 0.059 | 0.941 | -0.024 | 0.0625 | 0.938 | ok |
| SeqOneByOne:Bernoulli@0.2 | 50 | `~.` | rand | 0.0421 |  | 0.008 | 0.05 | 0.95 | ok |
| SeqOneByOne:Bernoulli@0.2 | 200 | `~.` | rand | 0.041 |  | -0.0036 | 0.05 | 0.95 | ok |
| SeqOneByOne:Bernoulli@0.2 | 1000 | `~.` | rand | 0.053 |  | -0.024 | 0.05 | 0.95 | ok |
| SeqOneByOne:Bernoulli@0.2 | 50 | `~.` | score | 0.036 | 0.924 | 0.008 | 0.1 | 0.9 | ok |
| SeqOneByOne:Bernoulli@0.2 | 200 | `~.` | score | 0.046 | 0.954 | -0.0036 | 0.1 | 0.9 | ok |
| SeqOneByOne:Bernoulli@0.2 | 1000 | `~.` | score | 0.059 | 0.941 | -0.024 | 0.0625 | 0.938 | ok |
| SeqOneByOne:Bernoulli@0.2 | 50 | `~.` | wald | 0.0945 | 0.906 | 0.008 | 0.1 | 0.9 | ok |
| SeqOneByOne:Bernoulli@0.2 | 200 | `~.` | wald | 0.056 | 0.944 | -0.0036 | 0.1 | 0.9 | ok |
| SeqOneByOne:Bernoulli@0.2 | 1000 | `~.` | wald | 0.057 | 0.943 | -0.024 | 0.0625 | 0.938 | ok |
| SeqOneByOne:Bernoulli@0.2 | 50 | `~1` | gradient | 0.17 | 0.83 | -0.17 | 0.21 | 0.79 | ok |
| SeqOneByOne:Bernoulli@0.2 | 200 | `~1` | gradient | 0.153 | 0.847 | -0.11 | 0.19 | 0.81 | ok |
| SeqOneByOne:Bernoulli@0.2 | 1000 | `~1` | gradient | 0.158 | 0.842 | -0.035 | 0.195 | 0.805 | ok |
| SeqOneByOne:Bernoulli@0.2 | 50 | `~1` | lik_ratio | 0.054 | 0.858 | -0.17 | 0.19 | 0.81 | ok |
| SeqOneByOne:Bernoulli@0.2 | 200 | `~1` | lik_ratio | 0.061 | 0.947 | -0.11 | 0.185 | 0.815 | ok |
| SeqOneByOne:Bernoulli@0.2 | 1000 | `~1` | lik_ratio | 0.06 | 0.94 | -0.035 | 0.195 | 0.805 | ok |
| SeqOneByOne:Bernoulli@0.2 | 50 | `~1` | rand | 0.045 |  | -0.17 | 0.05 | 0.95 | ok |
| SeqOneByOne:Bernoulli@0.2 | 200 | `~1` | rand | 0.044 |  | -0.11 | 0.05 | 0.95 | ok |
| SeqOneByOne:Bernoulli@0.2 | 1000 | `~1` | rand | 0.039 |  | -0.035 | 0.05 | 0.95 | ok |
| SeqOneByOne:Bernoulli@0.2 | 50 | `~1` | score | 0.037 | 0.902 | -0.17 | 0.185 | 0.815 | ok |
| SeqOneByOne:Bernoulli@0.2 | 200 | `~1` | score | 0.055 | 0.945 | -0.11 | 0.185 | 0.815 | ok |
| SeqOneByOne:Bernoulli@0.2 | 1000 | `~1` | score | 0.059 | 0.941 | -0.035 | 0.195 | 0.805 | ok |
| SeqOneByOne:Bernoulli@0.2 | 50 | `~1` | wald | 0.134 | 0.866 | -0.17 | 0.18 | 0.82 | ok |
| SeqOneByOne:Bernoulli@0.2 | 200 | `~1` | wald | 0.062 | 0.938 | -0.11 | 0.1 | 0.9 | ok |
| SeqOneByOne:Bernoulli@0.2 | 1000 | `~1` | wald | 0.056 | 0.944 | -0.035 | 0.0625 | 0.938 | ok |
| SeqOneByOne:Efron | 50 | `~.` | gradient | 0.115 | 0.885 | -0.0012 | 0.1 | 0.9 | ok |
| SeqOneByOne:Efron | 200 | `~.` | gradient | 0.064 | 0.936 | 0.011 | 0.1 | 0.9 | ok |
| SeqOneByOne:Efron | 1000 | `~.` | gradient | 0.051 | 0.949 | 0.01 | 0.0525 | 0.948 | ok |
| SeqOneByOne:Efron | 50 | `~.` | lik_ratio | 0.0511 | 0.921 | -0.0012 | 0.1 | 0.9 | ok |
| SeqOneByOne:Efron | 200 | `~.` | lik_ratio | 0.048 | 0.952 | 0.011 | 0.1 | 0.9 | ok |
| SeqOneByOne:Efron | 1000 | `~.` | lik_ratio | 0.055 | 0.945 | 0.01 | 0.0525 | 0.948 | ok |
| SeqOneByOne:Efron | 50 | `~.` | rand | 0.0501 |  | -0.0012 | 0.05 | 0.95 | ok |
| SeqOneByOne:Efron | 200 | `~.` | rand | 0.05 |  | 0.011 | 0.05 | 0.95 | ok |
| SeqOneByOne:Efron | 1000 | `~.` | rand | 0.05 |  | 0.01 | 0.05 | 0.95 | ok |
| SeqOneByOne:Efron | 50 | `~.` | score | 0.0531 | 0.943 | -0.0012 | 0.1 | 0.9 | ok |
| SeqOneByOne:Efron | 200 | `~.` | score | 0.048 | 0.952 | 0.011 | 0.1 | 0.9 | ok |
| SeqOneByOne:Efron | 1000 | `~.` | score | 0.055 | 0.945 | 0.01 | 0.0525 | 0.948 | ok |
| SeqOneByOne:Efron | 50 | `~.` | wald | 0.104 | 0.896 | -0.0012 | 0.1 | 0.9 | ok |
| SeqOneByOne:Efron | 200 | `~.` | wald | 0.054 | 0.946 | 0.011 | 0.1 | 0.9 | ok |
| SeqOneByOne:Efron | 1000 | `~.` | wald | 0.056 | 0.944 | 0.01 | 0.0525 | 0.948 | ok |
| SeqOneByOne:Efron | 50 | `~1` | gradient | 0.161 | 0.839 | -0.031 | 0.2 | 0.8 | ok |
| SeqOneByOne:Efron | 200 | `~1` | gradient | 0.171 | 0.829 | 0.024 | 0.21 | 0.79 | ok |
| SeqOneByOne:Efron | 1000 | `~1` | gradient | 0.147 | 0.853 | -0.0068 | 0.185 | 0.815 | ok |
| SeqOneByOne:Efron | 50 | `~1` | lik_ratio | 0.044 | 0.937 | -0.031 | 0.2 | 0.8 | ok |
| SeqOneByOne:Efron | 200 | `~1` | lik_ratio | 0.055 | 0.945 | 0.024 | 0.21 | 0.79 | ok |
| SeqOneByOne:Efron | 1000 | `~1` | lik_ratio | 0.044 | 0.956 | -0.0068 | 0.185 | 0.815 | ok |
| SeqOneByOne:Efron | 50 | `~1` | rand | 0.048 |  | -0.031 | 0.05 | 0.95 | ok |
| SeqOneByOne:Efron | 200 | `~1` | rand | 0.058 |  | 0.024 | 0.05 | 0.95 | ok |
| SeqOneByOne:Efron | 1000 | `~1` | rand | 0.045 |  | -0.0068 | 0.05 | 0.95 | ok |
| SeqOneByOne:Efron | 50 | `~1` | score | 0.041 | 0.95 | -0.031 | 0.2 | 0.8 | ok |
| SeqOneByOne:Efron | 200 | `~1` | score | 0.055 | 0.945 | 0.024 | 0.21 | 0.79 | ok |
| SeqOneByOne:Efron | 1000 | `~1` | score | 0.044 | 0.956 | -0.0068 | 0.185 | 0.815 | ok |
| SeqOneByOne:Efron | 50 | `~1` | wald | 0.072 | 0.928 | -0.031 | 0.1 | 0.9 | ok |
| SeqOneByOne:Efron | 200 | `~1` | wald | 0.062 | 0.938 | 0.024 | 0.1 | 0.9 | ok |
| SeqOneByOne:Efron | 1000 | `~1` | wald | 0.045 | 0.955 | -0.0068 | 0.0525 | 0.948 | ok |
| SeqOneByOne:iBCRD | 50 | `~.` | gradient | 0.121 | 0.876 | -0.02 | 0.1 | 0.9 | ok |
| SeqOneByOne:iBCRD | 200 | `~.` | gradient | 0.055 | 0.945 | -0.012 | 0.1 | 0.9 | ok |
| SeqOneByOne:iBCRD | 1000 | `~.` | gradient | 0.046 | 0.954 | -0.055 | 0.0525 | 0.948 | ok |
| SeqOneByOne:iBCRD | 50 | `~.` | lik_ratio | 0.05 | 0.917 | -0.02 | 0.1 | 0.9 | ok |
| SeqOneByOne:iBCRD | 200 | `~.` | lik_ratio | 0.044 | 0.956 | -0.012 | 0.1 | 0.9 | ok |
| SeqOneByOne:iBCRD | 1000 | `~.` | lik_ratio | 0.046 | 0.954 | -0.055 | 0.0525 | 0.948 | ok |
| SeqOneByOne:iBCRD | 50 | `~.` | rand | 0.0451 |  | -0.02 | 0.05 | 0.95 | ok |
| SeqOneByOne:iBCRD | 200 | `~.` | rand | 0.055 |  | -0.012 | 0.05 | 0.95 | ok |
| SeqOneByOne:iBCRD | 1000 | `~.` | rand | 0.051 |  | -0.055 | 0.05 | 0.95 | ok |
| SeqOneByOne:iBCRD | 50 | `~.` | score | 0.058 | 0.938 | -0.02 | 0.1 | 0.9 | ok |
| SeqOneByOne:iBCRD | 200 | `~.` | score | 0.044 | 0.956 | -0.012 | 0.1 | 0.9 | ok |
| SeqOneByOne:iBCRD | 1000 | `~.` | score | 0.046 | 0.954 | -0.055 | 0.0525 | 0.948 | ok |
| SeqOneByOne:iBCRD | 50 | `~.` | wald | 0.109 | 0.891 | -0.02 | 0.1 | 0.9 | ok |
| SeqOneByOne:iBCRD | 200 | `~.` | wald | 0.052 | 0.948 | -0.012 | 0.1 | 0.9 | ok |
| SeqOneByOne:iBCRD | 1000 | `~.` | wald | 0.048 | 0.952 | -0.055 | 0.0525 | 0.948 | ok |
| SeqOneByOne:iBCRD | 50 | `~1` | gradient | 0.182 | 0.818 | -0.048 | 0.22 | 0.78 | ok |
| SeqOneByOne:iBCRD | 200 | `~1` | gradient | 0.156 | 0.844 | 0.016 | 0.195 | 0.805 | ok |
| SeqOneByOne:iBCRD | 1000 | `~1` | gradient | 0.159 | 0.841 | -0.0011 | 0.195 | 0.805 | ok |
| SeqOneByOne:iBCRD | 50 | `~1` | lik_ratio | 0.044 | 0.928 | -0.048 | 0.22 | 0.78 | ok |
| SeqOneByOne:iBCRD | 200 | `~1` | lik_ratio | 0.047 | 0.953 | 0.016 | 0.195 | 0.805 | ok |
| SeqOneByOne:iBCRD | 1000 | `~1` | lik_ratio | 0.045 | 0.955 | -0.0011 | 0.195 | 0.805 | ok |
| SeqOneByOne:iBCRD | 50 | `~1` | rand | 0.045 |  | -0.048 | 0.05 | 0.95 | ok |
| SeqOneByOne:iBCRD | 200 | `~1` | rand | 0.049 |  | 0.016 | 0.05 | 0.95 | ok |
| SeqOneByOne:iBCRD | 1000 | `~1` | rand | 0.046 |  | -0.0011 | 0.05 | 0.95 | ok |
| SeqOneByOne:iBCRD | 50 | `~1` | score | 0.041 | 0.945 | -0.048 | 0.215 | 0.785 | ok |
| SeqOneByOne:iBCRD | 200 | `~1` | score | 0.047 | 0.953 | 0.016 | 0.19 | 0.81 | ok |
| SeqOneByOne:iBCRD | 1000 | `~1` | score | 0.046 | 0.954 | -0.0011 | 0.195 | 0.805 | ok |
| SeqOneByOne:iBCRD | 50 | `~1` | wald | 0.082 | 0.918 | -0.048 | 0.1 | 0.9 | ok |
| SeqOneByOne:iBCRD | 200 | `~1` | wald | 0.055 | 0.945 | 0.016 | 0.1 | 0.9 | ok |
| SeqOneByOne:iBCRD | 1000 | `~1` | wald | 0.046 | 0.954 | -0.0011 | 0.0525 | 0.948 | ok |
| SeqOneByOne:iBCRD@0.2 | 50 | `~.` | gradient | 0.106 | 0.893 | -0.025 | 0.1 | 0.9 | ok |
| SeqOneByOne:iBCRD@0.2 | 200 | `~.` | gradient | 0.055 | 0.945 | -0.021 | 0.1 | 0.9 | ok |
| SeqOneByOne:iBCRD@0.2 | 1000 | `~.` | gradient | 0.059 | 0.941 | -0.04 | 0.0625 | 0.938 | ok |
| SeqOneByOne:iBCRD@0.2 | 50 | `~.` | lik_ratio | 0.046 | 0.878 | -0.025 | 0.1 | 0.9 | ok |
| SeqOneByOne:iBCRD@0.2 | 200 | `~.` | lik_ratio | 0.039 | 0.961 | -0.021 | 0.1 | 0.9 | ok |
| SeqOneByOne:iBCRD@0.2 | 1000 | `~.` | lik_ratio | 0.06 | 0.94 | -0.04 | 0.0625 | 0.938 | ok |
| SeqOneByOne:iBCRD@0.2 | 50 | `~.` | rand | 0.0511 |  | -0.025 | 0.05 | 0.95 | ok |
| SeqOneByOne:iBCRD@0.2 | 200 | `~.` | rand | 0.046 |  | -0.021 | 0.05 | 0.95 | ok |
| SeqOneByOne:iBCRD@0.2 | 1000 | `~.` | rand | 0.045 |  | -0.04 | 0.05 | 0.95 | ok |
| SeqOneByOne:iBCRD@0.2 | 50 | `~.` | score | 0.046 | 0.906 | -0.025 | 0.1 | 0.9 | ok |
| SeqOneByOne:iBCRD@0.2 | 200 | `~.` | score | 0.038 | 0.962 | -0.021 | 0.1 | 0.9 | ok |
| SeqOneByOne:iBCRD@0.2 | 1000 | `~.` | score | 0.059 | 0.941 | -0.04 | 0.0625 | 0.938 | ok |
| SeqOneByOne:iBCRD@0.2 | 50 | `~.` | wald | 0.103 | 0.897 | -0.025 | 0.1 | 0.9 | ok |
| SeqOneByOne:iBCRD@0.2 | 200 | `~.` | wald | 0.059 | 0.941 | -0.021 | 0.1 | 0.9 | ok |
| SeqOneByOne:iBCRD@0.2 | 1000 | `~.` | wald | 0.059 | 0.941 | -0.04 | 0.0625 | 0.938 | ok |
| SeqOneByOne:iBCRD@0.2 | 50 | `~1` | gradient | 0.156 | 0.844 | -0.17 | 0.195 | 0.805 | ok |
| SeqOneByOne:iBCRD@0.2 | 200 | `~1` | gradient | 0.156 | 0.844 | -0.094 | 0.195 | 0.805 | ok |
| SeqOneByOne:iBCRD@0.2 | 1000 | `~1` | gradient | 0.157 | 0.843 | -0.041 | 0.195 | 0.805 | ok |
| SeqOneByOne:iBCRD@0.2 | 50 | `~1` | lik_ratio | 0.06 | 0.858 | -0.17 | 0.19 | 0.81 | ok |
| SeqOneByOne:iBCRD@0.2 | 200 | `~1` | lik_ratio | 0.063 | 0.943 | -0.094 | 0.19 | 0.81 | ok |
| SeqOneByOne:iBCRD@0.2 | 1000 | `~1` | lik_ratio | 0.055 | 0.945 | -0.041 | 0.195 | 0.805 | ok |
| SeqOneByOne:iBCRD@0.2 | 50 | `~1` | rand | 0.046 |  | -0.17 | 0.05 | 0.95 | ok |
| SeqOneByOne:iBCRD@0.2 | 200 | `~1` | rand | 0.054 |  | -0.094 | 0.05 | 0.95 | ok |
| SeqOneByOne:iBCRD@0.2 | 1000 | `~1` | rand | 0.045 |  | -0.041 | 0.05 | 0.95 | ok |
| SeqOneByOne:iBCRD@0.2 | 50 | `~1` | score | 0.039 | 0.919 | -0.17 | 0.185 | 0.815 | ok |
| SeqOneByOne:iBCRD@0.2 | 200 | `~1` | score | 0.06 | 0.94 | -0.094 | 0.195 | 0.805 | ok |
| SeqOneByOne:iBCRD@0.2 | 1000 | `~1` | score | 0.054 | 0.946 | -0.041 | 0.195 | 0.805 | ok |
| SeqOneByOne:iBCRD@0.2 | 50 | `~1` | wald | 0.13 | 0.87 | -0.17 | 0.1 | 0.9 | ok |
| SeqOneByOne:iBCRD@0.2 | 200 | `~1` | wald | 0.063 | 0.937 | -0.094 | 0.1 | 0.9 | ok |
| SeqOneByOne:iBCRD@0.2 | 1000 | `~1` | wald | 0.055 | 0.945 | -0.041 | 0.0625 | 0.938 | ok |
| SeqOneByOne:KK14 | 50 | `~.` | gradient | 0.128 | 0.873 | -0.045 | 0.1 | 0.9 | ok |
| SeqOneByOne:KK14 | 200 | `~.` | gradient | 0.053 | 0.947 | 0.07 | 0.1 | 0.9 | ok |
| SeqOneByOne:KK14 | 1000 | `~.` | gradient | 0.048 | 0.952 | 0.014 | 0.0525 | 0.948 | ok |
| SeqOneByOne:KK14 | 50 | `~.` | lik_ratio | 0.0501 | 0.927 | -0.045 | 0.1 | 0.9 | ok |
| SeqOneByOne:KK14 | 200 | `~.` | lik_ratio | 0.05 | 0.95 | 0.07 | 0.1 | 0.9 | ok |
| SeqOneByOne:KK14 | 1000 | `~.` | lik_ratio | 0.05 | 0.95 | 0.014 | 0.0525 | 0.948 | ok |
| SeqOneByOne:KK14 | 50 | `~.` | rand | 0.0411 |  | -0.045 | 0.05 | 0.95 | ok |
| SeqOneByOne:KK14 | 200 | `~.` | rand | 0.053 |  | 0.07 | 0.05 | 0.95 | ok |
| SeqOneByOne:KK14 | 1000 | `~.` | rand | 0.044 |  | 0.014 | 0.05 | 0.95 | ok |
| SeqOneByOne:KK14 | 50 | `~.` | score | 0.0511 | 0.944 | -0.045 | 0.1 | 0.9 | ok |
| SeqOneByOne:KK14 | 200 | `~.` | score | 0.048 | 0.952 | 0.07 | 0.1 | 0.9 | ok |
| SeqOneByOne:KK14 | 1000 | `~.` | score | 0.05 | 0.95 | 0.014 | 0.0525 | 0.948 | ok |
| SeqOneByOne:KK14 | 50 | `~.` | wald | 0.104 | 0.896 | -0.045 | 0.1 | 0.9 | ok |
| SeqOneByOne:KK14 | 200 | `~.` | wald | 0.05 | 0.95 | 0.07 | 0.1 | 0.9 | ok |
| SeqOneByOne:KK14 | 1000 | `~.` | wald | 0.051 | 0.949 | 0.014 | 0.0525 | 0.948 | ok |
| SeqOneByOne:KK14 | 50 | `~1` | gradient | 0.153 | 0.847 | -0.054 | 0.195 | 0.805 | ok |
| SeqOneByOne:KK14 | 200 | `~1` | gradient | 0.111 | 0.889 | -0.012 | 0.1 | 0.9 | ok |
| SeqOneByOne:KK14 | 1000 | `~1` | gradient | 0.114 | 0.886 | -0.03 | 0.14 | 0.86 | ok |
| SeqOneByOne:KK14 | 50 | `~1` | lik_ratio | 0.036 | 0.944 | -0.054 | 0.19 | 0.81 | ok |
| SeqOneByOne:KK14 | 200 | `~1` | lik_ratio | 0.025 | 0.975 | -0.012 | 0.1 | 0.9 | ok |
| SeqOneByOne:KK14 | 1000 | `~1` | lik_ratio | 0.022 | 0.978 | -0.03 | 0.14 | 0.86 | ok |
| SeqOneByOne:KK14 | 50 | `~1` | rand | 0.054 |  | -0.054 | 0.05 | 0.95 | ok |
| SeqOneByOne:KK14 | 200 | `~1` | rand | 0.043 |  | -0.012 | 0.05 | 0.95 | ok |
| SeqOneByOne:KK14 | 1000 | `~1` | rand | 0.048 |  | -0.03 | 0.05 | 0.95 | ok |
| SeqOneByOne:KK14 | 50 | `~1` | score | 0.033 | 0.953 | -0.054 | 0.185 | 0.815 | ok |
| SeqOneByOne:KK14 | 200 | `~1` | score | 0.024 | 0.976 | -0.012 | 0.1 | 0.9 | ok |
| SeqOneByOne:KK14 | 1000 | `~1` | score | 0.022 | 0.978 | -0.03 | 0.14 | 0.86 | ok |
| SeqOneByOne:KK14 | 50 | `~1` | wald | 0.061 | 0.939 | -0.054 | 0.1 | 0.9 | ok |
| SeqOneByOne:KK14 | 200 | `~1` | wald | 0.042 | 0.958 | -0.012 | 0.1 | 0.9 | ok |
| SeqOneByOne:KK14 | 1000 | `~1` | wald | 0.053 | 0.947 | -0.03 | 0.0525 | 0.948 | ok |
| SeqOneByOne:KK21 | 50 | `~.` | gradient | 0.12 | 0.881 | -0.01 | 0.1 | 0.9 | ok |
| SeqOneByOne:KK21 | 200 | `~.` | gradient | 0.061 | 0.939 | 0.035 | 0.1 | 0.9 | ok |
| SeqOneByOne:KK21 | 1000 | `~.` | gradient | 0.052 | 0.948 | 0.026 | 0.0525 | 0.948 | ok |
| SeqOneByOne:KK21 | 50 | `~.` | lik_ratio | 0.0491 | 0.921 | -0.01 | 0.1 | 0.9 | ok |
| SeqOneByOne:KK21 | 200 | `~.` | lik_ratio | 0.05 | 0.95 | 0.035 | 0.1 | 0.9 | ok |
| SeqOneByOne:KK21 | 1000 | `~.` | lik_ratio | 0.048 | 0.952 | 0.026 | 0.0525 | 0.948 | ok |
| SeqOneByOne:KK21 | 50 | `~.` | rand | 0.0481 |  | -0.01 | 0.05 | 0.95 | ok |
| SeqOneByOne:KK21 | 200 | `~.` | rand | 0.049 |  | 0.035 | 0.05 | 0.95 | ok |
| SeqOneByOne:KK21 | 1000 | `~.` | rand | 0.045 |  | 0.026 | 0.05 | 0.95 | ok |
| SeqOneByOne:KK21 | 50 | `~.` | score | 0.0501 | 0.941 | -0.01 | 0.1 | 0.9 | ok |
| SeqOneByOne:KK21 | 200 | `~.` | score | 0.05 | 0.95 | 0.035 | 0.1 | 0.9 | ok |
| SeqOneByOne:KK21 | 1000 | `~.` | score | 0.048 | 0.952 | 0.026 | 0.0525 | 0.948 | ok |
| SeqOneByOne:KK21 | 50 | `~.` | wald | 0.0921 | 0.908 | -0.01 | 0.1 | 0.9 | ok |
| SeqOneByOne:KK21 | 200 | `~.` | wald | 0.05 | 0.95 | 0.035 | 0.1 | 0.9 | ok |
| SeqOneByOne:KK21 | 1000 | `~.` | wald | 0.048 | 0.952 | 0.026 | 0.0525 | 0.948 | ok |
| SeqOneByOne:KK21 | 50 | `~1` | gradient | 0.128 | 0.872 | 0.035 | 0.1 | 0.9 | ok |
| SeqOneByOne:KK21 | 200 | `~1` | gradient | 0.121 | 0.879 | 0.051 | 0.1 | 0.9 | ok |
| SeqOneByOne:KK21 | 1000 | `~1` | gradient | 0.112 | 0.888 | 0.001 | 0.145 | 0.855 | ok |
| SeqOneByOne:KK21 | 50 | `~1` | lik_ratio | 0.028 | 0.959 | 0.035 | 0.1 | 0.9 | ok |
| SeqOneByOne:KK21 | 200 | `~1` | lik_ratio | 0.036 | 0.964 | 0.051 | 0.1 | 0.9 | ok |
| SeqOneByOne:KK21 | 1000 | `~1` | lik_ratio | 0.029 | 0.971 | 0.001 | 0.145 | 0.855 | ok |
| SeqOneByOne:KK21 | 50 | `~1` | rand | 0.048 |  | 0.035 | 0.05 | 0.95 | ok |
| SeqOneByOne:KK21 | 200 | `~1` | rand | 0.049 |  | 0.051 | 0.05 | 0.95 | ok |
| SeqOneByOne:KK21 | 1000 | `~1` | rand | 0.053 |  | 0.001 | 0.05 | 0.95 | ok |
| SeqOneByOne:KK21 | 50 | `~1` | score | 0.025 | 0.964 | 0.035 | 0.1 | 0.9 | ok |
| SeqOneByOne:KK21 | 200 | `~1` | score | 0.036 | 0.964 | 0.051 | 0.1 | 0.9 | ok |
| SeqOneByOne:KK21 | 1000 | `~1` | score | 0.029 | 0.971 | 0.001 | 0.145 | 0.855 | ok |
| SeqOneByOne:KK21 | 50 | `~1` | wald | 0.051 | 0.949 | 0.035 | 0.1 | 0.9 | ok |
| SeqOneByOne:KK21 | 200 | `~1` | wald | 0.056 | 0.944 | 0.051 | 0.1 | 0.9 | ok |
| SeqOneByOne:KK21 | 1000 | `~1` | wald | 0.05 | 0.95 | 0.001 | 0.0525 | 0.948 | ok |
| SeqOneByOne:KK21stepwise | 50 | `~.` | gradient | 0.112 | 0.886 | -0.024 | 0.1 | 0.9 | ok |
| SeqOneByOne:KK21stepwise | 200 | `~.` | gradient | 0.058 | 0.942 | 0.071 | 0.1 | 0.9 | ok |
| SeqOneByOne:KK21stepwise | 1000 | `~.` | gradient | 0.047 | 0.953 | 0.014 | 0.0525 | 0.948 | ok |
| SeqOneByOne:KK21stepwise | 50 | `~.` | lik_ratio | 0.048 | 0.921 | -0.024 | 0.1 | 0.9 | ok |
| SeqOneByOne:KK21stepwise | 200 | `~.` | lik_ratio | 0.05 | 0.951 | 0.071 | 0.1 | 0.9 | ok |
| SeqOneByOne:KK21stepwise | 1000 | `~.` | lik_ratio | 0.05 | 0.95 | 0.014 | 0.0525 | 0.948 | ok |
| SeqOneByOne:KK21stepwise | 50 | `~.` | rand | 0.0471 |  | -0.024 | 0.05 | 0.95 | ok |
| SeqOneByOne:KK21stepwise | 200 | `~.` | rand | 0.051 |  | 0.071 | 0.05 | 0.95 | ok |
| SeqOneByOne:KK21stepwise | 1000 | `~.` | rand | 0.05 |  | 0.014 | 0.05 | 0.95 | ok |
| SeqOneByOne:KK21stepwise | 50 | `~.` | score | 0.0571 | 0.944 | -0.024 | 0.1 | 0.9 | ok |
| SeqOneByOne:KK21stepwise | 200 | `~.` | score | 0.05 | 0.951 | 0.071 | 0.1 | 0.9 | ok |
| SeqOneByOne:KK21stepwise | 1000 | `~.` | score | 0.05 | 0.95 | 0.014 | 0.0525 | 0.948 | ok |
| SeqOneByOne:KK21stepwise | 50 | `~.` | wald | 0.0971 | 0.903 | -0.024 | 0.1 | 0.9 | ok |
| SeqOneByOne:KK21stepwise | 200 | `~.` | wald | 0.051 | 0.949 | 0.071 | 0.1 | 0.9 | ok |
| SeqOneByOne:KK21stepwise | 1000 | `~.` | wald | 0.051 | 0.949 | 0.014 | 0.0525 | 0.948 | ok |
| SeqOneByOne:KK21stepwise | 50 | `~1` | gradient | 0.144 | 0.856 | -0.0061 | 0.18 | 0.82 | ok |
| SeqOneByOne:KK21stepwise | 200 | `~1` | gradient | 0.114 | 0.886 | 0.022 | 0.1 | 0.9 | ok |
| SeqOneByOne:KK21stepwise | 1000 | `~1` | gradient | 0.108 | 0.892 | 0.011 | 0.14 | 0.86 | ok |
| SeqOneByOne:KK21stepwise | 50 | `~1` | lik_ratio | 0.026 | 0.952 | -0.0061 | 0.175 | 0.825 | ok |
| SeqOneByOne:KK21stepwise | 200 | `~1` | lik_ratio | 0.029 | 0.971 | 0.022 | 0.1 | 0.9 | ok |
| SeqOneByOne:KK21stepwise | 1000 | `~1` | lik_ratio | 0.039 | 0.961 | 0.011 | 0.14 | 0.86 | ok |
| SeqOneByOne:KK21stepwise | 50 | `~1` | rand | 0.046 |  | -0.0061 | 0.05 | 0.95 | ok |
| SeqOneByOne:KK21stepwise | 200 | `~1` | rand | 0.046 |  | 0.022 | 0.05 | 0.95 | ok |
| SeqOneByOne:KK21stepwise | 1000 | `~1` | rand | 0.052 |  | 0.011 | 0.05 | 0.95 | ok |
| SeqOneByOne:KK21stepwise | 50 | `~1` | score | 0.022 | 0.966 | -0.0061 | 0.17 | 0.83 | ok |
| SeqOneByOne:KK21stepwise | 200 | `~1` | score | 0.029 | 0.971 | 0.022 | 0.1 | 0.9 | ok |
| SeqOneByOne:KK21stepwise | 1000 | `~1` | score | 0.038 | 0.962 | 0.011 | 0.14 | 0.86 | ok |
| SeqOneByOne:KK21stepwise | 50 | `~1` | wald | 0.061 | 0.939 | -0.0061 | 0.1 | 0.9 | ok |
| SeqOneByOne:KK21stepwise | 200 | `~1` | wald | 0.052 | 0.948 | 0.022 | 0.1 | 0.9 | ok |
| SeqOneByOne:KK21stepwise | 1000 | `~1` | wald | 0.056 | 0.944 | 0.011 | 0.0525 | 0.948 | ok |
| SeqOneByOne:PocockSimon | 50 | `~.` | gradient | 0.114 | 0.884 | -0.026 | 0.1 | 0.9 | ok |
| SeqOneByOne:PocockSimon | 200 | `~.` | gradient | 0.052 | 0.948 | -0.0082 | 0.1 | 0.9 | ok |
| SeqOneByOne:PocockSimon | 1000 | `~.` | gradient | 0.047 | 0.953 | 0.0042 | 0.0525 | 0.948 | ok |
| SeqOneByOne:PocockSimon | 50 | `~.` | lik_ratio | 0.045 | 0.932 | -0.026 | 0.1 | 0.9 | ok |
| SeqOneByOne:PocockSimon | 200 | `~.` | lik_ratio | 0.052 | 0.948 | -0.0082 | 0.1 | 0.9 | ok |
| SeqOneByOne:PocockSimon | 1000 | `~.` | lik_ratio | 0.047 | 0.953 | 0.0042 | 0.0525 | 0.948 | ok |
| SeqOneByOne:PocockSimon | 50 | `~.` | rand | 0.0471 |  | -0.026 | 0.05 | 0.95 | ok |
| SeqOneByOne:PocockSimon | 200 | `~.` | rand | 0.046 |  | -0.0082 | 0.05 | 0.95 | ok |
| SeqOneByOne:PocockSimon | 1000 | `~.` | rand | 0.045 |  | 0.0042 | 0.05 | 0.95 | ok |
| SeqOneByOne:PocockSimon | 50 | `~.` | score | 0.048 | 0.95 | -0.026 | 0.1 | 0.9 | ok |
| SeqOneByOne:PocockSimon | 200 | `~.` | score | 0.054 | 0.946 | -0.0082 | 0.1 | 0.9 | ok |
| SeqOneByOne:PocockSimon | 1000 | `~.` | score | 0.047 | 0.953 | 0.0042 | 0.0525 | 0.948 | ok |
| SeqOneByOne:PocockSimon | 50 | `~.` | wald | 0.108 | 0.892 | -0.026 | 0.1 | 0.9 | ok |
| SeqOneByOne:PocockSimon | 200 | `~.` | wald | 0.056 | 0.944 | -0.0082 | 0.1 | 0.9 | ok |
| SeqOneByOne:PocockSimon | 1000 | `~.` | wald | 0.048 | 0.952 | 0.0042 | 0.0525 | 0.948 | ok |
| SeqOneByOne:PocockSimon | 50 | `~1` | gradient | 0.157 | 0.843 | -0.043 | 0.195 | 0.805 | ok |
| SeqOneByOne:PocockSimon | 200 | `~1` | gradient | 0.139 | 0.861 | -0.019 | 0.175 | 0.825 | ok |
| SeqOneByOne:PocockSimon | 1000 | `~1` | gradient | 0.138 | 0.862 | 0.0015 | 0.175 | 0.825 | ok |
| SeqOneByOne:PocockSimon | 50 | `~1` | lik_ratio | 0.041 | 0.943 | -0.043 | 0.19 | 0.81 | ok |
| SeqOneByOne:PocockSimon | 200 | `~1` | lik_ratio | 0.044 | 0.956 | -0.019 | 0.175 | 0.825 | ok |
| SeqOneByOne:PocockSimon | 1000 | `~1` | lik_ratio | 0.044 | 0.956 | 0.0015 | 0.175 | 0.825 | ok |
| SeqOneByOne:PocockSimon | 50 | `~1` | rand | 0.055 |  | -0.043 | 0.05 | 0.95 | ok |
| SeqOneByOne:PocockSimon | 200 | `~1` | rand | 0.054 |  | -0.019 | 0.05 | 0.95 | ok |
| SeqOneByOne:PocockSimon | 1000 | `~1` | rand | 0.049 |  | 0.0015 | 0.05 | 0.95 | ok |
| SeqOneByOne:PocockSimon | 50 | `~1` | score | 0.039 | 0.954 | -0.043 | 0.19 | 0.81 | ok |
| SeqOneByOne:PocockSimon | 200 | `~1` | score | 0.044 | 0.956 | -0.019 | 0.175 | 0.825 | ok |
| SeqOneByOne:PocockSimon | 1000 | `~1` | score | 0.044 | 0.956 | 0.0015 | 0.175 | 0.825 | ok |
| SeqOneByOne:PocockSimon | 50 | `~1` | wald | 0.072 | 0.928 | -0.043 | 0.1 | 0.9 | ok |
| SeqOneByOne:PocockSimon | 200 | `~1` | wald | 0.055 | 0.945 | -0.019 | 0.1 | 0.9 | ok |
| SeqOneByOne:PocockSimon | 1000 | `~1` | wald | 0.047 | 0.953 | 0.0015 | 0.0525 | 0.948 | ok |
| SeqOneByOne:RandomBlockSize | 50 | `~.` | gradient | 0.137 | 0.859 | -0.036 | 0.1 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize | 200 | `~.` | gradient | 0.047 | 0.953 | 0.088 | 0.1 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize | 1000 | `~.` | gradient | 0.055 | 0.945 | 0.024 | 0.0525 | 0.948 | ok |
| SeqOneByOne:RandomBlockSize | 50 | `~.` | lik_ratio | 0.059 | 0.913 | -0.036 | 0.1 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize | 200 | `~.` | lik_ratio | 0.05 | 0.95 | 0.088 | 0.1 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize | 1000 | `~.` | lik_ratio | 0.056 | 0.944 | 0.024 | 0.0525 | 0.948 | ok |
| SeqOneByOne:RandomBlockSize | 50 | `~.` | rand | 0.0551 |  | -0.036 | 0.05 | 0.95 | ok |
| SeqOneByOne:RandomBlockSize | 200 | `~.` | rand | 0.048 |  | 0.088 | 0.05 | 0.95 | ok |
| SeqOneByOne:RandomBlockSize | 1000 | `~.` | rand | 0.051 |  | 0.024 | 0.05 | 0.95 | ok |
| SeqOneByOne:RandomBlockSize | 50 | `~.` | score | 0.063 | 0.927 | -0.036 | 0.1 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize | 200 | `~.` | score | 0.05 | 0.95 | 0.088 | 0.1 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize | 1000 | `~.` | score | 0.056 | 0.944 | 0.024 | 0.0525 | 0.948 | ok |
| SeqOneByOne:RandomBlockSize | 50 | `~.` | wald | 0.125 | 0.875 | -0.036 | 0.1 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize | 200 | `~.` | wald | 0.055 | 0.945 | 0.088 | 0.1 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize | 1000 | `~.` | wald | 0.056 | 0.944 | 0.024 | 0.0525 | 0.948 | ok |
| SeqOneByOne:RandomBlockSize | 50 | `~1` | gradient | 0.145 | 0.856 | -0.018 | 0.18 | 0.82 | ok |
| SeqOneByOne:RandomBlockSize | 200 | `~1` | gradient | 0.141 | 0.859 | 0.019 | 0.175 | 0.825 | ok |
| SeqOneByOne:RandomBlockSize | 1000 | `~1` | gradient | 0.155 | 0.845 | 0.058 | 0.19 | 0.81 | ok |
| SeqOneByOne:RandomBlockSize | 50 | `~1` | lik_ratio | 0.038 | 0.942 | -0.018 | 0.18 | 0.82 | ok |
| SeqOneByOne:RandomBlockSize | 200 | `~1` | lik_ratio | 0.045 | 0.955 | 0.019 | 0.175 | 0.825 | ok |
| SeqOneByOne:RandomBlockSize | 1000 | `~1` | lik_ratio | 0.04 | 0.96 | 0.058 | 0.19 | 0.81 | ok |
| SeqOneByOne:RandomBlockSize | 50 | `~1` | rand | 0.04 |  | -0.018 | 0.05 | 0.95 | ok |
| SeqOneByOne:RandomBlockSize | 200 | `~1` | rand | 0.047 |  | 0.019 | 0.05 | 0.95 | ok |
| SeqOneByOne:RandomBlockSize | 1000 | `~1` | rand | 0.037 |  | 0.058 | 0.05 | 0.95 | ok |
| SeqOneByOne:RandomBlockSize | 50 | `~1` | score | 0.036 | 0.953 | -0.018 | 0.17 | 0.83 | ok |
| SeqOneByOne:RandomBlockSize | 200 | `~1` | score | 0.043 | 0.957 | 0.019 | 0.175 | 0.825 | ok |
| SeqOneByOne:RandomBlockSize | 1000 | `~1` | score | 0.04 | 0.96 | 0.058 | 0.19 | 0.81 | ok |
| SeqOneByOne:RandomBlockSize | 50 | `~1` | wald | 0.056 | 0.944 | -0.018 | 0.1 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize | 200 | `~1` | wald | 0.054 | 0.946 | 0.019 | 0.1 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize | 1000 | `~1` | wald | 0.04 | 0.96 | 0.058 | 0.0525 | 0.948 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | `~.` | gradient | 0.12 | 0.879 | -0.0036 | 0.1 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | `~.` | gradient | 0.041 | 0.959 | -0.012 | 0.1 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 1000 | `~.` | gradient | 0.045 | 0.955 | -0.027 | 0.0625 | 0.938 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | `~.` | lik_ratio | 0.028 | 0.863 | -0.0036 | 0.1 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | `~.` | lik_ratio | 0.035 | 0.965 | -0.012 | 0.1 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 1000 | `~.` | lik_ratio | 0.051 | 0.949 | -0.027 | 0.0625 | 0.938 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | `~.` | rand | 0.0501 |  | -0.0036 | 0.05 | 0.95 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | `~.` | rand | 0.039 |  | -0.012 | 0.05 | 0.95 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 1000 | `~.` | rand | 0.042 |  | -0.027 | 0.05 | 0.95 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | `~.` | score | 0.03 | 0.897 | -0.0036 | 0.1 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | `~.` | score | 0.035 | 0.965 | -0.012 | 0.1 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 1000 | `~.` | score | 0.05 | 0.95 | -0.027 | 0.0625 | 0.938 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | `~.` | wald | 0.121 | 0.879 | -0.0036 | 0.1 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | `~.` | wald | 0.045 | 0.955 | -0.012 | 0.1 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 1000 | `~.` | wald | 0.055 | 0.945 | -0.027 | 0.0625 | 0.938 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | `~1` | gradient | 0.164 | 0.836 | -0.18 | 0.2 | 0.8 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | `~1` | gradient | 0.13 | 0.87 | -0.053 | 0.1 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 1000 | `~1` | gradient | 0.151 | 0.849 | -0.0078 | 0.185 | 0.815 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | `~1` | lik_ratio | 0.0521 | 0.892 | -0.18 | 0.185 | 0.815 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | `~1` | lik_ratio | 0.048 | 0.956 | -0.053 | 0.1 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 1000 | `~1` | lik_ratio | 0.038 | 0.962 | -0.0078 | 0.185 | 0.815 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | `~1` | rand | 0.047 |  | -0.18 | 0.05 | 0.95 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | `~1` | rand | 0.037 |  | -0.053 | 0.05 | 0.95 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 1000 | `~1` | rand | 0.039 |  | -0.0078 | 0.05 | 0.95 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | `~1` | score | 0.044 | 0.921 | -0.18 | 0.175 | 0.825 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | `~1` | score | 0.045 | 0.955 | -0.053 | 0.1 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 1000 | `~1` | score | 0.038 | 0.962 | -0.0078 | 0.19 | 0.81 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | `~1` | wald | 0.0981 | 0.902 | -0.18 | 0.1 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | `~1` | wald | 0.051 | 0.949 | -0.053 | 0.1 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 1000 | `~1` | wald | 0.041 | 0.959 | -0.0078 | 0.0625 | 0.938 | ok |
| SeqOneByOne:SPBR | 50 | `~.` | gradient | 0.122 | 0.88 | 0.016 | 0.1 | 0.9 | ok |
| SeqOneByOne:SPBR | 200 | `~.` | gradient | 0.045 | 0.955 | -0.019 | 0.1 | 0.9 | ok |
| SeqOneByOne:SPBR | 1000 | `~.` | gradient | 0.048 | 0.952 | -0.038 | 0.0525 | 0.948 | ok |
| SeqOneByOne:SPBR | 50 | `~.` | lik_ratio | 0.052 | 0.921 | 0.016 | 0.1 | 0.9 | ok |
| SeqOneByOne:SPBR | 200 | `~.` | lik_ratio | 0.046 | 0.954 | -0.019 | 0.1 | 0.9 | ok |
| SeqOneByOne:SPBR | 1000 | `~.` | lik_ratio | 0.044 | 0.956 | -0.038 | 0.0525 | 0.948 | ok |
| SeqOneByOne:SPBR | 50 | `~.` | rand | 0.0541 |  | 0.016 | 0.05 | 0.95 | ok |
| SeqOneByOne:SPBR | 200 | `~.` | rand | 0.045 |  | -0.019 | 0.05 | 0.95 | ok |
| SeqOneByOne:SPBR | 1000 | `~.` | rand | 0.053 |  | -0.038 | 0.05 | 0.95 | ok |
| SeqOneByOne:SPBR | 50 | `~.` | score | 0.058 | 0.937 | 0.016 | 0.1 | 0.9 | ok |
| SeqOneByOne:SPBR | 200 | `~.` | score | 0.046 | 0.954 | -0.019 | 0.1 | 0.9 | ok |
| SeqOneByOne:SPBR | 1000 | `~.` | score | 0.044 | 0.956 | -0.038 | 0.0525 | 0.948 | ok |
| SeqOneByOne:SPBR | 50 | `~.` | wald | 0.118 | 0.882 | 0.016 | 0.1 | 0.9 | ok |
| SeqOneByOne:SPBR | 200 | `~.` | wald | 0.049 | 0.951 | -0.019 | 0.1 | 0.9 | ok |
| SeqOneByOne:SPBR | 1000 | `~.` | wald | 0.045 | 0.955 | -0.038 | 0.0525 | 0.948 | ok |
| SeqOneByOne:SPBR | 50 | `~1` | gradient | 0.163 | 0.837 | 0.049 | 0.2 | 0.8 | ok |
| SeqOneByOne:SPBR | 200 | `~1` | gradient | 0.149 | 0.851 | 0.0031 | 0.185 | 0.815 | ok |
| SeqOneByOne:SPBR | 1000 | `~1` | gradient | 0.157 | 0.843 | -0.019 | 0.195 | 0.805 | ok |
| SeqOneByOne:SPBR | 50 | `~1` | lik_ratio | 0.039 | 0.936 | 0.049 | 0.2 | 0.8 | ok |
| SeqOneByOne:SPBR | 200 | `~1` | lik_ratio | 0.028 | 0.972 | 0.0031 | 0.185 | 0.815 | ok |
| SeqOneByOne:SPBR | 1000 | `~1` | lik_ratio | 0.048 | 0.952 | -0.019 | 0.195 | 0.805 | ok |
| SeqOneByOne:SPBR | 50 | `~1` | rand | 0.045 |  | 0.049 | 0.05 | 0.95 | ok |
| SeqOneByOne:SPBR | 200 | `~1` | rand | 0.034 |  | 0.0031 | 0.05 | 0.95 | ok |
| SeqOneByOne:SPBR | 1000 | `~1` | rand | 0.049 |  | -0.019 | 0.05 | 0.95 | ok |
| SeqOneByOne:SPBR | 50 | `~1` | score | 0.039 | 0.949 | 0.049 | 0.195 | 0.805 | ok |
| SeqOneByOne:SPBR | 200 | `~1` | score | 0.027 | 0.973 | 0.0031 | 0.185 | 0.815 | ok |
| SeqOneByOne:SPBR | 1000 | `~1` | score | 0.048 | 0.952 | -0.019 | 0.195 | 0.805 | ok |
| SeqOneByOne:SPBR | 50 | `~1` | wald | 0.068 | 0.932 | 0.049 | 0.1 | 0.9 | ok |
| SeqOneByOne:SPBR | 200 | `~1` | wald | 0.037 | 0.963 | 0.0031 | 0.1 | 0.9 | ok |
| SeqOneByOne:SPBR | 1000 | `~1` | wald | 0.05 | 0.95 | -0.019 | 0.0525 | 0.948 | ok |
| SeqOneByOne:SPBR@0.2 | 50 | `~.` | gradient | 0.108 | 0.892 | -0.0056 | 0.1 | 0.9 | ok |
| SeqOneByOne:SPBR@0.2 | 200 | `~.` | gradient | 0.057 | 0.943 | -0.025 | 0.1 | 0.9 | ok |
| SeqOneByOne:SPBR@0.2 | 1000 | `~.` | gradient | 0.039 | 0.961 | -0.029 | 0.0625 | 0.938 | ok |
| SeqOneByOne:SPBR@0.2 | 50 | `~.` | lik_ratio | 0.03 | 0.877 | -0.0056 | 0.1 | 0.9 | ok |
| SeqOneByOne:SPBR@0.2 | 200 | `~.` | lik_ratio | 0.045 | 0.956 | -0.025 | 0.1 | 0.9 | ok |
| SeqOneByOne:SPBR@0.2 | 1000 | `~.` | lik_ratio | 0.038 | 0.962 | -0.029 | 0.0625 | 0.938 | ok |
| SeqOneByOne:SPBR@0.2 | 50 | `~.` | rand | 0.0451 |  | -0.0056 | 0.05 | 0.95 | ok |
| SeqOneByOne:SPBR@0.2 | 200 | `~.` | rand | 0.052 |  | -0.025 | 0.05 | 0.95 | ok |
| SeqOneByOne:SPBR@0.2 | 1000 | `~.` | rand | 0.044 |  | -0.029 | 0.05 | 0.95 | ok |
| SeqOneByOne:SPBR@0.2 | 50 | `~.` | score | 0.029 | 0.908 | -0.0056 | 0.1 | 0.9 | ok |
| SeqOneByOne:SPBR@0.2 | 200 | `~.` | score | 0.042 | 0.957 | -0.025 | 0.1 | 0.9 | ok |
| SeqOneByOne:SPBR@0.2 | 1000 | `~.` | score | 0.036 | 0.964 | -0.029 | 0.0625 | 0.938 | ok |
| SeqOneByOne:SPBR@0.2 | 50 | `~.` | wald | 0.107 | 0.893 | -0.0056 | 0.1 | 0.9 | ok |
| SeqOneByOne:SPBR@0.2 | 200 | `~.` | wald | 0.061 | 0.939 | -0.025 | 0.1 | 0.9 | ok |
| SeqOneByOne:SPBR@0.2 | 1000 | `~.` | wald | 0.041 | 0.959 | -0.029 | 0.0625 | 0.938 | ok |
| SeqOneByOne:SPBR@0.2 | 50 | `~1` | gradient | 0.162 | 0.838 | -0.16 | 0.2 | 0.8 | ok |
| SeqOneByOne:SPBR@0.2 | 200 | `~1` | gradient | 0.161 | 0.839 | -0.048 | 0.2 | 0.8 | ok |
| SeqOneByOne:SPBR@0.2 | 1000 | `~1` | gradient | 0.152 | 0.848 | -0.061 | 0.19 | 0.81 | ok |
| SeqOneByOne:SPBR@0.2 | 50 | `~1` | lik_ratio | 0.043 | 0.892 | -0.16 | 0.195 | 0.805 | ok |
| SeqOneByOne:SPBR@0.2 | 200 | `~1` | lik_ratio | 0.052 | 0.95 | -0.048 | 0.195 | 0.805 | ok |
| SeqOneByOne:SPBR@0.2 | 1000 | `~1` | lik_ratio | 0.055 | 0.945 | -0.061 | 0.185 | 0.815 | ok |
| SeqOneByOne:SPBR@0.2 | 50 | `~1` | rand | 0.038 |  | -0.16 | 0.05 | 0.95 | ok |
| SeqOneByOne:SPBR@0.2 | 200 | `~1` | rand | 0.045 |  | -0.048 | 0.05 | 0.95 | ok |
| SeqOneByOne:SPBR@0.2 | 1000 | `~1` | rand | 0.055 |  | -0.061 | 0.05 | 0.95 | ok |
| SeqOneByOne:SPBR@0.2 | 50 | `~1` | score | 0.022 | 0.944 | -0.16 | 0.19 | 0.81 | ok |
| SeqOneByOne:SPBR@0.2 | 200 | `~1` | score | 0.048 | 0.952 | -0.048 | 0.195 | 0.805 | ok |
| SeqOneByOne:SPBR@0.2 | 1000 | `~1` | score | 0.055 | 0.945 | -0.061 | 0.185 | 0.815 | ok |
| SeqOneByOne:SPBR@0.2 | 50 | `~1` | wald | 0.105 | 0.895 | -0.16 | 0.1 | 0.9 | ok |
| SeqOneByOne:SPBR@0.2 | 200 | `~1` | wald | 0.06 | 0.94 | -0.048 | 0.1 | 0.9 | ok |
| SeqOneByOne:SPBR@0.2 | 1000 | `~1` | wald | 0.057 | 0.943 | -0.061 | 0.0625 | 0.938 | ok |
| SeqOneByOne:Urn | 50 | `~.` | gradient | 0.136 | 0.864 | 0.017 | 0.1 | 0.9 | ok |
| SeqOneByOne:Urn | 200 | `~.` | gradient | 0.046 | 0.954 | 0.046 | 0.1 | 0.9 | ok |
| SeqOneByOne:Urn | 1000 | `~.` | gradient | 0.051 | 0.949 | -0.075 | 0.0525 | 0.948 | ok |
| SeqOneByOne:Urn | 50 | `~.` | lik_ratio | 0.047 | 0.918 | 0.017 | 0.1 | 0.9 | ok |
| SeqOneByOne:Urn | 200 | `~.` | lik_ratio | 0.042 | 0.958 | 0.046 | 0.1 | 0.9 | ok |
| SeqOneByOne:Urn | 1000 | `~.` | lik_ratio | 0.045 | 0.955 | -0.075 | 0.0525 | 0.948 | ok |
| SeqOneByOne:Urn | 50 | `~.` | rand | 0.0531 |  | 0.017 | 0.05 | 0.95 | ok |
| SeqOneByOne:Urn | 200 | `~.` | rand | 0.045 |  | 0.046 | 0.05 | 0.95 | ok |
| SeqOneByOne:Urn | 1000 | `~.` | rand | 0.052 |  | -0.075 | 0.05 | 0.95 | ok |
| SeqOneByOne:Urn | 50 | `~.` | score | 0.0591 | 0.94 | 0.017 | 0.1 | 0.9 | ok |
| SeqOneByOne:Urn | 200 | `~.` | score | 0.044 | 0.956 | 0.046 | 0.1 | 0.9 | ok |
| SeqOneByOne:Urn | 1000 | `~.` | score | 0.045 | 0.955 | -0.075 | 0.0525 | 0.948 | ok |
| SeqOneByOne:Urn | 50 | `~.` | wald | 0.123 | 0.877 | 0.017 | 0.1 | 0.9 | ok |
| SeqOneByOne:Urn | 200 | `~.` | wald | 0.046 | 0.954 | 0.046 | 0.1 | 0.9 | ok |
| SeqOneByOne:Urn | 1000 | `~.` | wald | 0.047 | 0.953 | -0.075 | 0.0525 | 0.948 | ok |
| SeqOneByOne:Urn | 50 | `~1` | gradient | 0.168 | 0.832 | -0.012 | 0.205 | 0.795 | ok |
| SeqOneByOne:Urn | 200 | `~1` | gradient | 0.137 | 0.863 | 0.046 | 0.195 | 0.805 | ok |
| SeqOneByOne:Urn | 1000 | `~1` | gradient | 0.168 | 0.832 | -0.029 | 0.205 | 0.795 | ok |
| SeqOneByOne:Urn | 50 | `~1` | lik_ratio | 0.038 | 0.93 | -0.012 | 0.205 | 0.795 | ok |
| SeqOneByOne:Urn | 200 | `~1` | lik_ratio | 0.044 | 0.956 | 0.046 | 0.19 | 0.81 | ok |
| SeqOneByOne:Urn | 1000 | `~1` | lik_ratio | 0.055 | 0.945 | -0.029 | 0.205 | 0.795 | ok |
| SeqOneByOne:Urn | 50 | `~1` | rand | 0.046 |  | -0.012 | 0.05 | 0.95 | ok |
| SeqOneByOne:Urn | 200 | `~1` | rand | 0.042 |  | 0.046 | 0.05 | 0.95 | ok |
| SeqOneByOne:Urn | 1000 | `~1` | rand | 0.046 |  | -0.029 | 0.05 | 0.95 | ok |
| SeqOneByOne:Urn | 50 | `~1` | score | 0.036 | 0.949 | -0.012 | 0.2 | 0.8 | ok |
| SeqOneByOne:Urn | 200 | `~1` | score | 0.044 | 0.956 | 0.046 | 0.19 | 0.81 | ok |
| SeqOneByOne:Urn | 1000 | `~1` | score | 0.055 | 0.945 | -0.029 | 0.205 | 0.795 | ok |
| SeqOneByOne:Urn | 50 | `~1` | wald | 0.073 | 0.927 | -0.012 | 0.1 | 0.9 | ok |
| SeqOneByOne:Urn | 200 | `~1` | wald | 0.049 | 0.951 | 0.046 | 0.1 | 0.9 | ok |
| SeqOneByOne:Urn | 1000 | `~1` | wald | 0.056 | 0.944 | -0.029 | 0.0525 | 0.948 | ok |

Power effects: 1956 cells (0 failing coverage).

| design | n | effect | formula | procedure | power | coverage of the true estimand | coverage level | verdict |
|---|---|---|---|---|---|---|---|---|
| Fixed:Bernoulli | 50 | power20 | `~.` | gradient | 0.234 | 0.876 | 0.9 | ok |
| Fixed:Bernoulli | 200 | power20 | `~.` | gradient | 0.178 | 0.958 | 0.9 | ok |
| Fixed:Bernoulli | 50 | power50 | `~.` | gradient | 0.492 | 0.904 | 0.9 | ok |
| Fixed:Bernoulli | 200 | power50 | `~.` | gradient | 0.486 | 0.976 | 0.9 | ok |
| Fixed:Bernoulli | 50 | power80 | `~.` | gradient | 0.768 | 0.904 | 0.9 | ok |
| Fixed:Bernoulli | 200 | power80 | `~.` | gradient | 0.816 | 0.98 | 0.9 | ok |
| Fixed:Bernoulli | 50 | power20 | `~.` | lik_ratio | 0.122 | 0.916 | 0.9 | ok |
| Fixed:Bernoulli | 200 | power20 | `~.` | lik_ratio | 0.17 | 0.964 | 0.9 | ok |
| Fixed:Bernoulli | 50 | power50 | `~.` | lik_ratio | 0.288 | 0.937 | 0.9 | ok |
| Fixed:Bernoulli | 200 | power50 | `~.` | lik_ratio | 0.46 | 0.98 | 0.9 | ok |
| Fixed:Bernoulli | 50 | power80 | `~.` | lik_ratio | 0.53 | 0.918 | 0.9 | ok |
| Fixed:Bernoulli | 200 | power80 | `~.` | lik_ratio | 0.788 | 0.98 | 0.9 | ok |
| Fixed:Bernoulli | 50 | power20 | `~.` | rand | 0.146 |  | 0.95 | ok |
| Fixed:Bernoulli | 200 | power20 | `~.` | rand | 0.152 |  | 0.95 | ok |
| Fixed:Bernoulli | 50 | power50 | `~.` | rand | 0.371 |  | 0.95 | ok |
| Fixed:Bernoulli | 200 | power50 | `~.` | rand | 0.46 |  | 0.95 | ok |
| Fixed:Bernoulli | 50 | power80 | `~.` | rand | 0.648 |  | 0.95 | ok |
| Fixed:Bernoulli | 200 | power80 | `~.` | rand | 0.812 |  | 0.95 | ok |
| Fixed:Bernoulli | 50 | power20 | `~.` | score | 0.122 | 0.931 | 0.9 | ok |
| Fixed:Bernoulli | 200 | power20 | `~.` | score | 0.17 | 0.964 | 0.9 | ok |
| Fixed:Bernoulli | 50 | power50 | `~.` | score | 0.282 | 0.947 | 0.9 | ok |
| Fixed:Bernoulli | 200 | power50 | `~.` | score | 0.458 | 0.98 | 0.9 | ok |
| Fixed:Bernoulli | 50 | power80 | `~.` | score | 0.536 | 0.934 | 0.9 | ok |
| Fixed:Bernoulli | 200 | power80 | `~.` | score | 0.786 | 0.98 | 0.9 | ok |
| Fixed:Bernoulli | 50 | power20 | `~.` | wald | 0.205 | 0.894 | 0.9 | ok |
| Fixed:Bernoulli | 200 | power20 | `~.` | wald | 0.18 | 0.956 | 0.9 | ok |
| Fixed:Bernoulli | 50 | power50 | `~.` | wald | 0.438 | 0.915 | 0.9 | ok |
| Fixed:Bernoulli | 200 | power50 | `~.` | wald | 0.474 | 0.98 | 0.9 | ok |
| Fixed:Bernoulli | 50 | power80 | `~.` | wald | 0.68 | 0.922 | 0.9 | ok |
| Fixed:Bernoulli | 200 | power80 | `~.` | wald | 0.798 | 0.978 | 0.9 | ok |
| Fixed:Bernoulli | 50 | power20 | `~1` | gradient | 0.272 | 0.812 | 0.755 | ok |
| Fixed:Bernoulli | 200 | power20 | `~1` | gradient | 0.262 | 0.834 | 0.78 | ok |
| Fixed:Bernoulli | 50 | power50 | `~1` | gradient | 0.492 | 0.832 | 0.81 | ok |
| Fixed:Bernoulli | 200 | power50 | `~1` | gradient | 0.478 | 0.834 | 0.78 | ok |
| Fixed:Bernoulli | 50 | power80 | `~1` | gradient | 0.722 | 0.844 | 0.8 | ok |
| Fixed:Bernoulli | 200 | power80 | `~1` | gradient | 0.634 | 0.84 | 0.79 | ok |
| Fixed:Bernoulli | 50 | power20 | `~1` | lik_ratio | 0.1 | 0.938 | 0.76 | ok |
| Fixed:Bernoulli | 200 | power20 | `~1` | lik_ratio | 0.104 | 0.962 | 0.78 | ok |
| Fixed:Bernoulli | 50 | power50 | `~1` | lik_ratio | 0.2 | 0.948 | 0.78 | ok |
| Fixed:Bernoulli | 200 | power50 | `~1` | lik_ratio | 0.25 | 0.952 | 0.78 | ok |
| Fixed:Bernoulli | 50 | power80 | `~1` | lik_ratio | 0.362 | 0.938 | 0.805 | ok |
| Fixed:Bernoulli | 200 | power80 | `~1` | lik_ratio | 0.37 | 0.96 | 0.825 | ok |
| Fixed:Bernoulli | 50 | power20 | `~1` | rand | 0.1 |  | 0.95 | ok |
| Fixed:Bernoulli | 200 | power20 | `~1` | rand | 0.106 |  | 0.95 | ok |
| Fixed:Bernoulli | 50 | power50 | `~1` | rand | 0.216 |  | 0.95 | ok |
| Fixed:Bernoulli | 200 | power50 | `~1` | rand | 0.236 |  | 0.95 | ok |
| Fixed:Bernoulli | 50 | power80 | `~1` | rand | 0.384 |  | 0.95 | ok |
| Fixed:Bernoulli | 200 | power80 | `~1` | rand | 0.396 |  | 0.95 | ok |
| Fixed:Bernoulli | 50 | power20 | `~1` | score | 0.092 | 0.946 | 0.76 | ok |
| Fixed:Bernoulli | 200 | power20 | `~1` | score | 0.104 | 0.968 | 0.78 | ok |
| Fixed:Bernoulli | 50 | power50 | `~1` | score | 0.188 | 0.966 | 0.775 | ok |
| Fixed:Bernoulli | 200 | power50 | `~1` | score | 0.248 | 0.952 | 0.78 | ok |
| Fixed:Bernoulli | 50 | power80 | `~1` | score | 0.34 | 0.948 | 0.805 | ok |
| Fixed:Bernoulli | 200 | power80 | `~1` | score | 0.368 | 0.962 | 0.825 | ok |
| Fixed:Bernoulli | 50 | power20 | `~1` | wald | 0.132 | 0.932 | 0.9 | ok |
| Fixed:Bernoulli | 200 | power20 | `~1` | wald | 0.11 | 0.962 | 0.9 | ok |
| Fixed:Bernoulli | 50 | power50 | `~1` | wald | 0.258 | 0.932 | 0.9 | ok |
| Fixed:Bernoulli | 200 | power50 | `~1` | wald | 0.248 | 0.944 | 0.9 | ok |
| Fixed:Bernoulli | 50 | power80 | `~1` | wald | 0.442 | 0.932 | 0.9 | ok |
| Fixed:Bernoulli | 200 | power80 | `~1` | wald | 0.384 | 0.958 | 0.9 | ok |
| Fixed:Bernoulli@0.2 | 50 | power20 | `~.` | gradient | 0.176 | 0.896 | 0.9 | ok |
| Fixed:Bernoulli@0.2 | 200 | power20 | `~.` | gradient | 0.112 | 0.964 | 0.9 | ok |
| Fixed:Bernoulli@0.2 | 50 | power50 | `~.` | gradient | 0.346 | 0.932 | 0.9 | ok |
| Fixed:Bernoulli@0.2 | 200 | power50 | `~.` | gradient | 0.324 | 0.978 | 0.9 | ok |
| Fixed:Bernoulli@0.2 | 50 | power80 | `~.` | gradient | 0.582 | 0.904 | 0.9 | ok |
| Fixed:Bernoulli@0.2 | 200 | power80 | `~.` | gradient | 0.584 | 0.96 | 0.9 | ok |
| Fixed:Bernoulli@0.2 | 50 | power20 | `~.` | lik_ratio | 0.044 | 0.879 | 0.9 | ok |
| Fixed:Bernoulli@0.2 | 200 | power20 | `~.` | lik_ratio | 0.076 | 0.972 | 0.9 | ok |
| Fixed:Bernoulli@0.2 | 50 | power50 | `~.` | lik_ratio | 0.126 | 0.91 | 0.9 | ok |
| Fixed:Bernoulli@0.2 | 200 | power50 | `~.` | lik_ratio | 0.236 | 0.978 | 0.9 | ok |
| Fixed:Bernoulli@0.2 | 50 | power80 | `~.` | lik_ratio | 0.184 | 0.894 | 0.9 | ok |
| Fixed:Bernoulli@0.2 | 200 | power80 | `~.` | lik_ratio | 0.472 | 0.976 | 0.9 | ok |
| Fixed:Bernoulli@0.2 | 50 | power20 | `~.` | rand | 0.114 |  | 0.95 | ok |
| Fixed:Bernoulli@0.2 | 200 | power20 | `~.` | rand | 0.094 |  | 0.95 | ok |
| Fixed:Bernoulli@0.2 | 50 | power50 | `~.` | rand | 0.264 |  | 0.95 | ok |
| Fixed:Bernoulli@0.2 | 200 | power50 | `~.` | rand | 0.298 |  | 0.95 | ok |
| Fixed:Bernoulli@0.2 | 50 | power80 | `~.` | rand | 0.447 |  | 0.95 | ok |
| Fixed:Bernoulli@0.2 | 200 | power80 | `~.` | rand | 0.57 |  | 0.95 | ok |
| Fixed:Bernoulli@0.2 | 50 | power20 | `~.` | score | 0.058 | 0.906 | 0.9 | ok |
| Fixed:Bernoulli@0.2 | 200 | power20 | `~.` | score | 0.082 | 0.974 | 0.9 | ok |
| Fixed:Bernoulli@0.2 | 50 | power50 | `~.` | score | 0.146 | 0.925 | 0.9 | ok |
| Fixed:Bernoulli@0.2 | 200 | power50 | `~.` | score | 0.25 | 0.978 | 0.9 | ok |
| Fixed:Bernoulli@0.2 | 50 | power80 | `~.` | score | 0.224 | 0.914 | 0.9 | ok |
| Fixed:Bernoulli@0.2 | 200 | power80 | `~.` | score | 0.496 | 0.976 | 0.9 | ok |
| Fixed:Bernoulli@0.2 | 50 | power20 | `~.` | wald | 0.201 | 0.885 | 0.9 | ok |
| Fixed:Bernoulli@0.2 | 200 | power20 | `~.` | wald | 0.134 | 0.96 | 0.9 | ok |
| Fixed:Bernoulli@0.2 | 50 | power50 | `~.` | wald | 0.372 | 0.927 | 0.9 | ok |
| Fixed:Bernoulli@0.2 | 200 | power50 | `~.` | wald | 0.336 | 0.952 | 0.9 | ok |
| Fixed:Bernoulli@0.2 | 50 | power80 | `~.` | wald | 0.575 | 0.898 | 0.9 | ok |
| Fixed:Bernoulli@0.2 | 200 | power80 | `~.` | wald | 0.594 | 0.964 | 0.9 | ok |
| Fixed:Bernoulli@0.2 | 50 | power20 | `~1` | gradient | 0.206 | 0.808 | 0.755 | ok |
| Fixed:Bernoulli@0.2 | 200 | power20 | `~1` | gradient | 0.188 | 0.84 | 0.82 | ok |
| Fixed:Bernoulli@0.2 | 50 | power50 | `~1` | gradient | 0.346 | 0.804 | 0.75 | ok |
| Fixed:Bernoulli@0.2 | 200 | power50 | `~1` | gradient | 0.35 | 0.826 | 0.805 | ok |
| Fixed:Bernoulli@0.2 | 50 | power80 | `~1` | gradient | 0.556 | 0.81 | 0.78 | ok |
| Fixed:Bernoulli@0.2 | 200 | power80 | `~1` | gradient | 0.49 | 0.826 | 0.795 | ok |
| Fixed:Bernoulli@0.2 | 50 | power20 | `~1` | lik_ratio | 0.042 | 0.89 | 0.76 | ok |
| Fixed:Bernoulli@0.2 | 200 | power20 | `~1` | lik_ratio | 0.04 | 0.95 | 0.785 | ok |
| Fixed:Bernoulli@0.2 | 50 | power50 | `~1` | lik_ratio | 0.042 | 0.908 | 0.745 | ok |
| Fixed:Bernoulli@0.2 | 200 | power50 | `~1` | lik_ratio | 0.092 | 0.95 | 0.805 | ok |
| Fixed:Bernoulli@0.2 | 50 | power80 | `~1` | lik_ratio | 0.074 | 0.922 | 0.785 | ok |
| Fixed:Bernoulli@0.2 | 200 | power80 | `~1` | lik_ratio | 0.144 | 0.964 | 0.795 | ok |
| Fixed:Bernoulli@0.2 | 50 | power20 | `~1` | rand | 0.078 |  | 0.95 | ok |
| Fixed:Bernoulli@0.2 | 200 | power20 | `~1` | rand | 0.082 |  | 0.95 | ok |
| Fixed:Bernoulli@0.2 | 50 | power50 | `~1` | rand | 0.172 |  | 0.95 | ok |
| Fixed:Bernoulli@0.2 | 200 | power50 | `~1` | rand | 0.18 |  | 0.95 | ok |
| Fixed:Bernoulli@0.2 | 50 | power80 | `~1` | rand | 0.296 |  | 0.95 | ok |
| Fixed:Bernoulli@0.2 | 200 | power80 | `~1` | rand | 0.266 |  | 0.95 | ok |
| Fixed:Bernoulli@0.2 | 50 | power20 | `~1` | score | 0.038 | 0.928 | 0.81 | ok |
| Fixed:Bernoulli@0.2 | 200 | power20 | `~1` | score | 0.05 | 0.95 | 0.82 | ok |
| Fixed:Bernoulli@0.2 | 50 | power50 | `~1` | score | 0.052 | 0.922 | 0.8 | ok |
| Fixed:Bernoulli@0.2 | 200 | power50 | `~1` | score | 0.11 | 0.948 | 0.805 | ok |
| Fixed:Bernoulli@0.2 | 50 | power80 | `~1` | score | 0.13 | 0.942 | 0.79 | ok |
| Fixed:Bernoulli@0.2 | 200 | power80 | `~1` | score | 0.158 | 0.964 | 0.8 | ok |
| Fixed:Bernoulli@0.2 | 50 | power20 | `~1` | wald | 0.148 | 0.892 | 0.9 | ok |
| Fixed:Bernoulli@0.2 | 200 | power20 | `~1` | wald | 0.08 | 0.95 | 0.9 | ok |
| Fixed:Bernoulli@0.2 | 50 | power50 | `~1` | wald | 0.222 | 0.898 | 0.9 | ok |
| Fixed:Bernoulli@0.2 | 200 | power50 | `~1` | wald | 0.2 | 0.942 | 0.9 | ok |
| Fixed:Bernoulli@0.2 | 50 | power80 | `~1` | wald | 0.354 | 0.914 | 0.9 | ok |
| Fixed:Bernoulli@0.2 | 200 | power80 | `~1` | wald | 0.276 | 0.948 | 0.9 | ok |
| Fixed:BinaryMatch | 50 | power20 | `~.` | gradient | 0.206 | 0.912 | 0.9 | ok |
| Fixed:BinaryMatch | 200 | power20 | `~.` | gradient | 0.166 | 0.946 | 0.9 | ok |
| Fixed:BinaryMatch | 50 | power50 | `~.` | gradient | 0.486 | 0.916 | 0.9 | ok |
| Fixed:BinaryMatch | 200 | power50 | `~.` | gradient | 0.468 | 0.95 | 0.9 | ok |
| Fixed:BinaryMatch | 50 | power80 | `~.` | gradient | 0.836 | 0.932 | 0.9 | ok |
| Fixed:BinaryMatch | 200 | power80 | `~.` | gradient | 0.866 | 0.956 | 0.9 | ok |
| Fixed:BinaryMatch | 50 | power20 | `~.` | lik_ratio | 0.1 | 0.955 | 0.9 | ok |
| Fixed:BinaryMatch | 200 | power20 | `~.` | lik_ratio | 0.148 | 0.954 | 0.9 | ok |
| Fixed:BinaryMatch | 50 | power50 | `~.` | lik_ratio | 0.322 | 0.963 | 0.9 | ok |
| Fixed:BinaryMatch | 200 | power50 | `~.` | lik_ratio | 0.44 | 0.972 | 0.9 | ok |
| Fixed:BinaryMatch | 50 | power80 | `~.` | lik_ratio | 0.66 | 0.958 | 0.9 | ok |
| Fixed:BinaryMatch | 200 | power80 | `~.` | lik_ratio | 0.838 | 0.972 | 0.9 | ok |
| Fixed:BinaryMatch | 50 | power20 | `~.` | rand | 0.126 |  | 0.95 | ok |
| Fixed:BinaryMatch | 200 | power20 | `~.` | rand | 0.156 |  | 0.95 | ok |
| Fixed:BinaryMatch | 50 | power50 | `~.` | rand | 0.326 |  | 0.95 | ok |
| Fixed:BinaryMatch | 200 | power50 | `~.` | rand | 0.45 |  | 0.95 | ok |
| Fixed:BinaryMatch | 50 | power80 | `~.` | rand | 0.71 |  | 0.95 | ok |
| Fixed:BinaryMatch | 200 | power80 | `~.` | rand | 0.838 |  | 0.95 | ok |
| Fixed:BinaryMatch | 50 | power20 | `~.` | score | 0.118 | 0.964 | 0.9 | ok |
| Fixed:BinaryMatch | 200 | power20 | `~.` | score | 0.148 | 0.956 | 0.9 | ok |
| Fixed:BinaryMatch | 50 | power50 | `~.` | score | 0.322 | 0.965 | 0.9 | ok |
| Fixed:BinaryMatch | 200 | power50 | `~.` | score | 0.444 | 0.97 | 0.9 | ok |
| Fixed:BinaryMatch | 50 | power80 | `~.` | score | 0.672 | 0.974 | 0.9 | ok |
| Fixed:BinaryMatch | 200 | power80 | `~.` | score | 0.836 | 0.972 | 0.9 | ok |
| Fixed:BinaryMatch | 50 | power20 | `~.` | wald | 0.156 | 0.929 | 0.9 | ok |
| Fixed:BinaryMatch | 200 | power20 | `~.` | wald | 0.146 | 0.964 | 0.9 | ok |
| Fixed:BinaryMatch | 50 | power50 | `~.` | wald | 0.398 | 0.941 | 0.9 | ok |
| Fixed:BinaryMatch | 200 | power50 | `~.` | wald | 0.438 | 0.97 | 0.9 | ok |
| Fixed:BinaryMatch | 50 | power80 | `~.` | wald | 0.742 | 0.944 | 0.9 | ok |
| Fixed:BinaryMatch | 200 | power80 | `~.` | wald | 0.83 | 0.97 | 0.9 | ok |
| Fixed:BinaryMatch | 50 | power20 | `~1` | gradient | 0.232 | 0.866 | 0.9 | ok |
| Fixed:BinaryMatch | 200 | power20 | `~1` | gradient | 0.214 | 0.912 | 0.9 | ok |
| Fixed:BinaryMatch | 50 | power50 | `~1` | gradient | 0.42 | 0.876 | 0.9 | ok |
| Fixed:BinaryMatch | 200 | power50 | `~1` | gradient | 0.458 | 0.874 | 0.825 | ok |
| Fixed:BinaryMatch | 50 | power80 | `~1` | gradient | 0.746 | 0.88 | 0.9 | ok |
| Fixed:BinaryMatch | 200 | power80 | `~1` | gradient | 0.712 | 0.888 | 0.845 | ok |
| Fixed:BinaryMatch | 50 | power20 | `~1` | lik_ratio | 0.056 | 0.958 | 0.9 | ok |
| Fixed:BinaryMatch | 200 | power20 | `~1` | lik_ratio | 0.062 | 0.986 | 0.9 | ok |
| Fixed:BinaryMatch | 50 | power50 | `~1` | lik_ratio | 0.15 | 0.976 | 0.9 | ok |
| Fixed:BinaryMatch | 200 | power50 | `~1` | lik_ratio | 0.198 | 0.982 | 0.825 | ok |
| Fixed:BinaryMatch | 50 | power80 | `~1` | lik_ratio | 0.364 | 0.984 | 0.9 | ok |
| Fixed:BinaryMatch | 200 | power80 | `~1` | lik_ratio | 0.422 | 0.976 | 0.845 | ok |
| Fixed:BinaryMatch | 50 | power20 | `~1` | rand | 0.096 |  | 0.95 | ok |
| Fixed:BinaryMatch | 200 | power20 | `~1` | rand | 0.13 |  | 0.95 | ok |
| Fixed:BinaryMatch | 50 | power50 | `~1` | rand | 0.222 |  | 0.95 | ok |
| Fixed:BinaryMatch | 200 | power50 | `~1` | rand | 0.306 |  | 0.95 | ok |
| Fixed:BinaryMatch | 50 | power80 | `~1` | rand | 0.478 |  | 0.95 | ok |
| Fixed:BinaryMatch | 200 | power80 | `~1` | rand | 0.55 |  | 0.95 | ok |
| Fixed:BinaryMatch | 50 | power20 | `~1` | score | 0.054 | 0.97 | 0.9 | ok |
| Fixed:BinaryMatch | 200 | power20 | `~1` | score | 0.062 | 0.986 | 0.9 | ok |
| Fixed:BinaryMatch | 50 | power50 | `~1` | score | 0.142 | 0.98 | 0.9 | ok |
| Fixed:BinaryMatch | 200 | power50 | `~1` | score | 0.198 | 0.982 | 0.83 | ok |
| Fixed:BinaryMatch | 50 | power80 | `~1` | score | 0.352 | 0.986 | 0.9 | ok |
| Fixed:BinaryMatch | 200 | power80 | `~1` | score | 0.42 | 0.974 | 0.845 | ok |
| Fixed:BinaryMatch | 50 | power20 | `~1` | wald | 0.116 | 0.938 | 0.9 | ok |
| Fixed:BinaryMatch | 200 | power20 | `~1` | wald | 0.138 | 0.966 | 0.9 | ok |
| Fixed:BinaryMatch | 50 | power50 | `~1` | wald | 0.266 | 0.95 | 0.9 | ok |
| Fixed:BinaryMatch | 200 | power50 | `~1` | wald | 0.322 | 0.94 | 0.9 | ok |
| Fixed:BinaryMatch | 50 | power80 | `~1` | wald | 0.528 | 0.96 | 0.9 | ok |
| Fixed:BinaryMatch | 200 | power80 | `~1` | wald | 0.548 | 0.948 | 0.9 | ok |
| Fixed:Blocking | 50 | power20 | `~.` | gradient | 0.204 | 0.888 | 0.9 | ok |
| Fixed:Blocking | 200 | power20 | `~.` | gradient | 0.178 | 0.952 | 0.9 | ok |
| Fixed:Blocking | 50 | power50 | `~.` | gradient | 0.46 | 0.906 | 0.9 | ok |
| Fixed:Blocking | 200 | power50 | `~.` | gradient | 0.47 | 0.964 | 0.9 | ok |
| Fixed:Blocking | 50 | power80 | `~.` | gradient | 0.778 | 0.926 | 0.9 | ok |
| Fixed:Blocking | 200 | power80 | `~.` | gradient | 0.846 | 0.964 | 0.9 | ok |
| Fixed:Blocking | 50 | power20 | `~.` | lik_ratio | 0.114 | 0.931 | 0.9 | ok |
| Fixed:Blocking | 200 | power20 | `~.` | lik_ratio | 0.164 | 0.954 | 0.9 | ok |
| Fixed:Blocking | 50 | power50 | `~.` | lik_ratio | 0.314 | 0.949 | 0.9 | ok |
| Fixed:Blocking | 200 | power50 | `~.` | lik_ratio | 0.466 | 0.972 | 0.9 | ok |
| Fixed:Blocking | 50 | power80 | `~.` | lik_ratio | 0.595 | 0.961 | 0.9 | ok |
| Fixed:Blocking | 200 | power80 | `~.` | lik_ratio | 0.824 | 0.964 | 0.9 | ok |
| Fixed:Blocking | 50 | power20 | `~.` | rand | 0.142 |  | 0.95 | ok |
| Fixed:Blocking | 200 | power20 | `~.` | rand | 0.174 |  | 0.95 | ok |
| Fixed:Blocking | 50 | power50 | `~.` | rand | 0.341 |  | 0.95 | ok |
| Fixed:Blocking | 200 | power50 | `~.` | rand | 0.47 |  | 0.95 | ok |
| Fixed:Blocking | 50 | power80 | `~.` | rand | 0.707 |  | 0.95 | ok |
| Fixed:Blocking | 200 | power80 | `~.` | rand | 0.832 |  | 0.95 | ok |
| Fixed:Blocking | 50 | power20 | `~.` | score | 0.124 | 0.948 | 0.9 | ok |
| Fixed:Blocking | 200 | power20 | `~.` | score | 0.166 | 0.956 | 0.9 | ok |
| Fixed:Blocking | 50 | power50 | `~.` | score | 0.312 | 0.965 | 0.9 | ok |
| Fixed:Blocking | 200 | power50 | `~.` | score | 0.458 | 0.972 | 0.9 | ok |
| Fixed:Blocking | 50 | power80 | `~.` | score | 0.597 | 0.961 | 0.9 | ok |
| Fixed:Blocking | 200 | power80 | `~.` | score | 0.82 | 0.964 | 0.9 | ok |
| Fixed:Blocking | 50 | power20 | `~.` | wald | 0.196 | 0.903 | 0.9 | ok |
| Fixed:Blocking | 200 | power20 | `~.` | wald | 0.176 | 0.952 | 0.9 | ok |
| Fixed:Blocking | 50 | power50 | `~.` | wald | 0.421 | 0.928 | 0.9 | ok |
| Fixed:Blocking | 200 | power50 | `~.` | wald | 0.486 | 0.968 | 0.9 | ok |
| Fixed:Blocking | 50 | power80 | `~.` | wald | 0.727 | 0.941 | 0.9 | ok |
| Fixed:Blocking | 200 | power80 | `~.` | wald | 0.83 | 0.962 | 0.9 | ok |
| Fixed:Blocking | 50 | power20 | `~1` | gradient | 0.276 | 0.844 | 0.815 | ok |
| Fixed:Blocking | 200 | power20 | `~1` | gradient | 0.248 | 0.828 | 0.775 | ok |
| Fixed:Blocking | 50 | power50 | `~1` | gradient | 0.456 | 0.83 | 0.775 | ok |
| Fixed:Blocking | 200 | power50 | `~1` | gradient | 0.456 | 0.852 | 0.825 | ok |
| Fixed:Blocking | 50 | power80 | `~1` | gradient | 0.702 | 0.818 | 0.765 | ok |
| Fixed:Blocking | 200 | power80 | `~1` | gradient | 0.69 | 0.822 | 0.77 | ok |
| Fixed:Blocking | 50 | power20 | `~1` | lik_ratio | 0.078 | 0.936 | 0.815 | ok |
| Fixed:Blocking | 200 | power20 | `~1` | lik_ratio | 0.104 | 0.954 | 0.775 | ok |
| Fixed:Blocking | 50 | power50 | `~1` | lik_ratio | 0.172 | 0.958 | 0.815 | ok |
| Fixed:Blocking | 200 | power50 | `~1` | lik_ratio | 0.264 | 0.952 | 0.825 | ok |
| Fixed:Blocking | 50 | power80 | `~1` | lik_ratio | 0.378 | 0.958 | 0.77 | ok |
| Fixed:Blocking | 200 | power80 | `~1` | lik_ratio | 0.422 | 0.954 | 0.765 | ok |
| Fixed:Blocking | 50 | power20 | `~1` | rand | 0.096 |  | 0.95 | ok |
| Fixed:Blocking | 200 | power20 | `~1` | rand | 0.116 |  | 0.95 | ok |
| Fixed:Blocking | 50 | power50 | `~1` | rand | 0.198 |  | 0.95 | ok |
| Fixed:Blocking | 200 | power50 | `~1` | rand | 0.27 |  | 0.95 | ok |
| Fixed:Blocking | 50 | power80 | `~1` | rand | 0.382 |  | 0.95 | ok |
| Fixed:Blocking | 200 | power80 | `~1` | rand | 0.442 |  | 0.95 | ok |
| Fixed:Blocking | 50 | power20 | `~1` | score | 0.07 | 0.952 | 0.82 | ok |
| Fixed:Blocking | 200 | power20 | `~1` | score | 0.104 | 0.954 | 0.77 | ok |
| Fixed:Blocking | 50 | power50 | `~1` | score | 0.152 | 0.964 | 0.815 | ok |
| Fixed:Blocking | 200 | power50 | `~1` | score | 0.264 | 0.954 | 0.825 | ok |
| Fixed:Blocking | 50 | power80 | `~1` | score | 0.36 | 0.954 | 0.77 | ok |
| Fixed:Blocking | 200 | power80 | `~1` | score | 0.42 | 0.954 | 0.77 | ok |
| Fixed:Blocking | 50 | power20 | `~1` | wald | 0.132 | 0.934 | 0.9 | ok |
| Fixed:Blocking | 200 | power20 | `~1` | wald | 0.116 | 0.944 | 0.9 | ok |
| Fixed:Blocking | 50 | power50 | `~1` | wald | 0.238 | 0.952 | 0.9 | ok |
| Fixed:Blocking | 200 | power50 | `~1` | wald | 0.276 | 0.948 | 0.9 | ok |
| Fixed:Blocking | 50 | power80 | `~1` | wald | 0.454 | 0.938 | 0.9 | ok |
| Fixed:Blocking | 200 | power80 | `~1` | wald | 0.43 | 0.94 | 0.9 | ok |
| Fixed:Blocking@0.2 | 50 | power20 | `~.` | gradient | 0.178 | 0.886 | 0.9 | ok |
| Fixed:Blocking@0.2 | 200 | power20 | `~.` | gradient | 0.132 | 0.952 | 0.9 | ok |
| Fixed:Blocking@0.2 | 50 | power50 | `~.` | gradient | 0.371 | 0.888 | 0.9 | ok |
| Fixed:Blocking@0.2 | 200 | power50 | `~.` | gradient | 0.342 | 0.958 | 0.9 | ok |
| Fixed:Blocking@0.2 | 50 | power80 | `~.` | gradient | 0.644 | 0.932 | 0.9 | ok |
| Fixed:Blocking@0.2 | 200 | power80 | `~.` | gradient | 0.622 | 0.94 | 0.9 | ok |
| Fixed:Blocking@0.2 | 50 | power20 | `~.` | lik_ratio | 0.0421 | 0.875 | 0.9 | ok |
| Fixed:Blocking@0.2 | 200 | power20 | `~.` | lik_ratio | 0.074 | 0.97 | 0.9 | ok |
| Fixed:Blocking@0.2 | 50 | power50 | `~.` | lik_ratio | 0.0842 | 0.877 | 0.9 | ok |
| Fixed:Blocking@0.2 | 200 | power50 | `~.` | lik_ratio | 0.248 | 0.958 | 0.9 | ok |
| Fixed:Blocking@0.2 | 50 | power80 | `~.` | lik_ratio | 0.2 | 0.924 | 0.9 | ok |
| Fixed:Blocking@0.2 | 200 | power80 | `~.` | lik_ratio | 0.532 | 0.944 | 0.9 | ok |
| Fixed:Blocking@0.2 | 50 | power20 | `~.` | rand | 0.108 |  | 0.95 | ok |
| Fixed:Blocking@0.2 | 200 | power20 | `~.` | rand | 0.138 |  | 0.95 | ok |
| Fixed:Blocking@0.2 | 50 | power50 | `~.` | rand | 0.281 |  | 0.95 | ok |
| Fixed:Blocking@0.2 | 200 | power50 | `~.` | rand | 0.344 |  | 0.95 | ok |
| Fixed:Blocking@0.2 | 50 | power80 | `~.` | rand | 0.499 |  | 0.95 | ok |
| Fixed:Blocking@0.2 | 200 | power80 | `~.` | rand | 0.634 |  | 0.95 | ok |
| Fixed:Blocking@0.2 | 50 | power20 | `~.` | score | 0.0581 | 0.898 | 0.9 | ok |
| Fixed:Blocking@0.2 | 200 | power20 | `~.` | score | 0.086 | 0.968 | 0.9 | ok |
| Fixed:Blocking@0.2 | 50 | power50 | `~.` | score | 0.13 | 0.906 | 0.9 | ok |
| Fixed:Blocking@0.2 | 200 | power50 | `~.` | score | 0.276 | 0.96 | 0.9 | ok |
| Fixed:Blocking@0.2 | 50 | power80 | `~.` | score | 0.258 | 0.941 | 0.9 | ok |
| Fixed:Blocking@0.2 | 200 | power80 | `~.` | score | 0.558 | 0.952 | 0.9 | ok |
| Fixed:Blocking@0.2 | 50 | power20 | `~.` | wald | 0.182 | 0.881 | 0.9 | ok |
| Fixed:Blocking@0.2 | 200 | power20 | `~.` | wald | 0.146 | 0.952 | 0.9 | ok |
| Fixed:Blocking@0.2 | 50 | power50 | `~.` | wald | 0.413 | 0.897 | 0.9 | ok |
| Fixed:Blocking@0.2 | 200 | power50 | `~.` | wald | 0.378 | 0.944 | 0.9 | ok |
| Fixed:Blocking@0.2 | 50 | power80 | `~.` | wald | 0.644 | 0.925 | 0.9 | ok |
| Fixed:Blocking@0.2 | 200 | power80 | `~.` | wald | 0.676 | 0.932 | 0.9 | ok |
| Fixed:Blocking@0.2 | 50 | power20 | `~1` | gradient | 0.206 | 0.86 | 0.9 | ok |
| Fixed:Blocking@0.2 | 200 | power20 | `~1` | gradient | 0.25 | 0.852 | 0.825 | ok |
| Fixed:Blocking@0.2 | 50 | power50 | `~1` | gradient | 0.362 | 0.818 | 0.79 | ok |
| Fixed:Blocking@0.2 | 200 | power50 | `~1` | gradient | 0.356 | 0.836 | 0.815 | ok |
| Fixed:Blocking@0.2 | 50 | power80 | `~1` | gradient | 0.52 | 0.806 | 0.75 | ok |
| Fixed:Blocking@0.2 | 200 | power80 | `~1` | gradient | 0.514 | 0.838 | 0.805 | ok |
| Fixed:Blocking@0.2 | 50 | power20 | `~1` | lik_ratio | 0.022 | 0.926 | 0.9 | ok |
| Fixed:Blocking@0.2 | 200 | power20 | `~1` | lik_ratio | 0.036 | 0.95 | 0.83 | ok |
| Fixed:Blocking@0.2 | 50 | power50 | `~1` | lik_ratio | 0.026 | 0.93 | 0.795 | ok |
| Fixed:Blocking@0.2 | 200 | power50 | `~1` | lik_ratio | 0.072 | 0.956 | 0.78 | ok |
| Fixed:Blocking@0.2 | 50 | power80 | `~1` | lik_ratio | 0.058 | 0.916 | 0.755 | ok |
| Fixed:Blocking@0.2 | 200 | power80 | `~1` | lik_ratio | 0.152 | 0.964 | 0.805 | ok |
| Fixed:Blocking@0.2 | 50 | power20 | `~1` | rand | 0.082 |  | 0.95 | ok |
| Fixed:Blocking@0.2 | 200 | power20 | `~1` | rand | 0.092 |  | 0.95 | ok |
| Fixed:Blocking@0.2 | 50 | power50 | `~1` | rand | 0.188 |  | 0.95 | ok |
| Fixed:Blocking@0.2 | 200 | power50 | `~1` | rand | 0.2 |  | 0.95 | ok |
| Fixed:Blocking@0.2 | 50 | power80 | `~1` | rand | 0.328 |  | 0.95 | ok |
| Fixed:Blocking@0.2 | 200 | power80 | `~1` | rand | 0.328 |  | 0.95 | ok |
| Fixed:Blocking@0.2 | 50 | power20 | `~1` | score | 0.014 | 0.954 | 0.9 | ok |
| Fixed:Blocking@0.2 | 200 | power20 | `~1` | score | 0.046 | 0.95 | 0.795 | ok |
| Fixed:Blocking@0.2 | 50 | power50 | `~1` | score | 0.046 | 0.962 | 0.76 | ok |
| Fixed:Blocking@0.2 | 200 | power50 | `~1` | score | 0.088 | 0.958 | 0.775 | ok |
| Fixed:Blocking@0.2 | 50 | power80 | `~1` | score | 0.092 | 0.948 | 0.8 | ok |
| Fixed:Blocking@0.2 | 200 | power80 | `~1` | score | 0.194 | 0.962 | 0.805 | ok |
| Fixed:Blocking@0.2 | 50 | power20 | `~1` | wald | 0.116 | 0.934 | 0.9 | ok |
| Fixed:Blocking@0.2 | 200 | power20 | `~1` | wald | 0.084 | 0.94 | 0.9 | ok |
| Fixed:Blocking@0.2 | 50 | power50 | `~1` | wald | 0.218 | 0.922 | 0.9 | ok |
| Fixed:Blocking@0.2 | 200 | power50 | `~1` | wald | 0.186 | 0.952 | 0.9 | ok |
| Fixed:Blocking@0.2 | 50 | power80 | `~1` | wald | 0.372 | 0.926 | 0.9 | ok |
| Fixed:Blocking@0.2 | 200 | power80 | `~1` | wald | 0.318 | 0.954 | 0.9 | ok |
| Fixed:Greedy | 50 | power20 | `~.` | gradient | 0.26 | 0.904 | 0.9 | ok |
| Fixed:Greedy | 200 | power20 | `~.` | gradient | 0.156 | 0.948 | 0.9 | ok |
| Fixed:Greedy | 50 | power50 | `~.` | gradient | 0.508 | 0.926 | 0.9 | ok |
| Fixed:Greedy | 200 | power50 | `~.` | gradient | 0.492 | 0.962 | 0.9 | ok |
| Fixed:Greedy | 50 | power80 | `~.` | gradient | 0.816 | 0.93 | 0.9 | ok |
| Fixed:Greedy | 200 | power80 | `~.` | gradient | 0.82 | 0.974 | 0.9 | ok |
| Fixed:Greedy | 50 | power20 | `~.` | lik_ratio | 0.138 | 0.94 | 0.9 | ok |
| Fixed:Greedy | 200 | power20 | `~.` | lik_ratio | 0.13 | 0.962 | 0.9 | ok |
| Fixed:Greedy | 50 | power50 | `~.` | lik_ratio | 0.344 | 0.947 | 0.9 | ok |
| Fixed:Greedy | 200 | power50 | `~.` | lik_ratio | 0.476 | 0.974 | 0.9 | ok |
| Fixed:Greedy | 50 | power80 | `~.` | lik_ratio | 0.63 | 0.949 | 0.9 | ok |
| Fixed:Greedy | 200 | power80 | `~.` | lik_ratio | 0.81 | 0.974 | 0.9 | ok |
| Fixed:Greedy | 50 | power20 | `~.` | rand | 0.174 |  | 0.95 | ok |
| Fixed:Greedy | 200 | power20 | `~.` | rand | 0.128 |  | 0.95 | ok |
| Fixed:Greedy | 50 | power50 | `~.` | rand | 0.415 |  | 0.95 | ok |
| Fixed:Greedy | 200 | power50 | `~.` | rand | 0.486 |  | 0.95 | ok |
| Fixed:Greedy | 50 | power80 | `~.` | rand | 0.724 |  | 0.95 | ok |
| Fixed:Greedy | 200 | power80 | `~.` | rand | 0.82 |  | 0.95 | ok |
| Fixed:Greedy | 50 | power20 | `~.` | score | 0.142 | 0.948 | 0.9 | ok |
| Fixed:Greedy | 200 | power20 | `~.` | score | 0.126 | 0.962 | 0.9 | ok |
| Fixed:Greedy | 50 | power50 | `~.` | score | 0.34 | 0.959 | 0.9 | ok |
| Fixed:Greedy | 200 | power50 | `~.` | score | 0.468 | 0.974 | 0.9 | ok |
| Fixed:Greedy | 50 | power80 | `~.` | score | 0.634 | 0.956 | 0.9 | ok |
| Fixed:Greedy | 200 | power80 | `~.` | score | 0.81 | 0.972 | 0.9 | ok |
| Fixed:Greedy | 50 | power20 | `~.` | wald | 0.222 | 0.917 | 0.9 | ok |
| Fixed:Greedy | 200 | power20 | `~.` | wald | 0.148 | 0.954 | 0.9 | ok |
| Fixed:Greedy | 50 | power50 | `~.` | wald | 0.454 | 0.929 | 0.9 | ok |
| Fixed:Greedy | 200 | power50 | `~.` | wald | 0.49 | 0.974 | 0.9 | ok |
| Fixed:Greedy | 50 | power80 | `~.` | wald | 0.758 | 0.929 | 0.9 | ok |
| Fixed:Greedy | 200 | power80 | `~.` | wald | 0.81 | 0.97 | 0.9 | ok |
| Fixed:Greedy | 50 | power20 | `~1` | gradient | 0.248 | 0.852 | 0.9 | ok |
| Fixed:Greedy | 200 | power20 | `~1` | gradient | 0.212 | 0.9 | 0.87 | ok |
| Fixed:Greedy | 50 | power50 | `~1` | gradient | 0.478 | 0.902 | 0.9 | ok |
| Fixed:Greedy | 200 | power50 | `~1` | gradient | 0.43 | 0.896 | 0.875 | ok |
| Fixed:Greedy | 50 | power80 | `~1` | gradient | 0.708 | 0.89 | 0.9 | ok |
| Fixed:Greedy | 200 | power80 | `~1` | gradient | 0.68 | 0.882 | 0.835 | ok |
| Fixed:Greedy | 50 | power20 | `~1` | lik_ratio | 0.084 | 0.962 | 0.9 | ok |
| Fixed:Greedy | 200 | power20 | `~1` | lik_ratio | 0.058 | 0.974 | 0.875 | ok |
| Fixed:Greedy | 50 | power50 | `~1` | lik_ratio | 0.162 | 0.98 | 0.9 | ok |
| Fixed:Greedy | 200 | power50 | `~1` | lik_ratio | 0.186 | 0.982 | 0.875 | ok |
| Fixed:Greedy | 50 | power80 | `~1` | lik_ratio | 0.368 | 0.978 | 0.9 | ok |
| Fixed:Greedy | 200 | power80 | `~1` | lik_ratio | 0.392 | 0.99 | 0.835 | ok |
| Fixed:Greedy | 50 | power20 | `~1` | rand | 0.132 |  | 0.95 | ok |
| Fixed:Greedy | 200 | power20 | `~1` | rand | 0.112 |  | 0.95 | ok |
| Fixed:Greedy | 50 | power50 | `~1` | rand | 0.27 |  | 0.95 | ok |
| Fixed:Greedy | 200 | power50 | `~1` | rand | 0.292 |  | 0.95 | ok |
| Fixed:Greedy | 50 | power80 | `~1` | rand | 0.514 |  | 0.95 | ok |
| Fixed:Greedy | 200 | power80 | `~1` | rand | 0.498 |  | 0.95 | ok |
| Fixed:Greedy | 50 | power20 | `~1` | score | 0.082 | 0.972 | 0.9 | ok |
| Fixed:Greedy | 200 | power20 | `~1` | score | 0.058 | 0.974 | 0.875 | ok |
| Fixed:Greedy | 50 | power50 | `~1` | score | 0.148 | 0.98 | 0.9 | ok |
| Fixed:Greedy | 200 | power50 | `~1` | score | 0.182 | 0.984 | 0.875 | ok |
| Fixed:Greedy | 50 | power80 | `~1` | score | 0.352 | 0.982 | 0.9 | ok |
| Fixed:Greedy | 200 | power80 | `~1` | score | 0.386 | 0.99 | 0.84 | ok |
| Fixed:Greedy | 50 | power20 | `~1` | wald | 0.12 | 0.974 | 0.9 | ok |
| Fixed:Greedy | 200 | power20 | `~1` | wald | 0.068 | 0.972 | 0.9 | ok |
| Fixed:Greedy | 50 | power50 | `~1` | wald | 0.226 | 0.976 | 0.9 | ok |
| Fixed:Greedy | 200 | power50 | `~1` | wald | 0.19 | 0.974 | 0.9 | ok |
| Fixed:Greedy | 50 | power80 | `~1` | wald | 0.452 | 0.972 | 0.9 | ok |
| Fixed:Greedy | 200 | power80 | `~1` | wald | 0.414 | 0.984 | 0.9 | ok |
| Fixed:Greedy@0.2 | 50 | power20 | `~.` | gradient | 0.196 | 0.91 | 0.9 | ok |
| Fixed:Greedy@0.2 | 200 | power20 | `~.` | gradient | 0.112 | 0.946 | 0.9 | ok |
| Fixed:Greedy@0.2 | 50 | power50 | `~.` | gradient | 0.38 | 0.894 | 0.9 | ok |
| Fixed:Greedy@0.2 | 200 | power50 | `~.` | gradient | 0.33 | 0.954 | 0.9 | ok |
| Fixed:Greedy@0.2 | 50 | power80 | `~.` | gradient | 0.672 | 0.926 | 0.9 | ok |
| Fixed:Greedy@0.2 | 200 | power80 | `~.` | gradient | 0.678 | 0.938 | 0.9 | ok |
| Fixed:Greedy@0.2 | 50 | power20 | `~.` | lik_ratio | 0.0561 | 0.898 | 0.9 | ok |
| Fixed:Greedy@0.2 | 200 | power20 | `~.` | lik_ratio | 0.084 | 0.95 | 0.9 | ok |
| Fixed:Greedy@0.2 | 50 | power50 | `~.` | lik_ratio | 0.096 | 0.895 | 0.9 | ok |
| Fixed:Greedy@0.2 | 200 | power50 | `~.` | lik_ratio | 0.246 | 0.966 | 0.9 | ok |
| Fixed:Greedy@0.2 | 50 | power80 | `~.` | lik_ratio | 0.2 | 0.915 | 0.9 | ok |
| Fixed:Greedy@0.2 | 200 | power80 | `~.` | lik_ratio | 0.546 | 0.956 | 0.9 | ok |
| Fixed:Greedy@0.2 | 50 | power20 | `~.` | rand | 0.158 |  | 0.95 | ok |
| Fixed:Greedy@0.2 | 200 | power20 | `~.` | rand | 0.114 |  | 0.95 | ok |
| Fixed:Greedy@0.2 | 50 | power50 | `~.` | rand | 0.301 |  | 0.95 | ok |
| Fixed:Greedy@0.2 | 200 | power50 | `~.` | rand | 0.302 |  | 0.95 | ok |
| Fixed:Greedy@0.2 | 50 | power80 | `~.` | rand | 0.526 |  | 0.95 | ok |
| Fixed:Greedy@0.2 | 200 | power80 | `~.` | rand | 0.668 |  | 0.95 | ok |
| Fixed:Greedy@0.2 | 50 | power20 | `~.` | score | 0.0721 | 0.919 | 0.9 | ok |
| Fixed:Greedy@0.2 | 200 | power20 | `~.` | score | 0.092 | 0.952 | 0.9 | ok |
| Fixed:Greedy@0.2 | 50 | power50 | `~.` | score | 0.154 | 0.925 | 0.9 | ok |
| Fixed:Greedy@0.2 | 200 | power50 | `~.` | score | 0.27 | 0.964 | 0.9 | ok |
| Fixed:Greedy@0.2 | 50 | power80 | `~.` | score | 0.276 | 0.933 | 0.9 | ok |
| Fixed:Greedy@0.2 | 200 | power80 | `~.` | score | 0.584 | 0.958 | 0.9 | ok |
| Fixed:Greedy@0.2 | 50 | power20 | `~.` | wald | 0.234 | 0.909 | 0.9 | ok |
| Fixed:Greedy@0.2 | 200 | power20 | `~.` | wald | 0.138 | 0.94 | 0.9 | ok |
| Fixed:Greedy@0.2 | 50 | power50 | `~.` | wald | 0.428 | 0.902 | 0.9 | ok |
| Fixed:Greedy@0.2 | 200 | power50 | `~.` | wald | 0.37 | 0.942 | 0.9 | ok |
| Fixed:Greedy@0.2 | 50 | power80 | `~.` | wald | 0.691 | 0.925 | 0.9 | ok |
| Fixed:Greedy@0.2 | 200 | power80 | `~.` | wald | 0.692 | 0.954 | 0.9 | ok |
| Fixed:Greedy@0.2 | 50 | power20 | `~1` | gradient | 0.22 | 0.864 | 0.9 | ok |
| Fixed:Greedy@0.2 | 200 | power20 | `~1` | gradient | 0.194 | 0.868 | 0.9 | ok |
| Fixed:Greedy@0.2 | 50 | power50 | `~1` | gradient | 0.34 | 0.868 | 0.9 | ok |
| Fixed:Greedy@0.2 | 200 | power50 | `~1` | gradient | 0.308 | 0.884 | 0.9 | ok |
| Fixed:Greedy@0.2 | 50 | power80 | `~1` | gradient | 0.546 | 0.882 | 0.9 | ok |
| Fixed:Greedy@0.2 | 200 | power80 | `~1` | gradient | 0.558 | 0.852 | 0.9 | ok |
| Fixed:Greedy@0.2 | 50 | power20 | `~1` | lik_ratio | 0.028 | 0.928 | 0.9 | ok |
| Fixed:Greedy@0.2 | 200 | power20 | `~1` | lik_ratio | 0.022 | 0.974 | 0.9 | ok |
| Fixed:Greedy@0.2 | 50 | power50 | `~1` | lik_ratio | 0.01 | 0.958 | 0.9 | ok |
| Fixed:Greedy@0.2 | 200 | power50 | `~1` | lik_ratio | 0.04 | 0.972 | 0.9 | ok |
| Fixed:Greedy@0.2 | 50 | power80 | `~1` | lik_ratio | 0.034 | 0.958 | 0.9 | ok |
| Fixed:Greedy@0.2 | 200 | power80 | `~1` | lik_ratio | 0.116 | 0.98 | 0.9 | ok |
| Fixed:Greedy@0.2 | 50 | power20 | `~1` | rand | 0.118 |  | 0.95 | ok |
| Fixed:Greedy@0.2 | 200 | power20 | `~1` | rand | 0.114 |  | 0.95 | ok |
| Fixed:Greedy@0.2 | 50 | power50 | `~1` | rand | 0.226 |  | 0.95 | ok |
| Fixed:Greedy@0.2 | 200 | power50 | `~1` | rand | 0.224 |  | 0.95 | ok |
| Fixed:Greedy@0.2 | 50 | power80 | `~1` | rand | 0.41 |  | 0.95 | ok |
| Fixed:Greedy@0.2 | 200 | power80 | `~1` | rand | 0.402 |  | 0.95 | ok |
| Fixed:Greedy@0.2 | 50 | power20 | `~1` | score | 0.02 | 0.946 | 0.9 | ok |
| Fixed:Greedy@0.2 | 200 | power20 | `~1` | score | 0.028 | 0.97 | 0.9 | ok |
| Fixed:Greedy@0.2 | 50 | power50 | `~1` | score | 0.02 | 0.978 | 0.9 | ok |
| Fixed:Greedy@0.2 | 200 | power50 | `~1` | score | 0.062 | 0.978 | 0.9 | ok |
| Fixed:Greedy@0.2 | 50 | power80 | `~1` | score | 0.074 | 0.978 | 0.9 | ok |
| Fixed:Greedy@0.2 | 200 | power80 | `~1` | score | 0.146 | 0.982 | 0.9 | ok |
| Fixed:Greedy@0.2 | 50 | power20 | `~1` | wald | 0.1 | 0.924 | 0.9 | ok |
| Fixed:Greedy@0.2 | 200 | power20 | `~1` | wald | 0.072 | 0.968 | 0.9 | ok |
| Fixed:Greedy@0.2 | 50 | power50 | `~1` | wald | 0.182 | 0.972 | 0.9 | ok |
| Fixed:Greedy@0.2 | 200 | power50 | `~1` | wald | 0.144 | 0.97 | 0.9 | ok |
| Fixed:Greedy@0.2 | 50 | power80 | `~1` | wald | 0.36 | 0.962 | 0.9 | ok |
| Fixed:Greedy@0.2 | 200 | power80 | `~1` | wald | 0.3 | 0.976 | 0.9 | ok |
| Fixed:GreedyDOptimal | 50 | power20 | `~.` | gradient | 0.26 | 0.904 | 0.9 | ok |
| Fixed:GreedyDOptimal | 200 | power20 | `~.` | gradient | 0.158 | 0.948 | 0.9 | ok |
| Fixed:GreedyDOptimal | 50 | power50 | `~.` | gradient | 0.508 | 0.926 | 0.9 | ok |
| Fixed:GreedyDOptimal | 200 | power50 | `~.` | gradient | 0.492 | 0.964 | 0.9 | ok |
| Fixed:GreedyDOptimal | 50 | power80 | `~.` | gradient | 0.816 | 0.93 | 0.9 | ok |
| Fixed:GreedyDOptimal | 200 | power80 | `~.` | gradient | 0.818 | 0.974 | 0.9 | ok |
| Fixed:GreedyDOptimal | 50 | power20 | `~.` | lik_ratio | 0.138 | 0.942 | 0.9 | ok |
| Fixed:GreedyDOptimal | 200 | power20 | `~.` | lik_ratio | 0.132 | 0.962 | 0.9 | ok |
| Fixed:GreedyDOptimal | 50 | power50 | `~.` | lik_ratio | 0.344 | 0.947 | 0.9 | ok |
| Fixed:GreedyDOptimal | 200 | power50 | `~.` | lik_ratio | 0.476 | 0.974 | 0.9 | ok |
| Fixed:GreedyDOptimal | 50 | power80 | `~.` | lik_ratio | 0.63 | 0.949 | 0.9 | ok |
| Fixed:GreedyDOptimal | 200 | power80 | `~.` | lik_ratio | 0.81 | 0.974 | 0.9 | ok |
| Fixed:GreedyDOptimal | 50 | power20 | `~.` | rand | 0.174 |  | 0.95 | ok |
| Fixed:GreedyDOptimal | 200 | power20 | `~.` | rand | 0.128 |  | 0.95 | ok |
| Fixed:GreedyDOptimal | 50 | power50 | `~.` | rand | 0.415 |  | 0.95 | ok |
| Fixed:GreedyDOptimal | 200 | power50 | `~.` | rand | 0.484 |  | 0.95 | ok |
| Fixed:GreedyDOptimal | 50 | power80 | `~.` | rand | 0.724 |  | 0.95 | ok |
| Fixed:GreedyDOptimal | 200 | power80 | `~.` | rand | 0.816 |  | 0.95 | ok |
| Fixed:GreedyDOptimal | 50 | power20 | `~.` | score | 0.142 | 0.948 | 0.9 | ok |
| Fixed:GreedyDOptimal | 200 | power20 | `~.` | score | 0.128 | 0.962 | 0.9 | ok |
| Fixed:GreedyDOptimal | 50 | power50 | `~.` | score | 0.34 | 0.959 | 0.9 | ok |
| Fixed:GreedyDOptimal | 200 | power50 | `~.` | score | 0.468 | 0.974 | 0.9 | ok |
| Fixed:GreedyDOptimal | 50 | power80 | `~.` | score | 0.634 | 0.956 | 0.9 | ok |
| Fixed:GreedyDOptimal | 200 | power80 | `~.` | score | 0.81 | 0.972 | 0.9 | ok |
| Fixed:GreedyDOptimal | 50 | power20 | `~.` | wald | 0.222 | 0.917 | 0.9 | ok |
| Fixed:GreedyDOptimal | 200 | power20 | `~.` | wald | 0.15 | 0.954 | 0.9 | ok |
| Fixed:GreedyDOptimal | 50 | power50 | `~.` | wald | 0.454 | 0.929 | 0.9 | ok |
| Fixed:GreedyDOptimal | 200 | power50 | `~.` | wald | 0.49 | 0.974 | 0.9 | ok |
| Fixed:GreedyDOptimal | 50 | power80 | `~.` | wald | 0.758 | 0.929 | 0.9 | ok |
| Fixed:GreedyDOptimal | 200 | power80 | `~.` | wald | 0.81 | 0.97 | 0.9 | ok |
| Fixed:GreedyDOptimal | 50 | power20 | `~1` | gradient | 0.248 | 0.852 | 0.9 | ok |
| Fixed:GreedyDOptimal | 200 | power20 | `~1` | gradient | 0.214 | 0.9 | 0.87 | ok |
| Fixed:GreedyDOptimal | 50 | power50 | `~1` | gradient | 0.478 | 0.902 | 0.9 | ok |
| Fixed:GreedyDOptimal | 200 | power50 | `~1` | gradient | 0.43 | 0.896 | 0.875 | ok |
| Fixed:GreedyDOptimal | 50 | power80 | `~1` | gradient | 0.708 | 0.89 | 0.9 | ok |
| Fixed:GreedyDOptimal | 200 | power80 | `~1` | gradient | 0.68 | 0.882 | 0.835 | ok |
| Fixed:GreedyDOptimal | 50 | power20 | `~1` | lik_ratio | 0.084 | 0.962 | 0.9 | ok |
| Fixed:GreedyDOptimal | 200 | power20 | `~1` | lik_ratio | 0.06 | 0.974 | 0.875 | ok |
| Fixed:GreedyDOptimal | 50 | power50 | `~1` | lik_ratio | 0.162 | 0.98 | 0.9 | ok |
| Fixed:GreedyDOptimal | 200 | power50 | `~1` | lik_ratio | 0.188 | 0.982 | 0.875 | ok |
| Fixed:GreedyDOptimal | 50 | power80 | `~1` | lik_ratio | 0.37 | 0.978 | 0.9 | ok |
| Fixed:GreedyDOptimal | 200 | power80 | `~1` | lik_ratio | 0.392 | 0.99 | 0.835 | ok |
| Fixed:GreedyDOptimal | 50 | power20 | `~1` | rand | 0.132 |  | 0.95 | ok |
| Fixed:GreedyDOptimal | 200 | power20 | `~1` | rand | 0.116 |  | 0.95 | ok |
| Fixed:GreedyDOptimal | 50 | power50 | `~1` | rand | 0.27 |  | 0.95 | ok |
| Fixed:GreedyDOptimal | 200 | power50 | `~1` | rand | 0.292 |  | 0.95 | ok |
| Fixed:GreedyDOptimal | 50 | power80 | `~1` | rand | 0.514 |  | 0.95 | ok |
| Fixed:GreedyDOptimal | 200 | power80 | `~1` | rand | 0.498 |  | 0.95 | ok |
| Fixed:GreedyDOptimal | 50 | power20 | `~1` | score | 0.082 | 0.972 | 0.9 | ok |
| Fixed:GreedyDOptimal | 200 | power20 | `~1` | score | 0.06 | 0.974 | 0.875 | ok |
| Fixed:GreedyDOptimal | 50 | power50 | `~1` | score | 0.148 | 0.98 | 0.9 | ok |
| Fixed:GreedyDOptimal | 200 | power50 | `~1` | score | 0.184 | 0.984 | 0.875 | ok |
| Fixed:GreedyDOptimal | 50 | power80 | `~1` | score | 0.354 | 0.982 | 0.9 | ok |
| Fixed:GreedyDOptimal | 200 | power80 | `~1` | score | 0.386 | 0.99 | 0.84 | ok |
| Fixed:GreedyDOptimal | 50 | power20 | `~1` | wald | 0.12 | 0.974 | 0.9 | ok |
| Fixed:GreedyDOptimal | 200 | power20 | `~1` | wald | 0.07 | 0.972 | 0.9 | ok |
| Fixed:GreedyDOptimal | 50 | power50 | `~1` | wald | 0.226 | 0.976 | 0.9 | ok |
| Fixed:GreedyDOptimal | 200 | power50 | `~1` | wald | 0.192 | 0.974 | 0.9 | ok |
| Fixed:GreedyDOptimal | 50 | power80 | `~1` | wald | 0.452 | 0.972 | 0.9 | ok |
| Fixed:GreedyDOptimal | 200 | power80 | `~1` | wald | 0.414 | 0.984 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 50 | power20 | `~.` | gradient | 0.196 | 0.91 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 200 | power20 | `~.` | gradient | 0.112 | 0.946 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 50 | power50 | `~.` | gradient | 0.38 | 0.894 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 200 | power50 | `~.` | gradient | 0.33 | 0.954 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 50 | power80 | `~.` | gradient | 0.672 | 0.926 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 200 | power80 | `~.` | gradient | 0.676 | 0.938 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 50 | power20 | `~.` | lik_ratio | 0.0561 | 0.898 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 200 | power20 | `~.` | lik_ratio | 0.084 | 0.95 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 50 | power50 | `~.` | lik_ratio | 0.096 | 0.895 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 200 | power50 | `~.` | lik_ratio | 0.246 | 0.966 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 50 | power80 | `~.` | lik_ratio | 0.2 | 0.915 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 200 | power80 | `~.` | lik_ratio | 0.546 | 0.956 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 50 | power20 | `~.` | rand | 0.158 |  | 0.95 | ok |
| Fixed:GreedyDOptimal@0.2 | 200 | power20 | `~.` | rand | 0.114 |  | 0.95 | ok |
| Fixed:GreedyDOptimal@0.2 | 50 | power50 | `~.` | rand | 0.301 |  | 0.95 | ok |
| Fixed:GreedyDOptimal@0.2 | 200 | power50 | `~.` | rand | 0.302 |  | 0.95 | ok |
| Fixed:GreedyDOptimal@0.2 | 50 | power80 | `~.` | rand | 0.526 |  | 0.95 | ok |
| Fixed:GreedyDOptimal@0.2 | 200 | power80 | `~.` | rand | 0.668 |  | 0.95 | ok |
| Fixed:GreedyDOptimal@0.2 | 50 | power20 | `~.` | score | 0.0721 | 0.919 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 200 | power20 | `~.` | score | 0.092 | 0.952 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 50 | power50 | `~.` | score | 0.154 | 0.925 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 200 | power50 | `~.` | score | 0.27 | 0.964 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 50 | power80 | `~.` | score | 0.276 | 0.933 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 200 | power80 | `~.` | score | 0.584 | 0.958 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 50 | power20 | `~.` | wald | 0.234 | 0.909 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 200 | power20 | `~.` | wald | 0.138 | 0.94 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 50 | power50 | `~.` | wald | 0.428 | 0.902 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 200 | power50 | `~.` | wald | 0.37 | 0.942 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 50 | power80 | `~.` | wald | 0.691 | 0.925 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 200 | power80 | `~.` | wald | 0.69 | 0.954 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 50 | power20 | `~1` | gradient | 0.22 | 0.864 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 200 | power20 | `~1` | gradient | 0.192 | 0.87 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 50 | power50 | `~1` | gradient | 0.34 | 0.868 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 200 | power50 | `~1` | gradient | 0.308 | 0.884 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 50 | power80 | `~1` | gradient | 0.546 | 0.882 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 200 | power80 | `~1` | gradient | 0.556 | 0.852 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 50 | power20 | `~1` | lik_ratio | 0.028 | 0.928 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 200 | power20 | `~1` | lik_ratio | 0.022 | 0.974 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 50 | power50 | `~1` | lik_ratio | 0.01 | 0.958 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 200 | power50 | `~1` | lik_ratio | 0.04 | 0.972 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 50 | power80 | `~1` | lik_ratio | 0.034 | 0.958 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 200 | power80 | `~1` | lik_ratio | 0.116 | 0.98 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 50 | power20 | `~1` | rand | 0.118 |  | 0.95 | ok |
| Fixed:GreedyDOptimal@0.2 | 200 | power20 | `~1` | rand | 0.114 |  | 0.95 | ok |
| Fixed:GreedyDOptimal@0.2 | 50 | power50 | `~1` | rand | 0.226 |  | 0.95 | ok |
| Fixed:GreedyDOptimal@0.2 | 200 | power50 | `~1` | rand | 0.224 |  | 0.95 | ok |
| Fixed:GreedyDOptimal@0.2 | 50 | power80 | `~1` | rand | 0.41 |  | 0.95 | ok |
| Fixed:GreedyDOptimal@0.2 | 200 | power80 | `~1` | rand | 0.404 |  | 0.95 | ok |
| Fixed:GreedyDOptimal@0.2 | 50 | power20 | `~1` | score | 0.02 | 0.946 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 200 | power20 | `~1` | score | 0.028 | 0.97 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 50 | power50 | `~1` | score | 0.02 | 0.978 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 200 | power50 | `~1` | score | 0.062 | 0.978 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 50 | power80 | `~1` | score | 0.074 | 0.978 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 200 | power80 | `~1` | score | 0.146 | 0.982 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 50 | power20 | `~1` | wald | 0.1 | 0.924 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 200 | power20 | `~1` | wald | 0.072 | 0.968 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 50 | power50 | `~1` | wald | 0.182 | 0.972 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 200 | power50 | `~1` | wald | 0.144 | 0.97 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 50 | power80 | `~1` | wald | 0.36 | 0.962 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 200 | power80 | `~1` | wald | 0.3 | 0.976 | 0.9 | ok |
| Fixed:iBCRD | 50 | power20 | `~.` | gradient | 0.245 | 0.886 | 0.9 | ok |
| Fixed:iBCRD | 200 | power20 | `~.` | gradient | 0.17 | 0.966 | 0.9 | ok |
| Fixed:iBCRD | 50 | power50 | `~.` | gradient | 0.47 | 0.904 | 0.9 | ok |
| Fixed:iBCRD | 200 | power50 | `~.` | gradient | 0.504 | 0.966 | 0.9 | ok |
| Fixed:iBCRD | 50 | power80 | `~.` | gradient | 0.772 | 0.926 | 0.9 | ok |
| Fixed:iBCRD | 200 | power80 | `~.` | gradient | 0.802 | 0.976 | 0.9 | ok |
| Fixed:iBCRD | 50 | power20 | `~.` | lik_ratio | 0.112 | 0.935 | 0.9 | ok |
| Fixed:iBCRD | 200 | power20 | `~.` | lik_ratio | 0.16 | 0.972 | 0.9 | ok |
| Fixed:iBCRD | 50 | power50 | `~.` | lik_ratio | 0.276 | 0.941 | 0.9 | ok |
| Fixed:iBCRD | 200 | power50 | `~.` | lik_ratio | 0.474 | 0.97 | 0.9 | ok |
| Fixed:iBCRD | 50 | power80 | `~.` | lik_ratio | 0.554 | 0.945 | 0.9 | ok |
| Fixed:iBCRD | 200 | power80 | `~.` | lik_ratio | 0.782 | 0.976 | 0.9 | ok |
| Fixed:iBCRD | 50 | power20 | `~.` | rand | 0.131 |  | 0.95 | ok |
| Fixed:iBCRD | 200 | power20 | `~.` | rand | 0.174 |  | 0.95 | ok |
| Fixed:iBCRD | 50 | power50 | `~.` | rand | 0.366 |  | 0.95 | ok |
| Fixed:iBCRD | 200 | power50 | `~.` | rand | 0.504 |  | 0.95 | ok |
| Fixed:iBCRD | 50 | power80 | `~.` | rand | 0.654 |  | 0.95 | ok |
| Fixed:iBCRD | 200 | power80 | `~.` | rand | 0.806 |  | 0.95 | ok |
| Fixed:iBCRD | 50 | power20 | `~.` | score | 0.122 | 0.945 | 0.9 | ok |
| Fixed:iBCRD | 200 | power20 | `~.` | score | 0.16 | 0.976 | 0.9 | ok |
| Fixed:iBCRD | 50 | power50 | `~.` | score | 0.29 | 0.951 | 0.9 | ok |
| Fixed:iBCRD | 200 | power50 | `~.` | score | 0.474 | 0.97 | 0.9 | ok |
| Fixed:iBCRD | 50 | power80 | `~.` | score | 0.566 | 0.964 | 0.9 | ok |
| Fixed:iBCRD | 200 | power80 | `~.` | score | 0.78 | 0.976 | 0.9 | ok |
| Fixed:iBCRD | 50 | power20 | `~.` | wald | 0.212 | 0.898 | 0.9 | ok |
| Fixed:iBCRD | 200 | power20 | `~.` | wald | 0.172 | 0.968 | 0.9 | ok |
| Fixed:iBCRD | 50 | power50 | `~.` | wald | 0.424 | 0.917 | 0.9 | ok |
| Fixed:iBCRD | 200 | power50 | `~.` | wald | 0.494 | 0.96 | 0.9 | ok |
| Fixed:iBCRD | 50 | power80 | `~.` | wald | 0.708 | 0.925 | 0.9 | ok |
| Fixed:iBCRD | 200 | power80 | `~.` | wald | 0.8 | 0.972 | 0.9 | ok |
| Fixed:iBCRD | 50 | power20 | `~1` | gradient | 0.274 | 0.844 | 0.81 | ok |
| Fixed:iBCRD | 200 | power20 | `~1` | gradient | 0.256 | 0.836 | 0.785 | ok |
| Fixed:iBCRD | 50 | power50 | `~1` | gradient | 0.448 | 0.812 | 0.755 | ok |
| Fixed:iBCRD | 200 | power50 | `~1` | gradient | 0.476 | 0.818 | 0.765 | ok |
| Fixed:iBCRD | 50 | power80 | `~1` | gradient | 0.682 | 0.802 | 0.745 | ok |
| Fixed:iBCRD | 200 | power80 | `~1` | gradient | 0.658 | 0.82 | 0.765 | ok |
| Fixed:iBCRD | 50 | power20 | `~1` | lik_ratio | 0.084 | 0.96 | 0.815 | ok |
| Fixed:iBCRD | 200 | power20 | `~1` | lik_ratio | 0.104 | 0.96 | 0.785 | ok |
| Fixed:iBCRD | 50 | power50 | `~1` | lik_ratio | 0.232 | 0.946 | 0.76 | ok |
| Fixed:iBCRD | 200 | power50 | `~1` | lik_ratio | 0.24 | 0.952 | 0.76 | ok |
| Fixed:iBCRD | 50 | power80 | `~1` | lik_ratio | 0.384 | 0.934 | 0.75 | ok |
| Fixed:iBCRD | 200 | power80 | `~1` | lik_ratio | 0.42 | 0.946 | 0.765 | ok |
| Fixed:iBCRD | 50 | power20 | `~1` | rand | 0.106 |  | 0.95 | ok |
| Fixed:iBCRD | 200 | power20 | `~1` | rand | 0.096 |  | 0.95 | ok |
| Fixed:iBCRD | 50 | power50 | `~1` | rand | 0.222 |  | 0.95 | ok |
| Fixed:iBCRD | 200 | power50 | `~1` | rand | 0.25 |  | 0.95 | ok |
| Fixed:iBCRD | 50 | power80 | `~1` | rand | 0.39 |  | 0.95 | ok |
| Fixed:iBCRD | 200 | power80 | `~1` | rand | 0.416 |  | 0.95 | ok |
| Fixed:iBCRD | 50 | power20 | `~1` | score | 0.08 | 0.968 | 0.815 | ok |
| Fixed:iBCRD | 200 | power20 | `~1` | score | 0.102 | 0.958 | 0.785 | ok |
| Fixed:iBCRD | 50 | power50 | `~1` | score | 0.226 | 0.954 | 0.76 | ok |
| Fixed:iBCRD | 200 | power50 | `~1` | score | 0.236 | 0.952 | 0.765 | ok |
| Fixed:iBCRD | 50 | power80 | `~1` | score | 0.368 | 0.938 | 0.75 | ok |
| Fixed:iBCRD | 200 | power80 | `~1` | score | 0.418 | 0.948 | 0.765 | ok |
| Fixed:iBCRD | 50 | power20 | `~1` | wald | 0.124 | 0.94 | 0.9 | ok |
| Fixed:iBCRD | 200 | power20 | `~1` | wald | 0.118 | 0.948 | 0.9 | ok |
| Fixed:iBCRD | 50 | power50 | `~1` | wald | 0.276 | 0.934 | 0.9 | ok |
| Fixed:iBCRD | 200 | power50 | `~1` | wald | 0.258 | 0.938 | 0.9 | ok |
| Fixed:iBCRD | 50 | power80 | `~1` | wald | 0.438 | 0.914 | 0.9 | ok |
| Fixed:iBCRD | 200 | power80 | `~1` | wald | 0.428 | 0.946 | 0.9 | ok |
| Fixed:iBCRD@0.2 | 50 | power20 | `~.` | gradient | 0.194 | 0.88 | 0.9 | ok |
| Fixed:iBCRD@0.2 | 200 | power20 | `~.` | gradient | 0.136 | 0.942 | 0.9 | ok |
| Fixed:iBCRD@0.2 | 50 | power50 | `~.` | gradient | 0.397 | 0.894 | 0.9 | ok |
| Fixed:iBCRD@0.2 | 200 | power50 | `~.` | gradient | 0.33 | 0.966 | 0.9 | ok |
| Fixed:iBCRD@0.2 | 50 | power80 | `~.` | gradient | 0.609 | 0.89 | 0.9 | ok |
| Fixed:iBCRD@0.2 | 200 | power80 | `~.` | gradient | 0.608 | 0.964 | 0.9 | ok |
| Fixed:iBCRD@0.2 | 50 | power20 | `~.` | lik_ratio | 0.048 | 0.895 | 0.9 | ok |
| Fixed:iBCRD@0.2 | 200 | power20 | `~.` | lik_ratio | 0.1 | 0.954 | 0.9 | ok |
| Fixed:iBCRD@0.2 | 50 | power50 | `~.` | lik_ratio | 0.112 | 0.89 | 0.9 | ok |
| Fixed:iBCRD@0.2 | 200 | power50 | `~.` | lik_ratio | 0.25 | 0.974 | 0.9 | ok |
| Fixed:iBCRD@0.2 | 50 | power80 | `~.` | lik_ratio | 0.242 | 0.894 | 0.9 | ok |
| Fixed:iBCRD@0.2 | 200 | power80 | `~.` | lik_ratio | 0.486 | 0.962 | 0.9 | ok |
| Fixed:iBCRD@0.2 | 50 | power20 | `~.` | rand | 0.13 |  | 0.95 | ok |
| Fixed:iBCRD@0.2 | 200 | power20 | `~.` | rand | 0.134 |  | 0.95 | ok |
| Fixed:iBCRD@0.2 | 50 | power50 | `~.` | rand | 0.29 |  | 0.95 | ok |
| Fixed:iBCRD@0.2 | 200 | power50 | `~.` | rand | 0.338 |  | 0.95 | ok |
| Fixed:iBCRD@0.2 | 50 | power80 | `~.` | rand | 0.488 |  | 0.95 | ok |
| Fixed:iBCRD@0.2 | 200 | power80 | `~.` | rand | 0.604 |  | 0.95 | ok |
| Fixed:iBCRD@0.2 | 50 | power20 | `~.` | score | 0.06 | 0.92 | 0.9 | ok |
| Fixed:iBCRD@0.2 | 200 | power20 | `~.` | score | 0.106 | 0.958 | 0.9 | ok |
| Fixed:iBCRD@0.2 | 50 | power50 | `~.` | score | 0.17 | 0.924 | 0.9 | ok |
| Fixed:iBCRD@0.2 | 200 | power50 | `~.` | score | 0.268 | 0.974 | 0.9 | ok |
| Fixed:iBCRD@0.2 | 50 | power80 | `~.` | score | 0.293 | 0.93 | 0.9 | ok |
| Fixed:iBCRD@0.2 | 200 | power80 | `~.` | score | 0.52 | 0.97 | 0.9 | ok |
| Fixed:iBCRD@0.2 | 50 | power20 | `~.` | wald | 0.224 | 0.9 | 0.9 | ok |
| Fixed:iBCRD@0.2 | 200 | power20 | `~.` | wald | 0.168 | 0.942 | 0.9 | ok |
| Fixed:iBCRD@0.2 | 50 | power50 | `~.` | wald | 0.441 | 0.902 | 0.9 | ok |
| Fixed:iBCRD@0.2 | 200 | power50 | `~.` | wald | 0.362 | 0.962 | 0.9 | ok |
| Fixed:iBCRD@0.2 | 50 | power80 | `~.` | wald | 0.607 | 0.903 | 0.9 | ok |
| Fixed:iBCRD@0.2 | 200 | power80 | `~.` | wald | 0.634 | 0.958 | 0.9 | ok |
| Fixed:iBCRD@0.2 | 50 | power20 | `~1` | gradient | 0.212 | 0.84 | 0.805 | ok |
| Fixed:iBCRD@0.2 | 200 | power20 | `~1` | gradient | 0.25 | 0.802 | 0.745 | ok |
| Fixed:iBCRD@0.2 | 50 | power50 | `~1` | gradient | 0.352 | 0.824 | 0.785 | ok |
| Fixed:iBCRD@0.2 | 200 | power50 | `~1` | gradient | 0.354 | 0.812 | 0.755 | ok |
| Fixed:iBCRD@0.2 | 50 | power80 | `~1` | gradient | 0.52 | 0.79 | 0.735 | ok |
| Fixed:iBCRD@0.2 | 200 | power80 | `~1` | gradient | 0.554 | 0.8 | 0.745 | ok |
| Fixed:iBCRD@0.2 | 50 | power20 | `~1` | lik_ratio | 0.026 | 0.924 | 0.815 | ok |
| Fixed:iBCRD@0.2 | 200 | power20 | `~1` | lik_ratio | 0.058 | 0.934 | 0.745 | ok |
| Fixed:iBCRD@0.2 | 50 | power50 | `~1` | lik_ratio | 0.032 | 0.9 | 0.79 | ok |
| Fixed:iBCRD@0.2 | 200 | power50 | `~1` | lik_ratio | 0.102 | 0.946 | 0.765 | ok |
| Fixed:iBCRD@0.2 | 50 | power80 | `~1` | lik_ratio | 0.048 | 0.902 | 0.735 | ok |
| Fixed:iBCRD@0.2 | 200 | power80 | `~1` | lik_ratio | 0.17 | 0.956 | 0.745 | ok |
| Fixed:iBCRD@0.2 | 50 | power20 | `~1` | rand | 0.092 |  | 0.95 | ok |
| Fixed:iBCRD@0.2 | 200 | power20 | `~1` | rand | 0.09 |  | 0.95 | ok |
| Fixed:iBCRD@0.2 | 50 | power50 | `~1` | rand | 0.158 |  | 0.95 | ok |
| Fixed:iBCRD@0.2 | 200 | power50 | `~1` | rand | 0.172 |  | 0.95 | ok |
| Fixed:iBCRD@0.2 | 50 | power80 | `~1` | rand | 0.272 |  | 0.95 | ok |
| Fixed:iBCRD@0.2 | 200 | power80 | `~1` | rand | 0.352 |  | 0.95 | ok |
| Fixed:iBCRD@0.2 | 50 | power20 | `~1` | score | 0.028 | 0.958 | 0.9 | ok |
| Fixed:iBCRD@0.2 | 200 | power20 | `~1` | score | 0.064 | 0.936 | 0.75 | ok |
| Fixed:iBCRD@0.2 | 50 | power50 | `~1` | score | 0.046 | 0.93 | 0.795 | ok |
| Fixed:iBCRD@0.2 | 200 | power50 | `~1` | score | 0.116 | 0.946 | 0.765 | ok |
| Fixed:iBCRD@0.2 | 50 | power80 | `~1` | score | 0.086 | 0.936 | 0.78 | ok |
| Fixed:iBCRD@0.2 | 200 | power80 | `~1` | score | 0.212 | 0.964 | 0.75 | ok |
| Fixed:iBCRD@0.2 | 50 | power20 | `~1` | wald | 0.118 | 0.924 | 0.9 | ok |
| Fixed:iBCRD@0.2 | 200 | power20 | `~1` | wald | 0.12 | 0.922 | 0.9 | ok |
| Fixed:iBCRD@0.2 | 50 | power50 | `~1` | wald | 0.224 | 0.91 | 0.9 | ok |
| Fixed:iBCRD@0.2 | 200 | power50 | `~1` | wald | 0.194 | 0.926 | 0.9 | ok |
| Fixed:iBCRD@0.2 | 50 | power80 | `~1` | wald | 0.338 | 0.916 | 0.9 | ok |
| Fixed:iBCRD@0.2 | 200 | power80 | `~1` | wald | 0.356 | 0.944 | 0.9 | ok |
| Fixed:MatchingGreedyPairSwitching | 50 | power20 | `~.` | gradient | 0.228 | 0.892 | 0.9 | ok |
| Fixed:MatchingGreedyPairSwitching | 200 | power20 | `~.` | gradient | 0.164 | 0.946 | 0.9 | ok |
| Fixed:MatchingGreedyPairSwitching | 50 | power50 | `~.` | gradient | 0.483 | 0.92 | 0.9 | ok |
| Fixed:MatchingGreedyPairSwitching | 200 | power50 | `~.` | gradient | 0.482 | 0.956 | 0.9 | ok |
| Fixed:MatchingGreedyPairSwitching | 50 | power80 | `~.` | gradient | 0.844 | 0.908 | 0.9 | ok |
| Fixed:MatchingGreedyPairSwitching | 200 | power80 | `~.` | gradient | 0.808 | 0.962 | 0.9 | ok |
| Fixed:MatchingGreedyPairSwitching | 50 | power20 | `~.` | lik_ratio | 0.14 | 0.921 | 0.9 | ok |
| Fixed:MatchingGreedyPairSwitching | 200 | power20 | `~.` | lik_ratio | 0.156 | 0.956 | 0.9 | ok |
| Fixed:MatchingGreedyPairSwitching | 50 | power50 | `~.` | lik_ratio | 0.325 | 0.949 | 0.9 | ok |
| Fixed:MatchingGreedyPairSwitching | 200 | power50 | `~.` | lik_ratio | 0.454 | 0.96 | 0.9 | ok |
| Fixed:MatchingGreedyPairSwitching | 50 | power80 | `~.` | lik_ratio | 0.662 | 0.949 | 0.9 | ok |
| Fixed:MatchingGreedyPairSwitching | 200 | power80 | `~.` | lik_ratio | 0.776 | 0.97 | 0.9 | ok |
| Fixed:MatchingGreedyPairSwitching | 50 | power20 | `~.` | rand | 0.148 |  | 0.95 | ok |
| Fixed:MatchingGreedyPairSwitching | 200 | power20 | `~.` | rand | 0.16 |  | 0.95 | ok |
| Fixed:MatchingGreedyPairSwitching | 50 | power50 | `~.` | rand | 0.392 |  | 0.95 | ok |
| Fixed:MatchingGreedyPairSwitching | 200 | power50 | `~.` | rand | 0.424 |  | 0.95 | ok |
| Fixed:MatchingGreedyPairSwitching | 50 | power80 | `~.` | rand | 0.705 |  | 0.95 | ok |
| Fixed:MatchingGreedyPairSwitching | 200 | power80 | `~.` | rand | 0.782 |  | 0.95 | ok |
| Fixed:MatchingGreedyPairSwitching | 50 | power20 | `~.` | score | 0.136 | 0.943 | 0.9 | ok |
| Fixed:MatchingGreedyPairSwitching | 200 | power20 | `~.` | score | 0.154 | 0.954 | 0.9 | ok |
| Fixed:MatchingGreedyPairSwitching | 50 | power50 | `~.` | score | 0.329 | 0.955 | 0.9 | ok |
| Fixed:MatchingGreedyPairSwitching | 200 | power50 | `~.` | score | 0.45 | 0.96 | 0.9 | ok |
| Fixed:MatchingGreedyPairSwitching | 50 | power80 | `~.` | score | 0.662 | 0.957 | 0.9 | ok |
| Fixed:MatchingGreedyPairSwitching | 200 | power80 | `~.` | score | 0.774 | 0.97 | 0.9 | ok |
| Fixed:MatchingGreedyPairSwitching | 50 | power20 | `~.` | wald | 0.206 | 0.906 | 0.9 | ok |
| Fixed:MatchingGreedyPairSwitching | 200 | power20 | `~.` | wald | 0.162 | 0.952 | 0.9 | ok |
| Fixed:MatchingGreedyPairSwitching | 50 | power50 | `~.` | wald | 0.435 | 0.916 | 0.9 | ok |
| Fixed:MatchingGreedyPairSwitching | 200 | power50 | `~.` | wald | 0.472 | 0.952 | 0.9 | ok |
| Fixed:MatchingGreedyPairSwitching | 50 | power80 | `~.` | wald | 0.786 | 0.929 | 0.9 | ok |
| Fixed:MatchingGreedyPairSwitching | 200 | power80 | `~.` | wald | 0.784 | 0.966 | 0.9 | ok |
| Fixed:MatchingGreedyPairSwitching | 50 | power20 | `~1` | gradient | 0.198 | 0.906 | 0.9 | ok |
| Fixed:MatchingGreedyPairSwitching | 200 | power20 | `~1` | gradient | 0.214 | 0.886 | 0.84 | ok |
| Fixed:MatchingGreedyPairSwitching | 50 | power50 | `~1` | gradient | 0.464 | 0.892 | 0.9 | ok |
| Fixed:MatchingGreedyPairSwitching | 200 | power50 | `~1` | gradient | 0.422 | 0.914 | 0.9 | ok |
| Fixed:MatchingGreedyPairSwitching | 50 | power80 | `~1` | gradient | 0.732 | 0.908 | 0.9 | ok |
| Fixed:MatchingGreedyPairSwitching | 200 | power80 | `~1` | gradient | 0.684 | 0.876 | 0.83 | ok |
| Fixed:MatchingGreedyPairSwitching | 50 | power20 | `~1` | lik_ratio | 0.066 | 0.964 | 0.9 | ok |
| Fixed:MatchingGreedyPairSwitching | 200 | power20 | `~1` | lik_ratio | 0.058 | 0.978 | 0.845 | ok |
| Fixed:MatchingGreedyPairSwitching | 50 | power50 | `~1` | lik_ratio | 0.152 | 0.978 | 0.9 | ok |
| Fixed:MatchingGreedyPairSwitching | 200 | power50 | `~1` | lik_ratio | 0.172 | 0.992 | 0.9 | ok |
| Fixed:MatchingGreedyPairSwitching | 50 | power80 | `~1` | lik_ratio | 0.396 | 0.984 | 0.9 | ok |
| Fixed:MatchingGreedyPairSwitching | 200 | power80 | `~1` | lik_ratio | 0.398 | 0.988 | 0.83 | ok |
| Fixed:MatchingGreedyPairSwitching | 50 | power20 | `~1` | rand | 0.102 |  | 0.95 | ok |
| Fixed:MatchingGreedyPairSwitching | 200 | power20 | `~1` | rand | 0.134 |  | 0.95 | ok |
| Fixed:MatchingGreedyPairSwitching | 50 | power50 | `~1` | rand | 0.274 |  | 0.95 | ok |
| Fixed:MatchingGreedyPairSwitching | 200 | power50 | `~1` | rand | 0.278 |  | 0.95 | ok |
| Fixed:MatchingGreedyPairSwitching | 50 | power80 | `~1` | rand | 0.508 |  | 0.95 | ok |
| Fixed:MatchingGreedyPairSwitching | 200 | power80 | `~1` | rand | 0.554 |  | 0.95 | ok |
| Fixed:MatchingGreedyPairSwitching | 50 | power20 | `~1` | score | 0.058 | 0.964 | 0.9 | ok |
| Fixed:MatchingGreedyPairSwitching | 200 | power20 | `~1` | score | 0.058 | 0.978 | 0.845 | ok |
| Fixed:MatchingGreedyPairSwitching | 50 | power50 | `~1` | score | 0.138 | 0.98 | 0.9 | ok |
| Fixed:MatchingGreedyPairSwitching | 200 | power50 | `~1` | score | 0.166 | 0.99 | 0.9 | ok |
| Fixed:MatchingGreedyPairSwitching | 50 | power80 | `~1` | score | 0.382 | 0.986 | 0.9 | ok |
| Fixed:MatchingGreedyPairSwitching | 200 | power80 | `~1` | score | 0.396 | 0.988 | 0.835 | ok |
| Fixed:MatchingGreedyPairSwitching | 50 | power20 | `~1` | wald | 0.088 | 0.968 | 0.9 | ok |
| Fixed:MatchingGreedyPairSwitching | 200 | power20 | `~1` | wald | 0.074 | 0.968 | 0.9 | ok |
| Fixed:MatchingGreedyPairSwitching | 50 | power50 | `~1` | wald | 0.21 | 0.974 | 0.9 | ok |
| Fixed:MatchingGreedyPairSwitching | 200 | power50 | `~1` | wald | 0.19 | 0.988 | 0.9 | ok |
| Fixed:MatchingGreedyPairSwitching | 50 | power80 | `~1` | wald | 0.472 | 0.984 | 0.9 | ok |
| Fixed:MatchingGreedyPairSwitching | 200 | power80 | `~1` | wald | 0.426 | 0.982 | 0.9 | ok |
| Fixed:Optimal | 50 | power20 | `~.` | gradient | 0.242 | 0.91 | 0.9 | ok |
| Fixed:Optimal | 200 | power20 | `~.` | gradient | 0.156 | 0.964 | 0.9 | ok |
| Fixed:Optimal | 50 | power50 | `~.` | gradient | 0.524 | 0.916 | 0.9 | ok |
| Fixed:Optimal | 200 | power50 | `~.` | gradient | 0.488 | 0.962 | 0.9 | ok |
| Fixed:Optimal | 50 | power80 | `~.` | gradient | 0.846 | 0.928 | 0.9 | ok |
| Fixed:Optimal | 200 | power80 | `~.` | gradient | 0.808 | 0.96 | 0.9 | ok |
| Fixed:Optimal | 50 | power20 | `~.` | lik_ratio | 0.13 | 0.942 | 0.9 | ok |
| Fixed:Optimal | 200 | power20 | `~.` | lik_ratio | 0.142 | 0.968 | 0.9 | ok |
| Fixed:Optimal | 50 | power50 | `~.` | lik_ratio | 0.348 | 0.953 | 0.9 | ok |
| Fixed:Optimal | 200 | power50 | `~.` | lik_ratio | 0.46 | 0.968 | 0.9 | ok |
| Fixed:Optimal | 50 | power80 | `~.` | lik_ratio | 0.654 | 0.963 | 0.9 | ok |
| Fixed:Optimal | 200 | power80 | `~.` | lik_ratio | 0.784 | 0.968 | 0.9 | ok |
| Fixed:Optimal | 50 | power20 | `~.` | score | 0.136 | 0.956 | 0.9 | ok |
| Fixed:Optimal | 200 | power20 | `~.` | score | 0.14 | 0.968 | 0.9 | ok |
| Fixed:Optimal | 50 | power50 | `~.` | score | 0.356 | 0.964 | 0.9 | ok |
| Fixed:Optimal | 200 | power50 | `~.` | score | 0.46 | 0.968 | 0.9 | ok |
| Fixed:Optimal | 50 | power80 | `~.` | score | 0.64 | 0.972 | 0.9 | ok |
| Fixed:Optimal | 200 | power80 | `~.` | score | 0.784 | 0.964 | 0.9 | ok |
| Fixed:Optimal | 50 | power20 | `~.` | wald | 0.208 | 0.929 | 0.9 | ok |
| Fixed:Optimal | 200 | power20 | `~.` | wald | 0.152 | 0.966 | 0.9 | ok |
| Fixed:Optimal | 50 | power50 | `~.` | wald | 0.479 | 0.935 | 0.9 | ok |
| Fixed:Optimal | 200 | power50 | `~.` | wald | 0.478 | 0.964 | 0.9 | ok |
| Fixed:Optimal | 50 | power80 | `~.` | wald | 0.783 | 0.949 | 0.9 | ok |
| Fixed:Optimal | 200 | power80 | `~.` | wald | 0.794 | 0.956 | 0.9 | ok |
| Fixed:Optimal | 50 | power20 | `~1` | gradient | 0.22 | 0.892 | 0.9 | ok |
| Fixed:Optimal | 200 | power20 | `~1` | gradient | 0.182 | 0.88 | 0.83 | ok |
| Fixed:Optimal | 50 | power50 | `~1` | gradient | 0.472 | 0.912 | 0.9 | ok |
| Fixed:Optimal | 200 | power50 | `~1` | gradient | 0.41 | 0.886 | 0.845 | ok |
| Fixed:Optimal | 50 | power80 | `~1` | gradient | 0.758 | 0.906 | 0.9 | ok |
| Fixed:Optimal | 200 | power80 | `~1` | gradient | 0.7 | 0.888 | 0.835 | ok |
| Fixed:Optimal | 50 | power20 | `~1` | lik_ratio | 0.072 | 0.968 | 0.9 | ok |
| Fixed:Optimal | 200 | power20 | `~1` | lik_ratio | 0.05 | 0.98 | 0.83 | ok |
| Fixed:Optimal | 50 | power50 | `~1` | lik_ratio | 0.166 | 0.98 | 0.9 | ok |
| Fixed:Optimal | 200 | power50 | `~1` | lik_ratio | 0.168 | 0.978 | 0.845 | ok |
| Fixed:Optimal | 50 | power80 | `~1` | lik_ratio | 0.39 | 0.972 | 0.9 | ok |
| Fixed:Optimal | 200 | power80 | `~1` | lik_ratio | 0.398 | 0.984 | 0.835 | ok |
| Fixed:Optimal | 50 | power20 | `~1` | score | 0.066 | 0.97 | 0.9 | ok |
| Fixed:Optimal | 200 | power20 | `~1` | score | 0.048 | 0.982 | 0.835 | ok |
| Fixed:Optimal | 50 | power50 | `~1` | score | 0.148 | 0.984 | 0.9 | ok |
| Fixed:Optimal | 200 | power50 | `~1` | score | 0.168 | 0.978 | 0.845 | ok |
| Fixed:Optimal | 50 | power80 | `~1` | score | 0.358 | 0.976 | 0.9 | ok |
| Fixed:Optimal | 200 | power80 | `~1` | score | 0.39 | 0.986 | 0.835 | ok |
| Fixed:Optimal | 50 | power20 | `~1` | wald | 0.1 | 0.968 | 0.9 | ok |
| Fixed:Optimal | 200 | power20 | `~1` | wald | 0.066 | 0.976 | 0.9 | ok |
| Fixed:Optimal | 50 | power50 | `~1` | wald | 0.226 | 0.982 | 0.9 | ok |
| Fixed:Optimal | 200 | power50 | `~1` | wald | 0.182 | 0.974 | 0.9 | ok |
| Fixed:Optimal | 50 | power80 | `~1` | wald | 0.478 | 0.974 | 0.9 | ok |
| Fixed:Optimal | 200 | power80 | `~1` | wald | 0.418 | 0.976 | 0.9 | ok |
| Fixed:Optimal@0.2 | 50 | power20 | `~.` | gradient | 0.212 | 0.876 | 0.9 | ok |
| Fixed:Optimal@0.2 | 200 | power20 | `~.` | gradient | 0.124 | 0.946 | 0.9 | ok |
| Fixed:Optimal@0.2 | 50 | power50 | `~.` | gradient | 0.375 | 0.894 | 0.9 | ok |
| Fixed:Optimal@0.2 | 200 | power50 | `~.` | gradient | 0.332 | 0.964 | 0.9 | ok |
| Fixed:Optimal@0.2 | 50 | power80 | `~.` | gradient | 0.684 | 0.914 | 0.9 | ok |
| Fixed:Optimal@0.2 | 200 | power80 | `~.` | gradient | 0.62 | 0.962 | 0.9 | ok |
| Fixed:Optimal@0.2 | 50 | power20 | `~.` | lik_ratio | 0.044 | 0.862 | 0.9 | ok |
| Fixed:Optimal@0.2 | 200 | power20 | `~.` | lik_ratio | 0.08 | 0.96 | 0.9 | ok |
| Fixed:Optimal@0.2 | 50 | power50 | `~.` | lik_ratio | 0.108 | 0.889 | 0.9 | ok |
| Fixed:Optimal@0.2 | 200 | power50 | `~.` | lik_ratio | 0.248 | 0.966 | 0.9 | ok |
| Fixed:Optimal@0.2 | 50 | power80 | `~.` | lik_ratio | 0.194 | 0.888 | 0.9 | ok |
| Fixed:Optimal@0.2 | 200 | power80 | `~.` | lik_ratio | 0.502 | 0.962 | 0.9 | ok |
| Fixed:Optimal@0.2 | 50 | power20 | `~.` | score | 0.08 | 0.904 | 0.9 | ok |
| Fixed:Optimal@0.2 | 200 | power20 | `~.` | score | 0.096 | 0.962 | 0.9 | ok |
| Fixed:Optimal@0.2 | 50 | power50 | `~.` | score | 0.158 | 0.924 | 0.9 | ok |
| Fixed:Optimal@0.2 | 200 | power50 | `~.` | score | 0.27 | 0.96 | 0.9 | ok |
| Fixed:Optimal@0.2 | 50 | power80 | `~.` | score | 0.282 | 0.933 | 0.9 | ok |
| Fixed:Optimal@0.2 | 200 | power80 | `~.` | score | 0.526 | 0.96 | 0.9 | ok |
| Fixed:Optimal@0.2 | 50 | power20 | `~.` | wald | 0.24 | 0.878 | 0.9 | ok |
| Fixed:Optimal@0.2 | 200 | power20 | `~.` | wald | 0.146 | 0.948 | 0.9 | ok |
| Fixed:Optimal@0.2 | 50 | power50 | `~.` | wald | 0.395 | 0.891 | 0.9 | ok |
| Fixed:Optimal@0.2 | 200 | power50 | `~.` | wald | 0.374 | 0.946 | 0.9 | ok |
| Fixed:Optimal@0.2 | 50 | power80 | `~.` | wald | 0.676 | 0.903 | 0.9 | ok |
| Fixed:Optimal@0.2 | 200 | power80 | `~.` | wald | 0.652 | 0.954 | 0.9 | ok |
| Fixed:Optimal@0.2 | 50 | power20 | `~1` | gradient | 0.166 | 0.866 | 0.9 | ok |
| Fixed:Optimal@0.2 | 200 | power20 | `~1` | gradient | 0.194 | 0.844 | 0.9 | ok |
| Fixed:Optimal@0.2 | 50 | power50 | `~1` | gradient | 0.326 | 0.878 | 0.9 | ok |
| Fixed:Optimal@0.2 | 200 | power50 | `~1` | gradient | 0.314 | 0.884 | 0.9 | ok |
| Fixed:Optimal@0.2 | 50 | power80 | `~1` | gradient | 0.522 | 0.876 | 0.9 | ok |
| Fixed:Optimal@0.2 | 200 | power80 | `~1` | gradient | 0.492 | 0.894 | 0.9 | ok |
| Fixed:Optimal@0.2 | 50 | power20 | `~1` | lik_ratio | 0.012 | 0.922 | 0.9 | ok |
| Fixed:Optimal@0.2 | 200 | power20 | `~1` | lik_ratio | 0.024 | 0.96 | 0.9 | ok |
| Fixed:Optimal@0.2 | 50 | power50 | `~1` | lik_ratio | 0.016 | 0.942 | 0.9 | ok |
| Fixed:Optimal@0.2 | 200 | power50 | `~1` | lik_ratio | 0.038 | 0.976 | 0.9 | ok |
| Fixed:Optimal@0.2 | 50 | power80 | `~1` | lik_ratio | 0.036 | 0.954 | 0.9 | ok |
| Fixed:Optimal@0.2 | 200 | power80 | `~1` | lik_ratio | 0.1 | 0.978 | 0.9 | ok |
| Fixed:Optimal@0.2 | 50 | power20 | `~1` | score | 0.012 | 0.962 | 0.9 | ok |
| Fixed:Optimal@0.2 | 200 | power20 | `~1` | score | 0.026 | 0.958 | 0.9 | ok |
| Fixed:Optimal@0.2 | 50 | power50 | `~1` | score | 0.03 | 0.968 | 0.9 | ok |
| Fixed:Optimal@0.2 | 200 | power50 | `~1` | score | 0.05 | 0.978 | 0.9 | ok |
| Fixed:Optimal@0.2 | 50 | power80 | `~1` | score | 0.078 | 0.974 | 0.9 | ok |
| Fixed:Optimal@0.2 | 200 | power80 | `~1` | score | 0.136 | 0.972 | 0.9 | ok |
| Fixed:Optimal@0.2 | 50 | power20 | `~1` | wald | 0.086 | 0.922 | 0.9 | ok |
| Fixed:Optimal@0.2 | 200 | power20 | `~1` | wald | 0.058 | 0.96 | 0.9 | ok |
| Fixed:Optimal@0.2 | 50 | power50 | `~1` | wald | 0.17 | 0.946 | 0.9 | ok |
| Fixed:Optimal@0.2 | 200 | power50 | `~1` | wald | 0.138 | 0.97 | 0.9 | ok |
| Fixed:Optimal@0.2 | 50 | power80 | `~1` | wald | 0.352 | 0.954 | 0.9 | ok |
| Fixed:Optimal@0.2 | 200 | power80 | `~1` | wald | 0.272 | 0.962 | 0.9 | ok |
| Fixed:OptimalBlocks | 50 | power20 | `~.` | gradient | 0.237 | 0.89 | 0.9 | ok |
| Fixed:OptimalBlocks | 200 | power20 | `~.` | gradient | 0.172 | 0.968 | 0.9 | ok |
| Fixed:OptimalBlocks | 50 | power50 | `~.` | gradient | 0.494 | 0.906 | 0.9 | ok |
| Fixed:OptimalBlocks | 200 | power50 | `~.` | gradient | 0.462 | 0.958 | 0.9 | ok |
| Fixed:OptimalBlocks | 50 | power80 | `~.` | gradient | 0.826 | 0.914 | 0.9 | ok |
| Fixed:OptimalBlocks | 200 | power80 | `~.` | gradient | 0.792 | 0.956 | 0.9 | ok |
| Fixed:OptimalBlocks | 50 | power20 | `~.` | lik_ratio | 0.12 | 0.955 | 0.9 | ok |
| Fixed:OptimalBlocks | 200 | power20 | `~.` | lik_ratio | 0.156 | 0.97 | 0.9 | ok |
| Fixed:OptimalBlocks | 50 | power50 | `~.` | lik_ratio | 0.304 | 0.937 | 0.9 | ok |
| Fixed:OptimalBlocks | 200 | power50 | `~.` | lik_ratio | 0.442 | 0.964 | 0.9 | ok |
| Fixed:OptimalBlocks | 50 | power80 | `~.` | lik_ratio | 0.605 | 0.945 | 0.9 | ok |
| Fixed:OptimalBlocks | 200 | power80 | `~.` | lik_ratio | 0.772 | 0.968 | 0.9 | ok |
| Fixed:OptimalBlocks | 50 | power20 | `~.` | rand | 0.142 |  | 0.95 | ok |
| Fixed:OptimalBlocks | 200 | power20 | `~.` | rand | 0.176 |  | 0.95 | ok |
| Fixed:OptimalBlocks | 50 | power50 | `~.` | rand | 0.375 |  | 0.95 | ok |
| Fixed:OptimalBlocks | 200 | power50 | `~.` | rand | 0.466 |  | 0.95 | ok |
| Fixed:OptimalBlocks | 50 | power80 | `~.` | rand | 0.728 |  | 0.95 | ok |
| Fixed:OptimalBlocks | 200 | power80 | `~.` | rand | 0.762 |  | 0.95 | ok |
| Fixed:OptimalBlocks | 50 | power20 | `~.` | score | 0.127 | 0.967 | 0.9 | ok |
| Fixed:OptimalBlocks | 200 | power20 | `~.` | score | 0.156 | 0.97 | 0.9 | ok |
| Fixed:OptimalBlocks | 50 | power50 | `~.` | score | 0.314 | 0.96 | 0.9 | ok |
| Fixed:OptimalBlocks | 200 | power50 | `~.` | score | 0.44 | 0.964 | 0.9 | ok |
| Fixed:OptimalBlocks | 50 | power80 | `~.` | score | 0.613 | 0.949 | 0.9 | ok |
| Fixed:OptimalBlocks | 200 | power80 | `~.` | score | 0.77 | 0.968 | 0.9 | ok |
| Fixed:OptimalBlocks | 50 | power20 | `~.` | wald | 0.212 | 0.906 | 0.9 | ok |
| Fixed:OptimalBlocks | 200 | power20 | `~.` | wald | 0.162 | 0.97 | 0.9 | ok |
| Fixed:OptimalBlocks | 50 | power50 | `~.` | wald | 0.443 | 0.909 | 0.9 | ok |
| Fixed:OptimalBlocks | 200 | power50 | `~.` | wald | 0.456 | 0.962 | 0.9 | ok |
| Fixed:OptimalBlocks | 50 | power80 | `~.` | wald | 0.762 | 0.923 | 0.9 | ok |
| Fixed:OptimalBlocks | 200 | power80 | `~.` | wald | 0.782 | 0.962 | 0.9 | ok |
| Fixed:OptimalBlocks | 50 | power20 | `~1` | gradient | 0.26 | 0.856 | 0.795 | ok |
| Fixed:OptimalBlocks | 200 | power20 | `~1` | gradient | 0.224 | 0.864 | 0.81 | ok |
| Fixed:OptimalBlocks | 50 | power50 | `~1` | gradient | 0.462 | 0.86 | 0.785 | ok |
| Fixed:OptimalBlocks | 200 | power50 | `~1` | gradient | 0.414 | 0.862 | 0.855 | ok |
| Fixed:OptimalBlocks | 50 | power80 | `~1` | gradient | 0.708 | 0.854 | 0.775 | ok |
| Fixed:OptimalBlocks | 200 | power80 | `~1` | gradient | 0.666 | 0.864 | 0.82 | ok |
| Fixed:OptimalBlocks | 50 | power20 | `~1` | lik_ratio | 0.076 | 0.956 | 0.795 | ok |
| Fixed:OptimalBlocks | 200 | power20 | `~1` | lik_ratio | 0.082 | 0.952 | 0.81 | ok |
| Fixed:OptimalBlocks | 50 | power50 | `~1` | lik_ratio | 0.19 | 0.954 | 0.79 | ok |
| Fixed:OptimalBlocks | 200 | power50 | `~1` | lik_ratio | 0.2 | 0.962 | 0.855 | ok |
| Fixed:OptimalBlocks | 50 | power80 | `~1` | lik_ratio | 0.416 | 0.96 | 0.78 | ok |
| Fixed:OptimalBlocks | 200 | power80 | `~1` | lik_ratio | 0.39 | 0.978 | 0.82 | ok |
| Fixed:OptimalBlocks | 50 | power20 | `~1` | rand | 0.114 |  | 0.95 | ok |
| Fixed:OptimalBlocks | 200 | power20 | `~1` | rand | 0.126 |  | 0.95 | ok |
| Fixed:OptimalBlocks | 50 | power50 | `~1` | rand | 0.23 |  | 0.95 | ok |
| Fixed:OptimalBlocks | 200 | power50 | `~1` | rand | 0.242 |  | 0.95 | ok |
| Fixed:OptimalBlocks | 50 | power80 | `~1` | rand | 0.444 |  | 0.95 | ok |
| Fixed:OptimalBlocks | 200 | power80 | `~1` | rand | 0.436 |  | 0.95 | ok |
| Fixed:OptimalBlocks | 50 | power20 | `~1` | score | 0.07 | 0.96 | 0.795 | ok |
| Fixed:OptimalBlocks | 200 | power20 | `~1` | score | 0.082 | 0.954 | 0.81 | ok |
| Fixed:OptimalBlocks | 50 | power50 | `~1` | score | 0.176 | 0.97 | 0.795 | ok |
| Fixed:OptimalBlocks | 200 | power50 | `~1` | score | 0.19 | 0.962 | 0.855 | ok |
| Fixed:OptimalBlocks | 50 | power80 | `~1` | score | 0.378 | 0.964 | 0.79 | ok |
| Fixed:OptimalBlocks | 200 | power80 | `~1` | score | 0.378 | 0.976 | 0.825 | ok |
| Fixed:OptimalBlocks | 50 | power20 | `~1` | wald | 0.118 | 0.944 | 0.9 | ok |
| Fixed:OptimalBlocks | 200 | power20 | `~1` | wald | 0.088 | 0.952 | 0.9 | ok |
| Fixed:OptimalBlocks | 50 | power50 | `~1` | wald | 0.244 | 0.952 | 0.9 | ok |
| Fixed:OptimalBlocks | 200 | power50 | `~1` | wald | 0.204 | 0.956 | 0.9 | ok |
| Fixed:OptimalBlocks | 50 | power80 | `~1` | wald | 0.474 | 0.948 | 0.9 | ok |
| Fixed:OptimalBlocks | 200 | power80 | `~1` | wald | 0.394 | 0.968 | 0.9 | ok |
| Fixed:OptimalBlocks@0.2 | 50 | power20 | `~.` | gradient | 0.226 | 0.894 | 0.9 | ok |
| Fixed:OptimalBlocks@0.2 | 200 | power20 | `~.` | gradient | 0.126 | 0.954 | 0.9 | ok |
| Fixed:OptimalBlocks@0.2 | 50 | power50 | `~.` | gradient | 0.434 | 0.912 | 0.9 | ok |
| Fixed:OptimalBlocks@0.2 | 200 | power50 | `~.` | gradient | 0.322 | 0.956 | 0.9 | ok |
| Fixed:OptimalBlocks@0.2 | 50 | power80 | `~.` | gradient | 0.65 | 0.904 | 0.9 | ok |
| Fixed:OptimalBlocks@0.2 | 200 | power80 | `~.` | gradient | 0.598 | 0.958 | 0.9 | ok |
| Fixed:OptimalBlocks@0.2 | 50 | power20 | `~.` | lik_ratio | 0.068 | 0.874 | 0.9 | ok |
| Fixed:OptimalBlocks@0.2 | 200 | power20 | `~.` | lik_ratio | 0.08 | 0.966 | 0.9 | ok |
| Fixed:OptimalBlocks@0.2 | 50 | power50 | `~.` | lik_ratio | 0.116 | 0.886 | 0.9 | ok |
| Fixed:OptimalBlocks@0.2 | 200 | power50 | `~.` | lik_ratio | 0.234 | 0.972 | 0.9 | ok |
| Fixed:OptimalBlocks@0.2 | 50 | power80 | `~.` | lik_ratio | 0.218 | 0.908 | 0.9 | ok |
| Fixed:OptimalBlocks@0.2 | 200 | power80 | `~.` | lik_ratio | 0.496 | 0.964 | 0.9 | ok |
| Fixed:OptimalBlocks@0.2 | 50 | power20 | `~.` | rand | 0.124 |  | 0.95 | ok |
| Fixed:OptimalBlocks@0.2 | 200 | power20 | `~.` | rand | 0.122 |  | 0.95 | ok |
| Fixed:OptimalBlocks@0.2 | 50 | power50 | `~.` | rand | 0.3 |  | 0.95 | ok |
| Fixed:OptimalBlocks@0.2 | 200 | power50 | `~.` | rand | 0.322 |  | 0.95 | ok |
| Fixed:OptimalBlocks@0.2 | 50 | power80 | `~.` | rand | 0.505 |  | 0.95 | ok |
| Fixed:OptimalBlocks@0.2 | 200 | power80 | `~.` | rand | 0.598 |  | 0.95 | ok |
| Fixed:OptimalBlocks@0.2 | 50 | power20 | `~.` | score | 0.084 | 0.903 | 0.9 | ok |
| Fixed:OptimalBlocks@0.2 | 200 | power20 | `~.` | score | 0.086 | 0.97 | 0.9 | ok |
| Fixed:OptimalBlocks@0.2 | 50 | power50 | `~.` | score | 0.152 | 0.917 | 0.9 | ok |
| Fixed:OptimalBlocks@0.2 | 200 | power50 | `~.` | score | 0.262 | 0.962 | 0.9 | ok |
| Fixed:OptimalBlocks@0.2 | 50 | power80 | `~.` | score | 0.29 | 0.935 | 0.9 | ok |
| Fixed:OptimalBlocks@0.2 | 200 | power80 | `~.` | score | 0.52 | 0.962 | 0.9 | ok |
| Fixed:OptimalBlocks@0.2 | 50 | power20 | `~.` | wald | 0.24 | 0.891 | 0.9 | ok |
| Fixed:OptimalBlocks@0.2 | 200 | power20 | `~.` | wald | 0.148 | 0.956 | 0.9 | ok |
| Fixed:OptimalBlocks@0.2 | 50 | power50 | `~.` | wald | 0.427 | 0.903 | 0.9 | ok |
| Fixed:OptimalBlocks@0.2 | 200 | power50 | `~.` | wald | 0.372 | 0.942 | 0.9 | ok |
| Fixed:OptimalBlocks@0.2 | 50 | power80 | `~.` | wald | 0.643 | 0.899 | 0.9 | ok |
| Fixed:OptimalBlocks@0.2 | 200 | power80 | `~.` | wald | 0.624 | 0.952 | 0.9 | ok |
| Fixed:OptimalBlocks@0.2 | 50 | power20 | `~1` | gradient | 0.178 | 0.854 | 0.835 | ok |
| Fixed:OptimalBlocks@0.2 | 200 | power20 | `~1` | gradient | 0.198 | 0.872 | 0.9 | ok |
| Fixed:OptimalBlocks@0.2 | 50 | power50 | `~1` | gradient | 0.356 | 0.83 | 0.825 | ok |
| Fixed:OptimalBlocks@0.2 | 200 | power50 | `~1` | gradient | 0.318 | 0.872 | 0.9 | ok |
| Fixed:OptimalBlocks@0.2 | 50 | power80 | `~1` | gradient | 0.536 | 0.83 | 0.75 | ok |
| Fixed:OptimalBlocks@0.2 | 200 | power80 | `~1` | gradient | 0.49 | 0.888 | 0.8 | ok |
| Fixed:OptimalBlocks@0.2 | 50 | power20 | `~1` | lik_ratio | 0.004 | 0.918 | 0.9 | ok |
| Fixed:OptimalBlocks@0.2 | 200 | power20 | `~1` | lik_ratio | 0.032 | 0.966 | 0.9 | ok |
| Fixed:OptimalBlocks@0.2 | 50 | power50 | `~1` | lik_ratio | 0.03 | 0.93 | 0.83 | ok |
| Fixed:OptimalBlocks@0.2 | 200 | power50 | `~1` | lik_ratio | 0.044 | 0.974 | 0.9 | ok |
| Fixed:OptimalBlocks@0.2 | 50 | power80 | `~1` | lik_ratio | 0.058 | 0.932 | 0.765 | ok |
| Fixed:OptimalBlocks@0.2 | 200 | power80 | `~1` | lik_ratio | 0.102 | 0.97 | 0.9 | ok |
| Fixed:OptimalBlocks@0.2 | 50 | power20 | `~1` | rand | 0.068 |  | 0.95 | ok |
| Fixed:OptimalBlocks@0.2 | 200 | power20 | `~1` | rand | 0.108 |  | 0.95 | ok |
| Fixed:OptimalBlocks@0.2 | 50 | power50 | `~1` | rand | 0.192 |  | 0.95 | ok |
| Fixed:OptimalBlocks@0.2 | 200 | power50 | `~1` | rand | 0.188 |  | 0.95 | ok |
| Fixed:OptimalBlocks@0.2 | 50 | power80 | `~1` | rand | 0.354 |  | 0.95 | ok |
| Fixed:OptimalBlocks@0.2 | 200 | power80 | `~1` | rand | 0.344 |  | 0.95 | ok |
| Fixed:OptimalBlocks@0.2 | 50 | power20 | `~1` | score | 0.01 | 0.958 | 0.9 | ok |
| Fixed:OptimalBlocks@0.2 | 200 | power20 | `~1` | score | 0.038 | 0.966 | 0.9 | ok |
| Fixed:OptimalBlocks@0.2 | 50 | power50 | `~1` | score | 0.046 | 0.96 | 0.9 | ok |
| Fixed:OptimalBlocks@0.2 | 200 | power50 | `~1` | score | 0.058 | 0.97 | 0.9 | ok |
| Fixed:OptimalBlocks@0.2 | 50 | power80 | `~1` | score | 0.094 | 0.962 | 0.77 | ok |
| Fixed:OptimalBlocks@0.2 | 200 | power80 | `~1` | score | 0.122 | 0.968 | 0.9 | ok |
| Fixed:OptimalBlocks@0.2 | 50 | power20 | `~1` | wald | 0.112 | 0.924 | 0.9 | ok |
| Fixed:OptimalBlocks@0.2 | 200 | power20 | `~1` | wald | 0.088 | 0.96 | 0.9 | ok |
| Fixed:OptimalBlocks@0.2 | 50 | power50 | `~1` | wald | 0.212 | 0.928 | 0.9 | ok |
| Fixed:OptimalBlocks@0.2 | 200 | power50 | `~1` | wald | 0.14 | 0.962 | 0.9 | ok |
| Fixed:OptimalBlocks@0.2 | 50 | power80 | `~1` | wald | 0.37 | 0.934 | 0.9 | ok |
| Fixed:OptimalBlocks@0.2 | 200 | power80 | `~1` | wald | 0.26 | 0.962 | 0.9 | ok |
| Fixed:Rerandomization | 50 | power20 | `~.` | gradient | 0.223 | 0.904 | 0.9 | ok |
| Fixed:Rerandomization | 200 | power20 | `~.` | gradient | 0.138 | 0.946 | 0.9 | ok |
| Fixed:Rerandomization | 50 | power50 | `~.` | gradient | 0.514 | 0.904 | 0.9 | ok |
| Fixed:Rerandomization | 200 | power50 | `~.` | gradient | 0.5 | 0.968 | 0.9 | ok |
| Fixed:Rerandomization | 50 | power80 | `~.` | gradient | 0.78 | 0.906 | 0.9 | ok |
| Fixed:Rerandomization | 200 | power80 | `~.` | gradient | 0.812 | 0.958 | 0.9 | ok |
| Fixed:Rerandomization | 50 | power20 | `~.` | lik_ratio | 0.118 | 0.951 | 0.9 | ok |
| Fixed:Rerandomization | 200 | power20 | `~.` | lik_ratio | 0.13 | 0.952 | 0.9 | ok |
| Fixed:Rerandomization | 50 | power50 | `~.` | lik_ratio | 0.342 | 0.949 | 0.9 | ok |
| Fixed:Rerandomization | 200 | power50 | `~.` | lik_ratio | 0.462 | 0.974 | 0.9 | ok |
| Fixed:Rerandomization | 50 | power80 | `~.` | lik_ratio | 0.643 | 0.931 | 0.9 | ok |
| Fixed:Rerandomization | 200 | power80 | `~.` | lik_ratio | 0.792 | 0.972 | 0.9 | ok |
| Fixed:Rerandomization | 50 | power20 | `~.` | rand | 0.158 |  | 0.95 | ok |
| Fixed:Rerandomization | 200 | power20 | `~.` | rand | 0.14 |  | 0.95 | ok |
| Fixed:Rerandomization | 50 | power50 | `~.` | rand | 0.419 |  | 0.95 | ok |
| Fixed:Rerandomization | 200 | power50 | `~.` | rand | 0.482 |  | 0.95 | ok |
| Fixed:Rerandomization | 50 | power80 | `~.` | rand | 0.71 |  | 0.95 | ok |
| Fixed:Rerandomization | 200 | power80 | `~.` | rand | 0.802 |  | 0.95 | ok |
| Fixed:Rerandomization | 50 | power20 | `~.` | score | 0.122 | 0.951 | 0.9 | ok |
| Fixed:Rerandomization | 200 | power20 | `~.` | score | 0.13 | 0.952 | 0.9 | ok |
| Fixed:Rerandomization | 50 | power50 | `~.` | score | 0.348 | 0.951 | 0.9 | ok |
| Fixed:Rerandomization | 200 | power50 | `~.` | score | 0.46 | 0.972 | 0.9 | ok |
| Fixed:Rerandomization | 50 | power80 | `~.` | score | 0.643 | 0.941 | 0.9 | ok |
| Fixed:Rerandomization | 200 | power80 | `~.` | score | 0.792 | 0.972 | 0.9 | ok |
| Fixed:Rerandomization | 50 | power20 | `~.` | wald | 0.207 | 0.912 | 0.9 | ok |
| Fixed:Rerandomization | 200 | power20 | `~.` | wald | 0.144 | 0.948 | 0.9 | ok |
| Fixed:Rerandomization | 50 | power50 | `~.` | wald | 0.467 | 0.917 | 0.9 | ok |
| Fixed:Rerandomization | 200 | power50 | `~.` | wald | 0.468 | 0.97 | 0.9 | ok |
| Fixed:Rerandomization | 50 | power80 | `~.` | wald | 0.749 | 0.919 | 0.9 | ok |
| Fixed:Rerandomization | 200 | power80 | `~.` | wald | 0.808 | 0.964 | 0.9 | ok |
| Fixed:Rerandomization | 50 | power20 | `~1` | gradient | 0.242 | 0.844 | 0.745 | ok |
| Fixed:Rerandomization | 200 | power20 | `~1` | gradient | 0.214 | 0.86 | 0.82 | ok |
| Fixed:Rerandomization | 50 | power50 | `~1` | gradient | 0.446 | 0.864 | 0.815 | ok |
| Fixed:Rerandomization | 200 | power50 | `~1` | gradient | 0.448 | 0.898 | 0.82 | ok |
| Fixed:Rerandomization | 50 | power80 | `~1` | gradient | 0.714 | 0.856 | 0.76 | ok |
| Fixed:Rerandomization | 200 | power80 | `~1` | gradient | 0.692 | 0.894 | 0.82 | ok |
| Fixed:Rerandomization | 50 | power20 | `~1` | lik_ratio | 0.09 | 0.956 | 0.755 | ok |
| Fixed:Rerandomization | 200 | power20 | `~1` | lik_ratio | 0.06 | 0.966 | 0.825 | ok |
| Fixed:Rerandomization | 50 | power50 | `~1` | lik_ratio | 0.162 | 0.974 | 0.815 | ok |
| Fixed:Rerandomization | 200 | power50 | `~1` | lik_ratio | 0.204 | 0.97 | 0.82 | ok |
| Fixed:Rerandomization | 50 | power80 | `~1` | lik_ratio | 0.394 | 0.978 | 0.77 | ok |
| Fixed:Rerandomization | 200 | power80 | `~1` | lik_ratio | 0.402 | 0.98 | 0.82 | ok |
| Fixed:Rerandomization | 50 | power20 | `~1` | rand | 0.126 |  | 0.95 | ok |
| Fixed:Rerandomization | 200 | power20 | `~1` | rand | 0.098 |  | 0.95 | ok |
| Fixed:Rerandomization | 50 | power50 | `~1` | rand | 0.23 |  | 0.95 | ok |
| Fixed:Rerandomization | 200 | power50 | `~1` | rand | 0.254 |  | 0.95 | ok |
| Fixed:Rerandomization | 50 | power80 | `~1` | rand | 0.474 |  | 0.95 | ok |
| Fixed:Rerandomization | 200 | power80 | `~1` | rand | 0.508 |  | 0.95 | ok |
| Fixed:Rerandomization | 50 | power20 | `~1` | score | 0.082 | 0.954 | 0.76 | ok |
| Fixed:Rerandomization | 200 | power20 | `~1` | score | 0.058 | 0.966 | 0.825 | ok |
| Fixed:Rerandomization | 50 | power50 | `~1` | score | 0.15 | 0.978 | 0.82 | ok |
| Fixed:Rerandomization | 200 | power50 | `~1` | score | 0.202 | 0.97 | 0.82 | ok |
| Fixed:Rerandomization | 50 | power80 | `~1` | score | 0.368 | 0.98 | 0.765 | ok |
| Fixed:Rerandomization | 200 | power80 | `~1` | score | 0.396 | 0.978 | 0.82 | ok |
| Fixed:Rerandomization | 50 | power20 | `~1` | wald | 0.126 | 0.956 | 0.9 | ok |
| Fixed:Rerandomization | 200 | power20 | `~1` | wald | 0.074 | 0.962 | 0.9 | ok |
| Fixed:Rerandomization | 50 | power50 | `~1` | wald | 0.22 | 0.964 | 0.9 | ok |
| Fixed:Rerandomization | 200 | power50 | `~1` | wald | 0.212 | 0.962 | 0.9 | ok |
| Fixed:Rerandomization | 50 | power80 | `~1` | wald | 0.48 | 0.956 | 0.9 | ok |
| Fixed:Rerandomization | 200 | power80 | `~1` | wald | 0.424 | 0.978 | 0.9 | ok |
| Fixed:Rerandomization@0.2 | 50 | power20 | `~.` | gradient | 0.198 | 0.87 | 0.9 | ok |
| Fixed:Rerandomization@0.2 | 200 | power20 | `~.` | gradient | 0.13 | 0.958 | 0.9 | ok |
| Fixed:Rerandomization@0.2 | 50 | power50 | `~.` | gradient | 0.386 | 0.896 | 0.9 | ok |
| Fixed:Rerandomization@0.2 | 200 | power50 | `~.` | gradient | 0.348 | 0.958 | 0.9 | ok |
| Fixed:Rerandomization@0.2 | 50 | power80 | `~.` | gradient | 0.621 | 0.896 | 0.9 | ok |
| Fixed:Rerandomization@0.2 | 200 | power80 | `~.` | gradient | 0.598 | 0.934 | 0.9 | ok |
| Fixed:Rerandomization@0.2 | 50 | power20 | `~.` | lik_ratio | 0.03 | 0.86 | 0.9 | ok |
| Fixed:Rerandomization@0.2 | 200 | power20 | `~.` | lik_ratio | 0.072 | 0.96 | 0.9 | ok |
| Fixed:Rerandomization@0.2 | 50 | power50 | `~.` | lik_ratio | 0.118 | 0.89 | 0.9 | ok |
| Fixed:Rerandomization@0.2 | 200 | power50 | `~.` | lik_ratio | 0.264 | 0.962 | 0.9 | ok |
| Fixed:Rerandomization@0.2 | 50 | power80 | `~.` | lik_ratio | 0.21 | 0.906 | 0.9 | ok |
| Fixed:Rerandomization@0.2 | 200 | power80 | `~.` | lik_ratio | 0.472 | 0.944 | 0.9 | ok |
| Fixed:Rerandomization@0.2 | 50 | power20 | `~.` | rand | 0.126 |  | 0.95 | ok |
| Fixed:Rerandomization@0.2 | 200 | power20 | `~.` | rand | 0.13 |  | 0.95 | ok |
| Fixed:Rerandomization@0.2 | 50 | power50 | `~.` | rand | 0.279 |  | 0.95 | ok |
| Fixed:Rerandomization@0.2 | 200 | power50 | `~.` | rand | 0.352 |  | 0.95 | ok |
| Fixed:Rerandomization@0.2 | 50 | power80 | `~.` | rand | 0.52 |  | 0.95 | ok |
| Fixed:Rerandomization@0.2 | 200 | power80 | `~.` | rand | 0.592 |  | 0.95 | ok |
| Fixed:Rerandomization@0.2 | 50 | power20 | `~.` | score | 0.07 | 0.91 | 0.9 | ok |
| Fixed:Rerandomization@0.2 | 200 | power20 | `~.` | score | 0.082 | 0.962 | 0.9 | ok |
| Fixed:Rerandomization@0.2 | 50 | power50 | `~.` | score | 0.146 | 0.904 | 0.9 | ok |
| Fixed:Rerandomization@0.2 | 200 | power50 | `~.` | score | 0.278 | 0.968 | 0.9 | ok |
| Fixed:Rerandomization@0.2 | 50 | power80 | `~.` | score | 0.279 | 0.929 | 0.9 | ok |
| Fixed:Rerandomization@0.2 | 200 | power80 | `~.` | score | 0.498 | 0.948 | 0.9 | ok |
| Fixed:Rerandomization@0.2 | 50 | power20 | `~.` | wald | 0.215 | 0.881 | 0.9 | ok |
| Fixed:Rerandomization@0.2 | 200 | power20 | `~.` | wald | 0.144 | 0.954 | 0.9 | ok |
| Fixed:Rerandomization@0.2 | 50 | power50 | `~.` | wald | 0.387 | 0.912 | 0.9 | ok |
| Fixed:Rerandomization@0.2 | 200 | power50 | `~.` | wald | 0.384 | 0.952 | 0.9 | ok |
| Fixed:Rerandomization@0.2 | 50 | power80 | `~.` | wald | 0.633 | 0.896 | 0.9 | ok |
| Fixed:Rerandomization@0.2 | 200 | power80 | `~.` | wald | 0.626 | 0.944 | 0.9 | ok |
| Fixed:Rerandomization@0.2 | 50 | power20 | `~1` | gradient | 0.204 | 0.834 | 0.745 | ok |
| Fixed:Rerandomization@0.2 | 200 | power20 | `~1` | gradient | 0.17 | 0.882 | 0.805 | ok |
| Fixed:Rerandomization@0.2 | 50 | power50 | `~1` | gradient | 0.33 | 0.836 | 0.785 | ok |
| Fixed:Rerandomization@0.2 | 200 | power50 | `~1` | gradient | 0.346 | 0.876 | 0.9 | ok |
| Fixed:Rerandomization@0.2 | 50 | power80 | `~1` | gradient | 0.53 | 0.818 | 0.775 | ok |
| Fixed:Rerandomization@0.2 | 200 | power80 | `~1` | gradient | 0.464 | 0.858 | 0.795 | ok |
| Fixed:Rerandomization@0.2 | 50 | power20 | `~1` | lik_ratio | 0.018 | 0.914 | 0.76 | ok |
| Fixed:Rerandomization@0.2 | 200 | power20 | `~1` | lik_ratio | 0.016 | 0.978 | 0.805 | ok |
| Fixed:Rerandomization@0.2 | 50 | power50 | `~1` | lik_ratio | 0.026 | 0.93 | 0.795 | ok |
| Fixed:Rerandomization@0.2 | 200 | power50 | `~1` | lik_ratio | 0.06 | 0.97 | 0.9 | ok |
| Fixed:Rerandomization@0.2 | 50 | power80 | `~1` | lik_ratio | 0.068 | 0.93 | 0.775 | ok |
| Fixed:Rerandomization@0.2 | 200 | power80 | `~1` | lik_ratio | 0.142 | 0.97 | 0.795 | ok |
| Fixed:Rerandomization@0.2 | 50 | power20 | `~1` | rand | 0.112 |  | 0.95 | ok |
| Fixed:Rerandomization@0.2 | 200 | power20 | `~1` | rand | 0.08 |  | 0.95 | ok |
| Fixed:Rerandomization@0.2 | 50 | power50 | `~1` | rand | 0.212 |  | 0.95 | ok |
| Fixed:Rerandomization@0.2 | 200 | power50 | `~1` | rand | 0.216 |  | 0.95 | ok |
| Fixed:Rerandomization@0.2 | 50 | power80 | `~1` | rand | 0.368 |  | 0.95 | ok |
| Fixed:Rerandomization@0.2 | 200 | power80 | `~1` | rand | 0.334 |  | 0.95 | ok |
| Fixed:Rerandomization@0.2 | 50 | power20 | `~1` | score | 0.02 | 0.956 | 0.765 | ok |
| Fixed:Rerandomization@0.2 | 200 | power20 | `~1` | score | 0.016 | 0.976 | 0.81 | ok |
| Fixed:Rerandomization@0.2 | 50 | power50 | `~1` | score | 0.044 | 0.962 | 0.8 | ok |
| Fixed:Rerandomization@0.2 | 200 | power50 | `~1` | score | 0.09 | 0.972 | 0.9 | ok |
| Fixed:Rerandomization@0.2 | 50 | power80 | `~1` | score | 0.112 | 0.956 | 0.785 | ok |
| Fixed:Rerandomization@0.2 | 200 | power80 | `~1` | score | 0.166 | 0.97 | 0.795 | ok |
| Fixed:Rerandomization@0.2 | 50 | power20 | `~1` | wald | 0.136 | 0.924 | 0.9 | ok |
| Fixed:Rerandomization@0.2 | 200 | power20 | `~1` | wald | 0.064 | 0.972 | 0.9 | ok |
| Fixed:Rerandomization@0.2 | 50 | power50 | `~1` | wald | 0.202 | 0.932 | 0.9 | ok |
| Fixed:Rerandomization@0.2 | 200 | power50 | `~1` | wald | 0.168 | 0.964 | 0.9 | ok |
| Fixed:Rerandomization@0.2 | 50 | power80 | `~1` | wald | 0.368 | 0.936 | 0.9 | ok |
| Fixed:Rerandomization@0.2 | 200 | power80 | `~1` | wald | 0.272 | 0.964 | 0.9 | ok |
| SeqOneByOne:Atkinson | 50 | power20 | `~.` | gradient | 0.23 | 0.884 | 0.9 | ok |
| SeqOneByOne:Atkinson | 200 | power20 | `~.` | gradient | 0.182 | 0.958 | 0.9 | ok |
| SeqOneByOne:Atkinson | 50 | power50 | `~.` | gradient | 0.516 | 0.91 | 0.9 | ok |
| SeqOneByOne:Atkinson | 200 | power50 | `~.` | gradient | 0.466 | 0.968 | 0.9 | ok |
| SeqOneByOne:Atkinson | 50 | power80 | `~.` | gradient | 0.828 | 0.938 | 0.9 | ok |
| SeqOneByOne:Atkinson | 200 | power80 | `~.` | gradient | 0.818 | 0.952 | 0.9 | ok |
| SeqOneByOne:Atkinson | 50 | power20 | `~.` | lik_ratio | 0.128 | 0.932 | 0.9 | ok |
| SeqOneByOne:Atkinson | 200 | power20 | `~.` | lik_ratio | 0.166 | 0.964 | 0.9 | ok |
| SeqOneByOne:Atkinson | 50 | power50 | `~.` | lik_ratio | 0.316 | 0.955 | 0.9 | ok |
| SeqOneByOne:Atkinson | 200 | power50 | `~.` | lik_ratio | 0.438 | 0.972 | 0.9 | ok |
| SeqOneByOne:Atkinson | 50 | power80 | `~.` | lik_ratio | 0.642 | 0.951 | 0.9 | ok |
| SeqOneByOne:Atkinson | 200 | power80 | `~.` | lik_ratio | 0.776 | 0.956 | 0.9 | ok |
| SeqOneByOne:Atkinson | 50 | power20 | `~.` | rand | 0.163 |  | 0.95 | ok |
| SeqOneByOne:Atkinson | 200 | power20 | `~.` | rand | 0.172 |  | 0.95 | ok |
| SeqOneByOne:Atkinson | 50 | power50 | `~.` | rand | 0.406 |  | 0.95 | ok |
| SeqOneByOne:Atkinson | 200 | power50 | `~.` | rand | 0.458 |  | 0.95 | ok |
| SeqOneByOne:Atkinson | 50 | power80 | `~.` | rand | 0.708 |  | 0.95 | ok |
| SeqOneByOne:Atkinson | 200 | power80 | `~.` | rand | 0.8 |  | 0.95 | ok |
| SeqOneByOne:Atkinson | 50 | power20 | `~.` | score | 0.142 | 0.946 | 0.9 | ok |
| SeqOneByOne:Atkinson | 200 | power20 | `~.` | score | 0.162 | 0.964 | 0.9 | ok |
| SeqOneByOne:Atkinson | 50 | power50 | `~.` | score | 0.336 | 0.97 | 0.9 | ok |
| SeqOneByOne:Atkinson | 200 | power50 | `~.` | score | 0.44 | 0.972 | 0.9 | ok |
| SeqOneByOne:Atkinson | 50 | power80 | `~.` | score | 0.632 | 0.964 | 0.9 | ok |
| SeqOneByOne:Atkinson | 200 | power80 | `~.` | score | 0.774 | 0.956 | 0.9 | ok |
| SeqOneByOne:Atkinson | 50 | power20 | `~.` | wald | 0.2 | 0.903 | 0.9 | ok |
| SeqOneByOne:Atkinson | 200 | power20 | `~.` | wald | 0.166 | 0.962 | 0.9 | ok |
| SeqOneByOne:Atkinson | 50 | power50 | `~.` | wald | 0.465 | 0.909 | 0.9 | ok |
| SeqOneByOne:Atkinson | 200 | power50 | `~.` | wald | 0.456 | 0.97 | 0.9 | ok |
| SeqOneByOne:Atkinson | 50 | power80 | `~.` | wald | 0.768 | 0.939 | 0.9 | ok |
| SeqOneByOne:Atkinson | 200 | power80 | `~.` | wald | 0.786 | 0.952 | 0.9 | ok |
| SeqOneByOne:Atkinson | 50 | power20 | `~1` | gradient | 0.22 | 0.84 | 0.79 | ok |
| SeqOneByOne:Atkinson | 200 | power20 | `~1` | gradient | 0.202 | 0.872 | 0.825 | ok |
| SeqOneByOne:Atkinson | 50 | power50 | `~1` | gradient | 0.442 | 0.87 | 0.9 | ok |
| SeqOneByOne:Atkinson | 200 | power50 | `~1` | gradient | 0.454 | 0.844 | 0.795 | ok |
| SeqOneByOne:Atkinson | 50 | power80 | `~1` | gradient | 0.732 | 0.852 | 0.8 | ok |
| SeqOneByOne:Atkinson | 200 | power80 | `~1` | gradient | 0.704 | 0.88 | 0.835 | ok |
| SeqOneByOne:Atkinson | 50 | power20 | `~1` | lik_ratio | 0.074 | 0.958 | 0.795 | ok |
| SeqOneByOne:Atkinson | 200 | power20 | `~1` | lik_ratio | 0.074 | 0.966 | 0.825 | ok |
| SeqOneByOne:Atkinson | 50 | power50 | `~1` | lik_ratio | 0.182 | 0.96 | 0.9 | ok |
| SeqOneByOne:Atkinson | 200 | power50 | `~1` | lik_ratio | 0.202 | 0.978 | 0.795 | ok |
| SeqOneByOne:Atkinson | 50 | power80 | `~1` | lik_ratio | 0.358 | 0.948 | 0.8 | ok |
| SeqOneByOne:Atkinson | 200 | power80 | `~1` | lik_ratio | 0.416 | 0.972 | 0.835 | ok |
| SeqOneByOne:Atkinson | 50 | power20 | `~1` | rand | 0.114 |  | 0.95 | ok |
| SeqOneByOne:Atkinson | 200 | power20 | `~1` | rand | 0.108 |  | 0.95 | ok |
| SeqOneByOne:Atkinson | 50 | power50 | `~1` | rand | 0.248 |  | 0.95 | ok |
| SeqOneByOne:Atkinson | 200 | power50 | `~1` | rand | 0.292 |  | 0.95 | ok |
| SeqOneByOne:Atkinson | 50 | power80 | `~1` | rand | 0.468 |  | 0.95 | ok |
| SeqOneByOne:Atkinson | 200 | power80 | `~1` | rand | 0.51 |  | 0.95 | ok |
| SeqOneByOne:Atkinson | 50 | power20 | `~1` | score | 0.072 | 0.97 | 0.8 | ok |
| SeqOneByOne:Atkinson | 200 | power20 | `~1` | score | 0.072 | 0.964 | 0.825 | ok |
| SeqOneByOne:Atkinson | 50 | power50 | `~1` | score | 0.168 | 0.966 | 0.9 | ok |
| SeqOneByOne:Atkinson | 200 | power50 | `~1` | score | 0.196 | 0.98 | 0.8 | ok |
| SeqOneByOne:Atkinson | 50 | power80 | `~1` | score | 0.336 | 0.952 | 0.805 | ok |
| SeqOneByOne:Atkinson | 200 | power80 | `~1` | score | 0.414 | 0.976 | 0.835 | ok |
| SeqOneByOne:Atkinson | 50 | power20 | `~1` | wald | 0.104 | 0.948 | 0.9 | ok |
| SeqOneByOne:Atkinson | 200 | power20 | `~1` | wald | 0.084 | 0.958 | 0.9 | ok |
| SeqOneByOne:Atkinson | 50 | power50 | `~1` | wald | 0.218 | 0.95 | 0.9 | ok |
| SeqOneByOne:Atkinson | 200 | power50 | `~1` | wald | 0.22 | 0.97 | 0.9 | ok |
| SeqOneByOne:Atkinson | 50 | power80 | `~1` | wald | 0.446 | 0.944 | 0.9 | ok |
| SeqOneByOne:Atkinson | 200 | power80 | `~1` | wald | 0.44 | 0.964 | 0.9 | ok |
| SeqOneByOne:Bernoulli | 50 | power20 | `~.` | gradient | 0.21 | 0.91 | 0.9 | ok |
| SeqOneByOne:Bernoulli | 200 | power20 | `~.` | gradient | 0.2 | 0.952 | 0.9 | ok |
| SeqOneByOne:Bernoulli | 50 | power50 | `~.` | gradient | 0.496 | 0.914 | 0.9 | ok |
| SeqOneByOne:Bernoulli | 200 | power50 | `~.` | gradient | 0.458 | 0.968 | 0.9 | ok |
| SeqOneByOne:Bernoulli | 50 | power80 | `~.` | gradient | 0.784 | 0.93 | 0.9 | ok |
| SeqOneByOne:Bernoulli | 200 | power80 | `~.` | gradient | 0.756 | 0.954 | 0.9 | ok |
| SeqOneByOne:Bernoulli | 50 | power20 | `~.` | lik_ratio | 0.112 | 0.935 | 0.9 | ok |
| SeqOneByOne:Bernoulli | 200 | power20 | `~.` | lik_ratio | 0.172 | 0.966 | 0.9 | ok |
| SeqOneByOne:Bernoulli | 50 | power50 | `~.` | lik_ratio | 0.296 | 0.947 | 0.9 | ok |
| SeqOneByOne:Bernoulli | 200 | power50 | `~.` | lik_ratio | 0.414 | 0.97 | 0.9 | ok |
| SeqOneByOne:Bernoulli | 50 | power80 | `~.` | lik_ratio | 0.585 | 0.949 | 0.9 | ok |
| SeqOneByOne:Bernoulli | 200 | power80 | `~.` | lik_ratio | 0.732 | 0.964 | 0.9 | ok |
| SeqOneByOne:Bernoulli | 50 | power20 | `~.` | rand | 0.129 |  | 0.95 | ok |
| SeqOneByOne:Bernoulli | 200 | power20 | `~.` | rand | 0.188 |  | 0.95 | ok |
| SeqOneByOne:Bernoulli | 50 | power50 | `~.` | rand | 0.364 |  | 0.95 | ok |
| SeqOneByOne:Bernoulli | 200 | power50 | `~.` | rand | 0.444 |  | 0.95 | ok |
| SeqOneByOne:Bernoulli | 50 | power80 | `~.` | rand | 0.662 |  | 0.95 | ok |
| SeqOneByOne:Bernoulli | 200 | power80 | `~.` | rand | 0.754 |  | 0.95 | ok |
| SeqOneByOne:Bernoulli | 50 | power20 | `~.` | score | 0.126 | 0.949 | 0.9 | ok |
| SeqOneByOne:Bernoulli | 200 | power20 | `~.` | score | 0.168 | 0.966 | 0.9 | ok |
| SeqOneByOne:Bernoulli | 50 | power50 | `~.` | score | 0.304 | 0.965 | 0.9 | ok |
| SeqOneByOne:Bernoulli | 200 | power50 | `~.` | score | 0.408 | 0.97 | 0.9 | ok |
| SeqOneByOne:Bernoulli | 50 | power80 | `~.` | score | 0.583 | 0.961 | 0.9 | ok |
| SeqOneByOne:Bernoulli | 200 | power80 | `~.` | score | 0.728 | 0.964 | 0.9 | ok |
| SeqOneByOne:Bernoulli | 50 | power20 | `~.` | wald | 0.193 | 0.911 | 0.9 | ok |
| SeqOneByOne:Bernoulli | 200 | power20 | `~.` | wald | 0.184 | 0.962 | 0.9 | ok |
| SeqOneByOne:Bernoulli | 50 | power50 | `~.` | wald | 0.451 | 0.926 | 0.9 | ok |
| SeqOneByOne:Bernoulli | 200 | power50 | `~.` | wald | 0.426 | 0.97 | 0.9 | ok |
| SeqOneByOne:Bernoulli | 50 | power80 | `~.` | wald | 0.732 | 0.943 | 0.9 | ok |
| SeqOneByOne:Bernoulli | 200 | power80 | `~.` | wald | 0.736 | 0.958 | 0.9 | ok |
| SeqOneByOne:Bernoulli | 50 | power20 | `~1` | gradient | 0.26 | 0.832 | 0.81 | ok |
| SeqOneByOne:Bernoulli | 200 | power20 | `~1` | gradient | 0.25 | 0.846 | 0.82 | ok |
| SeqOneByOne:Bernoulli | 50 | power50 | `~1` | gradient | 0.508 | 0.802 | 0.745 | ok |
| SeqOneByOne:Bernoulli | 200 | power50 | `~1` | gradient | 0.452 | 0.844 | 0.795 | ok |
| SeqOneByOne:Bernoulli | 50 | power80 | `~1` | gradient | 0.728 | 0.824 | 0.805 | ok |
| SeqOneByOne:Bernoulli | 200 | power80 | `~1` | gradient | 0.664 | 0.836 | 0.785 | ok |
| SeqOneByOne:Bernoulli | 50 | power20 | `~1` | lik_ratio | 0.09 | 0.938 | 0.815 | ok |
| SeqOneByOne:Bernoulli | 200 | power20 | `~1` | lik_ratio | 0.094 | 0.97 | 0.825 | ok |
| SeqOneByOne:Bernoulli | 50 | power50 | `~1` | lik_ratio | 0.23 | 0.934 | 0.745 | ok |
| SeqOneByOne:Bernoulli | 200 | power50 | `~1` | lik_ratio | 0.204 | 0.956 | 0.83 | ok |
| SeqOneByOne:Bernoulli | 50 | power80 | `~1` | lik_ratio | 0.404 | 0.944 | 0.805 | ok |
| SeqOneByOne:Bernoulli | 200 | power80 | `~1` | lik_ratio | 0.39 | 0.958 | 0.785 | ok |
| SeqOneByOne:Bernoulli | 50 | power20 | `~1` | rand | 0.098 |  | 0.95 | ok |
| SeqOneByOne:Bernoulli | 200 | power20 | `~1` | rand | 0.088 |  | 0.95 | ok |
| SeqOneByOne:Bernoulli | 50 | power50 | `~1` | rand | 0.232 |  | 0.95 | ok |
| SeqOneByOne:Bernoulli | 200 | power50 | `~1` | rand | 0.206 |  | 0.95 | ok |
| SeqOneByOne:Bernoulli | 50 | power80 | `~1` | rand | 0.418 |  | 0.95 | ok |
| SeqOneByOne:Bernoulli | 200 | power80 | `~1` | rand | 0.394 |  | 0.95 | ok |
| SeqOneByOne:Bernoulli | 50 | power20 | `~1` | score | 0.076 | 0.95 | 0.82 | ok |
| SeqOneByOne:Bernoulli | 200 | power20 | `~1` | score | 0.094 | 0.97 | 0.825 | ok |
| SeqOneByOne:Bernoulli | 50 | power50 | `~1` | score | 0.22 | 0.946 | 0.755 | ok |
| SeqOneByOne:Bernoulli | 200 | power50 | `~1` | score | 0.2 | 0.958 | 0.795 | ok |
| SeqOneByOne:Bernoulli | 50 | power80 | `~1` | score | 0.392 | 0.952 | 0.805 | ok |
| SeqOneByOne:Bernoulli | 200 | power80 | `~1` | score | 0.39 | 0.958 | 0.785 | ok |
| SeqOneByOne:Bernoulli | 50 | power20 | `~1` | wald | 0.132 | 0.928 | 0.9 | ok |
| SeqOneByOne:Bernoulli | 200 | power20 | `~1` | wald | 0.1 | 0.968 | 0.9 | ok |
| SeqOneByOne:Bernoulli | 50 | power50 | `~1` | wald | 0.298 | 0.918 | 0.9 | ok |
| SeqOneByOne:Bernoulli | 200 | power50 | `~1` | wald | 0.218 | 0.954 | 0.9 | ok |
| SeqOneByOne:Bernoulli | 50 | power80 | `~1` | wald | 0.484 | 0.936 | 0.9 | ok |
| SeqOneByOne:Bernoulli | 200 | power80 | `~1` | wald | 0.408 | 0.95 | 0.9 | ok |
| SeqOneByOne:Bernoulli@0.2 | 50 | power20 | `~.` | gradient | 0.178 | 0.906 | 0.9 | ok |
| SeqOneByOne:Bernoulli@0.2 | 200 | power20 | `~.` | gradient | 0.132 | 0.958 | 0.9 | ok |
| SeqOneByOne:Bernoulli@0.2 | 50 | power50 | `~.` | gradient | 0.375 | 0.878 | 0.9 | ok |
| SeqOneByOne:Bernoulli@0.2 | 200 | power50 | `~.` | gradient | 0.306 | 0.962 | 0.9 | ok |
| SeqOneByOne:Bernoulli@0.2 | 50 | power80 | `~.` | gradient | 0.606 | 0.881 | 0.9 | ok |
| SeqOneByOne:Bernoulli@0.2 | 200 | power80 | `~.` | gradient | 0.576 | 0.958 | 0.9 | ok |
| SeqOneByOne:Bernoulli@0.2 | 50 | power20 | `~.` | lik_ratio | 0.0461 | 0.908 | 0.9 | ok |
| SeqOneByOne:Bernoulli@0.2 | 200 | power20 | `~.` | lik_ratio | 0.09 | 0.954 | 0.9 | ok |
| SeqOneByOne:Bernoulli@0.2 | 50 | power50 | `~.` | lik_ratio | 0.11 | 0.893 | 0.9 | ok |
| SeqOneByOne:Bernoulli@0.2 | 200 | power50 | `~.` | lik_ratio | 0.224 | 0.964 | 0.9 | ok |
| SeqOneByOne:Bernoulli@0.2 | 50 | power80 | `~.` | lik_ratio | 0.211 | 0.886 | 0.9 | ok |
| SeqOneByOne:Bernoulli@0.2 | 200 | power80 | `~.` | lik_ratio | 0.448 | 0.958 | 0.9 | ok |
| SeqOneByOne:Bernoulli@0.2 | 50 | power20 | `~.` | rand | 0.104 |  | 0.95 | ok |
| SeqOneByOne:Bernoulli@0.2 | 200 | power20 | `~.` | rand | 0.13 |  | 0.95 | ok |
| SeqOneByOne:Bernoulli@0.2 | 50 | power50 | `~.` | rand | 0.261 |  | 0.95 | ok |
| SeqOneByOne:Bernoulli@0.2 | 200 | power50 | `~.` | rand | 0.306 |  | 0.95 | ok |
| SeqOneByOne:Bernoulli@0.2 | 50 | power80 | `~.` | rand | 0.465 |  | 0.95 | ok |
| SeqOneByOne:Bernoulli@0.2 | 200 | power80 | `~.` | rand | 0.586 |  | 0.95 | ok |
| SeqOneByOne:Bernoulli@0.2 | 50 | power20 | `~.` | score | 0.0561 | 0.937 | 0.9 | ok |
| SeqOneByOne:Bernoulli@0.2 | 200 | power20 | `~.` | score | 0.1 | 0.956 | 0.9 | ok |
| SeqOneByOne:Bernoulli@0.2 | 50 | power50 | `~.` | score | 0.138 | 0.912 | 0.9 | ok |
| SeqOneByOne:Bernoulli@0.2 | 200 | power50 | `~.` | score | 0.244 | 0.966 | 0.9 | ok |
| SeqOneByOne:Bernoulli@0.2 | 50 | power80 | `~.` | score | 0.259 | 0.915 | 0.9 | ok |
| SeqOneByOne:Bernoulli@0.2 | 200 | power80 | `~.` | score | 0.486 | 0.96 | 0.9 | ok |
| SeqOneByOne:Bernoulli@0.2 | 50 | power20 | `~.` | wald | 0.214 | 0.908 | 0.9 | ok |
| SeqOneByOne:Bernoulli@0.2 | 200 | power20 | `~.` | wald | 0.148 | 0.952 | 0.9 | ok |
| SeqOneByOne:Bernoulli@0.2 | 50 | power50 | `~.` | wald | 0.381 | 0.876 | 0.9 | ok |
| SeqOneByOne:Bernoulli@0.2 | 200 | power50 | `~.` | wald | 0.316 | 0.956 | 0.9 | ok |
| SeqOneByOne:Bernoulli@0.2 | 50 | power80 | `~.` | wald | 0.612 | 0.897 | 0.9 | ok |
| SeqOneByOne:Bernoulli@0.2 | 200 | power80 | `~.` | wald | 0.594 | 0.95 | 0.9 | ok |
| SeqOneByOne:Bernoulli@0.2 | 50 | power20 | `~1` | gradient | 0.228 | 0.8 | 0.745 | ok |
| SeqOneByOne:Bernoulli@0.2 | 200 | power20 | `~1` | gradient | 0.204 | 0.834 | 0.78 | ok |
| SeqOneByOne:Bernoulli@0.2 | 50 | power50 | `~1` | gradient | 0.347 | 0.778 | 0.72 | ok |
| SeqOneByOne:Bernoulli@0.2 | 200 | power50 | `~1` | gradient | 0.334 | 0.846 | 0.815 | ok |
| SeqOneByOne:Bernoulli@0.2 | 50 | power80 | `~1` | gradient | 0.53 | 0.749 | 0.69 | ok |
| SeqOneByOne:Bernoulli@0.2 | 200 | power80 | `~1` | gradient | 0.5 | 0.84 | 0.805 | ok |
| SeqOneByOne:Bernoulli@0.2 | 50 | power20 | `~1` | lik_ratio | 0.042 | 0.848 | 0.75 | ok |
| SeqOneByOne:Bernoulli@0.2 | 200 | power20 | `~1` | lik_ratio | 0.05 | 0.938 | 0.785 | ok |
| SeqOneByOne:Bernoulli@0.2 | 50 | power50 | `~1` | lik_ratio | 0.0621 | 0.86 | 0.72 | ok |
| SeqOneByOne:Bernoulli@0.2 | 200 | power50 | `~1` | lik_ratio | 0.07 | 0.948 | 0.82 | ok |
| SeqOneByOne:Bernoulli@0.2 | 50 | power80 | `~1` | lik_ratio | 0.0783 | 0.878 | 0.695 | ok |
| SeqOneByOne:Bernoulli@0.2 | 200 | power80 | `~1` | lik_ratio | 0.154 | 0.962 | 0.805 | ok |
| SeqOneByOne:Bernoulli@0.2 | 50 | power20 | `~1` | rand | 0.1 |  | 0.95 | ok |
| SeqOneByOne:Bernoulli@0.2 | 200 | power20 | `~1` | rand | 0.1 |  | 0.95 | ok |
| SeqOneByOne:Bernoulli@0.2 | 50 | power50 | `~1` | rand | 0.184 |  | 0.95 | ok |
| SeqOneByOne:Bernoulli@0.2 | 200 | power50 | `~1` | rand | 0.17 |  | 0.95 | ok |
| SeqOneByOne:Bernoulli@0.2 | 50 | power80 | `~1` | rand | 0.33 |  | 0.95 | ok |
| SeqOneByOne:Bernoulli@0.2 | 200 | power80 | `~1` | rand | 0.298 |  | 0.95 | ok |
| SeqOneByOne:Bernoulli@0.2 | 50 | power20 | `~1` | score | 0.048 | 0.898 | 0.765 | ok |
| SeqOneByOne:Bernoulli@0.2 | 200 | power20 | `~1` | score | 0.062 | 0.936 | 0.82 | ok |
| SeqOneByOne:Bernoulli@0.2 | 50 | power50 | `~1` | score | 0.0601 | 0.904 | 0.725 | ok |
| SeqOneByOne:Bernoulli@0.2 | 200 | power50 | `~1` | score | 0.086 | 0.95 | 0.82 | ok |
| SeqOneByOne:Bernoulli@0.2 | 50 | power80 | `~1` | score | 0.104 | 0.908 | 0.71 | ok |
| SeqOneByOne:Bernoulli@0.2 | 200 | power80 | `~1` | score | 0.176 | 0.966 | 0.805 | ok |
| SeqOneByOne:Bernoulli@0.2 | 50 | power20 | `~1` | wald | 0.174 | 0.848 | 0.785 | ok |
| SeqOneByOne:Bernoulli@0.2 | 200 | power20 | `~1` | wald | 0.088 | 0.932 | 0.9 | ok |
| SeqOneByOne:Bernoulli@0.2 | 50 | power50 | `~1` | wald | 0.246 | 0.872 | 0.9 | ok |
| SeqOneByOne:Bernoulli@0.2 | 200 | power50 | `~1` | wald | 0.176 | 0.948 | 0.9 | ok |
| SeqOneByOne:Bernoulli@0.2 | 50 | power80 | `~1` | wald | 0.402 | 0.884 | 0.9 | ok |
| SeqOneByOne:Bernoulli@0.2 | 200 | power80 | `~1` | wald | 0.298 | 0.956 | 0.9 | ok |
| SeqOneByOne:Efron | 50 | power20 | `~.` | gradient | 0.218 | 0.898 | 0.9 | ok |
| SeqOneByOne:Efron | 200 | power20 | `~.` | gradient | 0.168 | 0.95 | 0.9 | ok |
| SeqOneByOne:Efron | 50 | power50 | `~.` | gradient | 0.48 | 0.91 | 0.9 | ok |
| SeqOneByOne:Efron | 200 | power50 | `~.` | gradient | 0.496 | 0.96 | 0.9 | ok |
| SeqOneByOne:Efron | 50 | power80 | `~.` | gradient | 0.772 | 0.934 | 0.9 | ok |
| SeqOneByOne:Efron | 200 | power80 | `~.` | gradient | 0.798 | 0.96 | 0.9 | ok |
| SeqOneByOne:Efron | 50 | power20 | `~.` | lik_ratio | 0.112 | 0.941 | 0.9 | ok |
| SeqOneByOne:Efron | 200 | power20 | `~.` | lik_ratio | 0.16 | 0.956 | 0.9 | ok |
| SeqOneByOne:Efron | 50 | power50 | `~.` | lik_ratio | 0.276 | 0.952 | 0.9 | ok |
| SeqOneByOne:Efron | 200 | power50 | `~.` | lik_ratio | 0.458 | 0.968 | 0.9 | ok |
| SeqOneByOne:Efron | 50 | power80 | `~.` | lik_ratio | 0.571 | 0.955 | 0.9 | ok |
| SeqOneByOne:Efron | 200 | power80 | `~.` | lik_ratio | 0.766 | 0.972 | 0.9 | ok |
| SeqOneByOne:Efron | 50 | power20 | `~.` | rand | 0.15 |  | 0.95 | ok |
| SeqOneByOne:Efron | 200 | power20 | `~.` | rand | 0.17 |  | 0.95 | ok |
| SeqOneByOne:Efron | 50 | power50 | `~.` | rand | 0.374 |  | 0.95 | ok |
| SeqOneByOne:Efron | 200 | power50 | `~.` | rand | 0.496 |  | 0.95 | ok |
| SeqOneByOne:Efron | 50 | power80 | `~.` | rand | 0.659 |  | 0.95 | ok |
| SeqOneByOne:Efron | 200 | power80 | `~.` | rand | 0.78 |  | 0.95 | ok |
| SeqOneByOne:Efron | 50 | power20 | `~.` | score | 0.12 | 0.937 | 0.9 | ok |
| SeqOneByOne:Efron | 200 | power20 | `~.` | score | 0.16 | 0.958 | 0.9 | ok |
| SeqOneByOne:Efron | 50 | power50 | `~.` | score | 0.276 | 0.96 | 0.9 | ok |
| SeqOneByOne:Efron | 200 | power50 | `~.` | score | 0.458 | 0.968 | 0.9 | ok |
| SeqOneByOne:Efron | 50 | power80 | `~.` | score | 0.573 | 0.967 | 0.9 | ok |
| SeqOneByOne:Efron | 200 | power80 | `~.` | score | 0.764 | 0.972 | 0.9 | ok |
| SeqOneByOne:Efron | 50 | power20 | `~.` | wald | 0.2 | 0.907 | 0.9 | ok |
| SeqOneByOne:Efron | 200 | power20 | `~.` | wald | 0.16 | 0.954 | 0.9 | ok |
| SeqOneByOne:Efron | 50 | power50 | `~.` | wald | 0.435 | 0.925 | 0.9 | ok |
| SeqOneByOne:Efron | 200 | power50 | `~.` | wald | 0.488 | 0.96 | 0.9 | ok |
| SeqOneByOne:Efron | 50 | power80 | `~.` | wald | 0.722 | 0.943 | 0.9 | ok |
| SeqOneByOne:Efron | 200 | power80 | `~.` | wald | 0.784 | 0.968 | 0.9 | ok |
| SeqOneByOne:Efron | 50 | power20 | `~1` | gradient | 0.276 | 0.842 | 0.825 | ok |
| SeqOneByOne:Efron | 200 | power20 | `~1` | gradient | 0.256 | 0.828 | 0.775 | ok |
| SeqOneByOne:Efron | 50 | power50 | `~1` | gradient | 0.452 | 0.81 | 0.755 | ok |
| SeqOneByOne:Efron | 200 | power50 | `~1` | gradient | 0.432 | 0.838 | 0.785 | ok |
| SeqOneByOne:Efron | 50 | power80 | `~1` | gradient | 0.694 | 0.794 | 0.735 | ok |
| SeqOneByOne:Efron | 200 | power80 | `~1` | gradient | 0.674 | 0.842 | 0.82 | ok |
| SeqOneByOne:Efron | 50 | power20 | `~1` | lik_ratio | 0.088 | 0.942 | 0.825 | ok |
| SeqOneByOne:Efron | 200 | power20 | `~1` | lik_ratio | 0.098 | 0.95 | 0.775 | ok |
| SeqOneByOne:Efron | 50 | power50 | `~1` | lik_ratio | 0.224 | 0.938 | 0.755 | ok |
| SeqOneByOne:Efron | 200 | power50 | `~1` | lik_ratio | 0.204 | 0.964 | 0.79 | ok |
| SeqOneByOne:Efron | 50 | power80 | `~1` | lik_ratio | 0.412 | 0.928 | 0.735 | ok |
| SeqOneByOne:Efron | 200 | power80 | `~1` | lik_ratio | 0.416 | 0.95 | 0.82 | ok |
| SeqOneByOne:Efron | 50 | power20 | `~1` | rand | 0.098 |  | 0.95 | ok |
| SeqOneByOne:Efron | 200 | power20 | `~1` | rand | 0.096 |  | 0.95 | ok |
| SeqOneByOne:Efron | 50 | power50 | `~1` | rand | 0.228 |  | 0.95 | ok |
| SeqOneByOne:Efron | 200 | power50 | `~1` | rand | 0.208 |  | 0.95 | ok |
| SeqOneByOne:Efron | 50 | power80 | `~1` | rand | 0.428 |  | 0.95 | ok |
| SeqOneByOne:Efron | 200 | power80 | `~1` | rand | 0.418 |  | 0.95 | ok |
| SeqOneByOne:Efron | 50 | power20 | `~1` | score | 0.082 | 0.948 | 0.825 | ok |
| SeqOneByOne:Efron | 200 | power20 | `~1` | score | 0.096 | 0.952 | 0.775 | ok |
| SeqOneByOne:Efron | 50 | power50 | `~1` | score | 0.214 | 0.948 | 0.76 | ok |
| SeqOneByOne:Efron | 200 | power50 | `~1` | score | 0.202 | 0.962 | 0.825 | ok |
| SeqOneByOne:Efron | 50 | power80 | `~1` | score | 0.396 | 0.938 | 0.74 | ok |
| SeqOneByOne:Efron | 200 | power80 | `~1` | score | 0.414 | 0.952 | 0.82 | ok |
| SeqOneByOne:Efron | 50 | power20 | `~1` | wald | 0.124 | 0.946 | 0.9 | ok |
| SeqOneByOne:Efron | 200 | power20 | `~1` | wald | 0.104 | 0.942 | 0.9 | ok |
| SeqOneByOne:Efron | 50 | power50 | `~1` | wald | 0.264 | 0.942 | 0.9 | ok |
| SeqOneByOne:Efron | 200 | power50 | `~1` | wald | 0.206 | 0.954 | 0.9 | ok |
| SeqOneByOne:Efron | 50 | power80 | `~1` | wald | 0.482 | 0.918 | 0.9 | ok |
| SeqOneByOne:Efron | 200 | power80 | `~1` | wald | 0.434 | 0.946 | 0.9 | ok |
| SeqOneByOne:iBCRD | 50 | power20 | `~.` | gradient | 0.226 | 0.9 | 0.9 | ok |
| SeqOneByOne:iBCRD | 200 | power20 | `~.` | gradient | 0.184 | 0.954 | 0.9 | ok |
| SeqOneByOne:iBCRD | 50 | power50 | `~.` | gradient | 0.512 | 0.914 | 0.9 | ok |
| SeqOneByOne:iBCRD | 200 | power50 | `~.` | gradient | 0.49 | 0.958 | 0.9 | ok |
| SeqOneByOne:iBCRD | 50 | power80 | `~.` | gradient | 0.772 | 0.928 | 0.9 | ok |
| SeqOneByOne:iBCRD | 200 | power80 | `~.` | gradient | 0.774 | 0.952 | 0.9 | ok |
| SeqOneByOne:iBCRD | 50 | power20 | `~.` | lik_ratio | 0.12 | 0.937 | 0.9 | ok |
| SeqOneByOne:iBCRD | 200 | power20 | `~.` | lik_ratio | 0.172 | 0.962 | 0.9 | ok |
| SeqOneByOne:iBCRD | 50 | power50 | `~.` | lik_ratio | 0.322 | 0.943 | 0.9 | ok |
| SeqOneByOne:iBCRD | 200 | power50 | `~.` | lik_ratio | 0.442 | 0.964 | 0.9 | ok |
| SeqOneByOne:iBCRD | 50 | power80 | `~.` | lik_ratio | 0.6 | 0.945 | 0.9 | ok |
| SeqOneByOne:iBCRD | 200 | power80 | `~.` | lik_ratio | 0.744 | 0.952 | 0.9 | ok |
| SeqOneByOne:iBCRD | 50 | power20 | `~.` | rand | 0.145 |  | 0.95 | ok |
| SeqOneByOne:iBCRD | 200 | power20 | `~.` | rand | 0.194 |  | 0.95 | ok |
| SeqOneByOne:iBCRD | 50 | power50 | `~.` | rand | 0.413 |  | 0.95 | ok |
| SeqOneByOne:iBCRD | 200 | power50 | `~.` | rand | 0.436 |  | 0.95 | ok |
| SeqOneByOne:iBCRD | 50 | power80 | `~.` | rand | 0.657 |  | 0.95 | ok |
| SeqOneByOne:iBCRD | 200 | power80 | `~.` | rand | 0.774 |  | 0.95 | ok |
| SeqOneByOne:iBCRD | 50 | power20 | `~.` | score | 0.118 | 0.943 | 0.9 | ok |
| SeqOneByOne:iBCRD | 200 | power20 | `~.` | score | 0.172 | 0.96 | 0.9 | ok |
| SeqOneByOne:iBCRD | 50 | power50 | `~.` | score | 0.32 | 0.959 | 0.9 | ok |
| SeqOneByOne:iBCRD | 200 | power50 | `~.` | score | 0.444 | 0.964 | 0.9 | ok |
| SeqOneByOne:iBCRD | 50 | power80 | `~.` | score | 0.596 | 0.957 | 0.9 | ok |
| SeqOneByOne:iBCRD | 200 | power80 | `~.` | score | 0.742 | 0.954 | 0.9 | ok |
| SeqOneByOne:iBCRD | 50 | power20 | `~.` | wald | 0.21 | 0.909 | 0.9 | ok |
| SeqOneByOne:iBCRD | 200 | power20 | `~.` | wald | 0.186 | 0.96 | 0.9 | ok |
| SeqOneByOne:iBCRD | 50 | power50 | `~.` | wald | 0.472 | 0.918 | 0.9 | ok |
| SeqOneByOne:iBCRD | 200 | power50 | `~.` | wald | 0.47 | 0.964 | 0.9 | ok |
| SeqOneByOne:iBCRD | 50 | power80 | `~.` | wald | 0.722 | 0.949 | 0.9 | ok |
| SeqOneByOne:iBCRD | 200 | power80 | `~.` | wald | 0.76 | 0.95 | 0.9 | ok |
| SeqOneByOne:iBCRD | 50 | power20 | `~1` | gradient | 0.26 | 0.82 | 0.765 | ok |
| SeqOneByOne:iBCRD | 200 | power20 | `~1` | gradient | 0.26 | 0.844 | 0.815 | ok |
| SeqOneByOne:iBCRD | 50 | power50 | `~1` | gradient | 0.486 | 0.848 | 0.825 | ok |
| SeqOneByOne:iBCRD | 200 | power50 | `~1` | gradient | 0.45 | 0.852 | 0.81 | ok |
| SeqOneByOne:iBCRD | 50 | power80 | `~1` | gradient | 0.72 | 0.828 | 0.775 | ok |
| SeqOneByOne:iBCRD | 200 | power80 | `~1` | gradient | 0.668 | 0.85 | 0.82 | ok |
| SeqOneByOne:iBCRD | 50 | power20 | `~1` | lik_ratio | 0.104 | 0.944 | 0.77 | ok |
| SeqOneByOne:iBCRD | 200 | power20 | `~1` | lik_ratio | 0.094 | 0.958 | 0.815 | ok |
| SeqOneByOne:iBCRD | 50 | power50 | `~1` | lik_ratio | 0.204 | 0.958 | 0.83 | ok |
| SeqOneByOne:iBCRD | 200 | power50 | `~1` | lik_ratio | 0.222 | 0.952 | 0.815 | ok |
| SeqOneByOne:iBCRD | 50 | power80 | `~1` | lik_ratio | 0.412 | 0.954 | 0.815 | ok |
| SeqOneByOne:iBCRD | 200 | power80 | `~1` | lik_ratio | 0.398 | 0.942 | 0.82 | ok |
| SeqOneByOne:iBCRD | 50 | power20 | `~1` | rand | 0.108 |  | 0.95 | ok |
| SeqOneByOne:iBCRD | 200 | power20 | `~1` | rand | 0.096 |  | 0.95 | ok |
| SeqOneByOne:iBCRD | 50 | power50 | `~1` | rand | 0.222 |  | 0.95 | ok |
| SeqOneByOne:iBCRD | 200 | power50 | `~1` | rand | 0.192 |  | 0.95 | ok |
| SeqOneByOne:iBCRD | 50 | power80 | `~1` | rand | 0.418 |  | 0.95 | ok |
| SeqOneByOne:iBCRD | 200 | power80 | `~1` | rand | 0.412 |  | 0.95 | ok |
| SeqOneByOne:iBCRD | 50 | power20 | `~1` | score | 0.098 | 0.96 | 0.775 | ok |
| SeqOneByOne:iBCRD | 200 | power20 | `~1` | score | 0.092 | 0.962 | 0.815 | ok |
| SeqOneByOne:iBCRD | 50 | power50 | `~1` | score | 0.194 | 0.97 | 0.83 | ok |
| SeqOneByOne:iBCRD | 200 | power50 | `~1` | score | 0.218 | 0.954 | 0.815 | ok |
| SeqOneByOne:iBCRD | 50 | power80 | `~1` | score | 0.394 | 0.958 | 0.815 | ok |
| SeqOneByOne:iBCRD | 200 | power80 | `~1` | score | 0.398 | 0.942 | 0.815 | ok |
| SeqOneByOne:iBCRD | 50 | power20 | `~1` | wald | 0.144 | 0.934 | 0.9 | ok |
| SeqOneByOne:iBCRD | 200 | power20 | `~1` | wald | 0.104 | 0.956 | 0.9 | ok |
| SeqOneByOne:iBCRD | 50 | power50 | `~1` | wald | 0.268 | 0.958 | 0.9 | ok |
| SeqOneByOne:iBCRD | 200 | power50 | `~1` | wald | 0.242 | 0.946 | 0.9 | ok |
| SeqOneByOne:iBCRD | 50 | power80 | `~1` | wald | 0.484 | 0.944 | 0.9 | ok |
| SeqOneByOne:iBCRD | 200 | power80 | `~1` | wald | 0.406 | 0.938 | 0.9 | ok |
| SeqOneByOne:iBCRD@0.2 | 50 | power20 | `~.` | gradient | 0.192 | 0.894 | 0.9 | ok |
| SeqOneByOne:iBCRD@0.2 | 200 | power20 | `~.` | gradient | 0.124 | 0.968 | 0.9 | ok |
| SeqOneByOne:iBCRD@0.2 | 50 | power50 | `~.` | gradient | 0.382 | 0.924 | 0.9 | ok |
| SeqOneByOne:iBCRD@0.2 | 200 | power50 | `~.` | gradient | 0.312 | 0.968 | 0.9 | ok |
| SeqOneByOne:iBCRD@0.2 | 50 | power80 | `~.` | gradient | 0.614 | 0.916 | 0.9 | ok |
| SeqOneByOne:iBCRD@0.2 | 200 | power80 | `~.` | gradient | 0.606 | 0.958 | 0.9 | ok |
| SeqOneByOne:iBCRD@0.2 | 50 | power20 | `~.` | lik_ratio | 0.0521 | 0.881 | 0.9 | ok |
| SeqOneByOne:iBCRD@0.2 | 200 | power20 | `~.` | lik_ratio | 0.084 | 0.964 | 0.9 | ok |
| SeqOneByOne:iBCRD@0.2 | 50 | power50 | `~.` | lik_ratio | 0.108 | 0.912 | 0.9 | ok |
| SeqOneByOne:iBCRD@0.2 | 200 | power50 | `~.` | lik_ratio | 0.23 | 0.972 | 0.9 | ok |
| SeqOneByOne:iBCRD@0.2 | 50 | power80 | `~.` | lik_ratio | 0.222 | 0.906 | 0.9 | ok |
| SeqOneByOne:iBCRD@0.2 | 200 | power80 | `~.` | lik_ratio | 0.476 | 0.972 | 0.9 | ok |
| SeqOneByOne:iBCRD@0.2 | 50 | power20 | `~.` | rand | 0.115 |  | 0.95 | ok |
| SeqOneByOne:iBCRD@0.2 | 200 | power20 | `~.` | rand | 0.128 |  | 0.95 | ok |
| SeqOneByOne:iBCRD@0.2 | 50 | power50 | `~.` | rand | 0.287 |  | 0.95 | ok |
| SeqOneByOne:iBCRD@0.2 | 200 | power50 | `~.` | rand | 0.31 |  | 0.95 | ok |
| SeqOneByOne:iBCRD@0.2 | 50 | power80 | `~.` | rand | 0.513 |  | 0.95 | ok |
| SeqOneByOne:iBCRD@0.2 | 200 | power80 | `~.` | rand | 0.604 |  | 0.95 | ok |
| SeqOneByOne:iBCRD@0.2 | 50 | power20 | `~.` | score | 0.0601 | 0.932 | 0.9 | ok |
| SeqOneByOne:iBCRD@0.2 | 200 | power20 | `~.` | score | 0.09 | 0.966 | 0.9 | ok |
| SeqOneByOne:iBCRD@0.2 | 50 | power50 | `~.` | score | 0.148 | 0.943 | 0.9 | ok |
| SeqOneByOne:iBCRD@0.2 | 200 | power50 | `~.` | score | 0.246 | 0.978 | 0.9 | ok |
| SeqOneByOne:iBCRD@0.2 | 50 | power80 | `~.` | score | 0.29 | 0.947 | 0.9 | ok |
| SeqOneByOne:iBCRD@0.2 | 200 | power80 | `~.` | score | 0.502 | 0.972 | 0.9 | ok |
| SeqOneByOne:iBCRD@0.2 | 50 | power20 | `~.` | wald | 0.199 | 0.902 | 0.9 | ok |
| SeqOneByOne:iBCRD@0.2 | 200 | power20 | `~.` | wald | 0.148 | 0.954 | 0.9 | ok |
| SeqOneByOne:iBCRD@0.2 | 50 | power50 | `~.` | wald | 0.389 | 0.902 | 0.9 | ok |
| SeqOneByOne:iBCRD@0.2 | 200 | power50 | `~.` | wald | 0.336 | 0.968 | 0.9 | ok |
| SeqOneByOne:iBCRD@0.2 | 50 | power80 | `~.` | wald | 0.608 | 0.922 | 0.9 | ok |
| SeqOneByOne:iBCRD@0.2 | 200 | power80 | `~.` | wald | 0.612 | 0.952 | 0.9 | ok |
| SeqOneByOne:iBCRD@0.2 | 50 | power20 | `~1` | gradient | 0.254 | 0.796 | 0.74 | ok |
| SeqOneByOne:iBCRD@0.2 | 200 | power20 | `~1` | gradient | 0.214 | 0.85 | 0.815 | ok |
| SeqOneByOne:iBCRD@0.2 | 50 | power50 | `~1` | gradient | 0.358 | 0.796 | 0.74 | ok |
| SeqOneByOne:iBCRD@0.2 | 200 | power50 | `~1` | gradient | 0.354 | 0.83 | 0.775 | ok |
| SeqOneByOne:iBCRD@0.2 | 50 | power80 | `~1` | gradient | 0.556 | 0.784 | 0.725 | ok |
| SeqOneByOne:iBCRD@0.2 | 200 | power80 | `~1` | gradient | 0.528 | 0.842 | 0.81 | ok |
| SeqOneByOne:iBCRD@0.2 | 50 | power20 | `~1` | lik_ratio | 0.04 | 0.872 | 0.75 | ok |
| SeqOneByOne:iBCRD@0.2 | 200 | power20 | `~1` | lik_ratio | 0.044 | 0.942 | 0.815 | ok |
| SeqOneByOne:iBCRD@0.2 | 50 | power50 | `~1` | lik_ratio | 0.036 | 0.906 | 0.745 | ok |
| SeqOneByOne:iBCRD@0.2 | 200 | power50 | `~1` | lik_ratio | 0.074 | 0.946 | 0.785 | ok |
| SeqOneByOne:iBCRD@0.2 | 50 | power80 | `~1` | lik_ratio | 0.064 | 0.908 | 0.735 | ok |
| SeqOneByOne:iBCRD@0.2 | 200 | power80 | `~1` | lik_ratio | 0.126 | 0.964 | 0.81 | ok |
| SeqOneByOne:iBCRD@0.2 | 50 | power20 | `~1` | rand | 0.096 |  | 0.95 | ok |
| SeqOneByOne:iBCRD@0.2 | 200 | power20 | `~1` | rand | 0.082 |  | 0.95 | ok |
| SeqOneByOne:iBCRD@0.2 | 50 | power50 | `~1` | rand | 0.214 |  | 0.95 | ok |
| SeqOneByOne:iBCRD@0.2 | 200 | power50 | `~1` | rand | 0.182 |  | 0.95 | ok |
| SeqOneByOne:iBCRD@0.2 | 50 | power80 | `~1` | rand | 0.354 |  | 0.95 | ok |
| SeqOneByOne:iBCRD@0.2 | 200 | power80 | `~1` | rand | 0.296 |  | 0.95 | ok |
| SeqOneByOne:iBCRD@0.2 | 50 | power20 | `~1` | score | 0.034 | 0.922 | 0.755 | ok |
| SeqOneByOne:iBCRD@0.2 | 200 | power20 | `~1` | score | 0.052 | 0.946 | 0.815 | ok |
| SeqOneByOne:iBCRD@0.2 | 50 | power50 | `~1` | score | 0.054 | 0.942 | 0.755 | ok |
| SeqOneByOne:iBCRD@0.2 | 200 | power50 | `~1` | score | 0.09 | 0.95 | 0.79 | ok |
| SeqOneByOne:iBCRD@0.2 | 50 | power80 | `~1` | score | 0.11 | 0.934 | 0.735 | ok |
| SeqOneByOne:iBCRD@0.2 | 200 | power80 | `~1` | score | 0.178 | 0.968 | 0.81 | ok |
| SeqOneByOne:iBCRD@0.2 | 50 | power20 | `~1` | wald | 0.156 | 0.868 | 0.9 | ok |
| SeqOneByOne:iBCRD@0.2 | 200 | power20 | `~1` | wald | 0.092 | 0.938 | 0.9 | ok |
| SeqOneByOne:iBCRD@0.2 | 50 | power50 | `~1` | wald | 0.246 | 0.916 | 0.9 | ok |
| SeqOneByOne:iBCRD@0.2 | 200 | power50 | `~1` | wald | 0.184 | 0.94 | 0.9 | ok |
| SeqOneByOne:iBCRD@0.2 | 50 | power80 | `~1` | wald | 0.406 | 0.908 | 0.9 | ok |
| SeqOneByOne:iBCRD@0.2 | 200 | power80 | `~1` | wald | 0.32 | 0.954 | 0.9 | ok |
| SeqOneByOne:KK14 | 50 | power20 | `~.` | gradient | 0.242 | 0.91 | 0.9 | ok |
| SeqOneByOne:KK14 | 200 | power20 | `~.` | gradient | 0.2 | 0.962 | 0.9 | ok |
| SeqOneByOne:KK14 | 50 | power50 | `~.` | gradient | 0.466 | 0.944 | 0.9 | ok |
| SeqOneByOne:KK14 | 200 | power50 | `~.` | gradient | 0.43 | 0.96 | 0.9 | ok |
| SeqOneByOne:KK14 | 50 | power80 | `~.` | gradient | 0.818 | 0.924 | 0.9 | ok |
| SeqOneByOne:KK14 | 200 | power80 | `~.` | gradient | 0.812 | 0.966 | 0.9 | ok |
| SeqOneByOne:KK14 | 50 | power20 | `~.` | lik_ratio | 0.118 | 0.933 | 0.9 | ok |
| SeqOneByOne:KK14 | 200 | power20 | `~.` | lik_ratio | 0.168 | 0.96 | 0.9 | ok |
| SeqOneByOne:KK14 | 50 | power50 | `~.` | lik_ratio | 0.282 | 0.974 | 0.9 | ok |
| SeqOneByOne:KK14 | 200 | power50 | `~.` | lik_ratio | 0.406 | 0.966 | 0.9 | ok |
| SeqOneByOne:KK14 | 50 | power80 | `~.` | lik_ratio | 0.604 | 0.959 | 0.9 | ok |
| SeqOneByOne:KK14 | 200 | power80 | `~.` | lik_ratio | 0.788 | 0.962 | 0.9 | ok |
| SeqOneByOne:KK14 | 50 | power20 | `~.` | rand | 0.13 |  | 0.95 | ok |
| SeqOneByOne:KK14 | 200 | power20 | `~.` | rand | 0.17 |  | 0.95 | ok |
| SeqOneByOne:KK14 | 50 | power50 | `~.` | rand | 0.363 |  | 0.95 | ok |
| SeqOneByOne:KK14 | 200 | power50 | `~.` | rand | 0.414 |  | 0.95 | ok |
| SeqOneByOne:KK14 | 50 | power80 | `~.` | rand | 0.684 |  | 0.95 | ok |
| SeqOneByOne:KK14 | 200 | power80 | `~.` | rand | 0.792 |  | 0.95 | ok |
| SeqOneByOne:KK14 | 50 | power20 | `~.` | score | 0.138 | 0.945 | 0.9 | ok |
| SeqOneByOne:KK14 | 200 | power20 | `~.` | score | 0.168 | 0.96 | 0.9 | ok |
| SeqOneByOne:KK14 | 50 | power50 | `~.` | score | 0.284 | 0.982 | 0.9 | ok |
| SeqOneByOne:KK14 | 200 | power50 | `~.` | score | 0.404 | 0.968 | 0.9 | ok |
| SeqOneByOne:KK14 | 50 | power80 | `~.` | score | 0.616 | 0.962 | 0.9 | ok |
| SeqOneByOne:KK14 | 200 | power80 | `~.` | score | 0.788 | 0.964 | 0.9 | ok |
| SeqOneByOne:KK14 | 50 | power20 | `~.` | wald | 0.206 | 0.933 | 0.9 | ok |
| SeqOneByOne:KK14 | 200 | power20 | `~.` | wald | 0.18 | 0.954 | 0.9 | ok |
| SeqOneByOne:KK14 | 50 | power50 | `~.` | wald | 0.348 | 0.953 | 0.9 | ok |
| SeqOneByOne:KK14 | 200 | power50 | `~.` | wald | 0.404 | 0.966 | 0.9 | ok |
| SeqOneByOne:KK14 | 50 | power80 | `~.` | wald | 0.703 | 0.945 | 0.9 | ok |
| SeqOneByOne:KK14 | 200 | power80 | `~.` | wald | 0.786 | 0.962 | 0.9 | ok |
| SeqOneByOne:KK14 | 50 | power20 | `~1` | gradient | 0.262 | 0.854 | 0.795 | ok |
| SeqOneByOne:KK14 | 200 | power20 | `~1` | gradient | 0.232 | 0.886 | 0.8 | ok |
| SeqOneByOne:KK14 | 50 | power50 | `~1` | gradient | 0.46 | 0.85 | 0.825 | ok |
| SeqOneByOne:KK14 | 200 | power50 | `~1` | gradient | 0.408 | 0.852 | 0.805 | ok |
| SeqOneByOne:KK14 | 50 | power80 | `~1` | gradient | 0.722 | 0.86 | 0.9 | ok |
| SeqOneByOne:KK14 | 200 | power80 | `~1` | gradient | 0.682 | 0.884 | 0.825 | ok |
| SeqOneByOne:KK14 | 50 | power20 | `~1` | lik_ratio | 0.086 | 0.954 | 0.8 | ok |
| SeqOneByOne:KK14 | 200 | power20 | `~1` | lik_ratio | 0.092 | 0.974 | 0.8 | ok |
| SeqOneByOne:KK14 | 50 | power50 | `~1` | lik_ratio | 0.188 | 0.942 | 0.83 | ok |
| SeqOneByOne:KK14 | 200 | power50 | `~1` | lik_ratio | 0.198 | 0.974 | 0.805 | ok |
| SeqOneByOne:KK14 | 50 | power80 | `~1` | lik_ratio | 0.378 | 0.964 | 0.9 | ok |
| SeqOneByOne:KK14 | 200 | power80 | `~1` | lik_ratio | 0.386 | 0.984 | 0.83 | ok |
| SeqOneByOne:KK14 | 50 | power20 | `~1` | rand | 0.096 |  | 0.95 | ok |
| SeqOneByOne:KK14 | 200 | power20 | `~1` | rand | 0.136 |  | 0.95 | ok |
| SeqOneByOne:KK14 | 50 | power50 | `~1` | rand | 0.244 |  | 0.95 | ok |
| SeqOneByOne:KK14 | 200 | power50 | `~1` | rand | 0.258 |  | 0.95 | ok |
| SeqOneByOne:KK14 | 50 | power80 | `~1` | rand | 0.454 |  | 0.95 | ok |
| SeqOneByOne:KK14 | 200 | power80 | `~1` | rand | 0.484 |  | 0.95 | ok |
| SeqOneByOne:KK14 | 50 | power20 | `~1` | score | 0.078 | 0.97 | 0.795 | ok |
| SeqOneByOne:KK14 | 200 | power20 | `~1` | score | 0.09 | 0.974 | 0.8 | ok |
| SeqOneByOne:KK14 | 50 | power50 | `~1` | score | 0.176 | 0.96 | 0.83 | ok |
| SeqOneByOne:KK14 | 200 | power50 | `~1` | score | 0.194 | 0.974 | 0.81 | ok |
| SeqOneByOne:KK14 | 50 | power80 | `~1` | score | 0.358 | 0.964 | 0.9 | ok |
| SeqOneByOne:KK14 | 200 | power80 | `~1` | score | 0.382 | 0.982 | 0.83 | ok |
| SeqOneByOne:KK14 | 50 | power20 | `~1` | wald | 0.12 | 0.94 | 0.9 | ok |
| SeqOneByOne:KK14 | 200 | power20 | `~1` | wald | 0.136 | 0.952 | 0.9 | ok |
| SeqOneByOne:KK14 | 50 | power50 | `~1` | wald | 0.3 | 0.932 | 0.9 | ok |
| SeqOneByOne:KK14 | 200 | power50 | `~1` | wald | 0.274 | 0.948 | 0.9 | ok |
| SeqOneByOne:KK14 | 50 | power80 | `~1` | wald | 0.498 | 0.954 | 0.9 | ok |
| SeqOneByOne:KK14 | 200 | power80 | `~1` | wald | 0.476 | 0.954 | 0.9 | ok |
| SeqOneByOne:KK21 | 50 | power20 | `~.` | gradient | 0.212 | 0.902 | 0.9 | ok |
| SeqOneByOne:KK21 | 200 | power20 | `~.` | gradient | 0.174 | 0.948 | 0.9 | ok |
| SeqOneByOne:KK21 | 50 | power50 | `~.` | gradient | 0.516 | 0.93 | 0.9 | ok |
| SeqOneByOne:KK21 | 200 | power50 | `~.` | gradient | 0.466 | 0.962 | 0.9 | ok |
| SeqOneByOne:KK21 | 50 | power80 | `~.` | gradient | 0.804 | 0.922 | 0.9 | ok |
| SeqOneByOne:KK21 | 200 | power80 | `~.` | gradient | 0.808 | 0.97 | 0.9 | ok |
| SeqOneByOne:KK21 | 50 | power20 | `~.` | lik_ratio | 0.096 | 0.927 | 0.9 | ok |
| SeqOneByOne:KK21 | 200 | power20 | `~.` | lik_ratio | 0.16 | 0.954 | 0.9 | ok |
| SeqOneByOne:KK21 | 50 | power50 | `~.` | lik_ratio | 0.304 | 0.949 | 0.9 | ok |
| SeqOneByOne:KK21 | 200 | power50 | `~.` | lik_ratio | 0.434 | 0.972 | 0.9 | ok |
| SeqOneByOne:KK21 | 50 | power80 | `~.` | lik_ratio | 0.624 | 0.943 | 0.9 | ok |
| SeqOneByOne:KK21 | 200 | power80 | `~.` | lik_ratio | 0.786 | 0.97 | 0.9 | ok |
| SeqOneByOne:KK21 | 50 | power20 | `~.` | rand | 0.13 |  | 0.95 | ok |
| SeqOneByOne:KK21 | 200 | power20 | `~.` | rand | 0.178 |  | 0.95 | ok |
| SeqOneByOne:KK21 | 50 | power50 | `~.` | rand | 0.371 |  | 0.95 | ok |
| SeqOneByOne:KK21 | 200 | power50 | `~.` | rand | 0.428 |  | 0.95 | ok |
| SeqOneByOne:KK21 | 50 | power80 | `~.` | rand | 0.686 |  | 0.95 | ok |
| SeqOneByOne:KK21 | 200 | power80 | `~.` | rand | 0.784 |  | 0.95 | ok |
| SeqOneByOne:KK21 | 50 | power20 | `~.` | score | 0.108 | 0.951 | 0.9 | ok |
| SeqOneByOne:KK21 | 200 | power20 | `~.` | score | 0.158 | 0.954 | 0.9 | ok |
| SeqOneByOne:KK21 | 50 | power50 | `~.` | score | 0.31 | 0.961 | 0.9 | ok |
| SeqOneByOne:KK21 | 200 | power50 | `~.` | score | 0.43 | 0.972 | 0.9 | ok |
| SeqOneByOne:KK21 | 50 | power80 | `~.` | score | 0.61 | 0.966 | 0.9 | ok |
| SeqOneByOne:KK21 | 200 | power80 | `~.` | score | 0.786 | 0.972 | 0.9 | ok |
| SeqOneByOne:KK21 | 50 | power20 | `~.` | wald | 0.162 | 0.921 | 0.9 | ok |
| SeqOneByOne:KK21 | 200 | power20 | `~.` | wald | 0.158 | 0.96 | 0.9 | ok |
| SeqOneByOne:KK21 | 50 | power50 | `~.` | wald | 0.402 | 0.943 | 0.9 | ok |
| SeqOneByOne:KK21 | 200 | power50 | `~.` | wald | 0.434 | 0.97 | 0.9 | ok |
| SeqOneByOne:KK21 | 50 | power80 | `~.` | wald | 0.69 | 0.953 | 0.9 | ok |
| SeqOneByOne:KK21 | 200 | power80 | `~.` | wald | 0.786 | 0.968 | 0.9 | ok |
| SeqOneByOne:KK21 | 50 | power20 | `~1` | gradient | 0.236 | 0.85 | 0.8 | ok |
| SeqOneByOne:KK21 | 200 | power20 | `~1` | gradient | 0.218 | 0.874 | 0.855 | ok |
| SeqOneByOne:KK21 | 50 | power50 | `~1` | gradient | 0.522 | 0.878 | 0.9 | ok |
| SeqOneByOne:KK21 | 200 | power50 | `~1` | gradient | 0.388 | 0.886 | 0.84 | ok |
| SeqOneByOne:KK21 | 50 | power80 | `~1` | gradient | 0.706 | 0.844 | 0.795 | ok |
| SeqOneByOne:KK21 | 200 | power80 | `~1` | gradient | 0.664 | 0.866 | 0.82 | ok |
| SeqOneByOne:KK21 | 50 | power20 | `~1` | lik_ratio | 0.06 | 0.958 | 0.8 | ok |
| SeqOneByOne:KK21 | 200 | power20 | `~1` | lik_ratio | 0.076 | 0.964 | 0.855 | ok |
| SeqOneByOne:KK21 | 50 | power50 | `~1` | lik_ratio | 0.196 | 0.972 | 0.9 | ok |
| SeqOneByOne:KK21 | 200 | power50 | `~1` | lik_ratio | 0.154 | 0.974 | 0.84 | ok |
| SeqOneByOne:KK21 | 50 | power80 | `~1` | lik_ratio | 0.4 | 0.97 | 0.79 | ok |
| SeqOneByOne:KK21 | 200 | power80 | `~1` | lik_ratio | 0.396 | 0.974 | 0.82 | ok |
| SeqOneByOne:KK21 | 50 | power20 | `~1` | rand | 0.084 |  | 0.95 | ok |
| SeqOneByOne:KK21 | 200 | power20 | `~1` | rand | 0.128 |  | 0.95 | ok |
| SeqOneByOne:KK21 | 50 | power50 | `~1` | rand | 0.268 |  | 0.95 | ok |
| SeqOneByOne:KK21 | 200 | power50 | `~1` | rand | 0.218 |  | 0.95 | ok |
| SeqOneByOne:KK21 | 50 | power80 | `~1` | rand | 0.438 |  | 0.95 | ok |
| SeqOneByOne:KK21 | 200 | power80 | `~1` | rand | 0.494 |  | 0.95 | ok |
| SeqOneByOne:KK21 | 50 | power20 | `~1` | score | 0.054 | 0.974 | 0.805 | ok |
| SeqOneByOne:KK21 | 200 | power20 | `~1` | score | 0.068 | 0.966 | 0.855 | ok |
| SeqOneByOne:KK21 | 50 | power50 | `~1` | score | 0.182 | 0.98 | 0.9 | ok |
| SeqOneByOne:KK21 | 200 | power50 | `~1` | score | 0.154 | 0.978 | 0.84 | ok |
| SeqOneByOne:KK21 | 50 | power80 | `~1` | score | 0.374 | 0.97 | 0.785 | ok |
| SeqOneByOne:KK21 | 200 | power80 | `~1` | score | 0.394 | 0.976 | 0.82 | ok |
| SeqOneByOne:KK21 | 50 | power20 | `~1` | wald | 0.108 | 0.946 | 0.9 | ok |
| SeqOneByOne:KK21 | 200 | power20 | `~1` | wald | 0.138 | 0.944 | 0.9 | ok |
| SeqOneByOne:KK21 | 50 | power50 | `~1` | wald | 0.286 | 0.962 | 0.9 | ok |
| SeqOneByOne:KK21 | 200 | power50 | `~1` | wald | 0.236 | 0.948 | 0.9 | ok |
| SeqOneByOne:KK21 | 50 | power80 | `~1` | wald | 0.5 | 0.954 | 0.9 | ok |
| SeqOneByOne:KK21 | 200 | power80 | `~1` | wald | 0.48 | 0.948 | 0.9 | ok |
| SeqOneByOne:KK21stepwise | 50 | power20 | `~.` | gradient | 0.24 | 0.906 | 0.9 | ok |
| SeqOneByOne:KK21stepwise | 200 | power20 | `~.` | gradient | 0.19 | 0.946 | 0.9 | ok |
| SeqOneByOne:KK21stepwise | 50 | power50 | `~.` | gradient | 0.523 | 0.914 | 0.9 | ok |
| SeqOneByOne:KK21stepwise | 200 | power50 | `~.` | gradient | 0.464 | 0.956 | 0.9 | ok |
| SeqOneByOne:KK21stepwise | 50 | power80 | `~.` | gradient | 0.824 | 0.94 | 0.9 | ok |
| SeqOneByOne:KK21stepwise | 200 | power80 | `~.` | gradient | 0.812 | 0.95 | 0.9 | ok |
| SeqOneByOne:KK21stepwise | 50 | power20 | `~.` | lik_ratio | 0.11 | 0.949 | 0.9 | ok |
| SeqOneByOne:KK21stepwise | 200 | power20 | `~.` | lik_ratio | 0.16 | 0.956 | 0.9 | ok |
| SeqOneByOne:KK21stepwise | 50 | power50 | `~.` | lik_ratio | 0.307 | 0.943 | 0.9 | ok |
| SeqOneByOne:KK21stepwise | 200 | power50 | `~.` | lik_ratio | 0.44 | 0.964 | 0.9 | ok |
| SeqOneByOne:KK21stepwise | 50 | power80 | `~.` | lik_ratio | 0.592 | 0.97 | 0.9 | ok |
| SeqOneByOne:KK21stepwise | 200 | power80 | `~.` | lik_ratio | 0.79 | 0.954 | 0.9 | ok |
| SeqOneByOne:KK21stepwise | 50 | power20 | `~.` | rand | 0.14 |  | 0.95 | ok |
| SeqOneByOne:KK21stepwise | 200 | power20 | `~.` | rand | 0.174 |  | 0.95 | ok |
| SeqOneByOne:KK21stepwise | 50 | power50 | `~.` | rand | 0.368 |  | 0.95 | ok |
| SeqOneByOne:KK21stepwise | 200 | power50 | `~.` | rand | 0.438 |  | 0.95 | ok |
| SeqOneByOne:KK21stepwise | 50 | power80 | `~.` | rand | 0.663 |  | 0.95 | ok |
| SeqOneByOne:KK21stepwise | 200 | power80 | `~.` | rand | 0.798 |  | 0.95 | ok |
| SeqOneByOne:KK21stepwise | 50 | power20 | `~.` | score | 0.128 | 0.959 | 0.9 | ok |
| SeqOneByOne:KK21stepwise | 200 | power20 | `~.` | score | 0.16 | 0.958 | 0.9 | ok |
| SeqOneByOne:KK21stepwise | 50 | power50 | `~.` | score | 0.311 | 0.951 | 0.9 | ok |
| SeqOneByOne:KK21stepwise | 200 | power50 | `~.` | score | 0.442 | 0.964 | 0.9 | ok |
| SeqOneByOne:KK21stepwise | 50 | power80 | `~.` | score | 0.596 | 0.97 | 0.9 | ok |
| SeqOneByOne:KK21stepwise | 200 | power80 | `~.` | score | 0.786 | 0.956 | 0.9 | ok |
| SeqOneByOne:KK21stepwise | 50 | power20 | `~.` | wald | 0.183 | 0.939 | 0.9 | ok |
| SeqOneByOne:KK21stepwise | 200 | power20 | `~.` | wald | 0.17 | 0.95 | 0.9 | ok |
| SeqOneByOne:KK21stepwise | 50 | power50 | `~.` | wald | 0.41 | 0.919 | 0.9 | ok |
| SeqOneByOne:KK21stepwise | 200 | power50 | `~.` | wald | 0.432 | 0.96 | 0.9 | ok |
| SeqOneByOne:KK21stepwise | 50 | power80 | `~.` | wald | 0.709 | 0.96 | 0.9 | ok |
| SeqOneByOne:KK21stepwise | 200 | power80 | `~.` | wald | 0.78 | 0.948 | 0.9 | ok |
| SeqOneByOne:KK21stepwise | 50 | power20 | `~1` | gradient | 0.252 | 0.848 | 0.795 | ok |
| SeqOneByOne:KK21stepwise | 200 | power20 | `~1` | gradient | 0.22 | 0.878 | 0.83 | ok |
| SeqOneByOne:KK21stepwise | 50 | power50 | `~1` | gradient | 0.498 | 0.854 | 0.805 | ok |
| SeqOneByOne:KK21stepwise | 200 | power50 | `~1` | gradient | 0.406 | 0.868 | 0.82 | ok |
| SeqOneByOne:KK21stepwise | 50 | power80 | `~1` | gradient | 0.726 | 0.832 | 0.78 | ok |
| SeqOneByOne:KK21stepwise | 200 | power80 | `~1` | gradient | 0.672 | 0.888 | 0.87 | ok |
| SeqOneByOne:KK21stepwise | 50 | power20 | `~1` | lik_ratio | 0.076 | 0.972 | 0.795 | ok |
| SeqOneByOne:KK21stepwise | 200 | power20 | `~1` | lik_ratio | 0.07 | 0.974 | 0.835 | ok |
| SeqOneByOne:KK21stepwise | 50 | power50 | `~1` | lik_ratio | 0.208 | 0.952 | 0.805 | ok |
| SeqOneByOne:KK21stepwise | 200 | power50 | `~1` | lik_ratio | 0.194 | 0.98 | 0.825 | ok |
| SeqOneByOne:KK21stepwise | 50 | power80 | `~1` | lik_ratio | 0.406 | 0.944 | 0.78 | ok |
| SeqOneByOne:KK21stepwise | 200 | power80 | `~1` | lik_ratio | 0.412 | 0.976 | 0.87 | ok |
| SeqOneByOne:KK21stepwise | 50 | power20 | `~1` | rand | 0.094 |  | 0.95 | ok |
| SeqOneByOne:KK21stepwise | 200 | power20 | `~1` | rand | 0.098 |  | 0.95 | ok |
| SeqOneByOne:KK21stepwise | 50 | power50 | `~1` | rand | 0.258 |  | 0.95 | ok |
| SeqOneByOne:KK21stepwise | 200 | power50 | `~1` | rand | 0.258 |  | 0.95 | ok |
| SeqOneByOne:KK21stepwise | 50 | power80 | `~1` | rand | 0.44 |  | 0.95 | ok |
| SeqOneByOne:KK21stepwise | 200 | power80 | `~1` | rand | 0.488 |  | 0.95 | ok |
| SeqOneByOne:KK21stepwise | 50 | power20 | `~1` | score | 0.064 | 0.978 | 0.8 | ok |
| SeqOneByOne:KK21stepwise | 200 | power20 | `~1` | score | 0.068 | 0.976 | 0.835 | ok |
| SeqOneByOne:KK21stepwise | 50 | power50 | `~1` | score | 0.192 | 0.962 | 0.9 | ok |
| SeqOneByOne:KK21stepwise | 200 | power50 | `~1` | score | 0.19 | 0.98 | 0.825 | ok |
| SeqOneByOne:KK21stepwise | 50 | power80 | `~1` | score | 0.382 | 0.954 | 0.775 | ok |
| SeqOneByOne:KK21stepwise | 200 | power80 | `~1` | score | 0.408 | 0.976 | 0.87 | ok |
| SeqOneByOne:KK21stepwise | 50 | power20 | `~1` | wald | 0.116 | 0.952 | 0.9 | ok |
| SeqOneByOne:KK21stepwise | 200 | power20 | `~1` | wald | 0.122 | 0.946 | 0.9 | ok |
| SeqOneByOne:KK21stepwise | 50 | power50 | `~1` | wald | 0.288 | 0.942 | 0.9 | ok |
| SeqOneByOne:KK21stepwise | 200 | power50 | `~1` | wald | 0.27 | 0.958 | 0.9 | ok |
| SeqOneByOne:KK21stepwise | 50 | power80 | `~1` | wald | 0.518 | 0.928 | 0.9 | ok |
| SeqOneByOne:KK21stepwise | 200 | power80 | `~1` | wald | 0.484 | 0.964 | 0.9 | ok |
| SeqOneByOne:PocockSimon | 50 | power20 | `~.` | gradient | 0.248 | 0.898 | 0.9 | ok |
| SeqOneByOne:PocockSimon | 200 | power20 | `~.` | gradient | 0.164 | 0.956 | 0.9 | ok |
| SeqOneByOne:PocockSimon | 50 | power50 | `~.` | gradient | 0.502 | 0.926 | 0.9 | ok |
| SeqOneByOne:PocockSimon | 200 | power50 | `~.` | gradient | 0.472 | 0.964 | 0.9 | ok |
| SeqOneByOne:PocockSimon | 50 | power80 | `~.` | gradient | 0.794 | 0.934 | 0.9 | ok |
| SeqOneByOne:PocockSimon | 200 | power80 | `~.` | gradient | 0.844 | 0.97 | 0.9 | ok |
| SeqOneByOne:PocockSimon | 50 | power20 | `~.` | lik_ratio | 0.13 | 0.941 | 0.9 | ok |
| SeqOneByOne:PocockSimon | 200 | power20 | `~.` | lik_ratio | 0.15 | 0.958 | 0.9 | ok |
| SeqOneByOne:PocockSimon | 50 | power50 | `~.` | lik_ratio | 0.294 | 0.953 | 0.9 | ok |
| SeqOneByOne:PocockSimon | 200 | power50 | `~.` | lik_ratio | 0.448 | 0.976 | 0.9 | ok |
| SeqOneByOne:PocockSimon | 50 | power80 | `~.` | lik_ratio | 0.616 | 0.959 | 0.9 | ok |
| SeqOneByOne:PocockSimon | 200 | power80 | `~.` | lik_ratio | 0.802 | 0.978 | 0.9 | ok |
| SeqOneByOne:PocockSimon | 50 | power20 | `~.` | rand | 0.164 |  | 0.95 | ok |
| SeqOneByOne:PocockSimon | 200 | power20 | `~.` | rand | 0.16 |  | 0.95 | ok |
| SeqOneByOne:PocockSimon | 50 | power50 | `~.` | rand | 0.382 |  | 0.95 | ok |
| SeqOneByOne:PocockSimon | 200 | power50 | `~.` | rand | 0.47 |  | 0.95 | ok |
| SeqOneByOne:PocockSimon | 50 | power80 | `~.` | rand | 0.691 |  | 0.95 | ok |
| SeqOneByOne:PocockSimon | 200 | power80 | `~.` | rand | 0.828 |  | 0.95 | ok |
| SeqOneByOne:PocockSimon | 50 | power20 | `~.` | score | 0.12 | 0.954 | 0.9 | ok |
| SeqOneByOne:PocockSimon | 200 | power20 | `~.` | score | 0.15 | 0.958 | 0.9 | ok |
| SeqOneByOne:PocockSimon | 50 | power50 | `~.` | score | 0.316 | 0.957 | 0.9 | ok |
| SeqOneByOne:PocockSimon | 200 | power50 | `~.` | score | 0.446 | 0.972 | 0.9 | ok |
| SeqOneByOne:PocockSimon | 50 | power80 | `~.` | score | 0.604 | 0.961 | 0.9 | ok |
| SeqOneByOne:PocockSimon | 200 | power80 | `~.` | score | 0.804 | 0.978 | 0.9 | ok |
| SeqOneByOne:PocockSimon | 50 | power20 | `~.` | wald | 0.222 | 0.918 | 0.9 | ok |
| SeqOneByOne:PocockSimon | 200 | power20 | `~.` | wald | 0.166 | 0.954 | 0.9 | ok |
| SeqOneByOne:PocockSimon | 50 | power50 | `~.` | wald | 0.44 | 0.937 | 0.9 | ok |
| SeqOneByOne:PocockSimon | 200 | power50 | `~.` | wald | 0.466 | 0.968 | 0.9 | ok |
| SeqOneByOne:PocockSimon | 50 | power80 | `~.` | wald | 0.753 | 0.935 | 0.9 | ok |
| SeqOneByOne:PocockSimon | 200 | power80 | `~.` | wald | 0.818 | 0.974 | 0.9 | ok |
| SeqOneByOne:PocockSimon | 50 | power20 | `~1` | gradient | 0.252 | 0.832 | 0.78 | ok |
| SeqOneByOne:PocockSimon | 200 | power20 | `~1` | gradient | 0.236 | 0.858 | 0.83 | ok |
| SeqOneByOne:PocockSimon | 50 | power50 | `~1` | gradient | 0.478 | 0.852 | 0.82 | ok |
| SeqOneByOne:PocockSimon | 200 | power50 | `~1` | gradient | 0.488 | 0.834 | 0.78 | ok |
| SeqOneByOne:PocockSimon | 50 | power80 | `~1` | gradient | 0.704 | 0.83 | 0.775 | ok |
| SeqOneByOne:PocockSimon | 200 | power80 | `~1` | gradient | 0.67 | 0.838 | 0.785 | ok |
| SeqOneByOne:PocockSimon | 50 | power20 | `~1` | lik_ratio | 0.082 | 0.962 | 0.78 | ok |
| SeqOneByOne:PocockSimon | 200 | power20 | `~1` | lik_ratio | 0.084 | 0.96 | 0.83 | ok |
| SeqOneByOne:PocockSimon | 50 | power50 | `~1` | lik_ratio | 0.18 | 0.968 | 0.9 | ok |
| SeqOneByOne:PocockSimon | 200 | power50 | `~1` | lik_ratio | 0.238 | 0.942 | 0.785 | ok |
| SeqOneByOne:PocockSimon | 50 | power80 | `~1` | lik_ratio | 0.37 | 0.958 | 0.785 | ok |
| SeqOneByOne:PocockSimon | 200 | power80 | `~1` | lik_ratio | 0.42 | 0.96 | 0.785 | ok |
| SeqOneByOne:PocockSimon | 50 | power20 | `~1` | rand | 0.1 |  | 0.95 | ok |
| SeqOneByOne:PocockSimon | 200 | power20 | `~1` | rand | 0.098 |  | 0.95 | ok |
| SeqOneByOne:PocockSimon | 50 | power50 | `~1` | rand | 0.194 |  | 0.95 | ok |
| SeqOneByOne:PocockSimon | 200 | power50 | `~1` | rand | 0.24 |  | 0.95 | ok |
| SeqOneByOne:PocockSimon | 50 | power80 | `~1` | rand | 0.386 |  | 0.95 | ok |
| SeqOneByOne:PocockSimon | 200 | power80 | `~1` | rand | 0.448 |  | 0.95 | ok |
| SeqOneByOne:PocockSimon | 50 | power20 | `~1` | score | 0.074 | 0.97 | 0.785 | ok |
| SeqOneByOne:PocockSimon | 200 | power20 | `~1` | score | 0.084 | 0.96 | 0.83 | ok |
| SeqOneByOne:PocockSimon | 50 | power50 | `~1` | score | 0.168 | 0.976 | 0.9 | ok |
| SeqOneByOne:PocockSimon | 200 | power50 | `~1` | score | 0.236 | 0.942 | 0.78 | ok |
| SeqOneByOne:PocockSimon | 50 | power80 | `~1` | score | 0.356 | 0.964 | 0.83 | ok |
| SeqOneByOne:PocockSimon | 200 | power80 | `~1` | score | 0.416 | 0.962 | 0.785 | ok |
| SeqOneByOne:PocockSimon | 50 | power20 | `~1` | wald | 0.118 | 0.954 | 0.9 | ok |
| SeqOneByOne:PocockSimon | 200 | power20 | `~1` | wald | 0.102 | 0.954 | 0.9 | ok |
| SeqOneByOne:PocockSimon | 50 | power50 | `~1` | wald | 0.24 | 0.952 | 0.9 | ok |
| SeqOneByOne:PocockSimon | 200 | power50 | `~1` | wald | 0.248 | 0.936 | 0.9 | ok |
| SeqOneByOne:PocockSimon | 50 | power80 | `~1` | wald | 0.452 | 0.952 | 0.9 | ok |
| SeqOneByOne:PocockSimon | 200 | power80 | `~1` | wald | 0.428 | 0.96 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize | 50 | power20 | `~.` | gradient | 0.23 | 0.898 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize | 200 | power20 | `~.` | gradient | 0.182 | 0.962 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize | 50 | power50 | `~.` | gradient | 0.476 | 0.91 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize | 200 | power50 | `~.` | gradient | 0.52 | 0.968 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize | 50 | power80 | `~.` | gradient | 0.82 | 0.932 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize | 200 | power80 | `~.` | gradient | 0.81 | 0.968 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize | 50 | power20 | `~.` | lik_ratio | 0.108 | 0.933 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize | 200 | power20 | `~.` | lik_ratio | 0.166 | 0.964 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize | 50 | power50 | `~.` | lik_ratio | 0.256 | 0.937 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize | 200 | power50 | `~.` | lik_ratio | 0.502 | 0.968 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize | 50 | power80 | `~.` | lik_ratio | 0.608 | 0.947 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize | 200 | power80 | `~.` | lik_ratio | 0.778 | 0.97 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize | 50 | power20 | `~.` | rand | 0.129 |  | 0.95 | ok |
| SeqOneByOne:RandomBlockSize | 200 | power20 | `~.` | rand | 0.184 |  | 0.95 | ok |
| SeqOneByOne:RandomBlockSize | 50 | power50 | `~.` | rand | 0.341 |  | 0.95 | ok |
| SeqOneByOne:RandomBlockSize | 200 | power50 | `~.` | rand | 0.506 |  | 0.95 | ok |
| SeqOneByOne:RandomBlockSize | 50 | power80 | `~.` | rand | 0.703 |  | 0.95 | ok |
| SeqOneByOne:RandomBlockSize | 200 | power80 | `~.` | rand | 0.796 |  | 0.95 | ok |
| SeqOneByOne:RandomBlockSize | 50 | power20 | `~.` | score | 0.126 | 0.949 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize | 200 | power20 | `~.` | score | 0.166 | 0.964 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize | 50 | power50 | `~.` | score | 0.26 | 0.949 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize | 200 | power50 | `~.` | score | 0.5 | 0.966 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize | 50 | power80 | `~.` | score | 0.6 | 0.959 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize | 200 | power80 | `~.` | score | 0.778 | 0.974 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize | 50 | power20 | `~.` | wald | 0.21 | 0.904 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize | 200 | power20 | `~.` | wald | 0.176 | 0.956 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize | 50 | power50 | `~.` | wald | 0.42 | 0.92 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize | 200 | power50 | `~.` | wald | 0.514 | 0.964 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize | 50 | power80 | `~.` | wald | 0.743 | 0.929 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize | 200 | power80 | `~.` | wald | 0.782 | 0.974 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize | 50 | power20 | `~1` | gradient | 0.264 | 0.858 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize | 200 | power20 | `~1` | gradient | 0.246 | 0.858 | 0.83 | ok |
| SeqOneByOne:RandomBlockSize | 50 | power50 | `~1` | gradient | 0.492 | 0.838 | 0.815 | ok |
| SeqOneByOne:RandomBlockSize | 200 | power50 | `~1` | gradient | 0.454 | 0.824 | 0.77 | ok |
| SeqOneByOne:RandomBlockSize | 50 | power80 | `~1` | gradient | 0.712 | 0.85 | 0.805 | ok |
| SeqOneByOne:RandomBlockSize | 200 | power80 | `~1` | gradient | 0.62 | 0.846 | 0.825 | ok |
| SeqOneByOne:RandomBlockSize | 50 | power20 | `~1` | lik_ratio | 0.074 | 0.942 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize | 200 | power20 | `~1` | lik_ratio | 0.086 | 0.96 | 0.83 | ok |
| SeqOneByOne:RandomBlockSize | 50 | power50 | `~1` | lik_ratio | 0.204 | 0.96 | 0.815 | ok |
| SeqOneByOne:RandomBlockSize | 200 | power50 | `~1` | lik_ratio | 0.212 | 0.936 | 0.77 | ok |
| SeqOneByOne:RandomBlockSize | 50 | power80 | `~1` | lik_ratio | 0.364 | 0.968 | 0.81 | ok |
| SeqOneByOne:RandomBlockSize | 200 | power80 | `~1` | lik_ratio | 0.374 | 0.952 | 0.795 | ok |
| SeqOneByOne:RandomBlockSize | 50 | power20 | `~1` | rand | 0.09 |  | 0.95 | ok |
| SeqOneByOne:RandomBlockSize | 200 | power20 | `~1` | rand | 0.1 |  | 0.95 | ok |
| SeqOneByOne:RandomBlockSize | 50 | power50 | `~1` | rand | 0.23 |  | 0.95 | ok |
| SeqOneByOne:RandomBlockSize | 200 | power50 | `~1` | rand | 0.218 |  | 0.95 | ok |
| SeqOneByOne:RandomBlockSize | 50 | power80 | `~1` | rand | 0.392 |  | 0.95 | ok |
| SeqOneByOne:RandomBlockSize | 200 | power80 | `~1` | rand | 0.38 |  | 0.95 | ok |
| SeqOneByOne:RandomBlockSize | 50 | power20 | `~1` | score | 0.068 | 0.946 | 0.83 | ok |
| SeqOneByOne:RandomBlockSize | 200 | power20 | `~1` | score | 0.084 | 0.96 | 0.83 | ok |
| SeqOneByOne:RandomBlockSize | 50 | power50 | `~1` | score | 0.18 | 0.962 | 0.815 | ok |
| SeqOneByOne:RandomBlockSize | 200 | power50 | `~1` | score | 0.208 | 0.938 | 0.77 | ok |
| SeqOneByOne:RandomBlockSize | 50 | power80 | `~1` | score | 0.348 | 0.98 | 0.81 | ok |
| SeqOneByOne:RandomBlockSize | 200 | power80 | `~1` | score | 0.37 | 0.948 | 0.795 | ok |
| SeqOneByOne:RandomBlockSize | 50 | power20 | `~1` | wald | 0.112 | 0.942 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize | 200 | power20 | `~1` | wald | 0.104 | 0.954 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize | 50 | power50 | `~1` | wald | 0.258 | 0.948 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize | 200 | power50 | `~1` | wald | 0.224 | 0.928 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize | 50 | power80 | `~1` | wald | 0.436 | 0.954 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize | 200 | power80 | `~1` | wald | 0.386 | 0.942 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | power20 | `~.` | gradient | 0.156 | 0.894 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | power20 | `~.` | gradient | 0.128 | 0.958 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | power50 | `~.` | gradient | 0.345 | 0.892 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | power50 | `~.` | gradient | 0.31 | 0.962 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | power80 | `~.` | gradient | 0.6 | 0.924 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | power80 | `~.` | gradient | 0.608 | 0.974 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | power20 | `~.` | lik_ratio | 0.0461 | 0.883 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | power20 | `~.` | lik_ratio | 0.082 | 0.966 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | power50 | `~.` | lik_ratio | 0.108 | 0.888 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | power50 | `~.` | lik_ratio | 0.236 | 0.966 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | power80 | `~.` | lik_ratio | 0.21 | 0.929 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | power80 | `~.` | lik_ratio | 0.476 | 0.972 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | power20 | `~.` | rand | 0.0882 |  | 0.95 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | power20 | `~.` | rand | 0.132 |  | 0.95 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | power50 | `~.` | rand | 0.253 |  | 0.95 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | power50 | `~.` | rand | 0.298 |  | 0.95 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | power80 | `~.` | rand | 0.485 |  | 0.95 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | power80 | `~.` | rand | 0.602 |  | 0.95 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | power20 | `~.` | score | 0.0521 | 0.916 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | power20 | `~.` | score | 0.09 | 0.962 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | power50 | `~.` | score | 0.144 | 0.924 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | power50 | `~.` | score | 0.264 | 0.966 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | power80 | `~.` | score | 0.262 | 0.941 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | power80 | `~.` | score | 0.51 | 0.97 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | power20 | `~.` | wald | 0.191 | 0.898 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | power20 | `~.` | wald | 0.16 | 0.95 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | power50 | `~.` | wald | 0.393 | 0.899 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | power50 | `~.` | wald | 0.352 | 0.956 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | power80 | `~.` | wald | 0.607 | 0.92 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | power80 | `~.` | wald | 0.63 | 0.958 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | power20 | `~1` | gradient | 0.224 | 0.822 | 0.77 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | power20 | `~1` | gradient | 0.226 | 0.83 | 0.775 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | power50 | `~1` | gradient | 0.344 | 0.818 | 0.765 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | power50 | `~1` | gradient | 0.352 | 0.846 | 0.825 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | power80 | `~1` | gradient | 0.526 | 0.794 | 0.735 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | power80 | `~1` | gradient | 0.484 | 0.816 | 0.76 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | power20 | `~1` | lik_ratio | 0.034 | 0.902 | 0.81 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | power20 | `~1` | lik_ratio | 0.056 | 0.95 | 0.78 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | power50 | `~1` | lik_ratio | 0.032 | 0.896 | 0.765 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | power50 | `~1` | lik_ratio | 0.06 | 0.952 | 0.79 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | power80 | `~1` | lik_ratio | 0.05 | 0.902 | 0.745 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | power80 | `~1` | lik_ratio | 0.138 | 0.962 | 0.765 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | power20 | `~1` | rand | 0.082 |  | 0.95 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | power20 | `~1` | rand | 0.08 |  | 0.95 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | power50 | `~1` | rand | 0.17 |  | 0.95 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | power50 | `~1` | rand | 0.16 |  | 0.95 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | power80 | `~1` | rand | 0.332 |  | 0.95 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | power80 | `~1` | rand | 0.282 |  | 0.95 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | power20 | `~1` | score | 0.032 | 0.936 | 0.815 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | power20 | `~1` | score | 0.062 | 0.952 | 0.79 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | power50 | `~1` | score | 0.044 | 0.938 | 0.77 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | power50 | `~1` | score | 0.08 | 0.956 | 0.795 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | power80 | `~1` | score | 0.102 | 0.93 | 0.75 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | power80 | `~1` | score | 0.162 | 0.97 | 0.765 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | power20 | `~1` | wald | 0.118 | 0.912 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | power20 | `~1` | wald | 0.102 | 0.938 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | power50 | `~1` | wald | 0.208 | 0.906 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | power50 | `~1` | wald | 0.164 | 0.948 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | power80 | `~1` | wald | 0.376 | 0.904 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | power80 | `~1` | wald | 0.288 | 0.946 | 0.9 | ok |
| SeqOneByOne:SPBR | 50 | power20 | `~.` | gradient | 0.232 | 0.9 | 0.9 | ok |
| SeqOneByOne:SPBR | 200 | power20 | `~.` | gradient | 0.154 | 0.958 | 0.9 | ok |
| SeqOneByOne:SPBR | 50 | power50 | `~.` | gradient | 0.492 | 0.916 | 0.9 | ok |
| SeqOneByOne:SPBR | 200 | power50 | `~.` | gradient | 0.494 | 0.964 | 0.9 | ok |
| SeqOneByOne:SPBR | 50 | power80 | `~.` | gradient | 0.818 | 0.92 | 0.9 | ok |
| SeqOneByOne:SPBR | 200 | power80 | `~.` | gradient | 0.814 | 0.974 | 0.9 | ok |
| SeqOneByOne:SPBR | 50 | power20 | `~.` | lik_ratio | 0.124 | 0.926 | 0.9 | ok |
| SeqOneByOne:SPBR | 200 | power20 | `~.` | lik_ratio | 0.144 | 0.956 | 0.9 | ok |
| SeqOneByOne:SPBR | 50 | power50 | `~.` | lik_ratio | 0.3 | 0.961 | 0.9 | ok |
| SeqOneByOne:SPBR | 200 | power50 | `~.` | lik_ratio | 0.472 | 0.968 | 0.9 | ok |
| SeqOneByOne:SPBR | 50 | power80 | `~.` | lik_ratio | 0.61 | 0.949 | 0.9 | ok |
| SeqOneByOne:SPBR | 200 | power80 | `~.` | lik_ratio | 0.77 | 0.978 | 0.9 | ok |
| SeqOneByOne:SPBR | 50 | power20 | `~.` | rand | 0.142 |  | 0.95 | ok |
| SeqOneByOne:SPBR | 200 | power20 | `~.` | rand | 0.134 |  | 0.95 | ok |
| SeqOneByOne:SPBR | 50 | power50 | `~.` | rand | 0.378 |  | 0.95 | ok |
| SeqOneByOne:SPBR | 200 | power50 | `~.` | rand | 0.468 |  | 0.95 | ok |
| SeqOneByOne:SPBR | 50 | power80 | `~.` | rand | 0.712 |  | 0.95 | ok |
| SeqOneByOne:SPBR | 200 | power80 | `~.` | rand | 0.792 |  | 0.95 | ok |
| SeqOneByOne:SPBR | 50 | power20 | `~.` | score | 0.132 | 0.94 | 0.9 | ok |
| SeqOneByOne:SPBR | 200 | power20 | `~.` | score | 0.144 | 0.956 | 0.9 | ok |
| SeqOneByOne:SPBR | 50 | power50 | `~.` | score | 0.304 | 0.965 | 0.9 | ok |
| SeqOneByOne:SPBR | 200 | power50 | `~.` | score | 0.472 | 0.968 | 0.9 | ok |
| SeqOneByOne:SPBR | 50 | power80 | `~.` | score | 0.602 | 0.964 | 0.9 | ok |
| SeqOneByOne:SPBR | 200 | power80 | `~.` | score | 0.77 | 0.978 | 0.9 | ok |
| SeqOneByOne:SPBR | 50 | power20 | `~.` | wald | 0.204 | 0.919 | 0.9 | ok |
| SeqOneByOne:SPBR | 200 | power20 | `~.` | wald | 0.158 | 0.952 | 0.9 | ok |
| SeqOneByOne:SPBR | 50 | power50 | `~.` | wald | 0.424 | 0.935 | 0.9 | ok |
| SeqOneByOne:SPBR | 200 | power50 | `~.` | wald | 0.488 | 0.964 | 0.9 | ok |
| SeqOneByOne:SPBR | 50 | power80 | `~.` | wald | 0.74 | 0.943 | 0.9 | ok |
| SeqOneByOne:SPBR | 200 | power80 | `~.` | wald | 0.782 | 0.978 | 0.9 | ok |
| SeqOneByOne:SPBR | 50 | power20 | `~1` | gradient | 0.324 | 0.814 | 0.76 | ok |
| SeqOneByOne:SPBR | 200 | power20 | `~1` | gradient | 0.204 | 0.842 | 0.79 | ok |
| SeqOneByOne:SPBR | 50 | power50 | `~1` | gradient | 0.486 | 0.838 | 0.82 | ok |
| SeqOneByOne:SPBR | 200 | power50 | `~1` | gradient | 0.452 | 0.838 | 0.785 | ok |
| SeqOneByOne:SPBR | 50 | power80 | `~1` | gradient | 0.7 | 0.806 | 0.75 | ok |
| SeqOneByOne:SPBR | 200 | power80 | `~1` | gradient | 0.664 | 0.864 | 0.83 | ok |
| SeqOneByOne:SPBR | 50 | power20 | `~1` | lik_ratio | 0.12 | 0.944 | 0.76 | ok |
| SeqOneByOne:SPBR | 200 | power20 | `~1` | lik_ratio | 0.088 | 0.968 | 0.795 | ok |
| SeqOneByOne:SPBR | 50 | power50 | `~1` | lik_ratio | 0.208 | 0.952 | 0.82 | ok |
| SeqOneByOne:SPBR | 200 | power50 | `~1` | lik_ratio | 0.214 | 0.968 | 0.785 | ok |
| SeqOneByOne:SPBR | 50 | power80 | `~1` | lik_ratio | 0.392 | 0.952 | 0.76 | ok |
| SeqOneByOne:SPBR | 200 | power80 | `~1` | lik_ratio | 0.404 | 0.968 | 0.83 | ok |
| SeqOneByOne:SPBR | 50 | power20 | `~1` | rand | 0.146 |  | 0.95 | ok |
| SeqOneByOne:SPBR | 200 | power20 | `~1` | rand | 0.082 |  | 0.95 | ok |
| SeqOneByOne:SPBR | 50 | power50 | `~1` | rand | 0.226 |  | 0.95 | ok |
| SeqOneByOne:SPBR | 200 | power50 | `~1` | rand | 0.24 |  | 0.95 | ok |
| SeqOneByOne:SPBR | 50 | power80 | `~1` | rand | 0.402 |  | 0.95 | ok |
| SeqOneByOne:SPBR | 200 | power80 | `~1` | rand | 0.438 |  | 0.95 | ok |
| SeqOneByOne:SPBR | 50 | power20 | `~1` | score | 0.112 | 0.954 | 0.76 | ok |
| SeqOneByOne:SPBR | 200 | power20 | `~1` | score | 0.084 | 0.968 | 0.795 | ok |
| SeqOneByOne:SPBR | 50 | power50 | `~1` | score | 0.192 | 0.96 | 0.82 | ok |
| SeqOneByOne:SPBR | 200 | power50 | `~1` | score | 0.212 | 0.97 | 0.785 | ok |
| SeqOneByOne:SPBR | 50 | power80 | `~1` | score | 0.368 | 0.954 | 0.765 | ok |
| SeqOneByOne:SPBR | 200 | power80 | `~1` | score | 0.402 | 0.968 | 0.83 | ok |
| SeqOneByOne:SPBR | 50 | power20 | `~1` | wald | 0.156 | 0.942 | 0.9 | ok |
| SeqOneByOne:SPBR | 200 | power20 | `~1` | wald | 0.098 | 0.958 | 0.9 | ok |
| SeqOneByOne:SPBR | 50 | power50 | `~1` | wald | 0.254 | 0.942 | 0.9 | ok |
| SeqOneByOne:SPBR | 200 | power50 | `~1` | wald | 0.228 | 0.968 | 0.9 | ok |
| SeqOneByOne:SPBR | 50 | power80 | `~1` | wald | 0.464 | 0.944 | 0.9 | ok |
| SeqOneByOne:SPBR | 200 | power80 | `~1` | wald | 0.424 | 0.966 | 0.9 | ok |
| SeqOneByOne:SPBR@0.2 | 50 | power20 | `~.` | gradient | 0.199 | 0.871 | 0.9 | ok |
| SeqOneByOne:SPBR@0.2 | 200 | power20 | `~.` | gradient | 0.134 | 0.946 | 0.9 | ok |
| SeqOneByOne:SPBR@0.2 | 50 | power50 | `~.` | gradient | 0.416 | 0.884 | 0.9 | ok |
| SeqOneByOne:SPBR@0.2 | 200 | power50 | `~.` | gradient | 0.338 | 0.956 | 0.9 | ok |
| SeqOneByOne:SPBR@0.2 | 50 | power80 | `~.` | gradient | 0.654 | 0.888 | 0.9 | ok |
| SeqOneByOne:SPBR@0.2 | 200 | power80 | `~.` | gradient | 0.636 | 0.974 | 0.9 | ok |
| SeqOneByOne:SPBR@0.2 | 50 | power20 | `~.` | lik_ratio | 0.0442 | 0.876 | 0.9 | ok |
| SeqOneByOne:SPBR@0.2 | 200 | power20 | `~.` | lik_ratio | 0.106 | 0.948 | 0.9 | ok |
| SeqOneByOne:SPBR@0.2 | 50 | power50 | `~.` | lik_ratio | 0.096 | 0.884 | 0.9 | ok |
| SeqOneByOne:SPBR@0.2 | 200 | power50 | `~.` | lik_ratio | 0.25 | 0.96 | 0.9 | ok |
| SeqOneByOne:SPBR@0.2 | 50 | power80 | `~.` | lik_ratio | 0.248 | 0.904 | 0.9 | ok |
| SeqOneByOne:SPBR@0.2 | 200 | power80 | `~.` | lik_ratio | 0.516 | 0.974 | 0.9 | ok |
| SeqOneByOne:SPBR@0.2 | 50 | power20 | `~.` | rand | 0.125 |  | 0.95 | ok |
| SeqOneByOne:SPBR@0.2 | 200 | power20 | `~.` | rand | 0.14 |  | 0.95 | ok |
| SeqOneByOne:SPBR@0.2 | 50 | power50 | `~.` | rand | 0.291 |  | 0.95 | ok |
| SeqOneByOne:SPBR@0.2 | 200 | power50 | `~.` | rand | 0.33 |  | 0.95 | ok |
| SeqOneByOne:SPBR@0.2 | 50 | power80 | `~.` | rand | 0.557 |  | 0.95 | ok |
| SeqOneByOne:SPBR@0.2 | 200 | power80 | `~.` | rand | 0.614 |  | 0.95 | ok |
| SeqOneByOne:SPBR@0.2 | 50 | power20 | `~.` | score | 0.0643 | 0.909 | 0.9 | ok |
| SeqOneByOne:SPBR@0.2 | 200 | power20 | `~.` | score | 0.112 | 0.95 | 0.9 | ok |
| SeqOneByOne:SPBR@0.2 | 50 | power50 | `~.` | score | 0.146 | 0.919 | 0.9 | ok |
| SeqOneByOne:SPBR@0.2 | 200 | power50 | `~.` | score | 0.266 | 0.962 | 0.9 | ok |
| SeqOneByOne:SPBR@0.2 | 50 | power80 | `~.` | score | 0.32 | 0.941 | 0.9 | ok |
| SeqOneByOne:SPBR@0.2 | 200 | power80 | `~.` | score | 0.546 | 0.974 | 0.9 | ok |
| SeqOneByOne:SPBR@0.2 | 50 | power20 | `~.` | wald | 0.238 | 0.872 | 0.9 | ok |
| SeqOneByOne:SPBR@0.2 | 200 | power20 | `~.` | wald | 0.152 | 0.93 | 0.9 | ok |
| SeqOneByOne:SPBR@0.2 | 50 | power50 | `~.` | wald | 0.442 | 0.884 | 0.9 | ok |
| SeqOneByOne:SPBR@0.2 | 200 | power50 | `~.` | wald | 0.362 | 0.948 | 0.9 | ok |
| SeqOneByOne:SPBR@0.2 | 50 | power80 | `~.` | wald | 0.658 | 0.893 | 0.9 | ok |
| SeqOneByOne:SPBR@0.2 | 200 | power80 | `~.` | wald | 0.666 | 0.966 | 0.9 | ok |
| SeqOneByOne:SPBR@0.2 | 50 | power20 | `~1` | gradient | 0.198 | 0.828 | 0.775 | ok |
| SeqOneByOne:SPBR@0.2 | 200 | power20 | `~1` | gradient | 0.214 | 0.834 | 0.78 | ok |
| SeqOneByOne:SPBR@0.2 | 50 | power50 | `~1` | gradient | 0.38 | 0.832 | 0.8 | ok |
| SeqOneByOne:SPBR@0.2 | 200 | power50 | `~1` | gradient | 0.33 | 0.816 | 0.76 | ok |
| SeqOneByOne:SPBR@0.2 | 50 | power80 | `~1` | gradient | 0.574 | 0.82 | 0.775 | ok |
| SeqOneByOne:SPBR@0.2 | 200 | power80 | `~1` | gradient | 0.548 | 0.83 | 0.805 | ok |
| SeqOneByOne:SPBR@0.2 | 50 | power20 | `~1` | lik_ratio | 0.016 | 0.9 | 0.785 | ok |
| SeqOneByOne:SPBR@0.2 | 200 | power20 | `~1` | lik_ratio | 0.048 | 0.942 | 0.82 | ok |
| SeqOneByOne:SPBR@0.2 | 50 | power50 | `~1` | lik_ratio | 0.032 | 0.926 | 0.805 | ok |
| SeqOneByOne:SPBR@0.2 | 200 | power50 | `~1` | lik_ratio | 0.07 | 0.95 | 0.755 | ok |
| SeqOneByOne:SPBR@0.2 | 50 | power80 | `~1` | lik_ratio | 0.074 | 0.928 | 0.78 | ok |
| SeqOneByOne:SPBR@0.2 | 200 | power80 | `~1` | lik_ratio | 0.144 | 0.958 | 0.805 | ok |
| SeqOneByOne:SPBR@0.2 | 50 | power20 | `~1` | rand | 0.092 |  | 0.95 | ok |
| SeqOneByOne:SPBR@0.2 | 200 | power20 | `~1` | rand | 0.086 |  | 0.95 | ok |
| SeqOneByOne:SPBR@0.2 | 50 | power50 | `~1` | rand | 0.16 |  | 0.95 | ok |
| SeqOneByOne:SPBR@0.2 | 200 | power50 | `~1` | rand | 0.182 |  | 0.95 | ok |
| SeqOneByOne:SPBR@0.2 | 50 | power80 | `~1` | rand | 0.33 |  | 0.95 | ok |
| SeqOneByOne:SPBR@0.2 | 200 | power80 | `~1` | rand | 0.312 |  | 0.95 | ok |
| SeqOneByOne:SPBR@0.2 | 50 | power20 | `~1` | score | 0.018 | 0.954 | 0.795 | ok |
| SeqOneByOne:SPBR@0.2 | 200 | power20 | `~1` | score | 0.052 | 0.938 | 0.82 | ok |
| SeqOneByOne:SPBR@0.2 | 50 | power50 | `~1` | score | 0.048 | 0.954 | 0.815 | ok |
| SeqOneByOne:SPBR@0.2 | 200 | power50 | `~1` | score | 0.086 | 0.95 | 0.76 | ok |
| SeqOneByOne:SPBR@0.2 | 50 | power80 | `~1` | score | 0.122 | 0.952 | 0.785 | ok |
| SeqOneByOne:SPBR@0.2 | 200 | power80 | `~1` | score | 0.162 | 0.952 | 0.81 | ok |
| SeqOneByOne:SPBR@0.2 | 50 | power20 | `~1` | wald | 0.108 | 0.906 | 0.9 | ok |
| SeqOneByOne:SPBR@0.2 | 200 | power20 | `~1` | wald | 0.088 | 0.932 | 0.9 | ok |
| SeqOneByOne:SPBR@0.2 | 50 | power50 | `~1` | wald | 0.196 | 0.928 | 0.9 | ok |
| SeqOneByOne:SPBR@0.2 | 200 | power50 | `~1` | wald | 0.172 | 0.932 | 0.9 | ok |
| SeqOneByOne:SPBR@0.2 | 50 | power80 | `~1` | wald | 0.412 | 0.926 | 0.9 | ok |
| SeqOneByOne:SPBR@0.2 | 200 | power80 | `~1` | wald | 0.32 | 0.95 | 0.9 | ok |
| SeqOneByOne:Urn | 50 | power20 | `~.` | gradient | 0.206 | 0.92 | 0.9 | ok |
| SeqOneByOne:Urn | 200 | power20 | `~.` | gradient | 0.172 | 0.96 | 0.9 | ok |
| SeqOneByOne:Urn | 50 | power50 | `~.` | gradient | 0.522 | 0.938 | 0.9 | ok |
| SeqOneByOne:Urn | 200 | power50 | `~.` | gradient | 0.476 | 0.958 | 0.9 | ok |
| SeqOneByOne:Urn | 50 | power80 | `~.` | gradient | 0.77 | 0.942 | 0.9 | ok |
| SeqOneByOne:Urn | 200 | power80 | `~.` | gradient | 0.788 | 0.934 | 0.9 | ok |
| SeqOneByOne:Urn | 50 | power20 | `~.` | lik_ratio | 0.1 | 0.947 | 0.9 | ok |
| SeqOneByOne:Urn | 200 | power20 | `~.` | lik_ratio | 0.15 | 0.966 | 0.9 | ok |
| SeqOneByOne:Urn | 50 | power50 | `~.` | lik_ratio | 0.284 | 0.945 | 0.9 | ok |
| SeqOneByOne:Urn | 200 | power50 | `~.` | lik_ratio | 0.444 | 0.964 | 0.9 | ok |
| SeqOneByOne:Urn | 50 | power80 | `~.` | lik_ratio | 0.556 | 0.965 | 0.9 | ok |
| SeqOneByOne:Urn | 200 | power80 | `~.` | lik_ratio | 0.77 | 0.946 | 0.9 | ok |
| SeqOneByOne:Urn | 50 | power20 | `~.` | rand | 0.11 |  | 0.95 | ok |
| SeqOneByOne:Urn | 200 | power20 | `~.` | rand | 0.174 |  | 0.95 | ok |
| SeqOneByOne:Urn | 50 | power50 | `~.` | rand | 0.384 |  | 0.95 | ok |
| SeqOneByOne:Urn | 200 | power50 | `~.` | rand | 0.46 |  | 0.95 | ok |
| SeqOneByOne:Urn | 50 | power80 | `~.` | rand | 0.638 |  | 0.95 | ok |
| SeqOneByOne:Urn | 200 | power80 | `~.` | rand | 0.778 |  | 0.95 | ok |
| SeqOneByOne:Urn | 50 | power20 | `~.` | score | 0.11 | 0.952 | 0.9 | ok |
| SeqOneByOne:Urn | 200 | power20 | `~.` | score | 0.146 | 0.966 | 0.9 | ok |
| SeqOneByOne:Urn | 50 | power50 | `~.` | score | 0.284 | 0.953 | 0.9 | ok |
| SeqOneByOne:Urn | 200 | power50 | `~.` | score | 0.442 | 0.966 | 0.9 | ok |
| SeqOneByOne:Urn | 50 | power80 | `~.` | score | 0.548 | 0.963 | 0.9 | ok |
| SeqOneByOne:Urn | 200 | power80 | `~.` | score | 0.77 | 0.944 | 0.9 | ok |
| SeqOneByOne:Urn | 50 | power20 | `~.` | wald | 0.176 | 0.921 | 0.9 | ok |
| SeqOneByOne:Urn | 200 | power20 | `~.` | wald | 0.154 | 0.964 | 0.9 | ok |
| SeqOneByOne:Urn | 50 | power50 | `~.` | wald | 0.456 | 0.931 | 0.9 | ok |
| SeqOneByOne:Urn | 200 | power50 | `~.` | wald | 0.472 | 0.96 | 0.9 | ok |
| SeqOneByOne:Urn | 50 | power80 | `~.` | wald | 0.708 | 0.953 | 0.9 | ok |
| SeqOneByOne:Urn | 200 | power80 | `~.` | wald | 0.778 | 0.934 | 0.9 | ok |
| SeqOneByOne:Urn | 50 | power20 | `~1` | gradient | 0.266 | 0.822 | 0.77 | ok |
| SeqOneByOne:Urn | 200 | power20 | `~1` | gradient | 0.276 | 0.85 | 0.815 | ok |
| SeqOneByOne:Urn | 50 | power50 | `~1` | gradient | 0.482 | 0.84 | 0.815 | ok |
| SeqOneByOne:Urn | 200 | power50 | `~1` | gradient | 0.454 | 0.842 | 0.815 | ok |
| SeqOneByOne:Urn | 50 | power80 | `~1` | gradient | 0.706 | 0.82 | 0.765 | ok |
| SeqOneByOne:Urn | 200 | power80 | `~1` | gradient | 0.658 | 0.828 | 0.775 | ok |
| SeqOneByOne:Urn | 50 | power20 | `~1` | lik_ratio | 0.082 | 0.94 | 0.77 | ok |
| SeqOneByOne:Urn | 200 | power20 | `~1` | lik_ratio | 0.098 | 0.956 | 0.815 | ok |
| SeqOneByOne:Urn | 50 | power50 | `~1` | lik_ratio | 0.192 | 0.954 | 0.82 | ok |
| SeqOneByOne:Urn | 200 | power50 | `~1` | lik_ratio | 0.228 | 0.944 | 0.815 | ok |
| SeqOneByOne:Urn | 50 | power80 | `~1` | lik_ratio | 0.408 | 0.944 | 0.765 | ok |
| SeqOneByOne:Urn | 200 | power80 | `~1` | lik_ratio | 0.414 | 0.958 | 0.775 | ok |
| SeqOneByOne:Urn | 50 | power20 | `~1` | rand | 0.1 |  | 0.95 | ok |
| SeqOneByOne:Urn | 200 | power20 | `~1` | rand | 0.1 |  | 0.95 | ok |
| SeqOneByOne:Urn | 50 | power50 | `~1` | rand | 0.196 |  | 0.95 | ok |
| SeqOneByOne:Urn | 200 | power50 | `~1` | rand | 0.24 |  | 0.95 | ok |
| SeqOneByOne:Urn | 50 | power80 | `~1` | rand | 0.404 |  | 0.95 | ok |
| SeqOneByOne:Urn | 200 | power80 | `~1` | rand | 0.42 |  | 0.95 | ok |
| SeqOneByOne:Urn | 50 | power20 | `~1` | score | 0.08 | 0.954 | 0.765 | ok |
| SeqOneByOne:Urn | 200 | power20 | `~1` | score | 0.098 | 0.958 | 0.815 | ok |
| SeqOneByOne:Urn | 50 | power50 | `~1` | score | 0.178 | 0.964 | 0.82 | ok |
| SeqOneByOne:Urn | 200 | power50 | `~1` | score | 0.216 | 0.944 | 0.815 | ok |
| SeqOneByOne:Urn | 50 | power80 | `~1` | score | 0.38 | 0.964 | 0.77 | ok |
| SeqOneByOne:Urn | 200 | power80 | `~1` | score | 0.414 | 0.964 | 0.78 | ok |
| SeqOneByOne:Urn | 50 | power20 | `~1` | wald | 0.13 | 0.926 | 0.9 | ok |
| SeqOneByOne:Urn | 200 | power20 | `~1` | wald | 0.11 | 0.952 | 0.9 | ok |
| SeqOneByOne:Urn | 50 | power50 | `~1` | wald | 0.248 | 0.95 | 0.9 | ok |
| SeqOneByOne:Urn | 200 | power50 | `~1` | wald | 0.238 | 0.944 | 0.9 | ok |
| SeqOneByOne:Urn | 50 | power80 | `~1` | wald | 0.482 | 0.928 | 0.9 | ok |
| SeqOneByOne:Urn | 200 | power80 | `~1` | wald | 0.422 | 0.956 | 0.9 | ok |

Fit warnings: 662 cell(s) where a model-changing warning occurs in more than the summary's share of rows (see [Fit warnings](warnings.md)).

| design | n | effect | formula | procedure | model-changing (rows / replicates) |
|---|---|---|---|---|---|
| Fixed:Bernoulli | 50 | null | `~.` | gradient | boundary (581/1000) |
| Fixed:Bernoulli | 50 | power20 | `~.` | gradient | boundary (246/500) |
| Fixed:Bernoulli | 50 | power50 | `~.` | gradient | boundary (204/500) |
| Fixed:Bernoulli | 50 | power80 | `~.` | gradient | boundary (174/500) |
| Fixed:Bernoulli | 50 | null | `~.` | lik_ratio | boundary (581/1000) |
| Fixed:Bernoulli | 50 | power20 | `~.` | lik_ratio | boundary (246/500) |
| Fixed:Bernoulli | 50 | power50 | `~.` | lik_ratio | boundary (204/500) |
| Fixed:Bernoulli | 50 | power80 | `~.` | lik_ratio | boundary (174/500) |
| Fixed:Bernoulli | 50 | null | `~.` | rand | boundary (581/1000) |
| Fixed:Bernoulli | 50 | power20 | `~.` | rand | boundary (246/500) |
| Fixed:Bernoulli | 50 | power50 | `~.` | rand | boundary (204/500) |
| Fixed:Bernoulli | 50 | power80 | `~.` | rand | boundary (174/500) |
| Fixed:Bernoulli | 50 | null | `~.` | score | boundary (581/1000) |
| Fixed:Bernoulli | 50 | power20 | `~.` | score | boundary (246/500) |
| Fixed:Bernoulli | 50 | power50 | `~.` | score | boundary (204/500) |
| Fixed:Bernoulli | 50 | power80 | `~.` | score | boundary (174/500) |
| Fixed:Bernoulli | 50 | null | `~.` | wald | boundary (581/1000) |
| Fixed:Bernoulli | 50 | power20 | `~.` | wald | boundary (246/500) |
| Fixed:Bernoulli | 50 | power50 | `~.` | wald | boundary (204/500) |
| Fixed:Bernoulli | 50 | power80 | `~.` | wald | boundary (174/500) |
| Fixed:Bernoulli@0.2 | 50 | null | `~.` | gradient | boundary (648/1000) |
| Fixed:Bernoulli@0.2 | 50 | power20 | `~.` | gradient | boundary (285/500) |
| Fixed:Bernoulli@0.2 | 50 | power50 | `~.` | gradient | boundary (280/500) |
| Fixed:Bernoulli@0.2 | 50 | power80 | `~.` | gradient | boundary (253/500) |
| Fixed:Bernoulli@0.2 | 50 | null | `~.` | lik_ratio | boundary (648/1000) |
| Fixed:Bernoulli@0.2 | 50 | power20 | `~.` | lik_ratio | boundary (285/500) |
| Fixed:Bernoulli@0.2 | 50 | power50 | `~.` | lik_ratio | boundary (280/500) |
| Fixed:Bernoulli@0.2 | 50 | power80 | `~.` | lik_ratio | boundary (253/500) |
| Fixed:Bernoulli@0.2 | 50 | null | `~.` | rand | boundary (648/1000) |
| Fixed:Bernoulli@0.2 | 50 | power20 | `~.` | rand | boundary (285/500) |
| Fixed:Bernoulli@0.2 | 50 | power50 | `~.` | rand | boundary (280/500) |
| Fixed:Bernoulli@0.2 | 50 | power80 | `~.` | rand | boundary (253/500) |
| Fixed:Bernoulli@0.2 | 50 | null | `~.` | score | boundary (648/1000) |
| Fixed:Bernoulli@0.2 | 50 | power20 | `~.` | score | boundary (285/500) |
| Fixed:Bernoulli@0.2 | 50 | power50 | `~.` | score | boundary (280/500) |
| Fixed:Bernoulli@0.2 | 50 | power80 | `~.` | score | boundary (253/500) |
| Fixed:Bernoulli@0.2 | 50 | null | `~.` | wald | boundary (648/1000) |
| Fixed:Bernoulli@0.2 | 50 | power20 | `~.` | wald | boundary (285/500) |
| Fixed:Bernoulli@0.2 | 50 | power50 | `~.` | wald | boundary (280/500) |
| Fixed:Bernoulli@0.2 | 50 | power80 | `~.` | wald | boundary (253/500) |
| Fixed:Bernoulli@0.2 | 50 | null | `~1` | gradient | boundary (75/1000) |
| Fixed:Bernoulli@0.2 | 50 | null | `~1` | lik_ratio | boundary (75/1000) |
| Fixed:Bernoulli@0.2 | 50 | null | `~1` | rand | boundary (75/1000) |
| Fixed:Bernoulli@0.2 | 50 | null | `~1` | score | boundary (75/1000) |
| Fixed:Bernoulli@0.2 | 50 | null | `~1` | wald | boundary (75/1000) |
| Fixed:BinaryMatch | 50 | null | `~.` | gradient | boundary (588/1000) |
| Fixed:BinaryMatch | 50 | power20 | `~.` | gradient | boundary (247/500) |
| Fixed:BinaryMatch | 50 | power50 | `~.` | gradient | boundary (210/500) |
| Fixed:BinaryMatch | 50 | power80 | `~.` | gradient | boundary (154/500) |
| Fixed:BinaryMatch | 50 | null | `~.` | lik_ratio | boundary (588/1000) |
| Fixed:BinaryMatch | 50 | power20 | `~.` | lik_ratio | boundary (247/500) |
| Fixed:BinaryMatch | 50 | power50 | `~.` | lik_ratio | boundary (210/500) |
| Fixed:BinaryMatch | 50 | power80 | `~.` | lik_ratio | boundary (154/500) |
| Fixed:BinaryMatch | 50 | null | `~.` | rand | boundary (588/1000) |
| Fixed:BinaryMatch | 50 | power20 | `~.` | rand | boundary (247/500) |
| Fixed:BinaryMatch | 50 | power50 | `~.` | rand | boundary (210/500) |
| Fixed:BinaryMatch | 50 | power80 | `~.` | rand | boundary (154/500) |
| Fixed:BinaryMatch | 50 | null | `~.` | score | boundary (588/1000) |
| Fixed:BinaryMatch | 50 | power20 | `~.` | score | boundary (247/500) |
| Fixed:BinaryMatch | 50 | power50 | `~.` | score | boundary (210/500) |
| Fixed:BinaryMatch | 50 | power80 | `~.` | score | boundary (154/500) |
| Fixed:BinaryMatch | 50 | null | `~.` | wald | boundary (588/1000) |
| Fixed:BinaryMatch | 50 | power20 | `~.` | wald | boundary (247/500) |
| Fixed:BinaryMatch | 50 | power50 | `~.` | wald | boundary (210/500) |
| Fixed:BinaryMatch | 50 | power80 | `~.` | wald | boundary (154/500) |
| Fixed:Blocking | 50 | null | `~.` | gradient | boundary (592/1000) |
| Fixed:Blocking | 50 | power20 | `~.` | gradient | boundary (233/500) |
| Fixed:Blocking | 50 | power50 | `~.` | gradient | boundary (208/500) |
| Fixed:Blocking | 50 | power80 | `~.` | gradient | boundary (170/500) |
| Fixed:Blocking | 50 | null | `~.` | lik_ratio | boundary (592/1000) |
| Fixed:Blocking | 50 | power20 | `~.` | lik_ratio | boundary (233/500) |
| Fixed:Blocking | 50 | power50 | `~.` | lik_ratio | boundary (208/500) |
| Fixed:Blocking | 50 | power80 | `~.` | lik_ratio | boundary (170/500) |
| Fixed:Blocking | 50 | null | `~.` | rand | boundary (592/1000) |
| Fixed:Blocking | 50 | power20 | `~.` | rand | boundary (233/500) |
| Fixed:Blocking | 50 | power50 | `~.` | rand | boundary (208/500) |
| Fixed:Blocking | 50 | power80 | `~.` | rand | boundary (170/500) |
| Fixed:Blocking | 50 | null | `~.` | score | boundary (592/1000) |
| Fixed:Blocking | 50 | power20 | `~.` | score | boundary (233/500) |
| Fixed:Blocking | 50 | power50 | `~.` | score | boundary (208/500) |
| Fixed:Blocking | 50 | power80 | `~.` | score | boundary (170/500) |
| Fixed:Blocking | 50 | null | `~.` | wald | boundary (592/1000) |
| Fixed:Blocking | 50 | power20 | `~.` | wald | boundary (233/500) |
| Fixed:Blocking | 50 | power50 | `~.` | wald | boundary (208/500) |
| Fixed:Blocking | 50 | power80 | `~.` | wald | boundary (170/500) |
| Fixed:Blocking@0.2 | 50 | null | `~.` | gradient | boundary (625/1000) |
| Fixed:Blocking@0.2 | 50 | power20 | `~.` | gradient | boundary (277/500) |
| Fixed:Blocking@0.2 | 50 | power50 | `~.` | gradient | boundary (275/500) |
| Fixed:Blocking@0.2 | 50 | power80 | `~.` | gradient | boundary (252/500) |
| Fixed:Blocking@0.2 | 50 | null | `~.` | lik_ratio | boundary (625/1000) |
| Fixed:Blocking@0.2 | 50 | power20 | `~.` | lik_ratio | boundary (277/500) |
| Fixed:Blocking@0.2 | 50 | power50 | `~.` | lik_ratio | boundary (275/500) |
| Fixed:Blocking@0.2 | 50 | power80 | `~.` | lik_ratio | boundary (252/500) |
| Fixed:Blocking@0.2 | 50 | null | `~.` | rand | boundary (625/1000) |
| Fixed:Blocking@0.2 | 50 | power20 | `~.` | rand | boundary (277/500) |
| Fixed:Blocking@0.2 | 50 | power50 | `~.` | rand | boundary (275/500) |
| Fixed:Blocking@0.2 | 50 | power80 | `~.` | rand | boundary (252/500) |
| Fixed:Blocking@0.2 | 50 | null | `~.` | score | boundary (625/1000) |
| Fixed:Blocking@0.2 | 50 | power20 | `~.` | score | boundary (277/500) |
| Fixed:Blocking@0.2 | 50 | power50 | `~.` | score | boundary (275/500) |
| Fixed:Blocking@0.2 | 50 | power80 | `~.` | score | boundary (252/500) |
| Fixed:Blocking@0.2 | 50 | null | `~.` | wald | boundary (625/1000) |
| Fixed:Blocking@0.2 | 50 | power20 | `~.` | wald | boundary (277/500) |
| Fixed:Blocking@0.2 | 50 | power50 | `~.` | wald | boundary (275/500) |
| Fixed:Blocking@0.2 | 50 | power80 | `~.` | wald | boundary (252/500) |
| Fixed:Greedy | 50 | null | `~.` | gradient | boundary (591/1000) |
| Fixed:Greedy | 50 | power20 | `~.` | gradient | boundary (235/500) |
| Fixed:Greedy | 50 | power50 | `~.` | gradient | boundary (194/500) |
| Fixed:Greedy | 50 | power80 | `~.` | gradient | boundary (169/500) |
| Fixed:Greedy | 50 | null | `~.` | lik_ratio | boundary (591/1000) |
| Fixed:Greedy | 50 | power20 | `~.` | lik_ratio | boundary (235/500) |
| Fixed:Greedy | 50 | power50 | `~.` | lik_ratio | boundary (194/500) |
| Fixed:Greedy | 50 | power80 | `~.` | lik_ratio | boundary (169/500) |
| Fixed:Greedy | 50 | null | `~.` | rand | boundary (591/1000) |
| Fixed:Greedy | 50 | power20 | `~.` | rand | boundary (235/500) |
| Fixed:Greedy | 50 | power50 | `~.` | rand | boundary (194/500) |
| Fixed:Greedy | 50 | power80 | `~.` | rand | boundary (169/500) |
| Fixed:Greedy | 50 | null | `~.` | score | boundary (591/1000) |
| Fixed:Greedy | 50 | power20 | `~.` | score | boundary (235/500) |
| Fixed:Greedy | 50 | power50 | `~.` | score | boundary (194/500) |
| Fixed:Greedy | 50 | power80 | `~.` | score | boundary (169/500) |
| Fixed:Greedy | 50 | null | `~.` | wald | boundary (591/1000) |
| Fixed:Greedy | 50 | power20 | `~.` | wald | boundary (235/500) |
| Fixed:Greedy | 50 | power50 | `~.` | wald | boundary (194/500) |
| Fixed:Greedy | 50 | power80 | `~.` | wald | boundary (169/500) |
| Fixed:Greedy@0.2 | 50 | null | `~.` | gradient | boundary (621/1000) |
| Fixed:Greedy@0.2 | 50 | power20 | `~.` | gradient | boundary (296/500) |
| Fixed:Greedy@0.2 | 50 | power50 | `~.` | gradient | boundary (259/500) |
| Fixed:Greedy@0.2 | 50 | power80 | `~.` | gradient | boundary (240/500) |
| Fixed:Greedy@0.2 | 50 | null | `~.` | lik_ratio | boundary (621/1000) |
| Fixed:Greedy@0.2 | 50 | power20 | `~.` | lik_ratio | boundary (296/500) |
| Fixed:Greedy@0.2 | 50 | power50 | `~.` | lik_ratio | boundary (259/500) |
| Fixed:Greedy@0.2 | 50 | power80 | `~.` | lik_ratio | boundary (240/500) |
| Fixed:Greedy@0.2 | 50 | null | `~.` | rand | boundary (621/1000) |
| Fixed:Greedy@0.2 | 50 | power20 | `~.` | rand | boundary (296/500) |
| Fixed:Greedy@0.2 | 50 | power50 | `~.` | rand | boundary (259/500) |
| Fixed:Greedy@0.2 | 50 | power80 | `~.` | rand | boundary (240/500) |
| Fixed:Greedy@0.2 | 50 | null | `~.` | score | boundary (621/1000) |
| Fixed:Greedy@0.2 | 50 | power20 | `~.` | score | boundary (296/500) |
| Fixed:Greedy@0.2 | 50 | power50 | `~.` | score | boundary (259/500) |
| Fixed:Greedy@0.2 | 50 | power80 | `~.` | score | boundary (240/500) |
| Fixed:Greedy@0.2 | 50 | null | `~.` | wald | boundary (621/1000) |
| Fixed:Greedy@0.2 | 50 | power20 | `~.` | wald | boundary (296/500) |
| Fixed:Greedy@0.2 | 50 | power50 | `~.` | wald | boundary (259/500) |
| Fixed:Greedy@0.2 | 50 | power80 | `~.` | wald | boundary (240/500) |
| Fixed:GreedyDOptimal | 50 | null | `~.` | gradient | boundary (591/1000) |
| Fixed:GreedyDOptimal | 50 | power20 | `~.` | gradient | boundary (235/500) |
| Fixed:GreedyDOptimal | 50 | power50 | `~.` | gradient | boundary (194/500) |
| Fixed:GreedyDOptimal | 50 | power80 | `~.` | gradient | boundary (169/500) |
| Fixed:GreedyDOptimal | 50 | null | `~.` | lik_ratio | boundary (591/1000) |
| Fixed:GreedyDOptimal | 50 | power20 | `~.` | lik_ratio | boundary (235/500) |
| Fixed:GreedyDOptimal | 50 | power50 | `~.` | lik_ratio | boundary (194/500) |
| Fixed:GreedyDOptimal | 50 | power80 | `~.` | lik_ratio | boundary (169/500) |
| Fixed:GreedyDOptimal | 50 | null | `~.` | rand | boundary (591/1000) |
| Fixed:GreedyDOptimal | 50 | power20 | `~.` | rand | boundary (235/500) |
| Fixed:GreedyDOptimal | 50 | power50 | `~.` | rand | boundary (194/500) |
| Fixed:GreedyDOptimal | 50 | power80 | `~.` | rand | boundary (169/500) |
| Fixed:GreedyDOptimal | 50 | null | `~.` | score | boundary (591/1000) |
| Fixed:GreedyDOptimal | 50 | power20 | `~.` | score | boundary (235/500) |
| Fixed:GreedyDOptimal | 50 | power50 | `~.` | score | boundary (194/500) |
| Fixed:GreedyDOptimal | 50 | power80 | `~.` | score | boundary (169/500) |
| Fixed:GreedyDOptimal | 50 | null | `~.` | wald | boundary (591/1000) |
| Fixed:GreedyDOptimal | 50 | power20 | `~.` | wald | boundary (235/500) |
| Fixed:GreedyDOptimal | 50 | power50 | `~.` | wald | boundary (194/500) |
| Fixed:GreedyDOptimal | 50 | power80 | `~.` | wald | boundary (169/500) |
| Fixed:GreedyDOptimal@0.2 | 50 | null | `~.` | gradient | boundary (621/1000) |
| Fixed:GreedyDOptimal@0.2 | 50 | power20 | `~.` | gradient | boundary (296/500) |
| Fixed:GreedyDOptimal@0.2 | 50 | power50 | `~.` | gradient | boundary (259/500) |
| Fixed:GreedyDOptimal@0.2 | 50 | power80 | `~.` | gradient | boundary (240/500) |
| Fixed:GreedyDOptimal@0.2 | 50 | null | `~.` | lik_ratio | boundary (621/1000) |
| Fixed:GreedyDOptimal@0.2 | 50 | power20 | `~.` | lik_ratio | boundary (296/500) |
| Fixed:GreedyDOptimal@0.2 | 50 | power50 | `~.` | lik_ratio | boundary (259/500) |
| Fixed:GreedyDOptimal@0.2 | 50 | power80 | `~.` | lik_ratio | boundary (240/500) |
| Fixed:GreedyDOptimal@0.2 | 50 | null | `~.` | rand | boundary (621/1000) |
| Fixed:GreedyDOptimal@0.2 | 50 | power20 | `~.` | rand | boundary (296/500) |
| Fixed:GreedyDOptimal@0.2 | 50 | power50 | `~.` | rand | boundary (259/500) |
| Fixed:GreedyDOptimal@0.2 | 50 | power80 | `~.` | rand | boundary (240/500) |
| Fixed:GreedyDOptimal@0.2 | 50 | null | `~.` | score | boundary (621/1000) |
| Fixed:GreedyDOptimal@0.2 | 50 | power20 | `~.` | score | boundary (296/500) |
| Fixed:GreedyDOptimal@0.2 | 50 | power50 | `~.` | score | boundary (259/500) |
| Fixed:GreedyDOptimal@0.2 | 50 | power80 | `~.` | score | boundary (240/500) |
| Fixed:GreedyDOptimal@0.2 | 50 | null | `~.` | wald | boundary (621/1000) |
| Fixed:GreedyDOptimal@0.2 | 50 | power20 | `~.` | wald | boundary (296/500) |
| Fixed:GreedyDOptimal@0.2 | 50 | power50 | `~.` | wald | boundary (259/500) |
| Fixed:GreedyDOptimal@0.2 | 50 | power80 | `~.` | wald | boundary (240/500) |
| Fixed:iBCRD | 50 | null | `~.` | gradient | boundary (584/1000) |
| Fixed:iBCRD | 50 | power20 | `~.` | gradient | boundary (253/500) |
| Fixed:iBCRD | 50 | power50 | `~.` | gradient | boundary (210/500) |
| Fixed:iBCRD | 50 | power80 | `~.` | gradient | boundary (163/500) |
| Fixed:iBCRD | 50 | null | `~.` | lik_ratio | boundary (584/1000) |
| Fixed:iBCRD | 50 | power20 | `~.` | lik_ratio | boundary (253/500) |
| Fixed:iBCRD | 50 | power50 | `~.` | lik_ratio | boundary (210/500) |
| Fixed:iBCRD | 50 | power80 | `~.` | lik_ratio | boundary (163/500) |
| Fixed:iBCRD | 50 | null | `~.` | rand | boundary (584/1000) |
| Fixed:iBCRD | 50 | power20 | `~.` | rand | boundary (253/500) |
| Fixed:iBCRD | 50 | power50 | `~.` | rand | boundary (210/500) |
| Fixed:iBCRD | 50 | power80 | `~.` | rand | boundary (163/500) |
| Fixed:iBCRD | 50 | null | `~.` | score | boundary (584/1000) |
| Fixed:iBCRD | 50 | power20 | `~.` | score | boundary (253/500) |
| Fixed:iBCRD | 50 | power50 | `~.` | score | boundary (210/500) |
| Fixed:iBCRD | 50 | power80 | `~.` | score | boundary (163/500) |
| Fixed:iBCRD | 50 | null | `~.` | wald | boundary (584/1000) |
| Fixed:iBCRD | 50 | power20 | `~.` | wald | boundary (253/500) |
| Fixed:iBCRD | 50 | power50 | `~.` | wald | boundary (210/500) |
| Fixed:iBCRD | 50 | power80 | `~.` | wald | boundary (163/500) |
| Fixed:iBCRD@0.2 | 50 | null | `~.` | gradient | boundary (631/1000) |
| Fixed:iBCRD@0.2 | 50 | power20 | `~.` | gradient | boundary (300/500) |
| Fixed:iBCRD@0.2 | 50 | power50 | `~.` | gradient | boundary (274/500) |
| Fixed:iBCRD@0.2 | 50 | power80 | `~.` | gradient | boundary (261/500) |
| Fixed:iBCRD@0.2 | 50 | null | `~.` | lik_ratio | boundary (631/1000) |
| Fixed:iBCRD@0.2 | 50 | power20 | `~.` | lik_ratio | boundary (300/500) |
| Fixed:iBCRD@0.2 | 50 | power50 | `~.` | lik_ratio | boundary (274/500) |
| Fixed:iBCRD@0.2 | 50 | power80 | `~.` | lik_ratio | boundary (261/500) |
| Fixed:iBCRD@0.2 | 50 | null | `~.` | rand | boundary (631/1000) |
| Fixed:iBCRD@0.2 | 50 | power20 | `~.` | rand | boundary (300/500) |
| Fixed:iBCRD@0.2 | 50 | power50 | `~.` | rand | boundary (274/500) |
| Fixed:iBCRD@0.2 | 50 | power80 | `~.` | rand | boundary (261/500) |
| Fixed:iBCRD@0.2 | 50 | null | `~.` | score | boundary (631/1000) |
| Fixed:iBCRD@0.2 | 50 | power20 | `~.` | score | boundary (300/500) |
| Fixed:iBCRD@0.2 | 50 | power50 | `~.` | score | boundary (274/500) |
| Fixed:iBCRD@0.2 | 50 | power80 | `~.` | score | boundary (261/500) |
| Fixed:iBCRD@0.2 | 50 | null | `~.` | wald | boundary (631/1000) |
| Fixed:iBCRD@0.2 | 50 | power20 | `~.` | wald | boundary (300/500) |
| Fixed:iBCRD@0.2 | 50 | power50 | `~.` | wald | boundary (274/500) |
| Fixed:iBCRD@0.2 | 50 | power80 | `~.` | wald | boundary (261/500) |
| Fixed:MatchingGreedyPairSwitching | 50 | null | `~.` | gradient | boundary (561/1000) |
| Fixed:MatchingGreedyPairSwitching | 50 | power20 | `~.` | gradient | boundary (214/500) |
| Fixed:MatchingGreedyPairSwitching | 50 | power50 | `~.` | gradient | boundary (164/500) |
| Fixed:MatchingGreedyPairSwitching | 50 | power80 | `~.` | gradient | boundary (150/500) |
| Fixed:MatchingGreedyPairSwitching | 50 | null | `~.` | lik_ratio | boundary (561/1000) |
| Fixed:MatchingGreedyPairSwitching | 50 | power20 | `~.` | lik_ratio | boundary (214/500) |
| Fixed:MatchingGreedyPairSwitching | 50 | power50 | `~.` | lik_ratio | boundary (164/500) |
| Fixed:MatchingGreedyPairSwitching | 50 | power80 | `~.` | lik_ratio | boundary (150/500) |
| Fixed:MatchingGreedyPairSwitching | 50 | null | `~.` | rand | boundary (561/1000) |
| Fixed:MatchingGreedyPairSwitching | 50 | power20 | `~.` | rand | boundary (214/500) |
| Fixed:MatchingGreedyPairSwitching | 50 | power50 | `~.` | rand | boundary (164/500) |
| Fixed:MatchingGreedyPairSwitching | 50 | power80 | `~.` | rand | boundary (150/500) |
| Fixed:MatchingGreedyPairSwitching | 50 | null | `~.` | score | boundary (561/1000) |
| Fixed:MatchingGreedyPairSwitching | 50 | power20 | `~.` | score | boundary (214/500) |
| Fixed:MatchingGreedyPairSwitching | 50 | power50 | `~.` | score | boundary (164/500) |
| Fixed:MatchingGreedyPairSwitching | 50 | power80 | `~.` | score | boundary (150/500) |
| Fixed:MatchingGreedyPairSwitching | 50 | null | `~.` | wald | boundary (561/1000) |
| Fixed:MatchingGreedyPairSwitching | 50 | power20 | `~.` | wald | boundary (214/500) |
| Fixed:MatchingGreedyPairSwitching | 50 | power50 | `~.` | wald | boundary (164/500) |
| Fixed:MatchingGreedyPairSwitching | 50 | power80 | `~.` | wald | boundary (150/500) |
| Fixed:Optimal | 50 | null | `~.` | gradient | boundary (583/1000) |
| Fixed:Optimal | 50 | power20 | `~.` | gradient | boundary (238/500) |
| Fixed:Optimal | 50 | power50 | `~.` | gradient | boundary (201/500) |
| Fixed:Optimal | 50 | power80 | `~.` | gradient | boundary (174/500) |
| Fixed:Optimal | 50 | null | `~.` | lik_ratio | boundary (583/1000) |
| Fixed:Optimal | 50 | power20 | `~.` | lik_ratio | boundary (238/500) |
| Fixed:Optimal | 50 | power50 | `~.` | lik_ratio | boundary (201/500) |
| Fixed:Optimal | 50 | power80 | `~.` | lik_ratio | boundary (174/500) |
| Fixed:Optimal | 50 | null | `~.` | score | boundary (583/1000) |
| Fixed:Optimal | 50 | power20 | `~.` | score | boundary (238/500) |
| Fixed:Optimal | 50 | power50 | `~.` | score | boundary (201/500) |
| Fixed:Optimal | 50 | power80 | `~.` | score | boundary (174/500) |
| Fixed:Optimal | 50 | null | `~.` | wald | boundary (583/1000) |
| Fixed:Optimal | 50 | power20 | `~.` | wald | boundary (238/500) |
| Fixed:Optimal | 50 | power50 | `~.` | wald | boundary (201/500) |
| Fixed:Optimal | 50 | power80 | `~.` | wald | boundary (174/500) |
| Fixed:Optimal@0.2 | 50 | null | `~.` | gradient | boundary (619/1000) |
| Fixed:Optimal@0.2 | 50 | power20 | `~.` | gradient | boundary (296/500) |
| Fixed:Optimal@0.2 | 50 | power50 | `~.` | gradient | boundary (279/500) |
| Fixed:Optimal@0.2 | 50 | power80 | `~.` | gradient | boundary (265/500) |
| Fixed:Optimal@0.2 | 50 | null | `~.` | lik_ratio | boundary (619/1000) |
| Fixed:Optimal@0.2 | 50 | power20 | `~.` | lik_ratio | boundary (296/500) |
| Fixed:Optimal@0.2 | 50 | power50 | `~.` | lik_ratio | boundary (279/500) |
| Fixed:Optimal@0.2 | 50 | power80 | `~.` | lik_ratio | boundary (265/500) |
| Fixed:Optimal@0.2 | 50 | null | `~.` | score | boundary (619/1000) |
| Fixed:Optimal@0.2 | 50 | power20 | `~.` | score | boundary (296/500) |
| Fixed:Optimal@0.2 | 50 | power50 | `~.` | score | boundary (279/500) |
| Fixed:Optimal@0.2 | 50 | power80 | `~.` | score | boundary (265/500) |
| Fixed:Optimal@0.2 | 50 | null | `~.` | wald | boundary (619/1000) |
| Fixed:Optimal@0.2 | 50 | power20 | `~.` | wald | boundary (296/500) |
| Fixed:Optimal@0.2 | 50 | power50 | `~.` | wald | boundary (279/500) |
| Fixed:Optimal@0.2 | 50 | power80 | `~.` | wald | boundary (265/500) |
| Fixed:OptimalBlocks | 50 | null | `~.` | gradient | boundary (583/1000) |
| Fixed:OptimalBlocks | 50 | power20 | `~.` | gradient | boundary (244/500) |
| Fixed:OptimalBlocks | 50 | power50 | `~.` | gradient | boundary (228/500) |
| Fixed:OptimalBlocks | 50 | power80 | `~.` | gradient | boundary (176/500) |
| Fixed:OptimalBlocks | 50 | null | `~.` | lik_ratio | boundary (583/1000) |
| Fixed:OptimalBlocks | 50 | power20 | `~.` | lik_ratio | boundary (244/500) |
| Fixed:OptimalBlocks | 50 | power50 | `~.` | lik_ratio | boundary (228/500) |
| Fixed:OptimalBlocks | 50 | power80 | `~.` | lik_ratio | boundary (176/500) |
| Fixed:OptimalBlocks | 50 | null | `~.` | rand | boundary (583/1000) |
| Fixed:OptimalBlocks | 50 | power20 | `~.` | rand | boundary (244/500) |
| Fixed:OptimalBlocks | 50 | power50 | `~.` | rand | boundary (228/500) |
| Fixed:OptimalBlocks | 50 | power80 | `~.` | rand | boundary (176/500) |
| Fixed:OptimalBlocks | 50 | null | `~.` | score | boundary (583/1000) |
| Fixed:OptimalBlocks | 50 | power20 | `~.` | score | boundary (244/500) |
| Fixed:OptimalBlocks | 50 | power50 | `~.` | score | boundary (228/500) |
| Fixed:OptimalBlocks | 50 | power80 | `~.` | score | boundary (176/500) |
| Fixed:OptimalBlocks | 50 | null | `~.` | wald | boundary (583/1000) |
| Fixed:OptimalBlocks | 50 | power20 | `~.` | wald | boundary (244/500) |
| Fixed:OptimalBlocks | 50 | power50 | `~.` | wald | boundary (228/500) |
| Fixed:OptimalBlocks | 50 | power80 | `~.` | wald | boundary (176/500) |
| Fixed:OptimalBlocks@0.2 | 50 | null | `~.` | gradient | boundary (591/1000) |
| Fixed:OptimalBlocks@0.2 | 50 | power20 | `~.` | gradient | boundary (294/500) |
| Fixed:OptimalBlocks@0.2 | 50 | power50 | `~.` | gradient | boundary (283/500) |
| Fixed:OptimalBlocks@0.2 | 50 | power80 | `~.` | gradient | boundary (252/500) |
| Fixed:OptimalBlocks@0.2 | 50 | null | `~.` | lik_ratio | boundary (591/1000) |
| Fixed:OptimalBlocks@0.2 | 50 | power20 | `~.` | lik_ratio | boundary (294/500) |
| Fixed:OptimalBlocks@0.2 | 50 | power50 | `~.` | lik_ratio | boundary (283/500) |
| Fixed:OptimalBlocks@0.2 | 50 | power80 | `~.` | lik_ratio | boundary (252/500) |
| Fixed:OptimalBlocks@0.2 | 50 | null | `~.` | rand | boundary (591/1000) |
| Fixed:OptimalBlocks@0.2 | 50 | power20 | `~.` | rand | boundary (294/500) |
| Fixed:OptimalBlocks@0.2 | 50 | power50 | `~.` | rand | boundary (283/500) |
| Fixed:OptimalBlocks@0.2 | 50 | power80 | `~.` | rand | boundary (252/500) |
| Fixed:OptimalBlocks@0.2 | 50 | null | `~.` | score | boundary (591/1000) |
| Fixed:OptimalBlocks@0.2 | 50 | power20 | `~.` | score | boundary (294/500) |
| Fixed:OptimalBlocks@0.2 | 50 | power50 | `~.` | score | boundary (283/500) |
| Fixed:OptimalBlocks@0.2 | 50 | power80 | `~.` | score | boundary (252/500) |
| Fixed:OptimalBlocks@0.2 | 50 | null | `~.` | wald | boundary (591/1000) |
| Fixed:OptimalBlocks@0.2 | 50 | power20 | `~.` | wald | boundary (294/500) |
| Fixed:OptimalBlocks@0.2 | 50 | power50 | `~.` | wald | boundary (283/500) |
| Fixed:OptimalBlocks@0.2 | 50 | power80 | `~.` | wald | boundary (252/500) |
| Fixed:Rerandomization | 50 | null | `~.` | gradient | boundary (616/1000) |
| Fixed:Rerandomization | 50 | power20 | `~.` | gradient | boundary (227/500) |
| Fixed:Rerandomization | 50 | power50 | `~.` | gradient | boundary (210/500) |
| Fixed:Rerandomization | 50 | power80 | `~.` | gradient | boundary (179/500) |
| Fixed:Rerandomization | 50 | null | `~.` | lik_ratio | boundary (616/1000) |
| Fixed:Rerandomization | 50 | power20 | `~.` | lik_ratio | boundary (227/500) |
| Fixed:Rerandomization | 50 | power50 | `~.` | lik_ratio | boundary (210/500) |
| Fixed:Rerandomization | 50 | power80 | `~.` | lik_ratio | boundary (179/500) |
| Fixed:Rerandomization | 50 | null | `~.` | rand | boundary (616/1000) |
| Fixed:Rerandomization | 50 | power20 | `~.` | rand | boundary (227/500) |
| Fixed:Rerandomization | 50 | power50 | `~.` | rand | boundary (210/500) |
| Fixed:Rerandomization | 50 | power80 | `~.` | rand | boundary (179/500) |
| Fixed:Rerandomization | 50 | null | `~.` | score | boundary (616/1000) |
| Fixed:Rerandomization | 50 | power20 | `~.` | score | boundary (227/500) |
| Fixed:Rerandomization | 50 | power50 | `~.` | score | boundary (210/500) |
| Fixed:Rerandomization | 50 | power80 | `~.` | score | boundary (179/500) |
| Fixed:Rerandomization | 50 | null | `~.` | wald | boundary (616/1000) |
| Fixed:Rerandomization | 50 | power20 | `~.` | wald | boundary (227/500) |
| Fixed:Rerandomization | 50 | power50 | `~.` | wald | boundary (210/500) |
| Fixed:Rerandomization | 50 | power80 | `~.` | wald | boundary (179/500) |
| Fixed:Rerandomization@0.2 | 50 | null | `~.` | gradient | boundary (632/1000) |
| Fixed:Rerandomization@0.2 | 50 | power20 | `~.` | gradient | boundary (291/500) |
| Fixed:Rerandomization@0.2 | 50 | power50 | `~.` | gradient | boundary (270/500) |
| Fixed:Rerandomization@0.2 | 50 | power80 | `~.` | gradient | boundary (244/500) |
| Fixed:Rerandomization@0.2 | 50 | null | `~.` | lik_ratio | boundary (632/1000) |
| Fixed:Rerandomization@0.2 | 50 | power20 | `~.` | lik_ratio | boundary (291/500) |
| Fixed:Rerandomization@0.2 | 50 | power50 | `~.` | lik_ratio | boundary (270/500) |
| Fixed:Rerandomization@0.2 | 50 | power80 | `~.` | lik_ratio | boundary (244/500) |
| Fixed:Rerandomization@0.2 | 50 | null | `~.` | rand | boundary (632/1000) |
| Fixed:Rerandomization@0.2 | 50 | power20 | `~.` | rand | boundary (291/500) |
| Fixed:Rerandomization@0.2 | 50 | power50 | `~.` | rand | boundary (270/500) |
| Fixed:Rerandomization@0.2 | 50 | power80 | `~.` | rand | boundary (244/500) |
| Fixed:Rerandomization@0.2 | 50 | null | `~.` | score | boundary (632/1000) |
| Fixed:Rerandomization@0.2 | 50 | power20 | `~.` | score | boundary (291/500) |
| Fixed:Rerandomization@0.2 | 50 | power50 | `~.` | score | boundary (270/500) |
| Fixed:Rerandomization@0.2 | 50 | power80 | `~.` | score | boundary (244/500) |
| Fixed:Rerandomization@0.2 | 50 | null | `~.` | wald | boundary (632/1000) |
| Fixed:Rerandomization@0.2 | 50 | power20 | `~.` | wald | boundary (291/500) |
| Fixed:Rerandomization@0.2 | 50 | power50 | `~.` | wald | boundary (270/500) |
| Fixed:Rerandomization@0.2 | 50 | power80 | `~.` | wald | boundary (244/500) |
| SeqOneByOne:Atkinson | 50 | null | `~.` | gradient | boundary (593/1000) |
| SeqOneByOne:Atkinson | 50 | power20 | `~.` | gradient | boundary (247/500) |
| SeqOneByOne:Atkinson | 50 | power50 | `~.` | gradient | boundary (205/500) |
| SeqOneByOne:Atkinson | 50 | power80 | `~.` | gradient | boundary (176/500) |
| SeqOneByOne:Atkinson | 50 | null | `~.` | lik_ratio | boundary (593/1000) |
| SeqOneByOne:Atkinson | 50 | power20 | `~.` | lik_ratio | boundary (247/500) |
| SeqOneByOne:Atkinson | 50 | power50 | `~.` | lik_ratio | boundary (205/500) |
| SeqOneByOne:Atkinson | 50 | power80 | `~.` | lik_ratio | boundary (176/500) |
| SeqOneByOne:Atkinson | 50 | null | `~.` | rand | boundary (593/1000) |
| SeqOneByOne:Atkinson | 50 | power20 | `~.` | rand | boundary (247/500) |
| SeqOneByOne:Atkinson | 50 | power50 | `~.` | rand | boundary (205/500) |
| SeqOneByOne:Atkinson | 50 | power80 | `~.` | rand | boundary (176/500) |
| SeqOneByOne:Atkinson | 50 | null | `~.` | score | boundary (593/1000) |
| SeqOneByOne:Atkinson | 50 | power20 | `~.` | score | boundary (247/500) |
| SeqOneByOne:Atkinson | 50 | power50 | `~.` | score | boundary (205/500) |
| SeqOneByOne:Atkinson | 50 | power80 | `~.` | score | boundary (176/500) |
| SeqOneByOne:Atkinson | 50 | null | `~.` | wald | boundary (593/1000) |
| SeqOneByOne:Atkinson | 50 | power20 | `~.` | wald | boundary (247/500) |
| SeqOneByOne:Atkinson | 50 | power50 | `~.` | wald | boundary (205/500) |
| SeqOneByOne:Atkinson | 50 | power80 | `~.` | wald | boundary (176/500) |
| SeqOneByOne:Bernoulli | 50 | null | `~.` | gradient | boundary (591/1000) |
| SeqOneByOne:Bernoulli | 50 | power20 | `~.` | gradient | boundary (247/500) |
| SeqOneByOne:Bernoulli | 50 | power50 | `~.` | gradient | boundary (214/500) |
| SeqOneByOne:Bernoulli | 50 | power80 | `~.` | gradient | boundary (187/500) |
| SeqOneByOne:Bernoulli | 50 | null | `~.` | lik_ratio | boundary (591/1000) |
| SeqOneByOne:Bernoulli | 50 | power20 | `~.` | lik_ratio | boundary (247/500) |
| SeqOneByOne:Bernoulli | 50 | power50 | `~.` | lik_ratio | boundary (214/500) |
| SeqOneByOne:Bernoulli | 50 | power80 | `~.` | lik_ratio | boundary (187/500) |
| SeqOneByOne:Bernoulli | 50 | null | `~.` | rand | boundary (591/1000) |
| SeqOneByOne:Bernoulli | 50 | power20 | `~.` | rand | boundary (247/500) |
| SeqOneByOne:Bernoulli | 50 | power50 | `~.` | rand | boundary (214/500) |
| SeqOneByOne:Bernoulli | 50 | power80 | `~.` | rand | boundary (187/500) |
| SeqOneByOne:Bernoulli | 50 | null | `~.` | score | boundary (591/1000) |
| SeqOneByOne:Bernoulli | 50 | power20 | `~.` | score | boundary (247/500) |
| SeqOneByOne:Bernoulli | 50 | power50 | `~.` | score | boundary (214/500) |
| SeqOneByOne:Bernoulli | 50 | power80 | `~.` | score | boundary (187/500) |
| SeqOneByOne:Bernoulli | 50 | null | `~.` | wald | boundary (591/1000) |
| SeqOneByOne:Bernoulli | 50 | power20 | `~.` | wald | boundary (247/500) |
| SeqOneByOne:Bernoulli | 50 | power50 | `~.` | wald | boundary (214/500) |
| SeqOneByOne:Bernoulli | 50 | power80 | `~.` | wald | boundary (187/500) |
| SeqOneByOne:Bernoulli@0.2 | 50 | null | `~.` | gradient | boundary (625/1000) |
| SeqOneByOne:Bernoulli@0.2 | 50 | power20 | `~.` | gradient | boundary (285/500) |
| SeqOneByOne:Bernoulli@0.2 | 50 | power50 | `~.` | gradient | boundary (282/500) |
| SeqOneByOne:Bernoulli@0.2 | 50 | power80 | `~.` | gradient | boundary (273/500) |
| SeqOneByOne:Bernoulli@0.2 | 50 | null | `~.` | lik_ratio | boundary (625/1000) |
| SeqOneByOne:Bernoulli@0.2 | 50 | power20 | `~.` | lik_ratio | boundary (285/500) |
| SeqOneByOne:Bernoulli@0.2 | 50 | power50 | `~.` | lik_ratio | boundary (282/500) |
| SeqOneByOne:Bernoulli@0.2 | 50 | power80 | `~.` | lik_ratio | boundary (273/500) |
| SeqOneByOne:Bernoulli@0.2 | 50 | null | `~.` | rand | boundary (625/1000) |
| SeqOneByOne:Bernoulli@0.2 | 50 | power20 | `~.` | rand | boundary (285/500) |
| SeqOneByOne:Bernoulli@0.2 | 50 | power50 | `~.` | rand | boundary (282/500) |
| SeqOneByOne:Bernoulli@0.2 | 50 | power80 | `~.` | rand | boundary (273/500) |
| SeqOneByOne:Bernoulli@0.2 | 50 | null | `~.` | score | boundary (625/1000) |
| SeqOneByOne:Bernoulli@0.2 | 50 | power20 | `~.` | score | boundary (285/500) |
| SeqOneByOne:Bernoulli@0.2 | 50 | power50 | `~.` | score | boundary (282/500) |
| SeqOneByOne:Bernoulli@0.2 | 50 | power80 | `~.` | score | boundary (273/500) |
| SeqOneByOne:Bernoulli@0.2 | 50 | null | `~.` | wald | boundary (625/1000) |
| SeqOneByOne:Bernoulli@0.2 | 50 | power20 | `~.` | wald | boundary (285/500) |
| SeqOneByOne:Bernoulli@0.2 | 50 | power50 | `~.` | wald | boundary (282/500) |
| SeqOneByOne:Bernoulli@0.2 | 50 | power80 | `~.` | wald | boundary (273/500) |
| SeqOneByOne:Bernoulli@0.2 | 50 | null | `~1` | gradient | boundary (63/1000) |
| SeqOneByOne:Bernoulli@0.2 | 50 | null | `~1` | lik_ratio | boundary (63/1000) |
| SeqOneByOne:Bernoulli@0.2 | 50 | null | `~1` | rand | boundary (63/1000) |
| SeqOneByOne:Bernoulli@0.2 | 50 | null | `~1` | score | boundary (63/1000) |
| SeqOneByOne:Bernoulli@0.2 | 50 | null | `~1` | wald | boundary (63/1000) |
| SeqOneByOne:Efron | 50 | null | `~.` | gradient | boundary (591/1000) |
| SeqOneByOne:Efron | 50 | power20 | `~.` | gradient | boundary (247/500) |
| SeqOneByOne:Efron | 50 | power50 | `~.` | gradient | boundary (197/500) |
| SeqOneByOne:Efron | 50 | power80 | `~.` | gradient | boundary (176/500) |
| SeqOneByOne:Efron | 50 | null | `~.` | lik_ratio | boundary (591/1000) |
| SeqOneByOne:Efron | 50 | power20 | `~.` | lik_ratio | boundary (247/500) |
| SeqOneByOne:Efron | 50 | power50 | `~.` | lik_ratio | boundary (197/500) |
| SeqOneByOne:Efron | 50 | power80 | `~.` | lik_ratio | boundary (176/500) |
| SeqOneByOne:Efron | 50 | null | `~.` | rand | boundary (591/1000) |
| SeqOneByOne:Efron | 50 | power20 | `~.` | rand | boundary (247/500) |
| SeqOneByOne:Efron | 50 | power50 | `~.` | rand | boundary (197/500) |
| SeqOneByOne:Efron | 50 | power80 | `~.` | rand | boundary (176/500) |
| SeqOneByOne:Efron | 50 | null | `~.` | score | boundary (591/1000) |
| SeqOneByOne:Efron | 50 | power20 | `~.` | score | boundary (247/500) |
| SeqOneByOne:Efron | 50 | power50 | `~.` | score | boundary (197/500) |
| SeqOneByOne:Efron | 50 | power80 | `~.` | score | boundary (176/500) |
| SeqOneByOne:Efron | 50 | null | `~.` | wald | boundary (591/1000) |
| SeqOneByOne:Efron | 50 | power20 | `~.` | wald | boundary (247/500) |
| SeqOneByOne:Efron | 50 | power50 | `~.` | wald | boundary (197/500) |
| SeqOneByOne:Efron | 50 | power80 | `~.` | wald | boundary (176/500) |
| SeqOneByOne:iBCRD | 50 | null | `~.` | gradient | boundary (574/1000) |
| SeqOneByOne:iBCRD | 50 | power20 | `~.` | gradient | boundary (251/500) |
| SeqOneByOne:iBCRD | 50 | power50 | `~.` | gradient | boundary (211/500) |
| SeqOneByOne:iBCRD | 50 | power80 | `~.` | gradient | boundary (184/500) |
| SeqOneByOne:iBCRD | 50 | null | `~.` | lik_ratio | boundary (574/1000) |
| SeqOneByOne:iBCRD | 50 | power20 | `~.` | lik_ratio | boundary (251/500) |
| SeqOneByOne:iBCRD | 50 | power50 | `~.` | lik_ratio | boundary (211/500) |
| SeqOneByOne:iBCRD | 50 | power80 | `~.` | lik_ratio | boundary (184/500) |
| SeqOneByOne:iBCRD | 50 | null | `~.` | rand | boundary (574/1000) |
| SeqOneByOne:iBCRD | 50 | power20 | `~.` | rand | boundary (251/500) |
| SeqOneByOne:iBCRD | 50 | power50 | `~.` | rand | boundary (211/500) |
| SeqOneByOne:iBCRD | 50 | power80 | `~.` | rand | boundary (184/500) |
| SeqOneByOne:iBCRD | 50 | null | `~.` | score | boundary (574/1000) |
| SeqOneByOne:iBCRD | 50 | power20 | `~.` | score | boundary (251/500) |
| SeqOneByOne:iBCRD | 50 | power50 | `~.` | score | boundary (211/500) |
| SeqOneByOne:iBCRD | 50 | power80 | `~.` | score | boundary (184/500) |
| SeqOneByOne:iBCRD | 50 | null | `~.` | wald | boundary (574/1000) |
| SeqOneByOne:iBCRD | 50 | power20 | `~.` | wald | boundary (251/500) |
| SeqOneByOne:iBCRD | 50 | power50 | `~.` | wald | boundary (211/500) |
| SeqOneByOne:iBCRD | 50 | power80 | `~.` | wald | boundary (184/500) |
| SeqOneByOne:iBCRD@0.2 | 50 | null | `~.` | gradient | boundary (612/1000) |
| SeqOneByOne:iBCRD@0.2 | 50 | power20 | `~.` | gradient | boundary (295/500) |
| SeqOneByOne:iBCRD@0.2 | 50 | power50 | `~.` | gradient | boundary (282/500) |
| SeqOneByOne:iBCRD@0.2 | 50 | power80 | `~.` | gradient | boundary (264/500) |
| SeqOneByOne:iBCRD@0.2 | 50 | null | `~.` | lik_ratio | boundary (612/1000) |
| SeqOneByOne:iBCRD@0.2 | 50 | power20 | `~.` | lik_ratio | boundary (295/500) |
| SeqOneByOne:iBCRD@0.2 | 50 | power50 | `~.` | lik_ratio | boundary (282/500) |
| SeqOneByOne:iBCRD@0.2 | 50 | power80 | `~.` | lik_ratio | boundary (264/500) |
| SeqOneByOne:iBCRD@0.2 | 50 | null | `~.` | rand | boundary (612/1000) |
| SeqOneByOne:iBCRD@0.2 | 50 | power20 | `~.` | rand | boundary (295/500) |
| SeqOneByOne:iBCRD@0.2 | 50 | power50 | `~.` | rand | boundary (282/500) |
| SeqOneByOne:iBCRD@0.2 | 50 | power80 | `~.` | rand | boundary (264/500) |
| SeqOneByOne:iBCRD@0.2 | 50 | null | `~.` | score | boundary (612/1000) |
| SeqOneByOne:iBCRD@0.2 | 50 | power20 | `~.` | score | boundary (295/500) |
| SeqOneByOne:iBCRD@0.2 | 50 | power50 | `~.` | score | boundary (282/500) |
| SeqOneByOne:iBCRD@0.2 | 50 | power80 | `~.` | score | boundary (264/500) |
| SeqOneByOne:iBCRD@0.2 | 50 | null | `~.` | wald | boundary (612/1000) |
| SeqOneByOne:iBCRD@0.2 | 50 | power20 | `~.` | wald | boundary (295/500) |
| SeqOneByOne:iBCRD@0.2 | 50 | power50 | `~.` | wald | boundary (282/500) |
| SeqOneByOne:iBCRD@0.2 | 50 | power80 | `~.` | wald | boundary (264/500) |
| SeqOneByOne:KK14 | 50 | null | `~.` | gradient | boundary (622/1000) |
| SeqOneByOne:KK14 | 50 | power20 | `~.` | gradient | boundary (239/500) |
| SeqOneByOne:KK14 | 50 | power50 | `~.` | gradient | boundary (201/500) |
| SeqOneByOne:KK14 | 50 | power80 | `~.` | gradient | boundary (178/500) |
| SeqOneByOne:KK14 | 50 | null | `~.` | lik_ratio | boundary (622/1000) |
| SeqOneByOne:KK14 | 50 | power20 | `~.` | lik_ratio | boundary (239/500) |
| SeqOneByOne:KK14 | 50 | power50 | `~.` | lik_ratio | boundary (201/500) |
| SeqOneByOne:KK14 | 50 | power80 | `~.` | lik_ratio | boundary (178/500) |
| SeqOneByOne:KK14 | 50 | null | `~.` | rand | boundary (622/1000) |
| SeqOneByOne:KK14 | 50 | power20 | `~.` | rand | boundary (239/500) |
| SeqOneByOne:KK14 | 50 | power50 | `~.` | rand | boundary (201/500) |
| SeqOneByOne:KK14 | 50 | power80 | `~.` | rand | boundary (178/500) |
| SeqOneByOne:KK14 | 50 | null | `~.` | score | boundary (622/1000) |
| SeqOneByOne:KK14 | 50 | power20 | `~.` | score | boundary (239/500) |
| SeqOneByOne:KK14 | 50 | power50 | `~.` | score | boundary (201/500) |
| SeqOneByOne:KK14 | 50 | power80 | `~.` | score | boundary (178/500) |
| SeqOneByOne:KK14 | 50 | null | `~.` | wald | boundary (622/1000) |
| SeqOneByOne:KK14 | 50 | power20 | `~.` | wald | boundary (239/500) |
| SeqOneByOne:KK14 | 50 | power50 | `~.` | wald | boundary (201/500) |
| SeqOneByOne:KK14 | 50 | power80 | `~.` | wald | boundary (178/500) |
| SeqOneByOne:KK21 | 50 | null | `~.` | gradient | boundary (565/1000) |
| SeqOneByOne:KK21 | 50 | power20 | `~.` | gradient | boundary (253/500) |
| SeqOneByOne:KK21 | 50 | power50 | `~.` | gradient | boundary (200/500) |
| SeqOneByOne:KK21 | 50 | power80 | `~.` | gradient | boundary (174/500) |
| SeqOneByOne:KK21 | 50 | null | `~.` | lik_ratio | boundary (565/1000) |
| SeqOneByOne:KK21 | 50 | power20 | `~.` | lik_ratio | boundary (253/500) |
| SeqOneByOne:KK21 | 50 | power50 | `~.` | lik_ratio | boundary (200/500) |
| SeqOneByOne:KK21 | 50 | power80 | `~.` | lik_ratio | boundary (174/500) |
| SeqOneByOne:KK21 | 50 | null | `~.` | rand | boundary (565/1000) |
| SeqOneByOne:KK21 | 50 | power20 | `~.` | rand | boundary (253/500) |
| SeqOneByOne:KK21 | 50 | power50 | `~.` | rand | boundary (200/500) |
| SeqOneByOne:KK21 | 50 | power80 | `~.` | rand | boundary (174/500) |
| SeqOneByOne:KK21 | 50 | null | `~.` | score | boundary (565/1000) |
| SeqOneByOne:KK21 | 50 | power20 | `~.` | score | boundary (253/500) |
| SeqOneByOne:KK21 | 50 | power50 | `~.` | score | boundary (200/500) |
| SeqOneByOne:KK21 | 50 | power80 | `~.` | score | boundary (174/500) |
| SeqOneByOne:KK21 | 50 | null | `~.` | wald | boundary (565/1000) |
| SeqOneByOne:KK21 | 50 | power20 | `~.` | wald | boundary (253/500) |
| SeqOneByOne:KK21 | 50 | power50 | `~.` | wald | boundary (200/500) |
| SeqOneByOne:KK21 | 50 | power80 | `~.` | wald | boundary (174/500) |
| SeqOneByOne:KK21stepwise | 50 | null | `~.` | gradient | boundary (607/1000) |
| SeqOneByOne:KK21stepwise | 50 | power20 | `~.` | gradient | boundary (243/500) |
| SeqOneByOne:KK21stepwise | 50 | power50 | `~.` | gradient | boundary (201/500) |
| SeqOneByOne:KK21stepwise | 50 | power80 | `~.` | gradient | boundary (177/500) |
| SeqOneByOne:KK21stepwise | 50 | null | `~.` | lik_ratio | boundary (607/1000) |
| SeqOneByOne:KK21stepwise | 50 | power20 | `~.` | lik_ratio | boundary (243/500) |
| SeqOneByOne:KK21stepwise | 50 | power50 | `~.` | lik_ratio | boundary (201/500) |
| SeqOneByOne:KK21stepwise | 50 | power80 | `~.` | lik_ratio | boundary (177/500) |
| SeqOneByOne:KK21stepwise | 50 | null | `~.` | rand | boundary (607/1000) |
| SeqOneByOne:KK21stepwise | 50 | power20 | `~.` | rand | boundary (243/500) |
| SeqOneByOne:KK21stepwise | 50 | power50 | `~.` | rand | boundary (201/500) |
| SeqOneByOne:KK21stepwise | 50 | power80 | `~.` | rand | boundary (177/500) |
| SeqOneByOne:KK21stepwise | 50 | null | `~.` | score | boundary (607/1000) |
| SeqOneByOne:KK21stepwise | 50 | power20 | `~.` | score | boundary (243/500) |
| SeqOneByOne:KK21stepwise | 50 | power50 | `~.` | score | boundary (201/500) |
| SeqOneByOne:KK21stepwise | 50 | power80 | `~.` | score | boundary (177/500) |
| SeqOneByOne:KK21stepwise | 50 | null | `~.` | wald | boundary (607/1000) |
| SeqOneByOne:KK21stepwise | 50 | power20 | `~.` | wald | boundary (243/500) |
| SeqOneByOne:KK21stepwise | 50 | power50 | `~.` | wald | boundary (201/500) |
| SeqOneByOne:KK21stepwise | 50 | power80 | `~.` | wald | boundary (177/500) |
| SeqOneByOne:PocockSimon | 50 | null | `~.` | gradient | boundary (606/1000) |
| SeqOneByOne:PocockSimon | 50 | power20 | `~.` | gradient | boundary (245/500) |
| SeqOneByOne:PocockSimon | 50 | power50 | `~.` | gradient | boundary (199/500) |
| SeqOneByOne:PocockSimon | 50 | power80 | `~.` | gradient | boundary (164/500) |
| SeqOneByOne:PocockSimon | 50 | null | `~.` | lik_ratio | boundary (606/1000) |
| SeqOneByOne:PocockSimon | 50 | power20 | `~.` | lik_ratio | boundary (245/500) |
| SeqOneByOne:PocockSimon | 50 | power50 | `~.` | lik_ratio | boundary (199/500) |
| SeqOneByOne:PocockSimon | 50 | power80 | `~.` | lik_ratio | boundary (164/500) |
| SeqOneByOne:PocockSimon | 50 | null | `~.` | rand | boundary (606/1000) |
| SeqOneByOne:PocockSimon | 50 | power20 | `~.` | rand | boundary (245/500) |
| SeqOneByOne:PocockSimon | 50 | power50 | `~.` | rand | boundary (199/500) |
| SeqOneByOne:PocockSimon | 50 | power80 | `~.` | rand | boundary (164/500) |
| SeqOneByOne:PocockSimon | 50 | null | `~.` | score | boundary (606/1000) |
| SeqOneByOne:PocockSimon | 50 | power20 | `~.` | score | boundary (245/500) |
| SeqOneByOne:PocockSimon | 50 | power50 | `~.` | score | boundary (199/500) |
| SeqOneByOne:PocockSimon | 50 | power80 | `~.` | score | boundary (164/500) |
| SeqOneByOne:PocockSimon | 50 | null | `~.` | wald | boundary (606/1000) |
| SeqOneByOne:PocockSimon | 50 | power20 | `~.` | wald | boundary (245/500) |
| SeqOneByOne:PocockSimon | 50 | power50 | `~.` | wald | boundary (199/500) |
| SeqOneByOne:PocockSimon | 50 | power80 | `~.` | wald | boundary (164/500) |
| SeqOneByOne:RandomBlockSize | 50 | null | `~.` | gradient | boundary (608/1000) |
| SeqOneByOne:RandomBlockSize | 50 | power20 | `~.` | gradient | boundary (255/500) |
| SeqOneByOne:RandomBlockSize | 50 | power50 | `~.` | gradient | boundary (204/500) |
| SeqOneByOne:RandomBlockSize | 50 | power80 | `~.` | gradient | boundary (172/500) |
| SeqOneByOne:RandomBlockSize | 50 | null | `~.` | lik_ratio | boundary (608/1000) |
| SeqOneByOne:RandomBlockSize | 50 | power20 | `~.` | lik_ratio | boundary (255/500) |
| SeqOneByOne:RandomBlockSize | 50 | power50 | `~.` | lik_ratio | boundary (204/500) |
| SeqOneByOne:RandomBlockSize | 50 | power80 | `~.` | lik_ratio | boundary (172/500) |
| SeqOneByOne:RandomBlockSize | 50 | null | `~.` | rand | boundary (608/1000) |
| SeqOneByOne:RandomBlockSize | 50 | power20 | `~.` | rand | boundary (255/500) |
| SeqOneByOne:RandomBlockSize | 50 | power50 | `~.` | rand | boundary (204/500) |
| SeqOneByOne:RandomBlockSize | 50 | power80 | `~.` | rand | boundary (172/500) |
| SeqOneByOne:RandomBlockSize | 50 | null | `~.` | score | boundary (608/1000) |
| SeqOneByOne:RandomBlockSize | 50 | power20 | `~.` | score | boundary (255/500) |
| SeqOneByOne:RandomBlockSize | 50 | power50 | `~.` | score | boundary (204/500) |
| SeqOneByOne:RandomBlockSize | 50 | power80 | `~.` | score | boundary (172/500) |
| SeqOneByOne:RandomBlockSize | 50 | null | `~.` | wald | boundary (608/1000) |
| SeqOneByOne:RandomBlockSize | 50 | power20 | `~.` | wald | boundary (255/500) |
| SeqOneByOne:RandomBlockSize | 50 | power50 | `~.` | wald | boundary (204/500) |
| SeqOneByOne:RandomBlockSize | 50 | power80 | `~.` | wald | boundary (172/500) |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | null | `~.` | gradient | boundary (651/1000) |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | power20 | `~.` | gradient | boundary (287/500) |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | power50 | `~.` | gradient | boundary (280/500) |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | power80 | `~.` | gradient | boundary (261/500) |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | null | `~.` | lik_ratio | boundary (651/1000) |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | power20 | `~.` | lik_ratio | boundary (287/500) |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | power50 | `~.` | lik_ratio | boundary (280/500) |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | power80 | `~.` | lik_ratio | boundary (261/500) |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | null | `~.` | rand | boundary (651/1000) |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | power20 | `~.` | rand | boundary (287/500) |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | power50 | `~.` | rand | boundary (280/500) |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | power80 | `~.` | rand | boundary (261/500) |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | null | `~.` | score | boundary (651/1000) |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | power20 | `~.` | score | boundary (287/500) |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | power50 | `~.` | score | boundary (280/500) |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | power80 | `~.` | score | boundary (261/500) |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | null | `~.` | wald | boundary (651/1000) |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | power20 | `~.` | wald | boundary (287/500) |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | power50 | `~.` | wald | boundary (280/500) |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | power80 | `~.` | wald | boundary (261/500) |
| SeqOneByOne:SPBR | 50 | null | `~.` | gradient | boundary (587/1000) |
| SeqOneByOne:SPBR | 50 | power20 | `~.` | gradient | boundary (235/500) |
| SeqOneByOne:SPBR | 50 | power50 | `~.` | gradient | boundary (211/500) |
| SeqOneByOne:SPBR | 50 | power80 | `~.` | gradient | boundary (198/500) |
| SeqOneByOne:SPBR | 50 | null | `~.` | lik_ratio | boundary (587/1000) |
| SeqOneByOne:SPBR | 50 | power20 | `~.` | lik_ratio | boundary (235/500) |
| SeqOneByOne:SPBR | 50 | power50 | `~.` | lik_ratio | boundary (211/500) |
| SeqOneByOne:SPBR | 50 | power80 | `~.` | lik_ratio | boundary (198/500) |
| SeqOneByOne:SPBR | 50 | null | `~.` | rand | boundary (587/1000) |
| SeqOneByOne:SPBR | 50 | power20 | `~.` | rand | boundary (235/500) |
| SeqOneByOne:SPBR | 50 | power50 | `~.` | rand | boundary (211/500) |
| SeqOneByOne:SPBR | 50 | power80 | `~.` | rand | boundary (198/500) |
| SeqOneByOne:SPBR | 50 | null | `~.` | score | boundary (587/1000) |
| SeqOneByOne:SPBR | 50 | power20 | `~.` | score | boundary (235/500) |
| SeqOneByOne:SPBR | 50 | power50 | `~.` | score | boundary (211/500) |
| SeqOneByOne:SPBR | 50 | power80 | `~.` | score | boundary (198/500) |
| SeqOneByOne:SPBR | 50 | null | `~.` | wald | boundary (587/1000) |
| SeqOneByOne:SPBR | 50 | power20 | `~.` | wald | boundary (235/500) |
| SeqOneByOne:SPBR | 50 | power50 | `~.` | wald | boundary (211/500) |
| SeqOneByOne:SPBR | 50 | power80 | `~.` | wald | boundary (198/500) |
| SeqOneByOne:SPBR@0.2 | 50 | null | `~.` | gradient | boundary (635/1000) |
| SeqOneByOne:SPBR@0.2 | 50 | power20 | `~.` | gradient | boundary (298/500) |
| SeqOneByOne:SPBR@0.2 | 50 | power50 | `~.` | gradient | boundary (264/500) |
| SeqOneByOne:SPBR@0.2 | 50 | power80 | `~.` | gradient | boundary (246/500) |
| SeqOneByOne:SPBR@0.2 | 50 | null | `~.` | lik_ratio | boundary (635/1000) |
| SeqOneByOne:SPBR@0.2 | 50 | power20 | `~.` | lik_ratio | boundary (298/500) |
| SeqOneByOne:SPBR@0.2 | 50 | power50 | `~.` | lik_ratio | boundary (264/500) |
| SeqOneByOne:SPBR@0.2 | 50 | power80 | `~.` | lik_ratio | boundary (246/500) |
| SeqOneByOne:SPBR@0.2 | 50 | null | `~.` | rand | boundary (635/1000) |
| SeqOneByOne:SPBR@0.2 | 50 | power20 | `~.` | rand | boundary (298/500) |
| SeqOneByOne:SPBR@0.2 | 50 | power50 | `~.` | rand | boundary (264/500) |
| SeqOneByOne:SPBR@0.2 | 50 | power80 | `~.` | rand | boundary (246/500) |
| SeqOneByOne:SPBR@0.2 | 50 | null | `~.` | score | boundary (635/1000) |
| SeqOneByOne:SPBR@0.2 | 50 | power20 | `~.` | score | boundary (298/500) |
| SeqOneByOne:SPBR@0.2 | 50 | power50 | `~.` | score | boundary (264/500) |
| SeqOneByOne:SPBR@0.2 | 50 | power80 | `~.` | score | boundary (246/500) |
| SeqOneByOne:SPBR@0.2 | 50 | null | `~.` | wald | boundary (635/1000) |
| SeqOneByOne:SPBR@0.2 | 50 | power20 | `~.` | wald | boundary (298/500) |
| SeqOneByOne:SPBR@0.2 | 50 | power50 | `~.` | wald | boundary (264/500) |
| SeqOneByOne:SPBR@0.2 | 50 | power80 | `~.` | wald | boundary (246/500) |
| SeqOneByOne:Urn | 50 | null | `~.` | gradient | boundary (606/1000) |
| SeqOneByOne:Urn | 50 | power20 | `~.` | gradient | boundary (232/500) |
| SeqOneByOne:Urn | 50 | power50 | `~.` | gradient | boundary (206/500) |
| SeqOneByOne:Urn | 50 | power80 | `~.` | gradient | boundary (171/500) |
| SeqOneByOne:Urn | 50 | null | `~.` | lik_ratio | boundary (606/1000) |
| SeqOneByOne:Urn | 50 | power20 | `~.` | lik_ratio | boundary (232/500) |
| SeqOneByOne:Urn | 50 | power50 | `~.` | lik_ratio | boundary (206/500) |
| SeqOneByOne:Urn | 50 | power80 | `~.` | lik_ratio | boundary (171/500) |
| SeqOneByOne:Urn | 50 | null | `~.` | rand | boundary (606/1000) |
| SeqOneByOne:Urn | 50 | power20 | `~.` | rand | boundary (232/500) |
| SeqOneByOne:Urn | 50 | power50 | `~.` | rand | boundary (206/500) |
| SeqOneByOne:Urn | 50 | power80 | `~.` | rand | boundary (171/500) |
| SeqOneByOne:Urn | 50 | null | `~.` | score | boundary (606/1000) |
| SeqOneByOne:Urn | 50 | power20 | `~.` | score | boundary (232/500) |
| SeqOneByOne:Urn | 50 | power50 | `~.` | score | boundary (206/500) |
| SeqOneByOne:Urn | 50 | power80 | `~.` | score | boundary (171/500) |
| SeqOneByOne:Urn | 50 | null | `~.` | wald | boundary (606/1000) |
| SeqOneByOne:Urn | 50 | power20 | `~.` | wald | boundary (232/500) |
| SeqOneByOne:Urn | 50 | power50 | `~.` | wald | boundary (206/500) |
| SeqOneByOne:Urn | 50 | power80 | `~.` | wald | boundary (171/500) |

[← Campaign 2026-12-16-07f89a8a summary](README.md)
