[← Campaign 2026-12-16-07f89a8a summary](README.md)

# Class CountHurdlePoisson

Part of the [Classes index](classes.md). Response type: count. Status: null effect complete, power effects not started. Verdict: **pass so far**.

<picture><source media="(prefers-color-scheme: dark)" srcset="figures/class-CountHurdlePoisson-dark.png"><img alt="CountHurdlePoisson convergence of the error with n" src="figures/class-CountHurdlePoisson.png"></picture>

Convergence verdicts (worst over designs, formulas and effects; provisional until the class is complete):

| procedure | metric | verdict |
|---|---|---|
| estimator | bias | faster |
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
| Fixed:Bernoulli | 50 | `~.` | gradient | 0.052 | 0.943 | 0.064 | 0.1 | 0.9 | ok |
| Fixed:Bernoulli | 200 | `~.` | gradient | 0.048 | 0.952 | -0.0083 | 0.0625 | 0.938 | ok |
| Fixed:Bernoulli | 1000 | `~.` | gradient | 0.052 | 0.948 | -0.051 | 0.0525 | 0.948 | ok |
| Fixed:Bernoulli | 50 | `~.` | lik_ratio | 0.049 | 0.947 | 0.064 | 0.1 | 0.9 | ok |
| Fixed:Bernoulli | 200 | `~.` | lik_ratio | 0.048 | 0.952 | -0.0083 | 0.0625 | 0.938 | ok |
| Fixed:Bernoulli | 1000 | `~.` | lik_ratio | 0.052 | 0.948 | -0.051 | 0.0525 | 0.948 | ok |
| Fixed:Bernoulli | 50 | `~.` | rand | 0.051 |  | 0.064 | 0.05 | 0.95 | ok |
| Fixed:Bernoulli | 200 | `~.` | rand | 0.047 |  | -0.0083 | 0.05 | 0.95 | ok |
| Fixed:Bernoulli | 1000 | `~.` | rand | 0.049 |  | -0.051 | 0.05 | 0.95 | ok |
| Fixed:Bernoulli | 50 | `~.` | score | 0.048 | 0.952 | 0.064 | 0.1 | 0.9 | ok |
| Fixed:Bernoulli | 200 | `~.` | score | 0.048 | 0.952 | -0.0083 | 0.0625 | 0.938 | ok |
| Fixed:Bernoulli | 1000 | `~.` | score | 0.052 | 0.948 | -0.051 | 0.0525 | 0.948 | ok |
| Fixed:Bernoulli | 50 | `~.` | wald | 0.057 | 0.943 | 0.064 | 0.1 | 0.9 | ok |
| Fixed:Bernoulli | 200 | `~.` | wald | 0.047 | 0.953 | -0.0083 | 0.0625 | 0.938 | ok |
| Fixed:Bernoulli | 1000 | `~.` | wald | 0.051 | 0.949 | -0.051 | 0.0525 | 0.948 | ok |
| Fixed:Bernoulli | 50 | `~1` | gradient | 0.049 | 0.945 | 0.043 | 0.205 | 0.795 | ok |
| Fixed:Bernoulli | 200 | `~1` | gradient | 0.06 | 0.94 | -0.013 | 0.21 | 0.79 | ok |
| Fixed:Bernoulli | 1000 | `~1` | gradient | 0.057 | 0.943 | -0.0089 | 0.21 | 0.79 | ok |
| Fixed:Bernoulli | 50 | `~1` | lik_ratio | 0.046 | 0.951 | 0.043 | 0.205 | 0.795 | ok |
| Fixed:Bernoulli | 200 | `~1` | lik_ratio | 0.059 | 0.941 | -0.013 | 0.21 | 0.79 | ok |
| Fixed:Bernoulli | 1000 | `~1` | lik_ratio | 0.057 | 0.943 | -0.0089 | 0.21 | 0.79 | ok |
| Fixed:Bernoulli | 50 | `~1` | rand | 0.049 |  | 0.043 | 0.05 | 0.95 | ok |
| Fixed:Bernoulli | 200 | `~1` | rand | 0.06 |  | -0.013 | 0.05 | 0.95 | ok |
| Fixed:Bernoulli | 1000 | `~1` | rand | 0.06 |  | -0.0089 | 0.05 | 0.95 | ok |
| Fixed:Bernoulli | 50 | `~1` | score | 0.044 | 0.956 | 0.043 | 0.2 | 0.8 | ok |
| Fixed:Bernoulli | 200 | `~1` | score | 0.058 | 0.942 | -0.013 | 0.21 | 0.79 | ok |
| Fixed:Bernoulli | 1000 | `~1` | score | 0.057 | 0.943 | -0.0089 | 0.21 | 0.79 | ok |
| Fixed:Bernoulli | 50 | `~1` | wald | 0.061 | 0.939 | 0.043 | 0.1 | 0.9 | ok |
| Fixed:Bernoulli | 200 | `~1` | wald | 0.059 | 0.941 | -0.013 | 0.0625 | 0.938 | ok |
| Fixed:Bernoulli | 1000 | `~1` | wald | 0.057 | 0.943 | -0.0089 | 0.0525 | 0.948 | ok |
| Fixed:Bernoulli@0.2 | 50 | `~.` | gradient | 0.0521 | 0.9 | -0.085 | 0.1 | 0.9 | ok |
| Fixed:Bernoulli@0.2 | 200 | `~.` | gradient | 0.055 | 0.946 | -0.039 | 0.0625 | 0.938 | ok |
| Fixed:Bernoulli@0.2 | 1000 | `~.` | gradient | 0.045 | 0.955 | -0.0039 | 0.0525 | 0.948 | ok |
| Fixed:Bernoulli@0.2 | 50 | `~.` | lik_ratio | 0.0481 | 0.904 | -0.085 | 0.1 | 0.9 | ok |
| Fixed:Bernoulli@0.2 | 200 | `~.` | lik_ratio | 0.053 | 0.947 | -0.039 | 0.0625 | 0.938 | ok |
| Fixed:Bernoulli@0.2 | 1000 | `~.` | lik_ratio | 0.045 | 0.955 | -0.0039 | 0.0525 | 0.948 | ok |
| Fixed:Bernoulli@0.2 | 50 | `~.` | rand | 0.057 |  | -0.085 | 0.05 | 0.95 | ok |
| Fixed:Bernoulli@0.2 | 200 | `~.` | rand | 0.06 |  | -0.039 | 0.05 | 0.95 | ok |
| Fixed:Bernoulli@0.2 | 1000 | `~.` | rand | 0.043 |  | -0.0039 | 0.05 | 0.95 | ok |
| Fixed:Bernoulli@0.2 | 50 | `~.` | score | 0.0401 | 0.924 | -0.085 | 0.1 | 0.9 | ok |
| Fixed:Bernoulli@0.2 | 200 | `~.` | score | 0.051 | 0.949 | -0.039 | 0.0625 | 0.938 | ok |
| Fixed:Bernoulli@0.2 | 1000 | `~.` | score | 0.042 | 0.958 | -0.0039 | 0.0525 | 0.948 | ok |
| Fixed:Bernoulli@0.2 | 50 | `~.` | wald | 0.0691 | 0.931 | -0.085 | 0.1 | 0.9 | ok |
| Fixed:Bernoulli@0.2 | 200 | `~.` | wald | 0.064 | 0.936 | -0.039 | 0.0625 | 0.938 | ok |
| Fixed:Bernoulli@0.2 | 1000 | `~.` | wald | 0.041 | 0.959 | -0.0039 | 0.0525 | 0.948 | ok |
| Fixed:Bernoulli@0.2 | 50 | `~1` | gradient | 0.0721 | 0.916 | -0.15 | 0.205 | 0.795 | ok |
| Fixed:Bernoulli@0.2 | 200 | `~1` | gradient | 0.049 | 0.954 | -0.017 | 0.215 | 0.785 | ok |
| Fixed:Bernoulli@0.2 | 1000 | `~1` | gradient | 0.048 | 0.952 | -0.026 | 0.195 | 0.805 | ok |
| Fixed:Bernoulli@0.2 | 50 | `~1` | lik_ratio | 0.0571 | 0.921 | -0.15 | 0.205 | 0.795 | ok |
| Fixed:Bernoulli@0.2 | 200 | `~1` | lik_ratio | 0.047 | 0.954 | -0.017 | 0.21 | 0.79 | ok |
| Fixed:Bernoulli@0.2 | 1000 | `~1` | lik_ratio | 0.048 | 0.952 | -0.026 | 0.2 | 0.8 | ok |
| Fixed:Bernoulli@0.2 | 50 | `~1` | rand | 0.039 |  | -0.15 | 0.05 | 0.95 | ok |
| Fixed:Bernoulli@0.2 | 200 | `~1` | rand | 0.057 |  | -0.017 | 0.05 | 0.95 | ok |
| Fixed:Bernoulli@0.2 | 1000 | `~1` | rand | 0.039 |  | -0.026 | 0.05 | 0.95 | ok |
| Fixed:Bernoulli@0.2 | 50 | `~1` | score | 0.036 | 0.948 | -0.15 | 0.19 | 0.81 | ok |
| Fixed:Bernoulli@0.2 | 200 | `~1` | score | 0.048 | 0.952 | -0.017 | 0.21 | 0.79 | ok |
| Fixed:Bernoulli@0.2 | 1000 | `~1` | score | 0.048 | 0.952 | -0.026 | 0.2 | 0.8 | ok |
| Fixed:Bernoulli@0.2 | 50 | `~1` | wald | 0.0831 | 0.917 | -0.15 | 0.1 | 0.9 | ok |
| Fixed:Bernoulli@0.2 | 200 | `~1` | wald | 0.06 | 0.94 | -0.017 | 0.0625 | 0.938 | ok |
| Fixed:Bernoulli@0.2 | 1000 | `~1` | wald | 0.046 | 0.954 | -0.026 | 0.0525 | 0.948 | ok |
| Fixed:BinaryMatch | 50 | `~.` | gradient | 0.04 | 0.958 | -0.019 | 0.1 | 0.9 | ok |
| Fixed:BinaryMatch | 200 | `~.` | gradient | 0.046 | 0.954 | -0.05 | 0.0625 | 0.938 | ok |
| Fixed:BinaryMatch | 1000 | `~.` | gradient | 0.046 | 0.954 | 0.031 | 0.0525 | 0.948 | ok |
| Fixed:BinaryMatch | 50 | `~.` | lik_ratio | 0.04 | 0.958 | -0.019 | 0.1 | 0.9 | ok |
| Fixed:BinaryMatch | 200 | `~.` | lik_ratio | 0.046 | 0.954 | -0.05 | 0.0625 | 0.938 | ok |
| Fixed:BinaryMatch | 1000 | `~.` | lik_ratio | 0.046 | 0.954 | 0.031 | 0.0525 | 0.948 | ok |
| Fixed:BinaryMatch | 50 | `~.` | rand | 0.044 |  | -0.019 | 0.05 | 0.95 | ok |
| Fixed:BinaryMatch | 200 | `~.` | rand | 0.036 |  | -0.05 | 0.05 | 0.95 | ok |
| Fixed:BinaryMatch | 1000 | `~.` | rand | 0.041 |  | 0.031 | 0.05 | 0.95 | ok |
| Fixed:BinaryMatch | 50 | `~.` | score | 0.039 | 0.961 | -0.019 | 0.1 | 0.9 | ok |
| Fixed:BinaryMatch | 200 | `~.` | score | 0.045 | 0.955 | -0.05 | 0.0625 | 0.938 | ok |
| Fixed:BinaryMatch | 1000 | `~.` | score | 0.046 | 0.954 | 0.031 | 0.0525 | 0.948 | ok |
| Fixed:BinaryMatch | 50 | `~.` | wald | 0.041 | 0.959 | -0.019 | 0.1 | 0.9 | ok |
| Fixed:BinaryMatch | 200 | `~.` | wald | 0.038 | 0.962 | -0.05 | 0.0625 | 0.938 | ok |
| Fixed:BinaryMatch | 1000 | `~.` | wald | 0.044 | 0.956 | 0.031 | 0.0525 | 0.948 | ok |
| Fixed:BinaryMatch | 50 | `~1` | gradient | 0.014 | 0.985 | -0.031 | 0.1 | 0.9 | ok |
| Fixed:BinaryMatch | 200 | `~1` | gradient | 0.014 | 0.986 | -0.053 | 0.0625 | 0.938 | ok |
| Fixed:BinaryMatch | 1000 | `~1` | gradient | 0.007 | 0.993 | 0.037 | 0.0525 | 0.948 | ok |
| Fixed:BinaryMatch | 50 | `~1` | lik_ratio | 0.014 | 0.986 | -0.031 | 0.1 | 0.9 | ok |
| Fixed:BinaryMatch | 200 | `~1` | lik_ratio | 0.014 | 0.986 | -0.053 | 0.0625 | 0.938 | ok |
| Fixed:BinaryMatch | 1000 | `~1` | lik_ratio | 0.007 | 0.993 | 0.037 | 0.0525 | 0.948 | ok |
| Fixed:BinaryMatch | 50 | `~1` | rand | 0.045 |  | -0.031 | 0.05 | 0.95 | ok |
| Fixed:BinaryMatch | 200 | `~1` | rand | 0.048 |  | -0.053 | 0.05 | 0.95 | ok |
| Fixed:BinaryMatch | 1000 | `~1` | rand | 0.039 |  | 0.037 | 0.05 | 0.95 | ok |
| Fixed:BinaryMatch | 50 | `~1` | score | 0.014 | 0.986 | -0.031 | 0.1 | 0.9 | ok |
| Fixed:BinaryMatch | 200 | `~1` | score | 0.014 | 0.986 | -0.053 | 0.0625 | 0.938 | ok |
| Fixed:BinaryMatch | 1000 | `~1` | score | 0.007 | 0.993 | 0.037 | 0.0525 | 0.948 | ok |
| Fixed:BinaryMatch | 50 | `~1` | wald | 0.048 | 0.952 | -0.031 | 0.1 | 0.9 | ok |
| Fixed:BinaryMatch | 200 | `~1` | wald | 0.052 | 0.948 | -0.053 | 0.0625 | 0.938 | ok |
| Fixed:BinaryMatch | 1000 | `~1` | wald | 0.037 | 0.963 | 0.037 | 0.0525 | 0.948 | ok |
| Fixed:Blocking | 50 | `~.` | gradient | 0.048 | 0.946 | -0.007 | 0.1 | 0.9 | ok |
| Fixed:Blocking | 200 | `~.` | gradient | 0.049 | 0.951 | -0.0087 | 0.0625 | 0.938 | ok |
| Fixed:Blocking | 1000 | `~.` | gradient | 0.044 | 0.956 | 0.011 | 0.0525 | 0.948 | ok |
| Fixed:Blocking | 50 | `~.` | lik_ratio | 0.047 | 0.951 | -0.007 | 0.1 | 0.9 | ok |
| Fixed:Blocking | 200 | `~.` | lik_ratio | 0.049 | 0.951 | -0.0087 | 0.0625 | 0.938 | ok |
| Fixed:Blocking | 1000 | `~.` | lik_ratio | 0.044 | 0.956 | 0.011 | 0.0525 | 0.948 | ok |
| Fixed:Blocking | 50 | `~.` | rand | 0.049 |  | -0.007 | 0.05 | 0.95 | ok |
| Fixed:Blocking | 200 | `~.` | rand | 0.045 |  | -0.0087 | 0.05 | 0.95 | ok |
| Fixed:Blocking | 1000 | `~.` | rand | 0.044 |  | 0.011 | 0.05 | 0.95 | ok |
| Fixed:Blocking | 50 | `~.` | score | 0.047 | 0.953 | -0.007 | 0.1 | 0.9 | ok |
| Fixed:Blocking | 200 | `~.` | score | 0.047 | 0.953 | -0.0087 | 0.0625 | 0.938 | ok |
| Fixed:Blocking | 1000 | `~.` | score | 0.044 | 0.956 | 0.011 | 0.0525 | 0.948 | ok |
| Fixed:Blocking | 50 | `~.` | wald | 0.058 | 0.942 | -0.007 | 0.1 | 0.9 | ok |
| Fixed:Blocking | 200 | `~.` | wald | 0.048 | 0.952 | -0.0087 | 0.0625 | 0.938 | ok |
| Fixed:Blocking | 1000 | `~.` | wald | 0.044 | 0.956 | 0.011 | 0.0525 | 0.948 | ok |
| Fixed:Blocking | 50 | `~1` | gradient | 0.043 | 0.95 | -0.03 | 0.195 | 0.805 | ok |
| Fixed:Blocking | 200 | `~1` | gradient | 0.049 | 0.951 | 0.02 | 0.195 | 0.805 | ok |
| Fixed:Blocking | 1000 | `~1` | gradient | 0.03 | 0.97 | -0.0072 | 0.17 | 0.83 | ok |
| Fixed:Blocking | 50 | `~1` | lik_ratio | 0.043 | 0.955 | -0.03 | 0.195 | 0.805 | ok |
| Fixed:Blocking | 200 | `~1` | lik_ratio | 0.049 | 0.951 | 0.02 | 0.195 | 0.805 | ok |
| Fixed:Blocking | 1000 | `~1` | lik_ratio | 0.03 | 0.97 | -0.0072 | 0.17 | 0.83 | ok |
| Fixed:Blocking | 50 | `~1` | rand | 0.042 |  | -0.03 | 0.05 | 0.95 | ok |
| Fixed:Blocking | 200 | `~1` | rand | 0.051 |  | 0.02 | 0.05 | 0.95 | ok |
| Fixed:Blocking | 1000 | `~1` | rand | 0.029 |  | -0.0072 | 0.05 | 0.95 | ok |
| Fixed:Blocking | 50 | `~1` | score | 0.042 | 0.958 | -0.03 | 0.195 | 0.805 | ok |
| Fixed:Blocking | 200 | `~1` | score | 0.048 | 0.952 | 0.02 | 0.195 | 0.805 | ok |
| Fixed:Blocking | 1000 | `~1` | score | 0.03 | 0.97 | -0.0072 | 0.17 | 0.83 | ok |
| Fixed:Blocking | 50 | `~1` | wald | 0.059 | 0.941 | -0.03 | 0.1 | 0.9 | ok |
| Fixed:Blocking | 200 | `~1` | wald | 0.055 | 0.945 | 0.02 | 0.0625 | 0.938 | ok |
| Fixed:Blocking | 1000 | `~1` | wald | 0.03 | 0.97 | -0.0072 | 0.0525 | 0.948 | ok |
| Fixed:Blocking@0.2 | 50 | `~.` | gradient | 0.054 | 0.888 | -0.13 | 0.1 | 0.9 | ok |
| Fixed:Blocking@0.2 | 200 | `~.` | gradient | 0.045 | 0.955 | -0.025 | 0.0625 | 0.938 | ok |
| Fixed:Blocking@0.2 | 1000 | `~.` | gradient | 0.046 | 0.954 | -0.024 | 0.0525 | 0.948 | ok |
| Fixed:Blocking@0.2 | 50 | `~.` | lik_ratio | 0.045 | 0.901 | -0.13 | 0.1 | 0.9 | ok |
| Fixed:Blocking@0.2 | 200 | `~.` | lik_ratio | 0.044 | 0.956 | -0.025 | 0.0625 | 0.938 | ok |
| Fixed:Blocking@0.2 | 1000 | `~.` | lik_ratio | 0.047 | 0.953 | -0.024 | 0.0525 | 0.948 | ok |
| Fixed:Blocking@0.2 | 50 | `~.` | rand | 0.047 |  | -0.13 | 0.05 | 0.95 | ok |
| Fixed:Blocking@0.2 | 200 | `~.` | rand | 0.047 |  | -0.025 | 0.05 | 0.95 | ok |
| Fixed:Blocking@0.2 | 1000 | `~.` | rand | 0.045 |  | -0.024 | 0.05 | 0.95 | ok |
| Fixed:Blocking@0.2 | 50 | `~.` | score | 0.036 | 0.936 | -0.13 | 0.1 | 0.9 | ok |
| Fixed:Blocking@0.2 | 200 | `~.` | score | 0.046 | 0.954 | -0.025 | 0.0625 | 0.938 | ok |
| Fixed:Blocking@0.2 | 1000 | `~.` | score | 0.046 | 0.954 | -0.024 | 0.0525 | 0.948 | ok |
| Fixed:Blocking@0.2 | 50 | `~.` | wald | 0.08 | 0.92 | -0.13 | 0.1 | 0.9 | ok |
| Fixed:Blocking@0.2 | 200 | `~.` | wald | 0.058 | 0.942 | -0.025 | 0.0625 | 0.938 | ok |
| Fixed:Blocking@0.2 | 1000 | `~.` | wald | 0.049 | 0.951 | -0.024 | 0.0525 | 0.948 | ok |
| Fixed:Blocking@0.2 | 50 | `~1` | gradient | 0.065 | 0.926 | -0.14 | 0.2 | 0.8 | ok |
| Fixed:Blocking@0.2 | 200 | `~1` | gradient | 0.057 | 0.944 | -0.072 | 0.195 | 0.805 | ok |
| Fixed:Blocking@0.2 | 1000 | `~1` | gradient | 0.044 | 0.956 | -0.055 | 0.185 | 0.815 | ok |
| Fixed:Blocking@0.2 | 50 | `~1` | lik_ratio | 0.051 | 0.929 | -0.14 | 0.2 | 0.8 | ok |
| Fixed:Blocking@0.2 | 200 | `~1` | lik_ratio | 0.059 | 0.941 | -0.072 | 0.19 | 0.81 | ok |
| Fixed:Blocking@0.2 | 1000 | `~1` | lik_ratio | 0.043 | 0.957 | -0.055 | 0.185 | 0.815 | ok |
| Fixed:Blocking@0.2 | 50 | `~1` | rand | 0.036 |  | -0.14 | 0.05 | 0.95 | ok |
| Fixed:Blocking@0.2 | 200 | `~1` | rand | 0.054 |  | -0.072 | 0.05 | 0.95 | ok |
| Fixed:Blocking@0.2 | 1000 | `~1` | rand | 0.046 |  | -0.055 | 0.05 | 0.95 | ok |
| Fixed:Blocking@0.2 | 50 | `~1` | score | 0.039 | 0.962 | -0.14 | 0.19 | 0.81 | ok |
| Fixed:Blocking@0.2 | 200 | `~1` | score | 0.057 | 0.943 | -0.072 | 0.185 | 0.815 | ok |
| Fixed:Blocking@0.2 | 1000 | `~1` | score | 0.044 | 0.956 | -0.055 | 0.185 | 0.815 | ok |
| Fixed:Blocking@0.2 | 50 | `~1` | wald | 0.065 | 0.935 | -0.14 | 0.1 | 0.9 | ok |
| Fixed:Blocking@0.2 | 200 | `~1` | wald | 0.062 | 0.938 | -0.072 | 0.0625 | 0.938 | ok |
| Fixed:Blocking@0.2 | 1000 | `~1` | wald | 0.046 | 0.954 | -0.055 | 0.0525 | 0.948 | ok |
| Fixed:Greedy | 50 | `~.` | gradient | 0.0511 | 0.946 | -0.01 | 0.1 | 0.9 | ok |
| Fixed:Greedy | 200 | `~.` | gradient | 0.059 | 0.941 | -0.042 | 0.0625 | 0.938 | ok |
| Fixed:Greedy | 1000 | `~.` | gradient | 0.059 | 0.941 | -0.0078 | 0.0525 | 0.948 | ok |
| Fixed:Greedy | 50 | `~.` | lik_ratio | 0.0501 | 0.948 | -0.01 | 0.1 | 0.9 | ok |
| Fixed:Greedy | 200 | `~.` | lik_ratio | 0.059 | 0.941 | -0.042 | 0.0625 | 0.938 | ok |
| Fixed:Greedy | 1000 | `~.` | lik_ratio | 0.059 | 0.941 | -0.0078 | 0.0525 | 0.948 | ok |
| Fixed:Greedy | 50 | `~.` | rand | 0.052 |  | -0.01 | 0.05 | 0.95 | ok |
| Fixed:Greedy | 200 | `~.` | rand | 0.053 |  | -0.042 | 0.05 | 0.95 | ok |
| Fixed:Greedy | 1000 | `~.` | rand | 0.058 |  | -0.0078 | 0.05 | 0.95 | ok |
| Fixed:Greedy | 50 | `~.` | score | 0.0501 | 0.95 | -0.01 | 0.1 | 0.9 | ok |
| Fixed:Greedy | 200 | `~.` | score | 0.059 | 0.941 | -0.042 | 0.0625 | 0.938 | ok |
| Fixed:Greedy | 1000 | `~.` | score | 0.059 | 0.941 | -0.0078 | 0.0525 | 0.948 | ok |
| Fixed:Greedy | 50 | `~.` | wald | 0.0541 | 0.946 | -0.01 | 0.1 | 0.9 | ok |
| Fixed:Greedy | 200 | `~.` | wald | 0.058 | 0.942 | -0.042 | 0.0625 | 0.938 | ok |
| Fixed:Greedy | 1000 | `~.` | wald | 0.059 | 0.941 | -0.0078 | 0.0525 | 0.948 | ok |
| Fixed:Greedy | 50 | `~1` | gradient | 0.021 | 0.979 | 0.02 | 0.1 | 0.9 | ok |
| Fixed:Greedy | 200 | `~1` | gradient | 0.016 | 0.984 | -0.076 | 0.125 | 0.875 | ok |
| Fixed:Greedy | 1000 | `~1` | gradient | 0.017 | 0.983 | -0.0083 | 0.13 | 0.87 | ok |
| Fixed:Greedy | 50 | `~1` | lik_ratio | 0.02 | 0.98 | 0.02 | 0.1 | 0.9 | ok |
| Fixed:Greedy | 200 | `~1` | lik_ratio | 0.016 | 0.984 | -0.076 | 0.125 | 0.875 | ok |
| Fixed:Greedy | 1000 | `~1` | lik_ratio | 0.016 | 0.984 | -0.0083 | 0.13 | 0.87 | ok |
| Fixed:Greedy | 50 | `~1` | rand | 0.052 |  | 0.02 | 0.05 | 0.95 | ok |
| Fixed:Greedy | 200 | `~1` | rand | 0.052 |  | -0.076 | 0.05 | 0.95 | ok |
| Fixed:Greedy | 1000 | `~1` | rand | 0.044 |  | -0.0083 | 0.05 | 0.95 | ok |
| Fixed:Greedy | 50 | `~1` | score | 0.019 | 0.981 | 0.02 | 0.1 | 0.9 | ok |
| Fixed:Greedy | 200 | `~1` | score | 0.016 | 0.984 | -0.076 | 0.125 | 0.875 | ok |
| Fixed:Greedy | 1000 | `~1` | score | 0.016 | 0.984 | -0.0083 | 0.13 | 0.87 | ok |
| Fixed:Greedy | 50 | `~1` | wald | 0.028 | 0.972 | 0.02 | 0.1 | 0.9 | ok |
| Fixed:Greedy | 200 | `~1` | wald | 0.018 | 0.982 | -0.076 | 0.0625 | 0.938 | ok |
| Fixed:Greedy | 1000 | `~1` | wald | 0.018 | 0.982 | -0.0083 | 0.0525 | 0.948 | ok |
| Fixed:Greedy@0.2 | 50 | `~.` | gradient | 0.038 | 0.923 | -0.13 | 0.1 | 0.9 | ok |
| Fixed:Greedy@0.2 | 200 | `~.` | gradient | 0.048 | 0.952 | -0.024 | 0.0625 | 0.938 | ok |
| Fixed:Greedy@0.2 | 1000 | `~.` | gradient | 0.055 | 0.945 | 0.0072 | 0.0525 | 0.948 | ok |
| Fixed:Greedy@0.2 | 50 | `~.` | lik_ratio | 0.031 | 0.927 | -0.13 | 0.1 | 0.9 | ok |
| Fixed:Greedy@0.2 | 200 | `~.` | lik_ratio | 0.048 | 0.952 | -0.024 | 0.0625 | 0.938 | ok |
| Fixed:Greedy@0.2 | 1000 | `~.` | lik_ratio | 0.057 | 0.943 | 0.0072 | 0.0525 | 0.948 | ok |
| Fixed:Greedy@0.2 | 50 | `~.` | rand | 0.033 |  | -0.13 | 0.05 | 0.95 | ok |
| Fixed:Greedy@0.2 | 200 | `~.` | rand | 0.052 |  | -0.024 | 0.05 | 0.95 | ok |
| Fixed:Greedy@0.2 | 1000 | `~.` | rand | 0.055 |  | 0.0072 | 0.05 | 0.95 | ok |
| Fixed:Greedy@0.2 | 50 | `~.` | score | 0.03 | 0.953 | -0.13 | 0.1 | 0.9 | ok |
| Fixed:Greedy@0.2 | 200 | `~.` | score | 0.046 | 0.954 | -0.024 | 0.0625 | 0.938 | ok |
| Fixed:Greedy@0.2 | 1000 | `~.` | score | 0.053 | 0.947 | 0.0072 | 0.0525 | 0.948 | ok |
| Fixed:Greedy@0.2 | 50 | `~.` | wald | 0.054 | 0.946 | -0.13 | 0.1 | 0.9 | ok |
| Fixed:Greedy@0.2 | 200 | `~.` | wald | 0.054 | 0.946 | -0.024 | 0.0625 | 0.938 | ok |
| Fixed:Greedy@0.2 | 1000 | `~.` | wald | 0.057 | 0.943 | 0.0072 | 0.0525 | 0.948 | ok |
| Fixed:Greedy@0.2 | 50 | `~1` | gradient | 0.042 | 0.955 | -0.17 | 0.1 | 0.9 | ok |
| Fixed:Greedy@0.2 | 200 | `~1` | gradient | 0.017 | 0.983 | -0.017 | 0.12 | 0.88 | ok |
| Fixed:Greedy@0.2 | 1000 | `~1` | gradient | 0.027 | 0.973 | 0.07 | 0.13 | 0.87 | ok |
| Fixed:Greedy@0.2 | 50 | `~1` | lik_ratio | 0.038 | 0.955 | -0.17 | 0.1 | 0.9 | ok |
| Fixed:Greedy@0.2 | 200 | `~1` | lik_ratio | 0.017 | 0.983 | -0.017 | 0.0625 | 0.938 | ok |
| Fixed:Greedy@0.2 | 1000 | `~1` | lik_ratio | 0.026 | 0.974 | 0.07 | 0.13 | 0.87 | ok |
| Fixed:Greedy@0.2 | 50 | `~1` | rand | 0.037 |  | -0.17 | 0.05 | 0.95 | ok |
| Fixed:Greedy@0.2 | 200 | `~1` | rand | 0.045 |  | -0.017 | 0.05 | 0.95 | ok |
| Fixed:Greedy@0.2 | 1000 | `~1` | rand | 0.049 |  | 0.07 | 0.05 | 0.95 | ok |
| Fixed:Greedy@0.2 | 50 | `~1` | score | 0.024 | 0.975 | -0.17 | 0.1 | 0.9 | ok |
| Fixed:Greedy@0.2 | 200 | `~1` | score | 0.016 | 0.984 | -0.017 | 0.12 | 0.88 | ok |
| Fixed:Greedy@0.2 | 1000 | `~1` | score | 0.024 | 0.976 | 0.07 | 0.13 | 0.87 | ok |
| Fixed:Greedy@0.2 | 50 | `~1` | wald | 0.04 | 0.96 | -0.17 | 0.1 | 0.9 | ok |
| Fixed:Greedy@0.2 | 200 | `~1` | wald | 0.016 | 0.984 | -0.017 | 0.0625 | 0.938 | ok |
| Fixed:Greedy@0.2 | 1000 | `~1` | wald | 0.023 | 0.977 | 0.07 | 0.0525 | 0.948 | ok |
| Fixed:GreedyDOptimal | 50 | `~.` | gradient | 0.0511 | 0.946 | -0.01 | 0.1 | 0.9 | ok |
| Fixed:GreedyDOptimal | 200 | `~.` | gradient | 0.059 | 0.941 | -0.041 | 0.0625 | 0.938 | ok |
| Fixed:GreedyDOptimal | 1000 | `~.` | gradient | 0.06 | 0.94 | -0.0074 | 0.0525 | 0.948 | ok |
| Fixed:GreedyDOptimal | 50 | `~.` | lik_ratio | 0.0501 | 0.948 | -0.01 | 0.1 | 0.9 | ok |
| Fixed:GreedyDOptimal | 200 | `~.` | lik_ratio | 0.059 | 0.941 | -0.041 | 0.0625 | 0.938 | ok |
| Fixed:GreedyDOptimal | 1000 | `~.` | lik_ratio | 0.06 | 0.94 | -0.0074 | 0.0525 | 0.948 | ok |
| Fixed:GreedyDOptimal | 50 | `~.` | rand | 0.052 |  | -0.01 | 0.05 | 0.95 | ok |
| Fixed:GreedyDOptimal | 200 | `~.` | rand | 0.052 |  | -0.041 | 0.05 | 0.95 | ok |
| Fixed:GreedyDOptimal | 1000 | `~.` | rand | 0.056 |  | -0.0074 | 0.05 | 0.95 | ok |
| Fixed:GreedyDOptimal | 50 | `~.` | score | 0.0501 | 0.95 | -0.01 | 0.1 | 0.9 | ok |
| Fixed:GreedyDOptimal | 200 | `~.` | score | 0.059 | 0.941 | -0.041 | 0.0625 | 0.938 | ok |
| Fixed:GreedyDOptimal | 1000 | `~.` | score | 0.06 | 0.94 | -0.0074 | 0.0525 | 0.948 | ok |
| Fixed:GreedyDOptimal | 50 | `~.` | wald | 0.0541 | 0.946 | -0.01 | 0.1 | 0.9 | ok |
| Fixed:GreedyDOptimal | 200 | `~.` | wald | 0.058 | 0.942 | -0.041 | 0.0625 | 0.938 | ok |
| Fixed:GreedyDOptimal | 1000 | `~.` | wald | 0.059 | 0.941 | -0.0074 | 0.0525 | 0.948 | ok |
| Fixed:GreedyDOptimal | 50 | `~1` | gradient | 0.021 | 0.979 | 0.02 | 0.1 | 0.9 | ok |
| Fixed:GreedyDOptimal | 200 | `~1` | gradient | 0.016 | 0.984 | -0.075 | 0.125 | 0.875 | ok |
| Fixed:GreedyDOptimal | 1000 | `~1` | gradient | 0.013 | 0.987 | -0.0058 | 0.13 | 0.87 | ok |
| Fixed:GreedyDOptimal | 50 | `~1` | lik_ratio | 0.02 | 0.98 | 0.02 | 0.1 | 0.9 | ok |
| Fixed:GreedyDOptimal | 200 | `~1` | lik_ratio | 0.016 | 0.984 | -0.075 | 0.125 | 0.875 | ok |
| Fixed:GreedyDOptimal | 1000 | `~1` | lik_ratio | 0.013 | 0.987 | -0.0058 | 0.13 | 0.87 | ok |
| Fixed:GreedyDOptimal | 50 | `~1` | rand | 0.052 |  | 0.02 | 0.05 | 0.95 | ok |
| Fixed:GreedyDOptimal | 200 | `~1` | rand | 0.052 |  | -0.075 | 0.05 | 0.95 | ok |
| Fixed:GreedyDOptimal | 1000 | `~1` | rand | 0.047 |  | -0.0058 | 0.05 | 0.95 | ok |
| Fixed:GreedyDOptimal | 50 | `~1` | score | 0.019 | 0.981 | 0.02 | 0.1 | 0.9 | ok |
| Fixed:GreedyDOptimal | 200 | `~1` | score | 0.016 | 0.984 | -0.075 | 0.125 | 0.875 | ok |
| Fixed:GreedyDOptimal | 1000 | `~1` | score | 0.013 | 0.987 | -0.0058 | 0.13 | 0.87 | ok |
| Fixed:GreedyDOptimal | 50 | `~1` | wald | 0.028 | 0.972 | 0.02 | 0.1 | 0.9 | ok |
| Fixed:GreedyDOptimal | 200 | `~1` | wald | 0.018 | 0.982 | -0.075 | 0.0625 | 0.938 | ok |
| Fixed:GreedyDOptimal | 1000 | `~1` | wald | 0.016 | 0.984 | -0.0058 | 0.0525 | 0.948 | ok |
| Fixed:GreedyDOptimal@0.2 | 50 | `~.` | gradient | 0.038 | 0.923 | -0.13 | 0.1 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 200 | `~.` | gradient | 0.048 | 0.952 | -0.022 | 0.0625 | 0.938 | ok |
| Fixed:GreedyDOptimal@0.2 | 1000 | `~.` | gradient | 0.058 | 0.942 | 0.012 | 0.0525 | 0.948 | ok |
| Fixed:GreedyDOptimal@0.2 | 50 | `~.` | lik_ratio | 0.031 | 0.927 | -0.13 | 0.1 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 200 | `~.` | lik_ratio | 0.048 | 0.952 | -0.022 | 0.0625 | 0.938 | ok |
| Fixed:GreedyDOptimal@0.2 | 1000 | `~.` | lik_ratio | 0.059 | 0.941 | 0.012 | 0.0525 | 0.948 | ok |
| Fixed:GreedyDOptimal@0.2 | 50 | `~.` | rand | 0.033 |  | -0.13 | 0.05 | 0.95 | ok |
| Fixed:GreedyDOptimal@0.2 | 200 | `~.` | rand | 0.052 |  | -0.022 | 0.05 | 0.95 | ok |
| Fixed:GreedyDOptimal@0.2 | 1000 | `~.` | rand | 0.053 |  | 0.012 | 0.05 | 0.95 | ok |
| Fixed:GreedyDOptimal@0.2 | 50 | `~.` | score | 0.03 | 0.953 | -0.13 | 0.1 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 200 | `~.` | score | 0.046 | 0.954 | -0.022 | 0.0625 | 0.938 | ok |
| Fixed:GreedyDOptimal@0.2 | 1000 | `~.` | score | 0.057 | 0.943 | 0.012 | 0.0525 | 0.948 | ok |
| Fixed:GreedyDOptimal@0.2 | 50 | `~.` | wald | 0.054 | 0.946 | -0.13 | 0.1 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 200 | `~.` | wald | 0.054 | 0.946 | -0.022 | 0.0625 | 0.938 | ok |
| Fixed:GreedyDOptimal@0.2 | 1000 | `~.` | wald | 0.055 | 0.945 | 0.012 | 0.0525 | 0.948 | ok |
| Fixed:GreedyDOptimal@0.2 | 50 | `~1` | gradient | 0.042 | 0.955 | -0.17 | 0.1 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 200 | `~1` | gradient | 0.017 | 0.983 | -0.016 | 0.12 | 0.88 | ok |
| Fixed:GreedyDOptimal@0.2 | 1000 | `~1` | gradient | 0.018 | 0.982 | 0.076 | 0.13 | 0.87 | ok |
| Fixed:GreedyDOptimal@0.2 | 50 | `~1` | lik_ratio | 0.038 | 0.955 | -0.17 | 0.1 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 200 | `~1` | lik_ratio | 0.017 | 0.983 | -0.016 | 0.0625 | 0.938 | ok |
| Fixed:GreedyDOptimal@0.2 | 1000 | `~1` | lik_ratio | 0.019 | 0.981 | 0.076 | 0.13 | 0.87 | ok |
| Fixed:GreedyDOptimal@0.2 | 50 | `~1` | rand | 0.037 |  | -0.17 | 0.05 | 0.95 | ok |
| Fixed:GreedyDOptimal@0.2 | 200 | `~1` | rand | 0.044 |  | -0.016 | 0.05 | 0.95 | ok |
| Fixed:GreedyDOptimal@0.2 | 1000 | `~1` | rand | 0.051 |  | 0.076 | 0.05 | 0.95 | ok |
| Fixed:GreedyDOptimal@0.2 | 50 | `~1` | score | 0.024 | 0.975 | -0.17 | 0.1 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 200 | `~1` | score | 0.016 | 0.984 | -0.016 | 0.12 | 0.88 | ok |
| Fixed:GreedyDOptimal@0.2 | 1000 | `~1` | score | 0.02 | 0.98 | 0.076 | 0.13 | 0.87 | ok |
| Fixed:GreedyDOptimal@0.2 | 50 | `~1` | wald | 0.04 | 0.96 | -0.17 | 0.1 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 200 | `~1` | wald | 0.016 | 0.984 | -0.016 | 0.0625 | 0.938 | ok |
| Fixed:GreedyDOptimal@0.2 | 1000 | `~1` | wald | 0.023 | 0.977 | 0.076 | 0.0525 | 0.948 | ok |
| Fixed:iBCRD | 50 | `~.` | gradient | 0.045 | 0.952 | -0.021 | 0.1 | 0.9 | ok |
| Fixed:iBCRD | 200 | `~.` | gradient | 0.05 | 0.95 | 0.01 | 0.0625 | 0.938 | ok |
| Fixed:iBCRD | 1000 | `~.` | gradient | 0.054 | 0.946 | -0.0098 | 0.0525 | 0.948 | ok |
| Fixed:iBCRD | 50 | `~.` | lik_ratio | 0.045 | 0.954 | -0.021 | 0.1 | 0.9 | ok |
| Fixed:iBCRD | 200 | `~.` | lik_ratio | 0.05 | 0.95 | 0.01 | 0.0625 | 0.938 | ok |
| Fixed:iBCRD | 1000 | `~.` | lik_ratio | 0.054 | 0.946 | -0.0098 | 0.0525 | 0.948 | ok |
| Fixed:iBCRD | 50 | `~.` | rand | 0.052 |  | -0.021 | 0.05 | 0.95 | ok |
| Fixed:iBCRD | 200 | `~.` | rand | 0.048 |  | 0.01 | 0.05 | 0.95 | ok |
| Fixed:iBCRD | 1000 | `~.` | rand | 0.047 |  | -0.0098 | 0.05 | 0.95 | ok |
| Fixed:iBCRD | 50 | `~.` | score | 0.045 | 0.955 | -0.021 | 0.1 | 0.9 | ok |
| Fixed:iBCRD | 200 | `~.` | score | 0.05 | 0.95 | 0.01 | 0.0625 | 0.938 | ok |
| Fixed:iBCRD | 1000 | `~.` | score | 0.054 | 0.946 | -0.0098 | 0.0525 | 0.948 | ok |
| Fixed:iBCRD | 50 | `~.` | wald | 0.061 | 0.939 | -0.021 | 0.1 | 0.9 | ok |
| Fixed:iBCRD | 200 | `~.` | wald | 0.05 | 0.95 | 0.01 | 0.0625 | 0.938 | ok |
| Fixed:iBCRD | 1000 | `~.` | wald | 0.055 | 0.945 | -0.0098 | 0.0525 | 0.948 | ok |
| Fixed:iBCRD | 50 | `~1` | gradient | 0.046 | 0.953 | 0.014 | 0.2 | 0.8 | ok |
| Fixed:iBCRD | 200 | `~1` | gradient | 0.04 | 0.96 | 0.032 | 0.195 | 0.805 | ok |
| Fixed:iBCRD | 1000 | `~1` | gradient | 0.055 | 0.945 | -0.017 | 0.205 | 0.795 | ok |
| Fixed:iBCRD | 50 | `~1` | lik_ratio | 0.043 | 0.957 | 0.014 | 0.2 | 0.8 | ok |
| Fixed:iBCRD | 200 | `~1` | lik_ratio | 0.039 | 0.961 | 0.032 | 0.195 | 0.805 | ok |
| Fixed:iBCRD | 1000 | `~1` | lik_ratio | 0.055 | 0.945 | -0.017 | 0.205 | 0.795 | ok |
| Fixed:iBCRD | 50 | `~1` | rand | 0.042 |  | 0.014 | 0.05 | 0.95 | ok |
| Fixed:iBCRD | 200 | `~1` | rand | 0.039 |  | 0.032 | 0.05 | 0.95 | ok |
| Fixed:iBCRD | 1000 | `~1` | rand | 0.054 |  | -0.017 | 0.05 | 0.95 | ok |
| Fixed:iBCRD | 50 | `~1` | score | 0.041 | 0.959 | 0.014 | 0.2 | 0.8 | ok |
| Fixed:iBCRD | 200 | `~1` | score | 0.039 | 0.961 | 0.032 | 0.195 | 0.805 | ok |
| Fixed:iBCRD | 1000 | `~1` | score | 0.055 | 0.945 | -0.017 | 0.205 | 0.795 | ok |
| Fixed:iBCRD | 50 | `~1` | wald | 0.057 | 0.943 | 0.014 | 0.1 | 0.9 | ok |
| Fixed:iBCRD | 200 | `~1` | wald | 0.049 | 0.951 | 0.032 | 0.0625 | 0.938 | ok |
| Fixed:iBCRD | 1000 | `~1` | wald | 0.055 | 0.945 | -0.017 | 0.0525 | 0.948 | ok |
| Fixed:iBCRD@0.2 | 50 | `~.` | gradient | 0.045 | 0.907 | -0.082 | 0.1 | 0.9 | ok |
| Fixed:iBCRD@0.2 | 200 | `~.` | gradient | 0.041 | 0.959 | -0.036 | 0.0625 | 0.938 | ok |
| Fixed:iBCRD@0.2 | 1000 | `~.` | gradient | 0.054 | 0.946 | -0.019 | 0.0525 | 0.948 | ok |
| Fixed:iBCRD@0.2 | 50 | `~.` | lik_ratio | 0.036 | 0.911 | -0.082 | 0.1 | 0.9 | ok |
| Fixed:iBCRD@0.2 | 200 | `~.` | lik_ratio | 0.042 | 0.958 | -0.036 | 0.0625 | 0.938 | ok |
| Fixed:iBCRD@0.2 | 1000 | `~.` | lik_ratio | 0.053 | 0.947 | -0.019 | 0.0525 | 0.948 | ok |
| Fixed:iBCRD@0.2 | 50 | `~.` | rand | 0.043 |  | -0.082 | 0.05 | 0.95 | ok |
| Fixed:iBCRD@0.2 | 200 | `~.` | rand | 0.04 |  | -0.036 | 0.05 | 0.95 | ok |
| Fixed:iBCRD@0.2 | 1000 | `~.` | rand | 0.055 |  | -0.019 | 0.05 | 0.95 | ok |
| Fixed:iBCRD@0.2 | 50 | `~.` | score | 0.026 | 0.951 | -0.082 | 0.1 | 0.9 | ok |
| Fixed:iBCRD@0.2 | 200 | `~.` | score | 0.042 | 0.958 | -0.036 | 0.0625 | 0.938 | ok |
| Fixed:iBCRD@0.2 | 1000 | `~.` | score | 0.056 | 0.944 | -0.019 | 0.0525 | 0.948 | ok |
| Fixed:iBCRD@0.2 | 50 | `~.` | wald | 0.065 | 0.935 | -0.082 | 0.1 | 0.9 | ok |
| Fixed:iBCRD@0.2 | 200 | `~.` | wald | 0.046 | 0.954 | -0.036 | 0.0625 | 0.938 | ok |
| Fixed:iBCRD@0.2 | 1000 | `~.` | wald | 0.055 | 0.945 | -0.019 | 0.0525 | 0.948 | ok |
| Fixed:iBCRD@0.2 | 50 | `~1` | gradient | 0.069 | 0.919 | -0.15 | 0.205 | 0.795 | ok |
| Fixed:iBCRD@0.2 | 200 | `~1` | gradient | 0.056 | 0.945 | -0.039 | 0.19 | 0.81 | ok |
| Fixed:iBCRD@0.2 | 1000 | `~1` | gradient | 0.051 | 0.949 | -0.024 | 0.21 | 0.79 | ok |
| Fixed:iBCRD@0.2 | 50 | `~1` | lik_ratio | 0.063 | 0.921 | -0.15 | 0.2 | 0.8 | ok |
| Fixed:iBCRD@0.2 | 200 | `~1` | lik_ratio | 0.054 | 0.946 | -0.039 | 0.195 | 0.805 | ok |
| Fixed:iBCRD@0.2 | 1000 | `~1` | lik_ratio | 0.051 | 0.949 | -0.024 | 0.21 | 0.79 | ok |
| Fixed:iBCRD@0.2 | 50 | `~1` | rand | 0.048 |  | -0.15 | 0.05 | 0.95 | ok |
| Fixed:iBCRD@0.2 | 200 | `~1` | rand | 0.038 |  | -0.039 | 0.05 | 0.95 | ok |
| Fixed:iBCRD@0.2 | 1000 | `~1` | rand | 0.056 |  | -0.024 | 0.05 | 0.95 | ok |
| Fixed:iBCRD@0.2 | 50 | `~1` | score | 0.047 | 0.951 | -0.15 | 0.2 | 0.8 | ok |
| Fixed:iBCRD@0.2 | 200 | `~1` | score | 0.054 | 0.946 | -0.039 | 0.195 | 0.805 | ok |
| Fixed:iBCRD@0.2 | 1000 | `~1` | score | 0.053 | 0.947 | -0.024 | 0.21 | 0.79 | ok |
| Fixed:iBCRD@0.2 | 50 | `~1` | wald | 0.078 | 0.922 | -0.15 | 0.1 | 0.9 | ok |
| Fixed:iBCRD@0.2 | 200 | `~1` | wald | 0.059 | 0.941 | -0.039 | 0.0625 | 0.938 | ok |
| Fixed:iBCRD@0.2 | 1000 | `~1` | wald | 0.057 | 0.943 | -0.024 | 0.0525 | 0.948 | ok |
| Fixed:MatchingGreedyPairSwitching | 50 | `~.` | gradient | 0.049 | 0.95 | 0.0094 | 0.1 | 0.9 | ok |
| Fixed:MatchingGreedyPairSwitching | 200 | `~.` | gradient | 0.054 | 0.946 | 0.0069 | 0.0625 | 0.938 | ok |
| Fixed:MatchingGreedyPairSwitching | 1000 | `~.` | gradient | 0.049 | 0.951 | 0.053 | 0.0525 | 0.948 | ok |
| Fixed:MatchingGreedyPairSwitching | 50 | `~.` | lik_ratio | 0.049 | 0.951 | 0.0094 | 0.1 | 0.9 | ok |
| Fixed:MatchingGreedyPairSwitching | 200 | `~.` | lik_ratio | 0.054 | 0.946 | 0.0069 | 0.0625 | 0.938 | ok |
| Fixed:MatchingGreedyPairSwitching | 1000 | `~.` | lik_ratio | 0.049 | 0.951 | 0.053 | 0.0525 | 0.948 | ok |
| Fixed:MatchingGreedyPairSwitching | 50 | `~.` | rand | 0.055 |  | 0.0094 | 0.05 | 0.95 | ok |
| Fixed:MatchingGreedyPairSwitching | 200 | `~.` | rand | 0.048 |  | 0.0069 | 0.05 | 0.95 | ok |
| Fixed:MatchingGreedyPairSwitching | 1000 | `~.` | rand | 0.046 |  | 0.053 | 0.05 | 0.95 | ok |
| Fixed:MatchingGreedyPairSwitching | 50 | `~.` | score | 0.048 | 0.952 | 0.0094 | 0.1 | 0.9 | ok |
| Fixed:MatchingGreedyPairSwitching | 200 | `~.` | score | 0.054 | 0.946 | 0.0069 | 0.0625 | 0.938 | ok |
| Fixed:MatchingGreedyPairSwitching | 1000 | `~.` | score | 0.049 | 0.951 | 0.053 | 0.0525 | 0.948 | ok |
| Fixed:MatchingGreedyPairSwitching | 50 | `~.` | wald | 0.055 | 0.945 | 0.0094 | 0.1 | 0.9 | ok |
| Fixed:MatchingGreedyPairSwitching | 200 | `~.` | wald | 0.054 | 0.946 | 0.0069 | 0.0625 | 0.938 | ok |
| Fixed:MatchingGreedyPairSwitching | 1000 | `~.` | wald | 0.05 | 0.95 | 0.053 | 0.0525 | 0.948 | ok |
| Fixed:MatchingGreedyPairSwitching | 50 | `~1` | gradient | 0.015 | 0.984 | -0.0063 | 0.1 | 0.9 | ok |
| Fixed:MatchingGreedyPairSwitching | 200 | `~1` | gradient | 0.01 | 0.99 | -0.0085 | 0.0625 | 0.938 | ok |
| Fixed:MatchingGreedyPairSwitching | 1000 | `~1` | gradient | 0.007 | 0.993 | 0.035 | 0.0525 | 0.948 | ok |
| Fixed:MatchingGreedyPairSwitching | 50 | `~1` | lik_ratio | 0.014 | 0.985 | -0.0063 | 0.1 | 0.9 | ok |
| Fixed:MatchingGreedyPairSwitching | 200 | `~1` | lik_ratio | 0.01 | 0.99 | -0.0085 | 0.0625 | 0.938 | ok |
| Fixed:MatchingGreedyPairSwitching | 1000 | `~1` | lik_ratio | 0.007 | 0.993 | 0.035 | 0.0525 | 0.948 | ok |
| Fixed:MatchingGreedyPairSwitching | 50 | `~1` | rand | 0.045 |  | -0.0063 | 0.05 | 0.95 | ok |
| Fixed:MatchingGreedyPairSwitching | 200 | `~1` | rand | 0.053 |  | -0.0085 | 0.05 | 0.95 | ok |
| Fixed:MatchingGreedyPairSwitching | 1000 | `~1` | rand | 0.05 |  | 0.035 | 0.05 | 0.95 | ok |
| Fixed:MatchingGreedyPairSwitching | 50 | `~1` | score | 0.013 | 0.987 | -0.0063 | 0.1 | 0.9 | ok |
| Fixed:MatchingGreedyPairSwitching | 200 | `~1` | score | 0.01 | 0.99 | -0.0085 | 0.0625 | 0.938 | ok |
| Fixed:MatchingGreedyPairSwitching | 1000 | `~1` | score | 0.007 | 0.993 | 0.035 | 0.0525 | 0.948 | ok |
| Fixed:MatchingGreedyPairSwitching | 50 | `~1` | wald | 0.016 | 0.984 | -0.0063 | 0.1 | 0.9 | ok |
| Fixed:MatchingGreedyPairSwitching | 200 | `~1` | wald | 0.011 | 0.989 | -0.0085 | 0.0625 | 0.938 | ok |
| Fixed:MatchingGreedyPairSwitching | 1000 | `~1` | wald | 0.007 | 0.993 | 0.035 | 0.0525 | 0.948 | ok |
| Fixed:Optimal | 50 | `~.` | gradient | 0.0521 | 0.947 | -0.022 | 0.1 | 0.9 | ok |
| Fixed:Optimal | 200 | `~.` | gradient | 0.053 | 0.947 | 0.0075 | 0.0625 | 0.938 | ok |
| Fixed:Optimal | 1000 | `~.` | gradient | 0.039 | 0.961 | 0.014 | 0.0525 | 0.948 | ok |
| Fixed:Optimal | 50 | `~.` | lik_ratio | 0.0511 | 0.948 | -0.022 | 0.1 | 0.9 | ok |
| Fixed:Optimal | 200 | `~.` | lik_ratio | 0.053 | 0.947 | 0.0075 | 0.0625 | 0.938 | ok |
| Fixed:Optimal | 1000 | `~.` | lik_ratio | 0.039 | 0.961 | 0.014 | 0.0525 | 0.948 | ok |
| Fixed:Optimal | 50 | `~.` | score | 0.048 | 0.952 | -0.022 | 0.1 | 0.9 | ok |
| Fixed:Optimal | 200 | `~.` | score | 0.053 | 0.947 | 0.0075 | 0.0625 | 0.938 | ok |
| Fixed:Optimal | 1000 | `~.` | score | 0.039 | 0.961 | 0.014 | 0.0525 | 0.948 | ok |
| Fixed:Optimal | 50 | `~.` | wald | 0.0581 | 0.942 | -0.022 | 0.1 | 0.9 | ok |
| Fixed:Optimal | 200 | `~.` | wald | 0.051 | 0.949 | 0.0075 | 0.0625 | 0.938 | ok |
| Fixed:Optimal | 1000 | `~.` | wald | 0.039 | 0.961 | 0.014 | 0.0525 | 0.948 | ok |
| Fixed:Optimal | 50 | `~1` | gradient | 0.017 | 0.979 | 0.011 | 0.1 | 0.9 | ok |
| Fixed:Optimal | 200 | `~1` | gradient | 0.022 | 0.978 | 0.029 | 0.125 | 0.875 | ok |
| Fixed:Optimal | 1000 | `~1` | gradient | 0.012 | 0.988 | 0.03 | 0.12 | 0.88 | ok |
| Fixed:Optimal | 50 | `~1` | lik_ratio | 0.015 | 0.984 | 0.011 | 0.1 | 0.9 | ok |
| Fixed:Optimal | 200 | `~1` | lik_ratio | 0.022 | 0.978 | 0.029 | 0.12 | 0.88 | ok |
| Fixed:Optimal | 1000 | `~1` | lik_ratio | 0.012 | 0.988 | 0.03 | 0.12 | 0.88 | ok |
| Fixed:Optimal | 50 | `~1` | score | 0.014 | 0.986 | 0.011 | 0.1 | 0.9 | ok |
| Fixed:Optimal | 200 | `~1` | score | 0.022 | 0.978 | 0.029 | 0.12 | 0.88 | ok |
| Fixed:Optimal | 1000 | `~1` | score | 0.012 | 0.988 | 0.03 | 0.12 | 0.88 | ok |
| Fixed:Optimal | 50 | `~1` | wald | 0.027 | 0.973 | 0.011 | 0.1 | 0.9 | ok |
| Fixed:Optimal | 200 | `~1` | wald | 0.024 | 0.976 | 0.029 | 0.0625 | 0.938 | ok |
| Fixed:Optimal | 1000 | `~1` | wald | 0.014 | 0.986 | 0.03 | 0.0525 | 0.948 | ok |
| Fixed:Optimal@0.2 | 50 | `~.` | gradient | 0.048 | 0.914 | -0.085 | 0.1 | 0.9 | ok |
| Fixed:Optimal@0.2 | 200 | `~.` | gradient | 0.047 | 0.953 | -0.021 | 0.0625 | 0.938 | ok |
| Fixed:Optimal@0.2 | 1000 | `~.` | gradient | 0.048 | 0.952 | 0.006 | 0.0525 | 0.948 | ok |
| Fixed:Optimal@0.2 | 50 | `~.` | lik_ratio | 0.045 | 0.923 | -0.085 | 0.1 | 0.9 | ok |
| Fixed:Optimal@0.2 | 200 | `~.` | lik_ratio | 0.046 | 0.954 | -0.021 | 0.0625 | 0.938 | ok |
| Fixed:Optimal@0.2 | 1000 | `~.` | lik_ratio | 0.049 | 0.951 | 0.006 | 0.0525 | 0.948 | ok |
| Fixed:Optimal@0.2 | 50 | `~.` | score | 0.034 | 0.953 | -0.085 | 0.1 | 0.9 | ok |
| Fixed:Optimal@0.2 | 200 | `~.` | score | 0.046 | 0.954 | -0.021 | 0.0625 | 0.938 | ok |
| Fixed:Optimal@0.2 | 1000 | `~.` | score | 0.048 | 0.952 | 0.006 | 0.0525 | 0.948 | ok |
| Fixed:Optimal@0.2 | 50 | `~.` | wald | 0.071 | 0.929 | -0.085 | 0.1 | 0.9 | ok |
| Fixed:Optimal@0.2 | 200 | `~.` | wald | 0.061 | 0.939 | -0.021 | 0.0625 | 0.938 | ok |
| Fixed:Optimal@0.2 | 1000 | `~.` | wald | 0.049 | 0.951 | 0.006 | 0.0525 | 0.948 | ok |
| Fixed:Optimal@0.2 | 50 | `~1` | gradient | 0.039 | 0.957 | -0.17 | 0.1 | 0.9 | ok |
| Fixed:Optimal@0.2 | 200 | `~1` | gradient | 0.027 | 0.973 | -0.051 | 0.135 | 0.865 | ok |
| Fixed:Optimal@0.2 | 1000 | `~1` | gradient | 0.011 | 0.989 | -0.0051 | 0.13 | 0.87 | ok |
| Fixed:Optimal@0.2 | 50 | `~1` | lik_ratio | 0.031 | 0.959 | -0.17 | 0.1 | 0.9 | ok |
| Fixed:Optimal@0.2 | 200 | `~1` | lik_ratio | 0.025 | 0.975 | -0.051 | 0.13 | 0.87 | ok |
| Fixed:Optimal@0.2 | 1000 | `~1` | lik_ratio | 0.011 | 0.989 | -0.0051 | 0.13 | 0.87 | ok |
| Fixed:Optimal@0.2 | 50 | `~1` | score | 0.019 | 0.978 | -0.17 | 0.1 | 0.9 | ok |
| Fixed:Optimal@0.2 | 200 | `~1` | score | 0.022 | 0.978 | -0.051 | 0.135 | 0.865 | ok |
| Fixed:Optimal@0.2 | 1000 | `~1` | score | 0.011 | 0.989 | -0.0051 | 0.125 | 0.875 | ok |
| Fixed:Optimal@0.2 | 50 | `~1` | wald | 0.034 | 0.966 | -0.17 | 0.1 | 0.9 | ok |
| Fixed:Optimal@0.2 | 200 | `~1` | wald | 0.029 | 0.971 | -0.051 | 0.0625 | 0.938 | ok |
| Fixed:Optimal@0.2 | 1000 | `~1` | wald | 0.012 | 0.988 | -0.0051 | 0.0525 | 0.948 | ok |
| Fixed:OptimalBlocks | 50 | `~.` | gradient | 0.044 | 0.951 | -0.038 | 0.1 | 0.9 | ok |
| Fixed:OptimalBlocks | 200 | `~.` | gradient | 0.044 | 0.956 | -0.032 | 0.0625 | 0.938 | ok |
| Fixed:OptimalBlocks | 1000 | `~.` | gradient | 0.045 | 0.955 | 0.072 | 0.0525 | 0.948 | ok |
| Fixed:OptimalBlocks | 50 | `~.` | lik_ratio | 0.043 | 0.953 | -0.038 | 0.1 | 0.9 | ok |
| Fixed:OptimalBlocks | 200 | `~.` | lik_ratio | 0.044 | 0.956 | -0.032 | 0.0625 | 0.938 | ok |
| Fixed:OptimalBlocks | 1000 | `~.` | lik_ratio | 0.045 | 0.955 | 0.072 | 0.0525 | 0.948 | ok |
| Fixed:OptimalBlocks | 50 | `~.` | rand | 0.053 |  | -0.038 | 0.05 | 0.95 | ok |
| Fixed:OptimalBlocks | 200 | `~.` | rand | 0.046 |  | -0.032 | 0.05 | 0.95 | ok |
| Fixed:OptimalBlocks | 1000 | `~.` | rand | 0.045 |  | 0.072 | 0.05 | 0.95 | ok |
| Fixed:OptimalBlocks | 50 | `~.` | score | 0.043 | 0.957 | -0.038 | 0.1 | 0.9 | ok |
| Fixed:OptimalBlocks | 200 | `~.` | score | 0.043 | 0.957 | -0.032 | 0.0625 | 0.938 | ok |
| Fixed:OptimalBlocks | 1000 | `~.` | score | 0.045 | 0.955 | 0.072 | 0.0525 | 0.948 | ok |
| Fixed:OptimalBlocks | 50 | `~.` | wald | 0.057 | 0.943 | -0.038 | 0.1 | 0.9 | ok |
| Fixed:OptimalBlocks | 200 | `~.` | wald | 0.046 | 0.954 | -0.032 | 0.0625 | 0.938 | ok |
| Fixed:OptimalBlocks | 1000 | `~.` | wald | 0.045 | 0.955 | 0.072 | 0.0525 | 0.948 | ok |
| Fixed:OptimalBlocks | 50 | `~1` | gradient | 0.04 | 0.958 | -0.0039 | 0.18 | 0.82 | ok |
| Fixed:OptimalBlocks | 200 | `~1` | gradient | 0.024 | 0.976 | -0.065 | 0.155 | 0.845 | ok |
| Fixed:OptimalBlocks | 1000 | `~1` | gradient | 0.025 | 0.975 | 0.059 | 0.145 | 0.855 | ok |
| Fixed:OptimalBlocks | 50 | `~1` | lik_ratio | 0.036 | 0.963 | -0.0039 | 0.175 | 0.825 | ok |
| Fixed:OptimalBlocks | 200 | `~1` | lik_ratio | 0.024 | 0.976 | -0.065 | 0.155 | 0.845 | ok |
| Fixed:OptimalBlocks | 1000 | `~1` | lik_ratio | 0.025 | 0.975 | 0.059 | 0.145 | 0.855 | ok |
| Fixed:OptimalBlocks | 50 | `~1` | rand | 0.045 |  | -0.0039 | 0.05 | 0.95 | ok |
| Fixed:OptimalBlocks | 200 | `~1` | rand | 0.046 |  | -0.065 | 0.05 | 0.95 | ok |
| Fixed:OptimalBlocks | 1000 | `~1` | rand | 0.053 |  | 0.059 | 0.05 | 0.95 | ok |
| Fixed:OptimalBlocks | 50 | `~1` | score | 0.033 | 0.967 | -0.0039 | 0.175 | 0.825 | ok |
| Fixed:OptimalBlocks | 200 | `~1` | score | 0.023 | 0.977 | -0.065 | 0.155 | 0.845 | ok |
| Fixed:OptimalBlocks | 1000 | `~1` | score | 0.025 | 0.975 | 0.059 | 0.145 | 0.855 | ok |
| Fixed:OptimalBlocks | 50 | `~1` | wald | 0.048 | 0.952 | -0.0039 | 0.1 | 0.9 | ok |
| Fixed:OptimalBlocks | 200 | `~1` | wald | 0.025 | 0.975 | -0.065 | 0.0625 | 0.938 | ok |
| Fixed:OptimalBlocks | 1000 | `~1` | wald | 0.025 | 0.975 | 0.059 | 0.0525 | 0.948 | ok |
| Fixed:OptimalBlocks@0.2 | 50 | `~.` | gradient | 0.0451 | 0.917 | -0.09 | 0.1 | 0.9 | ok |
| Fixed:OptimalBlocks@0.2 | 200 | `~.` | gradient | 0.047 | 0.953 | -0.047 | 0.0625 | 0.938 | ok |
| Fixed:OptimalBlocks@0.2 | 1000 | `~.` | gradient | 0.044 | 0.956 | 0.017 | 0.0525 | 0.948 | ok |
| Fixed:OptimalBlocks@0.2 | 50 | `~.` | lik_ratio | 0.0431 | 0.922 | -0.09 | 0.1 | 0.9 | ok |
| Fixed:OptimalBlocks@0.2 | 200 | `~.` | lik_ratio | 0.046 | 0.954 | -0.047 | 0.0625 | 0.938 | ok |
| Fixed:OptimalBlocks@0.2 | 1000 | `~.` | lik_ratio | 0.045 | 0.955 | 0.017 | 0.0525 | 0.948 | ok |
| Fixed:OptimalBlocks@0.2 | 50 | `~.` | rand | 0.043 |  | -0.09 | 0.05 | 0.95 | ok |
| Fixed:OptimalBlocks@0.2 | 200 | `~.` | rand | 0.038 |  | -0.047 | 0.05 | 0.95 | ok |
| Fixed:OptimalBlocks@0.2 | 1000 | `~.` | rand | 0.049 |  | 0.017 | 0.05 | 0.95 | ok |
| Fixed:OptimalBlocks@0.2 | 50 | `~.` | score | 0.0381 | 0.946 | -0.09 | 0.1 | 0.9 | ok |
| Fixed:OptimalBlocks@0.2 | 200 | `~.` | score | 0.039 | 0.961 | -0.047 | 0.0625 | 0.938 | ok |
| Fixed:OptimalBlocks@0.2 | 1000 | `~.` | score | 0.048 | 0.952 | 0.017 | 0.0525 | 0.948 | ok |
| Fixed:OptimalBlocks@0.2 | 50 | `~.` | wald | 0.0621 | 0.938 | -0.09 | 0.1 | 0.9 | ok |
| Fixed:OptimalBlocks@0.2 | 200 | `~.` | wald | 0.042 | 0.958 | -0.047 | 0.0625 | 0.938 | ok |
| Fixed:OptimalBlocks@0.2 | 1000 | `~.` | wald | 0.053 | 0.947 | 0.017 | 0.0525 | 0.948 | ok |
| Fixed:OptimalBlocks@0.2 | 50 | `~1` | gradient | 0.04 | 0.95 | -0.086 | 0.185 | 0.815 | ok |
| Fixed:OptimalBlocks@0.2 | 200 | `~1` | gradient | 0.044 | 0.958 | -0.055 | 0.175 | 0.825 | ok |
| Fixed:OptimalBlocks@0.2 | 1000 | `~1` | gradient | 0.022 | 0.978 | 0.0046 | 0.13 | 0.87 | ok |
| Fixed:OptimalBlocks@0.2 | 50 | `~1` | lik_ratio | 0.034 | 0.953 | -0.086 | 0.175 | 0.825 | ok |
| Fixed:OptimalBlocks@0.2 | 200 | `~1` | lik_ratio | 0.041 | 0.959 | -0.055 | 0.175 | 0.825 | ok |
| Fixed:OptimalBlocks@0.2 | 1000 | `~1` | lik_ratio | 0.021 | 0.979 | 0.0046 | 0.13 | 0.87 | ok |
| Fixed:OptimalBlocks@0.2 | 50 | `~1` | rand | 0.033 |  | -0.086 | 0.05 | 0.95 | ok |
| Fixed:OptimalBlocks@0.2 | 200 | `~1` | rand | 0.051 |  | -0.055 | 0.05 | 0.95 | ok |
| Fixed:OptimalBlocks@0.2 | 1000 | `~1` | rand | 0.048 |  | 0.0046 | 0.05 | 0.95 | ok |
| Fixed:OptimalBlocks@0.2 | 50 | `~1` | score | 0.022 | 0.976 | -0.086 | 0.18 | 0.82 | ok |
| Fixed:OptimalBlocks@0.2 | 200 | `~1` | score | 0.041 | 0.959 | -0.055 | 0.175 | 0.825 | ok |
| Fixed:OptimalBlocks@0.2 | 1000 | `~1` | score | 0.022 | 0.978 | 0.0046 | 0.13 | 0.87 | ok |
| Fixed:OptimalBlocks@0.2 | 50 | `~1` | wald | 0.045 | 0.955 | -0.086 | 0.1 | 0.9 | ok |
| Fixed:OptimalBlocks@0.2 | 200 | `~1` | wald | 0.039 | 0.961 | -0.055 | 0.0625 | 0.938 | ok |
| Fixed:OptimalBlocks@0.2 | 1000 | `~1` | wald | 0.023 | 0.977 | 0.0046 | 0.0525 | 0.948 | ok |
| Fixed:Rerandomization | 50 | `~.` | gradient | 0.0531 | 0.941 | 0.059 | 0.1 | 0.9 | ok |
| Fixed:Rerandomization | 200 | `~.` | gradient | 0.055 | 0.945 | -0.0026 | 0.0625 | 0.938 | ok |
| Fixed:Rerandomization | 1000 | `~.` | gradient | 0.044 | 0.956 | -0.031 | 0.0525 | 0.948 | ok |
| Fixed:Rerandomization | 50 | `~.` | lik_ratio | 0.0521 | 0.942 | 0.059 | 0.1 | 0.9 | ok |
| Fixed:Rerandomization | 200 | `~.` | lik_ratio | 0.055 | 0.945 | -0.0026 | 0.0625 | 0.938 | ok |
| Fixed:Rerandomization | 1000 | `~.` | lik_ratio | 0.044 | 0.956 | -0.031 | 0.0525 | 0.948 | ok |
| Fixed:Rerandomization | 50 | `~.` | rand | 0.055 |  | 0.059 | 0.05 | 0.95 | ok |
| Fixed:Rerandomization | 200 | `~.` | rand | 0.061 |  | -0.0026 | 0.05 | 0.95 | ok |
| Fixed:Rerandomization | 1000 | `~.` | rand | 0.045 |  | -0.031 | 0.05 | 0.95 | ok |
| Fixed:Rerandomization | 50 | `~.` | score | 0.0521 | 0.948 | 0.059 | 0.1 | 0.9 | ok |
| Fixed:Rerandomization | 200 | `~.` | score | 0.056 | 0.944 | -0.0026 | 0.0625 | 0.938 | ok |
| Fixed:Rerandomization | 1000 | `~.` | score | 0.044 | 0.956 | -0.031 | 0.0525 | 0.948 | ok |
| Fixed:Rerandomization | 50 | `~.` | wald | 0.0531 | 0.947 | 0.059 | 0.1 | 0.9 | ok |
| Fixed:Rerandomization | 200 | `~.` | wald | 0.055 | 0.945 | -0.0026 | 0.0625 | 0.938 | ok |
| Fixed:Rerandomization | 1000 | `~.` | wald | 0.044 | 0.956 | -0.031 | 0.0525 | 0.948 | ok |
| Fixed:Rerandomization | 50 | `~1` | gradient | 0.027 | 0.971 | 0.045 | 0.225 | 0.775 | ok |
| Fixed:Rerandomization | 200 | `~1` | gradient | 0.033 | 0.967 | 0.0009 | 0.195 | 0.805 | ok |
| Fixed:Rerandomization | 1000 | `~1` | gradient | 0.021 | 0.979 | -0.039 | 0.21 | 0.79 | ok |
| Fixed:Rerandomization | 50 | `~1` | lik_ratio | 0.025 | 0.973 | 0.045 | 0.22 | 0.78 | ok |
| Fixed:Rerandomization | 200 | `~1` | lik_ratio | 0.033 | 0.967 | 0.0009 | 0.195 | 0.805 | ok |
| Fixed:Rerandomization | 1000 | `~1` | lik_ratio | 0.021 | 0.979 | -0.039 | 0.21 | 0.79 | ok |
| Fixed:Rerandomization | 50 | `~1` | rand | 0.042 |  | 0.045 | 0.05 | 0.95 | ok |
| Fixed:Rerandomization | 200 | `~1` | rand | 0.054 |  | 0.0009 | 0.05 | 0.95 | ok |
| Fixed:Rerandomization | 1000 | `~1` | rand | 0.044 |  | -0.039 | 0.05 | 0.95 | ok |
| Fixed:Rerandomization | 50 | `~1` | score | 0.025 | 0.975 | 0.045 | 0.22 | 0.78 | ok |
| Fixed:Rerandomization | 200 | `~1` | score | 0.033 | 0.967 | 0.0009 | 0.195 | 0.805 | ok |
| Fixed:Rerandomization | 1000 | `~1` | score | 0.021 | 0.979 | -0.039 | 0.205 | 0.795 | ok |
| Fixed:Rerandomization | 50 | `~1` | wald | 0.038 | 0.962 | 0.045 | 0.1 | 0.9 | ok |
| Fixed:Rerandomization | 200 | `~1` | wald | 0.035 | 0.965 | 0.0009 | 0.0625 | 0.938 | ok |
| Fixed:Rerandomization | 1000 | `~1` | wald | 0.022 | 0.978 | -0.039 | 0.0525 | 0.948 | ok |
| Fixed:Rerandomization@0.2 | 50 | `~.` | gradient | 0.043 | 0.916 | 0.0063 | 0.1 | 0.9 | ok |
| Fixed:Rerandomization@0.2 | 200 | `~.` | gradient | 0.046 | 0.954 | 0.002 | 0.0625 | 0.938 | ok |
| Fixed:Rerandomization@0.2 | 1000 | `~.` | gradient | 0.043 | 0.957 | -0.025 | 0.0525 | 0.948 | ok |
| Fixed:Rerandomization@0.2 | 50 | `~.` | lik_ratio | 0.043 | 0.923 | 0.0063 | 0.1 | 0.9 | ok |
| Fixed:Rerandomization@0.2 | 200 | `~.` | lik_ratio | 0.044 | 0.956 | 0.002 | 0.0625 | 0.938 | ok |
| Fixed:Rerandomization@0.2 | 1000 | `~.` | lik_ratio | 0.044 | 0.956 | -0.025 | 0.0525 | 0.948 | ok |
| Fixed:Rerandomization@0.2 | 50 | `~.` | rand | 0.045 |  | 0.0063 | 0.05 | 0.95 | ok |
| Fixed:Rerandomization@0.2 | 200 | `~.` | rand | 0.038 |  | 0.002 | 0.05 | 0.95 | ok |
| Fixed:Rerandomization@0.2 | 1000 | `~.` | rand | 0.036 |  | -0.025 | 0.05 | 0.95 | ok |
| Fixed:Rerandomization@0.2 | 50 | `~.` | score | 0.038 | 0.95 | 0.0063 | 0.1 | 0.9 | ok |
| Fixed:Rerandomization@0.2 | 200 | `~.` | score | 0.047 | 0.953 | 0.002 | 0.0625 | 0.938 | ok |
| Fixed:Rerandomization@0.2 | 1000 | `~.` | score | 0.045 | 0.955 | -0.025 | 0.0525 | 0.948 | ok |
| Fixed:Rerandomization@0.2 | 50 | `~.` | wald | 0.066 | 0.934 | 0.0063 | 0.1 | 0.9 | ok |
| Fixed:Rerandomization@0.2 | 200 | `~.` | wald | 0.051 | 0.949 | 0.002 | 0.0625 | 0.938 | ok |
| Fixed:Rerandomization@0.2 | 1000 | `~.` | wald | 0.044 | 0.956 | -0.025 | 0.0525 | 0.948 | ok |
| Fixed:Rerandomization@0.2 | 50 | `~1` | gradient | 0.036 | 0.95 | -0.085 | 0.24 | 0.76 | ok |
| Fixed:Rerandomization@0.2 | 200 | `~1` | gradient | 0.029 | 0.973 | -0.042 | 0.205 | 0.795 | ok |
| Fixed:Rerandomization@0.2 | 1000 | `~1` | gradient | 0.026 | 0.974 | -0.041 | 0.195 | 0.805 | ok |
| Fixed:Rerandomization@0.2 | 50 | `~1` | lik_ratio | 0.029 | 0.951 | -0.085 | 0.23 | 0.77 | ok |
| Fixed:Rerandomization@0.2 | 200 | `~1` | lik_ratio | 0.029 | 0.971 | -0.042 | 0.205 | 0.795 | ok |
| Fixed:Rerandomization@0.2 | 1000 | `~1` | lik_ratio | 0.022 | 0.978 | -0.041 | 0.2 | 0.8 | ok |
| Fixed:Rerandomization@0.2 | 50 | `~1` | rand | 0.045 |  | -0.085 | 0.05 | 0.95 | ok |
| Fixed:Rerandomization@0.2 | 200 | `~1` | rand | 0.047 |  | -0.042 | 0.05 | 0.95 | ok |
| Fixed:Rerandomization@0.2 | 1000 | `~1` | rand | 0.043 |  | -0.041 | 0.05 | 0.95 | ok |
| Fixed:Rerandomization@0.2 | 50 | `~1` | score | 0.022 | 0.974 | -0.085 | 0.22 | 0.78 | ok |
| Fixed:Rerandomization@0.2 | 200 | `~1` | score | 0.023 | 0.977 | -0.042 | 0.2 | 0.8 | ok |
| Fixed:Rerandomization@0.2 | 1000 | `~1` | score | 0.023 | 0.977 | -0.041 | 0.2 | 0.8 | ok |
| Fixed:Rerandomization@0.2 | 50 | `~1` | wald | 0.045 | 0.955 | -0.085 | 0.1 | 0.9 | ok |
| Fixed:Rerandomization@0.2 | 200 | `~1` | wald | 0.027 | 0.973 | -0.042 | 0.0625 | 0.938 | ok |
| Fixed:Rerandomization@0.2 | 1000 | `~1` | wald | 0.027 | 0.973 | -0.041 | 0.0525 | 0.948 | ok |
| SeqOneByOne:Atkinson | 50 | `~.` | gradient | 0.052 | 0.947 | 0.058 | 0.1 | 0.9 | ok |
| SeqOneByOne:Atkinson | 200 | `~.` | gradient | 0.053 | 0.947 | -0.011 | 0.0625 | 0.938 | ok |
| SeqOneByOne:Atkinson | 1000 | `~.` | gradient | 0.042 | 0.958 | 0.028 | 0.0525 | 0.948 | ok |
| SeqOneByOne:Atkinson | 50 | `~.` | lik_ratio | 0.052 | 0.948 | 0.058 | 0.1 | 0.9 | ok |
| SeqOneByOne:Atkinson | 200 | `~.` | lik_ratio | 0.053 | 0.947 | -0.011 | 0.0625 | 0.938 | ok |
| SeqOneByOne:Atkinson | 1000 | `~.` | lik_ratio | 0.041 | 0.959 | 0.028 | 0.0525 | 0.948 | ok |
| SeqOneByOne:Atkinson | 50 | `~.` | rand | 0.051 |  | 0.058 | 0.05 | 0.95 | ok |
| SeqOneByOne:Atkinson | 200 | `~.` | rand | 0.052 |  | -0.011 | 0.05 | 0.95 | ok |
| SeqOneByOne:Atkinson | 1000 | `~.` | rand | 0.041 |  | 0.028 | 0.05 | 0.95 | ok |
| SeqOneByOne:Atkinson | 50 | `~.` | score | 0.05 | 0.95 | 0.058 | 0.1 | 0.9 | ok |
| SeqOneByOne:Atkinson | 200 | `~.` | score | 0.053 | 0.947 | -0.011 | 0.0625 | 0.938 | ok |
| SeqOneByOne:Atkinson | 1000 | `~.` | score | 0.041 | 0.959 | 0.028 | 0.0525 | 0.948 | ok |
| SeqOneByOne:Atkinson | 50 | `~.` | wald | 0.06 | 0.94 | 0.058 | 0.1 | 0.9 | ok |
| SeqOneByOne:Atkinson | 200 | `~.` | wald | 0.055 | 0.945 | -0.011 | 0.0625 | 0.938 | ok |
| SeqOneByOne:Atkinson | 1000 | `~.` | wald | 0.042 | 0.958 | 0.028 | 0.0525 | 0.948 | ok |
| SeqOneByOne:Atkinson | 50 | `~1` | gradient | 0.023 | 0.977 | 0.057 | 0.1 | 0.9 | ok |
| SeqOneByOne:Atkinson | 200 | `~1` | gradient | 0.024 | 0.976 | 0.017 | 0.165 | 0.835 | ok |
| SeqOneByOne:Atkinson | 1000 | `~1` | gradient | 0.017 | 0.983 | 0.029 | 0.14 | 0.86 | ok |
| SeqOneByOne:Atkinson | 50 | `~1` | lik_ratio | 0.021 | 0.979 | 0.057 | 0.1 | 0.9 | ok |
| SeqOneByOne:Atkinson | 200 | `~1` | lik_ratio | 0.023 | 0.977 | 0.017 | 0.165 | 0.835 | ok |
| SeqOneByOne:Atkinson | 1000 | `~1` | lik_ratio | 0.017 | 0.983 | 0.029 | 0.14 | 0.86 | ok |
| SeqOneByOne:Atkinson | 50 | `~1` | rand | 0.051 |  | 0.057 | 0.05 | 0.95 | ok |
| SeqOneByOne:Atkinson | 200 | `~1` | rand | 0.048 |  | 0.017 | 0.05 | 0.95 | ok |
| SeqOneByOne:Atkinson | 1000 | `~1` | rand | 0.049 |  | 0.029 | 0.05 | 0.95 | ok |
| SeqOneByOne:Atkinson | 50 | `~1` | score | 0.019 | 0.981 | 0.057 | 0.1 | 0.9 | ok |
| SeqOneByOne:Atkinson | 200 | `~1` | score | 0.023 | 0.977 | 0.017 | 0.165 | 0.835 | ok |
| SeqOneByOne:Atkinson | 1000 | `~1` | score | 0.017 | 0.983 | 0.029 | 0.14 | 0.86 | ok |
| SeqOneByOne:Atkinson | 50 | `~1` | wald | 0.041 | 0.959 | 0.057 | 0.1 | 0.9 | ok |
| SeqOneByOne:Atkinson | 200 | `~1` | wald | 0.026 | 0.974 | 0.017 | 0.0625 | 0.938 | ok |
| SeqOneByOne:Atkinson | 1000 | `~1` | wald | 0.016 | 0.984 | 0.029 | 0.0525 | 0.948 | ok |
| SeqOneByOne:Bernoulli | 50 | `~.` | gradient | 0.053 | 0.945 | 0.013 | 0.1 | 0.9 | ok |
| SeqOneByOne:Bernoulli | 200 | `~.` | gradient | 0.048 | 0.952 | -0.0055 | 0.0625 | 0.938 | ok |
| SeqOneByOne:Bernoulli | 1000 | `~.` | gradient | 0.047 | 0.953 | -0.025 | 0.0525 | 0.948 | ok |
| SeqOneByOne:Bernoulli | 50 | `~.` | lik_ratio | 0.052 | 0.948 | 0.013 | 0.1 | 0.9 | ok |
| SeqOneByOne:Bernoulli | 200 | `~.` | lik_ratio | 0.047 | 0.953 | -0.0055 | 0.0625 | 0.938 | ok |
| SeqOneByOne:Bernoulli | 1000 | `~.` | lik_ratio | 0.047 | 0.953 | -0.025 | 0.0525 | 0.948 | ok |
| SeqOneByOne:Bernoulli | 50 | `~.` | rand | 0.053 |  | 0.013 | 0.05 | 0.95 | ok |
| SeqOneByOne:Bernoulli | 200 | `~.` | rand | 0.05 |  | -0.0055 | 0.05 | 0.95 | ok |
| SeqOneByOne:Bernoulli | 1000 | `~.` | rand | 0.044 |  | -0.025 | 0.05 | 0.95 | ok |
| SeqOneByOne:Bernoulli | 50 | `~.` | score | 0.048 | 0.952 | 0.013 | 0.1 | 0.9 | ok |
| SeqOneByOne:Bernoulli | 200 | `~.` | score | 0.048 | 0.952 | -0.0055 | 0.0625 | 0.938 | ok |
| SeqOneByOne:Bernoulli | 1000 | `~.` | score | 0.048 | 0.952 | -0.025 | 0.0525 | 0.948 | ok |
| SeqOneByOne:Bernoulli | 50 | `~.` | wald | 0.061 | 0.939 | 0.013 | 0.1 | 0.9 | ok |
| SeqOneByOne:Bernoulli | 200 | `~.` | wald | 0.05 | 0.95 | -0.0055 | 0.0625 | 0.938 | ok |
| SeqOneByOne:Bernoulli | 1000 | `~.` | wald | 0.047 | 0.953 | -0.025 | 0.0525 | 0.948 | ok |
| SeqOneByOne:Bernoulli | 50 | `~1` | gradient | 0.044 | 0.951 | 0.0087 | 0.205 | 0.795 | ok |
| SeqOneByOne:Bernoulli | 200 | `~1` | gradient | 0.047 | 0.953 | -0.017 | 0.195 | 0.805 | ok |
| SeqOneByOne:Bernoulli | 1000 | `~1` | gradient | 0.065 | 0.935 | -0.018 | 0.22 | 0.78 | ok |
| SeqOneByOne:Bernoulli | 50 | `~1` | lik_ratio | 0.044 | 0.953 | 0.0087 | 0.205 | 0.795 | ok |
| SeqOneByOne:Bernoulli | 200 | `~1` | lik_ratio | 0.047 | 0.953 | -0.017 | 0.195 | 0.805 | ok |
| SeqOneByOne:Bernoulli | 1000 | `~1` | lik_ratio | 0.064 | 0.936 | -0.018 | 0.22 | 0.78 | ok |
| SeqOneByOne:Bernoulli | 50 | `~1` | rand | 0.042 |  | 0.0087 | 0.05 | 0.95 | ok |
| SeqOneByOne:Bernoulli | 200 | `~1` | rand | 0.041 |  | -0.017 | 0.05 | 0.95 | ok |
| SeqOneByOne:Bernoulli | 1000 | `~1` | rand | 0.059 |  | -0.018 | 0.05 | 0.95 | ok |
| SeqOneByOne:Bernoulli | 50 | `~1` | score | 0.043 | 0.957 | 0.0087 | 0.205 | 0.795 | ok |
| SeqOneByOne:Bernoulli | 200 | `~1` | score | 0.048 | 0.952 | -0.017 | 0.195 | 0.805 | ok |
| SeqOneByOne:Bernoulli | 1000 | `~1` | score | 0.063 | 0.937 | -0.018 | 0.22 | 0.78 | ok |
| SeqOneByOne:Bernoulli | 50 | `~1` | wald | 0.056 | 0.944 | 0.0087 | 0.1 | 0.9 | ok |
| SeqOneByOne:Bernoulli | 200 | `~1` | wald | 0.047 | 0.953 | -0.017 | 0.0625 | 0.938 | ok |
| SeqOneByOne:Bernoulli | 1000 | `~1` | wald | 0.067 | 0.933 | -0.018 | 0.0525 | 0.948 | ok |
| SeqOneByOne:Bernoulli@0.2 | 50 | `~.` | gradient | 0.042 | 0.896 | -0.041 | 0.1 | 0.9 | ok |
| SeqOneByOne:Bernoulli@0.2 | 200 | `~.` | gradient | 0.053 | 0.948 | -0.051 | 0.0625 | 0.938 | ok |
| SeqOneByOne:Bernoulli@0.2 | 1000 | `~.` | gradient | 0.054 | 0.946 | -0.049 | 0.0525 | 0.948 | ok |
| SeqOneByOne:Bernoulli@0.2 | 50 | `~.` | lik_ratio | 0.038 | 0.898 | -0.041 | 0.1 | 0.9 | ok |
| SeqOneByOne:Bernoulli@0.2 | 200 | `~.` | lik_ratio | 0.049 | 0.952 | -0.051 | 0.0625 | 0.938 | ok |
| SeqOneByOne:Bernoulli@0.2 | 1000 | `~.` | lik_ratio | 0.054 | 0.946 | -0.049 | 0.0525 | 0.948 | ok |
| SeqOneByOne:Bernoulli@0.2 | 50 | `~.` | rand | 0.046 |  | -0.041 | 0.05 | 0.95 | ok |
| SeqOneByOne:Bernoulli@0.2 | 200 | `~.` | rand | 0.046 |  | -0.051 | 0.05 | 0.95 | ok |
| SeqOneByOne:Bernoulli@0.2 | 1000 | `~.` | rand | 0.048 |  | -0.049 | 0.05 | 0.95 | ok |
| SeqOneByOne:Bernoulli@0.2 | 50 | `~.` | score | 0.036 | 0.933 | -0.041 | 0.1 | 0.9 | ok |
| SeqOneByOne:Bernoulli@0.2 | 200 | `~.` | score | 0.044 | 0.956 | -0.051 | 0.0625 | 0.938 | ok |
| SeqOneByOne:Bernoulli@0.2 | 1000 | `~.` | score | 0.053 | 0.947 | -0.049 | 0.0525 | 0.948 | ok |
| SeqOneByOne:Bernoulli@0.2 | 50 | `~.` | wald | 0.0761 | 0.924 | -0.041 | 0.1 | 0.9 | ok |
| SeqOneByOne:Bernoulli@0.2 | 200 | `~.` | wald | 0.047 | 0.953 | -0.051 | 0.0625 | 0.938 | ok |
| SeqOneByOne:Bernoulli@0.2 | 1000 | `~.` | wald | 0.051 | 0.949 | -0.049 | 0.0525 | 0.948 | ok |
| SeqOneByOne:Bernoulli@0.2 | 50 | `~1` | gradient | 0.0741 | 0.905 | -0.09 | 0.205 | 0.795 | ok |
| SeqOneByOne:Bernoulli@0.2 | 200 | `~1` | gradient | 0.068 | 0.937 | -0.098 | 0.215 | 0.785 | ok |
| SeqOneByOne:Bernoulli@0.2 | 1000 | `~1` | gradient | 0.062 | 0.938 | -0.051 | 0.225 | 0.775 | ok |
| SeqOneByOne:Bernoulli@0.2 | 50 | `~1` | lik_ratio | 0.0581 | 0.91 | -0.09 | 0.2 | 0.8 | ok |
| SeqOneByOne:Bernoulli@0.2 | 200 | `~1` | lik_ratio | 0.067 | 0.936 | -0.098 | 0.22 | 0.78 | ok |
| SeqOneByOne:Bernoulli@0.2 | 1000 | `~1` | lik_ratio | 0.063 | 0.937 | -0.051 | 0.225 | 0.775 | ok |
| SeqOneByOne:Bernoulli@0.2 | 50 | `~1` | rand | 0.049 |  | -0.09 | 0.05 | 0.95 | ok |
| SeqOneByOne:Bernoulli@0.2 | 200 | `~1` | rand | 0.053 |  | -0.098 | 0.05 | 0.95 | ok |
| SeqOneByOne:Bernoulli@0.2 | 1000 | `~1` | rand | 0.058 |  | -0.051 | 0.05 | 0.95 | ok |
| SeqOneByOne:Bernoulli@0.2 | 50 | `~1` | score | 0.04 | 0.94 | -0.09 | 0.19 | 0.81 | ok |
| SeqOneByOne:Bernoulli@0.2 | 200 | `~1` | score | 0.06 | 0.94 | -0.098 | 0.22 | 0.78 | ok |
| SeqOneByOne:Bernoulli@0.2 | 1000 | `~1` | score | 0.061 | 0.939 | -0.051 | 0.22 | 0.78 | ok |
| SeqOneByOne:Bernoulli@0.2 | 50 | `~1` | wald | 0.0841 | 0.916 | -0.09 | 0.1 | 0.9 | ok |
| SeqOneByOne:Bernoulli@0.2 | 200 | `~1` | wald | 0.063 | 0.937 | -0.098 | 0.0625 | 0.938 | ok |
| SeqOneByOne:Bernoulli@0.2 | 1000 | `~1` | wald | 0.062 | 0.938 | -0.051 | 0.0525 | 0.948 | ok |
| SeqOneByOne:Efron | 50 | `~.` | gradient | 0.047 | 0.949 | -0.007 | 0.1 | 0.9 | ok |
| SeqOneByOne:Efron | 200 | `~.` | gradient | 0.037 | 0.963 | 0.012 | 0.0625 | 0.938 | ok |
| SeqOneByOne:Efron | 1000 | `~.` | gradient | 0.059 | 0.941 | -0.05 | 0.0525 | 0.948 | ok |
| SeqOneByOne:Efron | 50 | `~.` | lik_ratio | 0.047 | 0.949 | -0.007 | 0.1 | 0.9 | ok |
| SeqOneByOne:Efron | 200 | `~.` | lik_ratio | 0.037 | 0.963 | 0.012 | 0.0625 | 0.938 | ok |
| SeqOneByOne:Efron | 1000 | `~.` | lik_ratio | 0.059 | 0.941 | -0.05 | 0.0525 | 0.948 | ok |
| SeqOneByOne:Efron | 50 | `~.` | rand | 0.051 |  | -0.007 | 0.05 | 0.95 | ok |
| SeqOneByOne:Efron | 200 | `~.` | rand | 0.039 |  | 0.012 | 0.05 | 0.95 | ok |
| SeqOneByOne:Efron | 1000 | `~.` | rand | 0.05 |  | -0.05 | 0.05 | 0.95 | ok |
| SeqOneByOne:Efron | 50 | `~.` | score | 0.046 | 0.954 | -0.007 | 0.1 | 0.9 | ok |
| SeqOneByOne:Efron | 200 | `~.` | score | 0.037 | 0.963 | 0.012 | 0.0625 | 0.938 | ok |
| SeqOneByOne:Efron | 1000 | `~.` | score | 0.059 | 0.941 | -0.05 | 0.0525 | 0.948 | ok |
| SeqOneByOne:Efron | 50 | `~.` | wald | 0.0561 | 0.944 | -0.007 | 0.1 | 0.9 | ok |
| SeqOneByOne:Efron | 200 | `~.` | wald | 0.039 | 0.961 | 0.012 | 0.0625 | 0.938 | ok |
| SeqOneByOne:Efron | 1000 | `~.` | wald | 0.059 | 0.941 | -0.05 | 0.0525 | 0.948 | ok |
| SeqOneByOne:Efron | 50 | `~1` | gradient | 0.052 | 0.946 | -0.014 | 0.205 | 0.795 | ok |
| SeqOneByOne:Efron | 200 | `~1` | gradient | 0.045 | 0.955 | 0.017 | 0.195 | 0.805 | ok |
| SeqOneByOne:Efron | 1000 | `~1` | gradient | 0.051 | 0.949 | -0.029 | 0.205 | 0.795 | ok |
| SeqOneByOne:Efron | 50 | `~1` | lik_ratio | 0.05 | 0.947 | -0.014 | 0.205 | 0.795 | ok |
| SeqOneByOne:Efron | 200 | `~1` | lik_ratio | 0.045 | 0.955 | 0.017 | 0.195 | 0.805 | ok |
| SeqOneByOne:Efron | 1000 | `~1` | lik_ratio | 0.05 | 0.95 | -0.029 | 0.205 | 0.795 | ok |
| SeqOneByOne:Efron | 50 | `~1` | rand | 0.041 |  | -0.014 | 0.05 | 0.95 | ok |
| SeqOneByOne:Efron | 200 | `~1` | rand | 0.047 |  | 0.017 | 0.05 | 0.95 | ok |
| SeqOneByOne:Efron | 1000 | `~1` | rand | 0.049 |  | -0.029 | 0.05 | 0.95 | ok |
| SeqOneByOne:Efron | 50 | `~1` | score | 0.044 | 0.956 | -0.014 | 0.205 | 0.795 | ok |
| SeqOneByOne:Efron | 200 | `~1` | score | 0.045 | 0.955 | 0.017 | 0.195 | 0.805 | ok |
| SeqOneByOne:Efron | 1000 | `~1` | score | 0.05 | 0.95 | -0.029 | 0.205 | 0.795 | ok |
| SeqOneByOne:Efron | 50 | `~1` | wald | 0.059 | 0.941 | -0.014 | 0.1 | 0.9 | ok |
| SeqOneByOne:Efron | 200 | `~1` | wald | 0.048 | 0.952 | 0.017 | 0.0625 | 0.938 | ok |
| SeqOneByOne:Efron | 1000 | `~1` | wald | 0.052 | 0.948 | -0.029 | 0.0525 | 0.948 | ok |
| SeqOneByOne:iBCRD | 50 | `~.` | gradient | 0.042 | 0.954 | -0.0032 | 0.1 | 0.9 | ok |
| SeqOneByOne:iBCRD | 200 | `~.` | gradient | 0.048 | 0.952 | -0.028 | 0.0625 | 0.938 | ok |
| SeqOneByOne:iBCRD | 1000 | `~.` | gradient | 0.062 | 0.938 | 0.027 | 0.0525 | 0.948 | ok |
| SeqOneByOne:iBCRD | 50 | `~.` | lik_ratio | 0.041 | 0.956 | -0.0032 | 0.1 | 0.9 | ok |
| SeqOneByOne:iBCRD | 200 | `~.` | lik_ratio | 0.048 | 0.952 | -0.028 | 0.0625 | 0.938 | ok |
| SeqOneByOne:iBCRD | 1000 | `~.` | lik_ratio | 0.062 | 0.938 | 0.027 | 0.0525 | 0.948 | ok |
| SeqOneByOne:iBCRD | 50 | `~.` | rand | 0.044 |  | -0.0032 | 0.05 | 0.95 | ok |
| SeqOneByOne:iBCRD | 200 | `~.` | rand | 0.043 |  | -0.028 | 0.05 | 0.95 | ok |
| SeqOneByOne:iBCRD | 1000 | `~.` | rand | 0.06 |  | 0.027 | 0.05 | 0.95 | ok |
| SeqOneByOne:iBCRD | 50 | `~.` | score | 0.042 | 0.958 | -0.0032 | 0.1 | 0.9 | ok |
| SeqOneByOne:iBCRD | 200 | `~.` | score | 0.048 | 0.952 | -0.028 | 0.0625 | 0.938 | ok |
| SeqOneByOne:iBCRD | 1000 | `~.` | score | 0.062 | 0.938 | 0.027 | 0.0525 | 0.948 | ok |
| SeqOneByOne:iBCRD | 50 | `~.` | wald | 0.053 | 0.947 | -0.0032 | 0.1 | 0.9 | ok |
| SeqOneByOne:iBCRD | 200 | `~.` | wald | 0.047 | 0.953 | -0.028 | 0.0625 | 0.938 | ok |
| SeqOneByOne:iBCRD | 1000 | `~.` | wald | 0.062 | 0.938 | 0.027 | 0.0525 | 0.948 | ok |
| SeqOneByOne:iBCRD | 50 | `~1` | gradient | 0.055 | 0.94 | -0.016 | 0.23 | 0.77 | ok |
| SeqOneByOne:iBCRD | 200 | `~1` | gradient | 0.064 | 0.936 | -0.03 | 0.225 | 0.775 | ok |
| SeqOneByOne:iBCRD | 1000 | `~1` | gradient | 0.055 | 0.945 | 0.021 | 0.22 | 0.78 | ok |
| SeqOneByOne:iBCRD | 50 | `~1` | lik_ratio | 0.052 | 0.943 | -0.016 | 0.225 | 0.775 | ok |
| SeqOneByOne:iBCRD | 200 | `~1` | lik_ratio | 0.063 | 0.937 | -0.03 | 0.225 | 0.775 | ok |
| SeqOneByOne:iBCRD | 1000 | `~1` | lik_ratio | 0.054 | 0.946 | 0.021 | 0.22 | 0.78 | ok |
| SeqOneByOne:iBCRD | 50 | `~1` | rand | 0.043 |  | -0.016 | 0.05 | 0.95 | ok |
| SeqOneByOne:iBCRD | 200 | `~1` | rand | 0.059 |  | -0.03 | 0.05 | 0.95 | ok |
| SeqOneByOne:iBCRD | 1000 | `~1` | rand | 0.052 |  | 0.021 | 0.05 | 0.95 | ok |
| SeqOneByOne:iBCRD | 50 | `~1` | score | 0.05 | 0.95 | -0.016 | 0.22 | 0.78 | ok |
| SeqOneByOne:iBCRD | 200 | `~1` | score | 0.062 | 0.938 | -0.03 | 0.225 | 0.775 | ok |
| SeqOneByOne:iBCRD | 1000 | `~1` | score | 0.054 | 0.946 | 0.021 | 0.22 | 0.78 | ok |
| SeqOneByOne:iBCRD | 50 | `~1` | wald | 0.06 | 0.94 | -0.016 | 0.1 | 0.9 | ok |
| SeqOneByOne:iBCRD | 200 | `~1` | wald | 0.069 | 0.931 | -0.03 | 0.0625 | 0.938 | ok |
| SeqOneByOne:iBCRD | 1000 | `~1` | wald | 0.056 | 0.944 | 0.021 | 0.0525 | 0.948 | ok |
| SeqOneByOne:iBCRD@0.2 | 50 | `~.` | gradient | 0.044 | 0.905 | -0.075 | 0.1 | 0.9 | ok |
| SeqOneByOne:iBCRD@0.2 | 200 | `~.` | gradient | 0.051 | 0.949 | -0.045 | 0.0625 | 0.938 | ok |
| SeqOneByOne:iBCRD@0.2 | 1000 | `~.` | gradient | 0.055 | 0.945 | -0.044 | 0.0525 | 0.948 | ok |
| SeqOneByOne:iBCRD@0.2 | 50 | `~.` | lik_ratio | 0.042 | 0.912 | -0.075 | 0.1 | 0.9 | ok |
| SeqOneByOne:iBCRD@0.2 | 200 | `~.` | lik_ratio | 0.051 | 0.949 | -0.045 | 0.0625 | 0.938 | ok |
| SeqOneByOne:iBCRD@0.2 | 1000 | `~.` | lik_ratio | 0.056 | 0.944 | -0.044 | 0.0525 | 0.948 | ok |
| SeqOneByOne:iBCRD@0.2 | 50 | `~.` | rand | 0.041 |  | -0.075 | 0.05 | 0.95 | ok |
| SeqOneByOne:iBCRD@0.2 | 200 | `~.` | rand | 0.045 |  | -0.045 | 0.05 | 0.95 | ok |
| SeqOneByOne:iBCRD@0.2 | 1000 | `~.` | rand | 0.051 |  | -0.044 | 0.05 | 0.95 | ok |
| SeqOneByOne:iBCRD@0.2 | 50 | `~.` | score | 0.038 | 0.942 | -0.075 | 0.1 | 0.9 | ok |
| SeqOneByOne:iBCRD@0.2 | 200 | `~.` | score | 0.05 | 0.95 | -0.045 | 0.0625 | 0.938 | ok |
| SeqOneByOne:iBCRD@0.2 | 1000 | `~.` | score | 0.054 | 0.946 | -0.044 | 0.0525 | 0.948 | ok |
| SeqOneByOne:iBCRD@0.2 | 50 | `~.` | wald | 0.072 | 0.928 | -0.075 | 0.1 | 0.9 | ok |
| SeqOneByOne:iBCRD@0.2 | 200 | `~.` | wald | 0.049 | 0.951 | -0.045 | 0.0625 | 0.938 | ok |
| SeqOneByOne:iBCRD@0.2 | 1000 | `~.` | wald | 0.053 | 0.947 | -0.044 | 0.0525 | 0.948 | ok |
| SeqOneByOne:iBCRD@0.2 | 50 | `~1` | gradient | 0.074 | 0.918 | -0.098 | 0.2 | 0.8 | ok |
| SeqOneByOne:iBCRD@0.2 | 200 | `~1` | gradient | 0.066 | 0.936 | -0.084 | 0.215 | 0.785 | ok |
| SeqOneByOne:iBCRD@0.2 | 1000 | `~1` | gradient | 0.068 | 0.932 | -0.044 | 0.215 | 0.785 | ok |
| SeqOneByOne:iBCRD@0.2 | 50 | `~1` | lik_ratio | 0.058 | 0.924 | -0.098 | 0.19 | 0.81 | ok |
| SeqOneByOne:iBCRD@0.2 | 200 | `~1` | lik_ratio | 0.065 | 0.937 | -0.084 | 0.21 | 0.79 | ok |
| SeqOneByOne:iBCRD@0.2 | 1000 | `~1` | lik_ratio | 0.068 | 0.932 | -0.044 | 0.215 | 0.785 | ok |
| SeqOneByOne:iBCRD@0.2 | 50 | `~1` | rand | 0.044 |  | -0.098 | 0.05 | 0.95 | ok |
| SeqOneByOne:iBCRD@0.2 | 200 | `~1` | rand | 0.063 |  | -0.084 | 0.05 | 0.95 | ok |
| SeqOneByOne:iBCRD@0.2 | 1000 | `~1` | rand | 0.066 |  | -0.044 | 0.05 | 0.95 | ok |
| SeqOneByOne:iBCRD@0.2 | 50 | `~1` | score | 0.043 | 0.956 | -0.098 | 0.19 | 0.81 | ok |
| SeqOneByOne:iBCRD@0.2 | 200 | `~1` | score | 0.066 | 0.934 | -0.084 | 0.21 | 0.79 | ok |
| SeqOneByOne:iBCRD@0.2 | 1000 | `~1` | score | 0.069 | 0.931 | -0.044 | 0.21 | 0.79 | ok |
| SeqOneByOne:iBCRD@0.2 | 50 | `~1` | wald | 0.073 | 0.927 | -0.098 | 0.1 | 0.9 | ok |
| SeqOneByOne:iBCRD@0.2 | 200 | `~1` | wald | 0.068 | 0.932 | -0.084 | 0.0625 | 0.938 | ok |
| SeqOneByOne:iBCRD@0.2 | 1000 | `~1` | wald | 0.068 | 0.932 | -0.044 | 0.05 | 0.95 | ok |
| SeqOneByOne:KK14 | 50 | `~.` | gradient | 0.048 | 0.95 | 0.019 | 0.1 | 0.9 | ok |
| SeqOneByOne:KK14 | 200 | `~.` | gradient | 0.062 | 0.938 | 0.036 | 0.0625 | 0.938 | ok |
| SeqOneByOne:KK14 | 1000 | `~.` | gradient | 0.059 | 0.941 | -0.0061 | 0.0525 | 0.948 | ok |
| SeqOneByOne:KK14 | 50 | `~.` | lik_ratio | 0.048 | 0.95 | 0.019 | 0.1 | 0.9 | ok |
| SeqOneByOne:KK14 | 200 | `~.` | lik_ratio | 0.062 | 0.938 | 0.036 | 0.0625 | 0.938 | ok |
| SeqOneByOne:KK14 | 1000 | `~.` | lik_ratio | 0.059 | 0.941 | -0.0061 | 0.0525 | 0.948 | ok |
| SeqOneByOne:KK14 | 50 | `~.` | rand | 0.054 |  | 0.019 | 0.05 | 0.95 | ok |
| SeqOneByOne:KK14 | 200 | `~.` | rand | 0.066 |  | 0.036 | 0.05 | 0.95 | ok |
| SeqOneByOne:KK14 | 1000 | `~.` | rand | 0.053 |  | -0.0061 | 0.05 | 0.95 | ok |
| SeqOneByOne:KK14 | 50 | `~.` | score | 0.048 | 0.952 | 0.019 | 0.1 | 0.9 | ok |
| SeqOneByOne:KK14 | 200 | `~.` | score | 0.061 | 0.939 | 0.036 | 0.0625 | 0.938 | ok |
| SeqOneByOne:KK14 | 1000 | `~.` | score | 0.059 | 0.941 | -0.0061 | 0.0525 | 0.948 | ok |
| SeqOneByOne:KK14 | 50 | `~.` | wald | 0.044 | 0.956 | 0.019 | 0.1 | 0.9 | ok |
| SeqOneByOne:KK14 | 200 | `~.` | wald | 0.061 | 0.939 | 0.036 | 0.0625 | 0.938 | ok |
| SeqOneByOne:KK14 | 1000 | `~.` | wald | 0.061 | 0.939 | -0.0061 | 0.0525 | 0.948 | ok |
| SeqOneByOne:KK14 | 50 | `~1` | gradient | 0.029 | 0.972 | 0.044 | 0.18 | 0.82 | ok |
| SeqOneByOne:KK14 | 200 | `~1` | gradient | 0.02 | 0.98 | 0.023 | 0.16 | 0.84 | ok |
| SeqOneByOne:KK14 | 1000 | `~1` | gradient | 0.016 | 0.984 | -0.0041 | 0.12 | 0.88 | ok |
| SeqOneByOne:KK14 | 50 | `~1` | lik_ratio | 0.028 | 0.972 | 0.044 | 0.18 | 0.82 | ok |
| SeqOneByOne:KK14 | 200 | `~1` | lik_ratio | 0.019 | 0.981 | 0.023 | 0.16 | 0.84 | ok |
| SeqOneByOne:KK14 | 1000 | `~1` | lik_ratio | 0.016 | 0.984 | -0.0041 | 0.12 | 0.88 | ok |
| SeqOneByOne:KK14 | 50 | `~1` | rand | 0.039 |  | 0.044 | 0.05 | 0.95 | ok |
| SeqOneByOne:KK14 | 200 | `~1` | rand | 0.05 |  | 0.023 | 0.05 | 0.95 | ok |
| SeqOneByOne:KK14 | 1000 | `~1` | rand | 0.051 |  | -0.0041 | 0.05 | 0.95 | ok |
| SeqOneByOne:KK14 | 50 | `~1` | score | 0.026 | 0.974 | 0.044 | 0.18 | 0.82 | ok |
| SeqOneByOne:KK14 | 200 | `~1` | score | 0.019 | 0.981 | 0.023 | 0.16 | 0.84 | ok |
| SeqOneByOne:KK14 | 1000 | `~1` | score | 0.016 | 0.984 | -0.0041 | 0.12 | 0.88 | ok |
| SeqOneByOne:KK14 | 50 | `~1` | wald | 0.048 | 0.952 | 0.044 | 0.1 | 0.9 | ok |
| SeqOneByOne:KK14 | 200 | `~1` | wald | 0.053 | 0.947 | 0.023 | 0.0625 | 0.938 | ok |
| SeqOneByOne:KK14 | 1000 | `~1` | wald | 0.056 | 0.944 | -0.0041 | 0.0525 | 0.948 | ok |
| SeqOneByOne:KK21 | 50 | `~.` | gradient | 0.041 | 0.957 | 0.026 | 0.1 | 0.9 | ok |
| SeqOneByOne:KK21 | 200 | `~.` | gradient | 0.065 | 0.935 | 0.079 | 0.0625 | 0.938 | ok |
| SeqOneByOne:KK21 | 1000 | `~.` | gradient | 0.05 | 0.95 | -0.025 | 0.0525 | 0.948 | ok |
| SeqOneByOne:KK21 | 50 | `~.` | lik_ratio | 0.041 | 0.958 | 0.026 | 0.1 | 0.9 | ok |
| SeqOneByOne:KK21 | 200 | `~.` | lik_ratio | 0.064 | 0.936 | 0.079 | 0.0625 | 0.938 | ok |
| SeqOneByOne:KK21 | 1000 | `~.` | lik_ratio | 0.05 | 0.95 | -0.025 | 0.0525 | 0.948 | ok |
| SeqOneByOne:KK21 | 50 | `~.` | rand | 0.044 |  | 0.026 | 0.05 | 0.95 | ok |
| SeqOneByOne:KK21 | 200 | `~.` | rand | 0.058 |  | 0.079 | 0.05 | 0.95 | ok |
| SeqOneByOne:KK21 | 1000 | `~.` | rand | 0.051 |  | -0.025 | 0.05 | 0.95 | ok |
| SeqOneByOne:KK21 | 50 | `~.` | score | 0.041 | 0.959 | 0.026 | 0.1 | 0.9 | ok |
| SeqOneByOne:KK21 | 200 | `~.` | score | 0.065 | 0.935 | 0.079 | 0.0625 | 0.938 | ok |
| SeqOneByOne:KK21 | 1000 | `~.` | score | 0.05 | 0.95 | -0.025 | 0.0525 | 0.948 | ok |
| SeqOneByOne:KK21 | 50 | `~.` | wald | 0.036 | 0.964 | 0.026 | 0.1 | 0.9 | ok |
| SeqOneByOne:KK21 | 200 | `~.` | wald | 0.064 | 0.936 | 0.079 | 0.0625 | 0.938 | ok |
| SeqOneByOne:KK21 | 1000 | `~.` | wald | 0.052 | 0.948 | -0.025 | 0.0525 | 0.948 | ok |
| SeqOneByOne:KK21 | 50 | `~1` | gradient | 0.02 | 0.976 | 0.057 | 0.1 | 0.9 | ok |
| SeqOneByOne:KK21 | 200 | `~1` | gradient | 0.019 | 0.981 | 0.052 | 0.14 | 0.86 | ok |
| SeqOneByOne:KK21 | 1000 | `~1` | gradient | 0.015 | 0.985 | -0.023 | 0.115 | 0.885 | ok |
| SeqOneByOne:KK21 | 50 | `~1` | lik_ratio | 0.019 | 0.98 | 0.057 | 0.1 | 0.9 | ok |
| SeqOneByOne:KK21 | 200 | `~1` | lik_ratio | 0.019 | 0.981 | 0.052 | 0.14 | 0.86 | ok |
| SeqOneByOne:KK21 | 1000 | `~1` | lik_ratio | 0.015 | 0.985 | -0.023 | 0.115 | 0.885 | ok |
| SeqOneByOne:KK21 | 50 | `~1` | rand | 0.043 |  | 0.057 | 0.05 | 0.95 | ok |
| SeqOneByOne:KK21 | 200 | `~1` | rand | 0.049 |  | 0.052 | 0.05 | 0.95 | ok |
| SeqOneByOne:KK21 | 1000 | `~1` | rand | 0.054 |  | -0.023 | 0.05 | 0.95 | ok |
| SeqOneByOne:KK21 | 50 | `~1` | score | 0.018 | 0.982 | 0.057 | 0.1 | 0.9 | ok |
| SeqOneByOne:KK21 | 200 | `~1` | score | 0.019 | 0.981 | 0.052 | 0.14 | 0.86 | ok |
| SeqOneByOne:KK21 | 1000 | `~1` | score | 0.015 | 0.985 | -0.023 | 0.115 | 0.885 | ok |
| SeqOneByOne:KK21 | 50 | `~1` | wald | 0.05 | 0.95 | 0.057 | 0.1 | 0.9 | ok |
| SeqOneByOne:KK21 | 200 | `~1` | wald | 0.051 | 0.949 | 0.052 | 0.0625 | 0.938 | ok |
| SeqOneByOne:KK21 | 1000 | `~1` | wald | 0.051 | 0.949 | -0.023 | 0.0525 | 0.948 | ok |
| SeqOneByOne:KK21stepwise | 50 | `~.` | gradient | 0.038 | 0.959 | 0.028 | 0.1 | 0.9 | ok |
| SeqOneByOne:KK21stepwise | 200 | `~.` | gradient | 0.054 | 0.946 | 0.061 | 0.0625 | 0.938 | ok |
| SeqOneByOne:KK21stepwise | 1000 | `~.` | gradient | 0.041 | 0.959 | 0.018 | 0.0525 | 0.948 | ok |
| SeqOneByOne:KK21stepwise | 50 | `~.` | lik_ratio | 0.037 | 0.961 | 0.028 | 0.1 | 0.9 | ok |
| SeqOneByOne:KK21stepwise | 200 | `~.` | lik_ratio | 0.052 | 0.948 | 0.061 | 0.0625 | 0.938 | ok |
| SeqOneByOne:KK21stepwise | 1000 | `~.` | lik_ratio | 0.041 | 0.959 | 0.018 | 0.0525 | 0.948 | ok |
| SeqOneByOne:KK21stepwise | 50 | `~.` | rand | 0.038 |  | 0.028 | 0.05 | 0.95 | ok |
| SeqOneByOne:KK21stepwise | 200 | `~.` | rand | 0.052 |  | 0.061 | 0.05 | 0.95 | ok |
| SeqOneByOne:KK21stepwise | 1000 | `~.` | rand | 0.041 |  | 0.018 | 0.05 | 0.95 | ok |
| SeqOneByOne:KK21stepwise | 50 | `~.` | score | 0.037 | 0.963 | 0.028 | 0.1 | 0.9 | ok |
| SeqOneByOne:KK21stepwise | 200 | `~.` | score | 0.052 | 0.948 | 0.061 | 0.0625 | 0.938 | ok |
| SeqOneByOne:KK21stepwise | 1000 | `~.` | score | 0.041 | 0.959 | 0.018 | 0.0525 | 0.948 | ok |
| SeqOneByOne:KK21stepwise | 50 | `~.` | wald | 0.035 | 0.965 | 0.028 | 0.1 | 0.9 | ok |
| SeqOneByOne:KK21stepwise | 200 | `~.` | wald | 0.051 | 0.949 | 0.061 | 0.0625 | 0.938 | ok |
| SeqOneByOne:KK21stepwise | 1000 | `~.` | wald | 0.044 | 0.956 | 0.018 | 0.0525 | 0.948 | ok |
| SeqOneByOne:KK21stepwise | 50 | `~1` | gradient | 0.022 | 0.976 | 0.062 | 0.1 | 0.9 | ok |
| SeqOneByOne:KK21stepwise | 200 | `~1` | gradient | 0.022 | 0.978 | 0.052 | 0.145 | 0.855 | ok |
| SeqOneByOne:KK21stepwise | 1000 | `~1` | gradient | 0.013 | 0.987 | -0.0053 | 0.115 | 0.885 | ok |
| SeqOneByOne:KK21stepwise | 50 | `~1` | lik_ratio | 0.021 | 0.979 | 0.062 | 0.1 | 0.9 | ok |
| SeqOneByOne:KK21stepwise | 200 | `~1` | lik_ratio | 0.021 | 0.979 | 0.052 | 0.14 | 0.86 | ok |
| SeqOneByOne:KK21stepwise | 1000 | `~1` | lik_ratio | 0.013 | 0.987 | -0.0053 | 0.11 | 0.89 | ok |
| SeqOneByOne:KK21stepwise | 50 | `~1` | rand | 0.044 |  | 0.062 | 0.05 | 0.95 | ok |
| SeqOneByOne:KK21stepwise | 200 | `~1` | rand | 0.052 |  | 0.052 | 0.05 | 0.95 | ok |
| SeqOneByOne:KK21stepwise | 1000 | `~1` | rand | 0.043 |  | -0.0053 | 0.05 | 0.95 | ok |
| SeqOneByOne:KK21stepwise | 50 | `~1` | score | 0.021 | 0.979 | 0.062 | 0.1 | 0.9 | ok |
| SeqOneByOne:KK21stepwise | 200 | `~1` | score | 0.02 | 0.98 | 0.052 | 0.14 | 0.86 | ok |
| SeqOneByOne:KK21stepwise | 1000 | `~1` | score | 0.013 | 0.987 | -0.0053 | 0.11 | 0.89 | ok |
| SeqOneByOne:KK21stepwise | 50 | `~1` | wald | 0.042 | 0.958 | 0.062 | 0.1 | 0.9 | ok |
| SeqOneByOne:KK21stepwise | 200 | `~1` | wald | 0.053 | 0.947 | 0.052 | 0.0625 | 0.938 | ok |
| SeqOneByOne:KK21stepwise | 1000 | `~1` | wald | 0.045 | 0.955 | -0.0053 | 0.0525 | 0.948 | ok |
| SeqOneByOne:PocockSimon | 50 | `~.` | gradient | 0.051 | 0.947 | 0.021 | 0.1 | 0.9 | ok |
| SeqOneByOne:PocockSimon | 200 | `~.` | gradient | 0.061 | 0.939 | -0.00069 | 0.0625 | 0.938 | ok |
| SeqOneByOne:PocockSimon | 1000 | `~.` | gradient | 0.043 | 0.957 | 0.049 | 0.0525 | 0.948 | ok |
| SeqOneByOne:PocockSimon | 50 | `~.` | lik_ratio | 0.051 | 0.948 | 0.021 | 0.1 | 0.9 | ok |
| SeqOneByOne:PocockSimon | 200 | `~.` | lik_ratio | 0.061 | 0.939 | -0.00069 | 0.0625 | 0.938 | ok |
| SeqOneByOne:PocockSimon | 1000 | `~.` | lik_ratio | 0.043 | 0.957 | 0.049 | 0.0525 | 0.948 | ok |
| SeqOneByOne:PocockSimon | 50 | `~.` | rand | 0.048 |  | 0.021 | 0.05 | 0.95 | ok |
| SeqOneByOne:PocockSimon | 200 | `~.` | rand | 0.06 |  | -0.00069 | 0.05 | 0.95 | ok |
| SeqOneByOne:PocockSimon | 1000 | `~.` | rand | 0.045 |  | 0.049 | 0.05 | 0.95 | ok |
| SeqOneByOne:PocockSimon | 50 | `~.` | score | 0.05 | 0.95 | 0.021 | 0.1 | 0.9 | ok |
| SeqOneByOne:PocockSimon | 200 | `~.` | score | 0.061 | 0.939 | -0.00069 | 0.0625 | 0.938 | ok |
| SeqOneByOne:PocockSimon | 1000 | `~.` | score | 0.043 | 0.957 | 0.049 | 0.0525 | 0.948 | ok |
| SeqOneByOne:PocockSimon | 50 | `~.` | wald | 0.054 | 0.946 | 0.021 | 0.1 | 0.9 | ok |
| SeqOneByOne:PocockSimon | 200 | `~.` | wald | 0.061 | 0.939 | -0.00069 | 0.0625 | 0.938 | ok |
| SeqOneByOne:PocockSimon | 1000 | `~.` | wald | 0.044 | 0.956 | 0.049 | 0.0525 | 0.948 | ok |
| SeqOneByOne:PocockSimon | 50 | `~1` | gradient | 0.037 | 0.961 | 0.04 | 0.185 | 0.815 | ok |
| SeqOneByOne:PocockSimon | 200 | `~1` | gradient | 0.045 | 0.955 | 0.015 | 0.195 | 0.805 | ok |
| SeqOneByOne:PocockSimon | 1000 | `~1` | gradient | 0.051 | 0.949 | 0.019 | 0.205 | 0.795 | ok |
| SeqOneByOne:PocockSimon | 50 | `~1` | lik_ratio | 0.036 | 0.964 | 0.04 | 0.185 | 0.815 | ok |
| SeqOneByOne:PocockSimon | 200 | `~1` | lik_ratio | 0.043 | 0.957 | 0.015 | 0.195 | 0.805 | ok |
| SeqOneByOne:PocockSimon | 1000 | `~1` | lik_ratio | 0.051 | 0.949 | 0.019 | 0.205 | 0.795 | ok |
| SeqOneByOne:PocockSimon | 50 | `~1` | rand | 0.042 |  | 0.04 | 0.05 | 0.95 | ok |
| SeqOneByOne:PocockSimon | 200 | `~1` | rand | 0.048 |  | 0.015 | 0.05 | 0.95 | ok |
| SeqOneByOne:PocockSimon | 1000 | `~1` | rand | 0.057 |  | 0.019 | 0.05 | 0.95 | ok |
| SeqOneByOne:PocockSimon | 50 | `~1` | score | 0.035 | 0.965 | 0.04 | 0.185 | 0.815 | ok |
| SeqOneByOne:PocockSimon | 200 | `~1` | score | 0.043 | 0.957 | 0.015 | 0.195 | 0.805 | ok |
| SeqOneByOne:PocockSimon | 1000 | `~1` | score | 0.051 | 0.949 | 0.019 | 0.205 | 0.795 | ok |
| SeqOneByOne:PocockSimon | 50 | `~1` | wald | 0.053 | 0.947 | 0.04 | 0.1 | 0.9 | ok |
| SeqOneByOne:PocockSimon | 200 | `~1` | wald | 0.049 | 0.951 | 0.015 | 0.0625 | 0.938 | ok |
| SeqOneByOne:PocockSimon | 1000 | `~1` | wald | 0.054 | 0.946 | 0.019 | 0.0525 | 0.948 | ok |
| SeqOneByOne:RandomBlockSize | 50 | `~.` | gradient | 0.034 | 0.963 | 0.028 | 0.1 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize | 200 | `~.` | gradient | 0.047 | 0.953 | -0.013 | 0.0625 | 0.938 | ok |
| SeqOneByOne:RandomBlockSize | 1000 | `~.` | gradient | 0.047 | 0.953 | -0.038 | 0.0525 | 0.948 | ok |
| SeqOneByOne:RandomBlockSize | 50 | `~.` | lik_ratio | 0.033 | 0.964 | 0.028 | 0.1 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize | 200 | `~.` | lik_ratio | 0.047 | 0.953 | -0.013 | 0.0625 | 0.938 | ok |
| SeqOneByOne:RandomBlockSize | 1000 | `~.` | lik_ratio | 0.047 | 0.953 | -0.038 | 0.0525 | 0.948 | ok |
| SeqOneByOne:RandomBlockSize | 50 | `~.` | rand | 0.035 |  | 0.028 | 0.05 | 0.95 | ok |
| SeqOneByOne:RandomBlockSize | 200 | `~.` | rand | 0.046 |  | -0.013 | 0.05 | 0.95 | ok |
| SeqOneByOne:RandomBlockSize | 1000 | `~.` | rand | 0.043 |  | -0.038 | 0.05 | 0.95 | ok |
| SeqOneByOne:RandomBlockSize | 50 | `~.` | score | 0.032 | 0.968 | 0.028 | 0.1 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize | 200 | `~.` | score | 0.047 | 0.953 | -0.013 | 0.0625 | 0.938 | ok |
| SeqOneByOne:RandomBlockSize | 1000 | `~.` | score | 0.047 | 0.953 | -0.038 | 0.0525 | 0.948 | ok |
| SeqOneByOne:RandomBlockSize | 50 | `~.` | wald | 0.038 | 0.962 | 0.028 | 0.1 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize | 200 | `~.` | wald | 0.048 | 0.952 | -0.013 | 0.0625 | 0.938 | ok |
| SeqOneByOne:RandomBlockSize | 1000 | `~.` | wald | 0.045 | 0.955 | -0.038 | 0.0525 | 0.948 | ok |
| SeqOneByOne:RandomBlockSize | 50 | `~1` | gradient | 0.039 | 0.954 | 0.031 | 0.21 | 0.79 | ok |
| SeqOneByOne:RandomBlockSize | 200 | `~1` | gradient | 0.047 | 0.953 | 0.0014 | 0.195 | 0.805 | ok |
| SeqOneByOne:RandomBlockSize | 1000 | `~1` | gradient | 0.039 | 0.961 | 0.024 | 0.18 | 0.82 | ok |
| SeqOneByOne:RandomBlockSize | 50 | `~1` | lik_ratio | 0.037 | 0.96 | 0.031 | 0.21 | 0.79 | ok |
| SeqOneByOne:RandomBlockSize | 200 | `~1` | lik_ratio | 0.045 | 0.955 | 0.0014 | 0.195 | 0.805 | ok |
| SeqOneByOne:RandomBlockSize | 1000 | `~1` | lik_ratio | 0.039 | 0.961 | 0.024 | 0.18 | 0.82 | ok |
| SeqOneByOne:RandomBlockSize | 50 | `~1` | rand | 0.049 |  | 0.031 | 0.05 | 0.95 | ok |
| SeqOneByOne:RandomBlockSize | 200 | `~1` | rand | 0.053 |  | 0.0014 | 0.05 | 0.95 | ok |
| SeqOneByOne:RandomBlockSize | 1000 | `~1` | rand | 0.04 |  | 0.024 | 0.05 | 0.95 | ok |
| SeqOneByOne:RandomBlockSize | 50 | `~1` | score | 0.037 | 0.963 | 0.031 | 0.205 | 0.795 | ok |
| SeqOneByOne:RandomBlockSize | 200 | `~1` | score | 0.043 | 0.957 | 0.0014 | 0.195 | 0.805 | ok |
| SeqOneByOne:RandomBlockSize | 1000 | `~1` | score | 0.039 | 0.961 | 0.024 | 0.18 | 0.82 | ok |
| SeqOneByOne:RandomBlockSize | 50 | `~1` | wald | 0.066 | 0.934 | 0.031 | 0.1 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize | 200 | `~1` | wald | 0.054 | 0.946 | 0.0014 | 0.0625 | 0.938 | ok |
| SeqOneByOne:RandomBlockSize | 1000 | `~1` | wald | 0.041 | 0.959 | 0.024 | 0.0525 | 0.948 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | `~.` | gradient | 0.049 | 0.901 | -0.13 | 0.1 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | `~.` | gradient | 0.056 | 0.945 | -0.017 | 0.0625 | 0.938 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 1000 | `~.` | gradient | 0.048 | 0.952 | -0.066 | 0.0525 | 0.948 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | `~.` | lik_ratio | 0.042 | 0.904 | -0.13 | 0.1 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | `~.` | lik_ratio | 0.056 | 0.944 | -0.017 | 0.0625 | 0.938 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 1000 | `~.` | lik_ratio | 0.047 | 0.953 | -0.066 | 0.0525 | 0.948 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | `~.` | rand | 0.045 |  | -0.13 | 0.05 | 0.95 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | `~.` | rand | 0.056 |  | -0.017 | 0.05 | 0.95 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 1000 | `~.` | rand | 0.04 |  | -0.066 | 0.05 | 0.95 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | `~.` | score | 0.037 | 0.939 | -0.13 | 0.1 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | `~.` | score | 0.053 | 0.947 | -0.017 | 0.0625 | 0.938 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 1000 | `~.` | score | 0.046 | 0.954 | -0.066 | 0.0525 | 0.948 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | `~.` | wald | 0.071 | 0.929 | -0.13 | 0.1 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | `~.` | wald | 0.058 | 0.942 | -0.017 | 0.0625 | 0.938 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 1000 | `~.` | wald | 0.044 | 0.956 | -0.066 | 0.0525 | 0.948 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | `~1` | gradient | 0.074 | 0.912 | -0.16 | 0.2 | 0.8 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | `~1` | gradient | 0.055 | 0.946 | -0.018 | 0.205 | 0.795 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 1000 | `~1` | gradient | 0.037 | 0.963 | -0.063 | 0.19 | 0.81 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | `~1` | lik_ratio | 0.067 | 0.913 | -0.16 | 0.195 | 0.805 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | `~1` | lik_ratio | 0.055 | 0.946 | -0.018 | 0.205 | 0.795 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 1000 | `~1` | lik_ratio | 0.037 | 0.963 | -0.063 | 0.19 | 0.81 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | `~1` | rand | 0.051 |  | -0.16 | 0.05 | 0.95 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | `~1` | rand | 0.056 |  | -0.018 | 0.05 | 0.95 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 1000 | `~1` | rand | 0.039 |  | -0.063 | 0.05 | 0.95 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | `~1` | score | 0.05 | 0.948 | -0.16 | 0.185 | 0.815 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | `~1` | score | 0.052 | 0.948 | -0.018 | 0.205 | 0.795 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 1000 | `~1` | score | 0.037 | 0.963 | -0.063 | 0.19 | 0.81 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | `~1` | wald | 0.083 | 0.917 | -0.16 | 0.1 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | `~1` | wald | 0.061 | 0.939 | -0.018 | 0.0625 | 0.938 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 1000 | `~1` | wald | 0.038 | 0.962 | -0.063 | 0.0525 | 0.948 | ok |
| SeqOneByOne:SPBR | 50 | `~.` | gradient | 0.045 | 0.952 | -0.019 | 0.1 | 0.9 | ok |
| SeqOneByOne:SPBR | 200 | `~.` | gradient | 0.064 | 0.936 | 0.024 | 0.0625 | 0.938 | ok |
| SeqOneByOne:SPBR | 1000 | `~.` | gradient | 0.06 | 0.94 | -0.047 | 0.0525 | 0.948 | ok |
| SeqOneByOne:SPBR | 50 | `~.` | lik_ratio | 0.045 | 0.952 | -0.019 | 0.1 | 0.9 | ok |
| SeqOneByOne:SPBR | 200 | `~.` | lik_ratio | 0.064 | 0.936 | 0.024 | 0.0625 | 0.938 | ok |
| SeqOneByOne:SPBR | 1000 | `~.` | lik_ratio | 0.06 | 0.94 | -0.047 | 0.0525 | 0.948 | ok |
| SeqOneByOne:SPBR | 50 | `~.` | rand | 0.049 |  | -0.019 | 0.05 | 0.95 | ok |
| SeqOneByOne:SPBR | 200 | `~.` | rand | 0.06 |  | 0.024 | 0.05 | 0.95 | ok |
| SeqOneByOne:SPBR | 1000 | `~.` | rand | 0.047 |  | -0.047 | 0.05 | 0.95 | ok |
| SeqOneByOne:SPBR | 50 | `~.` | score | 0.041 | 0.959 | -0.019 | 0.1 | 0.9 | ok |
| SeqOneByOne:SPBR | 200 | `~.` | score | 0.063 | 0.937 | 0.024 | 0.0625 | 0.938 | ok |
| SeqOneByOne:SPBR | 1000 | `~.` | score | 0.06 | 0.94 | -0.047 | 0.0525 | 0.948 | ok |
| SeqOneByOne:SPBR | 50 | `~.` | wald | 0.057 | 0.943 | -0.019 | 0.1 | 0.9 | ok |
| SeqOneByOne:SPBR | 200 | `~.` | wald | 0.066 | 0.934 | 0.024 | 0.0625 | 0.938 | ok |
| SeqOneByOne:SPBR | 1000 | `~.` | wald | 0.06 | 0.94 | -0.047 | 0.0525 | 0.948 | ok |
| SeqOneByOne:SPBR | 50 | `~1` | gradient | 0.059 | 0.934 | -0.023 | 0.21 | 0.79 | ok |
| SeqOneByOne:SPBR | 200 | `~1` | gradient | 0.051 | 0.949 | 0.0021 | 0.2 | 0.8 | ok |
| SeqOneByOne:SPBR | 1000 | `~1` | gradient | 0.04 | 0.96 | -0.027 | 0.18 | 0.82 | ok |
| SeqOneByOne:SPBR | 50 | `~1` | lik_ratio | 0.055 | 0.938 | -0.023 | 0.205 | 0.795 | ok |
| SeqOneByOne:SPBR | 200 | `~1` | lik_ratio | 0.051 | 0.949 | 0.0021 | 0.2 | 0.8 | ok |
| SeqOneByOne:SPBR | 1000 | `~1` | lik_ratio | 0.04 | 0.96 | -0.027 | 0.18 | 0.82 | ok |
| SeqOneByOne:SPBR | 50 | `~1` | rand | 0.061 |  | -0.023 | 0.05 | 0.95 | ok |
| SeqOneByOne:SPBR | 200 | `~1` | rand | 0.051 |  | 0.0021 | 0.05 | 0.95 | ok |
| SeqOneByOne:SPBR | 1000 | `~1` | rand | 0.042 |  | -0.027 | 0.05 | 0.95 | ok |
| SeqOneByOne:SPBR | 50 | `~1` | score | 0.054 | 0.946 | -0.023 | 0.205 | 0.795 | ok |
| SeqOneByOne:SPBR | 200 | `~1` | score | 0.051 | 0.949 | 0.0021 | 0.2 | 0.8 | ok |
| SeqOneByOne:SPBR | 1000 | `~1` | score | 0.04 | 0.96 | -0.027 | 0.18 | 0.82 | ok |
| SeqOneByOne:SPBR | 50 | `~1` | wald | 0.072 | 0.928 | -0.023 | 0.1 | 0.9 | ok |
| SeqOneByOne:SPBR | 200 | `~1` | wald | 0.055 | 0.945 | 0.0021 | 0.0625 | 0.938 | ok |
| SeqOneByOne:SPBR | 1000 | `~1` | wald | 0.041 | 0.959 | -0.027 | 0.0525 | 0.948 | ok |
| SeqOneByOne:SPBR@0.2 | 50 | `~.` | gradient | 0.052 | 0.907 | -0.11 | 0.1 | 0.9 | ok |
| SeqOneByOne:SPBR@0.2 | 200 | `~.` | gradient | 0.06 | 0.94 | -0.057 | 0.0625 | 0.938 | ok |
| SeqOneByOne:SPBR@0.2 | 1000 | `~.` | gradient | 0.057 | 0.943 | -0.018 | 0.0525 | 0.948 | ok |
| SeqOneByOne:SPBR@0.2 | 50 | `~.` | lik_ratio | 0.051 | 0.912 | -0.11 | 0.1 | 0.9 | ok |
| SeqOneByOne:SPBR@0.2 | 200 | `~.` | lik_ratio | 0.058 | 0.942 | -0.057 | 0.0625 | 0.938 | ok |
| SeqOneByOne:SPBR@0.2 | 1000 | `~.` | lik_ratio | 0.057 | 0.943 | -0.018 | 0.0525 | 0.948 | ok |
| SeqOneByOne:SPBR@0.2 | 50 | `~.` | rand | 0.043 |  | -0.11 | 0.05 | 0.95 | ok |
| SeqOneByOne:SPBR@0.2 | 200 | `~.` | rand | 0.052 |  | -0.057 | 0.05 | 0.95 | ok |
| SeqOneByOne:SPBR@0.2 | 1000 | `~.` | rand | 0.054 |  | -0.018 | 0.05 | 0.95 | ok |
| SeqOneByOne:SPBR@0.2 | 50 | `~.` | score | 0.044 | 0.931 | -0.11 | 0.1 | 0.9 | ok |
| SeqOneByOne:SPBR@0.2 | 200 | `~.` | score | 0.053 | 0.947 | -0.057 | 0.0625 | 0.938 | ok |
| SeqOneByOne:SPBR@0.2 | 1000 | `~.` | score | 0.057 | 0.943 | -0.018 | 0.0525 | 0.948 | ok |
| SeqOneByOne:SPBR@0.2 | 50 | `~.` | wald | 0.071 | 0.929 | -0.11 | 0.1 | 0.9 | ok |
| SeqOneByOne:SPBR@0.2 | 200 | `~.` | wald | 0.057 | 0.943 | -0.057 | 0.0625 | 0.938 | ok |
| SeqOneByOne:SPBR@0.2 | 1000 | `~.` | wald | 0.051 | 0.949 | -0.018 | 0.0525 | 0.948 | ok |
| SeqOneByOne:SPBR@0.2 | 50 | `~1` | gradient | 0.064 | 0.911 | -0.13 | 0.215 | 0.785 | ok |
| SeqOneByOne:SPBR@0.2 | 200 | `~1` | gradient | 0.05 | 0.951 | -0.054 | 0.185 | 0.815 | ok |
| SeqOneByOne:SPBR@0.2 | 1000 | `~1` | gradient | 0.064 | 0.936 | -0.021 | 0.21 | 0.79 | ok |
| SeqOneByOne:SPBR@0.2 | 50 | `~1` | lik_ratio | 0.056 | 0.915 | -0.13 | 0.195 | 0.805 | ok |
| SeqOneByOne:SPBR@0.2 | 200 | `~1` | lik_ratio | 0.048 | 0.953 | -0.054 | 0.18 | 0.82 | ok |
| SeqOneByOne:SPBR@0.2 | 1000 | `~1` | lik_ratio | 0.064 | 0.936 | -0.021 | 0.21 | 0.79 | ok |
| SeqOneByOne:SPBR@0.2 | 50 | `~1` | rand | 0.039 |  | -0.13 | 0.05 | 0.95 | ok |
| SeqOneByOne:SPBR@0.2 | 200 | `~1` | rand | 0.052 |  | -0.054 | 0.05 | 0.95 | ok |
| SeqOneByOne:SPBR@0.2 | 1000 | `~1` | rand | 0.053 |  | -0.021 | 0.05 | 0.95 | ok |
| SeqOneByOne:SPBR@0.2 | 50 | `~1` | score | 0.044 | 0.949 | -0.13 | 0.185 | 0.815 | ok |
| SeqOneByOne:SPBR@0.2 | 200 | `~1` | score | 0.05 | 0.95 | -0.054 | 0.18 | 0.82 | ok |
| SeqOneByOne:SPBR@0.2 | 1000 | `~1` | score | 0.063 | 0.937 | -0.021 | 0.21 | 0.79 | ok |
| SeqOneByOne:SPBR@0.2 | 50 | `~1` | wald | 0.079 | 0.921 | -0.13 | 0.1 | 0.9 | ok |
| SeqOneByOne:SPBR@0.2 | 200 | `~1` | wald | 0.057 | 0.943 | -0.054 | 0.0625 | 0.938 | ok |
| SeqOneByOne:SPBR@0.2 | 1000 | `~1` | wald | 0.054 | 0.946 | -0.021 | 0.0525 | 0.948 | ok |
| SeqOneByOne:Urn | 50 | `~.` | gradient | 0.041 | 0.956 | 0.0077 | 0.1 | 0.9 | ok |
| SeqOneByOne:Urn | 200 | `~.` | gradient | 0.051 | 0.949 | -0.024 | 0.0625 | 0.938 | ok |
| SeqOneByOne:Urn | 1000 | `~.` | gradient | 0.061 | 0.939 | -0.0053 | 0.0525 | 0.948 | ok |
| SeqOneByOne:Urn | 50 | `~.` | lik_ratio | 0.04 | 0.957 | 0.0077 | 0.1 | 0.9 | ok |
| SeqOneByOne:Urn | 200 | `~.` | lik_ratio | 0.051 | 0.949 | -0.024 | 0.0625 | 0.938 | ok |
| SeqOneByOne:Urn | 1000 | `~.` | lik_ratio | 0.06 | 0.94 | -0.0053 | 0.0525 | 0.948 | ok |
| SeqOneByOne:Urn | 50 | `~.` | rand | 0.055 |  | 0.0077 | 0.05 | 0.95 | ok |
| SeqOneByOne:Urn | 200 | `~.` | rand | 0.046 |  | -0.024 | 0.05 | 0.95 | ok |
| SeqOneByOne:Urn | 1000 | `~.` | rand | 0.054 |  | -0.0053 | 0.05 | 0.95 | ok |
| SeqOneByOne:Urn | 50 | `~.` | score | 0.04 | 0.96 | 0.0077 | 0.1 | 0.9 | ok |
| SeqOneByOne:Urn | 200 | `~.` | score | 0.051 | 0.949 | -0.024 | 0.0625 | 0.938 | ok |
| SeqOneByOne:Urn | 1000 | `~.` | score | 0.06 | 0.94 | -0.0053 | 0.0525 | 0.948 | ok |
| SeqOneByOne:Urn | 50 | `~.` | wald | 0.048 | 0.952 | 0.0077 | 0.1 | 0.9 | ok |
| SeqOneByOne:Urn | 200 | `~.` | wald | 0.051 | 0.949 | -0.024 | 0.0625 | 0.938 | ok |
| SeqOneByOne:Urn | 1000 | `~.` | wald | 0.06 | 0.94 | -0.0053 | 0.0525 | 0.948 | ok |
| SeqOneByOne:Urn | 50 | `~1` | gradient | 0.046 | 0.948 | -0.0052 | 0.2 | 0.8 | ok |
| SeqOneByOne:Urn | 200 | `~1` | gradient | 0.052 | 0.948 | -0.015 | 0.225 | 0.775 | ok |
| SeqOneByOne:Urn | 1000 | `~1` | gradient | 0.059 | 0.941 | 0.014 | 0.21 | 0.79 | ok |
| SeqOneByOne:Urn | 50 | `~1` | lik_ratio | 0.044 | 0.956 | -0.0052 | 0.2 | 0.8 | ok |
| SeqOneByOne:Urn | 200 | `~1` | lik_ratio | 0.051 | 0.949 | -0.015 | 0.225 | 0.775 | ok |
| SeqOneByOne:Urn | 1000 | `~1` | lik_ratio | 0.059 | 0.941 | 0.014 | 0.21 | 0.79 | ok |
| SeqOneByOne:Urn | 50 | `~1` | rand | 0.04 |  | -0.0052 | 0.05 | 0.95 | ok |
| SeqOneByOne:Urn | 200 | `~1` | rand | 0.052 |  | -0.015 | 0.05 | 0.95 | ok |
| SeqOneByOne:Urn | 1000 | `~1` | rand | 0.057 |  | 0.014 | 0.05 | 0.95 | ok |
| SeqOneByOne:Urn | 50 | `~1` | score | 0.04 | 0.96 | -0.0052 | 0.195 | 0.805 | ok |
| SeqOneByOne:Urn | 200 | `~1` | score | 0.052 | 0.948 | -0.015 | 0.225 | 0.775 | ok |
| SeqOneByOne:Urn | 1000 | `~1` | score | 0.059 | 0.941 | 0.014 | 0.21 | 0.79 | ok |
| SeqOneByOne:Urn | 50 | `~1` | wald | 0.057 | 0.943 | -0.0052 | 0.1 | 0.9 | ok |
| SeqOneByOne:Urn | 200 | `~1` | wald | 0.053 | 0.947 | -0.015 | 0.0625 | 0.938 | ok |
| SeqOneByOne:Urn | 1000 | `~1` | wald | 0.06 | 0.94 | 0.014 | 0.0525 | 0.948 | ok |

