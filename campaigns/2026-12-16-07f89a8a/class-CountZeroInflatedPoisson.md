[← Campaign 2026-12-16-07f89a8a summary](README.md)

# Class CountZeroInflatedPoisson

Part of the [Classes index](classes.md). Response type: count. Status: null effect complete, power effects not started. Verdict: **fail** (10 flagged test(s): 4 failing, 6 pending, 0 cleared).

<picture><source media="(prefers-color-scheme: dark)" srcset="figures/class-CountZeroInflatedPoisson-dark.png"><img alt="CountZeroInflatedPoisson convergence of the error with n" src="figures/class-CountZeroInflatedPoisson.png"></picture>

Convergence verdicts (worst over designs, formulas and effects; provisional until the class is complete):

| procedure | metric | verdict |
|---|---|---|
| estimator | bias | consistent |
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

Null effect: 978 cells (3 failing). Size, coverage and bias / SD against the level each is held to.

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
| Fixed:Optimal@0.2 | 200 | `~1` | gradient | 0.142 | 0.858 | -0.12 | 0.1 | 0.9 | **FAIL** |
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
| SeqOneByOne:Atkinson | 50 | `~1` | gradient | 0.147 | 0.853 | 0.036 | 0.1 | 0.9 | **FAIL** |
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

Fit warnings: 173 cell(s) where a model-changing warning occurs in more than the summary's share of rows (see [Fit warnings](warnings.md)).