Fit warnings: 227 cell(s) where a model-changing warning occurs in more than the summary's share of rows (see [Fit warnings](warnings.md)).

| design | n | effect | formula | procedure | model-changing (rows / replicates) |
|---|---|---|---|---|---|
| Fixed:Bernoulli | 50 | null | `~.` | gradient | boundary (227/1000) |
| Fixed:Bernoulli | 50 | null | `~.` | lik_ratio | boundary (227/1000) |
| Fixed:Bernoulli | 50 | null | `~.` | rand | boundary (227/1000) |
| Fixed:Bernoulli | 50 | null | `~.` | score | boundary (227/1000) |
| Fixed:Bernoulli | 50 | null | `~.` | wald | boundary (227/1000) |
| Fixed:Bernoulli@0.2 | 50 | null | `~.` | gradient | boundary (356/1000) |
| Fixed:Bernoulli@0.2 | 50 | null | `~.` | lik_ratio | boundary (356/1000) |
| Fixed:Bernoulli@0.2 | 50 | null | `~.` | rand | boundary (356/1000) |
| Fixed:Bernoulli@0.2 | 50 | null | `~.` | score | boundary (356/1000) |
| Fixed:Bernoulli@0.2 | 50 | null | `~.` | wald | boundary (356/1000) |
| Fixed:Bernoulli@0.2 | 50 | null | `~1` | gradient | boundary (231/1000) |
| Fixed:Bernoulli@0.2 | 50 | null | `~1` | lik_ratio | boundary (231/1000) |
| Fixed:Bernoulli@0.2 | 50 | null | `~1` | rand | boundary (231/1000) |
| Fixed:Bernoulli@0.2 | 50 | null | `~1` | score | boundary (231/1000) |
| Fixed:Bernoulli@0.2 | 50 | null | `~1` | wald | boundary (231/1000) |
| Fixed:BinaryMatch | 50 | null | `~.` | gradient | boundary (208/1000) |
| Fixed:BinaryMatch | 50 | null | `~.` | lik_ratio | boundary (208/1000) |
| Fixed:BinaryMatch | 50 | null | `~.` | rand | boundary (208/1000) |
| Fixed:BinaryMatch | 50 | null | `~.` | score | boundary (208/1000) |
| Fixed:BinaryMatch | 50 | null | `~.` | wald | boundary (208/1000) |
| Fixed:Blocking | 50 | null | `~.` | gradient | boundary (211/1000) |
| Fixed:Blocking | 50 | null | `~.` | lik_ratio | boundary (211/1000) |
| Fixed:Blocking | 50 | null | `~.` | rand | boundary (211/1000) |
| Fixed:Blocking | 50 | null | `~.` | score | boundary (211/1000) |
| Fixed:Blocking | 50 | null | `~.` | wald | boundary (211/1000) |
| Fixed:Blocking@0.2 | 50 | null | `~.` | gradient | boundary (351/1000) |
| Fixed:Blocking@0.2 | 50 | null | `~.` | lik_ratio | boundary (351/1000) |
| Fixed:Blocking@0.2 | 50 | null | `~.` | rand | boundary (351/1000) |
| Fixed:Blocking@0.2 | 50 | null | `~.` | score | boundary (351/1000) |
| Fixed:Blocking@0.2 | 50 | null | `~.` | wald | boundary (351/1000) |
| Fixed:Blocking@0.2 | 50 | null | `~1` | gradient | boundary (213/1000) |
| Fixed:Blocking@0.2 | 50 | null | `~1` | lik_ratio | boundary (213/1000) |
| Fixed:Blocking@0.2 | 50 | null | `~1` | rand | boundary (213/1000) |
| Fixed:Blocking@0.2 | 50 | null | `~1` | score | boundary (213/1000) |
| Fixed:Blocking@0.2 | 50 | null | `~1` | wald | boundary (213/1000) |
| Fixed:Greedy | 50 | null | `~.` | gradient | boundary (215/1000) |
| Fixed:Greedy | 50 | null | `~.` | lik_ratio | boundary (215/1000) |
| Fixed:Greedy | 50 | null | `~.` | rand | boundary (215/1000) |
| Fixed:Greedy | 50 | null | `~.` | score | boundary (215/1000) |
| Fixed:Greedy | 50 | null | `~.` | wald | boundary (215/1000) |
| Fixed:Greedy@0.2 | 50 | null | `~.` | gradient | boundary (354/1000) |
| Fixed:Greedy@0.2 | 50 | null | `~.` | lik_ratio | boundary (354/1000) |
| Fixed:Greedy@0.2 | 50 | null | `~.` | rand | boundary (354/1000) |
| Fixed:Greedy@0.2 | 50 | null | `~.` | score | boundary (354/1000) |
| Fixed:Greedy@0.2 | 50 | null | `~.` | wald | boundary (354/1000) |
| Fixed:Greedy@0.2 | 50 | null | `~1` | gradient | boundary (213/1000) |
| Fixed:Greedy@0.2 | 50 | null | `~1` | lik_ratio | boundary (213/1000) |
| Fixed:Greedy@0.2 | 50 | null | `~1` | rand | boundary (213/1000) |
| Fixed:Greedy@0.2 | 50 | null | `~1` | score | boundary (213/1000) |
| Fixed:Greedy@0.2 | 50 | null | `~1` | wald | boundary (213/1000) |
| Fixed:GreedyDOptimal | 50 | null | `~.` | gradient | boundary (215/1000) |
| Fixed:GreedyDOptimal | 50 | null | `~.` | lik_ratio | boundary (215/1000) |
| Fixed:GreedyDOptimal | 50 | null | `~.` | rand | boundary (215/1000) |
| Fixed:GreedyDOptimal | 50 | null | `~.` | score | boundary (215/1000) |
| Fixed:GreedyDOptimal | 50 | null | `~.` | wald | boundary (215/1000) |
| Fixed:GreedyDOptimal@0.2 | 50 | null | `~.` | gradient | boundary (354/1000) |
| Fixed:GreedyDOptimal@0.2 | 50 | null | `~.` | lik_ratio | boundary (354/1000) |
| Fixed:GreedyDOptimal@0.2 | 50 | null | `~.` | rand | boundary (354/1000) |
| Fixed:GreedyDOptimal@0.2 | 50 | null | `~.` | score | boundary (354/1000) |
| Fixed:GreedyDOptimal@0.2 | 50 | null | `~.` | wald | boundary (354/1000) |
| Fixed:GreedyDOptimal@0.2 | 50 | null | `~1` | gradient | boundary (213/1000) |
| Fixed:GreedyDOptimal@0.2 | 50 | null | `~1` | lik_ratio | boundary (213/1000) |
| Fixed:GreedyDOptimal@0.2 | 50 | null | `~1` | rand | boundary (213/1000) |
| Fixed:GreedyDOptimal@0.2 | 50 | null | `~1` | score | boundary (213/1000) |
| Fixed:GreedyDOptimal@0.2 | 50 | null | `~1` | wald | boundary (213/1000) |
| Fixed:iBCRD | 50 | null | `~.` | gradient | boundary (224/1000) |
| Fixed:iBCRD | 50 | null | `~.` | lik_ratio | boundary (224/1000) |
| Fixed:iBCRD | 50 | null | `~.` | rand | boundary (224/1000) |
| Fixed:iBCRD | 50 | null | `~.` | score | boundary (224/1000) |
| Fixed:iBCRD | 50 | null | `~.` | wald | boundary (224/1000) |
| Fixed:iBCRD@0.2 | 50 | null | `~.` | gradient | boundary (331/1000) |
| Fixed:iBCRD@0.2 | 50 | null | `~.` | lik_ratio | boundary (331/1000) |
| Fixed:iBCRD@0.2 | 50 | null | `~.` | rand | boundary (331/1000) |
| Fixed:iBCRD@0.2 | 50 | null | `~.` | score | boundary (331/1000) |
| Fixed:iBCRD@0.2 | 50 | null | `~.` | wald | boundary (331/1000) |
| Fixed:iBCRD@0.2 | 50 | null | `~1` | gradient | boundary (204/1000) |
| Fixed:iBCRD@0.2 | 50 | null | `~1` | lik_ratio | boundary (204/1000) |
| Fixed:iBCRD@0.2 | 50 | null | `~1` | rand | boundary (204/1000) |
| Fixed:iBCRD@0.2 | 50 | null | `~1` | score | boundary (204/1000) |
| Fixed:iBCRD@0.2 | 50 | null | `~1` | wald | boundary (204/1000) |
| Fixed:MatchingGreedyPairSwitching | 50 | null | `~.` | gradient | boundary (209/1000) |
| Fixed:MatchingGreedyPairSwitching | 50 | null | `~.` | lik_ratio | boundary (209/1000) |
| Fixed:MatchingGreedyPairSwitching | 50 | null | `~.` | rand | boundary (209/1000) |
| Fixed:MatchingGreedyPairSwitching | 50 | null | `~.` | score | boundary (209/1000) |
| Fixed:MatchingGreedyPairSwitching | 50 | null | `~.` | wald | boundary (209/1000) |
| Fixed:Optimal | 50 | null | `~.` | gradient | boundary (219/1000) |
| Fixed:Optimal | 50 | null | `~.` | lik_ratio | boundary (219/1000) |
| Fixed:Optimal | 50 | null | `~.` | score | boundary (219/1000) |
| Fixed:Optimal | 50 | null | `~.` | wald | boundary (219/1000) |
| Fixed:Optimal@0.2 | 50 | null | `~.` | gradient | boundary (337/1000) |
| Fixed:Optimal@0.2 | 50 | null | `~.` | lik_ratio | boundary (337/1000) |
| Fixed:Optimal@0.2 | 50 | null | `~.` | score | boundary (337/1000) |
| Fixed:Optimal@0.2 | 50 | null | `~.` | wald | boundary (337/1000) |
| Fixed:Optimal@0.2 | 50 | null | `~1` | gradient | boundary (191/1000) |
| Fixed:Optimal@0.2 | 50 | null | `~1` | lik_ratio | boundary (191/1000) |
| Fixed:Optimal@0.2 | 50 | null | `~1` | score | boundary (191/1000) |
| Fixed:Optimal@0.2 | 50 | null | `~1` | wald | boundary (191/1000) |
| Fixed:OptimalBlocks | 50 | null | `~.` | gradient | boundary (211/1000) |
| Fixed:OptimalBlocks | 50 | null | `~.` | lik_ratio | boundary (211/1000) |
| Fixed:OptimalBlocks | 50 | null | `~.` | rand | boundary (211/1000) |
| Fixed:OptimalBlocks | 50 | null | `~.` | score | boundary (211/1000) |
| Fixed:OptimalBlocks | 50 | null | `~.` | wald | boundary (211/1000) |
| Fixed:OptimalBlocks@0.2 | 50 | null | `~.` | gradient | boundary (327/1000) |
| Fixed:OptimalBlocks@0.2 | 50 | null | `~.` | lik_ratio | boundary (327/1000) |
| Fixed:OptimalBlocks@0.2 | 50 | null | `~.` | rand | boundary (327/1000) |
| Fixed:OptimalBlocks@0.2 | 50 | null | `~.` | score | boundary (327/1000) |
| Fixed:OptimalBlocks@0.2 | 50 | null | `~.` | wald | boundary (327/1000) |
| Fixed:OptimalBlocks@0.2 | 50 | null | `~1` | gradient | boundary (191/1000) |
| Fixed:OptimalBlocks@0.2 | 50 | null | `~1` | lik_ratio | boundary (191/1000) |
| Fixed:OptimalBlocks@0.2 | 50 | null | `~1` | rand | boundary (191/1000) |
| Fixed:OptimalBlocks@0.2 | 50 | null | `~1` | score | boundary (191/1000) |
| Fixed:OptimalBlocks@0.2 | 50 | null | `~1` | wald | boundary (191/1000) |
| Fixed:Rerandomization | 50 | null | `~.` | gradient | boundary (207/1000) |
| Fixed:Rerandomization | 50 | null | `~.` | lik_ratio | boundary (207/1000) |
| Fixed:Rerandomization | 50 | null | `~.` | rand | boundary (207/1000) |
| Fixed:Rerandomization | 50 | null | `~.` | score | boundary (207/1000) |
| Fixed:Rerandomization | 50 | null | `~.` | wald | boundary (207/1000) |
| Fixed:Rerandomization@0.2 | 50 | null | `~.` | gradient | boundary (334/1000) |
| Fixed:Rerandomization@0.2 | 50 | null | `~.` | lik_ratio | boundary (334/1000) |
| Fixed:Rerandomization@0.2 | 50 | null | `~.` | rand | boundary (334/1000) |
| Fixed:Rerandomization@0.2 | 50 | null | `~.` | score | boundary (334/1000) |
| Fixed:Rerandomization@0.2 | 50 | null | `~.` | wald | boundary (334/1000) |
| Fixed:Rerandomization@0.2 | 50 | null | `~1` | gradient | boundary (206/1000) |
| Fixed:Rerandomization@0.2 | 50 | null | `~1` | lik_ratio | boundary (206/1000) |
| Fixed:Rerandomization@0.2 | 50 | null | `~1` | rand | boundary (206/1000) |
| Fixed:Rerandomization@0.2 | 50 | null | `~1` | score | boundary (206/1000) |
| Fixed:Rerandomization@0.2 | 50 | null | `~1` | wald | boundary (206/1000) |
| SeqOneByOne:Atkinson | 50 | null | `~.` | gradient | boundary (233/1000) |
| SeqOneByOne:Atkinson | 50 | null | `~.` | lik_ratio | boundary (233/1000) |
| SeqOneByOne:Atkinson | 50 | null | `~.` | rand | boundary (233/1000) |
| SeqOneByOne:Atkinson | 50 | null | `~.` | score | boundary (233/1000) |
| SeqOneByOne:Atkinson | 50 | null | `~.` | wald | boundary (233/1000) |
| SeqOneByOne:Bernoulli | 50 | null | `~.` | gradient | boundary (237/1000) |
| SeqOneByOne:Bernoulli | 50 | null | `~.` | lik_ratio | boundary (237/1000) |
| SeqOneByOne:Bernoulli | 50 | null | `~.` | rand | boundary (237/1000) |
| SeqOneByOne:Bernoulli | 50 | null | `~.` | score | boundary (237/1000) |
| SeqOneByOne:Bernoulli | 50 | null | `~.` | wald | boundary (237/1000) |
| SeqOneByOne:Bernoulli | 50 | null | `~1` | gradient | boundary (59/1000) |
| SeqOneByOne:Bernoulli | 50 | null | `~1` | lik_ratio | boundary (59/1000) |
| SeqOneByOne:Bernoulli | 50 | null | `~1` | rand | boundary (59/1000) |
| SeqOneByOne:Bernoulli | 50 | null | `~1` | score | boundary (59/1000) |
| SeqOneByOne:Bernoulli | 50 | null | `~1` | wald | boundary (59/1000) |
| SeqOneByOne:Bernoulli@0.2 | 50 | null | `~.` | gradient | boundary (362/1000) |
| SeqOneByOne:Bernoulli@0.2 | 50 | null | `~.` | lik_ratio | boundary (362/1000) |
| SeqOneByOne:Bernoulli@0.2 | 50 | null | `~.` | rand | boundary (362/1000) |
| SeqOneByOne:Bernoulli@0.2 | 50 | null | `~.` | score | boundary (362/1000) |
| SeqOneByOne:Bernoulli@0.2 | 50 | null | `~.` | wald | boundary (362/1000) |
| SeqOneByOne:Bernoulli@0.2 | 50 | null | `~1` | gradient | boundary (225/1000) |
| SeqOneByOne:Bernoulli@0.2 | 50 | null | `~1` | lik_ratio | boundary (225/1000) |
| SeqOneByOne:Bernoulli@0.2 | 50 | null | `~1` | rand | boundary (225/1000) |
| SeqOneByOne:Bernoulli@0.2 | 50 | null | `~1` | score | boundary (225/1000) |
| SeqOneByOne:Bernoulli@0.2 | 50 | null | `~1` | wald | boundary (225/1000) |
| SeqOneByOne:Efron | 50 | null | `~.` | gradient | boundary (219/1000) |
| SeqOneByOne:Efron | 50 | null | `~.` | lik_ratio | boundary (219/1000) |
| SeqOneByOne:Efron | 50 | null | `~.` | rand | boundary (219/1000) |
| SeqOneByOne:Efron | 50 | null | `~.` | score | boundary (219/1000) |
| SeqOneByOne:Efron | 50 | null | `~.` | wald | boundary (219/1000) |
| SeqOneByOne:iBCRD | 50 | null | `~.` | gradient | boundary (211/1000) |
| SeqOneByOne:iBCRD | 50 | null | `~.` | lik_ratio | boundary (211/1000) |
| SeqOneByOne:iBCRD | 50 | null | `~.` | rand | boundary (211/1000) |
| SeqOneByOne:iBCRD | 50 | null | `~.` | score | boundary (211/1000) |
| SeqOneByOne:iBCRD | 50 | null | `~.` | wald | boundary (211/1000) |
| SeqOneByOne:iBCRD@0.2 | 50 | null | `~.` | gradient | boundary (359/1000) |
| SeqOneByOne:iBCRD@0.2 | 50 | null | `~.` | lik_ratio | boundary (359/1000) |
| SeqOneByOne:iBCRD@0.2 | 50 | null | `~.` | rand | boundary (359/1000) |
| SeqOneByOne:iBCRD@0.2 | 50 | null | `~.` | score | boundary (359/1000) |
| SeqOneByOne:iBCRD@0.2 | 50 | null | `~.` | wald | boundary (359/1000) |
| SeqOneByOne:iBCRD@0.2 | 50 | null | `~1` | gradient | boundary (214/1000) |
| SeqOneByOne:iBCRD@0.2 | 50 | null | `~1` | lik_ratio | boundary (214/1000) |
| SeqOneByOne:iBCRD@0.2 | 50 | null | `~1` | rand | boundary (214/1000) |
| SeqOneByOne:iBCRD@0.2 | 50 | null | `~1` | score | boundary (214/1000) |
| SeqOneByOne:iBCRD@0.2 | 50 | null | `~1` | wald | boundary (214/1000) |
| SeqOneByOne:KK14 | 50 | null | `~.` | gradient | boundary (216/1000) |
| SeqOneByOne:KK14 | 50 | null | `~.` | lik_ratio | boundary (216/1000) |
| SeqOneByOne:KK14 | 50 | null | `~.` | rand | boundary (216/1000) |
| SeqOneByOne:KK14 | 50 | null | `~.` | score | boundary (216/1000) |
| SeqOneByOne:KK14 | 50 | null | `~.` | wald | boundary (216/1000) |
| SeqOneByOne:KK21 | 50 | null | `~.` | gradient | boundary (214/1000) |
| SeqOneByOne:KK21 | 50 | null | `~.` | lik_ratio | boundary (214/1000) |
| SeqOneByOne:KK21 | 50 | null | `~.` | rand | boundary (214/1000) |
| SeqOneByOne:KK21 | 50 | null | `~.` | score | boundary (214/1000) |
| SeqOneByOne:KK21 | 50 | null | `~.` | wald | boundary (214/1000) |
| SeqOneByOne:KK21stepwise | 50 | null | `~.` | gradient | boundary (208/1000) |
| SeqOneByOne:KK21stepwise | 50 | null | `~.` | lik_ratio | boundary (208/1000) |
| SeqOneByOne:KK21stepwise | 50 | null | `~.` | rand | boundary (208/1000) |
| SeqOneByOne:KK21stepwise | 50 | null | `~.` | score | boundary (208/1000) |
| SeqOneByOne:KK21stepwise | 50 | null | `~.` | wald | boundary (208/1000) |
| SeqOneByOne:PocockSimon | 50 | null | `~.` | gradient | boundary (228/1000) |
| SeqOneByOne:PocockSimon | 50 | null | `~.` | lik_ratio | boundary (228/1000) |
| SeqOneByOne:PocockSimon | 50 | null | `~.` | rand | boundary (228/1000) |
| SeqOneByOne:PocockSimon | 50 | null | `~.` | score | boundary (228/1000) |
| SeqOneByOne:PocockSimon | 50 | null | `~.` | wald | boundary (228/1000) |
| SeqOneByOne:RandomBlockSize | 50 | null | `~.` | gradient | boundary (216/1000) |
| SeqOneByOne:RandomBlockSize | 50 | null | `~.` | lik_ratio | boundary (216/1000) |
| SeqOneByOne:RandomBlockSize | 50 | null | `~.` | rand | boundary (216/1000) |
| SeqOneByOne:RandomBlockSize | 50 | null | `~.` | score | boundary (216/1000) |
| SeqOneByOne:RandomBlockSize | 50 | null | `~.` | wald | boundary (216/1000) |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | null | `~.` | gradient | boundary (319/1000) |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | null | `~.` | lik_ratio | boundary (319/1000) |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | null | `~.` | rand | boundary (319/1000) |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | null | `~.` | score | boundary (319/1000) |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | null | `~.` | wald | boundary (319/1000) |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | null | `~1` | gradient | boundary (195/1000) |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | null | `~1` | lik_ratio | boundary (195/1000) |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | null | `~1` | rand | boundary (195/1000) |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | null | `~1` | score | boundary (195/1000) |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | null | `~1` | wald | boundary (195/1000) |
| SeqOneByOne:SPBR | 50 | null | `~.` | gradient | boundary (222/1000) |
| SeqOneByOne:SPBR | 50 | null | `~.` | lik_ratio | boundary (222/1000) |
| SeqOneByOne:SPBR | 50 | null | `~.` | rand | boundary (222/1000) |
| SeqOneByOne:SPBR | 50 | null | `~.` | score | boundary (222/1000) |
| SeqOneByOne:SPBR | 50 | null | `~.` | wald | boundary (222/1000) |
| SeqOneByOne:SPBR@0.2 | 50 | null | `~.` | gradient | boundary (348/1000) |
| SeqOneByOne:SPBR@0.2 | 50 | null | `~.` | lik_ratio | boundary (348/1000) |
| SeqOneByOne:SPBR@0.2 | 50 | null | `~.` | rand | boundary (348/1000) |
| SeqOneByOne:SPBR@0.2 | 50 | null | `~.` | score | boundary (348/1000) |
| SeqOneByOne:SPBR@0.2 | 50 | null | `~.` | wald | boundary (348/1000) |
| SeqOneByOne:SPBR@0.2 | 50 | null | `~1` | gradient | boundary (221/1000) |
| SeqOneByOne:SPBR@0.2 | 50 | null | `~1` | lik_ratio | boundary (221/1000) |
| SeqOneByOne:SPBR@0.2 | 50 | null | `~1` | rand | boundary (221/1000) |
| SeqOneByOne:SPBR@0.2 | 50 | null | `~1` | score | boundary (221/1000) |
| SeqOneByOne:SPBR@0.2 | 50 | null | `~1` | wald | boundary (221/1000) |
| SeqOneByOne:Urn | 50 | null | `~.` | gradient | boundary (210/1000) |
| SeqOneByOne:Urn | 50 | null | `~.` | lik_ratio | boundary (210/1000) |
| SeqOneByOne:Urn | 50 | null | `~.` | rand | boundary (210/1000) |
| SeqOneByOne:Urn | 50 | null | `~.` | score | boundary (210/1000) |
| SeqOneByOne:Urn | 50 | null | `~.` | wald | boundary (210/1000) |

[← Campaign 2026-12-16-07f89a8a summary](README.md)