| design | n | effect | formula | procedure | model-changing (rows / replicates) |
|---|---|---|---|---|---|
| Fixed:Bernoulli | 50 | null | `~.` | gradient | boundary (581/1000) |
| Fixed:Bernoulli | 50 | null | `~.` | lik_ratio | boundary (581/1000) |
| Fixed:Bernoulli | 50 | null | `~.` | rand | boundary (581/1000) |
| Fixed:Bernoulli | 50 | null | `~.` | score | boundary (581/1000) |
| Fixed:Bernoulli | 50 | null | `~.` | wald | boundary (581/1000) |
| Fixed:Bernoulli@0.2 | 50 | null | `~.` | gradient | boundary (648/1000) |
| Fixed:Bernoulli@0.2 | 50 | null | `~.` | lik_ratio | boundary (648/1000) |
| Fixed:Bernoulli@0.2 | 50 | null | `~.` | rand | boundary (648/1000) |
| Fixed:Bernoulli@0.2 | 50 | null | `~.` | score | boundary (648/1000) |
| Fixed:Bernoulli@0.2 | 50 | null | `~.` | wald | boundary (648/1000) |
| Fixed:Bernoulli@0.2 | 50 | null | `~1` | gradient | boundary (75/1000) |
| Fixed:Bernoulli@0.2 | 50 | null | `~1` | lik_ratio | boundary (75/1000) |
| Fixed:Bernoulli@0.2 | 50 | null | `~1` | rand | boundary (75/1000) |
| Fixed:Bernoulli@0.2 | 50 | null | `~1` | score | boundary (75/1000) |
| Fixed:Bernoulli@0.2 | 50 | null | `~1` | wald | boundary (75/1000) |
| Fixed:BinaryMatch | 50 | null | `~.` | gradient | boundary (588/1000) |
| Fixed:BinaryMatch | 50 | null | `~.` | lik_ratio | boundary (588/1000) |
| Fixed:BinaryMatch | 50 | null | `~.` | rand | boundary (588/1000) |
| Fixed:BinaryMatch | 50 | null | `~.` | score | boundary (588/1000) |
| Fixed:BinaryMatch | 50 | null | `~.` | wald | boundary (588/1000) |
| Fixed:Blocking | 50 | null | `~.` | gradient | boundary (592/1000) |
| Fixed:Blocking | 50 | null | `~.` | lik_ratio | boundary (592/1000) |
| Fixed:Blocking | 50 | null | `~.` | rand | boundary (592/1000) |
| Fixed:Blocking | 50 | null | `~.` | score | boundary (592/1000) |
| Fixed:Blocking | 50 | null | `~.` | wald | boundary (592/1000) |
| Fixed:Blocking@0.2 | 50 | null | `~.` | gradient | boundary (625/1000) |
| Fixed:Blocking@0.2 | 50 | null | `~.` | lik_ratio | boundary (625/1000) |
| Fixed:Blocking@0.2 | 50 | null | `~.` | rand | boundary (625/1000) |
| Fixed:Blocking@0.2 | 50 | null | `~.` | score | boundary (625/1000) |
| Fixed:Blocking@0.2 | 50 | null | `~.` | wald | boundary (625/1000) |
| Fixed:Greedy | 50 | null | `~.` | gradient | boundary (591/1000) |
| Fixed:Greedy | 50 | null | `~.` | lik_ratio | boundary (591/1000) |
| Fixed:Greedy | 50 | null | `~.` | rand | boundary (591/1000) |
| Fixed:Greedy | 50 | null | `~.` | score | boundary (591/1000) |
| Fixed:Greedy | 50 | null | `~.` | wald | boundary (591/1000) |
| Fixed:Greedy@0.2 | 50 | null | `~.` | gradient | boundary (621/1000) |
| Fixed:Greedy@0.2 | 50 | null | `~.` | lik_ratio | boundary (621/1000) |
| Fixed:Greedy@0.2 | 50 | null | `~.` | rand | boundary (621/1000) |
| Fixed:Greedy@0.2 | 50 | null | `~.` | score | boundary (621/1000) |
| Fixed:Greedy@0.2 | 50 | null | `~.` | wald | boundary (621/1000) |
| Fixed:GreedyDOptimal | 50 | null | `~.` | gradient | boundary (591/1000) |
| Fixed:GreedyDOptimal | 50 | null | `~.` | lik_ratio | boundary (591/1000) |
| Fixed:GreedyDOptimal | 50 | null | `~.` | rand | boundary (591/1000) |
| Fixed:GreedyDOptimal | 50 | null | `~.` | score | boundary (591/1000) |
| Fixed:GreedyDOptimal | 50 | null | `~.` | wald | boundary (591/1000) |
| Fixed:GreedyDOptimal@0.2 | 50 | null | `~.` | gradient | boundary (621/1000) |
| Fixed:GreedyDOptimal@0.2 | 50 | null | `~.` | lik_ratio | boundary (621/1000) |
| Fixed:GreedyDOptimal@0.2 | 50 | null | `~.` | rand | boundary (621/1000) |
| Fixed:GreedyDOptimal@0.2 | 50 | null | `~.` | score | boundary (621/1000) |
| Fixed:GreedyDOptimal@0.2 | 50 | null | `~.` | wald | boundary (621/1000) |
| Fixed:iBCRD | 50 | null | `~.` | gradient | boundary (584/1000) |
| Fixed:iBCRD | 50 | null | `~.` | lik_ratio | boundary (584/1000) |
| Fixed:iBCRD | 50 | null | `~.` | rand | boundary (584/1000) |
| Fixed:iBCRD | 50 | null | `~.` | score | boundary (584/1000) |
| Fixed:iBCRD | 50 | null | `~.` | wald | boundary (584/1000) |
| Fixed:iBCRD@0.2 | 50 | null | `~.` | gradient | boundary (631/1000) |
| Fixed:iBCRD@0.2 | 50 | null | `~.` | lik_ratio | boundary (631/1000) |
| Fixed:iBCRD@0.2 | 50 | null | `~.` | rand | boundary (631/1000) |
| Fixed:iBCRD@0.2 | 50 | null | `~.` | score | boundary (631/1000) |
| Fixed:iBCRD@0.2 | 50 | null | `~.` | wald | boundary (631/1000) |
| Fixed:MatchingGreedyPairSwitching | 50 | null | `~.` | gradient | boundary (561/1000) |
| Fixed:MatchingGreedyPairSwitching | 50 | null | `~.` | lik_ratio | boundary (561/1000) |
| Fixed:MatchingGreedyPairSwitching | 50 | null | `~.` | rand | boundary (561/1000) |
| Fixed:MatchingGreedyPairSwitching | 50 | null | `~.` | score | boundary (561/1000) |
| Fixed:MatchingGreedyPairSwitching | 50 | null | `~.` | wald | boundary (561/1000) |
| Fixed:Optimal | 50 | null | `~.` | gradient | boundary (583/1000) |
| Fixed:Optimal | 50 | null | `~.` | lik_ratio | boundary (583/1000) |
| Fixed:Optimal | 50 | null | `~.` | score | boundary (583/1000) |
| Fixed:Optimal | 50 | null | `~.` | wald | boundary (583/1000) |
| Fixed:Optimal@0.2 | 50 | null | `~.` | gradient | boundary (619/1000) |
| Fixed:Optimal@0.2 | 50 | null | `~.` | lik_ratio | boundary (619/1000) |
| Fixed:Optimal@0.2 | 50 | null | `~.` | score | boundary (619/1000) |
| Fixed:Optimal@0.2 | 50 | null | `~.` | wald | boundary (619/1000) |
| Fixed:OptimalBlocks | 50 | null | `~.` | gradient | boundary (583/1000) |
| Fixed:OptimalBlocks | 50 | null | `~.` | lik_ratio | boundary (583/1000) |
| Fixed:OptimalBlocks | 50 | null | `~.` | rand | boundary (583/1000) |
| Fixed:OptimalBlocks | 50 | null | `~.` | score | boundary (583/1000) |
| Fixed:OptimalBlocks | 50 | null | `~.` | wald | boundary (583/1000) |
| Fixed:OptimalBlocks@0.2 | 50 | null | `~.` | gradient | boundary (591/1000) |
| Fixed:OptimalBlocks@0.2 | 50 | null | `~.` | lik_ratio | boundary (591/1000) |
| Fixed:OptimalBlocks@0.2 | 50 | null | `~.` | rand | boundary (591/1000) |
| Fixed:OptimalBlocks@0.2 | 50 | null | `~.` | score | boundary (591/1000) |
| Fixed:OptimalBlocks@0.2 | 50 | null | `~.` | wald | boundary (591/1000) |
| Fixed:Rerandomization | 50 | null | `~.` | gradient | boundary (616/1000) |
| Fixed:Rerandomization | 50 | null | `~.` | lik_ratio | boundary (616/1000) |
| Fixed:Rerandomization | 50 | null | `~.` | rand | boundary (616/1000) |
| Fixed:Rerandomization | 50 | null | `~.` | score | boundary (616/1000) |
| Fixed:Rerandomization | 50 | null | `~.` | wald | boundary (616/1000) |
| Fixed:Rerandomization@0.2 | 50 | null | `~.` | gradient | boundary (632/1000) |
| Fixed:Rerandomization@0.2 | 50 | null | `~.` | lik_ratio | boundary (632/1000) |
| Fixed:Rerandomization@0.2 | 50 | null | `~.` | rand | boundary (632/1000) |
| Fixed:Rerandomization@0.2 | 50 | null | `~.` | score | boundary (632/1000) |
| Fixed:Rerandomization@0.2 | 50 | null | `~.` | wald | boundary (632/1000) |
| SeqOneByOne:Atkinson | 50 | null | `~.` | gradient | boundary (593/1000) |
| SeqOneByOne:Atkinson | 50 | null | `~.` | lik_ratio | boundary (593/1000) |
| SeqOneByOne:Atkinson | 50 | null | `~.` | rand | boundary (593/1000) |
| SeqOneByOne:Atkinson | 50 | null | `~.` | score | boundary (593/1000) |
| SeqOneByOne:Atkinson | 50 | null | `~.` | wald | boundary (593/1000) |
| SeqOneByOne:Bernoulli | 50 | null | `~.` | gradient | boundary (591/1000) |
| SeqOneByOne:Bernoulli | 50 | null | `~.` | lik_ratio | boundary (591/1000) |
| SeqOneByOne:Bernoulli | 50 | null | `~.` | rand | boundary (591/1000) |
| SeqOneByOne:Bernoulli | 50 | null | `~.` | score | boundary (591/1000) |
| SeqOneByOne:Bernoulli | 50 | null | `~.` | wald | boundary (591/1000) |
| SeqOneByOne:Bernoulli@0.2 | 50 | null | `~.` | gradient | boundary (625/1000) |
| SeqOneByOne:Bernoulli@0.2 | 50 | null | `~.` | lik_ratio | boundary (625/1000) |
| SeqOneByOne:Bernoulli@0.2 | 50 | null | `~.` | rand | boundary (625/1000) |
| SeqOneByOne:Bernoulli@0.2 | 50 | null | `~.` | score | boundary (625/1000) |
| SeqOneByOne:Bernoulli@0.2 | 50 | null | `~.` | wald | boundary (625/1000) |
| SeqOneByOne:Bernoulli@0.2 | 50 | null | `~1` | gradient | boundary (63/1000) |
| SeqOneByOne:Bernoulli@0.2 | 50 | null | `~1` | lik_ratio | boundary (63/1000) |
| SeqOneByOne:Bernoulli@0.2 | 50 | null | `~1` | rand | boundary (63/1000) |
| SeqOneByOne:Bernoulli@0.2 | 50 | null | `~1` | score | boundary (63/1000) |
| SeqOneByOne:Bernoulli@0.2 | 50 | null | `~1` | wald | boundary (63/1000) |
| SeqOneByOne:Efron | 50 | null | `~.` | gradient | boundary (591/1000) |
| SeqOneByOne:Efron | 50 | null | `~.` | lik_ratio | boundary (591/1000) |
| SeqOneByOne:Efron | 50 | null | `~.` | rand | boundary (591/1000) |
| SeqOneByOne:Efron | 50 | null | `~.` | score | boundary (591/1000) |
| SeqOneByOne:Efron | 50 | null | `~.` | wald | boundary (591/1000) |
| SeqOneByOne:iBCRD | 50 | null | `~.` | gradient | boundary (574/1000) |
| SeqOneByOne:iBCRD | 50 | null | `~.` | lik_ratio | boundary (574/1000) |
| SeqOneByOne:iBCRD | 50 | null | `~.` | rand | boundary (574/1000) |
| SeqOneByOne:iBCRD | 50 | null | `~.` | score | boundary (574/1000) |
| SeqOneByOne:iBCRD | 50 | null | `~.` | wald | boundary (574/1000) |
| SeqOneByOne:iBCRD@0.2 | 50 | null | `~.` | gradient | boundary (612/1000) |
| SeqOneByOne:iBCRD@0.2 | 50 | null | `~.` | lik_ratio | boundary (612/1000) |
| SeqOneByOne:iBCRD@0.2 | 50 | null | `~.` | rand | boundary (612/1000) |
| SeqOneByOne:iBCRD@0.2 | 50 | null | `~.` | score | boundary (612/1000) |
| SeqOneByOne:iBCRD@0.2 | 50 | null | `~.` | wald | boundary (612/1000) |
| SeqOneByOne:KK14 | 50 | null | `~.` | gradient | boundary (622/1000) |
| SeqOneByOne:KK14 | 50 | null | `~.` | lik_ratio | boundary (622/1000) |
| SeqOneByOne:KK14 | 50 | null | `~.` | rand | boundary (622/1000) |
| SeqOneByOne:KK14 | 50 | null | `~.` | score | boundary (622/1000) |
| SeqOneByOne:KK14 | 50 | null | `~.` | wald | boundary (622/1000) |
| SeqOneByOne:KK21 | 50 | null | `~.` | gradient | boundary (565/1000) |
| SeqOneByOne:KK21 | 50 | null | `~.` | lik_ratio | boundary (565/1000) |
| SeqOneByOne:KK21 | 50 | null | `~.` | rand | boundary (565/1000) |
| SeqOneByOne:KK21 | 50 | null | `~.` | score | boundary (565/1000) |
| SeqOneByOne:KK21 | 50 | null | `~.` | wald | boundary (565/1000) |
| SeqOneByOne:KK21stepwise | 50 | null | `~.` | gradient | boundary (607/1000) |
| SeqOneByOne:KK21stepwise | 50 | null | `~.` | lik_ratio | boundary (607/1000) |
| SeqOneByOne:KK21stepwise | 50 | null | `~.` | rand | boundary (607/1000) |
| SeqOneByOne:KK21stepwise | 50 | null | `~.` | score | boundary (607/1000) |
| SeqOneByOne:KK21stepwise | 50 | null | `~.` | wald | boundary (607/1000) |
| SeqOneByOne:PocockSimon | 50 | null | `~.` | gradient | boundary (606/1000) |
| SeqOneByOne:PocockSimon | 50 | null | `~.` | lik_ratio | boundary (606/1000) |
| SeqOneByOne:PocockSimon | 50 | null | `~.` | rand | boundary (606/1000) |
| SeqOneByOne:PocockSimon | 50 | null | `~.` | score | boundary (606/1000) |
| SeqOneByOne:PocockSimon | 50 | null | `~.` | wald | boundary (606/1000) |
| SeqOneByOne:RandomBlockSize | 50 | null | `~.` | gradient | boundary (608/1000) |
| SeqOneByOne:RandomBlockSize | 50 | null | `~.` | lik_ratio | boundary (608/1000) |
| SeqOneByOne:RandomBlockSize | 50 | null | `~.` | rand | boundary (608/1000) |
| SeqOneByOne:RandomBlockSize | 50 | null | `~.` | score | boundary (608/1000) |
| SeqOneByOne:RandomBlockSize | 50 | null | `~.` | wald | boundary (608/1000) |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | null | `~.` | gradient | boundary (651/1000) |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | null | `~.` | lik_ratio | boundary (651/1000) |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | null | `~.` | rand | boundary (651/1000) |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | null | `~.` | score | boundary (651/1000) |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | null | `~.` | wald | boundary (651/1000) |
| SeqOneByOne:SPBR | 50 | null | `~.` | gradient | boundary (587/1000) |
| SeqOneByOne:SPBR | 50 | null | `~.` | lik_ratio | boundary (587/1000) |
| SeqOneByOne:SPBR | 50 | null | `~.` | rand | boundary (587/1000) |
| SeqOneByOne:SPBR | 50 | null | `~.` | score | boundary (587/1000) |
| SeqOneByOne:SPBR | 50 | null | `~.` | wald | boundary (587/1000) |
| SeqOneByOne:SPBR@0.2 | 50 | null | `~.` | gradient | boundary (635/1000) |
| SeqOneByOne:SPBR@0.2 | 50 | null | `~.` | lik_ratio | boundary (635/1000) |
| SeqOneByOne:SPBR@0.2 | 50 | null | `~.` | rand | boundary (635/1000) |
| SeqOneByOne:SPBR@0.2 | 50 | null | `~.` | score | boundary (635/1000) |
| SeqOneByOne:SPBR@0.2 | 50 | null | `~.` | wald | boundary (635/1000) |
| SeqOneByOne:Urn | 50 | null | `~.` | gradient | boundary (606/1000) |
| SeqOneByOne:Urn | 50 | null | `~.` | lik_ratio | boundary (606/1000) |
| SeqOneByOne:Urn | 50 | null | `~.` | rand | boundary (606/1000) |
| SeqOneByOne:Urn | 50 | null | `~.` | score | boundary (606/1000) |
| SeqOneByOne:Urn | 50 | null | `~.` | wald | boundary (606/1000) |

[← Campaign 2026-12-16-07f89a8a summary](README.md)
